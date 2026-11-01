# GameFramework routing matrix

This document is the Router's canonical routing contract for composite requests. Include only Skills required by the requested changes. If a combination is not listed, stop and ask the user for clarification until the required domains and order are confirmed.

## Direct selection

For a single-domain request, select the corresponding Skill directly without using the Router.

| Request domain | Skill to select directly |
| --- | --- |
| Docs research | `zammy-docs-research` |
| Lua authoring | `zammy-lua-scripting` |
| Entity inspection | `zammy-entity-inspection` |
| Entity authoring | `zammy-entity-authoring` |
| Component authoring | `zammy-component-authoring` |
| UI authoring | `zammy-ui-authoring` |
| RectTransform layout authoring | `zammy-entity-inspection` → `zammy-ui-authoring` |
| Settings/Input authoring | `zammy-settings-authoring` |
| Editor menu operation | `zammy-editor-operations` |
| AssetBox/Palette asset management | `zammy-asset-management` |
| Playtest/debugging | `zammy-playtest-debugging` |

## Composite workflows

Invoke child Skills from left to right in the order shown in each row. Add `zammy-docs-research` at the beginning only when documentary evidence is required.

| Composite task | Required ordered Skills |
| --- | --- |
| Lua behavior change on an existing UI | If the Lua asset path is known and no Scene or ScriptObject binding inspection is needed, select `zammy-lua-scripting` directly. Otherwise: `zammy-entity-inspection` → `zammy-lua-scripting`. |
| Lua + Entity + Component authoring | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-lua-scripting` → `zammy-component-authoring` |
| Lua + UI control creation or layout | `zammy-entity-inspection` → `zammy-lua-scripting` → `zammy-ui-authoring`; add `zammy-component-authoring` only when serialized Component configuration is requested. |
| Lua + Entity + UI control/layout + Component | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-lua-scripting` → `zammy-ui-authoring` → `zammy-component-authoring`; include each authoring Skill only for its requested change. |
| UI + Component | `zammy-entity-inspection` → `zammy-ui-authoring` → `zammy-component-authoring` |
| Scene changes | `zammy-entity-inspection` → `zammy-entity-authoring`; add `zammy-component-authoring` only for serialized Component changes. |
| Prefab placement/removal | `zammy-entity-inspection` → `zammy-entity-authoring` |
| AssetBox import followed by Scene placement | `zammy-asset-management` → `zammy-entity-inspection` → `zammy-entity-authoring` |
| Settings/Input changes | `zammy-settings-authoring` |

## Optional runtime verification

- Append `zammy-playtest-debugging` after the authoring Skills only when the user explicitly requests runtime verification or an acceptance criterion explicitly requires runtime evidence. A change that may affect runtime does not by itself authorize Test Play.
- When runtime verification is requested, fill the `Runtime verification targets` fields in `zammy-gameframework-router/SKILL.md` from the user's request or explicit acceptance criteria: behavior, expected result, check method, and required preconditions. Leave unsupported or unknown methods unresolved; do not invent a test procedure.
- Use `zammy-playtest-debugging` directly for a read-only play-state or Console request when applicable. Read-only inspection does not authorize `editor.play`, `editor.play_test`, `editor.pause`, or `editor.stop`.
- If the request only asks to create or edit an asset, Entity, Component, UI, or setting, complete the domain Skill's read-back and required save evidence without starting Test Play. Report runtime behavior as unverified when it was not requested or observed.
- Preserve an existing Play Mode session. Follow the Playtest Skill's explicit authorization and state preconditions before any Play Mode mutation.

## Optional research and confirmation

- If an API, event, service, error cause, or workflow prerequisite is unclear, invoke `zammy-docs-research` before the relevant domain Skill.
- Skip research when the handoff already contains the required documentary evidence.
- For Lua routes, confirm the asset origin and whether a Custom copy is required before mutation. Official/Package assets remain read-only until a supported Custom target is confirmed.
- For existing ScriptObjects, preserve the relative order of exposed members. Stop when the order or its preservation cannot be confirmed from authoritative evidence.
- For UI routes, confirm that the target is an active-scene instance. Prefab asset, Prefab instance, and Prefab apply/override requests are outside the current route contract and must stop before mutation.
- For generic Editor menu operations, delegate the exact requested menu path to `zammy-editor-operations`; do not substitute a guessed domain tool or call the menu tool from the Router.
- For prefab placement/removal, use the Entity authoring route. Add Playtest only under `Optional runtime verification`.
- Read-only discovery may begin from a confirmed target description, current selection, or bounded search scope before an `instanceId` is known. Do not infer identity from a guessed name or path.
- Resolve and confirm each required value at the stage that provides authoritative evidence: Entity identity and context during inspection, Lua `assetPath` and `contentHash` when reading its source, and Component/property identifiers from current Component inspection. Require the values used by a mutation to be confirmed immediately before that mutation; do not require unrelated IDs in advance.
- If discovery returns multiple candidates, the Editor session changed, a session-scoped ID is stale, or an operation-required value remains unresolved, stop before the dependent read or mutation and rediscover or ask the user.
- If the save scope or dirty state is unclear, stop the domain Skill's changes and ask the user for confirmation.
- If a child Skill is unavailable or the request combination does not match the table, do not invent an MCP call order.

## Handoff ordering

Each child Skill carries the previous step's results into the next handoff.

1. The Router confirms the request and domains.
2. Record Docs evidence when needed.
3. The inspection Skill confirms the target identifiers.
4. The authoring Skill makes changes within the handoff's allowed scope.
5. The authoring Skill records the read-back and validation results.
6. If runtime verification was requested, the playtest/debugging Skill verifies the requested runtime state. Otherwise the authoring Skill's read-back and required save evidence conclude the workflow; do not infer runtime success.
