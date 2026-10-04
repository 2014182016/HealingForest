local this = __CREATOR__.new()

local serviceApi
local script
local uiService
local platformService
local bubblyzService
local keyGuideEnable = true
local dirtyKeyGuideEnable = false
local cachedPlatformKey = "default"

local keyGuideScripts = {}
local uiLayoutModifiers = {}


this.CursorIcon2D = __EX_VARIABLE__.asset.texture2D()

local function GetPlatformKey()
    if platformService ~= nil then
        if platformService.isMobile == true then
            return "mobile"
        end
        if platformService.isDesktop == true then
            return "pc"
        end
        if platformService.isConsole == true then
            return "console"
        end
    end
    return "default"
end

local function CacheKeyGuideScripts()
    if uiService == nil then
        return
    end

    local hotKeyObjs = uiService:FindAll("HotKeyScript_C")
    if hotKeyObjs == nil then
        return
    end

    local isNeedHide = true
    if cachedPlatformKey == "pc" then
        isNeedHide = false
    end

    for i, v in ipairs(hotKeyObjs) do
        local keyGuideScript = hotKeyObjs[i]:GetLua()
        if keyGuideScript ~= nil then
            table.insert(keyGuideScripts, keyGuideScript)
            if isNeedHide == true then
                keyGuideScript.Hide()                
                keyGuideScript.EnableHotKeyByPlatform(false)
            end
        end
    end
end

local function CacheUILayoutModifiers()
    if uiService == nil then
        return
    end

    local modifiers = uiService:FindAll("UIObjectLayoutModifier_C")
    if modifiers == nil then
        return
    end

    for i, v in ipairs(modifiers) do
        local modifierScript = modifiers[i]:GetLua()
        if modifierScript ~= nil then
            table.insert(uiLayoutModifiers, modifierScript)
        end
    end
end

function this.OnStart()
    script = this.scriptObject
    serviceApi = this.serviceApi
    if serviceApi ~= nil then        
        uiService = serviceApi.uiService
        platformService = serviceApi.platformService
        bubblyzService = serviceApi.bubblyzService
        if bubblyzService ~= nil then
            bubblyzService.OnPropertyChanged:AddListener(this.OnBubblyzOptionChanged)
        end

    end

    cachedPlatformKey = GetPlatformKey()
    if script ~= nil then
        script:Log("platform key " .. tostring(cachedPlatformKey))
    end
    
    CacheKeyGuideScripts()
    CacheUILayoutModifiers()

    dirtyKeyGuideEnable = true
    this.RefreshBubblyzOptions()
    this.RefreshKeyGuideVisible()

    this.ApplyPlatformUILayout()
    this.ApplyCursorIcon()

end

function this.ApplyPlatformUILayout()
    if cachedPlatformKey ~= "pc" then
        return
    end

    for i, v in ipairs(uiLayoutModifiers) do
        v.ApplyByPlatform(cachedPlatformKey)
    end
end

function this.ApplyCursorIcon()
    if this.CursorIcon2D == nil then
        return
    end

    if cachedPlatformKey ~= "pc" then
        return
    end

    local cursor = serviceApi.inputService.cursor

    if cursor == nil then
        return
    end

    cursor:SetIcon(this.CursorIcon2D, sg.Vector2.New(9, 8))
end

function this.OnBubblyzOptionChanged(value)
    script:Log("option changed "..tostring(value))
    this.RefreshBubblyzOptions()
    this.RefreshKeyGuideVisible()
end

function this.RefreshBubblyzOptions()
    if bubblyzService == nil then
        return
    end

    if cachedPlatformKey == nil then
        return
    end

    if cachedPlatformKey == "pc" then
        if bubblyzService.keyGuideEnabled ~= keyGuideEnable then
            dirtyKeyGuideEnable = true
            keyGuideEnable = bubblyzService.keyGuideEnabled
        end        
    else
        keyGuideEnable = false
        dirtyKeyGuideEnable = false
    end
end

function this.RefreshKeyGuideVisible()    
    if dirtyKeyGuideEnable == false then
        return
    end

    dirtyKeyGuideEnable = false
    
    for i, v in ipairs(keyGuideScripts) do        
        v.EnableHotKeyByPlatform(keyGuideEnable)
        if keyGuideEnable then
            v.Show()
        else
            v.Hide()
        end        
    end
end
