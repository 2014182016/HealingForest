-- Camping Restaurant own-account persistence. Server only.
---@class CRProfileGateway: MetaTables
---@type CRProfileGateway: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRProfileGateway" end

-- Reuses the supplied device for table loads. Ambiguous missing data is checked with raw GetAsync.
-- Initial writes inspect the real SetAsync response; the supplied SaveData echoes its request JSON.
-- Update replaces a record only for the single owner-side ledger writer; it never deletes.
-- Multi-server concurrent writes remain unsupported and unverified.
---@param d table device, getStore, encode, trace (optional)
---@return table
function this.Create(d)
    local api={}
    local function validKey(value)
        return type(value)=="string" and #value>=1 and #value<=50 and value:match("^[%w_-]+$")~=nil
    end
    local function absent(code) return tonumber(code)==110703 or tonumber(code)==110704 end
    local function trace(event,store,key)
        if d.trace then d.trace(event,store,key) end
    end
    -- A completion guard is required even for immediate failures and duplicate timeout callbacks.
    local function once(current,done)
        local handled=false
        return function(result)
            if handled or not current() then return end
            handled=true
            done(result)
        end
    end
    ---@param storeName string
    ---@param key string
    ---@param current function
    ---@param done function
    function api.Read(storeName,key,current,done)
        local finish=once(current,done)
        if not validKey(storeName) or not validKey(key) then finish({status="Error",reason="INVALID_KEY"});return end
        trace("READ",storeName,key)
        local loadHandled=false
        local ok,accepted=pcall(d.device.LoadData,storeName,key,function(code,_message,data,shouldCreate)
            if loadHandled or not current() then return end
            loadHandled=true
            if code~=1 then finish({status="Error",reason="LOAD_FAILED",code=code});return end
            if type(data)=="table" and shouldCreate~=true then finish({status="Found",record=data});return end
            if shouldCreate~=true then finish({status="Error",reason="INVALID_LOAD_RESULT"});return end
            local store=d.getStore(storeName)
            if not store then finish({status="Error",reason="STORE_NOT_READY"});return end
            local rawHandled=false
            local invoked=pcall(function()
                store:GetAsync(key,function(rawCode,_message,_value)
                    if rawHandled or not current() then return end
                    rawHandled=true
                    if absent(rawCode) then finish({status="Missing"})
                    else finish({status="Error",reason="AMBIGUOUS_OR_CORRUPT_DATA",code=rawCode}) end
                end)
            end)
            if not invoked then finish({status="Error",reason="READ_EXCEPTION"}) end
        end)
        if not ok or accepted==false then finish({status="Error",reason="DEVICE_NOT_READY"}) end
    end
    ---@param storeName string
    ---@param key string
    ---@param record table Deterministic initial record, never a mutable snapshot
    ---@param current function
    ---@param done function
    function api.CreateMissing(storeName,key,record,current,done)
        local finish=once(current,done)
        if not validKey(storeName) or not validKey(key) or type(record)~="table" then
            finish({status="Error",reason="INVALID_CREATE"});return
        end
        local store=d.getStore(storeName)
        if not store then finish({status="Error",reason="STORE_NOT_READY"});return end
        local encoded,payload=pcall(d.encode,record)
        if not encoded or type(payload)~="string" then finish({status="Error",reason="ENCODE_FAILED"});return end
        local readHandled=false
        local invoked=pcall(function()
            store:GetAsync(key,function(code,_message,_value)
                if readHandled or not current() then return end
                readHandled=true
                if not absent(code) then
                    -- Another initializer may already have completed. Load and validate; never overwrite.
                    if code==1 then api.Read(storeName,key,current,finish)
                    else finish({status="Error",reason="CREATE_PRECHECK_FAILED",code=code}) end
                    return
                end
                trace("CREATE_REQUEST",storeName,key)
                local writeHandled=false
                local sent=pcall(function()
                    store:SetAsync(key,payload,function(writeCode,_writeMessage,writtenValue)
                        if writeHandled or not current() then return end
                        writeHandled=true
                        if writeCode==1 and writtenValue==payload then
                            trace("CREATE_CONFIRMED",storeName,key)
                            finish({status="Created",record=record})
                        else
                            finish({status="Unknown",reason="WRITE_NOT_CONFIRMED",code=writeCode})
                        end
                    end)
                end)
                if not sent then finish({status="Unknown",reason="WRITE_EXCEPTION"}) end
            end)
        end)
        if not invoked then finish({status="Error",reason="READ_EXCEPTION"}) end
    end
    -- Restaurant ledger update. The caller owns the single writer and the next version;
    -- success requires the real SetAsync echo, exactly like CreateMissing.
    ---@param storeName string
    ---@param key string
    ---@param record table Complete validated record
    ---@param current function
    ---@param done function
    function api.Update(storeName,key,record,current,done)
        local finish=once(current,done)
        if not validKey(storeName) or not validKey(key) or type(record)~="table" then
            finish({status="Error",reason="INVALID_UPDATE"});return
        end
        local store=d.getStore(storeName)
        if not store then finish({status="Error",reason="STORE_NOT_READY"});return end
        local encoded,payload=pcall(d.encode,record)
        if not encoded or type(payload)~="string" then finish({status="Error",reason="ENCODE_FAILED"});return end
        trace("UPDATE_REQUEST",storeName,key)
        local writeHandled=false
        local sent=pcall(function()
            store:SetAsync(key,payload,function(writeCode,_writeMessage,writtenValue)
                if writeHandled or not current() then return end
                writeHandled=true
                if writeCode==1 and writtenValue==payload then
                    trace("UPDATE_CONFIRMED",storeName,key)
                    finish({status="Saved",record=record})
                else
                    finish({status="Unknown",reason="WRITE_NOT_CONFIRMED",code=writeCode})
                end
            end)
        end)
        if not sent then finish({status="Unknown",reason="WRITE_EXCEPTION"}) end
    end
    return api
end
