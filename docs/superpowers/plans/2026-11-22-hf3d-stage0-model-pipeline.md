# HF3D Stage 0: Model Pipeline Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every 3D model the prototype uses stands in the ZammySmith project as a WorldObject prefab at its game size, with one source Entity per model in the Scene, and no Inspector hand-work.

**Architecture:** One path for all models: GLB (Tripo and Meshy both have GLBs) → OBJ + MTL + JPG by a PowerShell script with inline C#, sizes measured from the GLB itself. A second script writes a wrapper prefab per model (WorldObject root + nested model instance scaled to the footprint in a model table). Source Entities are placed through the Editor MCP.

**Tech Stack:** Windows PowerShell 5.1 + inline C# (no Node, no Blender on this PC), Unity 2022.3 ModelImporter (OBJ), ZammySmith Editor MCP through `output/tools/zmcp.ps1`.

**Spec:** `docs/superpowers/specs/2026-11-22-healingforest3d-design.md` (sections 5.3, 6 stage 0, 7)

## Global Constraints

- No Inspector hand-work by the user.
- Model textures at most 1024 px on the long side.
- Externally generated models (Meshy, Tripo) are not recorded as ZammySmith-provided resources; doc 13 says so.
- Editor state changes go through the Editor MCP (`output/tools/zmcp.ps1`); never `editor.play` with a dirty Scene; `scene.save` first.
- New asset files appear in the Editor only after its window gets focus (`output/tools/capture_unity.ps1` brings it forward).
- PowerShell scripts with Korean text are saved UTF-8 with BOM; avoid variable names that differ only by case.
- Do not commit `Project.ProjectInfo.asset`. Commit only when the user asks.

## Review Focus

- A GLB with Draco/meshopt compression, more than one primitive, or node transforms: the converter must apply transforms and merge primitives, and stop with a clear message on compression (not write a broken OBJ).
- A model whose base-colour image is not image 0 (Tripo uses texture index 1): the MTL must point at the base-colour image.
- A model listed in the table with no GLB on disk: the run reports it by name and continues with the rest.
- Re-running the pipeline: must not change GUIDs in existing `.meta` files (Scene references would break).
- A prefab whose model has several child objects after import: the wrapper must still scale and centre the whole model.

---

### Task 1: Model table and GLB → OBJ converter

**Files:**
- Create: `output/tools/models/models.csv`
- Create: `output/tools/models/glb_to_obj.ps1`
- Test: `output/tools/models/test_glb_to_obj.ps1`

**Interfaces:**
- Produces: `models.csv` columns `id,source,w,d,tall,sink` (`source` = path of the GLB relative to the repo; exactly one of `w`+`d` or `tall` filled; world units from the prototype's `MOD` table; `sink` default 0).
- Produces: `glb_to_obj.ps1 -Glb <path> -OutDir <dir> -Name <HF3D_id> [-MaxTexture 1024]` writes `<Name>.obj`, `<Name>.mtl`, `<Name>.jpg` into `OutDir` and prints one line `<Name> verts=<n> tris=<n> size=<x>,<y>,<z> min=<x>,<y>,<z>` (size and min in GLB units, after node transforms).

- [ ] **Step 1: Write `models.csv`** with these rows (id → source, fit):
  - Meshy (`output/prototype/ai3d_test/models/<id>.glb`): table 3×2.4; counter 6.4×2.6; tent 4.2×3.8; workshop 5.4×4.6; garden 4.2×3.8; mushlog 4×2.4; market 3.6×3.2; cat tall 2.1; penguin tall 1.9.
  - Tripo (`output/prototype/ai3d_test/tripo/<id>.glb`): smithy 4.2×3.8; woodshed 4×3.6; well 2.8×2.8; herbbed 3.8×3.4; clambed 3.8×3.4; pier 4×3.8 sink .08; quarry 3.8×3.4; bench 3.6×2.4; sign 2.4×1.4; oven 3.6×2.6; stage 4.4×3.6; bigfire 4.6×4.2; dock 4×3.8 sink .24; lighthouse 2.8×2.8; dryrack 3.8×1.6; post_lantern tall 1.8; post_star tall 2.1; stonelamp tall 1.4; post_string tall 2.6; logbench 2×1; pot 1.1×1.1; fence 2×1; flags 2.6×1; woodpile 2×1; glowmush tall 1.2; hammock 2.6×1.2; swing 2×2; fountain 2×2; chime tall 1.7; mobile tall 1.7; rug 2×2; rainbow tall 2.4; tree_round, tree_pine, tree_cherry, bush_round, bush_flower tall 1; rock_big 1×1; rock_group 1×1; cliff_waterfall tall 7; cliff_wall 7×2 sink .26; sea_rocks 3×3 sink .34; cliff_block 4×4; stump tall 1.
  - Not listed on purpose: Meshy `campfire` (29 MB; the game uses `bigfire`), Meshy `tree`.

- [ ] **Step 2: Write the failing test `test_glb_to_obj.ps1`**: converts `tripo/bench.glb` to a temp directory and asserts: the printed line has `verts=13077 tris=18568`; `size` is `1,0.8165,0.5266` within 0.001; the OBJ has 13077 `v ` lines, 13077 `vt ` lines and 18568 `f ` lines; the MTL has a `map_Kd` naming the JPG; the JPG opens with `System.Drawing` and its long side is ≤ 1024; the JPG's byte length differs from 60335 (image 0 is not the base colour for this file; image 1 is). A second case feeds a 12-byte file and expects exit code 1 with a message containing `not a GLB`.

- [ ] **Step 3: Run it.** `powershell -NoProfile -File output/tools/models/test_glb_to_obj.ps1` → FAIL (script missing).

- [ ] **Step 4: Implement `glb_to_obj.ps1`.** Parse the GLB header and the JSON and BIN chunks; walk the default scene's nodes applying `matrix` or TRS; for every primitive read POSITION, NORMAL, TEXCOORD_0 and indices (component types 5121/5123/5125, honouring `byteStride` and offsets); append to one OBJ with `v`, `vn`, `vt` (v flipped: `1 − v`) and `f a/a/a`; pick the image of `materials[0].pbrMetallicRoughness.baseColorTexture` (texture → source → image), resize to `MaxTexture` and save as JPEG quality 88; exit 1 with a clear message on `extensionsRequired` containing Draco or meshopt, on a missing POSITION, or on a bad header. Numbers are written with the invariant culture.

- [ ] **Step 5: Run the test** → PASS. Then convert one Meshy GLB (`models/tent.glb`) by hand and check the printed counts are non-zero and the JPG exists (Meshy files may have a different node layout).

### Task 2: Prefab generator and import

**Files:**
- Create: `output/tools/models/make_model_prefabs.ps1`
- Create (generated): `Assets/Vulcanus/MyAssets/HealingForest/Models/Camp3D/<id>/HF3D_<id>.{obj,mtl,jpg,prefab}` and their `.meta`
- Create (generated): `output/tools/models/model_sizes.csv`
- Delete: the spike's `Models/Camp3D/HF3D_Tent.fbx`, `HF3D_Tent.prefab`, `HF3D_Tent.fbm/`, `Materials/` (and metas)

**Interfaces:**
- Consumes: `models.csv`, `glb_to_obj.ps1` and its printed line.
- Produces: `make_model_prefabs.ps1 [-Only id1,id2] [-Force]` runs the converter for every row, then writes the prefab. Prefab = WorldObject root named `HF3D_<id>` (MonoBehaviour block copied from `Environment/Props/Crate/Crate_Wood.prefab`) with the imported model as a nested PrefabInstance (model root GameObject fileID `919132149155446097`, Transform `-8679921383154817045`), child local scale `k` and local position so the model is centred on X/Z with its base at `−sink`. `k = tall / sizeY`, or `min(w / sizeX, d / sizeZ)`.
- Produces: `model_sizes.csv` with `id,k,sizeX,sizeY,sizeZ,tris` (world size after scaling), used later by the Lua model table.
- Rule: an existing `.meta` is never rewritten (GUIDs stay); a new `.meta` holds only `fileFormatVersion` and a new GUID.

- [ ] **Step 1: Implement the script** and run it with `-Only bench,tent`.
- [ ] **Step 2: Bring the Editor forward** (`capture_unity.ps1`), then confirm through `palette.search_assets` that `HF3D_bench.prefab` and `HF3D_tent.prefab` exist, a Material was created for each (as it was for the FBX spike) and the Console has no Error. If no Material appears for OBJ, extend the generator to write a `.mat` copied from the spike's auto-made material with the texture GUID replaced, and re-run.
- [ ] **Step 3: Instantiate both** with `gameframework.instantiate_prefab` under a temporary container; expect each result to list one `sg.WorldObject` Entity. If the OBJ root IDs differ from the FBX ones (the instance comes out empty or broken), read the real IDs from a scene YAML after one `instantiate_prefab` of the raw OBJ and put them in the generator. Delete the temporary container.
- [ ] **Step 4: Run for all rows.** Expect one printed line per model, a list of any missing GLBs, and `model_sizes.csv` with one row per converted model. Remove the spike's tent files. Bring the Editor forward and check the Console for Errors.

### Task 3: Source Entities and visual check

**Files:**
- Modify (through MCP): Scene `KawaiiIsland_v3`: new `HF3D_World` (world Entity at `(0, 40, 0)`, clear of the old `Plane` at y −3) with child `HF3D_Sources`.
- Create: `output/screens/hf3d_models_*.png`

**Interfaces:**
- Produces: under `HF3D_World/HF3D_Sources`, one Entity per model named `HF3D_<id>` (the prefab instance), laid out on a 9 m grid in table order. Stage 1 finds sources by this name and decides whether they stay active.

- [ ] **Step 1: Create the containers and instantiate every prefab** on the grid (script the MCP calls from `model_sizes.csv`); `get_entity_tree` on `HF3D_Sources` must list as many children as `model_sizes.csv` has rows.
- [ ] **Step 2: Visual check in Play.** Add a temporary `free_view_camera` and a temporary ClientScript (the spike's method: hide `AnchoredCanvas`, raise the camera's priority, step the camera across the grid every 4 s logging `[HF3D] view n`), `scene.save`, `editor.play`, capture each view with `capture_unity.ps1`, `editor.stop`. Look at every capture: each model is textured, upright, standing on the ground level, and its footprint matches the table (a 3.6 × 2.4 bench next to a 2.1-tall cat reads right). Fix table or generator and repeat for the ones that are wrong.
- [ ] **Step 3: Remove the temporary camera and script**, keep `HF3D_World/HF3D_Sources`, `scene.save`. `git diff --stat` on the Scene must show only additions for `HF3D_World`.
- [ ] **Step 4: Build check.** Look for a Build action in `editor.execute_menu_item`'s accepted list; if one exists run it and confirm the models are in the result; if not, report to the user that the Build check needs them to press Build once, and what to look for.
- [ ] **Step 5: Record.** Doc 13: new entry (pipeline, which provided features are used, external models not counted, captures, what is unverified). Doc 20: anything that did not work. Update the memory note `editor-mcp-direct-client` if the recipe changed (OBJ instead of FBX).
