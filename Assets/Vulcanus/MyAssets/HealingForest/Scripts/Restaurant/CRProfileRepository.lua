-- Camping Restaurant own-account persistence. Server only.
---@class CRProfileRepository: MetaTables
---@type CRProfileRepository: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRProfileRepository" end

-- Initialize deterministic records, restore existing records, and update the restaurant ledger.
-- The restaurant salesBalance is the only money ledger (GDD V4 0.4). SaveRestaurant writes from the
-- last confirmed record with version+1 and assumes one owner-side writer; cross-server writes stay unverified.
---@param d table Records, Gateway, Stores, TimeoutSeconds, RetrySeconds (optional, default 5)
---@return table
function this.Create(d)
    local records=assert(d.Records)
    local gateway=assert(d.Gateway)
    local stores=assert(d.Stores)
    local pending={}
    local known={}
    local writing={}
    local function copy(value)
        if type(value)~="table" then return value end
        local out={};for k,v in pairs(value) do out[k]=copy(v) end;return out
    end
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
            if not kind then
                known[uid]={connectionId=actor.connectionId,record=copy(result.Restaurant),player=copy(result.Player)}
                finish(result);return
            end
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
    -- Single-writer update of one validated record (restaurant ledger or personal wallet). base[field]
    -- is the last confirmed record; one uid has at most one write in flight, whichever kind it is.
    local function write(uid,base,field,storeName,key,nextRecord,done)
        local token={connectionId=base.connectionId,elapsed=0,done=done,finished=false,attempt=0}
        writing[uid]=token
        local function current() return alive and writing[uid]==token and not token.finished end
        local function finish(response)
            token.finished=true;writing[uid]=nil
            if response.status=="Saved" then
                if known[uid]==base then base[field]=nextRecord end
                done({status="Saved",record=copy(nextRecord),attempts=token.attempt})
            else response.attempts=token.attempt;done(response) end
        end
        -- An unconfirmed write (Unknown, including timeout) is resent once after RetrySeconds.
        -- The same complete record and version are resent, so a write that did land cannot apply twice.
        function token.fail(response)
            if response.status~="Unknown" or token.attempt>=2 then finish(response);return end
            token.retryIn=d.RetrySeconds or 5
        end
        function token.send()
            token.attempt=token.attempt+1;token.elapsed=0
            local attempt=token.attempt
            gateway.Update(storeName,key,nextRecord,current,function(response)
                if not current() then return end
                -- A late success from the earlier attempt carries the same record, so it completes the write.
                if response.status=="Saved" then finish(response)
                elseif attempt==token.attempt and not token.retryIn then token.fail(response) end
            end)
        end
        token.send()
        return true
    end
    ---@param uid string Authenticated owner userId with a restored restaurant
    ---@param changes table Optional salesBalance, dayIndex, ledgerMigrated
    ---@param done function
    ---@return boolean
    function api.SaveRestaurant(uid,changes,done)
        local base=known[uid]
        if not alive or not base or type(changes)~="table" then done({status="Error",reason="RESTAURANT_NOT_LOADED"});return false end
        if writing[uid] then done({status="Busy",reason="WRITE_IN_PROGRESS"});return false end
        local nextRecord=copy(base.record)
        for _,field in ipairs({"salesBalance","dayIndex","ledgerMigrated"}) do
            if changes[field]~=nil then nextRecord[field]=changes[field] end
        end
        nextRecord.version=base.record.version+1
        local ok,reason=records.Validate("Restaurant",uid,nextRecord)
        if not ok then done({status="Error",reason=reason});return false end
        return write(uid,base,"record",stores.Restaurant,records.Keys(uid).Restaurant,nextRecord,done)
    end
    -- Personal wallet credit (GDD V4 10.3/10.4). rewards is a list of {id, amount}; an id already in
    -- appliedRewardIds is skipped, so a resent batch never pays twice. Nothing new to apply completes at once.
    ---@param uid string Authenticated owner userId with a restored player record
    ---@param rewards table List of {id=string, amount=integer}
    ---@param done function
    ---@return boolean
    function api.SavePlayer(uid,rewards,done)
        local base=known[uid]
        if not alive or not base or not base.player or type(rewards)~="table" then done({status="Error",reason="PLAYER_NOT_LOADED"});return false end
        if writing[uid] then done({status="Busy",reason="WRITE_IN_PROGRESS"});return false end
        local nextRecord=copy(base.player);local changed=false
        for _,reward in ipairs(rewards) do
            local amount=type(reward)=="table" and reward.amount
            if type(reward)~="table" or type(reward.id)~="string" or #reward.id<1 or #reward.id>80 or type(amount)~="number" or amount%1~=0 or amount<0 then
                done({status="Error",reason="INVALID_REWARD"});return false
            end
            if not nextRecord.appliedRewardIds[reward.id] then nextRecord.appliedRewardIds[reward.id]=true;nextRecord.wallet=nextRecord.wallet+amount;changed=true end
        end
        if not changed then done({status="Saved",record=copy(base.player),attempts=0});return true end
        nextRecord.version=base.player.version+1
        local ok,reason=records.Validate("Player",uid,nextRecord)
        if not ok then done({status="Error",reason=reason});return false end
        return write(uid,base,"player",stores.Player,records.Keys(uid).Player,nextRecord,done)
    end
    ---@param connectionId integer
    function api.Leave(connectionId)
        for _,tokens in ipairs({pending,writing}) do
            for uid,token in pairs(tokens) do
                if token.connectionId==connectionId then token.finished=true;tokens[uid]=nil end
            end
        end
        for uid,entry in pairs(known) do
            if entry.connectionId==connectionId then known[uid]=nil end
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
        local late,due={},{}
        for _,token in pairs(writing) do
            if token.retryIn then
                token.retryIn=token.retryIn-deltaTime
                if token.retryIn<=0 then token.retryIn=nil;due[#due+1]=token end
            else
                token.elapsed=token.elapsed+deltaTime
                if token.elapsed>=(d.TimeoutSeconds or 30) then late[#late+1]=token end
            end
        end
        for _,token in ipairs(late) do
            if not token.finished then token.fail({status="Unknown",reason="RESULT_TIMEOUT"}) end
        end
        for _,token in ipairs(due) do
            if not token.finished then token.send() end
        end
    end
    function api.Dispose()
        alive=false;pending={};writing={};known={}
    end
    return api
end
