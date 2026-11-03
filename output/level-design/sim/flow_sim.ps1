<#
  HealingForest flow simulation (camping restaurant)
  - Node/edge graph from output/level-design/2026-11-02_game-designer_level-progression.md section 5
  - All-pairs shortest path (Floyd-Warshall; same result as Dijkstra from every node)
  - Day phases: day farming -> deposit -> prep (menu/market) -> business (event sim) -> close/settle
  - Zone tracking: camp ellipse (center -5,3; inner 9.5x7; outer 11x8.5; leave after 0.4 s outside outer),
    terrace aux rect from day 9, beach x>=6.5, forest x<=-11, trail keeps camera (overview when leaving camp)
  - Fixed seeds. Cases: opt / base / pess. Players: 1 (solo) and 2 (pattern A split / B free)
  Usage:
    powershell -NoProfile -ExecutionPolicy Bypass -File flow_sim.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File flow_sim.ps1 -Variants V0 -AllCasesForVariants
  ASCII only on purpose (PowerShell 5.1 reads BOM-less files as ANSI).
#>
param(
  [string]$OutDir = $PSScriptRoot,
  [int]$Seed = 20261102,
  [double]$Speed = 4.0,
  [string]$Variants = 'V0,V1,V2,V3,V4,V5,V7,V6',
  [switch]$AllCasesForVariants,
  [switch]$Append   # keep rows of variants not re-run in this call (existing results.csv)
)
$ErrorActionPreference = 'Stop'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$INF = 1e9

# ------------------------------------------------------------------ variants
$VariantDefs = @{
  V0 = @{ Name='V0'; Desc='baseline (doc section 5 coords)'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$false; Lanes=$false; SupplyShift=$false; PassHandoff=$false }
  V1 = @{ Name='V1'; Desc='camp tables T1-T3 moved 1.5 m south'; TableShiftZ=-1.5; FarClam=$null; CamTrailKeep=$false; Lanes=$false; SupplyShift=$false; PassHandoff=$false }
  V2 = @{ Name='V2'; Desc='far clam CLAM3 moved to (15.5,-14.5)'; TableShiftZ=0.0; FarClam=@(15.5,-14.5); CamTrailKeep=$false; Lanes=$false; SupplyShift=$false; PassHandoff=$false }
  V3 = @{ Name='V3'; Desc='trail keeps last camera (no overview on camp exit)'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$false; SupplyShift=$false; PassHandoff=$false }
  V4 = @{ Name='V4'; Desc='customer side lanes (west/east) instead of center aisle'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$false; Lanes=$true; SupplyShift=$false; PassHandoff=$false }
  V5 = @{ Name='V5'; Desc='supply shift day>=7: wild 2/2/2 per person, garden 6 s/row'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$false; Lanes=$false; SupplyShift=$true; PassHandoff=$false }
  V6 = @{ Name='V6'; Desc='recommended set V3+V4+V5+V7'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$true; SupplyShift=$true; PassHandoff=$true }
  V7 = @{ Name='V7'; Desc='2P pass handoff: cook puts dish on pass N06, server picks up there'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$false; Lanes=$false; SupplyShift=$false; PassHandoff=$true }
  # user decision 2026-11-02: new baseline = V6; start tables T1+T2; business regrowth 60 s/node, max 2 x players per node
  V8  = @{ Name='V8';  Desc='V6 + 2 start tables (T2 counted +1) + regen timing, resupply only at HERB_C/CLAM3 (old 2-node rule)'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$true; SupplyShift=$true; PassHandoff=$true; Tables2=$true; CountX=$true; RegenTiming=$true; RegenAll=$false; Full=$true }
  V9  = @{ Name='V9';  Desc='V6 + 2 start tables (T2 counted +1) + all wild nodes regrow, nearest-cost resupply (new baseline)'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$true; SupplyShift=$true; PassHandoff=$true; Tables2=$true; CountX=$true; RegenTiming=$true; RegenAll=$true; Full=$true }
  V10 = @{ Name='V10'; Desc='V6 + 2 start tables (both base, no +1) + old 2-node resupply'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$true; SupplyShift=$true; PassHandoff=$true; Tables2=$true; CountX=$false; RegenTiming=$true; RegenAll=$false; Full=$true }
  V11 = @{ Name='V11'; Desc='V6 + 2 start tables (both base, no +1) + all wild nodes regrow, nearest-cost resupply'; TableShiftZ=0.0; FarClam=$null; CamTrailKeep=$true; Lanes=$true; SupplyShift=$true; PassHandoff=$true; Tables2=$true; CountX=$false; RegenTiming=$true; RegenAll=$true; Full=$true }
}

# ------------------------------------------------------------------ graph
function New-BaseNodes {
  return [ordered]@{
    N01=@(-2,1); N02=@(0,6.9); N03=@(-2.2,4.0); N04=@(-5.9,3.9); N05=@(-4.1,3.9); N06=@(-3.2,2.8); N07=@(4.6,3.0)
    N08=@(-7.5,-1.4); N09=@(-2.5,-1.4); N10=@(1.5,1.1); N11=@(2.5,2.9); N12=@(-5.8,-7.2); N13=@(-3.4,-7.2)
    N14=@(-9.6,3.0); N15=@(-9.6,4.2); N16=@(-9.6,5.4); N17=@(-9.6,6.6); N18=@(-8,3); N19=@(-8,6); N20=@(-3,8.0)
    N21=@(-13,1.0); N22=@(-15,-7); N23=@(-15,8); N24=@(10,-5); N25=@(9,6); N26=@(13,-11); N27=@(17,4); N28=@(17,-7)
    N29=@(15,-1); N30=@(18.5,8.8); N31=@(20,8.8); N32=@(22,7.5); N33=@(22,8.5); N34=@(-6.8,-14); N35=@(-3.2,-14); N36=@(-5,-22)
    N37=@(-5,2.0)
    W01=@(-5,-2.5); W02=@(-5,-4.5); W03=@(5,2); W04=@(-14.5,1); W05=@(-5,-11); W06=@(7.5,-4.5); W07=@(16,8); W08=@(-5,7.2); W09=@(-9,1.2)
    W10=@(-8,4.5)
  }
}
$EdgeList = @(
  'N01-N05','N02-N03','N03-N05','N04-N05','N03-N04','N05-N06','N04-N08','N05-W01','N04-W01','W01-N08','W01-N09',
  'N05-N10','N05-N11','N09-N10','N10-N11','W01-W02','W02-N12','W02-N13','N12-N13',
  'N02-W08','W08-N14','W08-N15','W08-N16','W08-N17','N04-W10','W10-N14','W10-N15','W10-N16','W10-N17','N14-N15','N15-N16','N16-N17',
  'N02-N20','W08-N20','N04-N18','N04-N19','N04-W09','W09-N21','W09-W04','N21-W04',
  'N02-W03','N05-W03','N01-W03','N07-W03','N02-N07','W03-N24','W03-N25','W03-W06','W06-N26','W06-N24','W03-N27','W03-N28','W03-N29',
  'W03-W07','W07-N30','N30-N31','W07-N32','W07-N33','N32-N33','N27-W07','N25-N27','N24-N26','N24-N28','N27-N29','N29-N28','N25-W07',
  'W04-N22','W04-N23','N22-N23','W02-W05','W05-N34','W05-N35','N34-N35','W05-N36','N37-N05','N37-N06','N01-N06','N06-W01','N03-N06'
)
$GraphCache = @{}
function Get-Graph($V) {
  $key = "$($V.TableShiftZ)|$($V.FarClam -join ',')"
  if ($GraphCache.ContainsKey($key)) { return $GraphCache[$key] }
  $nodes = New-BaseNodes
  if ($V.TableShiftZ -ne 0) { foreach ($t in 'N08','N09','N10') { $p = $nodes[$t]; $nodes[$t] = @($p[0], ($p[1] + $V.TableShiftZ)) } }
  if ($V.FarClam) { $nodes['N26'] = $V.FarClam }
  $names = @($nodes.Keys); $n = $names.Count
  $idx = @{}; for ($i=0; $i -lt $n; $i++) { $idx[$names[$i]] = $i }
  $X = New-Object double[] $n; $Z = New-Object double[] $n
  for ($i=0; $i -lt $n; $i++) { $X[$i] = $nodes[$names[$i]][0]; $Z[$i] = $nodes[$names[$i]][1] }
  $D = New-Object 'double[,]' $n,$n; $Nx = New-Object 'int[,]' $n,$n
  for ($i=0; $i -lt $n; $i++) { for ($j=0; $j -lt $n; $j++) { if ($i -eq $j) { $D[$i,$j] = 0.0; $Nx[$i,$j] = $j } else { $D[$i,$j] = $INF; $Nx[$i,$j] = -1 } } }
  foreach ($e in $EdgeList) {
    $a,$b = $e.Split('-'); $ia = $idx[$a]; $ib = $idx[$b]
    $dd = [Math]::Sqrt([Math]::Pow($X[$ia]-$X[$ib],2) + [Math]::Pow($Z[$ia]-$Z[$ib],2))
    $D[$ia,$ib] = $dd; $D[$ib,$ia] = $dd; $Nx[$ia,$ib] = $ib; $Nx[$ib,$ia] = $ia
  }
  for ($k=0; $k -lt $n; $k++) { for ($i=0; $i -lt $n; $i++) { $dik = $D[$i,$k]; if ($dik -ge $INF) { continue }
    for ($j=0; $j -lt $n; $j++) { $v = $dik + $D[$k,$j]; if ($v -lt $D[$i,$j]) { $D[$i,$j] = $v; $Nx[$i,$j] = $Nx[$i,$k] } } } }
  $g = @{ Names=$names; Idx=$idx; X=$X; Z=$Z; D=$D; Nx=$Nx }
  $GraphCache[$key] = $g
  return $g
}
function Get-Dist($g, $a, $b) { return $g.D[$g.Idx[$a], $g.Idx[$b]] }
function Get-PathNames($g, $a, $b) {
  $i = $g.Idx[$a]; $j = $g.Idx[$b]; $p = New-Object System.Collections.Generic.List[string]; $p.Add($a)
  while ($i -ne $j) { $i = $g.Nx[$i,$j]; if ($i -lt 0) { throw "no path $a-$b" }; $p.Add($g.Names[$i]) }
  return ,$p
}
function Get-XZ($g, $name) { $i = $g.Idx[$name]; return @($g.X[$i], $g.Z[$i]) }

# ------------------------------------------------------------------ zones
function Test-Camp($x, $z, [bool]$outer, [bool]$terrace) {
  if ($outer) { $a = 11.0; $b = 8.5 } else { $a = 9.5; $b = 7.0 }
  $v = [Math]::Pow(($x + 5) / $a, 2) + [Math]::Pow(($z - 3) / $b, 2)
  if ($v -le 1.0) { return $true }
  if ($terrace) {
    if ($outer) { if ($x -ge -12 -and $x -le 2 -and $z -ge -11.5 -and $z -le -3.5) { return $true } }
    else { if ($x -ge -10.5 -and $x -le 0.5 -and $z -ge -10 -and $z -le -3.5) { return $true } }
  }
  return $false
}

# ------------------------------------------------------------------ workers
function New-Worker($name, $role, $g) {
  $p = Get-XZ $g 'N01'
  return @{ Name=$name; Role=$role; Pos='N01'; T=0.0; Move=0.0; Panel=0.0; Idle=0.0; Dist=0.0
            Segs=(New-Object System.Collections.Generic.List[object]); X=$p[0]; Z=$p[1] }
}
function Add-Seg($w, $t0, $t1, $x0, $z0, $x1, $z1, $kind) { [void]$w.Segs.Add([double[]]@($t0,$t1,$x0,$z0,$x1,$z1,$kind)) }
function Move-To($w, $g, $target) {
  if ($w.Pos -eq $target) { return 0.0 }
  $path = Get-PathNames $g $w.Pos $target; $tot = 0.0
  for ($i=1; $i -lt $path.Count; $i++) {
    $a = Get-XZ $g $path[$i-1]; $b = Get-XZ $g $path[$i]
    $d = [Math]::Sqrt([Math]::Pow($a[0]-$b[0],2) + [Math]::Pow($a[1]-$b[1],2)); $dt = $d / $Speed
    Add-Seg $w $w.T ($w.T + $dt) $a[0] $a[1] $b[0] $b[1] 0
    $w.T += $dt; $tot += $d
  }
  $w.Move += $tot / $Speed; $w.Dist += $tot; $w.Pos = $target
  $p = Get-XZ $g $target; $w.X = $p[0]; $w.Z = $p[1]
  return $tot
}
function Stay($w, $dur, [string]$kind) {
  if ($dur -le 0) { return }
  $k = 1; if ($kind -eq 'idle') { $k = 2 }
  Add-Seg $w $w.T ($w.T + $dur) $w.X $w.Z $w.X $w.Z $k
  $w.T += $dur
  if ($kind -eq 'idle') { $w.Idle += $dur } else { $w.Panel += $dur }
}
function Wait-Until($w, $t) { if ($t -gt $w.T + 1e-9) { Stay $w ($t - $w.T) 'idle' } }

# ------------------------------------------------------------------ case params [hypothesis values]
function Get-Case($c) {
  switch ($c) {
    'opt'  { return @{ Name='opt';  Fish=8.0;  Clam=6.0; Herb=2.0; Cast=4.0; Cook=0.85; Gap=15.0; Menu=20.0; Settle1=20.0; Settle2=30.0; Deposit=5.0;  Trip=-1 } }
    'base' { return @{ Name='base'; Fish=10.0; Clam=8.0; Herb=3.0; Cast=4.5; Cook=1.00; Gap=20.0; Menu=30.0; Settle1=30.0; Settle2=45.0; Deposit=7.5; Trip=0 } }
    'pess' { return @{ Name='pess'; Fish=12.0; Clam=10.0; Herb=4.0; Cast=5.0; Cook=1.20; Gap=25.0; Menu=45.0; Settle1=40.0; Settle2=60.0; Deposit=10.0; Trip=1 } }
  }
}
$PanelOverhead = 0.55   # enter 0.35 + exit 0.2 (17 3.4)

function Get-NodeKind($n) {
  if ($n -match '^N2[123]$') { return 'herb' }
  if ($n -match '^N2[456]$' -or $n -eq 'N29') { return 'clam' }
  if ($n -match '^N2[78]$') { return 'fish' }
  if ($n -match '^N1[4-7]$') { return 'garden' }
  if ($n -match '^N3[01]$') { return 'trap' }
  if ($n -match '^N3[23]$') { return 'cast' }
  if ($n -eq 'N34') { return 'stall' }
  if ($n -eq 'N35') { return 'raccoon' }
  return 'other'
}
function Get-VisitTime($node, $items, $cs, $cfg) {
  $k = Get-NodeKind $node
  switch ($k) {
    'fish'    { return $PanelOverhead + $items * $cs.Fish }
    'clam'    { return $PanelOverhead + $items * $cs.Clam }
    'herb'    { return $PanelOverhead + $items * $cs.Herb }
    'garden'  { return $PanelOverhead + $cfg.GardenRowTime }
    'trap'    { return $PanelOverhead + 4.0 }
    'cast'    { return $PanelOverhead + $items * $cs.Cast }
    'stall'   { return $PanelOverhead + 5.0 }
    'raccoon' { return $PanelOverhead + 5.0 }
  }
  return 0.0
}

# ------------------------------------------------------------------ day configs
$Cust1 = @{1=3;3=4;5=5;7=6;9=7;10=6;12=8;14=8}
$Cust2 = @{1=6;3=7;5=8;7=10;9=10;10=9;12=11;14=11}
function Get-FormulaCust($day, $players, $V) {
  # user decision 2026-11-02: start with T1+T2. customers = 3/person + extra camp table +1 + terrace +2 (rain -1)
  # CountX: T2 counts as an "extra" table (+1). CountY: both start tables are base (no +1). [hypothesis, both computed]
  $camp = 2; if ($day -ge 7) { $camp = 3 }; if ($day -ge 12) { $camp = 4 }
  $base = 2; if ($V.CountX) { $base = 1 }
  $c = 3 * $players + ($camp - $base)
  if ($day -ge 9) { $c += 2 }
  if ($day -eq 10) { $c -= 1 }
  return $c
}
function Get-DayCfg($day, $players, $V, $cs) {
  $m = $players
  $cfg = @{ Day=$day; Players=$players }
  if ($players -eq 1) { $cfg.Customers = $Cust1[$day] } else { $cfg.Customers = $Cust2[$day] }
  if ($V.Tables2) { $cfg.Customers = Get-FormulaCust $day $players $V }
  $t = @('N08'); if ($players -eq 2 -or $day -ge 3 -or $V.Tables2) { $t += 'N09' }
  if ($day -ge 7) { $t += 'N10' }; if ($day -ge 9) { $t += 'N12'; $t += 'N13' }; if ($day -ge 12) { $t += 'N11' }
  $cfg.Tables = $t
  if ($players -eq 1) { if ($day -ge 3) { $cfg.Conc = 2 } else { $cfg.Conc = 1 } }
  else { if ($day -ge 9) { $cfg.Conc = 4 } elseif ($day -ge 3) { $cfg.Conc = 3 } else { $cfg.Conc = 2 } }
  switch ($day) {
    1  { $cfg.Menu = @('fish','soup') }
    3  { $cfg.Menu = @('fish','soup','tea') }
    5  { $cfg.Menu = @('fish','cpsoup','potato') }
    7  { $cfg.Menu = @('fish','soup','potato','shrimp') }
    9  { $cfg.Menu = @('fish','soup','shrimp','rice') }
    10 { $cfg.Menu = @('fish','soup','potato','rice') }
    default { $cfg.Menu = @('fish','soup','shrimp','rice') }
  }
  $cfg.BigPot = ($day -ge 10); if ($day -ge 6) { $cfg.GrillSlots = 2 } else { $cfg.GrillSlots = 1 }
  $cfg.Rain = ($day -eq 10); $cfg.Terrace = ($day -ge 9)
  $cfg.Cat = ($day -ge 12); $cfg.Fest = ($day -eq 14)
  $cfg.Reveal = (@(3,5,7,9,10,12,14) -contains $day)
  $shift = ($V.SupplyShift -and $day -ge 7)
  $w = [ordered]@{}
  if ($shift) { $w['N21']=1*$m; $w['N22']=1*$m; $w['N24']=1*$m; $w['N25']=1*$m; $w['N27']=1*$m; $w['N28']=1*$m }
  else {
    $w['N21']=1*$m; $w['N22']=1*$m; $w['N23']=1*$m; $w['N24']=1*$m; $w['N25']=1*$m; $w['N26']=1*$m
    if ($players -eq 1) { $w['N27']=2; $w['N28']=1 } else { $w['N27']=3; $w['N28']=3 }
  }
  if ($cfg.Rain) { $w['N29'] = 1*$m }
  $cfg.Wild = $w
  $cfg.Garden = @(); $cfg.GardenRowTime = 0.0
  $rowT = 8.0; if ($shift) { $rowT = 6.0 }
  if ($day -eq 3) { $cfg.Garden = @('N14','N15'); $cfg.GardenRowTime = 2.0 }
  elseif ($day -ge 5 -and $day -le 10) { $cfg.Garden = @('N14','N15'); $cfg.GardenRowTime = $rowT }
  elseif ($day -ge 12) { $cfg.Garden = @('N14','N15','N16','N17'); $cfg.GardenRowTime = $rowT }
  $cfg.Traps = @(); if ($day -ge 5) { $cfg.Traps = @('N30') }; if ($day -ge 12) { $cfg.Traps = @('N30','N31') }
  $cfg.DayCasts = 0; if ($day -ge 12) { if ($players -eq 1) { $cfg.DayCasts = 1 } else { $cfg.DayCasts = 2 } }
  $cfg.Market = ($day -ge 7); $cfg.Raccoon = (@(7,14) -contains $day)
  $plan = @()
  switch ($day) {
    3  { $plan = @(@{After=3; Node='N21'; Items=1}) }
    5  { $plan = @(@{After=3; Node='N26'; Items=1}) }
    7  { $plan = @(@{After=4; Node='N21'; Items=1}) }
    9  { $plan = @(@{After=4; Node='N26'; Items=1}) }
    10 { $plan = @(@{After=3; Node='N26'; Items=1}) }
    12 { $plan = @(@{After=4; Node='N32'; Items=1}) }
    14 { $plan = @(@{After=3; Node='N26'; Items=1}, @{After=6; Node='N21'; Items=1}) }
  }
  if ($cs.Trip -lt 0 -and $plan.Count -gt 0) { if ($plan.Count -eq 1) { $plan = @() } else { $plan = @($plan[0..($plan.Count-2)]) } }
  if ($cs.Trip -gt 0) { $plan = @($plan) + @(@{After=2; Node='N21'; Items=1}) }
  $res = @()
  foreach ($p in $plan) {
    $after = $p.After
    if ($players -eq 2) { if ($V.Tables2) { $after = [int][Math]::Round($p.After * (Get-FormulaCust $day 2 $V) / (Get-FormulaCust $day 1 $V)) } else { $after = [int][Math]::Round($p.After * $Cust2[$day] / $Cust1[$day]) } }
    $after = [Math]::Min($after, $cfg.Customers)
    $res += ,@{After=$after; Node=$p.Node; Items=$p.Items}
  }
  $cfg.Resupply = $res
  return $cfg
}

# ------------------------------------------------------------------ route optimiser (nearest neighbour + 2-opt)
function Get-RouteLen($g, $start, $seq, $end) {
  $s = 0.0; $prev = $start
  foreach ($n in $seq) { $s += Get-Dist $g $prev $n; $prev = $n }
  return $s + (Get-Dist $g $prev $end)
}
function Optimize-Route($g, $start, [string[]]$nodes, $end) {
  if ($nodes.Count -le 1) { return ,@($nodes) }
  $left = New-Object System.Collections.Generic.List[string]; foreach ($n in $nodes) { $left.Add($n) }
  $seq = New-Object System.Collections.Generic.List[string]; $cur = $start
  while ($left.Count -gt 0) {
    $best = $null; $bd = $INF
    foreach ($n in $left) { $d = Get-Dist $g $cur $n; if ($d -lt $bd) { $bd = $d; $best = $n } }
    $seq.Add($best); [void]$left.Remove($best); $cur = $best
  }
  $arr = $seq.ToArray(); $improved = $true
  while ($improved) {
    $improved = $false; $bestLen = Get-RouteLen $g $start $arr $end
    for ($i=0; $i -lt $arr.Count - 1; $i++) { for ($j=$i+1; $j -lt $arr.Count; $j++) {
      $cand = @(); if ($i -gt 0) { $cand += $arr[0..($i-1)] }; $rev = $arr[$i..$j]; [array]::Reverse($rev); $cand += $rev
      if ($j -lt $arr.Count - 1) { $cand += $arr[($j+1)..($arr.Count-1)] }
      $l = Get-RouteLen $g $start $cand $end
      if ($l -lt $bestLen - 1e-6) { $arr = [string[]]$cand; $bestLen = $l; $improved = $true }
    } }
  }
  return ,$arr
}

# ------------------------------------------------------------------ farming
function Run-FarmRoute($w, $g, $route, $items, $cs, $cfg, $log) {
  $parts = @()
  foreach ($n in $route) {
    [void](Move-To $w $g $n)
    $vt = Get-VisitTime $n $items[$n] $cs $cfg
    Stay $w $vt 'panel'
    $parts += ('{0}x{1}' -f $n, $items[$n])
  }
  [void](Move-To $w $g 'N02')
  [void]$log.Add(('  {0} farm route: N01 -> {1} -> N02 | dist {2:N1} m, end t={3:N1}s' -f $w.Name, ($parts -join ' -> '), $w.Dist, $w.T))
}
function Get-FarmItems($cfg, $who) {
  # who: 'all' | 'beach' | 'west'
  $it = [ordered]@{}
  foreach ($k in $cfg.Wild.Keys) {
    $kind = Get-NodeKind $k
    if ($who -eq 'all' -or ($who -eq 'beach' -and ($kind -eq 'fish' -or $kind -eq 'clam')) -or ($who -eq 'west' -and $kind -eq 'herb')) { $it[$k] = $cfg.Wild[$k] }
  }
  if ($who -ne 'beach') { foreach ($r in $cfg.Garden) { $it[$r] = 1 } }
  if ($who -ne 'west') { foreach ($t in $cfg.Traps) { $it[$t] = 1 }; if ($cfg.DayCasts -gt 0) { $it['N32'] = $cfg.DayCasts } }
  return $it
}
function Run-FarmGreedy($ws, $g, $items, $cs, $cfg, $log) {
  $routes = @{}; foreach ($w in $ws) { $routes[$w.Name] = @() }
  # 2p "free" pattern: each player repeatedly takes the nearest unclaimed task; wild nodes with qty>=2 are split in halves (one occupant at a time)
  $pool = New-Object System.Collections.Generic.List[object]
  foreach ($k in $items.Keys) {
    $kind = Get-NodeKind $k; $q = $items[$k]
    if (($kind -eq 'fish' -or $kind -eq 'clam' -or $kind -eq 'herb') -and $q -ge 2) {
      $h = [int][Math]::Floor($q / 2); [void]$pool.Add(@{N=$k; Q=$h}); [void]$pool.Add(@{N=$k; Q=($q-$h)})
    } else { [void]$pool.Add(@{N=$k; Q=$q}) }
  }
  $busy = @{}
  while ($pool.Count -gt 0) {
    $w = $ws[0]; if ($ws[1].T -lt $ws[0].T) { $w = $ws[1] }
    $best = $null; $bc = $INF
    foreach ($p in $pool) {
      $arr = $w.T + (Get-Dist $g $w.Pos $p.N) / $Speed
      $st = $arr; if ($busy.ContainsKey($p.N)) { $st = [Math]::Max($arr, $busy[$p.N]) }
      if ($st -lt $bc) { $bc = $st; $best = $p }
    }
    [void]$pool.Remove($best)
    [void](Move-To $w $g $best.N)
    if ($busy.ContainsKey($best.N)) { Wait-Until $w $busy[$best.N] }
    $vt = Get-VisitTime $best.N $best.Q $cs $cfg; Stay $w $vt 'panel'; $busy[$best.N] = $w.T
    $routes[$w.Name] += ('{0}x{1}' -f $best.N, $best.Q)
  }
  foreach ($w in $ws) { [void](Move-To $w $g 'N02'); [void]$log.Add(('  {0} farm (greedy): N01 -> {1} -> N02 | dist {2:N1} m, end t={3:N1}s' -f $w.Name, ($routes[$w.Name] -join ' -> '), $w.Dist, $w.T)) }
}

# ------------------------------------------------------------------ recipes  (St: PREP GRILL POT ASH TEA PASS ; K: A active, P passive, S serve, BATCH)
$StationNode = @{ PREP='N03'; GRILL='N04'; POT='N05'; ASH='N04'; TEA='N05'; PASS='N06' }
$HoldStations = @{ GRILL=$true; ASH=$true }
function Get-Steps($menu) {
  $G = 5.83   # heat 12/s to h~70 (60-85 window reached 5.0-7.08 s after placing)
  switch ($menu) {
    'fish'   { return @(@{K='A';St='PREP';D=5.5}, @{K='A';St='GRILL';D=1.0}, @{K='P';D=$G}, @{K='A';St='GRILL';D=1.0;U=1}, @{K='P';D=$G}, @{K='A';St='GRILL';D=3.0;U=1}, @{K='S'}) }
    'shrimp' { return @(@{K='A';St='PREP';D=2.0}, @{K='A';St='GRILL';D=1.0}, @{K='P';D=$G}, @{K='A';St='GRILL';D=1.0;U=1}, @{K='P';D=$G}, @{K='A';St='GRILL';D=3.0;U=1}, @{K='S'}) }
    'potato' { return @(@{K='A';St='ASH';D=1.0}, @{K='P';D=8.0}, @{K='A';St='ASH';D=1.0;U=1}, @{K='P';D=4.0}, @{K='A';St='ASH';D=1.5;U=1}, @{K='S'}) }
    'rice'   { return @(@{K='A';St='PREP';D=5.5}, @{K='A';St='GRILL';D=3.0}, @{K='A';St='GRILL';D=2.0}, @{K='P';D=4.0}, @{K='A';St='GRILL';D=3.0;U=1}, @{K='P';D=3.0}, @{K='A';St='GRILL';D=1.0;U=1}, @{K='S'}) }
  }
  return @(@{K='BATCH'})   # soup / tea / cpsoup / soup2
}
function Get-BatchDef($menu, $bigPot) {
  $soupN = 3; if ($bigPot) { $soupN = 6 }
  switch ($menu) {
    'soup'   { return @{ Key='soup'; Portions=$soupN; Need=1; Pour=1.7; Cook=@(@{K='A';St='POT';D=2.5}, @{K='A';St='POT';D=13.0}) } }
    'soup2'  { return @{ Key='soup'; Portions=6; Need=2; Pour=2.5; Cook=@(@{K='A';St='POT';D=2.5}, @{K='A';St='POT';D=13.0}) } }
    'tea'    { return @{ Key='tea'; Portions=2; Need=1; Pour=1.0; Cook=@(@{K='A';St='TEA';D=1.0}, @{K='P';D=6.0}, @{K='A';St='TEA';D=1.5;U=1}) } }
    'cpsoup' { return @{ Key='cpsoup'; Portions=2; Need=1; Pour=1.7; Cook=@(@{K='A';St='POT';D=2.5}, @{K='A';St='POT';D=2.0}, @{K='A';St='POT';D=9.0}) } }
  }
}

# ------------------------------------------------------------------ customer paths (for aisle congestion)
function Get-CustPath($g, $V, $table) {
  if ($table -eq 'N37') { return @() }
  $gate = Get-XZ $g 'N36'; $tb = Get-XZ $g $table
  if ($V.Lanes) {
    if (@('N08','N12') -contains $table) { return @($gate, @(-9.5,-12.0), @(-10.0,-5.0), $tb) }
    return @($gate, @(-0.5,-12.0), @(1.0,-4.5), $tb)
  }
  $w05 = Get-XZ $g 'W05'; $w02 = Get-XZ $g 'W02'; $w01 = Get-XZ $g 'W01'
  if (@('N12','N13') -contains $table) { return @($gate, $w05, @(-5.0,-7.2), $tb) }
  if (@('N10','N11') -contains $table) { return @($gate, $w05, $w02, @(0.0,-3.5), $tb) }
  return @($gate, $w05, $w02, $w01, $tb)
}
function Add-PathSegs($list, $pts, $tEnd, $spd, [bool]$reverse, $tStart) {
  if ($pts.Count -lt 2) { return }
  $p = @($pts); if ($reverse) { [array]::Reverse($p) }
  $len = 0.0; for ($i=1; $i -lt $p.Count; $i++) { $len += [Math]::Sqrt([Math]::Pow($p[$i][0]-$p[$i-1][0],2)+[Math]::Pow($p[$i][1]-$p[$i-1][1],2)) }
  if ($reverse) { $t = $tStart } else { $t = $tEnd - $len / $spd }
  for ($i=1; $i -lt $p.Count; $i++) {
    $d = [Math]::Sqrt([Math]::Pow($p[$i][0]-$p[$i-1][0],2)+[Math]::Pow($p[$i][1]-$p[$i-1][1],2)); $dt = $d / $spd
    [void]$list.Add([double[]]@($t, ($t+$dt), $p[$i-1][0], $p[$i-1][1], $p[$i][0], $p[$i][1], 0)); $t += $dt
  }
}

# ------------------------------------------------------------------ outside intervals / camera tracker
function Get-ZoneTrack($segs, $V, $cfg, [double]$dt) {
  $inCamp = $true; $outT = 0.0; $cam = 'CAMP'; $switches = 0; $list = New-Object System.Collections.Generic.List[string]
  $outs = New-Object System.Collections.Generic.List[object]; $curOut = $null
  foreach ($s in $segs) {
    $t0 = $s[0]; $t1 = $s[1]; if ($t1 -le $t0) { continue }
    $n = [Math]::Max(1, [int][Math]::Ceiling(($t1 - $t0) / $dt)); $h = ($t1 - $t0) / $n
    for ($i=1; $i -le $n; $i++) {
      $f = $i / $n; $x = $s[2] + ($s[4]-$s[2])*$f; $z = $s[3] + ($s[5]-$s[3])*$f; $t = $t0 + $h*$i
      if ($inCamp) {
        if (-not (Test-Camp $x $z $true $cfg.Terrace)) { $outT += $h; if ($outT -ge 0.4) { $inCamp = $false; $curOut = @(($t - $outT), $t) } } else { $outT = 0.0 }
      } else {
        if (Test-Camp $x $z $false $cfg.Terrace) { $inCamp = $true; $outT = 0.0; $curOut[1] = $t; [void]$outs.Add($curOut); $curOut = $null }
      }
      if ($inCamp) { $nc = 'CAMP' } elseif ($x -ge 6.5) { $nc = 'BEACH' } elseif ($x -le -11) { $nc = 'FOREST' }
      else { if ($V.CamTrailKeep) { $nc = $cam } elseif ($cam -eq 'CAMP') { $nc = 'OVERVIEW' } else { $nc = $cam } }
      if ($nc -ne $cam) { $switches++; [void]$list.Add(('{0}>{1}@{2:N0}' -f $cam, $nc, $t)); $cam = $nc }
    }
  }
  if ($curOut) { $curOut[1] = $segs[$segs.Count-1][1]; [void]$outs.Add($curOut) }
  return @{ Switches=$switches; List=$list; Outs=$outs }
}
function Get-Overlap($a0,$a1,$b0,$b1) { return [Math]::Max(0.0, [Math]::Min($a1,$b1) - [Math]::Max($a0,$b0)) }

# ------------------------------------------------------------------ position sampler
function Get-Sampler($segs) { return @{ S=$segs; I=0 } }
function Get-PosAt($smp, $t) {
  $s = $smp.S; if ($s.Count -eq 0) { return $null }
  while ($smp.I -lt $s.Count - 1 -and $s[$smp.I][1] -lt $t) { $smp.I++ }
  $q = $s[$smp.I]; if ($t -lt $q[0] -or $t -gt $q[1]) { return $null }
  $f = 0.0; if ($q[1] -gt $q[0]) { $f = ($t - $q[0]) / ($q[1] - $q[0]) }
  return @(($q[2] + ($q[4]-$q[2])*$f), ($q[3] + ($q[5]-$q[3])*$f))
}

# ------------------------------------------------------------------ business simulation (shared state in $script:B*)
function Add-Handoff($list) {
  # V7: cook puts the finished dish on the pass counter (N06); server picks it up there (2P only)
  if ($script:BV.PassHandoff -and $script:BCfg.Players -eq 2) { [void]$list.Add(@{K='A'; St='PASS'; D=0.5; Tag='handoff'}) }
}
function New-Order($menu, $table, $seated, $pat, $isFest, $custIdx) {
  $st = $script:BS; $st.OrderSeq++
  $steps = New-Object System.Collections.Generic.List[object]
  if (-not $isFest) { [void]$steps.Add(@{K='A';St='PASS';D=2.0;Tag='take'}) }
  $fi = $true; foreach ($s in (Get-Steps $menu)) { $sc = $s.Clone(); if ($fi -and $sc.K -eq 'A') { $sc.First = 1; $fi = $false }; if ($sc.K -eq 'S') { Add-Handoff $steps }; [void]$steps.Add($sc) }
  $o = @{ Id=$st.OrderSeq; Menu=$menu; Table=$table; Seated=$seated; Pat=$pat; Steps=$steps; Idx=0; ReadyAt=$seated; Lock=0.0; Served=$null
          Fest=$isFest; Cust=$custIdx; Blocked=$null; Pick='N04'; Batch=$null; Need=1 }
  [void]$script:BOrders.Add($o); return $o
}
function Resolve-Order($o) {
  while ($o.Idx -lt $o.Steps.Count) {
    $s = $o.Steps[$o.Idx]
    if ($s.K -eq 'BATCH') {
      $bd = Get-BatchDef $o.Menu $script:BCfg.BigPot; $o.Need = $bd.Need
      $b = $null; foreach ($x in $script:BBatches) { if ($x.Key -eq $bd.Key -and ($x.Portions - $x.Assigned) -ge $bd.Need) { $b = $x; break } }
      $o.Steps.RemoveAt($o.Idx)
      $ins = New-Object System.Collections.Generic.List[object]
      if ($null -eq $b) {
        $b = @{ Key=$bd.Key; Portions=$bd.Portions; Assigned=0; Done=$false; DoneAt=$INF }; [void]$script:BBatches.Add($b)
        $ci = 0; foreach ($c in $bd.Cook) { $cc = $c.Clone(); $ci++; if ($ci -eq 1) { $cc.First = 1 }; if ($ci -eq $bd.Cook.Count) { $cc.EndBatch = $b }; [void]$ins.Add($cc) }
      } else { [void]$ins.Add(@{K='WAITB'; B=$b}) }
      $b.Assigned += $bd.Need; $o.Batch = $b
      $stn = 'POT'; if ($bd.Key -eq 'tea') { $stn = 'TEA' }
      [void]$ins.Add(@{K='A'; St=$stn; D=$bd.Pour; Tag='pour'}); Add-Handoff $ins; [void]$ins.Add(@{K='S'})
      $o.Steps.InsertRange($o.Idx, $ins); continue
    }
    if ($s.K -eq 'WAITB') { if ($s.B.Done) { $o.ReadyAt = [Math]::Max($o.ReadyAt, $s.B.DoneAt); $o.Idx++; continue } else { return } }
    if ($s.K -eq 'P') { $o.ReadyAt += $s.D; $o.Idx++; continue }
    return
  }
}
function Get-ActiveCount { $c = 0; foreach ($o in $script:BOrders) { if (-not $o.Fest -and $null -eq $o.Served) { $c++ } }; return $c }
function Apply-Pause($t) {
  foreach ($p in $script:BPauses) { if ($t -ge $p[0] -and $t -lt $p[1]) { $t = $p[1] + ($t - $p[0]) } }
  return $t
}
function Process-Arrivals($t) {
  $st = $script:BS; $cfg = $script:BCfg
  while ($st.Arr -lt $script:BArr.Count) {
    $c = $script:BArr[$st.Arr]
    $free = @(); foreach ($tb in $cfg.Tables) { if ($script:BSeat[$tb] -le $t) { $free += $tb } }
    if ($c.Kind -eq 'cat') { if ($free -notcontains 'N13') { return }; $tb = 'N13' }
    else {
      if ((Get-ActiveCount) -ge $cfg.Conc) { return }
      $free2 = @($free | Where-Object { $_ -ne 'N13' -or -not $cfg.Cat }); if ($free2.Count -eq 0) { $free2 = $free }
      if ($free2.Count -eq 0) { return }
      $tb = $free2[[int][Math]::Floor($c.R * $free2.Count)]
    }
    $ta = [Math]::Max($st.NextCand, $st.ConcFree)
    $ta = [Math]::Max($ta, $script:BSeat[$tb])
    $ta = Apply-Pause $ta
    if ($ta -gt $t) { $st.NextCand = [Math]::Max($st.NextCand, $ta); return }
    $script:BSeat[$tb] = $INF
    $n = 1; if ($c.Kind -eq 'cat') { $n = 3 }
    for ($k=0; $k -lt $n; $k++) { $o = New-Order $c.Menu $tb $ta $c.Pat $false $st.Arr; if ($k -gt 0) { $o.Steps.RemoveAt(0) } }
    Add-PathSegs $script:BCustSegs (Get-CustPath $script:BG $script:BV $tb) $ta 2.0 $false 0
    $st.Arr++; $st.NextCand = $ta + $c.Gap
  }
}
function Get-SlotFor($o, $stn) {
  $arr = $script:BSlots[$stn]
  if ($HoldStations[$stn]) {
    foreach ($s in $arr) { if ($s.Owner -eq $o.Id) { return $s } }
    foreach ($s in $arr) { if ($null -eq $s.Owner) { return $s } }
    return $null
  }
  $best = $arr[0]; foreach ($s in $arr) { if ($s.Busy -lt $best.Busy) { $best = $s } }
  return $best
}
function Test-Allowed($w, $kind, $tag) {
  if ($script:BPattern -ne 'A') { return $true }
  if ($script:BV.PassHandoff) {
    if ($w.Role -eq 'cook') { return ($kind -eq 'A' -and $tag -ne 'take') }
    return ($kind -eq 'S' -or $tag -eq 'take')
  }
  if ($w.Role -eq 'cook') { return ($kind -eq 'A' -and $tag -ne 'take' -and $tag -ne 'pour') }
  return ($kind -eq 'S' -or $tag -eq 'take' -or $tag -eq 'pour')
}

function Get-RegenReady($node, $cfg, $tStart) {
  # wild nodes are emptied by day farming; during business each node regrows 1 per 60 s, max 2 x players per business (12 4)
  $k = 1 + [int]$script:BTaken[$node]
  if ($k -gt 2 * $cfg.Players) { return $INF }
  return $tStart + 60.0 * $k
}
function Get-TripEstimate($g, $from, $node, $cfg, $V, $cs, $tNow, $tStart, [bool]$solo) {
  $segs = New-Object System.Collections.Generic.List[object]; $t = $tNow; $trav = 0.0
  foreach ($leg in @(@($from, $node), @($node, 'N02'))) {
    $path = Get-PathNames $g $leg[0] $leg[1]
    for ($i=1; $i -lt $path.Count; $i++) {
      $a = Get-XZ $g $path[$i-1]; $b = Get-XZ $g $path[$i]
      $dt = [Math]::Sqrt([Math]::Pow($a[0]-$b[0],2)+[Math]::Pow($a[1]-$b[1],2)) / $Speed
      [void]$segs.Add([double[]]@($t, ($t+$dt), $a[0], $a[1], $b[0], $b[1], 0)); $t += $dt; $trav += $dt
    }
    if ($leg[1] -eq $node) {
      $wait = 0.0; if ((Get-NodeKind $node) -ne 'cast') { $wait = [Math]::Max(0.0, (Get-RegenReady $node $cfg $tStart) - $t) }
      if ($wait -ge $INF / 2) { return @{ Cost=$INF; Travel=$trav; Out=0; Wait=$wait } }
      $st = $wait + (Get-VisitTime $node 1 $cs $cfg); $p = Get-XZ $g $node
      [void]$segs.Add([double[]]@($t, ($t+$st), $p[0], $p[1], $p[0], $p[1], 1)); $t += $st
    }
  }
  $out = 0.0; if ($solo) { $zt = Get-ZoneTrack $segs $V $cfg 0.1; foreach ($o in $zt.Outs) { $out += $o[1] - $o[0] } }
  return @{ Cost=(($t - $tNow) + $out); Travel=$trav; Out=$out; Wait=0 }
}
function Select-ResupplyNode($w, $g, $r, $cfg, $V, $cs, $tStart) {
  # material of the planned trip; RegenAll = every wild node of that material regrows (user decision 2026-11-02)
  $kind = Get-NodeKind $r.Plan
  if (-not $V.RegenAll) { return @{ Node=$r.Plan; Desc='fixed' } }
  $c = @()
  switch ($kind) {
    'herb' { $c = @('N21','N22','N23') }
    'clam' { $c = @('N24','N25','N26'); if ($cfg.Rain) { $c += 'N29' } }
    'cast' { $c = @('N27','N28','N32') }
    'fish' { $c = @('N27','N28') }
  }
  $best = $null; $bc = $INF; $desc = @()
  foreach ($n in $c) {
    $e = Get-TripEstimate $g $w.Pos $n $cfg $V $cs $w.T $tStart ($cfg.Players -eq 1)
    $desc += ('{0}:{1:N1}' -f $n, $e.Cost)
    if ($e.Cost -lt $bc) { $bc = $e.Cost; $best = $n }
  }
  if ($null -eq $best) { $best = $r.Plan }
  return @{ Node=$best; Desc=($desc -join ' ') }
}
function Run-Business($ws, $g, $V, $cfg, $cs, $pattern, $tStart, $log, $seedBase) {
  $rng = New-Object System.Random($seedBase)
  $script:BG = $g; $script:BV = $V; $script:BCfg = $cfg; $script:BPattern = $pattern
  $catAt = -1; if ($cfg.Cat) { $catAt = 3 }
  $nSingles = $cfg.Customers; if ($cfg.Cat) { $nSingles -= 3 }
  $arrivals = New-Object System.Collections.Generic.List[object]
  for ($i=0; $i -lt $nSingles; $i++) { [void]$arrivals.Add(@{Kind='single'; Menu=$cfg.Menu[$rng.Next($cfg.Menu.Count)]; R=$rng.NextDouble(); Gap=($cs.Gap * (0.8 + 0.4*$rng.NextDouble())); Pat=120.0 }) }
  if ($cfg.Cat) {
    $catMenu = $cfg.Menu[0]; if ($cfg.Menu -contains 'soup') { $catMenu = 'soup' }
    $catObj = @{Kind='cat'; Menu=$catMenu; R=0; Gap=($cs.Gap * (0.8 + 0.4*$rng.NextDouble())); Pat=150.0}
    if ($catAt -ge $arrivals.Count) { [void]$arrivals.Add($catObj) } else { $arrivals.Insert($catAt, $catObj) }
  }
  $script:BArr = $arrivals
  $script:BOrders = New-Object System.Collections.Generic.List[object]
  $script:BSeat = @{}; foreach ($t in $cfg.Tables) { $script:BSeat[$t] = $tStart }
  $script:BSlots = @{}
  foreach ($stn in 'PREP','GRILL','POT','ASH','TEA','PASS') {
    $n = 1; if ($stn -eq 'GRILL') { $n = $cfg.GrillSlots } elseif ($stn -eq 'ASH' -or $stn -eq 'PASS') { $n = 2 }
    $arr = @(); for ($i=0; $i -lt $n; $i++) { $arr += ,@{Owner=$null; Busy=0.0} }; $script:BSlots[$stn] = $arr
  }
  $script:BBatches = New-Object System.Collections.Generic.List[object]
  $res = @(); foreach ($r in $cfg.Resupply) { $res += ,@{After=$r.After; Node=$r.Node; Plan=$r.Node; Cands=""; RegenWait=0.0; Items=$r.Items; State='wait'; Order=$null; Start=0.0; End=0.0; Travel=0.0; Harvest=0.0; Who=''; Out=0.0; PartnerIdle=0.0; Dist=0.0 } }
  $script:BPauses = New-Object System.Collections.Generic.List[object]
  $script:BCustSegs = New-Object System.Collections.Generic.List[object]
  $serveD = New-Object System.Collections.Generic.List[double]
  $script:BTaken = @{}
  $script:BS = @{ NextCand=($tStart + 3.0); Arr=0; ConcFree=$tStart; Overcook=0; OrderSeq=0 }
  $state = $script:BS
  if ($cfg.Fest) { for ($i=0; $i -lt 3; $i++) { [void](New-Order 'soup2' 'N37' $tStart 300.0 $true -1) } }

  $iter = 0
  while ($true) {
    $iter++; if ($iter -gt 30000) { throw "business loop guard day $($cfg.Day)" }
    $allServed = $true; foreach ($o in $script:BOrders) { if ($null -eq $o.Served) { $allServed = $false; break } }
    $resPending = $false; foreach ($r in $res) { if ($r.State -eq 'ready') { $resPending = $true } }
    if ($state.Arr -ge $arrivals.Count -and $allServed -and -not $resPending) { break }
    $w = $ws[0]; if ($ws.Count -gt 1 -and $ws[1].T -lt $ws[0].T) { $w = $ws[1] }
    $t = $w.T
    Process-Arrivals $t
    foreach ($o in $script:BOrders) { if ($null -eq $o.Served) { Resolve-Order $o } }
    $best = $null; $bestKey = $INF
    foreach ($o in $script:BOrders) {
      if ($null -ne $o.Served -or $o.Lock -gt $t + 1e-9 -or $o.Idx -ge $o.Steps.Count) { continue }
      if ($o.ReadyAt -gt $t + 1e-9) { continue }
      $s = $o.Steps[$o.Idx]
      if ($s.K -eq 'WAITB') { continue }
      if ($null -ne $o.Blocked -and $o.Blocked.State -ne 'done' -and $s.Tag -ne 'take') { continue }
      if (-not (Test-Allowed $w $s.K $s.Tag)) { continue }
      if ($s.K -eq 'A') {
        $slot = Get-SlotFor $o $s.St; if ($null -eq $slot) { continue }
        if (-not $HoldStations[$s.St] -and $slot.Busy -gt $t + 1e-9) { continue }
        $node = $StationNode[$s.St]
        if ($s.U) { $prio = 0 } elseif ($s.Tag -eq 'pour') { $prio = 1 } elseif ($s.Tag -eq 'take') { $prio = 2 } else { $prio = 4 }
      } else { $node = $o.Pick; $prio = 1 }
      $key = $prio * 100000 + ($o.Seated - $tStart) * 10 + (Get-Dist $g $w.Pos $node) / 100.0
      if ($key -lt $bestKey) { $best = @{O=$o; S=$s}; $bestKey = $key }
    }
    foreach ($r in $res) {
      if ($r.State -ne 'ready') { continue }
      if ($pattern -eq 'A' -and $w.Role -ne 'server') { continue }
      $key = 3 * 100000 + (Get-Dist $g $w.Pos $r.Node) / 100.0
      if ($key -lt $bestKey) { $best = @{R=$r}; $bestKey = $key }
    }
    if ($null -eq $best) {
      $nx = $INF
      if ($state.Arr -lt $arrivals.Count -and $state.NextCand -gt $t) { $nx = [Math]::Min($nx, $state.NextCand) }
      foreach ($k in $script:BSeat.Keys) { $sv = $script:BSeat[$k]; if ($sv -gt $t -and $sv -lt $INF) { $nx = [Math]::Min($nx, $sv) } }
      foreach ($o in $script:BOrders) { if ($null -eq $o.Served) { if ($o.ReadyAt -gt $t) { $nx = [Math]::Min($nx, $o.ReadyAt) }; if ($o.Lock -gt $t) { $nx = [Math]::Min($nx, $o.Lock) } } }
      foreach ($x in $ws) { if ($x.T -gt $t + 1e-9) { $nx = [Math]::Min($nx, $x.T) } }
      foreach ($stn in $script:BSlots.Keys) { foreach ($s in $script:BSlots[$stn]) { if ($s.Busy -gt $t) { $nx = [Math]::Min($nx, $s.Busy) } } }
      if ($nx -ge $INF) { $nx = $t + 0.5 }
      if ($nx -lt $t + 0.01) { $nx = $t + 0.01 }
      Wait-Until $w $nx; continue
    }
    if ($best.R) {
      $r = $best.R; $r.State = 'taken'; $r.Who = $w.Name; $r.Start = $w.T; $segStart = $w.Segs.Count; $m0 = $w.Move
      if ($V.RegenTiming) { $sel = Select-ResupplyNode $w $g $r $cfg $V $cs $tStart; $r.Node = $sel.Node; $r.Cands = $sel.Desc }
      $d1 = Move-To $w $g $r.Node
      if ($V.RegenTiming -and (Get-NodeKind $r.Node) -ne 'cast') {
        $rt = Get-RegenReady $r.Node $cfg $tStart; if ($rt -lt $INF) { $r.RegenWait = [Math]::Max(0.0, $rt - $w.T); Wait-Until $w $rt }; $script:BTaken[$r.Node] = 1 + [int]$script:BTaken[$r.Node]
      }
      $ht = Get-VisitTime $r.Node $r.Items $cs $cfg; Stay $w $ht 'panel'
      $d2 = Move-To $w $g 'N02'; Stay $w 3.0 'panel'
      $r.End = $w.T; $r.Travel = $w.Move - $m0; $r.Harvest = $ht; $r.Dist = $d1 + $d2; $r.State = 'done'
      if ($r.Order) { $r.Order.ReadyAt = [Math]::Max($r.Order.ReadyAt, $r.End) }
      $sub = New-Object System.Collections.Generic.List[object]; for ($i=$segStart; $i -lt $w.Segs.Count; $i++) { [void]$sub.Add($w.Segs[$i]) }
      $zt = Get-ZoneTrack $sub $V $cfg 0.1
      foreach ($p in $zt.Outs) { $r.Out += ($p[1] - $p[0]); if ($cfg.Players -eq 1) { [void]$script:BPauses.Add(@($p[0], $p[1])) } }
      continue
    }
    $o = $best.O; $s = $best.S
    if ($s.K -eq 'A') {
      $node = $StationNode[$s.St]; [void](Move-To $w $g $node)
      $slot = Get-SlotFor $o $s.St
      $start = [Math]::Max($w.T, $o.ReadyAt)
      if (-not $HoldStations[$s.St]) { $start = [Math]::Max($start, $slot.Busy) }
      Wait-Until $w $start
      if ($s.U -and $s.St -eq 'GRILL' -and ($start - $o.ReadyAt) -gt 1.25) { $state.Overcook++ }
      $dur = $s.D; if ($s.Tag -ne 'take' -and $s.Tag -ne 'handoff') { $dur = $s.D * $cs.Cook + $PanelOverhead }; if ($s.First) { $dur += 1.0 }   # panel enter/exit + ingredient select (12 5.1 step 3)
      Stay $w $dur 'panel'
      if ($HoldStations[$s.St]) { $slot.Owner = $o.Id } else { $slot.Busy = $w.T }
      $o.Idx++; $o.ReadyAt = $w.T; $o.Lock = $w.T; $o.Pick = $node
      if ($s.EndBatch) { $s.EndBatch.Done = $true; $s.EndBatch.DoneAt = $w.T }
      if ($HoldStations[$s.St]) {
        $j = $o.Idx; while ($j -lt $o.Steps.Count -and $o.Steps[$j].K -eq 'P') { $j++ }
        if ($j -ge $o.Steps.Count -or $o.Steps[$j].St -ne $s.St) { $slot.Owner = $null; $slot.Busy = $w.T }
      }
      if ($s.Tag -eq 'take') {
        $k = $o.Cust + 1
        foreach ($r in $res) { if ($r.State -eq 'wait' -and $r.After -eq $k) { $r.State = 'ready'; $r.Order = $o; $o.Blocked = $r } }
      }
      Resolve-Order $o
    } else {
      [void](Move-To $w $g $o.Pick)
      [void](Move-To $w $g $o.Table)
      $serveD.Add((Get-Dist $g $o.Pick $o.Table))
      Stay $w 1.5 'panel'
      $o.Served = $w.T; $o.Idx++
      if (-not $o.Fest) {
        $before = (Get-ActiveCount) + 1
        if ($before -ge $cfg.Conc) { $state.ConcFree = $w.T }
        $last = $true; foreach ($x in $script:BOrders) { if ($x.Table -eq $o.Table -and $x.Cust -eq $o.Cust -and $null -eq $x.Served) { $last = $false } }
        if ($last) { $script:BSeat[$o.Table] = $w.T + 15.0; Add-PathSegs $script:BCustSegs (Get-CustPath $g $V $o.Table) 0 2.0 $true ($w.T + 15.0) }
      }
    }
  }
  $bEnd = 0.0; foreach ($o in $script:BOrders) { if ($o.Served -gt $bEnd) { $bEnd = $o.Served } }
  foreach ($x in $ws) { if ($x.T -gt $bEnd) { $bEnd = $x.T } }
  foreach ($x in $ws) { Wait-Until $x $bEnd }
  $waits = @(); $timeouts = 0
  foreach ($o in $script:BOrders) { if (-not $o.Fest) { $wt = $o.Served - $o.Seated; $waits += $wt; if ($wt -gt $o.Pat) { $timeouts++ } } }
  foreach ($r in $res) {
    if ($cfg.Players -eq 2 -and $r.State -eq 'done') {
      foreach ($x in $ws) { if ($x.Name -ne $r.Who) { foreach ($sg in $x.Segs) { if ($sg[6] -eq 2) { $r.PartnerIdle += Get-Overlap $sg[0] $sg[1] $r.Start $r.End } } } }
    }
  }
  $pauseTot = 0.0; foreach ($p in $script:BPauses) { $pauseTot += ($p[1] - $p[0]) }
  foreach ($o in $script:BOrders) {
    $tag = ''; if ($o.Fest) { $tag = ' (festival)' }
    [void]$log.Add(('    order#{0,-2} {1,-6} @{2} seated +{3,6:N1} served +{4,6:N1} wait {5,5:N1} serve-from {6}{7}' -f $o.Id, $o.Menu, $o.Table, ($o.Seated - $tStart), ($o.Served - $tStart), ($o.Served - $o.Seated), $o.Pick, $tag))
  }
  foreach ($r in $res) { [void]$log.Add(('    resupply after cust#{0} -> {1} by {2}: start +{3:N1} end +{4:N1} (trip {5:N1}s = travel {6:N1} + harvest {7:N1} + deposit 3), outside camp {8:N1}s, partner idle {9:N1}s, plan {10} regen-wait {11:N1}s cands [{12}]' -f $r.After, $r.Node, $r.Who, ($r.Start - $tStart), ($r.End - $tStart), ($r.End-$r.Start), $r.Travel, $r.Harvest, $r.Out, $r.PartnerIdle, $r.Plan, $r.RegenWait, $r.Cands)) }
  return @{ End=$bEnd; Waits=$waits; Timeouts=$timeouts; ServeD=$serveD; Res=$res; Pause=$pauseTot; CustSegs=$script:BCustSegs; Overcook=$state.Overcook }
}

# ------------------------------------------------------------------ crossing / congestion
function Count-Episodes([bool[]]$flags, [double]$dt) {
  $ep = 0; $gap = 999.0; $on = $false
  foreach ($f in $flags) { if ($f) { if (-not $on -and $gap -ge 1.0) { $ep++ }; $on = $true; $gap = 0.0 } else { $on = $false; $gap += $dt } }
  return $ep
}
function Get-Crossings($w1, $w2, $tEnd) {
  $dt = 0.25; $n = [int]($tEnd / $dt)
  $a = Get-Sampler $w1.Segs; $b = Get-Sampler $w2.Segs
  $fW = New-Object bool[] $n; $fK = New-Object bool[] $n; $fN = New-Object bool[] $n
  for ($i=0; $i -lt $n; $i++) {
    $t = $i * $dt; $p = Get-PosAt $a $t; $q = Get-PosAt $b $t
    if ($null -eq $p -or $null -eq $q) { continue }
    $dp = [Math]::Sqrt([Math]::Pow($p[0]+5,2)+[Math]::Pow($p[1]+2.5,2)); $dq = [Math]::Sqrt([Math]::Pow($q[0]+5,2)+[Math]::Pow($q[1]+2.5,2))
    $fW[$i] = ($dp -le 1.5 -and $dq -le 1.5)
    $kp = ($p[0] -ge -6.6 -and $p[0] -le -3.4 -and $p[1] -ge 3.0 -and $p[1] -le 4.8); $kq = ($q[0] -ge -6.6 -and $q[0] -le -3.4 -and $q[1] -ge 3.0 -and $q[1] -le 4.8)
    $fK[$i] = ($kp -and $kq)
    $dd = [Math]::Sqrt([Math]::Pow($p[0]-$q[0],2)+[Math]::Pow($p[1]-$q[1],2))
    $fN[$i] = ($dd -le 1.0)
  }
  return @{ W01=(Count-Episodes $fW $dt); KLINE=(Count-Episodes $fK $dt); NEAR=(Count-Episodes $fN $dt) }
}
function Get-AisleConflicts($ws, $custSegs, $t0, $t1) {
  if ($custSegs.Count -eq 0) { return 0 }
  $dt = 0.25; $n = [int](($t1 - $t0) / $dt); $total = 0
  $cs = @($custSegs | Sort-Object { $_[0] })
  foreach ($w in $ws) {
    $smp = Get-Sampler $w.Segs; $flags = New-Object bool[] ([Math]::Max(1,$n))
    for ($i=0; $i -lt $n; $i++) {
      $t = $t0 + $i * $dt; $p = Get-PosAt $smp $t; if ($null -eq $p) { continue }
      if (-not ($p[0] -ge -6.2 -and $p[0] -le -3.8 -and $p[1] -ge -10 -and $p[1] -le -2.0)) { continue }
      foreach ($c in $cs) {
        if ($c[0] -gt $t) { break }; if ($c[1] -lt $t) { continue }
        $f = 0.0; if ($c[1] -gt $c[0]) { $f = ($t - $c[0]) / ($c[1] - $c[0]) }
        $cx = $c[2] + ($c[4]-$c[2])*$f; $cz = $c[3] + ($c[5]-$c[3])*$f
        if ($cx -ge -6.2 -and $cx -le -3.8 -and $cz -ge -10 -and $cz -le -2.0) {
          if ([Math]::Sqrt([Math]::Pow($cx-$p[0],2)+[Math]::Pow($cz-$p[1],2)) -le 1.5) { $flags[$i] = $true; break }
        }
      }
    }
    $total += Count-Episodes $flags $dt
  }
  return $total
}

# ------------------------------------------------------------------ one day
function Run-Day($day, $players, $pattern, $caseName, $V, $log) {
  $g = Get-Graph $V; $cs = Get-Case $caseName; $cfg = Get-DayCfg $day $players $V $cs
  $caseIdx = @{opt=1;base=2;pess=3}[$caseName]
  $seedBase = $Seed + $day * 100 + $players * 10 + $caseIdx
  [void]$log.Add(''); [void]$log.Add(('=== {0} day{1} {2}P pattern={3} case={4}' -f $V.Name, $day, $players, $pattern, $caseName))
  if ($players -eq 1) { $ws = @(New-Worker 'P1' 'solo' $g) } else { $ws = @((New-Worker 'P1' 'cook' $g), (New-Worker 'P2' 'server' $g)) }
  $t0 = 2.8; if ($cfg.Reveal) { $t0 += 1.2 }
  foreach ($w in $ws) { Stay $w $t0 'idle' }
  $extra = @{ Garden=0.0; Pier=0.0; Market=0.0 }
  if ($players -eq 1) {
    $items = Get-FarmItems $cfg 'all'
    $route = Optimize-Route $g 'N01' ([string[]]@($items.Keys)) 'N02'
    Run-FarmRoute $ws[0] $g $route $items $cs $cfg $log
    $full = Get-RouteLen $g 'N01' $route 'N02'
    $noG = @($items.Keys | Where-Object { (Get-NodeKind $_) -ne 'garden' }); if ($noG.Count -lt $items.Count) { $r2 = Optimize-Route $g 'N01' ([string[]]$noG) 'N02'; $extra.Garden = $full - (Get-RouteLen $g 'N01' $r2 'N02') }
    $noP = @($items.Keys | Where-Object { @('trap','cast') -notcontains (Get-NodeKind $_) }); if ($noP.Count -lt $items.Count) { $r3 = Optimize-Route $g 'N01' ([string[]]$noP) 'N02'; $extra.Pier = $full - (Get-RouteLen $g 'N01' $r3 'N02') }
  } elseif ($pattern -eq 'A') {
    $iA = Get-FarmItems $cfg 'beach'; $iB = Get-FarmItems $cfg 'west'
    $rA = Optimize-Route $g 'N01' ([string[]]@($iA.Keys)) 'N02'; $rB = Optimize-Route $g 'N01' ([string[]]@($iB.Keys)) 'N02'
    Run-FarmRoute $ws[0] $g $rA $iA $cs $cfg $log; Run-FarmRoute $ws[1] $g $rB $iB $cs $cfg $log
  } else {
    $items = Get-FarmItems $cfg 'all'; Run-FarmGreedy $ws $g $items $cs $cfg $log
  }
  $farmEnd = 0.0; foreach ($w in $ws) { if ($w.T -gt $farmEnd) { $farmEnd = $w.T } }
  $farmDur = $farmEnd - $t0
  $farmDist = 0.0; foreach ($w in $ws) { $farmDist += $w.Dist }; $farmDist /= $players
  foreach ($w in $ws) { Wait-Until $w $farmEnd; Stay $w $cs.Deposit 'panel' }
  $prepStart = $ws[0].T
  $owner = $ws[0]; $m0 = $owner.Dist
  if ($cfg.Market) {
    [void](Move-To $owner $g 'N34'); Stay $owner (Get-VisitTime 'N34' 1 $cs $cfg) 'panel'
    if ($cfg.Raccoon) { [void](Move-To $owner $g 'N35'); Stay $owner (Get-VisitTime 'N35' 1 $cs $cfg) 'panel' }
  }
  [void](Move-To $owner $g 'N07'); Stay $owner $cs.Menu 'panel'
  if ($cfg.Market) { $extra.Market = ($owner.Dist - $m0) - (Get-Dist $g 'N02' 'N07') }
  if ($players -eq 2) { $p2 = $ws[1]; [void](Move-To $p2 $g 'N07'); Stay $p2 15.0 'panel'; $pe = [Math]::Max($owner.T, $p2.T); Wait-Until $owner $pe; Wait-Until $p2 $pe }
  $openCine = 1.5; if ($day -eq 1) { $openCine = 2.5 }
  foreach ($w in $ws) { Stay $w $openCine 'idle' }
  $prepDur = $ws[0].T - $prepStart
  $bStart = $ws[0].T
  [void]$log.Add(('  business start t={0:N1}s customers={1} tables={2} conc={3} menu={4}' -f $bStart, $cfg.Customers, ($cfg.Tables -join ','), $cfg.Conc, ($cfg.Menu -join ',')))
  $B = Run-Business $ws $g $V $cfg $cs $pattern $bStart $log $seedBase
  $bDur = $B.End - $bStart
  foreach ($w in $ws) { Stay $w 2.0 'idle' }
  $endingDur = 0.0
  if ($cfg.Fest) {
    $e0 = $ws[0].T; foreach ($w in $ws) { [void](Move-To $w $g 'N37'); Stay $w 3.0 'panel' }
    $e1 = 0.0; foreach ($w in $ws) { if ($w.T -gt $e1) { $e1 = $w.T } }
    foreach ($w in $ws) { Wait-Until $w $e1; Stay $w 17.0 'idle' }; $endingDur = $ws[0].T - $e0
  }
  $settle = $cs.Settle1; if ($players -eq 2) { $settle = $cs.Settle2 }
  foreach ($w in $ws) { Stay $w $settle 'panel' }
  $total = $ws[0].T
  $sw = 0; $swList = @(); $outBoth = 0.0; $tracks = @()
  foreach ($w in $ws) { $tr = Get-ZoneTrack $w.Segs $V $cfg 0.1; $tracks += ,$tr; if ($tr.Switches -gt $sw) { $sw = $tr.Switches }; $swList += ($w.Name + ' (' + $tr.Switches + '): ' + ($tr.List -join ' ')) }
  if ($players -eq 2) {
    foreach ($oa in $tracks[0].Outs) { foreach ($ob in $tracks[1].Outs) { $s0 = [Math]::Max($oa[0],$ob[0]); $s1 = [Math]::Min($oa[1],$ob[1]); if ($s1 -gt $s0) { $outBoth += Get-Overlap $s0 $s1 $bStart $B.End } } }
  }
  $cine = 3; if ($cfg.Reveal) { $cine++ }; if ($cfg.Fest) { $cine += 2 }
  foreach ($l in $swList) { [void]$log.Add('  camera ' + $l) }
  $cr = @{W01=''; KLINE=''; NEAR=''}; if ($players -eq 2) { $cr = Get-Crossings $ws[0] $ws[1] $total }
  $aisle = Get-AisleConflicts $ws $B.CustSegs $bStart $B.End
  $mv = 0.0; $pn = 0.0; $id = 0.0; foreach ($w in $ws) { $mv += $w.Move; $pn += $w.Panel; $id += $w.Idle }
  $mv /= $players; $pn /= $players; $id /= $players
  $sd = @($B.ServeD | Where-Object { $true }); $sdAvg = 0.0; $sdMax = 0.0
  if ($sd.Count) { $sdAvg = ($sd | Measure-Object -Average).Average; $sdMax = ($sd | Measure-Object -Maximum).Maximum }
  $resTrips = @($B.Res | Where-Object { $_.State -eq 'done' })
  $tripAvg = 0.0; $tripTravel = 0.0; $partnerIdle = 0.0; $tripOut = 0.0
  if ($resTrips.Count) {
    $tripAvg = ($resTrips | ForEach-Object { $_.End - $_.Start } | Measure-Object -Average).Average
    $tripTravel = ($resTrips | ForEach-Object { $_.Travel } | Measure-Object -Average).Average
    $tripOut = ($resTrips | ForEach-Object { $_.Out } | Measure-Object -Sum).Sum
    if ($players -eq 2) { $partnerIdle = ($resTrips | ForEach-Object { $_.PartnerIdle } | Measure-Object -Sum).Sum }
  }
  $tripsDesc = ($resTrips | ForEach-Object { '{0}+{1:N0}s/{2:N0}s/out{3:N0}/{4}' -f $_.Node, ($_.Start - $bStart), ($_.End - $_.Start), $_.Out, $_.Who }) -join ';'
  $waitAvg = 0.0; $waitMax = 0.0; if ($B.Waits.Count) { $waitAvg = ($B.Waits | Measure-Object -Average).Average; $waitMax = ($B.Waits | Measure-Object -Maximum).Maximum }
  $pauseVal = $outBoth; if ($players -eq 1) { $pauseVal = $B.Pause }
  $row = [ordered]@{
    variant=$V.Name; day=$day; players=$players; pattern=$pattern; case=$caseName
    total_s=$total; total_min=($total/60); move_s=$mv; panel_s=$pn; wait_s=$id
    farm_s=$farmDur; farm_dist_m=$farmDist; prep_s=$prepDur; business_s=$bDur; ending_s=$endingDur; settle_s=$settle
    customers=$cfg.Customers; serve_avg_m=$sdAvg; serve_avg_s=($sdAvg/$Speed); serve_max_m=$sdMax; serve_max_s=($sdMax/$Speed)
    cust_wait_avg_s=$waitAvg; cust_wait_max_s=$waitMax; timeouts=$B.Timeouts; overcook_risk=$B.Overcook
    resupply_n=$resTrips.Count; resupply_trip_avg_s=$tripAvg; resupply_travel_avg_s=$tripTravel; resupply_out_s=$tripOut; resupply_list=$tripsDesc; resupply_regen_wait_s=((@($resTrips | ForEach-Object { $_.RegenWait }) + 0) | Measure-Object -Sum).Sum
    entry_pause_s=$pauseVal; partner_idle_s=$partnerIdle
    cam_switch_path=$sw; cam_switch_core=($sw + 3); cam_switch_total=($sw + $cine)
    cross_W01=$cr.W01; cross_KLINE=$cr.KLINE; cross_near=$cr.NEAR; aisle_conflicts=$aisle
    extra_garden_m=$extra.Garden; extra_pier_m=$extra.Pier; extra_market_m=$extra.Market
  }
  [void]$log.Add(('  TOTAL {0:N1}s ({1:N2} min) farm {2:N1} prep {3:N1} business {4:N1} | move {5:N1} panel {6:N1} wait {7:N1} | cam path {8} total {9}' -f $total, ($total/60), $farmDur, $prepDur, $bDur, $mv, $pn, $id, $sw, ($sw+$cine)))
  return $row
}

# ------------------------------------------------------------------ main
$days = @(1,3,5,7,9,10,12,14)
$rows = New-Object System.Collections.Generic.List[object]
$log = New-Object System.Collections.Generic.List[string]
[void]$log.Add('HealingForest flow simulation log  (speed ' + $Speed + ' m/s, seed ' + $Seed + '). Times in seconds; business order times are relative to business start.')
$sw = [Diagnostics.Stopwatch]::StartNew()
$runNames = @(); $vlogs = @{}
foreach ($vn in ($Variants -split ',')) {
  $V = $VariantDefs[$vn.Trim()]; $runNames += $V.Name
  $cases = @('base'); if ($V.Name -eq 'V0' -or $V.Full -or $AllCasesForVariants) { $cases = @('opt','base','pess') }
  if ($V.Full) { $vlogs[$V.Name] = New-Object System.Collections.Generic.List[string]; [void]$vlogs[$V.Name].Add($V.Name + ': ' + $V.Desc) }
  foreach ($d in $days) { foreach ($c in $cases) {
    foreach ($combo in @(@(1,'solo'), @(2,'A'), @(2,'B'))) {
      if ($V.Name -eq 'V0' -and $c -eq 'base') { $rlog = $log } elseif ($V.Full -and $c -eq 'base') { $rlog = $vlogs[$V.Name] } else { $rlog = New-Object System.Collections.Generic.List[string] }
      $rows.Add((Run-Day $d $combo[0] $combo[1] $c $V $rlog))
    }
  } }
  Write-Host ('{0} done ({1:N0}s)' -f $V.Name, $sw.Elapsed.TotalSeconds)
}
$csv = Join-Path $OutDir 'results.csv'
$newRows = @($rows | ForEach-Object {
  $o = [ordered]@{}; foreach ($k in $_.Keys) { $v = $_[$k]; if ($v -is [double]) { $o[$k] = $v.ToString('0.##', $inv) } else { $o[$k] = $v } }; [pscustomobject]$o
})
$cols = @($newRows[0].PSObject.Properties.Name)
$keep = @()
if ($Append -and (Test-Path $csv)) { $keep = @(Import-Csv $csv | Where-Object { $runNames -notcontains $_.variant }) }
@($keep) + @($newRows) | Select-Object -Property $cols | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
if ($runNames -contains 'V0') { $log | Set-Content -Path (Join-Path $OutDir 'routes_base.txt') -Encoding UTF8 }
foreach ($k in $vlogs.Keys) { $vlogs[$k] | Set-Content -Path (Join-Path $OutDir ('routes_' + $k + '.txt')) -Encoding UTF8 }
$g0 = Get-Graph $VariantDefs['V0']
$pairs = @('N04-N08','N05-N09','N05-N10','N05-N11','N04-N12','N05-N13','N04-N21','N05-N26','N05-N32','N04-N14','N02-N07','N02-N34','N01-N02')
$dl = foreach ($p in $pairs) { $a,$b = $p.Split('-'); '{0}  {1,6:N1} m  {2,5:N2} s  path {3}' -f $p, (Get-Dist $g0 $a $b), ((Get-Dist $g0 $a $b)/$Speed), ((Get-PathNames $g0 $a $b) -join '>') }
$dl | Set-Content -Path (Join-Path $OutDir 'distances_V0.txt') -Encoding UTF8
Write-Host ('rows {0} -> {1} ({2:N0}s)' -f $rows.Count, $csv, $sw.Elapsed.TotalSeconds)
