#!/usr/bin/perl
# Renders the camp's tunes in the manner of the main screen's "숲의 아침" (make_bgm_menu.pl), 2026-12-01
# (user: "이런 느낌으로 인게임 배경음부터 각 미니게임의 bgm 모두 바꿔줘"): the same four voices - a soft pad, a low bass,
# a thumb-piano figure and a sparse melody of small bells - with an echo, each tune in its own key, pace and turn
# of chords. All are written round their loop, so they repeat without a seam (44.1 kHz, 16-bit, mono).
#   (the camp's day and night tunes were made here at first, "햇살 숲길" and "별빛 모닥불"; the same day they went back to
#   the manner of the first two, see make_bgm_camp.pl, and are no longer rendered by this script)
#   (the gathering, building and cooking tunes were here too; they were written again to suit their work, in
#   make_bgm_camp.pl. Only the fireworks' tune is left here.)
#   HF_Bgm_Fire   "별빛 불꽃"     the ending's fireworks E major, 66, 8 bars
# A tune is written in C (chords C, Am, F, G, Dm, Em; melody notes of the C pentatonic) and moved to its key by "tr".
# Usage: perl output/tools/sfx/make_bgm_set.pl <output folder> [name ...]
use strict; use warnings;
my $dir = shift or die "usage: make_bgm_set.pl <output folder> [name ...]\n";
my %only = map { $_ => 1 } @ARGV;
my $SR = 44100; my $TAU = 6.28318530717959;
my ($N, @buf);
sub hz { return 440 * 2 ** (($_[0] - 69) / 12) }
sub tone { my ($at, $dur, $f, $vol, $env) = @_;
  my $i0 = int($at * $SR); my $n = int($dur * $SR); my $w = $TAU * $f / $SR; my $ph = rand($TAU);
  for my $i (0 .. $n - 1) { my $t = $i / $SR; $buf[($i0 + $i) % $N] += $vol * $env->($t, $dur) * sin($ph + $w * $i) } }
sub swell { my ($in, $hold, $rel) = @_; return sub { my ($t) = @_; return $t < $in ? sin(1.5707963 * $t / $in) ** 2 : ($t > $hold ? cos(1.5707963 * ($t - $hold) / $rel) ** 2 : 1) } }
sub pad { my ($at, $hold, $m, $vol) = @_;
  my $in = $hold < 5 ? $hold * .4 : 2.2; my $rel = $hold < 5 ? 2.4 : 3.2; my $dur = $hold + $rel; my $e = swell($in, $hold, $rel);
  for my $det (-.0016, .0016) { my $trem = rand($TAU); tone($at, $dur, hz($m) * (1 + $det), $vol * .5, sub { my ($t) = @_; return $e->($t) * (1 + .08 * sin($trem + $t * 1.3)) }) }
  tone($at, $dur, hz($m) * 2, $vol * .07, $e) }
sub pluck { my ($tau, $atk) = @_; return sub { my ($t) = @_; return ($t < $atk ? $t / $atk : 1) * exp(-($t - $atk > 0 ? $t - $atk : 0) / $tau) } }
# wood = 0..1: how much of the dry woody tick the thumb piano has
sub thumb { my ($at, $m, $vol, $wood) = @_; my $f = hz($m);
  tone($at, 2.6, $f, $vol, pluck(.55 - .2 * $wood, .008)); tone($at, .5, $f * 3.0, $vol * (.12 + .2 * $wood), pluck(.07, .004)); tone($at, 1.4, $f * 2.0, $vol * .1, pluck(.3, .008)) }
sub bell { my ($at, $m, $vol) = @_; my $f = hz($m);
  tone($at, 5.5, $f, $vol, pluck(1.25, .006)); tone($at, 3.2, $f * 2.0, $vol * .22, pluck(.7, .005)); tone($at, 1.6, $f * 3.01, $vol * .07, pluck(.32, .004)); tone($at, .9, $f * 4.2, $vol * .03, pluck(.16, .003)) }

my %CH = ( C => { bass => 36, n => [60, 64, 67, 71, 74] }, Am => { bass => 33, n => [57, 60, 64, 67, 71] }, F => { bass => 29, n => [53, 57, 60, 64, 67] },
           G => { bass => 31, n => [55, 59, 62, 64, 69] }, Dm => { bass => 38, n => [53, 57, 60, 62, 65] }, Em => { bass => 28, n => [52, 55, 59, 62, 67] } );
# melody phrases over a chord's two bars: [beat, note]
my %PH = (
  C  => [ [[0, 76], [3, 79], [4, 81], [6.5, 79]], [[0, 84], [3, 81], [4, 79], [6, 76]], [[0, 79], [2, 76], [4, 72], [6, 74]], [[1, 72], [2, 76], [4, 79], [6, 84]] ],
  Am => [ [[0, 76], [2, 74], [4, 72], [6, 76]], [[0, 79], [2, 76], [4, 81], [6.5, 79]], [[0, 81], [3, 84], [4, 81], [6, 76]] ],
  F  => [ [[0, 81], [3, 79], [4, 76], [6, 72]], [[0, 76], [2, 72], [4, 74], [6, 76]], [[0, 72], [2, 77], [4, 81], [6, 79]] ],
  G  => [ [[0, 74], [2, 76], [4, 79], [7, 74]], [[0, 74], [3, 71], [4, 74], [6, 79]], [[0, 79], [2, 74], [4, 71], [6, 74]] ],
  Dm => [ [[0, 77], [2, 74], [4, 72], [6, 74]], [[0, 74], [3, 77], [4, 81], [6, 79]] ],
  Em => [ [[0, 79], [2, 76], [4, 71], [6, 74]], [[0, 76], [3, 79], [4, 83], [6, 79]] ] );
# thumb-piano figures over 16 half-beats (which note of the chord, -1 = rest)
my %FIG = ( calm => [0, 2, 4, 2, 1, 3, 4, -1, 0, 2, 3, 2, 1, 4, -1, -1], walk => [0, 2, 4, 2, 1, 3, 4, 3, 0, 2, 4, 2, 3, 4, 2, -1],
            still => [0, -1, 2, -1, 4, -1, 2, -1, 1, -1, 3, -1, 4, -1, -1, -1], tap => [0, 4, 2, 4, 1, 4, 3, 4, 0, 4, 2, 4, 1, 3, -1, -1],
            bounce => [0, 2, -1, 4, 2, -1, 3, 4, 0, 2, -1, 4, 3, 2, 1, -1], fall => [4, 2, 0, 2, 4, 3, 1, -1, 4, 2, 0, 2, 3, 4, -1, -1] );
# seq: [chord, melody phrase, figure] per two bars. Volumes: pad, bass, thumb, bell. bo = the bells' octave shift.
my @TUNES = (
  { name => 'HF_Bgm_Fire', bpm => 66, tr => 4, seed => 16, pad => .13, bass => .18, th => .09, bell => .17, wood => 0, fb => .42,
    seq => [ ['F', 2, 'fall'], ['C', 1, 'fall'], ['G', 1, 'fall'], ['Am', 2, 'calm'] ] } );

for my $T (@TUNES) {
  next if %only && !$only{ $T->{name} };
  srand(20261201 + $T->{seed});
  my $beat = 60 / $T->{bpm}; my @seq = @{ $T->{seq} }; my $span = 8 * $beat; my $tr = $T->{tr};
  $N = int(@seq * $span * $SR + .5); @buf = (0) x $N;
  for my $c (0 .. $#seq) {
    my ($cn, $pi, $fg) = @{ $seq[$c] }; my $ch = $CH{$cn}; my $t0 = $c * $span;
    print STDERR "$T->{name}: chord ", $c + 1, " / ", scalar(@seq), "\n";
    pad($t0 - .6, $span + .6, $_ + $tr, $T->{pad}) for @{ $ch->{n} };
    my $bf = hz($ch->{bass} + 12 + $tr);
    tone($t0, $span + .5, $bf, $T->{bass}, sub { my ($t) = @_; return ($t < .25 ? $t / .25 : 1) * exp(-($t > .25 ? $t - .25 : 0) / ($span * .45)) });
    tone($t0, $span * .75, $bf * 2, $T->{bass} * .2, sub { my ($t) = @_; return ($t < .25 ? $t / .25 : 1) * exp(-($t > .25 ? $t - .25 : 0) / ($span * .25)) });
    my @fig = @{ $FIG{$fg} };
    for my $h (0 .. $#fig) { next if $fig[$h] < 0; thumb($t0 + $h * $beat / 2 + (rand() - .5) * .012, $ch->{n}[$fig[$h]] + 12 + $tr, $T->{th} * (($h % 4 == 0) ? 1 : .72 + rand() * .12), $T->{wood}) }
    bell($t0 + $_->[0] * $beat + .004, $_->[1] + $tr, $T->{bell}) for @{ $PH{$cn}[$pi] };
  }
  # echo of three quarters of a beat, worked out round the loop, then a softened part of it mixed in
  my $D = int(.75 * $beat * $SR); my $FB = $T->{fb}; my @wet = @buf;
  for my $pass (1 .. 3) { for my $i (0 .. $N - 1) { $wet[$i] = $buf[$i] + $FB * $wet[($i - $D) % $N] } }
  for my $i (0 .. $N - 1) { $buf[$i] += .32 * ($wet[($i - $D) % $N] + $wet[($i - $D - 1) % $N] + $wet[($i - $D - 2) % $N]) / 3 }
  my $peak = 0; for (@buf) { my $a = abs($_); $peak = $a if $a > $peak }
  my $g = .82 * 32767 / ($peak || 1);
  my $data = pack('s<*', map { int($_ * $g) } @buf);
  my $out = "$dir/$T->{name}.wav";
  open(my $fh, '>:raw', $out) or die "cannot write $out: $!\n";
  print $fh 'RIFF', pack('V', 36 + length($data)), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length($data)), $data;
  close($fh);
  printf STDERR "wrote %s: %.1f s, peak %.3f\n", $out, $N / $SR, $peak;
}
