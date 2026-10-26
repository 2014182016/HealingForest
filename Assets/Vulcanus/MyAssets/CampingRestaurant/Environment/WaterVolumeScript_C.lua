
    local this = __CREATOR__.new()

    this.WaterCollider = _VCOMPONENT_.boxCollider()
    this.OnCameraEntered = sg.Event.new()
    this.OnCameraExited  = sg.Event.new()
    this.ScreenEffect    = __EX_VARIABLE__.gameEntity()

    local serviceApi
    local scriptObject
    local cameraService
    local uiService
    local screenEffectInstance
    local cameraWasInside = false

    local function resolveCameraEntity()
        if cameraService == nil then return nil end

        local gameCamera = cameraService:GetGameCamera()
        if gameCamera ~= nil then
            return gameCamera
        end

        local liveController = cameraService:GetLiveCameraController()
        if liveController ~= nil then
            return liveController
        end

        local mainCamera = cameraService:GetMainCamera()
        if mainCamera ~= nil then
            return mainCamera
        end

        return nil
    end

    local function isCameraInsideVolume()
        local collider = this.WaterCollider
        if collider == nil then return false end

        local cameraEntity = resolveCameraEntity()
        if cameraEntity == nil then return false end

        local localPos = collider.transform:InverseTransformPoint(cameraEntity.position)
        local center = collider.center
        local size   = collider.size
        local hx = size.x * 0.5
        local hy = size.y * 0.5
        local hz = size.z * 0.5

        return localPos.x >= center.x - hx and localPos.x <= center.x + hx
           and localPos.y >= center.y - hy and localPos.y <= center.y + hy
           and localPos.z >= center.z - hz and localPos.z <= center.z + hz
    end

    local function onCameraEntered()
        print('[WaterVolume] camera entered water volume!')
        if screenEffectInstance then screenEffectInstance:SetActive(true) end
        this.OnCameraEntered:Call()
    end

    local function onCameraExited()
        print('[WaterVolume] camera exited water volume!')
        if screenEffectInstance then screenEffectInstance:SetActive(false) end
        this.OnCameraExited:Call()
    end

    function this.OnStart()

        serviceApi   = this.serviceApi
        scriptObject = this.scriptObject
        cameraService = serviceApi and serviceApi.cameraService or nil
        uiService     = serviceApi and serviceApi.uiService or nil

        if this.ScreenEffect ~= nil and uiService ~= nil then
            screenEffectInstance = uiService:Instantiate(this.ScreenEffect)
            screenEffectInstance:SetParent(uiService.anchoredCanvas)
            screenEffectInstance:SetActive(false)
        end

    end

    function this.OnUpdate(delta)
        local inside = isCameraInsideVolume()
        if inside and not cameraWasInside then
            onCameraEntered()
        elseif not inside and cameraWasInside then
            onCameraExited()
        end
        cameraWasInside = inside

    end

    function this.OnDisable()

        if cameraWasInside then
            onCameraExited()
        end
        cameraWasInside = false

    end

    function this.OnDestroy()

        if screenEffectInstance then
            screenEffectInstance:Destroy()
        end

    end

