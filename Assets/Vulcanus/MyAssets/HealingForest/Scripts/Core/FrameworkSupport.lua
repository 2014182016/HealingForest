-- Healing Forest framework foundation.
-- Pure value copying, comparison and guard helpers.
-- Execution: Shared. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class FrameworkSupport: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type FrameworkSupport: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "FrameworkSupport"
end

---@param dependencies table|nil
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Copy(value)
        if type(value) ~= "table" then return value end
        local result = {}
        for key, child in pairs(value) do result[key] = api.Copy(child) end
        return result
    end
    function api.Equal(left, right)
        if type(left) ~= type(right) then return false end
        if type(left) ~= "table" then return left == right end
        for key, value in pairs(left) do
            if not api.Equal(value, right[key]) then return false end
        end
        for key, _ in pairs(right) do
            if left[key] == nil then return false end
        end
        return true
    end
    function api.IsNumber(value)
        return type(value) == "number" and value == value and value > -math.huge and value < math.huge
    end
    function api.IsId(value)
        return type(value) == "string" and value ~= ""
    end
    function api.IsInteger(value)
        return api.IsNumber(value) and value >= 0 and value % 1 == 0
    end
    function api.Failure(reason)
        return { ok = false, reason = reason }
    end
    function api.Success(value)
        return { ok = true, value = value }
    end
    return api
end
