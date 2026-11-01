-- Healing Forest framework foundation.
-- Copies registered definitions and rejects duplicate keys. Lock before starting a session.
-- Execution: Server or Client read-only. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ConfigurationCatalog: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ConfigurationCatalog: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ConfigurationCatalog"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local definitions = {}
    local locked = false
    local api = {}
    function api.Register(kind, id, value)
        if locked then return false, "CATALOG_LOCKED" end
        if not support.IsId(kind) or not support.IsId(id) or type(value) ~= "table" then return false, "INVALID_DEFINITION" end
        definitions[kind] = definitions[kind] or {}
        if definitions[kind][id] ~= nil then return false, "DUPLICATE_DEFINITION" end
        definitions[kind][id] = support.Copy(value)
        return true
    end
    function api.Get(kind, id) return support.Copy(definitions[kind] and definitions[kind][id]) end
    function api.Lock() locked = true end
    return api
end
