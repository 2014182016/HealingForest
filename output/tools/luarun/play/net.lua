local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 -- 2026-12-30: a broken connection and a camp that cannot be saved are told. w.cut / w.bad: the test's own switches
 local function world(opt) local w=newWorld(f,opt); local c=w.join(1); local T=w.server
   local so=T.scriptObject; local call=so.CallOwner; so.CallOwner=function(...) if not w.cut then call(...) end end
   local cs=c.T.scriptObject; local up=cs.CallServer; cs.CallServer=function(s,sv,fn,...) if fn=="Hello" then w.hellos=(w.hellos or 0)+1 end; if not w.cut then up(s,sv,fn,...) end end
   local ds=T.serviceApi.dataStoreService:GetDataStore(); local set=ds.SetAsync
   ds.SetAsync=function(s,k,v,cb) if w.bad and k:sub(1,2)=="c_" then w.store.queue[#w.store.queue+1]=function() cb(76001,"HTTP 403") end else set(s,k,v,cb) end end
   w.step(1); return w,c end
 local function wood(w) local S=w_S(w); S.inv.wood=S.inv.wood+5; S.rev=S.rev+1 end
 test("the connection breaks in the camp: a line, then the camp stops and says so; back again it goes on",function()
   local w,c=world(); start(w,c); w.step(2); assert(not c.sees("연결"),"told without a reason")
   w.cut=true; w.step(7.5); assert(c.sees("연결을 확인하고 있어요"),"no early line"); assert(not c.sees("끊겼어요"))
   w.step(4); assert(c.sees("서버와 연결이 끊겼어요"),"not told"); local _,_,t0=c.S(); local n,h=c.V.seq,w.hellos or 0
   c.press("상점"); for _,b in ipairs(c.V.buttons) do c.tap(b.x+b.w/2,b.y+b.h/2) end
   w.step(20); local _,_,t1=c.S(); assert(t1==t0,"the camp went on"); assert(c.V.seq==n,"something was sent"); assert(not c.V.sheet); assert((w.hellos-h)>=5,"not asked again")
   w.cut=nil; w.step(5); assert(not c.sees("끊겼어요"),"window stays"); assert(c.S(),"not in the camp"); assert(c.V.toast,"no word"); local _,_,t2=c.S(); w.step(1); local _,_,t3=c.S(); assert(t3>t2,"stands still"); noerr(w) end)
 test("in a mini-game: it waits and goes on",function()
   local w,c=world(); start(w,c); local s=assert(spot(c,"clam")); c.A.useSpot(s); assert(w.until_(function() return c.V.panel end,15)); w.step(.2)
   w.cut=true; w.step(12); assert(c.sees("서버와 연결이 끊겼어요")); w.cut=nil; w.step(4); assert(not c.sees("끊겼어요")); assert(w.play(c,80)); noerr(w) end)
 test("on the main screen and while loading",function()
   local w,c=world(); w.step(10); assert(not c.sees("연결")); w.cut=true; w.step(14); assert(c.sees("서버와 연결이 끊겼어요")); w.cut=nil; w.step(5); assert(not c.sees("끊겼어요")); assert(c.V.menu)
   local w2=newWorld(f); w2.server.Hello=function() end; local d=w2.join(1); w2.step(5); assert(d.sees("불러오는 중")); w2.step(7); assert(d.sees("서버에 연결하지 못했어요")); noerr(w); noerr(w2) end)
 test("a slow connection is no broken one; a long frame (the app comes back) neither",function()
   local w,c=world({delay=1.5}); w.step(10); start(w,c); w.step(20); assert(not c.sees("연결")); c.T.OnUpdate(300); assert(not c.sees("연결")); noerr(w) end)
 test("a request without an answer says so",function()
   local w,c=world(); start(w,c); local T=w.server; local cmd=T.Command; T.Command=function() end; c.V.toast=nil
   c.A.send("Open",{},function() end); w.step(5); assert(c.toast() and c.toast():find("늦어지고"),tostring(c.toast()))
   c.V.toast=nil; c.A.send("Probe",{},function() end); w.step(5); assert(not c.V.toast,tostring(c.toast())); T.Command=cmd; noerr(w) end)
 test("a failed save shows in the camp and on the main screen until it works",function()
   local w,c=world(); start(w,c); w.step(3); assert(not c.sees("저장이 안")); w.bad=true; wood(w); w.step(50); assert(c.sees("저장이 안 되고 있어요"),"no badge")
   -- nothing else is written or pressed where the line stands
   local G,got=c.G,{}; local t0=G.text; G.text=function(t,x,y,s,col,al,...) got[#got+1]={t,x,y}; return t0(t,x,y,s,col,al,...) end; w.step(.05); G.text=t0
   for _,q in ipairs(got) do assert(q[1]:find("저장이 안") or not (q[2]>440 and q[2]<840 and q[3]>138 and q[3]<188),"words under the line: "..q[1]) end
   for _,b in ipairs(c.V.buttons) do assert(not (b.label and b.x<800 and b.x+b.w>480 and b.y<180 and b.y+b.h>146),"button under the line: "..tostring(b.label)) end
   c.A.send("Leave",{}); w.step(2); assert(c.V.menu); assert(c.sees("아직 저장하지 못했어요"),"menu silent")
   w.bad=nil; w.until_(function() return not c.sees("아직 저장하지 못했어요") end,40); assert(not c.sees("아직 저장하지 못했어요")); assert(c.toast()=="저장했어요",tostring(c.toast())); noerr(w) end)
 test("a friend's room on another server: a window says so, and the way in works again after it",function()
   local w,c=world(); c.A.lookRandom(); c.A.lookSend(); w.step(.5); w.store.data["r_4321"]=tostring(os.time()); c.V.sub={gm="multi",name="같이하기",code="4321"}; w.step(.2)
   assert(c.press("입장")); w.step(1); assert(c.sees("친구 방이 다른 서버에 있어요"),table.concat(c.texts,"|")); assert(c.press("확인")); w.step(.2); assert(not c.V.ask)
   c.V.sub={gm="multi",name="같이하기",code="1234"}; w.step(2.5); assert(c.press("입장")); w.step(1); assert(c.toast():find("코드의 방이 없어요"),tostring(c.toast())); noerr(w) end)
end) end return api end
