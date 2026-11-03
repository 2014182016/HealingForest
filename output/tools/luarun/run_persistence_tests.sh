#!/bin/bash
# Isolated Lua 5.3 run of CRPersistenceTests (profile records, gateway, repository, server bootstrap harness).
# Same runner as run_camping_tests.sh; CRServerBootstrap.lua is passed after --sources as text for the RPC harness.
# Usage: bash output/tools/luarun/run_persistence_tests.sh   (from the repository root)
set -e
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; cd "$ROOT"
MONO="C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge"
BUILD="$ROOT/output/tools/luarun/build"; mkdir -p "$BUILD"
cp -u Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll "$BUILD/tolua.dll"
if [ ! -f "$BUILD/RunLua.exe" ] || [ "$ROOT/output/tools/luarun/RunLua.cs" -nt "$BUILD/RunLua.exe" ]; then
  "$MONO/bin/mono.exe" "$MONO/lib/mono/4.5/csc.exe" -nologo -out:"$BUILD/RunLua.exe" "$ROOT/output/tools/luarun/RunLua.cs"
fi
B=Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant
"$MONO/bin/mono.exe" "$BUILD/RunLua.exe" CRPersistenceTests $B/CRDataRules.lua $B/CRRestaurantState.lua $B/CRPlayerState.lua $B/CRVisitSessionState.lua $B/CRWorkState.lua $B/CRActionPolicy.lua $B/CRRecipeCatalog.lua $B/CRCommandGuard.lua $B/CRServicePorts.lua $B/CRProfileRecords.lua $B/CRProfileGateway.lua $B/CRProfileRepository.lua Assets/Vulcanus/MyAssets/HealingForest/Tests/Gameplay/CRPersistenceTests.lua --sources $B/CRServerBootstrap.lua
