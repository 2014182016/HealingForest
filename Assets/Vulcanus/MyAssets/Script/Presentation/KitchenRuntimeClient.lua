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
this.TimerLabel = __EX_VARIABLE__.component.text()
this.PromptLabel = __EX_VARIABLE__.component.text()
this.PromptRoot = __EX_VARIABLE__.uiEntity()
this.ReadyRoot = __EX_VARIABLE__.uiEntity()
this.CancelRoot = __EX_VARIABLE__.uiEntity()
this.GoldLabel = __EX_VARIABLE__.component.text()
this.FoodRaw = __EX_VARIABLE__.worldEntity()
this.FoodChopped = __EX_VARIABLE__.worldEntity()
this.FoodCooked = __EX_VARIABLE__.worldEntity()
this.FoodReady = __EX_VARIABLE__.worldEntity()
this.FoodDirty = __EX_VARIABLE__.worldEntity()
this.ActionGauge = __EX_VARIABLE__.component.slider()
this.ActionGaugeRoot = __EX_VARIABLE__.uiEntity()
this.Presentation = __EX_VARIABLE__.clientScript()
---@type table|nil
local state = nil
---@type table|nil
local pending = nil
---@type table|nil
local lastCommand = nil
---@type string|nil
local lastObservedTaskId = nil
---@type number
local noticeUntil = 0
---@type sg.InputService|nil
local input = nil
local sequence, elapsed, poll, lastSnapshot = 0, 0, 0, 0
local rewardToastUntil, rewardToastGold = 0, 0
local notice = "서버 연결 중 · 서로 다른 사용자 2명이 필요합니다"
local qualities={Raw="채소",Chopped="손질한 채소",Cooked="익힌 수프",Ready="완성 수프",Dirty="더러운 접시",Clean="깨끗한 접시"}
local reasons={OUT_OF_RANGE="작업대에 더 가까이 이동하세요",WORLD_NOT_READY="캐릭터 준비 대기",
HANDS_FULL="손에 든 물건을 먼저 내려놓으세요",HANDS_EMPTY="소지품이 없습니다",COUNTER_FULL="인계대가 가득 찼습니다",
COUNTER_EMPTY="인계대가 비어 있습니다",WRONG_INGREDIENT="재료 단계를 확인하세요: 채소 → 손질 → 조리 → 플레이팅",
USER_CANCELLED="재료를 보존하고 취소했습니다",CANCELLED_BEFORE_START="작업 시작 전 취소했습니다",
RESOURCE_BUSY="다른 작업이 사용 중입니다",PLAYER_BUSY="진행 중인 작업을 끝내거나 T로 취소하세요",
NEED_READY_FOOD="플레이팅한 수프가 필요합니다",WASH_DIRTY_PLATE="더러운 접시는 설거지대로 가져가세요",
SESSION_NOT_ACTIVE="두 플레이어 스폰 후 자동으로 시작합니다",RESOURCE_VERSION_CONFLICT="상태가 바뀌었습니다. 확인 후 다시 눌러주세요"}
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
        or type(value.metadata)~="table" or type(value.metadata.recipeGold)~="table"
        or type(value.metadata.gold)~="number" or type(value.metadata.completedServiceMissions)~="number"
        or not value.participants[value.participantId] then return end
    if state and state.sessionId~=value.sessionId then return end
    if not state and not hello then return end
    lastSnapshot=elapsed
    if not state then notice="연결 완료 · 동료의 스폰을 기다립니다" end
    if not state or value.revision>state.revision then
        if state and state.epoch~=value.epoch then pending=nil; lastCommand=nil; lastObservedTaskId=nil end
        local reward=value.metadata.lastMissionReward
        local previous=state and state.metadata.lastMissionReward
        if state and reward and (not previous or previous.id~=reward.id) then
            rewardToastGold=reward.gold; rewardToastUntil=elapsed+2.5
        end
        state=value
    end
    local valid,result=pcall(json.decode,resultPayload)
    if valid and type(result)=="table" and pending and result.sessionId==state.sessionId
        and result.epoch==pending.epoch and result.commandId==pending.commandId then
        pending=nil
        notice=result.status.." · "..(reasons[result.reason] or tostring(result.reason or ""))
        noticeUntil=elapsed+4
        this.scriptObject:Log("[HF EXCEPTION CLIENT] "..state.participants[state.participantId].role.." #"..tostring(result.commandId).." "..notice.." revision="..tostring(state.revision))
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
    pending=c; lastCommand=c
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
end
function this.Cancel()
    if not state or elapsed-lastSnapshot>3 then return end
    if pending and pending.action=="CancelTask" then this.Retry(); return end
    local p=state.participants[state.participantId]
    local taskId=p.taskId
    if not taskId and pending and (pending.action=="Cook" or pending.autoProcess==true) then
        -- Match ActionTaskService.MakeId even when JSON decodes integer fields as floats.
        taskId=string.format("%d:%s:%.0f:%.0f",#state.participantId,state.participantId,pending.epoch,pending.commandId)
    end
    if taskId then
        -- Snapshot can reveal the running task before its command reply arrives.
        -- Cancellation must supersede that pending request; authority remains on the server.
        pending=nil
        send({action="CancelTask",taskId=taskId,expectedVersions={}})
    end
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
    elseif station.kind~="Observe" then
        local placed=station.itemId and state.items[station.itemId]
        local required={Prep="Raw",Cook="Chopped",Plate="Cooked",Wash="Dirty"}
        if item then action="Drop"
        elseif placed and placed.quality==required[station.kind] then action="Cook"
        else action="Pickup" end
    end
    if action=="Cook" then itemId=station.itemId; item=itemId and state.items[itemId] end
    local required={Prep="Raw",Cook="Chopped",Plate="Cooked",Wash="Dirty"}
    send({action=action,autoProcess=action=="Drop" and item~=nil and item.quality==required[station.kind],
        targetId=station.id,itemId=itemId,itemVersion=item and item.version,
        orderId=order and order.id,orderVersion=order and order.version,expectedVersions=versions})
end
function this.Retry()
    local command=pending or lastCommand
    if not state or not command or not this.Server then return end
    if command.sessionId~=state.sessionId or command.epoch~=state.epoch then return end
    -- Re-query exactly the same command, including after its first acknowledgement.
    pending=command
    this.scriptObject:CallServer(this.Server,"Command",json.encode(command))
end
---@param action string
---@param buttonState sg.ButtonState
function this.OnInput(action,buttonState)
    if buttonState~=sg.ButtonState.Press then return end
    if action=="Custom Interaction" then this.Interact()
    elseif action=="AdditionalAction1" then this.Cancel()
    elseif action=="AdditionalAction4" then this.Retry() end
end
function this.OnStart()
    if this.ActionGaugeRoot then this.ActionGaugeRoot:SetActive(false) end
    if this.ActionGauge then this.ActionGauge.value=0 end
    if this.PromptRoot then this.PromptRoot:SetActive(false) end
    if this.CancelRoot then this.CancelRoot:SetActive(false) end
    if this.ReadyRoot then this.ReadyRoot:SetActive(false) end
    input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput)
    if this.InteractButton then this.InteractButton.onClick:AddListener(this.Interact) end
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
-- Presentation only: progress never completes a server task.
---@param task table
---@return number, number
local function taskProgress(task)
    local displayTime=state.stageTime
    if state.phase=="Running" and elapsed-lastSnapshot<=3 then displayTime=displayTime+math.min(.2,elapsed-lastSnapshot) end
    local remaining=math.max(0,task.finishAt-displayTime)
    local ratio=math.max(0,math.min(1,1-remaining/math.max(task.duration,0.01)))
    return ratio,remaining
end
---@param ratio number
---@return string
local function compactGauge(ratio)
    local filled=math.floor(ratio*12)
    return "<color=#8CFFD0>"..string.rep("|",filled).."</color><color=#566960>"..string.rep("|",12-filled).."</color>"
end
local function renderWorld(selected,distance)
    for _,key in ipairs(stationKeys) do
        local label=worldLabel(key)
        local station=state and state.stations[key]
        if label and station then
            local detail,color="대기","FFFFFF"
            if station.kind=="Supply" then detail="채소 꺼내기"
            elseif needs[station.kind] then
                local food=station.itemId and state.items[station.itemId]
                detail=food and ((qualities[food.quality] or food.quality).." · 작업대 위") or "비어 있음 · 음식 놓기"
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
                local progress=taskProgress(task)
                local owner=state.participants[task.participantId]
                detail=string.format("%s %s",owner and owner.role or "",compactGauge(progress))
                color="FFD66B"
            end
            local prefix=""
            if elapsed-lastSnapshot>3 then detail="상태 수신 대기"; color="AAAAAA"
            elseif state.phase~="Running" then detail=state.phase=="Lobby" and "자동 시작 대기" or "현재 이용 중지"; color="AAAAAA"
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
        if food.recipeId==state.metadata.serviceRecipeId and food.location~="Discarded" and food.location~="Consumed" then
            step=({Raw=2,Chopped=3,Cooked=4,Ready=food.handedOff and 6 or 5})[food.quality] or 0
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
---@param label sg.TextMeshProUGUI|nil
---@param value string
local function setText(label,value)
    if label and label.text~=value then label.text=value end
end
local visible={}
---@param key string
---@param show boolean
local function showUI(key,show)
    if this[key] and visible[key]~=show then this[key]:SetActive(show); visible[key]=show end
end
---@param station table|nil
---@param item table|nil
---@return string, boolean
local function actionHint(station,item)
    if not station then return "",false end
    local kind=station.kind
    if kind=="Supply" then return item and "먼저 소지품을 내려놓으세요" or "채소 꺼내기",not item end
    if kind=="Pass" then
        if item then return station.itemId and "인계대가 가득 찼어요" or "음식 내려놓기",not station.itemId end
        return station.itemId and "음식 인수하기" or "인계대가 비어 있어요",station.itemId~=nil
    end
    if kind=="Trash" then return item and "소지 음식 폐기" or "소지품이 없어요",item~=nil end
    if kind=="Table" then
        local order=state.orders[station.id]
        if item then
            local usable=item.quality=="Ready" and order and order.state=="Active"
            return usable and "수프 서빙하기" or "완성 수프와 진행 중인 주문이 필요해요",usable==true
        end
        local usable=order and order.state=="Served"
        return usable and "접시 회수하기" or "서빙할 수프를 가져오세요",usable==true
    end
    local required={Prep="Raw",Cook="Chopped",Plate="Cooked",Wash="Dirty"}
    local actions={Prep="채소 손질하기",Cook="수프 조리하기",Plate="플레이팅하기",Wash="접시 씻기"}
    if required[kind] then
        if item then return station.itemId and "작업대가 가득 찼어요" or (item.quality==required[kind] and ("내려놓고 "..actions[kind]) or "음식 내려놓기"),station.itemId==nil end
        local placed=station.itemId and state.items[station.itemId]
        if not placed then return "먼저 재료를 가져와 내려놓으세요",false end
        return placed.quality==required[kind] and actions[kind] or "음식 집어 들기",true
    end
    return "가까운 작업대를 이용하세요",false
end
---@param station table|nil
---@param distance number
local function renderHUD(station,distance)
    local fresh=state~=nil and elapsed-lastSnapshot<=3
    local running=fresh and state.phase=="Running"
    local p=state and state.participants[state.participantId]
    local item=p and heldItem(p)
    local task=p and p.taskId and state.tasks[p.taskId]
    local working=task~=nil and task.state=="Running"
    if working then lastObservedTaskId=task.id
    elseif lastObservedTaskId then
        local previousTask=state.tasks[lastObservedTaskId]
        if previousTask and previousTask.state~="Running" then
            notice=previousTask.state=="Cancelled" and ("작업 취소 · "..(reasons[previousTask.reason] or tostring(previousTask.reason or ""))) or "작업 완료"
            noticeUntil=elapsed+4
            this.scriptObject:Log("[HF EXCEPTION CLIENT] task "..previousTask.state.." "..tostring(previousTask.reason or ""))
            lastObservedTaskId=nil
        end
    end
    local near=running and station~=nil and station.kind~="Observe" and distance<=station.range
    local hint,usable=actionHint(near and station or nil,item)
    local locked=near and state.locks and state.locks["station:"..station.id]
    if locked and not working then hint="다른 작업이 진행 중이에요"; usable=false end
    if pending then hint="요청 확인 중 · G 재확인"; usable=false end
    if working then hint="작업 진행 중 · T 취소"; usable=false end
    local workItem=item or (near and station.itemId and state.items[station.itemId])
    local saved=near and usable and not working and workItem and workItem.actionProgress
        and workItem.actionProgress["Cook:"..station.kind]
    local resumable=saved and saved.quality==workItem.quality and saved.attemptId==workItem.attemptId
        and saved.duration>0 and saved.elapsed>0
    if resumable then hint="이어서 "..hint.." · 진행률 저장됨" end
    local gaugeVisible=running and (working or resumable)
    showUI("ActionGaugeRoot",gaugeVisible==true)
    if this.ActionGauge then
        local progress=0
        if running and working then progress=taskProgress(task)
        elseif running and resumable then progress=math.max(0,math.min(1,saved.elapsed/saved.duration)) end
        this.ActionGauge.value=progress
    end
    showUI("PromptRoot",near==true)
    showUI("CancelRoot",running and (working or (pending~=nil and (pending.action=="Cook" or pending.autoProcess==true))))
    if this.InteractButton then this.InteractButton.interactable=near and usable and not pending and not working or false end
    if this.CancelButton then this.CancelButton.interactable=running and (working or (pending~=nil and (pending.action=="Cook" or pending.autoProcess==true))) or false end
    setText(this.PromptLabel,near and ("<b>"..(usable and "[ F ]  " or "")..station.label.."</b>\n<size=18>"..hint.."</size>") or "")
    if not state then
        setText(this.Label,"<b>채소 수프</b>\n<size=15>연결 대기</size>\n<size=15><color=#927046>보상 확인 중</color></size>")
        setText(this.TimerLabel,"<size=15>남은 시간</size>\n<size=42><b>--:--</b></size>")
        setText(this.GoldLabel,"<size=14>미션 골드</size>\n<size=30><b>-- G</b></size>")
        return
    end
    local step,_,_,tracked=objective()
    local nextAction=stepNames[step] or "재료 꺼내기"
    if step==5 and tracked and tracked.location~="Carried" then nextAction="동료 인수" end
    if running and working then
        local activeStation=state.stations[task.stationId]
        local actionNames={Prep="손질 중",Cook="조리 중",Plate="플레이팅 중",Wash="설거지 중"}
        nextAction=activeStation and actionNames[activeStation.kind] or "작업 중"
    end
    if state.phase=="Suspended" then nextAction="일시정지" end
    if state.phase=="Lobby" then
        local count=state.metadata.startCountdown
        nextAction=count and ("게임 시작까지 "..tostring(count).."초") or "동료 스폰 대기"
    end
    if state.phase=="Closed" then nextAction="영업 마감" end
    if state.phase=="TechnicalAbort" then nextAction="세션 중단" end
    if not fresh then nextAction="연결 확인 중" end
    if fresh and elapsed<rewardToastUntil then nextAction="미션 완료!" end
    if fresh and elapsed<noticeUntil then nextAction=notice end
    local recipeId=state.metadata.serviceRecipeId or "VegetableSoup"
    local reward=state.metadata.recipeGold[recipeId]
    local rewardText=reward and ("+"..tostring(reward).." G") or "보상 미설정"
    setText(this.Label,"<b>채소 수프</b>\n<size=15>"..nextAction.."</size>\n<size=15><color=#927046>"..rewardText.."  ·  완료 "..tostring(state.metadata.completedServiceMissions).."</color></size>")
    local seconds=math.max(0,math.ceil(300-state.stageTime))
    local color=seconds<=30 and "FF8C78" or (seconds<=60 and "FFD178" or "FFF5DB")
    local clockState=({Lobby="시작 대기",Running=seconds<=30 and "마감 임박!" or "남은 시간",TechnicalAbort="세션 중단",Closed="영업 종료"})[state.phase] or "일시정지"
    if not fresh then clockState="연결 확인 중"; color="B8C8C0" end
    local clockText=string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
    if fresh and state.phase=="Lobby" then
        local count=state.metadata.startCountdown
        clockState=count and "게임 시작까지" or "플레이어 스폰 대기"
        clockText=count and tostring(count) or "--"
    end
    setText(this.TimerLabel,"<size=15>"..clockState.."</size>\n<color=#"..color.."><size=42><b>"..clockText.."</b></size></color>")
    local gain=fresh and elapsed<rewardToastUntil and ("<size=14>  +"..tostring(rewardToastGold).."</size>") or ""
    setText(this.GoldLabel,"<size=14>미션 골드</size>\n<size=30><b>"..tostring(state.metadata.gold).." G</b></size>"..gain)
end
-- Authorized read-only snapshot for the local presentation companion.
function this.GetPresentationState()
    local station,distance=nearest()
    return state,state~=nil and elapsed-lastSnapshot<=3,station,distance
end
-- World models are projections of server-owned food IDs, never pickup authority.
---@type table<string, table>
local foodVisuals = {}
local function updateFoodVisuals()
    if not state then return end
    local characters = {}
    for _, player in ipairs(this.serviceApi.playerService:GetPlayers()) do
        if player.character then characters[tostring(player.userId)] = player.character end
    end
    local wanted = {}
    for id, food in pairs(state.items) do
        if food.location ~= "Consumed" and food.location ~= "Discarded" then wanted[id] = food end
    end
    for id, order in pairs(state.orders) do
        if order.state == "Served" then wanted["plate:"..id] = {quality="Dirty",location=id} end
    end
    for id, view in pairs(foodVisuals) do
        local food = wanted[id]
        if not food or food.quality ~= view.quality or food.recipeId ~= view.recipeId then
            view.entity:SetActive(false)
            view.entity:Destroy()
            foodVisuals[id] = nil
        end
    end
    for id, food in pairs(wanted) do
        local position, rotation
        local character = food.ownerId and characters[food.ownerId]
        if character then
            local p, forward = character.position, character.forward
            position = sg.Vector3.New(p.x+forward.x*0.7,p.y+0.85,p.z+forward.z*0.7)
            rotation = character.rotation
        elseif not food.ownerId then
            local station = state.stations[food.location]
            if station then
                position = sg.Vector3.New(station.x,station.y+1.575,station.z)
                rotation = sg.Quaternion.New(0,0,0,1)
            end
        end
        local view = foodVisuals[id]
        if position then
            if not view then
                local presentation=this.Presentation and this.Presentation:GetLua()
                local source=presentation and presentation.GetFoodSource and presentation.GetFoodSource(food.recipeId,food.quality)
                source=source or this["Food"..food.quality]
                local entity = source and this.serviceApi.world:Instantiate(source,position,rotation)
                if entity then
                    view = {entity=entity,quality=food.quality,recipeId=food.recipeId,bornAt=elapsed}
                    foodVisuals[id] = view
                end
            end
            if view then
                view.entity:SetActive(true)
                local age=elapsed-view.bornAt
                local lift=age<.3 and math.sin(age/.3*math.pi)*.12 or 0
                view.entity:SetTransform(sg.Vector3.New(position.x,position.y+lift,position.z),rotation)
            end
        elseif view then view.entity:SetActive(false) end
    end
end
---@param dt number
function this.OnUpdate(dt)
    elapsed=elapsed+dt; poll=poll+dt
    updateFoodVisuals()
    if poll<0.2 then return end
    if this.Server and math.floor(elapsed)~=math.floor(elapsed-poll) then
        this.scriptObject:CallServer(this.Server,state and "Poll" or "Hello")
    end
    poll=0
    local station,distance=nearest()
    renderWorld(station,distance)
    renderHUD(station,distance)
end
function this.OnDestroy()
    if input then input.OnButtonAction:RemoveListener(this.OnInput) end
    if this.InteractButton then this.InteractButton.onClick:RemoveListener(this.Interact) end
    if this.CancelButton then this.CancelButton.onClick:RemoveListener(this.Cancel) end
end
