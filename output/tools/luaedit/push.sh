#!/bin/bash
# puts the working copies that differ into the project through the Editor (its window to the front first)
cd "$(dirname "$0")/../../.." || exit 1; ROOT=$(cygpath -m "$PWD"); D=Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant; W=output/tools/luaedit/w/out
powershell -NoProfile -ExecutionPolicy Bypass -File output/tools/luaedit/front.ps1 | grep -c isPlaying
for f in FMRules FMServer FMView3D FMClient; do cmp -s $W/$f.lua $D/$f.lua && continue
  echo "$f $(timeout 100 powershell -NoProfile -ExecutionPolicy Bypass -File output/tools/push_lua.ps1 -File "$ROOT/$W/$f.lua" -Asset "$D/$f.lua" 2>/dev/null | tr '\n' ' ')"; cmp $W/$f.lua $D/$f.lua && echo same; done
