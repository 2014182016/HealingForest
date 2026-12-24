local this = __CREATOR__.new() function this.Create() local api = {} function api.Run(f) return harness(f,function(test)
 -- the two-player bot of the Scene marker FM_Demo_duofin, both clients to the end (the same script the Editor runs)
 test("FM_Demo_duofin plays both parts to the end",function() math.randomseed(5); local w=newWorld(f,{r3=true,marker="FM_Demo_duofin"}); w.join(1); w.step(2); w.join(2)
   local t0=os.clock(); w.until_(function() local n=0; for _,l in ipairs(w.logs) do if l:find("V2 TOUR DONE",1,true) and not l:find(" P2 ",1,true) or l:find("FAILED",1,true) then n=n+1 end end return n>=1 or os.clock()-t0>75 end,900)
   for _,l in ipairs(w.logs) do if l:find("FM_DEMO",1,true) and l:find(" C1 ",1,true) or l:find("_ERROR") then print((l:gsub("%[FM_DEMO%] ",""))) end end
   assert(#w.errors()==0,w.errors()[1]); local done=0; for _,l in ipairs(w.logs) do assert(not l:find("FAILED",1,true),l); if l:find("C1 [FM_DEMO] P1 V2 TOUR DONE",1,true) then done=done+1 end end; assert(done==1,"not finished"); assert(not w.clients[2].S(),"the friend is not on the main screen") end)
end) end return api end
