#!/usr/bin/perl
# Renders the mini-game sound effects to WAV files (44.1 kHz, 16-bit, mono).
# Version 2 (2026-11-15): each sound is modelled on the thing that makes it - what is struck, what it is made of, what
# follows the blow - instead of one burst of noise and one tone. Layers:
#   nz  filtered white noise      dur type f0 f1 vol at q atk tau am
#   md  a ringing mode (sine)     f f1 tau vol at            (struck wood, stone and metal ring at a few fixed pitches)
#   gr  crackle: filtered noise in random grains              dur type f0 f1 vol at q rate gdec atk tau
# atk = seconds to full loudness, tau = seconds to fall to about a third (default dur / 4.6, i.e. gone by the end),
# f1 = frequency at the end (omitted: fixed), am = tremolo in Hz (saw teeth, bristles), rate = grains a second.
# Each file is normalised to the same peak, so loudness is set by whoever plays it.
# Usage: perl output/tools/sfx/make_sfx.pl <output folder> [only these names ...]   (the grains are random: a file made again differs a little)
use strict; use warnings;
my $out = shift or die "usage: make_sfx.pl <output folder>\n";
my $SR = 44100; my $PI = 3.14159265358979;
srand(20261115);
sub rr { my ($a, $b) = @_; return $a + rand($b - $a) }

# a handful of bubbles: short sine chirps that rise, scattered over a stretch of time
sub bubbles { my ($n, $t0, $t1, $fa, $fb, $vol) = @_;
  return map { my $f = rr($fa, $fb); { t => 'md', f => $f, f1 => $f * rr(1.4, 1.9), tau => rr(.012, .022), dur => rr(.04, .08), vol => $vol * rr(.5, 1), at => rr($t0, $t1) } } 1 .. $n }
# one hard knock: a click and the modes of whatever was struck  ([freq, tau, vol], ...)
sub knock { my ($at, $click, $cf, @modes) = @_;
  return ({ t => 'nz', dur => .012, type => 'highpass', f0 => $cf, vol => $click, at => $at, tau => .003 },
          map { { t => 'md', f => $_->[0], tau => $_->[1], vol => $_->[2], at => $at } } @modes) }

my %SFX = (
  # axe into a trunk: the bite of the blade, the trunk's dull woody ring, a low thump through the ground, splinters after
  chop => [ { t => 'nz', dur => .05, type => 'lowpass', f0 => 3200, f1 => 500, vol => 1, tau => .012 },
            knock(0, .5, 2500, [175, .055, .9], [310, .04, .6], [540, .028, .4], [880, .015, .25]),
            { t => 'md', f => 95, f1 => 55, tau => .06, dur => .2, vol => .8 },
            { t => 'gr', dur => .16, type => 'bandpass', f0 => 2600, f1 => 1800, q => 2, vol => .3, at => .025, rate => 140, gdec => .004 } ],
  # pickaxe on rock: a hard stony crack, the iron head ringing, then the rock giving way and grit falling
  crack => [ knock(0, .45, 3500, [2150, .018, .5], [3420, .014, .4], [5230, .01, .3], [3950, .09, .2]),
             { t => 'nz', dur => .04, type => 'bandpass', f0 => 1800, q => .8, vol => .8, tau => .01 },
             { t => 'nz', dur => .32, type => 'lowpass', f0 => 420, f1 => 160, vol => 1.6, at => .012, atk => .008, tau => .09 },
             { t => 'gr', dur => .36, type => 'bandpass', f0 => 1400, f1 => 600, q => 1.4, vol => 1.3, at => .03, rate => 130, gdec => .007, tau => .13 } ],
  # hammer on a chisel: a bright metal tink and a few chips of stone
  chip => [ knock(0, .7, 5000, [3250, .05, .9], [5120, .035, .6], [7350, .02, .35], [1900, .012, .4]),
            { t => 'gr', dur => .12, type => 'bandpass', f0 => 2200, f1 => 1200, q => 1.5, vol => .3, at => .015, rate => 90, gdec => .005 } ],
  # one stroke of a hand saw: teeth rasping through wood, rising as the stroke speeds up, over the plank's low hum
  saw => [ { t => 'nz', dur => .3, type => 'bandpass', f0 => 1500, f1 => 2300, q => 3, vol => 1, atk => .03, tau => .16, am => 85 },
           { t => 'nz', dur => .3, type => 'highpass', f0 => 4500, vol => .25, atk => .03, tau => .14, am => 85 },
           { t => 'nz', dur => .28, type => 'lowpass', f0 => 260, vol => .45, atk => .04, tau => .14 } ],
  # spear into water: the slap on the surface, the wash closing over, bubbles coming up
  splash => [ { t => 'nz', dur => .06, type => 'bandpass', f0 => 1700, q => .7, vol => 1, tau => .015 },
              { t => 'nz', dur => .45, type => 'lowpass', f0 => 2800, f1 => 500, vol => .7, at => .01, atk => .02, tau => .11 },
              { t => 'nz', dur => .3, type => 'highpass', f0 => 4000, vol => .2, at => .01, atk => .015, tau => .07 },
              bubbles(6, .08, .36, 380, 900, .45) ],
  # sand swept aside: a soft dry hiss that swells and falls, with grains skittering
  sand => [ { t => 'nz', dur => .34, type => 'bandpass', f0 => 3600, f1 => 6200, q => .8, vol => .9, atk => .09, tau => .1 },
            { t => 'gr', dur => .32, type => 'highpass', f0 => 6000, vol => .35, rate => 320, gdec => .002, atk => .08, tau => .1 } ],
  # two clam shells knocking: small, hard, hollow clicks
  clack => [ knock(0, .8, 4500, [2650, .012, .9], [4120, .009, .6], [6240, .006, .4], [1380, .014, .35]),
             knock(.065, .6, 4500, [2980, .011, .7], [4610, .008, .5], [6900, .006, .3], [1540, .012, .3]) ],
  # one leaf of an old diary turned (2026-12-24): the finger lifts the corner (a few dry crackles), the leaf sweeps over
  # through the air (a hiss that rises, wavers as the paper bends, and falls) and lies down with a soft flat pat
  page => [ { t => 'gr', dur => .12, type => 'bandpass', f0 => 3400, f1 => 4600, q => 1.2, vol => .75, rate => 170, gdec => .003, atk => .02, tau => .05 },
            { t => 'nz', dur => .34, type => 'bandpass', f0 => 1100, f1 => 4300, q => .9, vol => .85, at => .06, atk => .15, tau => .07 },
            { t => 'nz', dur => .3, type => 'highpass', f0 => 5200, vol => .2, at => .09, atk => .13, tau => .06 },
            { t => 'gr', dur => .26, type => 'bandpass', f0 => 2300, f1 => 3000, q => 1.4, vol => .6, at => .12, rate => 95, gdec => .005, atk => .06, tau => .08 },
            { t => 'nz', dur => .09, type => 'lowpass', f0 => 1500, f1 => 420, vol => .95, at => .37, atk => .003, tau => .02 },
            { t => 'gr', dur => .14, type => 'highpass', f0 => 4800, vol => .25, at => .39, rate => 120, gdec => .003, tau => .04 } ],
  # the diary's cover opened: the leather and the spine creak a little, the board swings over and lands on the desk
  cover => [ { t => 'gr', dur => .22, type => 'bandpass', f0 => 620, f1 => 900, q => 5, vol => .8, rate => 75, gdec => .006, atk => .03, tau => .1 },
             { t => 'nz', dur => .4, type => 'bandpass', f0 => 600, f1 => 1900, q => .8, vol => .6, at => .08, atk => .2, tau => .08 },
             { t => 'nz', dur => .05, type => 'lowpass', f0 => 900, f1 => 200, vol => 1.4, at => .5, tau => .014 },
             { t => 'md', f => 150, f1 => 82, tau => .05, dur => .2, vol => .9, at => .5 }, { t => 'md', f => 270, tau => .025, vol => .35, at => .5 },
             { t => 'gr', dur => .3, type => 'bandpass', f0 => 3600, q => 1.2, vol => .35, at => .5, rate => 110, gdec => .004, tau => .09 } ],
  # leaves shaken: a dry papery flutter
  rustle => [ { t => 'gr', dur => .26, type => 'bandpass', f0 => 5200, f1 => 4000, q => 1, vol => 1, rate => 280, gdec => .004, atk => .04, tau => .09 },
              { t => 'gr', dur => .22, type => 'bandpass', f0 => 2400, q => 1.2, vol => .4, at => .03, rate => 120, gdec => .006, atk => .03, tau => .08 },
              { t => 'nz', dur => .24, type => 'highpass', f0 => 3500, vol => .15, atk => .05, tau => .08 } ],
  # watering can: a few drops landing, each a tiny rising plink, over a trickle
  drip => [ (map { { t => 'md', f => $_->[1], f1 => $_->[1] * 1.7, tau => .014, dur => .045, vol => $_->[2], at => $_->[0] } } [0, 880, 1], [.075, 1040, .8], [.135, 760, .9], [.2, 960, .6]),
            { t => 'nz', dur => .26, type => 'bandpass', f0 => 3200, q => 1, vol => .16, atk => .03, tau => .1 } ],
  # a root pulled out of the soil: earth dragging, the pop as it lets go, crumbs falling back
  pluck => [ { t => 'nz', dur => .12, type => 'lowpass', f0 => 950, f1 => 320, vol => .6, atk => .03, tau => .05 },
             { t => 'md', f => 150, f1 => 430, tau => .02, dur => .07, vol => 1, at => .1 },
             { t => 'nz', dur => .03, type => 'bandpass', f0 => 1100, q => 1, vol => .5, at => .1, tau => .008 },
             { t => 'gr', dur => .14, type => 'lowpass', f0 => 900, vol => .35, at => .14, rate => 70, gdec => .006 } ],
  # a stem snapped: a crisp break and the fibres tearing
  snap => [ knock(0, 1, 3000, [720, .014, .7], [1340, .01, .5], [2600, .006, .4]),
            { t => 'gr', dur => .07, type => 'bandpass', f0 => 2800, q => 1.5, vol => .7, at => .004, rate => 260, gdec => .003 } ],
  # a long knife cut: the blade drawn through, ending with its tip on the board
  slice => [ { t => 'nz', dur => .17, type => 'bandpass', f0 => 4800, f1 => 8200, q => 1.3, vol => 1, atk => .035, tau => .06 },
             { t => 'nz', dur => .15, type => 'bandpass', f0 => 1600, f1 => 2400, q => 2, vol => .25, atk => .03, tau => .06 },
             knock(.15, .3, 3000, [250, .022, .5], [470, .014, .3]) ],
  # a knife chopping on a board: a short dry thock
  cut => [ knock(0, .7, 3500, [255, .035, 1], [430, .024, .6], [910, .012, .35], [1650, .006, .2]),
           { t => 'md', f => 130, f1 => 90, tau => .03, dur => .1, vol => .5 },
           { t => 'nz', dur => .02, type => 'lowpass', f0 => 2200, vol => .5, tau => .005 } ],
  # food on a hot grate: fat spitting - a dense crackle with the odd louder pop
  sizzle => [ { t => 'gr', dur => .5, type => 'highpass', f0 => 4500, vol => 1, rate => 520, gdec => .003, atk => .02, tau => .22 },
              { t => 'nz', dur => .5, type => 'highpass', f0 => 6500, vol => .16, atk => .02, tau => .22 },
              { t => 'gr', dur => .45, type => 'bandpass', f0 => 1900, q => 1.2, vol => .5, rate => 28, gdec => .012, tau => .25 } ],
  # soup on the boil: a run of fat bubbles breaking over a low roll
  bubble => [ bubbles(8, 0, .36, 240, 620, 1),
              { t => 'nz', dur => .45, type => 'lowpass', f0 => 220, vol => .3, atk => .03, tau => .2 } ],
  # stir-fry: the pan spitting while the spatula scrapes the iron and taps the rim
  stirfry => [ { t => 'gr', dur => .38, type => 'highpass', f0 => 4200, vol => .8, rate => 450, gdec => .003, atk => .02, tau => .16 },
               { t => 'nz', dur => .13, type => 'bandpass', f0 => 3300, f1 => 2600, q => 6, vol => .5, at => .04, atk => .02, tau => .05, am => 45 },
               knock(.19, .3, 5000, [2450, .035, .45], [4100, .02, .25]) ],
  # a skewer pushed through a mushroom: a soft squeak of flesh, then the point coming through
  poke => [ { t => 'nz', dur => .08, type => 'lowpass', f0 => 1300, f1 => 500, vol => .8, atk => .012, tau => .03 },
            { t => 'md', f => 520, f1 => 300, tau => .014, dur => .05, vol => .7, at => .055 },
            knock(.06, .25, 4000, [1550, .01, .3]) ],
  # a heavy stone set down: weight into the ground, stone grinding on stone
  thud => [ { t => 'md', f => 92, f1 => 44, tau => .09, dur => .32, vol => 1 },
            { t => 'nz', dur => .14, type => 'lowpass', f0 => 300, vol => .9, tau => .035 },
            knock(0, .3, 2500, [520, .02, .3], [860, .012, .2]),
            { t => 'gr', dur => .14, type => 'bandpass', f0 => 950, q => 1.2, vol => .35, at => .01, rate => 90, gdec => .006 } ],
  # steam let out from under a lid: a hiss that opens and dies, the lid ticking
  steam => [ { t => 'nz', dur => .52, type => 'highpass', f0 => 7200, f1 => 4200, q => .7, vol => 1, atk => .1, tau => .15 },
             { t => 'nz', dur => .5, type => 'bandpass', f0 => 2800, q => .6, vol => .25, atk => .12, tau => .15 },
             knock(.1, .1, 5000, [1850, .02, .18]), knock(.21, .1, 5000, [1700, .02, .14]) ],
  # a marshmallow flipped: soft air, a softer landing
  puff => [ { t => 'nz', dur => .2, type => 'bandpass', f0 => 650, f1 => 1900, q => .8, vol => .9, atk => .06, tau => .06 },
            { t => 'md', f => 210, f1 => 140, tau => .02, dur => .06, vol => .5, at => .17 },
            { t => 'nz', dur => .04, type => 'lowpass', f0 => 700, vol => .3, at => .17, tau => .012 } ],
  # something thrown: air rushing past, rising then falling away
  whoosh => [ { t => 'nz', dur => .32, type => 'bandpass', f0 => 450, f1 => 3000, q => 1.6, vol => 1, atk => .13, tau => .07 },
              { t => 'nz', dur => .3, type => 'highpass', f0 => 5000, vol => .15, atk => .14, tau => .06 } ],
  # a hand fan waved at the embers: a short soft gust of wind, no tone in it
  fan => [ { t => 'nz', dur => .3, type => 'bandpass', f0 => 380, f1 => 900, q => .7, vol => 1, atk => .1, tau => .08 },
           { t => 'nz', dur => .3, type => 'lowpass', f0 => 260, f1 => 420, vol => .45, atk => .11, tau => .09 },
           { t => 'nz', dur => .26, type => 'highpass', f0 => 4200, vol => .06, atk => .1, tau => .06 } ],
  # a clam dropped in rinsing water: the plop going under, one bubble back up, a little splash
  plop => [ { t => 'md', f => 520, f1 => 170, tau => .018, dur => .055, vol => 1 },
            { t => 'md', f => 240, f1 => 720, tau => .025, dur => .09, vol => .8, at => .055 },
            { t => 'nz', dur => .18, type => 'bandpass', f0 => 2600, q => .8, vol => .35, at => .03, atk => .01, tau => .05 },
            bubbles(2, .12, .2, 500, 900, .3) ],
  # sauce brushed on over the fire: wet bristles dragging, the sauce hissing where it lands
  brush => [ { t => 'nz', dur => .24, type => 'bandpass', f0 => 2300, f1 => 2900, q => 1, vol => .9, atk => .05, tau => .08, am => 28 },
             { t => 'gr', dur => .2, type => 'lowpass', f0 => 1600, vol => .3, rate => 70, gdec => .006, atk => .03, tau => .08 },
             { t => 'gr', dur => .24, type => 'highpass', f0 => 5000, vol => .45, at => .1, rate => 260, gdec => .003, tau => .08 } ],
  # an iron pot lid: struck metal that keeps ringing
  clink => [ knock(0, .6, 5000, [1250, .26, 1], [2020, .2, .7], [3370, .14, .5], [4890, .08, .3], [6400, .04, .2]) ],
);

sub ramp { my ($a, $b, $u) = @_; return ($b && $b != $a) ? $a * (($b / $a) ** $u) : $a }   # exponential glide

# Biquad coefficients as Web Audio defines them: Q is in dB for lowpass / highpass and plain for bandpass.
sub biquad {
  my ($type, $f, $q) = @_;
  $f = $SR * .45 if $f > $SR * .45;
  my $w = 2 * $PI * $f / $SR; my ($cs, $sn) = (cos($w), sin($w)); my ($b0, $b1, $b2, $a0, $a1, $a2);
  if ($type eq 'bandpass') {
    my $al = $sn / (2 * $q);
    ($b0, $b1, $b2, $a0, $a1, $a2) = ($al, 0, -$al, 1 + $al, -2 * $cs, 1 - $al);
  } else {
    my $al = $sn / (2 * (10 ** ($q / 20)));
    if ($type eq 'lowpass') { ($b0, $b1, $b2) = ((1 - $cs) / 2, 1 - $cs, (1 - $cs) / 2) }
    else                    { ($b0, $b1, $b2) = ((1 + $cs) / 2, -(1 + $cs), (1 + $cs) / 2) }
    ($a0, $a1, $a2) = (1 + $al, -2 * $cs, 1 - $al);
  }
  return ($b0 / $a0, $b1 / $a0, $b2 / $a0, $a1 / $a0, $a2 / $a0);
}
sub ldur { my ($l) = @_; return $l->{dur} // ($l->{tau} * 4.6) }

sub render {
  my ($layers) = @_;
  my $len = 0;
  for my $l (@$layers) { my $e = ($l->{at} || 0) + ldur($l); $len = $e if $e > $len }
  my $n = int(($len + .01) * $SR); my @buf = (0) x $n;
  for my $l (@$layers) {
    my $dur = ldur($l); my $m = int($dur * $SR); my $s0 = int(($l->{at} || 0) * $SR); my $vol = $l->{vol};
    if ($l->{t} eq 'md') {
      my $ph = 0; my $tau = $l->{tau};
      for my $i (0 .. $m - 1) {
        my $t = $i / $SR; $ph += ramp($l->{f}, $l->{f1}, $i / $m) / $SR; $ph -= int($ph);
        $buf[$s0 + $i] += sin(2 * $PI * $ph) * $vol * exp(-$t / $tau);
      }
      next;
    }
    my $atk = $l->{atk} || .001; my $tau = $l->{tau} || $dur / 4.6; my $q = $l->{q} || 1;
    my $grain = $l->{t} eq 'gr'; my $lev = 0; my $gk = $grain ? exp(-1 / ($l->{gdec} * $SR)) : 0; my $gp = $grain ? $l->{rate} / $SR : 0;
    my ($x1, $x2, $y1, $y2) = (0, 0, 0, 0);
    for my $i (0 .. $m - 1) {
      my $t = $i / $SR; my $x = rand(2) - 1;
      if ($grain) { $lev *= $gk; $lev += rr(.3, 1) if rand() < $gp; $x *= ($lev > 1.5 ? 1.5 : $lev) }
      my ($b0, $b1, $b2, $a1, $a2) = biquad($l->{type}, ramp($l->{f0}, $l->{f1}, $i / $m), $q);
      my $y = $b0 * $x + $b1 * $x1 + $b2 * $x2 - $a1 * $y1 - $a2 * $y2;
      ($x2, $x1, $y2, $y1) = ($x1, $x, $y1, $y);
      my $env = ($t < $atk ? $t / $atk : 1) * exp(-($t > $atk ? $t - $atk : 0) / $tau);
      if ($l->{am}) { my $p = $l->{am} * $t; $p -= int($p); $env *= .25 + .75 * (1 - $p) }   # each tooth bites, then lets go
      $buf[$s0 + $i] += $y * $vol * $env;
    }
  }
  # a very short fade in (the attack is the character of a knock or a crack) and a longer one out, so nothing clicks
  my ($in, $outN) = (int(.0005 * $SR), int(.006 * $SR));
  for my $i (0 .. $n - 1) {
    my $f = 1; $f = $i / $in if $i < $in; $f = ($n - 1 - $i) / $outN if $n - 1 - $i < $outN;
    $buf[$i] *= $f;
  }
  my $peak = 0; for (@buf) { my $a = abs($_); $peak = $a if $a > $peak }
  my $g = $peak > 0 ? .85 / $peak : 1;
  $_ *= $g for @buf;
  return \@buf;
}

mkdir $out unless -d $out;
my %only = map { $_ => 1 } @ARGV;
for my $name (sort keys %SFX) {
  next if %only && !$only{$name};
  my $b = render($SFX{$name}); my $n = scalar @$b;
  my $sum = 0; $sum += $_ * $_ for @$b;
  my $data = pack('s<*', map { my $v = int($_ * 32767); $v > 32767 ? 32767 : $v < -32768 ? -32768 : $v } @$b);
  open my $fh, '>:raw', "$out/$name.wav" or die "cannot write $out/$name.wav: $!";
  print $fh 'RIFF', pack('V', 36 + length $data), 'WAVE', 'fmt ', pack('VvvVVvv', 16, 1, 1, $SR, $SR * 2, 2, 16), 'data', pack('V', length $data), $data;
  close $fh;
  printf "%-8s %.3f s  rms %.3f  %d bytes\n", $name, $n / $SR, sqrt($sum / $n), 44 + length $data;
}
