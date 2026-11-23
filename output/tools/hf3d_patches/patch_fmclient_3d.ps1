# Applies the stage-1 (3D camp) edits to a dump of FMClient.lua. Every replacement must match exactly once.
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
# helpers, in front of "actions on the map"
Rep '-- ---- actions on the map ----' @'
-- ---- 3D camp (2026-11-22, HealingForest3D): when the Scene has the 3D view (FMView3D, reached through the global
-- HF3D_VIEW) the camp is drawn there and this stage only carries what floats over it (bubbles, icons, badges, HUD).
-- A.px turns a land point (x, y) at height h into a stage point; without the 3D view it is the old flat picture.
-- The helpers below give the stage point of each thing that is drawn and pressed, so both use the same place. ----
local R3 = nil
function A.px(x, y, h)
    if not R3 then return x * W, y * H end
    local s = R3.Screen(R3.World(x, y, h or 0))
    local l = this.Root.rectTransform:ScreenToLocalPoint(s)
    return l.x / G.k + W / 2, H / 2 - l.y / G.k
end
function A.spotAt(s) if R3 then return A.px(s.x, s.y, 1.6) end; return s.x * W, s.y * H end
function A.bubbleAt(v) if R3 then local x, y = A.px(v.x, v.y, 2.7); return x + 34, y - 24 end; return v.x * W + 52, v.y * H - 62 end
function A.bodyAt(v) if R3 then return A.px(v.x, v.y, 1) end; return v.x * W, v.y * H end
function A.tableAt(t) if R3 then local x, y = A.px(t.x, t.y, 1); return x, y + 30 end; return t.x * W, t.y * H end
function A.plotAt(pl) if R3 then return A.px(pl.x, pl.y, .5) end; return pl.x * W, pl.y * H end
-- the land point under the finger while a table is being placed (3D: the last real screen position of the pointer)
function A.landAt(x, y)
    if not R3 then return x / W, (y - 10) / H end
    if not V.raw then return nil end
    return R3.Ground(V.raw.x, V.raw.y)
end
-- what stands in the camp this frame, for the 3D view (FMView3D Sync)
function A.view3d()
    local it = {}
    local function add(key, model, x, y, h, yaw, s) it[#it + 1] = { key = key, model = model, x = x, y = y, h = h or 0, yaw = yaw or 0, s = s or 1 } end
    local function walker(key, model, o, moving, s, sit)
        local hop = moving and abs(sin(now * pi * 5)) * .18 or 0
        add(key, model, o.x, o.y, hop, (moving and not sit) and -55 * (o.face or 1) or 0, s)
    end
    for id, pl in pairs(C.plots) do
        if id == "workshop" then add("workshop", "workshop", pl.x, pl.y, 0, S.builds.workshop and 0 or 14, S.builds.workshop and 1 or .8)
        elseif S.builds[id] then add("b_" .. id, id == "campfire" and "bigfire" or id, pl.x, pl.y, 0, 0, id == "campfire" and .74 or 1) end
    end
    add("counter", "counter", .5, .365)
    if A.peddler() then add("market", "market", C.peddler.x, C.peddler.y) end
    for i, t in ipairs(S.tables) do if not (V.place and V.place.i == i) then add("t" .. i, "table", t.x, t.y) end end
    if V.place and not V.place.pick then add("place", "table", V.place.x, V.place.y, .15) end
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v then local sit = g.state == "sit" or g.state == "eat"; walker("g" .. g.id, "penguin", v, not sit, 1, sit) end
    end
    walker("cat", "cat", cat, cat.path ~= nil, 1)
    if A.coop() then walker("pal", "cat", pal, cat.path ~= nil, .8) end
    for id, o in pairs(peers) do walker("p" .. tostring(id), "cat", o, o.walking, .92) end
    R3.Sync(it)
end

-- ---- actions on the map ----
'@
# drawMap
Rep '    G.full("map")' '    if not R3 then G.full("map") end'
Rep '        G.spr("b_market", PED.x * W, PED.y * H, 150); G.spr("p_peddler", PED.x * W + 84, PED.y * H + 30, 100)
        G.pill(PED.x * W - 36, PED.y * H - 102, 72, 26, "#e8873ae6"); G.text("행상", PED.x * W, PED.y * H - 88, 17, "#ffffff", "center")' '        local mx, my = PED.x * W, PED.y * H
        if R3 then mx, my = A.px(PED.x, PED.y, 3.2); my = my + 95 else G.spr("b_market", mx, my, 150); G.spr("p_peddler", mx + 84, my + 30, 100) end
        G.pill(mx - 36, my - 102, 72, 26, "#e8873ae6"); G.text("행상", mx, my - 88, 17, "#ffffff", "center")'
Rep '    for id, pl in pairs(C.plots) do
        local x, y = pl.x * W, pl.y * H
        if id == "workshop"' '    for id, pl in pairs(R3 and {} or C.plots) do
        local x, y = pl.x * W, pl.y * H
        if id == "workshop"'
Rep '                G.spr(g.type .. (sit and "_sit" or ""), v.x * W, v.y * H + (sit and 0 or sin(now * 14) * 3), 92, v.face < 0)' '                if R3 then
                    -- every guest is the penguin model for now: the others are told apart by a name tag
                    if g.type ~= "penguin" then local nx, ny = A.px(v.x, v.y, 2.2); G.pill(nx - 26, ny - 12, 52, 22, "#22382ccc"); G.text(g.type == "otter" and "수달" or "토끼", nx, ny, 14, "#fff3d6", "center") end
                else G.spr(g.type .. (sit and "_sit" or ""), v.x * W, v.y * H + (sit and 0 or sin(now * 14) * 3), 92, v.face < 0) end'
Rep '    actors[#actors + 1] = { y = cat.y, fn = function()
        local walking' '    actors[#actors + 1] = { y = cat.y, fn = function()
        if R3 then if cat.carry then local cx, cy = A.px(cat.x, cat.y, 2.7); G.circ(cx, cy, 16, "#ffffff"); G.circ(cx, cy, 12, "#e8873a") end; return end
        local walking'
Rep '            G.spr("otter", pal.x * W, pal.y * H + (cat.path and sin(now * 16 + 1) * 3 or 0), 96, pal.face < 0)
            G.pill(pal.x * W - 30, pal.y * H - 74, 60, 24, "#2f6d8fe6"); G.text("동료", pal.x * W, pal.y * H - 61, 16, "#ffffff", "center")' '            local qx, qy = pal.x * W, pal.y * H
            if R3 then qx, qy = A.px(pal.x, pal.y, 2); qy = qy + 61 else G.spr("otter", qx, qy + (cat.path and sin(now * 16 + 1) * 3 or 0), 96, pal.face < 0) end
            G.pill(qx - 30, qy - 74, 60, 24, "#2f6d8fe6"); G.text("동료", qx, qy - 61, 16, "#ffffff", "center")'
Rep '            local hop = o.walking and abs(sin(now * pi * 5)) or 0; local gx, gy = o.x * W, o.y * H
            G.ell(' '            local hop = o.walking and abs(sin(now * pi * 5)) or 0; local gx, gy = o.x * W, o.y * H
            if R3 then gx, gy = A.px(o.x, o.y, 2.3); G.pill(gx - 30, gy - 12, 60, 24, "#b0562ee6"); G.text("친구", gx, gy + 1, 16, "#ffffff", "center"); return end
            G.ell('
Rep '                G.spr("p_table", t.x * W, t.y * H + 8, 150)' '                if not R3 then G.spr("p_table", t.x * W, t.y * H + 8, 150) end'
Rep '                    local x, y, bob = t.x * W, t.y * H, sin(now * 6) * 3' '                    local x, y = A.tableAt(t); local bob = sin(now * 6) * 3'
Rep '                if V.place and V.place.pick then G.ringE(t.x * W, t.y * H + 20, 84, 40, "#ffd84a") end' '                if V.place and V.place.pick then local rx, ry = A.tableAt(t); G.ringE(rx, ry + 20, 84, 40, "#ffd84a") end'
Rep '    actors[#actors + 1] = { y = .33, fn = function() G.spr("p_counter", W * .5, H * .36, 200) end }' '    if not R3 then actors[#actors + 1] = { y = .33, fn = function() G.spr("p_counter", W * .5, H * .36, 200) end } end'
Rep '        for i = 1, n do G.circ((cat.x + dx * i / n) * W, (cat.y + dy * i / n) * H + 44, 5, "#ffffffcc") end' '        for i = 1, n do
            if R3 then local qx, qy = A.px(cat.x + dx * i / n, cat.y + dy * i / n, .05); G.circ(qx, qy, 5, "#ffffffcc")
            else G.circ((cat.x + dx * i / n) * W, (cat.y + dy * i / n) * H + 44, 5, "#ffffffcc") end
        end'
Rep '            local bx, by = v.x * W + 52, v.y * H - 62; local f = clamp(g.wait / g.wait0, 0, 1)' '            local bx, by = A.bubbleAt(v); local f = clamp(g.wait / g.wait0, 0, 1)'
Rep '"음…" or "별로예요…")), v.x * W + 40, v.y * H - 58, 22, "#ffffff", "left", 200)' '"음…" or "별로예요…")), (A.bubbleAt(v)) - 12, select(2, A.bubbleAt(v)) + 4, 22, "#ffffff", "left", 200)'
Rep '            G.alpha = .3; G.circ(s.x * W, s.y * H, 36, "#b9b09a"); G.icon(s.icon, s.x * W, s.y * H, 60); G.alpha = 1' '            local gx, gy = A.spotAt(s); G.alpha = .3; G.circ(gx, gy, 36, "#b9b09a"); G.icon(s.icon, gx, gy, 60); G.alpha = 1'
Rep '            local x, y = s.x * W, s.y * H; local pulse = 1 + .04 * sin(now * 3 + s.x * 9)' '            local x, y = A.spotAt(s); local pulse = 1 + .04 * sin(now * 3 + s.x * 9)'
Rep '        local x, y = W * .5 + (i - 1 - (#S.plates - 1) / 2) * 62, H * .335' '        local x, y = W * .5 + (i - 1 - (#S.plates - 1) / 2) * 62, H * .335
        if R3 then local cx, cy = A.px(.5, .365, 3.1); x, y = cx + (i - 1 - (#S.plates - 1) / 2) * 62, cy end'
# placement
Rep '                if hypot(x - t.x * W, y - (t.y * H + 10)) < 80 then' '                local tx, ty = A.tableAt(t)
                if hypot(x - tx, y - (ty + 10)) < 80 then'
Rep '    p.x, p.y = A.snap(x / W, (y - 10) / H)' '    local lx, ly = A.landAt(x, y)
    if lx then p.x, p.y = A.snap(lx, ly) end'
Rep '        for c = 0, g.cols do local x = (g.x0 + (c - .5) * g.dx) * W; G.line(x, (g.y0 - .5 * g.dy) * H + 20, x, (g.y0 + (g.rows - .5) * g.dy) * H + 20, "#ffffff66", 2) end
        for r = 0, g.rows do local y = (g.y0 + (r - .5) * g.dy) * H + 20; G.line((g.x0 - .5 * g.dx) * W, y, (g.x0 + (g.cols - .5) * g.dx) * W, y, "#ffffff66", 2) end
        local ok = A.placeOk(p.x, p.y, p.i); local x, y = p.x * W, p.y * H
        G.ell(x, y + 20, 92, 46, ok and "#5fe07a99" or "#ff6a5a99"); G.spr("p_table", x, y + 8, 150, false, 0, .8)' '        local off = R3 and 0 or 20
        for c = 0, g.cols do local gx = g.x0 + (c - .5) * g.dx; local x1, y1 = A.px(gx, g.y0 - .5 * g.dy); local x2, y2 = A.px(gx, g.y0 + (g.rows - .5) * g.dy); G.line(x1, y1 + off, x2, y2 + off, "#ffffff66", 2) end
        for r = 0, g.rows do local gy = g.y0 + (r - .5) * g.dy; local x1, y1 = A.px(g.x0 - .5 * g.dx, gy); local x2, y2 = A.px(g.x0 + (g.cols - .5) * g.dx, gy); G.line(x1, y1 + off, x2, y2 + off, "#ffffff66", 2) end
        local ok = A.placeOk(p.x, p.y, p.i); local x, y = A.px(p.x, p.y)
        G.ell(x, y + off, 92, 46, ok and "#5fe07a99" or "#ff6a5a99"); if not R3 then G.spr("p_table", x, y + 8, 150, false, 0, .8) end'
# guide arrow: the helpers give the place of the thing itself, so the arrow sits on what is to be pressed
Rep '    if ax then G.arrow(3, ax * W, ay * H - 66 + bob, 62, "#5a3a22"); G.arrow(3, ax * W, ay * H - 68 + bob, 50, "#ffd84a") end' '    if ax then
        local gx, gy = ax * W, ay * H
        if R3 and not (step == 2 or step == 6) then gx, gy = A.px(ax, ay, step == 4 and 2.9 or 1.8) end
        G.arrow(3, gx, gy - 66 + bob, 62, "#5a3a22"); G.arrow(3, gx, gy - 68 + bob, 50, "#ffd84a")
    end'
# pointer
Rep '    for i, t in ipairs(S.tables) do if t.dirty and hypot(x - t.x * W, y - (t.y * H - 10)) < 72 then' '    for i, t in ipairs(S.tables) do local tx, ty = A.tableAt(t); if t.dirty and hypot(x - tx, y - (ty - 10)) < 72 then'
Rep '        if v and g.state == "sit" and (hypot(x - (v.x * W + 52), y - (v.y * H - 62)) < 50 or hypot(x - v.x * W, y - v.y * H) < 50) then' '        local ux, uy, vx, vy; if v then ux, uy = A.bubbleAt(v); vx, vy = A.bodyAt(v) end
        if v and g.state == "sit" and (hypot(x - ux, y - uy) < 50 or hypot(x - vx, y - vy) < 50) then'
Rep '    for _, s in ipairs(C.spots) do if A.spotOn(s) then local d = hypot(x - s.x * W, y - s.y * H); if d < bd then bd = d; best = s end end end' '    for _, s in ipairs(C.spots) do if A.spotOn(s) then local gx, gy = A.spotAt(s); local d = hypot(x - gx, y - gy); if d < bd then bd = d; best = s end end end'
Rep '    if A.peddler() and hypot(x - PED.x * W, y - PED.y * H) < 85 and not V.lock then' '    local kx, ky = A.plotAt(PED)
    if A.peddler() and hypot(x - kx, y - ky) < 85 and not V.lock then'
Rep '        if id2 ~= "workshop" and not S.builds[id2] and hypot(x - pl.x * W, y - pl.y * H) < 90 then' '        local ox, oy = A.plotAt(pl)
        if id2 ~= "workshop" and not S.builds[id2] and hypot(x - ox, y - oy) < 90 then'
Rep '    local point = this.Root.rectTransform:ScreenToLocalPoint(position)' '    V.raw = position
    local point = this.Root.rectTransform:ScreenToLocalPoint(position)'
# the self-test presses where things are drawn
Rep 'if v and g.state == "sit" then A.pointer("down", v.x * W + 52, v.y * H - 62, 97); break end' 'if v and g.state == "sit" then local ux, uy = A.bubbleAt(v); A.pointer("down", ux, uy, 97); break end'
Rep '{ function() A.pointer("down", S.tables[1].x * W, S.tables[1].y * H - 10, 97) end' '{ function() local tx, ty = A.tableAt(S.tables[1]); A.pointer("down", tx, ty - 10, 97) end'
# frame: pick up the 3D view, hand it the camp
Rep '    A.report(dt)
    NETRNG.vis = 1' '    A.report(dt)
    if not R3 then local v3 = rawget(_G, "HF3D_VIEW"); if v3 and v3.on then
        R3 = v3; this.scriptObject:Log("[FM] 3D view on")
        -- the backdrop of the stage goes clear so the camp shows through
        pcall(function() local found, raw = this.Root:GetComponentByType(typeof(sg.UI.RawImage)); if found then raw.color = sg.Color.New(0, 0, 0, 0) end end)
    end end
    if R3 then local ok3, why3 = pcall(A.view3d); if not ok3 and V.err3 ~= why3 then V.err3 = why3; this.scriptObject:Log("[FM] VIEW3D_ERROR " .. tostring(why3)) end end
    NETRNG.vis = 1'
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $script:t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
