# USG StartUpSetting 사용 가이드

## 개요

USG StartUpSetting 패키지는 Unity Editor에서 Vulcanus Pro의 시작 환경, 로컬 Launcher, 멀티플레이 설정을 관리합니다.

## 요구 환경

- Unity 2022.3 이상
- USG Framework 1.2.0
- USG Editor Proxy 0.0.1

## 설정 창 열기

Unity Editor 메뉴에서 다음 경로 중 하나를 선택합니다.

- `USGFramework > StartUp Setting`
- Game Framework Editor가 설치된 환경: `Admin > StartUp Setting`

열린 `StartUpSetting Window`에서 실행 모드와 Zone Client/Server 설정을 편집할 수 있습니다.

## 설정 에셋

기본 설정 에셋은 다음 패키지 경로에 있습니다.

```text
Packages/com.unity.vulcanus.usgstartupsetting/Runtime/ScriptableObject/StartUpSettingDataSO.asset
```

Editor 실행 시 패키지는 이 에셋을 `AssetDatabase`로 로드합니다. 파일을 이동하거나 이름을 바꾸면 `StartUpSettingDefine.StartUpSettingDataSOPath`도 함께 수정해야 합니다.

## 시작 씬

Launcher 빌드와 Editor 시작 흐름은 다음 씬을 사용합니다.

```text
Packages/com.unity.vulcanus.usgstartupsetting/Runtime/Scenes/StartUpSetting.unity
```

파일을 이동하거나 이름을 바꾸면 `EditorFilePaths.StartUpSettingScene`도 함께 수정해야 합니다.

## Launcher 산출물

Windows Launcher 빌드 산출물은 다음 경로에 저장됩니다.

```text
Packages/com.unity.vulcanus.usgstartupsetting/Editor/Executables~/.Windows
```

`Executables~`는 Unity 임포트 대상이 아닙니다. 이 폴더의 파일은 Unity 에셋이나 네이티브 플러그인이 아니라 Editor 빌드 도구가 일반 파일 시스템 경로로 관리하는 산출물입니다.

## 네임스페이스

런타임 API:

```csharp
using USGStartUpSetting.Runtime;
using USGStartUpSetting.Runtime.GameFramework;
```

Editor API:

```csharp
using USGStartUpSetting.Editor;
using USGStartUpSetting.Editor.GameFramework;
```