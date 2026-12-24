local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 -- the mini-game inside an ending is each player's own: the friend is not called, and not pulled out of an earlier picture
 for _,o in ipairs{{"mallow",{"south"}},{"fin",{"south","swest","west","spring","north","cape","nwest","deep"}}} do test("two players at different speeds, "..o[1],function() math.randomseed(3)
   local w=newWorld(f,{r3=true}); local c,d=w.join(1),w.join(2); w.step(1); for _,q in ipairs{c,d} do q.A.lookRandom(); q.A.lookSend() end; w.step(.5); c.A.enter("multi","create"); w.step(1); d.A.enter("multi","join",tostring(c.V.code)); w.step(2)
   local s=w_S(w,c); s.tut=99; s.coins=90000; s.rep=90000; s.repBest=90000; s.rev=s.rev+1; w.step(1)
   for i,id in ipairs(o[2]) do if o[1]=="fin" and i==1 then s.ended=true; s.ext=true; s.rev=s.rev+1 end; send(w,c,"Party",{zone=id}); if i<#o[2] then w.step(.3); for _,q in ipairs{c,d} do q.V.wantShow=nil; q.V.sc=nil end; send(w,c,"EndSeen",{which="mallow"}) end end
   assert(w.until_(function() return c.V.sc and d.V.sc and c.V.sc.which==o[1] and d.V.sc.which==o[1] end,10),"not both in the scene")
   assert(w.until_(function() if not c.V.panel then c.tap(700,400) end; return c.V.panel end,200),"no game"); w.step(3)
   assert(d.V.sc,"friend's scene gone"); assert(not (d.V.panel and d.A.isGuest()),"the friend was pulled into the other's game at picture "..tostring(d.V.sc.i))
   assert(not tostring(c.toast()):find("바빠서") and not c.sees("바빠서"),"says the friend is busy"); assert(not c.NET.panel,"the ending's game is shared")
   assert(#w.errors()==0,w.errors()[1]) end) end
end) end return api end
