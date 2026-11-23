# Stage 4 edits (the Single / Multi camp: V2 rules on the client) on top of the land patch.
param([string]$In, [string]$Out)
$t = [IO.File]::ReadAllText($In)
$nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
$script:fail = 0
function Rep([string]$old, [string]$new, [int]$want = 1) {
    $old = $old -replace "`r?`n", $nl
    $n = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
    if ($n -ne $want) { "MISMATCH ($n): $($old.Substring(0, [Math]::Min(70, $old.Length)))"; $script:fail++; return }
    $script:t = $script:t.Replace($old, ($new -replace "`r?`n", $nl))
}
# --- config: a V2 camp reads C.v2 first
Rep '    if m.cfg then C = ints(m.cfg) end' '    if m.cfg then C0 = ints(m.cfg); C = C0; A.useCfg() end'
Rep '            V.gm = m.gm' '            V.gm = m.gm; A.useCfg()'
Rep '        S = nil; V.land = nil; V.pan = nil; V.menu = m.menu; V.gm = nil;' '        S = nil; V.land = nil; V.pan = nil; V.clear = nil; V.menu = m.menu; V.gm = nil; if C0 then C = C0 end;'
# --- what the server works out for a V2 camp (S.ui) replaces the quick formulas
Rep 'function A.usesLeft(node) return C.dayUses[node] - ((S.used and S.used[node]) or 0) end' 'function A.usesLeft(node) if S.ui then return S.ui.uses[node] or 0 end; return C.dayUses[node] - ((S.used and S.used[node]) or 0) end'
Rep 'function A.toolMax(t) return S.tier[t] and C.toolUsesUp or C.toolUses end' 'function A.toolMax(t) if S.ui then return S.ui.toolMax[t] or C.toolUses end; return S.tier[t] and C.toolUsesUp or C.toolUses end'
Rep 'function A.peddler() return (S.cheat ~= nil and S.cheat.peddler == true) or S.day % 2 == 0 end' 'function A.peddler() if S.ui then return S.ui.peddler == true end; return (S.cheat ~= nil and S.cheat.peddler == true) or S.day % 2 == 0 end'
Rep 'function A.tableCap() return min(C.tableMax, S.star + 1) end' 'function A.tableCap() if S.ui then return S.ui.tableCap end; return min(C.tableMax, S.star + 1) end'
Rep 'function A.canClaim() local g = A.goal();' 'function A.canClaim() if S.ui then return S.ui.canClaim == true end; local g = A.goal();'
Rep 'function A.canCook()' 'function A.canCook()
    if S.ui then return S.ui.canCook == true end'
Rep 'function A.canMake(id) for k, n' 'function A.canMake(id) if S.ui then return S.ui.make[id] == true end; for k, n'
# --- spots: the base ones and every gathering building
Rep 'ipairs(C.spots)' 'ipairs(A.spots())' 4
Rep 'function A.spotAt(s) if R3 then return A.px(s.x, s.y, 1.6) end; return s.x * W, s.y * H end' 'function A.spotAt(s) if R3 then return A.px(s.x, s.y, s.spot and 3.6 or 1.6) end; return s.x * W, s.y * H end'
Rep '(s.node ~= nil and (S.nodes[s.node] <= 0 or' '(s.node ~= nil and (A.stock(s) <= 0 or'
Rep 'tostring(S.nodes[s.node]), x + 31' 'tostring(A.stock(s)), x + 31'
Rep '                if S.nodes[s.node] < C.nodeMax[s.node] then
                    local f = clamp((S.regen[s.node] or 0) / C.regen, 0, 1)' '                if A.stock(s) < (s.spot and (C.bmax[s.node] or 0) or C.nodeMax[s.node]) then
                    local f = A.regenF(s)'
Rep '        if S.nodes[s.node] <= 0 then A.say("다 모았어요 · " .. ceil(C.regen - (S.regen[s.node] or 0)) .. "초 뒤에 다시 자라요"); return end' '        if A.stock(s) <= 0 then A.say(s.spot and "다 모았어요 · 조금 뒤에 다시 자라요" or ("다 모았어요 · " .. ceil(C.regen - (S.regen[s.node] or 0)) .. "초 뒤에 다시 자라요")); return end'
Rep '        A.send("GatherStart", { node = node }, function(res)' '        A.send("GatherStart", { node = node, spot = s.spot }, function(res)'
Rep '            P.start(pick(GAMES[s.game]), function(score, hits)' '            P.start(pick(GAMES[s.game] or GAMES[C.gather[node] and C.gather[node].game or ""] or GAMES.herb), function(score, hits)'
# --- mini-game panel: each step''s mark goes to the caller too, and a step''s length can be set by the server
Rep '    V.panel = { steps = steps, i = 1, scores = {}, hits = 0, done = done,' '    V.panel = { steps = steps, i = 1, scores = {}, hits = 0, over = V.nextOver, done = done,'
Rep '    local d = P.vary(P.tune(STEPS[p.steps[p.i]]))' '    local st = STEPS[p.steps[p.i]]
    if p.over and p.over[p.steps[p.i]] then local c2 = {}; for k2, v2 in pairs(st) do c2[k2] = v2 end; c2.n = p.over[p.steps[p.i]]; st = c2 end
    local d = P.vary(P.tune(st))'
Rep '        V.panel = nil; p.done(score, p.hits)' '        V.panel = nil; p.done(score, p.hits, p.scores)'
# --- workshop, peddler, stars, closing by hand
Rep '        if not S.tier[t] then btns' '        if not S.tier[t] and not A.v2() then btns'
Rep 'function A.shopSheet()
    local items = {}; local title' 'function A.shopSheet()
    if A.v2() then return A.shopSheetV2() end
    local items = {}; local title'
Rep 'function A.peddlerSheet()
    local left' 'function A.peddlerSheet()
    if A.v2() then return A.pedSheetV2() end
    local left'
Rep '        local a, b, c = S.rep >= g.rep, (S.served[g.dish] or 0) >= g.serve, S.best >= g.shift
        items[1] = { row = "평점 " .. S.rep .. " / " .. g.rep, check = a }
        items[2] = { row = C.recipes[g.dish].name .. " 서빙 " .. (S.served[g.dish] or 0) .. " / " .. g.serve, check = b }' '        local a, b, c = S.rep >= g.rep, (S.served[g.dish] or 0) >= (g.serve or 1), S.best >= g.shift
        if g.q then b = ((S.topq and S.topq[g.dish]) or 0) >= g.q end
        items[1] = { row = "평점 " .. S.rep .. " / " .. g.rep, check = a }
        items[2] = { row = g.q and (C.recipes[g.dish].name .. " · 품질 " .. g.q .. " 이상으로 한 번 서빙") or (C.recipes[g.dish].name .. " 서빙 " .. (S.served[g.dish] or 0) .. " / " .. g.serve), check = b }'
Rep '    if S.open and not S.closing and A.guideOn() then
        if A.passOr("close") then' '    if S.open and not S.closing and (A.guideOn() or A.v2()) then
        if A.passOr("close") then'
Rep '        local canClose = S.open and not S.closing and A.guideOn() and A.pass("close")' '        local canClose = S.open and not S.closing and ((A.guideOn() and A.pass("close")) or (A.v2() and not A.guideOn()))'
# --- HUD of a V2 camp: build and clear buttons (day only)
Rep '        G.button(W - 196, H - 78, 170, 52, label, A.toggleOpen, S.open or A.pass("open"), "ember", 0, 22)' '        G.button(W - 196, H - 78, 170, 52, label, A.toggleOpen, S.open or A.pass("open"), "ember", 0, 22)
        if A.v2() then
            local day = not S.open and S.builds.workshop == true and not A.guideOn()
            if V.clear then
                G.button(W - 556, H - 78, 170, 52, "베기 끝", function() V.clear = nil end, true, "dark", 0, 22)
                G.pill(W / 2 - 250, 72, 500, 40, "#22382cee"); G.text((S.saw or 0) > 0 and ("치울 나무를 눌러요 · 톱 " .. S.saw .. "번") or "개간 톱이 없어요 · 목공소에서 사요", W / 2, 93, 20, "#fff3d6", "center", 500)
            else
                G.button(W - 556, H - 78, 170, 52, "나무 베기", function() V.clear = true end, day, nil, 0, 22)
                G.button(W - 376, H - 78, 170, 52, "건설", function() A.buildSheet(V.tab or 1) end, day, "ghost", 0, 22)
            end
        end'
# --- placing: a V2 thing in hand goes its own way
Rep 'function A.placePointer(kind, x, y)
    local p = V.place;' 'function A.placePointer(kind, x, y)
    if V.place.v2 then return A.putPointer(kind, x, y) end
    local p = V.place;'
Rep 'function A.drawPlace()
    local p = V.place; if not p then return end' 'function A.drawPlace()
    local p = V.place; if not p then return end
    if p.v2 then return A.putDraw() end'
Rep '    for i, t in ipairs(S.tables) do if not (V.place and V.place.i == i) then add("t" .. i, "table", t.x, t.y) end end
    if V.place and not V.place.pick then add("place", "table", V.place.x, V.place.y, .15) end' '    for i, t in ipairs(S.tables) do if not (V.place and (V.place.i == i or V.place.table == i)) then add("t" .. i, "table", t.x, t.y) end end
    if V.place and not V.place.pick then local pm = A.modelOf(V.place.type or "table"); add("place", pm[1], V.place.x, V.place.y, .15, 0, pm[2]) end
    for _, q in ipairs(S.placed or {}) do
        if not (V.place and V.place.id == q.id) then local pm = A.modelOf(q.type); add("q" .. q.id, pm[1], q.x, q.y, 0, 0, pm[2]) end
    end'
# --- pointer: clearing, and pressing something that was built
Rep '    -- nothing was pressed: the finger takes hold of the ground' '    if A.v2() and A.pressV2(x, y) then return end
    -- nothing was pressed: the finger takes hold of the ground'
Rep '    local best, bd = nil, 60
    for _, s in ipairs(A.spots()) do if A.spotOn(s) then local gx, gy = A.spotAt(s);' '    if V.clear then A.clearAt(x, y); return end
    local best, bd = nil, 60
    for _, s in ipairs(A.spots()) do if A.spotOn(s) then local gx, gy = A.spotAt(s);'
# --- guide wording and arrow of the V2 guide
Rep 'function A.guideAt(step)' 'function A.guideAt(step)
    if A.v2() then
        if step == 1 then return .875, .64 elseif step == 2 then if S.inv.wood < C.fix.wood then return .06, .3 end; return .845, .76
        elseif step == 3 then return .198, .2 elseif step == 4 or step == 8 then return .915, .9 elseif step == 5 then return .5, .25
        elseif step == 6 then for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" then return v.x + .04, v.y - .1 end end
        elseif step == 7 then for _, t in ipairs(S.tables) do if t.dirty then return t.x, t.y - .06 end end end
        return nil
    end'
Rep '    for word in (TUT[step] or ""):gmatch("%S+") do' '    for word in ((A.v2() and C.tutText or TUT)[step] or ""):gmatch("%S+") do'
Rep '        if R3 and not (step == 2 or step == 6) then gx, gy = A.px(ax, ay, step == 4 and 2.9 or 1.8) end' '        local onButton, onGuest = (step == 2 or step == 6), step == 4
        if A.v2() then onButton, onGuest = (step == 4 or step == 8), step == 6 end
        if R3 and not onButton then gx, gy = A.px(ax, ay, onGuest and 2.9 or 1.8) end'
# --- the V2 functions themselves, in front of the map actions
Rep '-- ---- actions on the map ----' @'
-- ---- the Single / Multi camp (2026-11-22, the prototype''s HealingForestV2 rules; FMRules decides everything, and
-- what cannot be read off the state comes in S.ui). Here: the config of the mode, the spots of gathering buildings,
-- the build window, putting things down, moving and taking them away, clearing trees, the workshop and the peddler. ----
local C0 = nil
function A.v2() return V.gm == "single" or V.gm == "multi" end
function A.useCfg()
    if not C0 then return end
    if A.v2() and C0.v2 then
        local own = { plots = { workshop = C0.plots.workshop }, blueprints = {}, blueprintOrder = {} }
        C = setmetatable(own, { __index = function(_, k) local v = C0.v2[k]; if v ~= nil then return v end; return C0[k] end })
    else C = C0 end
end
function A.spots()
    if not A.v2() or not S.placed then return C.spots end
    local list = {}
    for _, s in ipairs(C.spots) do list[#list + 1] = s end
    for _, q in ipairs(S.placed) do
        local b = C.bld[q.type]
        if b and b.node then list[#list + 1] = { id = "b" .. q.id, x = q.x, y = q.y, icon = b.node, node = b.node, game = b.game, spot = q.id, stock = q.stock or 0, rg = q.regen or 0 } end
    end
    return list
end
function A.stock(s) if s.spot then return s.stock or 0 end; return S.nodes[s.node] or 0 end
function A.regenF(s)
    local full = (S.ui and S.ui.regen and S.ui.regen[s.node]) or C.regen
    return clamp(((s.spot and s.rg) or S.regen[s.node] or 0) / full, 0, 1)
end
-- thing type -> { model, scale } for the 3D view
local PUTMODEL = { campfire = { "bigfire", .74 }, lantern = { "post_lantern", 1 }, starlamp = { "post_star", 1 }, lights = { "post_string", 1 }, deck = { "stage", .9 },
    path = { "tile_path", 1 }, stonepath = { "tile_stonepath", 1 }, grass = { "tile_grass", 1 }, flowers = { "tile_flowers", 1 }, sand = { "tile_sand", 1 } }
function A.modelOf(t) return PUTMODEL[t] or { t, 1 } end
function A.nameOf(t) if t == "table" then return "테이블" end; local d = C.bld and (C.bld[t] or C.dec[t]); return d and d.name or t end
function A.costLine(t)
    local b = C.bld[t]; local cost = (S.ui and S.ui.cost[t]) or 0
    if b then return "나무 " .. b.wood .. " · 돌 " .. b.stone .. " · " .. cost .. " G" end
    return cost .. " G"
end
-- The build window: gathering buildings, facilities, decorations (and the table).
function A.buildSheet(tab)
    V.tab = tab; local items = {}
    local function tabBtn(i, label) return { label, function() A.buildSheet(i) end, true, tab == i and "ember" or "ghost" } end
    items[1] = { row = "가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. " · " .. S.coins .. " G", small = "최고 평점 " .. (S.repBest or 0) .. " · 분위기 " .. ((S.ui and S.ui.mood) or 0),
        btns = { tabBtn(1, "채집 건물"), tabBtn(2, "시설"), tabBtn(3, "꾸미기") } }
    local function row(t, d, isBld)
        local open = S.ui and S.ui.open[t]; local n = (S.ui and S.ui.count[t]) or 0; local mx = d.max or 1
        local small
        if not open then small = "평점 " .. d.rep .. "에 열려요"
        elseif isBld and n >= mx then small = "더 지을 수 없어요 · " .. n .. " / " .. mx
        else small = A.costLine(t) .. (isBld and (" · " .. (d.effect or (C.itemName[d.node] .. " 채집")) .. (mx > 1 and (" · " .. n .. "/" .. mx) or "")) or ((d.mood or 0) > 0 and (" · 분위기 +" .. d.mood) or "")) end
        items[#items + 1] = { row = d.name, small = small, btns = { { "놓기", function() A.closeSheet(); A.putStart(t) end, open == true and not (isBld and n >= mx) } } }
    end
    if tab == 3 then
        local n, cap = #S.tables, A.tableCap()
        items[#items + 1] = { row = "테이블 " .. n .. " / " .. cap, small = n >= cap and "별이나 전망 데크가 늘면 더 놓을 수 있어요" or (((S.ui and S.ui.cost.table) or 0) .. " G · 홀에 놓아요"),
            btns = { { "놓기", function() A.closeSheet(); A.putStart("table") end, n < cap } } }
        for _, t in ipairs(C.decOrder) do local d = C.dec[t]; if not d.ped then row(t, d, false) end end
    else
        for _, t in ipairs(C.bldOrder) do local d = C.bld[t]; if (d.node ~= nil) == (tab == 1) then row(t, d, true) end end
    end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet("건설", items, function() A.buildSheet(V.tab or 1) end)
end
-- A thing in hand: it follows the finger on the grid; the server says whether it may stand there (Probe).
function A.putStart(t, ref)
    local x, y = .5, .6
    if ref then x, y = ref.x, ref.y elseif R3 then x, y = R3.fx, R3.fy + .08 end
    V.place = { v2 = true, type = t, id = ref and ref.id or nil, table = ref and ref.table or nil, free = ref and ref.free or nil }
    V.clear = nil
    A.putAt(x, y)
end
function A.putAt(x, y)
    local p = V.place; local sn = C.snap
    x = floor(x / sn.dx + .5) * sn.dx; y = floor(y / sn.dy + .5) * sn.dy
    if p.x == x and p.y == y then return end
    p.x, p.y = x, y; p.ok = nil; p.why = nil
    local skip = p.id; if p.type == "table" then skip = p.table end
    A.send("Probe", { type = p.type, x = x, y = y, skip = skip }, function(r)
        local q = V.place
        if q and q.v2 and q.x == x and q.y == y then q.ok = r.ok == true; q.why = r.say end
    end)
end
function A.putDone()
    local p = V.place; if not p or p.ok ~= true then if p and p.why then A.say(p.why) end; return end
    local t, x, y = p.type, p.x, p.y
    if p.id or p.table then
        V.place = nil
        A.send("Move", { id = p.id, table = p.table, x = x, y = y }, A.sayResult)
    elseif C.bld[t] then
        A.buildGame("ConstructStart", { type = t, x = x, y = y }, function() end)
    else
        -- a table goes down once; a decoration stays in hand for the next one
        A.send("Place", { type = t, x = x, y = y }, function(r)
            A.sayResult(r)
            local q = V.place
            if q and q.v2 and q.type == t then q.x = nil; if t == "table" or not r.ok then V.place = nil else A.putAt(x + C.snap.dx * 2, y) end end
        end)
    end
end
function A.putPointer(kind, x, y)
    local p = V.place; local bx = W - 92
    if kind == "up" then p.down = false; return end
    if kind == "down" then
        if hypot(x - (bx - 113), y - (H - 66)) < 48 then V.place = nil; A.say("그만뒀어요"); return end
        if hypot(x - bx, y - (H - 66)) < 54 then A.putDone(); return end
        p.down = true
    end
    if not p.down or y > H - 130 then return end
    local lx, ly = A.landAt(x, y)
    if lx then
        local ox, oy = p.x, p.y
        A.putAt(lx, ly)
        -- ground tiles are painted by dragging: each new cell is paid and laid at once
        local d = C.dec[p.type]
        if d and d.ground and kind == "move" and (ox ~= p.x or oy ~= p.y) then A.send("Place", { type = p.type, x = p.x, y = p.y }, function() end) end
    end
end
function A.putDraw()
    local p = V.place; local bx = W - 92
    if p.x then
        local x, y = A.px(p.x, p.y)
        G.ell(x, y, 80, 40, p.ok == true and "#5fe07a99" or (p.ok == false and "#ff6a5a99" or "#ffffff55"))
    end
    G.circ(bx, H - 66, 46, p.ok == true and "#3fae3f" or "#9aa79a"); G.shape("check", bx, H - 66, 54, 54, "#ffffff")
    G.circ(bx - 113, H - 66, 40, "#e0452a"); G.line(bx - 127, H - 80, bx - 99, H - 52, "#ffffff", 9); G.line(bx - 99, H - 80, bx - 127, H - 52, "#ffffff", 9)
    local line = A.nameOf(p.type) .. " · " .. ((p.id or p.table) and "옮길 자리를 고르고 초록 버튼" or (p.free and "놓을 자리를 고르고 초록 버튼" or (A.costLine(p.type) .. " · 자리를 고르고 초록 버튼")))
    if p.ok == false and p.why then line = p.why end
    G.pill(W / 2 - 300, 72, 600, 40, "#22382cee"); G.text(line, W / 2, 93, 19, p.ok == false and "#ffb0a0" or "#fff3d6", "center", 600)
end
-- The build mini-game: nothing is paid until every step is passed (FMRules ConstructStart / FixStart / ConstructDone).
function A.buildGame(action, fields, after)
    if V.lock then return end
    V.lock = true; fields.duo = A.coop()
    A.send(action, fields, function(res)
        V.lock = false
        if not res.ok then A.sayResult(res); return end
        A.closeSheet(); V.place = nil
        V.nextOver = res.over
        P.start(res.steps or { "saw", "chisel" }, function(_, _, scores)
            A.send("ConstructDone", { scores = scores }, function(r) A.sayResult(r); if r.ok then A.tone(784, .15, "triangle") end; if after then after(r) end end)
            A.home()
        end, nil, function() A.send("BuildQuit", {}); A.home() end)
        V.nextOver = nil
    end)
end
-- pressing a thing that was built or a table: what it is, move it, take it away
function A.pressV2(x, y)
    if S.open or A.guideOn() then return false end
    local best, bd, kind = nil, 58, nil
    for _, q in ipairs(S.placed or {}) do
        local qx, qy = A.px(q.x, q.y, C.dec[q.type] and .4 or 1.2); local d = hypot(x - qx, y - qy)
        if d < bd then bd = d; best = q; kind = "placed" end
    end
    for i, t in ipairs(S.tables) do
        local qx, qy = A.px(t.x, t.y, .8); local d = hypot(x - qx, y - qy)
        if d < bd and not t.dirty then bd = d; best = { table = i, type = "table", x = t.x, y = t.y }; kind = "table" end
    end
    if not best then return false end
    local d = C.bld[best.type] or C.dec[best.type]
    local items = { { p = (d and d.effect) or (d and d.node and (C.itemName[d.node] .. " 채집 건물")) or (kind == "table" and "손님이 앉는 자리예요." or "캠핑장을 꾸며요.") } }
    items[#items + 1] = { btn = "옮기기", fn = function() A.closeSheet(); A.putStart(best.type, { id = best.id, table = best.table, x = best.x, y = best.y }) end }
    items[#items + 1] = { btn = "해제", fn = function() A.send("Remove", { id = best.id, table = best.table }, function(r) A.sayResult(r); A.closeSheet() end) end, ghost = true }
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(A.nameOf(best.type), items)
    return true
end
-- clearing: the saw takes the tree or bush under the finger
function A.clearAt(x, y)
    if not V.land then return end
    local best, bd = nil, 46
    for _, o in ipairs(V.land) do
        if o.w and not (S.cut and S.cut[tostring(o.id)]) then
            local qx, qy = A.px(o.x, o.y, 1.2 * (o.s or 1)); local d = hypot(x - qx, y - qy)
            if d < bd then bd = d; best = o end
        end
    end
    if not best then return end
    A.send("Clear", { id = best.id }, function(r) A.sayResult(r); if r.ok then A.sfx("saw", 1) end end)
end
function A.shopSheetV2()
    local items = {}; local title
    if not S.builds.workshop then
        title = "무너진 목공소"
        items[1] = { p = "나무 " .. C.fix.wood .. "개와 돌 " .. C.fix.stone .. "개로 고쳐요. 고치기 게임을 통과해야 자재가 쓰이고, 실패하면 아무것도 들지 않아요. (가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. ")" }
        items[2] = { btn = "고치기", fn = function() A.buildGame("FixStart", {}) end, enabled = S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone and A.pass("workshop") }
    else
        title = "목공소"
        items[1] = { p = "건물과 꾸미기는 아래쪽 건설 버튼으로 놓아요. 가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. " · " .. S.coins .. " G" }
        local sw = C.saw; local n = S.saw or 0; local mx = (S.ui and S.ui.sawMax) or sw.uses
        items[#items + 1] = { row = sw.name .. " · 나무와 덤불을 치워요", small = n > 0 and ("남은 횟수 " .. n .. " / " .. mx) or ("없어요 · 사면 " .. mx .. "번 쓸 수 있어요"),
            btns = { { (n > 0 and "충전 " or "사기 ") .. sw.cost .. " G", function() A.send("BuySaw", {}, A.again) end, n < mx and S.coins >= sw.cost } } }
    end
    items[#items + 1] = { p = "도구 · 쓸 때마다 닳아요." }
    A.toolRows(items); items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(title, items, A.shopSheetV2)
end
function A.pedSheetV2()
    local items = { { p = "행상이 오늘 가져온 물건이에요. 가진 돈 " .. S.coins .. " G" } }
    for _, o in ipairs((S.ui and S.ui.ped) or {}) do
        items[#items + 1] = { row = o.name .. " · " .. o.cost .. " G", small = (o.note or "") .. " · 오늘 남은 수량 " .. (o.left or 0),
            btns = { { (o.left or 0) > 0 and "사기" or "다 팔렸어요", function()
                A.send("BuyPed", { key = o.key }, function(r)
                    if r.place then A.closeSheet(); A.putStart(r.place, { free = true, x = R3 and R3.fx or .5, y = R3 and R3.fy or .6 }); V.place.id = nil; V.place.table = nil
                    else A.again(r) end
                end)
            end, (o.left or 0) > 0 and S.coins >= o.cost } } }
    end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet("행상", items, A.pedSheetV2)
end

-- ---- actions on the map ----
'@
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $script:t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
