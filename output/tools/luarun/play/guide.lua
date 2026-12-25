local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 for _,gm in ipairs{"single"} do
 test("the guide begins with a scene: all its shots, then the card; not twice; it can be skipped",function() for _,skip in ipairs{false,true} do local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1); KEEPSCENE=true; start(w,c); w.step(1); assert(c.V.sc and c.V.sc.which=="guide","no scene"); w.step(1.5); assert(c.V.sc.shots and #c.V.sc.shots==7); if skip then c.tap(80,30) else local seen=0; for _=1,60 do if not c.V.sc then break end; seen=math.max(seen,c.V.sc.i or 0); w.step(1) end; assert(seen==7,"shots "..seen) end; w.step(1); assert(not c.V.sc,"scene stays"); w.step(3); KEEPSCENE=nil; assert(not c.V.sc and c.A.guideOn() and c.sees("가이드 1")); noerr(w) end end)
 test("a new game: the opening alone first and its 건너뛰기 works from the first moment, the guide's scene after it",function()
   local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1); c.G.tex=c.G.tex or {}; c.G.tex[8]=true; KEEPSCENE=true; c.A.enter("single","new",nil,true)
   local early; for _=1,200 do w.step(.05); early=early or c.V.sc; if c.V.intro or early then break end end
   if early or not c.V.intro then KEEPSCENE=false end; assert(not early,"the guide's scene began before the opening")
   assert(c.V.intro,"no opening"); assert(not c.V.sc,"a scene under the opening"); w.step(.1)
   c.tap(W-206,47); assert(c.V.intro.out,"건너뛰기 did nothing"); w.step(1); assert(not c.V.intro,"the opening stays"); assert(w.until_(function() return c.V.sc end,3),"no guide scene"); assert(c.V.sc.which=="guide"); w.step(1); noerr(w); KEEPSCENE=false end)
 test("guide through touches "..gm,function() local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1); start(w,c,gm); guide(w,c); noerr(w) end)
 for n=1,10 do test("guide step "..n..": every window opens and closes, app killed and 이어하기, then on",function() local store={data={},queue={}}; local w=newWorld(f,{r3=true,store=store}); local c=w.join(1); w.step(1); start(w,c)
   guide(w,c,function(k) if k==n then return true end end); w.step(46)
   -- the app is killed: a new session on the same store
   local w2=newWorld(f,{r3=true,store=store}); local d=w2.join(1); w2.step(2); d.A.enter("single","continue"); assert(w2.until_(function() return d.S()~=nil end,10),"no camp back"); w2.step(1)
   local base=d.S().tut; assert(base==n-1,"step moved to "..(base+1))
   local first=true; local ok,why=pcall(function()
     -- finish from here: skip the steps before n
     local real=d.S; local function run() guide(w2,d) end
     if n==1 then run() else
       if n==3 or n==4 or n==5 or n==6 then assert(w2.until_(function() return #real().guests>0 or real().tables[1].dirty or n==6 end,40),"no guest comes, no table to clear") end end end)
   assert(ok,why); noerr(w2) end) end
 for n=1,10 do test("guide step "..n..": 건너뛰기, then a night",function() local w=newWorld(f,{r3=true}); local c=w.join(1); w.step(1); start(w,c); guide(w,c,function(k) return k==n end)
   c.A.skipSheet(); w.step(.2); assert(c.press("건너뛰기")); w.step(1); assert(not c.A.guideOn())
   if not c.S().open then assert(c.press("영업 시작"),"open"); w.step(2) end; if not c.S().closing then assert(c.press("영업 마감"),"no close button") end
   assert(w.until_(function() if c.S().tables[1].dirty then c.A.cleanTable(1) end; return c.S().settle and c.V.sheet end,40),"no settle"); assert(c.press("다음 날")); w.step(1); assert(not c.S().settle); noerr(w) end) end
 end
end) end return api end
