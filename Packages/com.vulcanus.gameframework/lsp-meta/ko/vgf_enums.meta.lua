---@meta
-- Auto Generated VGF Lua File (Global Enums)

---@enum sg.AnimationCullingType @Animation 컴포넌트가 화면 밖에서도 애니메이션을 갱신할지 선택합니다.
sg.AnimationCullingType = {
  AlwaysAnimate = 0, --- 컬링을 사용하지 않고 화면 밖에서도 애니메이션을 갱신합니다.
  BasedOnRenderers = 1 --- Renderer가 보이지 않으면 애니메이션 갱신을 중단합니다.
}

---@enum sg.AnimatorUpdateMode @Animator가 애니메이션을 갱신하는 시간 기준입니다. 애니메이션 속도 값이나 어떤 상태를 재생할지 고르는 값과 다릅니다.
sg.AnimatorUpdateMode = {
  Normal = 0, --- Animator의 일반 업데이트 방식입니다.
  AnimatePhysics = 1, --- 물리 업데이트 루프에 맞추어 Animator를 갱신합니다.
  UnscaledTime = 2 --- Time.timeScale과 독립된 시간으로 Animator를 갱신합니다.
}

---@enum sg.AudioClipLoadType @AudioClip의 오디오 데이터 로드 방식을 구분합니다. AudioClip.loadType 의 값과 비교해 사용합니다. 명명된 상수를 읽거나 비교해도 클립의 설정·상태가 변경되지 않습니다.
sg.AudioClipLoadType = {
  DecompressOnLoad = 0, --- 클립을 로드할 때 오디오 데이터를 압축 해제하는 방식입니다.
  CompressedInMemory = 1, --- 압축된 오디오 데이터를 메모리에 보관하는 방식입니다.
  Streaming = 2 --- 디스크에서 오디오 데이터를 스트리밍하는 방식입니다.
}

---@enum sg.AudioDataLoadState @AudioClip 오디오 데이터의 현재 로드 상태를 구분합니다. AudioClip.loadState 의 값과 비교해 사용합니다. 명명된 상수를 읽거나 비교해도 클립의 설정·상태가 변경되지 않습니다.
sg.AudioDataLoadState = {
  Unloaded = 0, --- 오디오 데이터가 아직 로드되지 않은 상태입니다.
  Loading = 1, --- 오디오 데이터를 로드하는 중인 상태입니다.
  Loaded = 2, --- 오디오 데이터 로드에 성공한 상태입니다.
  Failed = 3 --- 오디오 데이터 로드에 실패한 상태입니다.
}

---@enum sg.ButtonState @버튼 입력을 받았을 때 이번 알림의 종류를 판단하는 값입니다. 현재 눌려 있는 시간을 나타내는 bool이나 횟수와 다릅니다. OnButtonAction은 Press·Release를, 위치를 포함한 입력 경로는 Drag도 전달하며, 클릭 완료 알림은 Invalid를 전달합니다.
sg.ButtonState = {
  Press = 0, --- 버튼이 눌렸음을 알리는 상태입니다.
  Release = 1, --- 버튼이 해제됐음을 알리는 상태입니다.
  Drag = 2, --- 위치를 포함한 입력 알림에서 드래그 진행을 나타냅니다.
  Invalid = 3 --- 클릭 완료 알림에서 버튼 상태를 구분하지 않을 때 전달하는 값입니다.
}

---@enum sg.CameraCaptureState @카메라 캡처 API에서 요청 상태를 조회할 때 사용하는 enum입니다. 요청 handle은 상태나 이미지를 직접 보관하는 공개 컨테이너가 아니므로 생성한 카메라의 캡처 API를 통해 조회합니다. 완료된 이미지와 파일 저장·외부 업로드는 별도입니다.
sg.CameraCaptureState = {
  Pending = 0, --- 캡처 요청이 아직 완료되거나 실패하지 않은 대기 상태입니다.
  Completed = 1, --- 캡처 이미지가 준비된 완료 상태입니다.
  Failed = 2 --- 요청 실패 또는 현재 유효한 요청을 조회할 수 없음을 나타냅니다.
}

---@enum sg.CameraDefaultBlendStyle @GameCamera.SetDefaultBlend 에 전달하는 전환 곡선입니다. 전환 시간은 SetDefaultBlend의 별도 인자로 정합니다. Cut은 시간 인자와 관계없이 즉시 전환 형태를 사용합니다.
sg.CameraDefaultBlendStyle = {
  Cut = 0, --- 보간 시간 없이 다음 구도로 전환합니다.
  EaseInOut = 1, --- 시작과 끝이 완만한 S자 곡선으로 전환합니다.
  EaseIn = 2, --- 출발 쪽은 선형에 가깝고 도착 쪽은 완만해지는 전환입니다.
  EaseOut = 3, --- 출발 쪽은 완만하고 도착 쪽은 선형에 가까운 전환입니다.
  HardIn = 4, --- 완만하게 출발한 뒤 도착 쪽으로 변화가 빨라지는 전환입니다.
  HardOut = 5, --- 빠르게 출발한 뒤 도착 쪽에서 변화가 완만해지는 전환입니다.
  Linear = 6 --- 시간에 따라 선형으로 전환 비중을 바꿉니다.
}

---@enum sg.CanvasUpdate @Canvas 요소의 Rebuild에 전달하는 갱신 단계입니다. 화면을 즉시 다시 그리는 단일 명령이나 진행률 숫자가 아닙니다. 레이아웃 단계와 렌더링 준비 단계를 구분하며 각 UI 구현이 해당 단계에서 수행하는 작업을 따릅니다.
sg.CanvasUpdate = {
  Prelayout = 0, --- 레이아웃 계산 전에 호출하는 준비 단계입니다.
  Layout = 1, --- 레이아웃을 계산하는 단계입니다.
  PostLayout = 2, --- 레이아웃 계산 뒤의 단계입니다.
  PreRender = 3, --- 렌더링 전에 갱신하는 단계입니다.
  LatePreRender = 4, --- 렌더링 직전의 후반 준비 단계입니다.
  MaxUpdateValue = 5 --- CanvasUpdate의 마지막 경계를 나타내는 값입니다.
}

---@enum sg.CharacterInputMoveMode @CharacterInputController가 2차원 이동 입력을 최종 월드 방향으로 변환하는 기준입니다. CharacterStateType의 달리기·점프 상태와 다르며, 카메라 시점 모드를 바꾸는 enum도 아닙니다. 변환 후 y를 0으로 만들고 0이 아닌 방향을 정규화합니다.
sg.CharacterInputMoveMode = {
  CameraRelative = 0, --- 카메라의 전방·오른쪽을 기준으로 이동 방향을 해석합니다.
  CharacterRelative = 1, --- Character 자신의 전방·오른쪽을 기준으로 이동 방향을 해석합니다.
  WorldRelative = 2 --- 가로 입력을 월드 X, 세로 입력을 월드 Z 방향으로 해석합니다.
}

---@enum sg.CharacterMoveState @캐릭터의 현재 이동 의도를 구분하는 상태 값입니다.
sg.CharacterMoveState = {
  Idle = 0, --- 점프·목표 이동·직접 이동 입력이 없는 상태입니다.
  DirectMove = 1, --- 목표 이동 대신 직접 이동 입력 또는 방향을 처리하는 상태입니다.
  MoveTo = 2, --- 목표 지점을 향한 이동이 진행 중인 상태입니다.
  Jump = 3, --- 점프 중이거나 점프 상태를 우선 적용한 상태입니다.
  Blocked = 4 --- 목표 이동 중 진행이 막힌 것으로 판정한 상태입니다.
}

---@enum sg.CharacterMoveToStatus @목표 이동 요청이 끝난 결과를 구분하는 값입니다. 성공, 취소, 이동 차단, 유효하지 않은 목표를 구분할 때 사용합니다.
sg.CharacterMoveToStatus = {
  Succeeded = 0, --- 목표 이동이 성공적으로 끝났음을 나타냅니다. 이 값을 읽거나 비교해도 이동 요청을 새로 시작하거나 상태를 바꾸지 않습니다.
  Cancelled = 1, --- 목표 이동이 취소되었음을 나타냅니다. 이 값을 읽거나 비교해도 이동 요청을 취소하거나 상태를 바꾸지 않습니다.
  Blocked = 2, --- 목표 이동 중 진행이 막혔음을 나타냅니다. 이 값을 읽거나 비교해도 막힌 상태를 해제하거나 이동을 다시 시작하지 않습니다.
  InvalidTarget = 3 --- 목표 위치가 유효하지 않음을 나타냅니다. 이 값을 읽거나 비교해도 목표 위치를 보정하거나 이동 요청을 다시 실행하지 않습니다.
}

---@enum sg.CharacterState @HeadButt와 Jump 두 값을 정의한 enum입니다. 현재 Character의 대기·달리기·낙하 등을 나타내는 CharacterStateType과 이름이 비슷하지만 별도 타입입니다. 이 값의 등록·정수 정의는 확인했으나, 현재 공개 API에서 실제로 선택·수신하는 호출 경로는 확인하지 못했습니다.
sg.CharacterState = {
  HeadButt = 1, --- CharacterState에 등록된 HeadButt 값입니다.
  Jump = 2 --- CharacterState에 등록된 Jump 값입니다.
}

---@enum sg.CharacterStateType @Character의 대기·이동·점프·낙하·착지·대시·사망·물리·기상 상태를 구분하는 enum입니다. 이동 의도 또는 애니메이션 이름과 같은 축이 아닙니다. 현재 상태 조회와 전이 요청의 결과를 이 값으로 해석합니다.
sg.CharacterStateType = {
  Idle = 0, --- 입력·수평 이동 상태에서 이동이 없다고 판정한 기본 대기 상태입니다.
  Run = 1, --- 수평 이동이 있다고 판정할 때 선택하는 이동 상태입니다.
  Jumping = 2, --- 점프 중 수직 속도가 상승 기준보다 큰 구간의 상태입니다.
  Fall = 3, --- 점프의 하강 구간 또는 접지되지 않은 하강 상태를 나타냅니다.
  Landed = 4, --- 점프·낙하 뒤 접지로 돌아왔을 때 잠시 유지하는 착지 상태입니다.
  Dash = 5, --- 대시 동작과 연결되는 상태입니다.
  Dead = 7, --- 사망 처리에 사용하는 상태입니다.
  None = 8, --- 상태 선택·수동 상태 해제와 대체 판단에서 사용하는 특수 값입니다.
  Physics = 9, --- 모터 제어를 놓고 물리 계산에 맡기는 상태입니다.
  GettingUp = 10 --- 쓰러진 몸을 직립으로 되돌리는 전이 상태입니다.
}

---@enum sg.CursorLockMode @커서의 이동 범위를 정하는 값입니다. 커서 이미지와 표시 여부는 별도이며, Locked 상태는 visible 값과 관계없이 커서를 숨깁니다.
sg.CursorLockMode = {
  None = 0, --- 중앙 고정이나 창 경계 제한을 적용하지 않습니다.
  Locked = 1, --- 커서를 뷰 중앙에 고정하는 방식입니다.
  Confined = 2 --- 커서를 창 안에서 움직이게 제한하는 방식입니다.
}

---@enum sg.CursorMode @커서 아이콘을 하드웨어 또는 소프트웨어 방식으로 표시할지 선택합니다.
sg.CursorMode = {
  Auto = 0, --- 지원 플랫폼에서는 하드웨어 커서를 사용합니다.
  ForceSoftware = 1 --- 소프트웨어 커서 사용을 강제합니다.
}

---@enum sg.FilterMode @Texture를 화면에서 샘플링할 때 픽셀과 mipmap을 보간하는 방식을 구분합니다. 확대했을 때 픽셀이 또렷하게 구분되는지, 부드럽게 보간되는지 해석할 때 사용합니다. Texture.filterMode의 현재 값과 비교하며 Texture의 해상도를 바꾸는 명령은 아닙니다. 명명 상수는 읽기 전용이며 상수를 읽거나 비교하는 작업은 Texture를 생성·변경하지 않습니다.
sg.FilterMode = {
  Point = 0, --- 인접 픽셀을 부드럽게 섞지 않는 point 필터입니다. 가까이서 보면 픽셀 경계가 두드러지는 결과를 해석할 때 사용합니다.
  Bilinear = 1, --- 텍스처 샘플 사이를 보간하는 필터입니다. Point와 달리 인접 샘플이 섞이며, mipmap 단계 사이까지 보간하는 Trilinear와 구분합니다.
  Trilinear = 2 --- 텍스처 샘플과 mipmap 단계 사이를 함께 보간하는 필터입니다. 이 enum을 읽는 것만으로 mipmap이 새로 생성되지 않습니다. 현재 Texture의 mipmapCount도 별도로 확인합니다.
}

---@enum sg.ForceMode @Rigidbody에 전달하는 벡터가 속도를 어떻게 바꾸는지 선택합니다. 같은 벡터도 질량과 물리 시뮬레이션 간격을 적용하는 방식에 따라 결과가 달라집니다. 한 번의 호출이 지속적인 힘 발생기를 설치하는 것은 아닙니다.
sg.ForceMode = {
  Force = 0, --- 벡터를 힘으로 해석하며 질량과 시간 간격을 반영합니다.
  Acceleration = 5, --- 벡터를 질량과 무관한 가속도로 해석합니다.
  Impulse = 1, --- 벡터를 순간 충격량으로 해석하고 질량을 반영합니다.
  VelocityChange = 2 --- 벡터 자체를 즉시 적용할 속도 변화량으로 해석합니다.
}

---@enum sg.InputChannel @InputLocks에서 차단·해제·조회할 입력 채널을 지정하는 값입니다. 입력 장치나 actionName을 고르는 enum이 아닙니다. 태그별 차단은 채널마다 별도로 집계되므로 같은 태그 문자열도 어느 채널에 적용했는지 함께 관리해야 합니다.
sg.InputChannel = {
  Gameplay = 0, --- 게임플레이 입력 잠금 범위를 선택합니다.
  Camera = 1 --- 카메라 입력 잠금 범위를 선택합니다.
}

---@enum sg.InputDeviceType @InputBindingData의 deviceType에 사용하는 입력 장치 종류입니다. key 문자열과 함께 하나의 바인딩 정보를 이룹니다. 현재 연결된 모든 장치의 목록이나 OS 종류를 나타내는 값이 아닙니다.
sg.InputDeviceType = {
  Keyboard = 0, --- 키보드 종류의 바인딩을 나타냅니다.
  Mouse = 1 --- 마우스 종류의 바인딩을 나타냅니다.
}

---@enum sg.ItemType @아이템 프로필의 장착형과 일반형 분류를 구분합니다.
sg.ItemType = {
  Equip = 0, --- 아이템 프로필이 장착형으로 분류되어 있습니다.
  General = 1 --- 아이템 프로필이 일반형으로 분류되어 있습니다.
}

---@enum sg.PhysicMaterialCombine @두 Collider의 물리 재질에서 하나의 마찰 또는 반발 값을 얻는 결합 규칙입니다. 재질 하나의 수치 자체와 다르며, 마찰 결합과 반발 결합은 해당 속성에서 따로 선택합니다.
sg.PhysicMaterialCombine = {
  Average = 0, --- 두 재질 값을 평균합니다.
  Minimum = 2, --- 두 재질 값 중 작은 값을 사용합니다.
  Multiply = 1, --- 두 재질 값을 곱합니다.
  Maximum = 3 --- 두 재질 값 중 큰 값을 사용합니다.
}

---@enum sg.PlatformFormFactor @PlatformService가 사용하는 실행 형태 분류입니다. OS와 다른 축이며 실제 물리 장치의 화면 크기나 터치 기능을 측정한 결과가 아닙니다. Editor에서는 서비스 시작 시 입력 시뮬레이션에 따라 Mobile 또는 Desktop으로 덮어씁니다.
sg.PlatformFormFactor = {
  Unknown = 0, --- 형태가 아직 지정되지 않은 기본 값입니다.
  Desktop = 1, --- 현재 형태 분류에서 데스크톱으로 처리하는 값입니다.
  Mobile = 2, --- Android·iPhonePlayer·tvOS 또는 Editor 모바일 입력 시뮬레이션의 형태입니다.
  Console = 3, --- PS4·PS5·XboxOne·Switch 실행 플랫폼에 대응하는 형태입니다.
  Web = 4 --- WebGL Player를 우선 분류하는 웹 실행 형태입니다.
}

---@enum sg.PlatformOs @PlatformService가 현재 실행 플랫폼에서 정하는 OS 분류입니다. 접속한 원격 플레이어의 장치 정보나 서버가 추측한 클라이언트 OS가 아닙니다. Editor에서 모바일 입력을 시뮬레이션해도 OS 값은 호스트 Editor 플랫폼을 따릅니다.
sg.PlatformOs = {
  Unknown = 0, --- 현재 분류표에 해당하지 않는 실행 플랫폼입니다.
  Windows = 1, --- Windows Player 또는 Windows Editor 실행입니다.
  MacOS = 2, --- macOS Player 또는 macOS Editor 실행입니다.
  Linux = 3, --- Linux Player 또는 Linux Editor 실행입니다.
  Android = 4, --- Android 실행 플랫폼입니다.
  IOS = 5, --- iPhonePlayer 실행 플랫폼에 대응하는 iOS 분류입니다.
  TVOS = 6, --- tvOS 실행 플랫폼입니다.
  WebGL = 7 --- WebGL Player 실행 플랫폼입니다.
}

---@enum sg.PlayerCameraController.LookInputMode @플레이어 카메라가 마우스 시선 입력을 읽는 방식입니다. 카메라의 1인칭·탑뷰 같은 시점 모드와 별개이며, 공개 namespace는 sg.PlayerCameraController.LookInputMode입니다. 설정값과 현재 시점이 적용하는 유효 입력 방식이 다를 수 있습니다.
sg.PlayerCameraController.LookInputMode = {
  Drag = 0, --- 우클릭을 누르는 구간에 시선 회전을 시작하는 방식입니다.
  Always = 1 --- 마우스 이동을 계속 시선 입력으로 읽는 방식입니다.
}

---@enum sg.PlayerCameraController.ThirdPersonControl @3인칭에서 캐릭터가 바라볼 방향의 기준을 선택합니다.
sg.PlayerCameraController.ThirdPersonControl = {
  Orbit = 0, --- 카메라가 궤도를 돌고 캐릭터는 이동 방향을 바라봅니다.
  Strafe = 1 --- 캐릭터가 카메라 시선 방향을 바라보며 후진·횡이동합니다.
}

---@enum sg.PlayerCameraController.ViewMode @플레이어 카메라의 3인칭·1인칭·탑뷰 시점을 구분합니다.
sg.PlayerCameraController.ViewMode = {
  ThirdPerson = 0, --- 캐릭터 바깥에서 바라보는 3인칭 시점입니다.
  FirstPerson = 1, --- 카메라를 캐릭터 쪽으로 당기는 1인칭 시점입니다.
  TopView = 2 --- 위에서 내려다보는 탑뷰 시점입니다.
}

---@enum sg.PlayMode @Animation.Play 계열에서 새 재생을 시작할 때 중단할 기존 애니메이션 범위입니다. Animator의 업데이트 시간 기준이나 Character의 RegisteredAnimationMode와 다릅니다.
sg.PlayMode = {
  StopSameLayer = 0, --- 새 재생과 같은 레이어에서 시작된 애니메이션을 중단합니다.
  StopAll = 4 --- 같은 Animation 컴포넌트에서 시작한 모든 애니메이션을 중단한 뒤 재생합니다.
}

---@enum sg.RegisteredAnimationMode @Character·Piece의 등록 애니메이션에서 사용할 슬롯 모드입니다. 클립 이름이나 Animator 상태 이름과 다릅니다. Upper는 상체 레이어, Base와 Force는 기본 레이어를 쓰며, 재생 허용 여부와 기존 슬롯을 중단하는 범위가 서로 다릅니다.
sg.RegisteredAnimationMode = {
  Unknown = 0, --- 유효한 재생 슬롯이 정해지지 않은 값입니다.
  Upper = 1, --- 상체 레이어의 커스텀 애니메이션 슬롯입니다.
  Base = 2, --- 기본 레이어의 일반 커스텀 동작 슬롯입니다.
  Force = 3 --- 기본 레이어에서 높은 우선순위로 재생하는 강제 슬롯입니다.
}

---@enum sg.Rendering.GraphicsFormat @Texture의 그래픽 데이터 형식을 구분하는 enum입니다. Texture.graphicsFormat의 조회값을 명명 상수와 비교할 때 사용합니다. 성분이 같은 RGBA여도 비트 폭, 정규화·정수·float 표현, sRGB 인코딩과 압축 방식이 다르면 다른 형식입니다.
sg.Rendering.GraphicsFormat = {
  None = 0, --- GraphicsFormat이 지정되지 않은 값을 나타냅니다.
  R8_SRGB = 1, --- R 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  R8G8_SRGB = 2, --- R 8비트·G 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  R8G8B8_SRGB = 3, --- R 8비트·G 8비트·B 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  R8G8B8A8_SRGB = 4, --- R 8비트·G 8비트·B 8비트·A 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  R8_UNorm = 5, --- R 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R8G8_UNorm = 6, --- R 8비트·G 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R8G8B8_UNorm = 7, --- R 8비트·G 8비트·B 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R8G8B8A8_UNorm = 8, --- R 8비트·G 8비트·B 8비트·A 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R8_SNorm = 9, --- R 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R8G8_SNorm = 10, --- R 8비트·G 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R8G8B8_SNorm = 11, --- R 8비트·G 8비트·B 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R8G8B8A8_SNorm = 12, --- R 8비트·G 8비트·B 8비트·A 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R8_UInt = 13, --- R 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  R8G8_UInt = 14, --- R 8비트·G 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  R8G8B8_UInt = 15, --- R 8비트·G 8비트·B 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  R8G8B8A8_UInt = 16, --- R 8비트·G 8비트·B 8비트·A 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  R8_SInt = 17, --- R 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  R8G8_SInt = 18, --- R 8비트·G 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  R8G8B8_SInt = 19, --- R 8비트·G 8비트·B 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  R8G8B8A8_SInt = 20, --- R 8비트·G 8비트·B 8비트·A 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  R16_UNorm = 21, --- R 16비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R16G16_UNorm = 22, --- R 16비트·G 16비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R16G16B16_UNorm = 23, --- R 16비트·G 16비트·B 16비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R16G16B16A16_UNorm = 24, --- R 16비트·G 16비트·B 16비트·A 16비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R16_SNorm = 25, --- R 16비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R16G16_SNorm = 26, --- R 16비트·G 16비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R16G16B16_SNorm = 27, --- R 16비트·G 16비트·B 16비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R16G16B16A16_SNorm = 28, --- R 16비트·G 16비트·B 16비트·A 16비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  R16_UInt = 29, --- R 16비트를 부호 없는 정수으로 표현하는 형식입니다.
  R16G16_UInt = 30, --- R 16비트·G 16비트를 부호 없는 정수으로 표현하는 형식입니다.
  R16G16B16_UInt = 31, --- R 16비트·G 16비트·B 16비트를 부호 없는 정수으로 표현하는 형식입니다.
  R16G16B16A16_UInt = 32, --- R 16비트·G 16비트·B 16비트·A 16비트를 부호 없는 정수으로 표현하는 형식입니다.
  R16_SInt = 33, --- R 16비트를 부호 있는 정수으로 표현하는 형식입니다.
  R16G16_SInt = 34, --- R 16비트·G 16비트를 부호 있는 정수으로 표현하는 형식입니다.
  R16G16B16_SInt = 35, --- R 16비트·G 16비트·B 16비트를 부호 있는 정수으로 표현하는 형식입니다.
  R16G16B16A16_SInt = 36, --- R 16비트·G 16비트·B 16비트·A 16비트를 부호 있는 정수으로 표현하는 형식입니다.
  R32_UInt = 37, --- R 32비트를 부호 없는 정수으로 표현하는 형식입니다.
  R32G32_UInt = 38, --- R 32비트·G 32비트를 부호 없는 정수으로 표현하는 형식입니다.
  R32G32B32_UInt = 39, --- R 32비트·G 32비트·B 32비트를 부호 없는 정수으로 표현하는 형식입니다.
  R32G32B32A32_UInt = 40, --- R 32비트·G 32비트·B 32비트·A 32비트를 부호 없는 정수으로 표현하는 형식입니다.
  R32_SInt = 41, --- R 32비트를 부호 있는 정수으로 표현하는 형식입니다.
  R32G32_SInt = 42, --- R 32비트·G 32비트를 부호 있는 정수으로 표현하는 형식입니다.
  R32G32B32_SInt = 43, --- R 32비트·G 32비트·B 32비트를 부호 있는 정수으로 표현하는 형식입니다.
  R32G32B32A32_SInt = 44, --- R 32비트·G 32비트·B 32비트·A 32비트를 부호 있는 정수으로 표현하는 형식입니다.
  R16_SFloat = 45, --- R 16비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R16G16_SFloat = 46, --- R 16비트·G 16비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R16G16B16_SFloat = 47, --- R 16비트·G 16비트·B 16비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R16G16B16A16_SFloat = 48, --- R 16비트·G 16비트·B 16비트·A 16비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R32_SFloat = 49, --- R 32비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R32G32_SFloat = 50, --- R 32비트·G 32비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R32G32B32_SFloat = 51, --- R 32비트·G 32비트·B 32비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  R32G32B32A32_SFloat = 52, --- R 32비트·G 32비트·B 32비트·A 32비트를 부호 있는 부동소수점으로 표현하는 형식입니다.
  B8G8R8_SRGB = 56, --- B 8비트·G 8비트·R 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  B8G8R8A8_SRGB = 57, --- B 8비트·G 8비트·R 8비트·A 8비트를 sRGB 비선형 인코딩으로 표현하는 형식입니다.
  B8G8R8_UNorm = 58, --- B 8비트·G 8비트·R 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  B8G8R8A8_UNorm = 59, --- B 8비트·G 8비트·R 8비트·A 8비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  B8G8R8_SNorm = 60, --- B 8비트·G 8비트·R 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  B8G8R8A8_SNorm = 61, --- B 8비트·G 8비트·R 8비트·A 8비트를 부호 있는 정규화 값으로 표현하는 형식입니다.
  B8G8R8_UInt = 62, --- B 8비트·G 8비트·R 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  B8G8R8A8_UInt = 63, --- B 8비트·G 8비트·R 8비트·A 8비트를 부호 없는 정수으로 표현하는 형식입니다.
  B8G8R8_SInt = 64, --- B 8비트·G 8비트·R 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  B8G8R8A8_SInt = 65, --- B 8비트·G 8비트·R 8비트·A 8비트를 부호 있는 정수으로 표현하는 형식입니다.
  R4G4B4A4_UNormPack16 = 66, --- R 4비트·G 4비트·B 4비트·A 4비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  B4G4R4A4_UNormPack16 = 67, --- B 4비트·G 4비트·R 4비트·A 4비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R5G6B5_UNormPack16 = 68, --- R 5비트·G 6비트·B 5비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  B5G6R5_UNormPack16 = 69, --- B 5비트·G 6비트·R 5비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  R5G5B5A1_UNormPack16 = 70, --- R 5비트·G 5비트·B 5비트·A 1비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  B5G5R5A1_UNormPack16 = 71, --- B 5비트·G 5비트·R 5비트·A 1비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  A1R5G5B5_UNormPack16 = 72, --- A 1비트·R 5비트·G 5비트·B 5비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  E5B9G9R9_UFloatPack32 = 73, --- RGB의 9비트 가수와 공유 5비트 지수를 32비트에 담는 부호 없는 부동소수점 형식입니다.
  B10G11R11_UFloatPack32 = 74, --- B 10비트·G 11비트·R 11비트를 부호 없는 부동소수점으로 표현하는 형식입니다.
  A2B10G10R10_UNormPack32 = 75, --- A 2비트·B 10비트·G 10비트·R 10비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  A2B10G10R10_UIntPack32 = 76, --- A 2비트·B 10비트·G 10비트·R 10비트를 부호 없는 정수으로 표현하는 형식입니다.
  A2B10G10R10_SIntPack32 = 77, --- A 2비트·B 10비트·G 10비트·R 10비트를 부호 있는 정수으로 표현하는 형식입니다.
  A2R10G10B10_UNormPack32 = 78, --- A 2비트·R 10비트·G 10비트·B 10비트를 부호 없는 정규화 값으로 표현하는 형식입니다.
  A2R10G10B10_UIntPack32 = 79, --- A 2비트·R 10비트·G 10비트·B 10비트를 부호 없는 정수으로 표현하는 형식입니다.
  A2R10G10B10_SIntPack32 = 80, --- A 2비트·R 10비트·G 10비트·B 10비트를 부호 있는 정수으로 표현하는 형식입니다.
  A2R10G10B10_XRSRGBPack32 = 81, --- A2·R10·G10·B10 성분을 사용하는 확장 범위 감마 인코딩 형식입니다.
  A2R10G10B10_XRUNormPack32 = 82, --- A2·R10·G10·B10 성분을 사용하는 확장 범위 선형 인코딩 형식입니다.
  R10G10B10_XRSRGBPack32 = 83, --- R10·G10·B10 성분을 사용하는 확장 범위 감마 인코딩 형식입니다.
  R10G10B10_XRUNormPack32 = 84, --- R10·G10·B10 성분을 사용하는 확장 범위 선형 인코딩 형식입니다.
  A10R10G10B10_XRSRGBPack32 = 85, --- A10·R10·G10·B10 성분을 사용하는 확장 범위 감마 인코딩 형식입니다.
  A10R10G10B10_XRUNormPack32 = 86, --- A10·R10·G10·B10 성분을 사용하는 확장 범위 선형 인코딩 형식입니다.
  D16_UNorm = 90, --- 16비트 부호 없는 정규화 값 깊이를 사용하는 형식입니다.
  D24_UNorm = 91, --- 24비트 부호 없는 정규화 값 깊이를 사용하는 형식입니다.
  D24_UNorm_S8_UInt = 92, --- 24비트 부호 없는 정규화 값 깊이와 8비트 부호 없는 정수 스텐실을 사용하는 형식입니다.
  D32_SFloat = 93, --- 32비트 부호 있는 부동소수점 깊이를 사용하는 형식입니다.
  D32_SFloat_S8_UInt = 94, --- 32비트 부호 있는 부동소수점 깊이와 8비트 부호 없는 정수 스텐실을 사용하는 형식입니다.
  S8_UInt = 95, --- 8비트 부호 없는 정수 스텐실을 사용하는 형식입니다.
  RGBA_DXT1_SRGB = 96, --- DXT1 / BC1 압축으로 RGB와 1비트 알파 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_DXT1_UNorm = 97, --- DXT1 / BC1 압축으로 RGB와 1비트 알파 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_DXT3_SRGB = 98, --- DXT3 / BC2 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_DXT3_UNorm = 99, --- DXT3 / BC2 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_DXT5_SRGB = 100, --- DXT5 / BC3 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_DXT5_UNorm = 101, --- DXT5 / BC3 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  R_BC4_UNorm = 102, --- BC4 압축으로 R 데이터를 부호 없는 정규화 값으로 표현합니다.
  R_BC4_SNorm = 103, --- BC4 압축으로 R 데이터를 부호 있는 정규화 값으로 표현합니다.
  RG_BC5_UNorm = 104, --- BC5 압축으로 RG 데이터를 부호 없는 정규화 값으로 표현합니다.
  RG_BC5_SNorm = 105, --- BC5 압축으로 RG 데이터를 부호 있는 정규화 값으로 표현합니다.
  RGB_BC6H_UFloat = 106, --- BC6H 압축으로 RGB 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGB_BC6H_SFloat = 107, --- BC6H 압축으로 RGB 데이터를 부호 있는 부동소수점으로 표현합니다.
  RGBA_BC7_SRGB = 108, --- BC7 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_BC7_UNorm = 109, --- BC7 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGB_PVRTC_2Bpp_SRGB = 110, --- PVRTC 압축으로 RGB 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGB_PVRTC_2Bpp_UNorm = 111, --- PVRTC 압축으로 RGB 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGB_PVRTC_4Bpp_SRGB = 112, --- PVRTC 압축으로 RGB 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGB_PVRTC_4Bpp_UNorm = 113, --- PVRTC 압축으로 RGB 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_PVRTC_2Bpp_SRGB = 114, --- PVRTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_PVRTC_2Bpp_UNorm = 115, --- PVRTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_PVRTC_4Bpp_SRGB = 116, --- PVRTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_PVRTC_4Bpp_UNorm = 117, --- PVRTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGB_ETC_UNorm = 118, --- ETC 압축으로 RGB 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGB_ETC2_SRGB = 119, --- ETC2 압축으로 RGB 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGB_ETC2_UNorm = 120, --- ETC2 압축으로 RGB 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGB_A1_ETC2_SRGB = 121, --- ETC2 압축으로 RGB와 1비트 알파 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGB_A1_ETC2_UNorm = 122, --- ETC2 압축으로 RGB와 1비트 알파 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ETC2_SRGB = 123, --- ETC2 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ETC2_UNorm = 124, --- ETC2 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  R_EAC_UNorm = 125, --- EAC 압축으로 R 데이터를 부호 없는 정규화 값으로 표현합니다.
  R_EAC_SNorm = 126, --- EAC 압축으로 R 데이터를 부호 있는 정규화 값으로 표현합니다.
  RG_EAC_UNorm = 127, --- EAC 압축으로 RG 데이터를 부호 없는 정규화 값으로 표현합니다.
  RG_EAC_SNorm = 128, --- EAC 압축으로 RG 데이터를 부호 있는 정규화 값으로 표현합니다.
  RGBA_ASTC4X4_SRGB = 129, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC4X4_UNorm = 130, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ASTC5X5_SRGB = 131, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC5X5_UNorm = 132, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ASTC6X6_SRGB = 133, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC6X6_UNorm = 134, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ASTC8X8_SRGB = 135, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC8X8_UNorm = 136, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ASTC10X10_SRGB = 137, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC10X10_UNorm = 138, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  RGBA_ASTC12X12_SRGB = 139, --- ASTC 압축으로 RGBA 데이터를 sRGB 비선형 인코딩으로 표현합니다.
  RGBA_ASTC12X12_UNorm = 140, --- ASTC 압축으로 RGBA 데이터를 부호 없는 정규화 값으로 표현합니다.
  YUV2 = 141, --- YUV 4:2:2 비디오 리소스 형식입니다.
  RGBA_ASTC4X4_UFloat = 145, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGBA_ASTC5X5_UFloat = 146, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGBA_ASTC6X6_UFloat = 147, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGBA_ASTC8X8_UFloat = 148, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGBA_ASTC10X10_UFloat = 149, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  RGBA_ASTC12X12_UFloat = 150, --- ASTC 압축으로 RGBA 데이터를 부호 없는 부동소수점으로 표현합니다.
  D16_UNorm_S8_UInt = 151 --- 16비트 부호 없는 정규화 값 깊이와 8비트 부호 없는 정수 스텐실을 사용하는 형식입니다.
}

---@enum sg.Rendering.ShadowCastingMode @Renderer의 그림자 생성 방식을 나타냅니다. 다른 물체의 그림자를 받는 receiveShadows와 다른 설정이며 실제 그림자가 보이는지는 조명·렌더링 환경도 영향을 줍니다.
sg.Rendering.ShadowCastingMode = {
  Off = 0, --- 이 Renderer에서 그림자를 생성하지 않습니다.
  On = 1, --- 이 Renderer에서 일반 방식으로 그림자를 생성합니다.
  TwoSided = 2, --- 그림자 생성에서 물체를 양면으로 취급합니다.
  ShadowsOnly = 3 --- 물체 자체는 보이지 않게 하고 그림자를 생성합니다.
}

---@enum sg.Rendering.TextureDimension @Texture의 차원과 배열·큐브 형태를 구분합니다. Texture.dimension 조회값이 평면 이미지인지, 입체·큐브·배열 형태인지 판단할 때 사용합니다. width/height의 크기나 픽셀 색 형식을 나타내는 값은 아닙니다. 명명 상수는 읽기 전용이며 상수를 읽거나 비교하는 작업은 Texture를 생성·변경하지 않습니다.
sg.Rendering.TextureDimension = {
  Unknown = -1, --- 타입이 초기화되지 않았거나 알 수 없는 상태입니다. 텍스처가 지정되지 않았다는 None과 뜻을 구분합니다.
  None = 0, --- 텍스처가 지정되지 않은 경우를 나타내는 값입니다. Lua의 nil과 같은 문법 요소는 아닙니다. 리소스 참조의 nil 검사는 조회 전에 따로 합니다.
  Any = 1, --- 특정 차원으로 한정하지 않는 모든 텍스처 타입을 뜻합니다. 이 값을 비교한다고 실제 리소스의 차원이 바뀌지 않습니다.
  Tex2D = 2, --- 2차원 텍스처입니다. 일반 평면 이미지와 같은 형태를 구분하며 해상도는 width/height로 따로 읽습니다.
  Tex3D = 3, --- 3차원 볼륨 텍스처입니다. 여러 2D 텍스처를 담는 Tex2DArray와 다른 형태입니다.
  Cube = 4, --- 큐브맵 텍스처입니다. 평면 이미지 하나를 뜻하는 Tex2D와 구분합니다. 이 상수는 큐브맵을 생성하는 함수가 아닙니다.
  Tex2DArray = 5, --- 2차원 텍스처 배열입니다. Lua table에 리소스 참조 여러 개를 담은 것과 같은 타입이라고 보지 않습니다.
  CubeArray = 6 --- 큐브맵 배열입니다. 단일 Cube와 구분합니다. enum 등록 자체가 모든 플랫폼에서 해당 자산 생성을 지원한다는 보장은 아닙니다.
}

---@enum sg.RigidbodyConstraints @물리 시뮬레이션에서 제한할 이동·회전 축을 나타내는 플래그입니다. 위치 제한은 월드 기준이고 회전 제한은 관성 기준 좌표계에 적용됩니다. Transform의 local 회전 축과 항상 같다고 가정하지 않습니다.
sg.RigidbodyConstraints = {
  None = 0, --- 이 플래그에 의한 축 제한을 적용하지 않습니다.
  FreezePositionX = 2, --- 월드 X축 이동을 제한합니다.
  FreezePositionY = 4, --- 월드 Y축 이동을 제한합니다.
  FreezePositionZ = 8, --- 월드 Z축 이동을 제한합니다.
  FreezeRotationX = 16, --- 관성 기준 좌표계의 X축 회전을 제한합니다.
  FreezeRotationY = 32, --- 관성 기준 좌표계의 Y축 회전을 제한합니다.
  FreezeRotationZ = 64, --- 관성 기준 좌표계의 Z축 회전을 제한합니다.
  FreezePosition = 14, --- 월드 X·Y·Z의 위치 이동을 모두 제한합니다.
  FreezeRotation = 112, --- 세 회전 축을 모두 제한합니다.
  FreezeAll = 126 --- 위치 이동과 회전을 모두 제한합니다.
}

---@enum sg.Space @Transform의 이동·회전 API에서 벡터를 어느 좌표 기준으로 해석할지 선택합니다. 벡터 성분이 같아도 객체가 돌아가 있으면 두 기준의 결과가 달라질 수 있습니다.
sg.Space = {
  World = 0, --- 월드 좌표계를 기준으로 변환합니다.
  Self = 1 --- 대상 자신의 좌표계를 기준으로 변환합니다.
}

---@enum sg.SpritePackingMode @Sprite Packer의 패킹 형태를 나타냅니다. 실제 Sprite의 화면상 회전이나 Texture 필터 방식과 다릅니다. 패킹 여부와 패킹 모드는 Sprite의 조회 계약을 함께 확인합니다.
sg.SpritePackingMode = {
  Tight = 0, --- 메시 기반으로 밀착 패킹하는 방식입니다.
  Rectangle = 1 --- 알파 영역을 잘라낸 사각형으로 패킹하는 방식입니다.
}

---@enum sg.SpritePackingRotation @atlas에 Sprite가 패킹될 때의 회전·반전 형태입니다. 화면에 있는 Entity의 transform 회전이나 UI 이미지 flip을 설정하는 값이 아닙니다.
sg.SpritePackingRotation = {
  None = 0, --- 패킹에서 회전·반전하지 않는 경우입니다.
  FlipHorizontal = 1, --- 패킹에서 수평으로 뒤집는 경우입니다.
  FlipVertical = 2, --- 패킹에서 수직으로 뒤집는 경우입니다.
  Rotate180 = 3, --- 패킹에서 180도 회전한 경우입니다.
  Any = 15 --- 특정 한 방향으로 제한하지 않는 패킹 회전 값입니다.
}

---@enum sg.SystemUIType @SystemUIProvider 계열의 UI 원본 선택 방식을 나타냅니다. System은 시스템 preset 식별로 원본을 찾고, Custom은 제작자가 연결한 UI preset을 사용합니다. enum 값을 읽는 것만으로 UI가 생성되거나 표시되지는 않습니다.
sg.SystemUIType = {
  System = 0, --- 제공자에 등록된 시스템 UI 원본을 사용합니다.
  Custom = 1 --- 제작자가 지정한 UI preset을 사용합니다.
}

---@enum sg.TextureFormat @Texture2D의 데이터 형식을 구분합니다. Texture2D.format을 읽은 뒤 명명 상수와 비교해 현재 성분·비트 폭·압축 형식을 해석합니다. 현재 format은 읽기 전용이며 상수를 읽거나 IntToEnum으로 바꾸는 작업은 Texture를 생성하거나 재압축하지 않습니다.
sg.TextureFormat = {
  Alpha8 = 1, --- 알파만 저장하는 8비트 정수 형식입니다.
  ARGB4444 = 2, --- ARGB 성분을 채널당 4비트로 저장하는 16비트 형식입니다.
  RGB24 = 3, --- RGB 성분을 채널당 8비트로 저장하는 24비트 형식입니다.
  RGBA32 = 4, --- RGBA 성분을 채널당 8비트로 저장하는 32비트 형식입니다.
  ARGB32 = 5, --- ARGB 성분을 채널당 8비트로 저장하는 32비트 형식입니다.
  RGB565 = 7, --- 16비트 RGB 색상 형식입니다.
  R16 = 9, --- R 성분을 채널당 16비트로 저장하는 16비트 형식입니다.
  DXT1 = 10, --- 색상 텍스처를 압축하는 DXT1 형식입니다.
  DXT5 = 12, --- 알파를 포함한 색상 텍스처를 압축하는 DXT5 형식입니다.
  RGBA4444 = 13, --- RGBA 성분을 채널당 4비트로 저장하는 16비트 형식입니다.
  BGRA32 = 14, --- BGRA 성분을 채널당 8비트로 저장하는 32비트 형식입니다.
  RHalf = 15, --- R 성분을 채널당 16비트 부동소수점으로 저장하는 형식입니다.
  RGHalf = 16, --- RG 성분을 채널당 16비트 부동소수점으로 저장하는 형식입니다.
  RGBAHalf = 17, --- RGBA 성분을 채널당 16비트 부동소수점으로 저장하는 형식입니다.
  RFloat = 18, --- R 성분을 채널당 32비트 부동소수점으로 저장하는 형식입니다.
  RGFloat = 19, --- RG 성분을 채널당 32비트 부동소수점으로 저장하는 형식입니다.
  RGBAFloat = 20, --- RGBA 성분을 채널당 32비트 부동소수점으로 저장하는 형식입니다.
  YUY2 = 21, --- YUV 색 공간을 사용하는 비디오 계열 텍스처 형식입니다.
  RGB9e5Float = 22, --- RGB의 채널별 9비트 가수와 공유 5비트 지수를 사용하는 HDR 형식입니다.
  BC4 = 26, --- R 단일 채널을 압축하는 형식입니다.
  BC5 = 27, --- R·G 두 채널을 압축하는 형식입니다.
  BC6H = 24, --- HDR 색상 데이터를 압축하는 형식입니다.
  BC7 = 25, --- 고품질 색상 압축 형식입니다.
  DXT1Crunched = 28, --- DXT1 색상 데이터에 저장 용량을 줄이는 Crunch 압축을 추가한 형식입니다.
  DXT5Crunched = 29, --- 알파를 포함한 DXT5 색상 데이터에 저장 용량을 줄이는 Crunch 압축을 추가한 형식입니다.
  PVRTC_RGB2 = 30, --- RGB 데이터를 2 bits/pixel로 압축하는 PVRTC 형식입니다.
  PVRTC_RGBA2 = 31, --- RGBA 데이터를 2 bits/pixel로 압축하는 PVRTC 형식입니다.
  PVRTC_RGB4 = 32, --- RGB 데이터를 4 bits/pixel로 압축하는 PVRTC 형식입니다.
  PVRTC_RGBA4 = 33, --- RGBA 데이터를 4 bits/pixel로 압축하는 PVRTC 형식입니다.
  ETC_RGB4 = 34, --- RGB 색상을 4 bits/pixel로 압축하는 ETC 형식입니다.
  EAC_R = 41, --- R 데이터를 4 bits/pixel로 압축하는 부호 없는 EAC 형식입니다.
  EAC_R_SIGNED = 42, --- R 데이터를 4 bits/pixel로 압축하는 부호 있는 EAC 형식입니다.
  EAC_RG = 43, --- RG 데이터를 8 bits/pixel로 압축하는 부호 없는 EAC 형식입니다.
  EAC_RG_SIGNED = 44, --- RG 데이터를 8 bits/pixel로 압축하는 부호 있는 EAC 형식입니다.
  ETC2_RGB = 45, --- RGB 색상을 4 bits/pixel로 압축하는 ETC2 형식입니다.
  ETC2_RGBA1 = 46, --- RGB와 1비트 알파를 사용하는 4 bits/pixel ETC2 형식입니다.
  ETC2_RGBA8 = 47, --- RGBA를 8 bits/pixel로 압축하는 ETC2 형식입니다.
  ASTC_4x4 = 48, --- 4×4 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  ASTC_5x5 = 49, --- 5×5 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  ASTC_6x6 = 50, --- 6×6 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  ASTC_8x8 = 51, --- 8×8 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  ASTC_10x10 = 52, --- 10×10 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  ASTC_12x12 = 53, --- 12×12 픽셀 블록을 128비트로 압축하는 RGB(A) ASTC 형식입니다.
  RG16 = 62, --- RG 성분을 채널당 8비트로 저장하는 16비트 형식입니다.
  R8 = 63, --- R 성분을 채널당 8비트로 저장하는 8비트 형식입니다.
  ETC_RGB4Crunched = 64, --- ETC 색상 압축에 저장 크기를 줄이는 Crunch 압축을 추가한 형식입니다.
  ETC2_RGBA8Crunched = 65, --- 알파를 포함한 ETC2 압축에 저장 크기를 줄이는 Crunch 압축을 추가한 형식입니다.
  ASTC_HDR_4x4 = 66, --- 4×4 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  ASTC_HDR_5x5 = 67, --- 5×5 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  ASTC_HDR_6x6 = 68, --- 6×6 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  ASTC_HDR_8x8 = 69, --- 8×8 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  ASTC_HDR_10x10 = 70, --- 10×10 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  ASTC_HDR_12x12 = 71, --- 12×12 픽셀 블록을 128비트로 압축하는 RGB(A) HDR ASTC 형식입니다.
  RG32 = 72, --- RG 성분을 채널당 16비트로 저장하는 32비트 형식입니다.
  RGB48 = 73, --- RGB 성분을 채널당 16비트로 저장하는 48비트 형식입니다.
  RGBA64 = 74 --- RGBA 성분을 채널당 16비트로 저장하는 64비트 형식입니다.
}

---@enum sg.TextureWrapMode @UV가 기본 범위를 벗어났을 때 Texture의 샘플링 방식을 구분합니다. 무늬가 반복되는지, 가장자리 색이 늘어나는지 해석할 때 사용합니다. Texture의 wrapMode와 각 축의 wrapModeU/V/W 조회값을 이 enum과 비교합니다. 명명 상수는 읽기 전용이며 상수를 읽거나 비교하는 작업은 Texture를 생성·변경하지 않습니다.
sg.TextureWrapMode = {
  Repeat = 0, --- 범위를 벗어난 UV에서 텍스처를 반복합니다. 바닥이나 벽처럼 무늬를 이어 붙이는 설정을 해석할 때 사용합니다.
  Clamp = 1, --- 범위 밖에서는 가장자리 픽셀을 사용합니다. 끝 색이 바깥으로 이어지는 결과이며 반복 타일과 구분합니다.
  Mirror = 2, --- 정수 경계마다 방향을 뒤집어 반복합니다. 같은 방향으로 반복하는 Repeat와 달리 인접 타일의 방향이 번갈아 달라집니다.
  MirrorOnce = 3 --- 한 번 반사한 뒤 가장자리 픽셀로 제한합니다. Mirror처럼 반사를 계속 반복하는 설정이 아닙니다.
}

---@enum sg.TMP_VertexDataUpdateFlags @TextMeshProUGUI.UpdateVertexData가 어떤 정점 배열을 mesh에 전달할지 선택하는 플래그입니다. 문자열을 바꾸거나 글자 geometry를 새로 계산하는 기능과 구분합니다. Uv4 플래그를 포함해도 Uv4 데이터는 반영되지 않습니다.
sg.TMP_VertexDataUpdateFlags = {
  None = 0, --- 선택한 정점 배열 복사 플래그가 없는 값입니다.
  Vertices = 1, --- 정점 위치 배열을 mesh에 전달하는 플래그입니다.
  Uv0 = 2, --- 첫 UV 배열을 mesh에 전달하는 플래그입니다.
  Uv2 = 4, --- 두 번째 UV 배열을 mesh에 전달하는 플래그입니다.
  Uv4 = 8, --- Uv4 데이터용으로 정의된 플래그입니다.
  Colors32 = 16, --- 정점 색 배열을 mesh에 전달하는 플래그입니다.
  All = 255 --- 모든 데이터 플래그 비트를 포함하는 값입니다.
}

---@enum sg.UIDragEndReason @UIObject의 드래그 종료 이벤트에서 종료 사유를 해석하는 enum입니다. 입력 이벤트의 ButtonState.Release와 별도입니다. 드래그가 끝났다는 사실과 다른 UI가 드롭을 수락했다는 사실은 서로 다른 이벤트로 확인합니다.
sg.UIDragEndReason = {
  Drop = 0, --- 드래그 세션이 드롭 경로로 끝났음을 나타냅니다.
  Cancel = 1 --- 드래그 세션을 취소 경로로 정리했음을 나타냅니다.
}

---@enum sg.WorldCanvasBillboardMode @WorldCanvas.billboardMode 에 사용하는 회전 범위입니다. billboardEnabled가 켜지고 현재 Client GameCamera가 있어야 실제 회전에 사용됩니다. 표시 회전은 현재 Client에서 처리합니다.
sg.WorldCanvasBillboardMode = {
  Full = 0, --- 카메라와 Canvas의 높이 차이를 포함하는 billboard 모드입니다. 월드 up을 기준으로 회전하므로 카메라 roll을 그대로 복제하지 않습니다.
  YAxisOnly = 1 --- 수직축을 유지하며 카메라 쪽을 향하는 billboard 모드입니다. 카메라가 Canvas의 수직 위/아래에 있어 수평 방향이 사라지면 회전을 갱신하지 않습니다.
}

---@enum sg.WrapMode @AnimationClip·AnimationCurve의 키 구간 바깥 시간을 다루는 방식입니다. TextureWrapMode의 UV 반복·Clamp와 다른 enum입니다. Default는 상위에 설정한 반복 방식을 읽으므로 단일 고정 재생 결과로 해석하지 않습니다.
sg.WrapMode = {
  Once = 1, --- 끝에 도달하면 재생을 멈추고 시간을 처음으로 되돌리는 방식입니다.
  Loop = 2, --- 끝에 도달하면 처음부터 다시 이어가는 반복 방식입니다.
  PingPong = 4, --- 시작과 끝 사이를 앞뒤로 왕복하는 방식입니다.
  Default = 0, --- 상위에 설정된 기본 반복 방식을 사용하는 값입니다.
  ClampForever = 8, --- 끝에 도달해도 마지막 프레임을 유지하며 재생 상태를 계속하는 방식입니다.
  Clamp = 1 --- 이 버전에서 Once와 같은 정수 값을 가진 별칭입니다.
}

