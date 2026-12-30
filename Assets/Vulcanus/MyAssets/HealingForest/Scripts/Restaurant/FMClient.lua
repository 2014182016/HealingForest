-- Fixed-map camp client (ClientScriptObject FM_Client): a port of output/prototype/site/index.html (user request
-- 2026-11-13, "프로토타입의 내용이 최우선"). The whole game is drawn on one 1280 x 720 stage inside the UI entity FM_Root:
-- every picture and label is a pooled clone of FM_Root's first child (a RawImage with a TMP label under it), placed
-- each frame like a canvas. Rules, money and timers live on the server (FMServer / FMRules); this script draws the
-- snapshot, walks the cat, judges its mini-games (marks 0..100) and reports them.
-- APIs (docs-confirmed 2026-11-13): UIService:Instantiate, UIEntity anchoredPosition / sizeDelta / localEulerAngles /
-- SetParent / SetActive, RawImage texture / uvRect / color, TMP_Text text / color (rich text tags for size and
-- alignment), RectTransform:ScreenToLocalPoint / rect, InputService.OnActionPosition ("Touch", with pointerId),
-- AudioSource pitch / volume / Play, ScriptObject:CallServer.
---@class FMClient: MetaTables
---@type FMClient: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)
this.Server = __EX_VARIABLE__.serverScript()
this.Root = __EX_VARIABLE__.uiEntity()
this.TexMap = __EX_VARIABLE__.asset.texture2D()
this.TexBg1 = __EX_VARIABLE__.asset.texture2D()
this.TexBg2 = __EX_VARIABLE__.asset.texture2D()
this.TexBg3 = __EX_VARIABLE__.asset.texture2D()
this.TexS1 = __EX_VARIABLE__.asset.texture2D()
this.TexS2 = __EX_VARIABLE__.asset.texture2D()
this.TexChar = __EX_VARIABLE__.asset.texture2D()
this.TexIntro = __EX_VARIABLE__.asset.texture2D()
this.TexIntroStk = __EX_VARIABLE__.asset.texture2D()
this.TexUi = __EX_VARIABLE__.asset.texture2D()
this.TexOrn = __EX_VARIABLE__.asset.texture2D()

local W, H = 1280, 720
local sin, cos, floor, ceil, max, min, abs, sqrt, pi = math.sin, math.cos, math.floor, math.ceil, math.max, math.min, math.abs, math.sqrt, math.pi
local json, input, ui
local now, S, C = 0, nil, nil
-- Shared (online) panels need the same random numbers on both screens: while NETRNG.s is set, the game logic of this
-- file draws from a seeded generator; drawing and effects (NETRNG.vis > 0) keep using the engine's own.
local NETRNG = { s = nil, vis = 0 }
local engineRandom = math.random
local math = setmetatable({ random = function(a, b)
    if NETRNG.s == nil or NETRNG.vis > 0 then
        if a == nil then return engineRandom() elseif b == nil then return engineRandom(a) end
        return engineRandom(a, b)
    end
    NETRNG.s = (NETRNG.s * 16807) % 2147483647
    local r = (NETRNG.s - 1) / 2147483646
    if a == nil then return r end
    if b == nil then a, b = 1, a end
    return a + floor(r * (b - a + 1))
end }, { __index = math })
local A, G, P, KIND = {}, { cells = {}, n = 0, used = 0, k = 1, alpha = 1, tex = {} }, {}, {}
local V = { mode = "solo", sound = true, pending = {}, late = {}, shown = {}, seq = 0, gv = {}, buttons = {}, hello = -9, sounds = {}, soundAt = 0 }
local cat = { x = .44, y = .31, face = 1, carry = false }
local pal = { x = .5, y = .33, face = 1 }
-- other players in the same shared camp (2026-11-18), by player id: { x, y, tx, ty (where they walk to), face, carry }
local peers = {}
-- cheat tools kept on this client only: fixed mini-game level (0 = follows the rating), fast walk, state read-out,
-- and which page and mini-game step the cheat sheet shows. Everything else about cheats is in S.cheat (server).
local CH = { level = 0, dash = false, dbg = false, page = 1, step = 1 }

local function rnd(a, b) return a + math.random() * (b - a) end
local function clamp(v, a, b) return max(a, min(b, v)) end
local function hypot(a, b) return sqrt(a * a + b * b) end
local function avg(t) local s = 0; for _, v in ipairs(t) do s = s + v end; return #t > 0 and s / #t or 0 end
local function gs() return (math.random() + math.random() + math.random() - 1.5) * 2 end
local function ulen(s) local _, n = s:gsub("[^\128-\191]", ""); return n end
local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end
local function first(t) for _, v in pairs(t) do return v end end
local function shuffle(t) for i = #t, 2, -1 do local j = math.random(i); t[i], t[j] = t[j], t[i] end; return t end
-- cjson gives every number as a float ("3.0"); whole values become integers again so they print as written
local function ints(t)
    if not math.type then return t end
    for k, v in pairs(t) do
        if type(v) == "table" then ints(v) elseif math.type(v) == "float" and v == floor(v) then t[k] = math.tointeger(v) end
    end
    return t
end

-- ---- atlas: name = { texture, u, v, width, height (uv), aspect }. Written by output/tools/sprites/fm_atlas.ps1 ----
local R = {
    arrow = { 6, 0.2041, 0.05811, 0.0625, 0.0625, 1 }, axe = { 5, 0.70605, 0.34619, 0.125, 0.25, 0.5 }, b_campfire = { 6, 0.33398, 0.50195, 0.16406, 0.16406, 1 },
    b_garden = { 6, 0.66602, 0.66797, 0.16406, 0.16406, 1 }, b_market = { 6, 0.33398, 0.66797, 0.16406, 0.16406, 1 }, b_mushlog = { 6, 0.5, 0.66797, 0.16406, 0.16406, 1 },
    b_ruin = { 6, 0.83203, 0.66797, 0.16406, 0.16406, 1 }, b_tent = { 6, 0.00195, 0.50195, 0.16406, 0.16406, 1 }, b_workshop = { 6, 0.16797, 0.50195, 0.16406, 0.16406, 1 },
    bg_bench = { 3, 0.00049, 0.71924, 0.49902, 0.28027, 1.77778 }, bg_board = { 4, 0.50024, 0.5718, 0.49951, 0.42783, 1.77778 }, bg_camp = { 3, 0.50049, 0.71924, 0.49902, 0.28027, 1.77778 },
    bg_clam = { 2, 0.50049, 0.71924, 0.49902, 0.28027, 1.77778 }, bg_fish = { 2, 0.00049, 0.71924, 0.49902, 0.28027, 1.77778 }, bg_garden = { 2, 0.00049, 0.43799, 0.49902, 0.28027, 1.77778 },
    bg_grate = { 3, 0.00049, 0.43799, 0.49902, 0.28027, 1.77778 }, bg_herb = { 4, 0.00024, 0.5718, 0.49951, 0.42783, 1.77778 }, bg_mush = { 2, 0.50049, 0.15674, 0.49902, 0.28027, 1.77778 },
    bg_pan = { 3, 0.00049, 0.15674, 0.49902, 0.28027, 1.77778 }, bg_pot = { 3, 0.50049, 0.43799, 0.49902, 0.28027, 1.77778 }, bg_rice = { 3, 0.50049, 0.15674, 0.49902, 0.28027, 1.77778 },
    bg_rock = { 2, 0.00049, 0.15674, 0.49902, 0.28027, 1.77778 }, bg_tree = { 2, 0.50049, 0.43799, 0.49902, 0.28027, 1.77778 }, block = { 5, 0.48926, 0.14063, 0.2002, 0.17139, 1.16809 },
    can = { 6, 0.58984, 0.375, 0.15625, 0.125, 1.25 }, carrot = { 5, 0.2041, 0.12451, 0.14063, 0.1875, 0.75 }, cat = { 6, 0.30811, 0.12256, 0.1001, 0.1001, 1 },
    cat_carry = { 6, 0.41016, 0.12256, 0.1001, 0.1001, 1 }, cat_walk = { 6, 0.51221, 0.12256, 0.1001, 0.1001, 1 }, check = { 6, 0.68262, 0.05811, 0.0625, 0.0625, 1 },
    chip = { 6, 0.14453, 0.01074, 0.0625, 0.03906, 1.6 }, chisel = { 6, 0.00195, 0.35156, 0.05469, 0.14844, 0.36842 }, circle = { 6, 0.61816, 0.05811, 0.0625, 0.0625, 1 },
    clam = { 6, 0.77441, 0.51611, 0.2002, 0.1499, 1.3355 }, cookfish = { 5, 0.00195, 0.31396, 0.5, 0.28223, 1.77163 }, dirt = { 6, 0.00195, 0.05176, 0.2002, 0.06885, 2.9078 },
    fish = { 6, 0.26074, 0.3667, 0.2002, 0.1333, 1.50183 }, flame = { 6, 0.58496, 0.05811, 0.03125, 0.0625, 0.5 }, glow = { 6, 0.74707, 0.05811, 0.0625, 0.0625, 1 },
    icons = { 5, 0.00195, 0.59814, 0.3999, 0.3999, 1 }, knife = { 6, 0.05859, 0.3667, 0.2002, 0.1333, 1.50183 }, leaf = { 5, 0.50391, 0.32959, 0.2002, 0.2666, 0.75092 },
    lid = { 6, 0.00195, 0.00684, 0.14063, 0.04297, 3.27273 }, log = { 6, 0.69434, 0.14746, 0.2002, 0.0752, 2.66234 }, mallow = { 6, 0.70215, 0.50977, 0.07031, 0.15625, 0.45 },
    mushroom = { 5, 0.34668, 0.12451, 0.14063, 0.1875, 0.75 }, otter = { 6, 0.104, 0.12256, 0.1001, 0.1001, 1 }, otter_sit = { 6, 0.00195, 0.12256, 0.1001, 0.1001, 1 },
    p_counter = { 6, 0.16797, 0.83398, 0.16406, 0.16406, 1 }, p_dish_carrot = { 5, 0.69141, 0.14795, 0.16406, 0.16406, 1 }, p_dish_rice = { 6, 0.83203, 0.83398, 0.16406, 0.16406, 1 },
    p_dish_skewer = { 6, 0.00195, 0.66797, 0.16406, 0.16406, 1 }, p_ladle = { 6, 0.00195, 0.83398, 0.16406, 0.16406, 1 }, p_peddler = { 6, 0.33398, 0.83398, 0.16406, 0.16406, 1 },
    p_pickaxe = { 6, 0.5, 0.83398, 0.16406, 0.16406, 1 }, p_sand = { 6, 0.66602, 0.83398, 0.16406, 0.16406, 1 }, p_table = { 6, 0.16797, 0.66797, 0.16406, 0.16406, 1 },
    pan = { 6, 0.42188, 0.2373, 0.2002, 0.1123, 1.78261 }, penguin = { 6, 0.82813, 0.24951, 0.1001, 0.1001, 1 }, penguin_sit = { 6, 0.20605, 0.12256, 0.1001, 0.1001, 1 },
    pill2 = { 6, 0.20898, 0.01855, 0.0625, 0.03125, 2 }, pill4 = { 6, 0.27344, 0.01855, 0.125, 0.03125, 4 }, pill8 = { 6, 0.40039, 0.01855, 0.25, 0.03125, 8 },
    px = { 6, 0.85649, 0.04399, 0.00381, 0.00381, 1 }, rabbit = { 6, 0.62402, 0.24951, 0.1001, 0.1001, 1 }, rabbit_sit = { 6, 0.72607, 0.24951, 0.1001, 0.1001, 1 },
    ring = { 6, 0.00195, 0.22461, 0.125, 0.125, 1 }, ringthin = { 6, 0.46289, 0.375, 0.125, 0.125, 1 }, rock = { 6, 0.5, 0.50879, 0.2002, 0.15723, 1.27329 },
    rr2 = { 6, 0.74805, 0.375, 0.25, 0.125, 2 }, rr4 = { 6, 0.33301, 0.05811, 0.25, 0.0625, 4 }, rr = { 6, 0.12891, 0.22461, 0.125, 0.125, 1 },
    saw = { 6, 0.25586, 0.23242, 0.16406, 0.11719, 1.4 }, skewer = { 6, 0.65234, 0.02734, 0.2002, 0.02246, 8.91304 }, spear = { 5, 0.44629, 0.62305, 0.04004, 0.375, 0.10677 },
    sprout = { 6, 0.61426, 0.12891, 0.07813, 0.09375, 0.83333 }, star = { 6, 0.81152, 0.05811, 0.0625, 0.0625, 1 }, tri = { 6, 0.26855, 0.05811, 0.0625, 0.0625, 1 },
    -- 2026-12-02: the glossy rating star in full colour (gstar = earned, gstar0 = not yet), pasted into the free top
    -- right of fm_s1.png at (996, 4) and (1260, 4), 256 px each; not in fm_atlas_rects.txt (see fm_atlas.ps1)
    gstar = { 5, 0.48633, 0.87305, 0.125, 0.125, 1 }, gstar0 = { 5, 0.61523, 0.87305, 0.125, 0.125, 1 },
    gem = { 5, 0.75195, 0.87305, 0.125, 0.125, 1 }, -- the gem shop's gem at (1540, 4), drawn by output/tools/sprites/gem_icon.ps1
    -- 2026-12-24 (user: "ui 디자인 개선은 먼저 tripo로 원화 그리기 진행"): texture 10 = TexUi (UI/FixedMap/fm_ui.png), cut from Tripo pictures by
    -- output/tools/sprites/tripo_ui_atlas.ps1: bar frame, window planks, scroll, glossy fill (white, tinted), feathered band,
    -- toast strip, the walk marker, the guide arrow, the acorn knob, badges, letters, paw print, gramophone
    u_frame = { 10, 0.00391, 0.87012, 0.55566, 0.12598, 4.4109 },
    u_blue = { 10, 0.00391, 0.74316, 0.52637, 0.12012, 4.3821 },
    u_night = { 10, 0.00391, 0.62793, 0.51855, 0.11035, 4.6991 },
    u_scroll = { 10, 0.00391, 0.49609, 0.55371, 0.12109, 4.5726 },
    u_gloss = { 10, 0.00391, 0.4043, 0.56641, 0.08008, 7.0732 },
    u_band = { 10, 0.00391, 0.30469, 0.25, 0.08203, 3.0476 },
    u_toast = { 10, 0.00391, 0.23047, 0.375, 0.0625, 6 },
    u_arrow = { 10, 0.58594, 0.48828, 0.21875, 0.25, 0.875 },   -- (2026-12-28: drawn by output/tools/sprites/guide_arrow.ps1, not on Tripo)
    u_acorn = { 10, 0.83984, 0.83984, 0.12891, 0.15625, 0.825 },
    u_moon = { 10, 0.83984, 0.67773, 0.15527, 0.15625, 0.9938 },
    u_tools = { 10, 0.83984, 0.5166, 0.15625, 0.15527, 1.0063 },
    u_bolt = { 10, 0.83984, 0.35352, 0.15625, 0.15625, 1 },
    -- the attendance garland and the head ornaments (2026-12-24, output/tools/sprites/orn_atlas.ps1 -> fm_orn.png); its charms
    -- orn_01 .. orn_24 stand in cells of an eighth, eight in a row from the top left (added below)
    orn_post = { 11, 0.00391, 0.26563, 0.25781, 0.35156, 0.73333 }, orn_tag = { 11, 0.30469, 0.3252, 0.23438, 0.29199, 0.80268 },
    orn_bag = { 11, 0.54688, 0.34375, 0.23242, 0.27344, 0.85 },
    ci_pin_sprout = { 11, 0.79297, 0.51563, 0.10156, 0.10156, 1 }, ci_pin_berry = { 11, 0.89648, 0.51563, 0.10156, 0.10156, 1 },
    ci_pin_cream = { 11, 0.79297, 0.41211, 0.10156, 0.10156, 1 }, ci_pin_melon = { 11, 0.89648, 0.41211, 0.10156, 0.10156, 1 },
    ci_pin_crown = { 11, 0.79297, 0.30859, 0.10156, 0.10156, 1 }, ci_pin_donut = { 11, 0.89648, 0.30859, 0.10156, 0.10156, 1 },
    ci_pin_ribbon = { 11, 0.79297, 0.20508, 0.10156, 0.10156, 1 }, ci_pin_star = { 11, 0.89648, 0.20508, 0.10156, 0.10156, 1 },
    u_att = { 11, 0.0293, 0.00586, 0.22656, 0.22656, 1 },   -- (the attendance calendar, drawn by orn_atlas.ps1)
    -- (the fat white paw print at (704, 840), 160 px, of the same sheet is the picture of the model fx_paw, make_props.ps1)
    u_gram = { 10, 0.83984, 0.15234, 0.1416, 0.19531, 0.725 },
    -- the round HUD buttons at (996, 268), (1260, 268), (1540, 268) and (996, 536), drawn by output/tools/sprites/hud_icons.ps1
    -- (2026-12-24: chat, hudset, hudcheat, hudnb and hudbuild are Tripo pictures in the same places now, and three new ones
    -- stand down the right edge at (1804, 4), (1804, 268), (1804, 536), 240 px: output/tools/sprites/tripo_menu_icons.ps1)
    hudshop = { 5, 0.88086, 0.88086, 0.11719, 0.11719, 1 }, hudatt = { 5, 0.88086, 0.75195, 0.11719, 0.11719, 1 }, gift = { 5, 0.88086, 0.62109, 0.11719, 0.11719, 1 },
    chat = { 5, 0.48633, 0.74414, 0.125, 0.125, 1 }, hudset = { 5, 0.61523, 0.74414, 0.125, 0.125, 1 }, hudcheat = { 5, 0.75195, 0.74414, 0.125, 0.125, 1 },
    hudbook = { 5, 0.48633, 0.61328, 0.125, 0.125, 1 }, hudnb = { 5, 0.61523, 0.61328, 0.125, 0.125, 1 }, hudbuild = { 5, 0.75195, 0.61328, 0.125, 0.125, 1 },
    -- Meshy-made pictures pasted by output/tools/sprites/meshy_ui_atlas.ps1 (2026-12-15): the recipe card, and the marshmallow
    -- game's campfire (384, 1792, 320 x 256), white marshmallow (704, 1792; tinted by how toasted it is) and stick (960, 1792, 640 x 64)
    roastfire = { 5, 0.1875, 0, 0.15625, 0.125, 1.378 }, mallow = { 5, 0.34375, 0, 0.125, 0.125, 1 }, roaststick = { 5, 0.46875, 0.09375, 0.3125, 0.03125, 10 }, roastflame = { 5, 0.83789, 0.45508, 0.125, 0.125, 1 },
    recipebook = { 5, 0.00195, 0.69812, 0.09998, 0.09998, 1 },   -- the counter's recipe sign by day: the wooden menu board of the R.icons grid (cell 9, never used by ICON; 2026-12-16 user: "레시피 이미지는 이걸로"); was a book, then Meshy pictures at (1716, 860), now unused   -- hudnb at (1260, 536): the neighbour book (2026-12-09)
    trunk = { 5, 0.00195, 0.06201, 0.2002, 0.25, 0.80078 }, map = { 1, 0, 0, 1, 1, 1.77778 },
    ending_1 = { 4, 0.00024, 0.28609, 0.33276, 0.28497, 1.77734 }, ending_prep = { 4, 0.3335, 0.28609, 0.33276, 0.28497, 1.77734 }, ending_sky = { 4, 0.66675, 0.28609, 0.33276, 0.28497, 1.77734 },
    ending_3 = { 4, 0.00024, 0.00037, 0.33276, 0.28497, 1.77734 }, ending_2 = { 4, 0.3335, 0.00037, 0.33276, 0.28497, 1.77734 },
    title_bg = { 4, 0.66675, 0.00037, 0.33276, 0.28497, 1.77734 } }
-- the character screen's icons (2026-12-01, texture 7 = TexChar, UI/FixedMap/fm_char.png): items from Tripo pictures,
-- faces from the Pspsps face textures. Written by output/tools/sprites/char_atlas.ps1 (char_atlas_rects.txt).
for k, v in pairs({
    ci_hat_hiking = { 7, 0.00098, 0.87598, 0.12305, 0.12305, 1 },
    ci_glasses_red = { 7, 0.12598, 0.87598, 0.12305, 0.12305, 1 },
    ci_hat_straw = { 7, 0.25098, 0.87598, 0.12305, 0.12305, 1 },
    ci_hat_chef = { 7, 0.37598, 0.87598, 0.12305, 0.12305, 1 },
    ci_hat_beanie = { 7, 0.50098, 0.87598, 0.12305, 0.12305, 1 },
    ci_glasses_round = { 7, 0.62598, 0.87598, 0.12305, 0.12305, 1 },
    ci_glasses_sun = { 7, 0.75098, 0.87598, 0.12305, 0.12305, 1 },
    ci_glasses_heart = { 7, 0.87598, 0.87598, 0.12305, 0.12305, 1 },

    ci_body_bag = { 7, 0.37598, 0.75098, 0.12305, 0.12305, 1 },
    ci_bag_backpack = { 7, 0.50098, 0.75098, 0.12305, 0.12305, 1 },
    ci_tool_pan = { 7, 0.62598, 0.75098, 0.12305, 0.12305, 1 },
    ci_tool_spade = { 7, 0.75098, 0.75098, 0.12305, 0.12305, 1 },
    ci_tool_baton = { 7, 0.87598, 0.75098, 0.12305, 0.12305, 1 },
    ci_tool_whirligig = { 7, 0.00098, 0.62598, 0.12305, 0.12305, 1 },
    ci_tool_fish = { 7, 0.12598, 0.62598, 0.12305, 0.12305, 1 },
    ci_tool_meat = { 7, 0.25098, 0.62598, 0.12305, 0.12305, 1 },
    ci_grill = { 7, 0.37598, 0.62598, 0.12305, 0.12305, 1 },
    ci_face_03 = { 7, 0.50098, 0.62598, 0.12305, 0.12305, 1 },
    ci_face_04 = { 7, 0.62598, 0.62598, 0.12305, 0.12305, 1 },
    ci_face_06 = { 7, 0.75098, 0.62598, 0.12305, 0.12305, 1 },
    ci_face_08 = { 7, 0.87598, 0.62598, 0.12305, 0.12305, 1 },
    ci_face_11 = { 7, 0.00098, 0.50098, 0.12305, 0.12305, 1 },
    ci_face_13 = { 7, 0.12598, 0.50098, 0.12305, 0.12305, 1 },
    ci_face_14 = { 7, 0.25098, 0.50098, 0.12305, 0.12305, 1 },
    ci_face_15 = { 7, 0.37598, 0.50098, 0.12305, 0.12305, 1 },
    ci_face_20 = { 7, 0.50098, 0.50098, 0.12305, 0.12305, 1 },
    ci_face_22 = { 7, 0.62598, 0.50098, 0.12305, 0.12305, 1 }
}) do R[k] = v end
-- the opening cutscene (2026-12-09): texture 8 = TexIntro (UI/FixedMap/fm_intro.jpg), 9 = TexIntroStk (fm_intro_stk.png),
-- written by output/tools/sprites/intro_atlas.ps1
for k, v in pairs({
    intro_0 = { 8, 0.00024, 0.6671, 0.33276, 0.33247, 1.77937 },
    intro_1 = { 8, 0.3335, 0.6671, 0.33276, 0.33247, 1.77937 },
    intro_2 = { 8, 0.66675, 0.6671, 0.33276, 0.33247, 1.77937 },
    intro_3 = { 8, 0.00024, 0.33377, 0.33276, 0.33247, 1.77937 },
    intro_4 = { 8, 0.3335, 0.33377, 0.33276, 0.33247, 1.77937 },
    intro_5 = { 8, 0.66675, 0.33377, 0.33276, 0.33247, 1.77937 },
    intro_6 = { 8, 0.00024, 0.00043, 0.33276, 0.33247, 1.77937 },
    intro_flip_1a = { 8, 0.3335, 0.20052, 0.13281, 0.13238, 1.78361 },
    intro_flip_2a = { 8, 0.4668, 0.20052, 0.13281, 0.13238, 1.78361 },
    intro_flip_2b = { 8, 0.6001, 0.20052, 0.13281, 0.13238, 1.78361 },
    intro_flip_3a = { 8, 0.7334, 0.20052, 0.13281, 0.13238, 1.78361 },
    intro_flip_3b = { 8, 0.8667, 0.20052, 0.13281, 0.13238, 1.78361 },
    intro_flip_4a = { 8, 0.3335, 0.03385, 0.13281, 0.13238, 1.78361 },
    intro_flip_4b = { 8, 0.4668, 0.03385, 0.13281, 0.13238, 1.78361 },
    intro_flip_5a = { 8, 0.6001, 0.03385, 0.13281, 0.13238, 1.78361 },
    intro_flip_5b = { 8, 0.7334, 0.03385, 0.13281, 0.13238, 1.78361 },
    intro_stk_cat = { 9, 0.00391, 0.17188, 0.09375, 0.76563, 0.97959 },
    intro_stk_penguin = { 9, 0.10547, 0.23438, 0.08301, 0.70313, 0.94444 },
    intro_stk_otter = { 9, 0.19629, 0.1875, 0.08008, 0.75, 0.85417 },
    intro_stk_rabbit = { 9, 0.28418, 0.09375, 0.07324, 0.84375, 0.69444 },
    intro_stk_bear = { 9, 0.36523, 0.17188, 0.08301, 0.76563, 0.86735 },
    intro_stk_raccoon = { 9, 0.45605, 0.21094, 0.10352, 0.72656, 1.13978 },
    intro_stk_owl = { 9, 0.56738, 0.17188, 0.08594, 0.76563, 0.89796 },
    intro_stk_fox = { 9, 0.66113, 0.15625, 0.10547, 0.78125, 1.08 },
    intro_stk_squirrel = { 9, 0.77441, 0.07813, 0.09961, 0.85938, 0.92727 },
}) do R[k] = v end
-- the build window's pictures (2026-12-13, texture 7 = TexChar, bottom half of fm_char.png): every model a build row puts
-- down, rendered by output/tools/sprites/build_thumbs.html and packed by build_thumbs_atlas.ps1 (build_thumbs_rects.txt)
for k, v in pairs({
    bt_bigfire = { 7, 0.00098, 0.43848, 0.06055, 0.06055, 1 },
    bt_brasslantern = { 7, 0.06348, 0.43848, 0.06055, 0.06055, 1 },
    bt_bulbline = { 7, 0.12598, 0.43848, 0.06055, 0.06055, 1 },
    bt_bush_flower_lite = { 7, 0.18848, 0.43848, 0.06055, 0.06055, 1 },
    bt_cart = { 7, 0.25098, 0.43848, 0.06055, 0.06055, 1 },
    bt_chair = { 7, 0.31348, 0.43848, 0.06055, 0.06055, 1 },
    bt_chime = { 7, 0.37598, 0.43848, 0.06055, 0.06055, 1 },
    bt_clambed = { 7, 0.43848, 0.43848, 0.06055, 0.06055, 1 },
    bt_crate = { 7, 0.50098, 0.43848, 0.06055, 0.06055, 1 },
    bt_dryrack = { 7, 0.56348, 0.43848, 0.06055, 0.06055, 1 },
    bt_fence = { 7, 0.62598, 0.43848, 0.06055, 0.06055, 1 },
    bt_flags = { 7, 0.68848, 0.43848, 0.06055, 0.06055, 1 },
    bt_fountain = { 7, 0.75098, 0.43848, 0.06055, 0.06055, 1 },
    bt_garden = { 7, 0.81348, 0.43848, 0.06055, 0.06055, 1 },
    bt_hammock = { 7, 0.87598, 0.43848, 0.06055, 0.06055, 1 },
    bt_herbbed = { 7, 0.93848, 0.43848, 0.06055, 0.06055, 1 },
    bt_leafpile = { 7, 0.00098, 0.37598, 0.06055, 0.06055, 1 },
    bt_lighthouse = { 7, 0.06348, 0.37598, 0.06055, 0.06055, 1 },
    bt_logtable = { 7, 0.12598, 0.37598, 0.06055, 0.06055, 1 },
    bt_mobile = { 7, 0.18848, 0.37598, 0.06055, 0.06055, 1 },
    bt_mushlog = { 7, 0.25098, 0.37598, 0.06055, 0.06055, 1 },
    bt_oven = { 7, 0.31348, 0.37598, 0.06055, 0.06055, 1 },
    bt_pier = { 7, 0.37598, 0.37598, 0.06055, 0.06055, 1 },
    bt_post_lantern = { 7, 0.43848, 0.37598, 0.06055, 0.06055, 1 },
    bt_quarry = { 7, 0.50098, 0.37598, 0.06055, 0.06055, 1 },
    bt_rainbow = { 7, 0.56348, 0.37598, 0.06055, 0.06055, 1 },
    bt_rock_group_lite = { 7, 0.62598, 0.37598, 0.06055, 0.06055, 1 },
    bt_rug = { 7, 0.68848, 0.37598, 0.06055, 0.06055, 1 },
    bt_sign = { 7, 0.75098, 0.37598, 0.06055, 0.06055, 1 },
    bt_smithy = { 7, 0.81348, 0.37598, 0.06055, 0.06055, 1 },
    bt_stage = { 7, 0.87598, 0.37598, 0.06055, 0.06055, 1 },
    bt_stonelamp = { 7, 0.93848, 0.37598, 0.06055, 0.06055, 1 },
    bt_stove = { 7, 0.00098, 0.31348, 0.06055, 0.06055, 1 },
    bt_streetlight = { 7, 0.06348, 0.31348, 0.06055, 0.06055, 1 },
    bt_swing = { 7, 0.12598, 0.31348, 0.06055, 0.06055, 1 },
    bt_tile_flowers = { 7, 0.18848, 0.31348, 0.06055, 0.06055, 1 },
    bt_tile_path = { 7, 0.25098, 0.31348, 0.06055, 0.06055, 1 },
    bt_tile_sand = { 7, 0.31348, 0.31348, 0.06055, 0.06055, 1 },
    bt_tile_stonepath = { 7, 0.37598, 0.31348, 0.06055, 0.06055, 1 },
    bt_tree_cherry = { 7, 0.43848, 0.31348, 0.06055, 0.06055, 1 },
    bt_well = { 7, 0.50098, 0.31348, 0.06055, 0.06055, 1 },
    bt_woodpile = { 7, 0.56348, 0.31348, 0.06055, 0.06055, 1 },
    bt_woodshed = { 7, 0.62598, 0.31348, 0.06055, 0.06055, 1 },
    bt_yacht = { 7, 0.68848, 0.31348, 0.06055, 0.06055, 1 },
}) do R[k] = v end
local ICON = { fish = 1, herb = 2, clam = 3, pan = 4, board = 5, soup = 7, carrot = 11, mush = 12, wood = 13, stone = 14, hammer = 15, rice = 16 }
local DISH = { carrot = "p_dish_carrot", skewer = "p_dish_skewer", rice = "p_dish_rice" }
local TOOLSPR = { spear = { "spear", 40, 40 }, axe = { "axe", 30, 20 }, pick = { "p_pickaxe", 36, 0 } }

-- ---- drawing: a pool of cells reused in call order every frame (later calls draw on top) ----
local hexCache = {}
local function hex(c)
    local v = hexCache[c]; if v then return v end
    local s = c:sub(2); local r, g, b, a
    if #s <= 4 then
        r = tonumber(s:sub(1, 1), 16) * 17; g = tonumber(s:sub(2, 2), 16) * 17; b = tonumber(s:sub(3, 3), 16) * 17
        a = #s == 4 and tonumber(s:sub(4, 4), 16) * 17 or 255
    else
        r = tonumber(s:sub(1, 2), 16); g = tonumber(s:sub(3, 4), 16); b = tonumber(s:sub(5, 6), 16)
        a = #s == 8 and tonumber(s:sub(7, 8), 16) or 255
    end
    v = { r / 255, g / 255, b / 255, a / 255 }; hexCache[c] = v; return v
end
function G.begin() G.n = 0; G.alpha = 1; V.buttons = {} end
function G.finish()
    for i = G.n + 1, G.used do local c = G.cells[i]; if c.on then c.on = false; c.ref:SetActive(false) end end
    G.used = G.n
end
function G.cell()
    G.n = G.n + 1
    local c = G.cells[G.n]
    if c then return c end
    if not G.template then return nil end
    local ref = ui:Instantiate(G.template)
    if not ref then return nil end
    ref:SetParent(this.Root, sg.Vector3.New(0, 0, 0))
    c = { ref = ref, on = false }
    local found, raw = ref:GetComponentByType(typeof(sg.UI.RawImage)); if found then c.raw = raw end
    local child = ref:GetChild(0)
    if child then local ok, label = child:GetComponentByType(typeof(sg.TextMeshProUGUI)); if ok then c.label = label end end
    G.cells[G.n] = c
    return c
end
-- One cell: a picture (texture index t, uv rectangle) centred at stage point (x, y) and / or a line of text.
function G.put(t, u, v, uw, vh, x, y, w, h, rot, r, g, b, a, text, tr, tg, tb, ta)
    local c = G.cell(); if not c then return end
    if not c.on then c.on = true; c.ref:SetActive(true) end
    local k = G.k
    local px, py, pw, ph = (x - W / 2) * k, (H / 2 - y) * k, w * k, h * k
    if c.x ~= px or c.y ~= py then c.x = px; c.y = py; c.ref.anchoredPosition = sg.Vector2.New(px, py) end
    if c.w ~= pw or c.h ~= ph then c.w = pw; c.h = ph; c.ref.sizeDelta = sg.Vector2.New(pw, ph) end
    rot = rot or 0
    if c.rot ~= rot then c.rot = rot; c.ref.localEulerAngles = sg.Vector3.New(0, 0, -rot) end
    if c.raw then
        if c.t ~= t then c.t = t; c.raw.texture = G.tex[t] end
        if c.u ~= u or c.v ~= v or c.uw ~= uw or c.vh ~= vh then c.u = u; c.v = v; c.uw = uw; c.vh = vh; c.raw.uvRect = sg.Rect.New(u, v, uw, vh) end
        a = a * G.alpha
        if c.r ~= r or c.g ~= g or c.b ~= b or c.a ~= a then c.r = r; c.g = g; c.b = b; c.a = a; c.raw.color = sg.Color.New(r, g, b, a) end
    end
    if c.label then
        text = text or ""
        if c.text ~= text then c.text = text; c.label.text = text end
        if text ~= "" then
            ta = (ta or 1) * G.alpha
            if c.tr ~= tr or c.tg ~= tg or c.tb ~= tb or c.ta ~= ta then c.tr = tr; c.tg = tg; c.tb = tb; c.ta = ta; c.label.color = sg.Color.New(tr, tg, tb, ta) end
        end
    end
end
-- sprite by height (canvas drawImage centred); flip mirrors, rot in degrees clockwise, tint optional
function G.spr(name, x, y, h, flip, rot, alpha, tint, ws)
    local r = R[name]; if not r then return end
    local w = h * r[6] * (ws or 1)
    local c = tint and hex(tint) or nil
    if flip then G.put(r[1], r[2] + r[4], r[3], -r[4], r[5], x, y, w, h, rot, c and c[1] or 1, c and c[2] or 1, c and c[3] or 1, (alpha or 1) * (c and c[4] or 1))
    else G.put(r[1], r[2], r[3], r[4], r[5], x, y, w, h, rot, c and c[1] or 1, c and c[2] or 1, c and c[3] or 1, (alpha or 1) * (c and c[4] or 1)) end
end
-- dark silhouette (a fish seen through the water)
function G.shade(name, x, y, h, flip, rot) G.spr(name, x, y, h, flip, rot, .42, "#08283a") end
-- only the top part of a sprite: its top edge at topY, keep = shown fraction of the height
function G.sprTop(name, x, topY, h, keep)
    local r = R[name]; if not r or keep <= 0 then return end
    keep = min(1, keep)
    G.put(r[1], r[2], r[3] + r[5] * (1 - keep), r[4], r[5] * keep, x, topY + h * keep / 2, h * r[6], h * keep, 0, 1, 1, 1, 1)
end
function G.shape(name, cx, cy, w, h, color, rot)
    local r = R[name]; local c = hex(color)
    G.put(r[1], r[2], r[3], r[4], r[5], cx, cy, w, h, rot, c[1], c[2], c[3], c[4])
end
function G.rect(x, y, w, h, color) G.shape("px", x + w / 2, y + h / 2, w, h, color) end
function G.circ(cx, cy, r, color) G.shape("circle", cx, cy, r * 2, r * 2, color) end
function G.ell(cx, cy, rx, ry, color) G.shape("circle", cx, cy, rx * 2, ry * 2, color) end
function G.ring(cx, cy, r, color, thin) G.shape(thin and "ringthin" or "ring", cx, cy, r * 2.1, r * 2.1, color) end
function G.ringE(cx, cy, rx, ry, color) G.shape("ringthin", cx, cy, rx * 2.08, ry * 2.08, color) end
function G.pill(x, y, w, h, color)
    if h > w then local q = h / w; G.shape(q > 6 and "pill8" or (q > 3 and "pill4" or "pill2"), x + w / 2, y + h / 2, h, w, color, 90)
    else local q = w / max(1, h); G.shape(q > 6 and "pill8" or (q > 3 and "pill4" or "pill2"), x + w / 2, y + h / 2, w, h, color) end
end
function G.rr(x, y, w, h, color) local q = w / max(1, h); G.shape(q > 3 and "rr4" or (q > 1.5 and "rr2" or "rr"), x + w / 2, y + h / 2, w, h, color) end
-- a big rounded box with a corner of radius r, from three plain rectangles and four corner circles (2026-11-29: the
-- 256 px "rr" picture stretched over a whole window made its curved edges step and shimmer). For an opaque colour only
-- (the parts overlap).
function G.rrs(x, y, w, h, color, r)
    r = min(r or 24, w / 2, h / 2)
    G.rect(x + r, y, w - 2 * r, h, color); G.rect(x, y + r, r, h - 2 * r, color); G.rect(x + w - r, y + r, r, h - 2 * r, color)
    G.circ(x + r, y + r, r, color); G.circ(x + w - r, y + r, r, color); G.circ(x + r, y + h - r, r, color); G.circ(x + w - r, y + h - r, r, color)
end
function G.line(x1, y1, x2, y2, color, width)
    local dx, dy = x2 - x1, y2 - y1
    G.shape("px", (x1 + x2) / 2, (y1 + y2) / 2, hypot(dx, dy), width, color, math.deg(math.atan(dy, dx)))
end
function G.dash(x1, y1, x2, y2, color, width)
    local len = hypot(x2 - x1, y2 - y1); local n = max(1, floor(len / 30))
    for i = 0, n - 1 do
        local a, b = i / n, (i + .55) / n
        G.line(x1 + (x2 - x1) * a, y1 + (y2 - y1) * a, x1 + (x2 - x1) * b, y1 + (y2 - y1) * b, color, width)
    end
end
function G.text(t, x, y, size, color, align, w, h)
    local c = hex(color); local r = R.px
    w = w or 1000; h = h or size * 1.6
    local cx = x
    if align == "left" then cx = x + w / 2 elseif align == "right" then cx = x - w / 2 end
    local s = "<size=" .. max(6, floor(size * G.k + .5)) .. ">" .. t
    if align == "left" then s = "<align=left>" .. s elseif align == "right" then s = "<align=right>" .. s end
    G.put(r[1], r[2], r[3], r[4], r[5], cx, y, w, h, 0, 1, 1, 1, 0, s, c[1], c[2], c[3], c[4])
end
function G.outlined(t, x, y, size, color)
    G.text(t, x + 2, y + 3, size, "#2a1a0ecc", "center"); G.text(t, x, y, size, color, "center")
end
-- ---- the drawn bars (2026-12-24, user: "프로그레스바 ui를 도형을 붙여 놓은 것처럼 만들지 말고, 디테일을 살려서 부드럽게 이어지는 형태로"):
-- G.s3: a long picture kept whole at both ends and stretched in the middle (cl, cr: the ends' share of it); taller than wide:
-- turned, its left end at the foot. G.fill: a rounded glossy filling up to f. G.gauge: the wooden bar with everything in it.
function G.s3(name, x, y, w, h, cl, cr, tint, alpha)
    local r = R[name]; local vert = h > w; local L, T = vert and h or w, vert and w or h
    local a, b = cl * r[6] * T, cr * r[6] * T
    if a + b > L then local k = L / (a + b); a = a * k; b = b * k end
    local c = tint and hex(tint) or nil; local cr1, cg, cb, ca = c and c[1] or 1, c and c[2] or 1, c and c[3] or 1, (alpha or 1) * (c and c[4] or 1)
    local function part(u0, uw, s, len)
        if len <= 0 then return end
        if vert then G.put(r[1], r[2] + r[4] * u0, r[3], r[4] * uw, r[5], x + w / 2, y + h - s - len / 2, len, T, -90, cr1, cg, cb, ca)
        else G.put(r[1], r[2] + r[4] * u0, r[3], r[4] * uw, r[5], x + s + len / 2, y + h / 2, len, T, 0, cr1, cg, cb, ca) end
    end
    part(cl, 1 - cl - cr, a - .5, L - a - b + 1); part(0, cl, 0, a); part(1 - cr, cr, L - b, b)
end
function G.fill(x, y, w, h, f, color)
    f = clamp(f or 1, 0, 1); if f <= .004 then return end
    if h > w then local l = max(w * .7, h * f); G.s3("u_gloss", x, y + h - l, w, l, .05, .05, color) else G.s3("u_gloss", x, y, max(h * .7, w * f), h, .05, .05, color) end
end
-- a small plain bar: a dark groove and its filling
function G.bar(x, y, w, h, f, color) G.pill(x - 3, y - 3, w + 6, h + 6, "#2a180ed9"); G.fill(x, y, w, h, f, color) end
-- x, y, w, h: the groove itself; the frame stands round it (G.gaugeT: its whole thickness). o: fill (0 .. 1) and col, zones
-- { from, to, colour } as parts of the bar, clean slabs with a rim (they melted into the bar until the user's "블러가 적용된게 이상해",
-- 2026-12-24); toast = the marshmallow strip instead of the wood;
-- at: where the acorn points (0 .. 1), atCol a tint while it is right
function G.gaugeT(h) return h / .44 end
function G.gauge(x, y, w, h, o)
    local vert = h > w; local L, g = vert and h or w, vert and w or h
    local T = G.gaugeT(g); local cap = .1 * R.u_frame[6] * T
    if vert then G.s3("u_frame", x - T * .29, y - cap, T, h + 2 * cap, .13, .125) else G.s3("u_frame", x - cap, y - T * .287, w + 2 * cap, T, .13, .125) end
    local function band(a, b, name, col, inset)
        a = clamp(a, 0, 1); b = clamp(b, 0, 1); if b - a <= .002 then return end
        local r = R[name]; local c = hex(col); local len = (b - a) * L
        if vert then G.put(r[1], r[2], r[3], r[4], r[5], x + w / 2, y + h - (a + b) / 2 * h, len, g - inset * 2, -90, c[1], c[2], c[3], c[4])
        else G.put(r[1], r[2], r[3], r[4], r[5], x + (a + b) / 2 * w, y + h / 2, len, g - inset * 2, 0, c[1], c[2], c[3], c[4]) end
    end
    -- a zone: the slab u_band, its two ends kept whole (always laid along the bar, so its light edge is on one side everywhere)
    local function slab(a, b, col)
        a = clamp(a, 0, 1); b = clamp(b, 0, 1); local len = (b - a) * L; if len < 3 then return end
        local r = R.u_band; local c = hex(col); local th = g - 2; local cap = min(len / 2, .09 * r[6] * th)
        local function part(u, uw, from, l)
            if l <= 0 then return end
            if vert then G.put(r[1], r[2] + r[4] * u, r[3], r[4] * uw, r[5], x + w / 2, y + h - from - l / 2, l, th, -90, c[1], c[2], c[3], 1)
            else G.put(r[1], r[2] + r[4] * u, r[3], r[4] * uw, r[5], x + from + l / 2, y + h / 2, l, th, 0, c[1], c[2], c[3], 1) end
        end
        part(.09, .82, a * L + cap - .5, len - 2 * cap + 1); part(0, .09, a * L, cap); part(.91, .09, b * L - cap, cap)
    end
    if o.toast then band(0, 1, "u_toast", "#ffffff", 1) end
    if o.fill then if vert then G.fill(x + 2, y + 1, w - 4, h - 2, o.fill, o.col or "#ffc15a") else G.fill(x + 1, y + 2, w - 2, h - 4, o.fill, o.col or "#ffc15a") end end
    for _, z in ipairs(o.zones or {}) do slab(z[1], z[2], z[3]) end
    if o.at then
        local v = clamp(o.at, 0, 1); local s = max(38, g * 1.35)
        if vert then
            local ay = y + h - v * h; G.rect(x, ay - 3, w, 6, "#3a2412"); G.rect(x + 1, ay - 1.5, w - 2, 3, "#fff8e4")
            G.spr("u_acorn", x + w + s * .5 - 3, ay, s, false, 90)
        else
            local ax = x + v * w; G.rect(ax - 3, y, 6, h, "#3a2412"); G.rect(ax - 1.5, y + 1, 3, h - 2, "#fff8e4")
            G.spr("u_acorn", ax, y - s * .5 + 3, s)
        end
    end
end
function G.icon(name, x, y, size)
    local r = R.icons; local i = (ICON[name] or 1) - 1
    G.put(r[1], r[2] + (i % 4) / 4 * r[4], r[3] + (1 - (floor(i / 4) + 1) / 4) * r[5], r[4] / 4, r[5] / 4, x, y, size, size, 0, 1, 1, 1, 1)
end
function G.dish(id, x, y, s) if DISH[id] then G.spr(DISH[id], x, y, s * 1.08) else G.icon(C.recipes[id].icon, x, y, s) end end
function G.full(name) local r = R[name] or R.map; G.put(r[1], r[2], r[3], r[4], r[5], W / 2, H / 2, W, H, 0, 1, 1, 1, 1) end
function G.arrow(dir, x, y, size, color) G.shape("arrow", x, y, size, size, color, ({ 180, 0, -90, 90 })[dir + 1]) end
function G.stars(x, y, size, on, total, gap)
    for i = 0, total - 1 do G.spr(i < on and "gstar" or "gstar0", x + i * gap, y, size * 1.15) end
end
-- a button: drawn now, and tappable until the next frame (layer 1 = on a sheet)
function G.button(x, y, w, h, label, fn, enabled, style, layer, size)
    local face = style == "ghost" and "#8a6540" or (style == "ember" and "#e8873a" or (style == "dark" and "#2c4a39" or "#5fae3f"))
    local edge = style == "ghost" and "#5a3a22" or (style == "ember" and "#b55f1e" or (style == "dark" and "#1b3226" or "#3d7f28"))
    if enabled == false then face = "#b9b09a"; edge = "#958c78" end
    local dn = enabled ~= false and A.held(x, y, w) and 3 or 0   -- (held down: it sinks)
    G.rr(x, y + 4, w, h, edge); G.rr(x, y + dn, w, h, face)
    G.text(label, x + w / 2, y + h / 2 + dn, size or 17, style == "dark" and "#c9d8c4" or "#fff3d6", "center", w)
    V.buttons[#V.buttons + 1] = { x = x, y = y, w = w, h = h + 4, fn = fn, on = enabled ~= false, layer = layer or 0 }
end

-- ---- sound: the Scene's effect sources, re-pitched (the prototype plays plain tones) ----
function A.tone(f, d, kind, vol)
    if not V.sound or (V.sfxK or 1) <= 0 or now - V.soundAt < .04 then return end
    vol = (vol or .1) * (V.sfxK or 1)
    V.soundAt = now
    local name = (kind == "sawtooth" or kind == "square") and "CR_SfxChop" or (kind == "triangle" and f >= 700 and "CR_SfxComplete" or "CR_SfxPickup")
    local src = V.sounds[name]
    if src == nil then
        src = false
        pcall(function()
            local e = this.serviceApi.world:Find(name, typeof(sg.WorldObject))
            if e then local found, a = e:GetComponentByType(typeof(sg.AudioSource)); if found and a then src = a end end
        end)
        V.sounds[name] = src
    end
    if src then pcall(function() src.pitch = clamp(f / 520, .5, 2.2); src.volume = clamp((vol or .1) * 6, .15, .8); src:Play() end) end
end
function A.say(t) V.toast = { t = t, untilAt = now + 2.6 } end
-- ---- background music. Every tune was made for this game and is rendered to a loop of its own, each on a Scene source
-- of its own (looping, started silent, mixed here by volume). Off with the sound or the cheat switch (V.bgmOff).
--   main screen  HF_BgmMenu   "숲의 아침"       (2026-12-01; output/tools/sfx/make_bgm_menu.pl)
--   day          HF_BgmDay    "모닥불 가는 길"  night  HF_BgmNight  "별 헤는 밤"   (2026-12-23, a strummed guitar, a whistle,
--                                               an accordion, a flute, no mallets or bells; output/tools/sfx/make_bgm_camp.pl)
-- The camp's tune follows the main screen, day and night, cross-fading over about two seconds, and goes on, quieter,
-- under a mini-game. (2026-12-23, user: "그냥 미니게임 BGM을 없애고, 낮 / 밤 BGM만 남겨줘": the mini-games had tunes of
-- their own until then - gathering, building, cooking and the fireworks - which took the camp's place while one was on
-- the screen. They and their Scene sources are gone.) A Scene without the main screen's source plays the day tune there.
-- The two endings have tunes of their own (2026-12-23, user: "마쉬멜로 엔딩과 불꽃놀이 엔딩에서는 별도의 BGM을 만들어줘";
-- make_bgm_camp.pl): HF_BgmMallow "마시멜로 굽는 밤" through the marshmallow ending's scene (V.sc.which "mallow") and
-- HF_BgmFin "불꽃 아래에서" through the last ending's scene ("fin") and its credits. Each begins from its start as its
-- scene opens and gives way to the camp's tune when it closes. A Scene without their sources keeps the camp's tune.
-- The gramophone's records (2026-12-24, FMRules C.tunes; make_bgm_camp.pl): waltz, beach, rain, picnic, and the tunes above.
local BGMV = { day = 0, night = 0, menu = 0, mallow = 0, fin = 0, waltz = 0, beach = 0, rain = 0, picnic = 0 }
A.bgmNames = { day = "HF_BgmDay", night = "HF_BgmNight", menu = "HF_BgmMenu", mallow = "HF_BgmMallow", fin = "HF_BgmFin", waltz = "HF_BgmWaltz", beach = "HF_BgmBeach", rain = "HF_BgmRain", picnic = "HF_BgmPicnic" }
-- how loud each tune plays (set from the files' mean levels, so they sound alike; the last ending a little fuller);
-- a tune not named here (the main screen) plays at .4.
A.bgmVol = { day = .9, night = .55, mallow = .55, fin = .9, waltz = .6, beach = .88, rain = 1, picnic = .64 }
function A.music(dt)
    if BGMV.src == nil then
        BGMV.src = false
        pcall(function()
            local s = {}
            for k, name in pairs(A.bgmNames) do
                local e = this.serviceApi.world:Find(name, typeof(sg.WorldObject))
                if e then local found, a = e:GetComponentByType(typeof(sg.AudioSource)); if found and a then s[k] = a end end
            end
            if s.day and s.night then BGMV.src = s; for _, a in pairs(s) do a.volume = 0; a:Play() end end
        end)
    end
    local s = BGMV.src; if not s then return end
    local on = V.sound and not V.bgmOff and (V.bgmK or 1) > 0
    local base = (S == nil and s.menu ~= nil) and "menu" or ((S ~= nil and S.open == true) and "night" or "day")
    local rec = not V.off and V.ward ~= true and A.tuneNow() or nil; if rec and s[rec] then base = rec end   -- (the gramophone's record)
    if rec ~= BGMV.rec then BGMV.rec = rec; if rec and s[rec] and BGMV[rec] < .02 then pcall(function() s[rec]:Play() end) end end   -- (from its beginning)
    local sc = V.sc; local ending = (sc and (sc.which == "fin" and "fin" or (sc.which == "mallow" and "mallow" or nil))) or (V.credits and "fin") or nil
    if ending and s[ending] then base = ending else ending = nil end
    if ending ~= BGMV.ending then
        BGMV.ending = ending
        if ending and BGMV[ending] < .02 then pcall(function() s[ending]:Play() end) end   -- from its beginning
    end
    local k = min(1, dt / .7)
    pcall(function()
        for key, a in pairs(s) do
            local want = 0
            -- under a mini-game the tune steps back (2026-12-23, user: "미니게임할 때는 BGM이 조금 낮춰줘": .4 of its
            -- loudness, it was .55); an ending's own game keeps more of its tune (.7)
            if on and key == base then want = V.panel and (ending and .7 or .4) or 1 end
            BGMV[key] = BGMV[key] + (want - BGMV[key]) * k
            a.volume = BGMV[key] * (A.bgmVol[key] or .4) * (V.bgmK or 1)
        end
    end)
end
-- ---- a sound of its own for every mini-game (2026-11-15, prototype SFX / SND). The 24 sounds are files made for this
-- game (output/tools/sfx/make_sfx.pl renders them; Audio/SFX/HF_Mini_<name>.wav), each on a Scene effect source of its
-- own named CR_Mini_<name>. SOUND: name -> { Scene source, pitch, loudness }. SND: step -> { sound, pitch } - steps that
-- share a sound play it at different pitches, so no two steps sound the same.
local SOUND = {}
for _, n in ipairs({ "splash", "sand", "clack", "rustle", "chop", "crack", "drip", "pluck", "snap", "saw", "chip", "slice", "sizzle", "bubble", "cut",
    "poke", "thud", "steam", "puff", "whoosh", "plop", "brush", "stirfry", "clink", "fan", "page", "cover" }) do SOUND[n] = { "CR_Mini_" .. n, 1, .7 } end
local SND = { spear = { "splash", 1 }, clamRub = { "sand", 1 }, clamTap = { "clack", 1 }, herb = { "rustle", 1 }, chop = { "chop", 1 }, pry = { "crack", 1 },
    water = { "drip", 1 }, pull = { "pluck", 1 }, twist = { "snap", 1 }, saw = { "saw", 1 }, chisel = { "chip", 1 }, cutFish = { "slice", 1 },
    shakePan = { "sizzle", 1 }, boilSoup = { "bubble", 1 }, cutCarrot = { "cut", 1 }, rollCarrot = { "sizzle", 1.3 }, skewer = { "poke", 1 },
    grillSkewers = { "sizzle", .8 }, layer = { "thud", 1.25 }, pot = { "steam", 1 }, mallow = { "puff", 1 }, coSpear = { "splash", .8 },
    coClam = { "clack", 1.25 }, coHerb = { "rustle", 1.3 }, coChop = { "chop", .85 }, coPry = { "crack", .8 }, coCarrot = { "pluck", .75 },
    coMush = { "snap", 1.3 }, coSaw = { "saw", .8 }, coPost = { "thud", .8 }, coCutFish = { "slice", 1 }, coTossClam = { "plop", 1 },
    coTossCarrot = { "cut", 1.25 }, coTossMush = { "poke", 1.3 }, coGrillFish = { "sizzle", 1.12 }, coGrillCarrot = { "brush", 1 },
    coGrillSkewer = { "brush", 1.3 }, coFry = { "stirfry", 1 }, coLid = { "clink", 1 } }
-- the AudioSource of a Scene effect entity, looked up once (false when the Scene has none)
function A.source(name)
    local src = V.sounds[name]
    if src == nil then
        src = false
        pcall(function()
            local e = this.serviceApi.world:Find(name, typeof(sg.WorldObject))
            if e then local found, a = e:GetComponentByType(typeof(sg.AudioSource)); if found and a then src = a end end
        end)
        V.sounds[name] = src
    end
    return src
end
-- plays a named sound; k shifts the pitch, v the loudness. False when nothing was played (the plain tone is used then).
function A.sfx(name, k, v)
    local s = SOUND[name]
    if not s or not V.sound or (V.sfxK or 1) <= 0 or now - V.soundAt < .04 then return false end
    v = (v or 1) * (V.sfxK or 1)
    local src = A.source(s[1])
    if not src then return false end
    V.soundAt = now
    pcall(function() src.pitch = clamp(s[2] * (k or 1), .4, 2.6); src.volume = clamp(s[3] * (v or 1), .03, 1); src:Play() end)
    return true
end
-- the sound of a judged action in the step being played
function A.hitSound(p, v, k) local s = SND[p.steps[p.i]]; if not s then return false end; return A.sfx(s[1], s[2] * (k or 1), v) end

-- ---- state helpers (same formulas as FMRules; the server decides, these only choose what to show) ----
function A.coop() return V.mode ~= "solo" end
-- what one spot of node holds (the server sends it in S.ui.max: the well adds to some; bld = a gathering building's spot)
function A.spotMax(node, bld) local m = S.ui and S.ui.max and S.ui.max[node]; if m then return m[bld and 2 or 1] end; return bld and ((C.bmax and C.bmax[node]) or 0) or (C.nodeMax[node] or 0) end
function A.toolMax(t) if S.ui then return S.ui.toolMax[t] or C.toolUses end; return S.tier[t] and C.toolUsesUp or C.toolUses end
function A.peddler() if S.ui then return S.ui.peddler == true end; return (S.cheat ~= nil and S.cheat.peddler == true) or S.day % 2 == 0 end
function A.tableCount() return #S.tables end
function A.tableCap() if S.ui then return S.ui.tableCap end; return min(C.tableMax, S.star + 1) end
function A.guideOn() return S.tut < C.tutSteps end
-- The same guide lock as FMRules GuidePass (the server decides; this greys out what the current step does not allow):
-- C.tutAllow lists, per step, what is let through as "kind" or "kind:id", and a spot is gathered once in the guide.
function A.pass(kind, id)
    if not A.guideOn() then return true end
    if kind == "gather" and S.gdone and S.gdone[id] then return false end
    for _, a in ipairs(C.tutAllow[S.tut + 1] or {}) do
        if a == kind or a == kind .. ":" .. tostring(id) then return true end
        -- the guide's table is put down from the workshop (2026-11-29: building moved into the workshop), so its step opens it
        if kind == "workshop" and a == "table" and A.v2() then return true end
    end
    return false
end
function A.passOr(kind, id) if A.pass(kind, id) then return true end; A.say(C.guideSay); A.tone(200, .12, "square", .04); return false end
-- uses of a spot still left today (FMRules UsesLeft)
function A.usesLeft(node) if S.ui then return S.ui.uses[node] or 0 end; return C.dayUses[node] - ((S.used and S.used[node]) or 0) end
-- the same grid and spacing rules as FMRules (Snap / PlaceOk): the server decides, these only colour the ghost table
function A.snap(x, y)
    local g = C.grid
    return g.x0 + clamp(floor((x - g.x0) / g.dx + .5), 0, g.cols - 1) * g.dx, g.y0 + clamp(floor((y - g.y0) / g.dy + .5), 0, g.rows - 1) * g.dy
end
function A.placeOk(x, y, skip)
    for i, t in ipairs(S.tables) do
        if i ~= skip then
            local dx, dy = abs(t.x - x), abs(t.y - y)
            if (dx < .125 and dy < .09) or (dx < .06 and dy < .19) then return false end
        end
    end
    return true
end
function A.goal() if S.ui then return nil end; for _, g in ipairs(C.stars or {}) do if g.star == S.star + 1 then return g end end end
function A.canClaim() if S.ui then return S.ui.canClaim == true end; local g = A.goal(); return g ~= nil and S.rep >= g.rep and (S.served[g.dish] or 0) >= g.serve and S.best >= g.shift and not S.open end
function A.canCook()
    if S.ui then return S.ui.canCook == true end
    if not S.open then return false end
    if not S.closing then return true end
    for _, g in ipairs(S.guests) do if g.state == "sit" or g.state == "walk" then return true end end
    return false
end
function A.canMake(id) if S.ui then return S.ui.make[id] == true end; for k, n in pairs(C.recipes[id].needs) do if (S.inv[k] or 0) < n then return false end end; return true end
function A.spotOn(s) return not s.need or S.builds[s.need] end
-- What cannot be done now stays on the land as a disabled icon (2026-11-27, user: "현재 행동할 수 있는 것에만 UI" then "아예 안보이게는
-- 하지 말고 비활성화로"): grey, still, without badges. The counter is live by night only; on the wide land (Single, Multi) the
-- gathering spots, the workshop and the peddler by day only (Quick and Duo use them at night too). A tap on a disabled one says why.
function A.dayOnly() return S.open and A.v2() end
function A.spotLive(s) if s.sheet == "cook" then return S.open == true end; return not A.dayOnly() end
-- the rating and the tip a plate of quality q brings, from the rules' own steps (S.ui.repAt/repBy, tipAt/tipBy; FMRules
-- RepOf, TipRate without the camp's own tip bonus); the old fixed steps until the first state comes
function A.repOf(q)
    local u = S and S.ui; local at, by = u and u.repAt or { 90, 75, 55, 40, 25 }, u and u.repBy or { 12, 10, 7, -2, -5, -8 }
    for i = 1, #at do if q >= at[i] then return by[i] end end; return by[#at + 1] or 0
end
function A.tipOf(q)
    local u = S and S.ui; local at, by = u and u.tipAt or { 90, 80, 60 }, u and u.tipBy or { .25, .15, .05 }
    for i = 1, #at do if q >= at[i] then return by[i] end end; return 0
end
-- the lowest quality that still adds to the rating (the note under a finished dish)
function A.repFloor() local u = S and S.ui; local at, by = u and u.repAt or { 90, 75, 55, 40, 25 }, u and u.repBy or { 12, 10, 7, -2, -5, -8 }
    local f = 0; for i = 1, #at do if by[i] > 0 then f = at[i] end end; return f end
function A.hasPlate(dish) for _, p in ipairs(S.plates) do if p.dish == dish then return true end end; return false end
function A.amount(node, score, hits, guide)
    local g = C.gather[node]; local tool = C.toolOf[node]
    local n = g.per == "hit" and max(1, min(3, hits)) or (g.n + (score >= C.gatherGood and 1 or (score < C.gatherPoor and -1 or 0)))
    n = n + (A.coop() and 1 or 0) + ((tool and S.tier[tool]) and 1 or 0)
    -- in the guide one try always gives what the next step needs (FMRules guideMin)
    if guide then n = max(n, C.guideMin[node] or 1) end
    return n
end
function A.send(action, fields, cb)
    if not this.Server then return end
    V.seq = V.seq + 1
    -- c.id is the request number; an "id" among the fields (a blueprint, a placed thing, a tree) travels as c.ref
    local c = fields or {}; c.action = action; c.ref = c.id; c.id = V.seq
    V.pending[V.seq] = { cb = cb, at = now, act = action }
    this.scriptObject:CallServer(this.Server, "Command", json.encode(c))
end
-- ---- the connection (2026-12-30: nothing was said when it broke; the camp stood there and every press went nowhere).
-- V.net counts real seconds, V.heard is when anything last came from the server: a snapshot about once a second in the
-- camp, an answer to Hello every 3 seconds on the main screen. Quiet for NET_SLOW seconds a small line shows, for
-- NET_LOST the camp stops under a window, no press passes, and Hello is sent until the server answers; then it goes on.
local NET_SLOW, NET_LOST = 6, 10
function A.heard()
    if V.heard and A.netLost() then V.backAt = now; A.say("다시 연결됐어요") end
    V.heard = V.net or 0
end
function A.netQuiet() return this.Server and (V.net or 0) - (V.heard or 0) or 0 end
function A.netLost() return A.netQuiet() > NET_LOST end
-- what the client asks by itself: no answer to these is nothing to tell the player
A.HUSH = { Probe = true, ProbeGrid = true, Free = true, Expand = true, EndSeen = true, CookQuit = true, GatherQuit = true, BuildQuit = true }
function A.noAnswer(pnd)
    local was = V.toast
    if pnd.cb then pnd.cb({ ok = false }) end
    if V.toast == was and not A.HUSH[pnd.act] and pnd.at > (V.backAt or -1) then A.say("응답이 늦어지고 있어요 · 잠시만 기다려 주세요") end
end
-- over everything else, last in the frame
function A.drawNet()
    if A.netLost() then
        A.hoverShow(false)
        local pw, ph = 620, 190; local px, py = W / 2 - pw / 2, H / 2 - ph / 2
        G.rect(0, 0, W, H, "#16261ccc")
        G.rr(px - 5, py - 5, pw + 10, ph + 10, "#5a3a22"); G.rr(px, py, pw, ph, "#fff3d6")
        G.text(V.heard and "서버와 연결이 끊겼어요" or "서버에 연결하지 못했어요", W / 2, py + 54, 32, "#b5532a", "center", pw - 40)
        G.text("다시 연결하고 있어요" .. string.rep(".", floor(V.net * 2) % 4), W / 2, py + 104, 21, "#3a2718", "center", pw - 40)
        G.text("인터넷 연결을 확인해 주세요", W / 2, py + 142, 18, "#8a6540", "center", pw - 40)
    elseif V.heard and A.netQuiet() > NET_SLOW then A.note("연결을 확인하고 있어요…", H - 40)
    elseif V.sv and S and A.campShown() and not V.sheet then
        A.note(V.sv == "off" and "이번 방은 저장되지 않아요" or "저장이 안 되고 있어요 · 다시 시도하는 중", 146)
    elseif V.sv == "fail" and V.menu and not (V.sub or V.ask or V.ward or V.rankMenu or V.shopMenu) then
        A.note("캠핑장을 아직 저장하지 못했어요 · 다시 시도하는 중", H - 130)
    end
end
function A.note(t, y)
    local w = ulen(t) * 16 + 44
    G.pill(W / 2 - w / 2, y, w, 34, "#8a3a22ee"); G.text(t, W / 2, y + 18, 17, "#fff3d6", "center", w)
end
function A.sayResult(r) if r and r.say then A.say(r.say) end end
-- 2026-12-24 (QA): a start the server said yes to after the 4 seconds a request waits. The try and the ingredients are
-- spent there, so the panel opens now; when the player is busy with something else the start is taken back, or the server
-- would think the pan is still on the fire ("이미 조리 중이에요") for good.
A.LATE = { Cook = "CookQuit", GatherStart = "GatherQuit", ConstructStart = "BuildQuit", FixStart = "BuildQuit" }
function A.lateReply(r)
    local pnd = V.late[r.id]; V.late[r.id] = nil
    local quit = A.LATE[r.action]
    if not pnd or not quit or r.ok ~= true or not S or V.panel then return end
    if V.place and quit ~= "BuildQuit" or V.sc or V.cut or V.credits then A.send(quit, {}); return end
    A.closeSheet(); cat.path = nil; cat.after = nil
    if pnd.cb then pnd.cb(r) end
end

-- ---- mini-game steps (prototype STEPS). Solo kinds: taps, swipe, tug, shake, follow, rub, seq, juggle, place, hover,
-- stir, timing, charge, sweep, align, trace. Co-op kinds (the partner is a bot or a second person on the right half):
-- flush, sync, alt, toss, fire, coCharge, coSweep, lift, rain, drop, level, echo, rally, beat, pick, spit, relay, whirl.
-- Since 2026-11-15 no two steps share a kind, apart from kinds that play differently by their mode (taps, rub, swipe).
local STEPS = {
    spear = { bg = "bg_fish", title = "작살 낚시", hint = "물속 그림자 한가운데를 톡! 잡아야 정체가 보여요", shadow = true, kind = "taps", mode = "move", n = 3, obj = "fish", size = 190, tool = "spear", area = { .2, .32, .8, .78 }, speed = 330 },
    clamRub = { bg = "bg_clam", title = "모래 쓸어 내기", hint = "모래를 길게 쓱쓱 쓸어 넘겨요", kind = "rub", mode = "sweep", need = 1500, par = 1.5, area = { .2, .34, .8, .8 }, cols = 6, rows = 3 },
    clamTap = { bg = "bg_clam", title = "조개 줍기", hint = "고개 내민 조개를 숨기 전에 톡!", kind = "taps", mode = "pop", n = 2, life = 1.25, obj = "clam", size = 160, holes = true,
        spots = { { .32, .52 }, { .5, .64 }, { .68, .52 }, { .42, .4 }, { .6, .42 } } },
    herb = { bg = "bg_herb", title = "허브 따기", hint = "노랗게 빛날 때를 골라 잎 다섯 장을 모두 따요", kind = "taps", mode = "ripe", n = 5, life = .9, obj = "leaf", size = 150,
        spots = { { .3, .44 }, { .5, .38 }, { .7, .46 }, { .4, .68 }, { .62, .7 } } },
    -- wood and stone were remade on 2026-11-15 (prototype first): see KIND.charge and KIND.sweep
    chop = { bg = "bg_tree", title = "도끼질", hint = "꾹 눌러 힘을 모으고, 초록에서 손을 떼요", kind = "charge", n = 3, dur = 1, zone = .1, obj = "trunk", size = 300 },
    pry = { bg = "bg_rock", title = "바위 깨기", hint = "곡괭이가 금 위를 지날 때 톡!", kind = "sweep", n = 3, passes = 2, speed = .42, obj = "rock", size = 330 },
    water = { bg = "bg_garden", title = "당근 물주기", hint = "새싹마다 초록 눈금까지만 물을 줘요", kind = "rub", mode = "fill", fillT = .7, obj = "sprout", size = 120, pos = { .5, .56 }, tool = "can" },
    pull = { bg = "bg_garden", title = "당근 줄다리기", hint = "초록일 때 위로 쭉 · 빨강일 땐 멈춰요", kind = "tug", n = 2, need = 300, obj = "carrot", size = 230, pos = { .5, .56 } },
    twist = { bg = "bg_mush", title = "버섯 꺾어 따기", hint = "화살표 순서대로 재빨리 꺾어요", kind = "seq", n = 2, len = 4, obj = "mushroom", size = 240, pos = { .5, .56 } },
    saw = { bg = "bg_bench", title = "판자 켜기", hint = "톱을 밀다가 초록 칸에서 방향을 바꿔요 · 넘기면 톱이 걸려요", kind = "shake", judge = "len", len = 300, min = 90, n = 8, stall = 1.3, stallMsg = "톱이 멈췄어요", obj = "log", size = 620, pos = { .5, .5 }, tool = "saw" },
    chisel = { bg = "bg_bench", title = "돌 다듬기", hint = "줄어드는 고리가 노란 점에 겹칠 때 톡!", kind = "taps", mode = "ring", n = 3, life = 1.1, size = 90, area = { .4, .38, .6, .62 }, base = "block", tool = "chisel" },
    cutFish = { bg = "bg_board", title = "생선 손질", hint = "점선을 따라 곧게 세 번 그어요", kind = "swipe", judge = "line", obj = "cookfish", size = 520, pos = { .5, .52 }, tool = "knife",
        lines = { { .42, .4, .4, .64 }, { .5, .38, .48, .66 }, { .58, .4, .56, .64 } } },
    shakePan = { bg = "bg_grate", title = "생선 굽기", hint = "흔들리는 불길 위로 팬을 끌어 옮겨요", kind = "follow", smooth = true, n = 9, amp = 250, w = 1.7, tol = 40, obj = "cookfish", size = 120 },
    boilSoup = { bg = "bg_pot", title = "조개 수프 끓이기", hint = "떠오른 조개 위에서 국자를 쓱쓱 저어 익혀요", kind = "stir", n = 6, life = 1.7, need = 460 },
    cutCarrot = { bg = "bg_board", title = "당근 밀어 썰기", hint = "당근을 끌어 점선을 칼 밑에 맞추고 손을 떼요", kind = "align", marks = { -110, -40, 30, 100 }, par = 1.8, obj = "carrot", size = 330 },
    rollCarrot = { bg = "bg_grate", title = "당근 석쇠구이", hint = "바늘이 진한 초록에 올 때 톡 굴려요", kind = "timing", n = 3, dur = 1.7, obj = "carrot", size = 300, pos = { .5, .5 }, rot = 90 },
    skewer = { bg = "bg_board", title = "구불구불 꼬치 꿰기", hint = "점선을 따라 손을 떼지 않고 끝까지 그어요", kind = "trace", n = 2, obj = "mushroom", size = 130 },
    grillSkewers = { bg = "bg_grate", title = "꼬치 여러 개 굽기", hint = "익은 꼬치부터 톡 · 한 번 뒤집고, 또 익으면 꺼내요", kind = "juggle", dur = 1.8, rows = { .36, .53, .7 }, obj = "mushroom", size = 110 },
    layer = { bg = "bg_rice", title = "솥에 재료 올리기", hint = "재료를 끌어 제 그림자 자리에 올려요", kind = "place", items = { { "fish", 96 }, { "clam", 92 }, { "mushroom", 112 } } },
    pot = { bg = "bg_rice", title = "솥밥 뜸 들이기", hint = "누르고 있으면 김이 빠져요 · 바늘을 초록 띠 안에 둬요", kind = "hover", smooth = true, n = 10, band = .075, obj = "lid", size = 330 },
    -- (2026-12-15 user: "마시멜로 굽기 미니게임 개선. 지금은 너무 단순해"; was one fast swipe up): KIND.roast
    mallow = { bg = "bg_camp", title = "마시멜로 굽기", hint = "꾹 누르면 불 가까이 · 위로 튕기면 뒤집기 · 두 면이 노릇해지면 꺼내요", kind = "roast", n = 3, rate = .36, lo = .58, hi = .82, burn = 1.05 },
    fireworks = { bg = "bg_camp", title = "별빛 불꽃놀이", hint = "불을 붙이고, 쏘아 올리고, 꼭대기에서 터뜨려요", kind = "fw", n = 3, dur = 1.1, zone = .12 },
    coSpear = { bg = "bg_fish", title = "몰이 낚시", hint = "동료가 그림자를 몰면 얕은 물에서 잡아요", hint2 = "내 쪽 물의 그림자를 톡 쳐서 친구 쪽 얕은 물로 몰아요",shadow = true, kind = "flush", n = 3, life = 1.05, obj = "fish", src = "fish", size = 170, tool = "spear", roles = { "잡기", "몰기" } },
    coClam = { bg = "bg_clam", title = "모래 들춰 조개 줍기", hint = "동료가 모래를 들고 있는 동안 조개를 톡!", hint2 = "모래를 꾹 눌러 들고 있으면 친구가 조개를 주워요 · 힘이 빠지면 뗐다가 다시 눌러요",kind = "lift", n = 4, life = 4, obj = "clam", roles = { "조개 줍기", "모래 들기" },
        spots = { { .14, .5 }, { .28, .68 }, { .4, .46 } } },
    coHerb = { bg = "bg_herb", title = "털어 주면 받기", hint = "동료가 덤불을 털면 바구니를 끌어 잎을 받아요", hint2 = "덤불을 톡 쳐서 털어 주면 친구가 바구니로 받아요",kind = "rain", n = 3, life = 1.3, obj = "leaf", roles = { "바구니로 받기", "덤불 털기" } },
    coChop = { bg = "bg_tree", title = "맞도끼질", hint = "번갈아 찍어요 · 꾹 눌렀다가 초록에서 떼요", kind = "coCharge", duo = true, n = 4, dur = 1, zone = .1, obj = "trunk", size = 300, roles = { "번갈아 찍기", "번갈아 찍기" } },
    coPry = { bg = "bg_rock", title = "바위 함께 깨기", hint = "왼쪽 금은 내가, 오른쪽 금은 동료가 톡!", hint2 = "오른쪽 금은 내가, 왼쪽 금은 친구가 톡!",kind = "coSweep", duo = true, n = 2, passes = 2, speed = .42, obj = "rock", size = 330, roles = { "왼쪽 금", "오른쪽 금" } },
    coCarrot = { bg = "bg_garden", title = "왕당근 함께 뽑기", hint = "하나, 둘, 셋에 둘이 동시에 톡!", kind = "sync", n = 2, obj = "carrot", size = 300, roles = { "셋에 당기기", "셋에 당기기" } },
    coMush = { bg = "bg_mush", title = "보고 따라 꺾기", hint = "동료가 꺾은 방향을 기억했다가 그대로 꺾어요", hint2 = "먼저 세 방향으로 꺾어 보여 주면 친구가 기억해서 따라 꺾어요",kind = "echo", n = 2, len = 3, show = .7, obj = "mushroom", size = 240, roles = { "따라 꺾기", "먼저 꺾기" } },
    coSaw = { bg = "bg_bench", title = "둘이 켜는 톱", hint = "내 차례에 내 쪽으로 당겨요 · 밀면 걸려요", kind = "alt", dir = "pull", n = 8, obj = "log", size = 620, tool = "saw", roles = { "왼쪽으로 당기기", "오른쪽으로 당기기" } },
    coPost = { bg = "bg_bench", title = "주춧돌 내려놓기", hint = "동료가 돌을 옮기면, 표시 위에서 톡 내려놓아요", hint2 = "돌을 좌우로 끌어 표시 위로 옮기면 친구가 톡 내려놓아요",kind = "drop", n = 3, obj = "block", roles = { "내려놓기", "돌 옮기기" } },
    -- (2026-12-01, user: "허브생선요리를 다른 게임으로 바꿔줘": the throwing game coTossFish gave way to taking turns with the knife)
    coCutFish = { bg = "bg_board", title = "번갈아 칼집 내기", hint = "내 차례에 아래로 쓱 그어 칼집을 내요 · 차례가 아니면 칼이 걸려요", kind = "alt", dir = "down", n = 6, obj = "cookfish", size = 520, tool = "knife", roles = { "번갈아 썰기", "번갈아 썰기" } },
    coTossClam = { bg = "bg_pot", title = "조개 헹궈 주고받기", hint = "조개가 내 그릇에 닿는 순간 톡 쳐서 넘겨요", kind = "rally", n = 6, dur = 1.05, obj = "clam", size = 100, roles = { "받아치기", "받아치기" } },
    coTossCarrot = { bg = "bg_board", title = "박자 맞춰 썰고 담기", hint = "내 줄의 당근이 고리에 닿을 때 톡!", kind = "beat", n = 8, gap = .6, travel = 1.4, obj = "carrot", roles = { "박자에 썰기", "박자에 담기" } },
    coTossMush = { bg = "bg_board", title = "꼬치 높이에 맞춰 꿰기", hint = "동료의 꼬치와 높이가 같은 버섯을 톡!", hint2 = "꼬치를 위아래로 끌어 높이를 정하면 친구가 같은 높이의 버섯을 골라요",kind = "pick", n = 2, rows = { .34, .54, .74 }, obj = "mushroom", size = 110, roles = { "버섯 고르기", "꼬치 들기" } },
    coGrillFish = { bg = "bg_pan", title = "불 맞춰 굽기", hint = "부채질로 불을 초록에 두고, 다 익으면 뒤집어요", kind = "fire", dur = 2.4, obj = "cookfish", size = 460 },
    coGrillCarrot = { bg = "bg_grate", title = "돌려 가며 굽기", hint = "덜 익은 밝은 부분이 위로 올 때 톡!", hint2 = "톡톡 눌러 석쇠를 계속 돌려 주면 친구가 양념을 발라요",kind = "spit", n = 5, w = 2.1, obj = "carrot", size = 230, roles = { "양념 바르기", "돌리기" } },
    coGrillSkewer = { bg = "bg_grate", title = "양념 바르고 뒤집기", hint = "번호 순서대로 재빨리 양념을 바르면 동료가 뒤집어요", hint2 = "친구가 양념을 다 바르면 위로 튕겨 뒤집어요",kind = "relay", n = 3, rows = { .36, .53, .7 }, obj = "mushroom", size = 100, roles = { "양념 바르기", "뒤집기" } },
    coFry = { bg = "bg_grate", title = "둘이 저어 볶기", hint = "노란 점의 빠르기에 맞춰 둥글게 저어요", kind = "whirl", n = 8, lo = 2, hi = 4.2, obj = "pan", size = 440, roles = { "왼쪽 젓기", "오른쪽 젓기" } },
    coLid = { bg = "bg_pot", title = "솥뚜껑 수평으로 들기", hint = "둘이 꾹 눌러 올리되, 기울지 않게 높이를 맞춰요", kind = "level", n = 14, band = .1, obj = "lid", size = 330, roles = { "왼쪽 들기", "오른쪽 들기" } } }
local GAMES = { spear = { steps = { "spear" }, co = { "coSpear" } }, clam = { steps = { "clamRub", "clamTap" }, co = { "coClam" } }, herb = { steps = { "herb" }, co = { "coHerb" } },
    chop = { steps = { "chop" }, co = { "coChop" } }, pry = { steps = { "pry" }, co = { "coPry" } }, carrot = { steps = { "water", "pull" }, co = { "coCarrot" } },
    mushroom = { steps = { "twist" }, co = { "coMush" } }, build = { steps = { "saw", "chisel" }, co = { "coSaw", "coPost" } } }
local function pick(o) return A.coop() and o.co or o.steps end

-- ---- panel engine: intro -> play -> result for each step; every judged action is a mark from 0 to 100 ----
local function GR(q)
    if q >= 90 then return "완벽!", "#ffd84a" elseif q >= 65 then return "좋아요", "#9be87f" elseif q >= 35 then return "아쉬워요", "#ffb347" end
    return "앗!", "#ff8a78"
end
local function zoneX(who) return who == "me" and W * .25 or W * .75 end
local function held(p) return next(p.ptrs) ~= nil end
-- Every step gets harder as the camp's star rating rises: L runs from 0 at star 1 to 1 at star 5.
-- P.lv: how much each kind changes at star 5 (a part of 1; seqLen: arrows more). These and the numbers of STEPS are the
-- defaults: the project's DataTable "Minigame" (Gameplay/Tables/Minigame.csv, 2026-12-02 user: "미니게임 난이도 수치도
-- 이어서 테이블로") is laid over them when the server's Config comes (P.useMini). Its rows are "<step>.<field>" (a
-- number of that step in STEPS) and "star.<name>" (a field of P.lv), the number in column Value.
P.lv = { tapsSpeed = .55, tapsSize = .32, tapsLife = .22, swipeTight = .7, swipePow = .3, tugEz = .2, placeFit = .35, shakeLen = .15, shakeFast = .2,
    followW = .25, followTol = .15, rubPar = .18, rubNeed = .12, rubFill = .3, seqLen = 2, timingDur = .28, hoverBand = .3, stirLife = .1, stirNeed = .12,
    flushLife = .25, chargeDur = .25, chargeZone = .3, sweepSpeed = .45, special = .5 }
-- special (2026-12-15, user: "특선일때는 게임이 더 어렵게 해줘"): a special plate's game is played this much further up
-- the same scale (L + special; .5 = two neighbours more), past the top at the last stage. What shrinks is kept to a
-- fifth of itself at least (P.tune), so a game stays playable however far it goes.
-- the most a field of P.lv may be (the others .9: they are taken off 1)
P.lvMax = { tapsSpeed = 3, swipeTight = 3, swipePow = 3, shakeLen = 3, followW = 3, rubNeed = 3, stirNeed = 3, sweepSpeed = 3, seqLen = 6, special = 2 }
function P.useMini(t)
    if type(t) ~= "table" then return end
    local n, bad = 0, {}
    for id, v in pairs(t) do
        local a, b = tostring(id):match("^([%w_]+)%.([%w_]+)$")
        local ok = false
        if type(v) == "number" and a then
            if a == "star" then
                if P.lv[b] ~= nil and v >= 0 and v <= (P.lvMax[b] or .9) then P.lv[b] = v; ok = true end
            else
                -- a count stays a whole number; everything is more than nothing
                local st = STEPS[a]; local old = st and st[b]
                if type(old) == "number" and v > 0 and ((b ~= "n" and b ~= "passes" and b ~= "len") or v == floor(v)) then st[b] = v; ok = true end
            end
        end
        if ok then n = n + 1 elseif #bad < 20 then bad[#bad + 1] = tostring(id) .. "=" .. tostring(v) end
    end
    if P.miniSaid ~= n .. "/" .. #bad then
        P.miniSaid = n .. "/" .. #bad
        this.scriptObject:Log("[FM] tables: Minigame values=" .. n .. (#bad > 0 and (" | refused: " .. table.concat(bad, ", ")) or ""))
    end
end
-- hard: a special plate's game (P.lv.special further up)
function P.tune(base, hard)
    local L = ((CH.level > 0 and CH.level or S.star) - 1) / 4 + (hard and P.lv.special or 0); local d = {}
    for k, v in pairs(base) do d[k] = v end
    local function m(k, f) if d[k] ~= nil then d[k] = d[k] * max(.2, f) end end
    local v = P.lv
    d.L = L
    if d.kind == "taps" then if d.mode == "move" then m("speed", 1 + v.tapsSpeed * L); m("size", 1 - v.tapsSize * L) else m("life", 1 - v.tapsLife * L) end end
    if d.kind == "swipe" then d.tight = 1 + v.swipeTight * L; d.pow = 1 + v.swipePow * L end
    if d.kind == "tug" then d.ez = max(.2, 1 - v.tugEz * L) end
    if d.kind == "place" then d.fit = max(.2, 1 - v.placeFit * L) end
    if d.kind == "shake" then m("len", 1 + v.shakeLen * L); m("fast", 1 - v.shakeFast * L) end
    if d.kind == "follow" then m("w", 1 + v.followW * L); m("tol", 1 - v.followTol * L) end
    if d.kind == "rub" then m("par", 1 - v.rubPar * L); m("need", 1 + v.rubNeed * L); m("fillT", 1 - v.rubFill * L) end
    if d.kind == "seq" then d.len = d.len + floor(v.seqLen * L + .5) end
    if d.kind == "timing" or d.kind == "juggle" or d.kind == "fire" then m("dur", 1 - v.timingDur * L) end
    if d.kind == "hover" then m("band", 1 - v.hoverBand * L) end
    if d.kind == "stir" then m("life", 1 - v.stirLife * L); m("need", 1 + v.stirNeed * L) end
    if d.kind == "flush" then m("life", 1 - v.flushLife * L) end
    if d.kind == "charge" or d.kind == "coCharge" then m("dur", 1 - v.chargeDur * L); m("zone", 1 - v.chargeZone * L) end
    if d.kind == "sweep" or d.kind == "coSweep" then m("speed", 1 + v.sweepSpeed * L) end
    return d
end
-- vary: a layout that used to be the same every time is shifted a little each time the step starts
function P.vary(d)
    local function j(v, a) return v + rnd(-a, a) end
    if d.spots then local t = {}; for i, s in ipairs(d.spots) do t[i] = { j(s[1], .035), j(s[2], .035) } end; d.spots = t end
    if d.kind == "swipe" and d.judge == "line" and #d.lines > 1 then
        local n = #d.lines; local gap = .2 / n; local x = d.pos[1] - .1 + gap / 2; local t = {}
        for i = 1, n do local cx = j(x, gap * .28); local lean = rnd(-.03, .03); t[i] = { cx + lean, j(.39, .015), cx - lean, j(.65, .015) }; x = x + gap end
        d.lines = t
    end
    if d.kind == "align" then
        local n = #d.marks; local gap = 230 / (n - 1); local t = {}
        for i = 1, n do t[i] = j(-120 + gap * (i - 1), gap * .3) end
        d.marks = t
    end
    return d
end
-- ---- online co-op (user request 2026-11-18): with a friend in the camp the game is in two-player mode by itself, and a
-- co-op mini-game is played by both. Whoever opens the panel is the host (left role "me"); the friend is pulled in as
-- the guest (right role "pal"). Both screens run the same steps from the same seed (NETRNG) and each sends its own
-- touches to the other, so both halves move on both screens. The host's panel judges the marks, reports the result to
-- the server and decides when a step starts, ends and what comes next. A friend who is busy, leaves or quits is
-- replaced by the otter bot. Messages go Client -> FMServer.Co -> the other Client (this.Co). ----
local NET = { mv = {}, pend = {} }
function A.online() return V.gm == "multi" and next(peers) ~= nil end
function A.co(to, ev, fields)
    if not this.Server or not to then return end
    local m = fields or {}; m.to = to; m.ev = ev
    this.scriptObject:CallServer(this.Server, "Co", json.encode(m))
end
-- Sides (2026-12-01, user: "항상 왼쪽에서 플레이하게 돼. 왼쪽인지 오른쪽인지 랜덤하게 해줘"): who opens the panel is still the
-- host (np.host: it judges and moves the panel on), but the half it plays is drawn by lot for every panel. np.role is
-- the half this player has, "me" = the left one, "pal" = the right one; the friend has the other.
function A.myRole() return NET.panel and NET.panel.role or "me" end
function A.onRight() return A.myRole() == "pal" end
function A.isGuest() return NET.panel ~= nil and not NET.panel.host end
-- the step's hint as the player on this half reads it (hint2: the right half's own wording, where the two differ)
function A.hint(d) return (NET.panel and A.onRight() and d.hint2) or d.hint end
-- true while this side must not move the panel on by itself (the guest follows the host; the host waits for a yes)
function A.netHold() local np = NET.panel; return np ~= nil and (not np.host or np.state == "wait") end
function A.netSay(ev, f) local np = NET.panel; if np and np.host and np.state == "on" then A.co(np.peer, ev, f) end end
function A.netEnd() NET.panel = nil; NETRNG.s = nil; NET.mv = {}; NET.pend = {} end
-- the friend dropped out of a shared panel: the host goes on with the otter bot, the guest's panel closes
function A.netAlone(why)
    local np = NET.panel; if not np then return end
    A.netEnd()
    local p = V.panel
    if np.host then
        A.co(np.peer, "quit")
        if not p then return end
        V.mode = "bot"
        -- the otter only plays the right half: a host who had the right one starts this step again on the left
        if np.role == "pal" then
            if p.phase ~= "result" then P.next() end
            A.say(why or "친구가 빠져서 수달 동료와 이 단계를 다시 해요 · 이제 왼쪽이 내 자리예요")
            return
        end
        for pid, s in pairs(p.ptrs) do if s.who == "pal" then p.ptrs[pid] = nil end end
        A.say(why or "친구가 빠져서 수달 동료가 이어서 해요")
    elseif p then
        V.panel = nil; A.say(why or "함께 하던 미니게임이 끝났어요")
    end
end
-- my own touches in a shared panel also go to the friend (a finger's moves at most ~30 times a second)
function A.netInput(kind, x, y, id)
    local np = NET.panel; if not np or np.state ~= "on" then return end
    local key = tostring(id); local t = V.real or 0
    if kind == "move" then
        if NET.mv[key] and t - NET.mv[key] < .033 then NET.pend[key] = { x, y }; return end
    elseif NET.pend[key] then
        local q = NET.pend[key]; A.co(np.peer, "in", { k = "move", x = q[1], y = q[2], p = key })
    end
    NET.pend[key] = nil; NET.mv[key] = kind ~= "up" and t or nil
    A.co(np.peer, "in", { k = kind, x = x, y = y, p = key })
end
-- every frame: a held finger's last move goes out, and a host whose friend never answered plays with the otter
function A.netFlush()
    local np = NET.panel; if not np then return end
    local t = V.real or 0
    if np.state == "wait" then
        if t - np.at > 2.5 then A.netAlone("친구가 바빠서 수달 동료와 함께 해요") end
        return
    end
    for key, q in pairs(NET.pend) do
        if t - (NET.mv[key] or 0) >= .033 then NET.pend[key] = nil; NET.mv[key] = t; A.co(np.peer, "in", { k = "move", x = q[1], y = q[2], p = key }) end
    end
end
-- with a friend in the camp the mode is two-player by itself; alone again, it goes back to what it was
function A.netMode()
    if V.panel then return end
    if A.online() then
        if not V.netAuto then V.netAuto = true; V.prevMode = V.mode; A.say("친구가 들어왔어요 · 2인 모드로 함께 해요") end
        V.mode = "two"
    elseif V.netAuto then V.netAuto = nil; V.mode = V.prevMode or "solo"; A.say("친구가 나갔어요 · 원래 모드로 돌아가요") end
end
function A.netInvite(m)
    local okSteps = type(m.steps) == "table" and #m.steps > 0
    if okSteps then for _, id in ipairs(m.steps) do if not STEPS[id] then okSteps = false end end end
    if not okSteps or not S or not C or V.panel or V.place or V.lock or V.sc or V.credits or (V.demo and not V.demoDuo) then A.co(m.from, "busy"); return end
    A.closeSheet(); cat.path = nil; cat.after = nil; V.mode = "two"
    local side = m.side == "me" and "me" or "pal"
    P.start(m.steps, function() end, nil, nil, { from = m.from, seed = tonumber(m.seed) or 1, side = side, hard = m.hard == true or nil })
    A.co(m.from, "ok")
    A.say("친구가 협동 미니게임에 불렀어요 · 이번엔 " .. (side == "me" and "왼쪽" or "오른쪽") .. "이 내 자리예요")
end
function A.netEvent(m)
    local ev = m.ev
    if ev == "invite" then A.netInvite(m); return end
    if ev == "log" then if V.demoDuo then this.scriptObject:Log("[FM_DEMO] P2 " .. tostring(m.s)) end; return end   -- the friend's bot, in one console
    local np = NET.panel
    if not np or m.from ~= np.peer then return end
    local p = V.panel
    if ev == "ok" then
        if np.host and np.state == "wait" then np.state = "on"; if p then p.pt = now end end
        return
    end
    if ev == "busy" or ev == "leave" then A.netAlone(ev == "busy" and "친구가 바빠서 수달 동료와 함께 해요" or nil); return end
    if not p then return end
    if ev == "in" then
        if p.phase == "play" then P.pointer(m.k, tonumber(m.x) or 0, tonumber(m.y) or 0, "r" .. tostring(m.p), np.role == "me" and "pal" or "me", true) end
    elseif np.host then return
    elseif ev == "play" then if p.phase == "intro" then p.phase = "play"; p.pt = now end
    elseif ev == "end" then
        if p.phase ~= "result" then p.phase = "play"; NET.force = true; P.endStep(p); NET.force = nil end
        p.score = tonumber(m.score) or p.score; p.scores[#p.scores] = p.score
    elseif ev == "next" then p.i = floor(tonumber(m.i) or p.i); P.next()
    elseif ev == "done" then A.netEnd(); V.panel = nil; A.say("함께 한 미니게임 · " .. floor((tonumber(m.score) or 0) + .5) .. "점 · 결과는 같이 쓰는 캠핑장에 들어가요")
    elseif ev == "quit" then A.netEnd(); V.panel = nil; A.say("친구가 미니게임을 그만뒀어요")
    end
end

-- hard: a special plate's game, harder (P.tune); a shared panel tells the friend in the invite
function P.start(steps, done, reward, quit, guest, hard)
    A.netEnd()
    if guest then hard = guest.hard end
    -- pass = { min, time } for a building game (V.nextPass): each step must reach min within time seconds
    V.panel = { steps = steps, i = 1, scores = {}, hits = 0, over = V.nextOver, pass = V.nextPass, done = done, reward = reward, quit = quit, t = 0, shake = 0, freeze = 0, red = -9, px = W / 2, py = H / 2, hard = hard and true or nil }
    if guest then
        NET.panel = { role = guest.side or "pal", host = false, peer = guest.from, state = "on", seed = guest.seed }
    -- (not in an ending: its mini-game is each player's own, and the friend may be at another picture of it; 2026-12-24)
    elseif V.mode == "two" and A.online() and not V.sc and (not V.demo or V.demoDuo) then
        local peer = next(peers)
        -- the host's half is drawn by lot; the invite tells the friend the other one
        local mine = math.random() < .5 and "me" or "pal"
        NET.panel = { role = mine, host = true, peer = peer, state = "wait", at = V.real or 0, seed = math.random(1, 2147483000) }
        A.co(peer, "invite", { seed = NET.panel.seed, steps = steps, side = mine == "me" and "pal" or "me", hard = V.panel.hard })
    end
    P.next()
end
function P.next()
    local p = V.panel
    -- a shared panel: both screens start every step from the same seed
    if NET.panel then NETRNG.s = (floor(tonumber(NET.panel.seed) or 1) + p.i * 7919) % 2147483646 + 1 end
    local st = STEPS[p.steps[p.i]]
    if p.over and p.over[p.steps[p.i]] then local c2 = {}; for k2, v2 in pairs(st) do c2[k2] = v2 end; c2.n = p.over[p.steps[p.i]]; st = c2 end
    local d = P.vary(P.tune(st, p.hard))
    p.d = d; p.t = 0; p.red = -9; p.marks = {}; p.combo = 0; p.phase = "intro"; p.pt = now; p.k = {}; p.ptrs = {}; p.fx = {}; p.pops = {}; p.stab = nil; p.shows = {}
    KIND[d.kind].start(p, p.k, d)
end
function P.endStep(p)
    if p.phase ~= "play" then return end
    -- in a shared panel the guest's step ends when the host's does (the host's mark is the one that counts)
    if A.isGuest() and not NET.force then return end
    local own = {}
    for _, a in ipairs(p.marks) do if V.mode ~= "bot" or a.who ~= "pal" then own[#own + 1] = a.q end end
    if #own == 0 then own = { 50 } end
    p.score = avg(own); p.scores[#p.scores + 1] = p.score; p.phase = "result"; p.pt = now
    A.tone(p.score >= 65 and 784 or 300, .25, "triangle")
    A.netSay("end", { score = p.score })
end
function P.advance()
    local p = V.panel
    -- a building game ends at the first step not passed (the prototype's failSheet comes at once)
    local failed = p.pass and p.score and p.score < p.pass.min
    p.i = p.i + 1
    if p.i > #p.steps or failed then
        local score = avg(p.scores)
        A.netSay("done", { score = score }); A.netEnd()
        V.panel = nil; p.done(score, p.hits, p.scores)
    else P.next(); A.netSay("next", { i = p.i }) end
end
function P.close()
    local p = V.panel; V.panel = nil
    local np = NET.panel
    if np then A.co(np.peer, np.host and "quit" or "leave"); A.netEnd() end
    if p and p.quit then p.quit() end
    A.say((p and p.pass) and "그만뒀어요 · 잃은 것은 없어요" or ((p and p.quit) and "그만뒀어요 · 쓴 기회와 재료는 돌아오지 않아요" or "그만뒀어요"))
end
function P.pop(p, x, y, txt, c, big) p.pops[#p.pops + 1] = { t = p.t, x = clamp(x, 150, W - 150), y = clamp(y, 150, H - 90), txt = txt, c = c or "#ffffff", big = big } end
function P.burst(p, x, y, c, n, sp)
    NETRNG.vis = NETRNG.vis + 1
    for _ = 1, n do
        local a, v = rnd(0, 6.28), rnd(120, sp or 420)
        p.fx[#p.fx + 1] = { x = x, y = y, vx = cos(a) * v, vy = sin(a) * v - 160, t = p.t, c = c, r = rnd(4, 9) }
    end
    NETRNG.vis = NETRNG.vis - 1
end
function P.mark(p, q, x, y, who, label)
    q = clamp(q, 0, 100); p.marks[#p.marks + 1] = { q = q, who = who or "me" }
    local word, color = GR(q)
    p.combo = q >= 65 and p.combo + 1 or 0
    local other = NET.panel and (who or "me") ~= A.myRole() and who ~= "team" or (not NET.panel and who == "pal")
    P.pop(p, x, y, (other and (NET.panel and "친구 · " or "동료 · ") or "") .. (label or word) .. ((p.combo >= 3 and q >= 65) and ("  x" .. p.combo) or ""), color, q >= 90)
    -- the step's own sound, softer and lower for a weaker mark; the plain tone only when the step or the Scene has none
    if q >= 90 then P.burst(p, x, y, "#ffe37a", 8); if not p.d.smooth then p.freeze = .06 end; p.shake = 10; if not A.hitSound(p, 1) then A.tone(660 + min(p.combo, 7) * 60, .1) end
    elseif q >= 65 then P.burst(p, x, y, "#ffffff", 4); p.shake = 5; if not A.hitSound(p, .8) then A.tone(520, .08) end
    elseif q >= 35 then p.shake = 4; if not A.hitSound(p, .5, .8) then A.tone(330, .09, "triangle") end
    else p.shake = 14; p.red = p.t; A.tone(140, .2, "sawtooth", .08) end
end
local function chips(p, x, y, n, vx, vy1, vy2, r1, r2)
    NETRNG.vis = NETRNG.vis + 1
    for _ = 1, n do p.fx[#p.fx + 1] = { x = x, y = y, vx = rnd(-vx, vx), vy = rnd(vy1, vy2), t = p.t, chip = true, r = rnd(r1, r2) } end
    NETRNG.vis = NETRNG.vis - 1
end

KIND.taps = {}
function KIND.taps.ring(p, d) local a = d.area; return { x = rnd(a[1], a[3]) * W, y = rnd(a[2], a[4]) * H, born = p.t + .25 } end
function KIND.taps.ringR(o, t, d) return 36 + (1 - (t - o.born) / d.life) * 130 end
function KIND.taps.leaf(o, t, d)
    local ph = t - o.t0
    if ph < 0 then return "wait", 0 elseif ph < o.grow then return "grow", ph / o.grow
    elseif ph < o.grow + d.life then return "ripe", (ph - o.grow) / d.life
    elseif ph < o.grow + d.life + .5 then return "wilt", (ph - o.grow - d.life) / .5 end
    return "gone", 0
end
function KIND.taps.start(p, k, d)
    k.ts = {}; k.spawned = 0; k.res = 0; k.next = .2; k.got = 0
    if d.mode == "ripe" then
        local od = {}; for i = 1, #d.spots do od[i] = i - 1 end; shuffle(od)
        for i, s in ipairs(d.spots) do k.ts[i] = { x = s[1] * W, y = s[2] * H, t0 = p.t + od[i] * .42, grow = rnd(.5, .8) } end
    end
    if d.mode == "ring" then k.ts = { KIND.taps.ring(p, d) } end
end
local function sweepDead(list) local out = {}; for _, o in ipairs(list) do if not o.dead then out[#out + 1] = o end end; return out end
function KIND.taps.tick(p, k, d, dt)
    local t = p.t
    if d.mode == "move" then
        if k.spawned < d.n and #k.ts == 0 and t >= k.next then
            local dir = math.random() < .5 and 1 or -1; local y = rnd(d.area[2], d.area[4]) * H
            k.ts[1] = { sc = d.shadow and rnd(.8, 1.3) or 1, x = dir > 0 and -90 or W + 90, y = y, yy = y, dir = dir, v = d.speed + k.spawned * 70, born = t, ph = rnd(0, 6) }
            k.spawned = k.spawned + 1
        end
        for _, o in ipairs(k.ts) do
            o.x = o.x + o.dir * o.v * dt; o.yy = o.y + sin(t * 3 + o.ph) * 26
            if o.x < -120 or o.x > W + 120 then o.dead = true; k.res = k.res + 1; k.next = t + .4; P.mark(p, 0, o.x, o.yy, "me", "놓쳤어요") end
        end
    end
    if d.mode == "pop" then
        if k.spawned < d.n and t >= k.next and #k.ts < (k.spawned >= 2 and 2 or 1) then
            local free = {}
            for _, s in ipairs(d.spots) do local used = false; for _, o in ipairs(k.ts) do if o.s == s then used = true end end; if not used then free[#free + 1] = s end end
            local s = free[math.random(#free)]
            k.ts[#k.ts + 1] = { s = s, x = s[1] * W, y = s[2] * H, born = t }; k.spawned = k.spawned + 1; k.next = t + rnd(.45, .9); A.tone(240, .05, "triangle", .05)
        end
        for _, o in ipairs(k.ts) do if t - o.born > d.life then o.dead = true; k.res = k.res + 1; P.mark(p, 0, o.x, o.y, "me", "놓쳤어요") end end
    end
    if d.mode == "ring" then
        local o = k.ts[1]
        if o and t - o.born > d.life + .22 then P.mark(p, 0, o.x, o.y, "me", "늦었어요"); k.res = k.res + 1; k.ts = k.res < d.n and { KIND.taps.ring(p, d) } or {} end
    end
    k.ts = sweepDead(k.ts)
    if d.mode == "ripe" then
        for _, o in ipairs(k.ts) do if KIND.taps.leaf(o, t, d) == "gone" then o.dead = true; P.mark(p, 0, o.x, o.y, "me", "놓쳤어요") end end
        k.ts = sweepDead(k.ts)
        if #k.ts == 0 then P.endStep(p) end
    elseif k.res >= d.n then P.endStep(p) end
end
function KIND.taps.down(p, k, d, s, x, y)
    local t = p.t; local Rr = max(64, d.size * .45); p.stab = { x = x, y = y, t = t }
    if d.mode == "ring" then
        local o = k.ts[1]; if not o or t < o.born then return end
        if hypot(x - o.x, y - o.y) > 95 then P.mark(p, 15, x, y, "me", "빗나갔어요")
        else
            local e = abs(KIND.taps.ringR(o, t, d) - 36)
            P.mark(p, e <= 10 and 100 or (e <= 24 and 80 or (e <= 44 and 50 or 20)), o.x, o.y, "me", e > 44 and "박자가 안 맞아요" or nil); P.burst(p, o.x, o.y, "#cfd3d6", 5)
        end
        k.res = k.res + 1; k.ts = k.res < d.n and { KIND.taps.ring(p, d) } or {}; return
    end
    if d.mode == "ripe" then
        local o
        for _, c in ipairs(k.ts) do if not c.dead and hypot(x - c.x, y - c.y) < Rr then o = c; break end end
        if not o then return end
        local st, g = KIND.taps.leaf(o, t, d)
        if st == "ripe" then P.mark(p, abs(g - .5) < .33 and 100 or 80, o.x, o.y); p.hits = p.hits + 1; k.got = k.got + 1; o.dead = true
        elseif st == "wilt" then P.mark(p, 30, o.x, o.y, "me", "시들었어요"); o.dead = true
        elseif st == "grow" then if o.early then P.pop(p, o.x, o.y, "아직 어려요") else o.early = true; P.mark(p, 30, o.x, o.y, "me", "아직 어려요") end end
        return
    end
    local best, bd = nil, Rr
    for _, o in ipairs(k.ts) do local dd = hypot(x - o.x, y - (o.yy or o.y)); if dd < bd then bd = dd; best = o end end
    if not best then P.mark(p, 20, x, y, "me", "헛손질"); return end
    best.dead = true; k.ts = sweepDead(k.ts); k.res = k.res + 1; p.hits = p.hits + 1; k.next = t + .4
    local r = (t - best.born) / (d.life or 1)
    local sz = d.size * (best.sc or 1); local mid = bd < sz * .24
    if d.shadow then p.shows[#p.shows + 1] = { n = d.obj, x = best.x, y = best.yy, t = t, h = sz, flip = best.dir > 0 }; P.burst(p, best.x, best.yy, "#cfeeff", 8, 300) end
    if d.mode == "move" then P.mark(p, mid and 100 or 72, best.x, best.yy, "me", mid and ((best.sc > 1.15) and "월척!" or nil) or "스쳤어요")
    else P.mark(p, r < .5 and 100 or (r < .8 and 80 or 65), best.x, best.yy or best.y, "me") end
end
function KIND.taps.prog(p, k, d) return (d.mode == "ripe" and k.got or k.res) .. " / " .. d.n end
function KIND.taps.draw(p, k, d)
    local t = p.t
    if d.base then G.spr(d.base, W / 2, H / 2, 380) end
    if d.holes then for _, s in ipairs(d.spots) do G.ell(s[1] * W, s[2] * H + 34, 62, 20, "#5b432c88") end end
    for _, o in ipairs(k.ts) do
        if d.mode == "move" then
            if d.shadow then G.shade(d.obj, o.x, o.yy, d.size * o.sc, o.dir > 0) else G.spr(d.obj, o.x, o.yy, d.size * o.sc, o.dir > 0) end
        elseif d.mode == "pop" then
            local a = t - o.born; local sc = min(1, a * 9) * (1 + .06 * sin(t * 20))
            G.spr(d.obj, o.x, o.y - 10 * min(1, a * 9), d.size * sc)
            G.ring(o.x, o.y, d.size * (.62 - .3 * clamp(a / d.life, 0, 1)), "#ffffff", true)
        elseif d.mode == "ripe" then
            local st, g = KIND.taps.leaf(o, t, d)
            if st == "ripe" then G.circ(o.x, o.y, 74 + 8 * sin(t * 10), "#ffe37a66"); G.spr(d.obj, o.x, o.y, d.size * (1 + .05 * sin(t * 10)))
            elseif st == "grow" then G.spr(d.obj, o.x, o.y + 30 * (1 - g), d.size * (.3 + .6 * g))
            elseif st == "wilt" then G.spr(d.obj, o.x, o.y + 20 * g, d.size * .9, false, 40 * g, .55 * (1 - g)) end
        elseif t >= o.born then
            G.circ(o.x, o.y, 14, "#ffe37a"); G.ring(o.x, o.y, 36, "#ffe37a", true)
            local r = KIND.taps.ringR(o, t, d)
            if r > 4 then G.ring(o.x, o.y, r, abs(r - 36) <= 10 and "#7be06a" or "#ffffff", true) end
        end
    end
    if d.tool and p.stab and t - p.stab.t < (d.tool == "spear" and .3 or .22) then
        if d.tool == "spear" then   -- its point down, driven along itself into the tapped place (2026-12-24, user: "물고기를 찌르는 방향으로")
            local u = 1 - min(1, (t - p.stab.t) / .08); G.spr("spear", p.stab.x + 32 + u * 24, p.stab.y - 214 - u * 170, 460, false, 188)
        else G.spr(d.tool, p.stab.x + 44, p.stab.y - 60 + (t - p.stab.t) * 120, 150) end
    end
end

KIND.swipe = {}
function KIND.swipe.start(p, k, d) k.i = 1; k.cuts = {}; k.prog = 0; k.hit = -9 end
function KIND.swipe.up(p, k, d, s, x, y)
    local dx, dy = x - s.x0, y - s.y0; local len = hypot(dx, dy); local dur = max(.03, p.t - s.t0)
    if len < 90 then if len > 30 then P.pop(p, x, y, "더 길게 그어요") end; return end
    if d.judge == "power" then
        local along = d.dir == "down" and dy or -dy
        if along < abs(dx) then P.pop(p, x, y, d.dir == "down" and "위에서 아래로!" or "아래에서 위로!"); return end
        local v = len / dur / (d.pow or 1)
        local q = v >= 2000 and 100 or (v >= 1100 and 65 + (v - 1100) / 900 * 35 or (v >= 500 and 35 + (v - 500) / 600 * 30 or 20))
        k.prog = k.prog + max(.12, q / 100 * d.per); k.hit = p.t
        P.mark(p, q, W * d.pos[1], H * d.pos[2] - 90, "me", q >= 90 and "힘껏!" or (q < 65 and "약해요" or nil))
        chips(p, W * d.pos[1], H * d.pos[2], 3, 380, -520, -200, .6, 1.1)
        if k.prog >= 1 then P.endStep(p) end
        return
    end
    local g = d.lines[k.i]; local gx, gy = (g[3] - g[1]) * W, (g[4] - g[2]) * H; local gl = hypot(gx, gy)
    local ang = abs(math.atan(dy, dx) - math.atan(gy, gx)) * 180 / pi % 180
    if ang > 90 then ang = 180 - ang end
    if d.oneWay and dx * gx + dy * gy < 0 then ang = 90 end
    local mx, my = (s.x0 + x) / 2 - g[1] * W, (s.y0 + y) / 2 - g[2] * H
    local off = hypot(abs(mx * gy - my * gx) / gl, max(0, abs((mx * gx + my * gy) / gl - gl / 2) - gl * .2))
    local dev = 0
    for _, q in ipairs(s.path) do dev = max(dev, abs((q[1] - s.x0) * dy - (q[2] - s.y0) * dx) / len) end
    local pen = { max(0, ang - 5) * 3, max(0, off - 20) * .7, max(0, .75 - len / gl) * 130, max(0, dev - 14) * 1.5 }
    local q = 100 - (pen[1] + pen[2] + pen[3] + pen[4]) * (d.tight or 1)
    local worst = 1; for i = 2, 4 do if pen[i] > pen[worst] then worst = i end end
    k.cuts[#k.cuts + 1] = { s.x0, s.y0, x, y }; k.i = k.i + 1
    P.mark(p, q, (s.x0 + x) / 2, (s.y0 + y) / 2, "me", q < 65 and ({ "삐뚤어요", "빗나갔어요", "짧아요", "흔들렸어요" })[worst] or nil)
    if k.i > #d.lines then P.endStep(p) end
end
function KIND.swipe.prog(p, k, d) return d.judge == "power" and (floor(min(1, k.prog) * 100 + .5) .. "%") or ((k.i - 1) .. " / " .. #d.lines) end
function KIND.swipe.draw(p, k, d)
    local ox, oy = d.pos[1] * W, d.pos[2] * H; local kick = max(0, 1 - (p.t - k.hit) * 6)
    if d.pair then
        G.spr(d.obj, ox - 110, oy, d.size); G.spr(d.obj, ox + 110, oy, d.size)
        if k.i > 1 then G.spr("skewer", ox, oy, 46) end
    elseif d.judge == "power" and d.dir == "up" then G.spr(d.obj, ox, oy - min(1, k.prog) * 120 - kick * 30, d.size, false, d.rot or 0)
    else G.spr(d.obj, ox + kick * rnd(-6, 6), oy + kick * 8, d.size, false, d.rot or 0) end
    if d.judge == "power" and d.dir == "down" then
        local n = min(1, k.prog)
        if n > 0 then G.shape("tri", ox - 78 + 75 * n, oy + 10 + (46 * n + 6) / 2, 150 * n, 46 * n + 6, "#3a2414") end
    end
    if d.judge == "line" then
        for i, g in ipairs(d.lines) do
            if i >= k.i then G.dash(g[1] * W, g[2] * H, g[3] * W, g[4] * H, i == k.i and "#fffffff0" or "#ffffff66", i == k.i and 7 or 4) end
        end
        for _, c in ipairs(k.cuts) do G.line(c[1], c[2], c[3], c[4], "#3a1f10cc", 6) end
    end
end

-- tug: the soil grips and lets go in turns. Pull up while it is loose (green), hold still while it grips (red); a
-- yellow moment warns before the grip
KIND.tug = {}
function KIND.tug.next(p, k) k.prog = 0; k.st = "loose"; k.untilAt = p.t + rnd(.8, 1.1) * p.d.ez; k.wins = 1; k.got = 0; k.bad = 0; k.lock = 0; k.sc = rnd(.85, 1.3) end
function KIND.tug.start(p, k, d) k.i = 0; KIND.tug.next(p, k) end
function KIND.tug.tick(p, k, d)
    if p.t < k.untilAt then return end
    if k.st == "loose" then k.st = "warn"; k.untilAt = p.t + .45 * d.ez
    elseif k.st == "warn" then k.st = "tight"; k.untilAt = p.t + rnd(.5, .8); k.bad = 0; A.tone(200, .1, "square", .04)
    else k.st = "loose"; k.untilAt = p.t + rnd(.7, 1) * d.ez; k.wins = k.wins + 1; k.got = 0; A.tone(600, .08) end
end
function KIND.tug.down(p, k, d, s, x, y)
    s.grab = hypot(x - W * d.pos[1], y - (H * d.pos[2] - k.prog * 190 - 40)) < 250
    if not s.grab then P.pop(p, x, y, "잎을 잡아요") end
end
function KIND.tug.move(p, k, d, s, x, y)
    if not s.grab or p.t < k.lock then return end
    local dy = s.ly - y; if dy <= 0 then return end
    if k.st == "tight" then
        k.bad = k.bad + dy
        if k.bad > 48 then P.mark(p, 15, W * d.pos[1], H * .32, "me", "뚝! 꽉 잡을 땐 멈춰요"); k.prog = max(0, k.prog - .15); k.lock = p.t + .4; k.bad = 0; s.grab = false end
        return
    end
    local add = min(dy / d.need, .56 - k.got); if add <= 0 then return end
    k.got = k.got + add; k.prog = k.prog + add
    if k.prog >= 1 then
        P.mark(p, k.wins <= 2 and 100 or (k.wins == 3 and 82 or 65), W * d.pos[1], H * .32, "me", k.wins <= 2 and (k.sc > 1.15 and "왕당근!" or "쑥!") or nil)
        p.shows[#p.shows + 1] = { n = d.obj, x = W * d.pos[1], y = H * d.pos[2] - 150, t = p.t, h = d.size * k.sc }
        k.i = k.i + 1; p.hits = p.hits + 1; s.grab = false
        if k.i >= d.n then P.endStep(p) else KIND.tug.next(p, k) end
    end
end
function KIND.tug.prog(p, k, d) return k.i .. " / " .. d.n end
function KIND.tug.draw(p, k, d)
    local ox, oy = d.pos[1] * W, d.pos[2] * H
    local c = k.st == "tight" and "#ff8a78" or (k.st == "warn" and "#ffd84a" or "#7be06a"); local sh = k.st == "tight" and rnd(-5, 5) or 0
    G.ell(ox, oy + 70, 190, 60, c .. "55")
    local cy = oy + 70 - k.prog * 190; local top = cy - d.size / 2
    G.sprTop(d.obj, ox + sh, top, d.size, (oy + 62 - top) / d.size)
    G.spr("dirt", ox, oy + 84, 110)
    G.pill(ox - 170, oy - 250, 340, 56, c)
    G.text(k.st == "tight" and "꽉! 멈춰요" or (k.st == "warn" and "곧 꽉 잡아요…" or "느슨해요 · 위로 쭉!"), ox, oy - 221, 26, "#3a2718", "center")
    G.pill(ox + 220, oy - 170, 26, 240, "#0007")
    local f = min(1, k.prog); G.rect(ox + 224, oy + 66 - 232 * f, 18, 232 * f, "#ffb347")
end

-- shake: back-and-forth strokes, no beat to match. judge "len" = every stroke must run long enough (saw),
-- "fast" = every stroke must be quick (rock)
KIND.shake = {}
-- k.need: middle of the green band, the stroke length to turn around at (new for every stroke)
function KIND.shake.start(p, k, d) k.c = 0; k.dir = 0; k.ext = 0; k.from = 0; k.last = nil; k.cur = 0; k.need = d.len and d.len * rnd(.6, 1.1) or 0 end
function KIND.shake.down(p, k, d, s, x) k.ext = x; k.from = x; k.dir = 0; k.cur = 0 end
function KIND.shake.move(p, k, d, s, x)
    if k.dir == 0 then
        if abs(x - k.ext) > 24 then k.dir = x > k.ext and 1 or -1; k.ext = x; if k.last == nil then k.last = p.t end end
        return
    end
    if (x - k.ext) * k.dir > 0 then k.ext = x; k.cur = abs(k.ext - k.from); return end
    if abs(x - k.ext) < 40 then return end
    local st, len = p.t - k.last, abs(k.ext - k.from)
    k.last = p.t; k.dir = -k.dir; k.from = k.ext; k.ext = x; k.cur = 0
    if len < d.min then return end
    k.c = k.c + 1
    local q, over
    if d.judge == "len" then
        -- saw: turn around while the stroke length is inside the green band, neither short of it nor past it
        local hw = d.len * .13; local e = abs(len - k.need); over = len > k.need
        q = e <= hw and 100 or (e <= hw * 2.2 and 72 or 40); k.need = d.len * rnd(.6, 1.1)
    else q = st <= d.fast and 100 or (st <= d.fast * 1.5 and 72 or 40) end
    local label = nil
    if q ~= 100 then
        if d.judge ~= "len" then label = "더 빠르게!" elseif over then label = "너무 밀었어요 · 초록에서 돌려요" else label = "짧아요 · 초록까지 밀어요" end
    end
    P.mark(p, q, p.px, H * .3, "me", label)
    if d.tool == "saw" then chips(p, W / 2 + 40, H * .42, 2, 300, -380, -140, .4, .8) end
    if k.c >= d.n then P.endStep(p) end
end
function KIND.shake.tick(p, k, d) if k.last ~= nil and p.t - k.last > d.stall then k.last = p.t; P.mark(p, 0, W / 2, H * .4, "me", d.stallMsg) end end
function KIND.shake.prog(p, k, d) return k.c .. " / " .. d.n end
function KIND.shake.draw(p, k, d)
    local ox, oy = d.pos[1] * W, d.pos[2] * H; local wob = held(p) and (p.px - W / 2) * .25 or 0
    if d.tool == "saw" then
        G.spr(d.obj, ox, oy, 190); G.spr("saw", ox + wob * 1.6 + 40, oy - 70, 210); G.rect(ox + 38, oy - 95, 5, min(1, k.c / d.n) * 190, "#3a2414")
    else G.spr(d.obj, ox + wob, oy, d.size, false, (d.rot or 0) + (d.obj == "rock" and wob * .08 or 0)) end
    if d.judge == "len" then
        local bx, by = W / 2 - 200, H - 74; local full = d.len * 1.4; local hw = d.len * .13; local c = k.cur
        local past, inb = c > k.need + hw, c >= k.need - hw
        G.gauge(bx, by, 400, 24, { fill = c / full, col = past and "#ff7a68" or "#ffc15a", zones = { { (k.need - hw) / full, (k.need + hw) / full, inb and "#b9ff8f" or "#7be06ad9" } }, at = c / full })
        G.text(past and "너무 밀었어요!" or (inb and "지금! 방향을 바꿔요" or "초록 칸에서 방향을 바꿔요"), W / 2, by - 58, 20, "#ffffff", "center")
    else G.text("멈추지 말고 빠르게 좌우로!", W / 2, H - 62, 24, "#ffffff", "center") end
end

-- follow: drag the pan so it stays over a flame that wanders; judged every half second by the average distance
KIND.follow = {}
function KIND.follow.start(p, k, d) k.x = W / 2; k.ph = rnd(0, 6); k.acc = 0; k.win = 0; k.n = 0; k.go = false; k.e = 0 end
function KIND.follow.hot(p, k, d) return clamp(W / 2 + d.amp * (.62 * sin(p.t * d.w + k.ph) + .38 * sin(p.t * d.w * 2.3 + k.ph * 2)), 230, W - 230) end
function KIND.follow.move(p, k, d, s, x) k.x = clamp(k.x + (x - s.lx), 190, W - 190) end
function KIND.follow.tick(p, k, d, dt)
    if not k.go then if held(p) or p.t > 1.2 then k.go = true else return end end
    k.e = abs(k.x - KIND.follow.hot(p, k, d)); k.acc = k.acc + k.e * dt; k.win = k.win + dt
    if k.win >= .5 then
        local m = k.acc / k.win
        P.mark(p, m <= d.tol and 100 or (m <= d.tol * 2 and 78 or (m <= d.tol * 3.4 and 45 or 15)), k.x, H * .36, "me", m > d.tol * 3.4 and "불에서 벗어났어요" or nil)
        k.acc = 0; k.win = 0; k.n = k.n + 1
        if k.n >= d.n then P.endStep(p) end
    end
end
function KIND.follow.prog(p, k, d) return "익힘 " .. floor(k.n / d.n * 100 + .5) .. "%" end
function KIND.follow.draw(p, k, d)
    local t = p.t; local hx = KIND.follow.hot(p, k, d); local cy = H * .56; local on = k.e <= d.tol * 2
    G.shape("glow", hx, cy + 20, 340, 340, "#ff8a2acc"); G.shape("glow", hx, cy + 20, 150, 150, "#ffe9a0ee")
    for i = 0, 4 do
        local fh = (70 + 40 * sin(t * 11 + i * 2)) * (.8 + .2 * sin(t * 7 + i)); local x = hx - 80 + i * 40
        G.shape("flame", x, cy + 70 - fh * .45, 44, fh * .9, "#ffc23add")
    end
    G.spr("pan", k.x + 46, cy, 210)
    G.spr(d.obj, k.x - 26, cy - 4, d.size, false, -6)
    if on and k.go and math.random() < .3 then p.fx[#p.fx + 1] = { x = k.x - 30 + rnd(-60, 60), y = cy - 20, vx = rnd(-60, 60), vy = rnd(-330, -200), t = p.t, c = "#fff7d0", r = rnd(2, 5) } end
    G.ringE(k.x - 28, cy, 128, 74, k.e <= d.tol and "#7be06a" or (on and "#ffd84a" or "#ff8a78"))
    if not k.go and p.phase ~= "intro" then G.text("팬을 잡고 좌우로 끌어요", W / 2, H * .82, 26, "#ffffff", "center") end
end

KIND.rub = {}
function KIND.rub.start(p, k, d)
    k.t0 = nil
    if d.mode == "fill" then
        k.f = { 0, 0, 0 }; k.done = { false, false, false }; k.on = 0; k.xs = {}
        for i = 1, 3 do k.xs[i] = W * d.pos[1] + (i - 2) * 240 end
    else
        k.cells = {}; k.acc = 0; local a = d.area
        for r = 0, d.rows - 1 do for c = 0, d.cols - 1 do
            k.cells[#k.cells + 1] = { x = (a[1] + (c + .5) / d.cols * (a[3] - a[1])) * W, y = (a[2] + (r + .5) / d.rows * (a[4] - a[2])) * H, on = true }
        end end
        k.hid = { k.cells[math.random(1, 9)], k.cells[math.random(10, 18)] }
    end
end
function KIND.rub.judge(p, k, i)
    local f = k.f[i]; k.done[i] = true
    P.mark(p, f > 1.4 and 25 or (f > 1.2 and 70 or (f >= .9 and 100 or (f >= .7 and 70 or 40))), k.xs[i], H * .36, "me", f > 1.4 and "물이 넘쳐요" or (f < .7 and "목말라요" or nil))
    if k.done[1] and k.done[2] and k.done[3] then P.endStep(p) end
end
local function anyOn(cells) for _, c in ipairs(cells) do if c.on then return true end end; return false end
function KIND.rub.move(p, k, d, s, x, y)
    if d.mode == "fill" then return end
    if k.t0 == nil then k.t0 = p.t end
    local dx, dy = x - s.lx, y - s.ly; k.acc = k.acc + hypot(dx, dy)
    local step = d.need / #k.cells
    while k.acc >= step and anyOn(k.cells) do
        k.acc = k.acc - step
        local b, bd = nil, 1e9
        for _, c in ipairs(k.cells) do local dd = hypot(x - c.x, y - c.y); if c.on and dd < bd then bd = dd; b = c end end
        b.on = false
        for _ = 1, 3 do p.fx[#p.fx + 1] = { x = b.x + rnd(-40, 40), y = b.y + rnd(-20, 20), vx = dx * 18 + rnd(-90, 90), vy = dy * 18 - rnd(60, 200), t = p.t, c = "#d8b98a", r = rnd(4, 9) } end
        A.tone(rnd(180, 260), .04, "triangle", .05)
    end
    if not anyOn(k.cells) then
        local tt = p.t - k.t0
        P.mark(p, tt <= d.par and 100 or max(40, 100 - (tt - d.par) / d.par * 60), W / 2, H * .45, "me", tt <= d.par and "재빨라요!" or nil); P.endStep(p)
    end
end
function KIND.rub.down(p, k, d, s, x, y) KIND.rub.move(p, k, d, s, x, y) end
function KIND.rub.tick(p, k, d, dt)
    if d.mode ~= "fill" then return end
    local s = first(p.ptrs); local on = 0
    if s then for i, x in ipairs(k.xs) do if abs(s.x - x) < 100 then on = i end end end
    if k.on > 0 and k.on ~= on and not k.done[k.on] and k.f[k.on] >= .5 then KIND.rub.judge(p, k, k.on) end
    k.on = on
    if on > 0 and not k.done[on] and p.phase == "play" then
        k.f[on] = k.f[on] + dt / d.fillT
        if math.random() < .4 then p.fx[#p.fx + 1] = { x = s.x - 30 + rnd(-14, 14), y = s.y + 50, vx = rnd(-30, 30), vy = 260, t = p.t, c = "#8fd3ff", r = 5 } end
        if k.f[on] >= 1.6 then KIND.rub.judge(p, k, on) end
    end
end
function KIND.rub.prog(p, k, d)
    if d.mode == "fill" then local n = 0; for i = 1, 3 do if k.done[i] then n = n + 1 end end; return n .. " / 3" end
    local off = 0; for _, c in ipairs(k.cells) do if not c.on then off = off + 1 end end
    return floor(100 * off / #k.cells + .5) .. "%"
end
function KIND.rub.draw(p, k, d)
    if d.mode == "fill" then
        for i, x in ipairs(k.xs) do
            local f = k.f[i]; local y = H * d.pos[2]
            G.spr("sprout", x, y + 20 - 30 * min(1, f), d.size * (1 + .5 * min(1.2, f)))
            local bx, by, bh = x - 18, y - 250, 150
            local function m(v) return by + bh - clamp(v / 1.6, 0, 1) * bh end
            G.gauge(bx + 4, by, 28, bh, { fill = f / 1.6, col = "#9adcff", zones = { { .9 / 1.6, 1.2 / 1.6, "#7be06ad9" }, { 1.24 / 1.6, 1, "#ff8a78cc" } } })
            if k.done[i] then G.shape("check", x, by - 24, 34, 34, "#ffffff") end
        end
        local s = first(p.ptrs); if s then G.spr("can", s.x + 50, s.y + 40, 180) end
    else
        for _, c in ipairs(k.hid) do G.spr("clam", c.x, c.y, 96) end
        for _, c in ipairs(k.cells) do if c.on then G.spr("p_sand", c.x, c.y + 4, 150) end end
    end
end

-- seq: snap the stem in the order of the arrows; judged by how quickly each one follows and by wrong directions
KIND.seq = {}
function KIND.seq.gen(p, k, d)
    k.arr = {}
    for i = 1, d.len do local a; repeat a = math.random(0, 3) until i == 1 or a ~= k.arr[i - 1]; k.arr[i] = a end
    k.j = 1; k.t0 = p.t + .25; k.res = {}
end
function KIND.seq.start(p, k, d) k.i = 0; k.hit = -9; k.dir = 0; KIND.seq.gen(p, k, d) end
function KIND.seq.move(p, k, d, s, x, y)
    if s.used then return end
    local dx, dy = x - s.x0, y - s.y0; if hypot(dx, dy) < 70 then return end
    s.used = true
    local dir = abs(dx) > abs(dy) and (dx > 0 and 1 or 0) or (dy > 0 and 3 or 2)
    local ok = dir == k.arr[k.j]; local rt = p.t - k.t0
    k.dir = dir; k.hit = p.t; k.res[k.j] = ok
    P.mark(p, ok and (rt <= .55 and 100 or (rt <= 1 and 80 or 60)) or 20, W * d.pos[1], H * .95, "me", (not ok) and "반대로 꺾었어요" or nil)
    k.j = k.j + 1; k.t0 = p.t
    if k.j > d.len then
        p.shows[#p.shows + 1] = { n = d.obj, x = W * d.pos[1], y = H * d.pos[2] - 60, t = p.t, h = d.size }
        k.i = k.i + 1; p.hits = p.hits + 1
        if k.i >= d.n then P.endStep(p) else KIND.seq.gen(p, k, d) end
    end
end
function KIND.seq.prog(p, k, d) return k.i .. " / " .. d.n end
function KIND.seq.draw(p, k, d)
    local ox, oy = d.pos[1] * W, d.pos[2] * H; local a = max(0, 1 - (p.t - k.hit) * 4)
    local Vd = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }; local v = Vd[k.dir + 1]
    G.spr(d.obj, ox + v[1] * 40 * a, oy + v[2] * 30 * a, d.size, false, v[1] * 26 * a)
    for i, g in ipairs(k.arr) do
        local x, y = ox + (i - 1 - (d.len - 1) / 2) * 120, oy - 230; local cur, done = i == k.j, i < k.j
        G.circ(x, y, cur and 50 + 4 * sin(p.t * 10) or 40, done and (k.res[i] and "#7be06a" or "#ff8a78") or (cur and "#ffd84a" or "#fff3d6cc"))
        G.arrow(g, x, y, cur and 54 or 40, "#3a2718")
    end
    if k.j <= d.len then
        local c = Vd[k.arr[k.j] + 1]; local t = (p.t * 2) % 1
        G.alpha = 1 - t; G.arrow(k.arr[k.j], ox + c[1] * (190 + t * 60), oy + c[2] * (150 + t * 50), 90, "#ffd84a"); G.alpha = 1
    end
end

-- shared by timing, juggle and fire: how well done is the food when flipped
local function heat(h)
    if h < .62 then return 45, "덜 익었어요" elseif h < .72 then return 80, nil elseif h < .84 then return 100, nil
    elseif h < .94 then return 75, "살짝 눌었어요" elseif h < 1.1 then return 40, "탔어요" end
    return 10, "새까맣게 탔어요"
end
local function heatBar(h, bx, by, bw, bh)
    bx = bx or W / 2 - 200; by = by or H - 74; bw = bw or 400; bh = bh or 22

    G.gauge(bx, by, bw, bh, { fill = max(0, h) / 1.1, col = h > .94 and "#ff7a58" or "#ffc15a", zones = { { .62 / 1.1, .94 / 1.1, "#c9f0a0cc" }, { .72 / 1.1, .84 / 1.1, "#5fd24f" }, { .96 / 1.1, 1, "#d8553acc" } }, at = max(0, h) / 1.1 })
end
local function food(d, h, flipT)
    local ox, oy = W / 2, H * (d.pos and d.pos[2] or .48)
    local sy = flipT < .35 and abs(cos(flipT / .35 * pi)) or 1; local lift = flipT < .35 and sin(flipT / .35 * pi) * 70 or 0
    sy = max(.06, sy)
    local function part(name, x, hh, rot) local r = R[name]; G.put(r[1], r[2], r[3], r[4], r[5], ox + x, oy - lift, hh * r[6], hh * sy, rot or 0, 1, 1, 1, 1) end
    if d.pair then part("skewer", 0, 46); part(d.obj, -110, d.size); part(d.obj, 110, d.size)
    elseif (d.rot or 0) == 90 then local r = R[d.obj]; G.put(r[1], r[2], r[3], r[4], r[5], ox, oy - lift, d.size * r[6] * sy, d.size, 90, 1, 1, 1, 1)
    else part(d.obj, 0, d.size) end
    if h > .94 then for i = 0, 3 do G.circ(ox - 90 + i * 60 + sin(now * 3 + i) * 12, oy - 120 - ((now * 90 + i * 40) % 120), 22, "#55555588") end end
end
KIND.timing = {}
function KIND.timing.start(p, k, d) k.c = 0; k.t0 = 0; k.dur = d.dur * rnd(.75, 1.15); k.flip = -9 end
function KIND.timing.h(p, k) return (p.t - k.t0) / k.dur end
function KIND.timing.judge(p, k, d)
    local q, label = heat(KIND.timing.h(p, k)); P.mark(p, q, W / 2, H * .3, "me", label)
    -- each side cooks at its own pace (quicker on the whole as it goes on), after a pause of its own
    k.c = k.c + 1; k.flip = p.t; k.t0 = p.t + rnd(.4, .75); k.dur = d.dur * (.85 ^ k.c) * rnd(.75, 1.2)
    if k.c >= d.n then P.endStep(p) end
end
function KIND.timing.down(p, k, d, s, x, y)
    if p.t - k.flip < .4 then return end
    if KIND.timing.h(p, k) < .4 then P.pop(p, x, y, "아직!"); return end
    KIND.timing.judge(p, k, d)
end
function KIND.timing.tick(p, k, d) if KIND.timing.h(p, k) >= 1.1 then KIND.timing.judge(p, k, d) end end
function KIND.timing.prog(p, k, d) return k.c .. " / " .. d.n end
function KIND.timing.draw(p, k, d)
    local h = KIND.timing.h(p, k); food(d, h, p.t - k.flip)
    if h >= .62 and h < .94 then G.ringE(W / 2, H * (d.pos and d.pos[2] or .48), 260 + 10 * sin(now * 8), 170, (h >= .72 and h < .84) and "#3fae3f" or "#a5e08f") end
    heatBar(h)
end

-- juggle: several skewers cook at their own pace; tap each one when it is done (turn it once, then take it off)
KIND.juggle = {}
function KIND.juggle.start(p, k, d)
    k.s = {}; k.done = 0
    local mul = shuffle({ 1, 1.25, .85 }) -- which skewer cooks fastest, and how far along each starts, differs every time
    for i, y in ipairs(d.rows) do k.s[i] = { y = y * H, h = -rnd(0, .55), dur = d.dur * mul[(i - 1) % 3 + 1] * rnd(.9, 1.12), side = 0, flip = -9, off = false } end
end
function KIND.juggle.act(p, k, d, o, auto, x, y)
    if p.phase ~= "play" or p.t - o.flip < .35 then return end
    if not auto and o.h < .4 then P.pop(p, x, y, "아직!"); return end
    local q, label = heat(o.h); P.mark(p, q, W / 2, o.y - 20, "me", label)
    o.flip = p.t; o.h = -.15; o.side = o.side + 1; o.dur = o.dur * rnd(.75, 1.05)
    if o.side >= 2 then o.off = true; k.done = k.done + 1; if k.done >= #k.s then P.endStep(p) end end
end
function KIND.juggle.down(p, k, d, s, x, y)
    local b, bd = nil, 78
    for _, o in ipairs(k.s) do local dd = abs(y - o.y); if not o.off and dd < bd then bd = dd; b = o end end
    if b then KIND.juggle.act(p, k, d, b, false, x, y) end
end
function KIND.juggle.tick(p, k, d, dt)
    for _, o in ipairs(k.s) do if not o.off then o.h = o.h + dt / o.dur; if o.h >= 1.1 then KIND.juggle.act(p, k, d, o, true) end end end
end
function KIND.juggle.prog(p, k, d) return k.done .. " / " .. #k.s end
function KIND.juggle.draw(p, k, d)
    for _, o in ipairs(k.s) do
        local a = p.t - o.flip; local cx = W / 2 - 70
        if not (o.off and a > .45) then
            if o.off then G.alpha = 1 - a / .45 end
            local sy = (a < .3 and not o.off) and max(.08, abs(cos(a / .3 * pi))) or 1
            local up = o.off and a * 260 or (a < .3 and sin(a / .3 * pi) * 40 or 0)
            if not o.off and o.h >= .62 and o.h < .94 then G.ringE(cx, o.y, 300 + 6 * sin(now * 8), 62, (o.h >= .72 and o.h < .84) and "#3fae3f" or "#a5e08f") end
            local function part(name, x, hh) local r = R[name]; G.put(r[1], r[2], r[3], r[4], r[5], cx + x, o.y - up, hh * r[6], hh * sy, 0, 1, 1, 1, 1) end
            part("skewer", 0, 40); part(d.obj, -120, d.size); part(d.obj, 0, d.size); part(d.obj, 120, d.size)
            G.alpha = 1
            if not o.off then
                local bx, by = W / 2 + 270, o.y - 11
                heatBar(max(0, o.h), bx, by, 190, 22)
                G.text(o.side > 0 and "꺼내기" or "뒤집기", bx + 95, by - 22, 17, "#ffffff", "center")
            end
        end
    end
end

-- place: drag each ingredient onto its own outline in the pot
KIND.place = {}
function KIND.place.start(p, k, d)
    local sl = shuffle({ { .44, .4 }, { .57, .47 }, { .48, .61 } }); k.it = {}; k.done = 0
    -- the places shift a little, and the tray is in a new order
    local items = {}; for i, n in ipairs(d.items) do items[i] = n end; shuffle(items)
    for i, n in ipairs(items) do
        k.it[i] = { n = n[1], h = n[2], hx = W * .13, hy = H * (.36 + (i - 1) * .2), x = W * .13, y = H * (.36 + (i - 1) * .2), sx = (sl[i][1] + rnd(-.02, .02)) * W, sy = (sl[i][2] + rnd(-.02, .02)) * H, ok = false }
    end
end
function KIND.place.down(p, k, d, s, x, y)
    s.it = nil
    for _, o in ipairs(k.it) do if not o.ok and hypot(x - o.x, y - o.y) < 95 then s.it = o; break end end
end
function KIND.place.move(p, k, d, s, x, y) if s.it then s.it.x = x; s.it.y = y - 50 end end
function KIND.place.up(p, k, d, s)
    local o = s.it; if not o then return end
    local dd = hypot(o.x - o.sx, o.y - o.sy)
    if dd <= 95 then
        o.ok = true; o.x = o.sx; o.y = o.sy; k.done = k.done + 1
        P.mark(p, dd <= 32 * d.fit and 100 or (dd <= 62 * d.fit and 80 or 60), o.sx, o.sy, "me", dd > 62 * d.fit and "비뚤게 놓였어요" or nil)
        if k.done >= #k.it then P.endStep(p) end
    else
        for _, q in ipairs(k.it) do if q ~= o and not q.ok and hypot(o.x - q.sx, o.y - q.sy) < 95 then P.mark(p, 25, o.x, o.y, "me", "자리가 달라요"); break end end
        o.x = o.hx; o.y = o.hy
    end
end
function KIND.place.prog(p, k, d) return k.done .. " / " .. #k.it end
function KIND.place.draw(p, k, d)
    G.rr(W * .13 - 80, H * .24, 160, H * .56, "#fff3d6cc")
    for _, o in ipairs(k.it) do if not o.ok then G.ring(o.sx, o.sy, 66, "#ffffffaa", true); G.shade(o.n, o.sx, o.sy, o.h) end end
    for _, o in ipairs(k.it) do G.spr(o.n, o.x, o.y, o.h * (o.ok and 1 or 1.1)) end
end

-- hover: steam builds by itself; hold a finger down to let it out. Keep the needle inside the band, which steps down
-- from strong fire to resting
KIND.hover = {}
function KIND.hover.start(p, k, d) k.v = .72; k.inb = 0; k.win = 0; k.n = 0; k.go = false; k.t0 = 0 end
function KIND.hover.target(p, k, d)
    local u = clamp((p.t - k.t0) / (d.n * .5), 0, 1)
    if u < .3 then return .72 elseif u < .4 then return .72 - (u - .3) / .1 * .22 elseif u < .65 then return .5 elseif u < .75 then return .5 - (u - .65) / .1 * .22 end
    return .28
end
function KIND.hover.tick(p, k, d, dt)
    local hold = held(p)
    if not k.go then if hold or p.t > 1 then k.go = true; k.t0 = p.t else return end end
    k.v = clamp(k.v + (hold and -1 or .7) * dt, 0, 1.1)
    local tg = KIND.hover.target(p, k, d); local ok = abs(k.v - tg) <= d.band
    k.win = k.win + dt; if ok then k.inb = k.inb + dt end
    if k.win >= .5 then
        local f = k.inb / k.win
        P.mark(p, f >= .8 and 100 or (f >= .5 and 75 or (f >= .25 and 45 or 15)), W * .3, H * .36, "me", f < .25 and (k.v > tg and "끓어 넘쳐요!" or "김이 다 빠졌어요") or nil)
        k.inb = 0; k.win = 0; k.n = k.n + 1
        if k.n >= d.n then P.endStep(p) end
    end
end
function KIND.hover.prog(p, k, d) return "뜸 " .. floor(k.n / d.n * 100 + .5) .. "%" end
function KIND.hover.draw(p, k, d)
    local hold = held(p); local tg = KIND.hover.target(p, k, d); local cx, cy = W * .5, H * .5; local r = k.v * 10
    G.spr(d.obj, cx + rnd(-r, r) * .5, cy - (hold and 0 or k.v * 18) + rnd(-r, r) * .4, d.size * .34, false, rnd(-r, r) * .25)
    if k.go and math.random() < k.v * (hold and .8 or .3) then p.fx[#p.fx + 1] = { x = cx + rnd(-150, 150), y = cy - 30, vx = rnd(-40, 40), vy = rnd(-520, -300) * (hold and 1.3 or .7), t = p.t, c = "#ffffffcc", r = rnd(6, 14) } end
    local bx, by, bh = W * .78, H * .24, 330
    G.gauge(bx + 8, by, 34, bh, { fill = k.v / 1.1, col = abs(k.v - tg) <= d.band and "#ffffff" or "#ffc15a", zones = { { (tg - d.band) / 1.1, (tg + d.band) / 1.1, "#7be06ad9" } }, at = k.v / 1.1 })
    G.text("김", bx + 25, by - 42, 22, "#ffffff", "center"); G.text(tg > .6 and "센 불" or (tg > .4 and "중불" or "뜸"), bx + 25, by + bh + 44, 22, "#ffd84a", "center")
    if p.phase ~= "intro" then G.text(hold and "누르는 중 · 김이 빠져요 ↓" or "떼면 김이 차올라요 ↑ · 꾹 누르면 빠져요 ↓", cx, H * .82, 24, "#ffffff", "center") end
end

-- roast (the marshmallow, 2026-12-15 user: "마시멜로 굽기 미니게임 개선. 지금은 너무 단순해"): d.n marshmallows one after
-- another over the camp fire. Holding anywhere lowers the stick toward the flames (heats fast), letting go lifts it (hardly
-- heats). Only the face toward the fire browns; a quick flick up turns the marshmallow over. Now and then the fire flares
-- up (warned a moment before): a marshmallow left low then chars. Both faces golden (d.lo .. d.hi): tap 꺼내기 for a mark
-- from how golden the two faces are; a face past d.burn catches fire (a low mark, and the next one comes).
KIND.roast = {}
local ROASTC = { { 0, 255, 250, 240 }, { .3, 250, 232, 190 }, { .6, 238, 184, 96 }, { .82, 204, 132, 58 }, { 1, 110, 60, 28 }, { 1.2, 40, 26, 18 } }
function KIND.roast.col(c)
    local a, b = ROASTC[1], ROASTC[#ROASTC]
    for i = 1, #ROASTC - 1 do if c >= ROASTC[i][1] and c <= ROASTC[i + 1][1] then a, b = ROASTC[i], ROASTC[i + 1]; break end end
    if c > ROASTC[#ROASTC][1] then a = b end
    local f = b[1] > a[1] and clamp((c - a[1]) / (b[1] - a[1]), 0, 1) or 0
    return string.format("#%02x%02x%02x", floor(a[2] + (b[2] - a[2]) * f), floor(a[3] + (b[3] - a[3]) * f), floor(a[4] + (b[4] - a[4]) * f))
end
function KIND.roast.next(p, k, d) k.c = { 0, 0 }; k.s = 1; k.h = 0; k.out = nil; k.fire = nil; k.flipT = -9; k.t0 = p.t; k.fl = p.t + rnd(3, 4.5) end
function KIND.roast.start(p, k, d) k.i = 1; k.made = {}; KIND.roast.next(p, k, d) end
function KIND.roast.ready(k, d) return not k.out and k.c[1] >= d.lo and k.c[2] >= d.lo end
-- the flare: warned .8 s before, lasts .9 s
function KIND.roast.flare(p, k) local u = p.t - k.fl; return u >= 0 and u < .9, u >= -.8 and u < 0 end
function KIND.roast.btn() return W * .8, H * .6 end
function KIND.roast.mallowAt(p, k) return W * .46, H * .3 + k.h * H * .26 + sin(p.t * 2.2) * 4 end
function KIND.roast.face(c, d)
    if c > d.burn then return "새까맣게 탔어요" elseif c > d.hi then return "조금 탔어요" elseif c >= d.lo then return "노릇노릇" elseif c >= .3 then return "덜 익었어요" end
    return "하얘요"
end
function KIND.roast.finish(p, k, d, burnt)
    local function q(c) if c >= d.lo and c <= d.hi then return 100 elseif c < d.lo then return 100 - (d.lo - c) * 220 end; return 100 - (c - d.hi) * 300 end
    local sc = burnt and 25 or clamp((q(k.c[1]) + q(k.c[2])) / 2, 20, 100)
    local x, y = KIND.roast.mallowAt(p, k)
    P.mark(p, sc, x, y - 90, "me", burnt and "앗, 불이 붙었어요!" or (sc >= 90 and "황금빛 완벽!" or (min(k.c[1], k.c[2]) < d.lo + .05 and "살짝 덜 구워졌어요" or nil)))
    k.made[#k.made + 1] = { k.c[1], k.c[2], burnt }; k.out = p.t
    if not burnt then P.burst(p, x, y, "#ffe37a", 10, 320) end
end
function KIND.roast.down(p, k, d, s, x, y)
    if not KIND.roast.ready(k, d) then return end
    local bx, by = KIND.roast.btn()
    if hypot(x - bx, y - by) < 80 then s.btn = true; KIND.roast.finish(p, k, d, false) end
end
function KIND.roast.up(p, k, d, s, x, y)
    if s.btn or k.out then return end
    local dy = s.y0 - y
    if dy > 70 and dy > abs(x - s.x0) and p.t - s.t0 < .6 and p.t - k.flipT > .3 then
        k.s = 3 - k.s; k.flipT = p.t; A.sfx("puff", rnd(1, 1.2), .6)
        local mx, my = KIND.roast.mallowAt(p, k); P.pop(p, mx, my - 100, "뒤집기! · " .. KIND.roast.face(k.c[3 - k.s], d))
    end
end
function KIND.roast.tick(p, k, d, dt)
    if k.out then
        if p.t - k.out > 1.1 then
            if k.i >= d.n then P.endStep(p) else k.i = k.i + 1; KIND.roast.next(p, k, d) end
        end
        return
    end
    local hold = false
    for _, s in pairs(p.ptrs) do if not s.btn and p.t - s.t0 > .12 then hold = true end end
    k.h = k.h + ((hold and 1 or 0) - k.h) * min(1, dt * 6)
    local on, warn = KIND.roast.flare(p, k)
    if p.t - k.fl > .9 then k.fl = p.t + rnd(3.2, 5.5) end
    local f = on and 1.45 or (.58 + .1 * sin(p.t * 2.3) + .06 * sin(p.t * 5.1))
    k.c[k.s] = k.c[k.s] + d.rate * f * (.16 + .84 * k.h ^ 1.6) * dt
    k.f = f; k.warn = warn
    if k.c[k.s] > d.burn then k.fire = p.t; A.sfx("whoosh", 1.1, .7); KIND.roast.finish(p, k, d, true); return end
    if p.t - k.t0 > 30 then KIND.roast.finish(p, k, d, false) end   -- (nothing waits forever)
end
function KIND.roast.prog(p, k, d) return min(k.i, d.n) .. " / " .. d.n end
function KIND.roast.draw(p, k, d)
    local t = p.t; local fx, fy = W * .46, H * .86; local f = k.f or .6
    -- the fire (2026-12-16 user: "마시멜로 불도 다시 수정해줘. 기존 미니게임 이미지랑 맞춰줘"): the Meshy fire base (stones
    -- and glowing logs, painted like bg_camp) under a soft glow, then the Meshy flame picture (soft painted tongues in the
    -- bg_camp style) twice: a big one and a smaller mirrored one, each swaying on its own; they grow with the fire and go
    -- tall and red in a flare
    local by = fy - 66; local fs = clamp(.8 + .5 * (f - .5), .75, 1.3); local red = f > 1
    G.spr("glow", fx, by - 50, 330 * fs, nil, nil, .45 + .15 * f, red and "#ff7a4a" or "#ffc070")
    G.spr("roastfire", fx, fy - 40, 230)
    local function tongue(dx, h, flip, a, ph)
        local hh = h * fs * (.9 + .07 * sin(t * 8 + ph) + .04 * sin(t * 19 + ph * 2)); local sw = 1 + .05 * sin(t * 11 + ph)
        G.spr("roastflame", fx + dx + 5 * sin(t * 6 + ph), by - hh / 2, hh, flip, 3 * sin(t * 5 + ph), a, red and "#ff9a7a" or nil, sw)
    end
    tongue(-30, 150, true, .85, 2.1); tongue(32, 135, false, .85, 4.2); tongue(0, 230, false, 1, 0)
    if math.random() < .3 + f * .3 then p.fx[#p.fx + 1] = { x = fx + rnd(-140, 140), y = fy - 60, vx = rnd(-40, 40), vy = rnd(-420, -220), t = t, c = "#ffd27a", r = rnd(3, 6) } end
    -- the stick and the marshmallow (its lower face is the one toward the fire; a short squash after a flip)
    local mx, my = KIND.roast.mallowAt(p, k)
    if k.out and not k.fire then my = my - (t - k.out) * 260 end
    local sq = max(0, 1 - (t - k.flipT) * 5); local mw, mh = 150 * (1 + sq * .12), 150 * (1 - sq * .2)
    -- the Meshy stick (tip on the left, into the marshmallow) from the marshmallow down to the bottom right
    local sx, sy = W * .98, my + 230; local len = hypot(sx - mx, sy - my)
    G.spr("roaststick", (mx + sx) / 2, (my + sy) / 2, 30, true, math.deg(math.atan(sy - my, sx - mx)), 1, nil, len / 300)
    -- the white Meshy marshmallow tinted twice: whole in the upper face's colour, then its lower half (toward the fire)
    local r, cu, cl = R.mallow, hex(KIND.roast.col(k.c[3 - k.s])), hex(KIND.roast.col(k.c[k.s]))
    G.put(r[1], r[2], r[3], r[4], r[5], mx, my, mw, mh, 0, cu[1], cu[2], cu[3], 1)
    G.put(r[1], r[2], r[3], r[4], r[5] * .5, mx, my + mh / 4, mw, mh / 2, 0, cl[1], cl[2], cl[3], 1)
    if k.fire then
        for i = 0, 2 do G.shape("flame", mx - 30 + i * 30, my - 50 - 20 * sin(t * 12 + i), 44, 110, "#ff7a2add") end
    end
    -- the two faces: a gauge each, the golden band in green, the face toward the fire marked
    local gx, gy, gh = W * .08, H * .28, 310
    for j = 1, 2 do
        local x = gx + (j - 1) * 118
        local fire = j == k.s
        -- the strip shows how a marshmallow browns from white to black, the green band where it is golden, the acorn this face
        G.gauge(x + 8, gy, 30, gh, { toast = true, zones = { { d.lo / 1.2, d.hi / 1.2, "#7be06ae6" } }, at = k.c[j] / 1.2 })
        G.text(fire and "불 쪽" or "위쪽", x + 23, gy - 42, 20, fire and "#ffd84a" or "#ffffff", "center")
        G.text(j == 1 and "앞면" or "뒷면", x + 23, gy + gh + 42, 18, "#ffffff", "center")
    end
    -- the marshmallows done so far
    for i = 1, d.n do
        local r = k.made[i]; local x = W * .5 - (d.n - 1) * 34 + (i - 1) * 68
        G.circ(x, H * .14, 30, "#0007")
        if r then G.spr("mallow", x, H * .14, 46, nil, nil, 1, KIND.roast.col(r[3] and 1.2 or (r[1] + r[2]) / 2))
        else G.spr("mallow", x, H * .14, 46, nil, nil, i == k.i and 1 or .3) end
    end
    -- the words: what to do now
    local _, warn = KIND.roast.flare(p, k); local on = KIND.roast.flare(p, k)
    local msg
    if k.out then msg = nil
    elseif on then msg = "불길이 솟았어요! 손을 떼요"
    elseif warn then msg = "불길이 솟아요! 손을 떼요"
    elseif KIND.roast.ready(k, d) then msg = "두 면 모두 노릇노릇! 꺼내기를 톡"
    elseif k.c[k.s] >= d.lo + .06 then msg = "이 면은 다 됐어요 · 위로 튕겨 뒤집어요"
    else msg = held(p) and "지글지글… 불 쪽 면이 익어요" or "꾹 눌러 불 가까이 가져가요" end
    if msg then G.pill(W / 2 - 300, H * .2 - 30, 600, 60, (on or warn) and "#c0392bee" or "#22382cee"); G.text(msg, W / 2, H * .2, 26, (on or warn) and "#ffffff" or "#ffd84a", "center", 590) end
    if KIND.roast.ready(k, d) then
        local bx, by = KIND.roast.btn(); local pu = 1 + .06 * sin(t * 7)
        G.circ(bx, by, 74 * pu, "#5a3a22"); G.circ(bx, by, 68 * pu, "#ffd84a"); G.text("꺼내기", bx, by, 28, "#3a2718", "center")
    end
end

-- stir: the soup boils and spots start to catch on the bottom; scrub the ladle back and forth over each one until it
-- loosens (touching it is not enough)
KIND.stir = {}
function KIND.stir.start(p, k, d) k.sp = {}; k.made = 0; k.res = 0; k.next = p.t + .4; k.lx = W / 2; k.ly = H * .46 end
function KIND.stir.down(p, k, d, s, x, y) k.lx = x; k.ly = y - 36 end
function KIND.stir.move(p, k, d, s, x, y)
    local dist = hypot(x - s.lx, y - s.ly); k.lx = x; k.ly = y - 36
    for _, o in ipairs(k.sp) do
        if not o.dead and hypot(k.lx - o.x, k.ly - o.y) <= 64 then
            o.w = o.w + dist
            if math.random() < .2 then p.fx[#p.fx + 1] = { x = o.x + rnd(-30, 30), y = o.y, vx = rnd(-80, 80), vy = rnd(-260, -120), t = p.t, c = "#fff3d6", r = rnd(3, 6) } end
            if o.w >= d.need then
                local r = (p.t - o.born) / d.life; o.dead = true; k.res = k.res + 1
                P.mark(p, r < .55 and 100 or (r < .8 and 80 or 65), o.x, o.y); P.burst(p, o.x, o.y, "#fff3d6", 5, 220)
            end
        end
    end
end
function KIND.stir.tick(p, k, d, dt)
    local t = p.t
    if k.made < d.n and t >= k.next and #k.sp < 2 then
        local a, r = rnd(0, 6.28), sqrt(math.random())
        k.sp[#k.sp + 1] = { x = W * .5 + cos(a) * r * 240, y = H * .46 + sin(a) * r * 115, born = t, w = 0 }
        k.made = k.made + 1; k.next = t + rnd(.7, 1.1); A.tone(260, .05, "triangle", .05)
    end
    for _, o in ipairs(k.sp) do if not o.dead and t - o.born > d.life then o.dead = true; k.res = k.res + 1; P.mark(p, 0, o.x, o.y, "me", "덜 익었어요") end end
    k.sp = sweepDead(k.sp)
    if k.res >= d.n then P.endStep(p) end
end
function KIND.stir.prog(p, k, d) return "끓이기 " .. floor(k.res / d.n * 100 + .5) .. "%" end
function KIND.stir.draw(p, k, d)
    local t = p.t; local hold = held(p)
    for i = 0, 5 do
        local u = (t * .8 + i * .37) % 1
        local x, y = W * .5 + cos(i * 2.4) * 210 * ((i % 3 + 1) / 3), H * .46 + sin(i * 1.7) * 95 * ((i % 2 + 1) / 2)
        G.alpha = .5 * (1 - u); G.ring(x, y, 6 + u * 20, "#ffffff", true)
    end
    G.alpha = 1
    for _, o in ipairs(k.sp) do
        -- a clam bobs up in the soup (prototype 2026-11-13, in place of the burnt patch) and sinks as it is stirred
        local r = (t - o.born) / d.life; local f = clamp(o.w / d.need, 0, 1); local up = min(1, (t - o.born) * 8)
        G.ell(o.x, o.y + 26, 62 * up, 20 * up, "#fff7dc88"); G.spr("clam", o.x, o.y - 10 * up + f * 16, 118 * up * (1 - .3 * f), false, sin(t * 9 + o.x) * 5)
        G.ring(o.x, o.y, (56 + 3 * sin(t * 12)) * (1 - .5 * clamp(r, 0, 1)) + 14, r > .7 and "#ff6a4a" or "#ffd84a", true)
        G.bar(o.x - 40, o.y + 62, 80, 12, f, "#8fe67c")
    end
    G.spr("p_ladle", k.lx + 58, k.ly - 70 + (hold and sin(t * 14) * 3 or 0), 230)
    if not hold and p.phase ~= "intro" then G.text("떠오른 조개 위에서 국자를 쓱쓱 저어요", W / 2, H * .84, 24, "#ffffff", "center") end
end

-- ---- co-op kinds. "me" plays the left half, the partner ("pal") the right half. In bot mode every finger is mine and
-- the bot plays pal. ----
KIND.flush = {}
function KIND.flush.start(p, k, d)
    k.src = {}; k.ts = {}; k.n = 0; k.res = 0; k.bot = .7
    for i = 1, 3 do
        if d.spots then k.src[i] = { x = d.spots[i][1] * W, y = d.spots[i][2] * H, vx = 0, off = 0, ph = 0 }
        else k.src[i] = { x = rnd(.58, .92) * W, y = (.34 + (i - 1) * .2) * H, vx = ((i - 1) % 2 == 1 and 1 or -1) * rnd(70, 120), off = 0, ph = (i - 1) * 2 } end
    end
end
function KIND.flush.palTap(p, k, d, x, y)
    if k.n >= d.n then return end
    local best, bd = nil, 120
    for _, s in ipairs(k.src) do local dd = hypot(x - s.x, y - s.y); if p.t >= s.off and dd < bd then bd = dd; best = s end end
    P.burst(p, x, y, "#cfeeff", 4, 240)
    if not best then P.mark(p, 20, x, y, "pal", "헛손질"); return end
    best.off = p.t + 1.4; k.n = k.n + 1; P.mark(p, bd < 52 and 100 or 78, x, y, "pal", bd < 52 and "잘 몰았어요" or "몰았어요")
    k.ts[#k.ts + 1] = { sx = best.x, sy = best.y, x = rnd(.1, .42) * W, y = rnd(.36, .76) * H, born = p.t }
end
function KIND.flush.down(p, k, d, s, x, y)
    p.stab = { x = x, y = y, t = p.t }
    if s.who == "pal" then KIND.flush.palTap(p, k, d, x, y); return end
    if x > W / 2 then P.pop(p, x, y, "여긴 동료 자리 · 왼쪽에서 잡아요"); return end
    local best, bd = nil, max(70, d.size * .5)
    for _, o in ipairs(k.ts) do local dd = hypot(x - o.x, y - o.y); if p.t - o.born > .3 and dd < bd then bd = dd; best = o end end
    if not best then P.mark(p, 20, x, y, "me", "헛손질"); return end
    local r = (p.t - best.born - .5) / d.life
    if d.shadow then p.shows[#p.shows + 1] = { n = d.obj, x = best.x, y = best.y, t = p.t, h = d.size, flip = true }; P.burst(p, best.x, best.y, "#cfeeff", 8, 300) end
    best.dead = true; k.ts = sweepDead(k.ts); k.res = k.res + 1; p.hits = p.hits + 1
    P.mark(p, r < .45 and 100 or (r < .8 and 80 or 65), best.x, best.y)
end
function KIND.flush.tick(p, k, d, dt)
    for _, s in ipairs(k.src) do if s.vx ~= 0 then s.x = s.x + s.vx * dt; if s.x < W * .56 or s.x > W * .94 then s.vx = -s.vx end end end
    for _, o in ipairs(k.ts) do if p.t - o.born > .5 + d.life then o.dead = true; k.res = k.res + 1; P.mark(p, 0, o.x, o.y, "me", "놓쳤어요") end end
    k.ts = sweepDead(k.ts)
    if V.mode == "bot" and k.n < d.n and p.t >= k.bot and #k.ts < 2 then
        local live = {}
        for _, s in ipairs(k.src) do if p.t >= s.off then live[#live + 1] = s end end
        if #live > 0 then
            local s = live[math.random(#live)]; local bad = math.random() < .12
            KIND.flush.palTap(p, k, d, s.x + (bad and 170 or gs() * 20), s.y + (bad and -150 or gs() * 20)); k.bot = p.t + rnd(1, 1.6)
        end
    end
    if k.res >= d.n then P.endStep(p) end
end
function KIND.flush.prog(p, k, d) return k.res .. " / " .. d.n end
function KIND.flush.roles(p, k, d) return d.roles end
function KIND.flush.draw(p, k, d)
    local t = p.t
    for _, s in ipairs(k.src) do
        if t >= s.off then
            if d.src == "fish" then G.shade("fish", s.x, s.y + sin(t * 3 + s.ph) * 14, 120, s.vx > 0)
            elseif d.src == "bubble" then
                G.ell(s.x, s.y, 50, 18, "#5b432c99")
                for i = 0, 2 do local a = (t * 1.2 + i / 3) % 1; G.alpha = 1 - a; G.ring(s.x - 16 + i * 16, s.y - 10 - a * 50, 7 + i * 2, "#ffffff", true) end
                G.alpha = 1
            else for i = -1, 1 do G.spr("leaf", s.x + i * 46, s.y + sin(t * 5 + i) * 5, 120, false, i * 24 + sin(t * 7 + i) * 5) end end
        end
    end
    for _, o in ipairs(k.ts) do
        local a = t - o.born
        if a < .5 and d.shadow then local u = a / .5; G.shade(d.obj, o.sx + (o.x - o.sx) * u, o.sy + (o.y - o.sy) * u, d.size * .9, true)
        elseif a < .5 then
            local u = a / .5; local x, y = o.sx + (o.x - o.sx) * u, o.sy + (o.y - o.sy) * u - sin(u * pi) * 170
            G.ell(o.x, o.y + 50, 50 * u, 14 * u, "#0003"); G.spr(d.obj, x, y, d.size * .8, false, u * 360)
        else
            if d.shadow then G.shade(d.obj, o.x + sin(t * 22) * 4, o.y, d.size, true) else G.spr(d.obj, o.x + sin(t * 22) * 4, o.y, d.size) end
            G.ring(o.x, o.y, d.size * (.6 - .25 * clamp((a - .5) / d.life, 0, 1)), "#ffffff", true)
        end
    end
    if d.tool and p.stab and t - p.stab.t < .22 and p.stab.x < W / 2 then G.spr(d.tool, p.stab.x + 30, p.stab.y - 200 + (t - p.stab.t) * 120, 460, false, 8) end
end

KIND.sync = {}
function KIND.sync.round(p, k)
    k.iv = rnd(.45, .75); k.b = p.t + .5 + k.iv * 2; k.me = nil; k.pal = nil; k.res = nil
    k.botT = k.b + gs() * .055 + (math.random() < .08 and .19 or 0)
end
function KIND.sync.start(p, k, d) k.r = 0; k.lift = 0; KIND.sync.round(p, k) end
function KIND.sync.resolve(p, k, d)
    local q, label = 10, "혼자서는 무거워요"
    if k.me ~= nil and k.pal ~= nil then
        local diff = abs(k.me - k.pal); local off = max(abs(k.me - k.b), abs(k.pal - k.b))
        q = diff <= .07 and 100 or (diff <= .15 and 85 or (diff <= .28 and 60 or 30))
        label = q == 100 and "찰떡 호흡!" or (string.format("%.2f", diff) .. "초 어긋났어요")
        if off > .35 then q = min(q, 40); label = "박자를 놓쳤어요" end
    end
    P.mark(p, q, W / 2, H * .34, "team", label); k.lift = k.lift + q / 100; k.res = p.t
end
function KIND.sync.tap(p, k, d, who)
    if k.res ~= nil or k[who] ~= nil then return end
    if p.t < k.b - k.iv * 1.5 then P.pop(p, zoneX(who), H * .6, "셋에 맞춰요"); return end
    k[who] = p.t; A.tone(who == "me" and 520 or 620, .08); P.burst(p, zoneX(who), H * .62, "#ffffff", 4, 200)
    if k.me ~= nil and k.pal ~= nil then KIND.sync.resolve(p, k, d) end
end
function KIND.sync.down(p, k, d, s) KIND.sync.tap(p, k, d, s.who) end
function KIND.sync.tick(p, k, d)
    if V.mode == "bot" and k.pal == nil and k.res == nil and p.t >= k.botT then KIND.sync.tap(p, k, d, "pal") end
    if k.res == nil and p.t > k.b + .6 then KIND.sync.resolve(p, k, d) end
    if k.res ~= nil and p.t > k.res + .7 then k.r = k.r + 1; if k.r >= d.n then P.endStep(p) else KIND.sync.round(p, k) end end
end
function KIND.sync.prog(p, k, d) return k.r .. " / " .. d.n end
function KIND.sync.roles(p, k, d) return d.roles end
function KIND.sync.draw(p, k, d)
    local t = p.t; local up = k.lift / d.n * 150; local bump = k.res ~= nil and max(0, 1 - (t - k.res) * 3) * 30 or 0
    G.spr(d.obj, W / 2, H * .56 - up - bump, d.size)
    if d.obj == "carrot" then G.spr("dirt", W / 2, H * .56 + 110, 120) end
    for i, w in ipairs({ "하나", "둘", "셋!" }) do
        local bt = k.b - (3 - i) * k.iv; local on = t >= bt; local x = W / 2 + (i - 2) * 150
        G.circ(x, 170, on and 44 + max(0, 1 - (t - bt) * 5) * 14 or 36, on and (i == 3 and "#ffd84a" or "#fff3d6") or "#0006")
        if p.phase ~= "intro" then G.text(w, x, 172, 26, on and "#3a2718" or "#ffffffaa", "center") end
    end
    for _, who in ipairs({ "me", "pal" }) do
        local x = zoneX(who); local on = k[who] ~= nil
        G.circ(x, H * .62, on and 64 or 56 + 4 * sin(t * 6), on and "#7be06a" or "#ffffff55"); if p.phase ~= "intro" then G.text(on and "영차!" or "톡", x, H * .62, 28, "#3a2718", "center") end
    end
end

KIND.alt = {}
function KIND.alt.start(p, k, d) k.turn = "me"; k.c = 0; k.ready = 0; k.jam = 0; k.pos = 0; k.tgt = 0; k.first = true; k.bot = nil; k.hit = -9 end
function KIND.alt.stroke(p, k, d, who)
    if p.t < k.jam then return end
    local x = zoneX(who)
    if k.turn ~= who then k.jam = p.t + .5; P.mark(p, 0, x, H * .45, who, "걸렸어요! 차례를 기다려요"); return end
    local gap = p.t - k.ready; local q = gap < 0 and 60 or (gap <= .3 and 100 or (gap <= .6 and 80 or (gap <= 1.1 and 55 or 35)))
    if k.first then A.tone(440, .07) else P.mark(p, q, x, H * .42, who, q <= 35 and "늦었어요" or (gap < 0 and "성급해요" or nil)) end
    k.first = false; k.c = k.c + 1; k.turn = who == "me" and "pal" or "me"; k.ready = p.t + rnd(.12, .5); k.tgt = who == "me" and -1 or 1; k.hit = p.t; k.bot = nil
    if d.tool ~= "knife" then chips(p, W / 2, H * .5, 2, 300, -420, -160, .5, .9) end   -- (wood chips: not off a fish)
    if k.c >= d.n then P.endStep(p) end
end
function KIND.alt.move(p, k, d, s, x, y)
    if s.used then return end
    local dx, dy = x - s.x0, y - s.y0; local ok
    if d.dir == "down" then ok = dy > 110 and dy > abs(dx) else ok = ((s.who == "me" and dx < -110) or (s.who ~= "me" and dx > 110)) and abs(dx) > abs(dy) end
    if ok then s.used = true; KIND.alt.stroke(p, k, d, s.who) end
end
function KIND.alt.tick(p, k, d, dt)
    k.pos = k.pos + (k.tgt - k.pos) * min(1, dt * 14)
    if V.mode == "bot" and k.turn == "pal" and p.phase == "play" then
        if k.bot == nil then k.bot = k.ready + (math.random() < .14 and rnd(.7, 1) or rnd(.14, .42)) end
        if p.t >= k.bot then KIND.alt.stroke(p, k, d, "pal") end
    end
end
function KIND.alt.prog(p, k, d) return k.c .. " / " .. d.n end
function KIND.alt.roles(p, k, d) return d.roles end
function KIND.alt.draw(p, k, d)
    local t = p.t; local cx, cy = W / 2, H * .52; local kick = max(0, 1 - (t - k.hit) * 6)
    if d.tool == "knife" then
        -- the fish on the board: a cut for every stroke, from the head to the tail; the knife of whoever cut last comes down
        G.spr(d.obj, cx, cy, d.size)
        for i = 1, k.c do local x = W * (.38 + .24 * (i - .5) / d.n); G.line(x + 8, H * .41, x - 8, H * .63, "#fff3d6", 5) end
        G.spr("knife", cx - 250, cy - 150 + (k.tgt == -1 and kick * 70 or 0), 240, true, k.tgt == -1 and kick * 20 or 0)
        G.spr("knife", cx + 250, cy - 150 + (k.tgt == 1 and kick * 70 or 0), 240, false, k.tgt == 1 and -kick * 20 or 0)
    elseif d.dir == "down" then
        G.spr(d.obj, cx, cy, d.size); local n = k.c / d.n
        if n > 0 then G.shape("tri", cx - 80 + 40 * n, cy + 15 * n + 4, 80 * n, 30 * n + 8, "#3a2414"); G.shape("tri", cx + 80 - 40 * n, cy + 15 * n + 4, 80 * n, 30 * n + 8, "#3a2414", 90) end
        G.spr("axe", cx - 210, cy - 60, 230, false, k.tgt == -1 and 70 - kick * 40 or 20); G.spr("axe", cx + 210, cy - 60, 230, true, k.tgt == 1 and -70 + kick * 40 or -20)
    elseif d.tool == "saw" then G.spr(d.obj, cx, cy, 190); G.spr("saw", cx + k.pos * 130 + 30, cy - 70, 210); G.rect(cx - 3, cy - 95, 6, k.c / d.n * 190, "#3a2414")
    else G.spr(d.obj, cx + k.pos * 26, cy, d.size, false, k.pos * 28) end
    local jam = t < k.jam
    for _, who in ipairs({ "me", "pal" }) do
        local x = zoneX(who); local mine = k.turn == who and not jam and t >= k.ready -- lights up when the saw is ready: the wait differs every stroke
        G.circ(x, H * .74, mine and 58 + 5 * sin(t * 10) or 46, mine and "#ffd84a" or "#0005")
        G.arrow(d.dir == "down" and 3 or (who == "me" and 0 or 1), x, H * .74, mine and 56 or 40, mine and "#3a2718" or "#ffffff88")
    end
    if jam then G.text("톱이 걸렸어요", cx, H * .3, 30, "#ff8a78", "center") end
end

KIND.toss = {}
function KIND.toss.start(p, k, d) k.round = 0; k.i = 0; k.fly = nil; k.next = .5; k.pan = { me = W * .25, pal = W * .75 }; k.banner = -9; k.idle = W * .75 end
function KIND.toss.thrower(k) return k.round > 0 and "me" or "pal" end
function KIND.toss.home(who) return who == "me" and W * .2 or W * .8, H * .52 end
function KIND.toss.range(who) if who == "me" then return 90, W / 2 - 80 end; return W / 2 + 80, W - 90 end
function KIND.toss.launch(p, k, lx)
    local th = KIND.toss.thrower(k); local hx, hy = KIND.toss.home(th); local c = th == "me" and "pal" or "me"; local r1, r2 = KIND.toss.range(c)
    local bad = nil
    if lx < r1 then bad = c == "pal" and "short" or "long" elseif lx > r2 then bad = c == "pal" and "long" or "short" end
    k.fly = { sx = hx, sy = hy, lx = lx, t0 = p.t, bad = bad, err = gs() * 22 }; A.tone(380, .12, "triangle")
end
function KIND.toss.aim(k, s, x)
    local th = KIND.toss.thrower(k); local sg1 = th == "me" and 1 or -1; local hx = KIND.toss.home(th)
    return (x - s.x0) * sg1, hx + (x - s.x0) * 2.4
end
function KIND.toss.down(p, k, d, s, x)
    s.role = s.who == KIND.toss.thrower(k) and "throw" or "catch"
    if V.mode == "bot" then s.role = k.round > 0 and "throw" or "catch" end
    if s.role == "catch" then KIND.toss.move(p, k, d, s, x) end
end
function KIND.toss.move(p, k, d, s, x)
    if s.role == "catch" then local who = V.mode == "bot" and "me" or s.who; local r1, r2 = KIND.toss.range(who); k.pan[who] = clamp(x, r1, r2) end
end
function KIND.toss.up(p, k, d, s, x, y)
    if s.role ~= "throw" or k.fly or p.t < k.next then return end
    local pull, lx = KIND.toss.aim(k, s, x)
    if pull < 50 then P.pop(p, x, y, "동료 쪽으로 길게 튕겨요"); return end
    KIND.toss.launch(p, k, lx)
end
function KIND.toss.tick(p, k, d, dt)
    local th = KIND.toss.thrower(k); local c = th == "me" and "pal" or "me"
    if V.mode == "bot" then
        if th == "pal" and not k.fly and p.t >= k.next + .2 and p.t - k.banner > 1 then KIND.toss.launch(p, k, rnd(120, W / 2 - 100)) end
        if c == "pal" then
            local tgt = (k.fly and not k.fly.bad) and k.fly.lx + k.fly.err or k.idle
            k.pan.pal = k.pan.pal + clamp(tgt - k.pan.pal, -430 * dt, 430 * dt)
        end
    end
    if k.fly and p.t - k.fly.t0 >= .8 then
        local f = k.fly; local dx = abs(f.lx - k.pan[c]); local q = f.bad and 0 or (dx <= 48 and 100 or (dx <= 105 and 75 or 0)); k.fly = nil
        local label
        if f.bad then label = f.bad == "short" and "너무 약했어요" or "너무 셌어요" elseif q > 0 then label = q == 100 and "쏙!" or nil else label = "떨어뜨렸어요" end
        P.mark(p, q, clamp(f.lx, 140, W - 140), H * .68, c, label)
        k.i = k.i + 1; k.next = p.t + .25; k.idle = rnd(W / 2 + 140, W - 150)
        if k.i >= d.n then
            if k.round == 0 then k.round = 1; k.i = 0; k.banner = p.t; k.next = p.t + .8; for _, s in pairs(p.ptrs) do s.role = nil end
            else P.endStep(p) end
        end
    end
end
function KIND.toss.prog(p, k, d) return (k.round * d.n + k.i) .. " / " .. d.n * 2 end
function KIND.toss.roles(p, k) if k.round > 0 then return { "던지기", "받기" } end; return { "받기", "던지기" } end
function KIND.toss.draw(p, k, d)
    local t = p.t; local th = KIND.toss.thrower(k); local c = th == "me" and "pal" or "me"; local hx, hy = KIND.toss.home(th); local py = H * .7
    -- With a friend each screen shows only its own half of the guessing (2026-12-01, user: "던지기 시 UI를 통해 상대의
    -- 위치가 동기화돼. 다 보이면 재미가 없기 때문에 그러한 내용은 제거해줘"): the thrower does not see where the friend's
    -- pan waits until the throw is in the air, and the catcher does not see the friend's aim before it flies.
    local blind = NET.panel ~= nil and c ~= A.myRole() and not k.fly
    if blind then G.outlined("?", zoneX(c), py, 64, "#ffffffaa")
    elseif d.catcher == "skewer" then G.spr("skewer", k.pan[c], py, 40) else G.spr("pan", k.pan[c], py, 150) end
    if not k.fly and t >= k.next then
        G.spr(d.obj, hx, hy + sin(t * 6) * 4, d.size)
        local s
        for _, q in pairs(p.ptrs) do if q.role == "throw" and not q.remote then s = q end end
        if s then
            local pull, lx = KIND.toss.aim(k, s, s.x)
            if pull > 20 then
                for i = 1, 12 do local u = i / 12; G.circ(hx + (lx - hx) * u, hy + (py - hy) * u - sin(u * pi) * 260, 5, "#ffffff") end
                G.ringE(lx, py + 10, 56, 18, "#ffd84a")
            end
        elseif th == "me" or V.mode == "two" then G.text(th == "me" and "→ 튕기기" or "튕기기 ←", hx, hy - 90, 24, "#ffffff", "center") end
    end
    if k.fly then
        local f = k.fly; local u = (t - f.t0) / .8; local x, y = f.sx + (f.lx - f.sx) * u, f.sy + (py - f.sy) * u - sin(u * pi) * 260
        G.ringE(f.lx, py + 10, 56 * (1.6 - .6 * u), 18 * (1.6 - .6 * u), "#ffd84a"); G.spr(d.obj, x, y, d.size, false, u * 540)
    end
    if t - k.banner < 1.2 and k.round > 0 then G.pill(W / 2 - 250, H * .3 - 34, 500, 68, "#22382cee"); G.text((NET.panel and A.onRight()) and "역할 교대! 이번엔 내가 받아요" or "역할 교대! 이번엔 내가 던져요", W / 2, H * .3, 28, "#ffd84a", "center") end
end

KIND.fire = {}
function KIND.fire.start(p, k, d) k.round = 0; k.f = .6; k.h = 0; k.inb = 0; k.tot = 0; k.flip = -9; k.botFan = 0; k.lazy = 0; k.botFlip = nil; k.puff = -9 end
function KIND.fire.flipper(k) return k.round > 0 and "pal" or "me" end
-- the fan is a short gust of wind ("fan" is not a step's sound: it plays only here), the old beep if the Scene has no source for it
function KIND.fire.fan(p, k) k.f = min(1.25, k.f + .13); k.puff = p.t; if A.source("CR_Mini_fan") then A.sfx("fan", rnd(.9, 1.12), .8) else A.tone(190, .06, "triangle", .05) end end
function KIND.fire.doFlip(p, k, d, auto, x, y)
    if p.t - k.flip < .6 then return end
    if not auto and k.h < .4 then P.pop(p, x, y, "아직!"); return end
    local fl = KIND.fire.flipper(k); local fa = fl == "me" and "pal" or "me"
    local q, label = heat(k.h); local ok = k.f >= .55 and k.f <= .8; local fr = k.inb / max(.3, k.tot)
    P.mark(p, q * (ok and 1 or .75), W / 2, H * .3, fl, ok and label or (k.f < .55 and "불이 약했어요" or "불이 셌어요"))
    P.mark(p, 20 + 80 * fr, zoneX(fa), H * .5, fa, "불 조절 " .. floor(fr * 100 + .5) .. "%")
    k.flip = p.t; k.round = k.round + 1
    if k.round >= 2 then P.endStep(p) else k.h = 0; k.inb = 0; k.tot = 0; k.botFlip = nil end
end
function KIND.fire.down(p, k, d, s, x, y)
    local who = V.mode == "bot" and "me" or s.who
    if who == KIND.fire.flipper(k) then KIND.fire.doFlip(p, k, d, false, x, y) else KIND.fire.fan(p, k) end
end
function KIND.fire.tick(p, k, d, dt)
    if p.t - k.flip < .9 then return end
    local fl = KIND.fire.flipper(k); k.f = max(0, k.f - .38 * dt); local ok = k.f >= .55 and k.f <= .8
    k.h = k.h + dt / d.dur * (k.f < .55 and .3 + k.f or (ok and 1 or 1.7)); k.tot = k.tot + dt; if ok then k.inb = k.inb + dt end
    if V.mode == "bot" then
        if fl == "me" then
            if p.t >= k.lazy then
                if math.random() < dt * .3 then k.lazy = p.t + rnd(.6, 1.1)
                elseif k.f < .68 and p.t >= k.botFan then KIND.fire.fan(p, k); k.botFan = p.t + rnd(.12, .3) end
            end
        else
            if k.botFlip == nil then k.botFlip = .78 + gs() * .05 end
            if k.h >= k.botFlip then KIND.fire.doFlip(p, k, d, true); return end
        end
    end
    if k.h >= 1.1 then KIND.fire.doFlip(p, k, d, true) end
end
function KIND.fire.prog(p, k) return k.round .. " / 2" end
function KIND.fire.roles(p, k) if k.round > 0 then return { "부채질", "뒤집기" } end; return { "뒤집기", "부채질" } end
function KIND.fire.draw(p, k, d)
    local t = p.t; local cx, cy = W / 2, H * .48; local fa = KIND.fire.flipper(k) == "me" and "pal" or "me"
    for i = 0, 6 do
        local fh = (40 + 150 * k.f) * (.7 + .3 * sin(t * 9 + i * 1.7)); local x = cx - 180 + i * 60
        G.shape("flame", x, cy + 150 - fh * .5, 56, fh, k.f > .85 and "#ff5a2acc" or "#ffa53acc")
    end
    food(d, k.h, t - k.flip); heatBar(k.h)
    local bx, by, bh = fa == "me" and 70 or W - 106, H * .24, 300
    G.gauge(bx + 3, by, 30, bh, { fill = k.f / 1.25, col = k.f > .8 and "#ff7a58" or "#ffb347", zones = { { .55 / 1.25, .8 / 1.25, "#7be06ad9" }, { .84 / 1.25, 1, "#ff8a78aa" } }, at = k.f / 1.25 })
    G.text("불", bx + 18, by - 40, 22, "#ffffff", "center")
    if t - k.puff < .25 then G.circ(zoneX(fa) + (fa == "me" and 1 or -1) * (t - k.puff) * 500, cy + 90, 30 + (t - k.puff) * 120, "#ffffff77") end
    if k.round > 0 and t - k.flip < 1.1 then G.pill(W / 2 - 250, H * .3 - 34, 500, 68, "#22382cee"); G.text((NET.panel and A.onRight()) and "역할 교대! 이번엔 내가 뒤집어요" or "역할 교대! 이번엔 내가 부채질", W / 2, H * .3, 28, "#ffd84a", "center") end
end

-- charge (wood, 2026-11-15): hold to raise the axe, let go inside the green band. The band sits somewhere new for every
-- chop and the axe rises quicker each time; held too long, the axe slips. Solo: three chops fell the tree. Co-op
-- (d.duo): the two take turns from either side, four chops; in bot mode the partner chops by itself.
KIND.charge = {}
function KIND.charge.next(p, k, d) k.c = 0; k.hold = nil; k.z = rnd(.55, .88); k.dur = d.dur * (.9 ^ k.i); k.botAt = nil end
function KIND.charge.start(p, k, d) k.i = 0; k.hit = -9; k.hitBy = "me"; k.fall = nil; k.turn = "me"; KIND.charge.next(p, k, d) end
function KIND.charge.swing(p, k, d, who)
    local slip = k.c > 1.12; local e = abs(k.c - k.z)
    local q = slip and 15 or (e <= d.zone * .3 and 100 or (e <= d.zone * .65 and 85 or (e <= d.zone and 65 or (e <= d.zone * 1.9 and 40 or 20))))
    local label = nil
    if slip then label = "도끼가 미끄러졌어요" elseif q == 100 then label = "쩍!" elseif q < 65 then label = k.c < k.z and "약해요" or "너무 셨어요" end
    P.mark(p, q, W / 2, H * .3, d.duo and who or "me", label)
    chips(p, W / 2, H * .56, 5, 380, -520, -200, .6, 1.1)
    k.hit = p.t; k.hitBy = who; k.i = k.i + 1
    if k.i >= d.n then
        k.fall = p.t; k.hold = nil; p.shake = 16; A.tone(110, .4, "sawtooth", .09); P.burst(p, W / 2, H * .3, "#7bc86c", 10, 360)
    else
        k.turn = d.duo and (who == "me" and "pal" or "me") or "me"; KIND.charge.next(p, k, d)
    end
end
function KIND.charge.down(p, k, d, s, x, y)
    if k.fall ~= nil or k.hold or p.t - k.hit < .3 then return end
    local who = (d.duo and V.mode == "two") and s.who or "me"
    if d.duo and who ~= k.turn then P.pop(p, x, y, "동료 차례예요"); return end
    k.hold = who; k.c = 0; s.ch = true
end
function KIND.charge.up(p, k, d, s, x, y)
    if not s.ch or not k.hold or k.fall ~= nil then return end
    if k.c < .25 then P.pop(p, x, y, "더 높이 들어요"); k.c = 0; k.hold = nil; return end
    KIND.charge.swing(p, k, d, k.hold)
end
function KIND.charge.tick(p, k, d, dt)
    if k.fall ~= nil then if p.t - k.fall > .95 then P.endStep(p) end; return end
    if d.duo and V.mode == "bot" and k.turn == "pal" and not k.hold and p.t - k.hit > .5 then
        k.hold = "pal"; k.c = 0
        k.botAt = k.z + (math.random() < .12 and rnd(.13, .22) * (math.random() < .5 and -1 or 1) or gs() * .035)
    end
    if not k.hold then return end
    k.c = k.c + dt / k.dur
    if k.hold == "pal" and k.botAt ~= nil and k.c >= k.botAt then KIND.charge.swing(p, k, d, "pal"); return end
    if k.c >= 1.2 then KIND.charge.swing(p, k, d, k.hold) end
end
function KIND.charge.prog(p, k, d) return k.i .. " / " .. d.n end
function KIND.charge.draw(p, k, d)
    local t = p.t; local cx, cy = W / 2, H * .54; local n = k.i / d.n; local kick = max(0, 1 - (t - k.hit) * 5)
    local fall = k.fall ~= nil and min(1, (t - k.fall) / .75) or 0
    -- the trunk shudders on a hit, then tips over to the left from its foot (150 below its middle)
    local a = fall * fall * 1.4
    G.spr(d.obj, cx - 150 * sin(a) + (fall == 0 and kick * rnd(-5, 5) or 0), cy + 150 - 150 * cos(a), d.size, false, -a * 180 / pi)
    if fall == 0 and n > 0 then
        if d.duo then
            G.shape("tri", cx - 80 + 40 * n, cy + 15 * n + 4, 80 * n, 30 * n + 8, "#3a2414"); G.shape("tri", cx + 80 - 40 * n, cy + 15 * n + 4, 80 * n, 30 * n + 8, "#3a2414", 90)
        else G.shape("tri", cx + 80 - 75 * n, cy + 15 * n + 4, 150 * n, 30 * n + 8, "#3a2414", 90) end
    end
    for _, who in ipairs(d.duo and { "me", "pal" } or { "me" }) do
        local left = d.duo and who == "me"; local sg = left and -1 or 1; local held = k.hold == who
        local rot = 20 - (held and min(1.2, k.c) * 75 or 0) + (k.hitBy == who and kick * 50 or 0)
        G.spr("axe", cx + sg * 215, cy - 56, 230, not left, left and rot or -rot)
        local mine = not d.duo or k.turn == who; local on = mine and fall == 0
        local bx, by, bh = left and 70 or W - 106, H * .24, 320
        G.alpha = on and 1 or .35
        local c = held and k.c or 0; local zones = { { 1.07 / 1.2, 1, "#ff7a68cc" } }
        if mine then zones[2] = { (k.z - d.zone) / 1.2, (k.z + d.zone) / 1.2, "#7be06ad9" }; zones[3] = { (k.z - d.zone * .3) / 1.2 + .015, (k.z + d.zone * .3) / 1.2 - .015, "#ffe25a" } end
        G.gauge(bx + 3, by, 30, bh, { fill = c / 1.2, col = c > 1.05 and "#ff7a58" or "#ffb347", zones = zones, at = c / 1.2 }); G.alpha = 1
        G.text("힘", bx + 18, by - 42, 22, "#ffffff", "center")
        if d.duo then
            local x = zoneX(who)
            G.circ(x, H * .8, on and 54 + 4 * sin(t * 9) or 44, on and "#ffd84a" or "#0005")
            G.text(held and "떼요!" or "꾹", x, H * .8, on and 34 or 26, on and "#3a2718" or "#ffffff88", "center")
        end
    end
    if fall > 0 then G.outlined("쿵!", cx, H * .3, 70, "#ffd84a")
    elseif not d.duo then G.text(k.hold and "초록에서 손을 떼요!" or "꾹 눌러 도끼를 들어요", cx, H - 62, 24, "#ffffff", "center") end
end
KIND.coCharge = { roles = function(p, k, d) return d.roles end }
for name, f in pairs(KIND.charge) do KIND.coCharge[name] = f end

-- fw: the ending's fireworks (2026-11-27 user: "마시멜로 미니게임 말고 불꽃 폭죽 날리는 것으로", plan
-- output/art/ending/fireworks_ending_plan.md). One panel in four parts: light the three fuses (tap each while its spark
-- glows), launch (hold to fill the power, let go in the green: the higher, the bigger), burst (tap as the rocket meets
-- the ring at its top), the star (trace the big star in the sky); then a volley of the camp's own fireworks from its
-- record (first rocket in the favourite dish's colour, the lighthouse's beam, the stage's notes, one more for the big
-- campfire, one shell for every ten dishes served) and the review's title in the sky. Nothing fails: marks only make it bigger.
KIND.fw = {}
local FW_COL = { fish = "#ff9a3c", soup = "#7fd6ff", carrot = "#9be86a", skewer = "#ffd27a", rice = "#fff6e0" }
local FW_PAL = { "#ff6b8a", "#ffd84a", "#7fd6ff", "#b98cff", "#9be86a", "#ff9a3c" }
local function fwRecord()
    local rv = S and S.ui and S.ui.review; local f = rv and rv.facts or {}
    local has = {}; for _, q in ipairs((S and S.placed) or {}) do has[q.type] = true end
    local first
    if f.fav then for id, r in pairs(C.recipes or {}) do if r.name == f.fav then first = FW_COL[id] end end end
    return { first = first, light = has.lighthouse, stage = has.stage, big = has.bigfire, volley = clamp(floor((f.served or 30) / 10), 3, 8), title = rv and rv.title }
end
local function fwGlow(f, t) return (t + f.off) % 1.3 < .5 end   -- a fuse's spark glows for .5 s every 1.3 s
-- a burst of n sparks at (x, y), about sp * .62 pixels wide, in a shape (2026-12-15 user: "마지막 엔딩 불꽃 놀이 미니게임을
-- 퀄리티 있게 바꿔줘"): kind nil / "peony" (a ball with a pale heart), "ring", "willow" (long, falling), "heart", "star".
-- A spark is { where it began, how far it goes (dx, dy), t0, life, colour, size, g: how it falls }: KIND.fw.draw lays
-- it out from its age. The newest burst lights the sky and the bank (k.flash) and makes the guests hop (k.jump).
local function fwBurst(k, x, y, c, n, sp, t, kind)
    local R0 = sp * .62
    local function add(dx, dy, col, life, g, r)
        if #k.parts > 420 then table.remove(k.parts, 1) end
        k.parts[#k.parts + 1] = { x = x, y = y, dx = dx * R0, dy = dy * R0, t0 = t, life = life or rnd(1.2, 1.7), c = col or c, r = r or rnd(4.5, 7), g = g or 46 }
    end
    if kind == "ring" then for j = 1, n do local a = j / n * pi * 2; add(cos(a), sin(a) * .45) end
    elseif kind == "willow" then for j = 1, n do local a = j / n * pi * 2 + rnd(-.1, .1); local v = rnd(.55, 1); add(cos(a) * v, sin(a) * v, c, rnd(2, 2.6), 150, rnd(3.5, 5)) end
    elseif kind == "heart" then
        for j = 1, n do local a = j / n * pi * 2; local s = sin(a); add(16 * s * s * s / 17, -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 17, c, 1.9, 20) end
    elseif kind == "star" then
        for j = 0, n - 1 do
            local seg, f = floor(j * 10 / n), (j * 10 / n) % 1
            local a1, a2 = -pi / 2 + seg * pi / 5, -pi / 2 + (seg + 1) * pi / 5; local r1, r2 = seg % 2 == 0 and 1 or .42, seg % 2 == 0 and .42 or 1
            add(cos(a1) * r1 + (cos(a2) * r2 - cos(a1) * r1) * f, sin(a1) * r1 + (sin(a2) * r2 - sin(a1) * r1) * f, c, 1.9, 20)
        end
    else
        local m = floor(n * .45)
        for j = 1, n do local a = j / n * pi * 2 + rnd(-.08, .08); local v = rnd(.8, 1.05); add(cos(a) * v, sin(a) * v) end
        for j = 1, m do local a = j / m * pi * 2; add(cos(a) * .5, sin(a) * .5, "#fff6e0", rnd(.9, 1.2)) end
    end
    k.jump = t; k.flash = { t = t, x = x, y = y, c = c, r = R0 }
    A.sfx(kind == "willow" and "crack" or "thud", rnd(.55, .8), 1)
end
function KIND.fw.start(p, k, d)
    k.rec = fwRecord(); k.ph = "light"; k.fuses = {}
    for i, x in ipairs({ .3, .5, .7 }) do k.fuses[i] = { x = x * W, y = H * .8, lit = false, off = i * .41 } end
    k.i = 0; k.parts = {}; k.rk = nil; k.c = 0; k.hold = false; k.z = rnd(.62, .85); k.jump = -9; k.star = nil; k.vol = nil; k.endAt = nil; k.wait = 0
end
function KIND.fw.launch(p, k, d)
    local e = abs(k.c - k.z)
    local q = k.c > 1.12 and 45 or (e <= d.zone * .3 and 100 or (e <= d.zone * .65 and 85 or (e <= d.zone and 65 or 45)))
    P.mark(p, q, W * .5, H * .66, "me", q >= 85 and "슝!" or (k.c < k.z and "살짝" or nil))
    k.i = k.i + 1
    local c = (k.i == 1 and k.rec.first) or FW_PAL[(k.i * 2) % #FW_PAL + 1]
    k.rk = { x = W * (.3 + .2 * ((k.i - 1) % 3)) + rnd(-30, 30), y0 = H * .78, ap = H * (.56 - .34 * min(1, k.c)), t0 = p.t, dur = .9, q = q, c = c, done = false }
    k.ph = "burst"; k.hold = false; k.c = 0; A.sfx("whoosh", 1.2, .8)
end
function KIND.fw.pop(p, k, d, q)
    local r = k.rk; r.done = true
    local size = (.6 + .4 * r.q / 100) * (.7 + .3 * q / 100)
    -- (each of the three rockets opens in its own shape; a good one gets a white ring round it)
    fwBurst(k, r.x, r.ap, r.c, 34, 260 * size, p.t, ({ "peony", "ring", "willow" })[(k.i - 1) % 3 + 1])
    if q >= 85 then fwBurst(k, r.x, r.ap, "#ffffff", 22, 150 * size, p.t, "ring") end
    P.mark(p, q, r.x, r.ap, "me", q >= 90 and "완벽!" or (q >= 65 and "펑!" or "펑"))
    k.wait = p.t + .9
end
function KIND.fw.layStar(p, k)
    local cx, cy, R1, R2 = W / 2, H * .36, 170, 70; local pts = {}
    for j = 0, 10 do local a = -pi / 2 + j * pi / 5; local r = j % 2 == 0 and R1 or R2; pts[#pts + 1] = { x = cx + cos(a) * r, y = cy + sin(a) * r } end
    k.star = { pts = pts, i = 1, t0 = p.t }
end
function KIND.fw.starDone(p, k, q)
    local st = k.star; k.ph = "finale"
    fwBurst(k, W / 2, H * .36, "#ffd84a", 60, 300, p.t, "star"); fwBurst(k, W / 2, H * .36, "#fff6e0", 24, 130, p.t, "ring")
    P.mark(p, q, W / 2, H * .36, "me", "별이 떴어요!")
    local extra = (k.rec.light and 1 or 0) + (k.rec.stage and 1 or 0) + (k.rec.big and 1 or 0)
    k.vol = { n = 0, total = k.rec.volley + extra, next = p.t + .8 }
end
function KIND.fw.trace(p, k, x, y)
    local st = k.star; local pt = st and st.pts[st.i]; if not pt then return end
    if hypot(x - pt.x, y - pt.y) < 62 then
        st.i = st.i + 1; k.parts[#k.parts + 1] = { x = pt.x, y = pt.y, vx = 0, vy = 0, t0 = p.t, life = 9, c = "#ffd84a", r = 9, still = true }
        A.tone(500 + st.i * 40, .06)
        if st.i > #st.pts then local el = p.t - st.t0; KIND.fw.starDone(p, k, el < 4 and 100 or (el < 6 and 85 or 65)) end
    end
end
function KIND.fw.down(p, k, d, s, x, y)
    local t = p.t
    if k.ph == "light" then
        for _, f in ipairs(k.fuses) do
            if not f.lit and hypot(x - f.x, y - (f.y - 40)) < 95 then
                local on = fwGlow(f, t); f.lit = true; f.litAt = t
                A.sfx("sizzle", on and 1.3 or 1, .6)
                P.mark(p, on and 100 or 60, f.x, f.y - 90, "me", on and "치익!" or "치익"); return
            end
        end
    elseif k.ph == "launch" and t >= k.wait then k.hold = true; k.c = 0; s.ch = true
    elseif k.ph == "burst" and k.rk and not k.rk.done then
        local e = abs((t - k.rk.t0) / k.rk.dur - 1)
        KIND.fw.pop(p, k, d, e < .08 and 100 or (e < .18 and 85 or (e < .32 and 65 or 45)))
    elseif k.ph == "star" then KIND.fw.trace(p, k, x, y) end
end
function KIND.fw.move(p, k, d, s, x, y) if k.ph == "star" then KIND.fw.trace(p, k, x, y) end end
function KIND.fw.up(p, k, d, s, x, y)
    if k.ph == "launch" and k.hold then
        if k.c < .2 then k.hold = false; P.pop(p, x, y, "더 길게 눌러요"); return end
        KIND.fw.launch(p, k, d)
    end
end
function KIND.fw.tick(p, k, d, dt)
    local t = p.t
    for j = #k.parts, 1, -1 do local q = k.parts[j]; if t - q.t0 > q.life then table.remove(k.parts, j) end end
    if k.ph == "light" then
        local all = true; for _, f in ipairs(k.fuses) do if not f.lit then all = false end end
        if all then k.ph = "launch"; k.wait = t + .6 end
    elseif k.ph == "launch" then
        if k.hold then k.c = k.c + dt / d.dur; if k.c >= 1.2 then KIND.fw.launch(p, k, d) end end
    elseif k.ph == "burst" then
        local r = k.rk
        if not r.done and t - r.t0 > r.dur * 1.4 then KIND.fw.pop(p, k, d, 45) end
        if r.done and t >= k.wait then
            k.rk = nil
            if k.i >= d.n then k.ph = "star"; KIND.fw.layStar(p, k) else k.ph = "launch"; k.z = rnd(.62, .85) end
        end
    elseif k.ph == "star" then
        if t - k.star.t0 > 9 then KIND.fw.starDone(p, k, 50) end
    elseif k.ph == "finale" then
        local v = k.vol
        -- the volley: every shell rises from the bank first (k.sh) and opens in a shape of its own; the last one is a
        -- great gold star with a heart in it (greater still with the big campfire)
        k.sh = k.sh or {}
        while v.n < v.total and t >= v.next do
            v.n = v.n + 1; v.next = t + .42
            local big = v.n == v.total
            k.sh[#k.sh + 1] = { x = big and W / 2 or W * rnd(.14, .86), ap = big and H * .27 or H * rnd(.14, .4), c = big and "#ffd84a" or FW_PAL[v.n % #FW_PAL + 1], t0 = t, dur = .7,
                n = big and 60 or 30, sp = big and (k.rec.big and 390 or 330) or rnd(200, 270), kind = big and "star" or ({ "peony", "ring", "willow", "peony", "heart" })[v.n % 5 + 1] }
            A.sfx("whoosh", rnd(1.1, 1.5), .35)
        end
        for j = #k.sh, 1, -1 do
            local s = k.sh[j]
            if t - s.t0 >= s.dur then
                table.remove(k.sh, j); fwBurst(k, s.x, s.ap, s.c, s.n, s.sp, t, s.kind)
                if s.kind == "star" then fwBurst(k, s.x, s.ap, "#ff8fb0", 34, 190, t, "heart") end
            end
        end
        if v.n >= v.total and not k.endAt then k.endAt = t + 3.2 end
        if k.endAt and t >= k.endAt then P.endStep(p) end
    end
end
function KIND.fw.prog(p, k, d)
    if k.ph == "light" then local n = 0; for _, f in ipairs(k.fuses) do if f.lit then n = n + 1 end end; return "불 붙이기 " .. n .. " / 3" end
    if k.ph == "launch" or k.ph == "burst" then return "쏘아 올리기 " .. k.i .. " / " .. d.n end
    return k.ph == "star" and "별 그리기" or "피날레"
end
function KIND.fw.draw(p, k, d)
    local t = p.t
    -- the night sky, darker at the top; a crescent moon; stars of three sizes, now and then one falls
    G.rect(0, 0, W, H, "#070d22")
    for j, c in ipairs({ "#0b1730", "#0f1f3d", "#14294a", "#1a3357", "#213d63" }) do G.alpha = .5; G.rect(0, H * (.2 + j * .1), W, H * .8, c) end
    G.alpha = .16; G.shape("glow", W * .86, H * .15, 320, 320, "#fff3d6"); G.alpha = 1
    G.circ(W * .86, H * .15, 36, "#fff6e0"); G.circ(W * .86 - 15, H * .15 - 8, 30, "#070d22")
    for j = 1, 60 do
        local s = 2 + j % 3
        G.alpha = .25 + .5 * (.5 + .5 * sin(now * (1 + j % 4) + j)); G.shape("circle", (j * 211) % W, (j * 89) % floor(H * .6), s, s, j % 7 == 0 and "#bfe6ff" or "#fff3d6")
    end
    local fs = (now * .22) % 1
    if fs < .16 then
        local u = fs / .16; local sx, sy = W * (.12 + .05 * ((floor(now * .22) * 7) % 10)) + u * 220, H * .07 + u * 90
        G.alpha = (1 - u) * .9; G.line(sx - 70, sy - 28, sx, sy, "#fff6e0", 3); G.shape("glow", sx, sy, 22, 22, "#ffffff")
    end
    G.alpha = 1
    -- the newest burst lights the sky
    local fl = k.flash; local fa = fl and max(0, 1 - (t - fl.t) / .5) or 0
    if fa > 0 then G.alpha = .12 * fa; G.rect(0, 0, W, H, fl.c); G.alpha = .5 * fa; G.shape("glow", fl.x, fl.y, fl.r * 3.2, fl.r * 3.2, "#ffffff"); G.alpha = 1 end
    -- the lighthouse's beam sweeps the sky in the finale
    if k.rec.light and k.ph == "finale" then G.alpha = .22; G.shape("rr4", W * .82, H * .32, 1000, 50, "#bfe6ff", -20 + 30 * sin(t * .9)); G.alpha = 1 end
    -- the shells of the volley on their way up
    for _, s in ipairs(k.sh or {}) do
        local u = min(1, (t - s.t0) / s.dur); local y = H * .84 + (s.ap - H * .84) * (1 - (1 - u) ^ 2)
        for j = 0, 4 do G.alpha = 1 - j / 5; G.circ(s.x + sin(t * 30 + j) * 2, y + j * 12, 5 - j * .8, j == 0 and "#ffffff" or s.c) end
    end
    -- the sparks: each flies out fast and slows, sinks, flickers and fades; every second one draws a tail
    for i, q in ipairs(k.parts) do
        local a = t - q.t0; local u = a / q.life
        if q.still then
            G.alpha = .5 + .2 * sin(t * 9 + i); G.shape("glow", q.x, q.y, q.r * 4.5, q.r * 4.5, q.c); G.alpha = 1; G.shape("star", q.x, q.y, q.r * 2.6, q.r * 2.6, "#fff6e0")
        else
            local e = 1 - math.exp(-3.2 * a); local r = q.r * (1 - u * .45); local al = max(0, 1 - u * u)
            G.alpha = al * (.8 + .2 * sin(t * 16 + i)); G.shape("circle", q.x + q.dx * e, q.y + q.dy * e + q.g * a * a, r, r, q.c)
            if i % 2 == 0 and a > .1 then
                local a2 = a - .1; local e2 = 1 - math.exp(-3.2 * a2)
                G.alpha = al * .35; G.shape("circle", q.x + q.dx * e2, q.y + q.dy * e2 + q.g * a2 * a2, r * .7, r * .7, q.c)
            end
        end
    end
    G.alpha = 1
    -- the far hills, the bank (the light of the burst lies on it), a small fire, the guests watching (they hop at a burst)
    for j = 0, 6 do G.ell(W * j / 6, H * .87, 150 + (j * 53) % 90, 40 + (j * 31) % 36, "#0a1428") end
    G.rect(0, H * .86, W, H * .14, "#08101f")
    if fa > 0 then G.alpha = .32 * fa; G.shape("glow", fl.x, H * .88, 560, 70, fl.c); G.alpha = 1 end
    G.alpha = .45 + .1 * sin(t * 9); G.shape("glow", W * .94, H * .9, 170, 100, "#ff9a3c"); G.alpha = 1
    G.shape("flame", W * .94, H * .885, 24, 44 + 6 * sin(t * 13), "#ffb347")
    local hop = max(0, 1 - (t - k.jump) * 3)
    for j, nm in ipairs({ "penguin_sit", "otter_sit", "rabbit_sit", "cat", "penguin_sit", "rabbit_sit" }) do
        local x = W * (.1 + .16 * (j - 1))
        G.spr(nm, x, H * .9 - hop * (18 + 10 * (j % 2)), 90, j % 2 == 0, 0, .95, fa > .25 and "#3a4868" or "#1a2236")
        -- the stage's notes rise from the guests in the finale
        if k.rec.stage and k.ph == "finale" then
            local u = (t * .5 + j * .23) % 1; local nx, ny = x + 30 * sin(t * 2 + j), H * .82 - u * 160
            G.alpha = 1 - u; G.shape("circle", nx, ny, 16, 12, "#ff9ad5"); G.rect(nx + 6, ny - 28, 4, 28, "#ff9ad5"); G.alpha = 1
        end
    end
    -- a rocket on its stick: striped body, gold nose, the fuse on top
    local function rocket(x, y, c)
        G.rect(x - 3, y - 6, 6, 30, "#5a3a22")
        G.circ(x, y - 74, 14, "#ffd84a"); G.rect(x - 14, y - 74, 28, 70, c)
        G.rect(x - 14, y - 56, 28, 9, "#fff6e0"); G.rect(x - 14, y - 32, 28, 9, "#fff6e0"); G.rect(x - 14, y - 10, 28, 6, "#3a2718")
        G.rect(x - 2, y - 104, 4, 18, "#3a2718")
    end
    local function hint(s) G.pill(W / 2 - 300, H - 60, 600, 48, "#0b1624b8"); G.text(s, W / 2, H - 36, 24, "#ffffff", "center") end
    if k.ph == "light" then
        for i, f in ipairs(k.fuses) do
            rocket(f.x, f.y, f.lit and "#8a4632" or FW_PAL[i * 2 - 1])
            if not f.lit then
                -- (the spark at the fuse's tip swells while it is the moment to tap)
                local on = fwGlow(f, t)
                G.alpha = on and 1 or .35; G.shape("glow", f.x, f.y - 106, on and 90 or 36, on and 90 or 36, "#ffd84a")
                if on then G.alpha = .8; G.shape("ringthin", f.x, f.y - 106, 70 + 20 * sin(t * 18), 70 + 20 * sin(t * 18), "#fff6e0") end
                G.alpha = 1
            else
                -- (lit: the fuse spits sparks)
                G.shape("glow", f.x, f.y - 106, 46 + 8 * sin(t * 20), 46, "#ff9a3c")
                for j = 1, 6 do
                    local u = (t * 2.2 + j * .17) % 1
                    G.alpha = 1 - u; G.circ(f.x + sin(j * 2.4 + i) * 26 * u, f.y - 106 - u * 44 + u * u * 30, 3, j % 2 == 0 and "#ffd84a" or "#ff9a3c")
                end
                G.alpha = 1
            end
        end
        hint("빛날 때 심지를 톡! 불을 붙여요")
    elseif k.ph == "launch" then
        -- the rocket trembles as the power gathers; a ring of light closes in on it
        local c = k.hold and min(1.2, k.c) or 0; local rx, ry = W / 2 + (k.hold and sin(t * 70) * c * 4 or 0), H * .8
        G.alpha = .35 + .5 * min(1, c); G.shape("glow", W / 2, ry, 120 + 160 * c, 60 + 60 * c, "#ff9a3c"); G.alpha = 1
        rocket(rx, ry, FW_PAL[(k.i + 1) * 2 % #FW_PAL + 1]); G.shape("glow", rx, ry - 106, 40 + 30 * c, 40 + 30 * c, "#ffd84a")
        if k.hold then
            G.alpha = .7; G.shape("ringthin", W / 2, ry - 40, 260 - 150 * min(1, c), 260 - 150 * min(1, c), abs(k.c - k.z) <= d.zone and "#7be06a" or "#ffffff"); G.alpha = 1
            for j = 1, 8 do local u = (t * 3 + j * .125) % 1; G.alpha = (1 - u) * .9; G.circ(rx + sin(j * 1.9) * 16, ry + 20 + u * 50, 4 - u * 2, "#ffb347") end
            G.alpha = 1
            if t - (k.whine or -9) > .12 then k.whine = t; A.tone(300 + 520 * min(1, k.c), .05, nil, .04) end
        end
        local bx, by, bh = W - 110, H * .18, 340
        local function m(v) return by + bh - clamp(v / 1.2, 0, 1) * bh end
        G.rrs(bx - 10, by - 44, 60, bh + 58, "#0b1624", 16); G.text("힘", bx + 20, by - 22, 22, "#ffd84a", "center")
        G.rect(bx, by, 40, bh, "#2a3a52"); G.rect(bx, by, 40, m(1.05) - by, "#ff8a78")
        G.rect(bx, m(k.z + d.zone), 40, m(k.z - d.zone) - m(k.z + d.zone), "#7be06a")
        G.rect(bx, m(k.z + d.zone * .3), 40, m(k.z - d.zone * .3) - m(k.z + d.zone * .3), "#ffd84a")
        if k.hold then G.alpha = .45; G.rect(bx, m(k.c), 40, by + bh - m(k.c), "#ffffff"); G.alpha = 1 end
        G.rect(bx - 8, m(k.hold and k.c or 0) - 4, 56, 8, "#ffffff")
        hint(k.hold and "초록에서 손을 떼요!" or "꾹 눌러 폭죽에 힘을 모아요")
    elseif k.ph == "burst" and k.rk and not k.rk.done then
        -- the rocket climbs with a tail of sparks; the ring at its top closes and turns gold when it is time
        local r = k.rk; local u = min(1.4, (t - r.t0) / r.dur); local uu = 1 - (1 - min(1, u)) ^ 2
        local y = r.y0 + (r.ap - r.y0) * uu; local near = abs(u - 1) < .18
        for j = 1, 9 do G.alpha = (1 - j / 10) * .8; G.circ(r.x + sin(t * 26 + j * 1.3) * (2 + j), min(r.y0, y + j * 14), 5 - j * .4, j % 2 == 0 and "#ffd84a" or r.c) end
        G.alpha = 1; G.shape("glow", r.x, y, 44, 44, r.c); G.circ(r.x, y, 6, "#ffffff")
        local rs = 44 + max(0, 1 - u) * 170
        G.alpha = .25; G.shape("glow", r.x, r.ap, 90, 90, near and "#ffd84a" or "#ffffff"); G.alpha = 1
        G.shape(near and "ring" or "ringthin", r.x, r.ap, rs, rs, near and "#ffd84a" or "#ffffff"); G.shape("ringthin", r.x, r.ap, 44, 44, "#ffffff")
        hint("고리가 모일 때 톡!")
    elseif k.ph == "star" and k.star then
        -- a constellation: the points still to come are faint stars on a dotted path, the line drawn so far is gold
        local st = k.star
        for j = 1, st.i - 2 do local a, b = st.pts[j], st.pts[j + 1]; G.alpha = .35; G.line(a.x, a.y, b.x, b.y, "#ffd84a", 12); G.alpha = 1; G.line(a.x, a.y, b.x, b.y, "#fff6e0", 4) end
        for j = max(1, st.i - 1), #st.pts - 1 do
            local a, b = st.pts[j], st.pts[j + 1]
            for s2 = 1, 5 do local u = s2 / 6; G.alpha = .45; G.shape("circle", a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u, 5, 5, "#fff3d6") end
        end
        for j = st.i, #st.pts do local q = st.pts[j]; G.alpha = .55 + .25 * sin(t * 4 + j); G.shape("star", q.x, q.y, 22, 22, "#fff3d6") end
        G.alpha = 1
        local nx = st.pts[st.i]
        if nx then
            G.alpha = .4; G.shape("glow", nx.x, nx.y, 110, 110, "#ffd84a"); G.alpha = 1
            G.shape("ring", nx.x, nx.y, 60 + 8 * sin(t * 8), 60 + 8 * sin(t * 8), "#ffd84a")
        end
        hint("빛나는 점을 따라 별을 그려요")
    elseif k.ph == "finale" and k.endAt and t > k.endAt - 2.6 then
        local g = min(1, (t - (k.endAt - 2.6)) / .6)
        G.alpha = g; G.outlined((k.rec.title or "숲속 마을") .. "의 밤", W / 2, H * .13, 44, "#ffd84a")
        G.rect(W / 2 - 150 * g, H * .13 + 32, 300 * g, 3, "#ffd84a"); G.shape("star", W / 2, H * .13 + 33, 20 * g, 20 * g, "#ffd84a", t * 40); G.alpha = 1
    end
end

-- sweep (stone, 2026-11-15): the pickaxe glides across the rock and back; tap as it passes over each crack. The cracks sit
-- somewhere new on every pass, so the taps have a different beat each time. Co-op (d.duo): the cracks on the left are
-- mine, those on the right the partner's. o.st: 0 waiting, 1 grazed, 2 split, 3 missed.
KIND.sweep = {}
function KIND.sweep.x(u) return W / 2 - 250 + u * 500 end
function KIND.sweep.lay(p, k, d)
    k.dir = (k.pass % 2 == 1) and -1 or 1; k.u = k.dir > 0 and -.1 or 1.1; k.ts = {}
    local function mk(a, b, side)
        local u; local tries = 0
        repeat
            u = rnd(a, b); tries = tries + 1
            local clash = false
            for _, o in ipairs(k.ts) do if abs(o.u - u) < .13 then clash = true end end
        until not clash or tries >= 40
        k.ts[#k.ts + 1] = { u = u, side = side, y = rnd(-40, 46), st = 0, bot = math.random() < .12 and .1 or abs(gs()) * .02 }
    end
    for _ = 1, d.n do if d.duo then mk(.08, .45, "me"); mk(.55, .92, "pal") else mk(.1, .9, "me") end end
end
function KIND.sweep.start(p, k, d) k.pass = 0; k.res = 0; k.hit = -9; k.hitU = .5; k.endAt = nil; KIND.sweep.lay(p, k, d) end
function KIND.sweep.judge(p, k, d, o, du, who)
    local q = du <= .018 and 100 or (du <= .04 and 85 or (du <= .07 and 62 or 35))
    o.st = q >= 62 and 2 or 1; k.res = k.res + 1; k.hit = p.t; k.hitU = o.u
    if q >= 62 then p.hits = p.hits + 1 end
    local label = nil
    if q == 100 then label = "쩍!" elseif q < 62 then label = "스쳤어요" end
    P.mark(p, q, KIND.sweep.x(o.u), H * .3, who, label)
    P.burst(p, KIND.sweep.x(o.u), H * .56 + o.y, "#cfd3d6", 4, 300)
end
function KIND.sweep.down(p, k, d, s, x, y)
    if k.endAt ~= nil then return end
    local who = (d.duo and V.mode == "two") and s.who or "me"
    if d.duo and (who == "me") ~= (k.u < .5) then P.pop(p, x, y, who == "me" and "오른쪽 금은 동료 몫이에요" or "왼쪽 금은 동료 몫이에요"); return end
    local best, bd = nil, .11
    for _, o in ipairs(k.ts) do
        local du = abs(o.u - k.u)
        if o.st == 0 and o.side == who and du < bd then bd = du; best = o end
    end
    if not best then k.hit = p.t; k.hitU = clamp(k.u, 0, 1); P.mark(p, 20, KIND.sweep.x(k.hitU), H * .3, who, "헛손질"); return end
    KIND.sweep.judge(p, k, d, best, bd, who)
end
function KIND.sweep.tick(p, k, d, dt)
    if k.endAt ~= nil then if p.t - k.endAt > .85 then P.endStep(p) end; return end
    k.u = k.u + k.dir * d.speed * dt
    for _, o in ipairs(k.ts) do
        if o.st == 0 then
            local past = (k.u - o.u) * k.dir
            if d.duo and V.mode == "bot" and o.side == "pal" then
                if past >= o.bot then KIND.sweep.judge(p, k, d, o, o.bot, "pal") end
            elseif past > .11 then
                o.st = 3; k.res = k.res + 1; P.mark(p, 0, KIND.sweep.x(o.u), H * .3, d.duo and o.side or "me", "놓쳤어요")
            end
        end
    end
    if (k.u - .5) * k.dir > .62 then
        k.pass = k.pass + 1
        if k.pass >= d.passes then k.endAt = p.t; p.shake = 14; A.tone(120, .35, "sawtooth", .09); P.burst(p, W / 2, H * .56, "#cfd3d6", 10, 360)
        else KIND.sweep.lay(p, k, d) end
    end
end
function KIND.sweep.prog(p, k, d) return k.res .. " / " .. d.passes * d.n * (d.duo and 2 or 1) end
function KIND.sweep.draw(p, k, d)
    local t = p.t; local cy = H * .56; local kick = max(0, 1 - (t - k.hit) * 6)
    if k.endAt ~= nil then
        -- the rock comes apart: this drawing kit cannot clip a picture, so two smaller rocks slide away from each other
        local e = min(1, (t - k.endAt) / .6)
        G.spr(d.obj, W / 2 - 70 - e * 90, cy + 20 + e * e * 26, d.size * .62, false, -e * 10)
        G.spr(d.obj, W / 2 + 70 + e * 90, cy + 20 + e * e * 26, d.size * .62, true, e * 10)
        G.outlined("쩌억!", W / 2, H * .3, 64, "#ffd84a")
        return
    end
    G.spr(d.obj, W / 2 + kick * rnd(-4, 4), cy, d.size)
    for _, o in ipairs(k.ts) do
        local x, y = KIND.sweep.x(o.u), cy + o.y; local near = abs(k.u - o.u) < .04; local pal = d.duo and o.side == "pal"
        local c = o.st == 2 and "#1c1410" or (o.st == 3 and "#2e241c55" or "#2e241c"); local w = o.st == 2 and 11 or (o.st == 1 and 6 or 5)
        G.line(x - 7, y - 36, x + 8, y - 13, c, w); G.line(x + 8, y - 13, x - 6, y + 10, c, w); G.line(x - 6, y + 10, x + 7, y + 36, c, w)
        if o.st == 0 then G.ring(x, y, 30 + 3 * sin(t * 9 + o.u * 20), near and "#ffd84a" or (pal and "#9fd8ff" or "#fff3d6"), not near) end
    end
    local mx = KIND.sweep.x(clamp(k.u, -.1, 1.1)); local hit = abs(k.hitU - k.u) < .2 and kick or 0
    G.dash(mx, cy - 120, mx, cy + 120, "#ffffffaa", 4)
    G.spr("p_pickaxe", mx + 34, cy - 196 + hit * 70, 170, false, -28 + hit * 48)
    if not d.duo then G.text("곡괭이가 금 위를 지날 때 톡!", W / 2, H - 62, 24, "#ffffff", "center") end
end
KIND.coSweep = { roles = function(p, k, d) return d.roles end }
for name, f in pairs(KIND.sweep) do KIND.coSweep[name] = f end

-- ---- Kinds added 2026-11-15 so that no two steps play the same way (prototype first, then here). In the co-op ones "me"
-- is the left half and "pal" the right; pal is the bot in bot mode (every finger is then mine) and the second person in
-- two mode. This drawing kit has no arcs, clipping or dashed outlines, so those are built from circles and short lines.
local function palHeld(p) for _, s in pairs(p.ptrs) do if s.who == "pal" then return true end end; return false end
local function meHeld(p) for _, s in pairs(p.ptrs) do if s.who == "me" then return true end end; return false end
local function duoRoles(p, k, d) return d.roles end

-- align (solo, carrot): drag the carrot so the next dotted mark sits under the knife, then let go to chop
KIND.align = {}
function KIND.align.start(p, k, d) k.i = 1; k.off = -rnd(200, 260); k.hit = -9; k.t0 = p.t end
function KIND.align.move(p, k, d, s, x, y) k.off = clamp(k.off + (x - s.lx), -420, 420) end
function KIND.align.up(p, k, d, s, x, y)
    if abs(x - s.x0) < 20 then P.pop(p, x, y, "당근을 끌어서 맞춰요"); return end
    local e = abs(k.off + d.marks[k.i]); local slow = p.t - k.t0 > d.par
    local q0 = e <= 6 and 100 or (e <= 16 and 85 or (e <= 34 and 60 or 30)); local q = slow and min(q0, 80) or q0
    local label = nil
    if q0 == 30 then label = "빗나갔어요" elseif q0 == 100 then label = slow and "좀 더 빨리" or "탁!" end
    k.hit = p.t; P.mark(p, q, W / 2, H * .3, "me", label); k.i = k.i + 1; k.t0 = p.t
    if k.i > #d.marks then P.endStep(p) end
end
function KIND.align.prog(p, k, d) return (k.i - 1) .. " / " .. #d.marks end
function KIND.align.draw(p, k, d)
    local t = p.t; local cy = H * .54; local cx = W / 2 + k.off; local c = max(0, 1 - (t - k.hit) * 7)
    G.spr(d.obj, cx, cy, d.size, false, 90)
    for i, m in ipairs(d.marks) do
        local x = cx + m
        if i < k.i then G.line(x, cy - 70, x, cy + 70, "#3a1f10cc", 6)
        else G.dash(x, cy - 70, x, cy + 70, i == k.i and "#fffffff0" or "#ffffff66", i == k.i and 7 or 4) end
    end
    G.line(W / 2, cy - 130, W / 2, cy + 110, "#ffd84a", 4)
    G.spr("knife", W / 2 + 96, cy - 150 + c * 70, 260, false, -c * 20)
    G.text("당근을 끌어 점선을 칼 밑에 두고 손을 떼요", W / 2, H - 62, 24, "#ffffff", "center")
end

-- trace (solo, skewer): follow the wavy dotted line in one stroke, from the ring on the left through the three mushrooms
KIND.trace = {}
function KIND.trace.lay(p, k, d)
    k.A = rnd(55, 90) * (math.random() < .5 and -1 or 1); k.ph = rnd(0, 6); k.f = rnd(1.1, 1.7); k.path = {}; k.live = false; k.dev = 0; k.cnt = 0; k.x = 0
end
function KIND.trace.y(k, x) return H * .54 + k.A * sin(k.ph + (x - W * .24) / (W * .52) * pi * 2 * k.f) end
function KIND.trace.start(p, k, d) k.r = 0; k.fail = 0; KIND.trace.lay(p, k, d) end
function KIND.trace.next(p, k, d) k.r = k.r + 1; k.fail = 0; if k.r >= d.n then P.endStep(p) else KIND.trace.lay(p, k, d) end end
function KIND.trace.down(p, k, d, s, x, y)
    if hypot(x - W * .24, y - KIND.trace.y(k, W * .24)) > 70 then P.pop(p, x, y, "왼쪽 동그라미에서 시작해요"); return end
    k.live = true; k.path = { { x, y } }; k.dev = 0; k.cnt = 0; k.x = x; s.tr = true
end
function KIND.trace.move(p, k, d, s, x, y)
    if not k.live or not s.tr or x < k.x - 20 then return end
    k.x = max(k.x, x); k.dev = k.dev + abs(y - KIND.trace.y(k, clamp(x, W * .24, W * .76))); k.cnt = k.cnt + 1
    local l = k.path[#k.path]
    if hypot(x - l[1], y - l[2]) >= 14 then k.path[#k.path + 1] = { x, y } end
    if x >= W * .76 then
        k.live = false; s.tr = false
        local a = k.dev / max(1, k.cnt); local q = a <= 14 and 100 or (a <= 26 and 85 or (a <= 42 and 65 or 40))
        local label = nil
        if q == 100 then label = "쏙!" elseif q == 40 then label = "많이 벗어났어요" end
        P.mark(p, q, W / 2, H * .3, "me", label); p.hits = p.hits + 1; KIND.trace.next(p, k, d)
    end
end
function KIND.trace.up(p, k, d, s, x, y)
    if not k.live or not s.tr then return end
    k.live = false; k.path = {}; k.fail = k.fail + 1
    if k.fail >= 2 then P.mark(p, 20, W / 2, H * .3, "me", "끝까지 못 꿰었어요"); KIND.trace.next(p, k, d) else P.pop(p, x, y, "손을 떼지 말고 끝까지!") end
end
function KIND.trace.prog(p, k, d) return k.r .. " / " .. d.n end
function KIND.trace.draw(p, k, d)
    local x0, x1 = W * .24, W * .76
    for x = x0, x1 - 12, 24 do G.line(x, KIND.trace.y(k, x), x + 12, KIND.trace.y(k, x + 12), "#fffffff0", 6) end
    for _, u in ipairs({ .25, .5, .75 }) do local x = x0 + (x1 - x0) * u; G.spr(d.obj, x, KIND.trace.y(k, x), d.size) end
    G.ring(x0, KIND.trace.y(k, x0), 30, "#ffd84a"); G.ring(x1, KIND.trace.y(k, x1), 22, "#ffd84a")
    for i = 2, #k.path do G.line(k.path[i - 1][1], k.path[i - 1][2], k.path[i][1], k.path[i][2], "#c9a36a", 9) end
    G.text("왼쪽 동그라미부터 점선을 따라 한 번에 꿰어요", W / 2, H - 62, 24, "#ffffff", "center")
end

-- lift (co-op, clam): the partner holds the sand up (the strength runs out, so it is held in bursts); the clam under it
-- can be picked only while the sand is up
KIND.lift = { roles = duoRoles }
function KIND.lift.start(p, k, d) k.up = 0; k.st = 1; k.tired = false; k.res = 0; k.made = 0; k.c = nil; k.next = .6; k.botHold = false; k.botAt = 0 end
function KIND.lift.tick(p, k, d, dt)
    local t = p.t
    if not k.c and k.made < d.n and t >= k.next then
        local s = d.spots[math.random(#d.spots)]
        k.c = { x = s[1] * W, y = s[2] * H, born = t, seen = nil, tired = false }; k.made = k.made + 1; A.tone(240, .05, "triangle", .05)
    end
    if V.mode == "bot" and t >= k.botAt then
        local want = false
        if k.c and not k.tired then if k.botHold then want = k.st > .08 else want = k.st > .4 end end
        if want ~= k.botHold then k.botHold = want; k.botAt = t + rnd(.2, .4) end
    end
    local hold = k.botHold
    if V.mode == "two" then hold = palHeld(p) end
    if k.tired then hold = false; if k.st > .45 then k.tired = false end end
    k.st = clamp(k.st + (hold and -.42 or .36) * dt, 0, 1)
    if hold and k.st <= 0 then k.tired = true; if k.c then k.c.tired = true end; P.pop(p, zoneX("pal"), H * .4, "힘이 빠졌어요", "#ff8a78") end
    k.up = clamp(k.up + (hold and 4 or -5) * dt, 0, 1)
    if k.c then
        if k.up > .6 and k.c.seen == nil then k.c.seen = t end
        if t - k.c.born > d.life * (1 - .2 * d.L) then P.mark(p, 0, k.c.x, k.c.y, "me", "놓쳤어요"); k.c = nil; k.res = k.res + 1; k.next = t + .5 end
    end
    if k.res >= d.n then P.endStep(p) end
end
function KIND.lift.down(p, k, d, s, x, y)
    if s.who == "pal" then return end
    local c = k.c
    if V.mode ~= "two" and x > W / 2 then P.pop(p, x, y, "모래는 동료가 들어요"); return end
    if not c or hypot(x - c.x, y - c.y) > 90 then return end
    if k.up <= .6 then P.pop(p, x, y, "모래에 덮여 있어요"); return end
    local rt = p.t - (c.seen or p.t)
    P.mark(p, rt <= .6 and 100 or (rt <= 1.2 and 82 or 65), c.x, c.y)
    P.mark(p, c.tired and 60 or 100, zoneX("pal"), H * .45, "pal", c.tired and "힘 조절이 아쉬워요" or "잘 들었어요")
    p.hits = p.hits + 1; k.c = nil; k.res = k.res + 1; k.next = p.t + .5
end
function KIND.lift.prog(p, k, d) return k.res .. " / " .. d.n end
function KIND.lift.draw(p, k, d)
    local t = p.t
    for _, s in ipairs(d.spots) do
        local x, y = s[1] * W, s[2] * H
        G.ell(x, y + 34, 66, 22, "#5b432c88")
        if k.c and k.c.x == x and k.c.y == y then G.spr("clam", x, y - 6, 130 * (1 + .05 * sin(t * 14))) end
        G.spr("p_sand", x, y + 4 - k.up * 50, 170, false, 0, 1 - k.up * .9)
    end
    local px, py = zoneX("pal"), H * .56; local hold = k.up > .3
    G.circ(px, py, hold and 74 or (66 + 4 * sin(t * 6)), k.tired and "#ff8a78" or (hold and "#7be06a" or "#ffffff55"))
    G.text(k.tired and "쉬는 중" or (hold and "들고 있어요" or "꾹 들기"), px, py, 26, "#3a2718", "center")
    G.gauge(px - 100, py + 98, 200, 20, { fill = k.st, col = k.st > .3 and "#8fe67c" or "#ff8a78" })
    G.text("힘", px - 142, py + 107, 18, "#ffffff", "center")
end

-- rain (co-op, herb): the partner shakes the bush, two leaves drift down over my half each time; I drag the basket under them
KIND.rain = { roles = duoRoles }
function KIND.rain.start(p, k, d) k.bx = W * .25; k.ls = {}; k.sh = 0; k.res = 0; k.cool = 0; k.shakeT = -9; k.botAt = .8 end
function KIND.rain.shake(p, k, d)
    if k.sh >= d.n or p.t < k.cool then return end
    local busy = #k.ls > 0; k.sh = k.sh + 1; k.cool = p.t + .7; k.shakeT = p.t; A.tone(300, .08, "triangle", .06)
    P.mark(p, busy and 60 or 100, zoneX("pal"), H * .3, "pal", busy and "너무 서둠렀어요" or "털었어요")
    for i = 0, 1 do k.ls[#k.ls + 1] = { x = rnd(110, W / 2 - 110), t0 = p.t + i * .4, sx = W * .72 + rnd(-60, 60) } end
end
function KIND.rain.down(p, k, d, s, x, y)
    if s.who == "pal" then KIND.rain.shake(p, k, d); return end
    if V.mode ~= "two" and x > W / 2 then P.pop(p, x, y, "덤불은 동료가 털어요"); return end
    k.bx = clamp(x, 90, W / 2 - 90)
end
function KIND.rain.move(p, k, d, s, x, y) if s.who == "me" then k.bx = clamp(x, 90, W / 2 - 90) end end
function KIND.rain.tick(p, k, d, dt)
    local t = p.t; local life = d.life * (1 - .2 * d.L); local had = #k.ls > 0
    if V.mode == "bot" and k.sh < d.n and not had and t >= k.botAt then KIND.rain.shake(p, k, d) end
    for _, o in ipairs(k.ls) do
        if t - o.t0 >= life then
            o.dead = true; k.res = k.res + 1; local dx = abs(o.x - k.bx)
            if dx <= 78 then p.hits = p.hits + 1; P.mark(p, dx <= 38 and 100 or 80, o.x, H * .66) else P.mark(p, 0, o.x, H * .7, "me", "놓쳤어요") end
        end
    end
    k.ls = sweepDead(k.ls)
    if had and #k.ls == 0 then k.botAt = t + rnd(.5, .9) end
    if k.sh >= d.n and #k.ls == 0 then P.endStep(p) end
end
function KIND.rain.prog(p, k, d) return k.res .. " / " .. d.n * 2 end
function KIND.rain.draw(p, k, d)
    local t = p.t; local life = d.life * (1 - .2 * d.L); local w = max(0, 1 - (t - k.shakeT) * 3)
    for i = -1, 1 do G.spr("leaf", W * .72 + i * 70 + sin(t * 40) * 10 * w, H * .42 + abs(i) * 30, 150, false, i * 24 + sin(t * 30 + i) * 14 * w) end
    G.text(k.sh < d.n and ("톡 털기 · 남은 " .. (d.n - k.sh) .. "번") or "다 털었어요", W * .75, H * .68, 22, "#ffffff", "center")
    for _, o in ipairs(k.ls) do
        local u = (t - o.t0) / life
        if u >= 0 then
            G.ringE(o.x, H * .78, 40 * (1.5 - u * .5), 12, "#ffffff88")
            G.spr("leaf", o.sx + (o.x - o.sx) * min(1, u * 1.6), H * .3 + H * .42 * u * u, 110, false, u * 300)
        end
    end
    G.spr("pan", k.bx + 30, H * .76, 150)
end

-- drop (co-op, footing stone): the partner carries the stone left and right (the bot swings it), I let it down over the mark
KIND.drop = { roles = duoRoles }
function KIND.drop.start(p, k, d) k.i = 0; k.x = W / 2; k.ph = rnd(0, 6); k.fallAt = nil; k.done = {}; k.tx = W / 2 + rnd(-200, 200) end
function KIND.drop.move(p, k, d, s, x, y)
    if V.mode == "two" and s.who == "pal" and k.fallAt == nil then k.x = clamp(W / 2 + (x - W * .75) * 1.6, W / 2 - 260, W / 2 + 260) end
end
function KIND.drop.down(p, k, d, s, x, y)
    if s.who == "pal" then KIND.drop.move(p, k, d, s, x, y); return end
    if k.fallAt ~= nil then return end
    local dx = abs(k.x - k.tx); local q = dx <= 12 and 100 or (dx <= 30 and 85 or (dx <= 60 and 60 or 25))
    local label = nil
    if q == 100 then label = "딱 맞아요" elseif q == 25 then label = "빗나갔어요" end
    k.fallAt = p.t; k.fx = k.x
    P.mark(p, q, k.x, H * .4, "me", label); P.mark(p, q, zoneX("pal"), H * .26, "pal")
end
function KIND.drop.tick(p, k, d, dt)
    local t = p.t
    if k.fallAt ~= nil then
        if t - k.fallAt > .5 then
            k.done[#k.done + 1] = k.fx; k.fallAt = nil; k.i = k.i + 1
            if k.i >= d.n then P.endStep(p); return end
            k.tx = W / 2 + rnd(-200, 200)
        end
        return
    end
    if V.mode == "bot" then k.x = W / 2 + 250 * sin(t * (1.5 + .5 * d.L) + k.ph) end
end
function KIND.drop.prog(p, k, d) return k.i .. " / " .. d.n end
function KIND.drop.draw(p, k, d)
    local t = p.t; local gy = H * .74
    for _, x in ipairs(k.done) do G.spr(d.obj, x, gy - 40, 110) end
    local l, r, top, bot = k.tx - 56, k.tx + 56, gy - 92, gy + 8
    G.dash(l, top, r, top, "#ffd84a", 5); G.dash(l, bot, r, bot, "#ffd84a", 5); G.dash(l, top, l, bot, "#ffd84a", 5); G.dash(r, top, r, bot, "#ffd84a", 5)
    local f = k.fallAt ~= nil and min(1, (t - k.fallAt) / .3) or 0
    local bx = k.fallAt ~= nil and k.fx or k.x; local by = H * .32 + (gy - 40 - H * .32) * f * f
    if f == 0 then G.line(bx, 112, bx, by - 50, "#5a3a22", 5) end
    G.spr(d.obj, bx, by, 110)
    G.text((NET.panel and A.onRight()) and "돌을 좌우로 끌어 표시 위에 맞춰 줘요" or (V.mode == "two" and "동료가 옮기고, 나는 표시 위에서 톡!" or "돌이 표시 위에 올 때 톡!"), W / 2, H * .9, 22, "#ffffff", "center")
end

-- level (co-op, pot lid): both hold to raise their own side; the lid must stay level on the way up, or the soup spills
KIND.level = { roles = duoRoles }
function KIND.level.start(p, k, d) k.l = 0; k.r = 0; k.inb = 0; k.win = 0; k.n = 0; k.spill = -9; k.bh = false; k.bt = .6; k.go = false end
function KIND.level.pal(p, k) if V.mode == "two" then return palHeld(p) end; return k.bh end
function KIND.level.tick(p, k, d, dt)
    local t = p.t; local me = meHeld(p)
    if V.mode == "bot" and t >= k.bt then k.bh = not k.bh; k.bt = t + (k.bh and rnd(.5, 1) or rnd(.2, .5)) end
    local pal = KIND.level.pal(p, k)
    if not k.go then if me or t > 1.2 then k.go = true else return end end
    k.l = clamp(k.l + (me and .42 or -.22) * dt, 0, 1.05); k.r = clamp(k.r + (pal and .42 or -.22) * dt, 0, 1.05)
    local tilt = abs(k.l - k.r); k.win = k.win + dt
    if tilt <= d.band * (1 - .3 * d.L) then k.inb = k.inb + dt end
    if tilt > .3 and t - k.spill > 1 then
        k.spill = t; k.l = max(0, k.l - .25); k.r = max(0, k.r - .25); P.mark(p, 10, W / 2, H * .3, "team", "기울어서 쏟아졌어요"); k.win = 0; k.inb = 0
    elseif k.win >= .6 then
        local f = k.inb / k.win; local label = nil
        if f >= .85 then label = "수평!" end
        P.mark(p, f >= .85 and 100 or (f >= .6 and 75 or (f >= .3 and 45 or 15)), W / 2, H * .3, "team", label); k.win = 0; k.inb = 0; k.n = k.n + 1
    end
    if (k.l + k.r) / 2 >= 1 or k.n >= d.n then P.endStep(p) end
end
function KIND.level.prog(p, k, d) return floor(min(1, (k.l + k.r) / 2) * 100 + .5) .. "%" end
function KIND.level.draw(p, k, d)
    local tilt = k.l - k.r; local av = (k.l + k.r) / 2
    G.spr(d.obj, W / 2, H * .62 - av * 170, d.size * .34, false, -tilt * 70)
    for _, a in ipairs({ { "me", k.l, meHeld(p), 90 }, { "pal", k.r, KIND.level.pal(p, k), W - 90 } }) do
        local x = a[4]; local f = min(1, a[2])
        G.gauge(x - 11, H * .27, 22, 240, { fill = f, col = "#ffb347" })
        G.circ(zoneX(a[1]), H * .76, a[3] and 52 or 46, a[3] and "#7be06a" or "#ffffff55")
        G.text(a[3] and "올리는 중" or "꾹", zoneX(a[1]), H * .76, 22, "#3a2718", "center")
    end
    local b = d.band * (1 - .3 * d.L) / .3 * 140
    G.gauge(W / 2 - 140, H * .88, 280, 22, { zones = { { .5 - b / 280, .5 + b / 280, "#7be06ad9" } }, at = .5 + clamp(tilt / .3, -1, 1) / 2 })
    if p.phase ~= "intro" then G.text("수평", W / 2, H * .88 - 52, 18, "#ffffff", "center") end
end

-- echo (co-op, mushroom): the partner snaps the stem three ways; the arrows are hidden, then I snap it the same ways from memory.
-- Directions: 0 left, 1 right, 2 up, 3 down (as in seq).
KIND.echo = { roles = duoRoles }
function KIND.echo.round(p, k, d) k.pat = {}; k.j = 0; k.phase = "pal"; k.shownAt = nil; k.bot = p.t + .6; k.t0 = p.t; k.res = {} end
function KIND.echo.start(p, k, d) k.r = 0; k.hit = -9; k.dir = 0; KIND.echo.round(p, k, d) end
function KIND.echo.add(p, k, d, dir, who)
    if k.phase == "pal" then
        if who ~= "pal" then return end
        k.dir = dir; k.hit = p.t; local rt = p.t - k.t0; k.pat[#k.pat + 1] = dir; k.t0 = p.t; A.tone(500, .06)
        P.mark(p, rt <= 1 and 100 or 75, zoneX("pal"), H * .44, "pal", rt <= 1 and "꺾었어요" or "천천히 했어요")
        if #k.pat >= d.len then k.phase = "show"; k.shownAt = p.t end
        return
    end
    if k.phase ~= "me" or who ~= "me" then return end
    k.dir = dir; k.hit = p.t
    local ok = dir == k.pat[k.j + 1]; local rt = p.t - k.t0; k.res[#k.res + 1] = ok
    local q, label = 15, "방향이 달라요"
    if ok then q = rt <= .8 and 100 or (rt <= 1.5 and 82 or 62); label = nil end
    P.mark(p, q, zoneX("me"), H * .44, "me", label); k.j = k.j + 1; k.t0 = p.t
    if k.j >= d.len then
        p.shows[#p.shows + 1] = { n = d.obj, x = W / 2, y = H * .5, t = p.t, h = d.size }; p.hits = p.hits + 1; k.r = k.r + 1
        if k.r >= d.n then P.endStep(p) else KIND.echo.round(p, k, d) end
    end
end
function KIND.echo.move(p, k, d, s, x, y)
    if s.used then return end
    local dx, dy = x - s.x0, y - s.y0
    if hypot(dx, dy) < 70 then return end
    s.used = true
    local dir = 2
    if abs(dx) > abs(dy) then dir = dx > 0 and 1 or 0 elseif dy > 0 then dir = 3 end
    KIND.echo.add(p, k, d, dir, V.mode == "two" and s.who or "me")
end
function KIND.echo.tick(p, k, d, dt)
    local t = p.t
    if k.phase == "pal" and V.mode == "bot" and t >= k.bot then
        local dd
        repeat dd = math.random(0, 3) until #k.pat == 0 or dd ~= k.pat[#k.pat]
        KIND.echo.add(p, k, d, dd, "pal"); k.bot = t + .5
    end
    if k.phase == "show" and t - k.shownAt > d.show then k.phase = "me"; k.t0 = t end
end
function KIND.echo.prog(p, k, d) return k.r .. " / " .. d.n end
function KIND.echo.draw(p, k, d)
    local t = p.t; local a = max(0, 1 - (t - k.hit) * 4); local v = ({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } })[k.dir + 1]; local hide = k.phase == "me"
    G.spr(d.obj, W / 2 + v[1] * 40 * a, H * .6 + v[2] * 30 * a, d.size, false, v[1] * 26 * a)
    for i = 1, d.len do
        local y = H * .28; local off = (i - 1 - (d.len - 1) / 2) * 96; local xp, xm = zoneX("pal") + off, zoneX("me") + off
        local has = i <= #k.pat; local done = i <= k.j
        G.circ(xp, y, 38, has and (hide and "#9fd8ff88" or "#9fd8ff") or "#0005")
        if has then if hide then G.text("?", xp, y + 2, 40, "#3a2718", "center") else G.arrow(k.pat[i], xp, y, 44, "#3a2718") end end
        local c = "#0005"
        if done then c = k.res[i] and "#7be06a" or "#ff8a78" elseif hide and i == k.j + 1 then c = "#ffd84a" end
        G.circ(xm, y, 38, c)
        if done then G.arrow(k.pat[i], xm, y, 44, "#3a2718") end
    end
    local right = NET.panel ~= nil and A.onRight()
    local say = right and "친구가 따라 꺾는 중이에요" or "본 순서대로 꺾어요!"
    if k.phase == "pal" then say = right and "내 차례! 세 방향으로 꺾어요" or (V.mode == "two" and "동료가 세 번 꺾어요" or "동료가 꺾는 방향을 잘 봐요") elseif k.phase == "show" then say = right and "친구가 기억하는 중이에요" or "기억해요!" end
    G.text(say, W / 2, H * .9, 24, "#ffd84a", "center")
end

-- rally (co-op, clam rinse): the clam hops between the two bowls; each bats it back the moment it lands, and it gets quicker
KIND.rally = { roles = duoRoles }
-- every throw hangs in the air for its own time: a high slow lob or a low quick one (k.base is the pace, which quickens)
function KIND.rally.fly(p, k, to, wait) k.T = k.base * rnd(.8, 1.25); k.to = to; k.t0 = p.t + (wait or 0); k.tapped = false; k.bot = gs() * .05 + (math.random() < .1 and .2 or 0) end
function KIND.rally.start(p, k, d) k.c = 0; k.base = d.dur * (1 - .2 * d.L); KIND.rally.fly(p, k, "me", .4) end
function KIND.rally.hit(p, k, d, who)
    local e = p.t - (k.t0 + k.T)
    if who ~= k.to or k.tapped then return end
    if e < -.3 then P.pop(p, zoneX(who), H * .46, "아직!"); return end
    k.tapped = true
    local a = abs(e); local q = a <= .07 and 100 or (a <= .14 and 85 or (a <= .24 and 60 or 35)); local label = nil
    if q == 100 then label = "찰랑!" end
    P.mark(p, q, zoneX(who), H * .46, who, label)
    k.c = k.c + 1; if who == "me" then p.hits = p.hits + 1 end
    if k.c >= d.n then P.endStep(p); return end
    k.base = k.base * .94; KIND.rally.fly(p, k, who == "me" and "pal" or "me")
end
function KIND.rally.down(p, k, d, s, x, y)
    if V.mode ~= "two" and x > W / 2 then P.pop(p, x, y, "여긴 동료 그릇이에요"); return end
    KIND.rally.hit(p, k, d, V.mode == "two" and s.who or "me")
end
function KIND.rally.tick(p, k, d, dt)
    local e = p.t - (k.t0 + k.T)
    if V.mode == "bot" and k.to == "pal" and not k.tapped and e >= k.bot then KIND.rally.hit(p, k, d, "pal"); return end
    if not k.tapped and e > .3 then
        P.mark(p, 0, zoneX(k.to), H * .6, k.to, "떨어뜨렸어요"); k.c = k.c + 1
        if k.c >= d.n then P.endStep(p); return end
        KIND.rally.fly(p, k, k.to == "me" and "pal" or "me", .3)
    end
end
function KIND.rally.prog(p, k, d) return k.c .. " / " .. d.n end
function KIND.rally.draw(p, k, d)
    local t = p.t; local from = k.to == "me" and "pal" or "me"; local u = clamp((t - k.t0) / k.T, 0, 1.2); local by = H * .62
    local x = zoneX(from) + (zoneX(k.to) - zoneX(from)) * min(1, u)
    local y = by - 40 - sin(min(1, u) * pi) * 230 * clamp(k.T / k.base, .75, 1.3) + (u > 1 and (u - 1) * 500 or 0); local near = abs(t - (k.t0 + k.T)) < .14
    G.spr("pan", zoneX("me") + 30, by + 20, 170); G.spr("pan", zoneX("pal") + 30, by + 20, 170)
    G.ring(zoneX(k.to), by, 60, "#ffd84a"); G.ring(zoneX(k.to), by, 60 * (2.2 - 1.2 * min(1, u)), near and "#7be06a" or "#ffffffaa", true)
    G.spr(d.obj, x, y, d.size, false, u * 540)
end

-- beat (co-op, carrot): carrots slide down two lanes to a ring; each taps on their own lane's beat
KIND.beat = { roles = duoRoles }
function KIND.beat.start(p, k, d)
    k.ns = {}; local t = 1.2; local gap = d.gap * (1 - .2 * d.L)
    for i = 1, d.n do
        local r = math.random(); local lane = "both"
        if i == 1 or r < .42 then lane = "me" elseif r < .84 then lane = "pal" end
        if lane ~= "pal" then k.ns[#k.ns + 1] = { who = "me", at = t, st = 0 } end
        if lane ~= "me" then k.ns[#k.ns + 1] = { who = "pal", at = t, st = 0, bot = gs() * .045 + (math.random() < .1 and .16 or 0) } end
        t = t + gap
    end
    k.total = #k.ns; k.res = 0; k.chop = -9
end
function KIND.beat.grade(e) return e <= .06 and 100 or (e <= .12 and 85 or 60) end
function KIND.beat.tap(p, k, d, who)
    local best, bd = nil, .22
    for _, o in ipairs(k.ns) do local e = abs(p.t - o.at); if o.st == 0 and o.who == who and e < bd then bd = e; best = o end end
    if not best then P.mark(p, 20, zoneX(who), H * .56, who, "헛손질"); return end
    best.st = 1; k.res = k.res + 1
    if who == "me" then k.chop = p.t; p.hits = p.hits + 1 end
    P.mark(p, KIND.beat.grade(bd), zoneX(who), H * .56, who)
end
function KIND.beat.down(p, k, d, s, x, y)
    if V.mode ~= "two" and x > W / 2 then P.pop(p, x, y, "여긴 동료 박자예요"); return end
    KIND.beat.tap(p, k, d, V.mode == "two" and s.who or "me")
end
function KIND.beat.tick(p, k, d, dt)
    local t = p.t
    for _, o in ipairs(k.ns) do
        if o.st == 0 then
            if V.mode == "bot" and o.who == "pal" then
                if t >= o.at + o.bot then o.st = 1; k.res = k.res + 1; P.mark(p, KIND.beat.grade(abs(o.bot)), zoneX("pal"), H * .56, "pal") end
            elseif t - o.at > .22 then o.st = 2; k.res = k.res + 1; P.mark(p, 0, zoneX(o.who), H * .56, o.who, "놓쳤어요") end
        end
    end
    if k.res >= k.total then P.endStep(p) end
end
function KIND.beat.prog(p, k, d) return k.res .. " / " .. k.total end
function KIND.beat.draw(p, k, d)
    local t = p.t; local ly = H * .7
    for _, who in ipairs({ "me", "pal" }) do local x = zoneX(who); G.line(x, 130, x, ly, "#ffffff55", 6); G.ring(x, ly, 46, "#ffd84a") end
    for _, o in ipairs(k.ns) do
        if o.st == 0 then
            local u = 1 - (o.at - t) / d.travel
            if u >= 0 and u <= 1.2 then G.spr(d.obj, zoneX(o.who), 130 + (ly - 130) * u, 90, false, o.who == "me" and 90 or 0) end
        end
    end
    local c = max(0, 1 - (t - k.chop) * 7); G.spr("knife", zoneX("me") + 100, ly - 80 + c * 50, 200, false, -c * 25)
end

-- pick (co-op, skewer): the partner holds the skewer at a height; I tap the mushroom that is level with it
KIND.pick = { roles = duoRoles }
function KIND.pick.round(p, k, d)
    k.ms = {}
    for i, y in ipairs(d.rows) do k.ms[i] = { y = (y + rnd(-.025, .025)) * H, on = true } end -- slightly different heights every round
    k.goal = nil; k.bot = p.t + .5; k.moved = p.t
end
function KIND.pick.start(p, k, d) k.r = 0; k.ty = H * .54; k.res = 0; KIND.pick.round(p, k, d) end
function KIND.pick.left(k) local t = {}; for _, o in ipairs(k.ms) do if o.on then t[#t + 1] = o end end; return t end
function KIND.pick.move(p, k, d, s, x, y)
    if V.mode == "two" and s.who == "pal" then if abs(y - k.ty) > 6 then k.moved = p.t end; k.ty = clamp(y, H * .26, H * .82) end
end
function KIND.pick.down(p, k, d, s, x, y)
    if s.who == "pal" then KIND.pick.move(p, k, d, s, x, y); return end
    if x > W / 2 then if V.mode ~= "two" then P.pop(p, x, y, "꼬치는 동료가 들어요") end; return end
    local m = nil
    for _, o in ipairs(k.ms) do if o.on and abs(y - o.y) < 70 then m = o; break end end
    if not m then return end
    local dy = abs(m.y - k.ty); local q = dy <= 26 and 100 or (dy <= 54 and 70 or 15); local still = p.t - k.moved > .3
    local l1, l2 = nil, nil
    if q == 15 then l1 = "높이가 달라요" end
    if not still then l2 = "흔들렸어요" end
    P.mark(p, q, W * .3, m.y, "me", l1); P.mark(p, still and 100 or 70, zoneX("pal"), k.ty - 60, "pal", l2)
    if q > 15 then
        m.on = false; p.hits = p.hits + 1; k.res = k.res + 1; k.goal = nil; k.bot = p.t + .4
        if #KIND.pick.left(k) == 0 then
            k.r = k.r + 1
            if k.r >= d.n then P.endStep(p); return end
            KIND.pick.round(p, k, d)
        end
    end
end
function KIND.pick.tick(p, k, d, dt)
    if V.mode ~= "bot" then return end
    local t = p.t
    if not k.goal and t >= k.bot then
        local left = KIND.pick.left(k)
        if #left > 0 then k.goal = left[math.random(#left)]; k.untilAt = t + 2.2 * (1 - .25 * d.L) end
    end
    if k.goal then
        local dy = k.goal.y - k.ty; k.ty = k.ty + clamp(dy, -520 * dt, 520 * dt)
        if abs(dy) > 4 then k.moved = t end
        if t > k.untilAt then P.mark(p, 25, W * .3, k.goal.y, "me", "늦었어요"); k.goal = nil; k.bot = t + .3 end
    end
end
function KIND.pick.prog(p, k, d) return k.res .. " / " .. d.n * #d.rows end
function KIND.pick.draw(p, k, d)
    local got = 0
    for _, o in ipairs(k.ms) do
        if o.on then
            if abs(o.y - k.ty) <= 26 then G.circ(W * .3, o.y, 74, "#ffe37a66") end
            G.spr(d.obj, W * .3, o.y, d.size)
        else got = got + 1 end
    end
    G.dash(W * .37, k.ty, W * .6, k.ty, "#ffffff66", 4); G.line(W * .6, k.ty, W * .93, k.ty, "#c9a36a", 8)
    for i = 0, got - 1 do G.spr(d.obj, W * .68 + i * 74, k.ty, d.size * .7) end
end

-- spit (co-op, carrot): the partner keeps the grill turning; I baste when the pale, uncooked patch comes round to the top
KIND.spit = { roles = duoRoles }
function KIND.spit.start(p, k, d) k.a = 0; k.sp = 1; k.i = 0; k.hit = -9; k.botAt = 0; k.raw = rnd(0, 6.28) end
-- how far the pale patch is from the top, in radians (-pi .. pi)
function KIND.spit.off(k) local a = (k.a + k.raw + pi / 2) % (2 * pi); if a > pi then a = a - 2 * pi end; return a end
function KIND.spit.down(p, k, d, s, x, y)
    if V.mode == "two" and s.who == "pal" then k.sp = min(2, k.sp + .28); return end
    if p.t - k.hit < .3 then return end
    local e = abs(KIND.spit.off(k)) * 180 / pi; local q = e <= 9 and 100 or (e <= 20 and 85 or (e <= 34 and 60 or 20)); local fine = k.sp >= .6 and k.sp <= 1.4
    local l1, l2 = nil, nil
    if q == 100 then l1 = "노릇!" elseif q == 20 then l1 = "거긴 벌써 익었어요" end
    if not fine then l2 = k.sp < .6 and "너무 느려요" or "너무 빨라요" end
    k.hit = p.t; P.mark(p, q, W / 2, H * .24, "me", l1); P.mark(p, fine and 100 or 60, zoneX("pal"), H * .5, "pal", l2)
    if q > 20 then
        k.i = k.i + 1; p.hits = p.hits + 1
        if k.i >= d.n then P.endStep(p); return end
        k.raw = rnd(0, 6.28)
    end
end
function KIND.spit.tick(p, k, d, dt)
    if V.mode == "two" then k.sp = max(0, k.sp - .35 * dt) elseif p.t >= k.botAt then k.sp = rnd(.75, 1.3); k.botAt = p.t + rnd(.8, 1.6) end
    k.a = k.a + k.sp * d.w * (1 + .3 * d.L) * dt
end
function KIND.spit.prog(p, k, d) return k.i .. " / " .. d.n end
function KIND.spit.draw(p, k, d)
    local cx, cy, R = W / 2, H * .57, 150; local a = k.a + k.raw; local gx, gy = zoneX("pal") + 150, H * .3
    G.spr(d.obj, cx, cy, d.size, false, math.deg(k.a))
    G.ring(cx, cy, R, "#b5482a")
    for i = -2, 2 do G.circ(cx + cos(a + i * .13) * R, cy + sin(a + i * .13) * R, 13, "#ffe9a0") end
    G.arrow(3, cx, cy - R - 42, 44, "#ffd84a")
    G.gauge(gx - 11, gy + 14, 22, 200, { fill = min(2, k.sp) / 2, zones = { { .3, .7, "#7be06ad9" } }, at = min(2, k.sp) / 2 })
    G.text(V.mode == "two" and "톡톡 돌리기" or "돌리는 빠르기", gx, gy - 22, 18, "#ffffff", "center")
end

-- relay (co-op, skewers): I brush sauce on the three skewers as fast as I can, then the partner flips them; three rounds
KIND.relay = { roles = duoRoles }
function KIND.relay.round(p, k, d)
    -- k.ord: the order the skewers are to be brushed in this round (numbered on the screen, shuffled every round); k.bad: wrong taps
    k.on = {}; k.ord = {}
    for i = 1, #d.rows do k.on[i] = false; k.ord[i] = i end
    shuffle(k.ord); k.oi = 1; k.bad = 0
    k.t0 = p.t; k.phase = "me"; k.at = nil; k.bot = nil
end
function KIND.relay.start(p, k, d) k.r = 0; k.flip = -9; KIND.relay.round(p, k, d) end
function KIND.relay.down(p, k, d, s, x, y)
    if k.phase ~= "me" or s.who == "pal" or x > W * .62 then return end
    local b, bd = nil, 70
    for i, ry in ipairs(d.rows) do local dd = abs(y - ry * H); if not k.on[i] and dd < bd then bd = dd; b = i end end
    if not b then return end
    if b ~= k.ord[k.oi] then k.bad = k.bad + 1; P.pop(p, x, y, "번호 순서대로!", "#ff8a78"); A.tone(180, .1, "square", .05); return end
    k.on[b] = true; k.oi = k.oi + 1; A.tone(420 + b * 60, .05); P.burst(p, W * .36, d.rows[b] * H, "#ffe37a", 4, 200)
    for i = 1, #d.rows do if not k.on[i] then return end end
    local tt = p.t - k.t0; local label = nil
    if k.bad > 0 then label = "순서를 헷갈렸어요" elseif tt <= 1.3 then label = "착착!" end
    P.mark(p, max(20, (tt <= 1.3 and 100 or (tt <= 1.9 and 85 or (tt <= 2.8 and 65 or 40))) - 15 * k.bad), W * .36, H * .26, "me", label)
    k.phase = "pal"; k.at = p.t; k.bot = p.t + rnd(.3, .75)
end
function KIND.relay.flipIt(p, k, d)
    if k.phase ~= "pal" then return end
    local rt = p.t - k.at; local label = nil
    if rt <= .5 then label = "휩!" end
    P.mark(p, rt <= .5 and 100 or (rt <= .9 and 80 or 60), zoneX("pal"), H * .36, "pal", label); k.flip = p.t; k.r = k.r + 1; p.hits = p.hits + 1
    if k.r >= d.n then k.phase = "end" else KIND.relay.round(p, k, d) end
end
function KIND.relay.move(p, k, d, s, x, y)
    if V.mode == "two" and s.who == "pal" and not s.used and s.y0 - y > 90 then s.used = true; KIND.relay.flipIt(p, k, d) end
end
function KIND.relay.tick(p, k, d, dt)
    if k.phase == "end" then if p.t - k.flip > .5 then P.endStep(p) end; return end
    if V.mode == "bot" and k.phase == "pal" and p.t >= k.bot then KIND.relay.flipIt(p, k, d) end
end
function KIND.relay.prog(p, k, d) return k.r .. " / " .. d.n end
function KIND.relay.draw(p, k, d)
    -- the flip squashes the skewers flat and back (no scaling in this kit: a shorter picture, stretched back to its width)
    local t = p.t; local a = t - k.flip; local sy = a < .3 and max(.06, abs(cos(a / .3 * pi))) or 1
    local cx = W * .36; local px = zoneX("pal") + 60; local on = k.phase == "pal"
    for i, ry in ipairs(d.rows) do
        local y = ry * H
        G.spr("skewer", cx, y, 40 * sy, false, 0, 1, nil, 1 / sy)
        for _, dx in ipairs({ -110, 0, 110 }) do G.spr(d.obj, cx + dx, y, d.size * sy, false, 0, 1, nil, 1 / sy) end
        if k.on[i] then G.ell(cx, y, 190, 40, "#ffe37a55")
        elseif k.phase == "me" then
            local nx = k.ord[k.oi] == i; local num = 1
            for n, r in ipairs(k.ord) do if r == i then num = n end end
            G.ringE(cx, y, 196, 46, nx and "#ffd84a" or "#ffffff")
            G.circ(cx - 236, y, nx and 30 or 24, nx and "#ffd84a" or "#fff3d6"); G.text(tostring(num), cx - 236, y + 2, nx and 34 or 26, "#3a2718", "center")
        end
    end
    G.circ(px, H * .55, on and (70 + 5 * sin(t * 10)) or 56, on and "#ffd84a" or "#0005"); G.arrow(2, px, H * .55, on and 64 or 46, on and "#3a2718" or "#ffffff88")
    local right = NET.panel ~= nil and A.onRight()
    local say = right and "친구가 양념을 바르는 중이에요" or "번호 순서대로 양념을 톡톡톡"
    if on then say = right and "지금! 위로 튕겨 뒤집어요" or (V.mode == "two" and "동료: 위로 튕겨 뒤집어요" or "동료가 뒤집어요") end
    G.text(say, W / 2, H * .9, 22, "#ffffff", "center")
end

-- whirl (co-op, stir-fry): each stirs round and round on their own side at the pace of the yellow dot; steadiness is what counts
KIND.whirl = { roles = duoRoles }
-- k.c0: the pace asked for right now; it drifts to a new pace (k.ct) every so often. k.lo/k.hi: the band around it
function KIND.whirl.start(p, k, d)
    k.w = { me = 0, pal = 0 }; k.acc = { me = 0, pal = 0 }; k.win = 0; k.n = 0; k.rot = 0; k.go = false; k.botW = 3; k.botAt = 0; k.last = {}
    k.c0 = (d.lo + d.hi) / 2; k.ct = k.c0; k.lo = d.lo; k.hi = d.hi; k.ga = 0
end
function KIND.whirl.cen(who) return who == "me" and W * .3 or W * .7, H * .54 end
function KIND.whirl.down(p, k, d, s, x, y)
    local cx, cy = KIND.whirl.cen(V.mode == "two" and s.who or "me"); s.a = math.atan(y - cy, x - cx); s.at = p.t; k.go = true
end
function KIND.whirl.move(p, k, d, s, x, y)
    if not s.a then return end
    local who = V.mode == "two" and s.who or "me"; local cx, cy = KIND.whirl.cen(who); local a = math.atan(y - cy, x - cx); local da = a - s.a
    if da > pi then da = da - 2 * pi elseif da < -pi then da = da + 2 * pi end
    k.w[who] = k.w[who] + (da / max(.008, p.t - s.at) - k.w[who]) * .35; s.a = a; s.at = p.t; k.last[who] = p.t
end
function KIND.whirl.tick(p, k, d, dt)
    local t = p.t
    if not k.go then if t > 1.2 then k.go = true else return end end
    -- a finger that stopped slows down (the bot partner's speed is set below instead)
    for _, who in ipairs({ "me", "pal" }) do if (who == "me" or V.mode == "two") and t - (k.last[who] or -9) > .12 then k.w[who] = k.w[who] * (.02 ^ dt) end end
    local hw = (d.hi - d.lo) / 2
    k.c0 = k.c0 + (k.ct - k.c0) * min(1, dt * 2.5); k.lo = k.c0 - hw; k.hi = k.c0 + hw; k.ga = k.ga + k.c0 * dt
    if V.mode == "bot" then
        if t >= k.botAt then k.botW = math.random() < .15 and rnd(.6, 1.4) or rnd(k.lo + .3, k.hi - .3); k.botAt = t + rnd(.6, 1.2) end
        k.w.pal = k.w.pal + (k.botW - k.w.pal) * min(1, dt * 6)
    end
    k.win = k.win + dt
    for _, who in ipairs({ "me", "pal" }) do local a = abs(k.w[who]); if a >= k.lo and a <= k.hi then k.acc[who] = k.acc[who] + dt end end
    k.rot = k.rot + (abs(k.w.me) + abs(k.w.pal)) * .5 * dt
    if k.win >= .6 then
        for _, who in ipairs({ "me", "pal" }) do
            local f = k.acc[who] / k.win; local a = abs(k.w[who]); local cx = KIND.whirl.cen(who); local label = nil
            if f < .5 then label = a < k.lo and "더 빨리 저어요" or "너무 빨라요" end
            P.mark(p, f >= .8 and 100 or (f >= .5 and 75 or (f >= .25 and 45 or 15)), cx, H * .26, who, label); k.acc[who] = 0
        end
        k.win = 0; k.n = k.n + 1
        if k.n % 2 == 0 then k.ct = rnd(2.5, 4.1) end -- a new pace every other mark: now a slow stir, now a quick one
        if k.n >= d.n then P.endStep(p) end
    end
end
function KIND.whirl.prog(p, k, d) return "볶기 " .. floor(k.n / d.n * 100 + .5) .. "%" end
function KIND.whirl.draw(p, k, d)
    local t = p.t; local ga = k.ga
    G.spr(d.obj, W / 2 + 46, H * .54, d.size)
    for i = 0, 3 do G.spr("mushroom", W / 2 + cos(k.rot + i * 1.57) * 80, H * .54 + sin(k.rot + i * 1.57) * 44, 70, false, k.rot * 40) end
    for _, who in ipairs({ "me", "pal" }) do
        local cx, cy = KIND.whirl.cen(who); local a = abs(k.w[who]); local good = a >= k.lo and a <= k.hi
        G.ring(cx, cy, 110, good and "#7be06a" or "#ffffffaa", true)
        G.circ(cx + cos(ga) * 110, cy + sin(ga) * 110, 14, "#ffd84a")
        G.gauge(cx - 80, cy + 142, 160, 18, { fill = min(1, a / 6), zones = { { k.lo / 6, k.hi / 6, "#7be06ad9" } }, at = min(1, a / 6) })
    end
    G.text("노란 점을 따라 둥글게 저어요", W / 2, H * .9, 22, "#ffffff", "center")
end

-- who/remote: a touch of the friend in a shared panel (it plays the friend's role and never moves the panel on)
function P.pointer(kind, x, y, id, who, remote)
    local p = V.panel; local d = p.d; local K = KIND[d.kind]
    if p.phase == "intro" then if kind == "down" and now - p.pt > .25 and not remote and not A.netHold() then p.phase = "play"; p.pt = now; A.netSay("play") end; return end
    if p.phase == "result" then if kind == "down" and now - p.pt > .35 and not remote and not A.netHold() then P.advance() end; return end
    if kind == "down" and now - p.pt < .25 then return end -- a tap meant for the start screen is not a play input
    if not remote then A.netInput(kind, x, y, id) end
    local s = p.ptrs[id]
    if kind == "down" then
        s = { who = who or (NET.panel and NET.panel.role) or ((V.mode == "two" and x > W / 2) and "pal" or "me"), x0 = x, y0 = y, x = x, y = y, lx = x, ly = y, t0 = p.t, path = { { x, y } }, remote = remote }
        p.ptrs[id] = s
        if s.who == "me" then p.px = x; p.py = y end
        if K.down then K.down(p, p.k, d, s, x, y) end
        return
    end
    if not s then return end
    if s.who == "me" then p.px = x; p.py = y end
    s.x = x; s.y = y
    if kind == "move" then
        s.path[#s.path + 1] = { x, y }; if #s.path > 40 then table.remove(s.path, 1) end
        if K.move then K.move(p, p.k, d, s, x, y) end
        s.lx = x; s.ly = y
    end
    if kind == "up" then
        p.ptrs[id] = nil
        if K.up and V.panel == p and p.phase == "play" then K.up(p, p.k, d, s, x, y) end
    end
end
function P.tick(dt)
    local p = V.panel; p.shake = p.shake * (.002 ^ dt); NETRNG.vis = 0
    if p.phase == "intro" then if now - p.pt > 1.5 and not A.netHold() then p.phase = "play"; p.pt = now; A.netSay("play") end; return end
    if p.phase == "result" then if now - p.pt > 1.5 and not A.netHold() then P.advance() end; return end
    if p.freeze > 0 then p.freeze = p.freeze - dt; return end
    p.t = p.t + dt
    -- a building game has a time limit: past it the step ends with nothing (the prototype's PASS_TIME)
    if p.pass and p.t > p.pass.time then p.marks = { { q = 0, who = "me" } }; P.endStep(p); A.say("시간이 다 됐어요"); return end
    local K = KIND[p.d.kind]; if K.tick then K.tick(p, p.k, p.d, dt) end
end
function P.draw()
    local p = V.panel; local d = p.d; local K = KIND[d.kind]; local duo = K.roles ~= nil
    G.full(d.bg)
    -- Whose half is whose (2026-12-01, user: "나와 친구가 어느쪽에서 플레이해야 하는지 명확하지 않아"): my half is clear
    -- with a yellow frame and a yellow name plate, the partner's is tinted blue; the start screen points at my half.
    -- (Two on one screen, V.mode "two" without a friend online, share both halves: nothing is marked as mine.)
    local right = A.onRight(); local own = duo and (NET.panel ~= nil or V.mode ~= "two")
    local partner = NET.panel and "친구" or (V.mode == "bot" and "수달 동료" or "옆 사람")
    if duo then G.rect(right and 0 or W / 2, 0, W / 2, H, "#2f6d8f22"); G.dash(W / 2, 110, W / 2, H, "#ffffff66", 4) end
    K.draw(p, p.k, d)
    if own then
        local x0 = right and W / 2 or 0
        G.rect(x0, 110, W / 2, 5, "#ffd84a"); G.rect(x0, H - 5, W / 2, 5, "#ffd84a"); G.rect(x0, 110, 5, H - 110, "#ffd84a"); G.rect(x0 + W / 2 - 5, 110, 5, H - 110, "#ffd84a")
    end
    local keep = {}
    for _, o in ipairs(p.shows) do
        local a = p.t - o.t
        if a < .7 then keep[#keep + 1] = o; G.spr(o.n, o.x, o.y - sin(min(1, a / .55) * pi) * 90, o.h * (1 + .25 * sin(min(1, a / .3) * pi)), o.flip, (o.flip and -1 or 1) * a * 40) end
    end
    p.shows = keep
    -- finger trail, tool in hand, particles, grade pop-ups
    for _, s in pairs(p.ptrs) do
        local n = #s.path
        -- (the friend's finger is not shown in the throwing game: it would give the aim and the pan away)
        if not (s.remote and d.kind == "toss") then for j = max(1, n - 5), n do G.circ(s.path[j][1], s.path[j][2], 6, "#ffffff55") end end
    end
    if d.tool and d.kind ~= "taps" and not duo and d.tool ~= "saw" and d.tool ~= "can" and held(p) then
        G.spr(d.tool, p.px + 50, p.py + 40, d.tool == "knife" and 260 or (d.tool == "skewer" and 40 or 180), false, d.tool == "axe" and 35 or 0)
    end
    keep = {}
    for _, f in ipairs(p.fx) do
        local a = p.t - f.t
        if a < .7 and #keep < 36 then
            keep[#keep + 1] = f
            local x, y = f.x + f.vx * a, f.y + f.vy * a + 700 * a * a
            G.alpha = 1 - a / .7
            if f.chip then G.spr("chip", x, y, 34 * f.r, false, a * 600) else G.circ(x, y, f.r, f.c) end
        end
    end
    p.fx = keep; G.alpha = 1
    keep = {}
    for _, o in ipairs(p.pops) do
        local a = p.t - o.t
        if a < .9 then
            keep[#keep + 1] = o
            local sc = a < .12 and .6 + a / .12 * .6 or 1.2 - min(.2, (a - .12) * 2)
            G.alpha = a > .6 and 1 - (a - .6) / .3 or 1
            G.outlined(o.txt, o.x, o.y - 70 - a * 50, (o.big and 46 or 34) * sc, o.c)
        end
    end
    p.pops = keep; G.alpha = 1
    if p.t - p.red < .3 then G.alpha = .28 * (1 - (p.t - p.red) / .3); G.rect(0, 0, W, H, "#ff3c28"); G.alpha = 1 end
    -- the ending's fireworks have no card at the top (2026-11-29 user: "엔딩에서 위에 보여지는 안내 UI는 없애줘"): the game
    -- says what to do at the bottom of the screen, and its finale writes the camp's title where the card stood
    if d.kind ~= "fw" then
        -- no "1 / 2" step count before the title (user 2026-11-27); the result card still names the next step
        -- 2026-12-13 (user: "위쪽에 표시되는 UI의 빈공간이 너무 많아"): the card is as wide as its words (it was 660 x 84
        -- whatever they were) and a little lower, with less room round the two lines
        local t1, t2 = d.title .. "  ·  " .. K.prog(p, p.k, d), A.hint(d) or ""
        local function tw(t, s) local _, a = t:gsub("[\1-\127]", ""); return (ulen(t) - a) * s + a * s * .56 end
        local cw = clamp(max(tw(t1, 26), tw(t2, 17)) + 48, 260, 900)
        G.rr(W / 2 - cw / 2, 16, cw, 68, "#fff3d6")
        G.text(t1, W / 2, 39, 26, "#3a2718", "center", cw)
        G.text(t2, W / 2, 66, 17, "#8a6540", "center", cw)
    end
    local function mine(who) local t = {}; for _, a in ipairs(p.marks) do if (who and a.who == who) or (not who and (V.mode ~= "bot" or a.who ~= "pal")) then t[#t + 1] = a.q end end; return t end
    if p.reward and p.phase == "play" then
        local cur = mine(); local sc = {}
        for _, v in ipairs(p.scores) do sc[#sc + 1] = v end
        if #cur > 0 then sc[#sc + 1] = avg(cur) end
        local Rw = p.reward(#sc > 0 and avg(sc) or 60, p.hits)
        G.pill(W - 290, 112, 270, 44, "#22382ce6"); G.icon(Rw.icon, W - 264, 134, 36); G.text((Rw.now or "지금") .. " " .. Rw.text, W - 240, 135, 20, "#fff3d6", "left", 220)
    end
    if p.pass and p.phase == "play" then
        local left = max(0, ceil(p.pass.time - p.t))
        G.pill(W - 330, 112, 310, 44, left <= 8 and "#b9472ae6" or "#22382ce6"); G.icon("hammer", W - 304, 134, 36); G.text("통과해야 지어져요 · " .. left .. "초", W - 280, 135, 20, "#fff3d6", "left", 260)
    end
    if duo then
        local r = K.roles(p, p.k, d)
        for i, a in ipairs({ { "cat", right and partner or "나", r[1], 150, "#fff3d6" }, { NET.panel and "cat" or "otter", right and "나" or partner, r[2], W - 150, "#cfeeff" } }) do
            local mine = own and (i == 2) == right
            G.pill(a[4] - 134, H - 64, 268, 52, mine and "#ffd84a" or "#22382ce6"); G.spr(a[1], a[4] - 104, H - 40, 50); G.text(a[2] .. " · " .. a[3], a[4] - 72, H - 37, 19, mine and "#3a2718" or a[5], "left", 200)
        end
    end
    if p.phase == "intro" then
        local top = d.kind == "fw" and 0 or 110
        G.rect(0, top, W, H - top, "#0008"); G.outlined(d.title, W / 2, H * .4, 64, "#fff3d6"); G.outlined(A.hint(d), W / 2, H * .52, 28, "#ffffff")
        if own then
            -- the start screen says which half is mine, with an arrow down onto it
            local mx, ox = right and W * .75 or W * .25, right and W * .25 or W * .75
            G.outlined("내 자리 · " .. (right and "오른쪽" or "왼쪽"), mx, 148, 40, "#ffd84a"); G.arrow(3, mx, 200 + sin(now * 7) * 6, 44, "#ffd84a")
            G.outlined(partner .. " 자리", ox, 148, 26, "#ffffffcc")
        end
        if duo then
            local r = K.roles(p, p.k, d); local pal = NET.panel and "친구" or "동료"
            G.outlined((right and pal or "나") .. "(왼쪽): " .. r[1] .. "   ·   " .. (right and "나" or pal) .. "(오른쪽): " .. r[2] .. ((d.kind == "toss" or d.kind == "fire") and "   (중간에 역할 교대)" or ""), W / 2, H * .62, 26, "#ffd84a")
            if NET.panel and NET.panel.state == "wait" then G.outlined("친구를 부르는 중…", W / 2, H * .7, 22, "#ffffff") end
            if A.isGuest() then G.outlined("친구가 시작하면 함께 시작해요", W / 2, H * .7, 22, "#ffffff") end
        end
        G.outlined("화면을 누르면 시작", W / 2, H * .76, 22, "#ffffffcc")
        local lv = CH.level > 0 and CH.level or S.star
        if p.hard then G.outlined("특선 · 난이도 " .. lv .. "단계보다 더 어려워요", W / 2, H * .84, 20, "#ffb347")
        elseif lv > 1 then G.outlined("난이도 " .. lv .. "단계" .. (CH.level > 0 and " · 치트로 고정" or " · 이웃이 늘수록 빨라져요"), W / 2, H * .84, 20, "#ffd84a") end
    end
    if p.phase == "result" then
        local word = GR(p.score); local a = min(1, (now - p.pt) * 6); local st = p.score >= 90 and 3 or (p.score >= 65 and 2 or (p.score >= 35 and 1 or 0))
        local Rw = (p.reward and p.i == #p.steps) and p.reward(avg(p.scores), p.hits) or nil
        G.rect(0, 0, W, H, "#0009")
        G.rr(W / 2 - 290 * a, H / 2 - 150, 580 * a, Rw and 370 or 280, "#fff3d6")
        if a >= 1 then
            G.text(d.title, W / 2, H / 2 - 108, 28, "#8a6540", "center")
            if p.pass then
                local okP = p.score >= p.pass.min
                G.text(okP and "통과!" or "통과하지 못했어요", W / 2, H / 2 - 50, 50, okP and "#3a2718" or "#b9472a", "center")
                if okP then G.shape("check", W / 2, H / 2 + 22, 60, 60, "#3fae3f") else G.line(W / 2 - 22, H / 2, W / 2 + 22, H / 2 + 44, "#e0452a", 10); G.line(W / 2 + 22, H / 2, W / 2 - 22, H / 2 + 44, "#e0452a", 10) end
            else
                G.text(floor(p.score + .5) .. "점 · " .. word, W / 2, H / 2 - 50, 56, "#3a2718", "center")
                G.stars(W / 2 - 70, H / 2 + 22, 60, st, 3, 70)
            end
            if duo then
                local function f(w) local m = mine(w); return #m > 0 and tostring(floor(avg(m) + .5)) or "–" end
                local team = mine("team")
                local pal = NET.panel and "친구 " or "동료 "
                G.text((right and pal or "나 ") .. f("me") .. "  ·  " .. (right and "나 " or pal) .. f("pal") .. (#team > 0 and ("  ·  호흡 " .. f("team")) or ""), W / 2, H / 2 + 80, 22, "#8a6540", "center")
            elseif p.pass and p.score < p.pass.min then G.text("자재와 돈은 그대로예요", W / 2, H / 2 + 80, 22, "#8a6540", "center")
            else G.text(p.i < #p.steps and ("다음: " .. STEPS[p.steps[p.i + 1]].title) or "완성!", W / 2, H / 2 + 80, 22, "#8a6540", "center") end
            if Rw then
                G.pill(W / 2 - 250, H / 2 + 108, 500, 62, "#f6e2b3"); G.icon(Rw.icon, W / 2 - 200, H / 2 + 139, 52)
                G.text(Rw.text, W / 2 - 160, H / 2 + 140, 34, "#3a2718", "left", 400); G.text(Rw.note, W / 2, H / 2 + 194, 17, "#8a6540", "center")
            end
        end
    end
    -- a panel that costs something (it has a quit handler) cannot be quit while the guide runs: its one try must count
    if p.phase == "play" and not (p.quit and A.guideOn()) then G.button(20, 22, 96, 44, "닫기", P.close, true, "ghost") end
    if A.cheatsShown() and p.phase ~= "result" then G.button(124, 22, 76, 44, "치트", A.cheatSheet, true, "dark", 0, 16) end
end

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
function A.spotAt(s) if R3 then return A.px(s.x, s.y, s.spot and 3.6 or 1.6) end; return s.x * W, s.y * H end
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
-- The wide land (single, multi): its trees, bushes and camp props come from the server once (V.land, FMRules Land).
-- kind -> { model, scale }. Wild trees and bushes are the engine's provided props (light enough to stand by the
-- hundred); the cherry tree, the flower bush and the camp props are this game's own models.
-- thing of the land -> { model, size } (the prototype's WILD3 / OBJ3; trees, bushes and rocks are the lighter copies)
-- 2026-11-29 (user: "그냥 모두 뾰족한 나무로 통일해줘"): both kinds of tree are drawn as the pine now (treeB was the round tree);
-- bake_scene.ps1 bakes the forest pieces the same way
-- (later the same day: "HF3D_farforest에 적용된 나무와 비슷하지만 퀄리티 있게 만들어서 뾰족한 나무를 대체해줘" — both kinds are the
-- two-ball tree now, HF3D_tree_round_lite as output/tools/models/make_trees.ps1 -Round twin makes it)
-- (and later still: three trees mixed — treeA the heap of leaf lumps, treeB the round cluster, treeC the pine)
local LANDMODEL = { treeA = { "tree_blob_lite", 2.6 }, treeB = { "tree_round_lite", 2.5 }, treeC = { "tree_pine_lite", 2.7 },
    -- the dressed forest (2026-11-29): a tree's kind with its shade (FMRules c) and the ground cover, as bake_scene.ps1 bakes them
    treeB1 = { "tree_round_d_lite", 2.5 }, treeB2 = { "tree_round_lite", 2.5 }, treeB3 = { "tree_round_l_lite", 2.5 }, treeB4 = { "tree_round_ao_lite", 2.5 }, treeB5 = { "tree_round_ay_lite", 2.5 },
    treeC1 = { "tree_pine_d_lite", 2.7 }, treeC2 = { "tree_pine_lite", 2.7 }, treeC3 = { "tree_pine_l_lite", 2.7 }, treeD2 = { "tree_birch_lite", 2.7 }, treeD3 = { "tree_birch_l_lite", 2.7 },
    coverBush = { "cover_bush_lite", 1.2 }, coverRock = { "cover_rock_lite", 1.1 }, coverMush = { "cover_mush_lite", 1.8 }, coverFlower = { "cover_flower_lite", 1.6 },
    -- the oak forest (2026-11-29): the oak, the young tree and the fern
    treeE2 = { "tree_oak_lite", 2.933 }, treeF2 = { "tree_sapling_lite", 2.267 }, coverFern = { "cover_fern_lite", 1.25 },
    -- the trails through the clearings: the 흙길 tile, laid a little above the ground like a painted path
    coverPath = { "tile_path", 1 }, sakuraB = { "tree_cherry", 2.5 }, sakuraC = { "tree_cherry", 2.5 },
    bush = { "bush_round_lite", 1 }, bushD = { "bush_round_lite", 1.25 }, bushL = { "bush_flower_lite", 1.35 },
    tent = { "tent", 1 }, rock1 = { "rock_big_lite", 1.3 }, rock2 = { "rock_group_lite", 1.3 }, rock3 = { "rock_big_lite", 1.8 }, sign = { "sign", .6 } }
-- (2026-11-29 user: the campfire ring, the lying logs and the woodpile that stood there from the start are gone; FMRules
-- landGone. Their models bigfire / woodpile stay for what the player builds.)
-- always there (prototype POSTS): the posts of the string lights round the hall. The prototype's lantern posts (LAMPS:
-- two by the kitchen, five along the guests' road) are gone with them (2026-11-29): lanterns are the player's to put down.
local POSTS = { { .262, .475 }, { .5, .44 }, { .762, .475 }, { .79, .79 }, { .245, .79 } }
local LAMPS = {}
-- the cove's far shore (prototype scenery): { model, X, Z (prototype ground units), turn, size }
local SCENERY = { { "cliff_waterfall", 26.8, 0, 90, 1 }, { "cliff_wall", 27.2, -7.5, 90, 1.1 }, { "cliff_wall", 27.2, 7.5, 90, 1.1 }, { "cliff_wall", 27.2, 14.6, 90, 1.1 },
    { "cliff_wall", 27.2, 21.7, 90, 1.1 }, { "cliff_wall", 27.2, 28.8, 90, 1.1 }, { "cliff_block", 25.8, -14.45, 90, 1.2 }, { "cliff_block", 25.8, 30.97, 90, 1.2 },
    { "sea_rocks", 17.5, -9, -34, 1 }, { "sea_rocks", 19.5, 10, -126, .8 }, { "sea_rocks", 21, 3.5, -229, .65 }, { "sea_rocks", 19, 22, -69, .9 } }
-- The forest stands as ready-made pieces, not a tree an Entity (output/tools/models/bake_scene.ps1 -Only forest): n = the
-- forest things of the land, chunks = pieces HF3D_fc_<i> in the Scene, of[land id] = the piece a thing is part of (0: none).
-- The trees round the land (HF3D_ring_<i>) are pieces of the same kind since 2026-11-29: they can be cleared too (of: numbered after the forest pieces).
local FOREST = { n = 444, chunks = 27, rings = 11, of = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,7,7,7,7,3,3,4,3,1,1,1,1,1,1,1,7,7,7,7,7,3,3,3,3,7,7,7,7,3,3,3,3,7,7,7,7,7,3,3,3,3,7,7,7,7,3,3,3,3,7,7,7,7,7,3,3,3,3,7,7,7,7,3,3,3,3,7,7,7,7,7,6,6,6,6,2,2,2,2,2,7,7,7,7,6,6,6,6,2,2,2,2,2,2,7,7,7,7,7,6,6,6,6,2,2,2,2,2,2,7,7,7,7,6,6,6,6,2,2,2,2,2,2,7,7,7,7,7,6,6,6,6,2,2,2,2,2,7,7,7,7,7,4,4,4,4,1,1,1,1,1,1,7,7,7,7,4,4,4,4,1,1,1,1,1,1,1,7,7,7,7,7,4,4,4,4,1,1,1,5,5,5,5,5,5,1,5,7,7,7,7,4,4,4,4,5,5,5,5,5,5,5,5,5,5,5,7,7,7,7,7,4,4,4,4,5,5,5,5,5,5,5,5,5,5,5,2,5,7,2,1,5,4,7,7,5,7,1,6,2,7,7,6,5,7,7,7,7,4,6,6,7,7,1,7,3,5,5,3,7,5,7,5,4,7,1,7,2,3,7,7,7,7,5,1,3,7,5,7,7,2,1,7,4,4,4,7,5,3,7,7,6,3,7,7,7,7,5,7,5,7,2,2,2,1,7,7,1,7,2,1,7,7,7,2,2,6,7,2,2,7,7,7,5,7,1,7,6,4,7,7,2,4,6,2,7,2,5,6,5,3,4,2,1,7,4,7,4,4,2,7,3,7,7,7,3,5,5,3,1,6,4,3,3,7,2,7,3,6,4,5,5,1,3,6,2,3,5,1,2,3,7,1,7,1,3,7,1,7,6,7,7,7,7,7,7,4,7,2,1,2,6,4,6,2,5,2,7,6,7,3,7,7,3,5,5,5,1,2,6,5,4,6,7,7,6,1,2,7,1,3,6,4,1,4,7,3,3,3,7,3,5,7,3} }
local BULBS = {{0.2884,0.4711,2.34},{0.3149,0.4672,2.22},{0.3413,0.4633,2.14},{0.3678,0.4594,2.1},{0.3942,0.4556,2.1},{0.4207,0.4517,2.14},{0.4471,0.4478,2.22},{0.4736,0.4439,2.34},{0.5291,0.4439,2.34},{0.5582,0.4478,2.22},{0.5873,0.4517,2.14},{0.6164,0.4556,2.1},{0.6456,0.4594,2.1},{0.6747,0.4633,2.14},{0.7038,0.4672,2.22},{0.7329,0.4711,2.34},{0.3056,0.79,2.34},{0.3661,0.79,2.22},{0.4267,0.79,2.14},{0.4872,0.79,2.1},{0.5478,0.79,2.1},{0.6083,0.79,2.14},{0.6689,0.79,2.22},{0.7294,0.79,2.34},}
-- how strongly a thing glows in the evening (prototype GLOW3, as one pool of light on the ground)
local GLOWS = { lantern = 1, starlamp = 1, streetlight = 1, stonelamp = .8, lights = .7, glowmush = .8, campfire = 1.4, bigfire = 1.7, oven = 1, lighthouse = 1.4, smithy = .9, stage = .8, dock = .6, bench = .5 }
-- where a light shines from (2026-11-29 user: "조명이 배치되면 밤에 불이 들어오게"): the prototype's GLOW3, a glowing point
-- at the lamp's head besides the pool on the ground. { across, height, along (model units, before its turn), strength,
-- flickers }. The heads are set for this game's models (brass lantern 1.2 tall, round street light 2.4, string of bulbs
-- on two posts 2.8, oil stove 1.2) where they differ from the prototype's.
-- (등불 / post_lantern: its big red lantern sits low on the stone base, not hanging from the post as in the prototype.)
-- The sixth value: how far toward the camera the glow stands (default .3), out past a lamp's own opaque glass.
local HEADS = { lantern = { { 0, .75, 0, 1, false, .75 } }, starlamp = { { 0, .62, 0, 1 } }, streetlight = { { 0, 2.15, 0, 1 } }, stonelamp = { { 0, .9, 0, .8 } },
    lights = { { -.8, 2.3, 0, .6 }, { 0, 2.2, 0, .6 }, { .8, 2.3, 0, .6 } }, glowmush = { { 0, .55, 0, .8, true } },
    campfire = { { 0, .6, 0, 1.4, true } }, bigfire = { { 0, .8, 0, 1.7, true } } }
-- the flames of a fire put down (2026-11-29 user: "모닥불이 배치됐을 땐 불타는 애님"): fx_flame (two crossed upright quads)
-- on the logs, each flickering by its own phase. { across, along, size } in units of the fire model's size.
local FLAMES = { { 0, 0, 1 }, { -.2, .12, .72 }, { .18, -.12, .78 }, { .05, .2, .6 } }
local FIREMODEL = { campfire = .74, bigfire = 1 }
local FOOT0 = { dec = { .032, .04 }, table = { .06, .05 }, bld = { .085, .1 } }
-- how high each kind of ground tile lies (the prototype's ORDER: plot, sand, path, stonepath, grass, flowers, each kind a
-- layer above the one before; .006 apart, above the ground at 0). Glows, rings and placing marks stand above them all.
-- (풀숲 / grass is a pile of leaves standing on the ground since 2026-11-29, not a tile)
local GROUNDH = { plot = .006, sand = .012, path = .018, stonepath = .024, flowers = .036 }
function A.footOf(t) local F = C.foot or FOOT0; if t == nil or t == "table" then return F.table end; if C.dec and C.dec[t] then return F.dec end; return F.bld end
-- the wide land: Single after its ending (the expansion, S.ext; 2026-11-28). Before it, and in Multi, the one-screen camp.
function A.wide() return V.gm == "single" or V.gm == "multi" end; function A.freeCam() return A.wide() end
-- Until the ending has been seen nothing is built, cleared or decorated, except tables and the gathering buildings of an
-- ingredient with no spot of its own (FMRules locked, 2026-11-29). t: what is to be put down; none: clearing.
function A.locked(t) if not S or S.ext then return false end; if t == "table" or (t and C.dec and C.dec[t] and C.dec[t].gem) then return false end; local b = t and C.bld and C.bld[t]; return not (b and b.node and C.nodeMax and C.nodeMax[b.node] == nil) end
-- (older note on the camera)   -- Single looks around freely from the start (2026-11-29 user: "single 모드에서 카메라 변환은 가능하게"): drag, zoom out and the view following the cat, with the wide land's limits; Multi keeps the one-screen view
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
        whole = {}; for c = 1, FOREST.chunks + FOREST.rings do whole[c] = true end
        for k in pairs(S and S.cut or {}) do local c = FOREST.of[tonumber(k)]; if c and c > 0 then whole[c] = false end end
    end
    -- Quick / Duo: the one-screen camp stands in the same forest (the prototype's freshV2 land round its base). Nothing is
    -- cut there, so every piece stands; the camp's own props are not part of the pieces.
    local quick = V.land ~= nil and S ~= nil and not A.wide()
    -- the trees round the land are pieces too (HF3D_ring_<i>, numbered after the forest's in FOREST.of) since they can be
    -- cleared (2026-11-29); where this camp has no such forest they simply stand
    if R3 and R3.Show then
        for c = 1, FOREST.chunks do R3.Show("HF3D_fc_" .. c, quick or (whole ~= nil and whole[c] == true)) end
        for c = 1, FOREST.rings do R3.Show("HF3D_ring_" .. c, whole == nil or whole[FOREST.chunks + c] == true) end
    end
    return whole
end
-- what stands in the camp this frame, for the 3D view (FMView3D Sync)
-- ground cover of a clearing (FMRules: cover = 0) under a building, a decoration or a table is left out
function A.coverUnder(o)
    for _, p in ipairs(S.placed or {}) do if abs(p.x - o.x) < .07 and abs(p.y - o.y) < .08 then return true end end
    for _, t in ipairs(S.tables or {}) do if abs(t.x - o.x) < .06 and abs(t.y - o.y) < .07 then return true end end
    return false
end
-- how far to draw o off its spot so it does not stand inside other (in land units; eased, so it slides aside)
A.CAT_S, A.GUEST_S = 1.25, 1.05   -- Chibi cat 1.68 high -> 2.1 like the old cat; the penguin rig about 1.8
A.GAIT = 7   -- units a second at which the penguin's own run looks right at its own speed
-- Meshy neighbours (2026-12-11): ids and model scales (rigged at 1.9 m in Meshy; tuned on the FM_Demo_nb row)
A.NB_MESHY = { "bear", "raccoon", "owl", "cat", "fox", "squirrel" }
A.NB_S = { bear = 1.1, raccoon = .6, owl = 1.3, cat = .6, fox = .6, squirrel = .6, rabbit = 1.3, otter = 1.3 }
-- in the camp (FMRules nb: a zone's neighbour, nbm) the same scales times NB_CAMP, so that a neighbour stands about as tall as the cat
A.NB_CAMP = 2.4
-- each neighbour's yard (2026-12-12, user: "각 이웃들의 집을 예쁘게 꾸며줘, 그리고 주민들만의 특색이 있도록 집을 구성해줘"):
-- { model, dx, dy, scale, yaw, h } round its house; dx runs away from the side the neighbour stands on, dy toward the
-- camera (the house's front is at about dy .1). Mostly provided AssetBox props (Environment/Props, sources under
-- HF3D_Sources), with a few of the camp's own models (woodpile, dryrack, lanterns).
-- NB_YARD_S: every scale (and stacking height) times this; 1 looked too small beside the house on the first look
A.NB_YARD_S = 1.4
-- each neighbour's round of its yard (2026-12-12, user: "이웃이 가만히 있지 말고, 주변을 패트롤하면서 자신만의 행동을
-- 하게 해줘"; same day: "각자 다른 행동을 하게 하고, 각 캐릭터마다 3가지 정도의 패턴으로 나눠줘"). Every neighbour has
-- three patterns of its own, A.NB_PATTERNS[nbm] = { { name, walk, speed, stops }, ... }; a pattern's stops are
-- { dx, dy, anim, seconds, tx, ty } in the yard's own terms (A.NB_YARD: dx away from the neighbour's side, dy toward the
-- camera): it walks (walk, or Walk; speed times NB_WALK land units a second) from stop to stop and at each stop plays
-- anim for the seconds, facing the yard thing at tx, ty (or the camera without one). A stop of 0 seconds is a corner of
-- the walk, so that it goes round the front of its house, never through it. Every pattern starts at the home spot
-- (NB_HOME) and walks back to it at the end; then the next pattern is picked (never the same twice in a row).
-- The moves are the Pspsps humanoid states of the cat's controller (HF3D_Cat), and no two neighbours share a pattern.
A.NB_WALK = .045
do   -- (its helpers stay inside: the chunk is near Lua's limit of locals)
local H = { -.06, .15 }
A.NB_HOME = H
local function at(x, y, anim, sec, tx, ty) return { x, y, anim, sec, tx, ty } end
local function pass(x, y) return { x, y, nil, 0 } end
A.NB_PATTERNS = {
    raccoon = {   -- the merchant
        { name = "장사", stops = { at(H[1], H[2], "IdleB", 2), pass(0, .21), at(.15, .09, "Hi", 3), at(.15, .09, "MakeB", 3, .15, .02), at(.06, .22, "Bow", 2), pass(.03, .23) } },
        { name = "물건 들이기", stops = { at(H[1], H[2], "Idle02", 2), at(-.12, .1, "DigC", 2.5, -.11, .03), pass(0, .21), at(.06, .22, "DigB", 3, .1, .16), at(.15, .09, "MakeA", 2.5, .15, .02), pass(.03, .23) } },
        { name = "손님 마중", stops = { at(H[1], H[2], "IdleA", 1.5), at(0, .3, "Hi", 3), at(0, .3, "Bow", 2), at(.15, .09, "Yes", 2.5, .15, .02), pass(.03, .23) } } },
    squirrel = {   -- the guide: quick on its feet
        { name = "길 안내", walk = "Run", speed = 1.8, stops = { at(H[1], H[2], "Alert", 2), pass(0, .21), at(.15, .21, "Hi", 3, .11, .15), at(0, .31, "Alert", 2.5), at(0, .31, "Yes", 1.5) } },
        { name = "도토리 모으기", stops = { at(H[1], H[2], "IdleC", 1.5), at(-.12, .11, "DigC", 3, -.11, .05), at(-.12, .11, "Quadruped_Eating", 3), at(-.12, .11, "Jump", 1.5) } },
        { name = "소포 배달", walk = "Run", speed = 1.8, stops = { at(H[1], H[2], "IdleA", 1.5), pass(0, .21), at(.15, .09, "DigB", 3, .13, .03), at(.04, .22, "MakeB", 2.5, .04, .15), at(.04, .22, "Victory", 2) } } },
    bear = {   -- the woodcutter: slow and heavy
        { name = "장작 패기", speed = .8, stops = { at(H[1], H[2], "IdleA", 2), pass(0, .21), at(.14, .11, "ATK1", 2.5, .14, .03), at(.14, .11, "ATK2", 2.5, .14, .03), at(.14, .11, "Tired", 3), pass(.05, .23) } },
        { name = "도구 손질", speed = .8, stops = { at(H[1], H[2], "IdleB", 1.5), at(-.12, .1, "MakeA", 3, -.11, .03), at(-.12, .1, "MakeB", 2.5, -.11, .03), pass(0, .21), at(.05, .22, "DigB", 2.5, .09, .16) } },
        { name = "낮잠", speed = .8, stops = { at(H[1], H[2], "Tired", 2), at(0, .28, "Sit", 3), at(0, .28, "Sleep", 5), at(0, .28, "IdleC", 2) } } },
    otter = {   -- the spring keeper
        { name = "물 긷기", stops = { at(H[1], H[2], "IdleA", 1.5), pass(0, .22), at(.08, .23, "DigA", 3, .08, .17), at(.18, .11, "MakeA", 3, .2, .04), pass(.04, .23) } },
        -- its house's own pond lies on the yard's far side, at the front corner (house_otter); the stops round it moved out
        -- with the house when it was drawn bigger (2026-12-12, A.NB_HOUSE_SZ.otter)
        { name = "물놀이", speed = 1.3, stops = { at(H[1], H[2], "Cute1", 2), pass(0, .22), pass(.17, .13), at(.13, .02, "Swiming", 4), at(.17, .12, "Jump", 1.5), pass(.04, .23) } },
        { name = "생선 말리며 쉬기", stops = { at(H[1], H[2], "IdleB", 1.5), at(-.15, .11, "MakeB", 2.5, -.13, .03), at(-.15, .13, "Quadruped_Chiling", 4), at(-.15, .13, "Victory", 2) } } },
    owl = {   -- the lighthouse keeper
        { name = "등불 돌보기", stops = { at(H[1], H[2], "IdleA", 1.5), at(-.14, .1, "MakeA", 3, -.13, -.02), pass(0, .22), at(.01, .23, "MakeB", 2.5, .04, .17), at(.07, .21, "Victory", 2, .1, .15), pass(.04, .23) } },
        { name = "망보기", speed = .7, stops = { at(H[1], H[2], "Alert", 2), at(0, .31, "Idle03", 3), at(0, .31, "Shoot", 2.5), at(0, .31, "Alert", 2) } },
        { name = "버섯 따기", stops = { at(H[1], H[2], "IdleC", 1.5), pass(0, .22), at(.14, .1, "DigC", 3, .13, .03), at(.14, .1, "DigA", 2, .13, .03), at(.14, .1, "Cute1", 2), pass(.04, .23) } } },
    rabbit = {   -- the farmer
        { name = "밭 갈기", stops = { at(H[1], H[2], "IdleA", 1.5), pass(0, .22), at(.23, .1, "DigA", 3, .15, .05), at(.23, .01, "DigC", 3, .15, .02), at(.23, .01, "DigB", 2.5, .15, .02), pass(.1, .24) } },
        { name = "꽃밭 물 주기", stops = { at(H[1], H[2], "IdleB", 1.5), at(-.12, .1, "DigB", 2, -.11, .03), pass(0, .22), at(.08, .23, "MakeA", 3, .07, .17), at(.08, .23, "Yes", 1.5) } },
        { name = "당근 간식", walk = "Run", speed = 1.6, stops = { at(H[1], H[2], "Cute1", 2), pass(0, .22), at(.23, .1, "Quadruped_Eating", 3.5, .15, .05), at(.1, .24, "Jump", 1.5), at(0, .3, "Jump", 1.5) } } },
    cat = {   -- the cook
        { name = "요리", stops = { at(H[1], H[2], "IdleA", 1.5), at(-.12, .1, "MakeA", 2, -.11, .03), pass(0, .22), at(.11, .23, "MakeB", 3.5, .11, .16), at(.16, .19, "Sit", 3), at(.05, .24, "Victory", 2) } },
        { name = "식빵 굽기", stops = { at(H[1], H[2], "Idle02", 1.5), at(0, .26, "Quadruped_Idle", 4), at(0, .26, "Quadruped_Chiling", 3), at(0, .26, "Cute1", 2) } },
        { name = "낮잠과 화분", stops = { at(H[1], H[2], "Tired", 1.5), pass(0, .22), at(.16, .19, "Sleep", 5), at(.14, .09, "DigA", 2, .13, .03), pass(.05, .24) } } },
    fox = {   -- the herbalist (the prototype's musician)
        { name = "공연", stops = { at(H[1], H[2], "IdleA", 1.5), at(0, .28, "Victory", 3), at(0, .28, "Cute1", 2), at(0, .28, "Bow", 2) } },
        { name = "약초 캐기", walk = "Quadruped_Walk", speed = .7, stops = { at(H[1], H[2], "Alert", 1.5), at(-.12, .12, "DigC", 3, -.11, .05), pass(0, .22), at(.07, .21, "DigA", 3, .1, .15), pass(.04, .23) } },
        { name = "약 달이기", stops = { at(H[1], H[2], "IdleB", 1.5), pass(0, .22), at(.15, .11, "MakeB", 3, .14, .04), at(.15, .11, "MakeA", 2, .14, .04), at(.15, .11, "Worship", 2.5), pass(.04, .23) } } } }
-- a pattern's legs (each walk and the stop it leads to), worked out once: the last leg walks back home
local function nbLegs(p)
    if p.legs then return p.legs, p.T end
    local legs, T, v = {}, 0, A.NB_WALK * (p.speed or 1) * 32
    local st = p.stops
    for i = 1, #st + 1 do
        local s = st[i] or { H[1], H[2], nil, 0 }
        local q = st[i - 1] or st[#st]
        if i == 1 then q = s end   -- a pattern begins standing at home
        local w = math.sqrt(((s[1] - q[1]) * 32) ^ 2 + ((s[2] - q[2]) * 23.5) ^ 2) / v
        legs[i] = { p = q, s = s, w = w, at = T }; T = T + w + s[4]
    end
    p.legs, p.T = legs, T
    return legs, T
end
-- the pattern a neighbour plays after its k-th: picked from k and the neighbour's seed, never the one just played
local function nbPick(k, seed, prev)
    local r = floor(((math.sin(k * 12.9898 + seed * 78.233) * 43758.5453) % 1) * 3) + 1
    if r == prev then r = r % 3 + 1 end
    return r
end
-- where neighbour nbm (key: its own) is at time t: x, y (yard terms), the state, whether it walks, then the way it walks
-- (dx, dy) or the yard thing it faces (tx, ty), and the name of the pattern it is in
function A.nbRound(nbm, t, key, seed)
    local ps = A.NB_PATTERNS[nbm]; if not ps then return H[1], H[2], "IdleA", false end
    V.nbPat = V.nbPat or {}
    local c = V.nbPat[key]
    if not c or t < c.start then c = { k = 1, p = nbPick(1, seed, 0) }; c.start = t - (seed * 3.7) % select(2, nbLegs(ps[c.p])); V.nbPat[key] = c end
    while true do
        local _, T = nbLegs(ps[c.p])
        if t < c.start + T then break end
        c.start = c.start + T; c.k = c.k + 1; c.p = nbPick(c.k, seed, c.p)
    end
    local p = ps[c.p]; local legs = nbLegs(p); local k = t - c.start
    for _, l in ipairs(legs) do
        if k < l.at + l.w then
            local a = (k - l.at) / max(l.w, 1e-6)
            return l.p[1] + (l.s[1] - l.p[1]) * a, l.p[2] + (l.s[2] - l.p[2]) * a, p.walk or "Walk", true, l.s[1] - l.p[1], l.s[2] - l.p[2], p.name
        end
        if k < l.at + l.w + l.s[4] then return l.s[1], l.s[2], l.s[3] or "IdleA", false, l.s[5], l.s[6], p.name end
    end
    return H[1], H[2], "IdleA", false, nil, nil, p.name
end
end
-- ---- the characters' small talk (2026-12-24, user: "캐릭터를 누르면 ... 작고 귀엽게 웅얼거리는 목소리도", "서로 마주치면
-- 대화하거나 행동으로 반응하게", "손님들이 테이블에 앉아 수다를 떠는 모습 ... 말풍선은 작고 반투명하게"). A tapped character, or two
-- who meet, get a small bubble, a gesture (an Animator state; the penguins, whose rig has none, hop) and a mumbling voice.
-- Everything here is for the eye and the ear of this client only: nothing goes to the server.
--   V.acts[key] = { at, till, text, off (the bubble is gone), anim, fx, fy (whom it looks at), who (its kind), vol }
--   keys and kinds: cat, pal, p<id> (a friend), nbf<zone> (a neighbour, kind = its animal), g<id> and g<id>b (a guest and
--   the friend it came with, kind "guest")
do
-- the voices (Audio/SFX/HF_Voice_1..4, made by output/tools/sfx/make_voice.pl; Scene sources CR_Voice_1..4): the kind's pitch
local PITCH = { cat = 1.12, pal = 1.24, friend = 1.05, guest = 1.3, bear = .7, raccoon = .95, owl = .84, squirrel = 1.5, otter = 1.08, rabbit = 1.4, fox = 1 }
local POKE = {
    cat = { "야옹?", "불렀어요?", "오늘도 힘내요!", "냠냠, 배고파요", "좋은 냄새~", "꼬리가 간질간질", "신메뉴 고민 중…", "낮잠 자고 싶다", "앞치마 어때요?", "불 조절이 중요해요", "오늘은 뭘 캘까?", "설거지는 내일…" },
    pal = { "같이 해요!", "저도 할래요", "헤헤", "호흡이 척척!", "제가 도울게요", "쉬는 시간은요?" }, friend = { "반가워요!", "같이 놀아요", "안녕!", "캠핑장 예쁘다!", "뭐 도와줄까?" },
    guest = { "메뉴가 뭐예요?", "배고파요~", "여기 좋다!", "두근두근", "맛있겠다!", "멀리서 왔어요", "별점 다섯 개!", "사진 찍을래요", "추천 메뉴는요?", "발이 시려요" },
    bear = { "으음… 졸려요", "나무는 맡겨요", "꿀 있어요?", "겨울잠은 언제…", "이 의자 튼튼하죠?", "장작 더 필요해요?", "벌은 무서워요" }, raccoon = { "싸게 드릴게요!", "좋은 물건 있어요", "흥정은 사절~", "이건 비매품!", "손은 꼭 씻어요", "반짝이는 게 좋아", "단골 할인 중!" },
    owl = { "부엉… 밤이 좋아요", "불빛 조심해요", "별이 많네요", "책 한 권 빌려줄까요?", "저 별은 국자자리", "밤참 있어요?", "고개가 휙~" },
    squirrel = { "도토리!", "바쁘다 바빠!", "길 알려줄까요?", "어디 묻었더라…", "꼬리가 이불이에요", "지름길 알아요!", "하나만 더 먹고!" }, otter = { "물 시원해요!", "생선 먹을래요?", "첨벙첨벙", "이 조개 제 보물", "배영 볼래요?", "물수제비 다섯 번!", "손잡고 잘래요" },
    rabbit = { "당근 줄까요?", "깡충!", "밭이 잘 컸어요", "비가 와야 할 텐데", "흙이 보들보들", "귀가 쫑긋!", "수확은 뿌듯해" }, fox = { "약초 향 좋죠?", "한 곡 할까요?", "후후", "버섯은 조심해요", "차 한 잔 어때요?", "비밀 하나 알려줄까?", "노을이 예뻐요" } }
-- (2026-12-24 later, user: "상호작용 대사를 좀 더 늘려도 될거같아. (대화 주제 추천)": the weather, food, the sea and the forest, small
-- plans, dreams, jokes; DUO = what two certain neighbours, or one with the cat, have to say to each other; NIGHT and DAY
-- lines are said only then)
local GREET = { { "안녕!", "안녕~!" }, { "날씨 좋다!", "그러게요!" }, { "어디 가요?", "산책이요~" }, { "밥 먹었어요?", "아직이요!" }, { "또 만났네!", "반가워요!" }, { "오늘 바빠요?", "조금요, 헤헤" },
    { "좋은 꿈 꿨어요?", "하늘을 날았어요!" }, { "바다 보러 갈래요?", "좋아요, 노을 질 때!" }, { "제일 좋아하는 음식은?", "당연히 조개구이!" }, { "꽃이 피었던데요?", "어디요? 보러 가요!" }, { "가위바위보!", "이겼다~!" },
    { "새 노래 들었어요?", "흥얼흥얼 중이에요" }, { "저 구름 물고기 같죠?", "저는 빵 같은데요?" }, { "주말에 뭐 해요?", "낮잠이요!" }, { "이거 비밀인데…", "쉿, 들을게요" }, { "신발 새로 샀어요?", "티 나요? 헤헤" } }
local DAY = { { "아침 이슬 봤어요?", "반짝반짝했어요" }, { "햇살이 따뜻해요", "빨래 널기 딱이에요" }, { "나비 따라왔어요", "저기로 갔어요!" }, { "오늘 재료 싱싱해요?", "방금 캔 거예요!" } }
local NIGHT = { { "별똥별이다!", "소원 빌었어요?" }, { "불멍하러 갈래요?", "담요 챙길게요" }, { "귀뚜라미 소리 좋다", "자장가 같아요" }, { "달이 둥글네요", "호떡 같아요!" } }
local DUO = {
    otter_rabbit = { { "밭에 물 줄까요?", "딱 필요했어요!" }, { "당근 배 띄워 볼래요?", "가라앉을걸요?" } }, bear_squirrel = { { "도토리 좀 나눠요", "하나만이에요!" }, { "나무 위 어때요?", "바람이 시원해요" } },
    fox_owl = { { "밤 산책 갈래요?", "제가 길을 볼게요" }, { "새 노래 만들었어요", "밤에 들려줘요" } }, bear_rabbit = { { "텃밭 울타리 고쳤어요", "역시 든든해요!" } }, raccoon_squirrel = { { "이 지도 얼마예요?", "도토리 백 개!" } },
    otter_raccoon = { { "반짝이는 조개 살래요?", "얼마면 돼요?" } }, fox_rabbit = { { "이 풀 먹어도 돼요?", "그건 상추예요…" } }, bear_owl = { { "안 자고 뭐 해요?", "이제 일어났는데요?" } }, cat_otter = { { "오늘 물때 어때요?", "조개가 가득해요!" } },
    bear_cat = { { "꿀 넣은 요리 돼요?", "메뉴에 넣어 볼게요!" } }, cat_rabbit = { { "당근 잘 받았어요!", "맛있게 써 줘요~" } }, cat_fox = { { "비법 소스가 뭐예요?", "허브 한 줌이요" } }, cat_owl = { { "야식 드실래요?", "그 말 기다렸어요" } },
    cat_raccoon = { { "외상 돼요?", "안 돼요~" } }, cat_squirrel = { { "손님 길 안내 고마워요", "지름길로 모셨어요!" } }, raccoon_rabbit = { { "당근 도매로 줘요", "흥정은 사절~" } }, fox_otter = { { "물가 약초 봤어요?", "제 베개 옆에요!" } } }
local GUESTS = { { "여기 맞지?", "응, 여기야!" }, { "빨리 가자!", "같이 가~" }, { "냄새 좋다~", "배고파!" }, { "줄 서자!", "내가 먼저!" }, { "예약했어?", "아니, 뛰어!" }, { "지난번 그 집이야", "그 맛집!" }, { "나 뭐 먹지?", "둘 다 시키자" }, { "발밑 조심!", "미끄덩~" } }
local WELCOME = { { "어서 와요!", "안녕하세요!" }, { "반가워요!", "잘 먹을게요!" }, { "조심히 와요~", "네!" }, { "오늘은 뭐가 좋아요?", "추천해 주세요!" }, { "멀리서 왔어요?", "바다 건너서요!" }, { "따뜻한 자리 있어요", "불 옆이 좋아요!" } }
local TABLE = { "뭐 시켰어?", "맛있겠다", "여기 예쁘다", "불멍 최고", "배고파~", "또 오자!", "ㅋㅋㅋ", "진짜?", "별 봐봐!", "하나 더?", "따뜻해~", "그랬어?", "맞아 맞아", "한 입만!", "내 거야~", "사진 찍자", "국물이 끝내줘", "다음엔 뭐 먹지?", "생일 축하해!", "비밀 지켜 줘", "그래서 어떻게 됐어?", "얼음낚시 갈래?", "배부르다~", "디저트 있대!", "사장님 귀여워", "여기 살고 싶다" }
local HAND = { "Hi", "Cute1", "Yes", "Victory", "Jump" }
local function any(t) return t[math.random(#t)] end
local function gap2(a, b) local x, y = (a.x - b.x) * 32, (a.y - b.y) * 23.5; return x * x + y * y end
function A.acting(key) local a = V.acts and V.acts[key]; if a and now < a.till then return a end end
function A.mumble(who, vol)
    if not V.sound or (V.sfxK or 1) <= 0 or now - (V.mumAt or -9) < .16 then return false end
    V.mumI = (V.mumI or 0) % 4 + 1
    local src = A.source("CR_Voice_" .. V.mumI); if not src then return false end
    V.mumAt = now
    pcall(function() src.pitch = clamp((PITCH[who] or 1.1) * (.95 + math.random() * .1), .4, 2.6); src.volume = clamp(.5 * (vol or 1) * (V.sfxK or 1), .02, 1); src:Play() end)
    return true
end
-- somebody (one of A.folk) says text after wait seconds; to: whom it looks at from now on (none: the camera, when poked)
function A.act(p, text, anim, wait, to, vol)
    V.acts = V.acts or {}
    local at = now + (wait or 0); local off = at + 1.3 + ulen(text) * .09
    V.acts[p.key] = { at = at, off = off, till = off + .25, text = text, anim = anim, fx = to and to.x, fy = to and to.y, cam = to == nil, who = p.who, vol = vol }
    return off + .25
end
-- a guest that came with a friend: everyone of the peak's party, and one in three of the others. The friend sits on the
-- table's other stool; it orders nothing of its own (one table = one order, as before)
function A.duoGuest(g) return g.party ~= nil or (g.id % 3 == 0 and not A.guideOn()) end
-- who is in the camp now: { key, who, x, y, h (height of the head), mv (walks), seat, g }
function A.folk()
    if V.folkAt == now and V.folkL then return V.folkL end
    local t = { { key = "cat", who = "cat", x = cat.x, y = cat.y, h = 2.25, mv = cat.path ~= nil } }
    if A.coop() and not A.online() then t[2] = { key = "pal", who = "pal", x = pal.x + (pal.sx or 0), y = pal.y + (pal.sy or 0), h = 1.95, mv = cat.path ~= nil } end
    for id, o in pairs(peers) do t[#t + 1] = { key = "p" .. tostring(id), who = "friend", x = o.x + (o.sx or 0), y = o.y + (o.sy or 0), h = 2.25, mv = o.walking == true } end
    for key, o in pairs(V.nbAt or {}) do if S.nb and S.nb[o.id] then t[#t + 1] = { key = key, who = o.nbm, x = o.x, y = o.y, h = 2.2, mv = o.mv, nb = o.id, busy = V.visits and V.visits[key] and V.visits[key].work } end end
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v and g.state ~= "leave" then
            local seat = g.state ~= "walk"
            t[#t + 1] = { key = "g" .. g.id, who = "guest", x = v.x, y = v.y, h = 2.1, mv = not seat, seat = seat, g = g }
            if v.b then t[#t + 1] = { key = "g" .. g.id .. "b", who = "guest", x = v.b.x, y = v.b.y, h = 2.1, mv = not seat, seat = seat, g = g, pal = true } end
        end
    end
    V.folkAt, V.folkL = now, t
    return t
end
-- the character under the finger (38 points round its middle), and how far off it is
function A.folkAt(x, y)
    if V.place or V.lock then return nil end
    local best, bd = nil, 38
    for _, p in ipairs(A.folk()) do local px, py = A.px(p.x, p.y, .9); local d = hypot(x - px, y - py); if d < bd then best, bd = p, d end end
    return best, bd
end
function A.poke(p)
    local list = POKE[p.who] or POKE.guest; local text = any(list)
    if V.poked == text then text = any(list) end   -- (seldom the same twice)
    V.poked = text
    A.act(p, text, any(HAND), 0, p.seat and p or nil); V.acts[p.key].hop = true
end
-- two who meet: the first speaks, the second answers; both stand still (who can) and look at each other
function A.meet(a, b)
    local l = any((a.who == "guest" and b.who == "guest") and GUESTS or ((a.who == "guest" or b.who == "guest") and WELCOME or GREET))
    if a.who == "guest" and b.who ~= "guest" then a, b = b, a end
    if a.who ~= "guest" and b.who ~= "guest" then
        -- half the time something of their own, the names in the order of the alphabet: the first one speaks first
        local d1, d2 = DUO[a.who .. "_" .. b.who], DUO[b.who .. "_" .. a.who]; local r = math.random()
        if (d1 or d2) and r < .5 then if not d1 then a, b = b, a end; l = any(d1 or d2) elseif r > .75 then l = any(S.open and NIGHT or DAY) end
    end
    local w = 1.1
    local t1 = A.act(a, l[1], any({ "Hi", "Cute1", "Yes" }), 0, b, .8)
    local t2 = A.act(b, l[2], any({ "Hi", "Yes", "Victory", "Bow", "Jump" }), w, a, .8)
    V.acts[a.key].till = max(t1, t2)
end
-- a neighbour at its work (FMRules S.job, 2026-12-24): it leaves its yard for the place, does the work there, and walks home. It
-- uses the same record as a visit (V.visits: where it is drawn), with work = true and the way (A.route) in pts
local DONE = { gather = { "이만큼 구했어요!", "가져왔어요!" }, cook = { "한 접시 완성!", "뜨끈할 때 내요!" }, clean = { "반짝반짝!", "자리 났어요!" }, serve = { "맛있게 드세요!", "식기 전에 드세요!" } }
function A.workTick(by, dt)
    for id, j in pairs(S.job or {}) do
        local key = "nbf" .. tostring(id); local p, v = by[key], V.visits[key]; local h = C.nb and C.nb[id] and C.nb[id].help
        if p and h and (not v or v.s ~= j.s) then
            V.visits[key] = { s = j.s, id = id, work = true, n = (S.helped or {})[id] or 0, x = p.x, y = p.y, hx = v and v.hx or p.x, hy = v and v.hy or p.y,
                pts = A.route(p.x, p.y, j.x, j.y), i = 1, anim = h.anim, fx = j.fx, fy = j.fy, plate = j.got, light = h.k == "light", k = h.k }
        end
    end
    for key, v in pairs(V.visits) do
        if v.pts then
            local j = S.job and S.job[v.id]
            if not by[key] then V.visits[key] = nil
            else
                if v.work and not (j and j.s == v.s) then
                    v.work = nil; v.plate = nil; v.light = nil; v.pts = A.route(v.x, v.y, v.hx, v.hy); v.i = 1
                    if ((S.helped or {})[v.id] or 0) > v.n and DONE[v.k] then A.act(by[key], any(DONE[v.k]), any({ "Victory", "Yes", "Hi" }), 0, nil, .7) end
                end
                local q = v.pts[v.i]
                if V.acts[key] and not v.work then v.mv = false
                elseif q then
                    local dx, dy = (q[1] - v.x) * 32, (q[2] - v.y) * 23.5; local d, s = math.sqrt(dx * dx + dy * dy), (v.work and 4.2 or 2.6) * dt
                    v.mv = true
                    if d <= s then v.x, v.y = q[1], q[2]; v.i = v.i + 1 else v.dx, v.dy = dx, dy; v.x = v.x + dx / d * s / 32; v.y = v.y + dy / d * s / 23.5 end
                else v.mv = false; if not v.work then V.visits[key] = nil end end
            end
        end
    end
end
-- every frame of the camp: the voices whose turn has come, visits, meetings, talk at the tables
function A.folkTick(dt)
    if not A.campShown() or V.sc or V.off then V.acts = nil; V.visits = nil; V.nbAt = nil; return end
    V.acts = V.acts or {}; V.visits = V.visits or {}; V.met = V.met or {}
    local folk, by, live = A.folk(), {}, 0
    for _, p in ipairs(folk) do by[p.key] = p end
    for key, a in pairs(V.acts) do
        if now >= a.till or not by[key] then V.acts[key] = nil
        else
            if now < a.off then live = live + 1 end
            if not a.said and now >= a.at then a.said = true; A.mumble(a.who, a.vol) end
        end
    end
    -- a neighbour leaves its yard to see another neighbour, or the player's cat, and walks home again. Its round of the
    -- yard (A.nbRound) stands still meanwhile, so it goes on from the very place it left
    V.visitAt = V.visitAt or now + 8
    if now > V.visitAt then
        V.visitAt = now + 10 + math.random() * 12
        local home, n = {}, 0
        for key in pairs(V.visits) do n = n + 1 end
        for _, p in ipairs(folk) do if p.nb and not V.visits[p.key] and not V.acts[p.key] then home[#home + 1] = p end end
        if #home > 0 and n < 2 then
            local p, to = any(home), {}
            for _, q in ipairs(folk) do
                if q.key ~= p.key and ((q.nb and not V.visits[q.key]) or (q.key == "cat" and not S.open and not q.mv)) and gap2(p, q) < 30 * 30 then to[#to + 1] = q.key end
            end
            if #to > 0 then V.visits[p.key] = { x = p.x, y = p.y, hx = p.x, hy = p.y, to = any(to), go = true, t0 = now } end
        end
    end
    A.workTick(by, dt)
    -- what a neighbour has just brought or done, in a line at the top, unless a window or a game is up
    for id, n in pairs(S.helped or {}) do
        V.helpN = V.helpN or {}; local old = V.helpN[id]; V.helpN[id] = n
        if old and n > old and S.helpLine and S.helpLine[id] and not V.sheet and not V.panel then A.say(C.nb[id].who .. " · " .. S.helpLine[id]) end
    end
    for key, v in pairs(V.visits) do
        if v.pts then   -- (at work or on the way home from it, A.workTick)
        elseif not by[key] then V.visits[key] = nil
        elseif not V.acts[key] then
            local q = v.go and by[v.to] or nil
            if v.go and (not q or now - v.t0 > 30 or v.met) then v.go = false; q = nil end
            local tx, ty = q and q.x or v.hx, q and q.y or v.hy
            local dx, dy = (tx - v.x) * 32, (ty - v.y) * 23.5; local d = math.sqrt(dx * dx + dy * dy)
            local stop, s = q and 1.9 or 0, 2.3 * dt
            v.mv = true
            if d - stop <= s then
                if q then
                    v.mv = false; v.go = false
                    if not V.acts[q.key] then A.meet(by[key], q); V.met[key < q.key and key .. q.key or q.key .. key] = now + 40 end
                else V.visits[key] = nil end
            else v.dx, v.dy = dx, dy; v.x = v.x + dx / d * s / 32; v.y = v.y + dy / d * s / 23.5 end
        end
    end
    -- meetings: looked for three times a second; a pair that has talked leaves it for a while
    if now > (V.meetAt or 0) then
        V.meetAt = now + .33
        for i = 1, #folk do
            local a = folk[i]
            if live < 4 and not a.seat and not a.busy and not V.acts[a.key] then
                for j = i + 1, #folk do
                    local b = folk[j]
                    if not b.seat and not b.busy and not V.acts[b.key] and gap2(a, b) < 2.7 * 2.7 then
                        local k = a.key < b.key and a.key .. b.key or b.key .. a.key
                        if now > (V.met[k] or 0) then
                            local same = a.g ~= nil and a.g == b.g
                            V.met[k] = now + ((a.key == "pal" or b.key == "pal") and 45 or 28)
                            if not same or math.random(3) == 1 then A.meet(a, b); live = live + 2 end
                            break
                        end
                    end
                end
            end
        end
    end
    -- the talk at the tables: a friend at the same table answers, else the guest says a word to itself
    if now > (V.chatNext or 0) then
        local seats = {}
        for _, p in ipairs(folk) do if p.seat and not V.acts[p.key] then seats[#seats + 1] = p end end
        V.chatNext = now + (#seats > 4 and 1 or 1.8) + math.random() * 1.4
        if #seats > 0 and live < 3 then local p = any(seats); if p.pal or by[p.key .. "b"] or math.random(3) == 1 then A.act(p, any(TABLE), nil, 0, p, .4) end end
    end
end
-- the bubbles: small, see-through, over the head; a guest's stands left of its order
function A.drawTalk()
    local put = {}   -- (the bubbles drawn so far: one that would lie over another goes above it)
    for _, p in ipairs(A.folk()) do
        local a = V.acts and V.acts[p.key]
        if a and a.text and now >= a.at and now < a.off then
            local k = min(1, (now - a.at) / .12, (a.off - now) / .25)
            local x, y = A.px(p.x, p.y, p.h); local w = ulen(a.text) * 13 + 18
            if x > -40 and x < W + 40 and y > 0 and y < H then
                local order = p.g and p.g.state == "sit" and not p.pal
                if order then x = x - w / 2 - 6; y = y + 6 end
                y = y - 16
                for _ = 1, 4 do
                    local hit; for _, q in ipairs(put) do if abs(q[1] - x) < (q[3] + w) / 2 + 2 and abs(q[2] - y) < 26 then hit = q; break end end
                    if not hit then break end
                    y = hit[2] - 27
                end
                put[#put + 1] = { x, y, w }
                G.alpha = .66 * k
                G.pill(x - w / 2, y - 12, w, 24, "#ffffff"); if not order then G.shape("tri", x, y + 15, 10, 8, "#ffffff", 180) end
                G.alpha = k; G.text(a.text, x, y + 1, 15, "#2a1a0e", "center", w + 20)
                G.alpha = 1
            end
        end
    end
end
-- how an acting character stands: the way it faces and its gesture (nil when it is not acting); lift: a hop
function A.actPose(key, x, y)
    local a = A.acting(key); if not a then return nil end
    local yaw
    if a.cam then yaw = R3 and R3.yaw or 0 elseif a.fx and (abs(a.fx - x) + abs(a.fy - y)) > 1e-4 then yaw = math.deg(math.atan(-(a.fx - x) * 32, (a.fy - y) * 23.5)) end
    local t = now - a.at
    return { yaw = yaw, anim = t >= 0 and now < a.off and a.anim or "IdleA", lift = (t >= 0 and t < .9) and abs(sin(t * 7)) * .22 or 0 }
end
end
-- the neighbours' own houses (HF3D_house_<nbm>, 5.6 x 5.6 with their grass base) are drawn at this scale
A.NB_HOUSE_S = 1
-- and each house times its own size here (2026-12-12, user: "수달 집 너무 작은데? 좀 키워줘"): the otter's model is fitted
-- to the same 5.6 base with its slide and pond beside it, so its house itself came out smaller than the others'
A.NB_HOUSE_SZ = { otter = 1.3 }
A.NB_YARD = {
    -- 숲지기 너구리 (the prototype's merchant): a market stall beside the house, stacked crates and a sack before it
    raccoon = { { "Stall_Market", .15, .02, .45, 0 }, { "Crate_Wood", .09, .16, .8, 0 }, { "Crate_Wood", .12, .17, .7, 25 },
        { "Crate_Wood", .1, .16, .6, 10, .72 }, { "Sack_Tied", .05, .18, .9, 0 }, { "Barrel_Oak", -.11, .03, .75, 0 } },
    -- 길잡이 다람쥐: a way sign, a mailbox, parcels to carry and leaves heaped up
    squirrel = { { "Sign_Turn", .11, .15, .55, -20 }, { "MailBox", .04, .15, .7, 0 }, { "ParcelBox", .13, .03, .6, 0 },
        { "ParcelBox", .125, .035, .45, 30, .6 }, { "LeafPile_S", -.11, .05, 1, 0 }, { "LeafPile_S", .08, .2, .8, 40 } },
    -- 나무꾼 곰: a woodpile, a rack of tools, a crate and a barrel
    bear = { { "woodpile", .14, .03, 1.3, 0 }, { "WeaponRack", -.11, .03, .65, 0 }, { "Crate_Wood", .09, .16, .8, 15 },
        { "Barrel_Oak", .12, .18, .7, 0 }, { "Sack_Tied", .05, .19, .7, 0 } },
    -- 샘지기 수달: a fish drying rack, water buckets, a water jar and a barrel
    otter = { { "dryrack", .2, .04, .55, 0 }, { "Bucket_Metal", .07, .17, .75, 0 }, { "Bucket_Metal", .1, .16, .6, 40 },
        { "Jar_L", .03, .17, .5, 0 }, { "Barrel_Oak", -.13, .03, .7, 0 } },
    -- 등대지기 부엉이: lamps all round, a star lamp at the corner and glowing mushrooms
    owl = { { "Lamp_Star", .1, .15, .55, 0 }, { "post_lantern", -.13, -.02, 1.3, 0 }, { "brasslantern", .04, .17, 1.1, 0 },
        { "Mushroom_Glow", .13, .03, .9, 0 }, { "Mushroom_Glow", .15, .06, .7, 50 } },
    -- 농부 토끼: a vegetable garden (the camp's own garden model; the provided raised bed looked like a green lump) with a little fence, tulips by the path, a sack and a bucket
    rabbit = { { "garden", .15, .03, .4, 0 }, { "Fence_Rect", .15, .12, .3, 0 }, { "Flower_Tulip", .05, .15, 1, 0 },
        { "Flower_Tulip", .07, .18, 1, 30 }, { "Flower_Tulip", .1, .15, 1, 60 }, { "Sack_Tied", -.11, .03, .8, 0 }, { "Bucket_Metal", .03, .19, .6, 0 } },
    -- 요리사 고양이: a round table with a kettle on it and two stools, a jar and a pot of flowers
    cat = { { "Table_Round", .11, .16, .7, 0 }, { "Stool_Round", .06, .17, .7, 0 }, { "Stool_Round", .16, .17, .7, 0 },
        { "Kettle", .11, .155, .45, 30, .72 }, { "Jar_L", -.11, .03, .6, 0 }, { "FlowerPot_Red", .13, .03, .7, 0 } },
    -- 약초꾼 여우: a big plant pot, herb jars, glowing mushrooms and white flowers
    fox = { { "PlantPot_Ceramic", .1, .15, .6, 0 }, { "Jar_L", .13, .03, .55, 0 }, { "Jar_L", .15, .05, .45, 0 },
        { "Mushroom_Glow", .05, .18, .9, 0 }, { "Mushroom_Glow", -.11, .05, 1, 0 }, { "Flower_White", .07, .13, .8, 0 }, { "Flower_White", -.12, .08, .8, 0 } } }
-- 2026-12-24 (user: "바베큐 그릴은 캠핑장 바로 앞 말고 플레이어 오른쪽 옆으로 · 크기도 좀 더 키워도"): x .5 -> A.COUNTER_X (FMRules counter, block and
-- the cook spot stand with it), .8 -> 1.15 of the model's 2.5
-- (2026-12-24 later, user: "검정색 그릴말고 좀 더 게임과 어울리게 모델링을 다시 구현해줘 (tripo 이용)"): the black kettle grill gave way to a hearth of river
-- stones with a wooden shelf (Tripo, HF3D_grill_stone: 3.4 long, 2.4 deep, 1.3 high at scale 1)
A.COUNTER, A.COUNTER_YAW, A.COUNTER_S, A.COUNTER_X = "grill_stone", 0, 1, .58
function A.sepOf(o, other)
    local R = .05
    local dx, dy = (o.x - other.x) * 32, (o.y - other.y) * 23.5
    local d = math.sqrt(dx * dx + dy * dy) / 32
    local tx, ty = 0, 0
    if d < R then
        if d < 1e-4 then dx, dy = 1, .3 end
        local n = math.sqrt(dx * dx + dy * dy); tx, ty = dx / n * (R - d), dy / n * (R - d) * 32 / 23.5
    end
    o.sx = (o.sx or 0) + (tx - (o.sx or 0)) * min(1, (V.fxStep or .016) * 6)
    o.sy = (o.sy or 0) + (ty - (o.sy or 0)) * min(1, (V.fxStep or .016) * 6)
    return o.sx, o.sy
end
function A.view3d()
    if V.fxWant then A.fxTake(V.fxWant) end
    local it = {}
    local function add(key, model, x, y, h, yaw, s) local o = { key = key, model = model, x = x, y = y, h = h or 0, yaw = yaw or 0, s = s or 1 }; it[#it + 1] = o; return o end
    -- a character (2026-12-01: the animated Pspsps cats and penguin guests): it faces the way it walks (eased), plays a
    -- state of its Animator (anim) or sets the penguin's isRun, wears its accessories (acc); ox / oy move only the
    -- picture (two cats standing on one spot are drawn side by side, A.sepOf)
    local function walker(key, model, o, moving, s, opt)
        opt = opt or {}
        local hd = V.head[key]; if not hd then hd = { x = o.x, y = o.y, yaw = opt.yaw0 or 0 }; V.head[key] = hd end
        local mx, my = o.x - hd.x, o.y - hd.y
        if mx * mx + my * my > 1e-9 then
            local want = math.deg(math.atan(-mx * 32, my * 23.5)); local d = (want - hd.yaw + 180) % 360 - 180
            hd.yaw = hd.yaw + d * min(1, (V.fxStep or .016) * 12)
        end
        -- (2026-12-25 user: "펭귄 손님들 이동할때 애니메이션도 넣어줘") opt.gait: the penguins walk by the ground they really cover: units a
        -- second, evened out; standing they breathe, each at a pace of its own
        if opt.gait then
            local st = V.fxStep or 0
            if st > 0 then hd.v = (hd.v or 0) + (hypot(mx * 32, my * 23.5) / st - (hd.v or 0)) * min(1, st * 16) end
            if (hd.v or 0) > 1.2 then hd.go = true elseif (hd.v or 0) < .5 then hd.go = false end
            opt.flag = "isRun"; opt.on = hd.go == true; opt.rate = hd.go and clamp(floor(hd.v / A.GAIT * 10 + .5) / 10, .7, 1.5) or .85 + (opt.gait % 5) * .08
        end
        hd.x, hd.y = o.x, o.y
        -- (2026-12-02 user: "채집을 하고 자리로 돌아오면 카메라를 바라보도록", "주변을 둘러보는 Idle 애니메이션") A cat that
        -- has come to a stop (opt.rest: standing, no mini-game or window) turns to the camera, wherever the view has been
        -- turned to (R3.yaw), and after a few seconds of standing begins to look around: the Animator's bool "look"
        -- lays the clip HF3D_LookAround (neck and head only) over its idle (make_cat_look_anim.pl).
        if moving or opt.rest == false or not hd.still then hd.still = now end
        local stood = now - (hd.still or now)
        if opt.rest ~= nil then
            if opt.rest and stood > .25 then
                local d = ((R3.yaw or 0) - hd.yaw + 180) % 360 - 180
                hd.yaw = hd.yaw + d * min(1, (V.fxStep or .016) * 7)
            end
            opt.flag = "look"; opt.on = opt.rest and stood > 3
        end
        if opt.yaw then local d = (opt.yaw - hd.yaw + 180) % 360 - 180; hd.yaw = hd.yaw + d * min(1, (V.fxStep or .016) * 10) end
        local e = add(key, model, o.x + (opt.ox or 0), o.y + (opt.oy or 0), opt.h or 0, hd.yaw, s)
        e.anim = opt.anim; e.flag = opt.flag; e.on = opt.on; e.rate = opt.rate; e.acc = opt.acc or ""
        return e
    end
    R3.wide = A.freeCam()
    -- only what the camera can see is handed over: a thing is in sight when it stands inside the piece of ground the
    -- view covers (FMView3D va / vb / vk / vc), whichever way the camera is turned
    local fx, fy = R3.fx, R3.fy
    local yw = math.rad(R3.yaw or 0); local cyw, syw = cos(yw), sin(yw)
    local va, vb, vk, vc = R3.va or 19, R3.vb or 19, R3.vk or 0, R3.vc or 21
    local function near(x, y, m)
        local dx, dz = (x - fx) * 32, (fy - y) * 23.5
        local ahead, side = dx * syw + dz * cyw, dx * cyw - dz * syw
        m = (m or 0) * 24
        return ahead > -vb - 5 - m and ahead < va + 3 + m and abs(side) < vc + vk * ahead + 4 + m
    end
    local whole = A.forestWhole()
    R3.noWheel = (V.panel or V.sheet) and true or false
    -- the evening: the lamps come on one by one after opening (openT), the light turns through dusk to night (nightK)
    local dt = clamp(now - (V.fxAt or now), 0, .1); V.fxAt = now
    V.fxStep = dt; V.head = V.head or {}
    if not V.sc then   -- (an ending's scene sets the hour itself, A.sceneCam)
        V.openT = clamp((V.openT or 0) + (S.open and dt or -dt * 1.6), 0, 3)
        V.nightK = clamp((V.nightK or 0) + (S.open and dt or -dt) / 2.6, 0, 1)
    end
    -- (the light window shows the camp by day or by night, whatever the hour of the game: V.fxView)
    if V.fxView and not (V.sheet and V.sheet.light) then V.fxView = nil end
    if V.fxView then V.fxShow = V.fxShow or V.nightK; V.fxShow = clamp(V.fxShow + (V.fxView == "n" and dt or -dt) / .7, 0, 1); if V.fxView == "n" then V.openT = 3 end
    elseif V.fxShow then
        local d = V.nightK - V.fxShow; V.fxShow = abs(d) < .02 and nil or V.fxShow + clamp(d, -dt / .7, dt / .7)
    end
    if R3.Night then R3.Night(V.fxShow or V.nightK) end
    local lamp = R3.lamp or 0
    local function lit(i) return clamp((V.openT - i * .045) * 3, 0, 1) end
    local glows = {}
    local function glow(x, y, k)
        if lamp <= .02 or k <= .02 or not near(x, y, .1) then return end
        local dx, dy = (x - fx) * 32, (y - fy) * 23.5
        glows[#glows + 1] = { x, y, k, dx * dx + dy * dy }
    end
    -- a light's glowing head at night (HEADS) and a fire's flames at any hour (FLAMES), turned with the thing: r quarter
    -- turns, and FMView3D turns every model round (YAW0 180) to face the camera
    local fl = .86 + .1 * sin(now * 11) + .06 * sin(now * 23.7)
    local heads = {}
    local function turned(q, a, b)
        local t = math.rad(180 + (q.r or 0) * 90); local c, s = cos(t), sin(t)
        return (a * c + b * s) / 32, (a * s - b * c) / 23.5
    end
    local function lightOf(q, ms)
        local hs = HEADS[q.type]
        if hs and lamp > .02 and near(q.x, q.y, .1) then
            for j, h in ipairs(hs) do
                local dx, dy = turned(q, h[1] * ms, h[3] * ms)
                heads[#heads + 1] = { q.x + dx, q.y + dy, h[2] * ms, h[4] * (h[5] and fl or 1), "hd" .. q.id .. "_" .. j, h[6] or .3 }
            end
        end
        local fm = FIREMODEL[q.type] and ms   -- (the flames grow with the ring of stones)
        if fm and near(q.x, q.y) then
            for j, f in ipairs(FLAMES) do
                local ph = q.id * 1.7 + j * 2.3
                local s = fm * f[3] * 1.15
                local o = add("fl" .. q.id .. "_" .. j, "fx_flame", q.x + f[1] * fm * 1.2 / 32, q.y - f[2] * fm * 1.2 / 23.5, .2 * fm, 40 + j * 35,
                    s * (1 + .16 * sin(now * 9 + ph) + .07 * sin(now * 15.3 + ph * 2)))
                local w = s * (1 - .07 * sin(now * 9 + ph)); o.sx, o.sz, o.raw = w, w, true
            end
        end
    end
    if V.land then
        for _, o in ipairs(V.land) do
            -- (a forest tree is drawn by its kind and shade; ground cover goes with the tree it belongs to)
            local lm = LANDMODEL[o.k .. (o.c or "")] or LANDMODEL[o.k]
            if lm and not (S.cut and (S.cut[tostring(o.id)] or (o.cover and S.cut[tostring(o.cover)]))) and not (whole and whole[FOREST.of[o.id] or 0]) and near(o.x, o.y) and not (o.cover == 0 and A.coverUnder(o)) then
                add("o" .. o.id, lm[1], o.x, o.y, o.k == "coverPath" and (GROUNDH.path + (o.id % 3) * .002) or 0, o.r or ((o.w or o.cover) and (o.id * 47 % 360) or (o.f and 180 or 0)), (o.s or 1) * (o.g or 1) * lm[2])
            end
        end
    end
    -- neighbours' houses (FMRules S.nb, 2026-12-07): one in every zone whose neighbour has moved in, the provided prop
    -- "Store" (C.nbHouse: its model and size), its front toward the camera like every building
    if S.nb and C.nbHouse then
        for id, h in pairs(S.nb) do
            local z = C.nb and C.nb[id]
            -- its neighbour (2026-12-24: drawn wherever it is, also away from its house on a visit, V.visits; while it visits or
            -- talks its round of the yard stands still, V.nbOff)
            -- (FMRules nb[id].nbm, 2026-12-11), whose home spot is the house's front corner on the camp's side
            -- (2026-12-12: right of a house left of the camp's middle x .44, else left)
            -- (2026-12-12) it walks its round of the yard (A.nbRound) and does its own work at each stop; every neighbour
            -- starts at another point of another pattern (seed: its zone's name), so they do not move in step
            if type(h) == "table" and h.x and z and z.nbm and not V.sc then   -- (in an ending's scene the neighbours are its actors, A.sceneActors)
                local f = h.x < .44 and -1 or 1   -- the side away from the neighbour
                local key = "nbf" .. tostring(id)
                local seed = 0; for c = 1, #tostring(id) do seed = seed + tostring(id):byte(c) end
                V.nbOff = V.nbOff or {}
                local vis, pose = V.visits and V.visits[key], nil
                if vis or A.acting(key) then V.nbOff[key] = (V.nbOff[key] or 0) + dt end
                local rx, ry, st, walking, ax, ay, pn = A.nbRound(z.nbm, now - (V.nbOff[key] or 0), key, seed % 97)
                if V.demoNbHome and pn and (V.nbPatLog or {})[key] ~= pn then V.nbPatLog = V.nbPatLog or {}; V.nbPatLog[key] = pn; this.scriptObject:Log("[FM_DEMO] NBPAT " .. z.nbm .. " " .. pn) end
                local x, y = h.x + f * rx, h.y + ry
                if vis then x, y = vis.x, vis.y; walking = vis.mv; st = vis.mv and (vis.work and "Run" or "Walk") or (vis.work and vis.anim) or "IdleA" end
                if vis and vis.light then add("nblamp", "brasslantern", x + .022, y + .012, 0, 0, 1.1) end
                pose = A.actPose(key, x, y); if pose then walking = false; st = pose.anim end
                V.nbAt = V.nbAt or {}; V.nbAt[key] = { id = id, nbm = z.nbm, x = x, y = y, mv = walking }
                local hd = V.head[key]; if not hd then hd = { yaw = 0 }; V.head[key] = hd end
                local want
                if pose then want = pose.yaw or hd.yaw
                elseif vis and vis.work and not vis.mv and vis.fx then want = math.deg(math.atan(-(vis.fx - x) * 32, (vis.fy - y) * 23.5))
                elseif vis then want = math.deg(math.atan(-(vis.dx or 0), vis.dy or 1))
                elseif walking then want = math.deg(math.atan(-f * ax * 32, ay * 23.5))
                elseif ax then want = math.deg(math.atan(-f * (ax - rx) * 32, (ay - ry) * 23.5))
                else want = R3.yaw or 0 end
                local d = (want - hd.yaw + 180) % 360 - 180; hd.yaw = hd.yaw + d * min(1, (V.fxStep or .016) * 8)
                if near(x, y, .05) then local o = add(key, "nb_" .. z.nbm, x, y, 0, hd.yaw, (A.NB_S[z.nbm] or .6) * A.NB_CAMP); o.anim = st end
            end
            if type(h) == "table" and h.x and near(h.x, h.y, .2) then
                -- each neighbour has its own house (2026-12-12, user: "이웃들의 집을 모델링해서 추가해줘"): HF3D_house_<nbm>, a Meshy
                -- model shaped after the animal (Models/Camp3D/house_<nbm>), at A.NB_HOUSE_S; a zone with no animal keeps the "Store"
                local zz = C.nb and C.nb[id]
                if zz and zz.nbm then add("nb" .. tostring(id), "house_" .. zz.nbm, h.x, h.y, 0, 0, A.NB_HOUSE_S * (A.NB_HOUSE_SZ[zz.nbm] or 1))
                else add("nb" .. tostring(id), C.nbHouse.model, h.x, h.y, 0, 0, C.nbHouse.s) end
                -- its yard (A.NB_YARD): a stone path from the door and the neighbour's own things round the house
                local f = h.x < .44 and -1 or 1   -- the side away from the neighbour
                add("nbb" .. tostring(id), "bush_flower_lite", h.x - f * .13, h.y + .2, 0, tostring(id):len() * 40, 1)   -- a flowering bush on the neighbour's side
                -- the stone path starts at the front of the house's grass base, which is further out for a bigger house
                local hs = (z and z.nbm and A.NB_HOUSE_SZ[z.nbm] or 1) - 1
                for j = 1, 3 do add("nbp" .. tostring(id) .. "_" .. j, "tile_stonepath", h.x, h.y + .1 + hs * .12 + j * .0445, GROUNDH.stonepath, 0, 1) end
                for j, d in ipairs(z and A.NB_YARD[z.nbm] or {}) do
                    add("nby" .. tostring(id) .. "_" .. j, d[1], h.x + f * d[2], h.y + d[3], (d[6] or 0) * A.NB_YARD_S, d[5] or 0, d[4] * A.NB_YARD_S)
                end
            end
        end
    end
    -- the showcase's festival dressing (S.extra, cheat "다 지은 캠핑장"): gates, market stalls, blossom trees and string-light
    -- wires whose bulbs come on in the evening. The prototype's gate is a stand-in box; here the festival flags stand in.
    local E = S.extra
    if E then
        for i, o in ipairs(E.props or {}) do
            if near(o.x, o.y, .1) then
                local s = o.s or 1; local yaw = o.f and 180 or 0
                if o.k == "stall" then add("xp" .. i, "market", o.x, o.y, 0, yaw, s)
                elseif o.k == "gate" then add("xp" .. i, "flags", o.x, o.y, 0, yaw, 1.6 * s)
                else add("xp" .. i, "tree_cherry", o.x, o.y, 0, yaw, 2.5 * s) end
            end
        end
        for i, w in ipairs(E.wires or {}) do
            local a, b = w[1], w[2]
            if near(a[1], a[2], .2) or near(b[1], b[2], .2) then
                add("xw" .. i .. "a", "post_string", a[1], a[2]); add("xw" .. i .. "b", "post_string", b[1], b[2])
                for j = 1, 7 do glow(a[1] + (b[1] - a[1]) * j / 8, a[2] + (b[2] - a[2]) * j / 8, .5 * lit(i * 4 + j)) end
            end
        end
    end
    -- the cove's far shore
    for i, c in ipairs(SCENERY) do
        local x, y = (c[2] + 16) / 32, (c[3] + 11.75) / 23.5
        if near(x, y, .3) then add("sc" .. i, c[1], x, y, 0, c[4], c[5]) end
    end
    -- (2026-11-24: the rings that spread out over the water round the waterfall and along the shore are gone, by request)
    -- string lights and lantern posts
    -- 2026-12-13 (user: "기본 캠프에서 줄전구는 빼고", then "석등과 덤불 없애고, 다른 불빛도 없애줘. 가운데 캠프파이어 불
    -- 넣어줘"): no string lights round the hall (the Scene's HF3D_wires / HF3D_bulbs / HF3D_bulbs_on stay hidden) and no
    -- fixed pools of light by the kitchen or the cat; the one light of the camp's own is a campfire in the middle of the
    -- hall (FMRules block.fire, where nothing is built), burning at any hour and lighting the ground at night like a
    -- campfire put down (FIREMODEL flames, HEADS, GLOWS)
    local BF = C.block and C.block.fire
    if BF and A.v2() and near(BF.x, BF.y) then
        local q = { type = "campfire", x = BF.x, y = BF.y, id = -1, r = 0 }
        add("hallfire", "bigfire", BF.x, BF.y, 0, 0, BF.s or .74); lightOf(q, BF.s or .74); glow(BF.x, BF.y, GLOWS.campfire)
    end
    -- the attendance garland where the guests' road comes in
    local BG = A.garAt()
    if BG and near(BG.x, BG.y, .1) then A.garland(add, BG) end
    for i, p in ipairs(LAMPS) do
        if near(p[1], p[2]) then add("pl" .. i, "post_lantern", p[1], p[2]); glow(p[1] + .008, p[2], p[3] == 1 and lit(i * 3) or 1) end
    end
    if R3.Show then R3.Show("HF3D_bulbs_on", false); R3.Show("HF3D_bulbs", false); R3.Show("HF3D_wires", false) end
    for id in pairs(C.plots) do
        local pl = A.plotOf(id)   -- a Quick blueprint stands where it was put (2026-11-27)
        if id == "workshop" then
            local w = add("workshop", S.builds.workshop and "workshop" or "workshop_ruin", pl.x, pl.y + 10 / H, S.builds.workshop and 0 or -.25)
            if S.builds.workshop then glow(pl.x, pl.y + .07, .8) else w.tilt = 4 end
        elseif S.builds[id] then
            add("b_" .. id, id == "campfire" and "bigfire" or id, pl.x, pl.y, 0, 0, id == "campfire" and .74 or 1)
            local e = add("bp_" .. id, "tile_plot", pl.x, pl.y - 34 / H, GROUNDH.plot); e.raw = true
            glow(pl.x, pl.y, GLOWS[id] or .4)
        end
    end
    -- smaller than the prototype's: it hid the cook standing behind it; 2026-12-01 (user: "조리대 가리는 거 수정") also low:
    -- as wide as before, a little over half as high, so the cat behind it shows from the chest up
    -- 2026-12-01 (user: "조리대 대신 추천하는 가구는 바비큐 그릴로"): the cooking station is a kettle BBQ grill (Tripo model
    -- HF3D_grill), turned a quarter so its open lid stands to the side and the cook behind it is seen over the kettle
    add("counter", A.COUNTER, A.COUNTER_X, .365, 0, A.COUNTER_YAW, A.COUNTER_S)
    if A.peddler() then add("market", "market", C.peddler.x, C.peddler.y); glow(C.peddler.x, C.peddler.y, .8) end
    for i, t in ipairs(S.tables) do
        if not (V.place and (V.place.i == i or V.place.table == i)) then local tm = A.modelOf("table"); add("t" .. i, tm[1], t.x, t.y, 0, (t.r or 0) * 90, tm[2]); if V.openT > 0 then glow(t.x, t.y, .5 * lit(i * 4)) end end
    end
    for _, q in ipairs(S.placed or {}) do
        if not (V.place and V.place.id == q.id) then
            -- a ground tile lies on a layer of its kind, a little above the ground and the kinds below it, and each tile a
            -- hair apart from its neighbours: tiles at one height with the ground or with each other flickered ("바닥 깨짐")
            local lift = (q.id % 3) * .002
            -- r: the quarter turns it was put down at (FMRules, 2026-11-29); every player of the camp gets it with S.placed
            local pm = A.modelOf(q.type); local model, yaw = pm[1], (q.r or 0) * 90
            if GROUNDH[q.type] then
                -- the prototype's tile pictures (make_ground_tiles.ps1): a variant chosen by the tile's place among four
                -- (흙길 has one), every other tile turned round, so a path never repeats one picture (camp3d_game.html tileOf)
                local gx, gy = floor(q.x * W / 32 + .5), floor(q.y * H / 32 + .5)
                local v = q.type == "path" and 0 or abs(gx * 7 + gy * 13) % 4
                if v > 0 then model = model .. "_" .. (v + 1) end
                if (gx + gy) % 2 == 1 then yaw = 180 end
            end
            add("q" .. q.id, model, q.x, q.y, (GROUNDH[q.type] or 0) + (GROUNDH[q.type] and lift or 0), yaw, pm[2])
            local b = C.bld and C.bld[q.type]
            if b and not b.own then local e = add("qp" .. q.id, "tile_plot", q.x, q.y - 34 / H, GROUNDH.plot + lift); e.raw = true end
            if GLOWS[q.type] then glow(q.x, q.y, GLOWS[q.type]) elseif b then glow(q.x, q.y + .04, .4) end
            lightOf(q, pm[2])
        end
    end
    -- placing: the thing in hand on its patch of ground (green where it can stand, red where it cannot), the grid round
    -- it and the zone it may stand in; choosing a thing to move rings them all
    local P = V.place
    if P and not P.pick and P.x then
        local ty = P.type or "table"; local pm = A.modelOf(ty)
        -- while standing decorations are being painted only the painted ones show: the hand's own one between them read
        -- as one more that would not be laid (2026-11-29 capture). Wiping (P.wipe): no hand, a red patch under the finger.
        local painting = A.paintNew(P) and ((P.cells ~= nil and #P.cells > 0 and not GROUNDH[ty]) or P.wipe == true)
        if not painting then add("place", pm[1], P.x, P.y, .15, GROUNDH[ty] and 0 or (P.r or 0) * 90, pm[2]) end
        -- the cells painted so far (not laid yet): the tile on each, a little above the laid ones; a standing
        -- decoration at the hand's turn, with a green patch under it (2026-11-29)
        for i, c in ipairs(P.cells or {}) do
            add("pc" .. i, pm[1], c.x, c.y, (GROUNDH[ty] or 0) + .012, GROUNDH[ty] and 0 or (P.r or 0) * 90, pm[2])
            if not GROUNDH[ty] and not P.v2 then local f = A.footOf(ty); local o = add("pcd" .. i, "fx_ok", c.x, c.y + 4 / H, .08); local dd = max(2 * (f[1] * W + 6) * 32 / W, 2 * (f[2] * H * .6 + 6) * 23.5 / H); o.sx, o.sz, o.raw = dd, dd, true end
        end
        local f = A.footOf(ty)
        local d = (P.v2 or (painting and not P.wipe)) and {} or add("pdisc", (P.ok == false or P.wipe) and "fx_no" or "fx_ok", P.x, P.y + 4 / H, .05); local dd = max(2 * (f[1] * W + 12) * 32 / W, 2 * (f[2] * H * .6 + 10) * 23.5 / H); d.sx, d.sz, d.raw = dd, dd, true
        -- (2026-12-13 user: "바닥 영역을 표시하는 이펙트는 타원이 아닌 원형으로": the patch under the thing in hand, the painted
        -- ones and the rings of the things to move are round, as wide as the foot's longer side)
        -- (later the same day: on the wide land, where the orange cells show the foot, a clear place is a yellow round rim
        -- (fx_ring) so the cells read through it; a refused place stays a red round patch)
        -- (2026-12-13, user: "설치 시의 바닥 원형 이펙트는 없애"): on the wide land there is no round patch or rim at all any
        -- more: the cells under the thing say it (orange, red where it is refused or being wiped; A.placeGrid). The
        -- Quick mode, which has no cells, keeps its patch.
        -- (2026-12-13 user: "건설할 때 주변 격자 없애줘": the grid round the thing in hand is no longer drawn)
        local def = ty == "table" and C.tableDef or (C.bld and C.bld[ty])
        local zn = def and def.zone
        -- (FMRules V.zones: the hall is the box round the tables and, below y .88, the wider part down to the camp's bottom)
        local rs = zn == "beach" and { { .68, .16, .88, 1.84 } } or (zn == "hall" and { { .22, .42, .68, .88 }, { -.01, .88, .68, 1.72 } } or {})
        if P.v2 then A.placeGrid(P, ty, add, not painting, not GROUNDH[ty]) else
            for i, r in ipairs(rs) do local z = add("pzone" .. i, "fx_zone", (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, .068); z.sx, z.sz, z.raw = (r[3] - r[1]) * 32, (r[4] - r[2]) * 23.5, true end
        end
    elseif P and P.pick then
        local n = 0
        local function ring(x, y, ty)
            if not near(x, y) then return end
            n = n + 1; local f = A.footOf(ty)
            local o = add("rg" .. n, "fx_ring", x, y + 4 / H, .08); local dd = max(2 * (f[1] * W + 10) * 32 / W, 2 * (f[2] * H * .6 + 8) * 23.5 / H); o.sx, o.sz, o.raw = dd, dd, true
        end
        for _, q in ipairs(S.placed or {}) do ring(q.x, q.y, q.type) end
        for _, t in ipairs(S.tables) do ring(t.x, t.y, "table") end
    end
    -- guests: the provided penguin in eight looks (tint and hat, HF3D_guest_0..7), chosen by the guest's number;
    -- walking runs the penguin's own run (isRun, in step with the ground: walker's gait), sitting and eating stand idle
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v then
            local sit = g.state == "sit" or g.state == "eat"
            -- seated (come to its stool): up on the stool, facing the table
            local seat, yw = sit and v.seated, nil
            if seat then local t = S.tables[g.table] or S.tables[1]; if t then local _, _, y2 = A.seatOf(g, t); yw = y2 end end
            local po = A.actPose("g" .. g.id, v.x, v.y)
            walker("g" .. g.id, "guest_" .. ((g.id * 5 + 3) % 8), v, not sit, A.GUEST_S, { gait = g.id, yaw0 = 180, h = (seat and A.SEAT_H or 0) + (po and po.lift or 0), yaw = yw or (sit and po and po.yaw or nil) })
            -- the friend it came with, on the other stool
            local b = v.b
            if b then
                local s2, y2 = sit and b.seated, nil
                if s2 then local t = S.tables[g.table] or S.tables[1]; if t then local _, _, q = A.seatOf(g, t, true); y2 = q end end
                local p2 = A.actPose("g" .. g.id .. "b", b.x, b.y)
                walker("g" .. g.id .. "b", "guest_" .. ((g.id * 5 + 6) % 8), b, not sit, A.GUEST_S, { gait = g.id + 2, yaw0 = 180, h = (s2 and A.SEAT_H or 0) + (p2 and p2.lift or 0), yaw = y2 })
            end
        end
    end
    -- those on their way home along the road (V.out, A.tickLocal)
    if not V.sc then for _, o in ipairs(V.out or {}) do walker(o.key, o.model, o, true, A.GUEST_S, { gait = o.id, yaw0 = 0 }) end end
    -- the cat's state: walking, busy at a mini-game or a window (MakeA), standing (IdleA)
    local function catAnim(walking) if walking then return CH.dash and "Run" or "Walk" end; if V.panel then return "MakeA" end; return "IdleA" end
    -- (2026-12-24) a cat that stands and talks: its gesture, turned to the one it talks to
    local function posed(key, x, y, still, anim, rest)
        local po = still and A.actPose(key, x, y) or nil
        if po then return po.anim, po.yaw, false end
        return anim, nil, rest
    end
    if V.sc then A.sceneActors(add) else
        local an, yw, rs = posed("cat", cat.x, cat.y, cat.path == nil and not V.panel, catAnim(cat.path ~= nil), cat.path == nil and not V.panel)
        walker("cat", A.lookModel(V.look), cat, cat.path ~= nil, A.CAT_S, { anim = an, yaw = yw, acc = A.lookAcc(V.look), rest = rs })
    end
    -- the virtual partner walks along only when no real friend is here (online Duo shows the friend instead): another
    -- cat, a little smaller, in the colour five along from the player's
    if A.coop() and not A.online() then
        local pl = { c = ((V.look and V.look.c or 0) + 5) % 10 }
        local ox, oy = A.sepOf(pal, cat)
        local an, yw = posed("pal", pal.x, pal.y, cat.path == nil, cat.path and "Walk" or "IdleA")
        walker("pal", A.lookModel(pl), pal, cat.path ~= nil, A.CAT_S * .85, { anim = an, yaw = yw, ox = ox, oy = oy })
    end
    -- the friend's cat in its own look; drawn beside this player's cat when the two stand on one spot (2026-12-01 user:
    -- "멀티에서 두 캐릭터가 겹쳐있는 문제": both start on the server's one spawn point and go to the same stations)
    for id, o in pairs(peers) do
        local ox, oy = A.sepOf(o, cat)
        local an, yw, rs = posed("p" .. tostring(id), o.x, o.y, not o.walking, o.walking and "Walk" or "IdleA", not o.walking)
        walker("p" .. tostring(id), A.lookModel(o.look), o, o.walking, A.CAT_S, { anim = an, yaw = yw, acc = A.lookAcc(o.look) or "", ox = ox, oy = oy, rest = rs })
    end
    -- the lamps' heads: a small bright core and a wider soft ring where the light comes from, as strong as the evening
    -- (the prototype's points). Each stands out along the line to the camera (h[6] world units: up by the camera's
    -- height angle, toward it by the rest), so the lamp's own opaque glass does not hide it.
    local el = math.rad(R3.elev or 50); local ch, cv = cos(el), sin(el)
    local tx, ty = -syw * ch / 32, cyw * ch / 23.5
    for _, h in ipairs(heads) do
        local k = h[4] * lamp
        local x, y, hh = h[1] + tx * h[6], h[2] + ty * h[6], h[3] + cv * h[6]
        local c = add(h[5], "fx_glow", x, y, hh + .01, 0, 1); c.sx, c.sz, c.raw = .7 * k, .7 * k, true
        local o = add(h[5] .. "o", "fx_glow", x, y, hh, 0, 1); o.sx, o.sz, o.raw = 1.7 * k, 1.7 * k, true
    end
    -- every pool of light in sight stands (2026-11-24: the cap of 18 is lifted again, by request)
    for i = 1, #glows do
        local g = glows[i]; local d = 2 * (.8 + 1.1 * g[3]) * (.55 + .45 * lamp)
        local o = add("gl" .. i, "fx_glow", g[1], g[2], .06 + i * .0004, 0, 1); o.sx, o.sz, o.raw = d, d, true
    end
    if V.sc then A.sceneClear(it) elseif R3.fh then R3.fh = nil end
    A.layWay(add, near)
    A.lightItems(it, add, near)
    R3.Sync(it)
end

-- ---- the Single / Multi camp (2026-11-22, the prototype''s HealingForestV2 rules; FMRules decides everything, and
-- what cannot be read off the state comes in S.ui). Here: the config of the mode, the spots of gathering buildings,
-- the build window, putting things down, moving and taking them away, clearing trees, the workshop and the peddler. ----
local C0 = nil
function A.v2() return V.gm == "single" or V.gm == "multi" end   -- every camp plays the wide-land rules (2026-11-29)
function A.useCfg()
    if not C0 then return end
    P.useMini(C0.mini)
    if A.v2() and C0.v2 then
        local own = { plots = { workshop = C0.plots.workshop }, blueprints = {}, blueprintOrder = {} }
        -- a room of two has a guide of its own (FMRules V.co, 2026-12-01): its length, wording and what each step allows
        local co = V.gm == "multi" and C0.v2.co or nil
        if co then own.tutSteps = co.tutSteps; own.tutText = co.tutText; own.tutAllow = co.tutAllow end
        C = setmetatable(own, { __index = function(_, k) local v = C0.v2[k]; if v ~= nil then return v end; return C0[k] end })
    else C = C0 end
end
function A.spots()
    if not A.v2() then
        -- Quick: the carrot and mushroom spots stand with the garden and the log where they were put (2026-11-27)
        if not S.bpos then return C.spots end
        local list = {}
        for _, s in ipairs(C.spots) do
            local at = s.need and S.bpos[s.need]
            if at then local m = {}; for k, v in pairs(s) do m[k] = v end; m.x, m.y = at.x, at.y; list[#list + 1] = m else list[#list + 1] = s end
        end
        return list
    end
    if not S.placed then return C.spots end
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
-- 2026-11-29 (models_v4, Tripo H3.1): 별 등 -> brass lantern, 빛나는 버섯 -> oil stove, 줄전구 -> two posts with a string of bulbs
-- (the fixed posts round the hall and the Scene's HF3D_bulbs stay: they are the hall's own lights, not this decoration),
-- 화분 -> drinks crate, 통나무 벤치 -> lying log (the log bench left the game the same day), 풀숲 -> pile of green leaves, 대기 벤치 -> director's chair, 선착장 -> cookie
-- wagon, 해변 텐트 -> yacht, 테이블 -> log table with two stools; 둥근 가로등 is new. The camp's own tent and logs on the land
-- (LANDMODEL) keep their old models.
-- 2026-12-24 (user: "캐릭터에 비해 일부 가구 크기가 좀 작은거같아 (홀에 배치된 테이블, 아궁이 등)"): the table, the fires, the oven and the small
-- decorations a quarter to a third bigger; the stools go with the table (A.TABLE_S in A.seatOf)
A.TABLE_S = 1.25
local PUTMODEL = { campfire = { "bigfire", .95 }, lantern = { "post_lantern", 1 }, starlamp = { "brasslantern", 1.3 }, lights = { "bulbline", 1 }, deck = { "stage", .9 },
    glowmush = { "stove", 1.3 }, pot = { "crate", 1.3 }, grass = { "leafpile", 1 }, bench = { "chair", 1.3 }, dock = { "cart", 1 },
    oven = { "oven", 1.3 }, gramophone = { "gramophone", 1 }, hammock = { "hammock", 1.25 }, swing = { "swing", 1.3 }, fountain = { "fountain", 1.3 }, woodpile = { "woodpile", 1.25 },
    tent = { "yacht", 1 }, table = { "logtable", A.TABLE_S }, streetlight = { "streetlight", 1 },
    camp_cherry = { "tree_cherry", 2.5 }, camp_bush = { "bush_flower_lite", 1.35 }, camp_rocks = { "rock_group_lite", 1.3 },
    path = { "tile_path", 1 }, stonepath = { "tile_stonepath", 1 }, flowers = { "tile_flowers", 1 }, sand = { "tile_sand", 1 } }
function A.modelOf(t) return PUTMODEL[t] or { t, 1 } end
-- a thing's picture for the build window (2026-12-13): the thumbnail of the model it is drawn with, if there is one
function A.thumbOf(t) if t == "gramophone" then return "u_gram" end; local k = "bt_" .. A.modelOf(t)[1]; if R[k] then return k end end
function A.nameOf(t) if t == "table" then return "테이블" end; local d = C.bld and (C.bld[t] or C.dec[t]); if not d and C.blueprints then d = C.blueprints[t] end; return d and d.name or t end
-- the placing grid: V2's snap, also on the one-screen camp (Quick and Duo have no snap of their own)
function A.snap2() return C.snap or (C0 and C0.v2 and C0.v2.snap) or { dx = 32 / 1280, dy = 32 / 720 } end
-- where a Quick blueprint stands: where the player put it (FMRules S.bpos, 2026-11-27), else its old plot
function A.plotOf(id) return (S.bpos and S.bpos[id]) or C.plots[id] end
function A.costLine(t)
    local b = C.bld[t]; local cost = (S.ui and S.ui.cost[t]) or 0
    if b then return "나무 " .. b.wood .. " · 돌 " .. b.stone .. " · " .. cost .. " G" end
    return cost .. " G"
end
-- The build window: gathering buildings, facilities, decorations (and the table).
-- Same as the prototype's buildSheet (camp3d_game.html): a line of what is at hand, the mood's tip and what opens next,
-- three tabs, and per row what it costs, what it gives and where it may stand. The table is a facility.
-- sub: the second row of tabs (2026-11-29): gathering buildings and facilities by where they may stand (hall, beach,
-- forest; a zone with nothing of the tab is left out, so gathering has beach and forest only), decorations by kind
-- (light, floor, prop: FMRules dec kind). The last one chosen of each tab is kept (V.subs). (Wiping painted spots
-- before they are laid is a button of the placing screen, not a tab: A.paintWipe.)
-- The window keeps one size whatever the tab (2026-11-29 user: "건설 창 크기가 항목 수에 따라 달라져"): SHEET_ROWS rows a
-- page, an empty place where a page has fewer, the rest on further pages (이전 / 다음; the page of each tab: V.pages).
local ZONETABS = { { "hall", "홀" }, { "beach", "해변" }, { "forest", "숲" } }
-- 2026-12-13 (user: "꾸미기 종류에서 보석은 제거하고, 보석으로 살 수 있는 아이템은 기본적으로 보여준 뒤 비활성화 상태로 남겨둬.
-- 보석으로 사게 되면 그때 활성화로 표시해줘"): no gem tab; the gem shop's decorations stand among the props, greyed out
-- until bought
local DECOTABS = { { "light", "조명" }, { "floor", "바닥" }, { "prop", "소품" } }
local SHEET_ROWS = 5
function A.subTabs(tab)
    if tab == 3 then return DECOTABS end
    local list = {}
    for _, z in ipairs(ZONETABS) do
        local any = tab == 2 and z[1] == "hall"   -- the table stands in the hall
        for _, t in ipairs(C.bldOrder or {}) do local d = C.bld[t]; if (d.node ~= nil) == (tab == 1) and d.zone == z[1] then any = true end end
        if any then list[#list + 1] = z end
    end
    return list
end
function A.buildSheet(tab, sub, page)
    if S.open then A.say("밤에는 지을 수 없어요 · 건설은 낮에 해요"); return end
    if not S.builds.workshop then A.say("먼저 목공소를 고쳐요"); return end
    V.tab = tab; local items = {}
    local subs = A.subTabs(tab)
    V.subs = V.subs or {}; if sub then V.subs[tab] = sub end
    sub = V.subs[tab]; local known = false
    for _, s in ipairs(subs) do if s[1] == sub then known = true end end
    if not known then sub = subs[1] and subs[1][1] or "" end
    V.pages = V.pages or {}; local pk = tab .. ":" .. sub
    if page then V.pages[pk] = page end
    local u = S.ui or { open = {}, count = {}, cost = {} }
    local m = u.mood or 0
    local tip = floor(min(C.moodMax or .1, floor(m / (C.moodStep or 10)) * (C.moodTip or .02)) * 100 + .5)
    local nx, nr = nil, nil
    for _, t in ipairs(C.bldOrder) do local d = C.bld[t]; if not u.open[t] and (not nr or d.rep < nr) then nx, nr = d.name, d.rep end end
    for _, t in ipairs(C.decOrder) do local d = C.dec[t]; if not u.open[t] and (not nr or d.rep < nr) then nx, nr = d.name, d.rep end end
    -- 2026-12-13 (user: "너무 많은 설명은 제거해줘. 제목은 건설, 그 아래에 있는 설명은 제거, 건물은 건설 게임 ~~ 이 설명도
    -- 제거. 이전 / 다음 버튼과 닫기 버튼은 서로 다른 열에 있도록 해줘. 건설할 대상에 대해 이미지도 같이 표시해줘"): the line of
    -- what is at hand and the note under the cards are gone, each card shows the thing's picture (A.thumbOf), the pages
    -- have a line of their own and 닫기 one under it
    local function tabBtn(i, label) return { label, function() A.buildSheet(i) end, true, tab == i and "ember" or "ghost" } end
    items[1] = { row = "종류", tabs = 1, btns = { tabBtn(1, "채집 건물"), tabBtn(2, "시설"), tabBtn(3, "꾸미기") } }
    local sb = {}
    for i, s in ipairs(subs) do sb[i] = { s[2], function() A.buildSheet(tab, s[1]) end, true, sub == s[1] and "ember" or "ghost" } end
    items[2] = { row = tab == 3 and "꾸미기 종류" or "놓는 곳", tabs = 2, btns = sb }
    local rows = {}
    if tab == 3 then
        for _, t in ipairs(C.decOrder) do
            local d = C.dec[t]
            local kind = d.kind == "gem" and "prop" or (d.kind or "prop")
            if not d.ped and kind == sub then
                local owned = not d.gem or A.owns(t)
                local late = A.locked(t); local open = u.open[t] == true and not late and owned; local cost = u.cost[t] or d.cost or 0; local n = 0
                for _, q in ipairs(S.placed or {}) do if q.type == t then n = n + 1 end end
                rows[#rows + 1] = { img = A.thumbOf(t), row = d.name, small = open and ((d.gem and "보석 상점에서 샀어요" or (cost .. " G · 분위기 +" .. (d.mood or 0))) .. " · 놓은 수 " .. n .. " · 어느 구역에나") or (not owned and "보석 상점에서 사면 놓을 수 있어요" or (late and "수달 이웃을 들인 뒤에 열려요" or ("평점 " .. d.rep .. "에 열려요"))), dim = not open,
                    btns = { { "놓기", function() A.closeSheet(); A.putStart(t) end, open and A.pass("build") and (S.coins >= cost or (S.cheat and S.cheat.bfree)) } } }
            end
        end
    else
        if tab == 2 and sub == "hall" then
            local n, cap = #S.tables, A.tableCap(); local cost = u.cost.table or 0
            rows[#rows + 1] = { img = A.thumbOf("table"), row = "테이블 " .. n .. " / " .. cap,
                small = n >= cap and (S.star + 1 < C.tableMax and "이웃이 한 명 더 오면 하나 더 놓을 수 있어요" or "더 놓을 수 없어요") or (cost .. " G · 손님 자리 +1 · 홀 · 건설 게임 없음"),
                btns = { { "놓기", function() A.closeSheet(); A.putStart("table") end, n < cap and A.pass("table") and (S.coins >= cost or (S.cheat and S.cheat.bfree)) } } }
        end
        for _, t in ipairs(C.bldOrder) do
            local d = C.bld[t]
            if (d.node ~= nil) == (tab == 1) and d.zone == sub then
                local late = A.locked(t); local open = u.open[t] == true and not late; local n = u.count[t] or 0; local mx = d.max or 1; local cost = u.cost[t] or 0
                local ok = open and n < mx and A.pass("build") and ((S.cheat and S.cheat.bfree) or (S.inv.wood >= d.wood and S.inv.stone >= d.stone and S.coins >= cost))
                local zone = (C.zones and C.zones.names and C.zones.names[d.zone]) or ""
                rows[#rows + 1] = { img = A.thumbOf(t), row = d.name .. (mx > 1 and (" " .. n .. " / " .. mx) or (n > 0 and " · 지었어요" or "")),
                    small = open and ("나무 " .. d.wood .. " · 돌 " .. d.stone .. " · " .. cost .. " G · " .. (d.node and (C.itemName[d.node] .. " 채집 지점 +1") or (d.effect or "")) .. " · " .. zone) or (late and "수달 이웃을 들인 뒤에 열려요" or ("평점 " .. d.rep .. "에 열려요")),
                    btns = { { n >= mx and "완성" or "짓기", function() A.closeSheet(); A.putStart(t) end, ok } } }
            end
        end
    end
    if #rows == 0 then rows[1] = { row = "여기에 놓을 것이 없어요" } end
    -- 2026-12-13 (compact HUD): the window is a drawer at the right with the rows as cards, two by two, four a page
    local per = 4
    local pages = max(1, ceil(#rows / per)); local pg = clamp(V.pages[pk] or 1, 1, pages); V.pages[pk] = pg
    for i = (pg - 1) * per + 1, pg * per, 2 do items[#items + 1] = { pair = { rows[i], rows[i + 1] }, h = 108 } end
    items[#items + 1] = { row = pg .. " / " .. pages .. "쪽", btns = {
        { "이전", function() A.buildSheet(tab, sub, pg - 1) end, pg > 1, "ghost" }, { "다음", function() A.buildSheet(tab, sub, pg + 1) end, pg < pages, "ghost" } } }
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, enabled = true, ghost = true }
    A.openSheet("건설", items, function() A.buildSheet(V.tab or 1) end); V.sheet.theme = "build"   -- in the middle of the screen (2026-12-13 user), not the drawer at the right
end
-- A thing in hand: it follows the finger on the grid; the server says whether it may stand there (Probe).
function A.putStart(t, ref)
    local x, y = .5, .6
    if ref then x, y = ref.x, ref.y elseif R3 then x, y = R3.fx, R3.fy + .08 end
    V.place = { v2 = true, type = t, id = ref and ref.id or nil, table = ref and ref.table or nil, free = ref and ref.free or nil, r = (ref and tonumber(ref.r)) or 0 }
    V.edge = nil
    A.putAt(x, y)
    local p = V.place
    if ref and (ref.id or ref.table) then if R3 then R3.Look(p.x, p.y - .08); R3.Clamp() end; return end
    -- a new thing starts on the free place nearest the middle of the view (the prototype's freeNear, asked of the server)
    local sx, sy = p.x, p.y
    A.send("Free", { type = t, x = sx, y = sy, dx = A.snap2().dx, dy = A.snap2().dy }, function(r)
        if V.place ~= p or p.x ~= sx or p.y ~= sy then return end
            -- no free place found: the thing stays in hand where it is (red), to be dragged to a place the player sees
        -- (2026-11-24 user: "공간이 있음에도 배치할 공간이 없다"고 했다)
        if r.none then A.say(A.nameOf(t) .. " 놓을 빈 땅을 못 찾았어요 · 끌어서 자리를 찾아요"); return end
        if r.ok and r.x then A.putAt(r.x, r.y); if R3 then R3.Look(p.x, p.y - .08); R3.Clamp() end end
    end)
end
function A.putAt(x, y)
    local p = V.place; local sn = A.snap2()
    x = floor(x / sn.dx + .5) * sn.dx; y = floor(y / sn.dy + .5) * sn.dy
    if p.x == x and p.y == y then return end
    p.x, p.y = x, y; p.ok = nil; p.why = nil
    local skip = p.id; if p.type == "table" then skip = p.table end
    A.send("Probe", { type = p.type, x = x, y = y, skip = skip }, function(r)
        local q = V.place
        if q and q.v2 and q.x == x and q.y == y then q.ok = r.ok == true; q.why = r.say end
    end)
end
-- 2026-12-13 (user: "바닥에서 어느 위치에 설치할 수 있는지 격자 표시로 보여줘"): round the thing in hand every cell of the
-- placing grid it may stand on is a pale green square (a little smaller than its cell, so the gaps draw the grid); a
-- cell where it may not stand is left bare. The server answers for 21 x 17 cells at once (FMServer ProbeGrid, the same
-- FMRules WhyNot as Probe); they are asked again when the hand has gone 4 cells away, the type changed or something was
-- laid or taken up. The 13 x 9 cells nearest the hand are drawn. (The zone box this replaced stays for the Quick mode.)
-- (same day, user: "설치되는 위치의 격자 색상을 바꿔서 자리를 얼마나 차지하는지 보여줘"): the cells under the thing in hand
-- (their middles inside its foot, A.footOf, as FMRules WhyNot measures it) are orange squares (fx_cell, a copy of fx_zone
-- with a warm picture and a firm rim) instead of green; hand: the thing in hand is shown (not while painting)
-- (the round patches are gone since: the cells under the hand are red (fx_cellno) where the place is refused or while
-- wiping, and the standing decorations painted so far (stand) have their own orange cells)
function A.placeGrid(P, ty, add, hand, stand)
    local sn, gd = A.snap2(), P.grid
    local n = #(S.placed or {}) + #S.tables
    if (not P.gridAsk or now - P.gridAsk > 2) and (not gd or gd.t ~= ty or gd.n ~= n or abs(P.x - gd.x) > 4 * sn.dx or abs(P.y - gd.y) > 3 * sn.dy) then
        P.gridAsk = now; local skip = P.id; if ty == "table" then skip = P.table end
        A.send("ProbeGrid", { type = ty, x = P.x, y = P.y, dx = sn.dx, dy = sn.dy, ni = 10, nj = 8, skip = skip }, function(r)
            P.gridAsk = nil
            if V.place == P and r and type(r.bits) == "string" then P.grid = { t = ty, n = n, x = tonumber(r.x) or P.x, y = tonumber(r.y) or P.y, ni = tonumber(r.ni) or 10, nj = tonumber(r.nj) or 8, bits = r.bits } end
        end)
    end
    local f = A.footOf(ty)
    local spots = {}
    if hand or P.wipe then spots[1] = { P.x, P.y, (P.ok == false or P.wipe) and "fx_cellno" or "fx_cell" } end
    if stand then for _, c in ipairs(P.cells or {}) do spots[#spots + 1] = { c.x, c.y, "fx_cell" } end end
    local function under(x, y)
        for _, s in ipairs(spots) do if abs(x - s[1]) <= f[1] + 1e-6 and abs(y - s[2]) <= f[2] + 1e-6 then return true end end
        return false
    end
    local m = 0
    for _, s in ipairs(spots) do
        for j = -floor(f[2] / sn.dy + 1e-6), floor(f[2] / sn.dy + 1e-6) do for i = -floor(f[1] / sn.dx + 1e-6), floor(f[1] / sn.dx + 1e-6) do
            m = m + 1; local z = add(s[3] .. m, s[3], s[1] + i * sn.dx, s[2] + j * sn.dy, .11); z.sx, z.sz, z.raw = sn.dx * 32 * .84, sn.dy * 23.5 * .84, true
        end end
    end
    if not gd or gd.t ~= ty then return end
    local k = 0
    for j = -gd.nj, gd.nj do for i = -gd.ni, gd.ni do
        k = k + 1
        if gd.bits:sub(k, k) == "1" then
            local x, y = gd.x + i * sn.dx, gd.y + j * sn.dy
            if abs(x - P.x) <= 6.5 * sn.dx and abs(y - P.y) <= 4.5 * sn.dy and not under(x, y) then
                local z = add("pg" .. k, "fx_zone", x, y, .068); z.sx, z.sz, z.raw = sn.dx * 32 * .84, sn.dy * 23.5 * .84, true
            end
        end
    end end
end
-- a ground tile being painted: the cells the drag went over, shown and not yet paid (A.putDone lays them, the red
-- button drops them). 2026-11-24 user: a drag laid and paid tiles at once, so the red X could not undo them.
-- 2026-11-29 (user): every new decoration is painted this way, not the ground tiles only. A tile keeps paintGap from the
-- tiles of its kind; anything that stands up keeps its foot clear of every other standing decoration's foot (laid or
-- painted), so a drag sets them side by side. All of them stand at the turn the hand has. A peddler's one (free), a
-- thing being moved and a table go down one at a time.
function A.paintNew(p) local d = p and C.dec and p.type and C.dec[p.type]; return d ~= nil and not (p.id or p.table or p.free) end
function A.paintCell(p)
    if not A.paintNew(p) or not p.x then return end
    p.cells = p.cells or {}
    local near
    if C.dec[p.type].ground then
        local gap = C.paintGap or 28
        near = function(x, y) local dx, dy = (x - p.x) * 1280, (y - p.y) * 720; return dx * dx + dy * dy < gap * gap end
        for _, q in ipairs(S.placed or {}) do if q.type == p.type and near(q.x, q.y) then return end end
    else
        local f = A.footOf(p.type)
        near = function(x, y) return abs(x - p.x) < 2 * f[1] - 1e-6 and abs(y - p.y) < 2 * f[2] - 1e-6 end
        for _, q in ipairs(S.placed or {}) do local qd = C.dec[q.type]; if qd and not qd.ground and near(q.x, q.y) then return end end
    end
    for _, c in ipairs(p.cells) do if near(c.x, c.y) then return end end
    local cost = (S.ui and S.ui.cost[p.type]) or 0
    if not (S.cheat and S.cheat.bfree) and (#p.cells + 1) * cost > S.coins then p.poor = true; return end
    p.cells[#p.cells + 1] = { x = p.x, y = p.y }
end
function A.putDone()
    local p = V.place
    if A.paintNew(p) then
        local cells = p.cells or {}
        local ground = C.dec[p.type].ground == true
        -- a standing one with nothing painted goes down where the hand holds it, when it may stand there
        if #cells == 0 and not ground and p.ok == true and p.x then cells = { { x = p.x, y = p.y } } end
        if #cells == 0 then A.say("끌어서 " .. (ground and "깔" or "놓을") .. " 자리를 칠한 다음 초록 버튼을 눌러요"); return end
        -- the green button lays what was painted and ends the placing (2026-11-29 user: a decoration no longer stays in hand)
        V.place = nil; V.edge = nil
        local t, n, back, laid, r = p.type, #cells, 0, 0, p.r or 0
        local unit = ground and "칸" or "개"
        for _, c in ipairs(cells) do
            A.send("Place", { type = t, x = c.x, y = c.y, r = r }, function(res)
                back = back + 1; if res.ok then laid = laid + 1 end
                if back == n then A.say(A.nameOf(t) .. " " .. laid .. unit .. (ground and " 깔았어요" or " 놓았어요") .. (laid < n and (" · " .. (n - laid) .. (ground and "칸은 못 깔았어요" or "개는 못 놓았어요")) or "")) end
            end)
        end
        return
    end
    if not p or p.ok ~= true then if p and p.why then A.say(p.why) end; return end
    local t, x, y = p.type, p.x, p.y
    -- a Quick blueprint: the place is chosen, now its building game (FMRules BuildStart pays and keeps the place)
    if p.quick then V.place = nil; A.build(t, x, y); return end
    if p.id or p.table then
        V.place = nil
        A.send("Move", { id = p.id, table = p.table, x = x, y = y, r = p.r or 0 }, A.sayResult)
    elseif C.bld[t] then
        A.buildGame("ConstructStart", { type = t, x = x, y = y, r = p.r or 0 }, function() end)
    else
        -- a table, or a peddler's decoration, goes down once (2026-11-29: nothing stays in hand after the green button)
        V.place = nil; V.edge = nil
        A.send("Place", { type = t, x = x, y = y, r = p.r or 0 }, A.sayResult)
    end
end
-- Turning the thing in hand (2026-11-29): a quarter turn at a time, by the turn button left of the red X or the R key
-- (the Input Setting action "Dash"). It goes with Place, ConstructStart and Move (FMRules keeps it as r). Ground tiles,
-- choosing what to move and the one-screen blueprints do not turn.
function A.canTurn(p)
    p = p or V.place
    if not p or p.pick or p.quick or not p.type or not A.v2() then return false end
    local d = C.dec and C.dec[p.type]
    return not (d and d.ground)
end
function A.turnPlace()
    local p = V.place
    if not A.canTurn(p) then return false end
    p.r = ((p.r or 0) + 1) % 4
    return true
end
function A.putPointer(kind, x, y)
    local p = V.place; local bx = W - 92
    -- its round buttons act when the finger is let go on the one it came down on (2026-12-24)
    local function round()
        if A.canTurn(p) and hypot(x - (bx - 226), y - (H - 66)) < 44 then return "turn" end
        if A.paintNew(p) and hypot(x - A.wipeX(p), y - (H - 66)) < 44 then return "wipe" end
        if hypot(x - (bx - 113), y - (H - 66)) < 48 then return "no" end
        if hypot(x - bx, y - (H - 66)) < 54 then return "ok" end
    end
    if kind == "down" then p.rb = round(); if p.rb then p.down = false; return end; p.down = true
    elseif kind == "move" and p.rb then return
    elseif kind == "up" then
        local rb = p.rb; p.rb = nil; p.down = false; V.edge = nil
        if not rb or round() ~= rb then return end
        if rb == "turn" then A.turnPlace(); return end
        if rb == "wipe" then A.paintWipe(); return end
        if rb == "no" then
            local n = p.cells and #p.cells or 0
            local ground = C.dec and p.type and C.dec[p.type] and C.dec[p.type].ground
            V.place = nil; V.edge = nil
            A.say(n > 0 and ("칠한 " .. n .. (ground and "칸을 깔지" or "자리에 놓지") .. " 않았어요") or ((p.id or p.table) and "그대로 뒀어요" or "놓지 않았어요")); return
        end
        A.putDone(); return
    end
    if not p.down or y > H - 130 then return end
    A.setEdge(x, y)
    local lx, ly = A.landAt(x, y)
    if lx then
        A.putAt(lx, ly)
        -- new decorations are painted by dragging: every cell the finger goes over is shown, and laid with the green
        -- button; with 지우기 on the drag takes painted spots away again instead
        if p.wipe then A.wipeCell(p) else A.paintCell(p) end
    end
end
-- 지우기 while painting (2026-11-29 user: "배치하는 화면에서 확정하기 전에 지울 수 있게"): a button left of the turn button
-- (left of the red X for ground tiles, which do not turn) switches the finger between painting and wiping. Wiping takes
-- away the painted spots under the finger: nothing has been bought yet, so nothing is paid or given back. What is
-- already laid is not touched here (옮기기 · 해제).
function A.wipeX(p) return W - 92 - (A.canTurn(p) and 339 or 226) end
function A.paintWipe()
    local p = V.place; if not A.paintNew(p) then return false end
    p.wipe = not p.wipe; p.poor = nil
    return true
end
function A.wipeCell(p)
    if not p.cells or not p.x then return end
    local d = C.dec[p.type]
    local f = d.ground and { 16 / 1280, 16 / 720 } or A.footOf(p.type)
    local keep = {}
    for _, c in ipairs(p.cells) do if not (abs(c.x - p.x) < f[1] and abs(c.y - p.y) < f[2]) then keep[#keep + 1] = c end end
    p.cells = keep
end
-- the screen moves on while a finger is held near its edge (placing, clearing): V.edge = { -1/0/1 across, -1/0/1 down }
function A.setEdge(x, y)
    local ex = x < 90 and -1 or (x > W - 90 and 1 or 0); local ey = y < 120 and -1 or (y > H - 190 and 1 or 0)
    V.edge = (ex ~= 0 or ey ~= 0) and { ex, ey } or nil
end
function A.putDraw()
    local p = V.place; local bx = W - 92
    if p.pick then
        G.circ(bx - 113, H - 66, 40, "#e0452a"); G.line(bx - 127, H - 80, bx - 99, H - 52, "#ffffff", 9); G.line(bx - 99, H - 80, bx - 127, H - 52, "#ffffff", 9)
        G.pill(W / 2 - 330, 72, 660, 40, "#22382cee"); G.text("옮기거나 해제할 것을 눌러요 · 빈 곳을 끌면 둘러볼 수 있어요", W / 2, 93, 20, "#fff3d6", "center", 660)
        return
    end
    if p.x then
        local x, y = A.px(p.x, p.y)
        if not R3 then G.ell(x, y, 80, 40, p.ok == true and "#5fe07a99" or (p.ok == false and "#ff6a5a99" or "#ffffff55")) end
    end
    local paint = A.paintNew(p); local ncell = p.cells and #p.cells or 0
    local standing = paint and not C.dec[p.type].ground
    G.circ(bx, H - 66, 46, ((paint and (ncell > 0 or (standing and p.ok == true))) or (not paint and p.ok == true)) and "#3fae3f" or "#9aa79a"); G.shape("check", bx, H - 66, 54, 54, "#ffffff")
    G.circ(bx - 113, H - 66, 40, "#e0452a"); G.line(bx - 127, H - 80, bx - 99, H - 52, "#ffffff", 9); G.line(bx - 99, H - 80, bx - 127, H - 52, "#ffffff", 9)
    -- the turn button: what it does and the turn now (0, 90, 180, 270 degrees)
    if A.canTurn(p) then
        G.circ(bx - 226, H - 66, 40, "#3a6f9e"); G.text("회전", bx - 226, H - 74, 21, "#ffffff", "center", 76)
        G.text(((p.r or 0) * 90) .. "°", bx - 226, H - 50, 17, "#d8ecff", "center", 76)
    end
    -- the wipe button (painting only): lit while the finger wipes
    if paint then
        local wx = A.wipeX(p)
        G.circ(wx, H - 66, 40, p.wipe and "#e8a33a" or "#6b4a32"); G.text("지우기", wx, H - 74, 19, "#ffffff", "center", 76)
        G.text(p.wipe and "켬" or "끔", wx, H - 50, 17, "#ffe8c8", "center", 76)
    end
    -- the line of the prototype's drawPlace
    local t = p.type; local cost = (S.ui and S.ui.cost[t]) or 0
    local line
    if paint then
        local ground = C.dec[t].ground
        line = ncell == 0 and (A.nameOf(t) .. " · 끌어서 " .. (ground and "깔" or "놓을") .. " 자리를 칠해요 (" .. (ground and "한 칸 " or "하나 ") .. cost .. " G)" .. (ground and "" or " · 회전은 모두에"))
            or (A.nameOf(t) .. " " .. ncell .. (ground and "칸" or "개") .. " · " .. (ncell * cost) .. " G · 초록 버튼으로 " .. (ground and "깔기" or "놓기") .. " · 빨간 버튼은 취소" .. (p.poor and " · 돈이 모자라요" or ""))
        if p.wipe then line = "지우기 · 칠한 자리 위를 끌면 빠져요 · " .. ncell .. (ground and "칸" or "개") .. " 남음 · 지우기를 다시 누르면 칠하기" end
    elseif p.id or p.table then line = A.nameOf(t) .. " · 끌어서 자리를 고르고 초록 버튼 · 회전 버튼이나 R 키로 돌려요"
    elseif p.free then line = A.nameOf(t) .. " · 끌어서 자리를 고르고 초록 버튼"
    elseif p.quick then local b = C.blueprints[t]; line = A.nameOf(t) .. " · 끌어서 자리를 고르고 초록 버튼 · 짓기 시작할 때 나무 " .. b.wood .. " · 돌 " .. b.stone .. " · " .. b.cost .. " G"
    else line = A.nameOf(t) .. " · 끌어서 자리를 고르고 초록 버튼 · " .. (C.bld[t] and ("건설 게임을 통과하면 " .. cost .. " G") or (cost .. " G")) end
    local bad = p.ok == false and p.why and not paint
    if bad then line = p.why end
    G.pill(W / 2 - 330, 72, 660, 40, bad and "#7a2a1eee" or "#22382cee"); G.text(line, W / 2, 93, 20, "#fff3d6", "center", 660)
end
-- The build mini-game: nothing is paid until every step is passed (FMRules ConstructStart / FixStart / ConstructDone).
function A.buildGame(action, fields, after)
    if V.lock then return end
    local o = {}; for k, v in pairs(fields) do o[k] = v end
    V.lock = true; fields.duo = A.coop()
    A.send(action, fields, function(res)
        V.lock = false
        if not res.ok then A.sayResult(res); return end
        A.closeSheet(); V.place = nil
        -- cheat "건설 게임 건너뛰기": every step counts as passed at once
        -- V.lock stays on until ConstructDone answers (2026-11-27): in between the camp still showed the building as not
        -- built, so it could be started again and was refused (the end bot did it every time)
        if S.cheat and S.cheat.bskip then
            local sc = {}; for i = 1, #(res.steps or { 1, 2 }) do sc[i] = 100 end
            V.lock = true
            A.send("ConstructDone", { scores = sc }, function(r) V.lock = false; A.sayResult(r); if r.ok then A.tone(784, .15, "triangle") end; if after then after(r) end end)
            return
        end
        V.nextOver = res.over; V.nextPass = { min = C.pass or 60, time = C.passTime or 30 }
        P.start(res.steps or { "saw", "chisel" }, function(_, _, scores)
            V.lock = true
            A.send("ConstructDone", { scores = scores }, function(r)
                V.lock = false
                if r.failed then A.failSheet(action, o, after) else A.sayResult(r) end
                if r.ok then A.tone(784, .15, "triangle") end
                if after then after(r) end
            end)
            A.home()
        end, nil, function() A.send("BuildQuit", {}); A.home() end)
        V.nextOver = nil; V.nextPass = nil
    end)
end
-- a building game that was not passed builds nothing and costs nothing: try again or stop (not in the guide)
function A.failSheet(action, o, after)
    local items = { { p = "통과하지 못해 " .. (action == "FixStart" and "고치지" or "짓지") .. " 못했어요. 자재와 돈은 그대로예요. 몇 번이든 다시 할 수 있어요." } }
    items[2] = { btn = "다시 하기", fn = function() A.closeSheet(); local f = {}; for k, v in pairs(o) do f[k] = v end; A.buildGame(action, f, after) end }
    if not A.guideOn() then items[3] = { btn = "그만두기", fn = A.closeSheet, ghost = true } end
    A.openSheet("아쉬워요!", items)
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
        if d < bd and not t.dirty then bd = d; best = { table = i, type = "table", x = t.x, y = t.y, r = t.r }; kind = "table" end
    end
    if not best then return false end
    -- the prototype's itemSheet: what it is (a gathering building shows its stock), move it, take it down
    local t = best.type; local b = C.bld[t]; local dd = C.dec[t]
    local info
    if kind == "table" then info = "손님 한 팀이 앉는 자리예요."
    elseif dd and dd.gem then info = "보석 상점에서 산 장식"
    elseif dd then info = "꾸미기 · 분위기 +" .. (dd.mood or 0)
    elseif b and b.node then info = C.itemName[b.node] .. " 채집 지점 · 남은 재고 " .. (best.stock or 0) .. " / " .. tostring(A.spotMax(b.node, true))
    else info = (b and b.effect) or "" end
    local items = { { p = info } }
    items[#items + 1] = { btn = "옮기기", fn = function() A.closeSheet(); A.putStart(t, { id = best.id, table = best.table, x = best.x, y = best.y, r = best.r }) end }
    items[#items + 1] = { btn = "해제", fn = function() A.removeSheet(best, kind) end, ghost = true }
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(A.nameOf(t), items)
    return true
end
-- taking a thing down asks first and says what comes back: a building half its wood and stone (no money), a
-- decoration half its price, a table nothing (FMRules Remove decides)
function A.removeSheet(it, kind)
    local t = it.type; local b = C.bld[t]; local dd = C.dec[t]
    local back, warn
    if kind == "table" then back = "돌려받는 것이 없어요"; warn = "손님 자리가 하나 줄어요."
    elseif dd then back = floor((dd.cost or 0) / 2) .. " G"; warn = "분위기가 " .. (dd.mood or 0) .. " 줄어요." end
    if dd and dd.gem then back = "없어요"; warn = "언제든 공짜로 다시 놓을 수 있어요."
    elseif not dd and kind ~= "table" then back = "나무 " .. floor(b.wood / 2) .. " · 돌 " .. floor(b.stone / 2) .. " (돈은 돌려받지 않아요)"; warn = b.node and (C.itemName[b.node] .. " 채집 지점과 남은 재고가 사라져요.") or ("효과(" .. (b.effect or "") .. ")가 바로 사라져요.") end
    local items = { { row = "돌려받는 것", small = back }, { p = warn .. (b and " 다시 지으려면 자재와 돈을 다시 내고 건설 게임을 다시 통과해야 해요." or ((dd and dd.gem) and "" or " 다시 놓으려면 다시 사야 해요.")) } }
    items[3] = { btn = "해제하기", fn = function() A.closeSheet(); A.send("Remove", { id = it.id, table = it.table }, A.sayResult) end }
    items[4] = { btn = "취소", fn = A.closeSheet, ghost = true }
    A.openSheet(A.nameOf(t) .. "을(를) 해제할까요?", items)
end
-- ---- neighbours (FMRules V.nb). The forest is not cut tree by tree; it lies in zones, each kept for one neighbour.
-- 2026-12-09 (user: "영역을 클릭하면 왼쪽에 그 영역에 대한 조건을 보여주고 왼쪽 하단 버튼은 영역 구매 · 텐트 UI와 다음
-- 여행자는 없애 · 구매 버튼만", "재미스미스 게임에도 똑같이"): the neighbour book, as the prototype's. The round
-- notebook icon at the top, or a tap on a tree, opens it: on the right a map of the seven zones (a cell a zone, laid out as the
-- land lies), on the left the zone that was tapped — whose place it is, what it asks (best rating, money; a check when
-- met) and one button that buys it (Party: the neighbour moves in at once, FMRules nbArrive). The land and the houses
-- are drawn from S.cut and S.nb. S.ui.nb[id] = { open, home, tonight, why } says what each zone shows. ----
-- where each zone's cell lies on the map: column, row, rows it spans (4 columns x 3 rows; the camp and the beach are not zones)
local NB_CELL = { nwest = { 0, 0, 1 }, deep = { 0, 1, 2 }, spring = { 1, 0, 1 }, west = { 1, 1, 1 }, swest = { 1, 2, 1 }, north = { 2, 0, 1 }, south = { 2, 2, 1 }, cape = { 3, 0, 1 } }
-- the view goes to zone id's house so its neighbour shows in front of it (2026-12-12: "집 보러 가기" went to the zone's
-- middle, z.look, often far from the house); a zone with no house yet: z.look
function A.nbLook(id)
    if not (R3 and R3.Look) then return end
    local h, z = S.nb and S.nb[id], C.nb[id]
    if type(h) == "table" and h.x then R3.Look(h.x, h.y + .08) elseif z then R3.Look(z.look[1], z.look[2]) end
    R3.Clamp()
end
-- the neighbour that must live here before zone id opens (FMRules api.NbPrev; 2026-12-15 the zones open one by one in nbOrder)
function A.nbPrevWho(id) local o = C.nbOrder or {}; for i, k in ipairs(o) do if k == id and o[i - 1] then return C.nb[o[i - 1]].who end end; return "" end
-- 2026-12-15 (user: "수첩 순서대로 잠금을 해제 ... 동물 실루엣을 보여주고 ... 캠핑 식당은 게임 캐릭터 그림을 넣고. 잠금해제되면
-- 실루엣에서 실제 이미지로 변경", then "시안대로 수첩 화면 구현해줘" on output/mockups/nb_book/nb_book_layout.png): a wide
-- notebook. Along the top the eight neighbours in the order they come (moved in: a gold ring and the sticker; the next:
-- an orange ring, the silhouette and "다음 이웃!"; later: grey, silhouette and a lock); on the left the chosen
-- neighbour's big portrait (a silhouette with "?" until they move in), what it asks and the button; on the right the
-- map, a cell a zone with its order number and neighbour, the camping restaurant cell with the player's cat.
local NB_RING = { otter = "#8fd0ff", rabbit = "#ff8fb0", cat = "#ffac5a", squirrel = "#ffd76a", raccoon = "#8ff2c8", owl = "#c9a6ff", bear = "#d9a066", fox = "#ff9a6a" }
-- a neighbour's sticker: mode "on" in colour, "sil" a dark silhouette, "dim" a faint grey one (K.sticker is defined further down)
function A.nbStk(nbm, cx, cy, size, mode)
    local name = "intro_stk_" .. tostring(nbm); local r = R[name]
    local col = mode == "on" and "#ffffff" or (mode == "dim" and "#1e1b1866" or "#3d3936")
    if r then G.shape(name, cx, cy, size * (r[6] or 1), size, col) else G.circ(cx, cy, size * .4, col) end
end
function A.nbLock(cx, cy, s)
    s = s or 1
    G.circ(cx, cy, 12 * s, "#3a2718"); G.ring(cx, cy - 3 * s, 4.2 * s, "#ffd84a", true); G.rr(cx - 5 * s, cy - 2 * s, 10 * s, 8 * s, "#ffd84a")
end
-- where zone id stands: "home" (moved in), "next" (the first one still to come) or "lock"
function A.nbState(id)
    local ui = (S.ui and S.ui.nb) or {}
    if ui[id] and ui[id].home then return "home" end
    for _, k in ipairs(C.nbOrder or {}) do if not (ui[k] and ui[k].home) then return k == id and "next" or "lock" end end
    return "lock"
end
function A.nbIndex(id) for i, k in ipairs(C.nbOrder or {}) do if k == id then return i end end; return 0 end
-- the order strip along the top
function A.nbStrip(x, y, w, h, f)
    local ids = C.nbOrder or {}; local n = #ids; if n == 0 then return end
    G.rrs(x, y, w, h, "#f3ead6", 16)
    local sw = w / n; local cy = y + 50 * f
    for i, id in ipairs(ids) do
        local z, st = C.nb[id], A.nbState(id); local sx = x + sw * (i - .5)
        if i > 1 then G.text("›", sx - sw / 2, cy, 22, "#b8ab94", "center") end
        if id == V.nbSel then G.circ(sx, cy, 47, "#e8873a33") end
        if st == "home" then G.circ(sx, cy, 40, "#ffd84a"); G.circ(sx, cy, 34, "#fff8e4"); A.nbStk(z.nbm, sx, cy, 56, "on")
        elseif st == "next" then
            G.circ(sx, cy, 44 + 2 * sin(now * 4), "#e8873a44"); G.circ(sx, cy, 40, "#e8873a"); G.circ(sx, cy, 34, "#f6e2c8"); A.nbStk(z.nbm, sx, cy, 52, "sil")
            G.pill(sx - 40, cy - 56, 80, 22, "#e8873a"); G.text("다음 이웃!", sx, cy - 45, 12, "#ffffff", "center", 78)
        else
            G.circ(sx, cy, 40, "#bdb5a8"); G.circ(sx, cy, 34, "#e8e2d8"); A.nbStk(z.nbm, sx, cy, 52, "dim"); A.nbLock(sx + 27, cy + 26, .9)
        end
        G.circ(sx - 30, cy - 28, 11, st == "home" and "#2f5a3d" or "#5a3a22"); G.text(tostring(i), sx - 30, cy - 28, 13, "#ffffff", "center")
        G.text(z.who, sx, y + h - 16 * f, 13 * max(.85, f), st == "lock" and "#8a7f70" or "#3a2718", "center", sw - 4)
        V.buttons[#V.buttons + 1] = { x = sx - sw / 2, y = y, w = sw, h = h, fn = function() A.nbSheet(id) end, on = true, layer = 1 }
    end
end
function A.nbDraw(x, y, w, h, f)
    local ui = (S.ui and S.ui.nb) or {}
    local sel = V.nbSel; local z = C.nb[sel]; local n = ui[sel] or {}
    local lw, gap = 320, 6
    local ts = max(.85, f); local st = A.nbState(sel)
    -- the left card: the chosen neighbour
    G.rrs(x, y, lw, h, "#f6e2b3", 16)
    local px, py = x + lw / 2, y + 74 * f; local pr = 66 * min(1, f)
    G.circ(px, py, pr, st == "home" and (NB_RING[z.nbm] or "#ffd84a") or (st == "next" and "#e8873a" or "#bdb5a8"))
    G.circ(px, py, pr - 7, "#fff8e4")
    if st == "home" then A.nbStk(z.nbm, px, py, pr * 1.48, "on")
    else A.nbStk(z.nbm, px, py, pr * 1.4, st == "next" and "sil" or "dim"); G.outlined("?", px, py + 4, 40, "#ffffff") end
    G.text(z.who, px, y + 160 * f, 24 * ts, "#3a2718", "center", lw - 20)
    local sub = z.name .. " · " .. A.nbIndex(sel) .. "번째 이웃"
    local subc = "#8a6540"
    if st == "home" then sub = z.name .. "에 살고 있어요"
    elseif n.lock then sub = n.why or ("잠김 · " .. A.nbPrevWho(sel) .. " 다음"); subc = "#c0392b"
    elseif S.open then sub = sub .. " · 낮에 맞이할 수 있어요"; subc = "#c0392b"
    elseif n.why then sub = n.why; subc = "#c0392b" end
    G.text(sub, px, y + 185 * f, 13 * ts, subc, "center", lw - 20, 34 * f)
    -- what it does for the camp once it lives here, and how much of it is done today
    if z.help then
        local q = z.help; local hy, hh = y + 206 * f, 70 * f; local n = (S.helped or {})[sel] or 0
        G.rr(x + 10, hy, lw - 20, hh, st == "home" and "#fffaf0" or "#efe6d2")
        G.pill(x + 20, hy + 8 * f, 92, 24 * f, q.when == "낮" and "#f2b84a" or "#5b6fb0"); G.text(q.when .. "에 도와요", x + 66, hy + 20 * f, 13 * ts, q.when == "낮" and "#3a2718" or "#ffffff", "center", 88)
        local tell = q.max and ("하루 " .. q.max .. "번") or (q.when == "밤" and "밤새" or "")
        if st == "home" then
            local at = S.job and S.job[sel]
            tell = at and "지금 일하는 중" or (q.max and ("오늘 " .. n .. " / " .. q.max .. "번") or (S.open and "지금 일하는 중" or "밤이 되면 시작"))
        end
        G.text(tell, x + lw - 22, hy + 20 * f, 13 * ts, st == "home" and "#c0651f" or "#8a7f70", "right", 150)
        G.text(q.text, x + 22, hy + 50 * f, 14 * ts, st == "lock" and "#8a7f70" or "#3a2718", "left", lw - 40, 34 * f)
    end
    local rows
    if st == "home" then rows = { { true, "집터", "정착했어요" } }
    else rows = { { (S.repBest or 0) >= z.rep, "최고 평점 " .. z.rep, (S.repBest or 0) .. " / " .. z.rep }, { S.coins >= z.cost, "정착 비용 " .. z.cost .. " G", "가진 돈 " .. S.coins .. " G" } } end
    local ry = y + 281 * f
    for _, r in ipairs(rows) do
        G.rr(x + 10, ry, lw - 20, 28 * f, r[1] and "#e3ecd2" or "#fff3c9")
        if r[1] then G.shape("check", x + 28, ry + 14 * f, 16, 16, "#5fae3f") else G.circ(x + 28, ry + 14 * f, 6, "#e8873a") end
        G.text(r[2], x + 44, ry + 14 * f, 15 * ts, "#3a2718", "left", 150)
        G.text(r[3], x + lw - 20, ry + 14 * f, 12 * ts, "#8a6540", "right", 110)
        ry = ry + 32 * f
    end
    local by = y + h - 54 * f
    if st == "home" then
        G.button(x + 10, by, lw - 20, 44 * f, "집 보러 가기", function() A.closeSheet(); if R3 and R3.Look then A.nbLook(sel) end end, R3 ~= nil, nil, 1, 18 * ts)
    else
        G.button(x + 10, by, lw - 20, 44 * f, z.cost .. " G에 이웃 맞이하기", function() A.party(sel) end, n.why == nil and not S.open and A.pass("clear"), nil, 1, 18 * ts)
    end
    -- the map: a cell a zone, laid out as the land lies
    local mx, mw = x + lw + 12, w - lw - 12
    local cw, ch = (mw - 3 * gap) / 4, (h - 2 * gap) / 3
    local function cell(c, r, span, color) local cx, cy, hh = mx + c * (cw + gap), y + r * (ch + gap), span * ch + (span - 1) * gap; G.rrs(cx, cy, cw, hh, color, 12); return cx, cy, hh end
    do
        local cx, cy, hh = cell(2, 1, 1, "#f2dfb5")
        G.spr("cat", cx + cw / 2, cy + hh / 2 - 12, hh * .72)
        G.text("캠핑 식당", cx + cw / 2, cy + hh - 15, 13 * ts, "#5a3a22", "center", cw - 8)
    end
    do
        local cx, cy, hh = cell(3, 1, 2, "#bfe0ea"); G.rrs(cx, cy + hh * .55, cw, hh * .45, "#a6d3e2", 12)
        for i = 0, 2 do G.ringE(cx + cw / 2 + (i - 1) * 28, cy + hh * .7 + i * 18, 16, 5, "#ffffff88") end
        G.text("해변", cx + cw / 2, cy + hh * .3, 15 * ts, "#3a5a66", "center", cw - 8)
    end
    for i, id in ipairs(C.nbOrder or {}) do
        local q, c, m = C.nb[id], NB_CELL[id], ui[id] or {}
        if q and c then
            local cx, cy, hh = mx + c[1] * (cw + gap), y + c[2] * (ch + gap), c[3] * ch + (c[3] - 1) * gap
            local s2 = A.nbState(id)
            if id == sel then G.rrs(cx - 4, cy - 4, cw + 8, hh + 8, "#e8873a", 14) end
            G.rrs(cx, cy, cw, hh, s2 == "home" and "#5fae3f" or (s2 == "next" and "#f6e2c8" or "#dcd6cc"), 12)
            local ic = cy + min(hh / 2 - 12, 52)
            A.nbStk(q.nbm, cx + cw / 2, ic, min(64, ch * .5), s2 == "home" and "on" or (s2 == "next" and "sil" or "dim"))
            G.circ(cx + 16, cy + 16, 11, s2 == "home" and "#2f5a3d" or (s2 == "next" and "#e8873a" or "#9a9184"))
            G.text(tostring(i), cx + 16, cy + 16, 13, "#ffffff", "center")
            if s2 == "lock" then A.nbLock(cx + cw - 16, cy + 16, .9) end
            local tc = s2 == "home" and "#ffffff" or (s2 == "next" and "#3a2718" or "#6e665c")
            G.text(q.name, cx + cw / 2, cy + hh - 32 * f, 14 * ts, tc, "center", cw - 8)
            G.text(s2 == "home" and (q.who .. "의 집") or (s2 == "next" and ("평점 " .. q.rep .. " · " .. q.cost .. " G") or "잠김"),
                cx + cw / 2, cy + hh - 14 * f, 11 * ts, s2 == "home" and "#e8f5e0" or tc, "center", cw - 6)
            V.buttons[#V.buttons + 1] = { x = cx, y = cy, w = cw, h = hh, fn = function() A.nbSheet(id) end, on = true, layer = 1 }
        end
    end
end
-- sel: the zone to show (a tapped cell or a neighbour in the strip); without it the one shown last, and at first the
-- next neighbour to come
function A.nbSheet(sel)
    if V.panel or V.place then return end
    local ui = (S.ui and S.ui.nb) or {}
    if type(sel) == "string" and C.nb[sel] then V.nbSel = sel end
    if not (V.nbSel and C.nb[V.nbSel]) then
        V.nbSel = nil
        for _, id in ipairs(C.nbOrder or {}) do if not (ui[id] and ui[id].home) then V.nbSel = id; break end end
        V.nbSel = V.nbSel or (C.nbOrder or {})[1]
    end
    if not V.nbSel then return end
    local items = { { h = 118, draw = A.nbStrip }, { h = 400, draw = A.nbDraw } }
    A.openSheet("이웃 수첩", items, function() A.nbSheet() end); V.sheet.theme = "nb"; V.sheet.nbBook = true
end

-- the wild tree or bush nearest under a point of the screen (nil when none is within reach)
function A.treeAt(x, y)
    if not V.land or not A.v2() then return nil end
    local best, bd = nil, 46
    for _, o in ipairs(V.land) do
        if o.w and not (S.cut and S.cut[tostring(o.id)]) then
            local qx, qy = A.px(o.x, o.y, 1.2 * (o.s or 1) * (o.g or 1)); local d = hypot(x - qx, y - qy)
            if d < bd then bd = d; best = o end
        end
    end
    return best
end
function A.shopSheetV2()
    local items = {}; local title
    if not S.builds.workshop then
        title = "무너진 목공소"
        items[1] = { p = "나무 " .. C.fix.wood .. "개와 돌 " .. C.fix.stone .. "개로 고치면 캠핑장에 건물을 지을 수 있어요. 고치기 게임을 통과해야 고쳐져요. (가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. ")" }
        items[2] = { btn = "고치기", fn = function() A.buildGame("FixStart", {}) end, enabled = S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone and A.pass("workshop") }
    else
        -- 2026-11-29 (user: "나무 베기와 건설은 목공소에서 할 수 있도록 해줘"): building and clearing start here; the two buttons at
        -- the bottom of the screen are gone. The guide's table step opens the build list on its table tab.
        title = "목공소"
        local tableStep = A.guideOn() and A.pass("table")
        items[1] = { p = "여기서 건물을 짓고 도구를 사요. 가진 돈 " .. S.coins .. " G" }
        items[2] = { btn = tableStep and "테이블 놓기" or "건설", fn = function() A.closeSheet(); A.buildSheet(tableStep and 2 or (V.tab or 1), tableStep and "hall" or nil) end, enabled = not A.guideOn() or tableStep }
        -- (the 이웃 수첩 button that stood here is gone, 2026-12-09 user: "목공소에서 이웃수첩은 빼줘"; the round icon at the top opens the book)
        -- what was put down is moved or taken down only from here (2026-11-23 user request; tapping it does nothing)
        items[#items + 1] = { btn = "옮기기 · 해제", fn = function() A.closeSheet(); V.place = { v2 = true, pick = true }; A.say("옮기거나 해제할 것을 눌러요") end, enabled = not A.guideOn(), ghost = true }
    end
    items[#items + 1] = { p = "도구 · 쓸 때마다 닳아요." }
    A.toolRows(items); items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(title, items, A.shopSheetV2)
end
-- 2026-12-28 (user: "행상한테 재료를 팔 수 있게 해줘"): the window has two tabs, what the peddler brought and what it buys. The
-- prices and how many more it takes today are the server's (S.ui.sell); it opens on 사기 every time (A.peddlerSheet).
function A.pedTabs(on)
    local function tab(i, label) return { label, function() V.pedTab = i; A.pedSheetV2() end, true, on == i and "ember" or "ghost" } end
    return { row = "거래", tabs = 1, btns = { tab(1, "사기"), tab(2, "팔기") } }
end
function A.pedSell(k, n)
    if V.selling then return end   -- (one sale at a time: a double tap sells once)
    V.selling = true
    -- (run: this start of the app. Its request numbers begin at 1 again, and the server must not take them for old ones)
    V.run = V.run or now .. ":" .. tostring(S.rev)
    A.send("SellPed", { item = k, n = n, run = V.run }, function(r) V.selling = nil; if r.ok then A.tone(880, .12, "triangle") end; A.again(r) end)
end
function A.pedSellSheet(u)
    local items = { { p = (u.left > 0 and "재료를 사 가요. 오늘 " .. u.left .. "개 더 팔 수 있어요" or "오늘은 더 사지 않아요. 다음에 또 팔아 주세요") .. " · 가진 돈 " .. S.coins .. " G" }, A.pedTabs(2) }
    for _, k in ipairs(C.items) do
        local have, price = S.inv[k] or 0, u.price[k]
        if have > 0 and price then
            local n = min(have, u.left); local btns = {}
            -- (the second button: as many as it still takes)
            if n > 1 then btns[1] = { n .. "개 · " .. n * price .. " G", function() A.pedSell(k, n) end, true, "ember" } end
            table.insert(btns, 1, { "1개 팔기", function() A.pedSell(k, 1) end, n > 0 })
            items[#items + 1] = { row = C.itemName[k] .. " · 1개 " .. price .. " G", small = "가진 것 " .. have .. "개", item = k, btns = btns }
        end
    end
    if #items == 2 then items[3] = { p = "팔 재료가 없어요. 채집해 오면 사 가요." } end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet("행상", items, A.pedSheetV2)
end
function A.pedSheetV2()
    if V.pedTab == 2 and S.ui and S.ui.sell then return A.pedSellSheet(S.ui.sell) end
    local items = { { p = "행상이 오늘 가져온 물건이에요. 가진 돈 " .. S.coins .. " G" }, A.pedTabs(1) }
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
-- 2026-12-13 (user: "손님이 테이블에 앉도록 해줘"): a guest sits on one of the log table's two stools (logtable model:
-- stools at across ±1.3, along ±.6, seat .48 high), by its number, turned with the table like a lamp's head (FMView3D YAW0
-- 180). Returns x, y of the stool and the yaw that faces the table.
A.SEAT_H = .48 * A.TABLE_S
function A.seatOf(g, t, other)   -- other: the table's other stool (the friend a guest came with, A.duoGuest)
    local k = ((g.id % 2 == 0) ~= (other == true)) and -1 or 1
    local a, b = 1.3 * A.TABLE_S * k, .6 * A.TABLE_S * k
    local th = math.rad(180 + (t.r or 0) * 90); local c, s = cos(th), sin(th)
    local x, y = t.x + (a * c + b * s) / 32, t.y + (a * s - b * c) / 23.5
    return x, y, math.deg(math.atan(-(t.x - x) * 32, (t.y - y) * 23.5))
end
function A.step(o, tx, ty, dt, speed)
    local dx, dy = tx - o.x, (ty - o.y) * (H / W); local d = hypot(dx, dy); local s = speed * dt
    if dx ~= 0 then o.face = dx > 0 and 1 or -1 end
    if d <= s then o.x = tx; o.y = ty; return true end
    o.x = o.x + dx / d * s; o.y = o.y + dy / d * s * (W / H); return false
end
-- where the garland stands (FMRules block.garland, S.garAt), nil on the one-screen camp
function A.garAt()
    local K = A.v2() and C.block and C.block.garland; if not K then return nil end
    local p = K.at[S.garAt or 1] or K.at[1]; return { x = p[1], y = p[2], s = K.s, w = K.w, h = K.h }
end
-- a step of a guest on its way to tx, ty, true when it is there (2026-12-25, user: the guests walked through the tables that stood between
-- the road and their own): it goes the way of the cat, round the tables, the garland's wall and whatever else is placed (A.route),
-- and from the last free place straight to its stool or down the road. o.way holds the way until the target or the camp changes.
-- even: a guest coming in walks a longer way so much faster, so that it still sits down when the rules say so.
-- One way is looked for in a frame (V.ways, A.tickLocal; it takes some ms on a phone): a whole party, or everybody at closing time, sets out in turn.
function A.guestStep(o, tx, ty, dt, speed, even)
    if not A.garAt() then return A.step(o, tx, ty, dt, speed) end
    if o.x == tx and o.y == ty then o.way = nil; return true end
    local w = o.way
    if w and now - w.at > 1 then w.at = now; if w.map ~= A.landMap() then w = nil end end
    if not w or w.tx ~= tx or w.ty ~= ty then
        -- (every guest of a table walks the same ways, so a way once found is kept with the map of the camp)
        local map = A.landMap(); map.ways = map.ways or {}
        local key = string.format("%.3f %.3f %.4f %.4f", o.x, o.y, tx, ty); local f = map.ways[key]
        if not f then
            if (V.ways or 0) >= 1 then return false end
            V.ways = (V.ways or 0) + 1
            local pts = A.route(o.x, o.y, tx, ty, true); local e = pts[#pts]
            if e[1] ~= tx or e[2] ~= ty then pts[#pts + 1] = { tx, ty } end
            local k, x, y, l = H / W, o.x, o.y, 0
            for _, q in ipairs(pts) do l = l + hypot(q[1] - x, (q[2] - y) * k); x, y = q[1], q[2] end
            f = { pts = pts, k = clamp(l / max(.001, hypot(tx - o.x, (ty - o.y) * k)), 1, 1.5) }; map.ways[key] = f
        end
        w = { tx = tx, ty = ty, pts = f.pts, k = f.k, i = 1, at = now, map = map }; o.way = w
    end
    local s = speed * dt * (even and w.k or 1)
    while w.i <= #w.pts do
        local q = w.pts[w.i]; local d = hypot(q[1] - o.x, (q[2] - o.y) * (H / W))
        if not A.step(o, q[1], q[2], 1, s) then return false end
        s = max(0, s - d); w.i = w.i + 1
    end
    o.way = nil; return true
end
-- (2026-12-24: the way round what stands there, A.route; pts: the corners of it, the last one is x, y)
function A.walkTo(x, y, after)
    local pts = A.route(cat.x, cat.y, x, y); local e = pts[#pts]
    cat.path = { x = e[1], y = e[2], pts = pts, t0 = now }; cat.after = after
end
function A.home() A.walkTo(C.home.x, C.home.y); cat.path.free = true end
-- 2026-12-24 (user: "일반 땅도 자유롭게 선택해서 이동가능하도록"): a tap on open ground walks the cat there (a drag still
-- moves the view). cat.path.free: a walk with nothing to do at its end, so a guest, a table or a spot may be tapped
-- before it is over (the walk home is one too). What the cat has set out to do for good holds V.lock.
function A.onErrand() return cat.path ~= nil and not cat.path.free end
-- the neighbour's zone at a land point that is still shut (its id), or nil
function A.shutZone(x, y)
    for _, id in ipairs(C.nbOrder or {}) do
        local r = C.nb[id].r
        if x >= r[1] and x < r[3] and y >= r[2] and y < r[4] then
            local u = S.ui and S.ui.nb and S.ui.nb[id]
            return not ((S.nb and S.nb[id]) or (u and u.open)) and id or nil
        end
    end
end
-- ---- where the cat may stand and the way there (2026-12-24, user: "원하는 지점으로 이동할때 이미 배치된 물체와 끼이는 문제를 해결"): the
-- things that stand on the land are boxes (turned with the thing) or rounds of their drawn size, in units of the 3D land
-- (x 32, y 23.5 a whole), and the cat keeps CATR away from them. A walk goes round them: a grid of WC-unit cells over the
-- land, the shortest way through the free ones, its corners pulled straight.
do
local UX, UY, CATR, WC = 32, 23.5, .42, .64
-- half sizes of the models (across, along) before their scale; round: a circle. The others take their building foot.
local HALF = { bigfire = { 1.95, round = true }, logtable = { 1.5, .97 }, oven = { .93, 1.3 }, brasslantern = { .34, .34 }, post_lantern = { .35, .35 },
    streetlight = { .35, .35 }, crate = { .55, .55 }, stage = { 2.2, 1.64 }, workshop = { 2.6, 2 }, market = { 1.8, .85 }, fence = { 1, .13 },
    hammock = { 1.3, .4 }, swing = { .55, 1 }, fountain = { 1, round = true }, flags = { 1.3, .15 }, gramophone = { .5, .6 } }
A.HALF = HALF
local THROUGH = { bulbline = true, flags = true }   -- (strung overhead)
-- slim: the map of the guests (2026-12-25): a table as it really stands, its round top and the two stools (A.seatOf), and less room
-- kept; as boxes with the cat's room a row of tables is one wall, and the guests went a long way round gaps one can see
-- (its cells are smaller, .4 for .64, or a gap between two tables falls between them; so it holds the land round the tables and the road only)
local SLIM, WCS = .2, .4
local function solids(slim)
    local t = {}; local CATR = slim and SLIM or CATR
    local function put(x, y, a, b, r, round) t[#t + 1] = { x, y, a, b, r or 0, round } end
    local function model(x, y, ty, r, m, s)
        m = m or A.modelOf(ty); local h = HALF[m[1]]; local k = s or m[2]
        if THROUGH[m[1]] then return end
        if slim and m[1] == "logtable" then
            local th = math.rad(180 + (r or 0) * 90); local c, s1 = cos(th), sin(th)
            put(x, y, .95 * k + CATR, .95 * k + CATR, 0, true)
            for e = -1, 1, 2 do local a, b = 1.3 * k * e, .6 * k * e; put(x + (a * c + b * s1) / UX, y + (a * s1 - b * c) / UY, .34 * k + CATR, .34 * k + CATR, 0, true) end
        elseif h then put(x, y, h[1] * k + CATR, (h[2] or h[1]) * k + CATR, (r or 0) % 2, h.round)
        else local f = A.footOf(ty); put(x, y, f[1] * .8 * UX, f[2] * .8 * UY, 0) end
    end
    local K = C.block
    if K then
        put(A.COUNTER_X, .365, 1.6 * A.COUNTER_S + CATR, 1.05 * A.COUNTER_S + CATR, 0, true)
        put(K.workshop.x, K.workshop.y, 2.6 + CATR, 2 + CATR, 0)
        if K.fire and A.v2() then model(K.fire.x, K.fire.y, "campfire", 0, { "bigfire", K.fire.s or .74 }) end
        local gl = A.garAt(); if gl then put(gl.x, gl.y, 2.6 * gl.s + CATR, .3 + CATR, 0) end
        if A.peddler() then put(C.peddler.x, C.peddler.y, 1.8 + CATR, .85 + CATR, 0) end
    end
    for _, h in pairs(S.nb or {}) do if type(h) == "table" and h.x then put(h.x, h.y, C.nbHouse.foot[1] * .75 * UX, C.nbHouse.foot[2] * .75 * UY, 0) end end
    for _, p in ipairs(S.placed or {}) do
        local d = C.dec and C.dec[p.type]
        if not (d and (d.ground or d.kind == "floor")) then model(p.x, p.y, p.type, p.r) end
    end
    for _, q in ipairs(S.tables) do model(q.x, q.y, "table", q.r) end
    for _, o in ipairs(V.land or {}) do
        if not o.cover and not (S.cut and S.cut[tostring(o.id)]) and not A.shutZone(o.x, o.y) then   -- (no way leads into a shut zone anyhow)
            local r = (C.landR and C.landR[o.k] or .03) * (o.s or 1) * .7 * UX
            if r > 0 then put(o.x, o.y, r, r, 0, true) end
        end
    end
    return t
end
local function hit(q, x, y)
    local dx, dy = abs(x - q[1]) * UX, abs(y - q[2]) * UY
    if q[5] == 1 then dx, dy = dy, dx end
    if q[6] then return (dx / q[3]) ^ 2 + (dy / q[4]) ^ 2 < 1 end
    return dx < q[3] and dy < q[4]
end
local function onLand(x, y)
    local B = C.bounds
    if not B then return x >= .07 and x <= .93 and y >= .24 and y <= .95 end
    return x >= B.x0 and y >= B.y0 and y <= B.y1 and x <= (y < B.capeY and B.xCape or (y < B.northY and B.xNorth or B.x1))
end
-- may the cat stop here: on the land, in no shut zone and not inside a thing that stands there
function A.canStand(x, y)
    if not onLand(x, y) or A.shutZone(x, y) then return false end
    for _, q in ipairs(solids()) do if hit(q, x, y) then return false end end
    return true
end
-- the grid of the whole land: g[k] true where the cat may be (k = j * nx + i, from 0)
-- It is kept until something on the land changes.
local maps = {}
local function grid(slim)
    local kept = maps[slim and 2 or 1]
    local sig = (A.peddler() and 1 or 0) + #S.tables * 7 + #(S.placed or {}) * 131
    for i, t in ipairs(S.tables) do sig = sig + (t.x * 3.7 + t.y * 11.3 + (t.r or 0) * .13) * i end
    for i, p in ipairs(S.placed or {}) do sig = sig + (p.x * 5.1 + p.y * 17.9 + (p.r or 0) * .17 + (p.id or 0) * .01) * i end
    for _, id in ipairs(C.nbOrder or {}) do sig = sig * 1.01 + (A.shutZone((C.nb[id].r[1] + C.nb[id].r[3]) / 2, (C.nb[id].r[2] + C.nb[id].r[4]) / 2) and 1 or 0); local h = S.nb and S.nb[id]; if type(h) == "table" and h.x then sig = sig + h.x end end
    for _ in pairs(S.cut or {}) do sig = sig + .37 end
    if kept and kept.sig == sig and kept.land == V.land then return kept end
    local B = C.bounds or { x0 = .07, x1 = .93, y0 = .24, y1 = .95 }
    if slim then
        local a, b, c = C.v2.guestX, C.v2.guestX, .9
        for _, q in ipairs(S.tables) do a = min(a, q.x); b = max(b, q.x); c = min(c, q.y) end
        B = { x0 = max(B.x0, a - .32), x1 = min(max(B.x1, B.xCape or 0), b + .32), y0 = max(B.y0, c - .25), y1 = B.y1 }
    end
    local wc = slim and WCS or WC
    local g = { x0 = B.x0, y0 = B.y0, sx = wc / UX, sy = wc / UY, wc = wc, q = solids(slim) }
    g.nx = floor((max(B.x1, B.xCape or 0) - B.x0) / g.sx) + 1; g.ny = floor((B.y1 - B.y0) / g.sy) + 1
    g.sig = sig; g.land = V.land; maps[slim and 2 or 1] = g
    for j = 0, g.ny - 1 do
        local y = g.y0 + j * g.sy
        for i = 0, g.nx - 1 do local x = g.x0 + i * g.sx; g[j * g.nx + i] = onLand(x, y) and not A.shutZone(x, y) end
    end
    for _, q in ipairs(g.q) do
        local ex, ey = q[3], q[4]; if q[5] == 1 then ex, ey = ey, ex end
        for j = max(0, ceil((q[2] - ey / UY - g.y0) / g.sy)), min(g.ny - 1, floor((q[2] + ey / UY - g.y0) / g.sy)) do
            for i = max(0, ceil((q[1] - ex / UX - g.x0) / g.sx)), min(g.nx - 1, floor((q[1] + ex / UX - g.x0) / g.sx)) do
                local k = j * g.nx + i; if g[k] and hit(q, g.x0 + i * g.sx, g.y0 + j * g.sy) then g[k] = false end
            end
        end
    end
    return g
end
function A.landMap() return grid(true) end   -- (the guests' map: another table when something on the land has changed)
local function free(g, x, y)
    if not onLand(x, y) or A.shutZone(x, y) then return false end
    for _, q in ipairs(g.q) do if abs(x - q[1]) < .3 and hit(q, x, y) then return false end end
    return true
end
-- nothing between two points (looked at every .2 units)
local function clear(g, x1, y1, x2, y2)
    local n = ceil(hypot((x2 - x1) * UX, (y2 - y1) * UY) / .2)
    local list = {}
    for _, q in ipairs(g.q) do   -- (only what lies along the way)
        local r = max(q[3], q[4]) / UY
        if q[1] + r > min(x1, x2) and q[1] - r < max(x1, x2) and q[2] + r > min(y1, y2) and q[2] - r < max(y1, y2) then list[#list + 1] = q end
    end
    for i = 1, n - 1 do
        local x, y = x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n
        if not onLand(x, y) or A.shutZone(x, y) then return false end
        for _, q in ipairs(list) do if hit(q, x, y) then return false end end
    end
    return true
end
local function nearest(g, x, y)
    local ci, cj = floor((x - g.x0) / g.sx + .5), floor((y - g.y0) / g.sy + .5); local bk, bd = nil, 1e9
    local function look(i, j)
        if i < 0 or j < 0 or i >= g.nx or j >= g.ny or not g[j * g.nx + i] then return end
        local d = ((g.x0 + i * g.sx - x) * UX) ^ 2 + ((g.y0 + j * g.sy - y) * UY) ^ 2
        if d < bd then bk, bd = j * g.nx + i, d end
    end
    for r = 0, g.nx + g.ny do   -- ring by ring outward, until no farther ring can hold a nearer one
        if bk and (r - 1) * g.wc > sqrt(bd) then break end
        for i = ci - r, ci + r do look(i, cj - r); if r > 0 then look(i, cj + r) end end
        for j = cj - r + 1, cj + r - 1 do look(ci - r, j); look(ci + r, j) end
    end
    return bk
end
local DIR = { { 1, 0, 1 }, { -1, 0, 1 }, { 0, 1, 1 }, { 0, -1, 1 }, { 1, 1, 1.414 }, { 1, -1, 1.414 }, { -1, 1, 1.414 }, { -1, -1, 1.414 } }
-- the cells from a to b (to the one nearest b when b cannot be reached)
local function search(g, a, b)
    local nx = g.nx; local bi = b % nx; local bj = (b - bi) / nx
    local function h(k) local i = k % nx; local dx, dy = abs(i - bi), abs((k - i) / nx - bj); return max(dx, dy) + .414 * min(dx, dy) end
    local cost, from, shut, heap = { [a] = 0 }, {}, {}, { { h(a), a } }
    local best, bh = a, h(a)
    while #heap > 0 do
        local top = heap[1]; local last = table.remove(heap)
        if #heap > 0 then
            local i = 1
            while true do
                local c = i * 2; if c > #heap then break end
                if c < #heap and heap[c + 1][1] < heap[c][1] then c = c + 1 end
                if heap[c][1] >= last[1] then break end
                heap[i] = heap[c]; i = c
            end
            heap[i] = last
        end
        local k = top[2]
        if not shut[k] then
            shut[k] = true; local hk = h(k)
            if hk < bh then best, bh = k, hk end
            if k == b then break end
            local i = k % nx; local j = (k - i) / nx
            for _, d in ipairs(DIR) do
                local ni, nj = i + d[1], j + d[2]
                if ni >= 0 and nj >= 0 and ni < nx and nj < g.ny then
                    local n = nj * nx + ni
                    if g[n] and not shut[n] and (d[3] == 1 or (g[j * nx + ni] and g[nj * nx + i])) then
                        local c = cost[k] + d[3]
                        if not cost[n] or c < cost[n] then
                            cost[n] = c; from[n] = k
                            local v = { c + h(n), n }; local p = #heap + 1
                            while p > 1 do local u = floor(p / 2); if heap[u][1] <= v[1] then break end; heap[p] = heap[u]; p = u end
                            heap[p] = v
                        end
                    end
                end
            end
        end
    end
    local way = {}; local k = best
    while k do table.insert(way, 1, k); k = from[k] end
    return way, best == b
end
-- the corners of the way from (x0, y0) to (x, y), its end last. A place inside a thing: the free place nearest to it (an
-- errand is done from beside the thing). No way at all: straight there, as before.
function A.route(x0, y0, x, y, slim)
    local g = grid(slim); local okGoal = free(g, x, y)
    if okGoal and free(g, x0, y0) and clear(g, x0, y0, x, y) then return { { x, y } } end
    local a = nearest(g, x0, y0); local b = nearest(g, x, y)
    if not a or not b then return { { x, y } } end
    local function at(k) local i = k % g.nx; return { g.x0 + i * g.sx, g.y0 + (k - i) / g.nx * g.sy } end
    local cells, there = search(g, a, b); local all = {}
    for i, k in ipairs(cells) do all[i] = at(k) end
    if okGoal and there then all[#all + 1] = { x, y } end
    local pts, i = {}, 1; local cx, cy = x0, y0
    if not free(g, x0, y0) then pts[1] = all[1]; cx, cy = all[1][1], all[1][2] end   -- (out of the thing first)
    while i <= #all do
        local j = i
        for k = #all, i + 1, -1 do if clear(g, cx, cy, all[k][1], all[k][2]) then j = k; break end end
        if hypot((all[j][1] - cx) * UX, (all[j][2] - cy) * UY) > .05 or j == #all then pts[#pts + 1] = all[j] end
        cx, cy = all[j][1], all[j][2]; i = j + 1
    end
    return pts
end
end
-- where the cat is going (2026-12-24): paw prints left and right along the way, white, fat and with a brown edge (user, 2026-12-25: "발자국은
-- 다시 흰색으로 바꿔주고 대신 좀 두껍게로"; thin cream ones had been taken for the flower beds, brown ones came between) and the plain yellow ring on the tapped place (user, after a leaf wreath had been tried: "나뭇잎 고리로 표시하는건 하지말고 그냥
-- 원래 노란색 위치 찍는걸로")
-- 2026-12-28 (user: "발자국이 데칼 형식으로 월드에 남고, 캐릭터를 가리지 않았으면 좋겠어"): both lie on the ground of the 3D camp now (models fx_paw,
-- fx_ring; they were pictures over the screen), so the cat and whatever else stands before them hides them. The prints the cat
-- has come past stay A.WAY.stay seconds, then grow faint (fx_paw2, fx_paw3) and are gone, 1 second in all (user, the same day: "사라지는
-- 시간은 1초로 해줘"; 6 before); those it never came to go with the way.
-- cap: the most there are, the oldest go first. add, near: A.view3d's own
A.WAY = { stay = .5, fade = .5, cap = 80, size = .8, gap = .027 }
function A.layWay(add, near)
    if V.sc then V.way = nil; return end
    local K, w = A.WAY, V.way; if not w then w = { q = {}, n = 0 }; V.way = w end
    local p, q = cat.path, w.q
    if p ~= w.path then
        local there = w.path and hypot(cat.x - w.path.x, (cat.y - w.path.y) * .734) < .04
        for i = #q, 1, -1 do if not q[i].t then if there then q[i].t = now else table.remove(q, i) end end end
        w.path = p
        if p then
            -- counted back from the far end; r: how far before it
            local pts, new = { { cat.x, cat.y } }, {}; for _, e in ipairs(p.pts or { p }) do pts[#pts + 1] = { e.x or e[1], e.y or e[2] } end
            local side, left, past = 1, .02, 0
            for i = #pts, 2, -1 do
                local a, b = pts[i], pts[i - 1]; local dx, dy = b[1] - a[1], (b[2] - a[2]) * .734; local l = hypot(dx, dy)
                while left < l and #new < K.cap do
                    local k = left / l; w.n = w.n + 1
                    new[#new + 1] = { id = w.n, r = past + left, x = a[1] + (b[1] - a[1]) * k - dy / l * .0068 * side, y = a[2] + (b[2] - a[2]) * k + dx / l * .0068 * side / .734,
                        yaw = math.deg((math.atan2 or math.atan)(-dx, dy)) }
                    side = -side; left = left + K.gap
                end
                left = left - l; past = past + l
            end
            for i = #new, 1, -1 do new[i].at = now + (#new - i) * .008; q[#q + 1] = new[i] end   -- (they come up one after another, from the cat on)
            while #q > K.cap do table.remove(q, 1) end
        end
    end
    -- come past: no further from the end than the cat is
    if p then
        local rem, x, y = 0, cat.x, cat.y
        for _, e in ipairs(p.pts or { p }) do local ex, ey = e.x or e[1], e.y or e[2]; rem = rem + hypot(ex - x, (ey - y) * .734); x, y = ex, ey end
        for _, o in ipairs(q) do if not o.t and o.r >= rem then o.t = now end end
        if p.tap and near(p.x, p.y, 0) then local o = add("wayring", "fx_ring", p.x, p.y, .06); o.sx, o.sz, o.raw = 1.7, 1.7, true end
    end
    for i = #q, 1, -1 do
        local o = q[i]; local f = o.t and (now - o.t - K.stay) / K.fade or 0
        if f >= 1 then table.remove(q, i)
        elseif now >= o.at and near(o.x, o.y, 0) then
            local e = add("way" .. o.id, f <= 0 and "fx_paw" or (f < .5 and "fx_paw2" or "fx_paw3"), o.x, o.y, .05, o.yaw); e.sx, e.sz, e.raw = K.size, K.size, true
        end
    end
end
-- the tap itself: to the point, or, when the cat cannot stop there (sea, shut land, a building), as near to it as it can
-- come (A.route)
function A.walkGround(x, y)
    if V.lock or V.panel or V.sheet or V.place then return end
    local shut = A.shutZone(x, y)
    if shut then A.say(C.nb[shut].who .. " 이웃이 정착하면 열리는 땅이에요") end
    A.walkTo(x, y); cat.path.free = true; cat.path.tap = true
end
-- (2026-12-24, QA: a settlement window that is closed or covered by another one comes back by itself, A.tickLocal: it holds 다음 날)
function A.settleGone() if V.sheet and V.sheet.settle then V.settleShown = nil end end
function A.openSheet(title, items, reopen) A.settleGone(); V.sheet = { title = title, items = items }; V.reopen = reopen end
function A.closeSheet() A.settleGone(); V.sheet = nil; V.reopen = nil end
-- ---- the light effects (2026-12-24, user: "지금 낮과 밤의 조명이 좀 밋밋한거같아 ... 하나씩 켜고 끌 수 있게 스위치 형식 · 낮과 밤에서 각각
-- 조절하면서 테스트"). FMView3D sets the lights, the materials and the Volumes (M.FX); here stand the ones that are things in the
-- camp: rays of light between the trees, small lights in the air round the characters, the shadows a fire throws by
-- night, the rim on every character. None of it touches the rules of the game. ----
do
local WHO = { cat = true, pal = true }
local function isWho(k) return WHO[k] or k:match("^p%d") or k:match("^g%-?%d") or k:match("^gs%d") or k:match("^nbf") end
-- it: everything standing in the camp this frame; add, near: A.view3d's own
function A.lightItems(it, add, near)
    if not R3 or not R3.fxk then return end
    local fxk, yaw = R3.fxk, R3.yaw or 0
    local who, things = {}, {}
    local rim = (fxk.rim or 0) > .02
    for _, o in ipairs(it) do
        if isWho(o.key) then
            who[#who + 1] = o
            -- (not on the penguin guests: 2026-12-25 user "펭귄 손님들이 빛나는건 없애줘"; white as they are, their edge shone all over)
            if rim and not o.model:match("^nb_") and not o.model:match("^guest_") then o.acc = (o.acc and o.acc ~= "") and (o.acc .. ",rim") or "rim" end
        elseif not o.model:match("^tile_") and not o.model:match("^fx_") and not o.model:match("^cover") and o.model ~= "bigfire" and (o.h or 0) < .1 then things[#things + 1] = o end
    end
    -- shadows away from the nearest fire, longer the further off, thinner to nothing at the edge of its light
    local dark = R3.fxNight or 0
    if dark > .02 then
        local fires = {}
        for _, o in ipairs(it) do if o.model == "bigfire" then fires[#fires + 1] = o end end
        if #fires == 0 and V.sc and C.block and C.block.fire then fires[1] = C.block.fire end
        local n = 0
        local function cast(o, wide, tall)
            if n >= 34 then return end
            local bx, by, bd = nil, nil, 81
            for _, f in ipairs(fires) do
                local dx, dy = (o.x - f.x) * 32, (o.y - f.y) * 23.5; local d = dx * dx + dy * dy
                if d < bd and d > .5 then bx, by, bd = dx, dy, d end
            end
            if not bx then return end
            local d = math.sqrt(bd); local k = clamp((9 - d) / 3, 0, 1); if k <= .03 then return end
            n = n + 1
            local s = add("sh" .. o.key, "fx_long", o.x, o.y, .05 + n * .0007, math.deg((math.atan2 or math.atan)(bx, -by)) + sin(now * 7 + n) * .8, 1)
            s.raw = true; s.sx = wide * k; s.sz = tall * (.55 + d * .16) * k * (1 + .05 * sin(now * 9 + n * 2))
        end
        for _, o in ipairs(who) do cast(o, 1.15, 2.1) end
        for _, o in ipairs(things) do
            local h = A.HALF and A.HALF[o.model]
            if h then cast(o, h[1] * 1.7 * o.s, 1.8 * min(1.4, o.s)) elseif o.model:match("^tree") then cast(o, 1, 3.4) else cast(o, 1.3, 1.3) end
        end
    end
    -- rays: beside some of the trees in sight, always the same ones, leaning from where the sun stands
    local rk = fxk.ray or 0
    local spots = {}
    if rk > .02 then
        local cap = floor(4 + rk * 7)
        for _, o in ipairs(V.land or {}) do
            if #spots >= cap then break end
            if o.w and (o.id * 37 + 11) % 5 == 0 and near(o.x, o.y, .06) and not (S.cut and S.cut[tostring(o.id)]) then spots[#spots + 1] = o end
        end
        local a = math.rad(yaw); local lean = -36 * ((R3.sunX or -.7) * cos(a) - (R3.sunZ or -.7) * sin(a))
        for j, o in ipairs(spots) do
            local u = (o.id * 53 % 17) / 17
            local w = (1.3 + 1.5 * u) * (.86 + .14 * sin(now * (.35 + u * .3) + o.id))
            local r = add("ray" .. o.id, "ray", o.x + (.03 + .03 * u) * (o.id % 2 == 0 and 1 or -1), o.y + .05 + .03 * u, 0, yaw, 1)
            r.raw = true; r.tilt = lean * (.85 + .3 * u); r.sx, r.sz, r.s = w, w, 8.5 + 4 * u
        end
    end
    -- the small lights: round each character, rising slowly and going out at the top; a few by the rays as well
    local pk = fxk.spark or 0
    if pk > .02 then
        local k = .8 + .2 * (R3.nightNow or 0)
        local function swarm(key, x, y, n, wide)
            for j = 1, n do
                local ph = (now * (.07 + (j % 5) * .012) + j * .381) % 1
                local a = j * 2.399 + now * (.22 + (j % 3) * .07) * (j % 2 == 0 and 1 or -1)
                local r = wide * (.55 + .45 * ((j * 7) % 10) / 10)
                local s = .34 * k * sin(math.pi * ph) * (.7 + .3 * sin(now * (2 + j % 4) + j * 1.7)) * (.7 + .3 * (j % 3))
                if s > .02 then local o = add("spk" .. key .. j, "spark", x + cos(a) * r / 32, y + sin(a) * r / 23.5, .25 + ph * 2.7, yaw, s); o.raw = true end
            end
        end
        local m = 0
        for _, o in ipairs(who) do
            if near(o.x, o.y) and m < 4 and (o.key == "cat" or V.sc or o.key:match("^p")) then m = m + 1; swarm(o.key, o.x, o.y, o.key == "cat" and floor(4 + pk * 12) or 6, 1.9) end
        end
        for j, o in ipairs(spots) do if j <= 5 then swarm("r" .. o.id, o.x, o.y + .06, 3, 1.6) end end
    end
end
-- the window (a drawer at the right, so the camp stays in sight): day and night apart, each effect with a switch and
-- three steps. The tab also shows the camp at that time of day (V.fxView; only the picture, the game's clock goes on).
A.FXNAME = { shadow = { "그림자", "불빛 반대쪽 바닥에" }, rim = { "가장자리 빛", "고양이와 이웃의 테두리가 밝게" }, ray = { "빛줄기", "나무 사이로 내려오는 빛" }, bloom = { "번지는 빛", "밝은 것 둘레로" },
    spark = { "빛 입자", "반딧불 같은 작은 빛" }, vig = { "비네트", "화면 가장자리를 어둡게" }, grade = { "색 보정", "밝은 곳은 따뜻, 어두운 곳은 푸르게" } }
function A.fxStr()
    if not R3 or not R3.FXKEYS then return V.fxWant or "" end
    if V.fxWant then A.fxTake(V.fxWant) end
    local t = {}
    for _, w in ipairs({ "d", "n" }) do for _, k in ipairs(R3 and R3.FXKEYS or {}) do t[#t + 1] = R3.FX[w][k] end end
    return table.concat(t)
end
function A.fxTake(s)
    -- (the saved settings may come before the 3D view is there: they wait for its first frame, A.view3d)
    if not R3 or not R3.FXKEYS then V.fxWant = #s == 14 and s or nil; return end
    V.fxWant = nil
    if #s ~= 2 * #R3.FXKEYS then return end
    local n = #R3.FXKEYS
    for i, k in ipairs(R3.FXKEYS) do R3.FX.d[k] = tonumber(s:sub(i, i)) or 2; R3.FX.n[k] = tonumber(s:sub(n + i, n + i)) or 2 end
    if R3.Relight then R3.Relight() end
end
local last = { d = {}, n = {} }
local function set(w, k, n)
    local was = R3.FX[w][k]; if was > 0 then last[w][k] = was end
    R3.SetFx(w, k, n); V.setChosen = true; A.setSend(); A.tone(n > 0 and 760 or 440, .06)
end
function A.lightSheet()
    if not R3 or not R3.SetFx then return end
    if V.fxWant then A.fxTake(V.fxWant) end
    local w = V.fxView or ((V.nightK or 0) > .5 and "n" or "d"); V.fxView = w
    local items = { { row = "", tabs = 1, btns = { { "낮", function() V.fxView = "d"; A.lightSheet() end, true, w == "d" and "ember" or "ghost" }, { "밤", function() V.fxView = "n"; A.lightSheet() end, true, w == "n" and "ember" or "ghost" } } } }
    for _, k in ipairs(R3.FXKEYS) do
        items[#items + 1] = { h = 50, fx = k, draw = function(x, y, wd, h, f)
            local nm, n = A.FXNAME[k], R3.FX[w][k]; local on = n > 0
            G.rr(x, y, wd, h, on and "#ffffff" or "#efe6d2")
            G.text(nm[1], x + 14, y + h * .34, 17 * max(.85, f), on and "#3a2718" or "#97866c", "left", 160); G.text(nm[2], x + 14, y + h * .72, 12.5 * max(.9, f), "#8a6540", "left", 200)
            local sx = x + wd - 66
            -- the switch: a track with a round knob
            G.pill(sx, y + h / 2 - 14, 54, 28, on and "#5fae3f" or "#b9b09a"); G.circ(sx + (on and 40 or 14), y + h / 2, 11, "#ffffff")
            V.buttons[#V.buttons + 1] = { x = sx - 6, y = y + 1, w = 66, h = h - 2, fn = function() set(w, k, on and 0 or (last[w][k] or 2)) end, on = true, layer = 1 }
            for i, t in ipairs({ "약", "중", "강" }) do
                local bx = sx - 14 - (4 - i) * 44
                G.rrs(bx, y + h / 2 - 15, 40, 30, n == i and "#ef9040" or "#e6d8b8", 9); G.text(t, bx + 20, y + h / 2, 15, n == i and "#ffffff" or "#7a5a34", "center", 40)
                V.buttons[#V.buttons + 1] = { x = bx - 2, y = y + 1, w = 44, h = h - 2, fn = function() set(w, k, i) end, on = true, layer = 1 }
            end
        end }
    end
    local function all(n) return function() for _, k in ipairs(R3.FXKEYS) do local was = R3.FX[w][k]; if was > 0 then last[w][k] = was end; R3.FX[w][k] = n and (last[w][k] or 2) or 0 end; R3.Relight(); V.setChosen = true; A.setSend(); A.tone(600, .06) end end
    items[#items + 1] = { h = 46, draw = function(x, y, wd, h, f)
        local b = (wd - 16) / 3
        G.button(x, y + 2, b, h - 8, "모두 켜기", all(true), true, nil, 1, 16); G.button(x + b + 8, y + 2, b, h - 8, "모두 끄기", all(false), true, "ghost", 1, 16)
        G.button(x + 2 * (b + 8), y + 2, b, h - 8, "닫기", A.closeSheet, true, "ember", 1, 16)
    end }
    A.openSheet("빛 효과", items, A.lightSheet); V.sheet.drawer = true; V.sheet.light = true; V.sheet.theme = "set"
end
end
-- ---- the settings window (2026-12-02): loudness of the music and of the effects, each 끔 · 작게 · 보통 · 크게 (V.bgmK,
-- V.sfxK: 0 .. 1, saved per account by FMServer Prefs), and the player's account number at the foot (Player.userId; the number the
-- project's DataTable CheatUsers lists accounts by). ----
A.LOUD = { { "끔", 0 }, { "작게", .35 }, { "보통", .7 }, { "크게", 1 } }
function A.accountId()
    if not V.uid then
        pcall(function()
            local me = this.serviceApi.playerService.localPlayer
            if me and me.userId ~= nil then V.uid = tostring(me.userId) end
        end)
    end
    return V.uid
end
-- (2026-12-24: a third part, the light effects by day and by night, a digit each; a room server that knows two parts only drops it)
function A.setStr() local t = A.fxStr(); return string.format("%d|%d", floor((V.bgmK or 1) * 100 + .5), floor((V.sfxK or 1) * 100 + .5)) .. (t ~= "" and ("|" .. t) or "") end
function A.setSend() if this.Server then pcall(function() this.scriptObject:CallServer(this.Server, "Prefs", A.setStr()) end) end end
-- the settings the server keeps: taken unless they were changed here in this visit (then the server is told again)
function A.setTake(s)
    if V.setChosen then if s ~= A.setStr() then A.setSend() end; return end
    local a, b, c = tostring(s):match("^(%d+)|(%d+)|?(%d*)$")
    if c and c ~= "" then A.fxTake(c) end
    if a then V.bgmK = clamp(tonumber(a) / 100, 0, 1); V.sfxK = clamp(tonumber(b) / 100, 0, 1) end
end
-- the player's own record over all their camps (FMServer Record): V.rec = { state, best, day, star, served, ends }
function A.openRecord()
    V.recAt = now
    if this.Server then pcall(function() this.scriptObject:CallServer(this.Server, "Record") end) end
    A.recordSheet()
end
function A.recordSheet()
    local r, items = V.rec, { { p = "새 게임을 시작해도 남는 내 기록이에요." } }
    if r and r.best then
        items[#items + 1] = { row = "하루 최고 매출", right = r.best .. " G" }
        items[#items + 1] = { row = "지금까지 서빙한 요리", right = r.served .. "접시" }
        items[#items + 1] = { row = "가장 오래 운영한 캠핑장", right = r.day .. "일차" }
        items[#items + 1] = { row = "엔딩을 본 캠핑장", right = r.ends .. "곳" }
    elseif (r and r.state == "err") or now - (V.recAt or now) > 9 then items[#items + 1] = { p = "지금은 기록을 불러올 수 없어요. 나중에 다시 열어 주세요." }
    else items[#items + 1] = { p = "기록을 불러오는 중이에요…" } end
    if V.gm == "multi" then items[#items + 1] = { p = "같이하기에서는 방 주인의 기록에 쌓여요." } end
    if S and (S.cheated or S.cheat) then items[#items + 1] = { p = "치트를 쓴 캠핑장은 기록하지 않아요." } end
    items[#items + 1] = { btn = "돌아가기", fn = A.settingsSheet, ghost = true }
    A.openSheet("내 기록", items, A.recordSheet); V.sheet.record = true
end
-- back to the main screen (2026-12-02 user): asked first; only by day, since guests are not kept in a saved camp
function A.leaveSheet()
    local items = { { p = "메인 화면으로 돌아갈까요?" } }
    if V.gm == "multi" then items[#items + 1] = { p = "방 주인이 나가면 친구도 함께 메인 화면으로 돌아가요." } end
    items[#items + 1] = { btn = "메인 화면으로", fn = function() A.closeSheet(); A.leave() end }
    items[#items + 1] = { btn = "취소", fn = A.settingsSheet, ghost = true }
    A.openSheet("메인 화면", items)
end
function A.settingsSheet()
    local items = {}
    local function loud(label, key)
        local cur, btns = V[key] or 1, {}
        for i, o in ipairs(A.LOUD) do
            btns[i] = { o[1], function() V[key] = o[2]; V.setChosen = true; A.setSend(); A.settingsSheet(); if key == "sfxK" then A.tone(660, .08) end end, true, math.abs(cur - o[2]) < .01 and "ember" or "ghost" }
        end
        items[#items + 1] = { row = label, btns = btns }
    end
    loud("배경음", "bgmK"); loud("효과음", "sfxK")
    if R3 and R3.SetFx then items[#items + 1] = { row = "빛 효과", btns = { { "낮·밤 조절하기", A.lightSheet, true, "ember" } } } end
    if A.feat("Record") then items[#items + 1] = { btn = "내 기록 보기", fn = A.openRecord } end
    if A.feat("GoMain") then items[#items + 1] = { btn = S.open and "메인 화면으로 (낮에만)" or "메인 화면으로", fn = A.leaveSheet, enabled = not S.open } end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    items[#items + 1] = { p = "계정 아이디  " .. (A.accountId() or "확인하는 중이에요") }
    A.openSheet("환경설정", items, A.settingsSheet); V.sheet.theme = "set"
end
function A.again(r) A.sayResult(r); if V.sheet and V.reopen then V.reopen() end end
function A.toolRows(items)
    for _, t in ipairs(C.toolOrder) do
        local o = C.tools[t]; local n = S.tools[t]; local mx = A.toolMax(t); local btns = {}
        if n < mx then btns[#btns + 1] = { (n > 0 and "충전 " or "사기 ") .. o.cost .. " G", function() A.send("BuyTool", { tool = t }, A.again) end, S.coins >= o.cost and A.pass("tool", t) } end
        if not S.tier[t] and not A.v2() then btns[#btns + 1] = { "강화 " .. C.upCost .. " G", function() A.send("UpTool", { tool = t }, A.again) end, S.builds.workshop == true and S.coins >= C.upCost and A.pass("workshop"), "ghost" } end
        items[#items + 1] = { row = (S.tier[t] and "튼튼한 " or "") .. o.name .. " · " .. C.itemName[o.node] .. " 채집",
            small = (n > 0 and ("남은 횟수 " .. n .. " / " .. mx) or ("없어요 · 사면 " .. mx .. "번 쓸 수 있어요")) .. (S.tier[t] and " · 수확 +1" or ""), btns = btns }
    end
end
function A.toolSheet(t)
    local o = C.tools[t]; local items = {}
    items[1] = { p = C.itemName[o.node] .. " 채집에는 " .. o.name .. o.p .. " 필요해요. 쓸 때마다 한 칸씩 닳고, 다 닳으면 부서져요. 강화는 목공소를 고친 뒤에 할 수 있어요. 가진 돈 " .. S.coins .. " G" }
    A.toolRows(items); items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(S.tools[t] > 0 and (o.name .. " 준비 완료") or (o.name .. o.p .. " 없어요"), items, function() A.toolSheet(t) end)
end
function A.peddlerSheet()
    if A.v2() then V.pedTab = nil; return A.pedSheetV2() end
    local left = C.riceMax - (S.riceToday or 0)
    A.openSheet("행상", { { p = "이틀에 한 번 들르고, 올 때마다 쌀을 " .. C.riceMax .. "자루까지만 팔아요. 가진 돈 " .. S.coins .. " G" },
        { row = "쌀 한 자루 · " .. C.rice .. " G", small = "가진 쌀 " .. S.inv.rice .. " · 오늘 남은 수량 " .. left .. " · 버섯 솥밥에 들어가요",
            btns = { { left > 0 and "사기" or "다 팔렸어요", function() A.send("BuyRice", {}, A.again) end, S.coins >= C.rice and left > 0 } } },
        { btn = "닫기", fn = A.closeSheet, ghost = true } }, A.peddlerSheet)
end
-- special (2026-12-13): twice the ingredients for a plate that brings more rating (rules: Cook special = true)
function A.cook(id, special)
    if V.lock then return end
    V.lock = true
    A.send("Cook", { recipe = id, special = special or nil }, function(res)
        V.lock = false
        if not res.ok then A.sayResult(res); if V.sheet then A.cookSheet() end; return end
        A.closeSheet()
        -- one game, one plate, alone or with a partner (2026-12-01); only the oven's second portion (res.portions) is two
        local r = C.recipes[id]; local two = (tonumber(res.portions) or 1) > 1
        -- 2026-12-15: the quality is held to 70 for an ordinary plate and 100 for a special one (rules CookDone, S.ui
        -- cookMax / specialMax); the rating and the tip follow it
        local u = S.ui or {}; local cap = res.special and (u.specialMax or 100) or (u.cookMax or 100)
        P.start(pick(r), function(score)
            A.send("CookDone", { score = score }, A.sayResult); A.home()
        end, function(score)
            local q = min(score, cap); local sp = res.special and (u.specialRep or 0) or 0; local tip = A.tipOf(q); local rep = A.repOf(q)
            return { icon = r.icon, text = (res.special and "특선 · " or "") .. "품질 " .. floor(q + .5) .. (score > cap + .5 and (" (최대 " .. cap .. ")") or "") .. (two and " · 2접시" or ""),
                note = (sp > 0 and ("특선 평점 +" .. sp .. " · ") or "") .. "팁 " .. (tip > 0 and ("+" .. floor(tip * 100 + .5) .. "%") or "없음") .. " · 평점 " .. (rep >= 0 and "+" or "") .. rep .. " (" .. A.repFloor() .. "점 아래면 평점이 깎여요)" }
        end, function() A.send("CookQuit", {}) end, nil, res.special)
    end)
end
-- The recipes, by day too (2026-11-29 user: "낮에 레시피를 확인할 수 있도록 해줘", "레시피 옆에 그림을 같이 추가해줘"):
-- every dish with its picture, what it needs against what is in the bag, and the star that opens it. Only a look: it
-- cooks nothing, so the guide lets it open at any step. The counter by day and the 레시피 button open it.
function A.recipeSheet()
    local items = { { p = "밤에 조리대에서 만드는 요리예요. 낮에 재료를 모아 두세요. 이웃이 늘면 새 요리가 열려요." } }
    for _, id in ipairs(C.recipeOrder) do
        local r = C.recipes[id]; local open = r.star <= S.star; local need = {}
        for _, k in ipairs(C.items) do if r.needs[k] then need[#need + 1] = C.itemName[k] .. " " .. S.inv[k] .. "/" .. r.needs[k] end end
        items[#items + 1] = { row = r.name .. " · " .. r.price .. " G" .. (open and "" or (" · 이웃 " .. (r.star - 1) .. "명이면 열려요")), small = table.concat(need, " · "),
            icon = id, dim = not open, check = (open and A.canMake(id)) or nil }
    end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet("레시피", items, A.recipeSheet); V.sheet.theme = "recipe"
end
function A.cookSheet()
    local items = {}
    -- the special plate, in the wide camp once the guide is over
    local sp = S.ui and S.ui.make2 and S.ui.special and not A.guideOn()
    if sp then items[1] = { p = "조리는 품질 " .. (S.ui.cookMax or 70) .. "점까지, 특선은 재료가 2배 들지만 " .. (S.ui.specialMax or 100) .. "점까지 올라요. 품질이 높을수록 평점과 팁이 많아요." } end
    for _, id in ipairs(C.recipeOrder) do
        local r = C.recipes[id]
        if r.star <= S.star then
            local need = {}
            for _, k in ipairs(C.items) do if r.needs[k] then need[#need + 1] = C.itemName[k] .. " " .. S.inv[k] .. "/" .. r.needs[k] end end
            local btns = { { "조리", function() A.cook(id) end, A.canMake(id) and A.pass("cook") } }
            if sp then btns[2] = { "특선", function() A.cook(id, true) end, S.ui.make2[id] == true and A.pass("cook") } end
            items[#items + 1] = { row = r.name .. " · " .. r.price .. " G", small = table.concat(need, " · "), icon = id, btns = btns }
        end
    end
    if S.star >= 4 then items[#items + 1] = { p = "쌀은 행상에게서 사요 · 가진 쌀 " .. S.inv.rice .. " · " .. (A.peddler() and "오늘 행상이 와 있어요" or "행상은 이틀에 한 번 와요") } end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet("조리대 · 무엇을 만들까요?", items, A.cookSheet)
end
-- x, y: where the player put it (Quick placing, 2026-11-27); without them it goes on its old plot
function A.build(id, x, y)
    if V.lock then return end
    V.lock = true
    -- the wood, stone and coins are paid when the panel opens (BuildStart); quitting does not give them back
    A.send("BuildStart", { id = id, x = x, y = y }, function(res)
        V.lock = false
        if not res.ok then A.sayResult(res); if V.sheet then A.shopSheet() end; return end
        A.closeSheet()
        P.start(pick(GAMES.build), function(score)
            A.send("Build", { id = id, score = score }, function(r)
                A.sayResult(r)
                if r.ok then local pl = A.plotOf(id); A.walkTo(pl.x + .09, pl.y, A.home) end
            end)
        end, nil, function() A.send("BuildQuit", {}) end)
    end)
end
-- Quick: the workshop's 짓기 puts the blueprint in hand first, like the wide camp's building (no clearing here)
function A.putQuick(id) A.closeSheet(); A.putStart(id); if V.place then V.place.quick = true end end
function A.shopSheet()
    if A.v2() then return A.shopSheetV2() end
    local items = {}; local title
    if not S.builds.workshop then
        title = "무너진 목공소"
        items[1] = { p = "나무 " .. C.fix.wood .. "개와 돌 " .. C.fix.stone .. "개로 고치면 캠핑장 시설을 지을 수 있어요. (가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. ")" }
        items[2] = { btn = "고치기", fn = function() A.send("Fix", {}, function(r) A.sayResult(r); if r.ok then A.closeSheet() end end) end, enabled = S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone and A.pass("workshop") }
    else
        title = "목공소 · 설계도"
        items[1] = { p = "가진 나무 " .. S.inv.wood .. " · 돌 " .. S.inv.stone .. " · " .. S.coins .. " G · 짓기 시작하면 재료와 돈이 나가고, 솜씨 85 이상이면 10 G를 돌려받아요" }
        for _, id in ipairs(C.blueprintOrder) do
            local b = C.blueprints[id]; local built = S.builds[id]; local lock = b.star > S.star
            local ok = not built and not lock and S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= b.cost and A.pass("workshop")
            items[#items + 1] = { row = b.name, small = built and "지었어요" or (lock and ("★" .. b.star .. "에 열려요") or ("나무 " .. b.wood .. " · 돌 " .. b.stone .. " · " .. b.cost .. " G · " .. b.effect)),
                btns = { { built and "완성" or "짓기", function() A.putQuick(id) end, ok } } }
        end
    end
    if S.builds.workshop then
        local n, cap = #S.tables, A.tableCap(); local cost = C.tableCost[n + 1]
        items[#items + 1] = { row = "테이블 " .. n .. " / " .. cap,
            small = S.open and "영업 중에는 사거나 옮길 수 없어요" or (n >= C.tableMax and "더 놓을 수 없어요" or (n >= cap and "이웃이 한 명 더 오면 하나 더 놓을 수 있어요" or (cost .. " G · 사서 원하는 자리에 놓아요"))),
            btns = { { "사기" .. (n < cap and (" " .. cost .. " G") or ""), function() A.closeSheet(); A.startPlace(0) end, not S.open and n < cap and S.coins >= (cost or 0) and A.pass("workshop") },
                { "옮기기", function() A.closeSheet(); V.place = { pick = true }; A.say("옮길 테이블을 눌러요") end, not S.open and A.pass("workshop"), "ghost" } } }
    end
    items[#items + 1] = { p = "도구 · 쓸 때마다 닳아요. 강화는 목공소를 고친 뒤에 할 수 있어요." }
    A.toolRows(items); items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(title, items, A.shopSheet)
end
-- the ending: the gathering, then the camp's one-line review from its own record (FMRules api.Review, sent in S.ui.review
-- once the game has ended; 2026-11-27 user: "마지막에 게임 기록을 바탕으로 한줄평"), then the marshmallow
function A.endingSheet()
    local rv = S.ui and S.ui.review
    local built = count(S.builds)
    if A.v2() then built = 0; for _, p in ipairs(S.placed or {}) do if C.bld[p.type] then built = built + 1 end end end
    local items = { { p = S.day .. "일차, 영업을 마친 손님들이 모닥불 앞에 모였어요. 지은 시설 " .. built .. "곳 · 평점 " .. S.rep .. "." } }
    if rv then
        items[#items + 1] = { row = "한줄평 · " .. rv.title, small = rv.line, star = true }
    end
    items[#items + 1] = { btn = "불꽃 쏘아 올리기", fn = function() A.closeSheet(); P.start({ "fireworks" }, function() A.startCutscene("B") end) end }
    A.openSheet(A.endTitle() .. "의 밤", items); V.sheet.ending = true
    V.endingOpen = rv == nil and A.v2()   -- the review comes with the next snapshot: the sheet is opened again then
end
-- Single's expansion (2026-11-28): what is new, shown once the server has widened the camp (FMRules handlers.Expand)
function A.expandSheet()
    A.openSheet("확장 · 숲으로 넓어지는 캠핑장", {
        { p = "첫 이웃이 정착했어요. 모은 돈과 재료, 도구, 테이블, 시설은 그대로 두고 같은 캠핑장에서 이어 가요." },
        { row = "남은 이웃", small = "일곱 이웃의 자리가 열렸어요 · 평점과 돈을 모아 모두 들이면 마무리 엔딩을 볼 수 있어요" },
        { row = "이웃", small = "화면 위쪽 수첩 버튼의 이웃 수첩에서 구역을 사면 이웃이 바로 정착해 그 구역의 숲이 열리고 집이 들어서요" },
        { row = "건설", small = "목공소의 건설에서 건물을 골라 원하는 자리에 지어요 · 평점이 오르면 새 건물이 열려요" },
        { row = "꾸미기", small = "건설 창의 꾸미기에서 골라 놓아요 · 분위기가 오르면 팁이 늘어요" },
        { p = "나머지 규칙은 그대로예요." },
        { btn = "시작", fn = function() A.closeSheet() end } })
end
-- ---- the ending cutscene (2026-11-27 user: "엔딩 컷신도 만들어서 넣어줘"): when the fifth star is taken, three pictures
-- (fm_bg3: ending_1..3, output/art/ending) fill the screen one after another, each slowly zooming and drifting (a window
-- of the picture that narrows or widens), crossfading; sparks rise from the fire, fireflies drift, captions come and go.
-- The last one, the camping journal, carries the camp's one-line review. A tap skips it; then the ending sheet opens. ----
-- 2026-11-27 (fireworks ending): two cutscenes. A "축제 준비" after the fifth star (the gathering, then the fireworks
-- made ready) leads to the ending sheet; B "불꽃 아래에서" after the fireworks game (the sky full of fireworks, then the
-- journal with the review) leads to the credits. A picture not packed yet falls back (pic2): the prep falls back to the
-- marshmallow picture, the sky to the top of the gathering picture.
local CUTS = {
    A = { { pic = "ending_1", d = 8, z = { 1, 1.2 }, f = { { .5, .42 }, { .5, .55 } }, cap = "모닥불 앞의 밤", sub = "오늘 밤, 손님들이 모두 모닥불 앞에 모였어요", sparks = { .5, .6 } },
        { pic = "ending_prep", pic2 = "ending_2", d = 7, z = { 1.15, 1 }, f = { { .5, .55 }, { .5, .5 } }, sub = "오늘을 위해 준비한 선물이 있어요" } },
    B = { { pic = "ending_sky", pic2 = "ending_1", z2 = { 2.2, 1.9 }, f2 = { { .5, .2 }, { .5, .26 } }, d = 6.5, z = { 1.1, 1 }, f = { { .5, .6 }, { .5, .4 } }, fireworks = true, skyTitle = true },
        { pic = "ending_3", d = 8, z = { 1, 1.12 }, f = { { .5, .5 }, { .58, .45 } }, journal = true } } }
local CUT = CUTS.A
local CUT_FADE = 1.2
-- which: "A" (then the ending sheet) or "B" (then the credits)
function A.startCutscene(which) which = which or "A"; CUT = CUTS[which]; V.cut = { t0 = now, which = which, parts = {} }; A.closeSheet() end
function A.endCutscene() local w = V.cut and V.cut.which; V.cut = nil; if w == "B" then A.startCredits() else A.endingSheet() end end
function A.cutTotal() local s = 0; for _, c in ipairs(CUT) do s = s + c.d end; return s end
local function lerp(a, b, k) return a + (b - a) * k end
local function ease(k) k = max(0, min(1, k)); return k * k * (3 - 2 * k) end
-- a picture through a window: zoom z (1 = all of it) centred on f (0..1 of the picture, y downwards)
function A.cutPic(name, z, fx, fy, alpha)
    local r = R[name]; if not r then return end
    local uw, vh = r[4] / z, r[5] / z
    local u = max(r[2], min(r[2] + r[4] - uw, r[2] + fx * r[4] - uw / 2))
    local v = max(r[3], min(r[3] + r[5] - vh, r[3] + (1 - fy) * r[5] - vh / 2))
    G.put(r[1], u, v, uw, vh, W / 2, H / 2, W, H, 0, 1, 1, 1, alpha)
end
-- fireworks over a picture or the credits: a shell every .7-1.3 s somewhere in the upper sky (st keeps its sparks)
function A.skyFire(st, alpha)
    st.parts = st.parts or {}; st.next = st.next or now
    if now >= st.next then
        st.next = now + rnd(.7, 1.3)
        local x, y, c = W * rnd(.15, .85), H * rnd(.12, .4), FW_PAL[floor(rnd(1, #FW_PAL + .99))]
        for j = 1, 28 do local a = j / 28 * pi * 2; local v = rnd(150, 240); st.parts[#st.parts + 1] = { x = x, y = y, vx = cos(a) * v, vy = sin(a) * v, t0 = now, life = rnd(1.1, 1.5), c = c, r = rnd(4, 6) } end
        while #st.parts > 300 do table.remove(st.parts, 1) end
    end
    for j = #st.parts, 1, -1 do
        local q = st.parts[j]; local dt2 = now - q.t0
        if dt2 > q.life then table.remove(st.parts, j)
        else local a = dt2 / q.life; G.alpha = (alpha or 1) * (1 - a); G.shape("circle", q.x + q.vx * dt2 * (1 - a * .4), q.y + q.vy * dt2 * (1 - a * .4) + 70 * dt2 * dt2, q.r, q.r, q.c) end
    end
    G.alpha = 1
end
function A.drawCutscene()
    local cs = V.cut; if not cs then return end
    local t = now - cs.t0; local total = A.cutTotal()
    if t >= total + .8 then A.endCutscene(); return end
    G.alpha = 1; G.rect(0, 0, W, H, "#000000")
    local s = 0
    for i, c in ipairs(CUT) do
        local from = s - (i > 1 and CUT_FADE or 0)
        if t >= from and t < s + c.d + (i < #CUT and CUT_FADE or 1) then
            local k = ease((t - from) / (c.d + (i > 1 and CUT_FADE or 0)))
            local a = i == 1 and min(1, t / 1.2) or min(1, (t - from) / CUT_FADE)
            local pic, zz, ff = c.pic, c.z, c.f
            if not R[pic] and c.pic2 then pic = c.pic2; zz = c.z2 or c.z; ff = c.f2 or c.f end
            A.cutPic(pic, lerp(zz[1], zz[2], k), lerp(ff[1][1], ff[2][1], k), lerp(ff[1][2], ff[2][2], k), a)
            if c.fireworks and t >= from then A.skyFire(cs, a) end
            local lt = t - s
            -- sparks rising from the fire (screen space, a little spread), fading as they climb
            if c.sparks and lt > -CUT_FADE then
                for j = 1, 26 do
                    local ph = (now * (.35 + (j % 5) * .06) + j * .137) % 1
                    local x = c.sparks[1] * W + sin(j * 12.9 + now * (1 + j % 3)) * (20 + ph * 60)
                    local y = c.sparks[2] * H - ph * H * .45
                    G.alpha = a * (1 - ph) * .9; G.shape("circle", x, y, 4 + j % 3, 4 + j % 3, j % 2 == 0 and "#ffb347" or "#ffd84a")
                end
                G.alpha = 1
            end
            -- captions of this picture (when it is the one on top)
            if lt >= 0 and lt < c.d then
                local ca = min(1, (lt - .8) / .8) * min(1, (c.d - lt) / .8)
                if ca > 0 then
                    G.alpha = ca
                    if c.cap then G.outlined(c.cap, W / 2, H * .16, 52, "#ffd84a") end
                    if c.skyTitle then local rv = S.ui and S.ui.review; G.outlined(A.endTitle() .. "의 밤", W / 2, H * .86, 40, "#ffd84a") end
                    if c.sub then G.pill(W / 2 - 330, H * .84 - 26, 660, 52, "#0b1624aa"); G.outlined(c.sub, W / 2, H * .84, 26, "#fff3d6") end
                    if c.journal then
                        local rv = S.ui and S.ui.review
                        G.pill(W / 2 - 400, H * .74 - 34, 800, 150, "#0b1624c8")
                        G.outlined(A.endTitle(), W / 2, H * .74, 32, "#ffd84a")
                        local line = rv and rv.line or (S.day .. "일 동안의 캠핑이 끝났어요 · 지은 시설과 손님들의 이야기가 일지에 남았어요.")
                        G.text(line, W / 2, H * .74 + 58, 19, "#fff3d6", "center", 760, 60)
                    end
                    G.alpha = 1
                end
            end
        end
        s = s + c.d
    end
    -- fireflies over everything
    for j = 1, 16 do
        local x = (j * 173 + sin(now * .4 + j) * 60) % W; local y = (j * 97 + cos(now * .3 + j * 2) * 40) % H
        G.alpha = .35 + .35 * sin(now * 2 + j); G.shape("circle", x, y, 6, 6, "#e8ff9a")
    end
    -- the end: to black
    if t > total - .6 then G.alpha = min(1, (t - (total - .6)) / 1.2); G.rect(0, 0, W, H, "#000000") end
    G.alpha = 1
    G.text("화면을 누르면 넘겨요", W - 24, H - 24, 16, "#ffffff88", "right")
end
-- ---- the opening cutscene (2026-12-09 user: "지금 이미지로 재미스미스에서 넣어줘"): the grandmother's diary, seven
-- pictures (output/art/intro, prototype playIntro in camp3d_game.html; story output/art/intro/diary_intro_story.md).
-- Played once when a new Single game begins (A.enter how "new"), and from the cheat sheet. Tap = next scene, 건너뛰기 = end.
-- ZammySmith has no video playback (docs, Project_sources/20), so the prototype's one clip (1 -> 2) is a cross-fade here;
-- 2 -> 3, 3 -> 4 and 4 -> 5 turn the page with Meshy's in-between pictures, scene 3 gets the neighbours' stickers pressed
-- on one by one, and the last change zooms into the map's campfire through a warm white onto the island.
-- Pictures: UI/FixedMap/fm_intro.jpg (texture 8, TexIntro) and fm_intro_stk.png (texture 9, TexIntroStk), packed by
-- output/tools/sprites/intro_atlas.ps1. ----
-- 2026-12-09 (user: "책장은 넘기는 걸로 모두 통일 · 처음은 할머니의 일기를 보는 내용으로 · 자막이 이해하기 어려워"): every
-- change inside the diary is a page turn, and the words are the player reading the diary aloud, in plain 해요체.
-- Later the same day (user: "할머니라는 말 말고 과거의 나일 수도 있는 의미심장한 문장으로"): no "할머니"; the words only notice
-- that the diary feels familiar, the cat in it wears the same hat and the last page is in the player's own handwriting.
-- 2026-12-10 (user: "너무 나인걸 강조하진 마"): the hat and handwriting lines went; only "낯이 익어요" at the start and
-- "그리운 기분" at the end hint at it.
A.INTRO = {
    { t = 3.5, sub = "오래된 일기장이에요. 어쩐지 낯이 익어요.", kb = true },
    { t = 4.5, sub = "누군가 배를 타고 이 섬에 왔어요.", turn = { "1a" } },
    { t = 4, sub = "모닥불 하나로 작은 식당을 열었대요.", snd = "sizzle", turn = { "2a", "2b" } },
    { t = 5.5, sub = "한 그릇씩 나누다 보니 이웃이 생겼대요.", stk = true, turn = { "3a", "3b" } },
    { t = 4, sub = "시간이 흘러, 숲이 모든 걸 덮었어요.", turn = { "4a", "4b" } },
    { t = 4.5, sub = "마지막 장은 비어 있어요. 누군가를 기다리듯.", turn = { "5a", "5b" } },
    { t = 5.5, sub = "처음 온 섬인데… 왠지 그리운 기분이에요.", zoom = true, me = true, kb = true, title = true } }
-- turn: the page-turn frames that lead INTO that scene (1a opens the cover, 3a and 3b turn scene 2 to scene 3); the ones
-- in the atlas become flips when the cutscene starts, and a scene whose frames are all missing cross-fades instead
A.INTRO_FLIP = .3   -- seconds a page-turn frame stays
A.INTRO_FIRE = { .316, .49 }   -- the map's campfire in picture 5
-- scene 3's stickers: name, left, top, width in px of the 1376 x 768 picture
A.INTRO_STK = { { "cat", 751, 211, 96 }, { "penguin", 839, 219, 85 }, { "otter", 919, 219, 82 }, { "rabbit", 999, 214, 75 }, { "bear", 1069, 224, 85 },
    { "raccoon", 751, 309, 106 }, { "owl", 859, 307, 88 }, { "fox", 939, 315, 108 }, { "squirrel", 1039, 321, 102 } }
function A.startIntro()
    if not R.intro_0 or not G.tex or not G.tex[8] then return false end
    for _, s in ipairs(A.INTRO) do
        local f = {}; for _, id in ipairs(s.turn or {}) do if R["intro_flip_" .. id] then f[#f + 1] = id end end
        s.flips = #f > 0 and f or nil
    end
    A.closeSheet(); V.intro = { k = 1, t0 = now, hint = true, landed = {} }; A.introEnter(1); return true
end
function A.introEnter(k)
    local s = A.INTRO[k]; if not s then return end
    this.scriptObject:Log("[FM] INTRO scene " .. (k - 1))
    if s.snd then A.sfx(s.snd, 1, .5) end
    -- (2026-12-24, user: "오프닝 책장 넘기는 소리도": the cover opens and every page turns with a sound of its own,
    -- HF_Mini_cover / HF_Mini_page; a scene of two frames turns two leaves, the second one in A.drawIntro)
    V.intro.leaf = 1
    if k > 1 then
        if s.zoom then A.sfx("whoosh", 1, .6)
        elseif k == 2 then if not A.sfx("cover", 1, 1) then A.sfx("rustle", .8, 1) end
        elseif not A.sfx("page", .96 + (k % 3) * .05, 1) then A.sfx("rustle", 1.2, 1) end
    end
end
function A.introNext()
    local st = V.intro; if not st or st.out then return end
    if st.k >= #A.INTRO then st.out = now; return end
    st.k = st.k + 1; st.t0 = now; st.landed = {}; A.introEnter(st.k)
end
function A.introEnd() local st = V.intro; if st and not st.out then st.out = now end end
-- how long the change into scene k takes (the words come after it)
function A.introTr(s) if s.zoom then return 1.5 elseif s.flips then return #s.flips * A.INTRO_FLIP + .2 else return .8 end end
function A.introPic(k, z, alpha) local s = A.INTRO[k]; A.cutPic("intro_" .. (k - 1), z or 1, .5, .5, alpha or 1) end
function A.introKb(k, lt) local s = A.INTRO[k]; return s.kb and (1 + .08 * min(1, lt / s.t)) or 1 end
function A.drawIntro()
    local st = V.intro; if not st then return end
    if st.out and now - st.out > .6 then V.intro = nil; this.scriptObject:Log("[FM] INTRO end"); return end
    local k, s = st.k, A.INTRO[st.k]; local lt = now - st.t0; local tr = A.introTr(s)
    if not st.out and lt >= s.t then A.introNext(); k, s = st.k, A.INTRO[st.k]; lt = now - st.t0; tr = A.introTr(s) end
    G.alpha = 1; G.rect(0, 0, W, H, "#0b0a08")
    -- the change into this scene
    if k == 1 then A.introPic(1, A.introKb(1, lt), min(1, lt / .8))
    elseif s.zoom and lt < 1.5 then
        local q = lt / 1.5; q = q * q * q
        A.cutPic("intro_" .. (k - 2), 1 + 3.2 * q, lerp(.5, A.INTRO_FIRE[1], min(1, q * 3)), lerp(.5, A.INTRO_FIRE[2], min(1, q * 3)), 1)
    elseif s.flips and lt < tr then
        local nf, ft = #s.flips, A.INTRO_FLIP
        local j = min(nf, floor(lt / ft) + 1)
        if j > (st.leaf or 1) then st.leaf = j; if k > 2 then A.sfx("page", 1.16, .6) end end
        if j == 1 then A.introPic(k - 1) else A.cutPic("intro_flip_" .. s.flips[j - 1], 1, .5, .5, 1) end
        A.cutPic("intro_flip_" .. s.flips[j], 1, .5, .5, min(1, (lt - (j - 1) * ft) / .2))
        if lt >= nf * ft then A.introPic(k, 1, min(1, (lt - nf * ft) / .2)) end
    elseif not s.flips and not s.zoom and lt < .8 then
        A.introPic(k - 1); A.introPic(k, A.introKb(k, lt), ease(lt / .8))
    else A.introPic(k, A.introKb(k, lt)) end
    -- the desk lamp's warm glow (the diary scenes)
    if k < 7 then G.alpha = .22 + .08 * sin(now * 2.4); G.shape("glow", W * .81, H * .13, W * .34, H * .62, "#ffcf7a"); G.alpha = 1 end
    -- scene 3: the neighbours' stickers, one every .32 s, each pressed on from a little above with a soft bounce
    if s.stk then
        for j, d in ipairs(A.INTRO_STK) do
            local r = R["intro_stk_" .. d[1]]
            local at = tr + .5 + (j - 1) * .32
            if r and lt >= at then
                if not st.landed[j] then st.landed[j] = true; A.sfx("rustle", 1.8, .35) end
                local p = min(1, (lt - at) / .3)
                local c1, c3 = 1.70158, 2.70158; local back = 1 + c3 * (p - 1) ^ 3 + c1 * (p - 1) ^ 2   -- ease out with overshoot
                local sc = 1.55 - .55 * back
                local w = d[4] / 1376 * W; local h = w / r[6]
                local cx, cy = d[2] / 1376 * W + w / 2, d[3] / 768 * H + h / 2 - (1 - p) * H * .015
                local rot = ((j * 37) % 11 - 5) * .8
                local a = min(1, (lt - at) / .12)
                G.put(r[1], r[2], r[3], r[4], r[5], cx + 2, cy + 3 + (1 - p) * 10, w * sc, h * sc, rot, 0, 0, 0, a * (.25 + .2 * (1 - p)))
                G.put(r[1], r[2], r[3], r[4], r[5], cx, cy, w * sc, h * sc, rot, 1, 1, 1, a)
            end
        end
    end
    -- the zoom's warm white: in while diving into the fire, out over the island
    if s.zoom then
        local wa = lt < 1.5 and clamp((lt - .8) / .7, 0, 1) or clamp(1 - (lt - 1.5) / .7, 0, 1)
        if wa > 0 then G.alpha = wa; G.rect(0, 0, W, H, "#fff8ea"); G.alpha = 1 end
    end
    -- the words
    if lt >= tr then
        G.alpha = min(1, (lt - tr) / .4)
        local bw = min(W - 120, ulen(s.sub) * 34 + 120)
        G.pill(W / 2 - bw / 2, H * .87 - 34, bw, 68, s.me and "#1d4f5599" or "#0b0a0899")
        G.outlined(s.sub, W / 2, H * .87, 34, s.me and "#eafff8" or "#fff6e2")
        G.alpha = 1
    end
    if s.title and lt >= tr + 1.7 then G.alpha = min(1, (lt - tr - 1.7) / .9); G.outlined("Healing Forest", W / 2, H * .2, 96, "#fff6e2"); G.alpha = 1 end
    -- skip and the tap hint
    -- (left of the game's round menu button, which stays on top in the corner)
    G.pill(W - 292, 22, 172, 50, "#00000077"); G.text("건너뛰기 >>", W - 206, 47, 22, "#fff6e2", "center", 172)
    if st.hint then G.alpha = min(1, max(0, (now - st.t0 - 1.2) / 1)); G.text("화면을 누르면 넘어가요", W - 24, H - 22, 17, "#fff6e2aa", "right"); G.alpha = 1 end
    -- the end: to black
    if st.out then G.alpha = min(1, (now - st.out) / .6); G.rect(0, 0, W, H, "#000000"); G.alpha = 1 end
end
function A.introTap(x, y)
    local st = V.intro; if not st or st.out then return end
    if x >= W - 300 and x <= W - 110 and y <= 80 then A.introEnd(); return end
    st.hint = false
    -- a tap during a page turn finishes the turn; otherwise the next scene
    local s = A.INTRO[st.k]; local lt = now - st.t0; local tr = A.introTr(s)
    if st.k > 1 and lt < tr and not s.zoom then st.t0 = now - tr; return end
    A.introNext()
end
-- ---- end credits after the fireworks (cutscene B) (2026-11-27 user: "엔딩크레딧도 만들어줘. 제작가 김민정, 박세준, 클로드, 다른 ai들이
-- 한것들도 같이"). Only what the project's records show was made with each tool. Rolls up; a tap ends it. ----
local GOLD, SOFT = "#ffd84a", "#cfe8d4"
-- the ending's title = the title the camping journal gives the camp (FMRules api.Review, S.ui.review.title; 2026-12-15
-- user: "별 다섯 캠핑장 이름의 의미를 모르겠어. 마지막 캠핑일지에 나온 칭호를 엔딩 제목으로 바꿔줘")
function A.endTitle() local rv = S and S.ui and S.ui.review; return rv and rv.title or "숲속 마을의 캠프지기" end
local CREDITS = {
    { "@title", 46, GOLD }, { "" }, { "" },   -- (@title: the camping journal's title, A.endTitle; was "별 다섯 캠핑장", 2026-12-15 user)
    { "만든 사람", 24, GOLD }, { "김민정", 34 }, { "박세준", 34 }, { "" }, { "" },
    { "함께 만든 AI", 24, GOLD }, { "" },
    { "Claude (Anthropic)", 30 }, { "게임 코드 · 규칙 · 자동 플레이 봇 · 밸런스 시뮬레이션 · 기획 문서", 19, SOFT }, { "" },
    { "Codex (OpenAI)", 30 }, { "초기 캠핑 식당 구현과 검증", 19, SOFT }, { "" },
    { "GPT Image 2 · Nano Banana Pro (Higgsfield)", 28 }, { "미니게임 그림 · 캐릭터 · 엔딩 그림", 19, SOFT }, { "" },
    { "Topaz (Higgsfield)", 28 }, { "그림 업스케일", 19, SOFT }, { "" },
    { "Meshy · Tripo", 28 }, { "캠핑장 3D 모델", 19, SOFT }, { "" }, { "" },
    { "엔진", 24, GOLD }, { "재미스미스 (ZammySmith)", 30 }, { "엔진 · 제공 모델 · 서버", 19, SOFT }, { "" }, { "" },
    { "그리고", 24, GOLD }, { "캠핑장을 찾아 준 모든 손님과", 26 }, { "끝까지 함께한 당신", 30 }, { "" }, { "" },
    { "고마워요!", 40, GOLD } }
local CREDIT_SPEED, CREDIT_GAP = 46, 14   -- pixels a second; space under each line
function A.startCredits() V.credits = { t0 = now }; A.closeSheet() end
function A.endCredits() V.credits = nil; A.say("이제 자유롭게 캠핑장을 이어 가세요") end
function A.drawCredits()
    local cr = V.credits; if not cr then return end
    local t = now - cr.t0
    G.alpha = min(1, t / .8); G.rect(0, 0, W, H, "#0b1624"); G.alpha = 1; A.skyFire(cr, .85)   -- fireworks go on behind the names
    -- a few stars that twinkle
    for i = 1, 40 do
        local sx, sy = (i * 211) % W, (i * 97) % H
        G.alpha = .25 + .35 * (.5 + .5 * sin(now * (1 + i % 5) + i)); G.shape("circle", sx, sy, 3 + i % 3, 3 + i % 3, "#fff3d6")
    end
    G.alpha = 1
    local y = H + 40 - t * CREDIT_SPEED
    for _, l in ipairs(CREDITS) do
        local size = l[2] or 24
        if l[1] ~= "" and y > -60 and y < H + 60 then G.outlined(l[1] == "@title" and A.endTitle() or l[1], W / 2, y, size, l[3] or "#fff3d6") end
        y = y + size + CREDIT_GAP
    end
    if y < -40 then A.endCredits() end
    G.text("화면을 누르면 넘겨요", W - 24, H - 24, 16, "#ffffff88", "right")
end
-- ---- the two endings, played in the camp itself (2026-12-13, user: "수달을 이웃으로 들여오면 마쉬멜로 엔딩을 보여주고
-- ... 마무리 엔딩을 보여주게 해줘. 그리고 마쉬멜로 엔딩과 마무리 엔딩을 퀄리티 있게 다시 만들어줘"). No still pictures:
-- a scene (V.sc) is a list of shots of the 3D camp. A shot lasts d seconds, moves the camera from cam[1] to cam[2]
-- ({ x, y, zoom, yaw, elev }: FMView3D Look / Face), sets the hour (night 0..1, FMView3D Night through V.nightK), puts
-- its own actors down (the player's cat and the neighbours, with a state of the cat's Animator; from / mv: walking in)
-- and draws over it: film bars, a title, a caption, a neighbour's name plate, sparks of the fire, fireflies, fireworks,
-- the review. Between two shots the screen dips to black, unless the next one goes on from it (cont). A shot of the
-- form { game = id } plays that mini-game. A tap goes to the next shot; "건너뛰기" ends the scene.
--   "mallow" (FMRules handlers.Party extra.ending: the first neighbour has moved in): the otter at its new house, the
--     invitation to the fire, the marshmallow game, the night by the fire, the camp from above with the review; then
--     the lock on building comes off (Expand, sent by the frame tick as before).
--   "fin" (extra.finale: the last neighbour has moved in): the village from above, every neighbour at its house with
--     its name and a word, all of them round the fire, the fireworks game, the fireworks over the camp, the camping
--     journal; then the credits. ----
do
local QUOTE = { otter = "맑은 샘물은 제가 지킬게요", rabbit = "밭에서 딴 당근, 제일 먼저 가져올게요", cat = "오늘 저녁은 제가 한 접시 거들게요",
    squirrel = "숲길은 제가 다 알아요. 손님을 모셔 올게요", raccoon = "숲 구석구석은 제가 돌볼게요", owl = "밤에는 등대 불을 밝혀 둘게요",
    bear = "장작 걱정은 하지 말아요", fox = "아플 땐 약초 차를 끓여 줄게요" }
local MOVES = { "Hi", "Cute1", "Yes", "Victory", "Bow", "Jump", "Hi", "Victory" }
local CHEER = { "Victory", "Jump", "Cute1", "Hi", "Victory", "Yes", "Jump", "Cute1" }
local function faceTo(ax, ay, tx, ty) return math.deg(math.atan(-(tx - ax) * 32, (ty - ay) * 23.5)) end
local function fire() local f = C.block and C.block.fire; return f and f.x or .5, f and f.y or .465 end
-- the home spot of zone id's neighbour (as view3d puts it), its house and its zone
local function home(id)
    local h, z = S.nb and S.nb[id], C.nb and C.nb[id]
    if type(h) ~= "table" or not h.x or not z or not z.nbm then return nil end
    local f = h.x < .44 and -1 or 1
    return h.x + f * A.NB_HOME[1], h.y + A.NB_HOME[2], h, z, f
end
local function nbA(id, x, y, anim, yaw)
    local z = C.nb and C.nb[id]; if not z or not z.nbm then return nil end
    return { key = "nbf" .. tostring(id), model = "nb_" .. z.nbm, x = x, y = y, anim = anim, yaw = yaw, s = (A.NB_S[z.nbm] or .6) * A.NB_CAMP }
end
local function catA(x, y, anim, yaw) return { key = "cat", model = A.lookModel(V.look), x = x, y = y, anim = anim, yaw = yaw, s = A.CAT_S, acc = A.lookAcc(V.look) or "" } end
-- a walks in from (fx, fy) between the fractions t0 and t1 of the shot
local function walk(a, fx, fy, t0, t1, how) if a then a.from = { fx, fy }; a.mv = { t0, t1 }; a.walk = how end; return a end
local function atHome(list) for _, id in ipairs(C.nbOrder or {}) do local x, y = home(id); if x then list[#list + 1] = nbA(id, x, y, "IdleA") end end; return list end
-- the cat and the neighbours ids round the fire, facing it: an arc open to the north, where the hall's grill stands
-- (the cat is the first, on the far right, so it looks toward the camera)
local function ring(ids, cheer)
    local fx, fy = fire(); local list = {}; local n = #ids + 1
    for i = 0, n - 1 do
        local a = math.rad(-52 + i * 284 / max(1, n - 1))
        local x, y = fx + cos(a) * .118, fy + sin(a) * .16
        if i == 0 then list[#list + 1] = catA(x, y, cheer and "Victory" or "Sit", faceTo(x, y, fx, fy) * .5)
        else list[#list + 1] = nbA(ids[i], x, y, cheer and CHEER[(i - 1) % #CHEER + 1] or (i % 3 == 0 and "Cute1" or "Sit"), faceTo(x, y, fx, fy)) end
    end
    return list
end
-- (2026-12-14, the endings told as film: see "the scene's kit" below for what the fields of a shot do)
local FWC = { gold = "#ffd76a", rose = "#ff8fb0", mint = "#8ff2c8", sky = "#8fd0ff", violet = "#c9a6ff", white = "#fff6e0", orange = "#ffac5a" }
local FWK = { "peony", "ring", "double", "willow", "peony", "crackle", "ring" }
local FWN = { "gold", "rose", "mint", "sky", "violet", "orange", "white" }
local NBCOL = { otter = "#8fd0ff", rabbit = "#ff8fb0", cat = "#ffac5a", squirrel = "#ffd76a", raccoon = "#8ff2c8", owl = "#c9a6ff", bear = "#d9a066", fox = "#ff9a6a" }
local CREAM, INK, RISE = "#fff3d6", "#0b1624", .9
local K = { D = {}, SCALE = { 523, 587, 659, 698, 784, 880, 988, 1046 }, EMO = { "heart", "note", "spark", "bang" } }
-- the marshmallow ending: the otter greets the cat at its new house and tells of its present, the two walk to the fire
-- as the sun goes down, the marshmallow game, a toast by the fire (the line follows the game's score), the night from
-- all round, the camp from above with the review and the places of the neighbours still to come, a chapter card
-- the 3D marshmallow sticks of the marshmallow ending (stickA): size, where the foot is planted (world units from the
-- fire), how far from the fire's middle the tip reaches, how deep the foot is sunk, which end is the marshmallow (1: +X)
A.STICK_S, A.STICK_BASE, A.STICK_TIP, A.STICK_SINK, A.STICK_END = .8, 2.1, .45, .08, 1
local function mallowShots()
    local fx, fy = fire(); local sh = {}
    local id = (C.nbOrder or {})[1] or "south"
    local who = (C.nb and C.nb[id] and C.nb[id].who) or "샘지기 수달"
    local ok = "nbf" .. tostring(id)   -- (the otter's key, nbA)
    local hx, hy, h, _, f = home(id)
    if hx then
        local cx, cy = hx + f * .1, hy + .1   -- (beside the stone path, in front of the yard's jars; its bush stands on the other side)
        sh[#sh + 1] = { d = 6.5, night = .1, nightTo = .3, cam = { { h.x, h.y + .12, 1.45, -10 * f, 54 }, { h.x - f * .015, h.y + .13, 2.25, 6 * f, 48 } },
            actors = { nbA(id, hx, hy, "IdleA"), walk(catA(cx, cy, "IdleA", faceTo(cx, cy, hx, hy) * .5), cx, cy + .2, 0, .42) },
            beats = { { 2.5, "anim", ok, "Hi", 2.4 }, { 2.5, "emo", ok, "bang" }, { 2.5, "tone", 784 }, { 3.4, "anim", "cat", "Hi", 2.2 }, { 3.6, "emo", "cat", "heart" }, { 3.7, "tone", 1046 } },
            title = { who .. "이 이사 왔어요", "캠핑장에 첫 이웃이 생겼어요" } }
        -- the two of them close (the view a little north of them: the bubbles have room over their heads)
        sh[#sh + 1] = { d = 7.2, night = .3, nightTo = .46, tr = "cont", ease = "io", cam = { { h.x - f * .015, h.y + .13, 2.25, 6 * f, 48 }, { (hx + cx) / 2, (hy + cy) / 2 - .05, 2.6, 2 * f, 46 } },
            actors = { nbA(id, hx, hy, "IdleA"), catA(cx, cy, "IdleA", faceTo(cx, cy, hx, hy) * .5) },
            beats = { { .5, "say", ok, "이사 선물로 마시멜로를 가져왔어요!", 2.9 }, { .6, "anim", ok, "Cute1", 2.6 }, { 2.2, "emo", "cat", "spark" },
                { 3.7, "say", "cat", "그럼 오늘 밤, 모닥불 앞에서 같이 구워요", 3.1 }, { 3.8, "anim", "cat", "Yes", 2.6 }, { 5.6, "anim", ok, "Victory", 1.6 }, { 5.7, "emo", ok, "note" } } }
    end
    local cx, cy, ox, oy = fx - .095, fy + .06, fx + .095, fy + .06
    local cyaw, oyaw = faceTo(cx, cy, fx, fy), faceTo(ox, oy, fx, fy)
    sh[#sh + 1] = { d = 6.6, night = .5, nightTo = .95, cam = { { fx, fy + .02, 1.7, 0, 52 }, { fx, fy + .035, 2.4, -8, 47 } },
        actors = { walk(catA(cx, cy, "Sit", cyaw * .6), cx - .17, cy + .09, 0, .5), walk(nbA(id, ox, oy, "Sit", oyaw * .6), ox + .21, oy + .11, .06, .6) },
        beats = { { 4.6, "flare" }, { 4.6, "sfx", "whoosh", .7, .8 }, { 4.8, "sfx", "sizzle", 1, .7 }, { 5, "emo", "cat", "spark" } },
        cap = "해가 지고, 모닥불에 불이 올랐어요", sparks = true }
    sh[#sh + 1] = { game = "mallow" }
    local function taste(sc)
        local s = sc.score
        if s and s >= 80 then return "노릇노릇, 딱 좋게 구워졌어요!" elseif s and s < 50 then return "조금 탔지만, 그래서 더 맛있어요" end
        return "겉은 바삭, 속은 말랑해요"
    end
    local pair = { catA(cx + .015, cy, "Sit", cyaw * .5), nbA(id, ox - .015, oy, "Sit", oyaw * .5) }
    -- the two have planted a marshmallow on a stick in the ground by the fire, leaning over the flames: the Meshy 3D prop
    -- HF3D_mallowstick (2.4 long along its X, the marshmallow at the A.STICK_END end). Its foot is A.STICK_BASE world units
    -- from the fire toward the actor, a little sunk; its lean reaches the tip to A.STICK_TIP from the fire's middle
    -- (2026-12-16 user: "컷신이 좀 어색해" -> a 3D prop; then "차라리 땅에 꽂혀있는건 어때? 지금은 공중에 떠있어")
    local function stickA(key, ax, ay)
        local s = A.STICK_S; local L = 2.4 * s
        local wx, wz = (fx - ax) * 32, -(fy - ay) * 23.5; local d = hypot(wx, wz); local ux, uz = wx / d, wz / d
        local reach = min(L, A.STICK_BASE - A.STICK_TIP); local tilt = math.deg(math.acos(reach / L))
        local c = -A.STICK_BASE + reach / 2   -- (the middle of the stick, from the fire along the actor's line)
        local yaw = math.deg(math.atan(-uz, ux)) - 180 + (A.STICK_END < 0 and 180 or 0)
        return { key = key, model = "mallowstick", x = fx + ux * c / 32, y = fy - uz * c / 23.5, h = -A.STICK_SINK + L / 2 * math.sin(math.rad(tilt)), yaw = yaw, tilt = tilt * A.STICK_END, s = s }
    end
    local held = { pair[1], pair[2], stickA("stick1", cx + .015, cy), stickA("stick2", ox - .015, oy) }
    sh[#sh + 1] = { d = 7.5, night = 1, tr = "flash", cam = { { fx, fy - .01, 3, 10, 46 }, { fx, fy - .01, 2.8, 2, 46 } }, actors = held,
        beats = { { .6, "say", "cat", taste, 2.4 }, { 3.1, "sfx", "clink", 1.2, 1 }, { 3.1, "punch", .05 }, { 3.1, "anim", "cat", "Victory", 1 }, { 3.1, "anim", ok, "Victory", 1 },
            { 3.2, "emo", "cat", "heart" }, { 3.3, "emo", ok, "heart" }, { 4.4, "say", ok, "여기, 오래오래 살고 싶어요", 2.8 } }, sparks = true, flies = true }
    sh[#sh + 1] = { d = 6.5, night = 1, tr = "cont", ease = "io", cam = { { fx, fy - .01, 2.8, 2, 46 }, { fx, fy + .02, 2.5, -34, 47 } }, actors = held,
        beats = { { 1.6, "emo", ok, "note" }, { 3.2, "emo", "cat", "note" }, { 4.6, "emo", ok, "heart" } },
        title = { "마시멜로의 밤", "노릇하게 구운 마시멜로를 나눠 먹었어요" }, sparks = true, flies = true }
    sh[#sh + 1] = { d = 10.5, night = 1, tr = "cont", ease = "io", cam = { { fx, fy + .02, 2.5, -34, 47 }, { .5, .52, .92, 0, 56 } },
        actors = { catA(cx + .015, cy, "Victory", cyaw * .5), nbA(id, ox - .015, oy, "Victory", oyaw * .5), held[3], held[4] },   -- (the sticks stay planted)
        review = true, row = true, top = "숲에는 아직 일곱 이웃이 기다리고 있어요", sparks = true, flies = true }
    sh[#sh + 1] = { d = 4.6, night = 1, black = true, textAt = .5, chapter = { "첫 번째 이야기", "첫 이웃", "이야기는 숲으로 이어져요" }, beats = { { .6, "tone", 523 }, { 1.1, "tone", 784 } } }
    return sh
end
-- the closing ending: the village from above, every neighbour at its house (a quick swing from one to the next, each
-- with a move, a note one step up the scale and its name plate), all of them walking in to the fire, the cat's word,
-- the fireworks game, the show over the camp (a programme of shapes), the faces lit by it from the other side, the
-- camping journal, the credits over the camp
local function finShots()
    local fx, fy = fire(); local sh, ids = {}, {}
    for _, id in ipairs(C.nbOrder or {}) do if home(id) then ids[#ids + 1] = id end end
    local all = atHome({}); all[#all + 1] = catA(fx - .07, fy + .07, "IdleA")
    sh[1] = { d = 6.5, night = .08, nightTo = .28, cam = { { .42, .44, .5, 0, 60 }, { .44, .48, .68, 0, 56 } }, actors = all,
        title = { "숲속 마을이 된 캠핑장", "이웃 " .. #ids .. "집이 모두 정착했어요" }, beats = { { 1, "tone", 523 } } }
    for i, id in ipairs(ids) do
        local hx, hy, h, z, f = home(id); local key = "nbf" .. tostring(id)
        sh[#sh + 1] = { d = 3.2, tr = i > 1 and "whip" or "fade", textAt = .4, night = .28 + .5 * (i - 1) / max(1, #ids - 1),
            cam = { { h.x - f * .02, h.y + .1, 1.95, 9 * f, 50 }, { h.x - f * .03, h.y + .12, 2.3, 2 * f, 47 } },
            actors = { nbA(id, hx, hy + .03, "IdleA") }, flies = i > #ids / 2,
            beats = { { .7, "anim", key, MOVES[(i - 1) % #MOVES + 1], 2.4 }, { .75, "tone", K.SCALE[(i - 1) % #K.SCALE + 1] }, { 1.5, "emo", key, K.EMO[(i - 1) % #K.EMO + 1] } },
            plate = { z.who, z.name, QUOTE[z.nbm] or "", i, #ids, NBCOL[z.nbm], z.nbm } }
    end
    -- they come in from all round and sit down; then the fire is lit
    local seats = ring(ids, false)
    walk(seats[1], seats[1].x + .16, seats[1].y + .1, 0, .4)
    for i = 2, #seats do
        local a = seats[i]; local dx, dy = a.x - fx, a.y - fy; local l = max(.01, hypot(dx, dy * .73))
        walk(a, a.x + dx / l * .26, a.y + dy / l * .26, (i - 2) * .05, .5 + (i - 2) * .05)
    end
    sh[#sh + 1] = { d = 8, night = .9, nightTo = 1, cam = { { fx, fy + .01, 1.85, -16, 47 }, { fx, fy + .01, 2.25, 16, 47 } }, actors = seats,
        beats = { { 7, "flare" }, { 7, "sfx", "whoosh", .7, .8 }, { 7.2, "sfx", "sizzle", 1, .7 } }, cap = "오늘 밤은 모두 모닥불 앞에 모였어요", sparks = true, flies = true }
    local bt = { { .5, "say", "cat", "모두 와 줘서 고마워요. 준비한 선물이 있어요", 2.5 }, { .6, "anim", "cat", "Hi", 2.2 }, { 3.2, "say", "cat", "다 같이, 하늘을 봐요!", 1.9 }, { 3.3, "anim", "cat", "Victory", 1.8 } }
    for i, id in ipairs(ids) do bt[#bt + 1] = { 3.5 + i * .12, "emo", "nbf" .. tostring(id), "bang" } end
    sh[#sh + 1] = { d = 5.2, night = 1, tr = "cont", ease = "io", cam = { { fx, fy + .01, 2.25, 16, 47 }, { fx, fy - .01, 2.1, 22, 45 } }, actors = ring(ids, false), beats = bt, sparks = true, flies = true }
    sh[#sh + 1] = { game = "fireworks" }
    -- the show: { second, x, y, height, kind, colour, size } over the ground north of the fire (the camera looks from the south)
    local function P(t, dx, dy, hh, kind, col, size) return { t, fx + dx, fy - .15 + dy, hh, kind, col, size } end
    sh[#sh + 1] = { d = 15, night = 1, tr = "flash", ease = "lin", cheer = true, textAt = 2.6, textFor = 4.6, cam = { { fx, fy - .1, 1, 0, 46 }, { fx, fy - .13, .92, -5, 44 } }, actors = ring(ids, true),
        title = { "숲속 마을의 밤", "모두 함께 올려다본 불꽃" }, sparks = true,
        fw = { P(.4, 0, -.05, 4.8, "peony", "gold", 1.3), P(2.4, -.24, 0, 4, "ring", "rose"), P(2.9, .24, -.04, 4.2, "ring", "sky"), P(4.3, 0, -.1, 5.2, "willow", "gold", 1.25),
            P(5.9, -.16, 0, 3.8, "double", "mint"), P(6.3, .17, -.03, 4.4, "double", "violet"), P(7.6, 0, -.05, 4.8, "heart", "rose", 1.25), P(9.1, -.3, -.05, 3.8, "crackle", "white"),
            P(9.5, .3, 0, 4, "crackle", "white"), P(10.4, -.12, -.1, 4.9, "star", "gold", 1.2), P(11, .12, 0, 4.3, "peony", "orange"), P(11.5, -.3, -.04, 4, "peony", "sky"),
            P(11.9, .3, -.06, 4.2, "peony", "mint"), P(12.3, 0, -.12, 5.4, "willow", "gold", 1.4), P(12.8, -.18, 0, 4.4, "ring", "violet"), P(13.1, .19, -.02, 4.3, "ring", "rose"),
            P(13.5, 0, -.06, 5, "peony", "white", 1.45) } }
    -- from the other side: the fireworks are behind the camera, only their light is on the faces
    local fb = { { 1.2, "say", "nbf" .. tostring(ids[1]), "내년에도, 다 같이 봐요", 3 } }
    for i, id in ipairs(ids) do fb[#fb + 1] = { 1.6 + i * .45, "emo", "nbf" .. tostring(id), i % 2 == 0 and "heart" or "note" } end
    sh[#sh + 1] = { d = 6.8, night = 1, tr = "whip", cheer = true, faces = true, cam = { { fx, fy + .02, 2.2, 160, 45 }, { fx, fy + .02, 2.4, 195, 46 } }, actors = ring(ids, true),
        fwAuto = { fx, fy, hid = true, gap = .8 }, beats = fb, sparks = true }
    sh[#sh + 1] = { d = 13, night = 1, ease = "io", textAt = .8, cam = { { fx, fy - .02, 1.15, 0, 46 }, { .44, .48, .62, 0, 58 } }, actors = ring(ids, true),
        journal = true, fwAuto = { fx, fy - .15, dim = .55, gap = 1.1 } }
    -- (the credits end themselves: K.credits, A.sceneTap)
    sh[#sh + 1] = { d = 1e9, night = 1, tr = "cont", credits = true, cam = { { .44, .48, .62, 0, 58 }, { .44, .48, .62, 0, 58 } }, actors = ring(ids, true),
        fwAuto = { fx, fy - .15, dim = .5, gap = 1.3 } }
    return sh
end
-- the guide's beginning (2026-12-24, user: "첫손님이올때 말풍선과 함께 컷신 넣은 것처럼 가이드 시작할때도 캐릭터와 배경에 움직임을 넣고 말풍선과
-- 함께 효과를"): the first morning. The cat walks in from the road, the otter who lives by the spring comes to say hello and
-- shows it round: the beach, the grill, the guests of the evening; then the guide's first goal. The otter moves in later
-- (the marshmallow ending). lead: { x, y } = the guide's own arrow over that place; steam: smoke over the grill;
-- petals: leaves on the wind
function A.guideShots()
    local id = (C.nbOrder or {})[1] or "south"; local ok = "nbf" .. tostring(id); local sh = {}
    local cx, cy, ox, oy = .475, .64, .395, .635
    local t = S.tables[1] or { x = .485, y = .64 }
    if abs(t.x - cx) < .12 and abs(t.y - cy) < .08 then cx, cy, ox, oy = .43, .56, .35, .555 end   -- (beside the first table, not in it)
    local cl = nil; for _, s in ipairs(C.v2 and C.v2.spots or C.spots or {}) do if s.node == "clam" then cl = cl or s end end
    local bx, by = cl and cl.x or .875, cl and cl.y or .64
    local function pair(ca, oa) return { catA(cx, cy, ca or "IdleA", faceTo(cx, cy, ox, oy) * .55), nbA(id, ox, oy, oa or "IdleA", faceTo(ox, oy, cx, cy) * .55) } end
    sh[1] = { d = 6.4, night = .34, nightTo = .04, petals = true, cam = { { .46, .6, .8, -14, 58 }, { cx, cy - .02, 1.75, 0, 50 } },
        actors = { walk(catA(cx, cy, "IdleA", 0), .5, 1.0, 0, .62) }, title = { "첫날 아침", "숲속 캠핑장에 새 주인이 왔어요" },
        beats = { { .8, "tone", 523 }, { 1.4, "tone", 659 }, { 2, "tone", 784 }, { 4.2, "anim", "cat", "Cute1", 1.8 }, { 4.3, "emo", "cat", "spark" } } }
    sh[2] = { d = 4.6, night = .04, tr = "cont", ease = "io", petals = true, cam = { { cx, cy - .02, 1.75, 0, 50 }, { cx - .01, cy - .04, 2.5, 8, 45 } }, actors = { catA(cx, cy, "IdleA", 0) },
        beats = { { .3, "say", "cat", "와, 여기가 내 캠핑식당이구나!", 2.6 }, { .4, "anim", "cat", "Victory", 1.6 }, { 3.2, "emo", "cat", "bang" }, { 3.2, "sfx", "pluck", 1.2, .6 } } }
    local meet = pair(); walk(meet[2], ox - .2, oy + .06, 0, .38)
    sh[3] = { d = 6.6, night = .04, tr = "cont", ease = "io", petals = true, cam = { { cx - .01, cy - .04, 2.5, 8, 45 }, { (cx + ox) / 2, cy - .05, 2.35, -6, 46 } }, actors = meet,
        beats = { { 2.5, "anim", ok, "Hi", 2 }, { 2.6, "say", ok, "안녕하세요! 저는 샘가에 사는 수달이에요", 3 }, { 3.2, "anim", "cat", "Hi", 1.8 }, { 4.6, "emo", "cat", "heart" }, { 4.7, "tone", 1046 }, { 5.2, "punch", .04 } } }
    sh[4] = { d = 3.8, tr = "whip", textAt = .3, cam = { { bx - .01, by, 1.6, 10, 50 }, { bx - .01, by - .01, 1.95, 4, 48 } }, actors = {}, lead = { bx, by }, cap = "낮에는 해변과 숲에서 재료를 모으고",
        beats = { { .5, "sfx", "whoosh", 1.1, .5 }, { .9, "tone", 587 } } }
    sh[5] = { d = 3.8, night = .1, tr = "whip", textAt = .3, cam = { { A.COUNTER_X, .33, 1.9, -12, 48 }, { A.COUNTER_X, .33, 2.3, -4, 46 } }, actors = { catA(A.COUNTER_X + .062, .375, "Cute1", faceTo(A.COUNTER_X + .062, .375, A.COUNTER_X, .365) * .6) }, steam = { A.COUNTER_X, .365 }, cap = "그릴 앞에서 맛있게 요리하면",
        beats = { { .5, "sfx", "sizzle", 1, .8 }, { .9, "tone", 698 }, { 1.6, "emo", "cat", "note" } } }
    local function gst(n, dx, k0) local x, y, yaw = A.seatOf({ id = n }, t); return walk({ key = "gs" .. n, model = "guest_" .. (n * 3), x = x, y = y, h = 0, anim = nil, yaw = yaw, s = A.GUEST_S }, x + dx, y + .24, k0, k0 + .5) end
    sh[6] = { d = 4.6, night = .55, nightTo = .8, tr = "whip", textAt = .3, flies = true, cam = { { t.x, t.y + .02, 1.6, 12, 50 }, { t.x, t.y, 2.05, 2, 47 } }, actors = { gst(1, .05, 0), gst(2, -.03, .1) }, cap = "저녁에 배고픈 손님들이 찾아와요",
        beats = { { .9, "tone", 784 }, { 2.9, "emo", "gs1", "heart" }, { 3.3, "emo", "gs2", "note" } } }
    sh[7] = { d = 6.8, night = .02, tr = "flash", ease = "io", petals = true, cam = { { (cx + ox) / 2, cy - .05, 2.35, -6, 46 }, { (cx + ox) / 2, cy - .04, 2.05, 6, 48 } }, actors = pair(),
        beats = { { .5, "say", ok, "첫 재료로 조개부터 캐 볼까요?", 2.6 }, { .6, "anim", ok, "Cute1", 2 }, { 3.2, "say", "cat", "좋아요, 맛있는 걸 만들어 볼게요!", 2.4 }, { 3.3, "anim", "cat", "Victory", 1.8 }, { 3.5, "emo", "cat", "spark" },
            { 4.4, "anim", ok, "Yes", 1.6 }, { 4.5, "emo", ok, "heart" } } }
    return sh
end
-- what blows, smokes and points in the guide's shots
function A.guideFx(sh)
    if sh.steam then
        local x, y = A.px(sh.steam[1], sh.steam[2], 2.6); local z = min(R3.zoom or 1, 2.4)
        for j = 1, 7 do local ph = (now * .45 + j / 7) % 1; local r = (10 + 30 * ph) * z; G.alpha = (1 - ph) * .3; G.shape("glow", x + sin(j * 2.1 + now * 1.3) * 16 * z * ph, y - ph * 90 * z, r, r, "#ffffff") end
    end
    if sh.lead then
        local x, y = A.px(sh.lead[1], sh.lead[2], 1.2); local k = (now * .9) % 1; local z = min(R3.zoom or 1, 2)
        G.alpha = 1 - k; G.ringE(x, y + 10, (18 + 40 * k) * z, (9 + 20 * k) * z, "#ffe9a8"); G.alpha = 1
        G.spr("u_arrow", x + 3, y - 66 * z + 6 + sin(now * 7) * 8, 74 * z, false, 0, .28, "#000000"); G.spr("u_arrow", x, y - 66 * z + sin(now * 7) * 8, 74 * z)
    end
    if sh.petals then
        for j = 1, 20 do
            local sp = 40 + (j % 5) * 14; local x = (j * 211 + now * sp * 1.6) % (W + 80) - 40; local y = (j * 137 + now * sp + sin(now * 1.4 + j) * 26) % (H + 60) - 30
            G.alpha = .75; G.shape("circle", x, y, 13, 6 + 3 * sin(now * 3 + j), j % 3 == 0 and "#ffc9d8" or (j % 3 == 1 and "#ffe6ee" or "#bfe39a"), (j * 40 + now * 90) % 360)
        end
    end
    G.alpha = 1
end
local function logShot(sc)
    if not V.demo then return end
    local sh = sc.shots and sc.shots[sc.i]
    this.scriptObject:Log("[FM_DEMO] SCENE " .. sc.which .. " shot " .. tostring(sc.i) .. "/" .. tostring(sc.shots and #sc.shots) .. (sh and sh.game and (" game " .. sh.game) or ""))
end
function A.endSeen(which) if S and S.show == which then A.send("EndSeen", { which = which }) end end
function A.startScene(which)
    V.wantShow = nil; V.shown[which] = true
    if which == "guide" and (not R3 or not R3.Look) then return end
    if not R3 or not R3.Look then A.endSeen(which); if which == "fin" then A.startCredits() else A.startCutscene("A") end; return end
    A.closeSheet(); cat.path = nil; cat.after = nil
    V.sc = { which = which, t0 = now, fw = {}, cam0 = { R3.fx, R3.fy, R3.zoom, R3.yaw, R3.elev } }
end
function A.endScene(skipped)
    local sc = V.sc; if not sc then return end
    V.sc = nil; V.scOut = now; A.endSeen(sc.which)
    if R3 and sc.cam0 then R3.Look(sc.cam0[1], sc.cam0[2], sc.cam0[3]); R3.Face(sc.cam0[4], sc.cam0[5]); R3.fh = nil end
    if V.head then V.head.cat = nil end
    if V.demo then this.scriptObject:Log("[FM_DEMO] SCENE " .. sc.which .. (skipped and " skipped" or " over")) end
    -- (the credits are the scene's last shot now; A.startCredits is only for a client without the 3D view, A.startScene)
    if sc.which == "fin" then A.say("이웃들과 함께 캠핑장을 이어 가세요") end
    if sc.which == "guide" then V.guidePop = now end   -- (the guide card comes in with a hop)
end
-- the camera and the hour of the shot on screen (every frame, before the 3D view is drawn)
function A.sceneCam()
    local sc = V.sc; local sh = sc and sc.shots and sc.shots[sc.i]
    if not sh or not sh.cam or not R3 then return end
    local t = now - sc.at; local k = clamp(t / sh.d, 0, 1)
    -- a cut drifts and settles; ease "io": a move eases both ways; "lin": a steady crawl
    k = sh.ease == "io" and ease(k) or (sh.ease == "lin" and k or k * (2 - k))
    local a, b = sh.cam[1], sh.cam[2]
    -- (a hand-held sway; a push in at a toast or a seal; a shake under a burst; the swing of a whip cut)
    local x, y, zoom, yaw = lerp(a[1], b[1], k) + sin(now * .37) * .0012, lerp(a[2], b[2], k), lerp(a[3], b[3], k), lerp(a[4], b[4], k) + sin(now * .5) * .3
    if sc.punchAt then zoom = zoom * (1 + (sc.punchA or .05) * math.exp(-(now - sc.punchAt) * 6)) end
    if sc.flashAt and not sh.faces and now - sc.flashAt < .3 then y = y + sin(now * 70) * .0016 * (1 - (now - sc.flashAt) / .3) / zoom end
    local nx = sc.shots[sc.i + 1]
    if sh.tr == "whip" and t < .3 then yaw = yaw + (1 - t / .3) ^ 3 * 26 end
    if nx and nx.tr == "whip" and t > sh.d - .14 then yaw = yaw - ((t - (sh.d - .14)) / .14) ^ 2 * 16 end
    -- 2026-12-24 (user: "컷신의 구도도 조금 밋밋해. 대화할때는 정면을 볼수있게 구도를 좀 조정해줘"): the shots were laid out for a camera high over
    -- the camp (45 to 60 degrees). All but the wide ones now look from low down, at the height of the characters (45 -> 24, 50 -> 35,
    -- 62 stays); and while a line is said the camera goes to the speaker's face (K.talkCam)
    local el = lerp(a[5], b[5], k); local low = clamp((62 - el) / 17, 0, 1); local fh = low * .9; el = el - 21 * low
    x, y, zoom, yaw, el, fh = K.talkCam(sc, sh, t, x, y, zoom, yaw, el, fh)
    R3.Look(x, y, zoom); R3.Face(yaw, el); R3.fh = fh
    V.nightK = lerp(sh.night or 0, sh.nightTo or sh.night or 0, k); V.openT = V.nightK > .3 and 3 or 0
end
-- the talk's camera: low and close, in front of the one who speaks, the listener at its side (as in Animal Crossing). It goes
-- there with the first line of a shot and stays while there are lines; between two speakers it glides over. sc.tkw: how
-- far it has gone (0 the shot's own camera, 1 the talk's), sc.tkKey: who speaks
function K.talkCam(sc, sh, t, x, y, zoom, yaw, el, fh)
    local cur, more
    for _, b in ipairs(sh.beats or {}) do if b[2] == "say" then if b[1] <= t + .1 then cur = b; more = nil else more = true end end end
    if cur and not more and t > cur[1] + (cur[5] or 2.8) + .5 and sh.d - t > 1.3 then cur = nil end
    if sc.tkShot ~= sc.i then sc.tkShot = sc.i; if sh.tr ~= "cont" then sc.tkw = 0; sc.tk = nil end end
    local dt = clamp(V.fxStep or .016, 0, .1); local w0 = sc.tkw or 0
    local function at(key) local hd = V.head and V.head[key]; if hd and hd.x then return hd.x, hd.y end; for _, a in ipairs(sh.actors or {}) do if a.key == key then return a.x, a.y, a.yaw end end end
    local ax, ay = nil, nil; if cur then ax, ay = at(cur[3]) end
    if ax then
        -- the listener: whoever stands nearest
        local bx, by, bd = nil, nil, 1e9
        for _, a in ipairs(sh.actors or {}) do if a.key ~= cur[3] and not a.model:match("stick") then
            local qx, qy = at(a.key); local d = qx and hypot((qx - ax) * 32, (qy - ay) * 23.5) or 1e9; if d < bd then bx, by, bd = qx, qy, d end end end
        local solo = not bx or bd > 7; if solo then bx, by, bd = ax, ay, 0 end
        local own = 0; for _, a in ipairs(sh.actors or {}) do if a.key == cur[3] then own = a.yaw or 0 end end
        local turn = clamp(((own - yaw + 180) % 360 - 180) * .35, -20, 20)
        -- (the heads stay under the upper bar and the feet by the line's box: the otter is 2.7 high)
        local want = { ax + (bx - ax) * .4, ay + (by - ay) * .4, (solo and 16 or 14.6) / max(4.5, (bd + 2.8) / 1.78), yaw + turn, 13, 1.02 }
        if not sc.tk then sc.tk = want else local g = 1 - math.exp(-6 * dt); for j = 1, 6 do sc.tk[j] = sc.tk[j] + (want[j] - sc.tk[j]) * g end end
        sc.tkKey = cur[3]
        sc.tkw = (w0 == 0 and cur[1] < .75 and sh.tr ~= "cont") and 1 or min(1, w0 + dt / .55)
    else sc.tkw = max(0, w0 - dt / .7) end
    local g = ease(sc.tkw or 0); local q = sc.tk
    if g <= 0 or not q then return x, y, zoom, yaw, el, fh end
    return lerp(x, q[1], g), lerp(y, q[2], g), lerp(zoom, q[3], g), lerp(yaw, q[4], g), lerp(el, q[5], g), lerp(fh, q[6], g)
end
-- what stands between a low camera and the ones it looks at is left out of the picture
function A.sceneClear(it)
    local sc = V.sc; local sh = sc and sc.shots and sc.shots[sc.i]
    if not sh or not R3 or not R3.bk or (R3.elev or 50) > 42 then return end
    local talk = (sc.tkw or 0) > .3; local keep = {}
    for _, a in ipairs(sh.actors or {}) do keep[a.key] = true end
    local yw = math.rad(R3.yaw or 0); local c, s = cos(yw), sin(yw)
    for i = #it, 1, -1 do
        local o = it[i]
        if not keep[o.key] and o.model ~= "bigfire" and not o.model:match("^tile_") and not o.model:match("^fx_") then
            local dx, dz = (o.x - R3.fx) * 32, (R3.fy - o.y) * 23.5; local ahead, side = dx * s + dz * c, abs(dx * c - dz * s)
            if ahead < (talk and -.8 or -R3.bk * .4) and ahead > -R3.bk - 2.5 and side < (R3.bk + ahead) * 1.05 + 1.3 then table.remove(it, i) end
        end
    end
end
-- the shot's actors (A.view3d, in place of the player's cat and the neighbours on their rounds)
function A.sceneActors(add)
    local sc = V.sc; local sh = sc and sc.shots and sc.shots[sc.i]
    if not sh then return end
    local k = clamp((now - sc.at) / (sh.d or 1), 0, 1)
    for j, a in ipairs(sh.actors or {}) do
        local x, y, anim, yaw = a.x, a.y, a.anim, a.yaw
        if a.from then
            local m = clamp((k - a.mv[1]) / (a.mv[2] - a.mv[1]), 0, 1)
            if m < 1 then x, y = lerp(a.from[1], a.x, m), lerp(a.from[2], a.y, m); anim = a.walk or "Walk"; yaw = faceTo(a.from[1], a.from[2], a.x, a.y) end
        end
        -- (a beat's state for a while; under the fireworks every third one jumps at a burst, in turn)
        local ov = sc.anim and sc.anim[a.key]
        if ov and now < ov[2] then anim = ov[1]
        elseif sh.cheer and sc.cheerAt and now - sc.cheerAt < .75 and (j + (sc.fw.n or 0)) % 3 == 0 then anim = "Jump" end
        yaw = yaw or (R3.yaw or 0)
        -- in a talk the speaker turns its face toward the camera, the other one toward the speaker
        if (sc.tkw or 0) > .4 and sc.tkKey and not (a.from and k < a.mv[2]) and #(sh.actors or {}) <= 5 and not a.model:match("stick") then
            local q = V.head[sc.tkKey]
            if a.key == sc.tkKey then yaw = (R3.yaw or 0) + clamp((yaw - (R3.yaw or 0) + 180) % 360 - 180, -5, 5)   -- (its place left or right of the middle turns it some more)
            elseif q and q.x then yaw = (R3.yaw or 0) + clamp((faceTo(x, y, q.x, q.y) - (R3.yaw or 0) + 180) % 360 - 180, -62, 62) end
        end
        local hd = V.head[a.key]; if not hd then hd = { yaw = yaw }; V.head[a.key] = hd end
        if sc.drawn ~= sc.i then hd.yaw = yaw else local d = (yaw - hd.yaw + 180) % 360 - 180; hd.yaw = hd.yaw + d * min(1, (V.fxStep or .016) * 8) end
        hd.x, hd.y = x, y
        local o = add(a.key, a.model, x, y, a.h or 0, hd.yaw, a.s); o.anim = anim; o.acc = a.acc; o.tilt = a.tilt
        if a.model:match("^guest_") then o.anim = nil; o.flag = "isRun"; o.on = a.from ~= nil and k < a.mv[2] and k >= a.mv[1]; o.rate = 1 end   -- (the penguins' own Animator has no state Walk)
    end
    sc.drawn = sc.i
end
function A.sceneTap(x, y)
    local sc = V.sc; if not sc or not sc.shots then return end
    if x < 176 and y < 66 then A.endScene(true); return end   -- (top left: the Scene's own menu button sits top right)
    local sh = sc.shots[sc.i]; if not sh or sh.game then return end
    -- the credits: a tap goes to the last card, a tap on that card ends the scene
    if sh.credits then if not sc.credEnd then sc.credEnd = now elseif now - sc.credEnd > .7 then A.endScene() end; return end
    -- in a talk a tap first shows the whole line, then goes to the next one
    local b = sc.say
    if b and (sc.tkw or 0) > .4 then
        if not b.all and ulen(b.text) > floor((now - b.t0) * 26) + 1 then b.all = true; return end
        for i = sc.bi + 1, #(sh.beats or {}) do if sh.beats[i][2] == "say" then sc.at = now - sh.beats[i][1]; sc.bi = i - 1; sc.say = nil; return end end
    end
    -- (the shot is cut short to where its way out begins; what it had left to say is dropped)
    local t = now - sc.at; local nx = sc.shots[sc.i + 1]
    local lead = (not nx and 1.3) or ((nx.game or (nx.tr or "fade") == "fade") and .5) or (nx.tr == "whip" and .14) or 0
    if t > .8 and t < sh.d - lead - .2 then sc.at = now - sh.d + lead; sc.bi = #(sh.beats or {}); sc.say = nil end
end
-- ---- the scene's kit (2026-12-14 user: "마쉬멜로 엔딩, 마지막 불꽃놀이 엔딩 게임 퀄리티 있게 바꿔줘"; a port of the scene
-- player of output/prototype/camp3d_ending.js). A shot may carry beats ({ second, kind, ... }: a line said in a bubble
-- over an actor, a mark over a head, a sound, a state of the Animator for a while, a flare of the fire, a push of the
-- camera), a way in (tr: "fade" through black, "whip" a quick swing, "flash" out of white, "cont" none) and fireworks
-- that rise from the ground of the camp and burst in shapes (fw: a programme, fwAuto: now and then). ----
function K.cut(s, n)
    local i, c = 1, 0
    while i <= #s and c < n do local b = s:byte(i); i = i + (b >= 240 and 4 or (b >= 224 and 3 or (b >= 192 and 2 or 1))); c = c + 1 end
    return s:sub(1, i - 1)
end
-- where actor key stands on screen, h above the ground
function K.head(key, h) local hd = V.head and V.head[key]; if not hd or not hd.x then return nil end; return A.px(hd.x, hd.y, h or 3) end
-- a neighbour's sticker (the intro's pictures), size high
function K.sticker(nbm, cx, cy, size, dark)
    local name = "intro_stk_" .. tostring(nbm); local r = R[name]
    if r then G.shape(name, cx, cy, size * (r[6] or 1), size, dark and "#0b1624" or "#ffffff")
    else G.circ(cx, cy, size * .4, dark and "#0b1624" or (NBCOL[nbm] or GOLD)) end
end
function K.heart(x, y, r, col)
    G.circ(x - r * .5, y - r * .3, r * .56, col); G.circ(x + r * .5, y - r * .3, r * .56, col); G.shape("px", x, y + r * .22, r * 1.05, r * 1.05, col, 45)
end
-- a mark over an actor's head: it pops up, drifts and goes (false when it is over)
function K.emote(e)
    local a = now - e.t0; if a > 1.5 then return false end
    local x, y = K.head(e.key, 3.5); if not x then return false end
    local s = (.5 + .5 * min(1, a / .18)) * (1 + .1 * sin(a * 9)); y = y - 14 - a * 22
    G.alpha = clamp((1.5 - a) / .4, 0, 1)
    if e.kind == "heart" then K.heart(x, y, 15 * s, "#ff6b8a")
    elseif e.kind == "spark" then G.shape("star", x, y, 40 * s, 40 * s, GOLD, a * 90)
    elseif e.kind == "note" then
        local r = 9 * s
        G.ell(x - r * .2, y + r, r, r * .78, "#8ff2c8"); G.line(x + r * .7, y + r, x + r * .7, y - r * 1.6, "#8ff2c8", 3.5 * s)
        G.line(x + r * .7, y - r * 1.6, x + r * 1.9, y - r, "#8ff2c8", 4.5 * s)
    else G.circ(x, y, 19 * s, GOLD); G.text("!", x, y, 30 * s, "#3a2718", "center") end
    G.alpha = 1
    return true
end
-- the line an actor says: a bubble over its head, typed out (false when it is over)
function K.bubble(b, bh)
    local a = now - b.t0; if a > b.d then return false end
    local x, y = K.head(b.key, 3.6); if not x then return false end
    local fs = 23; local w = min(640, ulen(b.text) * fs * .9 + 60)
    x = clamp(x, w / 2 + 24, W - w / 2 - 24); y = clamp(y - 40, bh + 58, H - bh - 70)
    local pop = ease(min(1, a / .2)); local yy = y + (1 - pop) * 10
    G.alpha = min(pop, clamp((b.d - a) / .25, 0, 1))
    G.pill(x - w / 2 + 3, yy - 24, w, 56, "#00000050"); G.pill(x - w / 2, yy - 28, w, 56, "#fff8e4")
    G.circ(x - 6, yy + 35, 7, "#fff8e4"); G.circ(x - 14, yy + 47, 4, "#fff8e4")
    if b.who ~= "" then
        local lw = ulen(b.who) * 15 + 26
        G.pill(x - w / 2 + 18, yy - 48, lw, 24, b.col); G.text(b.who, x - w / 2 + 18 + lw / 2, yy - 36, 14, "#3a2718", "center")
    end
    G.text(K.cut(b.text, floor(a * 26) + 1), x - w / 2 + 30, yy, fs, "#3a2718", "left", w - 44)
    G.alpha = 1
    return true
end
-- the line in a talk: a wide box at the foot of the picture, the speaker's name on its rim, a mark that hops when the line
-- is all there; the speaker's voice while it is written
function K.talkBox(b, bh)
    local a = now - b.t0; if a > b.d then return false end
    local n, all = b.all and 999 or floor(a * 26) + 1, ulen(b.text)
    if n < all then A.mumble(b.v, .8) end
    local pop = ease(min(1, a / .2)); local w, h = 880, 124; local x, y = W / 2 - w / 2, H - bh - h - 14 + (1 - pop) * 20
    G.alpha = min(pop, clamp((b.d - a) / .18, 0, 1))
    G.rrs(x + 3, y + 8, w, h, "#00000040", 44); G.rrs(x - 5, y - 5, w + 10, h + 10, "#e6c893", 48); G.rrs(x, y, w, h, "#fffaf0", 44)
    if b.who ~= "" then
        local lw = ulen(b.who) * 20 + 48
        G.pill(x + 46, y - 23, lw, 42, "#00000030"); G.pill(x + 44, y - 27, lw, 42, b.col); G.text(b.who, x + 44 + lw / 2, y - 6, 20, "#3a2718", "center")
    end
    G.text(K.cut(b.text, n), x + 62, y + h / 2 + 6, 29, "#5a3a22", "left", w - 150)
    if n >= all then G.shape("tri", x + w - 56, y + h - 32 + abs(sin(now * 5)) * 7, 24, 15, "#ef9040", 180) end
    G.alpha = 1
    return true
end
-- a title: the words, a gold rule that grows under them with a star, a second line
function K.title(tt, y, t)
    local g = ease(clamp((t - .5) / .9, 0, 1))
    G.outlined(tt[1], W / 2, y, 54, GOLD)
    G.rect(W / 2 - 170 * g, y + 37, 340 * g, 3, GOLD); G.shape("star", W / 2, y + 38, 22 * g, 22 * g, GOLD, t * 40)
    if tt[2] then G.outlined(tt[2], W / 2, y + 72, 24, CREAM) end
end
-- the eight places of the village along the top: who lives here already, who is still to come
function K.row(sh, bh)
    local ids = C.nbOrder or {}; local n = #ids; if n == 0 then return end
    local gap = 86; local x0, y = W / 2 - gap * (n - 1) / 2, bh + 122
    if sh.top then G.outlined(sh.top, W / 2, bh + 54, 28, CREAM) end
    for i, id in ipairs(ids) do
        local z = C.nb and C.nb[id]; local got = type(S.nb and S.nb[id]) == "table"; local x = x0 + (i - 1) * gap
        G.circ(x, y, 36, got and GOLD or "#31465c"); G.circ(x, y, 32, got and "#fff8e4" or "#1a2a3c")
        K.sticker(z and z.nbm, x, y, 50, not got)
        if not got then G.text("?", x, y, 26, "#ffffff88", "center") end
    end
end
-- a neighbour's name plate: { who, the zone, a word, i, n, colour, model }
function K.plate(p, bh, t)
    local x0, y0 = 64 - (1 - ease(clamp((t - .45) / .5, 0, 1))) * 60, H - bh - 162
    G.rrs(x0, y0, 580, 130, "#0b1624d2", 18); G.rrs(x0, y0 + 16, 7, 98, p[6] or GOLD, 3)
    G.circ(x0 + 70, y0 + 65, 42, p[6] or GOLD); G.circ(x0 + 70, y0 + 65, 38, "#fff8e4"); K.sticker(p[7], x0 + 70, y0 + 65, 60)
    G.text(p[1], x0 + 128, y0 + 34, 30, GOLD, "left", 380)
    G.text(p[2], x0 + 128, y0 + 66, 16, SOFT, "left", 400)
    G.text('"' .. K.cut(p[3], floor(max(0, t - .9) * 24)) .. '"', x0 + 128, y0 + 98, 19, CREAM, "left", 440)
    for i = 1, p[5] do G.circ(x0 + 580 - 24 - (p[5] - i) * 16, y0 + 24, i == p[4] and 5.5 or 3.5, i <= p[4] and GOLD or "#ffffff55") end
end
function K.chapter(c, ca)
    G.text(c[1], W / 2, H / 2 - 80, 22, SOFT, "center")
    G.outlined(c[2], W / 2, H / 2 - 20, 62, GOLD)
    G.rect(W / 2 - 150 * ca, H / 2 + 34, 300 * ca, 3, GOLD); G.shape("star", W / 2, H / 2 + 35, 22 * ca, 22 * ca, GOLD)
    G.text(c[3], W / 2, H / 2 + 76, 24, CREAM, "center")
end
-- the camping journal: the numbers count up, every neighbour's stamp is pressed in turn, the review, a red seal
function K.journal(sc, ca, t)
    local rv = S.ui and S.ui.review
    local cw, chh = 760, 480; local x0, y0 = W / 2 - cw / 2, (H - chh) / 2 - (1 - ca) * 14
    local built, ids = 0, {}
    for _, p in ipairs(S.placed or {}) do if C.bld and C.bld[p.type] then built = built + 1 end end
    for _, id in ipairs(C.nbOrder or {}) do if type(S.nb and S.nb[id]) == "table" then ids[#ids + 1] = id end end
    local served = rv and rv.facts and rv.facts.served
    local up = ease(clamp((t - 1.2) / 1.6, 0, 1))
    G.rrs(x0 + 6, y0 + 9, cw, chh, "#00000066", 26)
    G.rrs(x0, y0, cw, chh, "#f3dfb0", 26); G.rrs(x0 + 12, y0 + 12, cw - 24, chh - 24, "#fff8e4", 18)
    G.text("캠핑 일지", W / 2, y0 + 50, 34, "#7a4a22", "center")
    G.rect(x0 + 70, y0 + 80, cw - 140, 2, "#d9b98a")
    local st = { { S.day, "일", "함께한 날" }, { served, "접시", "대접한 요리" }, { #ids, "집", "이웃" }, { built, "곳", "지은 시설" } }
    for i, s in ipairs(st) do
        local cx = x0 + cw * (i - .5) / 4
        G.text((type(s[1]) == "number" and tostring(floor(s[1] * up + .5)) or "-") .. s[2], cx, y0 + 122, 36, "#3a2718", "center")
        G.text(s[3], cx, y0 + 158, 16, "#8a6540", "center")
    end
    G.rect(x0 + 70, y0 + 186, cw - 140, 2, "#d9b98a")
    local gap = min(82, (cw - 120) / max(1, #ids)); local sx0 = W / 2 - gap * (#ids - 1) / 2
    for i, id in ipairs(ids) do
        local a = t - 4 - (i - 1) * .26; local x, y = sx0 + (i - 1) * gap, y0 + 238
        G.circ(x, y, 30, "#f3dfb0")
        if a > 0 then
            local s = 1 + .7 * max(0, 1 - a / .16); local z = C.nb and C.nb[id]
            G.circ(x, y, 31 * s, NBCOL[z and z.nbm] or GOLD); G.circ(x, y, 27 * s, "#fff8e4"); K.sticker(z and z.nbm, x, y, 44 * s)
            if (sc.stamp or 0) < i then sc.stamp = i; if a < .3 then A.sfx("thud", 1.5 + i * .05, .5) end end
        end
    end
    local ra = clamp((t - 6.4) / .6, 0, 1)
    if ra > 0 then
        local al = G.alpha; G.alpha = al * ra
        G.text("한줄평", W / 2, y0 + 294, 17, "#b5762f", "center")
        G.text(rv and rv.title or "숲속 마을의 캠프지기", W / 2, y0 + 328, 30, "#3a2718", "center", cw - 80)
        G.text(rv and rv.line or "모든 이웃과 함께한 캠핑이 일지에 남았어요.", W / 2, y0 + 386, 18, "#6b4a2c", "center", cw - 250, 70)
        G.alpha = al
    end
    local sa = t - 7.6
    if sa > 0 then
        local s = 1 + 1.2 * max(0, 1 - sa / .18); local x, y = x0 + cw - 92, y0 + chh - 84
        G.ring(x, y, 50 * s, "#d8452e"); G.ring(x, y, 41 * s, "#d8452e", true)
        G.text("마을", x, y - 13, 21 * s, "#d8452e", "center"); G.text("완성", x, y + 13, 21 * s, "#d8452e", "center")
        if not sc.seal then sc.seal = true; if sa < .3 then A.sfx("thud", .7, 1); sc.punchAt = now; sc.punchA = .04 end end
    end
end
-- the credits roll over the camp at night (the list of the old credits); then a last card that waits for a tap
function K.credits(sc, t)
    G.alpha = min(1, t / 1.2) * .62; G.rect(0, 0, W, H, INK); G.alpha = 1
    if not sc.credEnd then
        local y = H + 40 - t * CREDIT_SPEED
        for _, l in ipairs(CREDITS) do
            local size = l[2] or 24
            if l[1] ~= "" and y > -60 and y < H + 60 then G.outlined(l[1] == "@title" and A.endTitle() or l[1], W / 2, y, size, l[3] or CREAM) end
            y = y + size + CREDIT_GAP
        end
        if y < -40 then sc.credEnd = now end
        return
    end
    local a = now - sc.credEnd; local k = ease(min(1, a / .8))
    G.alpha = k
    G.outlined("고마워요!", W / 2, H / 2 - 44 - (1 - k) * 14, 64, GOLD)
    G.rect(W / 2 - 160 * k, H / 2 + 8, 320 * k, 3, GOLD); G.shape("star", W / 2, H / 2 + 9, 24 * k, 24 * k, GOLD, a * 40)
    G.outlined("이웃들과의 캠핑은 계속돼요", W / 2, H / 2 + 52, 26, CREAM)
    if a > 1.2 then G.alpha = .55 + .3 * sin(now * 3); G.text("화면을 누르면 캠핑장으로 돌아가요", W / 2, H - 100, 18, "#ffffff", "center") end
    G.alpha = 1
    if a > 14 then A.endScene() end
end
-- ---- fireworks of the camp: a rocket rises from the ground point (x, y) to height h in RISE seconds and bursts. A
-- burst is flat toward the camera: its centre and the size of one unit there are projected (A.px), its sparks are
-- laid out on screen from their age (nothing is stepped). hid: only its light is seen (the camera looks the other way). ----
function K.dirs(kind)
    local d = {}
    local function circle(n, r, c, sq) for i = 1, n do local a = i / n * pi * 2 + r; d[#d + 1] = { cos(a) * r, sin(a) * r * (sq or 1), c } end end
    if kind == "ring" then circle(30, 1, 1, .5)
    elseif kind == "double" then circle(24, 1, 1); circle(14, .55, 2)
    elseif kind == "willow" then circle(26, 1, 1); circle(12, .6, 1)
    elseif kind == "heart" then
        for i = 1, 32 do local a = i / 32 * pi * 2; local s = sin(a); d[#d + 1] = { 16 * s * s * s / 17, -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 17, 1 } end
    elseif kind == "star" then
        local function pt(j) local a = -pi / 2 + j * pi / 5; local r = j % 2 == 0 and 1 or .42; return cos(a) * r, sin(a) * r end
        for i = 0, 29 do
            local x1, y1 = pt(floor(i / 3)); local x2, y2 = pt(floor(i / 3) + 1); local f = (i % 3) / 3
            d[#d + 1] = { x1 + (x2 - x1) * f, y1 + (y2 - y1) * f, 1 }
        end
    elseif kind == "crackle" then
        for i = 1, 38 do local a, r = (i * 2.399) % (pi * 2), .25 + ((i * 37) % 76) / 100; d[#d + 1] = { cos(a) * r, sin(a) * r, i % 3 == 0 and 2 or 1 } end
    else circle(22, 1, 1); circle(14, .64, 2); circle(8, .32, 1) end
    return d
end
function K.launch(fw, x, y, h, kind, col, size, hid)
    fw.r[#fw.r + 1] = { x = x, y = y, h = h, kind = kind or "peony", col = FWC[col] or col or FWC.gold, size = size or 1, t0 = now, hid = hid }
    if not hid then A.sfx("whoosh", rnd(1.1, 1.5), .35) end
end
function K.fireworks(sc, sh, t)
    local fw = sc.fw; fw.r = fw.r or {}; fw.b = fw.b or {}
    if sh.fw then
        fw.i = fw.i or 0
        while fw.i < #sh.fw and t >= sh.fw[fw.i + 1][1] do fw.i = fw.i + 1; local p = sh.fw[fw.i]; K.launch(fw, p[2], p[3], p[4], p[5], p[6], p[7]) end
    end
    local o = sh.fwAuto
    if o and now >= (fw.next or 0) then
        fw.next = now + rnd(o.gap or .9, (o.gap or .9) + .6); fw.k = (fw.k or 0) + 1
        K.launch(fw, o[1] + rnd(-.3, .3), o[2] + rnd(-.08, .04), rnd(3.8, 5.2), FWK[fw.k % #FWK + 1], FWN[(fw.k * 3) % #FWN + 1], rnd(.9, 1.2), o.hid)
    end
    local ce = max(.2, cos(math.rad(R3.elev or 50))); local dim = o and o.dim or 1
    for j = #fw.r, 1, -1 do
        local q = fw.r[j]; local u = (now - q.t0) / RISE
        if u >= 1 then
            table.remove(fw.r, j)
            if #fw.b < 7 then fw.b[#fw.b + 1] = { x = q.x, y = q.y, h = q.h, kind = q.kind, col = q.col, size = q.size, t0 = now, hid = q.hid } end
            fw.n = (fw.n or 0) + 1; sc.cheerAt = now; sc.flashAt = now; sc.flashCol = q.col
            A.sfx(q.kind == "crackle" and "crack" or "thud", q.kind == "willow" and .5 or rnd(.6, .85), q.hid and .5 or 1)
        elseif not q.hid then
            local hh = q.h * (1 - (1 - u) * (1 - u))
            for k = 0, 3 do
                local x, y = A.px(q.x, q.y, max(0, hh - k * .32))
                G.alpha = (1 - k / 4) * dim; G.circ(x + sin(now * 9 + j + k) * 1.5, y, 4 - k * .7, k == 0 and "#ffffff" or q.col)
            end
        end
    end
    for j = #fw.b, 1, -1 do
        local b = fw.b[j]; local a = now - b.t0; local willow = b.kind == "willow"; local life = willow and 2.5 or 1.8
        if a > life then table.remove(fw.b, j)
        elseif not b.hid then
            local cx, cy = A.px(b.x, b.y, b.h); local _, cy1 = A.px(b.x, b.y, b.h + 1)
            local u = abs(cy - cy1) / ce   -- pixels to one unit of the camp, where the burst is
            if cx > -300 and cx < W + 300 and cy > -300 and cy < H + 200 and u > 1 and u < 400 then
                local k = a / life; local al = (1 - k * k) * dim
                local rr = 2.2 * b.size * u * (1 - math.exp(-3.4 * a)); local drop = (willow and .9 or .35) * u * a * a
                if a < .28 then G.alpha = (1 - a / .28) * .9 * dim; G.shape("glow", cx, cy, 5 * u * b.size, 5 * u * b.size, "#ffffff") end
                local D = K.D[b.kind]; if not D then D = K.dirs(b.kind); K.D[b.kind] = D end
                local sz = max(3, (willow and 5 or 6.5) * b.size * (1 - k * .5))
                for i, d in ipairs(D) do
                    local fall = willow and (.6 + .4 * abs(d[1])) or 1
                    if b.kind == "crackle" then G.alpha = al * (sin(now * 31 + i * 5.1) > 0 and 1 or .3) else G.alpha = al * (.82 + .18 * sin(now * 14 + i)) end
                    G.shape("circle", cx + d[1] * rr, cy + d[2] * rr + drop * fall, sz, sz, d[3] == 2 and "#fff6e0" or b.col)
                    if willow and i % 2 == 0 then
                        local a2 = max(0, a - .16); local r2 = 2.2 * b.size * u * (1 - math.exp(-3.4 * a2))
                        G.alpha = al * .4; G.shape("circle", cx + d[1] * r2, cy + d[2] * r2 + .9 * u * a2 * a2 * fall, sz * .7, sz * .7, b.col)
                    end
                end
            end
        end
    end
    G.alpha = 1
end
-- the light of the newest burst: over the whole picture, on the ground round the fire, on the faces (sh.faces)
function K.flash(sc, sh, fx, fy)
    local a = sc.flashAt and (now - sc.flashAt) or 9; if a > .6 then return end
    local k = 1 - a / .6; local col = sc.flashCol or GOLD; local z = R3.zoom or 1
    G.alpha = .1 * k; G.rect(0, 0, W, H, col)
    local x, y = A.px(fx, fy, 0)
    G.alpha = .28 * k; G.shape("glow", x, y, 620 * z, 300 * z, col)
    if sh.faces then
        for _, ac in ipairs(sh.actors or {}) do local hx, hy = K.head(ac.key, 2.2); if hx then G.alpha = .5 * k; G.shape("glow", hx, hy, 70 * z, 70 * z, col) end end
    end
    G.alpha = 1
end
-- a beat of the shot comes due
function K.beat(sc, b)
    local k = b[2]
    if k == "say" then
        local txt, key, z = b[4], b[3], nil
        if type(txt) == "function" then txt = txt(sc) end
        for id, n in pairs(C.nb or {}) do if "nbf" .. tostring(id) == key then z = n end end
        sc.say = { key = key, text = txt, t0 = now, d = b[5] or 2.8, who = key == "cat" and "나" or (z and z.who or ""), v = key == "cat" and "cat" or (z and z.nbm), col = z and NBCOL[z.nbm] or GOLD }
        A.sfx("pluck", 1.4, .35)
    elseif k == "emo" then sc.emo[#sc.emo + 1] = { key = b[3], kind = b[4], t0 = now }
    elseif k == "sfx" then A.sfx(b[3], b[4], b[5])
    elseif k == "tone" then A.tone(b[3], .2, nil, b[4] or .08)
    elseif k == "anim" then sc.anim[b[3]] = { b[4], now + (b[5] or 1.2) }
    elseif k == "flare" then sc.flareAt = now
    elseif k == "punch" then sc.punchAt = now; sc.punchA = b[3] or .05 end
end
function A.drawScene()
    local sc = V.sc; if not sc then return end
    G.alpha = 1
    if not sc.shots then
        -- the screen goes dark first; the shots are laid out from the snapshot that came with the answer
        G.alpha = min(1, (now - sc.t0) / .45); G.rect(0, 0, W, H, "#000000"); G.alpha = 1
        if now - sc.t0 > .6 then sc.shots = sc.which == "guide" and A.guideShots() or (sc.which == "fin" and finShots() or mallowShots()); sc.i = 1; sc.at = now; logShot(sc) end
        return
    end
    local sh = sc.shots[sc.i]
    if sh and not sh.game and now - sc.at >= sh.d then sc.i = sc.i + 1; sc.at = now; sh = sc.shots[sc.i]; logShot(sc) end
    if not sh then G.rect(0, 0, W, H, "#000000"); A.endScene(); return end
    if sh.game then
        G.rect(0, 0, W, H, "#000000")
        -- (drawn only while no panel is up: the game is started once, and when it is over or was closed the next shot begins;
        -- its score picks a line of the shot after it)
        if sc.gameOn then sc.gameOn = nil; sc.i = sc.i + 1; sc.at = now; logShot(sc)
        else sc.gameOn = true; P.start({ sh.game }, function(score) sc.score = score end) end
        return
    end
    -- a new shot: its beats start over; what was in the sky stays only when the shot goes on from the last one
    if sc.on ~= sc.i then
        sc.on = sc.i; sc.bi = 0; sc.anim = {}; sc.say = nil; sc.emo = sc.emo or {}; sc.fw.i = 0; sc.fw.next = nil
        if sh.tr ~= "cont" then sc.fw.r, sc.fw.b = {}, {} end
    end
    local t = now - sc.at; local nx = sc.shots[sc.i + 1]
    local bh = 62 * ease(min(1, (now - sc.t0 - .6) / .8))
    local fx, fy = fire()
    local beats = sh.beats
    if beats then while sc.bi < #beats and t >= beats[sc.bi + 1][1] do sc.bi = sc.bi + 1; K.beat(sc, beats[sc.bi]) end end
    if sh.black then G.rect(0, 0, W, H, "#000000") end
    if sh.steam or sh.lead or sh.petals then A.guideFx(sh) end
    if sh.fw or sh.fwAuto or (sc.fw.b and #sc.fw.b > 0) or (sc.fw.r and #sc.fw.r > 0) then K.fireworks(sc, sh, t) end
    K.flash(sc, sh, fx, fy)
    if sc.flareAt and now - sc.flareAt < 1.4 then
        -- the fire catches
        local a = (now - sc.flareAt) / 1.4; local x, y = A.px(fx, fy, .8); local z = min(R3.zoom or 1, 2.6)
        G.alpha = (1 - a) * .75; G.shape("glow", x, y, (160 + 240 * a) * z, (160 + 240 * a) * z, "#ffb347"); G.alpha = 1
    end
    if sh.sparks then
        local sx, sy = A.px(fx, fy, 1); local zz = min(R3 and R3.zoom or 1, 2.4)
        for j = 1, 22 do
            local ph = (now * (.3 + (j % 5) * .05) + j * .137) % 1
            local r = (2 + j % 3) * zz
            G.alpha = (1 - ph) * .85
            G.shape("circle", sx + sin(j * 12.9 + now * (1 + j % 3)) * (8 + ph * 26) * zz, sy - ph * 150 * zz, r, r, j % 2 == 0 and "#ffb347" or GOLD)
        end
    end
    if sh.flies then
        for j = 1, 16 do
            local x = (j * 173 + sin(now * .4 + j) * 60) % W; local y = (j * 97 + cos(now * .3 + j * 2) * 40) % H
            G.alpha = .3 + .3 * sin(now * 2 + j); G.shape("circle", x, y, 5, 5, "#e8ff9a")
        end
    end
    G.alpha = 1
    for j = #sc.emo, 1, -1 do if not K.emote(sc.emo[j]) then table.remove(sc.emo, j) end end
    if sc.say and not ((sc.tkw or 0) > .4 and K.talkBox or K.bubble)(sc.say, bh) then sc.say = nil end
    -- the way in, and the way out to the next shot (or to the scene's end)
    local tr = sh.tr or "fade"; local dip, white = 0, 0
    if tr == "fade" then dip = 1 - t / .55 elseif tr == "whip" then dip = (1 - t / .2) * .9 elseif tr == "flash" then white = 1 - t / .7 end
    if not sh.credits then
        if not nx then dip = max(dip, (t - (sh.d - 1.3)) / 1.2)
        elseif nx.game or (nx.tr or "fade") == "fade" then dip = max(dip, (t - (sh.d - .5)) / .5)
        elseif nx.tr == "whip" then dip = max(dip, (t - (sh.d - .14)) / .14 * .9) end
    end
    if dip > 0 then G.alpha = min(1, dip); G.rect(0, 0, W, H, "#000000") end
    if white > 0 then G.alpha = white * white; G.rect(0, 0, W, H, "#fff6e0") end
    if tr == "whip" and t < .26 then
        for j = 1, 7 do local w = 300 + j * 60; G.alpha = (1 - t / .26) * .5; G.rect(((j * 331 + t * 5200) % (W + w)) - w, bh + j * (H - 2 * bh) / 8, w, 3, "#ffffff") end
    end
    G.alpha = 1; G.rect(0, 0, W, bh, "#000000"); G.rect(0, H - bh, W, bh, "#000000")
    -- what is written over the shot comes in after the cut (textAt) and goes before the next (or after textFor seconds)
    local t0 = sh.textAt or .7
    local ca = clamp((t - t0) / .7, 0, 1) * clamp((sh.d - t - .7) / .5, 0, 1)
    if sh.textFor then ca = ca * clamp((t0 + sh.textFor - t) / .6, 0, 1) end
    if sh.credits then
        K.credits(sc, t); if not V.sc then return end
    elseif ca > 0 then
        G.alpha = ca
        if sh.title then K.title(sh.title, bh + 84 - (1 - ca) * 12, t - t0) end
        if sh.row then K.row(sh, bh) elseif sh.top then G.outlined(sh.top, W / 2, bh + 62, 30, CREAM) end
        if sh.cap then G.pill(W / 2 - 360, H - bh - 92, 720, 56, "#0b1624b8"); G.outlined(sh.cap, W / 2, H - bh - 64, 26, CREAM) end
        if sh.plate then K.plate(sh.plate, bh, t) end
        if sh.review then
            local rv = S.ui and S.ui.review; local y0 = H - bh - 176
            G.rrs(W / 2 - 400, y0, 800, 146, "#0b1624cc", 22)
            G.outlined(rv and ("한줄평 · " .. rv.title) or "첫 이웃과 함께한 밤", W / 2, y0 + 40, 32, GOLD)
            G.text(rv and rv.line or (S.day .. "일차, 캠핑장에 첫 이웃이 생겼어요."), W / 2, y0 + 98, 19, CREAM, "center", 740, 60)
        end
        if sh.chapter then K.chapter(sh.chapter, ca) end
        if sh.journal then K.journal(sc, ca, t) end
    end
    G.alpha = min(1, bh / 62)
    G.pill(24, 12, 136, 38, "#ffffff26"); G.text("건너뛰기", 92, 31, 18, "#ffffffd0", "center")
    -- (how to go on is told only at the beginning)
    local ha = clamp(9 - (now - sc.t0), 0, 1)
    if ha > 0 then G.alpha = G.alpha * ha; G.text("화면을 누르면 다음 장면으로 넘어가요", 28, H - bh / 2, 15, "#ffffff80", "left") end
    G.alpha = 1
end
function A.party(id)
    A.send("Party", { zone = id }, function(r)
        A.again(r)
        if r and r.ok then if r.finale then A.startScene("fin") elseif r.ending then A.startScene("mallow") end end
    end)
end
end
function A.claim()
    A.send("Claim", {}, function(r)
        if not r.ok then return end
        A.closeSheet(); A.sayResult(r)
        if r.ending then A.startCutscene("A") end
    end)
end
function A.starSheet()
    local g = A.goal(); local items = {}
    -- 2026-12-14 (user: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다"): the wide camp has no star rank.
    -- The chip's window shows the rating and what the next neighbour opens (S.star is the stage the rules keep:
    -- 1 + neighbours, 5 at most); the conditions and the "take the star" button are the old one-screen camp's only.
    if S.ui then
        local homes = 0; for _ in pairs(S.nb or {}) do homes = homes + 1 end
        local nx = {}
        for _, id in ipairs(C.recipeOrder) do if C.recipes[id].star == S.star + 1 then nx[#nx + 1] = "새 요리 " .. C.recipes[id].name end end
        if S.star + 1 < C.tableMax then nx[#nx + 1] = "테이블 한도 +1" end
        items[1] = { row = "지금까지의 최고 평점 " .. (S.repBest or 0), small = "건물·꾸미기·행상 품목·이웃의 구역이 평점에 따라 열려요" }
        items[2] = { row = "이웃 " .. homes .. " / 8", small = #nx > 0 and ("이웃이 한 명 더 오면 · " .. table.concat(nx, " · ")) or "새 요리와 테이블 한도가 모두 열렸어요" }
    elseif not g then items[1] = { p = "모든 이웃이 모인 캠핑장이에요. 남은 건설과 영업을 자유롭게 이어 가세요." }
    else
        local a, b, c = S.rep >= g.rep, (S.served[g.dish] or 0) >= (g.serve or 1), S.best >= g.shift
        if g.q then b = ((S.topq and S.topq[g.dish]) or 0) >= g.q end
        items[1] = { row = "평점 " .. S.rep .. " / " .. g.rep, check = a }
        items[2] = { row = g.q and (C.recipes[g.dish].name .. " · 품질 " .. g.q .. " 이상으로 한 번 서빙") or (C.recipes[g.dish].name .. " 서빙 " .. (S.served[g.dish] or 0) .. " / " .. g.serve), check = b }
        items[3] = { row = "하루 매출 " .. S.best .. " / " .. g.shift .. " G", check = c }
        items[4] = { btn = "★" .. g.star .. " 받기", fn = A.claim, enabled = a and b and c and not S.open and A.pass("star") }
        if S.open then items[5] = { p = "평점은 영업을 마감한 뒤에 올릴 수 있어요." } end
    end
    if A.feat("Ranking") then items[#items + 1] = { btn = "하루 매출 랭킹", fn = function() A.openRank("star") end, enabled = true } end
    items[#items + 1] = { btn = "닫기", fn = A.closeSheet, ghost = true }
    A.openSheet(S.ui and ("캠핑장 평점 " .. S.rep) or ("캠핑장 평판 ★" .. S.star), items, A.starSheet)
end
-- ---- the sales ranking (2026-12-02, prototype rankSheet): the best single day's sales of every camp's owner, from the
-- platform's LeaderboardService (the server sends the scores, FMServer submitRank). GetInfo first (it clears the
-- service's own copy of my rank), GetData in a later frame: the service refuses a request inside another's callback.
-- V.rk = { state = "info" | "wait" | "busy" | "ok" | "err", at, rows, me }; only the latest request's answer counts ----
A.RANK_WAIT = 10
function A.rankAsk()
    local old = V.rk
    if old and (old.state == "info" or old.state == "wait" or old.state == "busy") then return end
    local q = { state = "info", at = now, rows = old and old.rows, me = old and old.me }
    V.rk = q; V.rkAt = nil
    local ok, why = pcall(function()
        this.serviceApi.leaderboardService:GetInfo(function(code, message)
            if V.rk ~= q or q.state ~= "info" then return end
            if code == 1 then q.state = "wait" else A.rankEnd(q, "err", "info " .. tostring(code) .. " " .. tostring(message)) end
        end)
    end)
    if not ok then A.rankEnd(q, "err", why) end
end
function A.rankEnd(q, state, why)
    q.state = state
    if why then this.scriptObject:Log("[FM] RANK " .. tostring(why)) end
    q.fresh = true   -- the open window is written again in the next frame (A.rankTick)
end
function A.rankTick()
    if V.rkAt and now >= V.rkAt then V.rkAt = nil; A.rankAsk() end
    local q = V.rk; if not q then return end
    if q.state == "wait" then
        q.state = "busy"
        local ok, why = pcall(function()
            this.serviceApi.leaderboardService:GetData(0, 1, 5, function(code, message, data)
                if V.rk ~= q or q.state ~= "busy" then return end
                if code ~= 1 or data == nil then A.rankEnd(q, "err", "data " .. tostring(code) .. " " .. tostring(message)); return end
                local function row(r) return { rank = tonumber(r.rank) or 0, name = tostring(r.name or ""), v = floor((r.scores and tonumber(r.scores[1])) or 0) } end
                local okR, whyR = pcall(function()
                    local rows = {}
                    for i, r in ipairs(data.list or {}) do if i <= 5 then rows[i] = row(r) end end
                    q.rows = rows; q.me = data.userData and row(data.userData) or nil
                end)
                A.rankEnd(q, okR and "ok" or "err", not okR and whyR or nil)
            end)
        end)
        if not ok then A.rankEnd(q, "err", why) end
    elseif (q.state == "info" or q.state == "busy") and now - q.at > A.RANK_WAIT then A.rankEnd(q, "err", "no answer") end
    if q.fresh then
        q.fresh = nil
        if V.sheet and V.sheet.rank then A.rankSheet(V.sheet.rank)
        elseif V.sheet and V.sheet.settle and S.settle then A.settleSheet() end
    end
end
-- ---- the gem shop (2026-12-02): ZammySmith In-Game Products. V.shop[key] = { pid, kind, name, own } from the server
-- (FMServer shop.field); prices and whether a product is sold come from the platform (GetProducts). Buying opens the
-- platform's own confirmation window; a cancel or too few gems gives no answer, so nothing here waits for one. A thing
-- is the player's only when the server says so. ----
A.SHOP_ORDER = { "hat_butterfly", "hat_flower", "hat_mushroom", "camp_cherry", "camp_bush", "camp_rocks" }
A.SHOP_NOTE = { hat_butterfly = "고양이 머리에 앉는 나비", hat_flower = "고양이 머리에 얹는 꽃", hat_mushroom = "고양이 머리에 얹는 버섯",
    camp_cherry = "캠핑장에 심는 분홍 나무", camp_bush = "길가에 놓는 꽃덤불", camp_rocks = "어디에나 놓는 바위" }
function A.owns(key) local o = V.shop and V.shop[key]; return o ~= nil and o.own == true end
function A.gemLoad()
    local q = { at = now, state = "wait" }; V.shopQ = q
    local ok, why = pcall(function()
        this.serviceApi.inGameProductsService:GetProducts(function(code, message, products)
            if V.shopQ ~= q then return end
            q.fresh = true
            if code ~= 1 or products == nil then q.state = "err"; this.scriptObject:Log("[FM] SHOP products " .. tostring(code) .. " " .. tostring(message)); return end
            local okR, whyR = pcall(function()
                local list = {}
                for _, o in ipairs(products) do if o.IsActive and not o.IsDeleted then list[tostring(o.ProductId)] = { price = tostring(o.Price) } end end
                q.list = list
            end)
            q.state = okR and "ok" or "err"
            if not okR then this.scriptObject:Log("[FM] SHOP products " .. tostring(whyR)) end
        end)
    end)
    if not ok then q.state = "err"; this.scriptObject:Log("[FM] SHOP products " .. tostring(why)) end
end
function A.gemTick()
    local q = V.shopQ
    if q and q.state == "wait" and now - q.at > A.RANK_WAIT then q.state = "err"; q.fresh = true end
    if V.shopBuyAt and now > V.shopBuyAt then V.shopBuyAt = nil; if q then q.fresh = true end end
    if q and q.fresh then q.fresh = nil; if V.sheet and V.sheet.shop then A.gemSheet() end end
end
-- The player's gems (2026-12-02 user): the platform gives no number to read, so its own currency display (top right
-- corner, LoadShop / CloseShop) stands there while the gem shop is open. A buy loads it anew (the platform may answer with
-- an amount up to about a minute old). CloseShop does not stop a load that is under way, so it is asked for again for a
-- while after the shop has closed; a load that failed or never answered is tried again, three times at most.
function A.purse()
    if not A.enabled() then return end
    local want, u = V.shopMenu == true, V.purse or {}
    V.purse = u
    local svc = this.serviceApi.inGameProductsService
    if svc == nil then return end
    if not want then
        if u.open then u.open = nil; u.shutTill = now + 10; u.shutAt = 0 end
        if u.shutTill and now >= u.shutAt then
            u.shutAt = now + 1; if now > u.shutTill then u.shutTill = nil end
            svc:CloseShop()
        end
        return
    end
    if not u.open then u.open = true; u.shutTill = nil; u.tries = 0; u.state = nil; u.at = 0 end
    if u.again and now >= u.again then u.again = nil; svc:CloseShop(); u.tries = 0; u.state = nil; u.at = now + .3 end
    if u.state == "wait" and now > u.at + 8 then u.state = nil end
    if u.state == nil and u.tries < 3 and now >= u.at then
        u.state = "wait"; u.at = now; u.tries = u.tries + 1
        local n = (u.n or 0) + 1; u.n = n
        svc:LoadShop(function(code, message)
            this.scriptObject:Log("[FM] SHOP purse code=" .. tostring(code) .. " " .. tostring(message))
            if u.n ~= n then return end
            if code == 1 then u.state = "ok" else u.state = nil; u.at = now + 3 end
        end)
    end
end
function A.gemBuy(key, pid)
    V.shopBuyAt = now + 3; V.shopSay = nil
    local ok, why = pcall(function()
        this.serviceApi.inGameProductsService:PurchaseProduct(pid, function(code, message)
            this.scriptObject:Log("[FM] SHOP buy " .. key .. " code=" .. tostring(code) .. " " .. tostring(message))
            if code == 1 then
                V.shopSay = "구매했어요. 잠시 뒤 '가지고 있어요'로 바뀌어요."
                if V.purse then V.purse.again = now + 1 end
                if this.Server then pcall(function() this.scriptObject:CallServer(this.Server, "ShopCheck") end) end
            else V.shopSay = "구매하지 못했어요. 잠시 뒤 다시 해 주세요." end
            if V.shopQ then V.shopQ.fresh = true end
        end)
    end)
    if not ok then V.shopSay = "지금은 살 수 없어요."; this.scriptObject:Log("[FM] SHOP buy " .. tostring(why)) end
    A.gemSheet()
end
function A.gemSheet()
    local q = V.shopQ or { state = "wait" }
    V.shopTab = V.shopTab or "cat"
    local function tab(k, label) return { label, function() V.shopTab = k; A.gemSheet() end, true, V.shopTab == k and "ember" or "ghost" } end
    local items = { { row = "종류", btns = { tab("cat", "고양이 옷"), tab("camp", "캠핑장 장식") } } }
    for _, key in ipairs(A.SHOP_ORDER) do
        local o = V.shop and V.shop[key]
        if o and o.kind == V.shopTab then
            local sold = q.list and o.pid and o.pid ~= "" and q.list[o.pid] or nil
            local row = { row = o.name, small = A.SHOP_NOTE[key] or "" }
            if o.own then row.right = "가지고 있어요"
            elseif sold then row.btns = { { "보석 " .. sold.price, function() A.gemBuy(key, o.pid) end, V.shopBuyAt == nil } }
            elseif q.state == "wait" and o.pid ~= "" then row.right = "불러오는 중…"
            else row.right = "준비 중이에요" end
            items[#items + 1] = row
        end
    end
    if V.shopSay then items[#items + 1] = { p = V.shopSay } end
    if q.state == "err" then items[#items + 1] = { p = "지금은 상점을 불러올 수 없어요. 나중에 다시 열어 주세요." } end
    items[#items + 1] = { btn = "닫기", ghost = true, fn = function() V.shopMenu = nil; V.shopSay = nil; A.closeSheet() end }
    A.openSheet("보석 상점", items); V.sheet.shop = true
end
function A.openShop() V.shopMenu = true; V.shopSay = nil; A.gemLoad(); A.gemSheet() end
-- ---- attendance (2026-12-24): V.att = { state, n (presents taken), can } from the server (FMServer rec.attend), the
-- presents themselves in FMRules C.attend ----
-- 2026-12-24 later (user: "출석 보상에서 동물의숲처럼 누군가의 편지와 함께 보상을 받는 방식으로 수정 (ux 표현 고민 먼저)"): the present comes in a
-- letter. A sealed envelope waits in the window (V.letter nil); tapped, it opens (V.letter.at) and the letter rises out of it
-- written word by word, with the sender's face, the present lies wrapped at its foot, and one button takes it. Seven paw
-- stamps under it say how far the week is; the seventh is the big one. The senders take turns: C.attend goes by sevens, the
-- letters by fourteens, so the second week reads differently.
-- 2026-12-25 (user: "편지에서 출석으로 바꿔줘"): everything the player reads says 출석 now (menu, notice, titles, buttons), its picture is
-- a calendar with a paw stamp (u_att) in place of the envelope; the sender's few lines stay as the note on the present.
function A.cut(s, n)   -- the first n letters of s
    local i, c = 1, 0
    while i <= #s and c < n do local b = s:byte(i); i = i + (b >= 240 and 4 or (b >= 224 and 3 or (b >= 192 and 2 or 1))); c = c + 1 end
    return s:sub(1, i - 1)
end
A.LETTERS = {
    { "penguin", "지난밤 손님 펭귄", "사장님, 어제 먹은 조개구이가", "자꾸 생각나서 또 들렀어요.", "작은 정성이에요. 또 갈게요!" },
    { "otter", "샘지기 수달", "강가를 청소하다 좋은 나무와", "돌을 주웠어요. 캠핑장에 딱", "어울릴 것 같아서 보내요." },
    { "rabbit", "밭지기 토끼", "오늘은 당근 꿈을 꿨어요.", "이런 날엔 좋은 일이 생긴대요.", "행운을 나눠 드릴게요!" },
    { "fox", "약초 캐는 여우", "새벽 이슬 맺힌 허브가 제일", "향긋해요. 바구니를 채웠으니", "맛있는 국물을 부탁해요." },
    { "owl", "밤의 부엉이", "어젯밤 하늘에서 별똥별을", "세 개나 봤어요. 하나는", "사장님 몫으로 빌었답니다." },
    { "squirrel", "길잡이 다람쥐", "볼주머니에 숨겨 둔 비상식량을", "나눌게요. 어디 숨겼는지", "잊기 전에 얼른 보내요!" },
    { "bear", "나무꾼 곰", "일주일 동안 수고 많았어요.", "모닥불 앞에서 쉬는 날도", "있어야 해요. 푹 쉬어요." },
    { "raccoon", "행상 너구리", "단골에게만 드리는 덤이에요.", "다른 손님에게는 비밀!", "다음 장날에 또 만나요." },
    { "penguin", "단체 손님 펭귄들", "우리 여덟 명이 다 앉을 수 있는", "식당은 여기뿐이에요.", "돈을 모아 선물을 샀어요!" },
    { "otter", "샘지기 수달", "물이 맑아서 물고기가 많아요.", "작살 솜씨도 늘었겠죠?", "다음엔 같이 낚시해요." },
    { "rabbit", "밭지기 토끼", "비 온 다음 날은 흙냄새가", "참 좋아요. 창문을 열고", "크게 숨을 쉬어 봐요." },
    { "owl", "밤의 부엉이", "늦게까지 켜진 식당 불빛이", "숲에서 가장 따뜻해 보여요.", "그래도 잠은 꼭 자기로 해요." },
    { "fox", "약초 캐는 여우", "버섯을 따다 길을 잃었는데", "음식 냄새를 따라왔더니", "캠핑장이지 뭐예요. 고마워요!" },
    { "squirrel", "길잡이 다람쥐", "이 주나 빠짐없이 만났네요!", "우리 이제 진짜 친구 맞죠?", "도토리 약속, 꾹!" } }
-- 2026-12-24 later (user: "출석 이벤트 편지와 인게임 보상과 함께 ... 캠프 파이어를 꾸밀만한 것에 오너먼트로 · 매일 출석해서 채우고싶은 마음 · 어드벤트캘린더", then "너무
-- 크리스마스같아 캠핑장이랑 어울려야돼"): every letter also brings a camping charm for the garland at the camp's entrance. The window opens on
-- the garland (A.ornBoard): three ropes of eight, a wooden tag with its number where nothing hangs yet, a pouch at the end of a
-- rope, today's place glowing with the envelope on it. The envelope leads to the letter, the letter's last button hangs the
-- charm up. The same garland stands in the camp (A.garland: S.orn, the owner's). FMRules C.orn has the order and the gifts.
A.ORN = { "모닥불", "코코아 머그", "초록 배낭", "나침반", "빨간 카누", "우쿨렐레", "파란 주전자", "조개껍데기", "목도리 도토리", "아기 당근", "마시멜로 꼬치", "놋쇠 등불", "주황 텐트", "물고기 쿠키", "발바닥 쿠키", "버섯집",
    "해바라기", "달님 고양이", "조개 든 수달", "목도리 토끼", "꿀단지 곰", "다람쥐", "등불 부엉이", "웃는 별" }
for i = 1, 24 do local row = floor((i - 1) / 8); R[string.format("orn_%02d", i)] = { 11, ((i - 1) % 8) / 8, 1 - (row + 1) / 8, .125, .125, 1 } end
function A.attCan() return V.att ~= nil and V.att.can == true and V.att.state == "ok" end
-- how many charms hang on the player's garland now (0 to 24), and the charm of a place (1 to 24, nil: not known yet)
function A.ornCount() local n = V.att and V.att.n or 0; return n > 0 and (n - 1) % 24 + 1 or 0 end
function A.ornId(l, i) return l and tonumber(tostring(l):sub(i * 2 - 1, i * 2)) or nil end
-- the garland in the camp (HF3D_garland and its charms; make_props.ps1 has the same numbers)
A.GAR = { w = 2.5 - .12, ropes = { 3.05, 2.2, 1.35 }, sag = .16, z = .15 }
function A.garland(add, q)
    local g, s = A.GAR, q.s or .78
    add("garland", "garland", q.x, q.y, 0, 0, s)
    if (R3 and R3.lamp or 0) > .25 then add("garlandl", "garlandlights", q.x, q.y, 0, 0, s); add("garlandg", "garlandglow", q.x, q.y, 0, 0, s) end
    local o = S.orn; if not o or not o.l then return end
    for i = 1, min(24, o.n or 0) do
        local id = A.ornId(o.l, i); local t = 2 * (((i - 1) % 8) + .5) / 8 - 1; local y = g.ropes[floor((i - 1) / 8) + 1] - g.sag * (1 - t * t)
        if id then
            local c = add("orn" .. i, string.format("orn_%02d", id), q.x + t * g.w * s / 32, q.y + g.z * s / 23.5, y * s, 0, s * 1.22)
            c.tilt = sin(now * 1.3 + i * 1.9) * 4
        end
    end
end
function A.attSheet()
    local a = V.att or { state = "loading" }
    if V.letter and V.letter.got == nil and not A.attCan() then V.letter = nil end
    local L = V.letter; local items = { { h = L and 372 or 440, draw = L and A.attDraw or A.ornBoard } }
    if a.state == "err" then items[#items + 1] = { p = "출석 기록을 확인할 수 없어요. 눌러서 다시 확인해 주세요." } end
    local function open() V.letter = { at = now, n = (V.att.n or 0) + 1 }; A.sfx("whoosh", 1.3, .5); A.tone(660, .12, "triangle"); A.attSheet() end
    local function take()
        V.attWait = true; V.attSay = nil
        A.send("Attend", {}, function(r)
            V.attWait = nil; V.attSay = r and r.say or "답이 없어요. 잠시 뒤 다시 눌러 주세요."
            if r and r.ok then if V.letter then V.letter.got = now end; A.tone(784, .15, "triangle"); A.sfx("clink", 1.2, .8) end
            if V.sheet and V.sheet.att then A.attSheet() elseif r and r.say then A.say(r.say) end
        end)
        A.attSheet()
    end
    if A.attCan() and not L then items[#items + 1] = { btn = "출석하기", fn = open }
    elseif L and L.got then items[#items + 1] = { btn = "가랜드에 걸기", fn = function() V.letter = nil; V.ornAt = now + .15; V.ornNew = A.ornCount(); A.sfx("whoosh", 1.2, .5); A.attSheet() end }
    elseif A.attCan() or a.state == "err" then items[#items + 1] = { btn = V.attWait and "받는 중…" or "선물 받기", enabled = not V.attWait, fn = take } end
    items[#items + 1] = { btn = "닫기", ghost = true, fn = function() V.attSay = nil; V.letter = nil; V.ornTip = nil; A.closeSheet() end }
    A.openSheet(L and "오늘의 출석" or "출석 가랜드", items); V.sheet.att = true; V.sheet.wide = not L
end
-- the garland in the window
function A.ornBoard(x, y, w, h, f)
    local a = V.att or {}; local got, l = A.ornCount(), a.l; local cx = x + w / 2
    local can = A.attCan(); local full = got == 24
    -- (the 24th hung and a new day come: the full garland is shown until its next letter is opened)
    local today = can and not full and got + 1 or nil
    G.rrs(x, y, w, h, "#e9f0d8", 18); G.rrs(x + 5, y + 5, w - 10, h - 10, "#f8f4e2", 14)
    local by = y + 52 * f; local bh = h - 60 * f
    G.ell(cx, y + h - 14 * f, w * .46, 12 * f, "#cfe0b0")
    -- the count at the left, what the next full rope brings at the right
    G.pill(x + 16, y + 12, 176, 34, "#5fae3f"); G.text("모은 장식 " .. got .. " / 24", x + 104, y + 29, 17, "#ffffff", "center", 170)
    local nextRope = full and 0 or (floor(got / 8) + 1) * 8
    local line = full and (can and "가랜드를 다 채웠어요 · 오늘 출석하면 새 가랜드가 시작돼요" or "가랜드를 다 채웠어요! 내일부터 새 가랜드예요")
        or ("한 줄 완성까지 " .. (nextRope - got) .. "개 · " .. (nextRope == 8 and "리본 머리핀과 선물 꾸러미" or (nextRope == 16 and "큰 선물 꾸러미" or "별 머리핀과 가장 큰 꾸러미")))
    G.text(line, x + w - 18, y + 29, 15.5, "#7a5a34", "right", w - 220)
    -- posts and the log across the top
    local px = x + 62
    G.rrs(px - 40, by + 10 * f, w - 44, 20 * f, "#7a4a22", 10); G.rrs(px - 38, by + 11 * f, w - 48, 11 * f, "#a8703a", 6)
    -- (2026-12-25, user: "가랜드 뒤 배경이 뚫려있어서 오너먼트가 2d인게 어색해": a wall of planks behind the ropes, here as in the camp)
    local wy, wh = by + 26 * f, (bh - 40 * f) / 7
    for i = 0, 6 do
        local ty = wy + i * wh; G.rect(px, ty, w - 124, wh, ({ "#b9814c", "#c08a55", "#b57c48", "#bd8650" })[i % 4 + 1])
        G.rect(px, ty, w - 124, 2.5, "#d3a270"); G.rect(px, ty + wh - 3, w - 124, 3, "#8a5a34")
        local jx = px + (w - 124) * (.24 + .53 * ((i * 5) % 7) / 6); G.rect(jx, ty + 2, 3, wh - 4, "#8a5a34")
        for _, nx in ipairs({ jx - 10, jx + 13 }) do G.circ(nx, ty + wh * .3, 2.4, "#6b4424"); G.circ(nx, ty + wh * .7, 2.4, "#6b4424") end
    end
    G.rect(px, wy, w - 124, 12 * f, "#3a21104d")
    G.spr("orn_post", px, by + bh / 2 + 4, bh, false, 0, 1, nil, .72); G.spr("orn_post", x + w - 62, by + bh / 2 + 4, bh, true, 0, 1, nil, .72)
    local x0, x1 = px + 44, x + w - 62 - 44; local step = (x1 - x0) / 8
    for r = 0, 2 do
        local ry = by + (46 + r * 112) * f
        local function at(t) return x0 + (x1 - x0) * t, ry + 20 * f * (1 - (2 * t - 1) ^ 2) end
        for i = 0, 15 do local ax, ay = at(i / 16); local bx, b2 = at((i + 1) / 16); G.line(ax, ay + 2, bx, b2 + 2, "#6b4424", 6); G.line(ax, ay, bx, b2, "#c99a5b", 3) end
        for i = 0, 8 do
            local lx, ly = at(clamp(i / 8, .015, .985)); local on = r * 8 + i <= got; local k = .6 + .4 * sin(now * 2.2 + i * 1.7 + r)
            if on then G.shape("glow", lx, ly + 8, 46, 46, "#ffd76a", 0); end
            G.circ(lx, ly + 8, 6, "#8a6a2a"); G.circ(lx, ly + 8, 4.6, on and (k > .75 and "#fff3b8" or "#ffd76a") or "#d8cfae")
        end
        for c = 1, 8 do
            local i = r * 8 + c; local sx, sy = at((c - .5) / 8); local sw = sin(now * 1.4 + i * 1.3)
            local id = A.ornId(l, i); local s = 82 * f
            if i <= got and id then
                local t = (V.ornNew == i and V.ornAt) and now - V.ornAt or 9
                if t < 0 then -- not hung yet
                elseif t < 1.4 then
                    -- the new one drops onto the rope: large and turning, then a bounce and stars
                    local k = clamp(t / .38, 0, 1); local bounce = k >= 1 and abs(sin((t - .38) * 9)) * math.exp(-(t - .38) * 4) * 12 or 0
                    if not V.ornHit and k >= 1 then V.ornHit = true; A.sfx("clink", 1.1, .9); A.tone(988, .16, "triangle") end
                    G.spr(string.format("orn_%02d", id), sx, sy + s * .46 - (1 - k) ^ 2 * 170 * f - bounce, s * (1 + (1 - k) * 1.3), false, (1 - k) * -40)
                    if k >= 1 then local e = (t - .38) / 1; for j = 1, 10 do local an = j / 10 * 2 * pi; G.shape("star", sx + cos(an) * (20 + 70 * e), sy + s * .46 + sin(an) * (20 + 70 * e), 16 * (1 - e), 16 * (1 - e), j % 2 == 0 and "#ffc93c" or "#ff9d7a", e * 200) end end
                else
                    if id > 17 then G.shape("glow", sx, sy + s * .5, s * 1.25, s * 1.25, "#ffd76a", 0) end
                    G.spr(string.format("orn_%02d", id), sx + sw * 1.5, sy + s * .46, s, false, sw * 3.5)
                end
                V.buttons[#V.buttons + 1] = { x = sx - step / 2, y = sy, w = step, h = s, fn = function() V.ornTip = i; A.tone(700 + id * 12, .08, "triangle") end, on = true, layer = 1 }
            else
                local gift = i % 8 == 0; local rare = false; for _, d in ipairs(C.orn and C.orn.rare or {}) do rare = rare or d == i end
                if i == today then
                    local k = .5 + .5 * sin(now * 3.4); G.shape("glow", sx, sy + s * .5, s * (1.6 + .3 * k), s * (1.6 + .3 * k), "#ffb84a", 0)
                end
                if gift then G.spr("orn_bag", sx, sy + s * .46, s * .8, false, sw * 2) else G.spr("orn_tag", sx, sy + s * .42, s * .84, false, sw * 2) end
                local ty = sy + s * (gift and .56 or .5)
                if i == today then
                    G.spr("u_att", sx, ty - 2 + sin(now * 3.4) * 3, 54 * f, false, sin(now * 2.2) * 5)
                    V.buttons[#V.buttons + 1] = { x = sx - step / 2, y = sy, w = step, h = s, fn = function() for _, it in ipairs(V.sheet and V.sheet.items or {}) do if it.btn == "출석하기" then it.fn(); return end end end, on = true, layer = 1 }
                else
                    G.text(tostring(i), sx, ty, 21 * f, (rare or gift) and "#c0561c" or "#7a4a22", "center", step)
                    if rare and not gift then G.shape("star", sx + s * .27, sy + s * .74, 20 * f, 20 * f, "#ffc93c", -10 + sw * 6) end
                end
            end
        end
    end
    if V.ornNew and V.ornAt and now - V.ornAt > 1.5 then V.ornNew = nil; V.ornAt = nil; V.ornHit = nil end
    -- the words at the foot: a tapped charm's name, what came today, or whose letter waits
    local tip = V.ornTip and V.ornTip <= got and A.ornId(l, V.ornTip)
    local msg = tip and (V.ornTip .. "번째 장식 · " .. (A.ORN[tip] or "") .. (tip > 17 and " (귀한 장식)" or "")) or V.attSay
        or (can and A.LETTERS[(a.n or 0) % #A.LETTERS + 1][2] .. "의 출석 선물이 와 있어요") or (a.state == "ok" and "오늘 출석은 마쳤어요 · 입구의 가랜드를 누르면 장식을 구경할 수 있어요") or (a.state == "err" and "출석 기록을 불러올 수 없어요" or "출석 기록을 살펴보는 중…")
    local tw = min(w - 230, ulen(msg) * 16.5 + 40); G.pill(cx - tw / 2, y + h - 36 * f, tw, 30 * f, "#5a3a22"); G.text(msg, cx, y + h - 21 * f, 16.5 * max(.85, f), "#ffe9c4", "center", tw - 16)
end
-- ---- the garland in the camp, tapped (2026-12-25, user: "가랜드를 상호작용하게 되면 지금까지 모은 장식들을 구경할 수 있는 ui가 떴으면 좋겠어"): the cat walks
-- up to it and a showcase opens (A.ornView): the 24 charms in their own order, those not met yet as dark shapes, the picked
-- one large on the left with its name, a line about it and the day it was hung. The charms are the camp owner's (S.orn).
A.ORNSAY = { "타닥타닥, 캠핑장의 밤은 여기서 시작돼요.", "마시멜로를 띄우면 더 달콤해요.", "작아 보여도 주머니가 열두 개예요.", "길을 잃어도 식당은 찾아와요.", "호수 한 바퀴쯤은 거뜬해요.", "줄이 세 개뿐이지만 신나요.",
    "물이 끓으면 새소리가 나요.", "귀에 대면 파도 소리가 들려요.", "겨울잠도 멋지게 자고 싶대요.", "밭에서 제일 먼저 뽑힌 아기예요.", "겉은 바삭, 속은 말랑해요.", "밤길을 노랗게 밝혀 줘요.",
    "비가 와도 안은 보송보송해요.", "비린내 대신 딸기 향이 나요.", "누구 발바닥일까요?", "버섯 요정이 살지도 몰라요.", "온종일 해님만 바라봐요.", "달에서 낮잠 자는 고양이예요.",
    "제일 아끼는 조개를 들고 있어요.", "토끼가 직접 뜬 목도리래요.", "한 숟갈만, 정말 한 숟갈만요.", "도토리는 절대 안 줘요.", "밤마다 등불을 들고 산책해요.", "소원을 들으면 눈을 찡긋해요." }
-- what the camp's garland has given so far: place by charm (0: hung on an earlier garland), how many, whether it is the player's own
function A.ornHave()
    local o = S.orn or { n = A.ornCount(), l = V.att and V.att.l }
    local have, n = {}, 0
    if (o.c or 0) > 0 then for i = 1, 24 do have[i] = 0 end; n = 24 end
    for i = 1, min(24, o.n or 0) do local id = A.ornId(o.l, i); if id then if not have[id] then n = n + 1 end; have[id] = i end end
    return have, n, not (V.gm == "multi" and V.att and V.att.l and o.l and o.l ~= V.att.l)
end
-- is the point on the garland (its wall as it stands on the screen, or near its middle when it is seen from the side)
function A.garTap(x, y)
    local q = A.garAt(); if not q or A.guideOn() then return false end
    local w, h = 2.6 * q.s / 32, 3.3 * q.s
    local p = {}; for i, c in ipairs({ { -w, 0 }, { w, 0 }, { w, h }, { -w, h } }) do local a, b = A.px(q.x + c[1], q.y, c[2]); p[i] = { a, b } end
    local pos, neg = false, false
    for i = 1, 4 do
        local a, b = p[i], p[i % 4 + 1]; local k = (b[1] - a[1]) * (y - a[2]) - (b[2] - a[2]) * (x - a[1])
        if k > 0 then pos = true elseif k < 0 then neg = true end
    end
    if pos ~= neg then return true end
    local ax, ay = A.px(q.x, q.y, 0); local bx, by = A.px(q.x, q.y, h); local dx, dy = bx - ax, by - ay
    local t = clamp(((x - ax) * dx + (y - ay) * dy) / max(1, dx * dx + dy * dy), 0, 1)
    return hypot(x - ax - dx * t, y - ay - dy * t) < 34
end
function A.garVisit()
    if V.lock or A.onErrand() then return end
    local q = A.garAt(); A.walkTo(q.x - .02, q.y + .055, A.ornSheet)
end
function A.ornSheet()
    if V.panel or V.sheet or V.place then return end
    local _, _, mine = A.ornHave(); local o = S.orn
    V.ornPick = o and (o.n or 0) > 0 and A.ornId(o.l, o.n) or 1; V.ornPickAt = now
    local items = { { h = 440, draw = A.ornView } }
    if mine and A.attCan() then items[2] = { btn = "출석하고 장식 받기", fn = function() V.letter = nil; A.attSheet() end } end
    items[#items + 1] = { btn = "닫기", ghost = true, fn = A.closeSheet }
    A.openSheet(mine and "모은 장식 구경" or "친구가 모은 장식", items); V.sheet.orn = true
    A.sfx("pluck", 1.2, .5)
end
function A.ornView(x, y, w, h, f)
    local have, n = A.ornHave(); local id = V.ornPick or 1; local at = have[id]
    G.rrs(x, y, w, h, "#e9f0d8", 18); G.rrs(x + 5, y + 5, w - 10, h - 10, "#f8f4e2", 14)
    -- the picked one, on a wall of planks like the garland's own
    local lx, ly, lw, lh = x + 16, y + 16, 280, h - 32
    G.rrs(lx, ly, lw, lh, "#7a4a22", 14)
    local ph = (lh - 12) / 6
    for i = 0, 5 do
        local ty = ly + 6 + i * ph; G.rect(lx + 6, ty, lw - 12, ph, ({ "#b9814c", "#c08a55", "#b57c48", "#bd8650" })[i % 4 + 1])
        G.rect(lx + 6, ty, lw - 12, 2.5, "#d3a270"); G.rect(lx + 6, ty + ph - 3, lw - 12, 3, "#8a5a34")
    end
    local cx, cy = lx + lw / 2, ly + lh * .36; local t = now - (V.ornPickAt or 0)
    local sw = sin(now * 1.5) * 4 + (t < 1.6 and sin(t * 11) * 13 * (1 - t / 1.6) or 0); local s = 172 * f * (1 + (t < .3 and sin(t / .3 * pi) * .1 or 0))
    if at and id > 17 then G.shape("glow", cx, cy, 330 * f, 330 * f, "#ffe08acc", 0) end
    G.shape("glow", cx, cy, 250 * f, 250 * f, "#fff3d070", 0)
    G.line(cx, ly + 6, cx, cy - s * .44, "#6b4424", 6); G.line(cx, ly + 6, cx, cy - s * .44, "#c99a5b", 3); G.circ(cx, ly + 12, 7, "#6b4424"); G.circ(cx, ly + 12, 4.5, "#d8cfae")
    local spr = string.format("orn_%02d", id)
    if at then
        G.spr(spr, cx + 3, cy + 6, s, false, sw, .28, "#2a1608"); G.spr(spr, cx, cy, s, false, sw)
        if id > 17 then for j = 0, 3 do local a = now * .7 + j * 1.57; local k = .5 + .5 * sin(now * 3 + j * 2); G.shape("star", cx + cos(a) * 104 * f, cy + sin(a) * 84 * f, 10 + 10 * k, 10 + 10 * k, "#fff3b8", a * 40) end end
    else G.spr(spr, cx, cy, s, false, sw * .4, .62, "#2a1608"); G.text("?", cx, cy, 64 * f, "#ffe9c4", "center") end
    -- its name, its line, the day
    local by = ly + lh - 142 * f; G.rrs(lx + 14, by, lw - 28, 128 * f, "#fffdf4", 12)
    G.text(at and A.ORN[id] or "아직 못 만난 장식", cx, by + 27 * f, 22 * max(.85, f), "#5a3a22", "center", lw - 44)
    G.text(at and A.ORNSAY[id] or "출석하면 만날 수 있어요.", cx, by + 60 * f, 15.5 * max(.85, f), "#7a5a34", "center", lw - 44)
    local tag = id > 17 and "귀한 장식" or nil; local day = at and (at > 0 and (at .. "번째 날에 걸었어요") or "지난 가랜드에 걸었어요") or nil
    local line = tag and day and (tag .. " · " .. day) or day or tag
    if line then G.pill(lx + 28, by + 84 * f, lw - 56, 30 * f, id > 17 and "#ffe08a" or "#e4efd2"); G.text(line, cx, by + 99 * f, 14.5 * max(.85, f), "#5a3a22", "center", lw - 68) end
    -- all of them
    local gx, gw = lx + lw + 16, w - lw - 48
    G.pill(gx, y + 16, 176, 34, "#5fae3f"); G.text("모은 장식 " .. n .. " / 24", gx + 88, y + 33, 17, "#ffffff", "center", 170)
    G.text(n >= 24 and "모든 장식을 만났어요!" or "눌러서 자세히 볼 수 있어요", gx + gw - 4, y + 33, 15.5, "#7a5a34", "right", gw - 200)
    local cw, ch = gw / 6, (h - 74) / 4; local k = min(cw, ch) - 8
    for i = 1, 24 do
        local qx, qy = gx + ((i - 1) % 6 + .5) * cw, y + 58 + (floor((i - 1) / 6) + .5) * ch; local got = have[i]; local on = i == id
        local wd, hd = cw - 8, ch - 8
        if on then G.rrs(qx - wd / 2 - 4, qy - hd / 2 - 4, wd + 8, hd + 8, "#f0913e", 14) end
        G.rrs(qx - wd / 2, qy - hd / 2, wd, hd, got and (i > 17 and "#ffe9a8" or "#fffdf4") or "#d9cfae", 11)
        local o = string.format("orn_%02d", i)
        if got then G.spr(o, qx, qy, k * .9, false, on and sin(now * 2.4) * 7 or 0) else G.spr(o, qx, qy, k * .82, false, 0, .3, "#2a1608") end
        if i > 17 then G.shape("star", qx + wd / 2 - 12, qy - hd / 2 + 12, 17, 17, got and "#f0a020" or "#b9ac84", 0) end
        V.buttons[#V.buttons + 1] = { x = qx - cw / 2, y = qy - ch / 2, w = cw, h = ch, on = true, layer = 1, fn = function() V.ornPick = i; V.ornPickAt = now; if have[i] then A.tone(700 + i * 12, .1, "triangle") else A.tone(300, .08, "triangle") end end }
    end
end
-- today's present with its sender's note (A.ornBoard is what the window opens on)
function A.attDraw(x, y, w, h, f)
    local a, list = V.att or {}, C.attend or {}
    local L, cx = V.letter, x + w / 2; local top = h - 62 * f
    if L then
        local m = A.LETTERS[(L.n - 1) % #A.LETTERS + 1]; local t = now - L.at
        local up = ease(clamp((t - .25) / .5, 0, 1)); local pw, ph = min(w - 40, 560), top - 14
        G.spr("u_att", cx, y + top * .62 + 60 * up, 190 * f, false, 0, 1 - up)
        G.alpha = up; local py = y + 4 + (1 - up) * 90
        G.rrs(cx - pw / 2 + 4, py + 6, pw, ph, "#00000030", 14); G.rrs(cx - pw / 2, py, pw, ph, "#fffdf4", 14)
        for q = 0, 3 do G.rect(cx - pw / 2 + 150, py + (74 + q * 34) * f, pw - 180, 1.5, "#ead9b8") end
        G.pill(cx - 60, py - 7, 120, 16, "#f2b8a0cc")   -- (a strip of tape)
        -- the sender's face, nodding
        G.circ(cx - pw / 2 + 80, py + 92 * f, 58 * f, "#ffe7b8"); G.spr("intro_stk_" .. m[1], cx - pw / 2 + 80, py + (92 + sin(now * 2.4) * 2) * f, 92 * f, false, sin(now * 1.7) * 3)
        local left = floor(max(0, t - .7) * 24)
        G.text(A.cut("사장님께,", left), cx - pw / 2 + 156, py + 28 * f, 17 * max(.85, f), "#b06a3a", "left", pw - 180)
        for q = 1, 3 do left = left - (q == 1 and 4 or ulen(m[q + 1])); if left > 0 then G.text(A.cut(m[q + 2], left), cx - pw / 2 + 156, py + (58 + (q - 1) * 34) * f, 19 * max(.85, f), "#4a3524", "left", pw - 176) end end
        if left > 8 then G.text("- " .. m[2] .. " 드림", cx + pw / 2 - 26, py + 160 * f, 17 * max(.85, f), "#b06a3a", "right", 300) end
        -- the present on its ribbon; taken: it jumps out
        local r = list[(L.n - 1) % 7 + 1] or {}; local parts = {}
        if r.coins then parts[#parts + 1] = { "coin", r.coins * max(1, S.star or 1) } end
        for _, k in ipairs(C.items) do if r[k] then parts[#parts + 1] = { k, r[k] } end end
        local gy = py + ph - 62 * f; local hop = L.got and max(0, 1 - (now - L.got) / .6) or 0
        G.pill(cx - pw / 2 + 18, gy - 40 * f, pw - 36, 86 * f, L.got and "#dff3cf" or "#ffeec4")
        local step = min(130, (pw - 60) / max(1, #parts))
        for j, q in ipairs(parts) do
            local qx = cx + (j - (#parts + 1) / 2) * step; local qy = gy - 6 * f - hop * 26 * abs(sin(j + now * 9)); local s = 50 * f * (1 + hop * .3)
            if q[1] == "coin" then G.circ(qx, qy, s * .42, "#c98a12"); G.circ(qx, qy, s * .35, "#f7c23a"); G.text("G", qx, qy, 20 * f, "#8a5a08", "center") else G.icon(q[1], qx, qy, s) end
            G.text(q[1] == "coin" and (q[2] .. " G") or (C.itemName[q[1]] .. " " .. q[2]), qx, gy + 30 * f, 15.5 * max(.85, f), "#3a2718", "center", step)
        end
        if L.got then
            local k = (now - L.got) / .9
            if k < 1 then for j = 1, 14 do local an = j / 14 * pi * 2; G.alpha = 1 - k; G.shape("star", cx + cos(an) * (60 + 220 * k), gy + sin(an) * (20 + 90 * k), 18, 18, j % 2 == 0 and "#ffc93c" or "#ff9d7a", k * 200) end; G.alpha = 1 end
            G.spr("check", cx + pw / 2 - 40, gy, 34, false, 0, 1, "#3d9a2b")
        end
        G.alpha = 1
        -- today's charm: wrapped until the present is taken, then shown with its name
        local slot = (L.n - 1) % 24 + 1; local sy = y + h - 28 * f; local known = L.got and (a.n or 0) >= L.n and A.ornId(a.l, slot) or nil
        local name = known and ((known > 17 and "귀한 장식이에요! " or "새 장식 · ") .. (A.ORN[known] or "")) or "오늘의 장식도 함께 들어 있어요"
        local tw = ulen(name) * 17 + 96; G.pill(cx - tw / 2, sy - 22 * f, tw, 44 * f, known and known > 17 and "#ffe08a" or "#efe0bd")
        local e = known and clamp((now - L.got) / .45, 0, 1) or 1
        if known then if known > 17 then G.shape("glow", cx - tw / 2 + 32, sy, 110, 110, "#ffd76a", 0) end; G.spr(string.format("orn_%02d", known), cx - tw / 2 + 32, sy - 2, 66 * f * (1 + sin(e * pi) * .5), false, sin(now * 2) * 6)
        else G.spr("orn_bag", cx - tw / 2 + 32, sy - 2, 46 * f, false, sin(now * 3) * 4) end
        G.text(name, cx - tw / 2 + 68, sy, 17 * max(.85, f), "#5a3a22", "left", tw - 76)
    end
end
-- from: "settle" | "star" | "menu", the window to go back to (the settlement holds 다음 날; "menu" is the main screen)
function A.rankSheet(from)
    local q = V.rk or { state = "info" }
    local items = { { p = "하루 동안 가장 많이 번 기록으로 순위를 매겨요." } }
    if q.state == "err" then items[#items + 1] = { p = "지금은 순위를 불러올 수 없어요. 나중에 다시 열어 주세요." }
    elseif q.state ~= "ok" then items[#items + 1] = { p = "순위를 불러오는 중이에요…" }
    else
        local top = false
        for _, r in ipairs(q.rows) do
            -- the rows carry no account: mine is the one with my rank, name and score
            local mine = not top and q.me ~= nil and r.rank == q.me.rank and r.name == q.me.name and r.v == q.me.v
            if mine then top = true end
            items[#items + 1] = { row = r.rank .. "위   " .. r.name, right = r.v .. " G", bg = mine and "#ffe08a" or nil }
        end
        if #q.rows == 0 then items[#items + 1] = { p = "아직 순위에 오른 사람이 없어요." } end
        if q.me and not top then items[#items + 1] = { row = q.me.rank .. "위   " .. q.me.name, small = "내 순위", right = q.me.v .. " G", bg = "#ffe08a" }
        elseif not q.me then items[#items + 1] = { p = "아직 내 기록이 없어요. 밤 영업을 정산하면 순위에 올라요." } end
    end
    if V.gm == "multi" then items[#items + 1] = { p = "같이하기에서 번 돈은 방 주인의 기록으로 올라가요." } end
    if S and (S.cheated or S.cheat) then items[#items + 1] = { p = "치트를 쓴 캠핑장은 순위에 올리지 않아요." } end
    items[#items + 1] = { btn = "돌아가기", ghost = true, fn = function()
        if from == "menu" then V.rankMenu = nil; A.closeSheet() elseif from == "settle" and S.settle then A.settleSheet() elseif from == "star" then A.starSheet() else A.closeSheet() end
    end }
    A.openSheet("하루 매출 랭킹", items); V.sheet.rank = from
end
function A.openRank(from) A.rankAsk(); A.rankSheet(from) end
function A.settleSheet()
    local st = S.settle; local items = {}
    items[1] = { row = "오늘 매출 " .. st.shift .. " G · 손님 " .. st.guests .. "명" }
    items[2] = { row = "식당 금고 " .. S.coins .. " G · 평점 " .. S.rep }
    -- my rank: asked for a moment after the settlement, so the server's score has gone out first
    if V.rkFor ~= st.day then V.rkFor = st.day; V.rkAt = now + 1.5; V.rk = V.rk and V.rk.state ~= "ok" and V.rk.state ~= "err" and V.rk or nil end
    local q = V.rk
    local rank = not q and "확인하는 중" or (q.state == "ok" and (q.me and (q.me.rank .. "위") or "기록 없음")) or (q.state == "err" and "불러올 수 없음") or "확인하는 중"
    if A.feat("Ranking") then items[3] = { row = "하루 매출 랭킹 · " .. rank, small = (st.shift > 0 and st.shift >= S.best) and "오늘이 최고 기록이에요!" or ("이 캠핑장 최고 기록 " .. S.best .. " G"),
        btns = { { "랭킹 보기", function() A.openRank("settle") end, true } } } end
    if A.canClaim() then items[#items + 1] = { row = "★" .. (S.star + 1) .. " 조건을 모두 채웠어요!", small = "왼쪽 위 별을 누르면 평점이 올라요", star = true } end
    if (st.thrown or 0) > 0 then items[#items + 1] = { row = "남은 요리 " .. st.thrown .. "접시는 버렸어요", small = "요리는 다음 날까지 둘 수 없어요" } end
    items[#items + 1] = { p = A.v2() and "채집 지점은 다음 날 아침에 다시 가득 차요. 더 모으려면 채집 건물을 지어요."
        or ("채집 지점은 " .. C.regen .. "초마다 한 번씩 다시 차요. 하루에 모을 수 있는 횟수는 다음 날 아침에 새로 받아요.") }
    items[#items + 1] = { btn = "다음 날", fn = function() A.send("NextDay", {}, function(r) A.closeSheet(); V.settleShown = nil; A.sayResult(r) end) end }
    A.openSheet(st.day .. "일차 정산", items); V.sheet.settle = true; V.settleShown = true
end
-- ---- the gramophone (2026-12-24, user: "꾸미기 소품중에 배경음악을 바꿀 수 있는 가구 ... 배경음악을 여러 곡 만들어서 목록에"): a decoration whose
-- tap opens the list of records (FMRules C.tunes); the one put on (S.tune, kept with the camp, the same for everyone in it)
-- plays day and night while a gramophone stands in the camp ----
function A.gramAt(x, y)
    for _, q in ipairs(S.placed or {}) do if q.type == "gramophone" then local px, py = A.px(q.x, q.y, 1); if hypot(x - px, y - py) < 46 then return q end end end
end
function A.gramOf() for _, q in ipairs(S and S.placed or {}) do if q.type == "gramophone" then return q end end end
function A.tuneNow()
    if not S or not S.tune or S.tune == "" then return nil end
    for _, q in ipairs(S.placed or {}) do if q.type == "gramophone" then return S.tune end end
end
function A.tuneSheet(page)
    local list = C.tunes or {}; local per = 5; local pages = max(1, ceil(#list / per)); local pg = clamp(page or 1, 1, pages); local items = { { h = 92, draw = A.tuneDraw } }
    for i = (pg - 1) * per + 1, min(#list, pg * per) do
        local t = list[i]; local on = (S.tune or "") == t.id
        items[#items + 1] = { row = t.name, small = t.note, bg = on and "#ffe08a" or nil, btns = { { on and "듣는 중" or "틀기", function() A.send("Tune", { tune = t.id }, function(r) A.sayResult(r); if r.ok then A.sfx("pluck", 1.2, .6) end; if V.sheet and V.sheet.tune then A.tuneSheet(pg) end end) end, not on } } }
    end
    if pages > 1 then items[#items + 1] = { row = pg .. " / " .. pages .. "쪽", btns = { { "이전", function() A.tuneSheet(pg - 1) end, pg > 1, "ghost" }, { "다음", function() A.tuneSheet(pg + 1) end, pg < pages, "ghost" } } } end
    items[#items + 1] = { btn = "닫기", ghost = true, fn = A.closeSheet }
    A.openSheet("축음기", items); V.sheet.tune = true
end
-- the gramophone rocks to the tune, notes come out of its horn
function A.tuneDraw(x, y, w, h, f)
    local cx = x + w / 2; local nm = "기본 음악"; for _, t in ipairs(C.tunes or {}) do if t.id == (S.tune or "") then nm = t.name end end
    G.spr("u_gram", cx - 120, y + h / 2, 92 * f, false, sin(now * 3) * 4)
    for j = 1, 4 do local k = (now * .5 + j / 4) % 1; G.alpha = (1 - k) * .9; local nx, ny = cx - 90 + k * 60 + sin(now * 2 + j) * 6, y + h * .4 - k * 34; G.shape("circle", nx, ny, 11, 8, "#e8873a", -20); G.rect(nx + 3.5, ny - 17, 2.5, 17, "#e8873a"); G.rect(nx + 3.5, ny - 17, 8, 4, "#e8873a") end
    G.alpha = 1; G.text("지금 나오는 곡", cx - 40, y + h * .32, 14, "#8a6540", "left", 300); G.text(nm, cx - 40, y + h * .62, 22, "#3a2718", "left", 300)
end
function A.useSpot(s)
    if V.panel or V.sheet or V.lock then return end
    -- the counter by day shows the recipes (2026-11-29), in the guide too
    if s.sheet == "cook" and not S.open then A.recipeSheet(); return end
    -- 2026-12-13 (user: "도구가 없을 때 채집 시에는 반응이 없게 해줘"): a gathering spot whose tool is not in hand does
    -- nothing at all (it opened a window that sold the tool before); the tools are sold at the workshop (A.shopSheetV2)
    if C.toolOf[s.node or ""] and S.tools[C.toolOf[s.node]] <= 0 then return end
    if not A.passOr(s.sheet or "gather", s.node) then return end
    if not A.spotLive(s) then
        A.say(s.sheet == "cook" and "요리는 밤에 해요 · 영업 시작을 눌러요" or (s.sheet == "workshop" and "밤에는 목공소가 쉬어요 · 건설은 낮에 해요" or "밤에는 채집할 수 없어요 · 낮에 모아 둔 재료로 영업해요"))
        return
    end
    A.walkTo(s.x, s.y + .07, function()
        if s.sheet == "cook" then
            if A.canCook() then A.cookSheet() else A.say(S.open and "손님이 모두 떠나 조리할 수 없어요" or "영업을 시작해야 조리할 수 있어요") end
            return
        end
        if s.sheet == "workshop" then A.shopSheet(); return end
        if A.usesLeft(s.node) <= 0 then A.say("오늘은 여기서 더 모을 수 없어요 · 내일 다시 와요"); return end
        -- (Single and Multi: a spot does not grow back by day, its stock is the day's tries, 2026-11-29)
        if A.stock(s) <= 0 then A.say(A.v2() and "오늘은 여기서 다 모았어요 · 내일 아침에 다시 차요" or ("다 모았어요 · " .. ceil(C.regen - (S.regen[s.node] or 0)) .. "초 뒤에 다시 자라요")); return end
        if V.lock then return end
        V.lock = true
        local g = C.gather[s.node]; local duo = A.coop(); local node = s.node; local guide = A.guideOn()
        -- The try is spent when the panel opens (GatherStart): the spot's stock, today's count of uses and a notch of the
        -- tool. GatherDone gives what the panel earned; quitting gives nothing back.
        A.send("GatherStart", { node = node, spot = s.spot }, function(res)
            V.lock = false
            if not res.ok then A.sayResult(res); return end
            if res.broke then V.later = { t = now + 1.8, say = res.broke } end
            P.start(pick(GAMES[s.game] or GAMES[C.gather[node] and C.gather[node].game or ""] or GAMES.herb), function(score, hits)
                A.send("GatherDone", { score = score, hits = hits, duo = duo }, A.sayResult)
                A.home()
            end, function(score, hits)
                -- now: the word before the live yield in the corner pill ("채집한 조개 +2", user 2026-11-27)
                return { icon = node, now = "채집한", text = C.itemName[node] .. " +" .. A.amount(node, score, hits, guide),
                    note = (g.per == "hit" and "맞힌 만큼 받아요 · 최대 3개" or ("85점 이상 " .. (g.n + 1) .. "개 · 보통 " .. g.n .. "개 · 40점 미만 " .. (g.n - 1) .. "개")) .. (duo and " · 동료 몫 +1 포함" or "") }
            end, function() A.send("GatherQuit", {}); A.home() end)
        end)
    end)
end
-- finished plates wait on the counter; the player picks which waiting guest gets one by tapping that guest
function A.serveGuest(g)
    if V.panel or V.sheet or A.onErrand() or g.coming or V.lock then return end
    if not A.hasPlate(g.dish) then A.say(C.recipes[g.dish].name .. " 접시가 없어요 · 조리대에서 만들어요"); return end
    V.lock = true; local id = g.id; local t = S.tables[g.table]
    A.send("Serve", { guest = id }, function(r)
        if not r.ok then V.lock = false; A.sayResult(r); return end
        A.walkTo(C.counter.x, C.counter.y, function()
            cat.carry = true
            A.walkTo(t.x + .06, t.y - .02, function()
                cat.carry = false
                A.send("Deliver", { guest = id }, function(res) V.lock = false; A.sayResult(res) end)
                A.home()
            end)
        end)
    end)
end
function A.toggleOpen()
    if V.panel then return end
    -- in the guide the closing clock stands still, so the open shift is closed by hand at the guide's own step
    if S.open and not S.closing and (A.guideOn() or A.v2()) then
        if A.passOr("close") then A.send("Close", {}, A.sayResult) end
        return
    end
    if not S.open and not A.passOr("open") then return end
    A.send("Open", {}, A.sayResult)
end
function A.cycleMode()
    if V.gm == "quick" or V.gm == "multi" then return end
    if V.panel then A.say("미니게임이 끝난 뒤에 바꿀 수 있어요"); return end
    if A.online() then A.say("친구와 함께 있어 2인 모드예요 · 협동 미니게임은 친구와 같이 해요"); return end
    V.mode = V.mode == "solo" and "bot" or (V.mode == "bot" and "two" or (V.gm == "duo" and "bot" or "solo"))
    A.say(V.mode == "solo" and "1인 모드 · 혼자 하는 미니게임이에요" or (V.mode == "bot" and "협동 모드 · 수달 동료가 오른쪽 역할을 맡아요" or "협동 모드 · 왼쪽은 나, 오른쪽은 옆 사람이 눌러요"))
end

-- between snapshots the running timers are moved on locally so rings and bars do not jump
function A.tickLocal(dt)
    if S.open and not S.closing and not A.guideOn() then S.left = max(0, (S.left or 0) - dt) end
    for _, k in ipairs(C.nodeOrder) do
        if not A.v2() and A.spotOn({ need = C.nodeNeed[k] }) and S.nodes[k] < C.nodeMax[k] then S.regen[k] = min(C.regen, (S.regen[k] or 0) + dt) end
    end
    V.ways = 0   -- (A.guestStep)
    local seen = {}
    for _, g in ipairs(S.guests) do
        seen[g.id] = true
        local v = V.gv[g.id]
        if not v then v = { x = g.sx or .4, y = g.sy or 1.06, face = 1 }; V.gv[g.id] = v end
        local t = S.tables[g.table] or S.tables[1]
        local sx, sy = A.seatOf(g, t)
        -- (2026-12-25: at the pace the rules count with (guestIn), so the guest is seen walking all the way, C.guestSpeed had it
        -- at its table in half the time; and home the way it came, on the road to its end, not gone after a second)
        local pace, wide = C.guestSpeed, A.v2(); if wide then pace = C.v2.guestIn * 1.12 end
        if g.state == "walk" then A.guestStep(v, sx, sy, dt, pace, true)
        elseif g.state == "sit" or g.state == "eat" then
            v.seated = A.guestStep(v, sx, sy, dt, v.seated and 1.5 or (wide and pace * 1.7 or 1.5))
            if g.state == "sit" and not g.coming and not A.guideOn() and not (S.cheat and S.cheat.patient) then g.wait = max(0, g.wait - dt * (S.ui and S.ui.calm or 1)) end
        elseif wide then v.home = true; A.guestStep(v, g.sx or C.v2.guestX, C.v2.guestY, dt, pace)
        else A.guestStep(v, v.x, 1.1, dt, C.guestSpeed) end
        -- the friend it came with walks a step behind and takes the other stool
        if A.duoGuest(g) then
            local b = v.b; if not b then b = { x = v.x + .02, y = v.y + .035, face = 1 }; v.b = b end
            if g.state == "leave" then if wide then A.guestStep(b, (g.sx or C.v2.guestX) + .022, C.v2.guestY, dt, pace * .95) else A.guestStep(b, b.x, 1.1, dt, C.guestSpeed) end
            else local bx, by = A.seatOf(g, t, true); b.seated = A.guestStep(b, bx, by, dt, g.state == "walk" and pace or (b.seated or not wide) and 1.5 or pace * 1.7, g.state == "walk") and g.state ~= "walk" end
        end
    end
    A.folkTick(dt)
    -- a guest that has left the rules' list goes on to the end of the road (V.out: only drawn)
    V.out = V.out or {}
    for id, v in pairs(V.gv) do
        if not seen[id] then
            if v.home and A.v2() then
                V.out[#V.out + 1] = { key = "g" .. id, model = "guest_" .. ((id * 5 + 3) % 8), id = id, x = v.x, y = v.y, way = v.way, tx = v.way and v.way.tx or C.v2.guestX }
                if v.b then V.out[#V.out + 1] = { key = "g" .. id .. "b", model = "guest_" .. ((id * 5 + 6) % 8), id = id + 2, x = v.b.x, y = v.b.y, way = v.b.way, tx = v.b.way and v.b.way.tx or C.v2.guestX + .022 } end
            end
            V.gv[id] = nil
        end
    end
    for i = #V.out, 1, -1 do local o = V.out[i]; if A.guestStep(o, o.tx, C.v2.guestY, dt, C.v2.guestIn * 1.12) then table.remove(V.out, i) end end
    for id, pnd in pairs(V.pending) do
        -- (kept a while longer: a late yes to a start still opens its panel, A.lateReply)
        if now - pnd.at > 4 then V.pending[id] = nil; V.late[id] = pnd; A.noAnswer(pnd) end
    end
    if V.later and now >= V.later.t then A.say(V.later.say); V.later = nil end
    if S.settle and not V.settleShown and not V.panel and not V.sheet and not cat.path and not V.lock then A.settleSheet() end
    -- (2026-12-24: the friend started the next day: yesterday's window goes away here too)
    if not S.settle then if V.sheet and V.sheet.settle then A.closeSheet() end; V.settleShown = nil; V.rkFor = nil end
    A.rankTick()
    -- a finger held near the edge while placing moves the view on (the prototype's edge), turned with the camera
    if V.edge and R3 and R3.Look and (V.place and V.place.v2 and V.place.down) then
        local yw = math.rad(R3.yaw or 0); local cyw, syw = cos(yw), sin(yw); local k = 9 * dt / (R3.zoom or 1)
        local ex, ey = V.edge[1], -V.edge[2]
        R3.Look(R3.fx + (ex * cyw + ey * syw) * k / 32, R3.fy + (ex * syw - ey * cyw) * k / 23.5); R3.Clamp()
        if V.place and V.place.v2 and not V.place.pick then local lx, ly = A.landAt(0, 0); if lx then A.putAt(lx, ly) end end
    end
end

local LIFE = nil
local LEAFC = { "#7cc04a", "#9ad05a", "#e8c050", "#e8904a", "#5fa83a", "#f2a6c0" }
function A.life()
    if not (R3 and R3.on) then return end
    if not LIFE then
        LIFE = { leaf = {}, at = now }
        for i = 1, 30 do LIFE.leaf[i] = { c = LEAFC[i % 6 + 1] } end
    end
    local dt = clamp(now - LIFE.at, 0, .1); LIFE.at = now
    local a = clamp(((R3.lamp or 0) - .3) / .7, 0, 1)
    -- (2026-11-24: the fireflies drawn on the screen (UI) after dark are gone, by request: no light is drawn on the UI)
    -- (2026-11-24: the light points once drawn on the screen over the lamp heads after dark are gone, by request; the
    -- lamps' light is the pools on the ground in the 3D view alone)
    -- cherry petals drift down round the blossom trees in sight (the forest's and the showcase's)
    local trees = {}
    for _, o in ipairs(V.land or {}) do
        if (o.k == "sakuraB" or o.k == "sakuraC") and not (S and S.cut and S.cut[tostring(o.id)]) and abs(o.x - R3.fx) < .6 / R3.zoom and abs(o.y - R3.fy) < .7 / R3.zoom then trees[#trees + 1] = { o.x, o.y, (o.s or 1) * (o.g or 1) } end
    end
    for _, o in ipairs((S and S.extra and S.extra.props) or {}) do
        if o.k ~= "stall" and o.k ~= "gate" and abs(o.x - R3.fx) < .6 / R3.zoom and abs(o.y - R3.fy) < .7 / R3.zoom then trees[#trees + 1] = { o.x, o.y, o.s or 1 } end
    end
    LIFE.petal = LIFE.petal or {}
    if #trees > 0 then
        for i = 1, min(40, #trees * 8) do
            local s = LIFE.petal[i]
            if not s then s = {}; LIFE.petal[i] = s end
            if s.h == nil or (s.h <= .03 and now - s.rest > 2) then
                local t = trees[floor(engineRandom() * #trees) + 1]
                s.x = t[1] + (engineRandom() - .5) * .07 * t[3]; s.y = t[2] + (engineRandom() - .5) * .08 * t[3]
                s.h = (2 + engineRandom() * 2.5) * t[3]; s.v = .25 + engineRandom() * .25; s.p = engineRandom() * 9
            end
            if s.h > .03 then
                s.h = max(.03, s.h - s.v * dt); s.x = s.x + (.2 + .4 * sin(now * 1.6 + s.p)) * dt / 32; s.y = s.y + .25 * cos(now * 1.3 + s.p) * dt / 23.5
                if s.h <= .03 then s.rest = now end
            end
            local x, y = A.px(s.x, s.y, s.h); local turn = s.h > .03 and abs(sin(now * 2.6 + s.p)) or .5
            G.ell(x, y, 4.5, 1 + 2.6 * turn, (i % 3 == 0) and "#fbd3e0" or "#f2a6c0")
        end
    end
    -- after dark the leaves are hard to see: only a third of them keep falling
    for i = 1, (a > .5 and 10 or #LIFE.leaf) do local s = LIFE.leaf[i]
        if s.h == nil or (s.h <= .03 and now - s.rest > 3) or abs(s.x - R3.fx) > .7 / R3.zoom then
            s.x = R3.fx + (engineRandom() - .5) / R3.zoom; s.y = R3.fy + (engineRandom() - .55) * .9 / R3.zoom
            s.h = s.h == nil and (.2 + engineRandom() * 6.8) or (4.5 + engineRandom() * 3); s.v = .35 + engineRandom() * .35; s.p = engineRandom() * 9
        end
        if s.h > .03 then
            s.h = max(.03, s.h - s.v * dt); s.x = s.x + (.25 + .5 * sin(now * 1.3 + s.p)) * dt / 32; s.y = s.y + .3 * cos(now * 1.1 + s.p) * dt / 23.5
            if s.h <= .03 then s.rest = now end
        end
        local x, y = A.px(s.x, s.y, s.h); local turn = s.h > .03 and abs(sin(now * 2.2 + s.p)) or .5
        G.ell(x, y, 5.5, 1.2 + 3 * turn, s.c)
    end
end

-- ---- drawing the map ----
function A.drawMap()
    if not R3 then G.full("map")
    else
        -- night over the 3D camp: the stage lays a dusk-blue veil under the HUD while the camp is open (it eases in and out)
        if not R3.lit and (V.nightK or 0) > 0 then G.rect(0, 0, W, H, string.format("#0b1838%02x", floor(V.nightK * 110))) end
        A.life()
    end
    local PED = C.peddler
    if A.peddler() then
        local mx, my = PED.x * W, PED.y * H
        if R3 then mx, my = A.px(PED.x, PED.y, 3.2); my = my + 95 else G.spr("b_market", mx, my, 150); G.spr("p_peddler", mx + 84, my + 30, 100) end
        G.alpha = A.dayOnly() and .35 or 1; G.pill(mx - 36, my - 102, 72, 26, "#e8873ae6"); G.text("행상", mx, my - 88, 17, "#ffffff", "center"); G.alpha = 1
    end
    for id in pairs(R3 and {} or C.plots) do
        local pl = A.plotOf(id); local x, y = pl.x * W, pl.y * H
        if id == "workshop" then G.spr(S.builds.workshop and "b_workshop" or "b_ruin", x, y - 10, 230)
        elseif S.builds[id] then G.spr("b_" .. id, x, y - 10, id == "mushlog" and 190 or 220) end
    end
    local actors = {}
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v then
            actors[#actors + 1] = { y = v.y, fn = function()
                local sit = g.state == "sit" or g.state == "eat"
                if R3 then
                    -- (every guest is the penguin model; the 수달 / 토끼 name tags over them are gone, 2026-12-15 user: "손님 이름 ui 제거")
                else G.spr(g.type .. (sit and "_sit" or ""), v.x * W, v.y * H + (sit and 0 or sin(now * 14) * 3), 92, v.face < 0) end
            end }
        end
    end
    for key, v in pairs(R3 and V.visits or {}) do if v.plate then
        actors[#actors + 1] = { y = v.y, fn = function() local cx, cy = A.px(v.x, v.y, 2.6); G.circ(cx, cy, 16, "#ffffff"); G.circ(cx, cy, 12, "#e8873a") end }
    end end
    actors[#actors + 1] = { y = cat.y, fn = function()
        if R3 then if cat.carry then local cx, cy = A.px(cat.x, cat.y, 2.7); G.circ(cx, cy, 16, "#ffffff"); G.circ(cx, cy, 12, "#e8873a") end; return end
        local walking = cat.path ~= nil; local hop = walking and abs(sin(now * pi * 5)) or 0; local squash = walking and (1 - hop) * .07 or sin(now * 2.2) * .012; local h = 104 * (1 - squash + hop * .03); local gx, gy = cat.x * W, cat.y * H; G.ell(gx, gy + 44, 34 * (1 - hop * .3), 9 * (1 - hop * .3), "#0000002e")
        G.spr(cat.carry and "cat_carry" or ((walking and floor(now * 5) % 2 == 1) and "cat_walk" or "cat"), gx, gy + (104 - h) / 2 - hop * 10, h, cat.face < 0, walking and (3 + sin(now * pi * 2.5) * 4) * cat.face or 0, nil, nil, 1 + squash * 1.2) -- one hop per step, squash on landing, lean while walking
    end }
    if A.coop() and not A.online() then
        actors[#actors + 1] = { y = pal.y, fn = function()
            local qx, qy = pal.x * W, pal.y * H
            if R3 then qx, qy = A.px(pal.x, pal.y, 2); qy = qy + 61 else G.spr("otter", qx, qy + (cat.path and sin(now * 16 + 1) * 3 or 0), 96, pal.face < 0) end
            G.pill(qx - 30, qy - 74, 60, 24, "#2f6d8fe6"); G.text("동료", qx, qy - 61, 16, "#ffffff", "center")
        end }
    end
    for _, o in pairs(peers) do
        actors[#actors + 1] = { y = o.y, fn = function()
            local hop = o.walking and abs(sin(now * pi * 5)) or 0; local gx, gy = o.x * W, o.y * H
            if R3 then gx, gy = A.px(o.x, o.y, 2.3); G.pill(gx - 30, gy - 12, 60, 24, "#b0562ee6"); G.text("친구", gx, gy + 1, 16, "#ffffff", "center"); return end
            G.ell(gx, gy + 44, 34 * (1 - hop * .3), 9 * (1 - hop * .3), "#0000002e")
            G.spr(o.carry and "cat_carry" or ((o.walking and floor(now * 5) % 2 == 1) and "cat_walk" or "cat"), gx, gy - hop * 10, 104, (o.face or 1) < 0, nil, nil, "#ffd2a8")
            G.pill(gx - 30, gy - 80, 60, 24, "#b0562ee6"); G.text("친구", gx, gy - 67, 16, "#ffffff", "center")
        end }
    end
    for i, t in ipairs(S.tables) do
        if not (V.place and V.place.i == i) then
            actors[#actors + 1] = { y = t.y, fn = function()
                if not R3 then G.spr("p_table", t.x * W, t.y * H + 8, 150) end
                local d = t.dirty
                if d then
                    local x, y = A.tableAt(t); local bob = sin(now * 6) * 3
                    G.alpha = .8; G.dish(d.dish, x, y - 20, 46); G.alpha = 1
                    G.pill(x - 62, y - 80 + bob, 124, 30, A.pass("clean") and "#e8873a" or "#958c78"); G.text("치우기 +" .. d.pay .. " G", x, y - 64 + bob, 17, "#ffffff", "center", 124)
                end
                if V.place and V.place.pick then local rx, ry = A.tableAt(t); G.ringE(rx, ry + 20, 84, 40, "#ffd84a") end
            end }
        end
    end
    if not R3 then actors[#actors + 1] = { y = .33, fn = function() G.spr("p_counter", W * .5, H * .36, 200) end } end
    table.sort(actors, function(a, b) return a.y < b.y end)
    for _, a in ipairs(actors) do a.fn() end
    if cat.path and not R3 then   -- (in the 3D camp the way lies on the ground, A.layWay)
        local dx, dy = cat.path.x - cat.x, cat.path.y - cat.y; local n = min(14, floor(hypot(dx * W, dy * H) / 26))
        for i = 1, n do G.circ((cat.x + dx * i / n) * W, (cat.y + dy * i / n) * H + 44, 5, "#ffffffcc") end
    end
    -- order bubbles above everything that stands on the ground
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v and g.state == "sit" then
            local bx, by = A.bubbleAt(v); local f = clamp(g.wait / g.wait0, 0, 1)
            local c = f > .5 and "#5fae3f" or (f > .25 and "#f2b21c" or "#e0452a")
            G.circ(bx, by, 37, c); G.circ(bx, by, 30, "#ffffff"); G.dish(g.dish, bx, by, 50)
            G.pill(bx - 38, by + 40, 76, 14, "#22382c"); G.pill(bx - 35, by + 43, max(8, 70 * f), 8, c)
            if not g.coming and A.hasPlate(g.dish) and A.pass("serve") then G.ring(bx, by, 45 + 3 * sin(now * 8), "#ffd84a", true); G.text("톡!", bx + 50, by - 30, 20, "#ffd84a", "left", 80) end
        elseif v and g.state == "eat" then
            G.text((g.q or 0) >= 90 and "최고예요!" or ((g.q or 0) >= 65 and "냠냠" or ((g.q or 0) >= 55 and "음…" or "별로예요…")), (A.bubbleAt(v)) - 12, select(2, A.bubbleAt(v)) + 4, 22, "#ffffff", "left", 200)
        end
    end
    A.drawTalk()
    -- spots the guide's current step does not allow: greyed out, still, without badges
    -- 2026-12-09 (user: "낮의 조리대 UI는 레시피를 확인할 수 있도록 활성화한다음 그림을 바꿔줘"): by day the counter is not
    -- greyed out any more. It shows the recipe book's round picture at full strength, since a tap on it by day opens the
    -- recipes (A.useSpot), in the guide too.
    for _, s in ipairs(A.spots()) do
        if A.spotOn(s) and s.sheet == "cook" and not S.open then
            local gx, gy = A.spotAt(s); local pulse = 1 + .04 * sin(now * 3 + s.x * 9)
            -- (user, same day: "채집이나 목공소와 비슷한 느낌의 UI로"): the white circle of every spot, the book inside it
            G.circ(gx, gy, 36 * pulse, "#ffffff"); G.spr("recipebook", gx, gy, 56 * pulse)
        elseif A.spotOn(s) and not (A.spotLive(s) and A.pass(s.sheet or "gather", s.node)) then
            local gx, gy = A.spotAt(s); G.alpha = .3; G.circ(gx, gy, 36, "#b9b09a"); G.icon(s.icon, gx, gy, 60); G.alpha = 1
        end
    end
    for _, s in ipairs(A.spots()) do
        if A.spotOn(s) and A.spotLive(s) and A.pass(s.sheet or "gather", s.node) and not (s.sheet == "cook" and not S.open) then
            local x, y = A.spotAt(s); local pulse = 1 + .04 * sin(now * 3 + s.x * 9)
            local tl = s.node and C.toolOf[s.node] or nil
            local empty = (s.id == "cook" and not A.canCook()) or (s.node ~= nil and (A.stock(s) <= 0 or (tl ~= nil and S.tools[tl] <= 0) or A.usesLeft(s.node) <= 0))
            G.alpha = empty and .45 or 1
            G.circ(x, y, 36 * pulse, "#ffffff"); G.icon(s.icon, x, y, 60 * pulse); G.alpha = 1
            if s.node then
                G.pill(x + 16, y + 16, 30, 24, "#5a3a22"); G.text(A.usesLeft(s.node) <= 0 and "끝" or tostring(A.stock(s)), x + 31, y + 29, 17, "#fff3d6", "center", 40)
                -- the regrowth bar: only where a spot grows back (not in Single and Multi since 2026-11-29)
                if not A.v2() and A.stock(s) < A.spotMax(s.node, s.spot ~= nil) then
                    local f = A.regenF(s)
                    G.pill(x - 30, y - 50, 60, 10, "#22382c"); G.pill(x - 28, y - 48, max(6, 56 * f), 6, "#7be06a")
                end
            end
            if tl then
                local n = S.tools[tl]; local bx, by = x - 36, y + 30
                if n <= 0 then G.pill(x - 52, y + 40, 104, 28, "#22382c"); G.text(C.tools[tl].name .. " 필요", x, y + 55, 17, "#ffd84a", "center", 104)
                else
                    local c = n <= 1 and "#e0452a" or (n <= 2 and "#f2b21c" or "#5fae3f"); local sh = n <= 1 and sin(now * 18) * 2 or 0
                    G.circ(bx + sh, by, 23, c); G.circ(bx + sh, by, 19, "#fff3d6")
                    local ts = TOOLSPR[tl]; G.spr(ts[1], bx + sh, by, ts[2], false, ts[3])
                    G.pill(bx - 15, by + 13, 30, 19, c); G.text(tostring(n), bx, by + 23, 15, "#ffffff", "center", 30)
                end
            end
            if s.id == "cook" and #S.plates > 0 then G.pill(x + 16, y - 40, 30, 24, "#e8873a"); G.text(tostring(#S.plates), x + 31, y - 27, 17, "#ffffff", "center", 30) end
        end
    end
    A.drawGuideArrow(); V.hudNew = {}   -- the guide arrow under the HUD; the HUD records its boxes
    -- HUD
    -- 2026-12-13 (user: "UI가 공간을 많이 차지하는 느낌 · 모바일 느낌으로 컴팩트하게", then "재미스미스에 적용해줘"; the
    -- design canvas and the prototype camp3d_game.html first): one status chip top left (star grade, points, day and
    -- phase, the shift's time as a bar along its foot), the purse right beside it, the guide a narrow card under them.
    -- The top right corner stays empty: the engine's own menu stands there (user, same day). The round icons sit in a row
    -- left of 영업 시작 in the bottom right, the ingredients bottom left show the five base ones and the rest behind +N.
    local function tw(t, s) local _, a = tostring(t):gsub("[\1-\127]", ""); return (ulen(tostring(t)) - a) * s + a * s * .56 end
    local night, inkC = S.open, S.open and "#fff3d6" or "#5a3a22"
    local phase = S.open and (S.closing and "마감 중" or (A.guideOn() and "영업 중" or ("영업 " .. floor(S.left / 60) .. ":" .. string.format("%02d", floor(S.left % 60))))) or "준비"
    -- 2026-12-24 (user: "영업 시간 줄어드는 프로그레스 바 ui도 디자인 개선"): the time left is a wooden bar of its own in the chip (a moon badge
    -- at its head, honey that runs out and turns red at the last fifth, the clock on it); it was a thin line at the chip's foot
    local clock = S.open and not S.closing and not A.guideOn()
    if clock then phase = S.peak == 2 and "피크!" or "영업" end   -- (peak 2: the party of the peak is here, FMRules S.peak)
    local dayT, repT = S.day .. "일차 · " .. phase .. (A.coop() and " · 협동" or ""), S.ui and ("평점 " .. S.rep) or (S.rep .. "점")
    local cx, cy, ch = 16, 14, 52
    -- (the star badge is the old one-screen camp's: the wide camp, S.ui, has no star rank since 2026-12-14)
    local bw = S.ui and 0 or 52 + tw(S.star, 24); local cw = (S.ui and 20 or 8 + bw + 12) + tw(repT, 22) + 30 + tw(dayT, 22) + 22
    local bx0 = cx + cw; if clock then cw = cw + 206 end
    G.pill(cx, cy, cw, ch, night and "#1c2452" or "#fff3d6")
    if not S.ui then G.pill(cx + 8, cy + 8, bw, 36, "#e8873a"); G.spr("gstar", cx + 29, cy + 26, 30); G.text(tostring(S.star), cx + 47, cy + 27, 24, "#ffffff", "left", 40) end
    local hx = S.ui and cx + 20 or cx + 8 + bw + 12
    G.text(repT, hx, cy + 27, 22, inkC, "left", 170); hx = hx + tw(repT, 22) + 14
    G.rect(hx, cy + 16, 2, 20, night and "#fff3d655" or "#5a3a2255"); G.text(dayT, hx + 16, cy + 27, 22, inkC, "left", 400)
    if clock then
        local f = clamp(S.left / C.shift, 0, 1); local low = f < .2; local gx, gy = bx0 + 34, cy + 18
        G.gauge(gx, gy, 140, 17, { fill = f, col = low and (sin(now * 9) > 0 and "#ff6a50" or "#ff9a80") or (S.peak == 2 and "#ff9a4a" or "#ffc65a") })
        G.spr("u_moon", gx - 18, cy + 26, 44 * (low and 1 + .06 * sin(now * 9) or 1), false, S.peak == 2 and 6 * sin(now * 6) or 0)
        G.outlined(floor(S.left / 60) .. ":" .. string.format("%02d", floor(S.left % 60)), gx + 74, gy + 8, 16, "#fff8e4")
    end
    V.hudChip = { x = cx, y = cy, w = cw, h = ch, claimY = 0 }
    A.hudBox(cx, cy, cw, ch)
    if A.canClaim() then
        local bob = sin(now * 6) * 4
        local by = (A.guideOn() and not V.place and not V.sheet) and (V.guideB or 190) + 10 or 80   -- (under the guide card while it shows)
        G.alpha = .6 + .4 * sin(now * 8); G.ringE(cx + cw / 2, cy + ch / 2, cw / 2 + 8, 32, "#ffd84a"); G.alpha = 1
        for i = 0, 4 do local a = now * 2 + i * 1.26; G.circ(cx + cw / 2 + (cw / 2 + 14) * cos(a), cy + ch / 2 + 34 * sin(a), 4, "#ffd84a") end
        G.pill(cx + 4, by + bob, 290, 40, "#e8873a"); G.text("★" .. (S.star + 1) .. " 받을 수 있어요 · 눌러요!", cx + 149, by + 21 + bob, 20, "#ffffff", "center", 290)
        V.hudChip.claimY = by + 44
        A.hudBox(cx + 4, by - 8, 290, 56)
        if V.told ~= S.star then V.told = S.star; A.say("★" .. (S.star + 1) .. " 조건을 모두 채웠어요 · 왼쪽 위 별을 눌러요"); A.tone(784, .15, "triangle") end
    end
    -- the purse beside the chip (it stood short of the top right corner before)
    local coinT = S.coins .. " G"; local pw = tw(coinT, 24) + 66; local px = cx + cw + 10
    V.hudTopR = px + pw
    A.hudBox(px, cy, pw, ch)
    G.pill(px, cy, pw, ch, "#22382c"); G.circ(px + 27, cy + 26, 15, "#f2b21c"); G.text(coinT, px + pw - 18, cy + 27, 24, "#fff3d6", "right", pw)
    for i, pl in ipairs(S.plates) do
        local x, y = W * .5 + (i - 1 - (#S.plates - 1) / 2) * 62, H * .335
        if R3 then local qx, qy = A.px(A.COUNTER_X, .365, 3.6); x, y = qx + (i - 1 - (#S.plates - 1) / 2) * 62, qy end
        G.circ(x, y, 29, pl.sp and "#f2b21c" or "#e8873a"); G.circ(x, y, pl.sp and 25 or 26, "#ffffff"); G.dish(pl.dish, x, y, 44)
        if pl.sp then G.pill(x - 20, y + 17, 40, 18, "#f2b21c"); G.text("특선", x, y + 26, 13, "#4a2c12", "center", 40) end
    end
    -- the ingredients: the five base ones always, the others (when there are any) behind the +N pill (V.invOpen opens them)
    local gain = A.gainSee()
    local keys, more = {}, 0
    for _, k in ipairs(C.items) do
        local base = k == "fish" or k == "clam" or k == "herb" or k == "wood" or k == "stone"
        if base then keys[#keys + 1] = k elseif S.inv[k] > 0 then more = more + 1; if V.invOpen or (gain.show[k] or 0) > now then keys[#keys + 1] = k end end
    end
    if more == 0 then V.invOpen = nil end
    local IW, iy = 66, H - 68
    local bagT = more > 0 and (V.invOpen and "접기" or ("+" .. more)) or nil
    local bagW = bagT and (tw(bagT, 18) + 26) or 0
    local invW = #keys * IW + 12 + (bagT and bagW + 6 or 0)
    G.pill(14, iy, invW, 54, "#fff3d6e6")
    A.hudBox(14, iy, invW, 54)
    for i, k in ipairs(keys) do A.gainCell(k, 42 + (i - 1) * IW, iy + 27) end
    if bagT then
        local bx = 14 + #keys * IW + 8
        G.pill(bx, iy + 9, bagW, 36, V.invOpen and "#8a6540" or "#e8873a"); G.text(bagT, bx + bagW / 2, iy + 27, 18, "#ffffff", "center", bagW)
        V.buttons[#V.buttons + 1] = { x = bx - 4, y = iy, w = bagW + 8, h = 54, on = true, layer = 0, fn = function() V.invOpen = not V.invOpen end }
    end
    A.gainFly()
    V.invR = 14 + invW
    -- (2026-11-29 user: "모드를 표시하는 ui와 메인으로 가는 UI 없애줘": the mode label (Single / Multi) and the "메인" button
    -- that stood here are gone; A.leave stays for whatever may call it)
    -- no buttons for the view (2026-11-23): the mouse wheel or two fingers pinching zoom, Q / E or two fingers
    -- turning round each other turn it
    if V.code then
        local n = 1; for _ in pairs(peers) do n = n + 1 end
        local t = "방 코드 " .. V.code .. " · " .. n .. "명"; local rw = tw(t, 16) + 30
        G.pill(px + pw + 10, cy + 10, rw, 32, "#22382cdd"); G.text(t, px + pw + 10 + rw / 2, cy + 26, 16, "#ffd84a", "center", rw)
        V.hudTopR = px + pw + 10 + rw
        A.hudBox(px + pw + 10, cy + 10, rw, 32)
    end
    -- the round icons (2026-12-02 user: cheat, settings and chat of one look, a yellow rim when on; 2026-12-09: 수첩 - 건설 -
    -- 설정 - 치트): since 2026-12-13 under the engine's menu in the top right corner (first in a row left of 영업 시작), a short name under each. Hidden while a thing is being put
    -- down: the placing screen's buttons take that corner.
    local row = {}
    -- 2026-12-09 (user: "레시피 버튼 UI는 없애주고 · 위쪽 버튼의 배치는 수첩 - 설정 - 치트 순으로"): the neighbour book's icon
    -- (a ring notebook; A.nbSheet, the window in which a zone is bought and its neighbour moves in) comes first. It does not
    -- open over a window or while a thing is being put down. The recipes open at the cooking counter by day.
    if A.v2() and not A.guideOn() then row[#row + 1] = { "hudnb", "수첩", false, function() if not V.sheet and not V.place and not V.panel then A.nbSheet() end end } end
    -- 2026-12-09 (user: "수첩 옆에 건설 버튼도 추가해줘"): the build window (the workshop's 건설 button opens the same one;
    -- A.buildSheet says so itself at night or before the workshop is mended), on the tab it was left on
    local calm = function() return not V.sheet and not V.place and not V.panel end
    if A.v2() and not A.guideOn() then row[#row + 1] = { "hudbuild", "건설", false, function() if not V.sheet and not V.place and not V.panel then A.buildSheet(V.tab or 1) end end } end
    -- 2026-12-24 (user: "새게임 시작할때 나오는 상점을 인게임에서도 접속가능하게 메뉴를 오른쪽에 추가해줘"): the character screen (A.openWard)
    if A.v2() and not A.guideOn() then row[#row + 1] = { "ci_hat_straw", "옷장", false, function() if calm() then A.openWard() end end } end
    -- 2026-12-24 (user: "출석 보상 시스템을 만들어줘"): a red dot while today's present waits
    if A.v2() and not A.guideOn() then row[#row + 1] = { "u_att", "출석", false, function() if calm() then V.letter = nil; A.attSheet() end end, nil, A.attCan() } end
    -- 2026-12-02 (user: "\"소리 끔\" 옵션이 표시되는 대신 환경설정 창을 열어 거기에서 BGM, 효과음 등의 설정"): 설정 opens the
    -- settings window
    if A.feat("Settings") then row[#row + 1] = { "hudset", "설정", false, A.settingsSheet } end
    local sp = S.cheat and S.cheat.speed or 1
    if A.cheatsShown() then row[#row + 1] = { "hudcheat", "치트", sp ~= 1, A.cheatSheet, sp ~= 1 and (sp == 0 and "정지" or (sp .. "x")) or nil } end
    -- the chat window opens and closes with this speech bubble (2026-12-02 user), only in 같이하기
    if V.gm == "multi" and A.feat("Chat") then row[#row + 1] = { "chat", "채팅", V.chatWant == true, function() V.chatWant = not V.chatWant end } end
    -- 2026-12-13 later (user: "수첩, 건설 등의 아이콘은 오른쪽 상단 재미스미스 UI 아래에 배치해줘"): a column under the
    -- engine's menu button in the top right corner (its centre about W - 52, its foot about y 92), a name under each
    local rx = W - 52
    V.hudL = W - 16 - 192 - 4   -- the bottom right now holds 영업 시작 only
    if not V.place then
        -- 2026-12-24 (user: "오른쪽 메뉴 아이콘을 다같이 바꾸고싶어"): the pictures are one set made on Tripo
        -- (output/tools/sprites/tripo_menu_icons.ps1). The column ends above 영업 시작: more than five icons stand closer
        -- (2026-12-24 later, user: "오른쪽 메뉴 패널들 크기가 너무 커 좀 더 작게 · 가장 아웃라인에 그림자 효과 더": 90 -> 72 a step; under each
        -- icon and its name a soft shadow in three steps along the outline)
        local st = min(72, floor((H - 84 - 104) / max(1, #row))); local k = st / 90
        for i, r in ipairs(row) do
            -- (same day, user: "오른쪽 아이콘의 크기를 조금 늘려줘": 50 -> 62 px, names 15 -> 17)
            local x, y = rx - 4, 104 + 34 * k + (i - 1) * st
            local s = (r[1] == "ci_hat_straw" and 76 or 66) * k * (A.held(x - 36, y - 34 * k, 72) and .9 or 1)
            if r[3] then G.circ(x, y, 34 * k, "#ffd84a") end
            for q = 3, 1, -1 do G.spr(r[1], x, y + 1.5 + q, s * (1 + .035 * q), false, 0, .17, "#0d140c") end
            G.spr(r[1], x, y, s)
            G.pill(x - 28, y + 28 * k + 2, 56, 25 * k, "#0d140c59"); G.pill(x - 26, y + 28 * k, 52, 24 * k, "#22382cf0"); G.text(r[2], x, y + 40 * k, 14.5, "#ffffff", "center", 56)
            if r[6] then local b = 9 + sin(now * 5); G.circ(x + 25 * k, y - 25 * k, b + 2, "#ffffff"); G.circ(x + 25 * k, y - 25 * k, b, "#e0452a") end
            -- the speed of time, when it is not the usual one (left of its icon)
            if r[5] then G.pill(x - 94, y - 11, 48, 22, "#54308c"); G.text(r[5], x - 70, y, 14, "#ffffff", "center", 48) end
            V.buttons[#V.buttons + 1] = { x = x - 36, y = y - 34 * k, w = 72, h = st, on = true, layer = 0, fn = r[4], hud = r[1] }
            A.hudBox(x - 36, y - 34 * k, 72, st)
        end
    end
    if not V.sheet and not V.place then
        -- in the guide the button is off unless opening is the step, and reads "close" at the step that closes the shift
        local canClose = S.open and not S.closing and ((A.guideOn() and A.pass("close")) or (A.v2() and not A.guideOn()))
        local label = S.open and (S.closing and "마감 중" or (canClose and "영업 마감" or "영업 중")) or "영업 시작"
        G.button(W - 16 - 192, H - 18 - 58, 192, 58, label, A.toggleOpen, S.open or A.pass("open"), "ember", 0, 24)
        A.hudBox(W - 16 - 192, H - 18 - 58, 192, 58)
        -- (the 나무 베기 and 건설 buttons that stood here moved into the workshop's sheet, 2026-11-29: A.shopSheetV2)
        -- (the recipes' icon that stood here is in the row of round icons at the top since 2026-12-09)
    end
    V.hudRects = V.hudNew
end
-- drawer (2026-12-13, the compact HUD): the build window stands at the right as a drawer (600 wide, from y 110 down to
-- the foot, the top right corner kept clear for the engine's menu), the camp seen beside it, no veil; pair: two cards
-- side by side (each a row: name, small, buttons at its foot)
-- the height of each item of a sheet and the sheet's own (before it is shrunk to fit the screen)
-- 2026-12-13 (user: "이러한 UI 전부 컴팩트하게 만들어줘. 위쪽에 제목과 설명은 가운데 정렬로 하고, 버튼에 빈공간은 최대한
-- 없애줘"): every window is narrower (560; 680 for one that draws itself or the cheats, 600 for the build drawer), its
-- rows and gaps lower, the title and the words at its top centred, and its big buttons as wide as their words, side by
-- side when they follow each other (a run of btn items shares one line: the ones after the first take no height)
function A.sheetW(sh)
    if sh.light then return 470 end
    if sh.drawer then return 600 end
    if sh.cheat then return 680 end
    if sh.att and sh.wide or sh.orn then return 880 end   -- the attendance garland, its charms
    if sh.nbBook then return 1000 end   -- the neighbour notebook (2026-12-15: order strip, portrait card and map)
    for _, it in ipairs(sh.items) do if it.draw then return 680 end end
    return 560
end
function A.sheetHeights(sh)
    local w, pad = A.sheetW(sh), 16
    local hs, total = {}, pad * 2 + 38
    for i, it in ipairs(sh.items) do
        local h
        -- h: a height of its own (the build window keeps one size, 2026-11-29); blank: an empty place of that height
        if it.h then h = it.h elseif it.p then h = max(1, ceil(ulen(it.p) * 15.5 / (w - 2 * pad))) * 21 + 4 elseif it.row then h = it.small and 50 or 42
        elseif it.btn and i > 1 and sh.items[i - 1].btn and not sh.items[i - 1].h then h = 0 else h = 44 end
        hs[i] = h; total = total + h + (h > 0 and 6 or 0)
    end
    return hs, total
end
-- 2026-12-13 (user: "수첩 / 건설 / 설정 / 치트 ui를 각자 특징이 있게 ui를 만들어줘"): each of the four windows has a
-- look of its own (V.sheet.theme); the others keep the plain brown frame. Returns the colour of the window's words.
--   nb (이웃 수첩): a green cloth notebook, ruled paper with a red margin, rings along the top, a ribbon bookmark
--   build (건설): a frame of wooden planks with nails, a blue blueprint band behind the title, the hammer
--   set (환경설정): a calm teal card with the gear as a badge on its top edge
--   cheat (치트): a dark violet panel, a yellow and black caution band, the lightning
-- the drawn plank with the window's title: kept whole at both ends, stretched in the middle
function A.plank(name, badge, title, x, y, w, pad, f, ts, col)
    local ph = 78 * max(.86, f); local cy = y + (pad + 12) * f - 12
    G.s3(name, x - 22, cy - ph / 2 + 5, w + 44, ph, .14, .14, "#000000", .22)
    G.s3(name, x - 22, cy - ph / 2, w + 44, ph, .14, .14)
    G.spr(badge, x + 30, cy - 2, ph * .92)
    G.outlined(title, x + w / 2, cy, ts * 1.12, col)
    local bx = x + w - 34
    G.circ(bx, cy + 2, 18, "#00000040"); G.circ(bx, cy, 18, "#fff3d6"); G.circ(bx, cy, 15, "#d9604a"); G.text("×", bx, cy - 1, 24, "#ffffff", "center")
    V.buttons[#V.buttons + 1] = { x = bx - 24, y = cy - 24, w = 48, h = 48, fn = A.closeSheet, on = true, layer = 1 }
end
-- a row of tabs across the window (item.tabs): 1 the big ones, 2 the smaller kind under them. dark: on the cheat's card
function A.tabRow(it, x, cy, w, h, f, dark)
    local n = #it.btns; local big = it.tabs == 1; local gap = big and 6 or 8
    if big then G.rr(x, cy, w, h, dark and "#1f1740" or "#dcc79a"); x = x + 4; cy = cy + 4; w = w - 8; h = h - 8 end
    local bw = big and (w - (n - 1) * gap) / n or min(150, (w - (n - 1) * gap) / n)
    local bx = big and x or x + (w - (n * bw + (n - 1) * gap)) / 2
    for _, b in ipairs(it.btns) do
        local on = b[4] == "ember"; local dn = A.held(bx, cy, bw) and 2 or 0
        if on then
            G.rr(bx, cy + 3, bw, h - 3, dark and "#b98a18" or "#b55f1e"); G.rr(bx, cy + dn, bw, h - 3, dark and "#ffd257" or "#ef9040")
            if big then G.pill(bx + 10, cy + 3 + dn, bw - 20, 4, "#ffffff59") end
        elseif not big then G.pill(bx, cy + 1, bw, h - 3, dark and "#4b3a80" or "#efe0bd") end
        G.text(b[1], bx + bw / 2, cy + (h - 3) / 2 + dn, (big and 18 or 15.5) * max(.85, f), on and (dark and "#3a2a08" or "#ffffff") or (dark and "#cfc2f5" or "#7a5a34"), "center", bw - 6)
        V.buttons[#V.buttons + 1] = { x = bx, y = cy - 2, w = bw, h = h + 4, label = b[1], fn = b[2], on = b[3] ~= false, layer = 1 }
        bx = bx + bw + gap
    end
end
function A.sheetFrame(sh, x, y, w, hgt, pad, f)
    local th = sh.theme
    local ty = y + (pad + 18) * f; local ts = 24 * max(.8, f)
    if th == "nb" then
        G.rrs(x - 7, y - 7, w + 14, hgt + 18, "#2f5a3d", 26); G.rrs(x, y, w, hgt, "#fffaf0", 18)
        for ly = y + 64 * f, y + hgt - 10, 26 * f do G.rect(x + 10, ly, w - 20, 1.5, "#e4d8bf") end
        G.rect(x + 34, y + 54 * f, 2, hgt - 62 * f, "#e8a0a0")
        for i = 0, 9 do local rx = x + 40 + i * (w - 80) / 9; G.circ(rx, y + 2, 9, "#6b6b6b"); G.circ(rx, y + 2, 5, "#2f5a3d") end
        if sh.nbBook then
            -- the wide notebook: the title at the left, how far the village has come in a pill, a round close button
            G.spr("hudnb", x + pad + 22, ty, 42)
            G.text(sh.title, x + pad + 50, ty, ts * 1.1, "#2f5a3d", "left", 300)
            local ui, got, n = (S.ui and S.ui.nb) or {}, 0, #(C.nbOrder or {})
            for _, id in ipairs(C.nbOrder or {}) do if ui[id] and ui[id].home then got = got + 1 end end
            local msg = "이웃 " .. got .. " / " .. n .. " · 가진 돈 " .. S.coins .. " G · 최고 평점 " .. (S.repBest or 0)
            local pw = ulen(msg) * 8.6 + 36
            G.pill(x + w - 74 - pw, ty - 17, pw, 34, "#2f5a3d"); G.text(msg, x + w - 74 - pw / 2, ty, 15, "#ffffff", "center", pw - 10)
            G.rect(x + w - 49, y - 7, 18, 20, "#d65a4a"); G.shape("tri", x + w - 40, y + 13, 18, 10, "#fffaf0", 180)
            G.circ(x + w - 40, ty + 2, 19, "#efe4cc"); G.text("×", x + w - 40, ty, 26, "#3a2718", "center")
            V.buttons[#V.buttons + 1] = { x = x + w - 62, y = ty - 20, w = 44, h = 44, fn = A.closeSheet, on = true, layer = 1 }
            return "#3a2718"
        end
        G.rect(x + w - 64, y - 7, 18, 44 * f, "#d65a4a"); G.shape("tri", x + w - 55, y + 37 * f, 18, 12, "#fffaf0", 180)
        G.spr("hudnb", x + pad + 20, ty, 40)
        G.text(sh.title, x + w / 2, ty, ts, "#2f5a3d", "center", w - 2 * pad)
        return "#3a2718"
    elseif th == "build" then
        -- 2026-12-24 (user: "건설 내부 상단 탭 ui도 디자인 개선 필요"): the title stands on a drawn blueprint plank (Tripo) laid over the top
        -- edge, the tools badge at its left, a round close button at its right; the frame is one soft wooden rim, no drawn lines
        G.rrs(x - 12, y - 4, w + 24, hgt + 22, "#00000040", 28)
        G.rrs(x - 9, y - 8, w + 18, hgt + 20, "#6b3f1c", 26); G.rrs(x - 6, y - 6, w + 12, hgt + 13, "#a86a34", 23); G.rrs(x - 1, y - 1, w + 2, hgt + 2, "#7a4a22", 18)
        G.rrs(x, y, w, hgt, "#f6ead0", 17)
        A.plank("u_blue", "u_tools", sh.title, x, y, w, pad, f, ts, "#ffffff")
        return "#3a2718"
    elseif th == "recipe" then
        -- (2026-12-15 user: "레시피 ... 너무 책같아 요리 레시피처럼"): a kitchen recipe card, a red gingham band with the title
        -- on a white label, the recipe card icon, a wooden frame like the counter's
        G.rrs(x - 7, y - 7, w + 14, hgt + 18, "#a8703a", 24); G.rrs(x, y, w, hgt, "#fffaf0", 18)
        local bh, n = (pad + 26) * f, floor((w - 16) / 28)
        for i = 0, n - 1 do for j = 0, 1 do G.rect(x + 8 + i * 28, y + 8 + j * bh / 2, 28, bh / 2, ((i + j) % 2 == 0) and "#e0452a" or "#ffffff") end end
        G.rrs(x + w / 2 - 120, y + 8 + bh / 2 - 22, 240, 44, "#fffaf0", 14)
        G.circ(x + pad + 26, y + 8 + bh / 2, 30, "#ffffff"); G.spr("recipebook", x + pad + 26, y + 8 + bh / 2, 52)
        G.text(sh.title, x + w / 2, y + 8 + bh / 2, ts, "#a8392a", "center", 230)
        return "#3a2718"
    elseif th == "set" then
        G.rrs(x - 5, y - 5, w + 10, hgt + 14, "#3f7f7a", 28); G.rrs(x, y, w, hgt, "#eef6f3", 24)
        G.circ(x + w / 2, y - 4, 30, "#3f7f7a"); G.spr("hudset", x + w / 2, y - 4, 50)
        G.text(sh.title, x + w / 2, ty + 8 * f, ts, "#2c5b57", "center", w - 2 * pad)
        return "#2c4a47"
    elseif th == "cheat" then
        -- 2026-12-24 (user: "치트 내부 ui도 디자인 개선 필요"): a night plank with the lightning badge, a deep violet card with a lit rim
        G.rrs(x - 12, y - 4, w + 24, hgt + 22, "#00000040", 28)
        G.rrs(x - 8, y - 7, w + 16, hgt + 18, "#1d1536", 26); G.rrs(x - 5, y - 5, w + 10, hgt + 11, "#6d55b8", 23); G.rrs(x - 2, y - 2, w + 4, hgt + 4, "#2a1f4c", 20)
        G.rrs(x, y, w, hgt, "#3a2c66", 18); G.rrs(x + 8, y + 40 * f, w - 16, hgt - 48 * f, "#30245a", 14)
        A.plank("u_night", "u_bolt", sh.title, x, y, w, pad, f, ts, "#ffe9a0")
        return "#e9e0ff"
    end
    G.rrs(x - 5, y - 5, w + 10, hgt + 14, "#5a3a22", 26); G.rrs(x, y, w, hgt, "#fff3d6", 22)
    G.text(sh.title, x + w / 2, ty, ts, "#3a2718", "center", w - 2 * pad)
    return "#3a2718"
end
function A.drawSheet()
    local sh = V.sheet; local w, pad = A.sheetW(sh), 16
    local hs, total = A.sheetHeights(sh)
    local f = min(1, (sh.drawer and (H - 14 - 110) or 660) / total)
    local hgt = total * f; local x, y = W / 2 - w / 2, H / 2 - hgt / 2
    if sh.drawer then x, y = W - 16 - w, 110 else G.rect(0, 0, W, H, "#0006") end
    local pc = A.sheetFrame(sh, x, y, w, hgt, pad, f)
    local cy = y + (pad + 38) * f
    local top = true   -- still among the words at the top (they are centred)
    for i, it in ipairs(sh.items) do
        local h = hs[i] * f
        if not it.p then top = false end
        if it.blank then
        elseif it.pair then
            local cw = (w - 2 * pad - 10) / 2
            for j = 1, 2 do
                local r = it.pair[j]; local qx = x + pad + (j - 1) * (cw + 10)
                if r and not r.blank then
                    G.rr(qx, cy, cw, h, "#ffffff")
                    -- img: the thing's picture at the left of the card (the build window, 2026-12-13)
                    local tx, tw2 = qx + 12, cw - 24
                    if r.img then
                        local s2 = h - 14; G.circ(qx + 8 + s2 / 2, cy + h / 2, s2 / 2, "#f6ead0"); G.spr(r.img, qx + 8 + s2 / 2, cy + h / 2, s2 * .96, false, 0, r.dim and .35 or 1)
                        tx = qx + 16 + s2; tw2 = cw - 28 - s2
                    end
                    if r.small then
                        G.text(r.row, tx, cy + 20 * f, 17 * max(.85, f), "#3a2718", "left", tw2)
                        G.text(r.small, tx, cy + 50 * f, 13 * max(.9, f), "#8a6540", "left", tw2, 36 * f)
                    else G.text(r.row, tx, cy + h / 2, 16 * max(.85, f), "#3a2718", "left", tw2, h - 10) end
                    local bx = qx + cw - 10
                    for k = #(r.btns or {}), 1, -1 do
                        local b = r.btns[k]; local bw = max(64, ulen(b[1]) * 13 + 22)
                        bx = bx - bw; G.button(bx, cy + h - 40 * f, bw, 30 * f, b[1], b[2], b[3], b[4], 1, 15 * max(.85, f)); bx = bx - 8
                    end
                end
            end
        elseif it.draw then it.draw(x + pad, cy, w - 2 * pad, h, f)   -- an item that draws itself (the neighbour book's card and map)
        elseif it.p then G.text(it.p, top and (x + w / 2) or (x + pad), cy + h / 2, 15 * max(.85, f), pc, top and "center" or "left", w - 2 * pad, h)
        elseif it.tabs then A.tabRow(it, x + pad, cy, w - 2 * pad, h, f, sh.theme == "cheat")
        elseif it.row then
            local cheat = sh.theme == "cheat"
            if cheat then G.rr(x + pad, cy + 2, w - 2 * pad, h, "#1f1740"); G.rr(x + pad, cy, w - 2 * pad, h - 1, "#efe8ff"); G.pill(x + pad + 7, cy + h * .22, 5, h * .54, "#ffc93c")
            else G.rr(x + pad, cy, w - 2 * pad, h, it.bg or "#f6e2b3") end
            if it.right then G.text(it.right, x + w - pad - 14, cy + h / 2, 17 * max(.85, f), "#3a2718", "right", 160) end
            local bx = x + w - pad - 8
            for j = #(it.btns or {}), 1, -1 do
                local b = it.btns[j]; local bw = max(64, ulen(b[1]) * 13 + 22)
                bx = bx - bw; G.button(bx, cy + h / 2 - 17 * f, bw, 30 * f, b[1], b[2], b[3], b[4], 1, 16 * max(.85, f)); bx = bx - 6
            end
            if it.check then G.shape("check", x + w - pad - 30, cy + h / 2, 28, 28, "#5fae3f") end
            if it.star then G.spr("gstar", x + w - pad - 30, cy + h / 2, 36) end
            -- icon: a dish's picture at the left of its row (the recipes and the counter, 2026-11-29); dim: not open yet;
            -- item: an ingredient's (what the peddler buys, 2026-12-28)
            local tx = x + pad + (cheat and 22 or 12)
            if it.icon or it.item then
                local s2 = min(42, h - 8); local ix = tx + s2 / 2
                G.alpha = it.dim and .4 or 1; G.circ(ix, cy + h / 2, s2 / 2 + 3, "#ffffff"); if it.item then G.icon(it.item, ix, cy + h / 2, s2) else G.dish(it.icon, ix, cy + h / 2, s2) end; G.alpha = 1
                tx = tx + s2 + 12
            end
            if it.small then
                G.text(it.row, tx, cy + h * .32, 17 * max(.85, f), "#3a2718", "left", 420); G.text(it.small, tx, cy + h * .7, 13 * max(.9, f), "#8a6540", "left", 440)
            else G.text(it.row, tx, cy + h / 2, 17 * max(.85, f), "#3a2718", "left", 520) end
        elseif h > 0 then
            -- a run of big buttons: one line, each as wide as its words, together in the middle
            local run, j = {}, i
            while sh.items[j] and sh.items[j].btn and (j == i or (hs[j] == 0)) do run[#run + 1] = sh.items[j]; j = j + 1 end
            local ws, sum = {}, 0
            for k, b in ipairs(run) do ws[k] = max(150, ulen(b.btn) * 18 + 48); sum = sum + ws[k] end
            local room = w - 2 * pad - (#run - 1) * 10
            if sum > room then for k = 1, #run do ws[k] = ws[k] * room / sum end; sum = room end
            local bx = x + w / 2 - (sum + (#run - 1) * 10) / 2
            for k, b in ipairs(run) do
                G.button(bx, cy, ws[k], h - 6, b.btn, b.fn, b.enabled, b.ghost and "ghost" or nil, 1, 18 * max(.85, f)); bx = bx + ws[k] + 10
            end
        end
        if h > 0 then cy = cy + h + 6 * f end
    end
end
-- a table a guest ate at: tap it, the cat walks over, clears it and the money comes in
function A.cleanTable(i)
    if V.panel or V.sheet or A.onErrand() or V.lock or V.place then return end
    local t = S.tables[i]; if not t or not t.dirty then return end
    V.lock = true
    A.walkTo(t.x + .06, t.y - .02, function()
        A.send("Clean", { table = i }, function(r) V.lock = false; A.sayResult(r); if r.ok then A.tone(880, .12, "triangle") end end)
        A.home()
    end)
end
-- ---- table placement: a table being bought (i = 0) or moved (i = its number) follows the finger on the hall grid ----
function A.startPlace(i)
    local p = i == 0 and (C.tableStart[#S.tables + 1] or { x = .5, y = .64 }) or S.tables[i]
    local x, y = A.snap(p.x, p.y); V.place = { i = i, x = x, y = y }
end
function A.endPlace(ok)
    local p = V.place
    if not ok or p.pick then V.place = nil; A.say(p.i == 0 and "사지 않았어요" or "그대로 뒀어요"); return end
    if not A.placeOk(p.x, p.y, p.i) then A.say("다른 테이블과 너무 가까워요"); return end
    V.place = nil
    if p.i == 0 then A.send("BuyTable", { x = p.x, y = p.y }, A.sayResult) else A.send("MoveTable", { table = p.i, x = p.x, y = p.y }, A.sayResult) end
end
function A.placePointer(kind, x, y)
    if V.place.v2 then return A.putPointer(kind, x, y) end
    local p = V.place; local bx = W - 92
    local rb = (hypot(x - (bx - 113), y - (H - 66)) < 48 and "no") or (not p.pick and hypot(x - bx, y - (H - 66)) < 54 and "ok") or nil
    if kind == "up" then
        local was = p.rb; p.rb = nil; p.down = false
        if was and was == rb then A.endPlace(rb == "ok") end
        return
    end
    if kind == "down" then
        p.rb = rb; if rb then return end
        if p.pick then
            for i, t in ipairs(S.tables) do
                local tx, ty = A.tableAt(t)
                if hypot(x - tx, y - (ty + 10)) < 80 then
                    if t.dirty then A.say("먼저 자리를 치워요") else A.startPlace(i) end
                    return
                end
            end
            return
        end
        p.down = true
    end
    if p.pick or not p.down or y > H - 130 then return end
    local lx, ly = A.landAt(x, y)
    if lx then p.x, p.y = A.snap(lx, ly) end
end
function A.drawPlace()
    local p = V.place; if not p then return end
    if p.v2 then return A.putDraw() end
    local bx = W - 92; local g = C.grid
    if not p.pick then
        local off = R3 and 0 or 20
        for c = 0, g.cols do local gx = g.x0 + (c - .5) * g.dx; local x1, y1 = A.px(gx, g.y0 - .5 * g.dy); local x2, y2 = A.px(gx, g.y0 + (g.rows - .5) * g.dy); G.line(x1, y1 + off, x2, y2 + off, "#ffffff66", 2) end
        for r = 0, g.rows do local gy = g.y0 + (r - .5) * g.dy; local x1, y1 = A.px(g.x0 - .5 * g.dx, gy); local x2, y2 = A.px(g.x0 + (g.cols - .5) * g.dx, gy); G.line(x1, y1 + off, x2, y2 + off, "#ffffff66", 2) end
        local ok = A.placeOk(p.x, p.y, p.i); local x, y = A.px(p.x, p.y)
        G.ell(x, y + off, 92, 46, ok and "#5fe07a99" or "#ff6a5a99"); if not R3 then G.spr("p_table", x, y + 8, 150, false, 0, .8) end
        G.circ(bx, H - 66, 46, ok and "#3fae3f" or "#9aa79a"); G.shape("check", bx, H - 66, 54, 54, "#ffffff")
    end
    G.circ(bx - 113, H - 66, 40, "#e0452a"); G.line(bx - 127, H - 80, bx - 99, H - 52, "#ffffff", 9); G.line(bx - 99, H - 80, bx - 127, H - 52, "#ffffff", 9)
    G.pill(W / 2 - 250, 72, 500, 40, "#22382cee")
    G.text(p.pick and "옮길 테이블을 눌러요" or (p.i == 0 and ("놓을 자리를 고르고 초록 버튼 · " .. (C.tableCost[#S.tables + 1] or 0) .. " G") or "옮길 자리를 고르고 초록 버튼"), W / 2, 93, 20, "#fff3d6", "center", 500)
end
-- ---- first-run guide: the server keeps the step (FMRules tutSteps); here are its wording and where the arrow points ----
local TUT = { "조개 아이콘을 눌러 조개를 모아요", "영업 시작을 눌러 손님을 받아요", "조리대를 눌러 조개 수프를 만들어요", "기다리는 손님의 말풍선을 눌러 갖다줘요",
    "손님이 떠난 자리를 눌러 치우면 돈을 받아요", "영업 마감을 눌러 오늘 영업을 끝내요", "생선 아이콘을 눌러 작살을 사요 · 20 G", "작살로 물고기를 잡아요",
    "도끼와 곡괭이를 사서 나무 3개, 돌 2개를 모아요", "목공소를 눌러 고쳐요", "목공소에서 테이블을 사서 놓아요 · 30 G" }
function A.guideAt(step)
    if A.v2() then
        -- 2026-11-29: clams, the night (open, cook, serve, clean, close), the two tools at their spots, wood and stone, then
        -- the workshop for the mending and for the free second table (the arrow pointed at the build button that is gone)
        if step == 1 then return .875, .64 elseif step == 2 or step == 6 then return .915, .9 elseif step == 3 then return .58, .25
        elseif step == 4 then for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" then return v.x + .04, v.y - .1 end end
        elseif step == 5 then for _, t in ipairs(S.tables) do if t.dirty then return t.x, t.y - .06 end end
        elseif step >= 7 and V.gm == "multi" then return .198, .2   -- the co-op guide ends at the workshop (second table)
        elseif step == 7 then return .198, .2   -- the two tools are bought at the workshop (2026-12-13)
        elseif step == 8 then if S.inv.wood < C.fix.wood then return .06, .3 end; return .845, .76
        elseif step == 9 or step == 10 then return .198, .2 end
        return nil
    end
    if step == 1 then return .875, .64 elseif step == 2 or step == 6 then return .915, .9 elseif step == 3 then return .58, .25
    elseif step == 4 then for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" then return v.x + .04, v.y - .1 end end
    elseif step == 5 then for _, t in ipairs(S.tables) do if t.dirty then return t.x, t.y - .06 end end
    elseif step == 7 or step == 8 then return .86, .42
    elseif step == 9 then if S.inv.wood < C.fix.wood then return .06, .3 end; return .845, .76
    elseif step == 10 or step == 11 then return .198, .2 end
end
-- Skipping the guide is confirmed first. What the camp has so far (gold, tools) is kept; the guide's fixed pay and big
-- gatherings are not given any more (FMRules SkipGuide, 2026-11-29).
function A.skipSheet()
    local none = {}
    if A.v2() then for _, t in ipairs(C.toolOrder) do if not S.had[t] then none[#none + 1] = C.tools[t].name end end end
    A.openSheet("가이드를 건너뛸까요?", {
        { p = "지금 " .. (S.tut + 1) .. " / " .. C.tutSteps .. "단계예요. 건너뛰면 가이드는 다시 나오지 않고, 모든 행동을 바로 할 수 있어요." },
        { p = "지금까지 번 돈과 산 도구는 그대로 남아요. 가이드의 고정 보상과 넉넉한 채집량은 더는 받을 수 없어요." .. (#none > 0 and (" 아직 없는 도구(" .. table.concat(none, "·") .. ")는 목공소에서 사요.") or "") },
        { btn = "건너뛰기", fn = function() A.send("SkipGuide", {}, function(r) A.closeSheet(); A.sayResult(r) end) end },
        { btn = "계속 따라 하기", fn = A.closeSheet, ghost = true } })
end
function A.drawGuide()
    if not A.guideOn() or V.place or V.sheet then return end
    local step = S.tut + 1; local bob = sin(now * 7) * 8
    -- The guide is a rounded cream card under the purse, in the look of the other HUD pills (user request 2026-11-14,
    -- approved on the prototype first): a step badge, then the goal wrapped by words.
    -- A Korean letter counts as one width, an ASCII one as about half; 14 widths fit a line at this size.
    -- 2026-12-13 (user: "오른쪽 상단에는 다른 UI가 있기 때문에 뭐가 있으면 안돼 · 가이드 UI는 너무 길게하지 마"): the card moved
    -- from the top right to the left, under the status chip, and turned dark like the prototype's; it stays narrow.
    -- (same day, user: "가이드 UI는 골드 옆에 노출하게 하고, 움직이게 하지마", then "가이드는 별점 아래에"): under the
    -- status chip, always in the same place (it never steps aside)
    local bx, by, bw = 16, 76, 262
    local lines = A.guideLines(step)
    local bh = 50 + #lines * 22
    -- 2026-12-24: a new goal hops in, and the otter who shows the way looks over the card's edge and nods
    if V.guideStep ~= step then V.guideStep = step; V.guidePop = now end
    local pa = now - (V.guidePop or -9)
    if pa < .6 then by = by - sin(pa / .6 * pi) * 10; G.rrs(bx - 4, by - 4, bw + 8, bh + 8, "#ffd257", 23) end
    G.spr("intro_stk_otter", bx + bw + 24, by + bh - 34 + sin(now * 2.4) * 2, 74, true, sin(now * 1.8) * 4)
    G.rrs(bx, by, bw, bh, "#22382c", 20)   -- opaque: G.rrs overlaps its parts
    G.pill(bx + 10, by + 10, 112, 26, "#e8873a"); G.text("가이드 " .. step .. " / " .. C.tutSteps, bx + 66, by + 23, 15, "#ffffff", "center", 112)
    G.button(bx + bw - 94, by + 9, 84, 24, "건너뛰기", A.skipSheet, true, "ghost", 0, 14)
    for i, l in ipairs(lines) do G.text(l, bx + 14, by + 30 + i * 22, 16, "#fff3d6", "left", bw - 28) end
    V.guideB = by + bh
end
-- the goal's words wrapped for the guide card (a Korean letter counts as one width, an ASCII one as about half; 14 a line)
function A.guideLines(step)
    local lines, cur, curW = {}, "", 0
    for word in ((A.v2() and C.tutText or TUT)[step] or ""):gmatch("%S+") do
        local _, ascii = word:gsub("[\1-\127]", ""); local w = ulen(word) - ascii * .45
        if cur ~= "" and curW + .5 + w > 14 then lines[#lines + 1] = cur; cur = word; curW = w
        else cur = cur == "" and word or (cur .. " " .. word); curW = curW + (curW > 0 and .5 or 0) + w end
    end
    if cur ~= "" then lines[#lines + 1] = cur end
    return lines
end
-- 2026-12-13 (user: "화면 상의 항상 표시되는 ui는 priority가 가장 높아. 즉, 게임 월드에 보여지는 화살표가 화면 ui에 가려지면
-- 안돼"): the guide's arrow belongs to the world. It is drawn before the HUD (A.drawMap calls this just before it), so the
-- screen UI always lies over it, and it is put where no screen UI stands: above the target pointing down if that place is
-- clear, else below it pointing up, else at its left or right pointing across. The UI's boxes are the ones the HUD
-- drew in the frame before (V.hudRects) and the guide card.
function A.drawGuideArrow()
    if not A.guideOn() or V.place or V.sheet then V.guidePan = nil; return end
    local step = S.tut + 1
    local ax, ay = A.guideAt(step); if not ax then V.guidePan = nil; return end
    local gx, gy = ax * W, ay * H
    -- (the V2 guide has the same night steps as the first one since 2026-11-29)
    local onButton, onGuest = (step == 2 or step == 6), step == 4
    if R3 and not onButton then gx, gy = A.px(ax, ay, onGuest and 2.9 or 1.8) end
    local boxes = { { 16, 76, 326, 50 + #A.guideLines(step) * 22 } }
    for _, r in ipairs(V.hudRects or {}) do boxes[#boxes + 1] = r end
    local function clear(x, y)
        if x < 36 or x > W - 36 or y < 36 or y > H - 36 then return false end
        for _, r in ipairs(boxes) do
            if x + 40 > r[1] and x - 40 < r[1] + r[3] and y + 40 > r[2] and y - 40 < r[2] + r[4] then return false end
        end
        return true
    end
    -- {direction (G.arrow: 0 left, 1 right, 2 up, 3 down), where it stands from the target, the way it bobs}
    local ways = { { 3, 0, -70, 0, 1 }, { 2, 0, 70, 0, -1 }, { 1, -74, 0, 1, 0 }, { 0, 74, 0, -1, 0 } }
    -- no clear place beside the target (it is under the screen UI or off the screen): the camera eases over to it
    -- (V.guidePan, the frame tick); the arrow shows once the target stands where it is clear
    local pick, far
    for _, w in ipairs(ways) do if clear(gx + w[2], gy + w[3]) then pick = w; break end end
    -- (the target itself too must stand clear of the screen UI, 60 px round it)
    local free = gx > 60 and gx < W - 60 and gy > 60 and gy < H - 60
    for _, r in ipairs(boxes) do if gx + 60 > r[1] and gx - 60 < r[1] + r[3] and gy + 60 > r[2] and gy - 60 < r[2] + r[4] then free = false end end
    V.guidePan = (R3 and not onButton and not (pick and free)) and { ax, ay } or nil
    if not pick then return end
    far = 1
    local bob = sin(now * 7) * 8
    local x, y = gx + pick[2] * far + pick[4] * bob, gy + pick[3] * far + pick[5] * bob
    -- 2026-12-24 (user: "가이드에서 노출되는 화살표도 기존의 게임 ui와 비슷한 느낌으로"): an arrow with a white sticker line and a soft shadow, a
    -- small stretch in its hop and a ripple on the ground under it when it points down. 2026-12-28 (user: "가이드 화살표를 좀더 캐주얼하게 바꿔줘"): a plump round yellow one instead of the wooden one
    local rot = ({ 90, -90, 180, 0 })[pick[1] + 1]; local st = 1 + .05 * sin(now * 7 + 1.2)
    if pick[1] == 3 and R3 and not onButton then local k = (now * .9) % 1; G.alpha = (1 - k) * .8; G.ringE(gx, gy + 6, 16 + 26 * k, 8 + 13 * k, "#ffe9a8"); G.alpha = 1 end
    G.spr("u_arrow", x + 3, y + 6, 88 * st, false, rot, .28, "#000000"); G.spr("u_arrow", x, y, 88 * st, false, rot)
end
-- a box of screen UI the HUD draws this frame (the guide's arrow keeps out of them the next frame)
-- ---- what comes into the store shows at its foot of the screen (2026-12-25, user: "이웃이 일하고 재료를 줄때 왼쪽 하단에 재료 추가된 효과도
-- 추가해줘"): an ingredient a neighbour has gathered flies from the neighbour into its place in the bar, the number there goes up as it
-- lands, with a hop, a glow, stars and a green +1. Whatever else brings some (a game, a letter's present) hops there without the
-- flight. While a window, a game or a scene is up nothing is compared, so what came meanwhile hops when it closes. One that stands behind the
-- +N pill is shown in the bar for that time. ----
function A.gainSee()
    local g = V.gain
    if not g or V.entering then g = { seen = {}, help = {}, fl = {}, pop = {}, show = {} }; V.gain = g end
    if V.sheet or V.panel or V.sc or V.off then return g end
    local from = {}
    for id, nb in pairs(C.nb or {}) do
        local h, n, o = nb.help, (S.helped or {})[id] or 0, g.help[id]; g.help[id] = n
        if o and n > o and h and h.k == "gather" then for _, k in ipairs(h.items) do from[k] = id end end
    end
    for _, k in ipairs(C.items) do
        local n, o = S.inv[k] or 0, g.seen[k]; g.seen[k] = n
        if o and n > o then
            local p = from[k] and V.nbAt and V.nbAt["nbf" .. from[k]]; g.show[k] = now + 3.4
            if p then
                local x, y = A.px(p.x, p.y, 2)
                g.fl[#g.fl + 1] = { k = k, d = n - o, x = clamp(x, 40, W - 40), y = clamp(y, 90, H - 130), at = now }
            else g.pop[k] = { at = now, d = n - o } end
        end
    end
    return g
end
function A.gainCell(k, x, y)
    local g = V.gain; local n = S.inv[k] or 0; g.cell = g.cell or {}; g.cell[k] = { x, y, now }
    for _, f in ipairs(g.fl) do if f.k == k then n = n - f.d end end   -- (counted when it lands)
    local p = g.pop[k]; local e = p and now - p.at or 9
    if e > 1.6 then g.pop[k] = nil; G.icon(k, x, y, 36); G.text(tostring(max(0, n)), x + 21, y + 2, 19, "#5a3a22", "left", 40); return end
    local hop = e < .5 and sin(e / .5 * pi) or 0; local fade = clamp((1.6 - e) / .4, 0, 1)
    G.alpha = fade; G.shape("glow", x + 8, y, 84 + 26 * hop, 84 + 26 * hop, "#ffd76a", 0); G.alpha = 1
    if e < .6 then for i = 1, 7 do local a = i / 7 * 2 * pi + .4; local r = 16 + 44 * (e / .6); G.shape("star", x + cos(a) * r, y + sin(a) * r * .8, 15 * (1 - e / .6), 15 * (1 - e / .6), i % 2 == 0 and "#ffc93c" or "#fff6d0", e * 160) end end
    G.icon(k, x, y - 9 * hop, 36 * (1 + .4 * hop))
    G.text(tostring(max(0, n)), x + 21, y + 2, 19 + 4 * hop, "#2f8a2a", "left", 44)
    local up = 1 - (1 - clamp(e / .45, 0, 1)) ^ 2; local w = 34 + 11 * #tostring(p.d)
    G.alpha = fade; G.pill(x + 6 - w / 2, y - 52 - 16 * up, w, 28, "#4fae3a"); G.alpha = 1
    if fade > .3 then G.text("+" .. p.d, x + 6, y - 37 - 16 * up, 19, "#ffffff", "center", w) end
end
function A.gainFly()
    local g = V.gain
    for i = #g.fl, 1, -1 do
        local f = g.fl[i]; local c = g.cell and g.cell[f.k]; local t = (now - f.at) / .95
        if t >= 1 or not c then
            table.remove(g.fl, i); g.pop[f.k] = { at = now, d = f.d }; A.sfx("pluck", 1.25, .7); A.tone(784, .09, "triangle", .1)
        else
            -- it hops up out of the paws first, then falls in a bow into the bar
            local function at(u) u = clamp(u, 0, 1); local q = u * u * (3 - 2 * u); local mx, my = f.x + (c[1] - f.x) * .25, min(f.y, c[2]) - 90
                return (1 - q) ^ 2 * f.x + 2 * q * (1 - q) * mx + q * q * c[1], (1 - q) ^ 2 * f.y + 2 * q * (1 - q) * my + q * q * c[2] end
            for j = 5, 1, -1 do local x, y = at(t - j * .045); G.alpha = (6 - j) / 9; G.shape("glow", x, y, 40 - 4 * j, 40 - 4 * j, "#ffd76a", 0) end
            G.alpha = 1; local x, y = at(t); local s = 50 - 12 * t + 10 * sin(t * pi)
            G.shape("glow", x, y, s * 1.9, s * 1.9, "#ffe9a0", 0); G.icon(f.k, x, y, s)
        end
    end
end
function A.hudBox(x, y, w, h) local t = V.hudNew; if t then t[#t + 1] = { x, y, w, h } end end
-- ---- cheats: test tools behind the 치트 button (user request 2026-11-14, a port of the prototype's cheat drawer).
-- Whatever changes the camp goes to the server as a "Cheat" command (FMRules handlers.Cheat) or CheatSave / CheatLoad /
-- Reset (FMServer). The mini-game tools, fast walk, sound and the state read-out stay on this client.
-- FMRules C.cheats = false hides all of it and brings the sound button back. ----
local CHEAT_PAGES = { "시간·재화", "콘텐츠", "영업·채집", "미니게임", "기타" }
function A.cheatRefresh() if V.sheet and V.sheet.cheat then A.cheatSheet() end end
-- the cheats are for making the game: shown only in the Creator Editor (PlatformService.isEditor, read once it answers)
function A.isEditor()
    if V.editor == nil then
        local ok, v = pcall(function() local pf = this.serviceApi.platformService; return pf and pf.isEditor end)
        if ok and v ~= nil then V.editor = v == true end
    end
    return V.editor == true
end
-- 2026-12-02 (user: "실제 게임에서도 치트를 쓰고 싶긴 한데, 일반 사용자한텐 노출되게 하고 싶지 않아"): also in the real game
-- for the accounts the server lists (FMServer CHEAT_USERS: its snapshots carry "adm"). Nobody else sees the button, and
-- the server refuses their cheat commands anyway.
function A.cheatsShown() return C.cheats and (A.isEditor() or V.adm == true) and A.feat("Cheat") end
-- the features table (2026-12-02 user): Gameplay/Tables/Features.csv, On = 0 hides a feature's buttons. Read on this client
-- (docs: DataTableService.GetSheet -> found, sheet; GetIdList, GetRecord -> ok, row), once; a table or a row that cannot be
-- read leaves the feature on. A read that failed is tried again every second, ten times at most.
function A.feat(id)
    if not V.feats and (V.featTries or 0) < 10 and now >= (V.featAt or 0) then
        V.featTries = (V.featTries or 0) + 1; V.featAt = now + 1
        local ok, why = pcall(function()
            local found, sheet = this.serviceApi.dataTableService:GetSheet("Features")
            if not found or not sheet then return end
            local l, off = {}, {}
            for _, key in ipairs(sheet:GetIdList() or {}) do
                local okR, rec = sheet:GetRecord(key)
                local id2 = tostring(key):gsub("%s", "")
                if okR and rec then
                    local v = tostring(rec.On):gsub("%s", ""):lower()
                    l[id2] = not (v == "0" or v == "false" or v == "off")
                    if not l[id2] then off[#off + 1] = id2 end
                end
            end
            V.feats = l
            this.scriptObject:Log("[FM] FEATURES off: " .. (#off > 0 and table.concat(off, ", ") or "none"))
        end)
        if not ok then this.scriptObject:Log("[FM] FEATURES " .. tostring(why)) end
    end
    return not (V.feats and V.feats[id] == false)
end
function A.cheatSay(r) if r and r.say then A.say("치트 · " .. r.say) end; A.cheatRefresh() end
function A.cheatLocal(text) A.say("치트 · " .. text); A.cheatRefresh() end
function A.cheat(op, fields) local c = fields or {}; c.op = op; A.send("Cheat", c, A.cheatSay) end
-- the camp was replaced (start over / load): drop the cat's errand, an open panel and a table being placed
function A.cheatClean()
    A.netEnd(); V.panel = nil; V.place = nil; V.lock = false; V.settleShown = nil; V.gv = {}; V.out = nil; V.gain = nil
    cat.path = nil; cat.after = nil; cat.carry = false; cat.x = C.home.x; cat.y = C.home.y
end
function A.cheatBusy() return V.panel ~= nil or V.place ~= nil or cat.path ~= nil or V.lock == true end
function A.cheatSteps()
    if not CH.steps then
        CH.steps = {}
        for id in pairs(STEPS) do CH.steps[#CH.steps + 1] = id end
        table.sort(CH.steps)
    end
    return CH.steps
end
-- starts one mini-game step by itself for practice, at once: no title card, and a practice game already on the screen is
-- swapped for the new one (2026-11-15). A co-op step brings the virtual partner in.
function A.cheatPlay()
    if V.panel and V.panel.free then V.panel = nil end
    if A.cheatBusy() then A.cheatLocal("하던 일이나 미니게임을 먼저 끝내요"); return end
    local id = A.cheatSteps()[CH.step]; local st = STEPS[id]
    if KIND[st.kind].roles and not A.coop() then V.mode = "bot" end
    A.closeSheet()
    P.start({ id }, function(score) A.say(st.title .. " 연습 끝 · " .. floor(score + .5) .. "점") end)
    V.panel.free = true; V.panel.phase = "play"; V.panel.pt = now
end
-- ends the step being played with the given mark (the panel then goes on as if it had been played)
function A.cheatFinish(q)
    local p = V.panel
    if not p then A.cheatLocal("열린 미니게임이 없어요"); return end
    if p.phase == "result" then A.cheatLocal("이미 끝난 단계예요"); return end
    p.phase = "play"; p.marks = { { q = q, who = "me" } }; p.hits = max(p.hits, q >= 90 and 3 or (q >= 65 and 2 or 1))
    P.endStep(p); A.closeSheet(); A.say("치트 · 지금 단계를 " .. q .. "점으로 끝냈어요")
end
function A.cheatEnding()
    if A.cheatBusy() then A.cheatLocal("하던 일이나 미니게임을 먼저 끝내요"); return end
    -- the server is told too (FMRules cheats.ended): the ending counts as seen, so what it unlocks opens afterwards
    A.send("Cheat", { op = "ended" }, function(r) if r and r.ok then A.closeSheet(); A.startScene("mallow") else A.cheatSay(r) end end)
end
-- "마무리 엔딩": every neighbour moves in (FMRules cheats.trees), then the closing ending plays
function A.cheatFinale()
    if A.cheatBusy() then A.cheatLocal("하던 일이나 미니게임을 먼저 끝내요"); return end
    A.send("Cheat", { op = "trees" }, function(r) if r and r.ok then A.closeSheet(); A.startScene("fin") else A.cheatSay(r) end end)
end
function A.cheatSheet()
    local ch = S.cheat or {}; local sp = ch.speed or 1; local items = {}
    local function srv(op, fields) return function() A.cheat(op, fields) end end
    local function switch(label, value, fn) return { row = label, btns = { { value and "켬" or "끔", fn, true, value and "ember" or "ghost" } } } end
    local function flag(label, key) return switch(label, ch[key] == true, srv("flag", { key = key })) end
    local function add(it) items[#items + 1] = it end
    local tabs = {}
    for i, name in ipairs(CHEAT_PAGES) do tabs[i] = { name, function() CH.page = i; A.cheatSheet() end, true, i == CH.page and "ember" or "ghost" } end
    add({ row = "", tabs = 1, btns = tabs })
    if CH.page == 1 then
        local sb = {}
        for i, v in ipairs(C.cheatSpeeds) do sb[i] = { v == 0 and "정지" or (v .. "x"), srv("speed", { n = v }), true, v == sp and "ember" or nil } end
        add({ row = "속도", btns = sb })
        add({ row = "영업", btns = { { "+60초", srv("shift") }, { "지금 마감", srv("close") }, { "다음 날로", srv("day") } } })
        add({ row = "돈 " .. S.coins .. " G", btns = { { "+100 G", srv("coins", { n = 100 }) }, { "+1000 G", srv("coins", { n = 1000 }) }, { "비우기", srv("coins", { n = 0 }) } } })
        add({ row = "평점 " .. S.rep, btns = { { "+20", srv("rep") }, { "+500", function() A.cheat("rep", { n = 500 }) end } } })
        add({ row = "재료", btns = { { "요리 재료 +5", srv("mats") }, { "나무·돌 +10", srv("lumber") }, { "전부 99개", srv("invMax") }, { "비우기", srv("invClear") } } })
    elseif CH.page == 2 then
        local st = { { "자동", srv("star", { n = 0 }), true, S.stageFix == nil and "ember" or nil } }
        for n = 1, 5 do st[n + 1] = { n .. "단계", srv("star", { n = n }), true, S.stageFix == n and "ember" or nil } end
        add({ row = "단계 · 지금 " .. S.star .. " (이웃 수를 따라요)", btns = st })
        local bd = { { "목공소", srv("build", { id = "workshop" }), not S.builds.workshop } }
        for _, id in ipairs(C.blueprintOrder) do bd[#bd + 1] = { C.blueprints[id].name, srv("build", { id = id }), not S.builds[id] } end
        add({ row = "시설", btns = bd })
        add({ row = "설비", btns = { { "테이블 5개", srv("tables") }, { "도구 지급·강화", srv("tools") } } })
        add(flag("행상 매일 오기", "peddler"))
        if V.gm == "single" and not A.v2() then
            -- a Single camp in its first part: the cheat widens it first, then lays out the finished camp (FMRules cheats.pretty)
            add({ row = "숲·건설", btns = { { "다 지은 캠핑장", function() A.send("Cheat", { op = "pretty" }, function(r) A.cheatSay(r); if r.ok and r.look and R3 then R3.Look(r.look[1], r.look[2]); R3.Clamp() end end) end } } })
        end
        if A.v2() then
            -- the prototype's building cheats (Single / Multi camp)
            local function pretty() A.send("Cheat", { op = "pretty" }, function(r) A.cheatSay(r); if r.ok and r.look and R3 then R3.Look(r.look[1], r.look[2]); R3.Clamp() end end) end
            add({ row = "숲·건설", btns = { { "이웃 모두 정착", srv("trees") }, { "꾸미기 지우기", srv("clearDecor") }, { "다 지은 캠핑장", pretty } } })
            add({ row = "보석 상점", btns = { { "모두 갖기 (시험용)", function() A.send("CheatShop", {}, A.cheatSay) end } } })
            add(flag("건설·꾸미기 공짜", "bfree"))
            add(flag("건설 게임 건너뛰기", "bskip"))
        end
        -- in a Single / Multi camp "전부 열기" lays out the finished camp and the view turns to its night market
        local function all() A.send("Cheat", { op = "all" }, function(r) A.cheatSay(r); if r.ok and r.look and R3 then R3.Look(r.look[1], r.look[2]); R3.Clamp() end end) end
        add({ row = "진행", btns = { { "가이드 건너뛰기", srv("tut") }, { "전부 열기", all }, { "마시멜로 엔딩", A.cheatEnding }, { "마무리 엔딩", A.cheatFinale }, { "시작 컷신", function() A.closeSheet(); A.startIntro() end } } })
    elseif CH.page == 3 then
        add({ row = "손님", btns = { { "부르기", srv("guest") }, { "주문 접시 채우기", srv("plates") } } })
        add(flag("손님 무한 대기", "patient"))
        add({ row = "채집 지점", btns = { { "모두 채우기", srv("refill") } } })
        add(flag("채집 무제한", "nodes"))
        add(flag("도구 안 닳음", "tools"))
    elseif CH.page == 4 then
        local list = A.cheatSteps(); local id = list[CH.step]; local st = STEPS[id]
        -- every button here starts a game at once: the one before, the one after, or the same one again
        local function move(n) return function() CH.step = (CH.step - 1 + n) % #list + 1; A.cheatPlay() end end
        add({ row = CH.step .. " / " .. #list .. " · " .. (KIND[st.kind].roles and "협동 · " or "") .. st.title, small = id,
            btns = { { "이전 게임", move(-1) }, { "다음 게임", move(1) }, { "이 게임", A.cheatPlay } } })
        local lv = { { "자동", function() CH.level = 0; A.cheatLocal("미니게임 난이도 · 이웃 수 따라 자동") end, true, CH.level == 0 and "ember" or nil } }
        for n = 1, 5 do lv[#lv + 1] = { n .. "단계", function() CH.level = n; A.cheatLocal("미니게임 난이도 " .. n .. "단계 고정 · 다음 게임부터") end, true, CH.level == n and "ember" or nil } end
        add({ row = "난이도", btns = lv })
        add({ row = "지금 단계 끝내기", btns = { { "100점", function() A.cheatFinish(100) end }, { "70점", function() A.cheatFinish(70) end }, { "20점", function() A.cheatFinish(20) end } } })
    else
        local function replaced(r) if r.ok then A.cheatClean() end; A.cheatSay(r) end
        add(switch("빠른 걸음", CH.dash, function() CH.dash = not CH.dash; A.cheatLocal("빠른 걸음 " .. (CH.dash and "켬" or "끔")) end))
        add(switch("소리", V.sound, function() V.sound = not V.sound; A.cheatLocal("소리 " .. (V.sound and "켬" or "끔")) end))
        add(switch("배경음", not V.bgmOff, function() V.bgmOff = not V.bgmOff; A.cheatLocal("배경음 " .. (V.bgmOff and "끔" or "켬")) end))
        add(switch("상태 보기", CH.dbg, function() CH.dbg = not CH.dbg; A.cheatLocal("상태 보기 " .. (CH.dbg and "켬" or "끔")) end))
        if R3 and R3.SetFx then add({ row = "빛 효과", btns = { { "낮·밤 조절하기", A.lightSheet, true, "ember" } } }) end
        add({ row = "상태", btns = { { "저장", function() A.send("CheatSave", {}, A.cheatSay) end }, { "불러오기", function() A.send("CheatLoad", {}, replaced) end },
            { "처음부터", function() A.send("Reset", {}, replaced) end } } })
    end
    add({ btn = "닫기", fn = A.closeSheet, ghost = true })
    A.openSheet("치트 · 테스트 도구", items, A.cheatSheet); V.sheet.cheat = true; V.sheet.theme = "cheat"
end
-- the state read-out: the numbers behind the picture, as text over the left of the stage
function A.drawDebug()
    local g = A.goal(); local ch = S.cheat or {}; local L = {}
    local function kv(order, f) local t = {}; for _, k in ipairs(order) do t[#t + 1] = (C.itemName[k] or k) .. " " .. f(k) end; return table.concat(t, " · ") end
    local function join(t) return #t > 0 and table.concat(t, " · ") or "없음" end
    L[1] = S.day .. "일차 · " .. S.star .. "단계 · 평점 " .. S.rep .. " · " .. S.coins .. " G · 모드 " .. V.mode
    L[2] = "영업 " .. (S.open and (S.closing and "마감 중" or (ceil(S.left) .. "초 남음")) or "준비") .. " · 오늘 " .. S.shift .. " G · 최고 " .. S.best .. " G · 손님 " .. S.guestsToday .. "명"
    L[3] = g and ("다음 ★" .. g.star .. ": 평점 " .. S.rep .. "/" .. g.rep .. " · " .. C.recipes[g.dish].name .. " " .. (S.served[g.dish] or 0) .. "/" .. g.serve .. " · 매출 " .. S.best .. "/" .. g.shift) or "별 등급 없음 · 단계는 이웃 수를 따라요"
    L[4] = "재료: " .. kv(C.items, function(k) return S.inv[k] end)
    L[5] = "지점: " .. kv(C.nodeOrder, function(k)
        if not A.spotOn({ need = C.nodeNeed[k] }) then return "잠김" end
        return S.nodes[k] .. "/" .. C.nodeMax[k] .. (S.nodes[k] < C.nodeMax[k] and ("(" .. ceil(C.regen - (S.regen[k] or 0)) .. "초)") or "") .. " 오늘 " .. ((S.used and S.used[k]) or 0) .. "/" .. C.dayUses[k]
    end)
    local tools, builds, plates, guests, dirty = {}, {}, {}, {}, 0
    for _, t in ipairs(C.toolOrder) do tools[#tools + 1] = C.tools[t].name .. " " .. S.tools[t] .. "/" .. A.toolMax(t) end
    for k in pairs(S.builds) do builds[#builds + 1] = k end
    table.sort(builds)
    for _, t in ipairs(S.tables) do if t.dirty then dirty = dirty + 1 end end
    for _, pl in ipairs(S.plates) do plates[#plates + 1] = C.recipes[pl.dish].name .. " " .. floor(pl.q + .5) end
    for _, o in ipairs(S.guests) do guests[#guests + 1] = o.type .. " " .. C.recipes[o.dish].name .. " " .. o.state .. (o.state == "sit" and (" " .. ceil(o.wait) .. "초") or "") end
    L[6] = "도구: " .. join(tools)
    L[7] = "시설: " .. join(builds) .. " · 테이블 " .. #S.tables .. "/" .. A.tableCap() .. " · 치울 자리 " .. dirty
    L[8] = "접시: " .. join(plates)
    L[9] = "손님: " .. join(guests)
    L[10] = "가이드 " .. min(S.tut, C.tutSteps) .. "/" .. C.tutSteps .. " · 속도 " .. (ch.speed or 1) .. "x · 난이도 " .. (CH.level > 0 and CH.level or S.star)
        .. (V.panel and (" · 미니게임 " .. tostring(V.panel.steps[V.panel.i]) .. " " .. V.panel.phase) or "")
    local x, y, w = 14, 132, 660
    G.rr(x, y, w, #L * 21 + 14, "#22382cdd")
    for i, t in ipairs(L) do G.text(t, x + 10, y + 18 + (i - 1) * 21, 13, "#fff3d6", "left", w - 20) end
end

-- ---- press and let go (2026-12-24, user: "버튼을 눌렀다가 그 자리에서 뗐을 때만 창이 열리게"). Nothing opens while the finger
-- goes down or is held. V.press is the button under the finger: it acts when the same finger is let go on it. In the
-- camp a finger that moves (V.pan.moved) takes hold of the ground instead, also from a button, and a second finger
-- drops the press. The things of the camp (guests, tables, spots, characters) wait for the letting go too (A.tapAt).
-- The mini-games keep their own touches (P.pointer) from the moment the finger comes down.
function A.btnAt(x, y)
    local layer = V.sheet and 1 or 0
    for i = #V.buttons, 1, -1 do
        local b = V.buttons[i]
        if b.layer == layer and x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then return b end
    end
end
-- the buttons are made anew every frame: the same button is the one in the same place of the same window
function A.pressOn(b)
    local p = V.press
    return p ~= nil and b ~= nil and b.layer == p.layer and abs(b.x - p.x) < 6 and abs(b.y - p.y) < 6 and abs(b.w - p.w) < 6
        and (V.sheet and V.sheet.title or nil) == p.title
end
-- is the button drawn here held down? (it is drawn a little lower, or smaller)
function A.held(x, y, w) local p = V.press; return p ~= nil and p.over and abs(x - p.x) < 1 and abs(y - p.y) < 1 and abs(w - p.w) < 1 end
-- another finger on the glass (one not heard of for 6 seconds was lost and does not count)
function A.otherTouch(id)
    for k, q in pairs(V.touch or {}) do if k ~= id then if now - (q.t or -9) < 6 then return true end; V.touch[k] = nil end end
    return false
end
-- a whole tap at once (the self-tests)
function A.tap(x, y) A.pointer("down", x, y, 97); A.pointer("up", x, y, 97) end
function A.pointer(kind, x, y, id)
    if kind == "up" and V.touch then V.touch[id] = nil end
    if not C then return end
    -- (no connection: nothing is pressed; a finger lifted still counts, so nothing stays held)
    if kind ~= "up" and A.netLost() then return end
    if V.intro then if kind == "down" then A.introTap(x, y) end; return end   -- (first: it lies over everything)
    -- the end credits take every touch; a tap (after their first half second) ends them
    if V.credits then if kind == "down" and now - V.credits.t0 > .5 then A.endCredits() end; return end
    if V.cut then if kind == "down" and now - V.cut.t0 > .8 then A.endCutscene() end; return end
    if V.sc and not V.panel then if kind == "down" then A.sceneTap(x, y) end; return end
    -- the camp lies open under the finger: it may be dragged, also when the finger came down on a button
    local free = S and not V.sheet and not V.panel and not V.place and not V.ward
    if kind == "down" then
        if V.press and V.press.id ~= id then
            V.press = nil
            if not free then return end   -- (two fingers on a window: neither presses)
        end
        local b = A.btnAt(x, y)
        -- a word of the main screen (b.hold) lights up while the pointer is held on it and acts when it is let go
        if b and b.hold then V.hot = b.hold; V.hotOn = true; A.tone(520, .05); return end
        if b and not (free and A.otherTouch(id)) then
            V.press = { id = id, x = b.x, y = b.y, w = b.w, h = b.h, layer = b.layer, title = V.sheet and V.sheet.title or nil, over = true }
            if free then
                V.touch = V.touch or {}; V.touch[id] = { x = x, y = y, t = now }; V.twist = nil
                V.pan = { id = id, x = x, y = y }; if R3 and V.raw then R3.PanStart(V.raw.x, V.raw.y) end
            end
            return
        end
    elseif V.press and V.press.id == id and (kind == "up" or not free) then
        local b = A.btnAt(x, y); local on = A.pressOn(b)
        if kind == "move" then V.press.over = on; return end
        local moved = V.pan and V.pan.id == id and V.pan.moved
        V.press = nil; if V.pan and V.pan.id == id then V.pan = nil end; V.pinch = nil; V.twist = nil
        if on and not moved and b.on and b.fn then A.tone(520, .05); b.fn() end
        return
    elseif V.hotOn then
        -- held and moved: the word under the pointer is the lit one; let go on a word: that mode
        local over = nil
        for i = #V.buttons, 1, -1 do
            local b = V.buttons[i]
            if b.hold and x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then over = b; break end
        end
        V.hot = over and over.hold or nil
        if kind == "up" then V.hotOn = nil; V.hot = nil; if over and over.fn then over.fn() end end
        return
    end
    if not S then return end
    if V.sheet or V.ward then return end
    if V.panel then P.pointer(kind, x, y, id); return end
    -- choosing a thing to move or take down: a press on one opens its window, the red button ends, the rest looks around
    local pick = V.place and V.place.v2 and V.place.pick
    if V.place and not pick then A.placePointer(kind, x, y); return end
    V.touch = V.touch or {}
    if kind == "up" then
        V.pinch = nil; V.twist = nil
        local p = V.pan; if not p or p.id ~= id then return end
        V.pan = nil; if p.moved then return end
        if pick then
            if hypot(p.x - (W - 92 - 113), p.y - (H - 66)) < 48 or A.pressV2(p.x, p.y) then V.place = nil end
        else A.tapAt(p.x, p.y, id) end
        return
    end
    if kind == "move" and V.pan and V.pan.id == id and not V.pan.moved and hypot(x - V.pan.x, y - V.pan.y) > 16 then
        -- (10 -> 16, 2026-12-24: a finger that shakes a little is still a tap)
        V.pan.moved = true; if V.press and V.press.id == id then V.press = nil end
    end
    if R3 and V.raw then
        if kind == "move" then
            local tp = V.touch[id]; if tp then tp.x, tp.y, tp.t = x, y, now end
            local a, b; for _, q in pairs(V.touch) do if not a then a = q elseif not b then b = q end end
            if a and b then
                local d = hypot(a.x - b.x, a.y - b.y)
                if V.pinch and V.pinch > 20 and d > 20 then R3.ZoomBy(d / V.pinch) end
                -- two fingers turning round each other turn the view with them; moved up or down together they tilt it
                local ang, my = math.deg((math.atan2 or math.atan)(b.y - a.y, b.x - a.x)), (a.y + b.y) / 2
                if V.twist and R3.Turn and d > 40 then
                    local da = (ang - V.twist[1] + 180) % 360 - 180
                    if abs(da) < 30 then R3.Turn(-da, clamp((my - V.twist[2]) * .22, -6, 6)) end
                end
                V.twist = { ang, my }
                V.pinch = d; V.pan = nil; V.press = nil
            elseif V.pan and V.pan.id == id then
                if V.pan.moved then R3.PanMove(V.raw.x, V.raw.y) end
            end
        end
    end
    if kind ~= "down" then return end
    -- the finger takes hold of the ground; let go without a drag it is a tap (A.tapAt). A second finger is no tap
    local two = A.otherTouch(id)
    V.touch[id] = { x = x, y = y, t = now }; V.twist = nil; V.pinch = nil
    if two then V.pan = nil; return end
    V.pan = { id = id, x = x, y = y }; if R3 and V.raw then R3.PanStart(V.raw.x, V.raw.y) end
end
-- a tap on the camp at x, y
function A.tapAt(x, y, id)
    -- the status chip (A.drawMap, V.hudChip) and the claim banner under it open the reputation window
    local hc = V.hudChip
    if hc and ((x >= hc.x and x <= hc.x + hc.w and y >= hc.y and y <= hc.y + hc.h + 6) or (hc.claimY > 0 and x <= hc.x + 300 and y <= hc.claimY and y >= hc.claimY - 64)) then if A.passOr("star") then A.starSheet() end; return end
    for i, t in ipairs(S.tables) do local tx, ty = A.tableAt(t); if t.dirty and hypot(x - tx, y - (ty - 10)) < 72 then if A.passOr("clean") then A.cleanTable(i) end; return end end
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        local ux, uy, vx, vy; if v then ux, uy = A.bubbleAt(v); vx, vy = A.bodyAt(v) end
        if v and g.state == "sit" and (hypot(x - ux, y - uy) < 50 or hypot(x - vx, y - vy) < 50) then if A.passOr("serve") then A.serveGuest(g) end; return end
    end
    local best, bd = nil, 60
    for _, s in ipairs(A.spots()) do if A.spotOn(s) then local gx, gy = A.spotAt(s); local d = hypot(x - gx, y - gy); if d < bd then bd = d; best = s end end end
    local PED = C.peddler
    local kx, ky = A.plotAt(PED)
    if A.peddler() and hypot(x - kx, y - ky) < 85 and not V.lock then
        if A.dayOnly() then A.say("밤에는 행상이 쉬어요 · 거래는 낮에 해요") elseif A.passOr("peddler") then A.walkTo(PED.x - .075, PED.y + .07, A.peddlerSheet) end
        return
    end
    -- a character: it says something and moves (2026-12-24); a spot that is nearer to the finger goes first
    local who, wd = A.folkAt(x, y)
    if not who and not best and A.v2() and A.gramAt(x, y) then A.tuneSheet(); return end
    if not who and not best and A.garTap(x, y) then A.garVisit(); return end
    if who and (not best or wd < bd) then A.poke(who); return end
    if best then A.useSpot(best); return end
    -- a building, decoration or table that was put down does nothing when tapped (2026-11-23 user request): it is moved or
    -- taken down through the workshop's 옮기기 · 해제 (V.place.pick, A.pressV2 in A.pointer)
    -- a tree of the forest opens the neighbour book, as the prototype's tapLand does; anything else of the ground: the cat
    -- walks there (2026-12-24)
    if id == 97 or not (R3 and V.raw) then return end   -- (a self-test's tap has no place on the real screen)
    if A.treeAt(x, y) ~= nil and not S.open and not A.guideOn() then A.nbSheet(); return end
    local lx, ly = A.landAt(x, y); if lx then A.walkGround(lx, ly) end
end

-- a drag that turns the view: across = round the camp, up and down = the tilt (prototype R3.rotate)
function A.turnDrag(edge, position)
    if edge == sg.ButtonState.Press then
        V.turn = (R3 and R3.Turn and S and not V.off and not V.menu and not V.panel and not V.ward) and { x = position.x, y = position.y } or nil
    elseif edge == sg.ButtonState.Drag and V.turn and R3 then
        local k = (G.k and G.k > 0) and G.k or 1
        R3.Turn((position.x - V.turn.x) / k * .344, (V.turn.y - position.y) / k * .22)
        V.turn.x, V.turn.y = position.x, position.y
    elseif edge == sg.ButtonState.Release then V.turn = nil end
end
function this.OnPointer(action, edge, position, pid)
    -- The right mouse button, dragged, turns the view (prototype R3.rotate: across = round the camp, up and down = the
    -- tilt). It is the second binding ("Mouse Button 2") of the Input Setting action "AdditionalAction1".
    if action == "AdditionalAction1" then A.turnDrag(edge, position); return end
    if action ~= "Touch" or V.off or not this.Root or not this.Root.rectTransform then return end
    -- when a pointer was last pressed, moved or let go: the 3D view tells the wheel from a drag by it
    if R3 then R3.touchAt = R3.clock end
    -- the same with the left button while Left Shift is held
    if V.turnKey or (V.turn and V.turn.left) then
        V.press = nil; if V.touch then V.touch[pid or 0] = nil end
        A.turnDrag(edge, position); if V.turn then V.turn.left = true end
        return
    end
    local kind = edge == sg.ButtonState.Press and "down" or (edge == sg.ButtonState.Release and "up" or (edge == sg.ButtonState.Drag and "move" or nil))
    if not kind then return end
    V.raw = position
    local point = this.Root.rectTransform:ScreenToLocalPoint(position)
    local ok, why = pcall(A.pointer, kind, point.x / G.k + W / 2, H / 2 - point.y / G.k, pid or 0)
    if not ok and V.errors ~= why then V.errors = why; this.scriptObject:Log("[FM] POINTER_ERROR " .. tostring(why)) end
end

-- PC only: the G key opens and closes the cheat window. G is the keyboard key of the Input Setting action
-- "AdditionalAction4" (it was already there; nothing was added to the settings). Does nothing when cheats are off.
function this.OnKey(action, edge)
    -- Q and E turn the view (prototype). They are the keyboard keys of the Input Setting actions "StarExchange5" and
    -- "Action 2" (both were already there; nothing was added to the settings).
    -- Left Shift (the Input Setting action "Action 1") held: a left drag turns the view instead of moving it
    if action == "Action 1" then V.turnKey = edge == sg.ButtonState.Press or (edge ~= sg.ButtonState.Release and V.turnKey) or false; return end
    -- R (the keyboard key of the official action "Dash", already in the Input Setting) turns the thing in hand (2026-11-29)
    if action == "Dash" then if edge == sg.ButtonState.Press and S and not V.off and V.place then A.turnPlace() end; return end
    if edge == sg.ButtonState.Press and (action == "StarExchange5" or action == "Action 2") then
        if R3 and R3.Turn and S and not V.off and not V.menu and not V.ward then R3.Turn(action == "Action 2" and 20.6 or -20.6, 0, true) end
        return
    end
    if action ~= "AdditionalAction4" or edge ~= sg.ButtonState.Press or not A.cheatsShown() or V.off then return end
    local ok, why = pcall(function()
        if V.sheet and V.sheet.cheat then A.closeSheet() elseif not (V.panel and V.panel.phase == "result") then A.cheatSheet() end
    end)
    if not ok and V.errors ~= why then V.errors = why; this.scriptObject:Log("[FM] KEY_ERROR " .. tostring(why)) end
end

-- ---- shared camp (2026-11-18): every player of the session plays the same camp on the server. The server sends each
-- player's walking target; other players' cats walk there here. This client reports its own target when it changes
-- and at least every 2 seconds (the server drops a player it has not heard from for 10 seconds). ----
function A.netPeers(list, me)
    if type(list) ~= "table" then return end
    if me then V.me = me end
    local seen = {}
    for _, q in ipairs(list) do
        if q.id ~= V.me then
            seen[q.id] = true
            local o = peers[q.id]
            if not o then o = { x = q.x or .44, y = q.y or .31, face = q.face or 1 }; peers[q.id] = o end
            o.tx = q.x or o.x; o.ty = q.y or o.y; o.carry = q.carry == true
            if q.look ~= o.lookS then o.lookS = q.look; o.look = A.lookParse(q.look) end
        end
    end
    for id in pairs(peers) do if not seen[id] then peers[id] = nil end end
    if NET.panel and not peers[NET.panel.peer] then A.netAlone() end
end

-- messages of a shared mini-game panel from the friend (relayed by FMServer.Co; see A.netEvent)
__CLIENT_CALL__(this, sg.Type.string)
function this.Co(payload)
    local ok, m = pcall(json.decode, payload)
    if not ok or type(m) ~= "table" then return end
    A.heard()
    local ok2, why = pcall(A.netEvent, m)
    if not ok2 then this.scriptObject:Log("[FM] CO_ERROR " .. tostring(why)) end
end
function A.report(dt)
    if not this.Server then return end
    V.real = (V.real or 0) + dt
    A.netMode(); A.netFlush()
    local tx, ty = cat.x, cat.y
    -- (the corner it walks to now, so the friends see it go round things too)
    if cat.path then local q = cat.path.pts[1]; if q then tx, ty = q[1], q[2] end end
    local last = V.sent
    if last and last.x == tx and last.y == ty and last.carry == cat.carry and V.real - last.at < 2 then return end
    V.sent = { x = tx, y = ty, carry = cat.carry, at = V.real }
    this.scriptObject:CallServer(this.Server, "Move", json.encode({ x = tx, y = ty, face = cat.face, carry = cat.carry }))
end

__CLIENT_CALL__(this, sg.Type.string)
function this.Peers(payload)
    local ok, m = pcall(json.decode, payload)
    if ok and type(m) == "table" then A.heard(); A.netPeers(m.pl) end
end

-- a long snapshot arrives in pieces (FMServer sendSnapshot): "sendId:index:count" and the text
__CLIENT_CALL__(this, sg.Type.string, sg.Type.string)
function this.Part(head, text)
    local sid, k, n = head:match("^(%d+):(%d+):(%d+)$")
    if not sid then return end
    A.heard()
    V.parts = V.parts or {}
    for old in pairs(V.parts) do if old ~= sid then V.parts[old] = nil end end
    V.parts[sid] = V.parts[sid] or { n = tonumber(n) }; V.parts[sid][tonumber(k)] = text
end

__CLIENT_CALL__(this, sg.Type.string, sg.Type.string)
function this.Snapshot(payload, resultPayload)
    local ok, m = pcall(json.decode, payload)
    if not ok or type(m) ~= "table" then return end
    A.heard()
    if m.parts then
        local list = V.parts and V.parts[tostring(m.parts)]; if V.parts then V.parts[tostring(m.parts)] = nil end
        -- a piece went missing: ask for the whole snapshot again
        if not list or #list ~= list.n then if this.Server then this.scriptObject:CallServer(this.Server, "Hello") end; return end
        ok, m = pcall(function() return json.decode(table.concat(list)) end)
        if not ok or type(m) ~= "table" then this.scriptObject:Log("[FM] PARTS_ERROR " .. tostring(m)); return end
    end
    if m.cfg then C0 = ints(m.cfg); C = C0; A.useCfg() end
    -- things of the land marked gone (FMRules landGone, 2026-11-29: the start's campfire ring, logs and woodpile) are
    -- left out here, once; everything else keeps its id (nothing here reads the land by its place in the list)
    if m.land then local l = {}; for _, o in ipairs(ints(m.land)) do if not o.gone then l[#l + 1] = o end end; V.land = l elseif m.cfg and m.s then V.land = nil end
    if m.menu then
        if S and C then A.cheatClean() end
        if V.wardCam then V.ward = nil; V.wardCam = nil end   -- (the character screen was open over the camp)
        S = nil; V.land = nil; V.pan = nil; V.menu = m.menu; V.gm = nil; if C0 then C = C0 end; V.code = nil; V.sheet = nil; V.epoch = nil; V.netAuto = nil
        -- test builds only: the join order and the open friends' rooms, for the party self-test (A.demoParty)
        V.menuN = m.n; V.menuOpen = m.open
        for id in pairs(peers) do peers[id] = nil end
        V.late = {}; V.shown = {}; V.wantShow = nil; V.wantExpand = nil; V.sc = nil; V.credits = nil
    end
    if m.s then
        if V.menu and R3 then R3.Look(.5, .5, 1) end
        if V.menu and (V.rankMenu or V.shopMenu) then V.rankMenu = nil; V.shopMenu = nil; V.sheet = nil end   -- (only on the way in: in the camp the shop stays open)
        S = ints(m.s); V.menu = nil; V.code = m.code; V.sub = nil; V.ask = nil
        A.hoverShow(false)
        -- the rules' numbers follow the mode and, in Single, whether the camp has been widened (the expansion)
        local ext = S.ext == true
        -- an ending nobody has watched yet (FMRules S.show): the friend of the one who bought the zone, or a camp whose
        -- app was closed in the middle of it (2026-12-24, QA)
        if S.show and not V.shown[S.show] then V.wantShow = S.show end
        -- the expansion's window for everybody in the camp, whoever's client asked for it
        if ext and V.waitExt then V.wantExpand = true end
        V.waitExt = S.ended == true and not ext
        if (m.gm and m.gm ~= V.gm) or ext ~= V.ext then
            if m.gm and m.gm ~= V.gm then V.gm = m.gm; V.mode = (m.gm == "multi") and "bot" or "solo" end
            V.ext = ext; A.useCfg()
        end
    end
    if m.s or m.menu then
        V.adm = m.adm == true
        -- "fail": the camp could not be written yet (the server tries again), "off": this room is never saved
        local at = m.s and "camp" or "menu"
        if V.sv == "fail" and m.sv == nil and V.svAt == at then A.say("저장했어요") end
        V.sv = m.sv; V.svAt = at
    end
    if m.set then A.setTake(m.set) end
    if m.rec then
        -- the numbers come as floats; a failed read keeps what was shown before
        local old = V.rec; V.rec = ints(m.rec)
        if not V.rec.best and old and old.best then V.rec = old end
        if V.sheet and V.sheet.record then A.recordSheet() end
    end
    if m.att then
        V.att = ints(m.att); if V.att.can then V.attTold = V.attTold and V.attN == V.att.n end; V.attN = V.att.n
        if V.sheet and V.sheet.att and not V.attWait then A.attSheet() end
    end
    if m.shop then V.shop = m.shop; if V.shopQ then V.shopQ.fresh = true end end
    if m.pl then A.netPeers(m.pl, m.me) end
    -- the player's own cat as the server keeps it (FMServer LOOKS): taken when nothing was chosen here yet; a choice
    -- made here that the server does not hold (a restarted server, a pick before the saved one came back) is sent again
    if m.me then
        if m.look and not V.lookChosen then
            if V.lookSent ~= m.look then this.scriptObject:Log("[FM] LOOK from server " .. tostring(m.look)) end
            V.look = A.lookParse(m.look); V.lookSent = m.look; V.lookAsked = true
        elseif V.lookChosen and V.look and m.look ~= A.lookStr(V.look) then A.lookSend() end
    end
    -- someone replaced the camp (start over / load): drop this player's errand and open panel too
    if m.epoch then
        if V.epoch and V.epoch ~= m.epoch and C then A.cheatClean() end
        V.epoch = m.epoch
    end
    local ok2, r = pcall(json.decode, resultPayload or "{}")
    if not ok2 or type(r) ~= "table" then return end
    -- the room is over (FMServer closeRoom: its owner left): told in a window on the main screen
    if r.closed then
        V.sub = nil; V.entering = nil
        V.ask = { title = "게임이 끝났어요", lines = { r.say or "방이 닫혀 메인 화면으로 돌아왔어요", r.moved and "가장 최근에 연 곳에서 이어서 할 수 있어요" or "캠핑장은 방 주인의 것으로 저장돼요" }, yes = "확인" }
        this.scriptObject:Log("[FM] room closed: " .. tostring(r.say))
        return
    end
    local pnd = r.id and V.pending[r.id] or nil
    if pnd then
        V.pending[r.id] = nil
        if pnd.cb then local okCb, why = pcall(pnd.cb, r); if not okCb then this.scriptObject:Log("[FM] REPLY_ERROR " .. tostring(why)) end end
    elseif r.id and V.late[r.id] then
        local okCb, why = pcall(A.lateReply, r); if not okCb then this.scriptObject:Log("[FM] REPLY_ERROR " .. tostring(why)) end
    elseif r.say and not r.id then A.say(r.say) end
end

-- ---- self-test (only in a Scene with the marker FM_Demo): a bot plays every step through the same pointer path a
-- finger uses, then gathers, opens, cooks and serves once. It logs each step's mark. Nothing here runs in a normal game.
local B = { i = 0, j = 0, wait = 0, stage = "play", at = 0,
    list = { "spear", "clamRub", "clamTap", "herb", "chop", "pry", "water", "pull", "twist", "saw", "chisel", "cutFish", "shakePan", "boilSoup", "cutCarrot",
        "rollCarrot", "skewer", "grillSkewers", "layer", "pot", "mallow", "fireworks", "coSpear", "coClam", "coHerb", "coChop", "coPry", "coCarrot", "coMush", "coSaw", "coPost",
        "coCutFish", "coTossClam", "coTossCarrot", "coTossMush", "coGrillFish", "coGrillCarrot", "coGrillSkewer", "coFry", "coLid" } }
function B.log(s)
    this.scriptObject:Log("[FM_DEMO] " .. (B.duoN and "P" .. B.duoN .. " " or "") .. s)
    if B.duoN == 2 and next(peers) then A.co(next(peers), "log", { s = s }) end
end
function B.up(x, y) if B.held and V.panel then B.held = false; P.pointer("up", x or B.x, y or B.y, 99) end; B.held = false end
function B.down(x, y) if not V.panel then return end; if B.held then B.up() end; B.held = true; B.x = x; B.y = y; P.pointer("down", x, y, 99) end
function B.move(x, y) if B.held and V.panel then B.x = x; B.y = y; P.pointer("move", x, y, 99) end end
function B.tap(x, y) B.down(x, y); B.up(x, y) end
function B.drag(x1, y1, x2, y2, frames) B.path = { x1 = x1, y1 = y1, x2 = x2, y2 = y2, n = frames or 4, i = 0 } end
function B.play(p)
    local d, k, t = p.d, p.k, p.t
    if now - p.pt < .3 then return end -- the panel ignores presses right after the start screen
    if B.path then
        local q = B.path
        if q.i == 0 then B.down(q.x1, q.y1) end
        q.i = q.i + 1
        local u = q.i / q.n
        B.move(q.x1 + (q.x2 - q.x1) * u, q.y1 + (q.y2 - q.y1) * u)
        if q.i >= q.n then B.path = nil; B.up() end
        return
    end
    if t < (B.next or 0) then return end
    local kind = d.kind
    -- the right half of a panel shared with a friend: the sand is held up, any other game gets plain taps there
    if A.onRight() then
        if kind == "lift" then if not B.held or t - (B.hold or 0) > 1.6 then B.up(); B.down(W * .75, H * .6); B.hold = t end
        elseif kind == "alt" then
            if k.turn == "pal" and t >= k.ready + .05 and t >= k.jam then
                if d.dir == "down" then B.drag(W * .75, H * .3, W * .75, H * .3 + 200, 3) else B.drag(W * .6, H * .5, W * .6 + 200, H * .5, 3) end
                B.next = t + .15
            end
        elseif kind == "rally" then if k.to == "pal" and not k.tapped and t >= k.t0 + k.T then B.tap(W * .75, H * .6) end
        elseif kind == "level" then if k.r <= k.l + .01 then if not B.held then B.down(W * .75, H * .7) end else B.up() end
        elseif kind == "fire" then
            if KIND.fire.flipper(k) == "pal" then if k.h >= .72 and k.h < .84 then B.tap(W * .75, H / 2); B.next = t + .3 end
            elseif k.f < .66 then B.tap(W * .75, H / 2); B.next = t + .12 end
        else B.tap(W * .75, H * .6); B.next = t + .3 end
        return
    end
    if kind == "taps" then
        local o = k.ts[1]
        if d.mode == "move" then if o and o.x > 200 and o.x < W - 200 then B.tap(o.x, o.yy) end
        elseif d.mode == "pop" then for _, c in ipairs(k.ts) do if t - c.born > .25 then B.tap(c.x, c.y); break end end
        elseif d.mode == "ripe" then for _, c in ipairs(k.ts) do local st, g = KIND.taps.leaf(c, t, d); if st == "ripe" and g > .25 then B.tap(c.x, c.y); break end end
        elseif o and t >= o.born and abs(KIND.taps.ringR(o, t, d) - 36) < 9 then B.tap(o.x, o.y) end
    elseif kind == "swipe" then
        if d.judge == "power" then
            local x, y = W * d.pos[1], H * d.pos[2]
            if d.dir == "down" then B.drag(x, y - 200, x, y + 200, 3) else B.drag(x, y + 200, x, y - 200, 3) end
        else local g = d.lines[k.i]; if g then B.drag(g[1] * W, g[2] * H, g[3] * W, g[4] * H, 5) end end
        B.next = t + .35
    elseif kind == "tug" then
        local x, y = W * d.pos[1], H * d.pos[2] - k.prog * 190 - 40
        if k.st == "loose" and t >= k.lock then
            if not B.held then B.down(x, y); B.ty = y else B.ty = B.ty - 14; B.move(x, B.ty) end
        else B.up() end
    elseif kind == "shake" then
        if d.judge == "len" then
            -- saw: push until the stroke is as long as the green band asks, then turn around
            if not B.held then B.down(W / 2, H * .55); B.dir = 1 end
            if k.dir ~= 0 and k.cur >= k.need then B.dir = -B.dir; B.move(B.x + B.dir * 50, H * .55) else B.move(B.x + B.dir * 30, H * .55) end
        else
            if not B.held then B.down(W / 2, H * .55) end
            B.move(W / 2 + 220 * sin(t * pi / .14), H * .55)
        end
    elseif kind == "follow" then
        if not B.held then B.down(W / 2, H * .6) else B.move(B.x + (KIND.follow.hot(p, k, d) - k.x), H * .6) end
    elseif kind == "rub" then
        if d.mode == "fill" then
            local target
            for i = 1, 3 do if not k.done[i] then target = i; break end end
            if target then
                -- a full sprout is judged when the can moves on to the next one (or away from the last)
                if k.f[target] >= 1 then B.down(target < 3 and k.xs[target + 1] or 60, H * .5); B.next = t + .05
                elseif not B.held or abs(B.x - k.xs[target]) > 50 then B.down(k.xs[target], H * .5) end
            end
        else
            if not B.held then B.down(k.cells[1].x, k.cells[1].y); B.ph = 1 end
            B.ph = B.ph + .5
            local c = k.cells[floor(B.ph - 1) % #k.cells + 1]; B.move(c.x, c.y)
        end
    elseif kind == "seq" then
        local a = k.arr[k.j]
        if a then local v = ({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } })[a + 1]; B.drag(W / 2, H / 2, W / 2 + v[1] * 120, H / 2 + v[2] * 120, 2); B.next = t + .25 end
    elseif kind == "juggle" then
        for _, o in ipairs(k.s) do if not o.off and o.h >= .72 and o.h < .84 then B.tap(W / 2, o.y); break end end
    elseif kind == "place" then
        for _, o in ipairs(k.it) do if not o.ok then B.drag(o.x, o.y, o.sx, o.sy + 50, 4); B.next = t + .2; break end end
    elseif kind == "hover" then
        if k.v > KIND.hover.target(p, k, d) then if not B.held then B.down(W / 2, H / 2) end else B.up() end
    elseif kind == "roast" then
        -- the marshmallow: take it out when both faces are golden, lift it for a flare, flip a done face, else hold it low
        local on, warn = KIND.roast.flare(p, k)
        if k.out then B.up()
        elseif KIND.roast.ready(k, d) then B.up(); local bx, by = KIND.roast.btn(); B.tap(bx, by); B.next = t + .5
        elseif on or warn then B.up()
        elseif k.c[k.s] >= (d.lo + d.hi) / 2 then B.up(); B.drag(W * .5, H * .62, W * .5, H * .36, 3); B.next = t + .4
        elseif not B.held then B.down(W * .3, H * .6) end
    elseif kind == "stir" then
        local o = k.sp[1]
        if o then
            if not B.held then B.down(o.x, o.y + 36); B.ph = 0 end
            B.ph = B.ph + 1; B.move(o.x + 40 * sin(B.ph * 1.3), o.y + 36)
        else B.up() end
    elseif kind == "timing" then
        local h = KIND.timing.h(p, k)
        if h >= .72 and h < .84 then B.tap(W / 2, H / 2); B.next = t + .3 end
    elseif kind == "flush" then
        for _, o in ipairs(k.ts) do if t - o.born > .6 then B.tap(o.x, o.y); break end end
    elseif kind == "sync" then
        if k.res == nil and k.me == nil and t >= k.b then B.tap(W * .25, H * .6) end
    elseif kind == "alt" then
        if k.turn == "me" and t >= k.ready + .05 and t >= k.jam then
            if d.dir == "down" then B.drag(W * .25, H * .3, W * .25, H * .3 + 200, 3) else B.drag(W * .4, H * .5, W * .4 - 200, H * .5, 3) end
            B.next = t + .15
        end
    elseif kind == "toss" then
        if k.round == 0 then
            if k.fly then if not B.held then B.down(k.pan.me, H * .7) end; B.move(k.fly.lx, H * .7) end
        elseif not k.fly and t >= k.next then
            local hx, hy = KIND.toss.home("me")
            B.drag(hx, hy, hx + (k.pan.pal - hx) / 2.4, hy, 3); B.next = t + .5
        end
    elseif kind == "fw" then
        -- the fireworks: light each fuse while it glows, let go at the green, tap at the top, touch the star's points in turn
        if k.ph == "light" then for _, f in ipairs(k.fuses) do if not f.lit and (t + f.off) % 1.3 < .45 then B.tap(f.x, f.y - 40); break end end
        elseif k.ph == "launch" then if not k.hold then if t >= k.wait then B.down(W * .5, H * .5) end elseif k.c >= k.z then B.up(W * .5, H * .5) end
        elseif k.ph == "burst" then if k.rk and not k.rk.done and (t - k.rk.t0) / k.rk.dur >= .97 then B.tap(W * .5, H * .5) end
        elseif k.ph == "star" and k.star and k.star.pts[k.star.i] then local pt = k.star.pts[k.star.i]; B.tap(pt.x, pt.y); B.next = t + .25 end
    elseif kind == "charge" or kind == "coCharge" then
        if k.fall == nil and (not d.duo or k.turn == "me") then
            if not k.hold then if t - k.hit >= .32 then B.down(W * .25, H / 2) end
            elseif k.hold == "me" and k.c >= k.z then B.up(W * .25, H / 2) end
        end
    elseif kind == "sweep" or kind == "coSweep" then
        if k.endAt == nil then
            for _, o in ipairs(k.ts) do if o.st == 0 and o.side == "me" and abs(k.u - o.u) < .012 then B.tap(W * .25, H / 2); break end end
        end
    elseif kind == "align" then
        local m = d.marks[k.i]
        if m then B.drag(W / 2, H * .54, W / 2 - (k.off + m), H * .54, 4); B.next = t + .3 end
    elseif kind == "trace" then
        local x0 = W * .24
        if not k.live then B.up(); B.down(x0, KIND.trace.y(k, x0)); B.tx = x0
        else B.tx = B.tx + 40; B.move(B.tx, KIND.trace.y(k, min(B.tx, W * .76))) end
    elseif kind == "lift" then
        if k.c and k.up > .6 then B.tap(k.c.x, k.c.y) end
    elseif kind == "rain" then
        local o = k.ls[1]
        if o then if not B.held then B.down(o.x, H * .7) else B.move(o.x, H * .7) end end
    elseif kind == "drop" then
        if k.fallAt == nil and abs(k.x - k.tx) < 10 then B.tap(W * .25, H / 2) end
    elseif kind == "level" then
        if k.l <= k.r + .01 then if not B.held then B.down(W * .25, H * .7) end else B.up() end
    elseif kind == "echo" then
        if k.phase == "me" then
            local v = ({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } })[k.pat[k.j + 1] + 1]
            B.drag(W * .25, H / 2, W * .25 + v[1] * 120, H / 2 + v[2] * 120, 2); B.next = t + .25
        end
    elseif kind == "rally" then
        if k.to == "me" and not k.tapped and t >= k.t0 + k.T then B.tap(W * .25, H * .6) end
    elseif kind == "beat" then
        for _, o in ipairs(k.ns) do if o.st == 0 and o.who == "me" and t >= o.at then B.tap(W * .25, H * .6); break end end
    elseif kind == "pick" then
        if k.goal and abs(k.goal.y - k.ty) <= 10 then B.tap(W * .3, k.goal.y); B.next = t + .2 end
    elseif kind == "spit" then
        if abs(KIND.spit.off(k)) < .12 then B.tap(W * .25, H / 2); B.next = t + .35 end
    elseif kind == "relay" then
        if k.phase == "me" then local i = k.ord[k.oi]; if i then B.tap(W * .36, d.rows[i] * H) end end
    elseif kind == "whirl" then
        local cx, cy = KIND.whirl.cen("me")
        if not B.held then B.down(cx + 110, cy) else B.move(cx + cos(t * 3.1) * 110, cy + sin(t * 3.1) * 110) end
    elseif kind == "fire" then
        if KIND.fire.flipper(k) == "me" then
            if k.h >= .72 and k.h < .84 then B.tap(W / 2, H / 2); B.next = t + .3 end
        elseif k.f < .66 then B.tap(W / 2, H / 2); B.next = t + .12 end
    end
end
function B.tapSpot(x, y)
    local best, bd = nil, 1
    for _, s in ipairs(A.spots()) do local d = hypot(s.x - x, s.y - y); if d < bd then bd = d; best = s end end
    if best then local sx, sy = A.spotAt(best); A.tap(sx, sy) end
end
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
function B.scriptLook()
    local function wait(n) return function() return now - B.at > n end end
    return {
        { function() A.cheat("tut"); A.cheat("mats"); A.cheat("coins", { n = 1000 }) end, function() return not A.guideOn() and S.coins >= 1000 end, "the guide is skipped" },
        { nil, wait(7), "look 1: the camp by day, the workshop in ruins" },
        { function() R3.Look(1.02, .5, 1.6) end, wait(7), "look 2: the waterfall, close" },
        { function() R3.Look(-.2, 1.1, .6); R3.Clamp() end, wait(7), "look 3: the forest" },
        { function() B.log("forest view: things " .. tostring(R3.live) .. " clones " .. tostring(R3.made)); R3.Look(.5, .5, 1); R3.Turn(61.8, 0, true) end, wait(7), "look 3b: turned to the right" },
        { function() R3.Turn(118.2, -12, true) end, wait(7), "look 3c: from behind, low" },
        { function() R3.Look(.2, 1.2, .8); R3.Clamp() end, wait(7), "look 3d: the forest from behind" },
        { function() R3.Face(0); R3.Look(.5, .5, 1); A.cheat("lumber"); A.cheat("rep", { n = 300 }); A.putStart("clambed"); A.putAt(.45, .62) end, wait(7), "look 4: placing where it cannot stand" },
        { function() A.putAt(.75, .62) end, wait(7), "look 5: placing where it can stand" },
        { function() V.place = { pick = true } end, wait(7), "look 6: choosing a thing to move" },
        { function() V.place = nil; A.tap(W - 110, H - 50) end, wait(12), "look 7: night" } }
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
        { function() A.closeSheet(); A.cheat("trees") end, function() return S.nb ~= nil and next(S.nb) ~= nil end, "the neighbours move in and the forest opens" },
        -- a forest point on the snap grid with no camp prop near it, where the herb bed goes
        { nil, function()
            if not B.at2 then
                for gy = 16, 30 do for gx = -8, 6 do
                    local x, y = gx * .025, gy * (32 / 720); local okp = not (x > .2 and y < .9)
                    for _, o in ipairs(V.land or {}) do if not o.w and hypot(o.x - x, (o.y - y) * .5625) < .16 then okp = false end end
                    if okp and not B.at2 then B.at2 = { x, y } end
                end end
                B.at2 = B.at2 or { -.2, 1.2 }
                B.log("building point " .. B.at2[1] .. ", " .. B.at2[2])
            end
            return true
        end, "a building point is chosen" },
        { function() B.pi = 0; A.putStart("herbbed") end, function() local x, y = B.at2[1], B.at2[2]; return B.seek({ { x, y }, { x + .025, y }, { x - .025, y }, { x, y + .0445 }, { x, y - .0445 } }) end, "a place for the herb bed is found" },
        { function() A.putDone() end, function() return V.panel ~= nil or #(S.placed or {}) >= 1 end, "the building game opens" },
        { nil, function() return #(S.placed or {}) >= 1 and not V.panel and not cat.path end, "the herb bed stands" },
        { function() B.pi = 0; A.putStart("lantern") end, function() return B.seek(any) end, "a place for the lantern is found" },
        { function() A.putDone() end, function() return #(S.placed or {}) >= 2 end, "the lantern stands" },
        { function() V.place = nil end, function() return true end, "hands are free" },
        { function() if R3 then R3.Look(.1, .9, .7); R3.Clamp() end end, function() return now - B.at > 5 end, "the wide land shows" },
        { function() if R3 then R3.Look(.5, .5, 1) end; A.tap(W - 110, H - 50) end, function() return S.open end, "the night opens" },
        { nil, function() for _, g in ipairs(S.guests) do if g.state == "sit" then return true end end; return false end, "a guest sits down" },
        { function() B.tapSpot(.58, .25) end, function() return V.sheet ~= nil end, "the cooking sheet opens" },
        { function() for _, g in ipairs(S.guests) do if g.state == "sit" then A.closeSheet(); A.cook(g.dish); break end end end, function() return V.panel ~= nil or #S.plates > 0 end, "cooking starts" },
        { nil, function() return not V.panel and #S.plates > 0 and not cat.path end, "a plate waits on the counter" },
        { function() for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" and A.hasPlate(g.dish) then local ux, uy = A.bubbleAt(v); A.tap(ux, uy); break end end end, function() return S.rep > 0 end, "the guest is served" },
        { nil, function() for _, t in ipairs(S.tables) do if t.dirty and not cat.path and not V.lock then B.c0 = S.coins; return true end end; return false end, "a table is left dirty" },
        { function() for _, t in ipairs(S.tables) do if t.dirty then local tx, ty = A.tableAt(t); A.tap(tx, ty - 10); break end end end, function() return S.coins > (B.c0 or 1e9) end, "clearing the table pays" } }
end
-- ---- Light strengths (Scene marker FM_Demo_light, 2026-11-24): the camp at the opening view under several strengths of the
-- sun and the sky's light (R3.sunK, R3.skyK), logging "[FM_DEMO] LIGHT <sun>_<sky>" for a capture of each. ----
B.LIGHTS = { { 1.3, 1.3 } }
-- frames a second as Lua sees them (frames counted between two readings of the real clock); logged as "FPS <where> <n>"
-- ---- The neighbours at home (Scene marker FM_Demo_nbhome, 2026-12-11): the guide skipped, every neighbour moves in
-- (cheat "trees"), then the view goes to each house in nbOrder, 6 s each, so its neighbour shows in front of it.
-- Logs "[FM_DEMO] NBHOME <zone> <model> at x,y". ----
-- ---- Both endings (Scene marker FM_Demo_fin, 2026-12-13): the guide skipped, money and rating by cheat, the first
-- neighbour bought the real way (FMRules Party -> extra.ending -> A.startScene "mallow"), its scene played through
-- (the marshmallow game by the bot), the expansion's sheet closed; then every neighbour moves in (cheat "trees") and
-- the closing scene plays to the credits. Logs "[FM_DEMO] SCENE <which> shot i/n" (A.drawScene) and "FIN ...". ----
function B.scriptFin()
    local id = (C.nbOrder or {})[1]
    local function why() local n = S.ui and S.ui.nb and S.ui.nb[id]; return n and n.why end
    return {
        { function() A.cheat("tut"); A.cheat("coins", { n = 5000 }) end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() B.log("FIN locked: " .. tostring(S.ui.nb.west and S.ui.nb.west.lock) .. " | " .. tostring(S.ui.nb.west and S.ui.nb.west.why)); A.cheat("rep", { n = 300 }) end, function() return why() == nil and now - B.at > 1 end, "the rating for the first neighbour" },
        -- the neighbour notebook before anyone lives here (2026-12-15: its new look), "FIN nb book ..." in the log
        { function() A.nbSheet(); B.log("FIN nb book open " .. tostring(V.sheet and V.sheet.nbBook) .. " sel " .. tostring(V.nbSel)) end, function() return now - B.at > 4 end, "the notebook, nobody yet" },
        { function() A.closeSheet() end, function() return now - B.at > .5 end, "the notebook closed" },
        { function() A.party(id) end, function() return V.sc ~= nil end, "the first neighbour moves in: the marshmallow ending begins" },
        { nil, function() return V.sc == nil and not V.panel end, "the marshmallow ending is over", 120 },   -- (4th: seconds the step may take; nobody taps)
        { nil, function() return S.ext == true and V.sheet ~= nil end, "the lock comes off" },
        { function() B.log("FIN after mallow: sheet " .. tostring(V.sheet and V.sheet.title) .. " ext " .. tostring(S.ext) .. " west lock " .. tostring(S.ui.nb.west and S.ui.nb.west.lock)); A.closeSheet() end, function() return now - B.at > 2 end, "the expansion's sheet is closed" },
        { function() V.nbSel = nil; A.nbSheet(); B.log("FIN nb book after otter sel " .. tostring(V.nbSel)) end, function() return now - B.at > 4 end, "the notebook, the otter at home" },
        { function() A.closeSheet() end, function() return now - B.at > .5 end, "the notebook closed" },
        { function() A.cheatFinale() end, function() return V.sc ~= nil end, "every neighbour moves in: the closing ending begins" },
        { nil, function() return V.sc == nil and not V.panel end, "the closing ending is over", 300 },
        { function() B.log("FIN credits " .. tostring(V.credits ~= nil) .. " fin " .. tostring(S.ui.fin)) end, function() return now - B.at > 6 end, "the credits roll" } }
end
function B.scriptUi()
    local function wait(n) return function() return now - B.at > n end end
    local l = { { function() A.cheat("tut"); A.cheat("coins", { n = 5000 }) end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() A.cheat("trees"); A.cheat("mats"); A.cheat("lumber") end, wait(1.5), "neighbours" }, { function() A.cheat("pretty") end, function() return #S.tables > 1 and now - B.at > 1.5 end, "the finished camp" },
        { function() V.sc = nil; A.closeSheet(); if R3 then R3.Look(.5, .55, 1.1) end; cat.x, cat.y = .42, .42; B.log("UI walk") end, function() if not cat.path then A.walkGround(cat.x > .5 and .36 or .64, cat.x > .5 and .5 or .54) end; return now - B.at > 12 end, "UI a walk" } }
    local function show(name, fn) l[#l + 1] = { function() V.panel = nil; A.closeSheet(); fn(); B.log("UI " .. name) end, wait(4), "UI " .. name .. " shown" } end
    local function mail() V.letter = nil; V.att = { state = "ok", can = true, n = 14, l = "030405060107021808091019111213201415211622172324" }; A.attSheet() end   -- (a letter of the look only; the gift is the server's)
    local gx, gy = .3, .42
    l[#l + 1] = { function() if R3 then R3.Look(.5, .5, 1.1) end end, function()
        if A.gramOf() then return true end
        if now - (B.gat or 0) > .3 then B.gat = now; gx = gx + .05; if gx > .75 then gx = .25; gy = gy + .06 end; A.send("Place", { type = "gramophone", x = gx, y = gy }) end
    end, "UI a gramophone" }
    l[#l + 1] = { function() local q = A.gramOf(); B.log("UI gram " .. q.x .. " " .. q.y); if R3 then R3.Look(q.x, q.y, .6) end; cat.x, cat.y = q.x - .1, q.y + .02; A.send("Tune", { tune = "waltz" }); A.sfx("tap") end, wait(5), "UI it plays" }
    l[#l + 1] = { function() B.log("UI tune now " .. tostring(A.tuneNow())); if R3 then R3.Look(.5, .55, 1.1) end; V.lock = false; A.toggleOpen() end, wait(9), "UI the night" }
    show("letter", mail)
    show("letter open", function() mail(); for _, it in ipairs(V.sheet.items) do if it.btn == "출석하기" then it.fn(); break end end end)
    -- the second round's looks: the garland, the light switches by day and by night, the notebook, the neighbours at work
    l = B.looks2(l, show, wait)

    for _, g in ipairs(B.UIGAMES) do show(g, function() P.start({ g }, function() end) end) end
    l[#l + 1] = { function() V.panel = nil; A.closeSheet(); V.lock = false; A.toggleOpen() end, wait(6), "UI the night" }
    return l
end
B.UIGAMES = { "chop", "spear" }
-- (the garland window with 14 charms; the camp with every light effect off, then on; one close look at each place)
function B.looks2(l, show, wait)
    local keep = { l[1], l[2], l[3] }; l = keep
    local garland
    local function look(name, sec, fn) l[#l + 1] = { function() V.panel = nil; A.closeSheet(); fn(); B.log("UI2 " .. name) end, function() garland(); return now - B.at > (sec or 4) end, "UI2 " .. name } end
    local function fx(n) for _, w in ipairs({ "d", "n" }) do for _, k in ipairs(R3.FXKEYS) do R3.FX[w][k] = n end end; R3.Relight() end
    function garland() S.orn = { n = 14, l = "0304050601070218080910191112132014152116221723" .. "24" } end
    local function rounds(w)
        look(w .. " garland", 5, function() fx(2); garland(); cat.x, cat.y = .56, .47; local q = A.garAt(); R3.Look(q.x, q.y - .012, 2.6) end)
        look(w .. " garland from the side", 5, function() R3.Turn(28) end)
        look(w .. " entrance", 5, function() R3.Turn(-28); R3.Look(.48, .9, 1.6); garland() end)
        look(w .. " wide", 5, function() R3.Look(.45, .7, .95); garland() end)
        -- (what a neighbour brings, over and over: the clam, then the carrot from behind the +N pill)
        l[#l + 1] = { function() V.panel = nil; A.closeSheet(); B.log("UI2 " .. w .. " gains") end, function()
            local g = V.gain; if g and now - (B.gainAt or 0) > 1.9 then B.gainAt = now; B.gainN = (B.gainN or 0) + 1; local id, k = "south", "clam"; if B.gainN % 2 == 0 then id, k = "swest", "carrot" end; g.help[id] = -1; g.seen[k] = (S.inv[k] or 0) - 1 end
            garland(); return now - B.at > 9 end, "UI2 gains" }
    end
    rounds("day")
    l[#l + 1] = { function() cat.x, cat.y = .3, .62; R3.Look(.48, .58, 1.5); B.log("UI2 walk") end, function() if not cat.path then A.walkGround(cat.x > .5 and .3 or .68, cat.x > .5 and .62 or .5) end; return now - B.at > 6 end, "UI2 walk" }
    -- (penguins on their way out along the road, from behind and from the front; the showcase of the charms with a common and
    -- a rare one picked, and one not met yet)
    local function leave() V.out = {}; for i = 1, 6 do V.out[i] = { key = "gx" .. i, model = "guest_" .. (i - 1), id = i, x = .44 + (i % 3) * .03, y = .62 + i * .02, tx = .47 + (i % 3) * .02 } end end
    look("guests walk", 3, function() leave(); R3.Look(.48, .86, 2.4) end)
    look("guests walk, from the front", 3, function() R3.Turn(150); leave() end)
    look("guests back", 1, function() R3.Turn(-150) end)
    look("charms", 5, function() garland(); A.ornSheet() end)
    look("charms, a rare one", 4, function() A.ornSheet(); V.ornPick = 18 end)
    look("charms, not met yet", 4, function() A.ornSheet(); V.ornPick = 24 end)
    look("wardrobe, no clothes", 5, function() A.openWard() end)
    look("wardrobe closed", 1, function() V.ward = nil; V.wardGo = nil end)
    look("garland window", 5, function() garland(); V.letter = nil; V.att = { state = "ok", can = true, n = 14, l = S.orn.l }; A.attSheet() end)
    l[#l + 1] = { function() A.closeSheet(); R3.Look(.46, .86, 1.3); V.lock = false; A.toggleOpen() end, wait(12), "UI2 the night" }
    look("night guests", 6, function() R3.Look(.5, .62, 2.2) end)
    look("night guests, edge light 3", 6, function() R3.FX.n.rim = 3; R3.Relight() end)
    rounds("night")
    return l
end
function B.scriptGuide()
    return { { nil, function() return V.sc ~= nil and V.sc.which == "guide" end, "the guide's scene begins", 60 }, { nil, function() return V.sc == nil end, "it is over", 90 },
        { nil, function() return now - B.at > 8 end, "the card and the arrow" }, { function() A.walkGround(.62, .5) end, function() return now - B.at > 1.4 and not cat.path end, "a walk round the fire" },
        { function() A.walkGround(.42, .6) end, function() return now - B.at > 3 and not cat.path end, "back, till its paw prints are gone" },
        { function() P.start({ "spear" }, function() end) end, function() return now - B.at > 8 end, "the harpoon" } }
end
-- ---- The characters, the peak and the menu (Scene marker FM_Demo_talk, 2026-12-24): four tables, every neighbour at
-- home, the cat and then a neighbour are tapped, the night opens and its peak's party comes, then 출석 (its present is
-- taken) and 상점 are opened from the menu. Logs "[FM_DEMO] TALK ...". ----
function B.scriptTalk()
    local function acts() local l = {}; for k, a in pairs(V.acts or {}) do l[#l + 1] = tostring(k) .. "=" .. tostring(a.text) end; return table.concat(l, " / ") end
    local function wait(n) return function() return now - B.at > n end end
    local function icon(name) for _, b in ipairs(V.buttons) do if b.hud == name then A.tap(b.x + b.w / 2, b.y + b.h / 2); return true end end; B.log("TALK no icon " .. name) end
    return {
        { function() A.cheat("tut"); A.cheat("coins", { n = 5000 }) end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() A.cheat("trees"); A.cheat("mats"); A.cheat("lumber") end, function() return S.nb ~= nil and next(S.nb) ~= nil and now - B.at > 1.5 end, "every neighbour moves in" },
        { function() A.cheat("pretty") end, function() return #S.tables > 1 and now - B.at > 1.5 end, "the finished camp" },
        { function() if R3 then R3.Look(.5, .55, 1.15) end end, wait(1), "the hall" },
        { function() icon("hudshop") end, function() return V.ward and now - B.at > 5 end, "the shop opens" },
        { function() V.ward = nil end, function() return not V.wardCam and now - B.at > 1 end, "the camp is back" },
        { function() icon("hudatt") end, function() return V.sheet ~= nil and now - B.at > 3 end, "the attendance opens" },
        { function() for _, it in ipairs(V.sheet.items) do if it.btn == "출석하기" then it.fn(); break end end end, function() return now - B.at > 4 end, "the letter is read" },
        { function() for _, it in ipairs(V.sheet.items) do if it.btn == "선물 받기" then it.fn(); break end end end, function() return not A.attCan() and now - B.at > 3 end, "today's present is taken" },
        { function() A.closeSheet() end, wait(.5), "it closes" },
        { function() local x, y = A.px(cat.x, cat.y, .9); A.tap(x, y); B.log("TALK cat " .. acts()) end, wait(3), "the cat is tapped" },
        { function() for _, p in ipairs(A.folk()) do if p.nb then A.poke(p); break end end; local src = A.source("CR_Voice_" .. (V.mumI or 0)); B.log("TALK neighbour " .. acts() .. " | voice " .. tostring(V.mumI) .. " source " .. tostring(src ~= nil) .. " at " .. tostring(V.mumAt)) end, wait(3), "a neighbour is tapped" },
        { function() A.tap(W - 110, H - 50) end, function() return S.open end, "the night opens" },
        { function() V.visitAt = now end, function() return S.peak == 2 end, "the peak begins", 90 },
        { nil, function() if now - (B.sayAt or 0) > 1.5 then B.sayAt = now; B.log("TALK guests " .. #S.guests .. " " .. acts()) end; return now - B.at > 16 end, "the party chats" },
        { function() A.openShop() end, function() return V.shopMenu and now - B.at > 3 end, "the gem shop's window" },
        { function() A.closeSheet() end, function() return V.sheet == nil and not V.shopMenu end, "it closes" } }
end
-- ---- Selling to the peddler (Scene marker FM_Demo_ped, 2026-12-28): the peddler is tapped, the 팔기 tab, one fish by a
-- double tap, then as many clams as it still takes, all by touches at the drawn buttons; what the server's camp has then.
-- Then the fertiliser (2026-12-29): a used-up garden, a bag of it by a touch, and the garden is gathered from again.
-- Logs "[FM_DEMO] PED ...". ----
function B.scriptPed()
    local function wait(n) return function() return now - B.at > n end end
    local function bag(what) B.log("PED " .. what .. ": coins " .. S.coins .. " fish " .. S.inv.fish .. " clam " .. S.inv.clam .. " left " .. tostring(S.ui.sell and S.ui.sell.left)) end
    -- the drawn button of the row of ingredient k (nil: the tab 팔기)
    local function press(k, i, times)
        local fn; for _, it in ipairs(V.sheet.items) do if k and (it.item == k or it.row and it.row:find(k, 1, true)) then fn = it.btns[i][2] elseif not k and it.tabs then fn = it.btns[i][2] end end
        for _, b in ipairs(V.buttons) do if b.fn == fn and b.on then for _ = 1, times or 1 do A.tap(b.x + b.w / 2, b.y + b.h / 2) end; return end end
        B.log("FAILED: no button " .. tostring(k) .. " " .. i)
    end
    local was, g, left
    local function garden() for _, p in ipairs(S.placed) do if g and p.id == g or not g and p.type == "garden" then return p end end end
    -- one try of the garden every .6 s until it is empty
    local function useUp() if garden().stock > 0 and now - (B.gat or 0) > .6 then B.gat = now; A.send("GatherStart", { spot = g }, function() A.send("GatherDone", { score = 80 }) end) end; return garden().stock == 0 and now - B.gat > 1 end
    local function plot(what) B.log("PED " .. what .. ": garden " .. garden().stock .. " tries left " .. A.usesLeft("carrot") .. " carrots " .. S.inv.carrot) end
    return {
        { function() A.cheat("tut") end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() for _ = 1, 3 do A.cheat("mats") end; A.cheat("lumber"); A.cheat("flag", { key = "peddler" }) end, function() return A.peddler() and S.inv.fish >= 7 and now - B.at > 1.5 end, "the peddler is here, the bag is full" },
        { function() A.closeSheet(); if R3 then R3.Look(C.peddler.x - .05, C.peddler.y + .06, 1.4) end end, wait(2), "a look at it" },
        { function() A.tap(A.plotAt(C.peddler)) end, function() return V.sheet and V.sheet.title == "행상" and now - B.at > 4 end, "tapped, the window opens on 사기" },
        { function() press(nil, 2) end, function() return V.pedTab == 2 and now - B.at > 5 end, "the tab 팔기" },
        { function() was = { S.coins, S.inv.fish }; bag("before"); press("fish", 1, 2) end, function() return S.inv.fish == was[2] - 1 and S.coins == was[1] + S.ui.sell.price.fish and now - B.at > 5 end, "one fish sold by a double tap" },
        { function() was = { S.coins, S.inv.clam, S.ui.sell.left }; bag("one fish"); press("clam", 2) end, function() return S.inv.clam == was[2] - was[3] and S.coins == was[1] + was[3] * S.ui.sell.price.clam and S.ui.sell.left == 0 and now - B.at > 6 end, "the rest of the day in clams" },
        { function() bag("all sold"); A.closeSheet() end, wait(2), "it closes" },
        { function() A.cheat("pretty") end, function() return #S.tables > 1 and garden() ~= nil and now - B.at > 1.5 end, "the finished camp" },
        { nil, function()
            for _, o in ipairs(S.ui.ped or {}) do if o.key == "fert" then return true end end
            if now - (B.gat or 0) > .5 then B.gat = now; A.cheat("day") end
        end, "a day with fertiliser", 90 },
        { function() local q = garden(); g = q.id; if R3 then R3.Look(q.x, q.y, 1.8) end end, function() return useUp() and now - B.at > 5 end, "the garden is used up" },
        { function() left = A.usesLeft("carrot"); plot("used up"); A.peddlerSheet() end, wait(3), "the window again" },
        { function() press("비료", 1) end, function() return garden().stock > 0 end, "fertiliser by a touch" },
        { function() A.closeSheet() end, function() return A.usesLeft("carrot") == left + garden().stock and now - B.at > 4 end, "the garden can be gathered from again" },
        { function() plot("fertilised") end, function() return useUp() and A.usesLeft("carrot") == left and now - B.at > 4 end, "and is used up" },
        { function() plot("gathered") end, wait(1), "done" } }
end
-- ---- Two players (Scene marker FM_Demo_duofin, 2026-12-24; editor.play_test with launcherCount 1): player 1 makes the
-- room and player 2 joins with its code (A.demoParty), then each client plays its own part: a shared mini-game, a night
-- (1 cooks, 2 serves, cleans and starts the next day), both endings watched by both, the friend's place on the cape, and
-- the friend leaving. Logs "[FM_DEMO] P1 ..." and "P2 ..." (the second player's lines are passed on to the first). ----
function B.scriptDuo()
    B.duoN = (V.menuN or 1) <= 1 and 1 or 2
    local one = B.duoN == 1
    local function wait(n) return function() return now - B.at > n end end
    local function sum() return "day " .. S.day .. " coins " .. S.coins .. " open " .. tostring(S.open) .. " ended " .. tostring(S.ended) .. " ext " .. tostring(S.ext) .. " fin " .. tostring(S.fin) .. " show " .. tostring(S.show) .. " mode " .. tostring(V.mode) end
    local function peer() for _, o in pairs(peers) do return string.format("%.2f,%.2f", o.tx or o.x, o.ty or o.y) end; return "nobody" end
    local function both(which, first, name)
        return { { first, function() return V.sc ~= nil and V.sc.which == which end, name .. " begins", 60 },
            { nil, function() return V.sc == nil and not V.panel end, name .. " is over", 300 } }
    end
    local st = {}
    local function add(...) st[#st + 1] = { ... } end
    local function all(l) for _, s in ipairs(l) do st[#st + 1] = s end end
    add(nil, A.online, "the friend is in the room", 200)
    add(function() if one then A.cheat("tut"); A.cheat("coins", { n = 90000 }) end end, function() return not A.guideOn() and now - B.at > 2 end, "the guide is skipped")
    add(function() if one then B.log("DUO " .. sum()); for _, s in ipairs(A.spots()) do if s.node == "clam" then A.useSpot(s); break end end end end,
        function() return (B.hadPanel or -1) > B.at end, "the shared clams are played", 90)
    add(function() B.log("DUO clams " .. S.inv.clam .. " say " .. tostring(V.toast and V.toast.t)); if one then for _, k in ipairs({ "mats", "refill" }) do A.cheat(k) end end end, wait(3), "materials")
    add(function() if one then A.toggleOpen() end end, function() return S.open end, "the night opens")
    add(nil, function() local g = S.guests[1]; return g and g.state == "sit" end, "a guest sits", 60)
    add(function() if one then B.log("DUO order " .. tostring(S.guests[1].dish)); A.cook(S.guests[1].dish) end end, function() return (B.hadPanel or -1) > B.at end, "the shared pan is played", 150)
    add(function() B.log("DUO plates " .. #S.plates) end, function()
        if not one and not B.fed and not V.lock and not cat.path then for _, g in ipairs(S.guests) do if g.state == "sit" and A.hasPlate(g.dish) then B.fed = true; A.serveGuest(g); break end end end
        for _, g in ipairs(S.guests) do if g.state == "eat" then return true end end
        for _, t in ipairs(S.tables) do if t.dirty then return true end end
    end, "player 2 serves", 40)
    add(nil, function()
        for i, t in ipairs(S.tables) do if t.dirty then if not one then B.dirt = true; A.cleanTable(i) end; return false end end
        return now - B.at > 14
    end, "player 2 cleans", 60)
    add(function() B.log("DUO " .. sum()); if one and S.open and not S.closing then A.toggleOpen() end end, function()
        if not one then for i, t in ipairs(S.tables) do if t.dirty then A.cleanTable(i) end end end
        return S.settle ~= nil and V.sheet ~= nil and V.sheet.settle ~= nil
    end, "the settlement window", 90)
    add(function() B.day0 = S.day end, wait(4), "the settlement is read")
    add(function() if not one then for _, it in ipairs(V.sheet and V.sheet.items or {}) do if it.btn == "다음 날" then it.fn(); break end end end end, function() return S.settle == nil and S.day > (B.day0 or 0) and not (V.sheet and V.sheet.settle) end, "player 2 starts the next day, both windows gone")
    add(function() A.closeSheet(); if one then A.cheat("rep", { n = 20000 }) end end, wait(3), "the rating")
    all(both("mallow", function() if one then A.party((C.nbOrder or {})[1]) end end, "the marshmallow ending"))
    add(nil, function() return S.ext == true and V.sheet ~= nil end, "the expansion's window", 200)
    add(function() B.log("DUO window " .. tostring(V.sheet.title) .. " " .. sum()) end, wait(4), "the window is read")
    add(function() A.closeSheet(); if not one then A.walkTo(1.2, -.5) end end, wait(9), "player 2 walks to the cape")
    add(function() B.log(string.format("DUO me %.2f,%.2f friend %s", cat.x, cat.y, peer())); if one and R3 then R3.Look(1.1, -.42, 1.4); R3.Clamp() end end, wait(8), "the friend on the cape")
    local order = C.nbOrder or {}
    for i = 2, #order - 1 do add(function() if one then A.party(order[i]) end end, function() return S.nb and S.nb[order[i]] ~= nil and now - B.at > 1.5 end, "neighbour " .. order[i]) end
    add(function() A.closeSheet() end, wait(3), "windows closed")
    all(both("fin", function() A.closeSheet(); if one then A.party(order[#order]) end end, "the closing ending"))
    add(function() B.log("DUO " .. sum()) end, wait(one and 8 or 4), "after the closing ending", 60)
    if one then add(nil, function() return not A.online() end, "the friend has left", 60); add(function() B.log("DUO alone " .. sum()) end, wait(3), "alone in the camp")
    else add(function() A.closeSheet(); B.log("DUO leaves " .. tostring(A.canLeave())); V.demoOver = true; A.leave() end, wait(3), "player 2 leaves") end
    return st
end
function B.scriptNbHome()
    local st = {
        { function() A.cheat("tut"); A.cheat("coins", { n = 5000 }) end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() A.cheat("trees") end, function() return S.nb ~= nil and next(S.nb) ~= nil end, "every neighbour moves in" } }
    for _, id in ipairs(C.nbOrder or {}) do
        st[#st + 1] = { function()
            local h, z = S.nb and S.nb[id], C.nb[id]
            if type(h) == "table" and h.x then
                B.log("NBHOME " .. id .. " " .. tostring(z.nbm) .. " at " .. string.format("%.2f,%.2f", h.x, h.y))
                R3.Look(h.x, h.y + .05, 1.6); R3.Clamp()
            else B.log("NBHOME " .. id .. " no house") end
        end, function() return now - B.at > 6 end, "the house of " .. id }
    end
    -- (2026-12-12, houses moved to the camp side) then the whole camp from above, near and wide: every neighbour round it
    for i, v in ipairs({ { .45, .12, 1 }, { .2, .45, 1 }, { .1, .85, .7 } }) do
        st[#st + 1] = { function() B.log("NBHOME view " .. i); R3.Look(v[1], v[2], v[3]); R3.Clamp() end, function() return now - B.at > 8 end, "the camp view " .. i }
    end
    return st
end
function B.fpsAt(where) B.fpsW = where; B.fpsT = nil end
function B.scriptLight()
    local function wait(n) return function() return now - B.at > n end end
    local steps = { { function() A.cheat("tut") end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() if R3 then R3.Face(0); R3.Look(.5, .5, 1) end end, wait(3), "the opening view" },
        { function() B.fpsAt("empty_day") end, wait(13), "frames: the empty camp by day" },
        { function() A.cheat("all") end, wait(4), "the finished camp (cheat all)" },
        -- 2026-11-29: the two lights the showcase lacks, by the big campfire, and a close look at its flames and the stone paths
        { function() A.send("Place", { type = "streetlight", x = .15, y = 1.3 }, function(r) B.log("LIGHT place streetlight " .. tostring(r.ok) .. " " .. tostring(r.say)) end)
            A.send("Place", { type = "lights", x = .35, y = 1.31 }, function(r) B.log("LIGHT place lights " .. tostring(r.ok) .. " " .. tostring(r.say)) end) end, wait(2), "a street light and string lights" },
        { function() if R3 then R3.Look(.25, 1.28, 1.6) end; B.log("LIGHT fire_day") end, wait(8), "the fires by day, close" },
        { function() if R3 then R3.Look(.3, 1.1, .6); R3.Clamp() end; B.fpsAt("full_wide_day"); B.log("LIGHT 2_1") end, wait(13), "frames: the finished camp, wide, by day" },
        { function() if R3 then R3.Look(.5, .6, 1) end; B.fpsAt("full_day"); B.log("LIGHT 2_2") end, wait(13), "frames: the finished camp by day" } }
    for _, l in ipairs(B.LIGHTS) do
        steps[#steps + 1] = { function() if R3 then R3.sunK, R3.skyK = l[1], l[2]; R3.Relight() end; B.log("LIGHT " .. l[1] .. "_" .. l[2]) end, wait(20), "light " .. l[1] .. " / " .. l[2] }
    end
    -- and the night (logged "LIGHT 0_0")
    steps[#steps + 1] = { function() A.toggleOpen() end, function() return S.open end, "the night opens" }
    steps[#steps + 1] = { nil, wait(8), "dusk passes" }
    steps[#steps + 1] = { function() B.fpsAt("full_night"); B.log("LIGHT 0_0") end, wait(13), "frames: the finished camp by night" }
    steps[#steps + 1] = { function() if R3 then R3.Look(.25, 1.28, 1.6) end; B.log("LIGHT fire_night") end, wait(10), "the fires and lamps by night, close" }
    steps[#steps + 1] = { function() if R3 then R3.Look(.3, 1.1, .6); R3.Clamp() end; B.fpsAt("full_wide_night"); B.log("LIGHT 2_3") end, wait(13), "frames: the finished camp, wide, by night" }
    return steps
end
-- ---- Decorations (Scene marker FM_Demo_deco, 2026-11-24): with cheats for money and rating, every decoration is put
-- down through the hand (putStart, putDone), ground tiles are painted by a drag, the peddler-only ones are bought from
-- the peddler (days skipped until it brings each). After each one the camera comes close to it and logs
-- "[FM_DEMO] DECO SHOT <type>" (a capture is taken then), then the mood and the tip, the camp by day and by night. ----
function B.scriptDeco()
    local function wait(n) return function() return now - B.at > n end end
    local function dlog(s) B.log("DECO " .. s) end
    local function count(t) local n = 0; for _, q in ipairs(S.placed or {}) do if q.type == t then n = n + 1 end end; return n end
    local function mood() local u = S.ui or {}; return tostring(u.mood) end
    local function last(t) local f; for _, q in ipairs(S.placed or {}) do if q.type == t then f = q end end; return f end
    -- a spot of open meadow north of the forest for each one, apart from the others (the camera faces north: things
    -- further south hide behind the front trees); the free place nearest it is taken
    local GRID = {}
    for _, y in ipairs({ .48, .58, .68, .78 }) do for _, x in ipairs({ .26, .34, .42, .50, .58, .66 }) do if not (y == .58 and (x == .42 or x == .50)) then GRID[#GRID + 1] = { x, y } end end end
    local gi = 0
    local function spot() gi = gi + 1; return GRID[(gi - 1) % #GRID + 1] end
    local steps = {
        { function() A.cheat("tut"); A.cheat("lumber"); A.cheat("mats"); A.cheat("coins", { n = 5000 }); A.cheat("flag", { key = "peddler" }); A.cheat("rep", { n = 11000 }) end,
            function() return not A.guideOn() and S.coins >= 5000 and (S.repBest or 0) >= 140 end, "guide skipped, 5000 G, rating 140, the peddler every day" },
        { function() V.mode = "solo"; A.buildGame("FixStart", {}) end, function() return V.panel ~= nil or S.builds.workshop == true end, "the repair game opens" },
        { nil, function() return S.builds.workshop == true and not V.panel and not cat.path end, "the workshop is mended" },
        { function() if R3 then R3.Look(.36, .62, 1) end end, wait(1), "the camp in view" } }
    -- 2026-11-29: the ending's lock comes off (cheat ended, then Expand), building costs nothing and skips its game. Then
    -- the tabs of the decorating window (light, floor, prop) and of the facilities (hall, beach, forest), a log seat
    -- turned in hand a quarter at a time, and the facilities of the new models (chair, cookie wagon, yacht, log table)
    -- found a free place by the server, turned once and put up. Logs "DECO TAB / TURN / TURNED / FAC".
    steps[#steps + 1] = { function() A.cheat("ended"); A.cheat("flag", { key = "bfree" }); A.cheat("flag", { key = "bskip" }) end,
        function() return S.ended == true and S.cheat ~= nil and S.cheat.bfree == true and S.cheat.bskip == true end, "ended, free and quick building" }
    steps[#steps + 1] = { function() A.send("Expand", {}) end, function() return S.ext == true end, "the lock comes off" }
    -- 2026-11-29 (second pass, all within the first ~100 s): the camp without the start's campfire ring, logs, woodpile
    -- and lantern posts; the build window over its tabs and pages at one size (gathering by zone; logs its height); a
    -- row of fences painted by one drag at a turn, the middle one wiped again with 지우기 before anything is laid, and
    -- the other two laid by the green button with nothing left in hand. Logs "DECO CAMP / TAB / PROPPAINT / WIPE / PROPLAID".
    steps[#steps + 1] = { function() if R3 then R3.Face(0); R3.Look(.5, .62, 1.1) end; dlog("CAMP hall: land things " .. #(V.land or {})) end, wait(7), "the camp: no campfire ring, logs or woodpile" }
    steps[#steps + 1] = { function() if R3 then R3.Look(.5, 1.2, 1.1); R3.Clamp() end; dlog("CAMP road") end, wait(7), "the guests' road: no lantern posts" }
    for _, tb in ipairs({ { 1, "beach" }, { 1, "forest" }, { 2, "hall", 1 }, { 2, "hall", 2 }, { 2, "forest" }, { 3, "light" }, { 3, "prop", 1 }, { 3, "prop", 2 }, { 3, "prop", 3 } }) do
        steps[#steps + 1] = { function()
            A.buildSheet(tb[1], tb[2], tb[3])
            local _, total = A.sheetHeights(V.sheet or { items = {} })
            dlog("TAB " .. tb[1] .. " " .. tb[2] .. " page " .. tostring(V.pages and V.pages[tb[1] .. ":" .. tb[2]]) .. " items " .. #((V.sheet or {}).items or {}) .. " height " .. total)
        end, wait(4), "tab " .. tb[2] }
    end
    -- (2026-12-13) the compact windows: the workshop, the reputation and the settings window, 4 s each (logs DECO SHEET)
    for _, sw in ipairs({ { A.shopSheetV2, "workshop" }, { A.starSheet, "star" }, { A.settingsSheet, "settings" }, { A.nbSheet, "nb" }, { A.cheatSheet, "cheat" } }) do
        steps[#steps + 1] = { function() A.closeSheet(); sw[1](); dlog("SHEET " .. sw[2] .. " " .. tostring(V.sheet and V.sheet.title)) end, wait(4), "window " .. sw[2] }
    end
    steps[#steps + 1] = { function() A.closeSheet() end, wait(.5), "the window closed" }
    -- fences painted along a row (a fence's foot is .032 x .04: one every third cell of the drag), turned once
    local row = { .26, .52 }
    local function dragOver(from, to, n, after)
        return { function()
            B.gi = 0; B.gt = now
            if R3 then V.raw = R3.Screen(R3.World(from[1], from[2], 0)) end
            local sx, sy = A.px(from[1], from[2]); A.putPointer("down", sx, sy)
        end, function()
            if not V.place then return true end
            if now - (B.gt or 0) < .2 then return false end
            B.gt = now; B.gi = B.gi + 1
            if B.gi > n then A.putPointer("up", 0, 0); return true end
            local x, y = from[1] + (to[1] - from[1]) * B.gi / n, from[2] + (to[2] - from[2]) * B.gi / n
            if R3 then V.raw = R3.Screen(R3.World(x, y, 0)) end
            local sx, sy = A.px(x, y); A.putPointer("move", sx, sy)
            return false
        end, after }
    end
    local function cells() local p = V.place; return p and p.cells and #p.cells or 0 end
    steps[#steps + 1] = { function() B.c0 = count("fence"); B.dt0 = now; if R3 then R3.Look(row[1] + .1, row[2] + .02, 2.2) end; A.putStart("fence", { x = row[1], y = row[2] }) end,
        function() local p = V.place; return (p and p.ok == true) or now - B.dt0 > 8 end, "a fence in hand" }
    steps[#steps + 1] = { function() A.turnPlace(); dlog("TURN fence " .. tostring(V.place and V.place.r)) end, wait(2), "the fence turned" }
    steps[#steps + 1] = dragOver({ row[1], row[2] }, { row[1] + C.snap.dx * 8, row[2] }, 8, "a drag along a row paints fences")
    steps[#steps + 1] = { function() dlog("PROPPAINT fence cells " .. cells() .. " laid while dragging " .. (count("fence") - B.c0)) end, wait(4), "the painted fences shown, not laid" }
    -- 지우기 on (its button on the placing screen), a drag over the middle one wipes it, 지우기 off again
    steps[#steps + 1] = { function() local p = V.place; if p then A.putPointer("down", A.wipeX(p), H - 66); A.putPointer("up", A.wipeX(p), H - 66) end; dlog("WIPE on " .. tostring(V.place and V.place.wipe)) end, wait(3), "지우기 on" }
    steps[#steps + 1] = dragOver({ row[1] + C.snap.dx * 2, row[2] }, { row[1] + C.snap.dx * 4, row[2] }, 2, "a drag over the middle fence wipes it")
    steps[#steps + 1] = { function() dlog("WIPE cells left " .. cells() .. " laid " .. (count("fence") - B.c0)) end, wait(4), "two painted fences left" }
    steps[#steps + 1] = { function() local p = V.place; if p then A.putPointer("down", A.wipeX(p), H - 66); A.putPointer("up", A.wipeX(p), H - 66) end; dlog("WIPE off " .. tostring(V.place and V.place.wipe)) end, wait(2), "지우기 off" }
    steps[#steps + 1] = { function() B.dt0 = now; A.putPointer("down", W - 92, H - 66); A.putPointer("up", W - 92, H - 66) end, function() return count("fence") >= B.c0 + 2 or now - B.dt0 > 6 end, "the green button lays them" }
    steps[#steps + 1] = { function()
        local rs = {}; for _, q in ipairs(S.placed or {}) do if q.type == "fence" then rs[#rs + 1] = tostring(q.r) end end
        dlog("PROPLAID fence " .. (count("fence") - B.c0) .. " turns " .. table.concat(rs, ",") .. " still in hand " .. tostring(V.place ~= nil))
    end, wait(5), "the fences stand, nothing in hand" }
    for _, t in ipairs({ "bench", "dock", "tent", "table" }) do
        local function n() return t == "table" and #S.tables or count(t) end
        steps[#steps + 1] = { function() B.dt0 = now; B.c0 = n(); A.putStart(t) end, function() local p = V.place; return (p and p.ok == true) or now - B.dt0 > 8 end, t .. " in hand" }
        steps[#steps + 1] = { function() A.turnPlace(); local p = V.place; if p and p.x and R3 then R3.Look(p.x, p.y - .02, 2.6) end; dlog("FAC " .. t .. " in hand r " .. tostring(p and p.r)) end, wait(3), t .. " turned in hand" }
        steps[#steps + 1] = { function() B.dt0 = now; A.putDone() end, function() return n() > B.c0 or now - B.dt0 > 8 end, t .. " built" }
        steps[#steps + 1] = { function()
            local q = t == "table" and S.tables[#S.tables] or last(t); V.place = nil
            if q and R3 then R3.Look(q.x, q.y - .02, 2.6) end
            dlog("FAC " .. t .. " built " .. tostring(n() > B.c0) .. (q and string.format(" at %.3f,%.3f r %s", q.x, q.y, tostring(q.r)) or ""))
        end, wait(5), t .. " shown" }
    end
    -- the camera close on the newest one of t, the capture taken, then on to a fresh piece of ground for the next
    local function shot(t)
        steps[#steps + 1] = { function()
            local q = last(t)
            if q and R3 then R3.Look(q.x, q.y - .02, 2.6) end
            dlog("SHOT " .. t .. " placed " .. count(t) .. " mood " .. mood() .. (q and string.format(" at %.3f,%.3f", q.x, q.y) or " none"))
        end, wait(8), t .. " shown" }
    end
    local function put(t)
        local at = spot()
        steps[#steps + 1] = { function() B.c0 = count(t); B.dt0 = now; if R3 then R3.Look(at[1], at[2], 1.3) end; A.putStart(t, { x = at[1], y = at[2] }) end, function()
            local p = V.place
            if not p then if now - B.dt0 > 3 then dlog("no place for " .. t .. ": " .. tostring(V.toast and V.toast.t)); return true end; return false end
            return p.ok == true or now - B.dt0 > 8
        end, t .. " in hand" }
        steps[#steps + 1] = { function() if V.place then B.dt0 = now; A.putDone() end end, function()
            return count(t) > B.c0 or not V.place or now - B.dt0 > 8
        end, t .. " put down" }
        steps[#steps + 1] = { function() V.place = nil end, wait(.5), t .. " hands free" }
        shot(t)
    end
    for _, t in ipairs(C.decOrder) do local d = C.dec[t]; if not d.ground and not d.ped then put(t) end end
    -- ground tiles: one tap, then a drag along a row paints a tile in every new cell
    for _, t in ipairs({ "path", "stonepath", "flowers", "sand" }) do
        local at = spot()
        steps[#steps + 1] = { function() B.c0 = count(t); B.dt0 = now; if R3 then R3.Look(at[1], at[2], 1.3) end; A.putStart(t, { x = at[1], y = at[2] }) end, function() local p = V.place; return (p and p.ok == true) or now - B.dt0 > 8 end, t .. " in hand" }
        steps[#steps + 1] = { function()
            -- the land point under a finger is read from the real screen position (V.raw), so it is set as a finger would
            local p = V.place; if not p then return end
            B.gx, B.gy = p.x, p.y; if R3 then V.raw = R3.Screen(R3.World(p.x, p.y, 0)) end
            local sx, sy = A.px(p.x, p.y); A.putPointer("down", sx, sy); B.gi = 0
        end, function()
            if not V.place then return true end
            if now - (B.gt or 0) < .25 then return false end
            B.gt = now; B.gi = B.gi + 1
            if B.gi > 4 then A.putPointer("up", 0, 0); return true end
            local gx = B.gx + C.snap.dx * B.gi
            if R3 then V.raw = R3.Screen(R3.World(gx, B.gy, 0)) end
            local sx, sy = A.px(gx, B.gy); A.putPointer("move", sx, sy)
            return false
        end, t .. " dragged along a row" }
        steps[#steps + 1] = { function() dlog("PREVIEW " .. t) end, wait(3), t .. " the painted cells shown, not laid" }
        -- the drag only shows the cells; the first kind is also dropped with the red X (nothing may be laid), then painted
        -- again and laid with the green button
        steps[#steps + 1] = { function()
            local p = V.place; local n = p and p.cells and #p.cells or 0
            dlog("PAINT " .. t .. " cells " .. n .. " laid while dragging " .. (count(t) - B.c0))
            if t == "path" and p then
                local cells = p.cells; A.putPointer("down", W - 92 - 113, H - 66); A.putPointer("up", W - 92 - 113, H - 66)
                dlog("CANCEL " .. t .. " " .. ((V.place == nil and count(t) == B.c0) and "ok" or "BAD") .. " · " .. tostring(V.toast and V.toast.t))
                A.putStart(t, { x = at[1], y = at[2] }); V.place.cells = cells
            end
            B.dt0 = now; if V.place then A.putDone() end
        end, function() return count(t) > B.c0 or now - B.dt0 > 6 end, t .. " laid with the green button" }
        steps[#steps + 1] = { function() dlog("LAID " .. t .. " " .. (count(t) - B.c0)); V.place = nil end, wait(1.5), t .. " let go" }
        shot(t)
    end
    -- the peddler-only ones: today's goods are drawn by chance, so days are skipped (cheat) until it brings this one
    for _, t in ipairs(C.decOrder) do
        if C.dec[t].ped then
            local at = spot()
            steps[#steps + 1] = { function() B.dn = 0; B.dt0 = now end, function()
                for _, o in ipairs((S.ui and S.ui.ped) or {}) do if o.key == t then return true end end
                if now - B.dt0 < .9 then return false end
                B.dt0 = now; B.dn = B.dn + 1; if B.dn > 36 then dlog("the peddler never brought " .. t); return true end
                A.cheat("day"); return false
            end, "a day the peddler brings " .. t }
            steps[#steps + 1] = { function()
                B.c0 = count(t); B.dt0 = now; B.pr = nil
                A.send("BuyPed", { key = t }, function(r)
                    B.pr = r
                    if r.place then A.putStart(r.place, { free = true, x = at[1], y = at[2] }); V.place.id = nil; V.place.table = nil end
                end)
            end, function() if B.pr and not B.pr.place then return true end; local p = V.place; return (p and p.ok == true) or now - B.dt0 > 8 end, t .. " bought" }
            steps[#steps + 1] = { function() if V.place and V.place.ok then A.putDone() end end, function() return count(t) > B.c0 or now - B.at > 4 end, t .. " put down" }
            steps[#steps + 1] = { function() V.place = nil end, wait(.5), t .. " hands free" }
            shot(t)
        end
    end
    steps[#steps + 1] = { function()
        local n = {}; for _, q in ipairs(S.placed or {}) do n[q.type] = (n[q.type] or 0) + 1 end
        local l = {}; for _, t in ipairs(C.decOrder) do l[#l + 1] = t .. "=" .. (n[t] or 0) end
        dlog("ALL " .. table.concat(l, " ") .. " | mood " .. mood() .. " coins " .. S.coins)
        A.buildSheet(3, "prop")
    end, wait(12), "the decoration tab with the mood" }
    steps[#steps + 1] = { function() A.closeSheet(); if R3 then R3.Look(.42, .72, .75); R3.Clamp() end; dlog("LOOK DAY") end, wait(10), "the camp by day" }
    steps[#steps + 1] = { function() if R3 then R3.Look(.5, .5, 1) end; A.toggleOpen() end, function() return S.open end, "the night opens" }
    steps[#steps + 1] = { function() if R3 then R3.Look(.42, .72, .9); R3.Clamp() end; dlog("LOOK NIGHT") end, wait(10), "the camp by night" }
    return steps
end
function B.script()
    return {
        { function() V.mode = "solo"; B.tapSpot(.875, .64) end, function() return V.panel ~= nil or S.inv.clam > 0 end, "clam spot opens its panel" },
        { nil, function() return not V.panel and not cat.path and S.inv.clam > 0 end, "clams reach the store" },
        { function() A.tap(W - 110, H - 50) end, function() return S.open end, "the shift opens" },
        { nil, function() for _, g in ipairs(S.guests) do if g.state == "sit" then return true end end; return false end, "a guest sits down" },
        { function() B.tapSpot(.58, .25) end, function() return V.sheet ~= nil end, "the cooking sheet opens" },
        { function() for _, b in ipairs(V.buttons) do if b.layer == 1 and b.on then A.tap(b.x + 5, b.y + 5); break end end end, function() return V.panel ~= nil or #S.plates > 0 end, "cooking starts" },
        { nil, function() return not V.panel and #S.plates > 0 and not cat.path end, "a plate waits on the counter" },
        { function() for _, g in ipairs(S.guests) do local v = V.gv[g.id]; if v and g.state == "sit" then local ux, uy = A.bubbleAt(v); A.tap(ux, uy); break end end end, function() return S.rep > 0 end, "the guest is served" },
        { nil, function() return S.tables[1].dirty ~= nil and not cat.path and not V.lock end, "the table is left dirty" },
        { function() local tx, ty = A.tableAt(S.tables[1]); A.tap(tx, ty - 10) end, function() return S.coins > 0 end, "clearing the table pays" },
        { nil, function() return not cat.path and not V.lock end, "the cat is back" },
        { function() A.startPlace(0) end, function() return now - B.at > 6 end, "the table placement view shows" },
        { function() A.placePointer("down", .615 * W, .64 * H + 10); A.placePointer("up", 0, 0) end, function() return V.place ~= nil and abs(V.place.x - .615) < .001 and now - B.at > 3 end, "the ghost table follows a tap" },
        { function() A.endPlace(false) end, function() return V.place == nil end, "placement cancelled" },
        -- the guide lets only its own step through, so the rest of the tour skips it first
        { function() A.send("SkipGuide", {}) end, function() return not A.guideOn() end, "the guide is skipped" },
        { function() B.tapSpot(.198, .2) end, function() return V.sheet ~= nil end, "the workshop sheet opens" },
        { nil, function() return now - B.at > 7 end, "the workshop sheet stays up" },
        -- Quick placing (2026-11-27): 짓기 puts the garden in hand, the server finds a free place, the green button builds it there
        { function() A.closeSheet(); A.cheat("build", { id = "workshop" }); A.cheat("lumber"); A.cheat("coins", { n = 200 }) end,
            function() return S.builds.workshop == true and S.inv.wood >= 2 and S.coins >= 30 end, "the workshop is mended for the placing check" },
        { function() A.putQuick("garden") end, function() return V.place ~= nil and V.place.quick and V.place.ok == true end, "the garden is in hand on a free place" },
        { nil, function() return now - B.at > 3 end, "the placing view stays up" },
        { function() B.gx, B.gy = V.place.x, V.place.y; A.putDone() end, function() return V.panel ~= nil or S.builds.garden == true end, "the green button opens the building game" },
        { nil, function() return S.builds.garden == true and not V.panel end, "the garden is built" },
        { function() B.log("QUICK GARDEN at " .. string.format("%.3f,%.3f", A.plotOf("garden").x, A.plotOf("garden").y) .. " placed " .. string.format("%.3f,%.3f", B.gx or -1, B.gy or -1) .. " plot " .. string.format("%.3f,%.3f", C.plots.garden.x, C.plots.garden.y)) end,
            function() return now - B.at > 4 end, "the garden stands where it was put" },
        { function() A.closeSheet(); A.tap(100, 40) end, function() return V.sheet ~= nil end, "the star sheet opens" },
        { nil, function() return now - B.at > 7 end, "the star sheet stays up" },
        { function() A.closeSheet(); A.cycleMode() end, function() return now - B.at > 6 end, "co-op mode shows the partner" } }
end
-- ---- The whole Single game alone, from the guide to the ending (Scene marker FM_Demo_end, 2026-11-24). No cheats: every
-- action goes through the calls a finger reaches (spots, sheets, placing, the open button, bubbles, tables) and every
-- mini-game is played by B.play. Logs "[FM_DEMO] END ..." lines: each day, each night, what was built, the ending. ----
B.ENDORDER = { "campfire", "herbbed", "garden", "clambed", "tent", "pier", "smithy", "well", "mushlog", "mushlog", "oven", "garden", "herbbed", "clambed", "stage", "deck", "bench", "bigfire" }
function B.endLog(s) B.log("END " .. s) end
function B.endSum()
    local E = B.E
    local t = {}; for _, k in ipairs(C.items or {}) do if (S.inv[k] or 0) > 0 then t[#t + 1] = k .. S.inv[k] end end
    local q = {}; for k, v in pairs(S.topq or {}) do q[#q + 1] = k .. floor(v) end
    local b = {}; for _, p in ipairs(S.placed or {}) do b[#b + 1] = p.type end
    return "day " .. S.day .. " star " .. S.star .. " rep " .. S.rep .. " best " .. S.best .. " coins " .. S.coins .. " | " .. table.concat(t, " ")
        .. " | topq " .. table.concat(q, ",") .. " | " .. table.concat(b, ",") .. " | tables " .. #S.tables .. " | " .. floor(now - E.t0) .. " s"
end
-- no room for a thing: the first zone that can be bought now is bought (2026-12-09: at once; before, a welcome party) (2026-12-07; trees were
-- cut with the saw here before). The zone opens at once; the thing is tried again on the next step.
function B.endClearAt(t)
    for _, id in ipairs(C.nbOrder or {}) do
        local n = S.ui and S.ui.nb and S.ui.nb[id]
        if n and not n.home and not n.tonight and n.why == nil then A.send("Party", { zone = id }); B.endLog("welcome party for " .. id .. " (no room for " .. t .. ")"); return true end
    end
    B.endLog("no neighbour to welcome for " .. t); return false
end
function B.endDay()
    local E = B.E
    local ui = S.ui
    -- (2026-12-13) the first neighbour, whose moving in is the ending, as soon as the rating and the money are there
    do local id = (C.nbOrder or {})[1]; local n = id and ui.nb and ui.nb[id]
        if n and not n.home and n.why == nil and not V.place and not E.first then E.first = true; B.endLog("first neighbour " .. id .. " moves in: " .. B.endSum()); A.party(id); E.wait = now + 3; E.last = now; return end
    end
    if not V.place then E.putN = 0 end
    if V.place then
        local p = V.place
        if p.ok == true then
            E.putN = (E.putN or 0) + 1
            if E.putN > 3 then V.place = nil; E.putN = 0; B.endLog("placing refused: " .. tostring(p.type) .. " " .. tostring(V.toast and V.toast.t)); E.wait = now + 3; return end
            -- (the first table and the first building wait 4 s in hand, so the placing grid round them can be seen in a capture)
            local hk = p.type == "table" and "table" or ((C.bld and C.bld[p.type]) and "bld" or nil)
            B.gridHeld = B.gridHeld or {}   -- (not B.held: that is the finger, and every tick cleared it)
            if hk and not B.gridHeld[hk] then B.gridHeld[hk] = true; B.endLog(hk .. " grid hold " .. tostring(p.type)); E.wait = now + 4; E.last = now; return end
            A.putDone(); E.wait = now + 1.5; E.last = now
        elseif now - (E.placeAt or now) > 6 then V.place = nil; B.endLog("no room for " .. tostring(p.type)); E.noroom = p.type end
        return
    end
    if ui.canClaim and A.pass("star") then A.claim(); E.wait = now + 2; E.last = now; return end
    for _, t in ipairs(C.toolOrder) do
        if S.tools[t] <= 0 and S.coins >= C.tools[t].cost and A.pass("tool", t) then A.send("BuyTool", { tool = t }); E.wait = now + 1; E.last = now; return end
    end
    if not S.builds.workshop and S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone and A.pass("workshop") then
        -- (a short stop on the guide step first, so its arrow beside the guide card can be seen in a capture)
        if not B.fixHeld then B.fixHeld = true; B.endLog("guide arrow at the workshop"); E.wait = now + 4; E.last = now; return end
        B.endLog("mending the workshop"); A.buildGame("FixStart", {}); E.wait = now + 2; E.last = now; return
    end
    if S.star >= 4 and ui.peddler and (S.inv.rice or 0) < 3 and E.riceDay ~= S.day and A.pass("peddler") then
        A.send("BuyPed", { key = "rice" }, function(r) if not r.ok then E.riceDay = S.day end end); E.wait = now + 1; E.last = now; return
    end
    for _, s in ipairs(A.spots()) do
        local node = s.node
        if node and A.stock(s) > 0 and A.usesLeft(node) > 0 and A.pass("gather", node) then
            local tool = C.toolOf[node]
            local key = tostring(s.id) .. "@" .. S.day
            if (not tool or S.tools[tool] > 0) and (E.tries[key] or 0) < 8 then
                if E.look ~= key then E.look = key; if R3 then R3.Look(s.x, s.y, 1) end; E.wait = now + .6; return end
                E.look = nil; E.tries[key] = (E.tries[key] or 0) + 1
                B.tapSpot(s.x, s.y); E.wait = now + 1.5; E.last = now; return
            end
        end
    end
    -- the guide's table step (2026-11-27): the second table, free, put down where the server finds room
    if A.guideOn() and A.pass("table") and #S.tables < 2 then
        B.endLog("guide table"); if R3 then R3.Look(.45, .62, 1) end
        A.putStart("table"); E.placeAt = now; E.wait = now + .5; E.last = now; return
    end
    -- wait for regrowth only when a spot still has tries today but nothing in it (2026-11-27: it waited 45 s every day)
    local short = false
    for _, s in ipairs(A.spots()) do if s.node and A.usesLeft(s.node) > 0 and A.stock(s) <= 0 then short = true end end
    if short and E.regen ~= S.day and not A.guideOn() and not A.v2() then E.regen = S.day; B.endLog("waiting for the spots to grow back"); E.wait = now + 45; E.last = now + 45; return end
    if not A.guideOn() then
        -- what is next on the list: the first item not yet standing (counted by kind) that is open; it is waited for
        -- (coins and materials saved) when it cannot be paid yet
        local need, pick = {}, nil
        for _, t in ipairs(B.ENDORDER) do
            need[t] = (need[t] or 0) + 1
            local b = C.bld[t]
            -- (what stays shut until the ending is passed over: before it only tables, the garden and the mushroom log)
            if (ui.count[t] or 0) < need[t] and (ui.count[t] or 0) < b.max and ui.open[t] and not E.skip[t] and not A.locked(t) then
                if S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= (ui.cost[t] or 1e9) then pick = t end
                break
            end
        end
        if pick then
            if E.noroom == pick then
                E.noroom = nil; E.roomN[pick] = (E.roomN[pick] or 0) + 1
                if E.roomN[pick] > 3 then E.skip[pick] = true; B.endLog("giving up on " .. pick); return end
                if B.endClearAt(pick) then return end   -- (a zone is bought: it opens at once)
                E.skip[pick] = true; return
            end
            -- a try whose place vanished at once (no free ground: the server's Free found none) counts; the third clears trees
            E.att = E.att or {}; local ak = pick .. "@" .. S.day .. "#" .. #(S.placed or {})
            E.att[ak] = (E.att[ak] or 0) + 1
            if E.att[ak] > 2 then E.att[ak] = 0; E.noroom = pick; return end
            B.endLog("building " .. pick .. " (" .. B.endSum() .. ")")
            local z = C.bld[pick].zone; local at = z == "beach" and { .78, .9 } or (z == "hall" and { .45, .62 } or { .05, .8 })
            if R3 then R3.Look(at[1], at[2], 1) end
            A.putStart(pick); E.placeAt = now; E.wait = now + .5; E.last = now; return
        end
        if #S.tables < ui.tableCap and S.coins >= (ui.cost.table or 0) + 20 and E.tableDay ~= S.day then
            E.tableDay = S.day; B.endLog("a table"); if R3 then R3.Look(.45, .62, 1) end
            A.putStart("table"); E.placeAt = now; E.wait = now + .5; E.last = now; return
        end
    end
    if A.pass("open") then B.endLog("opening the night: " .. B.endSum()); if R3 then R3.Look(.5, .5, 1) end; A.toggleOpen(); E.wait = now + 2; E.last = now end
end
function B.endNight()
    local E = B.E
    if E.cookFor then
        if V.sheet then local d = E.cookFor; E.cookFor = nil; local sp = S.ui and S.ui.make2 and S.ui.make2[d] == true; if sp then B.endLog("special " .. d) end; A.closeSheet(); A.cook(d, sp); E.wait = now + 1; E.last = now
        elseif now - E.cookAt > 5 then E.cookFor = nil end
        return
    end
    for _, t in ipairs(S.tables) do if t.dirty then local tx, ty = A.tableAt(t); A.tap(tx, ty - 10); E.wait = now + .8; E.last = now; return end end
    for _, g in ipairs(S.guests) do
        local v = V.gv[g.id]
        if v and g.state == "sit" and not g.coming and A.hasPlate(g.dish) then local ux, uy = A.bubbleAt(v); A.tap(ux, uy); E.wait = now + .8; E.last = now; return end
    end
    if not S.cooking then
        local ready = {}; for _, p in ipairs(S.plates) do ready[p.dish] = (ready[p.dish] or 0) + 1 end
        local list = {}; for _, g in ipairs(S.guests) do if (g.state == "sit" or g.state == "walk") and not g.coming then list[#list + 1] = g end end
        table.sort(list, function(a, b) return a.wait < b.wait end)
        for _, g in ipairs(list) do
            if (ready[g.dish] or 0) > 0 then ready[g.dish] = ready[g.dish] - 1
            elseif S.ui.make[g.dish] then E.cookFor = g.dish; E.cookAt = now; B.tapSpot(.58, .25); E.wait = now + .3; return end
        end
    end
    if not S.closing and #S.guests == 0 and not S.cooking and (S.dry or (A.guideOn() and S.did and S.did.clean)) and now - (E.closeAt or 0) > 3 then
        E.closeAt = now; B.endLog("closing the night"); A.toggleOpen(); E.last = now
    end
end
function B.endTick()
    if not S or not S.ui then return end
    if not B.E then V.mode = "solo"; B.E = { t0 = now, wait = 0, last = now, tries = {}, skip = {}, roomN = {} } end
    local E = B.E
    if not E.started then E.started = true; B.endLog("start " .. B.endSum() .. " tut " .. tostring(S.tut)) end
    if now < E.wait or V.lock or cat.path then return end
    if now - E.last > 150 then
        B.endLog("STUCK " .. B.endSum() .. " open " .. tostring(S.open) .. " sheet " .. tostring(V.sheet and V.sheet.title) .. " place " .. tostring(V.place ~= nil) .. " tut " .. tostring(S.tut) .. " say " .. tostring(V.toast and V.toast.t))
        E.last = now
    end
    if S.ended and not E.ended then E.ended = true; B.endLog("ENDING " .. B.endSum()) end
    if E.ended then
        -- the ending's scene plays to its end first (the bot does not tap; its mini-game is played by B.tick)
        if V.sc then if E.scI ~= V.sc.i then E.scI = V.sc.i; E.sc = E.sc or now; B.endLog("SCENE " .. tostring(V.sc.which) .. " shot " .. tostring(V.sc.i)) end; E.last = now; return end
        if E.sc and not E.scDone then E.scDone = true; B.endLog("SCENE done after " .. floor(now - E.sc) .. " s"); E.wait = now + 6; return end
        if E.scDone then if V.sheet then B.endLog("after the ending: " .. tostring(V.sheet.title) .. " ext " .. tostring(S.ext)); A.closeSheet() end; B.endLog("DONE " .. B.endSum()); B.stage = "done"; return end
        if V.cut then local w = V.cut.which or "A"; if E.cutW ~= w then E.cutW = w; E.cut = now; E.cutDone = nil; B.endLog("CUTSCENE " .. w .. " playing") end; E.last = now; return end
        if E.cut and not E.cutDone then E.cutDone = true; B.endLog("CUTSCENE " .. tostring(E.cutW) .. " done after " .. floor(now - E.cut) .. " s") end
        -- the ending sheet: log the review (when it has come), then press the marshmallow button (found by its label)
        if not E.mallow and V.sheet and V.sheet.items and not V.endingOpen then
            local rv = S.ui and S.ui.review
            if rv and not E.review then E.review = true; B.endLog("REVIEW " .. rv.title .. " | " .. rv.line); E.wait = now + 5; return end
            for _, it in ipairs(V.sheet.items) do
                if it.btn == "불꽃 쏘아 올리기" and it.fn then E.mallow = true; B.endLog("ending sheet: " .. tostring(V.sheet.title)); it.fn(); E.wait = now + 2; return end
            end
        end
        if E.mallow and V.credits and not E.credits then E.credits = now; B.endLog("CREDITS rolling") end
        if E.credits and not V.credits then B.endLog("CREDITS done after " .. floor(now - E.credits) .. " s"); E.credits = nil; E.creditsDone = true end
        if (E.mallow and (E.creditsDone or now - E.last > 120)) or (not E.mallow and now - E.last > 10) then B.endLog("DONE " .. B.endSum()); B.stage = "done" end
        return
    end
    if S.settle then
        if V.sheet then A.closeSheet() end
        V.settleShown = true
        E.skip = {}; E.roomN = {}
        B.endLog("night over: " .. B.endSum() .. " | guests " .. tostring(S.settle.guests) .. " shift " .. tostring(S.settle.shift) .. " thrown " .. tostring(S.settle.thrown))
        A.send("NextDay", {}, function(r) V.settleShown = nil; A.sayResult(r) end)
        E.wait = now + 3; E.last = now; return
    end
    if V.sheet and not E.cookFor then A.closeSheet() end
    if S.open then B.endNight() else B.endDay() end
end
function B.tick(dt)
    if V.demoLight and B.fpsW then
        local rt = sg.Time.realtimeSinceStartup
        if not B.fpsT then B.fpsT, B.fpsN = rt, 0 else B.fpsN = B.fpsN + 1 end
        if rt - B.fpsT >= 4 and B.fpsN > 0 then B.log(string.format("FPS %s %.1f", B.fpsW, B.fpsN / (rt - B.fpsT))); B.fpsT, B.fpsN = rt, 0 end
    end
    local p = V.panel
    if p then
        B.hadPanel = now   -- (the steps are looked at only between panels)
        if p.phase == "play" then
            local ok, why = pcall(B.play, p)
            if not ok then B.log("BOT_ERROR " .. p.steps[p.i] .. " " .. tostring(why)); B.held = false; B.path = nil; P.close(); return end
            if p.t > 45 then B.log("TIMEOUT " .. p.steps[p.i]); B.held = false; B.path = nil; P.close() end
        else
            B.held = false; B.path = nil; B.next = 0; B.ph = 0
            if p.phase == "result" and B.seen ~= p.pt then B.seen = p.pt; B.log(p.steps[p.i] .. " " .. floor(p.score + .5) .. " (" .. #p.marks .. " marks, " .. string.format("%.1f", p.t) .. " s)") end
            if now - p.pt > .5 then P.pointer("down", W / 2, H / 2, 98) end
        end
        return
    end
    B.held = false; B.path = nil
    if now < B.wait then return end
    if V.demoEnd and B.stage == "play" then B.endTick(); return end
    if B.stage == "steps" then
        B.i = B.i + 1
        local name = B.list[B.i]
        if not name then B.stage = "done"; B.log("ALL STEPS PLAYED errors=" .. tostring(V.errors)); return end
        V.mode = name:sub(1, 2) == "co" and "bot" or "solo"
        P.start({ name }, function() B.wait = now + .3 end)
    elseif B.stage == "play" then
        B.steps = B.steps or (V.demoPed and B.scriptPed() or V.demoTalk and B.scriptTalk() or V.demoGuide and B.scriptGuide() or V.demoUi and B.scriptUi() or V.demoDuo and B.scriptDuo() or V.demoFin and B.scriptFin() or V.demoNbHome and B.scriptNbHome() or V.demoLight and B.scriptLight() or V.demoDeco and B.scriptDeco() or V.demoLook and B.scriptLook() or (A.v2() and B.scriptV2() or B.script()))
        local st = B.steps[B.j]
        if st and not st[2]() then
            if now - B.at > (st[4] or 40) then B.log("FAILED: " .. st[3]); B.stage = "done" end
            return
        end
        if st then B.log("ok: " .. st[3]) end
        B.j = B.j + 1; st = B.steps[B.j]; B.at = now
        if not st and A.v2() then B.stage = "done"; B.log("V2 TOUR DONE coins=" .. S.coins .. " rep=" .. S.rep .. " placed=" .. #(S.placed or {}) .. " errors=" .. tostring(V.errors) .. " err3=" .. tostring(V.err3)); return end
        if not st then B.stage = "steps"; B.log("SHIFT PLAYED coins=" .. S.coins .. " rep=" .. S.rep .. " served=" .. tostring(S.served.soup) .. " cells=" .. #G.cells .. " errors=" .. tostring(V.errors)); return end
        if st[1] then st[1]() end
    end
end

function A.setup()
    V.setup = true
    G.tex = { this.TexMap, this.TexBg1, this.TexBg2, this.TexBg3, this.TexS1, this.TexS2, this.TexChar, this.TexIntro, this.TexIntroStk, this.TexUi, this.TexOrn }
    G.template = this.Root and this.Root:GetChild(0) or nil
    if G.template then G.template:SetActive(false) end
    -- This Scene's older island HUD and the engine's move controls stay out of the way: the camp is one screen.
    for _, name in ipairs({ "JoyStickUI", "Btn_Action_Jump", "Btn_Action_Dash", "QuickSlotBarUI", "CR_MainMenu" }) do
        pcall(function() for _, ref in ipairs(ui:FindAll(name)) do ref:SetActive(false) end end)
    end
    pcall(function() local cu = this.serviceApi.characterUIService; if cu then cu.enabled = false end end)
    pcall(function() V.demo = this.serviceApi.world:Find("FM_Demo", typeof(sg.WorldObject)) ~= nil end)
    -- (the marker FM_Demo_duo opens Multi, which is the former Duo; FM_Demo_single and the markers below open a Single camp that starts as the expansion)
    for _, g in ipairs({ "single", "duo", "multi" }) do pcall(function() if this.serviceApi.world:Find("FM_Demo_" .. g, typeof(sg.WorldObject)) ~= nil then V.demoGm = g == "duo" and "multi" or g; if g == "single" then V.demo = true end end end) end
    pcall(function() if this.serviceApi.world:Find("FM_Demo_look", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoLook = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_end", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoEnd = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_deco", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoDeco = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_light", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoLight = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_nbhome", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoNbHome = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_fin", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoFin = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_duofin", typeof(sg.WorldObject)) ~= nil then V.demoGm = "multi"; V.demo = true; V.demoDuo = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_talk", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoTalk = true end end)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_ped", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoPed = true end end)
    -- FM_Demo_ui (2026-12-24): every window and bar drawn anew, each some seconds on the screen
    pcall(function() if this.serviceApi.world:Find("FM_Demo_ui", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoUi = true end end)
    -- FM_Demo_guide (2026-12-24): a new single camp, the scene the guide begins with, then its card and arrow
    pcall(function() if this.serviceApi.world:Find("FM_Demo_guide", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoGuide = true end end)
    -- FM_Demo_intro (2026-12-09): the quick camp, then the opening cutscene plays once with nobody tapping (logs [FM] INTRO ...)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_intro", typeof(sg.WorldObject)) ~= nil then V.demoGm = "single"; V.demo = true; V.demoIntro = true end end)
    -- the wardrobe (Scene marker FM_Demo_ward, 2026-12-01): opens on the main screen and changes the cat every 3 s
    pcall(function() if this.serviceApi.world:Find("FM_Demo_ward", typeof(sg.WorldObject)) ~= nil then V.ward = true; V.demoWard = 0 end end)
    -- one item at a time on the cat, from the front and from the side (Scene marker FM_Demo_fit, 2026-12-01)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_fit", typeof(sg.WorldObject)) ~= nil then V.ward = true; V.demoFit = 0 end end)
    -- the eight penguin guests in a row on the main screen (Scene marker FM_Demo_guests, 2026-12-01)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_guests", typeof(sg.WorldObject)) ~= nil then V.demoGuests = true; V.ward = true end end)
    -- a neighbour model beside the cat on the main screen, going through the cat's moves (Scene marker FM_Demo_nb, 2026-12-07)
    pcall(function() if this.serviceApi.world:Find("FM_Demo_nb", typeof(sg.WorldObject)) ~= nil then V.demoNb = 0; V.ward = true end end)
    this.scriptObject:Log("[FM] client setup template=" .. tostring(G.template ~= nil) .. " textures=" .. tostring(this.TexMap ~= nil and this.TexS1 ~= nil and this.TexS2 ~= nil))
end
-- The Scene marker FM_Mark switches the one-screen game on. Without it this script hides its stage and the island game
-- underneath (CRGameplayClient) runs as before.
function A.enabled()
    if V.off == nil then
        V.off = this.serviceApi.world:Find("FM_Mark", typeof(sg.WorldObject)) == nil
        if V.off then this.Root:SetActive(false); this.scriptObject:Log("[FM] off (no FM_Mark)") end
    end
    return not V.off
end
-- ---- main screen (2026-11-22, HealingForest3D): the four modes of the prototype, chosen by button. Quick and Single
-- open the player's own camp; Duo and Multi are rooms shared with friends: one makes the room and tells the others its
-- 4-digit code. V.menu (from the server): mode -> true or the room code, where there is a camp to continue.
-- 2026-12-02 (user: "메인화면 · 새 게임 / 이어하기 / 같이하기"): the words are what to do with the player's ONE saved camp
-- (FMServer CAMPS): 새 게임 starts a new camp in its place (asked first when there is one), 이어하기 goes on with it (told
-- first when there is none, then a new camp), 같이하기 opens it to a friend by room code or goes into a friend's room.
-- V.menu.save (from the server): { day, star } of the saved camp, false when there is none, "?" while it is not known.
local MODES = {
    { gm = "new", name = "새 게임" }, { gm = "continue", name = "이어하기" }, { gm = "multi", name = "같이하기" } }
function A.modes() return A.feat("Multi") and MODES or { MODES[1], MODES[2] } end
-- (2026-12-02, later: "꾸미기는 메인화면에서 제거하고, 새 게임 시 캐릭터를 꾸밀 수 있도록") The wardrobe (A.drawWardrobe) is
-- no word of its own any more. It opens on the way into a camp (V.wardGo = { label, fn }: its last button goes on):
-- always before a new game, and before a room of two for a player who has no cat yet (the server says so:
-- Enter replies { need = "look" }; a cat made before, or saved with the player's own camp, is used as it is).
-- ---- the player's cat (2026-12-01, user: "여러 캐릭터 중 고를 수 있도록 · Pspsps Cat 애셋 · Chibi_Cat_00~09 · 꾸미기"):
-- one of the ten provided Chibi cats (models chibi_00 .. chibi_09, output/tools/models/make_character_prefabs.ps1) and
-- what it wears, one choice per slot. The accessories are the asset's own (Hiking hat, red flower, the bread bag and the
-- hand tools); glasses and clothes are to come from Tripo (char_acc.csv). A look travels as a short string
-- "c|hat|body|tool" (FMServer Look: kept per player, saved in the DataStore when the platform allows, shown to the friend
-- in Multi). Chosen on the main screen (꾸미기) for Single and Multi alike. ----
-- (2026-12-01, second pass) The character screen follows the Higgsfield concept output/art/charcreate/charcreate_concept_1.png:
-- the cat on a wooden stage at the left with turn arrows and the ten fur colours under it; at the right a card with the
-- tabs 전체 · 표정 · 모자 · 안경 · 옷 · 가방 · 도구 over a 4 x 3 grid of item slots, a random button and the start button.
-- No locks. Faces are the Pspsps face textures (prefab face pieces face_XX); the Tripo items (hats, glasses, clothes,
-- backpack, output/art/char_acc) appear once their models are on the cats (A.LOOK.ready). A look travels as
-- "c|face|hat|glasses|cloth|bag|tool".
A.LOOK = {
    cats = { { "하양", "#f2f2ee", "#dcdcd6" }, { "크림", "#d8c4a2", "#c2ab8a" }, { "치즈", "#df9a62", "#c97c48" }, { "고등어", "#9a8664", "#6e5f46" },
        { "복숭아", "#ead6d2", "#d2c0b4" }, { "회색", "#d4c6c4", "#ada092" }, { "삼색", "#f0ece4", "#d9874a" }, { "까망", "#444040", "#2e2430" },
        { "턱시도", "#2e2430", "#e6e6e6" }, { "은빛", "#e6f2f2", "#cfd6de" } },
    keys = { "face", "hat", "glasses", "cloth", "bag", "tool", "pin" },   -- (a new slot only at the end: a saved look counts by place; cloth has been empty since 2026-12-25)
    tabs = { { key = "all", name = "전체" }, { key = "face", name = "표정", icon = "ci_face_06" }, { key = "hat", name = "모자", icon = "ci_hat_straw" },
        { key = "pin", name = "머리 장식", icon = "ci_pin_sprout" }, { key = "glasses", name = "안경", icon = "ci_glasses_round" },
        { key = "bag", name = "가방", icon = "ci_bag_backpack" }, { key = "tool", name = "도구", icon = "ci_tool_pan" } },
    items = {
        face = { { "03", "기본" }, { "04", "신남" }, { "06", "활짝" }, { "08", "찡긋" }, { "11", "냥" }, { "13", "반함" }, { "14", "해맑음" }, { "15", "메롱" }, { "20", "새침" }, { "22", "장난" } },
        hat = { { "hat_hiking", "등산 모자" }, { "hat_straw", "밀짚모자" }, { "hat_chef", "셰프 모자" }, { "hat_beanie", "털모자" },
            { "hat_butterfly", "나비 장식", gem = true }, { "hat_flower", "꽃 장식", gem = true }, { "hat_mushroom", "버섯 장식", gem = true } },
        -- 2026-12-24 (user: "모자말고도 새싹, 작은 왕관같이 머리 위에 작게 악세서리류도"): small things on top of the head, worn in place of a hat.
        -- att: comes with that many charms on the attendance garland (FMRules C.orn.gift)
        pin = { { "pin_sprout", "새싹" }, { "pin_crown", "작은 왕관" }, { "pin_berry", "딸기" }, { "pin_cream", "생크림" }, { "pin_melon", "수박" }, { "pin_donut", "도넛" },
            { "pin_ribbon", "리본 머리핀", att = 8 }, { "pin_star", "별 머리핀", att = 24 } },
        glasses = { { "glasses_red", "빨간 안경" }, { "glasses_round", "동그란 안경" }, { "glasses_sun", "선글라스" }, { "glasses_heart", "하트 안경" } },
        cloth = {},   -- (2026-12-25 user: "옷장에서 옷 (머플러, 조끼)는 그냥 빼줘")
        bag = { { "body_bag", "빵 가방" }, { "bag_backpack", "캠핑 배낭" } },
        tool = { { "tool_pan", "프라이팬" }, { "tool_spade", "삽" }, { "tool_baton", "나무 방망이" }, { "tool_whirligig", "바람개비" }, { "tool_fish", "말린 생선" }, { "tool_meat", "고기" } } },
    -- the items on the cat models now (make_character_prefabs.ps1 + char_acc.csv); the rest stay off the screen
    ready = { pin_sprout = true, pin_berry = true, pin_cream = true, pin_melon = true, pin_crown = true, pin_donut = true, pin_ribbon = true, pin_star = true, hat_hiking = true, glasses_red = true, body_bag = true, tool_pan = true, tool_spade = true, tool_baton = true, tool_whirligig = true, tool_fish = true, tool_meat = true,
        hat_straw = true, hat_chef = true, hat_beanie = true, glasses_round = true, glasses_sun = true, glasses_heart = true,
        bag_backpack = true, hat_butterfly = true, hat_flower = true, hat_mushroom = true } }
-- the gem shop's wearables have no icon in the sheet: drawn here (id -> function)
A.GEMICON = {
    hat_butterfly = function(x, y) G.ell(x - 18, y - 8, 20, 22, "#f2a33c"); G.ell(x + 18, y - 8, 20, 22, "#f2a33c"); G.ell(x - 13, y + 18, 13, 14, "#e8873a"); G.ell(x + 13, y + 18, 13, 14, "#e8873a"); G.line(x, y - 24, x, y + 26, "#3a2718", 6) end,
    hat_flower = function(x, y) G.line(x, y, x, y + 40, "#5fae3f", 7); for i = 0, 4 do local a = i * 1.2566; G.circ(x + sin(a) * 17, y - 8 - math.cos(a) * 17, 13, "#f08cae") end; G.circ(x, y - 8, 11, "#ffd84a") end,
    hat_mushroom = function(x, y) G.rr(x - 12, y, 24, 36, "#fff3d6"); G.ell(x, y - 4, 36, 24, "#d9483a"); G.circ(x - 14, y - 8, 6, "#fff3d6"); G.circ(x + 12, y - 12, 7, "#fff3d6") end }
function A.lookParse(s)
    -- (2026-12-25 user: "앞치마는 그냥 없애줘 데님이랑 흰색 모두": both aprons are gone and a new cat wears nothing; a saved look
    -- with a thing that is no longer in the wardrobe loads without it. "-" in a saved look is a slot chosen empty)
    local l = { c = 0, face = "03", hat = "", glasses = "", cloth = "", bag = "", tool = "", pin = "" }
    if type(s) ~= "string" then return l end
    local f = {}; for part in (s .. "|"):gmatch("([^|]*)|") do f[#f + 1] = part end
    l.c = clamp(floor(tonumber(f[1]) or 0), 0, 9)
    for i, k in ipairs(A.LOOK.keys) do local v = f[i + 1]; if v == "-" then l[k] = "" elseif v and v ~= "" and (k == "face" or A.LOOK.ready[v]) then l[k] = v end end
    return l
end
function A.lookStr(l)
    local t = { tostring(l.c or 0) }
    for _, k in ipairs(A.LOOK.keys) do t[#t + 1] = (l[k] and l[k] ~= "") and l[k] or "-" end
    return table.concat(t, "|")
end
function A.lookModel(l) l = l or V.look or A.lookParse(nil); return string.format("chibi_%02d", l.c or 0) end
-- what the cat wears, for FMView3D (child Entities acc_<id> and face_XX of the cat model)
function A.lookAcc(l)
    l = l or V.look or A.lookParse(nil)
    local t = { "face_" .. ((l.face and l.face ~= "") and l.face or "03") }
    for _, k in ipairs(A.LOOK.keys) do if k ~= "face" and l[k] and l[k] ~= "" and A.LOOK.ready[l[k]] then t[#t + 1] = l[k] end end
    return table.concat(t, ",")
end
-- tell the server (it keeps the look and shows it to the friend); sent when chosen and once after every connection
function A.lookSend()
    if not this.Server or not V.look then return end
    V.lookSent = A.lookStr(V.look)
    pcall(function() this.scriptObject:CallServer(this.Server, "Look", V.lookSent) end)
end
-- the slots of a tab: { key, id, name } (the face and single-category tabs begin with 없음, except faces)
function A.wardItems(tab)
    local L = {}
    -- (2026-12-13 user: "전체에서 표정이 안나와": the faces come first in 전체 too)
    local keys = tab == "all" and { "face", "hat", "pin", "glasses", "bag", "tool" } or { tab }
    for _, k in ipairs(keys) do
        if tab ~= "all" and k ~= "face" then L[#L + 1] = { k, "", "없음" } end
        for _, o in ipairs(A.LOOK.items[k]) do if (k == "face" or A.LOOK.ready[o[1]]) and (not o.gem or A.owns(o[1])) then L[#L + 1] = { k, o[1], o[2], lock = o.att and ((V.att and V.att.n or 0) < o.att) and o.att or nil } end end
    end
    return L
end
function A.wardTabs()
    local T = {}
    for _, t in ipairs(A.LOOK.tabs) do if t.key == "all" or t.key == "face" or #A.wardItems(t.key) > 1 then T[#T + 1] = t end end
    return T
end
function A.lookPick(k, id)
    local l = V.look
    if k == "face" then l.face = id elseif l[k] == id then l[k] = "" else l[k] = id end
    -- (a hat and a head ornament take the same place)
    if k == "hat" and l.hat ~= "" then l.pin = "" elseif k == "pin" and l.pin ~= "" then l.hat = "" end
    V.lookChosen = true; A.lookSend()
end
function A.lookRandom()
    local l = V.look
    l.c = math.random(0, 9)
    for _, k in ipairs(A.LOOK.keys) do
        local L = {}; for _, it in ipairs(A.wardItems(k)) do if not it.lock then L[#L + 1] = it[2] end end
        if #L > 0 then l[k] = L[math.random(1, #L)] end
    end
    if l.hat ~= "" and l.pin ~= "" then l[math.random(2) == 1 and "hat" or "pin"] = "" end
    V.lookChosen = true; A.lookSend()
end
-- the character screen (main screen, before the modes on a first visit)
function A.drawWardrobe()
    local l = V.look
    A.hoverShow(false)
    V.wardTab = V.wardTab or "all"; V.wardPage = V.wardPage or 1
    -- left: the stage is the 3D camp (A.drawMenu puts the cat on a round wooden floor); turn arrows and the fur colours
    G.button(22, 18, 60, 52, "<", function() V.ward = nil; V.wardGo = nil end, true, "ghost", 0, 26)
    -- (in the camp, while the gem shop is switched on in the table Features: the way into it)
    if S and A.feat("GemShop") then G.button(96, 18, 150, 52, "보석 상점", function() V.ward = nil; A.openShop() end, true, "dark", 0, 20) end
    for i, d in ipairs({ { 96, -1 }, { 520, 1 } }) do
        local x, y = d[1], 420
        G.circ(x, y + 3, 32, "#b55f1e"); G.circ(x, y, 32, "#e8873a"); G.arrow(d[2] < 0 and 0 or 1, x, y, 30, "#fff3d6")
        V.buttons[#V.buttons + 1] = { x = x - 34, y = y - 34, w = 68, h = 68, on = true, layer = 0, fn = function() V.wardYaw = (V.wardYaw or 0) + d[2] * 45 end }
    end
    for i, c in ipairs(A.LOOK.cats) do
        local col, row = (i - 1) % 5, floor((i - 1) / 5)
        local cx, cy = 308 - 2 * 96 + col * 96, 560 + row * 82
        if l.c == i - 1 then G.circ(cx, cy, 36, "#e8873a") end
        G.circ(cx, cy, 31, "#5a3a22"); G.circ(cx, cy, 28, c[2]); G.circ(cx + 10, cy + 10, 12, c[3])
        V.buttons[#V.buttons + 1] = { x = cx - 36, y = cy - 36, w = 72, h = 72, on = true, layer = 0, fn = function() l.c = i - 1; V.lookChosen = true; A.lookSend() end }
    end
    -- (2026-12-13 user: "왼쪽 아래에 고양이 이름 UI 없애줘": the fur colour's name under the swatches is gone)
    -- right: the card
    local px, py, pw, ph = 616, 22, 560, 676   -- (the game's menu button stays in the top right corner)
    -- 2026-12-13 (user: "아이템 선택 UI에서 칸을 벗어나온 것을 고치고, 아래 랜덤 버튼과 게임 시작 버튼도 칸을 벗어나"): the
    -- card was the stretched rounded picture, whose corners grew with the card and cut into the corner items and buttons;
    -- now boxes with corners of a fixed radius (G.rrs)
    G.rrs(px - 6, py - 6, pw + 12, ph + 12, "#5a3a22", 30); G.rrs(px, py, pw, ph, "#8a5a32", 26); G.rrs(px + 14, py + 92, pw - 28, ph - 182, "#fff3d6", 18)   -- (it ends above the buttons, which stand on the frame: user, same day)
    local tabs = A.wardTabs()
    local tw = (pw - 28) / #tabs
    for i, t in ipairs(tabs) do
        local cx, cy = px + 14 + tw * (i - .5), py + 50
        local on = V.wardTab == t.key
        G.circ(cx, cy + 3, 33, "#3a2718"); G.circ(cx, cy, 33, on and "#e8873a" or "#f6e2b3")
        if t.icon then
            if t.key == "face" then G.circ(cx, cy, 24, A.LOOK.cats[(l.c or 0) + 1][2]) end
            G.spr(t.icon, cx, cy - 4, 44)
        else G.shape("star", cx, cy - 4, 34, 34, on and "#fff3d6" or "#e8873a") end
        G.text(t.name, cx, cy + 25, 13, on and "#fff3d6" or "#5a3a22", "center", tw)
        V.buttons[#V.buttons + 1] = { x = cx - 36, y = cy - 36, w = 72, h = 72, on = true, layer = 0, fn = function() V.wardTab = t.key; V.wardPage = 1 end }
    end
    local items = A.wardItems(V.wardTab)
    local pages = max(1, ceil(#items / 12)); V.wardPage = clamp(V.wardPage, 1, pages)
    local S0, gap = 118, 12
    local gx, gy = px + (pw - (4 * S0 + 3 * gap)) / 2, py + 112
    for j = 1, 12 do
        local it = items[(V.wardPage - 1) * 12 + j]
        if not it then break end
        local col, row = (j - 1) % 4, floor((j - 1) / 4)
        local x, y = gx + col * (S0 + gap), gy + row * (S0 + gap)
        local k, id = it[1], it[2]
        local on = (k == "face" and (l.face or "03") == id) or (k ~= "face" and (l[k] or "") == id and (id ~= "" or V.wardTab ~= "all"))
        G.rr(x - 4, y - 4, S0 + 8, S0 + 8, on and "#e8873a" or "#d8c09a"); G.rr(x, y, S0, S0, on and "#fff8e6" or "#f6e2b3")
        if k == "face" then G.circ(x + S0 / 2, y + 54, 40, A.LOOK.cats[(l.c or 0) + 1][2]); G.spr("ci_face_" .. id, x + S0 / 2, y + 54, 74)
        elseif A.GEMICON[id] then A.GEMICON[id](x + S0 / 2, y + 50)
        elseif id ~= "" then G.spr("ci_" .. id, x + S0 / 2, y + 54, k == "pin" and 80 or 92, false, 0, it.lock and .35 or 1)
        else G.circ(x + S0 / 2, y + 54, 30, "#d8c09a"); G.line(x + S0 / 2 - 18, y + 36, x + S0 / 2 + 18, y + 72, "#b39a78", 6) end
        if it.lock then G.pill(x + 8, y + 40, S0 - 16, 28, "#5a3a22"); G.text("장식 " .. it.lock .. "개", x + S0 / 2, y + 54, 14, "#ffe9a8", "center", S0 - 20) end
        G.text(it[3], x + S0 / 2, y + S0 - 16, 14, "#3a2718", "center", S0 - 6)
        if on and id ~= "" then G.circ(x + S0 - 16, y + 16, 14, "#5fae3f"); G.text("✓", x + S0 - 16, y + 16, 16, "#ffffff", "center", 28) end
        V.buttons[#V.buttons + 1] = { x = x, y = y, w = S0, h = S0, on = true, layer = 0, fn = function() if it.lock then A.say("출석 가랜드에 장식 " .. it.lock .. "개를 걸면 받을 수 있어요") else A.lookPick(k, id) end end }
    end
    if pages > 1 then
        local cy = gy + 3 * (S0 + gap) + 8
        G.button(px + pw / 2 - 130, cy, 70, 40, "<", function() V.wardPage = V.wardPage - 1 end, V.wardPage > 1, "dark", 0, 20)
        G.text(V.wardPage .. " / " .. pages, px + pw / 2, cy + 20, 18, "#5a3a22", "center", 100)
        G.button(px + pw / 2 + 60, cy, 70, 40, ">", function() V.wardPage = V.wardPage + 1 end, V.wardPage < pages, "dark", 0, 20)
    end
    -- (same day, user: "게임 시작 버튼은 빈 공간이 너무 커"): 랜덤 and the go button side by side in the middle, the go
    -- button as wide as its word and some room (it filled the rest of the row before)
    local goT = V.wardGo and V.wardGo.label or "완료"
    local gw = max(180, ulen(goT) * 26 + 80); local bwR = 110; local bx0 = px + (pw - (bwR + 16 + gw)) / 2
    -- (same day, user: "랜덤 / 완료 버튼이 칸 밖에 있으면 더 명확할거 같아"): below the cream box, on the brown frame
    local by = py + ph - 76
    -- (same day, user: "랜덤 / 게임시작 폰트 크기가 같게 해줘": both 24; they were 20 and 26)
    G.button(bx0, by, bwR, 58, "랜덤", A.lookRandom, true, nil, 0, 24)
    G.button(bx0 + bwR + 16, by, gw, 58, goT, function()
        local go = V.wardGo
        V.ward = nil; V.wardGo = nil
        -- the cat goes to the server before the camp is asked for (the calls arrive in order)
        V.lookChosen = true; A.lookSend()
        if go and go.fn then go.fn() end
    end, true, "ember", 0, 24)
end
function A.saveLine(o) return floor(tonumber(o.day) or 1) .. "일차" end
-- The message window of the main screen (V.ask = { title, lines, yes, no, fn }): one or two buttons; "yes" runs fn.
function A.drawAsk()
    local q = V.ask
    A.hoverShow(false)
    G.rect(0, 0, W, H, "#16261caa")
    local pw, ph = 660, 300
    local px, py = W / 2 - pw / 2, H / 2 - ph / 2
    G.rr(px - 5, py - 5, pw + 10, ph + 10, "#5a3a22"); G.rr(px, py, pw, ph, "#fff3d6")
    G.text(q.title, W / 2, py + 54, 34, "#b5532a", "center", pw - 40)
    for i, line in ipairs(q.lines) do G.text(line, W / 2, py + 116 + (i - 1) * 36, 21, i == 1 and "#3a2718" or "#8a6540", "center", pw - 40) end
    local by = py + ph - 90
    local function yes() local fn = q.fn; V.ask = nil; if fn then fn() end end
    if q.no then
        G.button(px + 40, by, 230, 60, q.no, function() V.ask = nil end, true, "ghost", 0, 22)
        G.button(px + pw - 40 - 320, by, 320, 60, q.yes, yes, true, "ember", 0, 22)
    else G.button(W / 2 - 160, by, 320, 60, q.yes, yes, true, "ember", 0, 22) end
end
function A.enter(gm, how, code, sure)
    if V.entering and now - V.entering < 2 then return end
    V.entering = now
    -- ext: the test Scenes' Single camp starts as the expansion (the server takes it in test builds only)
    -- (the whole-game bot FM_Demo_end plays a Single camp as a player meets it: locked until the ending, 2026-11-29)
    -- demo: the test Scenes play in rooms that are never saved (a bot must not write over the player's saved camp)
    local demo = (V.demo or V.demoGm) and true or nil
    -- ask: 새 게임 only asks first (is there a saved camp to throw away?); the cat is made, then it is sent again, sure
    local ask = (gm == "single" and how == "new" and not sure and not demo) and true or nil
    A.send("Enter", { gm = gm, how = how, code = code, sure = sure, ask = ask, demo = demo, ext = (gm == "single" and V.demo and V.demoGm == "single" and not V.demoEnd and not V.demoFin) and true or nil }, function(r)
        V.entering = nil
        if not r then return end
        -- a new Single camp opens with the cutscene (the test Scenes' bots skip it)
        if r.ok ~= false then if r.say then A.say(r.say) end; if gm == "single" and how == "new" and not demo then V.introWant = true end; return end
        -- a new game begins at the character screen
        local function fresh()
            V.ward = true; V.wardTab = "all"; V.wardPage = 1; V.sub = nil
            V.wardGo = { label = "게임 시작", fn = function() A.enter("single", "new", nil, true) end }
        end
        if r.need == "look" and gm == "single" then fresh()
        elseif r.need == "look" then
            -- a room of two, and no cat yet: made first, then the same way in again
            V.ward = true; V.wardTab = "all"; V.wardPage = 1
            V.wardGo = { label = how == "create" and "방 만들기" or "방 들어가기", fn = function() A.enter(gm, how, code) end }
            A.say("함께 할 캐릭터를 먼저 꾸며 주세요")
        elseif r.need == "confirm" then
            -- 새 게임 with a saved camp
            V.ask = { title = "새 게임", lines = { "저장된 캠핑장이 있어요 · " .. A.saveLine(r), "새로 시작하면 저장된 캠핑장은 지워져요" }, yes = "지우고 새로 시작", no = "취소", fn = fresh }
        elseif r.need == "unsure" then
            V.ask = { title = "새 게임", lines = { "저장된 캠핑장이 있는지 확인하지 못했어요", "새로 시작하면 저장된 캠핑장이 있어도 지워져요" }, yes = "그래도 새로 시작", no = "취소", fn = fresh }
        elseif r.need == "none" then
            -- 이어하기 without a saved camp
            V.ask = { title = "이어하기", lines = { "저장된 캠핑장이 없어요", "새 게임으로 시작해요" }, yes = "새 게임 시작", no = "취소", fn = fresh }
        elseif r.need == "broken" then
            V.ask = { title = "이어하기", lines = { "저장된 캠핑장을 읽지 못했어요", "새 게임으로 시작할까요?" }, yes = "새 게임 시작", no = "취소", fn = fresh }
        elseif r.need == "elsewhere" then
            -- the friend's room is open, on another server of the game (FMServer dirFind)
            V.ask = { title = "친구 방이 다른 서버에 있어요", lines = { "코드는 맞아요 · 게임을 나갔다가 다시 들어와 코드를 넣어 주세요", "계속 안 되면 둘 다 나가서 '함께하기' 그룹으로 같이 들어와 보세요" }, yes = "확인" }
        else A.say(r.say or "들어가지 못했어요") end
    end)
end
-- The party self-test (Scene markers FM_Demo_duo / FM_Demo_multi, 2026-11-24): the first player makes a room with
-- "방 만들기"; a later player opens the same friends' screen, types the room's code on the number pad one digit at a
-- time and presses "입장", as a friend told the code would. The code comes from the server's test-only list.
function A.demoParty(g)
    local D = V.party or {}; V.party = D
    if D.done then
        -- a refused entry (wrong code, full room) tries again after a while
        if now - D.done > 6 then V.party = nil; V.sub = nil end
        return
    end
    if (V.menuN or 1) <= 1 then
        D.done = now; this.scriptObject:Log("[FM_DEMO] party: player 1 makes a " .. g .. " room"); A.enter(g, "create"); return
    end
    local code = V.menuOpen and V.menuOpen[g]
    if type(code) ~= "string" or #code ~= 4 then return end
    local sub = V.sub
    if not sub or sub.gm ~= g then sub = { gm = g, name = g == "duo" and "Duo" or "Multi", code = "" }; V.sub = sub end
    if D.at and now - D.at < .3 then return end
    D.at = now
    if #sub.code < 4 then sub.code = sub.code .. code:sub(#sub.code + 1, #sub.code + 1); return end
    D.done = now; this.scriptObject:Log("[FM_DEMO] party: player " .. tostring(V.menuN) .. " typed " .. sub.code .. " and joins")
    A.enter(g, "join", sub.code)
end
function A.canLeave() return S ~= nil and not S.open and not V.panel and not V.place and not V.sheet and not V.lock end
function A.leave()
    if not A.canLeave() then A.say("낮에 창과 미니게임이 없을 때 메인으로 갈 수 있어요"); return end
    cat.path = nil; cat.after = nil; V.way = nil
    A.send("Leave", {}, function() end)
end
-- ---- the main screen's picture (2026-11-27): one painted view over the camp (fm_bg3 title_bg, output/art/mainmenu),
-- the cat on its rock seen from behind. Small things move on it, all drawn with the shapes the game already has:
-- clouds and a hot-air balloon drifting, the campfire burning with smoke, the lighthouse lamp, the sea glinting and
-- leaves blowing past. Places are stage points of the picture.
A.titleSea = { { 940, 400 }, { 1040, 385 }, { 1150, 410 }, { 1230, 455 }, { 1080, 440 }, { 900, 372 }, { 1200, 375 } }
A.titleRim = { { -4, 0 }, { 4, 0 }, { 0, -4 }, { 0, 4 }, { -3, -3 }, { 3, -3 }, { -3, 3 }, { 3, 3 } }
function A.drawTitleArt()
    G.full("title_bg")
    local t = now
    -- clouds: flat cream puffs crossing the sky, one above the title and one below it
    for i = 0, 1 do
        local x = (t * (7 + i * 4) + i * 760) % (W + 520) - 260; local y = 40 + i * 196; local k = .62 + i * .2
        G.ell(x - 62 * k, y + 10 * k, 58 * k, 30 * k, "#fff3d2"); G.ell(x + 58 * k, y + 12 * k, 64 * k, 28 * k, "#fff3d2")
        G.ell(x, y - 8 * k, 70 * k, 44 * k, "#fffbe8"); G.rr(x - 112 * k, y + 14 * k, 228 * k, 30 * k, "#fff3d2")
    end
    -- the hot-air balloon bobbing over the sea
    local bx, by = 968 + sin(t * .23) * 26, 214 + sin(t * .7) * 9
    G.line(bx - 12, by + 44, bx - 8, by + 66, "#7a5230", 2); G.line(bx + 12, by + 44, bx + 8, by + 66, "#7a5230", 2)
    G.ell(bx, by + 24, 21, 28, "#e8873a"); G.circ(bx, by, 36, "#f08a4b"); G.ell(bx, by + 7, 14, 44, "#fbe3a0")
    G.rect(bx - 35, by - 2, 70, 9, "#5fae3f"); G.rr(bx - 10, by + 64, 20, 14, "#a9794a")
    -- (the campfire is painted into the picture and does not move: 2026-11-27 user "불은 그냥 움직이지 말고 배경으로")
    -- the lighthouse lamp
    G.alpha = .22 + .2 * sin(t * 1.6); G.shape("glow", 838, 382, 70, 70, "#fff6c8")
    -- the sea glinting
    for i, p in ipairs(A.titleSea) do
        local s = sin(t * 1.7 + i * 1.9)
        if s > 0 then G.alpha = s * .9; G.shape("star", p[1], p[2], 6 + s * 10, 6 + s * 10, "#ffffff") end
    end
    G.alpha = 1
    -- leaves blowing past
    -- (small, pale and half see-through, in the greens of the picture's own trees)
    for i = 0, 2 do
        local p = (t * (.045 + i * .012) + i * .37) % 1
        G.spr("leaf", -40 + p * (W + 80), 270 + i * 100 + sin(p * 12 + i) * 36 + p * 120, 13 + i * 3, false, t * 70 * (i % 2 == 0 and 1 or -1) + i * 50, .5, "#d6e6b4")
    end
end
-- the title and the four modes: words only, one under another in the middle
-- The main screen's four words each have an unseen UI Button over them (Scene: FM_Hover1..4 beside this.Root on the
-- canvas, Animator HF_TitleHover). A mouse resting on one makes its Animator scale it up (Highlighted, 1.2), and that
-- scale is how Lua learns which word is under the mouse: the input events give no position for a mouse only moved.
-- They are found by name once (their Text child, if any, is put away).
function A.hoverList()
    if V.hov then return V.hov end
    local L = {}
    pcall(function()
        local p = this.Root.parent
        for i = 1, 4 do
            local e = p:Find("FM_Hover" .. i)
            if e then L[i] = e; pcall(function() local c = e:GetChild(0); if c then c:SetActive(false) end end) end
        end
    end)
    V.hov = L; this.scriptObject:Log("[FM] hover buttons " .. tostring((L[1] and 1 or 0) + (L[2] and 1 or 0) + (L[3] and 1 or 0) + (L[4] and 1 or 0)))
    return L
end
-- the unseen buttons over the words are there only while the words are
function A.hoverShow(on)
    if V.hovOn == on then return end
    V.hovOn = on
    for i = 1, 4 do local e = A.hoverList()[i]; if e then pcall(function() e:SetActive(on and i <= 3) end) end end   -- (three words since 2026-12-02)
end
function A.drawTitleMenu()
    local ty = 112 + sin(now * 1.1) * 3
    G.text("Healing Forest", W / 2, ty + 9, 92, "#5a2a1099", "center", 1200)
    for _, o in ipairs(A.titleRim) do G.text("Healing Forest", W / 2 + o[1], ty + o[2], 92, "#fff3d6", "center", 1200) end
    G.text("Healing Forest", W / 2, ty, 92, "#b5532a", "center", 1200)
    -- Each word sways a little in turn so it reads as something to press. The one under the pointer (V.hot, set in
    -- A.pointer while the pointer is held down: the input events carry no position for a mouse that is only moved)
    -- grows, turns yellow and gets a star on each side.
    local K = V.hotK or {}; V.hotK = K
    -- the mouse resting on a word (no press): each unseen button is kept over its word, and one grown by its Animator
    -- (Highlighted, scale 1.2) is the one under the mouse
    A.hoverShow(true)
    if not V.hotOn then
        local k0 = (G.k and G.k > 0) and G.k or 1; local hov = nil
        for i, m in ipairs(A.modes()) do
            local e = A.hoverList()[i]
            if e then
                local ok, sx = pcall(function()
                    e.anchoredPosition = sg.Vector2.New(0, (H / 2 - (318 + (i - 1) * 84)) * k0); e.sizeDelta = sg.Vector2.New(380 * k0, 80 * k0)
                    return e.localScale.x
                end)
                -- a button that is shrinking back is the one the mouse has just left: only one growing or fully grown counts
                -- (2026-11-27 user: moving to another word, the highlight came late)
                if ok and sx then
                    local P = V.hovPrev or {}; V.hovPrev = P; local was = P[i] or 1; P[i] = sx
                    if sx > 1.04 and sx >= was - .0005 then hov = m.gm end
                end
                -- logged once each: that the scale can be read at all, and the first time a resting mouse is seen
                if not V.hovLog then V.hovLog = true; this.scriptObject:Log("[FM] hover scale read ok=" .. tostring(ok) .. " value=" .. tostring(sx)) end
                if hov and not V.hovSeen then V.hovSeen = true; this.scriptObject:Log("[FM] hover seen on " .. hov) end
            end
        end
        V.hot = hov
    end
    for i, m in ipairs(A.modes()) do
        local k = (K[i] or 0) + ((V.hot == m.gm and 1 or 0) - (K[i] or 0)) * .45; K[i] = k
        local y = 318 + (i - 1) * 84 + sin(now * 2 - i * .9) * 2.5; local size = floor(50 + 26 * k + .5)
        for _, o in ipairs(A.titleRim) do G.text(m.name, W / 2 + o[1] * .75, y + o[2] * .75 + 3, size, "#2a1a0e", "center", 640) end
        G.text(m.name, W / 2, y, size, k > .4 and "#ffd84a" or "#fff3d6", "center", 640)
        if k > .08 then
            local d = 54 + ulen(m.name) * 38 + sin(now * 9) * 5; G.alpha = k
            G.shape("star", W / 2 - d, y + 2, 30, 30, "#2a1a0e", now * 60); G.shape("star", W / 2 + d, y + 2, 30, 30, "#2a1a0e", -now * 60)
            G.shape("star", W / 2 - d, y, 24, 24, "#ffd84a", now * 60); G.shape("star", W / 2 + d, y, 24, 24, "#ffd84a", -now * 60)
            G.alpha = 1
        end
        V.buttons[#V.buttons + 1] = { x = W / 2 - 190, y = 318 + (i - 1) * 84 - 40, w = 380, h = 80, on = true, layer = 0, hold = m.gm, fn = function()
            if m.gm == "multi" then V.sub = { gm = "multi", name = m.name, code = "" }
            elseif m.gm == "new" then A.enter("single", "new")
            else A.enter("single", "continue") end
        end }
        -- beside 이어하기: the saved camp, small
        if m.gm == "continue" and V.menu and type(V.menu.save) == "table" then
            local sx = W / 2 + 120 + 44 * k
            for _, o in ipairs(A.titleRim) do G.text(A.saveLine(V.menu.save), sx + o[1] * .4, y + 8 + o[2] * .4, 17, "#2a1a0e", "left", 220) end
            G.text(A.saveLine(V.menu.save), sx, y + 8, 17, "#fff3d6", "left", 220)
        end
    end
end
-- the 3D picture behind the main screen and the character screen. The character screen also opens in the camp (A.openWard)
function A.menuView()
    if R3 then
        -- the character screen: the view close and low, the cat (bigger) on a round wooden floor in the left half of the
        -- screen; the arrows turn it in steps (V.wardYaw, eased), a slow sway on top
        if V.ward then R3.Look(.585, .40, 1.6) else R3.Look(.5 + sin(now * .12) * .03, .5, 1) end
        V.wardYawE = (V.wardYawE or 0) + ((V.wardYaw or 0) - (V.wardYawE or 0)) * .15
        if R3.Face then R3.Face(0, V.ward and 24 or nil) end   -- low, nearly from the side, on the character screen
        R3.noWheel = true; A.forestWhole()
        local items = { { key = "workshop", model = "workshop", x = .198, y = .2 }, { key = "counter", model = A.COUNTER, x = A.COUNTER_X, y = .365, s = A.COUNTER_S, yaw = A.COUNTER_YAW },
            not V.ward and { key = "t1", model = "table", x = .485, y = .64 } or { key = "t1", model = "table", x = .485, y = 3 },
            { key = "cat", model = A.lookModel(), x = .44, y = .47, h = V.ward and .14 or 0, s = A.CAT_S * (V.ward and 1.25 or 1), yaw = V.ward and (V.wardYawE + (V.demoFit and 0 or sin(now * .7) * 12)) or 0, anim = V.ward and (V.fitAnim or "IdleA") or "Hi", acc = V.fitAcc or A.lookAcc() },
            -- the stage: the camp's round log table pressed flat into a wooden floor
            V.ward and { key = "stage", model = "table", x = .44, y = .452, s = .16, sx = 2.2, sz = 2.2 } or nil }
        -- 2026-12-13 (user: "캐릭터 커스터마이징할 때, 선이나 건물, 조리대 같은것이 안보였으면 좋겠어"): on the character
        -- screen the workshop and the cooking counter are left out and the string lights over the camp (the Scene's
        -- HF3D_wires, HF3D_bulbs, HF3D_bulbs_on) are hidden; the main screen shows them again (by day: unlit), the camp sets them itself
        if V.ward then for i = #items, 1, -1 do local k = items[i] and items[i].key; if k == "workshop" or k == "counter" then table.remove(items, i) end end end
        if R3.Show then R3.Show("HF3D_wires", false); R3.Show("HF3D_bulbs", false); R3.Show("HF3D_bulbs_on", false) end
        if V.demoGuests then for i = 0, 7 do items[#items + 1] = { key = "dg" .. i, model = "guest_" .. i, x = .36 + i * .05, y = .62, s = A.GUEST_S, yaw = 0 } end end
        if V.demoNb then
            -- (2026-12-12) the states the neighbours' rounds use (A.NB_PATTERNS), each 3 s, to see how they look on the neighbour rigs
            local NBA = { "Quadruped_Idle", "Quadruped_Walk", "Quadruped_Eating", "Quadruped_Chiling", "Sleep", "Worship", "ATK1", "ATK2", "Cute1", "DigC", "MakeB", "Swiming", "Alert", "Tired", "Bow", "Run", "Jump", "Shoot", "Idle02", "Idle03", "IdleB", "IdleC", "Yes", "No" }
            local st = NBA[floor(now / 3) % #NBA + 1]
            if V.demoNbSt ~= st then V.demoNbSt = st; this.scriptObject:Log("[FM] NB anim=" .. st) end
            items[#items + 1] = { key = "nb", model = "nb_rabbit", x = .545, y = .5, s = V.demoNbS or 3.4, yaw = sin(now * .4) * 30, anim = st }
            items[#items + 1] = { key = "nb2", model = "nb_otter", x = .42, y = .52, s = V.demoNbS2 or 2.6, yaw = sin(now * .4 + 1) * 30, anim = st }
            -- the six Meshy neighbours (2026-12-11) in a row in front: bear, raccoon, owl, cat, fox, squirrel
            for i, id in ipairs(A.NB_MESHY) do
                items[#items + 1] = { key = "nbm" .. i, model = "nb_" .. id, x = .36 + (i - 1) * .04, y = .6, s = (V.demoNbMS or 1) * (A.NB_S[id] or .6), yaw = sin(now * .4 + i) * 30, anim = st }
            end
        end
        if R3.fxk and (R3.fxk.rim or 0) > .02 then for _, o in ipairs(items) do if o and o.key == "cat" then o.acc = (o.acc and o.acc ~= "") and (o.acc .. ",rim") or "rim" end end end
        pcall(R3.Sync, items)
    end

end
-- ---- The camp's 상점 (2026-12-24, user: "새게임 시작할때 나오는 상점을 인게임에서도 접속가능하게"): the screen a new game begins
-- with (the cat's items and colours, A.drawWardrobe) opened from the menu on the right. The view of the camp is kept in
-- V.wardCam and comes back when the screen closes (A.wardTick). By day only: at night the guests would wait unseen.
function A.openWard()
    if S.open then A.say("영업이 끝나면 열 수 있어요"); return end
    V.look = V.look or A.lookParse(nil)
    V.ward = true; V.wardTab = "all"; V.wardPage = 1; V.wardGo = nil; V.wardYaw = 0; V.wardYawE = 0
    if R3 then V.wardCam = { R3.fx, R3.fy, R3.zoom, R3.yaw, R3.elev } end
    V.press = nil; V.pan = nil; V.pinch = nil; V.twist = nil
end
-- is the character screen over the camp now? (a night, a mini-game or a scene that begins, also from the friend, closes it)
function A.wardTick()
    if V.ward and (S.open or V.panel or V.sc or V.cut or V.credits or V.intro) then V.ward = nil end
    if V.ward then return true end
    local c = V.wardCam
    if c then V.wardCam = nil; if R3 and not V.sc then R3.Look(c[1], c[2], c[3]); if R3.Face then R3.Face(c[4], c[5]) end end end
    return false
end
function A.drawMenu()
    -- behind the buttons the camp stands empty and the view drifts a little
    V.look = V.look or A.lookParse(nil)
    -- the first visit (2026-12-01 user: "처음 게임 시작할때 캐릭터부터 고르고 진행"): no cat chosen here and none kept by the
    -- server a moment after the main screen came up -> the wardrobe opens before the modes
    V.menuAt = V.menuAt or now
    -- (2026-12-02: no longer on the first visit; the character screen now opens on the way into a new game, see MODES)
    A.menuView()
    -- each new item worn together with the asset's own piece it is placed by (2026-12-01 user: "기준을 원래 있던 모델링
    -- (등산모자, 빨간안경, 앞치마)을 기준으로"): hats over the hiking hat, glasses over the red glasses, body items with
    -- the apron; front, side and walking
    if V.demoFit and now - V.demoFit > 3 then
        V.demoFit = now; V.demoFitN = (V.demoFitN or 0) + 1
        local FIT = { "pin_sprout", "pin_crown", "pin_berry", "pin_cream", "pin_melon", "pin_donut",
            "pin_ribbon", "pin_star", "hat_straw", "hat_chef", "hat_beanie", "hat_hiking", "hat_flower", "hat_mushroom", "hat_butterfly", "body_bag", "glasses_red,glasses_round", "glasses_red,glasses_sun",
            "glasses_red,glasses_heart", "bag_backpack" }
        local VIEWS = { { 0, "IdleA", "front" }, { 90, "IdleA", "side" } }
        local i = floor((V.demoFitN - 1) / 2) % #FIT + 1; local v = VIEWS[(V.demoFitN - 1) % 2 + 1]
        V.look = A.lookParse("2"); V.lookChosen = true; V.fitAcc = "face_03," .. FIT[i]; V.fitAnim = v[2]
        V.wardYaw = v[1]; V.wardYawE = v[1]; V.fitName = FIT[i] .. " " .. v[3]
        this.scriptObject:Log("[FM] FIT " .. V.demoFitN .. " " .. V.fitName)
    end
    if V.demoWard and now - V.demoWard > 3 then
        V.demoWard = now; V.demoWardN = (V.demoWardN or 0) + 1
        local tabs = A.wardTabs(); V.wardTab = tabs[(V.demoWardN % #tabs) + 1].key; A.lookRandom()
        this.scriptObject:Log("[FM] WARD look=" .. A.lookStr(V.look))
    end
    if V.ask then A.drawTitleArt(); A.drawAsk(); return end
    if V.ward then A.drawWardrobe(); if V.fitName then G.pill(330, 40, 300, 40, "#22382cee"); G.text(V.fitName, 480, 60, 22, "#fff3d6", "center", 300) end; return end
    A.drawTitleArt()
    local sub = V.sub
    if not sub then
        -- the ranking over the main screen (2026-12-02). The server's main-screen message, sent every few seconds, clears
        -- V.sheet, so V.rankMenu keeps it open; the words behind are not drawn and cannot be pressed
        if V.rankMenu then
            A.hoverShow(false); A.rankTick()
            if not V.sheet then A.rankSheet("menu") end
            A.drawSheet(); return
        end
        if V.shopMenu then
            A.hoverShow(false); A.gemTick()
            if not V.sheet then A.gemSheet() end
            A.drawSheet(); return
        end
        A.drawTitleMenu()
        -- the gem shop: a gem beside the star, with its name under it (2026-12-02)
        local ranked = A.feat("Ranking")
        if A.feat("GemShop") then
            local gx, gy = ranked and W - 180 or W - 74, H - 92
            G.spr("gem", gx, gy + 3, 74, false, 0, .4, "#000000"); G.spr("gem", gx, gy, 74)
            for _, o in ipairs(A.titleRim) do G.text("보석 상점", gx + o[1] * .35, H - 39 + o[2] * .35, 16, "#2a1a0e", "center", 106) end
            G.text("보석 상점", gx, H - 39, 16, "#fff3d6", "center", 106)
            V.buttons[#V.buttons + 1] = { x = gx - 51, y = gy - 44, w = 102, h = 112, on = true, layer = 0, fn = A.openShop }
        end
        -- the ranking: a star in the bottom right corner with its name under it (2026-12-02)
        if ranked then
            local rx, ry = W - 74, H - 92
            G.spr("gstar", rx, ry + 3, 86, false, 0, .4, "#000000"); G.spr("gstar", rx, ry, 86)
            for _, o in ipairs(A.titleRim) do G.text("매출 랭킹", rx + o[1] * .35, H - 39 + o[2] * .35, 16, "#2a1a0e", "center", 106) end
            G.text("매출 랭킹", rx, H - 39, 16, "#fff3d6", "center", 106)
            V.buttons[#V.buttons + 1] = { x = rx - 51, y = ry - 44, w = 102, h = 112, on = true, layer = 0, fn = function() V.rankMenu = true; A.openRank("menu") end }
        end
        return
    end
    -- Multi: make a room, go back into the last one, or type a friend's code. 2026-11-29 (user: "Multi Play 시 나오는 UI를
    -- 깔끔하게 만들어줘"): one panel with the mode's name on top and two cards side by side, "새 방" on the left (make a room,
    -- go on with the last one) and "친구 방 들어가기" on the right (the four code slots over a 3 x 4 key pad); 뒤로 sits in
    -- the panel's top left. It was one column: two buttons, the slots and a big key pad stacked, a small 뒤로 at the foot.
    A.hoverShow(false)
    G.rect(0, 0, W, H, "#16261caa")
    local px, py, pw, ph = W / 2 - 420, 92, 840, 548
    G.rr(px - 5, py - 5, pw + 10, ph + 10, "#5a3a22"); G.rr(px, py, pw, ph, "#fff3d6")
    G.button(px + 18, py + 18, 92, 38, "뒤로", function() V.sub = nil end, true, "ghost", 0, 16)
    G.text(sub.name, W / 2, py + 44, 40, "#b5532a", "center", 500)
    G.text("방 주인의 캠핑장을 둘이 함께 꾸려요 · 진행은 방 주인의 캠핑장에 저장돼요", W / 2, py + 82, 16, "#8a6540", "center", 700)
    local cw, ch, cy0 = 384, 410, py + 112
    local lx, rx = px + 24, px + pw - 24 - cw
    -- left card: a new room, or the last one
    G.rr(lx, cy0, cw, ch, "#f6e2b3")
    -- (2026-12-02: the room is the maker's saved camp, gone on with; the maker is its owner)
    G.text("내 캠핑장으로 방 만들기", lx + cw / 2, cy0 + 40, 24, "#3a2718", "center", cw)
    G.text("방을 만들면 코드 4자리가 생겨요", lx + cw / 2, cy0 + 78, 15, "#8a6540", "center", cw - 30)
    G.text("친구에게 알려 주면 함께 할 수 있어요", lx + cw / 2, cy0 + 100, 15, "#8a6540", "center", cw - 30)
    G.button(lx + 32, cy0 + 140, cw - 64, 64, "방 만들기", function() A.enter(sub.gm, "create") end, true, "ember", 0, 24)
    local save = V.menu and V.menu.save
    G.rr(lx + 32, cy0 + 236, cw - 64, 68, "#fff3d6")
    if type(save) == "table" then
        G.text("저장된 내 캠핑장을 이어서 해요", lx + cw / 2, cy0 + 257, 15, "#8a6540", "center", cw - 70)
        G.text(A.saveLine(save), lx + cw / 2, cy0 + 282, 18, "#3a2718", "center", cw - 70)
    elseif save == false then
        G.text("저장된 캠핑장이 없어요", lx + cw / 2, cy0 + 257, 15, "#8a6540", "center", cw - 70)
        G.text("새 캠핑장으로 시작해요", lx + cw / 2, cy0 + 282, 18, "#3a2718", "center", cw - 70)
    else G.text("저장된 캠핑장을 확인하고 있어요", lx + cw / 2, cy0 + 270, 15, "#8a6540", "center", cw - 70) end
    G.text("방 주인이 게임을 끝내면", lx + cw / 2, cy0 + 344, 15, "#b5532a", "center", cw - 30)
    G.text("친구도 함께 메인 화면으로 돌아가요", lx + cw / 2, cy0 + 366, 15, "#b5532a", "center", cw - 30)
    -- right card: a friend's room by its code
    G.rr(rx, cy0, cw, ch, "#f6e2b3")
    G.text("친구 방 들어가기", rx + cw / 2, cy0 + 40, 24, "#3a2718", "center", cw)
    for i = 1, 4 do
        local x = rx + cw / 2 - 134 + (i - 1) * 70
        local cur = #sub.code + 1 == i
        G.rr(x, cy0 + 66, 58, 62, cur and "#e8873a" or "#5a3a22"); G.rr(x + 3, cy0 + 69, 52, 56, "#fff3d6")
        G.text(sub.code:sub(i, i), x + 29, cy0 + 98, 34, "#3a2718", "center", 58)
    end
    local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "지움", "0", "입장" }
    for i, k in ipairs(keys) do
        local cx, cy = rx + cw / 2 - 159 + ((i - 1) % 3) * 108, cy0 + 146 + floor((i - 1) / 3) * 64
        local on = true
        if k == "입장" then on = #sub.code == 4 elseif k ~= "지움" then on = #sub.code < 4 else on = #sub.code > 0 end
        G.button(cx, cy, 102, 54, k, function()
            if k == "지움" then sub.code = sub.code:sub(1, -2)
            elseif k == "입장" then A.enter(sub.gm, "join", sub.code)
            else sub.code = sub.code .. k end
        end, on, k == "입장" and "ember" or (k == "지움" and "ghost" or "dark"), 0, 22)
    end
end
function A.frame(dt)
    if not A.enabled() then return end
    if not V.setup then A.setup() end
    local okRect, rect = pcall(function() return this.Root.rectTransform.rect end)
    if okRect and rect and rect.width and rect.width > 0 then G.k = min(rect.width / W, rect.height / H) end
    -- the self-test presses like a finger: between frames, while last frame's buttons are still registered
    if V.demo and S and C and not V.intro then B.tick(dt) end
    G.begin()
    if not S or not C then
        now = now + dt
        if now - V.hello > ((V.menu and C) and 3 or 1) and this.Server then V.hello = now; this.scriptObject:CallServer(this.Server, "Hello") end
        if V.menu and C then
            if not R3 then local v3 = rawget(_G, "HF3D_VIEW"); if v3 and v3.on then R3 = v3; pcall(function() local found, raw = this.Root:GetComponentByType(typeof(sg.UI.RawImage)); if found then raw.color = sg.Color.New(0, 0, 0, 0) end end) end end
            -- the self-test goes straight into its own quick camp
            -- (a Scene marker FM_Demo_single / _duo / _multi opens that mode instead, for checks without a finger)
            if (V.demo or V.demoGm) and not V.entering and not V.demoOver then
                local g = V.demoGm or "single"
                if g == "duo" or g == "multi" then A.demoParty(g) else A.enter(g, "own") end
            end
            A.drawMenu()
            local toast = V.toast
            if toast and now < toast.untilAt then local w = ulen(toast.t) * 19 + 50; G.pill(W / 2 - w / 2, H - 78, w, 44, "#22382cee"); G.text(toast.t, W / 2, H - 55, 22, "#fff3d6", "center", w) end
            A.drawNet(); G.finish(); return
        end
        G.rect(0, 0, W, H, "#1f3a2b"); G.text("캠핑장을 불러오는 중…", W / 2, H / 2, 28, "#fff3d6", "center")
        A.drawNet(); G.finish(); return
    end
    -- Game time (the clock "now") moves here. The cheat speed runs several steps a frame, or one shorter step, so
    -- nothing is skipped at high speed; 0 pauses. The server runs its own clock at the same speed (FMRules Tick).
    local sp = S.cheat and S.cheat.speed or 1
    local reps, stepDt = 1, dt * sp
    if sp > 1 then reps = floor(sp); stepDt = dt end
    -- no connection: the camp stands still, and the server is asked for it until it answers
    if A.netLost() then
        reps = 1; stepDt = 0
        if V.net - (V.helloAt or -9) > 3 then V.helloAt = V.net; this.scriptObject:CallServer(this.Server, "Hello") end
    end
    local run = CH.dash and 5 or 1
    for _ = 1, reps do
        now = now + stepDt
        local way = cat.path and cat.path.pts; local wp = way and way[1]
        if wp and A.step(cat, wp[1], wp[2], stepDt, .95 * run) then table.remove(way, 1) end
        if way and #way == 0 then
            cat.path = nil; local f = cat.after; cat.after = nil
            if f then f() end
        end
        if A.coop() and hypot(pal.x - cat.x, pal.y - cat.y) > .075 then A.step(pal, cat.x - .055 * cat.face, cat.y + .02, stepDt, .9 * run) end
        for _, o in pairs(peers) do o.walking = o.tx ~= nil and not A.step(o, o.tx, o.ty, stepDt, .95) end
        A.tickLocal(stepDt)
        if V.panel then P.tick(stepDt) end
    end
    A.report(dt)
    if not R3 then local v3 = rawget(_G, "HF3D_VIEW"); if v3 and v3.on then
        R3 = v3; this.scriptObject:Log("[FM] 3D view on")
        -- the backdrop of the stage goes clear so the camp shows through
        pcall(function() local found, raw = this.Root:GetComponentByType(typeof(sg.UI.RawImage)); if found then raw.color = sg.Color.New(0, 0, 0, 0) end end)
    end end
    -- (the guide's target under the screen UI or off it: the camera goes to it first, A.drawGuideArrow)
    if R3 and V.sc then A.sceneCam()
    elseif R3 and V.guidePan and not V.pan and not V.panel and A.guideOn() then R3.Follow(V.guidePan[1], V.guidePan[2], dt)
    elseif R3 and A.freeCam() and cat.path and not V.pan then
        local cx, cy = A.px(cat.x, cat.y, 1)
        if cx < 280 or cx > W - 280 or cy < 230 or cy > H - 230 then R3.Follow(cat.x, cat.y, dt) end
    end
    local ward = A.wardTick()
    if R3 then local ok3, why3 = pcall(ward and A.menuView or A.view3d); if not ok3 and V.err3 ~= why3 then V.err3 = why3; this.scriptObject:Log("[FM] VIEW3D_ERROR " .. tostring(why3)) end end
    NETRNG.vis = 1
    if ward then A.drawWardrobe() elseif V.panel then P.draw() elseif V.sc then A.drawScene() else A.drawMap(); A.drawPlace(); A.drawGuide() end
    NETRNG.vis = 0
    if CH.dbg and C.cheats then A.drawDebug() end
    -- Single: the ending is over (its pictures, sheet, fireworks and credits are all closed): the expansion begins
    local calm = not S.open and not V.sc and not V.cut and not V.credits and not V.intro and not V.panel and not V.place and not V.lock and not ward
    -- the guide begins with a small scene, once a camp: nothing of the guide is done yet (a marked test skips it, FM_Demo_guide shows it)
    -- (2026-12-24, user: "오프닝 초반에 건너뛰기 입력이 먹지않고 ... 수달 이웃의 컷신이 안나오는": it used to begin in the very frame
    -- the camp arrived, under the opening, took its touches and was over unseen. It waits for the opening now, also for
    -- the answer that asks for one, V.entering)
    if V.introWant or (V.entering and now - V.entering < 6) then calm = false end
    if calm and not V.wantShow and not V.shown.guide and A.v2() and A.guideOn() and S.tut == 0 and (V.gm == "single" or not A.online()) and (not V.demo or V.demoGuide) and not V.sheet and not cat.path then A.startScene("guide")
    elseif V.wantShow and calm then A.startScene(V.wantShow)
    elseif V.wantExpand and calm and not V.sheet then V.wantExpand = nil; A.expandSheet() end
    if S.ended and not S.ext and not S.show and not S.open and not V.cut and not V.sc and not V.credits and not V.sheet and not V.panel and now - (V.expandAt or -9) > 3 then
        V.expandAt = now
        A.send("Expand", {}, function(r) if r and r.ok then cat.path = nil; A.sayResult(r) end end)
    end
    -- the record window is waiting and no answer came: say so
    if V.sheet and V.sheet.record and V.recAt and not (V.rec and V.rec.best) and now - V.recAt > 9 then V.sheet.record = true; A.recordSheet(); V.recAt = nil end
    -- the ending sheet opened before the review reached the client: open it again with the review
    if V.endingOpen and S.ui and S.ui.review then
        V.endingOpen = nil; if V.sheet and V.sheet.ending then A.endingSheet() end
    end
    -- the gem shop opened in the camp (2026-12-24): its answers, and the platform's gem display goes when the window does
    if V.shopMenu then if V.sheet and V.sheet.shop then A.gemTick() else V.shopMenu = nil; V.shopSay = nil end end
    if A.attCan() and not V.attTold and not A.guideOn() and not S.open and not V.sheet and not V.panel and not ward and now - (V.campAt or now) > 4 then V.attTold = true; A.say("오늘의 출석 선물이 와 있어요 · 오른쪽 출석을 눌러요") end
    V.campAt = V.campAt or now
    if V.sheet and (not V.panel or V.sheet.cheat) then A.drawSheet() end
    if V.cut and not V.panel then A.drawCutscene() end
    -- (an ending's scene is over: the camp comes back out of the dark)
    if V.scOut then local a = 1 - (now - V.scOut) / .7; if a <= 0 or V.credits then V.scOut = nil else G.alpha = a; G.rect(0, 0, W, H, "#000000"); G.alpha = 1 end end
    if V.credits and not V.panel then A.drawCredits() end
    if V.demoIntro == true then V.demoIntro = 1; V.introWant = true end
    if V.introWant and not V.intro and not V.panel then V.introWant = nil; A.startIntro() end
    if V.intro then A.drawIntro() end
    local toast = V.toast
    if toast and now < toast.untilAt and not (V.panel and V.panel.phase ~= "play") then
        if A.campShown() then A.toastLow(toast.t)
        else
            local w = ulen(toast.t) * 19 + 50
            -- (2026-12-13: at the top too, under the mini-games' card)
            G.pill(W / 2 - w / 2, 96, w, 44, "#22382cee"); G.text(toast.t, W / 2, 119, 22, "#fff3d6", "center", w)
        end
    end
    A.drawNet()
    G.finish()
end

function this.OnStart()
    json = require("cjson"); input = this.serviceApi.inputService; ui = this.serviceApi.uiService
    input.OnActionPosition:AddListener(this.OnPointer)
    input.OnButtonAction:AddListener(this.OnKey)
    this.scriptObject:Log("[FM] client start root=" .. tostring(this.Root ~= nil) .. " server=" .. tostring(this.Server ~= nil))
end

-- The camp is played by touch, not by walking: my own Character stands unused somewhere in the forest, and the engine drew
-- its yellow see-through outline over the trees in front of it (2026-11-29 user: "아래쪽에 이상한 캐릭터 아웃라인은 뭐야? 제거해줘").
-- Its model is hidden on this client (Character:SetModelVisible(false)), again for a new Character after a respawn.
local function hideMe()
    local ps = this.serviceApi.playerService
    local me = ps and ps.localPlayer
    local ch = me and me.character
    if ch == nil or V.meHidden == ch then return end
    ch:SetModelVisible(false)
    if ch.IsModelVisible == false then V.meHidden = ch end   -- (a model not ready yet keeps it true: tried again next frame)
end

-- The platform's chat window (ChatService) is shown only in 같이하기 (V.gm "multi"), while the camp itself is on the
-- screen, by day or by night (2026-12-02 user): not on the main screens, alone (a new game or 이어하기), in a
-- mini-game, or in the ending (pictures, sheet, fireworks, credits).
-- Showing is asked once; hiding again every second, since a window made late would miss the first request.
-- Since the same day it also waits for the speech bubble button (V.chatWant): closed at first, and after leaving the room.
function A.campShown()
    if not S or not C or V.panel or V.cut or V.sc or V.credits or V.intro or V.ward then return false end
    return not (V.sheet and V.sheet.ending)
end
function A.chatShown() return V.gm == "multi" and V.chatWant == true and A.campShown() end
-- The message while the camp is on the screen, alone or together (2026-12-02 user): the chat of 같이하기 stands at the
-- bottom middle and covered it, so it goes under the chat, into the gap between the ingredients and the 레시피 button;
-- long words take smaller letters, then two lines. Alone it stands in the same place.
function A.toastLow(t)
    local n = 0
    for _, k in ipairs(C.items) do if S.inv[k] > 0 or k == "fish" or k == "clam" or k == "herb" or k == "wood" or k == "stone" then n = n + 1 end end
    -- 2026-12-13 (user: "아래에 노출되는 알림 UI는 위쪽에서 노출되도록 해줘"): at the top, between the purse (A.drawMap
    -- V.hudTopR) and the engine's menu in the top right corner; under that row while the guide card stands there
    -- (same day, user: "알림은 알아보기 쉽게 화면 가운데 위쪽에 노출시켜줘"): in the middle, just under the top row
    local x0, x1 = W / 2 - 330, W / 2 + 330
    local room = x1 - x0 - 32
    local size, lines
    for _, sz in ipairs({ 22, 18, 16, 14, 12 }) do
        size = sz; lines = {}; local cur = ""
        for word in t:gmatch("%S+") do
            local try = cur == "" and word or (cur .. " " .. word)
            if cur ~= "" and ulen(try) * sz * .87 > room then lines[#lines + 1] = cur; cur = word else cur = try end
        end
        lines[#lines + 1] = cur
        if #lines == 1 or (#lines == 2 and sz <= 18) then break end
    end
    local w = 0
    for _, l in ipairs(lines) do w = max(w, ulen(l) * size * .87) end
    w = min(w + 32, x1 - x0)
    local h = #lines == 1 and 44 or (#lines * (size + 5) + 12)
    local cx, y = W / 2, 82
    G.pill(cx - w / 2, y, w, h, "#22382cee")
    for i, l in ipairs(lines) do G.text(l, cx, y + h / 2 + (i - (#lines + 1) / 2) * (size + 5) + 1, size, "#fff3d6", "center", x1 - x0) end
end
function A.chat(dt)
    if not A.enabled() then return end
    if V.gm ~= "multi" then V.chatWant = nil end
    local show = A.chatShown()
    V.chatT = (V.chatT or 0) + dt
    if V.chatOn == show and (show or V.chatT < 1) then return end
    V.chatT = 0
    local chat = this.serviceApi.chatService
    if chat == nil then return end
    chat:SetChatUIVisible(show)
    if V.chatOn ~= show then V.chatOn = show; this.scriptObject:Log("[FM] CHAT " .. (show and "show" or "hide")) end
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    local dt = min(.05, deltaTime or 0)
    V.net = (V.net or 0) + min(.5, deltaTime or 0)   -- (at most half a second a frame: an app coming back is not "no connection")
    pcall(hideMe)
    if not this.Root or not ui then return end
    local ok, why = pcall(A.frame, dt)
    pcall(A.music, dt)
    pcall(A.chat, dt)
    pcall(A.purse)
    if not ok and V.errors ~= why then V.errors = why; this.scriptObject:Log("[FM] FRAME_ERROR " .. tostring(why)) end
end

function this.OnDestroy()
    if input then input.OnActionPosition:RemoveListener(this.OnPointer); input.OnButtonAction:RemoveListener(this.OnKey) end
end
