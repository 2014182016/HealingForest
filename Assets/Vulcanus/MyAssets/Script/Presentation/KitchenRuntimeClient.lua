-- Client presentation and authenticated command transport for the normal-service test level.
---@class KitchenRuntimeClient: MetaTables
---@type KitchenRuntimeClient: MetaTables
local this = __CREATOR__.new()
local json = nil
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
this.RecipeSelect = __EX_VARIABLE__.component.button()
this.RecipeSelectLabel = __EX_VARIABLE__.component.text()
this.IngredientSelect = __EX_VARIABLE__.component.button()
this.IngredientSelectLabel = __EX_VARIABLE__.component.text()
this.KitchenUse = __EX_VARIABLE__.component.button()
this.KitchenUseLabel = __EX_VARIABLE__.component.text()
this.KitchenTake = __EX_VARIABLE__.component.button()
this.KitchenTakeLabel = __EX_VARIABLE__.component.text()
this.KitchenCancel = __EX_VARIABLE__.component.button()
this.KitchenCancelLabel = __EX_VARIABLE__.component.text()
this.RecipeDetails = __EX_VARIABLE__.component.text()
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
local reasons={OUT_OF_RANGE="작업대에 더 가까이 이동하세요",WORLD_NOT_READY="캐릭터 준비 대기",
HANDS_FULL="소지품을 먼저 내려놓으세요",HANDS_EMPTY="소지품이 없습니다",HANDS_NOT_EMPTY="손을 비워 주세요",
COUNTER_FULL="작업대가 가득 찼습니다",COUNTER_EMPTY="작업대가 비었습니다",STATION_FULL="작업대가 가득 찼습니다",STATION_EMPTY="작업대가 비었습니다",
WRONG_INGREDIENT="재료와 작업대를 확인하세요",WRONG_INGREDIENTS="메뉴·재료·조리 단계를 확인하세요",
WRONG_OR_UNREADY_FOOD="주문과 다른 음식이거나 미완성입니다",MENU_NOT_AVAILABLE="현재 스테이지의 메뉴가 아닙니다",
INGREDIENT_NOT_SUPPLIED="선택한 메뉴의 재료 공급대를 확인하세요",COOK_CONTEXT_LOST="재료 또는 작업대 상태가 바뀌었습니다",
USER_CANCELLED="재료와 진행률을 보존했습니다",CANCELLED_BEFORE_START="작업 시작 전 취소했습니다",
RESOURCE_BUSY="작업 중인 기구입니다",PLAYER_BUSY="진행 중인 작업이 있습니다",
NEED_READY_FOOD="주문에 맞는 완성 음식이 필요합니다",WASH_DIRTY_PLATE="접시는 설거지대로 가져가세요",
SESSION_NOT_ACTIVE="영업 시작을 기다려 주세요",RESOURCE_VERSION_CONFLICT="상태가 바뀌었습니다. 다시 눌러주세요"}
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
        or type(value.metadata.stage)~="table" or type(value.metadata.recipes)~="table" or type(value.metadata.ingredients)~="table"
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
    if pending then notice="이전 요청 결과 확인 중"; return end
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
    if not taskId then
        local station,distance=nearest()
        local id=station and distance<=station.range and state.locks["station:"..station.id]
        local task=id and state.tasks[id]
        if task and task.participantId==p.id then taskId=id end
    end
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
local recipeIndex,ingredientIndex=1,1
local function recipeSelected()
    local menu=state and state.metadata.stage.recipePool or {}
    if recipeIndex>#menu then recipeIndex=1 end
    local id=menu[recipeIndex]
    return id and state.metadata.recipes[id]
end
local function contains(list,value)
    for _,v in ipairs(list or {}) do if v==value then return true end end
    return false
end
local function supplyOptions(station)
    local recipe=recipeSelected();local options={}
    for _,token in ipairs(recipe and recipe.ingredients or {}) do
        if not station or station.kind~="Supply" or contains(station.ingredients,token) then options[#options+1]=token end
    end
    if ingredientIndex>#options then ingredientIndex=1 end
    return options
end
function this.NextRecipe()
    if not state then return end
    recipeIndex=recipeIndex%#state.metadata.stage.recipePool+1;ingredientIndex=1
end
function this.NextIngredient()
    local station=nearest();local options=supplyOptions(station)
    if #options>0 then ingredientIndex=ingredientIndex%#options+1 end
end
local function stationItems(station)
    return station.itemIds or (station.itemId and {station.itemId} or {})
end
local function matchingStep(station,extra,partial)
    local counts,recipeId={},nil
    local function add(item)
        if not item or item.missionId or not item.token or item.quality=="Ready" or (recipeId and item.recipeId~=recipeId) then return false end
        recipeId=item.recipeId;counts[item.token]=(counts[item.token] or 0)+1;return true
    end
    for _,id in ipairs(stationItems(station)) do if not add(state.items[id]) then return nil end end
    if extra and not add(extra) then return nil end
    local recipe=recipeId and state.metadata.recipes[recipeId]
    if not recipe then return nil end
    for _,step in ipairs(recipe.steps) do
        if contains(station.operations,step.operation) then
            local valid=true
            for token,n in pairs(counts) do if not step.inputs[token] or n>step.inputs[token] then valid=false end end
            if not partial then for token,n in pairs(step.inputs) do if counts[token]~=n then valid=false end end end
            if valid then return step,recipe end
        end
    end
end
local function interaction(forcePickup)
    if not state then notice="서버 연결 대기";return end
    local station,distance=nearest()
    if not station or distance>station.range then notice="작업대 가까이로 이동하세요";return end
    local p=state.participants[state.participantId];local held=p.slots[1] or p.slots["1"]
    local item=held and state.items[held];local ids=stationItems(station)
    local versions={{collection="participants",id=p.id,version=p.version},{collection="stations",id=station.id,version=station.version}}
    if item then versions[#versions+1]={collection="items",id=held,version=item.version} end
    for _,id in ipairs(ids) do versions[#versions+1]={collection="items",id=id,version=state.items[id].version} end
    local order=state.orders[station.id]
    if order then versions[#versions+1]={collection="orders",id=order.id,version=order.version} end
    local action="Observe"
    if forcePickup then action="Pickup"
    elseif station.kind=="Supply" then action="Pickup"
    elseif station.kind=="Table" then action=item and "Serve" or "Pickup"
    elseif station.kind=="Trash" then action="Drop"
    elseif station.operations or station.kind=="Wash" then
        if item then action="Drop"
        elseif matchingStep(station,nil,false) or (station.kind=="Wash" and station.itemId) then action="Cook"
        else action="Pickup" end
    end
    local itemId=held
    if action=="Cook" then itemId=ids[1]
    elseif action=="Pickup" and station.kind~="Supply" then itemId=ids[#ids] end
    local commandItem=itemId and state.items[itemId]
    local recipe=recipeSelected();local options=supplyOptions(station)
    send({action=action,autoProcess=action=="Drop",targetId=station.id,itemId=itemId,
        itemVersion=commandItem and commandItem.version,recipeId=recipe and recipe.id,ingredientId=options[ingredientIndex],
        orderId=order and order.id,orderVersion=order and order.version,expectedVersions=versions})
end
function this.Interact() interaction(false) end
function this.Take() interaction(true) end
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
    json = require("cjson")
    if this.ActionGaugeRoot then this.ActionGaugeRoot:SetActive(false) end
    if this.ActionGauge then this.ActionGauge.value=0 end
    if this.PromptRoot then this.PromptRoot:SetActive(false) end
    if this.CancelRoot then this.CancelRoot:SetActive(false) end
    if this.ReadyRoot then this.ReadyRoot:SetActive(false) end
    input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput)
    if this.InteractButton then this.InteractButton.onClick:AddListener(this.Interact) end
    if this.CancelButton then this.CancelButton.onClick:AddListener(this.Cancel) end
    if this.RecipeSelect then this.RecipeSelect.onClick:AddListener(this.NextRecipe) end
    if this.IngredientSelect then this.IngredientSelect.onClick:AddListener(this.NextIngredient) end
    if this.KitchenUse then this.KitchenUse.onClick:AddListener(this.Interact) end
    if this.KitchenTake then this.KitchenTake.onClick:AddListener(this.Take) end
    if this.KitchenCancel then this.KitchenCancel.onClick:AddListener(this.Cancel) end
end
local worldLabels = {}
local stationKeys = {"SupplyA","SupplyB","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4","Wash","Trash","Chair1","Chair2","Chair3","Chair4"}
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
local function renderWorld()
    for _,key in ipairs(stationKeys) do
        local label=worldLabel(key)
        local station=state and state.stations[key]
        local progress=nil
        local fresh=state~=nil and elapsed-lastSnapshot<=3
        if station and fresh and (state.phase=="Running" or state.phase=="Suspended") then
            local taskId=state.locks and state.locks["station:"..key]
            local task=taskId and state.tasks[taskId]
            if task and task.state=="Running" then
                progress=taskProgress(task)
            else
                local food=nil
                for _,id in ipairs(stationItems(station)) do
                    local candidate=state.items[id]
                    if candidate and candidate.actionProgress then food=candidate;break end
                end
                for _,saved in pairs(food and food.actionProgress or {}) do
                    local valid=saved.quality==food.quality and saved.attemptId==food.attemptId and saved.duration>0 and saved.elapsed>0
                    local count=0
                    for id,token in pairs(saved.fingerprint or {}) do
                        count=count+1
                        local member=state.items[id]
                        if not member or member.token~=token or member.location~=key or member.ownerId then valid=false end
                    end
                    if saved.fingerprint and count~=#stationItems(station) then valid=false end
                    if valid then progress=math.max(0,math.min(1,saved.elapsed/saved.duration));break end
                end
            end
        end
        if label then
            label.text=progress~=nil and (compactGauge(progress).." "..tostring(math.floor(progress*100)).."%") or ""
        end
        local ref=this["Status"..key]
        if ref then ref:SetActive(label~=nil and progress~=nil) end
    end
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
    if not station then return "작업대로 이동",false end
    if station.kind=="Supply" then
        local options=supplyOptions(station);local token=options[ingredientIndex]
        return item and "소지품을 먼저 내려놓기" or (token and (state.metadata.ingredients[token].." 꺼내기") or "이 재료통에는 선택 메뉴의 재료가 없어요"),not item and token~=nil
    end
    if station.kind=="Trash" then return "소지 음식 폐기",item~=nil end
    if station.kind=="Table" then
        local order=state.orders[station.id];local recipe=order and state.metadata.recipes[order.recipeId]
        if item then
            local usable=order and order.state=="Active" and item.quality=="Ready" and item.recipeId==order.recipeId
            return usable and (recipe.label.." 서빙") or "주문 메뉴와 완성 여부 확인",usable==true
        end
        return order and order.state=="Served" and "접시 회수" or "완성 음식을 가져오세요",order and order.state=="Served"
    end
    if station.kind=="Wash" then return "접시 씻기",(item and item.quality=="Dirty" and not station.itemId) or (not item and station.itemId~=nil) end
    if station.operations then
        local ids=stationItems(station);local step=matchingStep(station,item,false)
        if item then
            if #ids>=(station.capacity or 1) then return "작업대가 가득 찼어요",false end
            local partial=matchingStep(station,item,true)
            local usable=partial~=nil or (station.kind=="Pass" and #ids==0)
            return step and (step.label.." 시작") or (usable and "재료 내려놓기" or "다른 재료 또는 작업대가 필요해요"),usable
        end
        if step then return step.label.." 시작",true end
        return #ids>0 and "음식 꺼내기" or "재료를 가져오세요",#ids>0
    end
    return "작업대로 이동",false
end
---@param station table|nil
---@param distance number
local function renderHUD(station,distance)
    local fresh=state~=nil and elapsed-lastSnapshot<=3
    local running=fresh and state.phase=="Running"
    local p=state and state.participants[state.participantId];local item=p and heldItem(p)
    local task=p and p.taskId and state.tasks[p.taskId]
    local working=task and task.state=="Running"
    local near=running and station and distance<=station.range
    local hint,usable=actionHint(near and station or nil,item)
    local equipmentId=near and state.locks["station:"..station.id]
    local equipment=equipmentId and state.tasks[equipmentId]
    local cancelTask=working and task or (equipment and equipment.participantId==p.id and equipment)
    if equipment then hint=equipment.label or "조리 중";usable=false end
    if working then hint=task.label or "작업 중";usable=false end
    if pending then hint="요청 확인 중";usable=false end
    -- Removed keyboard callouts and character HUD progress stay hidden.
    showUI("ActionGaugeRoot",false);showUI("PromptRoot",false);showUI("CancelRoot",false)
    if this.ActionGauge then this.ActionGauge.value=0 end
    setText(this.PromptLabel,"")
    if this.KitchenUse then this.KitchenUse.interactable=near and usable and not pending and not working or false end
    if this.KitchenTake then this.KitchenTake.interactable=near and not item and not working and not pending and not equipment and #stationItems(station)>0 or false end
    if this.KitchenCancel then this.KitchenCancel.interactable=running and cancelTask~=nil or false end
    setText(this.KitchenUseLabel,hint);setText(this.KitchenTakeLabel,"꺼내기");setText(this.KitchenCancelLabel,"작업 취소")
    if not state then
        setText(this.Label,"<b>주방 연결 대기</b>");setText(this.TimerLabel,"--:--")
        setText(this.GoldLabel,"-- G");setText(this.RecipeDetails,"메뉴 불러오는 중");return
    end
    local recipe=recipeSelected();local stage=state.metadata.stage
    local options=supplyOptions(station);local ingredient=options[ingredientIndex]
    setText(this.RecipeSelectLabel,"메뉴: "..recipe.label.."  ›")
    setText(this.IngredientSelectLabel,"재료: "..(ingredient and state.metadata.ingredients[ingredient] or "다른 재료통 이용").."  ›")
    local status=running and (item and ("소지: "..(item.label or item.quality)) or "손이 비어 있어요") or
        (({Lobby="동료 스폰 대기",Suspended="일시정지",Closed="영업 마감",TechnicalAbort="세션 중단"})[state.phase] or state.phase)
    if state.phase=="Lobby" and state.metadata.startCountdown then status="시작까지 "..state.metadata.startCountdown.."초" end
    if not fresh then status="서버 연결 확인 중" end
    if elapsed<noticeUntil then status=notice end
    setText(this.Label,"<b>"..tostring(stage.id)..". "..stage.label.."</b>\n<size=15>"..status.."</size>")
    local names={};for token,label in pairs(state.metadata.ingredients) do names[token]=label end
    for _,step in ipairs(recipe.steps) do names[step.output]=step.outputLabel end
    local lines={"<b>"..recipe.label.."</b>  +"..tostring(state.metadata.recipeGold[recipe.id]).." G"}
    for _,step in ipairs(recipe.steps) do
        local inputs={};for token,count in pairs(step.inputs) do inputs[#inputs+1]=(names[token] or token)..(count>1 and ("×"..count) or "") end
        table.sort(inputs)
        local workplaces={}
        for id,s in pairs(state.stations) do if contains(s.operations,step.operation) then workplaces[#workplaces+1]=s.label end end
        table.sort(workplaces)
        lines[#lines+1]="<b>"..step.label.."</b> · "..step.seconds.."초"..(step.mode=="Automatic" and " · 자동" or "")
        lines[#lines+1]="<size=13>"..table.concat(inputs," + ").." → "..step.outputLabel.."\n"..table.concat(workplaces," / ").."</size>"
    end
    lines[#lines+1]="<b>주문</b>"
    for _,id in ipairs(stage.orderTables) do
        local order=state.orders[id];local menu=order and state.metadata.recipes[order.recipeId]
        if menu then lines[#lines+1]="<size=14>"..state.stations[id].label..": "..menu.label.." · "..(({Active="대기",Served="회수",Washing="설거지"})[order.state] or order.state).."</size>" end
    end
    if near then
        local contents={}
        for _,id in ipairs(stationItems(station)) do contents[#contents+1]=state.items[id].label or state.items[id].quality end
        lines[#lines+1]="<size=14>"..station.label..": "..(#contents>0 and table.concat(contents," + ") or "비어 있음").."</size>"
    end
    setText(this.RecipeDetails,table.concat(lines,"\n"))
    local seconds=math.max(0,math.ceil(stage.duration-state.stageTime))
    setText(this.TimerLabel,"<size=15>남은 시간</size>\n<size=42><b>"..string.format("%02d:%02d",math.floor(seconds/60),seconds%60).."</b></size>")
    setText(this.GoldLabel,"<size=14>미션 골드</size>\n<size=30><b>"..state.metadata.gold.." G</b></size>")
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
                local index=1
                for i,id in ipairs(stationItems(station)) do if id==food.id then index=i;break end end
                position = sg.Vector3.New(station.x+(index-1)*.35,station.y+1.575,station.z)
                rotation = sg.Quaternion.New(0,0,0,1)
            end
        end
        local view = foodVisuals[id]
        if position then
            if not view then
                local presentation=this.Presentation and this.Presentation:GetLua()
                local source=presentation and presentation.GetFoodSource and presentation.GetFoodSource(food.recipeId,food.quality,food.visualFamily)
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
    renderWorld()
    renderHUD(station,distance)
end
function this.OnDestroy()
    if input then input.OnButtonAction:RemoveListener(this.OnInput) end
    if this.InteractButton then this.InteractButton.onClick:RemoveListener(this.Interact) end
    if this.CancelButton then this.CancelButton.onClick:RemoveListener(this.Cancel) end
    if this.RecipeSelect then this.RecipeSelect.onClick:RemoveListener(this.NextRecipe) end
    if this.IngredientSelect then this.IngredientSelect.onClick:RemoveListener(this.NextIngredient) end
    if this.KitchenUse then this.KitchenUse.onClick:RemoveListener(this.Interact) end
    if this.KitchenTake then this.KitchenTake.onClick:RemoveListener(this.Take) end
    if this.KitchenCancel then this.KitchenCancel.onClick:RemoveListener(this.Cancel) end
end
