-- Server-owned solo day loop built on the existing cooking value objects and atomic ServingService.
-- Session economy only: this module never writes persisted restaurant/player profiles.
---@class CRCampingSession: MetaTables
---@type CRCampingSession: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRCampingSession" end
function this.Create(d)
    local store,rules=d.StateStore,d.CRCookingRules
    local api={}
    local now,serial=0,0
    local F,S="HerbGrilledFish","ClamSoup"
    local function id(prefix) serial=serial+1;return prefix..serial end
    local function count(b) return (b.Fish or 0)+(b.Clam or 0)+(b.Herb or 0) end
    local function activeOrder(s) return s.metadata.orderId and s.orders[s.metadata.orderId] end
    local function issue(s)
        local m=s.metadata
        local recipe=m.queue[m.issued+1]
        if not recipe then m.orderId=nil;return end
        m.issued=m.issued+1
        local key=id("order")
        s.orders[key]=d.Order.New({id=key,tableId="Table",recipeId=recipe,deadline=1000000000,preferred=m.issued%2==1})
        m.orderId=key
    end
    d.GameClock={Now=function() return now end,IsActionTime=function() return true end}
    d.CompleteServiceMission=function(s,food,order)
        if s.metadata.period~="Business" then return false,"BUSINESS_CLOSED" end
        local revenue,affinity,satisfaction=rules.Reward(food.recipeId,food.score or 0,order.preferred)
        local m=s.metadata
        m.revenue=m.revenue+revenue;m.affinity=m.affinity+affinity;m.served=m.served+1
        m.lastSale={revenue=revenue,quality=food.score,satisfaction=satisfaction}
        if m.affinity>=20 and not m.decoration then m.decoration=true end
        local p=s.participants[food.cookId]
        if p then p.served=(p.served or 0)+1 end
        issue(s)
        return true
    end
    local serving=d.ServingFactory.Create(d)
    local function release(s,p)
        if p.workId then
            local w=s.items[p.workId]
            if w then w.operator=nil;if w.cut then w.cut.down=false end;w.lastPointer=nil;w.goodUntil=0 end
        end
        if p.harvest then s.stations[p.harvest].operator=nil end
        p.workId=nil;p.taskId=nil;p.harvest=nil;p.farming=nil
    end
    function api.Initialize(uid,sessionId,stations,day)
        store.Initialize(sessionId)
        return store.Commit(nil,function(s)
            s.phase="Running";s.epoch=1
            s.participants[uid]={id=uid,connected=true,slots={},bag={Fish=0,Clam=0,Herb=0},served=0}
            s.metadata={ownerId=uid,period="Day",day=math.max(1,day or 1),revenue=0,affinity=0,served=0,issued=0,menu=1,registered={},
                bin={Fish=0,Clam=0,Herb=0},reserved={Fish=0,Clam=0,Herb=0},queue={},sessionOnly=true}
            for key,v in pairs(stations) do
                v.id=key;v.kind=key;s.stations[key]=d.CookingStation.New(v)
                if key=="Fish" or key=="Clam" or key=="Herb" then s.stations[key].remaining=3 end
            end
            return true
        end)
    end
    function api.Read() return store.Read() end
    local function reachable(pid,key)
        return d.WorldAdapter.CanReach(pid,key,2.8)
    end
    local function award(s,p,key)
        local node=s.stations[key]
        if node.remaining<=0 or count(p.bag)>=12 then return false end
        node.remaining=node.remaining-1;p.bag[key]=p.bag[key]+1
        p.acquisitions=p.acquisitions or {}
        p.acquisitions[#p.acquisitions+1]={id=id("harvest"),ingredient=key,quantity=1,sessionId=s.sessionId,epoch=s.epoch}
        return true
    end
    local function resetFarm(p)
        p.farming={elapsed=0,aimX=.4,aimY=.5,fishX=.4,fishY=.5,sand=0,sweeps=0,dragging=false}
    end
    local function fishPosition(f)
        -- Swim for three seconds, rest for two. The strike resolves on the server after wind-up.
        local t=math.min(f.elapsed%5,3)
        f.fishX=.4+.22*math.sin(t*2*math.pi/3)
        f.fishY=.5+.22*math.sin(t*math.pi/3)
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
                end
                f.lastX=x;f.lastY=y
            end
        elseif c.edge=="Press" then
            f.dragging=(x-.42)^2+(y-.5)^2<=.12^2;f.moved=false
            f.clamX=.42;f.clamY=.5
        elseif c.edge=="Drag" and f.dragging then
            f.clamX=x;f.clamY=y;f.moved=true
        elseif c.edge=="Release" then
            if f.dragging and f.moved and x>=.76 and x<=1 and y>=.05 and y<=.4 then
                award(s,p,"Clam")
                if s.stations.Clam.remaining<=0 or count(p.bag)>=12 then release(s,p)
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
            m.bin[key]=m.bin[key]-(n-reserved)
        end
    end
    local function begin(s,p,w)
        if w.operator and w.operator~=p.id then return false,"WORK_BUSY" end
        if p.taskId then return false,"PLAYER_BUSY" end
        w.operator=p.id;w.taskId=id("task");p.workId=w.id;p.taskId=w.taskId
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
            if count(p.bag)>=12 then return false,"BAG_FULL" end
            if station.remaining<=0 then return false,"NODE_EMPTY" end
            if station.operator then return false,"WORK_BUSY" end
            if key=="Herb" then award(s,p,key);return true end
            station.operator=p.id;p.taskId=id("farm");p.harvest=key;resetFarm(p)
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
                local prepared,pots=0,0
                for _,w in pairs(s.items) do
                    if w.location~="Discarded" and w.location~="Consumed" then
                        if w.stage=="Cut" or w.stage=="Prepared" then prepared=prepared+1
                        elseif w.stage=="Soup" then pots=pots+1 end
                    end
                end
                local fish=m.registered[F] and (math.min(m.bin.Fish,m.bin.Herb)+prepared) or 0
                local soup=m.registered[S] and (math.floor(m.bin.Clam/3)+pots)*3 or 0
                local queue={}
                for i=1,3 do
                    local choose=(i%2==1 and fish>0) or soup<=0
                    if choose and fish>0 then queue[#queue+1]=F;fish=fish-1
                    elseif soup>0 then queue[#queue+1]=S;soup=soup-1 end
                end
                if #queue==0 then return false,"NO_MENU_INGREDIENTS" end
                local nf,ns=0,0
                for _,r in ipairs(queue) do if r==F then nf=nf+1 else ns=ns+1 end end
                m.reserved={Fish=math.max(0,nf-prepared),Herb=math.max(0,nf-prepared),Clam=math.max(0,math.ceil(ns/3)-pots)*3}
                for k,n in pairs(m.reserved) do m.bin[k]=m.bin[k]-n end
                m.queue=queue;m.period="Business";m.issued=0;m.servedToday=0;issue(s);return true
            end
            if m.period=="Business" then
                for _,other in pairs(s.participants) do
                    release(s,other)
                    local held=other.slots[1] and s.items[other.slots[1]]
                    if held and held.quality=="Ready" then other.slots={} end
                end
                for _,food in pairs(s.items) do
                    if food.quality=="Ready" or food.stage=="Grill" or food.stage=="Plating" or food.stage=="SoupReady" then food.location="Discarded";food.heating=false end
                end
                for _,key2 in ipairs({"Grill","Soup","Depot"}) do
                    local keyId=s.stations[key2].itemId
                    if keyId and s.items[keyId].location=="Discarded" then s.stations[key2].itemId=nil end
                end
                for k,n in pairs(m.reserved) do m.bin[k]=m.bin[k]+n;m.reserved[k]=0 end
                for _,o in pairs(s.orders) do if o.state=="Active" then o.state="Closed" end end
                m.orderId=nil;m.period="Closed";return true
            end
            if m.period=="Closed" then
                m.day=m.day+1;m.period="Day";m.queue={};m.issued=0
                s.epoch=s.epoch+1
                for k,n in pairs({Fish=3,Clam=3,Herb=3}) do s.stations[k].remaining=n end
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
            pay(m,recipe)
            food=d.FoodItem.New({id=id("work"),recipeId=recipe,location=key,stage=key=="Prep" and "Cut" or "Soup",
                cookId=p.id,cut=rules.NewCut(),elapsed=0,good=0})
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
                    if w.heat[1]>=100 or w.heat[2]>=100 then return false,"BURNT_DISCARD" end
                    if w.heat[1]<65 or w.heat[2]<65 then return false,"BOTH_SIDES_REQUIRED" end
                    w.score=math.floor((w.prepScore*.3+(rules.HeatScore(w.heat[1])+rules.HeatScore(w.heat[2]))*.35)+.5)
                    w.stage="Plating";w.heating=false;return true
                end
                if w.stage=="Plating" then
                    w.quality="Ready";w.stage="Ready";hold(s,p,w);station.itemId=nil
                elseif w.stage=="SoupReady" then
                    local bowl=d.FoodItem.New({id=id("bowl"),recipeId=S,quality="Ready",score=w.score,cookId=w.cookId})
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
                f.strikeAt=now+.3;f.strikeX=f.aimX;f.strikeY=f.aimY;f.result="준비"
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
                        w.prepScore=rules.CutScore(w.cut);w.stage="Prepared";w.prepared=true;release(s,p)
                    end
                elseif w.stage=="Soup" then
                    local radius=math.sqrt((x-.5)^2+(y-.5)^2)
                    local angle=rules.Angle(x-.5,y-.5)
                    if c.edge=="Release" then w.lastPointer=nil;w.goodUntil=0
                    elseif radius>.18 and radius<.43 then
                        local last=w.lastPointer
                        if last and now>last.at then
                            local speed=math.abs(rules.AngleDelta(angle,last.angle))/(now-last.at)
                            if now-last.at<=.25 and speed>=.8 and speed<=4 then w.goodUntil=now+.12 else w.goodUntil=0 end
                        end
                        w.lastPointer={angle=angle,at=now}
                    else w.lastPointer=nil;w.goodUntil=0 end
                end
                return true
            end)
        elseif c.action=="Use" and c.target=="Table" then
            local p=snapshot.participants[pid];local food=p.slots[1] and snapshot.items[p.slots[1]];local o=activeOrder(snapshot)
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
                    if w.heat[1]>=100 or w.heat[2]>=100 then w.location="Discarded";w.heating=false;s.stations.Grill.itemId=nil
                    else w.face=3-w.face end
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
            s.stageTime=now
            for pid,p in pairs(s.participants) do
                if p.harvest then
                    local node=s.stations[p.harvest]
                    if not reachable(pid,p.harvest) then release(s,p)
                    elseif p.harvest=="Fish" then
                        local f=p.farming;f.elapsed=f.elapsed+dt;fishPosition(f)
                        if f.strikeAt and now>=f.strikeAt then
                            local hit=(f.fishX-f.strikeX)^2+(f.fishY-f.strikeY)^2<=.1^2
                            f.strikeAt=nil;f.cooldownUntil=now+(hit and .6 or 1.2)
                            f.result=hit and "적중! 생선 +1" or "빗나감 · 물고기가 흩어졌어요"
                            if hit then award(s,p,"Fish") end
                            if node.remaining<=0 or count(p.bag)>=12 then release(s,p) end
                        end
                    end
                end
                if p.workId then
                    local w=s.items[p.workId]
                    if not reachable(pid,w.location) then release(s,p)
                    elseif w.stage=="Soup" then
                        local previous=w.elapsed;w.elapsed=math.min(9,w.elapsed+dt)
                        if now<=(w.goodUntil or 0) then w.good=w.good+math.max(0,w.elapsed-math.max(1,previous)) end
                        if w.elapsed>=9 then
                            w.stage="SoupReady";w.portions=3;w.score=math.floor(rules.StirScore(w.good)+.5);release(s,p)
                        end
                    end
                end
            end
            for _,w in pairs(s.items) do
                if w.stage=="Grill" and w.heating then w.heat[w.face]=math.min(110,w.heat[w.face]+dt*8) end
            end
            return true
        end)
    end
    function api.Disconnect(pid)
        return store.Commit(nil,function(s) local p=s.participants[pid];if p then release(s,p);p.connected=false end;return true end)
    end
    return api
end
