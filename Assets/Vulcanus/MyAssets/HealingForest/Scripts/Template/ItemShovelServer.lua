
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local playerService
    local physicService
    local soundService

    local list = {}
    local set = {} 

    local delaytime = 0
    local checkVisible = true

this.item = __EX_VARIABLE__.item()
    this.IsVisibleOnStart = __EX_VARIABLE__.bool(true)
    this.VisibleDelay = __EX_VARIABLE__.float(0)
    this.SwingRange = __EX_VARIABLE__.float(3)
    this.Power = __EX_VARIABLE__.float(40)
    this.PowerMaxSpeed = __EX_VARIABLE__.float(0)
    this.HitSounds = __EX_VARIABLE__.list(__EX_VARIABLE__.asset.audioClip())


    function this.OnAwake()

    
        if this.item then
            this.item:SetWorldEnabled(this.IsVisibleOnStart)
        end
        
        checkVisible = this.IsVisibleOnStart
        
    end
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject

        playerService = serviceApi.playerService
        physicService = serviceApi.physicsService
        soundService = serviceApi.soundService

        if this.item then
            this.item.OnUseBegin:AddListener(this.OnAttackBegin)
        end
        
    end
    
    
    function this.OnUpdate(deltaTime)

        if checkVisible == true then return end

        delaytime = delaytime + deltaTime

        if delaytime >= this.VisibleDelay then
            checkVisible = true
            if this.item then
                this.item:SetWorldEnabled(true)
            end

        end
                
    end
    



    local function add(obj)
        if set[obj] then return false end 
        table.insert(list, obj)
        set[obj] = true
        return true
    end

    local function contains(obj)
        return set[obj] == true
    end

    
    local function ResolveCharacter(vObject)
        local node = vObject
        while node ~= nil do
            local _, character = node:CastByType(typeof(sg.Character))
            if character ~= nil then
                return character
            end
            node = node.parent
        end
        return nil
    end

    function this.OnAttackBegin(item)
        list = {}
        set  = {}  
    end


    local function AngleAtA_Deg(a, b, c)
        local ab = b - a
        local ac = c - a

        
        ab.y = 0
        ac.y = 0

        
        if ab:SqrMagnitude() < 1e-10 or ac:SqrMagnitude() < 1e-10 then
            return nil
        end

        return sg.Vector3.Angle(ab, ac) -- degrees (0~180)
    end


    local function PlayHitSound()
        if not this.HitSounds then return  end

        local count = #this.HitSounds

        if count == 0 then return end

        local idx = math.random(1, count)

        if this.HitSounds[idx] == nil then return end

        soundService:Play(this.HitSounds[idx])



    end

    function this.OnAttack(anmationEvent)

        local itemPosition = this.item.position 

        local colliders = physicService:OverlapSphere(itemPosition, this.SwingRange)

        local myOwner = this.item:GetOwnerCharacter()
        if myOwner == nil then
            return
        end

        for i = 1, #colliders do
            local v = colliders[i]
            local go = v.gameEntity

            
            local character = ResolveCharacter(go)

            
            local hitKey = character or go

            
            local targetObject = character or go

            if myOwner ~= character and myOwner ~= go then

                local angle = AngleAtA_Deg(myOwner.position, targetObject.position, this.item.position)


                if angle ~= nil and angle <= 55 then
                    if not character then
                        

                        if v.attachedRigidbody then
                            if contains(hitKey) == false then
                                local to = v.attachedRigidbody.transform.position + sg.Vector3.New(0, 1, 0)
                                local direct = to - this.item.position
                                local f = direct.normalized * this.Power

                                v.attachedRigidbody:AddForce(f, sg.ForceMode.Impulse)
                                PlayHitSound()
                                add(hitKey)
                            end

                        end

                    else
                        

                        if contains(hitKey) == false then

                            local to = targetObject.position + sg.Vector3.New(0, 1, 0)
                            local direct = to - this.item.position
                            local f = direct.normalized * this.Power

                            character:KnockBack(f,  sg.ForceMode.Impulse, this.PowerMaxSpeed)
                            PlayHitSound()
                            add(hitKey)
                        end

                    end
                end

            end

        end
    end



    function this.AppearOnEvent()

        checkVisible = true
        if this.item then
            this.item:SetWorldEnabled(true)
        end
    end



    function this.DisappearOnEvent()

        checkVisible = true
        if this.item then
            this.item:SetWorldEnabled(false)
        end
    end

