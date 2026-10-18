-- Client-only presentation projection. Never mutates gameplay or completes actions.
-- First snapshot/session epoch is a baseline: persistent views resume without replaying rewards.
---@class PresentationDirector: MetaTables
---@type PresentationDirector: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "PresentationDirector" end
local function keys(t)
    local result = {}
    for k in pairs(t or {}) do result[#result + 1] = k end
    table.sort(result, function(a,b) return tostring(a) < tostring(b) end)
    return result
end
local function copy(v)
    if type(v) ~= "table" then return v end
    local result = {}
    for k,child in pairs(v) do result[k] = copy(child) end
    return result
end
local function phaseOf(n)
    local b = n.behaviors or {}
    return b.InspectorBehavior or b.GuardBehavior or
        (b.TargetBehavior ~= "Normal" and b.TargetBehavior) or b.CustomerBehavior or n.state or "Idle"
end
---@param dependencies table|nil
---@return table
function this.Create(dependencies)
    local previous, frame = nil, nil
    ---@type table|nil
    local npcClock
    local api = {}
    function api.FoodKey(recipeId, quality, visualFamily)
        if quality == "Dirty" then return "DirtyPlate" end
        if quality == "Clean" then return "CleanPlate" end
        local recipes = {VegetableSoup="Stew",ForestStew="Stew",Stew="Stew",Dessert="Dessert",Steak="Steak"}
        local recipe = ({Stew=true,Steak=true,Dessert=true})[visualFamily] and visualFamily or recipes[recipeId]
        if not recipe or not ({Raw=true,Chopped=true,Cooked=true,Ready=true})[quality] then return nil end
        return recipe .. quality
    end
    -- Shared route projection: only display time is interpolated, never gameplay state.
    ---@param npc table
    ---@param now number
    ---@return table|nil, number
    function api.NpcPose(npc,now)
        local motion=npc.motion
        if not motion then return npc.position,npc.yaw or 0 end
        local t=math.max(0,math.min(motion.duration,now-motion.startedAt))
        local points,times=motion.points,motion.times
        for i=2,#points do
            if t<=times[i] then
                local a,b=points[i-1],points[i]
                local ratio=math.max(0,math.min(1,(t-times[i-1])/math.max(.001,times[i]-times[i-1])))
                local dx,dz=b.x-a.x,b.z-a.z
                local yaw=npc.yaw or 0
                if math.abs(dx)>math.abs(dz) then yaw=dx>0 and 90 or 270
                elseif math.abs(dz)>.001 then yaw=dz>0 and 0 or 180 end
                return {x=a.x+dx*ratio,y=a.y+(b.y-a.y)*ratio,z=a.z+dz*ratio},yaw
            end
        end
        return points[#points],npc.yaw or 0
    end
    -- Local display time follows server time without resetting on each packet.
    -- The three-second bound matches the existing client freshness window.
    ---@return number
    function api.NpcTime() return npcClock and npcClock.time or 0 end
    ---@param dt number
    ---@param fresh boolean
    ---@return number
    function api.AdvanceNpcClock(dt,fresh)
        if not npcClock or not frame or frame.paused or not fresh then return api.NpcTime() end
        local step=math.min(math.max(0,dt),math.max(0,3-npcClock.age))
        npcClock.age=math.min(3,npcClock.age+math.max(0,dt))
        local predicted=npcClock.time+step
        local error=npcClock.authority+npcClock.age-predicted
        local correction=math.max(-step*.25,math.min(step*.25,error))
        npcClock.time=math.max(npcClock.time,math.min(npcClock.authority+3,predicted+correction))
        return npcClock.time
    end
    function api.Reset() previous=nil; frame=nil; npcClock=nil end
    function api.Apply(value)
        if type(value) ~= "table" or type(value.sessionId) ~= "string" or type(value.revision) ~= "number" then
            return nil, "INVALID_PRESENTATION_SNAPSHOT"
        end
        local baseline = not previous or previous.sessionId ~= value.sessionId or previous.epoch ~= value.epoch
        if not baseline and value.revision <= previous.revision then
            local unchanged = copy(frame); unchanged.events = {}; return unchanged
        end
        local sample=value.stageTime or 0
        if baseline or not npcClock or value.phase~=previous.phase then
            npcClock={time=sample,authority=sample,age=0}
        elseif sample>npcClock.authority then
            -- Revisions caused by commands can carry the same server time.
            -- They must not rewind or restart the visual clock.
            npcClock.authority=sample;npcClock.age=0
        end
        local old = previous
        if baseline then old = nil end
        local f = {events={},tasks={},npcs={},evidence={},phase=value.phase,stageTime=value.stageTime or 0,
            countdown=(value.metadata or {}).startCountdown,suspicion=value.suspicion or 0,
            paused=value.phase~="Running",baseline=baseline,sessionId=value.sessionId,result=copy(value.result)}
        local function emit(kind,id,target,actor,text,style)
            f.events[#f.events+1] = {id=value.sessionId..":"..tostring(value.revision)..":"..kind..":"..tostring(id),
                kind=kind,targetId=target,actorId=actor,text=text,style=style or "Success"}
        end
        for _, id in ipairs(keys(value.tasks)) do
            local task = value.tasks[id]
            local station = (value.stations or {})[task.stationId]
            local operationKinds={Chop="Prep",Mix="Prep",Roll="Prep",PrepareCup="Plate",Pan="Cook",Pot="Cook",Oven="Cook",Top="Plate",Assemble="Plate",Plate="Plate",FillCup="Plate",Finish="Plate"}
            local kind = operationKinds[task.operation] or (task.kind == "Cleanup" and "Cleanup") or (station and station.kind) or task.action or task.kind
            local targetId = task.targetId or task.evidenceId
            if task.state == "Running" and not f.paused then
                f.tasks[#f.tasks+1] = {id=id,kind=kind,stationId=task.stationId,targetId=targetId,
                    participantId=task.participantId,itemId=task.itemId,
                    progress=math.max(0,math.min(1,1-math.max(0,(task.finishAt or 0)-f.stageTime)/math.max(task.duration or 1,.01)))}
            end
            local before = old and (old.tasks or {})[id]
            if old and (not before or before.state~=task.state) then
                if task.state=="Completed" then emit("TaskComplete",id,task.stationId or targetId,task.participantId,"작업 완료")
                elseif task.state=="Cancelled" then emit("TaskCancel",id,task.stationId or targetId,task.participantId,"작업 중단","Neutral")
                elseif task.state=="Running" then
                    local resumed = (task.finishAt or 0)-(task.startedAt or f.stageTime) < (task.duration or 0)-.01
                    emit(resumed and "TaskResume" or "TaskStart",id,task.stationId or targetId,task.participantId,
                        resumed and "저장된 진행률부터 재개" or "작업 시작","Neutral")
                end
            end
        end
        for _, id in ipairs(keys(value.items)) do
            local item=value.items[id]
            local before=old and (old.items or {})[id]
            if old and (not before or before.ownerId~=item.ownerId or before.location~=item.location) then
                if item.location=="Discarded" then emit("Discard",id,before and before.location,before and before.ownerId,"음식 폐기","Neutral")
                elseif item.location~="Consumed" then
                    local transferred=before and before.ownerId and item.ownerId and before.ownerId~=item.ownerId
                    emit(transferred and "Transfer" or (item.ownerId and "Pickup" or "Place"),id,item.location,item.ownerId,
                        transferred and "전달 완료" or nil,"Neutral")
                end
            end
        end
        for _,id in ipairs(keys(value.orders)) do
            local order=value.orders[id]
            local before=old and (old.orders or {})[id]
            if old then
                if order.state=="Active" and (not before or before.state~="Active") then
                    emit("OrderNew",id,order.tableId or id,nil,"새 주문","Neutral")
                elseif not before or order.state~=before.state then
                    if order.state=="Served" then emit("Serve",id,order.tableId or id,nil,"서빙 완료")
                    elseif order.state=="Expired" or order.state=="Failed" then
                        local penalty=((value.metadata or {}).orderPenalties or {})[id]
                        emit("OrderFailed",id,order.tableId or id,nil,penalty and ("시간 초과 · -"..tostring(penalty.gold).." G") or "주문 실패","Warning")
                    end
                end
                if order.state=="Active" and type(order.deadline)=="number" and before and before.state=="Active" then
                    for _,seconds in ipairs({10,5}) do
                        if order.deadline-f.stageTime<=seconds and order.deadline-(old.stageTime or 0)>seconds then
                            emit("OrderDeadline"..seconds,id,order.tableId or id,nil,"주문 마감 임박","Warning")
                        end
                    end
                end
            end
        end
        for _,id in ipairs(keys(value.missions)) do
            local mission=value.missions[id]; local before=old and (old.missions or {})[id]
            if old and (not before or before.state~=mission.state) then
                local labels={Offer="새 지령",Prepare="임무 준비",Ready="인계 준비 완료",Sync="협동 실행 대기",
                    Execute="실행 중",Resolve="결과 확인 중",Cleanup="실행 성공 · 증거를 정리하세요",
                    Closed="수습 완료 · 임무 완료",Failed="임무 실패"}
                emit("Mission"..tostring(mission.state),id,mission.targetId,mission.executedBy,labels[mission.state],
                    mission.state=="Failed" and "Warning" or "Mission")
            end
        end
        for _,id in ipairs(keys(value.evidence)) do
            local e=value.evidence[id]; local before=old and (old.evidence or {})[id]
            if not e.cleared and e.state~="Hidden" then f.evidence[id]=copy(e) end
            if old and before and not before.cleared and e.cleared then
                emit("EvidenceCleared",id,e.stationId or e.targetId,nil,"증거 정리 완료")
            end
        end
        for _,id in ipairs(keys(value.npcs)) do
            local npc=value.npcs[id]
            if phaseOf(npc)~="Exited" then
                f.npcs[id]={id=id,kind=npc.kind=="Inspector" and "Inspector" or (npc.kind=="Guard" and "Guard" or "Customer"),
                    state=phaseOf(npc),position=copy(npc.position),tableId=npc.tableId,yaw=npc.yaw,
                    appearance=npc.appearance or 1,presentationHidden=npc.presentationHidden==true,motion=copy(npc.motion)}
            end
            local before=old and (old.npcs or {})[id]
            if old and before and phaseOf(before)~=phaseOf(npc) then
                local status=phaseOf(npc)
                if status=="Alert" or status=="Interested" then emit("NpcNotice",id,id,nil,"주의를 끌었습니다","Warning")
                elseif npc.kind=="Inspector" and status=="Investigating" then emit("InspectionSearch",id,id,nil,"검열관 조사 중","Warning") end
            end
        end
        if old then
            if f.suspicion>(old.suspicion or 0) then emit("Suspicion",value.revision,nil,nil,"의심도 상승","Warning") end
            local inspection=(value.metadata or {}).inspection
            local oldInspection=(old.metadata or {}).inspection
            if inspection and inspection.pending and (not oldInspection or not oldInspection.pending) then
                emit("InspectionWarning",inspection.id or value.revision,nil,nil,"검열관 방문 예고","Warning")
            end
            local reward=(value.metadata or {}).lastMissionReward
            local before=(old.metadata or {}).lastMissionReward
            if reward and (not before or reward.id~=before.id) then emit("Reward",reward.id,nil,nil,"협동 서빙 +"..tostring(reward.gold).." G") end
            if value.phase~=old.phase then
                local labels={Running="영업 시작",Suspended="함께 일시정지",TechnicalAbort="연결 중단",Closed="영업 마감",Ended="영업 종료"}
                emit("Phase"..tostring(value.phase),value.phase,nil,nil,labels[value.phase],"Neutral")
            end
            if value.result and not old.result then
                local outcome=value.result.outcome or value.result.status
                emit("Result",value.result.resultId or value.result.id or value.revision,nil,nil,
                    outcome=="Success" and "영업 성공!" or (outcome=="Failure" and "영업 실패" or "영업 결과"),
                    outcome=="Success" and "Success" or "Warning")
            end
            local oldPings={}
            for _,p in pairs((old.metadata or {}).pings or {}) do if p.id then oldPings[p.id]=true end end
            for _,p in pairs((value.metadata or {}).pings or {}) do
                if p.id and not oldPings[p.id] and (not p.expiresAt or p.expiresAt>=f.stageTime) then
                    local labels={Ready="준비",Execute="실행",Help="도움",Warning="경고",Cleanup="정리"}
                    if labels[p.kind] then emit("Ping"..p.kind,p.id,p.targetId,p.participantId,labels[p.kind],"Ping") end
                end
            end
        end
        previous=copy(value); frame=copy(f)
        return f
    end
    return api
end
