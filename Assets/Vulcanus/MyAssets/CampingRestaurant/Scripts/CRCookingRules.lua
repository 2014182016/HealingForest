-- Pure camping cooking rules; no engine or UI authority.
---@class CRCookingRules: MetaTables
---@type CRCookingRules: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRCookingRules" end
function this.Create()
    local api = {}
    local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
    function api.HeatScore(h)
        if h>=100 then return 0 end
        if h<65 then return 100*h/65 end
        if h<=80 then return 100 end
        return 100-5*(h-80)
    end
    function api.NewCut() return {line=1,frontier=.1,good=0,cuts=0,down=false} end
    function api.Cut(c,x,y,pressed,released)
        if c.line>3 then return true end
        if released then c.down=false; return false end
        local target=.25*c.line
        if pressed then
            c.down=x<=c.frontier+.06 and math.abs(y-target)<=.07
            return false
        end
        if not c.down then return false end
        local nextX=clamp(x,.1,.9)
        local distance=math.max(0,nextX-c.frontier)
        if math.abs(y-target)<=.07 then c.good=c.good+distance end
        c.frontier=math.max(c.frontier,nextX)
        if c.frontier>=.9 then
            c.cuts=c.cuts+1; c.line=c.line+1; c.frontier=.1; c.down=false
        end
        return c.line>3
    end
    function api.CutScore(c) return clamp(c.good/2.4*70+c.cuts/3*30,0,100) end
    function api.StirScore(good) return clamp(good/8/.9*100,0,100) end
    function api.Angle(x,y)
        if x==0 then return y>=0 and math.pi/2 or -math.pi/2 end
        local a=math.atan(y/x)
        if x<0 then a=a+(y>=0 and math.pi or -math.pi) end
        return a
    end
    function api.AngleDelta(a,b) return (a-b+math.pi)%(2*math.pi)-math.pi end
    function api.Reward(recipe,q,preferred)
        local base=recipe=="HerbGrilledFish" and 40 or 15
        local s=clamp(math.floor(q+(preferred and 5 or 0)+.5),0,100)
        local rate,affinity=0,1
        if s>=90 then rate,affinity=.25,4 elseif s>=80 then rate,affinity=.15,3 elseif s>=60 then rate,affinity=.05,2 end
        return base+math.floor(base*rate+.5),affinity,s
    end
    return api
end
