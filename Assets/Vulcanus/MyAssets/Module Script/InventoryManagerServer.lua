local cjson = require("cjson")
local this = __CREATOR__.new()
local Type = sg.Type

local serviceApi
local playerService
local lockedPlayerIds = {}
local scriptObject = nil
local clientScript = nil
local collectedItemSlots = {}
local useOnlySoloEquipItem = true

this.OnSlotSyncFinishedEvent = sg.Event.new(Type.int)
this.OnItemEquippedEvent = sg.Event.new(Type.player, Type.item)
this.OnItemUnequippedEvent = sg.Event.new(Type.player, Type.item)
this.OnItemSlotChangedEvent = sg.Event.new(Type.int, Type.item, Type.int, Type.item, Type.int)

local function Log(message)
    if scriptObject == nil then
        return
    end

    scriptObject:Log(message)
end

local function ToNumber(value)
    return math.floor(tonumber(value) or 0)
end

local function onPlayerLeave(player)
    if player == nil or player.id == nil then
        return
    end

    this.RemoveCollectedItemSlots(player.id) 
end

local function onPlayerReady(player)
    if player == nil then
        return
    end

    local itemSlots = this.GetOrCreateCollectedItemSlots(player)
    if itemSlots == nil then
        Log("failed to create item slot")
    end
end

local function getPlayerId(player)
    if player == nil then
        return nil
    end

    return player.id
end

local function isLocked(player)
    local playerId = getPlayerId(player)
    if playerId == nil then
        return false
    end

    return lockedPlayerIds[playerId] == true
end

function this.SetLockState(playerId, value)
    if playerId == nil then
        return
    end

    if value == true then
        lockedPlayerIds[playerId] = true
    else
        lockedPlayerIds[playerId] = nil
    end
end

function this.GetLockState(playerId)
    if playerId == nil then
        return false
    end

    return lockedPlayerIds[playerId] == true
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
    if existing ~= nil then return end
    local bindings = {}
    playerEventBindings[player] = bindings
    local function listen(event, listener)
        event:AddListener(listener)
        bindings[#bindings + 1] = { event = event, listener = listener }
    end
    listen(player.OnCharacterDestroying, function() this.OnDestroyCharacter(player) end)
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

    if playerService ~= nil then
        playerService.OnPlayerLeave:AddListener(onPlayerLeave)
        playerService.OnPlayerReady:AddListener(onPlayerReady)
    end

    if playerService then
        startPlayerEventBindings()
    end

    if scriptObject ~= nil then
        clientScript = scriptObject.parent:Find("InventoryManagerClient")
    end
end

function this.OnDestroyCharacter(player)
    local playerId = getPlayerId(player)
    if playerId ~= nil then
        lockedPlayerIds[playerId] = nil
    end

    local equipedItem = player.character:GetLatestEquippedItem()

    if equipedItem == nil then
        return
    end

    if equipedItem.amount <= 0 and equipedItem.consumeAtUse then
        return
    end

    player.character:UnEquipItem(equipedItem, false)

end

----------------------------------------------------------------
-- Recive Events
----------------------------------------------------------------

__SERVER_CALL__(this, Type.item)
function this.OnUseItem(useItem)
    
    if not useItem then 
        this.RpcResponseItemUseResult(nil, false)
        return 
    end
    local _, item = useItem:CastByType(typeof(sg.Item))
    local player = this.callerPlayer

    if not item then 
        this.RpcResponseItemUseResult(nil, nil, false)
        return 
    end
    if not player then 
        this.RpcResponseItemUseResult(nil, nil, false)
        return 
    end

    -- Validation is required.
    local owner = item:GetOwnerPlayer()

    if player ~= owner then 
        this.RpcResponseItemUseResult(player, item, false)
        return 
    end
    if not player.character then 
        this.RpcResponseItemUseResult(player, item, false)
        return 
    end
    if isLocked(player) == true then
        this.RpcResponseItemUseResult(player, item, false)
        return
    end
    if not item.useable then
        this.RpcResponseItemUseResult(player, item, false)
        return
    end
    if item.isOnCooldown then
        this.RpcResponseItemUseResult(player, item, false)
        return
    end
    if item.consumeAtUse and item.amount < 1 then
        this.RpcResponseItemUseResult(player, item, false)
        return
    end

    player.character:UseItem(item)
    this.RpcResponseItemUseResult(player, item, true)
end

function this.RpcResponseItemUseResult(player, item, result)
    if clientScript == nil or player == nil then
        return
    end

    scriptObject:CallOwner(clientScript, player.id, "OnResposeItemUseResult", item, result)
end

__SERVER_CALL__(this, Type.item)
function this.OnEquipItem(useItem)
    if not useItem then return end    

    local _, item = useItem:CastByType(typeof(sg.Item))
    local player = this.callerPlayer

    if not item then return end
    if not player then return end

    -- Validation is required.
    local owner = item:GetOwnerPlayer()

    if player ~= owner then return end
    if not player.character then return end
    if isLocked(player) == true then return end

    if item.consumeAtUse then
        if item.amount < 1 then
            return
        end
    end

    if useOnlySoloEquipItem == true then
        local equippedItem = player.character:GetLatestEquippedItem()
        if equippedItem ~= nil then
            this.ChangeEquipState(player, equippedItem, false)
            player.character:UnEquipItem(equippedItem, false)
        end
    end    

    this.ChangeEquipState(player, item, true)
	this.OnItemEquippedEvent:Call(player, item)
    player.character:EquipItem(item)
end

__SERVER_CALL__(this, Type.item)
function this.OnUnequipItem(useItem)
    if not useItem then return end

    local _, item = useItem:CastByType(typeof(sg.Item))
    local player = this.callerPlayer

    if not item then return end
    if not player then return end

    -- Validation is required.
    local owner = item:GetOwnerPlayer()

    if player ~= owner then return end
    if not player.character then return end

    this.ChangeEquipState(player, item, false)

    player.character:UnEquipItem(item, false)
    this.OnItemUnequippedEvent:Call(player, item)
end

__SERVER_CALL__(this, Type.item)
function this.OnItemRemove(useItem)
    if not useItem then return end    

    local _, item = useItem:CastByType(typeof(sg.Item))
    local player = this.callerPlayer

    if not item then return end
    if not player then return end

    -- Validation is required.
    local owner = item:GetOwnerPlayer()

    if player ~= owner then return end
    if not player.character then return end

    this.RemoveCollectedItemSlot(player, item)

    player.inventory:RemoveItem(item)
end

__SERVER_CALL__(this, Type.item, Type.int)
function this.OnItemSlotChange(paramItem, newSlotIndex)
    if playerService == nil then
        Log("PlayerSerivce doesn`t cached, Please check onStart initialized process")
        return
    end
    if paramItem == nil then
        Log("Parameter 1 is nil")
        return 
    end
    if newSlotIndex == nil then 
        Log("Parameter 2 is nil")
        return 
    end    

    local _, item = paramItem:CastByType(typeof(sg.Item))
    if item == nil then return end

    local player = this.callerPlayer
    if player == nil then return end

    -- Validation is required.
    local owner = item:GetOwnerPlayer()

    if player ~= owner then return end
    if not player.character then return end

    if this.ChangeSlotIndex(player, item, newSlotIndex) ~= true then return end

    this.OnItemSlotChangedEvent:Call(player.id, item, newSlotIndex, nil, -1)
end

__SERVER_CALL__(this, Type.item, Type.int, Type.item, Type.int)
function this.OnItemSlotSwap(paramItem, newSlotIndex, paramItem2, newSlotIndex2)
    if playerService == nil then
        Log("PlayerSerivce doesn`t cached, Please check onStart initialized process")
        return
    end

    if paramItem == nil or newSlotIndex == nil or paramItem2 == nil or newSlotIndex2 == nil then
        return
    end

    local _, item = paramItem:CastByType(typeof(sg.Item))
    local _, item2 = paramItem2:CastByType(typeof(sg.Item))
    if item == nil or item2 == nil then return end

    local player = this.callerPlayer
    if player == nil or player.character == nil then return end

    local owner = item:GetOwnerPlayer()
    local owner2 = item2:GetOwnerPlayer()
    if player ~= owner or player ~= owner2 then return end

    local itemSlot = this.GetOrCreateItemSlot(player, item)
    local itemSlot2 = this.GetOrCreateItemSlot(player, item2)
    if itemSlot == nil or itemSlot2 == nil then return end

    itemSlot.SlotIndex = newSlotIndex
    itemSlot2.SlotIndex = newSlotIndex2
    this.OnItemSlotChangedEvent:Call(player.id, item, newSlotIndex, item2, newSlotIndex2)
end

function this.ChangeEquipState(player, item, equipState)
    local itemSlot = this.GetOrCreateItemSlot(player, item)
    if itemSlot == nil then
        return
    end

    itemSlot.EquipState = equipState
end

function this.ChangeSlotIndex(player, item, newSlotIndex)
    local itemSlot = this.GetOrCreateItemSlot(player, item)
    if itemSlot == nil then
        return false
    end

    itemSlot.SlotIndex = newSlotIndex
    return true
end

-- instanceId 로 슬롯 상태를 찾는다. 같은 itemID 라도 묶음(instance)마다 슬롯 위치·장착 여부가 다를 수 있다.
function this.ChangeSlotIndexByInstanceId(player, instanceId, newSlotIndex)
    local itemSlot = this.GetItemSlotByInstanceId(player, instanceId)
    if itemSlot == nil then
        return
    end

    itemSlot.SlotIndex = newSlotIndex
end

function this.GetItemSlotByInstanceId(player, instanceId)
    if instanceId == nil then
        return nil
    end

    local itemSlots = this.GetOrCreateCollectedItemSlots(player)
    if itemSlots == nil then
        return nil
    end

    return itemSlots[instanceId]
end

function this.GetOrCreateItemSlot(player, item)
    if item == nil or item.instanceId == nil then
        return nil
    end

    local itemSlots = this.GetOrCreateCollectedItemSlots(player)
    if itemSlots == nil then
        return nil
    end

    local slot = nil
    if itemSlots[item.instanceId] == nil then
        slot = {
            item = item,
            itemId = item.itemId,
            SlotIndex = -1,
            EquipState = false
        }

        itemSlots[item.instanceId] = slot
    else
        slot = itemSlots[item.instanceId]
    end

    return slot
end

function this.GetOrCreateCollectedItemSlots(player)
    if player == nil then return nil end
    local slots = collectedItemSlots[player.id]
    if slots == nil then
        slots = {}
        collectedItemSlots[player.id] = slots
    end

    return slots
end

function this.ClearCollectedItemSlots(playerId)
    if playerId == nil then return end
    if collectedItemSlots[playerId] ~= nil then
        collectedItemSlots[playerId] = nil
    end
end

function this.GetAllCollectedItemSlots()
    return collectedItemSlots
end

function this.RemoveCollectedItemSlot(player, item)
    if player == nil then return end
    if player.id == nil then return end
    if item == nil or item.instanceId == nil then return end

    local itemSlots = this.GetOrCreateCollectedItemSlots(player)
    if itemSlots == nil then return end

    itemSlots[item.instanceId] = nil
end

function this.RemoveCollectedItemSlots(playerId)    
    if playerId == nil then return end

    local slots = collectedItemSlots[playerId]
    if slots == nil then return end
    collectedItemSlots[playerId] = nil    
end

__SERVER_CALL__(this, Type.string)
function this.RecvSyncSlotIndices(syncValue)

    if syncValue == nil then
        return
    end

    if playerService == nil then
        return
    end

    local player = this.callerPlayer
    if player == nil then return end

    -- 클라가 복구 후 정리한 슬롯 배치를 instanceId 기준으로 받는다(같은 itemID 라도 묶음마다 슬롯이 다를 수 있다).
    local syncDatas = cjson.decode(tostring(syncValue))
    for i = 1, #syncDatas do
        local syncData = syncDatas[i]
        if syncData ~= nil then
            this.ChangeSlotIndexByInstanceId(player, syncData.InstanceId, syncData.SlotIndex)
        end
    end
    
    if this.OnSlotSyncFinishedEvent ~= nil then
        this.OnSlotSyncFinishedEvent:Call(player.id)
    end    
end

function this.OnDestroy()
    stopPlayerEventBindings()
    if playerService ~= nil then
        playerService.OnPlayerLeave:RemoveListener(onPlayerLeave)
        playerService.OnPlayerReady:RemoveListener(onPlayerReady)
    end
end
