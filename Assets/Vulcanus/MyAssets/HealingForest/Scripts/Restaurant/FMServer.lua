-- Camp server (ServerScriptObject FM_Server). Since 2026-11-22 (HealingForest3D, design
-- docs/superpowers/specs/2026-11-22-healingforest3d-design.md 5.5) it keeps ROOMS: one camp per room, and every
-- player is either at the main screen (no room) or in exactly one room.
--   single : a room of the player's own (key "single:<player>"), kept while the server runs ("continue")
--   multi  : a room made by someone, entered with its 4-digit code (friends only); it holds 2
-- (2026-11-28: the former quick and single are one mode, single; the former duo is multi; the old multi is gone.)
-- The server runs FMRules for every command and clock tick of a room that has someone in it (an empty room's time
-- stands still) and sends the room's snapshot to its members only. The client draws, judges its mini-games and
-- reports the marks.
-- A panel someone has open (gathering, cooking, building) belongs to that player: the rules keep one such slot in the
-- state, so the server swaps each player's own slot in before a command and takes it out again afterwards.
-- Network: Client -> CallServer(this.Server, "Hello" | "Command" | "Move" | "Co") ;
--          Server -> CallOwner(this.Client, playerId, "Snapshot" | "Peers" | "Co") for each known player.
-- Command actions handled here, not by the rules: Enter { gm, how = "own" | "create" | "join" | "resume", code },
-- Leave, Reset, CheatSave, CheatLoad. A player at the main screen gets a Snapshot whose payload has "menu" (what can
-- be continued) instead of a state.
-- "Co" carries a shared co-op mini-game panel between two clients of one room; the server only relays it.
-- A player who sends nothing for DROP seconds is dropped (the client sends Move or Hello at least every 2 s); the
-- rooms stay. Not saved between sessions (the prototype has no save either).
---@class FMServer: MetaTables
---@type FMServer: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)
this.Client = __EX_VARIABLE__.clientScript()
this.Rules = __EX_VARIABLE__.serverScript()

local json, rules
-- rooms[key] = { key, gm, code, S, epoch, beat, saved }
local rooms = {}
-- players[id] = { n = join order, room = key or nil, last = { gm = key }, x, y, face, carry, seen, slot = {} }
local players = {}
-- lasts[id] = { gm = room key }: the rooms a player can continue, kept when the player is dropped
local lasts = {}
-- away[id] = { room, slot }: where a dropped player was (the app was in the background), given back when they return
local away = {}
-- LOOKS[id] = "c|hat|body|tool": the cat each player chose (2026-12-01, FMClient A.LOOK), kept while the server runs and
-- saved in the DataStore "hf_look_v1" under "look_<player id>" when the platform allows it (docs: DataStoreService
-- GetDataStore, DataStore GetAsync / SetAsync; in the editor's Test Play the store may answer with an error, then the
-- look lasts for the session only)
local LOOKS = {}
local lookStore = nil
local function validLook(s) return type(s) == "string" and #s < 120 and s:match("^%d[|%w_%-]*$") ~= nil and select(2, s:gsub("|", "")) <= 8 end
local function lookKey(id) return ("look_" .. tostring(id)):gsub("[^%w_%-]", "_"):sub(1, 50) end
local function store()
    if lookStore == nil then
        lookStore = false
        pcall(function() local svc = this.serviceApi.dataStoreService; if svc then lookStore = svc:GetDataStore("hf_look_v1") or false end end)
    end
    return lookStore or nil
end
local function lookField(id) return LOOKS[id] and (',"look":' .. json.encode(LOOKS[id])) or "" end
local joined, epochs = 0, 0
local clock = 0
local BEAT, DROP = 1, 10
local SLOTS = { "gathering", "cooking", "building" }
local CAP = { single = 1, multi = 2 }
local random = math.random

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

local function members(key)
    local n = 0
    for _, p in pairs(players) do if p.room == key then n = n + 1 end end
    return n
end
local function newRoom(key, gm, code, ext)
    epochs = epochs + 1
    local room = { key = key, gm = gm, code = code, S = rules.New(gm, ext), epoch = epochs, beat = 0 }
    rooms[key] = room
    this.scriptObject:Log("[FM] room made " .. key)
    return room
end

local function peerList(key)
    local list = {}
    for id, p in pairs(players) do
        if p.room == key then list[#list + 1] = { id = tostring(id), n = p.n, x = p.x, y = p.y, face = p.face, carry = p.carry, look = LOOKS[id] } end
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

-- The rules' clock and view look at open panels (a shift does not close itself while someone is gathering or cooking),
-- so the members' slots are put into the state for the call and taken out again. Errors stay inside the room.
local function withSlots(room, fn)
    local S = room.S
    for _, k in ipairs(SLOTS) do
        for _, p in pairs(players) do if p.room == room.key and p.slot[k] ~= nil then S[k] = p.slot[k]; break end end
    end
    local ok, a = pcall(fn)
    for _, k in ipairs(SLOTS) do S[k] = nil end
    if not ok and room.err ~= a then room.err = a; this.scriptObject:Log("[FM] ROOM_ERROR " .. room.key .. " " .. tostring(a)) end
    return ok, a
end

-- A snapshot longer than the transport takes in one call (the config with the land of a wide camp) goes in pieces:
-- "Part" calls carry the text, then the Snapshot call names them and the client puts them together again.
local LIMIT, sends = 6000, 0
local function sendSnapshot(id, payload, result)
    if #payload <= LIMIT then callOwner(id, "Snapshot", payload, result); return end
    local parts, i, n = {}, 1, #payload
    while i <= n do
        local j = math.min(n, i + LIMIT - 1)
        -- never cut inside a letter (a UTF-8 continuation byte follows)
        while j < n and j > i and payload:byte(j + 1) >= 128 and payload:byte(j + 1) < 192 do j = j - 1 end
        parts[#parts + 1] = payload:sub(i, j); i = j + 1
    end
    sends = sends + 1
    for k, text in ipairs(parts) do callOwner(id, "Part", sends .. ":" .. k .. ":" .. #parts, text) end
    callOwner(id, "Snapshot", '{"parts":"' .. sends .. '"}', result)
end

-- One snapshot of a room to its members. The player who sent the command (callerId) gets its result (reply id, line
-- to show); the others get only the shared fields of it. cfgFor: the player who also needs the rules' config.
local function pushRoom(room, result, callerId, cfgFor)
    if not this.Client or not room then return end
    room.beat = 0
    local peers = peerList(room.key)
    -- a V2 camp carries what the client cannot work out by itself (FMRules View)
    if rules.View then local okV, ui = withSlots(room, function() return rules.View(room.S) end); room.S.ui = okV and ui or nil end
    local okE, state = pcall(json.encode, room.S)
    if not okE then if room.err ~= state then room.err = state; this.scriptObject:Log("[FM] ROOM_ERROR " .. room.key .. " " .. tostring(state)) end; return end
    local landAll = room.landAll; room.landAll = nil
    local shared = {}
    if result then shared.say = result.shared and result.say or nil; shared.ending = result.ending end
    local sharedText = json.encode(shared)
    local head = '{"s":' .. state .. ',"epoch":' .. room.epoch .. ',"gm":"' .. room.gm .. '"' .. (room.code and (',"code":"' .. room.code .. '"') or "")
    for id, p in pairs(players) do
        if p.room == room.key then
            local cfg = ""
            if landAll and not (cfgFor ~= nil and id == cfgFor) then
                if not room.land then local okL, land = pcall(rules.Props or rules.Land, room.S); room.land = okL and land or {} end
                cfg = ',"land":' .. json.encode(room.land or {})
            end
            if cfgFor ~= nil and id == cfgFor then
                cfg = ',"cfg":' .. json.encode(rules.Config)
                -- what starts on the land (trees, bushes, camp props) is not part of the state: it is sent once, here
                if not room.land then local okL, land = pcall(rules.Props or rules.Land, room.S); room.land = okL and land or {} end
                if room.land and #room.land > 0 then cfg = cfg .. ',"land":' .. json.encode(room.land) end
            end
            local payload = head .. ',"me":' .. json.encode(tostring(id)) .. lookField(id) .. ',"pl":' .. json.encode(peers) .. cfg .. '}'
            local mine = (callerId ~= nil and id == callerId)
            sendSnapshot(id, payload, mine and json.encode(result or {}) or sharedText)
        end
    end
end

-- The main screen of one player: which modes have a room of theirs to continue (and its code).
local function pushMenu(id, result, withCfg)
    local pl = players[id]; if not pl or not this.Client then return end
    local menu = {}
    for gm in pairs(CAP) do
        local room = pl.last[gm] and rooms[pl.last[gm]] or nil
        if room and (CAP[gm] == 1 or members(room.key) < CAP[gm]) then menu[gm] = room.code or true end
    end
    local cfg = withCfg and (',"cfg":' .. json.encode(rules.Config)) or ""
    -- test builds only (the Scene markers FM_Demo_duo / FM_Demo_multi, 2026-11-24): the self-test of a second client
    -- has no friend to tell it the code, so the main screen also lists the code of an open friends' room of each mode
    -- and the join order ("n"; the first player makes the room). The code is then typed on the same number pad.
    local demo = ""
    if rules.Config.cheats then
        local open = {}
        for _, r in pairs(rooms) do
            if r.code and CAP[r.gm] > 1 and not open[r.gm] then local m = members(r.key); if m > 0 and m < CAP[r.gm] then open[r.gm] = r.code end end
        end
        demo = ',"n":' .. tostring(pl.n) .. ',"open":' .. json.encode(open)
    end
    sendSnapshot(id, '{"menu":' .. json.encode(menu) .. ',"me":' .. json.encode(tostring(id)) .. lookField(id) .. demo .. cfg .. '}', json.encode(result or {}))
end

-- positions only, to the rest of the mover's room
local function pushPeers(exceptId, key)
    if not this.Client or not key then return end
    local text = json.encode({ pl = peerList(key) })
    for id, p in pairs(players) do if id ~= exceptId and p.room == key then callOwner(id, "Peers", text) end end
end

local function join(p)
    local pl = players[p.id]
    if not pl then
        joined = joined + 1
        lasts[p.id] = lasts[p.id] or {}
        pl = { n = joined, x = .44, y = .31, face = 1, carry = false, slot = {}, last = lasts[p.id] }
        players[p.id] = pl
        local was = away[p.id]; away[p.id] = nil
        if was and rooms[was.room] and members(was.room) < CAP[rooms[was.room].gm] then pl.room = was.room; pl.slot = was.slot or {} end
        this.scriptObject:Log("[FM] player joined " .. tostring(p.id))
        if LOOKS[p.id] == nil then
            local st, id = store(), p.id
            if st then
                pcall(function()
                    st:GetAsync(lookKey(id), function(code, message, value)
                        if code ~= 1 or not validLook(value) or LOOKS[id] ~= nil then return end
                        LOOKS[id] = value
                        this.scriptObject:Log("[FM] LOOK loaded " .. tostring(id) .. " " .. value)
                        if players[id] and this.Client then
                            callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. lookField(id) .. '}', '{}')
                            pushPeers(id, players[id].room)
                        end
                    end)
                end)
            end
        end
    end
    pl.seen = clock
    return pl
end

function this.OnStart()
    json = require("cjson")
    this.scriptObject:Log("[FM] server start rules=" .. tostring(ready()) .. " rooms")
    -- The camp is drawn by the client only (FMView3D). In the editor's Test Play the server's own copy of HF3D_World stood
    -- under the client's and was drawn too, so a forest piece the client hid for a cut tree still showed (2026-11-23:
    -- "개간 톱을 사용해도 나무가 제거되지 않아"). The rules never read it, so the server's copy is switched off.
    local okW, w = pcall(function() return this.serviceApi.world:Find("HF3D_World", typeof(sg.WorldObject)) end)
    if okW and w then pcall(function() w:SetActive(false) end) end
    this.scriptObject:Log("[FM] server world copy off=" .. tostring(okW and w ~= nil))
end

__SERVER_CALL__(this)
function this.Hello()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local id = p.id
    local pl = join(p)
    local room = pl.room and rooms[pl.room] or nil
    if room then pushRoom(room, { hello = true }, id, id) else pl.room = nil; pushMenu(id, { hello = true }, true) end
end

-- payload: "c|hat|body|tool" (FMClient A.lookStr): the player's cat; kept, saved, shown to the rest of the room
__SERVER_CALL__(this, sg.Type.string)
function this.Look(payload)
    local p = this.callerPlayer
    if not p or not validLook(payload) then return end
    local id = p.id
    local pl = players[id] or join(p)
    pl.seen = clock
    if LOOKS[id] == payload then return end
    LOOKS[id] = payload
    local st = store()
    if st then pcall(function() st:SetAsync(lookKey(id), payload, function(code, message) if code ~= 1 then this.scriptObject:Log("[FM] look not saved " .. tostring(code) .. " " .. tostring(message)) end end) end) end
    if pl.room then pushPeers(nil, pl.room) end
end

-- payload: json { x, y, face, carry } (one string, the same argument type as Command)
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
    -- the wide land of the single / multi camp runs from x -1 to 1 and y 0 to 1.8
    local nx, ny = math.max(-1, math.min(1, tonumber(x) or pl.x)), math.max(0, math.min(1.8, tonumber(y) or pl.y))
    local nf = (tonumber(face) or 1) < 0 and -1 or 1
    local nc = carry == true
    if nx == pl.x and ny == pl.y and nf == pl.face and nc == pl.carry then return end
    pl.x, pl.y, pl.face, pl.carry = nx, ny, nf, nc
    -- a returning player whose seat is gone still thinks it is in the camp: it is shown the main screen
    if not pl.room then if ready() then pushMenu(id, { say = "자리를 비운 사이 방에서 나왔어요" }, true) end; return end
    pushPeers(id, pl.room)
end

-- A shared co-op mini-game (FMClient A.netEvent): the server passes the message on to the friend it names (m.to), who
-- must be in the same room, and stamps the sender (m.from). A friend who is gone answers "busy" to an invite and
-- "leave" to a touch.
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
    for id, q in pairs(players) do if id ~= from and q.room ~= nil and q.room == pl.room and tostring(id) == tostring(m.to) then target = id; break end end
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
local function clearSlots(key) for _, pl in pairs(players) do if pl.room == key then pl.slot = {} end end end

-- Enter a room from the main screen. Returns ok, line to show.
local function enter(id, pl, c)
    local gm = c.gm
    if type(gm) ~= "string" or not CAP[gm] then return false, "모르는 모드예요" end
    local how = c.how
    local room
    if CAP[gm] == 1 then
        local key = gm .. ":" .. tostring(id)
        -- test builds only (c.ext, sent by the test Scenes): a new camp that starts as the expansion
        room = rooms[key] or newRoom(key, gm, nil, (c.ext == true and rules.Config.cheats) and true or false)
    elseif how == "auto" and rules.Config.cheats then
        -- test builds only (the Scene markers FM_Demo_duo / FM_Demo_multi): the first open room of the mode, or a new one
        for _, r in pairs(rooms) do if r.gm == gm and members(r.key) < CAP[gm] then room = r; break end end
        if not room then local code = tostring(random(1000, 9999)); room = newRoom(gm .. ":" .. code, gm, code) end
    elseif how == "create" then
        local code
        for _ = 1, 50 do
            code = tostring(random(1000, 9999))
            if not rooms[gm .. ":" .. code] then break end
            code = nil
        end
        if not code then return false, "방을 만들지 못했어요 · 다시 눌러 주세요" end
        local old = pl.last[gm]
        if old and rooms[old] and members(old) == 0 then rooms[old] = nil end
        room = newRoom(gm .. ":" .. code, gm, code)
    else
        local key = how == "resume" and pl.last[gm] or (gm .. ":" .. tostring(c.code or ""))
        room = key and rooms[key] or nil
        -- rooms live on this server only: a friend on another server of the game cannot see the code (the platform
        -- decides which server a player lands on; Bubblyz "함께하기" groups are the documented way to play together)
        if not room or room.gm ~= gm then return false, "이 서버에 그 코드의 방이 없어요 · 코드와 모드를 확인해 주세요" end
        if members(room.key) >= CAP[gm] then return false, "방이 가득 찼어요" end
    end
    pl.room = room.key; pl.last[gm] = room.key; pl.slot = {}
    pl.x, pl.y, pl.face, pl.carry = .44, .31, 1, false
    if room.code then this.scriptObject:Log("[FM] room entered " .. room.key .. " by " .. tostring(id) .. " how=" .. tostring(how) .. " members=" .. members(room.key)) end
    return true, nil, room
end

__SERVER_CALL__(this, sg.Type.string)
function this.Command(payload)
    local p = this.callerPlayer
    if not p or not ready() then return end
    local id = p.id
    local pl = players[id] or join(p)
    pl.seen = clock
    local okDecode, c = pcall(json.decode, payload)
    if not okDecode or type(c) ~= "table" then return end
    -- cjson reads every number as a float: whole values become integers again (ids are used as text keys by the rules)
    ints(c)
    if c.action == "Enter" then
        if pl.room then return end
        local ok, say, room = enter(id, pl, c)
        if not ok then pushMenu(id, { id = c.id, ok = false, say = say }); return end
        pushRoom(room, { id = c.id, ok = true, entered = true }, id, id)
        return
    end
    local room = pl.room and rooms[pl.room] or nil
    if not room then pl.room = nil; pushMenu(id, { id = c.id, ok = false }); return end
    if c.action == "Leave" then
        pl.room = nil; pl.slot = {}
        pushMenu(id, { id = c.id, ok = true, left = true })
        pushRoom(room)
        return
    end
    if c.action == "Reset" then
        -- starting the camp over is a test tool of the cheat window only: refused where cheats are off
        if not rules.Config.cheats then pushRoom(room, { id = c.id, ok = false }, id); return end
        epochs = epochs + 1
        room.S = rules.New(room.gm); room.epoch = epochs; clearSlots(room.key)
        room.land = nil; room.landAll = true
        pushRoom(room, { id = c.id, ok = true, say = "새 캠핑장을 시작해요", shared = true }, id, id)
        return
    end
    -- Cheats (test tools, FMRules C.cheats): keep one copy of the camp and put it back. Guests and work in progress are
    -- not kept. The copy lives only as long as this server session.
    if c.action == "CheatSave" or c.action == "CheatLoad" then
        if not rules.Config.cheats then pushRoom(room, { id = c.id, ok = false }, id); return end
        if c.action == "CheatSave" then
            room.saved = json.encode(room.S)
            pushRoom(room, { id = c.id, ok = true, say = "지금 상태를 저장했어요 · 손님과 진행 중인 일은 저장하지 않아요" }, id)
        elseif not room.saved then
            pushRoom(room, { id = c.id, ok = false, say = "저장한 상태가 없어요" }, id)
        else
            local okLoad, S = pcall(function() return ints(json.decode(room.saved)) end)
            if not okLoad or type(S) ~= "table" then pushRoom(room, { id = c.id, ok = false, say = "저장한 상태를 읽지 못했어요" }, id); return end
            S.guests = {}; S.rev = (room.S.rev or 0) + 1
            for _, k in ipairs(SLOTS) do S[k] = nil end
            epochs = epochs + 1
            room.S = S; room.epoch = epochs; clearSlots(room.key)
            room.land = nil; room.landAll = true
            pushRoom(room, { id = c.id, ok = true, say = "저장한 상태를 불러왔어요", shared = true }, id, id)
        end
        return
    end
    local S = room.S
    -- may this stand here? (the placement ghost asks; nothing changes)
    if c.action == "Probe" then
        local why = nil
        if rules.WhyNot then local okW, w = pcall(rules.WhyNot, S, c.type, tonumber(c.x) or 0, tonumber(c.y) or 0, c.skip); if okW then why = w else why = "" end end
        callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. '}', json.encode({ id = c.id, ok = why == nil, say = why }))
        return
    end
    -- where can a new thing of this type stand? The free place nearest to x, y on the grid (dx, dy), else the first free
    -- place on the whole land, else none (the prototype's freeNear; nothing changes)
    if c.action == "Free" then
        local x0, y0, dx, dy = tonumber(c.x) or .5, tonumber(c.y) or .6, tonumber(c.dx) or .025, tonumber(c.dy) or .044
        -- on the grid, as the thing will stand (a place found off the grid could be refused once snapped)
        x0, y0 = math.floor(x0 / dx + .5) * dx, math.floor(y0 / dy + .5) * dy
        local function free(x, y) if not rules.WhyNot then return false end; local okW, w = pcall(rules.WhyNot, S, c.type, x, y, nil); return okW and w == nil end
        local bx, by, bd = nil, nil, 9
        for i = -14, 14 do for j = -10, 10 do
            local x, y, d = x0 + i * dx, y0 + j * dy, math.sqrt(i * i + (j * 1.3) ^ 2)
            if d < bd and free(x, y) then bx, by, bd = x, y, d end
        end end
        if not bx then
            -- the whole grass land (FMRules V.bounds: x -1.07..0.88, y -0.09..1.84)
            local x = -1.05
            while x < .885 and not bx do
                local y = math.floor(-.08 / dy + .5) * dy
                while y < 1.84 and not bx do if free(x, y) then bx, by = x, y end; y = y + dy end
                x = x + dx
            end
        end
        callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. '}', json.encode({ id = c.id, ok = bx ~= nil, none = bx == nil, x = bx, y = by }))
        return
    end
    -- c.id is the client's request number (the reply carries it back). What the command itself names by "id" (a
    -- blueprint, a placed thing, a tree) travels as c.ref and is handed to the rules as c.id.
    local seq = c.id
    c.id = c.ref; c.ref = nil
    slotIn(S, pl)
    local okRun, ok, say, extra = pcall(rules.Command, S, c)
    slotOut(S, pl)
    if not okRun then
        this.scriptObject:Log("[FM] COMMAND_ERROR " .. tostring(c.action) .. " " .. tostring(ok))
        pushRoom(room, { id = seq, ok = false }, id)
        return
    end
    local result = { id = seq, action = c.action, ok = ok == true, say = say }
    -- Single's expansion: the camp now stands on the wide land, which every member is sent again
    -- (also when a cheat widened it: the rules say so with extra.expanded)
    if ok == true and (c.action == "Expand" or (type(extra) == "table" and extra.expanded)) then room.land = nil; room.landAll = true end
    if type(extra) == "table" then for k, v in pairs(extra) do result[k] = v end end
    pushRoom(room, result, id)
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    if not rules then return end
    local dt = math.min(deltaTime or 0, .25)
    clock = clock + dt
    local touched = {}
    for id, pl in pairs(players) do
        if clock - (pl.seen or clock) > DROP then
            if pl.room then touched[pl.room] = true; away[id] = { room = pl.room, slot = pl.slot } end
            players[id] = nil
            this.scriptObject:Log("[FM] player dropped " .. tostring(id))
        end
    end
    local busy = {}
    for _, pl in pairs(players) do if pl.room then busy[pl.room] = true end end
    for key in pairs(busy) do
        local room = rooms[key]
        if room then
            local S = room.S
            local okT, changed = withSlots(room, function() return rules.Tick(S, dt) end)
            if not okT then changed = false end
            room.beat = room.beat + dt
            if changed or touched[key] or room.beat >= BEAT then
                local result
                if S.say then result = { say = S.say, shared = true }; S.say = nil end
                pushRoom(room, result)
            end
        end
    end
end

function this.OnDestroy()
    rooms = {}; players = {}; lasts = {}; away = {}
end
