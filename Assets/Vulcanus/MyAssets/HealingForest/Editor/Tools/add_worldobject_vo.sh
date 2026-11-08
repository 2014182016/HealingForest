#!/bin/bash
# Adds the ZammySmith WorldGameObjectVo MonoBehaviour (same block as KawaiiLand tiles) to the GameObject that owns the prefab's collider.
p="$1"
tmp=$(mktemp); tr -d '\r' < "$p" > "$tmp"
cid=$(awk '/^--- !u!(65|64|135|136) /{c=1;next} c&&/m_GameObject: \{fileID:/{match($0,/fileID: [0-9]+/);print substr($0,RSTART+8,RLENGTH-8);exit}' "$tmp")
[ -z "$cid" ] && { echo "no collider GO: $p"; rm "$tmp"; exit 1; }
new=$(( (RANDOM<<45) ^ (RANDOM<<30) ^ (RANDOM<<15) ^ RANDOM )); new=${new#-}
grep -q "&$new\$" "$tmp" && { echo "id clash"; exit 1; }
awk -v G="$cid" -v N="$new" '
  $0=="--- !u!1 &"G {ingo=1}
  /^--- / && $0!="--- !u!1 &"G {ingo=0}
  {print}
  ingo && /^  - component:/ {last=NR}
  ingo && /^  m_Layer:/ && !done {}
' "$tmp" > /dev/null
# insert component line after the last "- component" line of that GameObject
awk -v G="$cid" -v N="$new" '
  {lines[NR]=$0}
  END{
    for(i=1;i<=NR;i++){ if(lines[i]=="--- !u!1 &"G){s=i;break} }
    for(i=s+1;i<=NR;i++){ if(lines[i] ~ /^--- /)break; if(lines[i] ~ /^  - component:/)l=i }
    for(i=1;i<=NR;i++){ print lines[i]; if(i==l) print "  - component: {fileID: " N "}" }
    print "--- !u!114 &" N
    print "MonoBehaviour:"
    print "  m_ObjectHideFlags: 0"
    print "  m_CorrespondingSourceObject: {fileID: 0}"
    print "  m_PrefabInstance: {fileID: 0}"
    print "  m_PrefabAsset: {fileID: 0}"
    print "  m_GameObject: {fileID: " G "}"
    print "  m_Enabled: 1"
    print "  m_EditorHideFlags: 0"
    print "  m_Script: {fileID: -418092222, guid: 8ac59772327e27a41b98b1bc5f1c9381, type: 3}"
    print "  m_Name: "
    print "  m_EditorClassIdentifier: "
    print "  _uiType: 1"
    print "  _parent: {fileID: 0}"
    print "  _children: []"
    print "  _networkMode: 0"
    print "  _tags: []"
  }' "$tmp" | sed 's/$/\r/' > "$p"
rm "$tmp"
echo "ok $(basename "$p") go=$cid vo=$new"
