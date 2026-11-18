-- Fixed-map camp server (ServerScriptObject FM_Server). Keeps ONE shared camp for everyone in this session (user
-- request 2026-11-18: the two clients of "Server And Client" must play the same camp), runs FMRules for every command
-- and clock tick, and sends every connected player the same snapshot. The client only draws, judges its mini-games
-- and reports the marks.
-- A panel someone has open (gathering, cooking, building) belongs to that player: the rules keep one such slot in the
-- state, so the server swaps each player's own slot in before a command and takes it out again afterwards. Two players
-- can therefore gather, cook or build at the same time without ending each other's panel.
-- Network: Client -> CallServer(this.Server, "Hello" | "Command" | "Move" | "Co") ;
--          Server -> CallOwner(this.Client, playerId, "Snapshot" | "Peers" | "Co") for each known player.
-- "Co" carries a shared co-op mini-game panel between two clients (FMClient A.netEvent); the server only relays it.
-- A player who sends nothing for DROP seconds is dropped from the list (the client sends Move at least every 2 s).
-- Not saved between sessions yet (the prototype has no save either).
---@class FMServer: MetaTables
---@type FMServer: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)
this.Client = __EX_VARIABLE__.clientScript()
this.Rules = __EX_VARIABLE__.serverScript()

local json, rules
-- camp: { S = state, epoch = n (changes when the camp is replaced), beat = seconds since the last snapshot, saved }
local camp
-- players[id] = { n = join order, x, y, face, carry, seen = server clock, slot = { gathering, cooking, building } }
local players = {}
local joined = 0
local clock = 0
local BEAT, DROP = 1, 10
local SLOTS = { "gathering", "cooking", "building" }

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

local function ensureCamp()
    if not camp then camp = { S = rules.New(), epoch = 1, beat = 0 } end
    return camp
end

local function peerList()
    local list = {}
    for id, p in pairs(players) do
        list[#list + 1] = { id = tostring(id), n = p.n, x = p.x, y = p.y, face = p.face, carry = p.carry }
    end
    table.sort(list, function(a, b) return a.n < b.n end)
    return list
end

local function callOwner(id, fn, a, b)
    local ok, why = pcall(function()
        if b ~= nil then this.scriptObject:CallOwner(this.Client, id, fn, a, b)
        else this.scriptObject:CallOwner(this.Client, id, fn, a) end
    end)
    if not ok then this.scriptObject:Log("[FM] " .. fn .. "_FAILED " .. tostring(id) .. " " .. tostring(why)) end
end

-- One snapshot to every player. The player who sent the command (callerId) gets its result (reply id, line to show);
-- the others get only the shared fields of it. cfgFor: the player who also needs the rules' config (just joined).
local function pushAll(result, callerId, cfgFor)
    if not this.Client or not camp then return end
    camp.beat = 0
    local peers = peerList()
    local state = json.encode(camp.S)
    local shared = {}
    if result then shared.say = result.shared and result.say or nil; shared.ending = result.ending end
    local sharedText = json.encode(shared)
    for id, p in pairs(players) do
        local cfg = (cfgFor ~= nil and id == cfgFor) and (',"cfg":' .. json.encode(rules.Config)) or ""
        local payload = '{"s":' .. state .. ',"epoch":' .. camp.epoch .. ',"me":' .. json.encode(tostring(id)) .. ',"pl":' .. json.encode(peers) .. cfg .. '}'
        local mine = (callerId ~= nil and id == callerId)
        callOwner(id, "Snapshot", payload, mine and json.encode(result or {}) or sharedText)
    end
end

-- positions only, to everyone but the mover (who already knows where it is going)
local function pushPeers(exceptId)
    if not this.Client then return end
    local text = json.encode({ pl = peerList() })
    for id in pairs(players) do if id ~= exceptId then callOwner(id, "Peers", text) end end
end

local function join(p)
    local pl = players[p.id]
    if not pl then
        joined = joined + 1
        pl = { n = joined, x = .44, y = .31, face = 1, carry = false, slot = {} }
        players[p.id] = pl
        this.scriptObject:Log("[FM] player joined " .. tostring(p.id) .. " players=" .. #peerList())
    end
    pl.seen = clock
    return pl
end

function this.OnStart()
    json = require("cjson")
    this.scriptObject:Log("[FM] server start rules=" .. tostring(ready()) .. " shared camp")
end

__SERVER_CALL__(this)
function this.Hello()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local id = p.id
    join(p)
    ensureCamp()
    pushAll({ hello = true }, id, id)
end

-- payload: json { x, y, face, carry } (one string, the same argument type as Command)
---@param payload string
__SERVER_CALL__(this, sg.Type.string)
function this.Move(payload)
    local p = this.callerPlayer
    if not p then return end
    local id = p.id
    -- a player dropped after a long pause comes back with its next call
    local pl = players[id] or join(p)
    local okDecode, m = pcall(json.decode, payload)
    if not okDecode or type(m) ~= "table" then return end
    local x, y, face, carry = m.x, m.y, m.face, m.carry
    pl.seen = clock
    local nx, ny = math.max(0, math.min(1, tonumber(x) or pl.x)), math.max(0, math.min(1, tonumber(y) or pl.y))
    local nf = (tonumber(face) or 1) < 0 and -1 or 1
    local nc = carry == true
    if nx == pl.x and ny == pl.y and nf == pl.face and nc == pl.carry then return end
    pl.x, pl.y, pl.face, pl.carry = nx, ny, nf, nc
    pushPeers(id)
end

-- A shared co-op mini-game (FMClient A.netEvent): the server passes the message on to the friend it names (m.to) and
-- stamps the sender (m.from). A friend who is gone answers "busy" to an invite and "leave" to a touch.
---@param payload string
__SERVER_CALL__(this, sg.Type.string)
function this.Co(payload)
    local p = this.callerPlayer
    if not p then return end
    local from = p.id
    local pl = players[from] or join(p)
    pl.seen = clock
    local okDecode, m = pcall(json.decode, payload)
    if not okDecode or type(m) ~= "table" or m.to == nil then return end
    local target
    for id in pairs(players) do if id ~= from and tostring(id) == tostring(m.to) then target = id; break end end
    if not target then
        if m.ev == "invite" or m.ev == "in" then callOwner(from, "Co", json.encode({ ev = m.ev == "invite" and "busy" or "leave", from = tostring(m.to) })) end
        return
    end
    m.to = nil; m.from = tostring(from)
    callOwner(target, "Co", json.encode(m))
end

-- the player's own open panel goes into the state for the command, and back out of it afterwards
local function slotIn(S, pl) for _, k in ipairs(SLOTS) do S[k] = pl.slot[k] end end
local function slotOut(S, pl) for _, k in ipairs(SLOTS) do pl.slot[k] = S[k]; S[k] = nil end end
local function clearSlots() for _, pl in pairs(players) do pl.slot = {} end end

__SERVER_CALL__(this, sg.Type.string)
function this.Command(payload)
    local p = this.callerPlayer
    if not p or not ready() then return end
    local id = p.id
    local pl = players[id] or join(p)
    if not camp then return end
    pl.seen = clock
    local okDecode, c = pcall(json.decode, payload)
    if not okDecode or type(c) ~= "table" then return end
    if c.action == "Reset" then
        camp.S = rules.New(); camp.epoch = camp.epoch + 1; clearSlots()
        pushAll({ id = c.id, ok = true, say = "새 캠핑장을 시작해요", shared = true }, id)
        return
    end
    -- Cheats (test tools, FMRules C.cheats): keep one copy of the camp and put it back. Guests and work in progress are
    -- not kept. The copy lives only as long as this server session.
    if c.action == "CheatSave" or c.action == "CheatLoad" then
        if not rules.Config.cheats then pushAll({ id = c.id, ok = false }, id); return end
        if c.action == "CheatSave" then
            camp.saved = json.encode(camp.S)
            pushAll({ id = c.id, ok = true, say = "지금 상태를 저장했어요 · 손님과 진행 중인 일은 저장하지 않아요" }, id)
        elseif not camp.saved then
            pushAll({ id = c.id, ok = false, say = "저장한 상태가 없어요" }, id)
        else
            local okLoad, S = pcall(function() return ints(json.decode(camp.saved)) end)
            if not okLoad or type(S) ~= "table" then pushAll({ id = c.id, ok = false, say = "저장한 상태를 읽지 못했어요" }, id); return end
            S.guests = {}; S.rev = (camp.S.rev or 0) + 1
            for _, k in ipairs(SLOTS) do S[k] = nil end
            camp.S = S; camp.epoch = camp.epoch + 1; clearSlots()
            pushAll({ id = c.id, ok = true, say = "저장한 상태를 불러왔어요", shared = true }, id)
        end
        return
    end
    local S = camp.S
    slotIn(S, pl)
    local okRun, ok, say, extra = pcall(rules.Command, S, c)
    slotOut(S, pl)
    if not okRun then
        this.scriptObject:Log("[FM] COMMAND_ERROR " .. tostring(c.action) .. " " .. tostring(ok))
        pushAll({ id = c.id, ok = false }, id)
        return
    end
    local result = { id = c.id, action = c.action, ok = ok == true, say = say }
    if type(extra) == "table" then for k, v in pairs(extra) do result[k] = v end end
    pushAll(result, id)
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    if not rules or not camp then return end
    local dt = math.min(deltaTime or 0, .25)
    clock = clock + dt
    local dropped = false
    for id, pl in pairs(players) do
        if clock - (pl.seen or clock) > DROP then
            players[id] = nil; dropped = true
            this.scriptObject:Log("[FM] player dropped " .. tostring(id))
        end
    end
    if next(players) == nil then return end
    local S = camp.S
    local changed = rules.Tick(S, dt)
    camp.beat = camp.beat + dt
    if changed or dropped or camp.beat >= BEAT then
        local result
        if S.say then result = { say = S.say, shared = true }; S.say = nil end
        pushAll(result)
    end
end

function this.OnDestroy()
    camp = nil; players = {}
end
