    local this = __CREATOR__.new()
    local Type = sg.Type

    ---@type sg.ServiceApi
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
        
    this.OnClickEvent = sg.Event.new(Type.gameEntity)

    local cachedPayload = nil    
    local isEquipped = false

    local cachedItemSlotUIScript = nil
    local cachedRootVo = nil
    local ownerUIVo = nil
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
        if ownerUIVo == nil then
            return
        end

        local found, button = ownerUIVo:GetComponentInChildrenByType(typeof(sg.UI.Button))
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
        serviceApi = this.serviceApi
        cachedRootVo = scriptObject.parent
        if cachedRootVo == nil then
            return
        end

        ownerUIVo = ToUIObject(cachedRootVo)
        if ownerUIVo ~= nil then
            ownerUIVo.OnDragPrepare:RemoveListener(this.OnDragPrepare)
            ownerUIVo.OnDragPrepare:AddListener(this.OnDragPrepare)

            ownerUIVo.OnDragBegin:RemoveListener(this.OnDragBeginSlot)
            ownerUIVo.OnDragBegin:AddListener(this.OnDragBeginSlot)            
        end

        local itemSlotUIVo = cachedRootVo:Find("ItemSlotUIScript")
        if itemSlotUIVo ~= nil then
            cachedItemSlotUIScript = itemSlotUIVo:GetLua()
        end

        this.Refresh()
    end

    function this.OnDragPrepare(draggedVo)
        if serviceApi == nil or serviceApi.uiService == nil then
            return
        end

        if cachedPayload ~= nil and cachedPayload.item ~= nil then
            return    
        end

        serviceApi.uiService:CancelDrag()
        serviceApi.uiService:ClearDragPayload()
    end

    -- 드래그가 시작되면 payload를 드래그 세션에 넘긴다. 테이블 소유는 이 스크립트에 남는다.
    -- 수량이 바닥난 아이템은 끌 수 없으므로 넘기지 않고 세션을 취소한다.    

    function this.OnDragBeginSlot(draggedVo)
        if serviceApi == nil or serviceApi.uiService == nil then
            return
        end

        if cachedPayload == nil or cachedPayload.item == nil then
            return
        end

        local uiService = serviceApi.uiService

        local item = cachedPayload.item
        if item.consumeAtUse and item.amount < 1 then
            uiService:CancelDrag()
            return
        end
        
        uiService.dragPayload = cachedPayload        

        local dragDummy = uiService.dragDummy
        if dragDummy ~= nil then
            local scriptUIVo = dragDummy:Find("Script")
            if scriptUIVo ~= nil then
                local scriptVo = scriptUIVo:GetLua()
                if scriptVo ~= nil then
                    scriptVo.ChangeIcon(cachedPayload.item)
                end                
            end
        end
    end

    function this.OnDestroy()        
        if clickButton ~= nil then
            clickButton.onClick:RemoveListener(this.OnClick)
            clickButton = nil
        end

        if ownerUIVo ~= nil then
            ownerUIVo.OnDragPrepare:RemoveListener(this.OnDragPrepare)
            ownerUIVo.OnDragBegin:RemoveListener(this.OnDragBeginSlot)
            ownerUIVo = nil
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
            if cachedPayload ~= nil then
                cachedItemSlotUIScript.ChangeItem(cachedPayload.item)
            else
                cachedItemSlotUIScript.ChangeItem(nil)
            end            
        end
    end

    function this.Clear()
        isEquipped = false
        cachedPayload = nil

        if cachedItemSlotUIScript ~= nil then
            cachedItemSlotUIScript.ChangeItem(nil)
        end
    end

    function this.Refresh()
        if cachedItemSlotUIScript == nil then            
            return
        end

        cachedItemSlotUIScript.ShowEquipState(isEquipped)
        cachedItemSlotUIScript.Refresh()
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
