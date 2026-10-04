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
3. Confirm the target, requested scope, and required domain handoffs before any child Skill starts.

## Routing boundaries

- This Skill classifies intent and orders child Skills. It does not call MCP or builtin tools.
- Child Skills own MCP aliases, schemas, input validation, mutation procedures, error handling, read-back, and validation.
- For AssetBox or Palette work, classify the target as a catalog item, Project asset, or Scene instance before selecting a child route.
- Use the routing matrix for route-specific preconditions such as Lua asset origin, exposed-member order, UI target scope, and AssetBox-to-Scene handoffs.
- Request Docs research only when an API, event, service, error cause, or workflow prerequisite is unknown or requires documentary evidence.
- Stop and ask the user to clarify when the target, domain, scope, or required child Skill is ambiguous or unavailable. Do not inspect or mutate an ambiguous target.

## Routing workflow

1. Confirm the user's intent and identify every domain involved.
2. Select and order the child Skills from the routing matrix.
3. Produce the Markdown handoff below before delegating work.
4. Let each child Skill perform its own `inspect → mutate → read back → validate` workflow within the approved scope.
5. Add the playtest/debugging Skill after a workflow changes runtime or serialized project state.

## Handoff format

Return this checklist to each child Skill. Keep unknown values unchecked and stop when a required value cannot be confirmed.

```markdown
## ZammySmith routing handoff

- [ ] Request summary: <short summary>
- [ ] Identified domains: <domain list>
- [ ] Selected Skills and order: <ordered Skill list>
- [ ] Required MCP aliases: Docs `zammy_docs`; Editor `zammy_editor`
- [ ] Execution evidence: `toolCallId`, execution state, `outcomeKnown`, Recovery, remaining-artifact verification, and unresolved stop reason
- [ ] Confirmed target identifiers: `instanceId`, `parentInstanceId`, `scriptInstanceId`, `assetPath`, `contentHash`, `componentInstanceId`, `propertyPath`, `scenePath`, `hierarchyPath`
- [ ] Lua asset origin and Custom-copy decision: <custom | official/package | unknown; required result or stop reason>
- [ ] Existing exposed member order: <preserve | not applicable | unknown; evidence or stop reason>
- [ ] UI target scope: <active-scene instance | Prefab target | unknown; current route accepts only active-scene instance>
- [ ] Docs research decision: <required | not required; reason and evidence>
- [ ] Allowed mutation scope: <explicit scope>
- [ ] Required read-back and validation: <child Skill checks>
- [ ] Stop conditions or user confirmations: <conditions>
```

The router writes the handoff only. Child Skills perform MCP calls, file changes, and Unity state changes.

## Reference map

- Read `references/routing-matrix.md` for the supported composite workflows.
- Read the selected child Skill's `SKILL.md` and declared references before performing its workflow.
