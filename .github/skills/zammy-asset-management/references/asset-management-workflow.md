# AssetBox and Palette workflow

## Target classification

Classify the requested target before calling a tool.

| Target | Meaning | Owner |
| --- | --- | --- |
| AssetBox catalog item | Provider content candidate identified by AssetBox GUID | `zammy-asset-management` |
| Palette project asset | Asset original already available under a configured Palette root | `zammy-asset-management` |
| Hierarchy item | Scene instance backed by a Unity GameObject | `zammy-entity-inspection` or `zammy-entity-authoring` |

Do not report a catalog search result as an imported asset. Do not use an asset path as proof that a Scene instance exists.

Use the following states when the import lifecycle is incomplete:

- `assetbox-catalog-candidate`: returned by AssetBox search, with no confirmed Project read-back.
- `import-not-confirmed`: an import was requested or returned a result, but Palette read-back has not confirmed the resulting asset.
- `palette-project-asset`: confirmed by a Palette search or reveal result under the requested Palette scope/root.
- `hierarchy-scene-instance`: confirmed separately by Hierarchy/Entity inspection; never inferred from a Palette path.

### Evidence and report fields

For each asset report, preserve the evidence source and do not promote an input into an output observation:

- `editor-observed`: fields returned by AssetBox/Palette/Editor tools.
- `search-input-confirmed`: the `scope`, `rootPath`, query, asset type, category, labels, or limit actually supplied to a search tool.
- `unconfirmed`: provenance, import state, or Scene presence that lacks the required follow-up evidence.

`palette.search_assets` does not necessarily echo `scope` or `rootPath` in every asset record. Report those values as confirmed search inputs, and report each returned asset's GUID, path, name, and type separately.

## AssetBox

Use `assetbox.search_assets` to search the exported catalog. `query` matches case-insensitively against name, description, category, and labels. `categoryId` is an exact category filter, and every supplied value in `labels` must be present. Keep `limit` between 1 and 200; use `totalMatches` and `truncated` to report incomplete results.

Use `assetbox.get_asset_details` with the selected AssetBox `assetGuid` when dependency count, managed status, export state, source path, provenance, or hashes must be confirmed before import. Preserve the returned `managed`, `dependencyCount`, `contentHash`, `metaHash`, and `sourcePath` values as evidence. The returned `sourcePath` is relative to the AssetBox external root, not the Unity project.

Do not convert `managed: true` into an unconditional Official label or `managed: false` into an unconditional Custom label. Combine the managed flag with the returned source/root/path evidence and the project's known provenance contract. If that evidence is insufficient, report Official/Custom provenance as `unconfirmed`.

Use `assetbox.import_asset` with the confirmed `assetGuid`. Pass `userDestinationRoot` only when an existing `Assets/` subfolder is intentionally selected for a non-managed copied asset. Managed resources retain the importer's destination rule.

After import, validate `status` and `success`, then use the returned `effectiveGuid`, `primaryAssetPath`, `copiedPaths`, `reissuedCount`, and `revealedInPalette` as available. `mayCreateDuplicateOnRepeatedImport` must be surfaced when it is true. Import completion is separate from Scene placement, saving, Test Play, Build, and Publish.

## Palette

Use `palette.search_assets` for assets already available in the Project. `scope` is required and must be `gameframework`, `custom`, or `all`. Use an existing `rootPath` to narrow the search, and use `query`, `assetType`, and `limit` only with their documented meanings. Palette `assetType` is not an AssetBox `categoryId`.

Before reporting Palette results, record the confirmed search inputs `scope` and `rootPath` (or `rootPath: not specified`) alongside the returned asset records. Do not claim that the tool returned those values when it only accepted them as inputs.

Use `palette.reveal_asset` only with a confirmed existing project-relative `assetPath` in a configured Palette root. Validate the returned asset identity and `revealed` value. Revealing an asset changes Editor selection state, but does not modify the asset or create a Scene instance.

For bookmarks, inspect with `palette.list_bookmarks` before a change. Use `palette.add_bookmark` only for an existing Palette-root folder and validate `folderPath` and `added`. Use `palette.remove_bookmark` only for a confirmed non-default bookmark and validate `folderPath` and `removed`. A bookmark operation never deletes an asset.

Use `palette.create_folder` only when the confirmed parent is under the Palette Custom Asset root. Pass the existing `parentFolderPath` and one `folderName`; use the returned `folderPath` and Unity `guid` as the created folder identity.

## Import read-back and handoff

For a normal provider-content workflow:

1. Search AssetBox and select one candidate.
2. Inspect its details when dependency or managed status matters.
3. Import once and record the result paths and status.
4. Until the import result is read back in Palette, keep the item as `assetbox-catalog-candidate` or `import-not-confirmed`; do not report it as a Project asset.
5. Search or reveal the resulting project asset in Palette using the confirmed scope/root and confirm its name, path, GUID, and type. Only then classify it as `palette-project-asset`.
6. If Scene placement is requested, hand off the confirmed project-relative asset path to the `zammy-entity-authoring` Skill and require a separate `hierarchy-scene-instance` confirmation.

## Unknown import outcome

If `assetbox.import_asset` times out, is cancelled, or loses its connection, query the execution before importing again. Use `editor.get_tool_execution` when the `toolCallId` is known; otherwise use `editor.list_tool_executions` with the exact tool name and call start time. Do not treat `Running`, `CancelRequested`, or `Interrupted` as an import failure.

After the execution has ended, search or reveal the current Palette state and compare the effective GUID, primary asset path, copied paths, and managed provenance. Because repeated import may create duplicates, permit at most one retry only when the Palette read-back proves that the requested project asset is absent, no matching execution is active, and the original import authorization still applies. Otherwise stop without importing or deleting an asset.

Stop when the catalog result is ambiguous, the import result has no usable identity, the requested destination is not an allowed Palette root, the target path is not confirmed, the execution candidate is missing or ambiguous, or the user has conflated an asset original with a Scene instance. Do not use direct filesystem edits as a substitute for the AssetBox importer or Palette tools.
