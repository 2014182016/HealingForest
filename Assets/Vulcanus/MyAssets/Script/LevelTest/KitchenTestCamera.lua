-- Fixed shared kitchen framing. Only output aspect changes the distance.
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
    -- Fixed top view: pitch 65, yaw 0; fit both sides of the rectangular map.
    -- Project bounds into the camera's horizontal plane before fitting.
    local pitch, yaw, halfFov = math.rad(65), math.rad(0), math.rad(30)
    local aspect, distance = width / height, 25
    local function includePoint(x, y, z)
        local right = x * math.cos(yaw) - z * math.sin(yaw)
        local forward = x * math.sin(yaw) + z * math.cos(yaw)
        local depthOffset = y * math.sin(pitch) - forward * math.cos(pitch)
        local horizontal = math.abs(right) / (math.tan(halfFov) * aspect * 0.96)
        local vertical = math.abs(y * math.cos(pitch) + forward * math.sin(pitch)) / (math.tan(halfFov) * 0.96)
        distance = math.max(distance, depthOffset + math.max(horizontal, vertical))
    end
    for _, sign in ipairs({-1,1}) do
        for _, corner in ipairs({{21.3,-10.3},{21.3,12.3}}) do
            includePoint(sign * corner[1], 0, corner[2])
            includePoint(sign * corner[1], 1.2, corner[2])
        end
        for _, z in ipairs({-9,11}) do
            local halfWidth = 20 -- Rectangular fence at x = +/-21, inset by one unit.
            includePoint(sign * halfWidth, 0, z)
            includePoint(sign * halfWidth, 5.5, z)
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
    camera:SetTopViewAngles(65, 0)
    camera:SetTopViewPanEnabled(false)
    camera:SetZoomSpeed(0)
    camera:SetCameraRotationSpeed(0, 0)
    camera:SetTopViewTransitionTime(0)
    camera:SetTopViewDistanceRange(25, 25)
    camera:SetTopViewDistance(25)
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
