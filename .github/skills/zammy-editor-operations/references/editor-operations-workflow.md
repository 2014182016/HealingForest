# Editor operations workflow

This reference defines the workflow for `zammy-editor-operations`. The fixed Editor MCP server alias is `zammy_editor`.

## Safety preflight

Before calling the menu operation:

1. Confirm that the user explicitly requested the menu action and identify the expected effect.
2. Confirm the exact visible ZammySmith Editor menu item `menuPath`. Do not construct it from a guessed component, asset, or command name.
3. Use the Playtest Skill's `editor.get_play_state` when Editor state must be inspected. Require edit mode, no compilation or asset update, and no active Test Play transition.
4. Do not substitute this generic operation for a dedicated typed tool such as Entity, Component, Settings, or Playtest authoring.
5. Stop if the menu path is missing, ambiguous, disabled, or its expected effect is not known.

## Execute and verify

Call `editor.execute_menu_item` with exactly:

```json
{
  "menuPath": "<exact visible ZammySmith Editor menu item path>"
}
```

The input is strict and does not allow additional properties. Require the successful result to contain the same `menuPath` and `executed: true`. A successful response confirms that the menu action was invoked, not that an asynchronous action started by the menu has completed.

If the menu starts a domain-specific or asynchronous operation, hand off its expected result and any returned identifiers to the owning domain Skill or the `zammy-playtest-debugging` Skill. Do not report the downstream operation as complete from `executed: true` alone.

## Unknown menu execution outcome

If `editor.execute_menu_item` times out, is cancelled, or loses its connection, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` for exact-name candidates with the tool name and call start time when the ID is unavailable. Do not invoke the same menu item again while the execution is `Running` or `CancelRequested`, and do not treat an execution record showing that the invocation has ended as proof that its asynchronous domain effect completed.

After the execution has ended, hand off to the Skill that owns the expected effect and require that Skill's authoritative read-back. A generic menu operation allows at most one retry only when the downstream read-back proves that no effect occurred, the exact menu path remains confirmed, no matching execution is active, and the original authorization still applies. Otherwise stop and report the menu invocation as unverified.

## Handoff evidence

Report the exact menu path, invocation result, Editor state used for the preflight, expected effect, downstream Skill, and any unresolved asynchronous verification. Do not include secrets or unconfirmed project state.

## Stop conditions

Stop without calling the tool when:

- the user did not explicitly request the menu action;
- the exact visible `menuPath` cannot be confirmed;
- the Editor is compiling, importing/updating assets, playing, or transitioning Test Play;
- a dedicated typed MCP tool owns the requested operation;
- the result is unsuccessful, changes the requested path, or returns `executed: false`;
- a downstream asynchronous effect was required but cannot be verified.
