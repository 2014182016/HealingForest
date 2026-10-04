# MCP 실패 및 복구 정보

## 적용 범위

GameFramework 등록 툴 72개를 검토하여 상태 변경 툴 43개에 단계/대상 추적을 연결했다. 조회 툴은 원복하지 않는다. 공통 `GameFrameworkDoumiToolHandler`는 일반 예외 발생 시 기존 오류 코드/메시지와 함께 `Result`에 복구 정보를 반환한다. 성공 응답은 기존 형식을 유지한다.

기본 Doumi 패키지는 현재 Git 패키지 캐시로만 제공되어 수정하지 않았다. 기본 `file.write`의 실패 중간 단계/백업 처리, 호스트의 취소·타임아웃 응답 전달은 원본 Doumi 저장소에서 추가 구현해야 한다. 현재 호스트는 일반 실패의 `Result`를 보존하지만, 취소 예외에 첨부한 `mcpRecovery`는 전달하지 않는다. 연결 종료/도메인 리로드에는 응답 자체가 없을 수 있다.

## 처리 정책

| 툴/범위 | 실패 시 처리 |
| --- | --- |
| `create_entity`, `create_ui_control`, `duplicate_entity`, `instantiate_prefab` | 반환받은 생성 Entity/GameObject의 ID, 존재 여부, 소속 정보를 보고한다. 자동 삭제하지 않는다. |
| `add_component` | 실행 전후 Component 차이를 보고한다. 메뉴 내부에서 예외가 나도 관측 가능한 추가분을 수집한다. |
| `create_lua_script`, `palette.create_folder` | 생성 후 확보한 에셋 GUID/경로로 잔여물을 보고한다. |
| `move_entity`, `set_local_transform`, `set_world_transform`, `set_component_properties`, `set_component_entity_reference` | 완료 전 실패 시 호출 전용 Undo 그룹으로 직렬화된 대상 상태를 원복하고 검증한다. Undo 그룹이 변경되면 자동 원복하지 않는다. |
| `set_exposed_variable`, `edit_exposed_list`, `assign_lua_script` | 직접 값 변경 구간은 Undo 대상이다. 알림/Expose 재생성 콜백 시작 이후에는 외부 영향이 있으므로 이전 상태 자료를 남겨 확인하도록 한다. |
| `set_component_asset_reference` | 저장 전 변경은 Undo 대상이다. `SaveAssets` 진입 이후에는 자동 원복하지 않고 이전 상태 자료를 남긴다. |
| 프로젝트 설정 9개: `set_environment_settings`, `set_chat_settings`, `edit_data_table_settings`, `set_zone_settings`, `edit_tag_layer_settings`, `set_layer_collision`, `set_language_settings`, `set_game_settings`, `set_input_binding` | 메모리 변경은 Undo 대상이다. 대상 에셋 저장 전 파일 백업을 남기고 저장/레이어 동기화 이후에는 상태 확인 대상으로 처리한다. |
| `write_lua_script`, `patch_lua_script`, `delete_lua_script`, `scene.save` | 쓰기/삭제/저장 전 파일과 `.meta`를 백업한다. 임포트 등 후속 단계 실패 시 백업 참조와 현재 해시를 제공하며 자동 덮어쓰지 않는다. |
| `delete_entity`, `destroy_prefab_instance`, `remove_component` | 삭제 대상과 진행 상태를 보고한다. 기존 Editor Undo를 유지하지만 실패 뒤 전체 Undo를 강제로 실행하지 않는다. |
| `assetbox.import_asset` | 반환된 복사 경로/GUID/중복 생성 가능성을 보고한다. 임포트 실패는 실패 응답으로 반환한다. 임포터가 결과 반환 전에 예외를 던지면 내부 잔여물은 확인 불가할 수 있다. |
| `editor.play`, `editor.pause`, `editor.stop`, `editor.play_test`, `editor.execute_menu_item`, `console.clear_logs` | 실행 단계와 확보 가능한 상태를 보고한다. 외부 실행/로그 삭제는 자동 역실행하지 않는다. |
| `set_selection`, `palette.reveal_asset`, `palette.add_bookmark`, `palette.remove_bookmark` | 선택 대상/에셋/북마크 상태를 보고하고 무조건 재실행하지 않는다. |

표에서 접두사를 생략한 툴은 `gameframework.*`이다. 등록되지 않은 Prefab Stage 열기 핸들러에도 동일한 단계 추적을 적용했다.

## 실패 응답과 호출자 처리

- `failureStage`, `completedStages`: 실패 당시 단계와 완료가 확인된 단계.
- `changeState`: `none`, `unknown`, `partial`, `applied`, `rolled_back`. `applied`는 변경 단계 완료 후 응답 구성 등이 실패한 경우에도 사용한다.
- `recovery.rollbackStatus`: 원복 성공/실패/미시도/Undo 이력 변경에 따른 생략 여부.
- `recovery.objects`, `observations`: 대상 ID, 생성 여부, 존재 여부, 에셋 경로/GUID, 파일 백업 또는 직렬화 이전 상태 자료.
- `automaticRetryAllowed`는 항상 `false`다. 먼저 상태를 재조회한 뒤 보완/정리/재시도를 판단한다. 생성 정보는 무조건 삭제하라는 요청이 아니다.

스킬은 실패 응답의 잔여물을 확인하고 이번 호출에서 만든 대상으로 확인된 것만 정리해야 한다. Instance ID는 현재 세션의 식별자이며 리로드 후 그대로 신뢰하지 않는다. 응답이 없으면 실패/미실행으로 단정하지 말고 에디터 준비 상태와 실제 결과를 재조회한다. Expose 지연 동기화는 별도로 완료 여부를 확인한다. 이 변경에서 스킬 자체는 수정하지 않았다.

Undo 보장은 추적한 직렬화 메모리 상태에 한정된다. 임의 콜백, 파일, 외부 프로세스, Scene dirty 플래그 전체까지 원자적 복구를 보장하지 않는다. 중첩 호출에서는 자동 Undo를 비활성화한다. 팩토리가 객체를 반환하기 전에 실패한 경우의 내부 생성물 추적/정리는 Framework 책임이다.

백업은 프로젝트 `Library/DoumiToolRecovery` 아래 저장한다. 성공 시 해당 호출의 파일 백업만 지우며 실패 시 보존한다. 자동 복구/자동 만료 기능은 없다. 복구 확인 후 사용자가 정리할 수 있다. 직렬화 자료와 백업에는 프로젝트 데이터가 포함될 수 있으므로 외부 공유하지 않는다. 복원 전 현재 내용과 대상 정체성을 확인해야 하며, `SaveAssets`가 저장한 다른 에셋까지 백업하는 것은 아니다.

## 검증

`DoumiMcpRecoveryTests`에 검증 실패, 생성 잔여물, 호출별 Undo, 외부 단계 보호, Undo 이력 변경, Component 부분 생성, 파일/메타 백업, 공통 오류 응답 테스트를 추가했다. 사용자가 Unity 테스트 통과를 확인했다.

2026-09-21 실제 MCP 호출로 정상 생성/변경/복제/삭제, 변경 전 실패, 생성 후 실패, 변경 중 Undo 원복, 파일 쓰기 후 실패, 변경 완료 후 실패를 검증했다. 실패 payload와 재조회한 상태가 일치했으며 테스트 씬의 Play Mode 진입/종료 시 Console 오류는 없었다. 임시 실패 주입 코드와 테스트 생성물은 제거했다. 이 검증은 Doumi 0.37.0 업데이트 전 결과이며, 업데이트 후 컴파일/회귀 확인과 기본 호스트의 취소·타임아웃 복구 정보 전달은 별도 확인이 필요하다.
