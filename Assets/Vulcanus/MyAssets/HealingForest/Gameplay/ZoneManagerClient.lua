    local this = __CREATOR__.new()

    local Type = sg.Type

    ---@type sg.ServiceApi
    local serviceApi

    this.AutoStart = __EX_VARIABLE__.bool(true)

    function this.OnStart()
        serviceApi = this.serviceApi
    end

    function this.OnUpdate(deltaTime)
    end

    function this.OnDestroy()
    end

    -- 로컬 플레이어가 존에 진입했을 때 호출된다. 필요한 처리를 여기에 구현한다.
    function this.OnZoneEnter(zoneID, playerID)
        print("[ZoneManager] 존 진입 zoneID=" .. tostring(zoneID) .. " playerID=" .. tostring(playerID)) -- 동작 확인용 로그, 확인 후 삭제 가능
    end

    -- 로컬 플레이어가 존에서 이탈했을 때 호출된다. 필요한 처리를 여기에 구현한다.
    function this.OnZoneExit(zoneID, playerID)
        print("[ZoneManager] 존 이탈 zoneID=" .. tostring(zoneID) .. " playerID=" .. tostring(playerID)) -- 동작 확인용 로그, 확인 후 삭제 가능
    end

    __CLIENT_CALL__(this, Type.string, Type.bool, Type.int)
    function this.OnZoneTriggered(zoneID, isEnter, playerID)
        local localPlayer = serviceApi ~= nil and serviceApi.playerService ~= nil and serviceApi.playerService.localPlayer or nil
        local localPlayerID = localPlayer ~= nil and tonumber(localPlayer.id) or 0
        local triggeredPlayerID = tonumber(playerID) or 0
        if localPlayerID <= 0 or triggeredPlayerID ~= localPlayerID then
            return
        end

        if isEnter == true then
            this.OnZoneEnter(tostring(zoneID or ""), triggeredPlayerID)
        else
            this.OnZoneExit(tostring(zoneID or ""), triggeredPlayerID)
        end
    end
