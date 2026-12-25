#!/bin/bash
cd "$(dirname "$0")/../../.." || exit 1; mkdir -p output/tools/luaedit/w/out
for f in FMRules FMServer FMView3D FMClient; do sed 's/\r$//' Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant/$f.lua > output/tools/luaedit/w/$f.lua; done; wc -l output/tools/luaedit/w/*.lua | tail -1
