# Playtest and debugging workflow

This reference defines the verification workflow for `zammy-playtest-debugging`. The fixed Editor MCP server alias is `zammy_editor`.

## Interpreting play-state flags

`isPlaying` reports whether the Editor is currently in Play mode; it remains true while paused, so inspect `isPaused` separately. `isPlayingOrWillChangePlaymode` is true while playing or when entering Play mode, and may be false while exiting. It does not identify every transition by itself.

| `isPlaying` | `isPlayingOrWillChangePlaymode` | Interpretation and action |
| --- | --- | --- |
| `false` | `false` | Edit-mode or stopped-state candidate. Also check `isPaused`, compilation/import flags, recent requests, and any matching active execution. |
| `false` | `true` | Play-entry candidate. Do not start again; poll `editor.get_play_state` under the bounded policy. |
| `true` | `true` | The Editor may be in normal Play mode. Check `isPaused`, compilation/import flags, and request history. This pair alone does not block a requested stop. |
| `true` | `false` | If a stop was requested, this may be an exit in progress; otherwise the state is ambiguous. Re-query and do not declare stopped or retry from this pair alone. |

These pairs are state snapshots, not unique transition identifiers. Treat compilation or asset updating as busy. A transition is confirmed from the requested operation and subsequent state reads, not from `isPlayingOrWillChangePlaymode` alone. If bounded reads remain inconsistent or ambiguous, report `unverified`.

## Read-only state checks and Test Play authorization

Call `editor.get_play_state` to answer a requested read-only state question or to establish a precondition. This read does not authorize a Play Mode mutation. A preceding authoring change, serialized state change, or the possibility of runtime impact does not by itself authorize starting Test Play.

Start Test Play only when the user explicitly requests runtime verification or the requested acceptance criterion explicitly requires runtime evidence. A request to create, edit, save, or inspect an asset or Scene does not by itself request Test Play. If runtime intent is ambiguous, complete the requested editor-state work and report runtime behavior as unverified; do not start a session by inference. Read-only state or Console requests may be completed without entering Play Mode. Preserve pre-existing sessions, and apply the separate explicit-request rules in `Pause and stop` before any pause or stop mutation.

## Verification preflight

Before any Test Play mutation or final diagnostic report:

1. Confirm the requested runtime behavior, diagnostic scope, and whether Test Play may be started or stopped.
2. Call `editor.get_play_state` with `{}` and preserve all returned flags: `isPlaying`, `isPaused`, `isCompiling`, `isUpdating`, and `isPlayingOrWillChangePlaymode`.
3. Do not call `editor.play`, `editor.pause`, or `editor.stop` while the editor is compiling, updating/importing assets, or a transition confirmed by the request history and state reads is still underway. Do not treat `isPlayingOrWillChangePlaymode: true` alone as a transition while `isPlaying: true`.
4. If the editor is already paused, preserve that session and stop the requested Playtest. There is no resume Tool, and this Skill does not call `editor.stop` merely to reset an existing paused session.
5. If the editor is already playing, do not call `editor.play` again. Inspect or verify only the requested runtime scope and do not stop a pre-existing session without an explicit request.

If the required state cannot be confirmed, stop before a Test Play mutation and report the current flags. A read-only state report may still describe the observed flags with their uncertainty; it does not imply that a mutation is authorized.

## Timeout and connection-loss recovery

Use this recovery procedure when `editor.get_play_state`, `editor.play_test`, or `editor.stop` times out or the Editor MCP connection is interrupted:

1. Treat the missing response as an unknown outcome. Do not infer that the requested state change failed or succeeded, and do not immediately repeat `editor.play_test` or `editor.stop`.
2. Re-query `editor.get_play_state` at bounded intervals under the current recovery policy. Preserve every returned flag. Interpret `isPlayingOrWillChangePlaymode` with `isPlaying` and the outstanding request: `true/true` can be normal play, and `true/false` after a stop request can be exit in progress. Continue polling while compiling, updating/importing, or when the expected postcondition has not been observed.
3. Do not issue another mutation until a successful state read confirms that the Editor is stable. If the bounded recovery window ends without confirmed state, stop and report the operation as unverified.
4. For a timed-out `editor.play_test`, an active stable Play Test means the request must not be sent again. Report the stable play state, and mark the requested network mode or options as unconfirmed when the original response was unavailable.
5. For a timed-out `editor.stop`, a stopped stable state means the stop request must not be sent again. If a stable state read proves that the requested transition did not take effect and the original user request is still authorized, allow at most one retry; verify its resulting state with `editor.get_play_state`.

The bounded polling interval and recovery window are governed by the current runtime policy; do not invent an unbounded wait or a fixed retry loop. A second timeout or connection loss remains unverified and blocks a final success claim.

## Execution evidence for unknown Play Test transitions

When `editor.play`, `editor.play_test`, or `editor.stop` has an unknown outcome, query `editor.get_tool_execution` by `toolCallId`; if the ID is unavailable, use `editor.list_tool_executions` with the exact tool name and request start time. Keep the execution query separate from the authoritative `editor.get_play_state` read-back.

Do not repeat `editor.play` or `editor.play_test` when a stable read shows that the Editor is already playing. Do not repeat `editor.stop` when a stable read shows that the Editor is already stopped. If a stable state proves that the requested transition did not occur, the original request is still authorized, and no matching execution is active, allow at most one retry and verify the resulting state again. If the execution remains `Running`, `CancelRequested`, or `Interrupted`, or the state cannot be made stable within the bounded window, stop and report the transition as unverified.

## Start and verify Test Play

Start Test Play only when the user explicitly requests runtime verification and only from an edit-mode candidate where `isPlaying: false`, `isPaused: false`, `isCompiling: false`, `isUpdating: false`, and `isPlayingOrWillChangePlaymode: false`, with no matching active start execution.

1. Call `editor.play` with its empty input object and record its response as the request result and a state snapshot.
2. Do not declare Play mode active from the response alone. Call `editor.get_play_state` and poll under the bounded recovery policy until `isPlaying: true`, the requested pause state, and no compilation or asset update are confirmed. `isPlayingOrWillChangePlaymode: true` is valid while Play mode is active; do not require it to become false.
3. If the request response is missing or contradicts the read-back, follow `Execution evidence for unknown Play Test transitions`. An execution record describes the operation lifecycle but does not replace the state read-back.
4. If this Skill started the session, it owns cleanup after the requested evidence is collected. Read the current state, then call `editor.stop` only when compilation/import is not active and no other start/stop execution or confirmed transition is pending. Verify the stopped state with a subsequent `editor.get_play_state`.
5. If the session was already playing before this workflow, preserve it unless the user explicitly requests stop.

Do not report runtime verification as complete from the `editor.play` result alone. Read back the Editor state and collect the requested runtime evidence separately.

## Start and verify local multiplay Play Test

Use `editor.play_test` only when the user explicitly requests the local server-with-client Play Test or a confirmed request/handoff requires local server/client verification. If the user says only “Play Test” and the mode is unclear, use project evidence that explicitly defines the requested default; if none does and both tools are plausible, ask which mode is intended before starting. A project's mere support for networking is not enough to select `editor.play_test`. Before the call, require an edit-mode candidate from `editor.get_play_state` with no compilation, asset update, or matching active transition.

Send only requested options. `luaDebugTarget` accepts `none`, `server`, `client`, or `both`; `useLastUgc` controls reuse of the last built UGC bundle; and `launcherCount` is an integer from `0..8`. Record `requestedNetworkMode: "server_with_client"`, the selected debugger target, UGC and launcher values, and all returned play-state flags as the tool response. This confirms requested configuration, not server/client readiness. Independently call `editor.get_play_state` and confirm `isPlaying: true`, the expected pause state, and no compilation or asset update. Collect separate runtime evidence when server/client readiness or networking is part of the requested verification. Use the same cleanup ownership rule as `editor.play`: stop only a session this Skill started, and only when no compilation/import or conflicting transition is pending.

## Pause and stop

Call `editor.pause` only when the user explicitly requests pausing, the current read state confirms Play mode, compilation/import is not active, and no conflicting operation is pending. `isPlayingOrWillChangePlaymode: true` is expected during ordinary Play mode and does not alone block pause. Verify the resulting `isPlaying` and `isPaused` with `editor.get_play_state`.

Call `editor.stop` only when stopping is explicitly requested or this Skill is cleaning up a session it started. Confirm that compilation/import is not active and there is no other matching start/stop execution. An active `isPlaying: true`/`isPlayingOrWillChangePlaymode: true` pair is not by itself a transition and does not block an authorized stop. Treat the flags returned by `editor.stop` as the state reported with that response, not proof that the final state has been reached; it may still report `isPlaying: true`. Call `editor.get_play_state` afterward and confirm `isPlaying: false`, `isPaused: false`, and no compilation or asset update before reporting stopped. If the state remains `isPlaying: true` with `isPlayingOrWillChangePlaymode: false`, treat it as a possible exit in progress and continue bounded read-back without repeating `editor.stop`.

If a state precondition fails, do not retry with a guessed delay or a different Test Play Tool. Re-read the state and stop with `unverified` when bounded verification cannot establish the requested state.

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

1. Ensure the editor is in edit mode by calling `editor.get_play_state` and confirming `isPlaying: false`, `isPaused: false`, `isCompiling: false`, `isUpdating: false`, and `isPlayingOrWillChangePlaymode: false`, with no matching active execution.
2. Call `scene.get_dirty_state` and inspect `activeScene` plus `loadedScenes`. Use only the active scene for saving.
3. Call `scene.save` with its empty input object only when the active scene is loaded, has a non-empty project-relative path, and saving is required.
4. Require `saved: true` and, when returned, `scene.isDirty: false`.
5. Call `scene.get_dirty_state` again and report the final active scene path and dirty state.

Do not save a clean scene, an unsaved scene, or another loaded scene as a substitute. If save fails or the active scene remains dirty, report the failure and do not claim persistence.

## Completion evidence and handoff

Report the evidence relevant to each requested outcome:

- initial and final play-state flags;
- play, pause, or stop results, including whether this Skill started the session;
- Console query parameters and returned logs, including stack traces;
- Lua syntax result when requested or handed off;
- active scene dirty state and save result when persistence was required;
- any skipped runtime criterion or pre-existing state that prevented verification.

### Runtime verification summary

When runtime verification was requested, record each requested behavior separately. Copy its expected result and preconditions from the Router handoff or the user's acceptance criterion. Record the check method actually used, the observed result, evidence, and remaining checks. Do not fill a missing observation method with a guessed procedure.

| Behavior | Expected result | Check method and preconditions | Observed result and evidence | Status | Remaining checks |
| --- | --- | --- | --- | --- | --- |
| <requested behavior> | <observable postcondition> | <actual method; prerequisites> | <runtime observation and source> | <verified success / verified failure / partially verified / unverified> | <gap or none> |

Use these statuses per behavior:

- `verified success`: the expected behavior was directly observed at runtime.
- `verified failure`: the required preconditions were met and the behavior was attempted, but the expected result did not occur.
- `partially verified`: some runtime conditions were directly observed while other conditions for the behavior remain unchecked. Editor configuration evidence alone is not partial runtime verification.
- `unverified`: a prerequisite was missing, the behavior could not be reproduced, or direct runtime evidence was unavailable. If a Character is missing and Character creation was not itself the requested behavior, dependent collection or collision checks are unverified. If Character creation was the requested behavior and it did not occur, that behavior failed.

Summarize the overall runtime result as `verified` only when every requested runtime behavior succeeded. Use `partially verified` when some behaviors succeeded and others remain unverified, `failed` when an attempted behavior failed, and `unverified` when none of the requested behaviors received a direct runtime verdict. Keep Editor configuration, runtime behavior, Console diagnostics, Lua syntax, and required Scene persistence as separate report outcomes.

Evidence boundaries:

| Observation | Supports | Does not establish |
| --- | --- | --- |
| `console.get_logs` returns zero `Error` entries | No Error appears in the returned current snapshot; include query parameters, `count`, and `truncated` | That the whole Play Test interval had no errors, that a particular behavior succeeded, or that a returned Error originated in this run |
| Lua syntax validation succeeds | The checked Lua source passed syntax validation | ScriptObject binding, runtime execution, or behavior success |
| ScriptObject/HUD reference is connected in Editor state | The inspected Editor binding/reference state | HUD visibility during Play or any gameplay result |
| A collection action causes the expected runtime state change | The observed collection behavior under the tested conditions | Damage collision behavior or untested conditions |

Example: the Editor confirms that the HUD reference is connected, but no controllable Character is available to attempt collection or damage collision. Record `Editor configuration: complete`; record HUD visibility as `unverified` unless it was seen during Play; record collection and damage collision as `unverified` because their prerequisite was absent. A Console snapshot with zero returned Errors remains a separate diagnostic result and does not change those behavior statuses. Report the overall result as `Editor configuration complete; runtime verification unverified`. If the HUD was directly observed during Play, mark that behavior successful and summarize the requested runtime checks as partially verified. If collection was attempted with its prerequisites met but the expected state change did not occur, mark collection as a verified failure.

Editor authoring completion may be reported from the owning Skill's read-back and required save evidence when runtime verification was not requested. Do not claim that runtime behavior was verified without runtime evidence. If runtime verification was requested but could not be completed, report the authoring result separately and mark the runtime criterion `unverified`.

An authoring Skill may hand off to this Skill with the mutation target, expected runtime behavior, asset/Entity identifiers, and save requirement. Return the final verification evidence to that Skill. Do not mutate the authoring target from this Skill.

## Stop conditions

Stop before mutation or final success when any of the following occurs:

- Test Play state is missing, inconsistent, or remains in compilation, update, or a transition confirmed by request history and state reads;
- an existing paused session would need to be reset to continue;
- `editor.play`, `editor.pause`, or `editor.stop` fails or returns an unexpected state;
- Console diagnostics contain an `Error`, or a stack trace explicitly required by the request is unavailable;
- `console.clear_logs` was not explicitly requested;
- Lua syntax returns `failure` or an error diagnostic;
- the active scene is not saveable, `scene.save` returns `saved: false`, or the scene remains dirty;
- runtime, Console, syntax, or save evidence explicitly required by the request was not collected.
