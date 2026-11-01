-- MCP-exported source tests in the bundled Lua VM. No Unity or network guarantees.
---@class CustomerVisitTests: MetaTables
---@type CustomerVisitTests: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "CustomerVisitTests" end
function this.Create()
    local api={}
    function api.Run(factories)
        local report={passed=0,failed=0,cases={}}
        local function check(name,fn)
            local ok,why=pcall(fn)
            report.cases[#report.cases+1]={name=name,passed=ok,reason=ok and "" or tostring(why)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function expect(ok,why) assert(ok,tostring(why));return why end
        local function setup(balance,choice)
            local d={Adapters={canReach=function() return true end,chooseCustomerRecipe=choice or function()return 2 end}}
            for _,name in ipairs({"FrameworkSupport","GameClock","StateStore","GameSession","WorldAdapter","RecipeData","StageData","CustomerBehavior","OrderScheduler","ServingService","PresentationDirector"}) do d[name]=factories[name].Create(d) end
            expect(d.GameSession.Initialize("visits"))
            local stage=d.StageData.Get(1)
            expect(d.StateStore.Commit(nil,function(s)
                s.metadata.stage=stage;s.metadata.gold=balance or 100;s.metadata.customerEntrance={x=8,y=0,z=-8}
                for i=1,4 do
                    local x=(i%2==1) and 4.69 or 11.39
                    local z=i<=2 and 6.84 or .44
                    s.stations["Table"..i]={id="Table"..i,version=1,x=x,y=0,z=z-2.04,
                        customerSeat={x=x,y=0,z=z},customerYaw=180}
                end
                return true
            end))
            for _,p in ipairs({{"chef","P1"},{"runner","P2"}}) do
                expect(d.GameSession.Join(p[1],p[2]));expect(d.GameSession.SetReady(p[1],true))
            end
            expect(d.GameSession.Start())
            d.Adapters.buildScheduledOrder=d.CustomerBehavior.BuildOrder
            d.Adapters.onOrderIssued=d.CustomerBehavior.Arrived
            d.Adapters.onOrderExpired=d.CustomerBehavior.Expired
            d.CompleteServiceMission=function(s,item,order) return d.CustomerBehavior.Served(s,order) end
            d.at=function(at)
                expect(d.GameClock.Advance(at-d.GameClock.Now()))
                d.CustomerBehavior.Tick();d.OrderScheduler.Expire();expect(d.OrderScheduler.Tick())
            end
            d.first=function()
                d.at(10);local s=d.StateStore.Read();local o=s.orders[s.stations.Table1.orderId]
                return o,s.npcs[o.customerId]
            end
            d.seat=function()
                local o,n=d.first();d.at(n.nextAt);return d.StateStore.Read().orders[o.id]
            end
            d.food=function(order,recipe)
                expect(d.StateStore.Commit(nil,function(s)
                    s.items.food={id="food",recipeId=recipe or order.recipeId,quality="Ready",ownerId="runner",slot=1,version=1}
                    s.participants.runner.slots[1]="food";return true
                end))
            end
            return d
        end
        check("visit reserves a table; entering has no recipe or deadline",function()
            local d=setup();local o,n=d.first()
            assert(o.state=="Arriving" and not o.recipeId and not o.deadline and not o.createdAt)
            assert(not n.presentationHidden and n.behaviors.CustomerBehavior=="Entering" and n.nextAt>10)
            assert(n.position.x==8 and n.position.z==-11)
        end)
        check("seat starts a full patience clock and selects the injected random menu",function()
            local d=setup();local o,n=d.first();d.at(n.nextAt);local s=d.StateStore.Read();o=s.orders[o.id];n=s.npcs[n.id]
            assert(o.state=="Active" and o.recipeId=="Steak" and o.createdAt==n.history[2].at)
            assert(math.abs(o.deadline-o.createdAt-90)<.001 and #n.history==4)
            assert(n.position.x==4.69 and n.position.z==6.84 and n.yaw==180 and not n.motion)
        end)
        check("random chooser reaches every menu and is independent of visit number",function()
            for i=1,3 do
                local d=setup(100,function()return i end);local o=d.seat()
                assert(o.recipeId==d.StateStore.Read().metadata.stage.recipePool[i])
            end
        end)
        check("invalid random result rolls back seating and order atomically",function()
            local d=setup(100,function()return 4 end);local o,n=d.first();d.GameClock.Advance(n.nextAt-10)
            local ok,why=d.CustomerBehavior.Tick()
            assert(not ok and why=="INVALID_RANDOM_RECIPE")
            local s=d.StateStore.Read();assert(s.orders[o.id].state=="Arriving" and #s.npcs[n.id].history==1)
        end)
        check("arriving and waiting customers both count towards two-order cap",function()
            local d=setup();d.first();d.at(40);d.at(70);local count=0
            for _,o in pairs(d.StateStore.Read().orders) do count=count+1 end
            assert(count==2 and not d.OrderScheduler.ScheduleStatus()[3])
        end)
        check("deferred customers have no timer and later arrivals stay spaced",function()
            local d=setup();d.first();d.at(40);d.at(70)
            local s=d.StateStore.Read();assert(not s.orders["visits:order:3"])
            expect(d.StateStore.Commit(nil,function(v)
                for _,o in pairs(v.orders) do expect(d.CustomerBehavior.Served(v,o)) end;return true
            end))
            d.at(70);assert(d.StateStore.Read().orders["visits:order:3"].state=="Arriving")
            d.at(99);assert(not d.StateStore.Read().orders["visits:order:4"])
        end)
        check("timeout deducts exactly once and starts the reversed exit route",function()
            local d=setup(100);local o=d.seat();d.at(o.deadline)
            local s=d.StateStore.Read();local n=s.npcs[s.orders[o.id].customerId]
            assert(s.orders[o.id].state=="Expired" and s.metadata.gold==70 and s.metadata.orderPenalties[o.id].gold==30)
            assert(n.behaviors.CustomerBehavior=="Leaving" and n.motion.points[#n.motion.points].z==-11)
            d.OrderScheduler.Expire()
            expect(d.StateStore.Commit(nil,function(v)return d.CustomerBehavior.Expired(v,v.orders[o.id])end))
            assert(d.StateStore.Read().metadata.gold==70)
        end)
        check("insufficient and zero gold never go below zero",function()
            for _,balance in ipairs({12,0}) do
                local d=setup(balance);local o=d.seat();d.at(o.deadline);local s=d.StateStore.Read()
                assert(s.metadata.gold==0 and s.metadata.orderPenalties[o.id].gold==balance)
            end
        end)
        check("a timed-out customer frees the seat only after reaching outside",function()
            local d=setup();local o=d.seat();d.at(o.deadline);local s=d.StateStore.Read()
            local n=s.npcs[o.customerId];assert(s.stations[o.tableId].orderId==o.id)
            d.at(n.nextAt);s=d.StateStore.Read()
            assert(s.npcs[n.id].behaviors.CustomerBehavior=="Exited" and not s.stations[o.tableId].orderId)
        end)
        check("correct service consumes once, eats, exits and preserves dirty-table cleanup",function()
            local d=setup();local o=d.seat();d.food(o)
            expect(d.ServingService.Serve("runner","food",o.id,1,o.version))
            assert(not d.ServingService.Serve("runner","food",o.id,1,o.version))
            local s=d.StateStore.Read();assert(s.orders[o.id].state=="Eating" and s.items.food.location=="Consumed")
            local n=s.npcs[o.customerId];d.at(n.nextAt);s=d.StateStore.Read();n=s.npcs[n.id]
            assert(s.orders[o.id].state=="Served" and n.behaviors.CustomerBehavior=="Leaving")
            d.at(n.nextAt);s=d.StateStore.Read()
            assert(s.stations[o.tableId].orderId==o.id and s.metadata.gold==100)
            expect(d.StateStore.Commit(nil,function(v)v.orders[o.id].state="Washing";return d.CustomerBehavior.Cleaned(v,o.id)end))
            assert(not d.StateStore.Read().stations[o.tableId].orderId)
        end)
        check("wrong recipe and exact-deadline delivery preserve held food",function()
            local d=setup();local o=d.seat();d.food(o,"Dessert")
            assert(not d.ServingService.Serve("runner","food",o.id,1,o.version))
            assert(d.StateStore.Read().participants.runner.slots[1]=="food")
            d.food(o);d.GameClock.Advance(o.deadline-d.GameClock.Now())
            assert(not d.ServingService.Serve("runner","food",o.id,1,o.version))
            assert(d.StateStore.Read().items.food.ownerId=="runner")
            d.OrderScheduler.Expire();assert(d.StateStore.Read().metadata.gold==70)
        end)
        check("pause and technical abort create no time or penalty",function()
            local d=setup();local o=d.seat();local at=d.GameClock.Now()
            d.GameClock.SetRunning(false);d.GameClock.Advance(200);d.CustomerBehavior.Tick();d.OrderScheduler.Expire()
            assert(d.GameClock.Now()==at and d.StateStore.Read().metadata.gold==100)
            expect(d.StateStore.Commit(nil,function(v)v.phase="TechnicalAbort";return true end))
            d.GameClock.SetRunning(true);d.GameClock.Advance(200);d.OrderScheduler.Expire();d.CustomerBehavior.Tick()
            assert(d.StateStore.Read().orders[o.id].state=="Active" and d.StateStore.Read().metadata.gold==100)
        end)
        check("cutoff cancels deferred visits without inventing penalties",function()
            local d=setup()
            expect(d.StateStore.Commit(nil,function(s)s.metadata.stage.customerFlow.patienceSeconds=290;return true end))
            d.first();d.at(40);d.at(70);d.at(260.01)
            for i=3,6 do assert(d.OrderScheduler.ScheduleStatus()[i]=="Cancelled") end
            assert(d.StateStore.Read().metadata.gold==100)
        end)
        check("projection follows each segment and reaches the seat without mutating snapshot",function()
            local d=setup();local o,n=d.first();local projection=d.PresentationDirector
            local before=d.FrameworkSupport.Copy(n)
            local p=projection.NpcPose(n,n.motion.startedAt);assert(p.z==-11)
            local middle=projection.NpcPose(n,n.motion.startedAt+n.motion.times[2]);assert(middle.z==-8)
            local finish=projection.NpcPose(n,n.nextAt+1);assert(finish.x==4.69 and finish.z==6.84)
            assert(d.FrameworkSupport.Equal(n,before))
        end)
        check("restored snapshots display customers without replaying old penalties",function()
            local d=setup();local o=d.seat();d.at(o.deadline)
            local s=d.StateStore.Read();s.stageTime=d.GameClock.Now()
            local f=d.PresentationDirector.Apply(s);assert(#f.events==0 and f.npcs[o.customerId].state=="Leaving")
            s.revision=s.revision+1;f=d.PresentationDirector.Apply(s);assert(#f.events==0)
        end)
        check("invalid customer tuning is rejected",function()
            local d=setup();local s=d.StateStore.Read();local recipes=d.RecipeData.Builtins()
            for _,key in ipairs({"arrivalInterval","walkSpeed","timeoutGoldPenalty"}) do
                local stage=d.FrameworkSupport.Copy(s.metadata.stage);stage.customerFlow[key]=-1
                assert(not d.StageData.Validate(stage,recipes))
            end
        end)
        check("incremental arrival has no order event; seating and expiry update once",function()
            local d=setup();d.PresentationDirector.Apply(d.StateStore.Read())
            local o,n=d.first();local s=d.StateStore.Read();s.stageTime=d.GameClock.Now()
            local f=d.PresentationDirector.Apply(s)
            assert(f.npcs[n.id].state=="Entering" and #f.events==0)
            d.at(n.nextAt);s=d.StateStore.Read();s.stageTime=d.GameClock.Now();f=d.PresentationDirector.Apply(s)
            local issued=0;for _,e in ipairs(f.events) do if e.kind=="OrderNew" then issued=issued+1 end end
            assert(issued==1 and f.npcs[n.id].state=="Waiting")
            o=s.orders[o.id];d.at(o.deadline);s=d.StateStore.Read();s.stageTime=d.GameClock.Now();f=d.PresentationDirector.Apply(s)
            local failed=0;for _,e in ipairs(f.events) do if e.kind=="OrderFailed" then
                assert(e.text=="시간 초과 · -30 G");failed=failed+1
            end end
            assert(failed==1 and #d.PresentationDirector.Apply(s).events==0)
        end)
        return report
    end
    return api
end
