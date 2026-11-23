# Stage 3/4 groundwork (the wide land: trees and props, looking around) on top of the stage-2 output.
param([string]$In, [string]$Out)
$t = [IO.File]::ReadAllText($In)
$nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $nl))
}
# the land arrives once, with the config
Rep '    if m.cfg then C = ints(m.cfg) end' '    if m.cfg then C = ints(m.cfg) end
    if m.land then V.land = ints(m.land) elseif m.cfg and m.s then V.land = nil end'
Rep '        S = nil; V.menu = m.menu; V.gm = nil;' '        S = nil; V.land = nil; V.pan = nil; V.menu = m.menu; V.gm = nil;'
# what stands on the land goes to the 3D view: only what is near the middle of the view (clones are made a few a frame)
Rep '    for id, pl in pairs(C.plots) do
        if id == "workshop" then add("workshop"' '    R3.wide = A.wide()
    if V.land then
        local fx, fy, reach = R3.fx, R3.fy, 1 / R3.zoom
        for _, o in ipairs(V.land) do
            local lm = LANDMODEL[o.k]
            if lm and not (S.cut and S.cut[tostring(o.id)]) and abs(o.x - fx) < .66 * reach and abs(o.y - fy) < .8 * reach then
                add("o" .. o.id, lm[1], o.x, o.y, 0, o.w and (o.id * 47 % 360) or (o.f and 180 or 0), (o.s or 1) * lm[2])
            end
        end
    end
    for id, pl in pairs(C.plots) do
        if id == "workshop" then add("workshop"'
Rep '-- what stands in the camp this frame, for the 3D view (FMView3D Sync)' '-- The wide land (single, multi): its trees, bushes and camp props come from the server once (V.land, FMRules Land).
-- kind -> { model, scale }. Wild trees and bushes are the engine''s provided props (light enough to stand by the
-- hundred); the cherry tree, the flower bush and the camp props are this game''s own models.
local LANDMODEL = { treeB = { "Tree_Oak", .62 }, treeC = { "Tree_Pine_L", .66 }, sakuraB = { "tree_cherry", 2.5 }, sakuraC = { "tree_cherry", 2.5 },
    bush = { "Bush_Round_L", 1 }, bushD = { "Bush_Round_L", 1.25 }, bushL = { "bush_flower", 1.35 },
    tent = { "tent", 1 }, pot = { "bigfire", .72 }, logA = { "logbench", 1.5 }, logB = { "logbench", 1.5 }, rock1 = { "rock_big", 1.3 },
    rock2 = { "rock_group", 1.3 }, rock3 = { "rock_big", 1.8 }, sign = { "sign", .6 } }
function A.wide() return V.gm == "single" or V.gm == "multi" end
-- what stands in the camp this frame, for the 3D view (FMView3D Sync)'
# looking around: drag an empty place to move the view, two fingers to zoom; the + / - buttons do the same
Rep '    if V.place then A.placePointer(kind, x, y); return end
    if kind ~= "down" then return end' '    if V.place then A.placePointer(kind, x, y); return end
    if R3 and V.raw then
        V.touch = V.touch or {}
        if kind == "up" then
            V.touch[id] = nil; V.pinch = nil
            if V.pan and V.pan.id == id then V.pan = nil end
        elseif kind == "move" then
            local tp = V.touch[id]; if tp then tp.x, tp.y = x, y end
            local a, b; for _, q in pairs(V.touch) do if not a then a = q elseif not b then b = q end end
            if a and b then
                local d = hypot(a.x - b.x, a.y - b.y)
                if V.pinch and V.pinch > 20 and d > 20 then R3.ZoomBy(d / V.pinch) end
                V.pinch = d; V.pan = nil
            elseif V.pan and V.pan.id == id then
                if not V.pan.moved and hypot(x - V.pan.x, y - V.pan.y) > 10 then V.pan.moved = true end
                if V.pan.moved then R3.PanMove(V.raw.x, V.raw.y) end
            end
        end
    end
    if kind ~= "down" then return end
    if R3 and V.raw then V.touch[id] = { x = x, y = y } end'
Rep '        if id2 ~= "workshop" and not S.builds[id2] and hypot(x - ox, y - oy) < 90 then A.say("빈 터예요 · 목공소에서 " .. C.blueprints[id2].name .. "을(를) 지을 수 있어요"); return end
    end' '        if id2 ~= "workshop" and not S.builds[id2] and hypot(x - ox, y - oy) < 90 then A.say("빈 터예요 · 목공소에서 " .. C.blueprints[id2].name .. "을(를) 지을 수 있어요"); return end
    end
    -- nothing was pressed: the finger takes hold of the ground
    if R3 and V.raw then V.pan = { id = id, x = x, y = y }; R3.PanStart(V.raw.x, V.raw.y) end'
Rep '    G.button(848, 16, 76, 40, "메인", A.leave, A.canLeave(), "ghost", 0, 15)' '    G.button(848, 16, 76, 40, "메인", A.leave, A.canLeave(), "ghost", 0, 15)
    if R3 then
        G.button(W - 70, 150, 50, 44, "+", function() R3.ZoomBy(1.2) end, true, "dark", 0, 24)
        G.button(W - 70, 200, 50, 44, "-", function() R3.ZoomBy(1 / 1.2) end, true, "dark", 0, 24)
    end'
# the view goes with the cat when it walks out of the middle of the screen (wide land)
Rep '    if R3 then local ok3, why3 = pcall(A.view3d);' '    if R3 and A.wide() and cat.path and not V.pan then
        local cx, cy = A.px(cat.x, cat.y, 1)
        if cx < 280 or cx > W - 280 or cy < 230 or cy > H - 230 then R3.Follow(cat.x, cat.y, dt) end
    end
    if R3 then local ok3, why3 = pcall(A.view3d);'
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $script:t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
