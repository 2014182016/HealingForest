
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject

    this.promptVo = __EX_VARIABLE__.interactPrompt()

    this.interactUI   = __EX_VARIABLE__.gameEntity()
    this.interactGauge = __EX_VARIABLE__.gameEntity()
    this.promptText   = __EX_VARIABLE__.component.text()
    this.actionText   = __EX_VARIABLE__.component.text()
    this.progress     = __EX_VARIABLE__.component.image()
    this.mobileIcons  = __EX_VARIABLE__.list(__EX_VARIABLE__.gameEntity())
    this.pcIcons      = __EX_VARIABLE__.list(__EX_VARIABLE__.gameEntity())

    local promptVo       = nil
    local inputService   = nil
    local progress       = nil
    local handler        = nil
    local isHolding      = false
    local holdElapsed    = 0
    local isActive       = false
    local interactUI     = nil
    local interactGauge  = nil
    local mobileIcons    = nil
    local pcIcons        = nil
    local platformService = nil

    local function ResolveComponentLookupTarget(vo)
        if vo == nil then
            return nil
        end

        local ok, uiObject = vo:CastByType(typeof(sg.UI.UIObject))
        if ok and uiObject ~= nil then
            return uiObject
        end

        local worldOk, worldObject = vo:CastByType(typeof(sg.WorldObject))
        if worldOk and worldObject ~= nil then
            return worldObject
        end

        return nil
    end

    local function updatePlatformIcon()
        local isMobile = platformService ~= nil and platformService.isMobile == true
        if mobileIcons ~= nil then
            for _, icon in ipairs(mobileIcons) do
                if icon ~= nil then icon:SetActive(isMobile) end
            end
        end
        if pcIcons ~= nil then
            for _, icon in ipairs(pcIcons) do
                if icon ~= nil then icon:SetActive(not isMobile) end
            end
        end
    end

    local function setDefaultMode()
        if interactUI    ~= nil then interactUI:SetActive(true)   end
        if interactGauge ~= nil then interactGauge:SetActive(false) end
    end

    local function setHoldingMode()
        if interactUI    ~= nil then interactUI:SetActive(false) end
        if interactGauge ~= nil then interactGauge:SetActive(true)  end
    end

    local function applyBinding()
        if handler == nil or promptVo == nil then return end
        handler:Rebind(promptVo.inputActionName, promptVo.inputBindingName)
    end

    local function startHold()
        if isHolding then return end

        isHolding   = true
        holdElapsed = 0
        if progress ~= nil then
            progress.fillAmount = 0
        end
        setHoldingMode()
    end

    local function cancelHold()
        isHolding   = false
        holdElapsed = 0
        if progress ~= nil then
            progress.fillAmount = 0
        end
        setDefaultMode()
    end

    local function onButtonEvent(actionName, buttonState, point, pointerId)
        if not isActive then return end
        if promptVo == nil then return end
        if actionName ~= promptVo.inputActionName then return end

        if buttonState == sg.ButtonState.Press then
            if promptVo.holdTime <= 0 then
                promptVo:Interact()
            else
                startHold()
            end
        elseif buttonState == sg.ButtonState.Release then
            cancelHold()
        end
    end

    this:Watch("promptVo", function(value)
        promptVo = value

        if this.promptText ~= nil then
            this.promptText.text = value.promptText
        end
        if this.actionText ~= nil then
            this.actionText.text = value.actionText
        end

        applyBinding()

        print("[InteractPromptUI][watch] promptVo received. actionText =", value.actionText,
              "inputActionName =", value.inputActionName,
              "holdTime =", value.holdTime)
    end)

    function this.OnEnable()
        isActive = true
        if progress ~= nil then
            progress.raycastTarget = true
        end
        setDefaultMode()
        updatePlatformIcon()
    end

    function this.OnDisable()
        isActive = false
        cancelHold()
    end

    function this.OnStart()
        serviceApi    = this.serviceApi
        scriptObject  = this.scriptObject
        progress      = this.progress
        interactUI    = this.interactUI
        interactGauge = this.interactGauge
        mobileIcons   = this.mobileIcons
        pcIcons       = this.pcIcons
        inputService  = serviceApi.inputService
        platformService = serviceApi.platformService

        if progress ~= nil then
            progress.fillAmount    = 0
            progress.raycastTarget = true
        end

        local lookupTarget = ResolveComponentLookupTarget(scriptObject.parent)
        if lookupTarget ~= nil then
            local found, h = lookupTarget:GetComponentInChildrenByType(typeof(sg.InputBindingHandler))
            if found and h ~= nil then
                handler = h
            end
        end
        applyBinding()

        inputService.OnButtonAction:AddListener(onButtonEvent)
        setDefaultMode()
        updatePlatformIcon()
    end

    function this.OnUpdate(deltaTime)
        if not isHolding then return end
        if promptVo == nil then return end

        holdElapsed = holdElapsed + deltaTime
        local t = holdElapsed / promptVo.holdTime

        if t >= 1 then
            isHolding = false
            if progress ~= nil then
                progress.fillAmount = 1
            end
            print("[InteractPromptUI] OnInteracted holdElapsed =", holdElapsed, "holdTime =", promptVo.holdTime)
            promptVo:Interact()
            holdElapsed = 0
            if progress ~= nil then
                progress.fillAmount = 0
            end
            setDefaultMode()
        else
            if progress ~= nil then
                progress.fillAmount = t
            end
        end
    end

    function this.OnDestroy()
        if inputService ~= nil then
            inputService.OnButtonAction:RemoveListener(onButtonEvent)
        end
        -- OnDestroy 단계에서는 파괴된 UI(progress)에 접근하면 NRE 발생.
        -- cancelHold() 대신 UI 갱신 없이 상태 플래그만 정리한다.
        isHolding       = false
        holdElapsed     = 0
        promptVo        = nil
        inputService    = nil
        progress        = nil
        handler         = nil
        interactUI      = nil
        interactGauge   = nil
        mobileIcons     = nil
        pcIcons         = nil
        platformService = nil
    end
