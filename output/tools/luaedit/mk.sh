#!/bin/bash
cd "$(dirname "$0")/w" || exit 1; mkdir -p out
for f in FMRules FMServer FMView3D FMClient; do awk '{sub(/\r$/,"");printf "%s\r\n",$0}' $f.lua > out/$f.lua; done
"../../../../Packages/com.unity.china.luaframework/ByteCode/luac.exe" -p FMClient.lua FMRules.lua FMServer.lua FMView3D.lua && echo syntax ok; rm -f luac.out
