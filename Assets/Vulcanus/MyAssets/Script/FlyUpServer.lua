
    local this = __CREATOR__.new()
        
    local serviceApi
    local scriptObject
    local soundService
    local world
    local buff


    local lifeTime = 5 
    local activeBuff = false
    local initialed = false
    local flyUpForce = 0  
    local owner 
    local effectObject
    local effectZippo
    -- 레거시: 공중 FallenMoveForceMultiple(0.25)를 runSpeed 가산으로 상쇄하던 보정.
    -- 현재 CharacterVo 공중 XZ 배율은 1.0 이라 보정이 필요 없고, 버프 중 공중 속도만 지상×4로 올린 뒤
    -- 버프 종료 시 목표가 급감한다. 완전 삭제는 하지 않고 비활성만 유지한다.
    -- local fallenMoveForceMultiple = 0.25
    -- local appliedMoveSpeedBonus = 0
    -- local moveSpeedCompensated = false

    local function PlayParticleSystem(effect, fieldName)
        if effect == nil then
            return
        end

        local isWorldObject, worldObject = effect:CastByType(typeof(sg.WorldObject))
        if not isWorldObject or worldObject == nil then
            scriptObject:Log("[FlyUpServer] " .. fieldName .. " must instantiate a WorldObject")
            return
        end

        local hasParticle, particle = worldObject:GetComponentInChildrenByType(typeof(sg.ParticleSystem))
        if not hasParticle or particle == nil then
            scriptObject:Log("[FlyUpServer] " .. fieldName .. " requires a ParticleSystem")
            return
        end

        particle:Play()
    end

   

    
    this.LifeTime = __EX_VARIABLE__.float(5)
    this.IntervalTime = __EX_VARIABLE__.float(0.9)
    this.IntervalDuratioin = __EX_VARIABLE__.float(0.4)
    this.BuffEffect = __EX_VARIABLE__.gameEntity()
    this.ZippoEffect = __EX_VARIABLE__.gameEntity()
    this.BuffSound = __EX_VARIABLE__.asset.audioClip()
    this.ClientScript = __EX_VARIABLE__.clientScript()


    local first_force = 35
    local interval_startTime = 1
    local interval_time = 1
    local insideintervalDuration = 0

    

    local isIntervalSequence = false
    local conditionOnce = false
    local appliedEffecs = false 


    function this.OnEnable()
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        soundService = serviceApi.soundService
        world = serviceApi.world



        if initialed == true then
            return 
        end

        initialed = true 
        
        scriptObject.parent.OnBeforeAdded:AddListener(this.OnBeforeAdded)
        scriptObject.parent.OnAdded:AddListener(this.OnAdded)
        scriptObject.parent.OnBeforeRemoved:AddListener(this.OnBeforeRemoved)
        scriptObject.parent.OnRemoved:AddListener(this.OnRemoved)
        scriptObject.parent.OnFrozen:AddListener(this.OnFreezed)
        scriptObject.parent.OnResumed:AddListener(this.OnResumed)
        
    end
    
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        
        world = serviceApi.world
        soundService = serviceApi.soundService

        
        
    end
    
    
    function this.OnUpdate(deltaTime)

        if activeBuff == false then
            return 
        end

        lifeTime = lifeTime - deltaTime

        if lifeTime <= 0 then
            lifeTime = this.LifeTime
            activeBuff = false
            scriptObject:Log("time out")
            local go = scriptObject.parent.parent 

            local _, character = go:CastByType(typeof(sg.Character)) 

            if character then
                scriptObject:Log("character")
                character:RemoveBuff(scriptObject.parent)
            end


        end

        this.ForceUpdate(deltaTime)
        
                        
    end

    function this.OnFixedUpdate(deltaTime)
        
        this.ForceToOwner(deltaTime)
                
    end


    function this.ChangeFlyUpForce(force)

        if force ~= flyUpForce then
            flyUpForce = force
            scriptObject:CallClients(this.ClientScript, "OnChangeFlyForce", flyUpForce)
        end

        scriptObject:Log("Up Force "..force)
        
    end

    function this.ForceToOwner(deltaTime)
         if activeBuff == false then
            return 
        end

        if flyUpForce == 0 then
            return 
        end

        if not owner then return end


        owner:AddForce(sg.Vector3.New(0, flyUpForce, 0), sg.ForceMode.Acceleration)


    end

    
    function this.ForceUpdate(deltaTime)


        if activeBuff == false then
            return 
        end

        local spendTime = this.LifeTime - lifeTime
        spendTime = math.max(0, math.min(spendTime, this.LifeTime))

        if spendTime > interval_startTime then

            if isIntervalSequence == false then
                isIntervalSequence = true
                this.ChangeFlyUpForce(0)
            end

            conditionOnce = false

            if appliedEffecs == false then
                interval_time = interval_time - deltaTime

                if interval_time <= 0 then
                    insideintervalDuration = this.IntervalDuratioin
                    interval_time = 0
                    this.ChangeFlyUpForce(35)
                    appliedEffecs = true 
                end

                conditionOnce = true

            end

            if not conditionOnce and appliedEffecs then
                insideintervalDuration = insideintervalDuration - deltaTime
                if insideintervalDuration <= 0 then
                    interval_time = this.IntervalTime -- + insideintervalDuration
                    insideintervalDuration = 0
                    this.ChangeFlyUpForce(0)
                    appliedEffecs = false
                end
            end

        end
        
    end

    
    function this.OnBeforeAdded(character, buff)

        scriptObject:Log("OnBeforeAdded")
        
    end


    -- local function ApplyMoveSpeedCompensation(character)
    --
    --     if not character or moveSpeedCompensated then
    --         return
    --     end
    --
    --     appliedMoveSpeedBonus = character.runSpeed * ((1 / fallenMoveForceMultiple) - 1)
    --     character.runSpeed = character.runSpeed + appliedMoveSpeedBonus
    --     moveSpeedCompensated = true
    --
    -- end
    --
    -- local function RemoveMoveSpeedCompensation(character)
    --
    --     if not character or not moveSpeedCompensated then
    --         return
    --     end
    --
    --     character.runSpeed = character.runSpeed - appliedMoveSpeedBonus
    --     appliedMoveSpeedBonus = 0
    --     moveSpeedCompensated = false
    --
    -- end


    function this.OnAdded(character, buff)

        
        owner = character
        -- ApplyMoveSpeedCompensation(owner)

        -- owner:StopState(sg.CharacterState.HeadButt)
        -- owner:StopState(sg.CharacterState.Jump)
        owner:SetStateEnabled(sg.CharacterStateType.Jumping, false)
        owner:SetStateEnabled(sg.CharacterStateType.Dash, false)
        owner.velocity = sg.Vector3.New(0, 0, 0)
        


        if this.BuffSound then
            soundService:Play(this.BuffSound)    
        end

        
        if this.BuffEffect then
            effectObject = world:Instantiate(this.BuffEffect, sg.Vector3.New(0, 0, 0), sg.Quaternion.New(0, 0, 0, 1))
            
            owner:AttachToMountPoint(
                effectObject,
                "Back",
                sg.Vector3.New(0, 0, 0),
                sg.Vector3.New(90, 0, 0))
            

            PlayParticleSystem(effectObject, "BuffEffect")

            
        end

        if this.ZippoEffect then
            effectZippo = world:Instantiate(this.ZippoEffect, sg.Vector3.New(0, 0, 0), sg.Quaternion.New(0, 0, 0, 1))
            
            owner:AttachToMountPoint(
                effectZippo,
                "Back",
                sg.Vector3.New(0, 0.4, -0.7),
                sg.Vector3.New(90, 0, 0))

            


        end

        flyUpForce = first_force
        
        scriptObject:CallClients(this.ClientScript, "OnChangeFlyForce", flyUpForce)


        lifeTime = this.LifeTime
        interval_time = this.IntervalTime

        activeBuff = true 


        
    end


    function this.OnBeforeRemoved(character, buff)


        
    end

    function this.OnRemoved(character, buff)

        activeBuff = false
        -- RemoveMoveSpeedCompensation(character)


        if effectObject then
            effectObject:Destroy()
            effectObject = nil
        end
        if effectZippo then
            effectZippo:Destroy()
            effectZippo = nil 
        end

        owner = character

        owner:SetStateEnabled(sg.CharacterStateType.Jumping, true)
        owner:SetStateEnabled(sg.CharacterStateType.Dash, true)

        
    end


    function this.OnFreezed(character, buff)

        activeBuff = false
        -- RemoveMoveSpeedCompensation(character)

        if effectObject then
            effectObject:Destroy()
            effectObject = nil
        end
        if effectZippo then
            effectZippo:Destroy()
            effectZippo = nil 
        end

        owner:SetStateEnabled(sg.CharacterStateType.Jumping, true)
        owner:SetStateEnabled(sg.CharacterStateType.Dash, true)


        
    end

     function this.OnResumed(character, buff)

        activeBuff = true


        owner = character
        -- ApplyMoveSpeedCompensation(owner)

        owner:SetStateEnabled(sg.CharacterStateType.Jumping, false)
        owner:SetStateEnabled(sg.CharacterStateType.Dash, false)



        if this.BuffEffect then
            effectObject = world:Instantiate(this.BuffEffect, sg.Vector3.New(0, 0, 0), sg.Quaternion.New(0, 0, 0, 1))
            owner:AttachToMountPoint(
                effectObject,
                "Back",
                sg.Vector3.New(0, 0, 0),
                sg.Vector3.New(90, 0, 0))
            

            PlayParticleSystem(effectObject, "BuffEffect")

            
        end

        if this.ZippoEffect then
            effectZippo = world:Instantiate(this.ZippoEffect, sg.Vector3.New(0, 0, 0), sg.Quaternion.New(0, 0, 0, 1))
            owner:AttachToMountPoint(
                effectZippo,
                "Back",
                sg.Vector3.New(0, 0.4, -0.7),
                sg.Vector3.New(90, 0, 0))
            


        end

        scriptObject:CallClients(this.ClientScript, "OnChangeFlyForce", flyUpForce)


        
    end




