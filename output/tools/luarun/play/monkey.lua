local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
local function rich(w,c,o) o=o or {}; local S=w_S(w,c); S.tut=99; S.coins=o.coins or 60000; S.rep=20000; S.repBest=20000; for k in pairs(S.inv) do S.inv[k]=60 end; S.builds.workshop=true; for k in pairs(S.tools) do S.tools[k]=5; S.had[k]=true end; S.rev=S.rev+1; w.step(2) end
 local function lcg(s) local v=s*7919+13; return function(n) v=(v*1103515245+12345)%2147483648; return math.floor(v/65536)%n+1 end end
 local BAD={"치트","불러오기"}
 for seed=SA,SB do for _,players in ipairs{1,2} do test("monkey "..seed.." x"..players,function()
   math.randomseed(seed); local R=lcg(seed); local w=newWorld(f,{r3=true}); local cs={w.join(1)}; if players==2 then cs[2]=w.join(2) end; w.step(1); local trail={}
   if players==1 then start(w,cs[1]) else for _,c in ipairs(cs) do c.A.lookRandom(); c.A.lookSend() end; w.step(.5); cs[1].A.enter("multi","create"); w.step(1); cs[2].A.enter("multi","join",tostring(cs[1].V.code)); w.step(1) end
   if seed%3~=0 then rich(w,cs[1],{coins=seed%2==0 and 60000 or 300}) end
   if seed%5==0 then w.delay=.4 end
   for n=1,260 do local c=cs[R(#cs)]; local A,V=c.A,c.V; local S=c.S()
     local what="wait"
     if not S then what="menu"; if V.ask then c.press("확인") end; w.step(3); if not c.S() then if c==cs[1] then A.enter(players==1 and "single" or "multi",players==1 and "continue" or "create") elseif cs[1].V.code then A.enter("multi","join",tostring(cs[1].V.code)) end; w.step(1) end
     elseif V.sc then what="scene"; if R(3)==1 then c.tap(80,30) else c.tap(700,400) end; w.step(1)
     elseif V.panel then what="panel "..tostring(V.panel.steps[V.panel.i]); local r=R(8); if r==1 then c.press("닫기") elseif r<=3 then for i=1,6 do c.tap(200+R(900),200+R(400)); w.step(.2) end else w.play(c,({20,55,75,95})[R(4)]) end
     else local r=R(10); local b=c.buttons()
       if (V.sheet or r<=5) and #b>0 then local q=b[R(#b)]; local skip=false; for _,x in ipairs(BAD) do if q.label and tostring(q.label):find(x,1,true) then skip=true end end; if not q.label and q.y<140 then end
         what="btn "..tostring(q.label or (math.floor(q.x)..","..math.floor(q.y))).." in "..tostring(V.sheet and V.sheet.title); if not skip then local before=V.sheet; c.tap(q.x+q.w/2,q.y+q.h/2); if V.sheet and V.sheet.cheat then A.closeSheet() end end
       elseif V.place then what="place"; c.tap(R(1280),R(680)); w.step(.3); if R(2)==1 then A.putDone() end
       elseif r==6 then local s=A.spots(); local q=s[R(#s)]; if q and A.spotOn(q) then what="spot "..tostring(q.node or q.sheet); A.useSpot(q) end
       elseif r==7 and S.guests[1] then local g=S.guests[R(#S.guests)]; if g.state=="sit" and A.pass("serve") then what="serve"; A.serveGuest(g) end
       elseif r==8 then for i,t in ipairs(S.tables) do if t.dirty and A.pass("clean") then what="clean"; A.cleanTable(i); break end end
       elseif r==9 and A.peddler() and not A.dayOnly() and A.pass("peddler") and not V.lock then what="peddler"; A.walkTo(C_ped and 0 or .3,.6,A.peddlerSheet)
       else what="tap"; c.tap(R(1280),R(720)) end end
     trail[#trail+1]=c.id..":"..what; w.step(({.05,.3,1,3})[R(4)]); for _,q in ipairs(cs) do if q.V.sheet and q.V.sheet.cheat then q.A.closeSheet() end end   -- (a tap can open the cheats: its "정지" would stop the night)
     local e=w.errors(); if #e>0 then error(#e.." "..e[1].." after "..table.concat(trail," > ",math.max(1,#trail-4))) end
     for i,q in ipairs(cs) do local s=q.S(); if s then for k,v in pairs(s.inv) do assert(v>=0,"negative "..k) end; assert(s.coins>=0,"coins") end end
   end
   -- it can always go on: windows closed, a night opened and settled
   w.delay=0; w.step(8); local c=cs[1]
   for i,q in ipairs(cs) do for _=1,30 do if q.V.panel then w.play(q,80) elseif q.V.sc then q.tap(80,30) elseif q.V.credits then q.tap(600,300) else break end; w.step(1) end; if q.V.place then q.V.place=nil end; if q.V.ward then q.V.ward=nil; w.step(.2) end; if q.V.sheet and not q.V.sheet.settle then q.A.closeSheet() end end; w.step(6)
   if not c.S() then return end
   for i,q in ipairs(cs) do if q.S() then assert(not q.V.lock or q.cat.path or q.V.panel,"lock stays on player "..i.." after "..table.concat(trail," > ",math.max(1,#trail-6))) end end
   for i,q in ipairs(cs) do if q.S() and q.S().settle and not q.V.sheet and not q.V.panel then error("settle window missing on player "..i.." after "..table.concat(trail," > ",math.max(1,#trail-8))) end end
   if c.A.guideOn() then c.A.skipSheet(); w.step(.2); assert(c.press("건너뛰기")); w.step(1) end
   if c.S().ended and not c.S().ext then w.step(5); if c.V.sheet then c.A.closeSheet() end end
   if c.S().settle then assert(c.press("다음 날"),"no next day button; sheet "..tostring(c.V.sheet and c.V.sheet.title)); w.step(1) end
   if c.V.sheet then c.A.closeSheet() end; w.step(.2)
   for _=1,30 do if c.V.panel then w.play(c,80) elseif c.V.sc then c.tap(80,30) else break end; w.step(1) end; if c.V.sheet and not c.V.sheet.settle then c.A.closeSheet(); w.step(.2) end
   for _=1,3 do if c.S().settle and not c.V.panel and not c.V.sc then c.press("다음 날"); w.step(1); if c.V.sheet and not c.V.sheet.settle then c.A.closeSheet() end end end   -- (a night that ended under an ending scene settles after it)
   if not c.S().open then assert(c.press("영업 시작"),"no open button; sheet "..tostring(c.V.sheet and c.V.sheet.title).." place "..tostring(c.V.place).." ward "..tostring(c.V.ward).." lock "..tostring(c.V.lock).." ask "..tostring(c.V.ask).." dusk "..tostring(c.V.dusk).." speed "..tostring(c.S().cheat and c.S().cheat.speed).." toast "..tostring(c.toast()).." after "..table.concat(trail," > ",math.max(1,#trail-8))); w.step(2) end; if not c.S().closing then if not c.press("영업 마감") then error("no close button; toast "..tostring(c.toast())) end end
   assert(w.until_(function() for i,t in ipairs(c.S().tables) do if t.dirty then c.A.cleanTable(i) end end; return c.S().settle end,90),"night does not settle (speed "..tostring(c.S().cheat and c.S().cheat.speed)..") after "..table.concat(trail," > ",math.max(1,#trail-6)))
   local e=w.errors(); assert(#e==0,e[1]) end) end end
end) end return api end
