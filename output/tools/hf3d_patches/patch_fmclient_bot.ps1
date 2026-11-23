# The self-test's tour of a Single camp (Scene marker FM_Demo_single), on top of the V2 patch output.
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
Rep '        B.steps = B.steps or B.script()' '        B.steps = B.steps or (A.v2() and B.scriptV2() or B.script())'
Rep '        if not st then B.stage = "steps"; B.log("SHIFT PLAYED' '        if not st and A.v2() then B.stage = "done"; B.log("V2 TOUR DONE coins=" .. S.coins .. " rep=" .. S.rep .. " placed=" .. #(S.placed or {}) .. " errors=" .. tostring(V.errors) .. " err3=" .. tostring(V.err3)); return end
        if not st then B.stage = "steps"; B.log("SHIFT PLAYED'
Rep 'pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g end end) end' 'pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g; if g == "single" then V.demo = true end end end) end'
Rep 'function B.script()' @'
-- The tour of a Single camp: mend the workshop by its game, build a herb bed, put a lantern down, clear a tree, look
-- over the wide land, then one night (cook, serve, clear the table). Every step goes through the same functions a
-- finger reaches; the cheats only fill the purse and the store.
function B.seek(list)
    -- tries the places of the list one after another until the server lets the thing in hand stand
    local p = V.place; if not p or not p.v2 then return false end
    if p.ok == true then return true end
    if p.ok == false or now - (B.pt or 0) > 1.2 then
        B.pi = (B.pi or 0) % #list + 1; B.pt = now
        A.putAt(list[B.pi][1], list[B.pi][2])
    end
    return false
end
-- open forest ground: grid points with nothing of the land near them, nearest to the camp first
function B.open(fallback)
    if B.free then return B.free end
    local list = {}
    for gx = -24, 8 do for gy = 5, 34 do
        local x, y = gx * .025, gy * (32 / 720)
        local inHall = x > .2 and x < .7 and y > .4 and y < .9
        if x < .64 and not inHall and hypot(x - .198, y - .2) > .2 and hypot(x - .06, y - .3) > .15 and hypot(x - .3, y - .34) > .15 and hypot(x - .5, y - .33) > .2 and not (abs(x - .5) < .14 and y > .85) then
            local near = 9
            for _, o in ipairs(V.land or {}) do if not (S.cut and S.cut[tostring(o.id)]) then near = min(near, hypot(o.x - x, (o.y - y) * .5625)) end end
            if near > .11 then list[#list + 1] = { x, y, hypot(x - .4, y - .6) } end
        end
    end end
    table.sort(list, function(a, b) return a[3] < b[3] end)
    while #list > 14 do list[#list] = nil end
    B.free = #list > 0 and list or fallback
    B.log("open ground candidates " .. #list)
    return B.free
end
function B.scriptV2()
    local forest = { { .1, .62 }, { .12, .75 }, { .05, .9 }, { .15, .98 }, { .3, .98 }, { .6, .98 }, { .1, .5 }, { 0, .7 }, { -.1, .8 }, { .2, 1.1 }, { .4, 1.1 } }
    local any = { { .5, .55 }, { .45, .75 }, { .55, .8 }, { .3, .6 }, { .62, .6 } }
    local tree
    return {
        { function() A.cheat("tut"); A.cheat("lumber"); A.cheat("mats"); A.cheat("coins", { n = 1000 }) end, function() return not A.guideOn() and S.coins >= 1000 and S.inv.wood >= 10 end, "the guide is skipped and the store is filled" },
        { function() V.mode = "solo"; A.buildGame("FixStart", {}) end, function() return V.panel ~= nil or S.builds.workshop == true end, "the repair game opens" },
        { nil, function() return S.builds.workshop == true and not V.panel end, "the workshop is mended by passing its game" },
        { function() A.buildSheet(1) end, function() return now - B.at > 5 end, "the build window shows" },
        { function() A.closeSheet(); A.send("BuySaw", {}) end, function() return (S.saw or 0) > 0 end, "the saw is bought" },
        -- the forest is thick: a patch is cleared first (a big tree takes two cuts, .35 s apart)
        { nil, function()
            if now - (B.ct or 0) < .4 then return false end
            B.ct = now
            if not B.at2 then
                -- a forest point on the snap grid with no camp prop (they cannot be cleared) near it
                for gy = 16, 30 do for gx = -8, 6 do
                    local x, y = gx * .025, gy * (32 / 720); local okp = not (x > .2 and y < .9)
                    for _, o in ipairs(V.land or {}) do if not o.w and hypot(o.x - x, (o.y - y) * .5625) < .16 then okp = false end end
                    if okp and not B.at2 then B.at2 = { x, y } end
                end end
                B.at2 = B.at2 or { -.2, 1.2 }
                B.log("building point " .. B.at2[1] .. ", " .. B.at2[2])
            end
            local best, bd = nil, .1
            for _, o in ipairs(V.land or {}) do
                if o.w and not (S.cut and S.cut[tostring(o.id)]) and abs(o.x - B.at2[1]) < .16 and abs(o.y - B.at2[2]) < .19 then best = o end
            end
            if not best then return true end
            if (S.saw or 0) <= 0 then A.send("BuySaw", {}) else A.send("Clear", { id = best.id }) end
            return false
        end, "a patch of forest is cleared" },
        { function() B.pi = 0; A.putStart("herbbed") end, function() local x, y = B.at2[1], B.at2[2]; return B.seek({ { x, y }, { x + .025, y }, { x - .025, y }, { x, y + .0445 }, { x, y - .0445 } }) end, "a place for the herb bed is found" },
        { function() A.putDone() end, function() return V.panel ~= nil or #(S.placed or {}) >= 1 end, "the building game opens" },
        { nil, function() return #(S.placed or {}) >= 1 and not V.panel and not cat.path end, "the herb bed stands" },
        { function() B.pi = 0; A.putStart("lantern") end, function() return B.seek(any) end, "a place for the lantern is found" },
        { function() A.putDone() end, function() return #(S.placed or {}) >= 2 end, "the lantern stands" },
        { function() V.place = nil end, function() return true end, "hands are free" },
        { function() if R3 then R3.Look(.1, .9, .7); R3.Clamp() end end, function() return now - B.at > 5 end, "the wide land shows" },
        { function() if R3 then R3.Look(.5, .5, 1) end; A.pointer("down", W - 110, H - 50, 97) end, function() return S.open end, "the night opens" },
        { nil, function() for _, g in ipairs(S.guests) do if g.state == "sit" then return true end end; return false end, "a guest sits down" },
        { function() B.tapSpot(.5, .25) end, function() return V.sheet ~= nil end, "the cooking sheet opens" },
        { function() for _, g in ipairs(S.guests) do if g.state == "sit" then A.closeSheet(); A.cook(g.dish); break end end end, function() return V.panel ~= nil or #S.plates > 0 end, "cooking starts" },
        { nil, function() return not V.panel and #S.plates > 0 and not cat.path end, "a plate waits on the counter" },
        { function() for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" and A.hasPlate(g.dish) then local ux, uy = A.bubbleAt(v); A.pointer("down", ux, uy, 97); break end end end, function() return S.rep > 0 end, "the guest is served" },
        { nil, function() for _, t in ipairs(S.tables) do if t.dirty and not cat.path and not V.lock then B.c0 = S.coins; return true end end; return false end, "a table is left dirty" },
        { function() for _, t in ipairs(S.tables) do if t.dirty then local tx, ty = A.tableAt(t); A.pointer("down", tx, ty - 10, 97); break end end end, function() return S.coins > (B.c0 or 1e9) end, "clearing the table pays" } }
end
function B.script()
'@
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $script:t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
