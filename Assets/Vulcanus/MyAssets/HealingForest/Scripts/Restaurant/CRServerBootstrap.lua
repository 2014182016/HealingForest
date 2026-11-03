-- Own-account initialization, restore, and the owner's restaurant ledger update. No visitor operations.
---@class CRServerBootstrap: MetaTables
---@type CRServerBootstrap: MetaTables
local this = __CREATOR__.new()
this.CRDataRulesFactory = __EX_VARIABLE__.serverScript()
this.CRRestaurantStateFactory = __EX_VARIABLE__.serverScript()
this.CRPlayerStateFactory = __EX_VARIABLE__.serverScript()
this.CRVisitSessionStateFactory = __EX_VARIABLE__.serverScript()
this.CRWorkStateFactory = __EX_VARIABLE__.serverScript()
this.CRActionPolicyFactory = __EX_VARIABLE__.serverScript()
this.CRRecipeCatalogFactory = __EX_VARIABLE__.serverScript()
this.CRCommandGuardFactory = __EX_VARIABLE__.serverScript()
this.CRServicePortsFactory = __EX_VARIABLE__.serverScript()
this.InventoryProvider = __EX_VARIABLE__.serverScript()
this.StorageProvider = __EX_VARIABLE__.serverScript()
this.Client = __EX_VARIABLE__.clientScript()

this.CRProfileRecordsFactory = __EX_VARIABLE__.serverScript()
this.CRProfileGatewayFactory = __EX_VARIABLE__.serverScript()
this.CRProfileRepositoryFactory = __EX_VARIABLE__.serverScript()
this.RestaurantStore = __EX_VARIABLE__.string("cr_restaurant_v1")
this.PlayerStore = __EX_VARIABLE__.string("cr_player_v1")
this.AllowInitialCreate = __EX_VARIABLE__.bool(true)

---@type table|nil
local repository
---@type table|nil
local records
---@type table
local json
---@type any
local leaveEvent
local profiles = {}
local alive = false
local cooldown = {}

---@return table|nil, string|nil
function this.BuildFactories()
    local registry = {}
    for _, name in ipairs({"CRDataRules", "CRRestaurantState", "CRPlayerState", "CRVisitSessionState", "CRWorkState", "CRActionPolicy", "CRRecipeCatalog", "CRCommandGuard", "CRServicePorts", "CRProfileRecords"}) do
        local reference = this[name .. "Factory"]
        if not reference then return nil, "REFERENCE_MISSING:" .. name end
        local factory = reference:GetLua()
        if not factory or type(factory.GetClassName) ~= "function" or factory.GetClassName() ~= name
            or type(factory.Create) ~= "function" then return nil, "FACTORY_UNAVAILABLE:" .. name end
        registry[name] = factory.Create(registry)
    end
    return registry
end

---@return boolean, string|nil
local function initialize()
    if repository then return true end
    local registry, reason = this.BuildFactories()
    if not registry then return false, reason end
    if not this.StorageProvider or not this.CRProfileGatewayFactory or not this.CRProfileRepositoryFactory then
        return false, "PERSISTENCE_REFERENCE_MISSING"
    end
    local device = this.StorageProvider:GetLua()
    local gatewayFactory = this.CRProfileGatewayFactory:GetLua()
    local repositoryFactory = this.CRProfileRepositoryFactory:GetLua()
    if not device or not gatewayFactory or not repositoryFactory then return false, "PERSISTENCE_NOT_READY" end
    records = registry.CRProfileRecords
    local gateway = gatewayFactory.Create({
        device = device,
        getStore = function(name) return this.serviceApi.dataStoreService:GetDataStore(name) end,
        encode = function(value) return json.encode(value) end,
        trace = function(event, store, key)
            this.scriptObject:Log("[CRPERSIST] " .. event .. " " .. store .. "/" .. key)
        end
    })
    repository = repositoryFactory.Create({
        Records=records, Gateway=gateway,
        Stores={Restaurant=this.RestaurantStore, Player=this.PlayerStore}, TimeoutSeconds=30
    })
    return true
end

local function onLeave(player)
    cooldown[player.id] = nil
    profiles[player.id] = nil
    if repository then repository.Leave(player.id) end
end

function this.OnStart()
    json = require("cjson")
    alive = true
    leaveEvent = this.serviceApi.playerService.OnPlayerLeave
    leaveEvent:AddListener(onLeave)
    this.scriptObject:Log("[CRPERSIST] SERVER_STARTED create=" .. tostring(this.AllowInitialCreate))
end

__SERVER_CALL__(this, sg.Type.int)
function this.RequestOwnProfile(requestId)
    local caller = this.callerPlayer
    if not alive or caller == nil or requestId < 1 or requestId > 1000000 then return end
    local connectionId = caller.id
    if cooldown[connectionId] then return end
    cooldown[connectionId] = 1
    profiles[connectionId] = nil
    local uid = tostring(caller.userId)
    local function reply(result)
        if not alive then return end
        local current = this.serviceApi.playerService:GetPlayer(connectionId)
        if current == nil or tostring(current.userId) ~= uid then return end
        local summary = {status=result.status, reason=result.reason}
        if result.status == "Ready" then
            profiles[connectionId] = result
            summary.created = result.created.Restaurant or result.created.Player
            summary.salesBalance = result.Restaurant.salesBalance
            summary.wallet = result.Player.wallet
            summary.dayIndex = result.Restaurant.dayIndex
            this.scriptObject:Log("[CRPERSIST] READY user=" .. uid ..
                " restaurantCreated=" .. tostring(result.created.Restaurant) ..
                " playerCreated=" .. tostring(result.created.Player))
        else
            this.scriptObject:Log("[CRPERSIST] " .. tostring(result.status) .. " " .. tostring(result.reason) .. " code=" .. tostring(result.code))
        end
        if this.Client then this.scriptObject:CallOwner(this.Client, connectionId, "ProfileStatus", requestId, json.encode(summary)) end
    end
    local ok, ready, reason = pcall(initialize)
    if not ok or not ready then reply({status="Error", reason=reason or "INITIALIZATION_FAILED"}); return end
    local actor, identityError = records.Identity(caller)
    if not actor then reply({status="Error", reason=identityError}); return end
    repository.OpenOwn(actor, this.AllowInitialCreate, reply)
end

function this.OnUpdate(deltaTime)
    for id, remaining in pairs(cooldown) do
        remaining = remaining - deltaTime
        cooldown[id] = remaining > 0 and remaining or nil
    end
    if repository then repository.Tick(deltaTime) end
end

function this.OnDestroy()
    alive = false
    profiles = {}
    if leaveEvent then leaveEvent:RemoveListener(onLeave) end
    if repository then repository.Dispose() end
end

-- Same-server consumers only; this is not a remotely callable handler.
---@param player sg.Player
---@return table|nil
function this.GetOwnProfile(player)
    if not alive or not player then return nil end
    local current = this.serviceApi.playerService:GetPlayer(player.id)
    if not current or tostring(current.userId) ~= tostring(player.userId) then return nil end
    local profile = profiles[player.id]
    if profile and profile.userId == tostring(player.userId) then return profile end
    return nil
end

function this.GetFoundationStatus()
    return {state="OwnProfileInitialization", persistenceConfigured=repository~=nil,
        mutablePersistenceEnabled=repository~=nil, networkGameplayEnabled=false, rewardsEnabled=false}
end

-- Same-server consumers only. Writes the caller's own restaurant ledger from the last confirmed record.
---@param player sg.Player
---@param changes table Optional salesBalance, dayIndex, ledgerMigrated
---@param done function
---@return boolean
function this.SaveOwnRestaurant(player, changes, done)
    local profile = this.GetOwnProfile(player)
    if not profile or not repository then done({status="Error", reason="PROFILE_NOT_READY"}); return false end
    local connectionId = player.id
    return repository.SaveRestaurant(profile.userId, changes, function(result)
        if result.status == "Saved" and alive and profiles[connectionId] == profile then profile.Restaurant = result.record end
        done(result)
    end)
end

-- Same-server consumers only. Credits participation rewards to the caller's own personal wallet
-- (GDD V4 10.3/10.4). Each reward id is applied once; a repeated id changes nothing.
---@param player sg.Player
---@param rewards table List of {id=string, amount=integer}
---@param done function
---@return boolean
function this.SaveOwnPlayer(player, rewards, done)
    local profile = this.GetOwnProfile(player)
    if not profile or not repository then done({status="Error", reason="PROFILE_NOT_READY"}); return false end
    local connectionId = player.id
    return repository.SavePlayer(profile.userId, rewards, function(result)
        if result.status == "Saved" and alive and profiles[connectionId] == profile then profile.Player = result.record end
        done(result)
    end)
end
