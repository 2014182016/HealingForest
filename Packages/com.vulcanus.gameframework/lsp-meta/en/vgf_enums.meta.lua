---@meta
-- Auto Generated VGF Lua File (Global Enums)

---@enum sg.AnimationCullingType @Choose whether the Animation component updates animation while off screen.
sg.AnimationCullingType = {
  AlwaysAnimate = 0, --- Keep updating animation while off screen, without culling.
  BasedOnRenderers = 1 --- Stop updating animation when the Renderer is not visible.
}

---@enum sg.AnimatorUpdateMode @This value sets the time basis on which an Animator updates animation. It differs from animation speed or a choice of which state to play.
sg.AnimatorUpdateMode = {
  Normal = 0, --- The Animator's normal update mode.
  AnimatePhysics = 1, --- Update the Animator in step with the physics update loop.
  UnscaledTime = 2 --- Update the Animator using time independent of Time.timeScale .
}

---@enum sg.AudioClipLoadType @Distinguishes how an AudioClip's audio data is loaded. Compare it with AudioClip.loadType . Reading or comparing named constants does not change the clip's settings or state.
sg.AudioClipLoadType = {
  DecompressOnLoad = 0, --- Audio data is decompressed when the clip is loaded.
  CompressedInMemory = 1, --- Compressed audio data is kept in memory.
  Streaming = 2 --- Audio data is streamed from disk.
}

---@enum sg.AudioDataLoadState @Distinguishes the current load state of an AudioClip's audio data. Compare it with AudioClip.loadState . Reading or comparing named constants does not change the clip's settings or state.
sg.AudioDataLoadState = {
  Unloaded = 0, --- The audio data has not yet been loaded.
  Loading = 1, --- The audio data is being loaded.
  Loaded = 2, --- The audio data loaded successfully.
  Failed = 3 --- Loading the audio data failed.
}

---@enum sg.ButtonState @A value identifying the kind of the current notification when button input arrives. It differs from a bool or count describing how long the button is held. OnButtonAction passes Press and Release; the input path with a position also passes Drag; a completed-click notification passes Invalid.
sg.ButtonState = {
  Press = 0, --- Notifies that the button was pressed.
  Release = 1, --- Notifies that the button was released.
  Drag = 2, --- Indicates drag progress in an input notification that includes a position.
  Invalid = 3 --- A value sent with a completed-click notification when button state is not distinguished.
}

---@enum sg.CameraCaptureState @An enum used to query request status in the camera capture API. The request handle is not a public container that directly stores status or an image, so query through the capture API of the camera that created it. A completed image is separate from saving a file or uploading externally.
sg.CameraCaptureState = {
  Pending = 0, --- The capture request is waiting and has neither completed nor failed.
  Completed = 1, --- The capture image is ready.
  Failed = 2 --- The request failed or no currently valid request can be queried.
}

---@enum sg.CameraDefaultBlendStyle @These are transition curves passed to GameCamera.SetDefaultBlend . Set the transition duration with a separate SetDefaultBlend parameter. Cut uses an immediate transition regardless of the duration parameter.
sg.CameraDefaultBlendStyle = {
  Cut = 0, --- Switches to the next camera view without interpolation time.
  EaseInOut = 1, --- Transitions along an S curve that is gentle at the start and end.
  EaseIn = 2, --- A transition nearly linear at the start that becomes gentler near the destination.
  EaseOut = 3, --- A transition gentle at the start and nearly linear near the destination.
  HardIn = 4, --- Starts gently, then changes faster toward the destination.
  HardOut = 5, --- Starts quickly, then changes more gently near the destination.
  Linear = 6 --- Changes the transition weight linearly over time.
}

---@enum sg.CanvasUpdate @An update stage passed to Rebuild on a Canvas element. It is not a single command to redraw the screen immediately or a progress number. It distinguishes layout from rendering preparation; follow the work each UI implementation performs at that stage.
sg.CanvasUpdate = {
  Prelayout = 0, --- A preparation stage called before layout calculation.
  Layout = 1, --- The stage that calculates layout.
  PostLayout = 2, --- A stage after layout calculation.
  PreRender = 3, --- An update stage before rendering.
  LatePreRender = 4, --- A late preparation stage immediately before rendering.
  MaxUpdateValue = 5 --- A value marking the final boundary of CanvasUpdate.
}

---@enum sg.CharacterInputMoveMode @The reference used by CharacterInputController to convert two-dimensional movement input into a final world direction. It differs from CharacterStateType states such as running and jumping, and it is not an enum for changing the camera view mode. After conversion, y is set to 0 and a nonzero direction is normalized.
sg.CharacterInputMoveMode = {
  CameraRelative = 0, --- Interprets movement direction relative to the camera's forward and right.
  CharacterRelative = 1, --- Interprets movement direction relative to the Character's own forward and right.
  WorldRelative = 2 --- Interprets horizontal input along world X and vertical input along world Z.
}

---@enum sg.CharacterMoveState @A state value distinguishing the Character's current movement intent.
sg.CharacterMoveState = {
  Idle = 0, --- There is no jump, move-to-target action, or direct movement input.
  DirectMove = 1, --- Direct movement input or direction is being handled instead of a move-to-target action.
  MoveTo = 2, --- Movement toward a target point is in progress.
  Jump = 3, --- The Character is jumping or the jump state has priority.
  Blocked = 4 --- Progress during a move-to-target action has been judged blocked.
}

---@enum sg.CharacterMoveToStatus @Distinguishes the outcome when a move-to-target request ends. Use it to distinguish success, cancellation, blocked movement, and an invalid target.
sg.CharacterMoveToStatus = {
  Succeeded = 0, --- Indicates that the move toward the target completed successfully. Reading or comparing this value does not start a new move request or change state.
  Cancelled = 1, --- Indicates that the move toward the target was cancelled. Reading or comparing this value does not cancel a move request or change state.
  Blocked = 2, --- Indicates that progress was blocked during the move toward the target. Reading or comparing this value does not clear the blockage or restart movement.
  InvalidTarget = 3 --- Indicates that the target position is invalid. Reading or comparing this value does not correct the target position or retry the move request.
}

---@enum sg.CharacterState @An enum defining the two values HeadButt and Jump. Its name resembles CharacterStateType, which describes the current Character's idle, running, falling, and other states, but it is a separate type. Its registration and integer definitions have been confirmed; a public API call path that actually selects or receives these values has not been confirmed.
sg.CharacterState = {
  HeadButt = 1, --- The HeadButt value registered in CharacterState.
  Jump = 2 --- The Jump value registered in CharacterState.
}

---@enum sg.CharacterStateType @This enum distinguishes a Character's idle, movement, jumping, falling, landing, dash, death, physics, and getting-up states. It is a different dimension from movement intent or an animation name. Interpret current state queries and the results of transition requests with these values.
sg.CharacterStateType = {
  Idle = 0, --- The default idle state when no movement is detected from input or horizontal motion.
  Run = 1, --- The movement state selected when horizontal movement is detected.
  Jumping = 2, --- The state while jumping when vertical velocity exceeds the upward threshold.
  Fall = 3, --- The descending phase of a jump or a descent while ungrounded.
  Landed = 4, --- The landing state held briefly after returning to the ground from a jump or fall.
  Dash = 5, --- The state associated with a dash action.
  Dead = 7, --- The state used for death handling.
  None = 8, --- A special value used for state selection, clearing a manual state, and fallback decisions.
  Physics = 9, --- The state that releases motor control and delegates to physics calculations.
  GettingUp = 10 --- A transition state that returns a fallen body upright.
}

---@enum sg.CursorLockMode @A value setting the range of cursor movement. The cursor image and visibility are separate; Locked hides the cursor regardless of the visible value.
sg.CursorLockMode = {
  None = 0, --- Applies neither center locking nor a window-boundary restriction.
  Locked = 1, --- Locks the cursor to the center of the view.
  Confined = 2 --- Restricts cursor movement to the window.
}

---@enum sg.CursorMode @Chooses whether to display the cursor icon using hardware or software.
sg.CursorMode = {
  Auto = 0, --- Uses the hardware cursor on supported platforms.
  ForceSoftware = 1 --- Forces use of a software cursor.
}

---@enum sg.FilterMode @Distinguishes how pixels and mipmaps are interpolated when sampling a Texture on screen. Use it to interpret whether enlarged pixels appear distinct or smoothly interpolated. Compare it with the current Texture.filterMode value; it is not a command to change Texture resolution. The named constants are read-only, and reading or comparing them does not create or change a Texture.
sg.FilterMode = {
  Point = 0, --- A point filter that does not smoothly blend adjacent pixels. Use it to interpret a result where pixel boundaries are prominent up close.
  Bilinear = 1, --- A filter that interpolates between texture samples. Unlike Point, it blends adjacent samples; distinguish it from Trilinear, which also interpolates between mipmap levels.
  Trilinear = 2 --- A filter that interpolates between texture samples and mipmap levels. Reading this enum does not create new mipmaps. Check the current Texture's mipmapCount separately.
}

---@enum sg.ForceMode @Selects how a vector passed to a Rigidbody changes velocity. The same vector can produce different results depending on how mass and the physics simulation interval are applied. A single call does not install a continuous force generator.
sg.ForceMode = {
  Force = 0, --- Interprets the vector as force, accounting for mass and time interval.
  Acceleration = 5, --- Interprets the vector as acceleration independent of mass.
  Impulse = 1, --- Interprets the vector as an instantaneous impulse, accounting for mass.
  VelocityChange = 2 --- Interprets the vector itself as a velocity change to apply immediately.
}

---@enum sg.InputChannel @A value specifying which input channel InputLocks blocks, unblocks, or queries. It is not an enum for choosing an input device or actionName. Blocks by tag are counted separately for each channel, so track which channel each tag string was applied to.
sg.InputChannel = {
  Gameplay = 0, --- Selects the gameplay input-lock scope.
  Camera = 1 --- Selects the camera input-lock scope.
}

---@enum sg.InputDeviceType @An input device type used by InputBindingData.deviceType. Together with a key string, it forms one binding. It does not represent a list of all connected devices or an OS type.
sg.InputDeviceType = {
  Keyboard = 0, --- Represents a keyboard-type binding.
  Mouse = 1 --- Represents a mouse-type binding.
}

---@enum sg.ItemType @Distinguishes equipment and general item profile classifications.
sg.ItemType = {
  Equip = 0, --- The item profile is classified as equipment.
  General = 1 --- The item profile is classified as general.
}

---@enum sg.PhysicMaterialCombine @A combine rule for obtaining one friction or bounciness value from the physics materials of two Colliders. It differs from the numeric value on either single material. Friction and bounciness combine rules are selected separately on their respective properties.
sg.PhysicMaterialCombine = {
  Average = 0, --- Averages the two material values.
  Minimum = 2, --- Uses the smaller of the two material values.
  Multiply = 1, --- Multiplies the two material values.
  Maximum = 3 --- Uses the larger of the two material values.
}

---@enum sg.PlatformFormFactor @This is the runtime form factor classification used by PlatformService. It is separate from the OS and is not a measurement of a physical device's screen size or touch capability. In the Editor, input simulation overrides it to Mobile or Desktop when the service starts.
sg.PlatformFormFactor = {
  Unknown = 0, --- The default value before a form factor is assigned.
  Desktop = 1, --- The value treated as desktop in the current form factor classification.
  Mobile = 2, --- The form factor for Android, iPhonePlayer, tvOS, or Editor mobile input simulation.
  Console = 3, --- The form factor for PS4, PS5, XboxOne, and Switch runtime platforms.
  Web = 4 --- The web runtime form factor assigned to WebGL Player first.
}

---@enum sg.PlatformOs @PlatformService determines this OS classification for the current runtime platform. It is not information about a connected remote player's device or a client OS inferred by a server. Even when the Editor simulates mobile input, the OS value follows the host Editor platform.
sg.PlatformOs = {
  Unknown = 0, --- A runtime platform outside the current classification table.
  Windows = 1, --- A Windows Player or Windows Editor runtime.
  MacOS = 2, --- A macOS Player or macOS Editor runtime.
  Linux = 3, --- A Linux Player or Linux Editor runtime.
  Android = 4, --- An Android runtime platform.
  IOS = 5, --- The iOS classification corresponding to an iPhonePlayer runtime.
  TVOS = 6, --- A tvOS runtime platform.
  WebGL = 7 --- A WebGL Player runtime.
}

---@enum sg.PlayerCameraController.LookInputMode @How the player camera reads mouse look input. This is separate from camera view modes such as first-person and top view. The public namespace is sg.PlayerCameraController.LookInputMode. The configured value can differ from the effective input method used by the current view.
sg.PlayerCameraController.LookInputMode = {
  Drag = 0, --- Starts look rotation while the right mouse button is held.
  Always = 1 --- Continually reads mouse movement as look input.
}

---@enum sg.PlayerCameraController.ThirdPersonControl @Chooses the reference direction the Character faces in third-person view.
sg.PlayerCameraController.ThirdPersonControl = {
  Orbit = 0, --- The camera orbits while the Character faces the movement direction.
  Strafe = 1 --- The Character faces the camera's viewing direction while moving backward or sideways.
}

---@enum sg.PlayerCameraController.ViewMode @Distinguishes third-person, first-person, and top-down player camera views.
sg.PlayerCameraController.ViewMode = {
  ThirdPerson = 0, --- A third-person view looking at the Character from outside.
  FirstPerson = 1, --- A first-person view that pulls the camera toward the Character.
  TopView = 2 --- A top-down view looking from above.
}

---@enum sg.PlayMode @Specifies which existing animations are stopped when Animation.Play and related APIs start new playback. It differs from Animator's update-time basis and a Character's RegisteredAnimationMode.
sg.PlayMode = {
  StopSameLayer = 0, --- Stops animations started on the same layer as the new playback.
  StopAll = 4 --- Stops all animations started by the same Animation Component before playing.
}

---@enum sg.RegisteredAnimationMode @A slot mode for registered animations on Character and Piece. It is different from a clip name or Animator state name. Upper uses the upper-body layer, while Base and Force use the base layer. They differ in whether playback is allowed and in the scope of existing slots stopped.
sg.RegisteredAnimationMode = {
  Unknown = 0, --- No valid playback slot has been selected.
  Upper = 1, --- A custom animation slot on the upper-body layer.
  Base = 2, --- An ordinary custom action slot on the base layer.
  Force = 3 --- A forced slot that plays at high priority on the base layer.
}

---@enum sg.Rendering.GraphicsFormat @This enum distinguishes Texture graphics data formats. Use it to compare the value read from Texture.graphicsFormat with a named constant. Even when components are all RGBA, differences in bit width, normalized, integer or float representation, sRGB encoding, or compression make them different formats.
sg.Rendering.GraphicsFormat = {
  None = 0, --- Indicates that no GraphicsFormat is specified.
  R8_SRGB = 1, --- A format representing R (8 bits) with nonlinear sRGB encoding.
  R8G8_SRGB = 2, --- A format representing R (8 bits), G (8 bits) with nonlinear sRGB encoding.
  R8G8B8_SRGB = 3, --- A format representing R (8 bits), G (8 bits), B (8 bits) with nonlinear sRGB encoding.
  R8G8B8A8_SRGB = 4, --- A format representing R (8 bits), G (8 bits), B (8 bits), A (8 bits) with nonlinear sRGB encoding.
  R8_UNorm = 5, --- A format representing R (8 bits) as unsigned normalized values.
  R8G8_UNorm = 6, --- A format representing R (8 bits), G (8 bits) as unsigned normalized values.
  R8G8B8_UNorm = 7, --- A format representing R (8 bits), G (8 bits), B (8 bits) as unsigned normalized values.
  R8G8B8A8_UNorm = 8, --- A format representing R (8 bits), G (8 bits), B (8 bits), A (8 bits) as unsigned normalized values.
  R8_SNorm = 9, --- A format representing R (8 bits) as signed normalized values.
  R8G8_SNorm = 10, --- A format representing R (8 bits), G (8 bits) as signed normalized values.
  R8G8B8_SNorm = 11, --- A format representing R (8 bits), G (8 bits), B (8 bits) as signed normalized values.
  R8G8B8A8_SNorm = 12, --- A format representing R (8 bits), G (8 bits), B (8 bits), A (8 bits) as signed normalized values.
  R8_UInt = 13, --- A format representing R (8 bits) as unsigned integers.
  R8G8_UInt = 14, --- A format representing R (8 bits), G (8 bits) as unsigned integers.
  R8G8B8_UInt = 15, --- A format representing R (8 bits), G (8 bits), B (8 bits) as unsigned integers.
  R8G8B8A8_UInt = 16, --- A format representing R (8 bits), G (8 bits), B (8 bits), A (8 bits) as unsigned integers.
  R8_SInt = 17, --- A format representing R (8 bits) as signed integers.
  R8G8_SInt = 18, --- A format representing R (8 bits), G (8 bits) as signed integers.
  R8G8B8_SInt = 19, --- A format representing R (8 bits), G (8 bits), B (8 bits) as signed integers.
  R8G8B8A8_SInt = 20, --- A format representing R (8 bits), G (8 bits), B (8 bits), A (8 bits) as signed integers.
  R16_UNorm = 21, --- A format representing R (16 bits) as unsigned normalized values.
  R16G16_UNorm = 22, --- A format representing R (16 bits), G (16 bits) as unsigned normalized values.
  R16G16B16_UNorm = 23, --- A format representing R (16 bits), G (16 bits), B (16 bits) as unsigned normalized values.
  R16G16B16A16_UNorm = 24, --- A format representing R (16 bits), G (16 bits), B (16 bits), A (16 bits) as unsigned normalized values.
  R16_SNorm = 25, --- A format representing R (16 bits) as signed normalized values.
  R16G16_SNorm = 26, --- A format representing R (16 bits), G (16 bits) as signed normalized values.
  R16G16B16_SNorm = 27, --- A format representing R (16 bits), G (16 bits), B (16 bits) as signed normalized values.
  R16G16B16A16_SNorm = 28, --- A format representing R (16 bits), G (16 bits), B (16 bits), A (16 bits) as signed normalized values.
  R16_UInt = 29, --- A format representing R (16 bits) as unsigned integers.
  R16G16_UInt = 30, --- A format representing R (16 bits), G (16 bits) as unsigned integers.
  R16G16B16_UInt = 31, --- A format representing R (16 bits), G (16 bits), B (16 bits) as unsigned integers.
  R16G16B16A16_UInt = 32, --- A format representing R (16 bits), G (16 bits), B (16 bits), A (16 bits) as unsigned integers.
  R16_SInt = 33, --- A format representing R (16 bits) as signed integers.
  R16G16_SInt = 34, --- A format representing R (16 bits), G (16 bits) as signed integers.
  R16G16B16_SInt = 35, --- A format representing R (16 bits), G (16 bits), B (16 bits) as signed integers.
  R16G16B16A16_SInt = 36, --- A format representing R (16 bits), G (16 bits), B (16 bits), A (16 bits) as signed integers.
  R32_UInt = 37, --- A format representing R (32 bits) as unsigned integers.
  R32G32_UInt = 38, --- A format representing R (32 bits), G (32 bits) as unsigned integers.
  R32G32B32_UInt = 39, --- A format representing R (32 bits), G (32 bits), B (32 bits) as unsigned integers.
  R32G32B32A32_UInt = 40, --- A format representing R (32 bits), G (32 bits), B (32 bits), A (32 bits) as unsigned integers.
  R32_SInt = 41, --- A format representing R (32 bits) as signed integers.
  R32G32_SInt = 42, --- A format representing R (32 bits), G (32 bits) as signed integers.
  R32G32B32_SInt = 43, --- A format representing R (32 bits), G (32 bits), B (32 bits) as signed integers.
  R32G32B32A32_SInt = 44, --- A format representing R (32 bits), G (32 bits), B (32 bits), A (32 bits) as signed integers.
  R16_SFloat = 45, --- A format representing R (16 bits) as signed floating point values.
  R16G16_SFloat = 46, --- A format representing R (16 bits), G (16 bits) as signed floating point values.
  R16G16B16_SFloat = 47, --- A format representing R (16 bits), G (16 bits), B (16 bits) as signed floating point values.
  R16G16B16A16_SFloat = 48, --- A format representing R (16 bits), G (16 bits), B (16 bits), A (16 bits) as signed floating point values.
  R32_SFloat = 49, --- A format representing R (32 bits) as signed floating point values.
  R32G32_SFloat = 50, --- A format representing R (32 bits), G (32 bits) as signed floating point values.
  R32G32B32_SFloat = 51, --- A format representing R (32 bits), G (32 bits), B (32 bits) as signed floating point values.
  R32G32B32A32_SFloat = 52, --- A format representing R (32 bits), G (32 bits), B (32 bits), A (32 bits) as signed floating point values.
  B8G8R8_SRGB = 56, --- A format representing B (8 bits), G (8 bits), R (8 bits) with nonlinear sRGB encoding.
  B8G8R8A8_SRGB = 57, --- A format representing B (8 bits), G (8 bits), R (8 bits), A (8 bits) with nonlinear sRGB encoding.
  B8G8R8_UNorm = 58, --- A format representing B (8 bits), G (8 bits), R (8 bits) as unsigned normalized values.
  B8G8R8A8_UNorm = 59, --- A format representing B (8 bits), G (8 bits), R (8 bits), A (8 bits) as unsigned normalized values.
  B8G8R8_SNorm = 60, --- A format representing B (8 bits), G (8 bits), R (8 bits) as signed normalized values.
  B8G8R8A8_SNorm = 61, --- A format representing B (8 bits), G (8 bits), R (8 bits), A (8 bits) as signed normalized values.
  B8G8R8_UInt = 62, --- A format representing B (8 bits), G (8 bits), R (8 bits) as unsigned integers.
  B8G8R8A8_UInt = 63, --- A format representing B (8 bits), G (8 bits), R (8 bits), A (8 bits) as unsigned integers.
  B8G8R8_SInt = 64, --- A format representing B (8 bits), G (8 bits), R (8 bits) as signed integers.
  B8G8R8A8_SInt = 65, --- A format representing B (8 bits), G (8 bits), R (8 bits), A (8 bits) as signed integers.
  R4G4B4A4_UNormPack16 = 66, --- A format representing R (4 bits), G (4 bits), B (4 bits), A (4 bits) as unsigned normalized values.
  B4G4R4A4_UNormPack16 = 67, --- A format representing B (4 bits), G (4 bits), R (4 bits), A (4 bits) as unsigned normalized values.
  R5G6B5_UNormPack16 = 68, --- A format representing R (5 bits), G (6 bits), B (5 bits) as unsigned normalized values.
  B5G6R5_UNormPack16 = 69, --- A format representing B (5 bits), G (6 bits), R (5 bits) as unsigned normalized values.
  R5G5B5A1_UNormPack16 = 70, --- A format representing R (5 bits), G (5 bits), B (5 bits), A (1 bits) as unsigned normalized values.
  B5G5R5A1_UNormPack16 = 71, --- A format representing B (5 bits), G (5 bits), R (5 bits), A (1 bits) as unsigned normalized values.
  A1R5G5B5_UNormPack16 = 72, --- A format representing A (1 bits), R (5 bits), G (5 bits), B (5 bits) as unsigned normalized values.
  E5B9G9R9_UFloatPack32 = 73, --- An unsigned floating point format that packs 9-bit mantissas for RGB and a shared 5-bit exponent into 32 bits.
  B10G11R11_UFloatPack32 = 74, --- A format representing B (10 bits), G (11 bits), R (11 bits) as unsigned floating point values.
  A2B10G10R10_UNormPack32 = 75, --- A format representing A (2 bits), B (10 bits), G (10 bits), R (10 bits) as unsigned normalized values.
  A2B10G10R10_UIntPack32 = 76, --- A format representing A (2 bits), B (10 bits), G (10 bits), R (10 bits) as unsigned integers.
  A2B10G10R10_SIntPack32 = 77, --- A format representing A (2 bits), B (10 bits), G (10 bits), R (10 bits) as signed integers.
  A2R10G10B10_UNormPack32 = 78, --- A format representing A (2 bits), R (10 bits), G (10 bits), B (10 bits) as unsigned normalized values.
  A2R10G10B10_UIntPack32 = 79, --- A format representing A (2 bits), R (10 bits), G (10 bits), B (10 bits) as unsigned integers.
  A2R10G10B10_SIntPack32 = 80, --- A format representing A (2 bits), R (10 bits), G (10 bits), B (10 bits) as signed integers.
  A2R10G10B10_XRSRGBPack32 = 81, --- An extended-range gamma-encoded format using A2, R10, G10, B10 components.
  A2R10G10B10_XRUNormPack32 = 82, --- An extended-range linear-encoded format using A2, R10, G10, B10 components.
  R10G10B10_XRSRGBPack32 = 83, --- An extended-range gamma-encoded format using R10, G10, B10 components.
  R10G10B10_XRUNormPack32 = 84, --- An extended-range linear-encoded format using R10, G10, B10 components.
  A10R10G10B10_XRSRGBPack32 = 85, --- An extended-range gamma-encoded format using A10, R10, G10, B10 components.
  A10R10G10B10_XRUNormPack32 = 86, --- An extended-range linear-encoded format using A10, R10, G10, B10 components.
  D16_UNorm = 90, --- A format using 16-bit unsigned normalized depth.
  D24_UNorm = 91, --- A format using 24-bit unsigned normalized depth.
  D24_UNorm_S8_UInt = 92, --- A format using 24-bit unsigned normalized depth and 8-bit unsigned integer stencil.
  D32_SFloat = 93, --- A format using 32-bit signed floating point depth.
  D32_SFloat_S8_UInt = 94, --- A format using 32-bit signed floating point depth and 8-bit unsigned integer stencil.
  S8_UInt = 95, --- A format using 8-bit unsigned integer stencil.
  RGBA_DXT1_SRGB = 96, --- Uses DXT1 / BC1 compression to represent RGB and 1-bit alpha data with nonlinear sRGB encoding.
  RGBA_DXT1_UNorm = 97, --- Uses DXT1 / BC1 compression to represent RGB and 1-bit alpha data as unsigned normalized values.
  RGBA_DXT3_SRGB = 98, --- Uses DXT3 / BC2 compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_DXT3_UNorm = 99, --- Uses DXT3 / BC2 compression to represent RGBA data as unsigned normalized values.
  RGBA_DXT5_SRGB = 100, --- Uses DXT5 / BC3 compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_DXT5_UNorm = 101, --- Uses DXT5 / BC3 compression to represent RGBA data as unsigned normalized values.
  R_BC4_UNorm = 102, --- Uses BC4 compression to represent R data as unsigned normalized values.
  R_BC4_SNorm = 103, --- Uses BC4 compression to represent R data as signed normalized values.
  RG_BC5_UNorm = 104, --- Uses BC5 compression to represent RG data as unsigned normalized values.
  RG_BC5_SNorm = 105, --- Uses BC5 compression to represent RG data as signed normalized values.
  RGB_BC6H_UFloat = 106, --- Uses BC6H compression to represent RGB data as unsigned floating point values.
  RGB_BC6H_SFloat = 107, --- Uses BC6H compression to represent RGB data as signed floating point values.
  RGBA_BC7_SRGB = 108, --- Uses BC7 compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_BC7_UNorm = 109, --- Uses BC7 compression to represent RGBA data as unsigned normalized values.
  RGB_PVRTC_2Bpp_SRGB = 110, --- Uses PVRTC compression to represent RGB data with nonlinear sRGB encoding.
  RGB_PVRTC_2Bpp_UNorm = 111, --- Uses PVRTC compression to represent RGB data as unsigned normalized values.
  RGB_PVRTC_4Bpp_SRGB = 112, --- Uses PVRTC compression to represent RGB data with nonlinear sRGB encoding.
  RGB_PVRTC_4Bpp_UNorm = 113, --- Uses PVRTC compression to represent RGB data as unsigned normalized values.
  RGBA_PVRTC_2Bpp_SRGB = 114, --- Uses PVRTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_PVRTC_2Bpp_UNorm = 115, --- Uses PVRTC compression to represent RGBA data as unsigned normalized values.
  RGBA_PVRTC_4Bpp_SRGB = 116, --- Uses PVRTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_PVRTC_4Bpp_UNorm = 117, --- Uses PVRTC compression to represent RGBA data as unsigned normalized values.
  RGB_ETC_UNorm = 118, --- Uses ETC compression to represent RGB data as unsigned normalized values.
  RGB_ETC2_SRGB = 119, --- Uses ETC2 compression to represent RGB data with nonlinear sRGB encoding.
  RGB_ETC2_UNorm = 120, --- Uses ETC2 compression to represent RGB data as unsigned normalized values.
  RGB_A1_ETC2_SRGB = 121, --- Uses ETC2 compression to represent RGB and 1-bit alpha data with nonlinear sRGB encoding.
  RGB_A1_ETC2_UNorm = 122, --- Uses ETC2 compression to represent RGB and 1-bit alpha data as unsigned normalized values.
  RGBA_ETC2_SRGB = 123, --- Uses ETC2 compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ETC2_UNorm = 124, --- Uses ETC2 compression to represent RGBA data as unsigned normalized values.
  R_EAC_UNorm = 125, --- Uses EAC compression to represent R data as unsigned normalized values.
  R_EAC_SNorm = 126, --- Uses EAC compression to represent R data as signed normalized values.
  RG_EAC_UNorm = 127, --- Uses EAC compression to represent RG data as unsigned normalized values.
  RG_EAC_SNorm = 128, --- Uses EAC compression to represent RG data as signed normalized values.
  RGBA_ASTC4X4_SRGB = 129, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC4X4_UNorm = 130, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  RGBA_ASTC5X5_SRGB = 131, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC5X5_UNorm = 132, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  RGBA_ASTC6X6_SRGB = 133, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC6X6_UNorm = 134, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  RGBA_ASTC8X8_SRGB = 135, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC8X8_UNorm = 136, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  RGBA_ASTC10X10_SRGB = 137, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC10X10_UNorm = 138, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  RGBA_ASTC12X12_SRGB = 139, --- Uses ASTC compression to represent RGBA data with nonlinear sRGB encoding.
  RGBA_ASTC12X12_UNorm = 140, --- Uses ASTC compression to represent RGBA data as unsigned normalized values.
  YUV2 = 141, --- A YUV 4:2:2 video resource format.
  RGBA_ASTC4X4_UFloat = 145, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  RGBA_ASTC5X5_UFloat = 146, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  RGBA_ASTC6X6_UFloat = 147, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  RGBA_ASTC8X8_UFloat = 148, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  RGBA_ASTC10X10_UFloat = 149, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  RGBA_ASTC12X12_UFloat = 150, --- Uses ASTC compression to represent RGBA data as unsigned floating point values.
  D16_UNorm_S8_UInt = 151 --- A format using 16-bit unsigned normalized depth and 8-bit unsigned integer stencil.
}

---@enum sg.Rendering.ShadowCastingMode @Represents how a Renderer creates shadows. It is separate from receiveShadows, which controls receiving shadows from other objects. Lighting and the rendering environment also affect whether shadows are actually visible.
sg.Rendering.ShadowCastingMode = {
  Off = 0, --- Does not cast shadows from this Renderer.
  On = 1, --- Casts shadows from this Renderer in the ordinary way.
  TwoSided = 2, --- Treats the object as two-sided when casting shadows.
  ShadowsOnly = 3 --- Casts shadows while keeping the object itself invisible.
}

---@enum sg.Rendering.TextureDimension @Distinguishes Texture dimensions, arrays, and cube forms. Use it to determine whether a value read from Texture.dimension represents a flat image, a volume, a cubemap, or an array. It does not represent width, height, or pixel color format. Named constants are read only; reading or comparing them does not create or modify a Texture.
sg.Rendering.TextureDimension = {
  Unknown = -1, --- The type is uninitialized or unknown. Distinguish this from None, which means that no texture is specified.
  None = 0, --- A value indicating that no texture is specified. It is not the same as the Lua syntax element nil. Check whether the resource reference is nil separately before reading it.
  Any = 1, --- Any texture type without restriction to a particular dimension. Comparing this value does not change the dimension of an actual resource.
  Tex2D = 2, --- A two dimensional texture. It distinguishes the form of an ordinary flat image; read resolution separately through width and height.
  Tex3D = 3, --- A three dimensional volume texture. This is a different form from Tex2DArray, which holds multiple 2D textures.
  Cube = 4, --- A cubemap texture. Distinguish this from Tex2D, which means one flat image. This constant is not a function that creates a cubemap.
  Tex2DArray = 5, --- An array of two dimensional textures. Do not treat it as the same type as a Lua table containing multiple resource references.
  CubeArray = 6 --- An array of cubemaps. Distinguish it from a single Cube. Registering the enum does not guarantee that every platform supports creating this asset.
}

---@enum sg.RigidbodyConstraints @These flags indicate which movement and rotation axes to restrict in the physics simulation. Position restrictions use world axes; rotation restrictions use the inertia reference frame. Do not assume the latter always matches the Transform's local rotation axes.
sg.RigidbodyConstraints = {
  None = 0, --- Applies no axis restrictions from this flag.
  FreezePositionX = 2, --- Restricts movement along the world X axis.
  FreezePositionY = 4, --- Restricts movement along the world Y axis.
  FreezePositionZ = 8, --- Restricts movement along the world Z axis.
  FreezeRotationX = 16, --- Restricts rotation around the X axis of the inertia reference frame.
  FreezeRotationY = 32, --- Restricts rotation around the Y axis of the inertia reference frame.
  FreezeRotationZ = 64, --- Restricts rotation around the Z axis of the inertia reference frame.
  FreezePosition = 14, --- Restricts movement along all world X, Y, and Z axes.
  FreezeRotation = 112, --- Restricts all three rotation axes.
  FreezeAll = 126 --- Restricts both position movement and rotation.
}

---@enum sg.Space @Selects which coordinate reference is used to interpret a vector in Transform movement and rotation APIs. Even with the same vector components, the results can differ if the object is rotated.
sg.Space = {
  World = 0, --- Transforms relative to the world coordinate system.
  Self = 1 --- Transforms relative to the target's own coordinate system.
}

---@enum sg.SpritePackingMode @Represents the packing shape used by Sprite Packer. It differs from the Sprite's actual on-screen rotation or Texture filtering. Check the Sprite query contract for both whether it is packed and its packing mode.
sg.SpritePackingMode = {
  Tight = 0, --- A tightly fitted, mesh-based packing method.
  Rectangle = 1 --- Packs a rectangle cropped to the alpha region.
}

---@enum sg.SpritePackingRotation @This describes the rotation or flip when a Sprite is packed into an atlas. It does not set the transform rotation of an Entity on screen or flip a UI image.
sg.SpritePackingRotation = {
  None = 0, --- No rotation or flip during packing.
  FlipHorizontal = 1, --- A horizontal flip during packing.
  FlipVertical = 2, --- A vertical flip during packing.
  Rotate180 = 3, --- A 180 degree rotation during packing.
  Any = 15 --- A packing rotation value that is not limited to one orientation.
}

---@enum sg.SystemUIType @Represents how the SystemUIProvider family selects a source UI. System finds its source by a system preset identifier; Custom uses a UI preset connected by the creator. Reading the enum value alone does not create or display UI.
sg.SystemUIType = {
  System = 0, --- Uses the system UI source registered with the provider.
  Custom = 1 --- Uses a UI preset specified by the creator.
}

---@enum sg.TextureFormat @Distinguishes Texture2D data formats. Read Texture2D.format and compare it with named constants to interpret the current components, bit width, and compression format. The current format is read only; reading a constant or converting it with IntToEnum does not create or recompress a Texture.
sg.TextureFormat = {
  Alpha8 = 1, --- An 8-bit integer format that stores only alpha.
  ARGB4444 = 2, --- A 16-bit format that stores ARGB components at 4 bits per channel.
  RGB24 = 3, --- A 24-bit format that stores RGB components at 8 bits per channel.
  RGBA32 = 4, --- A 32-bit format that stores RGBA components at 8 bits per channel.
  ARGB32 = 5, --- A 32-bit format that stores ARGB components at 8 bits per channel.
  RGB565 = 7, --- A 16-bit RGB color format.
  R16 = 9, --- A 16-bit format that stores the R component at 16 bits per channel.
  DXT1 = 10, --- A DXT1 format that compresses color textures.
  DXT5 = 12, --- A DXT5 format that compresses color textures with alpha.
  RGBA4444 = 13, --- A 16-bit format that stores RGBA components at 4 bits per channel.
  BGRA32 = 14, --- A 32-bit format that stores BGRA components at 8 bits per channel.
  RHalf = 15, --- A format that stores the R component as a 16-bit floating point value per channel.
  RGHalf = 16, --- A format that stores RG components as 16-bit floating point values per channel.
  RGBAHalf = 17, --- A format that stores RGBA components as 16-bit floating point values per channel.
  RFloat = 18, --- A format that stores the R component as a 32-bit floating point value per channel.
  RGFloat = 19, --- A format that stores RG components as 32-bit floating point values per channel.
  RGBAFloat = 20, --- A format that stores RGBA components as 32-bit floating point values per channel.
  YUY2 = 21, --- A video texture format using the YUV color space.
  RGB9e5Float = 22, --- An HDR format with a 9-bit mantissa per RGB channel and a shared 5-bit exponent.
  BC4 = 26, --- A format that compresses the single R channel.
  BC5 = 27, --- A format that compresses the R and G channels.
  BC6H = 24, --- A format that compresses HDR color data.
  BC7 = 25, --- A high-quality color compression format.
  DXT1Crunched = 28, --- A format that adds Crunch compression to DXT1 color data to reduce storage size.
  DXT5Crunched = 29, --- A format that adds Crunch compression to DXT5 color data with alpha to reduce storage size.
  PVRTC_RGB2 = 30, --- A PVRTC format that compresses RGB data to 2 bits/pixel.
  PVRTC_RGBA2 = 31, --- A PVRTC format that compresses RGBA data to 2 bits/pixel.
  PVRTC_RGB4 = 32, --- A PVRTC format that compresses RGB data to 4 bits/pixel.
  PVRTC_RGBA4 = 33, --- A PVRTC format that compresses RGBA data to 4 bits/pixel.
  ETC_RGB4 = 34, --- An ETC format that compresses RGB color to 4 bits/pixel.
  EAC_R = 41, --- An unsigned EAC format that compresses R data to 4 bits/pixel.
  EAC_R_SIGNED = 42, --- A signed EAC format that compresses R data to 4 bits/pixel.
  EAC_RG = 43, --- An unsigned EAC format that compresses RG data to 8 bits/pixel.
  EAC_RG_SIGNED = 44, --- A signed EAC format that compresses RG data to 8 bits/pixel.
  ETC2_RGB = 45, --- An ETC2 format that compresses RGB color to 4 bits/pixel.
  ETC2_RGBA1 = 46, --- A 4 bits/pixel ETC2 format using RGB and 1-bit alpha.
  ETC2_RGBA8 = 47, --- An ETC2 format that compresses RGBA to 8 bits/pixel.
  ASTC_4x4 = 48, --- An RGB(A) ASTC format that compresses a 4×4 pixel block into 128 bits.
  ASTC_5x5 = 49, --- An RGB(A) ASTC format that compresses a 5×5 pixel block into 128 bits.
  ASTC_6x6 = 50, --- An RGB(A) ASTC format that compresses a 6×6 pixel block into 128 bits.
  ASTC_8x8 = 51, --- An RGB(A) ASTC format that compresses a 8×8 pixel block into 128 bits.
  ASTC_10x10 = 52, --- An RGB(A) ASTC format that compresses a 10×10 pixel block into 128 bits.
  ASTC_12x12 = 53, --- An RGB(A) ASTC format that compresses a 12×12 pixel block into 128 bits.
  RG16 = 62, --- A 16-bit format that stores RG components at 8 bits per channel.
  R8 = 63, --- An 8-bit format that stores the R component at 8 bits per channel.
  ETC_RGB4Crunched = 64, --- A format that adds Crunch compression to ETC color data to reduce storage size.
  ETC2_RGBA8Crunched = 65, --- A format that adds Crunch compression to ETC2 data with alpha to reduce storage size.
  ASTC_HDR_4x4 = 66, --- An RGB(A) HDR ASTC format that compresses a 4×4 pixel block into 128 bits.
  ASTC_HDR_5x5 = 67, --- An RGB(A) HDR ASTC format that compresses a 5×5 pixel block into 128 bits.
  ASTC_HDR_6x6 = 68, --- An RGB(A) HDR ASTC format that compresses a 6×6 pixel block into 128 bits.
  ASTC_HDR_8x8 = 69, --- An RGB(A) HDR ASTC format that compresses a 8×8 pixel block into 128 bits.
  ASTC_HDR_10x10 = 70, --- An RGB(A) HDR ASTC format that compresses a 10×10 pixel block into 128 bits.
  ASTC_HDR_12x12 = 71, --- An RGB(A) HDR ASTC format that compresses a 12×12 pixel block into 128 bits.
  RG32 = 72, --- A 32-bit format that stores RG components at 16 bits per channel.
  RGB48 = 73, --- A 48-bit format that stores RGB components at 16 bits per channel.
  RGBA64 = 74 --- A 64-bit format that stores RGBA components at 16 bits per channel.
}

---@enum sg.TextureWrapMode @Distinguishes how a Texture is sampled when UV coordinates leave the default range. Use it to interpret whether a pattern repeats or an edge color extends. Compare the values read from Texture's wrapMode and its per-axis wrapModeU/V/W with this enum. Named constants are read only; reading or comparing them does not create or modify a Texture.
sg.TextureWrapMode = {
  Repeat = 0, --- Repeats the texture when UV coordinates are outside the range. Use this to interpret a setting that joins patterns, such as on a floor or wall.
  Clamp = 1, --- Uses edge pixels outside the range. The edge color extends outward; distinguish this from a repeating tile.
  Mirror = 2, --- Repeats with direction reversed at each integer boundary. Unlike Repeat, which repeats in the same direction, adjacent tiles alternate direction.
  MirrorOnce = 3 --- Mirrors once, then clamps to edge pixels. This setting does not keep repeating the reflection as Mirror does.
}

---@enum sg.TMP_VertexDataUpdateFlags @These flags select which vertex arrays TextMeshProUGUI.UpdateVertexData sends to the mesh. Distinguish this from changing the string or recalculating character geometry. Including the Uv4 flag does not apply Uv4 data.
sg.TMP_VertexDataUpdateFlags = {
  None = 0, --- No vertex array copy flag is selected.
  Vertices = 1, --- A flag that sends the vertex position array to the mesh.
  Uv0 = 2, --- A flag that sends the first UV array to the mesh.
  Uv2 = 4, --- A flag that sends the second UV array to the mesh.
  Uv4 = 8, --- A flag defined for Uv4 data.
  Colors32 = 16, --- A flag that sends the vertex color array to the mesh.
  All = 255 --- A value that includes all data flag bits.
}

---@enum sg.UIDragEndReason @An enum for interpreting the reason in a UIObject drag-end event. It is separate from ButtonState.Release in input events. Confirm that the drag ended and that another UI accepted a drop through separate events.
sg.UIDragEndReason = {
  Drop = 0, --- Indicates that the drag session ended through the drop path.
  Cancel = 1 --- Indicates that the drag session was cleaned up through the cancel path.
}

---@enum sg.WorldCanvasBillboardMode @This sets the rotation range for WorldCanvas.billboardMode . It affects actual rotation when billboardEnabled is on and the current Client has a GameCamera. The display rotation is handled on the current Client.
sg.WorldCanvasBillboardMode = {
  Full = 0, --- This billboard mode includes the height difference between the camera and Canvas. It rotates relative to world up, so it does not copy camera roll directly.
  YAxisOnly = 1 --- This billboard mode faces the camera while keeping the vertical axis upright. When the camera is directly above or below the Canvas, there is no horizontal direction and rotation is not updated.
}

---@enum sg.WrapMode @This specifies how AnimationClip and AnimationCurve handle time outside their key range. It is a different enum from TextureWrapMode, which handles UV repetition and clamping. Default reads a wrap mode configured at a higher level, so do not interpret it as one fixed playback result.
sg.WrapMode = {
  Once = 1, --- Stops playback and resets time to the start upon reaching the end.
  Loop = 2, --- Repeats from the start after reaching the end.
  PingPong = 4, --- Plays back and forth between the start and end.
  Default = 0, --- Uses the default wrap mode set at a higher level.
  ClampForever = 8, --- Keeps the final frame and continues the playing state after reaching the end.
  Clamp = 1 --- An alias with the same integer value as Once in this version.
}

