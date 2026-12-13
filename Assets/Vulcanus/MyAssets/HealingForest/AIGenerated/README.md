# AIGenerated — AI로 만든 애셋

AI 생성 도구(Meshy, Tripo, Higgsfield, Codex 내장 이미지 생성)로 만든 애셋만 이 폴더에 둔다. 외부 생성물이며 재미스미스 제공 리소스가 아니다. 2026-12-13에 `Models/`, `UI/`, `Tests/`에서 `.meta`와 함께 옮겼다(GUID 그대로). 옮긴 경로 표: `output/tools/ai_assets_moves.tsv`.

새로 AI로 만든 애셋은 이 폴더 아래에 넣고, 이 문서의 표와 `Project_sources/13-ZAMMYSMITH_RESOURCE_USAGE.md`에 도구와 원본 위치를 적는다.

## Models/Camp3D (82개, `output/tools/models/models.csv`의 모든 행 — `tree_cherry` 제외)

| 도구 | 모델 | 원본 |
|---|---|---|
| Meshy | table, counter, tent, workshop, garden, mushlog, market, cat, penguin | `output/prototype/ai3d_test/models/` |
| Meshy | house_bear, house_cat, house_fox, house_otter, house_owl, house_rabbit, house_raccoon, house_squirrel | `output/art/houses/models/` |
| Tripo | smithy, woodshed, well, herbbed, clambed, pier, quarry, bench, sign, oven, stage, bigfire, dock, lighthouse, dryrack, logbench, pot, fence, flags, woodpile, hammock, swing, fountain, rug, rock_big, rock_group, cliff_wall, cliff_block, cliff_waterfall, sea_rocks, post_lantern, post_star, post_string, stonelamp, glowmush, chime, mobile, rainbow, tree_round, tree_pine, bush_round, bush_flower, stump | `output/prototype/ai3d_test/tripo/` |
| Tripo H3.1 | leafpile, stove, brasslantern, chair, cart, logtable, bulbline, crate, logseat, yacht, streetlight | `output/art/models_v4/` |
| Tripo H3.1 | grill, hat_straw, hat_chef, hat_beanie, glasses_round, glasses_sun, glasses_heart, cloth_apron, cloth_scarf, cloth_vest, bag_backpack | `output/art/models_char/` |

만드는 스크립트: `output/tools/models/make_model_prefabs.ps1`(이 폴더에 쓴다).

## Models/Neighbors (8개)

| 도구 | 모델 | 원본 |
|---|---|---|
| Meshy | bear, cat, fox, raccoon, squirrel | `output/art/neighbors/meshy/fbx/` |
| Tripo | rabbit, otter, owl(원화는 Meshy) | `output/art/neighbors/` |

만드는 스크립트: `output/tools/models/make_neighbor_model.sh`.

## UI

| 폴더 | 도구 | 내용 |
|---|---|---|
| `UI/Cooking` | Codex 내장 이미지 생성 | `cr_cooking_atlas`, 배경 `cut`·`grill`·`plate`·`wash`·`stir`·`portion_bg_v1`, 도구·음식 `knife`·`ladle`·`spatula`·`brush`·`grilled_fish`·`soup_fill_v1` |
| `UI/Cooking` | Higgsfield GPT Image 2 | `board_bg_v1`, `fire_bg_v1` |
| `UI/Farming` | Codex 내장 이미지 생성 | `*_v2.png`(허브·조개·낚시 배경과 개체, 바구니, 모래, 작살) |
| `UI/Farming` | Higgsfield GPT Image 2 | 배경 `tree`·`rock`·`garden`·`mushroom`·`bench`·`fire_background_v1`, 개체 `gather_*`·`craft_*` 18개 |
| `UI/Icons` | Higgsfield GPT Image 2 | `cr_pin_atlas_v2` |
| `UI/FixedMap` | Higgsfield(GPT Image 2·2.6 Flare, Nano Banana Pro, Topaz), Meshy, Tripo | `fm_map`, `fm_bg1~3`(미니게임 배경, 엔딩 그림, 메인 화면), `fm_s1~2`(개체 그림), `fm_char`(장비 아이콘), `fm_intro`·`fm_intro_stk`(시작 컷신) |
| `Tests/FixedMap` | Higgsfield GPT Image 2 | `fm_map`(시험 Scene용) |

`UI/FixedMap`의 `fm_s1`·`fm_s2`·`fm_bg*`는 그림 묶음이라 직접 그린 아이콘(별, 보석, HUD 버튼)도 같은 파일에 들어 있다. 만드는 스크립트: `output/tools/sprites/fm_atlas.ps1`, `char_atlas.ps1`, `intro_atlas.ps1`, `cut_sprites.ps1`.

## 이 폴더에 넣지 않은 것

- AI 모델을 스크립트로 줄이거나 다시 구운 사본: `Models/Camp3D/rock_*_lite`, `bush_*_lite`, `workshop_ruin`(`bake_scene.ps1`가 이 폴더의 원본을 읽어 만든다).
- 직접 만든 것: `Models/Camp3D`의 `tree_*_lite`, `tree_cherry`, `forest`, `fx_*`, `tile_*`, `ground*`, `water`, `scene`, `UI/Farming/craft_mark.png`, `UI/Icons/cr_icon_atlas.png`·`cr_pin_atlas.png`, `Audio/`(스크립트 합성음).
- 출처가 "자체 아트"로만 적힌 `UI/Cooking/cr_cooking_fx_atlas.png`(AI 생성 여부 미확인).
