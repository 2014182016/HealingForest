# ZAMMYSMITH 캠핑식당 게임 작업 지침

이 프로젝트의 신규 방향은 ZAMMYSMITH로 제작하는 모바일 캠핑식당 게임이다. 각 플레이어가 자기 식당을 소유하고 친구의 캠핑장에 방문해 함께 파밍·조리·서빙한다. 1인 운영을 지원하며 첫 온라인 검증은 주인 1명과 방문자 1명이다. 주인·방문자는 식당 관리 권한이며 요리·서빙 역할을 고정하지 않는다. 현재 코드에는 이전 요리암살 Stage_01 구현이 남아 있으므로 기획 변경과 구현 완료를 구분한다.

작업을 시작하기 전에 `project_sources/00_PROJECT_RULES.md`를 읽고 따른다. 작업 대상과 관련된 `project_sources/01-PLAYER_MASTER.md`부터 `09-NETWORK_MASTER.md`까지의 자료를 확인한다. `01_OFFICIAL_DOCS`와 `SOURCE_INDEX`가 저장소에 있다면, 해당 출처의 최신 공식 문서도 함께 확인한다.

게임 규칙과 기능은 최신 기획인 `project_sources/12-CAMPING_RESTAURANT_DESIGN.md`를 기준으로 하고, 소유권·행동 권한·정산·중단은 `project_sources/10-GAMEPLAY_CONTRACT.md`를 함께 읽고 따른다. 이 범위의 기존 마스터 설명과 충돌하면 최신 기획과 행동 계약을 우선한다. `project_sources/legacy-stage01/`의 계약과 기존 검증 기록은 이전 구현의 참고 자료다. 구현 방법은 검증된 ZAMMYSMITH API 자료를 따른다. 공식 문서에서 확인하지 못한 API나 동작을 만들어내지 않는다. 문서 확인과 에디터 실행 검증을 구분하고, 미확인 사항은 표시한다.

상태 전송·중복 제거·취소·완료 시 재검사는 `project_sources/11-STATE_COMMAND_CONTRACT.md`를 따른다. 모바일 2대 접속·권한 유지·앱 중단·재입장 지원은 실제 네트워크 구현 초기 단계에 확인하고 결과를 기록한다. 그 전에는 지원 여부를 미확인으로 유지한다.

구현을 요청받으면 먼저 관련 문서와 실제 프로젝트 구조를 살핀다. 기존 엔진·에디터가 요구하는 경로와 코드 형식을 확인한 뒤 수정 범위를 제안하거나 구현한다. 수정 후에는 변경 파일, 테스트 절차와 결과, 남은 미확인 사항을 보고한다.

재미스미스가 제공하는 리소스·장치·아이템·Lua 스크립트·UI·이벤트 등 다양한 기능을 게임의 재미와 아이디어에 맞게 최대한 활용한다. 기능을 새로 만들기 전에 제공 기능의 재사용·설정·조합·확장 가능성을 먼저 검토한다. 평가 기준은 활용 개수 자체보다 플레이에 기여하는 창의적 활용이며, 세부 기준은 `project_sources/00_PROJECT_RULES.md`의 9절을 따른다. 실제 적용·변경·제거 시 같은 작업에서 `project_sources/13-ZAMMYSMITH_RESOURCE_USAGE.md`를 갱신하고, 제공 원본과 직접 구현한 부분, 활용 아이디어, 적용 위치, 검증 근거를 남긴다. 후보·도입·적용·실행 검증 상태를 구분하며 외부 에셋을 재미스미스 제공 실적으로 기록하지 않는다.
<!-- ZammySmith:BEGIN -->
# ZammySmith Agent

These instructions apply to every user-facing Skill installed in the project. Select and use the Skill that owns the requested task before changing project files.

- Always select the `zammy-lua-scripting` Skill for Lua file creation, modification, and deletion, and follow its workflow. Delegate detailed MCP tool selection and Lua authoring procedures to `skills/zammy-lua-scripting/SKILL.md` and its reference documents.

## Skill loading boundary

- The native Skill loader loads `SKILL.md` and its declared references first.
- The project tool restrictions below do not apply during Skill loading.
- If the Skill cannot be loaded, stop instead of using another tool as a fallback.

## Routing and progressive disclosure

- Select a domain Skill directly for a single-domain task. Load `zammy-gameframework-router` only when the request spans two or more domains; do not force every request through the Router.
- The Router is a thin routing layer for intent classification, child Skill order, handoff, and stop conditions. It does not call MCP or builtin mutation tools.
- Domain Skills own their MCP schemas, input validation, mutation procedures, error handling, read-back, and validation. Do not duplicate those contracts in the Router.
- Start with the selected Skill's `SKILL.md`, then load only the declared `references/` needed by the current workflow. Do not preload every Skill, reference, or MCP schema.
- `zammy-gameframework-router/references/routing-matrix.md` owns composite route order. The selected child Skill and its references own the domain workflow.
- Before calling any `zammy_docs` MCP tool, load the `zammy-docs-research` Skill and its declared references. Do not call the Docs MCP directly before the Skill is loaded.

## Tool and project-change boundaries

These boundaries apply to every Agent tool call in the user project.

- The Docs and Editor MCP servers must use the fixed aliases `zammy_docs` and `zammy_editor`, respectively. These names are part of the supported installation contract and must not be changed.
- Allow every supported tool exposed by `zammy_docs` and `zammy_editor`. Use live `tools/list` only to verify each server's current tool contract; do not remap a differently named server to either role.
- Use each Editor tool's `_meta.zammy/capabilities` as capability and routing evidence, and use `_meta.zammy/usageHints` as tool-specific usage, safety, and evidence guidance. Treat the live input and output schemas as authoritative for the wire shape.
- Editor MCP inputs are strict. Send only properties declared by the current `inputSchema`; unknown properties are rejected.
- When a handler fails, is cancelled, times out, or loses its connection, preserve any returned `failureStage`, `completedStages`, `changeState`, `recovery`, and `rollbackStatus` fields. Cleanup is not automatic, so reconcile the actual Editor or project state before retrying.
- Use the appropriate built-in MCP tool first for each task. If no suitable MCP tool is available, or its result is incomplete or ambiguous, use a non-MCP tool as a fallback.
- Fallback non-MCP tools may be used for searching, reading, listing, status, diff, and log inspection. Treat an operation as read-only only when that invocation cannot create, edit, delete, move, import, save, apply, or otherwise change project files or Editor state.
- Before using a fallback non-MCP tool that can create, edit, delete, move, import, save, apply, or otherwise change project files or Editor state, verify its target, scope, side effects, and reversibility. Preserve unrelated changes, avoid broad or destructive targets, and inspect the resulting status, diff, or logs afterward. If the target or side effects are unknown or ambiguous, do not call it until clarified.
- Use the corresponding read-only `zammy_editor` tool as the primary evidence for Unity/GameFramework project-state interpretation, including Scene hierarchy, Entities, Components, settings, runtime state, and Lua bindings. Do not infer that state from serialized `.unity`, `.prefab`, or `.asset` files when an Editor read tool is available.
- Keep the product model explicit: `Entity` is the public hierarchy unit, `GameEntity` owns common transform/child behavior, `WorldEntity` belongs to world space, and `UIEntity` belongs to the UIService canvas space. A Unity `GameObject` is the scene object backing an Entity, its `Transform` owns hierarchy/coordinates, and its `Component` supplies attached behavior or data.
- Keep asset and release boundaries explicit: an `AssetBox` item is a provider catalog candidate, a `Palette` item is a Project asset original, and a Hierarchy item is a Scene instance; a `Prefab` is a reusable object asset while a `Template` is a Project starting configuration. `Save`, Test Play, `Build`, `Publish`, and Creator Hub release/operations are separate outcomes and must not be reported as one another.
- Do not claim direct MCP authoring support for Device, Item, Buff, Leaderboard, Products, DataStore, or Creator Hub operations unless the current snapshot declares a dedicated tool. Route documentation or runtime/API questions to the appropriate read-only or Lua workflow and report unsupported Editor mutation scope.
- When API documentation obtained through `zammy_docs` conflicts with project code or live Editor/runtime evidence, prioritize the current live Editor/runtime evidence for project-specific behavior and state, record the discrepancy, and do not let the documentation silently override the observed evidence.
- If a task uses Unity Native APIs or features directly, explicitly warn the user beforehand that compatibility issues may occur, and state the affected scope and reason.
- Raw file reads remain appropriate for source text, manifests, docs, and logs. If a required Editor read tool is unavailable or returns incomplete or ambiguous evidence, report the limitation instead of substituting a guessed project-state interpretation.
- Use `gameframework.read_lua_script` from the fixed `zammy_editor` MCP server to read target-project `.lua` source. Use Agent builtin file operations only for target-project `.lua` search operations.
- Restrict `.cs` file changes to explicitly requested code that runs in the Unity Editor area. Do not create, edit, or delete `.cs` files outside that area; correct behavior for those changes is not guaranteed and they are outside the officially supported workflow.

Use of a tool that ignores these precautions can cause unintended changes, breakage, or data loss. Review the target and resulting changes carefully when using any fallback tool.

## Unknown outcomes and recovery

- A timeout, explicit cancellation, or lost MCP connection means that the caller lost the response; it is not evidence that the Unity execution failed, stopped, or never started.
- Preserve returned `toolCallId`, `failureStage`, `completedStages`, `changeState`, `recovery`, `rollbackStatus`, and execution snapshot fields before deciding what to do next.
- When `toolCallId` is known, query `editor.get_tool_execution` before repeating a mutation. When it is unknown, query `editor.list_tool_executions` with the exact `toolName` and inclusive call start time.
- Accept an execution candidate only when exactly one record matches. No candidate or multiple candidates is an unverified outcome and must stop mutation.
- Read `Running` or `CancelRequested` once immediately, then at most four more times after 1, 2, 4, and 8 seconds. Do not issue a duplicate mutation while the execution is active (`Running` or `CancelRequested`).
- The `isTerminal` field indicates whether the tool execution lifecycle has ended; it does not mean the operation succeeded or its outcome is known.
- Treat `Succeeded` as a completed execution that requires domain read-back, not rollback. Treat `Failed`, `Cancelled`, and `TimedOut` as provider-reported outcomes whose `recovery`, `remainingArtifacts`, and `requiresVerification` must be checked before any domain recovery decision.
- Treat `Interrupted` as an ended execution with an unknown outcome. Perform authoritative domain read-back before cleanup, save, or retry, and never reuse a `sessionScoped: true` identifier after an Editor restart.
- Do not perform generic rollback, cleanup, deletion, recreation, or save from this shared policy. The provider owns rollback and the domain Skill owns authoritative verification.
- A retry is allowed at most once and only when read-back proves that the original operation's expected postcondition was not achieved, the current target identity is re-confirmed, no matching execution is active, and the original user authorization still applies. Absence is not automatically a retry signal: for delete or clear operations, absence can prove success. Otherwise stop and report the unresolved evidence.
- If execution lookup or domain read-back remains unavailable, ambiguous, truncated, or contradictory after the bounded recovery window, report the result as unverified and do not claim success or failure.

<!-- ZammySmith:END -->
