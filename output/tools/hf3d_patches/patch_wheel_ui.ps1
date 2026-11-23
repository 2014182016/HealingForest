# 2026-11-23 (after patch_forest_wheel.ps1): the wheel is heard through an unseen Scroll View (HF3D_Wheel) instead of the
# PlayerCameraController, which only hears it while it is the camera on screen (runtime-observed). Patches FMView3D.lua in -Dir.
param([string]$Dir)
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $script:nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $script:nl))
}
$path = Join-Path $Dir 'FMView3D.lua'; $t = [IO.File]::ReadAllText($path); $nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
Rep 'local wheelCam = nil    -- the Scene''s PlayerCameraController, kept only to hear the mouse wheel (see OnUpdate)
local WHEEL0 = 12       -- the distance it is put back to after every turn of the wheel' 'local wheel = { y = nil, moved = 0, event = nil, fn = nil }   -- the mouse wheel, heard through an unseen Scroll View (see setup)
local NOTCH = 20 / 3390 -- how far one step of the wheel moves the Scroll View (its Scroll Sensitivity over what its Content can travel)'
Rep '    -- The mouse wheel: no input API hands it to Lua, but the provided PlayerCameraController changes its own target
    -- distance on wheel input (docs: SetZoomSpeed "wheel and pinch"). It is not the camera shown here, so its distance
    -- is free to be the wheel''s meter: read every frame and put back.
    pcall(function() wheelCam = world:Find("PlayerCamera", typeof(sg.PlayerCameraController)) end)
    if wheelCam then
        local okW, why = pcall(function() wheelCam:SetDistanceRange(2, 22); wheelCam:SetDistanceImmediate(WHEEL0) end)
        if not okW then log("wheel meter off: " .. tostring(why)); wheelCam = nil end
    end
' '    -- The mouse wheel: no input API hands it to Lua (the PlayerCameraController hears it only while it is the camera on
    -- screen: runtime-observed). A provided Scroll View does scroll on the wheel and tells its position
    -- (ScrollRect.onValueChanged), so an unseen one, HF3D_Wheel, lies over the screen: unrestricted, without inertia,
    -- its Content much taller than the screen. How far it moved while no finger is down is the wheel.
    if not wheel.event then
        local okW, why = pcall(function()
            local pad = this.serviceApi.uiService:Find("HF3D_Wheel")
            local found, sr = pad:GetComponentByType(typeof(sg.UI.ScrollRect))
            if not found or not sr then error("no ScrollRect") end
            wheel.fn = function(pos) if wheel.y then wheel.moved = wheel.moved + (pos.y - wheel.y) end; wheel.y = pos.y end
            wheel.event = sr.onValueChanged; wheel.event:AddListener(wheel.fn)
        end)
        if not okW then log("wheel off: " .. tostring(why)) end
    end
'
Rep '    if wheelCam then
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
' '    if wheel.moved ~= 0 then
        -- a finger dragging over the screen moves the Scroll View too: only what moved with no finger down is the wheel
        local steps = wheel.moved / NOTCH; wheel.moved = 0
        if (M.fingers or 0) == 0 and not M.noWheel then
            if steps > 4 then steps = 4 elseif steps < -4 then steps = -4 end
            M.ZoomBy(math.exp(steps * M.wheelK * M.wheelDir))
            if not M.wheelSeen then M.wheelSeen = true; log("wheel steps " .. tostring(steps)) end
        end
    end
'
Rep 'lamp = 0, wheelK = .15 }' 'lamp = 0, wheelK = .15, wheelDir = 1 }'
Rep '    if rawget(_G, "HF3D_VIEW") == M then rawset(_G, "HF3D_VIEW", nil) end' '    if rawget(_G, "HF3D_VIEW") == M then rawset(_G, "HF3D_VIEW", nil) end
    if wheel.event and wheel.fn then pcall(function() wheel.event:RemoveListener(wheel.fn) end) end'
if ($script:fail) { "FAILED $script:fail"; exit 1 }
[IO.File]::WriteAllText($path, $t, (New-Object Text.UTF8Encoding($false))); "patched ok"
