# Cuts the Higgsfield sprite sheets (flat magenta background) into the game's sprite files.
# Usage (from the repository root): powershell -File output/tools/sprites/cut_sprites.ps1
# Each job: sheet, grid size, cell (1-based, row-major), output path, output width/height, quarter turns.
# The object keeps its aspect ratio and is centered in the output canvas; the magenta is unmixed from the edges.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot "spritecut_lib.ps1")
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$src = Join-Path $PSScriptRoot 'src'
$farm = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\Farming'
$icons = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\Icons'
$a = [SpriteCut]::Key((Join-Path $src 'sheetA.png'))
$b = [SpriteCut]::Key((Join-Path $src 'sheetB.png'))
$c = [SpriteCut]::Key((Join-Path $src 'sheetC.png'))
# sheet, cell, file, width, height, quarter turns (clockwise)
$jobs = @(
    @($a, 1, 'gather_trunk.png', 512, 640, 0), @($a, 2, 'gather_axe.png', 320, 640, 0), @($a, 3, 'gather_rock.png', 560, 440, 0),
    @($a, 4, 'gather_dirt.png', 640, 220, 0), @($a, 5, 'gather_chip.png', 160, 100, 0), @($a, 6, 'craft_log.png', 800, 300, 0),
    @($a, 7, 'craft_saw.png', 420, 300, 0), @($a, 8, 'craft_block.png', 560, 480, 0), @($a, 9, 'craft_chisel.png', 140, 380, 0),
    @($b, 1, 'gather_carrot.png', 360, 480, 0), @($b, 2, 'gather_mushroom.png', 360, 480, 0), @($b, 3, 'craft_can.png', 400, 320, 0),
    @($b, 4, 'craft_sprout.png', 200, 240, 0), @($b, 5, 'craft_skewer.png', 720, 80, 0), @($b, 6, 'craft_pan.png', 640, 360, 0),
    @($b, 7, 'craft_lid.png', 360, 110, 0), @($b, 8, 'craft_mallow.png', 180, 400, 0), @($b, 9, 'craft_crack.png', 160, 120, 1)
)
foreach ($j in $jobs) { [SpriteCut]::Sprite($j[0], 3, $j[1], (Join-Path $farm $j[2]), $j[3], $j[4], $j[5]) }
[SpriteCut]::Atlas($c, 4, (Join-Path $icons 'cr_pin_atlas_v2.png'), 1024)
