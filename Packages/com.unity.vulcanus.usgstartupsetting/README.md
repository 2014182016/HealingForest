# USG StartUpSetting

Vulcanus Pro 프로젝트의 시작 환경을 구성하고 로컬 Launcher와 설정 데이터를 연결하는 Unity 패키지입니다.

## 요구 환경

- Unity 2022.3 이상
- `com.unity.china.usgframework` 1.2.0
- `com.unity.vulcanus.usgeditorproxy` 0.0.1

## 주요 기능

- 시작 설정 데이터 편집 및 로드
- 시작 씬을 이용한 Launcher 빌드
- Windows Named Pipe 기반 설정 전달
- 로컬 멀티플레이 실행 환경 구성

## 패키지 구조

```text
Editor/
├── Executables~/
└── ...
Runtime/
├── Scenes/
├── ScriptableObject/
├── USGStartUpSetting.Runtime.asmdef
└── ...
Documentation~/
└── usg-startup-setting.md
```

`Editor/Executables~`는 Unity가 임포트하지 않는 외부 Launcher 빌드 산출물 경로입니다. Unity 에셋으로 취급하거나 네이티브 플러그인 경로로 옮기지 마십시오.

## 개발 시 주의사항

- 런타임 어셈블리 이름과 기본 네임스페이스는 `USGStartUpSetting.Runtime`입니다.
- Editor 네임스페이스는 `USGStartUpSetting.Editor`를 사용합니다.
- 시작 씬과 설정 에셋은 패키지 경로로 직접 로드되므로 이동할 때 관련 경로 상수도 함께 수정해야 합니다.
- `.meta` 파일을 보존하여 씬, ScriptableObject, asmdef의 GUID가 바뀌지 않도록 합니다.

사용 방법은 [패키지 문서](Documentation~/usg-startup-setting.md)를 참고하십시오.