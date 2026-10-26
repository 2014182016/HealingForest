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
local json,session,owner
local elapsed,pulse=0,0
local budgets={}
local keys={"Herb","Fish","Clam","Depot","Prep","Grill","Soup","Table","Board"}
local function canReach(uid,key,range)
    local ref=this[key]
    if not ref then return false,"TARGET_MISSING" end
    for _,p in ipairs(this.serviceApi.playerService:GetPlayers()) do
        if tostring(p.userId)==uid and p.character then
            local a,b=p.character.position,ref.position
            return (a.x-b.x)^2+(a.z-b.z)^2<=(range+1)^2 and math.abs(a.y-b.y)<3,"OUT_OF_RANGE"
        end
    end
    return false,"CHARACTER_NOT_READY"
end
local function initialize(player,profile)
    local d={}
    for _,name in ipairs({"FrameworkSupport","StateStore","CommandLedger","FoodItem","CookingStation","Order","CRCookingRules"}) do
        local ref=this[name.."Factory"];local f=ref and ref:GetLua()
        if not f or type(f.Create)~="function" then return false,"FACTORY_NOT_READY:"..name end
        d[name]=f.Create(d)
    end
    d.ServingFactory=this.ServingServiceFactory:GetLua()
    d.WorldAdapter={CanReach=canReach}
    local stations={}
    for _,key in ipairs(keys) do
        local ref=this[key]
        if not ref then return false,"ANCHOR_MISSING:"..key end
        local p=ref.position
        stations[key]={x=p.x,y=p.y,z=p.z,range=3.8}
    end
    owner=tostring(player.userId)
    session=this.CRCampingSessionFactory:GetLua().Create(d)
    local ok,why=session.Initialize(owner,"camp:"..owner..":"..tostring(math.floor(elapsed*1000)),stations,profile.Restaurant.dayIndex)
    this.scriptObject:Log("[CRCAMP] SESSION_READY owner="..owner.." day="..tostring(profile.Restaurant.dayIndex))
    return ok,why
end
local function reply(player,result)
    if this.Client then
        this.scriptObject:CallOwner(this.Client,player.id,"Snapshot",json.encode(session and session.Read() or {}),json.encode(result or {}))
    end
end
function this.OnStart() json=require("cjson") end
__SERVER_CALL__(this)
function this.Hello()
    local p=this.callerPlayer
    if not p or not p.character then return end
    local profile=this.Profile and this.Profile:GetLua().GetOwnProfile(p)
    if not profile then reply(p,{reason="PROFILE_LOADING"});return end
    if not session then
        local ok,why=initialize(p,profile)
        if not ok then reply(p,{reason=why});return end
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
    local ok,why=session.Command(owner,c)
    if c.action~="Pointer" and c.action~="FarmPointer" then this.scriptObject:Log("[CRCAMP] "..tostring(c.action).."/"..tostring(c.target).." "..tostring(ok).." "..tostring(why)) end
    reply(p,{ok=ok,reason=why,commandId=c.commandId})
end
function this.OnUpdate(dt)
    elapsed=elapsed+dt;pulse=pulse+dt
    if session and pulse>=.1 then session.Tick(pulse);pulse=0 end
end
function this.GetRuntimeState() return session and session.Read() end
