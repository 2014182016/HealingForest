param(
    [Parameter(Mandatory=$true)][string]$InputDll,
    [Parameter(Mandatory=$true)][string]$OutputDll,
    [Parameter(Mandatory=$true)][string]$HarnessDll
)
$ErrorActionPreference = 'Stop'
$expectedHash = 'fb7f4e1ff02d0689d07bf1b6c3d122a9788e8da998d127b569911208db19f47b'
if ((Get-FileHash -LiteralPath $InputDll -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expectedHash) { throw 'Editor DLL changed; inspect again.' }
if ((Test-Path -LiteralPath $OutputDll) -or (Test-Path -LiteralPath $HarnessDll)) { throw 'Output files must be new.' }
Add-Type -Path 'C:/Program Files/Unity 2022.3.62f3/Editor/Data/il2cpp/build/deploy/Mono.Cecil.dll'
$resolver=[Mono.Cecil.DefaultAssemblyResolver]::new()
$resolver.AddSearchDirectory('C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge/lib/mono/4.5')
$resolver.AddSearchDirectory('C:/Program Files/Unity 2022.3.62f3/Editor/Data/Managed')
Get-ChildItem -LiteralPath 'Packages' -Recurse -Filter '*.dll' | ForEach-Object DirectoryName | Sort-Object -Unique | ForEach-Object { $resolver.AddSearchDirectory($_) }
$reader = [Mono.Cecil.ReaderParameters]::new(); $reader.InMemory = $true;$reader.AssemblyResolver=$resolver
$assembly = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($InputDll, $reader)
try {
    if ($assembly.Name.HasPublicKey) { throw 'Signed DLL is outside the patch scope.' }
    $module = $assembly.MainModule
    $type = $module.GetTypes() | Where-Object FullName -eq 'USGFramework.Editor.USGPackager.PackagerSettings.LuaFileBackupUtility'
    $move = $type.Methods | Where-Object Name -eq 'HF_MoveAtomic'
    $native = $type.Methods | Where-Object Name -eq 'HF_MoveFileEx'
    $backup = $type.Methods | Where-Object Name -eq 'BackupLuaFiles'
    $files = $type.Methods | Where-Object Name -eq 'GetLuaFiles'
    if (!$move -or !$native -or !$backup -or !$files -or ($type.Methods.Name -contains 'HF_RequireLuaSources')) { throw 'Unexpected existing patch contract.' }
    $original = [System.Collections.Generic.Dictionary[int,string]]::new()
    foreach ($t in $module.GetTypes()) { foreach ($m in $t.Methods) { if ($m.HasBody) { $original[$m.MetadataToken.ToInt32()] = ($m.Body.Instructions | ForEach-Object ToString) -join "`n" } } }
    $str=$module.TypeSystem.String; $void=$module.TypeSystem.Void; $int=$module.TypeSystem.Int32; $bool=$module.TypeSystem.Boolean
    function Ref([string]$ns,[string]$owner,[string]$name,$returnType,$parameters) {
        $ownerType=[Mono.Cecil.TypeReference]::new($ns,$owner,$module,$module.TypeSystem.CoreLibrary)
        $m=[Mono.Cecil.MethodReference]::new($name,$returnType,$ownerType)
        foreach($p in $parameters){$m.Parameters.Add([Mono.Cecil.ParameterDefinition]::new($p))}
        return $m
    }
    function Emit($il,[string]$name,$operand=$null) {
        $op=[Mono.Cecil.Cil.OpCodes]::$name
        if($null -eq $operand){$i=[Mono.Cecil.Cil.Instruction]::Create($op)}
        elseif($operand -is [Mono.Cecil.MethodReference]){$i=[Mono.Cecil.Cil.Instruction]::Create($op,[Mono.Cecil.MethodReference]$operand)}
        elseif($operand -is [Mono.Cecil.Cil.VariableDefinition]){$i=[Mono.Cecil.Cil.Instruction]::Create($op,[Mono.Cecil.Cil.VariableDefinition]$operand)}
        elseif($operand -is [Mono.Cecil.Cil.Instruction]){$i=[Mono.Cecil.Cil.Instruction]::Create($op,[Mono.Cecil.Cil.Instruction]$operand)}
        elseif($operand -is [string]){$i=[Mono.Cecil.Cil.Instruction]::Create($op,[string]$operand)}
        else{$i=[Mono.Cecil.Cil.Instruction]::Create($op,[int]$operand)}
        $il.Append($i)
    }
    $copy=Ref 'System.IO' 'File' 'Copy' $void @($str,$str,$bool)
    $delete=Ref 'System.IO' 'File' 'Delete' $void @($str)
    $sleep=Ref 'System.Threading' 'Thread' 'Sleep' $void @($int)
    $move.Body=[Mono.Cecil.Cil.MethodBody]::new($move);$move.Body.InitLocals=$true
    $count=[Mono.Cecil.Cil.VariableDefinition]::new($int);$move.Body.Variables.Add($count)
    $il=$move.Body.GetILProcessor()
    $retry=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldarg_0)
    $success=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ret)
    $il.Append($retry);Emit $il Ldarg_1;Emit $il Ldc_I4 9;Emit $il Call $native;Emit $il Brtrue $success
    Emit $il Ldc_I4 100;Emit $il Call $sleep;Emit $il Ldloc $count;Emit $il Ldc_I4_1;Emit $il Add;Emit $il Stloc $count
    Emit $il Ldloc $count;Emit $il Ldc_I4 20;Emit $il Blt $retry
    # A reader can permit writes but deny delete/rename. Keep the source until copy succeeds.
    Emit $il Ldarg_0;Emit $il Ldarg_1;Emit $il Ldc_I4_1;Emit $il Call $copy
    Emit $il Ldarg_0;Emit $il Call $delete;$il.Append($success)

    $attrs=[Mono.Cecil.MethodAttributes]::Private -bor [Mono.Cecil.MethodAttributes]::Static -bor [Mono.Cecil.MethodAttributes]::HideBySig
    $guard=[Mono.Cecil.MethodDefinition]::new('HF_RequireLuaSources',$attrs,$void);$type.Methods.Add($guard)
    $paths=[Mono.Cecil.Cil.VariableDefinition]::new([Mono.Cecil.ArrayType]::new($str))
    $index=[Mono.Cecil.Cil.VariableDefinition]::new($int)
    $bytes=[Mono.Cecil.Cil.VariableDefinition]::new([Mono.Cecil.ArrayType]::new($module.TypeSystem.Byte))
    $guard.Body.Variables.Add($paths);$guard.Body.Variables.Add($index);$guard.Body.Variables.Add($bytes);$guard.Body.InitLocals=$true
    $read=Ref 'System.IO' 'File' 'ReadAllBytes' $bytes.VariableType @($str)
    $concat=Ref 'System' 'String' 'Concat' $str @($str,$str)
    $exception=Ref 'System' 'InvalidOperationException' '.ctor' $void @($str);$exception.HasThis=$true
    $il=$guard.Body.GetILProcessor()
    $loop=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldloc,$paths)
    $next=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldloc,$index)
    $test=[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldloc,$index)
    Emit $il Call $files;Emit $il Stloc $paths;Emit $il Br $test
    $il.Append($loop);Emit $il Ldloc $index;Emit $il Ldelem_Ref;Emit $il Call $read;Emit $il Stloc $bytes
    Emit $il Ldloc $bytes;Emit $il Ldlen;Emit $il Brfalse $next
    Emit $il Ldloc $bytes;Emit $il Ldc_I4_0;Emit $il Ldelem_U1;Emit $il Ldc_I4 27;Emit $il Bne_Un $next
    Emit $il Ldstr 'Unrestored Lua bytecode detected. Existing source backup was preserved; restore it before building: '
    Emit $il Ldloc $paths;Emit $il Ldloc $index;Emit $il Ldelem_Ref;Emit $il Call $concat;Emit $il Newobj $exception;Emit $il Throw
    $il.Append($next);Emit $il Ldc_I4_1;Emit $il Add;Emit $il Stloc $index
    $il.Append($test);Emit $il Ldloc $paths;Emit $il Ldlen;Emit $il Conv_I4;Emit $il Blt $loop;Emit $il Ret
    $backup.Body.GetILProcessor().InsertBefore($backup.Body.Instructions[0],[Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Call,$guard))
    $changed=@()
    foreach($t in $module.GetTypes()){foreach($m in $t.Methods){if($m.HasBody -and $original.ContainsKey($m.MetadataToken.ToInt32()) -and $original[$m.MetadataToken.ToInt32()] -ne (($m.Body.Instructions | ForEach-Object ToString)-join "`n")){$changed+=$m.FullName}}}
    if($changed.Count -ne 2 -or $changed -notcontains $move.FullName -or $changed -notcontains $backup.FullName){$changed | ConvertTo-Json;throw 'Unexpected method changes.'}
    $assembly.Write($OutputDll)

    # Extract the same emitted helpers into an isolated harness without Unity dependencies.
    $harness=[Mono.Cecil.AssemblyDefinition]::CreateAssembly([Mono.Cecil.AssemblyNameDefinition]::new('LuaRecoveryHarness',[Version]::new(1,0,0,0)),'LuaRecoveryHarness',[Mono.Cecil.ModuleKind]::Dll)
    try {
        $hm=$harness.MainModule
        $ht=[Mono.Cecil.TypeDefinition]::new('HealingForest','RecoveryIO',[Mono.Cecil.TypeAttributes]::Public -bor [Mono.Cecil.TypeAttributes]::Class,$hm.TypeSystem.Object);$hm.Types.Add($ht)
        foreach($m in @($native,$move,$guard)){[void]$type.Methods.Remove($m);$m.Attributes=($m.Attributes -band (-bnot [Mono.Cecil.MethodAttributes]::MemberAccessMask)) -bor [Mono.Cecil.MethodAttributes]::Public;$ht.Methods.Add($m)}
        $field=[Mono.Cecil.FieldDefinition]::new('Paths',[Mono.Cecil.FieldAttributes]::Public -bor [Mono.Cecil.FieldAttributes]::Static,[Mono.Cecil.ArrayType]::new($hm.TypeSystem.String));$ht.Fields.Add($field)
        $fake=[Mono.Cecil.MethodDefinition]::new('GetLuaFiles',[Mono.Cecil.MethodAttributes]::Public -bor [Mono.Cecil.MethodAttributes]::Static,$field.FieldType);$ht.Methods.Add($fake)
        $fake.Body.GetILProcessor().Append([Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ldsfld,$field));$fake.Body.GetILProcessor().Append([Mono.Cecil.Cil.Instruction]::Create([Mono.Cecil.Cil.OpCodes]::Ret))
        foreach($i in $guard.Body.Instructions){if($i.Operand -eq $files){$i.Operand=$fake}}
        $hm.ModuleReferences.Add($native.PInvokeInfo.Module)
        foreach($m in @($native,$move,$guard,$fake)){
            $m.ReturnType=$hm.ImportReference($m.ReturnType)
            foreach($p in $m.Parameters){$p.ParameterType=$hm.ImportReference($p.ParameterType)}
            if($m.HasBody){foreach($v in $m.Body.Variables){$v.VariableType=$hm.ImportReference($v.VariableType)}
                foreach($i in $m.Body.Instructions){if($i.Operand -is [Mono.Cecil.MethodReference] -and $i.Operand.DeclaringType -ne $ht){$i.Operand=$hm.ImportReference($i.Operand)}}}
        }
        $harness.Write($HarnessDll)
    } finally {$harness.Dispose()}
    [pscustomobject]@{ChangedMethods=$changed;AddedMethods=@('HF_RequireLuaSources');Output=$OutputDll;Harness=$HarnessDll} | ConvertTo-Json -Depth 4
} finally {$assembly.Dispose();$resolver.Dispose()}
