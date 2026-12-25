-- the real FMClient, FMServer and FMRules over a pretend engine with a virtual clock
local json = require("cjson")
local W, H = 1280, 720
local function mock() local m; m = setmetatable({}, { __index = function(t, k) local v = mock(); rawset(t, k, v); return v end, __call = function() return mock() end,
  __add=function() return 0 end,__sub=function() return 0 end,__mul=function() return 0 end,__div=function() return 0 end,__unm=function() return 0 end }) return m end
local noop = function() end
function newWorld(f, opt)
  opt = opt or {}
  local w = { t = 0, q = {}, logs = {}, clients = {}, delay = opt.delay or 0, store = opt.store or { data = {}, queue = {} } }
  local env0 = { typeof = function(x) return x end, sg = setmetatable({ Type = { string = "string" }, WorldObject = "WO", ButtonState = { Press = "P", Release = "R", Drag = "D" } }, { __index = function(t, k) local v = mock(); rawset(t, k, v); return v end }) }
  local ex = setmetatable({}, { __index = function(t, k) if k == "asset" then return setmetatable({}, { __index = function() return function() return nil end end }) end; if k == "bool" then return function(v) return v end end; return function() return nil end end })
  local function loadS(name, extra) local T = {}; local env = setmetatable({ __CREATOR__ = { new = function() return T end }, __EX_VARIABLE__ = ex, __SERVER_CALL__ = noop, __OWNER_CALL__ = noop, __CLIENT_CALL__ = noop, __MULTICAST_CALL__ = noop, typeof = env0.typeof, sg = env0.sg }, { __index = _G })
    env._G = setmetatable({ HF3D_VIEW = w.view }, { __index = _G }); assert(load(HF_RUNTIME_SOURCES[name] .. (extra or ""), name, "t", env))(); return T end
  w.view = opt.r3 and setmetatable({ on = true, fxk = { shadow = .7, rim = .7, ray = .7, bloom = .7, spark = .7, vig = .7, grade = .7 }, fxNight = .7, nightNow = 1, sunX = -.7, sunZ = -.7, FXKEYS = { "shadow", "rim", "ray", "bloom", "spark", "vig", "grade" }, FX = { d = { shadow = 2, rim = 2, ray = 2, bloom = 2, spark = 2, vig = 2, grade = 2 }, n = { shadow = 2, rim = 2, ray = 2, bloom = 2, spark = 2, vig = 2, grade = 2 } }, SetFx = function(a, k, n) w.view.FX[a][k] = n end, fx = .5, fy = .5, zoom = 1, yaw = 0, elev = 46, clock = 0, lamp = 0, bk = 7, touchAt = 0, turnT = 0, World = function(x, y, h) return { x = x * W, y = y * H - (h or 0) * 10 } end, Screen = function(p) return p end, Ground = function(x, y) return x / W, y / H end,
    Look = function(x, y) end, Turned = function() return false end, Sync = noop }, { __index = function() return noop end }) or nil
  -- server
  local T = loadS("FMServer"); w.server = T; T.Client = {}
  local function log(who, s) w.logs[#w.logs + 1] = string.format("%.1f %s %s", w.t, who, tostring(s)) end
  local function later(fn) w.store.queue[#w.store.queue + 1] = fn end
  local ds = {}
  function ds:GetAsync(k, cb) later(function() if w.store.data[k] == nil then cb(110703, "none") else cb(1, "ok", w.store.data[k]) end end) end
  function ds:SetAsync(k, v, cb) later(function() w.store.data[k] = v; cb(1, "ok", v) end) end
  T.Rules = { GetLua = function() return f.FMRules end }
  local function push(fn) w.q[#w.q + 1] = { at = w.t + w.delay, fn = fn } end
  T.scriptObject = { Log = function(_, s) log("S", s) end, CallOwner = function(_, _, id, fn, a, b) push(function() local c = w.clients[id]; if c and not c.dead then c.T[fn](a, b) end end) end }
  local nosvc = setmetatable({}, { __index = function() return nil end })
  T.serviceApi = { dataStoreService = { GetDataStore = function() return ds end }, world = { Find = function() return nil end }, platformService = { isEditor = true }, dataTableService = { GetSheet = function() return false, nil end },
    inGameProductsService = { RegisterPurchasedCallback = noop, GetPurchaseHistory = noop }, leaderboardService = { SetData = noop }, playerService = { OnPlayerLeave = { AddListener = noop, RemoveListener = noop } } }
  T.OnStart()
  function w.join(id)
    local c = { id = id, player = { id = id, userId = id * 1000 }, texts = {} }; local X = loadS("FMClient", "\nfunction this.__X() return A, V, P, G, cat, function() return S, C, now end, CH, NET end\n")
    c.T = X; X.Server = {}; X.Root = { rectTransform = { rect = { width = W, height = H }, ScreenToLocalPoint = function(_, s) return { x = s.x - W / 2, y = H / 2 - s.y } end }, GetChild = function() return nil end, SetActive = noop, GetComponentByType = function() return false end }
    X.scriptObject = { Log = function(_, s) log("C" .. id, s) end, CallServer = function(_, _, fn, ...) local a = { ... }; push(function() if c.dead then return end; T.callerPlayer = c.player; T[fn](table.unpack(a)) end) end }
    X.serviceApi = setmetatable({ uiService = { FindAll = function() return {} end, Instantiate = noop }, world = { Find = function(_, n) if n == "FM_Mark" or n == opt.marker then return mock() end end }, playerService = { localPlayer = { userId = id * 1000 } }, platformService = { isEditor = true }, dataTableService = { GetSheet = function() return false end } }, { __index = function(t, k) local v = mock(); rawset(t, k, v); return v end })
    X.OnStart(); c.A, c.V, c.P, c.G, c.cat, c.S, c.CH, c.NET = X.__X()
    for _, k in ipairs({ "put", "shape", "spr", "line", "dash", "finish", "sprTop", "rrs", "full", "icon", "dish", "arrow", "stars", "ring", "ringE" }) do c.G[k] = noop end; c.view3d = c.A.view3d; c.A.view3d = noop
    local gb, gt, gg = c.G.button, c.G.text, c.G.begin
    c.G.button = function(x, y, ww, h, label, ...) gb(x, y, ww, h, label, ...); c.V.buttons[#c.V.buttons].label = label end
    c.G.text = function(t, ...) c.texts[#c.texts + 1] = tostring(t); return 0 end
    c.G.begin = function() c.texts = {}; gg() end
    w.clients[id] = c
    function c.buttons() local l, out = c.V.sheet and 1 or 0, {}; for _, b in ipairs(c.V.buttons) do if b.layer == l and b.on and b.fn then out[#out + 1] = b end end; return out end
    function c.tap(x, y) X.OnPointer("Touch", "P", { x = x, y = y }, 0); X.OnPointer("Touch", "R", { x = x, y = y }, 0) end
    function c.press(label, nth) local n = 0; for _, b in ipairs(c.V.buttons) do if b.label and tostring(b.label):find(label, 1, true) and b.on then n = n + 1; if n == (nth or 1) then c.tap(b.x + b.w / 2, b.y + b.h / 2); return true end end end; return false end
    function c.sees(text) for _, t in ipairs(c.texts) do if t:find(text, 1, true) then return t end end end
    function c.toast() local t = c.V.toast; return t and t.t end
    return c
  end
  function w.step(sec) local n = math.max(1, math.floor(sec / .05 + .5)); for _ = 1, n do w.t = w.t + .05
      local due = w.q; w.q = {}; for _, m in ipairs(due) do if m.at <= w.t then m.fn() else w.q[#w.q + 1] = m end end
      local k = 0; while #w.store.queue > 0 and k < 200 do k = k + 1; table.remove(w.store.queue, 1)() end
      T.OnUpdate(.05); for _, c in pairs(w.clients) do if not c.dead then c.T.OnUpdate(.05); if c.V and c.V.sc and c.V.sc.which == "guide" and not KEEPSCENE then c.A.endScene(true) end end end end end
  function w.until_(fn, sec) local t = 0; while t < sec do if fn() then return true end; w.step(.1); t = t + .1 end; return fn() and true or false end
  function w.errors() local e = {}; for _, l in ipairs(w.logs) do if l:find("_ERROR") then e[#e + 1] = l end end; return e end
  -- the panel that is open is finished with this mark, step by step
  function w.play(c, q) return w.until_(function() local p = c.V.panel; if not p then return true end; if p.phase == "play" then p.marks = { { q = q, who = "me" } }; p.hits = 3; c.P.endStep(p) elseif p.phase == "intro" and not c.A.netHold() then p.phase = "play" elseif p.phase == "result" and w.t - (c.adv or 0) > .5 then c.adv = w.t; if c.V.panel then c.P.advance() end end end, 40) end
  return w
end
