# prints a shader graph's nodes, wires, properties and target settings
use strict; local $/; my $t=<>; my %n; my %s;
for my $b (split /\n\}\s*\n+(?=\{)/, $t) {
  my ($ty,$id)=$b=~/"m_Type":\s*"([^"]+)",\s*"m_ObjectId":\s*"(\w+)"/ or next; $ty=~s/.*\.//;
  my ($nm)=$b=~/"m_Name":\s*"([^"]*)"/; my ($sp)=$b=~/"m_Space":\s*(\d+)/; my ($d)=$b=~/"m_SerializedDescriptor":\s*"([^"]*)"/;
  my ($pr)=$b=~/"m_Property":\s*\{\s*"m_Id":\s*"(\w+)"/; my ($rn)=$b=~/"m_DefaultReferenceName":\s*"([^"]*)"/; my ($on)=$b=~/"m_OverrideReferenceName":\s*"([^"]*)"/; my ($v)=$b=~/"m_Value":\s*(\{[^}]*\}|[^,\n]+)/; $v=~s/\s+//g if $v;
  if($ty=~/Node$/){ $n{$id}="$ty ".($d//$nm//'').(defined $sp?" space=$sp":"").($pr?" prop=".substr($pr,0,6):""); }
  elsif($ty=~/ShaderProperty$|Property$/){ print "PROP ".substr($id,0,6)." $ty '$nm' ref=".($on||$rn||'')." v=".($v//'')."\n"; }
  elsif($ty=~/Target$/){ for my $k (qw(m_SurfaceType m_AlphaMode m_ZWriteControl m_ZTestMode m_RenderFace m_AlphaClip m_AllowMaterialOverride)){ print "TARGET $ty $k=$1\n" if $b=~/"$k":\s*(\w+)/ } }
  elsif($ty=~/SubTarget$/){ print "SUB $ty\n" }
}
print "NODE ".substr($_,0,6)." $n{$_}\n" for sort keys %n;
while($t=~/"m_OutputSlot":\s*\{\s*"m_Node":\s*\{\s*"m_Id":\s*"(\w+)"\s*\},\s*"m_SlotId":\s*(\d+)\s*\},\s*"m_InputSlot":\s*\{\s*"m_Node":\s*\{\s*"m_Id":\s*"(\w+)"\s*\},\s*"m_SlotId":\s*(\d+)/g){ print "WIRE ".substr($1,0,6)." ".($n{$1}//'?')."[$2] -> ".($n{$3}//'?')."[$4]\n" }
