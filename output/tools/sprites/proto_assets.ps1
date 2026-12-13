# Builds the picture set of the fixed-map prototype (output/prototype/site/a) from the Higgsfield sheets and the game's
# own panel art. Usage (repository root): powershell -File output/tools/sprites/proto_assets.ps1
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'spritecut_lib.ps1')
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$src = Join-Path $root 'output\prototype\src'
$out = Join-Path $root 'output\prototype\site\a'
New-Item -ItemType Directory -Force $out | Out-Null
$ui = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI'
[SpriteCut]::Resize((Join-Path $src 'map.png'), (Join-Path $out 'map.jpg'), 1920, 86)
$chars = [SpriteCut]::Key((Join-Path $src 'chars.png'))
$names = 'cat', 'cat_walk', 'cat_carry', 'penguin', 'otter', 'rabbit', 'penguin_sit', 'otter_sit', 'rabbit_sit'
for ($i = 0; $i -lt 9; $i++) { [SpriteCut]::Sprite($chars, 3, $i + 1, (Join-Path $out ($names[$i] + '.png')), 256, 256, 0) }
$builds = [SpriteCut]::Key((Join-Path $src 'builds.png'))
$names = 'workshop', 'ruin', 'garden', 'mushlog', 'tent', 'campfire', 'deck', 'gate', 'market'
for ($i = 0; $i -lt 9; $i++) { [SpriteCut]::Sprite($builds, 3, $i + 1, (Join-Path $out ('b_' + $names[$i] + '.png')), 420, 420, 0) }
# Panel backdrops as 1280-wide JPEG.
$bgs = @{ 'bg_fish' = 'Farming\fish_background_v2.png'; 'bg_clam' = 'Farming\clam_background_v2.png'; 'bg_herb' = 'Farming\herb_background_v2.png'
    'bg_garden' = 'Farming\garden_background_v1.png'; 'bg_tree' = 'Farming\tree_background_v1.png'; 'bg_rock' = 'Farming\rock_background_v1.png'
    'bg_mush' = 'Farming\mushroom_background_v1.png'; 'bg_bench' = 'Farming\bench_background_v1.png'; 'bg_camp' = 'Farming\fire_background_v1.png'
    'bg_board' = 'Cooking\board_bg_v1.png'; 'bg_grate' = 'Cooking\fire_bg_v1.png'; 'bg_pan' = 'Cooking\grill_bg_v1.png' }
foreach ($k in $bgs.Keys) { [SpriteCut]::Resize((Join-Path $ui $bgs[$k]), (Join-Path $out ($k + '.jpg')), 1280, 84) }
# Object sprites as PNG (at most 512 wide).
$sprites = @{ 'fish' = 'Farming\fish_v2.png'; 'clam' = 'Farming\clam_v2.png'; 'leaf' = 'Farming\herb_leaf_v2.png'; 'spear' = 'Farming\spear_v2.png'
    'trunk' = 'Farming\gather_trunk.png'; 'axe' = 'Farming\gather_axe.png'; 'rock' = 'Farming\gather_rock.png'; 'dirt' = 'Farming\gather_dirt.png'
    'chip' = 'Farming\gather_chip.png'; 'carrot' = 'Farming\gather_carrot.png'; 'mushroom' = 'Farming\gather_mushroom.png'
    'log' = 'Farming\craft_log.png'; 'saw' = 'Farming\craft_saw.png'; 'block' = 'Farming\craft_block.png'; 'chisel' = 'Farming\craft_chisel.png'
    'can' = 'Farming\craft_can.png'; 'sprout' = 'Farming\craft_sprout.png'; 'skewer' = 'Farming\craft_skewer.png'; 'pan' = 'Farming\craft_pan.png'
    'lid' = 'Farming\craft_lid.png'; 'mallow' = 'Farming\craft_mallow.png'; 'knife' = 'Cooking\knife_v1.png'; 'cookfish' = 'Cooking\grilled_fish_v1.png'
    'icons' = 'Icons\cr_pin_atlas_v2.png' }
foreach ($k in $sprites.Keys) { [SpriteCut]::Resize((Join-Path $ui $sprites[$k]), (Join-Path $out ($k + '.png')), $(if ($k -eq 'icons') { 1024 } else { 512 }), 0) }
# Props generated on 2026-11-12 (Higgsfield, GPT Image 2): table set, cooking counter, ladle, pickaxe, sand pile, peddler, three dish plates;
# the rice-pot backdrop; and the map without painted tables or counter (those are drawn as sprites so the table count can grow).
$props = [SpriteCut]::Key((Join-Path $src 'props.png'))
$names = 'table', 'counter', 'ladle', 'pickaxe', 'sand', 'peddler', 'dish_carrot', 'dish_skewer', 'dish_rice'
for ($i = 0; $i -lt 6; $i++) { [SpriteCut]::Sprite($props, 3, $i + 1, (Join-Path $out ('p_' + $names[$i] + '.png')), 420, 420, 0) }
# The three dish plates were redrawn on 2026-11-13 in the icon sheet's low-poly style (Higgsfield GPT Image 2, icon sheet as reference): dishes.png, 2 x 2.
$dishes = [SpriteCut]::Key((Join-Path $src 'dishes.png'))
$names = 'dish_carrot', 'dish_skewer', 'dish_rice'
for ($i = 0; $i -lt 3; $i++) { [SpriteCut]::Sprite($dishes, 2, $i + 1, (Join-Path $out ('p_' + $names[$i] + '.png')), 420, 420, 0) }
[SpriteCut]::Resize((Join-Path $src 'bg_rice.png'), (Join-Path $out 'bg_rice.jpg'), 1280, 84)
# The soup pot without clams (2026-11-13, Higgsfield GPT Image 2 from the earlier pot picture): the clams pop up as sprites.
[SpriteCut]::Resize((Join-Path $src 'bg_pot.png'), (Join-Path $out 'bg_pot.jpg'), 1280, 84)
[SpriteCut]::Resize((Join-Path $src 'map_notables.png'), (Join-Path $out 'map2.jpg'), 1920, 86)
Get-ChildItem $out | Measure-Object Length -Sum | ForEach-Object { '{0} files, {1:N1} MB' -f $_.Count, ($_.Sum / 1MB) }
