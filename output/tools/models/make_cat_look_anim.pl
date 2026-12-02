#!/usr/bin/perl
# The cats' look-around idle (2026-12-02, user: "주변을 둘러보는 Idle 애니메이션을 만들어줘").
# The Pspsps cats are Humanoid rigs, so the motion is written as muscle curves (neck and head only) and laid over
# whatever the base layer plays through a head-only AvatarMask:
#   Animations/Characters/HF3D_LookAround.anim   the clip (8 s loop: left, hold, right, hold, a short glance, front)
#   Animations/Characters/HF3D_HeadMask.mask     humanoid mask, Head part only (neck, head, eyes, jaw)
#   Animations/Characters/HF3D_Cat.controller    a copy of "Pspsps Animations Check" + bool "look" + layer "Look"
#                                                (override, weight 1, the mask; Empty <-> LookAround by the bool)
# and the ten cat prefabs Models/Characters/HF3D_chibi_0X are pointed at the new controller.
# Lua switches it with Animator:SetBool("look", ...) (FMView3D animate: it.flag / it.on).
# Usage (repository root): perl output/tools/models/make_cat_look_anim.pl   then bring the Editor to the front (import).
use strict; use warnings; use Digest::MD5 qw(md5_hex);
my $base = 'Assets/Vulcanus/MyAssets/HealingForest';
my $dir = "$base/Animations/Characters";
my $src = 'Assets/Vulcanus/MyAssets/ImportAssets/Suriyun/Animations/Pspsps Animations/Character Animations/Pspsps Animations Check.controller';
my $OLD = '8dd566a99c4e7d74ba1ca826f54d1b9c';   # Pspsps Animations Check.controller
sub guid { return md5_hex("hf3d|catlook|$_[0]") }
sub put { my ($path, $text) = @_; $text =~ s/\r?\n/\n/g; open(my $h, '>:raw', $path) or die "$path: $!"; print $h $text; close $h; print "wrote $path\n"; }
sub meta { my ($path, $guid, $main) = @_; put("$path.meta", "fileFormatVersion: 2\nguid: $guid\nNativeFormatImporter:\n  externalObjects: {}\n  mainObjectFileID: $main\n  userData: \n  assetBundleName: \n  assetBundleVariant: \n"); }
mkdir $dir unless -d $dir;
unless (-f "$dir.meta") { put("$dir.meta", "fileFormatVersion: 2\nguid: " . guid('dir') . "\nfolderAsset: yes\nDefaultImporter:\n  externalObjects: {}\n  userData: \n  assetBundleName: \n  assetBundleVariant: \n"); }

# ---- the clip: muscle -> [time, value] keys (flat tangents: every key is eased into and out of) ----
my $LEN = 8;
my @turn = ([0, 0], [.5, 0], [1.3, .8], [2.3, .8], [3.0, 0], [3.5, -.85], [4.5, -.85], [5.1, -.15], [5.6, .4], [6.2, .4], [7.0, 0], [8, 0]);
my %curves = (
    'Head Turn Left-Right' => \@turn,
    'Neck Turn Left-Right' => [map { [$_->[0], $_->[1] * .55] } @turn],
    'Head Nod Down-Up'     => [[0, 0], [.5, 0], [1.3, .18], [2.3, .12], [3.0, 0], [3.5, .1], [4.5, .2], [5.1, 0], [5.6, -.25], [6.2, -.2], [7.0, 0], [8, 0]],
    'Head Tilt Left-Right' => [[0, 0], [.5, 0], [1.3, .15], [2.3, .2], [3.0, 0], [3.5, -.15], [4.5, -.2], [5.1, 0], [5.6, .12], [6.2, .1], [7.0, 0], [8, 0]],
    'Neck Nod Down-Up'     => [[0, 0], [1.3, .08], [3.0, 0], [4.5, .1], [5.6, -.1], [7.0, 0], [8, 0]],
);
sub curve {
    my ($name) = @_; my $s = "  - curve:\n      serializedVersion: 2\n      m_Curve:\n";
    for my $k (@{$curves{$name}}) {
        $s .= "      - serializedVersion: 3\n        time: $k->[0]\n        value: $k->[1]\n        inSlope: 0\n        outSlope: 0\n        tangentMode: 0\n        weightedMode: 0\n        inWeight: 0.33333334\n        outWeight: 0.33333334\n";
    }
    return $s . "      m_PreInfinity: 2\n      m_PostInfinity: 2\n      m_RotationOrder: 4\n    attribute: $name\n    path: \n    classID: 95\n    script: {fileID: 0}\n";
}
my $all = join('', map { curve($_) } sort keys %curves);
put("$dir/HF3D_LookAround.anim", <<"EOF");
%YAML 1.1
%TAG !u! tag:unity3d.com,2011:
--- !u!74 &7400000
AnimationClip:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Name: HF3D_LookAround
  serializedVersion: 6
  m_Legacy: 0
  m_Compressed: 0
  m_UseHighQualityCurve: 1
  m_RotationCurves: []
  m_CompressedRotationCurves: []
  m_EulerCurves: []
  m_PositionCurves: []
  m_ScaleCurves: []
  m_FloatCurves:
$all  m_PPtrCurves: []
  m_SampleRate: 30
  m_WrapMode: 0
  m_Bounds:
    m_Center: {x: 0, y: 0, z: 0}
    m_Extent: {x: 0, y: 0, z: 0}
  m_ClipBindingConstant:
    genericBindings: []
    pptrCurveMapping: []
  m_AnimationClipSettings:
    serializedVersion: 2
    m_AdditiveReferencePoseClip: {fileID: 0}
    m_AdditiveReferencePoseTime: 0
    m_StartTime: 0
    m_StopTime: $LEN
    m_OrientationOffsetY: 0
    m_Level: 0
    m_CycleOffset: 0
    m_HasAdditiveReferencePose: 0
    m_LoopTime: 1
    m_LoopBlend: 0
    m_LoopBlendOrientation: 0
    m_LoopBlendPositionY: 0
    m_LoopBlendPositionXZ: 0
    m_KeepOriginalOrientation: 0
    m_KeepOriginalPositionY: 1
    m_KeepOriginalPositionXZ: 0
    m_HeightFromFeet: 0
    m_Mirror: 0
  m_EditorCurves:
$all  m_EulerEditorCurves: []
  m_HasGenericRootTransform: 0
  m_HasMotionFloatCurves: 0
  m_Events: []
EOF
meta("$dir/HF3D_LookAround.anim", guid('clip'), 7400000);

# ---- the mask: 13 humanoid parts (Root, Body, Head, legs, arms, fingers, IK), only Head on ----
my @parts = (0) x 13; $parts[2] = 1;
my $bits = join('', map { $_ ? '01000000' : '00000000' } @parts);
put("$dir/HF3D_HeadMask.mask", "%YAML 1.1\n%TAG !u! tag:unity3d.com,2011:\n--- !u!319 &31900000\nAvatarMask:\n  m_ObjectHideFlags: 0\n  m_CorrespondingSourceObject: {fileID: 0}\n  m_PrefabInstance: {fileID: 0}\n  m_PrefabAsset: {fileID: 0}\n  m_Name: HF3D_HeadMask\n  m_Mask: $bits\n  m_Elements: []\n");
meta("$dir/HF3D_HeadMask.mask", guid('mask'), 31900000);

# ---- the controller: the asset's own, plus the parameter, the layer and its little state machine ----
open(my $h, '<:raw', $src) or die "$src: $!"; my $c = do { local $/; <$h> }; close $h; $c =~ s/\r\n/\n/g;
my ($SM, $EMPTY, $LOOK, $T_ON, $T_OFF) = (1107990001, 1102990001, 1102990002, 1101990001, 1101990002);
$c =~ s/  m_Name: Pspsps Animations Check\n/  m_Name: HF3D_Cat\n/ or die 'name';
$c =~ s/(    m_DefaultInt: 11\n    m_DefaultBool: 0\n    m_Controller: \{fileID: 9100000\}\n)/$1  - m_Name: look\n    m_Type: 4\n    m_DefaultFloat: 0\n    m_DefaultInt: 0\n    m_DefaultBool: 0\n    m_Controller: {fileID: 9100000}\n/ or die 'parameter';
my $mask = guid('mask'); my $clip = guid('clip');
my $layer = "  - serializedVersion: 5\n    m_Name: Look\n    m_StateMachine: {fileID: $SM}\n    m_Mask: {fileID: 31900000, guid: $mask, type: 2}\n    m_Motions: []\n    m_Behaviours: []\n    m_BlendingMode: 0\n    m_SyncedLayerIndex: -1\n    m_DefaultWeight: 1\n    m_IKPass: 0\n    m_SyncedLayerAffectsTiming: 0\n    m_Controller: {fileID: 9100000}\n";
$c =~ s/(    m_Name: Base Layer\n    m_StateMachine: \{fileID: 110710218\}\n(?:    [^\n]*\n)*?    m_Controller: \{fileID: 9100000\}\n)/$1$layer/ or die 'layer';
sub state {
    my ($id, $name, $motion, $tr, $y) = @_;
    return "--- !u!1102 &$id\nAnimatorState:\n  serializedVersion: 5\n  m_ObjectHideFlags: 1\n  m_CorrespondingSourceObject: {fileID: 0}\n  m_PrefabInstance: {fileID: 0}\n  m_PrefabAsset: {fileID: 0}\n  m_Name: $name\n  m_Speed: 1\n  m_CycleOffset: 0\n  m_Transitions:\n  - {fileID: $tr}\n  m_StateMachineBehaviours: []\n  m_Position: {x: 300, y: $y, z: 0}\n  m_IKOnFeet: 0\n  m_WriteDefaultValues: 1\n  m_Mirror: 0\n  m_SpeedParameterActive: 0\n  m_MirrorParameterActive: 0\n  m_CycleOffsetParameterActive: 0\n  m_TimeParameterActive: 0\n  m_Motion: $motion\n  m_Tag: \n  m_SpeedParameter: \n  m_MirrorParameter: \n  m_CycleOffsetParameter: \n  m_TimeParameter: \n";
}
sub trans {
    my ($id, $mode, $dst) = @_;   # mode 1: the bool is true, 2: it is false
    return "--- !u!1101 &$id\nAnimatorStateTransition:\n  m_ObjectHideFlags: 1\n  m_CorrespondingSourceObject: {fileID: 0}\n  m_PrefabInstance: {fileID: 0}\n  m_PrefabAsset: {fileID: 0}\n  m_Name: \n  m_Conditions:\n  - m_ConditionMode: $mode\n    m_ConditionEvent: look\n    m_EventTreshold: 0\n  m_DstStateMachine: {fileID: 0}\n  m_DstState: {fileID: $dst}\n  m_Solo: 0\n  m_Mute: 0\n  m_IsExit: 0\n  serializedVersion: 3\n  m_TransitionDuration: 0.35\n  m_TransitionOffset: 0\n  m_ExitTime: 0\n  m_HasExitTime: 0\n  m_HasFixedDuration: 1\n  m_InterruptionSource: 0\n  m_OrderedInterruption: 1\n  m_CanTransitionToSelf: 0\n";
}
$c .= "\n" unless $c =~ /\n\z/;
$c .= state($EMPTY, 'LookOff', '{fileID: 0}', $T_ON, 100) . state($LOOK, 'LookAround', "{fileID: 7400000, guid: $clip, type: 2}", $T_OFF, 200)
    . trans($T_ON, 1, $LOOK) . trans($T_OFF, 2, $EMPTY)
    . "--- !u!1107 &$SM\nAnimatorStateMachine:\n  serializedVersion: 5\n  m_ObjectHideFlags: 1\n  m_CorrespondingSourceObject: {fileID: 0}\n  m_PrefabInstance: {fileID: 0}\n  m_PrefabAsset: {fileID: 0}\n  m_Name: Look\n  m_ChildStates:\n  - serializedVersion: 1\n    m_State: {fileID: $EMPTY}\n    m_Position: {x: 300, y: 100, z: 0}\n  - serializedVersion: 1\n    m_State: {fileID: $LOOK}\n    m_Position: {x: 300, y: 200, z: 0}\n  m_ChildStateMachines: []\n  m_AnyStateTransitions: []\n  m_EntryTransitions: []\n  m_StateMachineTransitions: {}\n  m_StateMachineBehaviours: []\n  m_AnyStatePosition: {x: 50, y: 20, z: 0}\n  m_EntryPosition: {x: 50, y: 120, z: 0}\n  m_ExitPosition: {x: 800, y: 120, z: 0}\n  m_ParentStateMachinePosition: {x: 800, y: 20, z: 0}\n  m_DefaultState: {fileID: $EMPTY}\n";
put("$dir/HF3D_Cat.controller", $c);
meta("$dir/HF3D_Cat.controller", guid('controller'), 9100000);

# ---- the cats use it (and the generator of the cat prefabs, so a regeneration keeps it) ----
my $new = guid('controller'); my $n = 0;
for my $p (glob("$base/Models/Characters/HF3D_chibi_*.prefab"), 'output/tools/models/make_character_prefabs.ps1') {
    open(my $f, '<:raw', $p) or die "$p: $!"; my $t = do { local $/; <$f> }; close $f;
    my $k = ($t =~ s/guid: $OLD/guid: $new/g);
    if ($k) { open($f, '>:raw', $p) or die; print $f $t; close $f; $n++; }
}
print "controller $new set in $n files\n";
