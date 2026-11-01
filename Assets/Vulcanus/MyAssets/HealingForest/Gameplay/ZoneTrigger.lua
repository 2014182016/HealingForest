
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local cachedZoneManagerServerLua = nil

    this.AutoStart = __EX_VARIABLE__.bool(true)
    this.ZoneID = __EX_VARIABLE__.string("")
    -- 인스펙터에서 ZoneManagerServer 스크립트 오브젝트를 연결한다.
    this.ZoneManagerServer = __EX_VARIABLE__.serverScript()
    
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        
    end
    
    
    function this.OnUpdate(deltaTime)
                
    end
    
    function this.OnDestroy()
        cachedZoneManagerServerLua = nil
    end

    local function getZoneManagerServerLua()
        if cachedZoneManagerServerLua ~= nil then
            return cachedZoneManagerServerLua
        end

        local zoneManagerVo = this.ZoneManagerServer

        if zoneManagerVo ~= nil and zoneManagerVo.GetLua ~= nil then
            cachedZoneManagerServerLua = zoneManagerVo:GetLua()
        end

        return cachedZoneManagerServerLua
    end

    local function resolveCharacterFromCollider(collider)
        if collider == nil then
            return nil
        end

        -- 트리거에 겹치는 콜라이더가 자식 figure piece(예: 아바타 body)일 수 있으므로
        -- Character 로 캐스팅될 때까지 부모 계층을 거슬러 올라간다.
        local node = collider.gameEntity
        while node ~= nil do
            local castOk, character = node:CastByType(typeof(sg.Character))
            if castOk == true and character ~= nil then
                return character
            end
            node = node.parent
        end

        return nil
    end

    function this.OnTriggerEnter(collider)
        this.TriggerZoneEvent(collider, true)
    end

    function this.OnTriggerExit(collider)
        this.TriggerZoneEvent(collider, false)
    end

    function this.TriggerZoneEvent(collider, isEnter)
        local zoneManagerLua = getZoneManagerServerLua()
        if zoneManagerLua == nil or zoneManagerLua.OnZoneTriggered == nil then
            return
        end

        local character = resolveCharacterFromCollider(collider)
        if character == nil or character.player == nil then
            return
        end

        local playerID = tonumber(character.player.id) or 0
        zoneManagerLua.OnZoneTriggered(tostring(this.ZoneID or ""), isEnter == true, playerID)
    end

    function this.OnClick()

    end
