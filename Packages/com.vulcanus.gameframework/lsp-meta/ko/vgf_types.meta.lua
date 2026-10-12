---@meta
-- Auto Generated VGF Lua File (Global Types)

---@class MetaTables @MetaTables
---@field serviceApi sg.ServiceApi @
---@field scriptObject sg.ScriptObject @
---@field [string] any @
MetaTables = class()

function MetaTables.OnEnable() end

function MetaTables.OnDisable() end

function MetaTables.OnStart() end

function MetaTables.OnDestroy() end

---@param deltaTime number @
function MetaTables.OnUpdate(deltaTime) end

function MetaTables.OnLateUpdate() end

function MetaTables.OnFixedUpdate() end

function MetaTables.OnTriggerEnter() end

function MetaTables.OnTriggerExit() end

function MetaTables.OnCollisionEnter() end

function MetaTables.OnCollisionExit() end

function MetaTables.OnClick() end

---@param key string @
---@param listener function @
function MetaTables:Watch(key,listener) end

---@param key string @
function MetaTables:Unwatch(key) end

---@class __CREATOR__ @__CREATOR__
__CREATOR__ = class()

---@return MetaTables @
function __CREATOR__.new() end

---@class __EX_VARIABLE__ @__EX_VARIABLE__
---@field component _VCOMPONENT_ @
---@field asset _VASSET_ @
__EX_VARIABLE__ = class()

---@return integer @
function __EX_VARIABLE__.int() end

---@param default integer @
---@return integer @
function __EX_VARIABLE__.int(default) end

---@return integer @
function __EX_VARIABLE__.long() end

---@param default integer @
---@return integer @
function __EX_VARIABLE__.long(default) end

---@return number @
function __EX_VARIABLE__.float() end

---@param default number @
---@return number @
function __EX_VARIABLE__.float(default) end

---@return number @
function __EX_VARIABLE__.double() end

---@param default number @
---@return number @
function __EX_VARIABLE__.double(default) end

---@return boolean @
function __EX_VARIABLE__.bool() end

---@param default boolean @
---@return boolean @
function __EX_VARIABLE__.bool(default) end

---@return string @
function __EX_VARIABLE__.string() end

---@param default string @
---@return string @
function __EX_VARIABLE__.string(default) end

---@return sg.Vector2 @
function __EX_VARIABLE__.vector2() end

---@param x number @
---@param y number @
---@return sg.Vector2 @
function __EX_VARIABLE__.vector2(x,y) end

---@return sg.Vector3 @
function __EX_VARIABLE__.vector3() end

---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function __EX_VARIABLE__.vector3(x,y,z) end

---@return sg.Vector4 @
function __EX_VARIABLE__.vector4() end

---@param x number @
---@param y number @
---@param z number @
---@param w number @
---@return sg.Vector4 @
function __EX_VARIABLE__.vector4(x,y,z,w) end

---@return sg.Color @
function __EX_VARIABLE__.color() end

---@param hex string @
---@return sg.Color @
function __EX_VARIABLE__.color(hex) end

---@param spec any @
---@return any[] @
function __EX_VARIABLE__.list(spec) end

---@return sg.Color @
function __EX_VARIABLE__.hdrColor() end

---@param hex string @
---@return sg.Color @
function __EX_VARIABLE__.hdrColor(hex) end

---@return sg.Gradient @
function __EX_VARIABLE__.gradient() end

---@return sg.Gradient @
function __EX_VARIABLE__.hdrGradient() end

---@return sg.Entity @
function __EX_VARIABLE__.entity() end

---@return sg.GameEntity @
function __EX_VARIABLE__.gameEntity() end

---@return sg.WorldEntity @
function __EX_VARIABLE__.worldEntity() end

---@return sg.UI.UIEntity @
function __EX_VARIABLE__.uiEntity() end

---@return sg.ScriptObject @
function __EX_VARIABLE__.script() end

---@return sg.ClientScriptObject @
function __EX_VARIABLE__.clientScript() end

---@return sg.ServerScriptObject @
function __EX_VARIABLE__.serverScript() end

---@return sg.PlayerCameraController @
function __EX_VARIABLE__.playerCameraController() end

---@return sg.FreeCameraController @
function __EX_VARIABLE__.freeCameraController() end

---@return sg.GameCamera @
function __EX_VARIABLE__.gameCamera() end

---@return sg.SecondaryCamera @
function __EX_VARIABLE__.secondaryCamera() end

---@return sg.Buff @
function __EX_VARIABLE__.buff() end

---@return sg.CameraController @
function __EX_VARIABLE__.cameraController() end

---@return sg.Character @
function __EX_VARIABLE__.character() end

---@return sg.Assembly @
function __EX_VARIABLE__.assembly() end

---@return sg.Piece @
function __EX_VARIABLE__.piece() end

---@return sg.MeshPiece @
function __EX_VARIABLE__.meshPiece() end

---@return sg.FigurePart @
function __EX_VARIABLE__.figurePart() end

---@return sg.PenguinFigure @
function __EX_VARIABLE__.penguinFigure() end

---@return sg.HumanoidFigure @
function __EX_VARIABLE__.humanoidFigure() end

---@return sg.MountPoint @
function __EX_VARIABLE__.mountPoint() end

---@return any @
function __EX_VARIABLE__.globalVolume() end

---@return sg.Inventory @
function __EX_VARIABLE__.inventory() end

---@return sg.Item @
function __EX_VARIABLE__.item() end

---@return sg.PlayerSpawnPoint @
function __EX_VARIABLE__.playerSpawnPoint() end

---@return sg.Player @
function __EX_VARIABLE__.player() end

---@return sg.RenderSetting @
function __EX_VARIABLE__.renderSetting() end

---@return sg.UI.UIObject @
function __EX_VARIABLE__.uiGameObject() end

---@return sg.UI.Joystick @
function __EX_VARIABLE__.joyStick() end

---@return sg.WorldObject @
function __EX_VARIABLE__.worldGameObject() end

---@return sg.InteractPrompt @
function __EX_VARIABLE__.interactPrompt() end

---@return sg.UI.TargetTracker @
function __EX_VARIABLE__.targetTracker() end

---@class _VCOMPONENT_ @_VCOMPONENT_
_VCOMPONENT_ = class()

---@return sg.UI.Button @
function _VCOMPONENT_.button() end

---@return sg.UI.Image @
function _VCOMPONENT_.image() end

---@return sg.Canvas @
function _VCOMPONENT_.canvas() end

---@return sg.UI.Slider @
function _VCOMPONENT_.slider() end

---@return sg.TextMeshProUGUI @
function _VCOMPONENT_.text() end

---@return sg.Animation @
function _VCOMPONENT_.animation() end

---@return sg.Animator @
function _VCOMPONENT_.animator() end

---@return sg.Transform @
function _VCOMPONENT_.transform() end

---@return sg.Renderer @
function _VCOMPONENT_.renderer() end

---@return sg.Collider @
function _VCOMPONENT_.collider() end

---@return sg.BoxCollider @
function _VCOMPONENT_.boxCollider() end

---@return sg.Rigidbody @
function _VCOMPONENT_.rigidbody() end

---@return sg.ParticleSystem @
function _VCOMPONENT_.particleSystem() end

---@return sg.AudioSource @
function _VCOMPONENT_.audioSource() end

---@class _VASSET_ @_VASSET_
_VASSET_ = class()

---@return sg.AudioClip @
function _VASSET_.audioClip() end

---@return sg.AnimationClip @
function _VASSET_.animationClip() end

---@return sg.Sprite @
function _VASSET_.sprite() end

---@return sg.Texture @
function _VASSET_.texture() end

---@return sg.Texture2D @
function _VASSET_.texture2D() end

---@return sg.Material @
function _VASSET_.material() end

---@generic T
---@param genericType T @
---@return T @
function typeof(genericType) end

---@class sg.TypeToken @sg.TypeToken
---@field id string @
sg.TypeToken = class()

---@class sg.Type @Event와 RPC 선언에서 인수 종류를 지정하는 읽기 전용 토큰 모음입니다. 각 값은 일반 데이터나 값을 만드는 함수가 아닙니다. 예를 들어 sg.Type.vector3 는 벡터 타입을 뜻하고, 실제 벡터 값은 Vector3.New 로 만듭니다.
---@field int sg.TypeToken @정수 타입 토큰입니다. token.id는 int입니다.
---@field long sg.TypeToken @큰 정수 타입 토큰입니다. token.id는 long입니다.
---@field float sg.TypeToken @단정도 수 타입 토큰입니다. token.id는 float입니다.
---@field double sg.TypeToken @배정도 수 타입 토큰입니다. token.id는 double입니다.
---@field bool sg.TypeToken @참/거짓 타입 토큰입니다. token.id는 bool입니다.
---@field string sg.TypeToken @문자열 타입 토큰입니다. token.id는 string입니다.
---@field vector2 sg.TypeToken @2차원 벡터 타입 토큰입니다. token.id는 vector2입니다.
---@field vector3 sg.TypeToken @3차원 벡터 타입 토큰입니다. token.id는 vector3입니다.
---@field vector4 sg.TypeToken @4차원 벡터 타입 토큰입니다. token.id는 vector4입니다.
---@field color sg.TypeToken @색 타입 토큰입니다. token.id는 color입니다.
---@field gradient sg.TypeToken @색상 그라디언트 타입 토큰입니다. token.id는 Gradient입니다.
---@field hdrGradient sg.TypeToken @HDR 그라디언트 타입 토큰입니다. token.id는 HDRGradient입니다.
---@field entity sg.TypeToken @기본 Entity 타입 토큰입니다. token.id는 Entity입니다.
---@field gameEntity sg.TypeToken @공간 GameEntity 타입 토큰입니다. token.id는 GameEntity입니다.
---@field worldEntity sg.TypeToken @월드 Entity 타입 토큰입니다. token.id는 WorldEntity입니다.
---@field uiEntity sg.TypeToken @UI Entity 타입 토큰입니다. token.id는 UIEntity입니다.
---@field player sg.TypeToken @Player 타입 토큰입니다. token.id는 Player입니다.
---@field item sg.TypeToken @Item 타입 토큰입니다. token.id는 Item입니다.
---@field script sg.TypeToken @ScriptObject 타입 토큰입니다. token.id는 ScriptObject입니다.
---@field clientScript sg.TypeToken @ClientScript 타입 토큰입니다. token.id는 ClientScript입니다.
---@field serverScript sg.TypeToken @ServerScript 타입 토큰입니다. token.id는 ServerScript입니다.
sg.Type = class()

---@class sg.Event @sg.Event
sg.Event = class()

---@param ... sg.TypeToken @
---@return sg.RuntimeEvent @
function sg.Event.new(...) end

---@class sg.RuntimeEvent @sg.RuntimeEvent
sg.RuntimeEvent = class()

---@param listener function @
function sg.RuntimeEvent:AddListener(listener) end

---@param listener function @
function sg.RuntimeEvent:RemoveListener(listener) end

---@param ... any @
function sg.RuntimeEvent:Call(...) end

---@class sg.AnimatorStateInfo @애니메이션 상태 조회 API가 전달하는 상태 스냅샷입니다. 읽어서 비교하는 용도로 사용하며, 성분을 바꾸어 상태 전환이나 재생을 제어하지 않습니다.
---@field fullPathHash integer @상태 전체 경로의 hash입니다.
---@field length number @상태 길이입니다.
---@field loop boolean @반복 상태이면 true입니다.
---@field normalizedTime number @정규화된 재생 시간입니다.
---@field shortNameHash integer @상태 짧은 이름의 hash입니다.
---@field speed number @상태 속도입니다.
---@field speedMultiplier number @상태 속도 배율입니다.
---@field tagHash integer @상태 tag의 hash입니다.
sg.AnimatorStateInfo = class()

---@return sg.AnimatorStateInfo @
function sg.AnimatorStateInfo.New() end

---@param tagName string @
---@return boolean @
function sg.AnimatorStateInfo:IsTag(tagName) end

---@param name string @
---@return boolean @
function sg.AnimatorStateInfo:IsName(name) end

---@class sg.ContactPoint @물리 접촉 관련 API가 전달하는 접촉 지점 정보입니다.
---@field point sg.Vector3 @접촉 지점입니다.
---@field normal sg.Vector3 @접촉 면의 법선입니다.
---@field separation number @두 표면 사이의 분리 값입니다.
sg.ContactPoint = class()

---@class sg.Touch @터치 입력 API가 전달하는 한 터치의 상태입니다.
---@field fingerId integer @터치를 구분하는 식별자입니다.
---@field position sg.Vector2 @현재 위치입니다.
---@field rawPosition sg.Vector2 @원본 위치입니다.
---@field deltaPosition sg.Vector2 @이전 상태에서 바뀐 위치입니다.
---@field deltaTime number @이전 상태 이후의 시간입니다.
---@field tapCount integer @탭 횟수입니다.
sg.Touch = class()

---@class sg.LayerMask @레이어 선택을 표현하는 비트 값을 저장합니다. 실제 물리 조회 필터는 PhysicsService.MakeLayerMask 와 사용하는 조회 API의 매개변수 계약을 확인합니다. 정적 생성은 New를 사용합니다.
---@field value integer @저장된 레이어 비트 값입니다. New에서 생략하면 0입니다.
sg.LayerMask = class()

---@class sg.Rect @UI 사각형이나 카메라 영역처럼 사각형 값을 받거나 돌려주는 API에서 사용합니다. Rect는 Scene 객체나 RectTransform 컴포넌트가 아니라 x/y/width/height를 저장한 값입니다. 값을 수정해도 이를 반환한 원본 컴포넌트가 자동으로 바뀌지는 않습니다.
---@field x number @사각형 시작 위치의 x 성분입니다.
---@field y number @사각형 시작 위치의 y 성분입니다.
---@field width number @사각형의 너비입니다.
---@field height number @사각형의 높이입니다.
---@field position sg.Vector2 @x/y를 함께 읽거나 바꿉니다.
---@field center sg.Vector2 @(x+width/2,y+height/2)입니다. 대입하면 크기를 유지한 채 x/y를 바꿉니다.
---@field size sg.Vector2 @width/height를 함께 읽거나 바꿉니다.
sg.Rect = class()

-- x, y, width, height로 새 Rect 값을 만듭니다. 네 인자를 각각 생략할 수 있으며 기본값은 0입니다.
---@param x number @생략하면 0입니다.
---@param y number @생략하면 0입니다.
---@param width number @생략하면 0입니다.
---@param height number @생략하면 0입니다.
---@return sg.Rect @Rect 을 반환합니다.
function sg.Rect.New(x,y,width,height) end

-- 현재 x, y, width, height를 이 순서로 반환합니다.
---@return number, number, number, number @number 값 네 개를 x, y, width, height 순서로 반환합니다.
function sg.Rect:Get() end

---@class Mathf @Mathf
---@field PI number @
---@field Deg2Rad number @
---@field Rad2Deg number @
---@field Infinity number @
---@field NegativeInfinity number @
---@field Epsilon number @
Mathf = class()

---@param x number @
---@return number @
function Mathf.Abs(x) end

---@param x number @
---@return number @
function Mathf.Acos(x) end

---@param x number @
---@return number @
function Mathf.Asin(x) end

---@param x number @
---@param y number @
---@return number @
function Mathf.Atan(x,y) end

---@param x number @
---@param y number @
---@return number @
function Mathf.Atan2(x,y) end

---@param x number @
---@return integer @
function Mathf.Ceil(x) end

---@param x number @
---@return number @
function Mathf.Cos(x) end

---@param x number @
---@return number @
function Mathf.Sin(x) end

---@param x number @
---@return number @
function Mathf.Exp(x) end

---@param x number @
---@return integer @
function Mathf.Floor(x) end

---@param x number @
---@param ... number @
---@return number @
function Mathf.Max(x,...) end

---@param x number @
---@param ... number @
---@return number @
function Mathf.Min(x,...) end

---@param x number @
---@param y number @
---@return number @
function Mathf.Pow(x,y) end

---@param x number @
---@return number @
function Mathf.Sqrt(x) end

---@param x number @
---@return number @
function Mathf.Tan(x) end

---@param x number @
---@return number @
function Mathf.Deg(x) end

---@param x number @
---@return number @
function Mathf.Rad(x) end

---@param m integer @
---@param n integer @
---@return integer @
function Mathf.Random(m,n) end

---@param a number @
---@param b number @
---@return boolean @
function Mathf.Approximately(a,b) end

---@param value number @
---@param min number @
---@param max number @
---@return number @
function Mathf.Clamp(value,min,max) end

---@param value number @
---@return number @
function Mathf.Clamp01(value) end

---@param current number @
---@param target number @
---@return number @
function Mathf.DeltaAngle(current,target) end

---@param value number @
---@param absmax number @
---@param gamma number @
---@return number @
function Mathf.Gamma(value,absmax,gamma) end

---@param from number @
---@param to number @
---@param value number @
---@return number @
function Mathf.InverseLerp(from,to,value) end

---@param from number @
---@param to number @
---@param t number @
---@return number @
function Mathf.Lerp(from,to,t) end

---@param a number @
---@param b number @
---@param t number @
---@return number @
function Mathf.LerpAngle(a,b,t) end

---@param a number @
---@param b number @
---@param t number @
---@return number @
function Mathf.LerpUnclamped(a,b,t) end

---@param current number @
---@param target number @
---@param maxDelta number @
---@return number @
function Mathf.MoveTowards(current,target,maxDelta) end

---@param current number @
---@param target number @
---@param maxDelta number @
---@return number @
function Mathf.MoveTowardsAngle(current,target,maxDelta) end

---@param t number @
---@param length number @
---@return number @
function Mathf.PingPong(t,length) end

---@param num number @
---@return integer @
function Mathf.Round(num) end

---@param num number @
---@return integer @
function Mathf.Sign(num) end

---@param from number @
---@param to number @
---@param t number @
---@return number @
function Mathf.SmoothStep(from,to,t) end

---@param dir sg.Vector3 @
---@return number @
function Mathf.HorizontalAngle(dir) end

---@param number number @
---@return boolean @
function Mathf.IsNan(number) end

---@class sg.Ray @시작점과 방향으로 공간의 선을 표현합니다.
---@field origin sg.Vector3 @Ray 시작점 Vector3입니다.
---@field direction sg.Vector3 @Ray 진행 방향 Vector3입니다.
sg.Ray = class()

-- 방향과 시작점으로 새 Ray를 만듭니다.
---@param direction sg.Vector3 @진행 방향입니다. 생성할 때 정규화한 새 벡터를 저장합니다.
---@param origin sg.Vector3 @시작점입니다. 전달한 벡터 참조를 저장합니다.
---@return sg.Ray @새 Ray 입니다. 방향 길이가 1e-5 이하이면 direction은 영벡터가 됩니다. origin은 복제하지 않습니다.
function sg.Ray.New(direction,origin) end

-- Ray 위에서 지정한 매개변수만큼 진행한 점을 구합니다.
---@return sg.Vector3 @계산한 새 Vector3 입니다. Ray 자체의 origin이나 direction은 변경하지 않습니다.
function sg.Ray:GetPoint() end

-- Ray의 시작점과 방향 성분을 순서대로 읽습니다.
---@return number, number, number, number, number, number @origin.x, origin.y, origin.z, direction.x, direction.y, direction.z 순서의 number 여섯 개입니다.
function sg.Ray:Get() end

---@class sg.RaycastHit @물리 질의가 맞춘 지점·법선·거리와 관련 객체를 읽습니다.
---@field collider sg.Collider @맞은 collider입니다. 없으면 nil입니다.
---@field distance number @질의 시작점에서 맞은 지점까지의 거리입니다.
---@field normal sg.Vector3 @맞은 면의 법선입니다.
---@field point sg.Vector3 @맞은 지점입니다.
---@field rigidbody sg.Rigidbody @연결된 rigidbody입니다. 없으면 nil입니다.
---@field transform sg.Transform @맞은 객체의 transform입니다. 없으면 nil입니다.
sg.RaycastHit = class()

---@param collider sg.Collider @
---@param distance number @
---@param normal sg.Vector3 @
---@param point sg.Vector3 @
---@param rigidbody sg.Rigidbody @
---@param transform sg.Transform @
---@return sg.RaycastHit @
function sg.RaycastHit.New(collider,distance,normal,point,rigidbody,transform) end

---@param collider sg.Collider @
---@param distance number @
---@param normal sg.Vector3 @
---@param point sg.Vector3 @
---@param rigidbody sg.Rigidbody @
---@param transform sg.Transform @
function sg.RaycastHit:Init(collider,distance,normal,point,rigidbody,transform) end

---@return sg.Collider, number, sg.Vector3, sg.Vector3, sg.Rigidbody, sg.Transform @
function sg.RaycastHit:Get() end

---@class Plane @Plane
---@field normal sg.Vector3 @
---@field distance number @
Plane = class()

---@param normal sg.Vector3 @
---@param distance number @
---@return Plane @
function Plane.New(normal,distance) end

---@return sg.Vector3, number @
function Plane:Get() end

---@param ray sg.Ray @
---@return boolean, number @
function Plane:Raycast(ray) end

---@param inNormal sg.Vector3 @
---@param inPoint sg.Vector3 @
function Plane:SetNormalAndPosition(inNormal,inPoint) end

---@param a sg.Vector3 @
---@param b sg.Vector3 @
---@param v sg.Vector3 @
function Plane:Set3Points(a,b,v) end

---@param inPt sg.Vector3 @
---@return sg.Vector3 @
function Plane:GetDistanceToPoint(inPt) end

---@param inPt sg.Vector3 @
---@return boolean @
function Plane:GetSide(inPt) end

---@param inPt0 sg.Vector3 @
---@param inPt1 sg.Vector3 @
---@return boolean @
function Plane:SameSize(inPt0,inPt1) end

---@class sg.Bounds @중심과 크기로 축 정렬 범위를 표현합니다. 좌표계와 단위는 Bounds를 제공하거나 사용하는 API가 정합니다.
---@field center sg.Vector3 @범위의 중심입니다.
---@field extents sg.Vector3 @중심에서 각 면까지의 반쪽 크기입니다.
---@field size sg.Vector3 @각 축의 전체 크기입니다.
---@field min sg.Vector3 @각 축의 최소 경계입니다.
---@field max sg.Vector3 @각 축의 최대 경계입니다.
sg.Bounds = class()

-- 중심과 전체 크기로 새 Bounds를 만듭니다.
---@param center sg.Vector3 @center Vector3 값입니다.
---@param size sg.Vector3 @size Vector3 값입니다.
---@return sg.Bounds @
function sg.Bounds.New(center,size) end

-- center와 size를 순서대로 반환합니다.
---@return sg.Vector3, sg.Vector3 @
function sg.Bounds:Get() end

-- 전체 크기를 반환합니다.
---@return sg.Vector3 @
function sg.Bounds:GetSize() end

-- 전체 크기를 바꿉니다.
---@param value sg.Vector3 @value Vector3 값입니다.
function sg.Bounds:SetSize(value) end

-- 최소 경계를 반환합니다.
---@return sg.Vector3 @
function sg.Bounds:GetMin() end

-- 최소 경계를 바꾸고 최대 경계는 유지합니다.
---@param value sg.Vector3 @value Vector3 값입니다.
function sg.Bounds:SetMin(value) end

-- 최대 경계를 반환합니다.
---@return sg.Vector3 @
function sg.Bounds:GetMax() end

-- 최대 경계를 바꾸고 최소 경계는 유지합니다.
---@param value sg.Vector3 @value Vector3 값입니다.
function sg.Bounds:SetMax(value) end

-- 두 경계로 범위를 다시 정합니다.
---@param min sg.Vector3 @min Vector3 값입니다.
---@param max sg.Vector3 @max Vector3 값입니다.
function sg.Bounds:SetMinMax(min,max) end

-- 점이 범위에 들어오도록 Bounds를 넓힙니다.
---@param point sg.Vector3 @point Vector3 값입니다.
function sg.Bounds:Encapsulate(point) end

-- 모든 방향으로 Bounds를 넓힙니다.
---@param amount number @각 축에 더할 전체 크기입니다.
function sg.Bounds:Expand(amount) end

-- 모든 방향으로 Bounds를 넓힙니다.
---@param amount sg.Vector3 @각 축에 더할 전체 크기입니다.
function sg.Bounds:Expand(amount) end

-- 두 축 정렬 Bounds가 겹치는지 확인합니다.
---@param bounds sg.Bounds @bounds Bounds 값입니다.
---@return boolean @겹치면 true입니다.
function sg.Bounds:Intersects(bounds) end

-- 점이 경계를 포함한 Bounds 안에 있는지 확인합니다.
---@param p sg.Vector3 @p Vector3 값입니다.
---@return boolean @p가 범위 안이면 true입니다.
function sg.Bounds:Contains(p) end

-- Ray와 Bounds의 교차 여부와 거리를 확인합니다.
---@param ray sg.Ray @검사할 Ray입니다.
---@return boolean, number @
function sg.Bounds:IntersectRay(ray) end

-- Bounds에서 point와 가장 가까운 점을 계산합니다.
---@param point sg.Vector3 @point Vector3 값입니다.
---@return sg.Vector3, number @
function sg.Bounds:ClosestPoint(point) end

---@class sg.Color @텍스트·재질 등 색을 받는 API에 전달합니다. RGB 성분과 알파를 저장하는 값이며, 어떤 화면 요소를 그릴지는 이 값을 받는 컴포넌트가 정합니다. 기본 생성은 (0,0,0,1)입니다.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field r number @빨강 성분입니다.
---@field g number @초록 성분입니다.
---@field b number @파랑 성분입니다.
---@field a number @알파 성분입니다. New에서 생략하면1입니다.
---@field red sg.Color @
---@field green sg.Color @
---@field blue sg.Color @
---@field white sg.Color @
---@field black sg.Color @
---@field yellow sg.Color @
---@field cyan sg.Color @
---@field magenta sg.Color @
---@field gray sg.Color @
---@field clear sg.Color @
sg.Color = class()

-- r, g, b, a 성분으로 새 Color 값을 만듭니다.
---@param r number @생략하면 0입니다.
---@param g number @생략하면 0입니다.
---@param b number @생략하면 0입니다.
---@param a number @생략하면 1입니다.
---@return sg.Color @Color 을 반환합니다.
function sg.Color.New(r,g,b,a) end

-- 현재 Color 값을 변경합니다. RGB 세 성분은 모두 전달해야 하며, a만 생략할 수 있습니다.
---@param r number @현재 값의 r 성분입니다.
---@param g number @현재 값의 g 성분입니다.
---@param b number @현재 값의 b 성분입니다.
---@param a number @생략하면 1입니다.
function sg.Color:Set(r,g,b,a) end

-- 현재 r, g, b, a 성분을 이 순서로 반환합니다.
---@return number, number, number, number @number 값 네 개를 r, g, b, a 순서로 반환합니다.
function sg.Color:Get() end

-- 네 성분이 모두 같은지 비교합니다.
---@param other sg.Color @비교할 Color 값입니다.
---@return boolean @boolean 을 반환합니다.
function sg.Color:Equals(other) end

-- 두 Color를 보간합니다. t는 Clamp01 처리되므로 0보다 작으면 0, 1보다 크면 1로 제한됩니다.
---@param a sg.Color @시작 Color입니다.
---@param b sg.Color @끝 Color입니다.
---@param t number @보간 비율입니다. 0 ~ 1로 Clamp01 처리됩니다.
---@return sg.Color @Color 을 반환합니다.
function sg.Color.Lerp(a,b,t) end

-- 두 Color를 보간합니다. t를 제한하지 않으므로 0 ~ 1 밖의 값을 그대로 계산합니다.
---@param a sg.Color @시작 Color입니다.
---@param b sg.Color @끝 Color입니다.
---@param t number @보간 비율입니다. 제한하지 않습니다.
---@return sg.Color @Color 을 반환합니다.
function sg.Color.LerpUnclamped(a,b,t) end

-- HSV 성분으로 새 색을 만듭니다. H와 S는 0 1 범위로 사용합니다. hdr를 생략하면 true이며 RGB가 1보다 커도 유지됩니다. false이면 일반 변환 결과의 RGB를 0 1로 제한합니다. 기존 계산과 같이 S=0인 회색은 V를 그대로 사용하고, V=0은 검정으로 반환합니다.
---@param H number @색상환 위치입니다.
---@param S number @채도입니다.
---@param V number @명도입니다.
---@param hdr boolean @생략하면 true입니다. false이면 일반 변환 결과의 RGB를 0 ~ 1로 제한합니다. S=0 또는 V=0 분기는 설명을 확인합니다.
---@return sg.Color @Color 을 반환합니다.
function sg.Color.HSVToRGB(H,S,V,hdr) end

-- r, g, b에 0.299, 0.587, 0.114를 곱해 grayscale 값을 계산합니다. a 성분은 사용하지 않습니다.
---@param a sg.Color @명도를 계산할 Color입니다.
---@return sg.Color @number 을 반환합니다.
function sg.Color.GrayScale(a) end

---@class sg.Vector2 @UI의 앵커·위치·크기와 화면 좌표를 전달할 때 사용합니다. Vector2 자체에는 픽셀이나 정규화 좌표 같은 단위가 붙어 있지 않으며 받는 API가 좌표 의미를 정합니다.
---@field [1] number @
---@field [2] number @
---@field x number @첫 번째 성분입니다.
---@field y number @두 번째 성분입니다.
---@field up sg.Vector2 @
---@field right sg.Vector2 @
---@field zero sg.Vector2 @
---@field one sg.Vector2 @
---@field magnitude number @벡터의 길이입니다.
---@field sqrMagnitude number @벡터 길이의 제곱입니다.
---@field normalized sg.Vector2 @정규화한 새 벡터입니다. 원본은 바꾸지 않습니다.
sg.Vector2 = class()

-- x와 y 성분으로 새 Vector2를 만듭니다. 생략한 성분은 0으로 설정됩니다.
---@param x number @x 성분입니다. 생략하면 0입니다.
---@param y number @y 성분입니다. 생략하면 0입니다.
---@return sg.Vector2 @
function sg.Vector2.New(x,y) end

-- 현재 Vector2의 x·y 성분을 바꿉니다. 생략한 성분은 0으로 설정됩니다.
---@param x number @새 x 성분입니다. 생략하면 0입니다.
---@param y number @새 y 성분입니다. 생략하면 0입니다.
function sg.Vector2:Set(x,y) end

-- 현재 Vector2의 x·y 성분을 순서대로 반환합니다.
---@return number, number @
function sg.Vector2:Get() end

-- 현재 성분을 가진 새 Vector2를 반환합니다.
---@return sg.Vector2 @
function sg.Vector2:Clone() end

-- 현재 Vector2의 길이를 제곱한 값을 반환합니다.
---@return number @x²+y² 값입니다.
function sg.Vector2:SqrMagnitude() end

-- 입력 Vector2와 같은 방향의 길이 1 값을 새로 만듭니다. 입력 길이가 매우 작으면 (0,0)을 반환합니다.
---@param v sg.Vector2 @정규화할 값입니다.
---@return sg.Vector2 @
function sg.Vector2.Normalize(v) end

-- 현재 Vector2를 길이 1이 되도록 바꾸고 자기 자신을 반환합니다. 길이가 매우 작으면 (0,0)으로 바꿉니다.
---@return sg.Vector2 @
function sg.Vector2:SetNormalize() end

-- 두 Vector2의 내적을 계산합니다.
---@param lhs sg.Vector2 @첫 번째 벡터입니다.
---@param rhs sg.Vector2 @두 번째 벡터입니다.
---@return number @두 벡터의 내적입니다.
function sg.Vector2.Dot(lhs,rhs) end

-- 두 Vector2 사이의 각도를 도 단위로 계산합니다. 입력 길이가 매우 작으면 해당 방향을 (0,0)으로 취급합니다.
---@param from sg.Vector2 @시작 방향입니다.
---@param to sg.Vector2 @끝 방향입니다.
---@return number @두 방향 사이의 각도이며 단위는 도(degree)입니다.
function sg.Vector2.Angle(from,to) end

-- Vector2의 길이를 계산합니다.
---@param v sg.Vector2 @길이를 계산할 값입니다.
---@return number @Vector2의 길이입니다.
function sg.Vector2.Magnitude(v) end

-- normal을 기준으로 dir을 반사한 새 Vector2를 계산합니다.
---@param dir sg.Vector2 @반사할 방향입니다.
---@param normal sg.Vector2 @반사면의 법선입니다.
---@return sg.Vector2 @
function sg.Vector2.Reflect(dir,normal) end

-- 두 Vector2 사이의 거리를 계산합니다.
---@param a sg.Vector2 @첫 번째 위치입니다.
---@param b sg.Vector2 @두 번째 위치입니다.
---@return number @두 값 사이의 거리입니다.
function sg.Vector2.Distance(a,b) end

-- a에서 b로 선형 보간한 새 Vector2를 반환합니다. t는 0과 1 사이로 제한됩니다.
---@param a sg.Vector2 @시작 값입니다.
---@param b sg.Vector2 @끝 값입니다.
---@param t number @보간 비율입니다. 0 미만은 0, 1 초과는 1로 처리됩니다.
---@return sg.Vector2 @
function sg.Vector2.Lerp(a,b,t) end

-- a에서 b로 선형 보간한 새 Vector2를 반환합니다. t를 제한하지 않습니다.
---@param a sg.Vector2 @시작 값입니다.
---@param b sg.Vector2 @끝 값입니다.
---@param t number @제한 없이 적용할 보간 비율입니다.
function sg.Vector2.LerpUnclamped(a,b,t) end

-- current에서 target 방향으로 최대 maxDistanceDelta만큼 이동한 새 Vector2를 반환합니다.
---@param current sg.Vector2 @현재 값입니다.
---@param target sg.Vector2 @도착할 값입니다.
---@param maxDistanceDelta number @한 번에 이동할 최대 거리입니다.
function sg.Vector2.MoveTowards(current,target,maxDistanceDelta) end

-- v의 길이를 maxLength 이하로 제한한 새 Vector2를 반환합니다.
---@param v sg.Vector2 @길이를 제한할 값입니다.
---@param maxLength number @허용할 최대 길이입니다.
function sg.Vector2.ClampMagnitude(v,maxLength) end

-- current를 target에 부드럽게 접근시키고 속도 상태를 갱신합니다. Velocity는 호출 중 직접 변경됩니다.
---@param current sg.Vector2 @현재 값입니다.
---@param target sg.Vector2 @목표 값입니다.
---@param Velocity sg.Vector2 @속도 상태입니다. 호출 중 성분이 변경됩니다.
---@param smoothTime number @목표에 도달하는 데 걸리는 대략적인 시간입니다. 0.0001보다 작으면 0.0001로 처리됩니다.
---@param maxSpeed number @최대 속도입니다. 생략하면 무한대로 처리됩니다.
---@param deltaTime number @경과 시간입니다. 생략하면 sg.Time.deltaTime을 사용합니다.
---@return sg.Vector2, number @
function sg.Vector2.SmoothDamp(current,target,Velocity,smoothTime,maxSpeed,deltaTime) end

-- 각 성분별로 a와 b 중 큰 값을 선택한 새 Vector2를 반환합니다.
---@param a sg.Vector2 @첫 번째 값입니다.
---@param b sg.Vector2 @두 번째 값입니다.
function sg.Vector2.Max(a,b) end

-- 각 성분별로 a와 b 중 작은 값을 선택한 새 Vector2를 반환합니다.
---@param a sg.Vector2 @첫 번째 값입니다.
---@param b sg.Vector2 @두 번째 값입니다.
function sg.Vector2.Min(a,b) end

-- 두 Vector2의 성분을 곱한 새 Vector2를 반환합니다.
---@param a sg.Vector2 @첫 번째 값입니다.
---@param b sg.Vector2 @두 번째 값입니다.
function sg.Vector2.Scale(a,b) end

-- 현재 Vector2의 각 성분을 d로 나누고 자기 자신을 반환합니다.
---@param d number @두 성분을 나눌 수입니다.
---@return sg.Vector2 @
function sg.Vector2:Div(d) end

-- 현재 Vector2의 각 성분에 d를 곱하고 자기 자신을 반환합니다.
---@param d number @두 성분에 곱할 수입니다.
---@return sg.Vector2 @
function sg.Vector2:Mul(d) end

-- 현재 Vector2에 b의 각 성분을 더하고 자기 자신을 반환합니다.
---@param b sg.Vector2 @더할 값입니다.
---@return sg.Vector2 @
function sg.Vector2:Add(b) end

-- 현재 Vector2에서 b의 각 성분을 빼고 자기 자신을 반환합니다.
---@param b sg.Vector2 @뺄 값입니다.
---@return sg.Vector2 @
function sg.Vector2:Sub(b) end

---@class sg.Vector3 @세 성분으로 위치·방향·크기 값을 표현합니다.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field x number @x 수치 성분입니다.
---@field y number @y 수치 성분입니다.
---@field z number @z 수치 성분입니다.
---@field up sg.Vector3 @
---@field down sg.Vector3 @
---@field right sg.Vector3 @
---@field left sg.Vector3 @
---@field forward sg.Vector3 @
---@field back sg.Vector3 @
---@field zero sg.Vector3 @
---@field one sg.Vector3 @
---@field magnitude number @현재 벡터의 길이입니다.
---@field normalized sg.Vector3 @정규화한 새 벡터입니다. 매우 작은 길이는 영벡터가 됩니다.
---@field sqrMagnitude number @현재 벡터 길이의 제곱입니다.
sg.Vector3 = class()

-- 세 성분으로 새 Vector3 값을 만듭니다.
---@param x number @기본값: 0. x 성분입니다.
---@param y number @기본값: 0. y 성분입니다.
---@param z number @기본값: 0. z 성분입니다.
---@return sg.Vector3 @새 Vector3 입니다. 인자를 생략하거나 nil로 두면 해당 성분은 0입니다. 방향을 자동으로 정규화하지 않습니다.
function sg.Vector3.New(x,y,z) end

-- 현재 벡터의 세 성분을 바꿉니다.
---@param x number @x 성분입니다. 생략하면 0입니다.
---@param y number @y 성분입니다. 생략하면 0입니다.
---@param z number @z 성분입니다. 생략하면 0입니다.
function sg.Vector3:Set(x,y,z) end

-- 세 성분을 x, y, z 순서로 읽습니다.
---@return number, number, number @
function sg.Vector3:Get() end

-- 같은 성분을 가진 별도 벡터를 만듭니다.
---@return sg.Vector3 @
function sg.Vector3:Clone() end

-- 두 점 사이의 직선 거리를 계산합니다.
---@param va sg.Vector3 @첫 번째 벡터입니다.
---@param vb sg.Vector3 @두 번째 벡터입니다.
---@return number @좌표와 같은 단위의 거리입니다. 입력을 바꾸지 않습니다.
function sg.Vector3.Distance(va,vb) end

-- 두 벡터의 내적을 계산합니다.
---@param lhs sg.Vector3 @왼쪽 벡터입니다.
---@param rhs sg.Vector3 @오른쪽 벡터입니다.
---@return number @성분별 곱의 합입니다. 입력 길이를 자동 정규화하지 않습니다.
function sg.Vector3.Dot(lhs,rhs) end

-- 두 벡터를 선형 보간한 새 값을 만듭니다.
---@param from sg.Vector3 @시작 방향 또는 값입니다.
---@param to sg.Vector3 @목표 방향 또는 값입니다.
---@param t number @시작에서 끝으로의 보간 비율입니다.
function sg.Vector3.Lerp(from,to,t) end

-- 벡터의 길이를 계산합니다.
---@return number @세 성분 제곱합의 제곱근입니다.
function sg.Vector3:Magnitude() end

-- 두 벡터의 각 성분에서 큰 값을 선택합니다.
---@param lhs sg.Vector3 @왼쪽 벡터입니다.
---@param rhs sg.Vector3 @오른쪽 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3.Max(lhs,rhs) end

-- 두 벡터의 각 성분에서 작은 값을 선택합니다.
---@param lhs sg.Vector3 @왼쪽 벡터입니다.
---@param rhs sg.Vector3 @오른쪽 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3.Min(lhs,rhs) end

-- 같은 방향의 단위 벡터를 새로 만듭니다.
---@param v sg.Vector3 @계산에 사용할 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3.Normalize(v) end

-- 현재 벡터를 단위 길이로 바꿉니다.
---@return sg.Vector3 @
function sg.Vector3:SetNormalize() end

-- 벡터 길이의 제곱을 계산합니다.
---@return number @제곱근을 계산하지 않은 성분 제곱합입니다. 거리의 제곱과 비교할 때 사용합니다.
function sg.Vector3:SqrMagnitude() end

-- 두 방향 사이의 각도를 도 단위로 계산합니다.
---@param from sg.Vector3 @시작 방향 또는 값입니다.
---@param to sg.Vector3 @목표 방향 또는 값입니다.
---@return number @0 ~ 180도입니다. 내부에서 두 벡터를 정규화하며, 영벡터가 포함되면 현재 계산 결과는 90도입니다.
function sg.Vector3.Angle(from,to) end

-- 현재 벡터의 최대 길이를 제한합니다.
---@param maxLength number @허용할 최대 길이입니다. 0 이상을 전달합니다.
---@return sg.Vector3 @
function sg.Vector3:ClampMagnitude(maxLength) end

-- 입력 벡터들을 순서대로 직교 정규화합니다.
---@param va sg.Vector3 @첫 번째 벡터입니다.
---@param vb sg.Vector3 @두 번째 벡터입니다.
---@param vc sg.Vector3 @함께 직교화할 세 번째 방향입니다. 생략하면 두 방향만 처리합니다.
---@return sg.Vector3, sg.Vector3, sg.Vector3 @
function sg.Vector3:OrthoNormalize(va,vb,vc) end

-- 목표까지의 이동 거리를 제한한 새 벡터를 구합니다.
---@param current sg.Vector3 @현재 값입니다.
---@param target sg.Vector3 @목표 값입니다.
---@param maxDistanceDelta number @한 호출에서 이동할 최대 거리입니다. 0 이상을 전달합니다.
---@return sg.Vector3 @
function sg.Vector3.MoveTowards(current,target,maxDistanceDelta) end

-- 방향을 회전시키면서 길이를 목표에 접근시킵니다.
---@param current sg.Vector3 @현재 방향과 길이입니다.
---@param target sg.Vector3 @목표 방향과 길이입니다.
---@param maxRadiansDelta number @한 호출에서 회전할 최대 각도(라디안)입니다.
---@param maxMagnitudeDelta number @한 호출에서 변경할 최대 길이입니다.
---@return sg.Vector3 @
function sg.Vector3.RotateTowards(current,target,maxRadiansDelta,maxMagnitudeDelta) end

-- 현재 값이 목표로 부드럽게 접근하도록 위치와 속도를 계산합니다.
---@param current sg.Vector3 @현재 값입니다.
---@param target sg.Vector3 @목표 값입니다.
---@param currentVelocity sg.Vector3 @이전 호출에서 돌려받은 속도입니다. 첫 호출에는 영벡터로 시작합니다.
---@param smoothTime number @목표에 접근하는 시간 척도(초)입니다.
---@return sg.Vector3, sg.Vector3 @
function sg.Vector3.SmoothDamp(current,target,currentVelocity,smoothTime) end

-- 각 성분끼리 곱한 새 벡터를 만듭니다.
---@param a sg.Vector3 @첫 번째 벡터입니다.
---@param b sg.Vector3 @두 번째 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3.Scale(a,b) end

-- 두 벡터의 외적을 구합니다.
---@param lhs sg.Vector3 @왼쪽 벡터입니다.
---@param rhs sg.Vector3 @오른쪽 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3.Cross(lhs,rhs) end

-- 두 벡터의 세 성분을 정확히 비교합니다.
---@param other sg.Vector3 @비교할 벡터입니다.
---@return boolean @세 성분이 모두 정확히 같을 때 true입니다. 근사 오차 범위를 적용하지 않습니다.
function sg.Vector3:Equals(other) end

-- 법선에 대해 반사된 방향을 계산합니다.
---@param inDirection sg.Vector3 @들어오는 방향입니다.
---@param inNormal sg.Vector3 @반사 평면의 단위 법선입니다.
---@return sg.Vector3 @
function sg.Vector3.Reflect(inDirection,inNormal) end

-- 벡터를 지정한 방향 위로 투영합니다.
---@param vector sg.Vector3 @투영할 벡터입니다.
---@param onNormal sg.Vector3 @투영할 기준 방향입니다.
---@return sg.Vector3 @
function sg.Vector3.Project(vector,onNormal) end

-- 평면 위에 남는 벡터 성분을 구합니다.
---@param vector sg.Vector3 @투영할 벡터입니다.
---@param planeNormal sg.Vector3 @평면의 법선입니다.
---@return sg.Vector3 @
function sg.Vector3.ProjectOnPlane(vector,planeNormal) end

-- 방향은 구면 보간하고 길이는 선형 보간합니다.
---@param from sg.Vector3 @시작 방향과 길이입니다.
---@param to sg.Vector3 @목표 방향과 길이입니다.
---@param t number @보통 0 ~ 1 범위에서 사용하는 보간 비율입니다. 0 이하면 from, 1 이상이면 to의 복사본을 반환합니다.
---@return sg.Vector3 @
function sg.Vector3.Slerp(from,to,t) end

-- 현재 벡터를 배율 또는 회전으로 변경합니다.
---@param q number @곱할 숫자 또는 적용할 회전입니다.
---@return sg.Vector3 @
function sg.Vector3:Mul(q) end

-- 현재 벡터의 성분을 숫자로 나눕니다.
---@param d number @0이 아닌 나눗수입니다.
---@return sg.Vector3 @
function sg.Vector3:Div(d) end

-- 현재 벡터에 다른 벡터의 성분을 더합니다.
---@param vb sg.Vector3 @두 번째 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3:Add(vb) end

-- 현재 벡터에서 다른 벡터의 성분을 뺍니다.
---@param vb sg.Vector3 @두 번째 벡터입니다.
---@return sg.Vector3 @
function sg.Vector3:Sub(vb) end

-- Quaternion 회전을 현재 벡터에 적용합니다.
---@param quat sg.Quaternion @적용할 회전입니다.
---@return sg.Vector3 @
function sg.Vector3:MulQuat(quat) end

-- 지정 축 주변에서 두 방향의 부호 있는 각도를 구합니다.
---@param from sg.Vector3 @시작 방향 또는 값입니다.
---@param to sg.Vector3 @목표 방향 또는 값입니다.
---@param axis sg.Vector3 @각도의 부호를 정할 기준 축입니다.
---@return number @두 방향을 축에 수직인 평면에 투영한 뒤 각도를 도 단위로 계산합니다. 회전 부호는 축과 외적으로 정합니다. 축과 나란하지 않은 방향을 사용합니다.
function sg.Vector3.AngleAroundAxis(from,to,axis) end

---@class sg.Vector4 @x, y, z, w 네 수치 성분을 함께 전달할 때 사용합니다. 성분의 좌표·색·기타 의미는 이 값을 받는 API가 정합니다.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field x number @첫 번째 성분입니다.
---@field y number @두 번째 성분입니다.
---@field z number @세 번째 성분입니다.
---@field w number @네 번째 성분입니다.
---@field zero sg.Vector4 @네 성분이 모두 0인 값입니다.
---@field one sg.Vector4 @네 성분이 모두 1인 값입니다.
---@field magnitude number @네 성분으로 계산한 길이입니다.
---@field sqrMagnitude number @길이의 제곱입니다.
---@field normalized sg.Vector4 @길이를 기준으로 정규화한 값입니다.
sg.Vector4 = class()

-- 네 성분으로 새 Vector4 값을 만듭니다.
---@param w number @생략하면 0인 w 성분입니다.
---@param x number @생략하면 0인 x 성분입니다.
---@param y number @생략하면 0인 y 성분입니다.
---@param z number @생략하면 0인 z 성분입니다.
---@return sg.Vector4 @
function sg.Vector4.New(w,x,y,z) end

-- 현재 Vector4의 네 성분을 바꿉니다.
---@param w number @생략하면 0인 w 성분입니다.
---@param x number @생략하면 0인 x 성분입니다.
---@param y number @생략하면 0인 y 성분입니다.
---@param z number @생략하면 0인 z 성분입니다.
function sg.Vector4:Set(w,x,y,z) end

-- x, y, z, w를 순서대로 반환합니다.
---@return number, number, number, number @
function sg.Vector4:Get() end

-- 두 값 사이를 보간합니다.
---@param from sg.Vector4 @from Vector4 값입니다.
---@param to sg.Vector4 @to Vector4 값입니다.
---@param t number @t 수치입니다.
---@return sg.Vector4 @
function sg.Vector4.Lerp(from,to,t) end

-- 현재 값에서 목표 값 쪽으로 지정 거리만큼 이동합니다.
---@param current sg.Vector4 @current Vector4 값입니다.
---@param target sg.Vector4 @target Vector4 값입니다.
---@param maxDistanceDelta number @maxDistanceDelta 수치입니다.
---@return sg.Vector4 @
function sg.Vector4.MoveTowards(current,target,maxDistanceDelta) end

-- 두 값의 같은 위치 성분을 곱합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4.Scale(a,b) end

-- 현재 값의 각 성분에 scale의 같은 위치 성분을 곱합니다.
---@param scale sg.Vector4 @scale Vector4 값입니다.
function sg.Vector4:SetScale(scale) end

-- 복사한 값을 정규화합니다.
---@param v sg.Vector4 @v Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4.Normalize(v) end

-- 현재 값을 정규화합니다.
---@return sg.Vector4 @
function sg.Vector4:SetNormalize() end

-- 현재 값의 모든 성분을 수로 나눕니다.
---@param d number @d 수치입니다.
---@return sg.Vector4 @
function sg.Vector4:Div(d) end

-- 현재 값의 모든 성분에 수를 곱합니다.
---@param d number @d 수치입니다.
---@return sg.Vector4 @
function sg.Vector4:Mul(d) end

-- 현재 값에 다른 값의 성분을 더합니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4:Add(b) end

-- 현재 값에서 다른 값의 성분을 뺍니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4:Sub(b) end

-- 두 값의 내적을 계산합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return number @두 값의 내적입니다.
function sg.Vector4.Dot(a,b) end

-- a를 b 방향으로 투영합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4.Project(a,b) end

-- 두 값 사이의 거리를 계산합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@param b sg.Vector4 @b Vector4 값입니다.
---@return number @두 값 사이의 거리입니다.
function sg.Vector4.Distance(a,b) end

-- 값의 길이를 계산합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@return number @a의 길이입니다.
function sg.Vector4.Magnitude(a) end

-- 값의 길이 제곱을 계산합니다.
---@param a sg.Vector4 @a Vector4 값입니다.
---@return number @a의 길이 제곱입니다.
function sg.Vector4.SqrMagnitude(a) end

-- 두 값의 각 성분에서 작은 값을 선택합니다.
---@param lhs sg.Vector4 @lhs Vector4 값입니다.
---@param rhs sg.Vector4 @rhs Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4.Min(lhs,rhs) end

-- 두 값의 각 성분에서 큰 값을 선택합니다.
---@param lhs sg.Vector4 @lhs Vector4 값입니다.
---@param rhs sg.Vector4 @rhs Vector4 값입니다.
---@return sg.Vector4 @
function sg.Vector4.Max(lhs,rhs) end

---@class sg.Quaternion @네 성분으로 회전 값을 표현합니다.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field x number @x 수치 성분입니다.
---@field y number @y 수치 성분입니다.
---@field z number @z 수치 성분입니다.
---@field w number @w 수치 성분입니다.
---@field identity sg.Quaternion @회전 없는 새 Quaternion (0,0,0,1)입니다.
---@field eulerAngles sg.Vector3 @ToEulerAngles로 계산한 도 단위 Euler 각도입니다. 원본 회전을 바꾸지 않습니다.
sg.Quaternion = class()

-- 네 성분으로 새 Quaternion 값을 만듭니다.
---@param x number @기본값: 0. x 성분입니다.
---@param y number @기본값: 0. y 성분입니다.
---@param z number @기본값: 0. z 성분입니다.
---@param w number @기본값: 0. w 성분입니다.
---@return sg.Quaternion @새 Quaternion 입니다. 생략한 성분은 모두 0이므로 무인자 New()는 identity가 아닙니다.
function sg.Quaternion.New(x,y,z,w) end

-- 현재 Quaternion의 네 성분을 바꿉니다. 생략한 성분은 0으로 설정됩니다.
---@param x number @x 성분입니다. 생략하면 0입니다.
---@param y number @y 성분입니다. 생략하면 0입니다.
---@param z number @z 성분입니다. 생략하면 0입니다.
---@param w number @w 성분입니다. 생략하면 0입니다.
function sg.Quaternion:Set(x,y,z,w) end

-- 현재 네 성분을 가진 새 Quaternion을 반환합니다.
---@return sg.Quaternion @
function sg.Quaternion:Clone() end

-- 현재 Quaternion의 x·y·z·w 성분을 순서대로 반환합니다.
---@return number, number, number, number @
function sg.Quaternion:Get() end

-- 두 Quaternion의 네 성분 내적을 계산합니다.
---@param a sg.Quaternion @첫 번째 Quaternion입니다.
---@param b sg.Quaternion @두 번째 Quaternion입니다.
---@return number @네 성분의 내적입니다.
function sg.Quaternion.Dot(a,b) end

-- 두 회전 사이의 각도를 도 단위로 계산합니다.
---@param a sg.Quaternion @첫 번째 회전입니다.
---@param b sg.Quaternion @두 번째 회전입니다.
---@return number @두 회전 사이의 각도이며 단위는 도(degree)입니다.
function sg.Quaternion.Angle(a,b) end

-- 축과 도 단위 각도로 회전을 표현하는 새 Quaternion을 만듭니다.
---@param angle number @회전 각도이며 단위는 도(degree)입니다.
---@param axis sg.Vector3 @회전축입니다.
---@return sg.Quaternion @
function sg.Quaternion.AngleAxis(angle,axis) end

-- 두 Quaternion의 x·y·z·w 성분이 모두 같은지 비교합니다.
---@param a sg.Quaternion @첫 번째 값입니다.
---@param b sg.Quaternion @두 번째 값입니다.
---@return boolean @네 성분이 모두 같으면 true입니다.
function sg.Quaternion.Equals(a,b) end

-- Euler 각도 세 개 또는 Vector3의 성분을 사용해 새 Quaternion을 만듭니다.
---@param x number @x 회전 각도이며 단위는 도입니다. 첫 인자로 Vector3를 전달할 수도 있습니다.
---@param y number @y 회전 각도이며 단위는 도입니다. 첫 인자가 Vector3이면 생략합니다.
---@param z number @z 회전 각도이며 단위는 도입니다. 첫 인자가 Vector3이면 생략합니다.
---@return sg.Quaternion @
function sg.Quaternion.Euler(x,y,z) end

-- Euler 각도 세 개 또는 Vector3의 성분으로 현재 Quaternion을 바꾸고 자기 자신을 반환합니다.
---@param x number @x 회전 각도이며 단위는 도입니다. 첫 인자로 Vector3를 전달할 수도 있습니다.
---@param y number @y 회전 각도이며 단위는 도입니다. 첫 인자가 Vector3이면 생략합니다.
---@param z number @z 회전 각도이며 단위는 도입니다. 첫 인자가 Vector3이면 생략합니다.
---@return sg.Quaternion @
function sg.Quaternion:SetEuler(x,y,z) end

-- 입력 Quaternion을 복사해 정규화한 새 값을 반환합니다.
---@return sg.Quaternion @
function sg.Quaternion.Normalize() end

-- 현재 Quaternion의 길이를 1로 맞춥니다. 길이가 0이면 성분을 바꾸지 않습니다.
function sg.Quaternion:SetNormalize() end

-- from 방향에서 to 방향으로 회전하는 새 Quaternion을 만듭니다.
---@param from sg.Vector3 @시작 방향입니다.
---@param to sg.Vector3 @끝 방향입니다.
---@return sg.Quaternion @
function sg.Quaternion.FromToRotation(from,to) end

-- 현재 Quaternion을 from 방향에서 to 방향으로 회전하는 값으로 바꾸며 반환값은 없습니다.
---@param from sg.Vector3 @시작 방향입니다.
---@param tp sg.Vector3 @
---@return sg.Quaternion @
function sg.Quaternion:SetFromToRotation(from,tp) end

-- 현재 Quaternion의 역회전을 나타내는 새 Quaternion을 반환합니다.
---@return sg.Quaternion @
function sg.Quaternion:Inverse() end

-- 두 Quaternion 사이를 선형 보간한 새 Quaternion을 반환합니다. t는 0과 1 사이로 제한됩니다.
---@param q1 sg.Quaternion @시작 회전입니다.
---@param q2 sg.Quaternion @끝 회전입니다.
---@param t number @보간 비율입니다. 0 미만은 0, 1 초과는 1로 처리됩니다.
---@return sg.Quaternion @
function sg.Quaternion.Lerp(q1,q2,t) end

-- forward 방향을 바라보는 회전 Quaternion을 만듭니다. up을 생략하면 내부 기본 위 방향을 사용합니다.
---@param forward sg.Vector3 @바라볼 방향입니다. 길이가 매우 작으면 오류가 발생합니다.
---@param up sg.Vector3 @위 방향입니다. 생략하면 내부 기본 위 방향을 사용합니다.
---@return sg.Quaternion @
function sg.Quaternion.LookRotation(forward,up) end

-- 현재 Quaternion을 회전 없음인 (0,0,0,1)로 바꿉니다.
function sg.Quaternion:SetIdentity() end

-- 두 Quaternion 사이를 구면 선형 보간한 새 Quaternion을 반환합니다. t는 0과 1 사이로 제한됩니다.
---@param from sg.Quaternion @시작 회전입니다.
---@param to sg.Quaternion @끝 회전입니다.
---@param t number @보간 비율입니다. 0 미만은 0, 1 초과는 1로 처리됩니다.
---@return sg.Quaternion @
function sg.Quaternion.Slerp(from,to,t) end

-- from에서 to 방향으로 최대 maxDegreesDelta만큼 회전한 새 Quaternion을 반환합니다.
---@param from sg.Quaternion @현재 회전입니다.
---@param to sg.Quaternion @목표 회전입니다.
---@param maxDegreesDelta number @한 번에 회전할 최대 각도이며 단위는 도입니다.
---@return sg.Quaternion @
function sg.Quaternion.RotateTowards(from,to,maxDegreesDelta) end

-- 현재 Quaternion을 각도와 회전축으로 분해합니다. 정규화된 회전 Quaternion을 전달합니다. 각도는 0 ~ 360도이며 회전이 0도 또는 360도에 가까우면 기준 축 (1,0,0)을 반환합니다.
---@return number, sg.Vector3 @
function sg.Quaternion.ToAngleAxis() end

-- 현재 Quaternion을 Euler 각도 Vector3로 변환합니다.
---@return sg.Vector3 @
function sg.Quaternion:ToEulerAngles() end

-- 현재 Quaternion이 기준 forward 방향을 회전시킨 결과를 반환합니다.
---@return sg.Vector3 @
function sg.Quaternion:Forward() end

-- 현재 Quaternion으로 point를 회전시킨 결과를 반환합니다.
---@param point sg.Vector3 @회전할 점 또는 방향입니다.
---@return sg.Vector3 @
function sg.Quaternion:MulVec3(point) end

