param([string[]]$Paths)
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture

function Read-FbxNodes([byte[]]$b, [int]$ver, [long]$pos, [long]$end, $ctx) {
    while ($pos -lt $end) {
        if ($ver -ge 7500) {
            $endOff = [BitConverter]::ToUInt64($b, $pos); $nProps = [BitConverter]::ToUInt64($b, $pos + 8); $propLen = [BitConverter]::ToUInt64($b, $pos + 16); $nameLen = $b[$pos + 24]; $hdr = 25
        } else {
            $endOff = [BitConverter]::ToUInt32($b, $pos); $nProps = [BitConverter]::ToUInt32($b, $pos + 4); $propLen = [BitConverter]::ToUInt32($b, $pos + 8); $nameLen = $b[$pos + 12]; $hdr = 13
        }
        if ($endOff -eq 0) { return }
        $name = [Text.Encoding]::ASCII.GetString($b, $pos + $hdr, $nameLen)
        $p = $pos + $hdr + $nameLen
        $props = New-Object System.Collections.ArrayList
        for ($i = 0; $i -lt $nProps; $i++) {
            $t = [char]$b[$p]; $p++
            switch -CaseSensitive ($t) {
                'Y' { [void]$props.Add([BitConverter]::ToInt16($b, $p)); $p += 2 }
                'C' { [void]$props.Add($b[$p] -ne 0); $p += 1 }
                'I' { [void]$props.Add([BitConverter]::ToInt32($b, $p)); $p += 4 }
                'F' { [void]$props.Add([BitConverter]::ToSingle($b, $p)); $p += 4 }
                'D' { [void]$props.Add([BitConverter]::ToDouble($b, $p)); $p += 8 }
                'L' { [void]$props.Add([BitConverter]::ToInt64($b, $p)); $p += 8 }
                'S' { $l = [BitConverter]::ToUInt32($b, $p); $p += 4; [void]$props.Add([Text.Encoding]::ASCII.GetString($b, $p, $l)); $p += $l }
                'R' { $l = [BitConverter]::ToUInt32($b, $p); $p += 4; [void]$props.Add("<raw $l>"); $p += $l }
                default {
                    if ('fdlib'.IndexOf($t) -lt 0) { throw "unknown prop type $t in $name" }
                    $len = [BitConverter]::ToUInt32($b, $p); $enc = [BitConverter]::ToUInt32($b, $p + 4); $clen = [BitConverter]::ToUInt32($b, $p + 8); $p += 12
                    $elem = switch -CaseSensitive ($t) { 'f' {4} 'd' {8} 'l' {8} 'i' {4} 'b' {1} }
                    if ($enc -eq 1) {
                        $ms = New-Object IO.MemoryStream($b, [int]($p + 2), [int]($clen - 2))
                        $ds = New-Object IO.Compression.DeflateStream($ms, [IO.Compression.CompressionMode]::Decompress)
                        $raw = New-Object byte[] ($len * $elem); $read = 0
                        while ($read -lt $raw.Length) { $n = $ds.Read($raw, $read, $raw.Length - $read); if ($n -le 0) { break }; $read += $n }
                        $ds.Dispose(); $ms.Dispose()
                        $p += $clen
                    } else {
                        $raw = New-Object byte[] ($len * $elem); [Array]::Copy($b, $p, $raw, 0, $raw.Length); $p += $clen
                    }
                    if ($name -eq 'Vertices' -and $t -eq 'd') {
                        $arr = New-Object double[] $len; [Buffer]::BlockCopy($raw, 0, $arr, 0, $raw.Length); [void]$props.Add($arr)
                    } else { [void]$props.Add("<array $t $len>") }
                }
            }
        }
        if ($name -eq 'Vertices' -and $props.Count -gt 0 -and $props[0] -is [double[]]) { [void]$ctx.verts.Add($props[0]) }
        if ($name -eq 'P' -and $props.Count -ge 5) {
            if ($props[0] -eq 'UnitScaleFactor') { $ctx.unit = [double]$props[4] }
            if ($props[0] -eq 'Lcl Scaling' -and $ctx.inModel) { [void]$ctx.scales.Add(@([double]$props[4], [double]$props[5], [double]$props[6])) }
            if ($props[0] -eq 'Lcl Translation' -and $ctx.inModel) { [void]$ctx.trans.Add(@([double]$props[4], [double]$props[5], [double]$props[6])) }
        }
        $wasModel = $ctx.inModel
        if ($name -eq 'Model') { $ctx.inModel = $true }
        if ($p -lt $endOff) { Read-FbxNodes $b $ver $p $endOff $ctx }
        $ctx.inModel = $wasModel
        $pos = $endOff
    }
}

foreach ($path in $Paths) {
    $b = [IO.File]::ReadAllBytes($path)
    $magic = [Text.Encoding]::ASCII.GetString($b, 0, 18)
    if ($magic -ne 'Kaydara FBX Binary') { Write-Output ("{0}: not binary" -f $path); continue }
    $ver = [BitConverter]::ToUInt32($b, 23)
    $ctx = @{ verts = (New-Object System.Collections.ArrayList); unit = 1.0; scales = (New-Object System.Collections.ArrayList); trans = (New-Object System.Collections.ArrayList); inModel = $false }
    Read-FbxNodes $b $ver 27 $b.Length $ctx
    $min = @(1e9, 1e9, 1e9); $max = @(-1e9, -1e9, -1e9); $n = 0
    foreach ($arr in $ctx.verts) { for ($i = 0; $i -lt $arr.Length; $i += 3) { for ($k = 0; $k -lt 3; $k++) { $v = $arr[$i + $k]; if ($v -lt $min[$k]) { $min[$k] = $v }; if ($v -gt $max[$k]) { $max[$k] = $v } }; $n++ } }
    $f = $ctx.unit * 0.01
    $sc = if ($ctx.scales.Count -gt 0) { ($ctx.scales | ForEach-Object { '(' + (($_ | ForEach-Object { $_.ToString('0.###', $inv) }) -join ',') + ')' }) -join ' ' } else { '-' }
    $tr = if ($ctx.trans.Count -gt 0) { ($ctx.trans | ForEach-Object { '(' + (($_ | ForEach-Object { $_.ToString('0.###', $inv) }) -join ',') + ')' }) -join ' ' } else { '-' }
    Write-Output ("{0} ver={1} unit={2} verts={3} UNITY x[{4},{5}] y[{6},{7}] z[{8},{9}] size {10}x{11}x{12} lclScale {13} lclTrans {14}" -f (Split-Path $path -Leaf), $ver, $ctx.unit, $n,
        ($min[0]*$f).ToString('0.###',$inv), ($max[0]*$f).ToString('0.###',$inv), ($min[1]*$f).ToString('0.###',$inv), ($max[1]*$f).ToString('0.###',$inv), ($min[2]*$f).ToString('0.###',$inv), ($max[2]*$f).ToString('0.###',$inv),
        (($max[0]-$min[0])*$f).ToString('0.###',$inv), (($max[1]-$min[1])*$f).ToString('0.###',$inv), (($max[2]-$min[2])*$f).ToString('0.###',$inv), $sc, $tr)
}
