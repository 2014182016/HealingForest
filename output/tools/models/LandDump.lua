-- Prints the forest of the camp (FMRules Land: the things that carry g) for output/tools/models/bake_scene.ps1 -Only forest.
-- Run through the isolated Lua runner: RunLua.exe LandDump FMRules.lua LandDump.lua  -> lines "PASS L id kind x y s g"
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    function api.Run(f)
        local r = f.FMRules.Create(function() return .5 end); local S = r.New("multi")
        local rep = { cases = {}, passed = 0, failed = 0 }
        for _, o in ipairs(r.Land(S)) do
            if o.g then
                rep.cases[#rep.cases + 1] = { name = string.format("L %d %s %.17g %.17g %.17g %.17g", o.id, o.k, o.x, o.y, o.s, o.g), passed = true, reason = "" }
                rep.passed = rep.passed + 1
            end
        end
        return rep
    end
    return api
end
