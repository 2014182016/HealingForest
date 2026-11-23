# Look pass (2026-11-23): the one-screen camp (quick, duo) gets the camp's props too (FMRules Props), sent by the server.
param([string]$Rules, [string]$Server, [string]$OutRules, [string]$OutServer)
$script:fail = 0
function Rep([string]$old, [string]$new) {
    $old = $old -replace "`r?`n", $script:nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne 1) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $script:nl))
}
$t = [IO.File]::ReadAllText($Rules); $nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
Rep '    local function genLand(seed)' '    local function genLand(seed, wide)'
Rep '            if math.abs(P.x - x) < .1 and math.abs(P.y - y) < .1 then return false end' @'
            if math.abs(P.x - x) < .1 and math.abs(P.y - y) < .1 then return false end
            if not wide then for _, pl in pairs(C.plots) do if math.abs(pl.x - x) < .12 and math.abs(pl.y - y) < .13 then return false end end end
'@
Rep '        local row, gy = 0, .17
        while gy < 1.75 do' '        local row, gy = 0, .17
        while wide and gy < 1.75 do'
Rep '        if not lands[seed] then lands[seed] = genLand(seed) end
        return lands[seed]
    end' @'
        if not lands[seed] then lands[seed] = genLand(seed, true) end
        return lands[seed]
    end
    -- What stands in the camp to look at: the land of a wide camp; on the one-screen camp (quick, duo) only the camp's
    -- own props (tent, supplies, fire, logs, rocks, a few bushes and trees), kept off the building plots. Nothing of the
    -- one-screen camp's props takes part in the rules.
    local props = nil
    function api.Props(S)
        if v2(S) then return api.Land(S) end
        if not props then props = genLand(V.landSeed + 2, false) end
        return props
    end
'@
if ($script:fail) { "RULES FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($OutRules, $t, (New-Object Text.UTF8Encoding($false)))
$t = [IO.File]::ReadAllText($Server); $nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
$n = ([regex]::Matches($t, [regex]::Escape('if rules.Land and not room.land then local okL, land = pcall(rules.Land, room.S)'))).Count
if ($n -ne 2) { "SERVER MISMATCH ($n)"; exit 1 }
$t = $t.Replace('if rules.Land and not room.land then local okL, land = pcall(rules.Land, room.S)', 'if not room.land then local okL, land = pcall(rules.Props or rules.Land, room.S)')
[IO.File]::WriteAllText($OutServer, $t, (New-Object Text.UTF8Encoding($false)))
"patched ok"
