    local this = __CREATOR__.new()

    ---@type sg.ScriptObject
    local scriptObject

    this.SlotText = __EX_VARIABLE__.component.text()
    this.Icon = _VCOMPONENT_.image()
    this.IconObject = __EX_VARIABLE__.gameEntity()
    this.CoolTimeObject = __EX_VARIABLE__.gameEntity()
    this.EquippedObject = __EX_VARIABLE__.gameEntity()
    this.OnStateSlotRoot = __EX_VARIABLE__.gameEntity()
    this.OffStateSlotRoot = __EX_VARIABLE__.gameEntity()
    this.BlockObjects = __EX_VARIABLE__.list(__EX_VARIABLE__.gameEntity())
    
    local cooltimeSlider = nil    
    local cachedItem = nil      
    local lastCoolTimeValue = nil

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

    function this.OnStart()
        scriptObject = this.scriptObject
        if this.CoolTimeObject ~= nil then
            local coolTimeObject = ToUIObject(this.CoolTimeObject)
            if coolTimeObject ~= nil then
                local _, slider = coolTimeObject:GetComponentByType(typeof(sg.UI.Slider))
                cooltimeSlider = slider
            end
        end

        this.Refresh()
    end

    function this.OnDestroy()
        cachedItem = nil
    end    

    function this.SetActive(active)
        scriptObject.parent:SetActive(active)
    end

    function this.ChangeItem(item)        
        cachedItem = item
        lastCoolTimeValue = nil
    end

    function this.Clear()        
        cachedItem = nil               
        lastCoolTimeValue = nil
    end

    local function ShowOnState()
        if this.OnStateSlotRoot ~= nil then
            this.OnStateSlotRoot:SetActive(true)
        end

        if this.OffStateSlotRoot ~= nil then
            this.OffStateSlotRoot:SetActive(false)
        end
    end

    local function ShowOffState()
        if this.OnStateSlotRoot ~= nil then
            this.OnStateSlotRoot:SetActive(false)
        end

        if this.OffStateSlotRoot ~= nil then
            this.OffStateSlotRoot:SetActive(true)
        end
    end

    local function refreshCoolTime()
        if cooltimeSlider == nil then
            return
        end

        local value = 0
        if cachedItem ~= nil then
            local remaining = cachedItem.remainingCoolTime
            if remaining ~= nil and remaining > 0 then
                local total = cachedItem.coolTime
                if total ~= nil and total > 0 then
                    value = remaining / total
                end
            end
        end

        if value ~= lastCoolTimeValue then
            cooltimeSlider.value = value
            lastCoolTimeValue = value
        end
    end

    function this.Refresh()
        if cachedItem == nil then
            if this.IconObject ~= nil then
                this.IconObject:SetActive(false)
            end

            if this.SlotText ~= nil then
                this.SlotText.text = ""
            end

            refreshCoolTime()
            this.ShowEquipState(false)

            ShowOffState()
            return
        end

        ShowOnState()

        if this.IconObject ~= nil then
            this.IconObject:SetActive(true)
        end

        if this.Icon ~= nil then
            this.Icon.sprite = cachedItem.itemIcon
        end

        if this.SlotText ~= nil then
            if cachedItem.amount ~= nil and cachedItem.amount >= 2 then
                this.SlotText.text = tostring(cachedItem.amount)
            else
                this.SlotText.text = ""
            end
        end

        refreshCoolTime()
    end

    function this.OnUpdate(delta)
        refreshCoolTime()
    end

    function this.ShowEquipState(state)
        if this.EquippedObject == nil then
            return
        end            
        
        this.EquippedObject:SetActive(state)
    end

    function this.ShowBlockObjects(show)
        if this.BlockObjects == nil then 
            return
        end

        for _, blockObj  in ipairs(this.BlockObjects) do
            blockObj:SetActive(show)
        end
    end
