-- Local scene presentation. All game outcomes come from authorized snapshots.
-- Models are reusable Scene WorldObject sources; no runtime mesh/Unity Native API calls.
---@class KitchenPresentation: MetaTables
---@type KitchenPresentation: MetaTables
local this = __CREATOR__.new()
this.Runtime = __EX_VARIABLE__.clientScript()
this.DirectorFactory = __EX_VARIABLE__.clientScript()
this.Library = __EX_VARIABLE__.worldEntity()
this.Banner = __EX_VARIABLE__.component.text()
this.BannerRoot = __EX_VARIABLE__.uiEntity()
---@type table|nil
local director
---@type table|nil
local runtime
---@type table|nil
local snapshot
---@type table|nil
local frame
local sources, pools, props, actors, evidenceViews = {}, {}, {}, {}, {}
local effects, queue, characters = {}, {}, {}
---@type number
local elapsed = 0
---@type number
local loopClock = 0
---@type table|nil
local toast
---@type number
local toastUntil = 0
---@type number
local toastStart = 0
---@type number|nil
local lastCountdown
local allocated, alive = 0,0
local limit, effectLimit = 150,56
local fresh = false
local externalMode = false
---@type number
local externalAt = 0
---@type number
local animationTime = 0
local feedbackIds = {}
local sounds, soundAt = {},{}
---@type number
local lastSoundAt = -10
local function vector(x,y,z) return sg.Vector3.New(x,y,z) end
local function rotation(pitch,yaw,roll)
    local a,b,c=math.rad(pitch or 0)/2,math.rad(yaw or 0)/2,math.rad(roll or 0)/2
    local ca,sa,cb,sb,cc,sc=math.cos(a),math.sin(a),math.cos(b),math.sin(b),math.cos(c),math.sin(c)
    return sg.Quaternion.New(sa*cb*cc+ca*sb*sc,ca*sb*cc-sa*cb*sc,ca*cb*sc-sa*sb*cc,ca*cb*cc+sa*sb*sc)
end
---@type sg.Quaternion|nil
local identity
local function source(key)
    if sources[key] then return sources[key] end
    if not this.Library then return nil end
    local found=this.Library:Find("HF_Model_"..key)
    if not found then return nil end
    local ok,world=found:CastByType(typeof(sg.WorldObject))
    if ok and world then sources[key]=world; return world end
    return nil
end
local function acquire(key)
    if not identity then return nil end
    local list=pools[key]
    local entity=list and table.remove(list)
    if not entity then
        if allocated>=limit then return nil end
        local original=source(key)
        if not original then return nil end
        entity=this.serviceApi.world:Instantiate(original,vector(0,-50,0),identity)
        if not entity then return nil end
        allocated=allocated+1
    end
    entity:SetActive(true); entity.localScale=vector(1,1,1)
    alive=alive+1
    return {entity=entity,key=key}
end
local function release(view)
    if not view then return end
    view.entity:SetActive(false)
    pools[view.key]=pools[view.key] or {}
    pools[view.key][#pools[view.key]+1]=view.entity
    alive=math.max(0,alive-1)
end
local function place(view,x,y,z,pitch,yaw,roll,scale)
    if not view then return end
    view.entity:SetTransform(vector(x,y,z),rotation(pitch,yaw,roll))
    if scale then view.entity.localScale=vector(scale,scale,scale) end
end
local function point(id,actor)
    local character=actor and characters[actor]
    if character then local p=character.position; return p.x,p.y+.9,p.z end
    if not snapshot then return nil end
    local p=(snapshot.stations or {})[id]
    if p then return p.x,(p.y or 0)+1.62,p.z end
    p=(snapshot.npcs or {})[id] or (snapshot.evidence or {})[id]
    if p and p.position then return p.position.x,(p.position.y or 0)+.4,p.position.z end
    return nil
end
local function burst(key,x,y,z,count,style)
    if not x or not fresh then return end
    count=math.min(count or 6,effectLimit-#effects)
    for i=1,count do
        local view=acquire(key)
        if not view then break end
        local angle=2*math.pi*i/math.max(1,count)+elapsed
        local speed=style=="Steam" and .12 or .7
        effects[#effects+1]={view=view,x=x,y=y,z=z,vx=math.cos(angle)*speed,vz=math.sin(angle)*speed,
            vy=style=="Steam" and .6 or 1.1,gravity=style=="Steam" and 0 or 2,
            age=0,life=style=="Steam" and 1.2 or .7,style=style}
    end
end
local function push(event)
    if not event.text then return end
    -- Routine work feedback is shown once, at the station meter.
    if event.kind=="TaskStart" or event.kind=="TaskResume" or event.kind=="TaskCancel" or event.kind=="TaskComplete" then return end
    local localId=snapshot and snapshot.participantId
    if event.actorId and event.actorId~=localId and (event.kind=="TaskStart" or event.kind=="TaskResume" or event.kind=="TaskCancel") then return end
    if #queue>=6 then table.remove(queue,1) end
    queue[#queue+1]=event
end
local function sound(key,volume,cooldown)
    if not fresh or elapsed-(soundAt[key] or -10)<(cooldown or .16) or elapsed-lastSoundAt<.05 then return end
    local audio=sounds[key]
    if not audio and this.Library then
        local entity=this.Library:Find("HF_Sound_"..key)
        if entity then
            local ok,world=entity:CastByType(typeof(sg.WorldObject))
            if ok and world then
                local found,component=world:GetComponentByType(typeof(sg.AudioSource))
                if found then audio=component;sounds[key]=audio end
            end
        end
    end
    if not audio or not audio.clip then return end
    audio:PlayOneShot(audio.clip,volume or .55)
    soundAt[key]=elapsed;lastSoundAt=elapsed
end
local function showEvent(event)
    local x,y,z=point(event.targetId,event.actorId)
    if event.kind=="TaskStart" or event.kind=="TaskResume" then burst("Spark",x,y,z,3)
    elseif event.kind=="TaskCancel" then burst("Steam",x,y,z,2,"Steam")
    elseif event.kind=="Pickup" or event.kind=="Place" or event.kind=="Transfer" then burst("Spark",x,y,z,4)
    elseif event.kind=="Discard" then burst("Steam",x,y,z,4,"Steam")
    elseif event.kind=="EvidenceCleared" then burst("Bubble",x,y,z,8)
    elseif event.style=="Warning" then burst("Alert",x,y,z,6)
    else burst("Spark",x,y,z,8) end
    local key=event.kind=="TaskCancel" and "Cancel" or
        ((event.kind=="TaskStart" or event.kind=="TaskResume" or event.kind=="Pickup" or event.kind=="Place" or event.kind=="Transfer") and "Pickup") or
        (event.style=="Warning" and "Warning") or (event.kind=="PhaseRunning" and "Start") or
        (event.kind=="Result" and "Result") or "Complete"
    sound(key,.55)
    push(event)
end
local function initialize()
    if director then return true end
    if not this.DirectorFactory then return false end
    local factory=this.DirectorFactory:GetLua()
    runtime=this.Runtime and this.Runtime:GetLua()
    if not factory or type(factory.Create)~="function"  then return false end
    director=factory.Create({})
    identity=rotation(0,0,0)
    return true
end
function this.GetFoodSource(recipeId,quality,visualFamily)
    if not initialize() then return nil end
    local key=director.FoodKey(recipeId,quality,visualFamily)
    return key and (source("Pickup"..key) or source(key))
end
local function updateCharacters()
    characters={}
    for _,player in ipairs(this.serviceApi.playerService:GetPlayers()) do
        if player.character then characters[tostring(player.userId)]=player.character end
    end
end
local function ensureProp(id,key)
    local view=props[id]
    if view and view.key~=key then release(view); props[id]=nil; view=nil end
    if not view then view=acquire(key); props[id]=view end
    return view
end
local function renderStations()
    if not snapshot then return end
    local wanted={}
    for id,s in pairs(snapshot.stations or {}) do
        local key=({Prep="ChoppingBoard",Cook="Pot",Plate="CleanPlate",Wash="Tray"})[s.kind]
        if key then
            wanted["fixture:"..id]=true
            local view=ensureProp("fixture:"..id,key)
            -- A full plate or pot is supplied by the food model while occupied.
            if view then
                view.entity:SetActive(not s.itemId or s.kind=="Prep" or s.kind=="Wash")
                place(view,s.x,(s.y or 0)+1.61,s.z)
            end
        end
    end
    for _,task in ipairs(frame.tasks or {}) do
        local x,y,z=point(task.stationId or task.targetId)
        local key=({Prep="Knife",Cook="Ladle",Plate="CleanPlate",Wash="Cloth",Cleanup="Cloth"})[task.kind]
        if key and x then
            local id="tool:"..task.id;wanted[id]=true
            local view=ensureProp(id,key)
            local wave=math.sin(animationTime*(task.kind=="Prep" and 14 or 5))
            if task.kind=="Prep" then place(view,x+.10,y+.22+math.abs(wave)*.24,z,0,0,-wave*18)
            elseif task.kind=="Cook" then place(view,x+math.cos(animationTime*4)*.22,y+.43,z+math.sin(animationTime*4)*.22,0,animationTime*150,18)
            elseif task.kind=="Wash" or task.kind=="Cleanup" then place(view,x+wave*.28,y+.10,z+math.cos(animationTime*5)*.12)
            else place(view,x+.45,y+.1+math.abs(wave)*.08,z,0,wave*10,0,.65) end
            if loopClock>=.16 then
                local particle=({Prep="Spark",Cook="Steam",Plate="Spark",Wash="Bubble",Cleanup="Bubble"})[task.kind]
                burst(particle,x,y+.3,z,task.kind=="Cook" and 2 or 1,task.kind=="Cook" and "Steam" or nil)
                local audioKey=({Prep="Chop",Cook="Boil",Wash="Wash",Cleanup="Wash"})[task.kind]
                if audioKey then sound(audioKey,.25,.45) end
            end
        end
    end
    for id,view in pairs(props) do
        if id:sub(1,8)=="fixture:" or id:sub(1,5)=="tool:" then
            if not wanted[id] then release(view);props[id]=nil end
        end
    end
end
local function renderSelection(selected,distance)
    local active=fresh and snapshot and snapshot.phase=="Running" and selected and selected.kind~="Observe" and distance<=selected.range
    local view=props.selection
    if active then
        view=view or ensureProp("selection","SelectionRing")
        if view then
            view.entity:SetActive(true)
            place(view,selected.x,(selected.y or 0)+.025,selected.z,0,0,0,1.3+.035*math.sin(animationTime*4))
        end
    elseif view then view.entity:SetActive(false) end
end
local function renderEvidence()
    local wanted=frame.evidence or {}
    for id,e in pairs(wanted) do
        local p=e.position
        local x,y,z
        if p then x,y,z=p.x,(p.y or 0)+.025,p.z else x,y,z=point(e.stationId or e.targetId) end
        if x then
            local view=evidenceViews[id] or acquire("EvidenceSpill")
            if view then evidenceViews[id]=view;place(view,x,y,z) end
        end
    end
    for id,view in pairs(evidenceViews) do if not wanted[id] then release(view);evidenceViews[id]=nil end end
end
local function makeActor()
    local actor={}
    for key,model in pairs({body="ActorBody",head="ActorHead",leftArm="ActorArm",rightArm="ActorArm",leftLeg="ActorLeg",rightLeg="ActorLeg"}) do
        actor[key]=acquire(model)
    end
    return actor
end
local function renderActors()
    local wanted={}
    for id,npc in pairs(frame.npcs or {}) do
        local p,poseYaw=director.NpcPose(npc,director.NpcTime())
        local tablePoint=npc.tableId and (snapshot.stations or {})[npc.tableId]
        if not npc.presentationHidden and (p or tablePoint) then
            wanted[id]=true
            p=p or {x=tablePoint.x,y=tablePoint.y or 0,z=tablePoint.z-1.6}
            local actor=actors[id] or makeActor();actors[id]=actor
            local walking=({Entering=true,Moving=true,Leaving=true,Patrol=true,Protecting=true})[npc.state]
            local seated=({Seated=true,Ordering=true,Waiting=true,Eating=true})[npc.state]
            local wave=math.sin(animationTime*(walking and 8 or 3))
            local bob=walking and math.abs(wave)*.06 or 0
            local yaw=poseYaw or npc.yaw or 0; local r=math.rad(yaw)
            local actorScale=npc.kind=="Customer" and 1.35 or 1
            local function joint(view,x,y,z,pitch,roll)
                place(view,p.x+(x*math.cos(r)+z*math.sin(r))*actorScale,(p.y or 0)+(y+bob)*actorScale,p.z+(-x*math.sin(r)+z*math.cos(r))*actorScale,pitch,yaw,roll,actorScale)
            end
            local base=seated and .62 or .48
            joint(actor.body,0,base,0)
            joint(actor.head,0,base+.65,0,0,((npc.state=="Alert" or npc.state=="Observing") and wave*12 or 0))
            local eating=npc.state=="Eating" or npc.state=="Investigating"
            joint(actor.leftArm,-.37,base+.52,0,walking and wave*25 or (seated and -55 or 0),8)
            joint(actor.rightArm,.37,base+.52,0,eating and -65+wave*20 or (walking and -wave*25 or 0),-8)
            joint(actor.leftLeg,-.15,base,0,seated and -80 or (walking and -wave*25 or 0))
            joint(actor.rightLeg,.15,base,0,seated and -80 or (walking and wave*25 or 0))
            if npc.kind=="Inspector" or npc.kind=="Guard" then
                actor.hat=actor.hat or acquire("InspectorCap");joint(actor.hat,0,base+1.18,0)
                if npc.state=="Investigating" then
                    actor.book=actor.book or acquire("Notebook");joint(actor.book,.30,base+.40,.37,-30)
                elseif actor.book then release(actor.book);actor.book=nil end
            end
        end
    end
    for id,actor in pairs(actors) do
        if not wanted[id] then for _,view in pairs(actor) do release(view) end;actors[id]=nil end
    end
end
local function renderEffects(dt)
    for i=#effects,1,-1 do
        local e=effects[i];e.age=e.age+dt
        if e.age>=e.life then release(e.view);table.remove(effects,i)
        else
            local t=e.age
            local size=e.style=="Steam" and (.7+t*.7)*(1-t/e.life) or (1-t/e.life)*.8
            place(e.view,e.x+e.vx*t,e.y+e.vy*t-e.gravity*t*t*.5,e.z+e.vz*t,0,t*160,t*110,size)
        end
    end
end
local function renderBanner()
    if not this.Banner or not this.BannerRoot then return end
    local text=""
    ---@type number
    local scale=1
    if not fresh then
        text=snapshot and "<size=28>연결 확인 중</size>" or ""
    elseif frame.phase=="Lobby" and frame.countdown then
        if lastCountdown~=frame.countdown then lastCountdown=frame.countdown;toastStart=elapsed;sound("Countdown",.45,.5) end
        text="<size=22>두 플레이어 준비 완료</size>\n<size=74><b>"..tostring(frame.countdown).."</b></size>"
        scale=1+.12*math.exp(-(elapsed-toastStart)*8)
    elseif frame.result then
        local result=frame.result
        local outcome=result.outcome
        local title=outcome=="Success" and "영업 성공!" or (outcome=="Failure" and "영업 실패" or "영업 결과")
        local reasons={FATAL_TARGET_ERROR="위험 실행 대상 오류",SUSPICION_LIMIT="의심도 한도 도달",
            MISSION_INCOMPLETE="필수 임무 또는 수습 미완료",BUSINESS_CLOSED="필수 임무와 수습 완료"}
        text="<size=40><b>"..title.."</b></size>\\n<size=22>"..(reasons[result.reason] or "").."</size>"
    elseif frame.phase=="Closed" then
        text="<size=36>영업 마감</size>\\n<size=22>"..tostring((snapshot.metadata or {}).gold or 0).." G</size>"
    elseif frame.phase=="Suspended" then text="<size=34>함께 일시정지</size>"
    elseif frame.phase=="TechnicalAbort" then text="<size=34>연결 중단</size>\n<size=20>이번 판은 기술적 중단으로 처리되었습니다</size>"
    else
        lastCountdown=nil
        if elapsed>=toastUntil and #queue>0 then
            toast=table.remove(queue,1);toastStart=elapsed;toastUntil=elapsed+(toast.style=="Warning" and 2.2 or 1.4)
        end
        if toast and elapsed<toastUntil then
            local color=toast.style=="Warning" and "FFAE80" or (toast.style=="Mission" and "C6B3FF" or "C8FFDF")
            text="<color=#"..color.."><size=32><b>"..toast.text.."</b></size></color>"
            scale=1+.08*math.exp(-(elapsed-toastStart)*8)
        end
    end
    this.Banner.text=text
    this.BannerRoot:SetActive(text~="")
    this.BannerRoot.localScale=vector(scale,scale,1)
end
-- Adapter for FrameworkBootstrap/ClientPresenter; payload is authorized client state.
function this.PresentSnapshot(value)
    if not initialize() then return false,"PRESENTATION_NOT_READY" end
    local nextFrame,reason=director.Apply(value)
    if not nextFrame then return false,reason end
    if snapshot and (snapshot.sessionId~=value.sessionId or snapshot.epoch~=value.epoch) then
        queue={};toast=nil;feedbackIds={};soundAt={}
    end
    snapshot=value;frame=nextFrame;fresh=true;externalMode=true;externalAt=elapsed
    for _,event in ipairs(frame.events) do showEvent(event) end
    return true
end
-- Optional FrameworkBootstrap adapter. Event IDs are required and never replayed.
function this.PresentFeedback(event)
    if type(event)~="table" or type(event.id)~="string" then return false,"INVALID_FEEDBACK" end
    if feedbackIds[event.id] then return true,"ALREADY_SHOWN" end
    if not initialize() or not snapshot or not fresh then return false,"PRESENTATION_NOT_READY" end
    local labels={Rejected="지금은 수행할 수 없습니다",Witness="행동이 목격되었습니다",
        InspectionWarning="검열관 방문 예고",InspectionSearch="검열관 조사 중",
        PingReady="준비",PingExecute="실행",PingHelp="도움",PingWarning="경고",PingCleanup="정리"}
    local label=labels[event.kind]
    if not label then return false,"UNKNOWN_PRESENTATION_EVENT" end
    feedbackIds[event.id]=true
    showEvent({id=event.id,kind=event.kind,text=label,targetId=event.targetId,actorId=event.actorId,style="Warning"})
    return true
end
function this.BindAdapters(adapters)
    adapters.presentScene=this.PresentSnapshot
    adapters.presentFeedback=this.PresentFeedback
    return adapters
end
function this.OnStart()
    if this.Banner then this.Banner.text="" end
    if this.BannerRoot then this.BannerRoot:SetActive(false) end
end
---@param dt number
function this.OnUpdate(dt)
    elapsed=elapsed+dt;loopClock=loopClock+dt
    if not initialize() then return end
    updateCharacters()
    local value,isFresh,selected,distance
    if externalMode then value=snapshot;isFresh=elapsed-externalAt<=3
    elseif runtime and type(runtime.GetPresentationState)=="function" then value,isFresh,selected,distance=runtime.GetPresentationState() end
    fresh=isFresh==true
    director.AdvanceNpcClock(dt,fresh)
    if value and (not snapshot or value.sessionId~=snapshot.sessionId or value.epoch~=snapshot.epoch
        or value.revision>snapshot.revision) then
        local nextFrame=director.Apply(value)
        if snapshot and (snapshot.sessionId~=value.sessionId or snapshot.epoch~=value.epoch) then
            queue={};toast=nil;feedbackIds={};soundAt={}
        end
        snapshot=value
        if nextFrame then
            frame=nextFrame
            if fresh then for _,event in ipairs(frame.events) do showEvent(event) end end
        end
    end
    if frame then
        if not fresh then frame.tasks={} end
        if fresh and not frame.paused then animationTime=animationTime+dt end
        renderStations();renderSelection(selected,distance or math.huge);renderEvidence();renderActors()
        renderBanner()
    end
    if loopClock>=.16 then loopClock=0 end
    renderEffects(dt)
end
function this.OnDestroy()
    for _,view in pairs(props) do release(view) end
    for _,view in pairs(evidenceViews) do release(view) end
    for _,actor in pairs(actors) do for _,view in pairs(actor) do release(view) end end
    for _,e in ipairs(effects) do release(e.view) end
    for _,list in pairs(pools) do for _,entity in ipairs(list) do entity:Destroy() end end
    sources={};pools={};props={};actors={};evidenceViews={};effects={};queue={}
    for _,audio in pairs(sounds) do audio:Stop() end
    sounds={};soundAt={};feedbackIds={}
    allocated=0;alive=0
    if this.Banner then this.Banner.text="" end
end
