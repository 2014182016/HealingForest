#!/bin/bash
# Plays the real FMClient, FMServer and FMRules together over a pretend engine with a virtual clock (world.lua): touches
# and windows, not pictures. Suites run side by side, each in its own temporary folder.
#   run.sh                 guide, flow, more, words (start screens),  walk (taps on the ground), press (press and let go, shop, attendance, talk, the peak), net (a broken connection, a save that fails), duo + duoend (two players), full (marks 95 and 60), monkey (12 x 5 random games)
#   run.sh guide flow      only these;  SRC=<folder> takes the three Lua files from another folder
cd "$(dirname "$0")/../../../.." || exit 1
D=output/tools/luarun; SRC=${SRC:-Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant}
MONO="C:/Program Files/Unity 2022.3.62f3/Editor/Data/MonoBleedingEdge/bin/mono.exe"
TMPD=$(mktemp -d); trap 'rm -rf "$TMPD"' EXIT
one() { # name, suite, first line
  local W=$TMPD/$1; mkdir -p "$W"
  for n in FMRules FMServer FMClient; do sed 's/\]\]/] ]/g; s/\r$//' "$SRC/$n.lua" > "$W/$n.lua"; done
  { echo "$3"; cat $D/play/world.lua $D/play/lib.lua "$D/play/$2.lua"; } > "$W/$1.lua"
  local M; M=$(cygpath -m "$W")
  timeout 100 "$MONO" $D/build/RunLua.exe "$1" "$M/FMRules.lua" "$M/$1.lua" --sources "$M/FMServer.lua" "$M/FMClient.lua" > "$W/out" 2>&1
  echo "$1: $(grep RESULT "$W/out" || echo "no result: $(tail -n 3 "$W/out" | cut -c1-300)")"; grep '^FAIL\|^marks.*fin day' "$W/out" | cut -c1-500
}
[ $# -eq 0 ] && set -- guide flow more words walk press net duo duoend full monkey
for s in "$@"; do case $s in
  full) for q in 95 60; do one full$q full "local QQ=$q" & done;;
  monkey) for k in ${MK:-$(seq 0 11)}; do one monkey$k monkey "local SA,SB=$((k*5+1)),$((k*5+5))" & done;;
  *) one $s $s "" &;; esac; done; wait
