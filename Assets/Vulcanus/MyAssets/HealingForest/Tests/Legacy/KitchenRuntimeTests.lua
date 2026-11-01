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
            local ex=setmetatable({asset=setmetatable({},{__index=function() return function() return nil end end}),component=setmetatable({},{__index=function() return function() return nil end end})},
                {__index=function() return function() return builder end end})
            local json={encode=copy,decode=function(v) if type(v)=="table" then return copy(v) end;if v=="{}" then return {} end;error("fake JSON input") end}
            local env=setmetatable({__CREATOR__={new=function() return {} end},__EX_VARIABLE__=ex,
                __SERVER_CALL__=function() end,__CLIENT_CALL__=function() end,
                require=function(module) assert(module=="cjson");return json end,
                typeof=function(v)return v end,
                sg={Type={string="string"},ButtonState={Press="Press"},WorldObject="WorldObject",TextMeshPro="TextMeshPro",CharacterInputController="CharacterInputController",
                    UI={RawImage="RawImage"},Color={New=function(r,g,b,a)return{r=r,g=g,b=b,a=a}end},
                    Vector3={New=function(x,y,z)return{x=x,y=y,z=z}end},
                    Quaternion={New=function(x,y,z,w)return{x=x,y=y,z=z,w=w}end}}},
                {__index=_G})
            local chunk,err=load(HF_RUNTIME_SOURCES[name].."\nreturn this",name,"t",env)
            assert(chunk,err);local result=chunk()
            -- Unity injects null for unbound references; declaration builders are not runtime objects.
            for key,value in pairs(result) do if value==builder then result[key]=nil end end
            return result
        end
        local function session(stageId,editLayout)
            local server=instance("KitchenRuntimeServer");local clients={};local players={}
            local apiPlayer={OnPlayerJoin={}}
            apiPlayer.OnPlayerJoin.AddListener=function(_,fn) apiPlayer.join=fn end
            apiPlayer.OnPlayerJoin.RemoveListener=function() end
            apiPlayer.GetPlayers=function() return players end
            local function player(id,user)
                local controller={jumpEnabled=true}
                controller.SetJumpActionEnabled=function(self,on) self.jumpEnabled=on end
                local child={CastByType=function(_,kind)return kind=="CharacterInputController",controller end}
                local character={position={x=0,y=.2,z=0},forward={x=0,y=0,z=1},rotation={x=0,y=0,z=0,w=1},testInput=controller}
                character.GetChildren=function()return {child} end
                character.Teleport=function(self,p) self.position=p;return true end
                return {id=id,userId=user,character=character,OnCharacterCreated=event()}
            end
            players[1]=player("connection-1","chef")
            local registry
            for _,name in ipairs({"FrameworkSupport","GameClock","StateStore","CommandLedger","ActionPolicy","ActionTaskService","GameSession","WorldAdapter","CommandGateway","RecipeData","StageData","CookingService","ServingService","InventoryService","CustomerBehavior","OrderScheduler"}) do
                local f=factories[name]
                server[name.."Factory"]={GetLua=function() return {Create=function(deps) registry=deps;return f.Create(deps) end} end}
            end
            server.StageId=tostring(stageId);server.StageVariant="";server.RecipeGoldJson="{}"
            server.CustomerEntrance={position={x=8,y=0,z=-8}}
            server.CustomerInterval=30;server.CustomerPatience=90;server.CustomerTimeoutGold=30
            local stationIds={"SupplyA","SupplyB","SupplyC","SupplyD","SupplyE","SupplyF","SupplyG","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4","Wash","Trash","Chair1","Chair2","Chair3","Chair4"}
            for i,id in ipairs(stationIds) do server[id]={position={x=(i-1)%6*5-15,y=0,z=math.floor((i-1)/6)*5-5},SetActive=function(self,on)self.active=on end} end
            for i=1,4 do server["Chair"..i].eulerAngles={x=0,y=180,z=0} end
            server.Client={}
            server.serviceApi={playerService=apiPlayer}
            server.scriptObject={Log=function()end,CallOwner=function(_,_,connection,method,payload,result)
                local client=clients[connection];if client then client[method](payload,result) end
            end}
            if editLayout then editLayout(server) end
            server.OnAwake()
            players[2]=player("connection-2","runner");apiPlayer.join(players[2])
            for _,p in ipairs(players) do
                local client=instance("KitchenRuntimeClient")
                -- All exposed references are overwritten, as Unity injection does.
                for _,key in ipairs({"Server","Label","InteractButton","ReadyButton","CancelButton","PromptLabel","PromptRoot","ReadyRoot","CancelRoot","TimerLabel","GoldLabel","FoodRaw","FoodChopped","FoodCooked","FoodReady","FoodDirty","ActionGauge","ActionGaugeRoot","Presentation","RecipeSelect","RecipeSelectLabel","IngredientSelect","IngredientSelectLabel","KitchenUse","KitchenUseLabel","KitchenTake","KitchenTakeLabel","KitchenCancel","KitchenCancelLabel","RecipeDetails","Order2","Order3","Order4","MenuRoot","IngredientRoot","CancelActionRoot","PreviewRoot","SuppliesRoot","CrateLibrary","OrderIcon1","OrderIcon2","OrderIcon3","OrderIcon4","IconStew","IconSteak","IconDessert","IconBurger","IconPizza","ActionIcon","OrderRoot1","OrderRoot2","OrderRoot3","OrderRoot4"}) do client[key]=nil end
                client.Server={}
                client.HeatProgress={value=0}
                client.serviceApi={playerService={localPlayer=p,GetPlayers=function()
                    local list={}
                    for _,remote in ipairs(players) do
                        list[#list+1]={id=remote.id,userId=remote==p and p.userId or "unavailable",character=remote.character}
                    end
                    return list
                end},inputService={OnButtonAction=event()},uiService={FindAll=function(_,name)return name=="HF_ServiceHUD" and {client.testServiceHUD} or {} end,
                    WorldToScreenPoint=function(_,p)return copy(p)end,ScreenToWorldPoint=function(_,p)return copy(p)end}}
                client.testVisuals={}
                client.testServiceHUD={SetActive=function(self,on)self.active=on end}
                for i=1,4 do
                    client["OrderRoot"..i]={position={x=0,y=0,z=10},SetActive=function(self,on)self.active=on end}
                    client["WaitProgressRoot"..i]=nil
                    client["WaitProgress"..i]=nil
                    client["WaitProgress"..i.."Fill"]=nil
                    client["OrderRing"..i]=nil
                end
                client.serviceApi.world={Find=function()
                    return {pixelWidth=1280,pixelHeight=720,WorldToScreenPoint=function(_,p)return{x=640+p.x*10,y=360+p.z*10+p.y*5,z=20}end}
                end,Instantiate=function(_,source,position,rotation)
                    local view={position=copy(position),rotation=copy(rotation),quality=source.quality}
                    view.SetActive=function(self,on)self.active=on end
                    view.SetTransform=function(self,pos,rot)self.position=copy(pos);self.rotation=copy(rot) end
                    view.Destroy=function(self)self.destroyed=true end
                    client.testVisuals[#client.testVisuals+1]=view;return view
                end}
                for _,quality in ipairs({"Raw","Chopped","Cooked","Ready","Dirty"}) do client["Food"..quality]={quality=quality} end
                client.scriptObject={Log=function()end,CallServer=function(_,_,method,payload) server.callerPlayer=p;server[method](payload) end}
                for _,key in ipairs({"Label","TimerLabel","GoldLabel","PromptLabel","RecipeSelectLabel","IngredientSelectLabel","KitchenUseLabel","KitchenTakeLabel","KitchenCancelLabel","RecipeDetails","Order2","Order3","Order4"}) do client[key]={text=""} end
                for _,key in ipairs({"RecipeSelect","IngredientSelect","KitchenUse","KitchenTake","KitchenCancel"}) do client[key]={onClick=event()} end
                for _,key in ipairs({"PromptRoot","CancelRoot","ActionGaugeRoot","MenuRoot","IngredientRoot","CancelActionRoot"}) do client[key]={SetActive=function(self,on)self.active=on end} end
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
            -- Keep cooking scenarios deterministic; random selection has separate behavior cases.
            registry.Adapters.chooseCustomerRecipe=function()return 1 end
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
                assert(client.KitchenTakeLabel.text:find("집기",1,true),"inventory action must offer pickup")
                client.Take();client.OnUpdate(.2)
                local s2=registry.StateStore.Read();local item=s2.items[s2.participants[players[who or 1].userId].slots[1]]
                assert(item and item.token==token,"ingredient acquisition");return item.id
            end
            return r
        end
        check("rear hall entrance and removed pass counters preserve all stage menus",function()
            for stageId=1,6 do
                local r=session(stageId,function(server)
                    server.PassNorth=nil;server.PassSouth=nil
                    server.CustomerEntrance.position={x=0,y=0,z=9.8}
                    for i=1,4 do server["Chair"..i].position={x=12.5-i*5,y=0,z=4.3} end
                end)
                local s=r.registry.StateStore.Read()
                assert(not s.stations.PassNorth and not s.stations.PassSouth)
                assert(#s.metadata.stage.deliveryRoutes==1 and s.metadata.stage.deliveryRoutes[1]=="Plate")
                if stageId==5 then
                    local operations={}
                    for _,op in ipairs(s.stations.Plate.operations) do operations[op]=true end
                    assert(operations.FillCup and operations.Finish,"cafe finishing stays available at plating")
                end
                r.tick(10);s=r.registry.StateStore.Read()
                local order=s.orders[s.stations.Table1.orderId]
                local npc=s.npcs[order.customerId]
                assert(math.abs(npc.entryRoute[1].z-12.8)<.001,"customer starts outside the rear entrance")
                assert(npc.entryRoute[2].x==0 and math.abs(npc.entryRoute[2].z-9.8)<.001)
                assert(npc.entryRoute[3].z==s.stations.Table1.customerSeat.z+1.1)
            end
        end)
        for stage=1,6 do
            check("runtime stage "..stage.." boot, RPC snapshots, physical supplies and HUD",function()
                local r=session(stage);local c=r.client()
                c.OnUpdate(.2)
                local s=r.registry.StateStore.Read()
                assert(c.Label.text:find("P1",1,true) and c.Label.text:find("연결됨",1,true))
                assert(next(s.orders)==nil and c.RecipeDetails.text=="" and c.Order2.text=="")
                for i=1,4 do assert(not c["OrderRoot"..i].active) end
                assert(c.testServiceHUD.active==false)
                for _,p in ipairs(r.players) do
                    assert(p.character.testInput.jumpEnabled==false,"both local clients disable jump on startup")
                end
                r.tick(10);s=r.registry.StateStore.Read()
                local order=s.orders[s.stations.Table1.orderId]
                assert(order and order.state=="Arriving" and not order.deadline)
                local seatedAt=s.npcs[order.customerId].nextAt
                r.tick(seatedAt-10);s=r.registry.StateStore.Read();order=s.orders[order.id]
                assert(order.state=="Active" and order.createdAt==seatedAt)
                assert(s.metadata.recipes[order.recipeId] and c.RecipeDetails.text=="")
                assert(c.OrderRoot1.active and not c.OrderRoot2.active)
                assert(c.OrderRoot1.position.x==640+s.stations.Table1.x*10)
                assert(not c.MenuRoot.active and not c.IngredientRoot.active)
                assert(c.NextRecipe==nil and c.NextIngredient==nil)
                assert(not c.PromptRoot.active and not c.ActionGaugeRoot.active and not c.CancelActionRoot.active)
            end)
        end
        check("order icons stay visible on suspension and hide safely outside active play",function()
            local r=session(1);r.tick(10)
            local seated=r.registry.StateStore.Read()
            local order=seated.orders[seated.stations.Table1.orderId]
            r.tick(seated.npcs[order.customerId].nextAt-r.registry.GameClock.Now())
            local c=r.client();c.Server=nil
            local snapshot=copy(c.GetPresentationState())
            snapshot.revision=snapshot.revision+1;snapshot.phase="Suspended"
            c.Snapshot(snapshot,{})
            c.OnUpdate(.25)
            assert(c.OrderRoot1.active,"suspension preserves the customer order icon")
            c.OnUpdate(1)
            assert(c.OrderRoot1.active)
            for _,phase in ipairs({"Lobby","Closed","TechnicalAbort"}) do
                snapshot.revision=snapshot.revision+1;snapshot.phase=phase
                c.Snapshot(snapshot,{})
                c.OnUpdate(.25)
                for i=1,4 do
                    assert(not c["OrderRoot"..i].active,
                        "inactive phase hides order UI without reading false as a station")
                end
            end
        end)
        check("burger full client inputs, automatic heat, assembly, handoff, reward and wash",function()
            local r=session(2);local c=r.client();local d=r.registry;r.tick(25)
            local patty=r.supply("Patty");c.Retry();assert(d.StateStore.Read().participants.chef.slots[1]==patty)
            r.use("Stove");local s=d.StateStore.Read()
            local heat=s.locks["station:Stove"];assert(heat and not s.participants.chef.taskId)
            r.supply("Bun");r.use("Plate")
            assert(#d.StateStore.Read().stations.Plate.itemIds==1)
            r.tick(2);assert(c.HeatProgress.value>=.45 and c.HeatProgress.value<=.60,"automatic heat gauge")
            assert(not c.ActionGaugeRoot.active)
            r.tick(2);assert(d.StateStore.Read().tasks[heat].state=="Completed")
            r.take("Stove");r.use("Plate");r.tick(2)
            r.take("Plate");s=d.StateStore.Read()
            assert(s.items[s.participants.chef.slots[1]].quality=="Ready")
            r.use("PassNorth");r.take("PassNorth",2)
            r.use("Table1",2);s=d.StateStore.Read()
            assert(s.orders[s.stations.Table1.orderId].state=="Eating" and s.metadata.gold==110 and s.metadata.completedServiceMissions==1,
                s.orders[s.stations.Table1.orderId].state..":"..tostring(s.metadata.gold)..":"..r.client(2).Label.text)
            r.client(2).Retry();assert(d.StateStore.Read().metadata.gold==110)
            r.client(2).OnUpdate(.2)
            local orderId=s.stations.Table1.orderId
            r.use("Table1",2);assert(d.StateStore.Read().participants.runner.slots[1]==nil,"cannot collect while eating")
            r.tick(5);r.use("Table1",2);r.use("Wash",2);r.tick(2)
            s=d.StateStore.Read()
            assert(s.orders[orderId].state=="Closed")
            local customer=s.npcs[s.orders[orderId].customerId]
            if customer.nextAt then r.tick(customer.nextAt-d.GameClock.Now()) end
            assert(d.StateStore.Read().stations.Table1.orderId==nil)
        end)
        check("pizza actual client combines raw toppings and oven continues while far away",function()
            local r=session(3);local d=r.registry;r.tick(25)
            r.supply("Dough");r.use("Prep");r.tick(2);r.take("Prep");r.use("Plate")
            r.supply("Sauce");r.use("Plate");r.supply("Cheese");r.use("Plate");r.tick(2)
            r.take("Plate");r.use("Stove")
            local task=d.StateStore.Read().locks["station:Stove"];assert(task)
            r.near("Table4");r.tick(8);assert(d.StateStore.Read().tasks[task].state=="Completed")
            r.take("Stove");r.use("Plate");r.tick(1);r.take("Plate")
            local s=d.StateStore.Read();assert(s.items[s.participants.chef.slots[1]].recipeId=="CheesePizza")
            r.use("Table1");local final=d.StateStore.Read();assert(final.orders[final.stations.Table1.orderId].state=="Eating")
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
                c.OnUpdate(.2);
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
            c.OnUpdate(.2);r.supply("Meat");r.use("Stove")
            local id=d.StateStore.Read().locks["station:Stove"]
            r.server.OnUpdate(9)
            local s=d.StateStore.Read()
            assert(s.phase=="TechnicalAbort" and s.tasks[id].state=="Cancelled" and next(s.locks)==nil)
            assert(s.items[s.stations.Stove.itemId].quality=="Raw")
        end)
        check("inventory reports held recipe and action controls stay separate",function()
            local r=session(1);local c=r.client();r.supply("Meat")
            assert(c.KitchenTake.interactable==true and c.KitchenTakeLabel.text:find("고기",1,true))
            r.use("Stove");r.tick(5);r.near("Stove")
            assert(c.KitchenTake.interactable==true)
            r.take("Stove");assert(c.KitchenTakeLabel.text:find("조리 완료",1,true))
        end)
        check("remote physical display pickup is rejected and changes no inventory",function()
            local r=session(1);local d=r.registry;local p=r.players[1]
            r.near("Table4")
            local s=d.StateStore.Read()
            r.server.callerPlayer=p
            r.server.Command({sessionId=s.sessionId,epoch=s.participants.chef.epoch,commandId=999,
                action="Pickup",targetId="SupplyA",expectedVersions={
                    {collection="participants",id="chef",version=s.participants.chef.version},
                    {collection="stations",id="SupplyA",version=s.stations.SupplyA.version}}})
            assert(d.StateStore.Read().participants.chef.slots[1]==nil)
        end)
        check("both clients render both carried items even without remote account IDs",function()
            local r=session(1);r.supply("Meat");r.supply("Vegetables",2);r.tick(.25)
            for _,c in pairs(r.clients) do
                local live={};for _,v in ipairs(c.testVisuals) do if v.active and not v.destroyed then live[#live+1]=v end end
                assert(#live==2,"each client must render both items")
                for _,p in ipairs(r.players) do
                    local found=false
                    for _,v in ipairs(live) do if math.abs(v.position.x-p.character.position.x)<.01 and math.abs(v.position.z-p.character.position.z-.7)<.01 then found=true end end
                    assert(found,"food must follow the matching character")
                end
            end
        end)
        check("missing remote Character uses server pose and recovers without duplicate visual",function()
            local r=session(1);r.supply("Meat",2)
            local c=r.client()
            c.serviceApi.playerService.GetPlayers=function()return {r.players[1]} end
            c.OnUpdate(.2)
            local live=0
            for _,v in ipairs(c.testVisuals) do if v.active and not v.destroyed then
                live=live+1;assert(v.position.x==r.players[2].character.position.x)
            end end
            assert(live==1,"server pose must show remotely carried food")
        end)
        check("floor drop, teammate pickup and retries keep one item identity",function()
            local r=session(1);local id=r.supply("Meat");local c=r.client()
            r.players[1].character.position={x=-6.7,y=.2,z=0}
            c.Take();c.Retry();r.tick(.25)
            local s=r.registry.StateStore.Read()
            assert(s.items[id].location=="Ground" and not s.items[id].ownerId and not s.participants.chef.slots[1])
            assert(s.items[id].groundPosition.x==-6.7)
            r.players[2].character.position={x=-6.4,y=.2,z=0}
            r.server.callerPlayer=r.players[2];r.server.Poll();r.client(2).OnUpdate(.2)
            r.client(2).Take();r.client(2).Retry();r.tick(.25)
            s=r.registry.StateStore.Read()
            assert(s.items[id].ownerId=="runner" and s.participants.runner.slots[1]==id and not s.participants.chef.slots[1])
            local count=0;for _ in pairs(s.items) do count=count+1 end;assert(count==1)
            assert(s.items[id].groundPosition==nil)
        end)
        check("distant and stale floor pickup reject without cloning or removing item",function()
            local r=session(1);local id=r.supply("Meat");r.players[1].character.position={x=-6.7,y=.2,z=0}
            r.client().Take();local d=r.registry;local s=d.StateStore.Read()
            local function command(who,sequence)
                return {sessionId=s.sessionId,epoch=1,commandId=sequence,action="Pickup",targetId="Ground",itemId=id,expectedVersions={
                    {collection="participants",id=who,version=s.participants[who].version},{collection="items",id=id,version=s.items[id].version}}}
            end
            r.server.callerPlayer=r.players[2];r.server.Command(command("runner",990))
            assert(d.StateStore.Read().items[id].location=="Ground")
            local stale=command("runner",991)
            r.client().OnUpdate(.2);r.client().Take()
            r.players[2].character.position={x=-6.6,y=.2,z=0};r.server.callerPlayer=r.players[2];r.server.Command(stale)
            s=d.StateStore.Read();assert(s.items[id].ownerId=="chef" and not s.participants.runner.slots[1])
        end)
        check("outside floor drop preserves held food and ongoing cooking is not bypassed",function()
            local r=session(1);local id=r.supply("Meat")
            r.players[1].character.position={x=20,y=.2,z=0};r.client().Take()
            local s=r.registry.StateStore.Read();assert(s.items[id].location=="Carried")
            r.use("Stove");s=r.registry.StateStore.Read();assert(s.locks["item:"..id])
        end)
        check("raw supply swap is atomic, duplicate-safe and same ingredient is unchanged",function()
            local r=session(1);local d=r.registry;local first=r.supply("Vegetables")
            r.use("SupplyB");local s=d.StateStore.Read();local second=s.participants.chef.slots[1]
            assert(second~=first and s.items[second].token=="Meat")
            assert(s.items[first].location=="Consumed" and s.items[first].returnedToSupply and not s.items[first].ownerId)
            r.client().Retry();assert(d.StateStore.Read().participants.chef.slots[1]==second)
            r.use("SupplyB");s=d.StateStore.Read();assert(s.participants.chef.slots[1]==second)
            local count=0;for _ in pairs(s.items)do count=count+1 end;assert(count==2)
            r.near("SupplyC");assert(r.client().KitchenUseLabel.text=="교체")
            r.client().Take();s=d.StateStore.Read();assert(s.items[s.participants.chef.slots[1]].token=="DessertBase")
        end)
        check("supply preserves partially prepared, cooked and ready food",function()
            local r=session(1);local d=r.registry;local id=r.supply("Vegetables")
            r.use("Prep");r.tick(1);r.client().Cancel();r.take("Prep");r.use("SupplyB")
            local s=d.StateStore.Read();assert(s.participants.chef.slots[1]==id and s.items[id].actionProgress)
            r.use("Prep");r.tick(1);r.take("Prep");r.use("SupplyB")
            s=d.StateStore.Read();assert(s.participants.chef.slots[1]==id and s.items[id].quality=="Chopped")
            r.use("Stove");r.tick(5);r.take("Stove");r.use("SupplyB")
            s=d.StateStore.Read();assert(s.participants.chef.slots[1]==id and s.items[id].quality=="Cooked")
            r.use("Plate");r.tick(1);r.take("Plate");r.use("SupplyB")
            s=d.StateStore.Read();assert(s.participants.chef.slots[1]==id and s.items[id].quality=="Ready")
        end)
        check("scheduled arrivals cap active orders, defer without timers and cancel after cutoff",function()
            local r=session(1);local d=r.registry
            -- Long patience exposes the deferred-queue boundary independently of normal tuning.
            assert(d.StateStore.Commit(nil,function(s) s.metadata.stage.customerFlow.patienceSeconds=290;return true end))
            r.tick(80);local s=d.StateStore.Read()
            local active,total=0,0
            for _,o in pairs(s.orders)do total=total+1;if o.state=="Active" then active=active+1 end end
            assert(active==2 and total==2 and not d.OrderScheduler.ScheduleStatus()[3])
            assert(s.orders[s.sessionId..":order:3"]==nil,"deferred visit has no order or deadline")
            local first=s.orders[s.stations.Table1.orderId]
            assert(d.StateStore.Commit(nil,function(draft)
                local o=draft.orders[first.id];o.state="Served";o.servedAt=d.GameClock.Now()
                return d.CustomerBehavior.Served(draft,o)
            end))
            r.tick(.25);s=d.StateStore.Read()
            local third=s.orders[s.sessionId..":order:3"]
            assert(third and third.state=="Arriving" and not third.createdAt and not third.deadline)
            local seatedAt=s.npcs[third.customerId].nextAt
            r.tick(seatedAt-d.GameClock.Now());third=d.StateStore.Read().orders[third.id]
            assert(third.createdAt==seatedAt and third.deadline==300 and third.recipeId=="ForestStew" and third.id~=first.id)
            r.tick(180);local status=d.OrderScheduler.ScheduleStatus()
            assert(status[4]=="Cancelled" and status[5]=="Cancelled" and status[6]=="Cancelled")
        end)
        check("customer timeout exits and frees table; pause advances neither visits nor patience",function()
            local r=session(1);local d=r.registry;r.tick(10);local s=d.StateStore.Read()
            local id=s.stations.Table1.orderId;local npc=s.npcs[s.orders[id].customerId]
            assert(not npc.presentationHidden and npc.behaviors.CustomerBehavior=="Entering" and #npc.history==1)
            d.GameClock.SetRunning(false);d.GameClock.Advance(20);assert(d.GameClock.Now()==10)
            d.CustomerBehavior.Tick();d.OrderScheduler.Expire();assert(d.StateStore.Read().orders[id].state=="Arriving")
            d.GameClock.SetRunning(true);r.tick(npc.nextAt-d.GameClock.Now())
            local deadline=d.StateStore.Read().orders[id].deadline
            local patience=deadline-d.StateStore.Read().orders[id].createdAt
            r.tick(deadline-patience*.5-d.GameClock.Now())
            assert(d.StateStore.Read().orders[id].state=="Active")
            r.tick(patience*.25)
            assert(d.StateStore.Read().orders[id].state=="Active")
            r.tick(deadline-d.GameClock.Now())
            s=d.StateStore.Read();assert(s.orders[id].state=="Expired" and s.stations.Table1.orderId==id)
            assert(s.npcs[npc.id].behaviors.CustomerBehavior=="Leaving")
            r.tick(s.npcs[npc.id].nextAt-d.GameClock.Now());s=d.StateStore.Read()
            assert(s.npcs[npc.id].behaviors.CustomerBehavior=="Exited" and not s.stations.Table1.orderId)
            assert(not r.client().OrderRoot1.active)
        end)
        return report
    end
    return api
end
