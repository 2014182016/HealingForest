---
name: zammy-playtest-debugging
description: "Verify Unity Editor play state, runtime behavior, Console diagnostics, Lua syntax, and scene persistence through Editor MCP."
---

# ZammySmith Playtest and debugging

## Use this skill

1. Use this Skill for read-only Play Mode state checks, explicitly requested Test Play verification, Unity Console diagnostics, scene dirty/save checks, or shared Lua syntax validation.
2. Read `references/playtest-debugging-workflow.md` before a Play Mode state, Test Play, Console, or scene-persistence workflow.
3. Use the fixed Editor MCP alias `zammy_editor` and preserve authoritative play-state evidence around every Test Play mutation. Before `editor.play_test` or `editor.stop`, wait for compilation, import, and confirmed Play Mode transitions to finish by polling `editor.get_play_state`; interpret `isPlayingOrWillChangePlaymode` together with `isPlaying`, `isPaused`, and request history because it can remain true during normal play and can be false during exit. Treat a timeout or connection loss from `editor.get_play_state`, `editor.play_test`, or `editor.stop` as an unknown outcome; re-query the actual state within the bounded recovery policy before repeating a mutation so a completed request is not duplicated.
4. A read-only state check or an authoring change does not authorize Test Play. Start Test Play only when the user explicitly requests runtime verification, including an acceptance criterion that explicitly requires runtime evidence. Preserve an existing paused session instead of resetting it.
5. For Play Test diagnostics, call `console.get_logs` after the requested runtime action with `minLevel: "Error"` and `includeStackTrace: true`. Treat the result as the current Unity Console snapshot; it may include entries from before the action. Do not clear Console logs automatically.
6. Keep Lua lifecycle operations in the `zammy-lua-scripting` Skill; reuse only `lua.check_syntax` when syntax validation is part of the debugging request.
7. Report each requested outcome using its relevant evidence. Claim runtime verification only after runtime evidence; do not require unrelated diagnostics, syntax checks, or scene saves.

## Ownership boundaries

- This Skill owns runtime and diagnostic verification, not Lua asset lifecycle or authoring mutations.
- Read-only Editor state inspection does not authorize a Play Mode mutation. Test Play start requires an explicit runtime verification request.
- A Console Error, failed Lua syntax result, or required save failure blocks the corresponding completion claim.
- `console.get_logs` does not prove that an Error was caused by the current Play Test because the result is a current snapshot rather than a baseline-relative stream.

## Reference map

- Read `references/playtest-debugging-workflow.md` for read-only state checks, Test Play authorization and preconditions, Console diagnostics, Lua syntax handoff, scene save scope, completion evidence, and stop conditions.
