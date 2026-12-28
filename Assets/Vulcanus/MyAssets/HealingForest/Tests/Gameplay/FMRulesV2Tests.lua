-- Isolated tests of the HealingForestV2 rules in FMRules.lua (camps of mode "single" and "multi": day and night, free
-- building, clearing, decorations, the peddler's rotating goods). Run: bash output/tools/luarun/run_fm_v2_tests.sh
-- The numbers and lines are those of output/prototype/camp3d_game.html (the mode where Q() is false).
---@class FMRulesV2Tests: MetaTables
---@type FMRulesV2Tests: MetaTables
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    function api.Run(f)
        local report = { cases = {}, passed = 0, failed = 0 }
        local function test(name, fn)
            local ok, why = pcall(fn)
            report.cases[#report.cases + 1] = { name = name, passed = ok, reason = tostring(why) }
            if ok then report.passed = report.passed + 1 else report.failed = report.failed + 1 end
        end
        local function eq(a, b) assert(a == b, tostring(a) .. " ~= " .. tostring(b)) end
        local function near(a, b) assert(math.abs(a - b) < 1e-6, tostring(a) .. " ~= " .. tostring(b)) end
        local function seeded(seed) local v = seed; return function() v = (v * 1103515245 + 12345) % 2147483648; return v / 2147483648 end end
        local function run(r, S, seconds) local t = 0; while t < seconds do r.Tick(S, .1); t = t + .1 end end
        -- a camp past its guide, with the workshop mended, everything unlocked and plenty to spend
        local function camp(gm, seed)
            local r = f.FMRules.Create(seeded(seed or 7)); local S = r.New(gm or "single", true)
            S.tut = r.Config.v2.tutSteps; S.builds.workshop = true; S.coins = 5000; S.inv.wood = 99; S.inv.stone = 99; S.rep = 9000; S.repBest = 9000   -- (the gates run to 8600 since 2026-12-14)
            -- the forest is cleared (the camp starts hemmed in by trees); S.cut = {} puts it back
            for _, o in ipairs(r.Land(S)) do if o.w then S.cut[tostring(o.id)] = true end end
            return r, S, r.Config.v2
        end
        -- a building that simply stands (off the land, in the way of nothing): for what it does, not how it is built
        local function put(r, S, type_)
            local b = r.Config.v2.bld[type_]; S.seq = S.seq + 1
            local p = { id = S.seq, type = type_, x = 5 + S.seq, y = 5 }
            if b.node then p.stock = r.Config.v2.bmax[b.node]; p.regen = 0 end
            S.placed[#S.placed + 1] = p; return p
        end
        local BOX = { forest = { -.8, -.2, .4, 1.4 }, hall = { .25, .66, .45, .86 }, beach = { .7, .86, 1.1, 1.6 }, any = { .0, .86, .2, 1.0 } }
        -- the first place of a zone where a thing of this type may stand
        local function spot(r, S, type_, zone)
            local V = r.Config.v2; local b = BOX[zone or (type_ == "table" and "hall") or (V.bld[type_] and V.bld[type_].zone) or "any"]
            local y = b[3]
            while y <= b[4] do
                local x = b[1]
                while x <= b[2] do
                    local sx, sy = r.SnapLand(x, y)
                    if not r.WhyNot(S, type_, sx, sy) then return sx, sy end
                    x = x + V.snap.dx
                end
                y = y + V.snap.dy
            end
            error("no free spot for " .. type_)
        end
        local function build(r, S, type_)
            local x, y = spot(r, S, type_)
            local ok, say = r.Command(S, { action = "Construct", type = type_, x = x, y = y, scores = { 90, 90 } }); assert(ok, tostring(say))
            return S.placed[#S.placed]
        end
        -- opens the night with only soup on the menu and waits until the first guest sits
        local function seat(r, S)
            S.inv.clam = S.inv.clam + 20
            assert(r.Command(S, { action = "Open" })); run(r, S, 9)
            local g = S.guests[1]; assert(g and g.state == "sit", "no guest sat"); eq(g.dish, "soup")
            return g
        end
        local function serve(r, S, g, q)
            S.plates[#S.plates + 1] = { dish = g.dish, q = q }
            assert(r.Command(S, { action = "Serve", guest = g.id }))
            return r.Command(S, { action = "Deliver", guest = g.id })
        end
        local function has(list, key) for _, k in ipairs(list) do if k == key then return true end end; return false end
        -- moves the calendar to a peddler day whose four changing goods include this one
        local function dayWith(r, S, key)
            for d = 2, 400, 2 do S.day = d; r.Tick(S, 0); if has(S.ped.keys, key) then return d end end
            error("the peddler never brings " .. key)
        end

        test("1 a single camp starts with the three tools (3 uses each), no forest state in S, and its own 10-step guide", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single", true); local V = r.Config.v2
            eq(S.tools.spear, 3); eq(S.tools.axe, 3); eq(S.tools.pick, 3); eq(S.had.spear, true); eq(S.had.axe, true); eq(S.had.pick, true)
            eq(#S.placed, 0); eq(S.seq, 0); eq(S.repBest, 0); eq(S.saw, nil); eq(next(S.nb), nil); eq(next(S.cut), nil); eq(S.objs, nil)
            eq(S.nodes.fish, 2); eq(S.nodes.clam, 2); eq(S.nodes.herb, 2); eq(S.nodes.wood, 2); eq(S.nodes.stone, 2); eq(S.nodes.carrot, nil); eq(S.nodes.mush, nil)
            eq(V.tutSteps, 10); eq(#V.tutText, 10); eq(#V.tutAllow, 10); eq(V.guidePay, 50); eq(V.guideMin.wood, 3); eq(V.guideMin.stone, 2); eq(V.guideMin.clam, 4); eq(V.guideGuests, 1)
            eq(V.guidePay, r.Config.tools.axe.cost + r.Config.tools.pick.cost)
            eq(V.tutText[1], "낮에는 재료를 모아요 · 조개 아이콘을 눌러요"); eq(V.tutText[6], "영업 마감을 눌러 오늘 영업을 끝내요")
            eq(V.tutText[7], "번 돈으로 도구를 사요 · 목공소를 눌러 도끼와 곡괭이를 사요"); eq(V.tutText[10], "목공소를 눌러 테이블을 하나 더 놓아요 · 가이드에서는 무료예요")
            eq(S.tut, 0); eq(r.TutOn(S), true); eq(r.TutOn(r.New("multi")), true); eq(r.New("multi").tut, 0); eq(r.TutSteps(r.New("multi")), 7); eq(r.TutSteps(S), 10)
            -- the old camps are untouched
            local Q = r.New("quick"); eq(Q.tools.spear, 0); eq(Q.placed, nil); eq(Q.nodes.carrot, 2); eq(r.Config.tutSteps, 11)
            -- 2026-11-29: a Single camp as a player starts it has no tools (its guide has them bought); a room of two has all three
            local P = r.New("single"); eq(P.tools.spear, 0); eq(P.tools.axe, 0); eq(P.tools.pick, 0); eq(P.had.axe, false)
            local M = r.New("multi"); eq(M.tools.spear, 3); eq(M.tools.axe, 3); eq(M.tools.pick, 3)
        end)
        test("1 a room of two has its own 7-step guide (2026-12-01): the shared night, then a free second table; cooking together gives one plate", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("multi"); local V = r.Config.v2
            eq(V.co.tutSteps, 7); eq(#V.co.tutText, 7); eq(#V.co.tutAllow, 7); eq(S.builds.workshop, true); eq(S.tools.axe, 3)
            -- only the step's own doing goes through
            local ok, say = r.Command(S, { action = "Open" }); eq(ok, false); eq(say, r.Config.guideSay)
            assert(r.Command(S, { action = "Gather", node = "clam", score = 0, hits = 0, duo = true })); eq(S.tut, 1); eq(S.inv.clam >= 4, true)
            assert(r.Command(S, { action = "Open" })); eq(S.tut, 2)
            local clams = S.inv.clam
            assert(r.Command(S, { action = "Cook", recipe = "soup", duo = true })); eq(S.cooking.n, 1); eq(S.inv.clam, clams - 2)
            assert(r.Command(S, { action = "CookDone", score = 80, duo = true })); eq(#S.plates, 1); eq(S.tut, 3)
            local g; for _ = 1, 400 do r.Tick(S, .25); g = S.guests[1]; if g and g.state == "sit" then break end end
            assert(g and g.state == "sit"); eq(g.dish, "soup")
            assert(r.Command(S, { action = "Serve", guest = g.id })); assert(r.Command(S, { action = "Deliver", guest = g.id })); eq(S.tut, 4)
            for _ = 1, 400 do r.Tick(S, .25); if S.tables[1].dirty then break end end
            assert(r.Command(S, { action = "Clean", table = 1 })); eq(S.tut, 5); eq(S.coins, V.guidePay)
            assert(r.Command(S, { action = "Close" })); eq(S.tut, 6)
            for _ = 1, 400 do r.Tick(S, .25); if not S.open then break end end
            eq(S.open, false); eq(r.CostOf(S, "table"), 0); eq(r.GuidePass(S, "table"), true); eq(r.GuidePass(S, "gather", "wood"), false)
            -- skipping ends it for both
            assert(r.Command(S, { action = "SkipGuide" })); eq(S.tut, 7); eq(r.TutOn(S), false)
        end)
        test("1 the guide hands out no tools: they are bought with what its night paid; skipping keeps the gold and the tools so far", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single")
            assert(r.Command(S, { action = "Gather", node = "clam", score = 0, hits = 0 })); eq(S.tut, 1)
            eq(S.tools.axe, 0); eq(S.tools.pick, 0); eq(S.tools.spear, 0); eq(S.had.axe, false)
            -- skipped with gold and the axe bought: both stay; the spear and the pick are bought
            S.coins = 60; S.gcoins = 60; S.tools.axe = 3; S.had.axe = true
            local ok, say = r.Command(S, { action = "SkipGuide" }); assert(ok)
            eq(say, "가이드를 건너뛰었어요 · 지금까지 받은 돈과 도구는 그대로예요 · 작살·곡괭이는 목공소에서 사요")
            eq(S.coins, 60); eq(S.tools.axe, 3); eq(S.tools.spear, 0); eq(r.TutOn(S), false)
            -- skipped before any step: nothing at all
            local S2 = r.New("single"); assert(r.Command(S2, { action = "SkipGuide" })); eq(S2.tools.axe, 0); eq(S2.tools.pick, 0); eq(S2.tools.spear, 0); eq(S2.coins, 0)
            -- the whole guide gives no tool at its end either
            local S3 = r.New("single"); S3.tut = 9; S3.builds.workshop = true; S3.tools.axe = 1
            local tx, ty = spot(r, S3, "table")
            assert(r.Command(S3, { action = "Place", type = "table", x = tx, y = ty })); eq(r.TutOn(S3), false); eq(S3.tools.spear, 0); eq(S3.tools.axe, 1); eq(S3.tools.pick, 0)
        end)
        test("1 the guide: clams, a night of one guest, the axe and the pick bought with its pay, wood and stone, the repair game, a free table", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single"); local V = r.Config.v2
            local ok, say = r.Command(S, { action = "Open" }); eq(ok, false); eq(say, r.Config.guideSay)
            eq(r.Command(S, { action = "Gather", node = "wood", score = 90 }), false)
            assert(r.Command(S, { action = "Gather", node = "clam", score = 0, hits = 0 })); eq(S.inv.clam, 4); eq(S.tut, 1)
            eq(r.Command(S, { action = "Gather", node = "clam", score = 90, hits = 3 }), false)
            ok, say = r.Command(S, { action = "Open" }); assert(ok); eq(say, "밤이 됐어요! 가이드 중에는 마감 시간이 흐르지 않아요"); eq(S.tut, 2)
            ok, say = r.Command(S, { action = "Close" }); eq(ok, false); eq(say, "가이드 중에는 마감 시간이 흐르지 않아요")
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); eq(S.inv.clam, 2); assert(r.Command(S, { action = "CookDone", score = 10 })); eq(S.tut, 3)
            run(r, S, 9); local g = S.guests[1]; eq(g.state, "sit"); run(r, S, 60); eq(g.wait, g.wait0); eq(S.left, 75)
            -- one guest comes in the guide's night
            eq(S.guestsToday, 1); eq(#S.guests, 1)
            assert(r.Command(S, { action = "Serve", guest = g.id })); ok, say = r.Command(S, { action = "Deliver", guest = g.id }); assert(ok)
            assert(say:find("가이드 보상 50 G", 1, true), say); eq(S.tut, 4)
            run(r, S, 4); assert(r.Command(S, { action = "Clean", table = g.table })); eq(S.coins, 50); eq(S.shift, 26); eq(S.tut, 5)
            run(r, S, 20); eq(S.guestsToday, 1)
            ok, say = r.Command(S, { action = "Close" }); assert(ok); eq(say, "영업을 마감해요 · 식사가 끝난 자리를 치우면 정산해요"); eq(S.tut, 6); eq(r.TutOn(S), true)
            run(r, S, 3); assert(S.settle); eq(S.open, false)
            ok, say = r.Command(S, { action = "NextDay" }); assert(ok)
            -- the tools step: only the axe and the pick, bought with the night's 50 G
            ok, say = r.Command(S, { action = "BuyTool", tool = "spear" }); eq(ok, false); eq(say, r.Config.guideSay)
            eq(r.Command(S, { action = "Gather", node = "wood", score = 90 }), false)
            assert(r.Command(S, { action = "BuyTool", tool = "axe" })); eq(S.coins, 25); eq(S.tut, 6)
            assert(r.Command(S, { action = "BuyTool", tool = "pick" })); eq(S.coins, 0); eq(S.tut, 7)
            assert(r.Command(S, { action = "Gather", node = "wood", score = 0 })); eq(S.inv.wood, 3); eq(S.tools.axe, 2)
            eq(r.Command(S, { action = "Gather", node = "wood", score = 90 }), false)
            assert(r.Command(S, { action = "Gather", node = "stone", score = 0 })); eq(S.inv.stone, 2); eq(S.tut, 8)
            eq(r.Command(S, { action = "Open" }), false)
            ok, say = r.Command(S, { action = "Fix", scores = { 90, 90 } }); assert(ok); eq(say, "목공소 수리 완료! 이제 목공소에서 캠핑장을 지어요"); eq(S.tut, 9)
            eq(r.Command(S, { action = "BuySaw" }), false)
            -- the table step: only a table may be put down, and the guide's one costs nothing
            eq(r.Command(S, { action = "Open" }), false); eq(r.CostOf(S, "table"), 0)
            local tx, ty = spot(r, S, "table")
            eq(r.Command(S, { action = "Place", type = "pot", x = tx, y = ty }), false)
            ok, say = r.Command(S, { action = "Place", type = "table", x = tx, y = ty }); assert(ok, say); eq(say, "테이블을 놓았어요 · -0 G"); eq(#S.tables, 2); eq(S.coins, 0); eq(S.tut, 10); eq(r.TutOn(S), false)
            eq(S.say, V.tutEnd); eq(V.tutEnd, "가이드 끝! 낮에는 채집과 건설, 밤에는 요리예요 · 작살은 목공소에서 사요 · 채집 건물을 지으면 더 많이 모을 수 있어요")
            eq(r.CostOf(S, "table"), 100); eq(S.tools.spear, 0)
        end)
        test("1c the camp's own campfire in the middle of the hall (2026-12-13): nothing is built or set on it", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single"); local K = r.Config.v2.block.fire
            S.tables[1].x, S.tables[1].y = .3, .76
            eq(r.WhyNot(S, "table", K.x, K.y + .06), "캠프파이어 자리예요")
            eq(r.WhyNot(S, "lantern", K.x, K.y), nil)   -- a decoration may stand anywhere, as before
        end)
        test("1b the guide's tools step (2026-12-13): a tool bought and used is not sold again, so the gold is left for the other", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single"); S.tut = 6; S.coins = 50
            assert(r.Command(S, { action = "BuyTool", tool = "axe" })); eq(S.coins, 25); eq(S.tut, 6)
            assert(r.Command(S, { action = "Gather", node = "wood", score = 0 })); eq(S.tools.axe, 2)
            local ok, say = r.Command(S, { action = "BuyTool", tool = "axe" }); eq(ok, false); eq(S.coins, 25); eq(S.tools.axe, 2)
            eq(say, "도끼는 이미 있어요 · 남은 돈으로 곡괭이를 사요")
            assert(r.Command(S, { action = "BuyTool", tool = "pick" })); eq(S.coins, 0); eq(S.tut, 7)
            -- after the guide a used tool is bought again as before
            S.tut = r.TutSteps(S); S.coins = 50
            assert(r.Command(S, { action = "BuyTool", tool = "axe" })); eq(S.tools.axe, 3); eq(S.coins, 25)
        end)
        test("4 before the ending, with the rocks of the start gone, a garden anywhere still leaves room for a mushroom log (and back)", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single"); local V = r.Config.v2
            S.tut = V.tutSteps; S.builds.workshop = true; S.coins = 5000; S.inv.wood = 99; S.inv.stone = 99; S.rep = 60; S.repBest = 60
            -- no plot is kept any more (2026-11-29): the strip that used to be refused is open ground
            eq(V.keep, nil); eq(r.WhyNot(S, "garden", .025, .4889), nil); eq(r.WhyNot(S, "mushlog", .025, .4444), nil)
            -- whatever free cell a garden takes, a log still has a place, and the other way round
            local function cells(t)
                local l = {}; local y = math.ceil(V.bounds.y0 / V.snap.dy) * V.snap.dy
                while y <= V.bounds.y1 do
                    local x = math.ceil(V.bounds.x0 / V.snap.dx) * V.snap.dx
                    while x <= V.bounds.x1 do local sx, sy = r.SnapLand(x, y); if not r.WhyNot(S, t, sx, sy) then l[#l + 1] = { sx, sy } end; x = x + V.snap.dx end
                    y = y + V.snap.dy
                end
                return l
            end
            for _, pair in ipairs({ { "garden", "mushlog" }, { "mushlog", "garden" } }) do
                for _, c in ipairs(cells(pair[1])) do
                    S.seq = S.seq + 1; S.placed[#S.placed + 1] = { id = S.seq, type = pair[1], x = c[1], y = c[2] }
                    assert(#cells(pair[2]) > 0, pair[1] .. " at " .. c[1] .. "," .. c[2] .. " leaves no room for " .. pair[2])
                    S.placed[#S.placed] = nil
                end
            end
        end)
        test("2 gathering, tools, the workshop, the saw, the peddler and building are for the day; spots grow back by day only", function()
            local r, S = camp()
            assert(r.Command(S, { action = "Gather", node = "herb", score = 60 })); eq(S.inv.herb, 2); eq(S.nodes.herb, 1)
            S.tools.axe = 0; S.inv.clam = 4; S.builds.workshop = false
            local ok, say = r.Command(S, { action = "Open" }); assert(ok); eq(S.left, 75); eq(say, "밤이 됐어요 · 75초 동안 요리하고 서빙해요 · 영업 마감으로 언제든 끝낼 수 있어요")
            ok, say = r.Command(S, { action = "Gather", node = "herb", score = 60 }); eq(ok, false); eq(say, "밤에는 채집할 수 없어요 · 낮에 모아 둔 재료로 영업해요")
            ok, say = r.Command(S, { action = "BuyTool", tool = "axe" }); eq(ok, false); eq(say, "밤에는 도구를 살 수 없어요")
            ok, say = r.Command(S, { action = "Fix", scores = { 90, 90 } }); eq(ok, false); eq(say, "밤에는 목공소가 쉬어요 · 건설은 낮에 해요")
            S.builds.workshop = true
            ok, say = r.Command(S, { action = "ConstructStart", type = "herbbed", x = .1, y = .6 }); eq(ok, false); eq(say, "밤에는 지을 수 없어요 · 건설은 낮에 해요")
            ok, say = r.Command(S, { action = "Place", type = "pot", x = .1, y = .6 }); eq(ok, false); eq(say, "밤에는 지을 수 없어요 · 건설은 낮에 해요")
            ok, say = r.Command(S, { action = "Move", table = 1, x = .4, y = .7 }); eq(ok, false); eq(say, "테이블 · 옮기기와 해제는 낮에 해요")
            ok, say = r.Command(S, { action = "Remove", table = 1 }); eq(ok, false)
            ok, say = r.Command(S, { action = "Party", zone = "south" }); eq(ok, false); eq(say, "구역은 낮에 살 수 있어요")
            ok, say = r.Command(S, { action = "BuyPed", key = "rice" }); eq(ok, false); eq(say, "밤에는 행상에게서 살 수 없어요")
            eq(r.Command(S, { action = "UpTool", tool = "axe" }), false)
            run(r, S, 50); eq(S.nodes.herb, 1); eq(S.open, true); eq(S.closing, false)
            assert(r.Command(S, { action = "Close" })); run(r, S, 1.5); eq(S.open, false); assert(S.settle); eq(S.settle.thrown, 0)
            -- by day the spot does not grow back either: its stock is the day's tries, full again the next morning (2026-11-29)
            run(r, S, 120); eq(S.nodes.herb, 1)
            ok, say = r.Command(S, { action = "GatherStart", node = "herb" }); assert(ok); r.Command(S, { action = "GatherDone", score = 90 }); eq(S.nodes.herb, 0)
            ok, say = r.Command(S, { action = "GatherStart", node = "herb" }); eq(ok, false); eq(say, "오늘은 허브을(를) 더 모을 수 없어요 · 내일 다시 와요")
            S.used.herb = 0; ok, say = r.Command(S, { action = "GatherStart", node = "herb" }); eq(ok, false); eq(say, "오늘은 여기서 다 모았어요 · 내일 아침에 다시 차요")
            ok, say = r.Command(S, { action = "BuyTool", tool = "axe" }); assert(ok); eq(S.tools.axe, 3); eq(say, "도끼 구매 · 3번 쓸 수 있어요")
        end)
        test("2 the night can be closed by hand at any time, does not close itself without ingredients, and a day's spot use is capped", function()
            local r, S = camp()
            local ok, say = r.Command(S, { action = "Open" }); assert(ok); eq(say, "밤이 됐어요 · 재료가 없어 손님이 오지 않아요 · 영업 마감을 눌러 끝낼 수 있어요")
            eq(r.Command(S, { action = "Close" }), false)
            run(r, S, 20); eq(S.open, true); eq(S.closing, false); eq(#S.guests, 0)
            ok, say = r.Command(S, { action = "Close" }); assert(ok); eq(say, "일찍 마감해요 · 식사가 끝난 자리를 치우면 정산해요")
            -- every spot (and a gathering building's) starts the next day full
            local bed = put(r, S, "herbbed"); bed.stock = 0; S.nodes.herb = 0; S.nodes.fish = 1
            run(r, S, 1); eq(S.open, false); assert(r.Command(S, { action = "NextDay" })); eq(S.day, 2)
            eq(S.nodes.herb, 2); eq(S.nodes.fish, 2); eq(bed.stock, 2); eq(r.UsesLeft(S, "herb"), 4); table.remove(S.placed)
            -- herb: two tries a day and no more, even when the spot has grown back (2026-11-27: more needs a herb bed)
            eq(r.UsesLeft(S, "herb"), 2)
            for _ = 1, 2 do assert(r.Command(S, { action = "Gather", node = "herb", score = 60 })) end
            S.nodes.herb = 2; eq(r.UsesLeft(S, "herb"), 0)
            ok, say = r.Command(S, { action = "Gather", node = "herb", score = 60 }); eq(ok, false); eq(say, "오늘은 허브을(를) 더 모을 수 없어요 · 내일 다시 와요")
            eq(r.Command(S, { action = "Gather", node = "carrot", score = 60 }), false)
            -- with something to cook the night ends by the clock after 75 seconds
            S.inv.clam = 2; assert(r.Command(S, { action = "Open" })); run(r, S, 74); eq(S.closing, false); run(r, S, 2); eq(S.closing, true)
            eq(S.say, "영업 시간 끝 · 남은 손님이 가고 자리를 치우면 정산해요")
        end)
        test("3 the workshop is mended only by passing the repair game: wood 3 and stone 2 are paid after it is passed", function()
            local r, S, V = camp(); S.builds.workshop = false; S.inv.wood = 3; S.inv.stone = 2
            local ok, say, extra = r.Command(S, { action = "FixStart" }); assert(ok); eq(extra.steps[1], "saw"); eq(extra.steps[2], "chisel"); eq(extra.over.saw, 6); eq(extra.over.chisel, 3)
            eq(S.building.fix, true); eq(S.building.n, 2); eq(S.inv.wood, 3); eq(S.builds.workshop, false)
            ok, say, extra = r.Command(S, { action = "ConstructDone", scores = { 95, 59 } }); eq(ok, false); eq(extra.failed, true)
            eq(say, "통과하지 못해 고치지 못했어요 · 자재와 돈은 그대로예요"); eq(S.inv.wood, 3); eq(S.inv.stone, 2); eq(S.building, nil); eq(S.builds.workshop, false)
            assert(r.Command(S, { action = "FixStart" })); assert(r.Command(S, { action = "BuildQuit" })); eq(S.building, nil); eq(S.inv.wood, 3)
            assert(r.Command(S, { action = "FixStart", duo = true })); ok = r.Command(S, { action = "ConstructDone", scores = { 60 } }); eq(ok, false)
            assert(r.Command(S, { action = "FixStart" })); ok, say = r.Command(S, { action = "ConstructDone", scores = { 60, 60 } }); assert(ok)
            eq(S.inv.wood, 0); eq(S.inv.stone, 0); eq(S.builds.workshop, true); eq(V.pass, 60); eq(V.passTime, 30)
            eq(r.Command(S, { action = "FixStart" }), false)
            S.builds.workshop = false
            ok, say = r.Command(S, { action = "FixStart" }); eq(ok, false); eq(say, "자재가 모자라요")
            ok, say = r.Command(S, { action = "ConstructStart", type = "herbbed", x = .1, y = .6 }); eq(ok, false); eq(say, "먼저 목공소를 고쳐요")
        end)
        test("4 twenty buildings open by the best rating ever reached and cost 1.5 times more coins for every one already built", function()
            local r, S, V = camp(); S.rep = 0; S.repBest = 0
            eq(#V.bldOrder, 20); local n = 0; for _ in pairs(V.bld) do n = n + 1 end; eq(n, 20)
            eq(V.bld.herbbed.name, "허브 화단"); eq(V.bld.herbbed.zone, "forest"); eq(V.bld.herbbed.node, "herb"); eq(V.bld.herbbed.max, 3)
            eq(V.bld.bigfire.rep, 5600); eq(V.bld.bigfire.wood, 6); eq(V.bld.bigfire.stone, 6); eq(V.bld.bigfire.cost, 3800); eq(V.bld.lighthouse.rep, 8300)
            eq(V.bld.oven.effect, "한 번 조리에 2접시 (재료도 2인분)"); eq(V.bld.quarry.zone, "forest"); eq(V.bld.campfire.zone, "hall")
            -- a row down the beach's middle holds 6 buildings, and its maxima add up to that (2026-11-29)
            local beach = 0; for _, b in pairs(V.bld) do if b.zone == "beach" then beach = beach + b.max end end; eq(beach, 5)   -- (6 places; the cookie wagon went to the forest, so one stays free)
            eq(r.Unlocked(S, "herbbed"), true); eq(r.Unlocked(S, "garden"), false); eq(r.Unlocked(S, "table"), true)
            local x, y = spot(r, S, "garden")
            local ok, say = r.Command(S, { action = "ConstructStart", type = "garden", x = x, y = y }); eq(ok, false); eq(say, "평점 20에 열려요")
            -- the rating opens it and losing rating later closes nothing again
            S.rep = 20; r.Tick(S, .1); eq(S.repBest, 20); eq(S.say, "평점 20 · 새로 열렸어요: 텃밭"); S.rep = 0; r.Tick(S, .1); eq(S.repBest, 20); eq(r.Unlocked(S, "garden"), true)
            eq(r.CostOf(S, "herbbed"), 40); build(r, S, "herbbed"); eq(S.coins, 5000 - 40); eq(S.inv.wood, 97); eq(S.inv.stone, 98)
            eq(r.CostOf(S, "herbbed"), 60); build(r, S, "herbbed"); eq(r.CostOf(S, "herbbed"), 90); build(r, S, "herbbed"); eq(S.coins, 5000 - 40 - 60 - 90)
            x, y = spot(r, S, "herbbed")
            ok, say = r.Command(S, { action = "ConstructStart", type = "herbbed", x = x, y = y }); eq(ok, false); eq(say, "허브 화단은(는) 더 지을 수 없어요 · 최대 3개")
            eq(S.placed[1].id, 1); eq(S.placed[3].id, 3); eq(S.seq, 3); eq(S.placed[1].stock, 2); eq(S.placed[1].regen, 0)
            S.inv.wood = 1
            ok, say = r.Command(S, { action = "ConstructStart", type = "garden", x = x, y = y }); eq(ok, false); eq(say, "자재나 돈이 모자라요")
        end)
        test("4 a building game is passed with 60 on every step; nothing is paid before, and a fail or a quit costs nothing", function()
            local r, S, V = camp()
            local x, y = spot(r, S, "herbbed")
            local ok, say, extra = r.Command(S, { action = "ConstructStart", type = "herbbed", x = x, y = y }); assert(ok)
            eq(#extra.steps, 2); eq(extra.steps[1], "saw"); eq(extra.steps[2], "chisel"); eq(extra.over.saw, 8); eq(extra.over.chisel, 3)
            eq(S.building.type, "herbbed"); eq(S.building.x, x); eq(S.building.n, 2); eq(S.coins, 5000); eq(#S.placed, 0)
            ok, say, extra = r.Command(S, { action = "ConstructDone", scores = { 100, 59.9 } }); eq(ok, false); eq(extra.failed, true)
            eq(say, "통과하지 못해 짓지 못했어요 · 자재와 돈은 그대로예요"); eq(S.coins, 5000); eq(S.inv.wood, 99); eq(#S.placed, 0); eq(S.building, nil)
            eq(r.Command(S, { action = "ConstructDone", scores = { 100, 100 } }), false)
            -- one step for a building without stone, capped lengths for a big one, the two co-op steps with a partner
            x, y = spot(r, S, "bench"); _, _, extra = r.Command(S, { action = "ConstructStart", type = "bench", x = x, y = y }); eq(#extra.steps, 1); eq(extra.over.saw, 10); eq(extra.over.chisel, nil)
            ok = r.Command(S, { action = "ConstructDone", scores = { 60 } }); assert(ok); eq(S.placed[1].type, "bench"); eq(S.coins, 5000 - 180); eq(S.inv.wood, 96); eq(S.placed[1].stock, nil)
            local bx, by = spot(r, S, "bigfire")
            _, _, extra = r.Command(S, { action = "ConstructStart", type = "bigfire", x = bx, y = by }); eq(extra.over.saw, 12); eq(extra.over.chisel, 6); r.Command(S, { action = "BuildQuit" }); eq(S.coins, 5000 - 180)
            _, _, extra = r.Command(S, { action = "ConstructStart", type = "bigfire", x = bx, y = by, duo = true }); eq(extra.steps[1], "coSaw"); eq(extra.steps[2], "coPost"); eq(extra.over.saw, nil)
            -- the place was taken meanwhile: nothing is built and nothing is paid
            S.tables[#S.tables + 1] = { x = bx, y = by }
            ok, say = r.Command(S, { action = "ConstructDone", scores = { 90, 90 } }); eq(ok, false); assert(say:find("여기에는 놓을 수 없어요", 1, true), say); eq(S.coins, 5000 - 180)
            eq(V.buildSteps.solo[1], "saw"); eq(V.buildSteps.co[2], "coPost"); eq(V.buildSteps.sawN.base, 4); eq(V.buildSteps.sawN.per, 2); eq(V.buildSteps.sawN.max, 12)
            eq(V.buildSteps.chiselN.base, 2); eq(V.buildSteps.chiselN.per, 1); eq(V.buildSteps.chiselN.max, 6); eq(V.buildSteps.sawN.fix, 6); eq(V.buildSteps.chiselN.fix, 3)
        end)
        test("4 where a thing may stand: the land, its zone, the kitchen, the workshop, the road, the peddler, trees, props, others, spots", function()
            local r, S, V = camp(); local cleared = S.cut
            eq(r.ZoneAt(.7, .5), "beach"); eq(r.ZoneAt(.5, .5), "hall"); eq(r.ZoneAt(.5, .3), "forest"); eq(r.ZoneAt(.1, .5), "forest"); eq(r.ZoneAt(-.5, 1.5), "forest")
            eq(r.ZoneAt(.4, 1.3), "hall"); eq(r.ZoneAt(.4, 1.78), "forest")   -- the hall reaches down to 1.72 (2026-11-29)
            local sx, sy = r.SnapLand(.5126, .6401); near(sx, .525); near(sy, 14 * 32 / 720); near(V.snap.dx, 32 / 1280); near(V.snap.dy, 32 / 720)
            -- the land is the whole grass (2026-11-29): out to x -1.07 and y -0.09..1.84, the top above the kitchen kept at 0.16
            eq(r.WhyNot(S, "herbbed", -1.08, .5), "땅 밖이에요"); eq(r.WhyNot(S, "herbbed", .8, .1), "땅 밖이에요"); eq(r.WhyNot(S, "pot", .1, .1), nil); eq(r.WhyNot(S, "pot", 1.2, -.5), nil); eq(r.WhyNot(S, "pot", 1.2, -.4), "땅 밖이에요"); eq(r.WhyNot(S, "pot", 1.31, -.5), "땅 밖이에요"); eq(r.WhyNot(S, "pot", .89, .5), "땅 밖이에요"); eq(r.WhyNot(S, "pot", .1, 1.85), "땅 밖이에요")
            eq(r.WhyNot(S, "pot", -.5, -.72), "땅 밖이에요"); eq(r.WhyNot(S, "pot", -.5, -.7), nil); eq(r.WhyNot(S, "pot", -1.0, .5), nil); eq(r.WhyNot(S, "pot", -.5, -.05), nil); eq(r.WhyNot(S, "pot", .1, 1.8), nil)
            eq(r.WhyNot(S, "herbbed", .5, .6), "허브 화단은(는) 숲에만 지을 수 있어요"); eq(r.WhyNot(S, "clambed", .5, .6), "조개밭은(는) 해변에만 지을 수 있어요")
            eq(r.WhyNot(S, "table", .1, .6), "테이블은(는) 홀에만 지을 수 있어요"); eq(r.WhyNot(S, "campfire", .75, .6), "모닥불 광장은(는) 홀에만 지을 수 있어요")
            eq(r.WhyNot(S, "campfire", .5, .44), "조리대 자리예요"); eq(r.WhyNot(S, "table", .5, .44), "조리대 자리예요")
            eq(r.WhyNot(S, "herbbed", .2, .2), "목공소 자리예요"); eq(r.WhyNot(S, "campfire", .5, .95), "손님이 오는 길이에요")
            assert(r.WhyNot(S, "clambed", .75, .3) ~= "행상 자리예요"); S.day = 2; eq(r.WhyNot(S, "clambed", .75, .3), "행상 자리예요"); S.day = 1
            eq(r.WhyNot(S, "campfire", .485, .64), "테이블과 겹쳐요"); eq(r.WhyNot(S, "table", .485, .64), "테이블과 겹쳐요"); eq(r.WhyNot(S, "table", .485, .64, 1), nil)
            -- trees of the forest and the props of the camp (the forest stands again: its zones are not open, 2026-12-07)
            S.cut = {}
            local land = r.Land(S); local tree, props = nil, 0
            for _, o in ipairs(land) do
                if o.w and not tree and o.x < -.2 and o.x > -.9 and o.y > .3 and o.y < 1.5 then tree = o end   -- (inside the bounds: the outermost column stands on their edge)
                if not o.w and not o.cover and not o.gone and o.k ~= "tent" then local why = r.WhyNot(S, r.ZoneAt(o.x, o.y - .02) == "forest" and "herbbed" or (r.ZoneAt(o.x, o.y - .02) == "hall" and "campfire" or "clambed"), o.x, o.y - .02); assert(why); if why == "다른 물건이 있어요" then props = props + 1 end end
            end
            -- (every prop still standing blocks; since 2026-11-29 the start's rocks are gone too, so there may be none left)
            assert(r.WhyNot(S, "herbbed", tree.x, tree.y - .02):find("이웃이 정착하면 열리는 땅이에요", 1, true))   -- (2026-12-07: a tree stands only in a zone not open yet)
            S.cut = cleared; eq(r.WhyNot(S, "herbbed", tree.x, tree.y - .02), nil); local onSpot = false   -- a gathering spot is taken (which spot is free of the camp's props depends on the land)
            for _, sp in ipairs(V.spots) do for _, ty in ipairs({ "herbbed", "campfire", "clambed" }) do if r.WhyNot(S, ty, sp.x, sp.y) == "채집 지점이에요" then onSpot = true end end end
            eq(onSpot, true)
            -- a decoration may stand anywhere on the land, even on all of those
            eq(r.WhyNot(S, "pot", tree.x, tree.y - .02), nil); eq(r.WhyNot(S, "pot", .5, .33), nil); eq(r.WhyNot(S, "lantern", .485, .64), nil)
            local p = build(r, S, "herbbed")
            eq(r.WhyNot(S, "garden", p.x, p.y), "다른 것과 겹쳐요"); eq(r.WhyNot(S, "garden", p.x + .16, p.y + .19), "다른 것과 겹쳐요"); eq(r.WhyNot(S, "herbbed", p.x, p.y, p.id), nil)
            local ok, say = r.Command(S, { action = "ConstructStart", type = "garden", x = p.x, y = p.y }); eq(ok, false); eq(say, "여기에는 놓을 수 없어요 · 다른 것과 겹쳐요")
            near(V.foot.dec[1], .032); near(V.foot.dec[2], .04); near(V.foot.table[1], .06); near(V.foot.table[2], .05); near(V.foot.bld[1], .085); near(V.foot.bld[2], .1)
            near(V.bounds.x0, -1.07); near(V.bounds.x1, .88); near(V.bounds.y0, -.71); near(V.bounds.y1, 1.84); near(V.bounds.capeY, -.44); near(V.bounds.xCape, 1.3); near(V.bounds.northY, .15); near(V.bounds.xNorth, .76)
        end)
        test("5 hall buildings: bench +8 s of patience each, sign, oven 2 plates, stage +3 rating, big fire +30 s, campfire tip +10%p", function()
            local r, S = camp()
            eq(r.WaitNow(S), 45); put(r, S, "bench"); eq(r.WaitNow(S), 53); put(r, S, "bench"); eq(r.WaitNow(S), 61)
            eq(r.ShiftNow(S), 75); put(r, S, "bigfire"); eq(r.ShiftNow(S), 105)
            near(r.TipBonus(S), 0); put(r, S, "campfire"); near(r.TipBonus(S), .1)
            put(r, S, "stage"); put(r, S, "oven")
            local g = seat(r, S); eq(S.left < 105 and S.left > 75, true); eq(g.wait0, 61)
            -- the oven cooks two portions out of two sets of ingredients (soup takes two clams); with one set left, one plate
            S.inv.clam = 6
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); eq(S.inv.clam, 2); eq(S.cooking.dish, "soup"); eq(S.cooking.n, 2)
            assert(r.Command(S, { action = "CookDone", score = 95 })); eq(#S.plates, 2)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); eq(S.inv.clam, 0); eq(S.cooking.n, 1); assert(r.Command(S, { action = "CookDone", score = 95 })); eq(#S.plates, 3)
            assert(r.Command(S, { action = "Serve", guest = g.id })); local ok, say = r.Command(S, { action = "Deliver", guest = g.id }); assert(ok)
            eq(S.rep, 9000 + 12 + 2 + 3); eq(say, "조개 수프 서빙 · 평점 +17 · 빠른 서빙 +2 · 무대·초대장 +3 · 다 먹으면 자리를 치워요")
            run(r, S, 3); local coins = S.coins; assert(r.Command(S, { action = "Clean", table = 1 })); eq(S.coins - coins, 26 + 7)
        end)
        test("5 beach and forest buildings: tents, deck, dock, lighthouse, smithy, well, drying rack", function()
            local r, S = camp()
            near(r.GapNow(S), 6.5); put(r, S, "tent"); near(r.GapNow(S), 4); put(r, S, "tent"); near(r.GapNow(S), 3.3)
            -- every guest still waiting for food makes the next one come later (gapWait .8 each); a served one does not count
            near(r.GapAt(S), 3.3); S.guests = { { state = "sit" }, { state = "walk" }, { state = "sit", coming = true }, { state = "eat" } }
            near(r.GapAt(S), 3.3 * 2.6); S.guests = {}
            eq(r.TableCap(S), 2); put(r, S, "deck"); eq(r.TableCap(S), 3); S.star = 5; eq(r.TableCap(S), 6); S.star = 1
            eq(r.Peddler(S), false); put(r, S, "dock"); eq(r.Peddler(S), true)
            eq(r.ToolMax(S, "axe"), 3); put(r, S, "smithy"); eq(r.ToolMax(S, "axe"), 5); S.tools.axe = 3
            local ok, say = r.Command(S, { action = "BuyTool", tool = "axe" }); assert(ok); eq(S.tools.axe, 5); eq(say, "도끼 구매 · 5번 쓸 수 있어요")
            eq(r.RegenTime(S, "herb"), 40); put(r, S, "well"); eq(r.RegenTime(S, "herb"), 28); eq(r.RegenTime(S, "carrot"), 28); eq(r.RegenTime(S, "mush"), 28); eq(r.RegenTime(S, "fish"), 40); eq(r.RegenTime(S, "wood"), 40)
            -- the well: one more try a day at every herb, carrot and mushroom spot (base and building), regrowing to it
            eq(r.SpotMax(S, "herb"), 3); eq(r.SpotMax(S, "herb", true), 3); eq(r.SpotMax(S, "carrot"), 0); eq(r.SpotMax(S, "carrot", true), 3); eq(r.SpotMax(S, "fish"), 2)
            eq(r.DayCap(S, "herb"), 3); eq(r.DayCap(S, "fish"), 2); eq(r.View(S).max.herb[1], 3); eq(r.View(S).max.mush[2], 3)
            S.nodes.herb = 1; S.nodes.fish = 1; run(r, S, 60); eq(S.nodes.herb, 1); eq(S.nodes.fish, 1)   -- (no growing back by day since 2026-11-29)
            eq(r.Config.v2.bld.well.effect, "허브·당근·버섯 지점마다 하루 채집 +1번")
            put(r, S, "dryrack")
            -- late serving costs 2 rating; not with the lighthouse
            local g = seat(r, S); g.wait = g.wait0 * .1; local rep = S.rep
            ok, say = serve(r, S, g, 70); assert(ok); eq(S.rep, rep + 12 - 2); assert(say:find("늦은 서빙 -2", 1, true), say)
            run(r, S, 4); assert(r.Command(S, { action = "Clean", table = 1 }))
            -- three plates left at closing: the drying rack takes them for 5 G each
            S.plates = { { dish = "soup", q = 50 }, { dish = "soup", q = 50 }, { dish = "soup", q = 50 } }
            run(r, S, 2); assert(r.Command(S, { action = "Close" })); local coins = S.coins; run(r, S, 3)
            assert(S.settle); eq(S.settle.thrown, 3); eq(S.settle.dry, 30); eq(S.coins, coins + 30); eq(#S.plates, 0)
            assert(r.Command(S, { action = "NextDay" })); put(r, S, "lighthouse")
            g = seat(r, S); g.wait = g.wait0 * .1; rep = S.rep
            ok, say = serve(r, S, g, 70); assert(ok); eq(S.rep, rep + 12); eq(say:find("늦은 서빙", 1, true), nil)
        end)
        test("5 a gathering building is a spot of its own: stock, growing back, the day's cap by ingredient, empty when rebuilt the same day", function()
            local r, S, V = camp()
            local g1 = build(r, S, "garden"); eq(g1.stock, 2); eq(g1.regen, 0); eq(r.DayCap(S, "carrot"), 2); eq(r.DayCap(S, "herb"), 2); eq(V.bmax.carrot, 2); eq(V.bmax.fish, 2)
            local ok, say = r.Command(S, { action = "Gather", spot = g1.id, score = 90 }); assert(ok); eq(S.inv.carrot, 3); eq(g1.stock, 1); eq(say, "당근 +3 · 솜씨 90 · 풍작!")
            assert(r.Command(S, { action = "GatherStart", spot = g1.id })); eq(S.gathering.node, "carrot"); eq(S.gathering.spot, g1.id); eq(g1.stock, 0)
            assert(r.Command(S, { action = "GatherDone", score = 10 })); eq(S.inv.carrot, 4)
            ok, say = r.Command(S, { action = "Gather", spot = g1.id, score = 90 }); eq(ok, false); eq(say, "오늘은 당근을(를) 더 모을 수 없어요 · 내일 다시 와요")
            run(r, S, 41); eq(g1.stock, 0)   -- (no growing back by day since 2026-11-29)
            local g2 = build(r, S, "garden"); eq(r.DayCap(S, "carrot"), 4); eq(r.UsesLeft(S, "carrot"), 2)
            -- a wood shed needs the axe like the wood spot, and wears it
            local w = build(r, S, "woodshed"); S.tools.axe = 0
            ok, say = r.Command(S, { action = "Gather", spot = w.id, score = 60 }); eq(ok, false); eq(say, "도끼가 없어요")
            S.tools.axe = 2; assert(r.Command(S, { action = "Gather", spot = w.id, score = 60 })); eq(S.tools.axe, 1); eq(w.stock, 1)
            -- taken down and put up again on the same day: it starts empty; the next day it starts full
            local wood, stone = S.inv.wood, S.inv.stone
            ok, say = r.Command(S, { action = "Remove", id = g2.id }); assert(ok); eq(say, "텃밭 해제 · 나무 +1 · 돌 +1"); eq(S.inv.wood, wood + 1); eq(S.inv.stone, stone + 1); eq(S.gone.garden, S.day)
            eq(r.DayCap(S, "carrot"), 2); eq(r.UsesLeft(S, "carrot"), 0)
            local g3 = build(r, S, "garden"); eq(g3.stock, 0); eq(g3.id, g2.id + 2)
            assert(r.Command(S, { action = "Remove", id = g3.id })); S.day = S.day + 1; eq(build(r, S, "garden").stock, 2)
            eq(r.Command(S, { action = "Gather", spot = 999, score = 60 }), false)
        end)
        test("6 decorations are bought and put down at once, open by rating, add mood, and mood adds to the tip (three of a kind count)", function()
            local r, S, V = camp(); S.rep = 0; S.repBest = 0
            -- the log bench is gone from the game (2026-11-29 user)
            eq(#V.decOrder, 26); eq(V.dec.logbench, nil); for _, k in ipairs(V.decOrder) do assert(k ~= "logbench") end
            eq(r.Command(S, { action = "Place", type = "logbench", x = .5, y = .9 }), false)
            eq(V.dec.path.cost, 4); eq(V.dec.path.ground, true); eq(V.dec.stonepath.cost, 8); eq(V.dec.grass.ground, nil); eq(V.dec.flowers.mood, 1); eq(V.dec.flowers.cost, 8)
            -- every decoration has a tab of the decorating window: the ground tiles are the floor, nothing else is (2026-11-29)
            for _, k in ipairs(V.decOrder) do local d = V.dec[k]; assert(d.kind == "light" or d.kind == "floor" or d.kind == "prop" or (d.gem and d.kind == "gem"), k); eq(d.kind == "floor", d.ground == true) end
            eq(V.dec.streetlight.kind, "light"); eq(V.dec.streetlight.name, "둥근 가로등"); eq(V.dec.grass.kind, "prop"); eq(V.dec.grass.name, "낙엽 더미")
            eq(V.dec.sand.ground, true); eq(V.dec.lantern.ground, nil); eq(V.dec.fountain.rep, 6500); eq(V.dec.fountain.cost, 1300); eq(V.dec.rug.ped, true); eq(V.dec.rainbow.cost, 750); eq(V.dec.chime.name, "풍경")
            local ok, say, extra = r.Command(S, { action = "Place", type = "pot", x = .5, y = .33 }); assert(ok); eq(say, "음료 상자 놓았어요 · -20 G · 분위기 1"); eq(S.coins, 4980)
            eq(extra.placed, 1); eq(S.placed[1].type, "pot"); near(S.placed[1].x, .5); near(S.placed[1].y, 7 * 32 / 720); eq(S.placed[1].stock, nil); eq(r.CostOf(S, "pot"), 20)
            ok, say = r.Command(S, { action = "Place", type = "starlamp", x = .4, y = .6 }); eq(ok, false); eq(say, "평점 700에 열려요")
            ok, say = r.Command(S, { action = "Place", type = "pot", x = .9, y = .6 }); eq(ok, false); eq(say, "여기에는 놓을 수 없어요 · 땅 밖이에요")
            ok, say = r.Command(S, { action = "Place", type = "chime", x = .4, y = .6 }); eq(ok, false)
            S.repBest = 700; S.coins = 159
            ok, say = r.Command(S, { action = "Place", type = "starlamp", x = .4, y = .6 }); eq(ok, false); eq(say, "돈이 모자라요")
            S.coins = 20000; S.repBest = 9000
            for i = 1, 3 do assert(r.Command(S, { action = "Place", type = "starlamp", x = .3 + i * .05, y = .6 })) end
            eq(r.Mood(S), 10); near(r.TipBonus(S), .04)
            assert(r.Command(S, { action = "Place", type = "starlamp", x = .6, y = .6 })); eq(r.Mood(S), 10)
            for i = 1, 4 do assert(r.Command(S, { action = "Place", type = "swing", x = .3 + i * .05, y = .7 })) end
            eq(r.Mood(S), 19); near(r.TipBonus(S), .04); assert(r.Command(S, { action = "Place", type = "lantern", x = .3, y = .8 })); eq(r.Mood(S), 20); near(r.TipBonus(S), .08)
            for _, k in ipairs({ "fountain", "lights", "hammock", "glowmush", "flags", "woodpile", "fence" }) do for i = 1, 3 do assert(r.Command(S, { action = "Place", type = k, x = .3 + i * .05, y = .8 })) end end
            assert(r.Mood(S) >= 50); near(r.TipBonus(S), .2)
            -- a 95-mark soup (a special plate): 26 G and a tip of 80% + 20%p
            local g = seat(r, S); assert(serve(r, S, g, 95)); run(r, S, 4); local coins = S.coins; assert(r.Command(S, { action = "Clean", table = 1 })); eq(S.coins - coins, 26 + 26)
        end)
        test("6 ground tiles are painted by dragging: one tile a place, each at its price, on the land only", function()
            local r, S = camp()
            local ok, _, extra = r.Command(S, { action = "Place", type = "path", x = .3, y = .9 }); assert(ok); eq(S.coins, 4996); eq(extra.placed, 1)
            eq(r.Command(S, { action = "Place", type = "path", x = .3, y = .9 }), false); eq(r.Command(S, { action = "Place", type = "path", x = .31, y = .91 }), false); eq(S.coins, 4996)
            assert(r.Command(S, { action = "Place", type = "path", x = .325, y = .9 })); assert(r.Command(S, { action = "Place", type = "stonepath", x = .3, y = .9 })); eq(S.coins, 4996 - 4 - 8)
            assert(r.Command(S, { action = "Place", type = "flowers", x = .3, y = .9 })); assert(r.Command(S, { action = "Place", type = "sand", x = .3, y = .9 })); assert(r.Command(S, { action = "Place", type = "grass", x = .3, y = .9 }))
            -- a pile of leaves (grass) is a prop now (2026-11-29): 15 G, mood 1, it stands on the tiles
            eq(S.coins, 4996 - 4 - 8 - 8 - 4 - 15); eq(#S.placed, 6); eq(r.Mood(S), 2)
            S.coins = 1; eq(r.Command(S, { action = "Place", type = "path", x = .4, y = .9 }), false); eq(#S.placed, 6)
            eq(r.Command(S, { action = "Place", type = "path", x = .9, y = .9 }), false)
            -- a tile lies under everything: a building may stand on it (2026-11-24 user); a decoration that stands up does not
            S.coins = 40; assert(r.Command(S, { action = "Place", type = "path", x = -.5, y = 1.0 })); eq(r.WhyNot(S, "herbbed", -.5, 1.0), nil)
            assert(r.Command(S, { action = "Place", type = "lantern", x = -.5, y = 1.0 })); eq(r.WhyNot(S, "herbbed", -.5, 1.0), "다른 것과 겹쳐요"); eq(r.WhyNot(S, "herbbed", -.5 + .12, 1.0), nil)
        end)
        test("7 tables: 0, 30, 100, 260, 500, 900 G, as many as the stage allows (one more with the deck), in the hall", function()
            local r, S, V = camp()
            eq(#V.tableCost, 6); eq(V.tableCost[2], 30); eq(V.tableCost[6], 900); eq(V.tableMax, 5); eq(r.CostOf(S, "table"), 30); eq(r.TableCap(S), 2)
            local ok, say, extra = r.Command(S, { action = "Place", type = "table", x = .1, y = .6 }); eq(ok, false); eq(say, "여기에는 놓을 수 없어요 · 테이블은(는) 홀에만 지을 수 있어요")
            local x, y = spot(r, S, "table")
            ok, say, extra = r.Command(S, { action = "Place", type = "table", x = x, y = y }); assert(ok); eq(say, "테이블을 놓았어요 · -30 G"); eq(S.coins, 4970); eq(#S.tables, 2); eq(extra.table, 2); eq(S.tables[2].x, x)
            x, y = spot(r, S, "table")
            ok, say = r.Command(S, { action = "Place", type = "table", x = x, y = y }); eq(ok, false); eq(say, "이웃이 한 명 더 오면 하나 더 놓을 수 있어요")
            S.stageFix = 5; S.star = 5; S.coins = 99   -- (the stage follows the neighbours; stageFix is the cheat's fixed stage)
            ok, say = r.Command(S, { action = "Place", type = "table", x = x, y = y }); eq(ok, false); eq(say, "돈이 모자라요")
            S.coins = 5000
            for _ = 3, 5 do x, y = spot(r, S, "table"); assert(r.Command(S, { action = "Place", type = "table", x = x, y = y })) end
            eq(#S.tables, 5); eq(S.coins, 5000 - 100 - 260 - 500)
            x, y = spot(r, S, "table"); ok, say = r.Command(S, { action = "Place", type = "table", x = x, y = y }); eq(ok, false); eq(say, "더 놓을 수 없어요")
            put(r, S, "deck"); eq(r.TableCap(S), 6); eq(r.CostOf(S, "table"), 900)
            assert(r.Command(S, { action = "Place", type = "table", x = x, y = y })); eq(#S.tables, 6); eq(S.coins, 5000 - 860 - 900)
            -- the old workshop commands lead to the same rules
            S.builds.workshop = false; ok, say = r.Command(S, { action = "Place", type = "table", x = x, y = y }); eq(ok, false); eq(say, "먼저 목공소를 고쳐요")
        end)
        test("8 moving costs nothing and follows the placing rules; taking down gives half the wood and stone, half a decoration's price, nothing for a table", function()
            local r, S = camp(); S.stageFix = 5; S.star = 5
            local b = build(r, S, "stage"); local coins, wood, stone = S.coins, S.inv.wood, S.inv.stone
            local ok, say = r.Command(S, { action = "Move", id = b.id, x = .1, y = .6 }); eq(ok, false); eq(say, "여기에는 놓을 수 없어요 · 작은 무대은(는) 홀에만 지을 수 있어요")
            ok, say = r.Command(S, { action = "Move", id = b.id, x = b.x, y = b.y }); assert(ok); eq(say, "작은 무대 옮겼어요")
            local x, y = spot(r, S, "stage"); assert(r.Command(S, { action = "Move", id = b.id, x = x, y = y })); eq(b.x, x); eq(b.y, y); eq(S.coins, coins)
            ok, say = r.Command(S, { action = "Remove", id = b.id }); assert(ok); eq(say, "작은 무대 해제 · 나무 +2 · 돌 +1"); eq(S.inv.wood, wood + 2); eq(S.inv.stone, stone + 1); eq(S.coins, coins); eq(#S.placed, 0); eq(S.gone.stage, nil)
            assert(r.Command(S, { action = "Place", type = "flags", x = .4, y = .9 })); coins = S.coins; local d = S.placed[1]
            assert(r.Command(S, { action = "Move", id = d.id, x = -.5, y = 1.2 })); near(d.x, -.5)
            ok, say = r.Command(S, { action = "Remove", id = d.id }); assert(ok); eq(say, "깃발 줄 해제 · +22 G"); eq(S.coins, coins + 22)
            eq(r.Command(S, { action = "Remove", id = d.id }), false); eq(r.Command(S, { action = "Move", id = 77, x = .4, y = .6 }), false)
            -- tables
            ok, say = r.Command(S, { action = "Remove", table = 1 }); eq(ok, false); eq(say, "마지막 테이블은 해제할 수 없어요")
            x, y = spot(r, S, "table"); assert(r.Command(S, { action = "Place", type = "table", x = x, y = y })); coins = S.coins
            ok, say = r.Command(S, { action = "Move", table = 2, x = .485, y = .64 }); eq(ok, false); eq(say, "여기에는 놓을 수 없어요 · 테이블과 겹쳐요")
            x, y = spot(r, S, "table"); ok, say = r.Command(S, { action = "Move", table = 2, x = x, y = y }); assert(ok); eq(say, "테이블 옮겼어요"); eq(S.tables[2].x, x)
            S.tables[1].dirty = { pay = 1 }; ok, say = r.Command(S, { action = "Remove", table = 2 }); eq(ok, false); eq(say, "먼저 자리를 모두 치워요"); S.tables[1].dirty = nil
            ok, say = r.Command(S, { action = "Remove", table = 2 }); assert(ok); eq(say, "테이블을 해제했어요"); eq(#S.tables, 1); eq(S.coins, coins)
            -- the deck holds the sixth table: it cannot go while that table stands
            local deck = put(r, S, "deck")
            for _ = 2, 6 do x, y = spot(r, S, "table"); assert(r.Command(S, { action = "Place", type = "table", x = x, y = y })) end
            ok, say = r.Command(S, { action = "Remove", id = deck.id }); eq(ok, false); eq(say, "테이블이 한도보다 많아져요 · 먼저 테이블을 하나 해제해요")
            assert(r.Command(S, { action = "Remove", table = 6 })); assert(r.Command(S, { action = "Remove", id = deck.id }))
            -- at night nothing is moved or taken down
            b = put(r, S, "stage"); S.inv.clam = 9; assert(r.Command(S, { action = "Open" }))
            ok, say = r.Command(S, { action = "Remove", id = b.id }); eq(ok, false); eq(say, "작은 무대 · 서빙할 때마다 평점 +3 · 옮기기와 해제는 낮에 해요")
        end)
        test("8 a thing is put down, built or moved at a turn (quarter turns 0..3) that stays in the state; ground tiles do not turn", function()
            local r, S, V = camp(); S.stageFix = 5; S.star = 5
            -- a decoration: r as sent, anything else made 0..3; a ground tile stays at 0
            assert(r.Command(S, { action = "Place", type = "flags", x = .4, y = .9, r = 1 })); eq(S.placed[1].r, 1)
            assert(r.Command(S, { action = "Place", type = "flags", x = .5, y = .9, r = 7 })); eq(S.placed[2].r, 3)
            assert(r.Command(S, { action = "Place", type = "flags", x = .6, y = .9, r = "x" })); eq(S.placed[3].r, 0)
            assert(r.Command(S, { action = "Place", type = "flags", x = .2, y = .9 })); eq(S.placed[4].r, 0)
            assert(r.Command(S, { action = "Place", type = "path", x = -.5, y = 1.0, r = 2 })); eq(S.placed[5].r, 0)
            -- a building: the turn is kept from ConstructStart to ConstructDone
            local x, y = spot(r, S, "stage")
            assert(r.Command(S, { action = "ConstructStart", type = "stage", x = x, y = y, r = 2 })); eq(S.building.r, 2)
            assert(r.Command(S, { action = "ConstructDone", scores = { 90, 90 } })); local b = S.placed[#S.placed]; eq(b.type, "stage"); eq(b.r, 2)
            -- moving: a new turn when one is sent, the old one kept when not; in place, only turned
            assert(r.Command(S, { action = "Move", id = b.id, x = b.x, y = b.y, r = 3 })); eq(b.r, 3)
            assert(r.Command(S, { action = "Move", id = b.id, x = b.x, y = b.y })); eq(b.r, 3)
            assert(r.Command(S, { action = "Move", id = S.placed[5].id, x = -.5, y = 1.0, r = 1 })); eq(S.placed[5].r, 0)
            -- tables
            x, y = spot(r, S, "table"); assert(r.Command(S, { action = "Place", type = "table", x = x, y = y, r = 1 })); eq(S.tables[2].r, 1)
            assert(r.Command(S, { action = "Move", table = 2, x = x, y = y, r = 2 })); eq(S.tables[2].r, 2)
            -- (the turn is part of S.placed / S.tables, which FMServer sends whole to every player of the camp)
            -- the cookie wagon (dock) stands in the forest now, not on the beach (2026-11-29)
            eq(V.bld.dock.zone, "forest"); eq(V.bld.dock.name, "쿠키 왜건")
            eq(r.WhyNot(S, "dock", .78, 1.2), "쿠키 왜건은(는) 숲에만 지을 수 있어요")
            build(r, S, "dock"); eq(r.ZoneAt(S.placed[#S.placed].x, S.placed[#S.placed].y), "forest")
        end)
        test("9 neighbours: a zone is bought by day (best rating and G), one after another in nbOrder; its neighbour moves in at once, the zone's trees go and a house stands; no saw", function()
            local r, S, V = camp(); S.cut = {}; S.coins = 1000; S.rep = 0; S.repBest = 40
            eq(V.saw, nil); eq(r.Command(S, { action = "BuySaw" }), false); eq(r.Command(S, { action = "Clear", id = 40 }), false); eq(S.saw, nil)
            eq(#V.nbOrder, 8); eq(V.nbHouse.foot[1], .09); eq(V.nbHouse.foot[2], .11); eq(V.nb.nwest.nbm, "fox"); eq(V.nb.nwest.rep, 7100); eq(V.nb.nwest.cost, 2500); eq(r.NbAt(-.8, -.3), "nwest"); eq(r.NbAt(-.8, .3), "deep"); eq(V.nb.north.rep, 3300); eq(V.nb.north.cost, 1200); eq(V.nb.north.nbm, "squirrel"); eq(V.nb.spring.cost, 750); eq(V.nb.spring.rep, 2200); eq(V.nb.spring.nbm, "raccoon"); eq(V.nb.cape.cost, 1800); eq(V.nb.cape.nbm, "owl"); eq(V.nb.cape.need, nil); eq(V.nb.deep.need, nil); eq(V.nb.south.rep, 230); eq(V.nb.south.cost, 120); eq(V.nb.south.nbm, "otter"); eq(V.nb.west.cost, 450); eq(V.nb.west.nbm, "cat"); eq(V.nb.swest.cost, 220); eq(V.nb.swest.nbm, "rabbit"); eq(V.nb.deep.cost, 3500); eq(V.nb.deep.rep, 10500); eq(V.nb.deep.nbm, "bear"); eq(table.concat(V.nbOrder, ","), "south,swest,west,spring,north,cape,nwest,deep")
            local land = r.Land(S); local n = { north = 0, south = 0, west = 0, spring = 0, cape = 0, swest = 0, nwest = 0, deep = 0 }; local tree
            for _, o in ipairs(land) do
                local z = o.w and r.NbAt(o.x, o.y)
                if z then n[z] = n[z] + 1; if z == "south" and not tree and o.x > .1 and o.x < .4 and o.y > 1.1 and o.y < 1.6 then tree = o end end
            end
            assert(n.south > 5 and n.west > 5 and n.swest > 5 and n.nwest > 5 and n.deep > 5, "trees in every zone")
            eq(r.NbAt(.5, .5), nil); eq(r.NbOpen(S, "south"), false)
            -- a zone whose neighbour has not moved in takes nothing, a decoration neither
            eq(r.WhyNot(S, "lantern", tree.x, tree.y - .02), "샘지기 수달 이웃이 정착하면 열리는 땅이에요")
            -- the conditions: the best rating, the money and the neighbour before it (more than one a day)
            eq(r.NbWhy(S, "south"), "최고 평점 230이 필요해요"); S.repBest = 5000
            -- a zone opens only once the neighbour before it in nbOrder lives here (2026-12-15; until then the otter alone), whatever the rating and the money
            eq(r.NbWhy(S, "west"), "농부 토끼 이웃이 먼저 정착해야 열려요"); eq(r.NbWhy(S, "deep"), "약초꾼 여우 이웃이 먼저 정착해야 열려요"); eq(r.NbWhy(S, "swest"), "샘지기 수달 이웃이 먼저 정착해야 열려요"); eq(r.NbWhy(S, "nwest"), "등대지기 부엉이 이웃이 먼저 정착해야 열려요"); eq(r.View(S).nb.west.lock, true); eq(r.View(S).nb.south.lock, false)
            eq(r.Command(S, { action = "Party", zone = "west" }), false); eq(S.ended, false)
            S.coins = 100; local ok, say = r.Command(S, { action = "Party", zone = "south" }); eq(ok, false); eq(say, "돈이 모자라요 · 120 G가 필요해요"); eq(S.coins, 100)
            eq(r.Command(S, { action = "Party", zone = "nowhere" }), false); eq(r.Command(S, { action = "Party" }), false)
            S.coins = 1000; local ex; ok, say, ex = r.Command(S, { action = "Party", zone = "south" }); assert(ok, tostring(say)); eq(S.coins, 880)
            -- the first neighbour is the marshmallow ending, once; the others are open now
            eq(S.ended, true); eq(ex.ending, true); eq(ex.finale, nil); eq(S.fin, nil); eq(r.View(S).nb.swest.lock, false); eq(r.View(S).nb.west.lock, true); eq(r.NbWhy(S, "swest"), nil); eq(S.party, nil); eq(S.did.clear, true)
            eq(say, "샘지기 수달 이웃이 정착했어요 · 남쪽 들머리 구역의 나무가 물러나고 집이 들어섰어요 · 새 요리: 허브 당근구이 · 테이블을 하나 더 놓을 수 있어요")
            -- the neighbour lives there at once: the zone's trees are gone and the house stands
            local keep = S.coins; S.coins = 219; local u = r.View(S); S.coins = keep; eq(u.nb.south.tonight, false); eq(u.nb.swest.why, "돈이 모자라요 · 220 G가 필요해요")
            eq(r.NbOpen(S, "south"), true); eq(S.nb.south.day, S.day); eq(S.nb.south.x, V.nb.south.house[1][1]); eq(S.nb.south.y, V.nb.south.house[1][2])
            local cut = 0; for _ in pairs(S.cut) do cut = cut + 1 end
            eq(cut, n.south); eq(S.cut[tostring(tree.id)], true); eq(#r.Land(S), #land); eq(r.NbOpen(S, "west"), false)
            eq(r.WhyNot(S, "lantern", tree.x, tree.y - .02), nil)
            -- the house takes its ground
            eq(r.WhyNot(S, "bench", S.nb.south.x, S.nb.south.y), "이웃의 집이에요")   -- (the south house stands in the hall since 2026-12-12)
            u = r.View(S); eq(u.nb.south.home, true); eq(u.nb.south.open, true); eq(u.nb.south.why, "샘지기 수달 이웃이 이미 살고 있어요"); eq(u.nb.swest.why, nil)
            -- a second zone the same day, far from the first
            S.coins = 220; ok, say, ex = r.Command(S, { action = "Party", zone = "swest" }); assert(ok); eq(ex, nil); eq(S.coins, 0); eq(r.NbOpen(S, "swest"), true); eq(S.nb.swest.day, S.day)
            -- a new day opens nothing by itself
            S.settle = { day = S.day }; assert(r.Command(S, { action = "NextDay" })); eq(r.NbOpen(S, "west"), false); eq(S.nb.west, nil)
            -- at night no party is set
            S.open = true; ok, say = r.Command(S, { action = "Party", zone = "west" }); eq(ok, false); eq(say, "구역은 낮에 살 수 있어요"); S.open = false
            -- the house stands at its next place when something built stands on the first
            local r2, S2, V2 = camp(); S2.cut = {}; local h = V2.nb.west.house; S2.repBest = 9999; S2.coins = 99999
            assert(r2.Command(S2, { action = "Party", zone = "south" })); assert(r2.Command(S2, { action = "Party", zone = "swest" }))
            S2.seq = S2.seq + 1; S2.placed[#S2.placed + 1] = { id = S2.seq, type = "well", x = h[1][1], y = h[1][2] }
            assert(r2.Command(S2, { action = "Party", zone = "west" }))
            eq(S2.nb.west.x, h[2][1]); eq(S2.nb.west.y, h[2][2])
            -- the cheat moves every neighbour in at once
            ok, say = r2.Command(S2, { action = "Cheat", op = "trees" }); assert(ok); eq(say, "이웃 5집이 정착해 모든 구역이 열렸어요"); eq(S2.fin, true)
            for _, id in ipairs(V2.nbOrder) do assert(S2.nb[id], id); eq(r2.NbOpen(S2, id), true) end; eq(S2.party, nil)
            -- a camp saved with a welcome party set: that neighbour still moves in with the next day
            local r4, S4 = camp(); S4.cut = {}; S4.party = "west"; eq(r4.NbWhy(S4, "west"), "오늘 밤 영업을 마치면 정착해요")
            S4.settle = { day = S4.day }; assert(r4.Command(S4, { action = "NextDay" })); eq(r4.NbOpen(S4, "west"), true); eq(S4.party, nil)
            -- a camp saved when trees were cut with the saw: the ground it cleared stays open without a neighbour, and what
            -- was left of the saw comes back as coins (3 G a pass)
            local r3, S3 = camp(); eq(r3.NbOpen(S3, "deep"), true); eq(S3.nb.deep, nil); S3.saw = 10; S3.hit = {}; local c0 = S3.coins
            assert(r3.Command(S3, { action = "Party", zone = "south" })); eq(S3.coins, c0 - 120 + 30); eq(S3.saw, nil); eq(S3.hit, nil)
            -- every house stands on the camp side of its zone, inside it and inside the land (2026-12-12)
            for _, id in ipairs(V.nbOrder) do
                local z = V.nb[id]
                for _, h in ipairs(z.house) do
                    eq(r.NbAt(h[1], h[2]), id); assert(h[2] - V.nbHouse.foot[2] >= V.bounds.y0 and h[2] + V.nbHouse.foot[2] <= V.bounds.y1, id)
                    -- no neighbour stands (FMClient: .15 in front of its house) within .2 of the kitchen's counter (2026-12-12 user: "너구리가 조리대랑 너무 가까워")
                    local K = V.block.counter
                    assert(not (math.abs(h[1] - K.x) < K.w + .2 and math.abs(h[2] + .15 - K.y) < K.h + .2), id)
                end
            end
            -- a camp saved before the houses moved (no houseV): its houses go to their new places once; one whose new
            -- places are all built on stays; the cheat camp's houses are not moved again
            local r5, S5, V5 = camp(); S5.cut = {}
            S5.nb = { south = { x = .3, y = 1.75, day = 1 }, west = { x = -.16, y = .14, day = 1 } }
            for _, h in ipairs(V5.nb.west.house) do S5.seq = S5.seq + 1; S5.placed[#S5.placed + 1] = { id = S5.seq, type = "well", x = h[1], y = h[2] } end
            r5.Tick(S5, 0)
            eq(S5.houseV, V5.houseV); eq(S5.nb.south.x, V5.nb.south.house[1][1]); eq(S5.nb.south.y, V5.nb.south.house[1][2])
            eq(S5.nb.west.x, -.16); eq(S5.nb.west.y, .14)
            S5.nb.south.x = .5; r5.Tick(S5, 0); eq(S5.nb.south.x, .5)
            -- a new camp's first house carries the version, so it is never moved later
            local r6, S6, V6 = camp(); S6.cut = {}; S6.coins = 1000; S6.repBest = 230
            assert(r6.Command(S6, { action = "Party", zone = "south" })); eq(S6.houseV, V6.houseV)
            -- the last neighbour moving in is the closing ending, once
            local r7, S7, V7 = camp(); S7.cut = {}; S7.repBest = 20000; S7.coins = 99999; local last
            for i, id in ipairs(V7.nbOrder) do local ok7, _, e7 = r7.Command(S7, { action = "Party", zone = id }); assert(ok7, id); last = e7; if i > 1 and i < #V7.nbOrder then eq(e7, nil) end end
            eq(last.finale, true); eq(last.ending, nil); eq(S7.fin, true); eq(r7.View(S7).fin, true)
        end)
        test("10 the peddler comes every other day (daily with the dock) with rice and four day-picked goods the rating has opened", function()
            local r, S, V = camp(); S.rep = 0; S.repBest = 0
            eq(r.Peddler(S), false); eq(r.Command(S, { action = "BuyPed", key = "rice" }), false)
            S.day = 2; r.Tick(S, 0); eq(r.Peddler(S), true)
            -- nothing but the three rating-0 goods can turn up yet
            eq(#S.ped.keys, 4); eq(S.ped.keys[1], "rice"); assert(has(S.ped.keys, "food")); assert(has(S.ped.keys, "woodp")); assert(has(S.ped.keys, "stonep")); eq(S.ped.food, "herb"); eq(S.ped.day, 2)
            local list = r.PedList(S); eq(#list, 4); eq(list[1].key, "rice"); eq(list[1].name, "쌀 한 자루"); eq(list[1].cost, 10); eq(list[1].qty, 6); eq(list[1].left, 6)
            S.coins = 100
            assert(r.Command(S, { action = "BuyPed", key = "food" })); eq(S.inv.herb, 1); eq(S.coins, 88); assert(r.Command(S, { action = "BuyPed", key = "food" })); eq(r.Command(S, { action = "BuyPed", key = "food" }), false); eq(S.coins, 76)
            local wood = S.inv.wood; assert(r.Command(S, { action = "BuyPed", key = "woodp" })); eq(S.inv.wood, wood + 2); eq(S.coins, 56); eq(r.Command(S, { action = "BuyPed", key = "woodp" }), false)
            local stone = S.inv.stone; assert(r.Command(S, { action = "BuyPed", key = "stonep" })); eq(S.inv.stone, stone + 2); eq(S.coins, 36)
            S.coins = 40; for _ = 1, 4 do assert(r.Command(S, { action = "BuyRice" })) end; eq(S.inv.rice, 4); eq(S.coins, 0); eq(r.Command(S, { action = "BuyPed", key = "rice" }), false)
            S.coins = 100; assert(r.Command(S, { action = "BuyPed", key = "rice" })); assert(r.Command(S, { action = "BuyPed", key = "rice" })); eq(r.Command(S, { action = "BuyPed", key = "rice" }), false); eq(S.inv.rice, 6)
            eq(r.Command(S, { action = "BuyPed", key = "invite" }), false)
            -- the same day shows the same four to everyone; they are four of the opened ones
            S.repBest = 200; r.Tick(S, 0); eq(#S.ped.keys, 5)
            local r2, S2 = camp(nil, 99); S2.rep = 200; S2.repBest = 200; S2.day = 2; r2.Tick(S2, 0)
            for i = 1, 5 do eq(S.ped.keys[i], S2.ped.keys[i]); assert(i == 1 or V.ped.items[S.ped.keys[i]], S.ped.keys[i]) end
            local other = false
            for d = 4, 12, 2 do S2.day = d; r2.Tick(S2, 0); for i = 2, 5 do if S2.ped.keys[i] ~= S.ped.keys[i] then other = true end end end
            eq(other, true)
            eq(V.ped.items.whet.cost, 15); eq(V.ped.items.whet.rep, 60); eq(V.ped.items.sturdy.cost, 60); eq(V.ped.items.basket.rep, 400); eq(V.ped.items.invite.rep, 1500); eq(V.ped.items.invite.cost, 90)
            eq(V.ped.items.food.cost, 12); eq(V.ped.items.food.qty, 2); eq(V.ped.items.veg.cost, 15); eq(V.ped.items.flantern.cost, 70); eq(V.ped.items.rug.cost, 360); eq(V.ped.show, 4)
            S.day = 3; eq(r.Peddler(S), false); put(r, S, "dock"); eq(r.Peddler(S), true)
        end)
        test("10 what the peddler's goods do: ingredients, whetstone, sturdy tool, fertiliser, basket, and the boosts for tonight only", function()
            local r, S = camp()
            local d = dayWith(r, S, "veg"); local v = S.ped.veg; eq(v, d % 4 < 2 and "mush" or "carrot"); assert(r.Command(S, { action = "BuyPed", key = "veg" })); eq(S.inv[v], 1)
            dayWith(r, S, "whet"); local coins = S.coins
            local ok, say = r.Command(S, { action = "BuyPed", key = "whet" }); eq(ok, false); eq(say, "지금은 쓸 곳이 없어요"); eq(S.coins, coins)
            S.tools.axe = 1; S.tools.pick = 2; S.tools.spear = 0; assert(r.Command(S, { action = "BuyPed", key = "whet" })); eq(S.tools.axe, 3); eq(S.tools.pick, 2); eq(S.tools.spear, 0); eq(S.coins, coins - 15)
            d = dayWith(r, S, "sturdy"); local t = ({ "spear", "axe", "pick" })[d % 3 + 1]; eq(S.ped.tool, t); S.had[t] = nil
            assert(r.Command(S, { action = "BuyPed", key = "sturdy" })); eq(S.tools[t], 8); eq(S.had[t], true); eq(r.Command(S, { action = "BuyPed", key = "sturdy" }), false)
            dayWith(r, S, "fert"); ok, say = r.Command(S, { action = "BuyPed", key = "fert" }); eq(ok, false); eq(say, "지금은 쓸 곳이 없어요")
            local a, b = build(r, S, "herbbed"), build(r, S, "garden"); a.stock = 1; b.stock = 0
            assert(r.Command(S, { action = "BuyPed", key = "fert" })); eq(b.stock, 2); eq(a.stock, 1); assert(r.Command(S, { action = "BuyPed", key = "fert" })); eq(a.stock, 2)
            d = dayWith(r, S, "basket"); S.used = {}; S.nodes.herb = 3; S.nodes.clam = 2
            assert(r.Command(S, { action = "BuyPed", key = "basket" })); eq(S.basket, d)
            ok, say = r.Command(S, { action = "Gather", node = "herb", score = 60 }); assert(ok); eq(say, "허브 +3 · 솜씨 60 · 큰 바구니 +1")
            S.inv.clam = 0; assert(r.Command(S, { action = "Gather", node = "clam", score = 60, hits = 3 })); eq(S.inv.clam, 4)
            S.day = d + 1; local herb = S.inv.herb; assert(r.Command(S, { action = "Gather", node = "herb", score = 60 })); eq(S.inv.herb, herb + 2)
            d = dayWith(r, S, "tea"); assert(r.Command(S, { action = "BuyPed", key = "tea" })); eq(r.WaitNow(S), 55); S.day = d + 1; eq(r.WaitNow(S), 45)
            d = dayWith(r, S, "flyer"); assert(r.Command(S, { action = "BuyPed", key = "flyer" })); near(r.GapNow(S), 5.5); S.day = d + 1; near(r.GapNow(S), 6.5)
            d = dayWith(r, S, "flantern"); assert(r.Command(S, { action = "BuyPed", key = "flantern" })); eq(r.ShiftNow(S), 85); S.day = d + 1; eq(r.ShiftNow(S), 75)
            d = dayWith(r, S, "spice"); assert(r.Command(S, { action = "BuyPed", key = "spice" })); near(r.TipBonus(S), .05); S.day = d + 1; near(r.TipBonus(S), 0)
            d = dayWith(r, S, "invite"); assert(r.Command(S, { action = "BuyPed", key = "invite" }))
            local g = seat(r, S); local rep = S.rep; assert(serve(r, S, g, 70)); eq(S.rep, rep + 12 + 2 + 1)
            -- a peddler-only decoration is put down straight away, and only on a day the peddler brings it
            r, S = camp()
            ok = r.Command(S, { action = "Place", type = "rug", x = .4, y = .6 }); eq(ok, false)
            dayWith(r, S, "rug"); coins = S.coins
            local _, _, extra = r.Command(S, { action = "BuyPed", key = "rug" }); eq(extra.place, "rug"); eq(S.coins, coins)
            ok, say = r.Command(S, { action = "Place", type = "rug", x = .4, y = .6 }); assert(ok); eq(say, "이국 양탄자 놓았어요 · -360 G · 분위기 3")
        end)
        -- 2026-12-29: the fertiliser filled a spot whose tries of the day were used up, so nothing more could be gathered
        test("10 what the fertiliser filled can be gathered the same day, that much and only that day", function()
            local r, S = camp(); dayWith(r, S, "fert"); local bed, g = build(r, S, "herbbed"), build(r, S, "garden")
            local function all(c) local n = 0; c.action = "Gather"; c.score = 60; while n < 50 and r.Command(S, c) do n = n + 1 end; return n end
            local function fert() return r.Command(S, { action = "BuyPed", key = "fert" }) end
            eq(all{ spot = g.id }, 2); eq(r.UsesLeft(S, "carrot"), 0); eq(all{ spot = bed.id }, 1 + 1); eq(r.UsesLeft(S, "herb"), 2)
            assert(fert()); local f, o, k = g, bed, "carrot"; if bed.stock > 0 then f, o, k = bed, g, "herb" end; eq(f.stock, 2); eq(o.stock, 0)
            eq(r.UsesLeft(S, k), k == "herb" and 4 or 2); eq(r.View(S).uses[k], r.UsesLeft(S, k)); eq(r.UsesLeft(S, k == "herb" and "carrot" or "herb"), k == "herb" and 0 or 2)
            -- (a saved camp opened again still has it)
            local json = require("cjson"); local q = assert(r.Restore(json.decode(json.encode(S)), "single")); eq(r.UsesLeft(q, k), r.UsesLeft(S, k))
            eq(all{ spot = f.id }, 2); eq(f.stock, 0)
            -- a half full one: only what was missing comes on top
            o.stock = 1; f.stock = 2; local other = k == "herb" and "carrot" or "herb"; local left = r.UsesLeft(S, other); assert(fert()); eq(o.stock, 2); eq(r.UsesLeft(S, other), left + 1)
            -- not used up today: the next day has its usual tries (an empty bag: no guest comes, the night ends at once)
            for i in pairs(S.inv) do S.inv[i] = 0 end
            assert(r.Command(S, { action = "Open" })); run(r, S, 5); assert(r.Command(S, { action = "Close" })); run(r, S, 1); assert(r.Command(S, { action = "NextDay" }), "the night is not over")
            eq(r.UsesLeft(S, "carrot"), 2); eq(r.UsesLeft(S, "herb"), 4)
        end)
        test("10 a fertilised building taken down and put up again gives nothing more", function()
            local r, S = camp(); dayWith(r, S, "fert"); local bed = build(r, S, "herbbed"); local n = 0
            local function all(c) c.action = "Gather"; c.score = 60; while n < 50 and r.Command(S, c) do n = n + 1 end end
            all{ spot = bed.id }; eq(n, 2); assert(r.Command(S, { action = "BuyPed", key = "fert" })); eq(bed.stock, 2)
            for _ = 1, 3 do assert(r.Command(S, { action = "Remove", id = bed.id })); bed = build(r, S, "herbbed"); eq(bed.stock, 0); all{ spot = bed.id } end; eq(n, 2)
            all{ node = "herb" }; eq(n, 4)
        end)
        -- 2026-12-28 (user: "행상한테 재료를 팔 수 있게 해줘")
        test("10 the peddler buys ingredients at half its own price, by day, up to the visit's count; what cannot be sold changes nothing", function()
            local r, S, V = camp(); local C = r.Config; for k in pairs(S.inv) do S.inv[k] = 0 end; S.inv.fish = 5; S.inv.mush = 9; S.coins = 100; S.day = 1; r.Tick(S, 0)
            local function no(c, line) c.action = "SellPed"; local rev = S.rev; local fish, mush, coins = S.inv.fish, S.inv.mush, S.coins; local ok, say = r.Command(S, c); eq(ok, false); if line then eq(say, line) end; eq(S.inv.fish, fish); eq(S.inv.mush, mush); eq(S.coins, coins); eq(S.rev, rev) end
            no({ item = "fish", n = 1 }, "오늘은 행상이 오지 않았어요"); eq(r.View(S).sell, nil)
            S.day = 2; r.Tick(S, 0); local u = r.View(S).sell; eq(u.left, 6); eq(u.qty, 6)
            for k, p in pairs({ fish = 6, clam = 6, herb = 6, carrot = 7, mush = 7, rice = 5, wood = 5, stone = 5 }) do eq(r.SellPrice(k), p); eq(u.price[k], p) end
            for _, k in ipairs(C.items) do assert(r.SellPrice(k), k) end
            local ok, say, x = r.Command(S, { action = "SellPed", item = "fish", n = 3 }); assert(ok, say); eq(say, "생선 3개를 팔았어요 · +18 G"); eq(x.got, 18); eq(S.inv.fish, 2); eq(S.coins, 118); eq(r.View(S).sell.left, 3)
            -- (the day's sales, which the ranking counts, are the restaurant's alone)
            eq(S.shift, 0); eq(S.best, 0); eq(S.tot.earned, 0)
            no({ item = "fish", n = 3 }, "가진 것보다 많이 팔 수 없어요 · 생선 2개"); no({ item = "herb", n = 1 }, "가진 것보다 많이 팔 수 없어요 · 허브 0개")
            for _, n in ipairs({ 0, -1, 1.5, "x", 0 / 0, 1 / 0, {} }) do no({ item = "fish", n = n }) end; no({ item = "fish" }); no({ n = 1 }); no({ item = "gold", n = 1 }); no({ item = {}, n = 1 })
            no({ item = "mush", n = 4 }, "오늘은 3개까지만 더 사요")
            assert(r.Command(S, { action = "SellPed", item = "mush", n = 3 })); eq(S.inv.mush, 6); eq(S.coins, 139); no({ item = "mush", n = 1 }, "오늘은 더 사지 않아요 · 다음에 또 팔아 주세요")
            -- the count is of the day: it stays in a saved camp and a better rating, and is new at the next visit
            S.repBest = S.repBest + 500; r.Tick(S, 0); eq(r.View(S).sell.left, 0)
            local json = require("cjson"); local q = assert(r.Restore(json.decode(json.encode(S)), "single")); eq(r.View(q).sell.left, 0); eq(r.Command(q, { action = "SellPed", item = "mush", n = 1 }), false)
            S.day = 4; r.Tick(S, 0); eq(r.View(S).sell.left, 6)
            S.open = true; no({ item = "mush", n = 1 }, "밤에는 행상에게 팔 수 없어요"); S.open = false
            S.tut = 6; no({ item = "mush", n = 1 }, C.guideSay)
        end)
        test("10 nothing bought from the peddler can be sold back for more, whatever the tables say", function()
            local function sheet(rice, food, veg, wood, stone, rate) return { Peddler = { rows = { rice = { Cost = rice }, food = { Cost = food }, veg = { Cost = veg }, woodp = { Cost = wood }, stonep = { Cost = stone } } }, General = { rows = { pedBuyRate = { Value = rate }, pedBuyQty = { Value = 20 } } } } end
            for _, t in ipairs({ sheet(10, 12, 15, 20, 20, .5), sheet(1, 2, 1, 1, 3, 1), sheet(7, 9, 11, 13, 15, 4), sheet(0, 0, 0, 0, 0, 9) }) do
                local r = f.FMRules.Create(seeded(7), t); eq(#r.TableNotes, 0); local V = r.Config.v2; eq(V.ped.buyQty, 20); local unit = { rice = V.ped.rice.cost, wood = V.ped.items.woodp.cost / 2, stone = V.ped.items.stonep.cost / 2 }
                for _, k in ipairs({ "fish", "clam", "herb" }) do unit[k] = V.ped.items.food.cost end; for _, k in ipairs({ "carrot", "mush" }) do unit[k] = V.ped.items.veg.cost end
                for _, k in ipairs(r.Config.items) do local p = r.SellPrice(k); assert(p == 0 or p < unit[k], k .. " sold for " .. p .. ", bought for " .. unit[k]) end
            end
            -- all it has, bought and sold back
            local r, S = camp(); for k in pairs(S.inv) do S.inv[k] = 0 end; S.day = 2; S.repBest = 0; r.Tick(S, 0); local coins, n = S.coins, 0
            for _, k in ipairs({ "rice", "food", "woodp", "stonep" }) do while r.Command(S, { action = "BuyPed", key = k }) do end end
            for _, k in ipairs(r.Config.items) do while r.Command(S, { action = "SellPed", item = k, n = 1 }) do n = n + 1 end end; eq(n, 6); assert(S.coins < coins)
            -- a price of nothing: it is not taken
            r = f.FMRules.Create(seeded(7), sheet(1, 1, 1, 1, 1, .5)); S = r.New("single", true); S.tut = 99; S.day = 2; S.inv.fish = 1; local ok, say = r.Command(S, { action = "SellPed", item = "fish", n = 1 }); eq(ok, false); eq(say, "행상이 사지 않는 물건이에요"); eq(S.inv.fish, 1)
        end)
        test("11 orders are spread evenly over the menu, and a dish takes the V2 amounts of ingredients", function()
            local r, S, V = camp()
            eq(V.recipes.fish.needs.herb, 2); eq(V.recipes.soup.needs.clam, 2); eq(V.recipes.carrot.needs.carrot, 2); eq(V.recipes.skewer.needs.herb, 2); eq(V.recipes.rice.needs.clam, 2)
            eq(r.Config.recipes.soup.needs.clam, 1)
            S.inv.clam = 1; eq(r.CanMake(S, "soup"), false); eq(#r.Menu(S), 0); S.inv.clam = 2; eq(r.CanMake(S, "soup"), true); eq(r.Menu(S)[1], "soup")
            S.inv.clam = 40; S.inv.fish = 40; S.inv.herb = 40
            for i = 2, 6 do S.tables[i] = { x = .3 + i * .05, y = .8 } end
            assert(r.Command(S, { action = "Open" }))
            for _ = 1, 6 do assert(r.Command(S, { action = "Cheat", op = "guest" })) end
            eq(S.ordered.soup, 3); eq(S.ordered.fish, 3)
            local n = { soup = 0, fish = 0 }
            for i = 1, 6, 2 do assert(S.guests[i].dish ~= S.guests[i + 1].dish); n[S.guests[i].dish] = n[S.guests[i].dish] + 1 end
            -- guests walk in from the far end of the road with 45 s of patience
            eq(S.guests[1].wait0, 45); near(S.guests[1].sy, 1.8); near(S.guests[1].sx, .47); near(S.guests[2].sx, .485)
            -- a new night starts the count again
            assert(r.Command(S, { action = "Close" }) == false); run(r, S, 2); assert(r.Command(S, { action = "Close" })); run(r, S, 3); assert(S.settle)
            assert(r.Command(S, { action = "NextDay" })); assert(r.Command(S, { action = "Open" })); eq(next(S.ordered), nil)
        end)
        test("11 serving: tip and rating by the mark, +2 when fast, -5 when a guest gives up; the best mark of each dish is kept", function()
            local r, S = camp()
            local g = seat(r, S)
            local ok, say = serve(r, S, g, 85); assert(ok); eq(S.rep, 9030); eq(say, "조개 수프 서빙 · 평점 +30 · 빠른 서빙 +2 · 다 먹으면 자리를 치워요"); eq(S.topq.soup, 85); eq(S.served.soup, 1)
            run(r, S, 4); local coins = S.coins; assert(r.Command(S, { action = "Clean", table = 1 })); eq(S.coins - coins, 26 + 16); eq(S.shift, 42); eq(S.best, 42)
            run(r, S, 12); g = S.guests[1]; eq(g.state, "sit"); g.wait = g.wait0 * .4
            ok, say = serve(r, S, g, 20); assert(ok); eq(S.rep, 9027); eq(say, "조개 수프 서빙 · 평점 -3 · 손님이 실망했어요 · 다 먹으면 자리를 치워요"); eq(S.topq.soup, 85)
            run(r, S, 4); assert(r.Command(S, { action = "Clean", table = 1 })); run(r, S, 12); g = S.guests[1]; eq(g.state, "sit")
            g.wait = .05; r.Tick(S, .1); eq(S.rep, 9022); eq(S.say, "손님이 기다리다 돌아갔어요 · 평점 -5"); eq(S.repBest, 9030)
        end)
        test("11 a special plate: twice the ingredients, quality up to 100 (a plain plate up to 70), the rating and tip by quality", function()
            local r, S, V = camp()
            eq(V.specialRep, 0); eq(V.cookMax, 70); eq(V.specialMax, 100); eq(r.View(S).special, true); eq(r.View(S).cookMax, 70)
            local g = seat(r, S); S.inv.clam = 3
            local ok, say = r.Command(S, { action = "Cook", recipe = "soup", special = true }); eq(ok, false); eq(say, "특선은 재료가 2배로 들어요 · 재료가 모자라요"); eq(S.inv.clam, 3)
            eq(r.View(S).make.soup, true); eq(r.View(S).make2.soup, false)
            S.inv.clam = 5; eq(r.View(S).make2.soup, true)
            local ex; ok, say, ex = r.Command(S, { action = "Cook", recipe = "soup", special = true }); assert(ok, tostring(say)); eq(S.inv.clam, 1); eq(ex.special, true); eq(ex.portions, 1)
            ok, say = r.Command(S, { action = "CookDone", score = 85 }); assert(ok); eq(say:sub(1, #"특선 조개 수프 완성"), "특선 조개 수프 완성"); eq(S.plates[1].sp, true); eq(S.plates[1].q, 85)
            local rep = S.rep; assert(r.Command(S, { action = "Serve", guest = g.id })); ok, say = r.Command(S, { action = "Deliver", guest = g.id }); assert(ok)
            eq(S.rep, rep + 28 + 2); eq(say, "조개 수프 서빙 · 평점 +30 · 빠른 서빙 +2 · 다 먹으면 자리를 치워요")
            run(r, S, 4); local coins = S.coins; assert(r.Command(S, { action = "Clean", table = 1 })); eq(S.coins - coins, 26 + 16)
            -- the oven's second plate is special too and takes its own two sets; a plain dish is as before
            put(r, S, "oven"); S.inv.clam = 9
            ok, say, ex = r.Command(S, { action = "Cook", recipe = "soup", special = true }); assert(ok); eq(S.inv.clam, 1); eq(ex.portions, 2)
            assert(r.Command(S, { action = "CookDone", score = 100 })); eq(#S.plates, 2); eq(S.plates[2].sp, true); eq(S.plates[2].q, 100)
            S.inv.clam = 7; ok, say, ex = r.Command(S, { action = "Cook", recipe = "soup", special = true }); assert(ok); eq(S.inv.clam, 3); eq(ex.portions, 1); r.Command(S, { action = "CookQuit" })
            S.inv.clam = 2; ok, say, ex = r.Command(S, { action = "Cook", recipe = "soup" }); assert(ok); eq(S.inv.clam, 0); eq(ex.special, nil)
            assert(r.Command(S, { action = "CookDone", score = 95 })); eq(S.plates[#S.plates].sp, nil); eq(S.plates[#S.plates].q, 70)
        end)
        -- 2026-12-14 (user: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다")
        test("11 no star rank: the stage follows the neighbours (1 + neighbours, 5 at most) and opens dishes and tables; nothing is claimed", function()
            local r, S, V = camp(); S.coins = 99999
            eq(V.stars, nil); eq(r.Goal(S), nil); eq(r.CanClaim(S), false); eq(r.Command(S, { action = "Claim" }), false); eq(S.star, 1); eq(r.TableCap(S), 2)
            S.rep = 9000; S.best = 9000; S.topq.fish = 100; eq(r.CanClaim(S), false)
            eq(V.recipes.carrot.star, 2); eq(V.recipes.skewer.star, 3); eq(V.recipes.rice.star, 4)
            local ok, say = r.Command(S, { action = "Party", zone = V.nbOrder[1] }); assert(ok); eq(S.star, 2); eq(r.TableCap(S), 3)
            assert(say:find("새 요리: 허브 당근구이 · 테이블을 하나 더 놓을 수 있어요", 1, true), say)
            ok, say = r.Command(S, { action = "Party", zone = V.nbOrder[2] }); assert(ok, say); eq(S.star, 3); assert(say:find("새 요리: 버섯꼬치", 1, true), say)
            for i = 3, 6 do ok, say = r.Command(S, { action = "Party", zone = V.nbOrder[i] }); assert(ok, say) end
            eq(S.star, 5); eq(r.TableCap(S), 5); assert(not say:find("테이블을 하나 더", 1, true), say)
            -- a camp saved with stars and no neighbour falls back to its neighbours' stage at the next command
            local r2, S2 = camp(); S2.star = 5; r2.Tick(S2, .1); eq(S2.star, 1)
            S2.stageFix = 4; r2.Tick(S2, .1); eq(S2.star, 4)
        end)
        test("12 the ending's one-line review: totals kept on the way, the strongest trait of the record gives the title", function()
            local r = f.FMRules.Create(seeded(7)); local S = r.New("single", true)
            eq(S.tot.left, 0); eq(S.tot.earned, 0); eq(S.tot.gathered, 0)
            assert(r.Command(S, { action = "Gather", node = "clam", score = 0, hits = 0 })); eq(S.tot.gathered, 4)
            -- the record of a finished camp: nobody turned away, fish the favourite
            S.day = 9; S.served = { fish = 30, soup = 12, carrot = 5 }; S.repBest = 120; S.tot.left = 0
            local rv = r.Review(S)
            eq(rv.title, "한 명도 돌려보내지 않은 다정한 캠프지기"); eq(rv.facts.served, 47); eq(rv.facts.fav, "허브 생선구이"); eq(rv.facts.favN, 30)
            eq(rv.line, "9일 동안 손님에게 요리 47접시를 냈어요 · 가장 사랑받은 메뉴는 허브 생선구이(30접시) · 기다리다 돌아간 손님이 한 명도 없었어요.")
            -- a fast camp that lost a guest: the speed is what stands out
            S.tot.left = 2; S.day = 5; eq(r.Review(S).title, "번개처럼 이웃을 맞은 캠프지기")
            -- many decorations (ground tiles do not count)
            S.day = 9; for i = 1, 12 do S.placed[#S.placed + 1] = { id = 100 + i, type = "lantern", x = 0, y = 0 } end
            for i = 1, 30 do S.placed[#S.placed + 1] = { id = 200 + i, type = "path", x = 0, y = 0 } end
            rv = r.Review(S); eq(rv.facts.decor, 12); eq(rv.title, "캠핑장을 꾸민 감성 장인")
            -- nothing stands out: the plain title, and the review reaches the client only after the ending
            local T = r.New("single", true); T.day = 8; eq(r.Review(T).title, "숲속 식당의 캠프지기"); eq(r.Review(T).facts.fav, nil)
            eq(r.View(T).review, nil); T.ended = true; eq(r.View(T).review.title, "숲속 식당의 캠프지기")
            -- a guest who gives up is counted
            local r2, S2 = camp(); S2.tot = { left = 0, earned = 0, gathered = 0 }
            local g = seat(r2, S2); g.wait = .05; run(r2, S2, .5); eq(S2.tot.left, 1)
        end)
        test("land: everything that starts on the land comes from the seed, with stable ids; a shared village always gets the same forest", function()
            local r = f.FMRules.Create(seeded(7)); local M = r.New("single", true); local A = r.Land(M)
            local r2 = f.FMRules.Create(seeded(1234)); local B = r2.Land(r2.New("single", true))
            -- the forest is thinner than the prototype's (its trees are drawn bigger instead): a little over two hundred things
            -- (2026-11-29: with the 69 trees round the land, which can be cleared now too; those across the water are scenery)
            assert(#A > 100 and #A < 600, "forest size: " .. #A); eq(#A, #B)
            for i, o in ipairs(A) do eq(o.id, i); eq(o.k, B[i].k); eq(o.x, B[i].x); eq(o.y, B[i].y); eq(o.s, B[i].s); eq(o.f, B[i].f); eq(o.w, B[i].w) end
            eq(A[1].k, "tent"); near(A[1].x, .499); near(A[1].y, .212); eq(A[1].w, false); eq(A[1].s, 1)
            local kinds, wild, base, ring, cover, autumn, free = {}, 0, 0, 0, 0, 0, 0
            local byId = {}; for _, o in ipairs(A) do byId[o.id] = o end
            for _, o in ipairs(A) do
                kinds[o.k] = (kinds[o.k] or 0) + 1; if o.w then wild = wild + 1 end
                -- ground cover (2026-11-29): not wild, near the tree it belongs to, off the camp and the road
                -- (the oak forest: cover in a clearing belongs to no tree, cover = 0 and no g; cover near a tree belongs to it)
                if o.cover then cover = cover + 1; eq(o.w, false)
                    if o.cover == 0 then eq(o.g, nil); free = free + 1 else eq(o.g, 1); local t = byId[o.cover]; assert(t and t.w, "cover without its tree")
                        local dx, dy = (t.x - o.x) * 32, (t.y - o.y) * 23.5; assert(dx * dx + dy * dy < 3.2 * 3.2 and dx * dx + dy * dy > 1.4 * 1.4, "cover far from its tree") end
                    assert(not (o.x > -.04 and o.y < 1.04 and o.y > -.02), "cover in the camp"); assert(o.k:sub(1, 5) == "cover")
                else
                local tree = o.k:sub(1, 1) == "t" and o.k ~= "tent" or o.k:sub(1, 1) == "b"; eq(o.w, tree)
                eq(type(o.f), "boolean"); assert(o.ring or (o.x > -1 and o.x < 1.34 and o.y > -.72 and o.y < 1.78), o.k .. " off the land")
                -- a forest tree has a shade (c 1-3, a round one 4-5 too); sizes run from small at the camp to large out (.84 - 1.85)
                if o.g then assert(o.c and o.c >= 1 and o.c <= 5 and (o.c <= 3 or o.k == "treeB"), "shade"); if o.c >= 4 then autumn = autumn + 1 end; assert(o.s >= (o.fill and .76 or .83) and o.s <= 1.86, "size " .. o.s) end
                -- a tree of the ring stands outside the land: wild, a tree
                -- (past the land's left, top or bottom edge, but on the grass that ends 3 units out: 2.2 units at most (the grid row past the bottom edge), and never across the water)
                if o.ring then ring = ring + 1; assert(o.w and tree, "ring tree"); eq(o.g, 1.5); assert(o.x < -1 or (o.y > -.03 and o.y < .07) or o.y > 1.75 or o.y < -.7, "a ring tree on the land")
                    assert(o.x > -1 - 2.2 / 32 and o.x <= 1.35 and o.y > -.75 - 2.2 / 23.4 and o.y < 1.75 + 2.2 / 23.4, "a ring tree off the grass " .. o.x .. " " .. o.y)
                elseif o.x > -.04 and o.y > .1 and o.y < 1.04 then base = base + 1; eq(o.g, nil) else assert(o.w); eq(o.g, o.k:sub(1, 1) == "t" and 1.5 or 1.3) end
                -- the road from the hall down to the edge stays open
                assert(o.ring or not (math.abs(o.x - .5) < .06 and o.y > .95), "a tree on the road")
                end
            end
            -- 2026-11-29: the forest is trees only (the few bushes left are the camp's own): round trees, pines and birches
            -- 2026-11-29, the oak forest: mostly oaks (treeE), round trees and pines among them, young trees (treeF) by the camp, no birch
            assert(base <= 17 + 40); assert(kinds.treeA == nil and kinds.treeD == nil and kinds.treeE > 30 and kinds.treeB > 10 and kinds.treeC > 5 and (kinds.treeF or 0) > 0 and kinds.bushD <= 3 and kinds.bushL <= 3, "kinds " .. kinds.treeE .. " " .. kinds.treeB .. " " .. kinds.treeC); eq(kinds.tent, 1); eq(kinds.supplies, 1); eq(kinds.pot, 1); eq(kinds.logA, 1)
            assert(wild > 90 and wild < 600, "wild " .. wild); eq(ring, 77); eq(cover, 0); eq(autumn, 0); eq(free, 0)
            -- no tree of the ring stands in the beach strip (the sand runs past the land's top and bottom edges there)
            for _, o in ipairs(A) do if o.ring then assert(o.x < .86 or o.y < -.44, "a ring tree on the beach " .. o.x) end end
            -- every camp has the same forest (it is drawn as ready-made pieces); the same state always gives the same land, and math.random is not used
            local S1, S2 = r.New("single", true), r.New("single", true); eq(S1.seed, S2.seed); eq(S1.seed, M.seed)
            local L1, L1b, L2 = r.Land(S1), r.Land(S1), r.Land(S2); eq(#L1, #L1b); local same = true
            for i, o in ipairs(L1) do eq(o.x, L1b[i].x); if not L2[i] or L2[i].x ~= o.x then same = false end end
            eq(same, true); eq(#L1, #A); eq(#r.Land(r.New("quick")), 0)
            -- what stands in the camp to look at: the land of a wide camp; on the one-screen camp only the props, none of them forest
            eq(#r.Props(S1), #L1); local Q = r.Props(r.New("quick")); eq(Q[1].k, "tent"); eq(#Q > 8 and #Q <= 17, true); eq(#r.Props(r.New("multi")), #L1)
            for _, o in ipairs(Q) do eq(o.x > -.04 and o.y < 1.04, true) end
            S1.cut[tostring(L1[30].id)] = true; eq(#r.Land(S1), #L1)
        end)
        test("land: the campfire ring, the lying logs, the woodpile and the small trees of the start are gone, but every id stays (2026-11-29)", function()
            local r, S, V = camp()
            local land = r.Land(S); local gone, forest = 0, 0
            -- (ids 2-17 are the camp's own things of the start; the forest's trees of the same kinds stay)
            for i, o in ipairs(land) do
                eq(o.id, i); if o.g then forest = forest + 1 end
                eq(o.gone == true, o.id > 1 and o.id <= 17 and V.landGone[o.k] == true)
                if o.gone then
                    gone = gone + 1
                    -- it cannot be cleared and is in nobody's way: a building may stand right on it when nothing else is near
                    local alone = true
                    for _, q in ipairs(land) do if q ~= o and not q.w and not q.gone and math.abs(q.x - o.x) < .2 and math.abs(q.y - o.y) < .2 then alone = false end end
                    local zone = r.ZoneAt(o.x, o.y - .02); local ty = zone == "forest" and "herbbed" or (zone == "hall" and "campfire" or "clambed")
                    local why = r.WhyNot(S, ty, o.x, o.y - .02)
                    if alone then assert(why ~= "다른 물건이 있어요", o.k .. " still blocks") end
                end
            end
            eq(gone, 16); eq(forest, 444);   -- (227 of the rows and the ring, 217 fill trees, 2026-12-09)
            eq(land[1].k, "tent"); eq(land[1].gone, nil)
            -- the one-screen camp leaves them out of its own props the same way
            for _, o in ipairs(r.Props(r.New("quick"))) do eq(o.gone == true, o.id > 1 and o.id <= 17 and V.landGone[o.k] == true) end
        end)
        -- 2026-12-02: the saved camp of the main screen's 새 게임 / 이어하기 / 같이하기
        test("a saved camp is cut into pieces and put together again, and a changed piece is refused", function()
            local r = f.FMRules.Create(seeded(3))
            local text = string.rep("가나다abc{}[]\"", 700)
            local head, parts = r.SavePack(text, 1, 1000)
            eq(#parts, math.ceil(#text / 1000)); eq(r.SaveHead(head).slot, 1); eq(r.SaveHead(head).n, #parts); eq(r.SaveHead(head).bytes, #text)
            eq(r.SaveJoin(head, parts), text)
            local one, p1 = r.SavePack("{}", 0, 6000); eq(#p1, 1); eq(r.SaveJoin(one, p1), "{}")
            local bad = {}; for i, p in ipairs(parts) do bad[i] = p end; bad[2] = bad[2]:sub(1, -2) .. "x"
            eq(r.SaveJoin(head, bad), nil)
            bad[2] = nil; eq(r.SaveJoin(head, bad), nil)
            eq(r.SaveHead("hello"), nil); eq(r.SaveHead(nil), nil); eq(r.SaveJoin("2|0|1|5|1", { "abcde" }), nil)
        end)
        test("a saved camp comes back as it was, without guests or open panels", function()
            local r, S = camp("single", 5)
            S.coins = 321; S.day = 4; S.star = 3; S.guests = { { id = 1 } }; S.gathering = { node = "clam" }; S.say = "x"; S.ui = { a = 1 }
            local okJ, json = pcall(require, "cjson")
            local T = S
            if okJ and json then
                T = json.decode(json.encode(S))
                local function ints(t) for k, v in pairs(t) do if type(v) == "table" then ints(v) elseif math.type(v) == "float" and v == math.floor(v) then t[k] = math.tointeger(v) end end; return t end
                ints(T)
            end
            T.riceToday = nil   -- a field the save did not have yet
            local rev = T.rev
            local B = r.Restore(T)
            assert(B ~= nil, "not restored")
            eq(B.coins, 321); eq(B.day, 4); eq(B.star, 3); eq(B.gm, "single"); eq(#B.guests, 0); eq(B.gathering, nil); eq(B.say, nil); eq(B.ui, nil)
            eq(B.riceToday, 0); eq(B.tut, r.Config.v2.tutSteps); eq(B.rev, rev + 1); eq(B.ext, true)
            -- it plays on
            run(r, B, 3); eq(r.Command(B, { action = "ToggleOpen" }) ~= nil, true)
            eq(r.Restore({ v = 1 }), nil); eq(r.Restore("x"), nil); eq(r.Restore({ v = 2, inv = {}, tables = {} }), nil)
        end)
        test("같이하기 opens the owner's camp to two and gives it back as a camp of one", function()
            local r = f.FMRules.Create(seeded(9)); local V = r.Config.v2
            -- past its guide: past the other guide too, nothing given
            local S = r.New("single"); S.tut = V.tutSteps; S.coins = 77
            r.Convert(S, "multi"); eq(S.gm, "multi"); eq(S.tut, V.co.tutSteps); eq(r.TutOn(S), false); eq(S.coins, 77); eq(S.tools.axe, 0)
            r.Convert(S, "single"); eq(S.gm, "single"); eq(S.tut, V.tutSteps); eq(r.TutOn(S), false)
            -- in its guide: the same step of the shared night, with what a new room of two starts with
            local G = r.New("single"); G.tut = 3
            r.Convert(G, "multi"); eq(G.tut, 3); eq(G.tools.spear, V.toolUses); eq(G.had.pick, true); eq(G.builds.workshop, true); eq(r.TutOn(G), true)
            -- late in the single guide: the room of two's last step (the second table)
            local L = r.New("single"); L.tut = 8
            r.Convert(L, "multi"); eq(L.tut, 6); eq(r.TutOn(L), true)
            -- back alone: the steps the room of two skipped pass by themselves up to the second table
            r.Convert(L, "single"); eq(L.gm, "single"); eq(L.tut, 9); eq(r.TutOn(L), true)
            -- the same mode: untouched
            local rev = L.rev; r.Convert(L, "single"); eq(L.rev, rev)
            -- Restore converts too
            local M = r.Restore(r.New("multi"), "single"); eq(M.gm, "single")
        end)
        -- 2026-12-02: the numbers of the game come from the project's DataTables (FMRules, "balance tables"); FMServer
        -- hands them in as { [table] = { rows = { [row ID] = { [column] = value } } } }
        test("balance tables: a table's numbers replace the defaults, kind by kind, and the lines follow them", function()
            local T = {
                Recipes = { rows = { soup = { Price = 33, Star = 1, Clam = 3, Fish = 0 }, nodish = { Price = 1 } } },
                Stars = { rows = { ["2"] = { Rep = 20, Dish = "soup", Quality = 70, Sales = 50 } } },
                Gathering = { rows = { herb = { SpotTries = 4, BuildingTries = 3, Amount = 5 }, fish = { Amount = 2 }, carrot = { SpotTries = 9 } } },
                Tools = { rows = { axe = { Cost = 11, Uses = 6, UsesSmithy = 9 }, sawMid = { Cost = 99, Uses = 40, UsesSmithy = 60 } } },
                Buildings = { rows = { bench = { Rep = 1, Wood = 1, Stone = 1, Cost = 7, Max = 4 } } },
                Decor = { rows = { lantern = { Cost = 9, Rep = 2, Mood = 4 }, chime = { Cost = 31 } } },
                Peddler = { rows = { rice = { Cost = 5, Qty = 3 }, spice = { Cost = 26 } } },
                General = { rows = { shift = { Value = "90" }, waitBench = { Value = 12 }, tipCampfire = { Value = "0.2" }, rep1 = { Value = "20" }, repAt1 = { Value = 95 },
                    tableCost2 = { Value = 35 }, fastRep = { Value = 3 }, tableMax = { Value = 4 }, tip1 = { Value = "0.5" } } },
                Minigame = { rows = { ["spear.speed"] = { Value = "400" }, ["star.tapsSpeed"] = { Value = 0.6 }, ["herb.n"] = { Value = "many" } } } }
            local r = f.FMRules.Create(seeded(7), T); local C = r.Config; local V = C.v2
            eq(#r.TablesRead, 8); eq(#r.TableNotes, 2)   -- (Stars is no longer read, 2026-12-14)
            local noted = table.concat(r.TableNotes, " "); assert(noted:find("Recipes.nodish?", 1, true) and noted:find("Minigame.herb.n=many", 1, true), noted)
            -- the mini-games are the client's: their numbers only pass through
            eq(C.mini["spear.speed"], 400); eq(C.mini["star.tapsSpeed"], .6); eq(C.mini["herb.n"], nil)
            eq(V.recipes.soup.price, 33); eq(V.recipes.soup.needs.clam, 3); eq(V.recipes.soup.needs.fish, nil); eq(V.recipes.fish.price, 36)
            -- carrots have no spot of their own and get none from a table
            eq(V.nodeMax.herb, 4); eq(V.bmax.herb, 3); eq(C.gather.herb.n, 5); eq(C.gather.fish.max, 2); eq(V.nodeMax.carrot, nil)
            eq(C.tools.axe.cost, 11); eq(V.toolU.axe.n, 6); eq(V.toolU.axe.up, 9); eq(V.toolU.pick.n, 3)
            eq(V.bld.bench.cost, 7); eq(V.bld.bench.max, 4); eq(V.dec.lantern.mood, 4)
            -- a peddler-only decoration is sold at the price of the table Decor
            eq(V.ped.items.chime.cost, 31)
            eq(V.ped.rice.cost, 5); eq(V.ped.rice.qty, 3); eq(V.ped.items.spice.cost, 26); eq(V.ped.items.spice.rep, 100)
            eq(V.shift, 90); eq(V.tableCost[2], 35); eq(V.tableMax, 4); eq(C.tableMax, 4)
            eq(V.bld.bench.effect, "손님 대기 시간 +12초"); eq(V.bld.campfire.effect, "팁 +20%p"); eq(V.bld.smithy.effect, "새로 사는 도구를 더 오래 써요")
            -- the formulas use them
            eq(r.RepOf(96), 20); eq(r.RepOf(92), 28); eq(r.RepOf(10), -3)
            local S = r.New("multi"); eq(S.tools.axe, 6); eq(S.tools.spear, 3); eq(r.ShiftNow(S), 90); eq(r.ToolMax(S, "axe"), 6)
            near(r.TipRate(S, 95), .5); near(r.TipRate(S, 85), .6)
            eq(r.GatherAmount(S, "fish", 100, 3), 2)
            S.placed[#S.placed + 1] = { id = 900, type = "campfire", x = 9, y = 9 }; near(r.TipRate(S, 85), .8)
            S.placed[#S.placed + 1] = { id = 901, type = "smithy", x = 9, y = 9 }; eq(r.ToolMax(S, "axe"), 9); eq(r.ToolMax(S, "pick"), 5)
        end)
        test("balance tables: a value that is no number, out of range or out of order keeps the default and is noted; no table, no change", function()
            local r = f.FMRules.Create(seeded(7), {
                General = { rows = { shift = { Value = "abc" }, gap = { Value = 0 }, moodSame = { Value = 1.5 }, repAt2 = { Value = 99 }, nokey = { Value = 1 } } },
                Recipes = { rows = { soup = { Price = -1, Clam = "x" } } }, Stars = { rows = { ["3"] = { Dish = "pizza", Rep = "" } } }, Tools = "no table" })
            local V = r.Config.v2
            eq(V.shift, 75); eq(V.gap, 6.5); eq(V.moodSame, 3); eq(V.repAt[2], 80); eq(V.recipes.soup.price, 26); eq(V.recipes.soup.needs.clam, 2)
            eq(#r.TablesRead, 2); eq(#r.TableNotes, 7)   -- (Stars is no longer read, 2026-12-14)
            local d = f.FMRules.Create(seeded(7)); local D = d.Config.v2
            eq(#d.TablesRead, 0); eq(#d.TableNotes, 0); eq(d.Config.mini, nil)
            eq(D.bld.campfire.effect, "팁 +10%p"); eq(D.bld.bench.effect, "손님 대기 시간 +8초"); eq(D.bld.stage.effect, "서빙할 때마다 평점 +3")
            eq(D.bld.bigfire.effect, "영업 시간 +30초"); eq(D.bld.smithy.effect, "새로 사는 도구 내구도 3 → 5회")
            eq(D.bld.well.effect, "허브·당근·버섯 지점마다 하루 채집 +1번"); eq(D.bld.dryrack.effect, "마감 때 남은 접시를 하나당 10 G에 넘겨요")
            eq(D.ped.items.sturdy.note, "8번 쓸 수 있어요"); eq(D.ped.items.spice.note, "오늘 밤 팁 +5%p"); eq(D.ped.items.tea.note, "오늘 밤 손님 대기 시간 +10초")
            eq(D.ped.items.flyer.note, "오늘 밤 손님이 1초 더 자주 와요"); eq(D.ped.items.flantern.note, "오늘 밤 영업 시간 +10초"); eq(D.ped.items.invite.note, "오늘 밤 서빙마다 평점 +1")
            eq(d.RepOf(90), 34); eq(d.RepOf(89), 28); eq(d.RepOf(65), 12); eq(d.RepOf(64), 7); eq(d.RepOf(44), 1); eq(d.RepOf(24), -3)
        end)
        -- ---- 2026-12-24, the whole game's QA (output/studio/bugs/QA_2026-12-24_full_playthrough.md) ----
        local json = require("cjson")
        local function ints(t) for k, v in pairs(t) do if type(v) == "table" then ints(v) elseif type(v) == "number" and v == math.floor(v) then t[k] = math.floor(v) end end; return t end
        local function reload(r, S) S.gathering = nil; S.cooking = nil; return assert(r.Restore(ints(json.decode(json.encode(S))), S.gm)) end
        test("QA B01 B02: a guide cut short in the clams, over the pan or with the guest waiting goes on after 이어하기", function()
            local r = f.FMRules.Create(seeded(3)); local S = r.New("single")
            assert(r.Command(S, { action = "GatherStart", node = "clam" })); S = reload(r, S); run(r, S, 1)
            assert(r.Command(S, { action = "GatherStart", node = "clam" }), "the clams' one try is gone"); assert(r.Command(S, { action = "GatherDone", score = 10, hits = 1 }))
            assert(r.Command(S, { action = "Open" })); run(r, S, 12); eq(#S.guests, 1)
            S = reload(r, S); run(r, S, 15); eq(#S.guests, 1); eq(S.guests[1].state, "sit")
            for _ = 1, 4 do
                assert(r.Command(S, { action = "Cook", recipe = "soup" }), "no ingredients left"); S = reload(r, S); run(r, S, 15); eq(#S.guests, 1)
            end
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookDone", score = 80 }))
            assert(r.Command(S, { action = "Serve", guest = S.guests[1].id })); S = reload(r, S); eq(#S.plates, 1); run(r, S, 15)
            assert(r.Command(S, { action = "Serve", guest = S.guests[1].id })); assert(r.Command(S, { action = "Deliver", guest = S.guests[1].id }))
            S = reload(r, S); run(r, S, 1); assert(r.Command(S, { action = "Clean", table = 1 }), "the pay is gone"); eq(S.coins, r.Config.v2.guidePay)
        end)
        test("QA B08: a dish finished after the night has settled is thrown away with the others", function()
            local r, S = camp(); seat(r, S); assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "Close" })); run(r, S, 4)
            assert(S.settle); local n = S.settle.thrown; assert(r.Command(S, { action = "CookDone", score = 90 })); eq(#S.plates, 0); eq(S.settle.thrown, n + 1)
        end)
        test("QA B09: the oven's second portion leaves what another waiting order needs, and is made when there is enough", function()
            for _, herb in ipairs({ 4, 6 }) do
                local r, S = camp(); put(r, S, "oven"); for k in pairs(S.inv) do S.inv[k] = 0 end; S.inv.herb = herb; S.inv.fish = 2; S.inv.mush = 2; S.stageFix = 5; S.star = 5; S.open = true
                S.guests = { { id = 1, table = 1, dish = "fish", state = "sit", wait = 40, wait0 = 45, t = 0 }, { id = 2, table = 1, dish = "skewer", state = "sit", wait = 40, wait0 = 45, t = 0 } }
                local ok, _, x = r.Command(S, { action = "Cook", recipe = "fish" }); assert(ok); eq(x.portions, herb == 6 and 2 or 1); eq(r.CanMake(S, "skewer"), true)
            end
        end)
        test("QA B10: a decoration of the peddler is counted when it is put down, up to the day's quantity", function()
            local r, S, V = camp(); local id
            for d = 2, 60, 2 do S.day = d; for _, o in ipairs(r.PedList(S)) do if o.dec then id = o.key end end; if id then break end end
            local q = V.ped.items[id].qty; local x, y = spot(r, S, id)
            for _ = 1, q do assert(r.Command(S, { action = "Place", type = id, x = x, y = y })) end
            for _, o in ipairs(r.PedList(S)) do if o.key == id then eq(o.left, 0) end end
            eq(r.Command(S, { action = "Place", type = id, x = x, y = y }), false)
        end)
        test("balance 2026-12-24: a special plate pays for its second set of ingredients, the steps rise, the lighthouse keeps the rating when a guest leaves", function()
            local r, S, V = camp()
            for q = 1, 100 do assert(r.RepOf(q) >= r.RepOf(q - 1) and r.TipRate(S, q) >= r.TipRate(S, q - 1), "a better plate brings less at " .. q) end
            assert(r.RepOf(80) >= 2 * r.RepOf(V.cookMax) and r.TipRate(S, 80) >= 2 * r.TipRate(S, V.cookMax), "80 marks of a special plate: at least two plain ones")
            for i = 2, #V.nbOrder do local a, b = V.nb[V.nbOrder[i - 1]], V.nb[V.nbOrder[i]]; assert(b.rep > a.rep and b.cost > a.cost, V.nbOrder[i]) end
            put(r, S, "lighthouse"); local g = seat(r, S); local rep = S.rep; g.wait = .05; r.Tick(S, .1); eq(S.rep, rep); eq(S.say, "손님이 기다리다 돌아갔어요")
        end)
        test("QA B06: an ending stays to be shown until it was seen", function()
            local r, S, V = camp(); S.coins = 999999; S.rep = 20000; S.repBest = 20000; S.ended = false; S.ext = nil
            for i, id in ipairs(V.nbOrder) do
                assert(r.Command(S, { action = "Party", zone = id })); eq(S.show, i == 1 and "mallow" or (i == #V.nbOrder and "fin" or nil))
                if S.show then S = reload(r, S); eq(r.Command(S, { action = "EndSeen", which = "other" }), false); assert(r.Command(S, { action = "EndSeen", which = S.show })); eq(S.show, nil) end
            end
        end)
        test("QA B16: the cheats for the next day and for the spots fill the spots and the gathering buildings to their own size", function()
            for _, op in ipairs({ "day", "refill" }) do
                local r, S = camp(); local p = put(r, S, "garden"); p.stock = 0; for k in pairs(S.nodes) do S.nodes[k] = 0 end
                assert(r.Command(S, { action = "Cheat", op = op })); eq(p.stock, r.SpotMax(S, "carrot", true)); eq(S.nodes.fish, r.SpotMax(S, "fish"))
            end
        end)
        test("the peak: once a night every free table is taken at once by one party, never in the guide", function()
            local r, S, V = camp(); S.inv.clam = 60; for i = 2, 4 do S.tables[i] = { x = .3 + i * .08, y = .7 } end
            assert(r.Command(S, { action = "Open" })); S.lastSpawn = 1e9
            run(r, S, V.shift * V.peak.at - 1); eq(#S.guests, 0); run(r, S, 2); eq(#S.guests, 4); eq(S.peak, 2)
            for _, g in ipairs(S.guests) do eq(g.party, S.day); eq(g.wait0, r.WaitNow(S) + V.peak.wait) end
            S.lastSpawn = 1e9; run(r, S, V.peak.len + 1); eq(S.peak, 3)
            -- no seat free: the party waits for the first one; the next night has its own
            r, S, V = camp(); S.inv.clam = 60; S.tables[1].dirty = 5; assert(r.Command(S, { action = "Open" })); run(r, S, 40); eq(S.peak, 1); eq(#S.guests, 0)
            S.tables[1].dirty = nil; run(r, S, .3); eq(S.peak, 2); eq(#S.guests, 1)
            S.open = false; S.guests = {}; S.settle = nil; assert(r.Command(S, { action = "Open" })); eq(S.peak, nil)
            r, S, V = camp(); S.tut = 2; S.inv.clam = 60; S.open = true; S.left = 1; run(r, S, 20); eq(S.peak, nil)
        end)
        test("attendance: the seven presents; coins follow the camp's stage", function()
            local r, S = camp(); eq(#r.Config.attend, 7); S.star = 3; local c = S.coins; assert(r.Attend(S, 1):find("120 G")); eq(S.coins, c + 120)
            S.inv.fish = 0; r.Attend(S, 4); eq(S.inv.fish, 3); eq(r.Attend(S, 8), nil)
        end)
        test("the neighbours' work by day: each brings its own things, three times a day at most, the spots are left alone", function()
            local r, S, V = camp(); for _, id in ipairs(V.nbOrder) do local h = V.nb[id].house[1]; S.nb[id] = { x = h[1], y = h[2], day = 1 }; assert(V.nb[id].help.text and V.nb[id].help.when) end
            local b = {}; for k, n in pairs(S.inv) do b[k] = n end; local st = S.nodes.clam
            run(r, S, 2); eq(next(S.job), nil); run(r, S, 12); assert(S.job.south and S.job.south.w > 1, "the otter did not set out")
            run(r, S, 240); eq(S.inv.clam, b.clam + 3); eq(S.inv.carrot, b.carrot + 3); eq(S.inv.herb, b.herb + 3); eq(S.inv.wood, b.wood + 2); eq(S.inv.stone, b.stone + 1); eq(S.nodes.clam, st)
            for _, id in ipairs({ "south", "swest", "nwest", "deep" }) do eq(S.helped[id], 3); eq(S.job[id], nil) end
            eq(S.helped.west, nil); eq(r.View(S).calm, V.help.cape.calm)
        end)
        test("the neighbours' work at night: a second order is cooked, a cold plate is served, an old table is cleared; nothing is lost", function()
            local r, S, V = camp(); for _, id in ipairs({ "west", "spring", "north", "cape" }) do local h = V.nb[id].house[1]; S.nb[id] = { x = h[1], y = h[2], day = 1 } end
            S.day = 3; S.left = 500; S.open = true; S.lastSpawn = 1e9; S.peak = 3; for k in pairs(S.inv) do S.inv[k] = 0 end; S.inv.clam = 9
            for i = 1, 3 do S.tables[i] = { x = .3 + i * .08, y = .7 } end
            local function guest(i, wait) return { id = i, table = i, dish = "soup", state = "sit", wait = wait, wait0 = 200, t = 0, type = "otter" } end
            S.guests = { guest(1, 100) }; run(r, S, 8); eq(S.job.west, nil); assert(S.job.cape, "no light")
            local need = V.recipes.soup.needs.clam; S.guests[2] = guest(2, 150); run(r, S, 1); eq(S.job.west.dish, "soup"); eq(S.inv.clam, 9 - need)
            local w = S.guests[1].wait; r.Tick(S, 1); assert(math.abs(w - S.guests[1].wait - V.help.cape.calm) < 1e-6, "patience")
            run(r, S, 16); eq(S.helped.west, 1); run(r, S, 25); eq(S.helped.north, 1); eq(#S.plates, 0); assert(S.served.soup == 1)
            local coins = S.coins; run(r, S, 30); assert(S.helped.spring >= 1 and S.coins > coins, "not cleared")
            -- cut short: the ingredients and the plate come back
            S.guests = { guest(1, 100), guest(2, 150) }; S.plates = {}; S.job = {}; S.jobAt = {}; S.helped = {}; S.inv.clam = 9; for _, t in ipairs(S.tables) do t.dirty = nil end
            run(r, S, 4); assert(S.job.west and S.inv.clam < 9); local q = r.Restore(S, "single"); eq(q.inv.clam, 9); eq(q.job, nil)
            S = q; S.open = true; S.lastSpawn = 1e9; S.peak = 3; S.left = 500; S.guests = { guest(1, 100) }; S.plates = { { dish = "soup", q = 55 } }; S.jobAt = {}; S.helped = {}
            for _ = 1, 400 do r.Tick(S, .1); if S.job.north and S.job.north.got then break end end
            assert(S.job.north.got and S.guests[1].coming); S.nb.north = nil; r.Tick(S, .1); eq(#S.plates, 1); eq(S.guests[1].coming, false)
        end)
        test("the garland's charms: 24 different ones, the rare ones on their days, another order next time; the presents at 8, 16 and 24", function()
            local r, S = camp(); local O = r.Config.orn; local a, b = r.OrnList(77, 0), r.OrnList(77, 1); eq(#a, 48); assert(a ~= b and a ~= r.OrnList(78, 0))
            local seen, rare = {}, {}; for _, d in ipairs(O.rare) do rare[d] = true end
            for i = 1, 24 do local n = tonumber(a:sub(i * 2 - 1, i * 2)); assert(n >= 1 and n <= 24 and not seen[n]); seen[n] = true; eq(n > O.common, rare[i] == true) end
            eq(r.SetOrn(S, 5, 77), true); eq(S.orn.n, 5); eq(r.SetOrn(S, 5, 77), false); r.SetOrn(S, 24, 77); eq(S.orn.n, 24); r.SetOrn(S, 25, 77); eq(S.orn.n, 1); eq(S.orn.l, b)
            local c = S.coins; r.Attend(S, 1, 7); local d = S.coins - c; c = S.coins; r.Attend(S, 1, 24); assert(S.coins - c >= d)
        end)
        return report
    end
    return api
end
