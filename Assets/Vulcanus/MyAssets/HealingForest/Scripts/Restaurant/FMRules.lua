-- Fixed-map camp (port of output/prototype/site/index.html, user request 2026-11-13): pure rules and data of the
-- one-screen game. No engine API here, so the same file runs in the isolated Lua tests (Tests/Gameplay/FMRulesTests.lua).
-- ServerScriptObject FM_Rules holds this script as a factory; FMServer calls Create() once and keeps one state per player.
-- The numbers are the prototype's (the "20-minute" balance). Mini-game marks (0..100) come from the client.
---@class FMRules: MetaTables
---@type FMRules: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "FMRules" end
function this.Create(random)
    local api = {}
    local rnd = random or math.random
    local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
    local function round(v) return math.floor(v + .5) end
    local C = {
        items = { "fish", "clam", "herb", "carrot", "mush", "rice", "wood", "stone" },
        itemName = { fish = "생선", clam = "조개", herb = "허브", carrot = "당근", mush = "버섯", rice = "쌀", wood = "나무", stone = "돌" },
        -- steps: one-player panel steps; co: the steps used instead when a partner plays (client only reads these)
        recipeOrder = { "fish", "soup", "carrot", "skewer", "rice" },
        recipes = {
            fish = { name = "허브 생선구이", needs = { fish = 1, herb = 1 }, price = 40, star = 1, icon = "pan", steps = { "cutFish", "shakePan" }, co = { "coTossFish", "coGrillFish" } },
            soup = { name = "조개 수프", needs = { clam = 1 }, price = 28, star = 1, icon = "soup", steps = { "boilSoup" }, co = { "coTossClam" } },
            carrot = { name = "허브 당근구이", needs = { carrot = 1, herb = 1 }, price = 36, star = 2, icon = "carrot", steps = { "cutCarrot", "rollCarrot" }, co = { "coTossCarrot", "coGrillCarrot" } },
            skewer = { name = "버섯꼬치", needs = { mush = 2, herb = 1 }, price = 50, star = 3, icon = "mush", steps = { "skewer", "grillSkewers" }, co = { "coTossMush", "coGrillSkewer" } },
            rice = { name = "버섯 솥밥", needs = { fish = 1, clam = 1, mush = 1, rice = 1 }, price = 95, star = 4, icon = "rice", steps = { "layer", "pot" }, co = { "coFry", "coLid" } } },
        stars = { { star = 2, rep = 15, dish = "fish", serve = 2, shift = 60 }, { star = 3, rep = 40, dish = "carrot", serve = 2, shift = 80 },
            { star = 4, rep = 70, dish = "skewer", serve = 2, shift = 100 }, { star = 5, rep = 100, dish = "rice", serve = 2, shift = 120 } },
        plots = { workshop = { x = .198, y = .2 }, mushlog = { x = .183, y = .5 }, garden = { x = .196, y = .83 }, campfire = { x = .497, y = .855 }, tent = { x = .773, y = .86 } },
        blueprintOrder = { "garden", "campfire", "tent", "mushlog" },
        blueprints = { garden = { name = "텃밭", star = 1, wood = 2, stone = 2, cost = 30, effect = "당근 채집이 열려요" },
            campfire = { name = "모닥불 광장", star = 1, wood = 2, stone = 2, cost = 20, effect = "팁 +10%" },
            tent = { name = "해변 텐트", star = 2, wood = 2, stone = 2, cost = 50, effect = "손님이 더 자주 와요" },
            mushlog = { name = "버섯 원목", star = 3, wood = 2, stone = 2, cost = 40, effect = "버섯 채집이 열려요" } },
        fix = { wood = 3, stone = 2 }, buildBack = 10, buildBackScore = 85,
        -- Tables (prototype 2026-11-13): the camp starts with one. More are bought at the workshop and put on a cell of the
        -- hall grid; the rating caps how many it may have (rating + 1, at most tableMax). tableCost[n + 1] is the price of
        -- the next one when n are owned. tableStart are the cells offered first.
        tableStart = { { x = .485, y = .64 }, { x = .615, y = .64 }, { x = .355, y = .64 }, { x = .745, y = .64 }, { x = .42, y = .74 } },
        tableCost = { 0, 30, 60, 100, 150 }, tableMax = 5,
        grid = { x0 = .29, y0 = .54, dx = .065, dy = .1, cols = 8, rows = 3 },
        home = { x = .44, y = .31 }, counter = { x = .5, y = .415 }, peddler = { x = .735, y = .3 },
        nodeOrder = { "fish", "clam", "herb", "wood", "stone", "carrot", "mush" },
        nodeMax = { fish = 3, clam = 2, herb = 3, wood = 3, stone = 2, carrot = 2, mush = 2 },
        nodeNeed = { carrot = "garden", mush = "mushlog" },
        -- a gathering spot gets one use back every regen seconds (and all of them the next morning)
        regen = 40,
        -- what one finished gathering panel gives: per = "hit" counts the catches (1..3), otherwise n and +-1 by the mark
        gather = { fish = { per = "hit" }, clam = { per = "hit" }, herb = { n = 2 }, wood = { n = 2 }, stone = { n = 2 }, carrot = { n = 2 }, mush = { n = 2 } },
        gatherGood = 85, gatherPoor = 40,
        -- tools that must be bought before their spot can be used; every use wears one notch, a worn-out tool is gone
        toolOrder = { "spear", "axe", "pick" },
        tools = { spear = { name = "작살", p = "이", node = "fish", cost = 20 }, axe = { name = "도끼", p = "가", node = "wood", cost = 25 }, pick = { name = "곡괭이", p = "가", node = "stone", cost = 25 } },
        toolOf = { fish = "spear", wood = "axe", stone = "pick" }, toolUses = 3, toolUsesUp = 5, upCost = 40, rice = 8,
        -- anti-exploit rules (2026-11-14, tried on the prototype first): the peddler sells riceMax sacks a visit; a spot can
        -- be used dayExtra times more than its full stock in one day; a guest who gives up waiting costs leaveRep rating,
        -- and a dish served with less than lateAt of the patience left costs lateRep
        riceMax = 6, dayExtra = 2, leaveRep = 10, lateRep = 2, lateAt = .2,
        shift = 60, wait = 45, closingWait = 22, spawnGap = 6.5, spawnGapTent = 4, eat = 2.2, guestSpeed = .5, comeTimeout = 20,
        guestTypes = { "penguin", "otter", "rabbit" },
        -- spots on the map (picture coordinates 0..1): game = gathering panel, sheet = menu
        spots = { { id = "fish", x = .86, y = .42, icon = "fish", label = "작살", game = "spear", node = "fish" },
            { id = "clam", x = .875, y = .64, icon = "clam", label = "조개", game = "clam", node = "clam" },
            { id = "herb", x = .3, y = .34, icon = "herb", label = "허브", game = "herb", node = "herb" },
            { id = "wood", x = .06, y = .3, icon = "wood", label = "나무", game = "chop", node = "wood" },
            { id = "stone", x = .845, y = .76, icon = "stone", label = "돌", game = "pry", node = "stone" },
            { id = "cook", x = .5, y = .25, icon = "board", label = "조리대", sheet = "cook" },
            { id = "workshop", x = .198, y = .2, icon = "hammer", label = "목공소", sheet = "workshop" },
            { id = "garden", x = .196, y = .83, icon = "carrot", label = "텃밭", game = "carrot", node = "carrot", need = "garden" },
            { id = "mushlog", x = .183, y = .5, icon = "mush", label = "버섯", game = "mushroom", node = "mush", need = "mushlog" } } }
    api.Config = C
    local ASPECT = 720 / 1280

    -- First-run guide (prototype 2026-11-13): one goal at a time, in this order. While it runs, seated guests do not
    -- lose patience, so there is time to gather wood and stone and mend the workshop. The client holds the wording.
    local tutSteps = {
        function(S) return S.did.clam end, function(S) return S.did.open end, function(S) return S.did.cook end,
        function(S) return S.did.serve end, function(S) return S.did.clean end, function(S) return S.did.close end,
        function(S) return S.had.spear end,
        function(S) return S.did.fish end,
        function(S) return S.builds.workshop or (S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone) end,
        function(S) return S.builds.workshop end, function(S) return #S.tables > 1 end }
    C.tutSteps = #tutSteps
    -- While the guide runs only its own step can be done (2026-11-14). tutAllow lists, per step, what is let through as
    -- "kind" or "kind:id"; the client greys out the rest with the same list. Each spot is gathered once in the guide
    -- (S.gdone) and that one try gives at least guideMin (the workshop's repair), so no step can run short. The dish
    -- served in the guide pays guidePay whatever its mark: exactly what the guide then asks to be bought.
    C.tutAllow = { { "gather:clam" }, { "open" }, { "cook" }, { "serve" }, { "clean" }, { "close" }, { "gather:fish", "tool:spear" },
        { "gather:fish", "tool:spear" }, { "gather:wood", "gather:stone", "tool:axe", "tool:pick" }, { "workshop" }, { "workshop" } }
    C.guideMin = { wood = C.fix.wood, stone = C.fix.stone }
    C.guidePay = C.tools.spear.cost + C.tools.axe.cost + C.tools.pick.cost + C.tableCost[2]
    C.guideSay = "지금은 가이드를 먼저 따라 주세요 · 건너뛰기를 누르면 자유롭게 할 수 있어요"
    C.dayUses = {}
    for k, n in pairs(C.nodeMax) do C.dayUses[k] = n + C.dayExtra end
    function api.UsesLeft(S, node) return C.dayUses[node] - (S.used[node] or 0) end
    function api.GuidePass(S, kind, id)
        if S.tut >= #tutSteps then return true end
        if kind == "gather" and S.gdone[id] then return false end
        for _, a in ipairs(C.tutAllow[S.tut + 1]) do if a == kind or a == kind .. ":" .. tostring(id) then return true end end
        return false
    end
    local function advanceTut(S)
        local moved = false
        while S.tut < #tutSteps and tutSteps[S.tut + 1](S) do S.tut = S.tut + 1; moved = true end
        if moved and S.tut >= #tutSteps then S.say = "가이드 끝! 이제 별 다섯 캠핑장을 만들어 보세요" end
        return moved
    end
    function api.TutOn(S) return S.tut < #tutSteps end

    function api.ToolMax(S, tool) return S.tier[tool] and C.toolUsesUp or C.toolUses end
    -- Cheat flags (test tools, see handlers.Cheat below) live in S.cheat; a camp nobody cheated in has none.
    local function flag(S, key) return S.cheat ~= nil and S.cheat[key] == true end
    function api.Peddler(S) return flag(S, "peddler") or S.day % 2 == 0 end
    function api.TableCount(S) return #S.tables end
    function api.TableCap(S) return math.min(C.tableMax, S.star + 1) end
    function api.TableBusy(S, i) for _, g in ipairs(S.guests) do if g.table == i then return true end end; return false end
    function api.FreeTables(S)
        local n = 0
        for i, t in ipairs(S.tables) do if not t.dirty and not api.TableBusy(S, i) then n = n + 1 end end
        return n
    end
    function api.DirtyTables(S) local n = 0; for _, t in ipairs(S.tables) do if t.dirty then n = n + 1 end end; return n end
    function api.Snap(x, y)
        local g = C.grid
        local c = clamp(math.floor((x - g.x0) / g.dx + .5), 0, g.cols - 1)
        local r = clamp(math.floor((y - g.y0) / g.dy + .5), 0, g.rows - 1)
        return g.x0 + c * g.dx, g.y0 + r * g.dy
    end
    -- two tables may not share a cell, sit side by side in one row, or stand right behind each other
    function api.PlaceOk(S, x, y, skip)
        for i, t in ipairs(S.tables) do
            if i ~= skip then
                local dx, dy = math.abs(t.x - x), math.abs(t.y - y)
                if (dx < .125 and dy < .09) or (dx < .06 and dy < .19) then return false end
            end
        end
        return true
    end
    function api.NodeOpen(S, node) local need = C.nodeNeed[node]; return need == nil or S.builds[need] == true end
    function api.Goal(S) for _, g in ipairs(C.stars) do if g.star == S.star + 1 then return g end end end
    function api.CanClaim(S)
        local g = api.Goal(S)
        return g ~= nil and S.rep >= g.rep and (S.served[g.dish] or 0) >= g.serve and S.best >= g.shift and not S.open
    end
    function api.CanCook(S)
        if not S.open then return false end
        if not S.closing then return true end
        for _, g in ipairs(S.guests) do if g.state == "sit" or g.state == "walk" then return true end end
        return false
    end
    function api.CanMake(S, recipe)
        local r = C.recipes[recipe]; if not r then return false end
        for k, n in pairs(r.needs) do if (S.inv[k] or 0) < n then return false end end
        return true
    end
    -- guests only order dishes whose ingredients can be gathered yet: fish needs the spear bought once, carrots the
    -- garden, mushrooms the log
    function api.CanOrder(S, recipe)
        for k in pairs(C.recipes[recipe].needs) do
            if k == "fish" and not S.had.spear then return false end
            if k == "carrot" and not S.builds.garden then return false end
            if k == "mush" and not S.builds.mushlog then return false end
        end
        return true
    end
    -- what a served dish does to the rating: a good one raises it, a poor one lowers it
    function api.RepOf(q) return q >= 90 and 12 or (q >= 75 and 10 or (q >= 55 and 7 or (q >= 40 and -2 or (q >= 25 and -5 or -8)))) end
    function api.TipRate(S, q) return (q >= 90 and .25 or (q >= 80 and .15 or (q >= 60 and .05 or 0))) + (S.builds.campfire and .1 or 0) end
    function api.GatherAmount(S, node, score, hits, duo)
        local g = C.gather[node]; local tool = C.toolOf[node]
        local n = g.per == "hit" and math.max(1, math.min(3, hits or 0)) or (g.n + (score >= C.gatherGood and 1 or (score < C.gatherPoor and -1 or 0)))
        return n + (duo and 1 or 0) + ((tool and S.tier[tool]) and 1 or 0)
    end

    function api.New()
        local S = { v = 2, day = 1, coins = 0, open = false, closing = false, star = 1, rep = 0, served = {}, best = 0, shift = 0, guestsToday = 0, ended = false,
            inv = {}, regen = {}, builds = {}, tools = { spear = 0, axe = 0, pick = 0 }, tier = {}, had = {}, nodes = {}, plates = {}, guests = {},
            tables = { { x = C.tableStart[1].x, y = C.tableStart[1].y } }, did = {}, tut = 0,
            left = 0, now = 0, lastSpawn = 0, serial = 0, rev = 0,
            -- used: uses of each spot today; gdone: spots already gathered in the guide; gcoins: gold the guide gave
            used = {}, gdone = {}, riceToday = 0, gcoins = 0 }
        for _, k in ipairs(C.items) do S.inv[k] = 0 end
        for k, n in pairs(C.nodeMax) do S.nodes[k] = n end
        return S
    end

    local function pickDish(S)
        local open, top = {}, 0
        for _, id in ipairs(C.recipeOrder) do
            local r = C.recipes[id]
            if r.star <= S.star and api.CanOrder(S, id) then open[#open + 1] = id; top = math.max(top, r.star) end
        end
        if #open == 0 then return "soup" end
        local total, weights = 0, {}
        for i, id in ipairs(open) do
            local w = (C.recipes[id].star == top and 2.2 or 1) * ((id == "soup" and #open > 1 and (S.day > 1 or S.star > 1)) and .25 or 1)
            weights[i] = w; total = total + w
        end
        local roll = rnd() * total
        for i, id in ipairs(open) do roll = roll - weights[i]; if roll <= 0 then return id end end
        return open[1]
    end
    local function spawnGuest(S)
        local free
        for i, t in ipairs(S.tables) do
            if not t.dirty and not api.TableBusy(S, i) then free = i; break end
        end
        if not free then return false end
        local kinds = math.min(3, S.star)
        local kind = C.guestTypes[math.floor(rnd() * kinds) + 1] or C.guestTypes[1]
        local t = S.tables[free]; local sx, sy = .36 + (free - 1) * .07, 1.06
        local dx, dy = t.x - sx, (t.y - .085 - sy) * ASPECT
        S.serial = S.serial + 1
        S.guests[#S.guests + 1] = { id = S.serial, type = kind, table = free, dish = pickDish(S), state = "walk", wait = C.wait, wait0 = C.wait, t = 0,
            walk = math.sqrt(dx * dx + dy * dy) / C.guestSpeed, sx = sx, sy = sy }
        S.guestsToday = S.guestsToday + 1
        return true
    end
    local function findGuest(S, id) for _, g in ipairs(S.guests) do if g.id == id then return g end end end
    local function plateIndex(S, dish) for i, p in ipairs(S.plates) do if p.dish == dish then return i end end end

    -- Advances the clock. Returns true when something other than a running timer changed (the server then sends a
    -- snapshot at once); timers alone are sent on the server's regular beat.
    function api.Tick(S, dt)
        local changed = false
        -- cheats: the clock runs at S.cheat.speed (0 pauses); endless spots and unbreakable tools are topped up here
        if S.cheat then
            dt = dt * (S.cheat.speed or 1)
            if S.cheat.nodes then
                if next(S.used) then S.used = {}; changed = true end
                for _, k in ipairs(C.nodeOrder) do if api.NodeOpen(S, k) and S.nodes[k] < C.nodeMax[k] then S.nodes[k] = C.nodeMax[k]; changed = true end end
            end
            if S.cheat.tools then
                for _, t in ipairs(C.toolOrder) do
                    local m = api.ToolMax(S, t)
                    if S.tools[t] < m then S.tools[t] = m; S.had[t] = true; changed = true end
                end
            end
        end
        S.now = S.now + dt
        for _, k in ipairs(C.nodeOrder) do
            if not api.NodeOpen(S, k) or S.nodes[k] >= C.nodeMax[k] then S.regen[k] = 0
            else
                S.regen[k] = (S.regen[k] or 0) + dt
                if S.regen[k] >= C.regen then S.regen[k] = 0; S.nodes[k] = S.nodes[k] + 1; changed = true end
            end
        end
        local guide = api.TutOn(S)
        -- in the guide no guest comes after its one dish is served
        if S.open and not S.closing and S.now - S.lastSpawn > (S.builds.tent and C.spawnGapTent or C.spawnGap) and api.FreeTables(S) > 0
            and not (guide and S.did.serve) then
            S.lastSpawn = S.now
            if spawnGuest(S) then changed = true end
        end
        for i = #S.guests, 1, -1 do
            local g = S.guests[i]
            if g.state == "walk" then
                g.t = g.t + dt
                if g.t >= g.walk then g.state = "sit"; g.t = 0; changed = true end
            elseif g.state == "sit" then
                if g.coming then
                    g.come = (g.come or 0) + dt
                    -- the waiter never arrived (client gone): the plate goes back on the counter
                    if g.come > C.comeTimeout then S.plates[#S.plates + 1] = g.plate; g.plate = nil; g.coming = false; g.come = nil; changed = true end
                elseif not guide and not flag(S, "patient") then
                    g.wait = g.wait - dt
                    if g.wait <= 0 then
                        g.state = "leave"; g.t = 0; S.rep = math.max(0, S.rep - C.leaveRep)
                        S.say = "손님이 기다리다 돌아갔어요 · 평점 -" .. C.leaveRep; changed = true
                    end
                end
            elseif g.state == "eat" then
                g.t = g.t + dt
                -- the guest is done: the table stays dirty (and the money waits on it) until it is cleared
                if g.t > C.eat then g.state = "leave"; g.t = 0; S.tables[g.table].dirty = g.due; g.due = nil; changed = true end
            elseif g.state == "leave" then
                g.t = g.t + dt
                if g.t > 1 then table.remove(S.guests, i); changed = true end
            end
        end
        -- the closing clock stands still while the guide runs (it runs again once the guide is finished or skipped)
        if S.open and not S.closing and not guide then
            S.left = S.left - dt
            if S.left <= 0 then
                S.left = 0; S.closing = true; changed = true
                for _, g in ipairs(S.guests) do g.wait = math.min(g.wait, C.closingWait) end
                S.say = "영업 시간 끝 · 남은 손님이 가고 자리를 치우면 정산해요"
            end
        end
        if S.open and S.closing and #S.guests == 0 and api.DirtyTables(S) == 0 then
            S.open = false; S.closing = false; changed = true
            -- dishes do not keep until the next day: what is left on the counter is thrown away
            S.settle = { day = S.day, shift = S.shift, guests = S.guestsToday, thrown = #S.plates }
            S.plates = {}
        end
        if advanceTut(S) then changed = true end
        if changed then S.rev = S.rev + 1 end
        return changed
    end

    local handlers = {}
    function handlers.Open(S)
        if S.settle then return false, "먼저 정산을 마쳐요" end
        if S.open then return false, S.closing and "남은 손님이 가고 자리를 치우면 정산해요" or ("영업 중이에요 · " .. math.ceil(S.left) .. "초 뒤에 자동으로 마감해요") end
        S.open = true; S.closing = false; S.shift = 0; S.left = C.shift; S.lastSpawn = S.now - 4; S.did.open = true
        return true, api.TutOn(S) and "영업 시작! 가이드 중에는 마감 시간이 흐르지 않아요" or ("영업 시작! " .. C.shift .. "초 동안 손님을 받아요")
    end
    -- Gathering is two commands since 2026-11-14: GatherStart spends the try (the spot's stock, today's count of uses, a
    -- notch of the tool) when the panel opens, GatherDone gives what the panel earned. Quitting gives nothing back.
    -- "Gather" does both at once (tests and one-shot callers). Starting again while a try is open forfeits the old one.
    local function gatherStart(S, node)
        if not C.gather[node] or not api.NodeOpen(S, node) then return false, "아직 갈 수 없는 곳이에요" end
        local tool = C.toolOf[node]
        if tool and S.tools[tool] <= 0 then return false, C.tools[tool].name .. C.tools[tool].p .. " 없어요" end
        if api.UsesLeft(S, node) <= 0 then return false, "오늘은 여기서 더 모을 수 없어요 · 내일 다시 와요" end
        if S.nodes[node] <= 0 then return false, "다 모았어요 · " .. math.ceil(C.regen - (S.regen[node] or 0)) .. "초 뒤에 다시 자라요" end
        local guide = api.TutOn(S)
        S.nodes[node] = S.nodes[node] - 1; S.used[node] = (S.used[node] or 0) + 1
        local broke
        if tool then
            S.tools[tool] = S.tools[tool] - 1
            if S.tools[tool] <= 0 then broke = C.tools[tool].name .. C.tools[tool].p .. " 부서졌어요 · 새로 사야 해요" end
        end
        if guide then S.gdone[node] = true end
        S.gathering = { node = node, guide = guide }
        return true, nil, { broke = broke }
    end
    local function gatherDone(S, c)
        local g = S.gathering; if not g then return false, "채집 중이 아니에요" end
        S.gathering = nil
        local node = g.node
        local score = clamp(tonumber(c.score) or 0, 0, 100); local duo = c.duo == true
        local n = api.GatherAmount(S, node, score, math.floor(tonumber(c.hits) or 0), duo)
        if g.guide then n = math.max(n, C.guideMin[node] or 1) end
        S.inv[node] = S.inv[node] + n; S.did[node] = true
        return true, C.itemName[node] .. " +" .. n .. " · 솜씨 " .. round(score) .. (score >= C.gatherGood and " · 풍작!" or "") .. (duo and " · 동료 몫 +1" or ""), { gained = n }
    end
    function handlers.GatherStart(S, c) return gatherStart(S, c.node) end
    function handlers.GatherDone(S, c) return gatherDone(S, c) end
    function handlers.GatherQuit(S) S.gathering = nil; return true end
    function handlers.Gather(S, c)
        local ok, say, extra = gatherStart(S, c.node)
        if not ok then return false, say end
        local ok2, say2, extra2 = gatherDone(S, c)
        extra2.broke = extra.broke
        return ok2, say2, extra2
    end
    function handlers.Cook(S, c)
        local r = C.recipes[c.recipe]
        if not r or r.star > S.star then return false, "아직 만들 수 없는 요리예요" end
        if not api.CanCook(S) then return false, S.open and "손님이 모두 떠나 조리할 수 없어요" or "영업을 시작해야 조리할 수 있어요" end
        if S.cooking then return false, "이미 조리 중이에요" end
        if not api.CanMake(S, c.recipe) then return false, "재료가 모자라요" end
        for k, n in pairs(r.needs) do S.inv[k] = S.inv[k] - n end
        S.cooking = c.recipe
        return true
    end
    function handlers.CookDone(S, c)
        local id = S.cooking; if not id then return false, "조리 중인 요리가 없어요" end
        S.cooking = nil; S.did.cook = true
        local score = clamp(tonumber(c.score) or 0, 0, 100)
        S.plates[#S.plates + 1] = { dish = id, q = score }
        if c.duo == true then S.plates[#S.plates + 1] = { dish = id, q = score } end
        return true, C.recipes[id].name .. " 완성 · 조리대에 올렸어요 · 손님 말풍선을 눌러 갖다주세요"
    end
    -- The cook quit the panel: the ingredients are gone (as in the prototype), nothing is plated.
    function handlers.CookQuit(S) S.cooking = nil; return true end
    function handlers.Serve(S, c)
        local g = findGuest(S, c.guest)
        if not g or g.state ~= "sit" or g.coming then return false end
        local i = plateIndex(S, g.dish)
        if not i then return false, C.recipes[g.dish].name .. " 접시가 없어요 · 조리대에서 만들어요" end
        g.plate = table.remove(S.plates, i); g.coming = true; g.come = 0
        return true
    end
    -- The plate reaches the guest: the rating goes up now, the money is paid when the table is cleared (Clean).
    function handlers.Deliver(S, c)
        local g = findGuest(S, c.guest)
        if not g or not g.coming then
            return false, "손님이 먼저 떠났어요 · 음식은 조리대에 다시 뒀어요"
        end
        local plate = g.plate; g.plate = nil; g.coming = false; g.come = nil
        if g.state ~= "sit" then S.plates[#S.plates + 1] = plate; return false, "손님이 먼저 떠났어요 · 음식은 조리대에 다시 뒀어요" end
        local r = C.recipes[plate.dish]
        -- in the guide the dish pays guidePay whatever its mark; "sale" is what counts as the day's sales
        local sale = r.price + round(r.price * api.TipRate(S, plate.q))
        local guide = api.TutOn(S)
        local pay = guide and C.guidePay or sale
        local left = g.wait / g.wait0
        local fast, late = left > .5, left < C.lateAt
        local rep = api.RepOf(plate.q) + (fast and 2 or 0) - (late and C.lateRep or 0)
        S.rep = math.max(0, S.rep + rep); S.did.serve = true
        S.served[plate.dish] = (S.served[plate.dish] or 0) + 1
        g.state = "eat"; g.t = 0; g.q = plate.q; g.due = { pay = pay, dish = plate.dish, sale = sale, guide = guide or nil }
        return true, r.name .. " 서빙 · 평점 " .. (rep >= 0 and "+" or "") .. rep .. (fast and " · 빠른 서빙 +2" or (late and (" · 늦은 서빙 -" .. C.lateRep) or ""))
            .. (rep < 0 and " · 손님이 실망했어요" or "") .. (guide and (" · 가이드 보상 " .. C.guidePay .. " G") or "") .. " · 다 먹으면 자리를 치워요"
    end
    function handlers.Clean(S, c)
        local t = S.tables[tonumber(c.table) or 0]
        if not t or not t.dirty then return false end
        local d = t.dirty; local pay = d.pay; t.dirty = nil
        -- the guide's fixed pay is not a day's sales (the rating conditions use those): only the dish's own price counts
        S.coins = S.coins + pay; S.shift = S.shift + (d.sale or pay); S.best = math.max(S.best, S.shift); S.did.clean = true
        if d.guide then S.gcoins = (S.gcoins or 0) + pay end
        return true, "자리 정리 · +" .. pay .. " G"
    end
    function api.CanBuyTable(S)
        local n = #S.tables
        return S.builds.workshop == true and not S.open and n < api.TableCap(S) and S.coins >= C.tableCost[n + 1]
    end
    function handlers.BuyTable(S, c)
        if not api.CanBuyTable(S) then return false, S.open and "영업 중에는 살 수 없어요" or "지금은 살 수 없어요" end
        local x, y = api.Snap(tonumber(c.x) or 0, tonumber(c.y) or 0)
        if not api.PlaceOk(S, x, y) then return false, "다른 테이블과 너무 가까워요" end
        local cost = C.tableCost[#S.tables + 1]
        S.coins = S.coins - cost; S.tables[#S.tables + 1] = { x = x, y = y }
        return true, "테이블을 놓았어요 · -" .. cost .. " G"
    end
    function handlers.MoveTable(S, c)
        local i = tonumber(c.table) or 0; local t = S.tables[i]
        if not t or S.open then return false, S.open and "영업 중에는 옮길 수 없어요" or nil end
        if t.dirty then return false, "먼저 자리를 치워요" end
        local x, y = api.Snap(tonumber(c.x) or 0, tonumber(c.y) or 0)
        if not api.PlaceOk(S, x, y, i) then return false, "다른 테이블과 너무 가까워요" end
        t.x = x; t.y = y
        return true, "테이블을 옮겼어요"
    end
    function handlers.BuyTool(S, c)
        local t = C.tools[c.tool]; if not t then return false end
        local max = api.ToolMax(S, c.tool)
        if S.tools[c.tool] >= max or S.coins < t.cost then return false end
        S.coins = S.coins - t.cost; S.had[c.tool] = true; S.tools[c.tool] = max
        return true, t.name .. " 구매 · " .. max .. "번 쓸 수 있어요"
    end
    function handlers.UpTool(S, c)
        local t = C.tools[c.tool]; if not t then return false end
        if S.tier[c.tool] or not S.builds.workshop or S.coins < C.upCost then return false end
        S.coins = S.coins - C.upCost; S.tier[c.tool] = true
        if S.tools[c.tool] > 0 then S.tools[c.tool] = S.tools[c.tool] + 2 end
        return true, "튼튼한 " .. t.name .. " · " .. C.toolUsesUp .. "번 쓰고 수확 +1"
    end
    function handlers.BuyRice(S)
        if not api.Peddler(S) then return false end
        if (S.riceToday or 0) >= C.riceMax then return false, "오늘 팔 쌀은 다 팔렸어요" end
        if S.coins < C.rice then return false end
        S.coins = S.coins - C.rice; S.inv.rice = S.inv.rice + 1; S.riceToday = (S.riceToday or 0) + 1
        return true
    end
    function handlers.Fix(S)
        if S.builds.workshop or S.inv.wood < C.fix.wood or S.inv.stone < C.fix.stone then return false end
        S.inv.wood = S.inv.wood - C.fix.wood; S.inv.stone = S.inv.stone - C.fix.stone; S.builds.workshop = true
        return true, "목공소 수리 완료!"
    end
    function api.CanBuild(S, id)
        local b = C.blueprints[id]
        return b ~= nil and S.builds.workshop == true and not S.builds[id] and b.star <= S.star and S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= b.cost
    end
    -- Building is two commands since 2026-11-14: BuildStart pays the wood, stone and coins when the panel opens, Build
    -- finishes it when the panel ends (a sturdy job gets buildBack coins back). Quitting gives nothing back. A lone
    -- "Build" with nothing started does both at once.
    local function buildStart(S, id)
        local b = C.blueprints[id]
        if not api.CanBuild(S, id) then return false, "지을 수 없어요" end
        S.inv.wood = S.inv.wood - b.wood; S.inv.stone = S.inv.stone - b.stone; S.coins = S.coins - b.cost
        S.building = id
        return true
    end
    function handlers.BuildStart(S, c) return buildStart(S, c.id) end
    function handlers.BuildQuit(S) S.building = nil; return true end
    function handlers.Build(S, c)
        if not S.building then
            local ok, say = buildStart(S, c.id)
            if not ok then return false, say end
        end
        local id = S.building; local b = C.blueprints[id]; S.building = nil
        local score = clamp(tonumber(c.score) or 0, 0, 100)
        local back = score >= C.buildBackScore and C.buildBack or 0
        S.coins = S.coins + back; S.builds[id] = true
        if id == "garden" then S.nodes.carrot = C.nodeMax.carrot end
        if id == "mushlog" then S.nodes.mush = C.nodeMax.mush end
        return true, b.name .. " 완성! " .. b.effect .. (back > 0 and " · 튼튼하게 지어 " .. back .. " G 절약" or "")
    end
    function handlers.Claim(S)
        if not api.CanClaim(S) then return false end
        local g = api.Goal(S); S.star = g.star
        local opened = {}
        for _, id in ipairs(C.recipeOrder) do if C.recipes[id].star == S.star then opened[#opened + 1] = C.recipes[id].name end end
        local extra
        if S.star == 5 and not S.ended then S.ended = true; extra = { ending = true } end
        return true, "★" .. S.star .. " 달성!" .. (#opened > 0 and " 새 요리: " .. table.concat(opened, ", ") or ""), extra
    end
    function handlers.NextDay(S)
        if not S.settle then return false end
        -- the night keeps every spot's stock and regrowth; only the day's count of uses and the peddler's stock are new
        S.settle = nil; S.day = S.day + 1; S.shift = 0; S.guestsToday = 0; S.used = {}; S.riceToday = 0
        return true, S.day .. "일차 아침이에요" .. (api.Peddler(S) and " · 행상이 왔어요" or "")
    end

    -- ---- cheats: test tools (user request 2026-11-14, a port of the prototype's cheat drawer). Each one only edits the
    -- state the rules above already use. C.cheats = false switches all of them off (the client then hides its cheat
    -- button). The mini-game tools, fast walk and the state read-out are client-only and are not here. ----
    C.cheats = true
    C.cheatSpeeds = { 0, .5, 1, 2, 4, 8 }
    local function cheatState(S) S.cheat = S.cheat or { speed = 1 }; return S.cheat end
    local function fillNodes(S) for _, k in ipairs(C.nodeOrder) do if api.NodeOpen(S, k) then S.nodes[k] = C.nodeMax[k] end end end
    local function buildNow(S, id)
        S.builds[id] = true
        for node, need in pairs(C.nodeNeed) do if need == id then S.nodes[node] = C.nodeMax[node] end end
    end
    local function fillTools(S) for _, t in ipairs(C.toolOrder) do S.tier[t] = true; S.had[t] = true; S.tools[t] = api.ToolMax(S, t) end end
    local function hallIdle(S) return not S.open and #S.guests == 0 and api.DirtyTables(S) == 0 end
    local function allTables(S) S.tables = {}; for i, t in ipairs(C.tableStart) do S.tables[i] = { x = t.x, y = t.y } end end
    local cheats = {}
    function cheats.coins(S, c)
        local n = clamp(math.floor(tonumber(c.n) or 0), 0, 100000)
        if n == 0 then S.coins = 0; return true, "돈을 비웠어요" end
        S.coins = S.coins + n; return true, "+" .. n .. " G"
    end
    function cheats.rep(S) S.rep = S.rep + 20; return true, "평점 +20" end
    function cheats.mats(S) for _, k in ipairs({ "fish", "clam", "herb", "carrot", "mush", "rice" }) do S.inv[k] = S.inv[k] + 5 end; return true, "요리 재료 전부 +5" end
    function cheats.lumber(S) S.inv.wood = S.inv.wood + 10; S.inv.stone = S.inv.stone + 10; return true, "나무·돌 +10" end
    function cheats.invMax(S) for _, k in ipairs(C.items) do S.inv[k] = 99 end; return true, "재료를 전부 99개로 맞췄어요" end
    function cheats.invClear(S) for _, k in ipairs(C.items) do S.inv[k] = 0 end; return true, "재료를 비웠어요" end
    function cheats.star(S, c)
        S.star = clamp(math.floor(tonumber(c.n) or 1), 1, 5)
        local names = {}
        for _, id in ipairs(C.recipeOrder) do if C.recipes[id].star <= S.star then names[#names + 1] = C.recipes[id].name end end
        return true, "★" .. S.star .. "로 맞췄어요 · 요리: " .. table.concat(names, ", ")
    end
    -- fills the three conditions of the next rating; the rating itself is still claimed the normal way
    function cheats.goal(S)
        local g = api.Goal(S); if not g then return false, "이미 ★5예요" end
        S.rep = math.max(S.rep, g.rep); S.served[g.dish] = math.max(S.served[g.dish] or 0, g.serve); S.best = math.max(S.best, g.shift)
        return true, "★" .. g.star .. " 조건을 채웠어요 · " .. (S.open and "마감한 뒤에 받을 수 있어요" or "왼쪽 위 별을 눌러요")
    end
    function cheats.build(S, c)
        local id = c.id
        if id ~= "workshop" and not C.blueprints[id] then return false end
        if S.builds[id] then return false, "이미 지었어요" end
        buildNow(S, id)
        return true, (id == "workshop" and "목공소" or C.blueprints[id].name) .. " 완성"
    end
    -- all five tables on their first cells, whatever the rating allows; not while anyone sits or a table is dirty
    function cheats.tables(S)
        if not hallIdle(S) then return false, "영업 중이거나 손님·치울 자리가 있으면 바꿀 수 없어요" end
        allTables(S); return true, "테이블 " .. #S.tables .. "개를 놓았어요"
    end
    function cheats.tools(S) fillTools(S); return true, "도구를 모두 강화해서 채웠어요" end
    function cheats.tut(S) S.tut = #tutSteps; return true, "가이드를 건너뛰었어요" end
    function cheats.all(S)
        S.star = 5; buildNow(S, "workshop")
        for _, id in ipairs(C.blueprintOrder) do buildNow(S, id) end
        fillTools(S); cheats.mats(S); cheats.lumber(S); S.coins = S.coins + 1000; S.tut = #tutSteps
        if hallIdle(S) then allTables(S) end
        return true, "전부 열었어요 · ★5, 시설, 도구, 재료, 1000 G"
    end
    function cheats.shift(S) if not S.open or S.closing then return false, "영업 중이 아니에요" end; S.left = S.left + 60; return true, "영업 시간 +60초" end
    function cheats.close(S)
        if not S.open or S.closing then return false, "영업 중이 아니에요" end
        if api.TutOn(S) then return false, "가이드 중에는 마감 시간이 멈춰 있어요 · 가이드를 건너뛰면 흘러요" end
        S.left = 0; return true, "영업을 바로 마감해요"
    end
    function cheats.day(S)
        if S.open then return false, "영업을 마친 뒤에 넘길 수 있어요" end
        S.settle = nil; S.day = S.day + 1; S.shift = 0; S.guestsToday = 0; S.used = {}; S.riceToday = 0
        return true, S.day .. "일차로 넘겼어요" .. (api.Peddler(S) and " · 행상이 왔어요" or "")
    end
    function cheats.guest(S)
        if not S.open or S.closing then return false, "영업 중에만 부를 수 있어요" end
        if not spawnGuest(S) then return false, "빈 테이블이 없어요" end
        S.lastSpawn = S.now; return true, "손님을 불렀어요"
    end
    -- one 95-mark plate for every waiting order that has no plate on the counter yet
    function cheats.plates(S)
        local want, n = {}, 0
        for _, g in ipairs(S.guests) do if (g.state == "walk" or g.state == "sit") and not g.coming then want[g.dish] = (want[g.dish] or 0) + 1 end end
        for _, p in ipairs(S.plates) do if want[p.dish] then want[p.dish] = want[p.dish] - 1 end end
        for _, dish in ipairs(C.recipeOrder) do
            for _ = 1, want[dish] or 0 do S.plates[#S.plates + 1] = { dish = dish, q = 95 }; n = n + 1 end
        end
        if n == 0 then return false, "기다리는 주문이 없거나 접시가 이미 있어요" end
        return true, "주문에 맞춰 95점 접시 " .. n .. "개를 조리대에 올렸어요"
    end
    function cheats.refill(S) fillNodes(S); S.used = {}; return true, "채집 지점을 모두 채우고 오늘 횟수도 되돌렸어요" end
    local flagNames = { peddler = "행상 매일 오기", patient = "손님 무한 대기", nodes = "채집 무제한", tools = "도구 안 닳음" }
    function cheats.flag(S, c)
        local name = flagNames[c.key]; if not name then return false end
        local ch = cheatState(S); ch[c.key] = not ch[c.key]
        return true, name .. (ch[c.key] and " 켬" or " 끔")
    end
    function cheats.speed(S, c)
        local n = tonumber(c.n)
        for _, v in ipairs(C.cheatSpeeds) do
            if v == n then cheatState(S).speed = v; return true, "시간 속도 " .. (v == 0 and "정지" or (v .. "x")) end
        end
        return false
    end
    function handlers.Cheat(S, c)
        if not C.cheats then return false, "치트가 꺼져 있어요" end
        local f = cheats[c.op]; if not f then return false end
        return f(S, c)
    end

    -- Runs one client command. Returns ok, a line to show (or nil) and optional extra result fields.
    -- In the guide the clock stands still, so the shift is closed by hand at the guide's own step. Guests still waiting
    -- go home without a rating penalty; a guest who is eating finishes first.
    function handlers.Close(S)
        if not S.open or S.closing then return false, S.closing and "남은 손님이 가고 자리를 치우면 정산해요" or nil end
        if not api.TutOn(S) then return false, "영업 중이에요 · " .. math.ceil(S.left) .. "초 뒤에 자동으로 마감해요" end
        S.did.close = true; S.closing = true
        for _, g in ipairs(S.guests) do if (g.state == "sit" or g.state == "walk") and not g.coming then g.state = "leave"; g.t = 0 end end
        return true, "영업을 마감해요 · 식사가 끝난 자리를 치우면 정산해요"
    end
    -- Skipping the guide takes back the gold it gave (what was bought with it stays); a guide payment still waiting on a
    -- table becomes the dish's plain price.
    function handlers.SkipGuide(S)
        if not api.TutOn(S) then return false end
        local lost = math.min(S.coins, S.gcoins or 0)
        S.coins = S.coins - lost; S.gcoins = 0
        for _, t in ipairs(S.tables) do if t.dirty and t.dirty.guide then t.dirty.pay = t.dirty.sale; t.dirty.guide = nil end end
        for _, g in ipairs(S.guests) do if g.due and g.due.guide then g.due.pay = g.due.sale; g.due.guide = nil end end
        S.tut = #tutSteps
        return true, "가이드를 건너뛰었어요" .. (lost > 0 and (" · 가이드에서 받은 " .. lost .. " G는 사라졌어요") or " · 이제 자유롭게 운영해요"), { lost = lost }
    end

    -- What the guide must allow for a command to run (nil = always: follow-ups of a panel, next day, cheats, skipping).
    local needOf = { Open = "open", Close = "close", Cook = "cook", Serve = "serve", Clean = "clean", BuyRice = "peddler", Claim = "star",
        UpTool = "workshop", Fix = "workshop", BuyTable = "workshop", MoveTable = "workshop", BuildStart = "workshop", Build = "workshop" }
    function api.Need(c)
        local a = c.action
        if a == "Gather" or a == "GatherStart" then return "gather", c.node end
        if a == "BuyTool" then return "tool", c.tool end
        return needOf[a]
    end
    function api.Command(S, c)
        local h = type(c) == "table" and handlers[c.action] or nil
        if not h then return false, nil end
        local kind, id = api.Need(c)
        if kind and not (c.action == "Build" and S.building) and not api.GuidePass(S, kind, id) then return false, C.guideSay end
        local ok, say, extra = h(S, c)
        if ok then S.rev = S.rev + 1; advanceTut(S) end
        return ok, say, extra
    end
    return api
end
