-- Main menu overlay shown when the client enters CampingRestaurant.
-- Lua exposes no Scene/Game switch API, so the menu covers this Scene and "start" simply closes it.
-- Single/Coop both enter the current camp for now; Tutorial is intentionally inert; Exit asks the host to leave the Room.
---@class CRMainMenu: MetaTables
---@type CRMainMenu: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)
this.Menu = __EX_VARIABLE__.uiEntity()
this.Single = __EX_VARIABLE__.component.button()
this.Coop = __EX_VARIABLE__.component.button()
this.Settings = __EX_VARIABLE__.component.button()
this.Tutorial = __EX_VARIABLE__.component.button()
this.Exit = __EX_VARIABLE__.component.button()
this.Gameplay = __EX_VARIABLE__.clientScript()

local hooks = {}
local menuOpen = false
local exitRequested = false
---@type sg.CharacterInputController|nil
local controller = nil
local platesPrev = nil

local function hook(button, fn)
    if button then
        button.onClick:AddListener(fn)
        hooks[#hooks + 1] = { button.onClick, fn }
    end
end

-- The local Character may spawn after OnStart, so the controller is looked up lazily.
local function findController()
    local ps = this.serviceApi.playerService
    if ps == nil then return nil end
    local player = ps.localPlayer
    if player == nil or player.character == nil then return nil end
    for _, child in ipairs(player.character:GetChildren()) do
        local ok, candidate = child:CastByType(typeof(sg.CharacterInputController))
        if ok then return candidate end
    end
    return nil
end

local function setMove(enabled)
    controller = controller or findController()
    if controller then controller:SetMoveEnabled(enabled) end
end

-- System nameplates draw above our canvas; hide them while the menu covers the screen.
local function plates(hide)
    local cu = this.serviceApi.characterUIService
    if cu == nil then return end
    if hide and platesPrev == nil then
        platesPrev = cu.enabled
        cu.enabled = false
    elseif not hide and platesPrev ~= nil then
        cu.enabled = platesPrev
        platesPrev = nil
    end
end

-- The options window logic lives in CRGameplayClient (this.Options.open).
local function gameplayOptions()
    if this.Gameplay == nil then return nil end
    local lua = this.Gameplay:GetLua()
    return lua and lua.Options or nil
end

local function setOpen(open)
    menuOpen = open
    if this.Menu then this.Menu:SetActive(open) end
    plates(open)
    setMove(not open)
    if not open then
        local options = gameplayOptions()
        if options and options.isOpen and options.open then options.open(false) end
    end
end

local function startGame(mode)
    if not menuOpen then return end
    this.scriptObject:Log("[CR_MENU] START " .. mode)
    setOpen(false)
end

function this.OnStart()
    hook(this.Single, function() startGame("Single") end)
    hook(this.Coop, function() startGame("Coop") end)
    hook(this.Settings, function()
        local options = gameplayOptions()
        if options and options.open then
            options.open(true)
        else
            this.scriptObject:Log("[CR_MENU] OPTIONS_UNAVAILABLE")
        end
    end)
    -- Tutorial: no listener on purpose (not implemented yet).
    hook(this.Exit, function()
        if exitRequested then return end
        local room = this.serviceApi.room
        if room == nil then
            this.scriptObject:Log("[CR_MENU] EXIT_ROOM_UNAVAILABLE")
            return
        end
        exitRequested = true
        this.scriptObject:Log("[CR_MENU] EXIT")
        room:Exit()
    end)
    setOpen(true)
    this.scriptObject:Log("[CR_MENU] READY")
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    -- Keep the Character still while the menu is up, including a Character that spawns late.
    if menuOpen and controller == nil then setMove(false) end
end

function this.OnDestroy()
    for _, h in ipairs(hooks) do h[1]:RemoveListener(h[2]) end
    hooks = {}
    plates(false)
    if controller then controller:SetMoveEnabled(true) end
end
