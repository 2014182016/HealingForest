-- Camping Restaurant own-account persistence. Server only.
---@class CRProfileRecords: MetaTables
---@type CRProfileRecords: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRProfileRecords" end

-- Account keys are derived only from authenticated Player.userId, preserving int64 text.
---@param d table
---@return table
function this.Create(d)
    local rules = assert(d.CRDataRules)
    local api = {}
    ---@param userId string
    ---@return boolean
    function api.IsUserId(userId)
        return type(userId)=="string" and #userId<=19 and userId:match("^[1-9]%d*$")~=nil
    end
    ---@param player sg.Player
    ---@return table|nil, string|nil
    function api.Identity(player)
        if player==nil then return nil,"AUTHENTICATION_REQUIRED" end
        local userId=tostring(player.userId)
        if not api.IsUserId(userId) then return nil,"USER_ID_NOT_READY" end
        return {userId=userId,connectionId=player.id}
    end
    ---@param userId string
    ---@return table|nil
    function api.Keys(userId)
        if not api.IsUserId(userId) then return nil end
        return {Restaurant="restaurant_"..userId,Player="player_"..userId}
    end
    ---@param kind string
    ---@param userId string
    ---@return table|nil
    function api.New(kind,userId)
        if not api.IsUserId(userId) then return nil end
        local record
        if kind=="Restaurant" then record=d.CRRestaurantState.New("restaurant_"..userId,userId)
        elseif kind=="Player" then record=d.CRPlayerState.New(userId)
        else return nil end
        record.persistenceState=nil
        record.recordType=kind
        record.version=1
        return record
    end
    ---@param kind string
    ---@param userId string
    ---@param value table
    ---@return boolean, string
    function api.Validate(kind,userId,value)
        if not api.IsUserId(userId) or type(value)~="table" then return false,"INVALID_RECORD" end
        if value.schemaVersion~=1 or value.recordType~=kind then return false,"SCHEMA_MISMATCH" end
        if not rules.IsCount(value.version) or value.version<1 then return false,"INVALID_VERSION" end
        local maps
        if kind=="Restaurant" then
            if value.ownerUserId~=userId or value.restaurantId~="restaurant_"..userId then return false,"OWNER_MISMATCH" end
            if not rules.IsCount(value.salesBalance) or not rules.IsCount(value.dayIndex) then return false,"INVALID_BALANCE" end
            maps={"layout","facilities","decorations","inventory","customerAffinity","appliedServiceIds","decorationRewardIds","pendingTransfers"}
        elseif kind=="Player" then
            if value.userId~=userId then return false,"OWNER_MISMATCH" end
            if not rules.IsCount(value.wallet) then return false,"INVALID_BALANCE" end
            maps={"personalInventory","cookingMastery","participation","appliedRewardIds","appliedProgressEventIds","pendingTransfers"}
        else return false,"INVALID_KIND" end
        for _,name in ipairs(maps) do if type(value[name])~="table" then return false,"INVALID_FIELD:"..name end end
        return true,"VALID"
    end
    return api
end
