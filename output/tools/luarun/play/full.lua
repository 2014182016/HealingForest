local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 for _,Q in ipairs{QQ} do test("새 게임 to the fireworks, no cheats, marks "..Q,function() math.randomseed(Q); local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1); start(w,c); guide(w,c); local A,V=c.A,c.V; local function S() return c.S() end
   local ORDER={"campfire","herbbed","garden","clambed","tent","pier","smithy","mushlog","well","mushlog","oven","garden","herbbed","bench","sign","woodshed","quarry","deck","stage","bigfire","dock","dryrack","lighthouse"}
   local used,scenes,skipB,t0={}, {}, {}, os.clock(); local lastDay=0
   local function finishScene() assert(w.until_(function() if V.panel then if V.panel.steps[1] then used[V.panel.steps[V.panel.i]]=true end; w.play(c,Q) end; return not V.sc and not V.panel and not V.credits end,400),"scene stuck") end
   while w.t<60*60*14 and os.clock()-t0<80 do local s=S(); if #w.errors()>0 then break end
     if V.sheet and not V.sheet.settle then A.closeSheet() end
     if s.settle then assert(w.until_(function() return V.sheet and V.sheet.settle end,8),"no settle window day "..s.day); w.step(.1); assert(c.press("다음 날"),"no next"); w.step(.6); assert(not S().settle,"settle stays"); w.step(.3) end
     s=S(); local d0=s.day
     -- by day: neighbours, tools, buildings, tables, gathering
     for _,id in ipairs{"south","swest","west","spring","north","cape","nwest","deep"} do local n=S().ui.nb[id]; if not n.home and n.why==nil then A.nbSheet(); w.step(.1); A.party(id); w.step(1); assert(S().nb[id],"not moved in "..id.." "..tostring(c.toast())); if V.sc then scenes[#scenes+1]=V.sc.which.." day "..S().day.." "..math.floor(w.t/60).."min"; finishScene(); w.step(4) end; A.closeSheet(); if S().fin then noerr(w); print("marks "..Q..": "..table.concat(scenes," | ").." placed "..#S().placed.." tables "..#S().tables.." rep "..S().repBest); local u={} for k in pairs(used) do u[#u+1]=k end; print(#u.." steps seen"); w.step(5); return end end end
     for _,t in ipairs{"spear","axe","pick"} do if S().tools[t]<=0 and S().coins>=S().ui.cost.table*0+25 then send(w,c,"BuyTool",{tool=t}) end end
     local need={}; for _,t in ipairs(ORDER) do need[t]=(need[t] or 0)+1; local s=S(); if s.ui.open[t] and s.ui.count[t]<need[t] and not skipB[t] and not A.locked(t) then
        if s.coins>=s.ui.cost[t]+30 then A.putStart(t); w.until_(function() return V.place and V.place.ok~=nil end,4); w.step(.5); if V.place and V.place.ok then local n=#s.placed; A.putDone(); if w.until_(function() return V.panel end,3) then assert(w.play(c,math.max(Q,70))); w.step(.5) else V.place=nil end; if #S().placed==n then skipB[t]=(skipB[t] or 0) and nil end else local why=V.place and V.place.why; V.place=nil; if not skipB[t] then skipB[t]=true; print("no room "..t.." day "..s.day.." "..tostring(why)) end end end; break end end
     if #S().tables<S().ui.tableCap and S().coins>=S().ui.cost.table then A.putStart("table"); w.step(1.2); if V.place and V.place.ok then A.putDone(); w.step(.5) else print("no room table "..#S().tables.." "..tostring(V.place and V.place.why)) end; V.place=nil end
     if A.peddler() then for _=1,4 do if S().star>=5 and S().inv.rice<6 and S().coins>60 then send(w,c,"BuyPed",{key="rice"}) end end end
     quiet(w,c)
     for _=1,3 do for _,p in ipairs(A.spots()) do if p.node and A.spotOn(p) and A.stock(p)>0 and A.usesLeft(p.node)>0 and (not S().ui or true) and not (({fish="spear",wood="axe",stone="pick"})[p.node] and S().tools[({fish="spear",wood="axe",stone="pick"})[p.node]]<=0) and S().inv[p.node]<30 then A.closeSheet(); A.useSpot(p); if w.until_(function() return V.panel end,12) then for _,st in ipairs(V.panel.steps) do used[st]=true end; assert(w.play(c,Q)); quiet(w,c); w.step(.2) end end end end
     A.closeSheet(); w.step(.1); assert(c.press("영업 시작"),"cannot open day "..S().day); w.step(.5)
     -- by night
     while not S().settle do local s=S(); if #w.errors()>0 then break end; local did
       if not V.lock and not V.panel and not c.cat.path then
         for i,t in ipairs(s.tables) do if t.dirty then A.cleanTable(i); did=true; break end end
         if not did then for _,g in ipairs(s.guests) do if g.state=="sit" and not g.coming and A.hasPlate(g.dish) then A.serveGuest(g); did=true; break end end end
         if not did then for _,g in ipairs(s.guests) do if (g.state=="sit" or g.state=="walk") and not g.coming then local n=0; if not A.hasPlate(g.dish) and A.canMake(g.dish) then A.cook(g.dish,s.ui.make2 and s.ui.make2[g.dish] or nil); if w.until_(function() return V.panel end,3) then for _,st in ipairs(V.panel.steps) do used[st]=true end; w.play(c,Q) end; did=true; break end end end end
         if not did and s.dry and not s.closing and #s.guests==0 then c.press("영업 마감") end end
       w.step(.3) end
     if S().day%10==0 and lastDay~=S().day then lastDay=S().day; print("marks "..Q.." day "..S().day.." "..math.floor(w.t/60).."min coins "..S().coins.." rep "..S().repBest.." nb "..S().star.." placed "..#S().placed) end
   end
   noerr(w); error("ran out: day "..S().day.." at "..math.floor(w.t/60).." min, coins "..S().coins.." rep "..S().repBest.." star "..S().star) end) end
end) end return api end
