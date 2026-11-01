
    local this = __CREATOR__.new()

    ---@type sg.ServiceApi    
    local serviceApi
    ---@type sg.ScriptObject
    local scriptObject
    local inputService

    local initialed = false
    local isBlockInput = false
    

    function this.OnEnable()

        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        inputService = serviceApi.inputService

        initialed = true 
        isBlockInput = false

        scriptObject.parent.OnAdded:AddListener(this.OnAdded)
        scriptObject.parent.OnRemoved:AddListener(this.OnRemoved)
        scriptObject.parent.OnFrozen:AddListener(this.OnFreezed)
        scriptObject.parent.OnResumed:AddListener(this.OnResumed)

    end
    
    
    function this.OnStart()
    
        serviceApi = this.serviceApi
        scriptObject = this.scriptObject
        inputService = serviceApi.inputService
        
        
    end
    
    
    function this.OnDestroy()

        if initialed == false then 
            return 
        end

        scriptObject.parent.OnAdded:RemoveListener(this.OnAdded)
        scriptObject.parent.OnRemoved:RemoveListener(this.OnRemoved)
        scriptObject.parent.OnFrozen:RemoveListener(this.OnFreezed)
        scriptObject.parent.OnResumed:RemoveListener(this.OnResumed)


        if isBlockInput == true then
            inputService.gate:Unblock("Statue", sg.InputChannel.Gameplay)
            isBlockInput = false
        end
        
    end

    function this.OnAdded(character, buff)

        if character.player.isLocalPlayer == false then
            return
        end


        if isBlockInput == false then
            inputService.gate:Block("Statue", sg.InputChannel.Gameplay)
            isBlockInput = true
        end
        

    end


    function this.OnRemoved(character, buff)

        if character.player.isLocalPlayer == false then
            return
        end


        if isBlockInput == true then
            inputService.gate:Unblock("Statue", sg.InputChannel.Gameplay)
            isBlockInput = false
        end

    end

    function this.OnFreezed(character, buff)
        
        if character.player.isLocalPlayer == false then
            return
        end

    end

    function this.OnResumed(character, buff)

        if character.player.isLocalPlayer == false then
            return
        end

    end
