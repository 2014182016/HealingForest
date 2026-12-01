#!/bin/bash
# take the one new Tripo export from Downloads and name it: take_tripo.sh <name>  (models land in output/art/models_char)
n=$(ls ~/Downloads/tripo_convert_*.glb 2>/dev/null | wc -l)
if [ "$n" != "1" ]; then echo "expected 1 export, found $n"; ls ~/Downloads/tripo_convert_*.glb 2>/dev/null; exit 1; fi
mv ~/Downloads/tripo_convert_*.glb "/c/Users/user/Documents/GitHub/HealingForest/output/art/models_char/$1.glb" && echo "$1 $(stat -c %s /c/Users/user/Documents/GitHub/HealingForest/output/art/models_char/$1.glb)"
