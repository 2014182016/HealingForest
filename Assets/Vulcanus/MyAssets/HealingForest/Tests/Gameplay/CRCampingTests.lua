-- Isolated solo loop regression tests; use only MCP-exported project source.
---@class CRCampingTests: MetaTables
---@type CRCampingTests: MetaTables
local this=__CREATOR__.new()
function this.Create()
 local api={}
 function api.Run(f)
    local report={cases={},passed=0,failed=0}
    -- Since 2026-11-06 the game places one-cell chairs (one guest each). The rules still support wider tables
    -- with seat cells beside them; the cases named here keep testing that general mechanism (and the older
    -- two-table day) by running with the previous table configuration. Every other case runs with the real one.
    local wideTables={tableSpan=2,seatOffsets={{x=0,z=-1.8},{x=1.8,z=0}},tableSeats=2,basicTables=2,maxTables=4,tableCosts={60,96},defaultTables={{id="Table2",dCol=3,dRow=0,rotation=0}}}
    local wideCases={}
    for _,name in ipairs({"solo day admits four guests (3 per person + basic T2) even with spare portions",
        "placement rejects cells outside the hall, the aisle, T1, T2 seats and duplicate debit",
        "complete mixed-menu day furniture purchase and JSON restart",
        "placement keeps seat cells free, rotates seats with the table and moves T1 by cells",
        "without a Scene hall grid tables keep metre spots and cannot be moved",
        "tables can be placed before opening and after closing, never during business",
        "a resized hall keeps tables at their metre spots, a moved hall keeps their cells",
        "basic T1 and T2, bought tables cost 60 then 96 and stop at four",
        "guests per day follow 3 per person plus extra tables and terraces",
        "guests line up, fill free tables one at a time and the next walks in when one leaves",
        "legacy one-table save gains the basic T2 and a bought T2 keeps its spot",
        "three registered dishes queue guests in menu order with fallback",
        "movable stations settle on cells, move by PlaceTable and keep their spot through a save",
        "cooking pieces stay in the cooking zone, tables with their seats and the bonfire stay in the hall"}) do wideCases[name]=true end
    local tableMode=nil
    local function test(name,fn) tableMode=wideCases[name] and wideTables or nil;local ok,why=pcall(fn);tableMode=nil;report.cases[#report.cases+1]={name=name,passed=ok,reason=tostring(why)};if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end end
    local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
    -- extra.movable = keys the Scene can move (d.Layout.movable), extra.stations = more Scene anchors (bonfire, boxes).
    local function setup(extra)
        local d={};for _,n in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do d[n]=f[n].Create(d) end
        local near=true;d.WorldAdapter={CanReach=function() return near end};d.ServingFactory=f.ServingService
        -- Hall grid as the server builds it from the Scene markers: 9 x 4 cells of 2 m (x -14..4, z -6..2),
        -- the middle column (aisle) blocked. T1's anchor sits on cells 3-4 of row 3.
        local grid=d.CRCookingRules.Grid({x=-5,y=0,z=-2,sx=18,sz=8})
        d.Layout={grid=grid,blocked=d.CRCookingRules.BlockedCells(grid,{{x=-5,z=-2,sx=2,sz=8}},{})}
        d.Layout.movable=extra and extra.movable or nil
        for key,value in pairs(tableMode or {}) do d.CRCookingRules.Config[key]=value end
        -- extra.kitchen = Scene box of the cooking zone (CR_LayoutKitchen); the server turns it into a cell list.
        if extra and extra.kitchen then d.Layout.kitchen=d.CRCookingRules.BlockedCells(grid,{extra.kitchen},{}) end
        -- extra.spawns = candidate spots per ingredient (CR_Spawns markers, random spawn 2026-11-08).
        d.Spawns=extra and extra.spawns or nil
        local s=f.CRCampingSession.Create(d)
        local stations={Herb1={x=-13,y=0,z=0},Herb2={x=-15,y=0,z=-7},Herb3={x=-15,y=0,z=8},Fish1={x=17,y=0,z=4},Fish2={x=17,y=0,z=-7},Fish3={x=19,y=0,z=1},Clam1={x=10,y=0,z=-5},Clam2={x=9,y=0,z=6},Clam3={x=13,y=0,z=-11},Depot={x=-1,y=0,z=2},Prep={x=-9,y=0,z=5},Grill={x=-5,y=0,z=5},Soup={x=-1,y=0,z=5},Kettle={x=1,y=0,z=5},Table={x=-8,y=0,z=-1},Board={x=2,y=0,z=-2},
            -- Growth slice nodes (locked until their facility is built) and the plaza market.
            Carrot1={x=-38,y=0,z=-1},Carrot2={x=-36,y=0,z=-1},Carrot3={x=-34,y=0,z=-1},Mushroom1={x=-66,y=0,z=2},Mushroom2={x=-68,y=0,z=0},Mushroom3={x=-70,y=0,z=2},Market={x=-16,y=0,z=-26}}
        -- Plating table (2026-11-08): CR_StationPlate in the real Scene; extra.noPlate = an older Scene without it.
        stations.Plate={x=-3,y=0,z=7}
        for key,at in pairs(extra and extra.stations or {}) do stations[key]={x=at.x,y=at.y,z=at.z} end
        if extra and extra.noPlate then stations.Plate=nil end
        assert(s.Initialize("owner","session",stations,1));local seq=0
        local function raw(action,target,extra)
            seq=seq+1;local cmd=extra or {};local state=s.Read();cmd.action=action;cmd.target=target;cmd.commandId=seq;cmd.sessionId=state.sessionId;cmd.epoch=state.epoch
            local ok,why=s.Command("owner",cmd);return ok,why,cmd
        end
        -- Ingredients go to a station by hand (2026-11-08): take one from the Depot bin, then Use the station.
        -- carry(item) only takes; carry(item,station) also loads it and puts it back in the bin if loading fails.
        local function carry(item,station)
            local ok,why=raw("TakeIngredient","Depot",{item=item})
            if ok and station then ok,why=raw("Use",station);if not ok and s.Read().participants.owner.carry then raw("Use","Depot") end end
            return ok,why
        end
        -- c("StartCooking",station) first carries what the empty station still lacks through the real commands.
        -- Their failures are ignored, so StartCooking itself still reports MATERIALS_MISSING, HANDS_BUSY and so on.
        -- raw(...) sends a command without this help.
        local recipeAt={Prep="HerbGrilledFish",Soup="ClamSoup",Kettle="HerbTea"}
        local function c(action,target,extra)
            local st=action=="StartCooking" and recipeAt[target] and s.Read().stations[target]
            if st and not st.itemId then
                local def=d.CRCookingRules.Config.recipes[recipeAt[target]];local needs=(s.Read().stations.Plate and def.prep) or def.needs
                for _,item in ipairs({"Fish","Clam","Herb"}) do for i=((st.loaded or {})[item] or 0)+1,needs[item] or 0 do carry(item,target) end end
            end
            return raw(action,target,extra)
        end
        local function tick(seconds) for i=1,math.ceil(seconds/.05) do assert(s.Tick(.05)) end end
        local function point(x,y,edge)
            local p=s.Read().participants.owner;return c(p.farming and "FarmPointer" or "Pointer",nil,{x=x,y=y,edge=edge,workId=p.workId,taskId=p.taskId})
        end
        -- First wild node of the ingredient that still has stock (nodes are split per GDD V4 0.6).
        local function node(kind) for _,key in ipairs(d.CRCookingRules.Config.nodes[kind]) do if s.Read().stations[key].remaining>0 then return key end end end
        -- Herb: one tap on a mature leaf (1-D).
        local function herb() assert(c("Use",node("Herb")));local leaf;for i,v in ipairs(d.CRCookingRules.Config.leaves) do if v.mature and not s.Read().participants.owner.farming.leaves[i] then leaf=v;break end end;assert(point(leaf.x,leaf.y,"Press"));assert(point(leaf.x,leaf.y,"Release"));c("Cancel") end
        -- Horizontal sand sweep at y .5 in .02 steps (above the .01 dead zone).
        local function sweep(x1,x2) local n=math.floor(math.abs(x2-x1)/.02+.5);for i=1,n do point(x1+(x2-x1)*i/n,.5,"Drag") end end
        -- Clam: tap the bubble, one long sweep, tap the clam that pops out (1-D).
        local function clam()
            assert(c("Use",node("Clam")));assert(point(.42,.5,"Press"));sweep(.42,.68);sweep(.68,.14);point(.14,.5,"Release")
            assert(point(.42,.5,"Press"));assert(point(.42,.5,"Release"));c("Cancel")
        end
        local function fish()
            tick(d.CRCookingRules.Config.spearCooldown)
            assert(c("Use",node("Fish")));local p=s.Read().participants.owner
            local t=(p.farming.elapsed+.3)*d.CRCookingRules.Config.fishSpeed+1.9
            point(.38+.25*math.sin(t),.5+.3*math.cos(t*.77),"Press")
            assert(c("Spear",nil,{taskId=p.taskId}));tick(.31);c("Cancel")
        end
        -- Harvest, stock the bin, register and open: fishCount grilled fish and soups bowls of soup (one clam each).
        local function open(fishCount,soups)
            for i=1,fishCount do fish();herb() end
            for i=1,soups do clam() end
            c("Use","Depot")
            if fishCount>0 then assert(c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}})) end
            if soups>0 then assert(c("RegisterMenu","Board",{ingredients={Clam=1}})) end
            assert(c("Use","Board"));tick(6)
        end
        local function finishStage()
            local p=s.Read().participants.owner;return c("FinishStage",nil,{taskId=p.taskId,workId=p.workId})
        end
        -- Perfect fish prep from the given cut (1 head knife drop, 2 belly swipe, 3 two bone taps).
        local function cut(from)
            local g=d.CRCookingRules.Config.cut;from=from or 1
            if from<=1 then point(.9,.1,"Press");point(g.head.x,g.head.y,"Drag");assert(point(g.head.x,g.head.y,"Release")) end
            if from<=2 then point(g.belly.x1,g.belly.y,"Press");for i=1,4 do point(g.belly.x1+(g.belly.x2-g.belly.x1)*i/4,g.belly.y,"Drag") end;assert(point(g.belly.x2,g.belly.y,"Release")) end
            for _,b in ipairs(g.bones) do point(b.x,b.y,"Press");assert(point(b.x,b.y,"Release")) end
        end
        -- Pan grilling (2026-11-08): pan pointers go with the grill work's id (no task). shake = two direction changes;
        -- grillFor keeps the pan moving every half second while it cooks; salt lifts the shaker and shakes it over the fish.
        local function panPoint(x,y,edge) return raw("Pointer",nil,{x=x,y=y,edge=edge,workId=s.Read().stations.Grill.itemId}) end
        local function shake() panPoint(.5,.5,"Press");panPoint(.3,.5,"Drag");panPoint(.7,.5,"Drag");panPoint(.3,.5,"Drag");panPoint(.5,.5,"Release") end
        local function grillFor(seconds) local t=0;while t<seconds-1e-9 do shake();local step=math.min(.5,seconds-t);tick(step);t=t+step end end
        -- Salting was removed on 2026-11-09; the helper stays as a no-op so the grill flows read the same.
        local function salt() end
        local function cookFish()
            assert(c("StartCooking","Prep"))
            cut()
            assert(c("Use","Prep"));assert(c("Use","Grill"));grillFor(4.5);salt(12);assert(c("Alternate","Grill"));grillFor(4.5)
            local id=s.Read().stations.Grill.itemId;assert(c("FinishCooking","Grill",{workId=id}))
            if s.Read().stations.Plate then
                -- Plating table (2026-11-08): the grilled fish goes onto the plate, the herb is brought there and laid on by drag.
                assert(c("Use","Plate"));assert(carry("Herb","Plate"));assert(c("Use","Plate"))
                point(.78,.78,"Press");point(.65,.4,"Drag");assert(point(.65,.4,"Release"))
                assert(c("Plate","Plate",{workId=id}));return id
            end
            point(.2,.55,"Press");point(.65,.4,"Drag");assert(point(.65,.4,"Release"))
            point(.78,.78,"Press");point(.65,.4,"Drag");assert(point(.65,.4,"Release"))
            assert(c("Plate","Grill",{workId=id}));return id
        end
        -- One brush stroke over every dirt mark; covering the last mark ends the wash mid-stroke.
        local function wash()
            local dirt=d.CRCookingRules.Config.dirt;point(dirt[1].x,dirt[1].y,"Press")
            for i=2,#dirt do point(dirt[i].x,dirt[i].y,"Drag") end
        end
        -- Quick circles in the pot (6 rad/s) until the pot is ready or done(w) holds; the server Tick times the foam.
        -- Clam soup (2026-11-08): the fire starts in the band; ladle every clam the tick it opens until the pot is ready or done(w).
        local function stir(id,done)
            local g=d.CRCookingRules.Config.soup
            for i=1,400 do
                local w=s.Read().items[id];if w.stage~="Soup" or (done and done(w)) then break end
                for k,cl in ipairs((w.soup or {}).clams or {}) do if cl.open and not cl.score then point(g.spots[k].x,g.spots[k].y,"Press");point(g.spots[k].x,g.spots[k].y,"Release") end end
                tick(.1)
            end
        end
        local function cookSoup()
            assert(c("StartCooking","Soup"));local id=s.Read().participants.owner.workId
            wash();stir(id);return id
        end
        -- Ladle one serving: hold over the bowl for the given seconds, then release.
        local function ladle(id,seconds)
            assert(c("Plate","Soup",{workId=id}));assert(point(.5,.5,"Press"));tick(seconds or 1.7);return point(.5,.5,"Release")
        end
        -- Serve the dish in hand to the first unpaid active order of that recipe, at whichever table (0.7 E3 seats).
        local function serve()
            local st=s.Read();local held=st.participants.owner.slots[1];local food=held and st.items[held]
            for _,oid in ipairs(st.metadata.orderIds) do local o=st.orders[oid]
                if o.state=="Active" and not o.rewarded and (not food or o.recipeId==food.recipeId) then return c("Use",o.tableId) end
            end
            return false,"NO_ACTIVE_ORDER"
        end
        return {s=s,c=c,raw=raw,carry=carry,tick=tick,point=point,herb=herb,clam=clam,sweep=sweep,fish=fish,open=open,cut=cut,cookFish=cookFish,cookSoup=cookSoup,wash=wash,stir=stir,ladle=ladle,serve=serve,finish=finishStage,d=d,near=function(v)near=v end,
            panPoint=panPoint,shake=shake,grillFor=grillFor,salt=salt}
    end
    local function grillSetup()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"))
        a.cut()
        assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));a.grillFor(4.5)
        return a,a.s.Read().stations.Grill.itemId
    end
    test("spatula flip guarded and duplicate release does not undo it",function()
        local a,id=grillSetup();local heat=a.s.Read().items[id].heat[1]
        local ok,why,cmd=a.c("Alternate","Grill",{workId=id,expectedFace=1});assert(ok)
        eq(a.s.Read().items[id].face,2);eq(a.s.Read().items[id].heat[1],heat)
        assert(a.s.Command("owner",cmd));eq(a.s.Read().items[id].face,2)
        local ok,why=a.c("Alternate","Grill",{workId=id,expectedFace=1});eq(ok,false);eq(why,"STALE_WORK")
        eq(a.s.Read().items[id].face,2);a.tick(1);assert(a.s.Read().items[id].heat[2]>0)
    end)
    test("spatula flip rejects wrong work, distance and finished food",function()
        local a,id=grillSetup();local ok,why=a.c("Alternate","Grill",{workId="old-fish",expectedFace=1});eq(ok,false);eq(why,"STALE_WORK")
        a.near(false);ok,why=a.c("Alternate","Grill",{workId=id,expectedFace=1});eq(ok,false);eq(why,"OUT_OF_RANGE");a.near(true)
        assert(a.c("Alternate","Grill",{workId=id,expectedFace=1}));a.grillFor(4.5)
        assert(a.c("FinishCooking","Grill",{workId=id}));ok,why=a.c("Alternate","Grill",{workId=id,expectedFace=2});eq(ok,false);eq(why,"GRILL_EMPTY")
    end)
    test("spatula flip survives panel exit and save restore with heat intact",function()
        local a,id=grillSetup();assert(a.c("Alternate","Grill",{workId=id,expectedFace=1}));a.tick(2);assert(a.c("Cancel"))
        local before=a.s.Read().items[id];local record=a.s.Export();assert(a.s.Restore(record,"owner","restored"))
        local after=a.s.Read().items[id];eq(after.face,2);eq(after.heat[1],before.heat[1]);eq(after.heat[2],before.heat[2])
        assert(a.c("Alternate","Grill",{workId=id,expectedFace=2}));eq(a.s.Read().items[id].face,1)
    end)
    local r=f.CRCookingRules.Create()
    test("head cut judges the knife drop once by distance",function()
        local g=r.Config.cut
        local c=r.NewCut();eq(r.Cut(c,.9,.1,"Release",0),false);eq(c.step,1)
        r.Cut(c,.9,.1,"Press",0);r.Cut(c,.6,.3,"Drag",0);r.Cut(c,g.head.x+.02,g.head.y,"Release",0);eq(c.head,100);eq(c.step,2)
        r.Cut(c,g.head.x,g.head.y,"Release",0);eq(c.step,2);eq(c.belly,nil)
        local far=r.NewCut();r.Cut(far,.9,.1,"Press",0);r.Cut(far,g.head.x+.09,g.head.y,"Release",0);assert(math.abs(far.head-50)<1e-6);eq(far.step,2)
        local off=r.NewCut();r.Cut(off,.5,1.3,"Press",0);r.Cut(off,g.head.x,g.head.y,"Release",0);eq(off.step,1);eq(off.head,nil)
    end)
    test("each cut judges once, survives reentry and averages into the prep score",function()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local g=a.d.CRCookingRules.Config.cut
        local id=a.s.Read().participants.owner.workId
        assert(a.point(.9,.1,"Press"));assert(a.point(g.head.x+.09,g.head.y,"Drag"));local ok,why,cmd=a.point(g.head.x+.09,g.head.y,"Release");assert(ok,why)
        local cut=a.s.Read().items[id].cut;eq(cut.step,2);assert(math.abs(cut.head-50)<1e-6)
        assert(a.s.Command("owner",cmd));assert(a.point(g.head.x,g.head.y,"Release"));eq(a.s.Read().items[id].cut.step,2)
        assert(a.point(g.belly.x1,g.belly.y,"Press"));assert(a.c("Cancel"));assert(a.c("Use","Prep"))
        cut=a.s.Read().items[id].cut;eq(cut.step,2);eq(cut.down,false);eq(cut.belly,nil)
        assert(a.point(g.belly.x2,g.belly.y,"Release"));eq(a.s.Read().items[id].cut.step,2)
        a.cut(2);local w=a.s.Read().items[id];eq(w.stage,"Prepared");assert(math.abs(w.prepScore-250/3)<1e-6)
        eq(a.s.Read().participants.owner.taskId,nil);eq(a.s.Read().metadata.stats.used.Fish,1);eq(a.s.Read().metadata.stats.used.Herb,0)
    end)
    test("belly swipe is lenient once and a tap on its mark is the alternative",function()
        local b=r.Config.cut.belly
        local function swipe(x1,y1,x2,y2,seconds,wobble)
            local c=r.NewCut();c.step=2;r.Cut(c,x1,y1,"Press",0)
            for i=1,8 do r.Cut(c,x1+(x2-x1)*i/8,y1+(y2-y1)*i/8+(i%2==1 and wobble or 0),"Drag",seconds*i/8) end
            r.Cut(c,x2,y2,"Release",seconds);eq(c.step,3);return c.belly
        end
        eq(swipe(b.x1,b.y,b.x2,b.y,.4,0),100);eq(swipe(b.x2,b.y,b.x1,b.y,.4,0),100);eq(swipe(b.x1,b.y-.03,b.x2,b.y+.03,.4,0),100)
        local tilted=swipe(b.x1,b.y-.09,b.x2,b.y+.09,.4,0);assert(tilted>0 and tilted<100,tostring(tilted))
        assert(swipe(b.x1,b.y,b.x2,b.y,.4,.08)<60)
        assert(math.abs(swipe(b.x1,b.y,b.x2,b.y,2.5,0)-50)<1e-6)
        eq(swipe(b.x1,b.y+.5,b.x1,b.y-.2,.4,0),0)
        local c=r.NewCut();c.step=2;local mx=(b.x1+b.x2)/2;r.Cut(c,mx,b.y,"Press",0);r.Cut(c,mx+.01,b.y,"Release",0);eq(c.belly,100);eq(c.step,3)
    end)
    test("bones take two tweezer taps, each judged once, then prep ends",function()
        local g=r.Config.cut;local b1,b2=g.bones[1],g.bones[2]
        local c=r.NewCut();c.step=3
        r.Cut(c,b2.x,b2.y,"Press",0);eq(r.Cut(c,b2.x,b2.y,"Release",0),false);eq(c.bone2,100);eq(c.step,3)
        r.Cut(c,b2.x,b2.y,"Release",0);eq(c.bone1,nil)
        r.Cut(c,.1,.9,"Press",0);eq(r.Cut(c,.1,.9,"Release",0),true);eq(c.bone1,0);eq(c.bones,50);eq(c.step,4)
        eq(r.Cut(c,b1.x,b1.y,"Press",0),true);eq(c.bone1,0)
    end)
    -- Board dish quality since the pan (2026-11-08): cut .25, grill .5, salt .25.
    test("specified 90/80 quality and 46 gold example",function()assert(math.abs(r.Quality("HerbGrilledFish",{cut=90,grill=80})-83)<1e-9);local gold,aff,s,base,tip,bonus=r.Reward("HerbGrilledFish",83,true);eq(gold,46);eq(aff,3);eq(s,88);eq(base,40);eq(tip,6);eq(bonus,5)end)
    test("percentage tips per soup serving at 28 gold",function()for _,x in ipairs({{90,35,4},{80,32,3},{60,29,2},{59,28,1}}) do local gold,aff=r.Reward("ClamSoup",x[1],false);eq(gold,x[2]);eq(aff,x[3]) end end)
    -- Pot simulation in exact 0.125 s steps; stirring turns 0.75 rad per step (6 rad/s).
    -- Clam soup (2026-11-08): fire band, clams opening in turn, ladling timing, boil-overs. pot(fire) sets the slider once;
    -- cookPot ticks the pot and, with ladle, takes every clam the tick it opens.
    local function pot(fire) local sp=r.NewSoup();if fire then r.Stir(sp,fire,.1,"Press",0);r.Stir(sp,fire,.1,"Release",0) end;return sp end
    local function cookPot(sp,seconds,ladle)
        local t=0
        while t<seconds-1e-9 do
            r.SoupTick(sp,.1);t=t+.1
            if ladle then for i,cl in ipairs(sp.clams) do if cl.open and not cl.score then local s2=r.Config.soup.spots[i];r.Stir(sp,s2.x,s2.y,"Press",t) end end end
            if sp.phase=="Done" then return t end
        end
        return t
    end
    test("pot left alone on a steady fire finishes by itself with every clam tough and no game over",function()
        local sp=pot();local g=r.Config.soup;local t=cookPot(sp,30,false)
        eq(sp.phase,"Done");for i=1,3 do eq(sp.clams[i].score,0);eq(sp.clams[i].late,true) end;eq(r.StirScore(sp),0)
        assert(math.abs(t-(g.open[3]+g.finish))<.2,tostring(t));eq(r.SoupTick(sp,1),true)
    end)
    test("steady fire and prompt ladling score full in about ten seconds",function()
        local sp=pot();local t=cookPot(sp,20,true)
        eq(sp.phase,"Done");eq(sp.taken,3);for i=1,3 do eq(sp.clams[i].score,100) end
        assert(math.abs(r.StirScore(sp)-100)<1e-6);assert(t>=8.9 and t<=10,tostring(t))
    end)
    test("a late ladle lowers only its clam, a closed clam refuses, a fire too high boils over and too low stops the cooking",function()
        local g=r.Config.soup;local sp=pot();local s1=g.spots[1]
        r.SoupTick(sp,1);eq(r.Stir(sp,s1.x,s1.y,"Press",1),false);eq(sp.taken or 0,0);assert(sp.result:find("아직"))
        cookPot(sp,g.open[1]+2,false)
        r.Stir(sp,s1.x,s1.y,"Press",0);local sc=sp.clams[1].score;assert(sc>0 and sc<100,tostring(sc))
        cookPot(sp,20,true);eq(sp.clams[2].score,100);eq(sp.clams[3].score,100);assert(r.StirScore(sp)<100 and r.StirScore(sp)>70,tostring(r.StirScore(sp)))
        local hot=pot(1);cookPot(hot,g.boilOver+.3,false);eq(hot.over,1);eq(hot.band,0)
        cookPot(hot,20,true);assert(r.StirScore(hot)<=100*(1-g.fireWeight)-g.overPenalty+1e-6,tostring(r.StirScore(hot)))
        local cold=pot(.1);cookPot(cold,10,false);eq(cold.cook,0);eq(cold.clams[1].open,nil);eq(cold.phase,"Boil")
        -- The slider follows the finger while held; after the release a drag elsewhere leaves it alone.
        local sl=pot();r.Stir(sl,.2,.1,"Press",0);r.Stir(sl,.6,.5,"Drag",0);assert(math.abs(sl.fire-.6)<1e-9);r.Stir(sl,.9,.5,"Release",0);r.Stir(sl,.9,.5,"Drag",0);assert(math.abs(sl.fire-.6)<1e-9)
    end)
    test("soup weighted quality stays fractional and rounds only in satisfaction",function()assert(math.abs(r.Quality("ClamSoup",{wash=90,stir=80,portion=70})-79)<1e-9);local q=r.Quality("HerbGrilledFish",{cut=85,grill=85});assert(math.abs(q-85)<1e-9);q=r.Quality("HerbGrilledFish",{cut=91,grill=80});assert(math.abs(q-83.3)<1e-9);local _,_,s=r.Reward("HerbGrilledFish",q,false);eq(s,83)end)
    test("grill face score table 60/88 with burnt at 100",function()eq(r.HeatScore(30),50);eq(r.HeatScore(60),100);eq(r.HeatScore(88),100);assert(math.abs(r.HeatScore(94)-50)<1e-9);eq(r.HeatScore(100),0);eq(r.Config.heatRate,15);eq(r.GrillVerdict({72,59}),"UNDERCOOKED");eq(r.GrillVerdict({72,100}),"BURNT_FOOD");eq(r.GrillVerdict({60,85}),nil);eq(r.GrillVerdict({60,85},{stick=100}),"STUCK_FOOD")end)
    test("one brush stroke scores the covered marks and a tap or still touch cannot finish the wash",function()
        local dirt=r.Config.dirt
        local w={};for i=1,50 do r.Wash(w,dirt[1].x,dirt[1].y,i==1 and "Press" or "Drag") end
        eq(r.Wash(w,dirt[1].x,dirt[1].y,"Release"),false);eq(r.WashScore(w),0)
        local h={};r.Wash(h,dirt[1].x,dirt[1].y,"Press");for i=2,3 do eq(r.Wash(h,dirt[i].x,dirt[i].y,"Drag"),false) end
        eq(r.Wash(h,dirt[3].x,dirt[3].y,"Release"),true);eq(r.WashScore(h),50)
        local f={};r.Wash(f,dirt[1].x,dirt[1].y,"Press");for i=2,5 do eq(r.Wash(f,dirt[i].x,dirt[i].y,"Drag"),false) end
        eq(r.Wash(f,dirt[6].x,dirt[6].y,"Drag"),true);eq(r.WashScore(f),100)
        local o={};r.Wash(o,.5,1.3,"Press");eq(r.Wash(o,dirt[1].x,dirt[1].y,"Drag"),false);eq(r.WashScore(o),0)
    end)
    -- Pan grilling (2026-11-08): shakes, salt grains and sticking.
    test("pan: horizontal direction changes shake, a still pan sticks after the grace, a stuck pan is unsellable",function()
        local g=r.NewPan();local c=r.Config.pan
        r.Pan(g,.5,.5,"Press",0);r.Pan(g,.3,.5,"Drag",.1);r.Pan(g,.7,.5,"Drag",.2);r.Pan(g,.3,.5,"Drag",.3);eq(g.shakes,2);eq(g.lastShake,.3)
        -- A wiggle smaller than shakeMin is no shake; a vertical flick is none either.
        r.Pan(g,.32,.5,"Drag",.4);r.Pan(g,.28,.5,"Drag",.5);eq(g.shakes,2);r.Pan(g,.3,.9,"Drag",.6);eq(g.shakes,2);r.Pan(g,.3,.9,"Release",.7)
        r.PanTick(g,.5,.8);eq(g.stick,0);r.PanTick(g,1,1.8);eq(g.stick,c.stickRate)
        local still=r.NewPan();r.PanTick(still,.5,10);eq(still.lastShake,10);r.PanTick(still,.5,10.5);eq(still.stick,0);r.PanTick(still,6,16.5);eq(still.stick,100)
        eq(r.GrillVerdict({70,70},still),"STUCK_FOOD");eq(r.GrillVerdict({70,70},{stick=40}),nil);eq(r.GrillScore({70,70},{stick=40}),80)
    end)
    -- Salting removed (2026-11-09): a press in the old shaker corner is the pan like anywhere else, and no grain is dropped.
    test("pan: there is no salt shaker any more, every press holds the pan and the dish quality ignores salt",function()
        local g=r.NewPan();eq(r.Config.pan.shaker,nil)
        r.Pan(g,.88,.84,"Press",0);eq(g.salting,false)
        for i=1,6 do r.Pan(g,i%2==1 and .6 or .4,.5,"Drag",i*.1) end;eq(g.grains,0);assert(g.shakes>=4,tostring(g.shakes))
        eq(r.Quality("HerbGrilledFish",{cut=100,grill=100}),100);eq(r.Quality("HerbGrilledFish",{cut=100,grill=100,salt=0}),100)
    end)
    test("careless cuts still move on but score low",function()local c=r.NewCut();for _,v in ipairs({{.9,.9},{.5,.9},{.1,.1},{.95,.95}}) do r.Cut(c,v[1],v[2],"Press",0);r.Cut(c,v[1],v[2],"Release",0) end;eq(c.step,4);assert(r.CutScore(c)<35)end)
    test("new game has no free materials or money",function()local a=setup();eq(a.s.Read().metadata.coins,0);eq(a.s.Read().participants.owner.bag.Herb,0)end)
    test("solo wild harvest splits into nodes summing to three and bag holds twelve",function()
        local a=setup();local st=a.s.Read().stations;local cfg=a.d.CRCookingRules.Config
        -- Three fish spots since 2026-11-09: one fish each for one player.
        eq(#cfg.nodes.Fish,3);eq(#cfg.nodes.Clam,3);eq(#cfg.nodes.Herb,3)
        eq(st.Fish1.remaining,1);eq(st.Fish2.remaining,1);eq(st.Fish3.remaining,1);eq(st.Fish3.kind,"Fish")
        for _,k in ipairs({"Clam1","Clam2","Clam3","Herb1","Herb2","Herb3"}) do eq(st[k].remaining,1) end
        eq(st.Fish,nil);eq(st.Clam,nil);eq(st.Herb,nil);eq(st.Clam2.kind,"Clam");eq(cfg.bagCapacity,12)
    end)
    -- Guest flow 2026-11-08: opening seats one guest per chair; more come one per arrival gap, only once a chair is free.
    test("solo day admits four guests (3 per person + basic T2) even with spare portions",function()local a=setup();a.open(3,2);eq(#a.s.Read().metadata.orderIds,2);a.tick(a.d.CRCookingRules.Config.arrivalGap+1);eq(#a.s.Read().metadata.orderIds,2);local b=setup();b.open(1,0);eq(#b.s.Read().metadata.orderIds,1)end)
    test("restore caps node remaining to today's share and takes scene positions",function()
        local a=setup();a.herb();local record=a.s.Export();record.state.stations.Fish1.remaining=5;record.state.stations.Clam2.remaining=9;record.state.stations.Clam3.x=99
        local b=setup();assert(b.s.Restore(record,"owner"));local st=b.s.Read().stations
        eq(st.Fish1.remaining,1);eq(st.Clam2.remaining,1);eq(st.Herb1.remaining,0);eq(st.Herb2.remaining,1);eq(st.Clam3.x,13)
    end)
    test("herb tap takes a mature leaf at once and a young leaf only says not yet",function()
        local a=setup();assert(a.c("Use","Herb1"));local leaves=a.d.CRCookingRules.Config.leaves
        assert(a.point(leaves[4].x,leaves[4].y,"Press"));assert(a.point(leaves[4].x,leaves[4].y,"Release"))
        local p=a.s.Read().participants.owner;eq(p.bag.Herb,0);eq(p.farming.leaves[4],false);assert(p.farming.result:find("아직"));eq(p.taskId~=nil,true)
        assert(a.point(leaves[1].x,leaves[1].y,"Press"));eq(a.s.Read().participants.owner.bag.Herb,0);assert(a.point(.9,.9,"Release"))
        p=a.s.Read().participants.owner;eq(p.bag.Herb,1);eq(p.taskId,nil);eq(a.s.Read().stations.Herb1.remaining,0)
        eq(a.point(leaves[2].x,leaves[2].y,"Release"),false);eq(a.s.Read().participants.owner.bag.Herb,1)
    end)
    test("clam bubble tap, one long sweep reveals, early tap dips without losing progress, pop tap awards",function()
        local a=setup();assert(a.c("Use","Clam1"));local function f() return a.s.Read().participants.owner.farming end
        eq(f().step,"Bubble");a.point(.2,.5,"Press");a.sweep(.2,.6);a.point(.6,.5,"Release");eq(f().step,"Bubble");eq(f().sand,0)
        assert(a.point(.42,.5,"Press"));eq(f().step,"Sweep");a.sweep(.42,.6);a.point(.6,.5,"Release")
        local part=f().sand;assert(part>.3 and part<.35,tostring(part))
        a.point(.42,.5,"Press");a.point(.42,.5,"Release");eq(f().dip,1);eq(f().sand,part);eq(f().step,"Sweep")
        a.point(.6,.5,"Press");a.sweep(.6,.4);a.point(.4,.5,"Release");eq(f().step,"Sweep");eq(f().dip,1)
        a.point(.4,.5,"Press");a.sweep(.4,.15);eq(f().step,"Pop");eq(f().sand,1);eq(a.s.Read().participants.owner.bag.Clam,0)
        a.point(.15,.5,"Release");assert(a.c("Cancel"));assert(a.c("Use","Clam1"));eq(f().step,"Pop")
        a.point(.9,.9,"Press");a.point(.9,.9,"Release");eq(a.s.Read().participants.owner.bag.Clam,0)
        assert(a.point(.42,.5,"Press"));assert(a.point(.42,.5,"Release"))
        local p=a.s.Read().participants.owner;eq(p.bag.Clam,1);eq(p.taskId,nil);eq(a.s.Read().stations.Clam1.remaining,0)
    end)
    test("stationary or jittering clam touch cannot reveal",function()local a=setup();a.c("Use","Clam1");a.point(.42,.5,"Press");for i=1,40 do a.point(.42+(i%2)*.005,.5,"Drag") end;eq(a.s.Read().participants.owner.farming.step,"Sweep");eq(a.s.Read().participants.owner.farming.sand,0)end)
    test("a node with stock left resets to a fresh bubble after each clam",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.stations.Clam1.remaining=2;return true end);assert(a.c("Use","Clam1"))
        a.point(.42,.5,"Press");a.sweep(.42,.68);a.sweep(.68,.3);a.point(.3,.5,"Release");a.point(.42,.5,"Press");assert(a.point(.42,.5,"Release"))
        local p=a.s.Read().participants.owner;eq(p.bag.Clam,1);eq(p.farming.step,"Bubble");eq(p.farming.sand,0);eq(p.farming.dip,nil);eq(a.s.Read().stations.Clam1.remaining,1)
    end)
    test("spear resolves at impact and cooldown rejects duplicates",function()local a=setup();a.fish();eq(a.s.Read().participants.owner.bag.Fish,1);a.c("Use","Fish1");local p=a.s.Read().participants.owner;local ok,why,cmd=a.c("Spear",nil,{taskId=p.taskId});eq(ok,false)end)
    test("quantity transfer atomic and duplicate safe",function()local a=setup();a.herb();local ok,why,cmd=a.c("Transfer",nil,{item="Herb",quantity=1,direction="Deposit"});assert(ok);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.bin.Herb,1);eq(a.s.Read().participants.owner.bag.Herb,0);assert(a.c("Transfer",nil,{item="Herb",quantity=1,direction="Withdraw"}));eq(a.s.Read().metadata.bin.Herb,0)end)
    test("invalid quantity cannot alter stock",function()local a=setup();a.herb();eq(a.c("Transfer",nil,{item="Herb",quantity=-1,direction="Deposit"}),false);eq(a.c("Transfer",nil,{item="Herb",quantity=.5,direction="Deposit"}),false);eq(a.s.Read().participants.owner.bag.Herb,1)end)
    test("insufficient ingredients never start cooking",function()local a=setup();eq(a.c("StartCooking","Prep"),false);eq(a.s.Read().stations.Prep.itemId,nil)end)
    test("cooking charges once and restores on reentry",function()local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local g=a.d.CRCookingRules.Config.cut;local w=a.s.Read().participants.owner.workId;a.point(.9,.1,"Press");a.point(g.head.x,g.head.y,"Release");a.c("Cancel");assert(a.c("Use","Prep"));eq(a.s.Read().participants.owner.workId,w);eq(a.s.Read().metadata.stats.used.Fish,1);eq(a.s.Read().items[w].cut.head,100)end)
    test("wrong attempt pointer rejected after reopen",function()local a=setup();a.open(1,0);a.c("StartCooking","Prep");local p=a.s.Read().participants.owner;a.c("Cancel");a.c("Use","Prep");eq(a.c("Pointer",nil,{workId=p.workId,taskId=p.taskId,x=.9,y=.25,edge="Drag"}),false)end)
    test("grilled fish completes through drag plating",function()local a=setup();a.open(1,0);local id=a.cookFish();eq(a.s.Read().items[id].quality,"Ready");eq(a.s.Read().items[id].status,"Completed");eq(a.s.Read().metadata.stats.completed,1);assert(a.s.Read().items[id].score>=95)end)
    test("burnt fish cannot leave the grill and must be discarded",function()
        local a,id=grillSetup();a.tick(3.5);assert(a.s.Read().items[id].heat[1]>=100)
        local ok,why=a.c("FinishCooking","Grill",{workId=id});eq(ok,false);eq(why,"BURNT_FOOD");eq(a.s.Read().items[id].stage,"Grill")
        assert(a.c("Discard","Grill",{workId=id}));eq(a.s.Read().items[id].location,"Discarded");eq(a.s.Read().stations.Grill.itemId,nil)
    end)
    test("undercooked fish keeps grilling until both faces are ready",function()
        local a,id=grillSetup();local ok,why=a.c("FinishCooking","Grill",{workId=id});eq(ok,false);eq(why,"UNDERCOOKED")
        assert(a.c("Alternate","Grill",{workId=id,expectedFace=1}));a.grillFor(4.5);assert(a.c("FinishCooking","Grill",{workId=id}))
        local w=a.s.Read().items[id];eq(w.stage,"Grilled");eq(w.scores.grill,100)
    end)
    test("wrong dish is not consumed",function()local a=setup();a.open(1,1);local batch=a.cookSoup();assert(a.ladle(batch));local held=a.s.Read().participants.owner.slots[1];assert(held);a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do if o.recipeId=="ClamSoup" then o.tableId="Table2" end end;return true end);eq(a.c("Use","Table"),false);eq(a.s.Read().participants.owner.slots[1],held);eq(a.s.Read().metadata.coins,0)end)
    test("one order cannot pay twice even with new command",function()local a=setup();a.open(1,0);a.cookFish();local ok,why,cmd=a.c("Use","Table");assert(ok,why);local gold=a.s.Read().metadata.coins;assert(a.s.Command("owner",cmd));eq(a.c("Use","Table"),false);eq(a.s.Read().metadata.coins,gold);eq(a.s.Read().metadata.stats.sold,1)end)
    test("one clam makes one bowl and an emptied pot cannot be ladled again",function()local a=setup();a.open(0,2);for n=1,2 do local id=a.cookSoup();eq(a.s.Read().items[id].stage,"SoupReady");eq(a.s.Read().items[id].portions,1);eq(a.s.Read().items[id].yield,1);eq(a.s.Read().metadata.stats.used.Clam,n);eq(a.s.Read().metadata.bin.Clam,2-n);assert(a.ladle(id));eq(a.s.Read().stations.Soup.itemId,nil);eq(a.s.Read().items[id].location,"Consumed");eq(a.c("Plate","Soup",{workId=id}),false);a.tick(8);assert(a.serve());a.tick(8) end;eq(a.s.Read().metadata.stats.sold,2)end)
    test("ladle on the line scores full, overfilled bowl scores low",function()local a=setup();a.open(0,2);local id=a.cookSoup();assert(a.ladle(id,1.7));local p=a.s.Read().participants.owner;eq(a.s.Read().items[p.slots[1]].scores.portion,100);assert(a.c("Use","Depot"));local id2=a.cookSoup();assert(a.ladle(id2,2.2));p=a.s.Read().participants.owner;assert(a.s.Read().items[p.slots[1]].scores.portion<50);assert(a.s.Read().items[p.slots[1]].score<a.s.Read().items[id2].score)end)
    test("pour stops itself at the brim",function()local a=setup();a.open(0,1);local id=a.cookSoup();assert(a.c("Plate","Soup",{workId=id}));assert(a.point(.5,.5,"Press"));a.tick(3);local p=a.s.Read().participants.owner;assert(p.slots[1]);eq(p.taskId,nil);assert(a.s.Read().items[p.slots[1]].scores.portion<1);eq(a.s.Read().items[id].portions,0)end)
    test("soup bowl serves an order it was not cooked for, once",function()local a=setup();a.open(0,1);local id=a.cookSoup();a.d.StateStore.Commit(nil,function(s)s.items[id].orderIds={};for _,o in pairs(s.orders) do o.workId=nil end;return true end);assert(a.ladle(id));local ok,why,cmd=a.c("Use","Table");assert(ok,why);local gold=a.s.Read().metadata.coins;assert(gold>0);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.coins,gold);eq(a.s.Read().metadata.stats.sold,1)end)
    -- Closing time (2026-11-08): the first request only stops new arrivals; the day closes once every guest has left.
    test("close refuses customers still present",function()local a=setup();a.open(1,0);assert(a.c("Use","Board"));eq(a.s.Read().metadata.closing,true);eq(a.c("Use","Board"),false);eq(a.s.Read().metadata.period,"Business")end)
    test("full day summary and next day retain earnings",function()local a=setup();a.open(1,0);a.cookFish();assert(a.c("Use","Table"));a.tick(8);assert(a.c("Use","Board"));local m=a.s.Read().metadata;eq(m.summary.sales,40);eq(m.summary.sold,1);eq(m.summary.used.Fish,1);assert(a.c("Use","Board"));eq(a.s.Read().metadata.day,2);eq(a.s.Read().metadata.coins,m.coins);eq(a.s.Read().metadata.stats.sold,0)end)
    test("save restore preserves work and prevents old epoch replay",function()local a=setup();a.open(1,0);local ok,why,cmd=a.c("StartCooking","Prep");assert(ok);a.point(.1,.25,"Press");a.point(.5,.25,"Drag");local record=a.s.Export();local b=setup();assert(b.s.Restore(record,"owner"));eq(b.s.Read().metadata.stats.used.Fish,1);eq(b.s.Read().participants.owner.taskId,nil);assert(b.c("Use","Prep"));eq(b.s.Command("owner",cmd),false);eq(b.s.Read().metadata.stats.used.Fish,1)end)
    test("wrong owner and corrupt save are rejected",function()local a=setup();local record=a.s.Export();local b=setup();eq(b.s.Restore(record,"intruder"),false);record.state.metadata.day=-3;eq(b.s.Restore(record,"owner"),false)end)
    test("placement rejects cells outside the hall, the aisle, T1, T2 seats and duplicate debit",function()local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=100;return true end);eq(a.c("PlaceTable",nil,{col=20,row=1,rotation=0}),false);eq(a.c("PlaceTable",nil,{col=5,row=1,rotation=90}),false);eq(a.c("PlaceTable",nil,{col=4,row=4,rotation=0}),false);eq(a.c("PlaceTable",nil,{col=3,row=3,rotation=0}),false);eq(a.c("PlaceTable",nil,{col=6,row=2,rotation=0}),false);eq(a.c("PlaceTable",nil,{col=1.5,row=2,rotation=0}),false);eq(a.c("PlaceTable",nil,{x=4,z=1,rotation=90}),false);local ok,why,cmd=a.c("PlaceTable",nil,{col=9,row=1,rotation=90});assert(ok,why);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.coins,40);eq(#a.s.Read().metadata.tableIds,3);assert(a.c("PlaceTable",nil,{tableId="Table2",col=1,row=2,rotation=0}));eq(a.s.Read().metadata.coins,40);local at=a.s.Read().metadata.layout.Table2;eq(at.col,1);eq(at.row,2);eq(at.x,-12);eq(at.z,-3);eq(a.s.Read().stations.Table2.x,-12)end)
    test("out of range and alien user cannot mutate",function()local a=setup();a.near(false);eq(a.c("Use","Herb1"),false);eq(a.s.Command("alien",{action="Use",target="Herb1",sessionId="session",epoch=1,commandId=1}),false)end)
    test("real JSON round trip keeps judged cuts and cannot judge a cut twice",function()
        local json=require("cjson");local a=setup();a.open(1,0);a.c("StartCooking","Prep");local g=a.d.CRCookingRules.Config.cut
        a.point(.9,.1,"Press");a.point(g.head.x,g.head.y,"Release");a.point(g.belly.x1,g.belly.y,"Press");a.point(.5,g.belly.y,"Drag")
        local record=json.decode(json.encode(a.s.Export()));local b=setup();assert(b.s.Restore(record,"owner"))
        assert(b.c("Use","Prep"));local wid=b.s.Read().participants.owner.workId;local cut=b.s.Read().items[wid].cut
        eq(cut.v,2);eq(cut.step,2);eq(cut.head,100);eq(cut.down,false);eq(cut.path,nil)
        b.point(g.belly.x2,g.belly.y,"Release");eq(b.s.Read().items[wid].cut.belly,nil)
        b.cut(2);eq(b.s.Read().items[wid].stage,"Prepared");assert(math.abs(b.s.Read().items[wid].prepScore-100)<1e-9);eq(b.s.Read().metadata.stats.used.Fish,1)
    end)
    test("legacy line-tracing prep restores as a fresh three-cut prep without a second charge",function()
        local json=require("cjson");local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local id=a.s.Read().participants.owner.workId
        local record=a.s.Export();record.state.items[id].cut={line=2,frontier=.5,good=.6,cuts=1,down=true,travel=1,coverage={["33"]=.02}}
        record.state.items.work99={id="work99",recipeId="HerbGrilledFish",location="Depot",stage="Prepared",prepScore=77,prepared=true,cookId="owner",scores={cut=77},orderIds={},cut={line=4,good=2,coverage={["1"]=.02}}}
        local b=setup();assert(b.s.Restore(json.decode(json.encode(record)),"owner"))
        local cut=b.s.Read().items[id].cut;eq(cut.v,2);eq(cut.step,1);eq(cut.coverage,nil);eq(cut.line,nil)
        eq(b.s.Read().items.work99.prepScore,77);eq(b.s.Read().items.work99.cut,nil)
        assert(b.c("Use","Prep"));eq(b.s.Read().participants.owner.workId,id);b.cut();eq(b.s.Read().items[id].stage,"Prepared");eq(b.s.Read().metadata.stats.used.Fish,1)
    end)
    test("real JSON round trip preserves mature leaf acquisition",function()
        local json=require("cjson");local a=setup();a.d.StateStore.Commit(nil,function(s)s.stations.Herb1.remaining=2;return true end);a.c("Use","Herb1")
        a.point(.48,.7,"Press");a.point(.48,.7,"Release")
        local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"));assert(b.c("Use","Herb1"))
        b.point(.48,.7,"Press");b.point(.48,.7,"Release")
        eq(b.s.Read().participants.owner.bag.Herb,1)
    end)
    test("complete mixed-menu day furniture purchase and JSON restart",function()
        local json=require("cjson");local a=setup();a.open(2,2)
        -- Four dishes of stock (two fish, two soups): guests come as chairs free; cook whatever the guest at the chair ordered.
        for i=1,4 do
            local o
            for _=1,60 do local st=a.s.Read();for _,oid in ipairs(st.metadata.orderIds) do local v=st.orders[oid];if v.state=="Active" and not v.rewarded and not o then o=v end end;if o then break end;a.tick(1) end
            assert(o,"guest "..i)
            if o.recipeId=="HerbGrilledFish" then a.cookFish() else local batch=a.cookSoup();assert(a.ladle(batch)) end
            assert(a.serve());a.tick(8)
        end
        assert(a.c("Use","Board"));local m=a.s.Read().metadata
        eq(m.summary.sold,4);eq(m.summary.completed,4);eq(m.summary.sales,136)
        eq(m.summary.used.Fish,2);eq(m.summary.used.Herb,2);eq(m.summary.used.Clam,2)
        assert(a.c("PlaceTable",nil,{col=9,row=1,rotation=90}));assert(a.c("Use","Board"))
        local before=a.s.Read();local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        local after=b.s.Read();eq(after.metadata.day,2);eq(after.metadata.coins,0)
        assert(b.s.SetBalance(before.metadata.coins));eq(b.s.Read().metadata.coins,before.metadata.coins)
        eq(#after.metadata.tableIds,3);eq(after.metadata.layout.Table3.rotation,90);eq(after.metadata.layout.Table3.col,9);eq(after.metadata.layout.Table3.x,3);eq(after.metadata.layout.Table3.z,-4);eq(after.metadata.layout.Table2.x,-2)
        eq(after.metadata.friendship.penguin1,before.metadata.friendship.penguin1)
    end)

    test("discarded unaffordable work lets guests leave without reward",function()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local id=a.s.Read().participants.owner.workId
        assert(a.c("Discard","Prep",{workId=id}));a.tick(8);assert(a.c("Use","Board"))
        eq(a.s.Read().metadata.coins,0);eq(a.s.Read().metadata.stats.sold,0);eq(a.s.Read().metadata.stats.used.Fish,1)
    end)
    test("placement keeps seat cells free, rotates seats with the table and moves T1 by cells",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=100;return true end)
        local r=a.d.CRCookingRules;local grid=a.d.Layout.grid
        -- T1 seats stand south of it: those cells are taken, and a table on the bottom row has no room for them.
        eq(a.c("PlaceTable",nil,{col=3,row=2,rotation=0}),false)
        eq(a.c("PlaceTable",nil,{tableId="Table",col=3,row=1,rotation=0}),false)
        eq(a.s.Read().metadata.coins,100)
        -- Turned 180 degrees the seats stand north, so the bottom row fits.
        local cells,seats=r.TableCells(grid,1,1,180);eq(#cells,2);eq(#seats,2);eq(seats[1],r.CellIndex(grid,1,2));eq(seats[2],r.CellIndex(grid,2,2))
        eq(r.TableCells(grid,1,1,0),nil)
        -- Moving a table ignores its own cells; the station follows the cell centre.
        assert(a.c("PlaceTable",nil,{tableId="Table",col=2,row=3,rotation=0}))
        local at=a.s.Read().metadata.layout.Table;eq(at.col,2);eq(at.x,-10);eq(at.z,-1);eq(a.s.Read().stations.Table.x,-10)
        eq(a.s.Read().metadata.coins,100)
        local col,row,rotation=r.FirstFree(a.d.Layout,a.s.Read().metadata.layout);eq(col,8);eq(row,2);eq(rotation,0)
    end)
    test("without a Scene hall grid tables keep metre spots and cannot be moved",function()
        local d={};for _,n in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do d[n]=f[n].Create(d) end
        for key,value in pairs(tableMode or {}) do d.CRCookingRules.Config[key]=value end
        d.WorldAdapter={CanReach=function() return true end};d.ServingFactory=f.ServingService
        local s=f.CRCampingSession.Create(d)
        assert(s.Initialize("owner","session",{Table={x=-7,y=0,z=-4},Board={x=2,y=0,z=-2},Depot={x=-1,y=0,z=2}},1))
        local m=s.Read().metadata;eq(m.layout.Table.x,-7);eq(m.layout.Table.col,nil);eq(m.layout.Table2.x,-1);eq(m.layout.Table2.z,-4);eq(s.Read().stations.Table2.x,-1)
        d.StateStore.Commit(nil,function(st)st.metadata.period="Closed";st.metadata.coins=100;return true end)
        local state=s.Read();local ok,why=s.Command("owner",{action="PlaceTable",col=1,row=2,rotation=0,commandId=1,sessionId=state.sessionId,epoch=state.epoch})
        eq(ok,false);eq(why,"PLACEMENT_UNAVAILABLE");eq(s.Read().metadata.coins,100)
    end)
    test("tables can be placed before opening and after closing, never during business",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.coins=100;return true end)
        eq(a.s.Read().metadata.period,"Day")
        assert(a.c("PlaceTable",nil,{tableId="Table2",col=1,row=2,rotation=0}));eq(a.s.Read().metadata.layout.Table2.x,-12)
        assert(a.c("PlaceTable",nil,{col=8,row=3,rotation=0}));eq(a.s.Read().metadata.coins,40);eq(#a.s.Read().metadata.tableIds,3)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Business";return true end)
        local ok,why=a.c("PlaceTable",nil,{tableId="Table2",col=6,row=3,rotation=0});eq(ok,false);eq(why,"BUSINESS_OPEN")
        eq(a.s.Read().metadata.layout.Table2.col,1)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end)
        assert(a.c("PlaceTable",nil,{tableId="Table2",col=6,row=3,rotation=0}));eq(a.s.Read().metadata.layout.Table2.x,-2)
    end)
    test("a resized hall keeps tables at their metre spots, a moved hall keeps their cells",function()
        local json=require("cjson");local a=setup();local record=json.decode(json.encode(a.s.Export()))
        eq(record.state.metadata.layoutGrid.cols,9);eq(record.state.metadata.layoutGrid.rows,4)
        local function restore(box)
            local d={};for _,n in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do d[n]=f[n].Create(d) end
            for key,value in pairs(tableMode or {}) do d.CRCookingRules.Config[key]=value end
            d.WorldAdapter={CanReach=function() return true end};d.ServingFactory=f.ServingService
            d.Layout={grid=d.CRCookingRules.Grid(box),blocked={}}
            local s=f.CRCampingSession.Create(d)
            assert(s.Initialize("owner","session",{Table={x=box.x-3,y=0,z=box.z+1},Board={x=2,y=0,z=-2},Depot={x=-1,y=0,z=2}},1))
            assert(s.Restore(json.decode(json.encode(record)),"owner"));return s.Read().metadata
        end
        -- Enlarged in place (13 x 7 around the old 9 x 4): saved cells would slide 4 m, so metres win.
        local wide=restore({x=-5,y=0,z=-3,sx=26,sz=14})
        eq(wide.layout.Table.x,-8);eq(wide.layout.Table.z,-1);eq(wide.layout.Table.col,5);eq(wide.layout.Table.row,5)
        eq(wide.layout.Table2.x,-2);eq(wide.layout.Table2.col,8);eq(wide.layoutGrid.cols,13);eq(wide.layoutGrid.rows,7)
        -- Same size, whole level moved 40 m east: the cells stay and the metres follow the Scene.
        local moved=restore({x=35,y=0,z=-2,sx=18,sz=8})
        eq(moved.layout.Table.col,3);eq(moved.layout.Table.row,3);eq(moved.layout.Table.x,32);eq(moved.layout.Table2.x,38)
    end)

    test("held fish can be parked, soup started once, and fish retrieved for serving",function()
        local a=setup();a.open(1,1);local dish=a.cookFish()
        local before=a.s.Read().metadata.bin.Clam
        local ok,why=a.c("StartCooking","Soup");eq(ok,false);eq(why,"HANDS_BUSY");eq(a.s.Read().metadata.bin.Clam,before)
        assert(a.c("Use","Depot"));eq(a.s.Read().participants.owner.slots[1],nil);eq(a.s.Read().stations.Depot.itemId,dish)
        local ok,why,cmd=a.c("StartCooking","Soup");assert(ok,why);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.stats.used.Clam,1)
        assert(a.c("Cancel"));assert(a.c("Use","Depot"));eq(a.s.Read().participants.owner.slots[1],dish)
        assert(a.serve());eq(a.s.Read().metadata.stats.sold,1)
        assert(a.c("Use","Soup"));eq(a.s.Read().metadata.stats.used.Clam,1)
    end)
    test("parked completed dish survives JSON restore and serves only once",function()
        local a=setup();a.open(1,1);local dish=a.cookFish();assert(a.c("Use","Depot"))
        local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        eq(b.s.Read().stations.Depot.itemId,dish);assert(b.c("Use","Depot"))
        -- Guests order by taste now, so the fish guest may sit at any chair: serve where that order is.
        local seat;for _,oid in ipairs(b.s.Read().metadata.orderIds) do local o=b.s.Read().orders[oid];if o.recipeId=="HerbGrilledFish" and o.state=="Active" then seat=o.tableId end end
        local ok,why,cmd=b.c("Use",seat);assert(ok,why);assert(b.s.Command("owner",cmd))
        eq(b.s.Read().metadata.stats.sold,1);eq(b.s.Read().participants.owner.slots[1],nil)
        assert(b.c("StartCooking","Soup"));eq(b.s.Read().metadata.stats.used.Clam,1)
    end)
    test("cannot resume plating with another finished dish in hand",function()
        local a=setup();a.open(2,0);local held=a.cookFish();assert(a.c("Use","Depot"))
        assert(a.c("StartCooking","Prep"))
        a.cut()
        assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));local id=a.s.Read().stations.Grill.itemId
        a.grillFor(4.5);assert(a.c("Alternate","Grill",{workId=id,expectedFace=1}));a.grillFor(4.5)
        -- The grilled fish leaves the fire in hand (plating table 2026-11-08), goes onto the plate and gets its herb.
        assert(a.c("FinishCooking","Grill",{workId=id}));eq(a.s.Read().participants.owner.slots[1],id);eq(a.s.Read().items[id].stage,"Grilled")
        assert(a.c("Use","Plate"));assert(a.carry("Herb","Plate"));eq(a.s.Read().items[id].stage,"Plating")
        assert(a.c("Use","Depot"));eq(a.s.Read().participants.owner.slots[1],held)
        local ok,why=a.c("Use","Plate");eq(ok,false);eq(why,"HANDS_BUSY")
        eq(a.s.Read().participants.owner.taskId,nil);eq(a.s.Read().items[id].stage,"Plating")
    end)
    test("leaving mid-ladle keeps every portion and allows a fresh ladle",function()
        local a=setup();a.open(0,1);local id=a.cookSoup();eq(a.s.Read().metadata.stats.completed,1)
        assert(a.c("Plate","Soup",{workId=id}));assert(a.point(.5,.5,"Press"));a.tick(1);assert(a.c("Cancel"))
        local pot=a.s.Read().items[id];eq(pot.stage,"SoupReady");eq(pot.portions,1);eq(pot.pour,0);eq(a.s.Read().participants.owner.slots[1],nil)
        local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        eq(b.s.Read().items[id].portions,1);assert(b.ladle(id));eq(b.s.Read().items[id].portions,0);eq(b.s.Read().metadata.stats.used.Clam,1)
    end)
    test("legacy split pot restores as a full pot ladled per serving",function()
        local a=setup();a.open(0,1);local id=a.cookSoup();local record=a.s.Export()
        local w=record.state.items[id];w.stage="Portion";w.portions=nil;w.liquid=2;w.amounts={1,0,0}
        local b=setup();assert(b.s.Restore(record,"owner"));local pot=b.s.Read().items[id]
        eq(pot.stage,"SoupReady");eq(pot.portions,3);eq(pot.liquid,nil);assert(b.ladle(id));eq(b.s.Read().items[id].portions,2)
    end)
    test("session snapshot never carries money and restore keeps the ledger copy",function()
        local json=require("cjson");local a=setup();assert(a.s.SetBalance(70))
        local record=json.decode(json.encode(a.s.Export()));eq(record.state.metadata.coins,nil)
        local b=setup();assert(b.s.SetBalance(12));assert(b.s.Restore(record,"owner"));eq(b.s.Read().metadata.coins,12)
        record.state.metadata.coins=999;local c=setup();assert(c.s.SetBalance(5));assert(c.s.Restore(record,"owner"));eq(c.s.Read().metadata.coins,5)
    end)
    test("ledger balance rejects negative and fractional values",function()
        local a=setup();eq(a.s.SetBalance(-1),false);eq(a.s.SetBalance(1.5),false);eq(a.s.SetBalance("9"),false);eq(a.s.Read().metadata.coins,0)
    end)
    test("emptied node closes the panel and cannot be reused until it regrows",function()
        local a=setup();a.clam();local p=a.s.Read().participants.owner
        eq(p.taskId,nil);eq(p.farming,nil);eq(a.s.Read().metadata.lastHarvest.node,"Clam1");eq(a.s.Read().stations.Clam1.farm,nil)
        local ok,why=a.c("Use","Clam1");eq(ok,false);eq(why,"NODE_EMPTY");assert(a.c("Use","Clam2"));assert(a.c("Cancel"))
        assert(a.c("Use","Herb2"));local leaf=a.d.CRCookingRules.Config.leaves[1]
        a.point(leaf.x,leaf.y,"Press");assert(a.point(leaf.x,leaf.y,"Release"))
        p=a.s.Read().participants.owner;eq(p.taskId,nil);eq(p.bag.Herb,1);eq(a.s.Read().stations.Herb2.remaining,0)
        eq(a.c("Use","Herb2"),false);eq(a.s.Read().stations.Herb1.remaining,1)
        a.fish();a.fish();a.fish();p=a.s.Read().participants.owner;eq(p.bag.Fish,3);eq(p.taskId,nil)
        eq(a.s.Read().stations.Fish1.remaining,0);eq(a.s.Read().stations.Fish2.remaining,0);eq(a.c("Use","Fish2"),false)
    end)
    test("two-person day keeps the node count and raises each node's share",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.participants.guest={id="guest",connected=true,slots={},bag={Fish=0,Clam=0,Herb=0},served=0};s.metadata.period="Closed";return true end)
        assert(a.c("Use","Board"));local st=a.s.Read().stations;local total={Fish=0,Clam=0,Herb=0}
        for _,k in ipairs({"Fish1","Fish2","Fish3","Clam1","Clam2","Clam3","Herb1","Herb2","Herb3"}) do eq(st[k].remaining,2) end
        for kind,list in pairs(a.d.CRCookingRules.Config.nodes) do if total[kind] then for _,k in ipairs(list) do total[kind]=total[kind]+st[k].remaining end end end
        eq(total.Fish,6);eq(total.Clam,6);eq(total.Herb,6)
        local shares=a.d.CRCookingRules.NodeShares("Fish",1);eq(shares.Fish1,1);eq(shares.Fish2,1);eq(shares.Fish3,1)
    end)
    test("legacy one-node save spreads what was left over the split nodes",function()
        local json=require("cjson");local a=setup();local record=a.s.Export();local st=record.state.stations
        for _,list in pairs(a.d.CRCookingRules.Config.nodes) do for _,k in ipairs(list) do st[k]=nil end end
        st.Fish={id="Fish",kind="Fish",x=17,y=0,z=4,remaining=1}
        st.Clam={id="Clam",kind="Clam",x=10,y=0,z=-5,remaining=3,operator="owner",farm={sand=1,sweeps=4,leaves={false,false,false,false}}}
        st.Herb={id="Herb",kind="Herb",x=-13,y=0,z=0,remaining=0,farm={leaves={["1"]=true,["2"]=false,["3"]=false,["4"]=false}}}
        local p=record.state.participants.owner;p.harvest="Clam";p.taskId="farm9";p.farming={sand=1,sweeps=4,leaves={false,false,false,false}}
        local b=setup();assert(b.s.Restore(json.decode(json.encode(record)),"owner"));local after=b.s.Read();local s2=after.stations
        eq(s2.Fish,nil);eq(s2.Clam,nil);eq(s2.Herb,nil)
        eq(s2.Fish1.remaining,1);eq(s2.Fish2.remaining,0);eq(s2.Clam1.remaining,1);eq(s2.Clam2.remaining,1);eq(s2.Clam3.remaining,1)
        for _,k in ipairs({"Herb1","Herb2","Herb3"}) do eq(s2[k].remaining,0) end
        eq(after.participants.owner.taskId,nil);eq(after.participants.owner.harvest,nil);eq(s2.Clam1.operator,nil);eq(s2.Clam1.farm,nil)
        eq(b.c("Use","Fish2"),false);assert(b.c("Use","Clam3"));assert(b.c("Cancel"));eq(b.c("Use","Herb1"),false)
    end)
    test("harvest stays open at night with what the day left, closed summary blocks it",function()
        local a=setup();a.open(1,0);eq(a.s.Read().metadata.period,"Business");eq(a.s.Read().stations.Herb2.remaining,1)
        assert(a.c("Use","Herb2"));local leaf=a.d.CRCookingRules.Config.leaves[1]
        a.point(leaf.x,leaf.y,"Press");assert(a.point(leaf.x,leaf.y,"Release"))
        local p=a.s.Read().participants.owner;eq(p.bag.Herb,1);eq(p.taskId,nil);eq(a.s.Read().stations.Herb2.remaining,0)
        assert(a.c("Use","Depot"));eq(a.s.Read().metadata.bin.Herb,2)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end)
        local ok,why=a.c("Use","Herb3");eq(ok,false);eq(why,"HARVEST_DAY_ONLY");eq(a.s.Read().stations.Herb3.remaining,1)
    end)
    test("wild nodes regrow one per respawn period day or night, up to their share",function()
        local a=setup();local cfg=a.d.CRCookingRules.Config;eq(cfg.respawnSeconds,30)
        a.clam();eq(a.s.Read().stations.Clam1.remaining,0)
        a.tick(29);eq(a.s.Read().stations.Clam1.remaining,0);eq(a.s.Read().stations.Herb2.regen,nil)
        a.tick(1.5);eq(a.s.Read().stations.Clam1.remaining,1);a.tick(130);eq(a.s.Read().stations.Clam1.remaining,1)
        assert(a.c("Use","Clam1"));assert(a.c("Cancel"))
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Business";s.stations.Fish1.remaining=0;return true end)
        -- A fish spot's share is one since there are three spots (2026-11-09): it regrows to one and stops.
        a.tick(30.5);eq(a.s.Read().stations.Fish1.remaining,1);a.tick(31);eq(a.s.Read().stations.Fish1.remaining,1)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.stations.Herb3.remaining=0;return true end)
        a.tick(31);eq(a.s.Read().stations.Herb3.remaining,0)
    end)
    test("soup pot boils outside the panel and the wash cannot be skipped",function()
        local a=setup();a.open(0,1);assert(a.c("StartCooking","Soup"));local id=a.s.Read().participants.owner.workId
        local ok,why=a.finish();eq(ok,false);eq(why,"WRONG_STAGE")
        local dirt=a.d.CRCookingRules.Config.dirt
        a.point(dirt[1].x,dirt[1].y,"Press");assert(a.point(dirt[1].x,dirt[1].y,"Release"));eq(a.s.Read().items[id].stage,"Wash")
        a.point(dirt[4].x,dirt[4].y,"Press");a.point(dirt[5].x,dirt[5].y,"Drag");a.point(dirt[6].x,dirt[6].y,"Drag");assert(a.point(dirt[6].x,dirt[6].y,"Release"))
        local w=a.s.Read().items[id];eq(w.stage,"Soup");eq(w.scores.wash,50);eq(w.soup.v,3)
        assert(a.c("Cancel"));eq(a.s.Read().items[id].operator,nil);a.tick(2.2);eq(a.s.Read().items[id].soup.phase,"Boil")
        a.tick(30);w=a.s.Read().items[id];eq(w.stage,"SoupReady");eq(w.portions,1);eq(w.scores.stir,0);eq(w.status,"Completed")
        assert(math.abs(w.score-40)<1e-9);eq(a.s.Read().metadata.stats.completed,1)
    end)
    test("full soup flow scores clean wash and calm pot, late reentry costs only that round",function()
        local a=setup();a.open(0,1);local id=a.cookSoup();local w=a.s.Read().items[id]
        eq(w.stage,"SoupReady");eq(w.scores.wash,100);assert(math.abs(w.scores.stir-100)<1e-9);assert(math.abs(w.score-100)<1e-9)
        -- Away from the pot while the first clam opens (cook 3 s): that clam is ladled late and scores less, the others full.
        local b=setup();b.open(0,1);assert(b.c("StartCooking","Soup"));id=b.s.Read().participants.owner.workId;b.wash();assert(b.c("Cancel"))
        b.tick(5);assert(b.c("Use","Soup"));b.stir(id)
        local sp=b.s.Read().items[id].soup;assert(sp.clams[1].score>0 and sp.clams[1].score<100,tostring(sp.clams[1].score));eq(sp.clams[2].score,100)
        assert(b.s.Read().items[id].scores.stir<100)
    end)
    test("legacy 10-second stir and partial wash restore into the new pot steps",function()
        local json=require("cjson");local a=setup();a.open(0,1);assert(a.c("StartCooking","Soup"));local id=a.s.Read().participants.owner.workId
        local record=a.s.Export();local w=record.state.items[id];w.stage="Soup";w.elapsed=4;w.good=3;w.scores={wash=80};w.soup=nil
        local b=setup();assert(b.s.Restore(json.decode(json.encode(record)),"owner"));local pot=b.s.Read().items[id]
        eq(pot.soup.v,3);eq(pot.soup.phase,"Boil");eq(pot.soup.cook,0);eq(pot.elapsed,nil);eq(pot.good,nil);eq(pot.scores.wash,80)
        assert(b.c("Use","Soup"));b.stir(id);pot=b.s.Read().items[id]
        eq(pot.stage,"SoupReady");eq(pot.scores.wash,80);assert(math.abs(pot.scores.stir-100)<1e-9);eq(b.s.Read().metadata.stats.used.Clam,1)
        w.stage="Wash";w.dirt={.5,.3,1,0,0,0};w.washPointer={x=.1,y=.4}
        local e=setup();assert(e.s.Restore(json.decode(json.encode(record)),"owner"));pot=e.s.Read().items[id]
        eq(pot.stage,"Wash");eq(pot.washPointer,nil);for i=1,6 do eq(pot.dirt[i],0) end
        assert(e.c("Use","Soup"));e.wash();eq(e.s.Read().items[id].stage,"Soup");eq(e.s.Read().items[id].scores.wash,100)
    end)
    test("JSON round trip mid boil-up keeps finished rounds and gives the open round back",function()
        -- Since 2026-11-08: a save after the first clam is out keeps that clam and the fire; the rest finishes after the restore.
        local json=require("cjson");local a=setup();a.open(0,1);assert(a.c("StartCooking","Soup"));local id=a.s.Read().participants.owner.workId
        a.wash();a.point(.3,.1,"Press");a.point(.6,.1,"Drag");a.point(.6,.1,"Release")
        a.stir(id,function(v) return (v.soup.taken or 0)>=1 end);eq(a.s.Read().items[id].soup.phase,"Boil")
        local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"));local sp=b.s.Read().items[id].soup
        eq(sp.taken,1);eq(sp.clams[1].score,100);eq(sp.sliding,false);assert(math.abs(sp.fire-.6)<1e-9)
        assert(b.c("Use","Soup"));b.stir(id);local pot=b.s.Read().items[id];eq(pot.stage,"SoupReady");assert(math.abs(pot.scores.stir-100)<1e-9)
    end)
    test("legacy clam sweeps and herb drag state restore into the new tap steps",function()
        local json=require("cjson");local a=setup();local record=a.s.Export();local st=record.state.stations
        st.Clam1.farm={sand=.5,sweeps=2,travel=.1,direction=1,completedDirection=1,lastX=.3,lastY=.5,down=true,status="Interrupted",leaves={false,false,false,false}}
        st.Clam2.farm={sand=1,sweeps=4,dragging=true,moved=true,clamX=.6,clamY=.4,leaves={false,false,false,false}}
        st.Herb1.farm={leaves={["1"]=true,["2"]=false,["3"]=false,["4"]=false},dragging=true,leaf=2,leafX=.5,leafY=.5,moved=true}
        local b=setup();assert(b.s.Restore(json.decode(json.encode(record)),"owner"));local s2=b.s.Read().stations
        local c1,c2,h1=s2.Clam1.farm,s2.Clam2.farm,s2.Herb1.farm
        eq(c1.step,"Sweep");assert(math.abs(c1.swept-.5*b.d.CRCookingRules.Config.clam.sweepPath)<1e-9);eq(c1.sand,.5)
        eq(c1.sweeps,nil);eq(c1.travel,nil);eq(c1.direction,nil);eq(c1.completedDirection,nil);eq(c1.lastX,nil);eq(c1.down,false)
        eq(c2.step,"Pop");eq(c2.dragging,nil);eq(c2.moved,nil);eq(c2.clamX,nil);eq(c2.sweeps,nil)
        eq(h1.leaves[1],true);eq(h1.leaves[2],false);eq(h1.leaf,nil);eq(h1.dragging,nil);eq(h1.leafX,nil);eq(h1.moved,nil)
        assert(b.c("Use","Clam2"));assert(b.point(.42,.5,"Press"));assert(b.point(.42,.5,"Release"));eq(b.s.Read().participants.owner.bag.Clam,1)
        assert(b.c("Use","Clam1"));b.point(.15,.5,"Press");b.sweep(.15,.45);eq(b.s.Read().participants.owner.farming.step,"Pop");assert(b.c("Cancel"))
        local leaves=b.d.CRCookingRules.Config.leaves;assert(b.c("Use","Herb1"))
        b.point(leaves[1].x,leaves[1].y,"Press");b.point(leaves[1].x,leaves[1].y,"Release");eq(b.s.Read().participants.owner.bag.Herb,0)
        b.point(leaves[2].x,leaves[2].y,"Press");assert(b.point(leaves[2].x,leaves[2].y,"Release"));eq(b.s.Read().participants.owner.bag.Herb,1)
    end)
    -- GDD V4 0.7 (2026-11-03): E1 tables, L9 guests, E3 seats, E5 menu slots, E2 daily regrowth cap.
    test("basic T1 and T2, bought tables cost 60 then 96 and stop at four",function()
        local a=setup();local r=a.d.CRCookingRules;eq(r.TableCost(2),60);eq(r.TableCost(3),96);eq(r.TableCost(4),nil)
        local m=a.s.Read().metadata;eq(#m.tableIds,2);eq(m.tableIds[2],"Table2");eq(m.layout.Table2.x,-2);eq(m.layout.Table2.z,-1);eq(m.layout.Table2.rotation,0);eq(a.s.Read().stations.Table2.kind,"Table")
        -- T1 snaps from its Scene anchor to cells 3-4 of row 3; T2 sits three columns east of it.
        eq(m.layout.Table.col,3);eq(m.layout.Table.row,3);eq(m.layout.Table.x,-8);eq(m.layout.Table2.col,6);eq(m.layout.Table2.row,3)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=200;return true end)
        assert(a.c("PlaceTable",nil,{col=8,row=3,rotation=0}));eq(a.s.Read().metadata.coins,140);eq(a.s.Read().metadata.tableIds[3],"Table3")
        -- The chair cap (two basic + one to buy, 2026-11-08) holds the fourth until a star reward raises it.
        local ok,why=a.c("PlaceTable",nil,{col=1,row=3,rotation=0});eq(ok,false);eq(why,"TABLE_LIMIT")
        a.d.StateStore.Commit(nil,function(s)s.metadata.rep.perks.tables=1;return true end)
        assert(a.c("PlaceTable",nil,{col=1,row=3,rotation=0}));eq(a.s.Read().metadata.coins,44);eq(a.s.Read().metadata.tableIds[4],"Table4")
        local ok,why=a.c("PlaceTable",nil,{col=1,row=1,rotation=180});eq(ok,false);eq(why,"TABLE_LIMIT");eq(a.s.Read().metadata.coins,44)
    end)
    test("guests per day follow 3 per person plus extra tables and terraces",function()
        local a=setup();local r=a.d.CRCookingRules
        eq(r.GuestCount(1,2,0),4);eq(r.GuestCount(2,2,0),7);eq(r.GuestCount(4,2,0),13);eq(r.GuestCount(1,4,1),8);eq(r.GuestCount(1,1,0),3)
        -- GuestCount is the menu board forecast only since 2026-11-08: opening seats one guest per chair (two here).
        a.open(3,1);eq(#a.s.Read().metadata.orderIds,2)
    end)
    test("guests line up, fill free tables one at a time and the next walks in when one leaves",function()
        -- One dish on the menu (soup, one bowl per clam, three clams); two chairs, so two guests come at opening.
        local a=setup();local cfg=a.d.CRCookingRules.Config
        for i=1,3 do a.clam() end;a.c("Use","Depot")
        assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("Use","Board"))
        eq(#a.s.Read().metadata.orderIds,2)
        local function guest(i) return a.s.Read().orders[a.s.Read().metadata.orderIds[i]] end
        -- Opening: only the head of the line walks in; the other waits at the entry.
        eq(guest(1).customerState,"Entering");eq(guest(1).tableId,"Table");eq(guest(1).seat,1)
        eq(guest(2).customerState,"Queued");eq(guest(2).tableId,"Queue")
        -- The second guest follows entryGap later and takes the other (empty) table, not the free chair.
        a.tick(cfg.entryGap-.2);eq(guest(2).customerState,"Queued")
        a.tick(.4);eq(guest(2).tableId,"Table2");eq(guest(2).seat,1)
        -- Both chairs taken: nobody new comes however long the gap (guest flow 2026-11-08).
        a.tick(cfg.arrivalGap+2);eq(#a.s.Read().metadata.orderIds,2)
        -- Serving guest 2: the chair is free the moment the guest starts leaving, and the next guest comes within a gap.
        local batch=a.cookSoup();assert(a.ladle(batch));assert(a.c("Use","Table2"))
        eq(guest(2).rewarded,true);eq(guest(1).rewarded,nil)
        a.tick(cfg.eatSeconds+1-.2);eq(guest(2).customerState,"Paying");eq(#a.s.Read().metadata.orderIds,2)
        a.tick(.4);eq(guest(2).customerState,"Leaving")
        a.tick(cfg.arrivalGap+.2);eq(#a.s.Read().metadata.orderIds,3);a.tick(cfg.entryGap+.2);eq(guest(3).tableId,"Table2")
    end)
    test("legacy one-table save gains the basic T2 and a bought T2 keeps its spot",function()
        local json=require("cjson");local a=setup();local record=json.decode(json.encode(a.s.Export()))
        record.state.metadata.tableIds={"Table"};record.state.metadata.layout.Table2=nil;record.state.stations.Table2=nil;record.state.metadata.menuSlots=nil
        local b=setup();assert(b.s.Restore(record,"owner"));local m=b.s.Read().metadata
        eq(#m.tableIds,2);eq(m.tableIds[2],"Table2");eq(m.layout.Table2.x,-2);eq(m.menuSlots,2);assert(b.s.Read().stations.Table2)
        -- A save from before the cell grid holds metres: the table lands on the nearest cell spot.
        local bought=json.decode(json.encode(a.s.Export()));bought.state.metadata.layout.Table2={x=2,z=-1,rotation=0};bought.state.stations.Table2.x=2;bought.state.stations.Table2.z=-1
        local c2=setup();assert(c2.s.Restore(bought,"owner"));local t2=c2.s.Read().metadata.layout.Table2
        eq(t2.x,2);eq(t2.col,8);eq(t2.row,3);eq(c2.s.Read().stations.Table2.x,2);eq(#c2.s.Read().metadata.tableIds,2)
        -- An old spot that overlaps T1 in the cell model moves to the first free spot instead.
        local clash=json.decode(json.encode(a.s.Export()));clash.state.metadata.layout.Table2={x=-8,z=0,rotation=0}
        local c3=setup();assert(c3.s.Restore(clash,"owner"));local moved=c3.s.Read().metadata.layout.Table2
        eq(moved.col,1);eq(moved.row,2);eq(moved.x,-12);eq(c3.s.Read().stations.Table2.x,-12)
        -- A saved cell wins over stale metres: the Scene grid decides where that cell is.
        local cells=json.decode(json.encode(a.s.Export()));cells.state.metadata.layout.Table2={col=8,row=3,rotation=0,x=99,z=99}
        local c4=setup();assert(c4.s.Restore(cells,"owner"));eq(c4.s.Read().metadata.layout.Table2.x,2);eq(c4.s.Read().stations.Table2.z,-1)
    end)
    test("restore takes cooking station spots from the scene and adds a missing kettle",function()
        local json=require("cjson");local a=setup();local record=json.decode(json.encode(a.s.Export()))
        record.state.stations.Prep.x=-6.3;record.state.stations.Prep.z=4.3;record.state.stations.Kettle=nil
        local b=setup();assert(b.s.Restore(record,"owner"));local st=b.s.Read().stations
        eq(st.Prep.x,-9);eq(st.Prep.z,5);assert(st.Kettle);eq(st.Kettle.x,1);eq(st.Kettle.kind,"Kettle")
    end)
    test("menu board holds menuSlots dishes and refuses a third registration",function()
        local a=setup();eq(a.s.Read().metadata.menuSlots,2)
        a.d.StateStore.Commit(nil,function(s)s.metadata.menuSlots=1;return true end)
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));local ok,why=a.c("RegisterMenu","Board",{ingredients={Clam=1}});eq(ok,false);eq(why,"MENU_SLOTS_FULL")
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}))
        a.d.StateStore.Commit(nil,function(s)s.metadata.menuSlots=2;return true end);assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}))
        -- The soup is one clam a bowl now: the old three-clam mix is no recipe.
        ok,why=a.c("RegisterMenu","Board",{ingredients={Clam=3}});eq(ok,false);eq(why,"UNKNOWN_RECIPE")
    end)
    test("a wild node regrows at most three per day for one player and resets next day",function()
        local a=setup();a.clam();eq(a.s.Read().stations.Clam1.remaining,0)
        a.tick(30.5);eq(a.s.Read().stations.Clam1.remaining,1);eq(a.s.Read().stations.Clam1.regrown,1)
        a.clam();eq(a.s.Read().stations.Clam1.remaining,0);a.tick(30.5);eq(a.s.Read().stations.Clam1.remaining,1);eq(a.s.Read().stations.Clam1.regrown,2)
        a.clam();eq(a.s.Read().stations.Clam1.remaining,0);a.tick(30.5);eq(a.s.Read().stations.Clam1.remaining,1);eq(a.s.Read().stations.Clam1.regrown,3)
        a.clam();eq(a.s.Read().stations.Clam1.remaining,0);a.tick(200);eq(a.s.Read().stations.Clam1.remaining,0);eq(a.s.Read().stations.Clam1.regen,nil)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(a.c("Use","Board"))
        eq(a.s.Read().stations.Clam1.remaining,1);eq(a.s.Read().stations.Clam1.regrown,0);a.clam();a.tick(30.5);eq(a.s.Read().stations.Clam1.remaining,1)
    end)
    -- Random spawn (user request 2026-11-08): wild nodes stand on distinct Scene candidate spots, an emptied node
    -- regrows on a spot no other node holds and not the one it left, and a save keeps every node's spot.
    test("wild nodes take distinct candidate spots, regrow on a new one and keep it through a save",function()
        local spots={Clam={{x=1,y=0,z=1},{x=2,y=0,z=2},{x=3,y=0,z=3},{x=4,y=0,z=4}},Fish={{x=20,y=-1,z=0},{x=21,y=-1,z=0},{x=22,y=-1,z=0}},Herb={{x=-10,y=0,z=0},{x=-11,y=0,z=0},{x=-12,y=0,z=0},{x=-13,y=0,z=0}}}
        local a=setup({spawns=spots});local st=a.s.Read().stations
        for kind,list in pairs(a.d.CRCookingRules.Config.nodes) do if spots[kind] then
            local seen={}
            for _,key in ipairs(list) do
                local n=st[key];assert(n.spot and spots[kind][n.spot],key.." has no spot");assert(not seen[n.spot],key.." shares a spot");seen[n.spot]=true
                eq(n.x,spots[kind][n.spot].x);eq(n.z,spots[kind][n.spot].z)
            end
        end end
        local left=st.Clam1.spot
        a.clam();eq(a.s.Read().stations.Clam1.remaining,0);eq(a.s.Read().stations.Clam1.spot,left)
        a.tick(60.5);st=a.s.Read().stations;local now=st.Clam1
        eq(now.remaining,1);assert(now.spot~=left,"regrew where it was emptied");assert(now.spot~=st.Clam2.spot and now.spot~=st.Clam3.spot,"regrew on a taken spot")
        eq(now.x,spots.Clam[now.spot].x)
        local b=setup({spawns=spots});assert(b.s.Restore(a.s.Export(),"owner"))
        for _,key in ipairs({"Clam1","Clam2","Clam3","Fish1","Herb2"}) do eq(b.s.Read().stations[key].spot,st[key].spot);eq(b.s.Read().stations[key].x,st[key].x) end
        -- Without candidates (an older Scene) the nodes keep their anchors.
        local c=setup();eq(c.s.Read().stations.Clam1.spot,nil);eq(c.s.Read().stations.Clam1.x,10)
    end)
    -- Herb tea (17 5.1/5.2): one herb, steep, strain in the colour band, pour one cup at 12 G (one cup per herb since 2026-11-08).
    local function teaSetup(coins)
        -- Herb tea is a star-2 reward since 2026-11-08; the tea tests start with it unlocked.
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.day=2;s.metadata.rep.perks.recipes.HerbTea=true;return true end);a.herb();a.herb();a.c("Use","Depot")
        assert(a.c("RegisterMenu","Board",{ingredients={Herb=1}}));assert(a.c("Use","Board"));a.tick(6)
        assert(a.c("StartCooking","Kettle"));return a,a.s.Read().participants.owner.workId
    end
    local function cup(a,id) assert(a.c("Plate","Kettle",{workId=id}));assert(a.point(.5,.5,"Press"));a.tick(1.7);return a.point(.5,.5,"Release") end
    test("herb tea steeps on its own, the strainer tap in the band ends it and each herb pours one cup for one guest",function()
        local a,id=teaSetup();local st=a.s.Read()
        eq(#st.metadata.orderIds,2);eq(st.orders[st.metadata.orderIds[1]].recipeId,"HerbTea");eq(st.metadata.bin.Herb,1);eq(st.metadata.stats.used.Herb,1)
        eq(st.items[id].stage,"Steep");eq(st.items[id].location,"Kettle");eq(st.items[id].yield,1)
        a.c("Cancel");a.tick(6);st=a.s.Read();eq(st.items[id].stage,"Steep");assert(st.items[id].steep>=5.9 and st.items[id].steep<=6.3,st.items[id].steep)
        assert(a.c("Use","Kettle"));assert(a.point(.5,.5,"Press"));assert(a.point(.5,.5,"Release"))
        st=a.s.Read();eq(st.items[id].stage,"TeaReady");eq(st.items[id].portions,1);eq(st.items[id].scores.steep,100);eq(st.metadata.stats.completed,1);eq(st.participants.owner.taskId,nil)
        assert(cup(a,id));local held=a.s.Read().participants.owner.slots[1];eq(a.s.Read().items[held].recipeId,"HerbTea");assert(a.s.Read().items[held].score>=90)
        assert(a.serve());st=a.s.Read();eq(st.metadata.coins,15);eq(st.metadata.stats.sold,1);eq(st.stations.Kettle.itemId,nil);eq(st.items[id].location,"Consumed")
        local ok,why=a.raw("Use","Kettle");eq(ok,false);eq(why,"SELECT_MATERIALS")
        -- The second herb brews the second guest's cup.
        assert(a.c("StartCooking","Kettle"));local id2=a.s.Read().participants.owner.workId;assert(id2~=id);eq(a.s.Read().metadata.bin.Herb,0);a.tick(6)
        assert(a.point(.5,.5,"Press"));assert(a.point(.5,.5,"Release"));eq(a.s.Read().items[id2].stage,"TeaReady")
        assert(cup(a,id2));assert(a.serve());st=a.s.Read();eq(st.metadata.coins,30);eq(st.metadata.stats.sold,2);eq(st.metadata.stats.used.Herb,2)
    end)
    test("tea strained early or late scores low and the first second is not a tap",function()
        local a,id=teaSetup();a.tick(.5);assert(a.point(.5,.5,"Press"));assert(a.point(.5,.5,"Release"));eq(a.s.Read().items[id].stage,"Steep")
        a.tick(3.5);assert(a.point(.5,.5,"Press"));assert(a.point(.5,.5,"Release"));eq(a.s.Read().items[id].stage,"TeaReady");eq(a.s.Read().items[id].scores.steep,0);eq(a.s.Read().items[id].score,40)
        local b,id2=teaSetup();b.tick(9.2);assert(b.point(.5,.5,"Press"));assert(b.point(.5,.5,"Release"));eq(b.s.Read().items[id2].scores.steep,0)
        local d1=setup();d1.herb();d1.c("Use","Depot");local ok,why=d1.c("RegisterMenu","Board",{ingredients={Herb=1}});eq(ok,false);eq(why,"RECIPE_LOCKED")
        local r=a.d.CRCookingRules;eq(r.SteepScore(6),100);eq(r.SteepScore(4.75),50);eq(r.SteepScore(7.75),50);eq(r.SteepPhase(5),"Early");eq(r.SteepPhase(7),"Late");eq(r.RecipeFor({Herb=1}),"HerbTea");eq(r.RecipeFor({Herb=2}),nil)
    end)
    -- 2026-11-10: menu board slots open with reputation stars (2 -> 3 at star 2, 4 at star 3), no purchase.
    test("menu board slots open with stars 2 and 3, stop at four, and a save at star 3 migrates",function()
        local a=setup();local r=a.d.CRCookingRules
        eq(r.MenuSlotsFor(1),2);eq(r.MenuSlotsFor(2),3);eq(r.MenuSlotsFor(3),4);eq(r.MenuSlotsFor(5),4)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=500;return true end)
        local ok,why=a.c("BuyMenuSlot");eq(ok,false);eq(a.s.Read().metadata.menuSlots,2);eq(a.s.Read().metadata.coins,500)
        local json=require("cjson");local record=json.decode(json.encode(a.s.Export()))
        record.state.metadata.rep.star=3;record.state.metadata.menuSlots=2
        local b=setup();assert(b.s.Restore(record,"owner"));eq(b.s.Read().metadata.menuSlots,4)
    end)
    test("three registered dishes: guests order by taste within the stock and the same day replays the same orders",function()
        local function day()
            local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.menuSlots=3;s.metadata.day=2;s.metadata.rep.perks.recipes.HerbTea=true;return true end)
            a.fish();a.herb();a.herb();for i=1,3 do a.clam() end;a.c("Use","Depot")
            assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Herb=1}}))
            assert(a.c("Use","Board"))
            -- Guests keep coming (2026-11-08): free both chairs and wait a gap four times for six guests in all.
            for _=1,4 do a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Exited" end;return true end);a.tick(a.d.CRCookingRules.Config.arrivalGap+.2) end
            return a
        end
        local a=day();local st=a.s.Read();local cfg=a.d.CRCookingRules.Config
        -- Stock: 1 grilled fish, 3 soups, 2 cups of tea: six guests, the last one finds the stock gone.
        eq(#st.metadata.orderIds,6);a.tick(cfg.arrivalGap+.2);eq(#a.s.Read().metadata.orderIds,6)
        local count,got={},{}
        for i,oid in ipairs(st.metadata.orderIds) do
            local o=st.orders[oid];local types=a.d.CRCookingRules.GuestList(1);local guest=types[(i-1)%#types+1]
            got[i]=o.recipeId;count[o.recipeId]=(count[o.recipeId] or 0)+1
            -- Each guest is the type whose turn it is, and the taste bonus goes only to that type's favourite.
            eq(o.customerId,guest.id);eq(o.preferred,o.recipeId==guest.likes[1])
        end
        assert((count.HerbGrilledFish or 0)<=1);assert((count.ClamSoup or 0)<=3);assert((count.HerbTea or 0)<=2)
        local again=day().s.Read();for i,oid in ipairs(again.metadata.orderIds) do eq(again.orders[oid].recipeId,got[i]) end
    end)
    test("settlement pocket pays the participation reward once and keeps it apart from the safe",function()
        local r=setup().d.CRCookingRules
        eq(r.ParticipationReward(40,1,3),19);eq(r.ParticipationReward(40,1,2),0);eq(r.ParticipationReward(40,0,5),0);eq(r.ParticipationReward(500,1,3),60)
        local a=setup();a.open(1,0);a.cookFish();assert(a.c("Use","Table"));a.tick(8)
        local p=a.s.Read().participants.owner;eq(p.events,3);eq(p.servedToday,1)
        assert(a.c("Use","Board"));local m=a.s.Read().metadata;eq(m.period,"Closed")
        eq(m.summary.guests.served,1);eq(m.summary.guests.left,0);eq(m.summary.pocket.owner.amount,19);eq(m.summary.pocket.owner.base,15);eq(m.summary.pocket.owner.bonus,4);eq(m.summary.pocket.owner.eligible,true)
        eq(#m.walletPending,1);eq(m.walletPending[1].amount,19);eq(m.walletPending[1].userId,"owner");assert(m.walletPending[1].id:find(":reward"));eq(m.wallet,19);eq(m.coins,50)
        local json=require("cjson");local record=json.decode(json.encode(a.s.Export()));eq(record.state.metadata.wallet,nil);eq(#record.state.metadata.walletPending,1)
        local b=setup();assert(b.s.SetWallet(5));assert(b.s.Restore(record,"owner"));eq(b.s.Read().metadata.wallet,5);eq(#b.s.Read().metadata.walletPending,1)
        assert(a.s.ConfirmWallet({m.walletPending[1].id},19));eq(#a.s.Read().metadata.walletPending,0);eq(a.s.Read().metadata.wallet,19)
        assert(a.c("Use","Board"));p=a.s.Read().participants.owner;eq(p.events,0);eq(p.servedToday,0);eq(a.s.Read().metadata.day,2)
        eq(a.s.SetWallet(-1),false);eq(a.s.SetWallet(2.5),false)
    end)
    test("movable stations settle on cells, move by PlaceTable and keep their spot through a save",function()
        local extra={movable={Fire=true,Kettle=true,Soup=true},stations={Fire={x=1.4,y=0,z=.6},Kettle={x=3,y=0,z=1}}}
        local a=setup(extra);local r=a.d.CRCookingRules;local st=a.s.Read()
        -- Inside the hall a movable station snaps to its cell; outside it (Soup) it keeps the Scene spot.
        eq(st.metadata.layout.Fire.col,8);eq(st.metadata.layout.Fire.row,4);eq(st.stations.Fire.x,1);eq(st.stations.Fire.z,1)
        eq(st.metadata.layout.Soup,nil);eq(st.stations.Soup.z,5)
        -- One cell and no seat cells.
        local cells,seats=r.TableCells(a.d.Layout.grid,8,4,0,"Fire");eq(#cells,1);eq(#seats,0)
        -- A cell another piece uses, the aisle and a table are refused; Prep is not movable in this Scene.
        eq(a.c("PlaceTable",nil,{tableId="Fire",col=9,row=4,rotation=0}),false)
        eq(a.c("PlaceTable",nil,{tableId="Fire",col=5,row=1,rotation=0}),false)
        eq(a.c("PlaceTable",nil,{tableId="Fire",col=3,row=3,rotation=0}),false)
        local ok,why=a.c("PlaceTable",nil,{tableId="Prep",col=1,row=1,rotation=0});eq(ok,false);eq(why,"UNKNOWN_TABLE")
        -- Soup comes into the hall for free and its station follows the cell centre.
        assert(a.c("PlaceTable",nil,{tableId="Soup",col=1,row=4,rotation=90}))
        st=a.s.Read();eq(st.stations.Soup.x,-13);eq(st.stations.Soup.z,1);eq(st.metadata.layout.Soup.rotation,90);eq(st.metadata.coins,0)
        -- A table whose seat would stand on it is refused.
        eq(a.c("PlaceTable",nil,{tableId="Table",col=1,row=3,rotation=180}),false)
        -- The spot survives a JSON save; a Scene that cannot move the station puts it back.
        local json=require("cjson");local record=json.decode(json.encode(a.s.Export()))
        local b=setup(extra);assert(b.s.Restore(record,"owner"))
        eq(b.s.Read().stations.Soup.x,-13);eq(b.s.Read().metadata.layout.Soup.col,1);eq(b.s.Read().metadata.layout.Fire.col,8)
        local plain=setup();assert(plain.s.Restore(record,"owner"))
        eq(plain.s.Read().metadata.layout.Soup,nil);eq(plain.s.Read().stations.Soup.z,5);eq(plain.s.Read().stations.Fire,nil)
        -- Business hours lock every piece.
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Business";return true end)
        ok,why=a.c("PlaceTable",nil,{tableId="Fire",col=1,row=1,rotation=0});eq(ok,false);eq(why,"BUSINESS_OPEN")
    end)
    -- Ingredient boxes are retired (2026-11-08): a save that still holds them comes back without them and keeps every ingredient.
    test("a save holding ingredient boxes restores with no box stations and the bin total kept",function()
        local a=setup();for i=1,3 do a.clam() end;a.herb();a.c("Use","Depot")
        local json=require("cjson");local record=json.decode(json.encode(a.s.Export()));local saved=record.state
        -- The box build kept the bin as the sum of its boxes and could park stock as reserved.
        saved.stations.Box1={id="Box1",kind="Box",x=3,y=0,z=1,item="Clam",count=3};saved.stations.Box2={id="Box2",kind="Box",x=3,y=0,z=-1,item="Herb",count=1}
        saved.metadata.layout.Box1={col=9,row=4,rotation=0,x=3,z=1};saved.metadata.reserved={Fish=0,Clam=0,Herb=1}
        local b=setup();assert(b.s.Restore(json.decode(json.encode(record)),"owner"));local st=b.s.Read()
        for key in pairs(st.stations) do assert(not key:match("^Box"),key) end
        eq(st.metadata.layout.Box1,nil);eq(st.metadata.bin.Clam,3);eq(st.metadata.bin.Herb,2);eq(st.metadata.reserved.Herb,0)
        -- The Depot hands the stock out again, one at a time.
        assert(b.c("TakeIngredient","Depot",{item="Clam"}));eq(b.s.Read().participants.owner.carry,"Clam");eq(b.s.Read().metadata.bin.Clam,2)
    end)
    -- Carrying ingredients (2026-11-08): one in hand from the Depot bin, loaded on its station, used when cooking starts.
    -- total = bin + carried + loaded + used today; no command may change it.
    local function total(st,item)
        local n=st.metadata.bin[item]+st.metadata.stats.used[item]
        for _,p in pairs(st.participants) do if p.carry==item then n=n+1 end end
        for _,station in pairs(st.stations) do n=n+((station.loaded or {})[item] or 0) end
        return n
    end
    test("an ingredient is taken from the bin, loaded on its station and used when cooking starts",function()
        local a=setup();a.open(1,0);local st=a.s.Read();eq(st.metadata.bin.Fish,1);eq(st.metadata.bin.Herb,1)
        assert(a.c("TakeIngredient","Depot",{item="Fish"}));st=a.s.Read();eq(st.metadata.bin.Fish,0);eq(st.participants.owner.carry,"Fish")
        assert(a.c("Use","Prep"));st=a.s.Read();eq(st.participants.owner.carry,nil);eq(st.stations.Prep.loaded.Fish,1);eq(st.metadata.stats.used.Fish,0)
        -- The herb belongs to the plating table (2026-11-08): the board refuses it and the fish alone starts the dish.
        local ok,why=a.carry("Herb","Prep");eq(ok,false);eq(why,"WRONG_INGREDIENT");st=a.s.Read();eq(st.metadata.bin.Herb,1)
        assert(a.raw("StartCooking","Prep"));st=a.s.Read()
        eq(st.stations.Prep.loaded.Fish,0);eq(st.stations.Prep.loaded.Herb,nil);eq(#st.stations.Prep.loadOrder,0)
        eq(st.metadata.stats.used.Fish,1);eq(st.metadata.stats.used.Herb,0);eq(st.metadata.bin.Fish,0);eq(st.items[st.participants.owner.workId].stage,"Cut")
    end)
    test("ingredients left in the bin or half loaded never start cooking",function()
        local a=setup({noPlate=true});a.open(1,0)
        local ok,why=a.raw("StartCooking","Prep");eq(ok,false);eq(why,"MATERIALS_MISSING");eq(a.s.Read().stations.Prep.itemId,nil);eq(a.s.Read().metadata.bin.Fish,1)
        assert(a.carry("Fish","Prep"));ok,why=a.raw("StartCooking","Prep");eq(ok,false);eq(why,"MATERIALS_MISSING")
        local st=a.s.Read();eq(st.stations.Prep.loaded.Fish,1);eq(st.stations.Prep.itemId,nil);eq(st.metadata.stats.used.Fish,0);eq(st.metadata.bin.Herb,1)
    end)
    test("an ingredient loads only on a station whose recipe needs it, once per need",function()
        local a=setup();a.open(0,2);assert(a.c("TakeIngredient","Depot",{item="Clam"}))
        local ok,why=a.c("Use","Prep");eq(ok,false);eq(why,"WRONG_INGREDIENT")
        ok,why=a.c("Use","Kettle");eq(ok,false);eq(why,"WRONG_INGREDIENT");eq(a.s.Read().participants.owner.carry,"Clam")
        assert(a.c("Use","Soup"));assert(a.c("TakeIngredient","Depot",{item="Clam"}))
        ok,why=a.c("Use","Soup");eq(ok,false);eq(why,"INGREDIENT_LOADED");eq(a.s.Read().stations.Soup.loaded.Clam,1)
        -- The Depot takes a carried ingredient back.
        assert(a.c("Use","Depot"));local st=a.s.Read();eq(st.participants.owner.carry,nil);eq(st.metadata.bin.Clam,1)
    end)
    test("one ingredient in hand: a second take, harvest and unloading are refused, and leaving returns it",function()
        local a=setup();a.open(1,1);assert(a.c("TakeIngredient","Depot",{item="Fish"}))
        local ok,why=a.c("TakeIngredient","Depot",{item="Herb"});eq(ok,false);eq(why,"HANDS_BUSY");eq(a.s.Read().metadata.bin.Herb,1)
        eq(a.s.Read().stations.Herb2.remaining,1);ok,why=a.c("Use","Herb2");eq(ok,false);eq(why,"HANDS_BUSY")
        ok,why=a.c("UnloadIngredient","Soup");eq(ok,false);eq(why,"HANDS_BUSY")
        eq(a.s.Read().metadata.bin.Fish,0);assert(a.s.Disconnect("owner"));local st=a.s.Read();eq(st.participants.owner.carry,nil);eq(st.metadata.bin.Fish,1)
    end)
    test("stations can be loaded before opening, cooking waits for business and the loaded stock counts at opening",function()
        local a=setup();a.fish();a.herb();a.c("Use","Depot");assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));eq(a.s.Read().metadata.period,"Prepare")
        assert(a.carry("Fish","Prep"))
        local ok,why=a.raw("StartCooking","Prep");eq(ok,false);eq(why,"BUSINESS_REQUIRED")
        local st=a.s.Read();eq(st.metadata.bin.Fish,0);eq(st.metadata.bin.Herb,1);eq(st.stations.Prep.loaded.Fish,1)
        -- The bin is empty, yet the loaded fish brings its guest.
        assert(a.c("Use","Board"));st=a.s.Read();eq(st.metadata.period,"Business");eq(#st.metadata.orderIds,1)
        assert(a.raw("StartCooking","Prep"));eq(a.s.Read().metadata.stats.used.Fish,1)
    end)
    test("unloading takes the last loaded ingredient back into the hand",function()
        local a=setup({noPlate=true});a.open(1,0);assert(a.carry("Fish","Prep"));assert(a.carry("Herb","Prep"))
        assert(a.c("UnloadIngredient","Prep"));local st=a.s.Read();eq(st.participants.owner.carry,"Herb");eq(st.stations.Prep.loaded.Herb,0);eq(st.stations.Prep.loaded.Fish,1)
        assert(a.c("Use","Depot"));eq(a.s.Read().metadata.bin.Herb,1)
        assert(a.c("UnloadIngredient","Prep"));eq(a.s.Read().participants.owner.carry,"Fish");assert(a.c("Use","Depot"))
        local ok,why=a.c("UnloadIngredient","Prep");eq(ok,false);eq(why,"NOTHING_LOADED");st=a.s.Read();eq(st.metadata.bin.Fish,1);eq(st.metadata.bin.Herb,1)
    end)
    test("loaded ingredients with no guest waiting for that dish stay on the station",function()
        local a=setup();a.fish();a.herb();a.c("Use","Depot")
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("Use","Board"))
        for _,oid in ipairs(a.s.Read().metadata.orderIds) do eq(a.s.Read().orders[oid].recipeId,"HerbGrilledFish") end
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Clam=1;return true end)
        assert(a.carry("Clam","Soup"));local ok,why=a.raw("StartCooking","Soup");eq(ok,false);eq(why,"NO_UNASSIGNED_ORDER")
        local st=a.s.Read();eq(st.stations.Soup.loaded.Clam,1);eq(st.stations.Soup.itemId,nil);eq(st.metadata.stats.used.Clam,0);eq(st.metadata.bin.Clam,0)
    end)
    test("closing returns the carried ingredient to the bin and keeps the loaded ones for the next day",function()
        local a=setup();a.fish();a.herb();a.clam();a.c("Use","Depot");assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("Use","Board"))
        assert(a.carry("Clam","Soup"));assert(a.c("TakeIngredient","Depot",{item="Herb"}))
        a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Exited" end;return true end)
        assert(a.c("Use","Board"));local st=a.s.Read();eq(st.metadata.period,"Closed")
        eq(st.participants.owner.carry,nil);eq(st.metadata.bin.Herb,1);eq(st.metadata.bin.Clam,0);eq(st.stations.Soup.loaded.Clam,1)
        local ok,why=a.c("TakeIngredient","Depot",{item="Fish"});eq(ok,false);eq(why,"CLOSED_PERIOD")
        ok,why=a.c("UnloadIngredient","Soup");eq(ok,false);eq(why,"CLOSED_PERIOD")
        -- The next day the loaded clam is still there and counts as the soup's stock.
        assert(a.c("Use","Board"));eq(a.s.Read().metadata.day,2);eq(a.s.Read().stations.Soup.loaded.Clam,1)
        assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("Use","Board"))
        local soups=0;st=a.s.Read();for _,oid in ipairs(st.metadata.orderIds) do if st.orders[oid].recipeId=="ClamSoup" then soups=soups+1 end end;eq(soups,1)
    end)
    test("carried and loaded ingredients survive a JSON save",function()
        local json=require("cjson");local a=setup();a.open(1,1);assert(a.carry("Fish","Prep"));assert(a.c("TakeIngredient","Depot",{item="Clam"}))
        local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"));local st=b.s.Read()
        eq(st.participants.owner.carry,"Clam");eq(st.stations.Prep.loaded.Fish,1);eq(st.stations.Prep.loadOrder[1],"Fish");eq(st.metadata.bin.Fish,0);eq(st.metadata.bin.Clam,0)
        assert(b.c("Use","Soup"));assert(b.raw("StartCooking","Prep"));eq(b.s.Read().metadata.stats.used.Fish,1)
    end)
    test("a soup started under the three-clam rule finishes with three bowls after a restore",function()
        local json=require("cjson");local a=setup();a.open(0,1);assert(a.c("StartCooking","Soup"));local id=a.s.Read().participants.owner.workId
        eq(a.s.Read().items[id].yield,1);eq(a.s.Read().items[id].stage,"Wash")
        local record=json.decode(json.encode(a.s.Export()));record.state.items[id].yield=nil
        local b=setup();assert(b.s.Restore(record,"owner"));eq(b.s.Read().items[id].yield,3)
        assert(b.c("Use","Soup"));b.wash();b.stir(id);local pot=b.s.Read().items[id];eq(pot.stage,"SoupReady");eq(pot.portions,3);eq(b.s.Read().metadata.stats.completed,3)
    end)
    test("take, load, unload and cooking keep every ingredient counted",function()
        local a=setup();a.open(1,1);local before={}
        for _,item in ipairs({"Fish","Clam","Herb"}) do before[item]=total(a.s.Read(),item) end
        eq(before.Fish,1);eq(before.Clam,1);eq(before.Herb,1)
        local function check() local st=a.s.Read();for _,item in ipairs({"Fish","Clam","Herb"}) do eq(total(st,item),before[item]) end end
        assert(a.c("TakeIngredient","Depot",{item="Fish"}));check();assert(a.c("Use","Prep"));check()
        assert(a.c("UnloadIngredient","Prep"));check();assert(a.c("Use","Depot"));check()
        assert(a.carry("Fish","Prep"));check();assert(a.raw("StartCooking","Prep"));check()
        assert(a.c("Cancel"));assert(a.carry("Clam","Soup"));check();assert(a.raw("StartCooking","Soup"));check()
        local st=a.s.Read();eq(st.metadata.stats.used.Fish,1);eq(st.metadata.stats.used.Clam,1);eq(st.metadata.bin.Clam,0)
    end)
    test("cooking pieces stay in the cooking zone, tables with their seats and the bonfire stay in the hall",function()
        -- Cooking zone = the two east columns (x 0..4) of the 9 x 4 hall grid.
        local extra={kitchen={x=2,z=-2,sx=4,sz=8},movable={Fire=true,Kettle=true,Soup=true},stations={Fire={x=1.4,y=0,z=.6},Kettle={x=3,y=0,z=1}}}
        local a=setup(extra);local st=a.s.Read()
        -- The kettle starts on its Scene cell inside the zone; the bonfire's Scene cell is in the zone, so it is not placed.
        eq(st.metadata.layout.Kettle.col,9);eq(st.metadata.layout.Fire,nil);eq(st.stations.Fire.x,1.4)
        -- A cooking piece cannot leave the zone, and moves freely inside it.
        local ok,why=a.c("PlaceTable",nil,{tableId="Kettle",col=1,row=1,rotation=0});eq(ok,false);eq(why,"KITCHEN_ONLY")
        ok,why=a.c("PlaceTable",nil,{tableId="Soup",col=6,row=1,rotation=0});eq(ok,false);eq(why,"KITCHEN_ONLY")
        assert(a.c("PlaceTable",nil,{tableId="Kettle",col=8,row=1,rotation=0}));assert(a.c("PlaceTable",nil,{tableId="Soup",col=9,row=2,rotation=0}))
        -- A table cannot stand in the zone, and neither can one of its seats (turned 270 degrees a seat stands east of it).
        ok,why=a.c("PlaceTable",nil,{tableId="Table",col=8,row=3,rotation=0});eq(ok,false);eq(why,"HALL_ONLY")
        ok,why=a.c("PlaceTable",nil,{tableId="Table",col=7,row=2,rotation=270});eq(ok,false);eq(why,"HALL_ONLY")
        assert(a.c("PlaceTable",nil,{tableId="Table",col=1,row=3,rotation=0}))
        -- The bonfire belongs to the hall.
        ok,why=a.c("PlaceTable",nil,{tableId="Fire",col=9,row=4,rotation=0});eq(ok,false);eq(why,"HALL_ONLY")
        assert(a.c("PlaceTable",nil,{tableId="Fire",col=1,row=1,rotation=0}));eq(a.s.Read().stations.Fire.x,-13)
        -- The first free spot for a new table is outside the zone, for a cooking piece inside it.
        local r=a.d.CRCookingRules;local m=a.s.Read().metadata
        local col=r.FirstFree(a.d.Layout,m.layout,nil,"Kettle");eq(col>=8,true)
        col=r.FirstFree(a.d.Layout,m.layout);eq(col<8,true)
    end)
    test("chairs: two basic one-cell chairs, a guest sits on the chair cell, more cost 40/60/80/100/120/140 within the cap",function()
        local a=setup();local r=a.d.CRCookingRules;local cfg=r.Config;local m=a.s.Read().metadata
        -- Two basic chairs since 2026-11-08 (user request): chair 1 on its Scene cell, chair 2 two cells east.
        eq(#m.tableIds,2);eq(cfg.tableSpan,1);eq(cfg.tableSeats,1)
        eq(m.layout.Table.col,4);eq(m.layout.Table.row,3);eq(m.layout.Table2.col,6);eq(m.layout.Table2.row,3)
        -- A chair is one cell and the guest sits on that cell: no seat cells beside it.
        local cells,seats=r.TableCells(a.d.Layout.grid,4,3,0);eq(#cells,1);eq(#seats,0)
        eq(a.c("PlaceTable",nil,{tableId="Table",col=6,row=3,rotation=0}),false)
        assert(a.c("PlaceTable",nil,{tableId="Table",col=3,row=3,rotation=0}));eq(a.s.Read().stations.Table.x,-9)
        -- Chairs 3-8 cost 40, 60, 80, 100, 120 and 140 G; a ninth is refused.
        eq(r.TableCost(2),40);eq(r.TableCost(3),60);eq(r.TableCost(4),80);eq(r.TableCost(7),140);eq(r.TableCost(8),nil)
        -- The cap holds one chair to buy before star rewards (+1 at stars 2 and 5) and the deck.
        eq(r.TableCost(3,r.TableCap(a.s.Read().metadata.rep.perks)),nil)
        a.d.StateStore.Commit(nil,function(s)s.metadata.rep.perks.tables=3;s.metadata.coins=300;return true end)
        for _,spot in ipairs({{1,1},{2,1},{1,2},{2,2}}) do assert(a.c("PlaceTable",nil,{col=spot[1],row=spot[2],rotation=0})) end
        m=a.s.Read().metadata;eq(#m.tableIds,6);eq(m.coins,20);eq(m.tableIds[6],"Table6")
        local ok,why=a.c("PlaceTable",nil,{col=3,row=1,rotation=0});eq(ok,false);eq(why,"TABLE_LIMIT")
        -- GuestCount stays the menu board forecast (3 per person + 1 per chair beyond the first); arrivals are continuous.
        eq(r.GuestCount(1,4,0),6);eq(r.GuestCount(1,8,0),10)
    end)
    test("chairs: guests take one chair each, one at a time, and the next comes when a chair frees",function()
        local a=setup();local cfg=a.d.CRCookingRules.Config
        for i=1,3 do a.fish();a.herb() end;for i=1,3 do a.clam() end;a.c("Use","Depot")
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}))
        assert(a.c("Use","Board"));eq(#a.s.Read().metadata.orderIds,2)
        a.tick(cfg.entryGap*2+.5)
        local seated,used=0,{}
        for _,oid in ipairs(a.s.Read().metadata.orderIds) do local o=a.s.Read().orders[oid]
            assert(o.customerState~="Queued",o.customerState);seated=seated+1;eq(o.seat,1);eq(used[o.tableId],nil);used[o.tableId]=true
        end
        eq(seated,2)
        -- A chair frees (its guest leaves): the next guest comes after the arrival gap; the rest of the stock waits.
        a.d.StateStore.Commit(nil,function(s)s.orders[s.metadata.orderIds[1]].customerState="Leaving";return true end)
        a.tick(cfg.arrivalGap+.5);eq(#a.s.Read().metadata.orderIds,3)
    end)
    test("a guest picks by taste among dishes in stock: favourite first, sold-out dishes skipped, nothing left means no guest",function()
        local r=setup().d.CRCookingRules;local guest={id="g",likes={"HerbGrilledFish","HerbTea","ClamSoup"}}
        local all={HerbGrilledFish=true,HerbTea=true,ClamSoup=true};local full={HerbGrilledFish=1,HerbTea=1,ClamSoup=1}
        -- Weights 6/3/1: rolls up to .6 are the favourite, up to .9 the second choice, the rest the third.
        local pick,favourite=r.PickOrder(guest,all,full,0);eq(pick,"HerbGrilledFish");eq(favourite,true)
        pick,favourite=r.PickOrder(guest,all,full,.65);eq(pick,"HerbTea");eq(favourite,false)
        pick=r.PickOrder(guest,all,full,.95);eq(pick,"ClamSoup")
        pick,favourite=r.PickOrder(guest,all,{HerbGrilledFish=0,HerbTea=2,ClamSoup=1},0);eq(pick,"HerbTea");eq(favourite,false)
        pick=r.PickOrder(guest,{ClamSoup=true},{ClamSoup=3},.1);eq(pick,"ClamSoup")
        eq(r.PickOrder(guest,all,{HerbGrilledFish=0,HerbTea=0,ClamSoup=0},.5),nil)
        local one,two=r.Roll(3,2),r.Roll(3,2);eq(one,two);assert(one>=0 and one<1);assert(r.Roll(3,2)~=r.Roll(3,3))
        -- Forecast for the menu board: favourites of the day's guests.
        -- Penguin 2's favourite is seafood soup since 2026-11-08.
        local tastes=r.GuestTastes(6,1);eq(tastes.HerbGrilledFish,4);eq(tastes.SeafoodSoup,2)
        -- Star 5 with a cat group of three: slots are penguins x3, otter, rabbit, bear, fox, then three cats.
        tastes=r.GuestTastes(10,5);eq(tastes.HerbGrilledFish,2+3);eq(tastes.ClamSoup,1);eq(tastes.HerbCarrot,1);eq(tastes.MushroomSkewer,1);eq(tastes.MushroomRice,1)
    end)
    -- Reputation stars (user request 2026-11-08): goals gate the claim; rewards unlock recipes, chairs, bag slots,
    -- the ride, guest wait and tips; saves keep them and a save from before stars migrates.
    -- 2026-11-10: a star's goal dish must be ordered by a guest who already comes at the star before it.
    test("every star goal dish is liked by a guest of the previous star (otter likes the herb carrot)",function()
        local a=setup();local r=a.d.CRCookingRules
        for _,g in ipairs(r.Config.stars) do
            local liked=false;for _,guest in ipairs(r.GuestList(g.star-1)) do for _,id in ipairs(guest.likes) do if id==g.dish then liked=true end end end
            assert(liked,"no guest before star "..g.star.." orders "..g.dish)
        end
    end)
    test("reputation stars: goals gate the claim and rewards apply once",function()
        local a=setup();local r=a.d.CRCookingRules;local m=a.s.Read().metadata
        eq(m.rep.star,1);eq(m.rep.points,0)
        local ok,why=a.c("ClaimStar");eq(ok,false);eq(why,"STAR_NOT_READY")
        eq(r.RecipeUnlocked("HerbTea",m.rep.perks),false);eq(r.RecipeUnlocked("HerbGrilledFish",m.rep.perks),true)
        eq(r.TableCap(m.rep.perks),3)
        a.herb();a.c("Use","Depot")
        ok,why=a.c("RegisterMenu","Board",{ingredients={Herb=1}});eq(ok,false);eq(why,"RECIPE_LOCKED")
        eq(r.RepPoints(85),9);eq(r.RepPoints(0),1)
        -- Star 2 (lowered 2026-11-10 for day 1): 25 points, two grilled fish and a 60 G shift.
        a.d.StateStore.Commit(nil,function(s)local rep=s.metadata.rep;rep.points=25;rep.served.HerbGrilledFish=2;rep.bestShift=59;return true end)
        ok,why=a.c("ClaimStar");eq(ok,false);eq(why,"STAR_NOT_READY")
        a.d.StateStore.Commit(nil,function(s)s.metadata.rep.bestShift=60;return true end)
        assert(a.c("ClaimStar"));m=a.s.Read().metadata
        eq(m.rep.star,2);eq(m.rep.perks.recipes.HerbTea,true);eq(m.rep.perks.recipes.HerbCarrot,true);eq(m.rep.perks.tables,1);eq(r.TableCap(m.rep.perks),4);eq(m.lastStar.star,2)
        -- The star opens the third menu board slot at once (2026-11-10).
        eq(m.menuSlots,3)
        assert(a.c("RegisterMenu","Board",{ingredients={Herb=1}}))
        for _,g in ipairs(r.Config.stars) do if g.star>2 then
            a.d.StateStore.Commit(nil,function(s)local rep=s.metadata.rep;rep.points=g.rep;rep.served[g.dish]=g.serve;rep.bestShift=g.shift;return true end)
            assert(a.c("ClaimStar"))
        end end
        m=a.s.Read().metadata;local pk=m.rep.perks
        eq(m.rep.star,5);eq(pk.recipes.SeafoodSoup,true);eq(pk.recipes.MushroomSkewer,true);eq(pk.recipes.MushroomRice,true);eq(pk.bag,4);eq(pk.ride,1.35);eq(pk.patience,20);eq(pk.tips,.1);eq(r.TableCap(pk),5);eq(m.menuSlots,4)
        ok,why=a.c("ClaimStar");eq(ok,false);eq(why,"STAR_MAX")
        local _,_,_,base,tip=r.Reward("HerbGrilledFish",95,false,pk.tips);eq(base,40);eq(tip,14)
        -- A gourmet guest (fox) tips only from satisfaction 90; camp mood adds +1%p per 10 mood, at most 5%p.
        _,_,_,_,tip=r.Reward("HerbGrilledFish",85,false,0,true);eq(tip,0);_,_,_,_,tip=r.Reward("HerbGrilledFish",92,false,0,true);eq(tip,10)
        eq(r.MoodTip(25),.02);eq(r.MoodTip(90),.05);eq(r.MoodTip(0),0)
        local b=setup();assert(b.s.Restore(a.s.Export(),"owner"));eq(b.s.Read().metadata.rep.star,5);eq(b.s.Read().metadata.rep.perks.ride,1.35)
        local old=a.s.Export();old.state.metadata.rep=nil;old.state.metadata.day=3
        local c=setup();assert(c.s.Restore(old,"owner"));eq(c.s.Read().metadata.rep.star,1);eq(c.s.Read().metadata.rep.perks.recipes.HerbTea,true)
    end)
    test("reputation points, servings and the best shift grow with each paid guest",function()
        local a=setup();a.open(1,0);a.cookFish();assert(a.serve())
        local m=a.s.Read().metadata;local rep=m.rep
        eq(m.stats.sold,1);eq(rep.points,a.d.CRCookingRules.RepPoints(m.lastSale.satisfaction));eq(rep.served.HerbGrilledFish,1);eq(rep.bestShift,m.stats.sales+m.stats.tips)
    end)
    test("seafood soup: after star 3 the pot takes a fish with the clam and cooks seafood soup",function()
        local a=setup();a.fish();a.clam();a.c("Use","Depot")
        local ok,why=a.carry("Fish","Soup");eq(ok,false);eq(why,"WRONG_INGREDIENT")
        ok,why=a.c("RegisterMenu","Board",{ingredients={Fish=1,Clam=1}});eq(ok,false);eq(why,"RECIPE_LOCKED")
        a.d.StateStore.Commit(nil,function(s)s.metadata.rep.perks.recipes.SeafoodSoup=true;return true end)
        assert(a.carry("Fish","Soup"));assert(a.carry("Clam","Soup"))
        local st=a.s.Read().stations.Soup;eq(st.loaded.Fish,1);eq(st.loaded.Clam,1)
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Clam=1}}));assert(a.c("Use","Board"));a.tick(6)
        assert(a.raw("StartCooking","Soup"))
        local w=a.s.Read().items[a.s.Read().participants.owner.workId];eq(w.recipeId,"SeafoodSoup");eq(w.stage,"Wash")
    end)
    test("a dish served to another guest of the same recipe frees the guest it was cooked for",function()
        local a=setup();a.d.CRCookingRules.Config.guestWaitSeconds=0;a.open(2,0)
        local function active(st) local list={};for _,oid in ipairs(st.metadata.orderIds) do local o=st.orders[oid];if o.state=="Active" and not o.rewarded and o.recipeId=="HerbGrilledFish" then list[#list+1]=o end end;return list end
        for i=1,60 do if #active(a.s.Read())>=2 then break end;a.tick(1) end
        eq(#active(a.s.Read())>=2,true)
        local id=a.cookFish();local st=a.s.Read();local first=st.items[id].orderIds[1];assert(first)
        -- Serve the plate at a table where the first unpaid fish guest is not the one it was cooked for.
        local target
        for _,o in ipairs(active(st)) do if o.id~=first then local head;for _,p in ipairs(active(st)) do if p.tableId==o.tableId then head=p;break end end;if head.id==o.id then target=o;break end end end
        assert(target,"no other fish guest to serve");assert(a.c("Use",target.tableId))
        st=a.s.Read();eq(st.orders[target.id].rewarded,true)
        -- The plate is eaten: its own guest waits again and can be cooked for, not "ready to serve".
        local o=st.orders[first];eq(o.rewarded,nil);eq(o.kitchenStatus,"Waiting");eq(o.workId,nil)
        local cooking=a.cookFish();eq(a.s.Read().orders[first].workId,cooking)
    end)
    test("a save whose order points at an eaten dish restores that guest as waiting",function()
        local json=require("cjson");local a=setup();a.d.CRCookingRules.Config.guestWaitSeconds=0;a.open(2,0)
        for i=1,60 do local st=a.s.Read();local o=st.orders[st.metadata.orderIds[1]];if o and o.state=="Active" then break end;a.tick(1) end
        local id=a.cookFish();local first=a.s.Read().items[id].orderIds[1];eq(a.s.Read().orders[first].kitchenStatus,"Ready")
        -- A save written by the old build: the plate went to someone else but this order still points at it.
        local record=json.decode(json.encode(a.s.Export()));local plate=record.state.items[id]
        plate.location="Consumed";plate.ownerId=nil;plate.slot=nil
        for k,v in pairs(record.state.participants.owner.slots) do if v==id then record.state.participants.owner.slots[k]=nil end end
        local b=setup();assert(b.s.Restore(record,"owner"))
        local o=b.s.Read().orders[first];eq(o.kitchenStatus,"Waiting");eq(o.workId,nil)
        b.tick(1);local cooking=b.cookFish();eq(b.s.Read().orders[first].workId,cooking)
    end)
    test("storing the bag at the Depot never picks up a dish parked there",function()
        local a=setup();a.open(2,0)
        for i=1,60 do local st=a.s.Read();local o=st.orders[st.metadata.orderIds[1]];if o and o.state=="Active" then break end;a.tick(1) end
        local id=a.cookFish();assert(a.c("Use","Depot"));eq(a.s.Read().stations.Depot.itemId,id)
        a.herb();local before=a.s.Read();eq(before.participants.owner.bag.Herb,1)
        assert(a.c("DepositBag","Depot"))
        local st=a.s.Read();local p=st.participants.owner
        eq(p.bag.Herb,0);eq(st.metadata.bin.Herb,before.metadata.bin.Herb+1);eq(st.stations.Depot.itemId,id);eq(p.slots[1],nil)
        local ok,why=a.c("DepositBag","Depot");eq(ok,false);eq(why,"BAG_EMPTY")
        a.near(false);ok,why=a.c("DepositBag","Depot");eq(ok,false);eq(why,"OUT_OF_RANGE")
    end)
    test("a guest whose order is not served in time leaves unpaid; the wait is tunable and 0 turns it off",function()
        local a=setup();a.d.CRCookingRules.Config.guestWaitSeconds=20
        for i=1,3 do a.clam() end;a.c("Use","Depot");assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("Use","Board"))
        local m=a.s.Read().metadata;eq(#m.orderIds,2)
        local function guest(i) return a.s.Read().orders[a.s.Read().metadata.orderIds[i]] end
        -- The wait starts with the order (about 3.4 s after walking in) and is sent to the client as patienceLeft.
        a.tick(5);eq(guest(1).customerState,"Waiting");assert(guest(1).patienceLeft<20 and guest(1).patienceLeft>15,guest(1).patienceLeft)
        -- A pot is started for the guests, who then give up: the pot stays, nobody pays.
        assert(a.c("StartCooking","Soup"));local work=a.s.Read().participants.owner.workId;a.c("Cancel")
        a.tick(20)
        local o=guest(1);eq(o.state,"TimedOut");eq(o.kitchenStatus,"Left");eq(o.rewarded,nil);eq(o.workId,nil);eq(o.patienceLeft,nil)
        assert(o.customerState=="Leaving" or o.customerState=="Exited",o.customerState)
        eq(a.s.Read().metadata.coins,0);eq(a.s.Read().metadata.lastLeft.recipeId,"ClamSoup")
        for _,oid in ipairs(a.s.Read().items[work].orderIds) do assert(oid~=o.id) end
        -- Closing time stops new arrivals (2026-11-08); once everyone has given up the day closes with them counted as left.
        assert(a.c("Use","Board"));eq(a.s.Read().metadata.closing,true)
        a.tick(60);local n=#a.s.Read().metadata.orderIds;assert(a.c("Use","Board"));local s=a.s.Read().metadata.summary
        eq(s.guests.served,0);eq(s.guests.left,n);eq(s.sales,0)
        -- 0 = guests wait forever.
        local b=setup();b.d.CRCookingRules.Config.guestWaitSeconds=0
        for i=1,3 do b.clam() end;b.c("Use","Depot");assert(b.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(b.c("Use","Board"))
        b.tick(200);local first=b.s.Read().orders[b.s.Read().metadata.orderIds[1]];eq(first.customerState,"Waiting");eq(first.patienceLeft,nil)
    end)
    -- Building materials and the workshop repair (user request 2026-11-08).
    local matStations={Twig1={x=-36,y=0,z=-24},HallStone1={x=-5,y=0,z=6},HallStone2={x=-4,y=0,z=6},HallWood1={x=-15,y=0,z=-5},Tree1={x=-54,y=0,z=0},Rock1={x=-18,y=0,z=-24},Workshop={x=-60,y=0,z=-4}}
    local function chop(a) assert(a.point(.5,.85,"Press"));assert(a.point(.5,.2,"Release")) end
    -- Growth mini-games: watering (the can rests on each sprout, ticks between samples), the leaf pull, the stem twist.
    local function water(a,puddle)
        local sp=a.d.CRCookingRules.Config.mini.water.sprouts
        assert(a.point(sp[1].x,sp[1].y,"Press"))
        for i,s in ipairs(sp) do local n=(puddle and i==1) and 9 or 3;for _=1,n do a.tick(.3);assert(a.point(s.x,s.y,"Drag")) end end
        a.point(sp[3].x,sp[3].y,"Release")
    end
    local function pull(a)
        local g=a.d.CRCookingRules.Config.mini.pull
        assert(a.point(g.leaf.x,g.leaf.y,"Press"));for _,x in ipairs({.2,.8,.2,.8}) do assert(a.point(x,g.leaf.y,"Drag")) end
        assert(a.point(.5,g.leaf.y+.3,"Release"))
    end
    local function twist(a,steps)
        local g=a.d.CRCookingRules.Config.mini.twist;local cx,cy=g.stem.x,g.stem.y
        assert(a.point(cx+.1,cy,"Press"))
        for i=1,steps do a.tick(.05);local t=i*math.rad(30);assert(a.point(cx+.1*math.cos(t),cy+.1*math.sin(t),"Drag")) end
        a.point(cx+.1,cy,"Release")
    end
    local function pry(a)
        assert(a.point(.5,.3,"Press"));for _,x in ipairs({.2,.8,.2,.8,.2}) do assert(a.point(x,.3,"Drag")) end
        assert(a.point(.5,.3,"Release"))
        assert(a.point(.5,.2,"Press"));assert(a.point(.5,.75,"Release"))
    end
    test("materials: loose pieces are picked up with Use; twigs come back the next day, hall leftovers never",function()
        local a=setup({stations=matStations});local st=a.s.Read().stations
        eq(st.Twig1.kind,"Pickup");eq(st.Twig1.gives,"Wood");eq(st.HallStone1.once,true);eq(st.Tree1.kind,"Tree");eq(st.Tree1.remaining,1);eq(st.Workshop.kind,"Workshop")
        assert(a.c("Use","Twig1"));assert(a.c("Use","HallStone1"));assert(a.c("Use","HallWood1"))
        local m=a.s.Read().metadata;eq(m.materials.Wood,2);eq(m.materials.Stone,1);eq(m.lastMaterial.item,"Wood")
        local ok,why=a.c("Use","Twig1");eq(ok,false);eq(why,"PICKED_UP")
        -- Picking up opens no panel and needs no bag room.
        eq(a.s.Read().participants.owner.taskId,nil)
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(a.c("Use","Board"))
        st=a.s.Read().stations;eq(st.Twig1.gone,nil);eq(st.HallStone1.gone,true);eq(st.HallWood1.gone,true)
    end)
    test("materials: three downward axe strokes split wood off a tree; a rock gives stone after wiggling and a flick",function()
        local a=setup({stations=matStations})
        assert(a.c("Use","Tree1"));eq(a.s.Read().participants.owner.harvest,"Tree")
        -- A sideways stroke is no hit.
        assert(a.point(.2,.5,"Press"));assert(a.point(.8,.45,"Release"));eq(a.s.Read().participants.owner.farming.hits,0)
        -- A short quick swing from low on the panel counts, and lands mid-stroke before the finger lifts.
        assert(a.point(.4,.35,"Press"));assert(a.point(.42,.2,"Drag"));eq(a.s.Read().participants.owner.farming.hits,1)
        -- Going on down in the same swing is no second hit; lifting a little and swinging again is.
        assert(a.point(.42,.05,"Drag"));eq(a.s.Read().participants.owner.farming.hits,1)
        assert(a.point(.42,.2,"Drag"));assert(a.point(.4,.06,"Release"));eq(a.s.Read().participants.owner.farming.hits,2)
        a.d.StateStore.Commit(nil,function(s)s.participants.owner.farming.hits=0;return true end)
        chop(a);chop(a);eq(a.s.Read().participants.owner.farming.hits,2);eq(a.s.Read().metadata.materials.Wood,0)
        chop(a);eq(a.s.Read().metadata.materials.Wood,1)
        -- Today's share is spent: the panel closes and the tree waits for tomorrow.
        eq(a.s.Read().participants.owner.taskId,nil);eq(a.s.Read().stations.Tree1.remaining,0)
        local ok,why=a.c("Use","Tree1");eq(ok,false);eq(why,"NODE_EMPTY")
        assert(a.c("Use","Rock1"))
        -- A flick before the rock is loose only says it is stuck.
        assert(a.point(.5,.2,"Press"));assert(a.point(.5,.8,"Release"));eq(a.s.Read().metadata.materials.Stone,0)
        pry(a);eq(a.s.Read().metadata.materials.Stone,1);eq(a.s.Read().participants.owner.taskId,nil)
        -- Next day both stand again; leaving mid-chop keeps the hits on the tree.
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(a.c("Use","Board"))
        eq(a.s.Read().stations.Tree1.remaining,1);eq(a.s.Read().stations.Rock1.remaining,1)
        assert(a.c("Use","Tree1"));chop(a);a.c("Cancel");assert(a.c("Use","Tree1"));eq(a.s.Read().participants.owner.farming.hits,1)
    end)
    test("workshop repair: wood 3 and stone 2 go in (in parts), it is built at once and survives a save",function()
        local a=setup({stations=matStations})
        local ok,why=a.c("BuildDeposit","Workshop");eq(ok,false);eq(why,"MATERIALS_MISSING")
        a.d.StateStore.Commit(nil,function(s)s.metadata.materials={Wood=2,Stone=7};return true end)
        assert(a.c("BuildDeposit","Workshop"));local m=a.s.Read().metadata
        eq(m.builds.Workshop.stage,"Broken");eq(m.builds.Workshop.Wood,2);eq(m.builds.Workshop.Stone,2);eq(m.materials.Stone,5);eq(m.materials.Wood,0)
        a.d.StateStore.Commit(nil,function(s)s.metadata.materials.Wood=2;return true end)
        assert(a.c("BuildDeposit","Workshop"));m=a.s.Read().metadata
        eq(m.builds.Workshop.stage,"Built");eq(m.builds.Workshop.Wood,3);eq(m.materials.Wood,1);eq(m.builds.Workshop.readyDay,1);eq(m.lastBuilt.key,"Workshop")
        ok,why=a.c("BuildDeposit","Workshop");eq(ok,false);eq(why,"BUILD_STARTED")
        ok,why=a.c("Use","Workshop");eq(ok,false);eq(why,"USE_WORKSHOP")
        a.near(false);ok,why=a.c("BuildDeposit","Workshop");eq(ok,false);eq(why,"OUT_OF_RANGE");a.near(true)
        local record=a.d.FrameworkSupport.Copy(a.s.Export());local b=setup({stations=matStations});assert(b.s.Restore(record,"owner"))
        eq(b.s.Read().metadata.builds.Workshop.stage,"Built");eq(b.s.Read().metadata.materials.Stone,5)
        b.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(b.c("Use","Board"))
        m=b.s.Read().metadata;eq(m.day,2);eq(m.builds.Workshop.stage,"Built");eq(m.lastBuilt.key,"Workshop")
        -- An older save that still waits for the night is finished when it is loaded.
        local waiting=a.d.FrameworkSupport.Copy(record);waiting.state.metadata.builds.Workshop={stage="Building",readyDay=5,Wood=6,Stone=4}
        local w=setup({stations=matStations});assert(w.s.Restore(waiting,"owner"));eq(w.s.Read().metadata.builds.Workshop.stage,"Built")
        -- A save from before materials starts with none and every site broken; a station the Scene lost is dropped.
        record.state.metadata.materials=nil;record.state.metadata.builds=nil;record.state.stations.Twig9={id="Twig9",kind="Pickup",x=0,y=0,z=0}
        local c=setup({stations=matStations});assert(c.s.Restore(record,"owner"))
        eq(c.s.Read().metadata.materials.Wood,0);eq(next(c.s.Read().metadata.builds),nil);eq(c.s.Read().stations.Twig9,nil);eq(c.s.Read().stations.Tree1.kind,"Tree")
    end)
    -- Workshop build flow (12 growth plan 5, step 3): blueprint, parts made in panels, one build with restaurant money.
    local siteStations={Workshop={x=-60,y=0,z=-4},SiteCampfire={x=-7,y=0,z=5},SiteGarden={x=-33,y=0,z=8}}
    local function saw(a) assert(a.point(.1,.5,"Press"));for i=1,a.d.CRCookingRules.Config.craft.sawStrokes+1 do assert(a.point(i%2==1 and .9 or .1,.5,"Drag")) end;a.point(.1,.5,"Release") end
    local function chisel(a) for _,c in ipairs(a.d.CRCookingRules.Config.craft.cracks) do assert(a.point(c.x,c.y,"Press"));assert(a.point(c.x,c.y,"Release")) end end
    test("workshop builds: pick a blueprint, saw planks and chisel stones, build with money, usable at once",function()
        local a=setup({stations=siteStations});eq(a.s.Read().stations.SiteCampfire.kind,"Site");eq(a.s.Read().stations.SiteCampfire.gives,"Campfire")
        local ok,why=a.c("Use","SiteCampfire");eq(ok,false);eq(why,"USE_SITE")
        ok,why=a.c("PickBlueprint","Workshop",{blueprint="Campfire"});eq(ok,false);eq(why,"WORKSHOP_BROKEN")
        a.d.StateStore.Commit(nil,function(s)s.metadata.builds.Workshop={stage="Built",Wood=6,Stone=4};s.metadata.materials={Wood=4,Stone=9};return true end)
        ok,why=a.c("PickBlueprint","Workshop",{blueprint="Workshop"});eq(ok,false);eq(why,"UNKNOWN_BLUEPRINT")
        assert(a.c("PickBlueprint","Workshop",{blueprint="Campfire"}));eq(a.s.Read().metadata.blueprint,"Campfire")
        -- Saw: strokes across the line make a plank; leaving the line band starts the plank again.
        assert(a.c("Craft","Workshop",{part="Plank"}));eq(a.s.Read().participants.owner.harvest,"Saw")
        assert(a.point(.1,.5,"Press"));assert(a.point(.9,.5,"Drag"));assert(a.point(.1,.5,"Drag"));eq(a.s.Read().participants.owner.farming.strokes,1)
        assert(a.point(.5,.9,"Drag"));eq(a.s.Read().participants.owner.farming.strokes,0);a.point(.5,.9,"Release")
        saw(a);local m=a.s.Read().metadata;eq(m.parts.Plank,1);eq(m.materials.Wood,2);eq(m.lastPart.part,"Plank")
        -- Wood is left for one more, so the panel stays open; after the second plank it closes.
        eq(a.s.Read().participants.owner.harvest,"Saw");saw(a);eq(a.s.Read().metadata.parts.Plank,2);eq(a.s.Read().participants.owner.taskId,nil)
        ok,why=a.c("Craft","Workshop",{part="Plank"});eq(ok,false);eq(why,"MATERIALS_MISSING")
        -- Chisel: a crack out of order says so; the three cracks in order square one stone.
        assert(a.c("Craft","Workshop",{part="Cut"}));local cr=a.d.CRCookingRules.Config.craft.cracks
        assert(a.point(cr[2].x,cr[2].y,"Press"));assert(a.point(cr[2].x,cr[2].y,"Release"));eq(a.s.Read().participants.owner.farming.taps or 0,0)
        chisel(a);chisel(a);chisel(a);eq(a.s.Read().metadata.parts.Cut,3);eq(a.s.Read().metadata.materials.Stone,3)
        a.c("Cancel");eq(a.s.Read().participants.owner.taskId,nil)
        -- The campfire takes one plank and one cut stone (20-minute run, 2026-11-11).
        a.d.StateStore.Commit(nil,function(s)s.metadata.parts.Cut=0;return true end)
        ok,why=a.c("BuildStart","Workshop",{});eq(ok,false);eq(why,"PARTS_MISSING")
        assert(a.c("Craft","Workshop",{part="Cut"}));chisel(a);eq(a.s.Read().metadata.parts.Cut,1)
        a.c("Cancel")
        ok,why=a.c("BuildStart","Workshop",{});eq(ok,false);eq(why,"NOT_ENOUGH_COINS")
        assert(a.s.SetBalance(100));assert(a.c("BuildStart","Workshop",{}));m=a.s.Read().metadata
        -- Built the moment it is crafted (user request 2026-11-10): no night wait, the effect is on the same day.
        eq(m.coins,80);eq(m.parts.Plank,1);eq(m.parts.Cut,0);eq(m.builds.Campfire.stage,"Built");eq(m.builds.Campfire.readyDay,1);eq(m.blueprint,nil)
        eq(m.day,1);eq(m.lastBuilt.key,"Campfire");eq(m.mood,a.d.CRCookingRules.Mood(m.props,m.builds))
        -- Not while the restaurant is open.
        a.d.StateStore.Commit(nil,function(s)s.metadata.parts={Plank=3,Cut=1};s.metadata.period="Business";return true end)
        ok,why=a.c("Craft","Workshop",{part="Cut"});eq(ok,false);eq(why,"WORKSHOP_BUSINESS")
        a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(a.c("Use","Board"))
        m=a.s.Read().metadata;eq(m.builds.Campfire.stage,"Built");eq(m.day,2)
        ok,why=a.c("PickBlueprint","Workshop",{blueprint="Campfire"});eq(ok,false);eq(why,"BUILD_STARTED")
        eq(a.s.Read().stations.Carrot1.remaining,0)
        assert(a.c("BuildStart","Workshop",{blueprint="Garden"}));eq(a.s.Read().metadata.coins,50)
        -- Built at once, the garden grows today's carrots right away (2026-11-10), not only after the next day refill.
        local st=a.s.Read().stations;eq(st.Carrot1.remaining,1);eq(st.Carrot3.remaining,1);eq(st.Mushroom1.remaining,0)
        -- A save keeps parts and builds; an open part panel and an unknown blueprint are dropped on restore.
        a.d.StateStore.Commit(nil,function(s)s.metadata.parts.Cut=2;s.metadata.blueprint="Moon";s.metadata.materials.Stone=2;return true end)
        assert(a.c("Craft","Workshop",{part="Cut"}))
        local record=a.d.FrameworkSupport.Copy(a.s.Export());local b=setup({stations=siteStations});assert(b.s.Restore(record,"owner"))
        m=b.s.Read().metadata;eq(m.parts.Cut,2);eq(m.blueprint,nil);eq(m.builds.Garden.stage,"Built");eq(b.s.Read().participants.owner.taskId,nil)
        record.state.metadata.parts=nil;local c=setup({stations=siteStations});assert(c.s.Restore(record,"owner"));eq(c.s.Read().metadata.parts.Plank,0)
        -- Emptied carrots stay empty after a reload; a save from before the instant fill (no nodeFill, garden built,
        -- carrots never grown) gets today's carrots once.
        eq(record.state.metadata.nodeFill,true);for _,k in ipairs({"Carrot1","Carrot2","Carrot3"}) do record.state.stations[k].remaining=0 end
        local e=setup({stations=siteStations});assert(e.s.Restore(record,"owner"));eq(e.s.Read().stations.Carrot1.remaining,0)
        record.state.metadata.nodeFill=nil;local g=setup({stations=siteStations});assert(g.s.Restore(record,"owner"))
        eq(g.s.Read().stations.Carrot1.remaining,1);eq(g.s.Read().stations.Carrot3.remaining,1);eq(g.s.Read().stations.Mushroom1.remaining,0);eq(g.s.Read().metadata.nodeFill,true)
    end)
    -- Growth slice to the ending (12 growth plan 4-8, 2026-11-08).
    local function nextDay(a) a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";return true end);assert(a.c("Use","Board")) end
    test("growth: carrots and mushrooms wait for their facility and are pulled into the bag; the market sells rice from star 4",function()
        local a=setup();local st=a.s.Read().stations
        eq(st.Carrot1.kind,"Carrot");eq(st.Carrot1.remaining,0);eq(st.Market.kind,"Market")
        local ok,why=a.c("Use","Carrot1");eq(ok,false);eq(why,"NODE_LOCKED")
        -- (A garden written straight into the save skips finishBuild, so its carrots come with the next day refill.)
        a.d.StateStore.Commit(nil,function(s)s.metadata.builds.Garden={stage="Built",Wood=0,Stone=0};return true end);nextDay(a)
        st=a.s.Read().stations;eq(st.Carrot1.remaining,1);eq(st.Carrot3.remaining,1);eq(st.Mushroom1.remaining,0)
        assert(a.c("Use","Carrot1"));local p=a.s.Read().participants.owner;eq(p.harvest,"Carrot");eq(p.farming.step,"Water")
        -- Watering: the can must rest on each sprout; a jump between sprouts waters nothing; then the step is Pull.
        water(a,false);p=a.s.Read().participants.owner;eq(p.farming.step,"Pull");eq(a.d.CRCookingRules.WaterEven(p.farming),true)
        -- A grab off the leaf does nothing; a flick before three wiggles only tears a leaf; the full pull gives the
        -- carrot and, for even watering, a second one.
        assert(a.point(.1,.1,"Press"));assert(a.point(.1,.4,"Release"));eq(a.s.Read().participants.owner.bag.Carrot,0)
        assert(a.point(.5,.64,"Press"));assert(a.point(.5,.9,"Release"));eq(a.s.Read().participants.owner.bag.Carrot,0);eq(a.s.Read().participants.owner.farming.wiggles,0)
        pull(a);p=a.s.Read().participants.owner;eq(p.bag.Carrot,2);eq(p.taskId,nil);eq(a.s.Read().stations.Carrot1.remaining,0);eq(a.s.Read().metadata.lastHarvest.quantity,2)
        -- A puddle (dwelling on one sprout) costs the bonus.
        assert(a.c("Use","Carrot2"));water(a,true);eq(a.d.CRCookingRules.WaterEven(a.s.Read().participants.owner.farming),false);pull(a);eq(a.s.Read().participants.owner.bag.Carrot,3)
        -- Regrowth skips a locked kind; the log opens mushrooms the next morning.
        a.tick(70);eq(a.s.Read().stations.Mushroom1.remaining,0)
        a.d.StateStore.Commit(nil,function(s)s.metadata.builds.MushroomLog={stage="Built",Wood=0,Stone=0};return true end);nextDay(a)
        eq(a.s.Read().stations.Mushroom2.remaining,1);assert(a.c("Use","Mushroom2"));eq(a.s.Read().participants.owner.farming.turn,0)
        -- Twist: slow circles around the stem pick it; a wide pull breaks the cap and that mushroom is lost.
        twist(a,15);eq(a.s.Read().participants.owner.bag.Mushroom,1);eq(a.s.Read().participants.owner.taskId,nil)
        assert(a.c("Use","Mushroom1"));assert(a.point(.56,.38,"Press"));assert(a.point(.9,.38,"Drag"))
        eq(a.s.Read().stations.Mushroom1.remaining,0);eq(a.s.Read().participants.owner.bag.Mushroom,1);eq(a.s.Read().metadata.lastBroken.node,"Mushroom1")
        assert(a.c("Use","Depot"));local b=a.s.Read().metadata.bin;eq(b.Carrot,3);eq(b.Mushroom,1)
        -- Market: rice costs restaurant money and needs star 4.
        ok,why=a.c("Use","Market");eq(ok,false);eq(why,"USE_MARKET")
        ok,why=a.c("BuyRice","Market",{quantity=2});eq(ok,false);eq(why,"MARKET_LOCKED")
        a.d.StateStore.Commit(nil,function(s)s.metadata.rep.star=4;return true end);assert(a.s.SetBalance(20))
        assert(a.c("BuyRice","Market",{quantity=2}));eq(a.s.Read().metadata.coins,4);eq(a.s.Read().metadata.bin.Rice,2)
        ok,why=a.c("BuyRice","Market",{quantity=1});eq(ok,false);eq(why,"NOT_ENOUGH_COINS")
        -- The carried carrot and the pot's four ingredients survive a save; an older save without the new items loads.
        local record=a.d.FrameworkSupport.Copy(a.s.Export());record.state.participants.owner.bag.Carrot=nil;record.state.metadata.bin.Rice=nil;record.state.metadata.stats.used.Mushroom=nil
        local c=setup();assert(c.s.Restore(record,"owner"));eq(c.s.Read().participants.owner.bag.Carrot,0);eq(c.s.Read().metadata.bin.Rice,0);eq(c.s.Read().metadata.stats.used.Mushroom,0)
    end)
    test("growth: the prep board and the pot pick the dish from what is loaded; guests come by star with their own wait, gourmet tips and groups",function()
        local a=setup();local r=a.d.CRCookingRules
        a.d.StateStore.Commit(nil,function(s)local m=s.metadata;m.rep.star=5;for _,k in ipairs({"HerbTea","SeafoodSoup","HerbCarrot","MushroomSkewer","MushroomRice"}) do m.rep.perks.recipes[k]=true end
            m.menuSlots=4;m.bin={Fish=12,Clam=4,Herb=12,Carrot=4,Mushroom=4,Rice=1};return true end)
        -- Loading: a carrot fits the carrot dish, a second carrot nothing; a fish after it fits no prep dish with a carrot;
        -- the herb belongs to the plating table now (2026-11-08), not the board.
        assert(a.carry("Carrot","Prep"));local ok,why=a.carry("Carrot","Prep");eq(ok,false);eq(why,"INGREDIENT_LOADED")
        ok,why=a.carry("Fish","Prep");eq(ok,false);eq(why,"WRONG_INGREDIENT")
        ok,why=a.carry("Herb","Prep");eq(ok,false);eq(why,"WRONG_INGREDIENT")
        -- The pot: fish + clam + mushroom + rice is the rice pot; two mushrooms do not fit any pot dish.
        assert(a.carry("Fish","Soup"));assert(a.carry("Clam","Soup"));assert(a.carry("Mushroom","Soup"))
        ok,why=a.carry("Mushroom","Soup");eq(ok,false);eq(why,"INGREDIENT_LOADED");a.c("Use","Depot")
        assert(a.carry("Rice","Soup"))
        assert(a.c("RegisterMenu","Board",{ingredients={Carrot=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Clam=1,Mushroom=1,Rice=1}}))
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}))
        -- Guests keep coming (2026-11-08): with both chairs freed each gap, the star-5 types rotate in order; the cats take
        -- as many places as there are free chairs (two); the owl comes last in the rotation.
        assert(a.c("Use","Board"))
        for _=1,8 do a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Exited" end;return true end);a.tick(a.d.CRCookingRules.Config.arrivalGap+.2) end
        local st=a.s.Read();local kinds={}
        for i,oid in ipairs(st.metadata.orderIds) do kinds[i]=st.orders[oid].kind end
        -- The owl's turn finds no liked dish left (the one rice pot is spoken for), so it skips and the rotation goes on.
        eq(kinds[1],"penguin");eq(kinds[4],"otter");eq(kinds[5],"rabbit");eq(kinds[6],"bear");eq(kinds[7],"fox");eq(kinds[8],"cat");eq(kinds[9],"cat");eq(kinds[10],"penguin")
        local otter,fox;for _,oid in ipairs(st.metadata.orderIds) do local o=st.orders[oid];if o.kind=="otter" and not otter then otter=o end;if o.kind=="fox" then fox=o end end
        eq(otter.wait,150);eq(fox.gourmet,true);eq(st.orders[st.metadata.orderIds[8]].recipeId,st.orders[st.metadata.orderIds[9]].recipeId)
        -- Cooking takes the dish that fits the loaded ingredients: carrot dish on the board, rice pot in the pot.
        a.tick(6);assert(a.raw("StartCooking","Prep"));local w=a.s.Read().items[a.s.Read().participants.owner.workId];eq(w.recipeId,"HerbCarrot");eq(w.stage,"Cut");a.c("Cancel")
        assert(a.raw("StartCooking","Soup"));w=a.s.Read().items[a.s.Read().participants.owner.workId];eq(w.recipeId,"MushroomRice");eq(w.stage,"Fry")
        eq(a.s.Read().stations.Soup.loaded.Rice,0);eq(a.s.Read().metadata.stats.used.Mushroom,1)
        -- Patience follows the guest's own wait: the otter waits 150 s, a penguin the default 120 s.
        a.c("Cancel");a.tick(1);st=a.s.Read();local pen;for _,oid in ipairs(st.metadata.orderIds) do local o=st.orders[oid];if o.kind=="penguin" and o.customerState=="Waiting" and not pen then pen=o end end
        if pen then assert(pen.patienceLeft>110 and pen.patienceLeft<=120,"penguin patience "..tostring(pen.patienceLeft)) end
    end)
    test("growth: gifts at 15 affinity raise the camp mood and tips; finished facilities add guests, seats and neighbours; day 14 ends with the festival",function()
        local a=setup();local r=a.d.CRCookingRules
        a.d.StateStore.Commit(nil,function(s)s.metadata.friendship={penguin=14};return true end)
        a.open(1,0);a.cookFish();assert(a.serve());local m=a.s.Read().metadata
        assert((m.friendship.penguin or 0)>=15,"friendship "..tostring(m.friendship.penguin).." "..tostring(m.friendship.penguin1));eq(m.props.StringLights,true);eq(m.lastGift.kind,"penguin");eq(m.lastGift.prop,"StringLights");eq(m.mood,10)
        -- Mood tips: 10 mood = +1%p on a tipping serving.
        local _,_,_,_,tip0=r.Reward("MushroomRice",95,false,0);local _,_,_,_,tip1=r.Reward("MushroomRice",95,false,r.MoodTip(m.mood));eq(tip0,24);eq(tip1,25)
        -- Facilities: the tent brings one more guest, the deck a terrace and a chair, a cabin takes the penguin in.
        a.d.StateStore.Commit(nil,function(s)local md=s.metadata;md.builds.Tent={stage="Built",Wood=0,Stone=0};md.builds.Deck={stage="Building",readyDay=2,Wood=0,Stone=0};md.builds.Cabin1={stage="Building",readyDay=2,Wood=0,Stone=0};md.builds.Campfire={stage="Built",Wood=0,Stone=0}
            md.bin.Fish=10;md.bin.Herb=10;return true end)
        for _,o in pairs(a.s.Read().orders) do end
        a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Exited" end;return true end);assert(a.c("Use","Board"));assert(a.c("Use","Board"))
        m=a.s.Read().metadata;eq(m.day,2);eq(m.terraces,1);eq(m.rep.perks.tables,1);eq(m.neighbors[1],"penguin");eq(m.lastNeighbor.cabin,"Cabin1");eq(m.mood,10+5)
        -- Guests come as chairs free (2026-11-08): opening seats one per chair; the deck's chair is cap, not a chair yet.
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("Use","Board"))
        eq(#a.s.Read().metadata.orderIds,#a.s.Read().metadata.tableIds)
        -- Claiming the last star sets the ending once (20-minute run, 2026-11-11; was the day-14 festival), EndingSeen
        -- closes it, and a save keeps all of it. A day change alone never sets it.
        a.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Exited" end;s.metadata.day=14;return true end)
        assert(a.c("Use","Board"));assert(a.c("Use","Board"));eq(a.s.Read().metadata.day,15);eq(a.s.Read().metadata.ending,nil)
        a.d.StateStore.Commit(nil,function(s)local rep=s.metadata.rep;rep.star=4;rep.points=1000;rep.served.MushroomRice=9;rep.bestShift=1000;return true end)
        assert(a.c("ClaimStar"));m=a.s.Read().metadata;eq(m.rep.star,5);eq(m.ending.day,15);eq(m.ending.seen,false)
        local ok5,why5=a.c("ClaimStar");eq(ok5,false);eq(why5,"STAR_MAX")
        assert(a.c("EndingSeen"));eq(a.s.Read().metadata.ending.seen,true)
        local record=a.d.FrameworkSupport.Copy(a.s.Export());record.state.metadata.friendship={penguin1=9,penguin2=8,otter=3}
        local b=setup();assert(b.s.Restore(record,"owner"));local mb=b.s.Read().metadata
        eq(mb.ending.seen,true);eq(mb.neighbors[1],"penguin");eq(mb.props.StringLights,true);eq(mb.friendship.penguin,17);eq(mb.friendship.otter,3);eq(mb.mood,15)
    end)
    -- Growth mini-games (12 growth plan 3-4): carrot board, roll on the grill, herb tap, skewer, pan and lid.
    test("growth mini-games: diagonal cuts and rolls grill a carrot, one stroke skewers, the pan shakes and the lid opens the rice",function()
        local a=setup();local r=a.d.CRCookingRules
        a.d.StateStore.Commit(nil,function(s)local m=s.metadata;m.rep.star=5;for _,k in ipairs({"HerbCarrot","MushroomSkewer","MushroomRice"}) do m.rep.perks.recipes[k]=true end
            m.menuSlots=4;m.bin={Fish=2,Clam=2,Herb=6,Carrot=3,Mushroom=6,Rice=2};return true end)
        assert(a.c("RegisterMenu","Board",{ingredients={Carrot=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Mushroom=2,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Clam=1,Mushroom=1,Rice=1}}))
        assert(a.c("Use","Board"));a.tick(6)
        -- One waiting guest per dish, whatever the two chairs brought (these orders are the test's own).
        a.d.StateStore.Commit(nil,function(s)
            for i,recipe in ipairs({"HerbCarrot","MushroomSkewer","MushroomRice"}) do
                local o=a.d.Order.New({id="mini"..i,tableId="Table",recipeId=recipe,deadline=1000000000});o.state="Active";o.customerState="Waiting";o.kitchenStatus="Waiting";o.customerTime=0
                s.orders[o.id]=o;s.metadata.orderIds[#s.metadata.orderIds+1]=o.id
            end
            return true end)
        -- Carrot board (the herb goes to the plate now): a horizontal stroke is no cut, a short one neither; three diagonal strokes finish.
        assert(a.carry("Carrot","Prep"));assert(a.raw("StartCooking","Prep"))
        local function w() return a.s.Read().items[a.s.Read().participants.owner.workId] end
        eq(w().stage,"Cut");eq(w().cut.v,3)
        assert(a.point(.2,.5,"Press"));assert(a.point(.8,.5,"Release"));eq(w().cut.cuts,0)
        assert(a.point(.3,.7,"Press"));assert(a.point(.35,.65,"Release"));eq(w().cut.cuts,0)
        for i=1,3 do assert(a.point(.3,.7,"Press"));assert(a.point(.6,.4,"Release")) end
        local prepped;for _,it in pairs(a.s.Read().items) do if it.stage=="Prepared" and it.recipeId=="HerbCarrot" then prepped=it end end
        assert(prepped,"carrot prepared");eq(math.floor(prepped.prepScore+.5),100);eq(a.s.Read().participants.owner.taskId,nil)
        -- Grill: three faces, a sideways swipe rolls; it may not leave before two rolls and every face is cooked.
        assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));local g=a.s.Read().stations.Grill;local gw=a.s.Read().items[g.itemId]
        eq(#gw.heat,3);eq(gw.face,1)
        a.grillFor(4.5);local ok,why=a.c("FinishCooking","Grill",{workId=gw.id});eq(ok,false);eq(why,"UNDERCOOKED")
        assert(a.c("Alternate","Grill",{workId=gw.id}));eq(a.s.Read().items[gw.id].face,2);a.grillFor(4.5)
        ok,why=a.c("FinishCooking","Grill",{workId=gw.id});eq(ok,false);eq(why,"UNDERCOOKED")
        assert(a.c("Alternate","Grill",{workId=gw.id}));eq(a.s.Read().items[gw.id].face,3);a.salt(12);a.grillFor(4.5)
        assert(a.c("FinishCooking","Grill",{workId=gw.id}));gw=a.s.Read().items[gw.id];eq(gw.stage,"Grilled");eq(gw.rolls,2);eq(a.s.Read().participants.owner.slots[1],gw.id)
        assert(gw.scores.grill>=99,"grill score")
        -- Plate: the carrot goes on, the herb is brought; a tap on the herb lays it and the plate is done.
        assert(a.c("Use","Plate"));eq(a.s.Read().items[gw.id].placed.fish,true);assert(a.carry("Herb","Plate"));assert(a.c("Use","Plate"))
        assert(a.point(.78,.78,"Press"));assert(a.point(.78,.78,"Release"));eq(a.s.Read().items[gw.id].status,"Completed");eq(a.s.Read().items[gw.id].placed.herb,true)
        assert(a.c("Plate","Plate",{workId=gw.id}));eq(a.s.Read().participants.owner.slots[1],gw.id);a.c("Use","Depot")
        -- Skewer: the stroke must start at the left end and reach the right end; staying on the line scores 100.
        assert(a.carry("Mushroom","Prep"));assert(a.carry("Mushroom","Prep"));assert(a.raw("StartCooking","Prep"))
        eq(w().cut.v,4)
        assert(a.point(.5,.5,"Press"));assert(a.point(.9,.5,"Release"));eq(w().cut.done,nil)
        assert(a.point(.2,.5,"Press"));for i=1,6 do assert(a.point(.2+i*.1,.5,"Drag")) end;assert(a.point(.85,.5,"Release"))
        local sk;for _,it in pairs(a.s.Read().items) do if it.stage=="Prepared" and it.recipeId=="MushroomSkewer" then sk=it end end
        assert(sk,"skewer prepared");eq(math.floor(sk.prepScore+.5),100)
        -- Rice pot: the pan shakes six times, a pause starts over; then the rice boils and the lid opens in the window.
        assert(a.carry("Fish","Soup"));assert(a.carry("Clam","Soup"));assert(a.carry("Mushroom","Soup"));assert(a.carry("Rice","Soup"));assert(a.raw("StartCooking","Soup"))
        eq(w().stage,"Fry")
        assert(a.point(.5,.5,"Press"));assert(a.point(.2,.5,"Drag"));assert(a.point(.8,.5,"Drag"));assert(a.point(.2,.5,"Drag"));eq(w().fry.shakes,2)
        a.tick(1.5);assert(a.point(.8,.5,"Drag"));eq(w().fry.shakes,1);eq(w().fry.resets,1)
        for i=1,6 do assert(a.point(i%2==0 and .8 or .2,.5,"Drag")) end
        eq(w().stage,"Boil");eq(math.floor(w().scores.fry+.5),80)
        eq(math.floor(r.LidScore(3)+.5),35);eq(math.floor(r.LidScore(7)+.5),100);eq(math.floor(r.LidScore(12.5)+.5),10)
        a.tick(7);assert(a.point(.5,.5,"Press"));assert(a.point(.5,.5,"Release"))
        local rice;for _,it in pairs(a.s.Read().items) do if it.recipeId=="MushroomRice" and it.stage=="SoupReady" then rice=it end end
        assert(rice,"rice ready");eq(math.floor(rice.scores.lid+.5),100);eq(rice.portions,1);assert(rice.score>90,"rice quality "..tostring(rice.score))
        -- A pot left alone opens itself late.
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Fish=1;s.metadata.bin.Clam=1;s.metadata.bin.Mushroom=1;s.metadata.bin.Rice=1;return true end)
        assert(a.c("Plate","Soup",{workId=rice.id}));a.c("Use","Depot")
    end)
    -- 2026-11-10 play report: a grilled-fish order with the herb carrot also on the board (same prep board); the
    -- stock runs out after the order and fish is gathered at night, stored, carried to the board and cooked.
    test("grilled fish starts at the prep board with night-gathered fish while the herb carrot is also on the menu",function()
        local a=setup();a.fish();a.herb();a.c("Use","Depot")
        a.d.StateStore.Commit(nil,function(s)local m=s.metadata;m.rep.star=2;m.rep.perks.recipes.HerbCarrot=true;m.rep.perks.recipes.HerbTea=true;m.menuSlots=3;m.bin.Carrot=(m.bin.Carrot or 0)+1;m.bin.Herb=m.bin.Herb+1;return true end)
        assert(a.c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}}));assert(a.c("RegisterMenu","Board",{ingredients={Carrot=1,Herb=1}}))
        assert(a.c("Use","Board"));a.tick(6)
        local st=a.s.Read();local fishOrder=false;for _,oid in ipairs(st.metadata.orderIds) do if st.orders[oid].recipeId=="HerbGrilledFish" then fishOrder=true end end
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Fish=0;s.metadata.bin.Herb=0;return true end)
        a.fish();assert(a.c("Use","Depot"));eq(a.s.Read().metadata.bin.Fish,1)
        assert(a.carry("Fish","Prep"));local ok=a.raw("StartCooking","Prep")
        assert(fishOrder);assert(ok)
    end)
    -- Plating table (user request 2026-11-08): the board takes the fish only; the grilled fish is carried to the plate,
    -- the herb brought there and laid on; a Scene without the plate station keeps the old grill plating.
    test("plating table: fish only at the board, the grilled fish is carried to the plate and the herb laid on there",function()
        local a=setup();a.open(1,0);eq(a.s.Read().stations.Plate.kind,"Plate")
        local ok,why=a.carry("Herb","Prep");eq(ok,false);eq(why,"WRONG_INGREDIENT");eq(a.s.Read().metadata.bin.Herb,1)
        ok,why=a.c("Use","Plate");eq(ok,false);eq(why,"GRILLED_DISH_REQUIRED")
        assert(a.carry("Fish","Prep"));assert(a.raw("StartCooking","Prep"));eq(a.s.Read().metadata.stats.used.Herb,0)
        a.cut();assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));a.grillFor(4.5);a.salt(12);assert(a.c("Alternate","Grill"));a.grillFor(4.5)
        local id=a.s.Read().stations.Grill.itemId;assert(a.c("FinishCooking","Grill",{workId=id}))
        local w=a.s.Read().items[id];eq(w.stage,"Grilled");eq(w.location,"Held");eq(a.s.Read().participants.owner.slots[1],id);eq(a.s.Read().stations.Grill.itemId,nil);eq(a.s.Read().participants.owner.taskId,nil)
        assert(w.scores.grill>=99)
        -- Onto the plate; the panel waits for the herb; only the recipe's topping goes on, once.
        assert(a.c("Use","Plate"));w=a.s.Read().items[id];eq(w.stage,"Plating");eq(w.location,"Plate");eq(a.s.Read().stations.Plate.itemId,id);eq(w.placed.fish,true)
        ok,why=a.c("Use","Plate");eq(ok,false);eq(why,"TOPPING_MISSING")
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Fish=1;return true end)
        ok,why=a.carry("Fish","Plate");eq(ok,false);eq(why,"WRONG_INGREDIENT")
        assert(a.carry("Herb","Plate"));eq(a.s.Read().metadata.stats.used.Herb,1);eq(a.s.Read().items[id].toppings.Herb,1);eq(a.s.Read().metadata.bin.Herb,0)
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Herb=1;return true end)
        ok,why=a.carry("Herb","Plate");eq(ok,false);eq(why,"INGREDIENT_LOADED");eq(a.s.Read().metadata.bin.Herb,1)
        -- A save mid-plating keeps the dish on the plate with its topping.
        local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        eq(b.s.Read().stations.Plate.itemId,id);eq(b.s.Read().items[id].toppings.Herb,1)
        -- Lay the herb on by drag; the plate action takes the finished dish; it serves the fish guest.
        assert(b.c("Use","Plate"));eq(b.s.Read().participants.owner.workId,id)
        b.point(.78,.78,"Press");b.point(.65,.4,"Drag");assert(b.point(.65,.4,"Release"))
        w=b.s.Read().items[id];eq(w.status,"Completed");eq(w.placed.herb,true);eq(b.s.Read().metadata.stats.completed,1);eq(b.s.Read().participants.owner.taskId,nil)
        assert(b.c("Plate","Plate",{workId=id}));eq(b.s.Read().participants.owner.slots[1],id);eq(b.s.Read().stations.Plate.itemId,nil);eq(b.s.Read().items[id].stage,"Ready")
        assert(b.serve());eq(b.s.Read().metadata.stats.sold,1)
        -- A session without the plate station loads the herb at the board and plates on the grill as before.
        local c=setup({noPlate=true});c.open(1,0);assert(c.carry("Herb","Prep"));local dish=c.cookFish();eq(c.s.Read().items[dish].status,"Completed");eq(c.s.Read().metadata.stats.used.Herb,1)
    end)
    -- Guest flow (user request 2026-11-08): continuous arrivals bounded by free chairs and the dishes left.
    test("guests keep coming while a chair is free and a dish is left; closing stops arrivals; an empty stock stops them too",function()
        local a=setup();local cfg=a.d.CRCookingRules.Config
        a.d.StateStore.Commit(nil,function(s)s.metadata.bin.Clam=4;return true end)
        assert(a.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(a.c("Use","Board"))
        local function ids() return a.s.Read().metadata.orderIds end
        local function leave(i) a.d.StateStore.Commit(nil,function(s)s.orders[s.metadata.orderIds[i]].customerState="Leaving";return true end) end
        eq(#ids(),2);a.tick(cfg.arrivalGap+1);eq(#ids(),2)
        -- One free chair, one arrival per gap; the stock (4 soups) minus the orders waiting bounds the line.
        leave(1);a.tick(cfg.arrivalGap+.5);eq(#ids(),3)
        leave(2);a.tick(cfg.arrivalGap+.5);eq(#ids(),4)
        leave(3);a.tick(cfg.arrivalGap*2);eq(#ids(),4)
        -- Closing time: the first board use stops arrivals; the day closes when the last guest has left.
        local b=setup();b.d.StateStore.Commit(nil,function(s)s.metadata.bin.Clam=10;return true end)
        assert(b.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(b.c("Use","Board"));eq(#b.s.Read().metadata.orderIds,2)
        assert(b.c("Use","Board"));eq(b.s.Read().metadata.closing,true)
        b.d.StateStore.Commit(nil,function(s)for _,o in pairs(s.orders) do o.customerState="Leaving";o.customerTime=0 end;return true end)
        eq(b.c("Use","Board"),false);b.tick(cfg.arrivalGap+1);eq(#b.s.Read().metadata.orderIds,2)
        assert(b.c("Use","Board"));eq(b.s.Read().metadata.period,"Closed");eq(b.s.Read().metadata.summary.guests.left,2)
        -- A tent brings campers: the gap shrinks by tentGap per tent built.
        local c=setup();c.d.StateStore.Commit(nil,function(s)s.metadata.bin.Clam=10;s.metadata.builds.Tent={stage="Built",Wood=0,Stone=0};return true end)
        assert(c.c("RegisterMenu","Board",{ingredients={Clam=1}}));assert(c.c("Use","Board"))
        c.d.StateStore.Commit(nil,function(s)s.orders[s.metadata.orderIds[1]].customerState="Leaving";return true end)
        c.tick(cfg.arrivalGap-cfg.tentGap+.5);eq(#c.s.Read().metadata.orderIds,3)
        -- The save keeps the closing flag and the arrival clock.
        local json=require("cjson");local d2=setup();assert(d2.s.Restore(json.decode(json.encode(b.s.Export())),"owner"));eq(d2.s.Read().metadata.closing,nil);eq(d2.s.Read().metadata.period,"Closed")
    end)
    -- Storage slots (user request 2026-11-08): the owner arranges the Depot bin and the bag; the order is saved.
    test("storage slots are rearranged by the owner and the order survives a save",function()
        local a=setup();local r=a.d.CRCookingRules;local m=a.s.Read().metadata
        eq(#m.binOrder,6);eq(m.binOrder[1],"Fish");eq(m.binOrder[6],"Rice");eq(a.s.Read().participants.owner.bagOrder[2],"Clam")
        assert(a.c("ArrangeSlot",nil,{scope="Bin",item="Herb",slot=1}));m=a.s.Read().metadata;eq(m.binOrder[1],"Herb");eq(m.binOrder[3],"Fish")
        assert(a.c("ArrangeSlot",nil,{scope="Bag",item="Rice",slot=1}));eq(a.s.Read().participants.owner.bagOrder[1],"Rice");eq(a.s.Read().participants.owner.bagOrder[6],"Fish")
        local ok,why=a.c("ArrangeSlot",nil,{scope="Bin",item="Gold",slot=1});eq(ok,false);eq(why,"BAD_SLOT")
        ok,why=a.c("ArrangeSlot",nil,{scope="Bin",item="Fish",slot=7});eq(ok,false);eq(why,"BAD_SLOT")
        -- Empty slots: a missing kind takes the first free slot; unknown or repeated entries are dropped.
        local fixed=r.NormalizeOrder({"Herb",false,"Herb","Moon",false,"Fish"});eq(fixed[1],"Herb");eq(fixed[2],"Clam");eq(fixed[3],"Carrot");eq(fixed[4],"Mushroom");eq(fixed[5],"Rice");eq(fixed[6],"Fish")
        local order={"Fish",false,"Herb",false,false,false};assert(r.ArrangeOrder(order,"Fish",5));eq(order[1],false);eq(order[5],"Fish")
        local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        eq(b.s.Read().metadata.binOrder[1],"Herb");eq(b.s.Read().participants.owner.bagOrder[1],"Rice")
        local old=json.decode(json.encode(a.s.Export()));old.state.metadata.binOrder=nil;old.state.participants.owner.bagOrder={"Rice","Rice"}
        local c=setup();assert(c.s.Restore(old,"owner"));eq(c.s.Read().metadata.binOrder[1],"Fish");eq(c.s.Read().participants.owner.bagOrder[1],"Rice");eq(c.s.Read().participants.owner.bagOrder[2],"Fish")
    end)
    -- 2026-11-09 play fixes: a menu kept from yesterday opens the night with one board press; star 2 is reachable on day 1
    -- (2026-11-10: rating 25, two grilled fish, a 60 G shift).
    test("one board press opens the night when the menu is already on the board, and star 2 needs 15 / 2 fish / 60 G",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.registered.ClamSoup=true;s.metadata.bin.Clam=2;return true end)
        eq(a.s.Read().metadata.period,"Day");assert(a.c("Use","Board"));eq(a.s.Read().metadata.period,"Business");eq(#a.s.Read().metadata.orderIds,2)
        -- No menu: the press is refused and the day stays as it was.
        local b=setup();local ok,why=b.c("Use","Board");eq(ok,false);eq(why,"NO_REGISTERED_MENU");eq(b.s.Read().metadata.period,"Day")
        local g=a.d.CRCookingRules.StarGoal(1);eq(g.rep,15);eq(g.dish,"HerbGrilledFish");eq(g.serve,2);eq(g.shift,60)
        a.d.StateStore.Commit(nil,function(s)local rep=s.metadata.rep;rep.points=15;rep.served.HerbGrilledFish=2;rep.bestShift=60;return true end)
        assert(a.c("ClaimStar"));eq(a.s.Read().metadata.rep.star,2)
    end)
    return report
 end
 return api
end
