-- Healing Forest framework foundation.
-- Deterministic candidate ranking from already-observed local candidates; never grants authority.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class InteractionSelector: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type InteractionSelector: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "InteractionSelector"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    ---@type table|nil
    local selected = nil
    local api = {}
    function api.Select(candidates)
        ---@type table|nil
        local best = nil
        for _, candidate in ipairs(candidates or {}) do
            if candidate.allowed == true and candidate.dangerous ~= true
                and dependencies.FrameworkSupport.IsNumber(candidate.distance) then
                local priority = candidate.isCarryDestination and 0 or 1
                if best == nil or priority < best.priority
                    or (priority == best.priority and candidate.distance < best.distance)
                    or (priority == best.priority and candidate.distance == best.distance and tostring(candidate.id) < tostring(best.id)) then
                    best = { id = candidate.id, distance = candidate.distance, priority = priority, action = candidate.action }
                end
            end
        end
        selected = best
        return dependencies.FrameworkSupport.Copy(selected)
    end
    function api.Clear() selected = nil end
    function api.Current() return dependencies.FrameworkSupport.Copy(selected) end
    return api
end
