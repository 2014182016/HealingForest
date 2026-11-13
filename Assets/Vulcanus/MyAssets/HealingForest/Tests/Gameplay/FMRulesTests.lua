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
        local function new(seed) local r = f.FMRules.Create(seeded(seed or 7)); return r, r.New() end
        local function run(r, S, seconds) local t = 0; while t < seconds do r.Tick(S, .1); t = t + .1 end end

        test("a new camp starts on day 1 with full spots, no tools and no money", function()
            local r, S = new()
            eq(S.day, 1); eq(S.coins, 0); eq(S.star, 1); eq(S.nodes.fish, 3); eq(S.nodes.clam, 2); eq(S.tools.spear, 0); eq(#S.plates, 0)
            eq(r.TableCount(S), 2); eq(r.Peddler(S), false); eq(r.CanCook(S), false); eq(r.CanClaim(S), false)
        end)
        test("clams are gathered bare-handed by catches and the spot refills one use every 40 seconds", function()
            local r, S = new()
            local ok, say = r.Command(S, { action = "Gather", node = "clam", score = 90, hits = 2 }); assert(ok); eq(S.inv.clam, 2); eq(S.nodes.clam, 1)
            eq(say, "조개 +2 · 솜씨 90 · 풍작!")
            assert(r.Command(S, { action = "Gather", node = "clam", score = 10, hits = 0 })); eq(S.inv.clam, 3); eq(S.nodes.clam, 0)
            ok = r.Command(S, { action = "Gather", node = "clam", score = 90, hits = 3 }); eq(ok, false); eq(S.inv.clam, 3)
            run(r, S, 39); eq(S.nodes.clam, 0); run(r, S, 2); eq(S.nodes.clam, 1); run(r, S, 41); eq(S.nodes.clam, 2); run(r, S, 60); eq(S.nodes.clam, 2)
        end)
        test("herb gives two, three on a mark of 85 and one under 40; a partner adds one", function()
            local r, S = new()
            assert(r.Command(S, { action = "Gather", node = "herb", score = 60 })); eq(S.inv.herb, 2)
            assert(r.Command(S, { action = "Gather", node = "herb", score = 85 })); eq(S.inv.herb, 5)
            assert(r.Command(S, { action = "Gather", node = "herb", score = 39, duo = true })); eq(S.inv.herb, 7)
        end)
        test("fish needs a spear: it is bought, wears one notch a use, breaks, and the upgrade gives five uses and one more fish", function()
            local r, S = new()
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
            local r, S = new()
            S.inv.clam = 3
            eq(r.Command(S, { action = "Cook", recipe = "soup" }), false)
            assert(r.Command(S, { action = "Open" })); eq(S.left, 60)
            eq(r.Command(S, { action = "Cook", recipe = "rice" }), false)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); eq(S.inv.clam, 2); eq(#S.plates, 0)
            eq(r.Command(S, { action = "Cook", recipe = "soup" }), false)
            assert(r.Command(S, { action = "CookDone", score = 95 })); eq(#S.plates, 1); eq(S.plates[1].q, 95)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookDone", score = 70, duo = true })); eq(#S.plates, 3)
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookQuit" })); eq(#S.plates, 3); eq(S.inv.clam, 0)
        end)
        test("a seated guest is served by taking a plate from the counter: price, tip by quality, rating and the fast bonus", function()
            local r, S = new()
            S.inv.clam = 2; assert(r.Command(S, { action = "Open" }))
            run(r, S, 6); eq(#S.guests, 1); local g = S.guests[1]; eq(g.dish, "soup"); eq(g.state, "sit")
            local ok, say = r.Command(S, { action = "Serve", guest = g.id }); eq(ok, false); eq(say, "조개 수프 접시가 없어요 · 조리대에서 만들어요")
            assert(r.Command(S, { action = "Cook", recipe = "soup" })); assert(r.Command(S, { action = "CookDone", score = 95 }))
            assert(r.Command(S, { action = "Serve", guest = g.id })); eq(#S.plates, 0); eq(g.coming, true)
            local wait = g.wait; run(r, S, 2); eq(g.wait, wait)
            ok, say = r.Command(S, { action = "Deliver", guest = g.id }); assert(ok)
            eq(S.coins, 35); eq(S.shift, 35); eq(S.best, 35); eq(S.rep, 14); eq(S.served.soup, 1); eq(g.state, "eat")
            eq(say, "조개 수프 서빙 · +35 G · 평점 +14 · 빠른 서빙 +2")
            run(r, S, 4); assert(S.guests[1] == nil or S.guests[1].id ~= g.id)
        end)
        test("a waiter who never arrives gives the plate back, and a guest who waits 45 seconds leaves", function()
            local r, S = new()
            assert(r.Command(S, { action = "Open" })); run(r, S, 6); local g = S.guests[1]
            S.plates[1] = { dish = g.dish, q = 50 }
            assert(r.Command(S, { action = "Serve", guest = g.id })); run(r, S, 21); eq(g.coming, false); eq(#S.plates, 1)
            run(r, S, 46); assert(S.guests[1] == nil or S.guests[1].id ~= g.id)
        end)
        test("the shift closes itself after 60 seconds, settles when the last guest is gone, and the next day refills the spots", function()
            local r, S = new()
            S.nodes.herb = 0; assert(r.Command(S, { action = "Open" })); eq(r.Command(S, { action = "Open" }), false)
            run(r, S, 61); eq(S.closing, true); eq(S.open, true)
            for _, g in ipairs(S.guests) do assert(g.wait <= 22) end
            run(r, S, 30); eq(S.open, false); eq(S.closing, false); assert(S.settle); eq(S.settle.day, 1)
            eq(r.Command(S, { action = "Open" }), false)
            local ok, say = r.Command(S, { action = "NextDay" }); assert(ok); eq(S.day, 2); eq(S.settle, nil); eq(S.nodes.herb, 3); eq(S.nodes.carrot, 2)
            eq(say, "2일차 아침이에요 · 행상이 왔어요"); eq(r.Peddler(S), true)
            eq(r.Command(S, { action = "BuyRice" }), false); S.coins = 10
            assert(r.Command(S, { action = "BuyRice" })); eq(S.inv.rice, 1); eq(S.coins, 2)
        end)
        test("guests order only what can be gathered: soup at first, fish after the first spear, carrots after the garden", function()
            local r, S = new(3)
            local function orders(n) local c = {}; for _ = 1, n do S.guests = {}; S.lastSpawn = -99; S.open = true; S.closing = false; S.left = 60; r.Tick(S, .01); local d = S.guests[1].dish; c[d] = (c[d] or 0) + 1 end; return c end
            local c = orders(200); eq(c.soup, 200)
            S.had.spear = true; c = orders(300); assert(c.fish > 100 and c.soup > 100)
            S.day = 2; c = orders(300); assert(c.fish > 200 and c.soup < 100 and c.soup > 20)
            S.star = 3; c = orders(300); eq(c.carrot, nil); eq(c.skewer, nil)
            S.builds.garden = true; c = orders(300); assert(c.carrot > 150); eq(c.skewer, nil)
            eq(r.TableCount(S), 4)
        end)
        test("the workshop is fixed with 3 wood and 2 stone; a facility is paid for when its panel ends and a sturdy job returns 10 G", function()
            local r, S = new()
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
        test("a star needs rating, two servings of its dish and a best shift, and only after closing; star 5 ends the story once", function()
            local r, S = new()
            S.rep = 15; S.served.fish = 2; S.best = 60; eq(r.CanClaim(S), true)
            S.open = true; eq(r.CanClaim(S), false); eq(r.Command(S, { action = "Claim" }), false); S.open = false
            local ok, say = r.Command(S, { action = "Claim" }); assert(ok); eq(S.star, 2); eq(say, "★2 달성! 새 요리: 허브 당근구이"); eq(r.TableCount(S), 3)
            eq(r.CanClaim(S), false)
            S.star = 4; S.rep = 100; S.served.rice = 2; S.best = 120
            local _, _, extra = r.Command(S, { action = "Claim" }); eq(S.star, 5); eq(S.ended, true); eq(extra.ending, true); eq(r.Goal(S), nil)
        end)
        test("a whole run reaches five stars with every rule in play", function()
            for seed = 1, 6 do
                local r, S = new(seed); local C = r.Config
                local function gatherAll()
                    for _, node in ipairs(C.nodeOrder) do
                        while r.NodeOpen(S, node) and S.nodes[node] > 0 and (not C.toolOf[node] or S.tools[C.toolOf[node]] > 0) and S.inv[node] < 6 do
                            assert(r.Command(S, { action = "Gather", node = node, score = 80, hits = 2 }))
                        end
                    end
                end
                local function shop()
                    for _, t in ipairs(C.toolOrder) do r.Command(S, { action = "BuyTool", tool = t }) end
                    r.Command(S, { action = "Fix" })
                    for _, id in ipairs(C.blueprintOrder) do if r.CanBuild(S, id) then r.Command(S, { action = "Build", id = id, score = 80 }) end end
                    if S.star >= 4 then while S.inv.rice < 3 and r.Command(S, { action = "BuyRice" }) do end end
                end
                local steps = 0
                while not S.ended and steps < 400000 do
                    steps = steps + 1
                    if S.settle then
                        r.Command(S, { action = "Claim" }); assert(r.Command(S, { action = "NextDay" }))
                    elseif not S.open then
                        shop(); gatherAll(); shop(); assert(r.Command(S, { action = "Open" }))
                    else
                        gatherAll(); shop()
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
                assert(S.ended, "seed " .. seed .. " stopped at star " .. S.star .. " day " .. S.day .. " rep " .. S.rep)
                assert(S.day <= 40, "seed " .. seed .. " took " .. S.day .. " days")
            end
        end)
        return report
    end
    return api
end
