-- Fixed-map camp server (ServerScriptObject FM_Server). Keeps one game per player, runs FMRules for every command and
-- clock tick, and sends the owner a snapshot. The client only draws, judges its mini-games and reports the marks.
-- Network: Client -> CallServer(this.Server, "Hello" | "Command") ; Server -> CallOwner(this.Client, playerId, "Snapshot").
-- Not saved between sessions yet (the prototype has no save either).
---@class FMServer: MetaTables
---@type FMServer: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)
this.Client = __EX_VARIABLE__.clientScript()
this.Rules = __EX_VARIABLE__.serverScript()

local json, rules
local games = {}
local BEAT = 1

-- cjson gives every number back as a float; whole values become integers again so a loaded camp prints "3", not "3.0"
local function ints(t)
    if not math.type then return t end
    for k, v in pairs(t) do
        if type(v) == "table" then ints(v) elseif math.type(v) == "float" and v == math.floor(v) then t[k] = math.tointeger(v) end
    end
    return t
end

local function ready()
    if rules then return true end
    local lua = this.Rules and this.Rules:GetLua()
    if not lua or not lua.Create then return false end
    rules = lua.Create()
    return true
end

local function push(id, game, result, withConfig)
    if not this.Client then return end
    game.beat = 0
    local payload = { s = game.S }
    if withConfig then payload.cfg = rules.Config end
    local ok, why = pcall(function()
        this.scriptObject:CallOwner(this.Client, id, "Snapshot", json.encode(payload), json.encode(result or {}))
    end)
    if not ok then this.scriptObject:Log("[FM] SNAPSHOT_FAILED " .. tostring(why)) end
end

function this.OnStart()
    json = require("cjson")
    this.scriptObject:Log("[FM] server start rules=" .. tostring(ready()))
end

__SERVER_CALL__(this)
function this.Hello()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local game = games[p.id]
    if not game then
        game = { S = rules.New(), beat = 0 }
        games[p.id] = game
        this.scriptObject:Log("[FM] new game for " .. tostring(p.id))
    end
    push(p.id, game, { hello = true }, true)
end

__SERVER_CALL__(this, sg.Type.string)
function this.Command(payload)
    local p = this.callerPlayer
    if not p or not ready() then return end
    local game = games[p.id]
    if not game then return end
    local okDecode, c = pcall(json.decode, payload)
    if not okDecode or type(c) ~= "table" then return end
    if c.action == "Reset" then
        game.S = rules.New()
        push(p.id, game, { id = c.id, ok = true, say = "새 캠핑장을 시작해요" })
        return
    end
    -- Cheats (test tools, FMRules C.cheats): keep one copy of this player's camp and put it back. Guests and a dish
    -- being cooked are not kept. The copy lives only as long as this server session.
    if c.action == "CheatSave" or c.action == "CheatLoad" then
        if not rules.Config.cheats then push(p.id, game, { id = c.id, ok = false }); return end
        if c.action == "CheatSave" then
            game.saved = json.encode(game.S)
            push(p.id, game, { id = c.id, ok = true, say = "지금 상태를 저장했어요 · 손님과 진행 중인 일은 저장하지 않아요" })
        elseif not game.saved then
            push(p.id, game, { id = c.id, ok = false, say = "저장한 상태가 없어요" })
        else
            local okLoad, S = pcall(function() return ints(json.decode(game.saved)) end)
            if not okLoad or type(S) ~= "table" then push(p.id, game, { id = c.id, ok = false, say = "저장한 상태를 읽지 못했어요" }); return end
            S.guests = {}; S.cooking = nil; S.rev = (game.S.rev or 0) + 1
            game.S = S
            push(p.id, game, { id = c.id, ok = true, say = "저장한 상태를 불러왔어요" })
        end
        return
    end
    local okRun, ok, say, extra = pcall(rules.Command, game.S, c)
    if not okRun then
        this.scriptObject:Log("[FM] COMMAND_ERROR " .. tostring(c.action) .. " " .. tostring(ok))
        push(p.id, game, { id = c.id, ok = false })
        return
    end
    local result = { id = c.id, action = c.action, ok = ok == true, say = say }
    if type(extra) == "table" then for k, v in pairs(extra) do result[k] = v end end
    push(p.id, game, result)
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    if not rules then return end
    local dt = math.min(deltaTime or 0, .25)
    for id, game in pairs(games) do
        local S = game.S
        local changed = rules.Tick(S, dt)
        game.beat = game.beat + dt
        if changed or game.beat >= BEAT then
            local result
            if S.say then result = { say = S.say }; S.say = nil end
            push(id, game, result)
        end
    end
end

function this.OnDestroy()
    games = {}
end
