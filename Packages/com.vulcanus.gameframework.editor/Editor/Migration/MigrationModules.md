# 재미스미스 마이그레이션 — 개발자 확장

창작자는 게임을 선택하고 변경 내용을 확인합니다. C# 개발자는 버전별 규칙을 `MigrationReleaseModule`로 추가합니다. 구체 클래스는 `TypeCache`로 자동 등록됩니다. 다른 Editor assembly에서도 public 기본 생성자로 등록할 수 있습니다.

## 기본 경로

| 모듈 | 대상 | 동작 |
| --- | --- | --- |
| `CurrentLuaApiMigrationModule` | 선택한 게임 | 배포된 최신 API 기준과 참조 Lua를 읽기 전용으로 비교 |
| `DefinitionVersionMigrationModule` | Definition 기반 데이터 | 저장된 스키마와 지원 스키마 비교; 모르는 버전을 완료 처리하지 않음 |
| `LegacyGameModeFlowModule` | 기존 GameMode | 기존 Asset → Project → Room → Game → Scene 실행기를 연결; 기존 백업·진행 기록 유지 |
| `M2LayerAuthorityMigrationModule` | M2 VLayer 또는 `_layerIndex`가 남은 선택 게임 | 이름·충돌 의미와 GameObject 권한을 분석하고 안전한 파일만 백업 후 M3로 변환 |

최신 API 검사와 특정 버전의 데이터 변환은 독립적입니다. API 변경 이력을 버전마다 등록할 필요는 없습니다. 툴 배포 준비 시 `Refresh shipped API baseline`으로 기준을 갱신하고 생성 바인딩을 검증합니다. 창작자 검사 중에는 API 기준을 새로 만들지 않습니다.

## 새 모듈의 계약

1. `Id`는 배포 후 유지하는 고유 식별자입니다. 중복 ID, 누락된 선행 모듈과 순환 의존성은 분석을 중단합니다.
2. `VersionRange`는 화면에 표시할 설명입니다. **실제 적용 조건은 `AppliesTo`에서 저장된 스키마나 기능 버전을 읽어 판정**합니다. 설명 문자열이나 도구 실행 날짜로 적용 여부를 판단하지 않습니다.
3. `Checks`는 `Api`, `Definition`, `Scene`, `Prefab` 조합입니다. `context.PathsFor(Checks)`로 필요한 파일만 얻을 수 있습니다.
4. `Analyze`는 읽기 전용입니다. `Impacts`에는 파일·오브젝트·필드·변경 설명을 넣고, 실행을 막아야 하는 문제는 `Issues`에 넣습니다. API 의심 코드는 `Review` 영향으로 표현합니다.
5. 변환 모듈만 `CanApply`를 재정의합니다. `NeedsMigration`과 **생성·수정·제거할 모든 파일의 상대 경로**를 `WritePaths`에 선언합니다. 상위 디렉터리, 절대 경로, 다른 프로젝트와 공유하는 루트는 허용하지 않습니다.
6. `Prerequisites`에는 실제 필요한 선행 모듈 ID만 넣습니다. 해당 모듈은 현재 대상에도 적용되어야 합니다. 다른 버전에서 이미 완료된 선행 변환이라면 현재 검사에 그 의존성을 선언하지 않습니다.
7. `Apply`는 선언한 파일만 변경합니다. Unity 객체는 `SerializedObject` 등으로 수정하고 dirty 상태를 표시하거나 저장합니다. 씬 저장은 해당 모듈 책임입니다. C# 플러그인은 파일 시스템 격리 환경이 아니므로 선언 범위 준수는 코드 리뷰와 검증이 필요합니다.
8. 실행기는 원본·meta 변경 여부, 미저장 데이터, 읽기 전용 파일을 확인하고 원본/meta를 백업합니다. 새 파일은 실행 기록에 `Create`로 남깁니다. 변환 후 재검사를 통과해야 완료 기록을 남깁니다. 실패 시 다음 변환을 실행하지 않으며 자동 롤백은 하지 않습니다.

```csharp
// 별도 Editor assembly에 두는 읽기 전용 확장 예시.
public sealed class GameSchemaNotice : MigrationReleaseModule
{
    public override string Id => "my-feature.game-schema-review.v1";
    public override string Title => "게임 데이터 확인";
    public override string VersionRange => "Game Definition 1";
    public override MigrationChecks Checks => MigrationChecks.Definition;

    public override bool AppliesTo(MigrationModuleContext context) =>
        context.Entry is GameDefinition game && game.SchemaVersion == 1;

    public override MigrationModuleAnalysis Analyze(MigrationModuleContext context)
    {
        var result = new MigrationModuleAnalysis();
        foreach (var path in context.PathsFor(Checks))
        {
            // 소유 기능의 검증 규칙을 실행하고 필요한 Issues / Impacts만 추가합니다.
        }
        return result;
    }
}
```

## 검사 범위와 화면

- `Assets`의 GameMode/GameDefinition을 먼저 찾습니다. 없으면 내부 Package 게임 선택을 펼칩니다. 게임 목록에는 최종 표시 이름만 넣고, 동명이면 번호로 구분합니다. Assets에 게임이 있으면 내부 선택과 에셋박스 탭을 숨깁니다.
- Definition 게임의 Lua는 게임 참조와 상위 Project/Room 공통 데이터 참조를 포함합니다. 다른 게임의 Lua와 참조되지 않은 동적 로딩 파일은 자동으로 포함하지 않습니다. 프로젝트 전체의 데이터 연결 검증은 별도로 표시합니다.
- 내부 에셋박스 탭은 장치 카테고리와 하위 카테고리를 검사합니다. 로컬 에셋이 없으면 검사하지 못했다고 표시하며 다운로드하지 않습니다.
- 씬 영향에는 오브젝트 경로와 `GlobalObjectId`를 기록합니다. 삭제 후 찾을 수 없으면 기록된 이름을 표시하며 같은 이름의 다른 오브젝트를 임의로 선택하지 않습니다.
- 지원하지 않는 GameMode 배치 구조나 모르는 Definition 버전은 별도 어댑터가 필요합니다. 파일 이동이나 버전 증가만으로 성공 처리하지 않습니다.

## 검증과 배포

API-only / serialization-only / combined 선택, 적용 대상 아닌 버전, 중복·순환·누락 의존성, 다른 게임 제외, 원본/meta 변경, 백업, 실패, 재실행을 확인합니다. Unity import, 화면 상호작용, 실제 Scene/Prefab 저장과 Play 검증은 C# 빌드와 별도입니다. 보고서와 원본 백업을 보관한 뒤 배포합니다.

## 에이전트 작업 패키지

분석 화면의 **에이전트 수정용 자료 내보내기**는
`gameframework.migration-agent-work-package/v1` JSON을 생성한다. 이 파일은
`$vworkspace-migrate-framework-templates`의 candidate receipt이며 자동 실행
명령이 아니다.

- `rules`는 적용된 모듈 또는 flow step의 ID, 버전 범위, fingerprint와 문제를
  보존한다.
- `files`는 분석 파일의 asset GUID, SHA-256, 근거 사본 경로와 내보내기 후 원본
  불변 여부를 기록한다.
- `diagnostics`는 안정 ID, 규칙 ID, Lua 위치, 직렬화 오브젝트·필드, 대체 방향,
  근거와 재검사 조건을 연결한다.
- 분석기가 얻지 못한 object/event 세부 정보는 빈 값을 의미 있게 해석하지 않고
  `unavailable`에 기록한다.
- 출력과 `.evidence` 폴더는 `Assets`·`Packages` 밖에만 만든다. 내보내기는
  선택 게임 데이터를 저장하거나 임포트하지 않는다.

수정 후에는 같은 선택에서 **수정 결과 다시 검사**를 실행한다. 진단이 사라졌다는
사실은 정적 분석 조건 해소만 의미하며 Unity import, 직렬화 상태와 Play는 별도
검증한다.

## Lua API 의미 분석

게임과 에셋박스 검사는 같은 `MigrationLuaInspection`을 사용합니다. 선택 범위의 Lua 경로를 정규화·중복 제거하고 파일별 한 번 분석합니다. 장치 탭은 전체 장치의 의존 Lua를 모아 한 번 검사합니다. API 검사에서는 씬을 열거나 프리팹·ScriptObject 인스턴스의 연결을 수집하지 않습니다. 데이터 마이그레이션의 씬 검사는 별도입니다.

ANTLR 문법 트리에서 지역 범위, 재할당, 별칭, 분기와 제한된 함수 반환을 검사합니다. Lua `and`의 왼쪽 truthy 객체 타입은 반환 타입에 합치지 않습니다. 생성 바인딩의 반환 타입, 소스 선언과 런타임 주입 계약으로 후속 API를 확인합니다. 실제 에셋 연결이 필요한 타입·다른 사용자 스크립트 참조는 확정하지 않습니다.

없는 멤버는 확인 필요, 불확실한 타입은 판정 보류로 남기며 Lua 원본 파일·줄로 표시합니다. 구문 분석 실패를 정상 처리하지 않습니다. 같은 타입·상속의 이름과 호출 형태가 맞는 대체 후보를 제시하지만 동작 동등성은 보장하지 않습니다.

동적 로딩·메타테이블, 전체 호출 그래프·부작용·실행 순서, 무제한 반복문, 전체 테이블 구조, nil 안전성·권한·인자/오버로드 호환성은 확정하지 않습니다. 실제 파서와 production 검사기의 회귀 assertion은 `MigrationLuaSemanticTests`에 보관합니다.

## M3 직렬화 손실 규칙

API 토큰 검사와 별도로 `serialized.m3.removed-fields` 모듈의 `MigrationApiCompatibilityAnalyzer`는 2.2.0에서 2.3.0으로 이동할 때 복원되지 않는 씬·프리팹 YAML을 검사한다. GameMode와 Definition 기반 진입 모두에 적용되는 읽기 전용 모듈이다. `ScriptObjectVo`의 `_customEvents`와 `_LfunctionInfoContainer`, `ScenePlayerServiceVo`의 기존 직렬화 이벤트 14개가 현재 규칙이다. 실제 함수 또는 persistent listener가 저장된 항목만 `Scene` 또는 `Asset` 영향으로 보고하며 자동 변경하지 않는다.

새 릴리스에서 직렬화 필드나 타입을 제거할 때는 소스/대상 버전, 소유 컴포넌트, 이전 필드명, 데이터 존재 판정, 새 대응 경로를 이 규칙에 추가하고 embedded component와 prefab override를 함께 검증해야 한다.

## M2 → M3 Layer Authority 규칙

`layer-authority.m2-to-m3`는 기존 릴리스 모듈 계약 안에서 동작한다. M2 `layers`의 논리 인덱스를 해당 이름으로 해석해 M3 고정 시스템 슬롯 또는 사용자 11–20에 대응시키고, M2의 허용 `collisions`를 M3의 `_ignoredCollisionPairs`로 반전한다. 씬·프리팹 embedded component의 `_layerIndex`는 `m_GameObject.fileID`로 소유 GameObject를 찾아 `m_Layer`로 옮긴 뒤 제거한다.

원본 VLayer가 없거나 범위에 서로 다른 매핑이 공존하면 실행하지 않는다. self collision pair, prefab instance property override, `_layerIndex` 소유자가 아닌 M3 금지 Layer도 차단한다. LayerMask는 이름에 layer/mask가 함께 있는 serialized field를 검토 대상으로 표시할 뿐 비트를 추측해 바꾸지 않는다. 분석이 안전할 때만 `WritePaths`를 기존 백업·fingerprint·재검사 실행기에 넘긴다.

## 런타임 주입 계약

`runtimeContracts`는 생성 wrapper 밖에서 Lua this에 제공하는 값의 이름·CLR 타입·availability·mayBeNil·source를 저장합니다. `LuaApiTagProvider`는 `LuaApiSupporter.cs`에 있습니다. 활성 상수·대입을 수집하고 기준 생성기에서 타입·수명을 선언합니다.

- `scriptObject` / `serviceApi`: 스크립트 초기화 뒤 제공되는 공개 타입 계약.
- `callerId` / `callerPlayer`: 호출자 컨텍스트. Player는 nil일 수 있고 RPC 뒤 이전 값으로 복원됩니다.
- 이 정보는 필드·타입 검사 근거이며 초기화 순서·RPC 유효 범위·nil 안전성까지 증명하지 않습니다.
- 새 주입 계열을 추가하면 소스·타입·수명을 검토하고 baseline을 재생성합니다. 게임별 예외표로 처리하지 않습니다.

## 확인된 API 변경 안내

최신 기준의 `changes`는 이전 심볼, 현재 심볼, 변경 종류, 대응 방법, 근거를 보관합니다. 공개 필드의 `FormerlySerializedAs`와 현재 바인딩을 통해 이름 변경을 수집합니다. UIWidget 제거는 제외된 legacy 소스와 현재 공개 타입을 대조한 보완 계약입니다. 이 데이터는 전체 버전별 스냅샷이나 문자열 유사도 추정과 구분됩니다.

확인된 변경을 기본 결과로 표시합니다. 변경 소유 타입이 추론 타입의 하위 타입이면 대상 타입 확인을 요구합니다. 이력이 없는 누락과 추론 보류는 접힌 영역에 보관합니다. 새 제거·이동·동작 변경은 기준 생성기의 변경 계약에 근거와 대응법을 추가해야 합니다.

에셋박스 검사는 카테고리 이름에 의존하지 않고 카탈로그의 로컬 prefab/asset/Lua에서 의존 Lua를 모읍니다. UI 장치도 포함하며 파일당 한 번만 검사합니다.
