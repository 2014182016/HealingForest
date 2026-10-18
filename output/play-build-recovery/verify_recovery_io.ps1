$ErrorActionPreference='Stop'
$base=(Resolve-Path -LiteralPath 'output/play-build-recovery').Path
$caseDir=Join-Path $base ('io-check-'+[Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($caseDir)
$assembly=[Reflection.Assembly]::LoadFile((Join-Path $base 'LuaRecoveryHarness-v2.dll'))
$type=$assembly.GetType('HealingForest.RecoveryIO',$true)
$move=$type.GetMethod('HF_MoveAtomic');$guard=$type.GetMethod('HF_RequireLuaSources')
$paths=$type.GetField('Paths')
$results=@()
function Assert([bool]$condition,[string]$message){if(!$condition){throw $message}}
function Move-Test([string]$source,[string]$destination){$move.Invoke($null,@($source,$destination))}
$source=Join-Path $caseDir 'normal.pending';$destination=Join-Path $caseDir 'normal.bin'
[IO.File]::WriteAllText($source,'new source');[IO.File]::WriteAllText($destination,'old bytes')
Move-Test $source $destination
Assert (([IO.File]::ReadAllText($destination) -eq 'new source') -and !(Test-Path -LiteralPath $source)) 'Normal replacement failed.'
$results+='normal atomic replacement'
$source=Join-Path $caseDir 'rename-denied.pending';$destination=Join-Path $caseDir 'rename-denied.bin'
[IO.File]::WriteAllText($source,'restored source');[IO.File]::WriteAllText($destination,'compiled bytes')
$reader=[IO.FileStream]::new($destination,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite)
$timer=[Diagnostics.Stopwatch]::StartNew()
try {Move-Test $source $destination} finally {$reader.Dispose()}
$timer.Stop()
Assert (([IO.File]::ReadAllText($destination) -eq 'restored source') -and !(Test-Path -LiteralPath $source)) 'Write-sharing fallback failed.'
Assert ($timer.ElapsedMilliseconds -ge 1800) 'Bounded retries were not exercised.'
$results+='reader denies rename: bounded retries followed by successful copy'
$source=Join-Path $caseDir 'exclusive.pending';$destination=Join-Path $caseDir 'exclusive.bin'
[IO.File]::WriteAllText($source,'keep original source');[IO.File]::WriteAllText($destination,'unchanged destination')
$reader=[IO.FileStream]::new($destination,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::None)
$rejected=$false
try {try{Move-Test $source $destination}catch{$rejected=$true}}finally{$reader.Dispose()}
Assert $rejected 'Exclusive lock must report failure.'
Assert (([IO.File]::ReadAllText($source) -eq 'keep original source') -and ([IO.File]::ReadAllText($destination) -eq 'unchanged destination')) 'Failed transfer discarded a recovery source.'
Move-Test $source $destination
Assert ([IO.File]::ReadAllText($destination) -eq 'keep original source') 'Replacement after releasing lock failed.'
$results+='exclusive lock preserves source; replacement succeeds after release'
$textFile=Join-Path $caseDir 'source.bin';$binaryFile=Join-Path $caseDir 'bytecode.bin'
[IO.File]::WriteAllText($textFile,'local this = {}');[IO.File]::WriteAllBytes($binaryFile,[byte[]](27,76,117,97,83))
$paths.SetValue($null,[string[]]@($textFile));$guard.Invoke($null,@())
$results+='source preflight accepts source text'
$paths.SetValue($null,[string[]]@($textFile,$binaryFile));$rejected=$false
try{$guard.Invoke($null,@())}catch{if($_.Exception.InnerException.Message -like 'Unrestored Lua bytecode detected*'){$rejected=$true}else{throw}}
Assert $rejected 'Bytecode must be rejected before backup deletion.'
$results+='source preflight rejects bytecode before backup changes'
[pscustomobject]@{passed=$results.Count;cases=$results;artifactDirectory=$caseDir} | ConvertTo-Json -Depth 4
