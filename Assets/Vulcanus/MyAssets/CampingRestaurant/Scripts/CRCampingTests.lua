-- Isolated rules and integration tests. Never attached to a Scene.
---@class CRCampingTests: MetaTables
---@type CRCampingTests: MetaTables
local this=__CREATOR__.new()
function this.Create()
 local api={}
 function api.Run(f)
    local report={cases={},passed=0,failed=0}
    local function test(name,fn)
        local ok,why=pcall(fn)
        report.cases[#report.cases+1]={name=name,passed=ok,reason=tostring(why)}
        if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
    end
    local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
    local function setup(noMenu)
        local d={}
        for _,n in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do d[n]=f[n].Create(d) end
        local reachable=true
        d.WorldAdapter={CanReach=function() return reachable end};d.ServingFactory=f.ServingService
        local session=f.CRCampingSession.Create(d)
        local stations={};for _,key in ipairs({"Herb","Fish","Clam","Depot","Prep","Grill","Soup","Table","Board"}) do stations[key]={x=0,y=0,z=0} end
        assert(session.Initialize("owner","session",stations,1))
        -- Existing integration fixtures start with recipes already learned; menu tests start empty.
        if not noMenu then d.StateStore.Commit(nil,function(s)
            s.metadata.registered={HerbGrilledFish=true,ClamSoup=true};return true
        end) end
        local seq=0
        local function cmd(action,target,extra)
            seq=seq+1;local c=extra or {};local s=session.Read()
            c.commandId=seq;c.sessionId=s.sessionId;c.epoch=s.epoch;c.action=action;c.target=target
            if (action=="Plate" or action=="FinishCooking") and not c.workId then c.workId=s.stations[target].itemId end
            local ok,why=session.Command("owner",c);return ok,why,c
        end
        local function harvest(key,n)
            for _=1,n do
                assert(cmd("Use",key))
                if key=="Fish" then
                    session.Tick(3.2)
                    local p=session.Read().participants.owner;local v=p.farming
                    assert(cmd("FarmPointer",nil,{taskId=p.taskId,x=v.fishX,y=v.fishY,edge="Press"}))
                    assert(cmd("Spear",nil,{taskId=p.taskId}));session.Tick(.31)
                    cmd("Cancel")
                elseif key=="Clam" then
                    local task=session.Read().participants.owner.taskId
                    local function point(x,y,edge) assert(cmd("FarmPointer",nil,{taskId=task,x=x,y=y,edge=edge})) end
                    point(.2,.5,"Press")
                    for sweep=1,4 do
                        for step=0,4 do point(sweep%2==1 and .2+step*.1 or .6-step*.1,.5,"Drag") end
                    end
                    point(.2,.5,"Release");point(.42,.5,"Press");point(.87,.22,"Drag");point(.87,.22,"Release")
                    cmd("Cancel")
                end
            end
        end
        local function cut()
            local w=session.Read().participants.owner.workId;local task=session.Read().participants.owner.taskId
            for line=1,3 do
                assert(cmd("Pointer",nil,{workId=w,taskId=task,x=.1,y=.25*line,edge="Press"}))
                for step=1,8 do assert(cmd("Pointer",nil,{workId=w,taskId=task,x=.1+step*.1,y=.25*line,edge="Drag"})) end
            end
        end
        local function stock()
            harvest("Fish",2);harvest("Herb",2);harvest("Clam",3);assert(cmd("Use","Depot"))
        end
        return session,cmd,harvest,cut,stock,function(v)reachable=v end,d
    end
    local rules=f.CRCookingRules.Create()
    test("heat boundary scores",function() eq(rules.HeatScore(0),0);eq(rules.HeatScore(65),100);eq(rules.HeatScore(80),100);eq(rules.HeatScore(90),50);eq(rules.HeatScore(100),0) end)
    test("tip rounding and affinity tiers",function() local a,b=rules.Reward("ClamSoup",90,false);eq(a,19);eq(b,4);local c,d=rules.Reward("HerbGrilledFish",59,false);eq(c,40);eq(d,1) end)
    test("cut backtracking never adds credit",function() local c=rules.NewCut();rules.Cut(c,.1,.25,true);rules.Cut(c,.5,.25);local before=c.good;rules.Cut(c,.2,.25);rules.Cut(c,.5,.25);eq(c.good,before) end)
    test("off-line cutting loses accuracy",function() local c=rules.NewCut();for line=1,3 do rules.Cut(c,.1,.25*line,true);rules.Cut(c,.9,1) end;assert(rules.CutScore(c)<40) end)
    test("stir no input zero / 90 percent full",function()eq(rules.StirScore(0),0);eq(rules.StirScore(7.2),100)end)
    test("harvest is finite and day-only",function()
        local s,c,h=setup();h("Fish",3);eq(s.Read().stations.Fish.remaining,0);eq(c("Use","Fish"),false)
        c("Use","Depot");h("Herb",1);c("Use","Depot");c("Use","Board");c("Use","Board");eq(c("Use","Clam"),false)
    end)
    test("bag capacity checked before task",function()
        local s,c,h,cut,stock,reach,d=setup()
        d.StateStore.Commit(nil,function(v)v.participants.owner.bag.Fish=12;return true end)
        eq(c("Use","Clam"),false);eq(s.Read().stations.Clam.remaining,3)
    end)
    test("moving away cancels harvest without reward",function()local s,c,h,cut,stock,reach=setup();c("Use","Fish");reach(false);s.Tick(2);eq(s.Read().participants.owner.bag.Fish,0);eq(s.Read().stations.Fish.remaining,3)end)
    test("deposit keeps personal warehouse separate",function()local s,c,h=setup();h("Herb",2);c("Use","Depot");eq(s.Read().metadata.bin.Herb,2);eq(s.Read().participants.owner.bag.Herb,0);eq(s.Read().metadata.personalWarehouse,nil)end)
    test("duplicate harvest command cannot award twice",function()local s,c=setup();local ok,why,command=c("Use","Herb");assert(s.Command("owner",command));eq(s.Read().participants.owner.bag.Herb,1);eq(#s.Read().participants.owner.acquisitions,1)end)
    test("conflicting command payload rejected",function()local s,c=setup();local ok,why,command=c("Use","Fish");command.target="Herb";eq(s.Command("owner",command),false)end)
    test("unrelated user cannot operate solo restaurant",function()local s=setup();eq(s.Command("visitor",{commandId=1,sessionId="session",epoch=1,action="Use",target="Fish"}),false)end)
    test("menu reserves ingredients once",function()local s,c,h,cut,stock=setup();stock();c("Use","Board");local ok,why,command=c("Use","Board");assert(ok);assert(s.Command("owner",command));eq(s.Read().metadata.reserved.Fish,2);eq(s.Read().metadata.bin.Clam,0)end)
    test("cancel/resume consumes ingredients once and keeps work",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Prep")
        local before=s.Read();local w=before.participants.owner.workId
        c("Pointer",nil,{workId=w,taskId=before.participants.owner.taskId,x=.1,y=.25,edge="Press"})
        c("Pointer",nil,{workId=w,taskId=before.participants.owner.taskId,x=.5,y=.25,edge="Drag"})
        c("Cancel");c("Use","Prep")
        eq(s.Read().participants.owner.workId,w);eq(s.Read().metadata.reserved.Fish,1);eq(s.Read().items[w].cut.frontier,.5)
    end)
    test("fish complete path and duplicate serving payout",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");assert(c("StartCooking","Prep"));cut();assert(c("Use","Prep"))
        assert(c("Use","Grill"));eq(c("Use","Grill"),false);s.Tick(8.75);assert(c("Alternate","Grill"));s.Tick(8.75)
        assert(c("FinishCooking","Grill"));assert(c("Plate","Grill"));local item=s.Read().items[s.Read().participants.owner.slots[1]];eq(item.score,100)
        local ok,why,command=c("Use","Table");assert(ok,why);eq(s.Read().metadata.revenue,50)
        assert(s.Command("owner",command));eq(s.Read().metadata.revenue,50);eq(s.Read().metadata.served,1)
        eq(c("Use","Table"),false)
    end)
    test("heat continues outside panel and range, burnt food unsellable",function()
        local s,c,h,cut,stock,reach=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Prep");cut();c("Use","Prep");c("Use","Grill")
        c("Cancel");reach(false);s.Tick(13);reach(true);eq(c("Use","Grill"),false);assert(c("Alternate","Grill"));eq(s.Read().stations.Grill.itemId,nil)
    end)
    test("soup evaluation with no input still completes three portions",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Soup");s.Tick(9)
        local w=s.Read().items[s.Read().stations.Soup.itemId];eq(w.portions,3);eq(w.score,0)
        assert(c("Plate","Soup"));eq(s.Read().items[s.Read().participants.owner.slots[1]].score,0);eq(s.Read().items[w.id].portions,2)
        eq(c("Use","Soup"),false)
    end)
    test("soup valid circular input earns quality",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Soup")
        local p=s.Read().participants.owner;local w=p.workId
        for i=1,90 do
            s.Tick(.1)
            if s.Read().participants.owner.workId then c("Pointer",nil,{workId=w,taskId=p.taskId,x=.5+.3*math.cos(i*.2),y=.5+.3*math.sin(i*.2),edge=i==1 and "Press" or "Drag"}) end
        end
        s.Tick(.1);assert(s.Read().items[w].score>=95,tostring(s.Read().items[w].score))
    end)
    test("close unreserves raw stock; next day refreshes nodes and rejects old epoch",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");local ok,why,old=c("Use","Board")
        c("Use","Board");eq(s.Read().metadata.bin.Fish,2);eq(s.Read().metadata.bin.Clam,3)
        c("Use","Board");eq(s.Read().metadata.day,2);eq(s.Read().stations.Fish.remaining,3);eq(s.Command("owner",old),false)
    end)
    test("prepared food carries across close and reserves no duplicate materials",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Prep");cut();c("Use","Prep")
        assert(c("Use","Depot"));local saved=s.Read().stations.Depot.itemId
        c("Use","Board");c("Use","Board");c("Use","Board");assert(c("Use","Board"))
        eq(s.Read().items[saved].stage,"Prepared");eq(s.Read().metadata.reserved.Fish,1)
        assert(c("Use","Depot"));eq(s.Read().participants.owner.slots[1],saved)
    end)
    test("wrong-order plate can be parked and retrieved without changing quality",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Soup");s.Tick(9);c("Plate","Soup")
        local held=s.Read().participants.owner.slots[1];eq(c("Use","Table"),false);assert(c("Use","Depot"))
        eq(s.Read().participants.owner.slots[1],nil);eq(s.Read().stations.Depot.itemId,held)
        assert(c("Use","Depot"));eq(s.Read().participants.owner.slots[1],held);eq(s.Read().items[held].score,0)
    end)
    test("fish never auto-harvests and miss gives no reward",function()
        local s,c=setup();c("Use","Fish");s.Tick(30)
        eq(s.Read().participants.owner.bag.Fish,0)
        local task=s.Read().participants.owner.taskId
        c("FarmPointer",nil,{taskId=task,x=0,y=0,edge="Press"});c("Spear",nil,{taskId=task})
        eq(c("Spear",nil,{taskId=task}),false);s.Tick(.31)
        eq(s.Read().participants.owner.bag.Fish,0);eq(s.Read().stations.Fish.remaining,3)
        eq(c("Spear",nil,{taskId=task}),false)
    end)
    test("spear delayed impact rewards once and rejects stale task",function()
        local s,c=setup();c("Use","Fish");s.Tick(3.2)
        local p=s.Read().participants.owner
        c("FarmPointer",nil,{taskId=p.taskId,x=.4,y=.5,edge="Press"})
        local ok,why,command=c("Spear",nil,{taskId=p.taskId})
        eq(s.Read().participants.owner.bag.Fish,0);s.Tick(.31)
        assert(s.Command("owner",command));s.Tick(.4)
        eq(s.Read().participants.owner.bag.Fish,1);eq(#s.Read().participants.owner.acquisitions,1)
        c("Cancel");c("Use","Fish");eq(c("Spear",nil,{taskId=p.taskId}),false)
    end)
    test("buried clam cannot be collected by basket shortcut",function()
        local s,c=setup();c("Use","Clam");local p=s.Read().participants.owner
        for _,edge in ipairs({"Press","Drag","Release"}) do c("FarmPointer",nil,{taskId=p.taskId,x=.87,y=.22,edge=edge}) end
        s.Tick(20);eq(s.Read().participants.owner.bag.Clam,0);eq(s.Read().participants.owner.farming.sand,0)
    end)
    test("clam cancellation resets sand but keeps already acquired materials",function()
        local s,c,h=setup();h("Clam",1);c("Use","Clam");local task=s.Read().participants.owner.taskId
        c("FarmPointer",nil,{taskId=task,x=.2,y=.5,edge="Press"})
        for i=1,4 do c("FarmPointer",nil,{taskId=task,x=.2+i*.1,y=.5,edge="Drag"}) end
        assert(s.Read().participants.owner.farming.sand>0);c("Cancel");c("Use","Clam")
        eq(s.Read().participants.owner.farming.sand,0);eq(s.Read().participants.owner.bag.Clam,1)
        eq(c("FarmPointer",nil,{taskId=task,x=.5,y=.5,edge="Drag"}),false)
    end)
    test("herb is immediate and daily harvest is three each",function()
        local s,c=setup();assert(c("Use","Herb"));eq(s.Read().participants.owner.bag.Herb,1)
        eq(s.Read().participants.owner.taskId,nil)
        eq(s.Read().stations.Fish.remaining,3);eq(s.Read().stations.Clam.remaining,3)
    end)
    test("release after the final cut is acknowledged without stale-work error",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Prep")
        local p=s.Read().participants.owner;cut()
        assert(c("Pointer",nil,{workId=p.workId,taskId=p.taskId,x=.9,y=.75,edge="Release"}))
        eq(s.Read().items[p.workId].stage,"Prepared")
    end)
    test("fast clam sweeps count at low input frame rates",function()
        local s,c=setup();c("Use","Clam");local task=s.Read().participants.owner.taskId
        for i=1,4 do
            local a,b=i%2==1 and .2 or .6,i%2==1 and .6 or .2
            c("FarmPointer",nil,{taskId=task,x=a,y=.5,edge="Press"})
            c("FarmPointer",nil,{taskId=task,x=b,y=.5,edge="Drag"})
            c("FarmPointer",nil,{taskId=task,x=b,y=.5,edge="Release"})
        end
        eq(s.Read().participants.owner.farming.sand,1)
        eq(s.Read().participants.owner.bag.Clam,0)
    end)
    test("personal panel cannot advance day during farming",function()
        local s,c=setup();c("Use","Fish");eq(c("Use","Board"),false);eq(s.Read().metadata.period,"Day")
    end)
    test("client flushes release coordinates and accepts the next stroke",function()
        assert(HF_RUNTIME_SOURCES and HF_RUNTIME_SOURCES.CRGameplayClient,"runtime source export required")
        local callbacks,sent={},{}
        local function event() return {AddListener=function(_,fn)callbacks[#callbacks+1]=fn end,RemoveListener=function()end} end
        local env=setmetatable({},{__index=_G})
        env.sg={ButtonState={Press=0,Release=1,Drag=2},Type={string="string"},
            Vector2={New=function(x,y)return{x=x,y=y}end},CursorLockMode={None=0}}
        env.typeof=function(v)return v end
        env.__CLIENT_CALL__=function()end
        env.__EX_VARIABLE__=setmetatable({component={text=function()return{}end,button=function()return{}end}},{__index=function()return function()return{}end end})
        env.require=function()return {encode=function(v)return v end,decode=function(v)return v end}end
        local client=assert(load(HF_RUNTIME_SOURCES.CRGameplayClient.."\nreturn this","client-input-test","t",env))()
        local ui={SetActive=function()end,rectTransform={ScreenToLocalPoint=function(_,v)return v end}}
        client.Panel=ui;client.CutLines=ui
        for _,k in ipairs({"Use","Alternate","Cancel"}) do client[k]={onClick=event()} end
        local input={OnButtonAction=event(),OnActionPosition=event()}
        client.serviceApi={inputService=input,uiService={Find=function()return nil end,FindAll=function()return{}end},world={Find=function()return nil end}}
        client.scriptObject={CallServer=function(_,target,method,payload)sent[#sent+1]=payload end}
        client.OnStart()
        local state={sessionId="session",epoch=1,revision=1,metadata={ownerId="owner"},
            participants={owner={workId="work",taskId="task"}},items={work={id="work"}}}
        client.Snapshot(state,{})
        client.OnPointer("Touch",0,{x=-168,y=-87.5},-1)
        client.OnPointer("Touch",1,{x=168,y=-87.5},-1)
        eq(#sent,3);eq(sent[1].edge,"Press");eq(sent[2].edge,"Drag");eq(sent[3].edge,"Release")
        assert(math.abs(sent[2].x-.9)<.0001);eq(sent[2].taskId,"task")
        client.OnPointer("Touch",0,{x=-168,y=-35},-1);eq(#sent,4)
        client.OnPointer("Touch",0,{x=-168,y=-35},2);eq(#sent,4)
        client.OnDestroy()
    end)
    test("menu starts empty and opening requires a registered combination",function()
        local s,c,h,cut,stock=setup(true);stock();c("Use","Board")
        local ok,why=c("Use","Board");eq(ok,false);eq(why,"NO_REGISTERED_MENU")
        eq(s.Read().metadata.period,"Prepare")
    end)
    test("register recipe does not consume or reserve ingredients",function()
        local s,c,h,cut,stock=setup(true);stock()
        local ok,why,command=c("RegisterMenu","Board",{ingredients={Fish=1,Herb=1,Clam=0}})
        assert(ok,why);assert(s.Command("owner",command))
        eq(s.Read().metadata.bin.Fish,2);eq(s.Read().metadata.reserved.Fish,0)
        eq(s.Read().metadata.registered.HerbGrilledFish,true);eq(s.Read().metadata.registered.ClamSoup,nil)
        assert(c("RegisterMenu","Board",{ingredients={Clam=3}}));assert(c("Use","Board"))
        eq(s.Read().metadata.period,"Business");eq(c("RegisterMenu","Board",{ingredients={Clam=3}}),false)
    end)
    test("invalid mixtures and remote or busy menu registration are rejected",function()
        local s,c,h,cut,stock,reach=setup(true)
        for _,mix in ipairs({{Fish=1},{Fish=1,Herb=1,Clam=1},{Clam=2},{Clam=3,Bad=0},{Fish=-1},{Clam=0/0}}) do
            eq(c("RegisterMenu","Board",{ingredients=mix}),false)
        end
        reach(false);eq(c("RegisterMenu","Board",{ingredients={Clam=3}}),false)
        reach(true);c("Use","Fish");eq(c("RegisterMenu","Board",{ingredients={Clam=3}}),false)
        eq(s.Read().metadata.registered.ClamSoup,nil)
    end)
    test("material confirmation charges once and direct station use cannot skip it",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board")
        local before=s.Read().metadata.reserved.Fish
        eq(c("Use","Prep"),false);eq(s.Read().metadata.reserved.Fish,before)
        local ok,why,command=c("StartCooking","Prep");assert(ok,why);assert(s.Command("owner",command))
        eq(s.Read().metadata.reserved.Fish,before-1)
        eq(c("StartCooking","Prep"),false);eq(s.Read().metadata.reserved.Fish,before-1)
    end)
    test("fish must leave the heat before plating and cannot serve early",function()
        local s,c,h,cut,stock=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Prep");cut();c("Use","Prep");c("Use","Grill")
        eq(c("FinishCooking","Grill"),false);eq(c("Plate","Grill"),false)
        s.Tick(8.75);c("Alternate","Grill");s.Tick(8.75)
        local ok,why,finish=c("FinishCooking","Grill");assert(ok,why);assert(s.Command("owner",finish))
        local id=s.Read().stations.Grill.itemId;eq(s.Read().items[id].stage,"Plating")
        eq(c("Use","Grill"),false);eq(c("Use","Table"),false)
        s.Tick(40);eq(s.Read().items[id].heat[2],70)
        local plated,why,command=c("Plate","Grill");assert(plated,why);assert(s.Command("owner",command))
        eq(s.Read().participants.owner.slots[1],id);eq(c("Alternate","Grill"),false)
        assert(c("Use","Table"));eq(s.Read().metadata.served,1)
    end)
    test("plating rechecks distance and stale work identity",function()
        local s,c,h,cut,stock,reach=setup();stock();c("Use","Board");c("Use","Board");c("StartCooking","Soup");s.Tick(9)
        local id=s.Read().stations.Soup.itemId
        eq(c("Plate","Soup",{workId="old"}),false);reach(false);eq(c("Plate","Soup"),false)
        eq(s.Read().items[id].portions,3);reach(true)
        local ok,why,command=c("Plate","Soup");assert(ok,why);assert(s.Command("owner",command))
        eq(s.Read().items[id].portions,2);eq(c("Plate","Soup"),false)
    end)
    return report
 end
 return api
end
