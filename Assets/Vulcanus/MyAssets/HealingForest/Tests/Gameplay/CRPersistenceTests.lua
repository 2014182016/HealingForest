-- Isolated fault-injection tests. Never attach this suite to a Scene.
---@class CRPersistenceTests: MetaTables
---@type CRPersistenceTests: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRPersistenceTests" end
function this.Create(_d)
    local api = {}
    function api.Run(f)
        local report = {passed=0,failed=0,cases={}}
        local function test(name, body)
            local ok, reason = pcall(body)
            report.cases[#report.cases+1]={name=name,passed=ok,reason=tostring(reason)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
        local d={}
        for _,name in ipairs({"CRDataRules","CRRestaurantState","CRPlayerState"}) do d[name]=f[name].Create(d) end
        local records=f.CRProfileRecords.Create(d)
        local actor={userId="1234567890123456789",connectionId=7}
        local keys=records.Keys(actor.userId)
        -- Persistence stub survives repository reconstruction; callbacks can be withheld or duplicated.
        local function backend()
            local b={data={},writes=0,reads=0,queue={},hold=false,failPlayer=false}
            b.gateway={}
            function b.gateway.Read(store,key,current,done)
                b.reads=b.reads+1
                local function complete()
                    if current() then
                        local value=b.data[store.."/"..key]
                        done(value and {status="Found",record=value} or {status="Missing"})
                    end
                end
                if b.hold then b.queue[#b.queue+1]=complete else complete() end
            end
            function b.gateway.CreateMissing(store,key,value,current,done)
                if not current() then return end
                if store=="p" and b.failPlayer then done({status="Unknown",reason="TEST_WRITE_LOST"});return end
                local address=store.."/"..key
                if b.data[address] then done({status="Found",record=b.data[address]});return end
                b.data[address]=value;b.writes=b.writes+1;done({status="Created",record=value})
            end
            b.updates=0
            function b.gateway.Update(store,key,value,current,done)
                if not current() then return end
                local function complete()
                    if not current() then return end
                    if b.failUpdate then done({status="Unknown",reason="TEST_WRITE_LOST"});return end
                    b.data[store.."/"..key]=value;b.updates=b.updates+1;done({status="Saved",record=value})
                end
                if b.holdUpdate then b.held=b.held or {};b.held[#b.held+1]=complete;b.pendingUpdate=complete else complete() end
            end
            function b.repo() return f.CRProfileRepository.Create({Records=records,Gateway=b.gateway,Stores={Restaurant="r",Player="p"},TimeoutSeconds=3}) end
            return b
        end
        test("int64 account key is preserved",function()
            eq(keys.Restaurant,"restaurant_1234567890123456789")
            assert(not records.IsUserId("0"));assert(not records.IsUserId("1e18"));assert(not records.IsUserId("01"))
        end)
        test("identity uses authenticated account not connection id",function()
            local a=records.Identity({userId=actor.userId,id=7});eq(a.userId,actor.userId);eq(a.connectionId,7)
            eq(records.Identity(nil),nil)
        end)
        test("first create and fresh repository read-only restore",function()
            local b=backend();local result
            b.repo().OpenOwn(actor,true,function(r)result=r end)
            eq(result.status,"Ready");eq(b.writes,2)
            b.repo().OpenOwn(actor,false,function(r)result=r end)
            eq(result.status,"Ready");eq(result.created.Restaurant,false);eq(result.created.Player,false);eq(b.writes,2)
        end)
        test("two accounts have separate restaurant and personal records",function()
            local b=backend();local a,z
            b.repo().OpenOwn(actor,true,function(r)a=r end)
            b.repo().OpenOwn({userId="987",connectionId=9},true,function(r)z=r end)
            assert(a.Restaurant.restaurantId~=z.Restaurant.restaurantId)
            assert(a.Player.personalInventory~=z.Player.personalInventory)
            eq(z.Restaurant.ownerUserId,"987");eq(b.writes,4)
        end)
        test("existing wallet and sales are restored without writes",function()
            local b=backend();b.repo().OpenOwn(actor,true,function()end)
            b.data["r/"..keys.Restaurant].salesBalance=83;b.data["p/"..keys.Player].wallet=29
            local result;b.repo().OpenOwn(actor,true,function(r)result=r end)
            eq(result.Restaurant.salesBalance,83);eq(result.Player.wallet,29);eq(b.writes,2)
        end)
        test("partial save recovers missing half without reset",function()
            local b=backend();local result;b.failPlayer=true
            b.repo().OpenOwn(actor,true,function(r)result=r end)
            eq(result.status,"Unknown");eq(b.writes,1)
            b.data["r/"..keys.Restaurant].salesBalance=17;b.failPlayer=false
            b.repo().OpenOwn(actor,true,function(r)result=r end)
            eq(result.status,"Ready");eq(result.Restaurant.salesBalance,17);eq(b.writes,2)
        end)
        for _,damage in ipairs({"owner","schema","balance"}) do
            test("reject "..damage.." without replacing stored data",function()
                local b=backend();local value=records.New("Restaurant",actor.userId)
                if damage=="owner" then value.ownerUserId="987"
                elseif damage=="schema" then value.schemaVersion=9 else value.salesBalance=-1 end
                b.data["r/"..keys.Restaurant]=value
                local result;b.repo().OpenOwn(actor,true,function(r)result=r end)
                eq(result.status,"Error");eq(b.writes,0);eq(b.data["r/"..keys.Restaurant],value)
            end)
        end
        test("read-only missing record never initializes",function()
            local b=backend();local result;b.repo().OpenOwn(actor,false,function(r)result=r end)
            eq(result.reason,"MISSING_READ_ONLY");eq(b.writes,0)
        end)
        test("pending same-account request is busy",function()
            local b=backend();b.hold=true;local repo=b.repo();local result
            repo.OpenOwn(actor,true,function()end)
            repo.OpenOwn(actor,true,function(r)result=r end)
            eq(result.status,"Busy");eq(b.reads,1)
        end)
        for _,ending in ipairs({"leave","dispose","timeout"}) do
            test(ending.." ignores late reads before any write",function()
                local b=backend();b.hold=true;local repo=b.repo();local calls=0;local result
                repo.OpenOwn(actor,true,function(r)calls=calls+1;result=r end)
                if ending=="leave" then repo.Leave(7) elseif ending=="dispose" then repo.Dispose() else repo.Tick(3) end
                b.queue[1]();eq(b.writes,0)
                if ending=="timeout" then eq(calls,1);eq(result.status,"Unknown") else eq(calls,0) end
            end)
        end
        -- Raw adapter tests reproduce the provider's lossy no-data signal.
        local function raw(options)
            options=options or {}
            local t={sets=0,gets=0,calls=0,current=true}
            local store={}
            function store:GetAsync(_key,cb)
                t.gets=t.gets+1
                if options.hold then t.callback=cb;return end
                cb(options.code or 110704,"",options.value)
                if options.duplicate then cb(options.code or 110704,"",options.value) end
            end
            function store:SetAsync(_key,payload,cb)
                t.sets=t.sets+1
                cb(options.writeCode or 1,"",options.echoFalse and "" or payload)
                if options.duplicate then cb(1,"",payload) end
            end
            local device={}
            function device.LoadData(_store,_key,cb)
                if options.deviceFalse then return false end
                cb(options.loadCode or 1,"",options.record,options.record==nil)
                if options.duplicate then cb(1,"",nil,true) end
                return true
            end
            t.gateway=f.CRProfileGateway.Create({device=device,getStore=function()return store end,encode=function()return "encoded" end})
            function t.currentFn() return t.current end
            function t.done(r)t.calls=t.calls+1;t.result=r end
            return t
        end
        for _,code in ipairs({110703,110704}) do
            test("only explicit absent code "..code.." permits initialization",function()
                local t=raw({code=code})
                t.gateway.Read("r","key",t.currentFn,t.done);eq(t.result.status,"Missing")
                t.gateway.CreateMissing("r","key",{},t.currentFn,t.done);eq(t.result.status,"Created");eq(t.sets,1)
            end)
        end
        for _,value in ipairs({"", "invalid-json", false, 0}) do
            test("existing ambiguous "..tostring(value).." is never overwritten",function()
                local t=raw({code=1,value=value})
                t.gateway.Read("r","key",t.currentFn,t.done);eq(t.result.status,"Error");eq(t.sets,0)
            end)
        end
        test("success code without value is not absence",function()
            local t=raw({code=1});t.gateway.Read("r","key",t.currentFn,t.done)
            eq(t.result.reason,"AMBIGUOUS_OR_CORRUPT_DATA");eq(t.sets,0)
        end)
        test("read failure never writes",function()
            local t=raw({loadCode=500});t.gateway.Read("r","key",t.currentFn,t.done)
            eq(t.result.reason,"LOAD_FAILED");eq(t.sets,0)
        end)
        test("device not ready is explicit error",function()
            local t=raw({deviceFalse=true});t.gateway.Read("r","key",t.currentFn,t.done);eq(t.result.reason,"DEVICE_NOT_READY")
        end)
        test("write must return actual matching payload",function()
            local t=raw({echoFalse=true});t.gateway.CreateMissing("r","key",{},t.currentFn,t.done)
            eq(t.result.status,"Unknown");eq(t.result.reason,"WRITE_NOT_CONFIRMED")
        end)
        test("duplicate callbacks create and complete once",function()
            local t=raw({duplicate=true});t.gateway.CreateMissing("r","key",{},t.currentFn,t.done)
            eq(t.sets,1);eq(t.calls,1)
        end)
        test("record appearing before create is read without overwrite",function()
            local value={ownerUserId="123"};local t=raw({code=1,record=value})
            t.gateway.CreateMissing("r","key",{},t.currentFn,t.done)
            eq(t.result.status,"Found");eq(t.result.record,value);eq(t.sets,0)
        end)
        test("cancelled precheck cannot start write",function()
            local t=raw({hold=true});t.gateway.CreateMissing("r","key",{},t.currentFn,t.done)
            t.current=false;t.callback(110704,"",nil);eq(t.sets,0);eq(t.calls,0)
        end)
        test("invalid datastore key cannot reach backend",function()
            local t=raw();t.gateway.Read("r","../bad",t.currentFn,t.done)
            eq(t.result.reason,"INVALID_KEY");eq(t.gets,0)
        end)
        -- Restaurant ledger: cr_restaurant_v1 salesBalance is the only money record (GDD V4 0.4).
        test("ledger update bumps version and fresh restore reads it",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local result
            repo.SaveRestaurant(actor.userId,{salesBalance=55,dayIndex=3,ledgerMigrated="cr_solo_v2"},function(r)result=r end)
            eq(result.status,"Saved");eq(result.record.version,2);eq(b.updates,1)
            local stored=b.data["r/"..keys.Restaurant];eq(stored.salesBalance,55);eq(stored.dayIndex,3);eq(stored.version,2)
            repo.SaveRestaurant(actor.userId,{salesBalance=60},function(r)result=r end)
            eq(result.record.version,3);eq(result.record.dayIndex,3);eq(result.record.ledgerMigrated,"cr_solo_v2")
            b.repo().OpenOwn(actor,false,function(r)result=r end)
            eq(result.Restaurant.salesBalance,60);eq(result.Restaurant.ledgerMigrated,"cr_solo_v2");eq(b.writes,2)
        end)
        test("ledger update needs a restored record and a valid balance",function()
            local b=backend();local repo=b.repo();local result
            repo.SaveRestaurant(actor.userId,{salesBalance=5},function(r)result=r end);eq(result.reason,"RESTAURANT_NOT_LOADED")
            repo.OpenOwn(actor,true,function()end)
            for _,bad in ipairs({-1,1.5,"9"}) do
                repo.SaveRestaurant(actor.userId,{salesBalance=bad},function(r)result=r end);eq(result.status,"Error")
            end
            repo.SaveRestaurant("987",{salesBalance=5},function(r)result=r end);eq(result.reason,"RESTAURANT_NOT_LOADED")
            eq(b.updates,0);eq(b.data["r/"..keys.Restaurant].salesBalance,0)
        end)
        test("unconfirmed ledger write is resent once with the same record",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local result
            b.failUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)result=r end);eq(result,nil)
            local second;repo.SaveRestaurant(actor.userId,{salesBalance=10},function(r)second=r end);eq(second.status,"Busy")
            b.failUpdate=false;repo.Tick(4.9);eq(result,nil);repo.Tick(.2)
            eq(result.status,"Saved");eq(result.attempts,2);eq(result.record.version,2);eq(result.record.salesBalance,9);eq(b.updates,1)
        end)
        test("second unconfirmed ledger write reports Unknown and keeps the version",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local result
            b.failUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)result=r end);repo.Tick(5)
            eq(result.status,"Unknown");eq(result.attempts,2);eq(b.updates,0)
            b.failUpdate=false;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)result=r end)
            eq(result.status,"Saved");eq(result.attempts,1);eq(result.record.version,2)
        end)
        test("timeout retries once, then late results are ignored",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local calls,result=0
            b.holdUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)calls=calls+1;result=r end)
            repo.Tick(3);eq(calls,0);repo.Tick(5);eq(#b.held,2);repo.Tick(3)
            eq(calls,1);eq(result.status,"Unknown");eq(result.attempts,2)
            b.held[2]();b.held[1]();eq(calls,1);eq(b.updates,0)
        end)
        test("late success of the first attempt completes the write without a resend",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local calls,result=0
            b.holdUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)calls=calls+1;result=r end)
            repo.Tick(3);b.held[1]();eq(calls,1);eq(result.status,"Saved");eq(b.updates,1)
            repo.Tick(5);eq(#b.held,1);eq(calls,1)
        end)
        test("leave ends a pending ledger write and ignores the late result",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local calls,result=0
            b.holdUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)calls=calls+1;result=r end)
            repo.Leave(7);b.pendingUpdate();repo.Tick(10);eq(b.updates,0);eq(calls,0);eq(#b.held,1)
            repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)result=r end);eq(result.reason,"RESTAURANT_NOT_LOADED")
        end)
        test("raw ledger update confirms echo without a create precheck",function()
            local t=raw();t.gateway.Update("r","key",{},t.currentFn,t.done)
            eq(t.result.status,"Saved");eq(t.sets,1);eq(t.gets,0)
            t=raw({echoFalse=true});t.gateway.Update("r","key",{},t.currentFn,t.done);eq(t.result.reason,"WRITE_NOT_CONFIRMED")
            t=raw({duplicate=true});t.gateway.Update("r","key",{},t.currentFn,t.done);eq(t.sets,1);eq(t.calls,1)
            t=raw();t.gateway.Update("r","../bad",{},t.currentFn,t.done);eq(t.result.reason,"INVALID_UPDATE");eq(t.sets,0)
        end)
        -- RPC composition tests use exported source and simulated framework boundaries, not a live backend.
        local function serverHarness()
            local h={players={},reads=0,replies={},events={}}
            local codec={values={},nextId=0}
            function codec.encode(value) codec.nextId=codec.nextId+1;local k=tostring(codec.nextId);codec.values[k]=value;return k end
            function codec.decode(value)return codec.values[value]end
            local env=setmetatable({
                __CREATOR__={new=function()return {}end},
                __EX_VARIABLE__={serverScript=function()end,clientScript=function()end,
                    string=function(v)return v end,bool=function(v)return v end},
                __SERVER_CALL__=function()end,sg={Type={int=1}},
                require=function(name)assert(name=="cjson");return codec end
            },{__index=_G})
            local chunk=assert(load(HF_RUNTIME_SOURCES.CRServerBootstrap.."\nreturn this","server","t",env))
            local server=chunk()
            for name,factory in pairs(f) do
                local reference={};function reference:GetLua()return factory end
                server[name.."Factory"]=reference
            end
            local device={}
            function device.LoadData(store,key,cb)
                h.reads=h.reads+1
                local kind=store=="cr_restaurant_v1" and "Restaurant" or "Player"
                local uid=key:match("_(%d+)$")
                local function complete()cb(1,"",records.New(kind,uid),false)end
                if h.hold then h.pending=complete else complete()end
                return true
            end
            server.StorageProvider={GetLua=function()return device end}
            server.Client={}
            local event={}
            function event:AddListener(fn)h.events.leave=fn end
            function event:RemoveListener(fn)eq(fn,h.events.leave);h.events.leave=nil end
            server.serviceApi={playerService={OnPlayerLeave=event,
                GetPlayer=function(_self,id)return h.players[id]end}}
            server.scriptObject={
                Log=function()end,
                CallOwner=function(_self,target,id,handler,request,payload)
                    eq(target,server.Client);eq(handler,"ProfileStatus")
                    h.replies[#h.replies+1]={id=id,request=request,result=codec.decode(payload)}
                end
            }
            h.server=server
            h.players[7]={id=7,userId=actor.userId}
            server.OnStart()
            return h
        end
        test("RPC rejects absent authenticated caller",function()
            local h=serverHarness();h.server.RequestOwnProfile(1);eq(h.reads,0);eq(#h.replies,0)
        end)
        test("RPC restores authenticated profile and replies only to requester",function()
            local h=serverHarness();h.server.callerPlayer=h.players[7];h.server.RequestOwnProfile(4)
            eq(h.reads,2);eq(#h.replies,1);eq(h.replies[1].id,7);eq(h.replies[1].request,4)
            eq(h.replies[1].result.status,"Ready");eq(h.replies[1].result.userId,nil)
            eq(h.server.GetOwnProfile(h.players[7]).userId,actor.userId)
            eq(h.server.GetOwnProfile({id=7,userId="987"}),nil)
        end)
        test("leaving clears restored server state",function()
            local h=serverHarness();h.server.callerPlayer=h.players[7];h.server.RequestOwnProfile(1)
            h.events.leave(h.players[7]);eq(h.server.GetOwnProfile(h.players[7]),nil)
            h.server.OnDestroy();eq(h.events.leave,nil)
        end)
        test("connection reused by another account receives no old response",function()
            local h=serverHarness();h.hold=true;h.server.callerPlayer=h.players[7];h.server.RequestOwnProfile(1)
            h.players[7]={id=7,userId="987"};h.hold=false;h.pending()
            eq(#h.replies,0);eq(h.server.GetOwnProfile(h.players[7]),nil)
        end)
        -- Personal wallet credit (GDD V4 10.3/10.4): one write per account at a time, each reward id once.
        test("wallet reward applies once per id and bumps the player version",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local result
            repo.SavePlayer(actor.userId,{{id="camp:1:reward1",amount=20}},function(r)result=r end)
            eq(result.status,"Saved");eq(result.record.wallet,20);eq(result.record.version,2);eq(b.updates,1)
            repo.SavePlayer(actor.userId,{{id="camp:1:reward1",amount=20}},function(r)result=r end)
            eq(result.status,"Saved");eq(result.record.wallet,20);eq(result.attempts,0);eq(b.updates,1)
            repo.SavePlayer(actor.userId,{{id="camp:1:reward1",amount=20},{id="camp:1:reward2",amount=15}},function(r)result=r end)
            eq(result.record.wallet,35);eq(result.record.version,3);eq(b.updates,2)
            b.repo().OpenOwn(actor,false,function(r)result=r end)
            eq(result.Player.wallet,35);eq(result.Player.appliedRewardIds["camp:1:reward2"],true);eq(b.data["r/"..keys.Restaurant].version,1)
        end)
        test("wallet reward needs a restored player and valid rewards",function()
            local b=backend();local repo=b.repo();local result
            repo.SavePlayer(actor.userId,{{id="x",amount=5}},function(r)result=r end);eq(result.reason,"PLAYER_NOT_LOADED")
            repo.OpenOwn(actor,true,function()end)
            for _,bad in ipairs({{{id="x",amount=-1}},{{id="x",amount=1.5}},{{id="",amount=1}},{{amount=1}},{5}}) do
                repo.SavePlayer(actor.userId,bad,function(r)result=r end);eq(result.status,"Error");eq(result.reason,"INVALID_REWARD")
            end
            eq(b.updates,0);eq(b.data["p/"..keys.Player].wallet,0)
        end)
        test("ledger and wallet writes share one writer per account",function()
            local b=backend();local repo=b.repo();repo.OpenOwn(actor,true,function()end);local ledger,wallet
            b.holdUpdate=true;repo.SaveRestaurant(actor.userId,{salesBalance=9},function(r)ledger=r end);eq(ledger,nil)
            repo.SavePlayer(actor.userId,{{id="w1",amount=3}},function(r)wallet=r end);eq(wallet.reason,"WRITE_IN_PROGRESS")
            b.holdUpdate=false;b.pendingUpdate();eq(ledger.status,"Saved")
            repo.SavePlayer(actor.userId,{{id="w1",amount=3}},function(r)wallet=r end);eq(wallet.status,"Saved");eq(wallet.record.wallet,3)
            eq(b.data["r/"..keys.Restaurant].salesBalance,9);eq(b.data["p/"..keys.Player].version,2)
        end)
        return report
    end
    return api
end
