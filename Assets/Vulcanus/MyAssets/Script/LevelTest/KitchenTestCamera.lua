-- Test-level camera only. Public ZammySmith camera APIs; no native runtime APIs.
---@class KitchenTestCamera: MetaTables
---@type KitchenTestCamera: MetaTables
local this = __CREATOR__.new()
this.Controller = __EX_VARIABLE__.worldEntity()
this.Target = __EX_VARIABLE__.worldEntity()
---@type sg.PlayerCameraController|nil
local camera = nil
local frames = 0
function this.OnStart()
    if this.Controller == nil or this.Target == nil then
        this.scriptObject:Log("[HF Kitchen] CAMERA UNVERIFIED: connect Controller and Target")
        return
    end
    local found = false
    ---@type sg.PlayerCameraController|nil
    local controller = nil
    found, controller = this.Controller:CastByType(typeof(sg.PlayerCameraController))
    if not found or controller == nil then
        this.scriptObject:Log("[HF Kitchen] CAMERA UNVERIFIED: wrong Controller type")
        return
    end
    camera = controller
    camera:SetTarget(this.Target)
    camera:SetTopViewAngles(65, 0)
    camera:SetTopViewDistanceRange(8, 40)
    camera:SetTopViewDistance(23)
    camera:SetViewModeImmediate(sg.PlayerCameraController.ViewMode.TopView)
end
function this.OnUpdate()
    if camera == nil or frames >= 60 then return end
    frames = frames + 1
    if frames == 60 then
        this.scriptObject:Log("[HF Kitchen] camera topView=" .. tostring(camera:IsTopViewMode()) ..
            " live=" .. tostring(camera.IsLive) .. " distance=" .. tostring(camera:GetTopViewDistance()))
    end
end
