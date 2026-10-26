-- Camping Restaurant own-account persistence. Server only.
---@class CRProfileRepository: MetaTables
---@type CRProfileRepository: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRProfileRepository" end

-- First persistence slice: initialize deterministic records and restore existing records only.
-- No Save/Update endpoint: read-modify-write needs an independently verified cross-server writer protocol.
---@param d table Records, Gateway, Stores, TimeoutSeconds
---@return table
function this.Create(d)
    local records=assert(d.Records)
    local gateway=assert(d.Gateway)
    local stores=assert(d.Stores)
    local pending={}
    local alive=true
    local api={}
    ---@param actor table Server-authenticated identity
    ---@param allowCreate boolean
    ---@param done function
    ---@return boolean
    function api.OpenOwn(actor,allowCreate,done)
        if not alive or type(actor)~="table" or not records.IsUserId(actor.userId) then
            done({status="Error",reason="AUTHENTICATION_REQUIRED"});return false
        end
        local uid=actor.userId
        if pending[uid] then done({status="Busy",reason="LOAD_IN_PROGRESS"});return false end
        local token={connectionId=actor.connectionId,elapsed=0,done=done,finished=false}
        pending[uid]=token
        local function current() return alive and pending[uid]==token and not token.finished end
        local function finish(result)
            if not current() then return end
            token.finished=true;pending[uid]=nil
            done(result)
        end
        local result={status="Ready",userId=uid,created={}}
        local keys=records.Keys(uid)
        local kinds={"Restaurant","Player"}
        local function loadNext(index)
            if not current() then return end
            local kind=kinds[index]
            if not kind then finish(result);return end
            local function accept(response)
                if not current() then return end
                if response.status~="Found" and response.status~="Created" then finish(response);return end
                local ok,reason=records.Validate(kind,uid,response.record)
                if not ok then finish({status="Error",reason=reason});return end
                result[kind]=response.record
                result.created[kind]=response.status=="Created"
                loadNext(index+1)
            end
            gateway.Read(stores[kind],keys[kind],current,function(response)
                if not current() then return end
                if response.status=="Missing" then
                    if not allowCreate then finish({status="Error",reason="MISSING_READ_ONLY"});return end
                    gateway.CreateMissing(stores[kind],keys[kind],records.New(kind,uid),current,accept)
                else accept(response) end
            end)
        end
        loadNext(1)
        return true
    end
    ---@param connectionId integer
    function api.Leave(connectionId)
        for uid,token in pairs(pending) do
            if token.connectionId==connectionId then token.finished=true;pending[uid]=nil end
        end
    end
    ---@param deltaTime number
    function api.Tick(deltaTime)
        local expired={}
        for uid,token in pairs(pending) do
            token.elapsed=token.elapsed+deltaTime
            if token.elapsed>=(d.TimeoutSeconds or 30) then expired[#expired+1]=uid end
        end
        for _,uid in ipairs(expired) do
            local token=pending[uid]
            if token then
                token.finished=true;pending[uid]=nil
                token.done({status="Unknown",reason="RESULT_TIMEOUT"})
            end
        end
    end
    function api.Dispose()
        alive=false;pending={}
    end
    return api
end
