
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject    

    local inputService = nil

    local inventoryUIScript = nil
    local quickSlotBarUIScript = nil
    local showButton = nil
    local hideButton = nil
    local isStarted = false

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

    local showInventory = false    
    this.InventoryHotkeyActionName = __EX_VARIABLE__.string("Inventory Open Close")
    local escapeInputEventActionName = "Setting"

    local function IsButtonPressed(buttonState)
        return buttonState ~= nil
            and sg ~= nil
            and sg.ButtonState ~= nil
            and buttonState == sg.ButtonState.Press
    end
    
    local function CachingControlUIScript()
        if scriptObject == nil then
            return
        end

        local inventoyUIVo = scriptObject.parent:Find("InventoryUI/InventoryUIScript")
        if inventoyUIVo ~= nil then
            inventoryUIScript = inventoyUIVo:GetLua()
        end

        local quickSlotsBarVo = scriptObject.parent:Find("QuickSlotBarUI/QuickSlotBarUIScript")
        if quickSlotsBarVo ~= nil then
           quickSlotBarUIScript = quickSlotsBarVo:GetLua()
        end

    end    

    local function RefreshShowUI()
        if inventoryUIScript == nil or quickSlotBarUIScript == nil then
            return false
        end

        if showInventory then
            inventoryUIScript.ShowEvent()
            quickSlotBarUIScript.HideEvent()            
        else
            inventoryUIScript.HideEvent()
            quickSlotBarUIScript.ShowEvent()
        end

        return true
    end

    local function ToggleShowUI()
        CachingControlUIScript()
        if inventoryUIScript == nil or quickSlotBarUIScript == nil then
            return
        end

        showInventory = not showInventory

        RefreshShowUI()
    end    

      local function OnButtonEvent(actionName, buttonState, point, pointerId)
        if IsButtonPressed(buttonState) ~= false then
            return
        end

        if actionName == this.InventoryHotkeyActionName then
            ToggleShowUI()
            return
        end       
        
        if actionName == escapeInputEventActionName then
            if showInventory == false then
                return
            end
            
            showInventory = false
            RefreshShowUI()
        end

    end

    local function RegisterInputServiceEvents()
        if inputService ~= nil then
            inputService.OnButtonAction:RemoveListener(OnButtonEvent)
        end
        
        if inputService ~= nil then
            inputService.OnButtonAction:AddListener(OnButtonEvent)
        end
    end

    local function UnregisterInputServiceEvents()
        if inputService ~= nil then
            inputService.OnButtonAction:RemoveListener(OnButtonEvent)
            inputService = nil
        end
    end

    local function BindClickButton(path)
        local buttonVo = scriptObject.parent:Find(path)
        if buttonVo == nil then
            return nil
        end

        local buttonUIObject = ToUIObject(buttonVo)
        if buttonUIObject == nil then
            return nil
        end

        local found, button = buttonUIObject:GetComponentByType(typeof(sg.UI.Button))
        if found == false or button == nil then
            return nil
        end

        button.onClick:RemoveListener(this.OnClick)
        button.onClick:AddListener(this.OnClick)
        return button
    end

    local function UnregisterClickButtons()
        if showButton ~= nil then
            showButton.onClick:RemoveListener(this.OnClick)
            showButton = nil
        end

        if hideButton ~= nil then
            hideButton.onClick:RemoveListener(this.OnClick)
            hideButton = nil
        end
    end

    function this.IsStarted()
        return isStarted
    end
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        inputService = serviceApi.inputService

        isStarted = true

        this.Initiate(nil)
    end    

    function this.Initiate(inventoryManagerClient)
        if inventoryManagerClient == nil then
            return
        end

        if inventoryUIScript ~= nil then
            return
        end

        CachingControlUIScript()

        if inventoryUIScript ~= nil then
            inventoryUIScript.Initiate(inventoryManagerClient)
        end
        if quickSlotBarUIScript ~= nil then
            quickSlotBarUIScript.Initiate(inventoryManagerClient)
        end
        
        if RefreshShowUI() == false then
            scriptObject:AsyncCall(function()
                sg.WaitForSeconds(0.01)
                CachingControlUIScript()
                RefreshShowUI()
            end)
        end
        RegisterInputServiceEvents()
        showButton = BindClickButton("InventoryUI/Btn_Show")
        hideButton = BindClickButton("InventoryUI/Btn_Hide")       
    end
    
    
    function this.OnDestroy()
        UnregisterClickButtons()
        UnregisterInputServiceEvents()
        quickSlotBarUIScript = nil
        inventoryUIScript = nil        
    end    

    function this.OnClick()
        ToggleShowUI()
    end

