# 2026-11-23 (after patch_turn.ps1): the forest stands as ready-made pieces instead of a tree an Entity, the mouse wheel
# zooms, and the buttons at the right edge (+ - < > front) are gone. Patches FMClient.lua and FMView3D.lua in -Dir in place.
param([string]$Dir, [string]$Forest)
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $script:nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $script:nl))
}
function Open([string]$name) { $script:path = Join-Path $Dir $name; $script:t = [IO.File]::ReadAllText($script:path); $script:nl = if ($script:t.Contains("`r`n")) { "`r`n" } else { "`n" } }
function Close() { if ($script:fail) { "FAILED $($script:fail) in $script:path"; exit 1 }; [IO.File]::WriteAllText($script:path, $script:t, (New-Object Text.UTF8Encoding($false))) }

Open 'FMView3D.lua'
Rep 'local sunE, sun, env = nil, nil, nil' 'local sunE, sun, env = nil, nil, nil
local wheelCam = nil    -- the Scene''s PlayerCameraController, kept only to hear the mouse wheel (see OnUpdate)
local WHEEL0 = 12       -- the distance it is put back to after every turn of the wheel'
Rep '    sunE = find("Light")' '    -- The mouse wheel: no input API hands it to Lua, but the provided PlayerCameraController changes its own target
    -- distance on wheel input (docs: SetZoomSpeed "wheel and pinch"). It is not the camera shown here, so its distance
    -- is free to be the wheel''s meter: read every frame and put back.
    pcall(function() wheelCam = world:Find("PlayerCamera", typeof(sg.PlayerCameraController)) end)
    if wheelCam then
        local okW, why = pcall(function() wheelCam:SetDistanceRange(2, 22); wheelCam:SetDistanceImmediate(WHEEL0) end)
        if not okW then log("wheel meter off: " .. tostring(why)); wheelCam = nil end
    end
    sunE = find("Light")'
Rep '    camD = d
    if M.yawTo then' '    camD = d
    if wheelCam then
        local okW, t = pcall(function() return wheelCam:GetTargetDistance() end)
        if okW and t and math.abs(t - WHEEL0) > .001 then
            -- not while two fingers pinch (the game zooms by them itself) or a window is open
            if (M.fingers or 0) < 2 and not M.noWheel then
                M.ZoomBy(math.exp((WHEEL0 - t) * M.wheelK))
                if not M.wheelSeen then M.wheelSeen = true; log("wheel moved the meter by " .. tostring(t - WHEEL0)) end
            end
            pcall(function() wheelCam:SetDistanceImmediate(WHEEL0) end)
        end
    end
    if M.yawTo then'
Rep 'local M = { on = false, cam = nil, zoom = 1, fx = .5, fy = .5, yaw = 0, elev = ELEV, made = 0, live = 0, lamp = 0 }' 'local M = { on = false, cam = nil, zoom = 1, fx = .5, fy = .5, yaw = 0, elev = ELEV, made = 0, live = 0, lamp = 0, wheelK = .15 }'
Close

Open 'FMClient.lua'
$line = [string](@(Get-Content $Forest | Where-Object { $_ -like 'local FOREST = *' })[0])
$m = [regex]::Matches($script:t, '(?m)^local RING = \{.*$'); if ($m.Count -ne 1 -or -not $line) { "RING MISMATCH"; exit 1 }
$head = "-- The forest stands as ready-made pieces, not a tree an Entity (output/tools/models/bake_scene.ps1 -Only forest): n = the`n-- forest things of the land, chunks = pieces HF3D_fc_<i> in the Scene, of[land id] = the piece a thing is part of (0: none).`n-- The trees round the land (HF3D_ring_<i>) are only scenery and always there.`n"
$script:t = $script:t.Remove($m[0].Index, $m[0].Length).Insert($m[0].Index, ($head -replace "`n", $script:nl) + $line.TrimEnd())
Rep 'function A.wide() return V.gm == "single" or V.gm == "multi" end' 'function A.wide() return V.gm == "single" or V.gm == "multi" end
-- Which pieces of the forest stand whole: a piece one of whose trees or bushes was cut is hidden, and what is left of it
-- stands one by one. nil when this camp has no such forest (the one-screen camp, or a land the pieces were not made from).
function A.forestWhole()
    if V.forestOf ~= V.land then
        V.forestOf = V.land; local n = 0
        for _, o in ipairs(V.land or {}) do if o.g then n = n + 1 end end
        V.forestOk = n == FOREST.n
    end
    local whole = nil
    if V.land and V.forestOk then
        whole = {}; for c = 1, FOREST.chunks do whole[c] = true end
        for k in pairs(S and S.cut or {}) do local c = FOREST.of[tonumber(k)]; if c and c > 0 then whole[c] = false end end
    end
    if R3 and R3.Show then for c = 1, FOREST.chunks do R3.Show("HF3D_fc_" .. c, whole ~= nil and whole[c] == true) end end
    return whole
end'
Rep '    -- a tall tree standing between the camera and the middle of the view would cover the camp: it is left out
    local function covers(x, y)
        local dx, dz = (x - fx) * 32, (fy - y) * 23.5
        return dx * syw + dz * cyw < -9 and abs(dx * cyw - dz * syw) < 10
    end
' '    local whole = A.forestWhole()
    local fingers = 0; for _ in pairs(V.touch or {}) do fingers = fingers + 1 end
    R3.fingers = fingers; R3.noWheel = (V.panel or V.sheet) and true or false
'
Rep 'if lm and not (S.cut and S.cut[tostring(o.id)]) and near(o.x, o.y) and not (o.g and o.k:sub(1, 1) == "t" and covers(o.x, o.y)) then' 'if lm and not (S.cut and S.cut[tostring(o.id)]) and not (whole and whole[FOREST.of[o.id] or 0]) and near(o.x, o.y) then'
Rep '    -- the forest round the land and the cove''s far shore
    for i, r in ipairs(RING) do if near(r[1], r[2], .12) and not covers(r[1], r[2]) then add("r" .. i, r[5] == 1 and "tree_round_lite" or "tree_pine_lite", r[1], r[2], 0, r[4], r[3]) end end
' '    -- the cove''s far shore
'
Rep '    if R3 then
        G.button(W - 70, 150, 50, 44, "+", function() R3.ZoomBy(1.2) end, true, "dark", 0, 24)
        G.button(W - 70, 200, 50, 44, "-", function() R3.ZoomBy(1 / 1.2) end, true, "dark", 0, 24)
        -- turning the view (prototype: Q / E and a right-button drag; here buttons, Q / E and a two-finger twist)
        if R3.Turn then
            G.button(W - 70, 262, 50, 44, "<", function() R3.Turn(-20.6, 0, true) end, true, "dark", 0, 24)
            G.button(W - 70, 312, 50, 44, ">", function() R3.Turn(20.6, 0, true) end, true, "dark", 0, 24)
            if R3.Turned() then G.button(W - 80, 362, 70, 36, "정면", function() R3.Face(0) end, true, "ghost", 0, 14) end
        end
    end
' '    -- no buttons for the view (2026-11-23): the mouse wheel or two fingers pinching zoom, Q / E or two fingers
    -- turning round each other turn it
'
Rep '        R3.Look(.5 + sin(now * .12) * .03, .5, 1); if R3.Face then R3.Face(0) end' '        R3.Look(.5 + sin(now * .12) * .03, .5, 1); if R3.Face then R3.Face(0) end
        R3.noWheel = true; A.forestWhole()'
Close
"patched ok"
