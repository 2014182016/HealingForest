
local this = __CREATOR__.new()

---@type sg.ServiceApi    
local serviceApi
---@type sg.ScriptObject
local scriptObject

local inputService = nil
local cachedInventoryManagerClient = nil
local inventoryCallbacks = {}

this.AutoStart = __EX_VARIABLE__.bool(true)

local function CacheInventoryManagerClient()
    cachedInventoryManagerClient = nil

    if serviceApi == nil or serviceApi.world == nil then
        return
    end

    local inventoryManagerVo = serviceApi.world:Find("InventoryManager")
    if inventoryManagerVo == nil then
        scriptObject:Log("Error, Failed to find InventoryManager")
        return
    end

    local inventoryManagerClientVo = inventoryManagerVo:Find("InventoryManagerClient")
    if inventoryManagerClientVo ~= nil and inventoryManagerClientVo.GetLua ~= nil then
        cachedInventoryManagerClient = inventoryManagerClientVo:GetLua()
    end
end

local function RegisterInventoryManagerCallbacks()
    if cachedInventoryManagerClient == nil then
        return
    end

    if inventoryCallbacks ~= nil and #inventoryCallbacks > 0 then
        return
    end

    inventoryCallbacks = {        
        OnItemEquipChanged = this.OnItemEquipChangedCallback,        
        OnItemUseFinished = this.OnItemUseFinishedCallback,
    }

    cachedInventoryManagerClient.AddInventoryCallbacks(inventoryCallbacks)
end

local function UnregisterInventoryManagerCallbacks()
    if inventoryCallbacks == nil then
        return
    end

    if cachedInventoryManagerClient ~= nil then
        cachedInventoryManagerClient.RemoveInventoryCallbacks(inventoryCallbacks)
    end

    inventoryCallbacks = nil
end

local function isLocalPlayer(player)
    return player and player.isLocalPlayer ~= false
end

function this.OnStart()

    serviceApi = this.serviceApi
    scriptObject = this.scriptObject
    inputService = serviceApi.inputService    
    
    CacheInventoryManagerClient()
    RegisterInventoryManagerCallbacks()
    
    if inputService then
        inputService.OnClickedActionPosition:AddListener(this.OnClickedEvent)
    end    
end

function this.OnUpdate(deltaTime)
            
end

function this.OnDestroy()
    if inputService then
        inputService.OnClickedActionPosition:RemoveListener(this.OnClickedEvent)
    end

    UnregisterInventoryManagerCallbacks()
end

    
function this.OnClickedEvent(actionName, buttonState)

    if actionName ~= "Touch" then 
        return 
    end
    
    -- if buttonState ~= sg.ButtonState.Press then
    --     return
    -- end

    local playerService = serviceApi and serviceApi.playerService or nil
    local localPlayer = playerService and playerService.localPlayer or nil
    if not localPlayer or not localPlayer.character then
        return
    end

    local character = localPlayer.character
    local equippedItem = character:GetLatestEquippedItem()
    if not equippedItem then
        return
    end

    if equippedItem.consumeAtUse and equippedItem.amount <= 0 then
        return
    end

    if character:IsItemInUse() then
        return
    end

    if cachedInventoryManagerClient ~= nil then
        cachedInventoryManagerClient.RequestUseItem(localPlayer, equippedItem)    
    end
end

function this.OnItemUseFinishedCallback(player, item)
    if cachedInventoryManagerClient == nil or item == nil then
        return
    end

    if isLocalPlayer(player) == false then
        return
    end
    
    local equippedItem = player.character:GetLatestEquippedItem()
    if not equippedItem then
        return
    end

    if equippedItem.itemId ~= item.itemId then
        return
    end

    if equippedItem.consumeAtUse and equippedItem.amount <= 0 then
        cachedInventoryManagerClient.RequestUnequipItem(player, equippedItem)        
    end
end

function this.OnItemEquipChangedCallback(player, item, equipTime)
    if cachedInventoryManagerClient == nil or item == nil then
        return
    end

    if isLocalPlayer(player) == false then
        return
    end    

    if equipTime == nil then
        if item.consumeAtUse and item.amount <= 0 then
            cachedInventoryManagerClient.RequestRemoveItem(player, item)        
        end
    end
end


