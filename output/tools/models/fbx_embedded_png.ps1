# Lists material names and writes the PNGs embedded in a binary FBX (Meshy exports) as png0.png, png1.png ... (png0 = base colour).
# Usage: powershell -ExecutionPolicy Bypass -File fbx_embedded_png.ps1 -Fbx <file> -OutDir <dir>
param([string]$Fbx,[string]$OutDir)
$b=[IO.File]::ReadAllBytes($Fbx)
$s=[Text.Encoding]::GetEncoding(28591).GetString($b)
[regex]::Matches($s,'([A-Za-z0-9_.]{1,40})\x00\x01Material') | % { "MAT " + $_.Groups[1].Value } | Select -Unique
$sig=[string][char]0x89+'PNG'; $i=0; $n=0
while(($i=$s.IndexOf($sig,$i)) -ge 0){ $e=$s.IndexOf('IEND',$i); if($e -lt 0){break}; $len=$e+8-$i
  $buf=New-Object byte[] $len; [Array]::Copy($b,$i,$buf,0,$len)
  $out=Join-Path $OutDir ("png{0}.png" -f $n); [IO.File]::WriteAllBytes($out,$buf); "PNG$n $len"; $n++; $i=$e }
