-- CampingRestaurant only. Authenticated server transport and existing cooking factory composition.
---@class CRGameplayServer: MetaTables
---@type CRGameplayServer: MetaTables
local this=__CREATOR__.new()
this.Client=__EX_VARIABLE__.clientScript()
this.Profile=__EX_VARIABLE__.serverScript()
this.FrameworkSupportFactory=__EX_VARIABLE__.serverScript()
this.StateStoreFactory=__EX_VARIABLE__.serverScript()
this.CommandLedgerFactory=__EX_VARIABLE__.serverScript()
this.FoodItemFactory=__EX_VARIABLE__.serverScript()
this.CookingStationFactory=__EX_VARIABLE__.serverScript()
this.OrderFactory=__EX_VARIABLE__.serverScript()
this.ServingServiceFactory=__EX_VARIABLE__.serverScript()
this.CRCookingRulesFactory=__EX_VARIABLE__.serverScript()
this.CRCampingSessionFactory=__EX_VARIABLE__.serverScript()
this.Herb=__EX_VARIABLE__.worldEntity()
this.Fish=__EX_VARIABLE__.worldEntity()
this.Clam=__EX_VARIABLE__.worldEntity()
this.Depot=__EX_VARIABLE__.worldEntity()
this.Prep=__EX_VARIABLE__.worldEntity()
this.Grill=__EX_VARIABLE__.worldEntity()
this.Soup=__EX_VARIABLE__.worldEntity()
this.Table=__EX_VARIABLE__.worldEntity()
this.Board=__EX_VARIABLE__.worldEntity()
-- Extra wild harvest nodes (GDD V4 0.6). Herb/Fish/Clam above are node 1 of each ingredient.
this.Fish2=__EX_VARIABLE__.worldEntity()
this.Clam2=__EX_VARIABLE__.worldEntity()
this.Clam3=__EX_VARIABLE__.worldEntity()
this.Herb2=__EX_VARIABLE__.worldEntity()
this.Herb3=__EX_VARIABLE__.worldEntity()
-- Tea kettle (17 5.2 herb tea). Optional: without an anchor the session has no Kettle station.
this.Kettle=__EX_VARIABLE__.worldEntity()
-- Guest wait in seconds (GDD V4 0.5 / 7.1): how long a guest waits for the order before leaving unpaid. 0 = forever.
-- Tunable in the Inspector; it replaces CRCookingRules.Config.guestWaitSeconds for the session.
this.GuestWaitSeconds=__EX_VARIABLE__.float(120)
-- Dev switch (user request 2026-11-08): with this on, the first Hello after the save loads starts the camp over at day 1
-- (same path as the in-game reset). Turn it off again afterwards or every Play starts from scratch.
this.ResetOnLoad=__EX_VARIABLE__.bool(false)
local resetOnLoadDone=false
local json,session,owner,config,campLayout
local elapsed,pulse=0,0
local alive=true
local saveStore,saveKey,loadPending,writePending,loaded,dirty,saveAt,dirtySince
-- Money ledger: cr_restaurant_v1 salesBalance is the only record of restaurant money (GDD V4 0.4).
-- cr_solo_v2 holds in-progress work only. ledger is the last confirmed restaurant balance/day.
-- ledgerWaiting: the repository owns ledger write timeouts and its single retry, so the local timeout pauses.
local ledger,ledgerPlayer,ledgerWaiting
local persistence={status="Loading"}
local saveGeneration=0
local budgets={}
-- Ingredient boxes are retired (user request 2026-11-08): every ingredient is stored at the Depot.
-- Plate (plating table, user request 2026-11-08): the Scene group CR_StationPlate is its anchor, like the bonfire.
-- Fish3 (third fish spot, 2026-11-09): anchored to the Scene object CR_Camp/CR_Fish3, found by name like the plate.
local keys={"Herb1","Herb2","Herb3","Fish1","Fish2","Fish3","Clam1","Clam2","Clam3","Depot","Prep","Grill","Soup","Kettle","Plate","Table","Board","Fire"}
local optional={Kettle=true,Fire=true,Plate=true,Fish3=true}
-- Station key -> exposed anchor name where they differ (node 1 keeps its original Inspector slot).
local anchors={Herb1="Herb",Fish1="Fish",Clam1="Clam"}
-- Scene groups found by name (user request 2026-11-06): the pieces the owner may move in the edit view. The client
-- moves the group object; the bonfire has no Inspector slot, so its group is also its anchor.
local groups={Fire="CR_Fire",Prep="CR_StationPrep",Grill="CR_StationGrill",Soup="CR_StationSoup",Kettle="CR_StationKettle",Depot="CR_StationDepot",Plate="CR_StationPlate"}
local function group(key) local world=this.serviceApi.world;return groups[key] and world and world:Find(groups[key],typeof(sg.WorldObject)) or nil end
local function anchor(key)
    if key=="Fish3" then local world=this.serviceApi.world;return world and world:Find("CR_Fish3",typeof(sg.WorldObject)) or nil end
    return this[anchors[key] or key] or ((key=="Fire" or key=="Plate") and group(key)) or nil
end
-- Carried ingredient models (CR_HeldFish/Clam/Herb/Carrot/Mushroom/Rice under CR_Camp): since 2026-11-08 the client
-- shows them at the local Character's Righthand MountPoint (CRGameplayClient fx.showCarry, MountPoint:TransformPoint),
-- like the dish models. The server-side AttachToMountPoint path never showed the model in hand in Test Play, so it
-- is gone; the server only states what is carried (participant.carry).
-- Camp layout comes from Scene markers under CR_Layout, so no world coordinate lives in Lua:
--   CR_TableHall  position = hall centre, scale x/z = hall size in metres (the table cell grid)
--   CR_TableBlock position/scale = a box no table may cover (aisle, fixed props); any number of them
--   CR_GuestEntry position = where guests walk in from
-- Fixed stations (everything but tables) also block the cell they stand in. The result goes to the
-- session (d.Layout) and to the client with every snapshot (state.layout).
local function readLayout(rules,stations)
    local out={}
    local world=this.serviceApi.world
    local root=world and world:Find("CR_Layout",typeof(sg.WorldObject))
    if not root then this.scriptObject:Log("[CRCAMP] LAYOUT_MISSING CR_Layout");return out end
    local hall,boxes,points,kitchen=nil,{},{},nil
    for _,child in ipairs(root:GetChildren()) do
        local isObject,ref=child:CastByType(typeof(sg.WorldObject))
        if isObject and ref then
            local p,s=ref.position,ref.lossyScale
            local box={x=p.x,y=p.y,z=p.z,sx=math.abs(s.x),sz=math.abs(s.z)}
            if ref.name=="CR_TableHall" then hall=box
            -- Any marker whose name starts with CR_TableBlock blocks its cells (CR_TableBlock = aisle, CR_TableBlockDecor = fixed props).
            elseif ref.name:match("^CR_TableBlock") then boxes[#boxes+1]=box
            -- CR_LayoutKitchen: box of the cooking zone. Cooking pieces go only inside it, tables and the bonfire only outside.
            elseif ref.name=="CR_LayoutKitchen" then kitchen=box
            elseif ref.name=="CR_GuestEntry" then out.entry={x=p.x,y=p.y,z=p.z} end
        end
    end
    out.grid=hall and rules.Grid(hall) or nil
    if not out.grid then this.scriptObject:Log("[CRCAMP] LAYOUT_MISSING CR_TableHall");return out end
    -- A movable piece (its Scene group exists) takes its cell through the session layout instead of blocking one.
    out.movable={}
    for key in pairs(groups) do if stations[key] and group(key) then out.movable[key]=true end end
    for key,st in pairs(stations) do if key~="Table" and not out.movable[key] then points[#points+1]=st end end
    out.blocked=rules.BlockedCells(out.grid,boxes,points)
    if kitchen then out.kitchen=rules.BlockedCells(out.grid,{kitchen},{}) end
    this.scriptObject:Log(string.format("[CRCAMP] LAYOUT grid=%dx%d cell=%s blocked=%d blocks=%d entry=%s",out.grid.cols,out.grid.rows,tostring(out.grid.cell),#out.blocked,#boxes,tostring(out.entry~=nil)))
    return out
end
-- Random spawn candidates (user request 2026-11-08): children of CR_Spawns named CR_SpawnFish/CR_SpawnClam/
-- CR_SpawnHerb, in hierarchy order. The session moves the wild nodes between them; a Scene without them leaves the
-- nodes on their anchors.
local function readSpawns()
    local out={}
    local world=this.serviceApi.world
    local root=world and world:Find("CR_Spawns",typeof(sg.WorldObject))
    if not root then this.scriptObject:Log("[CRCAMP] SPAWNS_MISSING CR_Spawns");return out end
    for _,child in ipairs(root:GetChildren()) do
        local isObject,ref=child:CastByType(typeof(sg.WorldObject))
        local kind=isObject and ref and ref.name:match("^CR_Spawn(%a+)$")
        if kind=="Fish" or kind=="Clam" or kind=="Herb" or kind=="Carrot" or kind=="Mushroom" then local p=ref.position;out[kind]=out[kind] or {};out[kind][#out[kind]+1]={x=p.x,y=p.y,z=p.z} end
    end
    this.scriptObject:Log(string.format("[CRCAMP] SPAWNS fish=%d clam=%d herb=%d carrot=%d mushroom=%d",#(out.Fish or {}),#(out.Clam or {}),#(out.Herb or {}),#(out.Carrot or {}),#(out.Mushroom or {})))
    return out
end
-- Building materials (user request 2026-11-08): children of CR_Camp/CR_Materials named CR_Mat_<Key> (Twig1, Pebble2,
-- HallStone3, Tree1, Rock2...) and the workshop site CR_Workshop become session stations at their Scene position.
-- They are added after the layout read, so they never block hall cells. A Scene without them simply has none.
local function readMaterials(rules,stations)
    local world=this.serviceApi.world;local count=0
    local root=world and world:Find("CR_Materials",typeof(sg.WorldObject))
    if root then
        for _,child in ipairs(root:GetChildren()) do
            local isObject,ref=child:CastByType(typeof(sg.WorldObject))
            local key=isObject and ref and ref.name:match("^CR_Mat_(%w+)$")
            if key and rules.MaterialKind(key) then local p=ref.position;stations[key]={x=p.x,y=p.y,z=p.z,range=3.8};count=count+1 end
        end
    end
    -- Growth slice nodes: CR_Nodes/CR_Node_<Key> (Carrot1.., Mushroom1..) are wild nodes like the herb bushes, at their
    -- Scene position; the plaza market CR_Market sells rice. Keys the rules do not know are ignored.
    local nodes=0;local nodeRoot=world and world:Find("CR_Nodes",typeof(sg.WorldObject))
    if nodeRoot then
        for _,child in ipairs(nodeRoot:GetChildren()) do
            local isObject,ref=child:CastByType(typeof(sg.WorldObject))
            local key=isObject and ref and ref.name:match("^CR_Node_(%w+)$")
            if key and rules.NodeKind(key) and not stations[key] then local p=ref.position;stations[key]={x=p.x,y=p.y,z=p.z,range=3.8};nodes=nodes+1 end
        end
    end
    local market=world and world:Find("CR_Market",typeof(sg.WorldObject))
    if market then local p=market.position;stations.Market={x=p.x,y=p.y,z=p.z,range=3.8} end
    this.scriptObject:Log(string.format("[CRCAMP] NODES extra=%d market=%s",nodes,tostring(market~=nil)))
    local shop=world and world:Find("CR_Workshop",typeof(sg.WorldObject))
    if shop then local p=shop.position;stations.Workshop={x=p.x,y=p.y,z=p.z,range=3.8} end
    -- Build sites (step 3): CR_Sites/CR_Site_<Build> marks where a facility goes; its sign shows the progress.
    local sites=0;local siteRoot=world and world:Find("CR_Sites",typeof(sg.WorldObject))
    if siteRoot then
        for _,child in ipairs(siteRoot:GetChildren()) do
            local isObject,ref=child:CastByType(typeof(sg.WorldObject))
            local name=isObject and ref and ref.name:match("^CR_Site_(%w+)$")
            if name and rules.MaterialKind("Site"..name)=="Site" then local p=ref.position;stations["Site"..name]={x=p.x,y=p.y,z=p.z,range=3.8};sites=sites+1 end
        end
    end
    this.scriptObject:Log(string.format("[CRCAMP] MATERIALS nodes=%d workshop=%s sites=%d",count,tostring(shop~=nil),sites))
end
-- Ride reward (reputation star 4, 2026-11-08): the owner's run speed is the Character's own run speed x perks.ride.
-- Character.runSpeed is readable everywhere and writable on the server (docs-confirmed); the base is read once,
-- before this script changes it. The ride model itself is client presentation (CRGameplayClient fx.showRide).
local rideBase
local function syncRide(player)
    if not session or not player or not player.character then return end
    local rep=session.Read().metadata.rep;local factor=rep and rep.perks and rep.perks.ride or 1
    local c=player.character
    if not rideBase then rideBase=c.runSpeed end
    if type(rideBase)~="number" or rideBase<=0 then return end
    local want=rideBase*factor
    if math.abs((c.runSpeed or 0)-want)>.01 then c.runSpeed=want;this.scriptObject:Log(string.format("[CRCAMP] RIDE runSpeed=%.2f base=%.2f",want,rideBase)) end
end
local function canReach(uid,key,range)
    local stored=session and session.Read().stations[key]
    local ref=not stored and anchor(key) or nil
    if not ref and not stored then return false,"TARGET_MISSING" end
    for _,p in ipairs(this.serviceApi.playerService:GetPlayers()) do
        if tostring(p.userId)==uid and p.character then
            local a=p.character.position
            local b=stored or ref.position
            return (a.x-b.x)^2+(a.z-b.z)^2<=(range+1)^2 and math.abs(a.y-b.y)<3,"OUT_OF_RANGE"
        end
    end
    return false,"CHARACTER_NOT_READY"
end
local function initialize(player,restaurant,record,wallet)
    local d={}
    for _,name in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do
        local ref=this[name.."Factory"];local f=ref and ref:GetLua()
        if not f or type(f.Create)~="function" then return false,"FACTORY_NOT_READY:"..name end
        d[name]=f.Create(d)
    end
    config=d.CRCookingRules.Config
    if type(this.GuestWaitSeconds)=="number" and this.GuestWaitSeconds>=0 then config.guestWaitSeconds=this.GuestWaitSeconds end
    d.ServingFactory=this.ServingServiceFactory:GetLua()
    d.WorldAdapter={CanReach=canReach}
    local stations={}
    for _,key in ipairs(keys) do
        local ref=anchor(key)
        if not ref and optional[key] then this.scriptObject:Log("[CRCAMP] ANCHOR_OPTIONAL_MISSING "..key)
        elseif not ref then return false,"ANCHOR_MISSING:"..key
        else local p=ref.position;stations[key]={x=p.x,y=p.y,z=p.z,range=3.8} end
    end
    owner=tostring(player.userId)
    -- A layout read failure must not stop the session: tables then keep their spots and cannot be moved.
    local read,found=pcall(readLayout,d.CRCookingRules,stations)
    if not read then this.scriptObject:Log("[CRCAMP] LAYOUT_READ_FAILED "..tostring(found)) end
    campLayout=read and found or {};d.Layout=campLayout
    local spawned,spots=pcall(readSpawns)
    if not spawned then this.scriptObject:Log("[CRCAMP] SPAWNS_READ_FAILED "..tostring(spots)) end
    d.Spawns=spawned and spots or {}
    local matOk,matErr=pcall(readMaterials,d.CRCookingRules,stations)
    if not matOk then this.scriptObject:Log("[CRCAMP] MATERIALS_READ_FAILED "..tostring(matErr)) end
    -- Fixed map (user decision 2026-11-11): with the Scene marker CR_FixedMap every station takes its place from
    -- CRCookingRules.Config.fixedMap (picture coordinates on the painted ground) instead of its island anchor; island
    -- stations the table does not list are dropped. The chair grid, the guest entry and the spawn spots come from the
    -- same table, and nothing can be moved in the edit view. Without the marker the island layout is used as before.
    local fm=config.fixedMap;local fmWorld=this.serviceApi.world
    local mark=fm and fmWorld and fmWorld:Find("CR_FixedMap",typeof(sg.WorldObject)) or nil
    if mark then
        local o=mark.position
        local function at(uv) return {x=o.x+(uv[1]-.5)*fm.width,y=o.y,z=o.z+(.5-uv[2])*fm.depth} end
        local fixed,kept={},0
        for key,uv in pairs(fm.stations) do if stations[key] then local p=at(uv);p.range=3.8;fixed[key]=p;kept=kept+1 end end
        for key in pairs(stations) do stations[key]=nil end
        for key,p in pairs(fixed) do stations[key]=p end
        for _,key in ipairs(keys) do if not stations[key] and not optional[key] then return false,"FIXED_MAP_MISSING:"..key end end
        local h=at(fm.hall)
        local grid=d.CRCookingRules.Grid({x=h.x,y=h.y,z=h.z,sx=fm.hall[3],sz=fm.hall[4]})
        campLayout={fixed={x=o.x,y=o.y,z=o.z,width=fm.width,depth=fm.depth},grid=grid,movable={},entry=at(fm.entry)}
        if grid then campLayout.blocked=d.CRCookingRules.BlockedCells(grid,{},{}) end
        d.Layout=campLayout
        local spots={}
        for kind,list in pairs(fm.spawns) do spots[kind]={};for i,uv in ipairs(list) do spots[kind][i]=at(uv) end end
        d.Spawns=spots
        this.scriptObject:Log(string.format("[CRCAMP] FIXED_MAP stations=%d grid=%s",kept,grid and (grid.cols.."x"..grid.rows) or "none"))
    end
    session=this.CRCampingSessionFactory:GetLua().Create(d)
    local ok,why=session.Initialize(owner,"camp:"..owner..":"..tostring(math.floor(elapsed*1000)),stations,restaurant.dayIndex)
    if ok and record then ok,why=session.Restore(record,owner) end
    if ok then ok,why=session.SetBalance(restaurant.salesBalance) end
    -- Personal wallet working copy (cr_player_v1 wallet); rewards earned here are credited through SaveOwnPlayer.
    if ok then ok,why=session.SetWallet(wallet or 0) end
    if ok then ledger={salesBalance=restaurant.salesBalance,dayIndex=restaurant.dayIndex} else session=nil end
    local snapshotDay=record and type(record.state)=="table" and type(record.state.metadata)=="table" and record.state.metadata.day or nil
    this.scriptObject:Log("[CRCAMP] SESSION_READY restored="..tostring(record~=nil).." ok="..tostring(ok).." balance="..tostring(restaurant.salesBalance)..
        " ledgerDay="..tostring(restaurant.dayIndex).." snapshotDay="..tostring(snapshotDay))
    return ok,why
end
local function reply(player,result)
    if this.Client then
        this.scriptObject:CallOwner(this.Client,player.id,"Snapshot",json.encode((function() local s=session and session.Read() or {};s.persistence=persistence;s.config=config;s.layout=campLayout;return s end)()),json.encode(result or {}))
    end
end
-- One save = work snapshot to cr_solo_v2, then (only after it is confirmed) the changed balance/day to
-- cr_restaurant_v1. A failure between the two can lose one debounce of sales but never pays twice.
local function requestSave(player)
    local who=player or ledgerPlayer
    if writePending or not session or not saveStore or not loaded or not ledger or not who or persistence.status=="Unknown" then return false end
    local m=session.Read().metadata;local balance,day=m.coins,m.day
    local record=session.Export();local payload=json.encode(record)
    saveGeneration=saveGeneration+1;local generation=saveGeneration
    writePending=true;dirty=false;dirtySince=nil;persistence={status="Saving",revision=record.state.revision};saveAt=elapsed
    local function settle(ok,reason)
        writePending=false
        if ok then
            persistence={status=dirty and "Unsaved" or "Saved",revision=record.state.revision}
            this.scriptObject:Log("[CRCAMP_SAVE] CONFIRMED day="..day.." balance="..ledger.salesBalance)
        else
            persistence={status="Unknown",reason=reason}
            this.scriptObject:Log("[CRCAMP_SAVE] FAILED day="..tostring(day).." balance="..tostring(balance).." reason="..tostring(reason))
        end
        if player then reply(player) end
    end
    local handled=false
    saveStore:SetAsync(saveKey,payload,function(code,message,value)
        if not alive or handled or generation~=saveGeneration then return end
        handled=true
        if code~=1 or value~=payload then settle(false,tostring(code).." "..tostring(message));return end
        -- Participation rewards earned at the closed summary go to the personal wallet last. A reward id
        -- already applied is skipped by the repository, so a resend after a lost reply cannot pay twice.
        local function flushWallet()
            local pending={}
            for _,r in ipairs(m.walletPending or {}) do if r.userId==tostring(who.userId) then pending[#pending+1]={id=r.id,amount=r.amount} end end
            if #pending==0 then settle(true);return end
            ledgerWaiting=true
            this.Profile:GetLua().SaveOwnPlayer(who,pending,function(result)
                ledgerWaiting=false
                if not alive or generation~=saveGeneration then return end
                if result.status~="Saved" then settle(false,"WALLET_"..tostring(result.reason).. " attempts="..tostring(result.attempts));return end
                local ids={};for _,r in ipairs(pending) do ids[#ids+1]=r.id end
                session.ConfirmWallet(ids,result.record.wallet)
                this.scriptObject:Log("[CRCAMP_SAVE] WALLET_CONFIRMED wallet="..tostring(result.record.wallet).." rewards="..#ids)
                -- The confirmed ids leave the snapshot on the next save.
                dirty=true;dirtySince=elapsed
                settle(true)
            end)
        end
        if balance==ledger.salesBalance and day==ledger.dayIndex then flushWallet();return end
        ledgerWaiting=true
        this.Profile:GetLua().SaveOwnRestaurant(who,{salesBalance=balance,dayIndex=day},function(result)
            ledgerWaiting=false
            if not alive or generation~=saveGeneration then return end
            if result.status~="Saved" then settle(false,"LEDGER_"..tostring(result.reason).." attempts="..tostring(result.attempts));return end
            if (result.attempts or 1)>1 then this.scriptObject:Log("[CRCAMP_SAVE] LEDGER_RETRY_OK attempts="..tostring(result.attempts)) end
            ledger={salesBalance=result.record.salesBalance,dayIndex=result.record.dayIndex}
            flushWallet()
        end)
    end)
    return true
end
-- Start over (user request 2026-11-01): a fresh day-1 session with 0 G, no tables, stock or work.
-- The ledger keeps its last confirmed value until the normal save writes the snapshot and then 0 G/day 1.
local function resetCamp(player)
    if writePending or loadPending or ledgerWaiting or not loaded or not ledger or persistence.status=="Unknown" then return false,"SAVE_BUSY" end
    local previous,oldSession,oldConfig=ledger,session,config
    local profile=this.Profile and this.Profile:GetLua().GetOwnProfile(player)
    local ok,why=initialize(player,{salesBalance=0,dayIndex=1},nil,profile and profile.Player and profile.Player.wallet or 0)
    if not ok then session,config,ledger=oldSession,oldConfig,previous;return false,why end
    ledger=previous;dirty=true;dirtySince=elapsed;persistence={status="Unsaved"}
    this.scriptObject:Log("[CRCAMP] RESET day=1 balance=0 previousDay="..tostring(previous.dayIndex).." previousBalance="..tostring(previous.salesBalance))
    requestSave(player)
    return true
end
function this.OnStart() json=require("cjson") end
__SERVER_CALL__(this)
function this.Hello()
    local p=this.callerPlayer
    if not p or not p.character then return end
    local profile=this.Profile and this.Profile:GetLua().GetOwnProfile(p)
    if not profile then reply(p,{reason="PROFILE_LOADING"});return end
    -- Dev switch: once the save is loaded, start over at day 1 (same path as the in-game reset), one time per Play.
    if session and loaded and this.ResetOnLoad==true and not resetOnLoadDone and not writePending and not loadPending then
        resetOnLoadDone=true;local rok,rwhy=resetCamp(p);this.scriptObject:Log("[CRCAMP] RESET_ON_LOAD ok="..tostring(rok).." "..tostring(rwhy))
    end
    if not session then
        if loadPending then reply(p,{reason="SAVE_LOADING"});return end
        if persistence.status=="Error" or persistence.status=="Unknown" then reply(p,{reason="SAVE_LOAD_FAILED"});return end
        local service=this.serviceApi.dataStoreService
        if not service or not this.serviceApi.room then reply(p,{reason="STORE_NOT_READY"});return end
        owner=tostring(p.userId);saveKey="owner_"..owner;saveStore=service:GetDataStore("cr_solo_v2")
        if not saveStore then reply(p,{reason="STORE_NOT_READY"});return end
        loadPending=true;saveAt=elapsed;local handled=false;local generation=saveGeneration
        saveStore:GetAsync(saveKey,function(code,message,value)
            if not alive or handled or generation~=saveGeneration then return end
            handled=true;loadPending=false
            local record
            if code==1 and type(value)=="string" then
                local parsed;parsed,record=pcall(json.decode,value)
                if not parsed or type(record)~="table" then persistence={status="Error",reason="CORRUPT_SAVE"};reply(p);return end
            elseif tonumber(code)~=110703 and tonumber(code)~=110704 then
                persistence={status="Error",reason=tostring(code).." "..tostring(message)};reply(p);return
            end
            local function start(restaurant)
                local ok,why=initialize(p,restaurant,record,profile.Player and profile.Player.wallet or 0)
                loaded=ok;ledgerPlayer=ok and p or nil
                if ok then persistence={status=record and "Restored" or "New"};dirty=not record;dirtySince=dirty and elapsed or nil
                else persistence={status="Error",reason=why} end
                reply(p,{reason=ok and nil or why})
            end
            local restaurant=profile.Restaurant
            if restaurant.ledgerMigrated~=nil then start(restaurant);return end
            -- One-time migration: older cr_solo_v2 records carried the money. Move it to the ledger once;
            -- afterwards the ledgerMigrated mark makes any leftover snapshot coins irrelevant.
            local legacy=record and type(record.state)=="table" and type(record.state.metadata)=="table" and record.state.metadata or {}
            local function count(v,min) return type(v)=="number" and v%1==0 and v>=min end
            local changes={ledgerMigrated="cr_solo_v2",
                salesBalance=count(legacy.coins,0) and legacy.coins or restaurant.salesBalance,
                dayIndex=count(legacy.day,1) and legacy.day or restaurant.dayIndex}
            loadPending=true;saveAt=elapsed
            ledgerWaiting=true
            this.Profile:GetLua().SaveOwnRestaurant(p,changes,function(result)
                ledgerWaiting=false
                if not alive or generation~=saveGeneration then return end
                loadPending=false
                if result.status~="Saved" then
                    persistence={status=result.status=="Unknown" and "Unknown" or "Error",reason="LEDGER_MIGRATION_"..tostring(result.reason)}
                    reply(p,{reason="SAVE_LOAD_FAILED"});return
                end
                this.scriptObject:Log("[CRCAMP_SAVE] LEDGER_MIGRATED balance="..result.record.salesBalance.." day="..result.record.dayIndex.." legacyCoins="..tostring(legacy.coins))
                start(result.record)
            end)
        end)
        return
    end
    if tostring(p.userId)~=owner then reply(p,{reason="OWNER_ONLY_SOLO_BUILD"});return end
    local rode,rideErr=pcall(syncRide,p);if not rode then this.scriptObject:Log("[CRCAMP] RIDE_FAILED "..tostring(rideErr)) end
    reply(p)
end
__SERVER_CALL__(this,sg.Type.string)
function this.Command(payload)
    local p=this.callerPlayer
    if not p or not session or tostring(p.userId)~=owner or type(payload)~="string" or #payload>1200 then return end
    local b=budgets[p.id] or {at=elapsed,n=0}
    if elapsed-b.at>=1 then b={at=elapsed,n=0} end
    b.n=b.n+1;budgets[p.id]=b
    if b.n>40 then return end
    local parsed,c=pcall(json.decode,payload)
    if not parsed or type(c)~="table" then return end
    if c.action=="Save" then
        local snapshot=session.Read()
        if c.sessionId~=snapshot.sessionId or c.epoch~=snapshot.epoch then return end
        requestSave(p);reply(p);return
    end
    if c.action=="Reset" then
        local snapshot=session.Read()
        if c.sessionId~=snapshot.sessionId or c.epoch~=snapshot.epoch then return end
        local ok,why=resetCamp(p)
        reply(p,{ok=ok,reason=why,commandId=c.commandId});return
    end
    local ok,why=session.Command(owner,c)
    -- Bounded evidence for real cut gestures; never invoke or synthesize input here.
    if c.action=="Pointer" and (c.edge=="Press" or c.edge=="Release") then
        local s=session.Read();local w=s.items[c.workId];local cut=w and w.cut
        if cut and (w.stage=="Cut" or w.stage=="Prepared") then
            this.scriptObject:Log("[CR_CUT] "..json.encode({edge=c.edge,x=c.x,y=c.y,ok=ok,reason=why,step=cut.step,down=cut.down,score=cut.lastScore,judged=cut.judged,stage=w.stage}))
        end
    end
    if ok then
        if not dirty then dirtySince=elapsed end;dirty=true
        if persistence.status~="Unknown" and not writePending then persistence.status="Unsaved" end
    end
    if c.action~="Pointer" and c.action~="FarmPointer" then this.scriptObject:Log("[CRCAMP] "..tostring(c.action).."/"..tostring(c.target).." "..tostring(ok).." "..tostring(why)) end
    reply(p,{ok=ok,reason=why,commandId=c.commandId})
end
function this.OnUpdate(dt)
    elapsed=elapsed+dt;pulse=pulse+dt
    if session and pulse>=.1 then session.Tick(math.min(pulse,.2));pulse=0 end
    if (loadPending or writePending) and not ledgerWaiting and elapsed-(saveAt or elapsed)>30 then
        this.scriptObject:Log("[CRCAMP_SAVE] FAILED reason=TIMEOUT load="..tostring(loadPending==true).." write="..tostring(writePending==true))
        persistence={status="Unknown",reason="TIMEOUT"};loadPending=false;writePending=false;saveGeneration=saveGeneration+1
    end
    -- Export is a StateStore copy. Play continues while one write is in flight.
    -- A fresh dirty interval starts for subsequent input and is saved after this acknowledgement.
    if session and dirty and not writePending and persistence.status~="Unknown" and elapsed-(dirtySince or elapsed)>=3 then requestSave() end
end
function this.GetRuntimeState() return session and session.Read() end

function this.OnDestroy() alive=false;saveGeneration=saveGeneration+1 end
