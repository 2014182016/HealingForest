# Makes concept pictures with Meshy's Text to Image API (v1, docs.meshy.ai/en/api/text-to-image, read 2026-12-12).
# -Spec: a JSON file { "name": "prompt", ... }; pictures go to -Out as <name>.png. Spends credits only with -Go
# (nano-banana-pro: 9 credits a picture). The API key is read like meshy_generate.ps1 (never printed).
param([Parameter(Mandatory)][string]$Spec, [Parameter(Mandatory)][string]$Out, [string]$Model = 'nano-banana-pro', [string[]]$Only, [switch]$Go, [switch]$Force)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$jobs = Get-Content $Spec -Raw -Encoding UTF8 | ConvertFrom-Json
New-Item -ItemType Directory -Force $Out | Out-Null
$names = @($jobs.PSObject.Properties.Name | Where-Object { (-not $Only -or $Only -contains $_) -and ($Force -or -not (Test-Path (Join-Path $Out "$_.png"))) })
Write-Output ("to make: " + ($names -join ', ') + "  (about $($names.Count * 9) credits with $Model)")
if (-not $Go -or -not $names) { if (-not $Go) { 'Nothing was sent. Add -Go.' }; return }
$key = $env:MESHY_API_KEY
foreach ($n in '.meshy_key', 'meshy_key.txt', 'meshy_key') { $p = Join-Path $env:USERPROFILE $n; if (-not $key -and (Test-Path $p)) { $key = (Get-Content $p -TotalCount 1).Trim() } }
if (-not $key) { throw 'No API key' }
$head = @{ Authorization = "Bearer $key" }
$api = 'https://api.meshy.ai/openapi/v1/text-to-image'
$tasks = @{}
foreach ($n in $names) {
    $body = @{ ai_model = $Model; prompt = $jobs.$n; aspect_ratio = '1:1' } | ConvertTo-Json -Compress
    $r = Invoke-RestMethod -Method Post -Uri $api -Headers $head -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body))
    $tasks[$n] = $r.result; Write-Output "sent $n"
}
$left = @($tasks.Keys)
for ($t = 0; $t -lt 120 -and $left.Count; $t++) {
    Start-Sleep 10
    foreach ($n in @($left)) {
        $s = Invoke-RestMethod -Uri "$api/$($tasks[$n])" -Headers $head
        if ($s.status -eq 'SUCCEEDED') {
            Invoke-WebRequest -Uri $s.image_urls[0] -OutFile (Join-Path $Out "$n.png") -UseBasicParsing
            Write-Output "done $n credits=$($s.consumed_credits)"; $left = @($left | Where-Object { $_ -ne $n })
        } elseif ($s.status -eq 'FAILED' -or $s.status -eq 'CANCELED') { Write-Output "FAILED $n $($s.task_error | ConvertTo-Json -Compress)"; $left = @($left | Where-Object { $_ -ne $n }) }
    }
}
if ($left.Count) { Write-Output ("still running: " + ($left -join ', ')) }
