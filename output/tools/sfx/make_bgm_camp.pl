#!/usr/bin/perl
# Renders the camp's tunes. The day and night tunes were rewritten 2026-12-23 (user: "힐링포레스트 브금을 동물의 숲처럼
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
# These two melodies are written out note by note (mel: bar -> [[step in the bar, note, length in steps]]). The mini-game
# tunes further down still draw theirs with a seeded die from $OLD{scale} (makeMel), as the first day tune did.
# Everything is written round the loop and the room echo is worked out round it, so the files repeat without a seam.
# 44.1 kHz, 16-bit, mono.   Usage: perl output/tools/sfx/make_bgm_camp.pl <output folder> [day|night|gather|build|cook]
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

sub marimba { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .5, v => $v, a => .003); note(t => $t, f => $f * 4, d => .07, v => $v * .35, a => .002); note(t => $t, f => $f * 10, d => .02, v => $v * .12) }
sub upright { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .55, v => $v, w => 'triangle', a => .006, lp => 520, drop => .985) }
# a wooden knock (hammer on a peg, spoon on a pot rim): a short falling tone and a click of noise
sub knock { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .07, v => $v, a => .001, drop => .7); note(t => $t, f => $f * 2.4, d => .03, v => $v * .4, a => .001); hiss($t, .02, 2600, $v * .5, 'bandpass') }
# a bubble coming up: a tiny tone that rises
sub plop { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .07, v => $v, a => .004, drop => 1.7) }
sub pizz { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .2, v => $v, w => 'triangle', a => .002, lp => 1600); note(t => $t, f => $f * 2, d => .08, v => $v * .25, a => .002) }
sub toyPiano { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .45, v => $v, a => .002); note(t => $t, f => $f * 2, d => .25, v => $v * .4, a => .002); note(t => $t, f => $f * 3.97, d => .12, v => $v * .22, a => .001) }
sub xylo { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .16, v => $v, a => .001); note(t => $t, f => $f * 3.93, d => .04, v => $v * .4, a => .001) }
sub whistle { my ($t, $f, $v, $d) = @_; my $d1 = $d * .9 > .15 ? $d * .9 : .15; my $d2 = $d * .8 > .12 ? $d * .8 : .12;
  note(t => $t, f => $f, d => $d1, v => $v, w => 'triangle', a => .025, lp => 3200, vib => 1, hold => 1, rel => .06); note(t => $t + .04, f => $f * 1.004, d => $d2, v => $v * .35, a => .03) }
sub kick { my ($t, $v) = @_; note(t => $t, f => 120, d => .14, v => $v, a => .002, drop => .45) }
sub glock { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => .9, v => $v, a => .001); note(t => $t, f => $f * 2.76, d => .25, v => $v * .3, a => .001) }
sub epiano { my ($t, $f, $v, $d) = @_; note(t => $t, f => $f, d => $d, v => $v, a => .03, lp => 2000); note(t => $t, f => $f * 2, d => $d * .4, v => $v * .16, a => .01); note(t => $t, f => $f * 7.02, d => .25, v => $v * .05) }
sub musicBox { my ($t, $f, $v) = @_; note(t => $t, f => $f, d => 1.6, v => $v, a => .002); note(t => $t, f => $f * 3.01, d => .5, v => $v * .22, a => .002); note(t => $t, f => $f * 5.4, d => .18, v => $v * .08) }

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
# the scale the mini-game tunes draw their melodies from (it was the first day tune's)
my %OLD = ( scale => [72, 74, 76, 79, 81, 84, 86, 88, 91] );
# one round of melody: bar -> [[step in the bar, note, length in steps]]
# A tune may name the highest step it goes to (top). Near the top the die's steps up turn into steps down, so the line
# bends back into the middle instead of piling up against the ceiling (2026-12-15, user: "낮 브금에서 한번씩 음이 튀는
# 경우가 있어": the day tune's second set of phrases climbed to the top note, sat there squeaking, then fell 15 half-steps).
sub makeMel { my ($T) = @_; my $sc = $T->{scale}; my $d = 3; my $top = defined $T->{top} ? $T->{top} : $#$sc;
  my $step = sub { my $mv = (-2, -1, -1, 0, 1, 1, 2)[int(brnd() * 7)];
    if (defined $T->{top}) { $mv = -$mv if $mv > 0 && $d + $mv > $top - 1 }
    $d += $mv; $d = 0 if $d < 0; $d = $top if $d > $top; return $sc->[$d] };
  my $bar = sub { my $r = $T->{rhythm}[int(brnd() * @{ $T->{rhythm} })]; return [ map { [$r->[$_], $step->(), (defined $r->[$_ + 1] ? $r->[$_ + 1] : 16) - $r->[$_]] } 0 .. $#$r ] };
  my @A = ($bar->(), $bar->()); my @B = ($bar->(), $bar->());
  my $end = [[0, $sc->[4], 4], [4, $sc->[2], 4], [8, $sc->[1], 8]]; my $home = [[0, $sc->[0], 14]];
  my @A1 = map { [@$_] } @{ $A[1] }; $A1[-1][1] = $sc->[2];   # A' lands on a different note
  return [$A[0], $A[1], $A[0], \@A1, $B[0], $B[1], $end, $home] }

sub render { my ($name, $T, $rounds, $stepFn, $after) = @_;
  $TR = $T->{tr} || 0;
  my $sp = 60 / $T->{bpm} / 4; my $steps = $rounds * 16 * ($T->{bars} || 8); $N = int($steps * $sp * $SR + .5); @buf = (0) x $N;
  my $mel;
  for my $s (0 .. $steps - 1) { $mel = makeMel($T) if $s % 256 == 0 && !$T->{mel}; print STDERR "$name: bar ", $s / 16 + 1, " / ", $steps / 16, "\n" if $s % 64 == 0; $stepFn->($s, $s * $sp, $sp, $mel) }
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

# ---- the mini-games' tunes by what is being done (2026-12-01, user: "채집 / 건설 / 조리에 대한 bgm은 분위기에 맞게 다시
# 만들어줘"): made the way the day tune is (a bass, chords, a drawn melody, small percussion), each with the sounds of its
# own work. Two rounds of eight bars each. They are written in C and moved to their key (tr).
#   HF_Bgm_Gather "숲길 소풍"      out in the woods and on the shore: A major, 96 beats a minute, an easy shuffle.
#                 A clay flute sings long notes over a little strummed guitar and a plucked bass; a marimba answers
#                 in the middle phrases; a soft step, one clap a bar, a shaker, a bird now and then.
#                 (Written a second time the same day, user: "채집 BGM만 다시 바꿔줘"; the first was a skipping
#                 marimba tune at 108 with no drum.)
#   HF_Bgm_Build  "나무 망치"      at the workbench: A major, 100, straight and steady. An upright bass walks, a hammer
#                 knocks on two blocks of wood, a saw rasps on the off beats, plucked chords, a marimba plays the tune.
#   HF_Bgm_Cook   "보글보글 부엌"  at the stove: F major, 132, bouncy. Oom-pah plucked bass and chords, a toy piano with
#                 a glockenspiel on top, a pan sizzling all the way through, a spoon on the pot rim, bubbles coming up.
my %CHORD = ( C => { r => 36, n => [60, 64, 67, 72] }, F => { r => 41, n => [60, 65, 69, 72] }, G => { r => 43, n => [59, 62, 67, 71] },
              Am => { r => 45, n => [60, 64, 69, 72] }, Dm => { r => 38, n => [62, 65, 69, 74] }, Em => { r => 40, n => [59, 64, 67, 71] } );
my %GATHER = ( bpm => 96, swing => .16, tr => -3, scale => $OLD{scale}, ch => [ map { $CHORD{$_} } qw(C G Am F C G F C) ],
  rhythm => [ [0, 8], [0, 6, 12], [0, 4, 8, 12], [0, 8, 12], [4, 8, 12], [0, 6, 8, 12] ] );
my %BUILD = ( bpm => 100, swing => 0, tr => -3, scale => $OLD{scale}, ch => [ map { $CHORD{$_} } qw(C C F G Am F G C) ],
  rhythm => [ [0, 4, 8, 12], [0, 4, 8], [0, 2, 4, 8, 12], [0, 8, 12], [0, 4, 6, 8, 12], [4, 8, 12, 14] ] );
my %COOK = ( bpm => 132, swing => .14, tr => -7, scale => $OLD{scale}, ch => [ map { $CHORD{$_} } qw(C Am Dm G C F G C) ],
  rhythm => [ [0, 2, 4, 6, 8, 12], [0, 4, 6, 8, 10, 12], [0, 3, 6, 8, 12], [0, 2, 4, 8, 10, 12, 14], [0, 4, 8, 10, 12], [2, 4, 6, 8, 12] ] );

if (!%only || $only{gather}) {
  $seed = 20261213; srand(4113);
  # a small four-string strum: down runs low to high, up runs back, a few hundredths of a second apart
  my $strum = sub { my ($t, $ns, $v, $up) = @_; my @n = $up ? reverse(@$ns) : @$ns;
    for my $k (0 .. $#n) { note(t => $t + $k * .016, f => midi($n[$k] + 12), d => .42, v => $v * (1 - $k * .1), w => 'triangle', a => .004, lp => 2600) } };
  render('HF_Bgm_Gather', \%GATHER, 2, sub { my ($s, $t, $sp, $mel) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $C = $GATHER{ch}[$bar]; my $tt = $t + ($i % 4 == 2 ? $sp * $GATHER{swing} * 2 : 0);
    pizz($t, midi($C->{r} + 12), .17) if $i == 0; pizz($tt, midi($C->{r} + 12), .06) if $i == 6; pizz($t, midi($C->{r} + 19), .12) if $i == 8;   # an easy bass: root, a ghost of it, fifth
    $strum->($t, $C->{n}, .045, 0) if $i == 4 || $i == 12; $strum->($tt, $C->{n}, .026, 1) if $i == 2 || $i == 10 || $i == 14;                 # the little guitar: chk-a chk-a
    my $answer = $bar == 4 || $bar == 5;
    for my $n (@{ $mel->[$bar] }) { next unless $n->[0] == $i;
      if ($answer) { marimba($tt, midi($n->[1]), .07); xylo($tt, midi($n->[1] + 12), .022) }                   # the marimba answers in the middle phrases
      else { whistle($tt, midi($n->[1]), .055, $n->[2] * $sp); glock($tt, midi($n->[1] + 12), .012) if $round == 1 } }   # the clay flute sings
    kick($t, .06) if $i == 0 || $i == 8; hiss($t, .05, 1900, .01, 'bandpass') if $i == 12;                      # a soft step and one clap a bar
    hiss($tt, .04, 7500, $i % 4 == 2 ? .011 : .006, 'highpass') if $i % 2 == 0;                                 # the shaker
    if ($i == 10 && brnd() < .14) { my $f = 3000 + brnd() * 1500; local $TR = 0; note(t => $t + $_ * .09, f => $f * (1 + $_ * .05), d => .07, v => .014, drop => 1.25) for 0 .. 2 }   # a bird now and then
  }, sub { wind(700, .012, 3) });
}
if (!%only || $only{build}) {
  $seed = 20261204; srand(4104);
  render('HF_Bgm_Build', \%BUILD, 2, sub { my ($s, $t, $sp, $mel) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $round = int($s / 128); my $C = $BUILD{ch}[$bar];
    upright($t, midi($C->{r}), .2) if $i == 0; upright($t, midi($C->{r} + 7), .14) if $i == 8; upright($t, midi($C->{r} + ($bar % 2 ? 4 : 12)), .1) if $i == 12;   # the bass walks
    { local $TR = 0;
      knock($t, 880, .07) if $i == 4 || $i == 12; knock($t, 660, .05) if $i == 10; knock($t, 660, .035) if $i == 14 && $bar % 2 == 1;   # the hammer: tok . . tok-tok
      hiss($t, .11, 1700, .012, 'bandpass') if $i == 2 || $i == 6 }                                             # the saw, out and back
    if ($i == 4 || $i == 12) { pizz($t, midi($_), .035) for @{ $C->{n} }[0 .. 2] }
    for my $n (@{ $mel->[$bar] }) { next unless $n->[0] == $i; marimba($t, midi($n->[1] - 12), .085); marimba($t, midi($n->[1]), .03) if $round == 1 }
    glock($t, midi($C->{n}[$i - 12] + 12), .016) if $bar == 7 && $i >= 12;
  });
}
if (!%only || $only{cook}) {
  $seed = 20261205; srand(4105);
  render('HF_Bgm_Cook', \%COOK, 2, sub { my ($s, $t, $sp, $mel) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $C = $COOK{ch}[$bar]; my $tt = $t + ($i % 4 == 2 ? $sp * $COOK{swing} * 2 : 0);
    pizz($t, midi($C->{r}), .2) if $i == 0; pizz($t, midi($C->{r} + 7), .15) if $i == 8;                        # oom-pah
    if ($i == 4 || $i == 12) { pizz($tt, midi($_), .045) for @{ $C->{n} }[0 .. 2] } if ($i == 6 || $i == 14) { pizz($tt, midi($_), .02) for @{ $C->{n} }[1 .. 2] }
    my $runBar = $bar == 4 || $bar == 5;
    for my $n (@{ $mel->[$bar] }) { next unless $n->[0] == $i;
      if ($runBar) { xylo($tt, midi($n->[1]), .06); xylo($tt, midi($n->[1] + 12), .03) } else { toyPiano($tt, midi($n->[1]), .065); glock($tt, midi($n->[1] + 12), .016) } }
    kick($t, .09) if $i == 0 || $i == 8;
    hiss($tt, .05, 7000, $i % 4 == 2 ? .012 : .006, 'highpass');                                                # the pan sizzles on every step
    { local $TR = 0;
      knock($t, 1500, .028) if $i == 12 && $bar % 2 == 0; knock($t, 1500, .02) if $i == 14 && $bar % 2 == 0;     # a spoon on the pot rim
      plop($t + brnd() * $sp, 420 + brnd() * 380, .03) if $i % 4 == 1 && brnd() < .45 }                         # bubbles
  });
}
