# Renders Cozy GUI Pack frames at each UI element's exact size (2x) for RawImage, which cannot 9-slice.
# Output: UI/Cozy/Fit_<name>.png. Run from the repo root: powershell -ExecutionPolicy Bypass -File <this> [preview.png]
# Mode H  = 3-slice: the source is scaled to the target height, only the middle column stretches (buttons, bars).
# Mode N  = 9-slice: corners keep size x Scale, edges and centre stretch (panels, cards).
param([string]$Preview)
Add-Type -AssemblyName System.Drawing
$cozy='Assets\Vulcanus\MyAssets\ImportAssets\Cozy GUI Pack'
$out='Assets\Vulcanus\MyAssets\HealingForest\UI\Cozy'
New-Item -ItemType Directory -Force $out | Out-Null
# name, source, width, height, mode, L, T, R, B (source px), scale (mode N)
$jobs=@(
 @('CR_Use','Buttons\Square\SquareButton2_yellow.png',600,144,'H',44,0,44,0,1),
 @('CR_Alternate','Buttons\Square\SquareButton2_red.png',440,124,'H',44,0,44,0,1),
 @('CR_Cancel','Buttons\Square\SquareButton2_cream.png',220,96,'H',44,0,44,0,1),
 @('CR_Discard','Buttons\Square\SquareButton2_red.png',320,96,'H',44,0,44,0,1),
 @('CR_FlowPrimary','Buttons\Square\SquareButton2_green.png',600,124,'H',44,0,44,0,1),
 @('CR_FlowSecondary','Buttons\Square\SquareButton2_cream.png',600,124,'H',44,0,44,0,1),
 @('CR_ReloadProfile','Buttons\Inflated\InflatedButton2_turquoise.png',540,128,'H',44,0,44,0,1),
 @('CR_Edit','Buttons\Square\SquareButton2_cream.png',240,104,'H',44,0,44,0,1),
 @('CR_HeatTrack','ProgressBars\ProgressBar\ProgressBar1.png',500,28,'H',34,0,34,0,1),
 @('CR_HeatFill','ProgressBars\ProgressBar\ProgressBarBackground.png',32,20,'H',34,0,34,0,1),
 @('CR_Hud','Containers\NoteContainers\NoteContainerSimple.png',1960,208,'H',110,0,50,0,1),
 @('CR_Hint','Containers\NoteContainers\NoteContainerSimple.png',1800,88,'H',110,0,50,0,1),
 @('CR_ActionNotice','Containers\NoteContainers\NoteContainerSimple.png',2080,128,'H',110,0,50,0,1),
 @('CR_OrderList','Cards\CardRegular\CardRegular1_cream.png',600,400,'N',56,84,56,56,1),
 @('CR_ProfilePanel','Inventory\InventoryModal.png',1360,380,'N',40,40,40,40,1),
 @('CR_Panel','Frames\Frame1.png',2120,1300,'N',84,84,84,96,1.2),
 # 2026-11-10: remaining flat-colour UI (mini-game footers/titles, ingredient buttons, station badge)
 @('CR_Footer','Buttons\Round\RoundButton2_turquoise.png',1800,108,'H',80,0,80,0,1),
 @('CR_HerbTitle','Headers\Header2.png',1080,176,'H',170,0,170,0,1),
 @('CR_BasketLabel','Labels\Label2.png',300,72,'H',34,0,34,0,1),
 @('CR_Mix','Buttons\Square\SquareButton2_wood.png',400,140,'H',44,0,64,0,1),
 @('CR_TargetBadge','Labels\Label10.png',160,68,'H',34,0,34,0,1),
 # 2026-11-10: result windows - title ribbon behind the first text line, slot frame behind the food art
 @('CR_TitleRibbon','Headers\Header10.png',880,80,'H',170,0,170,0,1),
 @('CR_ArtSlot','Frames\Frame10.png',540,540,'N',84,84,84,96,1)
)
function Draw($g,$img,$sx,$sy,$sw,$sh,$dx,$dy,$dw,$dh){
  if($sw -le 0 -or $sh -le 0 -or $dw -le 0 -or $dh -le 0){return}
  $attr=New-Object System.Drawing.Imaging.ImageAttributes;$attr.SetWrapMode('TileFlipXY')
  $g.DrawImage($img,(New-Object System.Drawing.Rectangle ([int]$dx),([int]$dy),([int][math]::Ceiling($dw)),([int][math]::Ceiling($dh))),[single]$sx,[single]$sy,[single]$sw,[single]$sh,'Pixel',$attr)
}
$made=@()
foreach($j in $jobs){
  $name,$src,$w,$h,$mode,$sL,$sT,$sR,$sB,$k=$j
  $img=[System.Drawing.Image]::FromFile((Resolve-Path (Join-Path $cozy $src)))
  $bmp=New-Object System.Drawing.Bitmap $w,$h,([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g=[System.Drawing.Graphics]::FromImage($bmp);$g.Clear([System.Drawing.Color]::Transparent)
  $g.InterpolationMode='HighQualityBicubic';$g.PixelOffsetMode='Half';$g.SmoothingMode='AntiAlias'
  $iw,$ih=$img.Width,$img.Height
  if($mode -eq 'H'){
    $s=$h/$ih;$l=$sL*$s;$r=$sR*$s
    if($l+$r -gt $w){$f=$w/($l+$r);$l*=$f;$r*=$f}
    Draw $g $img 0 0 $sL $ih 0 0 $l $h
    Draw $g $img $sL 0 ($iw-$sL-$sR) $ih $l 0 ($w-$l-$r) $h
    Draw $g $img ($iw-$sR) 0 $sR $ih ($w-$r) 0 $r $h
  } else {
    $s=$k;$l=$sL*$s;$t=$sT*$s;$r=$sR*$s;$b=$sB*$s
    $mw=$iw-$sL-$sR;$mh=$ih-$sT-$sB;$cw=$w-$l-$r;$ch=$h-$t-$b
    Draw $g $img 0 0 $sL $sT 0 0 $l $t; Draw $g $img $sL 0 $mw $sT $l 0 $cw $t; Draw $g $img ($iw-$sR) 0 $sR $sT ($w-$r) 0 $r $t
    Draw $g $img 0 $sT $sL $mh 0 $t $l $ch; Draw $g $img $sL $sT $mw $mh $l $t $cw $ch; Draw $g $img ($iw-$sR) $sT $sR $mh ($w-$r) $t $r $ch
    Draw $g $img 0 ($ih-$sB) $sL $sB 0 ($h-$b) $l $b; Draw $g $img $sL ($ih-$sB) $mw $sB $l ($h-$b) $cw $b; Draw $g $img ($iw-$sR) ($ih-$sB) $sR $sB ($w-$r) ($h-$b) $r $b
  }
  $g.Dispose();$img.Dispose()
  $path=Join-Path $out "Fit_$name.png";$bmp.Save($path,[System.Drawing.Imaging.ImageFormat]::Png);$bmp.Dispose()
  $made+=$path
}
"made $($made.Count)"
if($Preview){
  $pw=2200;$y=10;$bg=New-Object System.Drawing.Bitmap $pw,3200
  $g=[System.Drawing.Graphics]::FromImage($bg);$g.Clear([System.Drawing.Color]::FromArgb(255,96,128,104))
  $x=10;$rowH=0
  foreach($p in $made){$i=[System.Drawing.Image]::FromFile((Resolve-Path $p));$sc=[math]::Min(1,1000/$i.Width)
    $dw=$i.Width*$sc;$dh=$i.Height*$sc;if($x+$dw -gt $pw){$x=10;$y+=$rowH+14;$rowH=0}
    $g.DrawImage($i,[single]$x,[single]$y,[single]$dw,[single]$dh);$x+=$dw+14;$rowH=[math]::Max($rowH,$dh);$i.Dispose()}
  $g.Dispose();$crop=$bg.Clone((New-Object System.Drawing.Rectangle 0,0,$pw,([int]($y+$rowH+10))),$bg.PixelFormat);$crop.Save($Preview);$bg.Dispose()
}
