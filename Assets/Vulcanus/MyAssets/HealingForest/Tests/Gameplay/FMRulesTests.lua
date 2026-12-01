-- Isolated tests of the fixed-map rules (FMRules.lua). Run: bash output/tools/luarun/run_fm_tests.sh
---@class FMRulesTests: MetaTables
---@type FMRulesTests: MetaTables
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
        -- A small repeatable generator so runs do not depend on math.random.
        local function seeded(seed) local v = seed; return function() v = (v * 1103515245 + 12345) % 2147483648; return v / 2147483648 end end
        -- these tests are of the fixed-map rules, which no mode of the game plays since 2026-11-29: a "quick" camp
        local function new(seed) local r = f.FMRules.Create(seeded(seed or 7)); return r, r.New("quick") end
        -- the same camp with the first-run guide already finished (guests lose patience again)
        local function played(seed) local r, S = new(seed); S.tut = r.Config.tutSteps; return r, S end
        local function run(r, S, seconds) local t = 0; while t < seconds do r.Tick(S, .1); t = t + .1 end end

        test("a new camp starts on day 1 with one table, full spots, no tools and no money", function()
            local r, S = new()
            eq(S.day, 1); eq(S.coins, 0); eq(S.star, 1); eq(S.nodes.fish, 3); eq(S.nodes.clam, 2); eq(S.tools.spear, 0); eq(#S.plates, 0)
            eq(r.TableCount(S), 1); eq(r.TableCap(S), 2); eq(r.FreeTables(S), 1); eq(S.tut, 0); eq(r.TutOn(S), true)
            eq(r.Peddler(S), false); eq(r.CanCook(S), false); eq(r.CanClaim(S), false)
        end)
        test("clams are gathered bare-handed by catches and the spot refills one use every 40 seconds", function()
            local r, S = played()
            local ok, say = r.Command(S, { action = "Gather", node = "clam", score = 90, hits = 2 }); assert(ok); eq(S.inv.clam, 2); eq(S.nodes.clam, 1)
            eq(say, "조개 +2 · 솜씨 90 · 풍작!")
            assert(r.Command(S, { action = "Gather", node = "clam", score = 10, hits = 0 })); eq(S.inv.clam, 3); eq(S.nodes.clam, 0)
            ok = r.Command(S, { action = "Gather", node = "clam", score = 90, hits = 3 }); eq(ok, false); eq(S.inv.clam, 3)
            run(r, S, 39); eq(S.nodes.clam, 0); run(r, S, 2); eq(S.nodes.clam, 1); run(r, S, 41); eq(S.nodes.clam, 2); run(r, S, 60); eq(S.nodes.clam, 2)
        end)
        test("herb gives two, three on a mark of 85 and one under 40; a partner adds one", function()
            local r, S = played()
            assert(r.Command(S, { action = "Gather", node = "herb", score = 60 })); eq(S.inv.herb, 2)
            assert(r.Command(S, { action = "Gather", node = "herb", score = 85 })); eq(S.inv.herb, 5)
            assert(r.Command(S, { action = "Gather", node = "herb", score = 39, duo = true })); eq(S.inv.herb, 7)
        end)
        test("fish needs a spear: it is bought, wears one notch a use, breaks, and the upgrade gives five uses and one more fish", function()
            local r, S = played()
            eq(r.Command(S, { action = "Gather", node = "fish", score = 90, hits = 3 }), false)
            eq(r.Command(S, { action = "BuyTool", tool = "spear" }), false)
            S.coins = 100
            assert(r.Command(S, { action = "BuyTool", tool = "spear" })); eq(S.coins, 80); eq(S.tools.spear, 3); eq(S.had.spear, true)
            eq(r.Command(S, { action = "BuyTool", tool = "spear" }), false)
            local ok, _, extra = r.Command(S, { action = "Gather", node = "fish", score = 90, hits = 5 }); assert(ok); eq(S.inv.fish, 3); eq(S.tools.spear, 2); eq(extra.broke, nil)
            assert(r.Command(S, { action = "Gather", node = "fish", score = 90, hits = 1 }))
            ok, _, extra = r.Command(S, { action = "Gather", node = "fish", score = 90, hits = 1 }); assert(ok); eq(S.tools.spear, 0); assert(extra.broke)
            eq(S.nodes.fish, 0)
            -- upgrade needs the workshop
            eq(r.Command(S, { action = "UpTool", tool = "spear" }), false)
            S.builds.workshop = true
            assert(r.Command(S, { action = "UpTool", tool = "spear" })); eq(S.coins, 40); eq(S.tools.spear, 0)
            assert(r.Command(S, { action = "BuyTool", tool = "spear" })); eq(S.tools.spear, 5); eq(S.coins, 20)
            S.nodes.fish = 1
            assert(r.Command(S, { action = "Gather", node = "fish", score = 90, hits = 2 })); eq(S.inv.fish, 5 + 3)
        end)
        test("cooking needs an open shift, uses the ingredients at the start and plates at the end (two plates with a partner)", function()
            local r, S = played()
            S.inv.clam = 3
            eq(r.Command(S, { action = "Cook", recipe = "soup" }), false)
            assert(r.Command(S, { action = "Open" })); eq(S.left, 60)
            eq(r.Command(S, { action = "Cook", recipe = "rice" }), false)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); eq(S.inv.clam, 2); eq(#S.plates, 0)
            eq(r.Command(S, { action = "Cook", recipe = "soup" }), false)
            assert(r.Command(S, { action = "CookDone", score = 95 })); eq(#S.plates, 1); eq(S.plates[1].q, 95)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookDone", score = 70, duo = true })); eq(#S.plates, 2)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookQuit" })); eq(#S.plates, 2); eq(S.inv.clam, 0)
        end)
        test("serving raises the rating at once; the money waits on the dirty table until it is cleared, and nobody sits there before", function()
            local r, S = played()
            S.inv.clam = 2; assert(r.Command(S, { action = "Open" }))
            run(r, S, 6); eq(#S.guests, 1); local g = S.guests[1]; eq(g.dish, "soup"); eq(g.state, "sit"); eq(r.FreeTables(S), 0)
            local ok, say = r.Command(S, { action = "Serve", guest = g.id }); eq(ok, false); eq(say, "조개 수프 접시가 없어요 · 조리대에서 만들어요")
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookDone", score = 95 }))
            assert(r.Command(S, { action = "Serve", guest = g.id })); eq(#S.plates, 0); eq(g.coming, true)
            ok, say = r.Command(S, { action = "Deliver", guest = g.id }); assert(ok)
            eq(S.coins, 0); eq(S.shift, 0); eq(S.rep, 14); eq(S.served.soup, 1); eq(g.state, "eat")
            eq(say, "조개 수프 서빙 · 평점 +14 · 빠른 서빙 +2 · 다 먹으면 자리를 치워요")
            eq(r.Command(S, { action = "Clean", table = 1 }), false)
            run(r, S, 4); eq(#S.guests, 0); eq(S.tables[1].dirty.pay, 35); eq(r.FreeTables(S), 0); eq(r.DirtyTables(S), 1)
            run(r, S, 15); eq(#S.guests, 0)
            ok, say = r.Command(S, { action = "Clean", table = 1 }); assert(ok); eq(say, "자리 정리 · +35 G")
            eq(S.coins, 35); eq(S.shift, 35); eq(S.best, 35); eq(S.tables[1].dirty, nil); eq(r.FreeTables(S), 1)
            eq(r.Command(S, { action = "Clean", table = 1 }), false)
            run(r, S, 1); eq(#S.guests, 1)
        end)
        test("a waiter who never arrives gives the plate back, and after the guide a guest who waits 45 seconds leaves", function()
            local r, S = played()
            S.inv.clam = 2; assert(r.Command(S, { action = "Open" })); run(r, S, 6); local g = S.guests[1]
            S.plates[1] = { dish = g.dish, q = 50 }
            assert(r.Command(S, { action = "Serve", guest = g.id })); run(r, S, 21); eq(g.coming, false); eq(#S.plates, 1)
            run(r, S, 46); assert(S.guests[1] == nil or S.guests[1].id ~= g.id); eq(r.DirtyTables(S), 0)
        end)
        test("while the first-run guide is running a seated guest keeps all of its patience", function()
            local r, S = new(); S.tut = 1; S.inv.clam = 1 -- the guide's "open" step
            assert(r.Command(S, { action = "Open" })); run(r, S, 6); local g = S.guests[1]; eq(g.state, "sit")
            run(r, S, 50); eq(g.wait, 45); eq(g.state, "sit")
            S.tut = r.Config.tutSteps; run(r, S, 5); assert(g.wait < 41)
        end)
        test("the guide is followed one step at a time: only its own action runs, the clock stands still, each spot is gathered once", function()
            local r, S = new(); local C = r.Config
            local function cmd(a, t) t = t or {}; t.action = a; return r.Command(S, t) end
            eq(C.tutSteps, 11); eq(C.guidePay, 100)
            -- step 1: only the clam spot
            local ok, say = cmd("Gather", { node = "herb", score = 90 }); eq(ok, false); eq(say, C.guideSay)
            eq(cmd("Open"), false); eq(cmd("Fix"), false)
            eq(r.GuidePass(S, "gather", "clam"), true); eq(r.GuidePass(S, "gather", "herb"), false); eq(r.GuidePass(S, "workshop"), false)
            assert(cmd("Gather", { node = "clam", score = 20, hits = 0 })); eq(S.inv.clam, 1); eq(S.tut, 1)
            eq(cmd("Gather", { node = "clam", score = 90, hits = 3 }), false) -- once only
            -- step 2 open, step 3 cook
            eq(cmd("Cook", { recipe = "soup" }), false)
            assert(cmd("Open")); eq(S.tut, 2)
            assert(cmd("Cook", { recipe = "soup" })); assert(cmd("CookDone", { score = 20 })); eq(S.tut, 3)
            run(r, S, 90); eq(S.left, 60); eq(S.closing, false); eq(#S.guests, 1); local g = S.guests[1]; eq(g.wait, 45)
            -- step 4 serve: the poor dish still pays the guide's fixed sum, which is not counted as the day's sales
            assert(cmd("Serve", { guest = g.id })); assert(cmd("Deliver", { guest = g.id })); eq(S.tut, 4); eq(S.rep, 0)
            eq(cmd("Close"), false)
            run(r, S, 4); eq(S.tables[1].dirty.pay, 100); eq(S.tables[1].dirty.sale, 28)
            assert(cmd("Clean", { table = 1 })); eq(S.coins, 100); eq(S.gcoins, 100); eq(S.shift, 28); eq(S.best, 28); eq(S.tut, 5)
            -- no more guests come; step 6 closes the shift by hand
            run(r, S, 40); eq(#S.guests, 0); eq(S.guestsToday, 1)
            eq(cmd("Gather", { node = "fish", score = 90, hits = 3 }), false)
            assert(cmd("Close")); eq(S.tut, 6); r.Tick(S, .1); assert(S.settle); eq(S.open, false)
            assert(cmd("NextDay")); eq(S.day, 2)
            eq(cmd("Open"), false)
            -- steps 7 and 8: the spear, then one catch
            eq(cmd("BuyTool", { tool = "axe" }), false)
            assert(cmd("BuyTool", { tool = "spear" })); eq(S.tut, 7)
            assert(cmd("Gather", { node = "fish", score = 20, hits = 0 })); eq(S.inv.fish, 1); eq(S.tut, 8)
            -- step 9: one try at the wood and one at the stone give what the workshop needs
            assert(cmd("BuyTool", { tool = "axe" })); assert(cmd("BuyTool", { tool = "pick" })); eq(S.coins, 30)
            assert(cmd("Gather", { node = "wood", score = 20 })); eq(S.inv.wood, 3); eq(cmd("Gather", { node = "wood", score = 90 }), false)
            assert(cmd("Gather", { node = "stone", score = 20 })); eq(S.inv.stone, 2); eq(S.tut, 9)
            assert(cmd("Fix")); eq(S.tut, 10); eq(r.TutOn(S), true)
            assert(cmd("BuyTable", { x = .615, y = .64 })); eq(S.tut, 11); eq(r.TutOn(S), false); eq(S.coins, 0)
            eq(S.say, "가이드 끝! 이제 별 다섯 캠핑장을 만들어 보세요")
            -- after the guide everything is free again and the clock runs
            S.inv.clam = 5; assert(cmd("Open")); run(r, S, 10); assert(S.left < 51)
        end)
        test("skipping the guide takes back its gold, turns a waiting guide payment into the plain price and starts the clock", function()
            local r, S = new()
            local function cmd(a, t) t = t or {}; t.action = a; return r.Command(S, t) end
            assert(cmd("Gather", { node = "clam", score = 60, hits = 1 })); assert(cmd("Open"))
            assert(cmd("Cook", { recipe = "soup" })); assert(cmd("CookDone", { score = 95 }))
            run(r, S, 6); local g = S.guests[1]; assert(cmd("Serve", { guest = g.id })); assert(cmd("Deliver", { guest = g.id }))
            run(r, S, 4); eq(S.tables[1].dirty.pay, 100)
            local ok, say, extra = cmd("SkipGuide"); assert(ok); eq(extra.lost, 0); eq(S.tables[1].dirty.pay, 35); eq(r.TutOn(S), false)
            assert(cmd("Clean", { table = 1 })); eq(S.coins, 35); eq(S.gcoins, 0)
            S.inv.clam = 3; local left = S.left; run(r, S, 5); assert(S.left < left - 4)
            eq(cmd("SkipGuide"), false)
            -- gold already collected is taken back; what it bought stays
            r, S = new()
            S.tut = 6; S.coins = 100; S.gcoins = 100
            assert(cmd("BuyTool", { tool = "spear" })); eq(S.coins, 80)
            ok, say, extra = cmd("SkipGuide"); assert(ok); eq(extra.lost, 80); eq(S.coins, 0); eq(S.tools.spear, 3)
            eq(say, "가이드를 건너뛰었어요 · 가이드에서 받은 80 G는 사라졌어요")
        end)
        test("a try is spent when its panel opens, spots have a daily limit and keep their stock overnight, and plates are thrown away", function()
            local r, S = played(); local C = r.Config
            local function cmd(a, t) t = t or {}; t.action = a; return r.Command(S, t) end
            -- the try is spent at the start; quitting gives nothing back
            assert(cmd("GatherStart", { node = "herb" })); eq(S.nodes.herb, 2); eq(S.used.herb, 1); eq(S.inv.herb, 0)
            assert(cmd("GatherQuit")); eq(S.nodes.herb, 2); eq(S.inv.herb, 0); eq(cmd("GatherDone", { score = 90 }), false)
            assert(cmd("GatherStart", { node = "herb" })); assert(cmd("GatherDone", { score = 90 })); eq(S.inv.herb, 3); eq(S.nodes.herb, 1)
            -- the daily limit is the full stock and two more
            eq(C.dayUses.herb, 5); eq(r.UsesLeft(S, "herb"), 3)
            S.nodes.herb = 3; for _ = 1, 3 do assert(cmd("Gather", { node = "herb", score = 60 })) end
            S.nodes.herb = 3; local ok, say = cmd("Gather", { node = "herb", score = 60 }); eq(ok, false)
            eq(say, "오늘은 여기서 더 모을 수 없어요 · 내일 다시 와요")
            -- a facility is paid for when its panel opens
            S.builds.workshop = true; S.inv.wood = 4; S.inv.stone = 4; S.coins = 60
            assert(cmd("BuildStart", { id = "garden" })); eq(S.coins, 30); eq(S.inv.wood, 2); eq(S.builds.garden, nil)
            assert(cmd("BuildQuit")); eq(S.coins, 30); eq(S.builds.garden, nil)
            assert(cmd("BuildStart", { id = "garden" })); assert(cmd("Build", { score = 90 })); eq(S.coins, 10); eq(S.builds.garden, true); eq(S.inv.wood, 0)
            -- plates left at the settlement are thrown away
            S.nodes.clam = 0; S.regen.clam = 20; S.plates[1] = { dish = "soup", q = 90 }; S.plates[2] = { dish = "soup", q = 90 }
            assert(cmd("Open")); S.left = .05; run(r, S, 30)
            assert(S.settle); eq(S.settle.thrown, 2); eq(#S.plates, 0)
            -- the night keeps stock and regrowth and gives the day's uses back
            local clam, regen = S.nodes.clam, S.regen.clam
            assert(cmd("NextDay")); eq(S.nodes.clam, clam); eq(S.regen.clam, regen); eq(r.UsesLeft(S, "herb"), 5)
            -- the peddler sells six sacks of rice a visit
            eq(r.Peddler(S), true); S.coins = 100
            for _ = 1, 6 do assert(cmd("BuyRice")) end
            ok, say = cmd("BuyRice"); eq(ok, false); eq(say, "오늘 팔 쌀은 다 팔렸어요"); eq(S.inv.rice, 6); eq(S.coins, 52)
        end)
        test("a poor dish lowers the rating, a late one a little more, and a guest who gives up waiting costs ten", function()
            local r, S = played()
            local function cmd(a, t) t = t or {}; t.action = a; return r.Command(S, t) end
            eq(r.RepOf(95), 12); eq(r.RepOf(60), 7); eq(r.RepOf(45), -2); eq(r.RepOf(30), -5); eq(r.RepOf(10), -8)
            S.rep = 30; S.inv.clam = 5; assert(cmd("Open")); run(r, S, 6); local g = S.guests[1]
            S.plates[1] = { dish = g.dish, q = 30 }
            assert(cmd("Serve", { guest = g.id })); local ok, say = cmd("Deliver", { guest = g.id }); assert(ok); eq(S.rep, 27)
            eq(say, "조개 수프 서빙 · 평점 -3 · 빠른 서빙 +2 · 손님이 실망했어요 · 다 먹으면 자리를 치워요")
            run(r, S, 4); assert(cmd("Clean", { table = 1 })); run(r, S, 8); g = S.guests[1]; eq(g.state, "sit")
            g.wait = 5; S.plates[1] = { dish = g.dish, q = 95 }
            assert(cmd("Serve", { guest = g.id })); ok, say = cmd("Deliver", { guest = g.id }); assert(ok); eq(S.rep, 37)
            eq(say, "조개 수프 서빙 · 평점 +10 · 늦은 서빙 -2 · 다 먹으면 자리를 치워요")
            run(r, S, 4); assert(cmd("Clean", { table = 1 })); run(r, S, 8); g = S.guests[1]; eq(g.state, "sit")
            g.wait = .05; run(r, S, 1); eq(S.rep, 27); eq(S.say, "손님이 기다리다 돌아갔어요 · 평점 -10")
        end)
        test("the shift closes itself after 60 seconds and settles only when the guests are gone and every table is cleared", function()
            local r, S = played()
            S.nodes.herb = 0; S.plates[1] = { dish = "soup", q = 70 }; S.inv.clam = 1
            assert(r.Command(S, { action = "Open" })); eq(r.Command(S, { action = "Open" }), false)
            run(r, S, 6); local g = S.guests[1]
            assert(r.Command(S, { action = "Serve", guest = g.id })); assert(r.Command(S, { action = "Deliver", guest = g.id }))
            run(r, S, 56); eq(S.closing, true); eq(S.open, true)
            for _, x in ipairs(S.guests) do assert(x.wait <= 22) end
            run(r, S, 30); eq(#S.guests, 0); eq(S.open, true); eq(S.settle, nil); eq(r.DirtyTables(S), 1)
            assert(r.Command(S, { action = "Clean", table = 1 })); run(r, S, 1)
            eq(S.open, false); eq(S.closing, false); assert(S.settle); eq(S.settle.day, 1); eq(S.settle.shift, 29)
            eq(r.Command(S, { action = "Open" }), false)
            -- the herb spot was empty at the start and grew back twice in these 93 seconds; the night does not refill it
            local ok, say = r.Command(S, { action = "NextDay" }); assert(ok); eq(S.day, 2); eq(S.settle, nil); eq(S.nodes.herb, 2); eq(S.nodes.carrot, 2)
            eq(say, "2일차 아침이에요 · 행상이 왔어요"); eq(r.Peddler(S), true)
            S.coins = 2; eq(r.Command(S, { action = "BuyRice" }), false); S.coins = 10
            assert(r.Command(S, { action = "BuyRice" })); eq(S.inv.rice, 1); eq(S.coins, 2)
        end)
        test("guests order only what the ingredients (or a spare plate) can make, up to the rating, mostly the newest dish", function()
            local r, S = new(3)
            local function orders(n) local c = {}; for _ = 1, n do S.guests = {}; S.lastSpawn = -99; S.open = true; S.closing = false; S.left = 60; r.Tick(S, .01); local d = S.guests[1].dish; c[d] = (c[d] or 0) + 1 end; return c end
            S.inv.clam = 1; local c = orders(200); eq(c.soup, 200)
            S.inv.fish = 1; S.inv.herb = 1; c = orders(300); assert(c.fish > 100 and c.soup > 100)
            S.day = 2; c = orders(300); assert(c.fish > 200 and c.soup < 100 and c.soup > 20)
            S.inv.clam = 0; c = orders(100); eq(c.fish, 100)
            S.star = 3; S.inv.carrot = 1; c = orders(300); assert(c.carrot > 150 and c.fish > 20); eq(c.skewer, nil)
            S.inv.herb = 0; S.inv.fish = 0; S.inv.carrot = 0; S.plates[1] = { dish = "soup", q = 80 }; c = orders(50); eq(c.soup, 50)
            S.plates = {}; eq(#r.Menu(S), 0)
            S.inv.mush = 4; S.inv.herb = 1; eq(r.Menu(S)[1], "skewer"); S.star = 2; eq(#r.Menu(S), 0)
        end)
        test("a waiting order sets its ingredients aside; with nothing left no guest comes and the shift closes itself", function()
            local r, S = played()
            local function cmd(a, t) t = t or {}; t.action = a; return r.Command(S, t) end
            S.tables[2] = { x = .615, y = .64 }; S.inv.clam = 1
            assert(cmd("Open")); run(r, S, 3); eq(#S.guests, 1); eq(S.guests[1].dish, "soup")
            -- the one clam belongs to that order: the menu is empty, the second table stays free, the shift is closing
            eq(#r.Menu(S), 0); eq(S.closing, true); eq(S.say, "재료가 다 떨어져 손님이 오지 않아요 · 영업을 마감해요")
            run(r, S, 10); eq(#S.guests, 1); eq(S.guestsToday, 1); local g = S.guests[1]; assert(g.wait > 30) -- patience is not cut to 22
            assert(cmd("Cook", { recipe = "soup" })); assert(cmd("CookDone", { score = 80 }))
            assert(cmd("Serve", { guest = g.id })); assert(cmd("Deliver", { guest = g.id })); run(r, S, 4)
            assert(cmd("Clean", { table = g.table })); r.Tick(S, .1); assert(S.settle); eq(S.open, false); eq(S.settle.guests, 1)
            assert(cmd("NextDay"))
            -- opening with nothing to cook settles the day at once, so the next morning still comes
            local ok, say = cmd("Open"); assert(ok); eq(say, "재료가 없어 손님이 오지 않아요 · 영업을 바로 마감해요")
            r.Tick(S, .1); assert(S.settle); eq(S.settle.guests, 0); eq(S.open, false); assert(cmd("NextDay")); eq(S.day, 3)
            -- an open gathering panel holds the closing back until it ends
            assert(cmd("GatherStart", { node = "clam" })); S.open = true; S.left = 60; S.lastSpawn = S.now
            run(r, S, 2); eq(S.closing, false)
            assert(cmd("GatherDone", { score = 60, hits = 1 })); run(r, S, 1); eq(S.closing, false); eq(#S.guests, 0)
            run(r, S, 7); eq(#S.guests, 1); eq(S.closing, true)
        end)
        test("tables are bought at the mended workshop, capped by the rating, snapped to the grid and kept apart", function()
            local r, S = played()
            S.coins = 500
            eq(r.CanBuyTable(S), false); eq(r.Command(S, { action = "BuyTable", x = .615, y = .64 }), false)
            S.builds.workshop = true; eq(r.CanBuyTable(S), true)
            -- the same cell and the next cell in the row are too close
            local ok, say = r.Command(S, { action = "BuyTable", x = .49, y = .63 }); eq(ok, false); eq(say, "다른 테이블과 너무 가까워요")
            eq(r.Command(S, { action = "BuyTable", x = .55, y = .64 }), false); eq(S.coins, 500)
            ok, say = r.Command(S, { action = "BuyTable", x = .62, y = .66 }); assert(ok); eq(say, "테이블을 놓았어요 · -30 G")
            eq(S.coins, 470); eq(#S.tables, 2); assert(math.abs(S.tables[2].x - .615) < 1e-9 and math.abs(S.tables[2].y - .64) < 1e-9)
            -- star 1 allows two tables
            eq(r.CanBuyTable(S), false); eq(r.Command(S, { action = "BuyTable", x = .355, y = .64 }), false)
            S.star = 2; eq(r.TableCap(S), 3); assert(r.Command(S, { action = "BuyTable", x = .355, y = .64 })); eq(S.coins, 410)
            S.star = 5; eq(r.TableCap(S), 5)
            assert(r.Command(S, { action = "BuyTable", x = .745, y = .64 })); eq(S.coins, 310)
            -- right behind another table is refused, a cell off to the side one row down is fine
            eq(r.Command(S, { action = "BuyTable", x = .485, y = .74 }), false)
            assert(r.Command(S, { action = "BuyTable", x = .42, y = .74 })); eq(S.coins, 160); eq(#S.tables, 5)
            eq(r.CanBuyTable(S), false)
            -- moving: not onto another table, not while open, not while dirty
            eq(r.Command(S, { action = "MoveTable", table = 5, x = .615, y = .64 }), false)
            assert(r.Command(S, { action = "MoveTable", table = 5, x = .55, y = .54 })); assert(math.abs(S.tables[5].y - .54) < 1e-9)
            assert(r.Command(S, { action = "MoveTable", table = 5, x = .55, y = .54 }))
            S.tables[5].dirty = { pay = 1, dish = "soup" }; eq(r.Command(S, { action = "MoveTable", table = 5, x = .42, y = .74 }), false)
            S.tables[5].dirty = nil; S.open = true
            eq(r.Command(S, { action = "MoveTable", table = 5, x = .42, y = .74 }), false); eq(r.CanBuyTable(S), false)
        end)
        test("the workshop is fixed with 3 wood and 2 stone; a facility is paid for when its panel ends and a sturdy job returns 10 G", function()
            local r, S = played()
            eq(r.Command(S, { action = "Fix" }), false)
            S.inv.wood = 5; S.inv.stone = 4; S.coins = 60
            eq(r.CanBuild(S, "garden"), false)
            assert(r.Command(S, { action = "Fix" })); eq(S.inv.wood, 2); eq(S.inv.stone, 2); eq(S.builds.workshop, true)
            eq(r.CanBuild(S, "garden"), true); eq(r.CanBuild(S, "tent"), false); eq(r.NodeOpen(S, "carrot"), false)
            S.nodes.carrot = 0
            local ok, say = r.Command(S, { action = "Build", id = "garden", score = 90 }); assert(ok); eq(S.coins, 40); eq(S.inv.wood, 0); eq(S.inv.stone, 0)
            eq(say, "텃밭 완성! 당근 채집이 열려요 · 튼튼하게 지어 10 G 절약"); eq(S.nodes.carrot, 2); eq(r.NodeOpen(S, "carrot"), true)
            eq(r.Command(S, { action = "Build", id = "garden", score = 90 }), false)
            S.inv.wood = 2; S.inv.stone = 2
            assert(r.Command(S, { action = "Build", id = "campfire", score = 50 })); eq(S.coins, 20); eq(r.TipRate(S, 95), .35)
        end)
        test("a facility is put where the player chooses (2026-11-27): the old plots pass, the hall, spots, props and others refuse", function()
            local r, S = played(); local C = r.Config
            S.builds.workshop = true; S.inv.wood = 20; S.inv.stone = 20; S.coins = 500; S.star = 3
            -- every old fixed plot is still a place a building may stand
            for _, id in ipairs(C.blueprintOrder) do local p = C.plots[id]; eq(r.WhyNot(S, id, p.x, p.y), nil) end
            eq(r.WhyNot(S, "garden", .5, .62), "손님 자리예요"); eq(r.WhyNot(S, "garden", .5, .34), "조리대 자리예요")
            eq(r.WhyNot(S, "garden", .875, .64), "채집 지점 자리예요"); eq(r.WhyNot(S, "garden", .02, .5), "캠핑장 밖이에요")
            eq(r.WhyNot(S, "garden", .2, .3), "목공소 자리예요"); eq(r.WhyNot(S, "table", .2, .6), "지을 수 없어요")
            -- built where it was put (a free place away from the old plots), and its spot goes with it
            local gx, gy
            for y = .9, .3, -.025 do for x = .1, .9, .025 do
                if not gx and r.WhyNot(S, "garden", x, y) == nil then
                    local far = true; for _, p in pairs(C.plots) do if math.abs(p.x - x) < .15 and math.abs(p.y - y) < .15 then far = false end end
                    if far then gx, gy = x, y end
                end
            end end
            assert(gx, "no free place on the one screen")
            assert(r.Command(S, { action = "BuildStart", id = "garden", x = gx, y = gy })); eq(S.buildAt.x, gx)
            assert(r.Command(S, { action = "Build", id = "garden", score = 50 })); eq(S.bpos.garden.x, gx); eq(S.bpos.garden.y, gy); eq(S.buildAt, nil)
            eq(r.PlotOf(S, "garden").x, gx); eq(r.PlotOf(S, "tent").x, C.plots.tent.x)
            -- another facility may not stand on it; a bad place is refused before anything is paid
            eq(r.WhyNot(S, "tent", gx, gy), "다른 시설과 너무 가까워요")
            local coins = S.coins; local ok, say = r.Command(S, { action = "BuildStart", id = "tent", x = .5, y = .62 })
            eq(ok, false); eq(say, "여기에는 지을 수 없어요 · 손님 자리예요"); eq(S.coins, coins)
            -- quitting forgets the place; a build without one goes on the old plot
            assert(r.Command(S, { action = "BuildStart", id = "tent", x = .8, y = .9 })); assert(r.Command(S, { action = "BuildQuit" })); eq(S.buildAt, nil)
            S.inv.wood = 20; S.inv.stone = 20; S.coins = 500
            assert(r.Command(S, { action = "Build", id = "campfire", score = 50 })); eq(S.bpos.campfire, nil); eq(r.PlotOf(S, "campfire").x, C.plots.campfire.x)
        end)
        test("a star needs rating, two servings of its dish and a best shift, and only after closing; star 5 ends the story once", function()
            local r, S = played()
            S.rep = 15; S.served.fish = 2; S.best = 60; eq(r.CanClaim(S), true)
            S.open = true; eq(r.CanClaim(S), false); eq(r.Command(S, { action = "Claim" }), false); S.open = false
            local ok, say = r.Command(S, { action = "Claim" }); assert(ok); eq(S.star, 2); eq(say, "★2 달성! 새 요리: 허브 당근구이"); eq(r.TableCap(S), 3)
            eq(r.CanClaim(S), false)
            S.star = 4; S.rep = 100; S.served.rice = 2; S.best = 120
            local _, _, extra = r.Command(S, { action = "Claim" }); eq(S.star, 5); eq(S.ended, true); eq(extra.ending, true); eq(r.Goal(S), nil)
        end)
        test("a whole run reaches five stars with every rule in play", function()
            for seed = 1, 6 do
                local r, S = played(seed); local C = r.Config
                local function gatherAll()
                    for _, node in ipairs(C.nodeOrder) do
                        while r.NodeOpen(S, node) and S.nodes[node] > 0 and r.UsesLeft(S, node) > 0 and (not C.toolOf[node] or S.tools[C.toolOf[node]] > 0) and S.inv[node] < 6 do
                            assert(r.Command(S, { action = "Gather", node = node, score = 80, hits = 2 }))
                        end
                    end
                end
                local function shop()
                    for _, t in ipairs(C.toolOrder) do r.Command(S, { action = "BuyTool", tool = t }) end
                    r.Command(S, { action = "Fix" })
                    if r.CanBuyTable(S) then local p = C.tableStart[#S.tables + 1]; r.Command(S, { action = "BuyTable", x = p.x, y = p.y }) end
                    for _, id in ipairs(C.blueprintOrder) do if r.CanBuild(S, id) then r.Command(S, { action = "Build", id = id, score = 80 }) end end
                    if S.star >= 4 then while S.inv.rice < 3 and r.Command(S, { action = "BuyRice" }) do end end
                end
                local steps = 0
                while not S.ended and steps < 400000 do
                    steps = steps + 1
                    if S.settle then
                        r.Command(S, { action = "Claim" }); assert(r.Command(S, { action = "NextDay" }))
                    elseif not S.open then
                        -- a patient player: the spots no longer refill overnight, so two minutes are spent letting them grow back
                        shop(); gatherAll(); run(r, S, 120); gatherAll(); shop(); assert(r.Command(S, { action = "Open" }))
                    else
                        gatherAll(); shop()
                        for i, t in ipairs(S.tables) do if t.dirty then assert(r.Command(S, { action = "Clean", table = i })) end end
                        for _, g in ipairs(S.guests) do
                            if g.state == "sit" and not g.coming then
                                if not r.Command(S, { action = "Serve", guest = g.id }) and r.CanMake(S, g.dish) and r.Command(S, { action = "Cook", recipe = g.dish }) then
                                    assert(r.Command(S, { action = "CookDone", score = 88 }))
                                end
                                if g.coming then assert(r.Command(S, { action = "Deliver", guest = g.id })) end
                            end
                        end
                        r.Tick(S, .5)
                    end
                end
                assert(S.ended, "seed " .. seed .. " stopped at star " .. S.star .. " day " .. S.day .. " rep " .. S.rep .. " tut " .. S.tut)
                assert(S.day <= 60, "seed " .. seed .. " took " .. S.day .. " days")
                assert(S.tut == C.tutSteps, "seed " .. seed .. " guide stopped at " .. S.tut)
            end
        end)
        -- cheats (test tools, 2026-11-14)
        local function cheat(r, S, op, fields) local c = fields or {}; c.action = "Cheat"; c.op = op; return r.Command(S, c) end
        test("cheats edit the state the rules use: money, materials, rating, facilities, tables, tools and the guide", function()
            local r, S = played()
            assert(cheat(r, S, "coins", { n = 100 })); eq(S.coins, 100)
            assert(cheat(r, S, "coins", { n = 0 })); eq(S.coins, 0)
            assert(cheat(r, S, "mats")); eq(S.inv.fish, 5); eq(S.inv.rice, 5); eq(S.inv.wood, 0)
            assert(cheat(r, S, "lumber")); eq(S.inv.wood, 10); eq(S.inv.stone, 10)
            assert(cheat(r, S, "invMax")); eq(S.inv.herb, 99)
            assert(cheat(r, S, "invClear")); eq(S.inv.herb, 0)
            assert(cheat(r, S, "star", { n = 3 })); eq(S.star, 3); eq(r.TableCap(S), 4)
            assert(cheat(r, S, "goal")); eq(r.CanClaim(S), true)
            assert(r.Command(S, { action = "Claim" })); eq(S.star, 4)
            assert(cheat(r, S, "build", { id = "garden" })); eq(S.builds.garden, true); eq(r.NodeOpen(S, "carrot"), true)
            eq(cheat(r, S, "build", { id = "garden" }), false)
            eq(cheat(r, S, "build", { id = "castle" }), false)
            assert(cheat(r, S, "tables")); eq(r.TableCount(S), 5)
            assert(cheat(r, S, "tools")); eq(S.tools.spear, 5); eq(S.had.spear, true)
            assert(cheat(r, S, "tut")); eq(r.TutOn(S), false)
            assert(cheat(r, S, "all")); eq(S.star, 5); eq(S.builds.mushlog, true); eq(S.builds.workshop, true); eq(S.coins, 1000)
            assert(cheat(r, S, "day")); eq(S.day, 2); eq(S.nodes.mush, 2)
            eq(cheat(r, S, "nope"), false)
            r.Config.cheats = false
            eq(cheat(r, S, "rep"), false); eq(S.rep, 70)
        end)
        test("cheat speed scales the clock and 0 stops it; the flags hold guests, spots, tools and the peddler", function()
            local r, S = played()
            eq(S.cheat, nil)
            S.inv.clam = 5; assert(r.Command(S, { action = "Open" }))
            assert(cheat(r, S, "speed", { n = 4 })); eq(S.cheat.speed, 4)
            local left = S.left; r.Tick(S, 1); assert(math.abs(left - S.left - 4) < 1e-6, "4x")
            assert(cheat(r, S, "speed", { n = 0 })); local at = S.now; r.Tick(S, 1); eq(S.now, at)
            eq(cheat(r, S, "speed", { n = 3 }), false)
            assert(cheat(r, S, "speed", { n = 1 }))
            assert(cheat(r, S, "flag", { key = "patient" })); eq(S.cheat.patient, true)
            if #S.guests == 0 then assert(cheat(r, S, "guest")) end
            eq(cheat(r, S, "guest"), false)
            assert(cheat(r, S, "shift"))
            run(r, S, 80)
            eq(S.open, true); eq(S.closing, false); eq(S.guests[1].state, "sit"); eq(S.guests[1].wait, 45)
            assert(cheat(r, S, "plates")); eq(#S.plates, 1); eq(S.plates[1].dish, S.guests[1].dish); eq(S.plates[1].q, 95)
            eq(cheat(r, S, "plates"), false)
            S.nodes.clam = 0
            assert(cheat(r, S, "refill")); eq(S.nodes.clam, 2)
            S.nodes.clam = 0
            assert(cheat(r, S, "flag", { key = "nodes" })); r.Tick(S, .1); eq(S.nodes.clam, 2)
            assert(cheat(r, S, "flag", { key = "tools" })); r.Tick(S, .1); eq(S.tools.axe, 3); eq(S.had.axe, true)
            eq(r.Peddler(S), false)
            assert(cheat(r, S, "flag", { key = "peddler" })); eq(r.Peddler(S), true)
            assert(cheat(r, S, "flag", { key = "peddler" })); eq(r.Peddler(S), false)
            eq(cheat(r, S, "flag", { key = "speed" }), false)
            eq(cheat(r, S, "day"), false)
            assert(cheat(r, S, "close")); r.Tick(S, .1); eq(S.closing, true)
            eq(cheat(r, S, "close"), false)
        end)
        test("a camp remembers its mode: quick by default, and a shared village (multi) starts with its own co-op guide", function()
            local r = f.FMRules.Create(seeded(7))
            -- 2026-11-29: one set of rules. single and multi both play the wide-land rules; "quick" is the camp of these tests
            eq(r.New().gm, "single"); eq(r.New("single").gm, "single"); eq(r.New("nonsense").gm, "single"); eq(r.New("quick").gm, "quick")
            eq(r.IsV2(r.New("single")), true); eq(r.IsV2(r.New("multi")), true); eq(r.IsV2(r.New("quick")), false)
            local S = r.New("multi"); eq(S.gm, "multi"); eq(r.TutOn(S), true); eq(r.TutSteps(S), 7); eq(r.TutOn(r.New("single")), true)
            eq(S.tools.axe, r.Config.v2.toolUses); eq(S.builds.workshop, true); eq(#S.placed, 0)
            -- before the ending: tables, the garden and the mushroom log are open; other buildings, decorations and clearing are not
            local E = r.New("single"); E.tut = 99; E.builds.workshop = true; E.coins = 500
            eq(r.Locked(E, "table"), false); eq(r.Locked(E, "garden"), false); eq(r.Locked(E, "mushlog"), false)
            eq(r.Locked(E, "well"), true); eq(r.Locked(E, "herbbed"), true); eq(r.Locked(E, r.Config.v2.decOrder[1]), true); eq(r.Locked(E), true)
            eq(r.Command(E, { action = "BuySaw" }), false); eq(r.Command(E, { action = "ConstructStart", type = "well", x = .1, y = .5 }), false)
            eq(r.Command(E, { action = "Expand" }), false)
            -- after it everything is open, and the camp is as it was
            E.ended = true; E.star = 5
            local okE, _, ex = r.Command(E, { action = "Expand" })
            eq(okE, true); eq(ex.expanded, true); eq(E.coins, 500); eq(r.Locked(E, "well"), false); eq(r.Locked(E), false); eq(r.Command(E, { action = "BuySaw" }), true)
            eq(r.Command(E, { action = "Expand" }), false)
            -- the cheat "다 지은 캠핑장" unlocks a camp whose ending has not been seen
            local P = r.New("single"); local okP, _, exP = r.Command(P, { action = "Cheat", op = "pretty" })
            eq(okP, true); eq(exP.expanded, true); eq(P.ext, true); eq(P.star, 5); eq(#P.placed > 10, true)
        end)
        return report
    end
    return api
end
