---
name: zammy-asset-management
description: "Search, import, and organize ZammySmith assets with AssetBox and Palette."
---

# ZammySmith asset management

## Use this skill

1. Use this Skill for AssetBox catalog work, Palette project-asset work, bookmarks, or Custom Asset folders.
2. Read `references/asset-management-workflow.md` before invoking an AssetBox or Palette tool.
3. Use the fixed Editor MCP alias `zammy_editor` and follow the reference's current tool contract.
4. Distinguish an AssetBox catalog item, a Palette project asset, and a Hierarchy Scene instance before acting.
5. For state-changing asset work, inspect the target, make the requested change once, read back the result, and validate it.
6. Report Palette `scope` and `rootPath` as confirmed search inputs separately from fields returned for each asset.
7. Keep AssetBox candidates, imported-but-unconfirmed assets, Palette project assets, and Hierarchy instances as separate states; do not infer Official/Custom provenance from `managed` alone.

## Domain boundaries

- AssetBox and Palette manage asset candidates or Project assets; they do not place an Entity in the Scene or prove runtime behavior.
- Use `assetbox.get_asset_details` when dependency, managed status, hash, or provenance evidence is needed, and preserve the returned values without turning them into unsupported Official/Custom claims.
- Hand off a confirmed imported asset path to the `zammy-entity-authoring` Skill when Scene placement is also requested.
- Hand off Component or UI configuration to the `zammy-component-authoring` or `zammy-ui-authoring` Skill after the target Entity is confirmed.
- Use the `zammy-gameframework-router` Skill only when the request spans this Skill and another domain.

## Reference map

- Read `references/asset-management-workflow.md` for target classification, current MCP schemas, import verification, Palette operations, handoff data, and stop conditions.
