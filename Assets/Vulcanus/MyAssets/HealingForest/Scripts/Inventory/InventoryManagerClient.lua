local cjson = require("cjson")
local this = __CREATOR__.new()
local Type = sg.Type

local serviceApi
local playerService
local inventoryCallbacks = {}
local collectedItems = {}
local quickSlotPayloads = {}
local inventoryPayloads = {}
local itemEquipTimes = {}
local itemUseRequestFlags = {}
local serverScriptVo = nil
local scriptObject = nil
local initItemSlotStateDatas = nil

--this.QuickSlotMaxCount = __EX_VARIABLE__.int(10)
local quickSlotMaxCount = 10

local function Log(message)
    if scriptObject == nil then
        return
    end

    scriptObject:Log(message)
end


local function isLocalPlayer(player)
    return player and player.isLocalPlayer ~= false
end

local function getRoomElapsedTime()
    if serviceApi ~= nil and serviceApi.room ~= nil then
        return serviceApi.room.elapsedTime or 0
    end

    return 0
end

-- 사용 요청 중복 방지 플래그. instanceId 기준(같은 itemID 라도 다른 묶음은 별개로 취급한다).
local function clearItemUseRequestFlag(instanceId)
    if instanceId == nil then
        return
    end

    itemUseRequestFlags[instanceId] = nil
end

local function setItemUseRequestFlag(item)
    if item == nil or item.instanceId == nil then
        return false
    end

    itemUseRequestFlags[item.instanceId] = true

    --scriptObject:Log("SetItemReqeust "..tostring(item.itemId).." instance="..tostring(item.instanceId))

    return true
end

local function createPayload(item)
    if item == nil then
        return nil
    end

    return {
        item = item,
        instanceId = item.instanceId,
        itemId = item.itemId,
    }
end

local function requestItemSlotChange(item, slotIndex, item2, slotIndex2)
    if item == nil or playerService == nil or playerService.localPlayer == nil then
        return
    end

    if item2 == nil then
        scriptObject:CallServer(serverScriptVo, "OnItemSlotChange", item, slotIndex)
        return
    end

    scriptObject:CallServer(serverScriptVo, "OnItemSlotSwap", item, slotIndex, item2, slotIndex2)
end

local function findPayloadByItem(item)
    if item == nil then
        return nil
    end

    for i = 1, quickSlotMaxCount do
        local payload = quickSlotPayloads[i]
        if payload ~= nil and payload.item == item then
            return payload
        end
    end

    for i = 1, #inventoryPayloads do
        local payload = inventoryPayloads[i]
        if payload ~= nil and payload.item == item then
            return payload
        end
    end

    return nil
end

-- itemId 로 찾는 함수들은 "같은 종류 중 아무 묶음이나" 필요한 자리(슬롯 복구, 획득 통지)에서만 쓴다.
-- 같은 itemId 라도 묶음마다 별개 인스턴스이므로 특정 묶음을 지목할 때는 findPayloadByInstanceId 를 쓴다.
local function findPayloadInInventoryByItemId(itemId)
    if itemId == nil or itemId == "" then
        return nil
    end

    for i = 1, #inventoryPayloads do
        local payload = inventoryPayloads[i]
        if payload ~= nil and payload.itemId == itemId then
            return payload
        end
    end

    return nil
end


local function findPayloadInQuickSlotByItemId(itemId)
    if itemId == nil or itemId == "" then
        return nil
    end

    for i = 1, quickSlotMaxCount do
        local payload = quickSlotPayloads[i]
        if payload ~= nil and payload.itemId == itemId then
            return payload
        end
    end

    return nil
end

local function findPayloadByItemId(itemId)
    if itemId == nil or itemId == "" then
        return nil
    end

    local quickSlotPayload = findPayloadInQuickSlotByItemId(itemId)
    if quickSlotPayload ~= nil then
        return quickSlotPayload
    end

    local inventoryPayload = findPayloadInInventoryByItemId(itemId)
    if inventoryPayload ~= nil then
        return inventoryPayload
    end

    return nil
end

local function getPayload(item)
    if item == nil then
        return nil
    end

    return findPayloadByItem(item) or findPayloadByItemId(item.itemId)
end

local function syncPayloadAmount(item)
    local payload = getPayload(item)
    if payload ~= nil and payload.item ~= nil then
        --payload.item.amount = item.amount
        return payload
    end

    return nil
end

local function callItemCoolTimeChangedCallbacks(player, item)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnItemCoolTimeChanged ~= nil then
            callbacks.OnItemCoolTimeChanged(player, item)
        end
    end
end

-- 장착은 solo(캐릭터 전체에 하나)라 매번 테이블을 통째로 비우고 다시 채운다.
-- instanceId 로 키를 잡아야 같은 itemID 의 다른 묶음이 장착 중이어도 서로 덮어쓰지 않는다.
local function updateItemEquipState(item, equipped)
    if item == nil or item.instanceId == nil then
        return nil
    end

    local instanceId = item.instanceId
    local changed = false
    local equipTime = itemEquipTimes[instanceId]

    if equipped == true then
        changed = equipTime == nil
        itemEquipTimes = {}
        equipTime = equipTime or getRoomElapsedTime()
        itemEquipTimes[instanceId] = equipTime
    else
        changed = equipTime ~= nil
        itemEquipTimes[instanceId] = nil
        equipTime = nil
    end

    return equipTime, changed
end

local function addItemPayload(item)
    if item == nil or item.itemId == nil or item.itemId == "" then
        return false, false, -1
    end

    local payload = createPayload(item)

    for i = 1, quickSlotMaxCount do
        if quickSlotPayloads[i] == nil then
            quickSlotPayloads[i] = payload            
            return true, true, i
        end
    end

    table.insert(inventoryPayloads, payload)    
    return true, false, -1
end

-- instanceId 로 지목한 묶음 하나만 슬롯에서 걷어낸다. 같은 itemId 의 다른 묶음은 건드리지 않는다.
local function removeItemPayload(instanceId)
    if instanceId == nil then
        return
    end

    for i = 1, quickSlotMaxCount do
        local quickSlotPayload = quickSlotPayloads[i]
        if quickSlotPayload ~= nil and quickSlotPayload.instanceId == instanceId then
            quickSlotPayloads[i] = nil
        end
    end

    for i = #inventoryPayloads, 1, -1 do
        local inventoryPayload = inventoryPayloads[i]
        if inventoryPayload ~= nil and inventoryPayload.instanceId == instanceId then
            table.remove(inventoryPayloads, i)
        end
    end
end

-- item 이 속한 묶음(instanceId)이 quickSlot/inventory 어느 쪽에 있는지만 확인한다.
-- amount 는 항상 item 에서 직접 읽으므로(캐시하지 않음) 여기서 값을 옮겨 담지 않는다.
local function updateItemAmount(item)
    if item == nil or item.instanceId == nil then
        return false, false, -1
    end

    local instanceId = item.instanceId
    for i = 1, quickSlotMaxCount do
        local quickSlotPayload = quickSlotPayloads[i]
        if quickSlotPayload ~= nil and quickSlotPayload.instanceId == instanceId then
            return true, true, i
        end
    end

    for i = 1, #inventoryPayloads do
        local inventoryPayload = inventoryPayloads[i]
        if inventoryPayload ~= nil and inventoryPayload.instanceId == instanceId then
            return true, false, i
        end
    end

    return false, false, -1
end

-- instanceId 로 등록 여부를 판단한다. 같은 itemID 라도 instanceId 가 다르면 별개 묶음이라 새로 등록한다.
local function updateOrAddCollectedItem(item)
    if item == nil or item.instanceId == nil then
        return false, false, -1
    end

    for i = 1, #collectedItems do
        local collectedItem = collectedItems[i]
        if collectedItem ~= nil and collectedItem.instanceId == item.instanceId then
            return updateItemAmount(item)
        end
    end

    table.insert(collectedItems, { item = item, instanceId = item.instanceId, itemId = item.itemId })
    return addItemPayload(item)
end

-- item 이 사라지는 중인 자리(OnDestroyed 통지 처리)에서도 부르므로 예외를 삼킨다.
local function safeUnsubscribeItem(item)
    if item == nil then
        return
    end

    pcall(function()
        if item.OnEquipped ~= nil then
            item.OnEquipped:RemoveListener(this.OnItemEquippedHandler)
        end
        if item.OnUnequipped ~= nil then
            item.OnUnequipped:RemoveListener(this.OnItemUnequippedHandler)
        end
        if item.OnDestroyed ~= nil then
            item.OnDestroyed:RemoveListener(this.OnItemDestroyedHandler)
        end
    end)
end

-- instanceId 로 지목한 묶음 하나만 캐시/슬롯에서 걷어낸다. 같은 itemId 의 다른 묶음은 그대로 둔다.
local function removeCollectedItem(instanceId)
    if instanceId == nil then
        return
    end

    for i = #collectedItems, 1, -1 do
        local collectedItem = collectedItems[i]
        if collectedItem ~= nil and collectedItem.instanceId == instanceId then
            safeUnsubscribeItem(collectedItem.item)
            table.remove(collectedItems, i)
        end
    end

    clearItemUseRequestFlag(instanceId)
    removeItemPayload(instanceId)
end

local function clearCollectedItemStates(clearRuntimeStates)
    for i = #collectedItems, 1, -1 do
        local collectedItem = collectedItems[i]
        if collectedItem ~= nil then
            safeUnsubscribeItem(collectedItem.item)
        end
    end

    collectedItems = {}
    quickSlotPayloads = {}
    inventoryPayloads = {}
    itemEquipTimes = {}

    if clearRuntimeStates == true then
        itemUseRequestFlags = {}
    end
end

local function addSyncedCollectedItem(payload)
    if payload == nil or payload.item == nil then
        return
    end

    local item = payload.item
    if item.itemId == nil or item.itemId == "" then
        return
    end

    if item.OnEquipped ~= nil then
        item.OnEquipped:RemoveListener(this.OnItemEquippedHandler)
        item.OnEquipped:AddListener(this.OnItemEquippedHandler)
    end

    if item.OnUnequipped ~= nil then
        item.OnUnequipped:RemoveListener(this.OnItemUnequippedHandler)
        item.OnUnequipped:AddListener(this.OnItemUnequippedHandler)
    end

    if item.OnDestroyed ~= nil then
        item.OnDestroyed:RemoveListener(this.OnItemDestroyedHandler)
        item.OnDestroyed:AddListener(this.OnItemDestroyedHandler)
    end

    table.insert(collectedItems, { item = item, instanceId = item.instanceId, itemId = item.itemId })

    local itemPayload = createPayload(item)
    local slotIndex = payload.slotIndex
    local isQuickSlot = slotIndex ~= nil and slotIndex >= 1 and slotIndex <= quickSlotMaxCount
    if isQuickSlot == true then
        quickSlotPayloads[slotIndex] = itemPayload
    else
        table.insert(inventoryPayloads, itemPayload)
    end

    if payload.equipped == true then
        updateItemEquipState(item, true)
    end
end

local function isQuickSlotItem(item)
    if item == nil then
        return false
    end

    for i = 1, quickSlotMaxCount do
        local payload = quickSlotPayloads[i]
        if payload ~= nil and payload.item == item then
            return true
        end
    end

    return false
end

local function hasInventoryCallbacks(callbacks)
    for i = 1, #inventoryCallbacks do
        if inventoryCallbacks[i] == callbacks then
            return true
        end
    end

    return false
end

local function callPickedUpItemCallbacks(player, itemId, count, isQuickSlot)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnPickedUpItem ~= nil then
            callbacks.OnPickedUpItem(player, itemId, count, isQuickSlot)
        end
    end
end

local function callItemChangedCallbacks(player, item, delta, isQuickSlot)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnItemChanged ~= nil then
            callbacks.OnItemChanged(player, item, delta, isQuickSlot)
        end
    end
end

local function callItemUseFinishedCallbacks(player, item)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnItemUseFinished ~= nil then
            callbacks.OnItemUseFinished(player, item)
        end
    end
end

local function callItemRemovedCallbacks(player, itemId)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnItemRemoved ~= nil then
            callbacks.OnItemRemoved(player, itemId)
        end
    end
end

local function callAllItemsRemovedCallbacks(player)
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnAllItemsRemoved ~= nil then
            callbacks.OnAllItemsRemoved(player)
        end
    end
end

local function callInitItemSlotsCallBacks()
    for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnInitItemSlots ~= nil then
            callbacks.OnInitItemSlots()
        end
    end
end

-- 파괴된 item 을 목록/슬롯에서 걷어내고 통지한다.
local function releaseDestroyedItem(instanceId, itemId)
    if instanceId == nil then
        return
    end

    local player = playerService and playerService.localPlayer or nil

    removeCollectedItem(instanceId)

    if player ~= nil and itemId ~= nil and itemId ~= "" then
        callItemRemovedCallbacks(player, itemId)
    end
end

-- Keep exact event/function pairs so player departure and script teardown release every listener.
local playerEventBindings = {}

local function unbindPlayerEvents(player)
    local bindings = playerEventBindings[player]
    if bindings == nil then return end
    for _, binding in ipairs(bindings) do
        binding.event:RemoveListener(binding.listener)
    end
    playerEventBindings[player] = nil
end

local function bindPlayerEvents(player)
    if player == nil then return end
    local existing = playerEventBindings[player]
    local inventory = player.inventory
    if existing ~= nil and existing.inventory == inventory then return end
    unbindPlayerEvents(player)
    local bindings = { inventory = inventory }
    playerEventBindings[player] = bindings
    local function listen(event, listener)
        event:AddListener(listener)
        bindings[#bindings + 1] = { event = event, listener = listener }
    end

    if inventory ~= nil then
        listen(inventory.OnItemPickedUp, function(itemId, amount) this.OnPickedUpItemHandler(player, itemId, amount) end)
        listen(inventory.OnItemChanged, function(item, delta) this.OnItemChangedHandler(player, item, delta) end)
        listen(inventory.OnItemUseFinished, function(item) this.OnItemFinishedHandler(player, item) end)
        listen(inventory.OnItemRemoved, function(item) this.OnItemRemovedHandler(player, item) end)
        listen(inventory.OnAllItemsRemoved, function() this.OnAllItemsRemovedHandler(player) end)
    end
end

local function startPlayerEventBindings()
    if playerService == nil then return end
    playerService.OnPlayerJoin:AddListener(bindPlayerEvents)
    playerService.OnPlayerReady:AddListener(bindPlayerEvents)
    playerService.OnPlayerLeave:AddListener(unbindPlayerEvents)
    for _, player in ipairs(playerService:GetPlayers()) do
        bindPlayerEvents(player)
    end
end

local function stopPlayerEventBindings()
    if playerService ~= nil then
        playerService.OnPlayerJoin:RemoveListener(bindPlayerEvents)
        playerService.OnPlayerReady:RemoveListener(bindPlayerEvents)
        playerService.OnPlayerLeave:RemoveListener(unbindPlayerEvents)
    end
    local players = {}
    for player in pairs(playerEventBindings) do players[#players + 1] = player end
    for _, player in ipairs(players) do unbindPlayerEvents(player) end
end

function this.OnStart()
    serviceApi = this.serviceApi
    playerService = serviceApi.playerService
    scriptObject = this.scriptObject

    if playerService then
        startPlayerEventBindings()
    end

    if scriptObject ~= nil then
        serverScriptVo = scriptObject.parent:Find("InventoryManagerServer")
    end
end

function this.OnDestroy()
    stopPlayerEventBindings()
    clearCollectedItemStates(true)

    itemEquipTimes = {}
    itemUseRequestFlags = {}
    collectedItems = {}
    quickSlotPayloads = {}
    inventoryPayloads = {}
    inventoryCallbacks = {}
end

-- 개수 변경 통지(delta = 변한 양). 생성이면 +n, 소모면 -n 이다.
-- 클라가 ItemVo 인스턴스를 얻는 유일한 경로라서 여기서 목록에 등록한다.
-- 같은 itemID 라도 instanceId 가 다르면 별개 묶음으로 등록한다(updateOrAddCollectedItem 참조).
function this.OnItemChangedHandler(player, item, delta)
    if not isLocalPlayer(player) or not item then
        return
    end
    
    if item.OnEquipped ~= nil then
        item.OnEquipped:RemoveListener(this.OnItemEquippedHandler)
        item.OnEquipped:AddListener(this.OnItemEquippedHandler)
    end

    if item.OnUnequipped ~= nil then
        item.OnUnequipped:RemoveListener(this.OnItemUnequippedHandler)
        item.OnUnequipped:AddListener(this.OnItemUnequippedHandler)
    end

    if item.OnDestroyed ~= nil then
        item.OnDestroyed:RemoveListener(this.OnItemDestroyedHandler)
        item.OnDestroyed:AddListener(this.OnItemDestroyedHandler)
    end

    local resultOk, isQuickSlot, quickSlotIndex = updateOrAddCollectedItem(item)
    if resultOk == true then
        callItemChangedCallbacks(player, item, delta, isQuickSlot)

        if isQuickSlot == true then
            requestItemSlotChange(item, quickSlotIndex, nil, -1)
        else
            requestItemSlotChange(item, -1, nil, -1)
        end
    end    
end

-- 개수 변경 통지. 인스턴스는 넘어오지 않고 (itemId, count)만 온다.
function this.OnPickedUpItemHandler(player, itemId, count)
    if not isLocalPlayer(player) or itemId == nil or itemId == "" then
        return
    end

    local isQuickSlot = nil
    local payload = findPayloadByItemId(itemId)
    if payload ~= nil then
        isQuickSlot = isQuickSlotItem(payload.item)
    end

    callPickedUpItemCallbacks(player, itemId, count, isQuickSlot)
end

function this.OnItemFinishedHandler(player, item)
    if not isLocalPlayer(player) or not item then
        return
    end

    clearItemUseRequestFlag(item.instanceId)
    callItemUseFinishedCallbacks(player, item)
end

-- item 파괴 통지. 소모로 사라지는 item 은 서버가 쿨타임까지 기다린 뒤 파괴하고
-- 클라에는 별도 제거 통지가 오지 않으므로, 클라 캐시(collectedItems/payload/리스너) 정리는 이 통지로만 한다.
-- 통지 시점의 item 은 사라지는 중이라 필드를 다시 읽지 않고, 등록할 때 캐싱한 instanceId/itemId 를 쓴다.
-- 정상 제거 경로(OnItemRemoved)는 파괴 전에 이미 구독을 끊고 목록에서 빼므로 여기로 오지 않는다.
function this.OnItemDestroyedHandler(item)
    if item == nil then
        return
    end

    for i = 1, #collectedItems do
        local collectedItem = collectedItems[i]
        if collectedItem ~= nil and collectedItem.item == item then
            releaseDestroyedItem(collectedItem.instanceId, collectedItem.itemId)
            return
        end
    end
end

-- 프레임워크 OnItemRemoved 는 제거된 ItemVo 인스턴스를 넘긴다(파괴 전에 통지되므로 아직 살아있다).
-- 클라 캐시(collectedItems/플래그/payload)는 instanceId 기준이라 여기서 그 묶음 하나만 정리한다.
function this.OnItemRemovedHandler(player, item)
    if not isLocalPlayer(player) or item == nil or item.instanceId == nil then
        return
    end

    local instanceId = item.instanceId
    local itemId = item.itemId

    clearItemUseRequestFlag(instanceId)
    removeCollectedItem(instanceId)
    callItemRemovedCallbacks(player, itemId)
end

function this.OnAllItemsRemovedHandler(player)
    if not isLocalPlayer(player) then
        return
    end

    clearCollectedItemStates(true)
    callAllItemsRemovedCallbacks(player)
end

function this.OnItemEquippedHandler(item)
    this.UpdateItemEquipTime(item, true)    
end

function this.OnItemUnequippedHandler(item)
    if item ~= nil then
        clearItemUseRequestFlag(item.instanceId)
    end

    this.UpdateItemEquipTime(item, false)
end

function this.GetCollectedItems()
    return collectedItems
end

-- 같은 itemID 의 다른 묶음이 있어도 "이 종류를 하나라도 갖고 있는지"는 itemId 기준으로 답한다.
function this.HasCollectedItem(item)
    if item == nil or item.itemId == nil or item.itemId == "" then
        return false
    end

    local itemId = item.itemId
    for i = 1, #collectedItems do
        local collectedItem = collectedItems[i]
        if collectedItem ~= nil and collectedItem.itemId == itemId then
            return true
        end
    end

    return false
end

-- 특정 묶음(instanceId)에 사용 요청이 이미 나가 있는지. 같은 itemID 라도 다른 묶음은 막지 않는다.
function this.IsItemUseRequested(item)
    if item == nil or item.instanceId == nil then
        return false
    end

    return itemUseRequestFlags[item.instanceId] == true
end

function this.IsInItemUseState()
    if itemUseRequestFlags == nil then
        return false
    end    

    for i = 1, #itemUseRequestFlags do
        local flag = itemUseRequestFlags[i]
        if flag ~= nil and flag == true then
            return true
        end
    end

    return false
end

function this.GetQuickSlotPayloads()
    return quickSlotPayloads
end

function this.GetQuickSlotMaxCount()
    return quickSlotMaxCount 
end

function this.GetInventoryPayloads()
    return inventoryPayloads
end

function this.GetInventoryPayloadCount()
    return #inventoryPayloads
end

function this.GetItemCoolTimeRemaining(item)
    if item == nil then
        return 0, 0
    end

    return item.remainingCoolTime, item.coolTime
end

function this.IsItemEquipped(item)
    if item == nil then
        return false
    end

    if this.GetItemEquipTime(item) ~= nil then
        return true
    end

    local player = playerService and playerService.localPlayer or nil
    if player == nil or player.character == nil then
        return false
    end

    return player.character:IsItemEquipped(item)
end

function this.GetItemEquipTime(item)
    if item == nil or item.instanceId == nil then
        return nil
    end

    return itemEquipTimes[item.instanceId]
end

function this.UpdateItemEquipTime(item, equipped)
    if item == nil then
        return nil
    end

    local player = playerService and playerService.localPlayer or item:GetOwnerPlayer()
    if not isLocalPlayer(player) then
        return nil
    end

    local equipTime, changed = updateItemEquipState(item, equipped)
    if changed == true then
        for i = 1, #inventoryCallbacks do
        local callbacks = inventoryCallbacks[i]
        if callbacks.OnItemEquipChanged ~= nil then
            callbacks.OnItemEquipChanged(player, item, equipTime)
        end
    end
    end

    return equipTime
end

-- 복구 전용: itemId 로 아직 짝지어지지 않은 묶음을 인벤토리에서 하나 골라 지정 슬롯에 넣는다.
-- 복구는 시작할 때 퀵슬롯을 전부 인벤토리로 옮기고 시작하므로 인벤토리에서만 고른다.
-- 같은 itemId 묶음이 여러 개일 수 있어, 저장 항목 하나가 묶음 하나와 1:1로 짝지어지도록
-- 이미 짝지어진 묶음(usedInstanceIds)은 건너뛴다. 배정한 payload 를 돌려준다(실패 시 nil).
function this.SetQuickSlotItem(quickSlotIndex, itemId, usedInstanceIds)
    if quickSlotIndex == nil or quickSlotIndex < 1 or quickSlotIndex > quickSlotMaxCount then
        return nil
    end

    if itemId == nil or itemId == "" then
        return nil
    end

    local payload = nil
    for i = #inventoryPayloads, 1, -1 do
        local inventoryPayload = inventoryPayloads[i]
        if inventoryPayload ~= nil and inventoryPayload.itemId == itemId then
            if usedInstanceIds == nil or usedInstanceIds[inventoryPayload.instanceId] == nil then
                payload = inventoryPayload
                table.remove(inventoryPayloads, i)
                break
            end
        end
    end

    if payload == nil then
        return nil
    end

    local previousPayload = quickSlotPayloads[quickSlotIndex]
    if previousPayload ~= nil then
        table.insert(inventoryPayloads, 1, previousPayload)
    end

    quickSlotPayloads[quickSlotIndex] = payload
    return payload
end

function this.MoveSlotPayload(sourceSlotType, sourceIndex, targetSlotType, targetIndex)
    if sourceSlotType == nil or sourceIndex == nil or targetSlotType == nil or targetIndex == nil then
        return false
    end

    if sourceSlotType == targetSlotType and sourceIndex == targetIndex then
        return false
    end

    if sourceSlotType == "quickSlot" and (sourceIndex < 1 or sourceIndex > quickSlotMaxCount) then
        return false
    end

    if targetSlotType == "quickSlot" and (targetIndex < 1 or targetIndex > quickSlotMaxCount) then
        return false
    end

    if sourceSlotType == "inventory" and (sourceIndex < 1 or sourceIndex > #inventoryPayloads) then
        return false
    end

    if targetSlotType == "inventory" and (targetIndex < 1 or targetIndex > #inventoryPayloads) then
        return false
    end

    if sourceSlotType == "quickSlot" and targetSlotType == "quickSlot" then
        quickSlotPayloads[sourceIndex], quickSlotPayloads[targetIndex] = quickSlotPayloads[targetIndex], quickSlotPayloads[sourceIndex]
        local item1 = nil
        local itemSlotIndex1 = -1
        local item2 = nil
        local itemSlotIndex2 = -1

        if quickSlotPayloads[targetIndex] ~= nil and quickSlotPayloads[targetIndex].item ~= nil then
            --requestItemSlotChange(quickSlotPayloads[targetIndex].item, targetIndex)
            item1 = quickSlotPayloads[targetIndex].item
            itemSlotIndex1 = targetIndex
        end
        
        if quickSlotPayloads[sourceIndex] ~= nil and quickSlotPayloads[sourceIndex].item ~= nil then
            --requestItemSlotChange(quickSlotPayloads[sourceIndex].item, sourceIndex)
            item2 = quickSlotPayloads[sourceIndex].item
            itemSlotIndex2 = sourceIndex
        end

        if item1 ~= nil then
            requestItemSlotChange(item1, itemSlotIndex1, item2, itemSlotIndex2)
        end
        
        return true
    end

    if sourceSlotType == "inventory" and targetSlotType == "inventory" then
        inventoryPayloads[sourceIndex], inventoryPayloads[targetIndex] = inventoryPayloads[targetIndex], inventoryPayloads[sourceIndex]
        return true
    end

    if sourceSlotType == "inventory" and targetSlotType == "quickSlot" then
        local sourcePayload = inventoryPayloads[sourceIndex]
        if sourcePayload == nil then
            return false
        end

        local item1 = sourcePayload.item
        local itemSlotIndex1 = targetIndex
        local item2 = nil
        local itemSlotIndex2 = -1

        local targetPayload = quickSlotPayloads[targetIndex]
        quickSlotPayloads[targetIndex] = sourcePayload
        --requestItemSlotChange(sourcePayload.item, targetIndex)

        if targetPayload ~= nil then
            inventoryPayloads[sourceIndex] = targetPayload
            item2 = targetPayload.item
            itemSlotIndex2 = -1
            --requestItemSlotChange(targetPayload.item, -1)
        else
            table.remove(inventoryPayloads, sourceIndex)
        end

        requestItemSlotChange(item1, itemSlotIndex1, item2, itemSlotIndex2)
        return true
    end

    if sourceSlotType == "quickSlot" and targetSlotType == "inventory" then
        local sourcePayload = quickSlotPayloads[sourceIndex]
        if sourcePayload == nil then
            return false
        end

        local targetPayload = inventoryPayloads[targetIndex]
        inventoryPayloads[targetIndex] = sourcePayload
        quickSlotPayloads[sourceIndex] = targetPayload

        local item1 = sourcePayload.item
        local itemSlotIndex1 = -1
        local item2 = nil
        local itemSlotIndex2 = -1
        
        if targetPayload ~= nil then
            item2 = targetPayload.item
            itemSlotIndex2 = sourceIndex            
        end

        requestItemSlotChange(item1, itemSlotIndex1, item2, itemSlotIndex2)
        return true
    end

    return false
end

function this.MoveQuickSlotPayloadToInventoryEnd(quickSlotIndex)
    if quickSlotIndex == nil or quickSlotIndex < 1 or quickSlotIndex > quickSlotMaxCount then
        return false
    end

    local sourcePayload = quickSlotPayloads[quickSlotIndex]
    if sourcePayload == nil then
        return false
    end

    quickSlotPayloads[quickSlotIndex] = nil
    table.insert(inventoryPayloads, sourcePayload)
    requestItemSlotChange(sourcePayload.item, -1, nil, -1)
    return true
end

function this.AddInventoryCallbacks(callbacks)
    if callbacks == nil or hasInventoryCallbacks(callbacks) then
        return
    end

    table.insert(inventoryCallbacks, callbacks)
end

function this.RemoveInventoryCallbacks(callbacks)
    if callbacks == nil then
        return
    end

    for i = #inventoryCallbacks, 1, -1 do
        if inventoryCallbacks[i] == callbacks then
            table.remove(inventoryCallbacks, i)
            return
        end
    end
end

function this.SetQuickSlotCount(count)
    if count == nil or count < 1 then
        return
    end

    quickSlotMaxCount = count
end

function this.RequestUseItem(player, item)
    if not player or not item then
        return
    end    

    if this.IsItemUseRequested(item) == true then
        return
    end


    setItemUseRequestFlag(item)    
    scriptObject:CallServer(serverScriptVo, "OnUseItem", item)    
end

function this.RequestEquipItem(player, item)
    if not player or not item then
        return
    end

    if player.character == nil then
        return
    end    

    scriptObject:CallServer(serverScriptVo, "OnEquipItem", item)
end

function this.RequestUnequipItem(player, item)
    if not player or not item then
        return
    end

    if player.character == nil then
        return
    end    

    scriptObject:CallServer(serverScriptVo, "OnUnequipItem", item)
end

function this.RequestRemoveItem(player, item)
    if not player or not item then
        return
    end    

    scriptObject:CallServer(serverScriptVo, "OnItemRemove", item)
end

function this.RequestToggleEquipItem(item)
    if item == nil then
        return false
    end

    if playerService == nil or playerService.localPlayer == nil then
        return false
    end

    local player = playerService.localPlayer
    local character = player.character
    if character == nil then
        return false
    end

    if item.amount ~= nil and item.consumeAtUse and item.amount < 1 then
        return false
    end

    if character:IsItemInUse() then
        return false
    end

    local equippedItem = character:GetLatestEquippedItem()
    if equippedItem == item then
        this.RequestUnequipItem(player, item)
    else
        this.RequestEquipItem(player, item)
    end

    return true
end

function this.IsFinCoolTime(player)
    if player == nil then
        return false
    end

    if player.character == nil then
        return false
    end

    local equippedItem = player.character:GetLatestEquippedItem()
    if equippedItem ~= nil and equippedItem.isOnCooldown then
        return false
    end

    return true
end


__CLIENT_CALL__(this, Type.item, Type.bool)
function this.OnResposeItemUseResult(item, result)
    if item == nil then         
        return 
    end

    clearItemUseRequestFlag(item.instanceId)

    if result == nil or result == false then
        return 
    end    

    if playerService == nil then        
        return
    end

    local player = playerService.localPlayer
    if player == nil then        
        return
    end

    callItemCoolTimeChangedCallbacks(player, item)
end

__CLIENT_CALL__(this, Type.string)
function this.OnSyncCollectedItemSlots(dataString)    
    if dataString == nil then
        return
    end

    local ok, decodeDatas = pcall(cjson.decode, tostring(dataString))
    if ok == false then        
        Log("Json data decode failed")
        return
    end

    if decodeDatas == nil then
        Log("Empty json data")
        return
    end

    if decodeDatas.dataStoreLoadSucceeded ~= nil and decodeDatas.dataStoreLoadSucceeded ~= true then
        Log("Can`t use data store data")
        return
    end

    initItemSlotStateDatas = decodeDatas.items   

    if this.IsValidItemSlotDatas() ~= true then
        Log("invalid init Slot item data")
        return
    end    

    this.InitSyncCollectedItemSlots()
end

-- 같은 itemId 저장 항목이 여러 개일 수 있으므로 "하나라도 있으면 통과"가 아니라
-- itemId 별로 저장 항목 수만큼 실제 묶음이 있는지 개수로 비교한다.
function this.IsValidItemSlotDatas()
    local requiredCounts = {}
    local decodeDataCount = #initItemSlotStateDatas

    for i = 1, decodeDataCount do
        local initSlotStateData = initItemSlotStateDatas[i]
        if initSlotStateData ~= nil and initSlotStateData.itemId ~= nil then
            requiredCounts[initSlotStateData.itemId] = (requiredCounts[initSlotStateData.itemId] or 0) + 1
        end
    end

    local ownedCounts = {}
    for j = 1, #collectedItems do
        local collectedItem = collectedItems[j]
        if collectedItem ~= nil and collectedItem.itemId ~= nil then
            ownedCounts[collectedItem.itemId] = (ownedCounts[collectedItem.itemId] or 0) + 1
        end
    end

    for itemId, required in pairs(requiredCounts) do
        if (ownedCounts[itemId] or 0) < required then
            return false
        end
    end

    return true
end

function this.InitSyncCollectedItemSlots()    
    if initItemSlotStateDatas == nil then
        return
    end    
        
    local player = playerService.localPlayer
    if player == nil then        
        return
    end

    -- 퀵슬롯은 빈 칸(nil)이 섞인 배열이라 # 로 길이를 재면 첫 구멍에서 끊긴다. 전 칸을 직접 돈다.
    for i = 1, quickSlotMaxCount do
        local payload = quickSlotPayloads[i]
        if payload ~= nil then
            table.insert(inventoryPayloads, payload)
        end
    end

    quickSlotPayloads = {}
    
    -- 같은 itemId 묶음이 여러 개일 수 있으므로 저장 항목 하나 = 묶음 하나로 짝짓는다.
    -- 이미 짝지어진 묶음은 usedInstanceIds 로 제외하고, 장착 복구도 그 짝지어진 묶음에만 적용한다.
    local usedInstanceIds = {}

    local count = #initItemSlotStateDatas
    for i = 1, count do
        local syncData = initItemSlotStateDatas[i]
        local payload = nil
        if syncData.slotIndex >= 0 then
            payload = this.SetQuickSlotItem(syncData.slotIndex, syncData.itemId, usedInstanceIds)
        end

        -- 퀵슬롯 배정이 없는(또는 실패한) 항목: 인벤토리에서 아직 짝 안 지어진 같은 itemId 묶음을 찾는다.
        if payload == nil then
            for j = 1, #inventoryPayloads do
                local inventoryPayload = inventoryPayloads[j]
                if inventoryPayload ~= nil and inventoryPayload.itemId == syncData.itemId
                    and usedInstanceIds[inventoryPayload.instanceId] == nil then
                    payload = inventoryPayload
                    break
                end
            end
        end

        if payload ~= nil then
            if payload.instanceId ~= nil then
                usedInstanceIds[payload.instanceId] = true
            end

            this.UpdateItemEquipTime(payload.item, syncData.equipState)
            if syncData.equipState == true then
                this.RequestEquipItem(player, payload.item)
            end
        end
    end

    itemUseRequestFlags = {}
    initItemSlotStateDatas = nil

    callInitItemSlotsCallBacks()

    -- 서버 슬롯 상태(itemSlots)는 instanceId 로 관리하므로 여기서도 instanceId 를 실어 보낸다.
    local syncDatas = {}
    for k,v in pairs(quickSlotPayloads) do
        local quickSlotPayload = v
        if quickSlotPayload ~= nil and quickSlotPayload.instanceId ~= nil then
            local syncData = {
                InstanceId = quickSlotPayload.instanceId,
                SlotIndex = k
            }

            table.insert(syncDatas, syncData)
        end
    end

    for k,v in pairs(inventoryPayloads) do
        local inventoryItemPayload = v
        if inventoryItemPayload ~= nil and inventoryItemPayload.instanceId ~= nil then
            local syncData = {
                InstanceId = inventoryItemPayload.instanceId,
                SlotIndex = -1
            }

            table.insert(syncDatas, syncData)
        end
    end

    local value = cjson.encode(syncDatas)

    -- RecvSyncSlotIndices 는 string 1개만 받는다. player.id 를 같이 보내면
    -- RPC 시그니처 불일치로 호출 자체가 드롭되고, 슬롯 싱크 게이트가 풀리지 않는다.
    if scriptObject ~= nil then
        scriptObject:CallServer(serverScriptVo, "RecvSyncSlotIndices", value)
    end
end
