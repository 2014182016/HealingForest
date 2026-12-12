# Makes 3D models for the camp test page from the prototype's own pictures, through Meshy's image-to-3D API.
# Each picture output/prototype/ai3d_test/src/<kind>.png becomes output/prototype/ai3d_test/models/<kind>.glb (and .fbx).
#
# The API key is never passed on the command line or written here. It is read from the MESHY_API_KEY environment
# variable, or from the one-line file %USERPROFILE%\.meshy_key (create the key at https://www.meshy.ai/developers/keys).
#
# Usage:
#   powershell -File output/tools/meshy_generate.ps1                 # lists what would be made and what it costs; spends nothing
#   powershell -File output/tools/meshy_generate.ps1 -Go             # makes every model that has no .glb yet
#   powershell -File output/tools/meshy_generate.ps1 -Go -Kinds table,tent -Polycount 6000
#   powershell -File output/tools/meshy_generate.ps1 -Go -Kinds campfire -Force    # make again over an existing file
#   -SrcDir / -OutDir: other folders for the pictures and the models (2026-12-12, the neighbours' houses)
# API facts used here are from docs.meshy.ai/en/api/image-to-3d and /pricing as read on 2026-11-16.
param([string]$SrcDir, [string]$OutDir, [string[]]$Kinds, [int]$Polycount = 8000, [string]$Model = 'latest', [switch]$Go, [switch]$Force)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Join-Path $PSScriptRoot '..\prototype\ai3d_test'
$src = if ($SrcDir) { $SrcDir } else { Join-Path $root "src" }; $out = if ($OutDir) { $OutDir } else { Join-Path $root "models" }
New-Item -ItemType Directory -Force $out | Out-Null
if (-not $Kinds) { $Kinds = Get-ChildItem $src -Filter *.png | ForEach-Object { $_.BaseName } }
$todo = @($Kinds | Where-Object { (Test-Path (Join-Path $src "$_.png")) -and ($Force -or -not (Test-Path (Join-Path $out "$_.glb"))) })
$skip = @($Kinds | Where-Object { $todo -notcontains $_ })
$each = 30   # credits for one textured model with the latest model (20 without texture), per Meshy's pricing page
Write-Output ("to make : " + ($(if ($todo) { $todo -join ', ' } else { '(nothing)' })))
if ($skip) { Write-Output ("skipped : " + ($skip -join ', ') + "  (already there, or no picture; -Force makes them again)") }
Write-Output ("settings: model $Model, about $Polycount triangles each, 2K texture, glb + fbx")
Write-Output ("cost    : about $($todo.Count * $each) credits ($each each)")
if (-not $Go) { Write-Output 'Nothing was sent. Add -Go to make them.'; return }
if (-not $todo) { return }

$key = $env:MESHY_API_KEY
$keyFile = Join-Path $env:USERPROFILE '.meshy_key'
foreach ($name in '.meshy_key', 'meshy_key.txt', 'meshy_key') { $p = Join-Path $env:USERPROFILE $name; if (-not $key -and (Test-Path $p)) { $key = (Get-Content $p -TotalCount 1).Trim() } }
if (-not $key) { throw "No API key. Set MESHY_API_KEY or put the key on one line in $keyFile" }
$head = @{ Authorization = "Bearer $key" }
$api = 'https://api.meshy.ai/openapi/v1/image-to-3d'

# send every picture first (the plan runs several tasks at once), then wait for them together
$tasks = @{}
foreach ($k in $todo) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $src "$k.png")))
    $body = @{ image_url = "data:image/png;base64,$b64"; ai_model = $Model; should_remesh = $true; topology = 'triangle'; target_polycount = $Polycount
               should_texture = $true; target_formats = @('glb', 'fbx') } | ConvertTo-Json -Compress
    try { $r = Invoke-RestMethod -Method Post -Uri $api -Headers $head -ContentType 'application/json' -Body $body; $tasks[$k] = $r.result; Write-Output "sent    : $k -> task $($r.result)" }
    catch { Write-Output "FAILED to send $k : $($_.Exception.Message)" }
}
$spent = 0; $started = Get-Date
while ($tasks.Count -and ((Get-Date) - $started).TotalMinutes -lt 25) {
    Start-Sleep -Seconds 8
    foreach ($k in @($tasks.Keys)) {
        try { $t = Invoke-RestMethod -Method Get -Uri "$api/$($tasks[$k])" -Headers $head } catch { Write-Output "poll $k : $($_.Exception.Message)"; continue }
        if ($t.status -eq 'SUCCEEDED') {
            foreach ($fmt in 'glb', 'fbx') { $u = $t.model_urls.$fmt; if ($u) { Invoke-WebRequest -Uri $u -OutFile (Join-Path $out "$k.$fmt") -UseBasicParsing } }
            $mb = [math]::Round((Get-Item (Join-Path $out "$k.glb")).Length / 1MB, 1); $spent += [int]$t.consumed_credits
            Write-Output "done    : $k  ($mb MB glb, $($t.consumed_credits) credits)"; $tasks.Remove($k)
        } elseif ($t.status -in 'FAILED', 'CANCELED') { Write-Output "FAILED  : $k  $($t.task_error.message)"; $tasks.Remove($k) }
    }
    if ($tasks.Count) { Write-Output ("waiting : " + (($tasks.Keys | Sort-Object) -join ', ')) }
}
if ($tasks.Count) { Write-Output ("still running after 25 minutes (not downloaded): " + (($tasks.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ', ')) }
Write-Output "credits spent this run: $spent"
