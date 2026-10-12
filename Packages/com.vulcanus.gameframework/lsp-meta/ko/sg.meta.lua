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

---@class sg.Animation @Animation은 Legacy 클립을 재생하고 이름별로 정지·되감기·블렌드하는 컴포넌트입니다. Controller의 상태·파라미터를 사용하는 Animator 와 구분합니다. AnimationClip 은 재생기가 아닌 데이터 자산입니다.
---@field animatePhysics boolean @물리 루프에서 애니메이션을 평가하는 설정을 읽거나 바꿉니다.
---@field clip sg.AnimationClip @기본 애니메이션 클립을 읽거나 지정합니다.
---@field cullingType sg.AnimationCullingType @Animation 컴포넌트의 컬링 방식을 읽거나 바꿉니다.
---@field gameEntity sg.GameEntity @
---@field isPlaying boolean @이 Animation 컴포넌트에서 애니메이션이 재생 중인지 읽습니다.
---@field localBounds sg.Bounds @이 Animation 컴포넌트의 로컬 공간 축 정렬 경계를 읽거나 바꿉니다.
---@field name string @
---@field playAutomatically boolean @시작 시 기본 클립을 자동으로 재생할지 읽거나 설정합니다.
---@field transform sg.Transform @
---@field wrapMode sg.WrapMode @클립 재생 범위를 벗어난 시간을 처리하는 방식을 읽거나 설정합니다.
sg.Animation = class()

-- 지정 애니메이션을 목표 가중치로 일정 시간 동안 블렌딩합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
function sg.Animation:Blend(animation) end

-- 지정 애니메이션을 목표 가중치로 일정 시간 동안 블렌딩합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
---@param targetWeight number @목표 가중치. 예제는0.5입니다.
function sg.Animation:Blend(animation,targetWeight) end

-- 지정 애니메이션을 목표 가중치로 일정 시간 동안 블렌딩합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
---@param targetWeight number @목표 가중치. 예제는0.5입니다.
---@param fadeLength number @목표로 블렌드할 시간(초). 예제는0.25입니다.
function sg.Animation:Blend(animation,targetWeight,fadeLength) end

-- 지정 이름의 애니메이션으로 일정 시간 동안 페이드 전환합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
function sg.Animation:CrossFade(animation) end

-- 지정 이름의 애니메이션으로 일정 시간 동안 페이드 전환합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
---@param fadeLength number @페이드 시간(초)입니다. 예제는0.25입니다. 생략하면 기본 처리를 따릅니다.
function sg.Animation:CrossFade(animation,fadeLength) end

-- 지정 이름의 애니메이션으로 일정 시간 동안 페이드 전환합니다.
---@param animation string @이 Animation에 등록된 정확한 이름입니다.
---@param fadeLength number @페이드 시간(초)입니다. 예제는0.25입니다. 생략하면 기본 처리를 따릅니다.
---@param mode sg.PlayMode @StopSameLayer 또는 StopAll입니다. Loop 반복 설정이 아닙니다.
function sg.Animation:CrossFade(animation,fadeLength,mode) end

-- 지정 이름의 애니메이션이 재생 중인지 확인합니다.
---@param name string @이 Animation에 등록된 정확한 이름입니다.
---@return boolean @boolean · 지정 이름의 현재 재생 여부.
function sg.Animation:IsClipPlaying(name) end

-- 기본 또는 지정 이름의 애니메이션을 블렌딩 없이 재생합니다.
---@return boolean @boolean · 재생 요청 결과. 실제 화면·원격 재생까지 모두 완료됐다는 값은 아닙니다.
function sg.Animation:Play() end

-- 기본 또는 지정 이름의 애니메이션을 블렌딩 없이 재생합니다.
---@param mode sg.PlayMode @이 인자를 받는 호출 형식에서 필수입니다. 인수 없는 호출 또는 다른 오버로드는 위 호출 형식을 따릅니다. StopSameLayer 또는 StopAll입니다. Loop 반복 설정이 아닙니다.
---@return boolean @boolean · 재생 요청 결과. 실제 화면·원격 재생까지 모두 완료됐다는 값은 아닙니다.
function sg.Animation:Play(mode) end

-- 기본 또는 지정 이름의 애니메이션을 블렌딩 없이 재생합니다.
---@param animation string @이 인자를 받는 호출 형식에서 필수입니다. 인수 없는 호출 또는 다른 오버로드는 위 호출 형식을 따릅니다. 이 Animation에 등록된 정확한 이름입니다.
---@return boolean @boolean · 재생 요청 결과. 실제 화면·원격 재생까지 모두 완료됐다는 값은 아닙니다.
function sg.Animation:Play(animation) end

-- 기본 또는 지정 이름의 애니메이션을 블렌딩 없이 재생합니다.
---@param animation string @이 인자를 받는 호출 형식에서 필수입니다. 인수 없는 호출 또는 다른 오버로드는 위 호출 형식을 따릅니다. 이 Animation에 등록된 정확한 이름입니다.
---@param mode sg.PlayMode @이 인자를 받는 호출 형식에서 필수입니다. 인수 없는 호출 또는 다른 오버로드는 위 호출 형식을 따릅니다. StopSameLayer 또는 StopAll입니다. Loop 반복 설정이 아닙니다.
---@return boolean @boolean · 재생 요청 결과. 실제 화면·원격 재생까지 모두 완료됐다는 값은 아닙니다.
function sg.Animation:Play(animation,mode) end

-- 애니메이션의 재생 위치를 처음으로 되감습니다.
function sg.Animation:Rewind() end

-- 애니메이션의 재생 위치를 처음으로 되감습니다.
---@param name string @이 Animation에 등록된 정확한 이름입니다.
function sg.Animation:Rewind(name) end

-- 이 컴포넌트에서 재생한 애니메이션을 정지하고 시작으로 되감습니다.
function sg.Animation:Stop() end

-- 이 컴포넌트에서 재생한 애니메이션을 정지하고 시작으로 되감습니다.
---@param name string @이 Animation에 등록된 정확한 이름입니다.
function sg.Animation:Stop(name) end

-- 지정 레이어 번호를 Animation Component에 로컬로 적용합니다.
---@param layer integer @대상 Animation Component에 적용할 레이어 번호입니다.
function sg.Animation:SyncLayer(layer) end



-- Auto Generated VGF Lua File (AnimationClip)

---@class sg.AnimationClip @AnimationClip은 키프레임과 이벤트 등 애니메이션 데이터를 담는 자산입니다. Scene에서 재생을 제어하는 Animation·Animator 컴포넌트와 구분합니다. 클립의 길이를 조사하거나 Legacy 입력 여부, Humanoid·루트 관련 커브를 분류할 때 사용합니다.
---@field empty boolean @애니메이션 커브와 이벤트가 모두 없는 클립인지 확인합니다.
---@field frameRate number @키프레임을 샘플링한 원본 프레임 속도를 읽습니다.
---@field hasGenericRootTransform boolean @루트 Transform에 애니메이션이 있는지 확인합니다.
---@field hasMotionCurves boolean @클립에 Root Motion 커브가 있는지 확인합니다.
---@field hasMotionFloatCurves boolean @Root Motion을 위한 Editor 커브가 포함되어 있는지 확인합니다.
---@field hasRootCurves boolean @클립에 루트 커브가 있는지 확인합니다.
---@field humanMotion boolean @Humanoid 리그를 구동하는 커브가 포함되어 있는지 확인합니다.
---@field legacy boolean @클립이 Legacy Animation 컴포넌트용인지 읽습니다.
---@field length number @클립의 재생 길이를 초 단위로 읽습니다.
---@field localBounds sg.Bounds @클립에 연결되는 Animation 컴포넌트의 로컬 공간에서 계산된 축 정렬 경계를 읽습니다.
---@field wrapMode sg.WrapMode @Legacy 애니메이션 상태가 사용할 클립 기본 반복 모드를 읽습니다.
sg.AnimationClip = class()



-- Auto Generated VGF Lua File (AnimationEvent)

---@class sg.AnimationEvent @AnimationEvent는 재생 중 발생한 애니메이션 이벤트를 Lua에서 읽는 값입니다. 이벤트를 만드는 편집 도구나 구독 채널이 아닙니다. 이벤트별 함수에서 문자열·실수·정수를 읽어 효과 종류나 처리 값을 구분할 때 사용합니다.
---@field floatParameter number @발생한 애니메이션 이벤트의 실수 입력을 읽습니다.
---@field intParameter integer @발생한 애니메이션 이벤트의 정수 입력을 읽습니다.
---@field stringPayload string @애니메이션 이벤트 문자열에서 Lua 함수명을 분리한 나머지를 읽습니다.
sg.AnimationEvent = class()



-- Auto Generated VGF Lua File (Animator)

---@class sg.Animator @Animator는 Controller의 파라미터·레이어·상태를 사용해 애니메이션 평가를 제어합니다. AnimationClip은 데이터 자산, Animator는 그 데이터를 상태 전환과 함께 평가하는 컴포넌트입니다. Figure의 Animation Key API 및 Legacy Animation 컴포넌트와 이름·입력 계약을 구분합니다.
---@field angularVelocity sg.Vector3 @마지막으로 평가한 프레임의 Avatar 각속도를 읽습니다.
---@field applyRootMotion boolean @Animator의 Root Motion 적용 설정을 읽습니다.
---@field bodyPosition sg.Vector3 @몸 무게중심의 월드 위치를 읽습니다.
---@field bodyRotation sg.Quaternion @몸 무게중심의 월드 회전을 읽습니다.
---@field deltaPosition sg.Vector3 @마지막으로 평가한 프레임의 Avatar 위치 변화량을 읽습니다.
---@field deltaRotation sg.Quaternion @마지막으로 평가한 프레임의 Avatar 회전 변화량을 읽습니다.
---@field enabled boolean @Animator 컴포넌트의 갱신 활성 상태를 읽거나 바꿉니다.
---@field fireEvents boolean @Animator가 AnimationEvent를 보내는지 읽거나 설정합니다.
---@field gameEntity sg.GameEntity @
---@field gravityWeight number @현재 재생 중인 애니메이션을 바탕으로 한 중력 가중치를 읽습니다.
---@field hasRootMotion boolean @현재 리그에 Root Motion이 있는지 읽습니다.
---@field hasTransformHierarchy boolean @현재 객체에 Transform 계층이 있는지 읽습니다.
---@field humanScale number @Humanoid Avatar의 크기 비율을 읽습니다.
---@field isHuman boolean @Animator의 현재 리그가 Humanoid인지 읽습니다.
---@field isInitialized boolean @Animator가 성공적으로 초기화되었는지 확인합니다.
---@field isMatchingTarget boolean @자동 목표 맞춤 처리가 진행 중인지 읽습니다.
---@field isOptimizable boolean @현재 리그의 Transform 계층을 리그 최적화 기능으로 최적화할 수 있는지 읽습니다.
---@field layerCount integer @연결된 Controller의 레이어 개수를 읽습니다.
---@field name string @
---@field rootPosition sg.Vector3 @Animator가 속한 객체의 루트 위치를 읽습니다.
---@field rootRotation sg.Quaternion @Animator가 속한 객체의 루트 회전을 읽습니다.
---@field speed number @Animator 전체의 재생 속도 배율을 읽거나 바꿉니다.
---@field stabilizeFeet boolean @전환·블렌딩 중 발의 자동 안정화 설정을 읽습니다.
---@field targetPosition sg.Vector3 @현재 설정된 목표의 위치를 읽습니다.
---@field targetRotation sg.Quaternion @현재 설정된 목표의 회전을 읽습니다.
---@field transform sg.Transform @
---@field updateMode sg.AnimatorUpdateMode @Animator가 어떤 시간·갱신 방식으로 평가되는지 읽습니다.
---@field velocity sg.Vector3 @마지막으로 평가한 프레임의 Avatar 이동 속도를 읽습니다.
sg.Animator = class()

-- 이름으로 Bool 파라미터의 현재 값을 읽습니다.
---@param parameterName string @제공 입력의 정확한 Bool 이름 IsBroken입니다.
---@return boolean @boolean · 해당 Bool 파라미터의 현재 값.
function sg.Animator:GetBool(parameterName) end

-- 지정 레이어의 현재 Animator 상태 정보를 반환합니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@return sg.AnimatorStateInfo @AnimatorStateInfo · 실제 값. Lua에서 세부 필드·메서드에 접근하는 계약은 보완 중입니다.
function sg.Animator:GetCurrentAnimatorStateInfo(layerIndex) end

-- 지정한 Integer 파라미터의 현재 값을 읽습니다.
---@param parameterName string @해당 name 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@return integer @integer · 지정 Integer 파라미터의 값. 잘못된 이름·형식을 정상 0으로 간주하지 않습니다.
function sg.Animator:GetInteger(parameterName) end

-- 지정한 Integer 파라미터의 현재 값을 읽습니다.
---@param parameterId integer @해당 id 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@return integer @integer · 지정 Integer 파라미터의 값. 잘못된 이름·형식을 정상 0으로 간주하지 않습니다.
function sg.Animator:GetInteger(parameterId) end

-- 레이어 이름에 해당하는 인덱스를 찾습니다.
---@param layerName string @정확한 Controller 레이어 이름입니다.
---@return integer @integer · 찾은 레이어의 인덱스. 사용 전 범위를 확인합니다.
function sg.Animator:GetLayerIndex(layerName) end

-- 레이어 인덱스로 Controller의 레이어 이름을 읽습니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@return string @string · 해당 레이어 이름.
function sg.Animator:GetLayerName(layerIndex) end

-- 지정 레이어의 현재 가중치를 읽습니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@return number @number · 해당 레이어의 현재 가중치.
function sg.Animator:GetLayerWeight(layerIndex) end

-- 지정 레이어에서 전환할 다음 Animator 상태 정보를 반환합니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@return sg.AnimatorStateInfo @AnimatorStateInfo · 다음 상태의 실제 값. Lua 세부 접근과 전환 실습은 보완 중입니다.
function sg.Animator:GetNextAnimatorStateInfo(layerIndex) end

-- 지정 레이어에 상태 해시와 일치하는 상태가 있는지 확인합니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@param stateNameHash integer @전체 상태 경로를 StringToHash로 변환한 값입니다.
---@return boolean @boolean · 해당 레이어에 상태가 존재하는지 여부.
function sg.Animator:HasState(layerIndex,stateNameHash) end

-- 지정 레이어가 상태 전환 중인지 확인합니다.
---@param layerIndex integer @0부터 시작하는 레이어 인덱스입니다. layerCount보다 작아야 합니다.
---@return boolean @boolean · 지정 레이어의 현재 전환 여부.
function sg.Animator:IsInTransition(layerIndex) end

-- 지정 파라미터가 커브에 의해 제어되는지 확인합니다.
---@param parameterName string @해당 name 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@return boolean @boolean · 커브 제어 여부.
function sg.Animator:IsParameterControlledByCurve(parameterName) end

-- 지정 파라미터가 커브에 의해 제어되는지 확인합니다.
---@param parameterId integer @해당 id 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@return boolean @boolean · 커브 제어 여부.
function sg.Animator:IsParameterControlledByCurve(parameterId) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateName string @문자열 stateName 오버로드에서 사용하는 정확한 상태 이름 또는 경로입니다.
---@param layer integer @대상 레이어 인덱스. 명시하는 실습은0입니다.
function sg.Animator:Play(stateName,layer) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateName string @문자열 stateName 오버로드에서 사용하는 정확한 상태 이름 또는 경로입니다.
function sg.Animator:Play(stateName) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateName string @문자열 stateName 오버로드에서 사용하는 정확한 상태 이름 또는 경로입니다.
---@param layer integer @대상 레이어 인덱스. 명시하는 실습은0입니다.
---@param normalizedTime number @정규화 시작 위치.0은 처음입니다. 생략하면 기본 처리를 따릅니다.
function sg.Animator:Play(stateName,layer,normalizedTime) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateNameHash integer @정수 stateNameHash 오버로드에서 사용합니다. sg.Animator.StringToHash로 얻은 상태 이름 또는 경로의 hash 값입니다.
---@param layer integer @대상 레이어 인덱스. 명시하는 실습은0입니다.
---@param normalizedTime number @정규화 시작 위치.0은 처음입니다. 생략하면 기본 처리를 따릅니다.
function sg.Animator:Play(stateNameHash,layer,normalizedTime) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateNameHash integer @정수 stateNameHash 오버로드에서 사용합니다. sg.Animator.StringToHash로 얻은 상태 이름 또는 경로의 hash 값입니다.
---@param layer integer @대상 레이어 인덱스. 명시하는 실습은0입니다.
function sg.Animator:Play(stateNameHash,layer) end

-- Animator Controller의 지정 상태를 재생하도록 요청합니다.
---@param stateNameHash integer @정수 stateNameHash 오버로드에서 사용합니다. sg.Animator.StringToHash로 얻은 상태 이름 또는 경로의 hash 값입니다.
function sg.Animator:Play(stateNameHash) end

-- 현재 로컬 Animator의 지정 Trigger를 해제합니다.
---@param parameterName string @해당 name 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
function sg.Animator:ResetTrigger(parameterName) end

-- 현재 로컬 Animator의 지정 Trigger를 해제합니다.
---@param parameterId integer @해당 id 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
function sg.Animator:ResetTrigger(parameterId) end

-- Bool 파라미터를 이름 또는 ID로 설정합니다.
---@param parameterName string @해당 name 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value boolean @true 또는 false입니다.
function sg.Animator:SetBool(parameterName,value) end

-- Bool 파라미터를 이름 또는 ID로 설정합니다.
---@param parameterId integer @해당 id 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value boolean @true 또는 false입니다.
function sg.Animator:SetBool(parameterId,value) end

-- Float 파라미터에 실수 값을 설정합니다.
---@param parameterName string @해당 parameterName 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value number @해당 Float 파라미터에 저장할 값입니다.
function sg.Animator:SetFloat(parameterName,value) end

-- Float 파라미터에 실수 값을 설정합니다.
---@param parameterId integer @해당 parameterId 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value number @해당 Float 파라미터에 저장할 값입니다.
function sg.Animator:SetFloat(parameterId,value) end

-- Integer 파라미터에 정수 값을 설정합니다.
---@param parameterName string @해당 parameterName 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value integer @Controller에서 정의한 정수 상태값입니다.
function sg.Animator:SetInteger(parameterName,value) end

-- Integer 파라미터에 정수 값을 설정합니다.
---@param parameterId integer @해당 parameterId 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
---@param value integer @Controller에서 정의한 정수 상태값입니다.
function sg.Animator:SetInteger(parameterId,value) end

-- Trigger 파라미터를 활성화해 Controller의 전환 조건으로 전달합니다.
---@param parameterName string @해당 name 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
function sg.Animator:SetTrigger(parameterName) end

-- Trigger 파라미터를 활성화해 Controller의 전환 조건으로 전달합니다.
---@param parameterId integer @해당 id 오버로드에서 사용합니다. 같은 Controller의 정확한 파라미터 이름 또는 sg.Animator.StringToHash로 얻은 ID입니다. 이름과 형식이 모두 맞아야 합니다.
function sg.Animator:SetTrigger(parameterId) end

-- 파라미터·상태 식별에 사용할 문자열 해시를 만듭니다.
---@param name string @정확한 파라미터 이름 또는 전체 상태 경로입니다.
---@return integer @integer · Animator 해시 ID. 이름의 존재나 서로 다른 모든 문자열의 고유성을 보증하지 않습니다.
function sg.Animator.StringToHash(name) end



-- Auto Generated VGF Lua File (ArgsData)

---@class sg.ArgsData @ArgsData는 순서 있는 값 배열을 보관하는 컨테이너입니다. 이벤트 선언, 네트워크 전송, 데이터 저장을 스스로 수행하지 않습니다. 대상 API가 개별 인수를 요구한다면 ArgsData 하나로 감싸서 전달한다고 같은 호출이 되지는 않습니다. 해당 API의 인수 계약을 따릅니다.
---@field args any[] @보관 중인 object 배열을 읽거나 배열 전체를 교체합니다.
sg.ArgsData = class()

-- constructor ()
---@return sg.ArgsData
---@overload fun():sg.ArgsData
-- constructor (any[])
---@param args any[] @보관 중인 object 배열을 읽거나 배열 전체를 교체합니다.
---@return sg.ArgsData
---@overload fun(args:any[]):sg.ArgsData
function sg.ArgsData.New(args) end



-- Auto Generated VGF Lua File (Assembly)

---@class sg.Assembly @Assembly는 여러 Piece를 하나의 조립체로 관리합니다. 조각의 모양과 Collider는 Piece 쪽에서 구성하고, 조립체 전체의 위치·회전·물리와 대표 조각은 Assembly에서 다룹니다. Scene의 실제 Assembly를 Inspector WorldEntity 참조에 연결한 뒤 CastByType으로 확인해 사용합니다. 공개 new 생성자를 호출해 Scene 객체를 만드는 타입이 아닙니다.
---@field activeSelf boolean @
---@field angularVelocity sg.Vector3 @각속도를 읽거나 서버에서 설정합니다.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @객체의 월드 회전을 Euler 각도로 읽거나 설정합니다.
---@field forward sg.Vector3 @객체의 전방 축을 월드 방향으로 읽거나 설정합니다.
---@field hasPhysics boolean @Assembly 루트에 실제 Rigidbody가 있는지 확인합니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @부모 기준 로컬 회전을 Euler 각도로 읽거나 설정합니다.
---@field localPosition sg.Vector3 @객체의 부모 기준 로컬 위치를 읽거나 설정합니다.
---@field localRotation sg.Quaternion @부모 기준 로컬 회전을 Quaternion으로 읽거나 설정합니다.
---@field localScale sg.Vector3 @객체의 로컬 배율을 읽거나 설정합니다.
---@field lossyScale sg.Vector3 @부모의 영향을 반영한 객체의 월드 배율을 읽습니다.
---@field mainPiece sg.Piece @Assembly의 현재 대표 Piece를 읽습니다.
---@field mass number @기존 Rigidbody의 질량을 읽거나 서버에서 설정합니다.
---@field name string @
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @Assembly의 대표 Piece 참조 변경을 구독합니다.
---@field OnPieceAdded sg.Events.PieceEvent @Assembly에 등록된 Piece가 추가됐을 때의 변경을 구독합니다.
---@field OnPieceRemoved sg.Events.PieceEvent @Assembly의 등록 목록에서 Piece가 빠졌을 때의 변경을 구독합니다.
---@field parent sg.GameEntity @
---@field pieces sg.Piece[] @Assembly에 현재 등록된 Piece 목록을 읽습니다.
---@field position sg.Vector3 @객체 원점의 월드 위치를 읽거나 설정합니다.
---@field right sg.Vector3 @객체의 오른쪽 축을 월드 방향으로 읽거나 설정합니다.
---@field rotation sg.Quaternion @객체의 월드 회전을 Quaternion으로 읽거나 설정합니다.
---@field tags string[] @
---@field up sg.Vector3 @객체의 위쪽 축을 월드 방향으로 읽거나 설정합니다.
---@field useGravity boolean @기존 Rigidbody의 중력 사용 여부를 읽거나 서버에서 설정합니다.
---@field velocity sg.Vector3 @월드 기준 선속도를 읽거나 서버에서 설정합니다.
sg.Assembly = class()

-- 기존 Rigidbody에 월드 축 힘을 서버에서 적용합니다. 벡터는 월드 축을 기준으로 합니다. 현재 위치에 더할 변위나 도착 위치가 아닙니다. forceMode는 반드시 함께 전달합니다. 이 Assembly 함수에는 mode를 생략하는 Lua overload가 없습니다. 효과는 호출 시 누적되어 다음 물리 시뮬레이션에서 적용되므로 호출 직후 로그만으로 움직임 완료를 판단하지 않습니다.
---@param force sg.Vector3 @월드 축 기준 힘 입력입니다.
---@param forceMode sg.ForceMode @Force, Acceleration, Impulse, VelocityChange 중 적용 방식을 지정합니다.
function sg.Assembly:AddForce(force,forceMode) end

-- 기존 Rigidbody에 월드 축 토크를 서버에서 적용합니다. 벡터는 월드 축을 기준으로 합니다. 회전 효과를 만드는 토크로, 목표 Euler 각도나 방향을 직접 지정하는 입력이 아닙니다. forceMode는 반드시 함께 전달합니다. 이 Assembly 함수에는 mode를 생략하는 Lua overload가 없습니다. 효과는 호출 시 누적되어 다음 물리 시뮬레이션에서 적용되므로 호출 직후 로그만으로 움직임 완료를 판단하지 않습니다.
---@param torque sg.Vector3 @월드 축 기준 토크 입력입니다.
---@param forceMode sg.ForceMode @Force, Acceleration, Impulse, VelocityChange 중 적용 방식을 지정합니다.
function sg.Assembly:AddTorque(torque,forceMode) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Assembly:CastByType(type) end

-- 기존 Rigidbody의 선속도와 각속도를 서버에서 0으로 만듭니다. 위치·회전은 바꾸지 않습니다. 현재 속도를 0으로 설정하는 호출이며 이후의 중력·힘·충돌까지 계속 막는 고정 상태가 아닙니다.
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

-- 입력 문자열과 Piece.name이 정확히 같은 첫 등록 조각을 반환합니다. 경로 검색이나 타입 필터가 아닙니다. 같은 이름이 여러 개면 모든 조각을 반환하지 않으므로, 특정 조각을 지정하려면 구성 안에서 이름을 구별합니다. 일치 항목이 없으면 nil입니다.
---@param pieceName string @등록된 Piece의 정확한 이름입니다.
---@return sg.Piece @Piece 또는 nil입니다.
function sg.Assembly:GetPiece(pieceName) end

-- GetPiece와 같은 정확한 이름 비교를 사용하고 결과가 존재하는지만 반환합니다. 객체 참조가 필요하면 GetPiece를 사용합니다. 비활성 여부나 Collider·Mesh 존재를 확인하는 함수는 아닙니다.
---@param pieceName string @등록된 Piece의 정확한 이름입니다.
---@return boolean @boolean입니다.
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

-- 객체의 전방이 지정한 월드 위치를 향하도록 회전합니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치입니다. 객체 자신과 겹치지 않는 지점을 사용합니다.
function sg.Assembly:LookAt(targetPosition) end

-- 현재 회전에 로컬 축 기준 Euler 회전을 더합니다.
---@param eulerAngles sg.Vector3 @추가할 로컬 축 기준 Euler 회전량이며 단위는 도입니다.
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

-- 월드 위치와 Quaternion 회전을 함께 설정합니다.
---@param position sg.Vector3 @설정할 월드 위치입니다.
---@param rotation sg.Quaternion @설정할 월드 회전입니다.
function sg.Assembly:SetTransform(position,rotation) end

-- 
function sg.Assembly:SyncTransform() end

-- 위치만 지정하면 현재 회전을 유지하고, 회전도 지정하면 두 값을 함께 적용합니다. 이동 시간이나 보간을 지정하는 호출이 아닙니다. 실제 Rigidbody가 있으면 물리 위치·회전도 즉시 맞추고 선속도와 각속도를 0으로 초기화합니다. Rigidbody가 없어도 서버·네트워크·이동 가능 조건을 만족하는 Assembly는 배치할 수 있습니다.
---@param position sg.Vector3 @목표 월드 위치입니다.
---@return boolean @boolean입니다. 서버가 아니거나 Networked 계층이 아니거나 공간 변경을 지원하지 않으면 본체는 false를 반환합니다. Client에서는 서버 전용 호출 자체가 거부될 수 있으므로 false를 얻는 검사 함수로 사용하지 않습니다. 유효하지 않은 참조나 잘못된 인자형은 별도 오류입니다.
function sg.Assembly:Teleport(position) end

-- 위치만 지정하면 현재 회전을 유지하고, 회전도 지정하면 두 값을 함께 적용합니다. 이동 시간이나 보간을 지정하는 호출이 아닙니다. 실제 Rigidbody가 있으면 물리 위치·회전도 즉시 맞추고 선속도와 각속도를 0으로 초기화합니다. Rigidbody가 없어도 서버·네트워크·이동 가능 조건을 만족하는 Assembly는 배치할 수 있습니다.
---@param position sg.Vector3 @목표 월드 위치입니다.
---@param rotation sg.Quaternion @두 번째 overload의 목표 월드 회전입니다. 생략하면 현재 회전을 유지합니다.
---@return boolean @boolean입니다. 서버가 아니거나 Networked 계층이 아니거나 공간 변경을 지원하지 않으면 본체는 false를 반환합니다. Client에서는 서버 전용 호출 자체가 거부될 수 있으므로 false를 얻는 검사 함수로 사용하지 않습니다. 유효하지 않은 참조나 잘못된 인자형은 별도 오류입니다.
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

-- 월드 좌표 기준 변위만큼 객체를 이동합니다.
---@param delta sg.Vector3 @월드 기준 변위입니다.
function sg.Assembly:Translate(delta) end



-- Auto Generated VGF Lua File (AudioClip)

---@class sg.AudioClip @클립의 길이·샘플 정보와 import된 로드 설정, 현재 오디오 데이터 로드 상태를 읽습니다. Inspector의 __EX_VARIABLE__.asset.audioClip() 에 실제 AudioClip을 연결해 사용할 수 있습니다. Lua에서 AudioClip 생성자를 호출하거나 WAV 경로 문자열을 곧바로 클립 대신 전달하지 않습니다.
---@field ambisonic boolean @AudioClip의 Ambisonic 설정 여부를 읽습니다.
---@field channels integer @클립에 저장된 오디오 채널 수를 읽습니다.
---@field frequency integer @클립의 샘플 주파수를 Hz 단위로 읽습니다.
---@field length number @클립 길이를 초 단위로 읽습니다.
---@field loadInBackground boolean @오디오 데이터를 백그라운드에서 로드하도록 설정됐는지 읽습니다.
---@field loadState sg.AudioDataLoadState @이 클립 오디오 데이터의 현재 로드 상태를 읽습니다.
---@field loadType sg.AudioClipLoadType @클립의 오디오 데이터를 불러오는 방식을 읽습니다.
---@field preloadAudioData boolean @클립 자산을 불러올 때 오디오 데이터를 미리 로드하도록 설정됐는지 읽습니다.
---@field samples integer @클립의 시간축 길이를 샘플 개수로 읽습니다.
sg.AudioClip = class()



-- Auto Generated VGF Lua File (AudioSource)

---@class sg.AudioSource @AudioSource는 AudioClip을 실제로 재생하는 컴포넌트입니다. AudioClip의 데이터·길이와 AudioSource의 재생 상태를 구분합니다. 객체에 소스를 유지하며 clip·음량·반복·일시정지를 직접 다루려면 이 타입을 사용합니다. 채널 관리가 필요한 배경음·효과음은 SoundService 가이드 의 서비스 경로와 비교합니다.
---@field clip sg.AudioClip @기본 재생에 사용할 AudioClip을 읽거나 지정합니다.
---@field gameEntity sg.GameEntity @
---@field isPlaying boolean @이 AudioSource가 현재 음원을 재생 중인지 읽습니다.
---@field loop boolean @기본 AudioClip의 반복 여부를 읽거나 지정합니다.
---@field maxDistance number @rolloff 설정에 따라 무음이 되거나 추가 감쇠가 멈추는 거리를 정합니다.
---@field minDistance number @3D 거리 감쇠에서 더 가까워져도 음량이 커지지 않는 최소 거리를 정합니다.
---@field mute boolean @AudioSource를 음소거하거나 해제합니다.
---@field name string @
---@field pitch number @재생 음원의 pitch를 읽거나 지정합니다.
---@field transform sg.Transform @
---@field volume number @마스터 음량 적용 전 AudioSource의 기준 음량을 읽거나 지정합니다.
sg.AudioSource = class()

-- 현재 AudioSource의 재생을 일시정지합니다.
function sg.AudioSource:Pause() end

-- 연결된 기본 clip을 재생합니다.
function sg.AudioSource:Play() end

-- 연결된 기본 clip을 재생합니다.
---@param delay integer @생략 가능. 이전 샘플 기준 지연이며 44100은 1초입니다. 새 코드는 PlayDelayed(seconds)를 선택합니다.
function sg.AudioSource:Play(delay) end

-- 기본 clip의 재생을 초 단위로 지연해 시작합니다.
---@param delay number @초 단위 지연. 예제는 0.5입니다.
function sg.AudioSource:PlayDelayed(delay) end

-- 전달한 AudioClip을 일회 음원으로 재생합니다.
---@param clip sg.AudioClip @nil이 아닌 등록된 음원. 예제는 sound-probe입니다.
function sg.AudioSource:PlayOneShot(clip) end

-- 전달한 AudioClip을 일회 음원으로 재생합니다.
---@param clip sg.AudioClip @nil이 아닌 등록된 음원. 예제는 sound-probe입니다.
---@param volumeScale number @생략 시 1. 예제는 0.5이며 음량에 곱합니다. 음수는 컴포넌트에서 0으로 제한되고 1 초과는 clipping 위험이 있습니다.
function sg.AudioSource:PlayOneShot(clip,volumeScale) end

-- 이 AudioSource의 재생을 중지합니다.
function sg.AudioSource:Stop() end

-- 일시정지했던 재생을 이어갑니다.
function sg.AudioSource:UnPause() end



-- Auto Generated VGF Lua File (Behaviour)

---@class sg.Behaviour @동작 기능을 제공하는 Component의 공통 기반 형식입니다. 자체를 Lua에서 생성하거나 Editor에 이 이름으로 추가하지 않고 실제 구체 Component 참조를 사용합니다.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field transform sg.Transform @
sg.Behaviour = class()



-- Auto Generated VGF Lua File (BoxCollider)

---@class sg.BoxCollider @BoxCollider는 상자 모양의 충돌 형상입니다. 벽·바닥·상자처럼 직선 면을 가진 범위를 표현할 때 사용합니다. Collider는 보이는 Mesh를 만들지 않으며 Rigidbody의 힘·질량 설정과 구분합니다.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @객체의 로컬 공간에서 Box 중심을 정합니다.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field sharedMaterial sg.PhysicMaterial @
---@field size sg.Vector3 @로컬 공간에서 Box의 전체 폭·높이·깊이를 정합니다.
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

---@class sg.BubblyzService @ServiceApi.bubblyzService 에서 현재 Room의 서비스를 얻습니다. Client의 핫키 안내와 커서 잠금 옵션을 읽어 게임의 표시 정책을 결정할 때 사용합니다. 두 값은 읽기 전용이며 대입으로 앱 옵션을 변경하지 않습니다.
---@field cursorConfineEnabled boolean @Client의 커서 영역 제한 사용 옵션을 읽습니다.
---@field keyGuideEnabled boolean @Client의 핫키 안내 사용 옵션을 읽습니다.
---@field OnPropertyChanged sg.Events.EventString @Client 옵션 값이 바뀌면 변경된 속성 이름을 전달합니다.
sg.BubblyzService = class()



-- Auto Generated VGF Lua File (Buff)

---@class sg.Buff @Character에 적용하는 효과의 ID와 수명 이벤트를 제공합니다. Buff 자체가 이동 속도나 크기를 자동 변경하지는 않습니다. 실제 효과 Script가 추가·제거·동결·복귀 시 수행할 작업을 정합니다. 일반 모델처럼 Transform을 움직이는 대상으로 사용하지 않습니다.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field id string @Buff 프로필의 효과 ID를 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field OnAdded sg.Events.CharacterBuffEvent @Buff 적용 절차의 추가 알림을 Character와 Buff로 받습니다.
---@field OnBeforeAdded sg.Events.CharacterBuffEvent @Buff의 최종 적용 판단 전에 Character와 Buff를 받습니다.
---@field OnBeforeRemoved sg.Events.CharacterBuffEvent @정상 제거 절차에서 Buff 목록 제거 전에 알림을 받습니다.
---@field OnFrozen sg.Events.CharacterBuffEvent @SnapshotFreeze 대상 Buff가 보관될 때 알림을 받습니다.
---@field OnRemoved sg.Events.CharacterBuffEvent @Buff 제거 절차의 알림을 Character와 Buff로 받습니다.
---@field OnResumed sg.Events.CharacterBuffEvent @보관한 Buff가 새 Character에 복귀할 때 알림을 받습니다.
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

---@class sg.Camera @Camera는 화면·viewport·월드 좌표 변환과 카메라 설정을 제공하는 Component입니다. GameCamera 와 SecondaryCamera 는 별도 Entity이므로 각 Entity의 API는 해당 문서를 따릅니다.
---@field farClipPlane number @카메라의 먼 클리핑 평면까지 거리를 월드 단위로 읽거나 지정합니다.
---@field fieldOfView number @카메라의 세로 시야각을 도 단위로 읽거나 지정합니다.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field nearClipPlane number @카메라의 가까운 클리핑 평면까지 거리를 월드 단위로 읽거나 지정합니다.
---@field pixelHeight integer @카메라 viewport의 세로 픽셀 수를 읽습니다.
---@field pixelWidth integer @카메라 viewport의 가로 픽셀 수를 읽습니다.
---@field transform sg.Transform @
sg.Camera = class()

-- 화면 픽셀 위치를 통과하는 월드 Ray를 만듭니다.
---@param screenPosition sg.Vector3 @x/y는 화면 픽셀 위치이고 입력 z는 무시됩니다. 반환 Ray는 카메라의 near plane에서 출발합니다. 충돌을 검사하거나 맞은 객체를 반환하지 않습니다.
---@return sg.Ray @Ray 하나를 반환하며 origin과 direction이 월드 좌표로 표현됩니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ScreenPointToRay(screenPosition) end

-- 화면 픽셀 좌표를 카메라 viewport의 정규화 좌표로 바꿉니다.
---@param position sg.Vector3 @x/y의 표현 범위를 바꾸는 변환입니다. 월드의 물체 위치로 바꾸는 ScreenToWorldPoint와 다르며 z에는 카메라로부터의 깊이를 전달합니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ScreenToViewportPoint(position) end

-- 화면 픽셀 위치와 카메라로부터의 깊이를 월드 위치로 바꿉니다.
---@param position sg.Vector3 @x/y만으로 월드의 한 점이 결정되지 않으므로 z에 깊이를 줍니다. 이 z는 월드 Z축 좌표가 아닙니다. 화면 밖 좌표도 변환할 수 있으며 충돌 표면을 자동으로 찾지 않습니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ScreenToWorldPoint(position) end

-- 정규화된 viewport 위치를 통과하는 월드 Ray를 만듭니다.
---@param viewportPosition sg.Vector3 @x/y는 카메라 영역의 정규화 좌표이며 중앙은 0.5,0.5입니다. 입력 z는 무시되고 Ray는 near plane에서 출발합니다. Physics 검사는 별도 호출입니다.
---@return sg.Ray @Ray 하나를 반환하며 origin과 direction이 월드 좌표로 표현됩니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ViewportPointToRay(viewportPosition) end

-- 정규화된 viewport 좌표를 화면 픽셀 좌표로 바꿉니다.
---@param position sg.Vector3 @0,0은 카메라 viewport의 왼쪽 아래, 1,1은 오른쪽 위입니다. 화면 픽셀 원점과 viewport 위치가 같다고 항상 가정하지 않습니다. z는 카메라로부터의 깊이입니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ViewportToScreenPoint(position) end

-- 정규화된 viewport 위치와 깊이를 월드 위치로 바꿉니다.
---@param position sg.Vector3 @x/y는 카메라 영역에 대한 0 ~ 1 기준 좌표이고 z는 카메라에서의 거리입니다. 픽셀 수 1920 같은 값을 정규화 좌표로 대입하지 않습니다. 결과가 장애물 표면이라는 보장은 없습니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:ViewportToWorldPoint(position) end

-- 월드 위치를 화면 픽셀 좌표와 카메라 깊이로 바꿉니다.
---@param position sg.Vector3 @x/y는 화면 픽셀이고 z는 카메라로부터의 거리입니다. 뒤쪽 점이나 화면 밖 점도 반환될 수 있습니다. 반환값이 있다는 사실만으로 실제 가시성·가림 여부가 확인되지 않습니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:WorldToScreenPoint(position) end

-- 월드 위치를 카메라 viewport의 정규화 좌표와 깊이로 바꿉니다.
---@param position sg.Vector3 @x/y의 0 ~ 1은 카메라 영역 안을 나타내지만 물체가 다른 형상에 가려졌는지는 알려주지 않습니다. z와 화면 영역을 함께 검사하고 단순 좌표 변환을 visibility 판정으로 취급하지 않습니다.
---@return sg.Vector3 @Vector3 하나를 반환하며 x/y/z의 의미는 위의 입력·출력 공간 설명을 따릅니다. 성공 boolean과 결과를 두 값으로 반환하는 함수가 아닙니다.
function sg.Camera:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (CameraCaptureHandle)

---@class sg.CameraCaptureHandle @GameCamera.CaptureAsync 또는 SecondaryCamera.CaptureAsync 가 반환하는 요청 식별 토큰입니다. 이미지 자체나 성공 결과가 아닙니다. 크기·카메라·렌더 환경 검사에서 실패한 요청도 handle을 반환할 수 있으므로 반환 여부만으로 캡처 성공을 판정하지 않습니다.
sg.CameraCaptureHandle = class()



-- Auto Generated VGF Lua File (CameraController)

---@class sg.CameraController @CameraController는 화면을 출력하는 GameCamera에 사용할 구도를 제공합니다. 여러 구도가 있을 때 priority 가 선택에 영향을 주며, IsLive 로 현재 선택 상태를 읽습니다. 카메라 작업은 ClientScript에서 수행합니다.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field IsLive boolean @controller의 최근 활성 구도 판정 값을 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field priority integer @카메라 구도 선택의 우선순위를 읽거나 설정합니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.CameraController = class()

-- Follow와 Look At을 같은 대상으로 설정합니다.
---@param target sg.WorldEntity @Follow와 Look At 두 참조에 지정할 대상입니다. nil을 전달하면 해당 대상 참조를 해제합니다.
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

-- 위치를 따라갈 Follow 대상만 설정합니다.
---@param target sg.WorldEntity @Follow 참조에 지정할 대상입니다. nil을 전달하면 해당 대상 참조를 해제합니다.
function sg.CameraController:SetFollowTarget(target) end

-- 시선을 향할 Look At 대상만 설정합니다.
---@param target sg.WorldEntity @Look At 참조에 지정할 대상입니다. nil을 전달하면 해당 대상 참조를 해제합니다.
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

---@class sg.CameraService @출력 카메라를 얻거나 등록된 Controller를 찾고, 1인칭·3인칭·탑뷰·자유 카메라로 전환할 때 사용합니다. GameCamera 는 화면을 출력하고 CameraController 는 구도를 제공합니다. 서비스는 두 종류의 참조를 구분해서 반환합니다.
sg.CameraService = class()

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@param cameraName string @Scene Controller 객체의 정확한 이름입니다.
---@return sg.CameraController @CameraController 또는 nil · 조회 조건에 맞는 참조입니다. 없거나 역할 조건이 맞지 않으면 nil입니다.
function sg.CameraService:FindCameraController(cameraName) end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@return sg.CameraController[] @CameraController [ ]를 담은 table 또는 nil · Client의 등록 목록을 새 1기반 table로 반환합니다. Server는 nil입니다.
function sg.CameraService:GetCameraControllers() end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@return string @string · 인식한 권장 모드 이름 또는 빈 문자열입니다.
function sg.CameraService:GetCameraMode() end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@return sg.GameCamera @GameCamera 또는 nil · 조회 조건에 맞는 참조입니다. 없거나 역할 조건이 맞지 않으면 nil입니다.
function sg.CameraService:GetGameCamera() end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@return sg.CameraController @CameraController 또는 nil · 조회 조건에 맞는 참조입니다. 없거나 역할 조건이 맞지 않으면 nil입니다.
function sg.CameraService:GetLiveCameraController() end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@return sg.GameCamera @GameCamera 또는 nil · 조회 조건에 맞는 참조입니다. 없거나 역할 조건이 맞지 않으면 nil입니다.
function sg.CameraService:GetMainCamera() end

-- ServiceApi.cameraService 에서 얻은 CameraService를 ClientScript의 수명 함수 안에서 사용합니다. 화면과 Controller 등록은 각 Client의 상태입니다. Server에서 조회한 값을 다른 Client의 화면 상태로 해석하지 않습니다.
---@param mode string @아래 허용 목록의 모드 이름입니다.
---@return boolean @boolean · Client 본체의 true는 전환·활성화 요청 처리, false는 입력·대상 조건 실패입니다. Server에서 거부된 호출은 반환값이 없으며, 최종 화면 전환은 별도로 확인합니다.
function sg.CameraService:SetCameraMode(mode) end



-- Auto Generated VGF Lua File (Canvas)

---@class sg.Canvas @Canvas 컴포넌트의 현재 상태를 확인하는 참조입니다. ScreenCanvas·WorldCanvas는 Canvas를 가진 창작 객체이며, 이 타입은 그 안의 컴포넌트입니다. Script의 component.canvas 필드로 Canvas 컴포넌트를 연결합니다. Lua에서 이 타입을 생성해 Canvas 객체를 대신 만들지 않습니다.
---@field canvasRect sg.Rect @Canvas의 RectTransform 로컬 사각형을 읽습니다.
---@field gameEntity sg.GameEntity @
---@field isRootCanvas boolean @현재 Canvas가 루트 Canvas인지 확인합니다.
---@field name string @
---@field pixelRect sg.Rect @Canvas의 렌더링 영역을 픽셀 사각형으로 읽습니다.
---@field planeDistance number @Canvas가 카메라에서 생성되는 거리를 읽습니다.
---@field renderingDisplaySize sg.Vector2 @렌더 모드와 대상 디스플레이에 따른 Canvas 표시 크기를 읽습니다.
---@field scaleFactor number @Screen Space Canvas의 배율 설정을 읽거나 변경합니다.
---@field transform sg.Transform @
sg.Canvas = class()



-- Auto Generated VGF Lua File (CapsuleCollider)

---@class sg.CapsuleCollider @CapsuleCollider는 캡슐 모양의 충돌 형상입니다. 길이가 있는 둥근 몸체를 단순한 충돌 형상으로 표현할 때 사용합니다. Character의 이동·접지 제어 기능을 추가하는 API는 아닙니다. Collider는 보이는 Mesh를 만들지 않으며 Rigidbody의 힘·질량 설정과 구분합니다.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @객체 로컬 공간에서 캡슐 중심을 정합니다.
---@field direction integer @캡슐 길이가 놓이는 로컬 축을 선택합니다.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field height number @캡슐의 양쪽 반구를 포함한 전체 높이를 정합니다.
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field radius number @캡슐의 단면 반지름을 정합니다.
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

---@class sg.Character @Character는 월드에서 외형과 이동·상태를 갖는 객체입니다. Main Piece가 모델과 Animator를 제공하며, 기본 생성 메뉴로 Character만 만들었다고 Figure 외형까지 자동으로 준비되지는 않습니다. Character Guide 에서 생성과 외형 연결을 먼저 준비합니다.
---@field accelerationTime number @목표 이동 속도로 가속하는 시간 설정을 읽거나 서버에서 바꿉니다.
---@field activeSelf boolean @
---@field angularVelocity sg.Vector3 @
---@field animator sg.Animator @Character의 Main Piece가 제공하는 Animator 참조를 얻습니다.
---@field childCount integer @
---@field customProperties sg.CustomProperties @Character의 커스텀 속성 컨테이너 참조를 얻습니다.
---@field dashForceScale number @대시 충돌이 상대에게 주는 방향 성분의 힘 배율을 읽거나 서버에서 바꿉니다.
---@field eulerAngles sg.Vector3 @
---@field externalForceScale number @Character가 받는 특정 외력 경로의 배율을 읽거나 서버에서 바꿉니다.
---@field fallenGravityAcceleration number @Character의 순수 낙하 계산에 사용하는 기준 가속도 크기를 읽습니다.
---@field forward sg.Vector3 @
---@field friction number @접지용 물리 마찰 설정을 읽거나 서버에서 바꿉니다.
---@field hasPhysics boolean @
---@field health number @Character의 현재 체력을 읽거나 서버에서 변경합니다.
---@field isAppearanceReady boolean @초기 외형 준비 경로가 완료되었는지 읽습니다.
---@field isDashing boolean @대시 단계가 진행 중인지 읽습니다.
---@field isDead boolean @현재 상태가 Dead인지 읽습니다.
---@field isDown boolean @몸통이 기울어져 바닥에 누운 자세인지 읽습니다.
---@field isFalling boolean @점프 플래그가 아닌 Fall 상태를 확인합니다.
---@field isJumping boolean @점프 액션의 진행 플래그를 읽습니다.
---@field isKnockedDown boolean @넉백 또는 기상 중인지 읽습니다.
---@field isLanding boolean @현재 Character 상태가 Landed인지 읽습니다.
---@field IsModelVisible boolean @Character의 모델 숨김 설정이 해제되어 있는지 읽습니다.
---@field isNpc boolean @Character의 현재 NPC 분류 여부를 읽습니다.
---@field isRunning boolean @Character의 현재 상태가 Run인지 읽습니다.
---@field isWalking boolean @걷기 모드와 이동 애니 입력의 Walk 범위를 확인합니다.
---@field jumpMaxHeight number @점프 계산에 사용할 높이 설정을 읽거나 서버에서 바꿉니다.
---@field jumpMaxTime number @기준 높이에서의 점프 상승 시간을 읽거나 서버에서 바꿉니다.
---@field lastPlayerSpawnPoint sg.PlayerSpawnPoint @Character에 복사된 마지막 Spawn Point 참조를 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field mainPiece sg.Piece @
---@field mass number @
---@field maxFallSpeed number @Character의 낙하 속도 제한을 읽거나 서버에서 바꿉니다.
---@field maxHealth number @최대 체력을 읽거나 서버에서 변경합니다.
---@field name string @
---@field OnAttackMotionFinished sg.Events.SubscriptionEvent @Main Piece Figure의 공격 모션 종료를 받습니다.
---@field OnCharacterAppearanceReady sg.Events.CharacterEvent @초기 외형 준비 경로를 마친 Character를 받습니다.
---@field OnDashFinished sg.Events.SubscriptionEventArgs @대시 종료 Character를 받습니다.
---@field OnDashStarted sg.Events.SubscriptionEventArgs @대시 시작 Character를 받습니다.
---@field OnDead sg.Events.SubscriptionEventArgs @Dead 진입 효과를 처리한 뒤 해당 Character를 받습니다.
---@field OnDeadMotionFinished sg.Events.SubscriptionEventArgs @Dead 모션 감시가 종료 조건을 확인하면 해당 Character를 받습니다.
---@field OnFall sg.Events.SubscriptionEvent @Fall 상태 진입을 받습니다.
---@field OnHeadbutt sg.Events.SubscriptionEvent_Collider @이 Character의 대시 접촉에서 상대 Collider를 받습니다.
---@field OnHealthChanged sg.Events.SubscriptionEventArgs @체력 변경의 Character·이전·새 값을 받습니다.
---@field OnJump sg.Events.SubscriptionEvent @Jumping 상태 진입을 받습니다.
---@field OnLanding sg.Events.SubscriptionEvent @Landed 상태 진입을 받습니다.
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @
---@field OnMaxHealthChanged sg.Events.SubscriptionEventArgs @최대 체력 변경의 Character·이전·새 값을 받습니다.
---@field OnMoveToFinished sg.Events.SubscriptionEvent_CharacterMoveToResult @MoveTo가 종료될 때 결과 인수 하나를 받습니다.
---@field OnPieceAdded sg.Events.PieceEvent @
---@field OnPieceRemoved sg.Events.PieceEvent @
---@field OnStateChanged sg.Events.SubscriptionEventArgs @상태 값이 바뀌는 시점에 Character와 이전·새 상태를 받습니다.
---@field parent sg.GameEntity @
---@field pieces sg.Piece[] @
---@field player sg.Player @Character에 연결된 Player 참조를 읽습니다.
---@field position sg.Vector3 @
---@field previousState sg.CharacterStateType @최근 상태 전이의 직전 상태를 읽습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field rotationSpeed number @목표 방향으로 회전하는 각속도 설정을 읽거나 서버에서 바꿉니다.
---@field runSpeed number @이동 처리에서 사용하는 달리기 속도 설정을 읽거나 서버에서 바꿉니다.
---@field savePlayerSpawnPoint sg.PlayerSpawnPoint @Character에 복사된 저장 Spawn Point 참조를 읽습니다.
---@field startPlayerSpawnPoint sg.PlayerSpawnPoint @Character에 복사된 시작 Spawn Point 참조를 읽습니다.
---@field stopTime number @입력을 놓았을 때의 감속 시간 설정을 읽거나 서버에서 바꿉니다.
---@field SupportsUpperBodyAttack boolean @Main Piece Figure가 상체 공격 재생을 지원하는지 읽습니다.
---@field tags string[] @
---@field ui sg.CharacterUI @Character의 UI 표시 설정 객체를 얻습니다.
---@field up sg.Vector3 @
---@field useGravity boolean @
---@field velocity sg.Vector3 @
---@field walkSpeed number @걷기 입력 범위에서 사용하는 속도 설정을 읽거나 서버에서 바꿉니다.
sg.Character = class()

-- 서버 Player Character에 Buff를 적용하고 실제 인스턴스를 반환합니다.
---@param buff sg.Buff @적용할 Scene 인스턴스 또는 Buff 원본입니다.
---@return sg.Buff @반환 타입: Buff .
function sg.Character:AddBuff(buff) end

-- Character 하나에 폭발 중심에서 퍼지는 형태의 넉백 힘을 적용합니다. 반경 안의 모든 객체를 검색하거나 함께 호출하는 함수가 아닙니다.
---@param force number @externalForceScale을 곱하기 전 폭발력입니다.
---@param position sg.Vector3 @월드 폭발 중심입니다.
---@param radius number @영향 반경입니다. 0은 거리 감쇠 없는 형식입니다.
---@param upwardsModifier number @위쪽 힘 방향 보정값입니다. 보정하지 않을 때 0을 전달합니다.
---@param forceMode sg.ForceMode @힘 적용 모드입니다.
---@param maxForceSpeed number @선택적 넉백 속도 제한입니다. 생략·0 이하는 자동 예측입니다.
function sg.Character:AddExplosionForce(force,position,radius,upwardsModifier,forceMode,maxForceSpeed) end

-- Character 하나에 폭발 중심에서 퍼지는 형태의 넉백 힘을 적용합니다. 반경 안의 모든 객체를 검색하거나 함께 호출하는 함수가 아닙니다.
---@param force number @externalForceScale을 곱하기 전 폭발력입니다.
---@param position sg.Vector3 @월드 폭발 중심입니다.
---@param radius number @영향 반경입니다. 0은 거리 감쇠 없는 형식입니다.
---@param upwardsModifier number @위쪽 힘 방향 보정값입니다. 보정하지 않을 때 0을 전달합니다.
---@param forceMode sg.ForceMode @힘 적용 모드입니다.
function sg.Character:AddExplosionForce(force,position,radius,upwardsModifier,forceMode) end

-- 상태를 직접 바꾸지 않고 Character에 힘을 적용합니다.
---@param force sg.Vector3 @externalForceScale을 곱하기 전 힘 또는 속도 변화 벡터입니다. 의미는 ForceMode에 따릅니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
function sg.Character:AddForce(force,forceMode) end

-- 상태를 직접 바꾸지 않고 Character에 힘을 적용합니다.
---@param force sg.Vector3 @externalForceScale을 곱하기 전 힘 또는 속도 변화 벡터입니다. 의미는 ForceMode에 따릅니다.
---@param hitPosition sg.Vector3 @이 인자를 받는 3인자 호출 형식에서 필수입니다. 두 번째 형식의 월드 적용점입니다. 첫 번째 형식은 현재 무게중심을 사용합니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
function sg.Character:AddForce(force,hitPosition,forceMode) end

-- Character에 AddForce와 같은 힘 적용을 요청합니다.
---@param force sg.Vector3 @externalForceScale을 곱하기 전 힘 또는 속도 변화 벡터입니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
function sg.Character:AddForceTemporary(force,forceMode) end

-- Character에는 AddTorque가 공개되어 있지만 실제 토크를 적용하지 않습니다. Character 이동 처리가 회전을 관리하기 때문에 첫 호출에서 미지원 오류를 기록하고 끝납니다. 같은 Character 인스턴스의 이후 호출은 오류를 반복하지 않고 끝납니다.
---@param torque sg.Vector3 @토크 벡터입니다. Character에는 적용되지 않습니다.
---@param forceMode sg.ForceMode @힘 적용 방식입니다. 값을 바꾸어도 Character 토크 적용은 지원되지 않습니다.
function sg.Character:AddTorque(torque,forceMode) end

-- 현재 Main Figure의 MountPoint에 객체를 부착하고 Anchor 기준의 변환을 지정합니다.
---@param gameEntity sg.GameEntity @부착할 실제 인스턴스입니다. 자산 원본 자체를 전달하지 않습니다.
---@param mountPointId string @현재 Figure에서 조회할 정확한 지점 식별자입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId) end

-- 현재 Main Figure의 MountPoint에 객체를 부착하고 Anchor 기준의 변환을 지정합니다.
---@param gameEntity sg.GameEntity @부착할 실제 인스턴스입니다. 자산 원본 자체를 전달하지 않습니다.
---@param mountPointId string @현재 Figure에서 조회할 정확한 지점 식별자입니다.
---@param localPosition sg.Vector3 @Anchor 기준 위치입니다. 생략 시 영벡터입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition) end

-- 현재 Main Figure의 MountPoint에 객체를 부착하고 Anchor 기준의 변환을 지정합니다.
---@param gameEntity sg.GameEntity @부착할 실제 인스턴스입니다. 자산 원본 자체를 전달하지 않습니다.
---@param mountPointId string @현재 Figure에서 조회할 정확한 지점 식별자입니다.
---@param localPosition sg.Vector3 @Anchor 기준 위치입니다. 생략 시 영벡터입니다.
---@param localRotation sg.Vector3 @Anchor 기준 Euler 각도입니다. 생략 시 영벡터입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition,localRotation) end

-- 현재 Main Figure의 MountPoint에 객체를 부착하고 Anchor 기준의 변환을 지정합니다.
---@param gameEntity sg.GameEntity @부착할 실제 인스턴스입니다. 자산 원본 자체를 전달하지 않습니다.
---@param mountPointId string @현재 Figure에서 조회할 정확한 지점 식별자입니다.
---@param localPosition sg.Vector3 @Anchor 기준 위치입니다. 생략 시 영벡터입니다.
---@param localRotation sg.Vector3 @Anchor 기준 Euler 각도입니다. 생략 시 영벡터입니다.
---@param localScale sg.Vector3 @Anchor 기준 배율입니다. 생략 시 (1, 1, 1)입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:AttachToMountPoint(gameEntity,mountPointId,localPosition,localRotation,localScale) end

-- Character에 짧은 피격 반응과 적용점 힘을 요청합니다.
---@param force sg.Vector3 @externalForceScale을 곱하기 전 힘 벡터입니다.
---@param hitPosition sg.Vector3 @힘을 적용할 월드 위치입니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
function sg.Character:Bounce(force,hitPosition,forceMode) end

-- 진행 중인 Bounce 를 종료합니다. 활성 Bounce가 있으면 선속도·각속도를 비우고 Bounce의 이동 잠금을 해제합니다. Dead인 Character 또는 활성 Bounce가 없는 Character에서는 Bounce 종료 처리를 하지 않습니다.
function sg.Character:CancelBounce() end

-- 진행 중인 대시의 취소 전환을 시도합니다.
---@return boolean @현재 인스턴스의 상태 전환이 일어나면 true, 취소 대상이나 전환이 없으면 false입니다.
function sg.Character:CancelDash() end

-- Character의 넉백 처리를 취소하고 물리 상태를 정리합니다.
function sg.Character:CancelKnockBack() end

-- 현재 활성 MoveTo 명령을 취소합니다.
function sg.Character:CancelMoveTo() end

-- 현재 인스턴스에서 대시 시작 조건을 조회합니다.
---@return boolean @검사한 시작 조건을 만족하면 true입니다. 실제 시작 성공은 TryDash 반환값으로 확인합니다.
function sg.Character:CanDash() end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Character:CastByType(type) end

-- Figure의 override 슬롯에 사용할 AnimationClip을 교체합니다.
---@param overrideName string @실제 Controller에 있는 원본 clip 슬롯 이름입니다.
---@param clip sg.AnimationClip @첫 교체 형식에서 사용할 원본 참조입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:ChangeAnimClip(overrideName,clip) end

-- Figure의 override 슬롯에 사용할 AnimationClip을 교체합니다.
---@param overrideName string @실제 Controller에 있는 원본 clip 슬롯 이름입니다.
---@param key string @문자열 교체 형식에서 Figure의 Inner Animation List를 조회할 키입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:ChangeAnimClip(overrideName,key) end

-- Character의 Main Figure에서 같은 슬롯의 모델 콘텐츠를 교체합니다.
---@param partAsset sg.FigurePart @같은 Slot Id와 교체할 콘텐츠를 가진 원본입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:ChangePart(partAsset) end

-- 상태별 조건을 확인한 뒤 수동 상태 전환을 요청합니다.
---@param state sg.CharacterStateType @요청할 상태입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:ChangeState(state) end

-- 서버에서 Dead를 해제하고 자동 이동 상태로 돌아갑니다.
---@return boolean @서버 본체에서 Dead 해제가 완료되면 true 입니다. Dead가 아니거나, Health와 MaxHealth가 모두 0 이하이거나, 상태 해제가 실패하면 false 입니다.
function sg.Character:ClearDead() end

-- 
function sg.Character:ClearVelocity() end

-- 서버에서 Character를 파괴합니다.
function sg.Character:Destroy() end

-- 현재 Main Figure의 MountPoint에 직접 부착된 객체를 해제합니다.
---@param gameEntity sg.GameEntity @현재 Figure의 지점에서 해제할 직접 부착 객체입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:DetachFromMountPoint(gameEntity) end

-- 보유 중인 Equip Item을 Character에 장착합니다.
---@param item sg.Item @보유 중인 실제 Equip Item 인스턴스입니다.
---@return boolean @반환 타입: boolean.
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

-- 지정한 효과 ID와 일치하는 첫 Buff를 찾습니다.
---@param buffId string @찾을 Buff ID입니다. 객체 이름이나 그룹 ID가 아닙니다.
---@return sg.Buff @반환 타입: Buff .
function sg.Character:GetBuff(buffId) end

-- 현재 Character에 적용된 Buff 참조 목록을 읽습니다.
---@return sg.Buff[] @반환 타입: table.
function sg.Character:GetBuffs() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.Character:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.Character:GetChildren() end

-- 현재 장착 목록의 첫 Item을 읽습니다.
---@return sg.Item @반환 타입: Item .
function sg.Character:GetEquippedItem() end

-- Character 접지 마찰의 결합 방식을 읽습니다.
---@return sg.PhysicMaterialCombine @반환 타입: PhysicMaterialCombine .
function sg.Character:GetFrictionCombine() end

-- 가장 최근 장착 커밋에서 기록한 Item 참조를 읽습니다.
---@return sg.Item @반환 타입: Item .
function sg.Character:GetLatestEquippedItem() end

-- Character의 현재 Main Piece Figure에서 준비된 MountPoint를 조회합니다.
---@param mountPointId string @대상 Figure에 등록된 정확한 지점 식별자입니다.
---@return sg.MountPoint @반환 타입: MountPoint .
function sg.Character:GetMountPoint(mountPointId) end

-- 현재 이동 입력에서 계산한 방향을 읽습니다.
---@return sg.Vector3 @반환 타입: Vector3 .
function sg.Character:GetMoveDirection() end

-- 현재 이동 의도에 붙은 상태 값을 읽습니다.
---@return sg.CharacterMoveState @반환값은 CharacterMoveState 객체 하나입니다.
function sg.Character:GetMoveState() end

-- 
---@param pieceName string @
---@return sg.Piece @
function sg.Character:GetPiece(pieceName) end

-- 현재 Character 상태 값을 읽습니다.
---@return sg.CharacterStateType @반환 타입: CharacterStateType .
function sg.Character:GetState() end

-- 현재 인스턴스에서 해당 상태가 사용 가능하게 설정됐는지 읽습니다.
---@param state sg.CharacterStateType @허용 설정을 읽을 enum 값입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:GetStateEnabled(state) end

-- 현재 Character 목록에 해당 효과 ID가 있는지 확인합니다.
---@param buffId string @존재 여부를 확인할 정확한 Buff ID입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:HasBuff(buffId) end

-- 이동 시스템이 받아들인 이동 의도가 있는지 조회합니다.
---@return boolean @현재 처리된 이동 의도가 있으면 true, 없으면 false입니다.
function sg.Character:HasMoveIntent() end

-- 
---@param pieceName string @
---@return boolean @
function sg.Character:HasPiece(pieceName) end

-- Main Piece Figure에 애니메이션 키가 등록되어 있는지 읽습니다.
---@param key string @같은 Main Piece Figure에서 사용하는 등록 키입니다.
---@return boolean @반환 타입: boolean.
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

-- 현재 인스턴스에서 조작 전체 차단 플래그가 켜져 있는지 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsControlBlocked() end

-- Character의 물리 처리에서 중력을 강제하는 설정인지 조회합니다.
---@return boolean @저장된 중력 강제 정책입니다.
function sg.Character:IsForcesGravity() end

-- Character 이동 처리가 보관하는 현재 접지 상태를 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsGrounded() end

-- 지정한 Item 인스턴스가 현재 장착 목록에 있는지 확인합니다.
---@param item sg.Item @장착 여부를 확인할 정확한 인스턴스입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsItemEquipped(item) end

-- 현재 Main Figure의 공격 모션 감시 플래그를 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsItemInUse() end

-- 목표 위치 이동 명령이 현재 활성화되어 있는지 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsMoveToActive() end

-- 접지 후 정지 조건에 따른 자동 기상 허용 설정을 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsPhysicsAutoGettingUp() end

-- Main Piece Figure에서 등록 애니메이션 키가 재생 중으로 추적되는지 읽습니다.
---@param key string @같은 Main Piece Figure에서 사용하는 등록 키입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsRegisteredAnimationPlaying(key) end

-- 현재 상태가 지정한 Character 상태와 같은지 검사합니다.
---@param state sg.CharacterStateType @현재 상태와 비교할 enum 값입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsState(state) end

-- 현재 Character의 걷기 모드 허용 여부를 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.Character:IsWalkEnabled() end

-- Character에 점프 요청을 보냅니다. 호출 자체가 즉시 공중으로 이동하거나 점프 성공 bool을 반환하는 것은 아닙니다.
function sg.Character:Jump() end

-- Character에 넉백 힘을 적용하고 넉백 복구 처리를 시작합니다.
---@param force sg.Vector3 @externalForceScale을 곱한 뒤 아래 방향 y를 제거할 힘 벡터입니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
function sg.Character:KnockBack(force,forceMode) end

-- Character에 넉백 힘을 적용하고 넉백 복구 처리를 시작합니다.
---@param force sg.Vector3 @externalForceScale을 곱한 뒤 아래 방향 y를 제거할 힘 벡터입니다.
---@param forceMode sg.ForceMode @힘 모드 입니다.
---@param maxForceSpeed number @양수는 넉백 속도 제한값이며 실제 최소 기준은 2입니다. 생략 또는 0 이하는 자동 예측입니다.
function sg.Character:KnockBack(force,forceMode,maxForceSpeed) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Character:LookAt(targetPosition) end

-- 직접 이동 입력을 지정합니다.
---@param direction sg.Vector3 @월드 x·z 평면에서 이동할 방향입니다. y는 사용하지 않습니다.
function sg.Character:Move(direction) end

-- Character를 목표 위치로 이동시키는 명령을 시작합니다.
---@param position sg.Vector3 @유한한 월드 목표 좌표입니다.
function sg.Character:MoveTo(position) end

-- Character를 목표 위치로 이동시키는 명령을 시작합니다.
---@param position sg.Vector3 @유한한 월드 목표 좌표입니다.
---@param acceptanceRadius number @도착을 허용할 평면 반경입니다. 두 번째 인수 생략 시 0.1입니다.
function sg.Character:MoveTo(position,acceptanceRadius) end

-- 수집한 Character 파츠의 재질 슬롯을 하나의 등록 Material로 교체합니다.
---@param material sg.Material @유효한 실행 등록 ID를 가진 관리되는 Material 참조입니다.
function sg.Character:OverrideMaterialOnAllParts(material) end

-- Main Piece Figure에 상체 또는 기본 공격 모션을 시작하도록 요청합니다. isUpperAttack을 생략하면 true이며, 상체 공격을 지원하지 않는 Figure는 기본 공격으로 보정합니다. 기본 공격을 요청하려면 false를 명시합니다.
---@param isUpperAttack boolean @상체 공격이면 true, 기본 공격이면 false. 생략 시 true이며 상체 공격 미지원 Figure는 기본 공격으로 보정합니다.
---@return boolean @boolean 하나를 반환하며 시작 처리 결과입니다. Main Piece가 Figure가 아니거나 재생을 시작할 수 없으면 false입니다. true도 서버 승인·타격 성공·모션 종료를 뜻하지 않습니다.
function sg.Character:PlayAttackMotion(isUpperAttack) end

-- Main Piece Figure에 상체 또는 기본 공격 모션을 시작하도록 요청합니다. isUpperAttack을 생략하면 true이며, 상체 공격을 지원하지 않는 Figure는 기본 공격으로 보정합니다. 기본 공격을 요청하려면 false를 명시합니다.
---@return boolean @boolean 하나를 반환하며 시작 처리 결과입니다. Main Piece가 Figure가 아니거나 재생을 시작할 수 없으면 false입니다. true도 서버 승인·타격 성공·모션 종료를 뜻하지 않습니다.
function sg.Character:PlayAttackMotion() end

-- Figure에 등록된 키의 애니메이션 재생을 요청합니다.
---@param key string @같은 Figure에 이미 등록된 키입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:PlayRegisteredAnimation(key) end

-- Figure에 등록된 키의 애니메이션 재생을 요청합니다.
---@param key string @같은 Figure에 이미 등록된 키입니다.
---@param mode sg.RegisteredAnimationMode @세 인수 형식에서 이번 재생에 적용할 모드입니다.
---@param hold boolean @세 인수 형식에서 자동 정지 타이머 사용 여부를 정합니다.
---@return boolean @반환 타입: boolean.
function sg.Character:PlayRegisteredAnimation(key,mode,hold) end

-- Figure에 등록 키와 AnimationClip·모드·hold 설정을 저장합니다.
---@param key string @이 Figure에 저장할 비어 있지 않은 키입니다.
---@param mode sg.RegisteredAnimationMode @Base·Upper·Force 중 재생 모드입니다.
---@param clip sg.AnimationClip @등록할 AnimationClip입니다.
---@param hold boolean @선택 인수입니다. 생략 시 false입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:RegisterAnimation(key,mode,clip,hold) end

-- Figure에 등록 키와 AnimationClip·모드·hold 설정을 저장합니다.
---@param key string @이 Figure에 저장할 비어 있지 않은 키입니다.
---@param mode sg.RegisteredAnimationMode @Base·Upper·Force 중 재생 모드입니다.
---@param clip sg.AnimationClip @등록할 AnimationClip입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:RegisterAnimation(key,mode,clip) end

-- 서버 Player Character에서 적용된 Buff 인스턴스를 제거하고 파괴합니다.
---@param buff sg.Buff @이 Character에 적용된 실제 Scene 인스턴스입니다.
function sg.Character:RemoveBuff(buff) end

-- 서버에서 Character의 속도·자세와 이동 모터의 평면 속도 캐시를 초기화합니다.
function sg.Character:ResetPhysicsState() end

-- 현재 Player Character를 지정 Spawn Point에서 재생성하도록 요청합니다.
---@param spawnPoint sg.PlayerSpawnPoint @재생성 위치·방향의 기준 지점입니다. nil이나 생략을 지원 입력으로 사용하지 않습니다.
function sg.Character:Respawn(spawnPoint) end

-- 서버에서 Character 이동 초기화 때 저장한 질량으로 복구합니다.
function sg.Character:RestoreMass() end

-- 전체 파츠 교체 때 저장한 Renderer 재질 배열을 복원합니다.
function sg.Character:RestoreMaterialOnAllParts() end

-- Figure 슬롯의 명시적 애니메이션 교체를 해제합니다.
---@param overrideName string @실제 Controller에 있는 원본 clip 슬롯 이름입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:RevertAnimClip(overrideName) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.Character:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.Character:SetActive(active) end

-- 서버에서 Character 조작을 차단하거나 다시 허용합니다.
---@param blocked boolean @true는 조작을 차단하고 false는 차단을 풉니다.
function sg.Character:SetControlBlocked(blocked) end

-- 현재 Character의 새 대시 시작 차단 플래그를 설정합니다.
---@param blocked boolean @true는 새 일반 대시 시작을 차단하고 false는 이 차단 플래그를 풉니다.
function sg.Character:SetDashBlocked(blocked) end

-- Character가 바라보는 수평 방향을 즉시 설정합니다.
---@param direction sg.Vector3 @바라볼 월드 방향입니다. y는 버리고 x·z를 정규화합니다.
function sg.Character:SetFacing(direction) end

-- Character의 물리 처리에서 중력 강제 여부를 설정합니다.
---@param enabled boolean @true로 해당 물리 처리의 중력 강제를 허용하거나 false로 기존 중력 설정을 존중합니다.
function sg.Character:SetForcesGravity(enabled) end

-- 서버에서 Character 접지용 마찰의 결합 방식을 설정합니다.
---@param combine sg.PhysicMaterialCombine @접지용 마찰 결합 방식입니다.
function sg.Character:SetFrictionCombine(combine) end

-- 현재 인스턴스의 Character 모델을 감추거나 감추기 전 표시 설정으로 복구합니다. 1인칭 시점처럼 모델이 화면을 가릴 때 사용할 수 있으며 Character를 비활성화하거나 Collider를 제거하지 않습니다. 이 설정은 호출한 실행 환경의 표시에 적용되므로 다른 Client의 표시도 바꾸려면 각 Client에서 호출합니다.
---@param visible boolean @false는 모델을 감추고 true는 감추기 전 설정으로 복구합니다.
function sg.Character:SetModelVisible(visible) end

-- 서버에서 Character의 일반 이동 갱신 잠금을 설정합니다.
---@param locked boolean @true는 일반 이동 갱신을 잠그고 false는 그 잠금을 풉니다.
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

-- 물리 상태에서 쓰러진 Character의 자동 기상 전이를 허용하거나 끕니다.
---@param autoGettingUp boolean @true로 허용, false로 비활성화합니다. 생략하거나 nil을 전달하지 않습니다.
function sg.Character:SetPhysicsAutoGettingUp(autoGettingUp) end

-- Character의 기본 회전 방향을 결정하는 방식을 선택합니다.
---@param mode integer @0=None, 1=MoveDirection, 2=CameraDirection입니다.
function sg.Character:SetRotateMode(mode) end

-- 현재 인스턴스에서 상태의 허용 여부를 바꿉니다.
---@param state sg.CharacterStateType @허용 여부를 바꿀 상태입니다. None은 변경하지 않습니다.
---@param enabled boolean @true는 허용, false는 비활성화입니다.
function sg.Character:SetStateEnabled(state,enabled) end

-- 지정 시간 동안 사용할 임시 바라보기 방향을 설정합니다.
---@param direction sg.Vector3 @임시로 바라볼 월드 평면 방향입니다. y는 제외합니다.
---@param time number @회전 갱신에서 사용할 유지 시간(초)입니다.
function sg.Character:SetTargetVector(direction,time) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.Character:SetTransform(position,rotation) end

-- 다음 공격 모션에 사용할 상체 공격 여부를 설정합니다.
---@param useUpperBody boolean @다음 공격에 상체 형식을 사용할지 정합니다.
function sg.Character:SetUpperBodyAttack(useUpperBody) end

-- 걷기 속도 범위를 사용할 수 있는 모드를 켜거나 끕니다.
---@param enabled boolean @true로 허용, false로 비활성화합니다. 생략하거나 nil을 전달하지 않습니다.
function sg.Character:SetWalkEnabled(enabled) end

-- 직접 이동과 활성 MoveTo 명령을 멈춥니다.
function sg.Character:Stop() end

-- Figure의 등록형 애니메이션 모드를 모두 정지합니다.
function sg.Character:StopAllRegisteredAnimations() end

-- Figure의 등록 애니메이션 키를 정지합니다.
---@param key string @실제로 재생한 등록 키입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:StopRegisteredAnimation(key) end

-- 
function sg.Character:SyncTransform() end

-- 서버에서 유효한 Character를 지정한 월드 위치로 즉시 이동시킵니다. 위치만 전달하면 현재 회전을 유지하고, 회전을 함께 전달하면 그 회전도 적용합니다. Client 등 서버가 아닌 실행 위치에서는 값을 반환하지 않으므로, 그 경우를 false 반환으로 해석하거나 if not 분기로 처리하면 안 됩니다. 서버에서 받은 true 는 이 호출의 이동 처리가 성공했음을 뜻합니다.
---@param position sg.Vector3 @적용할 월드 위치입니다.
---@return boolean @서버에서 이동 처리가 성공하면 true , 이동하지 못하면 false 입니다.
function sg.Character:Teleport(position) end

-- 서버에서 유효한 Character를 지정한 월드 위치로 즉시 이동시킵니다. 위치만 전달하면 현재 회전을 유지하고, 회전을 함께 전달하면 그 회전도 적용합니다. Client 등 서버가 아닌 실행 위치에서는 값을 반환하지 않으므로, 그 경우를 false 반환으로 해석하거나 if not 분기로 처리하면 안 됩니다. 서버에서 받은 true 는 이 호출의 이동 처리가 성공했음을 뜻합니다.
---@param position sg.Vector3 @적용할 월드 위치입니다.
---@param rotation sg.Quaternion @함께 적용할 월드 회전입니다. 생략하면 현재 회전을 사용합니다.
---@return boolean @서버에서 이동 처리가 성공하면 true , 이동하지 못하면 false 입니다.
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

-- 대시 상태로 전환을 시도합니다.
---@return boolean @현재 인스턴스에서 상태가 바뀌면 true, 조건 불충족이나 동일 상태이면 false입니다.
function sg.Character:TryDash() end

-- 장착된 Item을 해제하고 필요하면 파괴합니다.
---@param item sg.Item @해제할 현재 장착 인스턴스입니다.
---@param destroy boolean @선택 인수입니다. 기본 false이며 true이면 해제 후 파괴합니다.
function sg.Character:UnEquipItem(item,destroy) end

-- 장착된 Item을 해제하고 필요하면 파괴합니다.
---@param item sg.Item @해제할 현재 장착 인스턴스입니다.
function sg.Character:UnEquipItem(item) end

-- Figure의 애니메이션 등록 키를 해제합니다.
---@param key string @이 Figure에서 해제할 등록 키입니다.
---@return boolean @반환 타입: boolean.
function sg.Character:UnregisterAnimation(key) end

-- Item 한 개를 사용하는 서버 처리를 요청합니다.
---@param item sg.Item @사용할 Item 인스턴스입니다. Equip Item은 이 Character가 현재 장착한 동일 인스턴스여야 합니다.
function sg.Character:UseItem(item) end

-- 지정한 개수만큼 차감하는 한 번의 Item 사용을 요청합니다.
---@param item sg.Item @사용할 Item 인스턴스입니다. Equip Item은 이 Character가 현재 장착한 동일 인스턴스여야 합니다.
---@param count integer @1 이상의 사용 개수입니다. 사용 시 차감 설정이 켜졌을 때 한 번에 차감합니다.
function sg.Character:UseItems(item,count) end

-- 기본 공격 모션을 시작하지 않고 지정한 개수만큼 차감하는 한 번의 Item 사용을 요청합니다.
---@param item sg.Item @사용하려는 실제 Item 인스턴스입니다. Equip Item은 이 Character에 장착된 인스턴스를 전달합니다.
---@param count integer @한 번의 사용에서 차감할 개수입니다. 1 이상이어야 합니다.
function sg.Character:UseItemsWithoutMotion(item,count) end

-- 기본 공격 모션을 시작하지 않고 Item 한 개의 사용을 요청합니다.
---@param item sg.Item @사용하려는 실제 Item 인스턴스입니다. Equip Item은 이 Character에 장착된 인스턴스를 전달합니다.
function sg.Character:UseItemWithoutMotion(item) end



-- Auto Generated VGF Lua File (CharacterInputActionState)

---@class sg.CharacterInputActionState @CharacterInputController가 처리한 한 액션의 상태를 담는 값 타입입니다. 실제 컨트롤러에서 얻은 CharacterInputSnapshot의 jump, dash, action1, action2, action3 값이 이 타입입니다. 한 액션의 눌림, 유지 시간과 처리 횟수를 비교할 때 사용합니다.
---@field isPressed boolean @해당 액션의 유지 중인 눌림 기록을 읽습니다.
---@field lastPressTime number @최근 Press를 처리한 시각을 읽습니다.
---@field lastReleaseTime number @최근 해제 처리를 기록한 시각을 읽습니다.
---@field pressCount integer @처리된 Press 알림의 누적 횟수를 읽습니다.
---@field pressedTime number @눌림이 유지된 것으로 기록된 경과 시간을 읽습니다.
---@field state sg.ButtonState @마지막으로 처리한 버튼 상태를 읽습니다.
sg.CharacterInputActionState = class()

-- constructor ()
---@return sg.CharacterInputActionState
---@overload fun():sg.CharacterInputActionState
function sg.CharacterInputActionState.New() end



-- Auto Generated VGF Lua File (CharacterInputController)

---@class sg.CharacterInputController @로컬 Player의 이동·점프·대시 입력을 해석하는 WorldEntity입니다. InputService의 입력 설정을 만들거나 Player를 대신하는 타입이 아닙니다. Lua는 설정과 상태 조회를 맡고, 실제 이동 및 액션 전달은 컨트롤러가 처리합니다.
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

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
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

-- 현재 저장된 X 반전 설정을 boolean 하나로 반환합니다. 지금 입력이 왼쪽인지 오른쪽인지, 실제 이동 방향이 어느 쪽인지 알려 주는 함수가 아닙니다. 입력이 없거나 전체 입력 처리가 꺼져 있어도 설정값을 읽습니다.
---@return boolean @boolean 값 하나입니다. 현재 반전 설정이며 실제 입력 방향이 아닙니다.
function sg.CharacterInputController:GetInvertX() end

-- 현재 저장된 Y 반전 설정을 boolean 하나로 반환합니다. 이 값은 전후 입력 반전 설정이며 월드 Y방향 속도나 높이값을 나타내지 않습니다. 입력 장치 상태를 읽거나 이동 갱신을 실행하지 않습니다.
---@return boolean @boolean 값 하나입니다. 현재 반전 설정이며 실제 입력 방향이 아닙니다.
function sg.CharacterInputController:GetInvertY() end

-- 저장된 이동·액션·클릭 상태를 값으로 복사해 반환합니다. 호출 자체가 입력 장치를 갱신하거나 Character를 움직이지 않습니다. 변수에 보관한 복사본은 이후 입력에 따라 자동으로 바뀌지 않으므로 새 상태가 필요하면 다시 호출합니다.
---@return sg.CharacterInputSnapshot @CharacterInputSnapshot 값 하나입니다. JSON 문자열이나 새 입력 이벤트를 반환하지 않습니다.
function sg.CharacterInputController:GetLastSnapshot() end

-- 저장된 CharacterInputMoveMode를 반환합니다. 입력을 갱신하지 않으며 실제 이동 방향을 반환하는 함수도 아닙니다. 정상적으로 사용하는 값은 CameraRelative, CharacterRelative, WorldRelative입니다.
---@return sg.CharacterInputMoveMode @CharacterInputMoveMode 값 하나입니다. 스냅샷의 int 필드와 구분합니다.
function sg.CharacterInputController:GetMoveMode() end

-- 컨트롤러가 현재 보관한 대상 참조를 반환합니다. 자동 모드에서도 호출할 때마다 로컬 Player의 Character를 새로 찾지는 않습니다. 초기 준비가 늦었거나 대상을 비운 경우 nil일 수 있습니다.
---@return sg.Character @현재 보관한 Character 또는 nil 하나입니다. 조회 자체는 대상을 다시 찾지 않습니다.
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

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 보조 액션 1 활성 설정의 bool 값입니다. SetAction1Enabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsAction1Enabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 보조 액션 2 활성 설정의 bool 값입니다. SetAction2Enabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsAction2Enabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 보조 액션 3 활성 설정의 bool 값입니다. SetAction3Enabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsAction3Enabled() end

-- 현재 클릭 이동 설정을 bool로 반환합니다. true는 현재 클릭 중·이동 중·도착 성공을 뜻하지 않습니다. 입력·해석 카메라·Collider·대상 Character의 준비 조건은 별도입니다.
---@return boolean @bool 값 하나입니다. 클릭 이동의 처리 설정입니다.
function sg.CharacterInputController:IsClickMoveEnabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 Dash 액션 활성 설정의 bool 값입니다. SetDashActionEnabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsDashActionEnabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 입력 전체 활성 설정의 bool 값입니다. EnableInput 로 설정을 바꿉니다.
function sg.CharacterInputController:IsInputEnabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 Jump 액션 활성 설정의 bool 값입니다. SetJumpActionEnabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsJumpActionEnabled() end

-- 저장된 활성 설정만 읽습니다. 기기의 현재 입력이나 Character 행동 성공을 조회하지 않습니다.
---@return boolean @현재 이동 처리 활성 설정의 bool 값입니다. SetMoveEnabled 로 설정을 바꿉니다.
function sg.CharacterInputController:IsMoveEnabled() end

-- 
---@param targetPosition sg.Vector3 @
function sg.CharacterInputController:LookAt(targetPosition) end

-- X 반전 설정을 false로 만듭니다. 이전에 저장한 사용자 설정이나 Inspector의 초기값으로 되돌리는 함수가 아닙니다. Y 반전 설정은 바꾸지 않습니다.
function sg.CharacterInputController:ResetInvertX() end

-- SetInvertXY(false)와 같은 의미로 X와 Y를 모두 false로 만듭니다. 호출 전의 서로 다른 X/Y 조합을 복원하지 않으며 Scene 원본이나 사용자 선호를 다시 읽지도 않습니다.
function sg.CharacterInputController:ResetInvertXY() end

-- Y 반전 설정만 false로 만듭니다. X는 유지되므로 두 축을 모두 초기화하려면 ResetInvertXY를 사용합니다. 기존 사용자 설정을 기억하거나 저장소에서 불러오는 함수는 아닙니다.
function sg.CharacterInputController:ResetInvertY() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.CharacterInputController:Rotate(eulerAngles) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetAction1Enabled(enabled) end

-- 보조 액션 1으로 기록할 입력 Action 이름을 바꿉니다. 기본 이름은 공백을 포함한 Action 1입니다. Jump·Dash 또는 다른 보조 액션과 같은 이름을 사용하면 먼저 일치한 액션으로 기록될 수 있으므로 이름을 구분합니다.
---@param actionName string @입력 설정에 이미 존재하는 고유 Button Action 이름
function sg.CharacterInputController:SetAction1Name(actionName) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetAction2Enabled(enabled) end

-- 보조 액션 2로 기록할 입력 Action 이름을 바꿉니다. 기본 이름은 공백을 포함한 Action 2입니다. Jump·Dash 또는 다른 보조 액션과 같은 이름을 사용하면 먼저 일치한 액션으로 기록될 수 있으므로 이름을 구분합니다.
---@param actionName string @입력 설정에 이미 존재하는 고유 Button Action 이름
function sg.CharacterInputController:SetAction2Name(actionName) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetAction3Enabled(enabled) end

-- 보조 액션 3으로 기록할 입력 Action 이름을 바꿉니다. 기본 이름은 공백을 포함한 Action 3입니다. Jump·Dash 또는 다른 보조 액션과 같은 이름을 사용하면 먼저 일치한 액션으로 기록될 수 있으므로 이름을 구분합니다.
---@param actionName string @입력 설정에 이미 존재하는 고유 Button Action 이름
function sg.CharacterInputController:SetAction3Name(actionName) end

-- 
---@param active boolean @
function sg.CharacterInputController:SetActive(active) end

-- true는 클릭 이동 처리를 허용하는 설정입니다. 실제 클릭을 만들거나 목적지를 지정하는 호출이 아닙니다. 입력 알림, 해석 카메라와 Raycast에 맞는 실제 Collider가 별도로 있어야 합니다.
---@param enabled boolean @true는 처리 허용, false는 처리 해제
function sg.CharacterInputController:SetClickMoveEnabled(enabled) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetDashActionEnabled(enabled) end

-- 대시 입력으로 해석할 Action 이름을 바꿉니다. 이름이 맞는 Press를 기록한 뒤 대상이 존재하고 대시 시작 조건을 통과할 때 동작을 요청합니다. dash.pressCount 증가는 입력 처리 기록이며 대시 시작·충돌 성공을 뜻하지 않습니다.
---@param actionName string @입력 설정에 이미 존재하는 고유 Button Action 이름
function sg.CharacterInputController:SetDashActionName(actionName) end

-- 이동 입력의 좌우 축에 적용하는 boolean 설정입니다. true이면 입력의 x 부호를 바꿔 이동 애니메이션 입력과 월드 방향 계산으로 넘깁니다. Y 반전 설정은 바꾸지 않습니다.
---@param enabled boolean @true는 해당 축 반전, false는 반전하지 않음
function sg.CharacterInputController:SetInvertX(enabled) end

-- 하나의 boolean 값을 X와 Y 반전 설정에 함께 대입합니다. true는 두 축 모두 반전, false는 두 축 모두 반전하지 않음입니다. X와 Y에 서로 다른 boolean 두 개를 받는 함수가 아닙니다.
---@param enabled boolean @true는 해당 축 반전, false는 반전하지 않음
function sg.CharacterInputController:SetInvertXY(enabled) end

-- 이동 입력의 전후 축에 적용하는 boolean 설정입니다. true이면 입력의 y 부호를 바꿔 이후 이동 계산에 사용합니다. 여기서 Y는 2차원 입력의 전후 축이며 월드 높이축을 반전하는 설정이 아닙니다. X 반전 설정은 유지합니다.
---@param enabled boolean @true는 해당 축 반전, false는 반전하지 않음
function sg.CharacterInputController:SetInvertY(enabled) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetJumpActionEnabled(enabled) end

-- 점프 입력으로 해석할 Action 이름을 바꿉니다. 설정한 이름의 Press를 처리하면 jump 상태를 기록한 다음 대상 Character에 점프를 요청합니다. 이름을 바꿨다는 사실이 실제 점프 가능 상태를 만들거나 성공을 보장하지는 않습니다.
---@param actionName string @입력 설정에 이미 존재하는 고유 Button Action 이름
function sg.CharacterInputController:SetJumpActionName(actionName) end

-- 설정값을 바꿉니다.
---@param enabled boolean @true는 처리 허용 설정, false는 해당 처리 비활성 설정
function sg.CharacterInputController:SetMoveEnabled(enabled) end

-- CameraRelative는 해석 카메라의 수평 전방·오른쪽, CharacterRelative는 대상 Character의 수평 전방·오른쪽, WorldRelative는 월드 XZ축을 기준으로 입력을 해석합니다. 각각 입력 반전을 적용한 두 축을 합성하고 Y를0으로 만든 뒤 정규화합니다.
---@param moveMode sg.CharacterInputMoveMode @이름이 확인된 이동 기준 상수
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

-- Character를 넘기면 기존 대상과의 연결을 해제하고 새 Character를 수동 대상으로 보관합니다. 이 호출은 대상 참조만 바꾸며 새 대상의 입력 설정이나 계층 구조까지 자동으로 바꾸지 않습니다. 따라서 참조 지정만으로 다른 Character의 완전한 조작권 이전을 구성하지 않습니다.
---@param target sg.Character @Character이면 수동 대상, nil이면 로컬 Player의 현재 Character를 즉시 확인하는 자동 모드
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

---@class sg.CharacterInputSnapshot @CharacterInputController가 저장한 이동·버튼·클릭 처리 기록을 값으로 복사해 전달하는 타입입니다. 실제 기록은 GetLastSnapshot()에서 얻습니다. JSON 문자열이나 매 프레임 새로 발생한 입력 이벤트 목록이 아닙니다.
---@field action1 sg.CharacterInputActionState @보조 액션 1의 처리된 버튼 상태를 읽습니다.
---@field action2 sg.CharacterInputActionState @보조 액션 2의 처리된 버튼 상태를 읽습니다.
---@field action3 sg.CharacterInputActionState @보조 액션 3의 처리된 버튼 상태를 읽습니다.
---@field clickPointerId integer @마지막 성공 클릭 기록의 포인터 ID를 읽습니다.
---@field clickTime number @마지막 성공 클릭 위치를 기록한 Time.time을 읽습니다.
---@field clickWorldPos sg.Vector3 @마지막으로 성공한 클릭 Raycast의 월드 지점을 읽습니다.
---@field dash sg.CharacterInputActionState @Dash 액션으로 처리한 버튼 상태 복사본을 읽습니다.
---@field hasClick boolean @성공한 클릭 위치 기록이 있는지 읽습니다.
---@field jump sg.CharacterInputActionState @Jump 액션으로 처리한 버튼 상태 복사본을 읽습니다.
---@field moveAxis sg.Vector2 @반전 옵션을 적용한 이동 입력의 두 축을 읽습니다.
---@field moveMode integer @이동 갱신 때 기록한 이동 기준 정수값을 읽습니다.
---@field worldMoveDir sg.Vector3 @이동 기준을 적용해 계산한 월드 방향을 읽습니다.
sg.CharacterInputSnapshot = class()

-- constructor ()
---@return sg.CharacterInputSnapshot
---@overload fun():sg.CharacterInputSnapshot
function sg.CharacterInputSnapshot.New() end



-- Auto Generated VGF Lua File (CharacterMoveToResult)

---@class sg.CharacterMoveToResult @목표 지점으로 이동하는 작업이 끝날 때 결과를 전달하는 값입니다. 완료 상태와 요청한 위치, 실제 종료 위치를 함께 담지만, 현재 공개 API는 이 값의 필드를 읽거나 쓰는 속성을 제공하지 않습니다.
sg.CharacterMoveToResult = class()

-- constructor ()
---@return sg.CharacterMoveToResult
---@overload fun():sg.CharacterMoveToResult
function sg.CharacterMoveToResult.New() end



-- Auto Generated VGF Lua File (CharacterUI)

---@class sg.CharacterUI @Character.ui 에서 얻는 이름표 표시 설정 객체입니다. Entity나 UIEntity가 아니며 화면의 이름표 객체 자체를 반환하지 않습니다. 별도 생성자 대신 실제 Character 참조에서 취득합니다.
---@field displayName string @Character 이름표에 사용할 명시 이름을 지정하거나 기본 이름 선택으로 되돌립니다.
---@field visible boolean @이 Character 이름표의 표시 설정을 읽거나 지정합니다.
sg.CharacterUI = class()



-- Auto Generated VGF Lua File (CharacterUIService)

---@class sg.CharacterUIService @ServiceApi.characterUIService 에서 얻습니다. 각 Client가 Character에 연결하는 시스템 이름표 UI 의 표시 정책과 준비 이벤트를 다룹니다. 직접 만든 TargetTracker 이름표나 제공 UI_DefaultNameplate 원본을 이 서비스의 UI라고 가정하지 않습니다.
---@field enabled boolean @이 Client에서 시스템 Character UI를 할당할지 읽고 바꿉니다.
---@field OnCharacterUIReady sg.Events.CharacterUIReadyEvent @시스템 UI가 Character에 할당될 때 Character와 UI 참조를 받습니다.
---@field showLocalCharacterUI boolean @이 Client의 로컬 Player Character에 시스템 이름표를 할당할지 정합니다.
sg.CharacterUIService = class()



-- Auto Generated VGF Lua File (ChatService)

---@class sg.ChatService @현재 Client의 채팅 UI 표시 여부를 요청합니다. 게임 중 화면을 간소화하거나 채팅 UI를 다시 표시할 때 사용합니다. ServiceApi.chatService 에서 현재 Room의 서비스를 얻습니다.
sg.ChatService = class()

-- 현재 Client의 채팅 UI 표시 여부를 요청합니다. 게임 중 화면을 간소화하거나 채팅 UI를 다시 표시할 때 사용합니다. ServiceApi.chatService 에서 현재 Room의 서비스를 얻습니다.
---@param isVisible boolean @true는 표시, false는 숨김 요청
function sg.ChatService:SetChatUIVisible(isVisible) end



-- Auto Generated VGF Lua File (ClientScriptObject)

---@class sg.ClientScriptObject @ClientScriptObject의 Lua lifecycle은 Client 역할에서 실행됩니다. 자신의 LuaScript 안에서 사용하는 receiver는 this.scriptObject 입니다. Server가 통신 대상으로 이 객체를 지정할 때는 __EX_VARIABLE__.clientScript() 참조를 사용할 수 있습니다.
---@field activeSelf boolean @
---@field name string @
---@field parent sg.GameEntity @
sg.ClientScriptObject = class()

-- 
---@param routine function @
---@return sg.LuaAsyncHandle @
function sg.ClientScriptObject:AsyncCall(routine) end

-- Server 측 코드가 가진 ClientScriptObject 참조를 receiver로 사용해, 그 객체에 등록된 __CLIENT_CALL__ 함수를 Client들에 전달합니다. 메서드의 소유 타입 이름에 Client가 들어가도 Client 실행에서 사용할 수 있는 송신 API는 아닙니다. Client 실행에서 호출하면 경고 후 반환합니다.
---@param functionName string @이 ClientScriptObject에 __CLIENT_CALL__ 로 등록한 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 함수 인자 순서의 값; 최대 8개
function sg.ClientScriptObject:CallClients(functionName,...) end

-- 이 ClientScriptObject에 등록된 수신 함수를 지정 사용자에게 전달합니다. Server 측에서 대상 참조에 호출하는 API입니다. Client 자신의 Lua lifecycle에서 호출하면 서버 전용 검사로 경고 후 반환합니다.
---@param playerId integer @전달받을 사용자 ID
---@param functionName string @이 객체의 __CLIENT_CALL__ 수신 함수 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 선언 순서의 값; 최대 8개
function sg.ClientScriptObject:CallOwner(playerId,functionName,...) end

-- 지정한 ServerScriptObject에 등록된 __SERVER_CALL__ 함수를 이름과 인자로 호출합니다. receiver는 송신하는 ClientScriptObject이고 첫 번째 인자는 수신할 ServerScriptObject입니다. 호출 완료를 받아야 하면 RequestServer 를 선택합니다.
---@param target sg.ServerScriptObject @서버 수신 함수를 선언한 실행 객체 참조
---@param functionName string @__SERVER_CALL__ 로 등록한 정확한 함수 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 선언 순서에 맞는 값; 최대 8개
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

-- 지정한 ServerScriptObject의 __SERVER_REQUEST__ 함수를 호출하고 callback으로 호출 완료 bool을 받습니다. bool은 함수 호출·경로의 완료 결과입니다. 서버 함수가 반환한 게임 데이터나 보상 지급 성공 여부를 전달하는 반환 채널이 아닙니다.
---@param target sg.ServerScriptObject @요청 수신 함수를 선언한 서버 실행 객체
---@param functionName string @__SERVER_REQUEST__ 로 등록한 함수 이름
---@param callback function @callback을 받는 호출 형식에서 전달합니다. 완료 알림이 필요할 때 전달하며, 호출 완료 boolean 하나를 받습니다.
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 함수에 전달할 값; 최대 8개
function sg.ClientScriptObject:RequestServer(target,functionName,callback,...) end

-- 
---@param active boolean @
function sg.ClientScriptObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.ClientScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (Collider)

---@class sg.Collider @Collider는 충돌·Trigger에 사용하는 형상입니다. Rigidbody 의 질량·힘과는 다른 역할이며 정적 Collider에는 Rigidbody가 없어도 됩니다. Box의 크기, Sphere의 반지름처럼 모양별 설정은 해당 구체 타입에서 다룹니다.
---@field attachedRigidbody sg.Rigidbody @이 Collider에 연결된 물리 몸체를 얻습니다.
---@field bounds sg.Bounds @이 Collider를 둘러싼 월드 공간의 축 정렬 경계 상자입니다.
---@field enabled boolean @충돌 형상의 활성 여부입니다.
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @충돌 반응 대신 Trigger로 사용할지 정합니다.
---@field material sg.PhysicMaterial @이 Collider가 사용할 개별 물리 재질을 얻거나 지정합니다.
---@field name string @
---@field sharedMaterial sg.PhysicMaterial @Collider가 공유하는 물리 재질 자산을 읽거나 지정합니다.
---@field transform sg.Transform @
sg.Collider = class()

-- 주어진 월드 위치에서 Collider 형상에 가장 가까운 지점을 구합니다.
---@param point sg.Vector3 @거리를 비교할 월드 위치
---@return sg.Vector3 @Vector3: 실제 Collider 기준 최근접 월드 지점입니다.
function sg.Collider:ClosestPoint(point) end

-- Collider를 둘러싼 경계 상자 기준으로 가까운 지점을 구합니다.
---@param position sg.Vector3 @비교할 월드 위치
---@return sg.Vector3 @Vector3: Collider의 월드 경계 상자 기준 최근접 지점입니다.
function sg.Collider:ClosestPointOnBounds(position) end

-- 선택한 Collider 하나에 대해서만 Ray 교차를 조사합니다.
---@param ray sg.Ray @시작점과 방향을 가진 Ray
---@param maxDistance number @조사할 최대 거리; 예제는10
---@return boolean, sg.RaycastHit @첫 값은 교차 성공 boolean입니다. 둘째 RaycastHit는 첫 값이 true일 때만 실제 적중 정보로 사용합니다. false여도 두 번째 반환값이 존재할 수 있으므로 nil 검사만으로 성공을 판단하지 않습니다.
function sg.Collider:Raycast(ray,maxDistance) end



-- Auto Generated VGF Lua File (Collision)

---@class sg.Collision @Collision은 충돌 상대와 상대 속도·충격량을 알려 줍니다. Trigger callback의 Collider 인자와 다르며 충돌 감지를 직접 실행하거나 새 충돌을 만드는 객체가 아닙니다.
---@field collider sg.Collider @이번 충돌에서 맞은 상대 Collider를 얻습니다.
---@field gameEntity sg.GameEntity @충돌 상대의 GameEntity를 얻습니다.
---@field impulse sg.Vector3 @이 충돌 쌍의 접촉을 해결하기 위해 적용한 총 충격량입니다.
---@field relativeVelocity sg.Vector3 @충돌하는 두 객체 사이의 상대 선속도입니다.
---@field rigidbody sg.Rigidbody @충돌한 상대편에 연결된 Rigidbody를 얻습니다.
---@field transform sg.Transform @충돌 상대 물리 객체의 Transform을 얻습니다.
sg.Collision = class()



-- Auto Generated VGF Lua File (Component)

---@class sg.Component @BoxCollider 같은 Component가 사용하는 공통 형식입니다. 구체 Component를 Editor에서 추가하고 typed Inspector 변수나 지원되는 Component 조회 경로로 취득합니다. Component를 Lua에서 직접 생성하지 않습니다.
---@field gameEntity sg.GameEntity @이 Component를 소유하는 GameEntity를 읽습니다.
---@field name string @이 컴포넌트의 소유 GameEntity 이름을 읽습니다.
---@field transform sg.Transform @이 컴포넌트를 소유하는 Entity의 Transform 참조를 읽습니다.
sg.Component = class()



-- Auto Generated VGF Lua File (Cursor)

---@class sg.Cursor @Cursor는 InputService가 초기화할 때 준비하는 커서 제어 객체입니다. 직접 생성하지 않습니다. 잠금·표시 상태를 보관하고, 적용 대상 플랫폼이며 제어 권한이 있을 때 화면 커서에 반영합니다. 입력 action의 차단 여부를 관리하는 InputLocks 와는 역할이 다릅니다.
---@field isCaptured boolean @보관된 잠금 모드가 Locked인지 읽습니다.
---@field isConfined boolean @보관된 잠금 모드가 Confined인지 읽습니다.
---@field IsMeaningfulPlatform boolean @현재 PlatformService가 Mobile 분류가 아닌지 읽습니다.
---@field isPointer boolean @보이도록 설정된 커서가 Locked 상태가 아닌지 읽습니다.
---@field isVisible boolean @Cursor가 보관한 표시 여부를 읽습니다.
---@field LockState sg.CursorLockMode @Cursor가 보관한 잠금 모드를 읽습니다.
---@field OnChanged sg.Events.EventVoid @보관된 잠금·표시 상태 변경 또는 제어 권한 복귀에 따른 전체 적용을 알립니다.
sg.Cursor = class()

-- 보관한 아이콘을 nil 텍스처·hotspot (0, 0)·기본 Auto 모드로 바꿉니다. 앞서 쓰던 임의의 사용자 아이콘으로 되돌리는 Undo가 아닙니다. 잠금 모드와 표시 여부도 그대로 유지하므로, 숨긴 커서를 표시하는 호출로 사용하지 않습니다.
function sg.Cursor:ResetIcon() end

-- 두 값을 함께 바꾸고 싶을 때 사용합니다. 속성에 직접 대입하지 않고 이 메서드로 보관 상태와 적용 흐름을 함께 갱신합니다.
---@param lockState sg.CursorLockMode @None·Locked·Confined 중 지정할 모드
---@param visible boolean @보관할 표시 여부
function sg.Cursor:Set(lockState,visible) end

-- Set(sg.CursorLockMode.Locked, false)와 같은 설정 경로입니다. 보관된 모드와 표시 값을 함께 바꾸며, 실제 운영체제의 포인터 캡처 완료 응답을 반환하지 않습니다.
function sg.Cursor:SetCaptured() end

-- 현재 보관된 표시 여부는 유지합니다. false는 이전의 임의 모드로 되돌리는 뜻이 아니라 None을 지정하는 뜻입니다. 표시 여부도 함께 바꾸려면 Set 또는 SetPointer를 선택합니다.
---@param confined boolean @true이면 Confined, false이면 None
function sg.Cursor:SetConfined(confined) end

-- Set(sg.CursorLockMode.None, false)와 같은 설정 경로입니다. 기존 잠금 모드를 보존하며 표시만 끄는 호출이 아닙니다. 기존 상태가 Locked여도 보관된 모드는 None으로 바뀝니다.
function sg.Cursor:SetHidden() end

-- 커서에 사용할 Texture2D, hotspot과 모드를 보관합니다. 이 설정이 잠금 모드나 표시 여부까지 바꾸지는 않습니다. 보이도록 준비할 때는 SetPointer 또는 Set의 계약을 따릅니다.
---@param texture sg.Texture2D @사용할 자산 참조. nil이면 기본 커서
---@param hotspot sg.Vector2 @텍스처 왼쪽 위 기준 픽셀 오프셋
---@param mode sg.CursorMode @생략 시 Auto. 명명 값 Auto 또는 ForceSoftware를 전달합니다.
function sg.Cursor:SetIcon(texture,hotspot,mode) end

-- 커서에 사용할 Texture2D, hotspot과 모드를 보관합니다. 이 설정이 잠금 모드나 표시 여부까지 바꾸지는 않습니다. 보이도록 준비할 때는 SetPointer 또는 Set의 계약을 따릅니다.
---@param texture sg.Texture2D @사용할 자산 참조. nil이면 기본 커서
---@param hotspot sg.Vector2 @텍스처 왼쪽 위 기준 픽셀 오프셋
function sg.Cursor:SetIcon(texture,hotspot) end

-- 인자를 생략하면 Confined·표시 상태를 지정합니다. SetPointer(false)는 None·표시 상태이고, 두 번째 인자로 false를 넘기면 이름과 달리 숨긴 상태를 지정할 수도 있습니다. isPointer getter는 표시 중이고 Locked가 아닌지를 계산하므로 Confined도 true에 포함됩니다.
---@param confined boolean @true이면 Confined, false이면 None. 생략 시 true
---@param visible boolean @표시 여부. 생략 시 true
function sg.Cursor:SetPointer(confined,visible) end

-- 인자를 생략하면 Confined·표시 상태를 지정합니다. SetPointer(false)는 None·표시 상태이고, 두 번째 인자로 false를 넘기면 이름과 달리 숨긴 상태를 지정할 수도 있습니다. isPointer getter는 표시 중이고 Locked가 아닌지를 계산하므로 Confined도 true에 포함됩니다.
---@param confined boolean @true이면 Confined, false이면 None. 생략 시 true
function sg.Cursor:SetPointer(confined) end

-- 인자를 생략하면 Confined·표시 상태를 지정합니다. SetPointer(false)는 None·표시 상태이고, 두 번째 인자로 false를 넘기면 이름과 달리 숨긴 상태를 지정할 수도 있습니다. isPointer getter는 표시 중이고 Locked가 아닌지를 계산하므로 Confined도 true에 포함됩니다.
function sg.Cursor:SetPointer() end



-- Auto Generated VGF Lua File (CustomProperties)

---@class sg.CustomProperties @게임에서 추가한 상태를 문자열 키로 보관합니다. 키 하나에는 한 타입의 값이 들어가며 다른 타입 setter를 호출하면 기존 타입과 값이 교체됩니다. 숫자 타입은 목적에 맞는 setter로 명시합니다.
---@field OnPropertyChanged sg.Events.EventString @키가 추가·변경·삭제될 때 변경된 키를 받습니다.
sg.CustomProperties = class()

-- 변경 없이 값을 읽습니다. 저장한 false는 정상 값이고, SetString(key, nil)로 만든 키의 반환은 nil일 수 있습니다. if props:Get(key) then 을 존재 판정으로 사용하지 않습니다. 반환값의 타입은 마지막으로 성공한 setter가 정하므로 서로 다른 Script가 같은 키의 타입을 바꾸지 않도록 약속합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@return any @키가 없으면 nil입니다. 존재하면 저장 타입에 대응하는 값입니다. Bool은 boolean, Int/Float/Double은 숫자, String은 문자열 또는 nil, Vector2/3/4·Color는 해당 수학 값으로 반환합니다. Long은 64비트 정수 값으로 반환되므로 일반 Lua number와 같은 표현·정밀도로 다루지 않습니다.
function sg.CustomProperties:Get(key) end

-- 존재 판정은 Get 반환값과 다릅니다. 예제는 문자열 항목을 nil 값으로 만들어 Has=true와 Get=nil이 함께 성립하는 경우를 확인합니다. 새 실습 키인지 검사하거나 삭제 후 항목이 없어졌는지 확인할 때 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@return boolean @키에 저장 항목이 있으면 true, 없으면 false입니다. 값이 false이거나 null 문자열이어도 항목은 존재합니다.
function sg.CustomProperties:Has(key) end

-- 저장 값을 기본값으로 바꾸는 대신 항목 자체를 없앱니다. 성공하면 OnPropertyChanged에 삭제한 키가 전달되고, 콜백에서 Has(key)는 false가 됩니다. 없는 키를 다시 삭제하는 것은 새 변경이 아닙니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@return boolean @존재하던 항목을 삭제하면 true입니다. 키가 없으면 false이며 변경 이벤트도 발생하지 않습니다.
function sg.CustomProperties:Remove(key) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value boolean @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value string @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector2 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector3 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector4 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- Set 은 Bool, String, Vector2, Vector3, Vector4, Color 값을 받습니다. props:Set(key, 42) 처럼 숫자를 직접 넘길 수 없으므로 숫자는 SetInt/SetFloat/SetDouble/SetLong을 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Color @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:Set(key,value) end

-- true 또는 false를 저장합니다. false는 삭제나 미설정 표시가 아니라 존재하는 정상 값입니다. 예제는 false를 읽은 뒤 Has가 true인지 확인합니다. 숫자 0이나 문자열 "false" 대신 boolean을 전달합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value boolean @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetBool(key,value) end

-- Color 의 r·g·b·a 값을 저장합니다. 예제는 alpha를 1로 명시합니다. Color 키는 Material이나 UI 색상에 자동 적용되지 않습니다. 해당 렌더링 객체에 반영하려면 별도 API 호출이 필요합니다. 이 setter에 전달한 Color를 색 공간 변환이나 범위 보정의 결과로 가정하지 않습니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Color @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetColor(key,value) end

-- 유한한 double을 저장합니다. NaN과 무한대는 거부합니다. Float 값의 근사 비교와 달리 같은 타입 값의 동등성으로 변경 여부를 판단합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value number @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetDouble(key,value) end

-- 유한한 float 범위의 수를 받습니다. NaN, 무한대, float 범위를 벗어나는 값은 호출 오류가 됩니다. 저장 시 단정밀도로 변환되므로 모든 Lua 실수를 그대로 보존하지 않습니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value number @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetFloat(key,value) end

-- -2147483648부터 2147483647 사이의 정수를 사용합니다. 범위를 넘는 값은 호출 오류가 될 수 있습니다. 소수 입력의 자동 변환에 의존하지 말고 호출 전에 정수로 정한 값을 전달합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value integer @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetInt(key,value) end

-- int64 값과 정수 Lua number를 받습니다. Lua 5.1의 number 변환 경로는 유한한 정수이며 절댓값이 9007199254740991 이하인 입력만 허용합니다. long의 저장 범위와 일반 Lua number로 안전하게 전달할 수 있는 범위를 구분합니다. 큰 정수를 소수 리터럴로 적는 것만으로 정확한 64비트 입력이 준비되지는 않습니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value integer @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetLong(key,value) end

-- 전달한 문자열을 저장합니다. 빈 문자열은 값으로 사용할 수 있습니다. key가 빈 문자열인 경우와 구분합니다. nil을 값으로 전달하면 문자열 항목은 존재하면서 Get은 nil을 반환할 수 있으므로 항목 삭제에는 Remove를 사용합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value string @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetString(key,value) end

-- Vector2 값의 x·y 성분을 저장합니다. sg.Vector2.New(1, 2) 처럼 대응 생성자로 값을 만듭니다. 임의의 {x=1, y=2} table을 전달하는 계약이 아닙니다. 이 사용자 정의 값을 저장해도 UI 위치나 입력 방향에 자동 적용되지는 않습니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector2 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetVector2(key,value) end

-- Vector3 값의 x·y·z 성분을 저장합니다. 좌표·방향 등 의미와 단위는 이 키를 사용하는 Script가 정합니다. SetVector3 자체가 Entity를 이동하거나 월드 좌표와 로컬 좌표를 변환하지 않습니다. 예제는 저장 후 성분을 조회해 비교합니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector3 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetVector3(key,value) end

-- Vector4의 x·y·z·w 성분을 저장합니다. sg.Vector4.New(1, 2, 3, 4) 로 네 성분을 명시합니다. Quaternion이나 Color와 성분 수가 같아도 저장 타입과 의미는 다릅니다. 회전을 설정하는 메서드로 사용하지 않습니다.
---@param key string @정확한 키 이름. 예제처럼 비어 있지 않은 문자열을 사용합니다.
---@param value sg.Vector4 @저장할 값. 기존 타입과 다르면 교체합니다.
---@return boolean @유효한 키의 쓰기를 처리하면 true입니다. 이미 같은 값이어도 true일 수 있습니다. 빈 키·공백 키는 false입니다. 인수 타입·숫자 범위 변환에서 발생하는 오류는 false 반환과 구분합니다.
function sg.CustomProperties:SetVector4(key,value) end



-- Auto Generated VGF Lua File (DataStore)

---@class sg.DataStore @DataStoreService.GetDataStore 가 반환하는 저장소 참조입니다. 하나의 저장소 code 안에서 entry key별 값을 다룹니다. 직접 생성하는 Lua 생성자는 없습니다.
sg.DataStore = class()

-- Key에 저장된 값을 읽습니다. 최근 응답으로 갱신한 같은 Key의 캐시가 유효하면 그 값을 사용하며, 캐시가 없거나 유효 시간이 지났으면 플랫폼에 조회합니다. 현재 캐시 유효 시간은 갱신 후 약 4초입니다.
---@param key string @정규화 후 1 ~ 50자의 영문 대소문자·숫자· _ · - 로 된 entry key
---@param callback function @function(code, message, value) 형태의 결과 처리 함수
function sg.DataStore:GetAsync(key,callback) end

-- Key와 version을 지정해 저장된 버전의 값을 조회합니다. 조회 자체는 현재 값을 과거 버전으로 되돌리지 않습니다. 현재 Key 값을 바꾸려면 별도 쓰기 동작과 그에 따른 변경 정책이 필요합니다.
---@param key string @조회할 entry key
---@param version integer @ListVersionsAsync 에서 얻은 버전 식별값
---@param callback function @function(code, message, value, metadata)
function sg.DataStore:GetVersionAsync(key,version,callback) end

-- Key와 timestamp를 지정해 플랫폼에 버전 검색을 요청합니다. API는 timestamp를 시점 검색 인자로 그대로 전달하고, 플랫폼이 선택한 버전의 값과 metadata를 콜백으로 제공합니다. 이 조회는 현재 값을 과거 값으로 복원하지 않습니다.
---@param key string @조회할 entry key
---@param timestamp integer @플랫폼 계약에 따라 확인한 시점 검색 값
---@param callback function @function(code, message, value, metadata)
function sg.DataStore:GetVersionAtTimeAsync(key,timestamp,callback) end

-- 숫자 Key에 증가량을 적용하도록 데이터 플랫폼에 요청합니다. 로컬에서 값을 읽고 더한 뒤 SetAsync 를 호출하는 방식이 아니라 증가량 자체를 전송합니다. 저장소 정보를 먼저 확인하며 조회가 실패하면 쓰기처럼 저장소 생성을 자동 시도하지 않습니다.
---@param key string @숫자를 보관한 entry key. 정규화 후 1 ~ 50자의 영문·숫자· _ · -
---@param delta number @플랫폼에 보낼 증가량
---@param callback function @function(code, message, value) 결과 처리 함수
function sg.DataStore:IncreaseAsync(key,delta,callback) end

-- prefix에 해당하는 entry key 목록을 페이지 단위로 요청합니다. 값 전체를 반환하는 메서드가 아닙니다. 각 Key의 값은 별도 GetAsync 요청으로 읽습니다.
---@param callback function @function(code, message, page) 형태
function sg.DataStore:ListKeysAsync(callback) end

-- prefix에 해당하는 entry key 목록을 페이지 단위로 요청합니다. 값 전체를 반환하는 메서드가 아닙니다. 각 Key의 값은 별도 GetAsync 요청으로 읽습니다.
---@param prefix string @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 정규화 후 1 ~ 50자의 영문·숫자· _ · - . 검색할 Key의 접두사 인자 없는 prefix 오버로드는 바인딩에 있지만 빈 prefix 검증으로 정상 조회되지 않습니다.
---@param callback function @function(code, message, page) 형태
function sg.DataStore:ListKeysAsync(prefix,callback) end

-- prefix에 해당하는 entry key 목록을 페이지 단위로 요청합니다. 값 전체를 반환하는 메서드가 아닙니다. 각 Key의 값은 별도 GetAsync 요청으로 읽습니다.
---@param prefix string @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 정규화 후 1 ~ 50자의 영문·숫자· _ · - . 검색할 Key의 접두사 인자 없는 prefix 오버로드는 바인딩에 있지만 빈 prefix 검증으로 정상 조회되지 않습니다.
---@param cursor string @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 첫 요청은 빈 문자열. 다음 요청은 앞 응답의 page.cursor 를 그대로 전달
---@param callback function @function(code, message, page) 형태
function sg.DataStore:ListKeysAsync(prefix,cursor,callback) end

-- prefix에 해당하는 entry key 목록을 페이지 단위로 요청합니다. 값 전체를 반환하는 메서드가 아닙니다. 각 Key의 값은 별도 GetAsync 요청으로 읽습니다.
---@param prefix string @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 정규화 후 1 ~ 50자의 영문·숫자· _ · - . 검색할 Key의 접두사 인자 없는 prefix 오버로드는 바인딩에 있지만 빈 prefix 검증으로 정상 조회되지 않습니다.
---@param cursor string @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 첫 요청은 빈 문자열. 다음 요청은 앞 응답의 page.cursor 를 그대로 전달
---@param size integer @이 인자를 생략할 때는 위의 해당 오버로드를 사용합니다. 요청 크기. 전송 전에 1 ~ 100 범위로 제한
---@param callback function @function(code, message, page) 형태
function sg.DataStore:ListKeysAsync(prefix,cursor,size,callback) end

-- 한 entry key의 버전 목록을 조회합니다. 각 항목에는 version과 createdAt이 들어 있으며 실제 저장값은 포함하지 않습니다. 버전의 값은 GetVersionAsync 에서 해당 version을 지정해 읽습니다.
---@param key string @조회할 entry key. 정규화 후 일반 Key 형식 검사
---@param callback function @function(code, message, page)
function sg.DataStore:ListVersionsAsync(key,callback) end

-- 한 entry key의 버전 목록을 조회합니다. 각 항목에는 version과 createdAt이 들어 있으며 실제 저장값은 포함하지 않습니다. 버전의 값은 GetVersionAsync 에서 해당 version을 지정해 읽습니다.
---@param key string @조회할 entry key. 정규화 후 일반 Key 형식 검사
---@param lastVersion integer @플랫폼으로 전달할 마지막 version 기준값. 생략 시 0
---@param callback function @function(code, message, page)
function sg.DataStore:ListVersionsAsync(key,lastVersion,callback) end

-- 한 entry key의 버전 목록을 조회합니다. 각 항목에는 version과 createdAt이 들어 있으며 실제 저장값은 포함하지 않습니다. 버전의 값은 GetVersionAsync 에서 해당 version을 지정해 읽습니다.
---@param key string @조회할 entry key. 정규화 후 일반 Key 형식 검사
---@param lastVersion integer @플랫폼으로 전달할 마지막 version 기준값. 생략 시 0
---@param size integer @요청 크기. 생략 시 50, 전송 전 1 ~ 100 범위로 제한
---@param callback function @function(code, message, page)
function sg.DataStore:ListVersionsAsync(key,lastVersion,size,callback) end

-- 한 entry key의 삭제를 플랫폼에 요청합니다. 저장소 자체를 삭제하거나 같은 prefix의 여러 Key를 한꺼번에 지우는 API가 아닙니다. 정상 삭제 응답을 받으면 같은 DataStore 참조가 보관하던 해당 Key의 캐시도 제거합니다.
---@param key string @삭제할 entry key. 정규화 후 1 ~ 50자의 영문·숫자· _ · -
---@param callback function @function(code, message) 삭제 응답 처리 함수
function sg.DataStore:RemoveAsync(key,callback) end

-- Key와 version으로 지정한 버전의 삭제를 플랫폼에 요청합니다. 한 Key 전체를 삭제하는 RemoveAsync 와 구분합니다. 버전을 삭제했을 때 현재 값이 자동으로 다른 버전으로 바뀌거나 과거 상태로 복원된다고 가정하지 않습니다.
---@param key string @삭제할 버전이 속한 entry key
---@param version integer @삭제할 버전 식별값. 목록에서 얻은 값을 변환 없이 사용
---@param callback function @function(code, message)
function sg.DataStore:RemoveVersionAsync(key,version,callback) end

-- Key에 값을 저장하도록 요청합니다. 저장소 정보를 확인한 뒤 쓰기를 진행하며, 저장소 조회에 성공하지 못한 경우 생성 요청을 시도할 수 있습니다. 이 동작이 플랫폼의 생성 권한이나 정책을 우회하는 것은 아닙니다.
---@param key string @정규화 후 1 ~ 50자의 영문 대소문자·숫자· _ · - 로 된 entry key
---@param value any @저장할 scalar 값
---@param callback function @function(code, message, value) 형태의 결과 처리 함수
function sg.DataStore:SetAsync(key,value,callback) end



-- Auto Generated VGF Lua File (DataStoreService)

---@class sg.DataStoreService @현재 Room의 데이터 저장 접근점입니다. this.serviceApi.dataStoreService 에서 Service를 얻고, 저장소 code를 지정해 DataStore 참조를 받습니다. 이후 실제 Key 읽기와 쓰기는 반환된 DataStore에서 수행합니다.
sg.DataStoreService = class()

-- 저장소 code를 정규화·검증한 뒤 해당 code의 DataStore 참조를 반환합니다. 같은 Service에서 같은 정규화 결과의 code를 요청하면 보관 중인 같은 참조를 반환합니다.
---@param datastoreCode string @사용할 저장소 식별 code. 정규화 후 1 ~ 50자의 영문 대소문자, 숫자, _ , - 만 허용
---@return sg.DataStore @code가 유효하면 DataStore, 유효하지 않으면 오류 로그를 남기고 nil을 반환합니다. 플랫폼의 저장소 존재 여부를 나타내는 boolean은 아닙니다.
function sg.DataStoreService:GetDataStore(datastoreCode) end



-- Auto Generated VGF Lua File (DataTableService)

---@class sg.DataTableService @ServiceApi.dataTableService 에서 얻습니다. CSV 파일 하나가 시트 하나의 입력이며, 등록한 Key로 시트를 선택합니다. Player별 저장소나 DataStoreService 의 영구 저장과는 별도입니다.
sg.DataTableService = class()

-- 첫 반환값은 bool이고 두 번째가 DataTableSheet입니다. 한 변수에만 받으면 시트 대신 bool을 받습니다. 등록 Key는 파일명과 같을 필요가 없으며 정확한 문자열로 조회합니다. 없는 Key는 오류 로그와 false, nil을 반환합니다. nil을 유효한 검색 Key로 사용하지 않습니다.
---@param key string @Project/Game의 데이터테이블에 등록한 정확한 Key
---@return boolean, sg.DataTableSheet @
function sg.DataTableService:GetSheet(key) end



-- Auto Generated VGF Lua File (DataTableSheet)

---@class sg.DataTableSheet @DataTableService.GetSheet 의 두 번째 반환값입니다. Scene에 생성하거나 sg.DataTableSheet.new() 로 만들지 않습니다. found, sheet 를 함께 검사한 뒤 사용합니다.
---@field RowCount integer @파싱한 데이터 행 수를 읽습니다.
---@field TableKey string @이 시트를 등록한 Key를 읽습니다.
sg.DataTableSheet = class()

-- 필드의 CSV 열 순서를 유지하고 ID 필드도 포함합니다. 필드 이름은 대소문자를 구분해 접근합니다. 이름이 없는 열은 파싱에서 빠지므로 CSV의 빈 헤더까지 같은 번호로 접근하지 않습니다.
---@return string[] @Lua table · 1부터 시작하는 문자열 목록. 생성 준비가 없으면 빈 테이블 또는 nil일 수 있으므로 검사합니다.
function sg.DataTableSheet:GetFieldNameList() end

-- ID가 처음 등장한 순서로 반환하며 같은 ID는 한 번만 나타납니다. 목록의 숫자 인덱스는 행 ID도, 비동기 로드에 넣는 0부터 시작하는 행 번호도 아닙니다.
---@return string[] @Lua table · 1부터 시작하는 문자열 목록. 생성 준비가 없으면 빈 테이블 또는 nil일 수 있으므로 검사합니다.
function sg.DataTableSheet:GetIdList() end

-- 첫 반환값은 성공 여부이며 두 번째가 행 테이블입니다. CSV에 ID라는 필드가 있으면 그 열을 ID로 사용하고, 없으면 첫 유효 필드를 사용합니다. ID1과 id1은 다른 값입니다. ID 셀의 앞뒤 공백을 자동으로 제거한다고 기대하지 않습니다.
---@param id string @공백이 아닌 정확한 행 ID. 예: ID2
---@return boolean, table @
function sg.DataTableSheet:GetRecord(id) end



-- Auto Generated VGF Lua File (DebugDraw)

---@class sg.DebugDraw @두 점 사이 선, 방향 벡터, 구·상자·원기둥·절두체의 윤곽을 표시하도록 요청합니다. 이 API는 게임 로직의 위치 계산을 눈으로 비교하기 위한 진단 도구입니다. 그리기 함수가 반환하는 값은 없으므로 호출 결과를 성공 boolean이나 생성 객체로 저장하지 않습니다.
---@field isAvailable boolean @현재 환경에 DebugDraw 그리기 구현이 포함됐는지 확인합니다.
sg.DebugDraw = class()

-- start와 end는 모두 월드 좌표입니다. 끝점을 방향 벡터로 착각하지 않습니다. 예제는 높이 1에서 X축 방향으로 길이 3인 선을 요청합니다. 방향과 길이만 가지고 있다면 끝점을 직접 계산하거나 DrawRay를 선택합니다.
---@param startPoint sg.Vector3 @
---@param endPoint sg.Vector3 @
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawLine(startPoint,endPoint,color,duration,depthTest) end

-- origin은 월드 시작점이고 direction은 방향과 길이를 함께 담습니다. 끝점은 origin+direction입니다. 입력 방향을 자동으로 정규화해 길이를 1로 바꾸는 계약이 아닙니다. 예제는 (1,1,0)에서 (1,1,3)까지 길이 3으로 뻗습니다. 물리 Raycast를 수행하거나 충돌 결과를 반환하지 않습니다.
---@param origin sg.Vector3 @월드 시작점
---@param direction sg.Vector3 @방향과 길이. origin에 더한 점이 끝점
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawRay(origin,direction,color,duration,depthTest) end

-- size는 전체 크기이며 각 축의 절반 크기를 전달하는 halfExtents가 아닙니다. 구현은 size를 절반으로 나누고 rotation으로 회전시켜 모서리를 계산합니다. size의 어느 한 성분이라도 0 이하이면 그리지 않습니다.
---@param center sg.Vector3 @월드 중심
---@param size sg.Vector3 @세 성분 모두 0보다 큰 전체 크기
---@param rotation sg.Quaternion @상자 로컬 축을 회전하는 값
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawWireBox(center,size,rotation,color,duration,depthTest) end

-- rotation을 적용한 로컬 Y축이 원기둥의 중심축입니다. center에서 축을 따라 height/2만큼 위·아래에 원을 놓고 네 개의 옆선을 연결합니다. height는 전체 높이입니다. 반지름이나 높이가 0 이하이면 그리지 않습니다.
---@param center sg.Vector3 @월드 중심
---@param radius number @0보다 큰 반지름
---@param height number @0보다 큰 전체 높이
---@param rotation sg.Quaternion @로컬 Y축의 방향을 정하는 회전
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawWireCylinder(center,radius,height,rotation,color,duration,depthTest) end

-- origin은 시점이고 rotation을 적용한 로컬 +Z가 보는 방향입니다. fieldOfView는 수직 시야각의 도 단위 값입니다. nearDistance와 farDistance는 origin에서 각 평면까지의 거리이며, aspect는 가로/세로 비율입니다.
---@param origin sg.Vector3 @월드 시점
---@param rotation sg.Quaternion @로컬 +Z의 시선 회전
---@param fieldOfView number @0보다 크고 180보다 작은 수직 시야각, 도
---@param nearDistance number @0보다 큰 가까운 평면 거리
---@param farDistance number @nearDistance보다 큰 먼 평면 거리
---@param aspect number @0보다 큰 가로/세로 비율
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawWireFrustum(origin,rotation,fieldOfView,nearDistance,farDistance,aspect,color,duration,depthTest) end

-- 같은 중심에서 XY·YZ·ZX 평면의 원 세 개를 선으로 그립니다. 각 원은 32개 선분으로 구성됩니다. 채워진 구나 Collider가 생성되는 것이 아닙니다. 반지름이 0 이하이면 그리지 않고 반환합니다. 이 경우도 반환값은 없습니다.
---@param center sg.Vector3 @월드 중심
---@param radius number @0보다 큰 반지름
---@param color sg.Color @선 색상. 예제는 alpha=1인 초록색
---@param duration number @표시 지속 시간(초). 0이면 한 프레임
---@param depthTest boolean @true이면 가까운 물체에 가려짐. 예제는 false
function sg.DebugDraw.DrawWireSphere(center,radius,color,duration,depthTest) end



-- Auto Generated VGF Lua File (Entity)

---@class sg.Entity @Entity는 객체 이름과 타입 확인을 제공하는 베이스 객체 타입 입니다. 구체 객체의 이름은 name 으로 읽고, 특정 타입으로 다룰 수 있는지는 CastByType 으로 확인합니다. 활성 상태와 부모 변경은 GameEntity 또는 ScriptObject 의 기능입니다. Player와 Inventory에는 이 활성·부모 API가 없습니다. 직접 생성하는 타입이 아니므로 Scene의 구체 객체나 API가 반환한 참조를 사용합니다.
---@field name string @참조한 객체의 현재 이름을 읽습니다.
sg.Entity = class()

-- Entity가 지정한 타입에 속하는지 확인하고 해당 객체를 함께 받습니다.
---@generic T
---@param type T @typeof로 얻은 공개 타입입니다. 예: typeof(sg.UI.UIObject).
---@return boolean, T @요청 타입에 속하면 true와 같은 객체 참조를 반환합니다. 아니면 false와 nil을 반환합니다. Lua의 반환 순서는 성공 bool, 객체 참조이며 하나만 받으면 bool만 얻습니다.
function sg.Entity:CastByType(type) end



-- Auto Generated VGF Lua File (EnvironmentService)

---@class sg.EnvironmentService @EnvironmentService는 현재 Game의 환경 구성을 연결합니다. 공개 Lua에서는 renderSetting 을 통해 RenderSetting 을 얻고, 지원되는 주변광·안개·skybox API를 사용합니다. 서비스 getter를 읽는 행위가 새 환경 객체를 만들거나 설정을 적용하는 동작은 아닙니다.
---@field renderSetting sg.RenderSetting @EnvironmentService에 구성된 RenderSetting 참조를 얻습니다.
sg.EnvironmentService = class()



-- Auto Generated VGF Lua File (ButtonActionEvent)

---@class sg.Events.ButtonActionEvent @문자열과 ButtonState 두 인수를 전달합니다. 상태를 true/false로 읽거나 문자열 동작 이름을 물리 키 이름으로 단정하지 않습니다. 포인터 위치나 ID를 전달하는 인수도 이 형식에는 없습니다.
sg.Events.ButtonActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState) @
function sg.Events.ButtonActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState) @
function sg.Events.ButtonActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ButtonClickedEvent)

---@class sg.Events.ButtonClickedEvent @Button.onClick 에서 얻는 인자 없는 클릭 이벤트 형식입니다. Lua에서 새로 생성하거나 직접 발생시키지 않고 실제 Button 참조의 이벤트를 구독합니다.
sg.Events.ButtonClickedEvent = class()

-- 
---@param listener fun() @
function sg.Events.ButtonClickedEvent:AddListener(listener) end

-- 
---@param listener fun() @
function sg.Events.ButtonClickedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ButtonPositionActionEvent)

---@class sg.Events.ButtonPositionActionEvent @Action 이름, 상태, 위치, 포인터 ID를 전달하는 입력 이벤트 형식입니다. InputService가 제공하는 이벤트 참조를 얻어 구독합니다. Lua에서 새 이벤트를 만들거나 직접 발생시키기 위한 형식이 아닙니다.
sg.Events.ButtonPositionActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ButtonPositionActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ButtonPositionActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterBuffEvent)

---@class sg.Events.CharacterBuffEvent @Character, Buff 인자를 전달하는 프레임워크 이벤트 타입입니다. Character와 Buff 인스턴스를 순서대로 전달합니다. 적용·제거·동결·복귀 중 어느 시점인지는 소유한 Buff 이벤트 속성의 계약이 정합니다.
sg.Events.CharacterBuffEvent = class()

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.CharacterBuffEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.CharacterBuffEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterEvent)

---@class sg.Events.CharacterEvent @Character 한 개를 콜백에 전달하는 구독 타입입니다. 실제 제공처인 Character.OnCharacterAppearanceReady 에서는 초기 외형 준비가 완료된 Character를 전달합니다. 이벤트의 발생 조건은 소유 객체의 해당 속성에서 확인합니다.
sg.Events.CharacterEvent = class()

-- 
---@param listener fun(argument1: sg.Character) @
function sg.Events.CharacterEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character) @
function sg.Events.CharacterEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (CharacterUIReadyEvent)

---@class sg.Events.CharacterUIReadyEvent @Character와 UIEntity를 이 순서로 전달하는 시스템 UI 할당 이벤트입니다. CharacterUIService.OnCharacterUIReady 에서 얻으며 각 Client의 시스템 UI 할당을 관찰합니다.
sg.Events.CharacterUIReadyEvent = class()

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @
function sg.Events.CharacterUIReadyEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @
function sg.Events.CharacterUIReadyEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ClickedPositionActionEvent)

---@class sg.Events.ClickedPositionActionEvent @인정된 클릭의 Action 이름과 위치를 전달하는 입력 이벤트 형식입니다. InputService가 제공하는 이벤트 참조를 얻어 구독합니다. Lua에서 새 이벤트를 만들거나 직접 발생시키기 위한 형식이 아닙니다.
sg.Events.ClickedPositionActionEvent = class()

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ClickedPositionActionEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @
function sg.Events.ClickedPositionActionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventBoolean)

---@class sg.Events.EventBoolean @true와 false를 전달하는 기본 이벤트 타입입니다. 값이 참이라는 사실만으로 버튼을 눌렀다거나 작업이 성공했다고 해석하지 않습니다. 정확한 상태의 의미와 발생 조건은 실제 제공처가 정합니다.
sg.Events.EventBoolean = class()

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.EventBoolean:AddListener(listener) end

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.EventBoolean:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventFloat)

---@class sg.Events.EventFloat @float 값을 전달하는 기본 이벤트 타입입니다. 값의 단위, 허용 범위, 현재 값인지 변화량인지는 타입 이름에 포함되지 않습니다. 0 ~ 1 비율이나 시간 값으로 임의 해석하지 않습니다.
sg.Events.EventFloat = class()

-- 
---@param listener fun(argument1: number) @
function sg.Events.EventFloat:AddListener(listener) end

-- 
---@param listener fun(argument1: number) @
function sg.Events.EventFloat:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventInteger)

---@class sg.Events.EventInteger @정수 한 개를 전달하는 기본 이벤트 타입입니다. 정수가 점수, 개수, 상태 번호, 변화량 중 무엇인지는 실제 제공처의 계약으로 판단합니다. 숫자 형식만 보고 게임 데이터 의미를 붙이지 않습니다.
sg.Events.EventInteger = class()

-- 
---@param listener fun(argument1: integer) @
function sg.Events.EventInteger:AddListener(listener) end

-- 
---@param listener fun(argument1: integer) @
function sg.Events.EventInteger:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventString)

---@class sg.Events.EventString @문자열 하나를 콜백 인수로 전달하는 구독 이벤트입니다. 이 타입만으로 문자열의 뜻을 결정하지 않습니다. 예를 들어 CustomProperties.OnPropertyChanged 의 인수는 변경된 키이고, BubblyzService.OnPropertyChanged 의 인수는 해당 서비스가 알리는 속성 이름입니다. 발생 시점과 문자열 의미는 이벤트를 제공하는 멤버 문서에서 확인합니다.
sg.Events.EventString = class()

-- 
---@param listener fun(argument1: string) @
function sg.Events.EventString:AddListener(listener) end

-- 
---@param listener fun(argument1: string) @
function sg.Events.EventString:RemoveListener(listener) end



-- Auto Generated VGF Lua File (EventVoid)

---@class sg.Events.EventVoid @프레임워크가 인자 없이 알리는 이벤트 타입입니다. 예를 들어 Room.OnFinishMatch 를 읽으면 이 이벤트 참조를 얻습니다. 제작 코드가 새 EventVoid를 생성하거나 직접 발생시키는 타입이 아닙니다.
sg.Events.EventVoid = class()

-- 
---@param listener fun() @
function sg.Events.EventVoid:AddListener(listener) end

-- 
---@param listener fun() @
function sg.Events.EventVoid:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemChangedEvent)

---@class sg.Events.ItemChangedEvent @Item과 정수 변화량을 순서대로 받는 구독 타입입니다. 소유 Inventory와 Player는 콜백 인자가 아닙니다. delta 는 실제 변화량이며 현재 총수량이 필요하면 유효한 Item의 amount 를 읽습니다.
sg.Events.ItemChangedEvent = class()

-- 
---@param listener fun(argument1: sg.Item, argument2: integer) @
function sg.Events.ItemChangedEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Item, argument2: integer) @
function sg.Events.ItemChangedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemEvent)

---@class sg.Events.ItemEvent @Item 인자를 전달하는 프레임워크 이벤트 타입입니다. 한 Item에서 발생한 사용 시작 등의 통지를 받습니다. ItemEvent 자체가 언제 발생할지는 소유한 Item 이벤트 속성의 계약이 정합니다.
sg.Events.ItemEvent = class()

-- 
---@param listener fun(argument1: sg.Item) @
function sg.Events.ItemEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Item) @
function sg.Events.ItemEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ItemPickupEvent)

---@class sg.Events.ItemPickupEvent @아이템 ID 문자열과 편입 수량을 순서대로 받는 구독 타입입니다. 문자열은 Item 참조가 아닙니다. 소유 Inventory와 Player는 이벤트를 얻은 쪽에서 보관하며 콜백에는 다시 전달되지 않습니다.
sg.Events.ItemPickupEvent = class()

-- 
---@param listener fun(argument1: string, argument2: integer) @
function sg.Events.ItemPickupEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: string, argument2: integer) @
function sg.Events.ItemPickupEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (LuaEventArgs)

---@class sg.Events.LuaEventArgs @LuaScript에 sg.Event.new(Type.int) 처럼 인자 타입을 선언하면 런타임에서 사용할 로컬 Event가 만들어집니다. 타입 이름으로 직접 생성하지 않습니다. 선언은 파일 최상위에 두고, listener 연결과 발생은 OnStart 같은 실행 함수에서 처리합니다.
sg.Events.LuaEventArgs = class()

-- 
---@param listener function @
function sg.Events.LuaEventArgs:AddListener(listener) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
---@param argument5 any @다섯 인자 이상 호출 형식의 다섯 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
---@param argument5 any @다섯 인자 이상 호출 형식의 다섯 번째 값입니다.
---@param argument6 any @여섯 인자 이상 호출 형식의 여섯 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
---@param argument5 any @다섯 인자 이상 호출 형식의 다섯 번째 값입니다.
---@param argument6 any @여섯 인자 이상 호출 형식의 여섯 번째 값입니다.
---@param argument7 any @일곱 인자 이상 호출 형식의 일곱 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
---@param argument5 any @다섯 인자 이상 호출 형식의 다섯 번째 값입니다.
---@param argument6 any @여섯 인자 이상 호출 형식의 여섯 번째 값입니다.
---@param argument7 any @일곱 인자 이상 호출 형식의 일곱 번째 값입니다.
---@param argument8 any @여덟 인자 이상 호출 형식의 여덟 번째 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7,argument8) end

-- 현재 Event에 연결된 처리 함수를 호출하며 선언된 인자를 순서대로 전달합니다. listener가 연결되기 전의 호출을 보관했다가 나중에 다시 전달하지 않습니다. 네트워크 통신이 필요하면 Network Call 을 별도로 구성합니다.
---@param argument1 any @모든 호출 형식의 첫 번째 값입니다.
---@param argument2 any @두 인자 이상 호출 형식의 두 번째 값입니다.
---@param argument3 any @세 인자 이상 호출 형식의 세 번째 값입니다.
---@param argument4 any @네 인자 이상 호출 형식의 네 번째 값입니다.
---@param argument5 any @다섯 인자 이상 호출 형식의 다섯 번째 값입니다.
---@param argument6 any @여섯 인자 이상 호출 형식의 여섯 번째 값입니다.
---@param argument7 any @일곱 인자 이상 호출 형식의 일곱 번째 값입니다.
---@param argument8 any @여덟 인자 이상 호출 형식의 여덟 번째 값입니다.
---@param argument9 any @아홉 인자 호출 형식의 마지막 값입니다.
function sg.Events.LuaEventArgs:Call(argument1,argument2,argument3,argument4,argument5,argument6,argument7,argument8,argument9) end

-- 
---@param listener function @
function sg.Events.LuaEventArgs:RemoveListener(listener) end



-- Auto Generated VGF Lua File (LuaEventVoid)

---@class sg.Events.LuaEventVoid @sg.Event.new() 로 선언한 인자 없는 로컬 Event입니다. “동작이 발생했다”는 신호만 필요할 때 사용합니다. 값을 함께 전달해야 하면 LuaEventArgs 에 맞게 타입을 선언합니다.
sg.Events.LuaEventVoid = class()

-- 
---@param listener fun() @
function sg.Events.LuaEventVoid:AddListener(listener) end

-- 현재 Event를 발생시켜 연결된 인자 없는 처리 함수를 실행합니다. 구독 전에 보낸 신호를 나중에 연결된 함수에 다시 전달하지 않습니다. 원격 알림을 보내거나 상태를 동기화하지 않습니다.
function sg.Events.LuaEventVoid:Call() end

-- 
---@param listener fun() @
function sg.Events.LuaEventVoid:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PieceChangedEvent)

---@class sg.Events.PieceChangedEvent @대표 Piece 변경의 이전·현재 참조를 전달하는 이벤트 타입입니다. OnMainPieceChanged 같은 소유 객체의 이벤트 속성에서 참조를 얻습니다. 공개 생성자로 이벤트를 새로 만들어 Assembly의 속성에 대입하는 방식으로 사용하지 않습니다.
sg.Events.PieceChangedEvent = class()

-- 
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.PieceChangedEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.PieceChangedEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PieceEvent)

---@class sg.Events.PieceEvent @Piece 하나를 전달하는 이벤트 타입입니다. OnPieceAdded 같은 소유 객체의 이벤트 속성에서 참조를 얻습니다. 공개 생성자로 이벤트를 새로 만들어 Assembly의 속성에 대입하는 방식으로 사용하지 않습니다.
sg.Events.PieceEvent = class()

-- 
---@param listener fun(argument1: sg.Piece) @
function sg.Events.PieceEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Piece) @
function sg.Events.PieceEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PlayerEvent)

---@class sg.Events.PlayerEvent @Player 한 개를 콜백에 전달하는 구독용 Event입니다. PlayerService의 OnPlayerJoin, OnPlayerReady, OnPlayerLeave에서 이 타입의 참조를 얻습니다. 콜백의 Player는 해당 이벤트의 대상입니다. Character의 생성·제거는 Player.OnCharacterCreated 와 Player.OnCharacterDestroying 에서 인수 없이 받습니다.
sg.Events.PlayerEvent = class()

-- 
---@param listener fun(argument1: sg.Player) @
function sg.Events.PlayerEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Player) @
function sg.Events.PlayerEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (PlayerStringEvent)

---@class sg.Events.PlayerStringEvent @첫 인수는 Player 참조이고 두 번째는 문자열입니다. Player ID 두 개나 Character와 문자열을 받는 형식이 아닙니다. 문자열이 무엇을 뜻하는지는 실제 이벤트 제공처가 정해야 합니다. 이 타입만 보고 채팅 수신·닉네임 변경 이벤트를 만들어 사용하지 않습니다.
sg.Events.PlayerStringEvent = class()

-- 
---@param listener fun(argument1: sg.Player, argument2: string) @
function sg.Events.PlayerStringEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Player, argument2: string) @
function sg.Events.PlayerStringEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ScrollRectEvent)

---@class sg.Events.ScrollRectEvent @ScrollRect.onValueChanged 에서 얻습니다. 콜백 function(position)은 Vector2 스크롤 위치 하나를 받습니다. 속도·마우스 위치·ScrollRect 객체를 자동 인자로 받지 않습니다.
sg.Events.ScrollRectEvent = class()

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.ScrollRectEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.ScrollRectEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SliderEvent)

---@class sg.Events.SliderEvent @Slider.onValueChanged 에서 얻는 이벤트 형식입니다. 콜백 function(value)에 변경된 실제 값을 number로 전달합니다. Slider 컴포넌트나 정규화 비율을 자동 인자로 전달하는 이벤트가 아닙니다.
sg.Events.SliderEvent = class()

-- 
---@param listener fun(argument1: number) @
function sg.Events.SliderEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: number) @
function sg.Events.SliderEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent)

---@class sg.Events.SubscriptionEvent @Event에 인자 없는 처리 함수를 연결하고 해제합니다. Event는 직접 작성한 sg.Event.new() 선언이나 해당 기능의 API에서 얻습니다. 구독 타입 자체를 직접 생성할 필요는 없습니다.
sg.Events.SubscriptionEvent = class()

-- Event가 발생하면 실행할 인자 없는 Lua 함수를 등록합니다. 함수를 변수에 보관하면 나중에 같은 함수 참조로 연결을 해제할 수 있습니다. AddListener 호출 자체가 Event를 발생시키지는 않습니다.
---@param listener fun() @Event 발생 시 실행할 function() 형태의 함수 참조
function sg.Events.SubscriptionEvent:AddListener(listener) end

-- 이 Event에 등록했던 함수 참조를 사용해 연결을 해제합니다. 코드 내용이 같은 새 익명 함수는 등록 당시의 함수가 아닙니다. AddListener 에 넘긴 참조를 보관했다가 사용합니다.
---@param listener fun() @같은 Event에 등록했을 때의 인자 없는 함수 참조
function sg.Events.SubscriptionEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEventArgs)

---@class sg.Events.SubscriptionEventArgs @Event가 발생할 때 실행할 Lua 함수를 연결하고, 더 이상 반응하지 않을 때 연결을 해제합니다. Event가 전달하는 값은 listener의 개별 매개변수로 들어옵니다. 정수와 문자열을 전달하는 Event라면 function(score, reason) 형태로 받습니다.
sg.Events.SubscriptionEventArgs = class()

-- Event가 발생할 때 실행할 함수를 등록합니다. 함수 참조를 저장한 뒤 등록하면 나중에 RemoveListener 로 정확히 해제할 수 있습니다.
---@param listener function @Event의 인자 순서에 맞게 값을 받을 Lua 함수 참조
function sg.Events.SubscriptionEventArgs:AddListener(listener) end

-- 이 Event에서 등록했던 Lua 함수 참조의 연결을 제거합니다. 같은 함수가 여러 번 등록되어 있다면 그 함수에 해당하는 등록을 모두 제거합니다. 다른 함수의 구독까지 전체 해제하는 메서드는 아닙니다.
---@param listener function @해제할 때까지 보관한 등록 당시 Lua 함수 참조
function sg.Events.SubscriptionEventArgs:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Boolean)

---@class sg.Events.SubscriptionEvent_Boolean @하나의 boolean 인수를 받는 이벤트의 구독 기반입니다. 실제 이벤트는 이 기반을 상속한 구체 이벤트를 제공하는 객체의 속성에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
sg.Events.SubscriptionEvent_Boolean = class()

-- 형식에 맞는 수신 함수를 한 번 등록합니다. 실제 이벤트는 Toggle.onValueChanged에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
---@param listener fun(argument1: boolean) @function(value) 형식의 수신 함수
function sg.Events.SubscriptionEvent_Boolean:AddListener(listener) end

-- 처음 등록한 함수 참조로 수신을 해제합니다. 실제 이벤트는 Toggle.onValueChanged에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
---@param listener fun(argument1: boolean) @function(value) 형식의 등록한 동일 함수 참조
function sg.Events.SubscriptionEvent_Boolean:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character)

---@class sg.Events.SubscriptionEvent_Character @Character 한 개를 콜백에 전달하는 구독 타입입니다. 실제 제공처인 Character.OnCharacterAppearanceReady 에서는 초기 외형 준비가 완료된 Character를 전달합니다. 이벤트의 발생 조건은 소유 객체의 해당 속성에서 확인합니다.
sg.Events.SubscriptionEvent_Character = class()

-- Character 한 개를 콜백에 전달하는 구독 타입입니다. 실제 제공처인 Character.OnCharacterAppearanceReady 에서는 초기 외형 준비가 완료된 Character를 전달합니다. 이벤트의 발생 조건은 소유 객체의 해당 속성에서 확인합니다.
---@param listener fun(argument1: sg.Character) @function(character) 형식의 수신 함수
function sg.Events.SubscriptionEvent_Character:AddListener(listener) end

-- Character 한 개를 콜백에 전달하는 구독 타입입니다. 실제 제공처인 Character.OnCharacterAppearanceReady 에서는 초기 외형 준비가 완료된 Character를 전달합니다. 이벤트의 발생 조건은 소유 객체의 해당 속성에서 확인합니다.
---@param listener fun(argument1: sg.Character) @앞서 등록에 사용한 동일한 Lua 함수 참조
function sg.Events.SubscriptionEvent_Character:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_CharacterMoveToResult)

---@class sg.Events.SubscriptionEvent_CharacterMoveToResult @CharacterMoveToResult 하나를 전달하는 이벤트에 처리 함수를 등록하고 해제합니다. 이 타입은 이벤트를 직접 만들거나 발생시키는 API가 아닙니다.
sg.Events.SubscriptionEvent_CharacterMoveToResult = class()

-- CharacterMoveToResult를 받는 함수를 이벤트에 등록합니다. 등록만으로 이벤트가 발생하거나 이전 결과를 다시 전달하지 않습니다.
---@param listener fun(argument1: sg.CharacterMoveToResult) @CharacterMoveToResult를 받는 콜백 함수
function sg.Events.SubscriptionEvent_CharacterMoveToResult:AddListener(listener) end

-- 등록한 CharacterMoveToResult 콜백 함수의 구독을 해제합니다. 등록할 때 사용한 이벤트와 같은 함수 참조를 전달해야 합니다.
---@param listener fun(argument1: sg.CharacterMoveToResult) @
function sg.Events.SubscriptionEvent_CharacterMoveToResult:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character_Buff)

---@class sg.Events.SubscriptionEvent_Character_Buff @Character, Buff 인자를 받는 이벤트의 구독 기반 타입입니다. Character와 Buff 인스턴스를 순서대로 전달합니다. 적용·제거·동결·복귀 중 어느 시점인지는 소유한 Buff 이벤트 속성의 계약이 정합니다.
sg.Events.SubscriptionEvent_Character_Buff = class()

-- Character, Buff 인자를 받는 함수를 이벤트에 등록합니다. Character와 Buff 인스턴스를 순서대로 전달합니다. 적용·제거·동결·복귀 중 어느 시점인지는 소유한 Buff 이벤트 속성의 계약이 정합니다.
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.SubscriptionEvent_Character_Buff:AddListener(listener) end

-- Character, Buff 이벤트에 등록한 동일 함수의 구독을 해제합니다. Character와 Buff 인스턴스를 순서대로 전달합니다. 적용·제거·동결·복귀 중 어느 시점인지는 소유한 Buff 이벤트 속성의 계약이 정합니다.
---@param listener fun(argument1: sg.Character, argument2: sg.Buff) @
function sg.Events.SubscriptionEvent_Character_Buff:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Character_UIEntity)

---@class sg.Events.SubscriptionEvent_Character_UIEntity @Character와 UIEntity를 이 순서로 전달하는 시스템 UI 할당 이벤트입니다. CharacterUIService.OnCharacterUIReady 에서 얻으며 각 Client의 시스템 UI 할당을 관찰합니다.
sg.Events.SubscriptionEvent_Character_UIEntity = class()

-- Character와 UIEntity를 이 순서로 전달하는 시스템 UI 할당 이벤트입니다. CharacterUIService.OnCharacterUIReady 에서 얻으며 각 Client의 시스템 UI 할당을 관찰합니다.
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @function(character, ui) 형식. 해제에는 등록 때의 같은 함수 참조 사용
function sg.Events.SubscriptionEvent_Character_UIEntity:AddListener(listener) end

-- Character와 UIEntity를 이 순서로 전달하는 시스템 UI 할당 이벤트입니다. CharacterUIService.OnCharacterUIReady 에서 얻으며 각 Client의 시스템 UI 할당을 관찰합니다.
---@param listener fun(argument1: sg.Character, argument2: sg.UI.UIEntity) @function(character, ui) 형식. 해제에는 등록 때의 같은 함수 참조 사용
function sg.Events.SubscriptionEvent_Character_UIEntity:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Collider)

---@class sg.Events.SubscriptionEvent_Collider @Character의 박치기에 닿은 Collider 하나를 받는 구독 타입입니다. 이벤트를 소유한 Character는 콜백에 다시 전달되지 않습니다. 여러 Character를 구독한다면 각 구독에서 소유 Character 참조를 함께 보관합니다.
sg.Events.SubscriptionEvent_Collider = class()

-- collider 인수를 받는 함수의 구독을 등록합니다. 이벤트 참조는 Character.OnHeadbutt 에서 얻습니다. 이벤트를 소유한 Character는 콜백에 다시 전달되지 않습니다. 여러 Character를 구독한다면 각 구독에서 소유 Character 참조를 함께 보관합니다.
---@param listener fun(argument1: sg.Collider) @function(collider) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_Collider:AddListener(listener) end

-- collider 인수를 받는 함수의 구독을 해제합니다. 이벤트 참조는 Character.OnHeadbutt 에서 얻습니다. 이벤트를 소유한 Character는 콜백에 다시 전달되지 않습니다. 여러 Character를 구독한다면 각 구독에서 소유 Character 참조를 함께 보관합니다.
---@param listener fun(argument1: sg.Collider) @function(collider) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_Collider:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Float)

---@class sg.Events.SubscriptionEvent_Float @하나의 number 인수를 받는 이벤트의 구독 기반입니다. 실제 이벤트는 이 기반을 상속한 구체 이벤트를 제공하는 객체의 속성에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
sg.Events.SubscriptionEvent_Float = class()

-- 형식에 맞는 수신 함수를 한 번 등록합니다. 실제 이벤트는 Slider.onValueChanged에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
---@param listener fun(argument1: number) @function(value) 형식의 수신 함수
function sg.Events.SubscriptionEvent_Float:AddListener(listener) end

-- 처음 등록한 함수 참조로 수신을 해제합니다. 실제 이벤트는 Slider.onValueChanged에서 얻으며, 구독 기반 객체를 별도로 만들거나 Invoke로 발행하지 않습니다.
---@param listener fun(argument1: number) @function(value) 형식의 등록한 동일 함수 참조
function sg.Events.SubscriptionEvent_Float:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Integer)

---@class sg.Events.SubscriptionEvent_Integer @정수 한 개를 전달하는 기본 이벤트 타입입니다. 정수가 점수, 개수, 상태 번호, 변화량 중 무엇인지는 실제 제공처의 계약으로 판단합니다. 숫자 형식만 보고 게임 데이터 의미를 붙이지 않습니다.
sg.Events.SubscriptionEvent_Integer = class()

-- 정수 한 개를 전달하는 기본 이벤트 타입입니다. 정수가 점수, 개수, 상태 번호, 변화량 중 무엇인지는 실제 제공처의 계약으로 판단합니다. 숫자 형식만 보고 게임 데이터 의미를 붙이지 않습니다.
---@param listener fun(argument1: integer) @function(value) 형식의 수신 함수
function sg.Events.SubscriptionEvent_Integer:AddListener(listener) end

-- 정수 한 개를 전달하는 기본 이벤트 타입입니다. 정수가 점수, 개수, 상태 번호, 변화량 중 무엇인지는 실제 제공처의 계약으로 판단합니다. 숫자 형식만 보고 게임 데이터 의미를 붙이지 않습니다.
---@param listener fun(argument1: integer) @function(value) 형식의 등록에 사용한 동일 함수 참조
function sg.Events.SubscriptionEvent_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Item)

---@class sg.Events.SubscriptionEvent_Item @Item 인자를 받는 이벤트의 구독 기반 타입입니다. 한 Item에서 발생한 사용 시작 등의 통지를 받습니다. ItemEvent 자체가 언제 발생할지는 소유한 Item 이벤트 속성의 계약이 정합니다.
sg.Events.SubscriptionEvent_Item = class()

-- Item 인자를 받는 함수를 이벤트에 등록합니다. 한 Item에서 발생한 사용 시작 등의 통지를 받습니다. ItemEvent 자체가 언제 발생할지는 소유한 Item 이벤트 속성의 계약이 정합니다.
---@param listener fun(argument1: sg.Item) @
function sg.Events.SubscriptionEvent_Item:AddListener(listener) end

-- Item 이벤트에 등록한 동일 함수의 구독을 해제합니다. 한 Item에서 발생한 사용 시작 등의 통지를 받습니다. ItemEvent 자체가 언제 발생할지는 소유한 Item 이벤트 속성의 계약이 정합니다.
---@param listener fun(argument1: sg.Item) @
function sg.Events.SubscriptionEvent_Item:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Item_Integer)

---@class sg.Events.SubscriptionEvent_Item_Integer @Item과 정수 변화량을 순서대로 받는 구독 타입입니다. 소유 Inventory와 Player는 콜백 인자가 아닙니다. delta 는 실제 변화량이며 현재 총수량이 필요하면 유효한 Item의 amount 를 읽습니다.
sg.Events.SubscriptionEvent_Item_Integer = class()

-- item, delta 인수를 받는 함수의 구독을 등록합니다. 이벤트 참조는 Inventory.OnItemChanged 에서 얻습니다. 소유 Inventory와 Player는 콜백 인자가 아닙니다. delta 는 실제 변화량이며 현재 총수량이 필요하면 유효한 Item의 amount 를 읽습니다.
---@param listener fun(argument1: sg.Item, argument2: integer) @function(item, delta) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_Item_Integer:AddListener(listener) end

-- item, delta 인수를 받는 함수의 구독을 해제합니다. 이벤트 참조는 Inventory.OnItemChanged 에서 얻습니다. 소유 Inventory와 Player는 콜백 인자가 아닙니다. delta 는 실제 변화량이며 현재 총수량이 필요하면 유효한 Item의 amount 를 읽습니다.
---@param listener fun(argument1: sg.Item, argument2: integer) @function(item, delta) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_Item_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Piece)

---@class sg.Events.SubscriptionEvent_Piece @Piece 하나를 전달하는 이벤트 타입입니다. OnPieceAdded 같은 소유 객체의 이벤트 속성에서 참조를 얻습니다. 공개 생성자로 이벤트를 새로 만들어 Assembly의 속성에 대입하는 방식으로 사용하지 않습니다.
sg.Events.SubscriptionEvent_Piece = class()

-- Piece 이벤트에 Lua 콜백을 등록합니다. 콜백은 function(piece) 형식입니다. 등록이 기존 조각이나 이전 이벤트를 즉시 재생하지 않습니다. 반복 등록을 피하고 필요가 끝나면 같은 함수로 해제합니다.
---@param listener fun(argument1: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece:AddListener(listener) end

-- 등록했던 동일한 Piece 이벤트 콜백을 해제합니다. 등록할 때 사용한 같은 함수 참조를 넘깁니다. 내용이 같은 새 익명 함수를 만들어도 기존 등록 함수와 같아지는 것은 아닙니다. 해제는 조각 구성 변경을 취소하거나 이미 실행한 콜백을 되돌리지 않습니다.
---@param listener fun(argument1: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Piece_Piece)

---@class sg.Events.SubscriptionEvent_Piece_Piece @대표 Piece 변경의 이전·현재 참조를 전달하는 이벤트 타입입니다. OnMainPieceChanged 같은 소유 객체의 이벤트 속성에서 참조를 얻습니다. 공개 생성자로 이벤트를 새로 만들어 Assembly의 속성에 대입하는 방식으로 사용하지 않습니다.
sg.Events.SubscriptionEvent_Piece_Piece = class()

-- Piece 이벤트에 Lua 콜백을 등록합니다. 콜백은 function(previous, current) 형식입니다. 등록이 기존 조각이나 이전 이벤트를 즉시 재생하지 않습니다. 반복 등록을 피하고 필요가 끝나면 같은 함수로 해제합니다.
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece_Piece:AddListener(listener) end

-- 등록했던 동일한 Piece 이벤트 콜백을 해제합니다. 등록할 때 사용한 같은 함수 참조를 넘깁니다. 내용이 같은 새 익명 함수를 만들어도 기존 등록 함수와 같아지는 것은 아닙니다. 해제는 조각 구성 변경을 취소하거나 이미 실행한 콜백을 되돌리지 않습니다.
---@param listener fun(argument1: sg.Piece, argument2: sg.Piece) @
function sg.Events.SubscriptionEvent_Piece_Piece:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Player)

---@class sg.Events.SubscriptionEvent_Player @Player를 콜백 인자로 전달하는 프레임워크 Event의 구독 기반 타입입니다. PlayerEvent 가 이 타입을 상속하며, Creator는 Service에서 받은 실제 Event 참조에 AddListener와 RemoveListener를 호출합니다.
sg.Events.SubscriptionEvent_Player = class()

-- Event가 발생할 때 Player 인자 하나를 받을 함수를 등록합니다. 등록은 이벤트를 발생시키거나 이미 지나간 알림을 재생하지 않습니다. 현재 등록 목록을 즉시 표시해야 한다면 GetPlayers 등의 조회와 이후 Event 구독을 별도로 구성합니다.
---@param listener fun(argument1: sg.Player) @이후 Event 발생 시 호출할 함수; 해제할 때 같은 참조 필요
function sg.Events.SubscriptionEvent_Player:AddListener(listener) end

-- AddListener에 전달했던 함수를 같은 Event에서 해제합니다. Script를 종료하거나 다른 Service/Event로 연결을 바꿀 때 사용합니다. 전체 Event를 비우는 함수가 아니며, 다른 Script의 구독을 찾아 제거하는 용도로 사용하지 않습니다.
---@param listener fun(argument1: sg.Player) @해당 Event의 AddListener에 전달했던 함수 참조
function sg.Events.SubscriptionEvent_Player:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Player_String)

---@class sg.Events.SubscriptionEvent_Player_String @첫 인수는 Player 참조이고 두 번째는 문자열입니다. Player ID 두 개나 Character와 문자열을 받는 형식이 아닙니다. 문자열이 무엇을 뜻하는지는 실제 이벤트 제공처가 정해야 합니다. 이 타입만 보고 채팅 수신·닉네임 변경 이벤트를 만들어 사용하지 않습니다.
sg.Events.SubscriptionEvent_Player_String = class()

-- 첫 인수는 Player 참조이고 두 번째는 문자열입니다. Player ID 두 개나 Character와 문자열을 받는 형식이 아닙니다. 문자열이 무엇을 뜻하는지는 실제 이벤트 제공처가 정해야 합니다. 이 타입만 보고 채팅 수신·닉네임 변경 이벤트를 만들어 사용하지 않습니다.
---@param listener fun(argument1: sg.Player, argument2: string) @function(player, text) 형식의 수신 함수
function sg.Events.SubscriptionEvent_Player_String:AddListener(listener) end

-- 첫 인수는 Player 참조이고 두 번째는 문자열입니다. Player ID 두 개나 Character와 문자열을 받는 형식이 아닙니다. 문자열이 무엇을 뜻하는지는 실제 이벤트 제공처가 정해야 합니다. 이 타입만 보고 채팅 수신·닉네임 변경 이벤트를 만들어 사용하지 않습니다.
---@param listener fun(argument1: sg.Player, argument2: string) @function(player, text) 형식의 등록에 사용한 동일 함수 참조
function sg.Events.SubscriptionEvent_Player_String:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String)

---@class sg.Events.SubscriptionEvent_String @문자열 하나를 콜백 인수로 전달하는 구독 이벤트입니다. 이 타입만으로 문자열의 뜻을 결정하지 않습니다. 예를 들어 CustomProperties.OnPropertyChanged 의 인수는 변경된 키이고, BubblyzService.OnPropertyChanged 의 인수는 해당 서비스가 알리는 속성 이름입니다. 발생 시점과 문자열 의미는 이벤트를 제공하는 멤버 문서에서 확인합니다.
sg.Events.SubscriptionEvent_String = class()

-- 문자열 하나를 콜백 인수로 전달하는 구독 이벤트입니다. 이 타입만으로 문자열의 뜻을 결정하지 않습니다. 예를 들어 CustomProperties.OnPropertyChanged 의 인수는 변경된 키이고, BubblyzService.OnPropertyChanged 의 인수는 해당 서비스가 알리는 속성 이름입니다. 발생 시점과 문자열 의미는 이벤트를 제공하는 멤버 문서에서 확인합니다.
---@param listener fun(argument1: string) @function(value) 형식. 해제에는 등록 때의 같은 함수 참조 사용
function sg.Events.SubscriptionEvent_String:AddListener(listener) end

-- 문자열 하나를 콜백 인수로 전달하는 구독 이벤트입니다. 이 타입만으로 문자열의 뜻을 결정하지 않습니다. 예를 들어 CustomProperties.OnPropertyChanged 의 인수는 변경된 키이고, BubblyzService.OnPropertyChanged 의 인수는 해당 서비스가 알리는 속성 이름입니다. 발생 시점과 문자열 의미는 이벤트를 제공하는 멤버 문서에서 확인합니다.
---@param listener fun(argument1: string) @function(value) 형식. 해제에는 등록 때의 같은 함수 참조 사용
function sg.Events.SubscriptionEvent_String:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_ButtonState)

---@class sg.Events.SubscriptionEvent_String_ButtonState @문자열과 ButtonState 두 인수를 전달합니다. 상태를 true/false로 읽거나 문자열 동작 이름을 물리 키 이름으로 단정하지 않습니다. 포인터 위치나 ID를 전달하는 인수도 이 형식에는 없습니다.
sg.Events.SubscriptionEvent_String_ButtonState = class()

-- 문자열과 ButtonState 두 인수를 전달합니다. 상태를 true/false로 읽거나 문자열 동작 이름을 물리 키 이름으로 단정하지 않습니다. 포인터 위치나 ID를 전달하는 인수도 이 형식에는 없습니다.
---@param listener fun(argument1: string, argument2: sg.ButtonState) @function(actionName, state) 형식의 수신 함수
function sg.Events.SubscriptionEvent_String_ButtonState:AddListener(listener) end

-- 문자열과 ButtonState 두 인수를 전달합니다. 상태를 true/false로 읽거나 문자열 동작 이름을 물리 키 이름으로 단정하지 않습니다. 포인터 위치나 ID를 전달하는 인수도 이 형식에는 없습니다.
---@param listener fun(argument1: string, argument2: sg.ButtonState) @function(actionName, state) 형식의 등록에 사용한 동일 함수 참조
function sg.Events.SubscriptionEvent_String_ButtonState:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_ButtonState_Vector2_Integer)

---@class sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer @네 인자를 받는 입력 이벤트의 구독·해제를 제공하는 기반 형식입니다. InputService가 제공하는 이벤트 참조를 얻어 구독합니다. Lua에서 새 이벤트를 만들거나 직접 발생시키기 위한 형식이 아닙니다.
sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer = class()

-- 이후 입력 통지를 받을 함수를 등록합니다. InputService에서 얻은 OnButtonAction, OnActionPosition, OnClickedActionPosition 참조에 사용합니다. 콜백은 Action 이름, ButtonState, Vector2 위치, 정수 포인터 ID 순서로 네 값을 받습니다.
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @네 콜백 인자를 처리할 함수
function sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer:AddListener(listener) end

-- 등록한 입력 수신 함수를 해제합니다. InputService에서 얻은 OnButtonAction, OnActionPosition, OnClickedActionPosition 참조에 사용합니다. 콜백은 Action 이름, ButtonState, Vector2 위치, 정수 포인터 ID 순서로 네 값을 받습니다.
---@param listener fun(argument1: string, argument2: sg.ButtonState, argument3: sg.Vector2, argument4: integer) @등록할 때 저장한 함수
function sg.Events.SubscriptionEvent_String_ButtonState_Vector2_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_String_Integer)

---@class sg.Events.SubscriptionEvent_String_Integer @아이템 ID 문자열과 편입 수량을 순서대로 받는 구독 타입입니다. 문자열은 Item 참조가 아닙니다. 소유 Inventory와 Player는 이벤트를 얻은 쪽에서 보관하며 콜백에는 다시 전달되지 않습니다.
sg.Events.SubscriptionEvent_String_Integer = class()

-- itemId, amount 인수를 받는 함수의 구독을 등록합니다. 이벤트 참조는 Inventory.OnItemPickedUp 에서 얻습니다. 문자열은 Item 참조가 아닙니다. 소유 Inventory와 Player는 이벤트를 얻은 쪽에서 보관하며 콜백에는 다시 전달되지 않습니다.
---@param listener fun(argument1: string, argument2: integer) @function(itemId, amount) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_String_Integer:AddListener(listener) end

-- itemId, amount 인수를 받는 함수의 구독을 해제합니다. 이벤트 참조는 Inventory.OnItemPickedUp 에서 얻습니다. 문자열은 Item 참조가 아닙니다. 소유 Inventory와 Player는 이벤트를 얻은 쪽에서 보관하며 콜백에는 다시 전달되지 않습니다.
---@param listener fun(argument1: string, argument2: integer) @function(itemId, amount) 형식의 수신 함수. 해제에는 등록에 사용한 같은 함수가 필요합니다.
function sg.Events.SubscriptionEvent_String_Integer:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Tween)

---@class sg.Events.SubscriptionEvent_Tween @VTween 컴포넌트 한 개를 전달하는 재생 이벤트를 구독합니다. VTween.OnTweenStart 와 OnTweenComplete 에서 얻는 이벤트 계열입니다. Lua에서 직접 새 이벤트를 만들거나 임의 발생시키지 않습니다.
sg.Events.SubscriptionEvent_Tween = class()

-- VTween 인자를 받는 Lua 함수를 재생 이벤트에 등록합니다.
---@param listener fun(argument1: sg.VTween) @VTween 인자 하나를 받는 함수입니다.
function sg.Events.SubscriptionEvent_Tween:AddListener(listener) end

-- 등록했던 Lua 함수 참조로 Tween 이벤트 구독을 해제합니다.
---@param listener fun(argument1: sg.VTween) @등록했던 것과 같은 Lua 함수 참조입니다.
function sg.Events.SubscriptionEvent_Tween:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIEntity)

---@class sg.Events.SubscriptionEvent_UIEntity @UIEntity 인자를 받는 이벤트의 공통 구독·해제 기능입니다. InteractPrompt.OnUIShown 과 OnUIHidden 이 사용하는 이벤트 계열입니다. 실제 이벤트는 소유 객체의 프로퍼티에서 얻으며 Lua에서 새로 생성하거나 직접 발생시키지 않습니다.
sg.Events.SubscriptionEvent_UIEntity = class()

-- UIEntity를 받는 Lua 함수를 이벤트에 등록합니다.
---@param listener fun(argument1: sg.UI.UIEntity) @UIEntity 한 개를 받는 Lua 함수입니다.
function sg.Events.SubscriptionEvent_UIEntity:AddListener(listener) end

-- 같은 Lua 함수로 등록한 UIEntity 이벤트 구독을 해제합니다.
---@param listener fun(argument1: sg.UI.UIEntity) @등록할 때 사용한 것과 같은 Lua 함수입니다.
function sg.Events.SubscriptionEvent_UIEntity:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject)

---@class sg.Events.SubscriptionEvent_UIObject @드래그 원본 UIObject 하나를 전달합니다. Prepare와 Begin 중 어느 단계인지는 이벤트를 소유한 속성의 계약으로 구분합니다.
sg.Events.SubscriptionEvent_UIObject = class()

-- UIObject 인자를 받는 함수를 이벤트에 등록합니다. 드래그 원본 UIObject 하나를 전달합니다. Prepare와 Begin 중 어느 단계인지는 이벤트를 소유한 속성의 계약으로 구분합니다.
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.SubscriptionEvent_UIObject:AddListener(listener) end

-- UIObject 이벤트에 등록한 같은 함수의 구독을 해제합니다. 드래그 원본 UIObject 하나를 전달합니다. Prepare와 Begin 중 어느 단계인지는 이벤트를 소유한 속성의 계약으로 구분합니다.
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.SubscriptionEvent_UIObject:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject_UIDragEndReason)

---@class sg.Events.SubscriptionEvent_UIObject_UIDragEndReason @드래그 원본 UIObject와 종료 이유를 전달합니다. Drop은 놓기를 뜻하며 수신 대상의 처리 성공을 보장하지 않습니다.
sg.Events.SubscriptionEvent_UIObject_UIDragEndReason = class()

-- UIObject, UIDragEndReason 인자를 받는 함수를 이벤트에 등록합니다. 드래그 원본 UIObject와 종료 이유를 전달합니다. Drop은 놓기를 뜻하며 수신 대상의 처리 성공을 보장하지 않습니다.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.SubscriptionEvent_UIObject_UIDragEndReason:AddListener(listener) end

-- UIObject, UIDragEndReason 이벤트에 등록한 같은 함수의 구독을 해제합니다. 드래그 원본 UIObject와 종료 이유를 전달합니다. Drop은 놓기를 뜻하며 수신 대상의 처리 성공을 보장하지 않습니다.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.SubscriptionEvent_UIObject_UIDragEndReason:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_UIObject_UIObject_Vector2)

---@class sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2 @수신 UIObject, 드래그 원본 UIObject, 놓은 화면 좌표를 순서대로 전달합니다. UI 입력 수신을 알리며 실제 게임 데이터 변경은 별도 처리입니다.
sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2 = class()

-- UIObject, UIObject, Vector2 인자를 받는 함수를 이벤트에 등록합니다. 수신 UIObject, 드래그 원본 UIObject, 놓은 화면 좌표를 순서대로 전달합니다. UI 입력 수신을 알리며 실제 게임 데이터 변경은 별도 처리입니다.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2:AddListener(listener) end

-- UIObject, UIObject, Vector2 이벤트에 등록한 같은 함수의 구독을 해제합니다. 수신 UIObject, 드래그 원본 UIObject, 놓은 화면 좌표를 순서대로 전달합니다. UI 입력 수신을 알리며 실제 게임 데이터 변경은 별도 처리입니다.
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.SubscriptionEvent_UIObject_UIObject_Vector2:RemoveListener(listener) end



-- Auto Generated VGF Lua File (SubscriptionEvent_Vector2)

---@class sg.Events.SubscriptionEvent_Vector2 @이벤트에서 Vector2 값 하나를 받을 함수를 등록합니다. 직접 new로 만들거나 Call/Invoke로 발생시키는 API는 제공하지 않습니다. Joystick.OnTouchDown처럼 이벤트를 소유한 객체의 속성에서 참조를 얻습니다.
sg.Events.SubscriptionEvent_Vector2 = class()

-- Vector2 한 개를 받는 함수를 이벤트에 등록합니다. 등록 시점에 콜백을 호출하거나 이전 값을 전달하지 않습니다. 이후 이벤트 발생 주체가 보내는 값을 받습니다.
---@param listener fun(argument1: sg.Vector2) @이벤트의 값을 받을 함수입니다. 반환값은 사용하지 않습니다.
function sg.Events.SubscriptionEvent_Vector2:AddListener(listener) end

-- 등록할 때 사용한 같은 함수 참조를 이벤트에서 해제합니다. 함수 내용이 같아도 새로 만든 익명 함수는 기존 함수와 같은 참조가 아닙니다. 이벤트 속성 전체를 nil로 바꾸는 방식으로 해제하지 않습니다.
---@param listener fun(argument1: sg.Vector2) @등록할 때 전달한 동일 함수 참조입니다.
function sg.Events.SubscriptionEvent_Vector2:RemoveListener(listener) end



-- Auto Generated VGF Lua File (ToggleEvent)

---@class sg.Events.ToggleEvent @Toggle.onValueChanged 에서 얻는 이벤트입니다. 콜백 function(value)에 변경 후 선택 상태 boolean을 전달합니다. Toggle 인스턴스나 입력 장치 정보를 자동 인자로 주지 않습니다.
sg.Events.ToggleEvent = class()

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.ToggleEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: boolean) @
function sg.Events.ToggleEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (TweenEvent)

---@class sg.Events.TweenEvent @VTween 컴포넌트 한 개를 전달하는 재생 이벤트를 구독합니다. VTween.OnTweenStart 와 OnTweenComplete 에서 얻는 이벤트 계열입니다. Lua에서 직접 새 이벤트를 만들거나 임의 발생시키지 않습니다.
sg.Events.TweenEvent = class()

-- 
---@param listener fun(argument1: sg.VTween) @
function sg.Events.TweenEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.VTween) @
function sg.Events.TweenEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIEntityEvent)

---@class sg.Events.UIEntityEvent @UIEntity 한 개를 전달하는 객체 이벤트를 구독합니다. InteractPrompt.OnUIShown 과 OnUIHidden 이 사용하는 이벤트 계열입니다. 실제 이벤트는 소유 객체의 프로퍼티에서 얻으며 Lua에서 새로 생성하거나 직접 발생시키지 않습니다.
sg.Events.UIEntityEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIEntity) @
function sg.Events.UIEntityEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIEntity) @
function sg.Events.UIEntityEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectDragEndEvent)

---@class sg.Events.UIObjectDragEndEvent @드래그 원본 UIObject와 종료 이유를 전달합니다. Drop은 놓기를 뜻하며 수신 대상의 처리 성공을 보장하지 않습니다.
sg.Events.UIObjectDragEndEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.UIObjectDragEndEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UIDragEndReason) @
function sg.Events.UIObjectDragEndEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectDropEvent)

---@class sg.Events.UIObjectDropEvent @수신 UIObject, 드래그 원본 UIObject, 놓은 화면 좌표를 순서대로 전달합니다. UI 입력 수신을 알리며 실제 게임 데이터 변경은 별도 처리입니다.
sg.Events.UIObjectDropEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.UIObjectDropEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject, argument2: sg.UI.UIObject, argument3: sg.Vector2) @
function sg.Events.UIObjectDropEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (UIObjectEvent)

---@class sg.Events.UIObjectEvent @드래그 원본 UIObject 하나를 전달합니다. Prepare와 Begin 중 어느 단계인지는 이벤트를 소유한 속성의 계약으로 구분합니다.
sg.Events.UIObjectEvent = class()

-- 
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.UIObjectEvent:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.UI.UIObject) @
function sg.Events.UIObjectEvent:RemoveListener(listener) end



-- Auto Generated VGF Lua File (Vector2Event)

---@class sg.Events.Vector2Event @이벤트에서 Vector2 값 하나를 받을 함수를 등록합니다. 직접 new로 만들거나 Call/Invoke로 발생시키는 API는 제공하지 않습니다. Joystick.OnTouchDown처럼 이벤트를 소유한 객체의 속성에서 참조를 얻습니다.
sg.Events.Vector2Event = class()

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.Vector2Event:AddListener(listener) end

-- 
---@param listener fun(argument1: sg.Vector2) @
function sg.Events.Vector2Event:RemoveListener(listener) end



-- Auto Generated VGF Lua File (Figure)

---@class sg.Figure @Figure는 모델·Animator·부위 슬롯을 묶는 기반 타입입니다. Scene에 생성할 때는 PenguinFigure 또는 HumanoidFigure를 선택합니다. Lua 생성자로 객체를 만들지 않고 Figure 생성 Guide 의 메뉴와 원본을 사용합니다.
---@field activeMotionProfileKey string @현재 적용된 모션 프로필 키를 읽습니다.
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

-- 유효한 Figure에서 지정한 모션 프로파일을 적용합니다. 프로파일이나 필요한 클립을 해석하지 못하면 부분 적용 없이 현재 프로파일을 해제하고 false 를 반환합니다. 기존 명시적 클립 재정의는 유지되므로 false 가 기존 프로파일의 유지나 원본 클립의 완전 복귀를 뜻하지는 않습니다. 권한이 있는 네트워크 Figure에서는 요청 수락과 다른 피어의 적용 완료를 구분합니다.
---@param profileKey string @적용할 프로파일 키
---@return boolean @적용되면 true, 실패하면 false
function sg.Figure:ApplyMotionProfile(profileKey) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Figure:CastByType(type) end

-- 입력 FigurePart의 Slot Id와 일치하는 기존 슬롯을 찾아, 입력 아래 모델 콘텐츠를 복제해 교체합니다. 기존 FigurePart 슬롯 객체를 새 객체로 바꾸거나 입력 원본을 Scene으로 이동하지 않습니다.
---@param partAsset sg.FigurePart @같은 Slot Id와 하나의 일반 모델 콘텐츠를 가진 교체용 원본입니다. 네트워크 경로는 동기화 가능한 등록 자산이어야 합니다.
---@return boolean @bool 하나입니다. 로컬 적용 경로의 true는 콘텐츠 복제·교체가 성공했다는 뜻이고, 권한 Client 경로의 true는 서버 요청을 보냈다는 뜻입니다. 서버에서 이미 같은 원본이 선택돼 있다면 다시 복제하지 않고 true를 반환할 수도 있습니다. 모든 Client 반영이나 실제 애니메이션 호환 시험 완료를 뜻하지 않습니다.
function sg.Figure:ChangePart(partAsset) end

-- 현재 모션 프로파일을 해제합니다. 프로파일이 쓰던 슬롯은 명시적 클립 재정의가 있으면 그 재정의가 유지되고, 없으면 캡처된 원본이 드러납니다. 권한이 있는 네트워크 Figure에서는 요청의 수락과 다른 피어의 적용 완료를 구분합니다.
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

-- 이 Figure에 등록된 MountPoint 중 Anchor 해석이 끝난 지점을 반환합니다. 이름이 같은 뼈 Transform을 검색하거나 MountPoint를 새로 만드는 함수가 아닙니다.
---@param mountPointId string @MountPoint의 식별자입니다. 기본 PenguinFigure 원본의 오른손 ID는 정확히 Righthand입니다.
---@return sg.MountPoint @MountPoint 참조 하나입니다. 빈 문자열·미등록 ID·폐기된 객체·Anchor 미해석 상태는 nil입니다. RightHand 나 뼈 이름으로 바꿔 쓰지 않습니다.
function sg.Figure:GetMountPoint(mountPointId) end

-- 이 Figure에 등록된 Slot Id로 FigurePart를 찾습니다. 슬롯 아래 모델 콘텐츠나 Material을 직접 반환하지 않습니다. 슬롯이 비어 있거나 FullBody 조합 때문에 콘텐츠가 숨겨져 있어도 슬롯 자체는 반환될 수 있습니다.
---@param slotId string @해당 Figure의 부위 식별자입니다. 기본 두 Figure 모두 Head 슬롯을 사용합니다.
---@return sg.FigurePart @FigurePart 참조 하나입니다. 빈 문자열이나 등록되지 않은 식별자는 nil입니다. 반환 앞에 성공 bool이 붙는 함수가 아니므로 local part = ... 로 받습니다.
function sg.Figure:GetPart(slotId) end

-- 지정한 모션 프로파일 키가 Figure 정의에 있는지 확인합니다. true 는 키의 존재만 뜻하며 필요한 클립의 해석, 실제 적용, Animator 재생을 보장하지 않습니다.
---@param profileKey string @확인할 프로파일 키
---@return boolean @키가 있으면 true
function sg.Figure:HasMotionProfile(profileKey) end

-- 등록 애니메이션 키가 있는지 확인합니다. true 는 등록 정보의 존재만 뜻하며 키의 적용, 재생 요청 수락, Animator의 실제 재생을 보장하지 않습니다.
---@param key string @확인할 등록 키
---@return boolean @등록되어 있으면 true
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

-- 등록 애니메이션 키가 현재 재생 중으로 추적되는지 확인합니다. 키가 등록돼 있어도 아직 재생 요청을 받지 않았거나 처리 경로가 달라 false 일 수 있습니다.
---@param key string @확인할 등록 키
---@return boolean @재생 중이면 true
function sg.Figure:IsRegisteredAnimationPlaying(key) end

-- 
---@param targetPosition sg.Vector3 @
function sg.Figure:LookAt(targetPosition) end

-- 등록되고 관리되는 유효한 Material로 Figure 기본 파트의 재질 변경을 요청합니다. Material 참조가 없거나 관리 대상이 아니면 false 입니다. 권한이 있는 네트워크 Figure에서 true 는 요청 수락을 뜻하며 다른 피어의 수신이나 최종 렌더링 완료를 뜻하지 않습니다.
---@param material sg.Material @적용할 등록·관리 Material입니다.
---@return boolean @적용되면 true
function sg.Figure:OverrideMaterialOnBaseParts(material) end

-- 유효한 Figure에 등록한 애니메이션 키의 재생을 요청합니다. key 만 전달하는 호출은 등록할 때 저장한 모드와 유지 설정을 사용합니다. 세 인수를 전달하는 호출은 재생 슬롯과 우선순위를 정하는 mode , 재생을 유지할지 정하는 hold 를 둘 다 반드시 전달합니다. 두 인수 호출은 지원하지 않습니다.
---@param key string @Figure에 이미 등록한 애니메이션 키입니다.
---@return boolean @재생 요청이 현재 처리 경로에서 수락되면 true 입니다.
function sg.Figure:PlayRegisteredAnimation(key) end

-- 유효한 Figure에 등록한 애니메이션 키의 재생을 요청합니다. key 만 전달하는 호출은 등록할 때 저장한 모드와 유지 설정을 사용합니다. 세 인수를 전달하는 호출은 재생 슬롯과 우선순위를 정하는 mode , 재생을 유지할지 정하는 hold 를 둘 다 반드시 전달합니다. 두 인수 호출은 지원하지 않습니다.
---@param key string @Figure에 이미 등록한 애니메이션 키입니다.
---@param mode sg.RegisteredAnimationMode @세 인수 호출에서 사용할 재생 슬롯과 우선순위입니다.
---@param hold boolean @세 인수 호출에서 재생을 유지할지 정합니다.
---@return boolean @재생 요청이 현재 처리 경로에서 수락되면 true 입니다.
function sg.Figure:PlayRegisteredAnimation(key,mode,hold) end

-- 유효한 Figure에 등록 키, 모드, AnimationClip을 등록합니다. hold 를 생략하면 false 이며, 유지할지는 명시적으로 지정합니다. 키나 클립이 유효하지 않거나 권한·등록 조건을 충족하지 못하면 false 입니다. true 는 등록 요청 수락이며 재생 시작을 뜻하지 않습니다.
---@param key string @등록 키
---@param mode sg.RegisteredAnimationMode @등록 모드
---@param clip sg.AnimationClip @등록할 클립
---@param hold boolean @생략 시 false인 유지 설정
---@return boolean @현재 처리 경로에서 등록이 수락되면 true 입니다. clip이 없거나 등록·권한·네트워크 사전 조건을 충족하지 못하면 false 입니다.
function sg.Figure:RegisterAnimation(key,mode,clip,hold) end

-- 유효한 Figure에 등록 키, 모드, AnimationClip을 등록합니다. hold 를 생략하면 false 이며, 유지할지는 명시적으로 지정합니다. 키나 클립이 유효하지 않거나 권한·등록 조건을 충족하지 못하면 false 입니다. true 는 등록 요청 수락이며 재생 시작을 뜻하지 않습니다.
---@param key string @등록 키
---@param mode sg.RegisteredAnimationMode @등록 모드
---@param clip sg.AnimationClip @등록할 클립
---@return boolean @현재 처리 경로에서 등록이 수락되면 true 입니다. clip이 없거나 등록·권한·네트워크 사전 조건을 충족하지 못하면 false 입니다.
function sg.Figure:RegisterAnimation(key,mode,clip) end

-- Figure 전체에 적용한 재질 재정의를 복구하도록 요청합니다. 유효한 Figure와 재질 변경 권한이 필요하며, 권한이 있는 네트워크 Figure에서는 호출 반환이 없으므로 다른 피어의 적용이나 최종 렌더링 완료를 이 호출만으로 판단하지 않습니다.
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

-- 유효한 Figure의 등록 애니메이션 키 정지를 요청합니다. 키가 등록되지 않았거나 현재 처리 경로가 요청을 수락하지 않으면 false 입니다. true 는 요청 수락이며 다른 피어의 수신이나 Animator 정지 완료를 뜻하지 않습니다.
---@param key string @정지할 등록 키
---@return boolean @정지 요청이 수락되면 true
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

-- 유효한 Figure에서 등록 애니메이션 키를 해제합니다. 키가 없거나 현재 처리 경로가 요청을 수락하지 않으면 false 입니다. true 는 해제 요청 수락이며 다른 피어의 수신이나 Animator 상태 변경 완료를 뜻하지 않습니다.
---@param key string @해제할 등록 키
---@return boolean @해제되면 true
function sg.Figure:UnregisterAnimation(key) end



-- Auto Generated VGF Lua File (FigurePart)

---@class sg.FigurePart @Slot Id가 있는 외형 부위 슬롯입니다. Figure.GetPart 로 조회하거나 FigurePart 제작 Guide 의 슬롯을 Inspector에 연결해 사용할 수 있습니다. 콘텐츠가 없어도 슬롯은 존재할 수 있습니다.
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
---@field isVisible boolean @슬롯의 콘텐츠 루트가 존재하고 자체 활성 상태인지 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field materialCount integer @부위 콘텐츠의 Skinned Mesh Material 슬롯 수를 읽습니다.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field rendererEnabled boolean @부위 콘텐츠의 모든 수집된 SkinnedMeshRenderer가 켜져 있는지 읽습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field slotId string @FigurePart의 부위 식별자를 읽습니다.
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

-- 지정 Material 슬롯의 Shader에 해당 이름의 속성이 선언돼 있는지 확인합니다. 속성형을 지정하지 않는 검사이므로 true를 받았어도 Color·Float·Int·Vector 중 어떤 API든 사용할 수 있다는 뜻은 아닙니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯입니다.
---@param propertyName string @Shader의 정확한 속성 이름입니다.
---@return boolean @조건에 맞는 Shader 속성이 있으면 true, 없으면 false 하나를 반환합니다. 속성 값이나 선언 타입을 추가로 반환하지 않습니다.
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

-- 현재 콘텐츠의 Material 캐시를 만들 때 보관한 shared Material 참조를 되돌립니다. 해당 슬롯에서 만든 인스턴스 Material은 정리합니다. 마지막 속성 값 하나나 가장 최근 SetMaterial 직전의 상태만 취소하는 기능이 아닙니다. 콘텐츠가 바뀌어 캐시가 새로 만들어지면 그 새 콘텐츠의 초기 Material이 기준입니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯입니다. 최대255이며 실제 슬롯이 필요합니다.
---@return boolean @로컬 적용이 성공했거나 권한 Client의 요청을 발송했으면 true입니다. 입력·슬롯·권한 조건이 맞지 않으면 false입니다. 모든 Client 반영이나 실제 화면 표시 완료를 뜻하지 않습니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으며 이는 별도 호출 오류입니다.
function sg.FigurePart:RestoreMaterial(materialIndex) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.FigurePart:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.FigurePart:SetActive(active) end

-- 해당 Renderer의 지정 sharedMaterials 슬롯을 입력 Material로 바꿉니다. 앞선 값 변경으로 만든 슬롯의 인스턴스 Material이 있으면 정리합니다. 모든 Renderer나 다른 Material 슬롯을 일괄 교체하지 않습니다. 네트워크 경로에서는 동기화 가능한 등록 Material 자산 ID가 필요하며 로컬 예제는 입력 Material을 직접 사용합니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯입니다. 최대255입니다.
---@param material sg.Material @유효한 Material 리소스 참조입니다. nil로 비우는 입력은 허용하지 않습니다.
---@return boolean @로컬 적용이 성공했거나 권한 Client의 요청을 발송했으면 true입니다. 입력·슬롯·권한 조건이 맞지 않으면 false입니다. 모든 Client 반영이나 실제 화면 표시 완료를 뜻하지 않습니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으며 이는 별도 호출 오류입니다.
function sg.FigurePart:SetMaterial(materialIndex,material) end

-- 지정 슬롯의 색상 속성을 변경합니다. Color로 선언된 속성만 허용합니다. 최초 값 변경 때 현재 Material의 인스턴스를 만들어 사용하므로 프로젝트의 원본 Material 파일을 편집하지 않습니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯, 최대255입니다.
---@param propertyName string @실제 Color 속성 이름입니다.
---@param value sg.Color @설정할 색상 값입니다.
---@return boolean @로컬 적용 성공 또는 권한 Client의 요청 발송 시 true입니다. 입력·슬롯·Material·Shader 타입·권한 조건이 맞지 않으면 false입니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으므로 이 bool 검사로 대신하지 않습니다.
function sg.FigurePart:SetMaterialColor(materialIndex,propertyName,value) end

-- 지정 슬롯의 실수 속성을 변경합니다. Float 또는 Range 선언을 허용합니다. 최초 값 변경 때 현재 Material의 인스턴스를 만들어 사용하므로 프로젝트의 원본 Material 파일을 편집하지 않습니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯, 최대255입니다.
---@param propertyName string @실제 Float/Range 속성 이름입니다.
---@param value number @설정할 실수 값입니다.
---@return boolean @로컬 적용 성공 또는 권한 Client의 요청 발송 시 true입니다. 입력·슬롯·Material·Shader 타입·권한 조건이 맞지 않으면 false입니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으므로 이 bool 검사로 대신하지 않습니다.
function sg.FigurePart:SetMaterialFloat(materialIndex,propertyName,value) end

-- 지정 슬롯의 정수 속성을 변경합니다. 실제 Int 선언만 허용하며 Float·Range를 자동으로 변환하지 않습니다. 최초 값 변경 때 현재 Material의 인스턴스를 만들어 사용하므로 프로젝트의 원본 Material 파일을 편집하지 않습니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯, 최대255입니다.
---@param propertyName string @실제 Int 속성 이름입니다.
---@param value integer @설정할 정수 값입니다.
---@return boolean @로컬 적용 성공 또는 권한 Client의 요청 발송 시 true입니다. 입력·슬롯·Material·Shader 타입·권한 조건이 맞지 않으면 false입니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으므로 이 bool 검사로 대신하지 않습니다.
function sg.FigurePart:SetMaterialInt(materialIndex,propertyName,value) end

-- Shader에 Texture로 선언된 속성만 변경합니다. 최초 속성 변경에서는 현재 Material을 인스턴스로 복제해 사용합니다. nil 텍스처는 false이며 슬롯을 비우는 명령으로 사용하지 않습니다. 네트워크 경로에서는 동기화 가능한 Texture 자산 ID가 추가로 필요합니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯입니다. 최대255입니다.
---@param propertyName string @실제 Texture 속성 이름입니다. 비어 있지 않고128자 이하여야 합니다.
---@param texture sg.Texture @유효한 Texture 리소스입니다. Texture2D도 사용할 수 있습니다.
---@return boolean @로컬 적용이 성공했거나 권한 Client의 요청을 발송했으면 true입니다. 입력·슬롯·권한 조건이 맞지 않으면 false입니다. 모든 Client 반영이나 실제 화면 표시 완료를 뜻하지 않습니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으며 이는 별도 호출 오류입니다.
function sg.FigurePart:SetMaterialTexture(materialIndex,propertyName,texture) end

-- 지정 슬롯의 네 성분 벡터 속성을 변경합니다. Vector로 선언된 속성만 허용합니다. 최초 값 변경 때 현재 Material의 인스턴스를 만들어 사용하므로 프로젝트의 원본 Material 파일을 편집하지 않습니다.
---@param materialIndex integer @0 기반 통합 Material 슬롯, 최대255입니다.
---@param propertyName string @실제 Vector 속성 이름입니다.
---@param value sg.Vector4 @설정할 네 성분 벡터 값입니다.
---@return boolean @로컬 적용 성공 또는 권한 Client의 요청 발송 시 true입니다. 입력·슬롯·Material·Shader 타입·권한 조건이 맞지 않으면 false입니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으므로 이 bool 검사로 대신하지 않습니다.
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

-- 콘텐츠에서 수집한 모든 SkinnedMeshRenderer의 enabled를 같은 값으로 설정합니다. Renderer가 하나도 없으면 false입니다. FigurePart 객체나 콘텐츠 루트의 activeSelf를 바꾸지 않으므로 isVisible과 rendererEnabled가 달라질 수 있습니다.
---@param enabled boolean @각 Renderer에 적용할 활성 값입니다.
---@return boolean @로컬 적용이 성공했거나 권한 Client의 요청을 발송했으면 true입니다. 입력·슬롯·권한 조건이 맞지 않으면 false입니다. 모든 Client 반영이나 실제 화면 표시 완료를 뜻하지 않습니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으며 이는 별도 호출 오류입니다.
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

-- 부위 Material의 색상 속성을 타입을 확인해 읽습니다. Shader 선언이 Color 타입일 때 허용합니다.
---@param materialIndex integer @0부터 materialCount-1까지의 슬롯입니다.
---@param propertyName string @Shader의 실제 속성 이름입니다. 빈 문자열은 실패합니다.
---@return boolean, sg.Color @첫 반환은 조회 성공 bool, 두 번째는 Color 값입니다. 조건이 맞지 않으면 false와 Color(0,0,0,0)을 반환합니다. 값이 0인 것만으로 실패를 판단하지 않습니다.
function sg.FigurePart:TryGetMaterialColor(materialIndex,propertyName) end

-- 부위 Material의 실수 속성을 타입을 확인해 읽습니다. Shader 선언이 Float 또는 Range일 때 허용합니다.
---@param materialIndex integer @0부터 materialCount-1까지의 슬롯입니다.
---@param propertyName string @Shader의 실제 속성 이름입니다. 빈 문자열은 실패합니다.
---@return boolean, number @첫 반환은 조회 성공 bool, 두 번째는 number 값입니다. 조건이 맞지 않으면 false와 0을 반환합니다. 값이 0인 것만으로 실패를 판단하지 않습니다.
function sg.FigurePart:TryGetMaterialFloat(materialIndex,propertyName) end

-- 부위 Material의 정수 속성을 타입을 확인해 읽습니다. 실제 Int 선언만 허용합니다. Float·Range와 [ IntRange] 같은 표시 라벨은 Int 선언으로 간주하지 않습니다.
---@param materialIndex integer @0부터 materialCount-1까지의 슬롯입니다.
---@param propertyName string @Shader의 실제 속성 이름입니다. 빈 문자열은 실패합니다.
---@return boolean, integer @첫 반환은 조회 성공 bool, 두 번째는 number (integer) 값입니다. 조건이 맞지 않으면 false와 0을 반환합니다. 값이 0인 것만으로 실패를 판단하지 않습니다.
function sg.FigurePart:TryGetMaterialInt(materialIndex,propertyName) end

-- 부위 Material의 네 성분 벡터 속성을 타입을 확인해 읽습니다. Shader 선언이 Vector 타입일 때 허용합니다.
---@param materialIndex integer @0부터 materialCount-1까지의 슬롯입니다.
---@param propertyName string @Shader의 실제 속성 이름입니다. 빈 문자열은 실패합니다.
---@return boolean, sg.Vector4 @첫 반환은 조회 성공 bool, 두 번째는 Vector4 값입니다. 조건이 맞지 않으면 false와 Vector4(0,0,0,0)을 반환합니다. 값이 0인 것만으로 실패를 판단하지 않습니다.
function sg.FigurePart:TryGetMaterialVector(materialIndex,propertyName) end



-- Auto Generated VGF Lua File (FreeCameraController)

---@class sg.FreeCameraController @FreeCameraController는 Scene에서 정한 위치와 투영 방식으로 구도를 만드는 controller입니다. 플레이어 추적 전용 조작 모드가 필요하지 않은 고정 시점이나 연출 구도의 시작점으로 사용할 수 있습니다. 생성과 렌즈 설정은 FreeCameraController Guide 를 따릅니다.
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

---@class sg.GameCamera @GameCamera는 클라이언트의 게임 화면 카메라입니다. 월드와 화면 좌표를 변환하고 렌즈·출력 크기를 다룹니다. GameCamera 생성 Guide 로 카메라를 준비합니다.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field farClipPlane number @카메라의 먼 클리핑 거리를 읽거나 설정합니다.
---@field fieldOfView number @Camera의 수직 화각을 읽거나 설정합니다.
---@field forward sg.Vector3 @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field nearClipPlane number @카메라의 가까운 클리핑 거리를 읽거나 설정합니다.
---@field parent sg.GameEntity @
---@field pixelHeight integer @Camera의 현재 출력 높이를 픽셀 단위로 읽습니다.
---@field pixelWidth integer @Camera의 현재 출력 너비를 픽셀 단위로 읽습니다.
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.GameCamera = class()

-- 카메라의 이미지를 촬영하고 비동기 결과를 받을 요청을 만듭니다.
---@param width integer @캡처 이미지의 픽셀 너비입니다. 양수이며 장치의 최대 Texture 크기 이하여야 합니다.
---@param height integer @캡처 이미지의 픽셀 높이입니다. 너비와 같은 크기 조건을 따릅니다.
---@param callback function @function(handle, state) 형태의 완료 통지 함수입니다. 세 번째 인자 위치를 생략하지 않습니다.
---@return sg.CameraCaptureHandle @이 카메라에 속한 CameraCaptureHandle을 반환합니다. 크기·카메라·렌더 환경 검사에서 실패해도 handle이 반환될 수 있으므로 반환만으로 성공을 판정하지 않습니다. 콜백의 state와 GetCapturedImage 결과를 확인합니다.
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

-- 완료된 캡처 요청에서 사용할 수 있는 Texture2D를 얻습니다.
---@param handle sg.CameraCaptureHandle @이 카메라에서 생성하고 아직 해제하지 않은 요청 handle입니다.
---@return sg.Texture2D @사용 가능한 Texture2D 또는 nil입니다. Texture2D의 수명은 캡처 요청의 해제와 카메라 제거에 연결됩니다. 결과를 보관하는 쪽에서 사용을 마치기 전에 ReleaseCapturedImage를 호출하지 않습니다.
function sg.GameCamera:GetCapturedImage(handle) end

-- 이 카메라에서 만든 캡처 요청의 현재 상태를 읽습니다.
---@param handle sg.CameraCaptureHandle @이 카메라의 CaptureAsync에서 받은 요청 handle입니다.
---@return sg.CameraCaptureState @CameraCaptureState를 반환합니다. 정상 진행 중인 요청의 상태 또는 사용할 수 없는 handle에 대한 Failed입니다. 이미지 자체는 반환하지 않습니다.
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

-- 캡처 요청이 소유한 렌더 자원과 결과 이미지의 사용을 끝냅니다.
---@param handle sg.CameraCaptureHandle @사용을 끝낼 이 카메라의 캡처 handle입니다.
function sg.GameCamera:ReleaseCapturedImage(handle) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.GameCamera:Rotate(eulerAngles) end

-- 화면의 픽셀 위치를 통과하는 월드 공간 Ray를 만듭니다.
---@param screenPosition sg.Vector3 @x·y는 화면 픽셀 위치입니다. z는 무시되므로 예제에서는 0을 넣습니다.
---@return sg.Ray @Ray. origin은 Camera의 near plane 위에 있고 direction은 지정한 화면 위치로 향합니다.
function sg.GameCamera:ScreenPointToRay(screenPosition) end

-- 화면 픽셀 좌표를 카메라 기준 정규화 좌표로 바꿉니다.
---@param position sg.Vector3 @x·y는 화면 픽셀 좌표, z는 월드 단위 깊이입니다.
---@return sg.Vector3 @Vector3. x·y는 카메라 기준 정규화 좌표가 되고 z는 월드 단위 깊이를 나타냅니다.
function sg.GameCamera:ScreenToViewportPoint(position) end

-- 화면 픽셀 위치와 깊이로 월드의 한 점을 구합니다.
---@param position sg.Vector3 @x·y는 화면 픽셀 위치, z는 카메라 평면에서 원하는 깊이까지의 월드 단위 거리입니다.
---@return sg.Vector3 @Vector3. 지정한 화면 위치와 깊이에 대응하는 월드 좌표입니다.
function sg.GameCamera:ScreenToWorldPoint(position) end

-- 
---@param active boolean @
function sg.GameCamera:SetActive(active) end

-- 카메라에 있는 Collider의 사용 여부를 설정합니다.
---@param enabled boolean @true이면 Collider를 사용하고 false이면 사용하지 않습니다.
---@return boolean @Collider를 찾아 설정했으면 true, 없으면 false입니다. 값이 이미 같아도 Collider가 있으면 true를 반환합니다.
function sg.GameCamera:SetColliderEnabled(enabled) end

-- 카메라에 있는 Collider의 Trigger 여부를 설정합니다.
---@param isTrigger boolean @true이면 Trigger, false이면 일반 Collider로 설정합니다.
---@return boolean @Collider를 찾아 설정했으면 true, 없으면 false입니다. 값이 이미 같아도 Collider가 있으면 true를 반환합니다.
function sg.GameCamera:SetColliderIsTrigger(isTrigger) end

-- 카메라 구도 전환에 사용할 기본 Blend 형태와 시간을 설정합니다. 카메라의 위치·회전·렌즈 등이 다음 구도로 이어지는 방식을 정하는 값입니다.
---@param style sg.CameraDefaultBlendStyle @기본 전환 곡선입니다. enum 상수를 전달합니다.
---@param timeSeconds number @전환 시간(초)입니다. 생략하면 0, 음수도 0으로 처리합니다. Cut은 이 값과 관계없이 전환 시간이 0입니다.
function sg.GameCamera:SetDefaultBlend(style,timeSeconds) end

-- 카메라 구도 전환에 사용할 기본 Blend 형태와 시간을 설정합니다. 카메라의 위치·회전·렌즈 등이 다음 구도로 이어지는 방식을 정하는 값입니다.
---@param style sg.CameraDefaultBlendStyle @기본 전환 곡선입니다. enum 상수를 전달합니다.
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

-- 정규화된 카메라 위치를 통과하는 월드 공간 Ray를 만듭니다.
---@param viewportPosition sg.Vector3 @x·y는 카메라 기준 정규화 좌표입니다. 왼쪽 아래 (0,0), 오른쪽 위 (1,1)이며 z는 무시됩니다.
---@return sg.Ray @Ray. origin은 Camera의 near plane 위에 있고 direction은 지정한 정규화 위치로 향합니다.
function sg.GameCamera:ViewportPointToRay(viewportPosition) end

-- 카메라 기준 정규화 좌표를 화면 픽셀 좌표로 바꿉니다.
---@param position sg.Vector3 @x·y는 카메라 기준 정규화 좌표, z는 월드 단위 깊이입니다.
---@return sg.Vector3 @Vector3. x·y는 왼쪽 아래를 기준으로 한 화면 픽셀 좌표이며 z는 월드 단위 깊이입니다.
function sg.GameCamera:ViewportToScreenPoint(position) end

-- 정규화된 카메라 좌표와 깊이로 월드 위치를 구합니다.
---@param position sg.Vector3 @x·y는 카메라 기준 정규화 좌표, z는 카메라 평면에서 원하는 깊이까지의 월드 단위 거리입니다.
---@return sg.Vector3 @Vector3. 지정한 정규화 위치와 깊이에 대응하는 월드 좌표입니다.
function sg.GameCamera:ViewportToWorldPoint(position) end

-- 월드의 한 점을 화면 픽셀 좌표로 변환합니다.
---@param position sg.Vector3 @월드 좌표 (x, y, z). 객체의 로컬 위치를 넣으려면 먼저 월드 위치로 변환해야 합니다.
---@return sg.Vector3 @Vector3. x·y는 왼쪽 아래가 (0,0)인 화면 픽셀 좌표이며 z는 카메라에서의 깊이를 월드 단위로 나타냅니다.
function sg.GameCamera:WorldToScreenPoint(position) end

-- 월드의 한 점을 카메라 기준 정규화 좌표로 변환합니다.
---@param position sg.Vector3 @변환할 월드 좌표 (x, y, z).
---@return sg.Vector3 @Vector3. x·y는 카메라의 왼쪽 아래 (0,0), 오른쪽 위 (1,1)를 기준으로 하며 z는 카메라에서의 깊이입니다.
function sg.GameCamera:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (GameEntity)

---@class sg.GameEntity @GameEntity는 위치·회전 같은 공간 정보를 읽고 자식 객체를 조회할 때 사용하는 공통 타입입니다. 직접 생성하는 추상 타입이므로 Scene의 구체 GameEntity를 Inspector의 __EX_VARIABLE__.gameEntity() 참조에 연결하거나 조회 API의 결과를 사용합니다.
---@field activeSelf boolean @객체 자신의 활성 설정값을 읽습니다.
---@field childCount integer @직접 자식 항목 수를 읽습니다. 후손 전체의 개수나 Entity만 필터링한 개수는 아닙니다.
---@field eulerAngles sg.Vector3 @객체의 월드 회전을 Euler 각도로 읽거나 설정합니다.
---@field forward sg.Vector3 @객체의 전방 축을 월드 방향으로 읽거나 설정합니다.
---@field layer string @객체의 현재 레이어 이름을 읽습니다. 레이어 정의가 없거나 이름을 해석할 수 없으면 nil입니다.
---@field localEulerAngles sg.Vector3 @부모 기준 로컬 회전을 Euler 각도로 읽거나 설정합니다.
---@field localPosition sg.Vector3 @객체의 부모 기준 로컬 위치를 읽거나 설정합니다.
---@field localRotation sg.Quaternion @부모 기준 로컬 회전을 Quaternion으로 읽거나 설정합니다.
---@field localScale sg.Vector3 @객체의 로컬 배율을 읽거나 설정합니다.
---@field lossyScale sg.Vector3 @부모의 영향을 반영한 객체의 월드 배율을 읽습니다.
---@field name string @
---@field parent sg.GameEntity @현재 공개 공간 부모를 읽습니다.
---@field position sg.Vector3 @객체 원점의 월드 위치를 읽거나 설정합니다.
---@field right sg.Vector3 @객체의 오른쪽 축을 월드 방향으로 읽거나 설정합니다.
---@field rotation sg.Quaternion @객체의 월드 회전을 Quaternion으로 읽거나 설정합니다.
---@field tags string[] @객체 자신의 태그를 1 기준 Lua 테이블로 읽습니다. 태그가 없으면 "Untagged" 한 항목을 반환합니다.
---@field up sg.Vector3 @객체의 위쪽 축을 월드 방향으로 읽거나 설정합니다.
sg.GameEntity = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.GameEntity:CastByType(type) end

-- 객체가 속한 관리 영역에 제거를 요청합니다. 단순히 보이지 않게 했다가 다시 사용할 목적이면 Entity의 SetActive와 제거 요청을 구분합니다.
function sg.GameEntity:Destroy() end

-- 이름 또는 상대 경로로 후손 Entity 하나를 찾습니다. 이름 검색은 모든 후손을 순회하고, 슬래시가 든 경로는 Root의 직접 자식에서 각 구간을 따라갑니다. Root 자신은 검색하지 않습니다.
---@param query string @이름 또는 상대 경로입니다. 예: Door, Area/Door.
---@return sg.Entity @일치하는 첫 Entity 참조를 반환하며, 없으면 nil입니다. 타입 필터는 해당 타입과 그 하위 타입을 포함합니다. Entity 계열이 아닌 타입을 전달해도 nil입니다. 파괴 대기 중인 항목은 검색에서 제외합니다.
function sg.GameEntity:Find(query) end

-- 이름 또는 상대 경로로 후손 Entity 하나를 찾습니다. 이름 검색은 모든 후손을 순회하고, 슬래시가 든 경로는 Root의 직접 자식에서 각 구간을 따라갑니다. Root 자신은 검색하지 않습니다.
---@generic T
---@param query string @이름 또는 상대 경로입니다. 예: Door, Area/Door.
---@param type T @Entity 계열의 타입 필터입니다. 문자열 타입명이 아닌 타입 값을 전달합니다.
---@return T @일치하는 첫 Entity 참조를 반환하며, 없으면 nil입니다. 타입 필터는 해당 타입과 그 하위 타입을 포함합니다. Entity 계열이 아닌 타입을 전달해도 nil입니다. 파괴 대기 중인 항목은 검색에서 제외합니다.
function sg.GameEntity:Find(query,type) end

-- 같은 이름을 가진 후손 Entity를 모두 찾습니다. 이름만 받으며 경로 검색에는 사용하지 않습니다. Root 자신은 결과에서 제외합니다.
---@param name string @슬래시가 없는 객체 이름입니다. 대소문자를 구분합니다.
---@return sg.Entity[] @일치하는 Entity를 담은 1 기준 연속 Lua 테이블을 반환합니다. 일치 항목이 없거나, 이름이 비었거나 공백뿐이거나 /를 포함하거나, Entity 계열이 아닌 타입 필터이면 빈 테이블입니다. 파괴 대기 중인 항목은 제외합니다.
function sg.GameEntity:FindAll(name) end

-- 같은 이름을 가진 후손 Entity를 모두 찾습니다. 이름만 받으며 경로 검색에는 사용하지 않습니다. Root 자신은 결과에서 제외합니다.
---@generic T
---@param name string @슬래시가 없는 객체 이름입니다. 대소문자를 구분합니다.
---@param type T @Entity 계열의 타입 값입니다. 해당 타입과 하위 타입을 포함합니다.
---@return T[] @일치하는 Entity를 담은 1 기준 연속 Lua 테이블을 반환합니다. 일치 항목이 없거나, 이름이 비었거나 공백뿐이거나 /를 포함하거나, Entity 계열이 아닌 타입 필터이면 빈 테이블입니다. 파괴 대기 중인 항목은 제외합니다.
function sg.GameEntity:FindAll(name,type) end

-- 직접 자식을 0부터 시작하는 인덱스로 조회합니다. 하위 자손까지 검색하려면 Find를 사용합니다.
---@param index integer @직접 자식의 인덱스입니다. 첫 항목은 0입니다.
---@return sg.Entity @해당 항목이 Entity이면 그 참조를 반환합니다. 음수 또는 childCount 이상의 인덱스, Entity로 반환할 수 없는 항목이면 nil입니다. 예외를 피하려고 임의로 마지막 인덱스를 보정하지 않으며 호출자가 nil을 처리합니다.
function sg.GameEntity:GetChild(index) end

-- 직접 자식 중 Entity만 담은 Lua 테이블을 가져옵니다. 손자 이하의 후손은 포함하지 않습니다.
---@return sg.Entity[] @첫 항목 인덱스가 1인 연속 테이블입니다. Entity 자식이 없으면 빈 테이블을 반환합니다. 반환된 테이블의 항목을 바꿔도 Hierarchy 편집 명령이 되지는 않습니다.
function sg.GameEntity:GetChildren() end

-- 객체 자신의 태그에 지정한 문자열이 있는지 확인합니다. 태그가 하나도 없으면 Untagged를 기본 태그로 취급합니다.
---@param tag string @검사할 태그 문자열입니다.
---@return boolean @태그가 있으면 true, 없으면 false입니다. 태그 목록이 비어 있는 객체에 정확히 "Untagged"를 검사하면 true입니다. 하위 객체의 태그는 검색하지 않습니다.
function sg.GameEntity:HasTag(tag) end

-- 월드 방향을 객체 기준 로컬 방향으로 변환합니다. 회전을 역으로 반영하고 위치와 배율은 반영하지 않습니다. 월드 방향을 객체의 축을 기준으로 해석할 때 사용합니다.
---@param direction sg.Vector3 @월드 공간의 방향입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:InverseTransformDirection(direction) end

-- 월드 위치를 객체 기준 로컬 위치로 변환합니다. 다른 월드 지점이 이 객체의 원점에서 어느 위치인지 계산할 때 사용합니다.
---@param position sg.Vector3 @월드 공간의 점입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:InverseTransformPoint(position) end

-- 월드 벡터를 객체의 로컬 벡터로 변환합니다. 회전과 배율을 역으로 반영하며, 객체의 위치는 계산에 더하거나 빼지 않습니다.
---@param vector sg.Vector3 @월드 공간의 벡터입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:InverseTransformVector(vector) end

-- 객체의 전방이 지정한 월드 위치를 향하도록 회전합니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치입니다. 객체 자신과 겹치지 않는 지점을 사용합니다.
function sg.GameEntity:LookAt(targetPosition) end

-- 현재 회전에 로컬 축 기준 Euler 회전을 더합니다.
---@param eulerAngles sg.Vector3 @추가할 로컬 축 기준 Euler 회전량이며 단위는 도입니다.
function sg.GameEntity:Rotate(eulerAngles) end

-- GameEntity 자신의 활성 상태를 설정합니다.
---@param active boolean @true이면 활성, false이면 비활성으로 설정합니다.
function sg.GameEntity:SetActive(active) end

-- GameEntity의 부모와 선택한 로컬 Transform 값을 설정합니다.
---@param gameEntity sg.GameEntity @새 부모 참조입니다.
function sg.GameEntity:SetParent(gameEntity) end

-- GameEntity의 부모와 선택한 로컬 Transform 값을 설정합니다.
---@param gameEntity sg.GameEntity @새 부모 참조입니다.
---@param localPosition sg.Vector3 @두 번째·세 번째·네 번째 호출 형식에서 전달하는 새 부모 기준 로컬 위치입니다.
function sg.GameEntity:SetParent(gameEntity,localPosition) end

-- GameEntity의 부모와 선택한 로컬 Transform 값을 설정합니다.
---@param gameEntity sg.GameEntity @새 부모 참조입니다.
---@param localPosition sg.Vector3 @두 번째·세 번째·네 번째 호출 형식에서 전달하는 새 부모 기준 로컬 위치입니다.
---@param localRotation sg.Vector3 @세 번째·네 번째 호출 형식에서 localPosition 뒤에 전달하는 로컬 Euler 회전각입니다. Quaternion 인자가 아닙니다.
function sg.GameEntity:SetParent(gameEntity,localPosition,localRotation) end

-- GameEntity의 부모와 선택한 로컬 Transform 값을 설정합니다.
---@param gameEntity sg.GameEntity @새 부모 참조입니다.
---@param localPosition sg.Vector3 @두 번째·세 번째·네 번째 호출 형식에서 전달하는 새 부모 기준 로컬 위치입니다.
---@param localRotation sg.Vector3 @세 번째·네 번째 호출 형식에서 localPosition 뒤에 전달하는 로컬 Euler 회전각입니다. Quaternion 인자가 아닙니다.
---@param localScale sg.Vector3 @네 번째 호출 형식에서 localRotation 뒤에 전달하는 로컬 크기입니다.
function sg.GameEntity:SetParent(gameEntity,localPosition,localRotation,localScale) end

-- 월드 위치와 Quaternion 회전을 함께 설정합니다.
---@param position sg.Vector3 @설정할 월드 위치입니다.
---@param rotation sg.Quaternion @설정할 월드 회전입니다.
function sg.GameEntity:SetTransform(position,rotation) end

-- 로컬 방향을 월드 방향으로 변환합니다. 회전을 반영하고 위치와 배율은 반영하지 않습니다. 객체가 바라보는 방향을 월드에서 사용할 때 선택합니다.
---@param direction sg.Vector3 @로컬 공간의 방향입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:TransformDirection(direction) end

-- 객체의 로컬 위치를 월드 위치로 변환합니다. 객체의 위치·회전·배율을 모두 반영하므로, 물체의 특정 지점을 월드 좌표로 계산할 때 사용합니다.
---@param position sg.Vector3 @로컬 공간의 점입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:TransformPoint(position) end

-- 로컬 벡터를 월드 벡터로 변환합니다. 회전과 배율을 반영하고 객체의 위치는 더하지 않습니다. 길이에도 객체의 배율을 적용할 때 사용합니다.
---@param vector sg.Vector3 @로컬 공간의 벡터입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.GameEntity:TransformVector(vector) end

-- 월드 좌표 기준 변위만큼 객체를 이동합니다.
---@param delta sg.Vector3 @월드 기준 변위입니다.
function sg.GameEntity:Translate(delta) end



-- Auto Generated VGF Lua File (GenericFigure)

---@class sg.GenericFigure @외부 FBX의 골격과 FullBody 슬롯을 사용하는 Figure입니다. GenericFigure 생성 Guide 를 따라 원본을 만들고 Scene 인스턴스를 준비합니다. 모델 파일 자체와 GenericFigure 참조를 구분합니다. Lua 생성자로 만들지 않습니다.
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

---@class sg.Gradient @Gradient는 위치별 색 키와 알파 키를 가진 색 변화 데이터입니다. 평가 위치는 0부터1까지이며 실제 초 단위 시간이 아닙니다. 진행률을 전달할 수는 있지만 Evaluate가 시간을 진행시키거나 매 프레임 자동 실행되지는 않습니다.
sg.Gradient = class()

-- Gradient는 위치별 색 키와 알파 키를 가진 색 변화 데이터입니다. 평가 위치는 0부터1까지이며 실제 초 단위 시간이 아닙니다. 진행률을 전달할 수는 있지만 Evaluate가 시간을 진행시키거나 매 프레임 자동 실행되지는 않습니다.
---@param time number @Gradient를 평가할 위치. 기준 범위0 ~ 1이며 경과 초가 아님
---@return sg.Color @Color 한 개입니다. r·g·b·a로 성분을 읽을 수 있습니다. 성공 bool이나 여러 숫자를 각각 반환하는 메서드는 아닙니다.
function sg.Gradient:Evaluate(time) end



-- Auto Generated VGF Lua File (HumanoidFigure)

---@class sg.HumanoidFigure @기본 HumanoidFigure를 생성해 이 타입의 부위 슬롯과 골격을 사용합니다. 단순한 모델 파일과 Figure Scene 인스턴스를 구분합니다. Lua 생성자로 객체를 만들지 않고 Figure 생성 Guide 의 메뉴와 원본을 사용합니다.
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

---@class sg.InGameProduct @GetProducts 의 성공 콜백에서 얻는 상품 참조입니다. 직접 생성하거나 프로퍼티를 대입해 플랫폼 상품을 편집하는 객체가 아닙니다.
---@field Description string @선택한 상품 응답의 설명 문자열을 읽습니다.
---@field IsActive boolean @상품 응답의 활성 상태를 확인합니다.
---@field IsDeleted boolean @상품 응답의 삭제 상태를 읽습니다.
---@field IsItem boolean @상품이 pass 이외 유형으로 분류되는지 확인합니다.
---@field IsPass boolean @상품 유형이 pass로 분류되는지 확인합니다.
---@field Price integer @상품 응답의 정수 가격 값을 읽고 표시 정책과 구분합니다.
---@field ProductId string @상품 목록에서 받은 실제 상품 식별자를 읽습니다.
---@field Title string @상품 응답의 제목을 목록과 상세 화면에 표시합니다.
sg.InGameProduct = class()

-- 상품 응답의 썸네일 주소를 이용해 이미지를 불러오고 sg.Sprite 참조를 콜백으로 전달합니다. 이미 받은 썸네일이 있으면 호출 중에 바로 콜백을 실행합니다. 여러 호출이 다운로드를 기다리는 동안에는 같은 작업의 결과를 받도록 보관됩니다.
---@param callback function @function(sprite)
function sg.InGameProduct:GetThumbnailAsync(callback) end

-- 현재 Client 플레이어가 해당 상품을 구매했는지 조회합니다. 다른 Player ID를 지정하는 오버로드는 없습니다. Server에서 특정 플레이어를 조회하려면 GetPurchaseHistory 를 사용합니다.
---@param callback function @function(purchased)
function sg.InGameProduct:IsPurchasedAsync(callback) end



-- Auto Generated VGF Lua File (InGameProductsService)

---@class sg.InGameProductsService @현재 Room에서 상품 기능에 접근하는 서비스입니다. this.serviceApi.inGameProductsService 로 참조를 얻습니다. Client는 상품 목록을 읽고 재화 UI와 구매 요청을 다루며, Server는 구매 통지와 구매 이력을 다룹니다.
sg.InGameProductsService = class()

-- LoadShop 으로 준비한 시스템 재화 UI를 닫고 그 UI의 상점 이동 연결을 정리합니다. 열려 있는 재화 UI가 없으면 아무 작업 없이 끝납니다.
function sg.InGameProductsService:CloseShop() end

-- 현재 프로젝트의 상품 목록을 InGameProduct 참조 배열로 받습니다. 성공 응답 뒤 약 60초 동안은 보관한 응답을 재사용할 수 있어 매번 최신 플랫폼 요청을 보내지는 않습니다. 목록은 자동으로 화면에 표시되지 않습니다.
---@param callback function @function(code, message, products)
function sg.InGameProductsService:GetProducts(callback) end

-- 현재 연결된 플레이어의 특정 상품 구매 이력을 요청합니다. Player의 id 와 실제 Product ID를 사용합니다. 전체 플레이어의 구매 이력을 검색하거나 여러 상품의 목록을 돌려주는 메서드는 아닙니다.
---@param playerId integer @현재 연결된 Player의 id
---@param productId string @조회할 상품의 실제 Product ID
---@param callback function @function(code, message, playerId, history)
function sg.InGameProductsService:GetPurchaseHistory(playerId,productId,callback) end

-- 시스템 재화 UI를 준비합니다. 상품 목록의 카드를 만들거나 GetProducts 를 대신 실행하는 메서드는 아닙니다. 최신 재화 정보가 필요하면 먼저 요청하고, 받은 값으로 재화 UI를 준비합니다. 이미 해당 UI가 있으면 성공 콜백으로 즉시 끝납니다.
---@param callback function @function(code, message)
function sg.InGameProductsService:LoadShop(callback) end

-- GetProducts 로 받은 Product ID의 구매 확인 UI를 엽니다. 사용자가 구매를 선택하면 재화 확인과 Server 요청으로 이어집니다. 상품 제목을 Product ID 대신 넣지 않습니다.
---@param productId string @조회한 상품의 ProductId
---@param callback function @function(code, message, productId)
function sg.InGameProductsService:PurchaseProduct(productId,callback) end

-- Server의 구매 요청 처리 중 실제 플랫폼 구매 응답을 받은 지점에 연결할 콜백을 지정합니다. 성공 응답만 받는 이벤트가 아니므로 코드부터 검사합니다. 상품·재화 사전 검사에서 끝난 실패나 응답 대기 시간 초과 등 모든 종료를 보고하는 함수도 아닙니다.
---@param callback function @function(code, message, playerId, productId)
function sg.InGameProductsService:RegisterPurchasedCallback(callback) end



-- Auto Generated VGF Lua File (InputBindingData)

---@class sg.InputBindingData @InputBindingData는 장치 종류와 키 문자열을 묶은 입력 바인딩 설명 값 입니다. InputService.GetInputsInAction 의 목록 항목으로 얻거나 직접 새 값을 만들 수 있습니다. 조회 결과는 설정된 바인딩에서 새로 만든 값이며 지금 눌린 키 상태나 원본 바인딩 편집 핸들이 아닙니다.
---@field deviceType sg.InputDeviceType @설명 값이 나타내는 입력 장치 종류를 읽고 바꿉니다.
---@field key string @설명 값에 저장된 키 또는 마우스 버튼 문자열을 읽고 바꿉니다.
sg.InputBindingData = class()

-- constructor ()
---@return sg.InputBindingData
---@overload fun():sg.InputBindingData
function sg.InputBindingData.New() end



-- Auto Generated VGF Lua File (InputBindingHandler)

---@class sg.InputBindingHandler @UIObject에 붙여 입력 Action의 UI Binding을 선택하는 컴포넌트입니다. UI 버튼의 포인터 누름·놓음을 연결하거나, 선택한 Vector2 Binding에 방향 값을 넣을 때 사용합니다. 입력 Action 자체는 InputService 가 사용하는 입력 설정에 먼저 만듭니다.
---@field gameEntity sg.GameEntity @컴포넌트의 소유 객체를 읽습니다.
---@field inputEnabled boolean @UI 버튼의 포인터 동작 전달 여부를 설정합니다.
---@field name string @소유 객체의 이름을 읽습니다.
sg.InputBindingHandler = class()

-- 현재 이 컴포넌트에 저장된 Action 이름으로 GetInputKeysInAction 를 호출합니다. 키보드 키 이름을 읽습니다. 선택한 Binding 한 행에만 한정하지 않고 Action 전체를 조회합니다.
---@return string[] @string 배열입니다. Action 이름이 비어 있거나 해당 Action을 찾지 못하면 빈 배열입니다. 조회 대상에 포함되는 키보드·마우스 Binding이 없어도 비어 있을 수 있습니다. 초기화된 소유 객체와 입력 설정이 필요하며, 없는 컴포넌트 참조를 호출하는 경우의 안전한 빈 배열을 보장하지 않습니다.
function sg.InputBindingHandler:GetInputKeys() end

-- 현재 이 컴포넌트에 저장된 Action 이름으로 GetInputMousesInAction 를 호출합니다. 마우스 버튼 이름을 읽습니다. 선택한 Binding 한 행에만 한정하지 않고 Action 전체를 조회합니다.
---@return string[] @string 배열입니다. Action 이름이 비어 있거나 해당 Action을 찾지 못하면 빈 배열입니다. 조회 대상에 포함되는 키보드·마우스 Binding이 없어도 비어 있을 수 있습니다. 초기화된 소유 객체와 입력 설정이 필요하며, 없는 컴포넌트 참조를 호출하는 경우의 안전한 빈 배열을 보장하지 않습니다.
function sg.InputBindingHandler:GetInputMouses() end

-- 현재 이 컴포넌트에 저장된 Action 이름으로 GetInputsInAction 를 호출합니다. 장치 형식과 키 문자열을 함께 읽습니다. 선택한 Binding 한 행에만 한정하지 않고 Action 전체를 조회합니다.
---@return sg.InputBindingData[] @InputBindingData 배열입니다. Action 이름이 비어 있거나 해당 Action을 찾지 못하면 빈 배열입니다. 조회 대상에 포함되는 키보드·마우스 Binding이 없어도 비어 있을 수 있습니다. 초기화된 소유 객체와 입력 설정이 필요하며, 없는 컴포넌트 참조를 호출하는 경우의 안전한 빈 배열을 보장하지 않습니다.
function sg.InputBindingHandler:GetInputs() end

-- Action과 Binding 경로를 저장하고 현재 입력 설정에서 대상을 다시 찾습니다. 이전에 연결한 Binding 참조는 먼저 지워집니다. 따라서 잘못된 이름을 주면 이전 연결을 유지하지 않습니다.
---@param actionName string @입력 Action의 정확한 이름
---@param bindingName string @Binding 행 이름 또는 / 로 연결한 자식 경로
function sg.InputBindingHandler:Rebind(actionName,bindingName) end

-- 연결된 Vector2 Binding에 값을 저장합니다. Rebind 나 컴포넌트 시작 과정에서 유효한 Vector2 Binding을 찾지 못하면 아무 값도 저장하지 않고 끝납니다. Button Binding이나 방향 복합 Binding 전체에 대한 호출은 같은 동작을 제공하지 않습니다.
---@param value sg.Vector2 @선택한 Vector2 Binding에 저장할 값
function sg.InputBindingHandler:SetVector2Value(value) end



-- Auto Generated VGF Lua File (InputLocks)

---@class sg.InputLocks @입력 차단을 채널 또는 Action별로 기록하는 객체입니다. 실제 Game의 입력을 다룰 때는 this.serviceApi.inputService.gate 를 사용합니다. sg.InputLocks.New() 로 만든 객체는 독립적인 기록이며 현재 Game에 자동 연결되지 않습니다.
---@field isBlocked boolean @Gameplay 또는 Camera 채널 차단 여부를 읽습니다.
---@field SYSTEM_LOCK_KEY integer @시스템 입력 차단 예약 키입니다.
---@field SYSTEM_PLATFORM_LOCK_KEY integer @플랫폼 시스템 입력 차단 예약 키입니다.
sg.InputLocks = class()

-- constructor ()
---@return sg.InputLocks
---@overload fun():sg.InputLocks
function sg.InputLocks.New() end

-- 동일한 태그와 채널로 호출할 때마다 횟수를 1 늘립니다. 처음 호출하면 1입니다. 여러 진입 경로가 각각 진입·종료를 짝지어 관리할 때 사용합니다. 이미 차단 중이어도 횟수를 늘리고 싶지 않으면 Set을 사용합니다. 빈 문자열과 공백뿐인 태그는 기록하지 않습니다.
---@param tag string @이 차단을 관리하는 코드의 식별 문자열. 대소문자를 구분합니다.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay 또는 sg.InputChannel.Camera
function sg.InputLocks:Block(tag,channel) end

-- 같은 Action과 태그로 호출할 때마다 횟수를 1 늘립니다. 특정 조작만 막고 다른 조작을 유지해야 할 때 사용합니다. 채널 전체를 막는 Block과 저장 영역이 다릅니다.
---@param tag string @차단을 관리하는 코드의 태그. 대소문자를 구분합니다.
---@param actionName string @정확한 Action 이름. 대소문자를 구분합니다.
function sg.InputLocks:BlockAction(tag,actionName) end

-- 해당 태그·채널의 횟수와 관계없이 기록을 제거합니다. 태그가 없으면 바뀌는 기록도 없습니다. 같은 채널의 다른 태그, 다른 채널의 같은 태그, Action별 차단과 시스템 차단은 이 호출의 제거 대상이 아닙니다. 빈 문자열과 공백뿐인 태그는 무시합니다.
---@param tag string @이 차단을 관리하는 코드의 식별 문자열. 대소문자를 구분합니다.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay 또는 sg.InputChannel.Camera
function sg.InputLocks:Clear(tag,channel) end

-- 횟수와 관계없이 지정한 Action의 지정 태그를 제거합니다. 해당 Action의 다른 태그와 같은 태그의 다른 Action 기록은 유지합니다. 지정한 Action이나 태그가 없으면 그대로 끝납니다. 빈 문자열이나 공백뿐인 인자는 무시합니다.
---@param tag string @차단을 관리하는 코드의 태그. 대소문자를 구분합니다.
---@param actionName string @정확한 Action 이름. 대소문자를 구분합니다.
function sg.InputLocks:ClearActionByTag(tag,actionName) end

-- 모든 Action 기록을 순회하며 지정한 태그를 제거합니다. 다른 태그는 유지하고, 태그가 하나도 남지 않은 Action 기록만 정리합니다. 한 기능이 여러 Action을 막았다가 종료될 때 사용합니다.
---@param tag string @차단을 관리하는 코드의 태그. 대소문자를 구분합니다.
function sg.InputLocks:ClearAllActionsByTag(tag) end

-- 지정한 태그·채널의 횟수만 읽습니다. 없는 태그 또는 빈 문자열·공백뿐인 태그는 0입니다. 같은 채널의 다른 태그, 시스템 차단, Action별 차단을 합산하지 않습니다. 반복 등록과 해제 횟수가 맞는지 진단할 때 사용합니다.
---@param tag string @이 차단을 관리하는 코드의 식별 문자열. 대소문자를 구분합니다.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay 또는 sg.InputChannel.Camera
---@return integer @해당 태그의 integer 횟수입니다. 정상적인 증가·감소 관리에서 기록이 없으면 0입니다.
function sg.InputLocks:GetCount(tag,channel) end

-- 해당 Action에 태그 기록이 하나라도 있으면 true입니다. 어떤 태그가 원인인지나 횟수는 반환하지 않습니다. 등록된 Action 목록을 확인하는 API도 아닙니다.
---@param actionName string @정확한 Action 이름. 대소문자를 구분합니다.
---@return boolean @boolean입니다. 기록이 없거나 Action 이름이 빈 문자열이면 false입니다.
function sg.InputLocks:IsActionBlocked(actionName) end

-- 지정한 채널에 시스템 차단 또는 태그 차단이 하나라도 있으면 true입니다. 어떤 태그가 원인인지는 반환하지 않습니다. Action별 차단이나 InputService.isInputLock을 포함하는 최종 입력 허용 판정은 아닙니다.
---@param channel sg.InputChannel @Gameplay 또는 Camera
---@return boolean @boolean입니다. 해당 채널의 시스템·태그 기록이 모두 없으면 false입니다.
function sg.InputLocks:IsChannelBlocked(channel) end

-- 태그·채널 기록이 없으면 횟수 1을 추가합니다. 이미 있으면 기존 횟수를 유지합니다. 반복 호출해도 새로운 횟수를 쌓지 않는 상태 관리에 적합합니다. 이미 Block으로 2를 만든 기록을 Set으로 1로 바꾸지는 않습니다. 빈 문자열과 공백뿐인 태그는 무시합니다.
---@param tag string @이 차단을 관리하는 코드의 식별 문자열. 대소문자를 구분합니다.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay 또는 sg.InputChannel.Camera
function sg.InputLocks:Set(tag,channel) end

-- 같은 태그·채널의 횟수를 1 줄이고 0 이하가 되면 기록을 제거합니다. 해당 태그가 없으면 그대로 끝납니다. 두 번 Block한 상태에서 한 번 Unblock하면 차단 횟수 하나가 남습니다. 빈 문자열과 공백뿐인 태그는 무시합니다.
---@param tag string @이 차단을 관리하는 코드의 식별 문자열. 대소문자를 구분합니다.
---@param channel sg.InputChannel @sg.InputChannel.Gameplay 또는 sg.InputChannel.Camera
function sg.InputLocks:Unblock(tag,channel) end

-- Action에 등록한 해당 태그의 횟수를 1 줄입니다. 0이 되면 그 태그를 지우고, 남은 태그도 없으면 Action 차단 기록이 사라집니다. 존재하지 않는 Action·태그에는 새 기록을 만들지 않습니다.
---@param tag string @차단을 관리하는 코드의 태그. 대소문자를 구분합니다.
---@param actionName string @정확한 Action 이름. 대소문자를 구분합니다.
function sg.InputLocks:UnblockAction(tag,actionName) end



-- Auto Generated VGF Lua File (InputService)

---@class sg.InputService @현재 Game의 입력 설정을 사용하는 서비스입니다. this.serviceApi.inputService 로 참조를 얻습니다. 이름으로 Action 값을 읽거나, Action에 지정된 키와 마우스 버튼을 확인하고, 입력 이벤트와 잠금에 접근합니다.
---@field cursor sg.Cursor @InputService가 준비한 Cursor 참조를 얻습니다.
---@field GamepadEnabled boolean @현재 실행 프로세스에서 게임패드 장치가 인식되는지 읽습니다.
---@field gate sg.InputLocks @현재 Game 입력에 연결된 InputLocks를 얻습니다.
---@field isInputLock boolean @입력 서비스의 전역 잠금 boolean을 읽거나 변경합니다.
---@field KeyboardEnabled boolean @현재 실행 프로세스에서 키보드 장치가 인식되는지 읽습니다.
---@field MouseEnabled boolean @현재 실행 프로세스에서 마우스 장치가 인식되는지 읽습니다.
---@field OnActionPosition sg.Events.ButtonPositionActionEvent @위치를 동반한 Button Action의 누름·이동·놓음을 구독합니다.
---@field OnButtonAction sg.Events.ButtonPositionActionEvent @Button Action의 누름과 놓음을 구독합니다.
---@field OnClickedActionPosition sg.Events.ClickedPositionActionEvent @입력 경로가 클릭으로 인정한 Button Action을 구독합니다.
---@field TouchEnabled boolean @현재 실행 프로세스에서 터치스크린 장치가 인식되는지 읽습니다.
sg.InputService = class()

-- 이름이 일치하는 Vector2 Action을 찾아 각 Vector2 Binding의 값을 합산한 뒤 정규화한 값을 반환합니다. 여러 Binding이 같은 Action에 연결되어 있으면 특정 조이스틱 하나의 원본 값이 아니라 그 합의 방향을 얻습니다. 아날로그 스틱을 조금 움직인 크기를 그대로 보존하는 함수가 아닙니다.
---@param actionName string @Vector2 타입 Action의 정확한 이름
---@return sg.Vector2 @정규화한 Vector2 방향입니다. 입력이 없거나 서로 상쇄되면 0 벡터일 수 있습니다. 다음 경우도 0 벡터를 반환합니다.
function sg.InputService:GetActionVector2(actionName) end

-- Action에 설정된 키보드 키를 읽습니다. 직접 Button Binding에 연결한 키와 지원되는 Up Down Left Right 복합 Binding의 키를 수집합니다. 현재 눌린 키를 검사하는 함수가 아닙니다.
---@param actionName string @정확한 Action 이름
---@return string[] @키 문자열의 1 기반 배열입니다. Action이 없거나 수집할 유효 키보드 Binding이 없으면 빈 배열을 반환합니다. 장치 유형을 포함한 테이블 배열이 아니므로 keys[i].key 대신 keys[i] 를 읽습니다.
function sg.InputService:GetInputKeysInAction(actionName) end

-- Action의 직접 Button Binding에 지정된 마우스 버튼 문자열을 읽습니다. 마우스 클릭을 기다리거나 커서 위치를 반환하는 함수가 아닙니다. 마우스를 누르지 않은 상태에서도 설정된 버튼 목록을 읽을 수 있습니다.
---@param actionName string @정확한 Action 이름
---@return string[] @마우스 버튼 문자열의 1 기반 배열입니다. Action이 없거나 수집할 마우스 Button Binding이 없으면 빈 배열입니다. 반환값은 Mouse Button 1 같은 설정 문자열이며 버튼을 눌렀는지를 나타내는 boolean이 아닙니다.
function sg.InputService:GetInputMousesInAction(actionName) end

-- Action에 지정된 키보드 키와 마우스 버튼을 장치 유형과 함께 읽습니다. 조작 안내에 어떤 키를 표시할지 확인하는 용도입니다. 지금 눌린 입력을 반환하거나 새 Binding을 만드는 함수가 아닙니다.
---@param actionName string @조회할 Action의 정확한 이름
---@return sg.InputBindingData[] @1 기반 InputBindingData 배열입니다. 각 항목에는 deviceType 과 key 가 있습니다. 장치 유형은 Keyboard 또는 Mouse이고, key 에는 설정한 키·버튼 문자열이 들어갑니다. Action이 없으면 빈 배열을 반환합니다.
function sg.InputService:GetInputsInAction(actionName) end



-- Auto Generated VGF Lua File (InteractPrompt)

---@class sg.InteractPrompt @월드 대상 가까이에서 문구와 입력 안내를 제공하는 Client 객체입니다. InteractPrompt 만들기 에서 생성·Inspector·시스템 UI 준비 절차를 확인합니다. 월드 프롬프트와 화면에 생성되는 TargetTracker 안내 UI는 서로 다른 객체입니다.
---@field actionText string @안내 UI에 사용할 동작 문구를 읽습니다.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field globalExclusive boolean @프롬프트가 단독 표시 후보로 동작하도록 설정했는지 읽습니다.
---@field holdTime number @기본 안내 UI가 입력을 유지하도록 요구하는 시간을 초 단위로 읽습니다.
---@field inputActionName string @프롬프트가 사용하는 Project Input Action 이름을 읽습니다.
---@field inputBindingName string @안내 UI가 연결할 입력 Binding 이름을 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field OnInteracted sg.Events.EventVoid @프롬프트가 자격을 만족해 상호작용을 실행한 시점에 알림을 받습니다.
---@field OnUIHidden sg.Events.UIEntityEvent @표시 중인 안내 UI가 숨김 상태로 바뀐 시점에 알림을 받습니다.
---@field OnUIInstantiated sg.Events.UIEntityEvent @
---@field OnUIShown sg.Events.UIEntityEvent @생성된 안내 UI가 표시 상태로 바뀐 시점에 알림을 받습니다.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field promptText string @안내 UI에 사용할 대상 문구를 읽습니다.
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

-- 프롬프트의 표시 후보 상태와 입력 유지 상태를 해제합니다.
function sg.InteractPrompt:DisablePrompt() end

-- 프롬프트를 표시 후보로 활성화하고 현재 조건을 다시 평가합니다.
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

-- 현재 자격을 만족하는 프롬프트의 상호작용을 즉시 요청합니다.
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

---@class sg.InteractPromptService @현재 표시 조건을 만족한 상호작용 안내 중 동시에 포커스를 받을 안내 소스(패널)의 최대 개수 입니다. 한 패널 안의 버튼 수나 Scene의 InteractPrompt 객체 개수를 바꾸는 속성은 아닙니다.
---@field globalMaxCount integer @동시에 포커스를 받을 상호작용 안내 소스의 최대 개수를 읽고 바꿉니다.
sg.InteractPromptService = class()



-- Auto Generated VGF Lua File (Inventory)

---@class sg.Inventory @Player의 아이템 보유 묶음을 관리합니다. 현재 Player의 player.inventory 에서 얻으며, 수동으로 새 Inventory를 생성하는 공개 생성자는 없습니다. Player를 찾는 것과 Character 또는 Inventory의 준비 여부는 별개이므로 각각 참조를 확인합니다.
---@field name string @
---@field OnAllItemsRemoved sg.Events.SubscriptionEvent @이 Inventory의 전체 아이템 제거 처리 알림을 받습니다.
---@field OnItemChanged sg.Events.ItemChangedEvent @이 Inventory의 Item 수량 변화량을 받습니다.
---@field OnItemPickedUp sg.Events.ItemPickupEvent @이 Inventory에 실제로 편입된 아이템 ID와 수량을 받습니다.
---@field OnItemRemoved sg.Events.ItemEvent @이 Inventory의 명시적 Item 제거 알림을 받습니다.
---@field OnItemUseFinished sg.Events.ItemEvent @사용한 Character의 Player에 속한 Inventory에서 사용 종료 Item을 받습니다.
sg.Inventory = class()

-- 입력 Item의 pickupAmount를 Inventory에 편입합니다. nil 입력은 처리를 마치고, ID가 비어 있으면 경고 후 중단합니다. 원본 리소스처럼 Scene 경로가 비어 있으면 먼저 Item을 생성하고, 생성에 실패하면 경고 후 중단합니다. 저장하지 않은 Scene 인스턴스도 이 분류에 영향을 받으므로 Scene 참조를 이용하는 실습에서는 먼저 저장합니다.
---@param item sg.Item @픽업 수량·최대 수량·넘침 설정을 가진 지급 입력. Scene 인스턴스 또는 원본 리소스입니다.
function sg.Inventory:AddItem(item) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Inventory:CastByType(type) end

-- 서버에서 이 Inventory의 Player가 보유한 Item을 모두 제거합니다.
function sg.Inventory:RemoveAllItems() end

-- 서버에서 이 Inventory의 Player가 소유한 지정 Item을 제거합니다.
---@param item sg.Item @이 Inventory의 Player가 보유하거나 장착한 실제 Item 인스턴스입니다. nil은 경고 후 반환하며 Item ID 문자열이나 원본 prefab으로 대체하지 않습니다.
function sg.Inventory:RemoveItem(item) end



-- Auto Generated VGF Lua File (Item)

---@class sg.Item @아이템의 종류를 설명하는 프로필과 실제 보유 묶음의 상태를 다룹니다. itemId는 종류의 문자열 ID이고 instanceId는 현재 인스턴스에 지정된 정수 ID입니다. Hierarchy의 이름은 이 두 ID와 별개입니다.
---@field activeSelf boolean @
---@field amount integer @현재 아이템 묶음의 수량을 읽거나 서버에서 직접 바꿉니다.
---@field angularVelocity sg.Vector3 @
---@field childCount integer @
---@field consumeAtUse boolean @사용 시 아이템 수량을 차감하도록 설정됐는지 읽습니다.
---@field coolTime number @아이템에 설정된 사용 쿨타임 길이를 읽습니다.
---@field createNewItemOnOverflow boolean @수량이 넘칠 때 새 묶음을 만드는 설정을 읽습니다.
---@field dropOnSpawn boolean @월드 상태 Item의 낙하 처리를 사용할지 읽거나 서버에서 바꿉니다.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field hasPhysics boolean @
---@field instanceId integer @현재 아이템 묶음에 지정된 인스턴스 ID를 읽습니다.
---@field isActiveInWorld boolean @아이템의 월드 표현 허용 플래그를 읽습니다.
---@field isOnCooldown boolean @이 아이템 종류의 남은 쿨타임이 양수인지 읽습니다.
---@field itemDescription string @아이템 프로필의 설명 문자열을 읽습니다.
---@field itemIcon sg.Sprite @아이템 프로필에 연결된 아이콘 Sprite를 읽습니다.
---@field itemId string @아이템 종류를 식별하는 ID 문자열을 읽습니다.
---@field itemName string @아이템 프로필의 표시 이름을 읽습니다.
---@field itemType sg.ItemType @아이템 프로필의 Equip 또는 General 분류를 읽습니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field mainPiece sg.Piece @
---@field mass number @
---@field maxCount integer @한 아이템 묶음의 최대 수량 설정을 읽습니다.
---@field name string @
---@field OnDestroyed sg.Events.ItemEvent @아이템 파괴 처리에서 해당 Item을 받습니다.
---@field OnEquipped sg.Events.ItemEvent @아이템 장착이 반영될 때 해당 Item을 받습니다.
---@field OnMainPieceChanged sg.Events.PieceChangedEvent @
---@field OnPieceAdded sg.Events.PieceEvent @
---@field OnPieceRemoved sg.Events.PieceEvent @
---@field OnUnequipped sg.Events.ItemEvent @아이템 장착 해제 절차에서 해당 Item을 받습니다.
---@field OnUseBegin sg.Events.ItemEvent @아이템 사용 시작 처리에서 해당 Item을 받습니다.
---@field parent sg.GameEntity @
---@field pickupAmount integer @월드 픽업에 사용할 설정 수량을 읽습니다.
---@field pieces sg.Piece[] @
---@field position sg.Vector3 @
---@field remainingCoolTime number @소유자의 Inventory에서 이 아이템 종류에 남은 쿨타임을 읽습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
---@field useable boolean @아이템 프로필의 사용 가능 설정을 읽습니다.
---@field useGravity boolean @
---@field velocity sg.Vector3 @
---@field worldPlacement boolean @아이템의 월드 배치 설정을 읽습니다.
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

-- 현재 부모부터 위로 탐색합니다. Character를 먼저 만나면 그 Character를 반환하고, Player를 먼저 만나면 그 Player의 현재 character를 반환합니다. 둘 중 어느 경로에서도 참조를 얻지 못하면 nil입니다. Character가 없는 Player를 만난 뒤 더 위의 부모에서 다른 Character를 계속 찾는 방식은 아닙니다.
---@return sg.Character @Character 또는 nil. 소유자를 찾지 못한 경우를 확인한 뒤 참조를 사용합니다.
function sg.Item:GetOwnerCharacter() end

-- 현재 부모부터 위로 탐색합니다. Player를 먼저 만나면 그 Player를 반환하고, Character를 먼저 만나면 그 Character의 player를 반환합니다. Character의 player가 없으면 nil이며, 그 Character보다 위의 다른 Player를 계속 탐색하지 않습니다.
---@return sg.Player @Player 또는 nil. 소유자를 찾지 못한 경우를 확인한 뒤 참조를 사용합니다.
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

-- enabled가 현재 값과 다르면 isActiveInWorld를 바꾸고 현재 Item 상태에 맞게 Ground·Equip 표현을 다시 적용합니다. 같은 값이면 추가 갱신을 하지 않습니다. 반환값은 없습니다.
---@param enabled boolean @월드 표현 플래그. true는 허용, false는 비허용입니다.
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

---@class sg.LeaderboardService @현재 Room에서 사용하는 랭킹 서비스입니다. this.serviceApi.leaderboardService 로 참조를 얻습니다. Server는 실제 플레이어의 점수를 제출하고, Client는 적용된 랭킹 설정과 순위 목록을 조회합니다. 여러 실행 역할을 한 스크립트에서 구분하려면 API 실행 역할 을 먼저 읽습니다.
sg.LeaderboardService = class()

-- 랭킹 설정이 준비된 Client에서 한 번에 한 요청을 보냅니다. 같은 서비스의 이전 조회가 아직 처리 중이면 새 요청은 ANOTHER_REQUEST_IN_PROGRESS 오류로 끝납니다. 여러 화면이 같은 서비스를 이용하더라도 동시 요청을 각각 독립 처리한다고 가정하지 않습니다.
---@param seasonIndex integer @현재 시즌 0, 이전 시즌 -1부터 -3까지. 범위 밖은 -3 ~ 0으로 제한됩니다.
---@param dataIndex integer @조회 시작 인덱스. 첫 조회는 서비스의 기본 시작 값인 1을 사용합니다.
---@param dataSize integer @요청할 데이터 크기. 예제는 10을 사용합니다.
---@param callback function @function(code, message, data)
function sg.LeaderboardService:GetData(seasonIndex,dataIndex,dataSize,callback) end

-- 랭킹 화면의 제목, 점수 열 이름, 시즌 선택 목록을 구성할 때 사용합니다. 플레이어의 순위 행은 GetData 로 따로 조회합니다.
---@param callback function @function(code, message, info)
function sg.LeaderboardService:GetInfo(callback) end

-- 현재 연결된 플레이어의 점수를 랭킹에 제출합니다. playerId 는 PlayerService 로 얻은 Player의 id 입니다. 플레이어 목록의 배열 순서나 플랫폼 사용자 ID를 대신 넣지 않습니다. 연결이 끊겼거나 해당 ID의 연결 플레이어가 없으면 요청이 전송되지 않을 수 있습니다.
---@param playerId integer @현재 연결된 Player의 id
---@param rankStats table @1부터 빈칸 없이 이어지는 숫자 점수 배열
---@param callback function @function(playerId, success, message)
function sg.LeaderboardService:SetData(playerId,rankStats,callback) end



-- Auto Generated VGF Lua File (Light)

---@class sg.Light @광원의 색과 세기를 제어하는 컴포넌트입니다.
---@field color sg.Color @광원의 RGBA 색을 읽거나 지정합니다.
---@field gameEntity sg.GameEntity @
---@field intensity number @광원 색에 곱하는 밝기 계수를 읽거나 지정합니다.
---@field name string @
---@field transform sg.Transform @
sg.Light = class()



-- Auto Generated VGF Lua File (LineRenderer)

---@class sg.LineRenderer @LineRenderer는 지정한 점을 연결합니다. 경로 안내·연결선처럼 점 위치를 직접 제어할 때 사용합니다. 객체 이동으로 점을 누적하는 TrailRenderer와 구분합니다.
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field endColor sg.Color @선의 끝 부분 색을 읽거나 지정합니다.
---@field endWidth number @선의 끝 폭을 읽거나 지정합니다.
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @
---@field materials sg.Material[] @
---@field name string @
---@field positionCount integer @선을 구성하는 점의 개수를 읽거나 지정합니다.
---@field receiveShadows boolean @
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @
---@field sharedMaterial sg.Material @
---@field sharedMaterials sg.Material[] @
---@field startColor sg.Color @선의 시작 부분 색을 읽거나 지정합니다.
---@field startWidth number @선의 시작 폭을 읽거나 지정합니다.
---@field transform sg.Transform @
---@field widthMultiplier number @폭 곡선에 곱하는 전체 배율을 읽거나 지정합니다.
sg.LineRenderer = class()

-- 선에서 지정한 번호의 점 하나를 조회합니다.
---@param index integer @0부터 positionCount-1까지의 점 번호.
---@return sg.Vector3 @Vector3 하나를 반환합니다.
function sg.LineRenderer:GetPosition(index) end

-- 준비한 좌표 저장 공간에 점들을 복사하고 복사된 개수를 반환합니다.
---@param positions sg.Vector3[] @좌표를 받을 배열입니다. 일반 Lua table은 결과를 돌려받지 못하므로 좌표 조회에는 사용하지 않습니다.
---@return integer @채운 점 개수를 integer로 반환합니다. 좌표 table을 반환하지 않습니다.
function sg.LineRenderer:GetPositions(positions) end

-- 선의 기존 점 한 개를 바꿉니다.
---@param index integer @0부터 시작하는 기존 점 번호.
---@param position sg.Vector3 @지정한 점에 저장할 위치.
function sg.LineRenderer:SetPosition(index,position) end

-- 준비한 점 개수에 맞춰 여러 점을 한 번에 설정합니다.
---@param positions sg.Vector3[] @Vector3를 키 1부터 연속으로 담은 Lua table입니다. positionCount를 먼저 설정합니다.
function sg.LineRenderer:SetPositions(positions) end

-- 허용 오차 안에서 중간 점을 제거하여 선을 단순화합니다.
---@param tolerance number @단순화의 오차 허용치. 큰 값은 더 많은 형태 변화를 허용합니다.
function sg.LineRenderer:Simplify(tolerance) end



-- Auto Generated VGF Lua File (LocalizationService)

---@class sg.LocalizationService @현재 Room에서 게임의 번역 문구를 조회하는 Service입니다. this.serviceApi.localizationService 로 참조를 얻고 GetText에 문구 Key를 전달합니다. Service를 직접 생성하거나 플레이 중 번역 표를 추가하는 API는 아닙니다.
sg.LocalizationService = class()

-- 적용된 Localization 실행 데이터에서 Key와 현재 언어가 일치하는 게임 문구를 찾습니다. 시스템 문구 테이블의 조회 API와 구분합니다. Key의 철자와 대소문자를 정확히 맞춥니다.
---@param key string @Localization 표에 저장한 게임 문구 Key
---@return string @현재 언어의 문자열 또는 Error Key : key 입니다. Key별 번역 누락을 English 문구로 자동 대체하지 않습니다. Service의 실행 데이터가 적용되지 않은 초기화 오류는 이 일반 누락 반환 계약의 전제가 충족되지 않은 경우입니다.
function sg.LocalizationService:GetText(key) end



-- Auto Generated VGF Lua File (LogService)

---@class sg.LogService @게임의 진행·주의·오류·조사 메시지를 정해진 등급으로 기록합니다. eventName 문자열을 함께 넣으면 같은 종류의 기록을 식별할 수 있습니다. 단순 ScriptObject 실행 위치를 확인하는 ScriptObject.Log 와 이 서비스 경로를 구분합니다.
sg.LogService = class()

-- 기능을 조사할 때 필요한 상세 단계를 구분해 기록합니다. 이름이 Debug라고 해서 Editor의 별도 Debug 출력 등급으로 표시되지는 않습니다.
---@param message string @기록할 메시지
---@param eventName string @선택적 식별 문자열. 생략하면 이벤트명 없이 기록
function sg.LogService:Debug(message,eventName) end

-- 기능을 조사할 때 필요한 상세 단계를 구분해 기록합니다. 이름이 Debug라고 해서 Editor의 별도 Debug 출력 등급으로 표시되지는 않습니다.
---@param message string @기록할 메시지
function sg.LogService:Debug(message) end

-- 더 진행할 수 없는 조건을 오류 등급으로 기록할 때 선택합니다. 게임 로직을 중단하거나 재시도할지는 호출한 코드에서 별도로 결정합니다.
---@param message string @기록할 메시지
---@param eventName string @선택적 식별 문자열. 생략하면 이벤트명 없이 기록
function sg.LogService:Error(message,eventName) end

-- 더 진행할 수 없는 조건을 오류 등급으로 기록할 때 선택합니다. 게임 로직을 중단하거나 재시도할지는 호출한 코드에서 별도로 결정합니다.
---@param message string @기록할 메시지
function sg.LogService:Error(message) end

-- 진입·완료처럼 예상한 진행을 기록할 때 선택합니다.
---@param message string @기록할 메시지
---@param eventName string @선택적 식별 문자열. 생략하면 이벤트명 없이 기록
function sg.LogService:Info(message,eventName) end

-- 진입·완료처럼 예상한 진행을 기록할 때 선택합니다.
---@param message string @기록할 메시지
function sg.LogService:Info(message) end

-- 설정 누락이나 대체 동작처럼 살펴볼 상황을 구분할 때 선택합니다.
---@param message string @기록할 메시지
---@param eventName string @선택적 식별 문자열. 생략하면 이벤트명 없이 기록
function sg.LogService:Warn(message,eventName) end

-- 설정 누락이나 대체 동작처럼 살펴볼 상황을 구분할 때 선택합니다.
---@param message string @기록할 메시지
function sg.LogService:Warn(message) end



-- Auto Generated VGF Lua File (LuaAsyncHandle)

---@class sg.LuaAsyncHandle @ScriptObject.AsyncCall 이 반환하는 작업 제어 참조입니다. Pause , Resume , Stop 으로 해당 코루틴을 제어합니다. 직접 생성하는 함수나 State·IsDone·Thread·Dispose 속성/메서드는 제공하지 않습니다. 문서에 없는 상태 이름을 속성처럼 사용하지 않습니다.
sg.LuaAsyncHandle = class()

-- AsyncCall이 반환한 유효한 작업 핸들에 호출합니다. 실행 중인 상태에서만 일시정지 상태로 바꾸며, 이미 일시정지·중지·정상 완료한 작업에는 상태 변경이 없습니다. 현재 양수 대기 중이었다면 대기를 깨워 이미 지난 게임 시간만 빼고 남은 시간을 보관합니다. 정지한 동안의 시간은 남은 대기에서 차감하지 않습니다.
function sg.LuaAsyncHandle:Pause() end

-- Pause 로 일시정지한 작업을 실행 상태로 돌립니다. 새 작업을 만들거나 함수 첫 줄부터 다시 호출하지 않습니다. 남아 있던 양수 대기를 이어서 처리한 뒤 다음 Lua 코드가 실행됩니다.
function sg.LuaAsyncHandle:Resume() end

-- AsyncCall 작업의 이후 실행을 중지합니다. 대기와 일시정지 상태도 해제되어 종료 정리로 진행하며, 이후 Resume으로 이어갈 수 없습니다. 이미 기록한 로그나 변경한 게임 상태를 되돌리지 않습니다. 복구가 필요한 상태는 작업 외부의 소유 코드에서 별도로 복원합니다.
function sg.LuaAsyncHandle:Stop() end



-- Auto Generated VGF Lua File (Material)

---@class sg.Material @Material은 Shader가 사용할 색·숫자·텍스처와 keyword 상태를 담습니다. PhysicMaterial 의 마찰·탄성 설정과 다릅니다. Shader에 실제 선언된 속성 이름과 형식이 의미를 결정하므로 다른 재질 예제의 이름을 무조건 복사하지 않습니다.
---@field color sg.Color @Material의 대표 색을 읽거나 지정합니다.
---@field doubleSidedGI boolean @이 재질의 양면 Global Illumination 설정을 조회합니다.
---@field enableInstancing boolean @이 재질에 GPU instancing이 활성화됐는지 조회합니다.
---@field mainTexture sg.Texture @Material의 대표 텍스처를 얻거나 지정합니다.
---@field mainTextureOffset sg.Vector2 @대표 텍스처의 UV 오프셋을 읽거나 지정합니다.
---@field mainTextureScale sg.Vector2 @대표 텍스처의 UV 배율을 읽거나 지정합니다.
---@field passCount integer @현재 Material의 Shader pass 개수를 조회합니다.
---@field renderQueue integer @이 Material이 사용하는 렌더 큐 값을 조회합니다.
sg.Material = class()

-- 이 재질의 명명된 로컬 Shader keyword를 끕니다.
---@param keyword string @실제 keyword 이름; 예제는 _ ALPHATEST_ON
function sg.Material:DisableKeyword(keyword) end

-- 이 재질의 명명된 로컬 Shader keyword를 켭니다.
---@param keyword string @실제 keyword 이름; 예제는 _ ALPHATEST_ON
function sg.Material:EnableKeyword(keyword) end

-- 이름으로 지정한 Shader 색 속성을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseColor
---@return sg.Color @Color 형식의 속성 값입니다.
function sg.Material:GetColor(name) end

-- 이름으로 지정한 Shader 색 속성을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return sg.Color @Color 형식의 속성 값입니다.
function sg.Material:GetColor(nameID) end

-- Shader의 실수 속성을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ Smoothness
---@return number @number 형식의 속성 값입니다.
function sg.Material:GetFloat(name) end

-- Shader의 실수 속성을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return number @number 형식의 속성 값입니다.
function sg.Material:GetFloat(nameID) end

-- 실수 기반 Shader 값을 정수로 다루는 이전 방식을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ Cull
---@return integer @integer 형식의 속성 값입니다.
function sg.Material:GetInt(name) end

-- 실수 기반 Shader 값을 정수로 다루는 이전 방식을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return integer @integer 형식의 속성 값입니다.
function sg.Material:GetInt(nameID) end

-- Integer 형식 Shader 속성을 조회합니다.
---@param name string @실제 Integer 선언의 속성 이름
---@return integer @integer 값입니다.
function sg.Material:GetInteger(name) end

-- Integer 형식 Shader 속성을 조회합니다.
---@param nameID integer @그 속성의 현재 실행 ID
---@return integer @integer 값입니다.
function sg.Material:GetInteger(nameID) end

-- 이름으로 지정한 Shader 슬롯의 텍스처를 얻습니다.
---@param name string @Shader 텍스처 속성 이름
---@return sg.Texture @Texture 또는 nil입니다. 확인 후 필요한 읽기 API를 사용합니다.
function sg.Material:GetTexture(name) end

-- 이름으로 지정한 Shader 슬롯의 텍스처를 얻습니다.
---@param nameID integer @해당 텍스처 속성 ID
---@return sg.Texture @Texture 또는 nil입니다. 확인 후 필요한 읽기 API를 사용합니다.
function sg.Material:GetTexture(nameID) end

-- 지정 텍스처 슬롯의 UV 오프셋을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseMap
---@return sg.Vector2 @Vector2 형식의 속성 값입니다.
function sg.Material:GetTextureOffset(name) end

-- 지정 텍스처 슬롯의 UV 오프셋을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return sg.Vector2 @Vector2 형식의 속성 값입니다.
function sg.Material:GetTextureOffset(nameID) end

-- 지정 텍스처 슬롯의 UV 배율을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseMap
---@return sg.Vector2 @Vector2 형식의 속성 값입니다.
function sg.Material:GetTextureScale(name) end

-- 지정 텍스처 슬롯의 UV 배율을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return sg.Vector2 @Vector2 형식의 속성 값입니다.
function sg.Material:GetTextureScale(nameID) end

-- 이름으로 지정한 네 성분 Shader 벡터을 조회합니다.
---@param name string @Shader 속성 이름; 예제는 _ Dyeing_Texture_Tiling
---@return sg.Vector4 @Vector4 형식의 속성 값입니다.
function sg.Material:GetVector(name) end

-- 이름으로 지정한 네 성분 Shader 벡터을 조회합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@return sg.Vector4 @Vector4 형식의 속성 값입니다.
function sg.Material:GetVector(nameID) end

-- 이 재질의 명명된 로컬 Shader keyword 활성 상태를 조회합니다.
---@param keyword string @실제 keyword 이름; 예제는 _ ALPHATEST_ON
---@return boolean @boolean 활성 상태입니다. 선언되지 않은 keyword는 false일 수 있으므로 false를 항상 지원된 기능의 꺼짐으로 해석하지 않습니다.
function sg.Material:IsKeywordEnabled(keyword) end

-- 이름으로 지정한 Shader 색 속성을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseColor
---@param value sg.Color @지정할 값
function sg.Material:SetColor(name,value) end

-- 이름으로 지정한 Shader 색 속성을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value sg.Color @지정할 값
function sg.Material:SetColor(nameID,value) end

-- Shader의 실수 속성을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ Smoothness
---@param value number @지정할 값
function sg.Material:SetFloat(name,value) end

-- Shader의 실수 속성을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value number @지정할 값
function sg.Material:SetFloat(nameID,value) end

-- 실수 기반 Shader 값을 정수로 다루는 이전 방식을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ Cull
---@param value integer @지정할 값
function sg.Material:SetInt(name,value) end

-- 실수 기반 Shader 값을 정수로 다루는 이전 방식을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value integer @지정할 값
function sg.Material:SetInt(nameID,value) end

-- Integer 형식 Shader 속성을 지정합니다.
---@param name string @실제 Integer 선언의 속성 이름
---@param value integer @지정할 정수
function sg.Material:SetInteger(name,value) end

-- Integer 형식 Shader 속성을 지정합니다.
---@param nameID integer @그 속성의 현재 실행 ID
---@param value integer @지정할 정수
function sg.Material:SetInteger(nameID,value) end

-- 이름으로 지정한 Shader 슬롯에 텍스처를 지정합니다.
---@param name string @실제 Shader 텍스처 속성 이름
---@param value sg.Texture @nil이 아닌 준비된 텍스처
function sg.Material:SetTexture(name,value) end

-- 이름으로 지정한 Shader 슬롯에 텍스처를 지정합니다.
---@param nameID integer @해당 속성 ID
---@param value sg.Texture @nil이 아닌 준비된 텍스처
function sg.Material:SetTexture(nameID,value) end

-- 지정 텍스처 슬롯의 UV 오프셋을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseMap
---@param value sg.Vector2 @지정할 값
function sg.Material:SetTextureOffset(name,value) end

-- 지정 텍스처 슬롯의 UV 오프셋을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value sg.Vector2 @지정할 값
function sg.Material:SetTextureOffset(nameID,value) end

-- 지정 텍스처 슬롯의 UV 배율을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ BaseMap
---@param value sg.Vector2 @지정할 값
function sg.Material:SetTextureScale(name,value) end

-- 지정 텍스처 슬롯의 UV 배율을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value sg.Vector2 @지정할 값
function sg.Material:SetTextureScale(nameID,value) end

-- 이름으로 지정한 네 성분 Shader 벡터을 지정합니다.
---@param name string @Shader 속성 이름; 예제는 _ Dyeing_Texture_Tiling
---@param value sg.Vector4 @지정할 값
function sg.Material:SetVector(name,value) end

-- 이름으로 지정한 네 성분 Shader 벡터을 지정합니다.
---@param nameID integer @같은 실행 환경에서 확인한 Shader 속성 ID; 이름 대신 사용
---@param value sg.Vector4 @지정할 값
function sg.Material:SetVector(nameID,value) end



-- Auto Generated VGF Lua File (MeshCollider)

---@class sg.MeshCollider @MeshCollider는 Mesh 형상으로 충돌 범위를 표현하는 컴포넌트입니다. 상자·구·캡슐로 충분히 표현되지 않는 형태에서 사용합니다. 렌더링 MeshRenderer와는 역할이 다르며 보이는 모델이 있다고 자동으로 유효한 충돌 Mesh가 준비됐다고 판단하지 않습니다.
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

---@class sg.MeshPiece @MeshPiece는 MeshFilter와 MeshRenderer를 이용하는 시각 조각입니다. 컴포넌트 존재와 실제 Mesh·Material 연결은 서로 다릅니다. Inspector에 Scene의 실제 MeshPiece를 연결하고 CastByType으로 확인해 사용합니다. 공개 생성자로 Scene 객체를 새로 만들지 않습니다.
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
---@field hasMesh boolean @hasMesh로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
---@field hasMeshFilter boolean @hasMeshFilter로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
---@field hasMeshRenderer boolean @hasMeshRenderer로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
---@field isMainPiece boolean @
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field materialCount integer @materialCount로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field rendererBounds sg.Bounds @rendererBounds로 MeshPiece의 렌더링 경계 영역을 읽습니다.
---@field rendererEnabled boolean @rendererEnabled로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
---@field rendererLocalBounds sg.Bounds @rendererLocalBounds로 MeshPiece의 렌더링 경계 영역을 읽습니다.
---@field rendererVisible boolean @rendererVisible로 MeshPiece의 렌더링 구성과 상태를 확인합니다.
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

-- 지정 슬롯 Material의 Shader에 정확한 이름의 속성이 있는지 확인합니다. 이 결과는 Color·Vector·Int 등 특정 타입까지 판정하지 않습니다. 타입이 필요한 코드는 대응하는 TryGetMaterial 함수를 사용합니다.
---@param materialIndex integer @0 기반 Material 슬롯입니다.
---@param propertyName string @확인할 정확한 Shader 속성 이름입니다.
---@return boolean @boolean입니다. 유효한 Material과 Shader에서 속성을 찾으면 true입니다. 슬롯이 범위를 벗어나거나 이름이 비었거나 Material·Shader·속성이 없으면 false입니다.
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

-- Color로 선언된 셰이더 속성을 다룹니다. Vector 속성을 이름만 보고 색으로 취급하지 않습니다.
---@param materialIndex integer @0부터 시작하는 Material 슬롯입니다.
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseColor 입니다.
---@param value sg.Color @설정할 값입니다.
---@return boolean @boolean입니다. 타입과 대상 조건을 통과해 값을 설정하면 true, 지원 조건이 맞지 않으면 false입니다. Client 전용 호출이 Server에서 거부되는 경우를 false 반환과 동일하게 취급하지 않습니다.
function sg.MeshPiece:SetMaterialColor(materialIndex,propertyName,value) end

-- Float 또는 Range로 선언된 속성을 다룹니다. Range는 이 API가 명시적으로 허용하는 예외입니다. Int 속성을 Float로 자동 변환하지 않습니다.
---@param materialIndex integer @0부터 시작하는 Material 슬롯입니다.
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _Metallic 입니다.
---@param value number @설정할 값입니다.
---@return boolean @boolean입니다. 타입과 대상 조건을 통과해 값을 설정하면 true, 지원 조건이 맞지 않으면 false입니다. Client 전용 호출이 Server에서 거부되는 경우를 false 반환과 동일하게 취급하지 않습니다.
function sg.MeshPiece:SetMaterialFloat(materialIndex,propertyName,value) end

-- Shader 속성의 실제 타입이 Int일 때 사용합니다. Float·Range나 숫자로 표시하는 enum 라벨은 자동으로 Int가 되지 않습니다. 이 API는 Float/Range와 Int 사이를 자동 변환하지 않습니다.
---@param materialIndex integer @0 기반 Material 슬롯입니다.
---@param propertyName string @실제 Int로 선언된 Shader 속성 이름입니다.
---@param value integer @설정할 정수 값입니다.
---@return boolean @조건에 맞는 속성에 대입하면 true, 지원 조건이 맞지 않으면 false입니다. Server에서는 Client 전용 호출 자체가 거부될 수 있으므로 false 검사로 대신하지 않습니다.
function sg.MeshPiece:SetMaterialInt(materialIndex,propertyName,value) end

-- Texture로 선언된 속성의 UV 오프셋을 다룹니다. Texture 리소스를 교체하거나 Piece의 위치를 이동하지 않습니다. 슬롯에 Texture가 실제로 연결되지 않아도 Texture 속성의 offset 값은 별도로 존재합니다.
---@param materialIndex integer @0부터 시작하는 Material 슬롯입니다.
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseMap 입니다.
---@param value sg.Vector2 @설정할 값입니다.
---@return boolean @boolean입니다. 타입과 대상 조건을 통과해 값을 설정하면 true, 지원 조건이 맞지 않으면 false입니다. Client 전용 호출이 Server에서 거부되는 경우를 false 반환과 동일하게 취급하지 않습니다.
function sg.MeshPiece:SetMaterialTextureOffset(materialIndex,propertyName,value) end

-- Texture로 선언된 속성의 UV 배율을 다룹니다. Mesh의 Transform 배율이나 Texture 픽셀 크기를 바꾸지 않습니다. 화면에 반복 또는 확대 효과가 나타나는지는 셰이더·Texture와 샘플링 설정에 따릅니다.
---@param materialIndex integer @0부터 시작하는 Material 슬롯입니다.
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseMap 입니다.
---@param value sg.Vector2 @설정할 값입니다.
---@return boolean @boolean입니다. 타입과 대상 조건을 통과해 값을 설정하면 true, 지원 조건이 맞지 않으면 false입니다. Client 전용 호출이 Server에서 거부되는 경우를 false 반환과 동일하게 취급하지 않습니다.
function sg.MeshPiece:SetMaterialTextureScale(materialIndex,propertyName,value) end

-- Vector로 선언된 4성분 속성을 다룹니다. Vector3나 Color로 선언된 속성을 대신 사용하는 API가 아닙니다. 값 변경이 화면 효과로 보이는지는 셰이더의 사용 조건과 Texture 설정에 따릅니다.
---@param materialIndex integer @0부터 시작하는 Material 슬롯입니다.
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _Dyeing_Texture_Tiling 입니다.
---@param value sg.Vector4 @설정할 값입니다.
---@return boolean @boolean입니다. 타입과 대상 조건을 통과해 값을 설정하면 true, 지원 조건이 맞지 않으면 false입니다. Client 전용 호출이 Server에서 거부되는 경우를 false 반환과 동일하게 취급하지 않습니다.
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

-- Color로 선언된 셰이더 속성을 다룹니다. Vector 속성을 이름만 보고 색으로 취급하지 않습니다.
---@param materialIndex integer @
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseColor 입니다.
---@return boolean, sg.Color @boolean과 Color입니다. 성공 bool을 먼저 검사한 뒤 값을 사용합니다. 실패하면 RGBA 모두 0인 Color을 반환하므로 이 기본값 자체를 실패 신호로 사용하지 않습니다.
function sg.MeshPiece:TryGetMaterialColor(materialIndex,propertyName) end

-- Float 또는 Range로 선언된 속성을 다룹니다. Range는 이 API가 명시적으로 허용하는 예외입니다. Int 속성을 Float로 자동 변환하지 않습니다.
---@param materialIndex integer @
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _Metallic 입니다.
---@return boolean, number @boolean과 number입니다. 성공 bool을 먼저 검사한 뒤 값을 사용합니다. 실패하면 0을 반환하므로 이 기본값 자체를 실패 신호로 사용하지 않습니다.
function sg.MeshPiece:TryGetMaterialFloat(materialIndex,propertyName) end

-- Shader 속성의 실제 타입이 Int일 때 사용합니다. Float·Range나 숫자로 표시하는 enum 라벨은 자동으로 Int가 되지 않습니다. 이 API는 Float/Range와 Int 사이를 자동 변환하지 않습니다.
---@param materialIndex integer @
---@param propertyName string @실제 Int로 선언된 Shader 속성 이름입니다.
---@return boolean, integer @첫 반환은 성공 여부입니다. 실패하면 두 번째 반환은 기본값 0입니다. 유효한 정수 값도 0일 수 있으므로 0만으로 실패를 판단하지 않습니다.
function sg.MeshPiece:TryGetMaterialInt(materialIndex,propertyName) end

-- Texture로 선언된 속성의 UV 오프셋을 다룹니다. Texture 리소스를 교체하거나 Piece의 위치를 이동하지 않습니다. 슬롯에 Texture가 실제로 연결되지 않아도 Texture 속성의 offset 값은 별도로 존재합니다.
---@param materialIndex integer @
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseMap 입니다.
---@return boolean, sg.Vector2 @boolean과 Vector2입니다. 성공 bool을 먼저 검사한 뒤 값을 사용합니다. 실패하면 (0,0)을 반환하므로 이 기본값 자체를 실패 신호로 사용하지 않습니다.
function sg.MeshPiece:TryGetMaterialTextureOffset(materialIndex,propertyName) end

-- Texture로 선언된 속성의 UV 배율을 다룹니다. Mesh의 Transform 배율이나 Texture 픽셀 크기를 바꾸지 않습니다. 화면에 반복 또는 확대 효과가 나타나는지는 셰이더·Texture와 샘플링 설정에 따릅니다.
---@param materialIndex integer @
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _BaseMap 입니다.
---@return boolean, sg.Vector2 @boolean과 Vector2입니다. 성공 bool을 먼저 검사한 뒤 값을 사용합니다. 실패하면 (0,0)을 반환하므로 이 기본값 자체를 실패 신호로 사용하지 않습니다.
function sg.MeshPiece:TryGetMaterialTextureScale(materialIndex,propertyName) end

-- Vector로 선언된 4성분 속성을 다룹니다. Vector3나 Color로 선언된 속성을 대신 사용하는 API가 아닙니다. 값 변경이 화면 효과로 보이는지는 셰이더의 사용 조건과 Texture 설정에 따릅니다.
---@param materialIndex integer @
---@param propertyName string @실제 Shader 속성 이름입니다. 예제는 _Dyeing_Texture_Tiling 입니다.
---@return boolean, sg.Vector4 @boolean과 Vector4입니다. 성공 bool을 먼저 검사한 뒤 값을 사용합니다. 실패하면 (0,0,0,0)을 반환하므로 이 기본값 자체를 실패 신호로 사용하지 않습니다.
function sg.MeshPiece:TryGetMaterialVector(materialIndex,propertyName) end



-- Auto Generated VGF Lua File (MeshRenderer)

---@class sg.MeshRenderer @MeshRenderer는 Mesh를 표시하는 컴포넌트입니다. 표시 여부·그림자·재질은 Renderer의 공통 API로 다룹니다. 변형된 뼈 기반 Mesh를 그리는 SkinnedMeshRenderer와 타입을 구분합니다.
---@field bounds sg.Bounds @
---@field enabled boolean @이 Renderer를 렌더링에 사용할지 읽거나 설정합니다.
---@field forceRenderingOff boolean @
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @
---@field localBounds sg.Bounds @
---@field material sg.Material @Renderer의 첫 개별 재질 인스턴스를 얻거나 지정합니다.
---@field materials sg.Material[] @
---@field name string @
---@field receiveShadows boolean @Renderer가 그림자를 받도록 설정돼 있는지 읽거나 지정합니다.
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @Renderer가 그림자를 만드는 방식을 정합니다.
---@field sharedMaterial sg.Material @Renderer의 첫 공유 재질을 얻거나 지정합니다.
---@field sharedMaterials sg.Material[] @
---@field transform sg.Transform @
sg.MeshRenderer = class()



-- Auto Generated VGF Lua File (MinMax)

---@class sg.MinMax @최솟값과 최댓값을 하나로 묶은 값 객체입니다. GetEffectivePitchRange 에서 현재 유효 pitch 범위를 얻고 Min과 Max를 읽습니다. 반환값은 두 개의 숫자가 아니라 객체 하나입니다.
---@field Max number @범위의 최댓값입니다.
---@field Min number @범위의 최솟값입니다.
sg.MinMax = class()

-- constructor ()
---@return sg.MinMax
---@overload fun():sg.MinMax
function sg.MinMax.New() end



-- Auto Generated VGF Lua File (MountPoint)

---@class sg.MountPoint @Figure의 특정 Anchor를 대표하는 부착 지점입니다. Character.GetMountPoint 또는 Figure.GetMountPoint 로 이미 등록되고 Anchor가 해석된 지점을 얻습니다. 임의의 뼈 이름이나 Transform 참조를 MountPoint로 취급하지 않습니다.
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
---@field mountPointId string @MountPoint에 설정된 식별자를 읽습니다.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field tags string[] @
---@field up sg.Vector3 @
sg.MountPoint = class()

-- 객체를 이 MountPoint의 Anchor에 기본 로컬 변환으로 부착합니다.
---@param gameEntity sg.GameEntity @부착할 실제 인스턴스입니다.
---@return boolean @반환 타입: boolean.
function sg.MountPoint:Attach(gameEntity) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.MountPoint:CastByType(type) end

-- 
function sg.MountPoint:Destroy() end

-- 이 MountPoint에 직접 부착된 객체를 해제합니다.
---@param gameEntity sg.GameEntity @해제할 직접 부착 인스턴스입니다.
---@return boolean @반환 타입: boolean.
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

-- 월드 공간의 방향을 Anchor 로컬 공간으로 변환합니다.
---@param value sg.Vector3 @월드 공간의 방향입니다.
---@return sg.Vector3 @
function sg.MountPoint:InverseTransformDirection(value) end

-- 월드 공간의 점을 Anchor 로컬 공간으로 변환합니다.
---@param value sg.Vector3 @월드 공간의 점입니다.
---@return sg.Vector3 @
function sg.MountPoint:InverseTransformPoint(value) end

-- 월드 공간의 벡터를 Anchor 로컬 공간으로 변환합니다.
---@param value sg.Vector3 @월드 공간의 벡터입니다.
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

-- Anchor 로컬 공간의 방향을 월드 공간으로 변환합니다.
---@param value sg.Vector3 @Anchor 로컬 공간의 방향입니다.
---@return sg.Vector3 @
function sg.MountPoint:TransformDirection(value) end

-- Anchor 로컬 공간의 점을 월드 공간으로 변환합니다.
---@param value sg.Vector3 @Anchor 로컬 공간의 점입니다.
---@return sg.Vector3 @
function sg.MountPoint:TransformPoint(value) end

-- Anchor 로컬 공간의 벡터를 월드 공간으로 변환합니다.
---@param value sg.Vector3 @Anchor 로컬 공간의 벡터입니다.
---@return sg.Vector3 @
function sg.MountPoint:TransformVector(value) end

-- 
---@param delta sg.Vector3 @
function sg.MountPoint:Translate(delta) end



-- Auto Generated VGF Lua File (ShapeModule)

---@class sg.ParticleSystem.ShapeModule @ShapeModule은 입자가 시작되는 형상의 위치·회전·배율을 다룹니다. 효과 객체 자체의 Transform, 입자가 수명 중 움직이는 방식, Renderer의 표시 크기는 서로 다른 제어 대상입니다.
---@field position sg.Vector3 @입자가 방출되는 형상의 위치에 오프셋을 적용합니다.
---@field rotation sg.Vector3 @입자 방출 형상에 회전을 적용합니다.
---@field scale sg.Vector3 @입자를 방출하는 형상의 축별 크기를 조절합니다.
sg.ParticleSystem.ShapeModule = class()



-- Auto Generated VGF Lua File (ParticleSystem)

---@class sg.ParticleSystem @ParticleSystem은 입자를 방출하고 재생·일시정지·종료 상태를 관리합니다. 하나의 효과 prefab에는 여러 ParticleSystem이 있을 수 있습니다. 대상 컴포넌트, 자식 포함 여부, 이미 살아 있는 입자와 앞으로의 방출을 나누어 설계합니다.
---@field gameEntity sg.GameEntity @
---@field has3DParticleRotations boolean @입자 회전이 Z축만 쓰는지 X·Y·Z의 개별 값을 쓰는지 조사합니다.
---@field hasNonUniformParticleSizes boolean @입자 크기가 하나의 공통 값인지 축별 개별 값인지 조사합니다.
---@field isEmitting boolean @시스템이 입자를 방출하는 상태인지 읽습니다.
---@field isPaused boolean @시스템이 일시정지 상태인지 읽습니다.
---@field isPlaying boolean @시스템이 재생 중인지 읽습니다.
---@field isStopped boolean @시스템이 정지 상태인지 읽습니다.
---@field name string @
---@field particleCount integer @현재 이 시스템에 살아 있는 입자 수를 읽습니다.
---@field proceduralSimulationSupported boolean @현재 설정이 절차적 시뮬레이션을 지원하는지 읽습니다.
---@field randomSeed integer @입자 방출의 난수 시드를 읽거나 지정합니다.
---@field shape sg.ParticleSystem.ShapeModule @이 ParticleSystem의 방출 형상에 접근할 모듈을 얻습니다.
---@field time number @현재 재생 위치를 초 단위로 읽습니다.
---@field totalTime number @Start Delay를 포함한 전체 재생 시간을 초 단위로 읽습니다.
---@field transform sg.Transform @
---@field useAutoRandomSeed boolean @재생 때마다 자동으로 난수 시드를 생성할지 정합니다.
sg.ParticleSystem = class()

-- 현재 살아 있는 입자를 제거합니다.
---@param withChildren boolean @true이면 자식 ParticleSystem도 포함합니다. 생략 시 true이며, 이번 예제는 false로 particle1 하나를 지정합니다.
function sg.ParticleSystem:Clear(withChildren) end

-- 현재 살아 있는 입자를 제거합니다.
function sg.ParticleSystem:Clear() end

-- 살아 있는 입자가 있거나 앞으로 더 방출할 가능성이 있는지 조사합니다.
---@param withChildren boolean @true이면 자식 ParticleSystem도 포함합니다. 생략 시 true이며, 이번 예제는 false로 particle1 하나를 지정합니다.
---@return boolean @boolean. 살아 있는 입자가 있거나 앞으로 더 생성할 시스템이면 true입니다. 원격 Client 전체의 효과 종료 여부는 아닙니다.
function sg.ParticleSystem:IsAlive(withChildren) end

-- 살아 있는 입자가 있거나 앞으로 더 방출할 가능성이 있는지 조사합니다.
---@return boolean @boolean. 살아 있는 입자가 있거나 앞으로 더 생성할 시스템이면 true입니다. 원격 Client 전체의 효과 종료 여부는 아닙니다.
function sg.ParticleSystem:IsAlive() end

-- 새 입자 방출과 기존 입자의 갱신을 일시정지합니다.
---@param withChildren boolean @true이면 자식 ParticleSystem도 포함합니다. 생략 시 true이며, 이번 예제는 false로 particle1 하나를 지정합니다.
function sg.ParticleSystem:Pause(withChildren) end

-- 새 입자 방출과 기존 입자의 갱신을 일시정지합니다.
function sg.ParticleSystem:Pause() end

-- 입자 방출과 재생을 시작하거나 일시정지 지점에서 재개합니다.
---@param withChildren boolean @true이면 자식 ParticleSystem도 포함합니다. 생략 시 true이며, 이번 예제는 false로 particle1 하나를 지정합니다.
function sg.ParticleSystem:Play(withChildren) end

-- 입자 방출과 재생을 시작하거나 일시정지 지점에서 재개합니다.
function sg.ParticleSystem:Play() end

-- 새 입자 방출을 멈추고 기존 입자는 수명이 끝나도록 둡니다.
---@param withChildren boolean @true이면 자식 ParticleSystem도 포함합니다. 생략 시 true이며, 이번 예제는 false로 particle1 하나를 지정합니다.
function sg.ParticleSystem:Stop(withChildren) end

-- 새 입자 방출을 멈추고 기존 입자는 수명이 끝나도록 둡니다.
function sg.ParticleSystem:Stop() end



-- Auto Generated VGF Lua File (PenguinFigure)

---@class sg.PenguinFigure @기본 PenguinFigure를 생성해 이 타입의 부위 슬롯과 골격을 사용합니다. 단순한 모델 파일과 Figure Scene 인스턴스를 구분합니다. Lua 생성자로 객체를 만들지 않고 Figure 생성 Guide 의 메뉴와 원본을 사용합니다.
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

---@class sg.PhysicMaterial @PhysicMaterial은 접촉면의 마찰과 튀는 성질을 지정합니다. 렌더링 색·텍스처의 Material과 다릅니다. 실제 결과는 상대 Collider 재질과 결합 모드, 물리 상태에 따라 달라집니다.
---@field bounceCombine sg.PhysicMaterialCombine @접촉하는 두 재질의 탄성 계수를 결합할 방법을 정합니다.
---@field bounciness number @충돌 표면의 탄성 계수를 읽거나 설정합니다.
---@field dynamicFriction number @이미 상대적으로 움직이는 접촉면의 동적 마찰 계수입니다.
---@field frictionCombine sg.PhysicMaterialCombine @접촉하는 두 재질의 마찰 계수를 결합할 방법을 정합니다.
---@field staticFriction number @접촉면이 정지해 있을 때 사용하는 정적 마찰 계수입니다.
sg.PhysicMaterial = class()



-- Auto Generated VGF Lua File (PhysicsService)

---@class sg.PhysicsService @this.serviceApi.physicsService 로 현재 Game의 물리 서비스에 접근합니다. Raycast·Cast·Overlap·Check 조회는 현재 Game 문맥의 PhysicsScene을 사용합니다. 화면에 다른 Scene이 함께 보인다는 이유로 그 Scene의 Collider까지 같은 조회 대상이라고 가정하지 않습니다.
---@field gravity sg.Vector3 @전역 물리 중력 값을 읽고 Server에서 변경합니다.
---@field queriesHitTriggers boolean @물리 조회에 Trigger를 포함할지 읽고 Server에서 변경합니다.
sg.PhysicsService = class()

-- 상자의 부피를 지정한 방향으로 이동시키며 Collider를 조회합니다. 좁은 통로에 일정 크기의 물체가 지나갈 수 있는지 조사할 때 사용할 수 있습니다. 조회 상자와 Scene에 있는 적중 대상의 BoxCollider는 별개입니다.
---@param center sg.Vector3 @조회 상자의 시작 중심 좌표. 예제는 (0, 1, 0).
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. (0.25, 0.25, 0.25)이면 전체 크기는 0.5씩입니다.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param orientation sg.Quaternion @조회 상자의 회전. 예제는 회전 없는 sg.Quaternion.identity.
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:BoxCast(center,halfExtents,direction,orientation,maxDistance) end

-- 상자의 부피를 지정한 방향으로 이동시키며 Collider를 조회합니다. 좁은 통로에 일정 크기의 물체가 지나갈 수 있는지 조사할 때 사용할 수 있습니다. 조회 상자와 Scene에 있는 적중 대상의 BoxCollider는 별개입니다.
---@param center sg.Vector3 @조회 상자의 시작 중심 좌표. 예제는 (0, 1, 0).
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. (0.25, 0.25, 0.25)이면 전체 크기는 0.5씩입니다.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param orientation sg.Quaternion @조회 상자의 회전. 예제는 회전 없는 sg.Quaternion.identity.
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:BoxCast(center,halfExtents,direction,orientation,maxDistance,layerNames) end

-- 상자의 부피를 지정한 방향으로 이동시키며 Collider를 조회합니다. 좁은 통로에 일정 크기의 물체가 지나갈 수 있는지 조사할 때 사용할 수 있습니다. 조회 상자와 Scene에 있는 적중 대상의 BoxCollider는 별개입니다.
---@param center sg.Vector3 @조회 상자의 시작 중심 좌표. 예제는 (0, 1, 0).
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. (0.25, 0.25, 0.25)이면 전체 크기는 0.5씩입니다.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param orientation sg.Quaternion @조회 상자의 회전. 예제는 회전 없는 sg.Quaternion.identity.
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:BoxCastAll(center,halfExtents,direction,orientation,maxDistance,layerNames) end

-- 상자의 부피를 지정한 방향으로 이동시키며 Collider를 조회합니다. 좁은 통로에 일정 크기의 물체가 지나갈 수 있는지 조사할 때 사용할 수 있습니다. 조회 상자와 Scene에 있는 적중 대상의 BoxCollider는 별개입니다.
---@param center sg.Vector3 @조회 상자의 시작 중심 좌표. 예제는 (0, 1, 0).
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. (0.25, 0.25, 0.25)이면 전체 크기는 0.5씩입니다.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param orientation sg.Quaternion @조회 상자의 회전. 예제는 회전 없는 sg.Quaternion.identity.
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:BoxCastAll(center,halfExtents,direction,orientation,maxDistance) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐을 이동시키며 Collider를 조회합니다. 세로로 긴 캐릭터 형태의 통과 공간을 검사할 때 선택할 수 있습니다. 실제 Character의 Collider를 자동으로 읽거나 Character를 이동시키는 API는 아닙니다.
---@param point1 sg.Vector3 @시작 캡슐의 한쪽 끝 구 중심. 예제는 (0, 0.75, 0).
---@param point2 sg.Vector3 @시작 캡슐의 다른 끝 구 중심. 예제는 (0, 1.25, 0).
---@param radius number @두 끝 구와 캡슐의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:CapsuleCast(point1,point2,radius,direction,maxDistance) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐을 이동시키며 Collider를 조회합니다. 세로로 긴 캐릭터 형태의 통과 공간을 검사할 때 선택할 수 있습니다. 실제 Character의 Collider를 자동으로 읽거나 Character를 이동시키는 API는 아닙니다.
---@param point1 sg.Vector3 @시작 캡슐의 한쪽 끝 구 중심. 예제는 (0, 0.75, 0).
---@param point2 sg.Vector3 @시작 캡슐의 다른 끝 구 중심. 예제는 (0, 1.25, 0).
---@param radius number @두 끝 구와 캡슐의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:CapsuleCast(point1,point2,radius,direction,maxDistance,layerNames) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐을 이동시키며 Collider를 조회합니다. 세로로 긴 캐릭터 형태의 통과 공간을 검사할 때 선택할 수 있습니다. 실제 Character의 Collider를 자동으로 읽거나 Character를 이동시키는 API는 아닙니다.
---@param point1 sg.Vector3 @시작 캡슐의 한쪽 끝 구 중심. 예제는 (0, 0.75, 0).
---@param point2 sg.Vector3 @시작 캡슐의 다른 끝 구 중심. 예제는 (0, 1.25, 0).
---@param radius number @두 끝 구와 캡슐의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:CapsuleCastAll(point1,point2,radius,direction,maxDistance,layerNames) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐을 이동시키며 Collider를 조회합니다. 세로로 긴 캐릭터 형태의 통과 공간을 검사할 때 선택할 수 있습니다. 실제 Character의 Collider를 자동으로 읽거나 Character를 이동시키는 API는 아닙니다.
---@param point1 sg.Vector3 @시작 캡슐의 한쪽 끝 구 중심. 예제는 (0, 0.75, 0).
---@param point2 sg.Vector3 @시작 캡슐의 다른 끝 구 중심. 예제는 (0, 1.25, 0).
---@param radius number @두 끝 구와 캡슐의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:CapsuleCastAll(point1,point2,radius,direction,maxDistance) end

-- 회전과 크기를 가진 상자 영역에 Collider가 들어와 있는지 검사합니다. 빈 자리에 물체를 놓기 전 주변이 점유되었는지 조사할 때 사용할 수 있습니다. 조회 자체가 객체를 생성하거나 옮기지는 않습니다.
---@param center sg.Vector3 @검사할 상자의 중심 좌표.
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. 예제는 0.25씩으로 전체 크기가 0.5씩입니다.
---@param orientation sg.Quaternion @검사 상자의 회전. 생략하지 않습니다.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckBox(center,halfExtents,orientation,layerNames) end

-- 회전과 크기를 가진 상자 영역에 Collider가 들어와 있는지 검사합니다. 빈 자리에 물체를 놓기 전 주변이 점유되었는지 조사할 때 사용할 수 있습니다. 조회 자체가 객체를 생성하거나 옮기지는 않습니다.
---@param center sg.Vector3 @검사할 상자의 중심 좌표.
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. 예제는 0.25씩으로 전체 크기가 0.5씩입니다.
---@param orientation sg.Quaternion @검사 상자의 회전. 생략하지 않습니다.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckBox(center,halfExtents,orientation) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐 영역에서 겹침을 확인합니다. 세로로 긴 캐릭터 형태가 특정 위치에 들어갈 공간이 있는지 조사할 때 선택할 수 있습니다.
---@param point0 sg.Vector3 @캡슐 한쪽 끝 구의 중심 좌표.
---@param point1 sg.Vector3 @캡슐 다른 쪽 끝 구의 중심 좌표.
---@param radius number @캡슐의 반지름.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckCapsule(point0,point1,radius,layerNames) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐 영역에서 겹침을 확인합니다. 세로로 긴 캐릭터 형태가 특정 위치에 들어갈 공간이 있는지 조사할 때 선택할 수 있습니다.
---@param point0 sg.Vector3 @캡슐 한쪽 끝 구의 중심 좌표.
---@param point1 sg.Vector3 @캡슐 다른 쪽 끝 구의 중심 좌표.
---@param radius number @캡슐의 반지름.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckCapsule(point0,point1,radius) end

-- 일정 반경 안에 Collider가 들어와 있는지 확인할 때 사용합니다. 중심과 반지름을 지정하며, 방향이나 이동 거리는 받지 않습니다.
---@param position sg.Vector3 @검사할 구의 중심 좌표.
---@param radius number @구의 반지름.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckSphere(position,radius,layerNames) end

-- 일정 반경 안에 Collider가 들어와 있는지 확인할 때 사용합니다. 중심과 반지름을 지정하며, 방향이나 이동 거리는 받지 않습니다.
---@param position sg.Vector3 @검사할 구의 중심 좌표.
---@param radius number @구의 반지름.
---@return boolean @물리 조회에서 겹치는 Collider가 하나라도 있으면 true, 없으면 false.
function sg.PhysicsService:CheckSphere(position,radius) end

-- Collider 하나와 기준 위치를 전달해 가장 가까운 점을 구합니다. 서비스는 Collider 참조가 속한 객체의 현재 위치·회전을 사용합니다. 별도의 가정 위치나 회전 인자는 없습니다.
---@param collider sg.Collider @유효한 지원 Collider 참조. 객체가 파괴된 뒤에는 사용하지 않습니다.
---@param toPoint sg.Vector3 @최근접 점을 구할 기준 좌표.
---@return sg.Vector3 @성공 boolean이나 거리는 별도로 반환하지 않습니다. 결과 좌표에서 x·y·z를 읽을 수 있습니다.
function sg.PhysicsService:ClosestPoint(collider,toPoint) end

-- 유효한 Collider 두 개와 각각의 위치·회전을 전달해, 그 자세에서 겹치는지 확인합니다. 겹치면 첫 번째 Collider를 분리하는 데 필요한 방향과 거리를 함께 반환합니다.
---@param colliderA sg.Collider @첫 번째 유효한 Collider 참조.
---@param positionA sg.Vector3 @계산에 사용할 첫 번째 Collider 위치.
---@param rotationA sg.Quaternion @계산에 사용할 첫 번째 Collider 회전.
---@param colliderB sg.Collider @두 번째 유효한 Collider 참조.
---@param positionB sg.Vector3 @계산에 사용할 두 번째 Collider 위치.
---@param rotationB sg.Quaternion @계산에 사용할 두 번째 Collider 회전.
---@return boolean, sg.Vector3, number @
function sg.PhysicsService:ComputePenetration(colliderA,positionA,rotationA,colliderB,positionB,rotationB) end

-- 두 Character의 충돌 무시 상태를 설정하거나 해제합니다.
---@param characterA sg.Character @첫 번째 Character입니다.
---@param characterB sg.Character @두 번째 Character입니다.
---@param ignore boolean @생략하면 true입니다. false는 충돌 무시 설정을 해제합니다.
function sg.PhysicsService:IgnoreCharacterCollision(characterA,characterB,ignore) end

-- 두 Character의 충돌 무시 상태를 설정하거나 해제합니다.
---@param characterA sg.Character @첫 번째 Character입니다.
---@param characterB sg.Character @두 번째 Character입니다.
function sg.PhysicsService:IgnoreCharacterCollision(characterA,characterB) end

-- 두 Collider 사이의 물리 충돌을 무시하도록 설정하거나 다시 허용합니다. 발사체가 발사한 객체와 충돌하지 않도록 하는 등 특정 쌍에 적용할 때 사용합니다. Client에서 호출하면 경고를 출력하고 변경하지 않습니다.
---@param colliderA sg.Collider @첫 번째 유효한 Collider 참조.
---@param colliderB sg.Collider @두 번째 유효한 Collider 참조.
---@param ignore boolean @선택 인자. 생략하면 true. false로 호출하면 쌍의 무시 설정을 해제합니다.
function sg.PhysicsService:IgnoreCollision(colliderA,colliderB,ignore) end

-- 두 Collider 사이의 물리 충돌을 무시하도록 설정하거나 다시 허용합니다. 발사체가 발사한 객체와 충돌하지 않도록 하는 등 특정 쌍에 적용할 때 사용합니다. Client에서 호출하면 경고를 출력하고 변경하지 않습니다.
---@param colliderA sg.Collider @첫 번째 유효한 Collider 참조.
---@param colliderB sg.Collider @두 번째 유효한 Collider 참조.
function sg.PhysicsService:IgnoreCollision(colliderA,colliderB) end

-- 두 좌표 사이의 선분에 Collider가 있는지 확인합니다. 시작점에서 끝점으로 향하는 방향과 두 점 사이의 거리를 계산해 현재 Game의 물리 공간을 조회합니다. 끝점을 지나 계속 검사하는 무한 Raycast가 아닙니다. 두 위치 사이에 장애물이 있는지 확인할 때 사용합니다.
---@param startPoint sg.Vector3 @선분의 시작 좌표.
---@param endPoint sg.Vector3 @선분의 끝 좌표. 방향 벡터나 거리 값이 아닙니다.
---@param layerNames table @선택 인자. 포함할 레이어 이름 배열. 생략하면 Ignore Raycast를 제외합니다.
---@return boolean @시작점과 끝점 사이 조회에서 적중하면 true.
function sg.PhysicsService:Linecast(startPoint,endPoint,layerNames) end

-- 두 좌표 사이의 선분에 Collider가 있는지 확인합니다. 시작점에서 끝점으로 향하는 방향과 두 점 사이의 거리를 계산해 현재 Game의 물리 공간을 조회합니다. 끝점을 지나 계속 검사하는 무한 Raycast가 아닙니다. 두 위치 사이에 장애물이 있는지 확인할 때 사용합니다.
---@param startPoint sg.Vector3 @선분의 시작 좌표.
---@param endPoint sg.Vector3 @선분의 끝 좌표. 방향 벡터나 거리 값이 아닙니다.
---@return boolean @시작점과 끝점 사이 조회에서 적중하면 true.
function sg.PhysicsService:Linecast(startPoint,endPoint) end

-- 현재 적용된 레이어 설정에서 이름을 찾아 해당 레이어 비트를 합칩니다. 결과는 레이어 번호가 아니라 여러 레이어를 포함할 수 있는 정수 마스크입니다. 정수 마스크를 받는 Raycast , RaycastWithHit , RaycastAll 에서 재사용할 수 있습니다.
---@param layerNames table @필수 이름 배열. 1부터 연속된 Lua 배열로 전달합니다.
---@return integer @찾은 레이어의 비트를 합친 값. 아무 이름도 반영되지 않으면 0.
function sg.PhysicsService:MakeLayerMask(layerNames) end

-- 회전과 크기를 가진 상자 영역에 Collider가 들어와 있는지 검사합니다. 빈 자리에 물체를 놓기 전 주변이 점유되었는지 조사할 때 사용할 수 있습니다. 조회 자체가 객체를 생성하거나 옮기지는 않습니다.
---@param center sg.Vector3 @검사할 상자의 중심 좌표.
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. 예제는 0.25씩으로 전체 크기가 0.5씩입니다.
---@param orientation sg.Quaternion @검사 상자의 회전. 생략하지 않습니다.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapBox(center,halfExtents,orientation,layerNames) end

-- 회전과 크기를 가진 상자 영역에 Collider가 들어와 있는지 검사합니다. 빈 자리에 물체를 놓기 전 주변이 점유되었는지 조사할 때 사용할 수 있습니다. 조회 자체가 객체를 생성하거나 옮기지는 않습니다.
---@param center sg.Vector3 @검사할 상자의 중심 좌표.
---@param halfExtents sg.Vector3 @각 축 전체 크기의 절반. 예제는 0.25씩으로 전체 크기가 0.5씩입니다.
---@param orientation sg.Quaternion @검사 상자의 회전. 생략하지 않습니다.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapBox(center,halfExtents,orientation) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐 영역에서 겹침을 확인합니다. 세로로 긴 캐릭터 형태가 특정 위치에 들어갈 공간이 있는지 조사할 때 선택할 수 있습니다.
---@param point0 sg.Vector3 @캡슐 한쪽 끝 구의 중심 좌표.
---@param point1 sg.Vector3 @캡슐 다른 쪽 끝 구의 중심 좌표.
---@param radius number @캡슐의 반지름.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapCapsule(point0,point1,radius,layerNames) end

-- 두 끝 구의 중심과 반지름으로 정한 캡슐 영역에서 겹침을 확인합니다. 세로로 긴 캐릭터 형태가 특정 위치에 들어갈 공간이 있는지 조사할 때 선택할 수 있습니다.
---@param point0 sg.Vector3 @캡슐 한쪽 끝 구의 중심 좌표.
---@param point1 sg.Vector3 @캡슐 다른 쪽 끝 구의 중심 좌표.
---@param radius number @캡슐의 반지름.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapCapsule(point0,point1,radius) end

-- 일정 반경 안에 Collider가 들어와 있는지 확인할 때 사용합니다. 중심과 반지름을 지정하며, 방향이나 이동 거리는 받지 않습니다.
---@param position sg.Vector3 @검사할 구의 중심 좌표.
---@param radius number @구의 반지름.
---@param layerNames table @선택 인자. {"Default"} 처럼 현재 적용된 레이어 이름의 배열을 전달합니다.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapSphere(position,radius,layerNames) end

-- 일정 반경 안에 Collider가 들어와 있는지 확인할 때 사용합니다. 중심과 반지름을 지정하며, 방향이나 이동 거리는 받지 않습니다.
---@param position sg.Vector3 @검사할 구의 중심 좌표.
---@param radius number @구의 반지름.
---@return sg.Collider[] @
function sg.PhysicsService:OverlapSphere(position,radius) end

-- Ray의 진행 방향에 Collider가 있는지 boolean으로 확인합니다. 적중 위치나 거리는 반환하지 않습니다. 이 메서드의 두 번째 인자는 최대 거리가 아니라 레이어 선택입니다. 거리 제한이나 적중 정보가 필요하면 RaycastWithHit를 사용합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param layerMask integer @숫자 비트 마스크입니다. 생략하면 기본 마스크 -5를 사용합니다.
---@return boolean @적중하면 true, 없으면 false입니다. 두 번째 반환값으로 hit 정보를 받는 형식이 아닙니다.
function sg.PhysicsService:Raycast(ray,layerMask) end

-- Ray의 진행 방향에 Collider가 있는지 boolean으로 확인합니다. 적중 위치나 거리는 반환하지 않습니다. 이 메서드의 두 번째 인자는 최대 거리가 아니라 레이어 선택입니다. 거리 제한이나 적중 정보가 필요하면 RaycastWithHit를 사용합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@return boolean @적중하면 true, 없으면 false입니다. 두 번째 반환값으로 hit 정보를 받는 형식이 아닙니다.
function sg.PhysicsService:Raycast(ray) end

-- Ray의 진행 방향에 Collider가 있는지 boolean으로 확인합니다. 적중 위치나 거리는 반환하지 않습니다. 이 메서드의 두 번째 인자는 최대 거리가 아니라 레이어 선택입니다. 거리 제한이나 적중 정보가 필요하면 RaycastWithHit를 사용합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param layerNames table @이름 배열 overload에서 필수인 정확한 레이어 이름의 1기반 배열입니다. layerMask 대신 전달하며, 빈 배열은 마스크 0입니다.
---@return boolean @적중하면 true, 없으면 false입니다. 두 번째 반환값으로 hit 정보를 받는 형식이 아닙니다.
function sg.PhysicsService:Raycast(ray,layerNames) end

-- Ray를 최대 거리만큼 검사해 여러 RaycastHit 결과를 반환합니다. 결과는 1부터 시작하는 Lua 배열입니다. 거리순 정렬을 보장하는 호출로 사용하지 않으며, 가까운 대상이 필요하면 각 결과의 distance를 직접 비교합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리
---@param layerMask integer @숫자 비트 마스크입니다. 생략하면 기본 마스크 -5를 사용합니다.
---@return sg.RaycastHit[] @RaycastHit의 1기반 배열입니다. 적중이 없으면 빈 배열이며 boolean과 배열을 두 값으로 반환하는 형식은 아닙니다. 각 원소의 point·normal·distance·collider·transform·rigidbody 필드 의미는 RaycastWithHit와 같습니다.
function sg.PhysicsService:RaycastAll(ray,maxDistance,layerMask) end

-- Ray를 최대 거리만큼 검사해 여러 RaycastHit 결과를 반환합니다. 결과는 1부터 시작하는 Lua 배열입니다. 거리순 정렬을 보장하는 호출로 사용하지 않으며, 가까운 대상이 필요하면 각 결과의 distance를 직접 비교합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리
---@return sg.RaycastHit[] @RaycastHit의 1기반 배열입니다. 적중이 없으면 빈 배열이며 boolean과 배열을 두 값으로 반환하는 형식은 아닙니다. 각 원소의 point·normal·distance·collider·transform·rigidbody 필드 의미는 RaycastWithHit와 같습니다.
function sg.PhysicsService:RaycastAll(ray,maxDistance) end

-- Ray를 최대 거리만큼 검사해 여러 RaycastHit 결과를 반환합니다. 결과는 1부터 시작하는 Lua 배열입니다. 거리순 정렬을 보장하는 호출로 사용하지 않으며, 가까운 대상이 필요하면 각 결과의 distance를 직접 비교합니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리
---@param layerNames table @이름 배열 overload에서 필수인 정확한 레이어 이름의 1기반 배열입니다. layerMask 대신 전달하며, 빈 배열은 마스크 0입니다.
---@return sg.RaycastHit[] @RaycastHit의 1기반 배열입니다. 적중이 없으면 빈 배열이며 boolean과 배열을 두 값으로 반환하는 형식은 아닙니다. 각 원소의 point·normal·distance·collider·transform·rigidbody 필드 의미는 RaycastWithHit와 같습니다.
function sg.PhysicsService:RaycastAll(ray,maxDistance,layerNames) end

-- Ray를 최대 거리만큼 검사하고 적중 여부와 RaycastHit 정보를 함께 반환합니다. Lua에서는 성공 boolean을 먼저, hit를 두 번째로 받습니다. 실패해도 결과용 hit 값은 만들어지므로 hit가 nil인지 검사하는 것만으로 적중을 판정하지 않습니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리. 예제에서는 양수 3과 6을 비교합니다.
---@return boolean, sg.RaycastHit @첫 번째 값은 적중 boolean입니다. true인 경우에만 두 번째 값의 다음 정보를 사용합니다.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance) end

-- Ray를 최대 거리만큼 검사하고 적중 여부와 RaycastHit 정보를 함께 반환합니다. Lua에서는 성공 boolean을 먼저, hit를 두 번째로 받습니다. 실패해도 결과용 hit 값은 만들어지므로 hit가 nil인지 검사하는 것만으로 적중을 판정하지 않습니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리. 예제에서는 양수 3과 6을 비교합니다.
---@param layerMask integer @숫자 비트 마스크입니다.
---@return boolean, sg.RaycastHit @첫 번째 값은 적중 boolean입니다. true인 경우에만 두 번째 값의 다음 정보를 사용합니다.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance,layerMask) end

-- Ray를 최대 거리만큼 검사하고 적중 여부와 RaycastHit 정보를 함께 반환합니다. Lua에서는 성공 boolean을 먼저, hit를 두 번째로 받습니다. 실패해도 결과용 hit 값은 만들어지므로 hit가 nil인지 검사하는 것만으로 적중을 판정하지 않습니다.
---@param ray sg.Ray @월드 시작점과 진행 방향을 담은 Ray
---@param maxDistance number @검사할 최대 거리. 예제에서는 양수 3과 6을 비교합니다.
---@param layerNames table @정확한 레이어 이름 배열입니다.
---@return boolean, sg.RaycastHit @첫 번째 값은 적중 boolean입니다. true인 경우에만 두 번째 값의 다음 정보를 사용합니다.
function sg.PhysicsService:RaycastWithHit(ray,maxDistance,layerNames) end

-- 반지름이 있는 구를 이동시키며 Collider를 조회합니다. 가느다란 Raycast보다 넓은 경로를 검사하려는 경우에 사용합니다. 조회에 쓰는 구는 인자로 정의하므로 Scene에 SphereCollider를 따로 만들 필요가 없습니다.
---@param origin sg.Vector3 @조회를 시작할 구의 중심 좌표. 예제는 (0, 1, 0).
---@param radius number @구의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:SphereCast(origin,radius,direction,maxDistance) end

-- 반지름이 있는 구를 이동시키며 Collider를 조회합니다. 가느다란 Raycast보다 넓은 경로를 검사하려는 경우에 사용합니다. 조회에 쓰는 구는 인자로 정의하므로 Scene에 SphereCollider를 따로 만들 필요가 없습니다.
---@param origin sg.Vector3 @조회를 시작할 구의 중심 좌표. 예제는 (0, 1, 0).
---@param radius number @구의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return boolean, sg.RaycastHit @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:SphereCast(origin,radius,direction,maxDistance,layerNames) end

-- 반지름이 있는 구를 이동시키며 Collider를 조회합니다. 가느다란 Raycast보다 넓은 경로를 검사하려는 경우에 사용합니다. 조회에 쓰는 구는 인자로 정의하므로 Scene에 SphereCollider를 따로 만들 필요가 없습니다.
---@param origin sg.Vector3 @조회를 시작할 구의 중심 좌표. 예제는 (0, 1, 0).
---@param radius number @구의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@param layerNames table @선택 인자. 현재 적용된 레이어 이름의 Lua 배열. 생략하면 기본 조회 마스크를 사용합니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:SphereCastAll(origin,radius,direction,maxDistance,layerNames) end

-- 반지름이 있는 구를 이동시키며 Collider를 조회합니다. 가느다란 Raycast보다 넓은 경로를 검사하려는 경우에 사용합니다. 조회에 쓰는 구는 인자로 정의하므로 Scene에 SphereCollider를 따로 만들 필요가 없습니다.
---@param origin sg.Vector3 @조회를 시작할 구의 중심 좌표. 예제는 (0, 1, 0).
---@param radius number @구의 반지름. 예제는 0.25.
---@param direction sg.Vector3 @형상을 이동시킬 방향. 예제는 단위 방향 (0, 0, 1).
---@param maxDistance number @최대 이동 거리. 필수 인자입니다.
---@return sg.RaycastHit[] @적중 정보에는 distance , point , normal 과 Collider·Transform·Rigidbody 참조 필드가 있습니다. 아래 실습은 거리와 위치만 사용합니다. 조회를 실행해도 Scene의 객체가 이동하지 않습니다.
function sg.PhysicsService:SphereCastAll(origin,radius,direction,maxDistance) end



-- Auto Generated VGF Lua File (Piece)

---@class sg.Piece @Piece는 Assembly의 개별 조각입니다. 자신의 공간 배치, 소속과 직접 Collider를 다룹니다. 기본 Piece만 생성하면 Renderer·Mesh·Collider가 자동으로 생기지는 않습니다. Inspector WorldEntity 참조에 실제 Piece Scene 인스턴스를 연결하고 CastByType으로 확인해 사용합니다.
---@field activeSelf boolean @
---@field assembly sg.Assembly @Piece의 현재 소속 Assembly를 읽습니다.
---@field childCount integer @
---@field colliderBounds sg.Bounds @직접 Collider를 둘러싼 월드 경계 상자를 읽습니다.
---@field colliderCenter sg.Vector3 @Box·Sphere·Capsule Collider의 로컬 중심을 읽거나 서버에서 설정합니다.
---@field colliderDirection integer @Capsule Collider의 길이 방향 축을 읽거나 서버에서 설정합니다.
---@field colliderEnabled boolean @직접 Collider의 활성 상태를 읽거나 서버에서 설정합니다.
---@field colliderHeight number @Capsule Collider의 로컬 전체 높이를 읽거나 서버에서 설정합니다.
---@field colliderIsTrigger boolean @직접 Collider의 Trigger 사용 여부를 읽거나 서버에서 설정합니다.
---@field colliderRadius number @Sphere·Capsule Collider의 로컬 반지름을 읽거나 서버에서 설정합니다.
---@field colliderSize sg.Vector3 @Box Collider의 로컬 크기를 읽거나 서버에서 설정합니다.
---@field colliderType string @직접 Collider의 종류를 문자열로 읽습니다.
---@field eulerAngles sg.Vector3 @객체의 월드 회전을 Euler 각도로 읽거나 설정합니다.
---@field forward sg.Vector3 @객체의 전방 축을 월드 방향으로 읽거나 설정합니다.
---@field hasCollider boolean @사용 가능한 직접 Collider가 하나 있는지 확인합니다.
---@field isMainPiece boolean @Piece가 소속 Assembly의 현재 대표 조각인지 확인합니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @부모 기준 로컬 회전을 Euler 각도로 읽거나 설정합니다.
---@field localPosition sg.Vector3 @객체의 부모 기준 로컬 위치를 읽거나 설정합니다.
---@field localRotation sg.Quaternion @부모 기준 로컬 회전을 Quaternion으로 읽거나 설정합니다.
---@field localScale sg.Vector3 @객체의 로컬 배율을 읽거나 설정합니다.
---@field lossyScale sg.Vector3 @부모의 영향을 반영한 객체의 월드 배율을 읽습니다.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @객체 원점의 월드 위치를 읽거나 설정합니다.
---@field right sg.Vector3 @객체의 오른쪽 축을 월드 방향으로 읽거나 설정합니다.
---@field rotation sg.Quaternion @객체의 월드 회전을 Quaternion으로 읽거나 설정합니다.
---@field scale sg.Vector3 @Piece의 부모 기준 로컬 배율을 읽거나 설정합니다.
---@field tags string[] @
---@field up sg.Vector3 @객체의 위쪽 축을 월드 방향으로 읽거나 설정합니다.
sg.Piece = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Piece:CastByType(type) end

-- 월드 지점에서 Piece의 직접 Collider까지 가장 가까운 지점을 구합니다. 입력과 결과는 모두 월드 좌표입니다. 입력이 Collider 내부에 있으면 내부 지점이 반환될 수 있고, Collider가 비활성이면 입력 지점이 반환됩니다. 반환 bool은 지원 Collider로 질의를 수행했는지이며 두 객체의 충돌 여부나 입력이 바깥에 있는지를 뜻하지 않습니다.
---@param point sg.Vector3 @가장 가까운 지점을 구할 월드 위치입니다.
---@return boolean, sg.Vector3 @첫 반환은 지원 Collider로 질의를 수행했는지입니다. true이면 두 번째 월드 지점을 사용합니다. 지원 Collider를 얻지 못하면 false와 (0,0,0)을 반환합니다. 결과가 (0,0,0)이어도 정상 지점일 수 있으므로 좌표만으로 실패를 판단하지 않습니다.
function sg.Piece:ClosestColliderPoint(point) end

-- Piece의 직접 Collider 하나에 Ray를 쏩니다. 다른 Scene Collider를 검색하는 월드 Raycast가 아닙니다. 이 Collider를 맞혔는지와 접촉 지점·법선·거리를 순서대로 반환합니다.
---@param ray sg.Ray @월드 시작점과 방향을 가진 Ray입니다.
---@param maxDistance number @검사할 최대 거리입니다. 예제는 양수 5를 사용합니다.
---@return boolean, sg.Vector3, sg.Vector3, number @첫 반환은 맞힘 여부입니다. true이면 이어지는 월드 접촉 지점(Vector3), 표면 법선(Vector3), 거리(number)를 사용합니다. false이면 나머지는 (0,0,0), (0,0,0), 0의 기본값입니다. 기본 좌표를 유효한 접촉점으로 사용하지 않도록 bool을 먼저 검사합니다. RaycastHit 객체 하나를 반환하는 함수가 아닙니다.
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

-- 직접 Hierarchy 부모가 아니라 현재 소속 Assembly 참조입니다. 중첩 Piece의 직접 부모가 다른 Piece여도 같은 Assembly에 소속될 수 있습니다. 소속이 없거나 명시적으로 분리된 상태이면 nil일 수 있습니다. 소속이 분리된 뒤에도 부모 Transform만 보고 Assembly가 있다고 가정하지 않습니다.
---@return sg.Assembly @Assembly 참조 또는 nil입니다.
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

-- 객체의 전방이 지정한 월드 위치를 향하도록 회전합니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치입니다. 객체 자신과 겹치지 않는 지점을 사용합니다.
function sg.Piece:LookAt(targetPosition) end

-- 현재 회전에 로컬 축 기준 Euler 회전을 더합니다.
---@param eulerAngles sg.Vector3 @추가할 로컬 축 기준 Euler 회전량이며 단위는 도입니다.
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

-- 월드 위치와 Quaternion 회전을 함께 설정합니다.
---@param position sg.Vector3 @설정할 월드 위치입니다.
---@param rotation sg.Quaternion @설정할 월드 회전입니다.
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

-- 월드 좌표 기준 변위만큼 객체를 이동합니다.
---@param delta sg.Vector3 @월드 기준 변위입니다.
function sg.Piece:Translate(delta) end



-- Auto Generated VGF Lua File (PlatformService)

---@class sg.PlatformService @PlatformService는 현재 실행 환경의 운영체제 분류와 기기 형태 분류를 제공합니다. OS와 formFactor는 서비스 시작 시 준비한 값이고, 세 가지 기기 boolean은 formFactor를 비교한 결과입니다. isEditor는 Creator Editor 실행 여부를 별도로 읽습니다.
---@field formFactor sg.PlatformFormFactor @현재 실행 환경의 기기 형태 분류를 읽습니다.
---@field isConsole boolean @현재 formFactor가 Console인지 확인합니다.
---@field isDesktop boolean @현재 formFactor가 Desktop인지 확인합니다.
---@field isEditor boolean @현재 프로세스가 Creator Editor에서 실행 중인지 확인합니다.
---@field isMobile boolean @현재 formFactor가 Mobile인지 확인합니다.
---@field os sg.PlatformOs @현재 실행 프로세스의 OS 분류를 읽습니다.
sg.PlatformService = class()



-- Auto Generated VGF Lua File (Player)

---@class sg.Player @Client에서는 PlayerService.localPlayer 를, 현재 참가자 목록은 PlayerService.GetPlayers 를 사용합니다. localPlayer는 Client 초기화 전 nil일 수 있으므로 아래 예제는 OnUpdate에서 실제 참조가 생길 때까지 기다립니다. Player를 생성 메뉴나 sg.Player.New() 로 만들지 않습니다.
---@field character sg.Character @현재 Player에 연결된 월드 Character 참조를 얻습니다.
---@field customProperties sg.CustomProperties @Player에 연결된 커스텀 속성 컨테이너 참조를 얻습니다.
---@field id integer @현재 Room 연결을 찾는 Player의 connection ID를 읽습니다.
---@field inventory sg.Inventory @Player의 Item 보유를 관리하는 Inventory 참조를 얻습니다.
---@field isLocalPlayer boolean @이 Player가 현재 Client에 대응하는지 확인합니다.
---@field lastPlayerSpawnPoint sg.PlayerSpawnPoint @Player가 마지막 생성·재생성 데이터로 보관한 Spawn Point를 읽습니다.
---@field name string @
---@field nickname string @Player의 현재 표시 이름을 읽습니다.
---@field OnCharacterCreated sg.Events.SubscriptionEvent @이 Player에 Character가 생성되었을 때 알림을 받습니다.
---@field OnCharacterDestroying sg.Events.SubscriptionEvent @이 Player의 Character 파괴 직전에 알림을 받습니다.
---@field savePlayerSpawnPoint sg.PlayerSpawnPoint @Player가 보관한 저장 Spawn Point 참조를 읽거나 서버에서 지정합니다.
---@field startPlayerSpawnPoint sg.PlayerSpawnPoint @Player가 보관한 시작 Spawn Point 참조를 읽습니다.
---@field userId integer @현재 Player 연결에 대응하는 사용자 식별 번호를 읽습니다.
sg.Player = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.Player:CastByType(type) end

-- 서버에서 Player의 Character를 지정 지점으로 재생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
function sg.Player:RespawnCharacter(spawnPoint) end

-- 서버에서 Player의 Character를 지정 지점으로 재생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
---@param characterIndex integer @이 인자를 사용하는 오버로드에서 필수입니다. Character Definition 목록의 0 기반 인덱스입니다. 목록이 비어 있거나 선택한 항목에 Character 원본이 없으면 재생성하지 않습니다. 음수와 개수 이상의 인덱스도 창작자 경고 로그 후 반환합니다.
function sg.Player:RespawnCharacter(spawnPoint,characterIndex) end

-- 서버에서 Player의 Character를 지정 지점으로 재생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
---@param characterAsset sg.Character @이 인자를 사용하는 오버로드에서 필수입니다. 사용할 등록된 Character prefab 원본입니다. 생성된 Scene Character를 원본 리소스와 혼동하지 않습니다.
function sg.Player:RespawnCharacter(spawnPoint,characterAsset) end

-- 서버에서 Character가 없는 Player의 Character를 생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
function sg.Player:SpawnCharacter(spawnPoint) end

-- 서버에서 Character가 없는 Player의 Character를 생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
---@param characterIndex integer @이 인자를 사용하는 오버로드에서 필수입니다. Character Definition 목록의 0 기반 인덱스입니다. 목록이 비어 있거나 선택한 항목에 Character 원본이 없으면 생성하지 않습니다. 음수와 개수 이상의 인덱스도 창작자 경고 로그 후 반환합니다.
function sg.Player:SpawnCharacter(spawnPoint,characterIndex) end

-- 서버에서 Character가 없는 Player의 Character를 생성합니다.
---@param spawnPoint sg.PlayerSpawnPoint @생성 위치·방향을 얻을 지점입니다. nil을 명시하면 원점·기본 회전으로 생성하는 경로입니다. 인자를 아예 생략한 호출은 지원하지 않습니다.
---@param characterAsset sg.Character @이 인자를 사용하는 오버로드에서 필수입니다. 사용할 등록된 Character prefab 원본입니다. 생성된 Scene Character를 원본 리소스와 혼동하지 않습니다.
function sg.Player:SpawnCharacter(spawnPoint,characterAsset) end



-- Auto Generated VGF Lua File (PlayerCameraController)

---@class sg.PlayerCameraController @PlayerCameraController는 추적 대상을 기준으로 3인칭·1인칭·탑뷰 구도를 계산합니다. 실제 화면은 GameCamera 가 출력합니다. 생성 Guide 에서 Scene의 Controller와 시작 설정을 먼저 준비합니다.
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

-- 내 모델 숨김에서 제외할 객체와 그 하위를 추가합니다.
---@param target sg.WorldObject @숨김 대상에서 제외할 객체입니다. nil은 변경 없이 종료합니다.
function sg.PlayerCameraController:AddModelHideExclusion(target) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:ApplyCameraTarget(target) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.PlayerCameraController:CastByType(type) end

-- 내 모델 숨김 예외 목록을 모두 비웁니다.
function sg.PlayerCameraController:ClearModelHideExclusions() end

-- 
function sg.PlayerCameraController:Destroy() end

-- 1인칭 거리로 줌 목표를 옮기는 전환을 요청합니다.
function sg.PlayerCameraController:EnterFirstPerson() end

-- 위에서 내려다보는 탑뷰 전환을 요청합니다.
function sg.PlayerCameraController:EnterTopView() end

-- 3인칭 구도로 돌아가는 전환을 요청합니다.
function sg.PlayerCameraController:ExitFirstPerson() end

-- 탑뷰에서 3인칭으로 돌아가는 전환을 요청합니다.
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

-- 숄더 뷰의 좌우 위치 설정을 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetCameraSide() end

-- 
---@param index integer @
---@return sg.Entity @
function sg.PlayerCameraController:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.PlayerCameraController:GetChildren() end

-- 보간 중인 현재 카메라 거리 설정을 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetDistance() end

-- 현재 거리와 지면 간격을 반영한 pitch 제한 범위를 얻습니다.
---@return sg.MinMax @반환값은 MinMax 값 객체 하나입니다.
function sg.PlayerCameraController:GetEffectivePitchRange() end

-- 플레이어 시점에 사용할 FOV 설정을 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetFov() end

-- 머리 본을 사용하지 못할 때의 눈높이 오프셋 설정을 읽습니다.
---@return sg.Vector3 @반환 타입: Vector3 .
function sg.PlayerCameraController:GetHeadOffset() end

-- 저장한 마우스 시선 입력 방식을 읽습니다.
---@return sg.PlayerCameraController.LookInputMode @반환 타입: LookInputMode .
function sg.PlayerCameraController:GetLookInputMode() end

-- 현재 보관한 Pitch 각도를 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetPitch() end

-- 추적 대상 기준의 숄더 오프셋 설정을 읽습니다.
---@return sg.Vector3 @반환 타입: Vector3 .
function sg.PlayerCameraController:GetShoulderOffset() end

-- 줌 보간이 향하는 목표 거리 설정을 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetTargetDistance() end

-- 3인칭 캐릭터 회전 방식의 저장값을 읽습니다.
---@return sg.PlayerCameraController.ThirdPersonControl @반환값은 ThirdPersonControl 객체 하나입니다.
function sg.PlayerCameraController:GetThirdPersonControl() end

-- 탑뷰에서 사용하는 현재 거리 설정을 읽습니다.
---@return number @반환 타입: number.
function sg.PlayerCameraController:GetTopViewDistance() end

-- 현재 판정된 카메라 시점을 enum 객체로 읽습니다.
---@return sg.PlayerCameraController.ViewMode @현재 ViewMode 객체 하나를 반환합니다.
function sg.PlayerCameraController:GetViewMode() end

-- Controller가 보관한 현재 월드 Yaw 각도를 읽습니다.
---@return number @반환 타입: number.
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

-- 현재 판정된 시점이 1인칭인지 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.PlayerCameraController:IsFirstPerson() end

-- 현재 판정된 시점이 탑뷰인지 읽습니다.
---@return boolean @반환 타입: boolean.
function sg.PlayerCameraController:IsTopViewMode() end

-- 
---@param targetPosition sg.Vector3 @
function sg.PlayerCameraController:LookAt(targetPosition) end

-- 내 모델 숨김 예외 목록에서 한 객체를 제거합니다.
---@param target sg.WorldObject @목록에서 제거할 객체입니다. nil 또는 등록되지 않은 객체는 변경하지 않습니다.
function sg.PlayerCameraController:RemoveModelHideExclusion(target) end

-- 팬 오프셋과 탑뷰 프레이밍의 누적 상태를 초기화합니다.
function sg.PlayerCameraController:ResetTopViewPan() end

-- 
---@param eulerAngles sg.Vector3 @
function sg.PlayerCameraController:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.PlayerCameraController:SetActive(active) end

-- 마우스 시선 입력의 수평·수직 배율을 각각 설정합니다.
---@param xSpeed number @수평 회전 입력 배율. 음수는 0으로 보정합니다.
---@param ySpeed number @수직 회전 입력 배율. 음수는 0으로 보정합니다.
function sg.PlayerCameraController:SetCameraRotationSpeed(xSpeed,ySpeed) end

-- 숄더 카메라의 좌우 위치 설정을 바꿉니다.
---@param side number @0 ~ 1 사이의 좌우 설정. 범위 밖 값은 경계로 제한합니다.
function sg.PlayerCameraController:SetCameraSide(side) end

-- 거리 범위 안에서 새 줌 목표를 지정합니다.
---@param distance number @새 목표 거리. 현재 거리 범위 안으로 제한합니다.
function sg.PlayerCameraController:SetDistance(distance) end

-- 줌 현재 값과 목표 값을 같은 거리로 즉시 맞춥니다.
---@param distance number @범위 안으로 제한해 현재·목표 값 모두에 적용할 거리입니다.
function sg.PlayerCameraController:SetDistanceImmediate(distance) end

-- 줌 거리의 최소·최대 범위를 설정하고 기존 목표를 새 범위에 맞춥니다.
---@param min number @새 거리 하한. 0보다 작으면 0을 사용합니다.
---@param max number @새 상한. 보정된 min보다 작으면 min으로 올립니다.
function sg.PlayerCameraController:SetDistanceRange(min,max) end

-- 1인칭 기준 Pitch 범위를 설정하고 현재 Pitch를 다시 제한합니다.
---@param minDegrees number @1인칭 하한(도). -90 ~ 90으로 제한합니다.
---@param maxDegrees number @제한된 하한 이상으로 올린 뒤 -90 ~ 90으로 제한할 상한입니다.
function sg.PlayerCameraController:SetFirstPersonPitchRange(minDegrees,maxDegrees) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:SetFollowTarget(target) end

-- 플레이어 시점의 FOV를 설정하고 가상 카메라 렌즈에 적용합니다.
---@param fieldOfView number @플레이어 시점의 FOV(도)입니다.
function sg.PlayerCameraController:SetFov(fieldOfView) end

-- 머리 본 이름 검색에 사용할 이름을 설정하고 검색 캐시를 비웁니다.
---@param boneName string @머리 Transform을 이름으로 찾을 때 사용할 이름입니다.
function sg.PlayerCameraController:SetHeadBoneName(boneName) end

-- 머리 본을 찾지 못할 때 사용할 눈높이 오프셋을 설정합니다.
---@param offset sg.Vector3 @머리 본이 없을 때 사용할 추적 대상 기준 로컬 오프셋입니다.
function sg.PlayerCameraController:SetHeadOffset(offset) end

-- 1인칭에서 내 Character 모델을 숨길지 설정합니다.
---@param hide boolean @true는 조건을 만족한 1인칭에서 내 모델을 숨기고 false는 이 Controller가 저장한 표시 상태를 복구합니다.
function sg.PlayerCameraController:SetHideMyModelInFirstPerson(hide) end

-- 
---@param target sg.WorldEntity @
function sg.PlayerCameraController:SetLookAtTarget(target) end

-- 마우스 시선 입력 방식을 설정하고 진행 중인 입력 상태를 초기화합니다.
---@param mode sg.PlayerCameraController.LookInputMode @Drag 또는 Always입니다.
function sg.PlayerCameraController:SetLookInputMode(mode) end

-- 로컬 Player의 Character를 추적하는 모드로 전환하고 현재 Character의 카메라 추적 지점을 연결합니다. SetTarget 으로 다른 객체를 따라간 뒤 플레이어 시점으로 돌아갈 때 사용합니다. Character를 생성하거나 Player에 할당하는 함수는 아닙니다.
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

-- 현재 시점에 유효한 범위 안에서 Pitch 각도를 설정합니다.
---@param pitchDegrees number @현재 유효 범위로 제한할 Pitch(도)입니다.
function sg.PlayerCameraController:SetPitch(pitchDegrees) end

-- 3인칭 기준 Pitch 범위를 설정하고 현재 Pitch를 다시 제한합니다.
---@param minDegrees number @3인칭 Pitch 하한(도)입니다.
---@param maxDegrees number @3인칭 상한(도). minDegrees보다 작으면 minDegrees로 올립니다.
function sg.PlayerCameraController:SetPitchRange(minDegrees,maxDegrees) end

-- 추적 대상의 로컬 기준으로 숄더 위치 오프셋을 지정합니다.
---@param offset sg.Vector3 @추적 대상 기준 숄더 오프셋입니다.
function sg.PlayerCameraController:SetShoulderOffset(offset) end

-- 숄더 뷰의 좌우 위치 설정을 적용할지 선택합니다.
---@param enable boolean @true는 숄더 좌우 설정을 사용하고 false는 중앙을 사용합니다.
function sg.PlayerCameraController:SetShoulderView(enable) end

-- 지정한 WorldEntity를 수동 추적 대상으로 연결하고 로컬 Player 추적 모드를 끕니다. 일반 월드 객체는 그 Transform을, Character는 Character가 제공하는 카메라 추적 지점을 사용합니다.
---@param target sg.WorldEntity @새 수동 추적 대상입니다. 유효한 Scene 인스턴스를 연결합니다. nil은 기존 대상 해제가 아닙니다.
function sg.PlayerCameraController:SetTarget(target) end

-- 3인칭에서 Character가 바라볼 방향의 기준을 설정합니다.
---@param control sg.PlayerCameraController.ThirdPersonControl @명명 값 또는 GetThirdPersonControl에서 취득한 같은 타입의 값입니다.
function sg.PlayerCameraController:SetThirdPersonControl(control) end

-- 탑뷰의 내려다보는 각도와 수평 방향을 설정합니다.
---@param pitchDegrees number @내려다보는 Pitch. 5 ~ 90도로 제한합니다.
---@param yawDegrees number @탑뷰 Yaw(도). 이 setter에서 별도 범위로 감싸지 않습니다.
function sg.PlayerCameraController:SetTopViewAngles(pitchDegrees,yawDegrees) end

-- 탑뷰 프레이밍 기준점의 XZ 제한 영역을 지정하고 켭니다.
---@param center sg.Vector3 @제한 사각형의 월드 중심입니다.
---@param size sg.Vector3 @X·Z 크기입니다. Y는 제한에 사용하지 않습니다.
function sg.PlayerCameraController:SetTopViewBounds(center,size) end

-- 타깃을 따라 구도를 움직이기 시작할 중앙 영역을 설정합니다.
---@param width number @가로 중앙 영역 비율. 0 ~ 1로 제한합니다.
---@param height number @세로 중앙 영역 비율. 0 ~ 1로 제한합니다.
function sg.PlayerCameraController:SetTopViewDeadZone(width,height) end

-- 탑뷰 현재 거리 설정을 범위 안에서 변경합니다.
---@param distance number @현재 탑뷰 거리 범위 안으로 제한할 값입니다.
function sg.PlayerCameraController:SetTopViewDistance(distance) end

-- 탑뷰 거리 범위를 설정하고 현재 탑뷰 거리를 다시 제한합니다.
---@param min number @하한. 최소 0.1로 올립니다.
---@param max number @보정된 하한 이상으로 올릴 상한입니다.
function sg.PlayerCameraController:SetTopViewDistanceRange(min,max) end

-- 탑뷰 팬 입력을 켜거나 끕니다.
---@param enable boolean @true는 팬 입력 허용, false는 팬 입력 비활성화와 프레이밍 초기화입니다.
function sg.PlayerCameraController:SetTopViewPanEnabled(enable) end

-- 탑뷰 화면을 섞는 가중치의 전환 시간을 설정합니다.
---@param seconds number @탑뷰 가중치 전환 시간. 0보다 작으면 0을 사용합니다.
function sg.PlayerCameraController:SetTopViewTransitionTime(seconds) end

-- 저장된 탑뷰 프레이밍 영역 제한을 켜거나 끕니다.
---@param use boolean @true는 저장된 영역 제한 사용, false는 이 제한만 해제합니다.
function sg.PlayerCameraController:SetTopViewUseBounds(use) end

-- 
---@param position sg.Vector3 @
---@param rotation sg.Quaternion @
function sg.PlayerCameraController:SetTransform(position,rotation) end

-- 시점에 필요한 거리·탑뷰 목표를 바꾸는 전환을 요청합니다.
---@param mode sg.PlayerCameraController.ViewMode @명명 값 또는 GetViewMode에서 얻은 동일 타입 객체를 전달합니다. 정수·문자열·nil 또는 다른 enum은 대체 인수가 아닙니다.
function sg.PlayerCameraController:SetViewMode(mode) end

-- 시점의 거리·가중치·현재 판정을 보간 대기 없이 전환합니다.
---@param mode sg.PlayerCameraController.ViewMode @명명 값 또는 GetViewMode에서 얻은 동일 타입 객체를 전달합니다. 정수·문자열·nil 또는 다른 enum은 대체 인수가 아닙니다.
function sg.PlayerCameraController:SetViewModeImmediate(mode) end

-- 추적 대상의 방향을 기준으로 현재 Yaw를 맞춥니다.
---@param yawDegrees number @추적 대상의 forward 방향 기준 Yaw 오프셋(도)입니다.
function sg.PlayerCameraController:SetYawOffset(yawDegrees) end

-- 휠과 핀치로 거리를 바꾸는 속도를 설정합니다.
---@param speed number @휠·핀치 확대/축소의 배율입니다. 음수는 0으로 보정합니다.
function sg.PlayerCameraController:SetZoomSpeed(speed) end

-- Client 카메라에 감쇠하는 위치 흔들림을 적용합니다.
---@param amplitude number @카메라 로컬 x·y 위치 흔들림의 크기입니다.
---@param frequency number @노이즈를 시간에 따라 진행시키는 배율입니다.
---@param duration number @양수인 흔들림 지속 시간(초)입니다.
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

---@class sg.PlayerService @현재 Room의 Player를 조회하고 참가·준비·퇴장 신호를 구독하는 Service입니다. 현재 Room이 제공하며, Lua 실행 함수에서는 this.serviceApi.playerService 로 얻습니다. Scene에 PlayerService를 새로 만들거나 복제하는 방식으로 Player 수를 늘리지 않습니다.
---@field localPlayer sg.Player @현재 Client에 할당된 자신의 Player 참조를 읽습니다.
---@field OnPlayerJoin sg.Events.PlayerEvent @참가한 Player를 받습니다.
---@field OnPlayerLeave sg.Events.PlayerEvent @퇴장하는 Player를 받습니다.
---@field OnPlayerReady sg.Events.PlayerEvent @준비된 Player를 받습니다.
sg.PlayerService = class()

-- 현재 Service에 있는 Player를 접속 ID로 찾습니다. 전달할 값은 Player의 id 입니다. 사용자 계정 식별 값인 userId , 닉네임, GetPlayers 배열 인덱스와 구분합니다.
---@param playerId integer @현재 실행에서 얻은 Player의 접속 ID; Player.id와 대응
---@return sg.Player @현재 목록에 일치하는 Player가 있으면 그 참조를, 없으면 nil을 반환합니다. 닉네임이나 장기 보관한 다른 접속의 ID를 현재 Player 참조로 대신 사용하지 않습니다.
function sg.PlayerService:GetPlayer(playerId) end

-- 현재 Service가 보유한 Player 수를 반환합니다. 각 Player 참조가 필요하면 GetPlayers 를 사용하고, 등록 개수만 확인할 때 이 메서드를 사용합니다.
---@return integer @호출 시점의 등록 수를 int로 반환합니다. Player가 아직 없으면 0일 수 있습니다. 최대 접속 가능 인원, 예약된 자리 또는 이후 접속 예정 인원을 뜻하지 않습니다.
function sg.PlayerService:GetPlayerCount() end

-- 현재 Service가 보유한 Player 목록을 새 Lua 배열로 반환합니다. 목록의 Player를 한 번씩 처리할 때 사용합니다. 숫자만 필요하면 GetPlayerCount 를 사용합니다.
---@return sg.Player[] @1부터 시작하는 Lua 배열을 반환합니다. Player가 없으면 빈 배열입니다. 배열의 첫 인덱스 1은 Player의 접속 ID가 아닙니다. Player별 ID는 반환된 객체의 id 에서 읽습니다.
function sg.PlayerService:GetPlayers() end



-- Auto Generated VGF Lua File (PlayerSpawnPoint)

---@class sg.PlayerSpawnPoint @Character를 만들 지점의 위치와 방향을 제공하는 월드 객체입니다. Player.SpawnCharacter 또는 Player.RespawnCharacter 에 이 참조를 전달합니다. 생성 위치는 지점의 반경으로 수평 오프셋을 더할 수 있고, 반경이 0이면 지점 위치를 사용합니다.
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

---@class sg.RectTransform @UI 사각형을 부모 안에 배치할 때 사용합니다. 앵커는 부모의 어느 부분을 기준으로 삼을지, 피벗은 이 사각형의 어느 점을 기준으로 삼을지 정합니다. 사각형의 실제 크기는 부모와 앵커 간격, sizeDelta가 함께 결정합니다.
---@field anchoredPosition sg.Vector2 @앵커 기준점에 대한 UI 사각형 피벗의 2차원 위치를 설정합니다.
---@field anchoredPosition3D sg.Vector3 @앵커 기준 피벗의 3차원 위치를 읽고 설정합니다.
---@field anchorMax sg.Vector2 @부모 사각형에서 오른쪽 위 모서리 앵커의 정규화 위치를 설정합니다.
---@field anchorMin sg.Vector2 @부모 사각형에서 왼쪽 아래 모서리 앵커의 정규화 위치를 설정합니다.
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field gameEntity sg.GameEntity @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @앵커 기준 3차원 위치를 localPosition 이름으로 읽고 설정합니다.
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @오른쪽 위 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field offsetMin sg.Vector2 @왼쪽 아래 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field pivot sg.Vector2 @UI 사각형 안에서 회전과 앵커 기준 위치에 사용할 피벗을 설정합니다.
---@field position sg.Vector3 @UI 사각형의 월드 위치를 읽고 설정합니다.
---@field rect sg.Rect @계산된 UI 사각형을 로컬 공간의 Rect 값으로 읽습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @앵커 사이 거리와 비교한 UI 사각형의 크기 차이를 설정합니다.
---@field transform sg.Transform @
---@field up sg.Vector3 @
sg.RectTransform = class()

-- 크기와 앵커를 변경한 뒤 계산된 rect 값을 같은 실행 흐름에서 읽고 싶을 때 사용합니다. RectTransform 내부 계산을 갱신하며, 화면 렌더링이나 모든 UI 작업의 완료를 기다리는 메서드는 아닙니다.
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

-- 시작 화면점과 끝 화면점을 각각 ScreenToLocalPoint로 변환한 후 끝점에서 시작점을 뺍니다. 화면10픽셀 이동을 UI10단위로 그대로 취급하지 않고 Canvas와 사각형 변환이 반영된 차이를 구할 때 사용합니다.
---@param startScreenPosition sg.Vector2 @이동 전 UI 화면 좌표입니다.
---@param endScreenPosition sg.Vector2 @이동 후 UI 화면 좌표입니다.
---@return sg.Vector2 @Vector2 끝점의 로컬 좌표에서 시작점의 로컬 좌표를 뺀 값입니다. 각 점 변환의 실패 여부를 반환하지 않으므로 실패한 한쪽의 (0,0)이 차이 계산에 들어갈 수 있습니다.
function sg.RectTransform:ScreenToLocalDelta(startScreenPosition,endScreenPosition) end

-- 이 사각형을 소유한 UIService의 UI 카메라를 사용합니다. GameCamera의 화면 변환이나 임의 카메라를 선택하는 함수가 아닙니다. 결과는 사각형 평면 위의 로컬 좌표이며, 점이 사각형 경계 안에 있는지 검사하는 결과는 아닙니다.
---@param screenPosition sg.Vector2 @UI 카메라의 화면 좌표입니다.
---@return sg.Vector2 @Vector2 로컬 좌표입니다. UIService·사각형·UI 카메라가 없거나 평면 변환에 실패하면 (0,0)이 반환됩니다. 정상 원점과 구분할 성공 플래그는 없습니다.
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

---@class sg.ReflectionProbe @주변 환경의 반사 강도와 Client 캡처 요청을 다루는 컴포넌트입니다.
---@field gameEntity sg.GameEntity @
---@field intensity number @반사 텍스처가 shader에 적용될 때의 강도 계수를 읽거나 지정합니다.
---@field name string @
---@field transform sg.Transform @
sg.ReflectionProbe = class()

-- 같은 ReflectionProbe가 반환한 renderId의 캡처 완료 여부를 확인합니다.
---@param renderId integer @같은 Probe의 RenderProbe가 반환한 요청 ID
---@return boolean @Client에서 해당 요청의 완료 여부를 나타냅니다.
function sg.ReflectionProbe:IsFinishedRendering(renderId) end

-- Client에서 반사 cubemap 갱신을 요청하고 해당 요청의 renderId를 받습니다.
---@return integer @요청 ID입니다. 요청 반환 자체는 캡처 완료가 아닙니다.
function sg.ReflectionProbe:RenderProbe() end



-- Auto Generated VGF Lua File (Renderer)

---@class sg.Renderer @Renderer는 표시 상태·그림자·재질과 렌더 경계를 다룹니다. Collider의 충돌 형상이나 GameEntity의 수명과 구분합니다. MeshRenderer·SkinnedMeshRenderer·LineRenderer·TrailRenderer는 이 공통 계약과 각 타입의 고유 기능을 함께 사용합니다.
---@field bounds sg.Bounds @렌더링 대상을 감싸는 월드 공간 축 정렬 경계 상자입니다.
---@field enabled boolean @이 Renderer를 렌더링에 사용할지 읽거나 설정합니다.
---@field forceRenderingOff boolean @enabled 상태를 유지한 채 이 Renderer를 그리기에서 제외할지 정합니다.
---@field gameEntity sg.GameEntity @
---@field isVisible boolean @어떤 카메라에서든 이 Renderer가 렌더링에 필요한 상태인지 알려 줍니다.
---@field localBounds sg.Bounds @렌더링 대상의 로컬 공간 경계 상자입니다.
---@field material sg.Material @Renderer의 첫 개별 재질 인스턴스를 얻거나 지정합니다.
---@field materials sg.Material[] @Renderer의 개별 재질 인스턴스들을 Lua table로 얻습니다.
---@field name string @
---@field receiveShadows boolean @Renderer가 그림자를 받도록 설정돼 있는지 읽거나 지정합니다.
---@field shadowCastingMode sg.Rendering.ShadowCastingMode @Renderer가 그림자를 만드는 방식을 정합니다.
---@field sharedMaterial sg.Material @Renderer의 첫 공유 재질을 얻거나 지정합니다.
---@field sharedMaterials sg.Material[] @공유 재질 슬롯에 대응하는 Lua table을 얻습니다.
---@field transform sg.Transform @
sg.Renderer = class()



-- Auto Generated VGF Lua File (RenderSetting)

---@class sg.RenderSetting @RenderSetting은 현재 실행 환경의 주변광·안개·skybox 값을 읽고 변경합니다. EnvironmentService.renderSetting 으로 얻으며 직접 생성하지 않습니다.
---@field ambientLight sg.Color @현재 RenderSetting의 주변광 색상을 읽고 변경합니다.
---@field fog boolean @현재 RenderSetting의 안개 활성 여부를 읽고 변경합니다.
---@field fogColor sg.Color @현재 RenderSetting의 안개 색상을 읽고 변경합니다.
---@field fogEndDistance number @Linear 안개의 끝 거리 값을 읽고 변경합니다.
---@field fogStartDistance number @Linear 안개의 시작 거리 값을 읽고 변경합니다.
---@field name string @
sg.RenderSetting = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.RenderSetting:CastByType(type) end

-- 현재 RenderSetting의 skybox Material을 반환합니다. 설정된 재질이 없으면 nil입니다. 이름이 Get으로 시작해도 읽기만 수행하는 함수로 간주하지 않습니다.
---@return sg.Material @Material 참조 또는 nil 하나입니다. 유효한 참조를 얻은 뒤에만 필요한 Material API를 사용합니다. nil은 현재 skybox 재질이 없는 경우이며, 반환 자체를 모든 렌더링 설정의 정상 여부를 나타내는 boolean으로 해석하지 않습니다.
function sg.RenderSetting:GetSkyBox() end

-- 환경 cubemap 갱신을 요청합니다. 호출 직후 갱신된 조명이 완성되었다고 알려주는 함수가 아닙니다. Client에서 호출하면 해당 Client의 환경에 갱신을 요청하고, Server에서 호출하면 Server와 연결된 Client의 환경에 갱신을 요청합니다.
function sg.RenderSetting:RequestEnvironmentGIUpdate() end

-- skybox에 사용할 Material을 지정합니다. 현재 환경에 적용한 뒤 반사 환경과 GI 갱신을 요청합니다. Material에 필요한 Shader·Texture 입력은 별도로 준비되어 있어야 합니다.
---@param material sg.Material @지정할 Material 자산 참조입니다. nil을 명시적으로 전달하면 skybox를 비웁니다.
function sg.RenderSetting:SetSkyBox(material) end



-- Auto Generated VGF Lua File (ResourceRequest)

---@class sg.ResourceRequest @ResourceRequest는 나중에 같은 ResourceService의 Release에 전달할 요청 핸들입니다. 직접 생성하지 않습니다. 완료 콜백이 받는 Material·Sprite 등의 자산과 다르므로, 완료 자산을 Release의 request 인자로 대신 넘기지 않습니다.
sg.ResourceRequest = class()



-- Auto Generated VGF Lua File (ResourceService)

---@class sg.ResourceService @ResourceService는 키로 로딩을 요청하고 완료·진행 콜백을 전달합니다. 요청의 수명은 반환된 ResourceRequest 핸들로 관리합니다. 완료 콜백의 자산과 요청 핸들은 서로 다른 값입니다.
sg.ResourceService = class()

-- 요청을 시작하고 ResourceRequest 를 반환합니다. 반환된 핸들이 곧 성공 자산은 아닙니다. 빈 key는 요청 생성 단계에서 오류가 나므로 모든 실패를 콜백만으로 처리할 수 있다는 계약도 아닙니다.
---@param key string @비어 있지 않은 상대키
---@param complete function @완료 시 자산 한 개 또는 실패 경로의 인자 없음
---@param progress function @진행 숫자 p를 받는 함수
---@return sg.ResourceRequest @ResourceRequest 하나입니다. Lua에서는 상태 속성을 조회하지 않고, 필요한 기간 보관한 뒤 같은 ResourceService의 Release에 전달합니다.
function sg.ResourceService:LoadAsync(key,complete,progress) end

-- LoadAsync가 반환한 ResourceRequest를 전달합니다. 대기 중이면 취소를 요청하고, 해당 요청이 가진 자산 참조와 로드 참조를 해제합니다. 이미 해제된 요청이나 nil은 처리하지 않고 끝납니다.
---@param request sg.ResourceRequest @같은 ResourceService의 LoadAsync가 반환한 요청 핸들
function sg.ResourceService:Release(request) end



-- Auto Generated VGF Lua File (Rigidbody)

---@class sg.Rigidbody @Rigidbody는 물리 시뮬레이션의 위치·회전·속도와 질량, 힘·토크 입력을 다룹니다. Collider 는 충돌 형상을, Rigidbody는 물리 움직임을 맡습니다. Collider가 있다고 항상 Rigidbody가 있는 것은 아닙니다.
---@field angularVelocity sg.Vector3 @Rigidbody의 각속도를 라디안/초 단위로 읽거나 설정합니다.
---@field constraints sg.RigidbodyConstraints @물리 이동·회전에 적용된 축 제한을 읽거나 설정합니다.
---@field gameEntity sg.GameEntity @
---@field isKinematic boolean @물리 힘 대신 직접 제어하는 Kinematic 상태인지 읽거나 설정합니다.
---@field mass number @Rigidbody의 질량을 읽거나 설정합니다.
---@field name string @
---@field position sg.Vector3 @물리 객체의 현재 월드 위치를 읽거나 지정합니다.
---@field rotation sg.Quaternion @물리 객체의 현재 월드 회전을 읽거나 지정합니다.
---@field transform sg.Transform @
---@field useGravity boolean @이 Rigidbody가 중력의 영향을 받는지 읽거나 설정합니다.
---@field velocity sg.Vector3 @Rigidbody의 월드 공간 선속도를 읽거나 설정합니다.
sg.Rigidbody = class()

-- 월드 폭발 중심과 반경으로 이 Rigidbody 하나에 힘을 적용합니다.
---@param force number @지정 ForceMode에 따른 힘 크기
---@param position sg.Vector3 @폭발 중심의 월드 위치
---@param radius number @영향 반경
---@param upwardsModifier number @방향 계산용 위쪽 편향; 기본 0
---@param mode sg.ForceMode @기본 Force; 예제는 Impulse
function sg.Rigidbody:AddExplosionForce(force,position,radius,upwardsModifier,mode) end

-- 월드 폭발 중심과 반경으로 이 Rigidbody 하나에 힘을 적용합니다.
---@param force number @지정 ForceMode에 따른 힘 크기
---@param position sg.Vector3 @폭발 중심의 월드 위치
---@param radius number @영향 반경
---@param upwardsModifier number @방향 계산용 위쪽 편향; 기본 0
function sg.Rigidbody:AddExplosionForce(force,position,radius,upwardsModifier) end

-- 월드 폭발 중심과 반경으로 이 Rigidbody 하나에 힘을 적용합니다.
---@param force number @지정 ForceMode에 따른 힘 크기
---@param position sg.Vector3 @폭발 중심의 월드 위치
---@param radius number @영향 반경
function sg.Rigidbody:AddExplosionForce(force,position,radius) end

-- 월드 좌표계의 힘을 Rigidbody에 적용합니다.
---@param force sg.Vector3 @월드 축별 힘 벡터
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddForce(force,mode) end

-- 월드 좌표계의 힘을 Rigidbody에 적용합니다.
---@param force sg.Vector3 @월드 축별 힘 벡터
function sg.Rigidbody:AddForce(force) end

-- 월드 좌표계의 힘을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddForce(x,y,z,mode) end

-- 월드 좌표계의 힘을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
function sg.Rigidbody:AddForce(x,y,z) end

-- 객체 로컬 좌표계의 힘을 Rigidbody에 적용합니다.
---@param force sg.Vector3 @객체 로컬 축별 힘 벡터
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddRelativeForce(force,mode) end

-- 객체 로컬 좌표계의 힘을 Rigidbody에 적용합니다.
---@param force sg.Vector3 @객체 로컬 축별 힘 벡터
function sg.Rigidbody:AddRelativeForce(force) end

-- 객체 로컬 좌표계의 힘을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddRelativeForce(x,y,z,mode) end

-- 객체 로컬 좌표계의 힘을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
function sg.Rigidbody:AddRelativeForce(x,y,z) end

-- 객체 로컬 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param torque sg.Vector3 @객체 로컬 축별 토크 벡터
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddRelativeTorque(torque,mode) end

-- 객체 로컬 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param torque sg.Vector3 @객체 로컬 축별 토크 벡터
function sg.Rigidbody:AddRelativeTorque(torque) end

-- 객체 로컬 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddRelativeTorque(x,y,z,mode) end

-- 객체 로컬 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
function sg.Rigidbody:AddRelativeTorque(x,y,z) end

-- 월드 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param torque sg.Vector3 @월드 축별 토크 벡터
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddTorque(torque,mode) end

-- 월드 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param torque sg.Vector3 @월드 축별 토크 벡터
function sg.Rigidbody:AddTorque(torque) end

-- 월드 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
---@param mode sg.ForceMode @생략 시 sg.ForceMode.Force; 실습은 Impulse
function sg.Rigidbody:AddTorque(x,y,z,mode) end

-- 월드 좌표계의 회전 힘(토크)을 Rigidbody에 적용합니다.
---@param x number @Vector3 대신 전달하는 각 성분
---@param y number @Vector3 대신 전달하는 각 성분
---@param z number @Vector3 대신 전달하는 각 성분
function sg.Rigidbody:AddTorque(x,y,z) end

-- 다음 물리 평가 전 Rigidbody에 누적된 힘을 조사합니다.
---@return sg.Vector3 @Vector3: 다음 물리 평가 전 누적 힘입니다. 입력이 다른 ForceMode여도 반환 벡터는 ForceMode.Force 기준으로 표현됩니다.
function sg.Rigidbody:GetAccumulatedForce() end

-- 다음 물리 평가 전 Rigidbody에 누적된 토크를 조사합니다.
---@return sg.Vector3 @Vector3: 다음 물리 평가 전 누적 토크입니다. 입력이 다른 ForceMode여도 반환 벡터는 ForceMode.Force 기준으로 표현됩니다.
function sg.Rigidbody:GetAccumulatedTorque() end

-- 월드 공간의 특정 지점에서 Rigidbody의 속도를 조사합니다.
---@param worldPoint sg.Vector3 @속도를 조사할 월드 지점
---@return sg.Vector3 @Vector3: 지정한 월드 지점의 속도입니다.
function sg.Rigidbody:GetPointVelocity(worldPoint) end

-- Rigidbody의 로컬 지점으로 지정한 위치의 속도를 조사합니다.
---@param relativePoint sg.Vector3 @몸체 로컬 공간에서 속도를 조사할 위치
---@return sg.Vector3 @Vector3: 지정한 로컬 지점에 대한 속도 결과입니다.
function sg.Rigidbody:GetRelativePointVelocity(relativePoint) end

-- Rigidbody에 다음 월드 위치로의 물리 이동을 요청합니다.
---@param position sg.Vector3 @목표 월드 위치
function sg.Rigidbody:MovePosition(position) end

-- Rigidbody에 목표 Quaternion 회전으로의 물리 회전을 요청합니다.
---@param rotation sg.Quaternion @목표 월드 회전
function sg.Rigidbody:MoveRotation(rotation) end



-- Auto Generated VGF Lua File (Room)

---@class sg.Room @현재 참가 세션의 Room입니다. Script의 this.serviceApi.room 에서 얻으며, 제작 코드가 Room.new() 로 생성하는 객체가 아닙니다. Room의 매치 이벤트는 플레이어 입장·참가 대기 단계에 관한 알림입니다. 게임의 점수 계산이나 라운드 종료 이벤트로 사용하지 않습니다.
---@field elapsedTime number @현재 역할의 동기화 시계 값을 읽습니다.
---@field maxPlayerCount integer @Room의 Match 설정에 기록된 최대 인원을 읽습니다.
---@field OnFinishMatch sg.Events.EventVoid @Room의 플레이어 입장·참가 대기 매치 과정이 끝날 때 알립니다.
---@field OnStartMatch sg.Events.EventVoid @Server가 플레이어 입장 대기를 시작할 때 인자 없이 알립니다.
sg.Room = class()

-- 클라이언트 세션의 퇴장 요청을 호스트에 전달합니다. 처음 호출하면 해당 Room에 퇴장 요청 상태를 기록하고 세션 알림을 보냅니다. 같은 Room에서 다시 호출하면 알림을 반복하지 않고 반환합니다.
function sg.Room:Exit() end



-- Auto Generated VGF Lua File (ScriptObject)

---@class sg.ScriptObject @ScriptObject는 LuaScript를 실행하는 Entity입니다. 실행 중 자신의 객체는 this.scriptObject 에서 얻습니다. 직접 선언한 값과 함수가 있는 Lua 테이블 this 와 구분합니다.
---@field activeSelf boolean @객체 자신의 활성 설정값을 읽습니다.
---@field name string @
---@field parent sg.GameEntity @현재 공개 공간 부모를 읽습니다.
sg.ScriptObject = class()

-- ScriptObject 참조에 Lua 함수 하나를 전달합니다. 현재 Script의 작업은 this.scriptObject 를 receiver로 사용합니다. 함수에 전달할 추가 인수 목록은 받지 않으므로 필요한 값은 Lua의 지역 변수로 보관하고 함수에서 참조합니다.
---@param routine function @실행할 Lua 함수입니다. 함수 호출의 반환값을 전달하지 않습니다.
---@return sg.LuaAsyncHandle @LuaAsyncHandle 또는 nil · LuaAsyncHandle 은 해당 작업을 제어하는 참조입니다.
function sg.ScriptObject:AsyncCall(routine) end

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.ScriptObject:CastByType(type) end

-- ScriptObject가 현재 보유한 Lua 인스턴스 테이블을 반환합니다. LuaScript 파일을 읽거나 새 인스턴스를 만드는 메서드가 아닙니다. 반환된 테이블은 그 실행 객체의 현재 테이블이므로 독립된 복사본으로 취급하지 않습니다.
---@return table @현재 Lua table을 반환합니다. 연결된 LuaScript가 없거나 테이블 생성 전인 경우에는 nil일 수 있습니다. 메서드 자체가 생성을 시작하거나 준비될 때까지 기다리지 않습니다. 객체가 파괴될 때 이 테이블도 정리되므로 오래 보관한 참조로 종료된 객체의 작업을 이어 가지 않습니다.
function sg.ScriptObject:GetLua() end

-- Editor의 창작자 로그 채널에 문자열을 출력합니다. 메시지에는 ScriptObject 이름과 객체 문맥이 포함됩니다. 어떤 인스턴스가 해당 코드까지 실행했는지 확인할 때 사용합니다.
---@param message string @출력할 메시지 문자열입니다. 숫자 등 다른 값을 합칠 때는 문자열로 변환합니다.
function sg.ScriptObject:Log(message) end

-- ScriptObject 자신의 활성 상태를 설정합니다.
---@param active boolean @true이면 활성, false이면 비활성으로 설정합니다.
function sg.ScriptObject:SetActive(active) end

-- ScriptObject의 부모를 변경합니다.
---@param gameEntity sg.GameEntity @새 부모 참조입니다. nil의 허용 여부도 대상 타입 규칙에 따릅니다.
function sg.ScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (SecondaryCamera)

---@class sg.SecondaryCamera @SecondaryCamera는 클라이언트에서 별도 이미지를 촬영할 Camera를 제공합니다. 클라이언트 초기화 시 일반 Camera 렌더링을 끄고, 촬영 API가 단일 카메라 렌더 요청을 제출합니다. 게임 화면 카메라를 교체하거나 CameraController의 Priority를 바꾸는 타입은 아닙니다.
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

-- 카메라의 이미지를 촬영하고 비동기 결과를 받을 요청을 만듭니다.
---@param width integer @캡처 이미지의 픽셀 너비입니다. 양수이며 장치의 최대 Texture 크기 이하여야 합니다.
---@param height integer @캡처 이미지의 픽셀 높이입니다. 너비와 같은 크기 조건을 따릅니다.
---@param callback function @function(handle, state) 형태의 완료 통지 함수입니다. 세 번째 인자 위치를 생략하지 않습니다.
---@return sg.CameraCaptureHandle @이 카메라에 속한 CameraCaptureHandle을 반환합니다. 크기·카메라·렌더 환경 검사에서 실패해도 handle이 반환될 수 있으므로 반환만으로 성공을 판정하지 않습니다. 콜백의 state와 GetCapturedImage 결과를 확인합니다.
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

-- 완료된 캡처 요청에서 사용할 수 있는 Texture2D를 얻습니다.
---@param handle sg.CameraCaptureHandle @이 카메라에서 생성하고 아직 해제하지 않은 요청 handle입니다.
---@return sg.Texture2D @사용 가능한 Texture2D 또는 nil입니다. Texture2D의 수명은 캡처 요청의 해제와 카메라 제거에 연결됩니다. 결과를 보관하는 쪽에서 사용을 마치기 전에 ReleaseCapturedImage를 호출하지 않습니다.
function sg.SecondaryCamera:GetCapturedImage(handle) end

-- 이 카메라에서 만든 캡처 요청의 현재 상태를 읽습니다.
---@param handle sg.CameraCaptureHandle @이 카메라의 CaptureAsync에서 받은 요청 handle입니다.
---@return sg.CameraCaptureState @CameraCaptureState를 반환합니다. 정상 진행 중인 요청의 상태 또는 사용할 수 없는 handle에 대한 Failed입니다. 이미지 자체는 반환하지 않습니다.
function sg.SecondaryCamera:GetCaptureState(handle) end

-- 
---@param index integer @
---@return sg.Entity @
function sg.SecondaryCamera:GetChild(index) end

-- 
---@return sg.Entity[] @
function sg.SecondaryCamera:GetChildren() end

-- 카메라가 렌더 대상으로 사용하는 레이어 비트 마스크를 읽습니다.
---@return integer @현재 정수 비트 마스크입니다. 0은 선택된 레이어가 없는 경우와 Camera가 없는 경우 모두 나올 수 있으므로, 값만으로 Camera가 정상인지 판정하지 않습니다.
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

-- 캡처 요청이 소유한 렌더 자원과 결과 이미지의 사용을 끝냅니다.
---@param handle sg.CameraCaptureHandle @사용을 끝낼 이 카메라의 캡처 handle입니다.
function sg.SecondaryCamera:ReleaseCapturedImage(handle) end

-- 
---@param eulerAngles sg.Vector3 @
function sg.SecondaryCamera:Rotate(eulerAngles) end

-- 
---@param active boolean @
function sg.SecondaryCamera:SetActive(active) end

-- 카메라가 그릴 레이어 선택을 정수 비트 마스크로 지정합니다.
---@param layerMask integer @렌더 대상 레이어의 비트 마스크입니다. 단일 레이어 번호와 구분합니다.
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

---@class sg.ServerScriptObject @ServerScriptObject의 Lua lifecycle은 Server 역할에서 실행됩니다. 자신의 LuaScript 안에서는 초기화 후 this.scriptObject 로 참조를 얻습니다. Client가 호출할 대상은 __EX_VARIABLE__.serverScript() 로 Inspector에 연결합니다.
---@field activeSelf boolean @
---@field name string @
---@field parent sg.GameEntity @
sg.ServerScriptObject = class()

-- 
---@param routine function @
---@return sg.LuaAsyncHandle @
function sg.ServerScriptObject:AsyncCall(routine) end

-- 지정한 ClientScriptObject의 __CLIENT_CALL__ 함수를 Client들에 전달합니다. 한 사용자에게만 안내하려면 CallOwner 를 선택합니다.
---@param target sg.ClientScriptObject @Client 수신 함수가 선언된 실행 객체
---@param functionName string @__CLIENT_CALL__ 로 등록한 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 인자 순서의 값; 최대 8개
function sg.ServerScriptObject:CallClients(target,functionName,...) end

-- 특정 사용자에게 Client 수신 함수를 전달합니다. target 은 함수를 소유한 ClientScriptObject이고 ownerID 는 전달할 사용자 ID입니다. 두 인자의 역할이 다릅니다. 이 메서드는 객체 소유권을 새로 설정하거나 사용자의 업무 권한을 부여하지 않습니다.
---@param target sg.ClientScriptObject @__CLIENT_CALL__ 함수가 선언된 객체
---@param playerId integer @메시지를 받을 사용자 ID
---@param functionName string @Client에 등록한 함수 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 선언 순서의 값; 최대 8개
function sg.ServerScriptObject:CallOwner(target,playerId,functionName,...) end

-- receiver인 ServerScriptObject에 등록된 __SERVER_CALL__ 함수를 호출합니다. 별도 target 인자는 없습니다. ServerScriptObject의 LuaScript 안에서는 this.scriptObject 가 receiver입니다.
---@param functionName string @이 객체에 __SERVER_CALL__ 로 등록된 함수 이름
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 선언한 순서의 값; 최대 8개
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

-- receiver에 등록된 __SERVER_REQUEST__ 함수를 호출하고 호출 완료 bool을 callback으로 받습니다. ClientScriptObject.RequestServer 처럼 명시적 target을 첫 인자로 받지 않습니다.
---@param functionName string @이 객체에 __SERVER_REQUEST__ 로 등록된 함수 이름
---@param callback function @callback을 받는 호출 형식에서 전달합니다. 완료 알림이 필요할 때 전달하며, 호출 완료 boolean 하나를 받습니다.
---@param ... any @수신 함수에 선언된 인자를 그 선언에 맞춰 모두 전달합니다. 인자 없는 선언에는 추가 값을 전달하지 않습니다. 수신 함수로 보낼 값; 최대 8개
function sg.ServerScriptObject:RequestServer(functionName,callback,...) end

-- 
---@param active boolean @
function sg.ServerScriptObject:SetActive(active) end

-- 
---@param gameEntity sg.GameEntity @
function sg.ServerScriptObject:SetParent(gameEntity) end



-- Auto Generated VGF Lua File (Service)

---@class sg.Service @Service는 현재 Room이 제공하는 구체 서비스의 공통 기반 타입입니다. 생성 메뉴로 배치하는 Entity나 위치를 가진 GameEntity가 아니며, Lua에서 Service.New()로 만드는 객체도 아닙니다. 게임 기능을 사용할 때에는 현재 실행 문맥의 ServiceApi에서 목적에 맞는 구체 서비스를 얻습니다.
sg.Service = class()



-- Auto Generated VGF Lua File (ServiceApi)

---@class sg.ServiceApi @ServiceApi는 역할에 맞는 ScriptObject 초기화 뒤 this.serviceApi 로 제공됩니다. 현재 Room이나 Game의 기능에 접근할 때 사용합니다. Service를 새로 만드는 생성자나 Scene에 배치할 객체가 아닙니다.
---@field bubblyzService sg.BubblyzService @현재 Room의 BubblyzService 참조를 읽습니다.
---@field cameraService sg.CameraService @현재 Game의 CameraService 참조를 읽습니다.
---@field characterUIService sg.CharacterUIService @현재 Game의 CharacterUIService 참조를 읽습니다.
---@field chatService sg.ChatService @현재 Room의 ChatService 참조를 읽습니다.
---@field dataStoreService sg.DataStoreService @현재 Room의 DataStoreService 참조를 읽습니다.
---@field dataTableService sg.DataTableService @현재 Game의 DataTableService 참조를 읽습니다.
---@field environmentService sg.EnvironmentService @현재 Game의 EnvironmentService 참조를 읽습니다.
---@field inGameProductsService sg.InGameProductsService @현재 Room의 InGameProductsService 참조를 읽습니다.
---@field inputService sg.InputService @현재 Game의 InputService 참조를 읽습니다.
---@field interactPromptService sg.InteractPromptService @현재 Game의 InteractPromptService 참조를 읽습니다.
---@field leaderboardService sg.LeaderboardService @현재 Room의 LeaderboardService 참조를 읽습니다.
---@field localizationService sg.LocalizationService @현재 Room의 LocalizationService 참조를 읽습니다.
---@field logService sg.LogService @현재 Room의 LogService 참조를 읽습니다.
---@field physicsService sg.PhysicsService @현재 Game의 PhysicsService 참조를 읽습니다.
---@field platformService sg.PlatformService @현재 Room의 PlatformService 참조를 읽습니다.
---@field playerService sg.PlayerService @현재 Room의 PlayerService 참조를 읽습니다.
---@field resourceService sg.ResourceService @현재 Room의 ResourceService 참조를 읽습니다.
---@field room sg.Room @현재 Room의 Room 참조를 읽습니다.
---@field soundService sg.SoundService @현재 Room의 SoundService 참조를 읽습니다.
---@field uiService sg.UIService @현재 Game의 UIService 참조를 읽습니다.
---@field world sg.World @현재 ScriptObject 실행 context의 World 참조를 읽습니다.
sg.ServiceApi = class()



-- Auto Generated VGF Lua File (Shape)

---@class sg.Shape @기본 도형의 외형을 스크립트에서 바꿀 때 사용합니다. 색, 타일링, 금속성, 매끄러움, 발광 세기는 이 타입의 직접 속성입니다. 도형 생성과 Cube·Sphere 같은 종류 선택은 Shape Guide 에서 다룹니다. 아래 재질 API로 도형 종류나 Collider를 바꾸지는 않습니다.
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
---@field color sg.Color @Shape 표면의 기본색을 읽거나 바꿉니다.
---@field emissionPower number @Shape 재질의 발광 세기 값을 읽거나 바꿉니다.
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
---@field metallic number @Shape 재질의 금속성 값을 읽거나 바꿉니다.
---@field name string @
---@field offset sg.Vector2 @Shape 표면 텍스처의 UV 오프셋을 읽거나 바꿉니다.
---@field parent sg.GameEntity @
---@field position sg.Vector3 @
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field scale sg.Vector3 @
---@field smoothness number @Shape 재질의 매끄러움 값을 읽거나 바꿉니다.
---@field tags string[] @
---@field tiling sg.Vector2 @Shape 표면 텍스처의 타일링 값을 읽거나 바꿉니다.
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

-- 등록된 Texture2D를 Shape의 기본 텍스처에 연결합니다.
---@param texture sg.Texture2D @유효한 실행 등록 ID가 있는 실제 텍스처 참조입니다.
---@return boolean @반환 타입: boolean.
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

---@class sg.SkinnedMeshRenderer @SkinnedMeshRenderer는 뼈 등의 변형을 사용하는 Mesh를 표시하는 Renderer 타입입니다. 공개 Lua 표면은 Renderer의 표시·그림자·재질 계약을 상속하며 이 타입만의 직접 공개 멤버는 없습니다.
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

---@class sg.SoundService @SoundService는 게임의 효과음과 BGM을 재생합니다. ScriptObject에 AudioSource Component를 붙여 조작하는 방식과 별개의 서비스이며, 이 참조를 얻기만 해서는 소리가 나지 않습니다. AudioClip 을 준비하고 실제 재생 함수를 호출해야 합니다.
sg.SoundService = class()

-- ID에 맞는 채널을 찾고 해당 오디오 소스가 재생 중인지 확인합니다. ID가 있었다는 사실만 확인하는 함수가 아니며, 없는 ID나 이미 정리된 채널도 false입니다.
---@param id integer @상태를 확인할 PlayBgm의 정수 ID입니다.
---@return boolean @boolean 하나입니다. Client에서 해당 채널의 소스가 재생 중이면 true, 없거나 재생 중이 아니면 false입니다. Server에서 거부된 호출은 반환값이 없으므로 개별 Client 재생 종료 판정에 사용하지 않습니다.
function sg.SoundService:IsBgmPlaying(id) end

-- 위치에 따른 감쇠를 사용하지 않는 2D 효과음을 요청합니다. Client는 로컬 재생을 시도하고, Server는 등록된 클립의 자산 ID와 재생 요청 ID를 클라이언트로 전달합니다. Server와 Client의 ID 관리 영역은 별개입니다.
---@param clip sg.AudioClip @Inspector에 연결한 오디오 클립 참조입니다.
---@param volume number @기본 1. 0 이하는 1로 바꾼 뒤 0 ~ 1 범위로 제한합니다. 0은 무음 요청이 아닙니다.
---@param pitch number @기본 1. 0은 1로 처리합니다. 실습은 1을 사용합니다.
---@param loop boolean @기본 false. true이면 명시적인 중지를 준비합니다.
---@return integer @정수 형태의 재생 요청 ID 하나입니다. Stop 에 전달합니다.
function sg.SoundService:Play(clip,volume,pitch,loop) end

-- 위치에 따른 감쇠를 사용하지 않는 2D 효과음을 요청합니다. Client는 로컬 재생을 시도하고, Server는 등록된 클립의 자산 ID와 재생 요청 ID를 클라이언트로 전달합니다. Server와 Client의 ID 관리 영역은 별개입니다.
---@param clip sg.AudioClip @Inspector에 연결한 오디오 클립 참조입니다.
---@param volume number @기본 1. 0 이하는 1로 바꾼 뒤 0 ~ 1 범위로 제한합니다. 0은 무음 요청이 아닙니다.
---@param pitch number @기본 1. 0은 1로 처리합니다. 실습은 1을 사용합니다.
---@return integer @정수 형태의 재생 요청 ID 하나입니다. Stop 에 전달합니다.
function sg.SoundService:Play(clip,volume,pitch) end

-- 위치에 따른 감쇠를 사용하지 않는 2D 효과음을 요청합니다. Client는 로컬 재생을 시도하고, Server는 등록된 클립의 자산 ID와 재생 요청 ID를 클라이언트로 전달합니다. Server와 Client의 ID 관리 영역은 별개입니다.
---@param clip sg.AudioClip @Inspector에 연결한 오디오 클립 참조입니다.
---@param volume number @기본 1. 0 이하는 1로 바꾼 뒤 0 ~ 1 범위로 제한합니다. 0은 무음 요청이 아닙니다.
---@return integer @정수 형태의 재생 요청 ID 하나입니다. Stop 에 전달합니다.
function sg.SoundService:Play(clip,volume) end

-- 위치에 따른 감쇠를 사용하지 않는 2D 효과음을 요청합니다. Client는 로컬 재생을 시도하고, Server는 등록된 클립의 자산 ID와 재생 요청 ID를 클라이언트로 전달합니다. Server와 Client의 ID 관리 영역은 별개입니다.
---@param clip sg.AudioClip @Inspector에 연결한 오디오 클립 참조입니다.
---@return integer @정수 형태의 재생 요청 ID 하나입니다. Stop 에 전달합니다.
function sg.SoundService:Play(clip) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@param volume number @기본 1. 0 이하는 1로 치환한 뒤 0 ~ 1로 제한합니다. 0은 무음 요청이 아닙니다.
---@param minDistance number @기본 1. 0 이하는 1로 처리합니다. 가까운 거리의 음량 기준입니다.
---@param maxDistance number @기본 25. 0 이하는 25로 처리합니다. 현재 Linear 모드의 음량이 0에 도달하는 거리입니다.
---@param pitch number @기본 1. 0은 1로 처리합니다.
---@param loop boolean @기본 false. true이면 명시적인 중지를 준비합니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance,pitch,loop) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@param volume number @기본 1. 0 이하는 1로 치환한 뒤 0 ~ 1로 제한합니다. 0은 무음 요청이 아닙니다.
---@param minDistance number @기본 1. 0 이하는 1로 처리합니다. 가까운 거리의 음량 기준입니다.
---@param maxDistance number @기본 25. 0 이하는 25로 처리합니다. 현재 Linear 모드의 음량이 0에 도달하는 거리입니다.
---@param pitch number @기본 1. 0은 1로 처리합니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance,pitch) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@param volume number @기본 1. 0 이하는 1로 치환한 뒤 0 ~ 1로 제한합니다. 0은 무음 요청이 아닙니다.
---@param minDistance number @기본 1. 0 이하는 1로 처리합니다. 가까운 거리의 음량 기준입니다.
---@param maxDistance number @기본 25. 0 이하는 25로 처리합니다. 현재 Linear 모드의 음량이 0에 도달하는 거리입니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance,maxDistance) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@param volume number @기본 1. 0 이하는 1로 치환한 뒤 0 ~ 1로 제한합니다. 0은 무음 요청이 아닙니다.
---@param minDistance number @기본 1. 0 이하는 1로 처리합니다. 가까운 거리의 음량 기준입니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position,volume,minDistance) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@param volume number @기본 1. 0 이하는 1로 치환한 뒤 0 ~ 1로 제한합니다. 0은 무음 요청이 아닙니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position,volume) end

-- 클립을 지정한 월드 좌표에서 3D 효과음으로 재생 요청합니다. 위치와 무관한 2D 재생은 Play 를 사용합니다. 이 함수는 호출 시 전달한 위치에 소리를 두며, 이후 ScriptObject나 다른 객체가 움직여도 그 객체를 따라가도록 연결하지 않습니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param position sg.Vector3 @소리를 둘 월드 좌표입니다.
---@return integer @정수 형태의 효과음 재생 요청 ID입니다. 같은 역할에서 Stop 에 전달해 중지합니다. Client 내부 재생 채널 확보가 실패하더라도 공개 ID는 양수일 수 있으므로 청취 성공 boolean처럼 사용하지 않습니다.
function sg.SoundService:PlayAtPosition(clip,position) end

-- BGM을 재생하고, 이후 중지나 재생 상태 확인에 사용할 ID를 반환합니다. 같은 클립을 다시 재생해도 별도의 ID가 반환될 수 있으므로 필요한 ID를 보관합니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param volume number @기본값은 1입니다.
---@param loop boolean @기본값은 true입니다.
---@param fadeOutTime number @기본값은 0입니다. 중지할 때 사용할 감쇠 시간입니다.
---@return integer @정수 BGM ID입니다. 유효한 AudioClip을 재생할 수 없거나 Client 채널을 얻지 못하면 -1을 반환합니다.
function sg.SoundService:PlayBgm(clip,volume,loop,fadeOutTime) end

-- BGM을 재생하고, 이후 중지나 재생 상태 확인에 사용할 ID를 반환합니다. 같은 클립을 다시 재생해도 별도의 ID가 반환될 수 있으므로 필요한 ID를 보관합니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param volume number @기본값은 1입니다.
---@param loop boolean @기본값은 true입니다.
---@return integer @정수 BGM ID입니다. 유효한 AudioClip을 재생할 수 없거나 Client 채널을 얻지 못하면 -1을 반환합니다.
function sg.SoundService:PlayBgm(clip,volume,loop) end

-- BGM을 재생하고, 이후 중지나 재생 상태 확인에 사용할 ID를 반환합니다. 같은 클립을 다시 재생해도 별도의 ID가 반환될 수 있으므로 필요한 ID를 보관합니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@param volume number @기본값은 1입니다.
---@return integer @정수 BGM ID입니다. 유효한 AudioClip을 재생할 수 없거나 Client 채널을 얻지 못하면 -1을 반환합니다.
function sg.SoundService:PlayBgm(clip,volume) end

-- BGM을 재생하고, 이후 중지나 재생 상태 확인에 사용할 ID를 반환합니다. 같은 클립을 다시 재생해도 별도의 ID가 반환될 수 있으므로 필요한 ID를 보관합니다.
---@param clip sg.AudioClip @Inspector에 연결한 유효한 클립 참조입니다.
---@return integer @정수 BGM ID입니다. 유효한 AudioClip을 재생할 수 없거나 Client 채널을 얻지 못하면 -1을 반환합니다.
function sg.SoundService:PlayBgm(clip) end

-- Play 또는 PlayAtPosition의 효과음 ID 한 개를 중지합니다. 같은 클립을 여러 번 재생했다면 다른 ID는 계속될 수 있습니다. BGM의 중지는 StopBgm 계열을 사용합니다.
---@param index integer @같은 역할의 Play 계열에서 보관한 정수 ID입니다.
---@param fadeOutTime number @기본 0초. 양수이면 해당 시간 동안 감쇠합니다. 0 이하는 즉시 중지합니다.
function sg.SoundService:Stop(index,fadeOutTime) end

-- Play 또는 PlayAtPosition의 효과음 ID 한 개를 중지합니다. 같은 클립을 여러 번 재생했다면 다른 ID는 계속될 수 있습니다. BGM의 중지는 StopBgm 계열을 사용합니다.
---@param index integer @같은 역할의 Play 계열에서 보관한 정수 ID입니다.
function sg.SoundService:Stop(index) end

-- 현재 Client의 효과음 재생 슬롯을 모두 즉시 정리합니다. 어떤 Script가 시작했는지에 따라 걸러주지 않으므로, 자신의 효과음 한 번만 중지할 때는 저장한 ID로 Stop을 호출합니다.
function sg.SoundService:StopAll() end

-- Client에서는 활성 BGM 채널을 순회하며 각 재생에 저장된 감쇠 시간으로 중지합니다. 모든 채널이 즉시 조용해지는 단일 강제 중지로 해석하지 않습니다. Server 호출은 클라이언트로 전체 BGM 중지 요청을 보냅니다.
function sg.SoundService:StopAllBgm() end

-- 같은 AudioClip 참조로 재생 중인 효과음들을 한 번에 중지합니다. 같은 클립을 여러 번 Play했거나 다른 Script가 같은 클립을 사용했다면 그 재생도 대상이 될 수 있습니다. 클립 이름 문자열이나 재생 ID를 넘기는 함수가 아닙니다.
---@param clip sg.AudioClip @중지할 효과음들이 사용하는 실제 클립 참조입니다.
function sg.SoundService:StopAllOfClip(clip) end

-- Client에서는 해당 ID의 채널을 찾아 중지합니다. ID에 맞는 채널이 없으면 중지할 대상이 없습니다. 감쇠 시간은 PlayBgm의 fadeOutTime을 따르며 StopBgm에는 별도 시간 인자가 없습니다.
---@param id integer @PlayBgm에서 받은 정수 ID입니다. 감쇠 시간은 여기서 새로 전달하지 않습니다.
function sg.SoundService:StopBgm(id) end



-- Auto Generated VGF Lua File (SphereCollider)

---@class sg.SphereCollider @SphereCollider는 구 모양의 충돌 형상입니다. 방향에 따른 모서리 차이가 필요 없는 공·둥근 범위에 사용합니다. Collider는 보이는 Mesh를 만들지 않으며 Rigidbody의 힘·질량 설정과 구분합니다.
---@field attachedRigidbody sg.Rigidbody @
---@field bounds sg.Bounds @
---@field center sg.Vector3 @객체 로컬 공간에서 구의 중심을 정합니다.
---@field enabled boolean @
---@field gameEntity sg.GameEntity @
---@field isTrigger boolean @
---@field material sg.PhysicMaterial @
---@field name string @
---@field radius number @로컬 공간에서 구의 반지름을 정합니다.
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

---@class sg.Sprite @이미지 중 Sprite가 사용하는 영역과 피벗, 픽셀 배율, 현재 텍스처와 mesh 정보를 읽습니다. Sprite 참조를 얻는 것과 UI에 표시하는 것은 별도 작업입니다. 원본 이미지 영역 rect, 현재 텍스처 영역 textureRect, 화면의 RectTransform 크기를 구분합니다.
---@field associatedAlphaSplitTexture sg.Texture2D @분리 알파 텍스처 조회 경로와 현재 반환 제약을 확인합니다.
---@field border sg.Vector4 @Sprite의 왼쪽·아래·오른쪽·위 테두리 크기를 읽습니다.
---@field bounds sg.Bounds @Sprite의 중심과 반확장 크기로 표현된 범위를 월드 단위로 읽습니다.
---@field packed boolean @Sprite가 현재 아틀라스에 패킹돼 있는지 읽습니다.
---@field packingMode sg.SpritePackingMode @아틀라스에 패킹된 Sprite의 패킹 방식을 읽습니다.
---@field packingRotation sg.SpritePackingRotation @아틀라스에 패킹된 Sprite의 회전 정보를 읽습니다.
---@field pivot sg.Vector2 @Sprite 영역 안의 피벗 위치를 픽셀 단위로 읽습니다.
---@field pixelsPerUnit number @월드 단위 한 칸에 대응하는 Sprite 픽셀 수를 읽습니다.
---@field rect sg.Rect @원본 이미지에서 이 Sprite가 차지하는 영역을 픽셀 단위로 읽습니다.
---@field spriteAtlasTextureScale number @이 Sprite가 사용하는 Variant SpriteAtlas 텍스처의 배율을 읽습니다.
---@field texture sg.Texture2D @현재 Sprite가 사용하는 텍스처 참조를 읽습니다.
---@field textureRect sg.Rect @Sprite가 현재 사용 중인 텍스처 안의 영역을 읽습니다.
---@field textureRectOffset sg.Vector2 @현재 텍스처 영역이 원래 Sprite 범위에서 얼마나 이동했는지 읽습니다.
---@field triangles integer[] @Sprite mesh 삼각형의 정점 인덱스 배열 복사본을 읽습니다.
---@field uv sg.Vector2[] @Sprite mesh의 기본 텍스처 좌표 배열을 읽습니다.
---@field vertices sg.Vector2[] @Sprite mesh 정점 배열의 복사본을 Lua table로 읽습니다.
sg.Sprite = class()



-- Auto Generated VGF Lua File (SystemUIProvider)

---@class sg.SystemUIProvider @SystemUIProvider는 월드 객체가 시스템 UI 또는 제작자가 지정한 UI를 선택해 생성할 때 사용하는 공통 기반입니다. 이름에 UI가 들어가지만 UIEntity가 아니라 WorldEntity 계열이며, 생성된 화면 UI는 별도의 UIEntity입니다. 표시 여부와 수명은 구체 제공 객체가 관리합니다.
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
---@field OnUIInstantiated sg.Events.UIEntityEvent @생성된 UI 참조를 읽기 전용 이벤트로 구독합니다.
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

---@class sg.TextMeshPro @WorldObject에 붙여 월드 공간의 글자를 표시하는 3D 텍스트 컴포넌트입니다. Add Component의 Mesh → TextMeshPro - Text로 추가하고 같은 WorldObject에서 GetComponentByType(typeof(sg.TextMeshPro))로 얻습니다. 조회 결과는 boolean 다음 컴포넌트입니다. Canvas용 TextMeshProUGUI 와 다른 타입입니다.
---@field color sg.Color @
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @
---@field transform sg.Transform @
sg.TextMeshPro = class()

-- 활성 3D 텍스트의 메시를 일반 갱신 시점보다 먼저 다시 생성합니다. 현재 공개 Lua 함수는 인자를 받지 않으므로 이 문서에 없는 ignoreActiveState·forceTextReparsing bool을 전달하지 않습니다. 기본 실행 경로는 아직 초기화되지 않았거나 비활성인 객체, Font가 없는 객체에서 메시 갱신을 수행하지 않습니다.
function sg.TextMeshPro:ForceMeshUpdate() end



-- Auto Generated VGF Lua File (TextMeshProUGUI)

---@class sg.TextMeshProUGUI @Canvas 안에서 텍스트를 표시하는 컴포넌트입니다. UI Text 메뉴로 만들고 component.text 노출 필드에 연결합니다. 문구·색은 기반 TMP_Text의 text · color 를 사용합니다.
---@field autoSizeTextContainer boolean @텍스트 컨테이너를 권장 크기에 맞추는 설정을 읽거나 변경합니다.
---@field color sg.Color @
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @
---@field transform sg.Transform @
sg.TextMeshProUGUI = class()



-- Auto Generated VGF Lua File (Texture)

---@class sg.Texture @Texture의 크기·형식·읽기 상태·필터를 조회하는 공통 리소스 타입입니다.
---@field dimension sg.Rendering.TextureDimension @Texture가 2D·Cube·3D 등 어느 차원 형식인지 읽습니다.
---@field filterMode sg.FilterMode @Texture의 필터링 모드를 읽습니다.
---@field graphicsFormat sg.Rendering.GraphicsFormat @현재 Texture의 그래픽 데이터 형식을 읽습니다.
---@field height integer @현재 Texture의 세로 크기를 픽셀 단위로 읽습니다.
---@field isDataSRGB boolean @Texture 픽셀 데이터가 sRGB 색 공간인지 읽습니다.
---@field isReadable boolean @Texture의 픽셀 데이터를 CPU에서 읽을 수 있는 상태인지 확인합니다.
---@field mipmapCount integer @기본 레벨을 포함한 mipmap 레벨의 개수를 읽습니다.
---@field texelSize sg.Vector2 @
---@field width integer @현재 Texture의 가로 크기를 픽셀 단위로 읽습니다.
---@field wrapMode sg.TextureWrapMode @Texture의 U축 좌표 반복 모드를 읽습니다.
---@field wrapModeU sg.TextureWrapMode @U축 좌표가 기본 범위를 벗어날 때 적용되는 반복 모드를 읽습니다.
---@field wrapModeV sg.TextureWrapMode @V축 좌표가 기본 범위를 벗어날 때 적용되는 반복 모드를 읽습니다.
---@field wrapModeW sg.TextureWrapMode @W축에 적용되는 반복 모드를 읽습니다.
sg.Texture = class()



-- Auto Generated VGF Lua File (Texture2D)

---@class sg.Texture2D @2D Texture의 형식을 확인하고 CPU 픽셀 또는 원시 바이트를 읽는 리소스 타입입니다.
---@field dimension sg.Rendering.TextureDimension @
---@field filterMode sg.FilterMode @
---@field format sg.TextureFormat @Texture2D의 저장 데이터 형식을 읽습니다.
---@field graphicsFormat sg.Rendering.GraphicsFormat @
---@field height integer @
---@field isDataSRGB boolean @
---@field isReadable boolean @
---@field mipmapCount integer @
---@field mipmapLimitGroup string @Texture2D에 연결된 mipmap 제한 그룹의 이름을 읽습니다.
---@field texelSize sg.Vector2 @
---@field width integer @
---@field wrapMode sg.TextureWrapMode @
---@field wrapModeU sg.TextureWrapMode @
---@field wrapModeV sg.TextureWrapMode @
---@field wrapModeW sg.TextureWrapMode @
sg.Texture2D = class()

-- 지정한 정수 픽셀 좌표의 색을 읽습니다.
---@param x integer @해당 레벨의 가로 픽셀 좌표. 처음에는 0을 사용합니다.
---@param y integer @해당 레벨의 세로 픽셀 좌표. 처음에는 0을 사용합니다.
---@return sg.Color @Color 한 개입니다. 실패를 투명한 검정색 등 특정 색으로 대신한다는 보장은 없습니다.
function sg.Texture2D:GetPixel(x,y) end

-- 지정한 정수 픽셀 좌표의 색을 읽습니다.
---@param x integer @해당 레벨의 가로 픽셀 좌표. 처음에는 0을 사용합니다.
---@param y integer @해당 레벨의 세로 픽셀 좌표. 처음에는 0을 사용합니다.
---@param mipLevel integer @0부터 mipmapCount - 1까지의 레벨 번호. 생략 시 0.
---@return sg.Color @Color 한 개입니다. 실패를 투명한 검정색 등 특정 색으로 대신한다는 보장은 없습니다.
function sg.Texture2D:GetPixel(x,y,mipLevel) end

-- 정규화 좌표에서 주위 네 픽셀을 보간한 색을 읽습니다.
---@param u number @정규화된 가로 좌표. 기본 비교는 0 ~ 1 안에서 합니다.
---@param v number @정규화된 세로 좌표. 0은 아래쪽입니다.
---@return sg.Color @보간된 Color 한 개입니다. 원본의 단일 픽셀 색과 같아야 하는 값은 아닙니다.
function sg.Texture2D:GetPixelBilinear(u,v) end

-- 정규화 좌표에서 주위 네 픽셀을 보간한 색을 읽습니다.
---@param u number @정규화된 가로 좌표. 기본 비교는 0 ~ 1 안에서 합니다.
---@param v number @정규화된 세로 좌표. 0은 아래쪽입니다.
---@param mipLevel integer @읽을 mipmap 레벨. 생략 시 0.
---@return sg.Color @보간된 Color 한 개입니다. 원본의 단일 픽셀 색과 같아야 하는 값은 아닙니다.
function sg.Texture2D:GetPixelBilinear(u,v,mipLevel) end

-- 한 mipmap 레벨 전체 또는 사각형 영역의 색을 새 Lua table로 읽습니다.
---@param x integer @영역 조회 오버로드에서 필수입니다. 해당 레벨의 왼쪽 아래 시작 좌표.
---@param y integer @영역 조회 오버로드에서 필수입니다. 해당 레벨의 왼쪽 아래 시작 좌표.
---@param blockWidth integer @영역 조회 오버로드에서 필수입니다. 가져올 사각형의 폭·높이. 레벨 크기 안의 영역을 사용합니다.
---@param blockHeight integer @영역 조회 오버로드에서 필수입니다. 가져올 사각형의 폭·높이. 레벨 크기 안의 영역을 사용합니다.
---@param mipLevel integer @레벨 번호. 생략 시 0이며 전체 조회도 지원합니다.
---@return sg.Color[] @Color를 담은 새 1-based Lua table입니다. 전체 조회는 해당 mip 크기만큼, 영역 조회는 blockWidth×blockHeight개를 기대합니다. 실패를 빈 table의 정상 결과로 처리하지 않습니다.
function sg.Texture2D:GetPixels(x,y,blockWidth,blockHeight,mipLevel) end

-- 한 mipmap 레벨 전체 또는 사각형 영역의 색을 새 Lua table로 읽습니다.
---@param x integer @영역 조회 오버로드에서 필수입니다. 해당 레벨의 왼쪽 아래 시작 좌표.
---@param y integer @영역 조회 오버로드에서 필수입니다. 해당 레벨의 왼쪽 아래 시작 좌표.
---@param blockWidth integer @영역 조회 오버로드에서 필수입니다. 가져올 사각형의 폭·높이. 레벨 크기 안의 영역을 사용합니다.
---@param blockHeight integer @영역 조회 오버로드에서 필수입니다. 가져올 사각형의 폭·높이. 레벨 크기 안의 영역을 사용합니다.
---@return sg.Color[] @Color를 담은 새 1-based Lua table입니다. 전체 조회는 해당 mip 크기만큼, 영역 조회는 blockWidth×blockHeight개를 기대합니다. 실패를 빈 table의 정상 결과로 처리하지 않습니다.
function sg.Texture2D:GetPixels(x,y,blockWidth,blockHeight) end

-- 한 mipmap 레벨 전체 또는 사각형 영역의 색을 새 Lua table로 읽습니다.
---@param mipLevel integer @레벨 번호. 생략 시 0이며 전체 조회도 지원합니다.
---@return sg.Color[] @Color를 담은 새 1-based Lua table입니다. 전체 조회는 해당 mip 크기만큼, 영역 조회는 blockWidth×blockHeight개를 기대합니다. 실패를 빈 table의 정상 결과로 처리하지 않습니다.
function sg.Texture2D:GetPixels(mipLevel) end

-- 한 mipmap 레벨 전체 또는 사각형 영역의 색을 새 Lua table로 읽습니다.
---@return sg.Color[] @Color를 담은 새 1-based Lua table입니다. 전체 조회는 해당 mip 크기만큼, 영역 조회는 blockWidth×blockHeight개를 기대합니다. 실패를 빈 table의 정상 결과로 처리하지 않습니다.
function sg.Texture2D:GetPixels() end

-- Texture의 CPU 원시 데이터를 바이트 값의 새 Lua table로 복사해 읽습니다.
---@return integer[] @바이트 값(0 ~ 255)을 담은 새 1-based Lua table입니다. 기본 레벨부터 mipmap 데이터를 포함한 원시 내용이며 크기는 format·mipmap 구성에 따라 달라집니다.
function sg.Texture2D:GetRawTextureData() end



-- Auto Generated VGF Lua File (Time)

---@class sg.Time @시간 값을 sg.Time.deltaTime 처럼 직접 읽습니다. ServiceApi에서 가져오거나 Time.new() 로 만드는 객체가 아닙니다. 예제의 sg. 접두사를 유지해 이 문서에 해당하는 공개 표면을 사용합니다.
---@field captureDeltaTime number @캡처 시간 간격을 읽습니다.
---@field captureFramerate integer @캡처 프레임률 설정을 읽습니다.
---@field deltaTime number @현재 프레임의 배율 적용 시간 간격을 읽습니다.
---@field fixedDeltaTime number @고정 시간 간격을 읽습니다.
---@field fixedTime number @fixedTime의 시간 기준과 읽기를 설명합니다.
---@field fixedTimeAsDouble number @fixedTimeAsDouble의 시간 기준과 읽기를 설명합니다.
---@field fixedUnscaledDeltaTime number @fixedUnscaledDeltaTime의 시간 기준과 읽기를 설명합니다.
---@field fixedUnscaledTime number @fixedUnscaledTime의 시간 기준과 읽기를 설명합니다.
---@field fixedUnscaledTimeAsDouble number @fixedUnscaledTimeAsDouble의 시간 기준과 읽기를 설명합니다.
---@field frameCount integer @현재 실행 환경에서 누적된 프레임 번호를 읽습니다.
---@field inFixedTimeStep boolean @inFixedTimeStep의 읽기 계약과 시간 기준을 설명합니다.
---@field maximumDeltaTime number @프레임 시간 간격의 최대값을 읽습니다.
---@field maximumParticleDeltaTime number @파티클 업데이트 간격의 최대값을 읽습니다.
---@field realtimeSinceStartup number @시간 배율과 별개인 앱 시작 기준 실제 경과 시간을 읽습니다.
---@field realtimeSinceStartupAsDouble number @실제 경과 시간을 더 높은 정밀도로 읽습니다.
---@field renderedFrameCount integer @
---@field smoothDeltaTime number @smoothDeltaTime의 읽기 계약과 시간 기준을 설명합니다.
---@field time number @현재 프레임의 앱 시작 기준 게임 시간을 읽습니다.
---@field timeAsDouble number @현재 프레임의 게임 시간을 더 높은 정밀도로 읽습니다.
---@field timeScale number @현재 시간 진행 배율을 읽습니다.
---@field timeSinceLevelLoad number @timeSinceLevelLoad의 읽기 계약과 시간 기준을 설명합니다.
---@field timeSinceLevelLoadAsDouble number @timeSinceLevelLoadAsDouble의 읽기 계약과 시간 기준을 설명합니다.
---@field unscaledDeltaTime number @시간 배율을 제외한 프레임 간격을 읽습니다.
---@field unscaledTime number @unscaledTime의 시간 기준과 읽기를 설명합니다.
---@field unscaledTimeAsDouble number @unscaledTimeAsDouble의 시간 기준과 읽기를 설명합니다.
sg.Time = class()



-- Auto Generated VGF Lua File (TMP_Text)

---@class sg.TMP_Text @텍스트의 문구와 색을 바꿀 때 사용합니다. 화면의 위치와 사각형 크기는 같은 UI 객체의 RectTransform 에서 다룹니다. Lua에서 이 타입을 생성자로 호출하여 화면 Text를 만드는 방식은 제공하지 않습니다. Editor에서 Text를 생성한 후 컴포넌트 참조를 연결합니다.
---@field color sg.Color @텍스트 컴포넌트의 글자색과 알파 값을 읽고 바꿉니다.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field text string @텍스트 컴포넌트의 현재 문구를 읽고 바꿉니다.
---@field transform sg.Transform @
sg.TMP_Text = class()



-- Auto Generated VGF Lua File (TrailRenderer)

---@class sg.TrailRenderer @TrailRenderer는 객체가 이동한 자리에 궤적을 누적하고 time에 따라 점을 제거합니다. 원하는 점을 직접 지정하는 LineRenderer와 다릅니다.
---@field bounds sg.Bounds @
---@field enabled boolean @
---@field endColor sg.Color @궤적의 끝 부분 색을 읽거나 지정합니다.
---@field endWidth number @궤적의 끝 폭을 읽거나 지정합니다.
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
---@field startColor sg.Color @궤적이 생성되는 시작 부분 색을 읽거나 지정합니다.
---@field startWidth number @궤적 생성 지점 폭을 읽거나 지정합니다.
---@field time number @궤적의 점이 사라지기까지 유지되는 시간을 읽거나 지정합니다.
---@field transform sg.Transform @
---@field widthMultiplier number @폭 곡선에 곱하는 전체 배율을 읽거나 지정합니다.
sg.TrailRenderer = class()

-- 현재 누적된 궤적 점을 모두 제거합니다. 객체를 파괴하거나 앞으로 새 점이 생기는 것을 영구히 막는 함수가 아닙니다. time 값을 바꾸는 일과 기존 점을 즉시 지우는 일을 구분합니다.
function sg.TrailRenderer:Clear() end



-- Auto Generated VGF Lua File (Transform)

---@class sg.Transform @창작 객체의 공간 변환을 다루는 컴포넌트 참조입니다. Component.transform 에서 같은 객체의 Transform을 얻을 수 있습니다. 아래 예제는 실제 WorldObject에 붙인 BoxCollider를 입력으로 사용합니다. Transform 타입 자체를 새로 생성하지 않습니다.
---@field eulerAngles sg.Vector3 @월드 회전을 도 단위 Euler 각으로 읽거나 지정합니다.
---@field forward sg.Vector3 @객체의 앞쪽 축을 월드 방향으로 읽거나 맞춥니다.
---@field gameEntity sg.GameEntity @Transform에 연결된 창작 객체 참조를 얻습니다.
---@field localEulerAngles sg.Vector3 @부모 기준 회전을 도 단위 Euler 각으로 읽거나 지정합니다.
---@field localPosition sg.Vector3 @부모 Transform을 기준으로 위치를 읽거나 지정합니다.
---@field localRotation sg.Quaternion @부모 기준 회전을 Quaternion으로 읽거나 지정합니다.
---@field localScale sg.Vector3 @부모 기준 배율을 읽거나 지정합니다.
---@field lossyScale sg.Vector3 @계층을 반영한 월드 배율을 읽습니다.
---@field name string @Transform이 붙은 객체의 이름을 읽습니다.
---@field position sg.Vector3 @Transform의 월드 위치를 읽거나 지정합니다.
---@field right sg.Vector3 @객체의 오른쪽 축을 월드 방향으로 읽거나 맞춥니다.
---@field rotation sg.Quaternion @월드 회전을 Quaternion 값으로 읽거나 지정합니다.
---@field transform sg.Transform @
---@field up sg.Vector3 @객체의 위쪽 축을 월드 방향으로 읽거나 맞춥니다.
sg.Transform = class()

-- 월드 방향를 로컬 공간으로 변환합니다. 위치와 배율의 영향을 받지 않고 길이를 유지합니다. 0 배율을 역변환 장애 조건으로 사용하는 Point·Vector 진단과 구별합니다.
---@param direction sg.Vector3 @월드 공간의 방향입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformDirection(direction) end

-- 월드 방향를 로컬 공간으로 변환합니다. 위치와 배율의 영향을 받지 않고 길이를 유지합니다. 0 배율을 역변환 장애 조건으로 사용하는 Point·Vector 진단과 구별합니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformDirection(x,y,z) end

-- 월드 위치를 로컬 공간으로 변환합니다. 회전·배율과 위치를 모두 반영합니다. 물체 위치를 실제로 이동시키지 않고 계산 결과만 반환합니다.
---@param position sg.Vector3 @월드 공간의 위치입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformPoint(position) end

-- 월드 위치를 로컬 공간으로 변환합니다. 회전·배율과 위치를 모두 반영합니다. 물체 위치를 실제로 이동시키지 않고 계산 결과만 반환합니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformPoint(x,y,z) end

-- 월드 변위 벡터를 로컬 공간으로 변환합니다. 회전과 배율을 반영하며 위치는 더하지 않습니다. 배율 때문에 벡터 길이가 바뀔 수 있습니다.
---@param vector sg.Vector3 @월드 공간의 변위 벡터입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformVector(vector) end

-- 월드 변위 벡터를 로컬 공간으로 변환합니다. 회전과 배율을 반영하며 위치는 더하지 않습니다. 배율 때문에 벡터 길이가 바뀔 수 있습니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 로컬 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:InverseTransformVector(x,y,z) end

-- 앞쪽 축이 지정한 월드 위치를 바라보도록 회전합니다. worldPosition은 월드의 한 점입니다. worldUp은 위쪽 방향의 힌트이며 생략하면 월드 +Y를 사용합니다. 앞 방향과 수직일 때만 up이 그 힌트와 정확히 일치할 수 있습니다. 대상 자신의 위치와 같은 점을 바라보거나 앞 방향과 평행한 up을 사용하지 않도록 입력을 준비합니다.
---@param worldPosition sg.Vector3 @바라볼 월드 위치입니다.
---@param worldUp sg.Vector3 @선택 인자이며 기본값은 월드 위쪽 (0,1,0)입니다.
function sg.Transform:LookAt(worldPosition,worldUp) end

-- 앞쪽 축이 지정한 월드 위치를 바라보도록 회전합니다. worldPosition은 월드의 한 점입니다. worldUp은 위쪽 방향의 힌트이며 생략하면 월드 +Y를 사용합니다. 앞 방향과 수직일 때만 up이 그 힌트와 정확히 일치할 수 있습니다. 대상 자신의 위치와 같은 점을 바라보거나 앞 방향과 평행한 up을 사용하지 않도록 입력을 준비합니다.
---@param worldPosition sg.Vector3 @바라볼 월드 위치입니다.
function sg.Transform:LookAt(worldPosition) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param eulers sg.Vector3 @x/y/z축에 적용할 도 단위 회전량입니다.
---@param relativeTo sg.Space @선택한 형식의 좌표 기준이며 생략 시 Self입니다.
function sg.Transform:Rotate(eulers,relativeTo) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param eulers sg.Vector3 @x/y/z축에 적용할 도 단위 회전량입니다.
function sg.Transform:Rotate(eulers) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param xAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
---@param yAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
---@param zAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
---@param relativeTo sg.Space @선택한 형식의 좌표 기준이며 생략 시 Self입니다.
function sg.Transform:Rotate(xAngle,yAngle,zAngle,relativeTo) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param xAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
---@param yAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
---@param zAngle number @Euler 회전량을 세 숫자로 전달하는 형식입니다.
function sg.Transform:Rotate(xAngle,yAngle,zAngle) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param axis sg.Vector3 @축·각도 형식의 0이 아닌 회전축입니다.
---@param angle number @축을 중심으로 적용할 각도(도)입니다.
---@param relativeTo sg.Space @선택한 형식의 좌표 기준이며 생략 시 Self입니다.
function sg.Transform:Rotate(axis,angle,relativeTo) end

-- 현재 회전에 도 단위 회전량을 적용합니다. Euler 벡터 또는 축·각도를 입력합니다. Euler 형식은 z, x, y 순서로 회전을 적용합니다. Space를 생략하면 Self이며 World를 지정하면 월드 축을 기준으로 합니다. 절대 회전값을 저장하는 eulerAngles·rotation setter와 구별합니다.
---@param axis sg.Vector3 @축·각도 형식의 0이 아닌 회전축입니다.
---@param angle number @축을 중심으로 적용할 각도(도)입니다.
function sg.Transform:Rotate(axis,angle) end

-- 월드의 한 점과 축을 중심으로 위치와 회전을 함께 돌립니다. point를 통과하는 월드 axis를 중심으로 angle도 회전합니다. 자체 위치를 유지한 회전과 달리 Transform의 position과 rotation 모두 바뀝니다. 회전축은 0이 아닌 방향을 사용합니다.
---@param point sg.Vector3 @회전축이 통과할 월드 위치입니다.
---@param axis sg.Vector3 @월드 공간의 0이 아닌 축 방향입니다.
---@param angle number @회전할 각도(도)입니다.
function sg.Transform:RotateAround(point,axis,angle) end

-- 로컬 방향를 월드 공간으로 변환합니다. 위치와 배율의 영향을 받지 않고 길이를 유지합니다. 0 배율을 역변환 장애 조건으로 사용하는 Point·Vector 진단과 구별합니다.
---@param direction sg.Vector3 @로컬 공간의 방향입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformDirection(direction) end

-- 로컬 방향를 월드 공간으로 변환합니다. 위치와 배율의 영향을 받지 않고 길이를 유지합니다. 0 배율을 역변환 장애 조건으로 사용하는 Point·Vector 진단과 구별합니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformDirection(x,y,z) end

-- 로컬 위치를 월드 공간으로 변환합니다. 회전·배율과 위치를 모두 반영합니다. 물체 위치를 실제로 이동시키지 않고 계산 결과만 반환합니다.
---@param position sg.Vector3 @로컬 공간의 위치입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformPoint(position) end

-- 로컬 위치를 월드 공간으로 변환합니다. 회전·배율과 위치를 모두 반영합니다. 물체 위치를 실제로 이동시키지 않고 계산 결과만 반환합니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformPoint(x,y,z) end

-- 로컬 변위 벡터를 월드 공간으로 변환합니다. 회전과 배율을 반영하며 위치는 더하지 않습니다. 배율 때문에 벡터 길이가 바뀔 수 있습니다.
---@param vector sg.Vector3 @로컬 공간의 변위 벡터입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformVector(vector) end

-- 로컬 변위 벡터를 월드 공간으로 변환합니다. 회전과 배율을 반영하며 위치는 더하지 않습니다. 배율 때문에 벡터 길이가 바뀔 수 있습니다.
---@param x number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param y number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@param z number @같은 입력을 성분 세 개로 전달하는 대체 형식입니다.
---@return sg.Vector3 @Vector3 하나입니다. 월드 공간의 계산 결과이며 입력 값을 저장하거나 객체를 생성하지 않습니다.
function sg.Transform:TransformVector(x,y,z) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param translation sg.Vector3 @이동량입니다.
---@param relativeTo sg.Space @이 overload의 기준 Transform입니다. nil 을 명시하면 월드 축을 사용합니다.
function sg.Transform:Translate(translation,relativeTo) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param translation sg.Vector3 @이동량입니다.
function sg.Transform:Translate(translation) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param x number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param y number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param z number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param relativeTo sg.Space @이 overload의 기준 Transform입니다. nil 을 명시하면 월드 축을 사용합니다.
function sg.Transform:Translate(x,y,z,relativeTo) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param x number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param y number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param z number @이동량을 세 성분으로 전달하는 대체 형식입니다.
function sg.Transform:Translate(x,y,z) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param translation sg.Vector3 @이동량입니다.
---@param relativeTo sg.Transform @이 overload의 기준 Transform입니다. nil 을 명시하면 월드 축을 사용합니다.
function sg.Transform:Translate(translation,relativeTo) end

-- 좌표 기준을 골라 지정한 이동량만큼 Transform을 옮깁니다. relativeTo 에 Space를 전달하는 형식에서 인자를 생략하면 Self이며 대상 자신의 축을 기준으로 이동합니다. Space.World는 월드 축을 사용합니다. Vector3는 목적 위치가 아니라 이동량입니다. 시간에 따른 속도라면 별도로 경과 시간을 곱해야 하며 이 함수 자체는 한 번의 변환입니다.
---@param x number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param y number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param z number @이동량을 세 성분으로 전달하는 대체 형식입니다.
---@param relativeTo sg.Transform @이 overload의 기준 Transform입니다. nil 을 명시하면 월드 축을 사용합니다.
function sg.Transform:Translate(x,y,z,relativeTo) end



-- Auto Generated VGF Lua File (Button)

---@class sg.UI.Button @UIObject에 붙은 Button 컴포넌트의 Lua 참조입니다. 화면의 클릭을 받아 동작에 연결하고 상호작용 가능 설정을 변경합니다. Button을 Lua에서 직접 생성하지 않고 typed Inspector 참조로 취득합니다.
---@field gameEntity sg.GameEntity @
---@field interactable boolean @Button의 상호작용 가능 설정을 읽거나 변경합니다.
---@field name string @
---@field onClick sg.Events.ButtonClickedEvent @Button 클릭 알림을 받아 게임 동작에 연결합니다.
---@field transform sg.Transform @
sg.UI.Button = class()



-- Auto Generated VGF Lua File (Image)

---@class sg.UI.Image @Sprite를 표시하는 UI 컴포넌트입니다. UIObject에 Image를 추가하고 Script의 component.image 노출 필드에 연결합니다. Texture를 직접 표시하는 RawImage 와 입력 리소스를 구분합니다.
---@field alphaHitTestMinimumThreshold number @Sprite 픽셀 알파가 레이캐스트를 통과할 최소값을 정합니다.
---@field color sg.Color @Image의 표시 색과 알파를 읽거나 변경합니다.
---@field fillAmount number @Filled Image에서 표시할 채움 비율을 정합니다.
---@field fillCenter boolean @Sliced 또는 Tiled Image의 중앙 영역 표시 여부를 정합니다.
---@field fillClockwise boolean @방사형 채움의 시계 방향 진행 여부를 정합니다.
---@field fillOrigin integer @현재 Fill Method에서 채움을 시작할 원점 번호를 정합니다.
---@field flexibleHeight number @flexibleHeight 레이아웃 입력값을 읽습니다.
---@field flexibleWidth number @flexibleWidth 레이아웃 입력값을 읽습니다.
---@field gameEntity sg.GameEntity @
---@field hasBorder boolean @현재 표시 Sprite에 Border가 있는지 읽습니다.
---@field layoutPriority integer @layoutPriority 레이아웃 입력값을 읽습니다.
---@field mainTexture sg.Texture @현재 Image가 그리는 텍스처 참조를 읽습니다.
---@field material sg.Material @Image의 표시 재질을 읽거나 지정합니다.
---@field minHeight number @minHeight 레이아웃 입력값을 읽습니다.
---@field minWidth number @minWidth 레이아웃 입력값을 읽습니다.
---@field name string @
---@field overrideSprite sg.Sprite @기본 Sprite보다 우선 표시할 Sprite를 지정합니다.
---@field pixelsPerUnit number @Sprite PPU를 Canvas의 Reference Pixels Per Unit으로 나눈 비율을 읽습니다.
---@field pixelsPerUnitMultiplier number @Sliced·Tiled 표시에서 사용할 PPU 배수를 조절합니다.
---@field preferredHeight number @preferredHeight 권장 레이아웃 크기를 읽습니다.
---@field preferredWidth number @preferredWidth 권장 레이아웃 크기를 읽습니다.
---@field preserveAspect boolean @Simple Image에서 Sprite의 가로세로 비율 유지 여부를 정합니다.
---@field raycastTarget boolean @Image를 Graphic 레이캐스트 대상으로 사용할지 정합니다.
---@field sprite sg.Sprite @Image가 기본으로 사용할 Sprite를 연결합니다.
---@field transform sg.Transform @
---@field useSpriteMesh boolean @Simple Image에서 Sprite 메시를 사용할지 정합니다.
sg.UI.Image = class()

-- 표시 Sprite 크기에 맞춰 Image의 RectTransform 크기를 조절합니다. 현재 active Sprite의 rect 크기를 Image pixelsPerUnit으로 나누어 sizeDelta에 넣고 Anchor Max를 Anchor Min과 같게 맞춥니다. pixelsPerUnitMultiplier를 곱하는 계산이 아닙니다. Sprite가 없으면 크기를 바꾸지 않습니다. 원본 Texture 해상도나 가져오기 설정을 변경하지 않습니다.
function sg.UI.Image:SetNativeSize() end



-- Auto Generated VGF Lua File (Joystick)

---@class sg.UI.Joystick @클라이언트 화면의 마우스 왼쪽 버튼 또는 터치 입력을 받습니다. DefaultHandle 은 핸들 움직임과 방향값 계산을 제공하고, EventOnly 는 포인터 이벤트를 받아 직접 동작을 구성할 때 사용합니다. 생성 메뉴와 Guide 제목은 JoyStick Guide 에서 확인합니다. Lua 타입의 정확한 이름은 sg.UI.Joystick입니다.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field inputEnabled boolean @Joystick의 입력 처리와 직접 값 전달을 켜거나 끕니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @
---@field offsetMin sg.Vector2 @
---@field OnTouch sg.Events.Vector2Event @Joystick이 잡은 포인터를 유지하는 동안 현재 화면 좌표를 받습니다.
---@field OnTouchDown sg.Events.Vector2Event @Joystick이 새 포인터 입력을 잡았을 때 화면 좌표를 받습니다.
---@field OnTouchUp sg.Events.Vector2Event @Joystick이 잡은 포인터를 놓거나 입력을 해제할 때 화면 좌표를 받습니다.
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

-- Joystick이 찾아 둔 D-padMove 액션의 Joystick Vector2 바인딩 에 값을 전달합니다. 액션이나 바인딩을 새로 만드는 메서드는 아닙니다. 입력이 꺼져 있거나 해당 바인딩이 없으면 아무 값도 바꾸지 않고 종료합니다.
---@param value sg.Vector2 @바인딩에 저장할 두 성분의 입력값입니다. 화면 좌표와 자동으로 변환되지 않습니다.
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

---@class sg.UI.RawImage @Texture를 그대로 표시하는 UI 컴포넌트입니다. UIObject에 Raw Image를 추가한 후 GetComponentByType 에 typeof(sg.UI.RawImage)을 전달해 성공 여부와 컴포넌트 참조를 받습니다. 이미지의 일부만 사용하려면 uvRect를, 표시 색을 조절하려면 color를 사용합니다.
---@field color sg.Color @RawImage의 표시 색과 알파를 읽거나 변경합니다.
---@field gameEntity sg.GameEntity @
---@field mainTexture sg.Texture @RawImage를 그리는 데 사용하는 텍스처를 읽습니다.
---@field name string @
---@field texture sg.Texture @RawImage에 표시할 텍스처를 읽거나 연결합니다.
---@field transform sg.Transform @
---@field uvRect sg.Rect @텍스처에서 표시할 UV 사각형을 읽거나 지정합니다.
sg.UI.RawImage = class()

-- 연결된 텍스처 크기에 맞춰 RawImage의 UI 크기를 조절합니다. 텍스처 해상도를 바꾸거나 자산을 다시 가져오는 함수가 아닙니다. 현재 Graphic의 RectTransform 크기를 조절합니다.
function sg.UI.RawImage:SetNativeSize() end



-- Auto Generated VGF Lua File (ScreenCanvas)

---@class sg.UI.ScreenCanvas @화면 UI를 구성하는 Canvas 객체입니다. ScreenCanvas 생성 Guide 로 Custom Canvas를 준비하고 UIEntity의 앵커·크기·위치 API를 함께 사용합니다.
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
---@field pixelRect sg.Rect @Canvas의 렌더링 사각형을 읽습니다.
---@field planeDistance number @Canvas의 카메라 기준 평면 거리 값을 읽습니다.
---@field position sg.Vector3 @
---@field raycastEnabled boolean @Custom Canvas의 GraphicRaycaster 입력 검사를 켜거나 끕니다.
---@field rect sg.Rect @
---@field rectTransform sg.RectTransform @
---@field renderingDisplaySize sg.Vector2 @선택한 렌더링 방식과 디스플레이에 따른 Canvas 표시 크기를 읽습니다.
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

-- Custom ScreenCanvas는 UIEntity.Destroy 의 소유 UIService 검사와 제거 큐로 진행합니다. 시스템 관리 Main/Anchored Canvas는 이 메서드에서 바로 반환하여 제거 요청을 진행하지 않습니다.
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

---@class sg.UI.ScrollRect @Content를 Viewport 안에서 스크롤하는 컴포넌트의 공개 설정입니다. UIObject에 Scroll Rect를 추가하고 GetComponentByType 로 조회합니다. 컴포넌트 추가만으로 Viewport·Content·마스크·표시 목록이 자동 구성되지는 않습니다.
---@field gameEntity sg.GameEntity @
---@field horizontal boolean @가로 스크롤 허용 설정을 읽거나 변경합니다.
---@field name string @
---@field onValueChanged sg.Events.ScrollRectEvent @Vector2 스크롤 위치를 전달합니다.
---@field transform sg.Transform @
---@field velocity sg.Vector2 @Content의 현재 이동 속도를 읽거나 지정합니다.
---@field vertical boolean @세로 스크롤 허용 설정을 읽거나 변경합니다.
sg.UI.ScrollRect = class()



-- Auto Generated VGF Lua File (Slider)

---@class sg.UI.Slider @UIObject에 붙은 Slider의 범위와 현재 값을 읽고 바꾸는 컴포넌트 참조입니다. typed Inspector 변수로 취득합니다. 준비된 Progress_Bar의 게이지 구조를 사용할 수 있지만 게임 데이터와 자식 숫자 문구는 별도로 연결해야 합니다.
---@field gameEntity sg.GameEntity @
---@field maxValue number @Slider 값 범위의 최댓값을 읽거나 지정합니다.
---@field minValue number @Slider 값 범위의 최솟값을 읽거나 지정합니다.
---@field name string @
---@field normalizedValue number @Slider의 현재 값을 0 ~ 1 범위의 비율로 읽거나 지정합니다.
---@field onValueChanged sg.Events.SliderEvent @Slider의 실제 값이 변경됐을 때 number 인자로 알림을 받습니다.
---@field transform sg.Transform @
---@field value number @Slider의 실제 범위 안에서 현재 값을 읽거나 지정합니다.
---@field wholeNumbers boolean @Slider 값을 정수로 제한할지 읽거나 지정합니다.
sg.UI.Slider = class()

-- 값 변경 알림을 발생시키지 않고 Slider 수치를 갱신합니다. 범위·정수 제한을 무시하는 별도 저장소가 아니라 동일 Slider의 값을 알림 없이 갱신하는 호출입니다. 적용한 수치는 value로 다시 읽습니다.
---@param input number @실제 범위 기준의 새 수치입니다. 정규화 비율 입력이 아닙니다.
function sg.UI.Slider:SetValueWithoutNotify(input) end



-- Auto Generated VGF Lua File (TargetTracker)

---@class sg.UI.TargetTracker @월드 대상 위에 화면 UI가 따라다니도록 위치와 투명도를 갱신합니다. 생성과 화면 구성은 TargetTracker Guide 를 따릅니다. API는 ClientScript에서 Scene의 Tracker 참조에 호출합니다.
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
---@field syncWithTarget boolean @일반 대상의 상태에 따라 Tracker를 숨기거나 제거하는 연동을 설정합니다.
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

-- 대상의 기준 위치에서 월드 Y 방향으로 더할 높이입니다. 0은 기준 위치, 양수는 위쪽, 음수는 아래쪽입니다. 이 메서드는 값을 제한하거나 화면 픽셀로 변환해 저장하지 않습니다.
---@param anchorHeight number @월드 Y 방향으로 더할 높이입니다.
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

-- 월드 기준점을 화면 좌표로 투영한 뒤 X/Y에 더할 픽셀 값입니다. Anchor Height의 월드 단위와 다릅니다. (0,0)은 추가 오프셋이 없고, 음수 값도 그대로 사용할 수 있습니다.
---@param screenOffset sg.Vector2 @투영 뒤 더할 화면 X/Y 픽셀 값입니다.
function sg.UI.TargetTracker:SetScreenOffset(screenOffset) end

-- 화면 위치 계산에 사용할 WorldEntity 참조를 바꿉니다. 이 호출은 대상의 위치를 옮기거나 Tracker를 대상의 Hierarchy 자식으로 이동시키지 않습니다. Character를 지정하면 가능한 경우 ModelRoot를 표시 위치 기준으로 사용합니다.
---@param target sg.WorldEntity @유효한 Scene의 월드 대상 참조입니다.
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

---@class sg.UI.Toggle @UIObject에 붙은 Toggle의 선택 상태를 읽고 변경하는 컴포넌트 참조입니다. UIObject.GetComponentByType 에 typeof(sg.UI.Toggle)을 전달해 성공 여부와 컴포넌트 두 값을 받습니다. UIObject 이름만 Toggle로 바꾸는 것으로 컴포넌트가 추가되지는 않습니다.
---@field gameEntity sg.GameEntity @
---@field interactable boolean @Toggle의 상호작용 가능 설정을 읽거나 변경합니다.
---@field isOn boolean @Toggle이 선택됐는지 읽거나 지정합니다.
---@field name string @
---@field onValueChanged sg.Events.ToggleEvent @Toggle의 선택 상태 변경을 boolean 인자로 받습니다.
---@field transform sg.Transform @
sg.UI.Toggle = class()

-- 변경 알림 없이 Toggle의 선택 상태를 지정합니다. isOn은 바뀌지만 onValueChanged로 알리지 않습니다. 초기 화면 상태를 게임 데이터와 맞출 때, 알림을 통한 추가 처리를 구별해야 하는 호출입니다.
---@param value boolean @새 선택 상태입니다.
function sg.UI.Toggle:SetIsOnWithoutNotify(value) end



-- Auto Generated VGF Lua File (UiBehaviour)

---@class sg.UI.UiBehaviour @Button·Image·Slider 같은 UI Component가 공통으로 사용하는 기반 형식입니다. 자체를 Lua에서 생성하거나 Editor에 이 이름으로 추가하지 않고 실제 구체 Component 참조를 사용합니다.
---@field gameEntity sg.GameEntity @
---@field name string @
---@field transform sg.Transform @
sg.UI.UiBehaviour = class()



-- Auto Generated VGF Lua File (UIEntity)

---@class sg.UI.UIEntity @화면 UI 객체의 공통 타입입니다. UIEntity 자체를 생성하는 대신 UIObject 등의 생성 절차를 사용합니다. Lua의 UIEntity Inspector 참조로 여러 구체 UI 객체를 공통 배치 API에 연결할 수 있습니다.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @앵커 기준점에 대한 UI 사각형 피벗의 2차원 위치를 설정합니다.
---@field anchoredPosition3D sg.Vector3 @앵커 기준 피벗의 3차원 위치를 읽고 설정합니다.
---@field anchorMax sg.Vector2 @부모 사각형에서 오른쪽 위 모서리 앵커의 정규화 위치를 설정합니다.
---@field anchorMin sg.Vector2 @부모 사각형에서 왼쪽 아래 모서리 앵커의 정규화 위치를 설정합니다.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @월드 회전을 도 단위 Euler 각도로 다룹니다.
---@field forward sg.Vector3 @UI 객체의 월드 앞 방향을 읽거나 그 방향으로 회전시킵니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @부모 기준 회전을 도 단위 Euler 각도로 다룹니다.
---@field localPosition sg.Vector3 @앵커 기준 3차원 위치를 localPosition 이름으로 읽고 설정합니다.
---@field localRotation sg.Quaternion @부모 기준 회전을 읽고 설정합니다.
---@field localScale sg.Vector3 @부모 기준 배율을 읽고 설정합니다.
---@field lossyScale sg.Vector3 @부모 계층을 반영한 월드 배율을 읽습니다.
---@field name string @
---@field offsetMax sg.Vector2 @오른쪽 위 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field offsetMin sg.Vector2 @왼쪽 아래 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @UI 사각형 안에서 회전과 앵커 기준 위치에 사용할 피벗을 설정합니다.
---@field position sg.Vector3 @UI 사각형의 월드 위치를 읽고 설정합니다.
---@field rect sg.Rect @계산된 UI 사각형을 로컬 공간의 Rect 값으로 읽습니다.
---@field rectTransform sg.RectTransform @UIEntity에 연결된 RectTransform 컴포넌트 참조를 얻습니다.
---@field right sg.Vector3 @UI 객체의 월드 오른쪽 방향을 읽거나 그 방향으로 회전시킵니다.
---@field rotation sg.Quaternion @월드 기준 회전을 읽고 설정합니다.
---@field sizeDelta sg.Vector2 @앵커 사이 거리와 비교한 UI 사각형의 크기 차이를 설정합니다.
---@field tags string[] @
---@field up sg.Vector3 @UI 객체의 월드 위 방향을 읽거나 그 방향으로 회전시킵니다.
sg.UI.UIEntity = class()

-- 
---@generic T
---@param type T @
---@return boolean, T @
function sg.UI.UIEntity:CastByType(type) end

-- UIEntity의 소유 UIService에 제거를 요청합니다. 현재 UIService 소속인지, 런타임 제거가 허용되는지, 시스템 관리 ScreenCanvas나 이미 제거 대기 중인 객체가 아닌지를 검사합니다.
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

-- 크기와 앵커를 변경한 뒤 계산된 rect 값을 같은 실행 흐름에서 읽고 싶을 때 사용합니다. RectTransform 내부 계산을 갱신하며, 화면 렌더링이나 모든 UI 작업의 완료를 기다리는 메서드는 아닙니다.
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

-- 위치 오프셋이나 배율이 아닌 회전 관계로 방향을 변환합니다. 입력을 자동으로 단위 방향으로 만드는 정규화 함수는 아닙니다.
---@param direction sg.Vector3 @월드방향
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:InverseTransformDirection(direction) end

-- 위치·회전·배율을 포함하는 점 변환입니다. 로컬 원점은 RectTransform의 피벗 원점이며 anchoredPosition 값 자체를 로컬점처럼 다시 변환하지 않습니다.
---@param position sg.Vector3 @월드점
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:InverseTransformPoint(position) end

-- 위치 오프셋을 더하지 않고 회전·배율을 적용하는 벡터 변환입니다. 방향의 길이를 유지해야 한다면 TransformDirection 계열과 구분합니다.
---@param vector sg.Vector3 @월드벡터
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:InverseTransformVector(vector) end

-- 입력은 방향 벡터나 UI 화면 좌표가 아니라 월드점입니다. 이 API에는 카메라를 따라가는 지속 동작이 없으므로 한 번 호출한 뒤 대상이 움직여도 자동으로 다시 바라보지 않습니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치
function sg.UI.UIEntity:LookAt(targetPosition) end

-- 현재 회전에 상대 회전량을 적용합니다. 목표 회전을 직접 지정하는 eulerAngles/localEulerAngles 속성과 구분합니다. UIEntity에는 Space를 추가로 받는 오버로드가 없습니다.
---@param eulerAngles sg.Vector3 @더할 도 단위 Euler 회전량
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

-- 앵커 기준 위치와 Euler 각도 조합을 받는 함수가 아닙니다. 크기와 앵커는 변경하지 않습니다.
---@param position sg.Vector3 @설정할 월드 위치
---@param rotation sg.Quaternion @설정할 월드 회전
function sg.UI.UIEntity:SetTransform(position,rotation) end

-- 위치 오프셋이나 배율이 아닌 회전 관계로 방향을 변환합니다. 입력을 자동으로 단위 방향으로 만드는 정규화 함수는 아닙니다.
---@param direction sg.Vector3 @로컬방향
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:TransformDirection(direction) end

-- 위치·회전·배율을 포함하는 점 변환입니다. 로컬 원점은 RectTransform의 피벗 원점이며 anchoredPosition 값 자체를 로컬점처럼 다시 변환하지 않습니다.
---@param position sg.Vector3 @로컬점
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:TransformPoint(position) end

-- 위치 오프셋을 더하지 않고 회전·배율을 적용하는 벡터 변환입니다. 방향의 길이를 유지해야 한다면 TransformDirection 계열과 구분합니다.
---@param vector sg.Vector3 @로컬벡터
---@return sg.Vector3 @Vector3 변환 결과입니다. RectTransform 연결이 없으면 오류를 한 번 기록하고 (0,0,0)을 반환합니다. 정상 변환에서도 0 벡터가 나올 수 있으므로 성공 플래그로 해석하지 않습니다.
function sg.UI.UIEntity:TransformVector(vector) end

-- 이 UIEntity 메서드는 월드 기준으로 이동합니다. UIEntity의 회전된 로컬축이나 앵커의 화면 픽셀 기준 이동과 구분합니다.
---@param delta sg.Vector3 @월드 기준 이동량
function sg.UI.UIEntity:Translate(delta) end



-- Auto Generated VGF Lua File (UIEntityContainer)

---@class sg.UI.UIEntityContainer @UIEntityContainer는 Editor에서 UI Entity 계층을 정리하는 컨테이너입니다. 이름에 Container가 있어도 Lua table처럼 항목을 넣고 꺼내는 컬렉션은 아닙니다. 자식의 실제 타입·기능은 각각의 Entity 계약으로 확인합니다.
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

---@class sg.UI.UIObject @화면 UI를 구성하는 객체입니다. UIObject 생성 Guide 에서 생성하고, Image·Text·Button 같은 컴포넌트로 표시 내용과 동작을 구성합니다. 빈 UIObject만 생성하면 그림이나 글자가 자동으로 생기지 않습니다.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @
---@field anchoredPosition3D sg.Vector3 @
---@field anchorMax sg.Vector2 @
---@field anchorMin sg.Vector2 @
---@field childCount integer @
---@field draggable boolean @UIObject를 드래그 시작 대상으로 허용합니다.
---@field dropTarget boolean @UIObject를 드롭 수신 대상으로 허용합니다.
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
---@field OnDragBegin sg.Events.UIObjectEvent @실제 드래그 상태가 시작됐을 때 관찰하거나 표시를 갱신합니다.
---@field OnDragEnd sg.Events.UIObjectDragEndEvent @드롭 또는 취소로 끝난 드래그를 처리합니다.
---@field OnDragPrepare sg.Events.UIObjectEvent @드래그가 시작되기 직전에 준비 작업을 수행합니다.
---@field OnDropAccepted sg.Events.UIObjectDropEvent @드롭 수신 대상에서 전달 값과 원본을 읽습니다.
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

-- UIObject와 같은 객체에 직접 부착된 컴포넌트에서 찾습니다. 자식 객체에 있는 컴포넌트는 이 조회에 포함되지 않습니다. 조건에 맞는 첫 컴포넌트를 반환합니다.
---@generic T
---@param type T @
---@return boolean, T @변수 하나만 받으면 컴포넌트 대신 boolean을 받습니다. 항상 두 반환값을 구분합니다. 지원되는 컴포넌트 참조로 변환할 수 없는 부착물까지 반환하는 함수는 아닙니다.
function sg.UI.UIObject:GetComponentByType(type) end

-- 자기 객체에서 먼저 찾고, 그다음 Entity 자식을 재귀적으로 순회합니다. 이름에 Children이 있어도 자기 객체를 제외하지 않습니다. 조건에 맞는 첫 컴포넌트를 반환합니다.
---@generic T
---@param type T @
---@return boolean, T @변수 하나만 받으면 컴포넌트 대신 boolean을 받습니다. 항상 두 반환값을 구분합니다. 지원되는 컴포넌트 참조로 변환할 수 없는 부착물까지 반환하는 함수는 아닙니다.
function sg.UI.UIObject:GetComponentInChildrenByType(type) end

-- UIObject와 같은 객체에 직접 부착된 컴포넌트에서 찾습니다. 자식 객체에 있는 컴포넌트는 이 조회에 포함되지 않습니다. 조회 가능한 컴포넌트를 모두 반환합니다.
---@generic T
---@param type T @
---@return boolean, T[] @실패 결과는 공유 빈 테이블이므로 여기에 값을 추가해 보관하지 않습니다. 결과 목록이 필요하면 별도 테이블을 만듭니다. 지원되는 컴포넌트 참조로 변환할 수 없는 부착물까지 반환하는 함수는 아닙니다.
function sg.UI.UIObject:GetComponentsByType(type) end

-- 자기 객체에서 먼저 찾고, 그다음 Entity 자식을 재귀적으로 순회합니다. 이름에 Children이 있어도 자기 객체를 제외하지 않습니다. 조회 가능한 컴포넌트를 모두 반환합니다.
---@generic T
---@param type T @
---@return boolean, T[] @실패 결과는 공유 빈 테이블이므로 여기에 값을 추가해 보관하지 않습니다. 결과 목록이 필요하면 별도 테이블을 만듭니다. 지원되는 컴포넌트 참조로 변환할 수 없는 부착물까지 반환하는 함수는 아닙니다.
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

---@class sg.UIService @현재 Game의 Client UI를 관리하는 Service입니다. this.serviceApi.uiService 로 참조를 얻습니다. UIService 자체를 만들거나 World에서 UI를 찾는 대신, 이 Service의 검색·생성 기능을 사용합니다.
---@field anchoredCanvas sg.UI.ScreenCanvas @현재 UIService의 Anchored ScreenCanvas를 읽습니다.
---@field dragDummy sg.UI.UIObject @진행 중인 UI 드래그의 표시용 UIObject를 읽습니다.
---@field draggingObject sg.UI.UIObject @현재 실제로 드래그 중인 Source UIObject를 읽습니다.
---@field dragPayload table @현재 UI 드래그가 전달할 Lua 테이블을 보관하고 읽습니다.
---@field isDragging boolean @UI 드래그가 실제 Dragging 상태인지 읽습니다.
---@field mainCanvas sg.UI.ScreenCanvas @UI 생성의 기본 부모인 Main ScreenCanvas를 읽습니다.
---@field scaleFactor number @UIService 루트 Canvas의 현재 배율을 읽습니다.
sg.UIService = class()

-- 현재 세션을 Cancel 이유로 끝내고 표시용 객체·데이터·세션 상태를 정리합니다. 실제 드래그 중이면 Source에 OnDragEnd(Cancel)를 알리고, 현재 올라가 있는 드롭 대상이 있다면 그 대상에도 취소 종료를 알립니다. OnDropAccepted는 호출하지 않습니다.
function sg.UIService:CancelDrag() end

-- 현재 dragPayload에 대해 Service가 보관한 테이블 참조를 놓고 nil로 만듭니다. 드래그를 취소하거나 Source·표시용 객체를 제거하는 함수는 아닙니다. 진행 중인 드래그 자체를 끝내려면 CancelDrag를 사용합니다.
function sg.UIService:ClearDragPayload() end

-- RegisterDragDummy로 등록한 객체에 Destroy를 요청하고 등록 참조를 비웁니다. 등록된 객체가 없으면 아무 작업 없이 종료합니다. 현재 드래그를 취소하는 함수와는 다릅니다.
function sg.UIService:DestroyDragDummy() end

-- 현재 UIService에 등록된 Entity를 이름 또는 경로로 찾습니다. World의 같은 이름 객체까지 검색하지 않습니다. 이름이 중복될 수 있다면 결과 하나를 임의로 원하는 객체라고 가정하지 말고, 구분되는 경로나 타입 조건을 사용합니다.
---@param query string @정확한 이름 또는 UI 트리 루트부터의 경로
---@return sg.Entity @일치하는 Entity 참조 하나를 반환합니다. 찾지 못하거나 유효하지 않은 타입을 전달하면 nil입니다. 타입을 전달하면 그 타입에 해당하는 결과만 찾습니다.
function sg.UIService:Find(query) end

-- 현재 UIService에 등록된 Entity를 이름 또는 경로로 찾습니다. World의 같은 이름 객체까지 검색하지 않습니다. 이름이 중복될 수 있다면 결과 하나를 임의로 원하는 객체라고 가정하지 말고, 구분되는 경로나 타입 조건을 사용합니다.
---@generic T
---@param query string @정확한 이름 또는 UI 트리 루트부터의 경로
---@param type T @typeof(sg.UI.UIObject) 처럼 Entity 계열의 공개 타입
---@return T @일치하는 Entity 참조 하나를 반환합니다. 찾지 못하거나 유효하지 않은 타입을 전달하면 nil입니다. 타입을 전달하면 그 타입에 해당하는 결과만 찾습니다.
function sg.UIService:Find(query,type) end

-- 현재 UIService에서 이름이 일치하는 Entity들을 찾습니다. 하나만 필요하다면 Find를, 이름이 같은 UI들을 모아 확인해야 한다면 FindAll을 사용합니다. Find의 경로 검색과 달리 이 함수는 이름 검색 전용입니다.
---@param name string @슬래시 없는 정확한 이름
---@return sg.Entity[] @결과 참조를 담은 새 Lua 배열입니다. 인덱스는 1부터 시작하며, 없으면 빈 배열을 반환합니다. 경로 문자열이나 유효하지 않은 타입 조건에도 빈 배열을 반환합니다. 결과의 순서를 화면 표시 순서나 생성 순서로 가정하지 않습니다.
function sg.UIService:FindAll(name) end

-- 현재 UIService에서 이름이 일치하는 Entity들을 찾습니다. 하나만 필요하다면 Find를, 이름이 같은 UI들을 모아 확인해야 한다면 FindAll을 사용합니다. Find의 경로 검색과 달리 이 함수는 이름 검색 전용입니다.
---@generic T
---@param name string @슬래시 없는 정확한 이름
---@param type T @결과를 제한할 Entity 계열 타입
---@return T[] @결과 참조를 담은 새 Lua 배열입니다. 인덱스는 1부터 시작하며, 없으면 빈 배열을 반환합니다. 경로 문자열이나 유효하지 않은 타입 조건에도 빈 배열을 반환합니다. 결과의 순서를 화면 표시 순서나 생성 순서로 가정하지 않습니다.
function sg.UIService:FindAll(name,type) end

-- 화면 위치에서 UI 입력 검사를 수행하고 결과 중 처음 해석된 UIEntity를 반환합니다. 검사 대상은 현재 UIService의 Main·Anchored Canvas 아래 활성 GraphicRaycaster입니다. World의 물리 충돌체를 찾는 함수와 구분합니다.
---@param screenPosition sg.Vector2 @왼쪽 아래를 원점으로 하는 화면 픽셀 x·y
---@return sg.UI.UIEntity @입력 검사 결과에서 찾은 UIEntity 또는 nil입니다. EventSystem이 없거나 기본 Canvas가 준비되지 않은 경우, 맞는 결과에서 UIEntity를 찾지 못한 경우에도 nil입니다.
function sg.UIService:GetTopUIAtScreenPoint(screenPosition) end

-- 준비한 UIEntity를 복제합니다. 이 API는 Client에서만 호출할 수 있으며, 결과 UIEntity는 UIService가 관리하는 UI 경로에 추가됩니다.
---@param source sg.UI.UIEntity @복제할 UIEntity 참조
---@return sg.UI.UIEntity @생성된 UIEntity를 반환합니다. 생성할 수 없으면 nil 일 수 있으므로 반환값을 확인한 뒤 사용합니다.
function sg.UIService:Instantiate(source) end

-- 이미 존재하는 UIObject를 드래그 표시용으로 등록합니다. 등록할 때 객체를 복제하거나 드래그를 시작하지 않습니다. 등록된 객체가 없으면 드래그 시작 시 Source를 복제해 표시용 객체를 만듭니다.
---@param dragDummy sg.UI.UIObject @같은 UIService에 속하고 RectTransform을 가진 표시용 객체
---@return boolean @등록하면 true, nil 또는 다른 작업 공간·잘못된 구성의 객체이면 false입니다. 같은 객체를 다시 등록해도 true입니다. 등록 성공은 현재 드래그 세션이 만들어졌다는 뜻이 아닙니다.
function sg.UIService:RegisterDragDummy(dragDummy) end

-- 화면 픽셀 x·y를 통과하는 Ray를 UI 카메라에서 계산합니다. 픽셀 원점은 왼쪽 아래이며, Ray는 UI 카메라의 near plane에서 출발합니다. Vector3의 z 값은 무시합니다.
---@param screenPosition sg.Vector3 @Vector3: 화면 픽셀 x·y; z 무시
---@return sg.Ray @Ray: UI 카메라 near plane의 시작점과 월드 공간 방향입니다.
function sg.UIService:ScreenPointToRay(screenPosition) end

-- 픽셀 단위의 화면 x·y를 UI 카메라 기준의 정규화된 x·y로 바꿉니다. 두 공간 모두 왼쪽 아래가 원점이지만, Viewport의 오른쪽 위는 (1, 1)입니다. z는 카메라에서의 월드 단위 깊이입니다.
---@param position sg.Vector3 @Vector3: 화면 픽셀 x·y와 깊이 z
---@return sg.Vector3 @Vector3: 정규화된 Viewport x·y와 깊이 z입니다.
function sg.UIService:ScreenToViewportPoint(position) end

-- 화면 x·y 픽셀 위치와 UI 카메라에서의 깊이 z로 월드 위치를 구합니다. 픽셀 원점은 왼쪽 아래입니다. 같은 픽셀 위치도 깊이가 다르면 다른 월드 점이 됩니다.
---@param position sg.Vector3 @Vector3: 화면 픽셀 x·y, 월드 단위 깊이 z
---@return sg.Vector3 @Vector3: 주어진 화면 위치와 깊이에 대응하는 월드 좌표입니다.
function sg.UIService:ScreenToWorldPoint(position) end

-- 정규화된 Viewport x·y를 통과하는 Ray를 반환합니다. Ray는 UI 카메라의 near plane에서 시작하며 월드 공간의 방향을 가집니다. 입력 Vector3의 z는 사용하지 않습니다.
---@param viewportPosition sg.Vector3 @Vector3: 정규화 Viewport x·y; z 무시
---@return sg.Ray @Ray: UI 카메라 near plane의 시작점과 월드 공간 방향입니다.
function sg.UIService:ViewportPointToRay(viewportPosition) end

-- 카메라에 대한 정규화 위치를 화면 픽셀 위치로 바꿉니다. 입력 x·y의 (0.5, 0.5)는 카메라 Viewport의 중앙을 뜻합니다. 반환 x·y는 픽셀 단위이며 왼쪽 아래를 원점으로 사용합니다.
---@param position sg.Vector3 @Vector3: 정규화된 Viewport x·y와 깊이 z
---@return sg.Vector3 @Vector3: 화면 픽셀 x·y와 월드 단위 깊이 z입니다.
function sg.UIService:ViewportToScreenPoint(position) end

-- 정규화된 x·y 위치와 UI 카메라에서의 깊이 z를 사용해 월드 위치를 구합니다. x·y의 (0, 0)은 왼쪽 아래, (1, 1)은 오른쪽 위입니다. z는 결과가 놓일 깊이를 월드 단위로 지정합니다.
---@param position sg.Vector3 @Vector3: 정규화 x·y와 월드 단위 깊이 z
---@return sg.Vector3 @Vector3: 지정한 위치·깊이에 대응하는 월드 좌표입니다.
function sg.UIService:ViewportToWorldPoint(position) end

-- 월드 좌표를 UI 카메라가 바라보는 화면 좌표로 바꿉니다. 화면 x·y는 픽셀 단위이며 원점은 왼쪽 아래입니다. 반환 z는 UI 카메라로부터의 깊이를 월드 단위로 나타냅니다.
---@param position sg.Vector3 @월드 공간의 Vector3 위치
---@return sg.Vector3 @Vector3: x·y는 화면 픽셀, z는 카메라 기준 월드 단위 깊이입니다.
function sg.UIService:WorldToScreenPoint(position) end

-- UI 카메라를 기준으로 월드 위치를 Viewport 위치로 바꿉니다. 화면 왼쪽 아래는 (0, 0), 오른쪽 위는 (1, 1)에 대응합니다. z는 정규화된 값이 아니라 UI 카메라로부터의 깊이입니다.
---@param position sg.Vector3 @월드 공간의 Vector3 위치
---@return sg.Vector3 @Vector3: x·y는 카메라에 대한 정규화 좌표, z는 월드 단위 깊이입니다.
function sg.UIService:WorldToViewportPoint(position) end



-- Auto Generated VGF Lua File (VTween)

---@class sg.VTween @Inspector에 지정한 두 값 사이를 시간에 따라 보간하는 컴포넌트입니다. 위치·로컬 위치·회전·로컬 회전·로컬 크기와 같은 객체의 Image 색상을 대상으로 선택할 수 있습니다. 여기서는 UIObject의 LocalMove를 사용합니다.
---@field gameEntity sg.GameEntity @컴포넌트의 소유 객체를 읽습니다.
---@field name string @소유 객체의 이름을 읽습니다.
---@field OnTweenComplete sg.Events.TweenEvent @반복하지 않는 Tween이 끝값을 적용한 뒤 알림을 받습니다.
---@field OnTweenStart sg.Events.TweenEvent @지연 시간이 끝나고 첫 Tween 갱신을 시작할 때 알림을 받습니다.
sg.VTween = class()

-- Tween을 설정된 지연 시간과 시작값 기준으로 다시 재생합니다.
function sg.VTween:Play() end

-- Tween의 재생을 멈추고 현재 적용값을 유지합니다.
function sg.VTween:Stop() end



-- Auto Generated VGF Lua File (World)

---@class sg.World @현재 Game의 월드 Entity를 찾고 생성할 때 사용하는 객체입니다. LuaScript에서는 실행 함수 안에서 this.serviceApi.world 로 얻습니다. 특정 WorldObject의 위치·회전을 뜻하는 값이나 직접 생성할 Entity 타입이 아닙니다.
sg.World = class()

-- 현재 World에 등록된 Entity를 이름으로 찾거나, 월드 루트부터 이어지는 경로로 찾습니다. 이름은 대소문자를 구분해 정확히 비교합니다. 같은 이름이 여러 개라면 선택 순서를 특정 객체의 고정 identity로 사용하지 않습니다. 모두 처리하려면 FindAll , 특정 구조의 하나를 고르려면 경로를 사용합니다.
---@param query string @정확한 이름 또는 / 로 구분한 월드 루트 기준 경로
---@return sg.Entity @일치하는 Entity 하나 또는 nil을 반환합니다. 찾지 못했거나 query가 유효하지 않거나 필터가 Entity 타입이 아니면 nil입니다. 파괴 대기 중인 대상은 사용할 검색 결과에서 제외됩니다. nil을 확인한 뒤 해당 Entity API를 사용합니다.
function sg.World:Find(query) end

-- 현재 World에 등록된 Entity를 이름으로 찾거나, 월드 루트부터 이어지는 경로로 찾습니다. 이름은 대소문자를 구분해 정확히 비교합니다. 같은 이름이 여러 개라면 선택 순서를 특정 객체의 고정 identity로 사용하지 않습니다. 모두 처리하려면 FindAll , 특정 구조의 하나를 고르려면 경로를 사용합니다.
---@generic T
---@param query string @정확한 이름 또는 / 로 구분한 월드 루트 기준 경로
---@param type T @Entity를 상속한 공개 타입 필터; 해당 타입 또는 하위 타입 검색
---@return T @일치하는 Entity 하나 또는 nil을 반환합니다. 찾지 못했거나 query가 유효하지 않거나 필터가 Entity 타입이 아니면 nil입니다. 파괴 대기 중인 대상은 사용할 검색 결과에서 제외됩니다. nil을 확인한 뒤 해당 Entity API를 사용합니다.
function sg.World:Find(query,type) end

-- 현재 World에 등록된 Entity 중 정확한 이름이 일치하는 대상을 모두 모읍니다. 이름은 대소문자를 구분합니다. 여러 대상을 처리하려는 경우 사용하며, 특정 경로의 하나를 찾으려면 Find 를 사용합니다.
---@param name string @/ 를 포함하지 않는 정확한 이름
---@return sg.Entity[] @Entity 참조를 1부터 순서대로 담은 Lua 배열을 반환합니다. 결과가 없거나 이름 대신 경로를 전달하거나 유효하지 않은 Entity 타입을 사용하면 빈 배열입니다. 빈 결과를 nil로만 검사하지 않습니다.
function sg.World:FindAll(name) end

-- 현재 World에 등록된 Entity 중 정확한 이름이 일치하는 대상을 모두 모읍니다. 이름은 대소문자를 구분합니다. 여러 대상을 처리하려는 경우 사용하며, 특정 경로의 하나를 찾으려면 Find 를 사용합니다.
---@generic T
---@param name string @/ 를 포함하지 않는 정확한 이름
---@param type T @Entity를 상속한 공개 타입 필터
---@return T[] @Entity 참조를 1부터 순서대로 담은 Lua 배열을 반환합니다. 결과가 없거나 이름 대신 경로를 전달하거나 유효하지 않은 Entity 타입을 사용하면 빈 배열입니다. 빈 결과를 nil로만 검사하지 않습니다.
function sg.World:FindAll(name,type) end

-- WorldEntity 원본을 복제하고 현재 World의 생성·등록 경로에 편입합니다. 호출 직후 결과를 확인해 사용할 때 선택합니다. 생성 완료를 별도로 처리하려면 InstantiateAsync 를 사용합니다.
---@param source sg.WorldEntity @runtime 생성이 허용된 원본 참조
---@param position sg.Vector3 @생성 위치
---@param rotation sg.Quaternion @생성 회전
---@return sg.WorldEntity @생성한 WorldEntity를 반환합니다. 원본 누락, runtime 생성 금지, 원본 복제·등록 실패 등으로 생성하지 못하면 nil을 반환할 수 있습니다. 생성 결과를 사용하기 전에 검사합니다.
function sg.World:Instantiate(source,position,rotation) end

-- runtime 생성이 허용된 WorldEntity의 복제 준비와 World 등록을 요청합니다. 즉시 생성된 Entity 대신 요청 객체를 반환합니다. 완료 후 성공 여부를 확인하고 request.result 를 사용합니다.
---@param source sg.WorldEntity @runtime 생성이 허용된 원본
---@param position sg.Vector3 @생성 위치
---@param rotation sg.Quaternion @생성 회전
---@return sg.WorldInstantiateRequest @WorldInstantiateRequest 를 반환합니다. 요청을 만든 즉시 result 를 Entity로 사용하지 않습니다. callback을 생략하면 이후 실행 시점에 isDone 과 isSuccess 를 확인할 수 있습니다. 완료를 기다리는 동안 같은 프레임에서 while 루프로 반복 확인하지 않습니다.
function sg.World:InstantiateAsync(source,position,rotation) end

-- runtime 생성이 허용된 WorldEntity의 복제 준비와 World 등록을 요청합니다. 즉시 생성된 Entity 대신 요청 객체를 반환합니다. 완료 후 성공 여부를 확인하고 request.result 를 사용합니다.
---@param source sg.WorldEntity @runtime 생성이 허용된 원본
---@param position sg.Vector3 @생성 위치
---@param rotation sg.Quaternion @생성 회전
---@param callback function @두 번째 호출 형식에서만 전달하는 필수 네 번째 인자입니다. 완료된 WorldInstantiateRequest 하나를 받습니다.
---@return sg.WorldInstantiateRequest @WorldInstantiateRequest 를 반환합니다. 요청을 만든 즉시 result 를 Entity로 사용하지 않습니다. callback을 생략하면 이후 실행 시점에 isDone 과 isSuccess 를 확인할 수 있습니다. 완료를 기다리는 동안 같은 프레임에서 while 루프로 반복 확인하지 않습니다.
function sg.World:InstantiateAsync(source,position,rotation,callback) end



-- Auto Generated VGF Lua File (WorldCanvas)

---@class sg.WorldCanvas @월드 공간에 UI를 배치하는 Canvas 객체입니다. WorldCanvas 생성 Guide 에서 생성하며 Canvas는 World Space 방식으로 구성됩니다.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @앵커 기준점에 대한 UI 사각형 피벗의 2차원 위치를 설정합니다.
---@field anchoredPosition3D sg.Vector3 @앵커 기준 피벗의 3차원 위치를 읽고 설정합니다.
---@field anchorMax sg.Vector2 @부모 사각형에서 오른쪽 위 모서리 앵커의 정규화 위치를 설정합니다.
---@field anchorMin sg.Vector2 @부모 사각형에서 왼쪽 아래 모서리 앵커의 정규화 위치를 설정합니다.
---@field billboardEnabled boolean @현재 Client GameCamera 쪽을 향하는 billboard 회전을 켭니다.
---@field billboardMode sg.WorldCanvasBillboardMode @billboard 회전의 전체 방향 또는 Y축 제한을 선택합니다.
---@field childCount integer @
---@field eulerAngles sg.Vector3 @
---@field forward sg.Vector3 @
---@field isWorldSpace boolean @WorldCanvas가 월드 공간 Canvas 타입임을 확인합니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @
---@field localPosition sg.Vector3 @
---@field localRotation sg.Quaternion @
---@field localScale sg.Vector3 @
---@field lossyScale sg.Vector3 @
---@field name string @
---@field offsetMax sg.Vector2 @오른쪽 위 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field offsetMin sg.Vector2 @왼쪽 아래 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @UI 사각형 안에서 회전과 앵커 기준 위치에 사용할 피벗을 설정합니다.
---@field pixelRect sg.Rect @WorldCanvas가 보고하는 렌더링 사각형을 읽습니다.
---@field planeDistance number @기반 Canvas의 planeDistance 값을 읽습니다.
---@field position sg.Vector3 @
---@field raycastEnabled boolean @WorldCanvas의 GraphicRaycaster 입력 검사를 설정합니다.
---@field rect sg.Rect @계산된 UI 사각형을 로컬 공간의 Rect 값으로 읽습니다.
---@field renderingDisplaySize sg.Vector2 @렌더링 방식과 대상 디스플레이에 따른 크기를 읽습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @앵커 사이 거리와 비교한 UI 사각형의 크기 차이를 설정합니다.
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

-- 크기와 앵커를 변경한 뒤 계산된 rect 값을 같은 실행 흐름에서 읽고 싶을 때 사용합니다. RectTransform 내부 계산을 갱신하며, 화면 렌더링이나 모든 UI 작업의 완료를 기다리는 메서드는 아닙니다.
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

---@class sg.WorldEntity @월드 객체를 공통으로 다루는 추상 타입입니다. WorldEntity 자체를 직접 생성하기보다 WorldObject 같은 구체 타입의 생성 절차를 사용합니다.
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

-- 객체가 속한 관리 영역에 제거를 요청합니다. 단순히 보이지 않게 했다가 다시 사용할 목적이면 Entity의 SetActive와 제거 요청을 구분합니다.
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

-- 월드 방향을 객체 기준 로컬 방향으로 변환합니다. 회전을 역으로 반영하고 위치와 배율은 반영하지 않습니다. 월드 방향을 객체의 축을 기준으로 해석할 때 사용합니다.
---@param direction sg.Vector3 @월드 공간의 방향입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:InverseTransformDirection(direction) end

-- 월드 위치를 객체 기준 로컬 위치로 변환합니다. 다른 월드 지점이 이 객체의 원점에서 어느 위치인지 계산할 때 사용합니다.
---@param position sg.Vector3 @월드 공간의 점입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:InverseTransformPoint(position) end

-- 월드 벡터를 객체의 로컬 벡터로 변환합니다. 회전과 배율을 역으로 반영하며, 객체의 위치는 계산에 더하거나 빼지 않습니다.
---@param vector sg.Vector3 @월드 공간의 벡터입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @로컬 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:InverseTransformVector(vector) end

-- 객체의 전방이 지정한 월드 위치를 향하도록 회전합니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치입니다. 객체 자신과 겹치지 않는 지점을 사용합니다.
function sg.WorldEntity:LookAt(targetPosition) end

-- 현재 회전에 로컬 축 기준 Euler 회전을 더합니다.
---@param eulerAngles sg.Vector3 @추가할 로컬 축 기준 Euler 회전량이며 단위는 도입니다.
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

-- 월드 위치와 Quaternion 회전을 함께 설정합니다.
---@param position sg.Vector3 @설정할 월드 위치입니다.
---@param rotation sg.Quaternion @설정할 월드 회전입니다.
function sg.WorldEntity:SetTransform(position,rotation) end

-- 현재 동기화 모듈을 강제로 갱신하도록 요청합니다. 구체 타입이 공간 변경을 지원해야 하고, 네트워크 계층과 동기화 모듈이 준비돼 있어야 합니다. 로컬 전용 계층은 처리하지 않으며 모듈이 없으면 경고 후 중단합니다.
function sg.WorldEntity:SyncTransform() end

-- 로컬 방향을 월드 방향으로 변환합니다. 회전을 반영하고 위치와 배율은 반영하지 않습니다. 객체가 바라보는 방향을 월드에서 사용할 때 선택합니다.
---@param direction sg.Vector3 @로컬 공간의 방향입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:TransformDirection(direction) end

-- 객체의 로컬 위치를 월드 위치로 변환합니다. 객체의 위치·회전·배율을 모두 반영하므로, 물체의 특정 지점을 월드 좌표로 계산할 때 사용합니다.
---@param position sg.Vector3 @로컬 공간의 점입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:TransformPoint(position) end

-- 로컬 벡터를 월드 벡터로 변환합니다. 회전과 배율을 반영하고 객체의 위치는 더하지 않습니다. 길이에도 객체의 배율을 적용할 때 사용합니다.
---@param vector sg.Vector3 @로컬 공간의 벡터입니다. Vector3 값 하나를 전달합니다.
---@return sg.Vector3 @월드 공간으로 변환한 Vector3입니다. 원본 객체의 Transform이나 입력 Vector3를 변경하는 호출이 아닙니다. 정상 입력에서 bool이나 nil로 성공 여부를 반환하지 않습니다. 대상의 Transform이 유효해야 하며, 사라진 객체를 계속 참조해 호출하는 경우의 기본값 반환은 보장하지 않습니다.
function sg.WorldEntity:TransformVector(vector) end

-- 월드 좌표 기준 변위만큼 객체를 이동합니다.
---@param delta sg.Vector3 @월드 기준 변위입니다.
function sg.WorldEntity:Translate(delta) end



-- Auto Generated VGF Lua File (WorldEntityContainer)

---@class sg.WorldEntityContainer @WorldEntityContainer는 Editor에서 월드 Entity 계층을 정리하는 컨테이너입니다. 이름에 Container가 있어도 Lua table처럼 항목을 넣고 꺼내는 컬렉션은 아닙니다. 자식의 실제 타입·기능은 각각의 Entity 계약으로 확인합니다.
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

---@class sg.WorldInstantiateRequest @World.InstantiateAsync 가 반환하고 callback으로 전달하는 요청 객체입니다. 생성된 Entity 자체가 아닙니다. 완료 전, 성공 완료, 실패 완료를 구분해 읽습니다.
---@field errorMessage string @실패 이유; 초기·성공에는 빈 문자열
---@field isDone boolean @성공·실패 중 하나로 완료됐는지
---@field isSuccess boolean @성공으로 완료됐는지
---@field result sg.GameEntity @성공 결과; 완료 전·실패에는 nil
sg.WorldInstantiateRequest = class()



-- Auto Generated VGF Lua File (WorldObject)

---@class sg.WorldObject @월드에 배치하는 일반 객체입니다. WorldObject 생성 Guide 로 만들고, 필요한 Renderer·Collider 등의 컴포넌트를 구성합니다. 객체를 생성했다는 사실만으로 모델이나 물리 Collider가 생기지는 않습니다.
---@field activeSelf boolean @
---@field childCount integer @
---@field eulerAngles sg.Vector3 @객체의 월드 회전을 Euler 각도로 읽거나 설정합니다.
---@field forward sg.Vector3 @객체의 전방 축을 월드 방향으로 읽거나 설정합니다.
---@field layer string @
---@field localEulerAngles sg.Vector3 @부모 기준 로컬 회전을 Euler 각도로 읽거나 설정합니다.
---@field localPosition sg.Vector3 @객체의 부모 기준 로컬 위치를 읽거나 설정합니다.
---@field localRotation sg.Quaternion @부모 기준 로컬 회전을 Quaternion으로 읽거나 설정합니다.
---@field localScale sg.Vector3 @객체의 로컬 배율을 읽거나 설정합니다.
---@field lossyScale sg.Vector3 @부모의 영향을 반영한 객체의 월드 배율을 읽습니다.
---@field name string @
---@field parent sg.GameEntity @
---@field position sg.Vector3 @객체 원점의 월드 위치를 읽거나 설정합니다.
---@field right sg.Vector3 @객체의 오른쪽 축을 월드 방향으로 읽거나 설정합니다.
---@field rotation sg.Quaternion @객체의 월드 회전을 Quaternion으로 읽거나 설정합니다.
---@field tags string[] @
---@field transform sg.Transform @WorldObject의 Transform 컴포넌트 참조를 얻습니다.
---@field up sg.Vector3 @객체의 위쪽 축을 월드 방향으로 읽거나 설정합니다.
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

-- WorldObject와 같은 객체에 직접 부착된 컴포넌트에서 조회합니다. 자식 객체의 컴포넌트는 포함하지 않습니다. 첫 번째로 얻은 지원 컴포넌트 참조를 반환합니다.
---@generic T
---@param type T @
---@return boolean, T @첫 번째는 성공 boolean, 두 번째는 성공 시 컴포넌트 참조, 실패 시 nil입니다. 변수 하나만 받으면 컴포넌트가 아니라 boolean을 받습니다.
function sg.WorldObject:GetComponentByType(type) end

-- 자기 객체부터 검사하고 Entity 자식을 재귀적으로 조회합니다. Children이라는 이름이어도 자기 객체를 제외하지 않습니다. 첫 번째로 얻은 지원 컴포넌트 참조를 반환합니다.
---@generic T
---@param type T @
---@return boolean, T @첫 번째는 성공 boolean, 두 번째는 성공 시 컴포넌트 참조, 실패 시 nil입니다. 변수 하나만 받으면 컴포넌트가 아니라 boolean을 받습니다.
function sg.WorldObject:GetComponentInChildrenByType(type) end

-- WorldObject와 같은 객체에 직접 부착된 컴포넌트에서 조회합니다. 자식 객체의 컴포넌트는 포함하지 않습니다. 지원되는 컴포넌트 참조를 모두 반환합니다.
---@generic T
---@param type T @
---@return boolean, T[] @첫 번째는 성공 boolean, 두 번째는 성공 시 1부터 시작하는 컴포넌트 배열 table입니다. 결과가 없으면 false와 공유 빈 테이블을 반환합니다. 실패 테이블에 값을 추가해 보관하지 않습니다.
function sg.WorldObject:GetComponentsByType(type) end

-- 자기 객체부터 검사하고 Entity 자식을 재귀적으로 조회합니다. Children이라는 이름이어도 자기 객체를 제외하지 않습니다. 지원되는 컴포넌트 참조를 모두 반환합니다.
---@generic T
---@param type T @
---@return boolean, T[] @첫 번째는 성공 boolean, 두 번째는 성공 시 1부터 시작하는 컴포넌트 배열 table입니다. 결과가 없으면 false와 공유 빈 테이블을 반환합니다. 실패 테이블에 값을 추가해 보관하지 않습니다.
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

-- 객체의 전방이 지정한 월드 위치를 향하도록 회전합니다.
---@param targetPosition sg.Vector3 @바라볼 월드 위치입니다. 객체 자신과 겹치지 않는 지점을 사용합니다.
function sg.WorldObject:LookAt(targetPosition) end

-- 현재 회전에 로컬 축 기준 Euler 회전을 더합니다.
---@param eulerAngles sg.Vector3 @추가할 로컬 축 기준 Euler 회전량이며 단위는 도입니다.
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

-- 월드 위치와 Quaternion 회전을 함께 설정합니다.
---@param position sg.Vector3 @설정할 월드 위치입니다.
---@param rotation sg.Quaternion @설정할 월드 회전입니다.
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

-- 월드 좌표 기준 변위만큼 객체를 이동합니다.
---@param delta sg.Vector3 @월드 기준 변위입니다.
function sg.WorldObject:Translate(delta) end



-- Auto Generated VGF Lua File (WorldUIObject)

---@class sg.WorldUIObject @WorldCanvas 안에 배치하는 월드 UI 객체입니다. 월드 위치·회전 등은 WorldObject 계열에서 상속하고, 이 타입은 RectTransform의 앵커·피벗·크기 같은 UI 배치 API를 직접 제공합니다. 화면 UI의 UIEntity 계열과 구별합니다.
---@field activeSelf boolean @
---@field anchoredPosition sg.Vector2 @앵커 기준점에 대한 UI 사각형 피벗의 2차원 위치를 설정합니다.
---@field anchoredPosition3D sg.Vector3 @앵커 기준 피벗의 3차원 위치를 읽고 설정합니다.
---@field anchorMax sg.Vector2 @부모 사각형에서 오른쪽 위 모서리 앵커의 정규화 위치를 설정합니다.
---@field anchorMin sg.Vector2 @부모 사각형에서 왼쪽 아래 모서리 앵커의 정규화 위치를 설정합니다.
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
---@field offsetMax sg.Vector2 @오른쪽 위 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field offsetMin sg.Vector2 @왼쪽 아래 모서리와 해당 앵커 사이 오프셋을 설정합니다.
---@field parent sg.GameEntity @
---@field pivot sg.Vector2 @UI 사각형 안에서 회전과 앵커 기준 위치에 사용할 피벗을 설정합니다.
---@field position sg.Vector3 @
---@field rect sg.Rect @계산된 UI 사각형을 로컬 공간의 Rect 값으로 읽습니다.
---@field rectTransform sg.RectTransform @WorldUIObject의 사각형 배치 컴포넌트 참조를 얻습니다.
---@field right sg.Vector3 @
---@field rotation sg.Quaternion @
---@field sizeDelta sg.Vector2 @앵커 사이 거리와 비교한 UI 사각형의 크기 차이를 설정합니다.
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

-- 크기와 앵커를 변경한 뒤 계산된 rect 값을 같은 실행 흐름에서 읽고 싶을 때 사용합니다. RectTransform 내부 계산을 갱신하며, 화면 렌더링이나 모든 UI 작업의 완료를 기다리는 메서드는 아닙니다.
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


