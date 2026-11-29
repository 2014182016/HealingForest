-- Whole-game balance run of a Single camp as it plays since 2026-11-29: the guide's end, then days of gathering and
-- nights of cooking with only tables, the garden and the mushroom log open until the five-star ending; then the ending
-- opens the expansion (Expand) and the camp clears trees with bought saws and builds everything up to each maximum.
-- Every action is a real command of FMRules (Construct, Place, BuySaw, Clear, ...) at a real place found with WhyNot.
-- Run: bash output/tools/luarun/run_fm_flow.sh     Prints one line per day and a summary per seed.
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    -- seconds a finger takes (FMSim's time model) and a sawn tree
    local T = { gather = 12, build = 35, table = 6, cookStep = 5, cookWalk = 2, serve = 4, clean = 2, regenWaitMax = 45, saw = 1.5 }
    -- what the expansion builds, in this order (after the ending everything up to its maximum)
    local ORDER = { "campfire", "herbbed", "garden", "clambed", "tent", "pier", "smithy", "well", "mushlog", "mushlog", "oven", "garden", "herbbed", "clambed",
        "stage", "deck", "bench", "bigfire", "woodshed", "quarry", "dryrack", "sign", "dock", "lighthouse", "pier", "garden", "herbbed", "mushlog", "clambed",
        "pier", "woodshed", "quarry", "tent", "bench" }
    local function seeded(seed) local v = seed; return function() v = (v * 1103515245 + 12345) % 2147483648; return v / 2147483648 end end
    local function one(f, seed, log, afterDays)
        local rnd = seeded(seed)
        local r = f.FMRules.Create(rnd); local C = r.Config; local V = C.v2
        local S = r.New("single")
        local function cmd(c) return r.Command(S, c) end
        local function run(sec) local t = 0; while t < sec do r.Tick(S, .1); t = t + .1 end end
        -- the guide's end as it plays since 2026-11-29 (later the same day): its one guest paid guidePay, spent on the axe
        -- and the pick (one use each gone on its wood and stone), the wood and stone went into the repair, two clams are left
        S.tut = r.TutSteps(S); S.builds.workshop = true; S.coins = V.guidePay - C.tools.axe.cost - C.tools.pick.cost; S.inv.stone = 0; S.inv.wood = 0
        S.inv.clam = V.guideMin.clam - 2; S.rep = 14; S.repBest = S.rep
        S.tables[2] = { x = .44, y = .62 }
        S.tools.axe = V.toolUses - 1; S.tools.pick = V.toolUses - 1; S.had.axe = true; S.had.pick = true
        local out = { days = {}, sawCoins = 0, felled = 0, sawT = 0 }
        local function score() return 70 + rnd() * 28 end
        local function hits() return rnd() < .55 and 3 or 2 end
        local function spots()
            local l = {}
            for _, k in ipairs(V.nodeOrder) do l[#l + 1] = { node = k } end
            for _, p in ipairs(S.placed) do local b = V.bld[p.type]; if b and b.node then l[#l + 1] = { node = b.node, spot = p.id, p = p } end end
            return l
        end
        local function stockOf(s) return s.p and s.p.stock or S.nodes[s.node] end
        local function gatherAll(day)
            local did = true
            while did do
                did = false
                for _, s in ipairs(spots()) do
                    local tool = C.toolOf[s.node]
                    if tool and S.tools[tool] <= 0 and S.coins >= C.tools[tool].cost then cmd({ action = "BuyTool", tool = tool }) end
                    if stockOf(s) > 0 and r.UsesLeft(S, s.node) > 0 and (not tool or S.tools[tool] > 0) then
                        local ok = cmd({ action = "GatherStart", node = s.node, spot = s.spot })
                        if ok then cmd({ action = "GatherDone", score = score(), hits = hits() }); run(T.gather); day.t = day.t + T.gather; day.gt = day.gt + T.gather; did = true end
                    end
                end
            end
        end
        -- the places on the land, nearest the camp's middle first
        local cells = {}
        do
            local B = V.bounds; local dx, dy = V.snap.dx, V.snap.dy
            local x = math.ceil(B.x0 / dx) * dx
            while x <= B.x1 do
                local y = math.ceil(B.y0 / dy) * dy
                while y <= B.y1 do local sx, sy = r.SnapLand(x, y); cells[#cells + 1] = { x = sx, y = sy, d = (sx - .3) ^ 2 + (sy - .9) ^ 2 }; y = y + dy end
                x = x + dx
            end
            table.sort(cells, function(a, b) return a.d < b.d end)
        end
        -- where a player would look first: tables by the hall, each building in the middle of its own zone
        local AIM = { hall = { .3, 1.15 }, forest = { -.4, .9 }, beach = { .78, 1.0 }, table = { .45, .64 } }
        local sorted = {}
        local function cellsFor(t)
            local z = t == "table" and "table" or (V.bld[t] and V.bld[t].zone or "forest")
            if not sorted[z] then
                local a = AIM[z]; local l = {}
                for i, c in ipairs(cells) do l[i] = { x = c.x, y = c.y, d = (c.x - a[1]) ^ 2 + (c.y - a[2]) ^ 2 } end
                table.sort(l, function(p, q) return p.d < q.d end); sorted[z] = l
            end
            return sorted[z]
        end
        local function freeCell(t) for _, c in ipairs(cellsFor(t)) do if r.WhyNot(S, t, c.x, c.y) == nil then return c end end end
        -- the standing trees that keep a building off a place (WhyNot's own test), or nil when something else does
        local function treesAt(t, x, y)
            local f = V.foot.bld; local lf = V.landFoot; local list = {}
            for _, o in ipairs(r.Land(S)) do
                local rr = o.cover and 0 or (V.landR[o.k] or .03) * o.s * (1 + ((o.g or 1) - 1) * .6)
                if rr > 0 and math.abs(o.x - x) < rr + f[1] * lf[1] and math.abs(o.y - .02 - y) < f[2] * lf[2] + lf[3] and not S.cut[string.format("%d", o.id)] then
                    if not o.w then return nil end
                    list[#list + 1] = o
                end
            end
            return list
        end
        local function buySaw(need, keep)
            while S.saw < need do
                local pick
                for i = #V.saw.kinds, 1, -1 do local k = V.saw.kinds[i]; if S.coins - k.cost >= keep then pick = k; break end end
                if not pick then return false end
                local c0 = S.coins
                if not cmd({ action = "BuySaw", kind = pick.id }) then return false end
                out.sawCoins = out.sawCoins + (c0 - S.coins)
            end
            return true
        end
        -- a place for t: a free one, or the one with the fewest trees in the way, cleared with the saw
        local function placeFor(t, day, keep)
            local c = freeCell(t)
            if c then return c end
            if not S.ext then return nil end   -- clearing opens with the ending
            local best, bl
            for _, cc in ipairs(cellsFor(t)) do
                local l = treesAt(t, cc.x, cc.y)
                if l and #l > 0 then
                    -- only the trees: with them gone, would it stand here?
                    for _, o in ipairs(l) do S.cut[string.format("%d", o.id)] = true end
                    local ok = r.WhyNot(S, t, cc.x, cc.y) == nil
                    for _, o in ipairs(l) do S.cut[string.format("%d", o.id)] = nil end   -- (they were standing: treesAt lists only those)
                    if ok and (not best or #l < #bl) then best, bl = cc, l end
                end
            end
            if not best then return nil end
            if not buySaw(#bl, keep) then return nil end
            for _, o in ipairs(bl) do
                local ok = cmd({ action = "Clear", id = o.id }); run(T.saw); day.t = day.t + T.saw; out.sawT = out.sawT + T.saw
                if ok then out.felled = out.felled + 1; day.felled = day.felled + 1 end
            end
            return best
        end
        local function build(day)
            for _ = 1, 8 do
                local need, pick = {}, nil
                for _, t in ipairs(ORDER) do
                    need[t] = (need[t] or 0) + 1
                    local b = V.bld[t]
                    if r.Count(S, t) < need[t] and r.Count(S, t) < b.max and r.Unlocked(S, t) and not r.Locked(S, t) then
                        if S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= r.CostOf(S, t) then pick = t end
                        break
                    end
                end
                local done = false
                if pick then
                    local c = placeFor(pick, day, r.CostOf(S, pick))
                    if c and cmd({ action = "Construct", type = pick, x = c.x, y = c.y, scores = { 100, 100 } }) then
                        run(T.build); day.t = day.t + T.build; day.built[#day.built + 1] = pick; done = true
                    elseif not c then day.stuck = pick end
                end
                if not done and #S.tables < r.TableCap(S) and S.coins >= (r.CostOf(S, "table") or 1e9) + 20 then
                    for _, c in ipairs(cellsFor("table")) do
                        if cmd({ action = "Place", type = "table", x = c.x, y = c.y }) then run(T.table); day.t = day.t + T.table; day.built[#day.built + 1] = "table"; done = true; break end
                    end
                end
                if not done then return end
            end
        end
        local function night(day)
            cmd({ action = "Open" })
            local busy, t, cooking = 0, 0, nil
            while S.open and t < 400 do
                r.Tick(S, .1); t = t + .1; busy = busy - .1
                if cooking and busy <= 0 then cmd({ action = "CookDone", score = score() }); cooking = nil end
                if busy <= 0 and not cooking then
                    local acted = false
                    for i, tb in ipairs(S.tables) do if tb.dirty and not acted then cmd({ action = "Clean", table = i }); busy = T.clean; acted = true end end
                    if not acted then
                        local list = {}
                        for _, g in ipairs(S.guests) do if g.state == "sit" and not g.coming then list[#list + 1] = g end end
                        table.sort(list, function(a, b) return a.wait < b.wait end)
                        for _, g in ipairs(list) do
                            if not acted and cmd({ action = "Serve", guest = g.id }) then cmd({ action = "Deliver", guest = g.id }); day.served = day.served + 1; busy = T.serve; acted = true end
                        end
                        if not acted then
                            local ready = {}; for _, p in ipairs(S.plates) do ready[p.dish] = (ready[p.dish] or 0) + 1 end
                            for _, g in ipairs(S.guests) do
                                if not acted and (g.state == "sit" or g.state == "walk") and not g.coming then
                                    if (ready[g.dish] or 0) > 0 then ready[g.dish] = ready[g.dish] - 1
                                    elseif cmd({ action = "Cook", recipe = g.dish }) then
                                        local rc = V.recipes[g.dish]; cooking = g.dish; busy = #rc.steps * T.cookStep + T.cookWalk; acted = true
                                    end
                                end
                            end
                        end
                    end
                    if not acted and not S.closing and #S.guests == 0 and S.dry and S.now - (S.openedAt or 0) > 2 then cmd({ action = "Close" }) end
                end
            end
            if S.cooking then cmd({ action = "CookDone", score = score() }) end
            day.nt = t
        end
        local starDay, endDay, fullDay = {}, nil, nil
        local function full()
            for t, b in pairs(V.bld) do if r.Count(S, t) < b.max then return false end end
            return true
        end
        for d = 1, 40 do
            local day = { t = 0, gt = 0, built = {}, served = 0, felled = 0 }
            gatherAll(day); build(day)
            local open = false
            for _, s in ipairs(spots()) do if r.UsesLeft(S, s.node) > 0 and stockOf(s) == 0 then open = true end end
            -- (no spot grows back by day since 2026-11-29: there is nothing to wait for)
            build(day)
            if S.star >= 4 then for _ = 1, 6 do if not cmd({ action = "BuyPed", key = "rice" }) then break end end end
            night(day)
            local guests = S.settle and S.settle.guests or 0
            local shift = S.settle and S.settle.shift or 0
            cmd({ action = "NextDay" })
            while cmd({ action = "Claim" }) do starDay[S.star] = d end
            if S.ended and not S.ext then endDay = d; cmd({ action = "Expand" }) end
            if endDay and not fullDay and full() then fullDay = d end
            local inv = {}; for _, k in ipairs(C.items) do if (S.inv[k] or 0) > 0 then inv[#inv + 1] = k .. S.inv[k] end end
            if log then
                log(string.format("day %2d %s | day %3ds (gather %3d) night %3ds | guests %2d served %2d shift %4d | coins %5d rep %3d star %d tables %d saw %3d | felled %2d built %s%s | left %s",
                    d, S.ext and "ext" or "   ", math.floor(day.t), math.floor(day.gt), math.floor(day.nt), guests, day.served, math.floor(shift), math.floor(S.coins), math.floor(S.rep),
                    S.star, #S.tables, S.saw or 0, day.felled, table.concat(day.built, ","), day.stuck and (" (no place: " .. day.stuck .. ")") or "", table.concat(inv, " ")))
            end
            out.days[#out.days + 1] = day
            if (fullDay and d >= fullDay) or (endDay and d >= endDay + (afterDays or 20)) then break end
        end
        local n = 0; for _, b in pairs(V.bld) do n = n + b.max end
        local got = 0; for t in pairs(V.bld) do got = got + r.Count(S, t) end
        out.starDay, out.endDay, out.fullDay, out.built, out.maxBuilt = starDay, endDay, fullDay, got, n
        out.coins = S.coins
        return out
    end
    function api.Run(f)
        local report = { cases = {}, passed = 0, failed = 0 }
        local function log(s) report.cases[#report.cases + 1] = { name = s, passed = true }; report.passed = report.passed + 1 end
        local seeds = HF_SIM_SEEDS or { 7, 11, 23, 42, 99 }
        for i, seed in ipairs(seeds) do
            local o = one(f, seed, i == 1 and log or nil, 20)
            local sd = {}; for s = 2, 5 do sd[#sd + 1] = "★" .. s .. "@" .. tostring(o.starDay[s] or "-") end
            log(string.format("seed %d: %s · ending day %s · full camp day %s (built %d/%d) · saws %d G for %d trees (%ds) · coins at the end %d",
                seed, table.concat(sd, " "), tostring(o.endDay or "-"), tostring(o.fullDay or "-"), o.built, o.maxBuilt, o.sawCoins, o.felled, math.floor(o.sawT), math.floor(o.coins)))
        end
        return report
    end
    return api
end
