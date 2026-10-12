-- Healing Forest framework foundation.
-- View adapter owns actual UI Component references and lifecycle.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class HudView: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type HudView: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "HudView"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local model = nil
    local api = {}
    function api.Render(value)
        model = dependencies.FrameworkSupport.Copy(value)
        local render = dependencies.Adapters.renderHud
        if type(render) ~= "function" then return false, "HUD_COMPONENTS_NOT_BOUND" end
        return render(dependencies.FrameworkSupport.Copy(model))
    end
    function api.ReadModel() return dependencies.FrameworkSupport.Copy(model) end
    return api
end
