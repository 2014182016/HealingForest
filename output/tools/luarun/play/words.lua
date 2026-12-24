local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 -- the words of every mini-game's start screen (difficulty line shown) do not lie on each other: alone, with the otter, with a friend
 local function wide(t,s) local _,a=t:gsub("[\1-\127]",""); return ((utf8.len(t) or #t)-a)*s+a*s*.5 end
 for _,mode in ipairs{"solo","bot","two"} do test("start screens "..mode,function() math.randomseed(4)
   local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1)
   if mode=="two" then local d=w.join(2); w.step(1); for _,q in ipairs{c,d} do q.A.lookRandom(); q.A.lookSend() end; w.step(.5); c.A.enter("multi","create"); w.step(1); d.A.enter("multi","join",tostring(c.V.code)); w.step(2) else start(w,c) end
   w_S(w,c).tut=99; w_S(w,c).star=4; w_S(w,c).rev=w_S(w,c).rev+1; w.step(1); c.CH.level=4
   local G,got=c.G,{}; local t0=G.text; G.text=function(t,x,y,s,col,al,...) got[#got+1]={tostring(t),x,y,s,al}; return t0(t,x,y,s,col,al,...) end
   G.outlined=function(t,x,y,s) got[#got+1]={tostring(t),x,y,s,"center"} end
   local bad,n={},0; local steps={}; for _,id in ipairs(c.A.cheatSteps()) do steps[#steps+1]=id end
   for _,id in ipairs(steps) do local co=id:find("^co%u")~=nil; if co==(mode~="solo") then n=n+1; c.V.mode=mode; c.A.closeSheet(); c.P.start({id},function() end); w.step(.1); got={}; c.P.draw()
     local r={}; for _,q in ipairs(got) do local ww=wide(q[1],q[4]); local x=q[5]=="center" and q[2]-ww/2 or (q[5]=="right" and q[2]-ww or q[2]); r[#r+1]={q[1],x,q[3]-q[4]*.42,x+ww,q[3]+q[4]*.42} end
     for i=1,#r do for j=i+1,#r do local a,b=r[i],r[j]; if #a[1]>0 and #b[1]>0 and a[2]<b[4]-3 and b[2]<a[4]-3 and a[3]<b[5]-2 and b[3]<a[5]-2 then bad[#bad+1]=id..": "..a[1].." x "..b[1] end end end
     c.V.panel=nil; c.NET.panel=nil end end
   print("words "..mode.." "..n.." steps"); assert(#w.errors()==0,w.errors()[1]); assert(n>0 and #bad==0,#bad.." "..table.concat(bad," | ")) end) end
end) end return api end
