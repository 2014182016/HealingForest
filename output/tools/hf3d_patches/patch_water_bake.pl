# 2026-11-23: adds the moving-water sheets to output/tools/models/bake_scene.ps1 and thins the far forest to a belt.
# Usage: perl patch_water_bake.pl bake_scene.ps1   (edits in place; run once)
use strict; undef $/;
my $path = $ARGV[0]; open my $f, '<:raw', $path or die; my $t = <$f>; close $f;
my $nl = $t =~ /\r\n/ ? "\r\n" : "\n";
die "already patched" if $t =~ /public static string Water\(/;

my $cs = <<'CS';
  // ---- moving water (2026-11-23): a sheet over the sea whose picture of ripple lines repeats, so the game can slide it
  // (Material mainTextureOffset), and a 1 x 1 upright sheet of falling streaks for the waterfall (the game sizes it) ----
  public static string Water(string dir) { Directory.CreateDirectory(dir); int S = 256; var im = Img.New(S, S); var rng = new Rng(5);
    int[][] k = new int[7][]; double[] ph = new double[7];
    for (int i = 0; i < 7; i++) { k[i] = new[] { (int)(rng.Next() * 7) - 3, (int)(rng.Next() * 7) - 3 }; if (k[i][0] == 0 && k[i][1] == 0) k[i][0] = 1; ph[i] = rng.Next() * 6.28; }
    for (int y = 0; y < S; y++) for (int x = 0; x < S; x++) { double u = x / (double)S, v = y / (double)S, fv = 0;
      for (int i = 0; i < 7; i++) fv += Math.Sin(6.2832 * (k[i][0] * u + k[i][1] * v) + ph[i]) / (1 + .25 * i);
      double a = M.Ss(.13, 0, Math.Abs(fv)) * .5; im.Set(x, y, 217 * a, 250 * a, 255 * a, 255 * a); }
    im.Save(Path.Combine(dir, "HF3D_sea.png"), false);
    var sb = new StringBuilder("mtllib HF3D_sea.mtl\no HF3D_sea\nusemtl HF3D_sea\n"); int n = 0; double T = 7;
    for (double z = COVEZ0; z <= COVEZ1 + .01; z += 2) { foreach (double x in new[] { SandX(z) + 1.1, COVEX1 + .6 }) sb.Append("v " + M.N(-x) + " 0 " + M.N(-z) + "\nvt " + M.N(x / T) + " " + M.N(z / T) + "\n"); n++; }
    sb.Append("vn 0 1 0\n");
    for (int i = 0; i < n - 1; i++) { int a = i * 2 + 1; sb.Append("f " + a + "/" + a + "/1 " + (a + 1) + "/" + (a + 1) + "/1 " + (a + 3) + "/" + (a + 3) + "/1\nf " + a + "/" + a + "/1 " + (a + 3) + "/" + (a + 3) + "/1 " + (a + 2) + "/" + (a + 2) + "/1\n"); }
    File.WriteAllText(Path.Combine(dir, "HF3D_sea.obj"), sb.ToString(), new UTF8Encoding(false));
    File.WriteAllText(Path.Combine(dir, "HF3D_sea.mtl"), "newmtl HF3D_sea\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd HF3D_sea.png\n", new UTF8Encoding(false));
    // the waterfall's streaks (the prototype's canvas: a pale blue band, soft at its sides, with white streaks)
    int W = 64, H = 128; var st = Img.New(W, H); var rs = new Rng(9); var white = new double[W * H];
    for (int i = 0; i < 40; i++) { int x0 = 6 + (int)(rs.Next() * 50), y0 = (int)(rs.Next() * H), w = 1 + (int)(rs.Next() * 3), h = 10 + (int)(rs.Next() * 40); double a = .25 + rs.Next() * .5;
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { int X = x0 + x, Y = (y0 + y) % H; if (X < W) white[Y * W + X] = Math.Max(white[Y * W + X], a); } }
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { double u = x / (W - 1.0), a = .85 * M.Ss(0, .2, u) * M.Ss(1, .8, u), wv = white[y * W + x] * M.Ss(0, .12, u) * M.Ss(1, .88, u);
      double r = 120 + (255 - 120) * wv, g = 215 + (255 - 215) * wv, b = 235 + (255 - 235) * wv, al = a + (1 - a) * wv * .6; st.Set(x, y, r * al, g * al, b * al, 255 * al); }
    st.Save(Path.Combine(dir, "HF3D_fall.png"), false);
    File.WriteAllText(Path.Combine(dir, "HF3D_fall.obj"), "mtllib HF3D_fall.mtl\no HF3D_fall\nusemtl HF3D_fall\nv -0.5 0 0\nv 0.5 0 0\nv 0.5 1 0\nv -0.5 1 0\nvt 0 0\nvt 1 0\nvt 1 1\nvt 0 1\nvn 0 0 1\nf 1/1/1 2/2/1 3/3/1\nf 1/1/1 3/3/1 4/4/1\n", new UTF8Encoding(false));
    File.WriteAllText(Path.Combine(dir, "HF3D_fall.mtl"), "newmtl HF3D_fall\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd HF3D_fall.png\n", new UTF8Encoding(false));
    return "sea sheet rows " + n; }

CS
$cs =~ s/\r?\n/$nl/g;
my $mark = '  // ---- flat helpers: a 1 x 1 square lying on the ground';
my $at = index($t, $mark); die "no flat helpers mark" if $at < 0;
substr($t, $at, 0) = $cs;

# the far forest: only a belt round the land (what the camera can see), not out to 90 units
my $old = 'if (InLand(px, pz, 4.6) || Math.Sqrt((px - WX(0)) * (px - WX(0)) + (pz - WZ(.9)) * (pz - WZ(.9))) >= 90) continue;';
my $i = index($t, $old); die "no far forest test" if $i < 0;
substr($t, $i, length($old)) = 'if (InLand(px, pz, 4.6) || !InLand(px, pz, 32)) continue; /* a belt 32 units deep: further out the camera never looks (tilt 44 degrees or more) */';

my $ps = <<'PS';
if (Want 'water') {
    [Bake]::Water((Join-Path $root 'water'))
    # 'wave': a see-through picture that repeats (the game slides it)
    Asset 'water' 'HF3D_sea' '.png' 'wave' @{ queue = 2460 }; Asset 'water' 'HF3D_fall' '.png' 'wave' @{ queue = 3005 }
}
PS
$ps =~ s/\r?\n/$nl/g;
my $m2 = "if (Want 'flat') {"; my $j = index($t, $m2); die "no flat step" if $j < 0;
substr($t, $j, 0) = $ps;
# the 'wave' kind: as 'alpha' but the picture repeats
my $a1 = q~    if ($kind -eq 'alpha') {~ . $nl . q~        $m = $m -replace '(?m)^    - _Surface: .*$'~;
my $p = index($t, $a1); die "no alpha material block" if $p < 0;
substr($t, $p, length(q~    if ($kind -eq 'alpha') {~)) = q~    if ($kind -eq 'alpha' -or $kind -eq 'wave') {~;
$t =~ s/-Only ground,far,flowers,wires,lite,forest,flat,ruin\]/-Only ground,far,flowers,wires,lite,forest,water,flat,ruin]/;
open my $o, '>:raw', $path or die; print $o $t; close $o; print "patched\n";
