# Draws the campground build sites (12번 기획서 성장 정리본 5절) on kawaiiisland_v3_map.png.
# Map pixel of a cell centre: x = 40 + (cx + 14) * 12 + 6, y = 40 + (53 - cz) * 12 + 6 (gen_kawaii_island.ps1 CellXY).
param([string]$Out = "build_sites_map.png")
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$map = [System.Drawing.Image]::FromFile((Join-Path $dir 'kawaiiisland_v3_map.png'))
$legendW = 520
$bmp = New-Object System.Drawing.Bitmap ($map.Width + $legendW), $map.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
$g.Clear([System.Drawing.Color]::FromArgb(255, 252, 248, 238))
$g.DrawImage($map, 0, 0, $map.Width, $map.Height)
function P($cx, $cz) { return @((40 + ($cx + 14) * 12 + 6), (40 + (53 - $cz) * 12 + 6)) }
$starColor = @{ 1 = '#3f9d4a'; 2 = '#e3a21a'; 3 = '#e2662b'; 4 = '#2f78c4'; 5 = '#8a4fc0' }
# n, star, cx, cz, name, cost
$sites = @(
    @(0, 1, -2, 9, '목공소 수리(건설 본부)', '나무6 돌4 0G'),
    @(1, 1, 24.5, 13.5, '모닥불 돌 광장 보수', '나무4 돌8 30G'),
    @(2, 1, 11.5, 15, '텃밭 울타리·이랑 → 당근', '나무6 돌2 50G'),
    @(3, 2, 34.5, 22, '해변 텐트 사이트 2동', '나무8 돌4 120G'),
    @(4, 2, 33.5, 13.5, '테라스 데크(동문 밖)', '나무12 150G'),
    @(5, 3, -6.5, 12, '버섯 재배 원목 → 버섯', '나무8 돌2 통나무2 150G'),
    @(6, 3, 24, -3, '정문 아치·안내소(소품 상점)', '나무8 돌8 150G'),
    @(7, 4, -10, 35.5, '숲 언덕 손님 오두막 1', '나무10 돌6 250G'),
    @(8, 4, -3, 45, '숲 언덕 손님 오두막 2', '나무10 돌6 250G'),
    @(9, 4, -3.5, 39.5, '숲 언덕 손님 오두막 3', '나무10 돌6 250G'),
    @(10, 4, -8, 43, '숲 언덕 쉼터(마을 쉼터·분위기)', '나무6 돌4 80G'),
    @(11, 5, 26, 19.5, '돌다리·폭포 전망대', '나무4 돌12 250G'),
    @(12, 5, 28.5, 43, '캠프파이어 광장(엔딩)', '나무12 돌16 400G')
)
# The hill keeps only the owner's house (user decision 2026-11-08): mark it so the old guest plots read as its yard.
$ownerP = P 25.5 28; $ownerFont = New-Object System.Drawing.Font 'Malgun Gothic', 10, ([System.Drawing.FontStyle]::Bold)
$ownerTxt = '주인 집(혼자)'; $osz = $g.MeasureString($ownerTxt, $ownerFont)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(225, 255, 244, 214))), $ownerP[0] - $osz.Width / 2 - 4, $ownerP[1] - 30 - 2, $osz.Width + 8, $osz.Height + 4)
$g.DrawString($ownerTxt, $ownerFont, (New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#7a4a1c'))), $ownerP[0] - $osz.Width / 2, $ownerP[1] - 30)
$font = New-Object System.Drawing.Font 'Malgun Gothic', 11, ([System.Drawing.FontStyle]::Bold)
$small = New-Object System.Drawing.Font 'Malgun Gothic', 10
$title = New-Object System.Drawing.Font 'Malgun Gothic', 15, ([System.Drawing.FontStyle]::Bold)
$white = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 3
$ink = [System.Drawing.ColorTranslator]::FromHtml('#3a2a20')
foreach ($s in $sites) {
    $p = P $s[2] $s[3]; $c = [System.Drawing.ColorTranslator]::FromHtml($starColor[$s[1]])
    $r = 15
    $glow = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, $c))
    $g.FillEllipse($glow, $p[0] - $r - 7, $p[1] - $r - 7, 2 * $r + 14, 2 * $r + 14)
    $g.FillEllipse((New-Object System.Drawing.SolidBrush $c), $p[0] - $r, $p[1] - $r, 2 * $r, 2 * $r)
    $g.DrawEllipse($white, $p[0] - $r, $p[1] - $r, 2 * $r, 2 * $r)
    $t = [string]$s[0]; $sz = $g.MeasureString($t, $font)
    $g.DrawString($t, $font, [System.Drawing.Brushes]::White, $p[0] - $sz.Width / 2, $p[1] - $sz.Height / 2)
}
# Material zones (wood / stone pick-up candidates), drawn as soft hatched labels.
$zones = @(@(-6, 6, '나무'), @(12, -2, '나무'), @(-11, 40.5, '통나무(★3)'), @(35, -4, '돌'), @(20, 1, '돌'), @(14, 31, '돌'), @(24.5, 10, '튜토리얼 자재(홀)'))
foreach ($z in $zones) {
    $p = P $z[0] $z[1]; $txt = $z[2]; $sz = $g.MeasureString($txt, $small)
    $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 255, 255, 255))
    $g.FillRectangle($bg, $p[0] - $sz.Width / 2 - 3, $p[1] - $sz.Height / 2 - 1, $sz.Width + 6, $sz.Height + 2)
    $g.DrawString($txt, $small, (New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#6b4a2b'))), $p[0] - $sz.Width / 2, $p[1] - $sz.Height / 2)
}
# Legend
$lx = $map.Width + 18; $ly = 40
$g.DrawString('캠핑장 건설 지점 (13곳)', $title, (New-Object System.Drawing.SolidBrush $ink), $lx, $ly); $ly += 34
$g.DrawString('모든 건설은 ⓪ 목공소에서 부품을 만들어 진행
색 = 열리는 평판 별 · 비용 = 나무/돌/식당 금고', $small, (New-Object System.Drawing.SolidBrush $ink), $lx, $ly); $ly += 46
foreach ($st in 1..5) {
    $c = [System.Drawing.ColorTranslator]::FromHtml($starColor[$st])
    $g.FillRectangle((New-Object System.Drawing.SolidBrush $c), $lx, $ly + 3, 14, 14)
    $g.DrawString(('★' + $st), $font, (New-Object System.Drawing.SolidBrush $c), $lx + 20, $ly); $ly += 24
    foreach ($s in ($sites | Where-Object { $_[1] -eq $st })) {
        $g.DrawString(("  {0,2}. {1}" -f $s[0], $s[4]), $small, (New-Object System.Drawing.SolidBrush $ink), $lx + 6, $ly)
        $g.DrawString($s[5], $small, [System.Drawing.Brushes]::Gray, $lx + 255, $ly); $ly += 20
    }
    $ly += 6
}
$ly += 6
$g.DrawString('흰 상자 = 나무·돌 줍는 지역(무작위 후보)', $small, (New-Object System.Drawing.SolidBrush $ink), $lx, $ly); $ly += 20
$g.DrawString('합계 나무 104 · 돌 78 · 통나무 2 · 2,130 G (혼자 14일엔 조금 모자람)', $small, (New-Object System.Drawing.SolidBrush $ink), $lx, $ly)
$g.Dispose()
$path = Join-Path $dir $Out
$bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose(); $map.Dispose()
"saved $path"
