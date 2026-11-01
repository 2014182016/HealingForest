
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject

    local soundService

    this.item = __EX_VARIABLE__.item()
    this.FootstepSound1 = __EX_VARIABLE__.asset.audioClip()
    this.FootstepSound2 = __EX_VARIABLE__.asset.audioClip()
    
    this.SwingSound1 = __EX_VARIABLE__.asset.audioClip()
    this.SwingSound2 = __EX_VARIABLE__.asset.audioClip()
    this.SwingSound3 = __EX_VARIABLE__.asset.audioClip()

    this.VoiceSound1 = __EX_VARIABLE__.asset.audioClip()
    this.VoiceSound2 = __EX_VARIABLE__.asset.audioClip()
    this.VoiceSound3 = __EX_VARIABLE__.asset.audioClip()
    this.VoiceSound4 = __EX_VARIABLE__.asset.audioClip()
    this.VoiceSound5 = __EX_VARIABLE__.asset.audioClip()
    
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


    local function PlaySwingSound()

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

        local soundIndex = math.random(1, 3)
        local swingSound = this.SwingSound1

        if soundIndex == 2 then
            swingSound = this.SwingSound2
        elseif soundIndex == 3 then
            swingSound = this.SwingSound3
        end
        
        if swingSound == nil then return end
        soundService:PlayAtPosition(swingSound, position, 1, 10, 100, 1, false)
        
    end

    local function PlayVocieSound()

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

        local soundIndex = math.random(1, 6)
        local voiceSound = nil

        if soundIndex == 1 then
            voiceSound = this.VoiceSound1
        elseif soundIndex == 2 then
            voiceSound = this.VoiceSound2
        elseif soundIndex == 3 then
            voiceSound = this.VoiceSound3
        elseif soundIndex == 4 then
            voiceSound = this.VoiceSound4
        elseif soundIndex == 5 then
            voiceSound = this.VoiceSound5
        end
        
        if voiceSound == nil then return end
        soundService:PlayAtPosition(voiceSound, position, 1, 10, 100, 1, false)
        
    end

    function this.OnSwing(animationEvent)

        if animationEvent.intParameter == 1 then
            PlaySwingSound()
        elseif animationEvent.intParameter == 2 then
            PlayVocieSound()
        end

    end
