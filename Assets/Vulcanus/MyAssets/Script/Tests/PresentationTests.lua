-- Pure presentation regression tests. No Unity state or gameplay mutations.
---@class PresentationTests: MetaTables
---@type PresentationTests: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "PresentationTests" end
function this.Create()
    local api={}
    function api.Run(factories)
        local report={passed=0,failed=0,cases={}}
        local function check(name,fn)
            local ok,err=pcall(fn)
            report.cases[#report.cases+1]={name=name,passed=ok,reason=ok and nil or tostring(err)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function copy(v)
            if type(v)~="table" then return v end
            local r={};for k,c in pairs(v) do r[k]=copy(c) end;return r
        end
        local function state()
            return {sessionId="s",revision=1,epoch=1,phase="Running",stageTime=0,participantId="p1",
                participants={},stations={prep={kind="Prep",x=0,y=0,z=0}},
                tasks={},items={},orders={},missions={},evidence={},npcs={},metadata={},suspicion=0}
        end
        local function start()
            local d=factories.PresentationDirector.Create({})
            local s=state();d.Apply(s);return d,s
        end
        local function has(f,kind)
            for _,e in ipairs(f.events) do if e.kind==kind then return e end end
        end
        local function advance(d,s) s.revision=s.revision+1;return d.Apply(s) end
        check("first snapshot restores current views without replay",function()
            local d=factories.PresentationDirector.Create({})
            local s=state();s.metadata.lastMissionReward={id="old",gold=10}
            s.tasks.a={state="Running",kind="Cook:Prep",stationId="prep",duration=10,finishAt=10,startedAt=0}
            local f=d.Apply(s);assert(#f.events==0 and #f.tasks==1)
        end)
        check("same and older revisions cannot replay",function()
            local d,s=start();s.tasks.a={state="Completed"}
            local f=advance(d,s);assert(has(f,"TaskComplete"));assert(#d.Apply(s).events==0)
            local older=copy(s);older.revision=1;assert(#d.Apply(older).events==0)
        end)
        check("epoch change restores progress without events",function()
            local d,s=start();s.epoch=2;s.tasks.a={state="Running",duration=10,finishAt=5,startedAt=0}
            local f=advance(d,s);assert(f.baseline and #f.events==0 and f.tasks[1].progress==.5)
        end)
        check("new session baseline cannot replay previous rewards",function()
            local d,s=start();s.sessionId="next";s.revision=1;s.metadata.lastMissionReward={id="next",gold=10}
            assert(#d.Apply(s).events==0)
        end)
        check("task cancel and resume use distinct task identities",function()
            local d,s=start();s.tasks.a={state="Running",stationId="prep",duration=10,finishAt=10,startedAt=0}
            assert(has(advance(d,s),"TaskStart"))
            s.tasks.a.state="Cancelled";s.stageTime=4
            local f=advance(d,s);assert(has(f,"TaskCancel") and #f.tasks==0)
            s.tasks.b={state="Running",stationId="prep",duration=10,finishAt=10,startedAt=4,resumedElapsed=4}
            f=advance(d,s);assert(has(f,"TaskResume") and math.abs(f.tasks[1].progress-.4)<.001)
        end)
        check("cleanup kind and evidence target match actual service schema",function()
            local d,s=start();s.tasks.a={state="Running",kind="Cleanup",evidenceId="spill",duration=4,finishAt=4,startedAt=0}
            local f=advance(d,s);assert(f.tasks[1].kind=="Cleanup" and f.tasks[1].targetId=="spill")
            assert(has(f,"TaskStart").targetId=="spill")
        end)
        check("shared pause stops tools without forging completion",function()
            local d,s=start();s.tasks.a={state="Running",stationId="prep",duration=10,finishAt=10,startedAt=0}
            advance(d,s);s.phase="Suspended"
            local f=advance(d,s);assert(f.paused and #f.tasks==0 and not has(f,"TaskComplete"))
        end)
        check("progress at 100 percent is not task completion",function()
            local d,s=start();s.tasks.a={state="Running",stationId="prep",duration=10,finishAt=5,startedAt=0};s.stageTime=10
            local f=advance(d,s);assert(f.tasks[1].progress==1 and not has(f,"TaskComplete"))
        end)
        check("ownership transfer is observed once",function()
            local d,s=start();s.items.a={ownerId="p1",location="Carried"}
            advance(d,s);s.items.a.ownerId="p2"
            local f=advance(d,s);assert(has(f,"Transfer"));assert(#d.Apply(s).events==0)
        end)
        check("new active order and serving have separate effects",function()
            local d,s=start();s.orders.a={state="Active",deadline=30,tableId="table"}
            assert(has(advance(d,s),"OrderNew"))
            s.orders.a.state="Served";local f=advance(d,s)
            assert(has(f,"Serve") and not has(f,"OrderNew"))
        end)
        check("order warning threshold crossed only once",function()
            local d,s=start();s.orders.a={state="Active",deadline=30};advance(d,s)
            s.stageTime=21;assert(has(advance(d,s),"OrderDeadline10"))
            s.stageTime=22;assert(not has(advance(d,s),"OrderDeadline10"))
        end)
        check("execution success remains cleanup until mission closes",function()
            local d,s=start();s.missions.a={state="Cleanup"}
            local f=advance(d,s);assert(has(f,"MissionCleanup") and not has(f,"Result"))
            s.missions.a.state="Closed";f=advance(d,s);assert(has(f,"MissionClosed") and not has(f,"Result"))
        end)
        check("visible evidence does not manufacture suspicion",function()
            local d,s=start();s.evidence.a={cleared=false,position={x=0,y=0,z=0}}
            local f=advance(d,s);assert(f.evidence.a and f.suspicion==0 and not has(f,"Suspicion"))
            s.evidence.a.cleared=true;f=advance(d,s);assert(not f.evidence.a and has(f,"EvidenceCleared"))
        end)
        check("hidden evidence stays hidden",function()
            local d,s=start();s.evidence.a={cleared=false,state="Hidden"}
            assert(not advance(d,s).evidence.a)
        end)
        check("target identity is not exposed through a special mesh kind",function()
            local d,s=start();s.npcs.a={kind="Target",behaviors={TargetBehavior="Normal",CustomerBehavior="Eating"}}
            local f=advance(d,s);assert(f.npcs.a.kind=="Customer" and f.npcs.a.state=="Eating")
        end)
        check("exited NPC is removed and inspector status is projected",function()
            local d,s=start();s.npcs.a={kind="Inspector",behaviors={InspectorBehavior="Patrol"}}
            advance(d,s);s.npcs.a.behaviors.InspectorBehavior="Investigating"
            assert(has(advance(d,s),"InspectionSearch"))
            s.npcs.a.behaviors.InspectorBehavior="Exited";assert(not advance(d,s).npcs.a)
        end)
        check("inspection warning does not trigger an inspection outcome",function()
            local d,s=start();s.metadata.inspection={pending=true,id="i"}
            local f=advance(d,s);assert(has(f,"InspectionWarning") and not has(f,"Result"))
        end)
        check("only actual suspicion increase triggers warning",function()
            local d,s=start();s.suspicion=20;assert(has(advance(d,s),"Suspicion"))
            s.suspicion=10;assert(not has(advance(d,s),"Suspicion"))
        end)
        check("authoritative final result survives baseline restoration",function()
            local d,s=start();s.result={resultId="s:final",outcome="Failure",reason="MISSION_INCOMPLETE"};s.phase="Ended"
            local f=advance(d,s);assert(has(f,"Result").style=="Warning" and f.result.outcome=="Failure")
            d.Reset();f=d.Apply(s);assert(f.result.resultId=="s:final" and #f.events==0)
        end)
        check("technical abort cannot fabricate success result",function()
            local d,s=start();s.phase="TechnicalAbort";local f=advance(d,s)
            assert(has(f,"PhaseTechnicalAbort") and not f.result and not has(f,"Result"))
        end)
        check("expired pings and malformed ping IDs are ignored",function()
            local d,s=start();s.stageTime=10;s.metadata.pings={{kind="Ready"},{id="a",kind="Help",expiresAt=9},{id="b",kind="Help",expiresAt=12}}
            local f=advance(d,s);assert(has(f,"PingHelp"));assert(#f.events==1);assert(#advance(d,s).events==0)
        end)
        check("projection and returned frame do not mutate authoritative state",function()
            local d,s=start();s.evidence.a={cleared=false};local f=advance(d,s)
            f.evidence.a.cleared=true;assert(not s.evidence.a.cleared)
            assert(not d.Apply(s).evidence.a.cleared)
        end)
        check("three recipes and clean dirty plate sources map explicitly",function()
            local d=factories.PresentationDirector.Create({})
            assert(d.FoodKey("VegetableSoup","Ready")=="StewReady")
            assert(d.FoodKey("Steak","Raw")=="SteakRaw" and d.FoodKey("Dessert","Cooked")=="DessertCooked")
            assert(d.FoodKey(nil,"Dirty")=="DirtyPlate" and d.FoodKey(nil,"Clean")=="CleanPlate")
            assert(d.FoodKey("unknown","Ready")==nil)
        end)
        check("client scene adapter receives only an isolated client-state copy",function()
            local s=state();local called=0
            local client=factories.ClientPresenter.Create({ClientStateStore={Read=function() return s end},
                HudView={Render=function() return true end},FrameworkSupport={Copy=copy},
                Adapters={presentScene=function(v) called=called+1;v.suspicion=99;return true end}})
            assert(client.Refresh() and called==1 and s.suspicion==0)
        end)
        return report
    end
    return api
end
