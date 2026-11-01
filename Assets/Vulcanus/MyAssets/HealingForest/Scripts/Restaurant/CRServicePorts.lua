-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRServicePorts: MetaTables
---@type CRServicePorts: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRServicePorts"
end

-- Explicit integration boundaries. Provider presence does not enable gameplay or persistence.
-- Implement and verify one port at a time; do not return synthetic save/reward success.
---@param _dependencies table
---@return table
function this.Create(_dependencies)
    local api = {}
    ---@return table
    function api.Describe()
        return {
            Identity="NotConfigured", RestaurantRepository="NotConfigured", PlayerRepository="NotConfigured",
            VisitTransport="NotConfigured", InventoryTransfers="NotConfigured", CommandLedger="NotConfigured",
            WorkCoordinator="NotConfigured", Settlement="NotConfigured", VisitorRewardPolicy="Undecided"
        }
    end
    ---@param operation string
    ---@return boolean, string
    function api.Execute(operation)
        return false, "PORT_NOT_IMPLEMENTED:" .. tostring(operation)
    end
    return api
end
