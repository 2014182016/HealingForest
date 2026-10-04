# Playtest and debugging workflow

This reference defines the verification workflow for `zammy-playtest-debugging`. The fixed Editor MCP server alias is `zammy_editor`.

## Verification preflight

Before any Test Play mutation or final diagnostic report:

1. Confirm the requested runtime behavior, diagnostic scope, and whether Test Play may be started or stopped.
2. Call `editor.get_play_state` with `{}` and preserve all returned flags: `isPlaying`, `isPaused`, `isCompiling`, `isUpdating`, and `isPlayingOrWillChangePlaymode`.
3. Do not call `editor.play`, `editor.pause`, or `editor.stop` while the editor is compiling, updating/importing assets, or transitioning Test Play.
4. If the editor is already paused, preserve that session and stop the requested Playtest. There is no resume Tool, and this Skill does not call `editor.stop` merely to reset an existing paused session.
5. If the editor is already playing, do not call `editor.play` again. Inspect or verify only the requested runtime scope and do not stop a pre-existing session without an explicit request.

If the required state cannot be confirmed, stop before a Test Play mutation and report the current flags.

## Timeout and connection-loss recovery

Use this recovery procedure when `editor.get_play_state`, `editor.play_test`, or `editor.stop` times out or the Editor MCP connection is interrupted:

1. Treat the missing response as an unknown outcome. Do not infer that the requested state change failed or succeeded, and do not immediately repeat `editor.play_test` or `editor.stop`.
2. Re-query `editor.get_play_state` at bounded intervals under the current recovery policy. Preserve every returned flag and continue polling while `isCompiling`, `isUpdating`, or `isPlayingOrWillChangePlaymode` is true.
3. Do not issue another mutation until a successful state read confirms that the Editor is stable. If the bounded recovery window ends without confirmed state, stop and report the operation as unverified.
4. For a timed-out `editor.play_test`, an active stable Play Test means the request must not be sent again. Report the stable play state, and mark the requested network mode or options as unconfirmed when the original response was unavailable.
5. For a timed-out `editor.stop`, a stopped stable state means the stop request must not be sent again. If a stable state read proves that the requested transition did not take effect and the original user request is still authorized, allow at most one retry; verify its resulting state with `editor.get_play_state`.

The bounded polling interval and recovery window are governed by the current runtime policy; do not invent an unbounded wait or a fixed retry loop. A second timeout or connection loss remains unverified and blocks a final success claim.

## Execution evidence for unknown Play Test transitions

When `editor.play`, `editor.play_test`, or `editor.stop` has an unknown outcome, query `editor.get_tool_execution` by `toolCallId`; if the ID is unavailable, use `editor.list_tool_executions` with the exact tool name and request start time. Keep the execution query separate from the authoritative `editor.get_play_state` read-back.

Do not repeat `editor.play` or `editor.play_test` when a stable read shows that the Editor is already playing. Do not repeat `editor.stop` when a stable read shows that the Editor is already stopped. If a stable state proves that the requested transition did not occur, the original request is still authorized, and no matching execution is active, allow at most one retry and verify the resulting state again. If the execution remains `Running`, `CancelRequested`, or `Interrupted`, or the state cannot be made stable within the bounded window, stop and report the transition as unverified.

## Start and verify Test Play

Start Test Play only for an explicit runtime verification request and only from a stable edit-mode state where `isPlaying`, `isPaused`, `isCompiling`, `isUpdating`, and `isPlayingOrWillChangePlaymode` are all false.

1. Call `editor.play` with its empty input object.
2. Require the returned flags to show a successful transition request.
3. Call `editor.get_play_state` again and wait for a bounded number of stable reads until `isPlaying: true` and `isPlayingOrWillChangePlaymode: false`.
4. If this Skill started the session, it owns cleanup after the requested evidence is collected. Call `editor.get_play_state`, then `editor.stop` only when the editor is not compiling, updating, or transitioning, and verify the final stopped state with another `editor.get_play_state`.
5. If the session was already playing before this workflow, preserve it unless the user explicitly requests stop.

Do not report runtime verification as complete from the `editor.play` result alone. The final state and requested runtime evidence must be read back.

## Start and verify local multiplay Play Test

Use `editor.play_test` only when the user explicitly requests the local server-with-client Play Test. Before the call, require a stable edit-mode state from `editor.get_play_state` with no compilation, asset update, or Test Play transition.

Send only requested options. `luaDebugTarget` accepts `none`, `server`, `client`, or `both`; `useLastUgc` controls reuse of the last built UGC bundle; and `launcherCount` is an integer from `0..8`. Require the result to report `requestedNetworkMode: "server_with_client"`, the selected debugger target, UGC and launcher values, and all returned play-state flags. Call `editor.get_play_state` after the request and wait for a bounded number of stable reads before reporting the Play Test as active. Use the same cleanup ownership rule as `editor.play`: stop only a session this Skill started, and only from a stable state.

## Pause and stop

Call `editor.pause` only when the current read state confirms a playing, non-compiling, non-updating, non-transitioning editor. Verify the returned `isPlaying` and `isPaused` flags with `editor.get_play_state`.

Call `editor.stop` only when stopping is explicitly requested or this Skill is cleaning up a session it started. Confirm that the editor is not compiling, updating, or transitioning before the call. Verify `isPlaying: false`, `isPaused: false`, and `isPlayingOrWillChangePlaymode: false` after the stop.

If a state precondition fails, do not retry with a guessed delay or a different Test Play Tool. Re-read the state and stop when the bounded verification cannot reach a safe state.

## Console diagnostics

After the requested Test Play or diagnostic action, call `console.get_logs` with `minLevel: "Error"`, `includeStackTrace: true`, and a bounded `limit` no greater than `200`. Use `contains` only when the user supplied a target message or subsystem filter.

`console.get_logs` reads the current Unity Console snapshot on every call and returns entries newest-first. Its result does not contain a baseline, sequence, callback timestamp, or Play Test provenance. The snapshot can include entries that existed before the requested action, so an Error blocks a clean completion claim but must not automatically be described as caused by the current Play Test.

Preserve the returned `source`, `count`, `truncated`, and each returned log's `level` and `message`. Preserve `stackTrace` when it is present. `stackTrace` is optional even when `includeStackTrace` is true because Unity may not provide one; its absence alone is not a failure. A direct snapshot source is expected to identify itself as `unity_console_snapshot`. Warnings and ordinary logs remain visible diagnostic evidence but do not replace Error handling.

Call `console.clear_logs` only for an explicit clear request. Its input is empty; require `cleared: true` and report `clearedCount` and `remainingCount`. Never clear logs merely to make a Playtest pass or before collecting baseline evidence.

## Lua syntax validation

When the debugging request includes Lua syntax validation, reuse `lua.check_syntax` with a confirmed project-relative `.lua` `path`, raw `content`, or both. Preserve `status`, `path`, `isValid`, `diagnostics`, `encoding`, `lineEnding`, and `truncated` when returned.

The `zammy-lua-scripting` Skill owns Lua source creation, reading, patching, writing, assignment, and deletion. Do not use this Skill to perform those lifecycle operations. A syntax `failure` or any error diagnostic blocks completion.

## Scene dirty state and save

When the workflow includes scene persistence or a preceding authoring Skill hands off a save requirement:

1. Ensure the editor is in edit mode by calling `editor.get_play_state` and confirming `isPlaying: false`, `isPaused: false`, and no compilation, update, or transition.
2. Call `scene.get_dirty_state` and inspect `activeScene` plus `loadedScenes`. Use only the active scene for saving.
3. Call `scene.save` with its empty input object only when the active scene is loaded, has a non-empty project-relative path, and saving is required.
4. Require `saved: true` and, when returned, `scene.isDirty: false`.
5. Call `scene.get_dirty_state` again and report the final active scene path and dirty state.

Do not save a clean scene, an unsaved scene, or another loaded scene as a substitute. If save fails or the active scene remains dirty, report the failure and do not claim persistence.

## Completion evidence and handoff

Before final success, report the evidence relevant to the request:

- initial and final play-state flags;
- play, pause, or stop results, including whether this Skill started the session;
- Console query parameters and returned logs, including stack traces;
- Lua syntax result when requested or handed off;
- active scene dirty state and save result when persistence was required;
- any skipped runtime criterion or pre-existing state that prevented verification.

An authoring Skill may hand off to this Skill with the mutation target, expected runtime behavior, asset/Entity identifiers, and save requirement. Return the final verification evidence to that Skill. Do not mutate the authoring target from this Skill.

## Stop conditions

Stop before mutation or final success when any of the following occurs:

- Test Play state is missing, inconsistent, or remains in compilation, update, or transition;
- an existing paused session would need to be reset to continue;
- `editor.play`, `editor.pause`, or `editor.stop` fails or returns an unexpected state;
- Console diagnostics contain an `Error`, or a stack trace explicitly required by the request is unavailable;
- `console.clear_logs` was not explicitly requested;
- Lua syntax returns `failure` or an error diagnostic;
- the active scene is not saveable, `scene.save` returns `saved: false`, or the scene remains dirty;
- required runtime, Console, syntax, or save evidence was not collected.
