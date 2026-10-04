# 변경 이력

이 문서는 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/) 형식을 따릅니다.

## [0.1.0] - 2026-07-27

### 변경

- 최소 지원 Unity 버전을 2022.3으로 변경했습니다.
- 런타임 코드를 `Runtime/` 레이아웃으로 정리했습니다.
- 시작 씬과 설정 ScriptableObject를 `Runtime/` 아래로 이동했습니다.
- Launcher 빌드 산출물을 Unity 임포트 대상에서 제외되는 `Editor/Executables~/`로 이동했습니다.
- 런타임 어셈블리 이름과 네임스페이스를 `USGStartUpSetting.Runtime`으로 변경했습니다.
- 시작 씬, 설정 에셋, Launcher 산출물의 하드코딩 경로를 새 레이아웃에 맞게 변경했습니다.
- 한국어 패키지 문서와 라이선스 안내를 추가했습니다.

### 제거

- 중복 어셈블리 메타데이터를 정의하던 `AssemblyInfo.cs`를 제거했습니다.
- 고아 `.meta` 파일과 불필요한 `.gitkeep` 파일을 제거했습니다.

### 마이그레이션

기존 사용자 코드는 다음 네임스페이스를 변경해야 합니다.

```csharp
// 이전
using USGStartUpSetting;
using USGStartUpSetting.GameFramework;

// 변경
using USGStartUpSetting.Runtime;
using USGStartUpSetting.Runtime.GameFramework;
```