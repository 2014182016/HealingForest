param(
    [Parameter(Mandatory=$true)][string]$InputDll,
    [Parameter(Mandatory=$true)][string]$OutputDll,
    [string]$ExpectedSha256 = 'd3b061af32a4faca968e3403c1795bf99f1905c9a80b911dc64c563d5bd8000f'
)
$ErrorActionPreference = 'Stop'
if ([IO.Path]::GetFullPath($InputDll) -eq [IO.Path]::GetFullPath($OutputDll) -or (Test-Path -LiteralPath $OutputDll)) {
    throw 'Output must be a new file, separate from the original DLL.'
}
if ((Get-FileHash -LiteralPath $InputDll -Algorithm SHA256).Hash -ne $ExpectedSha256) {
    throw 'The input Editor DLL differs from the verified version. Reinspect before patching.'
}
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
    $type = $module.Types | Where-Object FullName -eq 'USGFramework.Editor.USGPackager.PackagerSettings.LuaFileBackupUtility'
    if ($null -eq $type -or ($type.Methods.Name -contains 'HF_MoveAtomic')) { throw 'Unexpected provider or already patched.' }
    $run = $type.Methods | Where-Object Name -eq 'RunLuac'
    $restore = $type.Methods | Where-Object Name -eq 'RestoreLuaFiles'
    $copyCalls = @($restore.Body.Instructions | Where-Object { $_.OpCode.Code -eq 'Call' -and $_.Operand.FullName -eq 'System.Void System.IO.File::Copy(System.String,System.String,System.Boolean)' })
    if ($copyCalls.Count -ne 1 -or $run.Parameters.Count -ne 4) { throw 'Provider method contract changed.' }
    $copyReference = $copyCalls[0].Operand
    $originalMethods = [System.Collections.Generic.Dictionary[int,string]]::new()
    foreach ($t in $module.GetTypes()) { foreach ($m in $t.Methods) { if ($m.HasBody) { $originalMethods[$m.MetadataToken.ToInt32()] = ($m.Body.Instructions | ForEach-Object { $_.ToString() }) -join "`n" } } }

    function Ref([string]$owner, [string]$name, [Mono.Cecil.TypeReference]$returnType, [Mono.Cecil.TypeReference[]]$parameters) {
        $ownerType = [Mono.Cecil.TypeReference]::new('System', $owner, $module, $module.TypeSystem.CoreLibrary)
        if ($owner.Contains('.')) { $split=$owner.LastIndexOf('.'); $ownerType.Namespace='System.'+$owner.Substring(0,$split); $ownerType.Name=$owner.Substring($split+1) }
        $method = [Mono.Cecil.MethodReference]::new($name, $returnType, $ownerType)
        foreach($parameter in $parameters) { $method.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($parameter)) }
        return $method
    }
    function Emit($il, [string]$name, $operand=$null) {
        $opcode = [Mono.Cecil.Cil.OpCodes]::$name
        if ($null -eq $operand) { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode)) }
        elseif ($operand -is [Mono.Cecil.MethodReference]) { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode,[Mono.Cecil.MethodReference]$operand)) }
        elseif ($operand -is [Mono.Cecil.Cil.VariableDefinition]) { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode,[Mono.Cecil.Cil.VariableDefinition]$operand)) }
        elseif ($operand -is [Mono.Cecil.Cil.Instruction]) { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode,[Mono.Cecil.Cil.Instruction]$operand)) }
        elseif ($operand -is [string]) { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode,[string]$operand)) }
        else { $il.Append([Mono.Cecil.Cil.Instruction]::Create($opcode,[int]$operand)) }
    }
    $str=$module.TypeSystem.String; $void=$module.TypeSystem.Void; $bool=$module.TypeSystem.Boolean
    $attrs=[Mono.Cecil.MethodAttributes]::Private -bor [Mono.Cecil.MethodAttributes]::Static -bor [Mono.Cecil.MethodAttributes]::HideBySig
    $concat=Ref 'String' 'Concat' $str @($str,$str)
    $guidType=[Mono.Cecil.TypeReference]::new('System','Guid',$module,$module.TypeSystem.CoreLibrary,$true)
    $newGuid=Ref 'Guid' 'NewGuid' $guidType @()
    $guidToString=[Mono.Cecil.MethodReference]::new('ToString',$str,$guidType); $guidToString.HasThis=$true
    $guidToString.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str))
    $temporary=[Mono.Cecil.MethodDefinition]::new('HF_TemporaryPath',$attrs,$str)
    $temporary.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str)); $type.Methods.Add($temporary)
    $guidLocal=[Mono.Cecil.Cil.VariableDefinition]::new($guidType);$temporary.Body.Variables.Add($guidLocal);$temporary.Body.InitLocals=$true
    $il=$temporary.Body.GetILProcessor()
    Emit $il Ldarg_0; Emit $il Ldstr '.hf_pending_'; Emit $il Call $concat
    Emit $il Call $newGuid; Emit $il Stloc $guidLocal; Emit $il Ldloca $guidLocal; Emit $il Ldstr 'N'; Emit $il Call $guidToString; Emit $il Call $concat; Emit $il Ret

    $native=[Mono.Cecil.MethodDefinition]::new('HF_MoveFileEx',$attrs -bor [Mono.Cecil.MethodAttributes]::PInvokeImpl,$bool)
    $native.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$native.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$native.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($module.TypeSystem.UInt32))
    $kernel=[Mono.Cecil.ModuleReference]::new('kernel32.dll');$module.ModuleReferences.Add($kernel)
    $flags=[Mono.Cecil.PInvokeAttributes]::CharSetUnicode -bor [Mono.Cecil.PInvokeAttributes]::CallConvWinapi -bor [Mono.Cecil.PInvokeAttributes]::SupportsLastError -bor [Mono.Cecil.PInvokeAttributes]::NoMangle
    $native.PInvokeInfo=[Mono.Cecil.PInvokeInfo]::new($flags,'MoveFileExW',$kernel);$native.ImplAttributes=[Mono.Cecil.MethodImplAttributes]::PreserveSig;$type.Methods.Add($native)
    $ioException=[Mono.Cecil.TypeReference]::new('System.IO','IOException',$module,$module.TypeSystem.CoreLibrary)
    $ioConstructor=[Mono.Cecil.MethodReference]::new('.ctor',$void,$ioException);$ioConstructor.HasThis=$true;$ioConstructor.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str))
    $move=[Mono.Cecil.MethodDefinition]::new('HF_MoveAtomic',$attrs,$void)
    $move.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$move.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$type.Methods.Add($move)
    $il=$move.Body.GetILProcessor();$success=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ret)
    Emit $il Ldarg_0;Emit $il Ldarg_1;Emit $il Ldc_I4 9;Emit $il Call $native;Emit $il Brtrue $success
    Emit $il Ldstr 'Atomic Lua file replacement failed; original and pending file were preserved: ';Emit $il Ldarg_1;Emit $il Call $concat;Emit $il Newobj $ioConstructor;Emit $il Throw;$il.Append($success)
    $atomicCopy=[Mono.Cecil.MethodDefinition]::new('HF_CopyAtomic',$attrs,$void)
    $atomicCopy.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$atomicCopy.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($str));$atomicCopy.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($bool));$type.Methods.Add($atomicCopy)
    $tempLocal=[Mono.Cecil.Cil.VariableDefinition]::new($str);$atomicCopy.Body.Variables.Add($tempLocal);$atomicCopy.Body.InitLocals=$true
    $il=$atomicCopy.Body.GetILProcessor();$overwrite=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldarg_1)
    Emit $il Ldarg_2;Emit $il Brtrue $overwrite;Emit $il Ldarg_0;Emit $il Ldarg_1;Emit $il Ldarg_2;Emit $il Call $copyReference;Emit $il Ret
    $il.Append($overwrite);Emit $il Call $temporary;Emit $il Stloc $tempLocal;Emit $il Ldarg_0;Emit $il Ldloc $tempLocal;Emit $il Ldc_I4_0;Emit $il Call $copyReference;Emit $il Ldloc $tempLocal;Emit $il Ldarg_1;Emit $il Call $move;Emit $il Ret
    $copyCalls[0].Operand=$atomicCopy

    $destination=[Mono.Cecil.Cil.VariableDefinition]::new($str);$run.Body.Variables.Add($destination);$run.Body.InitLocals=$true
    $il=$run.Body.GetILProcessor();$first=$run.Body.Instructions[0]
    $prefix=@([Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldarg_2),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Stloc,$destination),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldarg_2),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Call,$temporary),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Starg,$run.Parameters[2]))
    foreach($instruction in $prefix){$il.InsertBefore($first,$instruction)}
    $last=$run.Body.Instructions[$run.Body.Instructions.Count-2]
    if ($last.OpCode.Code -ne 'Ldloc_3') {throw 'Unexpected RunLuac return sequence.'}
    $last.OpCode=[Mono.Cecil.Cil.OpCodes]::Ldarg_2;$last.Operand=$null
    $cursor=$last
    foreach($instruction in @([Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldloc,$destination),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Call,$move),[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldloc_3))){$il.InsertAfter($cursor,$instruction);$cursor=$instruction}
    $changed=@()
    foreach($t in $module.GetTypes()){foreach($m in $t.Methods){if($m.HasBody -and $originalMethods.ContainsKey($m.MetadataToken.ToInt32())){if($originalMethods[$m.MetadataToken.ToInt32()] -ne (($m.Body.Instructions | ForEach-Object {$_.ToString()}) -join "`n")){$changed+=$m.FullName}}}}
    if ($changed.Count -ne 2 -or ($changed -notcontains $run.FullName) -or ($changed -notcontains $restore.FullName)){ $changed | ConvertTo-Json; throw 'Unexpected method changes.' }
    $assembly.Write($OutputDll)
    [pscustomobject]@{ChangedMethods=$changed;AddedMethods=@('HF_TemporaryPath','HF_MoveFileEx','HF_MoveAtomic','HF_CopyAtomic');Output=$OutputDll} | ConvertTo-Json -Depth 4
}
finally { $assembly.Dispose();$resolver.Dispose() }
