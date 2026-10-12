    local this = __CREATOR__.new()

    ---@type sg.ScriptObject
    local scriptObject
    
    this.Icon = _VCOMPONENT_.image()    
    
    local cachedItem = nil          

    function this.OnStart()
        scriptObject = this.scriptObject        
    end
    
    function this.ChangeIcon(itemVo)
        if this.Icon ~= nil then
            this.Icon.sprite = itemVo.itemIcon
        end 
    end
    
    
