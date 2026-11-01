
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local playerService

    this.AutoStart = __EX_VARIABLE__.bool(true)
    --this.ZoneManagerClient = __EX_VARIABLE__.clientScript()

    local zoneStateMap = {}
    local cachedZoneManagerClient = nil

    local function getOrCreateZoneState(zoneID)
        local normalizedZoneID = tostring(zoneID or "")
        local zoneState = zoneStateMap[normalizedZoneID]
        if zoneState == nil then
            zoneState = {}
            zoneStateMap[normalizedZoneID] = zoneState
        end

        return zoneState
    end

    local function getZoneState(zoneID)
        return zoneStateMap[tostring(zoneID or "")]
    end

    local function getZoneManagerClient()
        if cachedZoneManagerClient ~= nil then
            return cachedZoneManagerClient
        end

        --if this.ZoneManagerClient ~= nil then
        --    cachedZoneManagerClient = this.ZoneManagerClient
        --    return cachedZoneManagerClient
        --end

        if scriptObject ~= nil and scriptObject.parent ~= nil then
            cachedZoneManagerClient = scriptObject.parent:Find("ZoneManagerClient")
        end

        if cachedZoneManagerClient == nil then
            local world = serviceApi ~= nil and serviceApi.world or nil
            if world ~= nil and world.Find ~= nil then
                cachedZoneManagerClient = world:Find("ZoneManagerClient")
            end
        end

        return cachedZoneManagerClient
    end

    local function callZoneManagerClient(playerID, functionName, ...)
        local clientVo = getZoneManagerClient()
        if scriptObject == nil or clientVo == nil or scriptObject.CallOwner == nil then
            return
        end

        local ownerID = tonumber(playerID) or 0
        if ownerID <= 0 then
            return
        end

        scriptObject:CallOwner(clientVo, ownerID, functionName, ...)
    end

    local function removePlayerFromAllZones(playerID, shouldNotify)
        local normalizedPlayerID = tonumber(playerID) or 0
        if normalizedPlayerID <= 0 then
            return
        end

        for zoneID, zoneState in pairs(zoneStateMap) do
            if zoneState ~= nil and zoneState[normalizedPlayerID] == true then
                zoneState[normalizedPlayerID] = nil

                if shouldNotify == true then
                    callZoneManagerClient(normalizedPlayerID, "OnZoneTriggered", zoneID, false, normalizedPlayerID)
                end
            end
        end
    end

    function this.OnStart()
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        playerService = serviceApi ~= nil and serviceApi.playerService or nil

        if playerService ~= nil and playerService.OnPlayerLeave ~= nil then
            playerService.OnPlayerLeave:AddListener(this.OnPlayerLeave)
        end
    end

    function this.OnUpdate(deltaTime)
    end

    function this.OnDestroy()
        if playerService ~= nil and playerService.OnPlayerLeave ~= nil then
            playerService.OnPlayerLeave:RemoveListener(this.OnPlayerLeave)
        end
        cachedZoneManagerClient = nil
    end

    function this.HandleZoneTriggered(zoneID, isEnter, playerID)
        local normalizedPlayerID = tonumber(playerID) or 0
        if normalizedPlayerID <= 0 then
            return
        end

        local zoneState = getOrCreateZoneState(zoneID)
        if isEnter == true then
            zoneState[normalizedPlayerID] = true
        else
            zoneState[normalizedPlayerID] = nil
        end
    end

    function this.GetCurrentZoneIDByPlayerID(playerID)
        local normalizedPlayerID = tonumber(playerID) or 0
        if normalizedPlayerID <= 0 then
            return ""
        end

        for zoneID, zoneState in pairs(zoneStateMap) do
            if zoneState ~= nil and zoneState[normalizedPlayerID] == true then
                return zoneID
            end
        end

        return ""
    end

    function this.GetPlayerIDListByZoneID(zoneID)
        local zoneState = getZoneState(zoneID)
        local playerIDList = {}
        if zoneState == nil then
            return playerIDList
        end

        for playerID, isExists in pairs(zoneState) do
            if isExists == true then
                table.insert(playerIDList, playerID)
            end
        end

        return playerIDList
    end

    function this.IsPlayerInZone(playerID, zoneID)
        local normalizedPlayerID = tonumber(playerID) or 0
        if normalizedPlayerID <= 0 then
            return false
        end

        local zoneState = getZoneState(zoneID)
        if zoneState == nil then
            return false
        end

        return zoneState[normalizedPlayerID] == true
    end

    function this.OnPlayerLeave(player)
        if player == nil then
            return
        end

        removePlayerFromAllZones(player.id, true)
    end

    function this.OnPlayerReady(player)
    end

    function this.OnZoneTriggered(zoneID, isEnter, playerID)
        this.HandleZoneTriggered(zoneID, isEnter, playerID)
        callZoneManagerClient(playerID, "OnZoneTriggered", tostring(zoneID or ""), isEnter == true, tonumber(playerID) or 0)
    end
