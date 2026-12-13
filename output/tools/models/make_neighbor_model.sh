#!/bin/bash
# Turns a Tripo rigged FBX ("Mixamo" export, unzipped) into a Unity neighbour model (2026-12-07):
#   AIGenerated/Models/Neighbors/<id>/HF3D_nb_<id>.fbx  Humanoid, avatar made from the model, bones mapped by Unity
#   HF3D_nb_<id>_base.png + HF3D_nb_<id>.mat           matte material with the colour picture only (Tripo's normal PNG
#                                                       imports as a plain texture and blotches the shading)
#   HF3D_nb_<id>.prefab                                 variant of the FBX with a WorldObject on its root
# The FBX's own material (tripo_mat_<first 8 of the convert id>) is remapped to the .mat in the FBX .meta.
# Usage: make_neighbor_model.sh <id> <unzipped Tripo export folder | Meshy rigged .fbx>
# Meshy (2026-12-10): one FBX with the textures inside; the base colour (first embedded PNG) is written out with
# fbx_embedded_png.ps1 and the FBX material is the one named in the file (Material_0 / Material).
# Then: bring Unity forward (import), instantiate the prefab under HF3D_World/HF3D_Sources, set its Animator Controller
# (HF3D_Cat.controller) and Apply Root Motion off with the Editor MCP.
set -e
id=$1; src=$2
repo=/c/Users/user/Documents/GitHub/HealingForest
dst=$repo/Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/Models/Neighbors/$id
newg() { powershell -NoProfile -Command "[guid]::NewGuid().ToString('N')"; }
if [ -f "$src" ]; then
  fbx=$src; tmp=$(mktemp -d); here=$(cd "$(dirname "$0")" && pwd)
  out=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$here/fbx_embedded_png.ps1")" -Fbx "$(cygpath -w "$fbx")" -OutDir "$(cygpath -w "$tmp")")
  mat=$(echo "$out" | sed -n "s/^MAT //p" | sed "s/[^A-Za-z0-9_.]//g" | head -1); base=$tmp/png0.png
else
  fbx=$(ls "$src"/*.fbx | head -1); base=$(ls "$src"/*.fbm/*_basecolor.png | head -1)
  conv=$(basename "$fbx" .fbx); mat="tripo_mat_${conv#tripo_convert_}"; mat=${mat:0:18}
fi
grep -a -q "$mat" "$fbx" || { echo "material name $mat not in fbx"; exit 1; }
mkdir -p "$dst"
cp "$fbx" "$dst/HF3D_nb_$id.fbx"; cp "$base" "$dst/HF3D_nb_${id}_base.png"
G=$(newg); TG=$(newg); MG=$(newg); PG=$(newg)
# a full 2D texture meta (a guid-only meta imported the square picture as a Cube texture, 2026-12-07)
[ -f "$dst/HF3D_nb_${id}_base.png.meta" ] || sed -e "s/^guid: .*/guid: $TG/" \
  "$repo/Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/Models/Neighbors/rabbit/tripo_convert_361ed774-44a1-4fbb-8bc3-5e400a21bac5.fbm/6ee169cb-74dd-450b-b568-4084b32e9993_basecolor.png.meta" > "$dst/HF3D_nb_${id}_base.png.meta"
TG=$(grep -o 'guid: [0-9a-f]*' "$dst/HF3D_nb_${id}_base.png.meta" | cut -d' ' -f2)
sed -e "s/m_Name: HF3D_table/m_Name: HF3D_nb_$id/" -e "s/guid: 1543d1b295aedcc4fbf16a8d972dfa0c/guid: $TG/g" \
  $repo/Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/Models/Camp3D/table/Materials/HF3D_table.mat > "$dst/HF3D_nb_$id.mat"
[ -f "$dst/HF3D_nb_$id.mat.meta" ] || printf "fileFormatVersion: 2\nguid: $MG\nNativeFormatImporter:\n  externalObjects: {}\n  mainObjectFileID: 2100000\n  userData: \n  assetBundleName: \n  assetBundleVariant: \n" > "$dst/HF3D_nb_$id.mat.meta"
MG=$(grep -o 'guid: [0-9a-f]*' "$dst/HF3D_nb_$id.mat.meta" | cut -d' ' -f2)
R=$repo/Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/Models/Neighbors/rabbit
[ -f "$dst/HF3D_nb_$id.fbx.meta" ] && G=$(grep -o '^guid: [0-9a-f]*' "$dst/HF3D_nb_$id.fbx.meta" | cut -d' ' -f2)
sed -e "s/^guid: .*/guid: $G/" -e "s/name: tripo_mat_[0-9a-f]*/name: $mat/" -e "s/second: {fileID: 2100000, guid: [0-9a-f]*, type: 2}/second: {fileID: 2100000, guid: $MG, type: 2}/" \
  "$R/HF3D_nb_rabbit.fbx.meta" > "$dst/HF3D_nb_$id.fbx.meta"
sed -e "s/a6604817271247ebacd680d3ff144f16/$G/g" -e "s/value: HF3D_nb_rabbit/value: HF3D_nb_$id/" "$R/HF3D_nb_rabbit.prefab" > "$dst/HF3D_nb_$id.prefab"
[ -f "$dst/HF3D_nb_$id.prefab.meta" ] || printf "fileFormatVersion: 2\nguid: $PG\nPrefabImporter:\n  externalObjects: {}\n  userData: \n  assetBundleName: \n  assetBundleVariant: \n" > "$dst/HF3D_nb_$id.prefab.meta"
echo "made $dst (material $mat)"; ls "$dst"
