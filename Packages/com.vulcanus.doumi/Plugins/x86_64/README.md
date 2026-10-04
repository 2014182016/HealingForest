# Native Plugin 배치 위치

`Native~/`(CMake `UnityTerminalNative` 타깃) 빌드 결과인 `UnityTerminalNative.dll`(x86-64)이 이 폴더에 배치된다.

## 빌드 및 갱신 절차

```bash
cmake --build Native~/build --target UnityTerminalNative
cp Native~/build/UnityTerminalNative.dll Plugins/x86_64/UnityTerminalNative.dll
```

이후 Unity가 reimport하도록 `AssetDatabase.Refresh()`(또는 Editor 포커스 전환)를 트리거한다.

## PluginImporter 설정

Unity가 자동 감지한 설정을 Plugin Inspector(Project 창에서 DLL 선택)에서 확인한다. 이 DLL은 Editor 전용
native plugin이므로 `CPU: x86_64`, `OS: Windows`, "Any Platform" 해제 + "Editor" 플랫폼만 호환 체크가
되어야 한다(플레이어 빌드에는 불필요). 자동 감지 결과가 다르면 Plugin Inspector에서 직접 조정한다.

## 현재 상태 (US-TERM-12)

`Editor/Windows/NativeTerminalApi.cs`/`NativeTerminalHost.cs`가 이 DLL을 P/Invoke로 호출한다.
`SetBounds`/`SetVisible`/`Focus`는 아직 실제 native child window에 반영되지 않는다(US-TERM-14에서 구현).
