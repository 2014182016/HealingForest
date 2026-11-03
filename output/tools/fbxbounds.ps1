param([string[]]$Files)
Add-Type -AssemblyName System.IO.Compression
foreach ($f in $Files) {
  $b = [System.IO.File]::ReadAllBytes($f)
  $ver = [BitConverter]::ToUInt32($b, 23)
  $needle = [System.Text.Encoding]::ASCII.GetBytes("Vertices")
  $results = @()
  for ($i = 27; $i -lt $b.Length - 40; $i++) {
    if ($b[$i] -ne 86) { continue }
    $ok = $true
    for ($k = 0; $k -lt 8; $k++) { if ($b[$i+$k] -ne $needle[$k]) { $ok = $false; break } }
    if (-not $ok) { continue }
    if ($b[$i-1] -ne 8) { continue }   # NameLen must be 8
    $p = $i + 8
    $type = [char]$b[$p]
    if ($type -ne 'd') { continue }
    $len = [BitConverter]::ToUInt32($b, $p+1)
    $enc = [BitConverter]::ToUInt32($b, $p+5)
    $clen = [BitConverter]::ToUInt32($b, $p+9)
    $data = New-Object byte[] ($len*8)
    if ($enc -eq 0) {
      [Array]::Copy($b, $p+13, $data, 0, $len*8)
    } else {
      $ms = New-Object System.IO.MemoryStream(,$b[($p+15)..($p+13+$clen-1)])
      $ds = New-Object System.IO.Compression.DeflateStream($ms, [System.IO.Compression.CompressionMode]::Decompress)
      $read = 0
      while ($read -lt $data.Length) { $n = $ds.Read($data, $read, $data.Length - $read); if ($n -le 0) { break }; $read += $n }
    }
    $minx=[double]::MaxValue;$miny=$minx;$minz=$minx;$maxx=[double]::MinValue;$maxy=$maxx;$maxz=$maxx
    for ($j = 0; $j -lt $len; $j += 3) {
      $x=[BitConverter]::ToDouble($data,$j*8);$y=[BitConverter]::ToDouble($data,($j+1)*8);$z=[BitConverter]::ToDouble($data,($j+2)*8)
      if($x -lt $minx){$minx=$x};if($x -gt $maxx){$maxx=$x};if($y -lt $miny){$miny=$y};if($y -gt $maxy){$maxy=$y};if($z -lt $minz){$minz=$z};if($z -gt $maxz){$maxz=$z}
    }
    $results += ("  mesh@{0}: n={1} x[{2:F2},{3:F2}] y[{4:F2},{5:F2}] z[{6:F2},{7:F2}]" -f $i, ($len/3), $minx,$maxx,$miny,$maxy,$minz,$maxz)
  }
  Write-Output ("{0} (ver {1})" -f [System.IO.Path]::GetFileName($f), $ver)
  $results | ForEach-Object { Write-Output $_ }
}
