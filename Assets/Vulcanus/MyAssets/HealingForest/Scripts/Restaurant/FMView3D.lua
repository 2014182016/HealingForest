-- 3D camp view (ClientScriptObject FM_View3D), a port of the "R3" module of output/prototype/camp3d_game.html
-- (design: docs/superpowers/specs/2026-11-22-healingforest3d-design.md). The game (FMClient) keeps its rules, HUD,
-- windows and mini-games on the 2D stage; this script only stands the camp up in 3D. Each frame FMClient hands over a
-- list of things ({ key, model, x, y, h, yaw, s, sx, sz, tilt }) and this script clones, moves and hides model Entities to match.
-- A place of the game (x, y: fractions of the old one-screen picture) is a point of the ground under HF3D_World:
-- X = -16 + 32 x (right), Z = 11.75 - 23.5 y (the top of the picture is far from the camera), ground at local y 0,
-- all times U (the size of HF3D_World in the Scene: the camp is built small so the whole view lies inside the engine's
-- shadow distance).
-- Models: one source Entity per model, HF3D_<id>, under HF3D_World/HF3D_Sources (made by
-- output/tools/models/make_model_prefabs.ps1 and bake_scene.ps1); clones are local to this client (World:Instantiate).
-- Camera: the FreeCameraController HF3D_Cam, raised above the player camera, circling a focus point from 50 degrees.
-- Light: the Scene's directional Light, the ambient light and the fog follow the time of day (M.Night, the prototype's
-- applyTime: day, an orange dusk, night).
-- APIs (docs-confirmed 2026-11-22/23): World:Find / Instantiate, WorldObject position / eulerAngles / localScale /
-- SetActive, CameraService:FindCameraController / GetGameCamera, CameraController priority,
-- GameCamera:ScreenPointToRay, Camera:WorldToScreenPoint, sg.Light color / intensity,
-- EnvironmentService.renderSetting ambientLight / fog / fogColor / fogStartDistance / fogEndDistance.
-- FMClient reaches this script through the global HF3D_VIEW (set in OnStart).
---@class FMView3D: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)

local MAPW, MAPD, ELEV = 32, 23.5, 50
local TILT = { 28, 82 }  -- how low and how high the camera may look from (44 to 64 until 2026-12-24, user: "pitch를 좀 더 카메라 돌릴수있게"; at 28 the far forest still fills the top of the view from every side)
local M = { on = false, cam = nil, zoom = 1, fx = .5, fy = .5, yaw = 0, elev = ELEV, made = 0, live = 0, lamp = 0, wheelK = .15, wheelDir = 1, clock = 0 }
local U = 1             -- the size of HF3D_World (read from the Scene)
local O = nil           -- world position of HF3D_World
local rig = nil         -- the FreeCameraController
local sources = {}      -- model id -> source Entity (false when the Scene has none)
local pool = {}         -- key -> { e, model, x, y, h, yaw, s, seen }
local spare = {}        -- model id -> hidden clones ready to be used again
local frame = 0
local fov = 60
local YAW0 = 180        -- glTF models look along +Z; turned round they face the camera
local sunE, sun, env = nil, nil, nil
local wheel = { y = nil, moved = 0, event = nil, fn = nil }   -- the mouse wheel, heard through an unseen Scroll View (see setup)
local NOTCH = 20 / 3390 -- how far one step of the wheel moves the Scroll View (its Scroll Sensitivity over what its Content can travel)
local camD = 28         -- camera distance this frame (world units)

local function log(s) this.scriptObject:Log("[FM3D] " .. s) end

-- land point (x, y) at height h -> world position
function M.World(x, y, h)
    return sg.Vector3.New(O.x + (-MAPW / 2 + MAPW * x) * U, O.y + (h or 0) * U, O.z + (MAPD / 2 - MAPD * y) * U)
end
-- world position -> screen pixels (x, y) and depth (z; behind the camera when below 0)
function M.Screen(w) return M.cam:WorldToScreenPoint(w) end
-- screen pixels -> land point under them, or nil when the ray misses the ground
function M.Ground(sx, sy)
    local ray = M.gameCam:ScreenPointToRay(sg.Vector3.New(sx, sy, 0))
    local o, d = ray.origin, ray.direction
    if d.y > -1e-4 then return nil end
    local t = (O.y - o.y) / d.y
    return ((o.x + d.x * t - O.x) / U + MAPW / 2) / MAPW, (MAPD / 2 - (o.z + d.z * t - O.z) / U) / MAPD
end
function M.Look(x, y, zoom) M.fx, M.fy = x, y; if zoom then M.zoom = zoom end end
-- turning (prototype R3.rotate): the camera goes round the focus by dyaw degrees (to the right when above 0) and
-- higher by delev degrees; ease: a step from a button or a key is taken smoothly
function M.Turn(dyaw, delev, ease)
    if ease then M.yawTo = (M.yawTo or M.yaw) + (dyaw or 0) else M.yaw = M.yaw + (dyaw or 0); M.yawTo = nil end
    local e = M.elev + (delev or 0)
    M.elev = e < TILT[1] and TILT[1] or (e > TILT[2] and TILT[2] or e)
end
-- the view from a given side (0 = from the front, as the camp is painted) and height
function M.Face(yaw, elev) M.yaw = yaw or 0; M.elev = elev or ELEV; M.yawTo = nil end
function M.Turned() return math.abs(((M.yawTo or M.yaw) + 180) % 360 - 180) > .5 or math.abs(M.elev - ELEV) > .5 end

-- ---- looking around (prototype camera): the focus stays over the land, the zoom between its limits. On the one-screen
-- camp (quick, duo) the view only moves as far as zooming in leaves room; in Single (M.wide, set by FMClient A.freeCam)
-- the limits are the prototype's. ----
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end; return v end
function M.Clamp()
    if not M.wide then
        M.zoom = clamp(M.zoom, 1, 1.6)
        local m = (1 - 1 / M.zoom) * .5
        M.fx = clamp(M.fx, .5 - m, .5 + m); M.fy = clamp(M.fy, .5 - m, .5 + m)
        return
    end
    M.zoom = clamp(M.zoom, .6, 1.6)
    local m = .42 / M.zoom
    -- (2026-12-07: the land goes on north of the camp to y -.75, so the view goes up there too; bake_scene.ps1 Cams keeps the same limits)
    M.fx = clamp(M.fx, -1 + m, .78)
    M.fy = clamp(M.fy, math.min(.5, -.75 + .8 * m), math.max(.9, 1.75 - .8 * m))
end
-- drag: the ground point taken hold of stays under the finger (sx, sy: real screen pixels)
function M.PanStart(sx, sy) local gx, gy = M.Ground(sx, sy); M.grab = gx and { gx, gy } or nil end
function M.PanMove(sx, sy)
    if not M.grab then return end
    local gx, gy = M.Ground(sx, sy)
    if gx then M.fx = M.fx + (M.grab[1] - gx) * .9; M.fy = M.fy + (M.grab[2] - gy) * .9; M.Clamp() end
end
function M.ZoomBy(f) M.zoom = M.zoom * f; M.Clamp() end
-- the view eases to a land point (the cat walking out of sight)
function M.Follow(x, y, dt)
    local k = 1 - math.exp(-2.2 * dt)
    M.fx = M.fx + (x - M.fx) * k; M.fy = M.fy + (y - M.fy) * k; M.Clamp()
end

local function find(name)
    local ok, e = pcall(function() return this.serviceApi.world:Find(name, typeof(sg.WorldObject)) end)
    return ok and e or nil
end
local function source(model)
    local s = sources[model]
    if s == nil then
        -- our own models are HF3D_<id>; a provided prop (Tree_Oak, Bush_Round_L ...) is found by its own name
        s = find("HF3D_" .. model) or find(model) or false
        if not s then log("no source for " .. model) end
        sources[model] = s
    end
    return s or nil
end
-- a thing of the Scene shown or hidden by name (the lit bulbs of the string lights)
local shown = {}
function M.Show(name, on)
    if shown[name] == on then return end
    shown[name] = on
    local e = find(name); if e then pcall(function() e:SetActive(on) end) end
end

-- ---- moving water (the prototype's stepWater, by other means: a Material cannot be reached from Lua on a model inside a
-- prefab, so nothing slides by its picture). The sea's two sheets of ripple lines drift in small circles against each
-- other; down the waterfall and over the pool's lip short sheets of streaks run from top to bottom, again and again.
-- FALLS: from (X, height, Z) to (X, height, Z) on the prototype's ground, how many, width, length, seconds for the way. ----
local water, waterT = nil, 0
local FALLS = { { 25.6, 5.2, 0, 24.5, .9, 0, 6, .55, 1.5, 1 }, { 23, .8, 0, 22.5, .05, 0, 3, .9, .5, .7 } }
function M.Water(dt)
    local function at(X, h, Zp) return sg.Vector3.New(O.x + X * U, O.y + h * U, O.z - Zp * U) end
    if not water then
        water = { a = find("HF3D_sea"), b = find("HF3D_sea_b"), drops = {} }
        local src = find("HF3D_fall")
        if src then
            for _, f in ipairs(FALLS) do
                for i = 1, f[7] do
                    local ok, e = pcall(function() return this.serviceApi.world:Instantiate(src, at(f[1], f[2], f[3]), sg.Quaternion.New(0, 0, 0, 1)) end)
                    if ok and e then
                        pcall(function() e:SetActive(true); e.eulerAngles = sg.Vector3.New(0, 90, 0) end)
                        water.drops[#water.drops + 1] = { e = e, f = f, ph = (i - 1) / f[7] }
                    end
                end
            end
        end
        log("water sea=" .. tostring(water.a ~= nil) .. "," .. tostring(water.b ~= nil) .. " streaks=" .. #water.drops)
    end
    waterT = waterT + dt; local t = waterT
    if water.a then water.a.position = at(math.cos(t * .45) * .9, .018, math.sin(t * .45) * .9) end
    if water.b then water.b.position = at(math.cos(1 - t * .7) * .7, .024, math.sin(1 - t * .7) * .7) end
    for _, d in ipairs(water.drops) do
        local f = d.f; local p = (d.ph + t / f[10]) % 1; local k = math.sin(math.pi * p); local len = f[9] * k
        d.e.position = at(f[1] + (f[4] - f[1]) * p, f[2] + (f[5] - f[2]) * p - len / 2, f[3] + (f[6] - f[3]) * p)
        d.e.localScale = sg.Vector3.New(f[8] * U, math.max(len, .001) * U, U)
    end
end

-- ---- animated characters (2026-12-01): the Pspsps cats (HF3D_chibi_*) and the penguin guests (HF3D_guest_*) carry an
-- Animator on their root (make_character_prefabs.ps1). An item may ask for a state (it.anim: Animator:Play by state
-- name, only when it changes), a Bool parameter (it.flag = name, it.on = value: the penguin's isRun) and accessories
-- (it.acc: "id,id,..."; the child Entities acc_<id> of the clone are switched on, every other one of ACC off). it.rate: how
-- fast its clips run (Animator.speed; the penguins' steps go with the ground they cover, FMClient walker).
-- Docs: Animator Play / SetBool, WorldObject GetComponentByType, GameEntity Find (searches descendant Entities). ----
-- accessories (child Entities acc_<id>) and faces (face_XX, 2026-12-01: one copy of the body renderer per face)
M.ACC = { "rim", "pin_sprout", "pin_berry", "pin_cream", "pin_melon", "pin_crown", "pin_donut", "pin_ribbon", "pin_star", "hat_hiking", "glasses_red", "tool_pan", "tool_spade", "tool_baton", "tool_whirligig", "tool_fish", "tool_meat", "body_bag",
    "hat_straw", "hat_chef", "hat_beanie", "glasses_round", "glasses_sun", "glasses_heart", "bag_backpack", "hat_butterfly", "hat_flower", "hat_mushroom",
    "face_03", "face_04", "face_06", "face_08", "face_11", "face_13", "face_14", "face_15", "face_20", "face_22" }
local function animOf(p)
    if p.an == nil then
        p.an = false
        local ok, found, comp = pcall(function() return p.e:GetComponentByType(typeof(sg.Animator)) end)
        if ok and found and comp then p.an = comp elseif not M.animErr then M.animErr = true; log("no Animator on " .. p.model .. " " .. tostring(found)) end
    end
    return p.an or nil
end
local accCache = setmetatable({}, { __mode = "k" })   -- clone -> { id -> child Entity or false }
local function animate(p, it)
    if it.anim and p.st ~= it.anim then
        local a = animOf(p)
        if a then local ok, why = pcall(function() a:Play(it.anim) end); if not ok and not M.playErr then M.playErr = true; log("Play " .. it.anim .. ": " .. tostring(why)) end end
        p.st = it.anim
    end
    if it.flag and p.fl ~= tostring(it.on) then
        local a = animOf(p)
        if a then pcall(function() a:SetBool(it.flag, it.on == true) end) end
        p.fl = tostring(it.on)
    end
    if it.rate and math.abs((p.rate or 1) - it.rate) > .06 then
        local a = animOf(p)
        if a then pcall(function() a.speed = it.rate end) end
        p.rate = it.rate
    end
    local want = it.acc or ""
    if p.acc ~= want and (it.acc or p.acc) then
        local list = accCache[p.e]; if not list then list = {}; accCache[p.e] = list end
        local on = {}; for id in want:gmatch("[^,]+") do on[id] = true end
        for _, id in ipairs(M.ACC) do
            local c = list[id]
            if c == nil then
                local nm = (id == "rim" or id:match("^face_")) and id or ("acc_" .. id)   -- (rim: the body once more with the edge light's material, see the lights below)
                local ok, found = pcall(function() return p.e:Find(nm) end)
                c = (ok and found) or false; list[id] = c
                if not c and on[id] and not M.accErr then M.accErr = true; log("no " .. nm .. " under " .. p.model) end
            end
            if c then pcall(function() c:SetActive(on[id] == true) end) end
        end
        p.acc = want
    end
end

local function place(p, it)
    if it.anim or it.flag or it.acc or p.acc then animate(p, it) end
    local x, y, h, yaw, s = it.x, it.y, it.h or 0, it.yaw or 0, it.s or 1
    local sx, sz, tilt = it.sx or s, it.sz or s, it.tilt or 0
    if p.x ~= x or p.y ~= y or p.h ~= h then p.e.position = M.World(x, y, h); p.x, p.y, p.h = x, y, h end
    if p.yaw ~= yaw or p.tilt ~= tilt then p.e.eulerAngles = sg.Vector3.New(0, (it.raw and 0 or YAW0) + yaw, tilt); p.yaw = yaw; p.tilt = tilt end
    if p.s ~= s or p.sx ~= sx or p.sz ~= sz then p.e.localScale = sg.Vector3.New(sx * U, s * U, sz * U); p.s, p.sx, p.sz = s, sx, sz end
end

-- The things that should stand in the camp this frame. At most a few new clones are made per frame.
function M.Sync(items)
    if not M.on then return end
    frame = frame + 1
    local budget = 16
    for _, it in ipairs(items) do
        local p = pool[it.key]
        if p and p.model ~= it.model then
            p.e:SetActive(false); spare[p.model] = spare[p.model] or {}; table.insert(spare[p.model], p.e); pool[it.key] = nil; p = nil
        end
        if not p then
            local list = spare[it.model]; local e = list and table.remove(list) or nil
            if e then e:SetActive(true)
            elseif budget > 0 then
                local src = source(it.model)
                if src then
                    budget = budget - 1
                    local ok, made = pcall(function() return this.serviceApi.world:Instantiate(src, M.World(it.x, it.y, it.h or 0), sg.Quaternion.New(0, 0, 0, 1)) end)
                    if ok and made then e = made; M.made = M.made + 1; pcall(function() made:SetActive(true) end)
                    else sources[it.model] = false; log("clone failed " .. it.model .. " " .. tostring(made)) end
                end
            end
            if e then p = { e = e, model = it.model }; pool[it.key] = p end
        end
        if p then p.seen = frame; place(p, it) end
    end
    local n = 0
    for key, p in pairs(pool) do
        if p.seen ~= frame then
            p.e:SetActive(false); spare[p.model] = spare[p.model] or {}; table.insert(spare[p.model], p.e); pool[key] = nil
        else n = n + 1 end
    end
    M.live = n
end

-- ---- the time of day (the prototype's TIMES: day, dusk, night). k = 0 day .. 1 night. Sun colour and strength, where it
-- stands (sx, sy, sz from the focus, prototype axes), the sky's light, the far colour (fog), how far the lamps are on. ----
local TIMES = {
    { sun = { 1, .957, .863 }, sunI = .45, pos = { -16, 30, 14 }, sky = { 1, 1, 1 }, skyI = .62, far = { .208, .341, .227 }, lamp = 0 },
    { sun = { 1, .604, .361 }, sunI = .36, pos = { -26, 10, 4 }, sky = { 1, .769, .643 }, skyI = .5, far = { .29, .247, .188 }, lamp = .55 },
    { sun = { .561, .659, 1 }, sunI = .12, pos = { -10, 30, 10 }, sky = { .353, .471, .69 }, skyI = .24, far = { .043, .094, .078 }, lamp = 1 } }
-- the engine's light against the prototype's: the engine puts ACES tone mapping over the picture (its post-processing,
-- out of Lua's reach), which darkens the middle tones; the prototype has none. Set by eye against the prototype's picture.
M.sunK, M.skyK = 1.3, 1.3   -- 2026-11-24: grass brightness of the opening view measured against the prototype
local atan2 = math.atan2 or math.atan
local nightAt = -1
-- ---- the seven light effects (2026-12-24, user: "게임은 그대로 두고 빛만 손봐 줘 ... 하나씩 켜고 끌 수 있게 스위치 형식 · 낮과 밤에서 각각
-- 조절하면서 테스트"): M.FX.d and M.FX.n hold how strong each is by day and by night, 0 (off) to 3; between the two the evening
-- mixes them. What each one is made of:
--   shadow  two directional lights stand in the Scene. Off: as before, the pale blue one (Light(Clone), no shadows) is the
--           brighter of the two and so URP's main light. On: the sun (Light, soft shadows) takes most of the same total, so
--           the ground in the light stays as bright as before and only what the sun does not reach gets darker and bluer.
--           The fire's shadows by night are flat shapes (fx_long) laid by FMClient A.lightItems.
--   rim     the child Entity "rim" of every character (provided shader ZammySmith/SimpleLit, Rim Light, added); its colour is set here
--   ray, spark   models laid by FMClient A.lightItems; their colour is set here
--   bloom, vig, grade   URP Volumes of ours (make_light_fx.ps1). Lua cannot reach a Volume's weight, but its strength falls with the
--           distance of its trigger ball from the camera, 1 - (d / 60)^2, so each ball is held that far above the camera.
-- mk_* are empty renderers that carry a shared material: Renderer.sharedMaterial:SetColor (docs: Material Method). ----
M.FXKEYS = { "shadow", "rim", "ray", "bloom", "spark", "vig", "grade" }
M.FX = { d = {}, n = {} }
for _, k in ipairs(M.FXKEYS) do M.FX.d[k] = 2; M.FX.n[k] = 2 end
local STEP = { [0] = 0, .5, .78, 1 }                               -- how strong off, weak, middle, strong are
local SUN_D, SUN_N = { [0] = 0, .6, .76, .92 }, { [0] = 0, .56, .66, .8 }   -- the sun's part of the light on the ground
local RIM_D, RIM_N = { [0] = { 0, 0, 0 }, { .42, .37, .26 }, { .8, .7, .5 }, { 1.35, 1.18, .85 } }, { [0] = { 0, 0, 0 }, { .24, .34, .52 }, { .46, .64, 1 }, { .8, 1.1, 1.7 } }
local RAY_D, RAY_N = { [0] = 0, .13, .22, .34 }, { [0] = 0, .1, .17, .27 }
local VOLR = 60   -- (make_light_fx.ps1 blendDistance)
M.fxk = {}        -- how strong each effect is now, 0 to 1 (rays, sparks and the fire's shadows read it)
M.nightNow = 0
local fxv, mks, clone, vols = {}, {}, nil, {}
local function comp(name, kind)
    local e = find(name); if not e then return nil end
    local ok, found, c = pcall(function() return e:GetComponentByType(typeof(kind)) end)
    return ok and found and c or nil
end
local function paint(id, prop, r, g, b, a)
    local m = mks[id]
    if m == nil then local r0 = comp("mk_" .. id, sg.Renderer); m = r0 and r0.sharedMaterial or false; mks[id] = m; if not m then log("no material mk_" .. id) end end
    if m then local ok, why = pcall(function() m:SetColor(prop, sg.Color.New(r, g, b, a or 1)) end); if not ok and not M.paintErr then M.paintErr = true; log("SetColor " .. id .. ": " .. tostring(why)) end end
end
-- the strengths for the hour K (0 day, 1 night), the colours that go with them; returns the sun's part (nil: shadows off)
local function lightFx(K)
    local D, N = M.FX.d, M.FX.n
    local function mix(p, q) return p + (q - p) * K end
    for _, k in ipairs(M.FXKEYS) do M.fxk[k] = mix(STEP[D[k]], STEP[N[k]]) end
    M.fxNight = N.shadow > 0 and STEP[N.shadow] * K or 0
    fxv.vol_bloom_0 = 1
    fxv.vol_bloom_d, fxv.vol_bloom_n = STEP[D.bloom] * (1 - K), STEP[N.bloom] * K
    fxv.vol_vig_d, fxv.vol_vig_n = STEP[D.vig] * (1 - K), STEP[N.vig] * K
    fxv.vol_grade_d, fxv.vol_grade_n = STEP[D.grade] * (1 - K), STEP[N.grade] * K
    local a, b = RIM_D[D.rim], RIM_N[N.rim]
    paint("rim", "_RimColor", mix(a[1], b[1]), mix(a[2], b[2]), mix(a[3], b[3]))
    local p, q = RAY_D[D.ray], RAY_N[N.ray]
    paint("ray", "_EmissionColor", mix(p, .52 * q), mix(.87 * p, .69 * q), mix(.59 * p, q))
    paint("spark", "_EmissionColor", mix(1.5, 1.35), mix(1.3, 1.7), mix(.85, .7))
    paint("long", "_BaseColor", 1, 1, 1, .62 * M.fxNight)
    local f = mix(SUN_D[D.shadow], SUN_N[N.shadow])
    return f > .53 and f or nil
end
-- each Volume's ball above the camera, as far off as its strength asks for
local function placeVolumes()
    local c = rig.position
    for id, k in pairs(fxv) do
        local v = vols[id]; if v == nil then v = find(id) or false; vols[id] = v; if not v then log("no " .. id) end end
        if v then v.position = sg.Vector3.New(c.x, c.y + (k > .004 and VOLR * math.sqrt(1 - math.min(1, k)) or VOLR + 8), c.z) end
    end
end
function M.SetFx(when, key, n) M.FX[when][key] = n; M.Relight() end
function M.Night(k)
    if not M.on or (math.abs(k - nightAt) < .004 and M.fogD == camD) then return end
    nightAt = k; M.fogD = camD
    local K = k * k * (3 - 2 * k); local tod = 2 * K; local i = math.min(1, math.floor(tod)); local a, b, f = TIMES[i + 1], TIMES[i + 2], tod - i
    local function mix(p, q) return p + (q - p) * f end
    local function col(p, q, m) return sg.Color.New(mix(p[1], q[1]) * m, mix(p[2], q[2]) * m, mix(p[3], q[3]) * m, 1) end
    M.lamp = mix(a.lamp, b.lamp); M.nightNow = K
    local okF, part = pcall(lightFx, K)
    if not okF then if not M.fxErr then M.fxErr = true; log("light effects: " .. tostring(part)) end; part = nil end
    if sun then
        -- the light travels from where the sun stands to the focus; prototype Z runs toward the camera, ours away
        -- (with shadows the sun stands lower by day, so they reach out from under things)
        local px, py, pz = mix(a.pos[1], b.pos[1]), mix(a.pos[2], b.pos[2]), -mix(a.pos[3], b.pos[3])
        local flat = math.sqrt(px * px + pz * pz); local s0 = py / math.sqrt(py * py + flat * flat)
        if part and clone then py = math.min(py, 23) end
        local s1 = py / math.sqrt(py * py + flat * flat)
        M.sunX, M.sunZ = px / flat, pz / flat   -- (toward the sun on the ground, world axes: FMClient A.lightItems)
        pcall(function() sunE.eulerAngles = sg.Vector3.New(math.deg(atan2(py, flat)), math.deg(atan2(-px, -pz)), 0) end)
        local I = mix(a.sunI, b.sunI) * M.sunK
        if part and clone then
            local t, c1, c2, m1, m2 = {}, {}, {}, 0, 0
            for j = 1, 3 do
                t[j] = mix(a.sun[j], b.sun[j]) * I * s0 + clone.c[j] * clone.i * .955   -- what falls on the ground now (.955: the still light stands at 72.8 degrees)
                local f1 = math.min(.97, part * (j == 1 and 1.05 or (j == 2 and 1 or .9)))   -- (the sun a little warmer, what is left in the shade a little bluer)
                c1[j] = t[j] * f1 / s1; c2[j] = t[j] * (1 - f1) / .955
                m1, m2 = math.max(m1, c1[j]), math.max(m2, c2[j])
            end
            pcall(function()
                sun.color = sg.Color.New(c1[1] / m1, c1[2] / m1, c1[3] / m1, 1); sun.intensity = m1
                clone.l.color = sg.Color.New(c2[1] / m2, c2[2] / m2, c2[3] / m2, 1); clone.l.intensity = m2
            end)
        else
            pcall(function() sun.color = col(a.sun, b.sun, 1); sun.intensity = I end)
            if clone then pcall(function() clone.l.color = sg.Color.New(clone.c[1], clone.c[2], clone.c[3], 1); clone.l.intensity = clone.i end) end
        end
    end
    if env then
        pcall(function()
            env.ambientLight = col(a.sky, b.sky, mix(a.skyI, b.skyI) * M.skyK)
            env.fog = true; env.fogColor = col(a.far, b.far, 1)
            env.fogStartDistance = camD + 14 * U; env.fogEndDistance = camD + 62 * U
        end)
    end
end

-- the light again with the current strengths (M.sunK, M.skyK)
function M.Relight() local k = nightAt; nightAt = -1; M.Night(k < 0 and 0 or k) end
local function setup()
    local world = this.serviceApi.world
    local root = world:Find("HF3D_World", typeof(sg.WorldObject))
    if not root then error("no HF3D_World") end
    O = root.position
    pcall(function() local s = root.localScale.x; if s and s > .01 then U = s end end)
    local cams = this.serviceApi.cameraService
    rig = cams:FindCameraController("HF3D_Cam")
    M.gameCam = cams:GetGameCamera() or cams:GetMainCamera()
    if not rig or not M.gameCam then error("no " .. (rig and "game camera" or "HF3D_Cam")) end
    -- world -> screen: the GameCamera's own method when it has one, its Camera component otherwise
    local okDirect = pcall(function() return M.gameCam:WorldToScreenPoint(O) end)
    if okDirect then M.cam = M.gameCam
    else
        local okC, found, comp = pcall(function() return M.gameCam:GetComponentByType(typeof(sg.Camera)) end)
        if okC and found and comp then M.cam = comp end
    end
    if not M.cam then log("no WorldToScreenPoint on the camera"); return false end
    pcall(function() fov = M.gameCam.fieldOfView or fov end)
    rig.priority = 1000
    -- the sun, the sky's light and the fog
    -- The mouse wheel: no input API hands it to Lua (the PlayerCameraController hears it only while it is the camera on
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
    sunE = find("Light")
    if sunE then local okL, found, comp = pcall(function() return sunE:GetComponentByType(typeof(sg.Light)) end); if okL and found and comp then sun = comp end end
    pcall(function() env = this.serviceApi.environmentService.renderSetting end)
    M.lit = sun ~= nil and env ~= nil
    -- the still light of the Scene, its own colour and strength kept (it gives part of itself to the sun while shadows are on)
    pcall(function() local l = comp("Light(Clone)", sg.Light); if l then local c = l.color; clone = { l = l, c = { c.r, c.g, c.b }, i = l.intensity } end end)
    M.on = true
    log("lights still=" .. tostring(clone ~= nil) .. " rim=" .. tostring(find("mk_rim") ~= nil) .. " volumes=" .. tostring(find("vol_grade_n") ~= nil))
    log("ready origin=" .. tostring(O) .. " size=" .. U .. " fov=" .. tostring(fov) .. " direct=" .. tostring(okDirect) .. " sun=" .. tostring(sun ~= nil) .. " env=" .. tostring(env ~= nil))
    return true
end

local tries = 0
---@param deltaTime number
function this.OnUpdate(deltaTime)
    if not M.on then
        tries = tries + deltaTime
        if tries > .5 then
            tries = 0
            local ok, why = pcall(setup)
            if not ok and M.err ~= why then M.err = why; log("setup error " .. tostring(why)) end
        end
        return
    end
    -- The one-screen camp (32 x 23.5) fills the view at zoom 1: the distance follows the camera's real field of view.
    pcall(function() local f2 = M.gameCam.fieldOfView; if f2 and f2 > 5 and f2 < 150 then fov = f2 end end)
    local half = MAPD * math.sin(math.rad(ELEV)) / 2
    local d = half / math.tan(math.rad(fov) / 2) / M.zoom * U
    camD = d
    M.clock = (M.clock or 0) + deltaTime
    if wheel.moved ~= 0 then
        -- a finger dragging over the screen moves the Scroll View too: only what moved while no pointer was pressed, moved
        -- or let go just now (M.touchAt, set by the game on every such event) is the wheel. Not a count of fingers
        -- down: one missed release would switch the wheel off for good.
        local steps = wheel.moved / NOTCH; wheel.moved = 0
        if M.clock - (M.touchAt or -9) > .25 and not M.noWheel then
            if steps > 4 then steps = 4 elseif steps < -4 then steps = -4 end
            M.ZoomBy(math.exp(steps * M.wheelK * M.wheelDir))
            if not M.wheelSeen then M.wheelSeen = true; log("wheel steps " .. tostring(steps)) end
        end
    end
    if M.yawTo then
        M.yaw = M.yaw + (M.yawTo - M.yaw) * (1 - math.exp(-10 * deltaTime))
        if math.abs(M.yawTo - M.yaw) < .05 then M.yaw = (M.yawTo + 180) % 360 - 180; M.yawTo = nil end
    end
    local e, yw = math.rad(M.elev), math.rad(M.yaw)
    -- what of the ground is in sight, in the land's units, for the game to leave out what stands outside: vb / va = how
    -- far behind and ahead of the focus (along the view), vk, vc = half the width at a point: vc + vk * (how far ahead)
    local dU, hf = d / U, math.rad(fov) / 2
    local hgt, bk, wide = dU * math.sin(e), dU * math.cos(e), math.tan(hf) * 2.1
    M.vb = bk - hgt / math.tan(e + hf)
    M.va = math.min(hgt / math.tan(math.max(e - hf, math.rad(7))) - bk, 44 / M.zoom)
    M.bk = bk   -- (how far behind the focus the camera stands, on the ground)
    if (M.fh or 0) > .05 and M.elev < 44 then M.va = math.max(M.va, 36) end   -- (a scene's low shot looks over the ground to the far trees)
    M.vk, M.vc = wide * math.cos(e), wide * dU
    local f = M.World(M.fx, M.fy, M.fh or 0)   -- (fh: the height looked at, above the ground in a talk's low shots, FMClient A.sceneCam)
    local back = d * math.cos(e)
    rig.position = sg.Vector3.New(f.x - math.sin(yw) * back, f.y + d * math.sin(e), f.z - math.cos(yw) * back)
    rig.eulerAngles = sg.Vector3.New(M.elev, M.yaw, 0)
    if nightAt < 0 then M.Night(0) end
    placeVolumes()
    M.Water(deltaTime)
end

function this.OnStart()
    rawset(_G, "HF3D_VIEW", M)
    log("start")
end

function this.OnDestroy()
    if rawget(_G, "HF3D_VIEW") == M then rawset(_G, "HF3D_VIEW", nil) end
    if wheel.event and wheel.fn then pcall(function() wheel.event:RemoveListener(wheel.fn) end) end
end
