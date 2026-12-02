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
                playerService = { OnPlayerLeave = { AddListener = function(_, fn) leaveFn = fn end, RemoveListener = function() end } } }
            T.OnStart()
            local X = { T = T, logs = logs, seq = 0 }
            function X.flush() local n = 0; while #store.queue > 0 and n < 500 do local fn = table.remove(store.queue, 1); fn(); n = n + 1 end end
            function X.as(p) T.callerPlayer = p end
            function X.hello(p) X.as(p); T.Hello() end
            function X.cmd(p, c) X.as(p); X.seq = X.seq + 1; c.id = X.seq; T.Command(json.encode(c)); X.flush(); return X.seq end
            function X.move(p, x) X.as(p); T.Move(json.encode({ x = x, y = .5, face = 1, carry = false })) end
            function X.look(p, s) X.as(p); T.Look(s); X.flush() end
            function X.run(seconds, alive) local t = 0; while t < seconds do for _, p in ipairs(alive or {}) do X.move(p, .1 + (t % 1) * .1) end; T.OnUpdate(.2); t = t + .2 end; X.flush() end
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
        return report
    end
    return api
end
