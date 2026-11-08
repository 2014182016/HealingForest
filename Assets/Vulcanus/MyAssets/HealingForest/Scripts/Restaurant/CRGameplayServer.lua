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
local keys={"Herb1","Herb2","Herb3","Fish1","Fish2","Clam1","Clam2","Clam3","Depot","Prep","Grill","Soup","Kettle","Table","Board","Fire"}
local optional={Kettle=true,Fire=true}
-- Station key -> exposed anchor name where they differ (node 1 keeps its original Inspector slot).
local anchors={Herb1="Herb",Fish1="Fish",Clam1="Clam"}
-- Scene groups found by name (user request 2026-11-06): the pieces the owner may move in the edit view. The client
-- moves the group object; the bonfire has no Inspector slot, so its group is also its anchor.
local groups={Fire="CR_Fire",Prep="CR_StationPrep",Grill="CR_StationGrill",Soup="CR_StationSoup",Kettle="CR_StationKettle",Depot="CR_StationDepot"}
local function group(key) local world=this.serviceApi.world;return groups[key] and world and world:Find(groups[key],typeof(sg.WorldObject)) or nil end
local function anchor(key) return this[anchors[key] or key] or (key=="Fire" and group(key)) or nil end
-- Carried ingredient models (user request 2026-11-08): the Scene objects below are attached to the owner's
-- Righthand mount point while that ingredient is carried (Character:AttachToMountPoint, Server) and hidden
-- otherwise. Pose values are relative to the mount Anchor [hypothesis, tuned in Test Play].
local heldNames={Fish="CR_HeldFish",Clam="CR_HeldClam",Herb="CR_HeldHerb"}
local heldPose={Fish={p={0,.05,0},r={0,90,0},s={.6,.6,.6}},Clam={p={0,.05,0},r={0,0,0},s={.8,.8,.8}},Herb={p={0,.05,0},r={0,0,0},s={.7,.7,.7}}}
local heldShown,heldWarned,heldRefs
-- The models stay active in the Scene so they can be found by name once; they are cached and hidden here.
local function heldRef(item)
    if not heldRefs then
        local world=this.serviceApi.world;if not world then return nil end
        heldRefs={}
        for key,name in pairs(heldNames) do local obj=world:Find(name,typeof(sg.WorldObject));if obj then heldRefs[key]=obj;obj:SetActive(false) end end
    end
    return item and heldRefs[item] or nil
end
local function v3(t) return sg.Vector3.New(t[1],t[2],t[3]) end
local function syncHeld(player)
    if not session or not player or not player.character then return end
    local me=session.Read().participants[owner];local carry=me and me.carry or nil
    if carry==heldShown then return end
    local world=this.serviceApi.world;if not world then return end
    local character=player.character
    if heldShown then
        local old=heldRef(heldShown)
        if old then character:DetachFromMountPoint(old);old:SetActive(false) end
        heldShown=nil
    end
    if not carry then return end
    local obj=heldRef(carry)
    if not obj or not character:GetMountPoint("Righthand") then
        if not heldWarned then heldWarned=true;this.scriptObject:Log("[CRCAMP] HELD_MODEL_UNAVAILABLE item="..carry.." object="..tostring(obj~=nil)) end
        return
    end
    obj:SetActive(true)
    local pose=heldPose[carry]
    local attached=character:AttachToMountPoint(obj,"Righthand",v3(pose.p),v3(pose.r),v3(pose.s))
    this.scriptObject:Log("[CRCAMP] HELD_MODEL item="..carry.." attached="..tostring(attached))
    if attached then heldShown=carry else obj:SetActive(false) end
end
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
        if kind=="Fish" or kind=="Clam" or kind=="Herb" then local p=ref.position;out[kind]=out[kind] or {};out[kind][#out[kind]+1]={x=p.x,y=p.y,z=p.z} end
    end
    this.scriptObject:Log(string.format("[CRCAMP] SPAWNS fish=%d clam=%d herb=%d",#(out.Fish or {}),#(out.Clam or {}),#(out.Herb or {})))
    return out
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
    local hid,hideErr=pcall(heldRef,nil);if not hid then this.scriptObject:Log("[CRCAMP] HELD_MODEL_FAILED "..tostring(hideErr)) end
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
    if ok then local held,err=pcall(syncHeld,p);if not held then this.scriptObject:Log("[CRCAMP] HELD_MODEL_FAILED "..tostring(err)) end end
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
