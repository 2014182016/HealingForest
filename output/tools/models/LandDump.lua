-- Prints the forest of the camp (FMRules Land: the things that carry g) for output/tools/models/bake_scene.ps1 -Only forest.
-- Run through the isolated Lua runner: RunLua.exe LandDump FMRules.lua LandDump.lua  -> lines "PASS L id kind x y s g"
local this = __CREATOR__.new()
function this.Create()
    local api = {}
    function api.Run(f)
        local r = f.FMRules.Create(function() return .5 end); local S = r.New("multi")
        -- " z <n>": the zone the thing stands in (2026-12-09: a zone's trees are one piece, HF3D_fc_<n>), 0 = none
        local ZN = { north = 1, south = 2, west = 3, spring = 4, cape = 5, swest = 6, deep = 7 }
        local rep = { cases = {}, passed = 0, failed = 0 }
        for _, o in ipairs(r.Land(S)) do
            if o.g or o.cover == 0 then   -- (cover of a clearing: written with g 0 and "free"; bake_scene.ps1 leaves it out, preview_forest.ps1 draws it)
                rep.cases[#rep.cases + 1] = { name = string.format("L %d %s %.17g %.17g %.17g %.17g", o.id, o.k .. (o.c or ""), o.x, o.y, o.s, o.g or 0) .. (o.ring and " ring" or "") .. ((o.cover or 0) > 0 and (" own " .. o.cover) or "") .. (o.cover == 0 and " free" or "") .. (o.r and string.format(" r %.3f", o.r) or "") .. " z " .. (ZN[r.NbAt(o.x, o.y) or ""] or 0), passed = true, reason = "" }
                rep.passed = rep.passed + 1
            end
        end
        return rep
    end
    return api
end
