-- Actual runtime controller/command/UI paths with fake engine and RPC adapters.
-- Does not verify Unity networking, physics, rendering, or two-device connectivity.
---@class KitchenRuntimeTests: MetaTables
---@type KitchenRuntimeTests: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "KitchenRuntimeTests" end
function this.Create()
    local api={}
    function api.Run(factories)
        local report={passed=0,failed=0,cases={}}
        local copy=factories.FrameworkSupport.Create({}).Copy
        local function check(name,fn)
            local ok,why=pcall(fn)
            report.cases[#report.cases+1]={name=name,passed=ok,reason=ok and "" or tostring(why)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function event()
            return {AddListener=function() end,RemoveListener=function() end}
        end
        local function instance(name)
            local builder={};builder.group=function(self) return self end;builder.tooltip=builder.group
            local ex=setmetatable({component=setmetatable({},{__index=function() return function() return nil end end})},
                {__index=function() return function() return builder end end})
            local json={encode=copy,decode=function(v) if type(v)=="table" then return copy(v) end;if v=="{}" then return {} end;error("fake JSON input") end}
            local env=setmetatable({__CREATOR__={new=function() return {} end},__EX_VARIABLE__=ex,
                __SERVER_CALL__=function() end,__CLIENT_CALL__=function() end,
                require=function(module) assert(module=="cjson");return json end,
                typeof=function(v)return v end,
                sg={Type={string="string"},ButtonState={Press="Press"},WorldObject="WorldObject",TextMeshPro="TextMeshPro",
                    Vector3={New=function(x,y,z)return{x=x,y=y,z=z}end},
                    Quaternion={New=function(x,y,z,w)return{x=x,y=y,z=z,w=w}end}}},
                {__index=_G})
            local chunk,err=load(HF_RUNTIME_SOURCES[name].."\nreturn this",name,"t",env)
            assert(chunk,err);return chunk()
        end
        local function session(stageId)
            local server=instance("KitchenRuntimeServer");local clients={};local players={}
            local apiPlayer={OnPlayerJoin={}}
            apiPlayer.OnPlayerJoin.AddListener=function(_,fn) apiPlayer.join=fn end
            apiPlayer.OnPlayerJoin.RemoveListener=function() end
            apiPlayer.GetPlayers=function() return players end
            local function player(id,user)
                local character={position={x=0,y=.2,z=0},forward={x=0,y=0,z=1},rotation={x=0,y=0,z=0,w=1}}
                character.Teleport=function(self,p) self.position=p;return true end
                return {id=id,userId=user,character=character,OnCharacterCreated=event()}
            end
            players[1]=player("connection-1","chef")
            local registry
            for _,name in ipairs({"FrameworkSupport","GameClock","StateStore","CommandLedger","ActionPolicy","ActionTaskService","GameSession","WorldAdapter","CommandGateway","RecipeData","StageData","CookingService","ServingService","InventoryService"}) do
                local f=factories[name]
                server[name.."Factory"]={GetLua=function() return {Create=function(deps) registry=deps;return f.Create(deps) end} end}
            end
            server.StageId=tostring(stageId);server.StageVariant="";server.RecipeGoldJson="{}"
            local stationIds={"SupplyA","SupplyB","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4","Wash","Trash","Chair1","Chair2","Chair3","Chair4"}
            for i,id in ipairs(stationIds) do server[id]={position={x=(i-1)%6*5-15,y=0,z=math.floor((i-1)/6)*5-5}} end
            server.Client={}
            server.serviceApi={playerService=apiPlayer}
            server.scriptObject={Log=function()end,CallOwner=function(_,_,connection,method,payload,result)
                local client=clients[connection];if client then client[method](payload,result) end
            end}
            server.OnAwake()
            players[2]=player("connection-2","runner");apiPlayer.join(players[2])
            for _,p in ipairs(players) do
                local client=instance("KitchenRuntimeClient")
                -- All exposed references are overwritten, as Unity injection does.
                for _,key in ipairs({"Server","Label","InteractButton","ReadyButton","CancelButton","PromptLabel","PromptRoot","ReadyRoot","CancelRoot","TimerLabel","GoldLabel","FoodRaw","FoodChopped","FoodCooked","FoodReady","FoodDirty","ActionGauge","ActionGaugeRoot","Presentation","RecipeSelect","RecipeSelectLabel","IngredientSelect","IngredientSelectLabel","KitchenUse","KitchenUseLabel","KitchenTake","KitchenTakeLabel","KitchenCancel","KitchenCancelLabel","RecipeDetails"}) do client[key]=nil end
                client.Server={}
                client.serviceApi={playerService={localPlayer=p,GetPlayers=function()return players end},inputService={OnButtonAction=event()}}
                client.scriptObject={Log=function()end,CallServer=function(_,_,method,payload) server.callerPlayer=p;server[method](payload) end}
                for _,key in ipairs({"Label","TimerLabel","GoldLabel","PromptLabel","RecipeSelectLabel","IngredientSelectLabel","KitchenUseLabel","KitchenTakeLabel","KitchenCancelLabel","RecipeDetails"}) do client[key]={text=""} end
                for _,key in ipairs({"RecipeSelect","IngredientSelect","KitchenUse","KitchenTake","KitchenCancel"}) do client[key]={onClick=event()} end
                for _,key in ipairs({"PromptRoot","CancelRoot","ActionGaugeRoot"}) do client[key]={SetActive=function(self,on)self.active=on end} end
                for _,id in ipairs(stationIds) do
                    local label={text=""}
                    local ref={SetActive=function(self,on)self.active=on end}
                    ref.CastByType=function() return true,{GetComponentByType=function()return true,label end} end
                    client["Status"..id]=ref;client["testLabel"..id]=label
                end
                clients[p.id]=client;client.OnStart()
                server.callerPlayer=p;server.Hello()
            end
            server.OnUpdate(0);server.OnUpdate(5)
            local s=registry.StateStore.Read();assert(s.phase=="Running")
            local r={server=server,clients=clients,players=players,registry=registry}
            r.client=function(who)return clients[players[who or 1].id] end
            r.near=function(id,who)
                local p=players[who or 1];p.character.position=copy(server[id].position)
                server.callerPlayer=p;server.Poll() -- movement in this fixture takes no real frames
                r.client(who).OnUpdate(.2)
            end
            r.tick=function(seconds)
                while seconds>0 do
                    local dt=math.min(.25,seconds)
                    for _,p in ipairs(players) do server.callerPlayer=p;server.Poll() end
                    server.OnUpdate(dt)
                    for _,client in pairs(clients) do client.OnUpdate(dt) end
                    seconds=seconds-dt
                end
            end
            r.use=function(id,who) r.near(id,who);r.client(who).Interact();r.client(who).OnUpdate(.2) end
            r.take=function(id,who) r.near(id,who);r.client(who).Take();r.client(who).OnUpdate(.2) end
            r.supply=function(token,who)
                local client=r.client(who);local stage=registry.StateStore.Read().metadata.stage
                local id
                for candidate,list in pairs(stage.supplies) do for _,t in ipairs(list) do if t==token then id=candidate end end end
                r.near(id,who)
                local label=registry.StateStore.Read().metadata.ingredients[token]
                for _=1,20 do
                    if client.IngredientSelectLabel.text:find(label,1,true) then break end
                    client.NextIngredient();client.OnUpdate(.2)
                end
                assert(client.IngredientSelectLabel.text:find(label,1,true),"ingredient selection")
                client.Interact();client.OnUpdate(.2)
                local s2=registry.StateStore.Read();local item=s2.items[s2.participants[players[who or 1].userId].slots[1]]
                assert(item and item.token==token,"ingredient acquisition");return item.id
            end
            return r
        end
        for stage=1,6 do
            check("runtime stage "..stage.." boot, RPC snapshots, menu selection and HUD",function()
                local r=session(stage);local c=r.client()
                c.OnUpdate(.2)
                local s=r.registry.StateStore.Read()
                assert(c.Label.text:find(s.metadata.stage.label,1,true))
                assert(c.RecipeDetails.text:find(s.metadata.recipes[s.metadata.stage.recipePool[1]].label,1,true))
                c.NextRecipe();c.OnUpdate(.2)
                assert(c.RecipeSelectLabel.text:find(s.metadata.recipes[s.metadata.stage.recipePool[2]].label,1,true))
                assert(not c.PromptRoot.active and not c.ActionGaugeRoot.active)
            end)
        end
        check("burger full client inputs, automatic heat, assembly, handoff, reward and wash",function()
            local r=session(2);local c=r.client();local d=r.registry
            local patty=r.supply("Patty");c.Retry();assert(d.StateStore.Read().participants.chef.slots[1]==patty)
            r.use("Stove");local s=d.StateStore.Read()
            local heat=s.locks["station:Stove"];assert(heat and not s.participants.chef.taskId)
            r.supply("Bun");r.use("Plate")
            assert(#d.StateStore.Read().stations.Plate.itemIds==1)
            r.tick(2);local percent=tonumber(c.testLabelStove.text:match("(%d+)%%"));assert(percent and percent>=45 and percent<=55,c.testLabelStove.text)
            assert(not c.ActionGaugeRoot.active)
            r.tick(2);assert(d.StateStore.Read().tasks[heat].state=="Completed")
            r.take("Stove");r.use("Plate");r.tick(2)
            r.take("Plate");s=d.StateStore.Read()
            assert(s.items[s.participants.chef.slots[1]].quality=="Ready")
            r.use("PassNorth");r.take("PassNorth",2)
            r.use("Table1",2);s=d.StateStore.Read()
            assert(s.orders.Table1.state=="Served" and s.metadata.gold==110 and s.metadata.completedServiceMissions==1,
                s.orders.Table1.state..":"..tostring(s.metadata.gold)..":"..r.client(2).Label.text)
            r.client(2).Retry();assert(d.StateStore.Read().metadata.gold==110)
            r.use("Table1",2);r.use("Wash",2);r.tick(2)
            assert(d.StateStore.Read().orders.Table1.state=="Active")
        end)
        check("pizza actual client combines raw toppings and oven continues while far away",function()
            local r=session(3);local d=r.registry
            r.supply("Dough");r.use("Prep");r.tick(2);r.take("Prep");r.use("Plate")
            r.supply("Sauce");r.use("Plate");r.supply("Cheese");r.use("Plate");r.tick(2)
            r.take("Plate");r.use("Stove")
            local task=d.StateStore.Read().locks["station:Stove"];assert(task)
            r.near("Table4");r.tick(8);assert(d.StateStore.Read().tasks[task].state=="Completed")
            r.take("Stove");r.use("Plate");r.tick(1);r.take("Plate")
            local s=d.StateStore.Read();assert(s.items[s.participants.chef.slots[1]].recipeId=="CheesePizza")
            r.use("Table1");assert(d.StateStore.Read().orders.Table1.state=="Served")
        end)
        check("world task cancellation through client resumes same item and ignores duplicate retry",function()
            local r=session(1);local c=r.client();local d=r.registry
            r.supply("Vegetables");r.use("Prep");r.tick(1);c.Cancel()
            local s=d.StateStore.Read();assert(not s.participants.chef.taskId and not s.locks["station:Prep"])
            assert(c.ActionGaugeRoot.active==false)
            r.use("Prep");local task=d.StateStore.Read().participants.chef.taskId
            assert(task and d.StateStore.Read().tasks[task].resumedElapsed==1)
            c.Retry();assert(d.StateStore.Read().participants.chef.taskId==task)
            r.tick(1);assert(d.StateStore.Read().tasks[task].state=="Completed")
        end)
        check("closing processes earlier heat deadlines and cancels heat exactly at closing",function()
            for _,startTime in ipairs({294,295}) do
                local r=session(1);local d=r.registry;local c=r.client()
                c.NextRecipe();c.OnUpdate(.2)
                d.GameClock.Advance(startTime)
                r.supply("Meat");r.use("Stove")
                local id=d.StateStore.Read().locks["station:Stove"]
                for _,player in ipairs(r.players) do r.server.callerPlayer=player;r.server.Poll() end
                r.server.OnUpdate(6)
                local s=d.StateStore.Read()
                assert(s.phase=="Closed" and next(s.locks)==nil and s.stageTime==300)
                assert(s.tasks[id].state==(startTime==294 and "Completed" or "Cancelled"))
            end
        end)
        check("automatic work is cancelled on disconnect without consuming ingredients",function()
            local r=session(1);local d=r.registry;local c=r.client()
            c.NextRecipe();c.OnUpdate(.2);r.supply("Meat");r.use("Stove")
            local id=d.StateStore.Read().locks["station:Stove"]
            r.server.OnUpdate(9)
            local s=d.StateStore.Read()
            assert(s.phase=="TechnicalAbort" and s.tasks[id].state=="Cancelled" and next(s.locks)==nil)
            assert(s.items[s.stations.Stove.itemId].quality=="Raw")
        end)
        return report
    end
    return api
end
