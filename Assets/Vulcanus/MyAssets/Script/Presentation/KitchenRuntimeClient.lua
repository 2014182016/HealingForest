-- Client presentation and authenticated command transport for the normal-service test level.
---@class KitchenRuntimeClient: MetaTables
---@type KitchenRuntimeClient: MetaTables
local this = __CREATOR__.new()
local json = require("cjson")
this.Server = __EX_VARIABLE__.serverScript()
this.Label = __EX_VARIABLE__.component.text()
this.InteractButton = __EX_VARIABLE__.component.button()
this.ReadyButton = __EX_VARIABLE__.component.button()
this.CancelButton = __EX_VARIABLE__.component.button()
this.StatusSupplyA = __EX_VARIABLE__.worldEntity()
this.StatusSupplyB = __EX_VARIABLE__.worldEntity()
this.StatusPrep = __EX_VARIABLE__.worldEntity()
this.StatusStove = __EX_VARIABLE__.worldEntity()
this.StatusPlate = __EX_VARIABLE__.worldEntity()
this.StatusPassNorth = __EX_VARIABLE__.worldEntity()
this.StatusPassSouth = __EX_VARIABLE__.worldEntity()
this.StatusTable1 = __EX_VARIABLE__.worldEntity()
this.StatusTable2 = __EX_VARIABLE__.worldEntity()
this.StatusTable3 = __EX_VARIABLE__.worldEntity()
this.StatusTable4 = __EX_VARIABLE__.worldEntity()
this.StatusWash = __EX_VARIABLE__.worldEntity()
this.StatusTrash = __EX_VARIABLE__.worldEntity()
this.StatusChair1 = __EX_VARIABLE__.worldEntity()
this.StatusChair2 = __EX_VARIABLE__.worldEntity()
this.StatusChair3 = __EX_VARIABLE__.worldEntity()
this.StatusChair4 = __EX_VARIABLE__.worldEntity()
---@type table|nil
local state = nil
---@type table|nil
local pending = nil
---@type sg.InputService|nil
local input = nil
local sequence, elapsed, poll, lastSnapshot = 0, 0, 0, 0
local notice = "서버 연결 중 · 서로 다른 사용자 2명이 필요합니다"
local qualities={Raw="채소",Chopped="손질한 채소",Cooked="익힌 수프",Ready="완성 수프",Dirty="더러운 접시",Clean="깨끗한 접시"}
local reasons={OUT_OF_RANGE="작업대에 더 가까이 이동하세요",WORLD_NOT_READY="캐릭터 준비 대기",
HANDS_FULL="손에 든 물건을 먼저 내려놓으세요",HANDS_EMPTY="소지품이 없습니다",COUNTER_FULL="인계대가 가득 찼습니다",
COUNTER_EMPTY="인계대가 비어 있습니다",WRONG_INGREDIENT="재료 단계를 확인하세요: 채소 → 손질 → 조리 → 플레이팅",
RESOURCE_BUSY="다른 작업이 사용 중입니다",PLAYER_BUSY="진행 중인 작업을 끝내거나 T로 취소하세요",
NEED_READY_FOOD="플레이팅한 수프가 필요합니다",WASH_DIRTY_PLATE="더러운 접시는 설거지대로 가져가세요",
SESSION_NOT_ACTIVE="두 사용자 모두 V로 준비 완료하세요",RESOURCE_VERSION_CONFLICT="상태가 바뀌었습니다. 확인 후 다시 눌러주세요"}
local function nearest()
    local player=this.serviceApi.playerService.localPlayer
    if not state or not player or not player.character then return nil,math.huge end
    local p=player.character.position
    local best,distance=nil,math.huge
    local usable,usableDistance=nil,math.huge
    for _, station in pairs(state.stations) do
        local value=math.sqrt((p.x-station.x)^2+(p.z-station.z)^2)
        if value<distance or (value==distance and best and station.id<best.id) then best,distance=station,value end
        if station.kind~="Observe" and value<=station.range and
            (value<usableDistance or (value==usableDistance and usable and station.id<usable.id)) then
            usable,usableDistance=station,value
        end
    end
    if usable then return usable,usableDistance end
    return best,distance
end
local function apply(payload,resultPayload,hello)
    local ok,value=pcall(json.decode,payload)
    if not ok or type(value)~="table" or type(value.sessionId)~="string" or type(value.revision)~="number"
        or type(value.participants)~="table" or type(value.items)~="table" or type(value.stations)~="table"
        or type(value.orders)~="table" or type(value.tasks)~="table"
        or not value.participants[value.participantId] then return end
    if state and state.sessionId~=value.sessionId then return end
    if not state and not hello then return end
    lastSnapshot=elapsed
    if not state then notice="연결 완료 · 두 사용자 모두 V로 준비하세요" end
    if not state or value.revision>state.revision then
        if state and state.epoch~=value.epoch then pending=nil end
        state=value
    end
    local valid,result=pcall(json.decode,resultPayload)
    if valid and type(result)=="table" and pending and result.sessionId==state.sessionId
        and result.epoch==pending.epoch and result.commandId==pending.commandId then
        pending=nil
        notice=result.status.." · "..(reasons[result.reason] or tostring(result.reason or ""))
    end
end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Welcome(payload,result) apply(payload,result,true) end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Snapshot(payload,result) apply(payload,result,false) end
local function send(c)
    if not state or elapsed-lastSnapshot>3 then notice="서버 상태 재확인 중"; return end
    if pending then notice="이전 요청 결과 확인 중 (G: 같은 요청 재전송)"; return end
    sequence=sequence+1
    c.sessionId=state.sessionId; c.epoch=state.epoch; c.commandId=sequence
    pending=c
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
end
function this.Ready()
    if this.Server and state then this.scriptObject:CallServer(this.Server,"Ready") end
end
function this.Cancel()
    if not state then return end
    local p=state.participants[state.participantId]
    local taskId=p.taskId
    if not taskId and pending and pending.action=="Cook" then
        taskId=#state.participantId..":"..state.participantId..":"..pending.epoch..":"..pending.commandId
        pending=nil -- cancellation has its own command ID; tombstone covers an unacknowledged start.
    end
    if taskId then send({action="CancelTask",taskId=taskId,expectedVersions={}}) end
end
function this.Interact()
    if not state then notice="서버 연결 대기"; return end
    local station,distance=nearest()
    if not station or distance>station.range then notice="작업대 가까이에서 F를 누르세요"; return end
    local p=state.participants[state.participantId]
    local itemId=p.slots[1] or p.slots["1"]
    local item=itemId and state.items[itemId]
    local versions={{collection="participants",id=p.id,version=p.version},{collection="stations",id=station.id,version=station.version}}
    if item then versions[#versions+1]={collection="items",id=item.id,version=item.version} end
    if station.itemId then local food=state.items[station.itemId]; versions[#versions+1]={collection="items",id=food.id,version=food.version} end
    local order=state.orders[station.id]
    if order then versions[#versions+1]={collection="orders",id=order.id,version=order.version} end
    local action="Observe"
    if station.kind=="Supply" then action="Pickup"
    elseif station.kind=="Pass" then action=item and "Drop" or "Pickup"
    elseif station.kind=="Trash" then action="Drop"
    elseif station.kind=="Table" then action=item and "Serve" or "Pickup"
    elseif station.kind~="Observe" then action="Cook" end
    send({action=action,targetId=station.id,itemId=itemId,itemVersion=item and item.version,
        orderId=order and order.id,orderVersion=order and order.version,expectedVersions=versions})
end
function this.Retry()
    if pending and this.Server then this.scriptObject:CallServer(this.Server,"Command",json.encode(pending)) end
end
---@param action string
---@param buttonState sg.ButtonState
function this.OnInput(action,buttonState)
    if buttonState~=sg.ButtonState.Press then return end
    if action=="Custom Interaction" then this.Interact()
    elseif action=="AdditionalAction1" then this.Cancel()
    elseif action=="AdditionalAction2" then this.Ready()
    elseif action=="AdditionalAction4" then this.Retry() end
end
function this.OnStart()
    input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput)
    if this.InteractButton then this.InteractButton.onClick:AddListener(this.Interact) end
    if this.ReadyButton then this.ReadyButton.onClick:AddListener(this.Ready) end
    if this.CancelButton then this.CancelButton.onClick:AddListener(this.Cancel) end
end
local worldLabels = {}
local stationKeys = {"SupplyA","SupplyB","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4","Wash","Trash","Chair1","Chair2","Chair3","Chair4"}
local stepNames = {"재료 꺼내기","손질","화구 조리","플레이팅","동료 인계","서빙"}
local needs = {Prep="채소 필요",Cook="손질한 채소 필요",Plate="익힌 수프 필요",Wash="더러운 접시 필요"}
local function heldItem(p)
    local id=p.slots[1] or p.slots["1"]
    return id and state.items[id]
end
local function worldLabel(key)
    if worldLabels[key] then return worldLabels[key] end
    local ref=this["Status"..key]
    if not ref then return nil end
    local objectFound,object=ref:CastByType(typeof(sg.WorldObject))
    if not objectFound or not object then return nil end
    local found,label=object:GetComponentByType(typeof(sg.TextMeshPro))
    if found and label then worldLabels[key]=label; return label end
    return nil
end
local function renderWorld(selected,distance)
    for _,key in ipairs(stationKeys) do
        local label=worldLabel(key)
        local station=state and state.stations[key]
        if label and station then
            local detail,color="대기","FFFFFF"
            if station.kind=="Supply" then detail="채소 꺼내기"
            elseif needs[station.kind] then detail=needs[station.kind]
            elseif station.kind=="Pass" then
                local food=station.itemId and state.items[station.itemId]
                detail=food and ((qualities[food.quality] or food.quality).." · 인수 대기") or "비어 있음 · 음식 놓기"
                if food then color="8CFFD0" end
            elseif station.kind=="Table" then
                local order=state.orders[key]
                detail=order and ({Active="수프 주문 · 서빙",Served="서빙 완료 · 접시 회수",Washing="접시 설거지 대기"})[order.state] or "주문 없음"
                if order and order.state=="Served" then color="8CFFD0" end
            elseif station.kind=="Trash" then detail="소지 음식 폐기"
            elseif station.kind=="Observe" then detail="식탁 "..key:sub(-1).."에서 서빙" end
            local taskId=state.locks and state.locks["station:"..key]
            local task=taskId and state.tasks[taskId]
            if task and task.state=="Running" then
                local remaining=math.max(0,task.finishAt-state.stageTime)
                local progress=math.floor(math.max(0,math.min(1,1-remaining/task.duration))*100)
                local owner=state.participants[task.participantId]
                detail=string.format("%s %d%% · %.1f초",owner and owner.role or "",progress,remaining)
                color="FFD66B"
            end
            local prefix=""
            if elapsed-lastSnapshot>3 then detail="상태 수신 대기"; color="AAAAAA"
            elseif state.phase~="Running" then detail=state.phase=="Lobby" and "V 준비 후 이용" or "현재 이용 중지"; color="AAAAAA"
            elseif selected and selected.id==key and distance<=station.range then
                prefix="[F] "; color="FFD66B"
            end
            label.text="<color=#"..color.."><b>"..prefix..station.label.."</b>\n"..detail.."</color>"
        elseif label then label.text=key.."\n서버 연결 대기" end
    end
end
-- Derive all remaining steps from one actual soup, never combine different items.
local function objective()
    local best,tracked=1,nil
    for _,food in pairs(state.items) do
        local step=0
        if food.recipeId=="VegetableSoup" and food.location~="Discarded" then
            if food.location=="Consumed" then
                if food.quality=="Ready" and food.handedOff then step=7 end
            else
                step=({Raw=2,Chopped=3,Cooked=4,Ready=food.handedOff and 6 or 5})[food.quality] or 0
            end
        end
        if step>best or (step==best and tracked and food.id<tracked.id) then best,tracked=step,food end
    end
    local remaining={}
    for index=best,6 do remaining[#remaining+1]=stepNames[index] end
    local location=""
    if tracked and best<7 then
        local owner=tracked.ownerId and state.participants[tracked.ownerId]
        local counter=state.stations[tracked.location]
        location=owner and (" · "..owner.role.." 소지") or (counter and (" · "..counter.label) or "")
    end
    return best,table.concat(remaining," → "),location,tracked
end
---@param dt number
function this.OnUpdate(dt)
    elapsed=elapsed+dt; poll=poll+dt
    if poll<0.2 then return end
    if this.Server and math.floor(elapsed)~=math.floor(elapsed-poll) then
        this.scriptObject:CallServer(this.Server,state and "Poll" or "Hello")
    end
    poll=0
    local station,distance=nearest()
    renderWorld(station,distance)
    if not this.Label then return end
    local rows={"<b>테스트 미션 · 채소 수프 조리 → 동료 인계 → 서빙</b>"}
    if state then
        local p=state.participants[state.participantId]
        local item=heldItem(p)
        local step,remaining,location,tracked=objective()
        local nextAction=stepNames[step] or "협동 서빙 1회 완료!"
        if step==5 and tracked and tracked.location~="Carried" then nextAction="다른 플레이어가 인계대에서 수프 집기" end
        if item and item.quality=="Dirty" then nextAction="설거지대에서 접시 씻기" end
        if state.phase~="Running" then nextAction=state.metadata.notice or "두 사용자 모두 V로 준비 완료" end
        rows[#rows+1]="<color=#FFD66B>지금: "..nextAction..location.."</color>"
        rows[#rows+1]=step==7 and "<color=#8CFFD0>미션 완료 1/1 · 계속 서빙하거나 접시를 정리하세요</color>" or ("남은 순서: "..remaining)
        local readiness={}
        for _,other in pairs(state.participants) do readiness[#readiness+1]=other.role..(other.ready and " 준비완료" or " 준비대기") end
        table.sort(readiness)
        rows[#rows+1]=p.role.." · "..math.max(0,300-math.floor(state.stageTime)).."초 남음 · 소지: "..(item and (qualities[item.quality] or item.quality) or "빈손").." · "..table.concat(readiness," / ")
        rows[#rows+1]=station and string.format("%s%s · %.1fm",distance<=station.range and "[F] " or "접근: ",station.label,distance) or "작업대 가까이 이동하세요"
    else rows[#rows+1]="서버 연결 대기 · 서로 다른 사용자 2명 필요" end
    rows[#rows+1]="<size=14>F 사용 · T 작업 취소 · V 준비 · G 요청 재확인 | "..(elapsed-lastSnapshot>3 and "상태 수신 대기" or notice).."</size>"
    this.Label.text=table.concat(rows,"\n")
end
function this.OnDestroy()
    if input then input.OnButtonAction:RemoveListener(this.OnInput) end
    if this.InteractButton then this.InteractButton.onClick:RemoveListener(this.Interact) end
    if this.ReadyButton then this.ReadyButton.onClick:RemoveListener(this.Ready) end
    if this.CancelButton then this.CancelButton.onClick:RemoveListener(this.Cancel) end
end
