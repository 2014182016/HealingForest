# 통합 플레이어 카메라 TRD

> **TRD (Technical Requirements Document)** — `PlayerCamera_1_PRD.md`(이하 **PRD**)의 요구사항을
> 이 코드베이스(**Vulcanus Pro / Unity 2022.3 + Cinemachine 2.10.3 + GameFramework**)의 실제
> 기술 스택에 매핑한 **구현 설계**다.
>
> PRD 는 "무엇을", 본 문서는 **"어떻게(How)"** 를 다룬다.
> 본 문서는 이미 구현된 코드를 기술한다. 코드와 문서가 어긋나면 코드가 기준이다.

---

## 1. 문서 개요

### 1.1 목적

3인칭(오빗/스트레이프/숄더) · 1인칭 · 탑뷰를 **Cinemachine 가상 카메라 한 대**로 처리하는 통합 플레이어 카메라의 기술 설계를 정의한다.

### 1.2 범위

- **포함**: PRD §5 전 항목의 구현 설계, Cinemachine 파이프라인 매핑, 프레임 실행 순서 계약, 시점 판정 상태 기계, 탑뷰 프레이밍 알고리즘, 입력 처리, 에디터 연동, 서비스 통합.
- **제외**: PRD §3.2 비목표, PRD §12 후속 과제.

### 1.3 참조

| 문서 / 코드 | 경로 |
|---|---|
| PRD | `PlayerCamera_1_PRD.md` |
| 통합 카메라 코어 | [PlayerCameraControllerVo.cs](../../Runtime/3_VWorld/VObject/PlayerCameraControllerVo.cs) |
| 시점 · 캐릭터 · 모델 | [PlayerCameraControllerVo.Mode.cs](../../Runtime/3_VWorld/VObject/PlayerCameraControllerVo.Mode.cs) |
| 입력 | [PlayerCameraControllerVo.Input.cs](../../Runtime/3_VWorld/VObject/PlayerCameraControllerVo.Input.cs) |
| 공개 API | [PlayerCameraControllerVo.API.cs](../../Runtime/3_VWorld/VObject/PlayerCameraControllerVo.API.cs) |
| 탑뷰 확장 | [PlayerCameraTopViewExtension.cs](../../Runtime/3_VWorld/Behaviours/Mono/PlayerCameraTopViewExtension.cs) |
| 커스텀 인스펙터 | `com.vulcanus.gameframework.editor/Editor/ExtendEditor/Component/PlayerCameraControllerVoEditor.cs` |
| 공통 베이스 | [CameraControllerVo.cs](../../Runtime/3_VWorld/VObject/CameraControllerVo.cs) |
| 카메라 서비스 | [CameraServiceVo.cs](../../Runtime/2_Game/VObject/CameraServiceVo.cs) |

### 1.4 설계 기준 결정

| 결정 | 값 | 근거 |
|---|---|---|
| 가상 카메라 수 | **1대** | 시점 전환을 카메라 교체가 아닌 값 변화로 만든다(§3) |
| Body 스테이지 | `Cinemachine3rdPersonFollow` | 어깨 리그 + 거리 0 지원 → 3인칭↔1인칭 연속 표현의 표준 부품 |
| Aim 스테이지 | **없음** | Body 가 이미 최종 회전을 내보낸다. 두면 회전 소스가 둘이 된다(§4.2) |
| 카메라 회전 소스 | 런타임 생성 **피벗 Transform** | Body 가 Follow 타깃 회전으로 리그를 세우므로(§5) |
| 탑뷰 구현 | `CinemachineExtension` (Finalize) | 데드존·영역 제한·팬은 표준 Body 로 표현 불가(§9) |
| 회전 적분 시점 | **Update** (`VoTick`) | Brain 이 LateUpdate 에 파이프라인을 돌린다(§6) |
| 시점 판정 | 카메라 거리에서 파생 | 입력 경로와 무관하게 동일 결과(§7) |
| 캐릭터 회전 | `CharacterVo.SetRotateMode` | 프레임워크 기존 회전 주체 메커니즘 재사용(§11) |
| 네트워크 | **클라이언트 전용** | `CameraControllerVo.IsNetModeMatch => IsClient` 상속 |
| 기존 카메라 | **수정하지 않음** | 병행 추가(PRD §N1) |

---

## 2. 아키텍처 개요

### 2.1 씬 구성

```
New PlayerCamera  (GameObject 1개)
 ├─ PlayerCameraControllerVo            ← 통합 VO (partial 4파일)
 └─ CinemachineVirtualCamera
      Body : Cinemachine3rdPersonFollow ← 거리 0~N 연속 = 1인칭↔숄더↔3인칭
      Aim  : (없음)                     ← 회전은 Body 가 피벗 회전으로 내보낸다
      Ext  : PlayerCameraTopViewExtension  (Finalize)  탑뷰 프레이밍
      Ext  : PositionShakeExtension        (Body)      흔들림
      Ext  : USGCinemachineCollider        (Body/Aim)  선택적 벽 충돌

런타임 자동 생성
 <팔로우 타깃> (= CharacterVo.GetCameraTarget(), 캐릭터 루트)
   └─ __<카메라이름>_Pivot   ← vcam.Follow / vcam.LookAt. 이 회전이 곧 카메라 회전
                              위치 = 타깃 + (0, 어깨높이, 0) (§4.1 · §5.2)
```

### 2.2 데이터 흐름 (1프레임)

```
Update  (CameraControllerVo.VoUpdateImpl)
  ReconcileLiveState()                    Cinemachine 에 Live 여부를 직접 질의
  [Live 일 때만] HandleInput()             디바이스 읽기 → _inputX/_inputY, _targetDistance, PanOffset
  VoTick()
    UpdateRotation()                      입력 적분 → _currentYaw / _currentPitch
    UpdateZoom()                          _currentDistance 보간
    ClampPitchToCurrentRange()            거리로 결정되는 pitch 범위 재적용 (§8.3.1)
    UpdateViewModeState()                 시점 판정 + 전환 부수효과
    UpdatePivot()                         피벗 위치·회전 기록  ★ Brain 이 읽기 전
    ApplyRig()                            3rdPersonFollow 파라미터 + 충돌 회피
    UpdateTopView()                       확장 파라미터 push + Weight 보간
    UpdateCharacterCoupling()             캐릭터 회전 주체 반영

LateUpdate (CinemachineBrain)
  vcam.InternalUpdateCameraState
    PullStateFromVirtualCamera            Raw* ← vcam transform
    Body   : 3rdPersonFollow              RawPosition / RawOrientation ← 피벗 기준 리그
    Ext@Body: Shake / Collider            PositionCorrection 누적
    Ext@Finalize: TopViewExtension        Raw* 를 탑뷰 해와 Weight 로 섞음
  → 실제 카메라 transform 출력

LateUpdate (VoLateUpdateImpl → VoLateTick)
  ApplyMyModelVisibility()                모델 숨김 상태 동기화
```

---

## 3. 왜 가상 카메라 1대인가

### 3.1 대안 비교

| 안 | 구성 | 3인칭↔1인칭 | 탑뷰 | 기존 감 재현 | 채택 |
|---|---|---|---|---|---|
| A | 기존처럼 vcam 3대 + 통합 매니저 | 우선순위 스왑 + 위치/시선 이어붙이기 | 표준 FramingTransposer | ◎ | ✗ |
| B | 플레이어뷰 1대 + 탑뷰 1대 | 연속 | 표준 FramingTransposer | ○ | ✗ |
| **C** | **vcam 1대에 전부 통합** | **연속** | 커스텀 확장 | △ | **✓** |

### 3.2 채택 근거

`CinemachineFreeLook`(기존 3인칭)과 `CinemachineVirtualCamera`(1인칭·탑뷰)는 한 GameObject 에 공존할 수 없다. 그래서 기존 구조는 카메라 2대 + 우선순위 스왑이며, 그 대가로 다음 보정이 모두 필요했다.

- 전환 순간 시선 이어받기(FreeLook heading/pitch ↔ POV 축 역산)
- 전환 순간 위치 핸드오프(궤도상 수 미터 뒤 → 눈높이 보간)
- Brain 기본 블렌드를 Cut 으로 임시 교체 후 원복
- 진입/복귀 히스테리시스와 궤도 도착 게이트
- 외부에서 우선순위/Solo 로 화면이 바뀐 경우의 상태 역동기화

안 C 는 전환을 **`CameraDistance` 하나의 연속 변화**로 만들어 위 다섯 항목을 전부 불필요하게 한다. 대가는 PRD §10 의 C1·C2 이며, 이를 수용하기로 결정했다.

### 3.3 파이프라인 검증

`CinemachineVirtualCamera.CalculateNewState` 는 파이프라인 컴포넌트 유무와 무관하게 Body~Finalize 전 스테이지에 대해 확장 콜백을 호출한다. 따라서 Aim 컴포넌트가 없어도 탑뷰 확장과 충돌 확장이 정상 동작한다.

```csharp
// CinemachineVirtualCamera.cs (2.10.3)
if (m_ComponentPipeline == null)
    for (var stage = Stage.Body; stage <= Stage.Finalize; ++stage)
        InvokePostPipelineStageCallback(this, stage, ref state, deltaTime);
```

---

## 4. Cinemachine 파이프라인 매핑

### 4.1 Body — `Cinemachine3rdPersonFollow`

```
root     = 피벗 위치 (= 캐릭터 루트 + (0, 어깨높이, 0) — §5.2)
heading  = 피벗 회전의 yaw 성분
shoulder = root + heading * ShoulderOffset      (y 는 항상 0, x 는 CameraSide 로 좌우 반전 보간)
hand     = shoulder + 피벗회전 * (0, VerticalArmLength, 0)
camPos   = hand - 피벗forward * CameraDistance
RawOrientation = 피벗 회전
```

이 식에서 **`CameraDistance = 0`, `VerticalArmLength = 0`, `ShoulderOffset = (0, 0, 0)`, `CameraSide = 0.5`, 피벗 높이 = 눈높이** 이면 `camPos = 캐릭터 루트 + (0, 눈높이, 0)` 이 되어 정확히 1인칭 눈 위치가 된다. 즉 1인칭은 별도 카메라가 아니라 **같은 식의 극한값**이다(§8).

**어깨 높이를 `ShoulderOffset.y` 가 아니라 피벗이 지는 이유.** `heading` 은 yaw 성분만이므로
`heading * (x, y, z) == heading * (x, 0, z) + (0, y, 0)` 이 성립하고, 높이를 어느 쪽에서 더해도
`camPos` 는 같다. 달라지는 것은 `root` 뿐인데, `root` 는 `ResolveCollisions(root, hand, ...)` 의
**충돌 스윕 시작점**이기도 하다. `root` 가 캐릭터 발바닥이면 반지름 `CameraRadius * 1.05` 구가
지면 콜라이더와 겹친 채 스윕이 시작되고, PhysX 는 그 초기 겹침을 `distance 0` · `point (0,0,0)` ·
`normal = -dir` 로 돌려준다. Cinemachine 은 이를 유효한 히트로 받아 `hitInfo.point + normal * radius`
(≈ 월드 원점)로 보정량을 계산하므로 hand 가 지면 아래로 끌려 내려가고, 다음 스윕은 그 지점에서
출발해 오염이 되풀이된다. 결과는 **카메라가 몸통에 달라붙거나 지면을 파고드는 현상**이며 캐릭터가
월드 원점에서 멀수록 심해진다. 높이를 피벗으로 옮기면 스윕 시작점이 가슴 높이가 되어 이 경로가
사라진다. `vcam.LookAt`(= `state.ReferenceLookAt`) 기준점도 같이 올라가 `USGCinemachineCollider`
의 시야선 판정이 발밑이 아닌 가슴을 기준으로 돈다.

### 4.2 Aim — 없음

`Cinemachine3rdPersonFollow.PositionCamera` 는 `curState.RawOrientation = targetRot` 로 Follow 타깃 회전을 최종 회전으로 내보낸다. 따라서 POV 같은 Aim 컴포넌트를 두면 회전 소스가 둘이 되어 매 프레임 동기화가 필요하고, 한 프레임이라도 어긋나면 카메라가 옆을 본다. Aim 을 비우면 **피벗 회전이 유일한 회전 소스**가 된다.

부작용: Aim 컴포넌트가 없으므로 `state.BlendHint |= IgnoreLookAtTarget` 가 설정된다. 다른 카메라와 블렌드할 때 LookAt 중심 호를 그리지 않는다(의도한 동작).

`vcam.LookAt` 은 회전용이 아니라 `state.ReferenceLookAt` 을 채우기 위해 피벗으로 설정한다. `USGCinemachineCollider` 가 시야선 유지 계산에 이 값을 요구한다.

### 4.3 확장 순서

확장은 스테이지 순서로 호출되므로 다음이 보장된다.

| 스테이지 | 확장 | 역할 |
|---|---|---|
| Body | `PositionShakeExtension` | `PositionCorrection` 에 흔들림 가산 |
| Body / Aim | `USGCinemachineCollider` | `PositionCorrection` 에 충돌 회피 변위 가산 |
| Finalize | `PlayerCameraTopViewExtension` | `RawPosition` / `RawOrientation` / `Lens` 를 탑뷰 해와 섞음 |

탑뷰 확장은 **`Raw*` 만** 섞고 `PositionCorrection` / `OrientationCorrection` 은 건드리지 않는다. 그래야 흔들림이 탑뷰에서도 유지된다.

---

## 5. 피벗 설계

### 5.1 필요성

`Cinemachine3rdPersonFollow` 는 리그를 **Follow 타깃의 회전**으로 세운다. 캐릭터를 직접 Follow 하면 카메라가 캐릭터 회전에 묶여 오빗(PRD FR-10)이 불가능하다.

피벗을 두면 카메라 회전과 캐릭터 회전이 분리되고, 두 시점이 아래 한 줄 차이로 정리된다.

| 시점 | 피벗 | 캐릭터 |
|---|---|---|
| 오빗 | 입력으로 회전 | 이동 방향 |
| 스트레이프 · 1인칭 | 입력으로 회전 | 피벗 방향(= 카메라 방향 모드) |

### 5.2 생성 · 관리

| 항목 | 구현 |
|---|---|
| 이름 | `__<카메라이름>_Pivot` |
| 부모 | `CharacterVo.GetCameraTarget()` (캐릭터 루트) 또는 임의 타깃 |
| position | 매 Update `타깃.position + Vector3.up * 어깨높이` — 어깨높이는 어깨 ↔ 눈높이 보간값(`ResolveRigOffset`). 부모 스케일·기울기에 흔들리지 않도록 **월드 위치로 기록**한다(리그도 월드 up 기준으로 푼다) |
| rotation | 매 Update `Quaternion.Euler(_currentPitch, _currentYaw, 0)` — **월드 회전을 직접 기록**하므로 부모 회전에 영향받지 않는다 |
| hideFlags | `DontSave` (런타임 전용) |
| 파괴 | `VoOnDestroyImpl` 에서 `Destroy` |
| 타깃 교체 | `AttachToTarget` 이 `SetParent` 로 이동. 신규 타깃일 때만 초기 yaw 를 타깃 forward 기준으로 재설정 |

---

## 6. 프레임 실행 순서 계약

**피벗 회전과 리그 파라미터는 반드시 Update 에서 기록한다.**

`CinemachineBrain` 은 `m_UpdateMethod = LateUpdate` 로 설정되며(초기화 시 강제) LateUpdate 에서 파이프라인을 돌린다. VO 의 회전 적분을 LateUpdate 에 두면 Brain 과의 실행 순서가 스크립트 순서에 의존해 1프레임 지연 또는 지터가 발생한다.

| 단계 | 실행 위치 | 근거 |
|---|---|---|
| 디바이스 입력 읽기 | Update (`HandleInput`, Live 일 때만) | 베이스 템플릿 규약 |
| 회전 적분 · 줌 보간 · 피벗 기록 · 리그 반영 | Update (`VoTick`, Live 무관) | Brain 보다 먼저 |
| 파이프라인 계산 | LateUpdate (Brain) | Cinemachine |
| 모델 숨김 동기화 | LateUpdate (`VoLateTick`) | Live 전환 후 상태 정리 |

입력 읽기와 적분을 분리한 이유: 적분에 Live 게이트를 걸면 `IsLive` 가 한 프레임 어긋날 때 회전이 통째로 멈춘다.

---

## 7. 시점 판정 상태 기계

### 7.1 상태 변수

| 변수 | 의미 |
|---|---|
| `_targetDistance` | 목표 카메라 거리(입력이 직접 바꾼다) |
| `_currentDistance` | 보간된 실제 거리(리그에 들어가는 값) |
| `_topViewWeightTarget` | 탑뷰 목표 가중치 (0 / 1) |
| `_topViewWeight` | 보간된 탑뷰 가중치 |
| `_currentViewMode` | 화면에 실제로 반영된 시점 |
| `_viewMode` | 직렬화 필드. 시작 시점이자 런타임에는 현재 시점의 거울 |

### 7.2 판정 규칙

```
ResolveViewMode():
    if _topViewWeightTarget > 0.5      → TopView
    if 현재 FirstPerson                 → _currentDistance >= ExitDistance ? ThirdPerson : FirstPerson
    else                                → _currentDistance <= EnterDistance ? FirstPerson : ThirdPerson
```

진입(0.05m)과 이탈(0.35m) 임계를 분리한 히스테리시스로 경계 진동을 막는다(PRD FR-03).

탑뷰가 아닌데 1인칭도 아니면 3인칭이다. 즉 **시점은 파생값이며 별도 플래그가 없다.** 그래서 휠 · 핀치 · API · 인스펙터 어느 경로로 거리가 바뀌어도 같은 판정과 같은 부수효과를 거친다(PRD FR-04).

### 7.3 줌 보간

```
_currentDistance = |target - current| <= 0.002
    ? target
    : Lerp(current, target, deltaTime / ZoomSettleTime)
```

`Lerp` 는 목표에 정확히 도달하지 않으므로 임계 안에 들어오면 스냅한다. 스냅하지 않으면 1인칭 진입 임계를 영원히 넘지 못하고 보간이 매 프레임 계속 돈다.

### 7.4 전환 부수효과 (`OnViewModeChanged`)

정확히 1회 실행된다.

1. 전환 프레임의 입력 델타 폐기(`_skipAxisThisFrame`, 회전 상태 초기화)
2. 탑뷰 진입 시 프레이밍 초기화(`ResetFraming`)
3. 캐릭터 방향 모드로 들어가면 facing 즉시 정렬
4. 모델 숨김 상태 재평가
5. `CameraModeChanged` 이벤트 발행

### 7.5 `ApplyViewMode(mode, immediate)`

| mode | 동작 |
|---|---|
| `TopView` | `_topViewWeightTarget = 1`, 프레이밍 초기화 |
| `FirstPerson` | `_topViewWeightTarget = 0`, `_targetDistance = max(DistanceMin, 0)`. DistanceMin 이 진입 임계보다 크면 경고 로그 |
| `ThirdPerson` | `_topViewWeightTarget = 0`, `_targetDistance = Clamp(직전거리, max(DistanceMin, ExitDistance), DistanceMax)` |

3인칭 복귀 시 **직전 거리를 우선 유지**하므로 탑뷰를 다녀와도 줌이 초기값으로 리셋되지 않는다(PRD FR-06).

`immediate = true` 면 보간 없이 스냅하고 그 자리에서 판정·부수효과까지 수행한다(초기화 · `SetViewModeImmediate`).

---

## 8. 1인칭 수렴 (리그 보간)

### 8.1 블렌드 계수

```
FirstPersonBlend = 1 - Clamp01(_currentDistance / FirstPersonBlendDistance)
```

거리 `FirstPersonBlendDistance`(1.2m) 이상 = 0(순수 3인칭), 0m = 1(1인칭).

### 8.2 리그 보간

`ResolveRigOffset` 이 보간 결과를 피벗 높이(y)와 리그 오프셋(x/z)으로 쪼갠다(§4.1).

| 파라미터 | blend 0 | blend 1 |
|---|---|---|
| 피벗 높이 | `_shoulderOffset.y` | 눈높이 오프셋의 y(§8.4) |
| `ShoulderOffset` | `(_shoulderOffset.x, 0, _shoulderOffset.z)` | `(0, 0, 눈높이 오프셋의 z)` |
| `CameraSide` | `_cameraSide` (숄더 off 면 0.5) | 0.5 (중앙) |
| `VerticalArmLength` | `_verticalArmLength` | 0 |
| `CameraDistance` | `_currentDistance` | `_currentDistance` (= 0) |

### 8.3 pitch 범위 보간

```
CurrentPitchMax = Lerp(_pitch.Max, _firstPersonPitch.Max, blend)     //  70 →  70
CurrentPitchMin = Min(Max(Lerp(_pitch.Min, _firstPersonPitch.Min, blend),   // -40 → -70
                          GroundClearancePitchMin),
                      CurrentPitchMax)
```

줌인할수록 위아래 시야가 자연스럽게 넓어진다. 시점 플래그로 범위를 갈아끼우면 전환 프레임에 pitch 가 튀지만, 보간하면 그런 순간이 없다.

### 8.3.1 지면 여유 pitch 하한 (`GroundClearancePitchMin`)

§4.1 의 식에서 카메라 높이만 남기면 다음과 같다.

```
camPos.y - 타깃.y = 피벗높이 + _verticalArmLength * cos(pitch) + 거리 * sin(pitch)
```

`_pitch.Min`(-40°) 만으로는 이 값이 음수가 되는 것을 막지 못한다. 기본값(피벗높이 1.4m · 거리 4m)
에서 pitch 가 **-20.5° 아래로 가면 카메라가 지면 밑**이고(아래 `cos` 항 무시 기준), 거리 8m 에서는
-10° 만 넘어도 그렇다. 그래서 `_minGroundClearance`(기본 0.3m) 만큼 여유를 남기는 하한을 거리에서
역산한다.

```
GroundClearancePitchMin = asin(Clamp((_minGroundClearance - 피벗높이) / max(_currentDistance, ε), -1, 1))
```

`cos` 항은 pitch 범위(±90° 안)에서 항상 카메라를 위로 올리므로 버리면 안전한 쪽으로 남는다.

피벗높이 1.4m · 여유 0.3m 기준:

| 거리 | 하한 |
|---|---|
| 8m | -7.9° |
| 4m | -16.0° |
| 1.2m | -66.4° |
| ≈0m (1인칭) | -90° (= 제약 없음) |

멀리서 볼수록 자동으로 덜 올려다보게 되고, 1인칭 구간에서는 제약이 사라진다. `_minGroundClearance = 0`
이면 비활성이며, 지면 관통 방지는 콜라이더 회피(§13)에만 의존한다.

pitch 허용 범위가 **거리에 의존**하므로 시선 입력이 없어도 줌만으로 범위를 벗어날 수 있다.
`VoTick` 은 `UpdateZoom` 직후 `ClampPitchToCurrentRange` 로 매 프레임 다시 조인다.

### 8.4 눈높이 해석 (`ResolveEyeOffset`)

```
1) 휴머노이드 Animator → GetBoneTransform(HumanBodyBones.Head)
2) 실패 시 ModelRoot 하위에서 _headBoneName 이름 일치 탐색(대소문자 무시)
3) 실패 시 _headOffset 반환 (경고 로그 1회)

성공 시: (0, boneWorldY - targetWorldY + _headBoneOffset.y, _headBoneOffset.z)
```

- **본에서 높이만 읽는다.** 본의 월드 x/z 는 애니메이션마다 흔들려 카메라가 떨린다.
- `x` 는 쓰지 않는다. 1인칭에서 `CameraSide` 가 0.5 로 수렴해 좌우 오프셋이 상쇄된다(PRD C3).
- 본 캐시는 캐릭터 인스턴스 단위로 유지하고, 캐릭터가 바뀌거나 `SetHeadBoneName` 호출 시 무효화한다.

---

## 9. 탑뷰 프레이밍 알고리즘

[PlayerCameraTopViewExtension.cs](../../Runtime/3_VWorld/Behaviours/Mono/PlayerCameraTopViewExtension.cs) 가 `Stage.Finalize` 에서 수행한다.

### 9.1 처리 순서

```
1. rotation = Euler(Pitch, Yaw, 0)
2. UpdateFocus()  — 데드존 추적 + 담핑 → _focus  (프레이밍 FOV = Lerp(현재, Fov, Weight))
3. focus = _focus + PanOffset
4. if UseBounds: focus.xz 를 Bounds 에 클램프      ← 팬을 더한 뒤 클램프하므로 팬으로도 영역을 못 벗어난다
5. position = focus - rotation * forward * Distance
6. RawPosition    = Lerp (RawPosition,    position, Weight)
   RawOrientation = Slerp(RawOrientation, rotation, Weight)
   Lens.FieldOfView = Lerp(현재, Fov, Weight)
```

`Weight <= 0` 또는 `Target == null` 이면 즉시 반환해 플레이어뷰에 전혀 개입하지 않는다.

2단계에 넘기는 FOV 가 `state.Lens.FieldOfView` 가 아니라 **섞은 뒤의 값**인 이유: 6단계에서 실제로
내보내는 FOV 로 재야 데드존이 화면과 일치한다. `state.Lens` 는 아직 플레이어뷰 FOV(`_fov`)다.

### 9.2 데드존 (`UpdateFocus` · `ResolveDeadZonePush`)

**판정 기준점은 `_focus` 가 아니라 팬·영역 제한을 적용한 값이다.**

```
anchor = _focus + PanOffset
if UseBounds: anchor = ClampToBounds(anchor)
```

`_focus` 를 그대로 쓰면 (1) 팬 중이거나 영역 제한이 걸린 프레임에 판정 기준이 화면과 어긋나 캐릭터가
그대로 프레임을 벗어나고, (2) 영역 밖 타깃을 따라 `_focus` 가 영역 밖으로 무한히 밀려나 되돌아올 때
그 양을 되감는 동안 카메라가 멈춘다(적분 와인드업). 매 프레임 클램프된 anchor 에서 다시 출발하고
저장할 때 `PanOffset` 을 빼므로 두 문제가 함께 사라진다.

**데드존 판정은 지면 거리로 미리 환산하지 않고 화면(뷰포트) 좌표에서 푼다.** 지면을 앞뒤로 움직이면
화면 세로 위치와 **카메라까지의 거리(depth)가 함께** 바뀌기 때문이다. `halfHeight/sin(Pitch)` 같은
지면 거리 한계는 이 depth 변화를 빼먹어, 화면 아래쪽(카메라에 가까워지는 쪽)은 의도보다 더 나가고
위쪽은 덜 나간다. 아래쪽에 있는 동안에는 depth 가 줄어 좌우 배율까지 커지므로 가로 데드존도 함께 샌다.

주시점을 Δ 만큼 옮기면 카메라도 정확히 Δ 만큼 따라가므로(`position = focus - 시선·Distance`) 타깃의
카메라 기준 좌표는 `-Δ` 만큼 움직인다. roll 이 0 이라 지면축과 카메라축이 직교로 맞물려,
`Δ = a·groundRight + b·groundForward` 에 대해 성분이 이렇게 정리된다.

```
x, u, depth = dot(타깃 - 카메라, cameraRight / cameraUp / cameraForward)

right   성분 : x     - a
up      성분 : u     - b·sin(Pitch)
forward 성분 : depth - b·cos(Pitch)

edgeY = tan(fov/2) * DeadZone.y            edgeX = tan(fov/2) * aspect * DeadZone.x
데드존 안 ⟺ |up 성분| <= edgeY · forward 성분  그리고  |right 성분| <= edgeX · forward 성분
```

좌우 이동은 depth 를 바꾸지 않으므로 **세로 → 가로** 순서로 풀면 반복 없이 정확한 해가 나온다.

```
u > +edgeY·depth :  b = (u - edgeY·depth) / (sin - edgeY·cos)     // 분모 <= 0 이면 위쪽 경계가
u < -edgeY·depth :  b = (u + edgeY·depth) / (sin + edgeY·cos)     // 지평선 밖 → 초과 불가, skip
|x| > edgeX·(depth - b·cos) :  a = x - sign(x) · edgeX·(depth - b·cos)
Δ = groundRight·a + groundForward·b
```

위쪽 경계의 분모 `sin - edgeY·cos = cos·(tan(Pitch) - tan(fov/2)·DeadZone.y)` 가 0 이하라는 것은
데드존 위쪽 변이 지평선 위에 있다는 뜻이고, 그러면 지면 위 타깃은 그 변을 넘을 수 없으므로 밀지 않는다.
아래쪽 분모는 `sin`·`cos` 가 모두 양수라 항상 양수다(`Pitch` 는 5° 이상으로 클램프한다).

```
desired = anchor + Δ
desired.y = target.y                       // 높이는 항상 타깃 추종
_focus = Lerp(anchor, desired, deltaTime / Damping) - PanOffset
```

데드존 안이면 `Δ == 0` 이라 카메라가 멈춘다(PRD FR-31). 영역 끝에서는 4단계 클램프가 걸려 카메라는
멈추고 캐릭터만 화면 가장자리로 이동한다(PRD FR-32).

`_hasFocus == false` 또는 `deltaTime < 0` (상태 리셋 프레임)이면 보간 없이 타깃에 스냅한다.

**정지 상태에서는 네 변 모두 정확히 `DeadZone` 비율에 걸린다.** 남는 초과분은 담핑 지연뿐이며
(이동 속도 × `Damping` 만큼 월드 공간에서 뒤처진다) 화면 아래쪽에서 depth 가 작아 더 크게 보인다.
기본값(FOV 60 · Distance 20 · Pitch 60 · DeadZone 0.6 · Damping 0.3)에서 6m/s 이동 시 화면 좌표
기준 최악값은 아래쪽 0.79 · 위쪽 0.68 · 좌우 0.68 이고, 12m/s(질주) 아래쪽은 1.0 을 살짝 넘는다.
이 구간은 알고리즘이 아니라 `_topViewDamping` · `_topViewDeadZone` 튜닝 대상이다.

### 9.3 팬

VO 가 화면 드래그 픽셀을 지면 이동으로 환산해 `PanOffset` 에 누적한다.

```
worldPerPixel = 2 * tan(TopViewFov/2) * TopViewDistance / Screen.height
move = (-groundRight * dx - groundForward * dy) * worldPerPixel * PanSpeed
```

부호를 음수로 둬 "지면을 잡아 끄는" 감각을 만든다. `ResetFraming()` 이 주시점과 팬을 함께 초기화한다.

이 환산은 §9.2 와 달리 depth 변화와 `sin(Pitch)` 를 무시한 근사다(세로 드래그가 커서를 정확히 따라오지
않는다). 데드존과 달리 "느낌" 파라미터라 `PanSpeed` 로 흡수하고 있으며, 정확히 맞추려면 §9.2 와 같은
방식으로 화면 좌표에서 역산해야 한다(§20 후속 작업).

### 9.4 기즈모

`#if UNITY_EDITOR && VULCANUS_EDITOR` 아래 `OnDrawGizmosSelected` 로 영역 사각형(높이 0.05m)과 플레이 중 주시점 구를 그린다.

---

## 10. 입력 처리

### 10.1 구조

```
HandleInput()  (Live 일 때만)
 ├─ 서버 / 입력잠금 / 시스템락  → 입력 중단 + 커서 락 해제
 ├─ 모바일  → UpdateMobileInput()
 └─ PC      → UpdateWindowsInput()
                ├─ 탑뷰      : 팬 + 휠 줌
                └─ 플레이어뷰 : Drag / Always 시선 + 휠 줌
```

### 10.2 시선 적분

`UpdateRotation()` 이 프레임워크 기존 카메라와 동일한 지연 감쇠를 적용한다.

```
laggingRatio = clamp01(deltaTime / 0.08)
delta        = _preVelocity + 입력
_velocity    = Lerp(0, delta, laggingRatio)
_preVelocity = Lerp(0, delta, 1 - laggingRatio)

_currentYaw   = Repeat(_currentYaw + _velocity.x + 180, 360) - 180
_currentPitch = Clamp(_currentPitch - _velocity.y, CurrentPitchMin, CurrentPitchMax)   // Invert 시 부호 반전
```

pitch 는 **+ 가 내려다보기**(Unity euler x)이므로 마우스 위 이동에 대해 부호를 뒤집는다.

### 10.3 감도 상수

| 상수 | 값 | 용도 |
|---|---|---|
| `WIN_ROTATE_X/Y` | 3 | PC 마우스 축 → 도 |
| `MOBILE_ROTATE_X/Y` | 0.12 | 터치 픽셀 → 도 |
| `DEFAULT_SPEED_COMPENSATION` | 1.8 | 드래그/터치 보정(Always 모드는 1) |
| `DAMPING` | 0.08 | 시선 지연 감쇠 시정수 |
| `MAX_RAW_AXIS` | 30 | 포커스/워프 이상 델타 폐기 임계 |
| `WHEEL_NOTCH` | 10 | `Mouse ScrollWheel` 한 칸(0.1) → 1 |
| `PINCH_ZOOM_SCALE` | 0.02 | 핀치 픽셀 → 휠 감각 |
| `TOP_VIEW_ZOOM_SCALE` | 4 | 탑뷰 줌 배율 |

`_zoomSpeed` 는 **휠 한 칸당 거리 변화(m)** 로 정의한다.

### 10.4 커서 처리

| 모드 | 처리 |
|---|---|
| `Drag` (PC) | 드래그 시작 시 Windows `ClipCursor` 로 하드웨어 커서를 1x1 영역에 핀. 전역 상태이므로 정적 reference-count 로 관리하고 마지막 해제 때만 원본 복원 |
| `Always` (PC) | `Cursor.lockState = Locked`, `Cursor.visible = false` |
| 1인칭 진입 | `_firstPersonForcesAlwaysLook` 이면 실효 모드가 `Always` 로 바뀐다(`EffectiveLookInputMode`) |

해제 경로: 포커스 상실, dormant 전환, 시점 전환, 입력 잠금, UI 위, VO 파괴.

### 10.5 UI 가드

`GFContext.UIServiceVo.IsUIOver` 로 판정하고, `_uiCameraControlExclusions` 목록이 있으면 예외 허용 오버로드를 쓴다. 터치는 `fingerId` 비트마스크(`_lockRotation`)로 손가락별 잠금을 관리한다.

---

## 11. 캐릭터 조작 연동

### 11.1 회전 주체 매핑

```
TopView                    → CharacterRotateMode.MoveDirection
FirstPerson                → CharacterRotateMode.CameraDirection
ThirdPerson + Strafe       → CharacterRotateMode.CameraDirection
ThirdPerson + Orbit        → CharacterRotateMode.MoveDirection
```

`CameraDirection` 모드에서는 `CharacterVo` 가 매 tick 카메라 방향을 직접 읽어 몸을 맞추므로, 카메라 쪽에서 매 프레임 `SetTargetVector` 를 호출할 필요가 없다(기존 3인칭 카메라의 델타 누적 방식보다 단순하고 진동이 없다).

### 11.2 적용 조건

- `IsLive` 일 때만 적용한다. dormant 인 카메라가 캐릭터 facing 을 건드리면 화면을 잡고 있는 다른 카메라와 서로 덮어쓴다.
- `_appliedRotateMode` 로 변경 시에만 호출한다.
- 캐릭터가 아직 없으면 `_appliedRotateMode = null` 로 비워 다음 프레임에 재시도한다.
- Live 로 복귀할 때(`OnBecameLive`) `_appliedRotateMode` 를 비워 다른 카메라가 바꿔 놓은 모드를 다시 건다.

### 11.3 진입 정렬

`CameraDirection` 모드로 들어가는 순간 `SetCharacterFacing(CameraPlanarForward)` 로 즉시 정렬한다. 정렬하지 않으면 첫 입력까지 몸이 엉뚱한 방향을 보고, 1인칭에서는 눈 오프셋이 캐릭터 로컬 기준이라 그 사이 눈 위치가 호를 그린다.

---

## 12. 모델 숨김

### 12.1 방식

`CharacterVo.SetModelVisible` 은 하위 **모든** 렌더러를 대상으로 하므로 무기 제외를 표현할 수 없다. 그래서 통합 VO 안에서 같은 원리로 직접 구현한다(기존 API 는 수정하지 않음).

```
대상 = ModelRoot 하위 Renderer 전체 - (_modelHideExclusions 하위)
원래 shadowCastingMode == Off  → renderer.enabled = false      (없던 그림자가 생기지 않게)
그 외                          → shadowCastingMode = ShadowsOnly (그림자 유지)
```

원래 상태(`shadowCastingMode`, `enabled`)를 `Dictionary<Renderer, HiddenRendererState>` 에 저장해 복구한다.

### 12.2 조건과 복구

```
shouldHide = IsLive && !IsServer && _targetMyPlayer
             && _hideMyModelInFirstPerson
             && _currentViewMode == FirstPerson
```

`VoLateTick` 에서 매 프레임 평가하되 상태가 같으면 즉시 반환한다. 제외 목록이 바뀌면 이미 감춘 집합이 낡으므로 `ShowMyModel()` → `ApplyMyModelVisibility()` 순으로 재계산한다(`RefreshModelHiding`). `VoOnDestroyImpl` 에서 반드시 복구한다.

---

## 13. 충돌 회피

| 방식 | 구현 | 비고 |
|---|---|---|
| `None` | 회피 없음 | |
| `RigCollision` (기본) | `Cinemachine3rdPersonFollow` 내장(`CameraCollisionFilter`, `CameraRadius`, `IgnoreTag`) | root→hand→camera 순으로 해소하므로 스프링 암에 적합 |
| `CameraCollider` | `USGCinemachineCollider` 활성 | `state.ReferenceLookAt`(= 피벗) 기준으로 시야선을 잡는다 |

**스윕 시작점은 지면 위에 있어야 한다.** 두 방식 모두 `root`(= 피벗) 에서 캐스트를 시작한다.
피벗이 캐릭터 발바닥에 있으면 스윕이 지면 콜라이더와 겹친 채 시작해 보정이 오염되고, 카메라가
몸통에 달라붙거나 지면을 파고든다. 그래서 어깨 높이를 피벗이 진다(§4.1).

**`_collisionLayer` 에 지면 레이어가 들어 있어야 한다.** 기본값은 `Default`(1) 하나뿐이므로 지면을
별도 레이어로 쓰는 프로젝트에서는 회피가 걸리지 않는다. 이 경우에도 카메라가 지면 밑으로 내려가지
않도록 §8.3.1 의 pitch 하한이 마지막 방어선이 된다.

**두 방식을 동시에 켜지 않는다.** 각각 `PositionCorrection`/리그 위치를 보정하므로 함께 켜면 서로 덮어써 떨린다.

자동 비활성 조건:

- **1인칭** — 카메라가 캐릭터 안쪽에 있어 계속 밀려나며 떨린다.
- **탑뷰** — 확장이 최종 위치를 덮어쓰므로 회피 결과가 의미 없다.

구현상 `LayerMask` 와 `int` 는 서로 암시적 변환이 있어 삼항 연산자에서 타입이 모호해진다. `(LayerMask)0` 로 명시 캐스트한다.

---

## 14. 에디터 연동

### 14.1 실시간 반영 규약

기존 카메라 에디터와 동일하다.

| 환경 | 경로 |
|---|---|
| 에디트 모드 | `OnValidate` 에서 값 정합성 보정 + `EditorApplyLens/Rig/TopView` 전체 프리뷰 |
| 플레이 모드 | 커스텀 인스펙터가 필드별 `VPropertyField(onChanged:)` 로 해당 `EditorApply*` 만 호출 |

플레이 중에 무관한 값이 함께 스냅되지 않도록 필드별로 나눈다.

| `EditorApply*` | 반영 대상 |
|---|---|
| `EditorApplyLens` | FOV / Orthographic |
| `EditorApplyViewMode` | 시점 전환 |
| `EditorApplyRig` | 어깨 · 팔 길이 · 거리 · 댐핑 · 충돌 |
| `EditorApplyRotation` | yaw / pitch / pitch 범위 / 지면 여유(§8.3.1) |
| `EditorApplyZoom` | 거리 및 범위 |
| `EditorApplyTopView` | 탑뷰 전 파라미터(기즈모 포함) |
| `EditorApplyModelVisibility` | 모델 숨김 재계산 |

모두 `#if UNITY_EDITOR && VULCANUS_EDITOR` 로 감싼다.

### 14.2 인스펙터 구성

`Virtual Camera`(Priority/Follow/LookAt, 베이스 제공) + `View` · `Look Input` · `Third Person` · `Shoulder View` · `First Person` · `Top View` · `Collision` 7개 `VFoldout`.

경고: `Distance Min > First Person Enter Distance` 이면 줌만으로 1인칭이 되지 않으므로 `HelpBox` 를 표시한다(`TrackPropertyValue` 로 두 프로퍼티 변경을 추적).

**시점 전환 버튼 (`View` 폴드아웃).** 플레이 중 `Third` / `First` / `Top` 버튼으로 `SetViewMode()` 를
직접 호출한다(`Immediate` 토글이 켜져 있으면 `SetViewModeImmediate()`). `_viewMode` 드롭다운을 쓰지 않는
이유: 그 필드는 `UpdateViewModeState` 가 매 프레임 실제 시점으로 덮어쓰는 **출력**이라, 1인칭을 고르면
거리가 0 으로 보간되는 동안 판정이 아직 3인칭이어서 드롭다운 값이 되돌아가며 튄다. 현재 시점은
`GetViewMode()` 를 읽어 읽기 전용으로 따로 보여준다. 플레이 모드 진입/이탈은 인스펙터를 다시 만들지
않으므로 `schedule.Execute(...).Every(200)` 으로 활성 상태를 맞춘다.

**범위 필드 한 행 표시 (`VMinMaxField`).** §16.1 의 `MinMax` / `RangedFloat` 는 폴드아웃이 아니라
`라벨  [ 값 ] Min [ ] Max [ ]` 한 행으로 그린다. 진입점은 `PropertyUIFactory` 의 Generic 분기이며,
서브라벨은 `[MinMaxLabels]` 로 덮어쓴다(`[Min]` 과 같은 `FieldInfo` 경로).

| 폴드아웃 | 필드 | 그려지는 행 |
|---|---|---|
| Third Person | `_pitch` | `Pitch  [15]  Min [-40]  Max [70]` |
| Third Person | `_distance` | `Distance  [4]  Min [0]  Max [8]` |
| First Person | `_firstPersonPitch` | `First Person Pitch  Min [-70]  Max [70]` |
| First Person | `_firstPersonSwitchDistance` | `First Person Switch Distance  Enter [0.05]  Exit [0.35]` |
| Top View | `_topViewDistance` | `Top View Distance  [20]  Min [8]  Max [40]` |

칸은 `VFloatField` 를 그대로 써서 테마 · Undo · 프리팹 override 바가 일반 필드와 같게 따라온다.
다만 기본 USS 가 라벨 35% / 입력 65% 로 고정돼 있어 한 행에 둘 이상 넣으면 라벨이 잘리므로, 서브라벨
폭만 덮어쓰고(가장 긴 라벨 기준으로 맞춰 행이 여러 개여도 입력 칸이 세로 정렬된다) 입력이 남는 폭을
먹게 한다. `RangedFloat` 의 첫 칸은 `[MinMaxLabels("", "Min", "Max")]` 로 **서브라벨을 비운다** — 행
라벨이 이미 그 값을 설명하고, 좁은 인스펙터에서 3칸의 입력 폭을 확보해야 한다. 행 라벨 폭 35% ·
들여쓰기 15px 는 일반 필드와 같은 값을 `VMinMaxField` 의 공개 상수로 둬 세로줄이 어긋나지 않게 한다.

`[Min]` 은 float / int 필드에만 붙일 수 있어 이 타입에는 못 쓴다. 하한은 `NormalizeRanges()` 가
`WithFloor()` 로 건다(§16.1).

**런타임 읽기 전용 표시 (`CreateRuntimeStateView`).** 직렬화 필드는 authoring 값이라 화면에 반영된
값과 다르다. `IMGUIContainer` + `DisabledScope` 로 플레이 중 실제 값을 보여준다.

| 행 | 출처 | 왜 필요한가 |
|---|---|---|
| View Mode | `GetViewMode()` | `_viewMode` 는 전환 중 값이 튄다(위) |
| Yaw / Pitch | `GetYaw()` / `GetPitch()` | `_currentYaw` / `_currentPitch` 는 직렬화되지 않는다 |
| Distance | `GetDistance()` + `GetTargetDistance()` | 감쇠 2단계라 한 칸으로 표현 불가 |
| Effective Pitch Range | `GetEffectivePitchRange()` | `_pitch.Min`(-40) 과 실제 하한(-16)이 왜 다른지 보인다(§8.3.1) |
| Top View Distance | `GetTopViewDistance()` | 휠/핀치로 바뀐 런타임 값 |

### 14.3 `Reset()` — 컴포넌트 자동 구성

컴포넌트를 새로 붙였을 때 다음을 구성한다.

1. `CinemachineVirtualCamera` (Priority = `ACTIVE_PRIORITY`, RoundRobin standby, Near 0.1 / Far 5000)
2. Body = `Cinemachine3rdPersonFollow` + 기본값 주입
3. **Aim 스테이지 제거** — 타입을 모르므로 제네릭 `DestroyCinemachineComponent<T>` 를 쓸 수 없다. `DestroyImmediate` 후 `InvalidateComponentPipeline()` 으로 파이프라인 캐시를 무효화한다.
4. `PlayerCameraTopViewExtension`, `PositionShakeExtension`, `USGCinemachineCollider` 추가
5. `_useEnhancedInspector = true`

런타임에는 `EnsureCinemachineComponents()` 가 구 프리팹에 빠진 부품을 보강한다. `OnValidate` 경로에서는 호출하지 않는다(`AddComponent` 가 SendMessage 경고를 낸다).

### 14.4 생성 메뉴

`VulcanusStaticMenu.VulcanusObject.cs` 에 `Player Camera` 항목 추가 (`GameObject/Vulcanus/VObject/Player Camera`, 커맨드바 1531/2431, 컨텍스트 509). 기본 이름 `New PlayerCamera`.

---

## 15. `CameraServiceVo` 통합

통합 카메라는 한 대가 세 시점을 모두 제공하므로 "카메라 종류 = 모드" 라는 기존 전제가 깨진다. 다음과 같이 확장했다.

| 함수 | 변경 |
|---|---|
| `ResolveModeName` | 통합 카메라면 **종류가 아니라 현재 시점**으로 답한다(`ResolvePlayerCameraModeName`) |
| `FindControllerByMode` | 모드 문자열을 인자로 받도록 변경(정규화는 호출부로 이동). 전용 카메라가 없으면 통합 카메라를 후보로 반환(`FreeCamera` 제외) |
| `SetCameraMode` | 대상이 통합 카메라면 우선순위 스왑 대신 `SetViewMode` + `SetCameraActive(true)` 로 처리 |

이렇게 해야 문자열 API 로 전환해도 거리 보간과 부수효과가 휠 조작과 동일하게 따라온다. 기존 3인칭↔1인칭 짝(`ResolvePairOwner`) 경로는 손대지 않았다.

Live 판정 · 우선순위 규약(`ACTIVE_PRIORITY` 30 / `INACTIVE_PRIORITY` 1) · `LiveStateChanged` 는 `CameraControllerVo` 를 그대로 상속하므로 `FreeCamera` 등 다른 카메라와의 관계는 기존과 동일하다(PRD FR-45).

---

## 16. 파일 구성 및 공개 API

### 16.1 파일

| 파일 | 책임 |
|---|---|
`PlayerCameraControllerVo.cs` | `PlayerCameraDefs` 열거형, 직렬화 필드, 컴포넌트 접근, 생애주기, 프레임 갱신, 눈높이, `Reset`, 에디터 동기화 |
`PlayerCameraControllerVo.Mode.cs` | 시점 판정/전환, 캐릭터 연동, 모델 숨김 |
`PlayerCameraControllerVo.Input.cs` | PC/모바일 입력, 줌/팬, 커서, UI 가드 |
`PlayerCameraControllerVo.API.cs` | `[ToLua]` 공개 API |
`PlayerCameraTopViewExtension.cs` | 탑뷰 프레이밍 확장 |
`PlayerCameraControllerVoEditor.cs` | 커스텀 인스펙터 |
`0_Framework/Utility/RangedValue.cs` | 공용 값 타입 `MinMax` · `RangedFloat` · `[MinMaxLabels]` |
`VisualElement/VMinMaxField.cs` | 위 타입을 한 행으로 그리는 인스펙터 요소 |

**범위 값 타입.** `float _xxx_min` / `_xxx_max` 를 따로 두면 인스펙터가 행마다 갈라지고 순서
불변식(`Min <= Max`)을 쓰는 곳마다 `Mathf.Max(min, max)` 를 반복해야 한다. 두 타입으로 묶었다.

```csharp
[Serializable] struct MinMax     { float Min, Max;          Sorted(), WithFloor(f), Clamp(v), Contains(v), Lerp(t), Length }
[Serializable] struct RangedFloat{ float Initial, Min, Max; Sorted(), WithFloor(f), Clamp(v), Contains(v), Range }
```

- **`Initial` 은 authoring 초기값이지 현재 값이 아니다.** 현재 값은 감쇠·동적 범위 사정이 붙어 VO 의
  비직렬화 필드가 든다(`_currentPitch`, `_targetDistance`/`_currentDistance`, `_currentTopViewDistance`).
  거리는 런타임 값이 **둘**이라 애초에 한 칸에 못 담는다 — 그래서 타입에 `Value` 를 넣지 않았다.
- **`Clamp()` 는 authoring / 에디터 경로용이다.** 피치의 런타임 유효 범위는 `Min`/`Max` 가 아니라
  1인칭 블렌드·지면 여유가 반영된 `CurrentPitchMin`/`Max`(§8.3.1)이므로, 런타임 클램프는 계속 계산된
  범위를 쓴다.
- **중첩(struct 안의 struct)은 피한다.** `PropertyUIFactory` 의 Generic 경로가 또 폴드아웃을 만든다.
  `RangedFloat.Range` 는 계산 프로퍼티라 직렬화에 영향이 없다.
- **`[Min]` 은 못 쓴다**(float / int 전용). 하한은 `NormalizeRanges()` 가 `WithFloor()` 로 걸며,
  `OnValidate` 와 `OnClientInitialized` 가 같은 메서드를 부른다.

| 필드 | 타입 | 런타임 현재 값 |
|---|---|---|
| `_pitch` | `RangedFloat(15, -40, 70)` | `_currentPitch` |
| `_distance` | `RangedFloat(4, 0, 8)` | `_targetDistance` → `_currentDistance` |
| `_topViewDistance` | `RangedFloat(20, 8, 40)` | `_currentTopViewDistance` |
| `_firstPersonPitch` | `MinMax(-70, 70)` | 없음(현재 각은 `_currentPitch` 공유) |
| `_firstPersonSwitchDistance` | `MinMax(0.05, 0.35)` = 진입/이탈 | 없음(임계값) |

### 16.2 열거형

```csharp
PlayerCameraDefs.ViewMode            { ThirdPerson, FirstPerson, TopView }
PlayerCameraDefs.ThirdPersonControl  { Orbit, Strafe }
PlayerCameraDefs.LookInputMode       { Drag, Always }
PlayerCameraDefs.ObstacleAvoidance   { None, RigCollision, CameraCollider }
```

### 16.3 공개 API 요약

| 분류 | API |
|---|---|
| 타깃 | `SetMyCharacterAsTarget`, `SetTarget` |
| 시점 | `GetViewMode`, `SetViewMode`, `SetViewModeImmediate`, `EnterFirstPerson`, `ExitFirstPerson`, `EnterTopView`, `ExitTopView`, `IsFirstPerson`, `IsTopViewMode` |
| 3인칭 | `GetThirdPersonControl`, `SetThirdPersonControl`, `SetShoulderView`, `SetCameraSide`, `GetCameraSide`, `SetShoulderOffset`, `GetShoulderOffset` |
| 줌 | `GetDistance`, `GetTargetDistance`, `SetDistance`, `SetDistanceImmediate`, `SetDistanceRange`, `SetZoomSpeed` |
| 회전 | `GetYaw`, `SetYawOffset`, `GetPitch`, `SetPitch`, `GetEffectivePitchRange`, `SetPitchRange`, `SetFirstPersonPitchRange`, `GetLookInputMode`, `SetLookInputMode`, `SetCameraRotationSpeed` |
| 렌즈 | `GetFov`, `SetFov`, `Shake` |
| 1인칭 | `GetHeadOffset`, `SetHeadOffset`, `SetHeadBoneName`, `SetHideMyModelInFirstPerson`, `AddModelHideExclusion`, `RemoveModelHideExclusion`, `ClearModelHideExclusions` |
| 탑뷰 | `SetTopViewAngles`, `GetTopViewDistance`, `SetTopViewDistance`, `SetTopViewDistanceRange`, `SetTopViewBounds`, `SetTopViewUseBounds`, `SetTopViewPanEnabled`, `ResetTopViewPan`, `SetTopViewDeadZone`, `SetTopViewTransitionTime` |
| 이벤트 | `CameraModeChanged`, (상속) `LiveStateChanged` |

Lua 바인딩은 `Runtime/0_Framework/Lua/Generated/` 생성기 산출물이므로 에디터에서 재생성이 필요하다(§20).

---

## 17. 성능

| 항목 | 설계 |
|---|---|
| 프레임당 힙 할당 | 없음. `Bounds` 는 값 타입, 모델 숨김은 전환 시에만 렌더러 순회 |
| 컴포넌트 조회 | `Cinemachine3rdPersonFollow` · 확장 · 콜라이더 모두 캐시. 콜라이더는 "조회했는가" 플래그로 매 프레임 `GetComponent` 방지 |
| 본 탐색 | 캐릭터 인스턴스 단위 캐시. 재귀 이름 탐색은 캐릭터 교체 시 1회 |
| 줌 보간 | 목표 도달 시 스냅해 보간 루프 종료 |
| 탑뷰 확장 | `Weight <= 0` 이면 즉시 반환(플레이어뷰에서 비용 0) |
| Live 폴링 | 베이스가 매 Update `CinemachineCore` 등록부를 조회. 기존 카메라와 동일한 비용 |
| 렌더러 순회 | 1인칭 진입/이탈 시에만. `GetComponentsInChildren<Renderer>(true)` 1회 |

---

## 18. 테스트 계획

### 18.1 EditMode 단위 테스트 후보

`Packages/com.vulcanus.gameframework.test/Editor/Components/` 의 기존 카메라 에디터 테스트 패턴을 따른다.

| # | 검증 |
|---|---|
| T1 | 컴포넌트 추가 후 `Reset` 이 vcam · Body · 확장 · 콜라이더를 구성하고 Aim 이 비어 있다 |
| T2 | 커스텀 인스펙터 `CreateInspectorGUI` 가 null 이 아니고 7개 폴드아웃을 만든다 |
| T3 | 모든 `FindProperty` 대상 필드가 존재한다(필드 rename 회귀 방지). `MinMax` / `RangedFloat` 의 자식 프로퍼티(§14.2)도 포함한다 |
| T4 | `Distance Min > Enter Distance` 조합에서 경고 HelpBox 가 표시된다 |
| T5 | 탑뷰 확장의 `ClampToBounds` 가 영역 밖 좌표를 경계로 접는다 |
| T6 | `GetGroundAxes` 가 수직 내려보기(Pitch 90°)에서도 축을 만든다 |
| T10 | `MinMax.Sorted()` / `WithFloor()` / `Clamp()` 가 뒤집힌 입력(`Min > Max`)에서도 정상 값을 낸다 |
| T11 | `VMinMaxField` 가 `MinMax` 는 2칸 · `RangedFloat` 는 3칸으로 그리고, `[MinMaxLabels]` 서브라벨과 빈 라벨(폭 0)을 반영한다 |
| T8 | `ResolveDeadZonePush` 를 한 번 적용하면 상·하·좌·우·대각 어느 방향의 타깃이든 화면 좌표가 정확히 `DeadZone` 비율에 놓인다(§9.2) |
| T9 | 위쪽 데드존 변이 지평선 밖인 조합(작은 `Pitch` · 큰 `DeadZone.y`)에서 `ResolveDeadZonePush` 가 위 방향으로 밀지 않는다 |
| T7 | `_minGroundClearance` 가 켜진 채 거리 8m / 4m / 1.2m 에서 pitch 하한이 §8.3.1 표와 일치하고, `0` 이면 `_pitch.Min` 이 그대로 쓰인다 |

### 18.2 PlayMode / 수동 검증

PRD §11 수용 기준 A1~A17 을 그대로 체크리스트로 쓴다. 추가로:

| # | 검증 |
|---|---|
| T10 | 시점 전환을 100회 반복해도 커서 락·모델 숨김·회전 주체가 누락 없이 복구된다 |
| T11 | 다른 카메라(FreeCamera)를 우선순위로 얹고 내린 뒤 통합 카메라가 정상 복귀한다 |
| T12 | 캐릭터 리스폰(교체) 후 피벗·본 캐시·타깃이 자동 복구된다 |
| T13 | 알트탭·해상도 변경 후 입력 델타 폭주가 없다 |
| T14 | 서버 빌드에서 카메라 관련 로그가 없다 |
| T15 | 3인칭에서 최대로 올려다보고 줌아웃까지 해도 카메라가 지면 아래로 내려가지 않고, 몸통에 달라붙지 않는다 (§8.3.1 · §13). 캐릭터를 월드 원점에서 수백 m 옮겨도 동일하다 |

---

## 19. 리스크 및 미검증 항목

| # | 리스크 | 완화 |
|---|---|---|
| R1 | **Unity 컴파일·플레이 검증 미완료** | Cinemachine 2.10.3 소스와 기존 VO 코드로 API 시그니처를 대조했으나 실제 빌드 필요 |
| R2 | 기존 씬의 카메라 감과 차이 | PRD C1 로 명시 수용. 병행 추가이므로 기존 씬은 영향 없음 |
| R3 | 어깨/눈높이 기본값이 캐릭터 스케일에 맞지 않을 수 있다 | PRD §9 튜닝 대상 |
| R4 | 탑뷰 데드존이 급경사에서 체감과 다름 | PRD C4. 필요 시 지면 레이캐스트 기반으로 개선 |
| R5 | `CINEMACHINE_PHYSICS` 미정의 환경에서 `CameraCollisionFilter` 등이 없다 | 본 프로젝트는 Physics 모듈을 사용하므로 해당 없음 |
| R6 | Lua 바인딩 미생성 상태에서는 Lua 에서 호출 불가 | §20 후속 작업 |
| R7 | 로컬라이즈 키·아이콘 미등록 | §20 후속 작업 |
| R8 | 1인칭 중 장비 교체 시 새 렌더러가 숨김 대상에서 빠진다 | PRD C7 / F7 |

---

## 20. 후속 작업

| # | 작업 | 담당 |
|---|---|---|
| W1 | Unity 에서 컴파일 및 PlayMode 검증 | 개발 |
| W2 | Lua 바인딩 생성 (`Runtime/0_Framework/Lua/Generated/`) | 개발(에디터 생성기 실행) |
| W3 | 로컬라이즈 키 `tooltip.editor.common.playercamera` 등록 | 개발 |
| W4 | 전용 커맨드바 아이콘 추가 (현재 `camera-backview` 재사용) | 아트/개발 |
| W5 | 캐릭터 스케일에 맞춘 기본값 튜닝 | 기획 |
| W6 | EditMode 테스트 추가 (§18.1) | 개발 |
| W7 | PRD §12 후속 과제 검토 | 기획/개발 |
| W8 | 탑뷰 팬 픽셀→월드 환산을 §9.2 방식(화면 좌표 역산)으로 정확화 | 개발 |
