-- Shared overhead framing balances kitchen and dining routes; forest stays outside the fit.
---@class KitchenTestCamera: MetaTables
---@type KitchenTestCamera: MetaTables
local this = __CREATOR__.new()
this.Controller = __EX_VARIABLE__.worldEntity()
this.Target = __EX_VARIABLE__.worldEntity()
---@type sg.GameCamera|nil
local outputCamera = nil
---@type sg.PlayerCameraController|nil
local camera = nil
local lastWidth, lastHeight = 0, 0

local function fitPlayArea()
    if camera == nil then return end
    if outputCamera == nil then
        outputCamera = this.serviceApi.world:Find("GameCamera", typeof(sg.GameCamera))
    end
    if outputCamera == nil then return end
    local width, height = outputCamera.pixelWidth, outputCamera.pixelHeight
    if width <= 0 or height <= 0 or (width == lastWidth and height == lastHeight) then return end
    lastWidth, lastHeight = width, height
    -- Aligned overhead view: equal depth for kitchen and dining at the same Z.
    -- Project bounds into the camera's horizontal plane before fitting.
    local pitch, yaw, halfFov = math.rad(70), math.rad(0), math.rad(30)
    local aspect, distance = width / height, 18.0
    local function includePoint(x, y, z)
        local right = x * math.cos(yaw) - z * math.sin(yaw)
        local forward = x * math.sin(yaw) + z * math.cos(yaw)
        local depthOffset = y * math.sin(pitch) - forward * math.cos(pitch)
        local horizontal = math.abs(right) / (math.tan(halfFov) * aspect * 0.95)
        local vertical = math.abs(y * math.cos(pitch) + forward * math.sin(pitch)) / (math.tan(halfFov) * 0.95)
        distance = math.max(distance, depthOffset + math.max(horizontal, vertical))
    end
    for _, sign in ipairs({-1,1}) do
        for _, corner in ipairs({{13.8,-8.2},{13.8,9.2}}) do
            includePoint(sign * corner[1], 0, corner[2])
            includePoint(sign * corner[1], 1.2, corner[2])
        end
        for _, z in ipairs({-7.2,8.8}) do
            local halfWidth = 13.2 -- Fit functional stations, not the forest perimeter.
            includePoint(sign * halfWidth, 0, z)
            includePoint(sign * halfWidth, 2.2, z)
        end
    end
    camera:SetTopViewDistanceRange(distance, distance)
    camera:SetTopViewDistance(distance)
end

function this.OnStart()
    if this.Controller == nil or this.Target == nil then
        this.scriptObject:Log("[HF Kitchen] Connect Controller and Target")
        return
    end
    local found = false
    ---@type sg.PlayerCameraController|nil
    local controller = nil
    found, controller = this.Controller:CastByType(typeof(sg.PlayerCameraController))
    if not found or controller == nil then return end
    camera = controller
    camera:SetTarget(this.Target)
    camera:SetTopViewAngles(70, 0)
    camera:SetTopViewPanEnabled(false)
    camera:SetZoomSpeed(0)
    camera:SetCameraRotationSpeed(0, 0)
    camera:SetTopViewTransitionTime(0)
    camera:SetTopViewDistanceRange(18, 18)
    camera:SetTopViewDistance(18)
    fitPlayArea()
    camera:SetViewModeImmediate(sg.PlayerCameraController.ViewMode.TopView)
end

function this.OnUpdate()
    if camera == nil then return end
    fitPlayArea()
    if not camera:IsTopViewMode() then
        camera:SetViewModeImmediate(sg.PlayerCameraController.ViewMode.TopView)
    end
end
