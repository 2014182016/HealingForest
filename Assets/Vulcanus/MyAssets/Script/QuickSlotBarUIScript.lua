
    local this = __CREATOR__.new()

    this.DragActionName = __EX_VARIABLE__.string("Touch")

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject    
    local platformService = nil
    local playerService = nil
    local inputService = nil
    local cachedInventoryManagerClient = nil    
    local cachedQuickSlotUIScripts = {}    
    local registeredSlotClickSources = {}
    local inventoryCallbacks = nil    
    local isStarted = false    
    local areaVo = nil        
    local isContentVisible = false
    local quickSlotMaxCount = 0
    local openCloseAnimationController = nil
    local quickSlotActionNames = {
        "Quick Slot 1",
        "Quick Slot 2",
        "Quick Slot 3",
        "Quick Slot 4",
        "Quick Slot 5",
        "Quick Slot 6",
        "Quick Slot 7",
        "Quick Slot 8",
        "Quick Slot 9",
        "Quick Slot 0",
    }

    local pressedQuickSlotActionName = nil
    local pressedTouchPosition = nil
    local pressedTouchPointerId = nil    
    local THRESHOLD_DIFF_POINT_QUICK_SLOT = 10

    local function Distance(a, b)
        local dx = (a.x or 0) - (b.x or 0)
        local dy = (a.y or 0) - (b.y or 0)
        return math.sqrt(dx * dx + dy * dy)
    end

    local function GetPlatformKey()
        if platformService ~= nil then
            if platformService.isMobile == true then
                return "mobile"
            end
            if platformService.isDesktop == true then
                return "pc"
            end
            if platformService.isConsole == true then
                return "console"
            end
        end
        return "default"
    end

    local function Log(message)
        if scriptObject == nil then
            return
        end

        scriptObject:Log(message)
    end

    local function ToVector2(point)
        return sg.Vector2.New(point.x, point.y)
    end

    local function IsButtonPressed(buttonState)
        return buttonState ~= nil
            and sg ~= nil
            and sg.ButtonState ~= nil
            and buttonState == sg.ButtonState.Press
    end

    local function IsButtonDrag(buttonState)
        return buttonState ~= nil
            and sg ~= nil
            and sg.ButtonState ~= nil
            and buttonState == sg.ButtonState.Drag
    end

    local function IsButtonReleased(buttonState)
        return buttonState ~= nil
            and sg ~= nil
            and sg.ButtonState ~= nil
            and buttonState == sg.ButtonState.Release
    end

    local function GetQuickSlotIndexByActionName(actionName)
        if actionName == nil then
            return nil
        end

        for i = 1, #quickSlotActionNames do
            if actionName == quickSlotActionNames[i] then
                return i
            end
        end

        return nil
    end

    local function FindScriptInChildren(startVo, scriptName)
        if startVo == nil then
            return nil
        end

        local ok, character = startVo:CastByType(typeof(sg.GameEntity))
        if ok == false then
            return nil
        end        

        local scriptVo = startVo:Find(scriptName)
        if scriptVo ~= nil then
            local result = select(1, scriptVo:CastByType(typeof(sg.ScriptObject)))
            if result then            
               return scriptVo:GetLua() 
            end
        end

        local children = startVo:GetChildren()
        for i = 1, #children do
            local scriptLua = FindScriptInChildren(children[i], scriptName)
            if scriptLua ~= nil then
                return scriptLua
            end
        end

        return nil
    end

    local function ToUIObject(vo)
        if vo == nil then
            return nil
        end

        local ok, uiObject = vo:CastByType(typeof(sg.UI.UIObject))
        if ok == false then
            return nil
        end

        return uiObject
    end

    local function UnregisterSlotClickEvents()
        for i = 1, #registeredSlotClickSources do
            local source = registeredSlotClickSources[i]
            if source ~= nil and source.OnClickEvent ~= nil then
                source.OnClickEvent:RemoveListener(this.OnSlotClickEvent)
            end
        end

        registeredSlotClickSources = {}
    end

    local function CacheQuickSlotUIScripts()
        UnregisterSlotClickEvents()
        cachedQuickSlotUIScripts = {}

        if scriptObject == nil or scriptObject.parent == nil then
            return
        end

        local quickSlotsVo = scriptObject.parent:Find("Area/QuickSlots")
        if quickSlotsVo == nil then
            return
        end

        local children = quickSlotsVo:GetChildren()
        for i = 1, #children do
            local quickSlotUIScript = FindScriptInChildren(children[i], "QuickSlotUIScipt")
            if quickSlotUIScript ~= nil then
                table.insert(cachedQuickSlotUIScripts, quickSlotUIScript)
                if quickSlotUIScript.OnClickEvent ~= nil then
                    quickSlotUIScript.OnClickEvent:RemoveListener(this.OnSlotClickEvent)
                    quickSlotUIScript.OnClickEvent:AddListener(this.OnSlotClickEvent)
                    table.insert(registeredSlotClickSources, quickSlotUIScript)
                end
            end
        end
    end

    local function ApplyQuickSlotState(slotScript)
        if slotScript == nil or cachedInventoryManagerClient == nil then
            return
        end

        local payload = slotScript.GetPayload()
        if payload == nil or payload.item == nil then
            slotScript.ChangeEquipState(false)
        else
            local equipTime = cachedInventoryManagerClient.GetItemEquipTime(payload.item)
            if equipTime ~= nil and equipTime > 0 then
                slotScript.ChangeEquipState(true)
            else
                slotScript.ChangeEquipState(false)
            end     
        end

        slotScript.Refresh()
    end

    local function RefreshQuickSlotStates()
        for i = 1, #cachedQuickSlotUIScripts do
            ApplyQuickSlotState(cachedQuickSlotUIScripts[i])
        end
    end    

    local function ClearQuickSlotUI()
        for i = 1, #cachedQuickSlotUIScripts do
            local quickSlotUIScript = cachedQuickSlotUIScripts[i]
            quickSlotUIScript.Clear()
            quickSlotUIScript.Refresh()            
        end
    end        

    local function UpdateQuickSlotCount()
        if cachedInventoryManagerClient == nil then
            return
        end

        if quickSlotMaxCount > #cachedQuickSlotUIScripts then
            quickSlotMaxCount = #cachedQuickSlotUIScripts
        end

        for i = 1, #cachedQuickSlotUIScripts do
            cachedQuickSlotUIScripts[i].SetActive(i <= quickSlotMaxCount)
        end

        cachedInventoryManagerClient.SetQuickSlotCount(quickSlotMaxCount)
    end

    local function RefreshQuickSlotUI()
        if cachedInventoryManagerClient == nil then
            return
        end

        local quickSlotPayloads = cachedInventoryManagerClient.GetQuickSlotPayloads()
        for i = 1, #cachedQuickSlotUIScripts do
            local quickSlotUIScript = cachedQuickSlotUIScripts[i]
            if quickSlotUIScript ~= nil then
                if quickSlotMaxCount < i then
                    quickSlotUIScript.SetActive(false)
                    quickSlotUIScript.ChangePayload(nil)
                else
                    if quickSlotPayloads[i] == nil then
                        quickSlotUIScript.SetActive(false)
                        quickSlotUIScript.ChangePayload(nil)
                        quickSlotUIScript.ShowBlockObject(false)
                    else
                        quickSlotUIScript.SetActive(true)
                        quickSlotUIScript.ChangePayload(quickSlotPayloads[i])                                            
                    end
                    ApplyQuickSlotState(quickSlotUIScript)
                end            
            end            
        end        
    end            

    local function RequestInvokeQuickSlot(quickSlotIndex)
        if quickSlotIndex == nil or quickSlotIndex < 1 or quickSlotIndex > quickSlotMaxCount then
            return false
        end

        if cachedInventoryManagerClient == nil or playerService == nil then
            return false
        end

        local player = playerService.localPlayer
        if player == nil or player.character == nil then
            return false
        end

        local quickSlotUIScript = cachedQuickSlotUIScripts[quickSlotIndex]
        if quickSlotUIScript == nil or quickSlotUIScript.GetPayload == nil then
            return false
        end

        local payload = quickSlotUIScript.GetPayload()
        if payload == nil or payload.item == nil then
            return false
        end

        local item = payload.item
        if item.amount ~= nil and item.consumeAtUse and item.amount < 1 then
            return false
        end

        if cachedInventoryManagerClient.IsInItemUseState() == false then
            cachedInventoryManagerClient.RequestToggleEquipItem(item)    
            return true        
        end
        
        return false        
    end

    local function CacheInventoryManagerClient()
        if cachedInventoryManagerClient == nil then
            cachedInventoryManagerClient = nil

            if serviceApi == nil or serviceApi.world == nil then
                return
            end

            local inventoryManagerVo = serviceApi.world:Find("InventoryManager")
            if inventoryManagerVo == nil then
                return
            end

            local inventoryManagerClientVo = inventoryManagerVo:Find("InventoryManagerClient")
            if inventoryManagerClientVo == nil then
                scriptObject:Log("Error, Failed to find InventoryManagerClient")
                return
            end

            local result = select(1, inventoryManagerClientVo:CastByType(typeof(sg.ScriptObject)))
            if result == false then
                scriptObject:Log("Error, Failed Type Cast to ScriptObject")
                return
            end
            
            cachedInventoryManagerClient = inventoryManagerClientVo:GetLua()
        end
        
        quickSlotMaxCount = cachedInventoryManagerClient.GetQuickSlotMaxCount()
    end

    local function RegisterInputServiceEvents()
        if inputService ~= nil then
            inputService.OnButtonAction:RemoveListener(this.OnButtonEvent)            
        end

        inputService = serviceApi and serviceApi.inputService or nil
        if inputService ~= nil then
            inputService.OnButtonAction:AddListener(this.OnButtonEvent)
        end
    end

    local function UnregisterInputServiceEvents()
        if inputService ~= nil then
            inputService.OnButtonAction:RemoveListener(this.OnButtonEvent)            
            inputService = nil
        end
    end
    

    local function CacheUIScripts()                

        openCloseAnimationController = nil

        local inventorySlotVo  = scriptObject.parent:Find("Area/QuickSlots")
        if inventorySlotVo ~= nil then
            local inventorySlotUIObject = ToUIObject(inventorySlotVo)
            if inventorySlotUIObject ~= nil then
                local _, animator = inventorySlotUIObject:GetComponentByType(typeof(sg.Animator))
                openCloseAnimationController = animator
            end
        end      
        
        if scriptObject ~= nil and scriptObject.parent ~= nil then            
            CacheQuickSlotUIScripts()
        else
            cachedQuickSlotUIScripts = {}
        end
    end

    local function RegisterInventoryManagerCallbacks()
        if cachedInventoryManagerClient == nil then
            return
        end

        if inventoryCallbacks ~= nil then
            return
        end

        inventoryCallbacks = {
            OnPickedUpItem = this.OnPickedUpItemCallback,
            OnItemChanged = this.OnItemChangedCallback,
            OnItemUseFinished = this.OnItemUseFinishedCallback,
            OnItemRemoved = this.OnItemRemovedCallback,
            OnAllItemsRemoved = this.OnAllItemsRemovedCallback,
            OnItemEquipChanged = this.OnItemEquipChangedCallback,
            OnItemCoolTimeChanged = this.OnItemCoolTimeChangedCallback,
            OnInitItemSlots = this.OnInitItemSlotsCallback
        }

        cachedInventoryManagerClient.AddInventoryCallbacks(inventoryCallbacks)
    end

    local function UnregisterInventoryManagerCallbacks()
        if cachedInventoryManagerClient ~= nil then
            cachedInventoryManagerClient.RemoveInventoryCallbacks(inventoryCallbacks)
        end

        inventoryCallbacks = nil
    end
  

    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        platformService = serviceApi.platformService
        playerService = serviceApi and serviceApi.playerService or nil
        isStarted = true        

        UnregisterInventoryManagerCallbacks()

        cachedInventoryManagerClient = nil        
        cachedQuickSlotUIScripts = {}        
        inventoryCallbacks = nil        

        areaVo = scriptObject.parent:Find("Area")

        CacheInventoryManagerClient()        

        this.Initiate(cachedInventoryManagerClient)
    end 

    function this.Initiate(inventoryManagerClient)
        if inventoryManagerClient == nil then
            return
        end

        cachedInventoryManagerClient = inventoryManagerClient

        CacheInventoryManagerClient()
        CacheUIScripts()                
        RegisterInputServiceEvents()
        UnregisterInventoryManagerCallbacks()
        RegisterInventoryManagerCallbacks()        

        this.ShowContent()
    end


    function this.ShowContent()
        if areaVo == nil then
            return
        end

        isContentVisible = true
        areaVo:SetActive(true)        

        ClearQuickSlotUI()
        RefreshQuickSlotUI()
    end

    function this.HideContent()
        if areaVo == nil then
            return
        end

        pressedQuickSlotActionName = nil
        pressedTouchPosition = nil        

        isContentVisible = false
        areaVo:SetActive(false)                
    end
    
    function this.OnDestroy()
        isStarted = false        
        UnregisterInputServiceEvents()
        UnregisterInventoryManagerCallbacks()        
        isContentVisible = false
        playerService = nil
        cachedInventoryManagerClient = nil        
        cachedQuickSlotUIScripts = {}        
    end

    function this.OnEnable()
        if isStarted == false then
            return
        end         
        
        UnregisterInventoryManagerCallbacks()
        RegisterInventoryManagerCallbacks()
        RefreshQuickSlotUI()
    end

    function this.OnDisable()        
        UnregisterInventoryManagerCallbacks()
        ClearQuickSlotUI()
    end

    function this.OnPickedUpItemCallback(player, itemId, count, isQuickSlot)
        if player == nil or itemId == nil or itemId == "" then
            return
        end

        if isQuickSlot == true then
            RefreshQuickSlotUI()
        end
    end

    function this.OnItemChangedCallback(player, item, delta, isQuickSlot)
        if player == nil or item == nil then
            return
        end

        if isQuickSlot == true then
            RefreshQuickSlotUI()
        end
    end
    
    function this.OnItemUseFinishedCallback(player, item)
        RefreshQuickSlotUI()            
    end

    function this.OnItemRemovedCallback(player, itemId)
        RefreshQuickSlotUI()            
    end

    function this.OnAllItemsRemovedCallback(player)
        RefreshQuickSlotUI()            
    end

    function this.OnItemEquipChangedCallback(player, item, equipTime)
        RefreshQuickSlotStates()
    end

    function this.OnItemCoolTimeChangedCallback(player, item, coolTimeState)
        RefreshQuickSlotStates()
    end

    function this.OnInitItemSlotsCallback()
        RefreshQuickSlotUI()        
    end

    function this.OnButtonEvent(actionName, buttonState, point, pointerId)
        if isContentVisible ~= true then
            return
        end

        local quickSlotIndex = GetQuickSlotIndexByActionName(actionName)
        if quickSlotIndex == nil then
            return
        end

        if pressedQuickSlotActionName ~= nil and pressedQuickSlotActionName ~= actionName then
            pressedQuickSlotActionName = nil
            pressedTouchPointerId = nil
            pressedTouchPosition = point
            return;
        end

        if IsButtonPressed(buttonState) == true then
            if pointerId ~= -99 then
                pressedQuickSlotActionName = actionName
                pressedTouchPosition = point
                pressedTouchPointerId = pointerId
            else
                RequestInvokeQuickSlot(quickSlotIndex)
                pressedQuickSlotActionName = nil
                pressedTouchPointerId = nil
                pressedTouchPosition = nil
            end

            return
        end

        if IsButtonReleased(buttonState) == true then
            if pressedQuickSlotActionName == nil then
                return
            end

            if pointerId ~= -99 then
                if pressedTouchPosition ~= nil and pressedTouchPointerId == pointerId then
                    local moved = Distance(pressedTouchPosition, point) >= THRESHOLD_DIFF_POINT_QUICK_SLOT
                    if moved == false then
                        RequestInvokeQuickSlot(quickSlotIndex)
                    end
                end
            end

            pressedQuickSlotActionName = nil
            pressedTouchPointerId = nil
            pressedTouchPosition = nil            
        end
    end 

    function this.OnItemEquippedHandler(item)
        if cachedInventoryManagerClient == nil or item == nil or cachedInventoryManagerClient.UpdateItemEquipTime == nil then
            return
        end

        cachedInventoryManagerClient.UpdateItemEquipTime(item, true)
        RefreshQuickSlotStates()
    end

    function this.OnItemUnequippedHandler(item)
        if cachedInventoryManagerClient == nil or item == nil or cachedInventoryManagerClient.UpdateItemEquipTime == nil then
            return
        end

        cachedInventoryManagerClient.UpdateItemEquipTime(item, false)
        RefreshQuickSlotStates()
    end

    function this.ShowAllSlotBlockObject(show)
        if cachedQuickSlotUIScripts == nil then
            return
        end

        if #cachedQuickSlotUIScripts == 0 then
            return
        end

        for i = 1, #cachedQuickSlotUIScripts do
            if quickSlotMaxCount >= i then
                local slotUI = cachedQuickSlotUIScripts[i]
                if slotUI ~= nil then
                    slotUI.ShowBlockObject(show)
                end            
            end
        end
    end

    function this.ShowEvent()        
        this.ShowContent()
    end

    function this.HideEvent()        
        this.HideContent()
    end

    function this.OnSlotClickEvent(slotOwnerVo)
        --[[if slotOwnerVo == nil or cachedInventoryManagerClient == nil then
            return
        end

        local quickSlotUIScript = FindScriptInChildren(slotOwnerVo, "QuickSlotUIScipt")
        if quickSlotUIScript == nil or quickSlotUIScript.GetPayload == nil then
            return
        end

        local payload = quickSlotUIScript.GetPayload()
        if payload == nil or payload.item == nil then
            return
        end

        cachedInventoryManagerClient.RequestToggleEquipItem(payload.item)]]--
    end
