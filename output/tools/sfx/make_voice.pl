#!/usr/bin/perl
# The characters' mumbling voice (2026-12-24, user: "작고 귀엽게 웅얼거리는 목소리"): four short babbles of 2 to 4 syllables,
# no words. Synthesised here: a glottal pulse train through three vowel resonances of a small mouth; every syllable begins
# with a closed-mouth hum (m, n) and opens only half way, which makes it a mumble. FMClient A.mumble plays them on the
# Scene sources CR_Voice_1..4, higher or lower for each kind of character.
# Usage: perl output/tools/sfx/make_voice.pl <output folder>     writes HF_Voice_1.wav .. HF_Voice_4.wav (44.1 kHz, mono)
use strict; use warnings;
my $out = shift or die "usage: make_voice.pl <output folder>\n"; my $SR = 44100; my $PI = 3.14159265358979; srand(20261224);
# a vowel: its three resonances (Hz), for a mouth a third smaller than a grown-up's
my %V = (u => [430, 1050, 3300], o => [560, 1200, 3400], a => [860, 1650, 3600], e => [600, 2350, 3700], i => [400, 2900, 4000], y => [450, 1900, 3500], m => [300, 1300, 2900]);
# a phrase: [seconds, vowel, pitch at the start, pitch at the end, loudness, hum before it (share of the syllable)]
my @P = (
  [ [.13, 'u', 330, 355, .8, .4], [.12, 'o', 370, 350, .9, .25], [.2, 'a', 380, 300, 1, .3] ],
  [ [.11, 'o', 390, 410, .9, .35], [.22, 'y', 420, 480, 1, .3] ],
  [ [.1, 'e', 400, 380, .8, .4], [.1, 'u', 360, 370, .8, .2], [.11, 'a', 400, 380, 1, .3], [.19, 'o', 350, 290, .9, .35] ],
  [ [.12, 'a', 350, 390, .9, .4], [.09, 'i', 430, 420, .8, .2], [.2, 'u', 400, 330, .9, .3] ] );
mkdir $out unless -d $out;
my $no = 0;
for my $ph (@P) {
  $no++; my @b; my $phase = 0; my @st = map { [0, 0] } 1 .. 3; my @f = @{ $V{m} }; my $lp = 0; my $t0 = 0;
  for my $s (@$ph) {
    my ($d, $v, $p0, $p1, $vol, $hum) = @$s; my $n = int($d * $SR);
    for my $i (0 .. $n - 1) {
      my $k = $i / $n; my $t = $t0 + $i / $SR;
      my $open = $k < $hum ? 0 : ($k - $hum) / .22; $open = 1 if $open > 1; $open *= (1 - $k) / .2 if $k > .8; # closes again
      my $f0 = ($p0 + ($p1 - $p0) * $k) * (1 + .012 * sin(2 * $PI * 6.5 * $t));
      $phase += $f0 / $SR; $phase -= int $phase;
      my $g = $phase < .6 ? sin($PI * $phase / .6) ** 2 : 0;                     # one opening of the vocal folds
      $g = $g - .3 + (rand(2) - 1) * .03 * $open;                                # and a little breath
      my $y = 0; my @bw = (90, 130, 220); my @am = (1, .16 + .42 * $open, .03 + .13 * $open);
      for my $r (0 .. 2) {
        my $want = $V{m}[$r] + ($V{$v}[$r] - $V{m}[$r]) * $open; $f[$r] += ($want - $f[$r]) * .004;
        my $R = exp(-$PI * $bw[$r] / $SR); my $c = 2 * $R * cos(2 * $PI * $f[$r] / $SR);
        my $o = (1 - $R) * 2 * $g + $c * $st[$r][0] - $R * $R * $st[$r][1]; $st[$r][1] = $st[$r][0]; $st[$r][0] = $o; $y += $o * $am[$r];
      }
      my $env = $k < .1 ? $k / .1 : ($k > .85 ? (1 - $k) / .15 : 1); $env = .25 + .75 * $env if $s != $ph->[0] && $k < .1 || $s != $ph->[-1] && $k > .85;
      $lp += ($y * $env * $vol * (.55 + .45 * $open) - $lp) * .42;               # soft, as from behind a paw
      push @b, $lp;
    }
    $t0 += $d;
  }
  my $mean = 0; $mean += $_ for @b; $mean /= @b; $_ -= $mean for @b;
  my $N = @b; for my $i (0 .. 440) { $b[$i] *= $i / 441; $b[$N - 1 - $i] *= $i / 441 }
  my $pk = 0; for (@b) { $pk = abs if abs > $pk } my $data = pack 's<*', map { int($_ / $pk * .8 * 32767) } @b;
  open my $h, '>:raw', "$out/HF_Voice_$no.wav" or die $!;
  print $h 'RIFF', pack('V', 36 + length $data), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length $data), $data; close $h;
  my $zc = 0; $b[$_] * $b[$_ - 1] < 0 and $zc++ for 1 .. $#b; my $sq = 0; $sq += ($_ / $pk) ** 2 for @b;
  printf "HF_Voice_%d %.2f s  rms %.2f  zero crossings/s %d\n", $no, $N / $SR, sqrt($sq / $N), $zc / ($N / $SR);
}
