-- Camping Restaurant foundation. Shared pure factory; separate server/client instances when needed.
---@class CRDataRules: MetaTables
---@type CRDataRules: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRDataRules"
end

-- Pure value guards. No platform ID coercion; the authenticated adapter supplies IDs.
---@param _dependencies table
---@return table
function this.Create(_dependencies)
    local api = {}
    function api.IsId(value)
        return type(value) == "string" and #value > 0 and #value <= 256 and not value:find("%c")
    end
    function api.IsCount(value)
        return type(value) == "number" and value >= 0 and value <= 9007199254740991 and value % 1 == 0
    end
    return api
end
