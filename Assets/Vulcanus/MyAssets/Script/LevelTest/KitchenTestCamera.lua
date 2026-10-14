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
    -- Base scene: X +/-10.2, Z -8..6. Include avatar height and screen margin.
    -- Top-view FOV is 60 degrees in the verified PlayerCamera Inspector.
    local pitch, halfFov = math.rad(65), math.rad(30)
    local depthMargin = 8 * math.cos(pitch) + 5.5 * math.sin(pitch)
    local vertical = (8 * math.sin(pitch) + 5.5 * math.cos(pitch)) / (math.tan(halfFov) * 0.82)
    local horizontal = 10.2 / (math.tan(halfFov) * (width / height) * 0.82)
    local distance = math.max(23, depthMargin + math.max(vertical, horizontal))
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
    camera:SetTopViewDistanceRange(30, 30)
    camera:SetTopViewDistance(30)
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
