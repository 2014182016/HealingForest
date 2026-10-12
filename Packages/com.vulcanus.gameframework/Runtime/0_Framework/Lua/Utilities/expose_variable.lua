-- 필드 선언/체이닝 DSL
local M, C = {}, {}
local function node(t) t.__is_exposed = true; return setmetatable(t, { __index = C }) end


local function normalize_sig(list)
  local out = {}
  for i, v in ipairs(list or {}) do
    if type(v) == "string" then
      -- "int damage" 또는 "int" 형태 허용
      local t, name = v:match("^%s*(%S+)%s*(.*)$")
      name = (name ~= "" and name) or ("arg"..i)
      out[#out+1] = { type=t, name=name }
    elseif type(v) == "table" and v.__is_exposed then
      local t = v._type
      local n = ("arg"..i)
      out[#out+1] = { type=t, name=n }
    elseif type(v) == "table" then
      -- {type="int", name="damage"} 또는 {"int","damage"} 형태
      local t = v.type or v[1]
      local n = v.name or v[2] or ("arg"..i)
      out[#out+1] = { type=t, name=n }
    end
  end
  return out
end

-- 원소 타입 정규화
local function elem_schema(elem)
  if type(elem) == "string" then
    return { _type = elem }                     -- ex.list("float"), "string", "vector3" 등
  elseif type(elem) == "table" and elem.__is_exposed then
    -- ex.list(ex.vector3()), ex.list(ex.float():range(0,1)) 처럼 노드 자체를 원소 타입으로
    return {
      _type       = elem._type,
      _default    = elem._default,               -- 원소 디폴트(있으면)
      _group      = elem._group,
      _tooltip    = elem._tooltip,
      _unity      = elem._unity,
      _signature  = elem._signature,
      _returns    = elem._returns,
      _private    = elem._private,
      _to_lua     = elem._to_lua,
    }
  elseif type(elem) == "table" then
    -- ex.list{ type="float", range={0,1} } 같은 수동 명세도 허용
    return elem
  elseif type(elem) == "userdata" and elem.FullName then
    -- typeof(T) 형태일 경우
    return { _type = elem.Name }
  else
    return { _type = "any" }
  end
end

function M.int(d)          return node{ _type="int",     _default=d } end
function M.long(d)         return node{ _type="long",    _default=d } end
function M.float(d)        return node{ _type="float",   _default=d } end
function M.double(d)       return node{ _type="double",  _default=d } end
function M.bool(d)         return node{ _type="bool",    _default=d } end
function M.string(d)       return node{ _type="string",  _default=d } end
function M.vector2(x,y)    return node{ _type="vector2", _default={x or 0, y or 0} } end
function M.vector3(x,y,z)  return node{ _type="vector3", _default={x or 0, y or 0, z or 0} } end
function M.vector4(x,y,z,w)  return node{ _type="vector4", _default={x or 0, y or 0, z or 0, w or 0} } end
function M.color(hex)      return node{ _type="color",   _default=hex } end
function M.list(spec)      return node{ _type="list",    _elem = elem_schema(spec), _default = nil } end
function M.hdrColor(hex)   return node{ _type="HDRColor",   _default=hex } end
function M.gradient()      return node{ _type="Gradient",   _default=nil } end
function M.hdrGradient()   return node{ _type="HDRGradient",   _default=nil } end

-- Entity, GameEntity, and specialized object builders are exposed directly.
-- Creator Lua must not depend on a vobject category or compatibility adapter.
function M.entity()             return node{ _type="Entity", _default=nil } end
function M.gameEntity()         return node{ _type="GameEntity", _default=nil } end
function M.worldEntity()        return node{ _type="WorldEntity", _default=nil } end
function M.uiEntity()           return node{ _type="UIEntity", _default=nil } end
function M.script()             return node{ _type="ScriptObject", _default=nil } end
function M.clientScript()       return node{ _type="ClientScript", _default=nil } end
function M.serverScript()       return node{ _type="ServerScript", _default=nil } end
function M.playerCameraController()   return node{ _type="PlayerCameraController", _default=nil } end
function M.freeCameraController()   return node{ _type="FreeCameraController", _default=nil } end
function M.gameCamera()         return node{ _type="GameCamera", _default=nil } end
function M.secondaryCamera()    return node{ _type="SecondaryCamera", _default=nil } end
function M.buff()               return node{ _type="Buff", _default=nil } end
function M.cameraController()   return node{ _type="CameraController", _default=nil } end
function M.character()          return node{ _type="Character", _default=nil } end
function M.assembly()           return node{ _type="Assembly", _default=nil } end
function M.piece()              return node{ _type="Piece", _default=nil } end
function M.meshPiece()          return node{ _type="MeshPiece", _default=nil } end
function M.figurePart()         return node{ _type="FigurePart", _default=nil } end
function M.penguinFigure()      return node{ _type="PenguinFigure", _default=nil } end
function M.humanoidFigure()     return node{ _type="HumanoidFigure", _default=nil } end
function M.genericFigure()      return node{ _type="GenericFigure", _default=nil } end
function M.mountPoint()         return node{ _type="MountPoint", _default=nil } end
function M.globalVolume()       return node{ _type="GlobalVolume", _default=nil } end
function M.inventory()          return node{ _type="Inventory", _default=nil } end
function M.item()               return node{ _type="Item", _default=nil } end
function M.playerSpawnPoint()   return node{ _type="PlayerSpawnPoint", _default=nil } end
function M.player()             return node{ _type="Player", _default=nil } end
function M.renderSetting()      return node{ _type="RenderSetting", _default=nil } end
function M.uiGameObject()       return node{ _type="UIGameObject", _default=nil } end
function M.joyStick()           return node{ _type="JoyStick", _default=nil } end
function M.worldGameObject()    return node{ _type="WorldGameObject", _default=nil } end
function M.interactPrompt()     return node{ _type="InteractPrompt", _default=nil } end
function M.targetTracker()      return node{ _type="TargetTracker", _default=nil } end

local function unity_button()     return node{ _type="Button",  _default=nil } end
local function unity_image()     return node{ _type="Image",  _default=nil } end
local function unity_canvas()     return node{ _type="Canvas",  _default=nil } end
local function unity_slider()     return node{ _type="Slider",  _default=nil } end
local function unity_text()     return node{ _type="TextMeshProUGUI",  _default=nil } end

local function unity_animation()     return node{ _type="Animation",  _default=nil } end
local function unity_animator()     return node{ _type="Animator",  _default=nil } end
local function unity_transform()     return node{ _type="Transform",  _default=nil } end
local function unity_renderer()     return node{ _type="Renderer",  _default=nil } end
local function unity_collider()     return node{ _type="Collider",  _default=nil } end
local function unity_boxcollider()  return node{ _type="BoxCollider", _default=nil } end
local function unity_rigidbody()     return node{ _type="Rigidbody",  _default=nil } end
local function unity_particlesystem()     return node{ _type="ParticleSystem",  _default=nil } end
local function unity_audiosource()     return node{ _type="AudioSource",  _default=nil } end

M.component = {
  button = unity_button,
  image = unity_image,
  canvas = unity_canvas,
  slider = unity_slider,
  text = unity_text,
  animation = unity_animation,
  animator = unity_animator,
  transform = unity_transform,
  renderer = unity_renderer,
  collider = unity_collider,
  boxCollider = unity_boxcollider,
  rigidbody = unity_rigidbody,
  particleSystem = unity_particlesystem,
  audioSource = unity_audiosource
}

local function audioClip()    return  node{ _type="AudioClip",  _default=nil } end
local function animationClip()    return  node{ _type="AnimationClip",  _default=nil } end
local function sprite()    return  node{ _type="Sprite",  _default=nil } end
local function texture()    return  node{ _type="Texture",  _default=nil } end
local function texture2D()    return  node{ _type="Texture2D",  _default=nil } end
local function material()    return  node{ _type="Material",  _default=nil } end

M.asset = {
  audioClip = audioClip,
  animationClip = animationClip,
  sprite = sprite,
  texture = texture,
  texture2D = texture2D,
  material = material
}

-- list 생성기
-- ex.list("float")
-- ex.list{ "float" }         -- sugar
-- ex.list(ex.vector3())      -- 노드 기반
--[[
function M.list(spec)
  local e = (type(spec)=="table" and not spec.__is_exposed and spec[1] and type(spec[1])=="string")
            and elem_schema(spec[1]) or elem_schema(spec)
  return node{ _type="list", _elem=e, _default={} }
end
]]--


function C.group(self,g)       self._group=g; return self end
function C.tooltip(self,t)     self._tooltip=t; return self end
function C.private(self)       self._private = true; return self end
function C.default(self, ...)
  if self._type == "list" then
    local n = select('#', ...)
    if n == 1 and type((...)) == "table" then
      self._default = (...)
    else
      local arr = {}
      for i = 1, n do arr[i] = select(i, ...) end
      self._default = arr
    end
  else
    self._default = select(1, ...)
  end
  return self
end
function C.lua(self)          self._to_lua = true; return self end

--[[
function C.setDefault(self, v)
  if self._type == "list" then
    assert(type(v) == "table", "list.default expects a table (array-like)")
    self._default = v          -- 여기선 '형태'만 보관
    self._default_is_list = true
  else
    self._default = v          -- 스칼라/객체 등은 그대로
  end
  return self
end
]]--

-- 반환형 정의 체이닝: :returns("bool") 또는 :returns{"bool"} 또는 :returns({"bool handled"})
-- 현재는 미지원, 차후 논의하고 반영
--[[
function C.returns(self, ...)
  if select('#', ...) == 1 and type((...)) == "table" then
    self.returns = normalize_sig((...))
  else
    self.returns = normalize_sig({ ... })
  end
  return self
end
]]--

return M
