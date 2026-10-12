---@meta
-- Auto Generated VGF Lua File (sg)


---@class sg
sg = class()

---@class sg.Events
sg.Events = class()

---@class sg.Rendering
sg.Rendering = class()

---@class sg.UI
sg.UI = class()

-- Auto Generated VGF Lua File (Animation)

---@class sg.Animation @Animation is a component that plays Legacy clips and stops, rewinds, or blends them by name. Distinguish it from Animator , which uses Controller states and parameters. AnimationClip is a data asset, not a player.
---@field animatePhysics boolean @Reads or changes the setting for evaluating animation in the physics loop.
---@field clip sg.AnimationClip @Reads or sets the default animation clip.
---@field cullingType sg.AnimationCullingType @Reads or changes the culling mode of the Animation component.
---@field gameEntity sg.GameEntity @
---@field isPlaying boolean @Reads whether an animation is playing on this Animation component.
---@field localBounds sg.Bounds @Reads or changes this Animation component's axis-aligned bounds in local space.
---@field name string @
---@field playAutomatically boolean @Reads or sets whether to play the default clip automatically at start.
---@field transform sg.Transform @
---@field wrapMode sg.WrapMode @Reads or sets how time outside the clip's playback range is handled.
sg.Animation = class()

-- Blends the named animation toward a target weight over a specified duration.
---@param animation string @The exact name registered on this Animation.
function sg.Animation:Blend(animation) end

-- Blends the named animation toward a target weight over a specified duration.
---@param animation string @The exact name registered on this Animation.
---@param targetWeight number @Target weight; the example uses 0.5.
function sg.Animation:Blend(animation,targetWeight) end

-- Blends the named animation toward a target weight over a specified duration.
---@param animation string @The exact name registered on this Animation.
---@param targetWeight number @Target weight; the example uses 0.5.
---@param fadeLength number @Time in seconds to blend toward the target; the example uses 0.25.
function sg.Animation:Blend(animation,targetWeight,fadeLength) end

-- Fades to the named animation over a specified duration.
---@param animation string @The exact name registered on this Animation.
function sg.Animation:CrossFade(animation) end

-- Fades to the named animation over a specified duration.
---@param animation string @The exact name registered on this Animation.
---@param fadeLength number @Fade duration in seconds; the example uses 0.25. If omitted, the default handling applies.
function sg.Animation:CrossFade(animation,fadeLength) end

-- Fades to the named animation over a specified duration.
---@param animation string @The exact name registered on this Animation.
---@param fadeLength number @Fade duration in seconds; the example uses 0.25. If omitted, the default handling applies.
---@param mode sg.PlayMode @StopSameLayer or StopAll; this is not a Loop repetition setting.
function sg.Animation:CrossFade(animation,fadeLength,mode) end

-- Checks whether the animation with the specified name is playing.
---@param name string @The exact name registered on this Animation.
---@return boolean @boolean · Whether the specified name is currently playing.
function sg.Animation:IsClipPlaying(name) end

-- Plays the default animation or a named animation without blending.
---@return boolean @boolean · Result of the playback request. It does not mean that playback on screen and remotely has both completed.
function sg.Animation:Play() end

-- Plays the default animation or a named animation without blending.
---@param mode sg.PlayMode @Required for call forms that take this argument. The no-argument and other overloads follow the signatures above. Use StopSameLayer or StopAll, not a Loop repetition setting.
---@return boolean @boolean · Result of the playback request. It does not mean that playback on screen and remotely has both completed.
function sg.Animation:Play(mode) end

-- Plays the default animation or a named animation without blending.
---@param animation string @Required for call forms that take this argument. The no-argument and other overloads follow the signatures above. Use the exact name registered on this Animation.
---@return boolean @boolean · Result of the playback request. It does not mean that playback on screen and remotely has both completed.
function sg.Animation:Play(animation) end

-- Plays the default animation or a named animation without blending.
---@param animation string @Required for call forms that take this argument. The no-argument and other overloads follow the signatures above. Use the exact name registered on this Animation.
---@param mode sg.PlayMode @Required for call forms that take this argument. The no-argument and other overloads follow the signatures above. Use StopSameLayer or StopAll, not a Loop repetition setting.
---@return boolean @boolean · Result of the playback request. It does not mean that playback on screen and remotely has both completed.
function sg.Animation:Play(animation,mode) end

-- Rewinds the animation's playback position to the beginning.
function sg.Animation:Rewind() end

-- Rewinds the animation's playback position to the beginning.
---@param name string @The exact name registered on this Animation.
function sg.Animation:Rewind(name) end

-- Stops animation played by this component and rewinds to the beginning.
function sg.Animation:Stop() end

-- Stops animation played by this component and rewinds to the beginning.
---@param name string @The exact name registered on this Animation.
function sg.Animation:Stop(name) end

-- Applies the specified layer number locally to the Animation Component.
---@param layer integer @The layer number to apply to the target Animation Component.
function sg.Animation:SyncLayer(layer) end



-- Auto Generated VGF Lua File (AnimationClip)

---@class sg.AnimationClip @AnimationClip is an asset containing animation data such as keyframes and events. It differs from Animation and Animator components that control playback in a Scene. Use it to inspect clip duration or classify Legacy input, Humanoid curves, and root-related curves.
---@field empty boolean @Check whether the clip contains neither animation curves nor events.
---@field frameRate number @Read the source frame rate used to sample keyframes.
---@field hasGenericRootTransform boolean @Check whether the root Transform has animation.
---@field hasMotionCurves boolean @Check whether the clip has Root Motion curves.
---@field hasMotionFloatCurves boolean @Check whether the clip includes Editor curves for Root Motion.
---@field hasRootCurves boolean @Check whether the clip has root curves.
---@field humanMotion boolean @Check whether the clip includes curves that drive a Humanoid rig.
---@field legacy boolean @Check whether the clip is for a Legacy Animation component.
---@field length number @Read the clip's playback duration in seconds.
---@field localBounds sg.Bounds @Read axis-aligned bounds calculated in the local space of the Animation component using the clip.
---@field wrapMode sg.WrapMode @Read the clip's default wrap mode for Legacy animation states.
sg.AnimationClip = class()



-- Auto Generated VGF Lua File (AnimationEvent)

---@class sg.AnimationEvent @AnimationEvent is a value used to read an animation event that occurs during playback in Lua. It is neither an editing tool for creating events nor a subscription channel. Read its string, float, and integer inputs in the event function to distinguish effect types or processing values.
---@field floatParameter number @Reads the float input of the animation event that occurred.
---@field intParameter integer @Reads the integer input of the animation event that occurred.
---@field stringPayload string @Reads the remainder of the animation event string after separating the Lua function name.
sg.AnimationEvent = class()



-- Auto Generated VGF Lua File (Animator)

---@class sg.Animator @Animator controls animation evaluation using Controller parameters, layers, and states. AnimationClip is a data asset; Animator is the Component that evaluates those data with state transitions. Distinguish its names and input contract from the Figure Animation Key API and the Legacy Animation Component.
---@field angularVelocity sg.Vector3 @Reads the Avatar angular velocity from the last evaluated frame.
---@field applyRootMotion boolean @Reads the Animator's Root Motion application setting.
---@field bodyPosition sg.Vector3 @Reads the world position of the body's center of mass.
---@field bodyRotation sg.Quaternion @Reads the world rotation of the body's center of mass.
---@field deltaPosition sg.Vector3 @Reads the Avatar position delta from the last evaluated frame.
---@field deltaRotation sg.Quaternion @Reads the Avatar rotation delta from the last evaluated frame.
---@field enabled boolean @Reads or changes whether the Animator Component updates.
---@field fireEvents boolean @Reads or sets whether the Animator sends AnimationEvents.
---@field gameEntity sg.GameEntity @
---@field gravityWeight number @Reads the gravity weight based on the currently playing animation.
---@field hasRootMotion boolean @Reads whether the current rig has Root Motion.
---@field hasTransformHierarchy boolean @Reads whether the current object has a Transform hierarchy.
---@field humanScale number @Reads the scale ratio of a Humanoid Avatar.
---@field isHuman boolean @Reads whether the Animator's current rig is Humanoid.
---@field isInitialized boolean @Checks whether the Animator initialized successfully.
---@field isMatchingTarget boolean @Reads whether automatic target matching is in progress.
---@field isOptimizable boolean @Reads whether the current rig's Transform hierarchy can be optimized by the rig optimization feature.
---@field layerCount integer @Reads the number of layers in the connected Controller.
---@field name string @
---@field rootPosition sg.Vector3 @Reads the root position of the object that owns the Animator.
---@field rootRotation sg.Quaternion @Reads the root rotation of the object that owns the Animator.
---@field speed number @Reads or changes the playback speed multiplier for the whole Animator.
---@field stabilizeFeet boolean @Reads the automatic foot stabilization setting during transitions and blending.
---@field targetPosition sg.Vector3 @Reads the position of the target specified by SetTarget.
---@field targetRotation sg.Quaternion @Reads the rotation of the target specified by SetTarget.
---@field transform sg.Transform @
---@field updateMode sg.AnimatorUpdateMode @Reads which timing and update mode evaluates the Animator.
---@field velocity sg.Vector3 @Reads the Avatar movement velocity from the last evaluated frame.
sg.Animator = class()

-- Reads the current value of a Bool parameter by name.
---@param parameterName string @The exact Bool name IsBroken in the supplied input.
---@return boolean @boolean · The current value of that Bool parameter.
function sg.Animator:GetBool(parameterName) end

-- Returns the current Animator state information for the specified layer.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@return sg.AnimatorStateInfo @AnimatorStateInfo · The actual value. Its detailed Lua field and method access contract is being completed.
function sg.Animator:GetCurrentAnimatorStateInfo(layerIndex) end

-- Reads the current value of the specified Integer parameter.
---@param parameterName string @Used by the name overload. Use an exact parameter name from the same Controller. The name and type must both match.
---@return integer @integer · The specified Integer parameter value. Do not treat an invalid name or type as a normal 0.
function sg.Animator:GetInteger(parameterName) end

-- Reads the current value of the specified Integer parameter.
---@param parameterId integer @Used by the id overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
---@return integer @integer · The specified Integer parameter value. Do not treat an invalid name or type as a normal 0.
function sg.Animator:GetInteger(parameterId) end

-- Finds the index for a layer name.
---@param layerName string @The exact Controller layer name.
---@return integer @integer · The index of the found layer. Check its range before use.
function sg.Animator:GetLayerIndex(layerName) end

-- Reads a Controller layer name by layer index.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@return string @string · The layer name.
function sg.Animator:GetLayerName(layerIndex) end

-- Reads the current weight of the specified layer.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@return number @number · The current weight of that layer.
function sg.Animator:GetLayerWeight(layerIndex) end

-- Returns information for the next Animator state in a transition on the specified layer.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@return sg.AnimatorStateInfo @AnimatorStateInfo · The actual next-state value. Detailed Lua access and a transition exercise are being completed.
function sg.Animator:GetNextAnimatorStateInfo(layerIndex) end

-- Checks whether the specified layer contains a state matching a state hash.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@param stateNameHash integer @The full state path converted with StringToHash.
---@return boolean @boolean · Whether the state exists on that layer.
function sg.Animator:HasState(layerIndex,stateNameHash) end

-- Checks whether the specified layer is in a state transition.
---@param layerIndex integer @A zero-based layer index. It must be less than layerCount.
---@return boolean @boolean · Whether the specified layer is currently transitioning.
function sg.Animator:IsInTransition(layerIndex) end

-- Checks whether the specified parameter is controlled by a curve.
---@param parameterName string @Used by the name overload. Use an exact parameter name from the same Controller. The name and type must both match.
---@return boolean @boolean · Whether a curve controls the parameter.
function sg.Animator:IsParameterControlledByCurve(parameterName) end

-- Checks whether the specified parameter is controlled by a curve.
---@param parameterId integer @Used by the id overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
---@return boolean @boolean · Whether a curve controls the parameter.
function sg.Animator:IsParameterControlledByCurve(parameterId) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateName string @The exact state name or path used by the string stateName overload.
---@param layer integer @Target layer index. The explicit index in the exercise is 0.
function sg.Animator:Play(stateName,layer) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateName string @The exact state name or path used by the string stateName overload.
function sg.Animator:Play(stateName) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateName string @The exact state name or path used by the string stateName overload.
---@param layer integer @Target layer index. The explicit index in the exercise is 0.
---@param normalizedTime number @Normalized starting position; 0 is the beginning. Omission uses the default behavior.
function sg.Animator:Play(stateName,layer,normalizedTime) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateNameHash integer @Used by the integer stateNameHash overload. The hash of a state name or path obtained with sg.Animator.StringToHash.
---@param layer integer @Target layer index. The explicit index in the exercise is 0.
---@param normalizedTime number @Normalized starting position; 0 is the beginning. Omission uses the default behavior.
function sg.Animator:Play(stateNameHash,layer,normalizedTime) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateNameHash integer @Used by the integer stateNameHash overload. The hash of a state name or path obtained with sg.Animator.StringToHash.
---@param layer integer @Target layer index. The explicit index in the exercise is 0.
function sg.Animator:Play(stateNameHash,layer) end

-- Requests playback of a specified state in the Animator Controller.
---@param stateNameHash integer @Used by the integer stateNameHash overload. The hash of a state name or path obtained with sg.Animator.StringToHash.
function sg.Animator:Play(stateNameHash) end

-- Resets the specified Trigger on the current local Animator.
---@param parameterName string @Used by the name overload. Use an exact parameter name from the same Controller. The name and type must both match.
function sg.Animator:ResetTrigger(parameterName) end

-- Resets the specified Trigger on the current local Animator.
---@param parameterId integer @Used by the id overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
function sg.Animator:ResetTrigger(parameterId) end

-- Sets a Bool parameter by name or ID.
---@param parameterName string @Used by the name overload. Use an exact parameter name from the same Controller. The name and type must both match.
---@param value boolean @true or false.
function sg.Animator:SetBool(parameterName,value) end

-- Sets a Bool parameter by name or ID.
---@param parameterId integer @Used by the id overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
---@param value boolean @true or false.
function sg.Animator:SetBool(parameterId,value) end

-- Sets a numeric value on a Float parameter.
---@param parameterName string @Used by the parameterName overload. Use an exact parameter name from the same Controller. The name and type must both match.
---@param value number @The value to store in the Float parameter.
function sg.Animator:SetFloat(parameterName,value) end

-- Sets a numeric value on a Float parameter.
---@param parameterId integer @Used by the parameterId overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
---@param value number @The value to store in the Float parameter.
function sg.Animator:SetFloat(parameterId,value) end

-- Sets an integer value on an Integer parameter.
---@param parameterName string @Used by the parameterName overload. Use an exact parameter name from the same Controller. The name and type must both match.
---@param value integer @The integer state value defined in the Controller.
function sg.Animator:SetInteger(parameterName,value) end

-- Sets an integer value on an Integer parameter.
---@param parameterId integer @Used by the parameterId overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
---@param value integer @The integer state value defined in the Controller.
function sg.Animator:SetInteger(parameterId,value) end

-- Activates a Trigger parameter for a Controller transition condition.
---@param parameterName string @Used by the name overload. Use an exact parameter name from the same Controller. The name and type must both match.
function sg.Animator:SetTrigger(parameterName) end

-- Activates a Trigger parameter for a Controller transition condition.
---@param parameterId integer @Used by the id overload. Use the ID obtained with sg.Animator.StringToHash for an exact parameter name in the same Controller. The name and type must both match.
function sg.Animator:SetTrigger(parameterId) end

-- Creates a string hash for identifying a parameter or state.
---@param name string @The exact parameter name or full state path.
---@return integer @integer · The Animator hash ID. This does not guarantee that the name exists or that every distinct string has a unique hash.
function sg.Animator.StringToHash(name) end



-- Auto Generated VGF Lua File (ArgsData)

---@class sg.ArgsData @ArgsData is a container for an ordered array of values. It does not declare events, transmit data over the network, or save data by itself. If a target API requires separate arguments, wrapping them in one ArgsData does not make an equivalent call. Follow that API's argument contract.
---@field args any[] @Reads the stored object array or replaces the whole array.
sg.ArgsData = class()

-- constructor ()
---@return sg.ArgsData
---@overload fun():sg.ArgsData
-- constructor (any[])
---@param args any[] @Reads the stored object array or replaces the whole array.
---@return sg.ArgsData
---@overload fun(args:any[]):sg.ArgsData
function sg.ArgsData.New(args) end



-- Auto Generated VGF Lua File (Assembly)

---@class sg.Assembly @Assembly manages multiple Pieces as one assembly. Configure each piece's shape and Collider on the Piece; manage the entire assembly's position, rotation, physics, and main piece on the Assembly. Assign an actual Scene Assembly to an Inspector WorldEntity reference, then verify it with CastByType. This type does not create a Scene object by calling a public new constructor.
---@field activeSelf boolean @
---@field angularVelocity sg.Vector3 @Reads angular velocity or sets it on the server.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @Reads or sets the object's world rotation as Euler angles.
---@field forward sg.Vector3 @Reads or sets the object's forward axis as a world direction.
---@field hasPhysics boolean @Checks whether the Assembly root has an actual Rigidbody.
---@field layer string @
---@field localEulerAngles sg.Vector3 @Reads or sets local rotation relative to the parent as Euler angles.
---@field localPosition sg.Vector3 @Reads or sets the object's local position relative to its parent.
---@field localRotation sg.Quaternion @Reads or sets local rotation relative to the parent as a Quaternion.
---@field localScale sg.Vector3 @Reads or sets the object's local scale.
---@field lossyScale sg.Vector3 @Reads the object's world scale with its parent's influence.
---@field mainPiece sg.Piece @Reads the Assembly's current main Piece.
---@field mass number @Reads the existing Rigidbody's mass or sets it on the server.
---@field name string @
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @Subscribes to changes in the Assembly's main Piece reference.
---@field OnPieceAdded sg.Events.PieceEvent @Subscribes to changes when a registered Piece is added to the Assembly.
---@field OnPieceRemoved sg.Events.PieceEvent @Subscribes to changes when a Piece leaves the Assembly's registration list.
---@field parent sg.GameEntity @
---@field pieces sg.Piece[] @Reads the Pieces currently registered with the Assembly.
---@field position sg.Vector3 @Reads or sets the world position of the object's origin.
---@field right sg.Vector3 @Reads or sets the object's right axis as a world direction.
---@field rotation sg.Quaternion @Reads or sets the object's world rotation as a Quaternion.
---@field tags string[] @
---@field up sg.Vector3 @Reads or sets the object's up axis as a world direction.
---@field useGravity boolean @Reads whether the existing Rigidbody uses gravity or sets it on the server.
---@field velocity sg.Vector3 @Reads world-space linear velocity or sets it on the server.
sg.Assembly = class()

-- Applies world-axis force to the existing Rigidbody on the server. The vector is in world axes; it is neither a displacement to add to the current position nor a destination. forceMode must be passed. This Assembly function has no Lua overload that omits the mode. The effect accumulates at call time and applies in the next physics simulation, so a log immediately after the call does not prove that movement has completed.
---@param force sg.Vector3 @Force input in world axes.
---@param forceMode sg.ForceMode @Specifies Force, Acceleration, Impulse, or VelocityChange as the application mode.
function sg.Assembly:AddForce(force,forceMode) end

-- Applies world-axis torque to the existing Rigidbody on the server. The vector is in world axes. Torque creates a rotational effect; it does not directly specify target Euler angles or a direction. forceMode must be passed. This Assembly function has no Lua overload that omits the mode. The effect accumulates at call time and applies in the next physics simulation, so a log immediately after the call does not prove that movement has completed.
---@param torque sg.Vector3 @Torque input in world axes.
---@param forceMode sg.ForceMode @Specifies Force, Acceleration, Impulse, or VelocityChange as the application mode.
function sg.Assembly:AddTorque(torque,forceMode) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Assembly:CastByType(type) end

-- Sets the existing Rigidbody's linear and angular velocities to 0 on the server. It does not change position or rotation. This call zeros current velocity; it is not a locked state that continually prevents subsequent gravity, force, or collisions.
function sg.Assembly:ClearVelocity() end

-- 
function sg.Assembly:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Assembly:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Assembly:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Assembly:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Assembly:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Assembly:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Assembly:GetChildren() end

-- Returns the first registered Piece whose Piece.name exactly matches the input string. This is not a path search or type filter. If multiple Pieces have the same name, it does not return all of them, so use distinct names within the composition to identify a particular Piece. Returns nil when there is no match.
---@param pieceName string @Exact name of a registered Piece.
---@return sg.Piece @A Piece or nil.
function sg.Assembly:GetPiece(pieceName) end

-- Uses the same exact name comparison as GetPiece and returns only whether a match exists. Use GetPiece if you need an object reference. This function does not check whether a Piece is inactive or has a Collider or Mesh.
---@param pieceName string @Exact name of a registered Piece.
---@return boolean @A boolean.
function sg.Assembly:HasPiece(pieceName) end

-- 
---@param tag string @
---@return boolean @
function sg.Assembly:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:InverseTransformVector(vector) end

-- Rotates the object so its forward direction faces the specified world position.
---@param targetPosition sg.Vector3 @World position to face. Use a point that does not coincide with the object itself.
function sg.Assembly:LookAt(targetPosition) end

-- Adds an Euler rotation around local axes to the current rotation.
---@param eulerAngles sg.Vector3 @Euler rotation to add around local axes, in degrees.
function sg.Assembly:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Assembly:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Assembly:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Assembly:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Assembly:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Assembly:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets world position and Quaternion rotation together.
---@param position sg.Vector3 @World position to set.
---@param rotation sg.Quaternion @World rotation to set.
function sg.Assembly:SetTransform(position,rotation) end

-- 
function sg.Assembly:SyncTransform() end

-- Specifying only position preserves the current rotation; specifying rotation applies both values. This call does not specify movement time or interpolation. If an actual Rigidbody exists, it immediately aligns physics position and rotation and zeros linear and angular velocities. Even without a Rigidbody, an Assembly that meets the server, network, and movable conditions can be placed.
---@param position sg.Vector3 @Target world position.
---@return boolean @A boolean. The implementation returns false if execution is not on the server, the hierarchy is not Networked, or spatial changes are unsupported. On a Client, the server-only call itself may be rejected, so do not use it as a check that returns false. Invalid references or wrong argument types are separate errors.
function sg.Assembly:Teleport(position) end

-- Specifying only position preserves the current rotation; specifying rotation applies both values. This call does not specify movement time or interpolation. If an actual Rigidbody exists, it immediately aligns physics position and rotation and zeros linear and angular velocities. Even without a Rigidbody, an Assembly that meets the server, network, and movable conditions can be placed.
---@param position sg.Vector3 @Target world position.
---@param rotation sg.Quaternion @Target world rotation for the second overload. Omit it to preserve the current rotation.
---@return boolean @A boolean. The implementation returns false if execution is not on the server, the hierarchy is not Networked, or spatial changes are unsupported. On a Client, the server-only call itself may be rejected, so do not use it as a check that returns false. Invalid references or wrong argument types are separate errors.
function sg.Assembly:Teleport(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Assembly:TransformVector(vector) end

-- Moves the object by a world-space displacement.
---@param delta sg.Vector3 @World-space displacement.
function sg.Assembly:Translate(delta) end



-- Auto Generated VGF Lua File (AudioClip)

---@class sg.AudioClip @Read the clip's duration and sample information, imported load settings, and current audio-data load state. Assign an actual AudioClip to __EX_VARIABLE__.asset.audioClip() in the Inspector. Do not call an AudioClip constructor in Lua or pass a WAV path string as a substitute for a clip.
---@field ambisonic boolean @Read the AudioClip's Ambisonic setting.
---@field channels integer @Read the number of audio channels stored in the clip.
---@field frequency integer @Read sample frequency in Hz.
---@field length number @Read clip duration in seconds.
---@field loadInBackground boolean @Check whether audio data is configured to load in the background.
---@field loadState sg.AudioDataLoadState @Read the current load state of this clip's audio data.
---@field loadType sg.AudioClipLoadType @Read how the clip's audio data is loaded.
---@field preloadAudioData boolean @Check whether audio data is configured to preload when the clip asset loads.
---@field samples integer @Read duration along the time axis as a sample count.
sg.AudioClip = class()



-- Auto Generated VGF Lua File (AudioSource)

---@class sg.AudioSource @AudioSource is the component that actually plays an AudioClip. Distinguish the clip's data and length from AudioSource playback state. Use this type to keep a source on an object and control its clip, volume, looping, and pause directly. For background audio and sound effects that need channel management, compare the service route in the SoundService guide .
---@field clip sg.AudioClip @Reads or sets the AudioClip used for default playback.
---@field gameEntity sg.GameEntity @
---@field isPlaying boolean @Reads whether this AudioSource is currently playing audio.
---@field loop boolean @Reads or sets whether the default AudioClip repeats.
---@field maxDistance number @Sets the distance at which audio becomes silent or further attenuation stops, depending on rolloff settings.
---@field minDistance number @Sets the minimum distance inside which volume no longer increases for 3D attenuation.
---@field mute boolean @Mutes or unmutes the AudioSource.
---@field name string @
---@field pitch number @Reads or sets the playback pitch.
---@field transform sg.Transform @
---@field volume number @Reads or sets AudioSource's base volume before master volume is applied.
sg.AudioSource = class()

-- Pauses current playback on this AudioSource.
function sg.AudioSource:Pause() end

-- Plays the attached default clip.
function sg.AudioSource:Play() end

-- Plays the attached default clip.
---@param delay integer @Legacy sample-based delay; 44100 means one second. Use PlayDelayed(seconds) in new code.
function sg.AudioSource:Play(delay) end

-- Starts playback of the default clip after a delay in seconds.
---@param delay number @Delay in seconds; the example uses 0.5.
function sg.AudioSource:PlayDelayed(delay) end

-- Plays the supplied AudioClip as a one-shot sound.
---@param clip sg.AudioClip @A registered, non-nil sound; the example uses sound-probe.
function sg.AudioSource:PlayOneShot(clip) end

-- Plays the supplied AudioClip as a one-shot sound.
---@param clip sg.AudioClip @A registered, non-nil sound; the example uses sound-probe.
---@param volumeScale number @Defaults to 1. The example uses 0.5 as a multiplier on volume. The component clamps negative values to 0; values above 1 risk clipping.
function sg.AudioSource:PlayOneShot(clip,volumeScale) end

-- Stops playback on this AudioSource.
function sg.AudioSource:Stop() end

-- Resumes playback that was paused.
function sg.AudioSource:UnPause() end



-- Auto Generated VGF Lua File (Behaviour)

---@class sg.Behaviour @Behaviour is a common base type for Components that provide behavior. Do not create it directly from Lua or add it in the Editor under this name; use a reference to a concrete Component.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field transform sg.Transform @
sg.Behaviour = class()



-- Auto Generated VGF Lua File (BoxCollider)

---@class sg.BoxCollider @BoxCollider is a box-shaped collision volume. Use it for walls, floors, boxes, and other regions with straight faces. A Collider does not create a visible Mesh; distinguish it from Rigidbody force and mass settings.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @Sets the Box center in the object's local space.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field sharedMaterial sg.PhysicMaterial @
---@field size sg.Vector3 @Sets the Box's full width, height, and depth in local space.
---@field transform sg.Transform @
sg.BoxCollider = class()

-- 
---@param point sg.Vector3 @
---@return sg.Vector3 @
function sg.BoxCollider:ClosestPoint(point) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.BoxCollider:ClosestPointOnBounds(position) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.RaycastHit @
function sg.BoxCollider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (BubblyzService)

---@class sg.BubblyzService @Get the current Room service from ServiceApi.bubblyzService . Use the Client hotkey guide and cursor confinement options to decide how the game displays guidance. Both values are read only; assigning to them does not change the app options.
---@field cursorConfineEnabled boolean @Reads the Client cursor confinement option.
---@field keyGuideEnabled boolean @Reads the Client hotkey guide option.
---@field OnPropertyChanged sg.Events.EventString @Passes the changed property name when a Client option value changes.
sg.BubblyzService = class()



-- Auto Generated VGF Lua File (Buff)

---@class sg.Buff @Provides an effect ID and lifetime events for a Character. Buff itself does not automatically change movement speed or size. The actual effect Script determines what to do when the Buff is added, removed, frozen, or resumed. Do not use it as a regular model whose Transform should be moved.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field id string @Reads the effect ID in the Buff profile.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field OnAdded sg.Events.CharacterBuffEvent @Receives Character and Buff when the Buff addition procedure notifies.
---@field OnBeforeAdded sg.Events.CharacterBuffEvent @Receives Character and Buff before the final decision to apply a Buff.
---@field OnBeforeRemoved sg.Events.CharacterBuffEvent @Receives notification before the Buff list is changed during normal removal.
---@field OnFrozen sg.Events.CharacterBuffEvent @Receives notification when a SnapshotFreeze Buff is stored.
---@field OnRemoved sg.Events.CharacterBuffEvent @Receives Character and Buff during the Buff removal procedure.
---@field OnResumed sg.Events.CharacterBuffEvent @Receives notification when a stored Buff resumes on a new Character.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.Buff = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Buff:CastByType(type) end

-- 
function sg.Buff:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Buff:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Buff:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Buff:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Buff:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Buff:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Buff:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.Buff:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Buff:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Buff:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Buff:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Buff:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Buff:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Buff:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Buff:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Buff:SetTransform(position,rotation) end

-- 
function sg.Buff:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Buff:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.Buff:Translate(delta) end



-- Auto Generated VGF Lua File (Camera)

---@class sg.Camera @Camera is a Component that provides screen, viewport, and world coordinate conversions and camera settings. GameCamera and SecondaryCamera are separate Entities; consult their respective API pages.
---@field farClipPlane number @Reads or sets the distance to the camera's far clipping plane in world units.
---@field fieldOfView number @Reads or sets the camera's vertical field of view in degrees.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field nearClipPlane number @Reads or sets the distance to the camera's near clipping plane in world units.
---@field pixelHeight integer @Reads the height of the camera viewport in pixels.
---@field pixelWidth integer @Reads the width of the camera viewport in pixels.
---@field transform sg.Transform @
sg.Camera = class()

-- Creates a world Ray through a screen pixel position.
---@param screenPosition sg.Vector3 @The x/y coordinates are screen pixel positions, and input z is ignored. The returned Ray starts at the camera's near plane. It does not test for collisions or return a hit object.
---@return sg.Ray @Returns one Ray whose origin and direction are expressed in world coordinates. The function does not return a success boolean and a result as two values.
function sg.Camera:ScreenPointToRay(screenPosition) end

-- Converts screen pixel coordinates to normalized coordinates in the camera viewport.
---@param position sg.Vector3 @This conversion changes the representation of x/y. It differs from ScreenToWorldPoint, which converts to an object's world position. The z value carries depth from the camera.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:ScreenToViewportPoint(position) end

-- Converts a screen pixel position and depth from the camera to a world position.
---@param position sg.Vector3 @A screen x/y position alone does not determine a world point, so supply depth in z. This z is not a world Z-axis coordinate. Positions outside the screen can also be converted, and no collision surface is found automatically.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:ScreenToWorldPoint(position) end

-- Creates a world Ray through a normalized viewport position.
---@param viewportPosition sg.Vector3 @The x/y coordinates are normalized positions in the camera area, whose center is 0.5,0.5. Input z is ignored, and the Ray starts at the near plane. A Physics check requires a separate call.
---@return sg.Ray @Returns one Ray whose origin and direction are expressed in world coordinates. The function does not return a success boolean and a result as two values.
function sg.Camera:ViewportPointToRay(viewportPosition) end

-- Converts normalized viewport coordinates to screen pixel coordinates.
---@param position sg.Vector3 @0,0 is the lower left of the camera viewport; 1,1 is the upper right. Do not always assume that the screen pixel origin and viewport position coincide. The z value is depth from the camera.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:ViewportToScreenPoint(position) end

-- Converts a normalized viewport position and depth to a world position.
---@param position sg.Vector3 @The x/y coordinates range from 0 to 1 relative to the camera area, and z is distance from the camera. Do not use a pixel count such as 1920 as a normalized coordinate. The result is not guaranteed to lie on an obstacle surface.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:ViewportToWorldPoint(position) end

-- Converts a world position to screen pixel coordinates and camera depth.
---@param position sg.Vector3 @The returned x/y values are screen pixels, and z is distance from the camera. Points behind the camera or outside the screen can also be returned. Receiving a result does not establish actual visibility or lack of occlusion.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:WorldToScreenPoint(position) end

-- Converts a world position to normalized coordinates and depth in the camera viewport.
---@param position sg.Vector3 @x/y between 0 and 1 indicates a position within the camera area, but does not show whether another shape occludes the object. Check z and screen bounds together; do not treat coordinate conversion alone as a visibility test.
---@return sg.Vector3 @Returns one Vector3; the meaning of x/y/z follows the input and output spaces described above. The function does not return a success boolean and a result as two values.
function sg.Camera:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (CameraCaptureHandle)

---@class sg.CameraCaptureHandle @Request identity token returned by GameCamera.CaptureAsync or SecondaryCamera.CaptureAsync . It is neither the image nor a success result. A request that fails size, camera, or rendering-environment checks can still return a handle, so the return value alone does not establish capture success.
sg.CameraCaptureHandle = class()



-- Auto Generated VGF Lua File (CameraController)

---@class sg.CameraController @CameraController provides a composition for the GameCamera that outputs the screen. When there are several compositions, priority affects selection. Read IsLive to check the current selection state. Perform camera operations in a ClientScript.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field IsLive boolean @Reads the controller's most recent active-composition judgment.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field priority integer @Reads or sets priority for selecting a camera composition.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.CameraController = class()

-- Sets Follow and Look At to the same target.
---@param target sg.WorldEntity @Assigns the target to both Follow and Look At references. Passing nil clears those target references.
function sg.CameraController:ApplyCameraTarget(target) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.CameraController:CastByType(type) end

-- 
function sg.CameraController:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.CameraController:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.CameraController:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.CameraController:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.CameraController:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.CameraController:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.CameraController:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.CameraController:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.CameraController:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.CameraController:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.CameraController:SetActive(active) end

-- Sets only the Follow target for position tracking.
---@param target sg.WorldEntity @Assigns the target to the Follow reference. Passing nil clears that target reference.
function sg.CameraController:SetFollowTarget(target) end

-- Sets only the Look At target for camera direction.
---@param target sg.WorldEntity @Assigns the target to the Look At reference. Passing nil clears that target reference.
function sg.CameraController:SetLookAtTarget(target) end

-- 
---@param gameEntity sg.GameEntity @
function sg.CameraController:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.CameraController:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.CameraController:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.CameraController:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.CameraController:SetTransform(position,rotation) end

-- 
function sg.CameraController:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.CameraController:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.CameraController:Translate(delta) end



-- Auto Generated VGF Lua File (CameraService)

---@class sg.CameraService @Use this service to get an output camera, find registered Controllers, or switch between first person, third person, top view, and free camera modes. GameCamera produces the screen output, while CameraController provides the composition. The service returns these two kinds of references separately.
sg.CameraService = class()

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@param cameraName string @
---@return sg.CameraController @
function sg.CameraService:FindCameraController(cameraName) end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@return sg.CameraController[] @
function sg.CameraService:GetCameraControllers() end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@return string @
function sg.CameraService:GetCameraMode() end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@return sg.GameCamera @
function sg.CameraService:GetGameCamera() end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@return sg.CameraController @
function sg.CameraService:GetLiveCameraController() end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@return sg.GameCamera @
function sg.CameraService:GetMainCamera() end

-- Use CameraService from ServiceApi.cameraService inside ClientScript lifetime functions. Screen state and Controller registration belong to each Client. Do not interpret a value queried on the Server as another Client's screen state.
---@param mode string @
---@return boolean @
function sg.CameraService:SetCameraMode(mode) end



-- Auto Generated VGF Lua File (Canvas)

---@class sg.Canvas @This reference checks the Canvas component's current state. ScreenCanvas and WorldCanvas are creator objects containing a Canvas; this type is the component inside them. Connect the Canvas component through a Script's component.canvas field. Do not construct this type in Lua as a replacement for a Canvas object.
---@field canvasRect sg.Rect @Reads the Canvas RectTransform's local rectangle.
---@field gameEntity sg.GameEntity @
---@field isRootCanvas boolean @Checks whether the current Canvas is a root Canvas.
---@field name string @
---@field pixelRect sg.Rect @Reads the Canvas rendering area as a pixel rectangle.
---@field planeDistance number @Reads the distance at which the Canvas is generated from the camera.
---@field renderingDisplaySize sg.Vector2 @Reads the Canvas display size for its render mode and target display.
---@field scaleFactor number @Reads or changes the scale setting of a Screen Space Canvas.
---@field transform sg.Transform @
sg.Canvas = class()



-- Auto Generated VGF Lua File (CapsuleCollider)

---@class sg.CapsuleCollider @CapsuleCollider is a capsule-shaped collision volume. Use it to represent an elongated rounded body with a simple collision shape. It does not add Character movement or ground-contact control. A Collider does not create a visible Mesh, and is distinct from Rigidbody force and mass settings.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @Sets the capsule center in the object's local space.
---@field direction integer @Selects the local axis along which the capsule extends.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field height number @Sets the capsule's total height, including both hemispheres.
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field radius number @Sets the radius of the capsule's cross-section.
---@field sharedMaterial sg.PhysicMaterial @
---@field transform sg.Transform @
sg.CapsuleCollider = class()

-- 
---@param point sg.Vector3 @
---@return sg.Vector3 @
function sg.CapsuleCollider:ClosestPoint(point) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.CapsuleCollider:ClosestPointOnBounds(position) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.RaycastHit @
function sg.CapsuleCollider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (Character)

---@class sg.Character @A Character is an object with appearance, movement, and state in the world. Its Main Piece provides the model and Animator. Creating only a Character through the default creation menu does not automatically prepare a Figure appearance. First prepare creation and appearance binding in the Character Guide .
---@field accelerationTime number @Reads or changes on the server the time setting for acceleration to the target movement speed.
---@field activeSelf boolean @
---@field angularVelocity sg.Vector3 @
---@field animator sg.Animator @Gets the Animator reference provided by the Character's Main Piece.
---@field childCount integer @
---@field customProperties sg.CustomProperties @Gets the Character's custom-property container reference.
---@field dashForceScale number @Reads or changes on the server the force scale for the directional component applied to another object by a dash collision.
---@field eulerAngles sg.Vector3 @
---@field externalForceScale number @Reads or changes on the server the scale for specific external-force paths received by the Character.
---@field fallenGravityAcceleration number @Reads the reference acceleration magnitude used for the Character's pure fall calculation.
---@field forward sg.Vector3 @
---@field friction number @Reads or changes on the server the ground physics friction setting.
---@field hasPhysics boolean @
---@field health number @Reads or changes the Character's current health on the server.
---@field isAppearanceReady boolean @Reads whether the Character's initial appearance preparation path is complete.
---@field isDashing boolean @Reads whether a dash phase is in progress.
---@field isDead boolean @Reads whether the Character is in the Dead state.
---@field isDown boolean @Reads whether the torso is tilted and lying on the ground.
---@field isFalling boolean @Checks the Fall state outside the jump flag.
---@field isJumping boolean @Reads the jump action's in-progress flag.
---@field isKnockedDown boolean @Reads whether knockback or getting up is in progress.
---@field isLanding boolean @Reads whether the current Character state is Landed.
---@field IsModelVisible boolean @Reads whether the Character's model hiding setting is off.
---@field isNpc boolean @Reads whether the Character is currently classified as an NPC.
---@field isRunning boolean @Reads whether the Character's current state is Run.
---@field isWalking boolean @Checks walk mode and the Walk range of movement animation input.
---@field jumpMaxHeight number @Reads or changes on the server the height setting used for jump calculations.
---@field jumpMaxTime number @Reads or changes on the server the jump ascent time at the reference height.
---@field lastPlayerSpawnPoint sg.PlayerSpawnPoint @Reads the last Spawn Point reference copied to the Character.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field mainPiece sg.Piece @
---@field mass number @
---@field maxFallSpeed number @Reads or changes the Character's fall-speed limit on the server.
---@field maxHealth number @Reads or changes maximum health on the server.
---@field name string @
---@field OnAttackMotionFinished sg.Events.SubscriptionEvent @Subscribes to completion of the Main Piece Figure's attack motion.
---@field OnCharacterAppearanceReady sg.Events.CharacterEvent @Receives the Character when its initial appearance preparation path finishes.
---@field OnDashFinished sg.Events.SubscriptionEventArgs @Observes dash completion.
---@field OnDashStarted sg.Events.SubscriptionEventArgs @Observes dash start.
---@field OnDead sg.Events.SubscriptionEventArgs @Receives the Character after Dead-entry effects are processed.
---@field OnDeadMotionFinished sg.Events.SubscriptionEventArgs @Receives the Character when Dead-motion observation meets its completion condition.
---@field OnFall sg.Events.SubscriptionEvent @Subscribes to the event raised when the Character enters the Fall state.
---@field OnHeadbutt sg.Events.SubscriptionEvent_Collider @Receives the other Collider from this Character's dash contact.
---@field OnHealthChanged sg.Events.SubscriptionEventArgs @Observes a change in health.
---@field OnJump sg.Events.SubscriptionEvent @Subscribes to the event raised when the Character enters the Jumping state.
---@field OnLanding sg.Events.SubscriptionEvent @Subscribes to the event raised when the Character enters the Landed state.
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @
---@field OnMaxHealthChanged sg.Events.SubscriptionEventArgs @Observes a change in maximum health.
---@field OnMoveToFinished sg.Events.SubscriptionEvent_CharacterMoveToResult @Subscribes to the MoveTo completion result.
---@field OnPieceAdded sg.Events.PieceEvent @
---@field OnPieceRemoved sg.Events.PieceEvent @
---@field OnStateChanged sg.Events.SubscriptionEventArgs @Receives the Character and previous and new states when the state value changes.
---@field parent sg.GameEntity @
---@field pieces sg.Piece[] @
---@field player sg.Player @Reads the Player reference connected to the Character.
---@field position sg.Vector3 @
---@field previousState sg.CharacterStateType @Reads the previous Character state.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field rotationSpeed number @Reads or changes on the server the angular-speed setting for turning toward a target direction.
---@field runSpeed number @Reads or changes on the server the run-speed setting used by movement processing.
---@field savePlayerSpawnPoint sg.PlayerSpawnPoint @Reads the saved Spawn Point reference copied to the Character.
---@field startPlayerSpawnPoint sg.PlayerSpawnPoint @Reads the start Spawn Point reference copied to the Character.
---@field stopTime number @Reads or changes on the server the deceleration-time setting after input is released.
---@field SupportsUpperBodyAttack boolean @Reads whether the Main Piece Figure supports upper-body attack playback.
---@field tags string[] @
---@field ui sg.CharacterUI @Gets the Character's UI display settings object.
---@field up sg.Vector3 @
---@field useGravity boolean @
---@field velocity sg.Vector3 @
---@field walkSpeed number @Reads or changes on the server the speed setting used in the walking input range.
sg.Character = class()

-- Apply a Buff to a Server Player Character and return the actual instance.
---@param buff sg.Buff @A Scene instance or source Buff to apply.
---@return sg.Buff @Return type: Buff .
function sg.Character:AddBuff(buff) end

-- Applies a knockback force radiating from an explosion center to one Character. It does not search for or affect every object within the radius.
---@param force number @Explosion force before multiplication by externalForceScale.
---@param position sg.Vector3 @Explosion center in world space.
---@param radius number @Radius of effect. Zero disables distance attenuation.
---@param upwardsModifier number @Upward force direction adjustment. Pass zero for no adjustment.
---@param forceMode sg.ForceMode @Force application mode.
---@param maxForceSpeed number @Optional knockback speed limit. Omitted or nonpositive values use automatic prediction.
function sg.Character:AddExplosionForce(force,position,radius,upwardsModifier,forceMode,maxForceSpeed) end

-- Applies a knockback force radiating from an explosion center to one Character. It does not search for or affect every object within the radius.
---@param force number @Explosion force before multiplication by externalForceScale.
---@param position sg.Vector3 @Explosion center in world space.
---@param radius number @Radius of effect. Zero disables distance attenuation.
---@param upwardsModifier number @Upward force direction adjustment. Pass zero for no adjustment.
---@param forceMode sg.ForceMode @Force application mode.
function sg.Character:AddExplosionForce(force,position,radius,upwardsModifier,forceMode) end

-- Apply force to a Character without directly changing its state.
---@param force sg.Vector3 @Force or velocity-change vector before multiplication by externalForceScale. Its meaning depends on ForceMode.
---@param forceMode sg.ForceMode @Force mode .
function sg.Character:AddForce(force,forceMode) end

-- Apply force to a Character without directly changing its state.
---@param force sg.Vector3 @Force or velocity-change vector before multiplication by externalForceScale. Its meaning depends on ForceMode.
---@param hitPosition sg.Vector3 @Required for the three-argument form that accepts this argument. It is the world application point for the second form; the first form uses the current center of mass.
---@param forceMode sg.ForceMode @Force mode .
function sg.Character:AddForce(force,hitPosition,forceMode) end

-- Request the same force application as AddForce on a Character.
---@param force sg.Vector3 @Force or velocity-change vector before multiplication by externalForceScale.
---@param forceMode sg.ForceMode @Force mode .
function sg.Character:AddForceTemporary(force,forceMode) end

-- AddTorque is exposed on Character but does not apply torque. Because Character movement processing manages rotation, the first call logs an unsupported-operation error and ends. Later calls on the same Character instance end without repeating the error.
---@param torque sg.Vector3 @Torque vector. It is not applied to Character.
---@param forceMode sg.ForceMode @Force application mode. Changing it does not enable Character torque application.
function sg.Character:AddTorque(torque,forceMode) end

-- Attaches an object to a MountPoint on the current Main Figure and sets its transform relative to the Anchor.
---@param gameEntity sg.GameEntity @The actual instance to attach. Do not pass the asset original itself.
---@param mountPointId string @The exact point identifier to look up in the current Figure.
---@return boolean @Return type: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId) end

-- Attaches an object to a MountPoint on the current Main Figure and sets its transform relative to the Anchor.
---@param gameEntity sg.GameEntity @The actual instance to attach. Do not pass the asset original itself.
---@param mountPointId string @The exact point identifier to look up in the current Figure.
---@param localPosition sg.Vector3 @Position relative to the Anchor. Defaults to the zero vector.
---@return boolean @Return type: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition) end

-- Attaches an object to a MountPoint on the current Main Figure and sets its transform relative to the Anchor.
---@param gameEntity sg.GameEntity @The actual instance to attach. Do not pass the asset original itself.
---@param mountPointId string @The exact point identifier to look up in the current Figure.
---@param localPosition sg.Vector3 @Position relative to the Anchor. Defaults to the zero vector.
---@param localRotation sg.Vector3 @Euler angles relative to the Anchor. Defaults to the zero vector.
---@return boolean @Return type: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition,localRotation) end

-- Attaches an object to a MountPoint on the current Main Figure and sets its transform relative to the Anchor.
---@param gameEntity sg.GameEntity @The actual instance to attach. Do not pass the asset original itself.
---@param mountPointId string @The exact point identifier to look up in the current Figure.
---@param localPosition sg.Vector3 @Position relative to the Anchor. Defaults to the zero vector.
---@param localRotation sg.Vector3 @Euler angles relative to the Anchor. Defaults to the zero vector.
---@param localScale sg.Vector3 @Scale relative to the Anchor. Defaults to (1, 1, 1).
---@return boolean @Return type: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition,localRotation,localScale) end

-- Request a short hit reaction and force at an application point for a Character.
---@param force sg.Vector3 @Force vector before multiplication by externalForceScale.
---@param hitPosition sg.Vector3 @World position where force is applied.
---@param forceMode sg.ForceMode @Force mode .
function sg.Character:Bounce(force,hitPosition,forceMode) end

-- End an active Bounce . If Bounce is active, this clears linear and angular velocity and releases Bounce's movement lock. It does not perform Bounce termination for a Dead Character or one without an active Bounce.
function sg.Character:CancelBounce() end

-- Attempts to transition out of an active dash.
---@return boolean @True if this instance changes state; false if there is no dash to cancel or no transition.
function sg.Character:CancelDash() end

-- Cancel a Character's knockback processing and clean up its physics state.
function sg.Character:CancelKnockBack() end

-- Cancel the currently active MoveTo command.
function sg.Character:CancelMoveTo() end

-- Queries dash-start conditions on the current instance.
---@return boolean @True when the checked start conditions are met. Check actual start success from the TryDash return value.
function sg.Character:CanDash() end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Character:CastByType(type) end

-- Replace the AnimationClip used in a Figure override slot.
---@param overrideName string @Name of the original clip slot in the actual Controller.
---@param clip sg.AnimationClip @Source reference used in the first replacement form.
---@return boolean @Return type: boolean.
function sg.Character:ChangeAnimClip(overrideName,clip) end

-- Replace the AnimationClip used in a Figure override slot.
---@param overrideName string @Name of the original clip slot in the actual Controller.
---@param key string @Key used to look up the Figure Inner Animation List in the string replacement form.
---@return boolean @Return type: boolean.
function sg.Character:ChangeAnimClip(overrideName,key) end

-- Replaces model content in the matching slot of the Character's Main Figure.
---@param partAsset sg.FigurePart @The original with the matching Slot Id and replacement content.
---@return boolean @Return type: boolean.
function sg.Character:ChangePart(partAsset) end

-- Request a manual state transition after checking state-specific conditions.
---@param state sg.CharacterStateType @State to request.
---@return boolean @Return type: boolean.
function sg.Character:ChangeState(state) end

-- Clear Dead on the server and return to an automatic movement state.
---@return boolean @true when Dead is cleared on the server body. false if the Character is not Dead, both Health and MaxHealth are at most 0, or the state cannot be cleared.
function sg.Character:ClearDead() end

-- 
function sg.Character:ClearVelocity() end

-- Destroy a Character on the server.
function sg.Character:Destroy() end

-- Detaches an object directly attached to a MountPoint on the current Main Figure.
---@param gameEntity sg.GameEntity @The object directly attached to a point on the current Figure that should be detached.
---@return boolean @Return type: boolean.
function sg.Character:DetachFromMountPoint(gameEntity) end

-- Equips an owned Equip Item on a Character.
---@param item sg.Item @The actual owned Equip Item instance.
---@return boolean @Return type: boolean.
function sg.Character:EquipItem(item) end

-- 
---@param query string @
---@return sg.Entity @
function sg.Character:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Character:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Character:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Character:FindAll(name,type) end

-- Finds the first Buff matching the specified effect ID.
---@param buffId string @Buff ID to find, not an object name or group ID.
---@return sg.Buff @Return type: Buff .
function sg.Character:GetBuff(buffId) end

-- Reads the Buff reference list currently applied to the Character.
---@return sg.Buff[] @Return type: table.
function sg.Character:GetBuffs() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Character:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Character:GetChildren() end

-- Reads the first Item in the current equipped list.
---@return sg.Item @Return type: Item .
function sg.Character:GetEquippedItem() end

-- Reads the combine mode for Character ground friction.
---@return sg.PhysicMaterialCombine @Return type: PhysicMaterialCombine .
function sg.Character:GetFrictionCombine() end

-- Reads the Item reference recorded by the most recent equip commit.
---@return sg.Item @Return type: Item .
function sg.Character:GetLatestEquippedItem() end

-- Look up a prepared MountPoint on the Character's current Main Piece Figure.
---@param mountPointId string @Exact point identifier registered on the target Figure.
---@return sg.MountPoint @Return type: MountPoint .
function sg.Character:GetMountPoint(mountPointId) end

-- Reads the direction calculated from current movement input.
---@return sg.Vector3 @Return type: Vector3 .
function sg.Character:GetMoveDirection() end

-- Reads the state value attached to current movement intent.
---@return sg.CharacterMoveState @Returns one CharacterMoveState object.
function sg.Character:GetMoveState() end

-- 
---@param pieceName string @
---@return sg.Piece @
function sg.Character:GetPiece(pieceName) end

-- Reads the current Character state value.
---@return sg.CharacterStateType @Return type: CharacterStateType .
function sg.Character:GetState() end

-- Reads whether the state is enabled on the current instance.
---@param state sg.CharacterStateType @Enum value whose enabled setting is read.
---@return boolean @Return type: boolean.
function sg.Character:GetStateEnabled(state) end

-- Checks whether the current Character list contains the effect ID.
---@param buffId string @Exact Buff ID whose presence is checked.
---@return boolean @Return type: boolean.
function sg.Character:HasBuff(buffId) end

-- Queries whether the movement system has accepted movement intent.
---@return boolean @True when processed movement intent currently exists; false otherwise.
function sg.Character:HasMoveIntent() end

-- 
---@param pieceName string @
---@return boolean @
function sg.Character:HasPiece(pieceName) end

-- Read whether an animation key is registered on the Main Piece Figure.
---@param key string @Registration key used on the same Main Piece Figure.
---@return boolean @Return type: boolean.
function sg.Character:HasRegisteredAnimation(key) end

-- 
---@param tag string @
---@return boolean @
function sg.Character:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:InverseTransformVector(vector) end

-- Reads whether the all-controls-blocked flag is set on the current instance.
---@return boolean @Return type: boolean.
function sg.Character:IsControlBlocked() end

-- Queries the policy that forces gravity in Character physics handling.
---@return boolean @The stored forced-gravity policy.
function sg.Character:IsForcesGravity() end

-- Reads the current grounded state stored by Character movement processing.
---@return boolean @Return type: boolean.
function sg.Character:IsGrounded() end

-- Checks whether the specified Item instance is in the current equipped list.
---@param item sg.Item @Exact instance whose equipped state is checked.
---@return boolean @Return type: boolean.
function sg.Character:IsItemEquipped(item) end

-- Reads the current Main Figure's attack-motion observation flag.
---@return boolean @Return type: boolean.
function sg.Character:IsItemInUse() end

-- Reads whether the target-position movement command is currently active.
---@return boolean @Return type: boolean.
function sg.Character:IsMoveToActive() end

-- Reads whether automatic getting up is enabled when grounded and stationary conditions are met.
---@return boolean @Return type: boolean.
function sg.Character:IsPhysicsAutoGettingUp() end

-- Read whether a registered animation key is tracked as playing on the Main Piece Figure.
---@param key string @Registration key used on the same Main Piece Figure.
---@return boolean @Return type: boolean.
function sg.Character:IsRegisteredAnimationPlaying(key) end

-- Checks whether the current state equals the specified Character state.
---@param state sg.CharacterStateType @Enum value to compare with the current state.
---@return boolean @Return type: boolean.
function sg.Character:IsState(state) end

-- Reads whether walk mode is enabled on the current Character.
---@return boolean @Return type: boolean.
function sg.Character:IsWalkEnabled() end

-- Send a jump request to a Character. The call itself neither moves the Character into the air immediately nor returns a jump-success bool.
function sg.Character:Jump() end

-- Apply knockback force to a Character and start knockback recovery.
---@param force sg.Vector3 @Force vector whose downward y component is removed after multiplication by externalForceScale.
---@param forceMode sg.ForceMode @Force mode .
function sg.Character:KnockBack(force,forceMode) end

-- Apply knockback force to a Character and start knockback recovery.
---@param force sg.Vector3 @Force vector whose downward y component is removed after multiplication by externalForceScale.
---@param forceMode sg.ForceMode @Force mode .
---@param maxForceSpeed number @A positive value is the knockback speed limit, with an actual minimum baseline of 2. Omission or a value at most 0 uses automatic prediction.
function sg.Character:KnockBack(force,forceMode,maxForceSpeed) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Character:LookAt(targetPosition) end

-- Set direct movement input.
---@param direction sg.Vector3 @Direction of movement in the world x-z plane. y is not used.
function sg.Character:Move(direction) end

-- Start a command to move a Character toward a target position.
---@param position sg.Vector3 @Finite world target coordinates.
function sg.Character:MoveTo(position) end

-- Start a command to move a Character toward a target position.
---@param position sg.Vector3 @Finite world target coordinates.
---@param acceptanceRadius number @Planar radius within which arrival is accepted. It is 0.1 when the second argument is omitted.
function sg.Character:MoveTo(position,acceptanceRadius) end

-- Replaces material slots on collected Character parts with one registered Material.
---@param material sg.Material @A managed Material reference with a valid registered runtime ID.
function sg.Character:OverrideMaterialOnAllParts(material) end

-- Request the Main Piece Figure to start an upper-body or default attack motion. If isUpperAttack is omitted, it defaults to true; a Figure without upper-body attack support falls back to the default attack. Pass false explicitly to request the default attack.
---@param isUpperAttack boolean @True for an upper-body attack, false for a default attack. Omission means true; a Figure without upper-body attack support falls back to the default attack.
---@return boolean @Returns one boolean indicating the start-processing result. It is false when the Main Piece is not a Figure or playback cannot start. True still does not indicate Server approval, a successful hit, or motion completion.
function sg.Character:PlayAttackMotion(isUpperAttack) end

-- Request the Main Piece Figure to start an upper-body or default attack motion. If isUpperAttack is omitted, it defaults to true; a Figure without upper-body attack support falls back to the default attack. Pass false explicitly to request the default attack.
---@return boolean @Returns one boolean indicating the start-processing result. It is false when the Main Piece is not a Figure or playback cannot start. True still does not indicate Server approval, a successful hit, or motion completion.
function sg.Character:PlayAttackMotion() end

-- Requests playback of an animation registered under a key on the Figure.
---@param key string @A key already registered on the same Figure.
---@return boolean @Return type: boolean.
function sg.Character:PlayRegisteredAnimation(key) end

-- Requests playback of an animation registered under a key on the Figure.
---@param key string @A key already registered on the same Figure.
---@param mode sg.RegisteredAnimationMode @Mode applied to this playback in the three-argument form.
---@param hold boolean @Controls use of the automatic stop timer in the three-argument form.
---@return boolean @Return type: boolean.
function sg.Character:PlayRegisteredAnimation(key,mode,hold) end

-- Stores a registration key, AnimationClip, mode, and hold setting on the Figure.
---@param key string @Nonempty key to store on this Figure.
---@param mode sg.RegisteredAnimationMode @Playback mode: Base, Upper, or Force .
---@param clip sg.AnimationClip @AnimationClip to register.
---@param hold boolean @Optional argument. Defaults to false.
---@return boolean @Return type: boolean.
function sg.Character:RegisterAnimation(key,mode,clip,hold) end

-- Stores a registration key, AnimationClip, mode, and hold setting on the Figure.
---@param key string @Nonempty key to store on this Figure.
---@param mode sg.RegisteredAnimationMode @Playback mode: Base, Upper, or Force .
---@param clip sg.AnimationClip @AnimationClip to register.
---@return boolean @Return type: boolean.
function sg.Character:RegisterAnimation(key,mode,clip) end

-- Remove and destroy an applied Buff instance from a Server Player Character.
---@param buff sg.Buff @The actual Scene instance applied to this Character.
function sg.Character:RemoveBuff(buff) end

-- Reset a Character's velocity, pose, and the movement motor's planar velocity cache on the server.
function sg.Character:ResetPhysicsState() end

-- Request respawn of the current Player Character at a specified Spawn Point.
---@param spawnPoint sg.PlayerSpawnPoint @Reference point for the respawn position and orientation. nil and omission are not supported inputs.
function sg.Character:Respawn(spawnPoint) end

-- Restore the mass saved during Character movement initialization on the server.
function sg.Character:RestoreMass() end

-- Restores Renderer material arrays saved during the all-parts override.
function sg.Character:RestoreMaterialOnAllParts() end

-- Clear an explicit animation override for a Figure slot.
---@param overrideName string @Name of the original clip slot in the actual Controller.
---@return boolean @Return type: boolean.
function sg.Character:RevertAnimClip(overrideName) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Character:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Character:SetActive(active) end

-- Block or re-enable Character control on the server.
---@param blocked boolean @true blocks control; false releases the block.
function sg.Character:SetControlBlocked(blocked) end

-- Set the flag that blocks new dashes for the current Character.
---@param blocked boolean @true blocks new normal dashes; false releases this blocking flag.
function sg.Character:SetDashBlocked(blocked) end

-- Immediately set the horizontal direction a Character faces.
---@param direction sg.Vector3 @World direction to face. y is discarded, and x and z are normalized.
function sg.Character:SetFacing(direction) end

-- Set whether gravity is forced during Character physics processing.
---@param enabled boolean @true allows gravity to be forced during that physics processing; false respects the existing gravity setting.
function sg.Character:SetForcesGravity(enabled) end

-- Set how ground friction combines for a Character on the server.
---@param combine sg.PhysicMaterialCombine @Ground-contact friction combine mode.
function sg.Character:SetFrictionCombine(combine) end

-- Hide the Character model on the current instance or restore its previous display settings. This can be used when the model obstructs the view, as in first-person view. It does not deactivate the Character or remove its Collider. The setting affects display in the calling environment, so call it on each client whose display must change.
---@param visible boolean @false hides the model; true restores the settings from before hiding.
function sg.Character:SetModelVisible(visible) end

-- Set the lock on normal Character movement updates on the server.
---@param locked boolean @true locks normal movement updates; false releases that lock.
function sg.Character:SetMovementLocked(locked) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Character:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Character:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Character:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Character:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Enable or disable automatic getting-up transitions for a fallen Character in the Physics state.
---@param autoGettingUp boolean @true allows it; false disables it. Do not omit the argument or pass nil.
function sg.Character:SetPhysicsAutoGettingUp(autoGettingUp) end

-- Select how the Character determines its default facing direction.
---@param mode integer @0=None, 1=MoveDirection, 2=CameraDirection.
function sg.Character:SetRotateMode(mode) end

-- Change whether a state is allowed on the current instance.
---@param state sg.CharacterStateType @The state whose allowance is changed. None is not changed.
---@param enabled boolean @true allows the state; false disables it.
function sg.Character:SetStateEnabled(state,enabled) end

-- Set a temporary facing direction for a specified duration.
---@param direction sg.Vector3 @Temporary world planar direction to face. y is excluded.
---@param time number @Duration in seconds used by rotation updates.
function sg.Character:SetTargetVector(direction,time) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Character:SetTransform(position,rotation) end

-- Set whether the next attack motion uses an upper-body attack.
---@param useUpperBody boolean @Whether to use the upper-body form for the next attack.
function sg.Character:SetUpperBodyAttack(useUpperBody) end

-- Enable or disable the mode that allows the walking speed range.
---@param enabled boolean @true allows it; false disables it. Do not omit the argument or pass nil.
function sg.Character:SetWalkEnabled(enabled) end

-- Stop direct movement and an active MoveTo command.
function sg.Character:Stop() end

-- Stop all registered-animation modes on the Figure.
function sg.Character:StopAllRegisteredAnimations() end

-- Stop a registered animation key on the Figure.
---@param key string @The registered key actually played.
---@return boolean @Return type: boolean.
function sg.Character:StopRegisteredAnimation(key) end

-- 
function sg.Character:SyncTransform() end

-- Immediately moves a valid Character to the specified world position on the server. Passing only position preserves current rotation; passing rotation applies it too. Outside server execution, such as on a Client, it returns no value, so do not interpret that as a false return or use an if not branch for it. A server-returned true means this call's movement processing succeeded.
---@param position sg.Vector3 @World position to apply.
---@return boolean @true if movement processing succeeds on the server; false if it cannot move.
function sg.Character:Teleport(position) end

-- Immediately moves a valid Character to the specified world position on the server. Passing only position preserves current rotation; passing rotation applies it too. Outside server execution, such as on a Client, it returns no value, so do not interpret that as a false return or use an if not branch for it. A server-returned true means this call's movement processing succeeded.
---@param position sg.Vector3 @World position to apply.
---@param rotation sg.Quaternion @World rotation to apply as well. Omit it to use the current rotation.
---@return boolean @true if movement processing succeeds on the server; false if it cannot move.
function sg.Character:Teleport(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Character:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.Character:Translate(delta) end

-- Attempts to transition to the Dash state.
---@return boolean @True if state changes on this instance; false if conditions fail or it is already in the same state.
function sg.Character:TryDash() end

-- Unequips an Item and optionally destroys it.
---@param item sg.Item @The currently equipped instance to remove.
---@param destroy boolean @Optional argument. Defaults to false; true destroys the Item after unequipping it.
function sg.Character:UnEquipItem(item,destroy) end

-- Unequips an Item and optionally destroys it.
---@param item sg.Item @The currently equipped instance to remove.
function sg.Character:UnEquipItem(item) end

-- Removes a registered animation key from the Figure.
---@param key string @Registered key to remove from this Figure.
---@return boolean @Return type: boolean.
function sg.Character:UnregisterAnimation(key) end

-- Requests server processing to use one Item.
---@param item sg.Item @The Item instance to use. An Equip Item must be the same instance currently equipped by this Character.
function sg.Character:UseItem(item) end

-- Requests a single Item use that deducts the specified quantity.
---@param item sg.Item @The Item instance to use. An Equip Item must be the same instance currently equipped by this Character.
---@param count integer @The use count, which must be at least 1. It is deducted at once when consumption on use is enabled.
function sg.Character:UseItems(item,count) end

-- Requests one Item use that deducts the specified quantity without starting the default attack motion.
---@param item sg.Item @The actual Item instance to use. For an Equip Item, pass the instance equipped by this Character.
---@param count integer @The quantity to deduct in a single use. It must be at least 1.
function sg.Character:UseItemsWithoutMotion(item,count) end

-- Requests use of one Item without starting its default attack motion.
---@param item sg.Item @The actual Item instance to use. For an Equip Item, pass the instance equipped by this Character.
function sg.Character:UseItemWithoutMotion(item) end



-- Auto Generated VGF Lua File (CharacterInputActionState)

---@class sg.CharacterInputActionState @A value type containing the state of one action processed by CharacterInputController. The jump, dash, action1, action2, and action3 values in a CharacterInputSnapshot obtained from the actual Controller have this type. Use it to compare held state, hold duration, and processing count for an action.
---@field isPressed boolean @Reads the held-press record for this action.
---@field lastPressTime number @Reads the time when the latest Press was processed.
---@field lastReleaseTime number @Reads the time when the latest release was processed.
---@field pressCount integer @Reads the cumulative number of processed Press notifications.
---@field pressedTime number @Reads the elapsed time recorded while the press was held.
---@field state sg.ButtonState @Reads the last processed button state.
sg.CharacterInputActionState = class()

-- constructor ()
---@return sg.CharacterInputActionState
---@overload fun():sg.CharacterInputActionState
function sg.CharacterInputActionState.New() end



-- Auto Generated VGF Lua File (CharacterInputController)

---@class sg.CharacterInputController @This WorldEntity interprets movement, jump, and dash input for the local Player. It does not create InputService input settings or replace Player. Lua handles configuration and state queries; the controller handles actual movement and action delivery.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.CharacterInputController = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.CharacterInputController:CastByType(type) end

-- 
function sg.CharacterInputController:Destroy() end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables it.
function sg.CharacterInputController:EnableInput(enabled) end

-- 
---@param query string @
---@return sg.Entity @
function sg.CharacterInputController:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.CharacterInputController:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.CharacterInputController:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.CharacterInputController:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.CharacterInputController:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.CharacterInputController:GetChildren() end

-- Returns the currently saved X inversion setting as one boolean. It does not report whether input currently points left or right or the actual movement direction. The setting can be read even with no input or when all input processing is disabled.
---@return boolean @One boolean: the current inversion setting, not the actual input direction.
function sg.CharacterInputController:GetInvertX() end

-- Returns the currently saved Y inversion setting as one boolean. This controls inversion of forward/backward input, not world Y velocity or height. It does not read the input device or execute a movement update.
---@return boolean @One boolean: the current inversion setting, not the actual input direction.
function sg.CharacterInputController:GetInvertY() end

-- Returns a value copy of saved movement, action, and click states. The call itself does not update the input device or move the Character. A copy kept in a variable does not update automatically with later input; call again for a new state.
---@return sg.CharacterInputSnapshot @One CharacterInputSnapshot value. It does not return a JSON string or a new input event.
function sg.CharacterInputController:GetLastSnapshot() end

-- Returns the saved CharacterInputMoveMode. It does not update input or return the actual movement direction. Normally used values are CameraRelative, CharacterRelative, and WorldRelative.
---@return sg.CharacterInputMoveMode @One CharacterInputMoveMode value. Distinguish it from the snapshot's int field.
function sg.CharacterInputController:GetMoveMode() end

-- Returns the target reference currently held by the controller. Even in automatic mode, it does not search for the local Player's Character anew on every call. It may return nil if initial preparation was late or the target was cleared.
---@return sg.Character @The currently held Character or nil. Reading does not search for the target again.
function sg.CharacterInputController:GetTargetCharacter() end

-- 
---@param tag string @
---@return boolean @
function sg.CharacterInputController:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:InverseTransformVector(vector) end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for auxiliary action 1. Change it with SetAction1Enabled .
function sg.CharacterInputController:IsAction1Enabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for auxiliary action 2. Change it with SetAction2Enabled .
function sg.CharacterInputController:IsAction2Enabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for auxiliary action 3. Change it with SetAction3Enabled .
function sg.CharacterInputController:IsAction3Enabled() end

-- Returns the current click-to-move setting as a bool. A true value does not mean a click is in progress, movement is underway, or arrival succeeded. Input, the interpretation camera, a Collider, and the target Character must be ready separately.
---@return boolean @One bool: the processing setting for click-to-move.
function sg.CharacterInputController:IsClickMoveEnabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for Dash. Change it with SetDashActionEnabled .
function sg.CharacterInputController:IsDashActionEnabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for all input. Change it with EnableInput .
function sg.CharacterInputController:IsInputEnabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for Jump. Change it with SetJumpActionEnabled .
function sg.CharacterInputController:IsJumpActionEnabled() end

-- Reads only the saved enable setting. It does not report current device input or whether a Character action succeeded.
---@return boolean @The current bool enable setting for movement processing. Change it with SetMoveEnabled .
function sg.CharacterInputController:IsMoveEnabled() end

-- 
---@param targetPosition sg.Vector3 @
function sg.CharacterInputController:LookAt(targetPosition) end

-- Sets X inversion to false. This does not restore a previously saved user setting or the Inspector's initial value. Y inversion remains unchanged.
function sg.CharacterInputController:ResetInvertX() end

-- Equivalent to SetInvertXY(false): it makes both X and Y false. It does not restore a different prior X/Y combination or reread the original Scene or user preferences.
function sg.CharacterInputController:ResetInvertXY() end

-- Sets only Y inversion to false. X remains unchanged; use ResetInvertXY to reset both axes. This method neither remembers existing user settings nor loads them from storage.
function sg.CharacterInputController:ResetInvertY() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.CharacterInputController:Rotate(eulerAngles) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetAction1Enabled(enabled) end

-- Changes the input Action name recorded as auxiliary action 1. Its default name is Action 1, including the space. If it shares a name with Jump, Dash, or another auxiliary action, the first matching action may record the input, so use distinct names.
---@param actionName string @Unique Button Action name already present in Input Setting.
function sg.CharacterInputController:SetAction1Name(actionName) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetAction2Enabled(enabled) end

-- Changes the input Action name recorded as auxiliary action 2. Its default name is Action 2, including the space. If it shares a name with Jump, Dash, or another auxiliary action, the first matching action may record the input, so use distinct names.
---@param actionName string @Unique Button Action name already present in Input Setting.
function sg.CharacterInputController:SetAction2Name(actionName) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetAction3Enabled(enabled) end

-- Changes the input Action name recorded as auxiliary action 3. Its default name is Action 3, including the space. If it shares a name with Jump, Dash, or another auxiliary action, the first matching action may record the input, so use distinct names.
---@param actionName string @Unique Button Action name already present in Input Setting.
function sg.CharacterInputController:SetAction3Name(actionName) end

-- 
---@param active boolean @
function sg.CharacterInputController:SetActive(active) end

-- A true value allows click-to-move processing; it does not create a click or set a destination. Input notifications, the interpretation camera, and a real Collider suitable for Raycast are also needed.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetClickMoveEnabled(enabled) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetDashActionEnabled(enabled) end

-- Changes the Action name interpreted as Jump input. When a Press under that name is processed, the controller records jump state and requests a jump from the target Character. Changing the name does not make an actual jump possible or guarantee success.
---@param actionName string @Unique Button Action name already present in Input Setting.
function sg.CharacterInputController:SetDashActionName(actionName) end

-- This boolean setting applies to the left/right input axis. When true, it reverses the sign of input x before passing it to movement animation input and world-direction calculation. It leaves Y inversion unchanged.
---@param enabled boolean @true inverts the axis; false does not.
function sg.CharacterInputController:SetInvertX(enabled) end

-- Assigns one boolean value to both X and Y inversion settings. true inverts both axes; false inverts neither. It does not accept two separate booleans for X and Y.
---@param enabled boolean @true inverts the two axes; false does not.
function sg.CharacterInputController:SetInvertXY(enabled) end

-- This boolean setting applies to the forward/backward input axis. When true, it reverses the sign of input y for subsequent movement calculation. Here Y is the forward/backward axis of two-dimensional input, not inversion of world height. X inversion remains unchanged.
---@param enabled boolean @true inverts the axis; false does not.
function sg.CharacterInputController:SetInvertY(enabled) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetJumpActionEnabled(enabled) end

-- Changes the Action name interpreted as Jump input. When a Press under that name is processed, the controller records jump state and requests a jump from the target Character. Changing the name does not make an actual jump possible or guarantee success.
---@param actionName string @Unique Button Action name already present in Input Setting.
function sg.CharacterInputController:SetJumpActionName(actionName) end

-- Changes the setting.
---@param enabled boolean @true allows processing; false disables this processing.
function sg.CharacterInputController:SetMoveEnabled(enabled) end

-- CameraRelative interprets input using the interpretation camera's horizontal forward and right directions; CharacterRelative uses the target Character's horizontal forward and right; WorldRelative uses the world XZ axes. Each combines the two input axes after inversion, sets Y to 0, then normalizes.
---@param moveMode sg.CharacterInputMoveMode @Movement-reference constant with a verified name.
function sg.CharacterInputController:SetMoveMode(moveMode) end

-- 
---@param gameEntity sg.GameEntity @
function sg.CharacterInputController:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.CharacterInputController:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.CharacterInputController:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.CharacterInputController:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Passing a Character detaches the previous target connection and stores the new Character as a manual target. This call changes only the target reference; it does not automatically change the new target's input settings or hierarchy. Assigning a reference alone therefore does not transfer full control of another Character.
---@param target sg.Character @A Character selects a manual target; nil switches to automatic mode and immediately checks the local Player's current Character.
function sg.CharacterInputController:SetTargetCharacter(target) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.CharacterInputController:SetTransform(position,rotation) end

-- 
function sg.CharacterInputController:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.CharacterInputController:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.CharacterInputController:Translate(delta) end



-- Auto Generated VGF Lua File (CharacterInputSnapshot)

---@class sg.CharacterInputSnapshot @This type copies and passes by value the movement, button, and click processing records saved by CharacterInputController. Obtain the actual record with GetLastSnapshot(). It is neither a JSON string nor a list of input events newly generated each frame.
---@field action1 sg.CharacterInputActionState @Reads the processed button state of auxiliary action 1.
---@field action2 sg.CharacterInputActionState @Reads the processed button state of auxiliary action 2.
---@field action3 sg.CharacterInputActionState @Reads the processed button state of auxiliary action 3.
---@field clickPointerId integer @Reads the pointer ID of the last successful click record.
---@field clickTime number @Reads the Time.time when the last successful click position was recorded.
---@field clickWorldPos sg.Vector3 @Reads the world point of the last successful click Raycast.
---@field dash sg.CharacterInputActionState @Reads a copy of the button state processed for the Dash action.
---@field hasClick boolean @Reads whether a successful click-position record exists.
---@field jump sg.CharacterInputActionState @Reads a copy of the button state processed for the Jump action.
---@field moveAxis sg.Vector2 @Reads the two axes of movement input after inversion options.
---@field moveMode integer @Reads the integer movement basis recorded during movement update.
---@field worldMoveDir sg.Vector3 @Reads the world direction calculated using the movement basis.
sg.CharacterInputSnapshot = class()

-- constructor ()
---@return sg.CharacterInputSnapshot
---@overload fun():sg.CharacterInputSnapshot
function sg.CharacterInputSnapshot.New() end



-- Auto Generated VGF Lua File (CharacterMoveToResult)

---@class sg.CharacterMoveToResult @A value delivered when movement to a target finishes. It contains completion status, the requested position, and the actual ending position, but the current public API provides no properties for reading or writing these fields.
sg.CharacterMoveToResult = class()

-- constructor ()
---@return sg.CharacterMoveToResult
---@overload fun():sg.CharacterMoveToResult
function sg.CharacterMoveToResult.New() end



-- Auto Generated VGF Lua File (CharacterUI)

---@class sg.CharacterUI @This is the nameplate display settings object obtained from Character.ui . It is neither an Entity nor a UIEntity, and it does not return the on-screen nameplate object itself. Obtain it from an actual Character reference rather than a separate constructor.
---@field displayName string @Sets an explicit name for the Character nameplate or returns to default-name selection.
---@field visible boolean @Reads or sets this Character nameplate's visibility setting.
sg.CharacterUI = class()



-- Auto Generated VGF Lua File (CharacterUIService)

---@class sg.CharacterUIService @Obtain it through ServiceApi.characterUIService . It manages display policy and readiness Events for the system nameplate UI each Client attaches to Characters. Do not assume a custom TargetTracker nameplate or the supplied UI_DefaultNameplate source is this Service's UI.
---@field enabled boolean @Reads or changes whether system Character UI is assigned on this Client.
---@field OnCharacterUIReady sg.Events.CharacterUIReadyEvent @Receives Character and UI references when system UI is assigned to a Character.
---@field showLocalCharacterUI boolean @Controls system nameplate assignment for this Client's local Player Character.
sg.CharacterUIService = class()



-- Auto Generated VGF Lua File (ChatService)

---@class sg.ChatService @Request that the current Client show or hide its chat UI. Use this to simplify the screen during play or show the chat UI again. Obtain the current Room's service through ServiceApi.chatService .
sg.ChatService = class()

-- Request that the current Client show or hide its chat UI. Use this to simplify the screen during play or show the chat UI again. Obtain the current Room's service through ServiceApi.chatService .
---@param isVisible boolean @true requests display; false requests hiding
function sg.ChatService:SetChatUIVisible(isVisible) end



-- Auto Generated VGF Lua File (ClientScriptObject)

---@class sg.ClientScriptObject @The ClientScriptObject Lua lifecycle runs in the Client role. The receiver used inside its own LuaScript is this.scriptObject . When the Server specifies this object as a communication target, it can use an __EX_VARIABLE__.clientScript() reference.
---@field activeSelf boolean @
---@field name string @
---@field parent sg.GameEntity @
sg.ClientScriptObject = class()

-- 
---@param routine function @
---@return sg.LuaAsyncHandle @
function sg.ClientScriptObject:AsyncCall(routine) end

-- Server-side code uses its ClientScriptObject reference as the receiver to deliver a __CLIENT_CALL__ function registered on that object to Clients. Although the owning type's name contains Client, this is not a sending API available in Client execution. Calling it from Client execution logs a warning and returns.
---@param functionName string @Name registered with __CLIENT_CALL__ on this ClientScriptObject.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values follow receiver parameter order; at most 8.
function sg.ClientScriptObject:CallClients(functionName,...) end

-- Delivers a receiver function registered on this ClientScriptObject to a specified user. This API is called on a target reference on the Server side. If called from the Client's own Lua lifecycle, its Server-only check logs a warning and returns.
---@param playerId integer @ID of the user who will receive the message.
---@param functionName string @Name of this object's __CLIENT_CALL__ receiver function.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values follow receiver declaration order; at most 8.
function sg.ClientScriptObject:CallOwner(playerId,functionName,...) end

-- Calls a __SERVER_CALL__ function registered on the specified ServerScriptObject by name and arguments. The receiver is the sending ClientScriptObject, and the first argument is the receiving ServerScriptObject. Choose RequestServer if you need call completion.
---@param target sg.ServerScriptObject @Running object reference that declares the server receiver function.
---@param functionName string @Exact function name registered with __SERVER_CALL__ .
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values match receiver declaration order; at most 8.
function sg.ClientScriptObject:CallServer(target,functionName,...) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.ClientScriptObject:CastByType(type) end

-- 
---@return table @
function sg.ClientScriptObject:GetLua() end

-- 
---@param message string @
function sg.ClientScriptObject:Log(message) end

-- Calls a __SERVER_REQUEST__ function on the specified ServerScriptObject and receives a call-completion bool through a callback. The bool reports completion of the function invocation and path. It is not a return channel for game data from the server function or for whether a reward was granted.
---@param target sg.ServerScriptObject @Server runtime object that declares the request receiver function.
---@param functionName string @Name of a function registered with __SERVER_REQUEST__ .
---@param callback function @Pass it in the call form that accepts a callback. Use it when a completion notification is needed; it receives one call-completion boolean.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values are delivered to the receiver function; at most 8.
function sg.ClientScriptObject:RequestServer(target,functionName,callback,...) end

-- 
---@param active boolean @
function sg.ClientScriptObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.ClientScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (Collider)

---@class sg.Collider @A Collider is a shape used for collisions and Triggers. It has a different role from Rigidbody mass and forces; a static Collider does not require a Rigidbody. Shape-specific settings such as Box size and Sphere radius belong to their concrete types.
---@field attachedRigidbody sg.Rigidbody @Gets the physical body attached to this Collider.
---@field bounds sg.Bounds @The world-space axis-aligned bounds enclosing this Collider.
---@field enabled boolean @Whether the collision shape is enabled.
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @Sets whether it is used as a Trigger instead of producing a collision response.
---@field material sg.PhysicMaterial @Gets or sets the individual PhysicMaterial used by this Collider.
---@field name string @
---@field sharedMaterial sg.PhysicMaterial @Reads or sets the PhysicMaterial asset shared by the Collider.
---@field transform sg.Transform @
sg.Collider = class()

-- Finds the point on the Collider shape closest to a given world position.
---@param point sg.Vector3 @World position to compare distances against
---@return sg.Vector3 @Vector3: the nearest world point on the actual Collider.
function sg.Collider:ClosestPoint(point) end

-- Finds the closest point on the bounds enclosing the Collider.
---@param position sg.Vector3 @World position to compare
---@return sg.Vector3 @Vector3: the nearest point on the Collider's world bounds.
function sg.Collider:ClosestPointOnBounds(position) end

-- Tests a Ray intersection against only this selected Collider.
---@param ray sg.Ray @Ray with an origin and direction
---@param maxDistance number @Maximum query distance; this example uses 10
---@return boolean, sg.RaycastHit @The first value is a boolean indicating intersection. Use the second RaycastHit as actual hit information only when the first value is true. A second value may exist even when false, so a nil check alone does not establish success.
function sg.Collider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (Collision)

---@class sg.Collision @Collision provides the other object, relative velocity, and impulse. It differs from the Collider argument of a Trigger callback and does not itself perform collision detection or create a new collision.
---@field collider sg.Collider @Gets the other Collider hit in this collision.
---@field gameEntity sg.GameEntity @Gets the other object in the collision as a GameEntity.
---@field impulse sg.Vector3 @The total impulse applied to resolve contacts in this collision pair.
---@field relativeVelocity sg.Vector3 @The relative linear velocity between the two colliding objects.
---@field rigidbody sg.Rigidbody @Gets the Rigidbody attached to the other object in the collision.
---@field transform sg.Transform @Gets the Transform of the other physical object in the collision.
sg.Collision = class()



-- Auto Generated VGF Lua File (Component)

---@class sg.Component @Component is a common type used by components such as BoxCollider . Add a concrete Component in the Editor and obtain it through a typed Inspector variable or supported Component lookup path. Do not create Component directly in Lua.
---@field gameEntity sg.GameEntity @Reads the GameEntity that owns this Component.
---@field name string @Reads the name of this Component's owning GameEntity.
---@field transform sg.Transform @Reads the Transform reference of the Entity that owns this Component.
sg.Component = class()



-- Auto Generated VGF Lua File (Cursor)

---@class sg.Cursor @Cursor is a cursor-control object prepared when InputService initializes. Do not create it directly. It stores the lock and visibility states and applies them to the screen cursor when the platform supports control and the app has control authority. Its role differs from InputLocks , which manages input Action blocks.
---@field isCaptured boolean @Whether the stored lock mode is Locked.
---@field isConfined boolean @Whether the stored lock mode is Confined.
---@field IsMeaningfulPlatform boolean @Whether the current PlatformService classification is not Mobile.
---@field isPointer boolean @Whether a cursor configured as visible is not Locked.
---@field isVisible boolean @Whether Cursor is stored as visible.
---@field LockState sg.CursorLockMode @The lock mode stored by Cursor.
---@field OnChanged sg.Events.EventVoid @Announces a stored lock or visibility change, or reapplication when control authority returns.
sg.Cursor = class()

-- Changes the stored icon to a nil texture, hotspot (0, 0), and default Auto mode. It is not an Undo that restores a previously used custom icon. It also preserves lock mode and visibility, so do not use it as a call to show a hidden cursor.
function sg.Cursor:ResetIcon() end

-- Use this when both values must change together. Update stored state and its application flow through this method instead of assigning properties directly.
---@param lockState sg.CursorLockMode @The requested mode: None, Locked, or Confined.
---@param visible boolean @Visibility to store.
function sg.Cursor:Set(lockState,visible) end

-- This uses the same settings path as Set(sg.CursorLockMode.Locked, false) . It updates both stored mode and visibility; it does not return acknowledgement that the operating system captured the pointer.
function sg.Cursor:SetCaptured() end

-- This method preserves the currently stored visibility. Passing false sets None; it does not restore an arbitrary earlier mode. Use Set or SetPointer to change visibility as well.
---@param confined boolean @True selects Confined; false selects None.
function sg.Cursor:SetConfined(confined) end

-- This uses the same settings path as Set(sg.CursorLockMode.None, false) . It does not merely turn visibility off while preserving the previous lock mode. Even if the previous state was Locked, the stored mode becomes None.
function sg.Cursor:SetHidden() end

-- Stores a Texture2D, hotspot, and mode for the cursor. This setting does not also change the lock mode or visibility. To prepare the cursor to be visible, follow the contract for SetPointer or Set .
---@param texture sg.Texture2D @Asset reference to use; nil selects the default cursor.
---@param hotspot sg.Vector2 @Pixel offset from the texture's upper-left corner.
---@param mode sg.CursorMode @Defaults to Auto. Pass the named value Auto or ForceSoftware.
function sg.Cursor:SetIcon(texture,hotspot,mode) end

-- Stores a Texture2D, hotspot, and mode for the cursor. This setting does not also change the lock mode or visibility. To prepare the cursor to be visible, follow the contract for SetPointer or Set .
---@param texture sg.Texture2D @Asset reference to use; nil selects the default cursor.
---@param hotspot sg.Vector2 @Pixel offset from the texture's upper-left corner.
function sg.Cursor:SetIcon(texture,hotspot) end

-- Omitting both arguments selects Confined and visible. SetPointer(false) selects None and visible. Passing false as the second argument can select hidden despite the method name. The isPointer getter checks whether the stored cursor is visible and not Locked, so Confined can also yield true.
---@param confined boolean @True selects Confined; false selects None. Defaults to true when omitted.
---@param visible boolean @Visibility. Defaults to true when omitted.
function sg.Cursor:SetPointer(confined,visible) end

-- Omitting both arguments selects Confined and visible. SetPointer(false) selects None and visible. Passing false as the second argument can select hidden despite the method name. The isPointer getter checks whether the stored cursor is visible and not Locked, so Confined can also yield true.
---@param confined boolean @True selects Confined; false selects None. Defaults to true when omitted.
function sg.Cursor:SetPointer(confined) end

-- Omitting both arguments selects Confined and visible. SetPointer(false) selects None and visible. Passing false as the second argument can select hidden despite the method name. The isPointer getter checks whether the stored cursor is visible and not Locked, so Confined can also yield true.
function sg.Cursor:SetPointer() end



-- Auto Generated VGF Lua File (CustomProperties)

---@class sg.CustomProperties @Stores Game-added state under string keys. One key holds a value of one type; calling a setter for another type replaces the existing type and value. Choose a numeric setter explicitly for the intended type.
---@field OnPropertyChanged sg.Events.EventString @Receives the changed key when a key is added, changed, or deleted.
sg.CustomProperties = class()

-- Reads the value without changing it. A stored false is a valid value, and a key created by SetString(key, nil) may return nil. Do not use if props:Get(key) then to check existence. The last successful setter determines the return type, so Scripts sharing a key should agree on its type.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@return any @If the key is absent, returns nil. Otherwise returns a value matching the stored type: boolean for Bool; a number for Int, Float, or Double; a string or nil for String; and the corresponding math value for Vector2/3/4 or Color. Long returns a 64-bit integer value; do not treat its representation and precision as identical to an ordinary Lua number.
function sg.CustomProperties:Get(key) end

-- Existence differs from the result of Get. The example creates a string entry with a nil value to show that Has=true and Get=nil can both hold. Use this to check for a new practice key or confirm that an entry is gone after removal.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@return boolean @Returns true if an entry exists under the key, or false otherwise. An entry still exists when its value is false or a null string.
function sg.CustomProperties:Has(key) end

-- Removes the entry itself instead of resetting its stored value to a default. On success, OnPropertyChanged receives the deleted key, and Has(key) is false inside the callback. Removing an absent key again is not a new change.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@return boolean @Returns true when an existing entry is deleted. An absent key returns false and raises no change event.
function sg.CustomProperties:Remove(key) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value boolean @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value string @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector2 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector3 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector4 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Set accepts Bool, String, Vector2, Vector3, Vector4, and Color values. You cannot pass a number directly as in props:Set(key, 42) ; use SetInt, SetFloat, SetDouble, or SetLong for numbers.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Color @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:Set(key,value) end

-- Stores true or false. False is an existing valid value, not deletion or an unset marker. The example reads false and then checks that Has is true. Pass a boolean rather than the number 0 or the string "false".
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value boolean @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetBool(key,value) end

-- Stores the r, g, b, and a components of Color . The example explicitly sets alpha to 1. A Color key is not automatically applied to a Material or UI color; use a separate API call to apply it to the rendering object. Do not assume the Color passed to this setter is the result of a color-space conversion or range adjustment.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Color @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetColor(key,value) end

-- Stores a finite double. NaN and infinity are rejected. Unlike the approximate comparison used for Float, change detection uses equality of same-type values.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value number @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetDouble(key,value) end

-- Accepts a finite number within the float range. NaN, infinity, and values outside the float range cause a call error. Storage converts to single precision, so it does not preserve every Lua real number exactly.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value number @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetFloat(key,value) end

-- Use an integer from -2147483648 through 2147483647. An out-of-range value may cause a call error. Do not rely on automatic conversion of a fractional input; pass a value chosen as an integer before the call.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value integer @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetInt(key,value) end

-- Accepts int64 values and integer Lua numbers. The Lua 5.1 number conversion path accepts only finite integers with absolute value at most 9007199254740991. Distinguish the long storage range from the range safely passed by ordinary Lua numbers. Writing a large integer as a decimal literal does not by itself provide an exact 64-bit input.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value integer @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetLong(key,value) end

-- Stores the supplied string. An empty string is a valid value; distinguish it from an empty key. Passing nil as the value can leave a string entry present while Get returns nil, so use Remove to delete an entry.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value string @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetString(key,value) end

-- Stores the x and y components of a Vector2 value. Create it with the matching constructor, such as sg.Vector2.New(1, 2) . Passing an arbitrary {x=1, y=2} table is not part of the contract. Storing this custom value does not automatically apply it to a UI position or input direction.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector2 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetVector2(key,value) end

-- Stores the x, y, and z components of a Vector3 value. The Script using the key determines whether the value represents coordinates, direction, or something else, and its units. SetVector3 does not move an Entity or convert between world and local coordinates. The example compares the components after storing them.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector3 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetVector3(key,value) end

-- Stores the x, y, z, and w components of Vector4. Specify all four with sg.Vector4.New(1, 2, 3, 4) . Although Quaternion and Color also have four components, their stored types and meanings differ. This is not a method for setting rotation.
---@param key string @The exact key name. Use a nonempty string as in the example.
---@param value sg.Vector4 @The value to store. A different previous type is replaced.
---@return boolean @A processed write with a valid key returns true, possibly even for the same value. Empty or whitespace-only keys return false. Distinguish errors in argument type or numeric range conversion from a false return.
function sg.CustomProperties:SetVector4(key,value) end



-- Auto Generated VGF Lua File (DataStore)

---@class sg.DataStore @A store reference returned by DataStoreService.GetDataStore . It handles values by entry Key within one store code. There is no Lua constructor to create it directly.
sg.DataStore = class()

-- Reads the value stored under a Key. It uses a valid cache for the same Key updated by a recent response; otherwise it queries the platform. The current cache remains valid for about four seconds after update.
---@param key string @Entry Key with 1–50 ASCII letters, digits, _ , or - after normalization.
---@param callback function @Result handler of the form function(code, message, value) .
function sg.DataStore:GetAsync(key,callback) end

-- Queries the stored value of a version specified by Key and version. A query does not restore the current value to that historical version. Changing the current Key value requires a separate write and an associated change policy.
---@param key string @Entry Key to query.
---@param version integer @Version identifier obtained from ListVersionsAsync .
---@param callback function @function(code, message, value, metadata) .
function sg.DataStore:GetVersionAsync(key,version,callback) end

-- Requests that the platform search for a version by Key and timestamp. The API passes timestamp through as the time-search argument, and the callback receives the value and metadata of the version chosen by the platform. This query does not restore the current value to a historical value.
---@param key string @Entry Key to query.
---@param timestamp integer @Time-search value verified against the platform contract.
---@param callback function @function(code, message, value, metadata) .
function sg.DataStore:GetVersionAtTimeAsync(key,timestamp,callback) end

-- Requests that the data platform apply an increment to a numeric Key. It sends the increment amount itself rather than reading a value locally, adding to it, and calling SetAsync . It checks store information first and, unlike a write, does not automatically try to create the store if lookup fails.
---@param key string @Entry Key with 1–50 ASCII letters, digits, _ , or - after normalization.
---@param delta number @Increment amount to send to the platform.
---@param callback function @Result handler of the form function(code, message, value) .
function sg.DataStore:IncreaseAsync(key,delta,callback) end

-- Requests a paged list of entry Keys matching a prefix. It does not return their values. Read each Key's value with a separate GetAsync request.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListKeysAsync(callback) end

-- Requests a paged list of entry Keys matching a prefix. It does not return their values. Read each Key's value with a separate GetAsync request.
---@param prefix string @Use the corresponding overload above when omitted. Search prefix for Keys, with 1–50 ASCII letters, digits, _ , or - after normalization. The no-prefix overload is bound but fails validation with an empty prefix.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListKeysAsync(prefix,callback) end

-- Requests a paged list of entry Keys matching a prefix. It does not return their values. Read each Key's value with a separate GetAsync request.
---@param prefix string @Use the corresponding overload above when omitted. Search prefix for Keys, with 1–50 ASCII letters, digits, _ , or - after normalization. The no-prefix overload is bound but fails validation with an empty prefix.
---@param cursor string @Use the corresponding overload above when omitted. Use an empty string for the first request, then pass the prior response's page.cursor unchanged.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListKeysAsync(prefix,cursor,callback) end

-- Requests a paged list of entry Keys matching a prefix. It does not return their values. Read each Key's value with a separate GetAsync request.
---@param prefix string @Use the corresponding overload above when omitted. Search prefix for Keys, with 1–50 ASCII letters, digits, _ , or - after normalization. The no-prefix overload is bound but fails validation with an empty prefix.
---@param cursor string @Use the corresponding overload above when omitted. Use an empty string for the first request, then pass the prior response's page.cursor unchanged.
---@param size integer @Use the corresponding overload above when omitted. Request size, constrained to 1–100 before sending.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListKeysAsync(prefix,cursor,size,callback) end

-- Queries the version list for one entry Key. Each item contains version and createdAt, but not the stored value. Read a version's value by passing that version to GetVersionAsync .
---@param key string @Entry Key to query, checked against the ordinary Key format after normalization.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListVersionsAsync(key,callback) end

-- Queries the version list for one entry Key. Each item contains version and createdAt, but not the stored value. Read a version's value by passing that version to GetVersionAsync .
---@param key string @Entry Key to query, checked against the ordinary Key format after normalization.
---@param lastVersion integer @Last-version basis passed to the platform; defaults to 0 when omitted.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListVersionsAsync(key,lastVersion,callback) end

-- Queries the version list for one entry Key. Each item contains version and createdAt, but not the stored value. Read a version's value by passing that version to GetVersionAsync .
---@param key string @Entry Key to query, checked against the ordinary Key format after normalization.
---@param lastVersion integer @Last-version basis passed to the platform; defaults to 0 when omitted.
---@param size integer @Request size; defaults to 50 and is constrained to 1–100 before sending.
---@param callback function @function(code, message, page) .
function sg.DataStore:ListVersionsAsync(key,lastVersion,size,callback) end

-- Requests deletion of one entry Key on the platform. It does not delete the store itself or all Keys sharing a prefix. On a normal deletion response, the same DataStore reference also removes its cached entry for that Key.
---@param key string @Entry Key to delete, with 1–50 ASCII letters, digits, _ , or - after normalization.
---@param callback function @function(code, message) handler for the deletion response.
function sg.DataStore:RemoveAsync(key,callback) end

-- Requests deletion of the version specified by Key and version on the platform. Distinguish it from RemoveAsync , which deletes the entire Key. Do not assume that deleting a version automatically changes the current value to another version or restores a previous state.
---@param key string @Entry Key to which the version being deleted belongs.
---@param version integer @Version identifier to delete; use the value obtained from the list without conversion.
---@param callback function @function(code, message) .
function sg.DataStore:RemoveVersionAsync(key,version,callback) end

-- Requests storage of a value under a Key. It checks store information before writing and may try to create the store if lookup fails. This behavior does not bypass the platform's creation permissions or policies.
---@param key string @Entry Key with 1–50 ASCII letters, digits, _ , or - after normalization.
---@param value any @Scalar value to store.
---@param callback function @Result handler of the form function(code, message, value) .
function sg.DataStore:SetAsync(key,value,callback) end



-- Auto Generated VGF Lua File (DataStoreService)

---@class sg.DataStoreService @This is the data storage access point for the current Room. Get the Service from this.serviceApi.dataStoreService , then specify a store code to obtain a DataStore reference. Read and write actual keys through the returned DataStore.
sg.DataStoreService = class()

-- Normalizes and validates the store code, then returns a DataStore reference for that code. Requests with the same normalized code on the same Service return the same stored reference.
---@param datastoreCode string @Store identifier code. After normalization, only 1–50 ASCII letters, digits, _ , and - are allowed.
---@return sg.DataStore @Returns a DataStore for a valid code; for an invalid code, logs an error and returns nil . It is not a boolean indicating whether the store exists on the platform.
function sg.DataStoreService:GetDataStore(datastoreCode) end



-- Auto Generated VGF Lua File (DataTableService)

---@class sg.DataTableService @Access this service through ServiceApi.dataTableService . Each CSV file supplies one sheet, which you select by its registered Key. This is separate from per-Player storage and the persistent storage of DataStoreService .
sg.DataTableService = class()

-- The first return value is a bool, and the second is a DataTableSheet. If you assign the call to only one variable, you receive the bool rather than the sheet. A registered Key does not have to match the file name; look it up using the exact string. An unknown Key produces an error log and returns false, nil. Do not use nil as a valid lookup Key.
---@param key string @Exact Key registered in the Project/Game data tables
---@return boolean, sg.DataTableSheet @
function sg.DataTableService:GetSheet(key) end



-- Auto Generated VGF Lua File (DataTableSheet)

---@class sg.DataTableSheet @The second return value from DataTableService.GetSheet . Do not create it in a Scene or with sg.DataTableSheet.new() . Check found, sheet together before use.
---@field RowCount integer @Reads the number of parsed data rows.
---@field TableKey string @Reads the Key under which this sheet was registered.
sg.DataTableSheet = class()

-- Preserves CSV column order and includes the ID field. Field names are case sensitive. Unnamed columns are omitted during parsing, so do not expect to access an empty CSV header by the same index.
---@return string[] @Lua table · A one-based list of strings. Check for an empty table or nil if creation was not ready.
function sg.DataTableSheet:GetFieldNameList() end

-- Returns IDs in the order they first appear, with each unique ID appearing only once. A numeric list index is neither a row ID nor a zero-based row number for asynchronous loading.
---@return string[] @Lua table · A one-based list of strings. Check for an empty table or nil if creation was not ready.
function sg.DataTableSheet:GetIdList() end

-- The first return value indicates success; the second is the row table. If the CSV has a field named ID, that column is used as the ID; otherwise the first valid field is used. ID1 and id1 differ. Do not expect leading or trailing whitespace in an ID cell to be trimmed automatically.
---@param id string @Exact nonblank row ID, for example ID2.
---@return boolean, table @
function sg.DataTableSheet:GetRecord(id) end



-- Auto Generated VGF Lua File (DebugDraw)

---@class sg.DebugDraw @Requests a line between two points, a direction vector, or the outline of a sphere, box, cylinder, or frustum. This is a diagnostic tool for visually comparing positions calculated by Game logic. Drawing functions return nothing; do not store their result as a success boolean or created object.
---@field isAvailable boolean @Whether this environment includes a DebugDraw drawing implementation.
sg.DebugDraw = class()

-- start and end are both world coordinates. Do not confuse the endpoint with a direction vector. The example requests a line of length three along X at height one. If you have only a direction and length, compute an endpoint or use DrawRay .
---@param startPoint sg.Vector3 @
---@param endPoint sg.Vector3 @
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawLine(startPoint,endPoint,color,duration,depthTest) end

-- origin is the world-space start, and direction contains both direction and length. The endpoint is origin + direction . This call does not automatically normalize the vector to length one. The example extends three units from (1, 1, 0) to (1, 1, 3). It does not perform a physics raycast or return a hit result.
---@param origin sg.Vector3 @World-space origin.
---@param direction sg.Vector3 @Direction and length; adding it to origin gives the endpoint.
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawRay(origin,direction,color,duration,depthTest) end

-- size is the full extent, not halfExtents. The drawing calculation halves it and applies rotation to find the corners. If any size component is zero or less, nothing is drawn.
---@param center sg.Vector3 @World-space center.
---@param size sg.Vector3 @Full extent, with all three components greater than zero.
---@param rotation sg.Quaternion @Rotation of the box's local axes.
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawWireBox(center,size,rotation,color,duration,depthTest) end

-- The local Y axis after rotation is the cylinder's central axis. Circles are placed height/2 above and below the center and joined by four side lines. height is the full height. A radius or height of zero or less draws nothing.
---@param center sg.Vector3 @World-space center.
---@param radius number @Radius greater than zero.
---@param height number @Full height greater than zero.
---@param rotation sg.Quaternion @Rotation that determines the local Y-axis direction.
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawWireCylinder(center,radius,height,rotation,color,duration,depthTest) end

-- origin is the viewpoint, and local +Z after rotation gives the viewing direction. fieldOfView is the vertical angle in degrees. nearDistance and farDistance are distances from the origin to those planes, and aspect is width divided by height.
---@param origin sg.Vector3 @World-space viewpoint.
---@param rotation sg.Quaternion @Viewing rotation for local +Z.
---@param fieldOfView number @Vertical field of view in degrees, greater than zero and less than 180.
---@param nearDistance number @Near-plane distance greater than zero.
---@param farDistance number @Far-plane distance greater than nearDistance.
---@param aspect number @Width-to-height ratio greater than zero.
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawWireFrustum(origin,rotation,fieldOfView,nearDistance,farDistance,aspect,color,duration,depthTest) end

-- Draws three circles on the XY, YZ, and ZX planes around the same center. Each circle has 32 line segments. It does not create a filled sphere or Collider. A radius of zero or less draws nothing, still with no return value.
---@param center sg.Vector3 @World-space center.
---@param radius number @Radius greater than zero.
---@param color sg.Color @Line color; the example uses opaque green.
---@param duration number @Display duration in seconds; zero lasts one frame.
---@param depthTest boolean @If true, nearer objects can occlude the line. The example uses false.
function sg.DebugDraw.DrawWireSphere(center,radius,color,duration,depthTest) end



-- Auto Generated VGF Lua File (Entity)

---@class sg.Entity @Entity is a base object type that provides an object name and type checking. Read a concrete object's name through name , and use CastByType to check whether it can be treated as a particular type. Active state and parent changes are features of GameEntity or ScriptObject . Player and Inventory do not have those active and parent APIs. Entity is not instantiated directly; use a reference to a concrete Scene object or one returned by an API.
---@field name string @Reads the referenced object's current name.
sg.Entity = class()

-- Checks whether an Entity belongs to a specified type and returns the object as well.
---@generic T
---@param type T @A public type obtained with typeof, for example typeof(sg.UI.UIObject) .
---@return boolean, T @Returns true and the same object reference if the object belongs to the requested type. Otherwise returns false and nil. The Lua return order is success bool, then object reference; receiving only one value yields the bool.
function sg.Entity:CastByType(type) end



-- Auto Generated VGF Lua File (EnvironmentService)

---@class sg.EnvironmentService @EnvironmentService connects the current Game's environment configuration. In public Lua, get RenderSetting through renderSetting , then use the supported ambient light, fog, and skybox APIs. Reading the service getter does not create a new environment object or apply settings.
---@field renderSetting sg.RenderSetting @Get the RenderSetting reference configured on EnvironmentService.
sg.EnvironmentService = class()



-- Auto Generated VGF Lua File (ButtonActionEvent)

---@class sg.Events.ButtonActionEvent @This Event delivers a string and a ButtonState as two arguments. Do not read the state as a true/false value or assume the string action name is a physical key name. This form also has no argument for pointer position or ID.
sg.Events.ButtonActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState) @
function sg.Events.ButtonActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState) @
function sg.Events.ButtonActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ButtonClickedEvent)

---@class sg.Events.ButtonClickedEvent @This is the argument-free click Event obtained from Button.onClick . Subscribe to the Event on an actual Button reference; do not create or fire a new Event directly in Lua.
sg.Events.ButtonClickedEvent = class()

-- 
---@param listener fun() @
function sg.Events.ButtonClickedEvent:AddListener(listener) end

-- 
---@param listener fun() @
function sg.Events.ButtonClickedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ButtonPositionActionEvent)

---@class sg.Events.ButtonPositionActionEvent @This input Event form delivers an Action name, state, position, and pointer ID. Obtain and subscribe to the Event reference provided by InputService. It is not a form for creating or firing a new Event directly in Lua.
sg.Events.ButtonPositionActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ButtonPositionActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ButtonPositionActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterBuffEvent)

---@class sg.Events.CharacterBuffEvent @This framework Event type delivers Character and Buff arguments in that order. The contract of the owning Buff Event property determines whether it fires on application, removal, freezing, or return.
sg.Events.CharacterBuffEvent = class()

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.CharacterBuffEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.CharacterBuffEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterEvent)

---@class sg.Events.CharacterEvent @This subscription type passes one Character to its callback. Its actual provider, Character.OnCharacterAppearanceReady , passes the Character whose initial appearance preparation is complete. Check the corresponding property on the owning object for the Event's firing condition.
sg.Events.CharacterEvent = class()

-- 
---@param listener fun(argument1: sg.Character) @
function sg.Events.CharacterEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character) @
function sg.Events.CharacterEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterUIReadyEvent)

---@class sg.Events.CharacterUIReadyEvent @This system UI assignment event passes a Character followed by a UIEntity. Obtain it from CharacterUIService.OnCharacterUIReady to observe system UI assignment on each Client.
sg.Events.CharacterUIReadyEvent = class()

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @
function sg.Events.CharacterUIReadyEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @
function sg.Events.CharacterUIReadyEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ClickedPositionActionEvent)

---@class sg.Events.ClickedPositionActionEvent @This input event form passes the Action name and position of a recognized click. Obtain and subscribe to the event reference provided by InputService. It is not a form for creating or directly emitting a new event from Lua.
sg.Events.ClickedPositionActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ClickedPositionActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ClickedPositionActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventBoolean)

---@class sg.Events.EventBoolean @A basic Event type that passes true or false. A true value alone does not mean that a button was pressed or an operation succeeded. The actual provider determines the precise meaning of the state and when the Event fires.
sg.Events.EventBoolean = class()

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.EventBoolean:AddListener(listener) end

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.EventBoolean:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventFloat)

---@class sg.Events.EventFloat @A basic Event type that passes a float value. The type name does not specify the value's unit, allowed range, or whether it is a current value or a change. Do not assume it is a 0–1 ratio or a time value.
sg.Events.EventFloat = class()

-- 
---@param listener fun(argument1: number) @
function sg.Events.EventFloat:AddListener(listener) end

-- 
---@param listener fun(argument1: number) @
function sg.Events.EventFloat:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventInteger)

---@class sg.Events.EventInteger @A basic Event type that passes one integer. Check the provider's contract to determine whether the integer represents a score, count, state number, or change. The numeric type alone does not establish its game-data meaning.
sg.Events.EventInteger = class()

-- 
---@param listener fun(argument1: integer) @
function sg.Events.EventInteger:AddListener(listener) end

-- 
---@param listener fun(argument1: integer) @
function sg.Events.EventInteger:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventString)

---@class sg.Events.EventString @This subscription Event passes one string as its callback argument. The type alone does not determine what the string means. For example, the argument of CustomProperties.OnPropertyChanged is the changed key, while the argument of BubblyzService.OnPropertyChanged is the name of a property announced by that Service. Check the member providing the Event for its firing time and the meaning of the string.
sg.Events.EventString = class()

-- 
---@param listener fun(argument1: string) @
function sg.Events.EventString:AddListener(listener) end

-- 
---@param listener fun(argument1: string) @
function sg.Events.EventString:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventVoid)

---@class sg.Events.EventVoid @A framework event type that notifies listeners without arguments. For example, reading Room.OnFinishMatch gives this event reference. Creator code does not create or directly emit a new EventVoid.
sg.Events.EventVoid = class()

-- 
---@param listener fun() @
function sg.Events.EventVoid:AddListener(listener) end

-- 
---@param listener fun() @
function sg.Events.EventVoid:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemChangedEvent)

---@class sg.Events.ItemChangedEvent @This subscription type receives an Item and an integer change amount in order. The owning Inventory and Player are not callback arguments. delta is the actual change amount; if you need the current total quantity, read amount from a valid Item.
sg.Events.ItemChangedEvent = class()

-- 
---@param listener fun(argument1: sg.Item, argument2: integer) @
function sg.Events.ItemChangedEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Item, argument2: integer) @
function sg.Events.ItemChangedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemEvent)

---@class sg.Events.ItemEvent @This framework Event type delivers an Item argument. It reports events such as the start of use on an Item. The contract of the owning Item Event property determines when a particular ItemEvent fires.
sg.Events.ItemEvent = class()

-- 
---@param listener fun(argument1: sg.Item) @
function sg.Events.ItemEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Item) @
function sg.Events.ItemEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemPickupEvent)

---@class sg.Events.ItemPickupEvent @This subscription type receives an item ID string and an acquired quantity in order. The string is not an Item reference. Keep the owning Inventory and Player on the side where the Event was obtained; they are not passed again to the callback.
sg.Events.ItemPickupEvent = class()

-- 
---@param listener fun(argument1: string, argument2: integer) @
function sg.Events.ItemPickupEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: integer) @
function sg.Events.ItemPickupEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (LuaEventArgs)

---@class sg.Events.LuaEventArgs @Declaring argument types in LuaScript, such as sg.Event.new(Type.int) , creates a local Event for runtime use. Do not instantiate it by its type name. Put the declaration at the top level of the file, and connect listeners and fire the Event in an execution function such as OnStart .
sg.Events.LuaEventArgs = class()

-- 
---@param listener function @
function sg.Events.LuaEventArgs:AddListener(listener) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
function sg.Events.LuaEventArgs:Call(argument1) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
---@param argument5 any @Fifth value in forms with at least five arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
---@param argument5 any @Fifth value in forms with at least five arguments.
---@param argument6 any @Sixth value in forms with at least six arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
---@param argument5 any @Fifth value in forms with at least five arguments.
---@param argument6 any @Sixth value in forms with at least six arguments.
---@param argument7 any @Seventh value in forms with at least seven arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
---@param argument5 any @Fifth value in forms with at least five arguments.
---@param argument6 any @Sixth value in forms with at least six arguments.
---@param argument7 any @Seventh value in forms with at least seven arguments.
---@param argument8 any @Eighth value in forms with at least eight arguments.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7,argument8) end

-- Calls the handlers connected to this Event and passes the declared arguments in order. Calls made before a listener is connected are not stored for later delivery. If network communication is required, set up a separate Network Call .
---@param argument1 any @First value in every call form.
---@param argument2 any @Second value in forms with at least two arguments.
---@param argument3 any @Third value in forms with at least three arguments.
---@param argument4 any @Fourth value in forms with at least four arguments.
---@param argument5 any @Fifth value in forms with at least five arguments.
---@param argument6 any @Sixth value in forms with at least six arguments.
---@param argument7 any @Seventh value in forms with at least seven arguments.
---@param argument8 any @Eighth value in forms with at least eight arguments.
---@param argument9 any @Last value in the nine-argument form.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7,argument8,argument9) end

-- 
---@param listener function @
function sg.Events.LuaEventArgs:RemoveListener(listener) end



-- Auto Generated VGF Lua File (LuaEventVoid)

---@class sg.Events.LuaEventVoid @An argument-free local Event declared with sg.Event.new() . Use it when you only need to signal that something happened. To pass a value as well, declare a typed event for LuaEventArgs .
sg.Events.LuaEventVoid = class()

-- 
---@param listener fun() @
function sg.Events.LuaEventVoid:AddListener(listener) end

-- Emits the current Event and runs its connected argument-free handlers. A signal emitted before subscription is not replayed to a handler connected later. It does not send a remote notification or synchronize state.
function sg.Events.LuaEventVoid:Call() end

-- 
---@param listener fun() @
function sg.Events.LuaEventVoid:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PieceChangedEvent)

---@class sg.Events.PieceChangedEvent @This event type passes the previous and current main Piece references. Obtain a reference from an event property on an owning object, such as OnMainPieceChanged . Do not create a new event with a public constructor and assign it to an Assembly property.
sg.Events.PieceChangedEvent = class()

-- 
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.PieceChangedEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.PieceChangedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PieceEvent)

---@class sg.Events.PieceEvent @This event type passes one Piece. Obtain a reference from an event property on an owning object, such as OnPieceAdded . Do not create a new event with a public constructor and assign it to an Assembly property.
sg.Events.PieceEvent = class()

-- 
---@param listener fun(argument1: sg.Piece) @
function sg.Events.PieceEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Piece) @
function sg.Events.PieceEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PlayerEvent)

---@class sg.Events.PlayerEvent @This subscription Event passes one Player to its callback. Obtain a reference of this type from PlayerService.OnPlayerJoin, OnPlayerReady, or OnPlayerLeave. The callback's Player is the subject of that event. Character creation and removal are received without arguments through Player.OnCharacterCreated and Player.OnCharacterDestroying .
sg.Events.PlayerEvent = class()

-- 
---@param listener fun(argument1: sg.Player) @
function sg.Events.PlayerEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Player) @
function sg.Events.PlayerEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PlayerStringEvent)

---@class sg.Events.PlayerStringEvent @The first argument is a Player reference and the second is a string. This signature does not take two Player IDs or a Character and a string. The actual event provider must define what the string means. Do not invent a chat receipt or nickname change event from this type alone.
sg.Events.PlayerStringEvent = class()

-- 
---@param listener fun(argument1: sg.Player, argument2: string) @
function sg.Events.PlayerStringEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Player, argument2: string) @
function sg.Events.PlayerStringEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ScrollRectEvent)

---@class sg.Events.ScrollRectEvent @Obtain this Event from ScrollRect.onValueChanged . The callback function(position) receives one Vector2 scroll position. It does not automatically receive velocity, mouse position, or the ScrollRect object as additional arguments.
sg.Events.ScrollRectEvent = class()

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.ScrollRectEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.ScrollRectEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SliderEvent)

---@class sg.Events.SliderEvent @This event form is obtained from Slider.onValueChanged . It passes the changed actual value as a number to the callback function(value). It does not automatically pass the Slider component or a normalized ratio.
sg.Events.SliderEvent = class()

-- 
---@param listener fun(argument1: number) @
function sg.Events.SliderEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: number) @
function sg.Events.SliderEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent)

---@class sg.Events.SubscriptionEvent @Connects and removes argument-free handlers for an Event. Obtain the Event from your own sg.Event.new() declaration or the applicable feature API. There is no need to create the subscription type itself.
sg.Events.SubscriptionEvent = class()

-- Registers an argument-free Lua function to run when the Event fires. Keep the function in a variable so the same reference can later be removed. Calling AddListener does not emit the Event.
---@param listener fun() @A function() reference to run when the Event fires.
function sg.Events.SubscriptionEvent:AddListener(listener) end

-- Uses the function reference previously registered with this Event to disconnect it. A new anonymous function with identical code is not the function registered earlier. Keep and reuse the reference passed to AddListener .
---@param listener fun() @The same argument-free function reference registered with this Event.
function sg.Events.SubscriptionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEventArgs)

---@class sg.Events.SubscriptionEventArgs @Connect a Lua function to run when the Event fires, and disconnect it when it should no longer respond. Values delivered by the Event become separate parameters of the listener. For an Event delivering an integer and a string, receive them as function(score, reason) .
sg.Events.SubscriptionEventArgs = class()

-- Registers a function to run when the Event fires. Save the function reference before registering it so you can later disconnect it precisely with RemoveListener .
---@param listener function @A Lua function reference that receives values in the Event's argument order.
function sg.Events.SubscriptionEventArgs:AddListener(listener) end

-- Removes the connection for a Lua function reference previously registered on this Event. If the same function was registered multiple times, it removes all registrations for that function. This does not remove subscriptions for other functions.
---@param listener function @The Lua function reference kept from registration until removal.
function sg.Events.SubscriptionEventArgs:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Boolean)

---@class sg.Events.SubscriptionEvent_Boolean @This is the subscription base for an event with one boolean argument. Obtain an actual event from a property on an object that provides a concrete event derived from this base. Do not create a separate subscription base object or emit it with Invoke.
sg.Events.SubscriptionEvent_Boolean = class()

-- Registers a matching listener function once. Obtain the actual event from Toggle.onValueChanged. Do not create a separate subscription base object or emit it with Invoke.
---@param listener fun(argument1: boolean) @A listener function with the signature function(value)
function sg.Events.SubscriptionEvent_Boolean:AddListener(listener) end

-- Unsubscribes using the same function reference originally registered. Obtain the actual event from Toggle.onValueChanged. Do not create a separate subscription base object or emit it with Invoke.
---@param listener fun(argument1: boolean) @The same registered function reference with the signature function(value)
function sg.Events.SubscriptionEvent_Boolean:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character)

---@class sg.Events.SubscriptionEvent_Character @This subscription type passes one Character to its callback. Its actual provider, Character.OnCharacterAppearanceReady , passes the Character whose initial appearance preparation is complete. Check the corresponding property on the owning object for the Event's firing condition.
sg.Events.SubscriptionEvent_Character = class()

-- This subscription type passes one Character to its callback. Its actual provider, Character.OnCharacterAppearanceReady , passes the Character whose initial appearance preparation is complete. Check the corresponding property on the owning object for the Event's firing condition.
---@param listener fun(argument1: sg.Character) @A receiver function of the form function(character).
function sg.Events.SubscriptionEvent_Character:AddListener(listener) end

-- This subscription type passes one Character to its callback. Its actual provider, Character.OnCharacterAppearanceReady , passes the Character whose initial appearance preparation is complete. Check the corresponding property on the owning object for the Event's firing condition.
---@param listener fun(argument1: sg.Character) @The same Lua function reference used for registration.
function sg.Events.SubscriptionEvent_Character:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_CharacterMoveToResult)

---@class sg.Events.SubscriptionEvent_CharacterMoveToResult @Register and remove a handler for an Event that delivers one CharacterMoveToResult. This type is not an API for directly creating or firing an Event.
sg.Events.SubscriptionEvent_CharacterMoveToResult = class()

-- Registers a function receiving CharacterMoveToResult on the Event. Registration alone does not fire the Event or deliver a previous result again.
---@param listener fun(argument1: sg.CharacterMoveToResult) @Callback function receiving CharacterMoveToResult.
function sg.Events.SubscriptionEvent_CharacterMoveToResult:AddListener(listener) end

-- Disconnects a registered CharacterMoveToResult callback. Pass the same Event and function reference used for registration.
---@param listener fun(argument1: sg.CharacterMoveToResult) @
function sg.Events.SubscriptionEvent_CharacterMoveToResult:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character_Buff)

---@class sg.Events.SubscriptionEvent_Character_Buff @This subscription base type receives Character and Buff arguments in order. The contract of the owning Buff Event property determines whether it fires on application, removal, freezing, or return.
sg.Events.SubscriptionEvent_Character_Buff = class()

-- Registers a function to receive Character and Buff arguments on the Event. The Character and Buff instances are delivered in order. The contract of the owning Buff Event property determines whether it fires on application, removal, freezing, or return.
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.SubscriptionEvent_Character_Buff:AddListener(listener) end

-- Disconnects the same function registered on the Character and Buff Event. The Character and Buff instances are delivered in order. The contract of the owning Buff Event property determines whether it fires on application, removal, freezing, or return.
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.SubscriptionEvent_Character_Buff:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character_UIEntity)

---@class sg.Events.SubscriptionEvent_Character_UIEntity @This system UI assignment event passes a Character followed by a UIEntity. Obtain it from CharacterUIService.OnCharacterUIReady to observe system UI assignment on each Client.
sg.Events.SubscriptionEvent_Character_UIEntity = class()

-- This system UI assignment event passes a Character followed by a UIEntity. Obtain it from CharacterUIService.OnCharacterUIReady to observe system UI assignment on each Client.
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @Signature function(character, ui). Use the same function reference registered for removal.
function sg.Events.SubscriptionEvent_Character_UIEntity:AddListener(listener) end

-- This system UI assignment event passes a Character followed by a UIEntity. Obtain it from CharacterUIService.OnCharacterUIReady to observe system UI assignment on each Client.
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @Signature function(character, ui). Use the same function reference registered for removal.
function sg.Events.SubscriptionEvent_Character_UIEntity:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Collider)

---@class sg.Events.SubscriptionEvent_Collider @This subscription type receives one Collider touched by a Character headbutt. The Character owning the Event is not also passed to the callback. If you subscribe to several Characters, keep each owning Character reference with its subscription.
sg.Events.SubscriptionEvent_Collider = class()

-- Registers a function receiving the collider argument. Obtain the Event reference from Character.OnHeadbutt . The Character that owns the Event is not passed again to the callback. If subscribing to several Characters, keep each owning Character reference with its subscription.
---@param listener fun(argument1: sg.Collider) @A receiver of the form function(collider) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_Collider:AddListener(listener) end

-- Disconnects a function receiving the collider argument. Obtain the Event reference from Character.OnHeadbutt . The Character that owns the Event is not passed again to the callback. If subscribing to several Characters, keep each owning Character reference with its subscription.
---@param listener fun(argument1: sg.Collider) @A receiver of the form function(collider) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_Collider:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Float)

---@class sg.Events.SubscriptionEvent_Float @This is the subscription base for an event with one number argument. Obtain an actual event from a property on an object that provides a concrete event derived from this base. Do not create a separate subscription base object or emit it with Invoke.
sg.Events.SubscriptionEvent_Float = class()

-- Registers a matching listener function once. Obtain the actual event from Slider.onValueChanged. Do not create a separate subscription base object or emit it with Invoke.
---@param listener fun(argument1: number) @A listener function with the signature function(value)
function sg.Events.SubscriptionEvent_Float:AddListener(listener) end

-- Unsubscribes using the same function reference originally registered. Obtain the actual event from Slider.onValueChanged. Do not create a separate subscription base object or emit it with Invoke.
---@param listener fun(argument1: number) @The same registered function reference with the signature function(value)
function sg.Events.SubscriptionEvent_Float:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Integer)

---@class sg.Events.SubscriptionEvent_Integer @This base event type passes one integer. The actual provider's contract determines whether it means a score, count, state number, or delta. Do not assign game-data meaning based on the numeric type alone.
sg.Events.SubscriptionEvent_Integer = class()

-- This base event type passes one integer. The actual provider's contract determines whether it means a score, count, state number, or delta. Do not assign game-data meaning based on the numeric type alone.
---@param listener fun(argument1: integer) @A listener function with the signature function(value)
function sg.Events.SubscriptionEvent_Integer:AddListener(listener) end

-- This base event type passes one integer. The actual provider's contract determines whether it means a score, count, state number, or delta. Do not assign game-data meaning based on the numeric type alone.
---@param listener fun(argument1: integer) @The same function reference registered with the signature function(value)
function sg.Events.SubscriptionEvent_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Item)

---@class sg.Events.SubscriptionEvent_Item @This subscription base type receives an Item argument. It can report notifications such as the start of use on an Item. The contract of the owning Item's Event property determines when an ItemEvent fires.
sg.Events.SubscriptionEvent_Item = class()

-- Registers a function receiving an Item argument on the Event. It can report notifications such as the start of use on an Item. The contract of the owning Item's Event property determines when an ItemEvent fires.
---@param listener fun(argument1: sg.Item) @
function sg.Events.SubscriptionEvent_Item:AddListener(listener) end

-- Disconnects the same function registered on the Item Event. It can report notifications such as the start of use on an Item. The contract of the owning Item's Event property determines when an ItemEvent fires.
---@param listener fun(argument1: sg.Item) @
function sg.Events.SubscriptionEvent_Item:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Item_Integer)

---@class sg.Events.SubscriptionEvent_Item_Integer @This subscription type receives an Item and an integer change amount in order. The owning Inventory and Player are not callback arguments. delta is the actual change amount; if you need the current total quantity, read amount from a valid Item.
sg.Events.SubscriptionEvent_Item_Integer = class()

-- Registers a function receiving item, delta arguments. Obtain the Event reference from Inventory.OnItemChanged . The owning Inventory and Player are not callback arguments. delta is the actual change amount; to get the current total, read amount from a valid Item.
---@param listener fun(argument1: sg.Item, argument2: integer) @A receiver of the form function(item, delta) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_Item_Integer:AddListener(listener) end

-- Disconnects a function receiving item, delta arguments. Obtain the Event reference from Inventory.OnItemChanged . The owning Inventory and Player are not callback arguments. delta is the actual change amount; to get the current total, read amount from a valid Item.
---@param listener fun(argument1: sg.Item, argument2: integer) @A receiver of the form function(item, delta) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_Item_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Piece)

---@class sg.Events.SubscriptionEvent_Piece @This event type passes one Piece. Obtain a reference from an event property on an owning object, such as OnPieceAdded . Do not create a new event with a public constructor and assign it to an Assembly property.
sg.Events.SubscriptionEvent_Piece = class()

-- Registers a Lua callback for the Piece event. The callback signature is function(piece). Registration does not immediately replay existing Pieces or past events. Avoid registering repeatedly, and remove the listener with the same function when no longer needed.
---@param listener fun(argument1: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece:AddListener(listener) end

-- Unsubscribes the same previously registered Piece event callback. Pass the same function reference used for registration. A newly created anonymous function is not the same as the registered function, even if its body is identical. Removing the listener does not cancel a Piece configuration change or undo callbacks already run.
---@param listener fun(argument1: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Piece_Piece)

---@class sg.Events.SubscriptionEvent_Piece_Piece @This event type passes the previous and current main Piece references. Obtain a reference from an event property on an owning object, such as OnMainPieceChanged . Do not create a new event with a public constructor and assign it to an Assembly property.
sg.Events.SubscriptionEvent_Piece_Piece = class()

-- Registers a Lua callback for the Piece event. The callback signature is function(previous, current). Registration does not immediately replay existing Pieces or past events. Avoid registering repeatedly, and remove the listener with the same function when no longer needed.
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece_Piece:AddListener(listener) end

-- Unsubscribes the same previously registered Piece event callback. Pass the same function reference used for registration. A newly created anonymous function is not the same as the registered function, even if its body is identical. Removing the listener does not cancel a Piece configuration change or undo callbacks already run.
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece_Piece:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Player)

---@class sg.Events.SubscriptionEvent_Player @This is the subscription base type for framework Events that pass a Player callback argument. PlayerEvent inherits this type. Creators call AddListener and RemoveListener on an actual Event reference obtained from a Service.
sg.Events.SubscriptionEvent_Player = class()

-- Registers a function to receive one Player argument when the Event fires. Registration does not fire the event or replay past notifications. If you need to display the current player list immediately, combine a query such as GetPlayers with a separate subscription for subsequent Events.
---@param listener fun(argument1: sg.Player) @Function called on a subsequent Event; the same reference is required for removal
function sg.Events.SubscriptionEvent_Player:AddListener(listener) end

-- Remove from the same Event the function that was passed to AddListener. Use this when the Script ends or when switching to another Service/Event. It does not clear the entire Event or search for and remove subscriptions owned by other Scripts.
---@param listener fun(argument1: sg.Player) @Function reference passed to AddListener on that Event
function sg.Events.SubscriptionEvent_Player:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Player_String)

---@class sg.Events.SubscriptionEvent_Player_String @The first argument is a Player reference and the second is a string. This signature does not take two Player IDs or a Character and a string. The actual event provider must define what the string means. Do not invent a chat receipt or nickname change event from this type alone.
sg.Events.SubscriptionEvent_Player_String = class()

-- The first argument is a Player reference and the second is a string. This signature does not take two Player IDs or a Character and a string. The actual event provider must define what the string means. Do not invent a chat receipt or nickname change event from this type alone.
---@param listener fun(argument1: sg.Player, argument2: string) @A listener function with the signature function(player, text)
function sg.Events.SubscriptionEvent_Player_String:AddListener(listener) end

-- The first argument is a Player reference and the second is a string. This signature does not take two Player IDs or a Character and a string. The actual event provider must define what the string means. Do not invent a chat receipt or nickname change event from this type alone.
---@param listener fun(argument1: sg.Player, argument2: string) @The same function reference registered with the signature function(player, text)
function sg.Events.SubscriptionEvent_Player_String:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String)

---@class sg.Events.SubscriptionEvent_String @This subscription event passes one string as a callback argument. The type alone does not determine what that string means. For example, CustomProperties.OnPropertyChanged passes the changed key, whereas BubblyzService.OnPropertyChanged passes the name of the property reported by that service. Check the providing member's documentation for the trigger time and string meaning.
sg.Events.SubscriptionEvent_String = class()

-- This subscription event passes one string as a callback argument. The type alone does not determine what that string means. For example, CustomProperties.OnPropertyChanged passes the changed key, whereas BubblyzService.OnPropertyChanged passes the name of the property reported by that service. Check the providing member's documentation for the trigger time and string meaning.
---@param listener fun(argument1: string) @Signature function(value). Use the same function reference registered for removal.
function sg.Events.SubscriptionEvent_String:AddListener(listener) end

-- This subscription event passes one string as a callback argument. The type alone does not determine what that string means. For example, CustomProperties.OnPropertyChanged passes the changed key, whereas BubblyzService.OnPropertyChanged passes the name of the property reported by that service. Check the providing member's documentation for the trigger time and string meaning.
---@param listener fun(argument1: string) @Signature function(value). Use the same function reference registered for removal.
function sg.Events.SubscriptionEvent_String:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_ButtonState)

---@class sg.Events.SubscriptionEvent_String_ButtonState @Passes two arguments: a string and ButtonState. Do not read the state as true/false or assume the string Action name is a physical key name. This form has no pointer position or ID argument.
sg.Events.SubscriptionEvent_String_ButtonState = class()

-- Passes two arguments: a string and ButtonState. Do not read the state as true/false or assume the string Action name is a physical key name. This form has no pointer position or ID argument.
---@param listener fun(argument1: string, argument2: sg.ButtonState) @A listener function with the signature function(actionName, state)
function sg.Events.SubscriptionEvent_String_ButtonState:AddListener(listener) end

-- Passes two arguments: a string and ButtonState. Do not read the state as true/false or assume the string Action name is a physical key name. This form has no pointer position or ID argument.
---@param listener fun(argument1: string, argument2: sg.ButtonState) @The same function reference registered with the signature function(actionName, state)
function sg.Events.SubscriptionEvent_String_ButtonState:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_ButtonState_Vector2_Integer)

---@class sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer @Base form providing subscription and removal for a four-argument input event. Obtain and subscribe to the event reference provided by InputService. It is not a form for creating or directly emitting a new event from Lua.
sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer = class()

-- Registers a function to receive subsequent input notifications. Use this on OnButtonAction, OnActionPosition, or OnClickedActionPosition references obtained from InputService. The callback receives four values in order: Action name, ButtonState, Vector2 position, and integer pointer ID.
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @Function that handles four callback arguments
function sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer:AddListener(listener) end

-- Unsubscribes the registered input listener. Use this on OnButtonAction, OnActionPosition, or OnClickedActionPosition references obtained from InputService. The callback receives four values in order: Action name, ButtonState, Vector2 position, and integer pointer ID.
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @Function saved at registration
function sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_Integer)

---@class sg.Events.SubscriptionEvent_String_Integer @This subscription type receives an item ID string and acquired quantity in order. The string is not an Item reference. Keep the owning Inventory and Player on the side where the Event was obtained; they are not passed again to the callback.
sg.Events.SubscriptionEvent_String_Integer = class()

-- Registers a function receiving itemId, amount arguments. Obtain the Event reference from Inventory.OnItemPickedUp . The string is not an Item reference. Keep the owning Inventory and Player where the Event was obtained; they are not passed again to the callback.
---@param listener fun(argument1: string, argument2: integer) @A receiver of the form function(itemId, amount) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_String_Integer:AddListener(listener) end

-- Disconnects a function receiving itemId, amount arguments. Obtain the Event reference from Inventory.OnItemPickedUp . The string is not an Item reference. Keep the owning Inventory and Player where the Event was obtained; they are not passed again to the callback.
---@param listener fun(argument1: string, argument2: integer) @A receiver of the form function(itemId, amount) . Removal requires the same function used at registration.
function sg.Events.SubscriptionEvent_String_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Tween)

---@class sg.Events.SubscriptionEvent_Tween @Subscribe to a playback event that passes one VTween component. Obtain this event family from VTween.OnTweenStart and OnTweenComplete . Do not create a new event or emit one arbitrarily from Lua.
sg.Events.SubscriptionEvent_Tween = class()

-- Registers a Lua function that receives a VTween argument with the playback event.
---@param listener fun(argument1: sg.VTween) @Function that receives one VTween argument.
function sg.Events.SubscriptionEvent_Tween:AddListener(listener) end

-- Unsubscribes from the Tween event using the previously registered Lua function reference.
---@param listener fun(argument1: sg.VTween) @The same Lua function reference that was registered.
function sg.Events.SubscriptionEvent_Tween:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIEntity)

---@class sg.Events.SubscriptionEvent_UIEntity @Common subscription and removal functions for events receiving a UIEntity argument. InteractPrompt.OnUIShown and OnUIHidden use this event family. Obtain the actual event from a property on its owner; do not create or emit one directly from Lua.
sg.Events.SubscriptionEvent_UIEntity = class()

-- Registers a Lua function that receives a UIEntity with the event.
---@param listener fun(argument1: sg.UI.UIEntity) @Lua function that receives one UIEntity.
function sg.Events.SubscriptionEvent_UIEntity:AddListener(listener) end

-- Unsubscribes from the UIEntity event using the same registered Lua function.
---@param listener fun(argument1: sg.UI.UIEntity) @The same Lua function used at registration.
function sg.Events.SubscriptionEvent_UIEntity:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject)

---@class sg.Events.SubscriptionEvent_UIObject @Passes one dragged source UIObject. The owning event property's contract determines whether this represents Prepare or Begin.
sg.Events.SubscriptionEvent_UIObject = class()

-- Registers a function that receives a UIObject argument with the event. Passes one dragged source UIObject. The owning event property's contract determines whether this represents Prepare or Begin.
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.SubscriptionEvent_UIObject:AddListener(listener) end

-- Unsubscribes the same function registered for the UIObject event. Passes one dragged source UIObject. The owning event property's contract determines whether this represents Prepare or Begin.
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.SubscriptionEvent_UIObject:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject_UIDragEndReason)

---@class sg.Events.SubscriptionEvent_UIObject_UIDragEndReason @Passes the dragged source UIObject and the reason the drag ended. Drop means release; it does not guarantee that the receiving target processed it successfully.
sg.Events.SubscriptionEvent_UIObject_UIDragEndReason = class()

-- Registers a function that receives UIObject and UIDragEndReason arguments with the event. Passes the dragged source UIObject and the reason the drag ended. Drop means release; it does not guarantee that the receiving target processed it successfully.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.SubscriptionEvent_UIObject_UIDragEndReason:AddListener(listener) end

-- Unsubscribes the same function registered for the UIObject/UIDragEndReason event. Passes the dragged source UIObject and the reason the drag ended. Drop means release; it does not guarantee that the receiving target processed it successfully.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.SubscriptionEvent_UIObject_UIDragEndReason:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject_UIObject_Vector2)

---@class sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2 @Passes the receiving UIObject, dragged source UIObject, and screen coordinates of the drop, in that order. It reports reception of UI input; changing actual game data is a separate operation.
sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2 = class()

-- Registers a function that receives UIObject, UIObject, and Vector2 arguments with the event. Passes the receiving UIObject, dragged source UIObject, and screen coordinates of the drop, in that order. It reports reception of UI input; changing actual game data is a separate operation.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2:AddListener(listener) end

-- Unsubscribes the same function registered for the UIObject/UIObject/Vector2 event. Passes the receiving UIObject, dragged source UIObject, and screen coordinates of the drop, in that order. It reports reception of UI input; changing actual game data is a separate operation.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Vector2)

---@class sg.Events.SubscriptionEvent_Vector2 @Register a function that receives one Vector2 value from the event. There is no API to create it directly with new or emit it with Call/Invoke. Obtain the reference from a property on the owning object, such as Joystick.OnTouchDown.
sg.Events.SubscriptionEvent_Vector2 = class()

-- Registers with the event a function that receives one Vector2. It does not call the callback or pass a past value at registration. It receives values subsequently sent by the event source.
---@param listener fun(argument1: sg.Vector2) @Function that receives the event's value. Its return value is unused.
function sg.Events.SubscriptionEvent_Vector2:AddListener(listener) end

-- Remove from the event the same function reference used at registration. A newly created anonymous function is a different reference even if its body is identical. Do not unsubscribe by setting the entire event property to nil.
---@param listener fun(argument1: sg.Vector2) @The same function reference passed at registration.
function sg.Events.SubscriptionEvent_Vector2:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ToggleEvent)

---@class sg.Events.ToggleEvent @Obtain this Event from Toggle.onValueChanged . The callback function(value) receives the boolean selection state after the change. The Toggle instance and input device information are not automatically passed as arguments.
sg.Events.ToggleEvent = class()

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.ToggleEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.ToggleEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (TweenEvent)

---@class sg.Events.TweenEvent @Subscribe to a playback event that passes one VTween component. Obtain this event family from VTween.OnTweenStart and OnTweenComplete . Do not create a new event or emit one arbitrarily from Lua.
sg.Events.TweenEvent = class()

-- 
---@param listener fun(argument1: sg.VTween) @
function sg.Events.TweenEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.VTween) @
function sg.Events.TweenEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIEntityEvent)

---@class sg.Events.UIEntityEvent @Subscribe to an object event that passes one UIEntity. InteractPrompt.OnUIShown and OnUIHidden use this event family. Obtain the actual event from a property on its owner; do not create or emit one directly from Lua.
sg.Events.UIEntityEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIEntity) @
function sg.Events.UIEntityEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIEntity) @
function sg.Events.UIEntityEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectDragEndEvent)

---@class sg.Events.UIObjectDragEndEvent @Passes the dragged source UIObject and the reason the drag ended. Drop means release; it does not guarantee that the receiving target processed it successfully.
sg.Events.UIObjectDragEndEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.UIObjectDragEndEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.UIObjectDragEndEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectDropEvent)

---@class sg.Events.UIObjectDropEvent @Passes the receiving UIObject, dragged source UIObject, and screen coordinates of the drop, in that order. It reports reception of UI input; changing actual game data is a separate operation.
sg.Events.UIObjectDropEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.UIObjectDropEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.UIObjectDropEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectEvent)

---@class sg.Events.UIObjectEvent @Passes one dragged source UIObject. The owning event property's contract determines whether this represents Prepare or Begin.
sg.Events.UIObjectEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.UIObjectEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.UIObjectEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (Vector2Event)

---@class sg.Events.Vector2Event @Register a function that receives one Vector2 value from the event. There is no API to create it directly with new or emit it with Call/Invoke. Obtain the reference from a property on the owning object, such as Joystick.OnTouchDown.
sg.Events.Vector2Event = class()

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.Vector2Event:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.Vector2Event:RemoveListener(listener) end



-- Auto Generated VGF Lua File (Figure)

---@class sg.Figure @Figure is a base type that groups a model, Animator, and body-part slots. To create one in a Scene, choose PenguinFigure or HumanoidFigure. Use the menus and source assets in Figure creation guide instead of a Lua constructor.
---@field activeMotionProfileKey string @Reads the currently applied motion profile key.
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.Figure = class()

-- Applies the specified motion profile to a valid Figure. If the profile or required clips cannot be resolved, it clears the current profile without partial application and returns false . Existing explicit clip overrides remain, so false does not mean the old profile remains or original clips are fully restored. For an authorized network Figure, distinguish request acceptance from completion on other peers.
---@param profileKey string @The profile key to apply
---@return boolean @true if applied; false on failure
function sg.Figure:ApplyMotionProfile(profileKey) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Figure:CastByType(type) end

-- Finds an existing slot matching the input FigurePart's Slot Id, then clones and replaces the model content under the input. It does not replace the existing FigurePart slot object with a new object or move the source input into the Scene.
---@param partAsset sg.FigurePart @A replacement source with the same Slot Id and one ordinary model content root. On the network path, it must be a registered asset that can be synchronized.
---@return boolean @Returns one boolean. On the local application path, true means content was cloned and replaced; on the authorized Client path, true means a server request was sent. If the same source is already selected on the server, it may return true without cloning again. It does not mean all Clients have updated or animation compatibility testing has completed.
function sg.Figure:ChangePart(partAsset) end

-- Clears the current motion profile. For slots used by the profile, explicit clip overrides remain if present; otherwise, the captured originals become visible. For an authorized network Figure, distinguish request acceptance from completion on other peers.
function sg.Figure:ClearMotionProfile() end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.Figure:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.Figure:ColliderRaycast(ray,maxDistance) end

-- 
function sg.Figure:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Figure:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Figure:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Figure:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Figure:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.Figure:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Figure:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Figure:GetChildren() end

-- Returns a MountPoint registered on this Figure whose Anchor has been resolved. It does not search for a bone Transform with the same name or create a new MountPoint.
---@param mountPointId string @The MountPoint identifier. The default PenguinFigure source uses exactly Righthand for the right hand ID.
---@return sg.MountPoint @Returns one MountPoint reference. An empty string, unregistered ID, disposed object, or unresolved Anchor returns nil. Do not substitute RightHand or a bone name.
function sg.Figure:GetMountPoint(mountPointId) end

-- Finds a FigurePart by a Slot Id registered on this Figure. It does not return the model content or Material under the slot directly. The slot itself may be returned even if it is empty or its content is hidden by a FullBody composition.
---@param slotId string @This Figure's part identifier. Both default Figure types use a Head slot.
---@return sg.FigurePart @Returns one FigurePart reference. An empty string or unregistered identifier returns nil. There is no leading success boolean, so receive it with local part = ... .
function sg.Figure:GetPart(slotId) end

-- Checks whether the specified motion profile key exists in the Figure definition. true only indicates that the key exists; it does not guarantee that required clips resolve, the profile is applied, or the Animator plays.
---@param profileKey string @The profile key to check
---@return boolean @true if the key exists
function sg.Figure:HasMotionProfile(profileKey) end

-- Checks whether a registered animation key exists. true only indicates registration; it does not guarantee application, acceptance of a play request, or actual Animator playback.
---@param key string @The registered key to check
---@return boolean @true if registered
function sg.Figure:HasRegisteredAnimation(key) end

-- 
---@param tag string @
---@return boolean @
function sg.Figure:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:InverseTransformVector(vector) end

-- Checks whether a registered animation key is currently tracked as playing. It may be false even for a registered key if no play request has been received or the handling path differs.
---@param key string @The registered key to check
---@return boolean @true if playing
function sg.Figure:IsRegisteredAnimationPlaying(key) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Figure:LookAt(targetPosition) end

-- Requests a material change on Figure base parts using a valid registered and managed Material. It returns false if the Material reference is missing or unmanaged. For an authorized network Figure, true means the request was accepted, not that other peers received it or final rendering completed.
---@param material sg.Material @A registered, managed Material to apply.
---@return boolean @true if applied
function sg.Figure:OverrideMaterialOnBaseParts(material) end

-- Requests playback of an animation key registered on a valid Figure. A call passing only key uses the mode and hold setting stored at registration. A call passing three arguments must supply both mode , which determines the playback slot and priority, and hold , which determines whether playback is held. A two-argument call is unsupported.
---@param key string @An animation key already registered on the Figure.
---@return boolean @Playback request accepted by the current handling path returns true .
function sg.Figure:PlayRegisteredAnimation(key) end

-- Requests playback of an animation key registered on a valid Figure. A call passing only key uses the mode and hold setting stored at registration. A call passing three arguments must supply both mode , which determines the playback slot and priority, and hold , which determines whether playback is held. A two-argument call is unsupported.
---@param key string @An animation key already registered on the Figure.
---@param mode sg.RegisteredAnimationMode @Playback slot and priority for the three-argument call.
---@param hold boolean @Whether playback is held in the three-argument call.
---@return boolean @Playback request accepted by the current handling path returns true .
function sg.Figure:PlayRegisteredAnimation(key,mode,hold) end

-- Registers a key, mode, and AnimationClip on a valid Figure. If hold is omitted, it is false ; specify explicitly whether to hold playback. It returns false if the key or clip is invalid or authority or registration conditions are not met. true means the registration request was accepted, not that playback started.
---@param key string @Registration key.
---@param mode sg.RegisteredAnimationMode @Registration mode.
---@param clip sg.AnimationClip @Clip to register.
---@param hold boolean @Hold setting; false when omitted.
---@return boolean @Registration accepted by the current handling path returns true . If clip is missing or registration, authority, or network prerequisites are not met, returns false .
function sg.Figure:RegisterAnimation(key,mode,clip,hold) end

-- Registers a key, mode, and AnimationClip on a valid Figure. If hold is omitted, it is false ; specify explicitly whether to hold playback. It returns false if the key or clip is invalid or authority or registration conditions are not met. true means the registration request was accepted, not that playback started.
---@param key string @Registration key.
---@param mode sg.RegisteredAnimationMode @Registration mode.
---@param clip sg.AnimationClip @Clip to register.
---@return boolean @Registration accepted by the current handling path returns true . If clip is missing or registration, authority, or network prerequisites are not met, returns false .
function sg.Figure:RegisterAnimation(key,mode,clip) end

-- Requests restoration of material overrides across the Figure. A valid Figure and material-change authority are required. On an authorized network Figure, this call has no return value, so it alone does not establish application on other peers or completion of final rendering.
function sg.Figure:RestoreMaterials() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Figure:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Figure:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Figure:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Figure:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Figure:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Figure:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Figure:SetTransform(position,rotation) end

-- Requests a stop for a registered animation key on a valid Figure. It returns false if the key is not registered or the current handling path does not accept the request. true means acceptance, not reception by other peers or completion of the Animator stop.
---@param key string @The registered key to stop
---@return boolean @true if the stop request is accepted
function sg.Figure:StopRegisteredAnimation(key) end

-- 
function sg.Figure:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Figure:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.Figure:Translate(delta) end

-- Unregisters an animation key on a valid Figure. It returns false if the key does not exist or the current handling path does not accept the request. true means the unregister request was accepted, not that other peers received it or the Animator state change completed.
---@param key string @The registered key to unregister
---@return boolean @true if unregistered
function sg.Figure:UnregisterAnimation(key) end



-- Auto Generated VGF Lua File (FigurePart)

---@class sg.FigurePart @This is an appearance part slot with a Slot Id. Retrieve it with Figure.GetPart , or connect the slot from the FigurePart Creation Guide in the Inspector. A slot can exist without content.
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field isVisible boolean @Reads whether the slot's content root exists and is active on its own.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field materialCount integer @Reads the number of Skinned Mesh Material slots in the part content.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field rendererEnabled boolean @Reads whether all collected SkinnedMeshRenderers in the part content are enabled.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field slotId string @Reads the part identifier of the FigurePart.
---@field tags string[] @
---@field up sg.Vector3 @
sg.FigurePart = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.FigurePart:CastByType(type) end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.FigurePart:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.FigurePart:ColliderRaycast(ray,maxDistance) end

-- 
function sg.FigurePart:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.FigurePart:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.FigurePart:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.FigurePart:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.FigurePart:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.FigurePart:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.FigurePart:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.FigurePart:GetChildren() end

-- It checks whether the Shader of the specified Material slot declares a property with that name. Because the check does not specify a property type, true does not mean any Color, Float, Int, or Vector API can be used.
---@param materialIndex integer @A zero-based combined Material slot.
---@param propertyName string @The exact Shader property name.
---@return boolean @It returns a single true value if a matching Shader property exists, or false otherwise. It does not also return the property value or declared type.
function sg.FigurePart:HasMaterialProperty(materialIndex,propertyName) end

-- 
---@param tag string @
---@return boolean @
function sg.FigurePart:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.FigurePart:LookAt(targetPosition) end

-- It restores the shared Material reference saved when the current content's Material cache was created. It cleans up the instance Material created for that slot. It does not merely undo the last property value or return to the state before the most recent SetMaterial. If the content changes and a new cache is created, the new content's initial Material becomes the baseline.
---@param materialIndex integer @A zero-based combined Material slot, at most 255; an actual slot is required.
---@return boolean @It returns true if local application succeeds or the authorized Client sends a request. It returns false when the input, slot, or authority conditions fail. It does not mean all Clients have received the change or that screen display has completed. On the Server, the Client-only call itself may be rejected as a separate call error.
function sg.FigurePart:RestoreMaterial(materialIndex) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.FigurePart:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.FigurePart:SetActive(active) end

-- It replaces the specified sharedMaterials slot of that Renderer with the input Material. If a slot instance Material was created by an earlier value change, it is cleaned up. This does not replace every Renderer or other Material slot in bulk. The network path requires a registered Material asset ID that can be synchronized; the local example uses the input Material directly.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param material sg.Material @A valid Material resource reference. Clearing it with nil is not allowed.
---@return boolean @It returns true if local application succeeds or the authorized Client sends a request. It returns false when the input, slot, or authority conditions fail. It does not mean all Clients have received the change or that screen display has completed. On the Server, the Client-only call itself may be rejected as a separate call error.
function sg.FigurePart:SetMaterial(materialIndex,material) end

-- Changes the color property in the specified slot. Only properties declared as Color are accepted. The first value change creates an instance of the current Material, so it does not edit the project's original Material file.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param propertyName string @The actual Color property name.
---@param value sg.Color @The color value to set.
---@return boolean @It returns true on successful local application or when the authorized Client sends a request. It returns false if the input, slot, Material, Shader type, or authority conditions fail. The Client-only call itself may be rejected on the Server, so this boolean check is not a substitute for that call error.
function sg.FigurePart:SetMaterialColor(materialIndex,propertyName,value) end

-- Changes the float property in the specified slot. Float or Range declarations are accepted. The first value change creates an instance of the current Material, so it does not edit the project's original Material file.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param propertyName string @The actual Float/Range property name.
---@param value number @The float value to set.
---@return boolean @It returns true on successful local application or when the authorized Client sends a request. It returns false if the input, slot, Material, Shader type, or authority conditions fail. The Client-only call itself may be rejected on the Server, so this boolean check is not a substitute for that call error.
function sg.FigurePart:SetMaterialFloat(materialIndex,propertyName,value) end

-- Changes the integer property in the specified slot. Only actual Int declarations are accepted; Float and Range are not converted automatically. The first value change creates an instance of the current Material, so it does not edit the project's original Material file.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param propertyName string @The actual Int property name.
---@param value integer @The integer value to set.
---@return boolean @It returns true on successful local application or when the authorized Client sends a request. It returns false if the input, slot, Material, Shader type, or authority conditions fail. The Client-only call itself may be rejected on the Server, so this boolean check is not a substitute for that call error.
function sg.FigurePart:SetMaterialInt(materialIndex,propertyName,value) end

-- It changes only properties declared as Texture in the Shader. The first property change clones the current Material as an instance. A nil texture returns false and is not a command to clear the slot. The network path additionally requires a Texture asset ID that can be synchronized.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param propertyName string @The actual Texture property name; it must be nonempty and at most 128 characters.
---@param texture sg.Texture @A valid Texture resource. Texture2D can also be used.
---@return boolean @It returns true if local application succeeds or the authorized Client sends a request. It returns false when the input, slot, or authority conditions fail. It does not mean all Clients have received the change or that screen display has completed. On the Server, the Client-only call itself may be rejected as a separate call error.
function sg.FigurePart:SetMaterialTexture(materialIndex,propertyName,texture) end

-- Changes the four-component vector property in the specified slot. Only properties declared as Vector are accepted. The first value change creates an instance of the current Material, so it does not edit the project's original Material file.
---@param materialIndex integer @A zero-based combined Material slot, at most 255.
---@param propertyName string @The actual Vector property name.
---@param value sg.Vector4 @The four-component vector value to set.
---@return boolean @It returns true on successful local application or when the authorized Client sends a request. It returns false if the input, slot, Material, Shader type, or authority conditions fail. The Client-only call itself may be rejected on the Server, so this boolean check is not a substitute for that call error.
function sg.FigurePart:SetMaterialVector(materialIndex,propertyName,value) end

-- 
---@param gameEntity sg.GameEntity @
function sg.FigurePart:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.FigurePart:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.FigurePart:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.FigurePart:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- It sets enabled to the same value for all SkinnedMeshRenderers collected from the content. It returns false if there are no Renderers. It does not change the FigurePart object or the content root's activeSelf, so isVisible and rendererEnabled can differ.
---@param enabled boolean @The enabled value to apply to each Renderer.
---@return boolean @It returns true if local application succeeds or the authorized Client sends a request. It returns false when the input, slot, or authority conditions fail. It does not mean all Clients have received the change or that screen display has completed. On the Server, the Client-only call itself may be rejected as a separate call error.
function sg.FigurePart:SetRendererEnabled(enabled) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.FigurePart:SetTransform(position,rotation) end

-- 
function sg.FigurePart:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.FigurePart:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.FigurePart:Translate(delta) end

-- Reads a color property of the part Material after checking its type. It accepts a Shader declaration of type Color.
---@param materialIndex integer @A slot from 0 through materialCount-1.
---@param propertyName string @The actual Shader property name. An empty string fails.
---@return boolean, sg.Color @The first return value is a success boolean, and the second is a Color. If the conditions are not met, it returns false and Color(0,0,0,0). Do not infer failure solely from a zero value.
function sg.FigurePart:TryGetMaterialColor(materialIndex,propertyName) end

-- Reads a float property of the part Material after checking its type. It accepts a Shader declaration of type Float or Range.
---@param materialIndex integer @A slot from 0 through materialCount-1.
---@param propertyName string @The actual Shader property name. An empty string fails.
---@return boolean, number @The first return value is a success boolean, and the second is a number. If the conditions are not met, it returns false and 0. Do not infer failure solely from a zero value.
function sg.FigurePart:TryGetMaterialFloat(materialIndex,propertyName) end

-- Reads an integer property of the part Material after checking its type. It accepts only an actual Int declaration. Float, Range, and display labels such as [ IntRange] do not count as Int declarations.
---@param materialIndex integer @A slot from 0 through materialCount-1.
---@param propertyName string @The actual Shader property name. An empty string fails.
---@return boolean, integer @The first return value is a success boolean, and the second is a number (integer). If the conditions are not met, it returns false and 0. Do not infer failure solely from a zero value.
function sg.FigurePart:TryGetMaterialInt(materialIndex,propertyName) end

-- Reads a four-component vector property of the part Material after checking its type. It accepts a Shader declaration of type Vector.
---@param materialIndex integer @A slot from 0 through materialCount-1.
---@param propertyName string @The actual Shader property name. An empty string fails.
---@return boolean, sg.Vector4 @The first return value is a success boolean, and the second is a Vector4. If the conditions are not met, it returns false and Vector4(0,0,0,0). Do not infer failure solely from a zero value.
function sg.FigurePart:TryGetMaterialVector(materialIndex,propertyName) end



-- Auto Generated VGF Lua File (FreeCameraController)

---@class sg.FreeCameraController @FreeCameraController frames a view using the position and projection mode set in the Scene. It can serve as a starting point for a fixed viewpoint or staged composition that does not need the dedicated player-follow control mode. Follow the FreeCameraController Guide for creation and lens settings.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field IsLive boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field priority integer @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.FreeCameraController = class()

-- 
---@param target sg.WorldEntity @
function sg.FreeCameraController:ApplyCameraTarget(target) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.FreeCameraController:CastByType(type) end

-- 
function sg.FreeCameraController:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.FreeCameraController:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.FreeCameraController:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.FreeCameraController:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.FreeCameraController:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.FreeCameraController:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.FreeCameraController:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.FreeCameraController:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.FreeCameraController:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.FreeCameraController:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.FreeCameraController:SetActive(active) end

-- 
---@param target sg.WorldEntity @
function sg.FreeCameraController:SetFollowTarget(target) end

-- 
---@param target sg.WorldEntity @
function sg.FreeCameraController:SetLookAtTarget(target) end

-- 
---@param gameEntity sg.GameEntity @
function sg.FreeCameraController:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.FreeCameraController:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.FreeCameraController:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.FreeCameraController:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.FreeCameraController:SetTransform(position,rotation) end

-- 
function sg.FreeCameraController:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.FreeCameraController:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.FreeCameraController:Translate(delta) end



-- Auto Generated VGF Lua File (GameCamera)

---@class sg.GameCamera @GameCamera is the Client game-view camera. It converts world and screen coordinates and manages the lens and output size. Prepare the camera using the GameCamera creation guide .
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field farClipPlane number @Reads or sets the camera's far clipping distance.
---@field fieldOfView number @Reads or sets the Camera's vertical field of view.
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field nearClipPlane number @Reads or sets the camera's near clipping distance.
---@field parent sg.GameEntity @
---@field pixelHeight integer @Reads the Camera's current output height in pixels.
---@field pixelWidth integer @Reads the Camera's current output width in pixels.
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.GameCamera = class()

-- Creates a request to capture a camera image and receive an asynchronous result.
---@param width integer @Capture image width in pixels. Must be positive and no greater than the device's maximum Texture size.
---@param height integer @Capture image height in pixels. Follows the same size constraints as width.
---@param callback function @Completion notification function in the form function(handle, state). Do not omit the third argument position.
---@return sg.CameraCaptureHandle @Returns a CameraCaptureHandle belonging to this camera. A handle can be returned even if size, camera, or render-environment validation fails, so return alone does not establish success. Check the callback state and GetCapturedImage result.
function sg.GameCamera:CaptureAsync(width,height,callback) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.GameCamera:CastByType(type) end

-- 
function sg.GameCamera:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.GameCamera:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.GameCamera:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.GameCamera:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.GameCamera:FindAll(name,type) end

-- Gets an available Texture2D from a completed capture request.
---@param handle sg.CameraCaptureHandle @A request handle created by this camera and not yet released.
---@return sg.Texture2D @Returns an available Texture2D or nil. The Texture2D lifetime is tied to release of the capture request and removal of the camera. Do not call ReleaseCapturedImage before the consumer has finished using the result.
function sg.GameCamera:GetCapturedImage(handle) end

-- Reads the current state of a capture request made by this camera.
---@param handle sg.CameraCaptureHandle @A request handle received from this camera's CaptureAsync.
---@return sg.CameraCaptureState @Returns CameraCaptureState: the current state of a valid request, or Failed for an unusable handle. It does not return the image itself.
function sg.GameCamera:GetCaptureState(handle) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.GameCamera:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.GameCamera:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.GameCamera:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.GameCamera:LookAt(targetPosition) end

-- Ends use of the rendering resources and resulting image owned by a capture request.
---@param handle sg.CameraCaptureHandle @This camera's capture handle whose use is finished.
function sg.GameCamera:ReleaseCapturedImage(handle) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.GameCamera:Rotate(eulerAngles) end

-- Creates a world-space Ray through a screen pixel position.
---@param screenPosition sg.Vector3 @x and y are screen pixel coordinates. z is ignored, so the example supplies 0.
---@return sg.Ray @Ray. The Ray origin lies on the Camera near plane, and its direction points through the specified screen position.
function sg.GameCamera:ScreenPointToRay(screenPosition) end

-- Converts screen pixel coordinates to camera-relative normalized coordinates.
---@param position sg.Vector3 @x and y are screen pixel coordinates; z is depth in world units.
---@return sg.Vector3 @Vector3. x and y become camera-relative normalized coordinates; z represents depth in world units.
function sg.GameCamera:ScreenToViewportPoint(position) end

-- Obtains a world point from a screen pixel position and depth.
---@param position sg.Vector3 @x and y are screen pixel coordinates; z is the desired distance in world units from the camera plane.
---@return sg.Vector3 @Vector3. World coordinates corresponding to the specified screen position and depth.
function sg.GameCamera:ScreenToWorldPoint(position) end

-- 
---@param active boolean @
function sg.GameCamera:SetActive(active) end

-- Sets whether the Collider on the camera is enabled.
---@param enabled boolean @When true, enables the Collider; when false, disables it.
---@return boolean @Returns true if it found and configured a Collider, or false if none exists. Even when the value was already the same, it returns true if a Collider exists.
function sg.GameCamera:SetColliderEnabled(enabled) end

-- Sets whether the Collider on the camera is a Trigger.
---@param isTrigger boolean @When true, configures a Trigger; when false, an ordinary Collider.
---@return boolean @Returns true if it found and configured a Collider, or false if none exists. Even when the value was already the same, it returns true if a Collider exists.
function sg.GameCamera:SetColliderIsTrigger(isTrigger) end

-- Sets the default Blend style and duration for camera composition transitions. This value determines how position, rotation, lens, and other camera properties move to the next composition.
---@param style sg.CameraDefaultBlendStyle @Default transition curve. Pass an enum constant.
---@param timeSeconds number @Transition duration in seconds. Omission or a negative value is treated as 0. Cut has a duration of 0 regardless of this value.
function sg.GameCamera:SetDefaultBlend(style,timeSeconds) end

-- Sets the default Blend style and duration for camera composition transitions. This value determines how position, rotation, lens, and other camera properties move to the next composition.
---@param style sg.CameraDefaultBlendStyle @Default transition curve. Pass an enum constant.
function sg.GameCamera:SetDefaultBlend(style) end

-- 
---@param gameEntity sg.GameEntity @
function sg.GameCamera:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.GameCamera:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.GameCamera:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.GameCamera:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.GameCamera:SetTransform(position,rotation) end

-- 
function sg.GameCamera:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.GameCamera:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.GameCamera:Translate(delta) end

-- Creates a world-space Ray through a normalized camera position.
---@param viewportPosition sg.Vector3 @x and y are camera-relative normalized coordinates, with bottom-left (0,0) and top-right (1,1); z is ignored.
---@return sg.Ray @Ray. The Ray origin lies on the Camera near plane, and its direction points through the specified normalized position.
function sg.GameCamera:ViewportPointToRay(viewportPosition) end

-- Converts camera-relative normalized coordinates to screen pixel coordinates.
---@param position sg.Vector3 @x and y are camera-relative normalized coordinates; z is depth in world units.
---@return sg.Vector3 @Vector3. x and y are screen pixel coordinates relative to the lower-left corner; z is depth in world units.
function sg.GameCamera:ViewportToScreenPoint(position) end

-- Obtains a world position from normalized camera coordinates and depth.
---@param position sg.Vector3 @x and y are camera-relative normalized coordinates; z is the desired distance in world units from the camera plane.
---@return sg.Vector3 @Vector3. World coordinates corresponding to the specified normalized position and depth.
function sg.GameCamera:ViewportToWorldPoint(position) end

-- Converts a world point to screen pixel coordinates.
---@param position sg.Vector3 @World coordinates (x, y, z). Convert a local object position to world position before passing it.
---@return sg.Vector3 @Vector3. x and y are screen pixel coordinates with the lower-left corner at (0,0); z is depth from the camera in world units.
function sg.GameCamera:WorldToScreenPoint(position) end

-- Converts a world point to camera-relative normalized coordinates.
---@param position sg.Vector3 @World coordinates (x, y, z) to convert.
---@return sg.Vector3 @Vector3. x and y are relative to the camera's lower-left (0,0) and upper-right (1,1); z is depth from the camera.
function sg.GameCamera:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (GameEntity)

---@class sg.GameEntity @GameEntity is the common type for reading spatial information such as position and rotation, and for looking up child objects. It is an abstract type that cannot be created directly. Connect a concrete Scene GameEntity to an Inspector __EX_VARIABLE__.gameEntity() reference or use the result of a lookup API.
---@field activeSelf boolean @Reads the object's own active setting.
---@field childCount integer @Reads the number of direct child items, not all descendants or only Entity children.
---@field eulerAngles sg.Vector3 @Reads or sets the object's world rotation as Euler angles.
---@field forward sg.Vector3 @Reads or sets the object's forward axis in world space.
---@field layer string @Reads the current layer name, or nil if it cannot be resolved.
---@field localEulerAngles sg.Vector3 @Reads or sets the rotation relative to the parent as Euler angles.
---@field localPosition sg.Vector3 @Reads or sets the object's position relative to its parent.
---@field localRotation sg.Quaternion @Reads or sets the rotation relative to the parent as a Quaternion.
---@field localScale sg.Vector3 @Reads or sets the object's local scale.
---@field lossyScale sg.Vector3 @Reads the object's world scale including its parent's influence.
---@field name string @
---@field parent sg.GameEntity @Reads the public spatial parent reference.
---@field position sg.Vector3 @Reads or sets the world position of the object's origin.
---@field right sg.Vector3 @Reads or sets the object's right axis in world space.
---@field rotation sg.Quaternion @Reads or sets the object's world rotation as a Quaternion.
---@field tags string[] @Reads the object's tags as a 1-based Lua table, with one "Untagged" item when no tags exist.
---@field up sg.Vector3 @Reads or sets the object's up axis in world space.
sg.GameEntity = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.GameEntity:CastByType(type) end

-- Requests removal of the object from its management area. If the goal is to hide an object temporarily and reuse it, distinguish this removal request from Entity's SetActive.
function sg.GameEntity:Destroy() end

-- Finds one descendant Entity by name or relative path. A name search traverses all descendants. A slash-separated path follows each segment starting at Root's direct children. Root itself is not searched.
---@param query string @A name or relative path, such as Door or Area/Door.
---@return sg.Entity @Returns the first matching Entity reference, or nil if none matches. A type filter includes that type and its subtypes. Passing a type outside the Entity family also returns nil. Items pending destruction are excluded.
function sg.GameEntity:Find(query) end

-- Finds one descendant Entity by name or relative path. A name search traverses all descendants. A slash-separated path follows each segment starting at Root's direct children. Root itself is not searched.
---@generic T
---@param query string @A name or relative path, such as Door or Area/Door.
---@param type T @A type filter from the Entity family. Pass a type value, not a string type name.
---@return T @Returns the first matching Entity reference, or nil if none matches. A type filter includes that type and its subtypes. Passing a type outside the Entity family also returns nil. Items pending destruction are excluded.
function sg.GameEntity:Find(query,type) end

-- Finds all descendant Entities with the same name. It accepts only a name and does not search by path. Root itself is excluded from the results.
---@param name string @An object name without a slash. Names are case-sensitive.
---@return sg.Entity[] @Returns a contiguous 1-based Lua table of matching Entities. It is empty if nothing matches, the name is empty or only whitespace or contains /, or the type filter is outside the Entity family. Items pending destruction are excluded.
function sg.GameEntity:FindAll(name) end

-- Finds all descendant Entities with the same name. It accepts only a name and does not search by path. Root itself is excluded from the results.
---@generic T
---@param name string @An object name without a slash. Names are case-sensitive.
---@param type T @A type value from the Entity family; includes that type and its subtypes.
---@return T[] @Returns a contiguous 1-based Lua table of matching Entities. It is empty if nothing matches, the name is empty or only whitespace or contains /, or the type filter is outside the Entity family. Items pending destruction are excluded.
function sg.GameEntity:FindAll(name,type) end

-- Gets a direct child by a zero-based index. Use Find to search deeper descendants.
---@param index integer @The direct child's index; the first item is 0.
---@return sg.Entity @Returns the reference if the item is an Entity. Returns nil for a negative index, an index at or above childCount, or an item that cannot be returned as an Entity. The API does not silently clamp an out-of-range index to the last item; handle nil at the call site.
function sg.GameEntity:GetChild(index) end

-- Returns a Lua table containing only direct child Entities. It does not include grandchildren or deeper descendants.
---@return sg.Entity[] @Returns a contiguous table whose first item is at index 1. If there are no Entity children, the table is empty. Changing items in the returned table does not edit the Hierarchy.
function sg.GameEntity:GetChildren() end

-- Checks whether the object's own tags contain the specified string. If it has no tags, Untagged is treated as the default tag.
---@param tag string @The tag string to check.
---@return boolean @Returns true if the tag exists, or false otherwise. Checking exactly "Untagged" returns true for an object with an empty tag list. It does not search child objects' tags.
function sg.GameEntity:HasTag(tag) end

-- Converts a world direction to a direction local to the object. It reverses rotation without applying position or scale. Use it to interpret a world direction relative to the object's axes.
---@param direction sg.Vector3 @A direction in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:InverseTransformDirection(direction) end

-- Converts a world point to a position local to the object. Use it to find where another world point lies relative to this object's origin.
---@param position sg.Vector3 @A point in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:InverseTransformPoint(position) end

-- Converts a world vector to a vector local to the object. It reverses the effects of rotation and scale without adding or subtracting the object's position.
---@param vector sg.Vector3 @A vector in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:InverseTransformVector(vector) end

-- Rotates the object so its forward axis faces a specified world position.
---@param targetPosition sg.Vector3 @World point to face; use a point distinct from the object itself.
function sg.GameEntity:LookAt(targetPosition) end

-- Adds an Euler rotation around local axes to the current rotation.
---@param eulerAngles sg.Vector3 @Euler rotation to add around local axes, in degrees.
function sg.GameEntity:Rotate(eulerAngles) end

-- Sets the GameEntity's own active state.
---@param active boolean @Set to true to activate or false to deactivate.
function sg.GameEntity:SetActive(active) end

-- Sets the GameEntity's parent and optional local Transform values.
---@param gameEntity sg.GameEntity @The new parent reference.
function sg.GameEntity:SetParent(gameEntity) end

-- Sets the GameEntity's parent and optional local Transform values.
---@param gameEntity sg.GameEntity @The new parent reference.
---@param localPosition sg.Vector3 @Position relative to the new parent, passed in the second, third, or fourth form.
function sg.GameEntity:SetParent(gameEntity,localPosition) end

-- Sets the GameEntity's parent and optional local Transform values.
---@param gameEntity sg.GameEntity @The new parent reference.
---@param localPosition sg.Vector3 @Position relative to the new parent, passed in the second, third, or fourth form.
---@param localRotation sg.Vector3 @Local Euler rotation in the third or fourth form, after localPosition. This is not a Quaternion argument.
function sg.GameEntity:SetParent(gameEntity,localPosition,localRotation) end

-- Sets the GameEntity's parent and optional local Transform values.
---@param gameEntity sg.GameEntity @The new parent reference.
---@param localPosition sg.Vector3 @Position relative to the new parent, passed in the second, third, or fourth form.
---@param localRotation sg.Vector3 @Local Euler rotation in the third or fourth form, after localPosition. This is not a Quaternion argument.
---@param localScale sg.Vector3 @Local scale in the fourth form, after localRotation.
function sg.GameEntity:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets world position and Quaternion rotation together.
---@param position sg.Vector3 @World position to set.
---@param rotation sg.Quaternion @World rotation to set.
function sg.GameEntity:SetTransform(position,rotation) end

-- Converts a local direction to a world direction. It applies rotation but does not apply position or scale. Use it when working with the direction an object faces in world space.
---@param direction sg.Vector3 @A direction in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:TransformDirection(direction) end

-- Converts a local point of the object to a world point. It accounts for the object's position, rotation, and scale, making it useful for locating a specific point on an object in world coordinates.
---@param position sg.Vector3 @A point in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:TransformPoint(position) end

-- Converts a local vector to a world vector. It applies rotation and scale but does not add the object's position. Use it when the object's scale should affect the vector's length.
---@param vector sg.Vector3 @A vector in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. It does not return bool or nil to indicate success for valid input. The target's Transform must be valid; a default return value is not guaranteed when calling through a reference to an object that has been removed.
function sg.GameEntity:TransformVector(vector) end

-- Moves the object by a displacement in world coordinates.
---@param delta sg.Vector3 @Displacement in world space.
function sg.GameEntity:Translate(delta) end



-- Auto Generated VGF Lua File (GenericFigure)

---@class sg.GenericFigure @A Figure using an external FBX skeleton and a FullBody slot. Follow the GenericFigure creation guide to prepare the asset and a Scene instance. A model file is not a GenericFigure reference; do not create one with a Lua constructor.
---@field activeMotionProfileKey string @
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.GenericFigure = class()

-- 
---@param profileKey string @
---@return boolean @
function sg.GenericFigure:ApplyMotionProfile(profileKey) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.GenericFigure:CastByType(type) end

-- 
---@param partAsset sg.FigurePart @
---@return boolean @
function sg.GenericFigure:ChangePart(partAsset) end

-- 
function sg.GenericFigure:ClearMotionProfile() end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.GenericFigure:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.GenericFigure:ColliderRaycast(ray,maxDistance) end

-- 
function sg.GenericFigure:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.GenericFigure:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.GenericFigure:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.GenericFigure:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.GenericFigure:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.GenericFigure:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.GenericFigure:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.GenericFigure:GetChildren() end

-- 
---@param mountPointId string @
---@return sg.MountPoint @
function sg.GenericFigure:GetMountPoint(mountPointId) end

-- 
---@param slotId string @
---@return sg.FigurePart @
function sg.GenericFigure:GetPart(slotId) end

-- 
---@param profileKey string @
---@return boolean @
function sg.GenericFigure:HasMotionProfile(profileKey) end

-- 
---@param key string @
---@return boolean @
function sg.GenericFigure:HasRegisteredAnimation(key) end

-- 
---@param tag string @
---@return boolean @
function sg.GenericFigure:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:InverseTransformVector(vector) end

-- 
---@param key string @
---@return boolean @
function sg.GenericFigure:IsRegisteredAnimationPlaying(key) end

-- 
---@param targetPosition sg.Vector3 @
function sg.GenericFigure:LookAt(targetPosition) end

-- 
---@param material sg.Material @
---@return boolean @
function sg.GenericFigure:OverrideMaterialOnBaseParts(material) end

-- 
---@param key string @
---@return boolean @
function sg.GenericFigure:PlayRegisteredAnimation(key) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param hold boolean @
---@return boolean @
function sg.GenericFigure:PlayRegisteredAnimation(key,mode,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@param hold boolean @
---@return boolean @
function sg.GenericFigure:RegisterAnimation(key,mode,clip,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@return boolean @
function sg.GenericFigure:RegisterAnimation(key,mode,clip) end

-- 
function sg.GenericFigure:RestoreMaterials() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.GenericFigure:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.GenericFigure:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.GenericFigure:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.GenericFigure:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.GenericFigure:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.GenericFigure:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.GenericFigure:SetTransform(position,rotation) end

-- 
---@param key string @
---@return boolean @
function sg.GenericFigure:StopRegisteredAnimation(key) end

-- 
function sg.GenericFigure:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.GenericFigure:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.GenericFigure:Translate(delta) end

-- 
---@param key string @
---@return boolean @
function sg.GenericFigure:UnregisterAnimation(key) end



-- Auto Generated VGF Lua File (Gradient)

---@class sg.Gradient @A Gradient stores color keys and alpha keys at positions along a color transition. Evaluation positions range from 0 to 1; they are not elapsed seconds. You can pass a progress value, but Evaluate does not advance time or run automatically every frame.
sg.Gradient = class()

-- A Gradient stores color keys and alpha keys at positions along a color transition. Evaluation positions range from 0 to 1; they are not elapsed seconds. You can pass a progress value, but Evaluate does not advance time or run automatically every frame.
---@param time number @Position at which to evaluate the Gradient; normally 0–1, not elapsed seconds.
---@return sg.Color @One Color. Read its components as r, g, b, and a. The method does not return a success bool or multiple separate numbers.
function sg.Gradient:Evaluate(time) end



-- Auto Generated VGF Lua File (HumanoidFigure)

---@class sg.HumanoidFigure @Create a default HumanoidFigure to use this type's part slots and skeleton. Distinguish a plain model file from a Figure Scene instance. Use the menu and source described in the Create a Figure Guide , rather than constructing the object with a Lua constructor.
---@field activeMotionProfileKey string @
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.HumanoidFigure = class()

-- 
---@param profileKey string @
---@return boolean @
function sg.HumanoidFigure:ApplyMotionProfile(profileKey) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.HumanoidFigure:CastByType(type) end

-- 
---@param partAsset sg.FigurePart @
---@return boolean @
function sg.HumanoidFigure:ChangePart(partAsset) end

-- 
function sg.HumanoidFigure:ClearMotionProfile() end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.HumanoidFigure:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.HumanoidFigure:ColliderRaycast(ray,maxDistance) end

-- 
function sg.HumanoidFigure:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.HumanoidFigure:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.HumanoidFigure:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.HumanoidFigure:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.HumanoidFigure:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.HumanoidFigure:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.HumanoidFigure:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.HumanoidFigure:GetChildren() end

-- 
---@param mountPointId string @
---@return sg.MountPoint @
function sg.HumanoidFigure:GetMountPoint(mountPointId) end

-- 
---@param slotId string @
---@return sg.FigurePart @
function sg.HumanoidFigure:GetPart(slotId) end

-- 
---@param profileKey string @
---@return boolean @
function sg.HumanoidFigure:HasMotionProfile(profileKey) end

-- 
---@param key string @
---@return boolean @
function sg.HumanoidFigure:HasRegisteredAnimation(key) end

-- 
---@param tag string @
---@return boolean @
function sg.HumanoidFigure:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:InverseTransformVector(vector) end

-- 
---@param key string @
---@return boolean @
function sg.HumanoidFigure:IsRegisteredAnimationPlaying(key) end

-- 
---@param targetPosition sg.Vector3 @
function sg.HumanoidFigure:LookAt(targetPosition) end

-- 
---@param material sg.Material @
---@return boolean @
function sg.HumanoidFigure:OverrideMaterialOnBaseParts(material) end

-- 
---@param key string @
---@return boolean @
function sg.HumanoidFigure:PlayRegisteredAnimation(key) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param hold boolean @
---@return boolean @
function sg.HumanoidFigure:PlayRegisteredAnimation(key,mode,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@param hold boolean @
---@return boolean @
function sg.HumanoidFigure:RegisterAnimation(key,mode,clip,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@return boolean @
function sg.HumanoidFigure:RegisterAnimation(key,mode,clip) end

-- 
function sg.HumanoidFigure:RestoreMaterials() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.HumanoidFigure:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.HumanoidFigure:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.HumanoidFigure:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.HumanoidFigure:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.HumanoidFigure:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.HumanoidFigure:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.HumanoidFigure:SetTransform(position,rotation) end

-- 
---@param key string @
---@return boolean @
function sg.HumanoidFigure:StopRegisteredAnimation(key) end

-- 
function sg.HumanoidFigure:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.HumanoidFigure:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.HumanoidFigure:Translate(delta) end

-- 
---@param key string @
---@return boolean @
function sg.HumanoidFigure:UnregisterAnimation(key) end



-- Auto Generated VGF Lua File (InGameProduct)

---@class sg.InGameProduct @A product reference obtained in the success callback of GetProducts . It is not an object for directly creating a platform product or editing one by assigning properties.
---@field Description string @Reads the description string in the selected product response.
---@field IsActive boolean @Checks the active state in the product response.
---@field IsDeleted boolean @Reads the deleted state in the product response.
---@field IsItem boolean @Checks whether the product is classified as a type other than pass.
---@field IsPass boolean @Checks whether the product type is classified as a pass.
---@field Price integer @Reads the integer price in the product response, separately from display policy.
---@field ProductId string @Reads the actual product identifier received in the product list.
---@field Title string @Displays the product response title in lists and detail views.
sg.InGameProduct = class()

-- Uses the thumbnail URL in the product response to load an image and passes an sg.Sprite reference to the callback. If the thumbnail has already been received, the callback runs immediately during the call. Multiple calls waiting for a download are retained to receive the result of the same operation.
---@param callback function @function(sprite)
function sg.InGameProduct:GetThumbnailAsync(callback) end

-- Queries whether the current Client player purchased this product. There is no overload to specify another Player ID. For a specific player on the Server, use GetPurchaseHistory .
---@param callback function @function(purchased)
function sg.InGameProduct:IsPurchasedAsync(callback) end



-- Auto Generated VGF Lua File (InGameProductsService)

---@class sg.InGameProductsService @This service provides access to product features in the current Room. Obtain it through this.serviceApi.inGameProductsService . The Client reads product lists and handles currency UI and purchase requests; the Server handles purchase notifications and purchase history.
sg.InGameProductsService = class()

-- Closes the system currency UI prepared by LoadShop and clears that UI's shop navigation connection. If no currency UI is open, the call finishes without action.
function sg.InGameProductsService:CloseShop() end

-- Receives the current project's product list as an array of InGameProduct references. After a successful response, the stored response may be reused for about 60 seconds; a new platform request is not sent every time. The list is not displayed on screen automatically.
---@param callback function @function(code, message, products)
function sg.InGameProductsService:GetProducts(callback) end

-- Requests the purchase history of one product for a currently connected Player. Use the Player's id and the actual Product ID. This method does not search every Player's purchase history or return a list for multiple products.
---@param playerId integer @id of the currently connected Player
---@param productId string @Actual Product ID to look up
---@param callback function @function(code, message, playerId, history)
function sg.InGameProductsService:GetPurchaseHistory(playerId,productId,callback) end

-- Prepares the system currency UI. It does not create cards for the product list or call GetProducts in its place. If fresh currency information is needed, request it first and use the received values to prepare the currency UI. If that UI already exists, the call completes immediately with a success callback.
---@param callback function @function(code, message)
function sg.InGameProductsService:LoadShop(callback) end

-- Opens the purchase confirmation UI for a Product ID received from GetProducts . If the user chooses to buy, the flow proceeds to a currency check and Server request. Do not substitute the product title for its Product ID.
---@param productId string @ProductId of the looked-up product
---@param callback function @function(code, message, productId)
function sg.InGameProductsService:PurchaseProduct(productId,callback) end

-- Sets a callback at the point where the Server receives an actual platform purchase response while processing a purchase request. This is not an event limited to successful responses, so check the code first. It also does not report every termination, such as a failed product or currency precheck or a response timeout.
---@param callback function @function(code, message, playerId, productId)
function sg.InGameProductsService:RegisterPurchasedCallback(callback) end



-- Auto Generated VGF Lua File (InputBindingData)

---@class sg.InputBindingData @InputBindingData is an input binding description value that combines a device type and key string. Obtain one as a list item from InputService.GetInputsInAction or create a new value directly. A queried result is a newly created value from a configured binding, not the currently pressed key state or an editing handle for the original binding.
---@field deviceType sg.InputDeviceType @Reads or changes the input device type represented by this description value.
---@field key string @Reads or changes the key or mouse button string stored in this description value.
sg.InputBindingData = class()

-- constructor ()
---@return sg.InputBindingData
---@overload fun():sg.InputBindingData
function sg.InputBindingData.New() end



-- Auto Generated VGF Lua File (InputBindingHandler)

---@class sg.InputBindingHandler @Attach this component to a UIObject to select an input Action's UI Binding. Use it to connect pointer press and release on a UI button, or to supply a direction value to the selected Vector2 Binding. First create the input Action in the input settings used by InputService .
---@field gameEntity sg.GameEntity @Reads the owning object.
---@field inputEnabled boolean @Controls delivery of UI button pointer actions.
---@field name string @Reads the owner's name.
sg.InputBindingHandler = class()

-- Calls GetInputKeysInAction using the Action name currently stored on this component. It reads keyboard key names across the whole Action, not just one selected Binding row.
---@return string[] @string array. It is empty if the Action name is empty or the Action cannot be found; it may also be empty when there are no keyboard or mouse Bindings included in the query. An initialized owner and input settings are required. Calling a missing component reference is not guaranteed to return a safe empty array.
function sg.InputBindingHandler:GetInputKeys() end

-- Calls GetInputMousesInAction using the Action name currently stored on this component. It reads mouse button names across the whole Action, not just one selected Binding row.
---@return string[] @string array. It is empty if the Action name is empty or the Action cannot be found; it may also be empty when there are no keyboard or mouse Bindings included in the query. An initialized owner and input settings are required. Calling a missing component reference is not guaranteed to return a safe empty array.
function sg.InputBindingHandler:GetInputMouses() end

-- Calls GetInputsInAction using the Action name currently stored on this component. It reads device types and key strings across the whole Action, not just one selected Binding row.
---@return sg.InputBindingData[] @InputBindingData array. It is empty if the Action name is empty or the Action cannot be found; it may also be empty when there are no keyboard or mouse Bindings included in the query. An initialized owner and input settings are required. Calling a missing component reference is not guaranteed to return a safe empty array.
function sg.InputBindingHandler:GetInputs() end

-- Stores the Action and Binding paths and searches for them again in the current input settings. It first clears the previously connected Binding reference, so an incorrect name does not preserve the old connection.
---@param actionName string @Exact input Action name
---@param bindingName string @Binding row name or child path joined with /
function sg.InputBindingHandler:Rebind(actionName,bindingName) end

-- Stores a value in the connected Vector2 Binding. If Rebind or component startup has not found a valid Vector2 Binding, it finishes without storing a value. Calling it on a Button Binding or an entire directional composite Binding does not provide the same behavior.
---@param value sg.Vector2 @Value to store in the selected Vector2 Binding
function sg.InputBindingHandler:SetVector2Value(value) end



-- Auto Generated VGF Lua File (InputLocks)

---@class sg.InputLocks @An object that records input blocks by channel or Action. To control the current Game's input, use this.serviceApi.inputService.gate . An object created with sg.InputLocks.New() keeps independent records and is not automatically connected to the current Game.
---@field isBlocked boolean @Whether the Gameplay or Camera channel is blocked.
---@field SYSTEM_LOCK_KEY integer @Reserved key for system input blocks.
---@field SYSTEM_PLATFORM_LOCK_KEY integer @Reserved key for platform system input blocks.
sg.InputLocks = class()

-- constructor ()
---@return sg.InputLocks
---@overload fun():sg.InputLocks
function sg.InputLocks.New() end

-- Each call with the same tag and channel increments the count by one. The first call sets it to one. Use this when separate entry paths each manage a matching entry and exit. Use Set if a channel is already blocked and you do not want to increase its count. Empty or whitespace-only tags are not recorded.
---@param tag string @Identifier for the code managing this block; case-sensitive.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay or sg.InputChannel.Camera .
function sg.InputLocks:Block(tag,channel) end

-- Each call with the same Action and tag increments the count by one. Use it when one control must be blocked while other controls remain available. It uses records separate from the channel-wide Block method.
---@param tag string @Tag for the code managing this block; case-sensitive.
---@param actionName string @Exact Action name; case-sensitive.
function sg.InputLocks:BlockAction(tag,actionName) end

-- Removes the record for the specified tag and channel regardless of its count. If the tag is absent, no record changes. Other tags on the same channel, the same tag on another channel, Action-specific blocks, and system blocks are unaffected. Empty or whitespace-only tags are ignored.
---@param tag string @Identifier for the code managing this block; case-sensitive.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay or sg.InputChannel.Camera .
function sg.InputLocks:Clear(tag,channel) end

-- Removes the specified tag from the specified Action regardless of its count. Other tags on that Action and the same tag on other Actions remain. An absent Action or tag leaves records unchanged. Empty or whitespace-only arguments are ignored.
---@param tag string @Tag for the code managing this block; case-sensitive.
---@param actionName string @Exact Action name; case-sensitive.
function sg.InputLocks:ClearActionByTag(tag,actionName) end

-- Iterates over every Action record and removes the specified tag. Other tags remain; an Action record is removed only if no tags remain. Use this when one feature blocked several Actions and then ends.
---@param tag string @Tag for the code managing this block; case-sensitive.
function sg.InputLocks:ClearAllActionsByTag(tag) end

-- Reads only the count for the specified tag and channel. An absent tag, empty tag, or whitespace-only tag yields zero. It does not add counts from other tags on the same channel, system blocks, or Action-specific blocks. Use it to diagnose whether repeated registration and release calls match.
---@param tag string @Identifier for the code managing this block; case-sensitive.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay or sg.InputChannel.Camera .
---@return integer @The integer count for this tag. With normal increments and decrements, an absent record yields zero.
function sg.InputLocks:GetCount(tag,channel) end

-- Returns true if this Action has at least one tagged block record. It does not return the tag responsible or its count. It is not an API for listing registered Actions.
---@param actionName string @Exact Action name; case-sensitive.
---@return boolean @A boolean. Returns false when there is no record or the Action name is empty.
function sg.InputLocks:IsActionBlocked(actionName) end

-- Returns true if the specified channel has at least one system or tagged block. It does not identify the tag responsible. It is not a final input-permission check that includes Action-specific blocks or InputService.isInputLock .
---@param channel sg.InputChannel @Gameplay or Camera.
---@return boolean @A boolean. Returns false when the channel has no system or tagged block records.
function sg.InputLocks:IsChannelBlocked(channel) end

-- Adds a count of one if the tag and channel have no record. If a record exists, its count is preserved. This suits state management where repeated calls must not accumulate more blocks. It does not change a count of two created by Block back to one. Empty or whitespace-only tags are ignored.
---@param tag string @Identifier for the code managing this block; case-sensitive.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay or sg.InputChannel.Camera .
function sg.InputLocks:Set(tag,channel) end

-- Decrements the count for the same tag and channel by one. When it reaches zero, the record is removed. If the tag is absent, the call ends without changing anything. After two Block calls, one Unblock leaves one count. Empty or whitespace-only tags are ignored.
---@param tag string @Identifier for the code managing this block; case-sensitive.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay or sg.InputChannel.Camera .
function sg.InputLocks:Unblock(tag,channel) end

-- Decrements the count for the given tag on an Action by one. At zero, the tag is removed; if no tags remain, the Action block record disappears. An absent Action or tag creates no new record.
---@param tag string @Tag for the code managing this block; case-sensitive.
---@param actionName string @Exact Action name; case-sensitive.
function sg.InputLocks:UnblockAction(tag,actionName) end



-- Auto Generated VGF Lua File (InputService)

---@class sg.InputService @This Service uses the current Game's input settings. Obtain it through this.serviceApi.inputService . Read Action values by name, inspect keys and mouse buttons assigned to an Action, and access input events and locks.
---@field cursor sg.Cursor @Gets the Cursor reference prepared by InputService.
---@field GamepadEnabled boolean @Whether the current process detects a gamepad device.
---@field gate sg.InputLocks @Gets the InputLocks connected to the current Game input.
---@field isInputLock boolean @Reads or changes the input Service's global lock boolean.
---@field KeyboardEnabled boolean @Whether the current process detects a keyboard device.
---@field MouseEnabled boolean @Whether the current process detects a mouse device.
---@field OnActionPosition sg.Events.ButtonPositionActionEvent @Subscribe to Button Action presses, movement, and releases with positions.
---@field OnButtonAction sg.Events.ButtonPositionActionEvent @Subscribe to Button Action presses and releases.
---@field OnClickedActionPosition sg.Events.ClickedPositionActionEvent @Subscribe to Button Actions recognized as clicks by the input path.
---@field TouchEnabled boolean @Whether the current process detects a touchscreen device.
sg.InputService = class()

-- Finds the matching Vector2 Action, sums values from its Vector2 Bindings, and returns the normalized result. With multiple Bindings on one Action, this is the direction of their sum, not the raw value of one joystick. It does not preserve the magnitude of a small analog stick movement.
---@param actionName string @Exact name of a Vector2 Action.
---@return sg.Vector2 @A normalized Vector2 direction. It can be a zero vector if there is no input or inputs cancel each other. These cases also return a zero vector:
function sg.InputService:GetActionVector2(actionName) end

-- Reads keyboard keys configured for an Action. It collects keys directly connected through Button Bindings and keys from supported Up Down Left Right composite Bindings. It does not inspect keys currently pressed.
---@param actionName string @Exact Action name.
---@return string[] @A 1-based array of key strings. It is empty if the Action is absent or has no valid keyboard Binding to collect. This is not an array of tables with device types: read keys[i] , not keys[i].key .
function sg.InputService:GetInputKeysInAction(actionName) end

-- Reads mouse button strings assigned to an Action's direct Button Bindings. It does not wait for a mouse click or return a cursor position. The configured list is readable without pressing the mouse.
---@param actionName string @Exact Action name.
---@return string[] @A 1-based array of mouse button strings. It is empty when the Action is absent or has no mouse Button Binding to collect. Values are configured strings such as Mouse Button 1 , not booleans indicating whether a button is pressed.
function sg.InputService:GetInputMousesInAction(actionName) end

-- Reads keyboard keys and mouse buttons assigned to an Action, along with their device types. Use it to decide which keys to show in control hints. It neither returns inputs currently pressed nor creates a new Binding.
---@param actionName string @Exact name of the Action to inspect.
---@return sg.InputBindingData[] @A 1-based InputBindingData array. Each entry has deviceType and key . The device type is Keyboard or Mouse; key contains the configured key or button string. An absent Action returns an empty array.
function sg.InputService:GetInputsInAction(actionName) end



-- Auto Generated VGF Lua File (InteractPrompt)

---@class sg.InteractPrompt @A Client object that displays text and input guidance near a world target. Creating an InteractPrompt describes the creation, Inspector, and system UI setup steps. The world prompt and the TargetTracker prompt UI created on screen are separate objects.
---@field actionText string @Reads the action text used in the prompt UI.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field globalExclusive boolean @Reads whether the prompt is configured as an exclusive display candidate.
---@field holdTime number @Reads the required input hold time in seconds for the default prompt UI.
---@field inputActionName string @Reads the Project Input Action name used by the prompt.
---@field inputBindingName string @Reads the input Binding name connected to the prompt UI.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field OnInteracted sg.Events.EventVoid @Receives notice when an eligible prompt executes an interaction.
---@field OnUIHidden sg.Events.UIEntityEvent @Receives notice when the displayed prompt UI becomes hidden.
---@field OnUIInstantiated sg.Events.UIEntityEvent @
---@field OnUIShown sg.Events.UIEntityEvent @Receives notice when the created prompt UI becomes visible.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field promptText string @Reads the target text used in the prompt UI.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.InteractPrompt = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.InteractPrompt:CastByType(type) end

-- 
function sg.InteractPrompt:Destroy() end

-- Clears the prompt's display candidacy and input hold state.
function sg.InteractPrompt:DisablePrompt() end

-- Enables the prompt as a display candidate and reevaluates current conditions.
function sg.InteractPrompt:EnablePrompt() end

-- 
---@param query string @
---@return sg.Entity @
function sg.InteractPrompt:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.InteractPrompt:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.InteractPrompt:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.InteractPrompt:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.InteractPrompt:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.InteractPrompt:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.InteractPrompt:HasTag(tag) end

-- Immediately requests an interaction for a currently eligible prompt.
function sg.InteractPrompt:Interact() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.InteractPrompt:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.InteractPrompt:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.InteractPrompt:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.InteractPrompt:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.InteractPrompt:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.InteractPrompt:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.InteractPrompt:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.InteractPrompt:SetTransform(position,rotation) end

-- 
function sg.InteractPrompt:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.InteractPrompt:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.InteractPrompt:Translate(delta) end



-- Auto Generated VGF Lua File (InteractPromptService)

---@class sg.InteractPromptService @This is the maximum number of prompt sources (panels) that may have focus at once among interaction prompts meeting current display conditions. It does not change the number of buttons inside a panel or the count of InteractPrompt objects in the Scene.
---@field globalMaxCount integer @Reads or changes the maximum number of prompt sources that can hold focus at once.
sg.InteractPromptService = class()



-- Auto Generated VGF Lua File (Inventory)

---@class sg.Inventory @Manages the Player's held item stacks. Obtain it from the current Player's player.inventory ; there is no public constructor for manually creating a new Inventory. Finding a Player and readiness of its Character or Inventory are separate, so check each reference.
---@field name string @
---@field OnAllItemsRemoved sg.Events.SubscriptionEvent @Receives notification that all items in this Inventory were removed.
---@field OnItemChanged sg.Events.ItemChangedEvent @Receives a change in the amount of an Item in this Inventory.
---@field OnItemPickedUp sg.Events.ItemPickupEvent @Receives the item ID and quantity actually added to this Inventory.
---@field OnItemRemoved sg.Events.ItemEvent @Receives notification of an explicit Item removal from this Inventory.
---@field OnItemUseFinished sg.Events.ItemEvent @Receives an Item whose use ended in the Inventory belonging to the using Character's Player.
sg.Inventory = class()

-- Adds the input Item's pickupAmount to the Inventory. A nil input ends processing, and an empty ID stops with a warning. If the Scene path is empty, as with an original resource, it first creates an Item and stops with a warning if creation fails. An unsaved Scene instance is also affected by this classification , so save the Scene before practicing with a Scene reference.
---@param item sg.Item @Grant input with pickup amount, maximum amount, and overflow settings. It is a Scene instance or original resource.
function sg.Inventory:AddItem(item) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Inventory:CastByType(type) end

-- Removes all Items held by this Inventory's Player on the Server.
function sg.Inventory:RemoveAllItems() end

-- Removes the specified Item owned by this Inventory's Player on the Server.
---@param item sg.Item @Actual Item instance held or equipped by this Inventory's Player. nil returns with a warning; do not substitute an Item ID string or original prefab.
function sg.Inventory:RemoveItem(item) end



-- Auto Generated VGF Lua File (Item)

---@class sg.Item @Covers the profile describing an item type and the state of an actual held stack. itemId is the type's string ID, while instanceId is the integer ID assigned to the current instance. The Hierarchy name is separate from both IDs.
---@field activeSelf boolean @
---@field amount integer @Reads the current item stack quantity or changes it directly on the Server.
---@field angularVelocity sg.Vector3 @
---@field childCount integer @
---@field consumeAtUse boolean @Reads whether the item is configured to reduce its quantity on use.
---@field coolTime number @Reads the item's configured use cooldown duration.
---@field createNewItemOnOverflow boolean @Reads the setting that creates a new stack when the quantity overflows.
---@field dropOnSpawn boolean @Reads or changes on the Server whether falling is used for a World-state Item.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasPhysics boolean @
---@field instanceId integer @Reads the instance ID assigned to the current item stack.
---@field isActiveInWorld boolean @Reads the flag allowing the item's world appearance.
---@field isOnCooldown boolean @Reads whether this item type has a positive remaining cooldown.
---@field itemDescription string @Reads the item profile's description string.
---@field itemIcon sg.Sprite @Reads the icon Sprite connected to the item profile.
---@field itemId string @Reads the ID string identifying the item type.
---@field itemName string @Reads the item profile's display name.
---@field itemType sg.ItemType @Reads the item profile's Equip or General classification.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field mainPiece sg.Piece @
---@field mass number @
---@field maxCount integer @Reads the maximum quantity configured for one item stack.
---@field name string @
---@field OnDestroyed sg.Events.ItemEvent @Receives the Item during destruction.
---@field OnEquipped sg.Events.ItemEvent @Receives the Item when equipping takes effect.
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @
---@field OnPieceAdded sg.Events.PieceEvent @
---@field OnPieceRemoved sg.Events.PieceEvent @
---@field OnUnequipped sg.Events.ItemEvent @Receives the Item during the unequip procedure.
---@field OnUseBegin sg.Events.ItemEvent @Receives the Item when use begins.
---@field parent sg.GameEntity @
---@field pickupAmount integer @Reads the configured quantity for world pickup.
---@field pieces sg.Piece[] @
---@field position sg.Vector3 @
---@field remainingCoolTime number @Reads the remaining cooldown for this item type from the owner's Inventory.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
---@field useable boolean @Reads the item profile's usability setting.
---@field useGravity boolean @
---@field velocity sg.Vector3 @
---@field worldPlacement boolean @Reads the item's world placement setting.
sg.Item = class()

-- 
---@param force sg.Vector3 @
---@param forceMode sg.ForceMode @
function sg.Item:AddForce(force,forceMode) end

-- 
---@param torque sg.Vector3 @
---@param forceMode sg.ForceMode @
function sg.Item:AddTorque(torque,forceMode) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Item:CastByType(type) end

-- 
function sg.Item:ClearVelocity() end

-- 
function sg.Item:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Item:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Item:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Item:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Item:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Item:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Item:GetChildren() end

-- Searches upward from the current parent. If it encounters a Character first, it returns that Character; if it encounters a Player first, it returns that Player's current character. It returns nil if neither path yields a reference. After encountering a Player without a Character, it does not keep searching higher parents for another Character.
---@return sg.Character @Character or nil. Check whether an owner was found before using the reference.
function sg.Item:GetOwnerCharacter() end

-- Searches upward from the current parent. If it encounters a Player first, it returns that Player; if it encounters a Character first, it returns that Character's player. If the Character has no player, it returns nil and does not continue searching for another Player above that Character.
---@return sg.Player @Player or nil. Check whether an owner was found before using the reference.
function sg.Item:GetOwnerPlayer() end

-- 
---@param pieceName string @
---@return sg.Piece @
function sg.Item:GetPiece(pieceName) end

-- 
---@param pieceName string @
---@return boolean @
function sg.Item:HasPiece(pieceName) end

-- 
---@param tag string @
---@return boolean @
function sg.Item:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Item:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Item:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Item:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Item:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Item:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Item:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Item:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Item:SetTransform(position,rotation) end

-- If enabled differs from the current value, it changes isActiveInWorld and reapplies the Ground and Equip appearances for the current Item state. If it is the same value, it makes no further update. There is no return value.
---@param enabled boolean @The world appearance flag. True allows it; false disallows it.
function sg.Item:SetWorldEnabled(enabled) end

-- 
function sg.Item:SyncTransform() end

-- 
---@param position sg.Vector3 @
---@return boolean @
function sg.Item:Teleport(position) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
---@return boolean @
function sg.Item:Teleport(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Item:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.Item:Translate(delta) end



-- Auto Generated VGF Lua File (LeaderboardService)

---@class sg.LeaderboardService @This is the leaderboard Service for the current Room. Obtain it through this.serviceApi.leaderboardService . Server submits scores for actual Players, while Client queries applied leaderboard settings and ranking lists. To distinguish execution roles in one Script, first read API execution roles .
sg.LeaderboardService = class()

-- On a Client with leaderboard configuration ready, the service sends one request at a time. If an earlier query on the same service is still being processed, a new request finishes with an ANOTHER_REQUEST_IN_PROGRESS error. Do not assume that multiple screens using the same service can process simultaneous requests independently.
---@param seasonIndex integer @Current season is 0; previous seasons are -1 through -3. Values outside the range are clamped to -3 through 0.
---@param dataIndex integer @Starting index for the query. Use the service's default starting value of 1 for the first query.
---@param dataSize integer @Requested data size. The example uses 10.
---@param callback function @function(code, message, data)
function sg.LeaderboardService:GetData(seasonIndex,dataIndex,dataSize,callback) end

-- Use this method to build the leaderboard screen's title, score column names, and season selector. Query player ranking rows separately with GetData .
---@param callback function @function(code, message, info)
function sg.LeaderboardService:GetInfo(callback) end

-- Submits a score for a currently connected player to the leaderboard. playerId is the Player's id obtained through PlayerService . Do not substitute the player's index in an array or a platform user ID. A request might not be sent if the connection is gone or no connected Player has that ID.
---@param playerId integer @id of a currently connected Player
---@param rankStats table @Contiguous numeric score array starting at index 1
---@param callback function @function(playerId, success, message)
function sg.LeaderboardService:SetData(playerId,rankStats,callback) end



-- Auto Generated VGF Lua File (Light)

---@class sg.Light @This component controls a light source's color and intensity.
---@field color sg.Color @Reads or sets the light source's RGBA color.
---@field gameEntity sg.GameEntity @
---@field intensity number @Reads or sets the brightness multiplier applied to the light's color.
---@field name string @
---@field transform sg.Transform @
sg.Light = class()



-- Auto Generated VGF Lua File (LineRenderer)

---@class sg.LineRenderer @LineRenderer connects specified points. Use it when you need direct control of point positions, such as a route guide or connecting line. It differs from TrailRenderer, which accumulates points as an object moves.
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field endColor sg.Color @Reads or sets the color at the end of the line.
---@field endWidth number @Reads or sets the width at the end of the line.
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @
---@field materials sg.Material[] @
---@field name string @
---@field positionCount integer @Reads or sets the number of points making up the line.
---@field receiveShadows boolean @
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @
---@field sharedMaterial sg.Material @
---@field sharedMaterials sg.Material[] @
---@field startColor sg.Color @Reads or sets the color where the line begins.
---@field startWidth number @Reads or sets the width where the line begins.
---@field transform sg.Transform @
---@field widthMultiplier number @Reads or sets the overall multiplier applied to the width curve.
sg.LineRenderer = class()

-- Gets one point at the specified index in the line.
---@param index integer @Point index from 0 through positionCount-1.
---@return sg.Vector3 @Returns one Vector3 . Index is from 0 through positionCount-1.
function sg.LineRenderer:GetPosition(index) end

-- Copies points into the supplied position storage and returns the count copied.
---@param positions sg.Vector3[] @Array to receive coordinates. An ordinary Lua table does not receive the results, so do not use it to query coordinates.
---@return integer @Returns the number of filled points as an integer, not a coordinate table. With an ordinary Lua table, use only the returned count and read coordinates using GetPosition .
function sg.LineRenderer:GetPositions(positions) end

-- Changes one existing point in the line.
---@param index integer @Existing zero-based point index.
---@param position sg.Vector3 @Position to store at that point.
function sg.LineRenderer:SetPosition(index,position) end

-- Sets several points at once to match the prepared point count.
---@param positions sg.Vector3[] @Lua table of consecutive Vector3 values starting at key 1. Set positionCount first.
function sg.LineRenderer:SetPositions(positions) end

-- Removes intermediate points within a tolerance to simplify the line.
---@param tolerance number @Simplification error tolerance. A larger value allows greater shape changes.
function sg.LineRenderer:Simplify(tolerance) end



-- Auto Generated VGF Lua File (LocalizationService)

---@class sg.LocalizationService @This Service looks up translated game text in the current Room. Obtain a reference through this.serviceApi.localizationService and pass a text key to GetText. This API does not create the Service or add translation tables during Play.
sg.LocalizationService = class()

-- Finds game text matching the key and current language in the applied Localization runtime data. This differs from the lookup API for the system text table. Match the key's spelling and letter case exactly.
---@param key string @Game text key stored in the Localization table
---@return string @Returns a string in the current language or Error Key : key . A missing translation for a specific key does not automatically fall back to English. An initialization error when Service runtime data has not been applied falls outside this ordinary missing-entry return contract.
function sg.LocalizationService:GetText(key) end



-- Auto Generated VGF Lua File (LogService)

---@class sg.LogService @Records game progress, cautions, errors, and investigation messages at defined levels. Add an eventName string to identify records of the same kind. Distinguish this Service path from ScriptObject.Log , which is useful for checking where a ScriptObject executes.
sg.LogService = class()

-- Use it to distinguish detailed checkpoints while investigating a feature. Despite its name, Debug does not appear as a separate Editor Debug output level.
---@param message string @Message to record.
---@param eventName string @Optional identifier string; omit it to record without an event name.
function sg.LogService:Debug(message,eventName) end

-- Use it to distinguish detailed checkpoints while investigating a feature. Despite its name, Debug does not appear as a separate Editor Debug output level.
---@param message string @Message to record.
function sg.LogService:Debug(message) end

-- Use it when a condition prevents further progress. The calling code separately decides whether to stop game logic or retry.
---@param message string @Message to record.
---@param eventName string @Optional identifier string; omit it to record without an event name.
function sg.LogService:Error(message,eventName) end

-- Use it when a condition prevents further progress. The calling code separately decides whether to stop game logic or retry.
---@param message string @Message to record.
function sg.LogService:Error(message) end

-- Use it for expected progress such as entry and completion.
---@param message string @Message to record.
---@param eventName string @Optional identifier string; omit it to record without an event name.
function sg.LogService:Info(message,eventName) end

-- Use it for expected progress such as entry and completion.
---@param message string @Message to record.
function sg.LogService:Info(message) end

-- Use it to distinguish conditions to inspect, such as missing optional settings or fallback behavior.
---@param message string @Message to record.
---@param eventName string @Optional identifier string; omit it to record without an event name.
function sg.LogService:Warn(message,eventName) end

-- Use it to distinguish conditions to inspect, such as missing optional settings or fallback behavior.
---@param message string @Message to record.
function sg.LogService:Warn(message) end



-- Auto Generated VGF Lua File (LuaAsyncHandle)

---@class sg.LuaAsyncHandle @This is the job control reference returned by ScriptObject.AsyncCall . Use Pause , Resume , and Stop to control its coroutine. It provides no direct constructor or State, IsDone, Thread, or Dispose property or method. Do not use undocumented state names as properties.
sg.LuaAsyncHandle = class()

-- Call this on a valid job handle returned by AsyncCall. It changes only an active job into the paused state; calling it on a job already paused, stopped, or normally completed does not change its state. If the job is currently in a positive wait, it wakes that wait, subtracts only the game time already elapsed, and stores the remaining time. Time spent paused is not deducted from that remaining wait.
function sg.LuaAsyncHandle:Pause() end

-- Returns a job paused with Pause to the running state. It does not create a new job or call the function again from its first line. The job continues through its remaining positive wait, then runs the next Lua code.
function sg.LuaAsyncHandle:Resume() end

-- Stops any further execution of an AsyncCall job. It ends waits and pauses and proceeds with termination cleanup; Resume cannot continue it afterward. It does not undo logs already written or game state already changed. Owner code outside the job must restore any state that requires recovery.
function sg.LuaAsyncHandle:Stop() end



-- Auto Generated VGF Lua File (Material)

---@class sg.Material @A Material stores colors, numbers, textures, and keyword states for a Shader. It differs from the friction and restitution settings of PhysicMaterial . The names and types actually declared in the Shader determine their meaning; do not copy property names from another Material example without checking.
---@field color sg.Color @Reads or sets the Material's representative color.
---@field doubleSidedGI boolean @Reads this Material's double-sided Global Illumination setting.
---@field enableInstancing boolean @Reads whether GPU instancing is enabled on this Material.
---@field mainTexture sg.Texture @Gets or sets the Material's representative texture.
---@field mainTextureOffset sg.Vector2 @Reads or sets the representative texture's UV offset.
---@field mainTextureScale sg.Vector2 @Reads or sets the representative texture's UV scale.
---@field passCount integer @Reads the current Material's Shader pass count.
---@field renderQueue integer @Reads the render queue value used by this Material.
sg.Material = class()

-- Turns off a named local Shader keyword on this Material.
---@param keyword string @Actual keyword name; the example uses _ ALPHATEST_ON.
function sg.Material:DisableKeyword(keyword) end

-- Turns on a named local Shader keyword on this Material.
---@param keyword string @Actual keyword name; the example uses _ ALPHATEST_ON.
function sg.Material:EnableKeyword(keyword) end

-- Reads a named Shader color property.
---@param name string @Shader property name; the example uses _ BaseColor
---@return sg.Color @Returns a Color property value.
function sg.Material:GetColor(name) end

-- Reads a named Shader color property.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return sg.Color @Returns a Color property value.
function sg.Material:GetColor(nameID) end

-- Reads a Shader float property.
---@param name string @Shader property name; the example uses _ Smoothness
---@return number @Returns a number property value.
function sg.Material:GetFloat(name) end

-- Reads a Shader float property.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return number @Returns a number property value.
function sg.Material:GetFloat(nameID) end

-- Reads a float-backed Shader value as an integer through the older API.
---@param name string @Shader property name; the example uses _ Cull
---@return integer @Returns an integer property value.
function sg.Material:GetInt(name) end

-- Reads a float-backed Shader value as an integer through the older API.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return integer @Returns an integer property value.
function sg.Material:GetInt(nameID) end

-- Reads a Shader property declared with the Integer type.
---@param name string @Name of a property actually declared as Integer
---@return integer @Returns an integer value.
function sg.Material:GetInteger(name) end

-- Reads a Shader property declared with the Integer type.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return integer @Returns an integer value.
function sg.Material:GetInteger(nameID) end

-- Gets the texture in a named Shader slot.
---@param name string @Shader texture property name
---@return sg.Texture @Returns a Texture or nil. Check it before calling any required read API.
function sg.Material:GetTexture(name) end

-- Gets the texture in a named Shader slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return sg.Texture @Returns a Texture or nil. Check it before calling any required read API.
function sg.Material:GetTexture(nameID) end

-- Reads the UV offset of a named texture slot.
---@param name string @Shader property name; the example uses _ BaseMap
---@return sg.Vector2 @Returns a Vector2 property value.
function sg.Material:GetTextureOffset(name) end

-- Reads the UV offset of a named texture slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return sg.Vector2 @Returns a Vector2 property value.
function sg.Material:GetTextureOffset(nameID) end

-- Reads the UV scale of a named texture slot.
---@param name string @Shader property name; the example uses _ BaseMap
---@return sg.Vector2 @Returns a Vector2 property value.
function sg.Material:GetTextureScale(name) end

-- Reads the UV scale of a named texture slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return sg.Vector2 @Returns a Vector2 property value.
function sg.Material:GetTextureScale(nameID) end

-- Reads a named four-component Shader vector.
---@param name string @Shader property name; the example uses _ Dyeing_Texture_Tiling
---@return sg.Vector4 @Returns a Vector4 property value.
function sg.Material:GetVector(name) end

-- Reads a named four-component Shader vector.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@return sg.Vector4 @Returns a Vector4 property value.
function sg.Material:GetVector(nameID) end

-- Reads whether a named local Shader keyword is enabled on this Material.
---@param keyword string @Actual keyword name; the example uses _ ALPHATEST_ON.
---@return boolean @Read the current keyword state. This boolean alone does not determine whether the final pixels are transparent.
function sg.Material:IsKeywordEnabled(keyword) end

-- Sets a named Shader color property.
---@param name string @Shader property name; the example uses _ BaseColor
---@param value sg.Color @Value to assign.
function sg.Material:SetColor(name,value) end

-- Sets a named Shader color property.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value sg.Color @Value to assign.
function sg.Material:SetColor(nameID,value) end

-- Sets a Shader float property.
---@param name string @Shader property name; the example uses _ Smoothness
---@param value number @Value to assign.
function sg.Material:SetFloat(name,value) end

-- Sets a Shader float property.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value number @Value to assign.
function sg.Material:SetFloat(nameID,value) end

-- Sets a float-backed Shader value as an integer through the older API.
---@param name string @Shader property name; the example uses _ Cull
---@param value integer @Value to assign.
function sg.Material:SetInt(name,value) end

-- Sets a float-backed Shader value as an integer through the older API.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value integer @Value to assign.
function sg.Material:SetInt(nameID,value) end

-- Sets a Shader property declared with the Integer type.
---@param name string @Name of a property actually declared as Integer
---@param value integer @Integer value to assign.
function sg.Material:SetInteger(name,value) end

-- Sets a Shader property declared with the Integer type.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value integer @Integer value to assign.
function sg.Material:SetInteger(nameID,value) end

-- Assigns a texture to a named Shader slot.
---@param name string @Name of an actual Shader texture property
---@param value sg.Texture @Prepared non-nil Texture.
function sg.Material:SetTexture(name,value) end

-- Assigns a texture to a named Shader slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value sg.Texture @Prepared non-nil Texture.
function sg.Material:SetTexture(nameID,value) end

-- Sets the UV offset of a named texture slot.
---@param name string @Shader property name; the example uses _ BaseMap
---@param value sg.Vector2 @Value to assign.
function sg.Material:SetTextureOffset(name,value) end

-- Sets the UV offset of a named texture slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value sg.Vector2 @Value to assign.
function sg.Material:SetTextureOffset(nameID,value) end

-- Sets the UV scale of a named texture slot.
---@param name string @Shader property name; the example uses _ BaseMap
---@param value sg.Vector2 @Value to assign.
function sg.Material:SetTextureScale(name,value) end

-- Sets the UV scale of a named texture slot.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value sg.Vector2 @Value to assign.
function sg.Material:SetTextureScale(nameID,value) end

-- Sets a named four-component Shader vector.
---@param name string @Shader property name; the example uses _ Dyeing_Texture_Tiling
---@param value sg.Vector4 @Value to assign.
function sg.Material:SetVector(name,value) end

-- Sets a named four-component Shader vector.
---@param nameID integer @Verified runtime ID of that Shader property, used instead of its name.
---@param value sg.Vector4 @Value to assign.
function sg.Material:SetVector(nameID,value) end



-- Auto Generated VGF Lua File (MeshCollider)

---@class sg.MeshCollider @MeshCollider is a component that represents a collision volume with Mesh geometry. Use it for shapes that a box, sphere, or capsule cannot adequately represent. It has a different role from the rendering MeshRenderer; a visible model alone does not establish that a valid collision Mesh is prepared.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field sharedMaterial sg.PhysicMaterial @
---@field transform sg.Transform @
sg.MeshCollider = class()

-- 
---@param point sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshCollider:ClosestPoint(point) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshCollider:ClosestPointOnBounds(position) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.RaycastHit @
function sg.MeshCollider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (MeshPiece)

---@class sg.MeshPiece @MeshPiece is a visual piece that uses MeshFilter and MeshRenderer. The presence of components is separate from an actual Mesh or Material connection. Assign an actual MeshPiece from the Scene in the Inspector and verify it with CastByType. Do not create a new Scene object through a public constructor.
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field hasMesh boolean @Checks MeshPiece's rendering setup and state with hasMesh.
---@field hasMeshFilter boolean @Checks MeshPiece's rendering setup and state with hasMeshFilter.
---@field hasMeshRenderer boolean @Checks MeshPiece's rendering setup and state with hasMeshRenderer.
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field materialCount integer @Checks MeshPiece's rendering setup and state with materialCount.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field rendererBounds sg.Bounds @Reads MeshPiece's rendering bounds with rendererBounds.
---@field rendererEnabled boolean @Checks MeshPiece's rendering setup and state with rendererEnabled.
---@field rendererLocalBounds sg.Bounds @Reads MeshPiece's rendering bounds with rendererLocalBounds.
---@field rendererVisible boolean @Checks MeshPiece's rendering setup and state with rendererVisible.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.MeshPiece = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.MeshPiece:CastByType(type) end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.MeshPiece:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.MeshPiece:ColliderRaycast(ray,maxDistance) end

-- 
function sg.MeshPiece:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.MeshPiece:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.MeshPiece:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.MeshPiece:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.MeshPiece:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.MeshPiece:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.MeshPiece:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.MeshPiece:GetChildren() end

-- Checks whether the specified slot Material's Shader has a property with the exact name. The result does not determine a specific type such as Color, Vector, or Int. Code that needs the type should use the corresponding TryGetMaterial function.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The exact Shader property name to check.
---@return boolean @It returns a boolean. It is true if the property is found on a valid Material and Shader. It is false if the slot is out of range, the name is empty, or the Material, Shader, or property is missing.
function sg.MeshPiece:HasMaterialProperty(materialIndex,propertyName) end

-- 
---@param tag string @
---@return boolean @
function sg.MeshPiece:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.MeshPiece:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.MeshPiece:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.MeshPiece:SetActive(active) end

-- It handles Shader properties declared as Color. Do not treat a Vector property as a color based on its name alone.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The actual Shader property name. The example uses _BaseColor .
---@param value sg.Color @The value to set.
---@return boolean @It returns a boolean. It is true when the value is set after passing type and target conditions, and false when supported conditions are not met. Do not treat rejection of a Client-only call on the Server as equivalent to a false return.
function sg.MeshPiece:SetMaterialColor(materialIndex,propertyName,value) end

-- It handles properties declared as Float or Range. Range is an explicitly allowed exception for this API. It does not automatically convert an Int property to Float.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The actual Shader property name. The example uses _Metallic .
---@param value number @The value to set.
---@return boolean @It returns a boolean. It is true when the value is set after passing type and target conditions, and false when supported conditions are not met. Do not treat rejection of a Client-only call on the Server as equivalent to a false return.
function sg.MeshPiece:SetMaterialFloat(materialIndex,propertyName,value) end

-- Use this when the Shader property's actual type is Int. Float, Range, and enum labels displayed as numbers do not automatically become Int. This API does not convert between Float/Range and Int.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The Shader property name actually declared as Int.
---@param value integer @The integer value to set.
---@return boolean @It returns true when a value is assigned to a property meeting the conditions, or false when supported conditions are not met. On the Server, the Client-only call itself may be rejected, so a false check does not replace handling that error.
function sg.MeshPiece:SetMaterialInt(materialIndex,propertyName,value) end

-- It handles the UV offset of a property declared as Texture. It does not replace the Texture resource or move the Piece. The Texture property's offset exists separately even if no Texture is actually assigned to the slot.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The actual Shader property name. The example uses _BaseMap .
---@param value sg.Vector2 @The value to set.
---@return boolean @It returns a boolean. It is true when the value is set after passing type and target conditions, and false when supported conditions are not met. Do not treat rejection of a Client-only call on the Server as equivalent to a false return.
function sg.MeshPiece:SetMaterialTextureOffset(materialIndex,propertyName,value) end

-- It handles the UV scale of a property declared as Texture. It does not change the Mesh Transform scale or Texture pixel size. Whether repetition or magnification appears on screen depends on the Shader, Texture, and sampling settings.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The actual Shader property name. The example uses _BaseMap .
---@param value sg.Vector2 @The value to set.
---@return boolean @It returns a boolean. It is true when the value is set after passing type and target conditions, and false when supported conditions are not met. Do not treat rejection of a Client-only call on the Server as equivalent to a false return.
function sg.MeshPiece:SetMaterialTextureScale(materialIndex,propertyName,value) end

-- It handles four-component properties declared as Vector. It cannot be used in place of properties declared as Vector3 or Color. Whether a value change appears on screen depends on Shader usage conditions and Texture settings.
---@param materialIndex integer @A zero-based Material slot.
---@param propertyName string @The actual Shader property name. The example uses _Dyeing_Texture_Tiling .
---@param value sg.Vector4 @The value to set.
---@return boolean @It returns a boolean. It is true when the value is set after passing type and target conditions, and false when supported conditions are not met. Do not treat rejection of a Client-only call on the Server as equivalent to a false return.
function sg.MeshPiece:SetMaterialVector(materialIndex,propertyName,value) end

-- 
---@param gameEntity sg.GameEntity @
function sg.MeshPiece:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.MeshPiece:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.MeshPiece:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.MeshPiece:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.MeshPiece:SetTransform(position,rotation) end

-- 
function sg.MeshPiece:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.MeshPiece:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.MeshPiece:Translate(delta) end

-- It handles Shader properties declared as Color. Do not treat a Vector property as a color based on its name alone.
---@param materialIndex integer @
---@param propertyName string @The actual Shader property name. The example uses _BaseColor .
---@return boolean, sg.Color @It returns a boolean and Color. Check the success boolean before using the value. On failure, it returns a Color with all RGBA components set to 0; do not use that default value itself as a failure signal.
function sg.MeshPiece:TryGetMaterialColor(materialIndex,propertyName) end

-- It handles properties declared as Float or Range. Range is an explicitly allowed exception for this API. It does not automatically convert an Int property to Float.
---@param materialIndex integer @
---@param propertyName string @The actual Shader property name. The example uses _Metallic .
---@return boolean, number @It returns a boolean and number. Check the success boolean before using the value. On failure, it returns 0; do not use that default value itself as a failure signal.
function sg.MeshPiece:TryGetMaterialFloat(materialIndex,propertyName) end

-- Use this when the Shader property's actual type is Int. Float, Range, and enum labels displayed as numbers do not automatically become Int. This API does not convert between Float/Range and Int.
---@param materialIndex integer @
---@param propertyName string @The Shader property name actually declared as Int.
---@return boolean, integer @The first return value indicates success. On failure, the second return value is the default 0. A valid integer can also be 0, so do not infer failure from zero alone.
function sg.MeshPiece:TryGetMaterialInt(materialIndex,propertyName) end

-- It handles the UV offset of a property declared as Texture. It does not replace the Texture resource or move the Piece. The Texture property's offset exists separately even if no Texture is actually assigned to the slot.
---@param materialIndex integer @
---@param propertyName string @The actual Shader property name. The example uses _BaseMap .
---@return boolean, sg.Vector2 @It returns a boolean and Vector2. Check the success boolean before using the value. On failure, it returns (0,0); do not use that default value itself as a failure signal.
function sg.MeshPiece:TryGetMaterialTextureOffset(materialIndex,propertyName) end

-- It handles the UV scale of a property declared as Texture. It does not change the Mesh Transform scale or Texture pixel size. Whether repetition or magnification appears on screen depends on the Shader, Texture, and sampling settings.
---@param materialIndex integer @
---@param propertyName string @The actual Shader property name. The example uses _BaseMap .
---@return boolean, sg.Vector2 @It returns a boolean and Vector2. Check the success boolean before using the value. On failure, it returns (0,0); do not use that default value itself as a failure signal.
function sg.MeshPiece:TryGetMaterialTextureScale(materialIndex,propertyName) end

-- It handles four-component properties declared as Vector. It cannot be used in place of properties declared as Vector3 or Color. Whether a value change appears on screen depends on Shader usage conditions and Texture settings.
---@param materialIndex integer @
---@param propertyName string @The actual Shader property name. The example uses _Dyeing_Texture_Tiling .
---@return boolean, sg.Vector4 @It returns a boolean and Vector4. Check the success boolean before using the value. On failure, it returns (0,0,0,0); do not use that default value itself as a failure signal.
function sg.MeshPiece:TryGetMaterialVector(materialIndex,propertyName) end



-- Auto Generated VGF Lua File (MeshRenderer)

---@class sg.MeshRenderer @MeshRenderer is a component that displays a Mesh. Use the common Renderer API for visibility, shadows, and Materials. Distinguish it from SkinnedMeshRenderer, which displays a Mesh deformed by bones.
---@field bounds sg.Bounds @
---@field enabled boolean @Reads or sets whether this Renderer is used for rendering.
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @Gets or sets the first individual Material instance of the Renderer.
---@field materials sg.Material[] @
---@field name string @
---@field receiveShadows boolean @Reads or sets whether the Renderer receives shadows.
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @Sets how the Renderer casts shadows.
---@field sharedMaterial sg.Material @Gets or sets the first shared Material of the Renderer.
---@field sharedMaterials sg.Material[] @
---@field transform sg.Transform @
sg.MeshRenderer = class()



-- Auto Generated VGF Lua File (MinMax)

---@class sg.MinMax @A value object that groups a minimum and maximum. Obtain the current effective pitch range from GetEffectivePitchRange , then read Min and Max. The return is one object, not two numbers.
---@field Max number @Maximum of the range.
---@field Min number @Minimum of the range.
sg.MinMax = class()

-- constructor ()
---@return sg.MinMax
---@overload fun():sg.MinMax
function sg.MinMax.New() end



-- Auto Generated VGF Lua File (MountPoint)

---@class sg.MountPoint @A point of attachment representing a specific Figure Anchor. Get a point that has already been registered and whose Anchor has been resolved through Character.GetMountPoint or Figure.GetMountPoint . Do not treat an arbitrary bone name or Transform reference as a MountPoint.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field mountPointId string @Reads the identifier set on MountPoint.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.MountPoint = class()

-- Attaches an object to this MountPoint's Anchor with the default local transform.
---@param gameEntity sg.GameEntity @The actual instance to attach.
---@return boolean @Return type: boolean.
function sg.MountPoint:Attach(gameEntity) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.MountPoint:CastByType(type) end

-- 
function sg.MountPoint:Destroy() end

-- Detaches an object directly attached to this MountPoint.
---@param gameEntity sg.GameEntity @The directly attached instance to detach.
---@return boolean @Return type: boolean.
function sg.MountPoint:Detach(gameEntity) end

-- 
---@param query string @
---@return sg.Entity @
function sg.MountPoint:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.MountPoint:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.MountPoint:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.MountPoint:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.MountPoint:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.MountPoint:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.MountPoint:HasTag(tag) end

-- Converts a direction from world space to Anchor local space.
---@param value sg.Vector3 @A direction in world space.
---@return sg.Vector3 @
function sg.MountPoint:InverseTransformDirection(value) end

-- Converts a point from world space to Anchor local space.
---@param value sg.Vector3 @A point in world space.
---@return sg.Vector3 @
function sg.MountPoint:InverseTransformPoint(value) end

-- Converts a vector from world space to Anchor local space.
---@param value sg.Vector3 @A vector in world space.
---@return sg.Vector3 @
function sg.MountPoint:InverseTransformVector(value) end

-- 
---@param targetPosition sg.Vector3 @
function sg.MountPoint:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.MountPoint:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.MountPoint:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.MountPoint:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.MountPoint:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.MountPoint:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.MountPoint:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.MountPoint:SetTransform(position,rotation) end

-- 
function sg.MountPoint:SyncTransform() end

-- Converts a direction from Anchor local space to world space.
---@param value sg.Vector3 @A direction in Anchor local space.
---@return sg.Vector3 @
function sg.MountPoint:TransformDirection(value) end

-- Converts a point from Anchor local space to world space.
---@param value sg.Vector3 @A point in Anchor local space.
---@return sg.Vector3 @
function sg.MountPoint:TransformPoint(value) end

-- Converts a vector from Anchor local space to world space.
---@param value sg.Vector3 @A vector in Anchor local space.
---@return sg.Vector3 @
function sg.MountPoint:TransformVector(value) end

-- 
---@param delta sg.Vector3 @
function sg.MountPoint:Translate(delta) end



-- Auto Generated VGF Lua File (ShapeModule)

---@class sg.ParticleSystem.ShapeModule @ShapeModule controls the position, rotation, and scale of the shape where particles begin. The Transform of the effect object, how particles move during their lifetimes, and the Renderer display size are separate controls.
---@field position sg.Vector3 @Applies an offset to the position of the particle emission shape.
---@field rotation sg.Vector3 @Applies rotation to the particle emission shape.
---@field scale sg.Vector3 @Adjusts the size of the particle emission shape along each axis.
sg.ParticleSystem.ShapeModule = class()



-- Auto Generated VGF Lua File (ParticleSystem)

---@class sg.ParticleSystem @ParticleSystem emits particles and manages playback, pause, and stopped states. One effect prefab can contain several ParticleSystems. Plan separately for the target component, whether to include children, particles already alive, and future emission.
---@field gameEntity sg.GameEntity @
---@field has3DParticleRotations boolean @Checks whether particle rotations use only Z or separate X, Y, and Z values.
---@field hasNonUniformParticleSizes boolean @Checks whether particle sizes use one shared value or separate axis values.
---@field isEmitting boolean @Reads whether the system is emitting particles.
---@field isPaused boolean @Reads whether the system is paused.
---@field isPlaying boolean @Reads whether the system is playing.
---@field isStopped boolean @Reads whether the system is stopped.
---@field name string @
---@field particleCount integer @Reads the number of currently living particles in this system.
---@field proceduralSimulationSupported boolean @Reads whether the current settings support procedural simulation.
---@field randomSeed integer @Reads or sets the random seed for particle emission.
---@field shape sg.ParticleSystem.ShapeModule @Gets the module for accessing this ParticleSystem's emission shape.
---@field time number @Reads the current playback position in seconds.
---@field totalTime number @Reads total playback time including Start Delay, in seconds.
---@field transform sg.Transform @
---@field useAutoRandomSeed boolean @Sets whether to generate a random seed automatically for each playback.
sg.ParticleSystem = class()

-- Removes currently living particles.
---@param withChildren boolean @Include child ParticleSystems when true. Defaults to true; this example uses false to target only particle1.
function sg.ParticleSystem:Clear(withChildren) end

-- Removes currently living particles.
function sg.ParticleSystem:Clear() end

-- Checks whether particles are alive or more may be emitted.
---@param withChildren boolean @Include child ParticleSystems when true. Defaults to true; this example uses false to target only particle1.
---@return boolean @boolean. True if particles are alive or the system may emit more later. It does not describe whether the effect has ended on every remote Client.
function sg.ParticleSystem:IsAlive(withChildren) end

-- Checks whether particles are alive or more may be emitted.
---@return boolean @boolean. True if particles are alive or the system may emit more later. It does not describe whether the effect has ended on every remote Client.
function sg.ParticleSystem:IsAlive() end

-- Pauses new particle emission and updates to existing particles.
---@param withChildren boolean @Include child ParticleSystems when true. Defaults to true; this example uses false to target only particle1.
function sg.ParticleSystem:Pause(withChildren) end

-- Pauses new particle emission and updates to existing particles.
function sg.ParticleSystem:Pause() end

-- Starts particle emission and playback, or resumes from a paused position.
---@param withChildren boolean @Include child ParticleSystems when true. Defaults to true; this example uses false to target only particle1.
function sg.ParticleSystem:Play(withChildren) end

-- Starts particle emission and playback, or resumes from a paused position.
function sg.ParticleSystem:Play() end

-- Stops new particle emission and lets existing particles expire.
---@param withChildren boolean @Include child ParticleSystems when true. Defaults to true; this example uses false to target only particle1.
function sg.ParticleSystem:Stop(withChildren) end

-- Stops new particle emission and lets existing particles expire.
function sg.ParticleSystem:Stop() end



-- Auto Generated VGF Lua File (PenguinFigure)

---@class sg.PenguinFigure @Create a default PenguinFigure to use this type's part slots and skeleton. Distinguish a plain model file from a Figure Scene instance. Use the menu and source described in the Create a Figure Guide , rather than constructing the object with a Lua constructor.
---@field activeMotionProfileKey string @
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.PenguinFigure = class()

-- 
---@param profileKey string @
---@return boolean @
function sg.PenguinFigure:ApplyMotionProfile(profileKey) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.PenguinFigure:CastByType(type) end

-- 
---@param partAsset sg.FigurePart @
---@return boolean @
function sg.PenguinFigure:ChangePart(partAsset) end

-- 
function sg.PenguinFigure:ClearMotionProfile() end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.PenguinFigure:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.PenguinFigure:ColliderRaycast(ray,maxDistance) end

-- 
function sg.PenguinFigure:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.PenguinFigure:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.PenguinFigure:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.PenguinFigure:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.PenguinFigure:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.PenguinFigure:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.PenguinFigure:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.PenguinFigure:GetChildren() end

-- 
---@param mountPointId string @
---@return sg.MountPoint @
function sg.PenguinFigure:GetMountPoint(mountPointId) end

-- 
---@param slotId string @
---@return sg.FigurePart @
function sg.PenguinFigure:GetPart(slotId) end

-- 
---@param profileKey string @
---@return boolean @
function sg.PenguinFigure:HasMotionProfile(profileKey) end

-- 
---@param key string @
---@return boolean @
function sg.PenguinFigure:HasRegisteredAnimation(key) end

-- 
---@param tag string @
---@return boolean @
function sg.PenguinFigure:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:InverseTransformVector(vector) end

-- 
---@param key string @
---@return boolean @
function sg.PenguinFigure:IsRegisteredAnimationPlaying(key) end

-- 
---@param targetPosition sg.Vector3 @
function sg.PenguinFigure:LookAt(targetPosition) end

-- 
---@param material sg.Material @
---@return boolean @
function sg.PenguinFigure:OverrideMaterialOnBaseParts(material) end

-- 
---@param key string @
---@return boolean @
function sg.PenguinFigure:PlayRegisteredAnimation(key) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param hold boolean @
---@return boolean @
function sg.PenguinFigure:PlayRegisteredAnimation(key,mode,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@param hold boolean @
---@return boolean @
function sg.PenguinFigure:RegisterAnimation(key,mode,clip,hold) end

-- 
---@param key string @
---@param mode sg.RegisteredAnimationMode @
---@param clip sg.AnimationClip @
---@return boolean @
function sg.PenguinFigure:RegisterAnimation(key,mode,clip) end

-- 
function sg.PenguinFigure:RestoreMaterials() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.PenguinFigure:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.PenguinFigure:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.PenguinFigure:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.PenguinFigure:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.PenguinFigure:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.PenguinFigure:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.PenguinFigure:SetTransform(position,rotation) end

-- 
---@param key string @
---@return boolean @
function sg.PenguinFigure:StopRegisteredAnimation(key) end

-- 
function sg.PenguinFigure:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PenguinFigure:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.PenguinFigure:Translate(delta) end

-- 
---@param key string @
---@return boolean @
function sg.PenguinFigure:UnregisterAnimation(key) end



-- Auto Generated VGF Lua File (PhysicMaterial)

---@class sg.PhysicMaterial @PhysicMaterial specifies the friction and bounce behavior of contact surfaces. It is separate from the Material used for rendering colors and textures. Actual results depend on the other Collider's material, the combine mode, and physics conditions.
---@field bounceCombine sg.PhysicMaterialCombine @Sets how the restitution coefficients of two contacting materials are combined.
---@field bounciness number @Reads or sets the restitution coefficient of a collision surface.
---@field dynamicFriction number @The dynamic friction coefficient for contacting surfaces already moving relative to each other.
---@field frictionCombine sg.PhysicMaterialCombine @Sets how the friction coefficients of two contacting materials are combined.
---@field staticFriction number @The static friction coefficient used while contacting surfaces are at rest.
sg.PhysicMaterial = class()



-- Auto Generated VGF Lua File (PhysicsService)

---@class sg.PhysicsService @Access the physics service of the current Game through this.serviceApi.physicsService . Raycast, Cast, Overlap, and Check queries use the PhysicsScene of the current Game context. Seeing another Scene on screen does not mean its Colliders are included in the same query.
---@field gravity sg.Vector3 @Read global physics gravity and change it on the Server.
---@field queriesHitTriggers boolean @Read and change on the Server whether physics queries include Triggers.
sg.PhysicsService = class()

-- Sweep a box volume in the specified direction to query Colliders. You can use this to check whether an object of a given size can pass through a narrow passage. The query box is separate from the BoxCollider on any target in the Scene.
---@param center sg.Vector3 @The starting center of the query box; (0, 1, 0) in the example.
---@param halfExtents sg.Vector3 @Half of the full size along each axis. (0.25, 0.25, 0.25) gives a full size of 0.5 along each axis.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param orientation sg.Quaternion @Rotation of the query box; the unrotated value sg.Quaternion.identity in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:BoxCast(center,halfExtents,direction,orientation,maxDistance) end

-- Sweep a box volume in the specified direction to query Colliders. You can use this to check whether an object of a given size can pass through a narrow passage. The query box is separate from the BoxCollider on any target in the Scene.
---@param center sg.Vector3 @The starting center of the query box; (0, 1, 0) in the example.
---@param halfExtents sg.Vector3 @Half of the full size along each axis. (0.25, 0.25, 0.25) gives a full size of 0.5 along each axis.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param orientation sg.Quaternion @Rotation of the query box; the unrotated value sg.Quaternion.identity in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:BoxCast(center,halfExtents,direction,orientation,maxDistance,layerNames) end

-- Sweep a box volume in the specified direction to query Colliders. You can use this to check whether an object of a given size can pass through a narrow passage. The query box is separate from the BoxCollider on any target in the Scene.
---@param center sg.Vector3 @The starting center of the query box; (0, 1, 0) in the example.
---@param halfExtents sg.Vector3 @Half of the full size along each axis. (0.25, 0.25, 0.25) gives a full size of 0.5 along each axis.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param orientation sg.Quaternion @Rotation of the query box; the unrotated value sg.Quaternion.identity in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:BoxCastAll(center,halfExtents,direction,orientation,maxDistance,layerNames) end

-- Sweep a box volume in the specified direction to query Colliders. You can use this to check whether an object of a given size can pass through a narrow passage. The query box is separate from the BoxCollider on any target in the Scene.
---@param center sg.Vector3 @The starting center of the query box; (0, 1, 0) in the example.
---@param halfExtents sg.Vector3 @Half of the full size along each axis. (0.25, 0.25, 0.25) gives a full size of 0.5 along each axis.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param orientation sg.Quaternion @Rotation of the query box; the unrotated value sg.Quaternion.identity in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:BoxCastAll(center,halfExtents,direction,orientation,maxDistance) end

-- Sweep a capsule defined by the centers of its two end spheres and a radius to query Colliders. You can use it to check passage for a tall character-shaped volume. This API does not automatically read a Character Collider or move a Character.
---@param point1 sg.Vector3 @Center of one end sphere of the starting capsule; (0, 0.75, 0) in the example.
---@param point2 sg.Vector3 @Center of the other end sphere of the starting capsule; (0, 1.25, 0) in the example.
---@param radius number @Radius of the two end spheres and the capsule; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:CapsuleCast(point1,point2,radius,direction,maxDistance) end

-- Sweep a capsule defined by the centers of its two end spheres and a radius to query Colliders. You can use it to check passage for a tall character-shaped volume. This API does not automatically read a Character Collider or move a Character.
---@param point1 sg.Vector3 @Center of one end sphere of the starting capsule; (0, 0.75, 0) in the example.
---@param point2 sg.Vector3 @Center of the other end sphere of the starting capsule; (0, 1.25, 0) in the example.
---@param radius number @Radius of the two end spheres and the capsule; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:CapsuleCast(point1,point2,radius,direction,maxDistance,layerNames) end

-- Sweep a capsule defined by the centers of its two end spheres and a radius to query Colliders. You can use it to check passage for a tall character-shaped volume. This API does not automatically read a Character Collider or move a Character.
---@param point1 sg.Vector3 @Center of one end sphere of the starting capsule; (0, 0.75, 0) in the example.
---@param point2 sg.Vector3 @Center of the other end sphere of the starting capsule; (0, 1.25, 0) in the example.
---@param radius number @Radius of the two end spheres and the capsule; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:CapsuleCastAll(point1,point2,radius,direction,maxDistance,layerNames) end

-- Sweep a capsule defined by the centers of its two end spheres and a radius to query Colliders. You can use it to check passage for a tall character-shaped volume. This API does not automatically read a Character Collider or move a Character.
---@param point1 sg.Vector3 @Center of one end sphere of the starting capsule; (0, 0.75, 0) in the example.
---@param point2 sg.Vector3 @Center of the other end sphere of the starting capsule; (0, 1.25, 0) in the example.
---@param radius number @Radius of the two end spheres and the capsule; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:CapsuleCastAll(point1,point2,radius,direction,maxDistance) end

-- Checks whether a Collider lies within a box with a specified rotation and size. Use it to check whether an area is occupied before placing an object. The query itself does not create or move an object.
---@param center sg.Vector3 @Center coordinate of the box to check.
---@param halfExtents sg.Vector3 @Half of the full size on each axis. The example uses 0.25 on each axis for a full size of 0.5.
---@param orientation sg.Quaternion @Rotation of the query box. Do not omit it.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckBox(center,halfExtents,orientation,layerNames) end

-- Checks whether a Collider lies within a box with a specified rotation and size. Use it to check whether an area is occupied before placing an object. The query itself does not create or move an object.
---@param center sg.Vector3 @Center coordinate of the box to check.
---@param halfExtents sg.Vector3 @Half of the full size on each axis. The example uses 0.25 on each axis for a full size of 0.5.
---@param orientation sg.Quaternion @Rotation of the query box. Do not omit it.
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckBox(center,halfExtents,orientation) end

-- Checks for overlap in a capsule defined by the centers of its two end spheres and a radius. Use it to test whether a tall character-shaped volume would fit at a position.
---@param point0 sg.Vector3 @Center coordinate of one end sphere.
---@param point1 sg.Vector3 @Center coordinate of the other end sphere.
---@param radius number @Capsule radius.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckCapsule(point0,point1,radius,layerNames) end

-- Checks for overlap in a capsule defined by the centers of its two end spheres and a radius. Use it to test whether a tall character-shaped volume would fit at a position.
---@param point0 sg.Vector3 @Center coordinate of one end sphere.
---@param point1 sg.Vector3 @Center coordinate of the other end sphere.
---@param radius number @Capsule radius.
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckCapsule(point0,point1,radius) end

-- Use this method to check whether a Collider lies within a given radius. Specify a center and radius; it takes no direction or travel distance.
---@param position sg.Vector3 @Center coordinate of the sphere to check.
---@param radius number @Sphere radius.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckSphere(position,radius,layerNames) end

-- Use this method to check whether a Collider lies within a given radius. Specify a center and radius; it takes no direction or travel distance.
---@param position sg.Vector3 @Center coordinate of the sphere to check.
---@param radius number @Sphere radius.
---@return boolean @true if the physics query finds any overlapping Collider; otherwise false.
function sg.PhysicsService:CheckSphere(position,radius) end

-- Pass one Collider and a reference position to find the closest point. The service uses the current position and rotation of the object that owns the Collider reference. There are no separate assumed position or rotation arguments.
---@param collider sg.Collider @Valid, supported Collider reference. Do not use it after its object is destroyed.
---@param toPoint sg.Vector3 @Reference coordinate for the closest point.
---@return sg.Vector3 @It does not separately return a success boolean or distance. You can read x, y, and z from the resulting coordinate.
function sg.PhysicsService:ClosestPoint(collider,toPoint) end

-- Pass two valid Colliders and a position and rotation for each to check whether they overlap in those poses. If they do, the method also returns the direction and distance needed to separate the first Collider.
---@param colliderA sg.Collider @First valid Collider reference.
---@param positionA sg.Vector3 @Position of the first Collider for this calculation.
---@param rotationA sg.Quaternion @Rotation of the first Collider for this calculation.
---@param colliderB sg.Collider @Second valid Collider reference.
---@param positionB sg.Vector3 @Position of the second Collider for this calculation.
---@param rotationB sg.Quaternion @Rotation of the second Collider for this calculation.
---@return boolean, sg.Vector3, number @
function sg.PhysicsService:ComputePenetration(colliderA,positionA,rotationA,colliderB,positionB,rotationB) end

-- Sets or clears collision ignoring between two Characters.
---@param characterA sg.Character @First Character.
---@param characterB sg.Character @Second Character.
---@param ignore boolean @Defaults to true when omitted. False clears collision ignoring.
function sg.PhysicsService:IgnoreCharacterCollision(characterA,characterB,ignore) end

-- Sets or clears collision ignoring between two Characters.
---@param characterA sg.Character @First Character.
---@param characterB sg.Character @Second Character.
function sg.PhysicsService:IgnoreCharacterCollision(characterA,characterB) end

-- Set two Colliders to ignore physics collisions with each other, or allow collisions again. Use it for a specific pair, such as preventing a projectile from colliding with the object that launched it. A Client call logs a warning and makes no change.
---@param colliderA sg.Collider @First valid Collider reference.
---@param colliderB sg.Collider @Second valid Collider reference.
---@param ignore boolean @Defaults to true if omitted. Pass false to clear the ignore setting for the pair.
function sg.PhysicsService:IgnoreCollision(colliderA,colliderB,ignore) end

-- Set two Colliders to ignore physics collisions with each other, or allow collisions again. Use it for a specific pair, such as preventing a projectile from colliding with the object that launched it. A Client call logs a warning and makes no change.
---@param colliderA sg.Collider @First valid Collider reference.
---@param colliderB sg.Collider @Second valid Collider reference.
function sg.PhysicsService:IgnoreCollision(colliderA,colliderB) end

-- Checks for a Collider on the line segment between two coordinates. It calculates the direction from the start to the end and the distance between them, then queries the current Game's physics space. This is not an infinite Raycast that continues beyond the end point. Use it to check for an obstacle between two positions.
---@param startPoint sg.Vector3 @Start coordinate of the segment.
---@param endPoint sg.Vector3 @End coordinate of the segment, not a direction vector or distance.
---@param layerNames table @Array of layer names to include. If omitted, excludes Ignore Raycast.
---@return boolean @true if the query hits between the start and end points.
function sg.PhysicsService:Linecast(startPoint,endPoint,layerNames) end

-- Checks for a Collider on the line segment between two coordinates. It calculates the direction from the start to the end and the distance between them, then queries the current Game's physics space. This is not an infinite Raycast that continues beyond the end point. Use it to check for an obstacle between two positions.
---@param startPoint sg.Vector3 @Start coordinate of the segment.
---@param endPoint sg.Vector3 @End coordinate of the segment, not a direction vector or distance.
---@return boolean @true if the query hits between the start and end points.
function sg.PhysicsService:Linecast(startPoint,endPoint) end

-- Looks up names in the current layer settings and combines their layer bits. The result is an integer mask that can include several layers, not a layer number. Reuse it with Raycast , RaycastWithHit , and RaycastAll , which accept integer masks.
---@param layerNames table @Required array of names. Pass a contiguous Lua array starting at index 1.
---@return integer @Combined bits of the found layers; 0 if no name was included.
function sg.PhysicsService:MakeLayerMask(layerNames) end

-- Checks which Colliders lie within a box with a specified rotation and size. Use it to check whether an area is occupied before placing an object. The query itself does not create or move an object.
---@param center sg.Vector3 @Center coordinate of the box to check.
---@param halfExtents sg.Vector3 @Half of the full size on each axis. The example uses 0.25 on each axis for a full size of 0.5.
---@param orientation sg.Quaternion @Rotation of the query box. Do not omit it.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return sg.Collider[] @
function sg.PhysicsService:OverlapBox(center,halfExtents,orientation,layerNames) end

-- Checks which Colliders lie within a box with a specified rotation and size. Use it to check whether an area is occupied before placing an object. The query itself does not create or move an object.
---@param center sg.Vector3 @Center coordinate of the box to check.
---@param halfExtents sg.Vector3 @Half of the full size on each axis. The example uses 0.25 on each axis for a full size of 0.5.
---@param orientation sg.Quaternion @Rotation of the query box. Do not omit it.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapBox(center,halfExtents,orientation) end

-- Checks for overlap in a capsule defined by the centers of its two end spheres and a radius. Use it to test whether a tall character-shaped volume would fit at a position.
---@param point0 sg.Vector3 @Center coordinate of one end sphere.
---@param point1 sg.Vector3 @Center coordinate of the other end sphere.
---@param radius number @Capsule radius.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return sg.Collider[] @
function sg.PhysicsService:OverlapCapsule(point0,point1,radius,layerNames) end

-- Checks for overlap in a capsule defined by the centers of its two end spheres and a radius. Use it to test whether a tall character-shaped volume would fit at a position.
---@param point0 sg.Vector3 @Center coordinate of one end sphere.
---@param point1 sg.Vector3 @Center coordinate of the other end sphere.
---@param radius number @Capsule radius.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapCapsule(point0,point1,radius) end

-- Use this method to check which Colliders lie within a given radius. Specify a center and radius; it takes no direction or travel distance.
---@param position sg.Vector3 @Center coordinate of the sphere to check.
---@param radius number @Sphere radius.
---@param layerNames table @Array of currently configured layer names, such as {"Default"} .
---@return sg.Collider[] @
function sg.PhysicsService:OverlapSphere(position,radius,layerNames) end

-- Use this method to check which Colliders lie within a given radius. Specify a center and radius; it takes no direction or travel distance.
---@param position sg.Vector3 @Center coordinate of the sphere to check.
---@param radius number @Sphere radius.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapSphere(position,radius) end

-- Returns a boolean indicating whether a Collider lies in the Ray's direction. It does not return a hit position or distance. The second argument selects layers; it is not a maximum distance. Use RaycastWithHit if you need a distance limit or hit information.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param layerMask integer @Numeric bit mask. Uses the default mask -5 if omitted.
---@return boolean @Returns true on a hit and false otherwise. There is no second return value containing hit information.
function sg.PhysicsService:Raycast(ray,layerMask) end

-- Returns a boolean indicating whether a Collider lies in the Ray's direction. It does not return a hit position or distance. The second argument selects layers; it is not a maximum distance. Use RaycastWithHit if you need a distance limit or hit information.
---@param ray sg.Ray @Ray with a world start point and direction.
---@return boolean @Returns true on a hit and false otherwise. There is no second return value containing hit information.
function sg.PhysicsService:Raycast(ray) end

-- Returns a boolean indicating whether a Collider lies in the Ray's direction. It does not return a hit position or distance. The second argument selects layers; it is not a maximum distance. Use RaycastWithHit if you need a distance limit or hit information.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param layerNames table @Required for the name-array overload: a 1-based array of exact layer names. Pass it instead of layerMask; an empty array produces mask 0.
---@return boolean @Returns true on a hit and false otherwise. There is no second return value containing hit information.
function sg.PhysicsService:Raycast(ray,layerNames) end

-- Checks a Ray up to a maximum distance and returns multiple RaycastHit results. The result is a 1-based Lua array. Do not assume it is sorted by distance. To find the nearest target, compare the distance of each result yourself.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check.
---@param layerMask integer @Numeric bit mask. Uses the default mask -5 if omitted.
---@return sg.RaycastHit[] @Returns a 1-based array of RaycastHit values. A miss returns an empty array; this form does not return a boolean and array as two values. The point, normal, distance, collider, transform, and rigidbody fields on each element have the same meanings as in RaycastWithHit.
function sg.PhysicsService:RaycastAll(ray,maxDistance,layerMask) end

-- Checks a Ray up to a maximum distance and returns multiple RaycastHit results. The result is a 1-based Lua array. Do not assume it is sorted by distance. To find the nearest target, compare the distance of each result yourself.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check.
---@return sg.RaycastHit[] @Returns a 1-based array of RaycastHit values. A miss returns an empty array; this form does not return a boolean and array as two values. The point, normal, distance, collider, transform, and rigidbody fields on each element have the same meanings as in RaycastWithHit.
function sg.PhysicsService:RaycastAll(ray,maxDistance) end

-- Checks a Ray up to a maximum distance and returns multiple RaycastHit results. The result is a 1-based Lua array. Do not assume it is sorted by distance. To find the nearest target, compare the distance of each result yourself.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check.
---@param layerNames table @Required for the name-array overload: a 1-based array of exact layer names. Pass it instead of layerMask; an empty array produces mask 0.
---@return sg.RaycastHit[] @Returns a 1-based array of RaycastHit values. A miss returns an empty array; this form does not return a boolean and array as two values. The point, normal, distance, collider, transform, and rigidbody fields on each element have the same meanings as in RaycastWithHit.
function sg.PhysicsService:RaycastAll(ray,maxDistance,layerNames) end

-- Checks a Ray up to a maximum distance and returns both whether it hit and RaycastHit information. In Lua, receive the success boolean first and the hit second. A result hit value is created even on failure, so checking only whether hit is nil does not determine whether a hit occurred.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check. The example compares positive values 3 and 6.
---@return boolean, sg.RaycastHit @The first value is a hit boolean. Use the following fields of the second value only when it is true.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance) end

-- Checks a Ray up to a maximum distance and returns both whether it hit and RaycastHit information. In Lua, receive the success boolean first and the hit second. A result hit value is created even on failure, so checking only whether hit is nil does not determine whether a hit occurred.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check. The example compares positive values 3 and 6.
---@param layerMask integer @Numeric bit mask.
---@return boolean, sg.RaycastHit @The first value is a hit boolean. Use the following fields of the second value only when it is true.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance,layerMask) end

-- Checks a Ray up to a maximum distance and returns both whether it hit and RaycastHit information. In Lua, receive the success boolean first and the hit second. A result hit value is created even on failure, so checking only whether hit is nil does not determine whether a hit occurred.
---@param ray sg.Ray @Ray with a world start point and direction.
---@param maxDistance number @Maximum distance to check. The example compares positive values 3 and 6.
---@param layerNames table @Array of exact layer names.
---@return boolean, sg.RaycastHit @The first value is a hit boolean. Use the following fields of the second value only when it is true.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance,layerNames) end

-- Sweep a sphere with a radius to query Colliders. Use it to check a wider path than a thin Raycast. The sphere is defined by the arguments, so you do not need to create a SphereCollider in the Scene.
---@param origin sg.Vector3 @Center of the sphere at the start of the query; (0, 1, 0) in the example.
---@param radius number @Sphere radius; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:SphereCast(origin,radius,direction,maxDistance) end

-- Sweep a sphere with a radius to query Colliders. Use it to check a wider path than a thin Raycast. The sphere is defined by the arguments, so you do not need to create a SphereCollider in the Scene.
---@param origin sg.Vector3 @Center of the sphere at the start of the query; (0, 1, 0) in the example.
---@param radius number @Sphere radius; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return boolean, sg.RaycastHit @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:SphereCast(origin,radius,direction,maxDistance,layerNames) end

-- Sweep a sphere with a radius to query Colliders. Use it to check a wider path than a thin Raycast. The sphere is defined by the arguments, so you do not need to create a SphereCollider in the Scene.
---@param origin sg.Vector3 @Center of the sphere at the start of the query; (0, 1, 0) in the example.
---@param radius number @Sphere radius; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@param layerNames table @Optional Lua array of names of the currently applied layers. Omit it to use the default query mask.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:SphereCastAll(origin,radius,direction,maxDistance,layerNames) end

-- Sweep a sphere with a radius to query Colliders. Use it to check a wider path than a thin Raycast. The sphere is defined by the arguments, so you do not need to create a SphereCollider in the Scene.
---@param origin sg.Vector3 @Center of the sphere at the start of the query; (0, 1, 0) in the example.
---@param radius number @Sphere radius; 0.25 in the example.
---@param direction sg.Vector3 @Direction in which to move the shape; unit direction (0, 0, 1) in the example.
---@param maxDistance number @Maximum movement distance. This argument is required.
---@return sg.RaycastHit[] @Hit information includes distance , point , normal , and Collider, Transform, and Rigidbody reference fields. The example below uses only distance and position. Running the query does not move objects in the Scene.
function sg.PhysicsService:SphereCastAll(origin,radius,direction,maxDistance) end



-- Auto Generated VGF Lua File (Piece)

---@class sg.Piece @Piece is an individual part of an Assembly. It handles its own spatial placement, ownership, and directly attached Collider. Creating only a basic Piece does not automatically create a Renderer, Mesh, or Collider. Assign an actual Piece Scene instance to a WorldEntity reference in the Inspector and verify it with CastByType before use.
---@field activeSelf boolean @
---@field assembly sg.Assembly @Reads the Assembly that currently owns the Piece.
---@field childCount integer @
---@field colliderBounds sg.Bounds @Reads the world bounding box around the directly attached Collider.
---@field colliderCenter sg.Vector3 @Reads or sets the local center of a Box, Sphere, or Capsule Collider on the Server.
---@field colliderDirection integer @Reads or sets the lengthwise axis of a Capsule Collider on the Server.
---@field colliderEnabled boolean @Reads or sets the enabled state of the directly attached Collider on the Server.
---@field colliderHeight number @Reads or sets the full local height of a Capsule Collider on the Server.
---@field colliderIsTrigger boolean @Reads or sets whether the directly attached Collider is a Trigger on the Server.
---@field colliderRadius number @Reads or sets the local radius of a Sphere or Capsule Collider on the Server.
---@field colliderSize sg.Vector3 @Reads or sets the local size of a Box Collider on the Server.
---@field colliderType string @Reads the directly attached Collider type as a string.
---@field eulerAngles sg.Vector3 @Reads or sets the object's world rotation as Euler angles.
---@field forward sg.Vector3 @Reads or sets the object's forward axis as a world direction.
---@field hasCollider boolean @Checks whether one usable directly attached Collider exists.
---@field isMainPiece boolean @Checks whether the Piece is currently the main piece of its Assembly.
---@field layer string @
---@field localEulerAngles sg.Vector3 @Reads or sets local rotation relative to the parent as Euler angles.
---@field localPosition sg.Vector3 @Reads or sets the object's local position relative to its parent.
---@field localRotation sg.Quaternion @Reads or sets local rotation relative to the parent as a Quaternion.
---@field localScale sg.Vector3 @Reads or sets the object's local scale.
---@field lossyScale sg.Vector3 @Reads the object's world scale with the parent's influence included.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @Reads or sets the object's world position at its origin.
---@field right sg.Vector3 @Reads or sets the object's right axis as a world direction.
---@field rotation sg.Quaternion @Reads or sets the object's world rotation as a Quaternion.
---@field scale sg.Vector3 @Reads or sets the Piece's local scale relative to its parent.
---@field tags string[] @
---@field up sg.Vector3 @Reads or sets the object's up axis as a world direction.
sg.Piece = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Piece:CastByType(type) end

-- Finds the nearest point on the Piece's directly attached Collider to a world point. Both input and result are in world coordinates. If the input is inside the Collider, an interior point may be returned; if the Collider is disabled, the input point is returned. The returned bool indicates whether the query ran against a supported Collider, not whether two objects collided or whether the input was outside.
---@param point sg.Vector3 @World position for which to find the nearest point.
---@return boolean, sg.Vector3 @The first return value indicates whether the query ran against a supported Collider. If true, use the second world point. If no supported Collider is available, it returns false and (0,0,0). A result of (0,0,0) may still be a valid point, so do not determine failure from the coordinates alone.
function sg.Piece:ClosestColliderPoint(point) end

-- Casts a Ray against one Collider directly attached to the Piece. This is not a world Raycast that searches other Scene Colliders. It returns whether this Collider was hit, followed by the contact point, normal, and distance.
---@param ray sg.Ray @Ray with a world origin and direction.
---@param maxDistance number @Maximum distance to check. The example uses positive value 5.
---@return boolean, sg.Vector3, sg.Vector3, number @The first return value indicates a hit. If true, use the subsequent world contact point (Vector3), surface normal (Vector3), and distance (number). If false, the remaining values default to (0,0,0), (0,0,0), and 0. Check the bool first so you do not use a default coordinate as a valid contact point. This function does not return a single RaycastHit object.
function sg.Piece:ColliderRaycast(ray,maxDistance) end

-- 
function sg.Piece:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Piece:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Piece:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Piece:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Piece:FindAll(name,type) end

-- This is a reference to the current owning Assembly, not the direct Hierarchy parent. A nested Piece can belong to the same Assembly even when its direct parent is another Piece. It may be nil when unowned or explicitly detached. After detachment, do not infer Assembly ownership from the parent Transform alone.
---@return sg.Assembly @An Assembly reference or nil.
function sg.Piece:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Piece:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Piece:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.Piece:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:InverseTransformVector(vector) end

-- Rotates the object so its forward direction faces the specified world position.
---@param targetPosition sg.Vector3 @World position to face. Use a point that does not coincide with the object itself.
function sg.Piece:LookAt(targetPosition) end

-- Adds an Euler rotation around local axes to the current rotation.
---@param eulerAngles sg.Vector3 @Euler rotation to add around local axes, in degrees.
function sg.Piece:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Piece:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Piece:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Piece:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Piece:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Piece:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets world position and Quaternion rotation together.
---@param position sg.Vector3 @World position to set.
---@param rotation sg.Quaternion @World rotation to set.
function sg.Piece:SetTransform(position,rotation) end

-- 
function sg.Piece:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Piece:TransformVector(vector) end

-- Moves the object by a world-space displacement.
---@param delta sg.Vector3 @World-space displacement.
function sg.Piece:Translate(delta) end



-- Auto Generated VGF Lua File (PlatformService)

---@class sg.PlatformService @PlatformService provides OS and device form factor classification for the current runtime. os and formFactor are prepared when the Service starts; the three device booleans compare formFactor. isEditor separately reads whether this is a Creator Editor run.
---@field formFactor sg.PlatformFormFactor @Reads the current runtime's device form factor classification.
---@field isConsole boolean @Checks whether the current formFactor is Console.
---@field isDesktop boolean @Checks whether the current formFactor is Desktop.
---@field isEditor boolean @Checks whether the current process runs in Creator Editor.
---@field isMobile boolean @Checks whether the current formFactor is Mobile.
---@field os sg.PlatformOs @Reads the OS classification of the current running process.
sg.PlatformService = class()



-- Auto Generated VGF Lua File (Player)

---@class sg.Player @On the Client, use PlayerService.localPlayer ; use PlayerService.GetPlayers for the current participant list. localPlayer may be nil before Client initialization, so the example below waits in OnUpdate for an actual reference. Do not create a Player through a creation menu or sg.Player.New() .
---@field character sg.Character @Gets the world Character reference currently connected to the Player.
---@field customProperties sg.CustomProperties @Gets the custom properties container reference connected to the Player.
---@field id integer @Reads the Player connection ID used to find the current Room connection.
---@field inventory sg.Inventory @Gets the Inventory reference that manages the Player's Item holdings.
---@field isLocalPlayer boolean @Checks whether this Player corresponds to the current Client.
---@field lastPlayerSpawnPoint sg.PlayerSpawnPoint @Reads the Spawn Point retained by the Player from its last spawn or respawn data.
---@field name string @
---@field nickname string @Reads the Player's current display name.
---@field OnCharacterCreated sg.Events.SubscriptionEvent @Receives notice when a Character is created for this Player.
---@field OnCharacterDestroying sg.Events.SubscriptionEvent @Receives notice just before this Player's Character is destroyed.
---@field savePlayerSpawnPoint sg.PlayerSpawnPoint @Reads the saved Spawn Point reference retained by the Player or assigns it on the server.
---@field startPlayerSpawnPoint sg.PlayerSpawnPoint @Reads the starting Spawn Point reference retained by the Player.
---@field userId integer @Reads the user identifier corresponding to the current Player connection.
sg.Player = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Player:CastByType(type) end

-- Respawns a Player's Character at a specified point on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
function sg.Player:RespawnCharacter(spawnPoint) end

-- Respawns a Player's Character at a specified point on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
---@param characterIndex integer @Required for the overload using it. A zero-based index in the Character Definition list. If the list is empty or the selected entry has no Character source, no respawn occurs. Negative and out-of-range indices also return after a creator warning log.
function sg.Player:RespawnCharacter(spawnPoint,characterIndex) end

-- Respawns a Player's Character at a specified point on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
---@param characterAsset sg.Character @Required for the overload using it. A registered Character prefab source. Do not confuse a spawned Scene Character with the source resource.
function sg.Player:RespawnCharacter(spawnPoint,characterAsset) end

-- Spawns a Character for a Player without one on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
function sg.Player:SpawnCharacter(spawnPoint) end

-- Spawns a Character for a Player without one on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
---@param characterIndex integer @Required for the overload using it. A zero-based index in the Character Definition list. If the list is empty or the selected entry has no Character source, no Character is spawned. Negative and out-of-range indices also return after a creator warning log.
function sg.Player:SpawnCharacter(spawnPoint,characterIndex) end

-- Spawns a Character for a Player without one on the server.
---@param spawnPoint sg.PlayerSpawnPoint @A point from which to obtain spawn position and direction. Explicit nil uses the origin and default rotation. A call omitting this argument entirely is unsupported.
---@param characterAsset sg.Character @Required for the overload using it. A registered Character prefab source. Do not confuse a spawned Scene Character with the source resource.
function sg.Player:SpawnCharacter(spawnPoint,characterAsset) end



-- Auto Generated VGF Lua File (PlayerCameraController)

---@class sg.PlayerCameraController @PlayerCameraController calculates third-person, first-person, and Top View compositions around a tracking target. GameCamera produces the actual screen output. First prepare the Scene Controller and initial settings using the creation guide .
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field IsLive boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field priority integer @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.PlayerCameraController = class()

-- Adds an object and its descendants to the exclusions for hiding my model.
---@param target sg.WorldObject @The object to exclude from hiding. nil leaves the list unchanged.
function sg.PlayerCameraController:AddModelHideExclusion(target) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:ApplyCameraTarget(target) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.PlayerCameraController:CastByType(type) end

-- Clears all exclusions for hiding my model.
function sg.PlayerCameraController:ClearModelHideExclusions() end

-- 
function sg.PlayerCameraController:Destroy() end

-- Requests a transition that moves the zoom target to a first-person distance.
function sg.PlayerCameraController:EnterFirstPerson() end

-- Requests a transition to a view looking down from above.
function sg.PlayerCameraController:EnterTopView() end

-- Requests a transition back to a third-person composition.
function sg.PlayerCameraController:ExitFirstPerson() end

-- Requests a transition from Top View back to third person.
function sg.PlayerCameraController:ExitTopView() end

-- 
---@param query string @
---@return sg.Entity @
function sg.PlayerCameraController:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.PlayerCameraController:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.PlayerCameraController:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.PlayerCameraController:FindAll(name,type) end

-- Reads the left/right position setting for shoulder view.
---@return number @One number.
function sg.PlayerCameraController:GetCameraSide() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.PlayerCameraController:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.PlayerCameraController:GetChildren() end

-- Reads the current camera distance setting during interpolation.
---@return number @One number.
function sg.PlayerCameraController:GetDistance() end

-- Gets the pitch limit range reflecting the current distance and ground clearance.
---@return sg.MinMax @One MinMax value object.
function sg.PlayerCameraController:GetEffectivePitchRange() end

-- Reads the FOV setting for the player view.
---@return number @One number.
function sg.PlayerCameraController:GetFov() end

-- Reads the eye-height offset used when the head bone cannot be used.
---@return sg.Vector3 @One Vector3 .
function sg.PlayerCameraController:GetHeadOffset() end

-- Reads the stored mouse look input mode.
---@return sg.PlayerCameraController.LookInputMode @One LookInputMode .
function sg.PlayerCameraController:GetLookInputMode() end

-- Reads the currently stored Pitch angle.
---@return number @One number.
function sg.PlayerCameraController:GetPitch() end

-- Reads the shoulder offset setting relative to the tracking target.
---@return sg.Vector3 @One Vector3 .
function sg.PlayerCameraController:GetShoulderOffset() end

-- Reads the target distance toward which zoom interpolates.
---@return number @One number.
function sg.PlayerCameraController:GetTargetDistance() end

-- Reads the stored third-person Character rotation mode.
---@return sg.PlayerCameraController.ThirdPersonControl @One ThirdPersonControl object.
function sg.PlayerCameraController:GetThirdPersonControl() end

-- Reads the current distance setting used in Top View.
---@return number @One number.
function sg.PlayerCameraController:GetTopViewDistance() end

-- Reads the currently determined camera view as an enum object.
---@return sg.PlayerCameraController.ViewMode @One current ViewMode object.
function sg.PlayerCameraController:GetViewMode() end

-- Reads the current world Yaw angle stored by the Controller.
---@return number @One number.
function sg.PlayerCameraController:GetYaw() end

-- 
---@param tag string @
---@return boolean @
function sg.PlayerCameraController:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:InverseTransformVector(vector) end

-- Reads whether the currently determined view is first person.
---@return boolean @One boolean.
function sg.PlayerCameraController:IsFirstPerson() end

-- Reads whether the currently determined view is Top View.
---@return boolean @One boolean.
function sg.PlayerCameraController:IsTopViewMode() end

-- 
---@param targetPosition sg.Vector3 @
function sg.PlayerCameraController:LookAt(targetPosition) end

-- Removes one object from the exclusions for hiding my model.
---@param target sg.WorldObject @The object to remove from the list. nil or an unregistered object leaves it unchanged.
function sg.PlayerCameraController:RemoveModelHideExclusion(target) end

-- Resets the pan offset and accumulated Top View framing state.
function sg.PlayerCameraController:ResetTopViewPan() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.PlayerCameraController:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.PlayerCameraController:SetActive(active) end

-- Sets the horizontal and vertical multipliers for mouse look input separately.
---@param xSpeed number @Horizontal rotation input multiplier. Negative values are clamped to 0.
---@param ySpeed number @Vertical rotation input multiplier. Negative values are clamped to 0.
function sg.PlayerCameraController:SetCameraRotationSpeed(xSpeed,ySpeed) end

-- Changes the left/right position setting of the shoulder camera.
---@param side number @A left/right setting from 0 to 1; out-of-range values clamp to the boundary.
function sg.PlayerCameraController:SetCameraSide(side) end

-- Sets a new zoom target within the distance range.
---@param distance number @The new target distance, clamped to the current distance range.
function sg.PlayerCameraController:SetDistance(distance) end

-- Immediately aligns current and target zoom distances to the same value.
---@param distance number @The distance applied to current and target after clamping to range.
function sg.PlayerCameraController:SetDistanceImmediate(distance) end

-- Sets the minimum and maximum zoom distances and adjusts the existing target to the new range.
---@param min number @The new lower distance bound; values below 0 become 0.
---@param max number @The new upper bound; values below the adjusted min are raised to min.
function sg.PlayerCameraController:SetDistanceRange(min,max) end

-- Sets the first-person Pitch range and clamps the current Pitch again.
---@param minDegrees number @First-person lower bound in degrees, clamped to -90 through 90.
---@param maxDegrees number @Upper bound raised to at least the clamped lower bound, then clamped to -90 through 90.
function sg.PlayerCameraController:SetFirstPersonPitchRange(minDegrees,maxDegrees) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:SetFollowTarget(target) end

-- Sets the player-view FOV and applies it to the virtual camera lens.
---@param fieldOfView number @The player-view FOV in degrees.
function sg.PlayerCameraController:SetFov(fieldOfView) end

-- Sets the name used in the head-bone search and clears the search cache.
---@param boneName string @Name to use when finding the head Transform by name.
function sg.PlayerCameraController:SetHeadBoneName(boneName) end

-- Sets the eye-height offset used when no head bone is found.
---@param offset sg.Vector3 @The local offset relative to the tracking target when no head bone is available.
function sg.PlayerCameraController:SetHeadOffset(offset) end

-- Sets whether to hide my Character model in first person.
---@param hide boolean @true hides my model in first person when the conditions are met; false restores the visibility state saved by this Controller.
function sg.PlayerCameraController:SetHideMyModelInFirstPerson(hide) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:SetLookAtTarget(target) end

-- Sets the mouse look input mode and resets input in progress.
---@param mode sg.PlayerCameraController.LookInputMode @Drag or Always.
function sg.PlayerCameraController:SetLookInputMode(mode) end

-- Switches to tracking the local Player's Character and connects the current Character's camera tracking point.
function sg.PlayerCameraController:SetMyCharacterAsTarget() end

-- 
---@param gameEntity sg.GameEntity @
function sg.PlayerCameraController:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.PlayerCameraController:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.PlayerCameraController:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.PlayerCameraController:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets the Pitch angle within the range effective for the current view.
---@param pitchDegrees number @The Pitch angle in degrees, clamped to the currently effective range.
function sg.PlayerCameraController:SetPitch(pitchDegrees) end

-- Sets the third-person Pitch range and reclamps the current Pitch.
---@param minDegrees number @The third-person Pitch lower bound in degrees.
---@param maxDegrees number @The third-person upper bound in degrees; values below minDegrees are raised to minDegrees.
function sg.PlayerCameraController:SetPitchRange(minDegrees,maxDegrees) end

-- Sets the shoulder position offset in the tracking target's local space.
---@param offset sg.Vector3 @The shoulder offset relative to the tracking target.
function sg.PlayerCameraController:SetShoulderOffset(offset) end

-- Chooses whether to apply the shoulder view's left-right position setting.
---@param enable boolean @true uses the shoulder side setting; false uses the center.
function sg.PlayerCameraController:SetShoulderView(enable) end

-- Connects a specified WorldEntity as the manual camera tracking target and disables local Player tracking mode.
---@param target sg.WorldEntity @The new manual tracking target. Connect a valid Scene instance. nil does not clear the existing target.
function sg.PlayerCameraController:SetTarget(target) end

-- Sets the reference direction for Character facing in third person.
---@param control sg.PlayerCameraController.ThirdPersonControl @A named value or a value of the same type obtained from GetThirdPersonControl.
function sg.PlayerCameraController:SetThirdPersonControl(control) end

-- Sets the Top View downward angle and horizontal direction.
---@param pitchDegrees number @Downward Pitch, clamped to 5–90 degrees.
---@param yawDegrees number @Top View Yaw in degrees; this setter does not wrap it into another range.
function sg.PlayerCameraController:SetTopViewAngles(pitchDegrees,yawDegrees) end

-- Sets and enables the XZ limit area for the Top View framing focus point.
---@param center sg.Vector3 @The world center of the limiting rectangle.
---@param size sg.Vector3 @Its X and Z size; Y is not used for the limit.
function sg.PlayerCameraController:SetTopViewBounds(center,size) end

-- Sets the central area where framing begins to move with the target.
---@param width number @The horizontal central-area fraction, clamped to 0–1.
---@param height number @The vertical central-area fraction, clamped to 0–1.
function sg.PlayerCameraController:SetTopViewDeadZone(width,height) end

-- Changes the current Top View distance within its range.
---@param distance number @The value clamped to the current Top View distance range.
function sg.PlayerCameraController:SetTopViewDistance(distance) end

-- Sets the Top View distance range and reclamps the current Top View distance.
---@param min number @The lower bound, raised to at least 0.1.
---@param max number @The upper bound, raised to at least the adjusted min.
function sg.PlayerCameraController:SetTopViewDistanceRange(min,max) end

-- Enables or disables Top View pan input.
---@param enable boolean @True allows pan input; false disables it and resets framing.
function sg.PlayerCameraController:SetTopViewPanEnabled(enable) end

-- Sets the transition time for the weight blending the Top View screen.
---@param seconds number @The Top View weight transition time; negative values become 0.
function sg.PlayerCameraController:SetTopViewTransitionTime(seconds) end

-- Enables or disables the stored Top View framing-area limit.
---@param use boolean @True uses the stored area limit; false removes only this limit.
function sg.PlayerCameraController:SetTopViewUseBounds(use) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.PlayerCameraController:SetTransform(position,rotation) end

-- Requests a transition by changing the distance and Top View targets needed for the selected view.
---@param mode sg.PlayerCameraController.ViewMode @Pass a named value or a same-type object returned by GetViewMode. An integer, string, nil, or another enum is not a substitute.
function sg.PlayerCameraController:SetViewMode(mode) end

-- Changes the view's distance, weight, and current judgment without waiting for interpolation.
---@param mode sg.PlayerCameraController.ViewMode @Pass a named value or a same-type object returned by GetViewMode. An integer, string, nil, or another enum is not a substitute.
function sg.PlayerCameraController:SetViewModeImmediate(mode) end

-- Aligns the current Yaw relative to the tracking target's direction.
---@param yawDegrees number @The Yaw offset in degrees relative to the tracking target's forward direction.
function sg.PlayerCameraController:SetYawOffset(yawDegrees) end

-- Sets the speed at which wheel and pinch input change distance.
---@param speed number @Multiplier for wheel and pinch zoom. Negative values are clamped to 0.
function sg.PlayerCameraController:SetZoomSpeed(speed) end

-- Applies a decaying positional shake to the Client camera.
---@param amplitude number @Magnitude of the camera-local x and y positional shake.
---@param frequency number @Multiplier for advancing noise over time.
---@param duration number @Positive shake duration in seconds.
function sg.PlayerCameraController:Shake(amplitude,frequency,duration) end

-- 
function sg.PlayerCameraController:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerCameraController:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.PlayerCameraController:Translate(delta) end



-- Auto Generated VGF Lua File (PlayerService)

---@class sg.PlayerService @Service for querying Players in the current Room and subscribing to join, ready, and leave signals. The current Room provides it; inside a Lua execution function, obtain it through this.serviceApi.playerService . Creating or cloning PlayerService in a Scene does not increase the Player count.
---@field localPlayer sg.Player @Reads the Player reference assigned to this Client.
---@field OnPlayerJoin sg.Events.PlayerEvent @Receives a joining Player.
---@field OnPlayerLeave sg.Events.PlayerEvent @Receives a leaving Player.
---@field OnPlayerReady sg.Events.PlayerEvent @Receives a Player who has become ready.
sg.PlayerService = class()

-- Finds a Player held by the current Service by connection ID. Pass the Player's id , which differs from the account identifier userId , nickname, or index in the GetPlayers array.
---@param playerId integer @Player connection ID obtained in the current run; corresponds to Player.id
---@return sg.Player @Returns the matching Player reference in the current list, or nil if none exists. Do not use a nickname or an ID retained from another connection as a substitute for a current Player reference.
function sg.PlayerService:GetPlayer(playerId) end

-- Returns the number of Players currently held by the Service. Use GetPlayers when you need individual Player references; use this method when only the registered count is needed.
---@return integer @Returns the registered count at call time as an int. It may be 0 if there are no Players yet. It does not represent maximum capacity, reserved slots, or future connections.
function sg.PlayerService:GetPlayerCount() end

-- Returns the Player list held by the current Service as a new Lua array. Use it to process each Player in the list. If only the count is needed, use GetPlayerCount .
---@return sg.Player[] @Returns a 1-based Lua array. It is empty when there are no Players. Array index 1 is not a Player connection ID. Read each Player's ID from the returned object's id .
function sg.PlayerService:GetPlayers() end



-- Auto Generated VGF Lua File (PlayerSpawnPoint)

---@class sg.PlayerSpawnPoint @This world object provides the position and direction where a Character will be created. Pass its reference to Player.SpawnCharacter or Player.RespawnCharacter . The spawn position can include a horizontal offset within the point's radius; a radius of 0 uses the point's position.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.PlayerSpawnPoint = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.PlayerSpawnPoint:CastByType(type) end

-- 
function sg.PlayerSpawnPoint:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.PlayerSpawnPoint:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.PlayerSpawnPoint:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.PlayerSpawnPoint:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.PlayerSpawnPoint:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.PlayerSpawnPoint:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.PlayerSpawnPoint:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.PlayerSpawnPoint:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.PlayerSpawnPoint:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.PlayerSpawnPoint:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.PlayerSpawnPoint:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.PlayerSpawnPoint:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.PlayerSpawnPoint:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.PlayerSpawnPoint:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.PlayerSpawnPoint:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.PlayerSpawnPoint:SetTransform(position,rotation) end

-- 
function sg.PlayerSpawnPoint:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.PlayerSpawnPoint:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.PlayerSpawnPoint:Translate(delta) end



-- Auto Generated VGF Lua File (RectTransform)

---@class sg.RectTransform @Use this component to place a UI rectangle within its parent. Anchors determine which part of the parent is the reference; the pivot determines which point on this rectangle is used. The actual rectangle size depends jointly on the parent, anchor spacing, and sizeDelta.
---@field anchoredPosition sg.Vector2 @Sets the two-dimensional position of the UI rectangle's pivot relative to the anchor reference point.
---@field anchoredPosition3D sg.Vector3 @Reads and sets the pivot's three-dimensional anchor-relative position.
---@field anchorMax sg.Vector2 @Sets the normalized position of the upper-right anchor in the parent rectangle.
---@field anchorMin sg.Vector2 @Sets the normalized position of the lower-left anchor in the parent rectangle.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field gameEntity sg.GameEntity @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @Reads and sets the anchor-relative three-dimensional position under the localPosition name.
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @Sets the offset between the upper-right corner and its anchor.
---@field offsetMin sg.Vector2 @Sets the offset between the lower-left corner and its anchor.
---@field pivot sg.Vector2 @Sets the pivot used for rotation and anchor-relative placement within the UI rectangle.
---@field position sg.Vector3 @Reads and sets the world position of the UI rectangle.
---@field rect sg.Rect @Reads the computed UI rectangle as a Rect value in local space.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @Sets the size difference of the UI rectangle relative to the distance between its anchors.
---@field transform sg.Transform @
---@field up sg.Vector3 @
sg.RectTransform = class()

-- Use this after changing size and anchors when you need to read the computed rect in the same execution flow. It updates RectTransform's internal calculations; it does not wait for screen rendering or completion of every UI operation.
function sg.RectTransform:ForceUpdateRectTransforms() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformDirection(direction) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformDirection(x,y,z) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformPoint(position) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformPoint(x,y,z) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformVector(vector) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:InverseTransformVector(x,y,z) end

-- 
---@param worldPosition sg.Vector3 @
---@param worldUp sg.Vector3 @
function sg.RectTransform:LookAt(worldPosition,worldUp) end

-- 
---@param worldPosition sg.Vector3 @
function sg.RectTransform:LookAt(worldPosition) end

-- 
---@param eulers sg.Vector3 @
---@param relativeTo sg.Space @
function sg.RectTransform:Rotate(eulers,relativeTo) end

-- 
---@param eulers sg.Vector3 @
function sg.RectTransform:Rotate(eulers) end

-- 
---@param xAngle number @
---@param yAngle number @
---@param zAngle number @
---@param relativeTo sg.Space @
function sg.RectTransform:Rotate(xAngle,yAngle,zAngle,relativeTo) end

-- 
---@param xAngle number @
---@param yAngle number @
---@param zAngle number @
function sg.RectTransform:Rotate(xAngle,yAngle,zAngle) end

-- 
---@param axis sg.Vector3 @
---@param angle number @
---@param relativeTo sg.Space @
function sg.RectTransform:Rotate(axis,angle,relativeTo) end

-- 
---@param axis sg.Vector3 @
---@param angle number @
function sg.RectTransform:Rotate(axis,angle) end

-- 
---@param point sg.Vector3 @
---@param axis sg.Vector3 @
---@param angle number @
function sg.RectTransform:RotateAround(point,axis,angle) end

-- Convert the start and end screen points separately with ScreenToLocalPoint, then subtract the start from the end. Use this to obtain a difference that accounts for Canvas and rectangle transforms instead of treating a 10-pixel screen move as exactly 10 UI units.
---@param startScreenPosition sg.Vector2 @UI screen coordinates before the movement.
---@param endScreenPosition sg.Vector2 @UI screen coordinates after the movement.
---@return sg.Vector2 @Vector2 formed by subtracting the start point's local coordinates from the end point's. The method does not return a success result for either conversion, so a failed conversion yielding (0,0) can enter the difference.
function sg.RectTransform:ScreenToLocalDelta(startScreenPosition,endScreenPosition) end

-- This uses the UI camera of the UIService that owns the rectangle. It does not select GameCamera screen conversion or an arbitrary camera. The result is a local coordinate on the rectangle's plane, not a test of whether the point lies inside its bounds.
---@param screenPosition sg.Vector2 @Screen coordinates of the UI camera.
---@return sg.Vector2 @Vector2 in local coordinates. Returns (0,0) if UIService, the rectangle, or the UI camera is missing, or the plane conversion fails. There is no success flag to distinguish this from the valid origin.
function sg.RectTransform:ScreenToLocalPoint(screenPosition) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:TransformDirection(direction) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:TransformDirection(x,y,z) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:TransformPoint(position) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:TransformPoint(x,y,z) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.RectTransform:TransformVector(vector) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@return sg.Vector3 @
function sg.RectTransform:TransformVector(x,y,z) end

-- 
---@param translation sg.Vector3 @
---@param relativeTo sg.Space @
function sg.RectTransform:Translate(translation,relativeTo) end

-- 
---@param translation sg.Vector3 @
function sg.RectTransform:Translate(translation) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@param relativeTo sg.Space @
function sg.RectTransform:Translate(x,y,z,relativeTo) end

-- 
---@param x number @
---@param y number @
---@param z number @
function sg.RectTransform:Translate(x,y,z) end

-- 
---@param translation sg.Vector3 @
---@param relativeTo sg.Transform @
function sg.RectTransform:Translate(translation,relativeTo) end

-- 
---@param x number @
---@param y number @
---@param z number @
---@param relativeTo sg.Transform @
function sg.RectTransform:Translate(x,y,z,relativeTo) end



-- Auto Generated VGF Lua File (ReflectionProbe)

---@class sg.ReflectionProbe @This component handles reflection intensity and Client capture requests.
---@field gameEntity sg.GameEntity @
---@field intensity number @Reads or sets the intensity multiplier when the reflection texture is applied in the shader.
---@field name string @
---@field transform sg.Transform @
sg.ReflectionProbe = class()

-- Checks whether capture is complete for a renderId returned by the same ReflectionProbe.
---@param renderId integer @Request ID returned by RenderProbe on the same Probe
---@return boolean @Whether that request has completed on the Client.
function sg.ReflectionProbe:IsFinishedRendering(renderId) end

-- Requests an updated reflection cubemap on the Client and receives that request's renderId.
---@return integer @The request ID. Its return does not mean capture has completed.
function sg.ReflectionProbe:RenderProbe() end



-- Auto Generated VGF Lua File (Renderer)

---@class sg.Renderer @Renderer handles visibility, shadows, materials, and rendering bounds. Distinguish these from a Collider's collision shape and a GameEntity's lifetime. MeshRenderer, SkinnedMeshRenderer, LineRenderer, and TrailRenderer use both this common contract and their type-specific features.
---@field bounds sg.Bounds @The world-space axis-aligned bounds enclosing the rendered object.
---@field enabled boolean @Reads or sets whether this Renderer is used for rendering.
---@field forceRenderingOff boolean @Sets whether to exclude this Renderer from drawing while leaving enabled unchanged.
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @Reports whether any camera requires this Renderer for rendering.
---@field localBounds sg.Bounds @The local-space bounds of the rendered object.
---@field material sg.Material @Gets or sets the Renderer's first individual material instance.
---@field materials sg.Material[] @Gets the Renderer's individual material instances as a Lua table.
---@field name string @
---@field receiveShadows boolean @Reads or sets whether the Renderer receives shadows.
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @Sets how the Renderer casts shadows.
---@field sharedMaterial sg.Material @Gets or sets the Renderer's first shared material.
---@field sharedMaterials sg.Material[] @Gets a Lua table corresponding to the shared material slots.
---@field transform sg.Transform @
sg.Renderer = class()



-- Auto Generated VGF Lua File (RenderSetting)

---@class sg.RenderSetting @RenderSetting reads and changes the current runtime environment's ambient light, fog, and skybox values. Obtain it through EnvironmentService.renderSetting ; do not create it directly.
---@field ambientLight sg.Color @Reads and changes the current RenderSetting's ambient light color.
---@field fog boolean @Reads and changes whether fog is enabled in the current RenderSetting.
---@field fogColor sg.Color @Reads and changes the current RenderSetting's fog color.
---@field fogEndDistance number @Reads and changes the end distance of Linear fog.
---@field fogStartDistance number @Reads and changes the start distance of Linear fog.
---@field name string @
sg.RenderSetting = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.RenderSetting:CastByType(type) end

-- Returns the current RenderSetting's skybox Material, or nil when none is set. Despite the Get prefix, do not treat it as a read-only function.
---@return sg.Material @One Material reference or nil. Use needed Material APIs only after obtaining a valid reference. nil means there is no current skybox material; do not interpret the return as a boolean indicating that all rendering settings are healthy.
function sg.RenderSetting:GetSkyBox() end

-- Requests an environment cubemap update. It does not report that updated lighting is complete immediately after the call. A Client call requests an update for that Client's environment; a Server call requests an update for the Server and connected Clients' environments.
function sg.RenderSetting:RequestEnvironmentGIUpdate() end

-- Sets the Material used for the skybox. After applying it to the current environment, it requests updates to the reflection environment and GI. The required Shader and Texture inputs for the Material must be prepared separately.
---@param material sg.Material @Material asset reference to assign. Explicitly passing nil clears the skybox.
function sg.RenderSetting:SetSkyBox(material) end



-- Auto Generated VGF Lua File (ResourceRequest)

---@class sg.ResourceRequest @A ResourceRequest is the request handle you later pass to Release on the same ResourceService. Do not create one directly. It differs from the Material, Sprite, or other asset received by the completion callback; do not pass the completed asset as the request argument to Release.
sg.ResourceRequest = class()



-- Auto Generated VGF Lua File (ResourceService)

---@class sg.ResourceService @ResourceService requests loading by key and sends completion and progress callbacks. Manage each request's lifetime with the returned ResourceRequest handle. The asset passed to a completion callback and the request handle are different values.
sg.ResourceService = class()

-- Starts a request and returns a ResourceRequest . The returned handle is not itself a successfully loaded asset. An empty key fails during request creation, so not every failure is handled only in callbacks.
---@param key string @Nonempty relative key.
---@param complete function @Receives one asset on completion or no argument on the failure path.
---@param progress function @Receives a numeric progress value p.
---@return sg.ResourceRequest @One ResourceRequest . Lua does not query status properties on it; keep it as needed and pass it to Release on the same ResourceService.
function sg.ResourceService:LoadAsync(key,complete,progress) end

-- Pass the ResourceRequest returned by LoadAsync. If it is pending, this requests cancellation and releases the asset and load references held by that request. An already released request or nil is ignored.
---@param request sg.ResourceRequest @Request handle returned by LoadAsync on the same ResourceService.
function sg.ResourceService:Release(request) end



-- Auto Generated VGF Lua File (Rigidbody)

---@class sg.Rigidbody @Rigidbody handles position, rotation, velocity, and mass in physics simulation, plus force and torque input. Collider owns collision shape; Rigidbody owns physical movement. A Collider does not always imply a Rigidbody is present.
---@field angularVelocity sg.Vector3 @Reads or sets Rigidbody's angular velocity in radians per second.
---@field constraints sg.RigidbodyConstraints @Reads or sets axis constraints on physical movement and rotation.
---@field gameEntity sg.GameEntity @
---@field isKinematic boolean @Reads or sets whether the Rigidbody is Kinematic and directly controlled instead of moved by physics forces.
---@field mass number @Reads or sets Rigidbody mass.
---@field name string @
---@field position sg.Vector3 @Reads or sets the physics object's current world position.
---@field rotation sg.Quaternion @Reads or sets the physics object's current world rotation.
---@field transform sg.Transform @
---@field useGravity boolean @Reads or sets whether this Rigidbody is affected by gravity.
---@field velocity sg.Vector3 @Reads or sets Rigidbody's linear velocity in world space.
sg.Rigidbody = class()

-- Applies force to this one Rigidbody using a world explosion center and radius.
---@param force number @Force magnitude under the selected ForceMode.
---@param position sg.Vector3 @World position of the explosion center.
---@param radius number @Effect radius.
---@param upwardsModifier number @Upward bias for direction calculation; defaults to 0.
---@param mode sg.ForceMode @Defaults to Force; the example uses Impulse.
function sg.Rigidbody:AddExplosionForce(force,position,radius,upwardsModifier,mode) end

-- Applies force to this one Rigidbody using a world explosion center and radius.
---@param force number @Force magnitude under the selected ForceMode.
---@param position sg.Vector3 @World position of the explosion center.
---@param radius number @Effect radius.
---@param upwardsModifier number @Upward bias for direction calculation; defaults to 0.
function sg.Rigidbody:AddExplosionForce(force,position,radius,upwardsModifier) end

-- Applies force to this one Rigidbody using a world explosion center and radius.
---@param force number @Force magnitude under the selected ForceMode.
---@param position sg.Vector3 @World position of the explosion center.
---@param radius number @Effect radius.
function sg.Rigidbody:AddExplosionForce(force,position,radius) end

-- Applies force in world coordinates to the Rigidbody.
---@param force sg.Vector3 @World-axis force vector.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddForce(force,mode) end

-- Applies force in world coordinates to the Rigidbody.
---@param force sg.Vector3 @World-axis force vector.
function sg.Rigidbody:AddForce(force) end

-- Applies force in world coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddForce(x,y,z,mode) end

-- Applies force in world coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
function sg.Rigidbody:AddForce(x,y,z) end

-- Applies force in the object's local coordinates to the Rigidbody.
---@param force sg.Vector3 @Object local-axis force vector.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddRelativeForce(force,mode) end

-- Applies force in the object's local coordinates to the Rigidbody.
---@param force sg.Vector3 @Object local-axis force vector.
function sg.Rigidbody:AddRelativeForce(force) end

-- Applies force in the object's local coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddRelativeForce(x,y,z,mode) end

-- Applies force in the object's local coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
function sg.Rigidbody:AddRelativeForce(x,y,z) end

-- Applies rotational force (torque) in local coordinates to the Rigidbody.
---@param torque sg.Vector3 @Object local-axis torque vector.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddRelativeTorque(torque,mode) end

-- Applies rotational force (torque) in local coordinates to the Rigidbody.
---@param torque sg.Vector3 @Object local-axis torque vector.
function sg.Rigidbody:AddRelativeTorque(torque) end

-- Applies rotational force (torque) in local coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddRelativeTorque(x,y,z,mode) end

-- Applies rotational force (torque) in local coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
function sg.Rigidbody:AddRelativeTorque(x,y,z) end

-- Applies rotational force (torque) in world coordinates to the Rigidbody.
---@param torque sg.Vector3 @World-axis torque vector.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddTorque(torque,mode) end

-- Applies rotational force (torque) in world coordinates to the Rigidbody.
---@param torque sg.Vector3 @World-axis torque vector.
function sg.Rigidbody:AddTorque(torque) end

-- Applies rotational force (torque) in world coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
---@param mode sg.ForceMode @Defaults to sg.ForceMode.Force; the exercise uses Impulse.
function sg.Rigidbody:AddTorque(x,y,z,mode) end

-- Applies rotational force (torque) in world coordinates to the Rigidbody.
---@param x number @Individual component supplied instead of Vector3.
---@param y number @Individual component supplied instead of Vector3.
---@param z number @Individual component supplied instead of Vector3.
function sg.Rigidbody:AddTorque(x,y,z) end

-- Gets force accumulated on the Rigidbody before the next physics evaluation.
---@return sg.Vector3 @Vector3: force accumulated before the next physics evaluation. Even if input uses another ForceMode, the returned vector is expressed in ForceMode.Force terms.
function sg.Rigidbody:GetAccumulatedForce() end

-- Gets torque accumulated on the Rigidbody before the next physics evaluation.
---@return sg.Vector3 @Vector3: torque accumulated before the next physics evaluation. Even if input uses another ForceMode, the returned vector is expressed in ForceMode.Force terms.
function sg.Rigidbody:GetAccumulatedTorque() end

-- Gets the Rigidbody's velocity at a specified world-space point.
---@param worldPoint sg.Vector3 @World point where velocity is inspected.
---@return sg.Vector3 @Vector3: velocity at the specified world point.
function sg.Rigidbody:GetPointVelocity(worldPoint) end

-- Gets velocity at a point specified in Rigidbody local space.
---@param relativePoint sg.Vector3 @Position in body-local space where velocity is inspected.
---@return sg.Vector3 @Vector3: velocity result for the specified local point.
function sg.Rigidbody:GetRelativePointVelocity(relativePoint) end

-- Requests physics movement to the next world position.
---@param position sg.Vector3 @Target world position.
function sg.Rigidbody:MovePosition(position) end

-- Requests physics rotation toward a target Quaternion.
---@param rotation sg.Quaternion @Target world rotation.
function sg.Rigidbody:MoveRotation(rotation) end



-- Auto Generated VGF Lua File (Room)

---@class sg.Room @The Room of the current participation session. Obtain it through this.serviceApi.room in a Script; creator code does not construct it with Room.new() . Room match Events notify about player entry and the participation waiting stage. Do not use them as game score calculation or round ending Events.
---@field elapsedTime number @Reads the synchronized clock value for the current role.
---@field maxPlayerCount integer @Reads the maximum capacity recorded in the Room's Match settings.
---@field OnFinishMatch sg.Events.EventVoid @Notifies when the Room's player entry and participation waiting process ends.
---@field OnStartMatch sg.Events.EventVoid @Notifies without arguments when the Server begins waiting for player entry.
sg.Room = class()

-- Sends a Client session exit request to the host. On the first call, it records an exit-request state in that Room and sends a session notification. A later call in the same Room returns without repeating the notice.
function sg.Room:Exit() end



-- Auto Generated VGF Lua File (ScriptObject)

---@class sg.ScriptObject @ScriptObject is an Entity that runs a LuaScript. During execution, obtain your own object through this.scriptObject . Distinguish it from the Lua table this that contains values and functions you declare.
---@field activeSelf boolean @Reads this object's own active setting.
---@field name string @
---@field parent sg.GameEntity @Reads the current public spatial parent.
sg.ScriptObject = class()

-- Pass one Lua function to a ScriptObject reference. For work in the current Script, use this.scriptObject as the receiver. There is no extra argument list for the function; keep needed values in Lua local variables and refer to them in the function.
---@param routine function @The Lua function to run. Do not pass the return value from calling the function.
---@return sg.LuaAsyncHandle @LuaAsyncHandle or nil · LuaAsyncHandle is a reference for controlling that work.
function sg.ScriptObject:AsyncCall(routine) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.ScriptObject:CastByType(type) end

-- Returns the Lua instance table currently held by the ScriptObject. It does not read a LuaScript file or create a new instance. The returned table is the current table of that running object, not an independent copy.
---@return table @Returns the current Lua table. It may be nil if no LuaScript is attached or the table has not yet been created. The method does not start creation or wait for readiness. This table is also cleaned up when the object is destroyed, so do not continue work on a terminated object through an old saved reference.
function sg.ScriptObject:GetLua() end

-- Outputs a string to the creator log channel in the Editor. The message includes the ScriptObject name and object context. Use it to confirm which instance reached a point in the code.
---@param message string @Message string to output. Convert numbers and other values to strings when concatenating them.
function sg.ScriptObject:Log(message) end

-- Sets the ScriptObject's own active state.
---@param active boolean @true activates the object; false deactivates it.
function sg.ScriptObject:SetActive(active) end

-- Changes the ScriptObject's parent.
---@param gameEntity sg.GameEntity @New parent reference. Whether nil is allowed also follows the target type's rules.
function sg.ScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (SecondaryCamera)

---@class sg.SecondaryCamera @SecondaryCamera provides a Camera that captures a separate image on the client. It disables normal Camera rendering during client initialization, and the capture API submits a single-camera render request. This type does not replace the gameplay camera or change CameraController priority.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.SecondaryCamera = class()

-- Creates a request to capture the camera image and receive an asynchronous result.
---@param width integer @Capture image width in pixels. Must be positive and no larger than the device's maximum Texture size.
---@param height integer @Capture image height in pixels. Follows the same size conditions as width.
---@param callback function @Completion notification function in the form function(handle, state). Do not omit the third argument position.
---@return sg.CameraCaptureHandle @Returns a CameraCaptureHandle belonging to this camera. A handle may be returned even if size, camera, or rendering environment validation fails, so do not judge success from the return alone. Check callback state and the GetCapturedImage result.
function sg.SecondaryCamera:CaptureAsync(width,height,callback) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.SecondaryCamera:CastByType(type) end

-- 
function sg.SecondaryCamera:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.SecondaryCamera:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.SecondaryCamera:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.SecondaryCamera:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.SecondaryCamera:FindAll(name,type) end

-- Gets a usable Texture2D from a completed capture request.
---@param handle sg.CameraCaptureHandle @Request handle created by this camera and not yet released.
---@return sg.Texture2D @A usable Texture2D or nil. The Texture2D lifetime is tied to release of the capture request and removal of the camera. Do not call ReleaseCapturedImage before the holder of the result has finished using it.
function sg.SecondaryCamera:GetCapturedImage(handle) end

-- Reads the current state of a capture request created by this camera.
---@param handle sg.CameraCaptureHandle @Request handle received from this camera's CaptureAsync.
---@return sg.CameraCaptureState @Returns CameraCaptureState: the state of a request in normal progress, or Failed for an unusable handle. It does not return the image itself.
function sg.SecondaryCamera:GetCaptureState(handle) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.SecondaryCamera:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.SecondaryCamera:GetChildren() end

-- Reads the layer bitmask the camera uses as a render target.
---@return integer @The current integer bitmask. A value of 0 can mean either that no layers are selected or that the Camera is absent, so the value alone cannot establish whether the Camera is valid.
function sg.SecondaryCamera:GetCullingMask() end

-- 
---@param tag string @
---@return boolean @
function sg.SecondaryCamera:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.SecondaryCamera:LookAt(targetPosition) end

-- Ends use of the render resources and result image owned by a capture request.
---@param handle sg.CameraCaptureHandle @Capture handle of this camera whose use will end.
function sg.SecondaryCamera:ReleaseCapturedImage(handle) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.SecondaryCamera:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.SecondaryCamera:SetActive(active) end

-- Specifies which layers the camera draws as an integer bitmask.
---@param layerMask integer @Bitmask of the layers to render. Distinguish it from a single layer number.
function sg.SecondaryCamera:SetCullingMask(layerMask) end

-- 
---@param gameEntity sg.GameEntity @
function sg.SecondaryCamera:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.SecondaryCamera:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.SecondaryCamera:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.SecondaryCamera:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.SecondaryCamera:SetTransform(position,rotation) end

-- 
function sg.SecondaryCamera:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.SecondaryCamera:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.SecondaryCamera:Translate(delta) end



-- Auto Generated VGF Lua File (ServerScriptObject)

---@class sg.ServerScriptObject @The ServerScriptObject Lua lifecycle runs in the Server role. Inside its own LuaScript, obtain its reference through this.scriptObject after initialization. A Client connects the target it will call in the Inspector using __EX_VARIABLE__.serverScript() .
---@field activeSelf boolean @
---@field name string @
---@field parent sg.GameEntity @
sg.ServerScriptObject = class()

-- 
---@param routine function @
---@return sg.LuaAsyncHandle @
function sg.ServerScriptObject:AsyncCall(routine) end

-- Delivers the specified ClientScriptObject's __CLIENT_CALL__ function to Clients. To notify only one user, choose CallOwner .
---@param target sg.ClientScriptObject @Running object on which the Client receiver function is declared.
---@param functionName string @Name registered with __CLIENT_CALL__ .
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values follow receiver parameter order; at most 8.
function sg.ServerScriptObject:CallClients(target,functionName,...) end

-- Delivers a Client receiver function to a specific user. target is the ClientScriptObject that owns the function, and ownerID is the user ID to which it is delivered. The two arguments have different roles. This method does not newly set object ownership or grant the user business permissions.
---@param target sg.ClientScriptObject @Object on which the __CLIENT_CALL__ function is declared.
---@param playerId integer @ID of the user who will receive the message.
---@param functionName string @Name of the function registered on the Client.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values follow receiver declaration order; at most 8.
function sg.ServerScriptObject:CallOwner(target,playerId,functionName,...) end

-- Calls a __SERVER_CALL__ function registered on the receiver ServerScriptObject. There is no separate target argument. Within the ServerScriptObject's LuaScript, this.scriptObject is the receiver.
---@param functionName string @Name of a function registered with __SERVER_CALL__ on this object.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values follow declaration order; at most 8.
function sg.ServerScriptObject:CallServer(functionName,...) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.ServerScriptObject:CastByType(type) end

-- 
---@return table @
function sg.ServerScriptObject:GetLua() end

-- 
---@param message string @
function sg.ServerScriptObject:Log(message) end

-- Calls a __SERVER_REQUEST__ function registered on the receiver and receives a call-completion bool through a callback. Unlike ClientScriptObject.RequestServer , it does not take an explicit target as its first argument.
---@param functionName string @Name of a function registered with __SERVER_REQUEST__ on this object.
---@param callback function @Pass it in the call form that accepts a callback. Use it when a completion notification is needed; it receives one call-completion boolean.
---@param ... any @Pass all arguments declared by the receiver function, matching its declaration. Do not pass extra values to a declaration with no arguments. Values are sent to the receiver function; at most 8.
function sg.ServerScriptObject:RequestServer(functionName,callback,...) end

-- 
---@param active boolean @
function sg.ServerScriptObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.ServerScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (Service)

---@class sg.Service @Service is the shared base type for concrete services provided by the current Room. It is not an Entity placed from the creation menu, a GameEntity with a position, or an object created in Lua with Service.New() . To use a game feature, obtain the appropriate concrete service from the current execution context's ServiceApi.
sg.Service = class()



-- Auto Generated VGF Lua File (ServiceApi)

---@class sg.ServiceApi @ServiceApi becomes available as this.serviceApi after ScriptObject initialization for the execution role. Use it to access features of the current Room or Game. It is neither a constructor for new Services nor an object to place in a Scene.
---@field bubblyzService sg.BubblyzService @Reads the BubblyzService reference of the current Room.
---@field cameraService sg.CameraService @Reads the CameraService reference of the current Game.
---@field characterUIService sg.CharacterUIService @Reads the CharacterUIService reference of the current Game.
---@field chatService sg.ChatService @Reads the ChatService reference of the current Room.
---@field dataStoreService sg.DataStoreService @Reads the DataStoreService reference of the current Room.
---@field dataTableService sg.DataTableService @Reads the DataTableService reference of the current Game.
---@field environmentService sg.EnvironmentService @Reads the EnvironmentService reference of the current Game.
---@field inGameProductsService sg.InGameProductsService @Reads the InGameProductsService reference of the current Room.
---@field inputService sg.InputService @Reads the InputService reference of the current Game.
---@field interactPromptService sg.InteractPromptService @Reads the InteractPromptService reference of the current Game.
---@field leaderboardService sg.LeaderboardService @Reads the LeaderboardService reference of the current Room.
---@field localizationService sg.LocalizationService @Reads the LocalizationService reference of the current Room.
---@field logService sg.LogService @Reads the LogService reference of the current Room.
---@field physicsService sg.PhysicsService @Reads the PhysicsService reference of the current Game.
---@field platformService sg.PlatformService @Reads the PlatformService reference of the current Room.
---@field playerService sg.PlayerService @Reads the PlayerService reference of the current Room.
---@field resourceService sg.ResourceService @Reads the ResourceService reference of the current Room.
---@field room sg.Room @Reads the Room reference of the current Room.
---@field soundService sg.SoundService @Reads the SoundService reference of the current Room.
---@field uiService sg.UIService @Reads the UIService reference of the current Game.
---@field world sg.World @Reads the World reference of the current ScriptObject execution context.
sg.ServiceApi = class()



-- Auto Generated VGF Lua File (Shape)

---@class sg.Shape @Use this type to change the appearance of a basic shape from a script. Color, tiling, metallic, smoothness, and emission power are direct properties of this type. See the Shape Guide for creating shapes and choosing a kind such as Cube or Sphere. The material APIs below do not change the shape kind or Collider.
---@field activeSelf boolean @
---@field assembly sg.Assembly @
---@field childCount integer @
---@field colliderBounds sg.Bounds @
---@field colliderCenter sg.Vector3 @
---@field colliderDirection integer @
---@field colliderEnabled boolean @
---@field colliderHeight number @
---@field colliderIsTrigger boolean @
---@field colliderRadius number @
---@field colliderSize sg.Vector3 @
---@field colliderType string @
---@field color sg.Color @Reads or changes the Shape surface's base color.
---@field emissionPower number @Reads or changes the Shape material's emission power.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasCollider boolean @
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field metallic number @Reads or changes the Shape material's metallic value.
---@field name string @
---@field offset sg.Vector2 @Reads or changes the Shape surface texture's offset value.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field smoothness number @Reads or changes the Shape material's smoothness value.
---@field tags string[] @
---@field tiling sg.Vector2 @Reads or changes the Shape surface texture's tiling value.
---@field up sg.Vector3 @
sg.Shape = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Shape:CastByType(type) end

-- 
---@param point sg.Vector3 @
---@return boolean, sg.Vector3 @
function sg.Shape:ClosestColliderPoint(point) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.Vector3, sg.Vector3, number @
function sg.Shape:ColliderRaycast(ray,maxDistance) end

-- 
function sg.Shape:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.Shape:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.Shape:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.Shape:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.Shape:FindAll(name,type) end

-- 
---@return sg.Assembly @
function sg.Shape:GetAssembly() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Shape:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Shape:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.Shape:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Shape:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Shape:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Shape:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.Shape:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.Shape:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.Shape:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.Shape:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Assigns a registered Texture2D to the Shape's base texture.
---@param texture sg.Texture2D @An actual texture reference with a valid runtime registration ID.
---@return boolean @Return type: boolean.
function sg.Shape:SetTexture(texture) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Shape:SetTransform(position,rotation) end

-- 
function sg.Shape:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.Shape:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.Shape:Translate(delta) end



-- Auto Generated VGF Lua File (SkinnedMeshRenderer)

---@class sg.SkinnedMeshRenderer @SkinnedMeshRenderer displays a Mesh deformed by bones or similar input. Its public Lua surface inherits Renderer contracts for visibility, shadows, and Materials and declares no unique public members.
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @
---@field materials sg.Material[] @
---@field name string @
---@field receiveShadows boolean @
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @
---@field sharedMaterial sg.Material @
---@field sharedMaterials sg.Material[] @
---@field transform sg.Transform @
sg.SkinnedMeshRenderer = class()



-- Auto Generated VGF Lua File (SoundService)

---@class sg.SoundService @SoundService plays game sound effects and BGM. This is separate from attaching and controlling an AudioSource Component on a ScriptObject. Obtaining the service reference alone does not produce sound; prepare an AudioClip and call a playback method.
sg.SoundService = class()

-- Finds the channel matching the ID and checks whether its audio source is playing. It does more than check whether an ID once existed; a missing ID or cleared channel returns false.
---@param id integer @
---@return boolean @
function sg.SoundService:IsBgmPlaying(id) end

-- Requests a 2D sound effect without position-based attenuation. The Client attempts local playback. The Server delivers the registered clip's asset ID and playback request ID to Clients. Server and Client manage IDs in separate spaces.
---@param clip sg.AudioClip @
---@param volume number @
---@param pitch number @
---@param loop boolean @
---@return integer @
function sg.SoundService:Play(clip,volume,pitch,loop) end

-- Requests a 2D sound effect without position-based attenuation. The Client attempts local playback. The Server delivers the registered clip's asset ID and playback request ID to Clients. Server and Client manage IDs in separate spaces.
---@param clip sg.AudioClip @
---@param volume number @
---@param pitch number @
---@return integer @
function sg.SoundService:Play(clip,volume,pitch) end

-- Requests a 2D sound effect without position-based attenuation. The Client attempts local playback. The Server delivers the registered clip's asset ID and playback request ID to Clients. Server and Client manage IDs in separate spaces.
---@param clip sg.AudioClip @
---@param volume number @
---@return integer @
function sg.SoundService:Play(clip,volume) end

-- Requests a 2D sound effect without position-based attenuation. The Client attempts local playback. The Server delivers the registered clip's asset ID and playback request ID to Clients. Server and Client manage IDs in separate spaces.
---@param clip sg.AudioClip @
---@return integer @
function sg.SoundService:Play(clip) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@param volume number @
---@param minDistance number @
---@param maxDistance number @
---@param pitch number @
---@param loop boolean @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance,pitch,loop) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@param volume number @
---@param minDistance number @
---@param maxDistance number @
---@param pitch number @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance,pitch) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@param volume number @
---@param minDistance number @
---@param maxDistance number @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@param volume number @
---@param minDistance number @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@param volume number @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position,volume) end

-- Requests 3D playback of a clip at the specified world coordinates. Use Play for 2D playback independent of position. This method places sound at the position supplied at call time; it does not attach the sound to a ScriptObject or another moving object afterward.
---@param clip sg.AudioClip @
---@param position sg.Vector3 @
---@return integer @
function sg.SoundService:PlayAtPosition(clip,position) end

-- Plays BGM and returns an ID for later stopping it or checking its playback state. Playing the same clip again can return another ID, so keep the ID you need.
---@param clip sg.AudioClip @
---@param volume number @
---@param loop boolean @
---@param fadeOutTime number @
---@return integer @
function sg.SoundService:PlayBgm(clip,volume,loop,fadeOutTime) end

-- Plays BGM and returns an ID for later stopping it or checking its playback state. Playing the same clip again can return another ID, so keep the ID you need.
---@param clip sg.AudioClip @
---@param volume number @
---@param loop boolean @
---@return integer @
function sg.SoundService:PlayBgm(clip,volume,loop) end

-- Plays BGM and returns an ID for later stopping it or checking its playback state. Playing the same clip again can return another ID, so keep the ID you need.
---@param clip sg.AudioClip @
---@param volume number @
---@return integer @
function sg.SoundService:PlayBgm(clip,volume) end

-- Plays BGM and returns an ID for later stopping it or checking its playback state. Playing the same clip again can return another ID, so keep the ID you need.
---@param clip sg.AudioClip @
---@return integer @
function sg.SoundService:PlayBgm(clip) end

-- Stops one sound effect ID returned by Play or PlayAtPosition. If the same clip was played multiple times, other IDs can keep playing. Use the StopBgm methods for BGM.
---@param index integer @
---@param fadeOutTime number @
function sg.SoundService:Stop(index,fadeOutTime) end

-- Stops one sound effect ID returned by Play or PlayAtPosition. If the same clip was played multiple times, other IDs can keep playing. Use the StopBgm methods for BGM.
---@param index integer @
function sg.SoundService:Stop(index) end

-- Immediately clears all current sound effect playback slots on the Client. It does not filter by which Script started them. To stop only one of your own effects, call Stop with its saved ID.
function sg.SoundService:StopAll() end

-- On a Client, this method visits active BGM channels and stops each one using the fade duration saved for its playback. Do not interpret it as a single forced stop that silences every channel instantly. A Server call sends a request to stop all BGM to Clients.
function sg.SoundService:StopAllBgm() end

-- Stops all sound effects currently playing from the same AudioClip reference. If the same clip was played multiple times or another Script uses it, those instances can also be stopped. Pass the actual clip reference, not a clip name string or playback ID.
---@param clip sg.AudioClip @
function sg.SoundService:StopAllOfClip(clip) end

-- On a Client, finds and stops the channel with the given ID. If no channel matches, there is nothing to stop. The fade duration is the fadeOutTime passed to PlayBgm; StopBgm has no separate duration argument.
---@param id integer @
function sg.SoundService:StopBgm(id) end



-- Auto Generated VGF Lua File (SphereCollider)

---@class sg.SphereCollider @SphereCollider is a spherical collision shape. Use it for balls and rounded areas that do not need edges varying by direction. A Collider does not create a visible Mesh; distinguish it from Rigidbody force and mass settings.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @Sets the sphere center in the object's local space.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field radius number @Sets the sphere radius in local space.
---@field sharedMaterial sg.PhysicMaterial @
---@field transform sg.Transform @
sg.SphereCollider = class()

-- 
---@param point sg.Vector3 @
---@return sg.Vector3 @
function sg.SphereCollider:ClosestPoint(point) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.SphereCollider:ClosestPointOnBounds(position) end

-- 
---@param ray sg.Ray @
---@param maxDistance number @
---@return boolean, sg.RaycastHit @
function sg.SphereCollider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (Sprite)

---@class sg.Sprite @Read the region of an image used by a Sprite, its pivot, pixels per unit, current texture, and mesh information. Obtaining a Sprite reference and displaying it in UI are separate operations. Distinguish rect in the source image, textureRect in the current texture, and the on-screen RectTransform size.
---@field associatedAlphaSplitTexture sg.Texture2D @Checks the separate-alpha texture lookup and its current return limitations.
---@field border sg.Vector4 @Reads the left, bottom, right, and top border sizes.
---@field bounds sg.Bounds @Reads bounds expressed by a center and extents in world units.
---@field packed boolean @Reads whether the Sprite is currently packed into an atlas.
---@field packingMode sg.SpritePackingMode @Reads the packing mode of an atlas-packed Sprite.
---@field packingRotation sg.SpritePackingRotation @Reads rotation information for an atlas-packed Sprite.
---@field pivot sg.Vector2 @Reads the pivot position within the Sprite area, in pixels.
---@field pixelsPerUnit number @Reads Sprite pixels per world unit.
---@field rect sg.Rect @Reads the Sprite area in the source image, in pixels.
---@field spriteAtlasTextureScale number @Reads the Variant SpriteAtlas texture scale used by this Sprite.
---@field texture sg.Texture2D @Reads the texture reference currently used by the Sprite.
---@field textureRect sg.Rect @Reads the Sprite area within its current texture.
---@field textureRectOffset sg.Vector2 @Reads the offset of the current texture area from the original Sprite bounds.
---@field triangles integer[] @Reads a copy of the Sprite mesh triangle vertex-index array.
---@field uv sg.Vector2[] @Reads the Sprite mesh's primary texture-coordinate array.
---@field vertices sg.Vector2[] @Reads a copy of the Sprite mesh vertex array into a Lua table.
sg.Sprite = class()



-- Auto Generated VGF Lua File (SystemUIProvider)

---@class sg.SystemUIProvider @SystemUIProvider is a common base used when a world object chooses and creates system UI or creator-specified UI. Although its name contains UI, it belongs to the WorldEntity family, not UIEntity; the created screen UI is a separate UIEntity. The concrete provider manages its visibility and lifetime.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field OnUIInstantiated sg.Events.UIEntityEvent @Subscribe to the created UI reference through a read-only Event.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.SystemUIProvider = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.SystemUIProvider:CastByType(type) end

-- 
function sg.SystemUIProvider:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.SystemUIProvider:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.SystemUIProvider:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.SystemUIProvider:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.SystemUIProvider:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.SystemUIProvider:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.SystemUIProvider:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.SystemUIProvider:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.SystemUIProvider:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.SystemUIProvider:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.SystemUIProvider:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.SystemUIProvider:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.SystemUIProvider:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.SystemUIProvider:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.SystemUIProvider:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.SystemUIProvider:SetTransform(position,rotation) end

-- 
function sg.SystemUIProvider:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.SystemUIProvider:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.SystemUIProvider:Translate(delta) end



-- Auto Generated VGF Lua File (TextMeshPro)

---@class sg.TextMeshPro @This 3D text component displays text in world space when attached to a WorldObject. Add it through Add Component → Mesh → TextMeshPro - Text, then obtain it from the same WorldObject with GetComponentByType(typeof(sg.TextMeshPro)) . The lookup returns a boolean followed by the component. This is a different type from the Canvas component TextMeshProUGUI .
---@field color sg.Color @
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @
---@field transform sg.Transform @
sg.TextMeshPro = class()

-- Regenerates the mesh of active 3D text before its normal update point. The currently exposed Lua function takes no arguments, so do not pass the undocumented ignoreActiveState or forceTextReparsing booleans. The default execution path does not update the mesh of an uninitialized or inactive object, or an object without a Font.
function sg.TextMeshPro:ForceMeshUpdate() end



-- Auto Generated VGF Lua File (TextMeshProUGUI)

---@class sg.TextMeshProUGUI @This component displays text inside a Canvas. Create it with the UI Text menu and connect it to a component.text exposed field. Use text and color from its base type TMP_Text for the text and color.
---@field autoSizeTextContainer boolean @Reads or changes the setting that sizes the text container to its preferred dimensions.
---@field color sg.Color @
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @
---@field transform sg.Transform @
sg.TextMeshProUGUI = class()



-- Auto Generated VGF Lua File (Texture)

---@class sg.Texture @Texture is a common resource type for reading dimensions, format, readability, and filtering.
---@field dimension sg.Rendering.TextureDimension @Reads whether a Texture has a 2D, Cube, 3D, or other dimensional form.
---@field filterMode sg.FilterMode @Reads the Texture's filtering mode.
---@field graphicsFormat sg.Rendering.GraphicsFormat @Reads the current Texture's graphics data format.
---@field height integer @Reads the current Texture height in pixels.
---@field isDataSRGB boolean @Reads whether the Texture pixel data uses the sRGB color space.
---@field isReadable boolean @Checks whether the Texture's pixel data can be read on the CPU.
---@field mipmapCount integer @Reads the number of mipmap levels including the base level.
---@field texelSize sg.Vector2 @
---@field width integer @Reads the current Texture width in pixels.
---@field wrapMode sg.TextureWrapMode @Reads the Texture's U-axis coordinate wrap mode.
---@field wrapModeU sg.TextureWrapMode @Reads the wrap mode applied when U coordinates leave their normal range.
---@field wrapModeV sg.TextureWrapMode @Reads the wrap mode applied when V coordinates leave their normal range.
---@field wrapModeW sg.TextureWrapMode @Reads the wrap mode applied to the W axis.
sg.Texture = class()



-- Auto Generated VGF Lua File (Texture2D)

---@class sg.Texture2D @Texture2D is a resource type for checking a 2D Texture's format and reading CPU pixels or raw bytes.
---@field dimension sg.Rendering.TextureDimension @
---@field filterMode sg.FilterMode @
---@field format sg.TextureFormat @Reads the Texture2D's stored data format.
---@field graphicsFormat sg.Rendering.GraphicsFormat @
---@field height integer @
---@field isDataSRGB boolean @
---@field isReadable boolean @
---@field mipmapCount integer @
---@field mipmapLimitGroup string @Reads the name of the mipmap limit group assigned to the Texture2D.
---@field texelSize sg.Vector2 @
---@field width integer @
---@field wrapMode sg.TextureWrapMode @
---@field wrapModeU sg.TextureWrapMode @
---@field wrapModeV sg.TextureWrapMode @
---@field wrapModeW sg.TextureWrapMode @
sg.Texture2D = class()

-- Reads the color at a specified integer pixel coordinate.
---@param x integer @Horizontal pixel coordinate at this level; start with 0.
---@param y integer @Vertical pixel coordinate at this level; start with 0.
---@return sg.Color @One Color. A failure is not guaranteed to be represented by a particular color such as transparent black.
function sg.Texture2D:GetPixel(x,y) end

-- Reads the color at a specified integer pixel coordinate.
---@param x integer @Horizontal pixel coordinate at this level; start with 0.
---@param y integer @Vertical pixel coordinate at this level; start with 0.
---@param mipLevel integer @Level from 0 to mipmapCount - 1; defaults to 0.
---@return sg.Color @One Color. A failure is not guaranteed to be represented by a particular color such as transparent black.
function sg.Texture2D:GetPixel(x,y,mipLevel) end

-- Reads a color interpolated from the four surrounding pixels at normalized coordinates.
---@param u number @Normalized horizontal coordinate; make initial comparisons within 0–1.
---@param v number @Normalized vertical coordinate; 0 is the bottom.
---@return sg.Color @One interpolated Color. It need not match the color of a single source pixel.
function sg.Texture2D:GetPixelBilinear(u,v) end

-- Reads a color interpolated from the four surrounding pixels at normalized coordinates.
---@param u number @Normalized horizontal coordinate; make initial comparisons within 0–1.
---@param v number @Normalized vertical coordinate; 0 is the bottom.
---@param mipLevel integer @Mipmap level to read; defaults to 0.
---@return sg.Color @One interpolated Color. It need not match the color of a single source pixel.
function sg.Texture2D:GetPixelBilinear(u,v,mipLevel) end

-- Reads all colors at a mipmap level or in a rectangular area into a new Lua table.
---@param x integer @Lower-left starting x coordinate at this level.
---@param y integer @Lower-left starting y coordinate at this level.
---@param blockWidth integer @Width of the rectangle to fetch; keep it within the level dimensions.
---@param blockHeight integer @Height of the rectangle to fetch; keep it within the level dimensions.
---@param mipLevel integer @Mipmap level; defaults to 0 and is also supported for whole-level queries.
---@return sg.Color[] @A new 1-based Lua table of Colors. Expect the dimensions of the level for a whole-level query or blockWidth×blockHeight entries for an area query. Do not treat failure as a normal empty table.
function sg.Texture2D:GetPixels(x,y,blockWidth,blockHeight,mipLevel) end

-- Reads all colors at a mipmap level or in a rectangular area into a new Lua table.
---@param x integer @Lower-left starting x coordinate at this level.
---@param y integer @Lower-left starting y coordinate at this level.
---@param blockWidth integer @Width of the rectangle to fetch; keep it within the level dimensions.
---@param blockHeight integer @Height of the rectangle to fetch; keep it within the level dimensions.
---@return sg.Color[] @A new 1-based Lua table of Colors. Expect the dimensions of the level for a whole-level query or blockWidth×blockHeight entries for an area query. Do not treat failure as a normal empty table.
function sg.Texture2D:GetPixels(x,y,blockWidth,blockHeight) end

-- Reads all colors at a mipmap level or in a rectangular area into a new Lua table.
---@param mipLevel integer @Mipmap level; defaults to 0 and is also supported for whole-level queries.
---@return sg.Color[] @A new 1-based Lua table of Colors. Expect the dimensions of the level for a whole-level query or blockWidth×blockHeight entries for an area query. Do not treat failure as a normal empty table.
function sg.Texture2D:GetPixels(mipLevel) end

-- Reads all colors at a mipmap level or in a rectangular area into a new Lua table.
---@return sg.Color[] @A new 1-based Lua table of Colors. Expect the dimensions of the level for a whole-level query or blockWidth×blockHeight entries for an area query. Do not treat failure as a normal empty table.
function sg.Texture2D:GetPixels() end

-- Copies the Texture's raw CPU data into a new Lua table of byte values.
---@return integer[] @A new 1-based Lua table of byte values (0–255). It contains raw data from the base level through the mipmaps; size depends on format and mipmap configuration.
function sg.Texture2D:GetRawTextureData() end



-- Auto Generated VGF Lua File (Time)

---@class sg.Time @Read values directly, as in sg.Time.deltaTime . Time is not obtained from ServiceApi or created with Time.new() . Keep the sg. prefix in the examples to use the public surface documented here.
---@field captureDeltaTime number @Reads the capture time-step interval.
---@field captureFramerate integer @Reads the capture frame rate.
---@field deltaTime number @Reads the scaled time interval for the current frame.
---@field fixedDeltaTime number @Reads the fixed time-step interval.
---@field fixedTime number @Reads accumulated game time at the latest fixed update.
---@field fixedTimeAsDouble number @Reads fixed game time at higher precision.
---@field fixedUnscaledDeltaTime number @Reads an unscaled fixed time-step interval.
---@field fixedUnscaledTime number @Reads accumulated unscaled time at the latest fixed update.
---@field fixedUnscaledTimeAsDouble number @Reads fixed unscaled time at higher precision.
---@field frameCount integer @Reads the accumulated frame number in the current execution environment.
---@field inFixedTimeStep boolean @Whether execution is in a fixed time step.
---@field maximumDeltaTime number @Reads the maximum reported frame time interval.
---@field maximumParticleDeltaTime number @Reads the maximum particle-system frame interval.
---@field realtimeSinceStartup number @Reads actual elapsed time since app startup, independent of time scale.
---@field realtimeSinceStartupAsDouble number @Reads actual elapsed time at higher precision.
---@field renderedFrameCount integer @
---@field smoothDeltaTime number @Reads a smoothed scaled frame interval.
---@field time number @Reads game time since app startup for the current frame.
---@field timeAsDouble number @Reads current-frame game time at higher precision.
---@field timeScale number @Reads the current rate of time progression.
---@field timeSinceLevelLoad number @Reads game time since the current level was loaded.
---@field timeSinceLevelLoadAsDouble number @Reads time since level load at higher precision.
---@field unscaledDeltaTime number @Reads the frame interval without time scale.
---@field unscaledTime number @Reads game time since app startup without time scale.
---@field unscaledTimeAsDouble number @Reads unscaled game time at higher precision.
sg.Time = class()



-- Auto Generated VGF Lua File (TMP_Text)

---@class sg.TMP_Text @Use this type to change text content and color. Manage the screen position and rectangle size with the RectTransform of the same UI object. Calling this type as a constructor from Lua to create screen Text is not supported. Create Text in the Editor, then connect a component reference.
---@field color sg.Color @Reads and changes the text color and alpha of the text component.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @Reads and changes the current content of the text component.
---@field transform sg.Transform @
sg.TMP_Text = class()



-- Auto Generated VGF Lua File (TrailRenderer)

---@class sg.TrailRenderer @TrailRenderer accumulates a trail where the object moves and removes its points according to time. Unlike LineRenderer, it does not take directly specified points.
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field endColor sg.Color @Reads or sets the color at the end of the trail.
---@field endWidth number @Reads or sets the width at the end of the trail.
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @
---@field materials sg.Material[] @
---@field name string @
---@field receiveShadows boolean @
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @
---@field sharedMaterial sg.Material @
---@field sharedMaterials sg.Material[] @
---@field startColor sg.Color @Reads or sets the color where the trail begins.
---@field startWidth number @Reads or sets the width where the trail begins.
---@field time number @Reads or sets how long trail points remain before disappearing.
---@field transform sg.Transform @
---@field widthMultiplier number @Reads or sets the overall multiplier applied to the width curve.
sg.TrailRenderer = class()

-- Removes all currently accumulated trail points. It does not destroy the object or permanently prevent new points from appearing. Distinguish changing time from immediately removing existing points.
function sg.TrailRenderer:Clear() end



-- Auto Generated VGF Lua File (Transform)

---@class sg.Transform @This is a component reference for a creator object's spatial transform. Obtain the Transform of the same object from Component.transform . The examples below use a BoxCollider attached to an actual WorldObject as input. They do not create a new Transform type instance.
---@field eulerAngles sg.Vector3 @Reads or sets world rotation as Euler angles in degrees.
---@field forward sg.Vector3 @Reads or aligns the object's forward axis as a world direction.
---@field gameEntity sg.GameEntity @Gets the creator object reference connected to the Transform.
---@field localEulerAngles sg.Vector3 @Reads or sets parent-relative rotation as Euler angles in degrees.
---@field localPosition sg.Vector3 @Reads or sets position relative to the parent Transform.
---@field localRotation sg.Quaternion @Reads or sets parent-relative rotation as a Quaternion.
---@field localScale sg.Vector3 @Reads or sets scale relative to the parent.
---@field lossyScale sg.Vector3 @Reads world scale with the hierarchy applied.
---@field name string @Reads the name of the object to which the Transform is attached.
---@field position sg.Vector3 @Reads or sets the Transform's world position.
---@field right sg.Vector3 @Reads or aligns the object's right axis as a world direction.
---@field rotation sg.Quaternion @Reads or sets world rotation as a Quaternion value.
---@field transform sg.Transform @
---@field up sg.Vector3 @Reads or aligns the object's up axis as a world direction.
sg.Transform = class()

-- Converts a world direction to local space. Position and scale do not affect it, and length is preserved. Distinguish this from Point and Vector inverse conversions, where zero scale can obstruct conversion.
---@param direction sg.Vector3 @World-space direction.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformDirection(direction) end

-- Converts a world direction to local space. Position and scale do not affect it, and length is preserved. Distinguish this from Point and Vector inverse conversions, where zero scale can obstruct conversion.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformDirection(x,y,z) end

-- Converts a world position to local space, accounting for rotation, scale, and position. It returns a calculated result without moving the object.
---@param position sg.Vector3 @World-space position.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformPoint(position) end

-- Converts a world position to local space, accounting for rotation, scale, and position. It returns a calculated result without moving the object.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformPoint(x,y,z) end

-- Converts a world displacement vector to local space, accounting for rotation and scale but not position. Scale can change vector length.
---@param vector sg.Vector3 @World-space displacement vector.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformVector(vector) end

-- Converts a world displacement vector to local space, accounting for rotation and scale but not position. Scale can change vector length.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in local space. It is a calculated result; it does not save input or create an object.
function sg.Transform:InverseTransformVector(x,y,z) end

-- Rotates so the forward axis faces the specified world position. worldPosition is a point in world space. worldUp is a hint for the up direction and defaults to world +Y. The resulting up axis can match that hint exactly only when it is perpendicular to forward. Avoid a target equal to the object's own position or an up vector parallel to forward.
---@param worldPosition sg.Vector3 @World position to look at.
---@param worldUp sg.Vector3 @Optional hint, defaulting to world up (0,1,0).
function sg.Transform:LookAt(worldPosition,worldUp) end

-- Rotates so the forward axis faces the specified world position. worldPosition is a point in world space. worldUp is a hint for the up direction and defaults to world +Y. The resulting up axis can match that hint exactly only when it is perpendicular to forward. Avoid a target equal to the object's own position or an up vector parallel to forward.
---@param worldPosition sg.Vector3 @World position to look at.
function sg.Transform:LookAt(worldPosition) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param eulers sg.Vector3 @Rotation in degrees about x/y/z axes.
---@param relativeTo sg.Space @Coordinate frame for the selected form; defaults to Self.
function sg.Transform:Rotate(eulers,relativeTo) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param eulers sg.Vector3 @Rotation in degrees about x/y/z axes.
function sg.Transform:Rotate(eulers) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param xAngle number @Form passing Euler rotation as three numbers.
---@param yAngle number @Form passing Euler rotation as three numbers.
---@param zAngle number @Form passing Euler rotation as three numbers.
---@param relativeTo sg.Space @Coordinate frame for the selected form; defaults to Self.
function sg.Transform:Rotate(xAngle,yAngle,zAngle,relativeTo) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param xAngle number @Form passing Euler rotation as three numbers.
---@param yAngle number @Form passing Euler rotation as three numbers.
---@param zAngle number @Form passing Euler rotation as three numbers.
function sg.Transform:Rotate(xAngle,yAngle,zAngle) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param axis sg.Vector3 @Nonzero rotation axis for the axis/angle form.
---@param angle number @Angle in degrees around the axis.
---@param relativeTo sg.Space @Coordinate frame for the selected form; defaults to Self.
function sg.Transform:Rotate(axis,angle,relativeTo) end

-- Applies a rotation in degrees to the current rotation. Supply an Euler vector or an axis and angle. Euler rotation is applied in z, x, y order. Space defaults to Self; World uses world axes. Distinguish this from setters for absolute eulerAngles or rotation.
---@param axis sg.Vector3 @Nonzero rotation axis for the axis/angle form.
---@param angle number @Angle in degrees around the axis.
function sg.Transform:Rotate(axis,angle) end

-- Rotates position and rotation together around a world point and axis. The angle rotates around a world axis passing through point. Unlike rotating in place, it changes both Transform position and rotation. Use a nonzero axis direction.
---@param point sg.Vector3 @World position through which the rotation axis passes.
---@param axis sg.Vector3 @Nonzero axis direction in world space.
---@param angle number @Rotation angle in degrees.
function sg.Transform:RotateAround(point,axis,angle) end

-- Converts a local direction to world space. Position and scale do not affect it, and length is preserved. Distinguish this from Point and Vector conversions, where zero scale can obstruct inverse conversion.
---@param direction sg.Vector3 @Local-space direction.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformDirection(direction) end

-- Converts a local direction to world space. Position and scale do not affect it, and length is preserved. Distinguish this from Point and Vector conversions, where zero scale can obstruct inverse conversion.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformDirection(x,y,z) end

-- Converts a local position to world space, accounting for rotation, scale, and position. It returns a calculated result without moving the object.
---@param position sg.Vector3 @Local-space position.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformPoint(position) end

-- Converts a local position to world space, accounting for rotation, scale, and position. It returns a calculated result without moving the object.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformPoint(x,y,z) end

-- Converts a local displacement vector to world space, accounting for rotation and scale but not position. Scale can change vector length.
---@param vector sg.Vector3 @Local-space displacement vector.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformVector(vector) end

-- Converts a local displacement vector to world space, accounting for rotation and scale but not position. Scale can change vector length.
---@param x number @Alternative form passing the same input as three components.
---@param y number @Alternative form passing the same input as three components.
---@param z number @Alternative form passing the same input as three components.
---@return sg.Vector3 @One Vector3 in world space. It is a calculated result; it does not save input or create an object.
function sg.Transform:TransformVector(x,y,z) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param translation sg.Vector3 @Displacement.
---@param relativeTo sg.Space @Reference Transform for this overload. Explicit nil uses world axes.
function sg.Transform:Translate(translation,relativeTo) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param translation sg.Vector3 @Displacement.
function sg.Transform:Translate(translation) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param x number @Alternative form passing displacement as three components.
---@param y number @Alternative form passing displacement as three components.
---@param z number @Alternative form passing displacement as three components.
---@param relativeTo sg.Space @Reference Transform for this overload. Explicit nil uses world axes.
function sg.Transform:Translate(x,y,z,relativeTo) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param x number @Alternative form passing displacement as three components.
---@param y number @Alternative form passing displacement as three components.
---@param z number @Alternative form passing displacement as three components.
function sg.Transform:Translate(x,y,z) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param translation sg.Vector3 @Displacement.
---@param relativeTo sg.Transform @Reference Transform for this overload. Explicit nil uses world axes.
function sg.Transform:Translate(translation,relativeTo) end

-- Moves the Transform by a displacement in the selected coordinate frame. The Space form defaults to Self when relativeTo is omitted and moves along the object's axes; Space.World uses world axes. The Vector3 is displacement, not a destination. For speed over time, multiply by elapsed time separately; this call applies one transformation.
---@param x number @Alternative form passing displacement as three components.
---@param y number @Alternative form passing displacement as three components.
---@param z number @Alternative form passing displacement as three components.
---@param relativeTo sg.Transform @Reference Transform for this overload. Explicit nil uses world axes.
function sg.Transform:Translate(x,y,z,relativeTo) end



-- Auto Generated VGF Lua File (Button)

---@class sg.UI.Button @This is a Lua reference to a Button component attached to a UIObject. It connects screen clicks to behavior and changes the interactable setting. Obtain the Button through a typed Inspector reference rather than creating it directly in Lua.
---@field gameEntity sg.GameEntity @
---@field interactable boolean @Reads or changes whether the Button is interactable.
---@field name string @
---@field onClick sg.Events.ButtonClickedEvent @Receives Button click notifications and connects them to game behavior.
---@field transform sg.Transform @
sg.UI.Button = class()



-- Auto Generated VGF Lua File (Image)

---@class sg.UI.Image @A UI Component that displays a Sprite. Add Image to a UIObject and connect it to the Script's exposed component.image field. Its input resource differs from RawImage , which displays a Texture directly.
---@field alphaHitTestMinimumThreshold number @Sets the minimum Sprite pixel alpha required to pass the raycast test.
---@field color sg.Color @Reads or changes the Image's display color and alpha.
---@field fillAmount number @Sets the displayed fill proportion of a Filled Image.
---@field fillCenter boolean @Controls whether the center area of a Sliced or Tiled Image is displayed.
---@field fillClockwise boolean @Controls whether radial filling proceeds clockwise.
---@field fillOrigin integer @Sets the origin index where filling begins for the current Fill Method.
---@field flexibleHeight number @Reads the flexibleHeight layout input.
---@field flexibleWidth number @Reads the flexibleWidth layout input.
---@field gameEntity sg.GameEntity @
---@field hasBorder boolean @Reads whether the currently displayed Sprite has a Border.
---@field layoutPriority integer @Reads the layoutPriority layout input.
---@field mainTexture sg.Texture @Reads the texture reference currently drawn by the Image.
---@field material sg.Material @Reads or assigns the Image's display Material.
---@field minHeight number @Reads the minHeight layout input.
---@field minWidth number @Reads the minWidth layout input.
---@field name string @
---@field overrideSprite sg.Sprite @Assigns a Sprite to display in preference to the base Sprite.
---@field pixelsPerUnit number @Reads the ratio of Sprite PPU to the Canvas Reference Pixels Per Unit.
---@field pixelsPerUnitMultiplier number @Adjusts the PPU multiplier used for Sliced and Tiled display.
---@field preferredHeight number @Reads the preferredHeight layout size.
---@field preferredWidth number @Reads the preferredWidth layout size.
---@field preserveAspect boolean @Controls whether a Simple Image preserves the Sprite's aspect ratio.
---@field raycastTarget boolean @Controls whether the Image is a target for Graphic raycasts.
---@field sprite sg.Sprite @Assigns the base Sprite used by the Image.
---@field transform sg.Transform @
---@field useSpriteMesh boolean @Controls whether a Simple Image uses the Sprite mesh.
sg.UI.Image = class()

-- Adjusts the Image RectTransform size to the displayed Sprite size. It divides the current active Sprite rect dimensions by Image pixelsPerUnit and assigns the result to sizeDelta, then sets Anchor Max equal to Anchor Min. It does not multiply by pixelsPerUnitMultiplier. Without a Sprite, it does not change the size. It does not change the source Texture resolution or import settings.
function sg.UI.Image:SetNativeSize() end



-- Auto Generated VGF Lua File (Joystick)

---@class sg.UI.Joystick @Receives left mouse-button or touch input on the Client screen. DefaultHandle provides handle movement and direction calculation. Use EventOnly to receive pointer Events and build the behavior yourself. See the creation menu and Guide title in the JoyStick Guide . The exact Lua type name is sg.UI.Joystick.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field inputEnabled boolean @Enables or disables Joystick input processing and direct value delivery.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field OnTouch sg.Events.Vector2Event @Receives current screen coordinates while the captured pointer is held.
---@field OnTouchDown sg.Events.Vector2Event @Receives screen coordinates when the Joystick captures new pointer input.
---@field OnTouchUp sg.Events.Vector2Event @Receives screen coordinates when the Joystick releases its captured pointer or clears input.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @
---@field position sg.Vector3 @
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.UI.Joystick = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.Joystick:CastByType(type) end

-- 
function sg.UI.Joystick:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.Joystick:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.Joystick:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.Joystick:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.Joystick:FindAll(name,type) end

-- 
function sg.UI.Joystick:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.Joystick:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.Joystick:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.UI.Joystick:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.UI.Joystick:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.UI.Joystick:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.Joystick:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.Joystick:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.Joystick:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.Joystick:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.Joystick:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.UI.Joystick:SetTransform(position,rotation) end

-- Delivers a value to the Joystick Vector2 binding of the D-padMove Action found by the Joystick. It does not create a new Action or binding. If input is disabled or that binding is absent, it returns without changing a value.
---@param value sg.Vector2 @Two-component input value to store in the binding. It is not automatically converted from screen coordinates.
function sg.UI.Joystick:SetVector2Value(value) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.Joystick:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.UI.Joystick:Translate(delta) end



-- Auto Generated VGF Lua File (RawImage)

---@class sg.UI.RawImage @This UI component displays a Texture directly. After adding Raw Image to a UIObject, pass typeof(sg.UI.RawImage) to GetComponentByType to receive success and the component reference. Use uvRect to show only part of the image, and color to adjust its display color.
---@field color sg.Color @Reads or changes the RawImage display color and alpha.
---@field gameEntity sg.GameEntity @
---@field mainTexture sg.Texture @Reads the texture used to draw the RawImage.
---@field name string @
---@field texture sg.Texture @Reads or connects the texture displayed by RawImage.
---@field transform sg.Transform @
---@field uvRect sg.Rect @Reads or sets the UV rectangle shown from the texture.
sg.UI.RawImage = class()

-- Adjusts the RawImage UI size to match its connected texture. This does not change the texture resolution or reimport the asset. It adjusts the current Graphic's RectTransform size.
function sg.UI.RawImage:SetNativeSize() end



-- Auto Generated VGF Lua File (ScreenCanvas)

---@class sg.UI.ScreenCanvas @This Canvas object contains screen UI. Prepare a Custom Canvas with the ScreenCanvas creation Guide and use UIEntity's anchor, size, and position APIs alongside it.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @
---@field pixelRect sg.Rect @Reads the Canvas rendering rectangle.
---@field planeDistance number @Reads the Canvas plane distance relative to its camera.
---@field position sg.Vector3 @
---@field raycastEnabled boolean @Enables or disables GraphicRaycaster input testing on a Custom Canvas.
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field renderingDisplaySize sg.Vector2 @Reads the Canvas display size for the selected rendering mode and display.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.UI.ScreenCanvas = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.ScreenCanvas:CastByType(type) end

-- A Custom ScreenCanvas proceeds through the owning UIService check and removal queue of UIEntity.Destroy . A system-managed Main or Anchored Canvas returns immediately from this method without requesting removal.
function sg.UI.ScreenCanvas:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.ScreenCanvas:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.ScreenCanvas:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.ScreenCanvas:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.ScreenCanvas:FindAll(name,type) end

-- 
function sg.UI.ScreenCanvas:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.ScreenCanvas:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.ScreenCanvas:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.UI.ScreenCanvas:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.UI.ScreenCanvas:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.UI.ScreenCanvas:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.ScreenCanvas:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.ScreenCanvas:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.ScreenCanvas:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.ScreenCanvas:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.ScreenCanvas:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.UI.ScreenCanvas:SetTransform(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.ScreenCanvas:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.UI.ScreenCanvas:Translate(delta) end



-- Auto Generated VGF Lua File (ScrollRect)

---@class sg.UI.ScrollRect @These are the public settings of a component that scrolls Content inside a Viewport. Add Scroll Rect to a UIObject and obtain it with GetComponentByType . Adding the component alone does not automatically configure a Viewport, Content, mask, or displayed list.
---@field gameEntity sg.GameEntity @
---@field horizontal boolean @Reads or changes whether horizontal scrolling is allowed.
---@field name string @
---@field onValueChanged sg.Events.ScrollRectEvent @Delivers the Vector2 scroll position.
---@field transform sg.Transform @
---@field velocity sg.Vector2 @Reads or sets the Content's current movement velocity.
---@field vertical boolean @Reads or changes whether vertical scrolling is allowed.
sg.UI.ScrollRect = class()



-- Auto Generated VGF Lua File (Slider)

---@class sg.UI.Slider @This component reference reads and changes the range and current value of a Slider on a UIObject. Obtain it through a typed Inspector variable. You can use the prepared Progress_Bar gauge structure, but connect game data and the child numeric text separately.
---@field gameEntity sg.GameEntity @
---@field maxValue number @Reads or sets the maximum of the Slider value range.
---@field minValue number @Reads or sets the minimum of the Slider value range.
---@field name string @
---@field normalizedValue number @Reads or sets the current Slider value as a ratio from 0 to 1.
---@field onValueChanged sg.Events.SliderEvent @Receives a number when the Slider's actual value changes.
---@field transform sg.Transform @
---@field value number @Reads or sets the current value within the Slider's actual range.
---@field wholeNumbers boolean @Reads or sets whether Slider values are restricted to whole numbers.
sg.UI.Slider = class()

-- Updates the Slider value without a value-change notification. It is not a separate store that ignores the range or whole-number restriction; it updates the same Slider without notifying. Read the applied number from value.
---@param input number @The new number in the actual range, not a normalized ratio.
function sg.UI.Slider:SetValueWithoutNotify(input) end



-- Auto Generated VGF Lua File (TargetTracker)

---@class sg.UI.TargetTracker @Updates the position and transparency of screen UI so it follows a world target. Follow the TargetTracker Guide for creation and screen layout. Call this API on a Scene Tracker reference from a ClientScript.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @
---@field position sg.Vector3 @
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @
---@field syncWithTarget boolean @Configures synchronization that hides or removes the Tracker according to an ordinary target's state.
---@field tags string[] @
---@field up sg.Vector3 @
sg.UI.TargetTracker = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.TargetTracker:CastByType(type) end

-- 
function sg.UI.TargetTracker:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.TargetTracker:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.TargetTracker:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.TargetTracker:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.TargetTracker:FindAll(name,type) end

-- 
function sg.UI.TargetTracker:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.TargetTracker:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.TargetTracker:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.UI.TargetTracker:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.UI.TargetTracker:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.UI.TargetTracker:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.TargetTracker:SetActive(active) end

-- This height is added to the target's reference position in world Y. Zero uses the reference position, positive values move upward, and negative values move downward. The method does not clamp the value or convert it to screen pixels before storing it.
---@param anchorHeight number @Height to add in world Y.
function sg.UI.TargetTracker:SetAnchorHeight(anchorHeight) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.TargetTracker:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.TargetTracker:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.TargetTracker:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.TargetTracker:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- These X/Y pixel values are added after the world reference point is projected into screen coordinates. They differ from Anchor Height's world units. (0, 0) adds no offset, and negative values can also be used unchanged.
---@param screenOffset sg.Vector2 @Screen X/Y pixel values added after projection.
function sg.UI.TargetTracker:SetScreenOffset(screenOffset) end

-- Changes the WorldEntity reference used to calculate the screen position. The call does not move the target's position or make the Tracker a child of the target in the Hierarchy. If a Character is specified, it uses ModelRoot as the display-position reference when possible.
---@param target sg.WorldEntity @Reference to a valid world target in the Scene.
function sg.UI.TargetTracker:SetTargetObject(target) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.UI.TargetTracker:SetTransform(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.TargetTracker:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.UI.TargetTracker:Translate(delta) end



-- Auto Generated VGF Lua File (Toggle)

---@class sg.UI.Toggle @This component reference reads and changes the selection state of a Toggle attached to a UIObject. Pass typeof(sg.UI.Toggle) to UIObject.GetComponentByType to receive two values: success and the component. Merely renaming a UIObject to Toggle does not add the component.
---@field gameEntity sg.GameEntity @
---@field interactable boolean @Reads or changes whether the Toggle is interactable.
---@field isOn boolean @Reads or sets whether the Toggle is selected.
---@field name string @
---@field onValueChanged sg.Events.ToggleEvent @Receives a boolean when the Toggle selection state changes.
---@field transform sg.Transform @
sg.UI.Toggle = class()

-- Sets the Toggle selection state without a change notification. isOn changes, but onValueChanged is not notified. Use this when matching an initial screen state to game data while distinguishing additional processing driven by notifications.
---@param value boolean @The new selection state.
function sg.UI.Toggle:SetIsOnWithoutNotify(value) end



-- Auto Generated VGF Lua File (UiBehaviour)

---@class sg.UI.UiBehaviour @UiBehaviour is a common base type for UI Components such as Button, Image, and Slider. Do not create it directly from Lua or add it in the Editor under this name; use a reference to a concrete Component.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field transform sg.Transform @
sg.UI.UiBehaviour = class()



-- Auto Generated VGF Lua File (UIEntity)

---@class sg.UI.UIEntity @This is the shared type for screen UI objects. Use the creation workflow for UIObject and similar objects instead of creating UIEntity itself. A UIEntity Inspector reference in Lua lets you connect various concrete UI objects to the shared layout API.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @Set the 2D position of the UI rectangle pivot relative to the anchor reference point.
---@field anchoredPosition3D sg.Vector3 @Read and set the 3D position of the pivot relative to the anchors.
---@field anchorMax sg.Vector2 @Set the normalized position of the upper-right corner anchor in the parent rectangle.
---@field anchorMin sg.Vector2 @Set the normalized position of the lower-left corner anchor in the parent rectangle.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @Read and set world rotation as Euler angles in degrees.
---@field forward sg.Vector3 @Read the UI object’s world forward direction or rotate it to face that direction.
---@field layer string @
---@field localEulerAngles sg.Vector3 @Read and set parent-relative rotation as Euler angles in degrees.
---@field localPosition sg.Vector3 @Read and set the 3D anchor-relative position through localPosition.
---@field localRotation sg.Quaternion @Read and set parent-relative rotation.
---@field localScale sg.Vector3 @Read and set parent-relative scale.
---@field lossyScale sg.Vector3 @Read the world scale after applying the parent hierarchy.
---@field name string @
---@field offsetMax sg.Vector2 @Set the offset between the upper-right corner and its anchor.
---@field offsetMin sg.Vector2 @Set the offset between the lower-left corner and its anchor.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @Set the pivot used for rotation and anchor-relative positioning within the UI rectangle.
---@field position sg.Vector3 @Read and set the UI rectangle’s world position.
---@field rect sg.Rect @Read the calculated UI rectangle as a local-space Rect value.
---@field rectTransform sg.RectTransform @Get the RectTransform component reference connected to UIEntity.
---@field right sg.Vector3 @Read the UI object’s world right direction or rotate it to face that direction.
---@field rotation sg.Quaternion @Read and set world rotation.
---@field sizeDelta sg.Vector2 @Set the UI rectangle’s size difference relative to the distance between its anchors.
---@field tags string[] @
---@field up sg.Vector3 @Read the UI object’s world up direction or rotate it to face that direction.
sg.UI.UIEntity = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIEntity:CastByType(type) end

-- Request removal from UIEntity’s owning UIService. The service checks that the entity belongs to the current UIService, that runtime removal is allowed, and that it is neither a system-managed ScreenCanvas nor already pending removal.
function sg.UI.UIEntity:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.UIEntity:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.UIEntity:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.UIEntity:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.UIEntity:FindAll(name,type) end

-- Use this when you need to read a calculated rect value in the same execution flow after changing size and anchors. It updates RectTransform’s internal calculations; it does not wait for screen rendering or every UI operation to finish.
function sg.UI.UIEntity:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.UIEntity:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.UIEntity:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.UI.UIEntity:HasTag(tag) end

-- This converts a direction according to rotation, without position offsets or scale. It does not automatically normalize the input to a unit direction.
---@param direction sg.Vector3 @World direction
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:InverseTransformDirection(direction) end

-- This point conversion includes position, rotation, and scale. The local origin is the RectTransform pivot origin; do not transform anchoredPosition itself again as though it were a local point.
---@param position sg.Vector3 @World point
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:InverseTransformPoint(position) end

-- This vector conversion applies rotation and scale without adding a position offset. If the direction length must remain unchanged, distinguish this from the TransformDirection family.
---@param vector sg.Vector3 @World vector
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:InverseTransformVector(vector) end

-- The input is a world point, not a direction vector or UI screen coordinate. This API has no continuous camera-follow behavior; after a single call, it does not automatically turn again when the target moves.
---@param targetPosition sg.Vector3 @World position to face
function sg.UI.UIEntity:LookAt(targetPosition) end

-- Apply an incremental rotation relative to the current rotation. Distinguish this from eulerAngles/localEulerAngles properties, which set a target rotation. UIEntity has no overload that accepts an additional Space argument.
---@param eulerAngles sg.Vector3 @Euler rotation increment in degrees
function sg.UI.UIEntity:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.UIEntity:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.UIEntity:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.UIEntity:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.UIEntity:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.UIEntity:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- This does not take a combination of anchor-relative position and Euler angles. It does not change size or anchors.
---@param position sg.Vector3 @World position to set
---@param rotation sg.Quaternion @World rotation to set
function sg.UI.UIEntity:SetTransform(position,rotation) end

-- This converts a direction according to rotation, without position offsets or scale. It does not automatically normalize the input to a unit direction.
---@param direction sg.Vector3 @Local direction
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:TransformDirection(direction) end

-- This point conversion includes position, rotation, and scale. The local origin is the RectTransform pivot origin; do not transform anchoredPosition itself again as though it were a local point.
---@param position sg.Vector3 @Local point
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:TransformPoint(position) end

-- This vector conversion applies rotation and scale without adding a position offset. If the direction length must remain unchanged, distinguish this from the TransformDirection family.
---@param vector sg.Vector3 @Local vector
---@return sg.Vector3 @A Vector3 conversion result. If RectTransform is not connected, an error is logged once and (0,0,0) is returned. A valid conversion can also produce a zero vector, so do not treat that value as a success flag.
function sg.UI.UIEntity:TransformVector(vector) end

-- This UIEntity method moves in world space. Distinguish it from movement along the rotated local axes or anchor-relative screen-pixel movement.
---@param delta sg.Vector3 @World-space displacement
function sg.UI.UIEntity:Translate(delta) end



-- Auto Generated VGF Lua File (UIEntityContainer)

---@class sg.UI.UIEntityContainer @UIEntityContainer is a Container for organizing UI Entity hierarchies in the Editor. Despite its name, it is not a collection for inserting and retrieving items like a Lua table. Check each child's actual type and features in that Entity's contract.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @
---@field position sg.Vector3 @
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.UI.UIEntityContainer = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIEntityContainer:CastByType(type) end

-- 
function sg.UI.UIEntityContainer:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.UIEntityContainer:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.UIEntityContainer:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.UIEntityContainer:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.UIEntityContainer:FindAll(name,type) end

-- 
function sg.UI.UIEntityContainer:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.UIEntityContainer:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.UIEntityContainer:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.UI.UIEntityContainer:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.UI.UIEntityContainer:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.UI.UIEntityContainer:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.UIEntityContainer:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.UIEntityContainer:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.UIEntityContainer:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.UIEntityContainer:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.UIEntityContainer:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.UI.UIEntityContainer:SetTransform(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIEntityContainer:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.UI.UIEntityContainer:Translate(delta) end



-- Auto Generated VGF Lua File (UIObject)

---@class sg.UI.UIObject @An object that makes up the screen UI. Create it using the UIObject creation guide , and use components such as Image, Text, and Button to configure its appearance and behavior. Creating an empty UIObject alone does not automatically create an image or text.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field draggable boolean @Allows the UIObject to initiate a drag.
---@field dropTarget boolean @Allows the UIObject to receive a drop.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field OnDragBegin sg.Events.UIObjectEvent @Observe or update the display when dragging actually begins.
---@field OnDragEnd sg.Events.UIObjectDragEndEvent @Handle a drag that ended in a drop or cancellation.
---@field OnDragPrepare sg.Events.UIObjectEvent @Perform preparation immediately before dragging begins.
---@field OnDropAccepted sg.Events.UIObjectDropEvent @Read the transferred value and source at the drop target.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @
---@field position sg.Vector3 @
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @
---@field tags string[] @
---@field up sg.Vector3 @
sg.UI.UIObject = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIObject:CastByType(type) end

-- 
function sg.UI.UIObject:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.UI.UIObject:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.UI.UIObject:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.UI.UIObject:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.UI.UIObject:FindAll(name,type) end

-- 
function sg.UI.UIObject:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.UI.UIObject:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.UI.UIObject:GetChildren() end

-- Searches components attached directly to the same object as the UIObject. Components on child objects are not included. Returns the first matching component.
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIObject:GetComponentByType(type) end

-- Searches this object first, then traverses its Entity children recursively. Despite Children in the name, this object is included. Returns the first matching component.
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIObject:GetComponentInChildrenByType(type) end

-- Searches components attached directly to the same object as the UIObject. Components on child objects are not included. Returns all components available through this lookup.
---@generic T
---@param type T @
---@return boolean, T[] @
function sg.UI.UIObject:GetComponentsByType(type) end

-- Searches this object first, then traverses its Entity children recursively. Despite Children in the name, this object is included. Returns all components available through this lookup.
---@generic T
---@param type T @
---@return boolean, T[] @
function sg.UI.UIObject:GetComponentsInChildrenByType(type) end

-- 
---@param tag string @
---@return boolean @
function sg.UI.UIObject:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.UI.UIObject:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.UI.UIObject:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.UI.UIObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.UI.UIObject:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.UI.UIObject:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.UI.UIObject:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.UI.UIObject:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.UI.UIObject:SetTransform(position,rotation) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.UI.UIObject:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.UI.UIObject:Translate(delta) end



-- Auto Generated VGF Lua File (UIService)

---@class sg.UIService @This Service manages the current Game's Client UI. Get its reference through this.serviceApi.uiService . Use its search and creation methods instead of constructing UIService or searching for UI through World.
---@field anchoredCanvas sg.UI.ScreenCanvas @Reads the current UIService's Anchored ScreenCanvas.
---@field dragDummy sg.UI.UIObject @Reads the display UIObject for the current UI drag.
---@field draggingObject sg.UI.UIObject @Reads the Source UIObject that is actually being dragged.
---@field dragPayload table @Stores and reads the Lua table carried by the current UI drag.
---@field isDragging boolean @Reads whether UI drag is actually in the Dragging state.
---@field mainCanvas sg.UI.ScreenCanvas @Reads the Main ScreenCanvas used as the default parent for UI creation.
---@field scaleFactor number @Reads the current scale of the UIService root Canvas.
sg.UIService = class()

-- Ends the current session with the Cancel reason and cleans up its display object, data, and session state. If dragging is active, it notifies the Source with OnDragEnd(Cancel) and also notifies the current drop target of cancellation if one exists. It does not call OnDropAccepted .
function sg.UIService:CancelDrag() end

-- Releases the Service's table reference held in the current dragPayload and sets it to nil. It does not cancel the drag or remove its Source or display object. Use CancelDrag to end an active drag itself.
function sg.UIService:ClearDragPayload() end

-- Requests Destroy on an object registered through RegisterDragDummy and clears its registration reference. If no object is registered, the call finishes without action. This differs from cancelling the current drag.
function sg.UIService:DestroyDragDummy() end

-- Finds an Entity registered in the current UIService by name or path. It does not search World objects with the same name. If names can be duplicated, do not assume a single result is the object you intended; use a distinct path or type condition.
---@param query string @Exact name or path from the UI tree root
---@return sg.Entity @Returns one matching Entity reference. Returns nil if none is found or an invalid type is supplied. With a type argument, only results of that type are considered.
function sg.UIService:Find(query) end

-- Finds an Entity registered in the current UIService by name or path. It does not search World objects with the same name. If names can be duplicated, do not assume a single result is the object you intended; use a distinct path or type condition.
---@generic T
---@param query string @Exact name or path from the UI tree root
---@param type T @Public Entity type, such as typeof(sg.UI.UIObject)
---@return T @Returns one matching Entity reference. Returns nil if none is found or an invalid type is supplied. With a type argument, only results of that type are considered.
function sg.UIService:Find(query,type) end

-- Finds Entities with a matching name in the current UIService. Use Find when you need one object; use FindAll to inspect multiple UI objects with the same name. Unlike Find's path query, this method searches by name only.
---@param name string @Exact name without a slash
---@return sg.Entity[] @Returns a new Lua array of matching references. Indices start at 1, and no matches produce an empty array. A path string or invalid type condition also produces an empty array. Do not assume result order matches screen display or creation order.
function sg.UIService:FindAll(name) end

-- Finds Entities with a matching name in the current UIService. Use Find when you need one object; use FindAll to inspect multiple UI objects with the same name. Unlike Find's path query, this method searches by name only.
---@generic T
---@param name string @Exact name without a slash
---@param type T @Entity type that limits the results
---@return T[] @Returns a new Lua array of matching references. Indices start at 1, and no matches produce an empty array. A path string or invalid type condition also produces an empty array. Do not assume result order matches screen display or creation order.
function sg.UIService:FindAll(name,type) end

-- Performs a UI input hit test at a screen position and returns the first UIEntity interpreted from the results. It checks active GraphicRaycasters under the current UIService's Main and Anchored Canvases. This differs from finding World physics Colliders.
---@param screenPosition sg.Vector2 @Screen pixel x and y with the origin at the lower left
---@return sg.UI.UIEntity @Returns the UIEntity found in the hit test or nil. It also returns nil if EventSystem is absent, the default Canvases are not ready, or no UIEntity can be found from the hits.
function sg.UIService:GetTopUIAtScreenPoint(screenPosition) end

-- Clones a prepared UIEntity. This API can be called only on the Client, and the resulting UIEntity is added to the UI path managed by UIService.
---@param source sg.UI.UIEntity @UIEntity reference to clone
---@return sg.UI.UIEntity @Returns the created UIEntity. It may be nil if creation fails, so check the result before use.
function sg.UIService:Instantiate(source) end

-- Registers an existing UIObject as the visual object used during dragging. Registration does not clone the object or start a drag. If no object is registered, starting a drag clones the Source to create the visual object.
---@param dragDummy sg.UI.UIObject @A visual object that belongs to the same UIService and has a RectTransform
---@return boolean @Returns true when registered. Returns false if the argument is nil or belongs to another workspace or has an invalid configuration. Registering the same object again also returns true. Successful registration does not mean that a drag session has been created.
function sg.UIService:RegisterDragDummy(dragDummy) end

-- Calculates a Ray through screen pixel x and y using the UI camera. The pixel origin is at the lower left, and the Ray starts on the UI camera near plane. The Vector3 z component is ignored.
---@param screenPosition sg.Vector3 @Vector3 containing screen pixel x and y; z is ignored
---@return sg.Ray @Ray with an origin on the UI camera near plane and a direction in world space.
function sg.UIService:ScreenPointToRay(screenPosition) end

-- Converts screen pixel x and y to x and y normalized against the UI camera. Both spaces have their origin at the lower left, while the upper right of the Viewport is (1, 1). z is depth from the camera in world units.
---@param position sg.Vector3 @Vector3 containing screen pixel x and y and depth z
---@return sg.Vector3 @Vector3 containing normalized Viewport x and y and depth z.
function sg.UIService:ScreenToViewportPoint(position) end

-- Calculates a world position from screen pixel x and y and depth z from the UI camera. The pixel origin is at the lower left. The same pixel position can produce different world points at different depths.
---@param position sg.Vector3 @Vector3 containing screen pixel x and y and world-unit depth z
---@return sg.Vector3 @Vector3 world coordinates corresponding to the given screen position and depth.
function sg.UIService:ScreenToWorldPoint(position) end

-- Returns a Ray through normalized Viewport x and y. It starts on the UI camera near plane and has a world-space direction. The input Vector3 z component is unused.
---@param viewportPosition sg.Vector3 @Vector3 containing normalized Viewport x and y; z is ignored
---@return sg.Ray @Ray with an origin on the UI camera near plane and a direction in world space.
function sg.UIService:ViewportPointToRay(viewportPosition) end

-- Converts a position normalized against the camera to screen pixels. Input x and y of (0.5, 0.5) mean the center of the camera Viewport. Returned x and y are pixels with the origin at the lower left.
---@param position sg.Vector3 @Vector3 containing normalized Viewport x and y and depth z
---@return sg.Vector3 @Vector3 containing screen pixel x and y and world-unit depth z.
function sg.UIService:ViewportToScreenPoint(position) end

-- Calculates a world position from normalized x and y and depth z from the UI camera. For x and y, (0, 0) is the lower left and (1, 1) the upper right. z specifies the result's depth in world units.
---@param position sg.Vector3 @Vector3 containing normalized x and y and world-unit depth z
---@return sg.Vector3 @Vector3 world coordinates corresponding to the specified position and depth.
function sg.UIService:ViewportToWorldPoint(position) end

-- Converts world coordinates to screen coordinates as seen by the UI camera. Screen x and y are pixels with the origin at the lower left. Returned z is world-unit depth from the UI camera.
---@param position sg.Vector3 @Vector3 position in world space
---@return sg.Vector3 @Vector3 with screen pixel x and y and world-unit depth z from the camera.
function sg.UIService:WorldToScreenPoint(position) end

-- Converts a world position to Viewport coordinates using the UI camera. The lower left of the screen maps to (0, 0), and the upper right maps to (1, 1). z is depth from the UI camera, not a normalized value.
---@param position sg.Vector3 @Vector3 position in world space
---@return sg.Vector3 @Vector3 with x and y normalized against the camera and world-unit depth z.
function sg.UIService:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (VTween)

---@class sg.VTween @This component interpolates between two values configured in the Inspector over time. It can target position, local position, rotation, local rotation, local scale, or the Image color of the same object. This page uses LocalMove on a UIObject.
---@field gameEntity sg.GameEntity @Reads the object that owns the component.
---@field name string @Reads the owner's name.
---@field OnTweenComplete sg.Events.TweenEvent @Receives a notification after a non-looping Tween applies its end value.
---@field OnTweenStart sg.Events.TweenEvent @Receives a notification when the first Tween update begins after the delay.
sg.VTween = class()

-- Replays the Tween from its configured delay and starting value.
function sg.VTween:Play() end

-- Stops Tween playback and preserves the currently applied value.
function sg.VTween:Stop() end



-- Auto Generated VGF Lua File (World)

---@class sg.World @Use this object to find and create world Entities in the current Game. In a LuaScript, obtain it through this.serviceApi.world inside an execution function. It is neither a particular WorldObject's position or rotation nor an Entity type to construct directly.
sg.World = class()

-- Finds an Entity registered in the current World by name or by a path from the World root. Names are compared exactly with case sensitivity. If several Entities share a name, do not treat the selection order as one object's fixed identity. Use FindAll to handle all matches or a path to select one in a particular structure.
---@param query string @Exact name or World root-relative path separated by / .
---@return sg.Entity @One matching Entity or nil. Returns nil when nothing matches, the query is invalid, or the filter is not an Entity type. Entities pending destruction are excluded from usable search results. Check nil before using the Entity API.
function sg.World:Find(query) end

-- Finds an Entity registered in the current World by name or by a path from the World root. Names are compared exactly with case sensitivity. If several Entities share a name, do not treat the selection order as one object's fixed identity. Use FindAll to handle all matches or a path to select one in a particular structure.
---@generic T
---@param query string @Exact name or World root-relative path separated by / .
---@param type T @Public type inheriting Entity; searches that type and descendants.
---@return T @One matching Entity or nil. Returns nil when nothing matches, the query is invalid, or the filter is not an Entity type. Entities pending destruction are excluded from usable search results. Check nil before using the Entity API.
function sg.World:Find(query,type) end

-- Collects all registered Entities in the current World whose exact names match, with case sensitivity. Use it to handle several targets. Use Find to locate one at a particular path.
---@param name string @Exact name without / .
---@return sg.Entity[] @A Lua array of Entity references indexed from 1. With no matches, a path instead of a name, or an invalid Entity type, it returns an empty array. Do not test only for nil to detect no results.
function sg.World:FindAll(name) end

-- Collects all registered Entities in the current World whose exact names match, with case sensitivity. Use it to handle several targets. Use Find to locate one at a particular path.
---@generic T
---@param name string @Exact name without / .
---@param type T @Public type inheriting Entity.
---@return T[] @A Lua array of Entity references indexed from 1. With no matches, a path instead of a name, or an invalid Entity type, it returns an empty array. Do not test only for nil to detect no results.
function sg.World:FindAll(name,type) end

-- Clones a WorldEntity source and adds the clone to the current World's creation and registration flow. Use this method when you need to inspect and use the result immediately. To handle completion separately, use InstantiateAsync .
---@param source sg.WorldEntity @Source reference that permits runtime creation
---@param position sg.Vector3 @Creation position
---@param rotation sg.Quaternion @Creation rotation
---@return sg.WorldEntity @Returns the created WorldEntity. It can return nil if the source is missing, runtime creation is prohibited, or source cloning or registration fails. Check the result before using it.
function sg.World:Instantiate(source,position,rotation) end

-- Requests clone preparation and World registration for a WorldEntity that permits runtime creation. It returns a request object instead of an immediately created Entity. After completion, check whether the request succeeded before using request.result .
---@param source sg.WorldEntity @Source that permits runtime creation
---@param position sg.Vector3 @Creation position
---@param rotation sg.Quaternion @Creation rotation
---@return sg.WorldInstantiateRequest @Returns a WorldInstantiateRequest . Do not use result as an Entity immediately after creating the request. If you omit the callback, check isDone and isSuccess at a later execution point. Do not busy loop with a while loop in the same frame while waiting for completion.
function sg.World:InstantiateAsync(source,position,rotation) end

-- Requests clone preparation and World registration for a WorldEntity that permits runtime creation. It returns a request object instead of an immediately created Entity. After completion, check whether the request succeeded before using request.result .
---@param source sg.WorldEntity @Source that permits runtime creation
---@param position sg.Vector3 @Creation position
---@param rotation sg.Quaternion @Creation rotation
---@param callback function @Required fourth argument only in the second form. Receives one completed WorldInstantiateRequest.
---@return sg.WorldInstantiateRequest @Returns a WorldInstantiateRequest . Do not use result as an Entity immediately after creating the request. If you omit the callback, check isDone and isSuccess at a later execution point. Do not busy loop with a while loop in the same frame while waiting for completion.
function sg.World:InstantiateAsync(source,position,rotation,callback) end



-- Auto Generated VGF Lua File (WorldCanvas)

---@class sg.WorldCanvas @A Canvas object that places UI in world space. Create it following the WorldCanvas creation guide ; its Canvas uses World Space rendering.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @Sets the two-dimensional position of the UI rectangle pivot relative to the anchor reference point.
---@field anchoredPosition3D sg.Vector3 @Reads and sets the three-dimensional position of the pivot relative to the anchor.
---@field anchorMax sg.Vector2 @Sets the normalized position of the top-right corner anchor in the parent rectangle.
---@field anchorMin sg.Vector2 @Sets the normalized position of the bottom-left corner anchor in the parent rectangle.
---@field billboardEnabled boolean @Enables billboard rotation toward the current Client GameCamera.
---@field billboardMode sg.WorldCanvasBillboardMode @Selects full-direction or Y-axis-limited billboard rotation.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field isWorldSpace boolean @Confirms that WorldCanvas is a world-space Canvas type.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @Sets the offset between the top-right corner and its anchor.
---@field offsetMin sg.Vector2 @Sets the offset between the bottom-left corner and its anchor.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @Sets the pivot used for rotation and anchor-relative positioning within the UI rectangle.
---@field pixelRect sg.Rect @Reads the rendering rectangle reported by WorldCanvas.
---@field planeDistance number @Reads the underlying Canvas planeDistance value.
---@field position sg.Vector3 @
---@field raycastEnabled boolean @Sets GraphicRaycaster input testing on WorldCanvas.
---@field rect sg.Rect @Reads the calculated UI rectangle as a Rect value in local space.
---@field renderingDisplaySize sg.Vector2 @Reads the size based on rendering mode and target display.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @Sets the size difference of the UI rectangle relative to the distance between anchors.
---@field tags string[] @
---@field up sg.Vector3 @
sg.WorldCanvas = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldCanvas:CastByType(type) end

-- 
function sg.WorldCanvas:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.WorldCanvas:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.WorldCanvas:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.WorldCanvas:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.WorldCanvas:FindAll(name,type) end

-- Use this when you want to read the calculated rect value in the same execution flow after changing the size and anchors. It updates RectTransform's internal calculations; it does not wait for screen rendering or all UI operations to finish.
function sg.WorldCanvas:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.WorldCanvas:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.WorldCanvas:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.WorldCanvas:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.WorldCanvas:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.WorldCanvas:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.WorldCanvas:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.WorldCanvas:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.WorldCanvas:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.WorldCanvas:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.WorldCanvas:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.WorldCanvas:SetTransform(position,rotation) end

-- 
function sg.WorldCanvas:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldCanvas:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.WorldCanvas:Translate(delta) end



-- Auto Generated VGF Lua File (WorldEntity)

---@class sg.WorldEntity @An abstract type for working with world objects in common. Rather than creating WorldEntity itself, follow the creation procedure for a concrete type such as WorldObject .
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.WorldEntity = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldEntity:CastByType(type) end

-- Requests removal from the object's management domain. If you merely want to hide an object and use it again, distinguish Entity.SetActive from a removal request.
function sg.WorldEntity:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.WorldEntity:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.WorldEntity:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.WorldEntity:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.WorldEntity:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.WorldEntity:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.WorldEntity:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.WorldEntity:HasTag(tag) end

-- Applies inverse rotation but not position or scale. Use it to interpret a world direction relative to the object's axes.
---@param direction sg.Vector3 @A direction in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:InverseTransformDirection(direction) end

-- Use it to calculate where another world point lies relative to this object's origin.
---@param position sg.Vector3 @A point in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:InverseTransformPoint(position) end

-- Applies inverse rotation and scale without adding or subtracting the object's position.
---@param vector sg.Vector3 @A vector in world space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to local space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:InverseTransformVector(vector) end

-- Rotates the object so its forward direction points at the specified world position.
---@param targetPosition sg.Vector3 @World position to look toward. Use a point that does not coincide with the object itself.
function sg.WorldEntity:LookAt(targetPosition) end

-- Adds Euler rotation around local axes to the current rotation.
---@param eulerAngles sg.Vector3 @Euler rotation amount to add around local axes, in degrees.
function sg.WorldEntity:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.WorldEntity:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.WorldEntity:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.WorldEntity:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.WorldEntity:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.WorldEntity:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets world position and Quaternion rotation together.
---@param position sg.Vector3 @World position to set.
---@param rotation sg.Quaternion @World rotation to set.
function sg.WorldEntity:SetTransform(position,rotation) end

-- Requests a forced update of the current synchronization module. The concrete type must support spatial changes, and the network layer and synchronization module must be ready. It does not process local-only layers; if the module is absent, it warns and stops.
function sg.WorldEntity:SyncTransform() end

-- Reflects rotation but not position or scale. Choose it when using an object's facing direction in world space.
---@param direction sg.Vector3 @A direction in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:TransformDirection(direction) end

-- Reflects the object's position, rotation, and scale, so use it to calculate a specific point on an object in world coordinates.
---@param position sg.Vector3 @A point in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:TransformPoint(position) end

-- Reflects rotation and scale but does not add the object's position. Use it when the object's scale should also affect the vector's length.
---@param vector sg.Vector3 @A vector in local space. Pass one Vector3 value.
---@return sg.Vector3 @A Vector3 converted to world space. This call does not change the source object's Transform or the input Vector3. With valid input, it does not return a bool or nil to indicate success. The target's Transform must be valid; no default return value is guaranteed when continuing to call through a reference to a destroyed object.
function sg.WorldEntity:TransformVector(vector) end

-- Moves the object by a displacement in world coordinates.
---@param delta sg.Vector3 @Displacement in world coordinates.
function sg.WorldEntity:Translate(delta) end



-- Auto Generated VGF Lua File (WorldEntityContainer)

---@class sg.WorldEntityContainer @WorldEntityContainer is a Container for organizing World Entity hierarchies in the Editor. Despite its name, it is not a collection for inserting and retrieving items like a Lua table. Check each child's actual type and features in that Entity's contract.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.WorldEntityContainer = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldEntityContainer:CastByType(type) end

-- 
function sg.WorldEntityContainer:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.WorldEntityContainer:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.WorldEntityContainer:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.WorldEntityContainer:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.WorldEntityContainer:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.WorldEntityContainer:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.WorldEntityContainer:GetChildren() end

-- 
---@param tag string @
---@return boolean @
function sg.WorldEntityContainer:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.WorldEntityContainer:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.WorldEntityContainer:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.WorldEntityContainer:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.WorldEntityContainer:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.WorldEntityContainer:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.WorldEntityContainer:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.WorldEntityContainer:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.WorldEntityContainer:SetTransform(position,rotation) end

-- 
function sg.WorldEntityContainer:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldEntityContainer:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.WorldEntityContainer:Translate(delta) end



-- Auto Generated VGF Lua File (WorldInstantiateRequest)

---@class sg.WorldInstantiateRequest @A request object returned by World.InstantiateAsync and passed to its callback. It is not the created Entity itself. Read it to distinguish pending, successful completion, and failed completion.
---@field errorMessage string @Failure reason; empty initially and on success.
---@field isDone boolean @Whether it completed with either success or failure.
---@field isSuccess boolean @Whether it completed successfully.
---@field result sg.GameEntity @The successful result; nil before completion or on failure.
sg.WorldInstantiateRequest = class()



-- Auto Generated VGF Lua File (WorldObject)

---@class sg.WorldObject @An ordinary object placed in the world. Create one using the WorldObject creation guide , then configure components such as Renderer and Collider as needed. Creating the object alone does not create a model or physics Collider.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @Reads or sets the object's world rotation in Euler angles.
---@field forward sg.Vector3 @Reads or sets the object's forward axis as a world direction.
---@field layer string @
---@field localEulerAngles sg.Vector3 @Reads or sets the parent-relative local rotation in Euler angles.
---@field localPosition sg.Vector3 @Reads or sets the object's parent-relative local position.
---@field localRotation sg.Quaternion @Reads or sets the parent-relative local rotation as a Quaternion.
---@field localScale sg.Vector3 @Reads or sets the object's local scale.
---@field lossyScale sg.Vector3 @Reads the object's world scale including parent effects.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @Reads or sets the world position of the object's origin.
---@field right sg.Vector3 @Reads or sets the object's right axis as a world direction.
---@field rotation sg.Quaternion @Reads or sets the object's world rotation as a Quaternion.
---@field tags string[] @
---@field transform sg.Transform @Gets the WorldObject Transform component reference.
---@field up sg.Vector3 @Reads or sets the object's up axis as a world direction.
sg.WorldObject = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldObject:CastByType(type) end

-- 
function sg.WorldObject:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.WorldObject:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.WorldObject:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.WorldObject:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.WorldObject:FindAll(name,type) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.WorldObject:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.WorldObject:GetChildren() end

-- Searches components attached directly to the same object as the WorldObject. Child object components are excluded. Returns the first supported component reference obtained.
---@generic T
---@param type T @
---@return boolean, T @The first return value is a success boolean; the second is a component reference on success or nil on failure. Capturing only one variable gives the boolean, not the component.
function sg.WorldObject:GetComponentByType(type) end

-- Checks this object first, then recursively searches Entity children. Despite Children in the name, it includes this object. Returns the first supported component reference obtained.
---@generic T
---@param type T @
---@return boolean, T @The first return value is a success boolean; the second is a component reference on success or nil on failure. Capturing only one variable gives the boolean, not the component.
function sg.WorldObject:GetComponentInChildrenByType(type) end

-- Searches components attached directly to the same object as the WorldObject. Child object components are excluded. Returns all supported component references.
---@generic T
---@param type T @
---@return boolean, T[] @The first return value is a success boolean; the second is a one-based component array table on success. With no result, it returns false and a shared empty table. Do not add and store values in the failure table.
function sg.WorldObject:GetComponentsByType(type) end

-- Checks this object first, then recursively searches Entity children. Despite Children in the name, it includes this object. Returns all supported component references.
---@generic T
---@param type T @
---@return boolean, T[] @The first return value is a success boolean; the second is a one-based component array table on success. With no result, it returns false and a shared empty table. Do not add and store values in the failure table.
function sg.WorldObject:GetComponentsInChildrenByType(type) end

-- 
---@param tag string @
---@return boolean @
function sg.WorldObject:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:InverseTransformVector(vector) end

-- Rotates the object so its forward axis points toward the specified world position.
---@param targetPosition sg.Vector3 @World position to face. Use a point that does not coincide with the object itself.
function sg.WorldObject:LookAt(targetPosition) end

-- Adds a local-axis Euler rotation to the current rotation.
---@param eulerAngles sg.Vector3 @Local-axis Euler rotation to add, in degrees.
function sg.WorldObject:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.WorldObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.WorldObject:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.WorldObject:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.WorldObject:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.WorldObject:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- Sets world position and Quaternion rotation together.
---@param position sg.Vector3 @World position to set.
---@param rotation sg.Quaternion @World rotation to set.
function sg.WorldObject:SetTransform(position,rotation) end

-- 
function sg.WorldObject:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldObject:TransformVector(vector) end

-- Moves the object by a displacement in world coordinates.
---@param delta sg.Vector3 @Displacement in world coordinates.
function sg.WorldObject:Translate(delta) end



-- Auto Generated VGF Lua File (WorldUIObject)

---@class sg.WorldUIObject @A world UI object placed within a WorldCanvas. It inherits world position, rotation, and other features from the WorldObject family, and directly provides UI layout APIs such as RectTransform anchors, pivot, and size. Distinguish it from the UIEntity family of screen UI.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @Sets the two-dimensional position of the UI rectangle pivot relative to the anchor reference point.
---@field anchoredPosition3D sg.Vector3 @Reads and sets the three-dimensional position of the pivot relative to the anchor.
---@field anchorMax sg.Vector2 @Sets the normalized position of the top-right corner anchor in the parent rectangle.
---@field anchorMin sg.Vector2 @Sets the normalized position of the bottom-left corner anchor in the parent rectangle.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @Sets the offset between the top-right corner and its anchor.
---@field offsetMin sg.Vector2 @Sets the offset between the bottom-left corner and its anchor.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @Sets the pivot used for rotation and anchor-relative positioning within the UI rectangle.
---@field position sg.Vector3 @
---@field rect sg.Rect @Reads the calculated UI rectangle as a Rect value in local space.
---@field rectTransform sg.RectTransform @Gets a reference to the rectangle layout component of WorldUIObject.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @Sets the size difference of the UI rectangle relative to the distance between anchors.
---@field tags string[] @
---@field transform sg.Transform @
---@field up sg.Vector3 @
sg.WorldUIObject = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldUIObject:CastByType(type) end

-- 
function sg.WorldUIObject:Destroy() end

-- 
---@param query string @
---@return sg.Entity @
function sg.WorldUIObject:Find(query) end

-- 
---@generic T
---@param query string @
---@param type T @
---@return T @
function sg.WorldUIObject:Find(query,type) end

-- 
---@param name string @
---@return sg.Entity[] @
function sg.WorldUIObject:FindAll(name) end

-- 
---@generic T
---@param name string @
---@param type T @
---@return T[] @
function sg.WorldUIObject:FindAll(name,type) end

-- Use this when you want to read the calculated rect in the same execution flow after changing size and anchors. It updates RectTransform's internal calculations; it does not wait for screen rendering or all UI work to complete.
function sg.WorldUIObject:ForceUpdateRectTransforms() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.WorldUIObject:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.WorldUIObject:GetChildren() end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldUIObject:GetComponentByType(type) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.WorldUIObject:GetComponentInChildrenByType(type) end

-- 
---@generic T
---@param type T @
---@return boolean, T[] @
function sg.WorldUIObject:GetComponentsByType(type) end

-- 
---@generic T
---@param type T @
---@return boolean, T[] @
function sg.WorldUIObject:GetComponentsInChildrenByType(type) end

-- 
---@param tag string @
---@return boolean @
function sg.WorldUIObject:HasTag(tag) end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:InverseTransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:InverseTransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:InverseTransformVector(vector) end

-- 
---@param targetPosition sg.Vector3 @
function sg.WorldUIObject:LookAt(targetPosition) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.WorldUIObject:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.WorldUIObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.WorldUIObject:SetParent(gameEntity) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
function sg.WorldUIObject:SetParent(gameEntity,localPosition) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
function sg.WorldUIObject:SetParent(gameEntity,localPosition,localRotation) end

-- 
---@param gameEntity sg.GameEntity @
---@param localPosition sg.Vector3 @
---@param localRotation sg.Vector3 @
---@param localScale sg.Vector3 @
function sg.WorldUIObject:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.WorldUIObject:SetTransform(position,rotation) end

-- 
function sg.WorldUIObject:SyncTransform() end

-- 
---@param direction sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:TransformDirection(direction) end

-- 
---@param position sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:TransformPoint(position) end

-- 
---@param vector sg.Vector3 @
---@return sg.Vector3 @
function sg.WorldUIObject:TransformVector(vector) end

-- 
---@param delta sg.Vector3 @
function sg.WorldUIObject:Translate(delta) end


