-- Isolated tests of FMServer.lua (its source text, given after "--sources": bash output/tools/luarun/run_fm_server_tests.sh) over a pretend engine: a DataStore that answers
-- later (or with errors, or never), CallOwner recorded per player. For the saved camps and room owners of 2026-12-02.
---@class FMServerTests: MetaTables
---@type FMServerTests: MetaTables
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    function api.Run(f)
        local report = { cases = {}, passed = 0, failed = 0 }
        local function test(name, fn)
            local ok, why = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
            report.cases[#report.cases + 1] = { name = name, passed = ok, reason = tostring(why) }
            if ok then report.passed = report.passed + 1 else report.failed = report.failed + 1 end
        end
        local function eq(a, b) assert(a == b, tostring(a) .. " ~= " .. tostring(b)) end
        local json = require("cjson")
        local function newStore() return { data = {}, mode = "ok", queue = {}, writes = 0 } end
        -- a server on a store (the store outlives the server: a new server on it is a new session)
        local function server(store, real)
            local T = {}
            local out, logs, leaveFn = {}, {}, nil
            local env = setmetatable({
                __CREATOR__ = { new = function() return T end },
                __EX_VARIABLE__ = { bool = function(v) return v end, clientScript = function() return nil end, serverScript = function() return nil end },
                __SERVER_CALL__ = function() end, typeof = function(x) return x end,
                sg = { Type = { string = "string" }, WorldObject = {} } }, { __index = _G })
            local chunk = assert(load(HF_RUNTIME_SOURCES.FMServer, "FMServer", "t", env))
            chunk()
            local ds = {}
            local function later(fn) if store.mode ~= "silent" then store.queue[#store.queue + 1] = fn end end
            function ds:GetAsync(key, cb)
                later(function()
                    if store.mode == "error" then cb(76001, "HTTP 403") elseif store.data[key] == nil then cb(110703, "not found") else cb(1, "ok", store.data[key]) end
                end)
            end
            function ds:SetAsync(key, value, cb)
                later(function()
                    if store.mode == "error" then cb(76001, "HTTP 403") else store.data[key] = value; store.writes = store.writes + 1; cb(1, "ok", value) end
                end)
            end
            T.Client = {}
            T.Rules = { GetLua = function() return f.FMRules end }
            T.scriptObject = { Log = function(_, s) logs[#logs + 1] = s end,
                CallOwner = function(_, _, id, fn, a, b) out[id] = out[id] or {}; table.insert(out[id], { fn = fn, a = a, b = b }) end }
            T.serviceApi = { dataStoreService = { GetDataStore = function() return ds end }, world = { Find = function() return nil end },
                -- real = true: the real game (not the Creator Editor)
                platformService = { isEditor = not real },
                -- the project's DataTable "CheatUsers": one row per account that may cheat in the real game
                dataTableService = { GetSheet = function(_, key)
                    -- store.sheets: balance tables of this project, { [key] = { [row ID] = { [column] = value } } }
                    local rows = store.sheets and store.sheets[key]
                    if rows then
                        return true, { GetIdList = function() local l = {}; for id in pairs(rows) do l[#l + 1] = id end; table.sort(l); return l end,
                            GetRecord = function(_, id) return rows[id] ~= nil, rows[id] end }
                    end
                    if key ~= "CheatUsers" or real == "notable" then return false, nil end
                    return true, { GetIdList = function() return { "250705589", " 777 " } end }
                end },
                inGameProductsService = {
                    RegisterPurchasedCallback = function(_, fn) store.buy = fn end,
                    GetPurchaseHistory = function(_, id, pid, cb) store.asked = (store.asked or 0) + 1; later(function()
                        if store.shopErr then cb(5, "no") else cb(1, "ok", id, { productId = pid, purchased = (store.bought or {})[pid] == true }) end end) end },
                leaderboardService = { SetData = function(_, id, list, cb) store.ranks = store.ranks or {}; table.insert(store.ranks, { id = id, v = list[1], n = #list }); cb(id, true, "OK") end },
                playerService = { OnPlayerLeave = { AddListener = function(_, fn) leaveFn = fn end, RemoveListener = function() end } } }
            T.OnStart()
            local X = { T = T, logs = logs, seq = 0 }
            function X.flush() local n = 0; while #store.queue > 0 and n < 500 do local fn = table.remove(store.queue, 1); fn(); n = n + 1 end end
            function X.as(p) T.callerPlayer = p end
            function X.hello(p) X.as(p); T.Hello() end
            function X.cmd(p, c) X.as(p); X.seq = X.seq + 1; c.id = X.seq; T.Command(json.encode(c)); X.flush(); return X.seq end
            function X.move(p, x) X.as(p); T.Move(json.encode({ x = x, y = .5, face = 1, carry = false })) end
            function X.look(p, s) X.as(p); T.Look(s); X.flush() end
            function X.run(seconds, alive) local t = 0; while t < seconds do for _, p in ipairs(alive or {}) do X.move(p, .1 + (t % 1) * .1) end; T.OnUpdate(.2); X.flush(); t = t + .2 end end
            function X.left(p) leaveFn(p) end
            -- a recorded Snapshot's payload, pieces put together
            local function whole(list, i)
                local m = json.decode(list[i].a)
                if m.parts then
                    local parts = {}
                    for j = 1, i - 1 do local o = list[j]; if o.fn == "Part" then local sid, k = o.a:match("^(%d+):(%d+):"); if sid == tostring(m.parts) then parts[tonumber(k)] = o.b end end end
                    m = json.decode(table.concat(parts))
                end
                return m
            end
            -- the latest Snapshot of a player: payload and result
            function X.last(p)
                local list = out[p.id] or {}
                for i = #list, 1, -1 do if list[i].fn == "Snapshot" then return whole(list, i), json.decode(list[i].b or "{}") end end
            end
            -- the latest result that answers request seq, and its payload
            function X.reply(p, seq)
                local list = out[p.id] or {}
                for i = #list, 1, -1 do if list[i].fn == "Snapshot" then local r = json.decode(list[i].b or "{}"); if r.id == seq then return r, whole(list, i) end end end
            end
            -- was the player told, after the n-th message to them, that the room is over?
            function X.count(p) return #(out[p.id] or {}) end
            function X.closedSince(p, n)
                local list = out[p.id] or {}
                for i = n + 1, #list do if list[i].fn == "Snapshot" and json.decode(list[i].b or "{}").closed then return json.decode(list[i].a).menu ~= nil end end
                return false
            end
            function X.log(pat) for _, s in ipairs(logs) do if s:find(pat) then return s end end end
            return X
        end
        local P1, P2 = { id = 11, userId = 1001 }, { id = 22, userId = 2002 }
        local CAT1, CAT2 = "3|06|hat_straw|-|cloth_apron|-|tool_pan", "7|11|-|glasses_sun|-|bag_backpack|-"

        test("the main screen learns whether there is a saved camp; 이어하기 without one asks for a new game", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); local m = X.last(P1); eq(m.menu.save, "?")
            X.flush(); m = X.last(P1); eq(m.menu.save, false)
            local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" }))
            eq(r.ok, false); eq(r.need, "none")
            eq(next(store.data), nil)
        end)
        test("새 게임 starts and saves a camp; 이어하기 in a later session brings it back; 새 게임 again asks first", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.flush()
            local r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new" }))
            eq(r.ok, true); eq(r.entered, true); eq(m.gm, "single"); eq(m.s.day, 1)
            assert(store.data["c_1001"], "no head written"); assert(X.log("CAMP saved 1001"), "no save log")
            X.cmd(P1, { action = "Cheat", op = "lumber" }); X.cmd(P1, { action = "Cheat", op = "lumber" })
            X.run(50, { P1 })
            local saved = json.decode(f.FMRules.Create().SaveJoin(store.data["c_1001"], (function() local h = f.FMRules.Create().SaveHead(store.data["c_1001"]); local t = {}; for i = 1, h.n do t[i] = store.data["c_1001_" .. h.slot .. "_" .. i] end; return t end)()))
            eq(saved.inv.wood, 20)
            -- a new session (a new server on the same store)
            local Y = server(store)
            Y.hello(P1); Y.flush(); m = Y.last(P1); eq(type(m.menu.save), "table"); eq(m.menu.save.day, 1)
            r = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "single", how = "new" }))
            eq(r.ok, false); eq(r.need, "confirm"); eq(r.day, 1)
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "single", how = "continue" }))
            eq(r.ok, true); eq(m.s.inv.wood, 20); eq(m.s.gm, "single")
            -- and a third: 새 게임, sure
            local Z = server(store)
            Z.hello(P1); Z.flush()
            r, m = Z.reply(P1, Z.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true }))
            eq(r.ok, true); eq(m.s.inv.wood, 0)
            local W = server(store); W.hello(P1); W.flush()
            r, m = W.reply(P1, W.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(m.s.inv.wood, 0)
        end)
        test("같이하기: the room is the owner's saved camp, the friend plays in it, only the owner's camp is saved", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.flush(); X.look(P1, CAT1)
            X.cmd(P1, { action = "Enter", gm = "single", how = "new" }); X.cmd(P1, { action = "Cheat", op = "lumber" })
            X.cmd(P1, { action = "Leave" })
            local m = X.last(P1); eq(type(m.menu.save), "table")
            local r; r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            eq(r.ok, true); eq(m.gm, "multi"); eq(m.s.gm, "multi"); eq(m.s.inv.wood, 10); assert(#m.code == 4)
            local code = m.code
            X.hello(P2); X.flush(); X.look(P2, CAT2)
            local r2, m2 = X.reply(P2, X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = code }))
            eq(r2.ok, true); eq(m2.s.inv.wood, 10); eq(#m2.pl, 2)
            -- the friend changes the camp
            X.cmd(P2, { action = "Cheat", op = "lumber" })
            -- the owner leaves: the friend is at the main screen too, told why; the room is gone
            X.cmd(P1, { action = "Leave" })
            local mm, rr = X.last(P2); assert(mm.menu, "friend not at the main screen"); eq(rr.closed, true); assert(rr.say and #rr.say > 0)
            r2 = X.reply(P2, X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = code })); eq(r2.ok, false)
            eq(store.data["c_2002"], nil)
            -- the owner's camp has what the friend did, as a camp of one again
            local rc, mc = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" }))
            eq(rc.ok, true); eq(mc.s.inv.wood, 20); eq(mc.s.gm, "single")
            -- a friend leaving does not end the room
            X.cmd(P1, { action = "Leave" })
            r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code }); X.cmd(P2, { action = "Leave" })
            mm = X.last(P1); assert(mm.s, "owner thrown out by the friend leaving"); eq(#mm.pl, 1)
        end)
        test("같이하기 without a saved camp starts a new one and saves it as the owner's", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.flush(); X.look(P1, CAT1)
            local r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            eq(r.ok, true); eq(m.s.gm, "multi"); assert(r.say and r.say:find("새 캠핑장"), "no line")
            assert(store.data["c_1001"], "not saved")
        end)
        test("an owner who leaves the game or is gone too long ends the room for the friend", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.hello(P2); X.flush(); X.look(P1, CAT1); X.look(P2, CAT2)
            local _, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })
            X.left(P1); X.flush()
            local mm, rr = X.last(P2); assert(mm.menu); eq(rr.closed, true)
            -- silent owner: dropped after 10 s, waited for 30 s more
            X.hello(P1); X.flush()
            _, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })
            X.run(25, { P2 }); mm = X.last(P2); assert(mm.s, "closed too early")
            -- the owner comes back in time: the room goes on
            X.move(P1, .3); X.run(45, { P1, P2 }); mm = X.last(P2); assert(mm.s, "closed although the owner came back")
            local n0 = X.count(P2); X.run(45, { P2 }); eq(X.closedSince(P2, n0), true); mm = X.last(P2); assert(mm.menu, "not at the main screen")
            -- the friend leaving the game does not end it
            X.hello(P1); X.flush()
            _, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })
            X.left(P2); mm = X.last(P1); assert(mm.s); eq(#mm.pl, 1)
        end)
        test("a store that answers with errors: nothing is taken for 'no camp'; the session still plays", function()
            local store = newStore(); store.data["c_1001"] = "2|0|1|2|3"; store.mode = "error"
            local X = server(store)
            X.hello(P1); X.flush(); local m = X.last(P1); eq(m.menu.save, "?")
            local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(r.ok, false); eq(r.need, nil); assert(r.say)
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new" })); eq(r.ok, false); eq(r.need, "unsure")
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true)
            X.cmd(P1, { action = "Cheat", op = "lumber" }); X.cmd(P1, { action = "Leave" })
            local rc, mc = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(rc.ok, true); eq(mc.s.inv.wood, 10)
            eq(store.data["c_1001"], "2|0|1|2|3")
            -- a store that never answers: the wait ends
            local st2 = newStore(); st2.mode = "silent"; local Y = server(st2)
            Y.hello(P1); local seq = Y.cmd(P1, { action = "Enter", gm = "single", how = "continue" }); eq(Y.reply(P1, seq), nil)
            Y.run(10, { P1 }); r = Y.reply(P1, seq); eq(r.ok, false); assert(r.say)
            -- a broken save
            local st3 = newStore(); st3.data["c_1001"] = "2|0|1|2|3"; st3.data["c_1001_0_1"] = "{}"; local Z = server(st3)
            Z.hello(P1); Z.flush(); r = Z.reply(P1, Z.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(r.ok, false)
        end)
        test("the test Scenes' rooms are never saved", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.flush()
            local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "own", demo = true })); eq(r.ok, true)
            X.cmd(P1, { action = "Cheat", op = "lumber" }); X.run(60, { P1 }); X.cmd(P1, { action = "Leave" })
            eq(next(store.data), nil)
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create", demo = true })); eq(r.ok, true); eq(next(store.data), nil)
            -- without the demo mark the old ways in are refused
            X.cmd(P1, { action = "Leave" })
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "own" })); eq(r.ok, false)
        end)
        -- 2026-12-02, later: the cat is made on the way into a new game and saved with the camp; a room of two needs a cat
        test("새 게임 asks, then waits for the cat; the cat is saved with the camp and comes back with it", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.flush()
            local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", ask = true }))
            eq(r.ok, false); eq(r.need, "look"); eq(next(store.data), nil)
            X.look(P1, CAT1)
            local m; r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true }))
            eq(r.ok, true); eq(m.s.look, nil)
            local R = f.FMRules.Create(); local h = R.SaveHead(store.data["c_1001"])
            eq(json.decode(R.SaveJoin(h, { store.data["c_1001_" .. h.slot .. "_1"] })).look, CAT1)
            -- with a saved camp it asks to confirm first, as before
            X.cmd(P1, { action = "Leave" })
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", ask = true })); eq(r.need, "confirm")
            -- a later session in which only the camp can be read (the look's own key is gone): the cat comes from the camp
            store.data["look_1001"] = nil
            local Y = server(store); Y.hello(P1); Y.flush()
            Y.hello(P1); m = Y.last(P1); eq(m.look, CAT1)
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(r.ok, true); eq(m.look, CAT1); eq(m.s.look, nil)
            -- the cat changed for a new game replaces the saved one
            Y.cmd(P1, { action = "Leave" }); Y.look(P1, CAT2)
            Y.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })
            h = R.SaveHead(store.data["c_1001"]); eq(json.decode(R.SaveJoin(h, { store.data["c_1001_" .. h.slot .. "_1"] })).look, CAT2)
        end)
        test("같이하기: a player without a cat makes one first; a cat made before or saved with a camp is used as it is", function()
            local store = newStore(); local X = server(store)
            X.hello(P1); X.hello(P2); X.flush()
            -- the owner has no cat either: asked before the room is made
            local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); eq(r.ok, false); eq(r.need, "look")
            X.look(P1, CAT1)
            local m; r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); eq(r.ok, true)
            local code = m.code
            -- the friend has none: not in the room yet
            r = X.reply(P2, X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = code })); eq(r.ok, false); eq(r.need, "look")
            m = X.last(P1); eq(#m.pl, 1)
            X.look(P2, CAT2)
            r, m = X.reply(P2, X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = code })); eq(r.ok, true); eq(#m.pl, 2)
            local seen = {}; for _, o in ipairs(m.pl) do seen[o.id] = o.look end
            eq(seen["11"], CAT1); eq(seen["22"], CAT2)
            -- the owner's camp keeps the owner's cat, not the friend's
            X.cmd(P1, { action = "Leave" })
            local R = f.FMRules.Create(); local h = R.SaveHead(store.data["c_1001"])
            eq(json.decode(R.SaveJoin(h, { store.data["c_1001_" .. h.slot .. "_1"] })).look, CAT1)
            -- a later session: the friend's cat (made last time) and the owner's (saved) are there without asking
            local Y = server(store); Y.hello(P1); Y.hello(P2); Y.flush()
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); eq(r.ok, true)
            r, m = Y.reply(P2, Y.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })); eq(r.ok, true)
            seen = {}; for _, o in ipairs(m.pl) do seen[o.id] = o.look end
            eq(seen["11"], CAT1); eq(seen["22"], CAT2)
            -- a friend whose cat is only in their own saved camp
            local st2 = newStore(); local Z = server(st2); Z.hello(P2); Z.flush(); Z.look(P2, CAT2)
            Z.cmd(P2, { action = "Enter", gm = "single", how = "new", sure = true }); Z.cmd(P2, { action = "Leave" })
            st2.data["look_2002"] = nil
            local W = server(st2); W.hello(P1); W.hello(P2); W.flush(); W.look(P1, CAT1)
            r, m = W.reply(P1, W.cmd(P1, { action = "Enter", gm = "multi", how = "create" }))
            r, m = W.reply(P2, W.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })); eq(r.ok, true)
            seen = {}; for _, o in ipairs(m.pl) do seen[o.id] = o.look end; eq(seen["22"], CAT2)
        end)
        -- 2026-12-02: cheats in the real game are for the listed accounts only
        test("in the real game only a listed account may cheat; in the Editor everyone may", function()
            local ADMIN = { id = 33, userId = 250705589 }
            local store = newStore(); local X = server(store, true)
            X.hello(P1); X.hello(ADMIN); X.flush()
            local m = X.last(P1); eq(m.adm, nil); eq(m.open, nil)
            m = X.last(ADMIN); eq(m.adm, true)
            -- an ordinary player: no mark, every cheat command refused, the test ways in too
            local r; r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true); eq(m.adm, nil)
            r, m = X.reply(P1, X.cmd(P1, { action = "Cheat", op = "lumber" })); eq(r.ok, false); eq(m.s.inv.wood, 0)
            r = X.reply(P1, X.cmd(P1, { action = "Reset" })); eq(r.ok, false)
            r = X.reply(P1, X.cmd(P1, { action = "CheatSave" })); eq(r.ok, false)
            assert(X.log("cheat refused Cheat from 1001"), "no refusal logged")
            X.cmd(P1, { action = "Leave" })
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "own", demo = true })); eq(r.ok, false)
            -- the listed account: marked, and it works
            r, m = X.reply(ADMIN, X.cmd(ADMIN, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true); eq(m.adm, true)
            r, m = X.reply(ADMIN, X.cmd(ADMIN, { action = "Cheat", op = "lumber" })); eq(r.ok, true); eq(m.s.inv.wood, 10)
            -- a friend in the listed account's room is not marked and cannot cheat there
            X.cmd(ADMIN, { action = "Leave" }); X.look(ADMIN, CAT1); X.look(P1, CAT2)
            r, m = X.reply(ADMIN, X.cmd(ADMIN, { action = "Enter", gm = "multi", how = "create" }))
            r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "join", code = m.code })); eq(r.ok, true); eq(m.adm, nil)
            r, m = X.reply(P1, X.cmd(P1, { action = "Cheat", op = "lumber" })); eq(r.ok, false); eq(m.s.inv.wood, 10)
            -- a row's ID is taken without its spaces
            local SP = { id = 44, userId = 777 }; X.hello(SP); X.flush(); m = X.last(SP); eq(m.adm, true)
            assert(X.log("table CheatUsers accounts=2"), "table not read")
            -- no table: nobody is listed
            local N = server(newStore(), "notable"); N.hello(ADMIN); N.flush(); m = N.last(ADMIN); eq(m.adm, nil)
            r = N.reply(ADMIN, N.cmd(ADMIN, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true)
            r = N.reply(ADMIN, N.cmd(ADMIN, { action = "Cheat", op = "lumber" })); eq(r.ok, false)
            -- the Editor: anyone, and no mark is needed there
            local Y = server(newStore()); Y.hello(P1); Y.flush()
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(m.adm, nil)
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Cheat", op = "lumber" })); eq(r.ok, true); eq(m.s.inv.wood, 10)
        end)
        -- 2026-12-21: Features.csv row Cheat picks who has the cheats: 0 nobody, 1 the listed accounts (and the Editor), 2 everyone
        test("the Features row Cheat: 0 hides the cheats from everyone, 2 gives them to everyone, the test ways in stay listed only", function()
            local ADMIN = { id = 33, userId = 250705589 }
            local function at(mode, real)
                local store = newStore(); store.sheets = { Features = { Cheat = { On = mode } } }
                local X = server(store, real); X.hello(P1); X.hello(ADMIN); X.flush(); return X
            end
            -- 2: an ordinary player in the real game is marked and may cheat, but gets no test ways in
            local X = at(" 2 ", true); local m = X.last(P1); eq(m.adm, true); eq(m.open, nil)
            assert(X.log("Features Cheat mode=2"), "mode not read")
            local r; r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true); eq(m.adm, true)
            r, m = X.reply(P1, X.cmd(P1, { action = "Cheat", op = "lumber" })); eq(r.ok, true); eq(m.s.inv.wood, 10)
            X.cmd(P1, { action = "Leave" })
            r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "own", demo = true })); eq(r.ok, false)
            -- 0: not even the listed account, nor anyone in the Editor
            X = at("0", true); m = X.last(ADMIN); eq(m.adm, nil)
            r = X.reply(ADMIN, X.cmd(ADMIN, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true)
            r = X.reply(ADMIN, X.cmd(ADMIN, { action = "Cheat", op = "lumber" })); eq(r.ok, false)
            X = at("0"); X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })
            r = X.reply(P1, X.cmd(P1, { action = "Cheat", op = "lumber" })); eq(r.ok, false)
            -- 1: as before, the listed account only
            X = at("1", true); eq(X.last(P1).adm, nil); eq(X.last(ADMIN).adm, true)
        end)
        -- 2026-12-02: the numbers of the game are the project's DataTables, read when the rules are made
        test("the balance tables are read from the project's DataTables and reach the camp; what cannot be read keeps its default", function()
            local store = newStore()
            store.sheets = { General = { shift = { Value = "90" }, wait = { Value = "abc" } }, Recipes = { [" soup "] = { Price = 33 } } }
            local X = server(store); X.hello(P1); X.flush()
            assert(X.log("tables: read Recipes=1 General=2"), "tables not read")
            assert(X.log("not read %(default numbers%): Stars Gathering Tools Buildings Decor Peddler"), "missing tables not named")
            assert(X.log("refused: General%.wait=abc"), "refused value not named")
            local r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(r.ok, true)
            eq(m.s.ui.shift, 90); eq(m.cfg.v2.recipes.soup.price, 33); eq(m.cfg.v2.wait, 45)
            -- no such tables: the rules' own numbers
            local Y = server(newStore()); Y.hello(P1); Y.flush()
            assert(Y.log("tables: read none"), "no line about the tables")
            r, m = Y.reply(P1, Y.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })); eq(m.s.ui.shift, 75)
        end)

        test("a settled day sends the owner's best sales to the ranking once; a cheated camp is not sent", function()
            local function seed(change)
                local store = newStore(); local R = f.FMRules.Create()
                local S = R.New("single"); S.best = 77; S.settle = { day = 1, shift = 40, guests = 2, thrown = 0 }
                if change then change(S) end
                local head, parts = R.SavePack(json.encode(S), "0", 6000)
                store.data["c_1001"] = head
                for i, t in ipairs(parts) do store.data["c_1001_0_" .. i] = t end
                local X = server(store); X.hello(P1); X.flush()
                local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(r.ok, true)
                return X, store
            end
            local X, store = seed(); X.run(3, { P1 })
            eq(#store.ranks, 1); eq(store.ranks[1].id, 11); eq(store.ranks[1].v, 77); eq(store.ranks[1].n, 1)
            X.cmd(P1, { action = "NextDay" }); X.run(2, { P1 }); eq(#store.ranks, 1)
            X, store = seed(function(S) S.cheated = true end); X.run(2, { P1 }); eq(store.ranks, nil)
            X, store = seed(function(S) S.best = 0 end); X.run(2, { P1 }); eq(store.ranks, nil)
            -- cheating marks the camp, and the mark is saved with it
            X, store = seed(function(S) S.settle = nil end)
            X.cmd(P1, { action = "Cheat", op = "lumber" }); X.cmd(P1, { action = "Leave" })
            local _, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = "continue" })); eq(m.s.cheated, true)
        end)
        -- 2026-12-02: settings and the player's own record
        test("settings are saved per account and come back in the next session; nonsense is refused", function()
            local store = newStore(); local X = server(store); X.hello(P1); X.flush()
            local m = X.last(P1); eq(m.set, nil)
            local function prefs(Z, p, s) Z.as(p); Z.T.Prefs(s) end
            for _, bad in ipairs({ "101|0", "x|1", "5", "-1|5", "1|2|3", "", "1|2|2222222222222", "1|2|22222222222224", "1|2|222222222222222" }) do prefs(X, P1, bad) end
            X.run(5, { P1 }); eq(store.data["set_1001"], nil)
            local n = store.writes; prefs(X, P1, "0|35"); prefs(X, P1, "70|35"); X.run(5, { P1 })
            eq(store.data["set_1001"], "70|35"); eq(store.writes, n + 1)
            local Y = server(store); Y.hello(P1); Y.flush(); Y.hello(P1); m = Y.last(P1); eq(m.set, "70|35")
            Y.hello(P2); Y.flush(); m = Y.last(P2); eq(m.set, nil)
            -- (the light effects are a third part: seven by day, seven by night)
            prefs(Y, P2, "70|35|01230120000003"); Y.run(5, { P2 }); eq(store.data["set_2002"], "70|35|01230120000003")
            -- changed and left at once: still saved; changed before the saved one was read: the change stays
            prefs(Y, P1, "100|0"); Y.left(P1); Y.flush(); eq(store.data["set_1001"], "100|0")
            local Z = server(store); Z.hello(P1); prefs(Z, P1, "35|35"); Z.run(5, { P1 }); eq(store.data["set_1001"], "35|35")
        end)
        test("the record keeps the best over all camps, counts a camp once, and is not written when it could not be read or after cheats", function()
            local R = f.FMRules.Create()
            local function put(store, change)
                local S = R.New("single"); change(S)
                local head, parts = R.SavePack(json.encode(S), "0", 6000)
                store.data["c_1001"] = head
                for i, t in ipairs(parts) do store.data["c_1001_0_" .. i] = t end
            end
            local function play(store, how)
                local X = server(store); X.hello(P1); X.flush()
                local r = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = how or "continue", sure = true })); eq(r.ok, true)
                X.run(1, { P1 }); return X
            end
            local function ask(X) X.run(2, { P1 }); X.as(P1); X.T.Record(); return X.last(P1).rec end
            local store = newStore()
            put(store, function(S) S.best = 90; S.day = 4; S.star = 3; S.served = { soup = 5, fish = 2 } end)
            -- an old camp (no id) is recorded, and only once however often it is played
            local X = play(store); X.cmd(P1, { action = "Leave" }); X = play(store)
            local r = ask(X); eq(r.state, "ok"); eq(r.best, 90); eq(r.served, 7); eq(r.day, 4); eq(r.star, 3); eq(r.ends, 0)
            -- a new game: nothing is lost, the new camp adds to it
            X.cmd(P1, { action = "Leave" }); X = play(store, "new"); r = ask(X); eq(r.best, 90); eq(r.served, 7); eq(r.day, 4)
            X.cmd(P1, { action = "Leave" })
            local h = R.SaveHead(store.data["c_1001"]); local t = {}; for i = 1, h.n do t[i] = store.data["c_1001_" .. h.slot .. "_" .. i] end
            local saved = json.decode(R.SaveJoin(h, t))
            assert(saved.campId and saved.campId ~= "old", "new camp without an id")
            put(store, function(S) S.campId = saved.campId; S.best = 40; S.served = { soup = 3 }; S.star = 5; S.ended = true end)
            X = play(store); r = ask(X); eq(r.best, 90); eq(r.served, 10); eq(r.star, 5); eq(r.ends, 1)
            local n = store.data["rec_1001"]; X.run(100, { P1 }); eq(store.data["rec_1001"], n)
            -- a cheated camp adds nothing
            put(store, function(S) S.campId = "c"; S.best = 999; S.cheated = true end); X = play(store); r = ask(X); eq(r.best, 90)
            -- a player without a record
            local Y = server(newStore()); Y.hello(P2); Y.flush(); Y.as(P2); Y.T.Record(); r = Y.last(P2).rec; eq(r.state, "ok"); eq(r.best, 0)
            -- broken record: left alone, and said to be unreadable
            store.data["rec_1001"] = "broken"; put(store, function(S) S.campId = "d"; S.best = 5 end)
            X = play(store); r = ask(X); eq(r.state, "err"); eq(store.data["rec_1001"], "broken")
        end)
        -- 2026-12-02: the gem shop
        test("gem shop: what was bought is asked of the platform, only the owner's bought things are put down, unbought wear is taken off", function()
            local store = newStore()
            store.sheets = { Products = { hat_flower = { ProductId = "p1", Kind = "cat", Name = "꽃" }, camp_bush = { ProductId = "p2", Kind = "camp", Name = "덤불" }, camp_rocks = { ProductId = "-", Kind = "camp", Name = "바위" } } }
            local X = server(store, "real"); X.hello(P1); X.flush()
            local m = X.last(P1); eq(m.shop.camp_bush.own, false); eq(m.shop.camp_bush.pid, "p2"); eq(m.shop.camp_rocks.pid, ""); eq(store.asked, 2)
            -- unbought wear is taken off, free wear stays
            X.look(P1, "3|06|hat_flower|-|cloth_apron|-|tool_pan"); X.hello(P1); m = X.last(P1); eq(m.look, "3|06|-|-|cloth_apron|-|tool_pan")
            X.cmd(P1, { action = "Enter", gm = "single", how = "new", sure = true })
            X.cmd(P1, { action = "SkipGuide" })
            local put = { action = "Place", type = "camp_bush", x = .5, y = .9, gem = true }
            local r = X.reply(P1, X.cmd(P1, put)); eq(r.ok, false); assert(r.say:find("보석 상점"), r.say)
            -- a failed purchase gives nothing, a good one does (twice is once), another player gets nothing
            store.buy(7, "no", 11, "p2"); r = X.reply(P1, X.cmd(P1, put)); eq(r.ok, false); assert(r.say:find("보석 상점"))
            store.buy(1, "ok", 11, "p2"); store.buy(1, "ok", 11, "p2"); m = X.last(P1); eq(m.shop.camp_bush.own, true); eq(m.shop.hat_flower.own, false)
            r = X.reply(P1, X.cmd(P1, put)); assert(not (r.say or ""):find("보석 상점"), r.say)
            X.hello(P2); X.flush(); m = X.last(P2); eq(m.shop.camp_bush.own, false)
            r = X.reply(P1, X.cmd(P1, { action = "CheatShop" })); eq(r.ok, false)
            -- the next session: the history brings it back
            store.bought = { p1 = true, p2 = true }
            local Y = server(store, "real"); Y.hello(P1); Y.flush(); m = Y.last(P1); eq(m.shop.camp_bush.own, true); eq(m.shop.hat_flower.own, true)
            Y.look(P1, "3|06|hat_flower|-|cloth_apron|-|tool_pan"); Y.hello(P1); m = Y.last(P1); eq(m.look, "3|06|hat_flower|-|cloth_apron|-|tool_pan")
            -- a failed history: asked again after a while only
            store.shopErr = true; store.asked = 0
            local Z = server(store, "real"); Z.hello(P1); Z.flush(); Z.hello(P1); Z.flush(); eq(store.asked, 2)
            store.shopErr = nil; Z.run(31, { P1 }); Z.hello(P1); Z.flush(); m = Z.last(P1); eq(m.shop.camp_bush.own, true)
        end)
        test("gem shop: the rules put a bought decoration down for free, before the ending, without mood", function()
            local R = f.FMRules.Create(); local S = R.New("single"); S.builds.workshop = true; S.tut = 99
            local before, coins = R.Mood(S), S.coins
            eq(R.Locked(S, "camp_bush"), false); eq(R.Locked(S, "fence"), true)
            local ok, say = R.Command(S, { action = "Place", type = "camp_bush", x = .5, y = .9 }); eq(ok, false)
            ok, say = R.Command(S, { action = "Place", type = "camp_bush", x = .5, y = .9, gem = true }); assert(ok, tostring(say))
            eq(R.Mood(S), before); eq(S.coins, coins)
        end)
        test("QA B11 B12 (2026-12-24): a friend in the north or on the cape is shown there; Free finds the only free ground, in the north", function()
            local X = server(newStore()); X.hello(P1); X.flush(); X.look(P1, CAT1)
            local r, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); X.hello(P2); X.flush(); X.look(P2, CAT2)
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code })
            X.as(P1); X.T.Move(json.encode({ x = 1.2, y = -.5, face = 1, carry = false })); X.run(3, { P2 }); local seen
            for _, q in ipairs(X.last(P2).pl) do if tostring(q.id) == "11" then seen = math.abs(q.x - 1.2) + math.abs(q.y + .5) < 1e-6 end end
            assert(seen, "shown somewhere else")
            local rules = X.T.Rules.GetLua(); local create = rules.Create; local Y
            rules.Create = function(...) local R = create(...); R.WhyNot = function(_, _, x, y) if y < -.3 and x > .9 then return nil end; return "no" end; return R end
            Y = server(newStore()); Y.hello(P1); Y.flush(); Y.look(P1, CAT1); Y.cmd(P1, { action = "Enter", gm = "single", how = "new" })
            local q = Y.reply(P1, Y.cmd(P1, { action = "Free", type = "table", x = -.5, y = 1.5, dx = .025, dy = 32 / 720 })); rules.Create = create
            eq(q.ok, true); assert(q.y < -.3 and q.x > .9)
        end)
        test("selling to the peddler: a request that comes in twice sells once; the friend sells into the camp's one purse", function()
            local X = server(newStore()); X.hello(P1); X.flush(); X.look(P1, CAT1)
            local _, m = X.reply(P1, X.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); X.hello(P2); X.flush(); X.look(P2, CAT2)
            X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code }); X.cmd(P1, { action = "SkipGuide" })
            X.cmd(P1, { action = "Cheat", op = "flag", key = "peddler" }); for _ = 1, 3 do X.cmd(P1, { action = "Cheat", op = "mats" }) end
            local s = X.last(P1).s; local fish, coins = s.inv.fish, s.coins; assert(fish >= 8, "no fish")
            -- the same words again (same number): the same answer, nothing sold
            local function raw(p, c) X.as(p); X.T.Command(json.encode(c)); X.flush(); return X.last(p) end
            local seq = X.cmd(P1, { action = "SellPed", item = "fish", n = 2 }); local r = X.reply(P1, seq); eq(r.ok, true); eq(r.got, 12)
            for _ = 1, 3 do local q, a = raw(P1, { id = seq, action = "SellPed", item = "fish", n = 2 }); eq(a.id, seq); eq(a.ok, true); eq(a.got, 12); eq(q.s.inv.fish, fish - 2); eq(q.s.coins, coins + 12) end
            -- the same number with something else in it, an older number, and none at all: refused
            for _, c in ipairs({ { id = seq, item = "fish", n = 3 }, { id = seq - 1, item = "fish", n = 2 }, { item = "fish", n = 2 } }) do c.action = "SellPed"; local q, a = raw(P1, c); eq(a.ok, false); eq(q.s.inv.fish, fish - 2); eq(q.s.coins, coins + 12) end
            -- a new number is a new sale; the friend's too, out of the same bag into the same purse, and both see it
            eq(X.reply(P1, X.cmd(P1, { action = "SellPed", item = "fish", n = 1 })).ok, true)
            -- the app started again counts its requests from 1 (another run): no old request, a new sale; again: the same answer
            for _ = 1, 2 do local q, a = raw(P1, { id = 1, run = "b", action = "SellPed", item = "fish", n = 1 }); eq(a.ok, true); eq(q.s.inv.fish, fish - 4); eq(q.s.coins, coins + 24) end
            eq(X.reply(P2, X.cmd(P2, { action = "SellPed", item = "fish", n = 2 })).ok, true)
            for _, p in ipairs({ P1, P2 }) do s = X.last(p).s; eq(s.inv.fish, fish - 6); eq(s.coins, coins + 36); eq(s.ui.sell.left, 0) end
            r = X.reply(P1, X.cmd(P1, { action = "SellPed", item = "clam", n = 1 })); eq(r.ok, false); assert(r.say:find("더 사지 않아요"))
            -- a player who was away for a while: the old request is still known
            X.run(40, { P1 }); X.hello(P2); X.flush(); local q, a = raw(P2, { id = seq + 2, action = "SellPed", item = "fish", n = 2 }); eq(a.ok, true); eq(q.s.inv.fish, fish - 6); eq(q.s.coins, coins + 36)
        end)
        test("attendance: once a day into the own camp; nothing before the record is read, nothing when it cannot be kept", function()
            local store = newStore(); local X = server(store)
            local function enter(X, p) X.hello(p); X.flush(); X.look(p, CAT1); eq(X.reply(p, X.cmd(p, { action = "Enter", gm = "single", how = "new", sure = true })).ok, true) end
            local function ask(X, p) return X.reply(p, X.cmd(p, { action = "Attend" })) end
            enter(X, P1); eq(ask(X, P1).ok, false)   -- (in the guide)
            X.cmd(P1, { action = "SkipGuide" }); local c0 = X.last(P1).s.coins
            store.mode = "error"; eq(ask(X, P1).ok, false); eq(store.data["att_1001"], nil); X.run(5, { P1 })
            eq(ask(X, P1).ok, false); store.mode = nil; X.run(5, { P1 }); ask(X, P1)   -- (read again, then given)
            if not store.data["att_1001"] then eq(ask(X, P1).ok, true) end
            X.as(P1); local s; for _, m in ipairs({ X.last(P1) }) do s = m.s or s end
            assert(store.data["att_1001"]:match("^1|%d+|1$")); eq(ask(X, P1).ok, false); assert(store.data["att_1001"]:match("|1$"))
            -- yesterday's record: the second present; a broken one is left alone
            local d = tonumber(store.data["att_1001"]:match("^1|(%d+)")); store.data["att_1001"] = "1|" .. (d - 1) .. "|1"
            X = server(store); enter(X, P1); X.cmd(P1, { action = "SkipGuide" }); eq(ask(X, P1).ok, true); eq(store.data["att_1001"], "1|" .. d .. "|2")
            store.data["att_1001"] = "x"; X = server(store); enter(X, P1); X.cmd(P1, { action = "SkipGuide" }); eq(ask(X, P1).ok, false); eq(store.data["att_1001"], "x")
        end)
        -- 2026-12-30: which server a camp is open on, failed writes tried again
        local function reach(X, how) X.hello(P1); X.flush(); return X.reply(P1, X.cmd(P1, { action = "Enter", gm = "single", how = how })) end
        test("a camp played further on another server comes back as it is there, not as this server remembers it", function()
            local store = newStore(); local A = server(store); reach(A, "new")
            A.cmd(P1, { action = "Cheat", op = "lumber" }); A.cmd(P1, { action = "Leave" }); A.left(P1); A.flush()
            local B = server(store); local _, m = reach(B, "continue"); eq(m.s.inv.wood, 10)
            B.cmd(P1, { action = "Cheat", op = "lumber" }); B.cmd(P1, { action = "Leave" }); B.left(P1); B.flush()
            local r; r, m = reach(A, "continue"); eq(r.ok, true); eq(m.s.inv.wood, 20)
            A.run(60, { P1 }); A.cmd(P1, { action = "Leave" })
            _, m = reach(server(store), "continue"); eq(m.s.inv.wood, 20)
        end)
        test("a room left open on another server never writes over the camp opened later; it ends and says why", function()
            local store = newStore(); local A = server(store); reach(A, "new"); A.cmd(P1, { action = "Cheat", op = "lumber" }); A.run(50, { P1 })
            local B = server(store); reach(B, "continue")
            B.cmd(P1, { action = "Cheat", op = "lumber" }); B.cmd(P1, { action = "Leave" })
            A.cmd(P1, { action = "Cheat", op = "lumber" }); A.cmd(P1, { action = "Cheat", op = "lumber" }); A.run(50, { P1 })
            local mm, rr = A.last(P1); assert(mm.menu, "still in the old room"); assert(A.log("goes on elsewhere"))
            local _, m = reach(server(store), "continue"); eq(m.s.inv.wood, 20)
        end)
        test("the same account on a second connection: the first room is saved and ends, the second goes on with it", function()
            local store = newStore(); local X = server(store); reach(X, "new"); X.cmd(P1, { action = "Cheat", op = "lumber" })
            local P1b = { id = 12, userId = 1001 }
            X.hello(P1b); X.flush(); local n0 = X.count(P1)
            local r, m = X.reply(P1b, X.cmd(P1b, { action = "Enter", gm = "single", how = "continue" }))
            eq(r.ok, true); eq(m.s.inv.wood, 10); eq(X.closedSince(P1, n0), true)
            local mm, rr = X.last(P1); eq(mm.menu ~= nil, true)
        end)
        test("a failed save is told, tried again until it works, also after the player has left", function()
            local store = newStore(); local X = server(store); reach(X, "new"); X.run(5, { P1 })
            eq(X.last(P1).sv, nil); store.mode = "error"
            X.cmd(P1, { action = "Cheat", op = "lumber" }); X.run(50, { P1 }); eq(X.last(P1).sv, "fail")
            X.cmd(P1, { action = "Leave" }); local m = X.last(P1); assert(m.menu); eq(m.sv, "fail")
            X.left(P1); store.mode = "ok"; X.run(40)
            local _, m2 = reach(server(store), "continue"); eq(m2.s.inv.wood, 10)
            X.hello(P1); X.flush(); eq(X.last(P1).sv, nil)
        end)
        test("a save the store never answers counts as failed and is written again; nothing newer is lost", function()
            local store = newStore(); local X = server(store); reach(X, "new"); X.run(5, { P1 })
            store.mode = "silent"; X.cmd(P1, { action = "Cheat", op = "lumber" }); X.run(75, { P1 }); eq(X.last(P1).sv, "fail")
            store.mode = "ok"; X.run(60, { P1 }); eq(X.last(P1).sv, nil)
            local _, m = reach(server(store), "continue"); eq(m.s.inv.wood, 10)
        end)
        test("a returning player whose claim cannot be read plays on, but nothing newer is written over", function()
            local store = newStore(); local A = server(store); reach(A, "new"); A.cmd(P1, { action = "Leave" }); A.left(P1); A.flush()
            local B = server(store); reach(B, "continue"); B.cmd(P1, { action = "Cheat", op = "lumber" }); B.cmd(P1, { action = "Leave" })
            store.mode = "error"; local r = reach(A, "continue"); eq(r.ok, true)
            store.mode = "ok"; A.run(60, { P1 }); assert(A.last(P1).menu, "the old camp goes on")
            local _, m = reach(server(store), "continue"); eq(m.s.inv.wood, 10)
        end)

        test("a friend's code typed on another server: told that the room is open elsewhere, that there is none, or that it is not known", function()
            local store = newStore(); local A, B = server(store), server(store)
            local function join(X, code) return X.reply(P2, X.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = code })) end
            A.hello(P1); A.flush(); A.look(P1, CAT1)
            local _, m = A.reply(P1, A.cmd(P1, { action = "Enter", gm = "multi", how = "create" })); A.run(2, { P1 })
            B.hello(P2); B.flush(); B.look(P2, CAT2)
            local r = join(B, m.code); eq(r.ok, false); eq(r.need, "elsewhere")
            r = join(B, m.code == "1111" and "2222" or "1111"); eq(r.need, nil); assert(r.say:find("코드의 방이 없어요"), r.say)
            r = join(B, "x"); assert(r.say:find("코드의 방이 없어요"), r.say)
            -- a room whose server is gone is forgotten; a room still open is not
            local key = "r_" .. m.code; store.data[key] = tostring(os.time() - 1000); eq(join(B, m.code).need, nil)
            A.run(70, { P1 }); eq(join(B, m.code).need, "elsewhere")
            store.mode = "error"; r = join(B, m.code); assert(r.say:find("확인하지 못했어요"), r.say)
            store.mode = "silent"; local seq = B.cmd(P2, { action = "Enter", gm = "multi", how = "join", code = m.code }); eq(B.reply(P2, seq), nil)
            B.run(10, { P2 }); r = B.reply(P2, seq); assert(r and r.say:find("확인하지 못했어요"), "never answered")
            store.mode = "ok"; A.cmd(P1, { action = "Leave" }); assert(join(B, m.code).say:find("코드의 방이 없어요"))
        end)

        return report
    end
    return api
end
