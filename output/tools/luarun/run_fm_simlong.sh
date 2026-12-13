#!/bin/bash
# Long balance simulation (FMSimLong.lua): a locked Single camp until every neighbour has moved in, with a clock.
# Usage: bash output/tools/luarun/run_fm_sim.sh [variants.lua] [FMRules.lua]   (from the repository root)
#   variants.lua sets HF_SIM_VARIANTS = { { name, over = { ["nodeMax.fish"] = 2, ... }, tables = 1 }, ... } and HF_SIM_SEEDS
set -e
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; cd "$ROOT"
MONO="C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge"
BUILD="$ROOT/output/tools/luarun/build"; mkdir -p "$BUILD"
cp -u Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll "$BUILD/tolua.dll"
if [ ! -f "$BUILD/RunLua.exe" ] || [ "$ROOT/output/tools/luarun/RunLua.cs" -nt "$BUILD/RunLua.exe" ]; then
  "$MONO/bin/mono.exe" "$MONO/lib/mono/4.5/csc.exe" -nologo -out:"$BUILD/RunLua.exe" "$ROOT/output/tools/luarun/RunLua.cs"
fi
RULES="${2:-Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant/FMRules.lua}"
VARS=(); [ -n "$1" ] && VARS=("$1")
"$MONO/bin/mono.exe" "$BUILD/RunLua.exe" FMSimLong "${VARS[@]}" "$RULES" output/tools/luarun/FMSimLong.lua | grep -vE '^SHA256|^Isolated|^Engine' | sed 's/^PASS //'
