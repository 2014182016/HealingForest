# GameFramework routing matrix

This document is the Router's canonical routing contract for composite requests. If a combination is not listed, stop and ask the user for clarification until the required domains and order are confirmed.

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

| Composite task | Skill order |
| --- | --- |
| Lua + Entity + Component | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-lua-scripting` → `zammy-component-authoring` → `zammy-playtest-debugging` |
| Lua + UI + Component | `zammy-entity-inspection` → `zammy-lua-scripting` → `zammy-ui-authoring` → `zammy-component-authoring` → `zammy-playtest-debugging` |
| Lua + Entity + UI + Component | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-lua-scripting` → `zammy-ui-authoring` → `zammy-component-authoring` → `zammy-playtest-debugging` |
| UI + Component | `zammy-entity-inspection` → `zammy-ui-authoring` → `zammy-component-authoring` → `zammy-playtest-debugging` |
| Scene changes | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-component-authoring` → `zammy-playtest-debugging` |
| Prefab placement/removal with runtime verification | `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-playtest-debugging` |
| AssetBox import followed by Scene placement | `zammy-asset-management` → `zammy-entity-inspection` → `zammy-entity-authoring` |
| Asset import, Scene placement, and runtime verification | `zammy-asset-management` → `zammy-entity-inspection` → `zammy-entity-authoring` → `zammy-playtest-debugging` |
| Settings/Input changes | `zammy-settings-authoring` → `zammy-playtest-debugging` |

## Optional research and confirmation

- If an API, event, service, error cause, or workflow prerequisite is unclear, invoke `zammy-docs-research` before the relevant domain Skill.
- Skip research when the handoff already contains the required documentary evidence.
- For Lua routes, confirm the asset origin and whether a Custom copy is required before mutation. Official/Package assets remain read-only until a supported Custom target is confirmed.
- For existing ScriptObjects, preserve the relative order of exposed members. Stop when the order or its preservation cannot be confirmed from authoritative evidence.
- For UI routes, confirm that the target is an active-scene instance. Prefab asset, Prefab instance, and Prefab apply/override requests are outside the current route contract and must stop before mutation.
- For generic Editor menu operations, delegate the exact requested menu path to `zammy-editor-operations`; do not substitute a guessed domain tool or call the menu tool from the Router.
- For prefab placement/removal, use the Entity authoring route. Add Playtest only when runtime verification is requested or required by the handoff.
- Do not begin inspection or mutation until every required target value is confirmed, including the instance, parent, script instance when applicable, asset path, content hash, component instance, property path, scene path, hierarchy path, and target scope.
- If the save scope or dirty state is unclear, stop the domain Skill's changes and ask the user for confirmation.
- If a child Skill is unavailable or the request combination does not match the table, do not invent an MCP call order.

## Handoff ordering

Each child Skill carries the previous step's results into the next handoff.

1. The Router confirms the request and domains.
2. Record Docs evidence when needed.
3. The inspection Skill confirms the target identifiers.
4. The authoring Skill makes changes within the handoff's allowed scope.
5. The authoring Skill records the read-back and validation results.
6. Finally, the playtest/debugging Skill verifies the runtime state.
