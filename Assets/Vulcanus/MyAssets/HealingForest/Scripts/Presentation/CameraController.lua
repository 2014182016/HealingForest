-- Healing Forest framework foundation.
-- Camera behavior delegates to verified creator-facing camera APIs.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CameraController: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CameraController: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CameraController"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Follow(logicalEntityId)
        local follow = dependencies.Adapters.followCamera
        if type(follow) ~= "function" then return false, "CAMERA_ADAPTER_UNCONFIRMED" end
        return follow(logicalEntityId)
    end
    return api
end
