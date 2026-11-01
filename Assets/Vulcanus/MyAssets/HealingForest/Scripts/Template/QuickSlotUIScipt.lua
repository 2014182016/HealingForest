    local this = __CREATOR__.new()
    local Type = sg.Type

    ---@type sg.ScriptObject
    local scriptObject
        
    this.OnClickEvent = sg.Event.new(Type.gameEntity)

    local cachedPayload = nil    
    local isEquipped = false

    local cachedItemSlotUIScript = nil
    local cachedRootVo = nil
    local isBlockState = false
    local clickButton = nil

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

    local function RegisterClickButton()
        local rootUIObject = ToUIObject(cachedRootVo)
        if rootUIObject == nil then
            return
        end

        local found, button = rootUIObject:GetComponentInChildrenByType(typeof(sg.UI.Button))
        if found == false or button == nil then
            return
        end

        if clickButton ~= nil then
            clickButton.onClick:RemoveListener(this.OnClick)
        end

        clickButton = button
        clickButton.onClick:RemoveListener(this.OnClick)
        clickButton.onClick:AddListener(this.OnClick)
    end

    function this.OnStart()
        scriptObject = this.scriptObject
        cachedRootVo = scriptObject.parent
        if cachedRootVo == nil then
            return
        end

        local itemSlotUIVo = cachedRootVo:Find("ItemSlotUIScript")
        if itemSlotUIVo ~= nil then
            cachedItemSlotUIScript = itemSlotUIVo:GetLua()
        end

        RegisterClickButton()
        this.Refresh()
    end

    function this.OnDestroy()        
        if clickButton ~= nil then
            clickButton.onClick:RemoveListener(this.OnClick)
            clickButton = nil
        end
        cachedRootVo = nil
        cachedItemSlotUIScript = nil
    end
    
    function this.SetActive(active)        
        if cachedRootVo == nil then
            return
        end
        
        cachedRootVo:SetActive(active)
    end

    function this.ChangePayload(payload)        
        cachedPayload = payload        

        if cachedItemSlotUIScript ~= nil then
            if cachedPayload ~= nil and cachedPayload.item ~= nil then
                cachedItemSlotUIScript.ChangeItem(cachedPayload.item)
            else
                cachedItemSlotUIScript.ChangeItem(nil)                
            end
        end
    end

    function this.Clear()
        isEquipped = false
        cachedPayload = nil
        isBlockState = false

        if cachedItemSlotUIScript ~= nil then
            cachedItemSlotUIScript.ChangeItem(nil)
        end
    end

    function this.Refresh()
        if cachedItemSlotUIScript == nil then            
            return
        end

        cachedItemSlotUIScript.ShowEquipState(isEquipped)
        cachedItemSlotUIScript.ShowBlockObjects(isBlockState)
        cachedItemSlotUIScript.Refresh()
    end

    function this.ShowBlockObject(show)
        isBlockState = show
        cachedItemSlotUIScript.ShowBlockObjects(show)
    end

    function this.GetPayload()
        return cachedPayload
    end

    function this.ChangeEquipState(state)
        isEquipped = state
    end
    
    function this.OnClick()
        if scriptObject == nil then
            scriptObject = this.scriptObject
        end

        if scriptObject == nil or scriptObject.parent == nil or this.OnClickEvent == nil then
            return
        end

        this.OnClickEvent:Call(scriptObject.parent)
    end
