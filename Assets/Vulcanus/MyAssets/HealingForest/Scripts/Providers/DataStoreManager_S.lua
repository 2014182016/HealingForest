-------------------------------------------------
-- DataStore_S.lua
-- Data Store device (server). Saves and loads Lua tables in the DataStore.
--
-- What this device does for you
-- - Turns a Lua table into a JSON string on save and back into a table on load.
-- - Runs only one save at a time per (storeName, entryKey); a newer value replaces
--   a queued one, so the store always ends on the latest state.
-- - Holds a load until a save for the same entry has finished, so a fast rejoin
--   never reads the pre-save value.
-- - Reports "no data yet" separately from a real failure (see shouldCreate below).
--
-- What this device does NOT decide
-- - Which store names and entry keys to use, what to save, and when to save.
--   Your own server script decides those and calls this device.
--   See DataStoreSample_S.lua for a per-player load/save pattern.
--
-- Functions
-- - LoadData(storeName, entryKey, callback)
--     callback(code, message, data, shouldCreate)
--       code == 1 and data is a table     : existing data loaded
--       code == 1 and shouldCreate == true: no store / no entry / empty value /
--                                           value that cannot be decoded.
--                                           Create your default data and save it.
--       code ~= 1                         : load failed. Do NOT save; you would
--                                           overwrite the player's real data.
-- - SaveData(storeName, entryKey, payload, callback)
--     payload must be a table. callback(code, message, savedJsonString)
-- - RemoveData(storeName, entryKey, callback)
--     Deletes one entry. callback(code, message). Use it to reset test data.
-- - ListKeys(storeName, prefix, cursor, size, callback)
--     Lists up to 100 keys per call. callback(code, message, response)
--
-- Recommended naming
-- - storeName: prefix with your game name, e.g. "mygame_player".
-- - entryKey : per-player data uses "user_" .. player.userId.
--
-- Before use: issue a Project ID in the Data window (Project tab).
-- Dev and Live games use separate stores; this device does not switch them.
-------------------------------------------------
local this = __CREATOR__.new()
local cjson = require("cjson")
---@type sg.ServiceApi
local serviceApi
---@type sg.ScriptObject
local scriptObject
local SUCCESS_CODE = 1
-- The DataStore itself does not exist yet. Treat as initial creation, not a fatal load failure.
local DATASTORE_NOT_FOUND_CODE = 110703
-- The entry does not exist in the DataStore yet. Treat as initial creation, not a fatal load failure.
local DATASTORE_ENTRY_NOT_FOUND_CODE = 110704
local storeMap = {}
local savingByRequestKey = {}
local pendingSaveByRequestKey = {}
local pendingLoadsByRequestKey = {}
local function logInfo(message)
    local logMessage = "[DataStore] " .. tostring(message)
    if scriptObject ~= nil and scriptObject.Log ~= nil then
        scriptObject:Log(logMessage)
        return
    end
    print(logMessage)
end
local function logError(message)
    logInfo("[Error] " .. tostring(message))
end
-- Callbacks come from other modules. Run them protected so one failing callback
-- cannot break the save/load queue or skip the remaining callbacks of a batch.
local function callCallback(callback, code, message, data, shouldCreate)
    if callback == nil then
        return
    end
    local ok, callbackError = pcall(callback, code, message, data, shouldCreate)
    if ok ~= true then
        logError("Callback failed. error=" .. tostring(callbackError))
    end
end
local function invokeCallbacks(callbacks, code, message, value)
    for i = 1, #callbacks do
        callCallback(callbacks[i], code, message, value)
    end
end
local function getRequestKey(storeName, entryKey)
    local normalizedStoreName = tostring(storeName)
    -- Length-prefix the store name so pairs like ("a/b", "c") and ("a", "b/c")
    -- can never collide on one request key.
    return #normalizedStoreName .. ":" .. normalizedStoreName .. "/" .. tostring(entryKey)
end
local function isValidRequest(storeName, entryKey)
    return tostring(storeName or "") ~= "" and tostring(entryKey or "") ~= ""
end
local function getStore(storeName)
    local normalizedStoreName = tostring(storeName or "")
    if normalizedStoreName == "" then
        return nil
    end
    if storeMap[normalizedStoreName] ~= nil then
        return storeMap[normalizedStoreName]
    end
    if serviceApi == nil or serviceApi.dataStoreService == nil then
        return nil
    end
    storeMap[normalizedStoreName] = serviceApi.dataStoreService:GetDataStore(normalizedStoreName)
    return storeMap[normalizedStoreName]
end
local function isDataStoreNotFoundResult(code)
    local resultCode = tonumber(code)
    return resultCode == DATASTORE_NOT_FOUND_CODE or resultCode == DATASTORE_ENTRY_NOT_FOUND_CODE
end
-- cjson.encode raises on NaN/Inf and non-serializable types. Encode through pcall
-- so a bad payload fails this one save instead of unwinding through the save queue.
local function encodePayload(payload)
    local ok, value = pcall(cjson.encode, payload)
    if ok ~= true then
        return nil, tostring(value)
    end
    return value, nil
end
-- Loads deferred while a save chain was running (see LoadData). Re-enter LoadData so
-- a save that started meanwhile defers them again.
local function flushPendingLoads(requestKey)
    local pendingLoads = pendingLoadsByRequestKey[requestKey]
    if pendingLoads == nil then
        return
    end
    pendingLoadsByRequestKey[requestKey] = nil
    for i = 1, #pendingLoads.callbacks do
        this.LoadData(pendingLoads.storeName, pendingLoads.entryKey, pendingLoads.callbacks[i])
    end
end
-- Dispatches an already-encoded value. Per storeName/entryKey only one SetAsync runs
-- at a time. A newer value arriving mid-save replaces the queued value (latest wins);
-- queued callbacks are kept and invoked when the write that covers them completes,
-- so a SaveData callback always reports a real write result, never just "queued".
local function dispatchSave(storeName, entryKey, value, callbacks)
    local requestKey = getRequestKey(storeName, entryKey)
    if savingByRequestKey[requestKey] == true then
        local pendingSave = pendingSaveByRequestKey[requestKey]
        if pendingSave == nil then
            pendingSave = {
                storeName = storeName,
                entryKey = entryKey,
                value = value,
                callbacks = {},
            }
            pendingSaveByRequestKey[requestKey] = pendingSave
        else
            -- Latest wins: the newer full payload supersedes the queued one.
            pendingSave.value = value
        end
        for i = 1, #callbacks do
            table.insert(pendingSave.callbacks, callbacks[i])
        end
        return true
    end
    local dataStore = getStore(storeName)
    if dataStore == nil then
        logError("store is not ready. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        invokeCallbacks(callbacks, -1, "DataStore is not ready", "")
        -- This may be the chained dispatch of a queued save; release any loads that
        -- were deferred behind the save chain so they are not orphaned.
        flushPendingLoads(requestKey)
        return false
    end
    savingByRequestKey[requestKey] = true
    dataStore:SetAsync(entryKey, value, function(code, message, savedValue)
        savingByRequestKey[requestKey] = nil
        if code ~= SUCCESS_CODE then
            logError("SetAsync failed. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", code=" .. tostring(code) .. ", message=" .. tostring(message) .. ", value=" .. tostring(value))
        end
        -- Chain the queued newest value before reporting this write, so a callback
        -- that synchronously triggers another save queues behind it and the store
        -- always ends on the newest state.
        local pendingSave = pendingSaveByRequestKey[requestKey]
        if pendingSave ~= nil then
            pendingSaveByRequestKey[requestKey] = nil
            dispatchSave(pendingSave.storeName, pendingSave.entryKey, pendingSave.value, pendingSave.callbacks)
        else
            -- The save chain for this entry is fully drained. Now deferred loads can
            -- read a consistent, newest state.
            flushPendingLoads(requestKey)
        end
        invokeCallbacks(callbacks, code, message, value)
    end)
    return true
end
function this.OnStart()
    serviceApi = this.serviceApi
    scriptObject = this.scriptObject
    storeMap = {}
    savingByRequestKey = {}
    pendingSaveByRequestKey = {}
    pendingLoadsByRequestKey = {}
end
function this.OnDestroy()
    storeMap = {}
    savingByRequestKey = {}
    pendingSaveByRequestKey = {}
    pendingLoadsByRequestKey = {}
end
-- callback(code, message, data, shouldCreate):
-- - success + data table        : existing entry loaded
-- - success + nil + shouldCreate: no store/entry/decodable data yet, caller creates defaults
-- - failure code                : load failed, caller must not overwrite the entry
function this.LoadData(storeName, entryKey, callback)
    if isValidRequest(storeName, entryKey) ~= true then
        logError("LoadData rejected. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        callCallback(callback, -1, "Invalid storeName or entryKey", nil, false)
        return false
    end
    -- A GetAsync racing an in-flight SetAsync for the same entry could return the
    -- pre-save value (e.g. fast rejoin while the previous session's save is still
    -- writing). Defer the load until the save chain for this entry drains. A pending
    -- save can only exist while a save is in flight, so this flag covers the chain.
    local requestKey = getRequestKey(storeName, entryKey)
    if savingByRequestKey[requestKey] == true then
        -- Nothing to deliver for a nil callback; the deferred read would be discarded.
        if callback == nil then
            return true
        end
        local pendingLoads = pendingLoadsByRequestKey[requestKey]
        if pendingLoads == nil then
            pendingLoads = {
                storeName = storeName,
                entryKey = entryKey,
                callbacks = {},
            }
            pendingLoadsByRequestKey[requestKey] = pendingLoads
        end
        table.insert(pendingLoads.callbacks, callback)
        return true
    end
    local dataStore = getStore(storeName)
    if dataStore == nil then
        logError("store is not ready. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        callCallback(callback, -1, "DataStore is not ready", nil, false)
        return false
    end
    dataStore:GetAsync(entryKey, function(code, message, value)
        if code ~= SUCCESS_CODE then
            if isDataStoreNotFoundResult(code) == true then
                callCallback(callback, SUCCESS_CODE, "DataStore will be created", nil, true)
                return
            end
            logError("GetAsync failed. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", code=" .. tostring(code) .. ", message=" .. tostring(message))
            callCallback(callback, code, message, nil, false)
            return
        end
        local valueString = value ~= nil and tostring(value) or ""
        if valueString == "" then
            callCallback(callback, SUCCESS_CODE, message, nil, true)
            return
        end
        local ok, data = pcall(cjson.decode, valueString)
        if ok ~= true or type(data) ~= "table" then
            logError("decode failed. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", value=" .. valueString)
            callCallback(callback, SUCCESS_CODE, message, nil, true)
            return
        end
        callCallback(callback, SUCCESS_CODE, message, data, false)
    end)
    return true
end
-- callback(code, message, { content = { keys }, cursor, hasNext, count })
-- Kept as a thin wrapper so domain modules do not access the C# datastore object.
function this.ListKeys(storeName, prefix, cursor, size, callback)
    local normalizedStoreName = tostring(storeName or "")
    if normalizedStoreName == "" then
        callCallback(callback, -1, "Invalid storeName", nil, false)
        return false
    end
    local dataStore = getStore(normalizedStoreName)
    if dataStore == nil or dataStore.ListKeysAsync == nil then
        callCallback(callback, -1, "DataStore is not ready", nil, false)
        return false
    end
    local normalizedPrefix = tostring(prefix or "")
    local normalizedCursor = tostring(cursor or "")
    local normalizedSize = math.max(1, math.min(tonumber(size) or 50, 100))
    dataStore:ListKeysAsync(normalizedPrefix, normalizedCursor, normalizedSize, function(code, message, response)
        callCallback(callback, code, message, response, false)
    end)
    return true
end
-- callback(code, message, value). The payload table is encoded to JSON immediately,
-- so later mutations of the table cannot affect a queued save. If the save is queued
-- behind an in-flight write, the callback fires when the write that covers this
-- payload (this value or a newer one) actually completes.
function this.SaveData(storeName, entryKey, payload, callback)
    if isValidRequest(storeName, entryKey) ~= true then
        logError("SaveData rejected. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        callCallback(callback, -1, "Invalid storeName or entryKey", "")
        return false
    end
    -- A non-table payload would round-trip through LoadData's decode contract as
    -- "create defaults" and silently reset the entry, so reject it up front.
    if type(payload) ~= "table" then
        logError("SaveData rejected. Payload is not a table. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", payload=" .. tostring(payload))
        callCallback(callback, -1, "Invalid payload", "")
        return false
    end
    local value, encodeError = encodePayload(payload)
    if value == nil then
        logError("encode failed. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", error=" .. tostring(encodeError))
        callCallback(callback, -1, "Payload encode failed", "")
        return false
    end
    local callbacks = {}
    if callback ~= nil then
        table.insert(callbacks, callback)
    end
    return dispatchSave(storeName, entryKey, value, callbacks)
end
-- callback(code, message). Deletes one entry. Runs immediately and is not part of
-- the save queue, so do not remove an entry that a save is still writing.
function this.RemoveData(storeName, entryKey, callback)
    if isValidRequest(storeName, entryKey) ~= true then
        logError("RemoveData rejected. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        callCallback(callback, -1, "Invalid storeName or entryKey")
        return false
    end
    local dataStore = getStore(storeName)
    if dataStore == nil or dataStore.RemoveAsync == nil then
        logError("store is not ready. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey))
        callCallback(callback, -1, "DataStore is not ready")
        return false
    end
    dataStore:RemoveAsync(entryKey, function(code, message)
        if code ~= SUCCESS_CODE then
            logError("RemoveAsync failed. storeName=" .. tostring(storeName) .. ", entryKey=" .. tostring(entryKey) .. ", code=" .. tostring(code) .. ", message=" .. tostring(message))
        end
        callCallback(callback, code, message)
    end)
    return true
end
