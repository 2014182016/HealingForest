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

---@class sg.Type @A read-only collection of tokens that declare argument types for Events and RPCs. Each token is neither ordinary data nor a function that creates a value. For example, sg.Type.vector3 denotes the vector type; create an actual vector value with Vector3.New .
---@field int sg.TypeToken @Integer type token; token.id is int .
---@field long sg.TypeToken @Large integer type token; token.id is long .
---@field float sg.TypeToken @Single-precision number type token; token.id is float .
---@field double sg.TypeToken @Double-precision number type token; token.id is double .
---@field bool sg.TypeToken @Boolean type token; token.id is bool .
---@field string sg.TypeToken @String type token; token.id is string .
---@field vector2 sg.TypeToken @Two-dimensional vector type token; token.id is vector2 .
---@field vector3 sg.TypeToken @Three-dimensional vector type token; token.id is vector3 .
---@field vector4 sg.TypeToken @Four-dimensional vector type token; token.id is vector4 .
---@field color sg.TypeToken @Color type token; token.id is color .
---@field gradient sg.TypeToken @Gradient type token; token.id is Gradient .
---@field hdrGradient sg.TypeToken @HDR gradient type token; token.id is HDRGradient .
---@field entity sg.TypeToken @Base Entity type token; token.id is Entity .
---@field gameEntity sg.TypeToken @Spatial GameEntity type token; token.id is GameEntity .
---@field worldEntity sg.TypeToken @World Entity type token; token.id is WorldEntity .
---@field uiEntity sg.TypeToken @UI Entity type token; token.id is UIEntity .
---@field player sg.TypeToken @Player type token; token.id is Player .
---@field item sg.TypeToken @Item type token; token.id is Item .
---@field script sg.TypeToken @ScriptObject type token; token.id is ScriptObject .
---@field clientScript sg.TypeToken @ClientScript type token; token.id is ClientScript .
---@field serverScript sg.TypeToken @ServerScript type token; token.id is ServerScript .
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

---@class sg.AnimatorStateInfo @State snapshot delivered by animation state query APIs. Read and compare it; changing its fields does not control transitions or playback.
---@field fullPathHash integer @Hash of the full state path.
---@field length number @State length.
---@field loop boolean @True when the state loops.
---@field normalizedTime number @Normalized playback time.
---@field shortNameHash integer @Hash of the state's short name.
---@field speed number @State speed.
---@field speedMultiplier number @State speed multiplier.
---@field tagHash integer @Hash of the state tag.
sg.AnimatorStateInfo = class()

---@return sg.AnimatorStateInfo @
function sg.AnimatorStateInfo.New() end

---@param tagName string @
---@return boolean @
function sg.AnimatorStateInfo:IsTag(tagName) end

---@param name string @
---@return boolean @
function sg.AnimatorStateInfo:IsName(name) end

---@class sg.ContactPoint @Contact point information delivered by physics contact APIs.
---@field point sg.Vector3 @Contact point.
---@field normal sg.Vector3 @Normal of the contact surface.
---@field separation number @Separation between the two surfaces.
sg.ContactPoint = class()

---@class sg.Touch @State of one touch delivered by touch input APIs.
---@field fingerId integer @Identifier distinguishing the touch.
---@field position sg.Vector2 @Current position.
---@field rawPosition sg.Vector2 @Original position.
---@field deltaPosition sg.Vector2 @Change in position from the previous state.
---@field deltaTime number @Time since the previous state.
---@field tapCount integer @Number of taps.
sg.Touch = class()

---@class sg.LayerMask @Stores a bit value representing a layer selection. For an actual physics query filter, check PhysicsService.MakeLayerMask and the parameter contract of the query API you use. Use New for static construction.
---@field value integer @The stored layer bit value. Defaults to 0 when omitted from New.
sg.LayerMask = class()

---@class sg.Rect @Use Rect with APIs that accept or return a rectangular value, such as a UI rectangle or camera area. Rect stores x, y, width, and height; it is not a Scene object or a RectTransform Component. Changing the value does not automatically change the original Component that returned it.
---@field x number @The x component of the rectangle's starting position.
---@field y number @The y component of the rectangle's starting position.
---@field width number @The rectangle's width.
---@field height number @The rectangle's height.
---@field position sg.Vector2 @Read or change x and y together.
---@field center sg.Vector2 @(x+width/2, y+height/2). Assigning it changes x and y while preserving the size.
---@field size sg.Vector2 @Read or change width and height together.
sg.Rect = class()

-- Creates a new Rect value from x, y, width, and height. Each argument can be omitted and defaults to 0.
---@param x number @Defaults to 0 when omitted.
---@param y number @Defaults to 0 when omitted.
---@param width number @Defaults to 0 when omitted.
---@param height number @Defaults to 0 when omitted.
---@return sg.Rect @Returns a Rect .
function sg.Rect.New(x,y,width,height) end

-- Returns the current x, y, width, and height in that order.
---@return number, number, number, number @Returns four number values in the order x, y, width, height.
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

---@class sg.Ray @Represents a line in space with an origin and direction.
---@field origin sg.Vector3 @Starting point of the Ray.
---@field direction sg.Vector3 @Direction of the Ray.
sg.Ray = class()

-- Creates a Ray from a direction and origin.
---@param direction sg.Vector3 @Direction of travel. A new normalized vector is stored at creation.
---@param origin sg.Vector3 @Starting point. The supplied vector reference is stored.
---@return sg.Ray @A new Ray . A direction with length at or below 1e-5 becomes the zero vector. The origin is not cloned.
function sg.Ray.New(direction,origin) end

-- Calculates a point at a specified parameter along the Ray.
---@return sg.Vector3 @A newly calculated Vector3 . It does not change the Ray's origin or direction.
function sg.Ray:GetPoint() end

-- Reads the Ray's origin and direction components in order.
---@return number, number, number, number, number, number @Six numbers in this order: origin.x, origin.y, origin.z, direction.x, direction.y, direction.z.
function sg.Ray:Get() end

---@class sg.RaycastHit @Read the point, normal, distance, and related objects hit by a physics query.
---@field collider sg.Collider @Hit Collider, or nil if absent.
---@field distance number @Distance from the query origin to the hit point.
---@field normal sg.Vector3 @Normal of the hit surface.
---@field point sg.Vector3 @Hit point.
---@field rigidbody sg.Rigidbody @Connected Rigidbody, or nil if absent.
---@field transform sg.Transform @Transform of the hit object, or nil if absent.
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

---@class sg.Bounds @Represents an axis-aligned Bounds by its center and size. The API that provides or uses the Bounds determines its coordinate system and units.
---@field center sg.Vector3 @The center of the Bounds.
---@field extents sg.Vector3 @The half-size from the center to each face.
---@field size sg.Vector3 @The full size along each axis.
---@field min sg.Vector3 @The minimum boundary along each axis.
---@field max sg.Vector3 @The maximum boundary along each axis.
sg.Bounds = class()

-- Creates a new Bounds from a center and full size.
---@param center sg.Vector3 @A Vector3 value for center.
---@param size sg.Vector3 @A Vector3 value for size.
---@return sg.Bounds @
function sg.Bounds.New(center,size) end

-- Returns center and size in that order.
---@return sg.Vector3, sg.Vector3 @
function sg.Bounds:Get() end

-- Returns the full size.
---@return sg.Vector3 @
function sg.Bounds:GetSize() end

-- Changes the full size.
---@param value sg.Vector3 @A Vector3 value for value.
function sg.Bounds:SetSize(value) end

-- Returns the minimum boundary.
---@return sg.Vector3 @
function sg.Bounds:GetMin() end

-- Changes the minimum boundary while keeping the maximum boundary.
---@param value sg.Vector3 @A Vector3 value for value.
function sg.Bounds:SetMin(value) end

-- Returns the maximum boundary.
---@return sg.Vector3 @
function sg.Bounds:GetMax() end

-- Changes the maximum boundary while keeping the minimum boundary.
---@param value sg.Vector3 @A Vector3 value for value.
function sg.Bounds:SetMax(value) end

-- Redefines the Bounds from two boundaries.
---@param min sg.Vector3 @A Vector3 value for min.
---@param max sg.Vector3 @A Vector3 value for max.
function sg.Bounds:SetMinMax(min,max) end

-- Expands the Bounds to contain a point.
---@param point sg.Vector3 @A Vector3 value for point.
function sg.Bounds:Encapsulate(point) end

-- Expands the Bounds in every direction.
---@param amount number @The full size to add to each axis.
function sg.Bounds:Expand(amount) end

-- Expands the Bounds in every direction.
---@param amount sg.Vector3 @The full size to add to each axis.
function sg.Bounds:Expand(amount) end

-- Checks whether two axis-aligned Bounds overlap.
---@param bounds sg.Bounds @A Bounds value for bounds.
---@return boolean @True if they overlap.
function sg.Bounds:Intersects(bounds) end

-- Checks whether a point is inside the Bounds, including its boundary.
---@param p sg.Vector3 @A Vector3 value for p.
---@return boolean @True if p is inside the Bounds.
function sg.Bounds:Contains(p) end

-- Checks whether a Ray intersects the Bounds and returns the distance.
---@param ray sg.Ray @The Ray to test.
---@return boolean, number @
function sg.Bounds:IntersectRay(ray) end

-- Calculates the point on the Bounds closest to point.
---@param point sg.Vector3 @A Vector3 value for point.
---@return sg.Vector3, number @
function sg.Bounds:ClosestPoint(point) end

---@class sg.Color @Pass this value to APIs that accept color, such as text and materials. It stores RGB components and alpha; the receiving Component determines which screen element is drawn. Default construction yields (0,0,0,1).
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field r number @Red component.
---@field g number @Green component.
---@field b number @Blue component.
---@field a number @Alpha component; defaults to 1 when omitted from New.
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

-- Creates a new Color value from r, g, b, and a components.
---@param r number @Defaults to 0 when omitted.
---@param g number @Defaults to 0 when omitted.
---@param b number @Defaults to 0 when omitted.
---@param a number @Defaults to 1 when omitted.
---@return sg.Color @Returns Color .
function sg.Color.New(r,g,b,a) end

-- Changes the current Color value. All three RGB components are required; only a may be omitted.
---@param r number @r component of the current value.
---@param g number @g component of the current value.
---@param b number @b component of the current value.
---@param a number @Defaults to 1 when omitted.
function sg.Color:Set(r,g,b,a) end

-- Returns the current r, g, b, and a components in that order.
---@return number, number, number, number @Returns four number values in r, g, b, a order.
function sg.Color:Get() end

-- Compares whether all four components are equal.
---@param other sg.Color @Color value to compare.
---@return boolean @Returns boolean .
function sg.Color:Equals(other) end

-- Interpolates between two Colors. Clamp01 limits t below 0 to 0 and above 1 to 1.
---@param a sg.Color @Starting Color.
---@param b sg.Color @Ending Color.
---@param t number @Interpolation factor, limited to 0–1 by Clamp01.
---@return sg.Color @Returns Color .
function sg.Color.Lerp(a,b,t) end

-- Interpolates between two Colors without limiting t to the 0–1 range.
---@param a sg.Color @Starting Color.
---@param b sg.Color @Ending Color.
---@param t number @Interpolation factor; not clamped.
---@return sg.Color @Returns Color .
function sg.Color.LerpUnclamped(a,b,t) end

-- Creates a new Color from HSV components. Use H and S in the 0–1 range. Omitting hdr defaults to true, preserving RGB values above 1. With false, the ordinary conversion clamps RGB to 0–1. As in the existing calculation, grayscale when S=0 uses V unchanged, and V=0 returns black.
---@param H number @Position on the hue circle.
---@param S number @Saturation.
---@param V number @Value.
---@param hdr boolean @Defaults to true when omitted. false clamps RGB from the ordinary conversion to 0–1. Check the description for the S=0 and V=0 branches.
---@return sg.Color @Returns Color .
function sg.Color.HSVToRGB(H,S,V,hdr) end

-- Calculates grayscale as 0.299 r + 0.587 g + 0.114 * b; the a component is unused.
---@param a sg.Color @Color from which to calculate luminance.
---@return sg.Color @Returns number .
function sg.Color.GrayScale(a) end

---@class sg.Vector2 @Use Vector2 to pass UI anchors, positions, sizes, and screen coordinates. Vector2 itself has no fixed unit such as pixels or normalized coordinates; the receiving API determines the coordinate meaning.
---@field [1] number @
---@field [2] number @
---@field x number @The first component.
---@field y number @The second component.
---@field up sg.Vector2 @
---@field right sg.Vector2 @
---@field zero sg.Vector2 @
---@field one sg.Vector2 @
---@field magnitude number @The length of the vector.
---@field sqrMagnitude number @The squared length of the vector.
---@field normalized sg.Vector2 @A new normalized vector; the original is unchanged.
sg.Vector2 = class()

-- Creates a new Vector2 from x and y, with omitted components set to 0.
---@param x number @The x component; 0 if omitted.
---@param y number @The y component; 0 if omitted.
---@return sg.Vector2 @
function sg.Vector2.New(x,y) end

-- Changes the x and y components of the current Vector2, setting omitted components to 0.
---@param x number @The new x component; 0 if omitted.
---@param y number @The new y component; 0 if omitted.
function sg.Vector2:Set(x,y) end

-- Returns the current Vector2's x and y components in order.
---@return number, number @
function sg.Vector2:Get() end

-- Returns a new Vector2 with the current components.
---@return sg.Vector2 @
function sg.Vector2:Clone() end

-- Returns the squared length of the current Vector2.
---@return number @The value x²+y².
function sg.Vector2:SqrMagnitude() end

-- Creates a new unit-length value in the same direction as the input Vector2. If its length is very small, returns (0,0).
---@param v sg.Vector2 @The value to normalize.
---@return sg.Vector2 @
function sg.Vector2.Normalize(v) end

-- Changes the current Vector2 to unit length and returns itself. If its length is very small, changes it to (0,0).
---@return sg.Vector2 @
function sg.Vector2:SetNormalize() end

-- Calculates the dot product of two Vector2 values.
---@param lhs sg.Vector2 @The first vector.
---@param rhs sg.Vector2 @The second vector.
---@return number @The dot product of the two vectors.
function sg.Vector2.Dot(lhs,rhs) end

-- Calculates the angle between two Vector2 values in degrees. A very short input is treated as direction (0,0).
---@param from sg.Vector2 @The starting direction.
---@param to sg.Vector2 @The ending direction.
---@return number @The angle between the two directions, in degrees.
function sg.Vector2.Angle(from,to) end

-- Calculates the length of a Vector2.
---@param v sg.Vector2 @The value whose length is calculated.
---@return number @The length of the Vector2.
function sg.Vector2.Magnitude(v) end

-- Calculates a new Vector2 by reflecting dir about normal.
---@param dir sg.Vector2 @The direction to reflect.
---@param normal sg.Vector2 @The reflection surface normal.
---@return sg.Vector2 @
function sg.Vector2.Reflect(dir,normal) end

-- Calculates the distance between two Vector2 values.
---@param a sg.Vector2 @The first position.
---@param b sg.Vector2 @The second position.
---@return number @The distance between the two values.
function sg.Vector2.Distance(a,b) end

-- Returns a new Vector2 linearly interpolated from a to b, with t clamped between 0 and 1.
---@param a sg.Vector2 @The starting value.
---@param b sg.Vector2 @The ending value.
---@param t number @The interpolation fraction; values below 0 become 0 and above 1 become 1.
---@return sg.Vector2 @
function sg.Vector2.Lerp(a,b,t) end

-- Returns a new Vector2 linearly interpolated from a to b without clamping t.
---@param a sg.Vector2 @The starting value.
---@param b sg.Vector2 @The ending value.
---@param t number @The interpolation fraction, applied without clamping.
function sg.Vector2.LerpUnclamped(a,b,t) end

-- Returns a new Vector2 moved from current toward target by at most maxDistanceDelta.
---@param current sg.Vector2 @The current value.
---@param target sg.Vector2 @The target value.
---@param maxDistanceDelta number @The maximum distance to move in one call.
function sg.Vector2.MoveTowards(current,target,maxDistanceDelta) end

-- Returns a new Vector2 with v's length limited to maxLength.
---@param v sg.Vector2 @The value whose length is limited.
---@param maxLength number @The maximum allowed length.
function sg.Vector2.ClampMagnitude(v,maxLength) end

-- Smoothly approaches target from current and updates the velocity state. Velocity changes during the call.
---@param current sg.Vector2 @The current value.
---@param target sg.Vector2 @The target value.
---@param Velocity sg.Vector2 @The velocity state. Its components change during the call.
---@param smoothTime number @The approximate time to reach the target. Values below 0.0001 are treated as 0.0001.
---@param maxSpeed number @The maximum speed; infinity if omitted.
---@param deltaTime number @The elapsed time; sg.Time.deltaTime if omitted.
---@return sg.Vector2, number @
function sg.Vector2.SmoothDamp(current,target,Velocity,smoothTime,maxSpeed,deltaTime) end

-- Returns a new Vector2 containing the larger component from a and b in each position.
---@param a sg.Vector2 @The first value.
---@param b sg.Vector2 @The second value.
function sg.Vector2.Max(a,b) end

-- Returns a new Vector2 containing the smaller component from a and b in each position.
---@param a sg.Vector2 @The first value.
---@param b sg.Vector2 @The second value.
function sg.Vector2.Min(a,b) end

-- Returns a new Vector2 with the components of two Vector2 values multiplied.
---@param a sg.Vector2 @The first value.
---@param b sg.Vector2 @The second value.
function sg.Vector2.Scale(a,b) end

-- Divides each current Vector2 component by d and returns itself.
---@param d number @The number applied to both components.
---@return sg.Vector2 @
function sg.Vector2:Div(d) end

-- Multiplies each current Vector2 component by d and returns itself.
---@param d number @The number applied to both components.
---@return sg.Vector2 @
function sg.Vector2:Mul(d) end

-- Adds each component of b to the current Vector2 and returns itself.
---@param b sg.Vector2 @The value to add or subtract.
---@return sg.Vector2 @
function sg.Vector2:Add(b) end

-- Subtracts each component of b from the current Vector2 and returns itself.
---@param b sg.Vector2 @The value to add or subtract.
---@return sg.Vector2 @
function sg.Vector2:Sub(b) end

---@class sg.Vector3 @Represents a position, direction, or size with three components.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field x number @The numeric x component.
---@field y number @The numeric y component.
---@field z number @The numeric z component.
---@field up sg.Vector3 @
---@field down sg.Vector3 @
---@field right sg.Vector3 @
---@field left sg.Vector3 @
---@field forward sg.Vector3 @
---@field back sg.Vector3 @
---@field zero sg.Vector3 @
---@field one sg.Vector3 @
---@field magnitude number @The current vector's length.
---@field normalized sg.Vector3 @A new normalized vector; a very small length gives the zero vector.
---@field sqrMagnitude number @The current vector's squared length.
sg.Vector3 = class()

-- Creates a new Vector3 value from three components.
---@param x number @The x component; defaults to 0.
---@param y number @The y component; defaults to 0.
---@param z number @The z component; defaults to 0.
---@return sg.Vector3 @
function sg.Vector3.New(x,y,z) end

-- Changes the current vector's three components.
---@param x number @The x component; defaults to 0.
---@param y number @The y component; defaults to 0.
---@param z number @The z component; defaults to 0.
function sg.Vector3:Set(x,y,z) end

-- Reads the three components in x, y, z order.
---@return number, number, number @
function sg.Vector3:Get() end

-- Creates a separate vector with the same components.
---@return sg.Vector3 @
function sg.Vector3:Clone() end

-- Calculates the straight-line distance between two points.
---@param va sg.Vector3 @The first vector.
---@param vb sg.Vector3 @The second vector.
---@return number @Returns distance in the same units as the coordinates and leaves the inputs unchanged.
function sg.Vector3.Distance(va,vb) end

-- Calculates the dot product of two vectors.
---@param lhs sg.Vector3 @The left vector.
---@param rhs sg.Vector3 @The right vector.
---@return number @Returns the sum of component-wise products. Input lengths are not automatically normalized.
function sg.Vector3.Dot(lhs,rhs) end

-- Creates a new value by linearly interpolating two vectors.
---@param from sg.Vector3 @The starting direction or value.
---@param to sg.Vector3 @The target direction or value.
---@param t number @The interpolation fraction from start to end.
function sg.Vector3.Lerp(from,to,t) end

-- Calculates the vector's length.
---@return number @Returns the square root of the sum of squared components.
function sg.Vector3:Magnitude() end

-- Selects the larger value in each component of two vectors.
---@param lhs sg.Vector3 @The left vector.
---@param rhs sg.Vector3 @The right vector.
---@return sg.Vector3 @
function sg.Vector3.Max(lhs,rhs) end

-- Selects the smaller value in each component of two vectors.
---@param lhs sg.Vector3 @The left vector.
---@param rhs sg.Vector3 @The right vector.
---@return sg.Vector3 @
function sg.Vector3.Min(lhs,rhs) end

-- Creates a new unit vector in the same direction.
---@param v sg.Vector3 @The vector used in the calculation.
---@return sg.Vector3 @
function sg.Vector3.Normalize(v) end

-- Changes the current vector to unit length.
---@return sg.Vector3 @
function sg.Vector3:SetNormalize() end

-- Calculates the vector's squared length.
---@return number @Returns the sum of squared components without taking a square root. Use it when comparing with squared distance.
function sg.Vector3:SqrMagnitude() end

-- Calculates the angle between two directions in degrees.
---@param from sg.Vector3 @The starting direction or value.
---@param to sg.Vector3 @The target direction or value.
---@return number @Returns 0–180 degrees. It normalizes both vectors internally; if either is zero, the current calculation gives 90 degrees.
function sg.Vector3.Angle(from,to) end

-- Limits the maximum length of the current vector.
---@param maxLength number @The maximum allowed length; pass a nonnegative value.
---@return sg.Vector3 @
function sg.Vector3:ClampMagnitude(maxLength) end

-- Orthogonally normalizes the input vectors in order.
---@param va sg.Vector3 @The first vector.
---@param vb sg.Vector3 @The second vector.
---@param vc sg.Vector3 @The optional third direction to orthogonalize; if omitted, only two directions are processed.
---@return sg.Vector3, sg.Vector3, sg.Vector3 @
function sg.Vector3:OrthoNormalize(va,vb,vc) end

-- Gets a new vector with movement distance toward the target limited.
---@param current sg.Vector3 @The current value.
---@param target sg.Vector3 @The target value.
---@param maxDistanceDelta number @The maximum distance moved in one call; pass a nonnegative value.
---@return sg.Vector3 @
function sg.Vector3.MoveTowards(current,target,maxDistanceDelta) end

-- Rotates the direction while approaching the target length.
---@param current sg.Vector3 @The current value.
---@param target sg.Vector3 @The target value.
---@param maxRadiansDelta number @The maximum angle rotated in one call, in radians.
---@param maxMagnitudeDelta number @The maximum length change in one call.
---@return sg.Vector3 @
function sg.Vector3.RotateTowards(current,target,maxRadiansDelta,maxMagnitudeDelta) end

-- Calculates position and velocity so the current value smoothly approaches the target.
---@param current sg.Vector3 @The current value.
---@param target sg.Vector3 @The target value.
---@param currentVelocity sg.Vector3 @The velocity returned by the previous call; start with a zero vector.
---@param smoothTime number @The time scale in seconds for approaching the target.
---@return sg.Vector3, sg.Vector3 @
function sg.Vector3.SmoothDamp(current,target,currentVelocity,smoothTime) end

-- Creates a new vector by multiplying corresponding components.
---@param a sg.Vector3 @The first vector.
---@param b sg.Vector3 @The second vector.
---@return sg.Vector3 @
function sg.Vector3.Scale(a,b) end

-- Calculates the cross product of two vectors.
---@param lhs sg.Vector3 @The left vector.
---@param rhs sg.Vector3 @The right vector.
---@return sg.Vector3 @
function sg.Vector3.Cross(lhs,rhs) end

-- Compares the three components of two vectors exactly.
---@param other sg.Vector3 @The vector to compare.
---@return boolean @Returns true only when all three components are exactly equal; no approximate tolerance is applied.
function sg.Vector3:Equals(other) end

-- Calculates a direction reflected about a normal.
---@param inDirection sg.Vector3 @The incoming direction.
---@param inNormal sg.Vector3 @The unit normal of the reflecting plane.
---@return sg.Vector3 @
function sg.Vector3.Reflect(inDirection,inNormal) end

-- Projects a vector onto a specified direction.
---@param vector sg.Vector3 @The vector to project.
---@param onNormal sg.Vector3 @The direction to project onto.
---@return sg.Vector3 @
function sg.Vector3.Project(vector,onNormal) end

-- Gets the vector component remaining on a plane.
---@param vector sg.Vector3 @The vector to project.
---@param planeNormal sg.Vector3 @The plane's normal.
---@return sg.Vector3 @
function sg.Vector3.ProjectOnPlane(vector,planeNormal) end

-- Spherically interpolates the direction and linearly interpolates the length.
---@param from sg.Vector3 @The starting direction or value.
---@param to sg.Vector3 @The target direction or value.
---@param t number @The interpolation fraction from start to end.
---@return sg.Vector3 @
function sg.Vector3.Slerp(from,to,t) end

-- Changes the current vector by a scale or rotation.
---@param q number @The number to multiply by or the rotation to apply.
---@return sg.Vector3 @
function sg.Vector3:Mul(q) end

-- Divides the current vector's components by a number.
---@param d number @A nonzero divisor.
---@return sg.Vector3 @
function sg.Vector3:Div(d) end

-- Adds another vector's components to the current vector.
---@param vb sg.Vector3 @The second vector.
---@return sg.Vector3 @
function sg.Vector3:Add(vb) end

-- Subtracts another vector's components from the current vector.
---@param vb sg.Vector3 @The second vector.
---@return sg.Vector3 @
function sg.Vector3:Sub(vb) end

-- Applies a Quaternion rotation to the current vector.
---@param quat sg.Quaternion @The rotation to apply.
---@return sg.Vector3 @
function sg.Vector3:MulQuat(quat) end

-- Calculates the signed angle between two directions around a specified axis.
---@param from sg.Vector3 @The starting direction or value.
---@param to sg.Vector3 @The target direction or value.
---@param axis sg.Vector3 @The reference axis determining the angle's sign.
---@return number @Projects both directions onto the plane perpendicular to axis and calculates the angle in degrees. The cross product with axis determines the sign. Use directions that are not parallel to the axis.
function sg.Vector3.AngleAroundAxis(from,to,axis) end

---@class sg.Vector4 @Use Vector4 to pass four numeric components x, y, z, and w together. The API receiving the value determines whether the components represent coordinates, color, or another meaning.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field x number @The first component.
---@field y number @The second component.
---@field z number @The third component.
---@field w number @The fourth component.
---@field zero sg.Vector4 @A value with all four components at 0.
---@field one sg.Vector4 @A value with all four components at 1.
---@field magnitude number @The length calculated from all four components.
---@field sqrMagnitude number @The squared length.
---@field normalized sg.Vector4 @A value normalized by its length.
sg.Vector4 = class()

-- Creates a new Vector4 value from four components.
---@param w number @The w component, defaulting to 0 if omitted.
---@param x number @The x component, defaulting to 0 if omitted.
---@param y number @The y component, defaulting to 0 if omitted.
---@param z number @The z component, defaulting to 0 if omitted.
---@return sg.Vector4 @
function sg.Vector4.New(w,x,y,z) end

-- Changes the four components of the current Vector4.
---@param w number @The w component, defaulting to 0 if omitted.
---@param x number @The x component, defaulting to 0 if omitted.
---@param y number @The y component, defaulting to 0 if omitted.
---@param z number @The z component, defaulting to 0 if omitted.
function sg.Vector4:Set(w,x,y,z) end

-- Returns x, y, z, and w in that order.
---@return number, number, number, number @
function sg.Vector4:Get() end

-- Interpolates between two values.
---@param from sg.Vector4 @A Vector4 value for from.
---@param to sg.Vector4 @A Vector4 value for to.
---@param t number @The numeric t value.
---@return sg.Vector4 @
function sg.Vector4.Lerp(from,to,t) end

-- Moves from the current value toward the target by a specified distance.
---@param current sg.Vector4 @A Vector4 value for current.
---@param target sg.Vector4 @A Vector4 value for target.
---@param maxDistanceDelta number @The numeric maxDistanceDelta value.
---@return sg.Vector4 @
function sg.Vector4.MoveTowards(current,target,maxDistanceDelta) end

-- Multiplies corresponding components of two values.
---@param a sg.Vector4 @A Vector4 value for a.
---@param b sg.Vector4 @A Vector4 value for b.
---@return sg.Vector4 @
function sg.Vector4.Scale(a,b) end

-- Multiplies each current component by the corresponding component of scale.
---@param scale sg.Vector4 @A Vector4 value for scale.
function sg.Vector4:SetScale(scale) end

-- Normalizes a copy of the value.
---@param v sg.Vector4 @A Vector4 value for v.
---@return sg.Vector4 @
function sg.Vector4.Normalize(v) end

-- Normalizes the current value.
---@return sg.Vector4 @
function sg.Vector4:SetNormalize() end

-- Divides every current component by a number.
---@param d number @The numeric d value.
---@return sg.Vector4 @
function sg.Vector4:Div(d) end

-- Multiplies every current component by a number.
---@param d number @The numeric d value.
---@return sg.Vector4 @
function sg.Vector4:Mul(d) end

-- Adds another value's components to the current value.
---@param b sg.Vector4 @A Vector4 value for b.
---@return sg.Vector4 @
function sg.Vector4:Add(b) end

-- Subtracts another value's components from the current value.
---@param b sg.Vector4 @A Vector4 value for b.
---@return sg.Vector4 @
function sg.Vector4:Sub(b) end

-- Calculates the dot product of two values.
---@param a sg.Vector4 @A Vector4 value for a.
---@param b sg.Vector4 @A Vector4 value for b.
---@return number @The dot product of the two values.
function sg.Vector4.Dot(a,b) end

-- Projects a onto the direction of b.
---@param a sg.Vector4 @A Vector4 value for a.
---@param b sg.Vector4 @A Vector4 value for b.
---@return sg.Vector4 @
function sg.Vector4.Project(a,b) end

-- Calculates the distance between two values.
---@param a sg.Vector4 @A Vector4 value for a.
---@param b sg.Vector4 @A Vector4 value for b.
---@return number @The distance between the two values.
function sg.Vector4.Distance(a,b) end

-- Calculates the length of a value.
---@param a sg.Vector4 @A Vector4 value for a.
---@return number @The length of a.
function sg.Vector4.Magnitude(a) end

-- Calculates the squared length of a value.
---@param a sg.Vector4 @A Vector4 value for a.
---@return number @The squared length of a.
function sg.Vector4.SqrMagnitude(a) end

-- Selects the smaller value in each component of two values.
---@param lhs sg.Vector4 @A Vector4 value for lhs.
---@param rhs sg.Vector4 @A Vector4 value for rhs.
---@return sg.Vector4 @
function sg.Vector4.Min(lhs,rhs) end

-- Selects the larger value in each component of two values.
---@param lhs sg.Vector4 @A Vector4 value for lhs.
---@param rhs sg.Vector4 @A Vector4 value for rhs.
---@return sg.Vector4 @
function sg.Vector4.Max(lhs,rhs) end

---@class sg.Quaternion @Represents a rotation with four components.
---@field [1] number @
---@field [2] number @
---@field [3] number @
---@field [4] number @
---@field x number @The numeric x component.
---@field y number @The numeric y component.
---@field z number @The numeric z component.
---@field w number @The numeric w component.
---@field identity sg.Quaternion @A new Quaternion (0,0,0,1) with no rotation.
---@field eulerAngles sg.Vector3 @Euler angles in degrees computed by ToEulerAngles; does not change the original rotation.
sg.Quaternion = class()

-- Creates a new Quaternion value from four components.
---@param x number @The x component; 0 if omitted.
---@param y number @The y component; 0 if omitted.
---@param z number @The z component; 0 if omitted.
---@param w number @The w component; 0 if omitted.
---@return sg.Quaternion @
function sg.Quaternion.New(x,y,z,w) end

-- Changes the current Quaternion's four components; omitted components become 0.
---@param x number @The x component; 0 if omitted.
---@param y number @The y component; 0 if omitted.
---@param z number @The z component; 0 if omitted.
---@param w number @The w component; 0 if omitted.
function sg.Quaternion:Set(x,y,z,w) end

-- Returns a new Quaternion with the current four components.
---@return sg.Quaternion @
function sg.Quaternion:Clone() end

-- Returns the current Quaternion's x, y, z, and w components in order.
---@return number, number, number, number @
function sg.Quaternion:Get() end

-- Calculates the dot product of two Quaternions' four components.
---@param a sg.Quaternion @The first Quaternion.
---@param b sg.Quaternion @The second Quaternion.
---@return number @The dot product of the four components.
function sg.Quaternion.Dot(a,b) end

-- Calculates the angle between two rotations in degrees.
---@param a sg.Quaternion @The first rotation.
---@param b sg.Quaternion @The second rotation.
---@return number @The angle between the two rotations, in degrees.
function sg.Quaternion.Angle(a,b) end

-- Creates a new Quaternion for a rotation around an axis by an angle in degrees.
---@param angle number @The rotation angle in degrees.
---@param axis sg.Vector3 @The rotation axis.
---@return sg.Quaternion @
function sg.Quaternion.AngleAxis(angle,axis) end

-- Checks whether all x, y, z, and w components of two Quaternions are equal.
---@param a sg.Quaternion @The first value.
---@param b sg.Quaternion @The second value.
---@return boolean @True if all four components are equal.
function sg.Quaternion.Equals(a,b) end

-- Creates a new Quaternion using three Euler angles or a Vector3's components.
---@param x number @The x rotation angle in degrees, or a Vector3 as the first argument.
---@param y number @The y rotation angle in degrees; omit when the first argument is a Vector3.
---@param z number @The z rotation angle in degrees; omit when the first argument is a Vector3.
---@return sg.Quaternion @
function sg.Quaternion.Euler(x,y,z) end

-- Changes the current Quaternion using three Euler angles or a Vector3's components and returns itself.
---@param x number @The x rotation angle in degrees, or a Vector3 as the first argument.
---@param y number @The y rotation angle in degrees; omit when the first argument is a Vector3.
---@param z number @The z rotation angle in degrees; omit when the first argument is a Vector3.
---@return sg.Quaternion @
function sg.Quaternion:SetEuler(x,y,z) end

-- Returns a new value by copying and normalizing the input Quaternion.
---@return sg.Quaternion @
function sg.Quaternion.Normalize() end

-- Normalizes the current Quaternion to length 1. If its length is 0, leaves the components unchanged.
function sg.Quaternion:SetNormalize() end

-- Creates a new Quaternion rotating from direction from to direction to.
---@param from sg.Vector3 @The starting direction.
---@param to sg.Vector3 @The ending direction.
---@return sg.Quaternion @
function sg.Quaternion.FromToRotation(from,to) end

-- Changes the current Quaternion to rotate from direction from to direction to, with no return value.
---@param from sg.Vector3 @The starting direction.
---@param tp sg.Vector3 @
---@return sg.Quaternion @
function sg.Quaternion:SetFromToRotation(from,tp) end

-- Returns a new Quaternion representing the inverse of the current rotation.
---@return sg.Quaternion @
function sg.Quaternion:Inverse() end

-- Returns a new Quaternion linearly interpolated between two Quaternions, clamping t between 0 and 1.
---@param q1 sg.Quaternion @The starting rotation.
---@param q2 sg.Quaternion @The ending rotation.
---@param t number @The interpolation fraction; values below 0 become 0 and above 1 become 1.
---@return sg.Quaternion @
function sg.Quaternion.Lerp(q1,q2,t) end

-- Creates a Quaternion facing the forward direction. Omitting up uses an internal default up direction.
---@param forward sg.Vector3 @The direction to face. A very short length causes an error.
---@param up sg.Vector3 @The up direction; an internal default is used if omitted.
---@return sg.Quaternion @
function sg.Quaternion.LookRotation(forward,up) end

-- Changes the current Quaternion to no rotation, (0,0,0,1).
function sg.Quaternion:SetIdentity() end

-- Returns a new Quaternion spherically interpolated between two Quaternions, clamping t between 0 and 1.
---@param from sg.Quaternion @The starting rotation.
---@param to sg.Quaternion @The ending rotation.
---@param t number @The interpolation fraction; values below 0 become 0 and above 1 become 1.
---@return sg.Quaternion @
function sg.Quaternion.Slerp(from,to,t) end

-- Returns a new Quaternion rotated from from toward to by at most maxDegreesDelta.
---@param from sg.Quaternion @The current rotation.
---@param to sg.Quaternion @The target rotation.
---@param maxDegreesDelta number @The maximum angle to rotate in one call, in degrees.
---@return sg.Quaternion @
function sg.Quaternion.RotateTowards(from,to,maxDegreesDelta) end

-- Decomposes the current Quaternion into an angle and rotation axis.
---@return number, sg.Vector3 @
function sg.Quaternion.ToAngleAxis() end

-- Converts the current Quaternion to a Vector3 of Euler angles.
---@return sg.Vector3 @
function sg.Quaternion:ToEulerAngles() end

-- Returns the result of rotating the reference forward direction by the current Quaternion.
---@return sg.Vector3 @
function sg.Quaternion:Forward() end

-- Returns the result of rotating point with the current Quaternion.
---@param point sg.Vector3 @The point or direction to rotate.
---@return sg.Vector3 @
function sg.Quaternion:MulVec3(point) end

