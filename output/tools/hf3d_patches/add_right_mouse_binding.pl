# 2026-11-23: gives the Input Setting action "AdditionalAction1" (keyboard T) a second binding, the right mouse button
# ("Mouse Button 2"), so the game can turn the camera by a right-button drag. The Editor MCP tool set_input_binding only
# changes keyboard keys, so the asset text is edited (the same shape as the "Touch" action's MouseButton binding).
# Usage: perl add_right_mouse_binding.pl <asset> <new binding rid> <new kind rid>     (the Editor must reimport the file)
use strict; undef $/;
my ($path, $rb, $rk) = @ARGV; open my $f, '<:raw', $path or die "open $path"; my $t = <$f>; close $f;
my $nl = $t =~ /\r\n/ ? "\r\n" : "\n";
die "already there\n" if $t =~ /name: TurnMouse/;
die "rid in use\n" if index($t, "rid: $rb") >= 0 || index($t, "rid: $rk") >= 0;
# the action's binding list
$t =~ s/(        actionName: AdditionalAction1\r?\n        actionType: 1\r?\n        ignoreLock: 0\r?\n        bindingList:\r?\n        - rid: (\d+)\r?\n)/$1 . "        - rid: $rb$nl"/e or die "no action\n";
my $first = $2;
# the new binding and its kind, put after the first binding's own entry
my $add = join($nl,
  "    - rid: $rb",
  "      type: {class: ButtonBinding, ns: GameFramework.Runtime.Framework, asm: GameFramework.Runtime}",
  "      data:",
  "        name: TurnMouse",
  "        _pressed: 1",
  "        _released: 0",
  "        _kindData:",
  "          rid: $rk",
  "    - rid: $rk",
  "      type: {class: InputMouseKindData, ns: GameFramework.Runtime.Framework, asm: GameFramework.Runtime}",
  "      data:",
  "        _button: Mouse Button 2", "");
my $at = index($t, "    - rid: $first$nl      type: {class: ButtonBinding"); die "no first binding entry\n" if $at < 0;
substr($t, $at, 0) = $add;
open my $o, '>:raw', $path or die; print $o $t; close $o; print "added to $path (before binding $first)\n";
