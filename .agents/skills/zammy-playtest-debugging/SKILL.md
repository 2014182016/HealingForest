---
name: zammy-playtest-debugging
description: "Verify Unity Editor play state, runtime behavior, Console diagnostics, Lua syntax, and scene persistence through Editor MCP."
---

# ZammySmith Playtest and debugging

## Use this skill

1. Use this Skill for Test Play verification, Unity Console diagnostics, scene dirty/save checks, or shared Lua syntax validation.
2. Read `references/playtest-debugging-workflow.md` before invoking a Test Play, Console, or scene-persistence workflow.
3. Use the fixed Editor MCP alias `zammy_editor` and preserve authoritative play-state evidence around every Test Play mutation. Before `editor.play_test` or `editor.stop`, wait for compilation, import, and Play Mode transitions to finish by polling `editor.get_play_state`. Treat a timeout or connection loss from `editor.get_play_state`, `editor.play_test`, or `editor.stop` as an unknown outcome; re-query the actual state within the bounded recovery policy before repeating a mutation so a completed request is not duplicated.
4. Start Test Play only when the user explicitly requests runtime verification. Preserve an existing paused session instead of resetting it.
5. For Play Test diagnostics, call `console.get_logs` after the requested runtime action with `minLevel: "Error"` and `includeStackTrace: true`. Treat the result as the current Unity Console snapshot; it may include entries from before the action. Do not clear Console logs automatically.
6. Keep Lua lifecycle operations in the `zammy-lua-scripting` Skill; reuse only `lua.check_syntax` when syntax validation is part of the debugging request.
7. Report final success only with the relevant runtime, diagnostic, syntax, and active-scene persistence evidence.

## Ownership boundaries

- This Skill owns runtime and diagnostic verification, not Lua asset lifecycle or authoring mutations.
- A Console Error, failed Lua syntax result, or required save failure blocks the corresponding completion claim.
- `console.get_logs` does not prove that an Error was caused by the current Play Test because the result is a current snapshot rather than a baseline-relative stream.

## Reference map

- Read `references/playtest-debugging-workflow.md` for state preconditions, Test Play ownership, Console diagnostics, Lua syntax handoff, scene save scope, completion evidence, and stop conditions.
