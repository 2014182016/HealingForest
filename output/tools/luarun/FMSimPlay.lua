-- Balance simulation of a Single camp from the end of the guide to the fireworks (FMRules V2), no Editor.
-- FMSimLong only tells when the neighbours come; this one says why: what held each neighbour back (rating or coins), how
-- long nothing new came, what the coins went to, what each dish brings a minute, and how that changes with the player.
-- The balance tables (Gameplay/Tables/*.csv) are laid over the rules as the server does it.
-- Run: bash output/tools/luarun/run_fm_simplay.sh [variants.lua] [FMRules.lua]
--   variants.lua: HF_SIM_VARIANTS = { { name = "x", over = { ["v2.shift"] = 90 }, player = { mark = 80 } } }, HF_SIM_SEEDS, HF_SIM_LOG = true
---@class FMSimPlay: MetaTables
---@type FMSimPlay: MetaTables
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    -- seconds a finger takes. gather / build / cook: the walk, the game's steps, its result (measured: see the balance report)
    local TIME = { gather = 11, build = 24, table = 6, cookStep = 6, cookWalk = 2, serve = 2.5, clean = 1.5, day = 45, guide = 240, scene = { mallow = 75, fin = 0 } }
    -- sell = n: on the peddler's days all but n of each ingredient is offered; farm: gathers only to sell, no guest is ever
    -- served; till: stops at that minute; both print what came in a minute (sales + sold - tools)
    -- fert: buys fertiliser while the bag has room for what the emptiest building gives, and gathers from it again
    local PLAYER = { mark = 84, spread = 14, special = true, build = true, deco = false, ped = false, skip = {}, food = 16, mat = 10 }
    local ORDER = { "garden", "mushlog", "campfire", "herbbed", "tent", "clambed", "bench", "smithy", "pier", "sign", "well", "herbbed", "woodshed", "quarry", "dryrack", "oven", "deck", "garden", "mushlog",
        "dock", "stage", "bench", "herbbed", "bigfire", "lighthouse" }
    local DECO = { "flowers", "grass", "pot", "fence", "lantern", "flags", "woodpile", "glowmush", "hammock", "starlamp", "streetlight", "swing", "lights", "fountain" }
    local BOOST = { "basket", "spice", "tea", "flyer", "flantern", "invite" }
    local function csv(path)
        local fh = io.open(path, "rb"); if not fh then return nil end
        local s = fh:read("a"):gsub("^\239\187\191", ""):gsub("\r", ""); fh:close()
        local rows, head, n = {}, nil, 0
        for line in s:gmatch("[^\n]+") do n = n + 1
            local cells = {}; for c in (line .. ","):gmatch("([^,]*),") do cells[#cells + 1] = c end
            if n == 1 then head = cells elseif n > 2 then local r = {}; for i, h in ipairs(head) do r[h] = cells[i] end; rows[cells[1]] = r end
        end
        return { rows = rows }
    end
    local function tables()
        local t, dir = {}, HF_SIM_TABLES or "Assets/Vulcanus/MyAssets/HealingForest/Gameplay/Tables/"
        for _, n in ipairs{ "Recipes", "Gathering", "Tools", "Buildings", "Decor", "Peddler", "General", "Minigame" } do t[n] = csv(dir .. n .. ".csv") end
        return t
    end
    local function seeded(seed) local v = seed; return function() v = (v * 1103515245 + 12345) % 2147483648; return v / 2147483648 end end
    local function set(root, k, v) local parts = {}; for p in k:gmatch("[^%.]+") do parts[#parts + 1] = tonumber(p) or p end
        local cur = root; for i = 1, #parts - 1 do cur = assert(cur[parts[i]], "no " .. k) end; assert(cur[parts[#parts]] ~= nil, "no " .. k); cur[parts[#parts]] = v end
    local function one(f, seed, var, log)
        local rnd = seeded(seed); local r = f.FMRules.Create(rnd, tables()); local C = r.Config; local V = C.v2
        for k, v in pairs(var.over or {}) do set(C, k, v) end
        local P, T = {}, {}; for k, v in pairs(PLAYER) do P[k] = v end; for k, v in pairs(var.player or {}) do P[k] = v end
        if P.nohelp and V.help then for _, h in pairs(V.help) do h.max = 0; h.calm = h.calm and 1 end end
        for k, v in pairs(TIME) do T[k] = v end; for k, v in pairs(var.time or {}) do T[k] = v end
        local S = r.New("single"); S.tut = r.TutSteps(S); S.builds.workshop = true; S.coins = V.guidePay - C.tools.axe.cost - C.tools.pick.cost; S.rep = r.RepOf(70); S.repBest = S.rep
        S.inv.stone, S.inv.wood, S.inv.clam = 0, 0, 0; S.had.axe, S.had.pick = true, true; S.tools.axe, S.tools.pick = 2, 2
        S.tables[2] = { x = .42, y = .74 }
        local function cmd(c) return r.Command(S, c) end
        local function mark(m) local g = (rnd() + rnd() + rnd()) / 1.5 - 1; return math.max(5, math.min(100, (m or P.mark) + g * P.spread * 1.7)) end
        local function hits() local n = 0; for _ = 1, 3 do if rnd() * 100 < P.mark then n = n + 1 end end; return n end
        local clock, news, o = T.guide, {}, { nb = {}, spent = {}, dish = {}, days = {}, tries = 0, served = 0, guests = 0, dayT = 0, nightT = 0, blds = 0 }
        local pays = {}
        local function wage() local t, n = 0, 0; for i = math.max(1, #pays - 4), #pays do t = t + pays[i]; n = n + 1 end; return n > 0 and t / n or 60 end
        local function new(s, c) news[#news + 1] = { t = clock, s = s, d = S.day, w = c and c / wage() } end
        local function pay(what, before) o.spent[what] = (o.spent[what] or 0) + before - S.coins end
        local hold = 0   -- coins kept for the neighbour that is next once its rating is there
        local function spots() local l = {}; for _, k in ipairs(V.nodeOrder) do l[#l + 1] = { node = k } end
            for _, p in ipairs(S.placed) do local b = V.bld[p.type]; if b and b.node then l[#l + 1] = { node = b.node, spot = p.id, p = p } end end; return l end
        local usable = function(k) for id, q in pairs(V.recipes) do if q.star <= S.star and q.needs[k] then return true end end end
        local function gather() for _, s in ipairs(spots()) do for _ = 1, 9 do
            local n, tool = s.node, C.toolOf[s.node]; local raw = n == "wood" or n == "stone"
            if (S.inv[n] or 0) >= (raw and P.mat or P.food) or (not raw and not usable(n)) or (s.p and s.p.stock or S.nodes[n]) <= 0 or r.UsesLeft(S, n) <= 0 then break end
            if tool and S.tools[tool] <= 0 then local b = S.coins; if not cmd{ action = "BuyTool", tool = tool } then break end; pay("tool", b) end
            if not cmd{ action = "GatherStart", node = n, spot = s.spot } then break end
            cmd{ action = "GatherDone", score = mark(), hits = hits() }; clock = clock + T.gather; o.tries = o.tries + 1 end end end
        local function build() for _ = 1, 8 do
            local need, pick = {}, nil
            for _, t in ipairs(ORDER) do need[t] = (need[t] or 0) + 1; local b = V.bld[t]
                if r.Count(S, t) < need[t] and r.Count(S, t) < b.max and r.Unlocked(S, t) and not r.Locked(S, t) and not P.skip[t] and (P.build or (b.node and not V.nodeMax[b.node])) then
                    if S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins - hold >= r.CostOf(S, t) then pick = t end; break end end
            local tc = #S.tables < r.TableCap(S) and r.CostOf(S, "table")
            if tc and S.coins - hold >= tc + 10 then S.coins = S.coins - tc; S.tables[#S.tables + 1] = { x = .3 + .07 * #S.tables, y = .62 }; clock = clock + T.table; o.spent.table = (o.spent.table or 0) + tc; new("table", tc)
            elseif pick then local b, c = V.bld[pick], r.CostOf(S, pick); S.inv.wood = S.inv.wood - b.wood; S.inv.stone = S.inv.stone - b.stone; S.coins = S.coins - c
                S.seq = S.seq + 1; local p = { id = S.seq, type = pick, x = 5 + S.seq, y = 5 }; if b.node then p.stock = r.SpotMax(S, b.node, true); p.regen = 0 end
                S.placed[#S.placed + 1] = p; clock = clock + T.build; o.spent.building = (o.spent.building or 0) + c; o.blds = o.blds + 1; new(pick, c)
            else break end end
            if P.deco then for _, t in ipairs(DECO) do local d = V.dec[t]; while r.Unlocked(S, t) and not r.Locked(S, t) and r.Count(S, t) < V.moodSame and S.coins - hold >= d.cost * 2 do
                S.coins = S.coins - d.cost; S.seq = S.seq + 1; S.placed[#S.placed + 1] = { id = S.seq, type = t, x = 5 + S.seq, y = 5 }; clock = clock + 3; o.spent.deco = (o.spent.deco or 0) + d.cost; o.deco = o.deco or {}; o.deco[t] = o.deco[t] or d.cost / wage() end end end end
        local function sell(keep)
            local list = {}; for _, k in ipairs(C.items) do if k ~= "rice" then list[#list + 1] = k end end
            table.sort(list, function(a, b) local x, y = r.SellPrice(a), r.SellPrice(b); if x ~= y then return x > y end; return S.inv[a] > S.inv[b] end)
            for _, k in ipairs(list) do local n = math.min(S.inv[k] - keep, r.SellLeft(S)); if n > 0 then local b = S.coins; if cmd{ action = "SellPed", item = k, n = n } then o.sold = (o.sold or 0) + S.coins - b; clock = clock + 2 end end end
        end
        local function buyPed()
            if not r.Peddler(S) then return end
            for _ = 1, P.fert and 9 or 0 do
                local best; for _, p in ipairs(S.placed) do if (p.type == "garden" or p.type == "herbbed" or p.type == "mushlog") and p.stock < r.SpotMax(S, V.bld[p.type].node, true) and (not best or p.stock < best.stock) then best = p end end
                if not best or S.inv[V.bld[best.type].node] >= P.food or S.coins - hold < V.ped.items.fert.cost * 3 then break end
                local b = S.coins; if not cmd{ action = "BuyPed", key = "fert" } then break end; pay("fert", b); clock = clock + 1.5; o.ferts = (o.ferts or 0) + 1; gather()
            end
            if P.sell then sell(P.sell) end
            if S.star >= V.recipes.rice.star then for _ = 1, 9 do local b = S.coins; if S.inv.rice >= 6 or not cmd{ action = "BuyPed", key = "rice" } then break end; pay("rice", b); clock = clock + .5 end end
            if P.ped then for _, k in ipairs(BOOST) do for _, row in ipairs(r.PedList(S)) do if row.key == k and row.left > 0 and S.coins - hold > row.cost * 3 then local b = S.coins; if cmd{ action = "BuyPed", key = k } then pay("boost", b); clock = clock + 1.5 end end end end end end
        local function night()
            local t0, busy, cooking = 0, 0, nil; cmd{ action = "Open" }
            local function room(d) for k, n in pairs(V.recipes[d].needs) do if S.inv[k] < n * 2 then return false end end; return true end
            while S.open and t0 < 600 do
                r.Tick(S, .1); t0 = t0 + .1; busy = busy - .1
                if cooking and busy <= 0 then cmd{ action = "CookDone", score = mark(cooking.sp and P.mark - 6 or nil) }; cooking = nil end
                if busy <= 0 and not cooking then
                    local acted
                    for i, tb in ipairs(S.tables) do if tb.dirty and not acted then local d = tb.dirty; local q = o.dish[d.dish]; q.g = q.g + d.pay; cmd{ action = "Clean", table = i }; busy = T.clean; acted = true end end
                    local list = {}; for _, g in ipairs(S.guests) do if (g.state == "sit" or g.state == "walk") and not g.coming then list[#list + 1] = g end end
                    table.sort(list, function(a, b) return a.wait < b.wait end)
                    if not acted then for _, g in ipairs(list) do if not acted and g.state == "sit" and cmd{ action = "Serve", guest = g.id } then local rp = S.rep; cmd{ action = "Deliver", guest = g.id }
                        local q = o.dish[g.dish] or { n = 0, g = 0, r = 0, t = 0 }; o.dish[g.dish] = q; q.n = q.n + 1; q.r = q.r + S.rep - rp; o.served = o.served + 1; busy = T.serve; acted = true end end end
                    if not acted then local ready = {}; for _, p in ipairs(S.plates) do ready[p.dish] = (ready[p.dish] or 0) + 1 end
                        for _, g in ipairs(list) do if not acted then if (ready[g.dish] or 0) > 0 then ready[g.dish] = ready[g.dish] - 1
                            else local sp = P.special and room(g.dish) or nil; if cmd{ action = "Cook", recipe = g.dish, special = sp } then cooking = { sp = sp }; busy = #V.recipes[g.dish].steps * T.cookStep + T.cookWalk; acted = true
                                if sp then o.sp = (o.sp or 0) + 1 end; local q = o.dish[g.dish] or { n = 0, g = 0, r = 0, t = 0 }; o.dish[g.dish] = q; q.t = q.t + busy end end end end end
                    if not acted and not S.closing and #S.guests == 0 and S.dry then cmd{ action = "Close" } end
                end
            end
            if S.cooking then cmd{ action = "CookDone", score = mark() } end
            return t0
        end
        local nextAt, repAt, coinAt = 1, nil, nil
        local function neighbours() while nextAt <= #V.nbOrder do
            local id = V.nbOrder[nextAt]; local z = V.nb[id]; if P.solve then if clock < P.solve[nextAt] * 60 then return end; z.rep = S.repBest; z.cost = math.floor(S.coins * (P.share or .85)); o.gate = o.gate or {}; o.gate[nextAt] = { z.rep, z.cost } end; local ready = S.repBest >= z.rep
            if ready and not repAt then repAt = clock end; if S.coins >= z.cost and not coinAt then coinAt = clock end
            hold = ready and z.cost or 0
            if not cmd{ action = "Party", zone = id } then return end
            o.spent.neighbour = (o.spent.neighbour or 0) + z.cost
            o.nb[#o.nb + 1] = { id = id, t = clock, d = S.day, rep = repAt or clock, coin = coinAt or clock, left = S.coins }; new("이웃 " .. z.nbm, z.cost); S.show = nil
            if not S.ext then clock = clock + T.scene.mallow; cmd{ action = "Expand" }; S.ext = true end
            nextAt, repAt, coinAt = nextAt + 1, nil, nil end; o.done = true end
        o.inc = { { T.guide, 0 } }
        local function count() local t = (o.sold or 0) - (o.spent.tool or 0); for _, p in ipairs(pays) do t = t + p end; o.inc[#o.inc + 1] = { clock, t } end
        while P.farm and clock < (P.till or 60) * 60 do
            -- clams and herbs first (no tool wears out), then the rest, until the next visit's count is in the bag
            local function bag() local n = 0; for _, k in ipairs(C.items) do n = n + S.inv[k] end; return n end
            for _, n in ipairs({ "clam", "herb", "fish", "wood", "stone" }) do local tool = C.toolOf[n]
                while bag() < V.ped.buyQty and S.nodes[n] > 0 and r.UsesLeft(S, n) > 0 do
                    if tool and S.tools[tool] <= 0 then local b = S.coins; if not cmd{ action = "BuyTool", tool = tool } then break end; pay("tool", b) end
                    if not cmd{ action = "GatherStart", node = n } then break end
                    cmd{ action = "GatherDone", score = mark(), hits = hits() }; clock = clock + T.gather end end
            if r.Peddler(S) then sell(0) end
            clock = clock + T.day; cmd{ action = "Open" }; local t0 = 0; while S.open and t0 < 60 do r.Tick(S, .1); t0 = t0 + .1; if t0 > 1.2 and not S.closing then cmd{ action = "Close" } end end
            clock = clock + t0; o.dayN = S.day; count(); cmd{ action = "NextDay" }
        end
        for _ = 1, P.farm and 0 or 400 do
            if P.till and clock > P.till * 60 then break end
            local c0 = clock; S.star = S.star; neighbours(); if o.done then break end
            gather(); neighbours(); if o.done then break end; build(); buyPed(); clock = clock + T.day; if r.HelpTick then for _ = 1, clock - c0 do r.Tick(S, 1) end end; o.dayT = o.dayT + clock - c0
            local e0 = S.coins; local n = night(); clock = clock + n; o.nightT = o.nightT + n; o.guests = o.guests + (S.settle and S.settle.guests or 0)
            if log then log(string.format("%4.0fmin d%.0f day %.0fs night %.0fs guests %.0f shift %.0f coins %.0f rep %.0f stage %.0f tables %.0f inv f%.0f c%.0f h%.0f k%.0f m%.0f w%.0f s%.0f", clock / 60, S.day, clock - c0 - n, n, S.settle and S.settle.guests or 0, S.settle and S.settle.shift or 0, S.coins, S.rep, S.star, #S.tables,
                S.inv.fish, S.inv.clam, S.inv.herb, S.inv.carrot, S.inv.mush, S.inv.wood, S.inv.stone)) end
            pays[#pays + 1] = S.settle and S.settle.shift or 0; o.dayN = S.day; count(); cmd{ action = "NextDay" }
        end
        o.clock = clock; o.left = S.tot.left; o.coins = S.coins; o.rep = S.repBest; o.news = news
        return o
    end
    function api.Run(f)
        local rep = { cases = {}, passed = 0, failed = 0 }
        local function log(s) rep.cases[#rep.cases + 1] = { name = s, passed = true }; rep.passed = rep.passed + 1 end
        local seeds = HF_SIM_SEEDS or { 7, 11, 23 }
        for _, v in ipairs(HF_SIM_VARIANTS or { { name = "current" } }) do
            local all = {}; for i, s in ipairs(seeds) do all[i] = one(f, s, v, i == 1 and (HF_SIM_LOG or v.log) and log or nil) end
            local function avg(fn) local t, n = 0, 0; for _, o in ipairs(all) do local x = fn(o); if x then t = t + x; n = n + 1 end end; return n > 0 and t / n or -1 end
            local l = {}; for i = 1, 8 do l[#l + 1] = string.format("%.0f", avg(function(o) return o.nb[i] and o.nb[i].t / 60 end)) end
            local wt = {}; for i = 1, 8 do local a, b = avg(function(o) return o.nb[i] and o.nb[i].rep / 60 end), avg(function(o) return o.nb[i] and o.nb[i].coin / 60 end); wt[#wt + 1] = string.format("%s%.0f", a >= b and "R" or "C", math.abs(a - b)) end
            if all[1].gate then local g = {}; for i = 1, 8 do g[i] = string.format("%s %.0f/%.0f", f.FMRules.Create(math.random).Config.v2.nbOrder[i], avg(function(o) return o.gate[i] and o.gate[i][1] end), avg(function(o) return o.gate[i] and o.gate[i][2] end)) end; log("[" .. v.name .. "] gates that fit: " .. table.concat(g, ", ")) end
            log(string.format("[%s] neighbours min %s | held by %s | days %.0f done %.0f/%.0f", v.name, table.concat(l, " "), table.concat(wt, " "), avg(function(o) return o.dayN end), (function() local n = 0; for _, o in ipairs(all) do if o.done then n = n + 1 end end; return n end)(), #all))
            if v.player and (v.player.sell or v.player.till) then
                local function at(o, m) local a = o.inc[1]; for _, q in ipairs(o.inc) do if q[1] <= m * 60 then a = q end end; return a end
                local t = {}; for _, w in ipairs({ { 4, 25 }, { 25, 60 }, { 60, 120 }, { 120, 240 } }) do if (v.player.till or 999) >= w[2] then t[#t + 1] = string.format("%d-%d min %.0f", w[1], w[2], avg(function(o) local a, b = at(o, w[1]), at(o, w[2]); return b[1] > a[1] and (b[2] - a[2]) / (b[1] - a[1]) * 60 or nil end)) end end
                log(string.format("   coins a minute: %s | sold %.0f G in all | fertiliser %.0f times", table.concat(t, ", "), avg(function(o) return o.sold or 0 end), avg(function(o) return o.ferts or 0 end)))
            end
            if not v.short then
                local o = all[1]; local gaps, last = {}, TIME.guide; for _, q in ipairs(o.news) do if q.t - last > 1200 then gaps[#gaps + 1] = string.format("%.0f-%.0f", last / 60, q.t / 60) end; last = q.t end
                local n = {}; for _, q in ipairs(o.news) do n[#n + 1] = string.format("%s@%.0f", q.s, q.t / 60) .. (q.w and string.format("(%.1f)", q.w) or "") end
                log("   new (min, nights of income): " .. table.concat(n, " ")); local dc = {}; for _, k in ipairs(DECO) do if o.deco and o.deco[k] then dc[#dc + 1] = string.format("%s %.2f", k, o.deco[k]) end end; if #dc > 0 then log("   decorations, nights of income each: " .. table.concat(dc, " ")) end; log("   nothing new for 20+ min: " .. table.concat(gaps, " "))
                local d = {}; for _, k in ipairs{ "soup", "fish", "carrot", "skewer", "rice" } do local q = o.dish[k]; if q then d[#d + 1] = string.format("%s x%.0f %.0fG %.1frep, per cooking min %.0fG %.0frep", k, q.n, q.g / q.n, q.r / q.n, q.g / q.t * 60, q.r / q.t * 60) end end
                log("   dishes: " .. table.concat(d, " | ")); local s = {}; for k, x in pairs(o.spent) do s[#s + 1] = k .. " " .. x end; table.sort(s); log("   spent: " .. table.concat(s, ", ") .. " | left over " .. o.coins)
                log(string.format("   served %.0f of %.0f, walked off %.0f, special %.0f | a day %.0fs + a night %.0fs, tries a day %.1f", o.served, o.guests, o.left, o.sp or 0, o.dayT / o.dayN, o.nightT / o.dayN, o.tries / o.dayN))
            end
        end
        return rep
    end
    return api
end
