
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject


    local soundService


    this.item = __EX_VARIABLE__.item()
    this.SwingSound = __EX_VARIABLE__.asset.audioClip()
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
    

    function this.OnSwing01(anmationEvent)

        

        if this.item == nil then return end
        if scriptObject == nil then return end
        if this.SwingSound == nil then return end

        local position = this.item.position

        soundService:PlayAtPosition(this.SwingSound, position, 1, 10, 100, 1, false)

        
    end


    function this.OnSwing02(anmationEvent)

        

        if this.item == nil then return end
        if scriptObject == nil then return end

        local position = this.item.position

        if serviceApi == nil then return end
        if soundService == nil then
            soundService = serviceApi.soundService
        end
        if soundService == nil then return end
        if math.random(1, 5) ~= 1 then return end

        local voiceSoundIndex = math.random(1, 5)
        local voiceSound = this.VoiceSound1

        if voiceSoundIndex == 2 then
            voiceSound = this.VoiceSound2
        elseif voiceSoundIndex == 3 then
            voiceSound = this.VoiceSound3
        elseif voiceSoundIndex == 4 then
            voiceSound = this.VoiceSound4
        elseif voiceSoundIndex == 5 then
            voiceSound = this.VoiceSound5
        end

        if voiceSound == nil then return end
        soundService:PlayAtPosition(voiceSound, position, 1, 10, 100, 1, false)

    end


