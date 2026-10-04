
    local this = __CREATOR__.new()

    this.Target = __EX_VARIABLE__.gameEntity()
    this.Offset = __EX_VARIABLE__.vector3()
    this.UseLocalPlayer = __EX_VARIABLE__.bool(true)
    
    local serviceApi
    local scriptObject
    local playerService
    local blockUpdate = false

    local _transform
    local _camera
    
    local function onCreateCharacter(player)
        if not this.UseLocalPlayer then return end

        if player.isLocalPlayer then
            this.Target = player.character
            blockUpdate = false
        end
    end

    local function OnDestroyCharacter(player)
        if not this.UseLocalPlayer then return end
        if player == nil then return end        

        if player.isLocalPlayer then
            if player.character == this.Target then                
                blockUpdate = true
            end
        end
    end
    
    local playerBindings = {}

    local function UnbindPlayer(player)
        local binding = playerBindings[player]
        if binding == nil then return end
        binding.createdEvent:RemoveListener(binding.onCreated)
        binding.destroyingEvent:RemoveListener(binding.onDestroying)
        playerBindings[player] = nil
    end

    local function BindPlayer(player)
        if not this.UseLocalPlayer or player == nil or not player.isLocalPlayer then return end
        if playerBindings[player] ~= nil then return end
        local binding = {
            createdEvent = player.OnCharacterCreated,
            destroyingEvent = player.OnCharacterDestroying,
            onCreated = function() onCreateCharacter(player) end,
            onDestroying = function() OnDestroyCharacter(player) end,
        }
        playerBindings[player] = binding
        binding.createdEvent:AddListener(binding.onCreated)
        binding.destroyingEvent:AddListener(binding.onDestroying)
        if player.character ~= nil then onCreateCharacter(player) end
    end

    local function OnPlayerLeave(player)
        OnDestroyCharacter(player)
        UnbindPlayer(player)
    end

    function this.OnAwake()
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        playerService = serviceApi.playerService
    end

    function this.OnStart()
        _transform = scriptObject.parent
        _camera = serviceApi.cameraService:GetGameCamera()

        if this.UseLocalPlayer and playerService ~= nil then
            playerService.OnPlayerJoin:AddListener(BindPlayer)
            playerService.OnPlayerReady:AddListener(BindPlayer)
            playerService.OnPlayerLeave:AddListener(OnPlayerLeave)
            for _, player in ipairs(playerService:GetPlayers()) do
                BindPlayer(player)
            end
        end
    end
    
    
    function this.OnUpdate(deltaTime)
        if blockUpdate == true then return end
        if this.Target == nil then return end
        local _, character = this.Target:CastByType(typeof(sg.Character))
        --if this.Target == nil then return end
        if _camera == nil then return end
        if _transform == nil then return end        

        local pos 
        local forward

        if character then
            pos = character.position
            forward = character.forward

        else
            if this.Target == nil then return end
            local targetTransform = this.Target
            pos = targetTransform.position
            forward = targetTransform.forward 

        end


        pos.y = pos.y + this.Offset.y
        _transform.position = pos + forward * this.Offset.x

        if _camera ~= nil then
            _transform.rotation = _camera.rotation
        end
    end
    
    function this.OnDestroy()
        if playerService then
            playerService.OnPlayerJoin:RemoveListener(BindPlayer)
            playerService.OnPlayerReady:RemoveListener(BindPlayer)
            playerService.OnPlayerLeave:RemoveListener(OnPlayerLeave)
        end
        local players = {}
        for player in pairs(playerBindings) do players[#players + 1] = player end
        for _, player in ipairs(players) do UnbindPlayer(player) end
    end

    function this.SetTarget(target)        
        this.Target = target
        blockUpdate = false
    end

