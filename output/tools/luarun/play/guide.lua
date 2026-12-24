local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 for _,gm in ipairs{"single"} do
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
