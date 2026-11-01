-- Custom, server-side pure rules and tunable data. No Unity API dependencies.
---@class CRCookingRules: MetaTables
---@type CRCookingRules: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "CRCookingRules" end
function this.Create()
    local api={}
    local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
    api.Clamp=clamp
    -- GDD V4 0.4: daily harvest is per participant; customersPerPlayer fixes the day's guests by headcount.
    api.Config={bagCapacity=12,daily={Fish=3,Clam=3,Herb=3},fishCount=3,fishSpeed=.65,fishRadius=.075,
        spearDelay=.3,spearCooldown=.9,cutStartMaxX=.18,cutStartToleranceY=.13,cutFinishX=.84,heatRate=8,stirSeconds=10,stirMin=.8,stirMax=4,
        tableCost=60,maxTables=3,customersPerPlayer=3,entrySeconds=2,walkSeconds=2,eatSeconds=3,exitSeconds=2,
        placementBlockers={{x=-9,z=-4,radius=2},{x=-5,z=-4,radius=2},{x=-7,z=-6,radius=2},{x=-11,z=-5,radius=1.7},{x=-4,z=-7,radius=1.7}},
        recipes={HerbGrilledFish={name="허브 생선구이",needs={Fish=1,Herb=1},yield=1,price=40},
            ClamSoup={name="조개 수프",needs={Clam=3},yield=3,price=28}},
        items={Fish="생선",Clam="조개",Herb="허브"},
        preferences={"HerbGrilledFish","ClamSoup","HerbGrilledFish"},
        rewardTiers={{min=90,tipRate=.25,affinity=4},{min=80,tipRate=.15,affinity=3},{min=60,tipRate=.05,affinity=2},{min=0,tipRate=0,affinity=1}},
        leaves={{x=.22,y=.45,mature=true},{x=.48,y=.7,mature=true},{x=.62,y=.43,mature=true},{x=.4,y=.27,mature=false}},
        dirt={{x=.22,y=.4},{x=.3,y=.63},{x=.48,y=.43},{x=.53,y=.68},{x=.7,y=.4},{x=.76,y=.62}}}
    function api.Finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000000 end
    function api.Integer(v) return api.Finite(v) and v%1==0 and v>=0 end
    function api.HeatScore(h)
        if h>=100 then return 0 end
        if h<65 then return clamp(100*h/65,0,100) end
        if h<=80 then return 100 end
        return 100-5*(h-80)
    end
    function api.NewCut() return {line=1,frontier=.1,good=0,cuts=0,down=false,travel=0,coverage={}} end
    function api.Cut(c,x,y,pressed,released)
        if c.line>3 then return true end
        if released then
            -- The entire visible end badge (including its touch padding) accepts release.
            -- Coverage and score still come only from the real sampled path.
            if c.down and (c.frontier or .1)>=api.Config.cutFinishX then c.cuts=c.cuts+1;c.line=c.line+1;c.frontier=.1 end
            c.down=false;c.last=nil;return c.line>3
        end
        local target=.25*c.line
        if pressed then
            c.down=x>=0 and x<=api.Config.cutStartMaxX and math.abs(y-target)<=api.Config.cutStartToleranceY
            c.last={x=x,y=y};c.frontier=.1;return false
        end
        if not c.down or not c.last then return false end
        local a=c.last;local dx,dy=x-a.x,y-a.y
        local length=math.sqrt(dx*dx+dy*dy);c.travel=c.travel+length
        if dx>0 and length>0 then
            -- Subdivide the real segment; an endpoint on the guide cannot credit an off-guide path.
            local n=math.max(1,math.ceil(length/.015))
            for i=1,n do
                local t=(i-.5)/n;local sx,sy=a.x+dx*t,a.y+dy*t
                if sx>=.1 and sx<=.9 and math.abs(sy-target)<=.06 then
                    local bin=string.format("%d",math.min(31,math.floor((sx-.1)/.025))+32*(c.line-1))
                    local credited=.025*(1-math.abs(sy-target)/.06)
                    local added=math.max(0,credited-(c.coverage[bin] or 0))
                    if added>0 then c.coverage[bin]=(c.coverage[bin] or 0)+added;c.good=c.good+added end
                end
            end
        end
        c.last={x=x,y=y};c.frontier=math.max(c.frontier,clamp(x,.1,.9))
        if x>=.9 then c.cuts=c.cuts+1;c.line=c.line+1;c.frontier=.1;c.down=false;c.last=nil end
        return c.line>3
    end
    function api.CutScore(c)
        return clamp(c.good/2.4*100*math.min(1,2.4/math.max(2.4,c.travel or 2.4)),0,100)
    end
    function api.Angle(x,y)
        if x==0 then return y>=0 and math.pi/2 or -math.pi/2 end
        local a=math.atan(y/x);if x<0 then a=a+(y>=0 and math.pi or -math.pi) end;return a
    end
    function api.AngleDelta(a,b) return (a-b+math.pi)%(2*math.pi)-math.pi end
    -- 90% of the evaluation window in valid circular motion earns full marks.
    function api.StirScore(good) return clamp(good/api.Config.stirSeconds/.9*100,0,100) end
    function api.Stir(w,x,y,edge,at)
        if edge=="Release" then w.lastPointer=nil;w.arc=0;return end
        local radius=math.sqrt((x-.5)^2+(y-.5)^2);local angle=api.Angle(x-.5,y-.5)
        if radius<.18 or radius>.43 then w.lastPointer=nil;w.arc=0;return end
        local last=w.lastPointer
        if edge~="Press" and last and at>last.at then
            local dt=at-last.at;local delta=api.AngleDelta(angle,last.angle);local dir=delta>=0 and 1 or -1
            local speed=math.abs(delta)/dt
            if dt<=.3 and math.abs(radius-last.radius)<.07 and speed>=api.Config.stirMin and speed<=api.Config.stirMax then
                if w.direction~=dir then w.arc=0;w.direction=dir end
                w.arc=(w.arc or 0)+math.abs(delta)
                if w.arc>=math.pi/2 then w.good=math.min(api.Config.stirSeconds,(w.good or 0)+dt) end
            else w.arc=0 end
        else w.arc=0 end
        w.lastPointer={angle=angle,radius=radius,at=at}
    end
    function api.Wash(w,x,y,edge)
        w.dirt=w.dirt or {0,0,0,0,0,0}
        if edge=="Release" then w.washPointer=nil;return end
        local p=w.washPointer
        if edge~="Press" and p then
            local dx,dy=x-p.x,y-p.y;local length=math.sqrt(dx*dx+dy*dy)
            if length>.005 and length<.3 then
                for i,patch in ipairs(api.Config.dirt) do
                    local mx,my=(p.x+x)/2,(p.y+y)/2
                    if (mx-patch.x)^2+(my-patch.y)^2<.1^2 then w.dirt[i]=clamp(w.dirt[i]+length/1.2,0,1) end
                end
            end
        end
        w.washPointer={x=x,y=y}
    end
    function api.WashScore(w) local sum=0;for _,n in ipairs(w.dirt or {}) do sum=sum+n end;return sum/6*100 end
    function api.DistributionScore(amounts)
        local error=0;for i=1,3 do error=error+math.abs((amounts[i] or 0)-1) end
        return clamp(100-error/3*100,0,100)
    end
    function api.Quality(recipe,scores)
        local v=recipe=="HerbGrilledFish" and ((scores.cut or 0)*.3+(scores.grill or 0)*.7)
            or ((scores.wash or 0)*.2+(scores.stir or 0)*.5+(scores.portion or 0)*.3)
        return math.floor(clamp(v,0,100)+.5)
    end
    function api.Reward(recipe,q,preferred)
        local base=api.Config.recipes[recipe].price
        local bonus=preferred and 5 or 0;local satisfaction=clamp(math.floor(q+bonus+.5),0,100)
        for _,tier in ipairs(api.Config.rewardTiers) do
            if satisfaction>=tier.min then local tip=math.floor(base*tier.tipRate+.5);return base+tip,tier.affinity,satisfaction,base,tip,bonus end
        end
    end
    function api.Available(bin,recipe) local n=1000000;for k,v in pairs(api.Config.recipes[recipe].needs) do n=math.min(n,math.floor((bin[k] or 0)/v)) end;return n end
    return api
end
