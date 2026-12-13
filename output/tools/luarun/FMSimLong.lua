-- Rules-only balance simulation of a Single camp (FMRules V2), no Editor. A simple player drives the real commands
-- (gather, build, tables, open, cook, serve, clean, close, claim, next day) with a time model for what a finger takes:
-- a gathering try, a building game, a cooking step, a walk. Values of C.v2 can be overridden per variant (HF_SIM_VARIANTS).
-- Run: bash output/tools/luarun/run_fm_sim.sh      Prints one line per day and one summary per run.
---@class FMSimLong: MetaTables
---@type FMSimLong: MetaTables
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    local T = { gather = 12, build = 35, table = 6, cookStep = 5, cookWalk = 2, serve = 4, clean = 2, regenWaitMax = 45 }
    -- (2026-12-13: every building, in the order the rating opens them)
    local ORDER = { "garden", "mushlog", "campfire", "herbbed", "tent", "clambed", "bench", "smithy", "pier", "sign", "well", "herbbed", "woodshed", "quarry", "dryrack", "oven", "deck", "garden", "mushlog",
        "dock", "stage", "bench", "herbbed", "bigfire", "lighthouse" }
    -- a player stops gathering what the camp has plenty of: an ingredient at WANT.food, wood and stone at WANT.mat
    local WANT = { food = 16, mat = 10 }
    local function seeded(seed) local v = seed; return function() v = (v * 1103515245 + 12345) % 2147483648; return v / 2147483648 end end
    local function deepset(t, k, v) local cur = t; local parts = {}; for p in k:gmatch("[^%.]+") do parts[#parts + 1] = p end
        for i = 1, #parts - 1 do cur = cur[parts[i]] end; cur[parts[#parts]] = v end
    local function one(f, seed, over, guideTables, log)
        local rnd = seeded(seed)
        local r = f.FMRules.Create(rnd); local C = r.Config; local V = C.v2
        local saved = {}
        for k, v in pairs(over or {}) do
            local cur = V; local parts = {}; for p in k:gmatch("[^%.]+") do parts[#parts + 1] = p end
            for i = 1, #parts - 1 do cur = cur[parts[i]] end
            saved[k] = cur[parts[#parts]]; cur[parts[#parts]] = v
        end
        local S = r.New("single")   -- locked until the first neighbour's ending, as a player meets it
        local function cmd(c) return r.Command(S, c) end
        local function run(sec) local t = 0; while t < sec do r.Tick(S, .1); t = t + .1 end end
        -- the guide, as it ends: workshop mended (its wood and stone spent), the guide's dishes paid
        S.tut = r.TutSteps(S); S.builds.workshop = true; S.coins = V.guidePay * (guideTables or 1); S.inv.stone = 0; S.inv.wood = 0
        S.inv.clam = 0; S.rep = 14 * (guideTables or 1); S.repBest = S.rep
        for i = 2, guideTables or 1 do S.tables[i] = { x = .3 + .07 * i, y = .62 } end
        local out = { days = {} }
        local function score() return 70 + rnd() * 28 end
        -- special plates (2026-12-13): twice the ingredients for more rating. The player makes one whenever the bag holds
        -- three sets of the dish (HF_SIM_SPECIAL = false: never)
        local specials = 0
        local function special(dish)
            if HF_SIM_SPECIAL == false or not V.specialRep then return nil end
            for k, n in pairs(V.recipes[dish].needs) do if (S.inv[k] or 0) < n * 3 then return nil end end
            return true
        end
        local function hits() return rnd() < .55 and 3 or 2 end
        local function spots()
            local l = {}
            for _, k in ipairs(V.nodeOrder) do l[#l + 1] = { node = k } end
            for _, p in ipairs(S.placed) do local b = V.bld[p.type]; if b and b.node then l[#l + 1] = { node = b.node, spot = p.id, p = p } end end
            return l
        end
        local function stockOf(s) return s.p and s.p.stock or S.nodes[s.node] end
        local function gatherAll(day)
            local n, did = 0, true
            while did do
                did = false
                for _, s in ipairs(spots()) do
                    local tool = C.toolOf[s.node]
                    if tool and S.tools[tool] <= 0 and S.coins >= C.tools[tool].cost then cmd({ action = "BuyTool", tool = tool }) end
                    local want = (s.node == "wood" or s.node == "stone") and WANT.mat or WANT.food
                    if (S.inv[s.node] or 0) < want and stockOf(s) > 0 and r.UsesLeft(S, s.node) > 0 and (not tool or S.tools[tool] > 0) then
                        local ok = cmd({ action = "GatherStart", node = s.node, spot = s.spot })
                        if ok then cmd({ action = "GatherDone", score = score(), hits = hits() }); run(T.gather); n = n + 1; day.t = day.t + T.gather; day.gt = day.gt + T.gather; did = true end
                    end
                end
            end
            return n
        end
        local function build(day)
            for _ = 1, 6 do
                local need, pick = {}, nil
                for _, t in ipairs(ORDER) do
                    need[t] = (need[t] or 0) + 1
                    local b = V.bld[t]
                    if r.Count(S, t) < need[t] and r.Count(S, t) < b.max and r.Unlocked(S, t) and not r.Locked(S, t) then
                        if S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= r.CostOf(S, t) then pick = t end
                        break
                    end
                end
                if pick then
                    local b = V.bld[pick]
                    S.inv.wood = S.inv.wood - b.wood; S.inv.stone = S.inv.stone - b.stone; S.coins = S.coins - r.CostOf(S, pick)
                    S.seq = S.seq + 1; local p = { id = S.seq, type = pick, x = 5 + S.seq, y = 5 }
                    if b.node then p.stock = V.bmax[b.node]; p.regen = 0 end
                    S.placed[#S.placed + 1] = p; run(T.build); day.t = day.t + T.build; day.built[#day.built + 1] = pick
                elseif #S.tables < r.TableCap(S) and S.coins >= (r.CostOf(S, "table") or 1e9) + 20 then
                    S.coins = S.coins - r.CostOf(S, "table"); S.tables[#S.tables + 1] = { x = .3 + .07 * #S.tables, y = .62 }
                    run(T.table); day.t = day.t + T.table; day.built[#day.built + 1] = "table"
                else return end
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
                                    elseif cmd({ action = "Cook", recipe = g.dish, special = special(g.dish) }) then
                                        if S.cooking and S.cooking.sp then specials = specials + 1 end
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
            day.nt = t; day.guests = S.settle and S.settle.guests or 0; day.left = 0
        end
        local starDay = {}
        local clock, nbAt = (HF_SIM_GUIDE or 300), {}
        for d = 1, (HF_SIM_DAYS or 200) do
            local day = { t = 0, gt = 0, wt = 0, built = {}, served = 0 }
            local coins0 = S.coins
            local n1 = gatherAll(day)
            build(day)
            -- like the bot: one wait for the spots to grow back, then gather again
            local open = false
            for _, s in ipairs(spots()) do if r.UsesLeft(S, s.node) > 0 and stockOf(s) == 0 then open = true end end
            if open then run(T.regenWaitMax); day.t = day.t + T.regenWaitMax; day.wt = T.regenWaitMax; gatherAll(day) end
            build(day)
            local inv0 = {}; for k, v in pairs(S.inv) do inv0[k] = v end
            if S.star >= 4 then for _ = 1, 6 do if (S.inv.rice or 0) >= 6 or not cmd({ action = "BuyPed", key = "rice" }) then break end end end
            night(day)
            local shift = S.settle and S.settle.shift or 0
            local guests = S.settle and S.settle.guests or 0
            local thrown = S.settle and S.settle.thrown or 0
            cmd({ action = "NextDay" })
            while cmd({ action = "Claim" }) do starDay[S.star] = d end
            clock = clock + day.t + day.nt + (HF_SIM_OVERHEAD or 45)   -- (walking between the spots, the windows, the settling)
            for _, id in ipairs(V.nbOrder) do
                if not (S.nb and S.nb[id]) and cmd({ action = "Party", zone = id }) then nbAt[#nbAt + 1] = string.format("%s d%d %.0fmin", id, d, clock / 60); clock = clock + 20; if S.ended and not S.ext then cmd({ action = "Expand" }) end end
            end
            local all = true; for _, id in ipairs(V.nbOrder) do if not (S.nb and S.nb[id]) then all = false end end
            local inv = {}; for _, k in ipairs(C.items) do if (S.inv[k] or 0) > 0 then inv[#inv + 1] = k .. S.inv[k] end end
            local line = string.format("day %2d | day %3ds (gather %3d, wait %2d) night %3ds | guests %2d served %2d shift %4d | coins %4d rep %3d star %d tables %d | built %s | left %s",
                d, math.floor(day.t), math.floor(day.gt), math.floor(day.wt), math.floor(day.nt), guests, day.served, math.floor(shift), math.floor(S.coins), math.floor(S.rep), S.star, #S.tables, table.concat(day.built, ","), table.concat(inv, " "))
            out.days[#out.days + 1] = { day = d, dayT = day.t, gatherT = day.gt, nightT = day.nt, guests = guests, served = day.served, shift = shift }
            if log and (d <= 8 or d % 10 == 0 or all) then log(string.format("%4.0fmin best %4d ", clock / 60, S.repBest or 0) .. line) end
            if all then break end
        end
        for k, v in pairs(saved) do deepset(V, k, v) end
        out.star = S.star; out.starDay = starDay; out.lastDay = #out.days; out.ended = S.ended; out.nbAt = nbAt; out.clock = clock; out.specials = specials
        return out
    end
    function api.Run(f)
        local report = { cases = {}, passed = 0, failed = 0 }
        local function log(s) report.cases[#report.cases + 1] = { name = s, passed = true }; report.passed = report.passed + 1 end
        local variants = HF_SIM_VARIANTS or { { name = "current", over = {}, tables = 2 } }   -- the guide ends with two tables (2026-11-27)
        local seeds = HF_SIM_SEEDS or { 7, 11, 23, 42, 99 }
        for _, v in ipairs(variants) do
            local dsum, gsum, nsum, n, star5, ended, firstLog, came, fed = 0, 0, 0, 0, {}, 0, true, 0, 0
            for _, seed in ipairs(seeds) do
                local o = one(f, seed, v.over, v.tables, firstLog and function(s) log("[" .. v.name .. "] " .. s) end or nil); firstLog = false
                for _, d in ipairs(o.days) do dsum = dsum + d.dayT; gsum = gsum + d.gatherT; nsum = nsum + d.nightT; n = n + 1; came = came + d.guests; fed = fed + d.served end
                star5[#star5 + 1] = o.starDay[5] or ("-(" .. o.star .. ")")
                if o.ended then ended = ended + 1 end
                local sd = {}; for s = 2, 5 do sd[#sd + 1] = "★" .. s .. "@" .. tostring(o.starDay[s] or "-") end
                log(string.format("[%s] seed %d: %s | %s | total %.0f min", v.name, seed, table.concat(sd, " "), table.concat(o.nbAt, ", "), o.clock / 60) .. " · specials " .. tostring(o.specials))
            end
            log(string.format("[%s] SUMMARY served " .. fed .. "/" .. came .. " (" .. math.floor(100 * fed / math.max(1, came)) .. "%%) · avg day %ds (gather %ds) vs night %ds · ★5 on days %s · ended %d/%d", v.name, math.floor(dsum / n), math.floor(gsum / n), math.floor(nsum / n),
                table.concat((function() local t = {}; for _, x in ipairs(star5) do t[#t + 1] = tostring(x) end; return t end)(), ","), ended, #seeds))
        end
        return report
    end
    return api
end
