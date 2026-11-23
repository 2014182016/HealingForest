# Stage 2 edits (main screen, rooms, modes) on top of the stage-1 output. Every replacement must match exactly once.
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
# online co-op panels only in a duo room; in a shared village (multi) everyone plays alone
Rep 'function A.online() return next(peers) ~= nil end' 'function A.online() return V.gm == "duo" and next(peers) ~= nil end'
Rep 'function A.cycleMode()
    if V.panel then' 'function A.cycleMode()
    if V.gm == "quick" or V.gm == "multi" then return end
    if V.panel then'
Rep '    V.mode = V.mode == "solo" and "bot" or (V.mode == "bot" and "two" or "solo")' '    V.mode = V.mode == "solo" and "bot" or (V.mode == "bot" and "two" or (V.gm == "duo" and "bot" or "solo"))'
# HUD: the mode switch only where a choice exists, the way back to the main screen, the room code
Rep '    G.button(616, 16, 140, 40, V.mode == "solo" and "모드 · 1인" or (V.mode == "bot" and "모드 · 가상 동료" or "모드 · 2명"), A.cycleMode, true, V.mode == "solo" and "dark" or "ember", 0, 15)' '    if V.gm == "quick" or V.gm == "multi" then G.pill(616, 16, 140, 40, "#22382c"); G.text(V.gm == "quick" and "Quick" or "Multi", 686, 37, 16, "#fff3d6", "center", 140)
    else G.button(616, 16, 140, 40, V.mode == "solo" and "모드 · 1인" or (V.mode == "bot" and "모드 · 가상 동료" or "모드 · 2명"), A.cycleMode, true, V.mode == "solo" and "dark" or "ember", 0, 15) end
    G.button(848, 16, 76, 40, "메인", A.leave, A.canLeave(), "ghost", 0, 15)
    if V.code then
        local n = 1; for _ in pairs(peers) do n = n + 1 end
        G.pill(336, 62, 270, 28, "#22382cdd"); G.text("방 코드 " .. V.code .. " · " .. n .. "명", 471, 77, 16, "#ffd84a", "center", 270)
    end'
Rep '            G.pill(gx - 30, gy - 80, 60, 24, "#b0562ee6"); G.text("친구", gx, gy - 67, 16, "#ffffff", "center")' '            G.pill(gx - 30, gy - 80, 60, 24, "#b0562ee6"); G.text(V.gm == "multi" and "주민" or "친구", gx, gy - 67, 16, "#ffffff", "center")'
Rep 'G.pill(gx - 30, gy - 12, 60, 24, "#b0562ee6"); G.text("친구", gx, gy + 1, 16, "#ffffff", "center"); return end' 'G.pill(gx - 30, gy - 12, 60, 24, "#b0562ee6"); G.text(V.gm == "multi" and "주민" or "친구", gx, gy + 1, 16, "#ffffff", "center"); return end'
# pointer: buttons work on the main screen too
Rep '    if not S or not C then return end
    if kind == "down" then' '    if not C then return end
    if kind == "down" then'
Rep '    if V.sheet then return end
    if V.panel then P.pointer(kind, x, y, id); return end' '    if not S then return end
    if V.sheet then return end
    if V.panel then P.pointer(kind, x, y, id); return end'
# snapshot: a main-screen snapshot has "menu" instead of a state
Rep '    if m.s then S = ints(m.s) end' '    if m.menu then
        if S and C then A.cheatClean() end
        S = nil; V.menu = m.menu; V.gm = nil; V.code = nil; V.sheet = nil; V.epoch = nil; V.netAuto = nil
        for id in pairs(peers) do peers[id] = nil end
    end
    if m.s then
        S = ints(m.s); V.menu = nil; V.code = m.code; V.sub = nil
        if m.gm and m.gm ~= V.gm then
            V.gm = m.gm
            V.mode = (m.gm == "duo") and "bot" or "solo"
        end
    end'
# frame: the main screen
Rep '    if not S or not C then
        now = now + dt
        if now - V.hello > 1 and this.Server then V.hello = now; this.scriptObject:CallServer(this.Server, "Hello") end' '    if not S or not C then
        now = now + dt
        if now - V.hello > ((V.menu and C) and 3 or 1) and this.Server then V.hello = now; this.scriptObject:CallServer(this.Server, "Hello") end
        if V.menu and C then
            if not R3 then local v3 = rawget(_G, "HF3D_VIEW"); if v3 and v3.on then R3 = v3; pcall(function() local found, raw = this.Root:GetComponentByType(typeof(sg.UI.RawImage)); if found then raw.color = sg.Color.New(0, 0, 0, 0) end end) end end
            -- the self-test goes straight into its own quick camp
            -- (a Scene marker FM_Demo_single / _duo / _multi opens that mode instead, for checks without a finger)
            if (V.demo or V.demoGm) and not V.entering then local g = V.demoGm or "quick"; A.enter(g, (g == "duo" or g == "multi") and "auto" or "own") end
            A.drawMenu()
            local toast = V.toast
            if toast and now < toast.untilAt then local w = ulen(toast.t) * 19 + 50; G.pill(W / 2 - w / 2, H - 78, w, 44, "#22382cee"); G.text(toast.t, W / 2, H - 55, 22, "#fff3d6", "center", w) end
            G.finish(); return
        end'
# the main screen itself, in front of the frame function
Rep 'function A.frame(dt)' @'
-- ---- main screen (2026-11-22, HealingForest3D): the four modes of the prototype, chosen by button. Quick and Single
-- open the player's own camp; Duo and Multi are rooms shared with friends: one makes the room and tells the others its
-- 4-digit code. V.menu (from the server): mode -> true or the room code, where there is a camp to continue.
local MODES = {
    { gm = "quick", name = "Quick", tag = "약 20분", desc = "건설과 꾸미기 없이, 목공소 설계도 4채와 테이블만으로 별 다섯까지 가요." },
    { gm = "single", name = "Single", tag = "기본", desc = "낮에는 채집·개간·건설, 밤에는 요리와 서빙. 자유 건설과 꾸미기가 있어요." },
    { gm = "duo", name = "Duo", tag = "2인 협동", desc = "Quick과 같은 밸런스의 2인 협동. 친구와 협동 미니게임을 함께해요." },
    { gm = "multi", name = "Multi", tag = "함께 꾸리는 마을", desc = "여러 사람이 한 마을에서 각자 미니게임을 해요. 돈·재료·건물은 함께 써요." } }
function A.enter(gm, how, code)
    if V.entering and now - V.entering < 2 then return end
    V.entering = now
    A.send("Enter", { gm = gm, how = how, code = code }, function(r)
        V.entering = nil
        if r and r.ok == false then A.say(r.say or "들어가지 못했어요") end
    end)
end
function A.canLeave() return S ~= nil and not S.open and not V.panel and not V.place and not V.sheet and not V.lock and not cat.path end
function A.leave()
    if not A.canLeave() then A.say("낮에 창과 미니게임이 없을 때 메인으로 갈 수 있어요"); return end
    A.send("Leave", {}, function() end)
end
function A.drawMenu()
    -- behind the buttons the camp stands empty and the view drifts a little
    if R3 then
        R3.Look(.5 + sin(now * .12) * .03, .5, 1)
        pcall(R3.Sync, { { key = "workshop", model = "workshop", x = .198, y = .2 }, { key = "counter", model = "counter", x = .5, y = .365 },
            { key = "t1", model = "table", x = .485, y = .64 }, { key = "cat", model = "cat", x = .44, y = .47, h = abs(sin(now * 2)) * .05 } })
        G.rect(0, 0, W, H, "#16261c99")
    else G.rect(0, 0, W, H, "#1f3a2b") end
    local sub = V.sub
    if not sub then
        G.text("힐링포레스트 3D", W / 2, 84, 46, "#fff3d6", "center", 700)
        G.text("모드를 골라요", W / 2, 134, 20, "#ffd84a", "center", 400)
        for i, m in ipairs(MODES) do
            local y = 176 + (i - 1) * 118; local has = V.menu[m.gm]
            G.rr(W / 2 - 385, y - 5, 770, 106, "#5a3a22"); G.rr(W / 2 - 380, y, 760, 96, "#fff3d6")
            G.text(m.name, W / 2 - 352, y + 30, 30, "#3a2718", "left", 200)
            G.pill(W / 2 - 220, y + 14, 150, 30, "#e8873a"); G.text(m.tag, W / 2 - 145, y + 30, 16, "#ffffff", "center", 150)
            G.text(m.desc, W / 2 - 352, y + 68, 15, "#8a6540", "left", 520)
            local label = (m.gm == "duo" or m.gm == "multi") and "친구와" or (has and "이어 하기" or "시작")
            G.button(W / 2 + 196, y + 22, 160, 52, label, function()
                if m.gm == "duo" or m.gm == "multi" then V.sub = { gm = m.gm, name = m.name, code = "" } else A.enter(m.gm, "own") end
            end, true, "ember", 0, 22)
        end
        return
    end
    -- Duo / Multi: make a room, type a friend's code, or go back into the last room
    local has = V.menu[sub.gm]
    G.rr(W / 2 - 345, 60, 690, 600, "#5a3a22"); G.rr(W / 2 - 340, 65, 680, 590, "#fff3d6")
    G.text(sub.name .. " · 친구와 함께", W / 2, 104, 30, "#3a2718", "center", 600)
    G.text("방을 만든 사람이 코드 4자리를 알려 주면, 친구는 그 코드를 눌러 들어와요.", W / 2, 142, 15, "#8a6540", "center", 640)
    G.button(W / 2 - 300, 170, 290, 54, "방 만들기", function() A.enter(sub.gm, "create") end, true, "ember", 0, 22)
    G.button(W / 2 + 10, 170, 290, 54, type(has) == "string" and ("이어 하기 · " .. has) or "이어 할 방 없음", function() A.enter(sub.gm, "resume") end, has ~= nil, nil, 0, 20)
    G.text("코드로 들어가기", W / 2, 258, 20, "#3a2718", "center", 400)
    for i = 1, 4 do
        local x = W / 2 - 150 + (i - 1) * 78
        G.rr(x, 280, 66, 70, "#f6e2b3"); G.text(sub.code:sub(i, i), x + 33, 316, 38, "#3a2718", "center", 66)
    end
    local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "지움", "0", "입장" }
    for i, k in ipairs(keys) do
        local cx, cy = W / 2 - 165 + ((i - 1) % 3) * 112, 368 + floor((i - 1) / 3) * 62
        local on = true
        if k == "입장" then on = #sub.code == 4 elseif k ~= "지움" then on = #sub.code < 4 end
        G.button(cx, cy, 104, 54, k, function()
            if k == "지움" then sub.code = sub.code:sub(1, -2)
            elseif k == "입장" then A.enter(sub.gm, "join", sub.code)
            else sub.code = sub.code .. k end
        end, on, k == "입장" and "ember" or (k == "지움" and "ghost" or "dark"), 0, 22)
    end
    G.button(W / 2 - 300, 622, 120, 24, "뒤로", function() V.sub = nil end, true, "ghost", 0, 15)
end
function A.frame(dt)
'@
Rep '    pcall(function() V.demo = this.serviceApi.world:Find("FM_Demo", typeof(sg.WorldObject)) ~= nil end)' '    pcall(function() V.demo = this.serviceApi.world:Find("FM_Demo", typeof(sg.WorldObject)) ~= nil end)
    for _, g in ipairs({ "single", "duo", "multi" }) do pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g end end) end'
# the self-test presses a spot where its icon is drawn; entering a room puts the view back over the camp
Rep '{ function() V.mode = "solo"; A.pointer("down", .875 * W, .64 * H, 97) end' '{ function() V.mode = "solo"; B.tapSpot(.875, .64) end'
Rep '{ function() A.pointer("down", .5 * W, .25 * H, 97) end, function() return V.sheet ~= nil end, "the cooking sheet opens" }' '{ function() B.tapSpot(.5, .25) end, function() return V.sheet ~= nil end, "the cooking sheet opens" }'
Rep '{ function() A.pointer("down", .198 * W, .2 * H, 97) end, function() return V.sheet ~= nil end, "the workshop sheet opens" }' '{ function() B.tapSpot(.198, .2) end, function() return V.sheet ~= nil end, "the workshop sheet opens" }'
Rep 'function B.script()' 'function B.tapSpot(x, y)
    local best, bd = nil, 1
    for _, s in ipairs(C.spots) do local d = hypot(s.x - x, s.y - y); if d < bd then bd = d; best = s end end
    if best then local sx, sy = A.spotAt(best); A.pointer("down", sx, sy, 97) end
end
function B.script()'
Rep '        S = ints(m.s); V.menu = nil; V.code = m.code' '        if V.menu and R3 then R3.Look(.5, .5, 1) end
        S = ints(m.s); V.menu = nil; V.code = m.code'
if ($script:fail) { "FAILED $($script:fail)"; exit 1 }
[IO.File]::WriteAllText($Out, $script:t, (New-Object Text.UTF8Encoding($false)))
"patched ok -> $Out"
