local function w_S(w,c) local i=1; while true do local n,v=debug.getupvalue(w.server.OnUpdate,i); if not n then return end; if n=="rooms" then for _,r in pairs(v) do return r.S end end; i=i+1 end end
local function harness(f, fn) local rep={cases={},passed=0,failed=0}
  local function test(n, body) local ok, why = xpcall(body, function(e) return tostring(e):gsub('^%[string .-%]:','L').." "..debug.traceback():gsub("%[string .-%]",""):sub(1,260):gsub("\n"," ") end); rep.cases[#rep.cases+1]={name=n,passed=ok,reason=tostring(why)}; if ok then rep.passed=rep.passed+1 else rep.failed=rep.failed+1 end end
  fn(test); return rep end
-- into a new single camp, past the intro
local function start(w,c,gm) c.A.enter(gm or "single","new",nil,true); assert(w.until_(function() return c.S()~=nil end,10),"no camp"); w.step(.5); if c.V.intro then c.V.intro=nil end; w.step(.3); end
local function quiet(w,c) return w.until_(function() return not c.cat.path and not c.V.lock and not c.V.panel end,30) end
local function noerr(w) local e=w.errors(); assert(#e==0,#e.." errors: "..table.concat(e," || ",1,math.min(4,#e))) end
local function send(w,c,a,fl) local r; c.A.send(a,fl or {},function(x) r=x end); w.until_(function() return r~=nil end,5); return r or {} end
local function spot(c,node) for _,s in ipairs(c.A.spots()) do if s.node==node and c.A.spotOn(s) then return s end end end
local function gather(w,c,node,q) local s=assert(spot(c,node),"no spot "..node); c.A.useSpot(s); assert(w.until_(function() return c.V.panel~=nil end,15),"no panel "..node.." "..tostring(c.toast())); assert(w.play(c,q or 80),"panel stays"); assert(quiet(w,c),"not quiet"); w.step(.3) end
local function cookSpot(c) for _,s in ipairs(c.A.spots()) do if s.sheet=="cook" then return s end end end
-- the guide by the player's own touches; stop(n): called before each step, true ends it
local function guide(w,c,stop)
  local function S() return c.S() end
  local function st(n) assert(S().tut==n-1,"expected step "..n.." is "..(S().tut+1)); return stop and stop(n) end
  if st(1) then return end; gather(w,c,"clam",5)
  if st(2) then return end; assert(c.press("영업 시작"),"no open button"); w.step(1)
  if st(3) then return end; assert(w.until_(function() local g=S().guests[1]; return g and g.state=="sit" end,30),"no guest")
  c.A.useSpot(cookSpot(c)); assert(w.until_(function() return c.V.sheet end,15),"no cook sheet"); assert(c.press("조리",1) or c.press("조리",2)); assert(w.until_(function() return c.V.panel end,5),"no cooking"); assert(w.play(c,50)); quiet(w,c); w.step(.3)
  if st(4) then return end; c.A.serveGuest(S().guests[1]); assert(w.until_(function() return S().did.serve end,30),"not served"); quiet(w,c)
  if st(5) then return end; assert(w.until_(function() return S().tables[1].dirty end,20),"not dirty"); c.A.cleanTable(1); assert(w.until_(function() return S().did.clean end,20)); quiet(w,c)
  if st(6) then return end; assert(c.press("영업 마감"),"no close"); assert(w.until_(function() return S().settle and c.V.sheet end,20),"no settle"); w.step(.2); assert(c.press("다음 날")); w.step(1)
  if c.V.gm=="multi" then if st(7) then return end else
  if st(7) then return end; c.A.shopSheet(); w.step(.2); assert(c.press("사기 25",1)); w.step(.6); assert(c.press("사기 25",1),"second tool"); w.step(.6); c.A.closeSheet(); w.step(.2)
  if st(8) then return end; gather(w,c,"wood",5); gather(w,c,"stone",5)
  if st(9) then return end; c.A.shopSheet(); w.step(.2); assert(c.press("고치") or c.press("수리"),"no fix button: "..table.concat(c.texts,"|")); assert(w.until_(function() return c.V.panel end,5)); assert(w.play(c,90)); quiet(w,c); w.step(.5)
  if st(10) then return end end
  c.A.closeSheet(); c.A.putStart("table"); w.step(1); assert(c.V.place and c.V.place.ok,"table not placeable: "..tostring(c.V.place and c.V.place.why)); c.A.putDone(); w.step(1); assert(not c.A.guideOn(),"guide on"); c.V.place=nil end
