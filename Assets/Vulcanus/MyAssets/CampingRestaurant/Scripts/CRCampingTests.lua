-- Isolated solo loop regression tests; use only MCP-exported project source.
---@class CRCampingTests: MetaTables
---@type CRCampingTests: MetaTables
local this=__CREATOR__.new()
function this.Create()
 local api={}
 function api.Run(f)
    local report={cases={},passed=0,failed=0}
    local function test(name,fn) local ok,why=pcall(fn);report.cases[#report.cases+1]={name=name,passed=ok,reason=tostring(why)};if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end end
    local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
    local function setup()
        local d={};for _,n in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do d[n]=f[n].Create(d) end
        local near=true;d.WorldAdapter={CanReach=function() return near end};d.ServingFactory=f.ServingService
        local s=f.CRCampingSession.Create(d)
        local stations={Herb={x=-13,y=0,z=0},Fish={x=17,y=0,z=4},Clam={x=10,y=0,z=-5},Depot={x=-1,y=0,z=2},Prep={x=-9,y=0,z=5},Grill={x=-5,y=0,z=5},Soup={x=-1,y=0,z=5},Table={x=-7,y=0,z=-4},Board={x=2,y=0,z=-2}}
        assert(s.Initialize("owner","session",stations,1));local seq=0
        local function c(action,target,extra)
            seq=seq+1;local cmd=extra or {};local state=s.Read();cmd.action=action;cmd.target=target;cmd.commandId=seq;cmd.sessionId=state.sessionId;cmd.epoch=state.epoch
            local ok,why=s.Command("owner",cmd);return ok,why,cmd
        end
        local function tick(seconds) for i=1,math.ceil(seconds/.05) do assert(s.Tick(.05)) end end
        local function point(x,y,edge)
            local p=s.Read().participants.owner;return c(p.farming and "FarmPointer" or "Pointer",nil,{x=x,y=y,edge=edge,workId=p.workId,taskId=p.taskId})
        end
        local function herb() assert(c("Use","Herb"));local leaf;for i,v in ipairs(d.CRCookingRules.Config.leaves) do if v.mature and not s.Read().participants.owner.farming.leaves[i] then leaf=v;break end end;assert(point(leaf.x,leaf.y,"Press"));point(.87,.22,"Drag");assert(point(.87,.22,"Release"));c("Cancel") end
        local function clam()
            assert(c("Use","Clam"));point(.2,.5,"Press")
            for i=1,4 do point(i%2==1 and .6 or .2,.5,"Drag") end
            point(.2,.5,"Release");point(.42,.5,"Press");point(.87,.22,"Drag");assert(point(.87,.22,"Release"));c("Cancel")
        end
        local function fish()
            tick(d.CRCookingRules.Config.spearCooldown)
            assert(c("Use","Fish"));local p=s.Read().participants.owner
            local t=(p.farming.elapsed+.3)*d.CRCookingRules.Config.fishSpeed+1.9
            point(.38+.25*math.sin(t),.5+.3*math.cos(t*.77),"Press")
            assert(c("Spear",nil,{taskId=p.taskId}));tick(.31);c("Cancel")
        end
        local function open(fishCount,soupBatches)
            for i=1,fishCount do fish();herb() end
            for i=1,soupBatches*3 do clam() end
            c("Use","Depot")
            if fishCount>0 then assert(c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1}})) end
            if soupBatches>0 then assert(c("RegisterMenu","Board",{ingredients={Clam=3}})) end
            assert(c("Use","Board"));tick(6)
        end
        local function finishStage()
            local p=s.Read().participants.owner;return c("FinishStage",nil,{taskId=p.taskId,workId=p.workId})
        end
        local function cookFish(burn)
            assert(c("StartCooking","Prep"))
            for line=1,3 do point(.1,line*.25,"Press");for i=1,32 do point(.1+i*.025,line*.25,"Drag") end;point(.9,line*.25,"Release") end
            assert(c("Use","Prep"));assert(c("Use","Grill"));tick(burn and 14 or 9);assert(c("Alternate","Grill"));tick(9)
            local id=s.Read().stations.Grill.itemId;assert(c("FinishCooking","Grill",{workId=id}))
            point(.2,.55,"Press");point(.65,.4,"Drag");assert(point(.65,.4,"Release"))
            point(.78,.78,"Press");point(.65,.4,"Drag");assert(point(.65,.4,"Release"))
            assert(c("Plate","Grill",{workId=id}));return id
        end
        local function cookSoup(unbalanced)
            assert(c("StartCooking","Soup"))
            for _,patch in ipairs(d.CRCookingRules.Config.dirt) do
                point(patch.x-.04,patch.y,"Press")
                for i=1,20 do point(patch.x+(i%2==1 and .04 or -.04),patch.y,"Drag") end
                point(patch.x,patch.y,"Release")
            end
            assert(finishStage());point(.8,.5,"Press")
            for i=1,100 do tick(.1);point(.5+.3*math.cos(i*.2),.5+.3*math.sin(i*.2),"Drag") end
            point(.8,.5,"Release")
            for i=1,3 do for j=1,4 do point(.18,.7,"Press");point(unbalanced and .4 or (.4+(i-1)*.22),.3,"Drag");point(unbalanced and .4 or (.4+(i-1)*.22),.3,"Release") end end
            assert(finishStage());return s.Read().stations.Soup.itemId
        end
        return {s=s,c=c,tick=tick,point=point,herb=herb,clam=clam,fish=fish,open=open,cookFish=cookFish,cookSoup=cookSoup,finish=finishStage,d=d,near=function(v)near=v end}
    end
    local function grillSetup()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"))
        for line=1,3 do a.point(.1,line*.25,"Press");for i=1,32 do a.point(.1+i*.025,line*.25,"Drag") end;a.point(.9,line*.25,"Release") end
        assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));a.tick(9)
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
        assert(a.c("FinishCooking","Grill",{workId=id}));ok,why=a.c("Alternate","Grill",{workId=id,expectedFace=1});eq(ok,false);eq(why,"WRONG_STAGE")
    end)
    test("spatula flip survives panel exit and save restore with heat intact",function()
        local a,id=grillSetup();assert(a.c("Alternate","Grill",{workId=id,expectedFace=1}));a.tick(2);assert(a.c("Cancel"))
        local before=a.s.Read().items[id];local record=a.s.Export();assert(a.s.Restore(record,"owner","restored"))
        local after=a.s.Read().items[id];eq(after.face,2);eq(after.heat[1],before.heat[1]);eq(after.heat[2],before.heat[2])
        assert(a.c("Alternate","Grill",{workId=id,expectedFace=2}));eq(a.s.Read().items[id].face,1)
    end)
    local r=f.CRCookingRules.Create()
    test("cut accepts visible start badge edges without free progress",function()
        for _,offset in ipairs({-.105,.105}) do
            local c=r.NewCut();r.Cut(c,.1,.25+offset,true,false);eq(c.down,true);eq(c.good,0)
            r.Cut(c,.1,.25+offset,false,true);eq(c.line,1)
        end
    end)
    test("recorded finish badge release advances once and survives reentry",function()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"))
        local id=a.s.Read().participants.owner.workId
        assert(a.point(.1,.25,"Press"))
        for i=1,16 do assert(a.point(.1+(.84551134611431-.1)*i/16,.25,"Drag")) end
        eq(a.s.Read().items[id].cut.line,1)
        assert(a.point(.84551134611431,.25,"Release"));eq(a.s.Read().items[id].cut.line,2)
        assert(a.point(.84551134611431,.25,"Release"));eq(a.s.Read().items[id].cut.line,2)
        assert(a.c("Cancel"));assert(a.c("Use","Prep"));eq(a.s.Read().items[id].cut.line,2)
        eq(a.s.Read().metadata.stats.used.Fish,1);eq(a.s.Read().metadata.stats.used.Herb,1)
    end)
    test("cut middle start and off-guide start cannot complete a line",function()
        for _,start in ipairs({{.5,.25},{.1,.5}}) do
            local c=r.NewCut();r.Cut(c,start[1],start[2],true,false)
            r.Cut(c,.9,.25,false,false);r.Cut(c,.9,.25,false,true);eq(c.line,1);eq(c.good,0)
        end
    end)
    test("specified 90/80 quality and 46 gold example",function()eq(r.Quality("HerbGrilledFish",{cut=90,grill=80}),83);local gold,aff,s,base,tip,bonus=r.Reward("HerbGrilledFish",83,true);eq(gold,46);eq(aff,3);eq(s,88);eq(base,40);eq(tip,6);eq(bonus,5)end)
    test("percentage tips per soup serving at 28 gold",function()for _,x in ipairs({{90,35,4},{80,32,3},{60,29,2},{59,28,1}}) do local gold,aff=r.Reward("ClamSoup",x[1],false);eq(gold,x[2]);eq(aff,x[3]) end end)
    test("stir reaches full score at 90 percent of the window",function()eq(r.StirScore(9),100);eq(r.StirScore(10),100);eq(math.floor(r.StirScore(4.5)+.5),50);eq(r.StirScore(0),0)end)
    test("soup weighted quality and rounding",function()eq(r.Quality("ClamSoup",{wash=90,stir=80,portion=70}),79)end)
    test("static touch cannot wash",function()local w={};for i=1,50 do r.Wash(w,.22,.4,i==1 and "Press" or "Drag") end;eq(r.WashScore(w),0)end)
    test("straight back and forth cannot stir",function()local w={good=0};for i=1,100 do r.Stir(w,i%2==1 and .2 or .8,.5,"Drag",i*.1) end;eq(w.good,0)end)
    test("small arc reversal cannot stir",function()local w={good=0};for i=1,100 do local a=i%2==1 and .2 or .3;r.Stir(w,.5+.3*math.cos(a),.5+.3*math.sin(a),"Drag",i*.1) end;eq(w.good,0)end)
    test("random cutting does not earn high score",function()local w=r.NewCut();for i=1,3 do r.Cut(w,.1,i*.25,true);r.Cut(w,.9,1) end;assert(r.CutScore(w)<35)end)
    test("new game has no free materials or money",function()local a=setup();eq(a.s.Read().metadata.coins,0);eq(a.s.Read().participants.owner.bag.Herb,0)end)
    test("solo harvest is three per ingredient and bag holds twelve",function()local a=setup();local st=a.s.Read().stations;eq(st.Fish.remaining,3);eq(st.Clam.remaining,3);eq(st.Herb.remaining,3);eq(a.d.CRCookingRules.Config.bagCapacity,12)end)
    test("solo day admits three guests even with spare portions",function()local a=setup();a.open(2,1);eq(#a.s.Read().metadata.orderIds,3);local b=setup();b.open(1,0);eq(#b.s.Read().metadata.orderIds,1)end)
    test("restore caps legacy node remaining to the current quota",function()local a=setup();a.herb();local record=a.s.Export();record.state.stations.Fish.remaining=5;record.state.stations.Clam.remaining=9;local b=setup();assert(b.s.Restore(record,"owner"));local st=b.s.Read().stations;eq(st.Fish.remaining,3);eq(st.Clam.remaining,3);eq(st.Herb.remaining,2)end)
    test("herb must drag mature leaf",function()local a=setup();a.c("Use","Herb");eq(a.s.Read().participants.owner.bag.Herb,0);a.point(.4,.27,"Press");a.point(.87,.22,"Release");eq(a.s.Read().participants.owner.bag.Herb,0);a.point(.22,.45,"Press");a.point(.87,.22,"Drag");a.point(.87,.22,"Release");eq(a.s.Read().participants.owner.bag.Herb,1);a.point(.87,.22,"Release");eq(a.s.Read().participants.owner.bag.Herb,1)end)
    test("clam discovery separate from inventory award",function()local a=setup();a.c("Use","Clam");a.point(.2,.5,"Press");for i=1,4 do a.point(i%2==1 and .6 or .2,.5,"Drag") end;eq(a.s.Read().participants.owner.farming.sand,1);eq(a.s.Read().participants.owner.bag.Clam,0);a.c("Cancel");a.c("Use","Clam");eq(a.s.Read().participants.owner.farming.sand,1)end)
    test("stationary clam touch cannot reveal",function()local a=setup();a.c("Use","Clam");a.point(.2,.5,"Press");for i=1,20 do a.point(.2,.5,"Drag") end;eq(a.s.Read().participants.owner.farming.sand,0)end)
    test("spear resolves at impact and cooldown rejects duplicates",function()local a=setup();a.fish();eq(a.s.Read().participants.owner.bag.Fish,1);a.c("Use","Fish");local p=a.s.Read().participants.owner;local ok,why,cmd=a.c("Spear",nil,{taskId=p.taskId});eq(ok,false)end)
    test("quantity transfer atomic and duplicate safe",function()local a=setup();a.herb();local ok,why,cmd=a.c("Transfer",nil,{item="Herb",quantity=1,direction="Deposit"});assert(ok);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.bin.Herb,1);eq(a.s.Read().participants.owner.bag.Herb,0);assert(a.c("Transfer",nil,{item="Herb",quantity=1,direction="Withdraw"}));eq(a.s.Read().metadata.bin.Herb,0)end)
    test("invalid quantity cannot alter stock",function()local a=setup();a.herb();eq(a.c("Transfer",nil,{item="Herb",quantity=-1,direction="Deposit"}),false);eq(a.c("Transfer",nil,{item="Herb",quantity=.5,direction="Deposit"}),false);eq(a.s.Read().participants.owner.bag.Herb,1)end)
    test("insufficient ingredients never start cooking",function()local a=setup();eq(a.c("StartCooking","Prep"),false);eq(a.s.Read().stations.Prep.itemId,nil)end)
    test("cooking charges once and restores on reentry",function()local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local w=a.s.Read().participants.owner.workId;a.point(.1,.25,"Press");a.point(.5,.25,"Drag");a.c("Cancel");assert(a.c("Use","Prep"));eq(a.s.Read().participants.owner.workId,w);eq(a.s.Read().metadata.stats.used.Fish,1);assert(a.s.Read().items[w].cut.good>0)end)
    test("wrong attempt pointer rejected after reopen",function()local a=setup();a.open(1,0);a.c("StartCooking","Prep");local p=a.s.Read().participants.owner;a.c("Cancel");a.c("Use","Prep");eq(a.c("Pointer",nil,{workId=p.workId,taskId=p.taskId,x=.9,y=.25,edge="Drag"}),false)end)
    test("grilled fish completes through drag plating",function()local a=setup();a.open(1,0);local id=a.cookFish();eq(a.s.Read().items[id].quality,"Ready");eq(a.s.Read().items[id].status,"Completed");eq(a.s.Read().metadata.stats.completed,1);assert(a.s.Read().items[id].score>=95)end)
    test("late burnt fish still yields lower quality",function()local a=setup();a.open(1,0);local id=a.cookFish(true);local q=a.s.Read().items[id].score;assert(q>=0 and q<70)end)
    test("wrong dish is not consumed",function()local a=setup();a.open(1,1);local batch=a.cookSoup();a.c("Plate","Soup",{workId=batch});local held=a.s.Read().participants.owner.slots[1];eq(a.c("Use","Table"),false);eq(a.s.Read().participants.owner.slots[1],held);eq(a.s.Read().metadata.coins,0)end)
    test("one order cannot pay twice even with new command",function()local a=setup();a.open(1,0);a.cookFish();local ok,why,cmd=a.c("Use","Table");assert(ok,why);local gold=a.s.Read().metadata.coins;assert(a.s.Command("owner",cmd));eq(a.c("Use","Table"),false);eq(a.s.Read().metadata.coins,gold);eq(a.s.Read().metadata.stats.sold,1)end)
    test("soup three portions consume exactly three clams",function()local a=setup();a.open(0,1);local id=a.cookSoup();eq(a.s.Read().items[id].portions,3);eq(a.s.Read().metadata.stats.used.Clam,3);for i=1,3 do assert(a.c("Plate","Soup",{workId=id}));a.tick(8);assert(a.c("Use","Table"));a.tick(8) end;eq(a.s.Read().metadata.stats.sold,3);eq(a.s.Read().stations.Soup.itemId,nil);eq(a.c("Plate","Soup",{workId=id}),false)end)
    test("uneven portions lower distribution score",function()local a=setup();a.open(0,1);local id=a.cookSoup(true);assert(a.s.Read().items[id].scores.portion<50)end)
    test("close refuses customers still present",function()local a=setup();a.open(1,0);eq(a.c("Use","Board"),false);eq(a.s.Read().metadata.period,"Business")end)
    test("full day summary and next day retain earnings",function()local a=setup();a.open(1,0);a.cookFish();assert(a.c("Use","Table"));a.tick(8);assert(a.c("Use","Board"));local m=a.s.Read().metadata;eq(m.summary.sales,40);eq(m.summary.sold,1);eq(m.summary.used.Fish,1);assert(a.c("Use","Board"));eq(a.s.Read().metadata.day,2);eq(a.s.Read().metadata.coins,m.coins);eq(a.s.Read().metadata.stats.sold,0)end)
    test("save restore preserves work and prevents old epoch replay",function()local a=setup();a.open(1,0);local ok,why,cmd=a.c("StartCooking","Prep");assert(ok);a.point(.1,.25,"Press");a.point(.5,.25,"Drag");local record=a.s.Export();local b=setup();assert(b.s.Restore(record,"owner"));eq(b.s.Read().metadata.stats.used.Fish,1);eq(b.s.Read().participants.owner.taskId,nil);assert(b.c("Use","Prep"));eq(b.s.Command("owner",cmd),false);eq(b.s.Read().metadata.stats.used.Fish,1)end)
    test("wrong owner and corrupt save are rejected",function()local a=setup();local record=a.s.Export();local b=setup();eq(b.s.Restore(record,"intruder"),false);record.state.metadata.day=-3;eq(b.s.Restore(record,"owner"),false)end)
    test("placement rejects sea, lane, furniture and duplicate debit",function()local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=100;return true end);eq(a.c("PlaceTable",nil,{x=17,z=0,rotation=0}),false);eq(a.c("PlaceTable",nil,{x=0,z=-5,rotation=0}),false);eq(a.c("PlaceTable",nil,{x=-7,z=-4,rotation=0}),false);local ok,why,cmd=a.c("PlaceTable",nil,{x=4,z=-7,rotation=90});assert(ok,why);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.coins,40);eq(#a.s.Read().metadata.tableIds,2);assert(a.c("PlaceTable",nil,{tableId="Table2",x=4,z=-7,rotation=0}));eq(a.s.Read().metadata.coins,40)end)
    test("out of range and alien user cannot mutate",function()local a=setup();a.near(false);eq(a.c("Use","Herb"),false);eq(a.s.Command("alien",{action="Use",target="Herb",sessionId="session",epoch=1,commandId=1}),false)end)
    test("real JSON round trip preserves cut coverage without duplicate credit",function()
        local json=require("cjson");local a=setup();a.open(1,0);a.c("StartCooking","Prep")
        a.point(.1,.25,"Press");a.point(.5,.25,"Drag")
        local record=json.decode(json.encode(a.s.Export()));local b=setup();assert(b.s.Restore(record,"owner"))
        assert(b.c("Use","Prep"));local wid=b.s.Read().participants.owner.workId;local before=b.s.Read().items[wid].cut.good
        b.point(.1,.25,"Press");b.point(.5,.25,"Drag")
        assert(b.s.Read().items[wid].cut.good<=before+.03);eq(b.s.Read().metadata.stats.used.Fish,1)
    end)
    test("real JSON round trip preserves mature leaf acquisition",function()
        local json=require("cjson");local a=setup();a.c("Use","Herb")
        a.point(.48,.7,"Press");a.point(.87,.22,"Drag");a.point(.87,.22,"Release")
        local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"));assert(b.c("Use","Herb"))
        b.point(.48,.7,"Press");b.point(.87,.22,"Drag");b.point(.87,.22,"Release")
        eq(b.s.Read().participants.owner.bag.Herb,1)
    end)
    test("complete mixed-menu day furniture purchase and JSON restart",function()
        local json=require("cjson");local a=setup();a.open(2,1)
        a.cookFish();assert(a.c("Use","Table"));a.tick(8)
        local batch=a.cookSoup();assert(a.c("Plate","Soup",{workId=batch}));assert(a.c("Use","Table"));a.tick(8)
        a.cookFish();assert(a.c("Use","Table"));a.tick(8)
        assert(a.c("Use","Board"));local m=a.s.Read().metadata
        eq(m.summary.sold,3);eq(m.summary.completed,5);eq(m.summary.sales,108)
        eq(m.summary.used.Fish,2);eq(m.summary.used.Herb,2);eq(m.summary.used.Clam,3)
        assert(a.c("PlaceTable",nil,{x=4,z=-7,rotation=90}));assert(a.c("Use","Board"))
        local before=a.s.Read();local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        local after=b.s.Read();eq(after.metadata.day,2);eq(after.metadata.coins,0)
        assert(b.s.SetBalance(before.metadata.coins));eq(b.s.Read().metadata.coins,before.metadata.coins)
        eq(#after.metadata.tableIds,2);eq(after.metadata.layout.Table2.rotation,90)
        eq(after.metadata.friendship.penguin1,before.metadata.friendship.penguin1)
    end)

    test("discarded unaffordable work lets guests leave without reward",function()
        local a=setup();a.open(1,0);assert(a.c("StartCooking","Prep"));local id=a.s.Read().participants.owner.workId
        assert(a.c("Discard","Prep",{workId=id}));a.tick(8);assert(a.c("Use","Board"))
        eq(a.s.Read().metadata.coins,0);eq(a.s.Read().metadata.stats.sold,0);eq(a.s.Read().metadata.stats.used.Fish,1)
    end)
    test("placement blocks actual lamp stump and fixed chairs",function()
        local a=setup();a.d.StateStore.Commit(nil,function(s)s.metadata.period="Closed";s.metadata.coins=100;return true end)
        eq(a.c("PlaceTable",nil,{x=-4,z=-7,rotation=0}),false)
        eq(a.c("PlaceTable",nil,{tableId="Table",x=-7,z=-7,rotation=0}),false)
        eq(a.s.Read().metadata.coins,100)
    end)

    test("held fish can be parked, soup started once, and fish retrieved for serving",function()
        local a=setup();a.open(1,1);local dish=a.cookFish()
        local before=a.s.Read().metadata.bin.Clam
        local ok,why=a.c("StartCooking","Soup");eq(ok,false);eq(why,"HANDS_BUSY");eq(a.s.Read().metadata.bin.Clam,before)
        assert(a.c("Use","Depot"));eq(a.s.Read().participants.owner.slots[1],nil);eq(a.s.Read().stations.Depot.itemId,dish)
        local ok,why,cmd=a.c("StartCooking","Soup");assert(ok,why);assert(a.s.Command("owner",cmd));eq(a.s.Read().metadata.stats.used.Clam,3)
        assert(a.c("Cancel"));assert(a.c("Use","Depot"));eq(a.s.Read().participants.owner.slots[1],dish)
        assert(a.c("Use","Table"));eq(a.s.Read().metadata.stats.sold,1)
        assert(a.c("Use","Soup"));eq(a.s.Read().metadata.stats.used.Clam,3)
    end)
    test("parked completed dish survives JSON restore and serves only once",function()
        local a=setup();a.open(1,1);local dish=a.cookFish();assert(a.c("Use","Depot"))
        local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        eq(b.s.Read().stations.Depot.itemId,dish);assert(b.c("Use","Depot"))
        local ok,why,cmd=b.c("Use","Table");assert(ok,why);assert(b.s.Command("owner",cmd))
        eq(b.s.Read().metadata.stats.sold,1);eq(b.s.Read().participants.owner.slots[1],nil)
        assert(b.c("StartCooking","Soup"));eq(b.s.Read().metadata.stats.used.Clam,3)
    end)
    test("cannot resume plating with another finished dish in hand",function()
        local a=setup();a.open(2,0);local held=a.cookFish();assert(a.c("Use","Depot"))
        assert(a.c("StartCooking","Prep"))
        for line=1,3 do a.point(.1,line*.25,"Press");a.point(.9,line*.25,"Drag");a.point(.9,line*.25,"Release") end
        assert(a.c("Use","Prep"));assert(a.c("Use","Grill"));local id=a.s.Read().stations.Grill.itemId
        assert(a.c("FinishCooking","Grill",{workId=id}));assert(a.c("Cancel"));assert(a.c("Use","Depot"))
        local ok,why=a.c("Use","Grill");eq(ok,false);eq(why,"HANDS_BUSY");eq(a.s.Read().participants.owner.slots[1],held)
        eq(a.s.Read().participants.owner.taskId,nil);eq(a.s.Read().items[id].stage,"Plating")
    end)
    test("soup release once, cancel and restore preserve portions without stale ladle",function()
        local a=setup();a.open(0,1);assert(a.c("StartCooking","Soup"));assert(a.finish());a.tick(11)
        local id=a.s.Read().participants.owner.workId
        assert(a.point(.4,.3,"Release"));eq(a.s.Read().items[id].liquid,3)
        assert(a.point(.18,.7,"Press"));assert(a.point(.4,.3,"Release"));eq(a.s.Read().items[id].liquid,2.75)
        assert(a.point(.4,.3,"Release"));eq(a.s.Read().items[id].liquid,2.75)
        assert(a.point(.18,.7,"Press"));assert(a.c("Cancel"));assert(a.c("Use","Soup"));assert(a.point(.62,.3,"Release"))
        eq(a.s.Read().items[id].liquid,2.75);eq(a.s.Read().items[id].amounts[1],.25)
        assert(a.point(.18,.7,"Press"));local json=require("cjson");local b=setup();assert(b.s.Restore(json.decode(json.encode(a.s.Export())),"owner"))
        assert(b.c("Use","Soup"));assert(b.point(.84,.3,"Release"));eq(b.s.Read().items[id].liquid,2.75)
        eq(b.s.Read().metadata.stats.used.Clam,3)
        for i=1,3 do for j=1,(i==1 and 3 or 4) do assert(b.point(.18,.7,"Press"));assert(b.point(.4+(i-1)*.22,.3,"Release")) end end
        eq(b.s.Read().items[id].liquid,0);assert(b.finish());eq(b.s.Read().items[id].portions,3);eq(b.s.Read().items[id].scores.portion,100)
        eq(b.s.Read().metadata.stats.completed,3);eq(b.finish(),false);eq(b.s.Read().metadata.stats.completed,3)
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
    return report
 end
 return api
end
