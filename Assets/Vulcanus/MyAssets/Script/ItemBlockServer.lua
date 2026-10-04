
    local this = __CREATOR__.new()
    local Type = sg.Type

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local world
    local soundService

    local characterLiftHeight = 1.05
    local overlapHorizontalDistance = 1
    local overlapVerticalDistance = 0.5

    local function IsCharacterOverlappingTarget(character, position)
        if character == nil or position == nil then
            return false
        end

        local offset = character.position - position
        return math.abs(offset.x) <= overlapHorizontalDistance
            and math.abs(offset.y) <= overlapVerticalDistance
            and math.abs(offset.z) <= overlapHorizontalDistance
    end

    
    local targetPosition
    local targetRotation

    local delaytime = 0
    local checkVisible = true



this.Item = __EX_VARIABLE__.item()
    this.IsVisibleOnStart = __EX_VARIABLE__.bool(true)
    this.VisibleDelay = __EX_VARIABLE__.float(0)
this.PlaceObject = __EX_VARIABLE__.gameEntity()
    this.PlaceSound = __EX_VARIABLE__.asset.audioClip() -- audio clip type field


    function this.OnAwake()

        if this.Item then
            this.Item:SetWorldEnabled(this.IsVisibleOnStart)
        end
        
        checkVisible = this.IsVisibleOnStart
        
    end
    
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        world = serviceApi.world
        soundService = serviceApi.soundService
        
    end
    
    
    function this.OnUpdate(deltaTime)

        if checkVisible == true then return end

        delaytime = delaytime + deltaTime

        if delaytime >= this.VisibleDelay then
            checkVisible = true
            if this.Item then
                this.Item:SetWorldEnabled(true)
            end

        end
                
    end
    
    function this.OnDestroy()
        
    end

    __SERVER_CALL__(this, Type.vector3, Type.vector3)
    function this.SetTarget(position, rotation)

        targetPosition = position
        targetRotation = sg.Quaternion.Euler(rotation)

        if this.Item == nil then
            return
        end

        if this.PlaceObject == nil then
            return
        end

        local myOwner = this.Item:GetOwnerCharacter()
        if myOwner == nil then
            return
        end

        if IsCharacterOverlappingTarget(myOwner, targetPosition) then
            local liftPosition = myOwner.position + sg.Vector3.New(0, characterLiftHeight, 0)
            myOwner:Teleport(liftPosition)
        end

        world:Instantiate(this.PlaceObject, targetPosition, targetRotation)

        if this.PlaceSound then
            soundService:Play(this.PlaceSound)
        end
    end


    function this.AppearOnEvent()

        checkVisible = true
        if this.Item then
            this.Item:SetWorldEnabled(true)
        end
    end



    function this.DisappearOnEvent()

        checkVisible = true
        if this.Item then
            this.Item:SetWorldEnabled(false)
        end
    end

