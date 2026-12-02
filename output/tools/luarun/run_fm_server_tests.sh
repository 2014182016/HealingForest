#!/bin/bash
# Isolated Lua 5.3 run of FMServerTests (FMServer over a pretend engine and DataStore: saved camps, room owners) over the project's own tolua.dll.
# Usage: bash output/tools/luarun/run_fm_server_tests.sh   (from the repository root)
set -e
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; cd "$ROOT"
MONO="C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge"
BUILD="$ROOT/output/tools/luarun/build"; mkdir -p "$BUILD"
cp -u Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll "$BUILD/tolua.dll"
if [ ! -f "$BUILD/RunLua.exe" ] || [ "$ROOT/output/tools/luarun/RunLua.cs" -nt "$BUILD/RunLua.exe" ]; then
  "$MONO/bin/mono.exe" "$MONO/lib/mono/4.5/csc.exe" -nologo -out:"$BUILD/RunLua.exe" "$ROOT/output/tools/luarun/RunLua.cs"
fi
B=Assets/Vulcanus/MyAssets/HealingForest
"$MONO/bin/mono.exe" "$BUILD/RunLua.exe" FMServerTests $B/Scripts/Restaurant/FMRules.lua $B/Tests/Gameplay/FMServerTests.lua --sources $B/Scripts/Restaurant/FMServer.lua
