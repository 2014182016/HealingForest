# Look pass (2026-11-23): the camp is dressed as in the prototype's R3 module: the prototype's own trees and bushes
# (lighter copies), string-light posts and lantern posts, the forest's near ring, the cove's cliffs and rocks, the ruined
# workshop, bare earth under buildings, the placing disc / grid / zone, picking rings, and the evening (sun, sky, fog,
# lamp pools on the ground, lit bulbs).
# -Ring / -Bulbs: the lists written by output/tools/models/bake_scene.ps1 (ring.lua, bulbs.lua).
param([string]$In, [string]$Out, [string]$Ring, [string]$Bulbs)
$t = [IO.File]::ReadAllText($In)
$t = $t -replace "`r`n", "`n"; $nl = "`n"   # the file had mixed line ends: all LF from here on
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $nl))
}
$ring = ([string](@([IO.File]::ReadAllText($Ring) -split "`n" | Where-Object { $_ -match "^local RING" })[0])).Trim()
$bulbs = ([IO.File]::ReadAllText($Bulbs)).Trim().TrimStart([char]0xFEFF)

Rep 'local LANDMODEL = { treeB = { "Tree_Oak", .36 }, treeC = { "Tree_Pine_L", .34 }, sakuraB = { "tree_cherry", 2.5 }, sakuraC = { "tree_cherry", 2.5 },
    bush = { "Bush_Round_L", .55 }, bushD = { "Bush_Round_L", .7 }, bushL = { "bush_flower", 1.35 },
    tent = { "tent", 1 }, pot = { "bigfire", .72 }, logA = { "logbench", 1.5 }, logB = { "logbench", 1.5 }, rock1 = { "rock_big", 1.3 },
    rock2 = { "rock_group", 1.3 }, rock3 = { "rock_big", 1.8 }, sign = { "sign", .6 } }' @"
-- thing of the land -> { model, size } (the prototype's WILD3 / OBJ3; trees, bushes and rocks are the lighter copies)
local LANDMODEL = { treeB = { "tree_round_lite", 2.5 }, treeC = { "tree_pine_lite", 2.7 }, sakuraB = { "tree_cherry", 2.5 }, sakuraC = { "tree_cherry", 2.5 },
    bush = { "bush_round_lite", 1 }, bushD = { "bush_round_lite", 1.25 }, bushL = { "bush_flower_lite", 1.35 },
    tent = { "tent", 1 }, supplies = { "woodpile", 1.15 }, pot = { "bigfire", .72 }, logA = { "logbench", 1.5 }, logB = { "logbench", 1.5 }, rock1 = { "rock_big_lite", 1.3 },
    rock2 = { "rock_group_lite", 1.3 }, rock3 = { "rock_big_lite", 1.8 }, sign = { "sign", .6 } }
-- always there (prototype POSTS / LAMPS): the posts of the string lights round the hall, and lantern posts { x, y, comes on with opening }
local POSTS = { { .262, .475 }, { .5, .44 }, { .762, .475 }, { .79, .79 }, { .245, .79 } }
local LAMPS = { { .445, .955, 1 }, { .555, .955, 1 }, { .345, .3, 0 }, { .655, .3, 0 }, { .445, 1.25, 1 }, { .555, 1.5, 1 }, { .445, 1.72, 1 } }
-- the cove's far shore (prototype scenery): { model, X, Z (prototype ground units), turn, size }
local SCENERY = { { "cliff_waterfall", 26.8, 0, 90, 1 }, { "cliff_wall", 27.2, -7.5, 90, 1.1 }, { "cliff_wall", 27.2, 7.5, 90, 1.1 }, { "cliff_wall", 27.2, 14.6, 90, 1.1 },
    { "cliff_wall", 27.2, 21.7, 90, 1.1 }, { "cliff_wall", 27.2, 28.8, 90, 1.1 }, { "cliff_block", 25.8, -14.45, 90, 1.2 }, { "cliff_block", 25.8, 30.97, 90, 1.2 },
    { "sea_rocks", 17.5, -9, -34, 1 }, { "sea_rocks", 19.5, 10, -126, .8 }, { "sea_rocks", 21, 3.5, -229, .65 }, { "sea_rocks", 19, 22, -69, .9 } }
$ring
$bulbs
-- how strongly a thing glows in the evening (prototype GLOW3, as one pool of light on the ground)
local GLOWS = { lantern = 1, starlamp = 1, stonelamp = .8, lights = .7, glowmush = .8, campfire = 1.4, bigfire = 1.7, oven = 1, lighthouse = 1.4, smithy = .9, stage = .8, dock = .6, bench = .5 }
local FOOT0 = { dec = { .032, .04 }, table = { .06, .05 }, bld = { .085, .1 } }
function A.footOf(t) local F = C.foot or FOOT0; if t == nil or t == "table" then return F.table end; if C.dec and C.dec[t] then return F.dec end; return F.bld end
"@

$m = [regex]::Match($t, '(?s)function A\.view3d\(\).*?    R3\.Sync\(it\)\r?\nend')
if (-not $m.Success) { "MISMATCH: view3d"; $script:fail++ }
$view = @'
function A.view3d()
    local it = {}
    local function add(key, model, x, y, h, yaw, s) local o = { key = key, model = model, x = x, y = y, h = h or 0, yaw = yaw or 0, s = s or 1 }; it[#it + 1] = o; return o end
    local function walker(key, model, o, moving, s, sit)
        local hop = moving and abs(sin(now * pi * 5)) * .18 or 0
        add(key, model, o.x, o.y, hop, (moving and not sit) and -55 * (o.face or 1) or 0, s)
    end
    R3.wide = A.wide()
    local fx, fy, reach = R3.fx, R3.fy, 1 / R3.zoom
    local function near(x, y, m) return abs(x - fx) < (.66 + (m or 0)) * reach and abs(y - fy) < (.8 + (m or 0)) * reach end
    -- the evening: the lamps come on one by one after opening (openT), the light turns through dusk to night (nightK)
    local dt = clamp(now - (V.fxAt or now), 0, .1); V.fxAt = now
    V.openT = clamp((V.openT or 0) + (S.open and dt or -dt * 1.6), 0, 3)
    V.nightK = clamp((V.nightK or 0) + (S.open and dt or -dt) / 2.6, 0, 1)
    if R3.Night then R3.Night(V.nightK) end
    local lamp = R3.lamp or 0
    local function lit(i) return clamp((V.openT - i * .045) * 3, 0, 1) end
    local glowN = 0
    local function glow(x, y, k)
        if lamp <= .02 or k <= .02 or not near(x, y, .1) then return end
        glowN = glowN + 1
        local d = 2 * (.8 + 1.1 * k) * (.55 + .45 * lamp)
        local o = add("gl" .. glowN, "fx_glow", x, y, .03 + glowN * .0004, 0, 1); o.sx, o.sz, o.raw = d, d, true
    end
    if V.land then
        for _, o in ipairs(V.land) do
            local lm = LANDMODEL[o.k]
            if lm and not (S.cut and S.cut[tostring(o.id)]) and near(o.x, o.y) then
                add("o" .. o.id, lm[1], o.x, o.y, 0, o.w and (o.id * 47 % 360) or (o.f and 180 or 0), (o.s or 1) * lm[2])
                if o.k == "pot" then glow(o.x, o.y, 1.2) end
            end
        end
    end
    -- the forest round the land and the cove's far shore
    for i, r in ipairs(RING) do if near(r[1], r[2], .12) then add("r" .. i, r[5] == 1 and "tree_round_lite" or "tree_pine_lite", r[1], r[2], 0, r[4], r[3]) end end
    for i, c in ipairs(SCENERY) do
        local x, y = (c[2] + 16) / 32, (c[3] + 11.75) / 23.5
        if near(x, y, .3) then add("sc" .. i, c[1], x, y, 0, c[4], c[5]) end
    end
    -- string lights and lantern posts
    for i, p in ipairs(POSTS) do add("ps" .. i, "post_string", p[1], p[2]) end
    for i, p in ipairs(LAMPS) do
        if near(p[1], p[2]) then add("pl" .. i, "post_lantern", p[1], p[2]); glow(p[1] + .008, p[2], p[3] == 1 and lit(i * 3) or 1) end
    end
    local bulbsOn = V.openT > .15 and lamp > .05
    if R3.Show then R3.Show("HF3D_bulbs_on", bulbsOn); R3.Show("HF3D_bulbs", not bulbsOn) end
    if bulbsOn then for i = 2, #BULBS, 3 do glow(BULBS[i][1], BULBS[i][2], .8 * lit(i)) end end
    glow(.455, .31, .9); glow(.545, .31, .9); glow(cat.x, cat.y, .55)
    for id, pl in pairs(C.plots) do
        if id == "workshop" then
            local w = add("workshop", S.builds.workshop and "workshop" or "workshop_ruin", pl.x, pl.y + 10 / H, S.builds.workshop and 0 or -.25)
            if S.builds.workshop then glow(pl.x, pl.y + .07, .8) else w.tilt = 4 end
        elseif S.builds[id] then
            add("b_" .. id, id == "campfire" and "bigfire" or id, pl.x, pl.y, 0, 0, id == "campfire" and .74 or 1)
            local e = add("bp_" .. id, "tile_plot", pl.x, pl.y - 34 / H, .012); e.raw = true
            glow(pl.x, pl.y, GLOWS[id] or .4)
        end
    end
    add("counter", "counter", .5, .365)
    if A.peddler() then add("market", "market", C.peddler.x, C.peddler.y); glow(C.peddler.x, C.peddler.y, .8) end
    for i, t in ipairs(S.tables) do
        if not (V.place and (V.place.i == i or V.place.table == i)) then add("t" .. i, "table", t.x, t.y); if V.openT > 0 then glow(t.x, t.y, .5 * lit(i * 4)) end end
    end
    for _, q in ipairs(S.placed or {}) do
        if not (V.place and V.place.id == q.id) then
            local pm = A.modelOf(q.type); add("q" .. q.id, pm[1], q.x, q.y, 0, 0, pm[2])
            local b = C.bld and C.bld[q.type]
            if b and not b.own then local e = add("qp" .. q.id, "tile_plot", q.x, q.y - 34 / H, .012); e.raw = true end
            if GLOWS[q.type] then glow(q.x, q.y, GLOWS[q.type]) elseif b then glow(q.x, q.y + .04, .4) end
        end
    end
    -- placing: the thing in hand on its patch of ground (green where it can stand, red where it cannot), the grid round
    -- it and the zone it may stand in; choosing a thing to move rings them all
    local P = V.place
    if P and not P.pick and P.x then
        local ty = P.type or "table"; local pm = A.modelOf(ty); add("place", pm[1], P.x, P.y, .15, 0, pm[2])
        local f = A.footOf(ty)
        local d = add("pdisc", P.ok == false and "fx_no" or "fx_ok", P.x, P.y + 4 / H, .05); d.sx, d.sz, d.raw = 2 * (f[1] * W + 12) * 32 / W, 2 * (f[2] * H * .6 + 10) * 23.5 / H, true
        local g = add("pgrid", "fx_grid", P.x, P.y, .04); g.sx, g.sz, g.raw = 12 * 32 * 32 / W, 8 * 32 * 23.5 / H, true
        local def = ty == "table" and C.tableDef or (C.bld and C.bld[ty])
        local zn = def and def.zone
        local r = zn == "beach" and { .68, .16, .87, 1.66 } or (zn == "hall" and { .22, .42, .68, .88 } or nil)
        if r then local z = add("pzone", "fx_zone", (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, .035); z.sx, z.sz, z.raw = (r[3] - r[1]) * 32, (r[4] - r[2]) * 23.5, true end
    elseif P and P.pick then
        local n = 0
        local function ring(x, y, ty)
            if not near(x, y) then return end
            n = n + 1; local f = A.footOf(ty)
            local o = add("rg" .. n, "fx_ring", x, y + 4 / H, .05); o.sx, o.sz, o.raw = 2 * (f[1] * W + 10) * 32 / W, 2 * (f[2] * H * .6 + 8) * 23.5 / H, true
        end
        for _, q in ipairs(S.placed or {}) do ring(q.x, q.y, q.type) end
        for _, t in ipairs(S.tables) do ring(t.x, t.y, "table") end
    end
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v then local sit = g.state == "sit" or g.state == "eat"; walker("g" .. g.id, "penguin", v, not sit, 1, sit) end
    end
    walker("cat", "cat", cat, cat.path ~= nil, 1)
    if A.coop() then walker("pal", "cat", pal, cat.path ~= nil, .8) end
    for id, o in pairs(peers) do walker("p" .. tostring(id), "cat", o, o.walking, .92) end
    R3.Sync(it)
end
'@
if ($m.Success) { $t = $t.Substring(0, $m.Index) + ($view -replace "`r?`n", $nl) + $t.Substring($m.Index + $m.Length) }

# the evening is the 3D view's own light now; the blue veil stays only where the light cannot be set
Rep '        V.nightK = clamp((V.nightK or 0) + (S.open and 1 or -1) * .02, 0, 1)
        if V.nightK > 0 then G.rect(0, 0, W, H, string.format("#0b1838%02x", floor(V.nightK * 110))) end' '        if not R3.lit and (V.nightK or 0) > 0 then G.rect(0, 0, W, H, string.format("#0b1838%02x", floor(V.nightK * 110))) end'
Rep '        G.ell(x, y, 80, 40, p.ok == true and "#5fe07a99" or (p.ok == false and "#ff6a5a99" or "#ffffff55"))' '        if not R3 then G.ell(x, y, 80, 40, p.ok == true and "#5fe07a99" or (p.ok == false and "#ff6a5a99" or "#ffffff55")) end'
# little life (prototype stepLife): fireflies after dark over the camp, leaves drifting down all the time. Drawn on the
# stage at the places their points of the land have on the screen.
Rep '-- ---- drawing the map ----
function A.drawMap()' @'
local LIFE = nil
local LEAFC = { "#7cc04a", "#9ad05a", "#e8c050", "#e8904a", "#5fa83a", "#f2a6c0" }
function A.life()
    if not (R3 and R3.on) then return end
    if not LIFE then
        LIFE = { fly = {}, leaf = {}, at = now }
        for i = 1, 40 do LIFE.fly[i] = { x = -.6 + 1.45 * engineRandom(), y = .12 + 1.38 * engineRandom(), p = engineRandom() * 9 } end
        for i = 1, 30 do LIFE.leaf[i] = { c = LEAFC[i % 6 + 1] } end
    end
    local dt = clamp(now - LIFE.at, 0, .1); LIFE.at = now
    local a = clamp(((R3.lamp or 0) - .3) / .7, 0, 1)
    if a > 0 then
        local c1, c2 = string.format("#fff09a%02x", floor(a * 235)), string.format("#fff09a%02x", floor(a * 50))
        for _, f in ipairs(LIFE.fly) do
            local fx, fy = f.x + sin(now * .4 + f.p) * .0375, f.y + cos(now * .33 + f.p) * .051
            if abs(fx - R3.fx) < .6 / R3.zoom and abs(fy - R3.fy) < .7 / R3.zoom then
                local x, y = A.px(fx, fy, .9 + .5 * sin(now * .7 + f.p * 2)); local k = .6 + .4 * sin(now * 3 + f.p * 3)
                G.circ(x, y, 8 * k, c2); G.circ(x, y, 3 * k, c1)
            end
        end
    end
    for _, s in ipairs(LIFE.leaf) do
        if s.h == nil or (s.h <= .03 and now - s.rest > 3) or abs(s.x - R3.fx) > .7 / R3.zoom then
            s.x = R3.fx + (engineRandom() - .5) / R3.zoom; s.y = R3.fy + (engineRandom() - .55) * .9 / R3.zoom
            s.h = s.h == nil and (.2 + engineRandom() * 6.8) or (4.5 + engineRandom() * 3); s.v = .35 + engineRandom() * .35; s.p = engineRandom() * 9
        end
        if s.h > .03 then
            s.h = max(.03, s.h - s.v * dt); s.x = s.x + (.25 + .5 * sin(now * 1.3 + s.p)) * dt / 32; s.y = s.y + .3 * cos(now * 1.1 + s.p) * dt / 23.5
            if s.h <= .03 then s.rest = now end
        end
        local x, y = A.px(s.x, s.y, s.h); local turn = s.h > .03 and abs(sin(now * 2.2 + s.p)) or .5
        G.ell(x, y, 5.5, 1.2 + 3 * turn, s.c)
    end
end

-- ---- drawing the map ----
function A.drawMap()
'@
Rep '        if not R3.lit and (V.nightK or 0) > 0 then G.rect(0, 0, W, H, string.format("#0b1838%02x", floor(V.nightK * 110))) end' '        if not R3.lit and (V.nightK or 0) > 0 then G.rect(0, 0, W, H, string.format("#0b1838%02x", floor(V.nightK * 110))) end
        A.life()'
# a tour for looking at the camp without a finger (Scene marker FM_Demo_look): the ruin, the cove, the forest, placing, picking, night
Rep '        B.steps = B.steps or (A.v2() and B.scriptV2() or B.script())' '        B.steps = B.steps or (V.demoLook and B.scriptLook() or (A.v2() and B.scriptV2() or B.script()))'
Rep '    for _, g in ipairs({ "single", "duo", "multi" }) do pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g; if g == "single" then V.demo = true end end end) end' @'
    for _, g in ipairs({ "single", "duo", "multi" }) do pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g; if g == "single" then V.demo = true end end end) end
    pcall(function() if this.serviceApi.world:Find("FM_Demo_look", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoLook = true end end)
'@
Rep 'function B.scriptV2()' @'
function B.scriptLook()
    local function wait(n) return function() return now - B.at > n end end
    return {
        { function() A.cheat("tut"); A.cheat("mats"); A.cheat("coins", { n = 1000 }) end, function() return not A.guideOn() and S.coins >= 1000 end, "the guide is skipped" },
        { nil, wait(7), "look 1: the camp by day, the workshop in ruins" },
        { function() R3.Look(.72, .45, .7); R3.Clamp() end, wait(7), "look 2: the cove" },
        { function() R3.Look(-.2, 1.1, .6); R3.Clamp() end, wait(7), "look 3: the forest" },
        { function() R3.Look(.5, .5, 1); A.cheat("lumber"); A.cheat("rep", { n = 150 }); A.putStart("clambed"); A.putAt(.45, .62) end, wait(7), "look 4: placing where it cannot stand" },
        { function() A.putAt(.75, .62) end, wait(7), "look 5: placing where it can stand" },
        { function() V.place = { pick = true } end, wait(7), "look 6: choosing a thing to move" },
        { function() V.place = nil; A.pointer("down", W - 110, H - 50, 97) end, wait(12), "look 7: night" } }
end
function B.scriptV2()
'@
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
