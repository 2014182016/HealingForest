-- Camping Restaurant foundation. Client factory; no platform calls or automatic input.
---@class CRClientState: MetaTables
---@type CRClientState: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRClientState"
end

-- Client-local presentation base. No authoritative inventory or remote server table access.
---@param _dependencies table
---@return table
function this.Create(_dependencies)
    local api = {}
    ---@return table
    function api.New()
        return {
            ready=false, restaurantId=nil, sessionId=nil, participantId=nil, commandEpoch=nil,
            stateRevision=-1, publicSnapshot=nil, pendingCommands={}, localPanel={},
            status="AwaitingVerifiedSnapshot"
        }
    end
    return api
end
