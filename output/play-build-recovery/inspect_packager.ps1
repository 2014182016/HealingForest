$ErrorActionPreference = 'Stop'
Add-Type -Path 'C:/Program Files/Unity 2022.3.62f3/Editor/Data/il2cpp/build/deploy/Mono.Cecil.dll'
$packagerPath = (Resolve-Path -LiteralPath 'Packages/com.unity.china.usgframework.editor/Editor/USGFramework.Editor.dll').Path
$reader = [Mono.Cecil.ReaderParameters]::new()
$reader.InMemory = $true
$assembly = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($packagerPath, $reader)
try {
    foreach ($type in $assembly.MainModule.GetTypes()) {
        if ($type.Name -in @('LuaFileBackupUtility','GFAddressableLuaConverter','GFAddressableCurrentTargetBuilder')) {
            foreach ($method in $type.Methods) {
                if ($method.HasBody -and $method.Name -in @('HF_MoveAtomic','RestoreLuaFiles','BackupLuaFiles','CompileAllLua','PreConvertLuaToBytes','PostConvertLuaToBytes','BuildCurrentBuildTarget')) {
                    Write-Output $method.FullName
                    $method.Body.Instructions | ForEach-Object { $_.ToString() }
                    $method.Body.ExceptionHandlers | ForEach-Object { $_.ToString() }
                }
            }
        }
    }
} finally { $assembly.Dispose() }
