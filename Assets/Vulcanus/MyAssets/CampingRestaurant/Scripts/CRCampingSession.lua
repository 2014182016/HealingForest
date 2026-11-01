-- Server-owned solo day loop built on the existing cooking value objects and atomic ServingService.
-- Version 2 solo state. Persistence transport is separate; Export/Restore use one owner snapshot.
-- Money is not part of the snapshot: metadata.coins is a working copy of the restaurant ledger
-- (cr_restaurant_v1 salesBalance), seeded by SetBalance and never exported or restored.
---@class CRCampingSession: MetaTables
---@type CRCampingSession: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRCampingSession" end
function this.Create(d)
    local store,rules=d.StateStore,d.CRCookingRules
    local cfg=rules.Config
    local function stats() return {sales=0,tips=0,used={Fish=0,Clam=0,Herb=0},completed=0,sold=0,affinity=0} end
    local api={}
    local now,serial=0,0
    local F,S="HerbGrilledFish","ClamSoup"
    local function id(prefix) serial=serial+1;return prefix..serial end
    local function count(b) return (b.Fish or 0)+(b.Clam or 0)+(b.Herb or 0) end
    -- Participants in this session (solo build: always the owner). Scales harvest and guests.
    local function headcount(s) local n=0;for _ in pairs(s.participants) do n=n+1 end;return math.max(1,n) end
    local function activeOrder(s,key)
        for _,oid in ipairs(s.metadata.orderIds or {}) do local o=s.orders[oid];if o.tableId==(key or "Table") and o.state=="Active" then return o end end
    end
    local function issue(s)
        local m=s.metadata
        for _,tableKey in ipairs(m.tableIds) do
            local busy=false
            for _,o in pairs(s.orders) do if o.tableId==tableKey and o.customerState~="Exited" then busy=true end end
            if not busy then
                for _,oid in ipairs(m.orderIds) do
                    local o=s.orders[oid]
                    if o.customerState=="Queued" then o.tableId=tableKey;o.customerState="Entering";o.customerTime=0;break end
                end
            end
        end
        m.orderId=nil
        for _,oid in ipairs(m.orderIds) do local o=s.orders[oid];if o.state=="Active" then m.orderId=oid;break end end
    end
    d.GameClock={Now=function() return now end,IsActionTime=function() return true end}
    d.CompleteServiceMission=function(s,food,order)
        if s.metadata.period~="Business" then return false,"BUSINESS_CLOSED" end
        local linked=false;for _,oid in ipairs(food.orderIds or {}) do if oid==order.id then linked=true end end
        if not linked or order.rewarded then return false,"ORDER_LINK_MISMATCH" end
        local revenue,affinity,satisfaction,base,tip,bonus=rules.Reward(food.recipeId,food.score or 0,order.preferred)
        local m=s.metadata
        order.rewarded=true;order.customerState="Eating";order.customerTime=0;order.kitchenStatus="Served"
        m.revenue=m.revenue+revenue;m.coins=m.coins+revenue;m.affinity=m.affinity+affinity;m.served=m.served+1
        m.friendship[order.customerId]=(m.friendship[order.customerId] or 0)+affinity
        m.stats.sales=m.stats.sales+base;m.stats.tips=m.stats.tips+tip;m.stats.sold=m.stats.sold+1;m.stats.affinity=m.stats.affinity+affinity
        m.lastSale={orderId=order.id,recipeId=food.recipeId,revenue=revenue,quality=food.score,satisfaction=satisfaction,
            price=base,tip=tip,bonus=bonus,affinity=affinity,scores=food.scores}
        local p=s.participants[food.cookId];if p then p.served=(p.served or 0)+1 end
        issue(s);return true
    end
    local serving=d.ServingFactory.Create(d)
    local function release(s,p)
        if p.workId then
            local w=s.items[p.workId]
            if w then w.operator=nil;w.status="Interrupted";if w.cut then w.cut.down=false;w.cut.last=nil end;w.lastPointer=nil;w.washPointer=nil;w.ladle=false;w.dragItem=nil;w.goodUntil=0;w.arc=0 end
        end
        if p.harvest then
            local node=s.stations[p.harvest];node.operator=nil;node.farm=p.farming
            if node.farm then node.farm.down=false;node.farm.dragging=false;node.farm.strikeAt=nil;node.farm.status="Interrupted" end
        end
        p.workId=nil;p.taskId=nil;p.harvest=nil;p.farming=nil
    end
    function api.Initialize(uid,sessionId,stations,day)
        store.Initialize(sessionId)
        return store.Commit(nil,function(s)
            s.phase="Running";s.epoch=1
            s.participants[uid]={id=uid,connected=true,slots={},bag={Fish=0,Clam=0,Herb=0},served=0}
            s.metadata={ownerId=uid,period="Day",day=math.max(1,day or 1),revenue=0,affinity=0,served=0,issued=0,menu=1,registered={},
                bin={Fish=0,Clam=0,Herb=0},reserved={Fish=0,Clam=0,Herb=0},queue={},sessionOnly=false,
                coins=0,stats=stats(),friendship={},orderIds={},tableIds={"Table"},layout={},nextSerial=0}
            for key,v in pairs(stations) do
                v.id=key;v.kind=key;s.stations[key]=d.CookingStation.New(v)
                if cfg.daily[key] then s.stations[key].remaining=cfg.daily[key]*headcount(s) end
                if key=="Table" then s.metadata.layout.Table={x=v.x,z=v.z,rotation=0} end
            end
            return true
        end)
    end
    function api.Read() return store.Read() end
    function api.SetBalance(balance)
        if not rules.Integer(balance) or balance<0 then return false,"INVALID_BALANCE" end
        return store.Commit(nil,function(s) s.metadata.coins=balance;return true end)
    end
    local function reachable(pid,key)
        return d.WorldAdapter.CanReach(pid,key,2.8)
    end
    local function award(s,p,key)
        local node=s.stations[key]
        if node.remaining<=0 or count(p.bag)>=cfg.bagCapacity then return false end
        node.remaining=node.remaining-1;p.bag[key]=p.bag[key]+1
        p.acquisitions=p.acquisitions or {}
        local acquired={id=id("harvest"),ingredient=key,quantity=1,sessionId=s.sessionId,epoch=s.epoch}
        p.acquisitions[#p.acquisitions+1]=acquired;s.metadata.lastHarvest=acquired
        return true
    end
    local function resetFarm(p)
        p.farming={elapsed=0,aimX=.4,aimY=.5,fishX=.4,fishY=.5,sand=0,sweeps=0,dragging=false,status="Started",leaves={false,false,false,false}}
    end
    local function fishPosition(f)
        f.fishes={}
        for i=1,cfg.fishCount do
            local t=f.elapsed*cfg.fishSpeed+i*1.9
            f.fishes[i]={x=.38+.25*math.sin(t),y=.5+.3*math.cos(t*.77)}
        end
        f.fishX=f.fishes[1].x;f.fishY=f.fishes[1].y
    end
    local function farmPointer(s,p,c)
        local f=p.farming
        if not f or c.taskId~=p.taskId then return false,"STALE_WORK" end
        if not reachable(p.id,p.harvest) then release(s,p);return true end
        local x,y=c.x,c.y
        if type(x)~="number" or type(y)~="number" or x~=x or y~=y
            or x<-.2 or x>1.2 or y<-.2 or y>1.2 then return false,"BAD_POINTER" end
        if c.edge~="Press" and c.edge~="Drag" and c.edge~="Release" then return false,"BAD_POINTER" end
        if p.harvest=="Fish" then
            if x>=0 and x<=.75 and y>=0 and y<=1 and not f.strikeAt then f.aimX=x;f.aimY=y end
            return true
        end
        f.status="Progress"
        if p.harvest=="Herb" then
            if c.edge=="Press" then
                f.leaf=nil;f.dragging=false
                for i,leaf in ipairs(cfg.leaves) do
                    if (x-leaf.x)^2+(y-leaf.y)^2<.09^2 and not f.leaves[i] then
                        if not leaf.mature then f.result="어린잎은 조금 더 자라도록 두세요";return true end
                        f.leaf=i;f.dragging=true;f.leafX=x;f.leafY=y;f.moved=false;break
                    end
                end
            elseif c.edge=="Drag" and f.dragging then f.leafX=x;f.leafY=y;f.moved=true
            elseif c.edge=="Release" then
                if f.dragging and f.moved and x>.76 and y<.4 and y>.05 then
                    f.leaves[f.leaf]=true;award(s,p,"Herb");f.result="성숙한 허브 +1"
                    if f.leaves[1] and f.leaves[2] and f.leaves[3] then f.leaves={false,false,false,false} end
                end
                f.dragging=false
            end
            return true
        end
        if f.sand<1 then
            if c.edge=="Press" then
                f.down=x>=.12 and x<=.7 and y>=.22 and y<=.82
                f.lastX=x;f.lastY=y;f.travel=0;f.direction=0
            elseif c.edge=="Release" then f.down=false
            elseif f.down then
                if x<.12 or x>.7 or y<.22 or y>.82 then f.down=false;return true end
                local dx=x-f.lastX;local dir=dx>=0 and 1 or -1
                if math.abs(dx)>.015 then
                    if dir~=f.direction then f.travel=0;f.direction=dir end
                    f.travel=f.travel+math.abs(dx)
                    if f.travel>=.25 and f.completedDirection~=dir then
                        f.sweeps=f.sweeps+1;f.completedDirection=dir;f.travel=0;f.sand=math.min(1,f.sweeps/4)
                    end
                    -- Keep the anchor until movement clears the dead zone. Slow drags
                    -- accumulate real distance instead of being discarded every frame.
                    f.lastX=x;f.lastY=y
                end
            end
        elseif c.edge=="Press" then
            f.dragging=(x-.42)^2+(y-.5)^2<=.12^2;f.moved=false
            f.clamX=.42;f.clamY=.5
        elseif c.edge=="Drag" and f.dragging then
            f.clamX=x;f.clamY=y;f.moved=true
        elseif c.edge=="Release" then
            if f.dragging and f.moved and x>=.76 and x<=1 and y>=.05 and y<=.4 then
                award(s,p,"Clam")
                if s.stations.Clam.remaining<=0 or count(p.bag)>=cfg.bagCapacity then release(s,p)
                else resetFarm(p) end
            else f.dragging=false;f.clamX=.42;f.clamY=.5 end
        end
        return true
    end
    local function canPay(m,recipe)
        if recipe==F then return m.reserved.Fish+m.bin.Fish>0 and m.reserved.Herb+m.bin.Herb>0 end
        return m.reserved.Clam+m.bin.Clam>=3
    end
    local function pay(m,recipe)
        local needs=recipe==F and {Fish=1,Herb=1} or {Clam=3}
        for key,n in pairs(needs) do
            local reserved=math.min(n,m.reserved[key]);m.reserved[key]=m.reserved[key]-reserved
            m.bin[key]=m.bin[key]-(n-reserved);m.stats.used[key]=m.stats.used[key]+n
        end
    end
    local function begin(s,p,w)
        if w.operator and w.operator~=p.id then return false,"WORK_BUSY" end
        if p.taskId then return false,"PLAYER_BUSY" end
        w.operator=p.id;w.taskId=id("task");w.status="Progress";p.workId=w.id;p.taskId=w.taskId
        w.lastPointer=nil;w.goodUntil=0
        return true
    end
    local function hold(s,p,food)
        p.slots[1]=food.id;food.ownerId=p.id;food.slot=1;food.location="Held";store.Bump(food)
    end
    local function use(s,p,key,confirmed)
        local m,station=s.metadata,s.stations[key]
        if not station then return false,"TARGET_MISSING" end
        if p.taskId then return false,"PLAYER_BUSY" end
        if key=="Fish" or key=="Clam" or key=="Herb" then
            if m.period~="Day" and m.period~="Prepare" then return false,"HARVEST_DAY_ONLY" end
            if p.taskId or p.slots[1] then return false,"HANDS_BUSY" end
            if count(p.bag)>=cfg.bagCapacity then return false,"BAG_FULL" end
            if station.remaining<=0 then return false,"NODE_EMPTY" end
            if station.operator then return false,"WORK_BUSY" end
            station.operator=p.id;p.taskId=id("farm");p.harvest=key
            if station.farm then p.farming=station.farm;p.farming.status="Progress" else resetFarm(p) end
            return true
        end
        if key=="Depot" then
            if p.taskId then return false,"PLAYER_BUSY" end
            local held=p.slots[1] and s.items[p.slots[1]]
            if held then
                if station.itemId then return false,"COUNTER_FULL" end
                station.itemId=held.id;p.slots[1]=nil;held.ownerId=nil;held.slot=nil;held.location="Depot";store.Bump(held)
                return true
            end
            if station.itemId then
                local waiting=s.items[station.itemId]
                if waiting and waiting.location=="Depot" then hold(s,p,waiting);station.itemId=nil;return true end
                station.itemId=nil
            end
            for ingredient,n in pairs(p.bag) do m.bin[ingredient]=m.bin[ingredient]+n;p.bag[ingredient]=0 end
            return true
        end
        if key=="Board" then
            if m.period=="Day" then m.period="Prepare";return true end
            if m.period=="Prepare" then
                if not m.registered[F] and not m.registered[S] then return false,"NO_REGISTERED_MENU" end
                local fish=m.registered[F] and rules.Available(m.bin,F) or 0
                local soup=m.registered[S] and rules.Available(m.bin,S)*3 or 0
                local queue={}
                for i=1,cfg.customersPerPlayer*headcount(s) do
                    if ((i%2==1 and fish>0) or soup<=0) and fish>0 then queue[#queue+1]=F;fish=fish-1
                    elseif soup>0 then queue[#queue+1]=S;soup=soup-1 end
                end
                if #queue==0 then return false,"NO_MENU_INGREDIENTS" end
                m.orderIds={}
                for i,recipe in ipairs(queue) do
                    local oid=id("order");local customerId="penguin"..(((i-1)%3)+1)
                    local o=d.Order.New({id=oid,tableId="Queue",recipeId=recipe,deadline=1000000000,preferred=cfg.preferences[(i-1)%3+1]==recipe})
                    o.state="Queued";o.customerState="Queued";o.customerId=customerId;o.kitchenStatus="Waiting";o.customerTime=0
                    s.orders[oid]=o;m.orderIds[#m.orderIds+1]=oid
                end
                m.queue=queue;m.period="Business";m.issued=0;m.servedToday=0;issue(s);return true
            end
            if m.period=="Business" then
                for _,o in pairs(s.orders) do if o.customerState~="Exited" then return false,"CUSTOMERS_REMAIN" end end
                for _,other in pairs(s.participants) do release(s,other) end
                -- Closing never destroys paid ingredients or a work in progress.
                m.summary=d.FrameworkSupport.Copy(m.stats);m.summary.day=m.day
                m.orderId=nil;m.period="Closed";return true
            end
            if m.period=="Closed" then
                m.day=m.day+1;m.period="Day";m.queue={};m.issued=0;m.orderIds={};m.stats=stats();s.orders={};for _,participant in pairs(s.participants) do participant.acquisitions={} end
                for itemId,item in pairs(s.items) do if item.location=="Consumed" or item.location=="Discarded" then s.items[itemId]=nil end end
                s.epoch=s.epoch+1
                for k,n in pairs(cfg.daily) do s.stations[k].remaining=n*headcount(s);s.stations[k].farm=nil end
                return true
            end
        end
        if m.period~="Business" then return false,"BUSINESS_REQUIRED" end
        if p.taskId then return false,"PLAYER_BUSY" end
        if key=="Prep" or key=="Soup" then
            if p.slots[1] then return false,"HANDS_BUSY" end
            local food=station.itemId and s.items[station.itemId]
            if food then
                if confirmed then return false,"WORK_EXISTS" end
                if food.stage=="Prepared" then hold(s,p,food);station.itemId=nil;return true end
                if food.stage=="SoupReady" then return false,"USE_PLATE_ACTION" end
                return begin(s,p,food)
            end
            local recipe=key=="Prep" and F or S
            if not confirmed then return false,"SELECT_MATERIALS" end
            if not m.registered[recipe] then return false,"MENU_DISABLED" end
            if not canPay(m,recipe) then return false,"MATERIALS_MISSING" end
            local linked={}
            for _,oid in ipairs(m.orderIds) do local o=s.orders[oid]
                if o.recipeId==recipe and not o.workId and o.state~="Served" then linked[#linked+1]=oid end
                if #linked>=cfg.recipes[recipe].yield then break end
            end
            if #linked==0 then return false,"NO_UNASSIGNED_ORDER" end
            pay(m,recipe)
            food=d.FoodItem.New({id=id("work"),recipeId=recipe,location=key,stage=key=="Prep" and "Cut" or "Wash",
                cookId=p.id,cut=rules.NewCut(),elapsed=0,good=0,scores={},dirt={0,0,0,0,0,0},amounts={0,0,0},liquid=3,orderIds=linked})
            for _,oid in ipairs(linked) do s.orders[oid].workId=food.id;s.orders[oid].kitchenStatus="Cooking" end
            s.items[food.id]=food;station.itemId=food.id
            return begin(s,p,food)
        end
        if key=="Grill" then
            local food=station.itemId and s.items[station.itemId]
            if not food then
                food=p.slots[1] and s.items[p.slots[1]]
                if not food or food.stage~="Prepared" then return false,"PREPARED_FISH_REQUIRED" end
                food.stage="Grill";food.location="Grill";food.ownerId=nil;food.slot=nil;p.slots[1]=nil
                food.heat={0,0};food.face=1;food.heating=true;station.itemId=food.id
                return true
            end
            if p.slots[1] then return false,"HANDS_BUSY" end
            if food.stage=="Plating" and not (food.placed.fish and food.placed.herb) then return begin(s,p,food) end
            return false,"USE_PLATE_ACTION"
        end
        return false,"USE_ANOTHER_ACTION"
    end
    function api.Command(pid,c)
        local snapshot=store.Read()
        if not snapshot or snapshot.metadata.ownerId~=pid then return false,"OWNER_ONLY_SOLO_BUILD" end
        if type(c)~="table" or type(c.commandId)~="number" or c.commandId%1~=0 or c.commandId<1
            or c.commandId>1000000 or c.sessionId~=snapshot.sessionId or c.epoch~=snapshot.epoch then return false,"STALE_COMMAND" end
        local cached,why=d.CommandLedger.Lookup(c,pid)
        if cached~=nil then return cached and cached.ok or false,why or (cached and cached.reason) end
        local ok,reason
        if c.action=="Cancel" then
            ok,reason=store.Commit(nil,function(s) release(s,s.participants[pid]);return true end)
        elseif c.action=="Transfer" or c.action=="FinishStage" or c.action=="Discard" or c.action=="PlaceTable" then
            ok,reason=store.Commit(nil,function(s)
                local m,p=s.metadata,s.participants[pid]
                if c.action=="Transfer" then
                    if p.taskId or not reachable(pid,"Depot") then return false,"OUT_OF_RANGE" end
                    if not cfg.items[c.item] or not rules.Integer(c.quantity) or c.quantity<1 then return false,"BAD_QUANTITY" end
                    local from,to
                    if c.direction=="Deposit" then from,to=p.bag,m.bin
                    elseif c.direction=="Withdraw" then from,to=m.bin,p.bag
                    else return false,"BAD_DIRECTION" end
                    if from[c.item]<c.quantity then return false,"MATERIALS_MISSING" end
                    if to==p.bag and count(p.bag)+c.quantity>cfg.bagCapacity then return false,"BAG_FULL" end
                    from[c.item]=from[c.item]-c.quantity;to[c.item]=to[c.item]+c.quantity;return true
                elseif c.action=="PlaceTable" then
                    if m.period~="Closed" or p.taskId then return false,"CLOSED_REQUIRED" end
                    if not rules.Finite(c.x) or not rules.Finite(c.z) or not rules.Integer(c.rotation) or c.rotation%90~=0 then return false,"BAD_PLACEMENT" end
                    -- Camp land rectangle, coastal boundary, and a central north/south service lane.
                    if c.x< -10 or c.x>5 or c.z< -9 or c.z>5 or math.abs(c.x)<1.7 then return false,"BLOCKED_PLACEMENT" end
                    for key,st in pairs(s.stations) do
                        if key~=c.tableId and (st.x-c.x)^2+(st.z-c.z)^2<3.2^2 then return false,"BLOCKED_PLACEMENT" end
                    end
                    for _,blocker in ipairs(cfg.placementBlockers) do if (blocker.x-c.x)^2+(blocker.z-c.z)^2<blocker.radius^2 then return false,"BLOCKED_PLACEMENT" end end
                    local key=c.tableId
                    if key then
                        if not m.layout[key] then return false,"UNKNOWN_TABLE" end
                    else
                        if #m.tableIds>=cfg.maxTables then return false,"TABLE_LIMIT" end
                        if m.coins<cfg.tableCost then return false,"NOT_ENOUGH_COINS" end
                        key="Table"..(#m.tableIds+1);m.coins=m.coins-cfg.tableCost;m.tableIds[#m.tableIds+1]=key
                    end
                    local original=s.stations.Table
                    m.layout[key]={x=c.x,z=c.z,rotation=c.rotation%360}
                    s.stations[key]=d.CookingStation.New({id=key,kind="Table",x=c.x,y=original.y,z=c.z,range=3.8})
                    return true
                end
                local w=c.workId and s.items[c.workId]
                if not w or not reachable(pid,w.location) or w.location=="Consumed" or w.location=="Discarded" then return false,"STALE_WORK" end
                if c.action=="Discard" then
                    if w.operator and w.operator~=pid then return false,"WORK_BUSY" end
                    for _,oid in ipairs(w.orderIds or {}) do
                        local o=s.orders[oid]
                        if o and not o.rewarded then
                            o.workId=nil;o.kitchenStatus="Waiting"
                            if not canPay(m,w.recipeId) then
                                o.state="Cancelled";o.kitchenStatus="Cancelled";o.customerState=o.tableId=="Queue" and "Exited" or "Leaving";o.customerTime=0
                            end
                        end
                    end
                    if p.workId==w.id then release(s,p) end
                    w.location="Discarded";w.status="Discarded";w.heating=false
                    for _,st in pairs(s.stations) do if st.itemId==w.id then st.itemId=nil end end
                    return true
                end
                if p.workId~=w.id or p.taskId~=c.taskId then return false,"STALE_WORK" end
                if w.stage=="Wash" then
                    w.scores.wash=rules.WashScore(w);w.washPointer=nil;w.stage="Soup";w.elapsed=0;w.good=0
                elseif w.stage=="Portion" then
                    if w.liquid>.001 then return false,"PORTION_REMAINS" end
                    w.scores.portion=rules.DistributionScore(w.amounts);w.score=rules.Quality(S,w.scores)
                    w.stage="SoupReady";w.portions=3;release(s,p);w.status="Completed";m.stats.completed=m.stats.completed+3
                    for _,oid in ipairs(w.orderIds) do if s.orders[oid] then s.orders[oid].kitchenStatus="Ready" end end
                else return false,"WRONG_STAGE" end
                return true
            end)
        elseif c.action=="RegisterMenu" then
            ok,reason=store.Commit(nil,function(s)
                local m,p=s.metadata,s.participants[pid]
                if not reachable(pid,"Board") then return false,"OUT_OF_RANGE" end
                if p.taskId then return false,"PLAYER_BUSY" end
                if m.period~="Day" and m.period~="Prepare" then return false,"MENU_LOCKED" end
                local mix=c.ingredients
                if type(mix)~="table" then return false,"UNKNOWN_RECIPE" end
                for key,n in pairs(mix) do
                    if (key~="Fish" and key~="Herb" and key~="Clam") or type(n)~="number" or n%1~=0 or n<0 or n>3 then
                        return false,"UNKNOWN_RECIPE"
                    end
                end
                local fish,herb,clam=mix.Fish or 0,mix.Herb or 0,mix.Clam or 0
                local recipe
                if fish==1 and herb==1 and clam==0 then recipe=F
                elseif fish==0 and herb==0 and clam==3 then recipe=S end
                if not recipe then return false,"UNKNOWN_RECIPE" end
                m.registered[recipe]=true;m.period="Prepare"
                return true
            end)
        elseif c.action=="FinishCooking" or c.action=="Plate" then
            ok,reason=store.Commit(nil,function(s)
                local p,m=s.participants[pid],s.metadata
                if m.period~="Business" then return false,"BUSINESS_REQUIRED" end
                if c.target~="Grill" and c.target~="Soup" then return false,"TARGET_MISSING" end
                if not reachable(pid,c.target) then return false,"OUT_OF_RANGE" end
                if p.taskId then return false,"PLAYER_BUSY" end
                if p.slots[1] then return false,"HANDS_BUSY" end
                local station=s.stations[c.target];local w=station.itemId and s.items[station.itemId]
                if not w or w.id~=c.workId then return false,"STALE_WORK" end
                if c.action=="FinishCooking" then
                    if c.target~="Grill" or w.stage~="Grill" then return false,"WRONG_STAGE" end
                    w.scores.cut=w.prepScore;w.scores.grill=(rules.HeatScore(w.heat[1])+rules.HeatScore(w.heat[2]))/2
                    w.score=rules.Quality(F,w.scores)
                    w.stage="Plating";w.heating=false;w.placed={};return begin(s,p,w)
                end
                if w.stage=="Plating" then
                    if not w.placed.fish or not w.placed.herb then return false,"PLATING_REQUIRED" end
                    w.quality="Ready";w.stage="Ready";w.status="Completed";hold(s,p,w);station.itemId=nil
                elseif w.stage=="SoupReady" then
                    local bowl=d.FoodItem.New({id=id("bowl"),recipeId=S,quality="Ready",score=w.score,cookId=w.cookId,scores=w.scores,orderIds=w.orderIds,batchId=w.id})
                    s.items[bowl.id]=bowl;hold(s,p,bowl);w.portions=w.portions-1
                    if w.portions==0 then w.location="Consumed";station.itemId=nil end
                else return false,"WRONG_STAGE" end
                return true
            end)
        elseif c.action=="FarmPointer" or c.action=="Spear" then
            ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid];local f=p.farming
                if not f or c.taskId~=p.taskId then return false,"STALE_WORK" end
                if not reachable(pid,p.harvest) then release(s,p);return true end
                if c.action=="FarmPointer" then return farmPointer(s,p,c) end
                if p.harvest~="Fish" then return false,"NOT_FISHING" end
                if f.strikeAt or now<(f.cooldownUntil or 0) then return false,"SPEAR_COOLDOWN" end
                f.strikeAt=now+cfg.spearDelay;f.strikeX=f.aimX;f.strikeY=f.aimY;f.result="준비"
                return true
            end)
        elseif c.action=="Pointer" then
            ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid];local w=p.workId and s.items[p.workId]
                if not w or c.workId~=w.id or c.taskId~=p.taskId then
                    local finished=s.items[c.workId]
                    if c.edge=="Release" and finished and finished.stage=="Prepared" and finished.taskId==c.taskId
                        and finished.cookId==pid then return true end
                    return false,"STALE_WORK"
                end
                if not reachable(pid,w.location) then release(s,p);return true end
                local x,y=c.x,c.y
                if type(x)~="number" or type(y)~="number" or x~=x or y~=y or math.abs(x)>2 or math.abs(y)>2 then return false,"BAD_POINTER" end
                if w.stage=="Cut" then
                    if rules.Cut(w.cut,x,y,c.edge=="Press",c.edge=="Release") then
                        w.prepScore=rules.CutScore(w.cut);w.scores.cut=w.prepScore;w.stage="Prepared";w.prepared=true;release(s,p)
                    end
                elseif w.stage=="Wash" then rules.Wash(w,x,y,c.edge)
                elseif w.stage=="Soup" then rules.Stir(w,x,y,c.edge,now)
                elseif w.stage=="Portion" then
                    if c.edge=="Press" then w.ladle=(x-.18)^2+(y-.7)^2<.12^2
                    elseif c.edge=="Release" then
                        if w.ladle and w.liquid>0 then
                            for i=1,3 do if (x-(.4+(i-1)*.22))^2+(y-.3)^2<.1^2 then
                                local amount=math.min(.25,w.liquid);w.amounts[i]=w.amounts[i]+amount;w.liquid=w.liquid-amount;break end end
                        end
                        w.ladle=false
                    end
                elseif w.stage=="Plating" then
                    if c.edge=="Press" then
                        w.dragItem=(x-.2)^2+(y-.55)^2<.13^2 and "fish" or ((x-.78)^2+(y-.78)^2<.1^2 and "herb" or nil)
                    elseif c.edge=="Release" then
                        if w.dragItem and (x-.65)^2+(y-.4)^2<.17^2 then w.placed[w.dragItem]=true end
                        w.dragItem=nil
                        if w.placed.fish and w.placed.herb then
                            s.metadata.stats.completed=s.metadata.stats.completed+1
                            for _,oid in ipairs(w.orderIds) do if s.orders[oid] then s.orders[oid].kitchenStatus="Ready" end end
                            release(s,p);w.status="Completed"
                        end
                    end
                end
                return true
            end)
        elseif c.action=="Use" and type(c.target)=="string" and c.target:match("^Table") then
            local p=snapshot.participants[pid];local food=p.slots[1] and snapshot.items[p.slots[1]];local o=activeOrder(snapshot,c.target)
            if food and o then ok,reason=serving.Serve(pid,food.id,o.id,food.version,o.version) else ok,reason=false,"MATCHING_PLATE_REQUIRED" end
        elseif c.action=="Use" or c.action=="StartCooking" or c.action=="Alternate" then
            if not snapshot.stations[c.target] or not reachable(pid,c.target) then ok,reason=false,"OUT_OF_RANGE"
            else ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid]
                if c.action=="Use" then return use(s,p,c.target,false) end
                if c.action=="StartCooking" then
                    if c.target~="Prep" and c.target~="Soup" then return false,"TARGET_MISSING" end
                    return use(s,p,c.target,true)
                end
                if c.target=="Board" and (s.metadata.period=="Day" or s.metadata.period=="Prepare") then
                    return false,"REGISTER_COMBINATION"
                end
                if c.target=="Grill" then
                    local w=s.stations.Grill.itemId and s.items[s.stations.Grill.itemId]
                    if not w then return false,"GRILL_EMPTY" end
                    if w.stage~="Grill" then return false,"WRONG_STAGE" end
                    -- A delayed drag must not flip a replacement fish or undo an accepted flip.
                    if c.workId~=nil and c.workId~=w.id then return false,"STALE_WORK" end
                    if c.expectedFace~=nil and c.expectedFace~=w.face then return false,"STALE_WORK" end
                    if p.taskId then return false,"PLAYER_BUSY" end
                    if p.slots[1] then return false,"HANDS_BUSY" end
                    w.face=3-w.face
                    return true
                end
                return false,"NO_ALTERNATE"
            end) end
        else ok,reason=false,"UNKNOWN_ACTION" end
        local result={ok=ok==true,reason=type(reason)=="string" and reason or nil}
        d.CommandLedger.Record(c,pid,result)
        return result.ok,result.reason
    end
    function api.Tick(dt)
        now=now+dt
        return store.Commit(nil,function(s)
            s.stageTime=now;s.metadata.nextSerial=serial
            if s.metadata.period=="Business" then
                for _,o in pairs(s.orders) do
                    o.customerTime=(o.customerTime or 0)+dt
                    local transition={Entering={cfg.entrySeconds,"Walking"},Walking={cfg.walkSeconds,"Seated"},Seated={.5,"Ordering"},
                        Ordering={.5,"Waiting"},Eating={cfg.eatSeconds,"Paying"},Paying={1,"Leaving"},Leaving={cfg.exitSeconds,"Exited"}}
                    local nextState=transition[o.customerState]
                    if nextState and o.customerTime>=nextState[1] then
                        o.customerState=nextState[2];o.customerTime=0
                        if o.customerState=="Waiting" then o.state="Active" end
                    end
                end
                issue(s)
            end
            for pid,p in pairs(s.participants) do
                if p.harvest then
                    local node=s.stations[p.harvest]
                    if not reachable(pid,p.harvest) then release(s,p)
                    elseif p.harvest=="Fish" then
                        local f=p.farming;f.elapsed=f.elapsed+dt;fishPosition(f)
                        if f.strikeAt and now>=f.strikeAt then
                            local hit=false
                            for _,fish in ipairs(f.fishes) do if (fish.x-f.strikeX)^2+(fish.y-f.strikeY)^2<=cfg.fishRadius^2 then hit=true;break end end
                            f.strikeAt=nil;f.cooldownUntil=now+cfg.spearCooldown;f.revealUntil=hit and now+.8 or nil
                            f.result=hit and "적중! 생선 +1" or "빗나감 · 물고기가 흩어졌어요"
                            if hit then award(s,p,"Fish") end
                            if node.remaining<=0 or count(p.bag)>=cfg.bagCapacity then release(s,p) end
                        end
                    end
                end
                if p.workId then
                    local w=s.items[p.workId]
                    if not reachable(pid,w.location) then release(s,p)
                    elseif w.stage=="Soup" then
                        w.elapsed=math.min(cfg.stirSeconds,w.elapsed+dt)
                        if w.elapsed>=cfg.stirSeconds then
                            w.scores.stir=rules.StirScore(w.good);w.stage="Portion";w.lastPointer=nil
                        end
                    end
                end
            end
            for _,w in pairs(s.items) do
                if w.stage=="Grill" and w.heating then w.heat[w.face]=math.min(110,w.heat[w.face]+dt*cfg.heatRate) end
            end
            return true
        end)
    end
    function api.Export()
        local s=store.Read();s.metadata.nextSerial=serial;s.metadata.coins=nil
        return {schemaVersion=2,ownerId=s.metadata.ownerId,state=s,serial=serial,now=now}
    end
    function api.Restore(record,uid)
        if type(record)~="table" or record.schemaVersion~=2 or record.ownerId~=uid or type(record.state)~="table" then return false,"INVALID_SAVE" end
        local saved=record.state;local m=saved.metadata;local p=saved.participants and saved.participants[uid]
        if not m or m.ownerId~=uid or not p or not rules.Integer(m.day) or m.day<1 then return false,"INVALID_SAVE" end
        for _,bag in ipairs({p.bag,m.bin,m.reserved}) do
            if type(bag)~="table" then return false,"INVALID_SAVE" end
            for key in pairs(cfg.items) do if not rules.Integer(bag[key]) then return false,"INVALID_SAVE" end end
        end
        if not rules.Integer(record.serial) or not rules.Finite(record.now) then return false,"INVALID_SAVE" end
        local ok,why=store.Commit(nil,function(s)
            -- Legacy v2 records may still carry coins; the current ledger copy always wins.
            local currentId,balance=s.sessionId,s.metadata and s.metadata.coins or 0
            for key,value in pairs(saved) do if key~="sessionId" and key~="revision" then s[key]=d.FrameworkSupport.Copy(value) end end
            s.sessionId=currentId;s.epoch=(saved.epoch or 0)+1;s.metadata.coins=balance
            for _,w in pairs(s.items) do
                if w.cut and w.cut.coverage then local normalized={};for bin,n in pairs(w.cut.coverage) do normalized[string.format("%d",tonumber(bin))]=n end;w.cut.coverage=normalized end
            end
            for _,participant in pairs(s.participants) do
                release(s,participant);participant.connected=true
                if participant.slots["1"] then participant.slots[1]=participant.slots["1"];participant.slots["1"]=nil end
            end
            for key,st in pairs(s.stations) do
                if st.farm and st.farm.leaves then local normalized={};for i=1,4 do normalized[i]=st.farm.leaves[i] or st.farm.leaves[tostring(i)] or false end;st.farm.leaves=normalized end
                -- Saves made under an older, larger daily quota keep only what the current quota allows.
                if cfg.daily[key] and rules.Finite(st.remaining) then st.remaining=math.min(st.remaining,cfg.daily[key]*headcount(s)) end
            end
            return true
        end)
        if ok then now=record.now;serial=record.serial end
        return ok,why
    end
    function api.Disconnect(pid)
        return store.Commit(nil,function(s) local p=s.participants[pid];if p then release(s,p);p.connected=false end;return true end)
    end
    return api
end
