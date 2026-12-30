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
-- rooms stay.
-- 2026-12-02 (main screen 새 게임 · 이어하기 · 같이하기): every player has ONE saved camp (CAMPS, DataStore "hf_camp_v1").
--   Enter { gm = "single", how = "new", sure }  : a new camp in place of the saved one. With a saved camp and no "sure" the
--                                                 reply is { ok = false, need = "confirm" } (the client asks first).
--   Enter { gm = "single", how = "continue" }   : the saved camp. Without one: { ok = false, need = "none" }.
--   Enter { gm = "multi", how = "create" }      : a room of two on the maker's saved camp (a new camp when there is none).
--   Enter { gm = "multi", how = "join", code }  : a friend's room. The camp is the owner's: only the owner's is saved.
-- A room made this way has an owner. It is saved when the owner leaves, every SAVE_EVERY seconds while it changes and when
-- the owner is dropped. When the owner leaves, the friend is sent to the main screen too ({ closed = true }) and the room
-- is gone; a dropped owner (app in the background) is waited for HOST_WAIT seconds.
-- The test Scenes (c.demo, test builds) keep the old rooms that are never saved, so a bot cannot write over a real camp.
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
-- saved in the DataStore "hf_look_v1" under "look_<account>" (2026-12-02: the account, Player.userId; it was the
-- connection id, which is not the same player in the next session) and, since 2026-12-02, inside the owner's saved camp
-- too (its field "look": "저장되는 데이터에 커스터마이징한 캐릭터가 같이 저장"). A player with no cat here and none saved is
-- asked to make one before a room of two (Enter replies { need = "look" }). (docs: DataStoreService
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
-- CAMPS[uid] = { state = "loading" | "ok" | "none" | "err", text, day, star, slot, wait = { fn }, asked, writing, again,
--   and since 2026-12-30 what "which server a camp is open on" below describes }
-- uid: the account (Player.userId), the same in every session; players and rooms are keyed by the connection (Player.id)
local CAMPS = {}
local campStore = nil
local SAVE_EVERY, HOST_WAIT, LOAD_WAIT, WRITE_WAIT, CHUNK = 45, 30, 8, 20, 6000
local closeRoom, pushMenu, loadCamp
local rec = {}   -- (what belongs to the player, further down)
-- ---- who may cheat (2026-12-02, user: "실제 게임에서도 치트를 쓰고 싶긴 한데, 일반 사용자한텐 노출되게 하고 싶지 않아") ----
-- The cheat window and the test ways in (c.demo, c.ext, "auto") are for making the game. In the Creator Editor everyone
-- has them (docs: PlatformService.isEditor, the running process). In the real game only the accounts listed here
-- (Player.userId as text) have them: their snapshots carry "adm": true, which shows the 치트 button on that client, and
-- the server refuses every cheat command of anyone else, whatever their client sends.
-- The list is the project's DataTable "CheatUsers" (설정 → 데이터테이블; Gameplay/Tables/CheatUsers.csv, 2026-12-02
-- user: "치트가 허용되는 계정에 대해 테이블로 빼줘"): one row per account, its ID the account number; Name and Note are
-- for people. To let one more person cheat in the real game, add a row there. Read once the service gives the sheet
-- (docs: DataTableService.GetSheet -> found, sheet; DataTableSheet.GetIdList); a table that cannot be read lists nobody.
local CHEAT_USERS, cheatTries = nil, 0
local function cheatUsers()
    if CHEAT_USERS then return CHEAT_USERS end
    local list, n, read = {}, 0, false
    local okT, why = pcall(function()
        local svc = this.serviceApi.dataTableService
        if not svc then return end
        local found, sheet = svc:GetSheet("CheatUsers")
        if not found or not sheet then return end
        for _, rowId in ipairs(sheet:GetIdList()) do
            local uid = tostring(rowId):gsub("%s", "")
            if uid ~= "" then list[uid] = true; n = n + 1 end
        end
        read = true
    end)
    cheatTries = cheatTries + 1
    if read then CHEAT_USERS = list; this.scriptObject:Log("[FM] cheats: table CheatUsers accounts=" .. n); return list end
    -- not there (yet): asked again a few times, then nobody is listed for this run
    if cheatTries >= 20 then CHEAT_USERS = {}; this.scriptObject:Log("[FM] cheats: table CheatUsers not read " .. tostring(okT and "no sheet" or why)) end
    return list
end
local editorRun = nil
local function inEditor()
    if editorRun == nil then
        local ok, v = pcall(function() local pf = this.serviceApi.platformService; return pf and pf.isEditor end)
        if ok and v ~= nil then editorRun = v == true; this.scriptObject:Log("[FM] cheats: editor=" .. tostring(editorRun)) end
    end
    return editorRun == true
end
local function listed(pl) return pl ~= nil and pl.uid ~= nil and cheatUsers()[pl.uid] == true end
-- 2026-12-21 (user: "치트가 계정이 허용된 사람만 보이게 하거나 아니면 전부 안보이게 하거나 아니면 전부 보이게 하거나. csv로
-- 조절할 수 있게"): who gets the cheat window is the On value of the row "Cheat" in the DataTable Features
-- (Gameplay/Tables/Features.csv): 0 = nobody (the Creator Editor neither), 1 = the CheatUsers accounts (and the Creator
-- Editor), 2 = everyone. A table or a row that cannot be read counts as 1.
local CHEAT_MODE, modeTries = nil, 0
local function cheatMode()
    if CHEAT_MODE then return CHEAT_MODE end
    local mode = nil
    pcall(function()
        local svc = this.serviceApi.dataTableService
        if not svc then return end
        local found, sheet = svc:GetSheet("Features")
        if not found or not sheet then return end
        mode = 1
        local okR, rec = sheet:GetRecord("Cheat")
        if not okR or not rec then return end
        local v = tostring(rec.On):gsub("%s", ""):lower()
        if v == "0" or v == "false" or v == "off" then mode = 0
        elseif v == "2" or v == "all" then mode = 2 end
    end)
    modeTries = modeTries + 1
    if mode == nil and modeTries < 20 then return 1 end
    CHEAT_MODE = mode or 1
    this.scriptObject:Log("[FM] cheats: Features Cheat mode=" .. CHEAT_MODE)
    return CHEAT_MODE
end
-- the cheat window's commands and the 치트 button ("adm" in the snapshot): by the mode above
local function mayCheat(pl)
    if rules == nil or rules.Config.cheats ~= true or pl == nil then return false end
    local m = cheatMode()
    return m == 2 or (m == 1 and (listed(pl) or inEditor()))
end
local function admField(pl)
    if rules == nil or rules.Config.cheats ~= true or pl == nil then return "" end
    local m = cheatMode()
    return (m == 2 or (m == 1 and listed(pl))) and ',"adm":true' or ""
end
-- the test ways in of the test Scenes (c.demo, c.ext, "auto", other rooms' codes): only the CheatUsers accounts and the
-- Creator Editor, whatever the mode, so 2 = everyone never shows strangers' room codes
local function mayTest(pl) return rules ~= nil and rules.Config.cheats == true and pl ~= nil and (listed(pl) or inEditor()) end
local joined, epochs = 0, 0
-- ---- the gem shop (2026-12-02, user: "고양이 옷이나 캠핑장 장식을 해당 Product로"): ZammySmith In-Game Products of type Pass ----
-- The table "Products" (Gameplay/Tables/Products.csv) names them: ID = what it is in the game (a wearable of FMClient
-- A.LOOK or a decoration with gem = true of FMRules), ProductId = the platform's number ("-" while not registered).
-- What a player owns is the platform's purchase history, nothing of ours is saved: OWN[connection id][key] = true / false,
-- nil while not known (docs: InGameProductsService RegisterPurchasedCallback, GetPurchaseHistory; the history may never
-- answer, so an unanswered request is not sent again). shop.ask[id][key] = "wait", or the time of a failed answer.
local shop = { own = {}, ask = {}, tries = 0, RETRY = 30 }
local clock = 0
local pushShop, saveRoom
function shop.list()
    if shop.rows then return shop.rows end
    local rows, n, read = {}, 0, false
    pcall(function()
        local found, sheet = this.serviceApi.dataTableService:GetSheet("Products")
        if not found or not sheet then return end
        for _, rowId in ipairs(sheet:GetIdList() or {}) do
            local okR, rec = sheet:GetRecord(rowId)
            local key = tostring(rowId):gsub("%s", "")
            if okR and rec and key ~= "" then
                local pid = tostring(rec.ProductId or ""):gsub("%s", "")
                if pid == "-" then pid = "" end
                rows[key] = { pid = pid, kind = tostring(rec.Kind or ""), name = tostring(rec.Name or key) }; n = n + 1
                if pid ~= "" then rows[key].on = true end
            end
        end
        read = true
    end)
    shop.tries = shop.tries + 1
    if read or shop.tries >= 20 then
        shop.rows = rows
        this.scriptObject:Log("[FM] shop: products " .. n .. (read and "" or " (table not read)"))
    end
    return rows
end
function shop.has(id, key) return shop.own[id] ~= nil and shop.own[id][key] == true end
-- ask the platform what this player has bought (fresh: ask again for what was not bought before)
function shop.check(id, fresh)
    local svc; pcall(function() svc = this.serviceApi.inGameProductsService end)
    if not svc then return end
    local own, ask = shop.own[id] or {}, shop.ask[id] or {}
    shop.own[id] = own; shop.ask[id] = ask
    for key, o in pairs(shop.list()) do
        local a = ask[key]
        if o.on and own[key] ~= true and a ~= "wait" and (own[key] == nil or fresh) and (type(a) ~= "number" or clock - a > shop.RETRY) then
            ask[key] = "wait"
            local okC, why = pcall(function()
                svc:GetPurchaseHistory(id, o.pid, function(code, message, playerId, history)
                    if shop.ask[id] ~= ask then return end
                    if code ~= 1 or history == nil then
                        ask[key] = clock
                        this.scriptObject:Log("[FM] shop: history " .. key .. " " .. tostring(code) .. " " .. tostring(message)); return
                    end
                    ask[key] = nil
                    if own[key] == true then return end
                    own[key] = history.purchased == true
                    if own[key] then pushShop(id) end
                end)
            end)
            if not okC then ask[key] = clock; this.scriptObject:Log("[FM] shop: history " .. key .. " " .. tostring(why)) end
        end
    end
end
-- a purchase the platform reports (a Pass: having it twice is having it once)
function shop.bought(code, message, playerId, productId)
    this.scriptObject:Log("[FM] shop: purchase code=" .. tostring(code) .. " player=" .. tostring(playerId) .. " product=" .. tostring(productId) .. " " .. tostring(message))
    if code ~= 1 then return end
    for key, o in pairs(shop.list()) do
        if o.on and o.pid == tostring(productId) then
            shop.own[playerId] = shop.own[playerId] or {}
            shop.own[playerId][key] = true
            pushShop(playerId)
        end
    end
end
-- the shop for one client: every product, and what this player has
function shop.field(id)
    local l = {}
    for key, o in pairs(shop.list()) do l[key] = { pid = o.pid, kind = o.kind, name = o.name, own = shop.has(id, key) } end
    return next(l) and (',"shop":' .. json.encode(l)) or ""
end
-- a look without the shop's wearables this player is known not to have (not known yet: left as it is)
function shop.look(id, s)
    local own, rows = shop.own[id] or {}, shop.list()
    return (s:gsub("[^|]+", function(part)
        local o = rows[part]
        if o and (own[part] == false or (not o.on and own[part] ~= true)) then return "-" end
    end))
end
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

-- ---- balance tables (2026-12-02, user: "게임의 밸런스 전체를 테이블로 제어할 수 있도록 ... 종류에 따라 나뉘는게") ----
-- The numbers of the game are the project's DataTables (설정 → 데이터테이블; Gameplay/Tables/<name>.csv), one per kind.
-- They are read once, when the rules are made, and handed to FMRules.Create as plain Lua tables (what each table and
-- column is: FMRules, "balance tables"). The rules keep their own numbers for whatever is not there, so a table that
-- cannot be read changes nothing; the log line "[FM] tables:" says which were read and which values were refused.
-- The numbers reach the clients with the rest of Config. A changed CSV counts from the next start of the server
-- (docs: DataTableService.GetSheet -> found, sheet; DataTableSheet.GetIdList, GetRecord -> ok, row; the sheet is cached
-- while the game runs).
local BALANCE = { names = { "Recipes", "Stars", "Gathering", "Tools", "Buildings", "Decor", "Peddler", "General", "Minigame" }, tries = 0 }
local function readTables()
    local svc
    pcall(function() svc = this.serviceApi.dataTableService end)
    if not svc then return nil end
    local out, got, miss = {}, {}, {}
    for _, name in ipairs(BALANCE.names) do
        local rows, n = {}, 0
        pcall(function()
            local found, sheet = svc:GetSheet(name)
            if not found or not sheet then return end
            for _, rowId in ipairs(sheet:GetIdList() or {}) do
                local okR, rec = sheet:GetRecord(rowId)
                local id = tostring(rowId):gsub("%s", "")
                if okR and type(rec) == "table" and id ~= "" then
                    -- the sheet's own row is cached and shared: the rules get a copy
                    local row = {}
                    for k, v in pairs(rec) do row[k] = v end
                    rows[id] = row; n = n + 1
                end
            end
        end)
        if n > 0 then out[name] = { rows = rows }; got[#got + 1] = name .. "=" .. n else miss[#miss + 1] = name end
    end
    return out, got, miss
end

local function ready()
    if rules then return true end
    local lua = this.Rules and this.Rules:GetLua()
    if not lua or not lua.Create then return false end
    -- the table service may not be there in the first moments: asked again a few times, then the rules' own numbers
    local tabs, got, miss = readTables()
    if tabs == nil and BALANCE.tries < 20 then BALANCE.tries = BALANCE.tries + 1; return false end
    rules = lua.Create(nil, tabs)
    this.scriptObject:Log("[FM] tables: read " .. (got and #got > 0 and table.concat(got, " ") or "none")
        .. ((miss and #miss > 0) and (" | not read (default numbers): " .. table.concat(miss, " ")) or "")
        .. ((rules.TableNotes and #rules.TableNotes > 0) and (" | refused: " .. table.concat(rules.TableNotes, ", ")) or ""))
    return true
end

local function members(key)
    local n = 0
    for _, p in pairs(players) do if p.room == key then n = n + 1 end end
    return n
end
local function newRoom(key, gm, code, ext, S)
    epochs = epochs + 1
    local room = { key = key, gm = gm, code = code, S = S or rules.New(gm, ext), epoch = epochs, beat = 0 }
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

-- ---- the saved camps ----
local function uidOf(p)
    local uid
    pcall(function() uid = p.userId end)
    if uid == nil or tostring(uid) == "" or tostring(uid) == "0" then uid = p.id end
    return (tostring(uid):gsub("[^%w_%-]", "_"):sub(1, 30))
end
local function campKeys(uid, slot, i) if slot == nil then return "c_" .. uid end; return "c_" .. uid .. "_" .. slot .. "_" .. i end
local function cstore()
    if campStore == nil then
        campStore = false
        pcall(function() local svc = this.serviceApi.dataStoreService; if svc then campStore = svc:GetDataStore("hf_camp_v1") or false end end)
    end
    return campStore or nil
end
-- (CRProfileGateway, runtime-observed 2026-10: these two codes are the store's "no such key")
local function absent(code) return tonumber(code) == 110703 or tonumber(code) == 110704 end
local function campDone(uid, entry, state)
    if entry.state ~= "loading" then return end
    entry.state = state
    local wait = entry.wait or {}; entry.wait = nil
    this.scriptObject:Log("[FM] CAMP load " .. uid .. " " .. state .. (entry.text and (" bytes=" .. #entry.text .. " day=" .. tostring(entry.day)) or "") .. (entry.why and (" why=" .. tostring(entry.why)) or ""))
    for _, fn in ipairs(wait) do local ok, why = pcall(fn, entry); if not ok then this.scriptObject:Log("[FM] CAMP_ERROR " .. tostring(why)) end end
end
local function campText(entry, text)
    entry.text = text
    local okD, T = pcall(json.decode, text)
    if okD and type(T) == "table" then
        entry.day = math.floor(tonumber(T.day) or 1); entry.star = math.floor(tonumber(T.star) or 1)
        entry.look = validLook(T.look) and T.look or nil
    end
end
-- the cat saved with the player's camp is the player's cat when none is known here yet
local function adoptLook(id, entry)
    if LOOKS[id] == nil and entry and entry.state == "ok" and entry.look then
        LOOKS[id] = entry.look
        this.scriptObject:Log("[FM] LOOK from the saved camp " .. tostring(id) .. " " .. entry.look)
    end
end
-- ---- which server a camp is open on (2026-12-30: a player went on with the camp on another server, came back to this one
-- and got the older camp still kept here, which was then written over the newer one) ----
-- The key "o_<uid>" holds the claim of the server the camp was opened on last. Opening a camp puts a claim of its own there
-- before the first write, and every write first looks whether the claim is still its own. When it is not, the camp goes on
-- somewhere else: nothing is written from here any more (lostCamp). A camp kept from an earlier visit (entry.check) is used
-- again only while the claim is its own or the one it was read with; otherwise it is read anew.
-- (docs: DataStore GetAsync answers from its own cache for about 4 seconds; there is no conditional write, so this is a
-- check before the write and not a lock.)
-- entry.seen: the claim there was when the camp was read ("" = none, nil = not known); entry.claim, claimed: our own.
-- entry.unsaved: the text is not in the store yet; fails, retryAt: failed writes in a row and when the next try is.
local RETRY = { 5, 10, 20, 30 }
local function claimKey(uid) return "o_" .. uid end
-- fn(value) with the claim in the store ("" = none), or fn(nil, why)
local function readClaim(st, uid, fn)
    local okCall, why = pcall(function()
        st:GetAsync(claimKey(uid), function(code, message, value)
            if absent(code) then fn("")
            elseif code == 1 then fn(tostring(value or ""))
            else fn(nil, tostring(code) .. " " .. tostring(message)) end
        end)
    end)
    if not okCall then fn(nil, tostring(why)) end
end
-- is the camp kept here still the newest one? (entry.checks: who waits for the answer)
local function checkCamp(uid, entry, fn)
    if entry.checks then entry.checks[#entry.checks + 1] = fn; return end
    entry.checks = { fn }; entry.asked = clock
    local function done(keep)
        local list = entry.checks
        if not list then return end
        entry.checks = nil; entry.checkDone = nil; entry.check = nil
        if not keep and CAMPS[uid] == entry then
            this.scriptObject:Log("[FM] CAMP opened elsewhere since, read again " .. uid)
            entry.over = true; CAMPS[uid] = nil
        end
        for _, f in ipairs(list) do loadCamp(uid, f) end
    end
    entry.checkDone = done
    local st = cstore()
    if not st then done(true); return end
    -- (no answer or an error: the kept camp is used; its writes still look at the claim, so nothing newer is lost)
    readClaim(st, uid, function(v)
        if entry.checkDone ~= done then return end
        done(v == nil or v == "" or v == entry.claim or v == entry.seen)
    end)
end
-- fn(entry) once the player's saved camp is known (at once when it already is)
function loadCamp(uid, fn)
    local entry = CAMPS[uid]
    if entry and (entry.state == "ok" or entry.state == "none") then
        if entry.check then checkCamp(uid, entry, fn) else fn(entry) end
        return
    end
    if entry and entry.state == "loading" then entry.wait[#entry.wait + 1] = fn; return end
    entry = entry or {}; CAMPS[uid] = entry
    entry.state = "loading"; entry.wait = { fn }; entry.asked = clock; entry.why = nil; entry.seen = nil
    local st = cstore()
    if not st then entry.why = "no store"; campDone(uid, entry, "err"); return end
    local token = {}; entry.token = token
    local function read()
        st:GetAsync(campKeys(uid), function(code, message, value)
            if entry.token ~= token or entry.state ~= "loading" or entry.head then return end
            if absent(code) then campDone(uid, entry, "none"); return end
            local h = code == 1 and rules.SaveHead(value) or nil
            if not h then entry.why = "head " .. tostring(code) .. " " .. tostring(message); campDone(uid, entry, "err"); return end
            entry.head = h
            local parts, got = {}, 0
            for i = 1, h.n do
                st:GetAsync(campKeys(uid, h.slot, i), function(c2, m2, v2)
                    if entry.token ~= token or entry.state ~= "loading" or parts[i] ~= nil then return end
                    if c2 ~= 1 or type(v2) ~= "string" then entry.head = nil; entry.why = "piece " .. i .. " " .. tostring(c2) .. " " .. tostring(m2); campDone(uid, entry, "err"); return end
                    parts[i] = v2; got = got + 1
                    if got < h.n then return end
                    entry.head = nil
                    local text = rules.SaveJoin(h, parts)
                    if not text then entry.why = "pieces do not match the head"; campDone(uid, entry, "err"); return end
                    entry.slot = h.slot; campText(entry, text); campDone(uid, entry, "ok")
                end)
            end
        end)
    end
    readClaim(st, uid, function(v, why)
        if entry.token ~= token or entry.state ~= "loading" or entry.seen then return end
        if v == nil then entry.why = "claim " .. why; campDone(uid, entry, "err"); return end
        entry.seen = v
        local okCall, whyC = pcall(read)
        if not okCall then entry.why = tostring(whyC); campDone(uid, entry, "err") end
    end)
end
-- the main screen of this account shows whether its camp could be written (a room's snapshot carries it every second)
local function tellSave(uid) for id, pl in pairs(players) do if pl.uid == uid and not pl.room then pushMenu(id) end end end
-- the camp was opened somewhere else: what is kept here is over, and so is a room still open on it (never written)
local function lostCamp(uid, entry)
    entry.over = true; entry.unsaved = nil; entry.writing = nil; entry.wtoken = nil
    if CAMPS[uid] == entry then CAMPS[uid] = nil end
    this.scriptObject:Log("[FM] CAMP goes on elsewhere, not written " .. uid)
    for _, room in pairs(rooms) do
        if room.uid == uid and not room.nosave then
            room.nosave = true
            closeRoom(room, "opened elsewhere", "이 캠핑장을 다른 곳에서 열어서 메인 화면으로 돌아왔어요", true)
        end
    end
    tellSave(uid)
end
-- the pieces go to a slot not in use, then the head names that slot: a write that stops half-way leaves the old camp.
-- A failed write is tried again after RETRY seconds for as long as this server runs, also after the player has left.
local function writeCamp(uid, entry)
    if not entry.text or entry.over then return end
    if entry.writing then entry.again = true; return end
    entry.writing = clock; entry.again = nil
    local token = {}; entry.wtoken = token
    local text, slot = entry.text, (entry.slot == 0) and 1 or 0
    -- a write that never answered may still arrive: its slot is left alone
    local hung = entry.hung or {}
    if hung[slot] then for k = 0, 3 do if k ~= entry.slot and not hung[k] then slot = k; break end end end
    entry.wslot = slot
    local function live() return entry.wtoken == token and not entry.over end
    local function fail(what, code, message)
        if not live() then return end
        entry.wtoken = nil; entry.writing = nil; entry.writeFail = nil
        entry.fails = (entry.fails or 0) + 1
        entry.retryAt = clock + RETRY[math.min(entry.fails, #RETRY)]
        this.scriptObject:Log("[FM] CAMP save FAILED " .. uid .. " " .. what .. " " .. tostring(code) .. " " .. tostring(message) .. " try=" .. entry.fails)
        if entry.fails == 1 then tellSave(uid) end
    end
    entry.writeFail = fail
    local st = cstore()
    if not st then fail("store", "", "no store"); return end
    -- one call to the store whose answer counts only while this write is the one going on
    local function set(key, value, what, fn)
        local okCall, why = pcall(function()
            st:SetAsync(key, value, function(code, message, got)
                if not live() then return end
                if code ~= 1 or got ~= value then fail(what, code, message); return end
                fn()
            end)
        end)
        if not okCall then fail(what, "call", why) end
    end
    local function pieces()
        local head, parts = rules.SavePack(text, slot, CHUNK)
        local left = #parts
        for i, part in ipairs(parts) do
            set(campKeys(uid, slot, i), part, "piece " .. i, function()
                left = left - 1
                if left > 0 then return end
                set(campKeys(uid), head, "head", function()
                    local failed = (entry.fails or 0) > 0
                    entry.slot = slot; entry.writing = nil; entry.wtoken = nil; entry.writeFail = nil; entry.fails = 0; entry.retryAt = nil
                    this.scriptObject:Log("[FM] CAMP saved " .. uid .. " bytes=" .. #text .. " pieces=" .. #parts .. " slot=" .. slot)
                    if entry.text == text then entry.unsaved = nil end
                    if failed then tellSave(uid) end
                    if entry.again or entry.unsaved then writeCamp(uid, entry) end
                end)
            end)
        end
    end
    readClaim(st, uid, function(v, why)
        if not live() then return end
        if v == nil then fail("claim", "", why); return end
        if entry.claim and v == entry.claim then entry.claimed = true; pieces(); return end
        -- (every claim is new, so the one from before ours can only be the store's 4 second cache)
        if entry.claimed and v ~= "" and v == entry.seen then pieces(); return end
        -- not ours yet: taken only when nobody else has taken it since the camp was read
        if entry.claimed and v ~= "" or not entry.claimed and entry.seen and v ~= entry.seen then lostCamp(uid, entry); return end
        entry.seen = v; entry.claim = entry.claim or rec.newId()
        set(claimKey(uid), entry.claim, "claim", function() entry.claimed = true; pieces() end)
    end)
end
-- ---- friends' rooms open anywhere (2026-12-30: a code typed on another server of the game only said "not here") ----
-- A room lives on the server its maker is on and nothing in the Lua API sends a player to another server, so a friend
-- elsewhere cannot be let in. The key "r_<code>" holds the time the room was last known open (written every DIR_EVERY
-- seconds, "0" when it is over), so the friend is told whether the code is wrong or the room is on another server.
local DIR_EVERY, DIR_OLD = 60, 180
local asks = {}   -- lookups waiting for the store: { at, fn }
local function dirNow() local t; pcall(function() t = os.time() end); return math.floor(tonumber(t) or 0) end
local function dirWrite(code, value)
    local st = cstore(); if not st then return end
    pcall(function() st:SetAsync("r_" .. code, value, function() end) end)
end
local function dirTick()
    for _, room in pairs(rooms) do
        if room.code and room.uid and clock - (room.dirAt or -DIR_EVERY) >= DIR_EVERY then room.dirAt = clock; dirWrite(room.code, tostring(dirNow())) end
    end
    for i = #asks, 1, -1 do if clock - asks[i].at > LOAD_WAIT then asks[i].fn(nil) end end
end
-- fn(true) the room is open on another server, fn(false) there is none, fn(nil) not known (asked once, answered once)
local function dirFind(code, fn)
    if not code:match("^%d%d%d%d$") then fn(false); return end
    local ask = { at = clock }
    function ask.fn(v)
        for i, a in ipairs(asks) do if a == ask then table.remove(asks, i); fn(v); return end end
    end
    asks[#asks + 1] = ask
    local st = cstore()
    if not st then ask.fn(nil); return end
    local okCall = pcall(function()
        st:GetAsync("r_" .. code, function(c, _, value)
            if absent(c) then ask.fn(false) elseif c ~= 1 then ask.fn(nil)
            else ask.fn(math.abs(dirNow() - (tonumber(value) or 0)) < DIR_OLD) end
        end)
    end)
    if not okCall then ask.fn(nil) end
end
-- failed writes are tried again, a write or a check without an answer ends
local function tickCamps()
    local list = {}
    for uid in pairs(CAMPS) do list[#list + 1] = uid end
    for _, uid in ipairs(list) do
        local entry = CAMPS[uid] or {}
        if entry.checkDone and clock - entry.asked > LOAD_WAIT then entry.checkDone(true)
        elseif entry.writing then
            if clock - entry.writing > WRITE_WAIT then
                entry.hung = entry.hung or {}; entry.hung[entry.wslot] = true
                if entry.hung[0] and entry.hung[1] and entry.hung[2] and entry.hung[3] then entry.hung = { [entry.wslot] = true } end
                entry.writeFail("write", "", "no answer")
            end
        elseif entry.unsaved and entry.retryAt and clock >= entry.retryAt then entry.retryAt = nil; writeCamp(uid, entry) end
    end
end
-- the player comes (back) to this server: a camp kept from before is looked at again, unless it is open here
local function recheck(uid)
    local entry = CAMPS[uid]
    if not entry or entry.state ~= "ok" and entry.state ~= "none" then return end
    for _, room in pairs(rooms) do if room.uid == uid and not room.nosave then return end end
    entry.check = true
end
local function saveField(entry, room)
    if room and room.uid and room.nosave then return ',"sv":"off"' end
    return entry and (entry.fails or 0) > 0 and ',"sv":"fail"' or ""
end
-- ---- what belongs to the player and not to the camp (2026-12-02): DataStore "hf_player_v1", two keys per account.
-- "set_<uid>" = "bgm|sfx" (loudness, 0 .. 100): written a moment after the last change.
-- "rec_<uid>" = "1|best|day|star|past|now|ends|end|camp": best day's sales, longest camp, most stars, dishes served in
-- earlier camps and in this one, endings seen in earlier camps and in this one (0/1), and which camp "this one" is
-- (S.campId, saved with the camp). Everything is a highest value or is counted per camp, so writing the same camp again
-- adds nothing. Never written before it has been read (a failed read must not wipe it). A cheated camp is not recorded.
rec.of = {}; rec.set = {}; rec.RETRY = 30; rec.WAIT = 2; rec.TRIES = 3
function rec.store()
    if rec.ds == nil then
        rec.ds = false
        pcall(function() local svc = this.serviceApi.dataStoreService; if svc then rec.ds = svc:GetDataStore("hf_player_v1") or false end end)
    end
    return rec.ds or nil
end
function rec.newId()
    local t = 0; pcall(function() t = os.time() end)
    return tostring(math.floor(t)) .. "_" .. tostring(random(100000, 999999))
end
rec.KEYS = { "best", "day", "star", "past", "now", "ends", "fin" }
function rec.parse(s)
    if type(s) ~= "string" then return nil end
    local f = {}; for part in s:gmatch("[^|]+") do f[#f + 1] = part end
    if #f ~= #rec.KEYS + 2 or f[1] ~= "1" then return nil end
    local r = { camp = f[#f] }
    for i, k in ipairs(rec.KEYS) do local v = f[i + 1]; if not v:match("^%d+$") then return nil end; r[k] = math.floor(tonumber(v)) end
    return r
end
function rec.text(r)
    local t = { "1" }
    for _, k in ipairs(rec.KEYS) do t[#t + 1] = string.format("%d", r[k]) end
    t[#t + 1] = r.camp
    return table.concat(t, "|")
end
function rec.push(uid)
    local e = rec.of[uid]
    if not e or not this.Client then return end
    local o, r = { state = e.state }, e.r
    if r then o.best = r.best; o.day = r.day; o.star = r.star; o.served = r.past + r.now; o.ends = r.ends + r.fin end
    for id, pl in pairs(players) do
        if pl.uid == uid and pl.recAsk then
            if e.state ~= "loading" then pl.recAsk = nil end
            callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. ',"rec":' .. json.encode(o) .. '}', "{}")
        end
    end
end
function rec.done(uid, e, state, why)
    if rec.of[uid] ~= e or e.state ~= "loading" then return end
    e.state = state
    this.scriptObject:Log("[FM] REC load " .. uid .. " " .. state .. (why and (" " .. tostring(why)) or ""))
    if state == "ok" then for _, room in pairs(rooms) do if room.uid == uid then rec.room(room) end end end
    rec.push(uid)
end
function rec.load(uid)
    local e = { state = "loading", asked = clock }; rec.of[uid] = e
    local st = rec.store()
    if not st then rec.done(uid, e, "err", "no store"); return end
    local okCall, why = pcall(function()
        st:GetAsync("rec_" .. uid, function(code, message, value)
            if rec.of[uid] ~= e or e.state ~= "loading" then return end
            if absent(code) then
                e.r = { best = 0, day = 0, star = 0, past = 0, now = 0, ends = 0, fin = 0, camp = "-" }
                rec.done(uid, e, "ok", "(new)"); return
            end
            e.r = code == 1 and rec.parse(value) or nil
            if e.r then e.sent = value; rec.done(uid, e, "ok") else rec.done(uid, e, "err", tostring(code) .. " " .. tostring(message)) end
        end)
    end)
    if not okCall then rec.done(uid, e, "err", why) end
end
-- the room's camp into its owner's record
function rec.room(room)
    local S, uid = room.S, room.uid
    if not uid or room.nosave or not S.campId or S.cheated or S.cheat then return end
    local e = rec.of[uid]
    if not e or (e.state == "err" and clock - e.asked > rec.RETRY) then rec.load(uid); return end
    if e.state ~= "ok" then return end
    local r, served = e.r, 0
    for _, n in pairs(S.served or {}) do served = served + (tonumber(n) or 0) end
    if r.camp ~= S.campId then r.past = r.past + r.now; r.ends = r.ends + r.fin; r.now = 0; r.fin = 0; r.camp = S.campId end
    r.best = math.max(r.best, math.floor(S.best or 0)); r.day = math.max(r.day, math.floor(S.day or 1)); r.star = math.max(r.star, math.floor(S.star or 1))
    r.now = math.max(r.now, math.floor(served)); if S.ended then r.fin = 1 end
    local text, st = rec.text(r), rec.store()
    if text == e.sent or not st then return end
    e.sent = text
    pcall(function()
        st:SetAsync("rec_" .. uid, text, function(code, message, value)
            if code == 1 and value == text then return end
            if e.sent == text then e.sent = nil end   -- sent again at the next save
            this.scriptObject:Log("[FM] REC save FAILED " .. uid .. " " .. tostring(code) .. " " .. tostring(message))
        end)
    end)
end
function rec.validSet(s)
    if type(s) ~= "string" then return false end
    -- (2026-12-24: a third part may follow, the light effects: 7 by day and 7 by night, 0 to 3 each)
    local a, b, c = s:match("^(%d%d?%d?)|(%d%d?%d?)(.*)$")
    return a ~= nil and tonumber(a) <= 100 and tonumber(b) <= 100 and (c == "" or (#c == 15 and c:match("^|[0-3]+$") ~= nil))
end
function rec.setField(uid) local o = uid and rec.set[uid]; return o and (',"set":' .. json.encode(o.text)) or "" end
function rec.flushSet(uid)
    local o, st = rec.set[uid], rec.store()
    if not o or not o.at or not st then return end
    o.at = nil
    local text = o.text
    pcall(function()
        st:SetAsync("set_" .. uid, text, function(code, message)
            if code == 1 then return end
            this.scriptObject:Log("[FM] SET save FAILED " .. uid .. " " .. tostring(code) .. " " .. tostring(message))
            o.tries = (o.tries or 0) + 1
            if rec.set[uid] == o and o.text == text and o.tries < rec.TRIES then o.at = clock + rec.RETRY end
        end)
    end)
end
-- ---- attendance (2026-12-24, user: "출석 보상 시스템을 만들어줘"). "att_<uid>" = "1|day|n": the last day a present was taken (days
-- since 1970 by Korean time) and how many were taken in all. The day is written first and the present given when the store
-- has answered yes, so a present cannot be taken twice; while the key has not been read nothing is given.
rec.att = {}
function rec.today()
    local t; pcall(function() t = os.time() end)
    t = tonumber(t); if not t then return nil end
    local d = math.floor((t + 9 * 3600) / 86400)
    return d > 20000 and d or nil   -- (a clock that is not set gives no presents)
end
function rec.attField(uid)
    local a, d = uid and rec.att[uid], rec.today()
    if not a then return "" end
    -- l: the charms of the player's own garland (FMRules C.orn), the one being filled now
    local cyc = (a.n or 0) > 0 and math.floor((a.n - 1) / 24) or 0
    return ',"att":' .. json.encode({ state = d and a.state or "err", n = a.n or 0, can = d ~= nil and a.state == "ok" and d > a.day, l = rules and rules.OrnList(rec.seed(uid), cyc) or nil })
end
-- a number out of the account, so every player's garland fills in an order of its own
function rec.seed(uid) local h = 7; uid = tostring(uid); for i = 1, #uid do h = (h * 31 + uid:byte(i)) % 99991 end; return h end
-- the garland in the camp is its owner's: put into the room's state when the record is read and after every present
function rec.orn(room)
    local a = room and room.uid and rec.att[room.uid]
    if a and a.state == "ok" and rules and room.S then return rules.SetOrn(room.S, a.n, rec.seed(room.uid)) end
end
function rec.attPush(uid)
    for id, pl in pairs(players) do
        if pl.uid == uid and this.Client then callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. rec.attField(uid) .. '}', "{}") end
    end
end
function rec.attLoad(uid)
    local a = { state = "loading", asked = clock, day = 0, n = 0 }; rec.att[uid] = a
    local st = rec.store()
    if not st then a.state = "err"; return end
    local okCall = pcall(function()
        st:GetAsync("att_" .. uid, function(code, message, value)
            if rec.att[uid] ~= a or a.state ~= "loading" then return end
            if absent(code) then a.state = "ok"
            else
                local d, n = nil, nil
                if code == 1 and type(value) == "string" then d, n = value:match("^1|(%d+)|(%d+)$") end
                if d then a.day = math.floor(tonumber(d)); a.n = math.floor(tonumber(n)); a.state = "ok"
                else a.state = "err"; this.scriptObject:Log("[FM] ATT load FAILED " .. uid .. " " .. tostring(code) .. " " .. tostring(message)) end
            end
            for _, room in pairs(rooms) do if room.uid == uid then rec.orn(room) end end
            rec.attPush(uid)
        end)
    end)
    if not okCall then a.state = "err" end
end
-- done(ok, line): exactly once
function rec.attend(room, uid, done)
    local a, d = rec.att[uid], rec.today()
    if rules.TutOn(room.S) then done(false, "가이드를 마친 뒤에 받을 수 있어요"); return end
    if not d then done(false, "지금은 출석 보상을 받을 수 없어요"); return end
    if not a or (a.state == "err" and clock - a.asked > 3) then rec.attLoad(uid); a = rec.att[uid] end
    if a.state ~= "ok" then done(false, "출석 기록을 확인하고 있어요 · 잠시 뒤 다시 눌러 주세요"); return end
    if d <= a.day then done(false, "오늘 보상은 이미 받았어요 · 내일 또 만나요"); return end
    local n = a.n + 1
    local function give()   -- (into the camp as it is open now, should the player have left and come back meanwhile)
        local R = rooms[room.key] or room
        a.day = d; a.n = n; a.state = "ok"
        local line = rules.Attend(R.S, (n - 1) % #rules.Config.attend + 1, (n - 1) % rules.Config.orn.count + 1)
        rec.orn(R); done(true, line)
        saveRoom(R, "attend")
    end
    if room.nosave then give(); return end   -- a room that is never saved (tests) keeps its days in memory only
    local st = rec.store()
    if not st then a.state = "err"; a.asked = clock; done(false, "지금은 출석 보상을 받을 수 없어요"); return end
    a.state = "saving"; a.asked = clock
    local text = string.format("1|%d|%d", d, n)
    local function fail(why)
        if rec.att[uid] ~= a or a.state ~= "saving" then return end
        this.scriptObject:Log("[FM] ATT save FAILED " .. uid .. " " .. tostring(why))
        a.state = "err"; done(false, "출석 기록을 저장하지 못했어요 · 잠시 뒤 다시 눌러 주세요")
    end
    a.fail = fail
    local okCall, why = pcall(function()
        st:SetAsync("att_" .. uid, text, function(code, message, value)
            if rec.att[uid] ~= a or a.state ~= "saving" then return end
            if code == 1 and value == text then
                give(); this.scriptObject:Log("[FM] ATT " .. uid .. " " .. text)
            else fail(tostring(code) .. " " .. tostring(message)) end
        end)
    end)
    if not okCall then fail(why) end
end
-- a player joins: both are read again (they may have played on another server since)
function rec.join(id, uid)
    rec.load(uid)
    if not (rec.att[uid] and rec.att[uid].state == "saving") then rec.attLoad(uid) end
    local old, st = rec.set[uid], rec.store()
    if not st or (old and old.at) then return end
    pcall(function()
        st:GetAsync("set_" .. uid, function(code, message, value)
            if code ~= 1 or not rec.validSet(value) or rec.set[uid] ~= old then return end
            rec.set[uid] = { text = value }
            if players[id] and this.Client then callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. rec.setField(uid) .. '}', "{}") end
        end)
    end)
end
function rec.tick()
    for uid, o in pairs(rec.set) do if o.at and clock >= o.at then rec.flushSet(uid) end end
    for uid, e in pairs(rec.of) do if e.state == "loading" and clock - e.asked > LOAD_WAIT then rec.done(uid, e, "err", "no answer") end end
    for uid, a in pairs(rec.att) do
        if a.state == "loading" and clock - a.asked > LOAD_WAIT then a.state = "err"; rec.attPush(uid)
        elseif a.state == "saving" and clock - a.asked > LOAD_WAIT then a.fail("no answer") end
    end
    -- midnight passes while somebody plays: the new day's present is told
    if clock >= (rec.dayAt or 0) then
        rec.dayAt = clock + 20; local d = rec.today()
        if rec.day and d ~= rec.day then for uid in pairs(rec.att) do rec.attPush(uid) end end
        rec.day = d
    end
end
-- the room's camp as its owner's saved camp: kept here at once (so 이어하기 finds it in this session whatever the store
-- answers) and written to the store
function saveRoom(room, why)
    if not room or not room.uid or room.nosave then return end
    local S = room.S
    S.campId = S.campId or rec.newId()
    rec.room(room)
    -- the owner's cat goes into the saved text with the camp
    local ui = S.ui; S.ui = nil; S.look = LOOKS[room.owner]
    local okE, text = pcall(json.encode, S)
    S.ui = ui; S.look = nil
    if not okE then this.scriptObject:Log("[FM] CAMP_ERROR encode " .. tostring(text)); return end
    room.savedRev = S.rev; room.savedAt = clock
    local entry = CAMPS[room.uid] or {}; CAMPS[room.uid] = entry
    if entry.state == "loading" then entry.token = nil; entry.head = nil end
    if entry.text == text and entry.state == "ok" then return end
    entry.text = text; entry.day = S.day; entry.star = S.star; entry.look = LOOKS[room.owner]; entry.unsaved = true
    if entry.state == "loading" then campDone(room.uid, entry, "ok") else entry.state = "ok" end
    this.scriptObject:Log("[FM] CAMP keep " .. room.uid .. " why=" .. tostring(why) .. " bytes=" .. #text .. " day=" .. tostring(S.day))
    writeCamp(room.uid, entry)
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
    local head = '{"s":' .. state .. ',"epoch":' .. room.epoch .. ',"gm":"' .. room.gm .. '"' .. (room.code and (',"code":"' .. room.code .. '"') or "") .. saveField(room.uid and CAMPS[room.uid], room)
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
            local payload = head .. ',"me":' .. json.encode(tostring(id)) .. lookField(id) .. admField(p) .. ',"pl":' .. json.encode(peers) .. cfg .. '}'
            local mine = (callerId ~= nil and id == callerId)
            sendSnapshot(id, payload, mine and json.encode(result or {}) or sharedText)
        end
    end
end

-- The main screen of one player: which modes have a room of theirs to continue (and its code).
function pushMenu(id, result, withCfg)
    local pl = players[id]; if not pl or not this.Client then return end
    -- menu.save: the player's saved camp, { day, star } (shown under 이어하기), false when there is none, "?" while it is not
    -- known yet (asked for here; the main screen is sent again when the answer comes)
    local menu = { save = "?" }
    local entry = pl.uid and CAMPS[pl.uid] or nil
    adoptLook(id, entry)
    if entry and entry.check then loadCamp(pl.uid, function() local q = players[id]; if q and not q.room then pushMenu(id) end end)
    elseif entry and entry.state == "ok" then menu.save = { day = entry.day or 1, star = entry.star or 1 }
    elseif entry and entry.state == "none" then menu.save = false
    elseif pl.uid and not (entry and (entry.state == "loading" or (entry.state == "err" and clock - (entry.asked or 0) < 20))) then
        loadCamp(pl.uid, function() local q = players[id]; if q and not q.room then pushMenu(id) end end)
    end
    local cfg = withCfg and (',"cfg":' .. json.encode(rules.Config)) or ""
    -- test builds only (the Scene markers FM_Demo_duo / FM_Demo_multi, 2026-11-24): the self-test of a second client
    -- has no friend to tell it the code, so the main screen also lists the code of an open friends' room of each mode
    -- and the join order ("n"; the first player makes the room). The code is then typed on the same number pad.
    local demo = ""
    if mayTest(pl) then
        local open = {}
        for _, r in pairs(rooms) do
            if r.code and CAP[r.gm] > 1 and not open[r.gm] then local m = members(r.key); if m > 0 and m < CAP[r.gm] then open[r.gm] = r.code end end
        end
        demo = ',"n":' .. tostring(pl.n) .. ',"open":' .. json.encode(open)
    end
    shop.check(id)
    sendSnapshot(id, '{"menu":' .. json.encode(menu) .. ',"me":' .. json.encode(tostring(id)) .. lookField(id) .. rec.setField(pl.uid) .. rec.attField(pl.uid) .. shop.field(id) .. admField(pl) .. saveField(entry) .. demo .. cfg .. '}', json.encode(result or {}))
end

-- positions only, to the rest of the mover's room
local function pushPeers(exceptId, key)
    if not this.Client or not key then return end
    local text = json.encode({ pl = peerList(key) })
    for id, p in pairs(players) do if id ~= exceptId and p.room == key then callOwner(id, "Peers", text) end end
end

function pushShop(id)
    if players[id] and this.Client then callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. lookField(id) .. shop.field(id) .. '}', "{}") end
end

local function landBox() return rules and rules.Config.v2 and rules.Config.v2.bounds or { x0 = -1.07, xCape = 1.3, y0 = -.71, y1 = 1.84 } end
local function join(p)
    local pl = players[p.id]
    if not pl then
        joined = joined + 1
        lasts[p.id] = lasts[p.id] or {}
        pl = { n = joined, x = .44, y = .31, face = 1, carry = false, slot = {}, last = lasts[p.id], uid = uidOf(p) }
        players[p.id] = pl
        local was = away[p.id]; away[p.id] = nil
        if was and rooms[was.room] and members(was.room) < CAP[rooms[was.room].gm] then
            pl.room = was.room; pl.slot = was.slot or {}; pl.sale = was.sale
            if rooms[was.room].owner == p.id then rooms[was.room].hostGone = nil end
        end
        recheck(pl.uid)
        this.scriptObject:Log("[FM] player joined " .. tostring(p.id))
        rec.join(p.id, pl.uid)
        if LOOKS[p.id] == nil then
            local st, id = store(), p.id
            if st then
                pcall(function()
                    st:GetAsync(lookKey(pl.uid), function(code, message, value)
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
    -- a player who left the game for good (docs: PlayerService.OnPlayerLeave, Server): no waiting for the DROP seconds
    pcall(function()
        local ps = this.serviceApi.playerService
        if ps then this.leaveEvent = ps.OnPlayerLeave; this.leaveEvent:AddListener(this.OnLeft) end
    end)
    this.scriptObject:Log("[FM] leave event=" .. tostring(this.leaveEvent ~= nil))
    local okP, whyP = pcall(function()
        this.serviceApi.inGameProductsService:RegisterPurchasedCallback(function(code, message, playerId, productId)
            local okB, whyB = pcall(shop.bought, code, message, playerId, productId)
            if not okB then this.scriptObject:Log("[FM] shop: SHOP_ERROR " .. tostring(whyB)) end
        end)
    end)
    this.scriptObject:Log("[FM] shop: purchase callback=" .. tostring(okP) .. (okP and "" or (" " .. tostring(whyP))))
end

-- The room is over: saved as its owner's camp, everyone still in it is shown the main screen (line: what they are told;
-- moved: the camp was opened somewhere else and goes on there).
function closeRoom(room, why, line, moved)
    if not room or rooms[room.key] ~= room then return end
    saveRoom(room, why)
    rooms[room.key] = nil
    if room.code and room.uid then dirWrite(room.code, "0") end
    for id, a in pairs(away) do if a.room == room.key then away[id] = nil end end
    this.scriptObject:Log("[FM] room closed " .. room.key .. " why=" .. tostring(why))
    for id, pl in pairs(players) do
        if pl.room == room.key then
            pl.room = nil; pl.slot = {}
            pushMenu(id, { closed = true, moved = moved, say = line })
        end
    end
end

function this.OnLeft(player)
    local id; pcall(function() id = player.id end)
    if id == nil then return end
    local pl = players[id]
    local key = pl and pl.room or (away[id] and away[id].room) or nil
    players[id] = nil; away[id] = nil
    shop.own[id] = nil; shop.ask[id] = nil
    if pl and pl.uid then rec.flushSet(pl.uid) end
    this.scriptObject:Log("[FM] player left " .. tostring(id))
    local room = key and rooms[key] or nil
    if not room then return end
    if room.owner == id then closeRoom(room, "owner left", "방 주인이 게임을 끝내서 메인 화면으로 돌아왔어요")
    elseif room.uid then pushRoom(room, { say = "친구가 나갔어요", shared = true }) end
end

__SERVER_CALL__(this)
function this.Hello()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local id = p.id
    local pl = join(p)
    local room = pl.room and rooms[pl.room] or nil
    if room then
        pushRoom(room, { hello = true }, id, id)
        if rec.set[pl.uid] or rec.att[pl.uid] then callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. rec.setField(pl.uid) .. rec.attField(pl.uid) .. '}', "{}") end
    else pl.room = nil; pushMenu(id, { hello = true }, true) end
end

-- payload: "c|hat|body|tool" (FMClient A.lookStr): the player's cat; kept, saved, shown to the rest of the room
__SERVER_CALL__(this, sg.Type.string)
function this.Look(payload)
    local p = this.callerPlayer
    if not p or not validLook(payload) then return end
    local id = p.id
    local pl = players[id] or join(p)
    pl.seen = clock
    payload = shop.look(id, payload)
    if LOOKS[id] == payload then return end
    LOOKS[id] = payload
    local st = store()
    if st then pcall(function() st:SetAsync(lookKey(pl.uid), payload, function(code, message) if code ~= 1 then this.scriptObject:Log("[FM] look not saved " .. tostring(code) .. " " .. tostring(message)) end end) end) end
    if pl.room then pushPeers(nil, pl.room) end
end

-- payload: "bgm|sfx" (FMClient A.setStr): the player's loudness settings, kept and saved
__SERVER_CALL__(this, sg.Type.string)
function this.Prefs(payload)
    local p = this.callerPlayer
    if not p or not ready() or not rec.validSet(payload) then return end
    local pl = players[p.id] or join(p)
    pl.seen = clock
    local o = rec.set[pl.uid]
    if o and o.text == payload then return end
    rec.set[pl.uid] = { text = payload, at = clock + rec.WAIT }
end

-- the player opened the record window: the record as it is now (at most once a second)
__SERVER_CALL__(this)
function this.Record()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local pl = players[p.id] or join(p)
    pl.seen = clock
    if pl.recAt and clock - pl.recAt < 1 then return end
    pl.recAt = clock; pl.recAsk = true
    local e = rec.of[pl.uid]
    if not e or (e.state == "err" and clock - e.asked > 5) then rec.load(pl.uid) end
    local room = pl.room and rooms[pl.room] or nil
    if room and room.owner == p.id then rec.room(room) end
    rec.push(pl.uid)
end

-- the client saw its own purchase succeed: what it had not bought before is asked again (at most every 5 seconds)
__SERVER_CALL__(this)
function this.ShopCheck()
    local p = this.callerPlayer
    if not p or not ready() then return end
    local pl = players[p.id] or join(p)
    pl.seen = clock
    if pl.shopAt and clock - pl.shopAt < 5 then return end
    pl.shopAt = clock
    shop.check(p.id, true)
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
    -- the whole land of the camp, the northern zones and the cape too (FMRules V.bounds; 2026-12-24, QA)
    local L = landBox()
    local nx, ny = math.max(L.x0, math.min(L.xCape, tonumber(x) or pl.x)), math.max(L.y0, math.min(L.y1, tonumber(y) or pl.y))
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

-- An owner's room on the saved camp (2026-12-02). entry: CAMPS[uid], known. Returns ok, line or reply fields, room.
local function enterOwn(id, pl, c, entry)
    local gm, how = c.gm, c.how
    local S, line
    if gm == "single" and how == "new" then
        -- 새 게임: the saved camp is thrown away, after the player said so
        if entry.state ~= "none" and c.sure ~= true then
            if entry.state == "ok" then return false, { need = "confirm", day = entry.day, star = entry.star } end
            return false, { need = "unsure" }
        end
        -- (c.ask: the client only asked whether it may; the cat is made first, then it comes back sure)
        if c.ask == true and c.sure ~= true then return false, { need = "look" } end
    elseif gm == "single" then
        -- 이어하기
        if entry.state == "none" then return false, { need = "none" } end
        if entry.state ~= "ok" then return false, "저장된 캠핑장을 확인하지 못했어요 · 잠시 뒤 다시 눌러 주세요" end
    end
    if entry.state == "ok" and not (gm == "single" and how == "new") then
        local okD, T = pcall(function() return ints(json.decode(entry.text)) end)
        S = okD and rules.Restore(T, gm) or nil
        -- (a camp saved before there were records has no id yet: "old", always the same)
        if S then S.look = nil; S.campId = S.campId or "old" end
        if not S then
            this.scriptObject:Log("[FM] CAMP_ERROR unreadable " .. tostring(pl.uid))
            if gm == "single" then return false, { need = "broken" } end
            return false, "저장된 캠핑장을 읽지 못했어요 · 새 게임으로 시작해 주세요"
        end
    end
    -- the camp left behind by an earlier room of this player (dropped, or a test room) is over
    local old = rooms["single:" .. tostring(id)]
    if old and members(old.key) == 0 then rooms[old.key] = nil end
    local key, code = "single:" .. tostring(id), nil
    if gm == "multi" then
        for _ = 1, 50 do
            code = tostring(random(1000, 9999))
            if not rooms[gm .. ":" .. code] then break end
            code = nil
        end
        if not code then return false, "방을 만들지 못했어요 · 다시 눌러 주세요" end
        key = gm .. ":" .. code
        if not S then line = entry.state == "none" and "저장된 캠핑장이 없어 새 캠핑장으로 시작해요" or "저장된 캠핑장을 확인하지 못해 새 캠핑장으로 시작해요 · 이번 방은 저장되지 않아요" end
    end
    local room = newRoom(key, gm, code, false, S)
    room.owner = id; room.uid = pl.uid; rec.orn(room)
    -- a room of two started while the saved camp could not be read must not write over it
    if gm == "multi" and not S and entry.state ~= "none" then room.nosave = true end
    room.land = nil
    pl.room = room.key; pl.slot = {}
    pl.x, pl.y, pl.face, pl.carry = .44, .31, 1, false
    this.scriptObject:Log("[FM] room entered " .. room.key .. " by " .. tostring(id) .. " how=" .. tostring(how) .. " saved=" .. tostring(S ~= nil) .. " day=" .. tostring(room.S.day))
    saveRoom(room, how)
    -- opening a camp makes it this server's from now on, also when nothing has changed yet
    local kept = CAMPS[pl.uid]
    if kept and not room.nosave and not kept.claimed and not kept.writing then writeCamp(pl.uid, kept) end
    return true, line, room
end

-- Enter a room from the main screen. Returns ok, line to show.
local function enter(id, pl, c)
    local gm = c.gm
    if type(gm) ~= "string" or not CAP[gm] then return false, "모르는 모드예요" end
    local how = c.how
    local room
    if CAP[gm] == 1 then
        local key = gm .. ":" .. tostring(id)
        -- test builds only (c.ext, sent by the test Scenes): a new camp that starts as the expansion
        room = rooms[key] or newRoom(key, gm, nil, (c.ext == true and mayTest(pl)) and true or false)
    elseif how == "auto" and mayTest(pl) then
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
        -- decides which server a player lands on; Bubblyz "함께하기" groups are the documented way to play together).
        -- The main screen's 입장 is answered before this when the room is not here (dirFind)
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
        local demo = c.demo == true and mayTest(pl)
        local own = not demo and ((c.gm == "single" and (c.how == "new" or c.how == "continue")) or (c.gm == "multi" and c.how == "create"))
        local friend = not demo and c.gm == "multi" and c.how == "join"
        if own or friend then
            -- the saved camp is asked of the store first (answered at once when it is known already)
            if pl.entering and clock - pl.entering < LOAD_WAIT + 1 then return end
            pl.entering = clock
            -- the camp is open in another room of this account (a second device, or the app started again before the old
            -- connection was given up): that room is saved and ends first
            if own and c.ask ~= true then
                for _, r in pairs(rooms) do
                    if r.uid == pl.uid and not r.nosave then closeRoom(r, "opened again", "이 캠핑장을 다른 곳에서 열어서 메인 화면으로 돌아왔어요", true) end
                end
            end
            if own then recheck(pl.uid) end
            loadCamp(pl.uid, function(entry)
                local q = players[id]
                if q ~= pl or pl.room or not pl.entering then return end
                pl.entering = nil
                -- a room of two is entered with a cat: the one made here, else the one saved with the player's own camp,
                -- else the player makes one first
                adoptLook(id, entry)
                if c.gm == "multi" and LOOKS[id] == nil then pushMenu(id, { id = c.id, ok = false, need = "look" }); return end
                local ok, say, room
                local code = tostring(c.code or "")
                if friend and not rooms["multi:" .. code] then
                    pl.entering = clock
                    dirFind(code, function(open)
                        if players[id] ~= pl or pl.room then return end
                        pl.entering = nil
                        this.scriptObject:Log("[FM] room not here code=" .. code:sub(1, 4) .. " elsewhere=" .. tostring(open))
                        pushMenu(id, { id = c.id, ok = false, need = open and "elsewhere" or nil,
                            say = open == false and "그 코드의 방이 없어요 · 코드를 다시 확인해 주세요" or (open == nil and "방을 확인하지 못했어요 · 잠시 뒤 다시 눌러 주세요" or nil) })
                    end)
                    return
                end
                if friend then ok, say, room = enter(id, pl, c) else ok, say, room = enterOwn(id, pl, c, entry) end
                if not ok then
                    local r = type(say) == "table" and say or { say = say }
                    r.id = c.id; r.ok = false
                    pushMenu(id, r); return
                end
                pushRoom(room, { id = c.id, ok = true, entered = true, say = say }, id, id)
            end)
            return
        end
        -- the test Scenes' rooms (never saved)
        if not demo then pushMenu(id, { id = c.id, ok = false, say = "들어가지 못했어요" }); return end
        local ok, say, room = enter(id, pl, c)
        if not ok then pushMenu(id, { id = c.id, ok = false, say = say }); return end
        pushRoom(room, { id = c.id, ok = true, entered = true }, id, id)
        return
    end
    local room = pl.room and rooms[pl.room] or nil
    if not room then pl.room = nil; pushMenu(id, { id = c.id, ok = false }); return end
    if c.action == "Leave" then
        pl.room = nil; pl.slot = {}
        -- the owner ends the game for the friend too; the camp is saved as the owner's
        if room.owner == id then
            saveRoom(room, "leave")
            pushMenu(id, { id = c.id, ok = true, left = true })
            closeRoom(room, "owner left", "방 주인이 게임을 끝내서 메인 화면으로 돌아왔어요")
            return
        end
        pushMenu(id, { id = c.id, ok = true, left = true })
        pushRoom(room, room.uid and { say = "친구가 나갔어요", shared = true } or nil)
        return
    end
    -- today's attendance present: into the player's own camp only
    if c.action == "Attend" then
        if not pl.uid or not (room.owner == id or (room.owner == nil and mayTest(pl))) then
            pushRoom(room, { id = c.id, ok = false, say = "출석 보상은 내 캠핑장에서 받을 수 있어요" }, id); return
        end
        rec.attend(room, pl.uid, function(ok, say)
            if rooms[room.key] then pushRoom(rooms[room.key], { id = c.id, ok = ok, say = say }, id) end
            rec.attPush(pl.uid)
        end)
        return
    end
    -- the cheat window's commands: only for those who may (see cheatMode and CHEAT_USERS)
    if (c.action == "CheatShop" or c.action == "Cheat" or c.action == "Reset" or c.action == "CheatSave" or c.action == "CheatLoad") and not mayCheat(pl) then
        this.scriptObject:Log("[FM] cheat refused " .. tostring(c.action) .. " from " .. tostring(pl.uid))
        pushRoom(room, { id = c.id, ok = false }, id); return
    end
    -- test tool: own everything of the gem shop until the game is left (nothing is bought)
    if c.action == "CheatShop" then
        shop.own[id] = shop.own[id] or {}
        for key in pairs(shop.list()) do shop.own[id][key] = true end
        room.S.cheated = true
        pushShop(id)
        pushRoom(room, { id = c.id, ok = true, say = "보석 상점 물건을 모두 가졌어요 (나가면 사라져요)" }, id)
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
            S.guests = {}; S.rev = (room.S.rev or 0) + 1; S.cheated = true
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
    -- which places round x, y on the grid (dx, dy) may this stand on? one 1 or 0 a cell, a row at a time from the top
    -- (2026-12-13, the placing grid; user: "바닥에서 어느 위치에 설치할 수 있는지 격자 표시로 보여줘"; nothing changes)
    if c.action == "ProbeGrid" then
        local dx, dy = tonumber(c.dx) or .025, tonumber(c.dy) or (32 / 720)
        local x0, y0 = math.floor((tonumber(c.x) or .5) / dx + .5) * dx, math.floor((tonumber(c.y) or .6) / dy + .5) * dy
        local ni, nj = math.min(tonumber(c.ni) or 10, 14), math.min(tonumber(c.nj) or 8, 12)
        local bits = {}
        for j = -nj, nj do for i = -ni, ni do
            local ok = false
            if rules.WhyNot then local okW, w = pcall(rules.WhyNot, S, c.type, x0 + i * dx, y0 + j * dy, c.skip); ok = okW and w == nil end
            bits[#bits + 1] = ok and "1" or "0"
        end end
        callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. '}', json.encode({ id = c.id, ok = true, x = x0, y = y0, ni = ni, nj = nj, bits = table.concat(bits) }))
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
            -- the whole land (FMRules V.bounds): the free place nearest to where the player looks
            local L = landBox()
            for i = math.ceil(L.x0 / dx), math.floor(L.xCape / dx) do for j = math.ceil(L.y0 / dy), math.floor(L.y1 / dy) do
                local x, y = i * dx, j * dy
                local d = ((x - x0) / dx) ^ 2 + ((y - y0) / dy * 1.3) ^ 2
                if (not bx or d < bd) and free(x, y) then bx, by, bd = x, y, d end
            end end
        end
        callOwner(id, "Snapshot", '{"me":' .. json.encode(tostring(id)) .. '}', json.encode({ id = c.id, ok = bx ~= nil, none = bx == nil, x = bx, y = by }))
        return
    end
    -- c.id is the client's request number (the reply carries it back). What the command itself names by "id" (a
    -- blueprint, a placed thing, a tree) travels as c.ref and is handed to the rules as c.id.
    local seq = c.id
    c.id = c.ref; c.ref = nil
    -- a sale to the peddler is made once, however often its request comes in (2026-12-28; Project_sources/11, part 4): the
    -- same request gets the answer it got, the same number with something else in it or an older number is refused.
    -- pl.sale = { run, seq, what, result }: the player's last one. A client's numbers only go up, but an app started again
    -- counts from 1: run is the client's own word for this start of the app (FMClient A.pedSell)
    local sale = c.action == "SellPed" and tostring(c.item) .. ":" .. tostring(c.n) or nil
    local run = tostring(c.run)
    if sale and (type(seq) ~= "number" or (pl.sale and pl.sale.run == run and seq <= pl.sale.seq)) then
        local was = pl.sale
        pushRoom(room, was and was.seq == seq and was.what == sale and was.result or { id = seq, action = c.action, ok = false }, id)
        return
    end
    -- a decoration of the gem shop belongs to the camp's owner: only what the owner has bought (never what a client says)
    c.gem = nil
    if c.action == "Place" then c.gem = shop.has(room.owner or id, c.type) end
    slotIn(S, pl)
    local okRun, ok, say, extra = pcall(rules.Command, S, c)
    slotOut(S, pl)
    if not okRun then
        this.scriptObject:Log("[FM] COMMAND_ERROR " .. tostring(c.action) .. " " .. tostring(ok))
        pushRoom(room, { id = seq, ok = false }, id)
        return
    end
    -- a cheated camp stays out of the sales ranking for good (saved with the camp)
    if c.action == "Cheat" and ok == true then S.cheated = true end
    local result = { id = seq, action = c.action, ok = ok == true, say = say }
    -- Single's expansion: the camp now stands on the wide land, which every member is sent again
    -- (also when a cheat widened it: the rules say so with extra.expanded)
    if ok == true and (c.action == "Expand" or (type(extra) == "table" and extra.expanded)) then room.land = nil; room.landAll = true end
    if type(extra) == "table" then for k, v in pairs(extra) do result[k] = v end end
    if sale then pl.sale = { run = run, seq = seq, what = sale, result = result } end
    pushRoom(room, result, id)
end

-- The sales ranking (2026-12-02): when a day is settled the owner's best day's sales (S.best) goes to the platform's
-- leaderboard, once a settlement. The best and not the day's own: a poor day must not lower the record, whatever the
-- leaderboard does with a second score. Only the owner of a saved room is ranked; a camp somebody cheated in is not.
-- A call without an answer is not sent again (docs: SetData may end without a callback); the next settlement sends anew.
local function submitRank(room)
    local S = room.S
    if not S.settle then room.rankDay = nil; return end
    if not room.uid or room.nosave or room.rankDay == S.settle.day or S.cheated or S.cheat or (S.best or 0) <= 0 then return end
    local pl = players[room.owner]
    if not pl or pl.room ~= room.key then return end
    room.rankDay = S.settle.day
    local best = math.floor(S.best)
    local ok, why = pcall(function()
        local svc = this.serviceApi.leaderboardService
        if not svc then error("no service") end
        svc:SetData(room.owner, { best }, function(_, success, message)
            pcall(function() this.scriptObject:Log("[FM] RANK sent=" .. tostring(best) .. " success=" .. tostring(success) .. " " .. tostring(message)) end)
        end)
    end)
    if not ok then this.scriptObject:Log("[FM] RANK not sent " .. tostring(why)) end
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    if not rules then return end
    local dt = math.min(deltaTime or 0, .25)
    clock = clock + dt
    local touched = {}
    for id, pl in pairs(players) do
        if clock - (pl.seen or clock) > DROP then
            if pl.room then
                touched[pl.room] = true; away[id] = { room = pl.room, slot = pl.slot, sale = pl.sale }
                local room = rooms[pl.room]
                if room and room.owner == id then room.hostGone = clock; saveRoom(room, "owner dropped") end
            end
            players[id] = nil
            this.scriptObject:Log("[FM] player dropped " .. tostring(id))
        end
    end
    -- a room whose owner has been gone too long is over (the friend goes to the main screen)
    for _, room in pairs(rooms) do
        if room.owner and room.hostGone and clock - room.hostGone > HOST_WAIT then closeRoom(room, "owner gone", "방 주인의 연결이 끊겨 메인 화면으로 돌아왔어요") end
    end
    rec.tick(); tickCamps(); dirTick()
    -- a saved camp the store never answered about
    for uid, entry in pairs(CAMPS) do
        if entry.state == "loading" and clock - (entry.asked or clock) > LOAD_WAIT then entry.token = nil; entry.head = nil; entry.why = "no answer"; campDone(uid, entry, "err") end
    end
    local busy = {}
    for _, pl in pairs(players) do if pl.room then busy[pl.room] = true end end
    for key in pairs(busy) do
        local room = rooms[key]
        if room then
            local S = room.S
            local okT, changed = withSlots(room, function() return rules.Tick(S, dt) end)
            if not okT then changed = false end
            submitRank(room)
            room.beat = room.beat + dt
            if room.uid and not room.nosave and S.rev ~= room.savedRev and (clock - (room.savedAt or 0) > SAVE_EVERY or S.day ~= room.savedDay) then
                room.savedDay = S.day; saveRoom(room, "auto")
            end
            if room.hostGone and not room.hostSaid then room.hostSaid = true; S.say = "방 주인의 연결을 기다리고 있어요" end
            if not room.hostGone then room.hostSaid = nil end
            if changed or touched[key] or room.beat >= BEAT then
                local result
                if S.say then result = { say = S.say, shared = true }; S.say = nil end
                pushRoom(room, result)
            end
        end
    end
end

function this.OnDestroy()
    if this.leaveEvent then pcall(function() this.leaveEvent:RemoveListener(this.OnLeft) end); this.leaveEvent = nil end
    rooms = {}; players = {}; lasts = {}; away = {}
end
