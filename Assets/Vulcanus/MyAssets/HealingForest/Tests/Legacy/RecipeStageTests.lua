-- Behavioral tests in the bundled Lua VM. No Unity, RPC transport or mobile claims.
---@class RecipeStageTests: MetaTables
---@type RecipeStageTests: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "RecipeStageTests" end
function this.Create()
    local api={}
    function api.Run(factories)
        local report={passed=0,failed=0,cases={}}
        local function check(name,fn)
            local ok,err=pcall(fn)
            report.cases[#report.cases+1]={name=name,passed=ok,reason=ok and "" or tostring(err)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function expect(ok,why) assert(ok,tostring(why or "expectation failed"));return why end
        local function contains(list,value) for _,v in ipairs(list or {}) do if v==value then return true end end;return false end
        local function setup(stageId,variant,edit)
            local r={Role="Server",Adapters={canReach=function() return true end}}
            for _,name in ipairs({"FrameworkSupport","GameClock","StateStore","ActionTaskService","GameSession","WorldAdapter","RecipeData","StageData","CookingService","ServingService","ActionPolicy","CommandLedger","CommandGateway","CustomerBehavior"}) do r[name]=factories[name].Create(r) end
            r.SessionRecovery={Abort=function(reason) error(reason) end}
            expect(r.GameSession.Initialize("recipes"))
            local stage,stageError=r.StageData.Get(stageId,variant);expect(stage~=nil,stageError)
            local recipes=r.RecipeData.Builtins();if edit then edit(stage,recipes) end
            expect(r.StateStore.Commit(nil,function(s)
                for _,id in ipairs({"SupplyA","SupplyB","SupplyC","SupplyD","SupplyE","SupplyF","SupplyG","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4"}) do
                    s.stations[id]={id=id,version=1,kind=(id:sub(1,6)=="Supply" and "Supply") or (id:sub(1,4)=="Pass" and "Pass") or "Work"}
                end
                return true
            end))
            expect(r.CookingService.Configure(stage,recipes))
            assert(next(r.StateStore.Read().orders)==nil,"configuration must not generate customer orders")
            -- Cooking fixtures explicitly seed menu examples; live arrivals are covered by runtime tests.
            expect(r.StateStore.Commit(nil,function(s)
                for i,id in ipairs(stage.orderTables) do
                    s.orders[id]={id=id,tableId=id,recipeId=stage.recipePool[(i-1)%#stage.recipePool+1],state="Active",deadline=stage.duration,version=1}
                    s.stations[id].orderId=id
                end
                return true
            end))
            for _,spec in ipairs({{"chef","P1"},{"runner","P2"}}) do expect(r.GameSession.Join(spec[1],spec[2]));expect(r.GameSession.SetReady(spec[1],true)) end
            expect(r.GameSession.Start())
            local sequence=0
            local function command(action,target,who)
                sequence=sequence+1
                return {sessionId="recipes",epoch=1,commandId=sequence,action=action,targetId=target,expectedVersions={}}
            end
            r.command=command
            r.supply=function(recipeId,token,who)
                -- A recipe test arranges the order queue explicitly; production has no menu selector.
                expect(r.StateStore.Commit(nil,function(s)
                    for _,order in pairs(s.orders) do
                        order.state=order.recipeId==recipeId and "Active" or "FixturePaused"
                    end
                    return true
                end))
                who=who or "chef";local target
                for id,list in pairs(stage.supplies) do if contains(list,token) then target=id;break end end
                local c=command("Pickup",target,who);c.recipeId=recipeId;c.ingredientId=token
                expect(r.CookingService.Supply(who,c))
                return r.StateStore.Read().participants[who].slots[1]
            end
            r.work=function(action,target,who)
                who=who or "chef";local s=r.StateStore.Read();local c=command(action,target,who)
                local st=s.stations[target];local ids=st.itemIds or {}
                c.itemId=action=="Pickup" and ids[#ids] or action=="Cook" and ids[1] or s.participants[who].slots[1]
                local ok,why,task=r.CookingService.Work(who,c);expect(ok,why);return task
            end
            r.tick=function(seconds) expect(r.GameClock.Advance(seconds));expect(r.ActionTaskService.Tick()) end
            r.park=function()
                local s=r.StateStore.Read()
                for _,id in ipairs({"PassNorth","PassSouth"}) do
                    if not s.stations[id].itemId then r.work("Drop",id);return id end
                end
                error("No empty handoff counter")
            end
            return r,stage,recipes
        end
        for stageId=1,6 do
            check("stage "..stageId.." all menus cook through real supply/drop/pickup steps",function()
                local base,stage=setup(stageId)
                for _,recipeId in ipairs(stage.recipePool) do
                    local r,config,recipes=setup(stageId);local recipe=recipes[recipeId];local prepared={}
                    for index,step in ipairs(recipe.steps) do
                        local target
                        for _,id in ipairs({"Prep","Stove","Plate","PassSouth","PassNorth"}) do
                            if contains(config.stations[id].operations,step.operation) then target=id;break end
                        end
                        local started
                        for token,count in pairs(step.inputs) do
                            for _=1,count do
                                if prepared[token] then r.work("Pickup",prepared[token]);prepared[token]=nil
                                else r.supply(recipeId,token) end
                                started=r.work("Drop",target) or started
                            end
                        end
                        assert(started,"last required input must start step "..step.id)
                        local task=r.StateStore.Read().tasks[started]
                        assert(task.duration==step.seconds and task.stepId==step.id)
                        r.tick(step.seconds-.01);assert(r.StateStore.Read().tasks[started].state=="Running")
                        r.tick(.02);assert(r.StateStore.Read().tasks[started].state=="Completed")
                        r.work("Pickup",target)
                        local s=r.StateStore.Read();local food=s.items[s.participants.chef.slots[1]]
                        assert(food.token==step.output and food.recipeId==recipeId and food.quality==step.quality)
                        if index<#recipe.steps then prepared[step.output]=r.park() end
                    end
                    local s=r.StateStore.Read();local food=s.items[s.participants.chef.slots[1]]
                    assert(food.quality=="Ready")
                    for _,id in ipairs(config.orderTables) do
                        local order=s.orders[id]
                        if order.recipeId==recipeId then expect(r.ServingService.Serve("chef",food.id,id,food.version,order.version));break end
                    end
                end
            end)
        end
        check("banquet burger variant replaces pizza and supplies its ingredients",function()
            local r,stage=setup(6,"Burger")
            assert(contains(stage.recipePool,"BistroBurger") and not contains(stage.recipePool,"CheesePizza"))
            r.supply("BistroBurger","Bun")
        end)
        check("recipes and stages reject malformed dependencies and impossible facilities",function()
            local r,stage,recipes=setup(1)
            local cases={
                function(v) v.steps[1].seconds=0 end,
                function(v) v.steps[1].seconds=0/0 end,
                function(v) v.steps[1].inputs={stew=1} end,
                function(v) v.steps[2].output=v.steps[1].output end,
                function(v) v.steps[1].inputs.Vegetables=1.5 end,
                function(v) v.steps[2].mode="Manual" end,
                function(v) v.steps[2].id=v.steps[1].id end,
                function(v) v.ingredients[#v.ingredients+1]="Cup" end}
            for _,mutate in ipairs(cases) do local v=r.FrameworkSupport.Copy(recipes.ForestStew);mutate(v);assert(not r.RecipeData.Validate(v)) end
            local bad=r.FrameworkSupport.Copy(stage);bad.recipePool={"CheesePizza"};assert(not r.StageData.Validate(bad,recipes))
            bad=r.FrameworkSupport.Copy(stage);bad.stations.Stove.operations={};assert(not r.StageData.Validate(bad,recipes))
            bad=r.FrameworkSupport.Copy(stage);bad.recipePool[2]=bad.recipePool[1];assert(not r.StageData.Validate(bad,recipes))
            bad=r.FrameworkSupport.Copy(stage);bad.supplies.SupplyA={"Meat"};assert(not r.StageData.Validate(bad,recipes))
        end)
        check("stage menu and per-supply ingredient restrictions are enforced",function()
            local r=setup(1);local c=r.command("Pickup","SupplyA");c.recipeId="Burger";c.ingredientId="Patty"
            expect(r.CookingService.Supply("chef",c))
            local s=r.StateStore.Read();local food=s.items[s.participants.chef.slots[1]]
            assert(food.token=="Vegetables" and food.recipeId=="ForestStew","physical display must ignore spoofed selection")
            c.recipeId="Dessert";c.ingredientId="DessertBase";assert(not r.CookingService.Supply("chef",c))
        end)
        check("automatic heat frees operator and finishes away while carrying another ingredient",function()
            local r=setup(1);r.supply("Steak","Meat")
            local id=r.work("Drop","Stove")
            assert(r.StateStore.Read().participants.chef.taskId==nil)
            r.supply("Dessert","DessertBase")
            r.Adapters.canReach=function() return false,"OUT_OF_RANGE" end
            r.tick(5);local s=r.StateStore.Read()
            assert(s.tasks[id].state=="Completed" and s.participants.chef.slots[1] and s.stations.Stove.itemId)
            assert(next(s.locks)==nil)
        end)
        check("manual work cancels on leaving and a teammate resumes same item",function()
            local r=setup(1);r.supply("ForestStew","Vegetables");local id=r.work("Drop","Prep")
            r.tick(1);r.Adapters.canReach=function() return false,"OUT_OF_RANGE" end;r.tick(0)
            assert(r.StateStore.Read().tasks[id].state=="Cancelled")
            r.Adapters.canReach=function() return true end
            local nextId=r.work("Cook","Prep","runner");assert(r.StateStore.Read().tasks[nextId].resumedElapsed==1)
            r.tick(1);assert(r.StateStore.Read().tasks[nextId].state=="Completed")
        end)
        check("automatic task cancellation saves progress and shared pause advances no time",function()
            local r=setup(1);r.supply("Steak","Meat");local id=r.work("Drop","Stove");r.tick(2)
            expect(r.ActionTaskService.Cancel("chef",1,id))
            r.GameClock.SetRunning(false);r.GameClock.Advance(40);assert(r.GameClock.Now()==2)
            r.GameClock.SetRunning(true)
            local nextId=r.work("Cook","Stove");assert(r.StateStore.Read().tasks[nextId].resumedElapsed==2)
            r.tick(3);assert(r.StateStore.Read().tasks[nextId].state=="Completed")
        end)
        check("wrong quantities, raw inputs, mixed recipes and occupied station cannot consume food",function()
            local r=setup(2);r.supply("Burger","Bun");r.work("Drop","Plate")
            local before=r.StateStore.Read()
            local target;for id,list in pairs(before.metadata.stage.supplies) do if list[1]=="Bun" then target=id end end
            local c=r.command("Pickup",target);expect(r.CookingService.Supply("chef",c))
            local after=r.StateStore.Read()
            assert(after.items[after.participants.chef.slots[1]].token=="Bun")
            local drop=r.command("Drop","Plate");drop.itemId=after.participants.chef.slots[1]
            assert(not r.CookingService.Work("chef",drop),"two buns must not satisfy one-bun assembly")
            local q=setup(2);q.supply("Burger","Patty");local task=q.work("Drop","Stove")
            q.supply("Cheeseburger","Cheese");assert(not q.CookingService.Work("chef",q.command("Drop","Stove")))
            assert(q.StateStore.Read().tasks[task].state=="Running")
        end)
        check("ingredient change during heat rejects completion and releases every lock",function()
            local r=setup(1);r.supply("Steak","Meat");local id=r.work("Drop","Stove")
            expect(r.StateStore.Commit(nil,function(s) local item=s.items[s.stations.Stove.itemId];item.token="Patty";r.StateStore.Bump(item);return true end))
            r.tick(5);local s=r.StateStore.Read();assert(s.tasks[id].state=="Cancelled" and next(s.locks)==nil)
            assert(s.items[s.stations.Stove.itemId].quality=="Raw")
        end)
        check("dish cleanup releases the table without inventing another order",function()
            local r=setup(5)
            expect(r.StateStore.Commit(nil,function(s) s.orders.Table1.state="Washing";return r.CookingService.NextOrder(s,"Table1") end))
            local s=r.StateStore.Read()
            assert(s.orders.Table1.state=="Closed" and s.stations.Table1.orderId==nil)
            assert(not r.StateStore.Commit(nil,function(draft) return r.CookingService.NextOrder(draft,"Table1") end))
        end)
        check("duration tuning changes actual task finish time without controller changes",function()
            local r=setup(1,nil,function(_,recipes) recipes.Steak.steps[1].seconds=11 end)
            r.supply("Steak","Meat");local id=r.work("Drop","Stove")
            r.tick(5);assert(r.StateStore.Read().tasks[id].state=="Running")
            r.tick(6);assert(r.StateStore.Read().tasks[id].state=="Completed")
        end)
        check("assembly cancellation keeps all inputs; replacement ingredients cannot inherit progress",function()
            local r=setup(2);r.supply("Cheeseburger","Patty");r.work("Drop","Stove");r.tick(4)
            r.work("Pickup","Stove");r.work("Drop","Plate")
            r.supply("Cheeseburger","Bun");r.work("Drop","Plate")
            r.supply("Cheeseburger","Cheese");local id=r.work("Drop","Plate")
            r.tick(1);expect(r.ActionTaskService.Cancel("chef",1,id))
            local s=r.StateStore.Read();assert(#s.stations.Plate.itemIds==3)
            for _,itemId in ipairs(s.stations.Plate.itemIds) do assert(s.items[itemId].location=="Plate") end
            local resumed=r.work("Cook","Plate","runner")
            assert(r.StateStore.Read().tasks[resumed].resumedElapsed==1)
            expect(r.ActionTaskService.Cancel("runner",1,resumed))
            r.work("Pickup","Plate")
            expect(r.StateStore.Commit(nil,function(draft)
                local p=draft.participants.chef;local item=draft.items[p.slots[1]]
                assert(item.token=="Cheese");item.location="Discarded";item.ownerId=nil;item.slot=nil;p.slots[1]=nil
                r.StateStore.Bump(item);r.StateStore.Bump(p);return true
            end))
            r.supply("Cheeseburger","Cheese");local fresh=r.work("Drop","Plate")
            assert(r.StateStore.Read().tasks[fresh].resumedElapsed==0)
            r.tick(2);s=r.StateStore.Read()
            assert(#s.stations.Plate.itemIds==1 and s.items[s.stations.Plate.itemId].quality=="Ready")
        end)
        check("two preparation zones run independent heat tasks for one operator",function()
            local r=setup(4);r.supply("SteakSet","Meat");local meat=r.work("Drop","Stove")
            r.supply("SteakSet","Potato");r.work("Drop","Prep");r.tick(2)
            local potato=r.work("Cook","Prep")
            local s=r.StateStore.Read()
            assert(s.tasks[meat].state=="Running" and s.tasks[potato].state=="Running" and not s.participants.chef.taskId)
            r.tick(3);s=r.StateStore.Read();assert(s.tasks[meat].state=="Completed" and s.tasks[potato].state=="Running")
            r.tick(1);assert(r.StateStore.Read().tasks[potato].state=="Completed")
        end)
        check("sparse arrays, inconsistent IDs, ambiguous steps and capacities are rejected",function()
            local r,stage,recipes=setup(1)
            local bad=r.FrameworkSupport.Copy(recipes.Steak);bad.steps[99]=r.FrameworkSupport.Copy(bad.steps[1]);assert(not r.RecipeData.Validate(bad))
            bad=r.FrameworkSupport.Copy(stage);bad.recipePool.extra="Burger";assert(not r.StageData.Validate(bad,recipes))
            bad=r.FrameworkSupport.Copy(stage);bad.stations.Prep.capacity=0;assert(not r.StageData.Validate(bad,recipes))
            local defs=r.FrameworkSupport.Copy(recipes);defs.Steak.id="Other";assert(not r.StageData.Validate(stage,defs))
            bad=r.FrameworkSupport.Copy(recipes.Steak)
            table.insert(bad.steps,2,{id="other",label="other",operation="Pot",seconds=1,mode="Automatic",inputs={Meat=1},output="otherMeat",outputLabel="other",quality="Cooked"})
            bad.steps[3].inputs.otherMeat=1;assert(not r.RecipeData.Validate(bad))
        end)
        check("all stages expose one fixed ingredient at each physical display",function()
            for id=1,6 do
                local r,stage=setup(id);local seen={}
                for _,tokens in pairs(stage.supplies) do assert(#tokens==1 and not seen[tokens[1]]);seen[tokens[1]]=true end
            end
        end)
        check("supplies stay unlimited with raw, cooked and unserved ready food in field",function()
            local r=setup(1);local first=r.supply("Steak","Meat");r.work("Drop","Stove");r.tick(5)
            r.work("Pickup","Stove");r.work("Drop","Plate");r.tick(1)
            r.work("Pickup","Plate");r.work("Drop","PassNorth")
            local second=r.supply("Steak","Meat","runner")
            assert(first~=second and r.StateStore.Read().items[first].quality=="Ready")
            for index=1,12 do
                expect(r.StateStore.Commit(nil,function(s)
                    local p=s.participants.runner;local item=s.items[p.slots[1]]
                    item.location="Ground";item.ownerId=nil;item.slot=nil;item.groundPosition={x=index*.1,y=0,z=0}
                    p.slots[1]=nil;r.StateStore.Bump(p);r.StateStore.Bump(item);return true
                end))
                assert(r.supply("Steak","Meat","runner")~=second)
            end
        end)
        check("supplies also work while every matching customer is eating",function()
            local r=setup(1)
            expect(r.StateStore.Commit(nil,function(s) for _,order in pairs(s.orders) do order.state="Served" end;return true end))
            local s=r.StateStore.Read();local target
            for id,list in pairs(s.metadata.stage.supplies) do if list[1]=="Meat" then target=id end end
            expect(r.CookingService.Supply("chef",r.command("Pickup",target)))
            s=r.StateStore.Read();assert(s.items[s.participants.chef.slots[1]].token=="Meat")
        end)
        return report
    end
    return api
end
