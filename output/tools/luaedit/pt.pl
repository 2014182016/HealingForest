# pt.pl <patch file>: blocks  @@ file / <<<< old ==== new >>>>  each old text must occur exactly once (<<<<* = every one)
use strict; my (%t, $f); my $p = shift; open my $h, '<:raw', $p or die; local $/; my $s = <$h>; $s =~ s/\r\n/\n/g; my $n = 0; my @bad;
while ($s =~ /\G(?:@@ (\S+)\n|<<<<(\*?)\n(.*?)\n====\n(.*?)\n?>>>>\n|([^\n]*)\n)/gcs) {
  if (defined $1) { $f = $1; if (!exists $t{$f}) { open my $r, '<:raw', $f or die "no $f"; $t{$f} = <$r> } }
  elsif (defined $3) { my ($all, $o, $w) = ($2, $3, $4); my $c = 0; my $q = 0; while (($q = index($t{$f}, $o, $q)) >= 0) { $c++; $q += length $o }
    if ($all ? $c < 1 : $c != 1) { push @bad, "$c matches in $f: ".substr($o, 0, 110); next }
    if ($all) { $t{$f} =~ s/\Q$o\E/$w/g } else { my $i = index($t{$f}, $o); substr($t{$f}, $i, length $o) = $w } $n++ } }
if (@bad) { print "NOT WRITTEN\n", join("\n", @bad), "\n"; exit 1 }
for (keys %t) { open my $w, '>:raw', $_ or die; print $w $t{$_} } print "patched $n\n";
