# 2026-11-23 (after patch_water_turn.ps1): turning the view by a drag is one function, used by the right mouse button
# and by a left drag while Left Shift is held (the Input Setting action "Action 1"), in case the right button's events
# do not arrive. Usage: perl patch_turn_keys.pl FMClient.lua   (in place)
use strict; undef $/;
my $path = $ARGV[0]; open my $f, '<:raw', $path or die; my $t = <$f>; close $f;
sub rep { my ($old, $new) = @_; my $i = index($t, $old); die "MISMATCH: " . substr($old, 0, 60) . "\n" if $i < 0 || index($t, $old, $i + 1) >= 0; substr($t, $i, length($old)) = $new; }

rep(<<'OLD', <<'NEW');
    if action == "AdditionalAction1" then
        if edge == sg.ButtonState.Press then
            V.turn = (R3 and R3.Turn and S and not V.off and not V.menu and not V.panel) and { x = position.x, y = position.y } or nil
        elseif edge == sg.ButtonState.Drag and V.turn and R3 then
            local k = (G.k and G.k > 0) and G.k or 1
            R3.Turn((position.x - V.turn.x) / k * .344, (V.turn.y - position.y) / k * .143)
            V.turn.x, V.turn.y = position.x, position.y
        elseif edge == sg.ButtonState.Release then V.turn = nil end
        return
    end
    if action ~= "Touch" or V.off or not this.Root or not this.Root.rectTransform then return end
OLD
    if action == "AdditionalAction1" then A.turnDrag(edge, position); return end
    if action ~= "Touch" or V.off or not this.Root or not this.Root.rectTransform then return end
    -- the same with the left button while Left Shift is held
    if V.turnKey or (V.turn and V.turn.left) then
        A.turnDrag(edge, position); if V.turn then V.turn.left = true end
        return
    end
NEW

rep(<<'OLD', <<'NEW');
function this.OnPointer(action, edge, position, pid)
OLD
-- a drag that turns the view: across = round the camp, up and down = the tilt (prototype R3.rotate)
function A.turnDrag(edge, position)
    if edge == sg.ButtonState.Press then
        V.turn = (R3 and R3.Turn and S and not V.off and not V.menu and not V.panel) and { x = position.x, y = position.y } or nil
    elseif edge == sg.ButtonState.Drag and V.turn and R3 then
        local k = (G.k and G.k > 0) and G.k or 1
        R3.Turn((position.x - V.turn.x) / k * .344, (V.turn.y - position.y) / k * .143)
        V.turn.x, V.turn.y = position.x, position.y
    elseif edge == sg.ButtonState.Release then V.turn = nil end
end
function this.OnPointer(action, edge, position, pid)
NEW

rep(<<'OLD', <<'NEW');
    if edge == sg.ButtonState.Press and (action == "StarExchange5" or action == "Action 2") then
OLD
    -- Left Shift (the Input Setting action "Action 1") held: a left drag turns the view instead of moving it
    if action == "Action 1" then V.turnKey = edge == sg.ButtonState.Press or (edge ~= sg.ButtonState.Release and V.turnKey) or false; return end
    if edge == sg.ButtonState.Press and (action == "StarExchange5" or action == "Action 2") then
NEW
open my $o, '>:raw', $path or die; print $o $t; close $o; print "patched\n";
