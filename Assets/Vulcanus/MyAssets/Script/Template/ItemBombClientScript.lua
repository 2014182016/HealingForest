
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject

    local soundService

    this.item = __EX_VARIABLE__.item()
    this.FootstepSound1 = __EX_VARIABLE__.asset.audioClip()
    this.FootstepSound2 = __EX_VARIABLE__.asset.audioClip()
    
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        soundService = serviceApi.soundService
        
    end
    
    
    function this.OnFootstep(animationEvent)

        if this.item == nil then return end
        if scriptObject == nil then return end

        if serviceApi == nil then return end
        if soundService == nil then
            soundService = serviceApi.soundService
        end
         if soundService == nil then return end


        local myOwner = this.item:GetOwnerCharacter()
        if myOwner == nil then return end

         
        local position = myOwner.position
        
 
        local sound = this.FootstepSound1
        if animationEvent.intParameter == 2 then
            sound = this.FootstepSound2
        end

        

        if sound == nil then return end

        

        soundService:PlayAtPosition(sound, position, 1, 0, 20, 1, false)

        

    end
