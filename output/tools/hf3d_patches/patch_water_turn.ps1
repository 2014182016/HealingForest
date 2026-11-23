# 2026-11-23: moving water (sea sheets and waterfall streaks slide), turning the camera by a right-button drag,
# a smaller counter, and a tilt no lower than 44 degrees (the far forest is only a belt). Patches FMView3D.lua and
# FMClient.lua in -Dir in place.
param([string]$Dir)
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
Rep 'local TILT = { 38, 64 }  -- how low and how high the camera may look from (prototype TILT)' 'local TILT = { 44, 64 }  -- how low and how high the camera may look from (the prototype: 38 to 64; no lower than 44 here, the far forest is only a belt)'
Rep '    local e = find(name); if e then pcall(function() e:SetActive(on) end) end
end
' '    local e = find(name); if e then pcall(function() e:SetActive(on) end) end
end

-- ---- moving water (prototype stepWater): the sea''s two sheets of ripple lines drift over each other and the waterfall''s
-- streaks run down, each by its picture''s offset (Renderer.material, Material.mainTextureOffset / mainTextureScale) ----
local water, waterT = nil, 0
local function sheet(name)
    local e = find(name); if not e then return nil end
    local ok, found, r = pcall(function() return e:GetComponentInChildrenByType(typeof(sg.MeshRenderer)) end)
    if not (ok and found and r) then return nil end
    local okM, m = pcall(function() return r.material end)
    return okM and m or nil
end
function M.Water(dt)
    if not water then
        water = { a = sheet("HF3D_sea"), b = sheet("HF3D_sea_b"), f = sheet("HF3D_fall"), g = sheet("HF3D_fall_b") }
        pcall(function() if water.b then water.b.mainTextureScale = sg.Vector2.New(1.6, 1.6) end end)
        log("water sheets sea=" .. tostring(water.a ~= nil) .. "," .. tostring(water.b ~= nil) .. " fall=" .. tostring(water.f ~= nil) .. "," .. tostring(water.g ~= nil))
    end
    waterT = waterT + dt; local t = waterT
    pcall(function()
        if water.a then water.a.mainTextureOffset = sg.Vector2.New((t * .014) % 1, (-t * .009) % 1) end
        if water.b then water.b.mainTextureOffset = sg.Vector2.New((-t * .011) % 1, (-t * .018) % 1) end
        if water.f then water.f.mainTextureOffset = sg.Vector2.New(0, (t * 1.6) % 1) end
        if water.g then water.g.mainTextureOffset = sg.Vector2.New(0, (t * 1.1) % 1) end
    end)
end
'
Rep '    if nightAt < 0 then M.Night(0) end' '    if nightAt < 0 then M.Night(0) end
    M.Water(deltaTime)'
Close

Open 'FMClient.lua'
Rep '    add("counter", "counter", .5, .365)' '    add("counter", "counter", .5, .365, 0, 0, .7)   -- smaller than the prototype''s: it hid the cook standing behind it'
Rep '{ key = "counter", model = "counter", x = .5, y = .365 },' '{ key = "counter", model = "counter", x = .5, y = .365, s = .7 },'
Rep 'function this.OnPointer(action, edge, position, pid)
    if action ~= "Touch" or V.off or not this.Root or not this.Root.rectTransform then return end' 'function this.OnPointer(action, edge, position, pid)
    -- The right mouse button, dragged, turns the view (prototype R3.rotate: across = round the camp, up and down = the
    -- tilt). It is the second binding ("Mouse Button 2") of the Input Setting action "AdditionalAction1".
    if action == "AdditionalAction1" then
        if edge == sg.ButtonState.Press then
            V.turn = (R3 and R3.Turn and S and not V.off and not V.menu and not V.panel) and { x = position.x, y = position.y } or nil
        elseif edge == sg.ButtonState.Drag and V.turn and R3 then
            local k = (G.k and G.k > 0) and G.k or 1
            R3.Turn((position.x - V.turn.x) / k * .344, (V.turn.y - position.y) / k * .143)
            V.turn.x, V.turn.y = position.x, position.y
        elseif edge == sg.ButtonState.Release then V.turn = nil end
        return
    end
    if action ~= "Touch" or V.off or not this.Root or not this.Root.rectTransform then return end'
Close
"patched ok"
