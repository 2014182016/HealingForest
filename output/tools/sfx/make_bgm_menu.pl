#!/usr/bin/perl
# Renders the main screen's tune "숲의 아침" to a WAV loop (44.1 kHz, 16-bit, mono), 2026-12-01
# (user: "힐링 느낌으로 다시 만들어줘"). A slow, quiet piece: 60 beats a minute, 16 bars = 64 seconds.
#   pad    soft sines, two slightly detuned voices a note, each chord swelling in over two seconds and out over three
#   bass   one low sine a chord
#   thumb  a thumb-piano figure on the chord's notes, an octave up, with rests
#   bell   a sparse pentatonic melody of small bells
# Everything is written round the loop (a tail that runs past the end comes back in at the start) and the echo is
# worked out round it too, so the file loops without a seam.
# Usage: perl output/tools/sfx/make_bgm_menu.pl <output file>
use strict; use warnings;
my $out = shift or die "usage: make_bgm_menu.pl <output file>\n";
my $SR = 44100; my $TAU = 6.28318530717959;
my $BEAT = 1.0; my $BARS = 16; my $LEN = $BARS * 4 * $BEAT; my $N = int($LEN * $SR);
my @buf = (0) x $N;
srand(20261201);
sub hz { return 440 * 2 ** (($_[0] - 69) / 12) }

# one partial: a sine from $at for $dur seconds with an envelope given as a code ref of (t, dur) -> 0..1
sub tone { my ($at, $dur, $f, $vol, $env) = @_;
  my $i0 = int($at * $SR); my $n = int($dur * $SR); my $w = $TAU * $f / $SR; my $ph = rand($TAU);
  for my $i (0 .. $n - 1) { my $t = $i / $SR; $buf[($i0 + $i) % $N] += $vol * $env->($t, $dur) * sin($ph + $w * $i) } }

# pad: slow swell in, slow fall away, a faint slow tremble
sub pad { my ($at, $hold, $m, $vol) = @_;
  my ($in, $rel) = (2.2, 3.2); my $dur = $hold + $rel;
  for my $det (-.0016, .0016) {
    my $trem = rand($TAU);
    tone($at, $dur, hz($m) * (1 + $det), $vol * .5, sub { my ($t) = @_;
      my $e = $t < $in ? sin(1.5707963 * $t / $in) ** 2 : ($t > $hold ? cos(1.5707963 * ($t - $hold) / $rel) ** 2 : 1);
      return $e * (1 + .08 * sin($trem + $t * 1.3)) }) }
  # a breath of the octave above, much quieter, keeps the pad from sounding hollow
  tone($at, $dur, hz($m) * 2, $vol * .07, sub { my ($t) = @_; return $t < $in ? sin(1.5707963 * $t / $in) ** 2 : ($t > $hold ? cos(1.5707963 * ($t - $hold) / $rel) ** 2 : 1) }) }
sub pluck { my ($tau, $atk) = @_; return sub { my ($t) = @_; return ($t < $atk ? $t / $atk : 1) * exp(-($t - $atk > 0 ? $t - $atk : 0) / $tau) } }
# thumb piano: a round note with a short woody tick on top
sub thumb { my ($at, $m, $vol) = @_; my $f = hz($m);
  tone($at, 2.6, $f, $vol, pluck(.55, .008)); tone($at, .5, $f * 3.0, $vol * .12, pluck(.07, .004)); tone($at, 1.4, $f * 2.0, $vol * .1, pluck(.3, .008)) }
# small bell: a clear note that rings on, with two soft upper partials
sub bell { my ($at, $m, $vol) = @_; my $f = hz($m);
  tone($at, 5.5, $f, $vol, pluck(1.25, .006)); tone($at, 3.2, $f * 2.0, $vol * .22, pluck(.7, .005)); tone($at, 1.6, $f * 3.01, $vol * .07, pluck(.32, .004)); tone($at, .9, $f * 4.2, $vol * .03, pluck(.16, .003)) }

# two bars a chord: C major 9, A minor 9, F major 9, G with the sixth; twice, the second time with another melody
my %CH = ( C => { bass => 36, n => [60, 64, 67, 71, 74] }, Am => { bass => 33, n => [57, 60, 64, 67, 71] },
           F => { bass => 29, n => [53, 57, 60, 64, 67] }, G => { bass => 31, n => [55, 59, 62, 64, 69] } );
my @SEQ = qw(C Am F G C Am F G);
# thumb-piano figure over 16 half-beats: which note of the chord (-1 = rest)
my @FIG = (0, 2, 4, 2, 1, 3, 4, -1, 0, 2, 3, 2, 1, 4, -1, -1);
# melody: [beat within the two bars, note]
my @MEL = ( [[0, 76], [3, 79], [4, 81], [6.5, 79]], [[0, 76], [2, 74], [4, 72], [6, 76]], [[0, 81], [3, 79], [4, 76], [6, 72]], [[0, 74], [2, 76], [4, 79], [7, 74]],
            [[0, 84], [3, 81], [4, 79], [6, 76]], [[0, 79], [2, 76], [4, 81], [6.5, 79]], [[0, 76], [2, 72], [4, 74], [6, 76]], [[0, 74], [3, 71], [4, 74], [6, 79]] );
for my $c (0 .. $#SEQ) {
  my $ch = $CH{$SEQ[$c]}; my $t0 = $c * 8 * $BEAT;
  print STDERR "chord ", $c + 1, " / ", scalar(@SEQ), "\n";
  pad($t0 - .6, 8 * $BEAT + .6, $_, .12) for @{ $ch->{n} };
  # bass: the root and, very quietly, the octave above it
  my $bf = hz($ch->{bass} + 12);
  tone($t0, 8.5, $bf, .2, sub { my ($t) = @_; return ($t < .25 ? $t / .25 : 1) * exp(-($t > .25 ? $t - .25 : 0) / 3.6) });
  tone($t0, 6, $bf * 2, .04, sub { my ($t) = @_; return ($t < .25 ? $t / .25 : 1) * exp(-($t > .25 ? $t - .25 : 0) / 2) });
  for my $h (0 .. $#FIG) { next if $FIG[$h] < 0; thumb($t0 + $h * $BEAT / 2 + (rand() - .5) * .012, $ch->{n}[$FIG[$h]] + 12, .1 * (($h % 4 == 0) ? 1 : .72 + rand() * .12)) }
  bell($t0 + $_->[0] * $BEAT + .004, $_->[1], .15) for @{ $MEL[$c] };
}
# echo: three quarters of a beat, worked out round the loop (three turns settle it)
my $D = int(.75 * $BEAT * $SR); my $FB = .34; my @wet = @buf;
for my $pass (1 .. 3) { for my $i (0 .. $N - 1) { $wet[$i] = $buf[$i] + $FB * $wet[($i - $D) % $N] } }
# a little of the echo, softened (the mean of neighbouring samples takes its edge off)
for my $i (0 .. $N - 1) { my $e = ($wet[($i - $D) % $N] + $wet[($i - $D - 1) % $N] + $wet[($i - $D - 2) % $N]) / 3; $buf[$i] += .32 * $e }
my $peak = 0; for (@buf) { my $a = abs($_); $peak = $a if $a > $peak }
my $g = .82 * 32767 / ($peak || 1);
my $data = pack('s<*', map { int($_ * $g) } @buf);
open(my $fh, '>:raw', $out) or die "cannot write $out: $!\n";
print $fh 'RIFF', pack('V', 36 + length($data)), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length($data)), $data;
close($fh);
printf STDERR "wrote %s: %.1f s, peak %.3f\n", $out, $N / $SR, $peak;
