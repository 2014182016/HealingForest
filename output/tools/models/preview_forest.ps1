# Draws how the forest of the wide camp would look from the game's camera with each of the suggestions of 2026-11-29
# (user: "각 레퍼런스로 현재 우리 게임의 뷰로 만들었을 때 어떻게 보일지 미리 그려줘"). A stand-alone picture, not a game screenshot:
# the game's camera (FMView3D: 50 degrees down, fov 35, distance 9 / tan(17.5) / zoom) over the land as land.txt lists it,
# the forest's own tree models (proto/tree_round.txt, tree_pine.txt), a plain sun with cast shadows, flat-shaded faces.
# The ground is a plain stand-in for the painted camp (grass, the camp's lighter grass, the road, sand and sea).
# Output: output/art/forest_preview/<n>_<name>.png (1280 x 720) and sheet.png (all of them, small).
param([double]$Fx = -.3, [double]$Fy = .8, [double]$Zoom = .6, [switch]$Game, [switch]$Themes)   # -Themes: eight theme forests (output/art/forest_themes)   # -Game: only the land as the game has it now (8_game.png)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
$out = Join-Path $repo 'output\art\forest_preview'
[void](New-Item -ItemType Directory -Force $out)
Add-Type -AssemblyName System.Drawing
$src = @'
using System; using System.Collections.Generic; using System.Globalization; using System.IO;
using System.Drawing; using System.Drawing.Imaging; using System.Drawing.Drawing2D; using System.Drawing.Text;

public class Mesh {
  // a triangle: 9 coordinates, r g b (0-255), leaf (1 when green: recoloured by tints)
  public List<double[]> T = new List<double[]>();
  public static Mesh Load(string path) { var inv = CultureInfo.InvariantCulture; var V = new List<double[]>(); var m = new Mesh();
    foreach (var line in File.ReadLines(path)) { if (line.Length < 3) continue; var p = line.Split(' ');
      if (p[0] == "V") V.Add(new double[] { double.Parse(p[1], inv), double.Parse(p[2], inv), double.Parse(p[3], inv), double.Parse(p[7], inv), double.Parse(p[8], inv), double.Parse(p[9], inv) });
      else if (p[0] == "F") { var a = V[int.Parse(p[1])]; var b = V[int.Parse(p[2])]; var c = V[int.Parse(p[3])];
        double r = (a[3] + b[3] + c[3]) / 3, g = (a[4] + b[4] + c[4]) / 3, bl = (a[5] + b[5] + c[5]) / 3;
        m.T.Add(new double[] { a[0], a[1], a[2], b[0], b[1], b[2], c[0], c[1], c[2], r, g, bl, g > r * 1.08 ? 1 : 0 }); } }
    return m; }
  public void Tri(double[] a, double[] b, double[] c, double[] col) { T.Add(new double[] { a[0], a[1], a[2], b[0], b[1], b[2], c[0], c[1], c[2], col[0], col[1], col[2], col[1] > col[0] * 1.08 ? 1 : 0 }); }
}

public static class Geo {
  public static double Hash(double a, double b, double c) { double s = Math.Sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453; return s - Math.Floor(s); }
  public static double[] Rgb(int h) { return new double[] { h >> 16 & 255, h >> 8 & 255, h & 255 }; }
  public static double[] Mix(double[] a, double[] b, double t) { t = Math.Max(0, Math.Min(1, t)); return new double[] { a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t }; }
  static List<double[]> P; static List<int[]> F;
  static void Ico(int sub) { double t = (1 + Math.Sqrt(5)) / 2; P = new List<double[]>();
    foreach (var q in new double[][] { new double[] { -1, t, 0 }, new double[] { 1, t, 0 }, new double[] { -1, -t, 0 }, new double[] { 1, -t, 0 }, new double[] { 0, -1, t }, new double[] { 0, 1, t }, new double[] { 0, -1, -t }, new double[] { 0, 1, -t }, new double[] { t, 0, -1 }, new double[] { t, 0, 1 }, new double[] { -t, 0, -1 }, new double[] { -t, 0, 1 } }) { double l = Math.Sqrt(q[0] * q[0] + q[1] * q[1] + q[2] * q[2]); P.Add(new double[] { q[0] / l, q[1] / l, q[2] / l }); }
    F = new List<int[]> { new[] { 0, 11, 5 }, new[] { 0, 5, 1 }, new[] { 0, 1, 7 }, new[] { 0, 7, 10 }, new[] { 0, 10, 11 }, new[] { 1, 5, 9 }, new[] { 5, 11, 4 }, new[] { 11, 10, 2 }, new[] { 10, 7, 6 }, new[] { 7, 1, 8 },
      new[] { 3, 9, 4 }, new[] { 3, 4, 2 }, new[] { 3, 2, 6 }, new[] { 3, 6, 8 }, new[] { 3, 8, 9 }, new[] { 4, 9, 5 }, new[] { 2, 4, 11 }, new[] { 6, 2, 10 }, new[] { 8, 6, 7 }, new[] { 9, 8, 1 } };
    for (int s = 0; s < sub; s++) { var mid = new Dictionary<long, int>(); var nf = new List<int[]>();
      foreach (var q in F) { int a = Mid(mid, q[0], q[1]), b = Mid(mid, q[1], q[2]), c = Mid(mid, q[2], q[0]); nf.Add(new[] { q[0], a, c }); nf.Add(new[] { q[1], b, a }); nf.Add(new[] { q[2], c, b }); nf.Add(new[] { a, b, c }); } F = nf; } }
  static int Mid(Dictionary<long, int> mid, int a, int b) { long k = a < b ? (long)a * 100000 + b : (long)b * 100000 + a; int i; if (mid.TryGetValue(k, out i)) return i;
    double x = P[a][0] + P[b][0], y = P[a][1] + P[b][1], z = P[a][2] + P[b][2], l = Math.Sqrt(x * x + y * y + z * z); P.Add(new double[] { x / l, y / l, z / l }); mid[k] = P.Count - 1; return P.Count - 1; }
  // a lumpy ball, coloured from lo (under) to hi (top)
  public static void Ball(Mesh m, double cx, double cy, double cz, double rx, double ry, double rz, int sub, double bump, int lo, int hi, double seed) {
    Ico(sub); double[] L = Rgb(lo), H = Rgb(hi); var w = new List<double[]>();
    foreach (var q in P) { double k = 1 + (Hash(q[0] * 3 + seed, q[1] * 3, q[2] * 3) - .5) * 2 * bump; w.Add(new double[] { cx + q[0] * rx * k, cy + q[1] * ry * k, cz + q[2] * rz * k, q[1] }); }
    foreach (var f in F) { var a = w[f[0]]; var b = w[f[1]]; var c = w[f[2]]; double t = ((a[3] + b[3] + c[3]) / 3 + 1) / 2 + (Hash(f[0], f[1] + seed, f[2]) - .5) * .25; m.Tri(a, b, c, Mix(L, H, t)); } }
  // a post round the y axis from (y0, r0) to (y1, r1), closed at the top
  public static void Post(Mesh m, double x, double z, double y0, double r0, double y1, double r1, int n, int lo, int hi, int top) {
    double[] L = Rgb(lo), H = Rgb(hi), T = Rgb(top);
    for (int i = 0; i < n; i++) { double a0 = i * 2 * Math.PI / n, a1 = (i + 1) * 2 * Math.PI / n;
      double[] p0 = { x + Math.Cos(a0) * r0, y0, z + Math.Sin(a0) * r0 }, p1 = { x + Math.Cos(a1) * r0, y0, z + Math.Sin(a1) * r0 }, q0 = { x + Math.Cos(a0) * r1, y1, z + Math.Sin(a0) * r1 }, q1 = { x + Math.Cos(a1) * r1, y1, z + Math.Sin(a1) * r1 };
      var c = Mix(L, H, .5 + (Hash(i, y0, 3) - .5) * .4); m.Tri(p0, q0, q1, c); m.Tri(p0, q1, p1, c); m.Tri(new double[] { x, y1, z }, q1, q0, T); } }
  public static void Box(Mesh m, double cx, double cy, double cz, double sx, double sy, double sz, int col) { double[] c = Rgb(col);
    double x0 = cx - sx / 2, x1 = cx + sx / 2, y0 = cy, y1 = cy + sy, z0 = cz - sz / 2, z1 = cz + sz / 2;
    double[][] v = { new double[] { x0, y0, z0 }, new double[] { x1, y0, z0 }, new double[] { x1, y1, z0 }, new double[] { x0, y1, z0 }, new double[] { x0, y0, z1 }, new double[] { x1, y0, z1 }, new double[] { x1, y1, z1 }, new double[] { x0, y1, z1 } };
    int[][] q = { new[] { 0, 1, 2, 3 }, new[] { 5, 4, 7, 6 }, new[] { 4, 0, 3, 7 }, new[] { 1, 5, 6, 2 }, new[] { 3, 2, 6, 7 } };
    foreach (var f in q) { m.Tri(v[f[0]], v[f[1]], v[f[2]], c); m.Tri(v[f[0]], v[f[2]], v[f[3]], c); } }
  // a thin leaf from the middle out: a diamond tilted up
  public static void Leaf(Mesh m, double ang, double len, double wid, double tilt, int col) { double ca = Math.Cos(ang), sa = Math.Sin(ang), ct = Math.Cos(tilt), st = Math.Sin(tilt);
    double[] b = { 0, .02, 0 }, tip = { ca * len * ct, .02 + len * st, sa * len * ct }, mid = { ca * len * .45 * ct, .02 + len * .45 * st + .04, sa * len * .45 * ct };
    double[] l = { mid[0] - sa * wid, mid[1], mid[2] + ca * wid }, r = { mid[0] + sa * wid, mid[1], mid[2] - ca * wid }; var c = Rgb(col);
    m.Tri(b, l, tip, c); m.Tri(b, tip, r, c); }

  // one tier of a conifer: a wavy rim up to a tip, its underside closed and darker
  public static void Cone(Mesh m, double y0, double r, double y1, int n, int rim, int tip, double seed) { double[] R = Rgb(rim), T = Rgb(tip);
    for (int i = 0; i < n; i++) { double a0 = i * 2 * Math.PI / n, a1 = (i + 1) * 2 * Math.PI / n, k0 = 1 + (Hash(i, seed, 2) - .5) * .18, k1 = 1 + (Hash((i + 1) % n, seed, 2) - .5) * .18;
      double[] p0 = { Math.Cos(a0) * r * k0, y0, Math.Sin(a0) * r * k0 }, p1 = { Math.Cos(a1) * r * k1, y0, Math.Sin(a1) * r * k1 }, t = { 0, y1, 0 }, u = { 0, y0 + .03, 0 };
      m.Tri(p0, t, p1, Mix(R, T, .35 + .3 * Hash(i, seed, 5))); m.Tri(p0, p1, u, Mix(R, new double[] { 0, 0, 0 }, .3)); } }
  static readonly double[] SY = { .12, .3, .47, .62, .76 }, SR = { .3, .26, .21, .16, .11 };
  // ---- more kinds of tree for the theme previews (2026-11-29 user: "더 다양한 숲 모형을 그려줘") ----
  public static Mesh Spruce(int lo, int hi) { var m = new Mesh(); Post(m, 0, 0, 0, .05, .2, .035, 6, 0x4f3620, 0x6b4a2b, 0x6b4a2b); for (int i = 0; i < 5; i++) Cone(m, SY[i], SR[i], SY[i] + .3, 9, lo, hi, i); return m; }
  public static Mesh SnowPine() { var m = Spruce(0x2a5838, 0x3f7a4a); for (int i = 0; i < 5; i++) { double y1 = SY[i] + .3; Cone(m, y1 - .14, SR[i] * .47, y1 + .012, 9, 0xe6edf2, 0xffffff, 10 + i); } return m; }
  public static Mesh Oak() { var m = new Mesh(); Post(m, 0, 0, 0, .09, .32, .06, 8, 0x4a321d, 0x5e4127, 0x5e4127);
    Ball(m, 0, .52, 0, .44, .22, .44, 2, .08, 0x2c5f26, 0x5c9b3e, 21); Ball(m, .2, .64, .1, .27, .16, .27, 1, .1, 0x336b2c, 0x68a846, 22);
    Ball(m, -.19, .62, -.12, .25, .15, .25, 1, .1, 0x2f6629, 0x62a242, 23); Ball(m, 0, .75, 0, .21, .13, .21, 1, .1, 0x3a7531, 0x72b24e, 24); return m; }
  public static Mesh Cherry() { var m = new Mesh(); Post(m, 0, 0, 0, .06, .42, .04, 7, 0x4a2f22, 0x5f3d2c, 0x5f3d2c);
    Ball(m, 0, .6, 0, .3, .24, .3, 2, .07, 0xe68aad, 0xffd3e4, 31); Ball(m, .17, .72, .08, .2, .16, .2, 1, .08, 0xec97b8, 0xffe0ec, 32);
    Ball(m, -.16, .7, -.1, .19, .15, .19, 1, .08, 0xe58fb2, 0xffd9e8, 33); Ball(m, 0, .86, 0, .15, .12, .15, 1, .08, 0xf2a6c4, 0xffe8f1, 34); return m; }
  public static Mesh Lolli(int lo, int hi) { var m = new Mesh(); Post(m, 0, 0, 0, .04, .52, .03, 6, 0x8a5a3a, 0xa06c48, 0xa06c48); Ball(m, 0, .74, 0, .26, .26, .26, 2, .02, lo, hi, lo % 97); return m; }
  public static Mesh GiantMush() { var m = new Mesh(); Post(m, 0, 0, 0, .09, .48, .07, 9, 0xe8dcc0, 0xf6efe0, 0xf6efe0); Ball(m, 0, .54, 0, .36, .18, .36, 2, .03, 0xb02c1c, 0xe4553a, 41);
    for (int i = 0; i < 7; i++) { double a = i * 2.4, r = .1 + .12 * (i % 3); Ball(m, Math.Cos(a) * r, .6 + .1 * (1 - r / .34) * 0 + .05 * (i % 2 == 0 ? 1 : .6), Math.Sin(a) * r, .045, .025, .045, 0, 0, 0xfff8ee, 0xffffff, 50 + i); } return m; }
  public static Mesh Sapling() { var m = new Mesh(); Post(m, 0, 0, 0, .025, .22, .018, 5, 0x5f4126, 0x74512f, 0x74512f); Ball(m, 0, .3, 0, .13, .13, .13, 1, .1, 0x4c9d44, 0x98d86a, 61); return m; }
  public static Mesh SnowBush() { var m = new Mesh(); Ball(m, 0, .3, 0, .48, .34, .48, 1, .14, 0x2f5e30, 0xf2f6f8, 71); return m; }
  public static Mesh SnowRock() { var m = new Mesh(); Ball(m, 0, .18, 0, .5, .32, .42, 1, .22, 0x8a8f96, 0xf4f7fa, 72); return m; }
  public static Mesh Birch() { var m = new Mesh();
    // a white trunk with dark bands, a slim crown of light yellow-green balls
    for (int i = 0; i < 7; i++) { double y0 = i * .08, y1 = y0 + .08; Post(m, 0, 0, y0, .045 - i * .002, y1, .043 - i * .002, 7, i % 3 == 1 ? 0x35302a : 0xe4ded0, i % 3 == 1 ? 0x47403a : 0xf2eee4, 0xf2eee4); }
    Ball(m, 0, .62, 0, .2, .2, .2, 1, .1, 0x6fa63a, 0xb9de6a, 1); Ball(m, .06, .8, -.03, .16, .15, .16, 1, .1, 0x7db342, 0xc8e77a, 2);
    Ball(m, -.08, .74, .06, .13, .12, .13, 1, .1, 0x76ac3e, 0xc0e272, 3); Ball(m, 0, .93, 0, .09, .08, .09, 1, .1, 0x86bb48, 0xd2ec84, 4); return m; }
  public static Mesh Bush() { var m = new Mesh(); Ball(m, 0, .32, 0, .5, .36, .5, 1, .14, 0x2f6e2c, 0x6fae48, 5); Ball(m, .22, .3, .12, .3, .24, .3, 1, .14, 0x34772f, 0x78b84e, 6); return m; }
  public static Mesh Fern() { var m = new Mesh(); for (int i = 0; i < 8; i++) Leaf(m, i * 2 * Math.PI / 8 + .2, .55 + .1 * (i % 2), .09, .55 + .15 * (i % 3), i % 2 == 0 ? 0x4c9a38 : 0x67b549); return m; }
  public static Mesh Rock() { var m = new Mesh(); Ball(m, 0, .18, 0, .5, .32, .42, 1, .22, 0x77746c, 0xb4afa2, 7); return m; }
  public static Mesh Mushroom() { var m = new Mesh(); Post(m, 0, 0, 0, .055, .2, .045, 7, 0xe8dcc0, 0xf4ecd8, 0xf4ecd8); Ball(m, 0, .22, 0, .15, .09, .15, 1, .05, 0xa8341f, 0xe0563c, 8);
    Post(m, .2, .1, 0, .035, .13, .03, 6, 0xe8dcc0, 0xf4ecd8, 0xf4ecd8); Ball(m, .2, .145, .1, .1, .06, .1, 1, .05, 0xa8341f, 0xe0563c, 9); return m; }
  public static Mesh Flowers() { var m = new Mesh(); int[] cols = { 0xf2a6c4, 0xfff1a6, 0xffffff, 0xc7a6f2, 0xff9a7a };
    for (int i = 0; i < 6; i++) { double a = i * 1.7, r = .12 + .08 * (i % 3), x = Math.Cos(a) * r, z = Math.Sin(a) * r, h = .22 + .06 * (i % 2);
      Post(m, x, z, 0, .012, h, .01, 4, 0x3e8a32, 0x4f9e3c, 0x4f9e3c); Ball(m, x, h + .03, z, .05, .035, .05, 0, 0, cols[i % 5], cols[i % 5], 10 + i); Leaf(m, a + 1, .12, .03, .4, 0x4f9e3c); } return m; }
  public static Mesh Stump() { var m = new Mesh(); Post(m, 0, 0, 0, .3, .26, .26, 9, 0x5a3d22, 0x6e4c2c, 0xcfa46e);
    Leaf(m, .6, .28, .05, -.05, 0x5a3d22); Leaf(m, 2.9, .24, .05, -.05, 0x5a3d22); Leaf(m, 4.6, .26, .05, -.05, 0x5a3d22); return m; }
  public static Mesh Far() { var m = new Mesh(); Post(m, 0, 0, 0, .09, .36, .06, 6, 0x4a321d, 0x5a3e24, 0x5a3e24); Ball(m, 0, .52, 0, .32, .29, .32, 1, .05, 0x1c4419, 0x3f7a31, 11); Ball(m, .055, .8, -.03, .21, .2, .21, 1, .05, 0x224d1f, 0x4a8a3a, 12); return m; }
  public static Mesh Workshop() { var m = new Mesh(); Box(m, 0, 0, 0, 5.4, 2.6, 4.6, 0xc99d68);
    double[] a = { -3, 2.6, -2.6 }, b = { 3, 2.6, -2.6 }, c = { 3, 4.4, 0 }, d = { -3, 4.4, 0 }, e = { -3, 2.6, 2.6 }, f = { 3, 2.6, 2.6 }; var r = Rgb(0xa8553a);
    m.Tri(a, b, c, r); m.Tri(a, c, d, r); m.Tri(e, d, c, r); m.Tri(e, c, f, r); return m; }
}

public class Inst { public Mesh M; public double X, Z, S, Yaw; public double[] Tint = { 1, 1, 1 }; public int Autumn; }

public class Scene {
  public const double MAPD = 23.5, X0 = -16, Z0 = -11.75;
  public static double WX(double x) { return X0 + 32 * x; } public static double WZ(double y) { return Z0 + MAPD * y; }
  public static double SandX(double z) { return 11.45 + .14 * Math.Min(z, MAPD / 2); }
  public static double Noise(double x, double z, double cell, double seed) { double gx = x / cell, gz = z / cell; int ix = (int)Math.Floor(gx), iz = (int)Math.Floor(gz); double fx = gx - ix, fz = gz - iz;
    fx = fx * fx * (3 - 2 * fx); fz = fz * fz * (3 - 2 * fz);
    double a = Geo.Hash(ix, iz, seed), b = Geo.Hash(ix + 1, iz, seed), c = Geo.Hash(ix, iz + 1, seed), d = Geo.Hash(ix + 1, iz + 1, seed);
    return a + (b - a) * fx + (c - a) * fz + (a - b - c + d) * fx * fz; }
  // how far a place is from the open camp, 0 (at its edge) to 1 (13 units or more out)
  public static double Far(double X, double Z) { double dx = Math.Max(Math.Max(WX(-.04) - X, X - WX(1)), 0), dz = Math.Max(Math.Max(WZ(0) - Z, Z - WZ(1.04)), 0); return Math.Min(1, Math.Sqrt(dx * dx + dz * dz) / 13); }
  public static bool Camp(double x, double y) { return x > -.04 && y < 1.04 && y > -.02; }
  public static bool OnGrass(double X, double Z) { return X >= WX(-1) - 3 && Z >= Z0 - 3 && Z <= WZ(1.75) + 3 && X < SandX(Z) - .5; }
  public static bool Forest(double X, double Z) { double x = (X - X0) / 32, y = (Z - Z0) / MAPD; return OnGrass(X, Z) && !Camp(x, y) && x < .74 && !(Math.Abs(x - .5) < .085 && y > .95); }

  public List<Inst> Items = new List<Inst>(); public List<double[]> Trees = new List<double[]>(); // X Z radius of the trees, for spacing
  public void Add(Mesh m, double X, double Z, double s, double yaw) { var i = new Inst(); i.M = m; i.X = X; i.Z = Z; i.S = s; i.Yaw = yaw; Items.Add(i); }
  public bool Clear(double X, double Z, double gap) { foreach (var t in Trees) { double dx = t[0] - X, dz = t[1] - Z; if (dx * dx + dz * dz < gap * gap) return false; } return true; }
}

public class Render {
  const int W = 2560, H = 1440;
  double Cx, Cy, Cz, Fy, Fz, Uy, Uz, K; double[] Sun = { -.5, .78, -.38 };
  double[] zb = new double[W * H]; float[] col = new float[W * H * 3];
  byte[] shadow; const double SX0 = -70, SZ0 = -40, SR = .08; const int SW = 1500, SH = 1400;
  public Render(double fx, double fy, double zoom) { double l = Math.Sqrt(Sun[0] * Sun[0] + Sun[1] * Sun[1] + Sun[2] * Sun[2]); for (int i = 0; i < 3; i++) Sun[i] /= l;
    double e = 50 * Math.PI / 180, hf = 17.5 * Math.PI / 180, d = Scene.MAPD * Math.Sin(e) / 2 / Math.Tan(hf) / zoom, X = Scene.WX(fx), Z = Scene.WZ(fy);
    Cx = X; Cy = d * Math.Sin(e); Cz = Z + d * Math.Cos(e); Fy = -Math.Sin(e); Fz = -Math.Cos(e); Uy = Math.Cos(e); Uz = -Math.Sin(e); K = H / 2.0 / Math.Tan(hf); }
  static double[] Ground(double X, double Z, double n) { double x = (X - Scene.X0) / 32, y = (Z - Scene.Z0) / Scene.MAPD, sx = Scene.SandX(Z);
    bool cove = Z > -19.25 && Z < 35.4;
    if (cove && X > sx + 2.8) { double k = Math.Min(1, (X - sx - 2.8) / 8); return Geo.Mix(Geo.Rgb(0x5cc3cf), Geo.Rgb(0x2f8fae), k); }
    if (cove && X > sx - .5) return Geo.Mix(Geo.Rgb(0xe9d7a2), Geo.Rgb(0xd9c48c), n);
    var g = GR[Theme];
    if (!Scene.OnGrass(X, Z)) return Geo.Mix(Geo.Rgb(g[4]), Geo.Rgb(g[5]), n);
    if (Scene.Camp(x, y)) { if (Math.Abs(x - .5) < .05 && y > .9 || Math.Abs(x - .198) < .11 && Math.Abs(y - .22) < .1) return Geo.Mix(Geo.Rgb(0xc4a067), Geo.Rgb(0xb08c58), n); return Geo.Mix(Geo.Rgb(g[2]), Geo.Rgb(g[3]), n); }
    if (Math.Abs(x - .5) < .05 && y > .9) return Geo.Mix(Geo.Rgb(0xc4a067), Geo.Rgb(0xb08c58), n);
    return Geo.Mix(Geo.Rgb(g[0]), Geo.Rgb(g[1]), n); }
  static double[] Autumn(int a, double lum) { double[] b = Geo.Rgb(a == 1 ? 0xe0823a : (a == 2 ? 0xe8c34c : (a == 3 ? 0xc8402e : 0xeef3f6))); return new double[] { b[0] * lum, b[1] * lum, b[2] * lum }; }
  // the ground's colours: 0 as now, 1 dark (a conifer forest), 2 autumn, 3 snow, 4 spring, 5 a fairy-tale green
  public static int Theme;
  static readonly int[][] GR = { new[] { 0x6aa547, 0x7db657, 0x8cc25f, 0x9fcf6c, 0x2f5a2a, 0x3b6a33 }, new[] { 0x4f7a3a, 0x5d8a43, 0x7fae55, 0x8fbd62, 0x24452a, 0x2d5232 },
    new[] { 0x95963f, 0xa9a24e, 0xa9b05e, 0xb7bc6a, 0x5a5a2c, 0x6a6633 }, new[] { 0xe4eaf0, 0xf5f8fb, 0xedf2f6, 0xfafcfd, 0xcfd8e0, 0xdfe6ec },
    new[] { 0x7fc35a, 0x95d46c, 0x9bd46b, 0xafe07c, 0x3a6a32, 0x47793a }, new[] { 0x8ad37a, 0xa3e08f, 0xa6e08a, 0xbcebA0, 0x4c8a50, 0x5a9a5c } };
  void World(Inst it, double[] t, int k, out double x, out double y, out double z) { double c = Math.Cos(it.Yaw), s = Math.Sin(it.Yaw), px = t[k] * it.S, py = t[k + 1] * it.S, pz = t[k + 2] * it.S; x = it.X + px * c - pz * s; y = py; z = it.Z + px * s + pz * c; }
  public void Draw(Scene sc, string path, string title, string sub) {
    for (int i = 0; i < zb.Length; i++) zb[i] = 1e9;
    // cast shadows on the ground: every face pushed down along the sun onto y = 0, in a grid of SR units
    shadow = new byte[SW * SH];
    foreach (var it in sc.Items) foreach (var t in it.M.T) { var q = new double[6];
      for (int k = 0; k < 3; k++) { double x, y, z; World(it, t, k * 3, out x, out y, out z); q[k * 2] = (x - Sun[0] / Sun[1] * y - SX0) / SR; q[k * 2 + 1] = (z - Sun[2] / Sun[1] * y - SZ0) / SR; }
      int x0 = Math.Max(0, (int)Math.Floor(Math.Min(q[0], Math.Min(q[2], q[4])))), x1 = Math.Min(SW - 1, (int)Math.Ceiling(Math.Max(q[0], Math.Max(q[2], q[4]))));
      int y0 = Math.Max(0, (int)Math.Floor(Math.Min(q[1], Math.Min(q[3], q[5])))), y1 = Math.Min(SH - 1, (int)Math.Ceiling(Math.Max(q[1], Math.Max(q[3], q[5]))));
      double den = (q[3] - q[5]) * (q[0] - q[4]) + (q[4] - q[2]) * (q[1] - q[5]); if (Math.Abs(den) < 1e-9) continue;
      for (int yy = y0; yy <= y1; yy++) for (int xx = x0; xx <= x1; xx++) { double w0 = ((q[3] - q[5]) * (xx - q[4]) + (q[4] - q[2]) * (yy - q[5])) / den, w1 = ((q[5] - q[1]) * (xx - q[4]) + (q[0] - q[4]) * (yy - q[5])) / den; if (w0 >= 0 && w1 >= 0 && w0 + w1 <= 1) shadow[yy * SW + xx] = 1; } }
    // the ground, a ray a pixel
    double gl = .5 + .55 * Sun[1];
    for (int py = 0; py < H; py++) for (int px = 0; px < W; px++) { double dx = (px - W / 2.0) / K, dy = Fy + Uy * (H / 2.0 - py) / K, dz = Fz + Uz * (H / 2.0 - py) / K;
      if (dy >= -1e-6) continue; double t = -Cy / dy, X = Cx + dx * t, Z = Cz + dz * t;
      double n = Scene.Noise(X, Z, 2.2, 1) * .6 + Scene.Noise(X, Z, .7, 2) * .4; var c = Ground(X, Z, n); double sh = gl;
      int gx = (int)((X - SX0) / SR), gz = (int)((Z - SZ0) / SR); if (gx >= 0 && gz >= 0 && gx < SW && gz < SH && shadow[gz * SW + gx] == 1) sh *= .62;
      int i = py * W + px; zb[i] = t; Put(i, c[0] * sh, c[1] * sh, c[2] * sh, t); }
    // the things
    foreach (var it in sc.Items) foreach (var t in it.M.T) { double[] wx = new double[3], wy = new double[3], wz = new double[3];
      for (int k = 0; k < 3; k++) World(it, t, k * 3, out wx[k], out wy[k], out wz[k]);
      double ux = wx[1] - wx[0], uy = wy[1] - wy[0], uz = wz[1] - wz[0], vx = wx[2] - wx[0], vy = wy[2] - wy[0], vz = wz[2] - wz[0];
      double nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, nl = Math.Sqrt(nx * nx + ny * ny + nz * nz); if (nl < 1e-12) continue; nx /= nl; ny /= nl; nz /= nl;
      if (nx * (wx[0] - Cx) + ny * (wy[0] - Cy) + nz * (wz[0] - Cz) > 0) { nx = -nx; ny = -ny; nz = -nz; }
      double lam = Math.Max(0, nx * Sun[0] + ny * Sun[1] + nz * Sun[2]), sh = .42 + .62 * lam + .08 * ny;
      double r = t[9], g = t[10], b = t[11];
      if (t[12] == 1) { if (it.Autumn > 0) { var a = Autumn(it.Autumn, (r + g + b) / 3 / 120); r = a[0]; g = a[1]; b = a[2]; } r *= it.Tint[0]; g *= it.Tint[1]; b *= it.Tint[2]; }
      double[] sx = new double[3], sy = new double[3], sz = new double[3]; bool ok = true;
      for (int k = 0; k < 3; k++) { double ex = wx[k] - Cx, ey = wy[k] - Cy, ez = wz[k] - Cz, z = ey * Fy + ez * Fz; if (z < .5) { ok = false; break; }
        sz[k] = z; sx[k] = W / 2.0 + ex / z * K; sy[k] = H / 2.0 - (ey * Uy + ez * Uz) / z * K; }
      if (!ok) continue;
      int x0 = Math.Max(0, (int)Math.Floor(Math.Min(sx[0], Math.Min(sx[1], sx[2])))), x1 = Math.Min(W - 1, (int)Math.Ceiling(Math.Max(sx[0], Math.Max(sx[1], sx[2]))));
      int y0 = Math.Max(0, (int)Math.Floor(Math.Min(sy[0], Math.Min(sy[1], sy[2])))), y1 = Math.Min(H - 1, (int)Math.Ceiling(Math.Max(sy[0], Math.Max(sy[1], sy[2]))));
      double den = (sy[1] - sy[2]) * (sx[0] - sx[2]) + (sx[2] - sx[1]) * (sy[0] - sy[2]); if (Math.Abs(den) < 1e-9) continue;
      for (int yy = y0; yy <= y1; yy++) for (int xx = x0; xx <= x1; xx++) { double w0 = ((sy[1] - sy[2]) * (xx + .5 - sx[2]) + (sx[2] - sx[1]) * (yy + .5 - sy[2])) / den, w1 = ((sy[2] - sy[0]) * (xx + .5 - sx[2]) + (sx[0] - sx[2]) * (yy + .5 - sy[2])) / den, w2 = 1 - w0 - w1;
        if (w0 < 0 || w1 < 0 || w2 < 0) continue; double z = 1 / (w0 / sz[0] + w1 / sz[1] + w2 / sz[2]); int i = yy * W + xx; if (z >= zb[i]) continue; zb[i] = z; Put(i, r * sh, g * sh, b * sh, z); } }
    // two by two down to 1280 x 720, then the title
    var bmp = new Bitmap(W / 2, H / 2, PixelFormat.Format24bppRgb); var d = bmp.LockBits(new Rectangle(0, 0, W / 2, H / 2), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb); var row = new byte[d.Stride];
    for (int y = 0; y < H / 2; y++) { for (int x = 0; x < W / 2; x++) for (int c = 0; c < 3; c++) { double s = 0; for (int j = 0; j < 2; j++) for (int k = 0; k < 2; k++) s += col[((y * 2 + j) * W + x * 2 + k) * 3 + c]; row[x * 3 + 2 - c] = (byte)Math.Max(0, Math.Min(255, s / 4)); }
      System.Runtime.InteropServices.Marshal.Copy(row, 0, new IntPtr(d.Scan0.ToInt64() + (long)y * d.Stride), d.Stride); }
    bmp.UnlockBits(d);
    using (var g = Graphics.FromImage(bmp)) { g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit; g.SmoothingMode = SmoothingMode.AntiAlias;
      using (var f1 = new Font("Malgun Gothic", 22, FontStyle.Bold, GraphicsUnit.Pixel)) using (var f2 = new Font("Malgun Gothic", 15, FontStyle.Regular, GraphicsUnit.Pixel)) {
        var s1 = g.MeasureString(title, f1); var s2 = g.MeasureString(sub, f2); float w = Math.Max(s1.Width, s2.Width) + 28;
        using (var bg = new SolidBrush(Color.FromArgb(200, 24, 40, 30))) g.FillRectangle(bg, 16, 16, w, s1.Height + s2.Height + 22);
        g.DrawString(title, f1, Brushes.White, 30, 24); using (var b2 = new SolidBrush(Color.FromArgb(230, 230, 222))) g.DrawString(sub, f2, b2, 30, 28 + s1.Height); } }
    bmp.Save(path, ImageFormat.Png); bmp.Dispose(); }
  void Put(int i, double r, double g, double b, double z) { double h = Math.Max(0, Math.Min(.3, (z - 40) / 90)); col[i * 3] = (float)(r + (205 - r) * h); col[i * 3 + 1] = (float)(g + (222 - g) * h); col[i * 3 + 2] = (float)(b + (205 - b) * h); }
}

public static class Variants {
  public static Mesh Round, Pine, Birch, Bush, Fern, Rock, Mush, Flowers, Stump, FarTree, Work;
  static List<double[]> Land; static Random R;
  // the land as the game has it now (land.txt: kind + shade, ground cover), drawn with the game's own models ('game')
  static List<string[]> Rows = new List<string[]>(); static Dictionary<string, Mesh> Cache = new Dictionary<string, Mesh>(); static string Proto;
  static readonly Dictionary<string, object[]> Kinds = new Dictionary<string, object[]> { { "treeB1", new object[] { "tree_round_d", 2.5 } }, { "treeB2", new object[] { "tree_round", 2.5 } }, { "treeB3", new object[] { "tree_round_l", 2.5 } }, { "treeB4", new object[] { "tree_round_ao", 2.5 } }, { "treeB5", new object[] { "tree_round_ay", 2.5 } },
    { "treeC1", new object[] { "tree_pine_d", 2.7 } }, { "treeC2", new object[] { "tree_pine", 2.7 } }, { "treeC3", new object[] { "tree_pine_l", 2.7 } }, { "treeD2", new object[] { "tree_birch", 2.7 } }, { "treeD3", new object[] { "tree_birch_l", 2.7 } },
    { "coverBush", new object[] { "cover_bush", 1.2 } }, { "coverRock", new object[] { "cover_rock", 1.1 } }, { "coverMush", new object[] { "cover_mush", 1.8 } }, { "coverFlower", new object[] { "cover_flower", 1.6 } }, { "treeE2", new object[] { "tree_oak", 2.933 } }, { "treeF2", new object[] { "tree_sapling", 2.267 } }, { "coverFern", new object[] { "cover_fern", 1.25 } } };
  static Mesh PathTile;
  static Mesh Get(string n) { Mesh m; if (!Cache.TryGetValue(n, out m)) { m = Mesh.Load(Path.Combine(Proto, n + ".txt")); Cache[n] = m; } return m; }
  public static Scene Game() { R = new Random(7); var sc = Start(); var inv = CultureInfo.InvariantCulture;
    if (PathTile == null) { PathTile = new Mesh(); var c = Geo.Rgb(0xc4a067); double[] a = { -1.2, .03, -.93 }, b = { 1.2, .03, -.93 }, d = { 1.2, .03, .93 }, e = { -1.2, .03, .93 }; PathTile.Tri(a, b, d, c); PathTile.Tri(a, d, e, c); }
    foreach (var p in Rows) { if (p[2] == "coverPath") { int ri = Array.IndexOf(p, "r"); sc.Add(PathTile, Scene.WX(double.Parse(p[3], inv)), Scene.WZ(double.Parse(p[4], inv)), 1, ri > 0 ? double.Parse(p[ri + 1], inv) * Math.PI / 180 : 0); continue; } object[] md; if (!Kinds.TryGetValue(p[2], out md)) continue; double X = Scene.WX(double.Parse(p[3], inv)), Z = Scene.WZ(double.Parse(p[4], inv)), s = double.Parse(p[5], inv) * Math.Max(1, double.Parse(p[6], inv)) * (double)md[1];
      sc.Add(Get((string)md[0]), X, Z, s, (180 + int.Parse(p[1]) * 47 % 360) * Math.PI / 180); if (p[2].StartsWith("tree")) sc.Trees.Add(new double[] { X, Z }); }
    return sc; }
  public static void Init(string proto, string land) { Proto = proto; Round = Mesh.Load(Path.Combine(proto, "tree_round.txt")); Pine = Mesh.Load(Path.Combine(proto, "tree_pine.txt"));
    Birch = Geo.Birch(); Bush = Geo.Bush(); Fern = Geo.Fern(); Rock = Geo.Rock(); Mush = Geo.Mushroom(); Flowers = Geo.Flowers(); Stump = Geo.Stump(); FarTree = Geo.Far(); Work = Geo.Workshop();
    var inv = CultureInfo.InvariantCulture; Land = new List<double[]>();
    foreach (var line in File.ReadLines(land)) { var p = line.Trim().Split(' '); if (p.Length < 7 || p[0] != "L") continue; Rows.Add(p);
      Land.Add(new double[] { int.Parse(p[1]), p[2] == "treeC" ? 1 : 0, double.Parse(p[3], inv), double.Parse(p[4], inv), double.Parse(p[5], inv), double.Parse(p[6], inv) }); } }
  static double Rn(double a, double b) { return a + R.NextDouble() * (b - a); }
  // the camp's workshop and the far forest round the grass, the same in every picture
  static Scene Start() { var sc = new Scene(); sc.Add(Work, Scene.WX(.198), Scene.WZ(.2), 1, 0); var rr = new Random(5);
    for (double x = -75; x < 12; x += 4.6) for (double z = -32; z < 50; z += 4.6) { double X = x + rr.NextDouble() * 3.2, Z = z + rr.NextDouble() * 3.2;
      bool cove = Z > -19.25 && Z < 35.4 && X > 6; if (Scene.OnGrass(X, Z) || cove) continue;
      if (X < Scene.WX(-1) - 18 || Z < Scene.Z0 - 18 || Z > Scene.WZ(1.75) + 18) continue; sc.Add(FarTree, X, Z, 6.2 + rr.NextDouble() * 2, rr.NextDouble() * 6.28); }
    return sc; }
  static void Tree(Scene sc, int kind, double X, double Z, double s, double yaw) { Mesh m = kind == 1 ? Pine : (kind == 2 ? Birch : Round); double md = kind == 1 ? 2.7 * 1.5 : (kind == 2 ? 2.7 * 1.5 : 2.5 * 1.5);
    sc.Add(m, X, Z, s * md, yaw); sc.Trees.Add(new double[] { X, Z }); }
  public static Scene Make(string v) { R = new Random(7); var sc = Start();
    bool size = v == "size" || v == "combo", tint = v == "color" || v == "combo", cover = v == "cover" || v == "combo", zone = v == "zone" || v == "combo", clump = v == "clump", stumps = v == "stump";
    var placed = new List<double[]>();
    foreach (var t in Land) { double X = Scene.WX(t[2]), Z = Scene.WZ(t[3]); int kind = (int)t[1]; double s = t[4];
      if (clump && Scene.Noise(X, Z, 9, 4) < .36) continue;
      if (stumps && t[2] > -.47 && t[2] < -.04 && t[3] > .42 && t[3] < 1.02 && R.NextDouble() < .85) { sc.Add(Stump, X, Z, 1.5 * (.9 + .25 * R.NextDouble()), t[0] * .8); continue; }
      double far = Scene.Far(X, Z);
      if (size) s = 1.5 * (.62 + .5 * far) * Rn(.9, 1.1);
      if (zone) { double r = R.NextDouble(); kind = far < .35 ? (r < .45 ? 0 : (r < .8 ? 2 : 1)) : (far < .7 ? (r < .4 ? 0 : (r < .6 ? 2 : 1)) : (r < .2 ? 0 : (r < .25 ? 2 : 1))); }
      Tree(sc, kind, X, Z, s, (180 + t[0] * 47 % 360) * Math.PI / 180); }
    if (clump) for (double x = -52; x < 14; x += 2.4) for (double z = -16; z < 34; z += 2.4) { double X = x + Rn(-.8, .8), Z = z + Rn(-.8, .8);
      if (!Scene.Forest(X, Z) || Scene.Noise(X, Z, 9, 4) < .64 || !sc.Clear(X, Z, 3.1)) continue; Tree(sc, R.NextDouble() < .5 ? 0 : 1, X, Z, Rn(1.25, 1.75), Rn(0, 6.28)); }
    if (tint) foreach (var it in sc.Items) { if (it.M != Round && it.M != Pine && it.M != Birch) continue; double b = Rn(.84, 1.14), h = Rn(-1, 1); it.Tint = new double[] { b * (1 + .07 * h), b, b * (1 - .1 * h) };
      double a = R.NextDouble(); if (it.M != Pine && a < .09) it.Autumn = a < .045 ? 1 : 2; }
    if (cover) for (double x = -52; x < 14; x += 1.7) for (double z = -16; z < 34; z += 1.7) { double X = x + Rn(-.6, .6), Z = z + Rn(-.6, .6);
      double far = Scene.Far(X, Z); bool edge = !Scene.Forest(X, Z) && far == 0 && Scene.OnGrass(X, Z) && !Scene.Camp((X - Scene.X0) / 32, (Z - Scene.Z0) / Scene.MAPD);
      if (!Scene.Forest(X, Z) && !edge) continue; if (R.NextDouble() > .72 || !sc.Clear(X, Z, 1.5)) continue;
      bool nearTree = !sc.Clear(X, Z, 2.8); double r = R.NextDouble(); Mesh m; double s;
      if (far < .25) { if (r < .35) { m = Flowers; s = Rn(1.4, 1.9); } else if (r < .65) { m = Bush; s = Rn(1.1, 1.6); } else if (r < .85) { m = Fern; s = Rn(1, 1.4); } else { m = Rock; s = Rn(.7, 1.3); } }
      else { if (r < .35) { m = Bush; s = Rn(1.2, 1.9); } else if (r < .65) { m = Fern; s = Rn(1.1, 1.6); } else if (r < .77) { m = Rock; s = Rn(.8, 1.6); } else if (r < .9 && nearTree) { m = Mush; s = Rn(1.6, 2.2); } else { m = Flowers; s = Rn(1.3, 1.8); } }
      sc.Add(m, X, Z, s, Rn(0, 6.28)); }
    return sc; }
  // ---- theme forests on the land's tree places (2026-11-29 user: "더 다양한 숲 모형을 그려줘") ----
  static Dictionary<string, Mesh> TM;
  static Inst Put(Scene sc, Mesh m, double X, double Z, double s, double yaw, bool tree) { sc.Add(m, X, Z, s, yaw); if (tree) sc.Trees.Add(new double[] { X, Z }); return sc.Items[sc.Items.Count - 1]; }
  static Mesh Pick(object[] w) { double r = R.NextDouble(), a = 0; for (int i = 0; i < w.Length; i += 2) { a += (double)w[i + 1]; if (r < a) return (Mesh)w[i]; } return (Mesh)w[w.Length - 2]; }
  public static Scene Theme(string t) { R = new Random(11); var sc = Start(); var inv = CultureInfo.InvariantCulture;
    if (TM == null) { TM = new Dictionary<string, Mesh>(); TM["sp1"] = Geo.Spruce(0x24502f, 0x3b7a45); TM["sp2"] = Geo.Spruce(0x2a5a35, 0x46874f); TM["sp3"] = Geo.Spruce(0x1f4629, 0x356c3f);
      TM["snow"] = Geo.SnowPine(); TM["oak"] = Geo.Oak(); TM["cherry"] = Geo.Cherry(); TM["lmint"] = Geo.Lolli(0x6cc9a0, 0xbff0d8); TM["lpeach"] = Geo.Lolli(0xf29a72, 0xffd9b8);
      TM["llav"] = Geo.Lolli(0xa68ae0, 0xdcccf8); TM["llime"] = Geo.Lolli(0x8ccc4a, 0xcdf28e); TM["gmush"] = Geo.GiantMush(); TM["sap"] = Geo.Sapling(); TM["sbush"] = Geo.SnowBush(); TM["srock"] = Geo.SnowRock(); }
    Mesh rd = Get("tree_round"), pn = Get("tree_pine"), bi = Get("tree_birch");
    foreach (var p in Rows) { if (!p[2].StartsWith("tree")) continue; double X = Scene.WX(double.Parse(p[3], inv)), Z = Scene.WZ(double.Parse(p[4], inv)), s = double.Parse(p[5], inv), far = Scene.Far(X, Z), yaw = (180 + int.Parse(p[1]) * 47 % 360) * Math.PI / 180;
      Mesh m; double k = 3.75; int au = 0; double[] tint = { 1, 1, 1 };
      if (t == "conifer") { m = Pick(new object[] { TM["sp1"], .3, TM["sp2"], .25, TM["sp3"], .2, pn, .17, rd, .08 }); k = m == rd ? 3.75 : 4.4; s *= 1.08; if (m == rd || m == pn) tint = new[] { .8, .82, .86 }; }
      else if (t == "autumn") { double r = R.NextDouble(); if (r < .15) { m = pn; k = 4.05; } else if (r < .27) { m = bi; k = 4.05; au = 2; } else { m = rd; au = r < .5 ? 3 : (r < .74 ? 1 : (r < .9 ? 2 : 0)); } }
      else if (t == "spring") { double r = R.NextDouble(); if (far < .5 ? r < .45 : r < .25) { m = TM["cherry"]; k = 3.9; } else if (r < .7) { m = rd; tint = new[] { 1.05, 1.12, .95 }; } else if (r < .88) { m = bi; k = 4.05; } else { m = pn; k = 4.05; } }
      else if (t == "winter") { double r = R.NextDouble(); if (r < .78) { m = TM["snow"]; k = 4.4; } else if (r < .92) { m = bi; k = 4.05; au = 4; } else { m = rd; au = 4; } }
      else if (t == "fairy") { double r = R.NextDouble(); if (r < .12) { m = TM["gmush"]; k = 3.6; } else m = Pick(new object[] { TM["lmint"], .25, TM["lpeach"], .25, TM["llav"], .25, TM["llime"], .25 }); if (m != TM["gmush"]) k = 3.6; }
      else if (t == "oak") { if (Scene.Noise(X, Z, 9, 4) < .34) continue; double r = R.NextDouble(); if (far < .2 && r < .5) { m = TM["sap"]; k = 3.4; } else if (r < .55) { m = TM["oak"]; k = 4.4; } else if (r < .85) { m = rd; } else { m = pn; k = 4.05; } }
      else { double r = R.NextDouble(); if (r < .7) { m = bi; k = 4.05; if (R.NextDouble() < .4) tint = new[] { 1.08, 1.06, .95 }; } else if (r < .85) m = rd; else { m = pn; k = 4.05; } }
      var it = Put(sc, m, X, Z, s * k / 1.5 * 1.5 / 1.5 * 1.5 * (k == 3.75 ? 1 : 1), yaw, true); it.S = s * k; it.Autumn = au; it.Tint = tint; }
    // ground cover in the theme's own mix
    object[] w; double dens = .62;
    if (t == "conifer") w = new object[] { Fern, .4, Rock, .25, Mush, .15, Bush, .2 };
    else if (t == "autumn") w = new object[] { Bush, .4, Mush, .25, Rock, .2, Fern, .15 };
    else if (t == "spring") { w = new object[] { Flowers, .55, Bush, .25, Fern, .2 }; dens = .8; }
    else if (t == "winter") w = new object[] { TM["sbush"], .55, TM["srock"], .45 };
    else if (t == "fairy") { w = new object[] { Flowers, .5, Mush, .35, Bush, .15 }; dens = .8; }
    else if (t == "oak") { w = new object[] { Flowers, .4, Bush, .35, Rock, .15, Fern, .1 }; dens = .7; }
    else w = new object[] { Fern, .35, Bush, .3, Flowers, .25, Rock, .1 };
    for (double x = -52; x < 14; x += 1.9) for (double z = -16; z < 34; z += 1.9) { double X = x + Rn(-.6, .6), Z = z + Rn(-.6, .6);
      if (!Scene.Forest(X, Z) || R.NextDouble() > dens || !sc.Clear(X, Z, 1.5)) continue;
      var m = Pick(w); double s = m == Flowers ? Rn(1.3, 1.9) : (m == Mush ? Rn(1.6, 2.3) : Rn(1, 1.6)); var it = Put(sc, m, X, Z, s, Rn(0, 6.28), false);
      if (t == "autumn" && m == Bush) it.Autumn = R.NextDouble() < .5 ? 1 : 3; }
    return sc; }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
[Variants]::Init((Join-Path $here 'proto'), (Join-Path $here 'land.txt'))
$r = New-Object Render($Fx, $Fy, $Zoom)
if ($Themes) {
    $td = Join-Path $repo 'output\art\forest_themes'; [void](New-Item -ItemType Directory -Force $td)
    $th = @(
      @('0_now', '', 0, '지금 적용한 숲', '거리별 크기 · 둥근 나무 · 자작나무 · 소나무 · 단풍 조금 · 바닥 장식'),
      @('1_conifer', 'conifer', 1, '깊은 침엽수림', '키 큰 가문비나무 세 가지 초록 + 소나무 · 바닥은 고사리 · 바위 · 버섯 · 어두운 잔디'),
      @('2_autumn', 'autumn', 2, '가을 단풍 숲', '빨강 · 주황 · 노랑 단풍 사이에 초록 소나무 · 노란 자작나무 · 단풍 덤불과 버섯'),
      @('3_spring', 'spring', 4, '봄 벚꽃 숲', '캠핑장 가까이 벚나무 · 연둣빛 둥근 나무와 자작나무 · 꽃밭'),
      @('4_winter', 'winter', 3, '겨울 눈 숲', '눈 쌓인 소나무 · 하얀 자작나무 · 눈 덮인 덤불과 바위 · 눈밭'),
      @('5_fairy', 'fairy', 5, '동화 숲', '파스텔 막대사탕 나무 · 커다란 빨간 버섯 · 꽃과 작은 버섯'),
      @('6_oak', 'oak', 0, '참나무 숲과 빈터', '넓게 퍼진 참나무 무리 · 사이사이 빈터와 꽃 · 캠핑장 가까이 어린나무'),
      @('7_birch', 'birch', 4, '자작나무 숲', '하얀 줄기 자작나무가 70% · 밝은 숲 · 고사리와 꽃')
    )
    foreach ($v in $th) {
        [Render]::Theme = $v[2]
        $sc = if ($v[1] -eq '') { [Variants]::Game() } else { [Variants]::Theme($v[1]) }
        $r.Draw($sc, (Join-Path $td ($v[0] + '.png')), $v[3], $v[4]); "$($v[0]) things $($sc.Items.Count)"
    }
    $imgs = $th | ForEach-Object { [Drawing.Image]::FromFile((Join-Path $td ($_[0] + '.png'))) }
    $sheet = New-Object Drawing.Bitmap 1280, 1440; $g = [Drawing.Graphics]::FromImage($sheet); $g.InterpolationMode = 'HighQualityBicubic'
    for ($i = 0; $i -lt $imgs.Count; $i++) { $g.DrawImage($imgs[$i], ($i % 2) * 640, [Math]::Floor($i / 2) * 360, 640, 360) }
    $g.Dispose(); $sheet.Save((Join-Path $td 'sheet.png')); $sheet.Dispose(); $imgs | ForEach-Object { $_.Dispose() }
    return
}
if ($Game) { $sc = [Variants]::Game(); $r.Draw($sc, (Join-Path $out '8_game.png'), '적용 결과 (게임 데이터)', '참나무 숲 (빈터 없음) — 참나무 · 둥근 나무 · 소나무 · 캠핑장 가까이 어린나무 · 바닥 장식 없음 (FMRules가 만든 땅 그대로)'); "game things $($sc.Items.Count)"; return }
$list = @(
  @('0_now', 'current', '현재', '둥근 나무와 소나무 반반 · 크기 1.25~1.75배 무작위 · 바닥은 잔디뿐'),
  @('1_size', 'size', '① 거리별 크기', '캠핑장 가까이는 작은 나무, 땅 가장자리로 갈수록 큰 나무 (Complete Low Poly Forest Pack: 나이별 크기)'),
  @('2_clump', 'clump', '② 무리와 빈터', '나무를 무리로 모으고 사이사이 빈터를 둔다 (나무 수가 달라짐)'),
  @('3_cover', 'cover', '③ 바닥 채우기', '나무 사이에 덤불 · 고사리 · 바위 · 버섯 · 꽃 (벨 수 없는 장식)'),
  @('4_color', 'color', '④ 색 흔들기 · 단풍 포인트', '한 그루씩 초록의 밝기와 색을 조금씩 다르게, 9%는 단풍 (팔레트 변형 팩들)'),
  @('5_zone', 'zone', '⑤ 구역 나누기 · 자작나무', '캠핑장 가까이 둥근 나무와 자작나무, 가장자리로 갈수록 소나무 (Trees (Low Poly): 여러 종류)'),
  @('6_stump', 'stump', '⑥ 벤 자리 그루터기', '캠핑장 왼쪽 숲을 베어 낸 뒤의 모습: 나무 자리에 그루터기'),
  @('7_combo', 'combo', '추천 조합 (①+③+④+⑤)', '거리별 크기 · 바닥 채우기 · 색 흔들기 · 구역 나누기')
)
foreach ($v in $list) {
    $sc = [Variants]::Make($v[1])
    $p = Join-Path $out ($v[0] + '.png')
    $r.Draw($sc, $p, $v[2], $v[3])
    "$($v[0]) things $($sc.Items.Count) trees $($sc.Trees.Count)"
}
# all of them on one sheet, two across
$imgs = $list | ForEach-Object { [Drawing.Image]::FromFile((Join-Path $out ($_[0] + '.png'))) }
$sheet = New-Object Drawing.Bitmap 1280, 1440
$g = [Drawing.Graphics]::FromImage($sheet); $g.InterpolationMode = 'HighQualityBicubic'
for ($i = 0; $i -lt $imgs.Count; $i++) { $g.DrawImage($imgs[$i], ($i % 2) * 640, [Math]::Floor($i / 2) * 360, 640, 360) }
$g.Dispose(); $sheet.Save((Join-Path $out 'sheet.png')); $sheet.Dispose(); $imgs | ForEach-Object { $_.Dispose() }
"done $out"
