---
name: zammy-gameframework-router
description: "Route multi-domain ZammySmith GameFramework work to the smallest ordered set of domain Skills."
---

# ZammySmith GameFramework router

## Domain classification

- AssetBox is the catalog for searching and importing provider content into the Project.
- Palette is the window for searching and organizing Project assets.

## Use this skill

1. Load this router only when the request spans two or more GameFramework domains.
2. Read `references/routing-matrix.md` and select the smallest matching ordered workflow.
3. Confirm the target description, requested scope, and required domain handoffs. A child inspection Skill may begin read-only discovery before session-scoped IDs are known; confirm the IDs needed by each operation before mutation.

## Routing boundaries

- This Skill classifies intent and orders child Skills. It does not call MCP or builtin tools.
- Child Skills own MCP aliases, schemas, input validation, mutation procedures, error handling, read-back, and validation.
- For AssetBox or Palette work, classify the target as a catalog item, Project asset, or Scene instance before selecting a child route.
- Use the routing matrix for route-specific preconditions such as Lua asset origin, exposed-member order, UI target scope, and AssetBox-to-Scene handoffs.
- Request Docs research only when an API, event, service, error cause, or workflow prerequisite is unknown or requires documentary evidence.
- Allow a child inspection Skill to discover a target read-only when the request provides a clear target description or search scope. Stop before mutation when candidate identity remains ambiguous or the required domain is unavailable.

## Routing workflow

1. Confirm the user's intent and identify every domain involved.
2. Select and order the child Skills from the routing matrix.
3. Produce the Markdown handoff below before delegating work. Mark unresolved identifiers with the discovery step that can establish them instead of treating all IDs as preconditions for inspection.
4. Let each child Skill perform its own `inspect → mutate → read back → validate` workflow within the approved scope.
5. Add the playtest/debugging Skill for runtime verification only when the user explicitly requests runtime evidence. A request to author or change behavior alone does not authorize starting Test Play. Read-only state inspection may be routed separately and does not authorize a Play Mode mutation.

## Handoff format

Return this checklist to each child Skill. Keep unknown values unchecked and stop when a required value cannot be confirmed.

```markdown
## ZammySmith routing handoff

- [ ] Request summary: <short summary>
- [ ] Identified domains: <domain list>
- [ ] Selected Skills and order: <ordered Skill list>
- [ ] Required MCP aliases: Docs `zammy_docs`; Editor `zammy_editor`
- [ ] Execution evidence: `toolCallId`, execution state, `outcomeKnown`, Recovery, remaining-artifact verification, and unresolved stop reason
- [ ] Target description and discovery scope: <user-provided identity or bounded search scope>
- [ ] Discovery status: <not started | candidates found | target confirmed | ambiguous; evidence>
- [ ] Confirmed identifiers needed by the next operation: <only applicable IDs and paths>
- [ ] Unresolved identifiers and discovery owner: <value, responsible Skill/step, or not applicable>
- [ ] Lua asset origin and Custom-copy decision: <custom | official/package | unknown; required result or stop reason>
- [ ] Existing exposed member order: <preserve | not applicable | unknown; evidence or stop reason>
- [ ] UI target scope: <active-scene instance | Prefab target | unknown; current route accepts only active-scene instance>
- [ ] Docs research decision: <required | not required; reason and evidence>
- [ ] Allowed mutation scope: <explicit scope>
- [ ] Runtime verification: <requested | not requested; user request or acceptance criterion>
- [ ] Test Play start authorized: <yes | no; basis>
- [ ] Runtime verification targets (only when requested):
  - Behavior: <observable behavior to check>
  - Expected result: <request or acceptance criterion>
  - Check method: <requested or evidence-supported method | unresolved>
  - Preconditions: <required Scene/runtime state | none | unresolved>
- [ ] Required read-back and validation: <child Skill checks>
- [ ] Stop conditions or user confirmations: <conditions>
```

The router writes the handoff only. Child Skills perform MCP calls, file changes, and Unity state changes.

## Reference map

- Read `references/routing-matrix.md` for the supported composite workflows.
- Read the selected child Skill's `SKILL.md` and declared references before performing its workflow.
