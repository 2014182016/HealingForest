#!/bin/bash
# Isolated Lua 5.3 run of CRCampingTests over the project's own tolua.dll (same contract as Tests/Legacy/run_foundation_tests.py).
# Build once with Unity's bundled Mono (32-bit): uses Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll.
# Usage: bash output/tools/luarun/run_camping_tests.sh   (from the repository root)
set -e
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; cd "$ROOT"
MONO="C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge"
BUILD="$ROOT/output/tools/luarun/build"; mkdir -p "$BUILD"
cp -u Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll "$BUILD/tolua.dll"
if [ ! -f "$BUILD/RunLua.exe" ] || [ "$ROOT/output/tools/luarun/RunLua.cs" -nt "$BUILD/RunLua.exe" ]; then
  "$MONO/bin/mono.exe" "$MONO/lib/mono/4.5/csc.exe" -nologo -out:"$BUILD/RunLua.exe" "$ROOT/output/tools/luarun/RunLua.cs"
fi
B=Assets/Vulcanus/MyAssets/HealingForest
"$MONO/bin/mono.exe" "$BUILD/RunLua.exe" CRCampingTests $B/Scripts/Core/FrameworkSupport.lua $B/Scripts/Network/StateStore.lua $B/Scripts/Network/CommandLedger.lua $B/Scripts/Cooking/FoodItem.lua $B/Scripts/Cooking/CookingStation.lua $B/Scripts/Cooking/Order.lua $B/Scripts/Cooking/ServingService.lua $B/Scripts/Restaurant/CRCookingRules.lua $B/Scripts/Restaurant/CRCampingSession.lua $B/Tests/Gameplay/CRCampingTests.lua
