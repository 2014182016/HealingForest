# 2026-11-23: a thinner forest of bigger trees (the camp was too heavy) and turning the camera (prototype R3.rotate).
# Patches FMRules.lua, FMClient.lua and FMView3D.lua found in -Dir (pulled copies) in place.
param([string]$Dir, [string]$Ring)
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $script:nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $script:nl))
}
function Open([string]$name) { $script:path = Join-Path $Dir $name; $script:t = [IO.File]::ReadAllText($script:path); $script:nl = if ($script:t.Contains("`r`n")) { "`r`n" } else { "`n" } }
function Close() { if ($script:fail) { "FAILED $($script:fail) in $script:path"; exit 1 }; [IO.File]::WriteAllText($script:path, $script:t, (New-Object Text.UTF8Encoding($false))) }

# ---- FMRules: the forest's rows stand further apart; each forest thing carries g, how much bigger it is drawn ----
Open 'FMRules.lua'
Rep '        landSeed = 20261121 }' '        landSeed = 20261121,
        -- the forest is thinner than the prototype''s and its trees bigger (2026-11-23: hundreds of trees were too heavy):
        -- dx, dy = the grid''s steps (the prototype: .06, .068), tree / bush = how much bigger a forest thing is drawn
        forest = { dx = .09, dy = .1, tree = 1.5, bush = 1.3 } }'
Rep '            local gx = -.9 + (row % 2) * .03' '            local gx = -.9 + (row % 2) * V.forest.dx / 2'
Rep '                    out[#out + 1] = { id = #out + 1, k = k, x = x, y = y, s = k:sub(1, 1) == "t" and rr(1.25, 1.75) or rr(.9, 1.2), f = f, w = true }' '                    local tree = k:sub(1, 1) == "t"
                    out[#out + 1] = { id = #out + 1, k = k, x = x, y = y, s = tree and rr(1.25, 1.75) or rr(.9, 1.2), f = f, w = true, g = tree and V.forest.tree or V.forest.bush }'
Rep '                gx = gx + .06' '                gx = gx + V.forest.dx'
Rep '            gy = gy + .068; row = row + 1' '            gy = gy + V.forest.dy; row = row + 1'
Rep '            local r = (V.landR[o.k] or .03) * o.s' '            local r = (V.landR[o.k] or .03) * o.s * (1 + ((o.g or 1) - 1) * .6)'
Rep '    -- of { id (its place in the array), k (kind), x, y, s (scale), f (flipped), w (a wild tree or bush that can be cleared) }.' '    -- of { id (its place in the array), k (kind), x, y, s (scale), f (flipped), w (a wild tree or bush that can be cleared),
    -- g (forest things only: how much bigger it is drawn than its kind) }.'
Close

# ---- FMView3D: turning and tilting, and what of the ground the camera sees ----
Open 'FMView3D.lua'
Rep 'local MAPW, MAPD, ELEV = 32, 23.5, 50' 'local MAPW, MAPD, ELEV = 32, 23.5, 50
local TILT = { 38, 64 }  -- how low and how high the camera may look from (prototype TILT)'
Rep 'function M.Look(x, y, zoom) M.fx, M.fy = x, y; if zoom then M.zoom = zoom end end' 'function M.Look(x, y, zoom) M.fx, M.fy = x, y; if zoom then M.zoom = zoom end end
-- turning (prototype R3.rotate): the camera goes round the focus by dyaw degrees (to the right when above 0) and
-- higher by delev degrees; ease: a step from a button or a key is taken smoothly
function M.Turn(dyaw, delev, ease)
    if ease then M.yawTo = (M.yawTo or M.yaw) + (dyaw or 0) else M.yaw = M.yaw + (dyaw or 0); M.yawTo = nil end
    local e = M.elev + (delev or 0)
    M.elev = e < TILT[1] and TILT[1] or (e > TILT[2] and TILT[2] or e)
end
-- the view from a given side (0 = from the front, as the camp is painted) and height
function M.Face(yaw, elev) M.yaw = yaw or 0; M.elev = elev or ELEV; M.yawTo = nil end
function M.Turned() return math.abs(((M.yawTo or M.yaw) + 180) % 360 - 180) > .5 or math.abs(M.elev - ELEV) > .5 end'
Rep '    camD = d
    local e, yw = math.rad(M.elev), math.rad(M.yaw)' '    camD = d
    if M.yawTo then
        M.yaw = M.yaw + (M.yawTo - M.yaw) * (1 - math.exp(-10 * deltaTime))
        if math.abs(M.yawTo - M.yaw) < .05 then M.yaw = (M.yawTo + 180) % 360 - 180; M.yawTo = nil end
    end
    local e, yw = math.rad(M.elev), math.rad(M.yaw)
    -- what of the ground is in sight, in the land''s units, for the game to leave out what stands outside: vb / va = how
    -- far behind and ahead of the focus (along the view), vk, vc = half the width at a point: vc + vk * (how far ahead)
    local dU, hf = d / U, math.rad(fov) / 2
    local hgt, bk, wide = dU * math.sin(e), dU * math.cos(e), math.tan(hf) * 2.1
    M.vb = bk - hgt / math.tan(math.min(e + hf, math.rad(89)))
    M.va = math.min(hgt / math.tan(math.max(e - hf, math.rad(7))) - bk, 44 / M.zoom)
    M.vk, M.vc = wide * math.cos(e), wide * dU'
Close

# ---- FMClient ----
Open 'FMClient.lua'
$ringLine = [string](@(Get-Content $Ring | Where-Object { $_ -like 'local RING = *' })[0])
$m = [regex]::Matches($script:t, '(?m)^local RING = \{.*$'); if ($m.Count -ne 1 -or -not $ringLine) { "RING MISMATCH"; exit 1 }
$script:t = $script:t.Remove($m[0].Index, $m[0].Length).Insert($m[0].Index, $ringLine.TrimEnd())
Rep '    local fx, fy, reach = R3.fx, R3.fy, 1 / R3.zoom
    local function near(x, y, m) return abs(x - fx) < (.66 + (m or 0)) * reach and abs(y - fy) < (.8 + (m or 0)) * reach end' '    -- only what the camera can see is handed over: a thing is in sight when it stands inside the piece of ground the
    -- view covers (FMView3D va / vb / vk / vc), whichever way the camera is turned
    local fx, fy = R3.fx, R3.fy
    local yw = math.rad(R3.yaw or 0); local cyw, syw = cos(yw), sin(yw)
    local va, vb, vk, vc = R3.va or 19, R3.vb or 19, R3.vk or 0, R3.vc or 21
    local function near(x, y, m)
        local dx, dz = (x - fx) * 32, (fy - y) * 23.5
        local ahead, side = dx * syw + dz * cyw, dx * cyw - dz * syw
        m = (m or 0) * 24
        return ahead > -vb - 5 - m and ahead < va + 3 + m and abs(side) < vc + vk * ahead + 4 + m
    end'
Rep '(o.id * 47 % 360) or (o.f and 180 or 0), (o.s or 1) * lm[2])' '(o.id * 47 % 360) or (o.f and 180 or 0), (o.s or 1) * (o.g or 1) * lm[2])'
Rep '            local qx, qy = A.px(o.x, o.y, 1.2 * (o.s or 1)); local d = hypot(x - qx, y - qy)' '            local qx, qy = A.px(o.x, o.y, 1.2 * (o.s or 1) * (o.g or 1)); local d = hypot(x - qx, y - qy)'
Rep '        G.button(W - 70, 200, 50, 44, "-", function() R3.ZoomBy(1 / 1.2) end, true, "dark", 0, 24)' '        G.button(W - 70, 200, 50, 44, "-", function() R3.ZoomBy(1 / 1.2) end, true, "dark", 0, 24)
        -- turning the view (prototype: Q / E and a right-button drag; here buttons, Q / E and a two-finger twist)
        if R3.Turn then
            G.button(W - 70, 262, 50, 44, "<", function() R3.Turn(-20.6, 0, true) end, true, "dark", 0, 24)
            G.button(W - 70, 312, 50, 44, ">", function() R3.Turn(20.6, 0, true) end, true, "dark", 0, 24)
            if R3.Turned() then G.button(W - 80, 362, 70, 36, "정면", function() R3.Face(0) end, true, "ghost", 0, 14) end
        end'
Rep '            V.touch[id] = nil; V.pinch = nil' '            V.touch[id] = nil; V.pinch = nil; V.twist = nil'
Rep '                if V.pinch and V.pinch > 20 and d > 20 then R3.ZoomBy(d / V.pinch) end
                V.pinch = d; V.pan = nil' '                if V.pinch and V.pinch > 20 and d > 20 then R3.ZoomBy(d / V.pinch) end
                -- two fingers turning round each other turn the view with them; moved up or down together they tilt it
                local ang, my = math.deg((math.atan2 or math.atan)(b.y - a.y, b.x - a.x)), (a.y + b.y) / 2
                if V.twist and R3.Turn and d > 40 then
                    local da = (ang - V.twist[1] + 180) % 360 - 180
                    if abs(da) < 30 then R3.Turn(-da, clamp((my - V.twist[2]) * .143, -6, 6)) end
                end
                V.twist = { ang, my }
                V.pinch = d; V.pan = nil'
Rep '    if R3 and V.raw then V.touch[id] = { x = x, y = y } end' '    if R3 and V.raw then V.touch[id] = { x = x, y = y }; V.twist = nil end'
Rep '    if action ~= "AdditionalAction4" or edge ~= sg.ButtonState.Press or not C.cheats or V.off then return end' '    -- Q and E turn the view (prototype). They are the keyboard keys of the Input Setting actions "StarExchange5" and
    -- "Action 2" (both were already there; nothing was added to the settings).
    if edge == sg.ButtonState.Press and (action == "StarExchange5" or action == "Action 2") then
        if R3 and R3.Turn and S and not V.off and not V.menu then R3.Turn(action == "Action 2" and 20.6 or -20.6, 0, true) end
        return
    end
    if action ~= "AdditionalAction4" or edge ~= sg.ButtonState.Press or not C.cheats or V.off then return end'
Rep '        R3.Look(.5 + sin(now * .12) * .03, .5, 1)' '        R3.Look(.5 + sin(now * .12) * .03, .5, 1); if R3.Face then R3.Face(0) end'
Rep '        { function() R3.Look(.5, .5, 1); A.cheat("lumber"); A.cheat("rep", { n = 150 }); A.putStart("clambed"); A.putAt(.45, .62) end, wait(7), "look 4: placing where it cannot stand" },' '        { function() R3.Look(.5, .5, 1); R3.Turn(61.8, 0, true) end, wait(7), "look 3b: turned to the right" },
        { function() R3.Turn(118.2, -12, true) end, wait(7), "look 3c: from behind, low" },
        { function() R3.Look(.2, 1.2, .8); R3.Clamp() end, wait(7), "look 3d: the forest from behind" },
        { function() R3.Face(0); R3.Look(.5, .5, 1); A.cheat("lumber"); A.cheat("rep", { n = 150 }); A.putStart("clambed"); A.putAt(.45, .62) end, wait(7), "look 4: placing where it cannot stand" },'
Close
"patched ok"
