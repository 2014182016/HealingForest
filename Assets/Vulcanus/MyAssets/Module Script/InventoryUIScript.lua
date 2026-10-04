
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local uiService = nil    
    local playerService = nil    
    local cachedInventoryManagerClient = nil
    local cachedScrollUIScript = nil
    local cachedInventorySlotsVo = nil
    local cachedQuickSlotUIScripts = {}
    local cachedInventorySlotScripts = {}
    local registeredSlotClickSources = {}
    local registeredDropTargetVos = {}
    local inventoryCallbacks = nil    
    local isStarted = false    
    local areaVo = nil
    local isOpened = false
    local showInvenBtnVo = nil
    local hideInvenBtnVo = nil
    local quickSlotMaxCount = 0
    local openCloseAnimationController = nil    
    local isBlockState = false
    local inputService = nil
    local slotSpace = 7
    local maxSlotCount = 10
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

    this.BlockObject = __EX_VARIABLE__.gameEntity()
    this.DragUISlot = __EX_VARIABLE__.gameEntity()
    this.DragActionName = __EX_VARIABLE__.string("Touch")

    local function Distance(a, b)
        local dx = (a.x or 0) - (b.x or 0)
        local dy = (a.y or 0) - (b.y or 0)
        return math.sqrt(dx * dx + dy * dy)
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
    
    local function FindScriptInParents(startVo, scriptName)
        local current = startVo
        while current ~= nil do
            local scriptVo = current:Find(scriptName)
            if scriptVo ~= nil then
                local result = select(1, scriptVo:CastByType(typeof(sg.ScriptObject)))
                if result then
                    local scriptLua = scriptVo:GetLua()
                    if scriptLua ~= nil then
                        return scriptLua
                    end
                end
            end

            current = current.parent
        end

        return nil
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

    local function RegisterSlotEvent(slotScript)
        if slotScript == nil or slotScript.OnClickEvent == nil then
            return
        end
        
        slotScript.OnClickEvent:RemoveListener(this.OnSlotClickEvent)
        slotScript.OnClickEvent:AddListener(this.OnSlotClickEvent)

        for i = #registeredSlotClickSources, 1, -1 do
            if registeredSlotClickSources[i] == slotScript then
                table.remove(registeredSlotClickSources, i)
            end
        end
        table.insert(registeredSlotClickSources, slotScript)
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

    local function ResolveComponentLookupTarget(vo)
        local uiObject = ToUIObject(vo)
        if uiObject ~= nil then
            return uiObject
        end

        if vo == nil then
            return nil
        end

        local ok, worldObject = vo:CastByType(typeof(sg.WorldObject))
        if ok == false then
            return nil
        end

        return worldObject
    end

    -- 드롭은 슬롯 하나하나가 아니라 슬롯 묶음이 받는다.
    -- UIObject가 부모를 거슬러 dropTarget을 찾으므로 컨테이너 단위로만 등록한다.
    --   Area/InventorySlots : 인벤토리 슬롯(Scroll View 아래)과 빈 영역
    --   Area/QuickSlots     : 퀵슬롯. InventorySlots의 자손이 아니라 따로 등록해야 한다.
    local function RegisterDropTarget(targetVo)
        local uiObject = ToUIObject(targetVo)
        if uiObject == nil then
            return
        end

        uiObject.OnDropAccepted:RemoveListener(this.OnDropAcceptEvent)
        uiObject.OnDropAccepted:AddListener(this.OnDropAcceptEvent) 

        for i = #registeredDropTargetVos, 1, -1 do
            if registeredDropTargetVos[i] == uiObject then
                table.remove(registeredDropTargetVos, i)
            end
        end
        table.insert(registeredDropTargetVos, uiObject)
    end

    local function UnregisterSlotRuntimeEvents()
        for i = 1, #registeredSlotClickSources do
            local source = registeredSlotClickSources[i]
            if source ~= nil and source.OnClickEvent ~= nil then
                source.OnClickEvent:RemoveListener(this.OnSlotClickEvent)
            end
        end

        for i = 1, #registeredDropTargetVos do
            local target = registeredDropTargetVos[i]
            if target ~= nil and target.OnDropAccepted ~= nil then
                target.OnDropAccepted:RemoveListener(this.OnDropAcceptEvent)
            end
        end

        registeredSlotClickSources = {}
        registeredDropTargetVos = {}
    end

    local function CacheQuickSlotUIScripts()
        cachedQuickSlotUIScripts = {}

        if scriptObject == nil or scriptObject.parent == nil then
            return
        end

        local quickSlotsVo = scriptObject.parent:Find("Area/QuickSlots")
        if quickSlotsVo == nil then
            return
        end        

        RegisterDropTarget(quickSlotsVo)

        local children = quickSlotsVo:GetChildren()
        for i = 1, #children do
            local quickSlotUIScript = FindScriptInChildren(children[i], "InventoryQuickSlotUIScipt")
            if quickSlotUIScript ~= nil then
                table.insert(cachedQuickSlotUIScripts, quickSlotUIScript)
                RegisterSlotEvent(quickSlotUIScript)
            end
        end
    end

    local function ApplySlotState(slotScript)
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
            ApplySlotState(cachedQuickSlotUIScripts[i])
        end
    end

    local function RefreshInventorySlotStates()
        for i = 1, #cachedInventorySlotScripts do
            ApplySlotState(cachedInventorySlotScripts[i])
        end
    end

    local function RefreshAllSlotStates()
        RefreshQuickSlotStates()
        RefreshInventorySlotStates()
    end    
    
    local function CreateInventorySlot(payload)
        if cachedScrollUIScript == nil or cachedScrollUIScript.AddNewChild == nil then
            return nil
        end

        local child = cachedScrollUIScript.AddNewChild()
        local inventorySlotScript = FindScriptInChildren(child, "InventorySlotScript")
        if inventorySlotScript == nil then
            return nil
        end

        inventorySlotScript.ChangePayload(payload)
        ApplySlotState(inventorySlotScript)
        RegisterSlotEvent(inventorySlotScript)
        return inventorySlotScript
    end

    local function ClearQuickSlotUI()
        for i = 1, #cachedQuickSlotUIScripts do
            local quickSlotUIScript = cachedQuickSlotUIScripts[i]
            quickSlotUIScript.Clear()
            quickSlotUIScript.Refresh()
        end
    end

    local function ClearInventoryUI()
        cachedInventorySlotScripts = {}
        if cachedScrollUIScript ~= nil and cachedScrollUIScript.RemoveAll ~= nil then
            cachedScrollUIScript.RemoveAll()
        end
    end

    local function ClearAllInventoryUI()
        ClearQuickSlotUI()
        ClearInventoryUI()
    end

    local function UpdateQuickSlotCount()
        if cachedInventoryManagerClient == nil then
            return
        end

        quickSlotMaxCount = cachedInventoryManagerClient.GetQuickSlotMaxCount()
        if quickSlotMaxCount > #cachedQuickSlotUIScripts then
            --quickSlotMaxCount = #cachedQuickSlotUIScripts
            scriptObject:Log("is too big InventoryManagerClient quick slot count then inventory quick slot ui count")
            return
        end

        for i = 1, #cachedQuickSlotUIScripts do
            cachedQuickSlotUIScripts[i].SetActive(i <= quickSlotMaxCount)
        end        
    end

    local function RefreshQuickSlotUI()
        if cachedInventoryManagerClient == nil then
            return
        end

        local quickSlotPayloads = cachedInventoryManagerClient.GetQuickSlotPayloads()
        for i = 1, quickSlotMaxCount do
            local quickSlotUIScript = cachedQuickSlotUIScripts[i]
            quickSlotUIScript.ChangePayload(quickSlotPayloads[i])
            ApplySlotState(quickSlotUIScript)
        end
    end

    local function RebuildInventoryUI(inventoryPayloads)
        ClearInventoryUI()

        for i = 1, #inventoryPayloads do
            local inventorySlotScript = CreateInventorySlot(inventoryPayloads[i])
            if inventorySlotScript ~= nil then
                table.insert(cachedInventorySlotScripts, inventorySlotScript)
            end
        end
    end

    local function RefreshInventoryUI()
        if cachedInventoryManagerClient == nil then
            return
        end

        local inventoryPayloads = cachedInventoryManagerClient.GetInventoryPayloads()
        if #cachedInventorySlotScripts ~= #inventoryPayloads then
            RebuildInventoryUI(inventoryPayloads)            
        end

        for i = 1, #inventoryPayloads do
            local payload = inventoryPayloads[i]
            local inventorySlotScript = cachedInventorySlotScripts[i]
            inventorySlotScript.ChangePayload(payload)
            ApplySlotState(inventorySlotScript)
        end        

        if cachedScrollUIScript ~= nil then            
            local maxInventoryCount = cachedInventoryManagerClient.GetQuickSlotMaxCount() * 3            
            local blockScroll = maxInventoryCount >= cachedInventoryManagerClient.GetInventoryPayloadCount()
            cachedScrollUIScript.SetScrollBlock(blockScroll)
        end
    end

    local function FindQuickSlotIndex(quickSlotUIScript)
        if quickSlotUIScript == nil then
            return nil
        end

        for i = 1, #cachedQuickSlotUIScripts do
            if cachedQuickSlotUIScripts[i] == quickSlotUIScript then
                return i
            end
        end

        CacheQuickSlotUIScripts()

        for i = 1, #cachedQuickSlotUIScripts do
            if cachedQuickSlotUIScripts[i] == quickSlotUIScript then
                return i
            end
        end

        return nil
    end

    local function FindInventorySlotIndex(inventorySlotScript)
        if inventorySlotScript == nil then
            return nil
        end

        for i = 1, #cachedInventorySlotScripts do
            if cachedInventorySlotScripts[i] == inventorySlotScript then
                return i
            end
        end

        return nil
    end

    local function IsInventoryAreaDropTarget(targetVo)
        if targetVo == nil then
            return false
        end

        -- targetVo는 C# 이벤트가 넘긴 UIObject라 비교 대상도 같은 캐스트를 거쳐야 한다.
        if cachedInventorySlotsVo ~= nil and targetVo == ToUIObject(cachedInventorySlotsVo) then
            return true
        end

        if cachedScrollUIScript ~= nil
            and cachedScrollUIScript.scriptObject ~= nil
            and cachedScrollUIScript.scriptObject.parent ~= nil
            and targetVo == ToUIObject(cachedScrollUIScript.scriptObject.parent) then
            return true
        end

        return false
    end

    local function GetSlotDescriptor(slotOwnerVo)
        if slotOwnerVo == nil then
            return nil
        end

        local quickSlotUIScript = FindScriptInChildren(slotOwnerVo, "InventoryQuickSlotUIScipt")
        if quickSlotUIScript ~= nil then
            local quickSlotIndex = FindQuickSlotIndex(quickSlotUIScript)
            if quickSlotIndex ~= nil then
                return {
                    slotType = "quickSlot",
                    index = quickSlotIndex,
                    script = quickSlotUIScript,
                }
            end
        end

        local inventorySlotScript = FindScriptInChildren(slotOwnerVo, "InventorySlotScript")
        if inventorySlotScript ~= nil then
            local inventorySlotIndex = FindInventorySlotIndex(inventorySlotScript)
            if inventorySlotIndex ~= nil then
                return {
                    slotType = "inventory",
                    index = inventorySlotIndex,
                    script = inventorySlotScript,
                }
            end
        end

        return nil
    end

    -- dropPosition은 OnDropAccepted가 넘겨준 드롭 화면 좌표다.
    local function ResolveDroppedSlotVo(dropPosition)
        if uiService == nil or dropPosition == nil then
            return nil
        end

        local hoveredVo = uiService:GetTopUIAtScreenPoint(dropPosition)
        local current = hoveredVo
        while current ~= nil do
            local uiObject = ToUIObject(current)
            if uiObject ~= nil and uiObject.draggable == true then
                return current
            end

            current = current.parent
        end

        return nil
    end

    local function RefreshAllInventoryUI()
        UpdateQuickSlotCount()
        RefreshQuickSlotUI()
        RefreshInventoryUI()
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
        if item.consumeAtUse and item.amount < 1 then
            return false
        end
        
        if cachedInventoryManagerClient.IsInItemUseState() == false then
            cachedInventoryManagerClient.RequestToggleEquipItem(item)
            return true        
        end
        
        return false
    end

    local function InitInventorySize()
        if areaVo == nil or cachedScrollUIScript == nil then
            return
        end

        if areaVo ~= nil then        
            local slotSize = cachedScrollUIScript.GetSlotSize()            
            local sizeDelta = areaVo.sizeDelta
            local curSlotCount = maxSlotCount - quickSlotMaxCount
            if curSlotCount <= 0 then
                scriptObject:Log("invalid current quick slot maxCount, InventoryManagerClient quickSlotMax value doesn`t bigger then 10 or smaller then 1")
                return
            end

            if curSlotCount > 0 then
                local substractWidth = ((slotSize.x + slotSpace) * curSlotCount)
                if substractWidth >= sizeDelta.x then
                    scriptObject:Log("invalid substract size : "..tostring(substractWidth))
                else
                    sizeDelta.x = sizeDelta.x - ((slotSize.x + slotSpace) * curSlotCount)
                    areaVo.sizeDelta = sizeDelta 
                end                
            end            
        end        
    end

    local function CacheInventoryManagerClient()
        if cachedInventoryManagerClient ~= nil then
            return
        end
        
        cachedInventoryManagerClient = nil

        if serviceApi == nil or serviceApi.world == nil then
            return
        end

        local inventoryManagerVo = serviceApi.world:Find("InventoryManager")
        if inventoryManagerVo == nil then
            scriptObject:Log("Error, Failed to find InventoryManager")
            return
        end

        local inventoryManagerClient = inventoryManagerVo:Find("InventoryManagerClient")
        if inventoryManagerClient == nil then
            scriptObject:Log("Error, Failed to find InventoryManagerClient")
            return
        end

        local result = select(1, inventoryManagerClient:CastByType(typeof(sg.ScriptObject)))
        if result == false then
            scriptObject:Log("Error, Failed Type Cast to ScriptObject")
            return
        end

        cachedInventoryManagerClient = inventoryManagerClient:GetLua()
    end    

    local function CacheUIScripts()
        cachedScrollUIScript = nil
        cachedInventorySlotsVo = nil
        cachedQuickSlotUIScripts = {}
        openCloseAnimationController = nil

        local inventorySlotVo  = scriptObject.parent:Find("Area/InventorySlots")
        if inventorySlotVo ~= nil then
            cachedInventorySlotsVo = inventorySlotVo
            local lookupTarget = ResolveComponentLookupTarget(inventorySlotVo)
            if lookupTarget ~= nil then
                local _, animator = lookupTarget:GetComponentByType(typeof(sg.Animator))
                openCloseAnimationController = animator
            end
            RegisterDropTarget(inventorySlotVo)
        end        

        if scriptObject ~= nil and scriptObject.parent ~= nil then
            --cachedScrollUIScript = FindScriptInParents(scriptObject.parent, "ScrollUIScript")
            cachedScrollUIScript = FindScriptInChildren(scriptObject.parent, "ScrollUIScript")
            CacheQuickSlotUIScripts()
        end
    end

    local function PlayOpenCloseAnimation()
        if openCloseAnimationController == nil then
            return
        end

        if isOpened == true then
            openCloseAnimationController:Play("InventoryOpen", 0)
        else
            openCloseAnimationController:Play("InventoryClose", 0)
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

    local function RefreshInventoryState()
        if scriptObject == nil then
            return
        end
        
        if showInvenBtnVo == nil then
            showInvenBtnVo = scriptObject.parent:Find("Btn_Show")
        end

        if hideInvenBtnVo == nil then
            hideInvenBtnVo = scriptObject.parent:Find("Btn_Hide")
        end

        if showInvenBtnVo ~= nil then
            showInvenBtnVo:SetActive(isOpened == false)
        end

        if hideInvenBtnVo ~= nil then
            hideInvenBtnVo:SetActive(isOpened)
        end

        if isOpened then
            this.ActiveArea(true)
        else
            this.ActiveArea(false)
        end

        if this.BlockObject ~= nil then
            this.BlockObject:SetActive(isBlockState)
        end
    end

    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        uiService = serviceApi.uiService
        playerService = serviceApi and serviceApi.playerService or nil
        isStarted = true        

        UnregisterInventoryManagerCallbacks()
        UnregisterSlotRuntimeEvents()

        cachedInventoryManagerClient = nil
        cachedScrollUIScript = nil
        cachedInventorySlotsVo = nil
        cachedQuickSlotUIScripts = {}
        cachedInventorySlotScripts = {}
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

        CacheUIScripts() 
        RegisterInputServiceEvents()              
        RegisterInventoryManagerCallbacks()
        RefreshAllInventoryUI()
        InitInventorySize()
        RefreshInventoryState()

        if this.DragUISlot ~= nil then
            this.DragUISlot:SetActive(false)
        end

        this.PrepareForDragUI()
    end

    function this.ActiveArea(active)
        if areaVo == nil then
            return
        end

        areaVo:SetActive(active)
    end    

    
    function this.OnDestroy()
        isStarted = false                
        UnregisterInventoryManagerCallbacks()
        ClearAllInventoryUI()
        UnregisterInputServiceEvents()
        UnregisterSlotRuntimeEvents()
        playerService = nil
        cachedInventoryManagerClient = nil
        cachedScrollUIScript = nil
        cachedInventorySlotsVo = nil
        cachedQuickSlotUIScripts = {}
        cachedInventorySlotScripts = {}
    end

    function this.OnEnable()
        if isStarted == false then
            return
        end

        if serviceApi == nil then
            serviceApi = this.serviceApi
        end

        if scriptObject == nil then
            scriptObject = this.scriptObject
        end

        playerService = serviceApi and serviceApi.playerService or nil
        CacheInventoryManagerClient()
        CacheUIScripts()        
        UnregisterInventoryManagerCallbacks()
        RegisterInventoryManagerCallbacks()
        RefreshAllInventoryUI()
    end

    function this.OnDisable()        
        UnregisterInventoryManagerCallbacks()
        ClearAllInventoryUI()
    end    

    function this.OnPickedUpItemCallback(player, itemId, count, isQuickSlot)
        if player == nil or itemId == nil or itemId == "" then
            return
        end

        if isQuickSlot == true then
            RefreshQuickSlotUI()
            return
        end

        if isQuickSlot == false then
            RefreshInventoryUI()
            return
        end

        RefreshAllInventoryUI()        
    end

    function this.OnItemChangedCallback(player, item, delta, isQuickSlot)
        if player == nil or item == nil then
            return
        end

        if isQuickSlot == true then
            RefreshQuickSlotUI()
            return
        end

        if isQuickSlot == false then
            RefreshInventoryUI()
            return
        end

        RefreshAllInventoryUI()
    end
    
    function this.OnItemUseFinishedCallback(player, item)
        RefreshAllInventoryUI()
    end

    function this.OnItemRemovedCallback(player, itemId)
        RefreshAllInventoryUI()
    end

    function this.OnAllItemsRemovedCallback(player)
        RefreshAllInventoryUI()
    end

    function this.OnItemEquipChangedCallback(player, item, equipTime)
        RefreshAllSlotStates()
    end

    function this.OnItemCoolTimeChangedCallback(player, item, coolTimeState)
        RefreshAllSlotStates()
    end        

    function this.OnInitItemSlotsCallback()
        RefreshQuickSlotUI()
    end

    function this.OnButtonEvent(actionName, buttonState, point, pointerId)
        if isOpened ~= true then
            return
        end
        
        local quickSlotIndex = GetQuickSlotIndexByActionName(actionName)
        if quickSlotIndex == nil then
            return
        end                

        if pressedQuickSlotActionName ~= nil and pressedQuickSlotActionName ~= actionName then
            pressedQuickSlotActionName = nil
            pressedTouchPointerId = nil
            pressedTouchPosition = nil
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

        if uiService ~= nil then
            if uiService.isDragging == true then
                pressedQuickSlotActionName = nil
                pressedTouchPointerId = nil
                pressedTouchPosition = nil
                return
            end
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
        if cachedInventoryManagerClient == nil then
            return
        end

        cachedInventoryManagerClient.UpdateItemEquipTime(item, true)
        RefreshAllSlotStates()
    end

    function this.OnItemUnequippedHandler(item)
        if cachedInventoryManagerClient == nil or item == nil or cachedInventoryManagerClient.UpdateItemEquipTime == nil then
            return
        end

        cachedInventoryManagerClient.UpdateItemEquipTime(item, false)
        RefreshAllSlotStates()
    end

    function this.ShowEvent()
        isOpened = true
        RefreshInventoryState()
        RefreshInventoryUI()
        PlayOpenCloseAnimation()
    end

    function this.HideEvent()
        isOpened = false
        RefreshInventoryState()
        PlayOpenCloseAnimation()

        pressedQuickSlotActionName = nil
        pressedTouchPosition = nil 
    end

    -- receiverVo   : 드롭을 받은 UIObject (InventorySlots 또는 QuickSlots 묶음)
    -- draggedVo    : 끌려온 UIObject (슬롯 자신)
    -- dropPosition : 드롭이 일어난 화면 좌표. 어느 슬롯 위에 떨어졌는지 판정에 쓴다.
    function this.OnDropAcceptEvent(receiverVo, draggedVo, dropPosition)
        if receiverVo == nil or draggedVo == nil then
            return
        end

        local sourceSlot = GetSlotDescriptor(draggedVo)
        if sourceSlot == nil then
            return
        end

        -- payload는 드래그 세션이 나른다. 이 핸들러가 도는 동안에만 유효하다.
        if uiService == nil then
            return
        end

        local payload = uiService.dragPayload
        if payload == nil or payload.item == nil then
            return
        end

        if cachedInventoryManagerClient == nil then
            return
        end        

        local targetSlot = GetSlotDescriptor(ResolveDroppedSlotVo(dropPosition))
        if targetSlot == nil then
            if IsInventoryAreaDropTarget(receiverVo) == true then
                if sourceSlot.slotType ~= "quickSlot" or cachedInventoryManagerClient.MoveQuickSlotPayloadToInventoryEnd == nil then
                    return
                end

                if cachedInventoryManagerClient.MoveQuickSlotPayloadToInventoryEnd(sourceSlot.index) == true then
                    RefreshAllInventoryUI()
                end
                return
            end
            return
        end

        if sourceSlot.slotType == targetSlot.slotType and sourceSlot.index == targetSlot.index then
            return
        end

        if cachedInventoryManagerClient.MoveSlotPayload == nil then
            return
        end

        if cachedInventoryManagerClient.MoveSlotPayload(sourceSlot.slotType, sourceSlot.index, targetSlot.slotType, targetSlot.index) == true then
            RefreshAllInventoryUI()
        end
    end

    function this.PrepareForDragUI()
        if this.DragUISlot == nil then
            return
        end                

        if uiService == nil then
            return
        end

        uiService:DestroyDragDummy()

        local ui = uiService:Instantiate(this.DragUISlot)
        if ui == nil then
            return
        end

        ui:SetActive(false)        
        uiService:RegisterDragDummy(ui)        
    end

    function this.OnSlotClickEvent(slotOwnerVo)
        if slotOwnerVo == nil or cachedInventoryManagerClient == nil then
            return
        end

        local slotScript = FindScriptInChildren(slotOwnerVo, "InventorySlotScript")
        if slotScript == nil then
            slotScript = FindScriptInChildren(slotOwnerVo, "InventoryQuickSlotUIScipt")
        end

        if slotScript == nil or slotScript.GetPayload == nil then
            return
        end

        local payload = slotScript.GetPayload()
        if payload == nil or payload.item == nil then
            return
        end

        cachedInventoryManagerClient.RequestToggleEquipItem(payload.item)
    end

    function this.ShowBlockObject(show)
        isBlockState = show

        if this.BlockObject == nil then
            return
        end

        this.BlockObject:SetActive(show)
    end
