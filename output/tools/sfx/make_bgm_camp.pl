#!/usr/bin/perl
# Renders the camp's two tunes, day and night (the mini-games' own tunes were taken out 2026-12-23, user: "그냥 미니게임
# BGM을 없애고, 낮 / 밤 BGM만 남겨줘"; the camp's tune now plays on under a mini-game). They were rewritten 2026-12-23 (user: "힐링포레스트 브금을 동물의 숲처럼
# 바꿔줘", then, pointing at that game's opening theme: "이걸 참고해서 다시 만들어줘. 그놈의 실로폰 그만 써"; heard in the
# prototype artifact first, then "재미스미스에 적용하고"). Only the manner is borrowed (a strummed guitar, a whistled tune,
# handclaps): both tunes are written for this camp and no melody is taken from any game. They use NO mallets or bells
# (no xylophone, marimba, glockenspiel, vibraphone, music box, toy piano). They are the prototype's DAY3 / NIGHT3,
# dayStep / nightStep, note for note.
#   HF_Bgm_Day    "모닥불 가는 길"  100 beats a minute, G major, sixteen bars (G G C C | G Em7 Am7 D7 | C D Bm7 Em7 |
#                 C D7 G G). A guitar strums down-down-up-up-down-up, an upright bass plays root and fifth, a soft kick,
#                 handclaps on two and four and a shaker keep time. A whistle takes the first half and an accordion the
#                 second over a quiet pad; the second round they swap. Two rounds (76.8 s).
#   HF_Bgm_Night  "별 헤는 밤"  70 beats a minute, G major, eight bars (Gmaj7 Em7 Cmaj7 D | Gmaj7 Bm7 Cmaj7 D). A
#                 fingerpicked guitar over a soft pad and a slow bass; a breathy flute takes the tune, then the guitar
#                 plays it alone; crickets and the wind carry on. Two rounds (54.9 s).
# The melodies are written out note by note (mel: bar -> [[step in the bar, note, length in steps]]).
# Everything is written round the loop and the room echo is worked out round it, so the files repeat without a seam.
# 44.1 kHz, 16-bit, mono.   Usage: perl output/tools/sfx/make_bgm_camp.pl <output folder> [day|night|mallow|fin]
use strict; use warnings;
my $dir = shift or die "usage: make_bgm_camp.pl <output folder> [day|night]\n";
my %only = map { $_ => 1 } @ARGV;
my $SR = 44100; my $TAU = 6.28318530717959;
my ($N, @buf, $seed); our $TR = 0;   # $TR: a tune written in C is moved to its key by this many half-steps
sub midi { return 440 * 2 ** (($_[0] + $TR - 69) / 12) }
sub brnd { $seed = ($seed * 16807) % 2147483647; return $seed / 2147483647 }

# one note (the prototype's note()): wave, pitch, start, length, volume, attack, low-pass, pitch drop, vibrato, hold
sub note { my (%o) = @_;
  my ($t0, $f, $d, $v) = ($o{t}, $o{f}, $o{d}, $o{v}); my $at = $o{a} || .005; my $lp = $o{lp} || 6000;
  my @har = ([1, 1]);
  my $wv = $o{w} || 'sine';
  if ($wv eq 'triangle') { @har = (); my $sg = 1; for (my $h = 1; $h <= 9; $h += 2) { push @har, [$h, $sg * .8106 / ($h * $h)]; $sg = -$sg } }
  elsif ($wv eq 'square') { @har = (); for (my $h = 1; $h <= 15 && $h * $f < 16000; $h += 2) { push @har, [$h, 1.2732 / $h] } }
  elsif ($wv eq 'sawtooth') { @har = (); for (my $h = 1; $h <= 16 && $h * $f < 16000; $h++) { push @har, [$h, ($h % 2 ? 1 : -1) * .6366 / $h] } }
  # the low-pass (two poles) takes its share of each partial
  @har = grep { abs($_->[1]) > .002 } map { [$_->[0], $_->[1] / sqrt(1 + ($_->[0] * $f / $lp) ** 4)] } @har;
  my $n = int(($d + .01) * $SR); my $i0 = int($t0 * $SR + .5); my $ph = 0;
  my $dropT = $o{drop} ? ($d < .2 ? $d : .2) : 0; my $lnDrop = $o{drop} ? log($o{drop}) : 0;
  my $lnEnd = log(.0001 / $v); my $rel = $o{rel} || .05;
  for my $i (0 .. $n - 1) { my $t = $i / $SR;
    my $fr = $f; $fr *= exp($lnDrop * ($t < $dropT ? $t / $dropT : 1)) if $dropT; $fr += $f * .006 * sin($TAU * 5.2 * $t) if $o{vib};
    $ph += $TAU * $fr / $SR;
    my $e = $t < $at ? $v * $t / $at : ($o{hold} ? ($t < $d - $rel ? $v : ($t < $d ? $v * ($d - $t) / $rel : 0)) : ($t < $d ? $v * exp($lnEnd * ($t - $at) / ($d - $at)) : 0));
    my $s = 0; $s += $_->[1] * sin($ph * $_->[0]) for @har;
    $buf[($i0 + $i) % $N] += $e * $s } }
# a short burst of filtered noise (the prototype's hiss()): the shaker (high-pass) and the claps (band-pass)
sub hiss { my ($t0, $d, $f0, $v, $type) = @_;
  my $w = $TAU * $f0 / $SR; my $al = sin($w) / 2; my $cs = cos($w); my ($b0, $b1, $b2);
  if ($type eq 'bandpass') { ($b0, $b1, $b2) = ($al, 0, -$al) } else { ($b0, $b1, $b2) = ((1 + $cs) / 2, -(1 + $cs), (1 + $cs) / 2) }
  my ($a0, $a1, $a2) = (1 + $al, -2 * $cs, 1 - $al); my ($x1, $x2, $y1, $y2) = (0, 0, 0, 0);
  my $n = int($d * $SR); my $i0 = int($t0 * $SR + .5); my $ln = log(.0001 / $v);
  for my $i (0 .. $n - 1) { my $x = rand(2) - 1; my $y = ($b0 * $x + $b1 * $x1 + $b2 * $x2 - $a1 * $y1 - $a2 * $y2) / $a0; ($x2, $x1, $y2, $y1) = ($x1, $x, $y1, $y);
    $buf[($i0 + $i) % $N] += $y * $v * exp($ln * $i / $n) } }
# the wind that never stops: low noise that swells and sinks a whole number of times in the loop
sub wind { my ($f0, $vol, $swells) = @_;
  my $k = 1 - exp(-$TAU * $f0 / $SR); my $lp = 0; my @w = map { rand(2) - 1 } 1 .. $N;
  for my $pass (1, 2) { for my $i (0 .. $N - 1) { $lp += $k * ($w[$i] - $lp); $buf[$i] += $vol * 2.2 * $lp * (.65 + .35 * sin($TAU * $swells * $i / $N)) if $pass == 2 } } }

sub upright { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .55, v => $v, w => 'triangle', a => .006, lp => 520, drop => .985) }
sub whistle { my ($t, $f, $v, $d) = @_; my $d1 = $d * .9 > .15 ? $d * .9 : .15; my $d2 = $d * .8 > .12 ? $d * .8 : .12;
  note(t => $t, f => $f, d => $d1, v => $v, w => 'triangle', a => .025, lp => 3200, vib => 1, hold => 1, rel => .06); note(t => $t + .04, f => $f * 1.004, d => $d2, v => $v * .35, a => .03) }
sub kick { my ($t, $v) = @_; note(t => $t, f => 120, d => .14, v => $v, a => .002, drop => .45) }
# ---- the instruments of the 2026-12-23 day and night tunes (the prototype's gtr / strum / accordion / clap / pad / flute)
# a guitar string: a sawtooth and a triangle through a low-pass that closes as the note rings (bright pluck, dark tail)
sub gtr { my ($t0, $f, $v, $d) = @_;
  my $fc0 = $f * 9 < 5200 ? $f * 9 : 5200; my $fc1 = $f * 1.6 > 500 ? $f * 1.6 : 500; my $sweep = $d * .45;
  my @h; for my $h (1 .. 14) { last if $h * $f > 7000; my $a = ($h % 2 ? 1 : -1) * .6366 / $h; $a += .6 * ((($h - 1) / 2) % 2 ? -1 : 1) * .8106 / ($h * $h) if $h % 2; push @h, [$h, $a] }
  my $n = int(($d + .01) * $SR); my $i0 = int($t0 * $SR + .5); my $ph = 0; my $at = .004; my $lnEnd = log(.0001 / $v); my $w = $TAU * $f / $SR; my @g;
  for my $i (0 .. $n - 1) { my $t = $i / $SR;
    if ($i % 64 == 0) { my $fc = $t < $sweep ? $fc0 * ($fc1 / $fc0) ** ($t / $sweep) : $fc1; @g = map { $_->[1] / sqrt(1 + ($_->[0] * $f / $fc) ** 4) } @h }
    $ph += $w; my $e = $t < $at ? $v * $t / $at : ($t < $d ? $v * exp($lnEnd * ($t - $at) / ($d - $at)) : 0);
    my $s = 0; $s += $g[$_] * sin($ph * $h[$_][0]) for 0 .. $#h;
    $buf[($i0 + $i) % $N] += $e * $s } }
# a strum: all the strings going down, or the top three coming back up, lighter
sub strum2 { my ($t, $ns, $v, $up) = @_; my @n = @$ns; @n = reverse @n[-3 .. -1] if $up;
  for my $k (0 .. $#n) { gtr($t + $k * ($up ? .009 : .014), midi($n[$k]), $v * ($up ? .7 : 1) * (1 - $k * .06), $up ? .5 : .9) } }
sub accordion { my ($t, $f, $v, $d) = @_; my $D = $d * .95 > .2 ? $d * .95 : .2;
  note(t => $t, f => $f * $_, d => $D, v => $v * .5, w => 'square', a => .04, lp => 1700, hold => 1, rel => .07) for 1, 1.006;
  note(t => $t, f => $f * 2, d => $D, v => $v * .12, w => 'sawtooth', a => .05, lp => 2400, hold => 1, rel => .07) }
sub clap { my ($t, $v) = @_; hiss($t, .03, 1500, $v, 'bandpass'); hiss($t + .012, .09, 1700, $v * .8, 'bandpass') }
sub bass2 { my ($t, $f, $v) = @_; upright($t, $f, $v); note(t => $t, f => $f * 2, d => .3, v => $v * .3, a => .006) }
sub pad { my ($t, $f, $v, $d) = @_; my $e = $d * .3; note(t => $t, f => $f, d => $d, v => $v, w => 'triangle', a => ($e < .5 ? $e : .5), hold => 1, rel => ($e < .6 ? $e : .6), lp => 850) }
# a breathy flute: a soft tone that slides up into the note, the vibrato coming in late, with breath noise round it
sub flute { my ($t0, $f, $v, $d, $bend) = @_; $bend ||= .95;
  my @har = ([1, 1]); { my $sg = 1; for (my $h = 1; $h <= 9; $h += 2) { push @har, [$h, .35 * $sg * .8106 / ($h * $h)]; $sg = -$sg } }
  @har = grep { abs($_->[1]) > .002 } map { [$_->[0], $_->[1] / sqrt(1 + ($_->[0] / 3) ** 4)] } @har;
  my $n = int($d * $SR); my $i0 = int($t0 * $SR + .5); my $ph = 0; my $vt = $d * .6 < .9 ? $d * .6 : .9; my $lnB = log($bend);
  my $w = $TAU * 2 * $f / $SR; my $al = sin($w) / 12; my $cs = cos($w); my ($a0, $a1, $a2) = (1 + $al, -2 * $cs, 1 - $al); my ($x1, $x2, $y1, $y2) = (0, 0, 0, 0);
  for my $i (0 .. $n - 1) { my $t = $i / $SR;
    my $fr = $t < .18 ? $f * exp($lnB * (1 - $t / .18)) : $f; $fr += $f * .012 * ($t < $vt ? $t / $vt : 1) * sin($TAU * 4.6 * $t);
    $ph += $TAU * $fr / $SR;
    my $e = $t < .12 ? $v * $t / .12 : ($t < $d * .7 ? $v : $v * .85 * ($d - $t) / ($d * .3));
    my $s = 0; $s += $_->[1] * sin($ph * $_->[0]) for @har;
    my $x = rand(2) - 1; my $y = ($al * $x - $al * $x2 - $a1 * $y1 - $a2 * $y2) / $a0; ($x2, $x1, $y2, $y1) = ($x1, $x, $y1, $y);
    my $be = $t < .06 ? $v * .5 * $t / .06 : ($t < .35 ? $v * .5 * .24 ** (($t - .06) / .29) : $v * .12 * ($d > .35 ? ($d - $t) / ($d - .35) : 0));
    $buf[($i0 + $i) % $N] += $e * $s + ($be > 0 ? $be * $y : 0) } }

my %DAY = ( bpm => 100, swing => .2, bars => 16, gain => .45,   # .45: as loud as the plucked tune it replaced (the game plays it at A.bgmVol.day)
  ch => [ { r => 43, n => [43, 50, 55, 59, 62, 67] }, { r => 43, n => [43, 50, 55, 59, 62, 67] }, { r => 36, n => [48, 52, 55, 60, 64] }, { r => 36, n => [48, 52, 55, 62, 64] },
          { r => 43, n => [43, 50, 55, 59, 62, 67] }, { r => 40, n => [40, 47, 52, 55, 62, 64] }, { r => 45, n => [45, 52, 55, 60, 64] }, { r => 38, n => [50, 57, 60, 66] },
          { r => 36, n => [48, 52, 55, 60, 64] }, { r => 38, n => [50, 57, 62, 66] }, { r => 47, n => [47, 54, 57, 62, 66] }, { r => 40, n => [40, 47, 52, 55, 62, 64] },
          { r => 36, n => [48, 52, 55, 60, 64] }, { r => 38, n => [50, 57, 60, 66] }, { r => 43, n => [43, 50, 55, 59, 62, 67] }, { r => 43, n => [43, 50, 55, 59, 62, 67] } ],
  mel => [ [[4, 74, 2], [6, 79, 2], [8, 83, 4], [12, 81, 2], [14, 79, 2]], [[0, 83, 6], [6, 79, 2], [8, 74, 8]], [[4, 76, 2], [6, 79, 2], [8, 84, 4], [12, 83, 2], [14, 79, 2]], [[0, 81, 6], [6, 79, 2], [8, 76, 8]],
           [[4, 74, 2], [6, 79, 2], [8, 83, 4], [12, 86, 4]], [[0, 83, 4], [4, 79, 2], [6, 76, 2], [8, 79, 8]], [[0, 81, 4], [4, 84, 4], [8, 83, 4], [12, 81, 4]], [[0, 78, 4], [4, 81, 4], [8, 74, 6]],
           [[0, 76, 2], [2, 79, 2], [4, 76, 2], [6, 79, 2], [8, 84, 6], [14, 83, 2]], [[0, 81, 2], [2, 78, 2], [4, 81, 4], [8, 86, 8]], [[0, 86, 4], [4, 83, 2], [6, 81, 2], [8, 78, 4], [12, 81, 4]], [[0, 79, 6], [6, 76, 2], [8, 71, 4], [12, 76, 4]],
           [[0, 76, 4], [4, 79, 4], [8, 84, 4], [12, 76, 4]], [[0, 78, 4], [4, 81, 4], [8, 84, 4], [12, 81, 4]], [[0, 79, 12]], [] ] );
my %NIGHT = ( bpm => 70, swing => 0, bars => 8,
  ch => [ { r => 43, n => [55, 59, 62, 66] }, { r => 40, n => [52, 55, 59, 62] }, { r => 36, n => [48, 52, 55, 59] }, { r => 38, n => [50, 54, 57, 62] },
          { r => 43, n => [55, 59, 62, 66] }, { r => 47, n => [47, 54, 57, 62] }, { r => 36, n => [48, 52, 55, 59] }, { r => 38, n => [50, 55, 57, 62] } ],
  mel => [ [[0, 83, 6], [6, 86, 2], [8, 83, 8]], [[0, 79, 6], [6, 83, 2], [8, 76, 8]], [[0, 76, 4], [4, 79, 4], [8, 83, 8]], [[0, 81, 6], [6, 78, 2], [8, 74, 8]],
           [[0, 74, 4], [4, 79, 4], [8, 83, 6], [14, 81, 2]], [[0, 78, 6], [6, 81, 2], [8, 74, 8]], [[0, 76, 4], [4, 79, 4], [8, 84, 4], [12, 83, 4]], [[0, 81, 12]] ] );
sub render { my ($name, $T, $rounds, $stepFn, $after) = @_;
  $TR = $T->{tr} || 0;
  my $sp = 60 / $T->{bpm} / 4; my $steps = $rounds * 16 * ($T->{bars} || 8); $N = int($steps * $sp * $SR + .5); @buf = (0) x $N;
 
  for my $s (0 .. $steps - 1) { print STDERR "$name: bar ", $s / 16 + 1, " / ", $steps / 16, "\n" if $s % 64 == 0; $stepFn->($s, $s * $sp, $sp) }
  $after->() if $after;
  # the little room echo both tunes share: .27 s, fed back through a low-pass, a third of it mixed in
  my $D = int(.27 * $SR); my $k = 1 - exp(-$TAU * 2400 / $SR); my @y = (0) x $N; my $lp = 0;
  for my $pass (1 .. 3) { for my $i (0 .. $N - 1) { my $j = ($i - $D) % $N; $lp += $k * ($buf[$j] + .32 * $y[$j] - $lp); $y[$i] = $lp } }
  $buf[$_] += .35 * $y[$_] for 0 .. $N - 1;
  my $peak = 0; for (@buf) { my $a = abs($_); $peak = $a if $a > $peak }
  my $g = ($T->{gain} || .82) * 32767 / ($peak || 1); my $data = pack('s<*', map { int($_ * $g) } @buf);
  my $out = "$dir/$name.wav"; open(my $fh, '>:raw', $out) or die "cannot write $out: $!\n";
  print $fh 'RIFF', pack('V', 36 + length($data)), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length($data)), $data; close($fh);
  printf STDERR "wrote %s: %.1f s, peak %.3f\n", $out, $N / $SR, $peak }

if (!%only || $only{day}) {
  $seed = 20261223; srand(4123);
  render('HF_Bgm_Day', \%DAY, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 16; my $round = int($s / 256); my $C = $DAY{ch}[$bar]; my $nx = $DAY{ch}[($bar + 1) % 16]; my $tt = $t + ($i % 4 == 2 ? $sp * $DAY{swing} : 0);
    bass2($t, midi($C->{r}), .2) if $i == 0; bass2($tt, midi($C->{r}), .08) if $i == 6; bass2($t, midi($C->{r} + 7), .15) if $i == 8;
    bass2($tt, midi($nx->{r} == $C->{r} ? $C->{r} + 7 : $nx->{r} - 2), .09) if $i == 14;                           # root, fifth, a step into the next chord
    strum2($t, $C->{n}, $i == 0 ? .04 : .032, 0) if $i == 0 || $i == 4 || $i == 12; strum2($tt, $C->{n}, .03, 1) if $i == 6 || $i == 10 || $i == 14;   # down, down-up, up-down-up
    my $acc = ($bar >= 8) != ($round % 2 == 1);
    for my $n (@{ $DAY{mel}[$bar] }) { next unless $n->[0] == $i; my $f = midi($n->[1]); my $d = $n->[2] * $sp;
      if ($acc) { accordion($tt, $f / 2, .06, $d) } else { whistle($tt, $f, .05, $d) } }
    if ($i == 0 && $bar >= 8) { pad($t, midi($_), .011, $sp * 16) for @{ $C->{n} }[-3 .. -1] }
    if ($bar == 15) { my %pick = (8 => 62, 12 => 64, 14 => 66); gtr($tt, midi($pick{$i}), .07, .6) if $pick{$i} }   # the guitar picks its way back up
    kick($t, .085) if $i == 0 || $i == 8; clap($t, .02) if $i == 4 || $i == 12;                                    # soft kick, handclaps on two and four
    hiss($tt, .04, 7500, $i % 4 == 2 ? .011 : .006, 'highpass') if $i % 2 == 0;                                    # the shaker
    if ($i == 10 && brnd() < .1) { my $f = 3200 + brnd() * 1200; note(t => $t + $_ * .09, f => $f * (1 + $_ * .05), d => .07, v => .014, drop => 1.25) for 0 .. 2 }   # a bird
  }, sub { wind(700, .012, 5) });
}
if (!%only || $only{night}) {
  $seed = 20261224; srand(4124);
  render('HF_Bgm_Night', \%NIGHT, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $C = $NIGHT{ch}[$bar];
    if ($i == 0) { pad($t, midi($_), .013, $sp * 16 + .3) for @{ $C->{n} }; bass2($t, midi($C->{r}), .15) } bass2($t, midi($C->{r} + 7), .09) if $i == 8;
    if ($i % 2 == 0) { my $k = (0, 1, 2, 3, 2, 1, 3, 2)[$i / 2]; gtr($t, midi($C->{n}[$k]), $k == 3 ? .044 : .034, 1.4) }   # fingerpicking
    for my $n (@{ $NIGHT{mel}[$bar] }) { next unless $n->[0] == $i;
      if ($round % 2 == 0) { flute($t, midi($n->[1]), .03, $n->[2] * $sp + .15, .985) } else { gtr($t, midi($n->[1]), .085, 2.2) } }
    if ($i % 4 == 2 && brnd() < .5) { my $f = 4200 + brnd() * 600; note(t => $t + $_ * .04, f => $f, d => .028, v => .008) for 0 .. 4 }   # crickets
  }, sub { wind(420, .016, 3) });
}

# ---- the two endings' tunes (2026-12-23, user: "마쉬멜로 엔딩과 불꽃놀이 엔딩에서는 별도의 BGM을 만들어줘"): the same
# instruments as the camp's tunes (no mallets or bells), each written for its scene. No melody is taken from any game.
#   HF_Bgm_Mallow "마시멜로 굽는 밤"  the marshmallow ending (the first neighbour has moved in): 76 beats a minute, D major,
#                 eight bars (D Bm7 G A | D/F# G Em7-A7 D). A soft strum on one and three with picked notes between, a
#                 slow bass, a pad and the fire crackling. Someone whistles the tune; the second round an accordion
#                 takes it with the guitar picking along. Two rounds (50.5 s).
#   HF_Bgm_Fin    "불꽃 아래에서"  the last ending (every neighbour has moved in, the fireworks): 112 beats a minute,
#                 A major, sixteen bars (A A D D | F#m7 D E E | D E C#m7 F#m7 | D E A A). Full strums, a walking bass, a
#                 kick on every beat, handclaps and a tambourine. A whistle leads the first half (an accordion the
#                 second round) and both play the second half together, an octave apart. Two rounds (68.6 s).
my %MALLOW = ( bpm => 76, bars => 8,
  ch => [ { r => 38, n => [50, 57, 62, 66] }, { r => 47, n => [47, 54, 57, 62] }, { r => 43, n => [55, 59, 62, 67] }, { r => 45, n => [57, 61, 64, 69] },
          { r => 42, n => [54, 57, 62, 66] }, { r => 43, n => [55, 59, 62, 67] }, { r => 40, n => [52, 55, 59, 62], h => { r => 45, n => [55, 57, 61, 64] } }, { r => 38, n => [50, 57, 62, 66] } ],
  mel => [ [[0, 78, 4], [4, 81, 4], [8, 86, 6], [14, 83, 2]], [[0, 81, 6], [6, 78, 2], [8, 74, 8]], [[0, 83, 4], [4, 86, 4], [8, 83, 4], [12, 79, 4]], [[0, 81, 6], [6, 79, 2], [8, 76, 8]],
           [[0, 78, 4], [4, 81, 4], [8, 86, 6], [14, 81, 2]], [[0, 83, 6], [6, 79, 2], [8, 83, 4], [12, 86, 4]], [[0, 79, 4], [4, 83, 4], [8, 81, 4], [12, 85, 4]], [[0, 86, 12]] ] );
my %FIN = ( bpm => 112, bars => 16, gain => .5,
  ch => [ { r => 45, n => [45, 52, 57, 61, 64] }, { r => 45, n => [45, 52, 57, 61, 64] }, { r => 38, n => [50, 57, 62, 66] }, { r => 38, n => [50, 57, 62, 66] },
          { r => 42, n => [42, 49, 52, 57, 61, 64] }, { r => 38, n => [50, 57, 62, 66] }, { r => 40, n => [40, 47, 52, 56, 59, 64] }, { r => 40, n => [40, 47, 52, 56, 59, 64] },
          { r => 38, n => [50, 57, 62, 66] }, { r => 40, n => [40, 47, 52, 56, 59, 64] }, { r => 37, n => [49, 56, 59, 64, 68] }, { r => 42, n => [42, 49, 52, 57, 61, 64] },
          { r => 38, n => [50, 57, 62, 66] }, { r => 40, n => [40, 47, 52, 56, 59, 64] }, { r => 45, n => [45, 52, 57, 61, 64] }, { r => 45, n => [45, 52, 57, 61, 64] } ],
  mel => [ [[0, 76, 2], [2, 81, 2], [4, 85, 4], [8, 83, 2], [10, 81, 2], [12, 76, 4]], [[0, 81, 6], [6, 76, 2], [8, 73, 8]], [[0, 78, 2], [2, 81, 2], [4, 86, 4], [8, 85, 2], [10, 81, 2], [12, 78, 4]], [[0, 81, 6], [6, 78, 2], [8, 74, 8]],
           [[0, 85, 4], [4, 81, 4], [8, 78, 4], [12, 81, 4]], [[0, 86, 4], [4, 81, 4], [8, 78, 4], [12, 81, 4]], [[0, 83, 4], [4, 80, 4], [8, 76, 4], [12, 80, 4]], [[0, 83, 8], [8, 76, 2], [10, 80, 2], [12, 83, 4]],
           [[0, 86, 6], [6, 85, 2], [8, 81, 8]], [[0, 83, 6], [6, 80, 2], [8, 76, 8]], [[0, 76, 2], [2, 80, 2], [4, 83, 4], [8, 85, 4], [12, 83, 4]], [[0, 81, 6], [6, 78, 2], [8, 73, 4], [12, 76, 4]],
           [[0, 78, 4], [4, 81, 4], [8, 86, 4], [12, 85, 4]], [[0, 83, 4], [4, 80, 4], [8, 83, 4], [12, 88, 4]], [[0, 81, 12]], [] ] );
if (!%only || $only{mallow}) {
  $seed = 20261225; srand(4125);
  render('HF_Bgm_Mallow', \%MALLOW, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $B = $MALLOW{ch}[$bar]; my $C = $i >= 8 && $B->{h} ? $B->{h} : $B;
    if ($i == 0) { pad($t, midi($_), .012, $sp * 16 + .3) for @{ $B->{n} } }
    bass2($t, midi($C->{r}), .15) if $i == 0; bass2($t, midi($B->{h} ? $C->{r} : $C->{r} + 7), .1) if $i == 8;
    strum2($t, $C->{n}, .034, 0) if $i == 0 || $i == 8;                                                             # a soft strum on one and three
    if ($i % 4 == 2 || $i % 8 == 4) { my $k = { 2 => 1, 4 => 3, 6 => 2, 10 => 2, 12 => 3, 14 => 1 }->{$i}; gtr($t, midi($C->{n}[$k]), $k == 3 ? .04 : .03, 1.2) }   # picked notes between
    for my $n (@{ $MALLOW{mel}[$bar] }) { next unless $n->[0] == $i; my $f = midi($n->[1]); my $d = $n->[2] * $sp;
      if ($round == 0) { whistle($t, $f, .042, $d) } else { accordion($t, $f / 2, .055, $d); gtr($t, $f, .04, 1.6) } }
    for (1 .. 2) { hiss($t + brnd() * $sp, .012 + brnd() * .02, 2500 + brnd() * 3500, .006 + brnd() * .012, 'bandpass') if brnd() < .3 }   # the fire crackles
  }, sub { wind(420, .012, 3) });
}
if (!%only || $only{fin}) {
  $seed = 20261226; srand(4126);
  render('HF_Bgm_Fin', \%FIN, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 16; my $round = int($s / 256); my $C = $FIN{ch}[$bar]; my $nx = $FIN{ch}[($bar + 1) % 16];
    bass2($t, midi($C->{r}), .2) if $i == 0; bass2($t, midi($C->{r}), .1) if $i == 6; bass2($t, midi($C->{r} + 7), .15) if $i == 8; bass2($t, midi($C->{r} + 12), .11) if $i == 12;
    bass2($t, midi($nx->{r} == $C->{r} ? $C->{r} + 7 : $nx->{r} - 2), .09) if $i == 14;                              # the bass walks
    strum2($t, $C->{n}, $i == 0 ? .042 : .034, 0) if $i % 4 == 0; strum2($t, $C->{n}, .03, 1) if $i == 2 || $i == 6 || $i == 10 || $i == 14;   # full strums: down-up all the way
    my $tutti = $bar >= 8;
    for my $n (@{ $FIN{mel}[$bar] }) { next unless $n->[0] == $i; my $f = midi($n->[1]); my $d = $n->[2] * $sp;
      if ($tutti) { whistle($t, $f, .045, $d); accordion($t, $f / 2, .05, $d) } elsif ($round == 0) { whistle($t, $f, .05, $d) } else { accordion($t, $f / 2, .06, $d) } }
    if ($i == 0) { pad($t, midi($_), .011, $sp * 16) for @{ $C->{n} }[-3 .. -1] }
    if ($bar == 15) { my %pick = (8 => 64, 12 => 66, 14 => 68); gtr($t, midi($pick{$i}), .07, .6) if $pick{$i} }    # the guitar picks its way back up
    kick($t, $i % 8 == 0 ? .09 : .06) if $i % 4 == 0; clap($t, .022) if $i == 4 || $i == 12;                        # a kick on every beat, handclaps on two and four
    hiss($t, .05, 6500, $i % 4 == 2 ? .013 : ($i % 2 == 0 ? .008 : .004), 'highpass');                              # the tambourine
  });
}

# ---- the gramophone's records (2026-12-24, user: "배경음악을 바꿀 수 있는 가구 · 배경음악을 여러 곡 만들어서 목록에"): four more tunes on
# the same instruments (no mallets or bells), picked at the camp's gramophone. Each written for this camp; no melody is taken
# from anywhere.
#   HF_Bgm_Waltz  "들꽃 왈츠"        132 beats a minute in three, G major, sixteen bars: an accordion waltz, whistled the second round (43.6 s)
#   HF_Bgm_Beach  "파도와 기타"      96, D major, eight bars: a bossa guitar, a flute, the sea coming and going (40 s)
#   HF_Bgm_Rain   "비 오는 텐트"     68, F major, eight bars: slow picked chords, soft pad, rain on the canvas (56.5 s)
#   HF_Bgm_Picnic "소풍 가는 날"     126, C major, sixteen bars: quick strums, claps, whistle and accordion (61 s)
my %WALTZ = ( bpm => 132, bars => 12, gain => .5,   # (12 bars of 16 steps = 16 bars of three beats)
  ch => [ [43, 55, 59, 62], [40, 55, 59, 64], [36, 55, 60, 64], [38, 54, 57, 62], [43, 55, 59, 62], [40, 55, 59, 64], [45, 57, 60, 64], [38, 54, 57, 60],
          [36, 55, 60, 64], [38, 54, 57, 62], [47, 54, 59, 62], [40, 55, 59, 64], [45, 57, 60, 64], [38, 54, 57, 60], [43, 55, 59, 62], [43, 55, 59, 62] ],
  mel => [ [[0, 79, 4], [4, 78, 4], [8, 79, 4]], [[0, 83, 8], [8, 79, 4]], [[0, 76, 4], [4, 79, 4], [8, 84, 4]], [[0, 81, 12]], [[0, 74, 4], [4, 79, 4], [8, 83, 4]], [[0, 86, 8], [8, 83, 4]], [[0, 84, 4], [4, 81, 4], [8, 76, 4]], [[0, 78, 12]],
           [[0, 84, 6], [6, 83, 2], [8, 81, 4]], [[0, 81, 6], [6, 79, 2], [8, 78, 4]], [[0, 78, 4], [4, 83, 4], [8, 86, 4]], [[0, 83, 8], [8, 79, 4]], [[0, 76, 4], [4, 81, 4], [8, 84, 4]], [[0, 83, 4], [4, 81, 4], [8, 78, 4]], [[0, 79, 10]], [] ] );
my %BEACH = ( bpm => 96, bars => 8, gain => .5,
  ch => [ { r => 38, n => [54, 57, 61, 64] }, { r => 47, n => [54, 57, 62, 66] }, { r => 40, n => [55, 59, 62, 66] }, { r => 45, n => [55, 59, 61, 64] },
          { r => 42, n => [54, 57, 61, 64] }, { r => 43, n => [54, 57, 59, 62] }, { r => 40, n => [55, 59, 62, 64], h => { r => 45, n => [55, 59, 61, 66] } }, { r => 38, n => [54, 57, 61, 64] } ],
  mel => [ [[0, 78, 3], [3, 76, 3], [6, 74, 2], [8, 78, 6]], [[2, 81, 2], [4, 78, 2], [6, 74, 6]], [[0, 76, 3], [3, 79, 3], [6, 83, 6], [12, 81, 4]], [[0, 76, 10]],
           [[0, 81, 3], [3, 85, 3], [6, 83, 2], [8, 81, 6]], [[2, 79, 2], [4, 78, 2], [6, 83, 8]], [[0, 79, 3], [3, 78, 3], [6, 76, 2], [8, 73, 4], [12, 76, 4]], [[0, 74, 12]] ] );
my %RAIN = ( bpm => 68, bars => 8, gain => .5,
  ch => [ { r => 41, n => [53, 57, 60, 64] }, { r => 45, n => [52, 55, 60, 64] }, { r => 38, n => [53, 57, 60, 65] }, { r => 46, n => [53, 58, 62, 65] },
          { r => 41, n => [53, 57, 60, 64] }, { r => 43, n => [55, 58, 62, 65] }, { r => 36, n => [52, 55, 58, 62] }, { r => 41, n => [53, 57, 60, 65] } ],
  mel => [ [[0, 76, 6], [8, 72, 6]], [[0, 79, 4], [4, 76, 8]], [[0, 77, 6], [6, 76, 2], [8, 72, 6]], [[0, 74, 12]], [[0, 72, 4], [4, 76, 4], [8, 81, 6]], [[0, 79, 6], [6, 77, 2], [8, 74, 6]], [[0, 76, 4], [4, 74, 4], [8, 70, 6]], [[0, 72, 12]] ] );
my %PICNIC = ( bpm => 126, bars => 16, gain => .5,
  ch => [ (map { $_ } { r => 36, n => [48, 52, 55, 60, 64] }, { r => 43, n => [50, 55, 59, 62, 67] }, { r => 45, n => [52, 57, 60, 64] }, { r => 41, n => [53, 57, 60, 65] }) x 2,
          { r => 41, n => [53, 57, 60, 65] }, { r => 43, n => [50, 55, 59, 62, 67] }, { r => 40, n => [52, 55, 59, 64] }, { r => 45, n => [52, 57, 60, 64] },
          { r => 38, n => [50, 57, 62, 65] }, { r => 43, n => [50, 55, 59, 65] }, { r => 36, n => [48, 52, 55, 60, 64] }, { r => 36, n => [48, 52, 55, 60, 64] } ],
  mel => [ [[0, 79, 2], [2, 79, 2], [4, 76, 4], [8, 79, 2], [10, 84, 6]], [[0, 83, 2], [2, 81, 2], [4, 79, 4], [8, 74, 8]], [[0, 76, 2], [2, 76, 2], [4, 72, 4], [8, 76, 2], [10, 81, 6]], [[0, 79, 2], [2, 77, 2], [4, 76, 4], [8, 77, 6]],
           [[0, 79, 2], [2, 79, 2], [4, 76, 4], [8, 79, 2], [10, 84, 6]], [[0, 86, 2], [2, 84, 2], [4, 83, 4], [8, 79, 8]], [[0, 84, 2], [2, 81, 2], [4, 76, 4], [8, 81, 4], [12, 84, 4]], [[0, 81, 4], [4, 79, 4], [8, 77, 6]],
           [[0, 81, 6], [6, 84, 2], [8, 81, 4], [12, 77, 4]], [[0, 79, 6], [6, 83, 2], [8, 79, 8]], [[0, 76, 4], [4, 79, 4], [8, 83, 4], [12, 79, 4]], [[0, 84, 8], [8, 81, 4]], [[0, 77, 2], [2, 81, 2], [4, 86, 4], [8, 84, 2], [10, 81, 2], [12, 77, 4]],
           [[0, 79, 4], [4, 83, 4], [8, 86, 4], [12, 83, 4]], [[0, 84, 12]], [] ] );
if (!%only || $only{waltz}) {
  $seed = 20261227; srand(4127);
  render('HF_Bgm_Waltz', \%WALTZ, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 12; my $bar = int($s / 12) % 16; my $round = int($s / 192); my $C = $WALTZ{ch}[$bar]; my @n = @{$C}[1 .. 3];
    bass2($t, midi($C->[0]), .19) if $i == 0; strum2($t, \@n, .032, $i == 8) if $i == 4 || $i == 8;                  # oom, pah, pah
    for my $n (@{ $WALTZ{mel}[$bar] }) { next unless $n->[0] == $i; my $f = midi($n->[1]); my $d = $n->[2] * $sp;
      if ($round == 0) { accordion($t, $f / 2, .065, $d) } else { whistle($t, $f, .048, $d); accordion($t, $f / 4 * 2, .02, $d) } }
    if ($i == 0) { pad($t, midi($_), .011, $sp * 12) for @n }
    hiss($t, .04, 7000, $i == 0 ? .004 : .009, 'highpass') if $i % 4 == 0; clap($t, .012) if $i == 8 && $bar % 4 == 3;
    if ($bar == 15 && $i >= 4) { my %p = (4 => 74, 6 => 76, 8 => 78, 10 => 74); gtr($t, midi($p{$i}), .05, .6) if $p{$i} }
  }, sub { wind(700, .01, 3) });
}
if (!%only || $only{beach}) {
  $seed = 20261228; srand(4128);
  render('HF_Bgm_Beach', \%BEACH, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $B = $BEACH{ch}[$bar]; my $C = $i >= 8 && $B->{h} ? $B->{h} : $B;
    bass2($t, midi($C->{r}), .17) if $i == 0 || $i == 8; bass2($t, midi($C->{r} + 7), .1) if $i == 6 || $i == 14;
    if ({ map { $_ => 1 } (0, 3, 6, 10, 13) }->{$i}) { gtr($t + $_ * .004, midi($C->{n}[$_]), .036, .7) for 0 .. 3 }    # the bossa chords, plucked together
    for my $n (@{ $BEACH{mel}[$bar] }) { next unless $n->[0] == $i; if ($round == 0) { flute($t, midi($n->[1]), .034, $n->[2] * $sp + .1, .985) } else { gtr($t, midi($n->[1]), .085, 1.4); whistle($t, midi($n->[1]), .018, $n->[2] * $sp) } }
    hiss($t, .035, 7800, $i % 4 == 2 ? .01 : .005, 'highpass') if $i % 2 == 0; hiss($t, .02, 2300, .014, 'bandpass') if $i == 3 || $i == 6 || $i == 12;   # shaker, rim
  }, sub { wind(900, .05, 4) });                                                                                     # the waves, one every ten seconds
}
if (!%only || $only{rain}) {
  $seed = 20261229; srand(4129);
  render('HF_Bgm_Rain', \%RAIN, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $C = $RAIN{ch}[$bar]; my $tt = $t + ($i % 4 == 2 ? $sp * .25 : 0);
    if ($i == 0) { pad($t, midi($_), .014, $sp * 16 + .4) for @{ $C->{n} }; bass2($t, midi($C->{r}), .16) } bass2($t, midi($C->{r} + 7), .08) if $i == 10;
    if ($i % 2 == 0) { my $k = (0, 2, 1, 3, 2, 1, 3, 2)[$i / 2]; gtr($tt, midi($C->{n}[$k]), .032, 1.6) }
    for my $n (@{ $RAIN{mel}[$bar] }) { next unless $n->[0] == $i; if ($round == 0) { gtr($t, midi($n->[1]), .08, 2.4) } else { flute($t, midi($n->[1]), .026, $n->[2] * $sp + .2, .985) } }
    kick($t, .06) if $i == 0 || $i == 10; hiss($t, .05, 1800, .016, 'bandpass') if $i == 4 || $i == 12;
    for (1 .. 5) { hiss($t + brnd() * $sp, .008 + brnd() * .012, 2600 + brnd() * 5000, .004 + brnd() * .009, 'bandpass') if brnd() < .75 }   # drops on the canvas
  }, sub { wind(3200, .006, 5) });
}
if (!%only || $only{picnic}) {
  $seed = 20261230; srand(4130);
  render('HF_Bgm_Picnic', \%PICNIC, 2, sub { my ($s, $t, $sp) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 16; my $round = int($s / 256); my $C = $PICNIC{ch}[$bar]; my $tt = $t + ($i % 4 == 2 ? $sp * .15 : 0);
    bass2($t, midi($C->{r}), .19) if $i == 0 || $i == 8; bass2($t, midi($C->{r} + 7), .13) if $i == 4 || $i == 12;
    strum2($t, $C->{n}, .034, 0) if $i % 4 == 0; strum2($tt, $C->{n}, .03, 1) if $i % 4 == 2;
    my $duo = $bar >= 8;
    for my $n (@{ $PICNIC{mel}[$bar] }) { next unless $n->[0] == $i; my $f = midi($n->[1]); my $d = $n->[2] * $sp;
      if ($duo) { whistle($t, $f, .04, $d); accordion($t, $f / 2, .04, $d) } elsif ($round == 0) { whistle($t, $f, .05, $d) } else { accordion($t, $f / 2, .06, $d) } }
    kick($t, .075) if $i == 0 || $i == 8; clap($t, .022) if $i == 4 || $i == 12; clap($t, .014) if $i == 14 && $bar % 4 == 3;
    hiss($tt, .035, 7200, $i % 4 == 2 ? .012 : .006, 'highpass') if $i % 2 == 0;
    if ($bar == 15) { my %p = (8 => 67, 10 => 69, 12 => 71, 14 => 74); gtr($t, midi($p{$i}), .06, .5) if $p{$i} }
  }, sub { wind(700, .01, 4) });
}
