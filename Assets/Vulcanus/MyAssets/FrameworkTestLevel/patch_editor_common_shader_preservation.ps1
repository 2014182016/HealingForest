param(
    [Parameter(Mandatory=$true)][string]$InputDll,
    [Parameter(Mandatory=$true)][string]$OutputDll,
    [string]$ExpectedSha256 = 'a722cfe7bfb9cf22b08a637ab7a0bb6c5fb97f1dafaeded77c1caa49ace55f2f'
)
$ErrorActionPreference = 'Stop'
if ([IO.Path]::GetFullPath($InputDll) -eq [IO.Path]::GetFullPath($OutputDll) -or (Test-Path -LiteralPath $OutputDll)) {
    throw 'Output must be a new file separate from the original.'
}
if ((Get-FileHash -LiteralPath $InputDll -Algorithm SHA256).Hash -ne $ExpectedSha256) { throw 'Editor DLL version changed.' }
Add-Type -Path 'C:/Program Files/Unity 2022.3.62f3/Editor/Data/il2cpp/build/deploy/Mono.Cecil.dll'
$resolver = [Mono.Cecil.DefaultAssemblyResolver]::new()
$resolver.AddSearchDirectory('C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge/lib/mono/4.5')
Get-ChildItem Packages -Recurse -Filter '*.dll' | ForEach-Object DirectoryName | Sort-Object -Unique | ForEach-Object { $resolver.AddSearchDirectory($_) }
$reader = [Mono.Cecil.ReaderParameters]::new()
$reader.AssemblyResolver = $resolver
$assembly = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($InputDll, $reader)
try {
    if ($assembly.Name.HasPublicKey) { throw 'Signed assemblies cannot be patched.' }
    $module = $assembly.MainModule
    $type = $module.GetTypes() | Where-Object FullName -eq 'USGFramework.Editor.USGPackager.PackagerSettings.GFCommonShaderStripper'
    $method = $type.Methods | Where-Object Name -eq 'zAIsHPXGTfw'
    if (-not $method.IsStatic -or ($method.Body.Instructions.OpCode.Code -join ',') -ne 'Ldc_I4_1,Ret') { throw 'Unexpected shader stripping predicate.' }
    $buildType = $module.GetTypes() | Where-Object Name -eq 'GFAddressableCurrentTargetBuilder'
    $build = $buildType.Methods | Where-Object Name -eq 'BuildCurrentBuildTarget'
    $getSettings = ($build.Body.Instructions | Where-Object { $_.Operand -and $_.Operand.ToString() -match 'AddressableAssetSettingsDefaultObject::get_Settings' } | Select-Object -First 1).Operand
    $getBuilder = ($build.Body.Instructions | Where-Object { $_.Operand -and $_.Operand.ToString() -match 'AddressableAssetSettings::get_Builder' } | Select-Object -First 1).Operand
    $includeCommon = ($build.Body.Instructions | Where-Object { $_.Operand -and $_.Operand.ToString() -match 'VAddressableAssetBuilder::IsSkipMoveFile' } | Select-Object -First 1).Operand
    if (-not $getSettings -or -not $getBuilder -or -not $includeCommon) { throw 'Common build contract unavailable.' }
    $before = [System.Collections.Generic.Dictionary[int,string]]::new()
    foreach($t in $module.GetTypes()) { foreach($m in $t.Methods) { if($m.HasBody) { $before[$m.MetadataToken.ToInt32()] = ($m.Body.Instructions | ForEach-Object ToString) -join "`n" } } }
    # A current-target build with GFCommon sets IsSkipMoveFile=true and emits the
    # common bundle too. That bundle must retain its shader compiler variants.
    # Preserve the provider's stripping behavior for user-only builds.
    $method.Body.Instructions.Clear()
    $il = $method.Body.GetILProcessor()
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Call, $getSettings))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Callvirt, $getBuilder))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldfld, $includeCommon))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldc_I4_0))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ceq))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ret))
    $changed = @()
    foreach($t in $module.GetTypes()) { foreach($m in $t.Methods) { if($m.HasBody -and $before[$m.MetadataToken.ToInt32()] -ne (($m.Body.Instructions | ForEach-Object ToString) -join "`n")) { $changed += $m.FullName } } }
    if($changed.Count -ne 1 -or $changed[0] -ne $method.FullName) { throw 'Patch exceeded one method.' }
    $assembly.Write($OutputDll)
    [PSCustomObject]@{changedMethod=$method.FullName; outputSha256=(Get-FileHash -LiteralPath $OutputDll -Algorithm SHA256).Hash; preservesLuaAtomicIO=$true} | ConvertTo-Json
} finally { $assembly.Dispose() }
