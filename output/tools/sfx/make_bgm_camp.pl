#!/usr/bin/perl
# Renders the camp's own two tunes as they were first written for the prototype (output/prototype/camp3d_game.html,
# DAY2 / NIGHT2, dayStep / nightStep), 2026-12-01 (user: "낮 캠핑장 - 기존 햇살 마당과 비슷한 느낌으로", "밤 영업 - 기존
# 별빛 캠프와 비슷한 느낌으로"): the same chords, pace, instruments and way of drawing the melody, with a new draw.
#   HF_Bgm_Day    "햇살 마당"  124 beats a minute, bouncy, C major (C G/B Am F C F G C). Plucked strings play an oom-pah
#                 bass and chords, a toy piano sings with a xylophone an octave up, a whistle takes the middle phrases,
#                 a soft kick, claps and a shaker keep the step, a glockenspiel run closes every second bar.
#                 Four rounds of eight bars (61.9 s), a new set of phrases after two.
#   HF_Bgm_Night  "별빛 캠프"  66 beats a minute, slow, around D flat. A soft electric piano holds long chords, a music
#                 box plays a few notes high up, the bass hums, crickets and the wind carry on. Two rounds (58.2 s).
# The melody is phrases A A' B and a close (two bars each), drawn from the scale with a seeded die, as the prototype did.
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
  if (($o{w} || 'sine') eq 'triangle') { @har = (); my $sg = 1; for (my $h = 1; $h <= 9; $h += 2) { push @har, [$h, $sg * .8106 / ($h * $h)]; $sg = -$sg } }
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

my %DAY = ( bpm => 124, swing => .12, top => 6, scale => [72, 74, 76, 79, 81, 84, 86, 88, 91],
  ch => [ { r => 36, n => [60, 64, 67, 72] }, { r => 35, n => [59, 62, 67, 71] }, { r => 45, n => [60, 64, 69, 72] }, { r => 41, n => [60, 65, 69, 72] },
          { r => 36, n => [60, 64, 67, 72] }, { r => 41, n => [60, 65, 69, 72] }, { r => 43, n => [59, 62, 67, 71] }, { r => 36, n => [60, 64, 67, 72] } ],
  rhythm => [ [0, 2, 4, 6, 8, 12], [0, 4, 6, 8, 10, 12], [0, 3, 6, 8, 12], [0, 2, 4, 8, 10, 12, 14], [0, 4, 8, 10, 12], [2, 4, 6, 8, 12], [0, 2, 4, 8] ] );
my %NIGHT = ( bpm => 66, swing => 0, scale => [68, 70, 72, 75, 77, 80, 82, 84, 87],
  ch => [ { r => 37, n => [61, 65, 68, 72] }, { r => 36, n => [60, 63, 67, 70] }, { r => 34, n => [58, 61, 65, 68] }, { r => 39, n => [61, 63, 67, 70] },
          { r => 37, n => [61, 65, 68, 72] }, { r => 41, n => [60, 65, 68, 72] }, { r => 42, n => [61, 66, 70, 73] }, { r => 44, n => [60, 63, 68, 70] } ],
  rhythm => [ [0, 8], [0, 6, 12], [4, 8], [0, 12], [0, 4, 8] ] );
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
  my $sp = 60 / $T->{bpm} / 4; my $steps = $rounds * 128; $N = int($steps * $sp * $SR + .5); @buf = (0) x $N;
  my $mel;
  for my $s (0 .. $steps - 1) { $mel = makeMel($T) if $s % 256 == 0; print STDERR "$name: bar ", $s / 16 + 1, " / ", $steps / 16, "\n" if $s % 64 == 0; $stepFn->($s, $s * $sp, $sp, $mel) }
  $after->() if $after;
  # the little room echo both tunes share: .27 s, fed back through a low-pass, a third of it mixed in
  my $D = int(.27 * $SR); my $k = 1 - exp(-$TAU * 2400 / $SR); my @y = (0) x $N; my $lp = 0;
  for my $pass (1 .. 3) { for my $i (0 .. $N - 1) { my $j = ($i - $D) % $N; $lp += $k * ($buf[$j] + .32 * $y[$j] - $lp); $y[$i] = $lp } }
  $buf[$_] += .35 * $y[$_] for 0 .. $N - 1;
  my $peak = 0; for (@buf) { my $a = abs($_); $peak = $a if $a > $peak }
  my $g = .82 * 32767 / ($peak || 1); my $data = pack('s<*', map { int($_ * $g) } @buf);
  my $out = "$dir/$name.wav"; open(my $fh, '>:raw', $out) or die "cannot write $out: $!\n";
  print $fh 'RIFF', pack('V', 36 + length($data)), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length($data)), $data; close($fh);
  printf STDERR "wrote %s: %.1f s, peak %.3f\n", $out, $N / $SR, $peak }

if (!%only || $only{day}) {
  $seed = 20261201; srand(4101);
  render('HF_Bgm_Day', \%DAY, 4, sub { my ($s, $t, $sp, $mel) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $C = $DAY{ch}[$bar]; my $tt = $t + ($i % 4 == 2 ? $sp * $DAY{swing} * 2 : 0);
    pizz($t, midi($C->{r}), .2) if $i == 0; pizz($t, midi($C->{r} + 7), .15) if $i == 8; pizz($tt, midi($C->{r} + 12), .09) if $i == 14 && $bar % 2 == 1;   # oom-pah: root, fifth
    if ($i == 4 || $i == 12) { pizz($tt, midi($_), .045) for @{ $C->{n} }[0 .. 2] } if ($i == 6 || $i == 10) { pizz($tt, midi($_), .022) for @{ $C->{n} }[1 .. 2] }
    my $whistleBar = $bar == 4 || $bar == 5;
    for my $n (@{ $mel->[$bar] }) { next unless $n->[0] == $i;
      if ($whistleBar) { whistle($tt, midi($n->[1]), .05, $n->[2] * $sp) } else { toyPiano($tt, midi($n->[1]), .07); xylo($tt, midi($n->[1] + 12), .028) } }
    kick($t, .11) if $i == 0 || $i == 8; hiss($t, .06, 1900, .016, 'bandpass') if $i == 4 || $i == 12;          # soft kick and claps
    hiss($tt, .035, 8500, $i % 4 == 2 ? .016 : .009, 'highpass') if $i % 2 == 0;                               # the shaker
    glock($tt, midi($C->{n}[$i - 12] + 24), .02) if $bar % 2 == 1 && $i >= 12;                                 # a little run up to close the phrase
    if ($i == 10 && brnd() < .12) { my $f = 3200 + brnd() * 1200; note(t => $t + $_ * .09, f => $f * (1 + $_ * .05), d => .07, v => .014, drop => 1.25) for 0 .. 2 }   # a bird
  }, sub { wind(700, .012, 5) });
}
if (!%only || $only{night}) {
  $seed = 20261202; srand(4102);
  render('HF_Bgm_Night', \%NIGHT, 2, sub { my ($s, $t, $sp, $mel) = @_;
    my $i = $s % 16; my $bar = int($s / 16) % 8; my $C = $NIGHT{ch}[$bar];
    if ($i == 0) { note(t => $t, f => midi($C->{r}), d => $sp * 15, v => .1, a => .05, lp => 300); epiano($t + brnd() * .04, midi($_), .028, $sp * 15) for @{ $C->{n} } }   # a held chord over a humming bass
    if ($i == 8 && $bar % 2 == 1) { epiano($t + brnd() * .03, midi($_), .016, $sp * 7) for @{ $C->{n} }[1 .. 3] }
    for my $n (@{ $mel->[$bar] }) { musicBox($t, midi($n->[1] + 12), .045) if $n->[0] == $i }
    musicBox($t, midi($C->{n}[3] + 24), .018) if $i == 14 && brnd() < .3;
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
my %GATHER = ( bpm => 96, swing => .16, tr => -3, scale => $DAY{scale}, ch => [ map { $CHORD{$_} } qw(C G Am F C G F C) ],
  rhythm => [ [0, 8], [0, 6, 12], [0, 4, 8, 12], [0, 8, 12], [4, 8, 12], [0, 6, 8, 12] ] );
my %BUILD = ( bpm => 100, swing => 0, tr => -3, scale => $DAY{scale}, ch => [ map { $CHORD{$_} } qw(C C F G Am F G C) ],
  rhythm => [ [0, 4, 8, 12], [0, 4, 8], [0, 2, 4, 8, 12], [0, 8, 12], [0, 4, 6, 8, 12], [4, 8, 12, 14] ] );
my %COOK = ( bpm => 132, swing => .14, tr => -7, scale => $DAY{scale}, ch => [ map { $CHORD{$_} } qw(C Am Dm G C F G C) ],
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
