# Small things written as meshes here, not generated (2026-12-24): the head accessories pin_* (user: "모자말고도 새싹, 작은
# 왕관같이 머리 위에 작게 악세서리류도 추가해줘"), the frame by the campfire the attendance charms hang on (garland, garlandlights) with its 24
# charms (orn_01 .. orn_24: the Tripo picture of output/art/tripo_ui/cut as a swollen piece of painted wood with a cut edge, on a clothespin;
# since 2026-12-25 before a wall of planks between the posts, user: "가랜드 뒤 배경이 뚫려있어서 오너먼트가 2d인게 어색해"), and the pieces of the camp's light
# (ray_* light shafts, fx_long_* the shadow a fire throws, spark_* the floating lights), and the cat's paw prints on the ground
# (fx_paw, and fx_paw2 / fx_paw3 fainter as they fade; 2026-12-28, user: "make the footprints decals that stay in the world and do not cover the character"):
# the picture u_paw of fm_orn.png on a flat 1 x 1 square, toes toward +z.
# Each goes to Assets/.../Models/Camp3D/<id>/ as OBJ + MTL + PNG + a ready material and the wrapper prefab HF3D_<id>.prefab
# (WorldObject root, the model nested in it), like make_model_prefabs.ps1 and bake_scene.ps1 do. GUIDs in .meta files are kept.
# Usage: make_props.ps1 [-Only id1,id2]      then bring the Editor forward and put the prefabs under HF3D_World/HF3D_Sources.
param([string[]]$Only)
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.Drawing
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path; $dst = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\Models\Camp3D'
$utf8 = New-Object Text.UTF8Encoding($false); if ($Only -and $Only.Count -eq 1) { $Only = $Only[0].Split(',') }
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Globalization; using System.IO; using System.Text;
public class Mesh3 {
  public List<double[]> V = new List<double[]>(); public List<int[]> F = new List<int[]>();   // V: x y z  nx ny nz  u v
  public double[] M = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 };   // the present placement (3 x 4)
  public const int COLS = 24; public Func<int, double> ColU; public double Lo = .12, Hi = .95;
  static double[] N(double x, double y, double z) { double l = Math.Sqrt(x * x + y * y + z * z); if (l < 1e-9) return new[] { 0, 1.0, 0 }; return new[] { x / l, y / l, z / l }; }
  public void Id() { M = new double[] { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 }; }
  static double[] Mul(double[] a, double[] b) { var r = new double[12]; for (int i = 0; i < 3; i++) for (int j = 0; j < 4; j++) r[i * 4 + j] = a[i * 4] * b[j] + a[i * 4 + 1] * b[4 + j] + a[i * 4 + 2] * b[8 + j] + (j == 3 ? a[i * 4 + 3] : 0); return r; }
  public Mesh3 T(double x, double y, double z) { M = Mul(M, new double[] { 1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z }); return this; }
  public Mesh3 S(double x, double y, double z) { M = Mul(M, new double[] { x, 0, 0, 0, 0, y, 0, 0, 0, 0, z, 0 }); return this; }
  public Mesh3 RX(double d) { double c = Math.Cos(d * Math.PI / 180), s = Math.Sin(d * Math.PI / 180); M = Mul(M, new double[] { 1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0 }); return this; }
  public Mesh3 RY(double d) { double c = Math.Cos(d * Math.PI / 180), s = Math.Sin(d * Math.PI / 180); M = Mul(M, new double[] { c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0 }); return this; }
  public Mesh3 RZ(double d) { double c = Math.Cos(d * Math.PI / 180), s = Math.Sin(d * Math.PI / 180); M = Mul(M, new double[] { c, -s, 0, 0, s, c, 0, 0, 0, 0, 1, 0 }); return this; }
  // a vertex in the present placement; col: palette column, t: how light (0 .. 1; below 0: from the normal)
  public int P(double x, double y, double z, double nx, double ny, double nz, int col, double t) {
    double X = M[0] * x + M[1] * y + M[2] * z + M[3], Y = M[4] * x + M[5] * y + M[6] * z + M[7], Z = M[8] * x + M[9] * y + M[10] * z + M[11];
    // normals by the inverse transpose of the 3 x 3 part
    double a = M[0], b = M[1], c = M[2], d = M[4], e = M[5], f = M[6], g = M[8], h = M[9], i = M[10];
    double cx = (e * i - f * h) * nx + (f * g - d * i) * ny + (d * h - e * g) * nz, cy = (c * h - b * i) * nx + (a * i - c * g) * ny + (b * g - a * h) * nz, cz = (b * f - c * e) * nx + (c * d - a * f) * ny + (a * e - b * d) * nz;
    double det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g); if (det < 0) { cx = -cx; cy = -cy; cz = -cz; } var n = N(cx, cy, cz);
    if (t < 0) t = .5 + .42 * n[1] - .08 * Math.Abs(n[0]); t = Lo + (Hi - Lo) * Math.Max(0, Math.Min(1, t));
    V.Add(new[] { X, Y, Z, n[0], n[1], n[2], ColU == null ? (col + .5) / COLS : ColU(col), t }); return V.Count - 1; }
  public int UV(double x, double y, double z, double nx, double ny, double nz, double u, double v) { int k = P(x, y, z, nx, ny, nz, 0, 0); V[k][6] = u; V[k][7] = v; return k; }
  public void Tri(int a, int b, int c) { F.Add(new[] { a, b, c }); }
  public void Quad(int a, int b, int c, int d) { Tri(a, b, c); Tri(a, c, d); }
  public delegate double[] Sf(double u, double v);   // -> x y z
  // a surface over u, v in 0 .. 1, smooth
  public void Surf(int nu, int nv, Sf f, int col, Func<double, double, double> shade) { Surf(nu, nv, f, (u, v) => col, shade); }
  public void Surf(int nu, int nv, Sf f, Func<double, double, int> col, Func<double, double, double> shade) {
    var id = new int[nu + 1, nv + 1]; double e = 1e-3;
    for (int i = 0; i <= nu; i++) for (int j = 0; j <= nv; j++) { double u = (double)i / nu, v = (double)j / nv; var p = f(u, v); double u2 = Math.Min(1, Math.Max(e, u)), v2 = Math.Min(1 - e, Math.Max(e, v));
      var a = f(Math.Min(1, u2 + e), v2); var b = f(u2 - e, v2); var c = f(u2, v2 + e); var d = f(u2, v2 - e);
      double ax = a[0] - b[0], ay = a[1] - b[1], az = a[2] - b[2], cx = c[0] - d[0], cy = c[1] - d[1], cz = c[2] - d[2]; var n = N(ay * cz - az * cy, az * cx - ax * cz, ax * cy - ay * cx);
      id[i, j] = P(p[0], p[1], p[2], n[0], n[1], n[2], col(u, v), shade == null ? -1 : shade(u, v)); }
    for (int i = 0; i < nu; i++) for (int j = 0; j < nv; j++) Quad(id[i, j], id[i, j + 1], id[i + 1, j + 1], id[i + 1, j]); }
  public void Ball(double rx, double ry, double rz, int seg, int ring, int col) { Surf(seg, ring, (u, v) => { double a = u * 2 * Math.PI, b = v * Math.PI; return new[] { rx * Math.Sin(b) * Math.Cos(a), ry * Math.Cos(b), -rz * Math.Sin(b) * Math.Sin(a) }; }, col, null); Fix(seg, ring); }
  // (a ball's poles have no normal from their own differences: straight up and down)
  void Fix(int seg, int ring) { int n0 = V.Count - (seg + 1) * (ring + 1); var S = N(M[1], M[5], M[9]); for (int i = 0; i <= seg; i++) { int a = n0 + i * (ring + 1), b = a + ring; for (int k = 0; k < 3; k++) { V[a][3 + k] = S[k]; V[b][3 + k] = -S[k]; } } }
  // turned on the lathe: profile r(v), y(v), the radius times m(angle, v)
  public void Lathe(int seg, int ring, Func<double, double> r, Func<double, double> y, Func<double, double, double> m, int col, Func<double, double, double> shade) {
    Surf(seg, ring, (u, v) => { double a = u * 2 * Math.PI, q = r(v) * (m == null ? 1 : m(a, v)); return new[] { q * Math.Cos(a), y(v), -q * Math.Sin(a) }; }, col, shade); }
  public void Torus(double R, double r, double sy, int seg, int ring, int col, double from, double to, Func<double, double> wave) {   // from .. to: the part of the tube's round (degrees, 0 outside, 90 top)
    Surf(seg, ring, (u, v) => { double a = u * 2 * Math.PI, b = (from + (to - from) * v) * Math.PI / 180; double w = 1; if (wave != null) { double k = wave(a); double lo = from + k, hi = to - k; b = (lo + (hi - lo) * v) * Math.PI / 180; }
      double q = R + r * w * Math.Cos(b); return new[] { q * Math.Cos(a), r * sy * Math.Sin(b), q * Math.Sin(a) }; }, col, null); }
  public void Tube(double[][] p, double[] r, int seg, int col) { int n = p.Length - 1;
    Surf(seg, n * 3, (u, v) => { double t = Math.Min(.99999, v) * n; int i = (int)t; double f = t - i; Func<int, double> g = k => { double a = p[Math.Max(0, i - 1)][k], b = p[i][k], c = p[i + 1][k], d = p[Math.Min(n, i + 2)][k]; return .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f * f * f); };
      double q = r[i] + (r[i + 1] - r[i]) * f, x = g(0), y = g(1), z = g(2); double dx = p[i + 1][0] - p[i][0], dy = p[i + 1][1] - p[i][1], dz = p[i + 1][2] - p[i][2]; var D = N(dx, dy, dz); var A = Math.Abs(D[1]) > .9 ? N(0, -D[2], D[1]) : N(-D[2], 0, D[0]); double bx = D[1] * A[2] - D[2] * A[1], by = D[2] * A[0] - D[0] * A[2], bz = D[0] * A[1] - D[1] * A[0];
      double an = -u * 2 * Math.PI, c1 = Math.Cos(an) * q, s1 = Math.Sin(an) * q; return new[] { x + A[0] * c1 + bx * s1, y + A[1] * c1 + by * s1, z + A[2] * c1 + bz * s1 }; }, col, null); }
  // a flat polygon (x, y), convex or star-shaped round (cx, cy), made d thick, its middle swollen by puff
  public void Slab(double[][] q, double cx, double cy, double d, double puff, int col, int side) {
    int n = q.Length; foreach (int s in new[] { 1, -1 }) { for (int i = 0; i < n; i++) { var a = q[i]; var b = q[(i + 1) % n]; var nn = N((b[1] - a[1]) * 0, 0, s); double ux = a[0] - cx, uy = a[1] - cy, vx = b[0] - cx, vy = b[1] - cy;
        double w = ux * vy - uy * vx; double z = puff; double p1 = uy * -z - -z * vy, p2 = -z * vx - ux * -z; nn = N((uy * -z + z * vy), (-z * vx + z * ux), w); if (nn[2] < 0) nn = new[] { -nn[0], -nn[1], -nn[2] };
        int A = P(cx, cy, s * (d / 2 + puff), nn[0], nn[1], s * nn[2], col, .62 + .3 * nn[1] + .12 * nn[0]), B = P(a[0], a[1], s * d / 2, nn[0], nn[1], s * nn[2], col, .5 + .3 * nn[1] + .12 * nn[0]), C = P(b[0], b[1], s * d / 2, nn[0], nn[1], s * nn[2], col, .5 + .3 * nn[1] + .12 * nn[0]); if (s > 0) Tri(A, B, C); else Tri(A, C, B); } }
    for (int i = 0; i < n; i++) { var a = q[i]; var b = q[(i + 1) % n]; double ex = b[1] - a[1], ey = a[0] - b[0]; var nn = N(ex, ey, 0); if (nn[0] * (a[0] - cx) + nn[1] * (a[1] - cy) < 0) nn = new[] { -nn[0], -nn[1], 0.0 };
      int A = P(a[0], a[1], d / 2, nn[0], nn[1], 0, side, -1), B = P(a[0], a[1], -d / 2, nn[0], nn[1], 0, side, -1), C = P(b[0], b[1], -d / 2, nn[0], nn[1], 0, side, -1), D = P(b[0], b[1], d / 2, nn[0], nn[1], 0, side, -1); Quad(A, B, C, D); } }
  // the arc from angle a0 to a1 (degrees) between two radii, d thick: a rind
  public void Arc(double r0, double r1, double a0, double a1, int n, double d, int col) {
    for (int i = 0; i < n; i++) { double a = (a0 + (a1 - a0) * i / n) * Math.PI / 180, b = (a0 + (a1 - a0) * (i + 1) / n) * Math.PI / 180; double[] A = { r0 * Math.Cos(a), r0 * Math.Sin(a) }, B = { r1 * Math.Cos(a), r1 * Math.Sin(a) }, C = { r1 * Math.Cos(b), r1 * Math.Sin(b) }, D = { r0 * Math.Cos(b), r0 * Math.Sin(b) };
      foreach (int s in new[] { 1, -1 }) Quad(P(A[0], A[1], s * d / 2, 0, 0, s, col, .6), P(B[0], B[1], s * d / 2, 0, 0, s, col, .5), P(C[0], C[1], s * d / 2, 0, 0, s, col, .5), P(D[0], D[1], s * d / 2, 0, 0, s, col, .6));
      Quad(P(B[0], B[1], d / 2, Math.Cos(a), Math.Sin(a), 0, col, .45), P(B[0], B[1], -d / 2, Math.Cos(a), Math.Sin(a), 0, col, .45), P(C[0], C[1], -d / 2, Math.Cos(b), Math.Sin(b), 0, col, .45), P(C[0], C[1], d / 2, Math.Cos(b), Math.Sin(b), 0, col, .45));
      if (i == 0) Quad(P(A[0], A[1], d / 2, Math.Sin(a), -Math.Cos(a), 0, col, .5), P(A[0], A[1], -d / 2, Math.Sin(a), -Math.Cos(a), 0, col, .5), P(B[0], B[1], -d / 2, Math.Sin(a), -Math.Cos(a), 0, col, .5), P(B[0], B[1], d / 2, Math.Sin(a), -Math.Cos(a), 0, col, .5));
      if (i == n - 1) Quad(P(D[0], D[1], d / 2, -Math.Sin(b), Math.Cos(b), 0, col, .5), P(D[0], D[1], -d / 2, -Math.Sin(b), Math.Cos(b), 0, col, .5), P(C[0], C[1], -d / 2, -Math.Sin(b), Math.Cos(b), 0, col, .5), P(C[0], C[1], d / 2, -Math.Sin(b), Math.Cos(b), 0, col, .5)); } }
  public string Obj(string name, string tex) { var c = CultureInfo.InvariantCulture; var s = new StringBuilder(); s.Append("mtllib " + name + ".mtl\no " + name + "\nusemtl " + name + "\n");
    // (Unity turns X round when it reads an OBJ: written turned, so that right stays right)
    foreach (var v in V) s.Append(string.Format(c, "v {0:0.#####} {1:0.#####} {2:0.#####}\n", -v[0], v[1], v[2])); foreach (var v in V) s.Append(string.Format(c, "vt {0:0.#####} {1:0.#####}\n", v[6], v[7])); foreach (var v in V) s.Append(string.Format(c, "vn {0:0.####} {1:0.####} {2:0.####}\n", -v[3], v[4], v[5]));
    foreach (var f in F) s.Append(string.Format("f {0}/{0}/{0} {1}/{1}/{1} {2}/{2}/{2}\n", f[0] + 1, f[2] + 1, f[1] + 1)); return s.ToString(); }
}
public static class Props {
  static double Mix(double a, double b, double t) { return a + (b - a) * Math.Max(0, Math.Min(1, t)); }
  static double Ss(double a, double b, double x) { x = Math.Max(0, Math.Min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); }
  // the palette: 24 columns, dark at the bottom, light at the top
  static readonly double[][] C = {
    new double[]{ 214,196,170, 255,252,244 }, new double[]{ 70,132,44, 176,220,96 }, new double[]{ 178,34,38, 255,112,96 }, new double[]{ 206,128,22, 255,224,104 },      // 0 cream 1 leaf 2 berry 3 gold
    new double[]{ 214,96,136, 255,190,208 }, new double[]{ 160,98,46, 236,184,112 }, new double[]{ 206,48,54, 255,124,110 }, new double[]{ 44,116,46, 118,190,88 },        // 4 pink 5 dough 6 melon 7 rind
    new double[]{ 214,222,170, 250,252,224 }, new double[]{ 40,24,20, 96,62,48 }, new double[]{ 34,82,44, 104,168,84 }, new double[]{ 104,64,34, 200,142,86 },             // 8 white rind 9 seed 10 pine 11 wood
    new double[]{ 128,104,74, 216,196,152 }, new double[]{ 168,16,40, 255,96,112 }, new double[]{ 16,120,72, 112,232,164 }, new double[]{ 40,112,190, 150,214,255 },       // 12 rope 13 ruby 14 emerald 15 sky
    new double[]{ 60,40,30, 110,78,56 }, new double[]{ 96,150,96, 206,240,214 }, new double[]{ 226,170,40, 255,244,170 }, new double[]{ 96,94,96, 186,180,172 },       // 16 soil 17 pine tip 18 seed yellow 19 stone
    new double[]{ 255,190,90, 255,232,170 }, new double[]{ 255,96,80, 255,160,140 }, new double[]{ 110,200,120, 190,250,190 }, new double[]{ 110,180,255, 190,226,255 } };  // 20 .. 23 bulbs
  public static void Palette(string file) { int cw = 8, h = 64; var b = new Bitmap(24 * cw, h); for (int c = 0; c < 24; c++) for (int y = 0; y < h; y++) { double t = 1 - (y + .5) / h; var q = C[c]; Func<int, int> k = i => (int)Mix(q[i], q[i + 3], t); for (int x = 0; x < cw; x++) b.SetPixel(c * cw + x, y, Color.FromArgb(255, k(0), k(1), k(2))); } b.Save(file, ImageFormat.Png); }
  static double[][] StarQ(double R, double r, double y0) { var q = new double[10][]; for (int i = 0; i < 10; i++) { double a = Math.PI / 2 + i * Math.PI / 5, k = i % 2 == 0 ? R : r; q[i] = new[] { k * Math.Cos(a), y0 + k * Math.Sin(a) }; } return q; }
  // the garland: half its width, the heights of its ropes, how far they sag (FMClient A.GAR holds the same numbers)
  const double GW = 2.5, SAG = .16; static readonly double[] Ropes = { 3.05, 2.2, 1.35 };
  static void Coil(Mesh3 m, double R, double r, int col) { m.Surf(28, 6, (u, v) => { double a = u * 2 * Math.PI, b = v * 2 * Math.PI, q = R + r * Math.Cos(b); return new[] { q * Math.Cos(a), r * Math.Sin(b), -q * Math.Sin(a) }; }, col, (u, v) => .5 + .35 * Math.Sin(u * 2 * Math.PI * 12 + v * 2 * Math.PI)); }
  static void Face(Mesh3 m, double y, double z, double s) { foreach (int k in new[] { -1, 1 }) { m.Id(); m.T(k * .055 * s, y, z); m.Ball(.016 * s, .022 * s, .01, 8, 6, 9); } }
  public static Mesh3 Make(string id) {
    var m = new Mesh3(); double pi = Math.PI; if (id == "garland") m.ColU = c => { int k = Array.IndexOf(PlankCols, c); if (c == 0) k = 0; if (k < 0) throw new Exception("colour " + c + " is not in PlankTex"); return (k * 80 + 40) / 1024.0; };
    if (id == "pin_sprout") {
      m.Tube(new[] { new[] { .015, -.04, 0 }, new[] { -.01, .08, 0.0 }, new[] { 0, .2, 0.0 } }, new[] { .03, .024, .018 }, 10, 1);
      foreach (int s in new[] { -1, 1 }) { m.Id(); m.T(0, .19, 0).RY(s < 0 ? 180 : 0).RZ(24); double w = s < 0 ? .3 : .27;
        foreach (int f in new[] { 0, 1 }) m.Surf(14, 8, (u, v) => { double x = u * w, half = .088 * Math.Pow(Math.Sin(pi * Math.Pow(u, .8)), .7), z = (v * 2 - 1) * half; double y = .05 * Math.Sin(pi * u) + .03 * (z / .09) * (z / .09) * Math.Sin(pi * u) - .05 * u * u; return f == 0 ? new[] { x, y, z } : new[] { x, y - .02 * Math.Sin(pi * u) * (1 - Math.Abs(v * 2 - 1)), -z }; }, 1, (u, v) => (f == 0 ? .55 : .2) + .4 * Math.Abs(v * 2 - 1) - (Math.Abs(v - .5) < .05 ? .25 : 0)); }
    } else if (id == "pin_berry") {
      Func<double, double> r = v => .185 * Math.Pow(Math.Sin(pi * Math.Pow(Math.Min(1, v), .62)), .72) + 0, y = v => -.03 + .33 * v;
      m.Lathe(24, 14, r, y, null, 2, (u, v) => .25 + .6 * v);
      for (int k = 0; k < 4; k++) { double v = .22 + k * .17; int n = new[] { 6, 9, 10, 9 }[k]; for (int i = 0; i < n; i++) { double a = 2 * pi * (i + .5 * (k % 2)) / n; m.Id(); m.RY(a * 180 / pi).T(r(v) * .985, y(v), 0).RZ(20 - 60 * (v - .4)); m.Ball(.008, .016, .01, 6, 4, 18); } }
      for (int i = 0; i < 7; i++) { m.Id(); m.T(0, .295, 0).RY(i * 360 / 7.0).RZ(-14); m.Surf(6, 4, (u, v) => new[] { u * .16, .02 + .03 * Math.Sin(pi * u) - .05 * u * u, (v * 2 - 1) * .05 * Math.Pow(Math.Sin(pi * Math.Min(1, .25 + .75 * u)), .8) }, 1, (u, v) => .35 + .5 * u); }
      m.Id(); m.Tube(new[] { new[] { 0, .29, 0.0 }, new[] { .008, .34, 0 }, new[] { .035, .385, 0 } }, new[] { .02, .016, .016 }, 8, 1);
    } else if (id == "pin_cream") {
      m.Lathe(40, 34, v => .235 * Math.Pow(1 - v, .62) * (v < .06 ? .86 + v * 2.3 : 1), v => -.03 + .33 * v, (a, v) => 1 + .15 * (1 - v * .4) * Math.Sin(a - v * 2 * pi * 2.7) , 0, (u, v) => .42 + .5 * v + .22 * Math.Sin(u * 2 * pi - v * 2 * pi * 2.7));
      m.Id(); m.T(0, .335, 0); m.Ball(.07, .066, .07, 16, 10, 13); m.Id(); m.Tube(new[] { new[] { 0, .39, 0.0 }, new[] { .015, .45, 0 }, new[] { .06, .5, 0 } }, new[] { .009, .008, .01 }, 6, 11);
    } else if (id == "pin_melon") {
      var q = new List<double[]>(); q.Add(new[] { 0, .45 }); double R = .43, half = 33; for (int i = 0; i <= 8; i++) { double a = (270 - half + 2 * half * i / 8.0) * pi / 180; q.Add(new[] { R * Math.Cos(a), .45 + R * Math.Sin(a) }); }
      m.Slab(q.ToArray(), 0, .2, .13, .015, 6, 6); m.Id(); m.T(0, .45, 0); m.Arc(.42, .455, 270 - half, 270 + half, 10, .14, 8); m.Arc(.45, .5, 270 - half, 270 + half, 10, .15, 7);
      foreach (var s in new[] { new[] { 0, .3 }, new[] { -.075, .2 }, new[] { .075, .2 }, new[] { 0, .13 }, new[] { -.13, .1 }, new[] { .13, .1 } }) foreach (int f in new[] { -1, 1 }) { m.Id(); m.T(s[0], s[1], f * .074); m.Ball(.013, .024, .01, 8, 5, 9); }
    } else if (id == "pin_crown") {
      Func<double, double> top = a => { double t = (a / (2 * pi) * 6) % 1; double k = 1 - Math.Abs(t * 2 - 1); return .085 + .125 * k; };
      foreach (int f in new[] { 0, 1 }) m.Surf(72, 4, (u, v) => { double a = u * 2 * pi, y = v * top(a), r = (f == 0 ? .19 : .168) + .12 * y; return new[] { r * Math.Cos(a), y, (f == 0 ? -1 : -1) * r * Math.Sin(a) }; }, 3, (u, v) => (f == 0 ? .45 : .15) + .4 * v + .12 * Math.Cos(u * 4 * pi));
      m.Id(); m.Surf(72, 1, (u, v) => { double a = u * 2 * pi, y = top(a), r = (v < .5 ? .19 : .168) + .12 * y; return new[] { r * Math.Cos(a), y, -r * Math.Sin(a) }; }, 3, (u, v) => .95);
      m.Id(); m.T(0, .012, 0); m.Torus(.185, .02, 1, 36, 8, 3, 0, 360, null); m.Id(); m.T(0, .075, 0); m.Torus(.192, .009, 1, 36, 6, 3, 0, 360, null);
      for (int i = 0; i < 6; i++) { double a = (i + .5) * 60; m.Id(); m.RY(a).T(.215, .225, 0); m.Ball(.026, .026, .026, 10, 8, 3); m.Id(); m.RY(a).T(.197, .045, 0); m.Ball(.012, .021, .018, 8, 6, new[] { 13, 14, 15 }[i % 3]); }
    } else if (id == "pin_donut") {
      m.T(0, .06, 0).RX(8); var k0 = (double[])m.M.Clone(); m.Torus(.15, .078, .82, 40, 12, 5, 0, 360, null); m.Torus(.15, .084, .88, 40, 10, 4, -8, 188, a => 14 + 10 * Math.Sin(a * 5) + 6 * Math.Sin(a * 8 + 1));
      int[] sp = { 0, 15, 18, 14, 13 }; for (int i = 0; i < 22; i++) { double a = i * 137.5, b = 90 + 46 * Math.Sin(i * 2.4); m.M = (double[])k0.Clone(); m.RY(a).T(.15 + .086 * Math.Cos(b * pi / 180), .086 * .88 * Math.Sin(b * pi / 180), 0).RZ(b - 90).RY(i * 71); m.Ball(.017, .007, .007, 6, 4, sp[i % 5]); }
    } else if (id == "pin_ribbon") {
      foreach (int s in new[] { -1, 1 }) { m.Id(); m.T(0, .09, 0).RY(s < 0 ? 180 : 0).RZ(12);
        foreach (int f in new[] { 0, 1 }) m.Surf(16, 14, (u, v) => { double a = v * 2 * pi, w = Math.Pow(Math.Sin(pi * Math.Pow(u, 1.35) * .93), .8); double k = f == 0 ? 1 : .8; return new[] { .015 + u * .25, (.105 * w * k + .012) * Math.Cos(a), -(.06 * w * k + .014) * Math.Sin(a) }; }, 4, (u, v) => (f == 0 ? .5 : .1) + .38 * Math.Cos(v * 2 * pi) + .1 * u);
        m.Id(); m.T(s * .03, .07, .02).RZ(s * 24).RX(8); m.Surf(6, 8, (u, v) => new[] { (v * 2 - 1) * (.03 + .045 * u), -u * .2 - (Math.Abs(v - .5) < .1 && u > .99 ? -.045 : 0), .014 * Math.Sin(v * pi) + .012 * Math.Sin(u * 5) }, 4, (u, v) => .62 - .3 * u + .12 * Math.Sin(v * pi)); }
      m.Id(); m.T(0, .09, .006); m.Ball(.05, .056, .055, 14, 10, 4);
    } else if (id == "pin_star") { m.Slab(StarQ(.23, .125, .19), 0, .19, .07, .06, 3, 3); Face(m, .2, .086, 1.05); Face(m, .2, -.086, 1.05);
    } else if (id == "garland") {
      // two round log posts with a knotted rope and stones at the foot, a log across the top, three ropes between them (2026-12-24, user:
      // "장식용 트리말고 캠핑장과 어울리는 오브젝트")
      foreach (int s in new[] { -1, 1 }) { double X = s * GW; Func<double, double, double> bark = (a, v) => 1 + .035 * Math.Sin(a * 3 + v * 5 + s) + .02 * Math.Sin(a * 7 - v * 9);
        m.Id(); m.T(X, -.05, 0); m.Lathe(22, 12, v => .185 - .02 * v, v => 3.75 * v, bark, 11, (u, v) => .42 + .2 * Math.Sin(u * 2 * pi * 9 + Math.Sin(v * 11) * 1.2) + .16 * v);
        m.Id(); m.T(X, 3.7, 0); m.Ball(.166, .03, .166, 20, 6, 5); m.Id(); m.T(X, 3.727, 0); m.Torus(.09, .008, 1, 20, 5, 11, 0, 360, null);
        foreach (double y in Ropes) foreach (double d in new[] { -.045, .035 }) { m.Id(); m.T(X, y + d, 0); Coil(m, .19, .034, 12); }
        int i = 0; foreach (var q in new[] { new[] { .27, .1, .15 }, new[] { -.22, .2, .13 }, new[] { .1, -.27, .14 }, new[] { -.2, -.16, .12 }, new[] { .02, .29, .1 } }) { m.Id(); m.T(X + q[0], .04, q[1]).RY(i * 50).RX(8); m.Ball(q[2] * 1.25, q[2] * .85, q[2], 10, 7, 19); i++; }
        for (int k = 0; k < 3; k++) { m.Id(); m.T(X, 1.0 + k * .16, 0).RY(s * 60 + k * 75 + 180).T(.17, 0, 0).RZ(28 + 10 * k); m.Surf(6, 4, (u, v) => new[] { u * .24, .05 * Math.Sin(pi * u), (v * 2 - 1) * .07 * Math.Pow(Math.Sin(pi * Math.Min(1, .12 + .88 * u)), .8) }, 1, (u, v) => .35 + .5 * u); } }
      m.Id(); m.T(0, 3.52, .0).RZ(90); m.T(0, -GW - .55, 0); m.Lathe(16, 14, v => .115 + .012 * Math.Sin(v * 9), v => (2 * GW + 1.1) * v, null, 11, (u, v) => .45 + .2 * Math.Sin(u * 2 * pi * 6 + Math.Sin(v * 14)) + .1 * Math.Cos(u * 2 * pi));
      foreach (int s in new[] { -1, 1 }) { m.Id(); m.T(s * (GW + .55), 3.52, 0).RZ(90); m.Ball(.112, .02, .112, 14, 5, 5); foreach (int d in new[] { -1, 1 }) { m.Id(); m.T(s * GW, 3.52, 0).RZ(45 * d); Coil(m, .21, .032, 12); } }
      // the wall of seven planks behind the charms, each a little before or behind the next, a ledge below, a batten at both ends (picture: PlankTex)
      double B0 = .42, B1 = 3.4, BW = GW - .1; for (int k = 0; k < 7; k++) { double y0 = B0 + (B1 - B0) * k / 7 + .008, y1 = B0 + (B1 - B0) * (k + 1) / 7 - .008, z1 = -.02 + .014 * Math.Sin(k * 2.4 + 1), z0 = z1 - .07; m.Id();
        Func<double, double> U = x => (400 + 624 * (x + BW) / (2 * BW)) / 1024, Vv = y => (y - B0) / (B1 - B0);
        m.Quad(m.UV(-BW, y0, z1, 0, 0, 1, U(-BW), Vv(y0)), m.UV(BW, y0, z1, 0, 0, 1, U(BW), Vv(y0)), m.UV(BW, y1, z1, 0, 0, 1, U(BW), Vv(y1)), m.UV(-BW, y1, z1, 0, 0, 1, U(-BW), Vv(y1)));
        m.Quad(m.UV(BW, y0, z0, 0, 0, -1, U(BW), Vv(y0)), m.UV(-BW, y0, z0, 0, 0, -1, U(-BW), Vv(y0)), m.UV(-BW, y1, z0, 0, 0, -1, U(-BW), Vv(y1)), m.UV(BW, y1, z0, 0, 0, -1, U(BW), Vv(y1)));
        m.Quad(m.P(-BW, y1, z1, 0, 1, 0, 11, .8), m.P(BW, y1, z1, 0, 1, 0, 11, .8), m.P(BW, y1, z0, 0, 1, 0, 11, .7), m.P(-BW, y1, z0, 0, 1, 0, 11, .7)); m.Quad(m.P(-BW, y0, z0, 0, -1, 0, 11, .1), m.P(BW, y0, z0, 0, -1, 0, 11, .1), m.P(BW, y0, z1, 0, -1, 0, 11, .1), m.P(-BW, y0, z1, 0, -1, 0, 11, .1)); }
      Action<double, double, double, double, double, double, double> box = (x0, x1, y0, y1, z0, z1, t) => { m.Id(); m.Quad(m.P(x0, y0, z1, 0, 0, 1, 11, t), m.P(x1, y0, z1, 0, 0, 1, 11, t), m.P(x1, y1, z1, 0, 0, 1, 11, t + .1), m.P(x0, y1, z1, 0, 0, 1, 11, t + .1)); m.Quad(m.P(x0, y1, z1, 0, 1, 0, 11, t + .3), m.P(x1, y1, z1, 0, 1, 0, 11, t + .3), m.P(x1, y1, z0, 0, 1, 0, 11, t + .3), m.P(x0, y1, z0, 0, 1, 0, 11, t + .3));
        m.Quad(m.P(x1, y0, z0, 0, 0, -1, 11, t), m.P(x0, y0, z0, 0, 0, -1, 11, t), m.P(x0, y1, z0, 0, 0, -1, 11, t), m.P(x1, y1, z0, 0, 0, -1, 11, t)); foreach (int q in new[] { 0, 1 }) { double X = q == 0 ? x0 : x1; int n = q == 0 ? -1 : 1; m.Quad(m.P(X, y0, z0, n, 0, 0, 11, t), m.P(X, y0, z1, n, 0, 0, 11, t), m.P(X, y1, z1, n, 0, 0, 11, t), m.P(X, y1, z0, n, 0, 0, 11, t)); } };
      box(-BW, BW, B0 - .1, B0, -.12, .16, .35); foreach (int s in new[] { -1, 1 }) box(s * (BW - .2) - .07, s * (BW - .2) + .07, B0, B1, -.16, -.09, .3);
      foreach (double y in Ropes) { var p = new double[13][]; var r = new double[13]; for (int i = 0; i < 13; i++) { double t = i / 12.0; p[i] = new[] { (2 * t - 1) * (GW - .12), y - SAG * (1 - (2 * t - 1) * (2 * t - 1)), .13 }; r[i] = .027; } m.Id(); m.Tube(p, r, 7, 12); }
    } else if (id == "garlandlights") {   // little lamps between the charms and along the log
      foreach (double y in Ropes) for (int i = 0; i <= 8; i++) { double t = (i + .0) / 8 * .94 + .03, x = (2 * t - 1); m.Id(); m.T(x * (GW - .12), y - SAG * (1 - x * x) - .055, .15); m.Ball(.04, .052, .04, 8, 6, 20); }
      for (int i = 0; i < 10; i++) { double t = i / 9.0; m.Id(); m.T((2 * t - 1) * (GW - .3), 3.36 - .05 * Math.Sin(i * 2.1), .1); m.Ball(.045, .06, .045, 8, 6, 20 + (i % 3 == 1 ? 1 : 0)); }
    } else if (id == "garlandglow") {   // what the lamps throw on the wall by night: one card of added light between it and the charms (before them it covered their colours)
      m.Quad(m.UV(-2.45, .45, .06, 0, 0, 1, 0, 0), m.UV(2.45, .45, .06, 0, 0, 1, 1, 0), m.UV(2.45, 3.6, .06, 0, 0, 1, 1, 1), m.UV(-2.45, 3.6, .06, 0, 0, 1, 0, 1));
    } else if (id == "ray") {   // a shaft of light, 1 wide, 1 high, standing; two crossed cards
      foreach (int r in new[] { 0, 1 }) { m.Id(); m.RY(r * 60 - 30); int a = m.UV(-.5, 0, 0, 0, 1, 0, 0, 0), b = m.UV(.5, 0, 0, 0, 1, 0, 1, 0), c = m.UV(.5, 1, 0, 0, 1, 0, 1, 1), d = m.UV(-.5, 1, 0, 0, 1, 0, 0, 1); m.Quad(a, b, c, d); }
    } else if (id == "fx_long") {   // on the ground: starts at the thing (z 0), 1 long away from the fire (z +1), 1 wide
      int a = m.UV(-.5, 0, 0, 0, 1, 0, 0, 0), b = m.UV(.5, 0, 0, 0, 1, 0, 1, 0), c = m.UV(.5, 0, 1, 0, 1, 0, 1, 1), d = m.UV(-.5, 0, 1, 0, 1, 0, 0, 1); m.Quad(a, b, c, d);
    } else if (id.StartsWith("fx_paw")) {   // flat on the ground, 1 x 1, the toes toward z +
      int a = m.UV(-.5, 0, -.5, 0, 1, 0, 0, 0), b = m.UV(.5, 0, -.5, 0, 1, 0, 1, 0), c = m.UV(.5, 0, .5, 0, 1, 0, 1, 1), d = m.UV(-.5, 0, .5, 0, 1, 0, 0, 1); m.Quad(a, b, c, d);
    } else if (id == "spark") {   // a light in the air: three crossed cards of glow
      m.S(1, 1, 1); for (int r = 0; r < 3; r++) { m.Id(); if (r == 1) m.RY(90); if (r == 2) m.RX(90); int a = m.UV(-.5, -.5, 0, 0, 1, 0, 0, 0), b = m.UV(.5, -.5, 0, 0, 1, 0, 1, 0), c = m.UV(.5, .5, 0, 0, 1, 0, 1, 1), d = m.UV(-.5, .5, 0, 0, 1, 0, 0, 1); m.Quad(a, b, c, d); } }
    return m; }
  // a charm: its picture as a piece of painted wood. The front swells from the edge inward, the cut edge is bare wood, a clothespin holds it on the rope.
  // Writes its picture too: the white line round it turned to pale wood, a patch of bare wood in a corner nobody sees
  public static Mesh3 Charm(string src, string png) {
    var b = new Bitmap(src); int W = 128; var A = new double[W + 2, W + 2]; var In = new bool[W + 2, W + 2]; for (int y = 0; y < W; y++) for (int x = 0; x < W; x++) { A[x + 1, y + 1] = b.GetPixel(x, y).A; In[x + 1, y + 1] = A[x + 1, y + 1] >= 128; }
    // how far inside
    var D = new double[W + 2, W + 2]; for (int y = 0; y < W + 2; y++) for (int x = 0; x < W + 2; x++) D[x, y] = In[x, y] ? 1e3 : 0;
    for (int y = 1; y <= W; y++) for (int x = 1; x <= W; x++) D[x, y] = Math.Min(D[x, y], Math.Min(Math.Min(D[x - 1, y], D[x, y - 1]) + 1, Math.Min(D[x - 1, y - 1], D[x + 1, y - 1]) + 1.414));
    for (int y = W; y >= 1; y--) for (int x = W; x >= 1; x--) D[x, y] = Math.Min(D[x, y], Math.Min(Math.Min(D[x + 1, y], D[x, y + 1]) + 1, Math.Min(D[x + 1, y + 1], D[x - 1, y + 1]) + 1.414));
    var E = (double[,])D.Clone(); for (int k = 0; k < 4; k++) { var Q = (double[,])E.Clone(); for (int y = 1; y <= W; y++) for (int x = 1; x <= W; x++) E[x, y] = (Q[x, y] * 2 + Q[x - 1, y] + Q[x + 1, y] + Q[x, y - 1] + Q[x, y + 1]) / 6; }
    Func<double, double, double> hi = (px, py) => { px = Math.Max(0, Math.Min(W, px + .5)); py = Math.Max(0, Math.Min(W, py + .5)); int i = (int)px, j = (int)py; double f = px - i, g = py - j; double d = (E[i, j] * (1 - f) + E[i + 1, j] * f) * (1 - g) + (E[i, j + 1] * (1 - f) + E[i + 1, j + 1] * f) * g; double q = 1 - Math.Min(1, d / 15); return .062 * Math.Sqrt(1 - q * q); };
    // where it hangs: the highest point near the middle
    int ty = W, sx = 0, sn = 0; for (int y = 1; y <= W && sn == 0; y++) for (int x = 44; x <= 86; x++) if (In[x, y]) { ty = y - 1; sx += x - 1; sn++; } double hx = sn > 0 ? sx / (double)sn + .5 : 64;
    double U = .52 / W; Func<double, double> X = px => (px - hx) * U, Y = py => -.03 - (py - ty) * U; var m = new Mesh3(); double zf = .02;
    int N = 16, c = W / N; var id = new int[N + 1, N + 1]; for (int i = 0; i <= N; i++) for (int j = 0; j <= N; j++) id[i, j] = -1; var used = new bool[N, N];
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) for (int y = 0; y < c; y++) for (int x = 0; x < c; x++) if (A[i * c + x + 1, j * c + y + 1] > 8) used[i, j] = true;
    Func<int, int, int> vt = (i, j) => { if (id[i, j] < 0) { double px = i * c, py = j * c; double gx = (hi(px + 2, py) - hi(px - 2, py)) / (4 * U), gy = (hi(px, py + 2) - hi(px, py - 2)) / (4 * U); double l = Math.Sqrt(gx * gx + gy * gy + 1); id[i, j] = m.UV(X(px), Y(py), zf + hi(px, py), -gx / l, gy / l, 1 / l, px / W, 1 - py / W); } return id[i, j]; };
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (used[i, j]) m.Quad(vt(i, j + 1), vt(i + 1, j + 1), vt(i + 1, j), vt(i, j));
    // the bare patch: the largest free corner
    int cs = 0, cx = 0, cy = 0; foreach (int z in new[] { 1, 2, 3 }) foreach (int a in new[] { 0, 1 }) foreach (int e in new[] { 0, 1 }) { bool ok = true; for (int i = 0; i < z; i++) for (int j = 0; j < z; j++) if (used[a == 0 ? i : N - 1 - i, e == 0 ? j : N - 1 - j]) ok = false; if (ok && z > cs) { cs = z; cx = a == 0 ? 0 : W - z * c; cy = e == 0 ? 0 : W - z * c; } }
    if (cs == 0) throw new Exception("no free corner in " + src); int S = cs * c; double us = (cx + S * .25) / W, up = (cx + S * .75) / W, vm = 1 - (cy + S * .5) / W;
    // the edge, walked round pixel by pixel, smoothed, then only the points it needs
    var next = new Dictionary<int, List<int>>(); Action<int, int, int, int> ed = (x0, y0, x1, y1) => { int k = y0 * 200 + x0; if (!next.ContainsKey(k)) next[k] = new List<int>(); next[k].Add(y1 * 200 + x1); };
    for (int y = 1; y <= W; y++) for (int x = 1; x <= W; x++) if (In[x, y]) { int p = x - 1, q = y - 1; if (!In[x, y - 1]) ed(p + 1, q, p, q); if (!In[x - 1, y]) ed(p, q, p, q + 1); if (!In[x, y + 1]) ed(p, q + 1, p + 1, q + 1); if (!In[x + 1, y]) ed(p + 1, q + 1, p + 1, q); }
    while (next.Count > 0) { int k0 = -1; foreach (var k in next.Keys) { k0 = k; break; } var L = new List<double[]>(); int at = k0; while (next.ContainsKey(at)) { L.Add(new double[] { at % 200, at / 200 }); var o = next[at]; int to = o[o.Count - 1]; o.RemoveAt(o.Count - 1); if (o.Count == 0) next.Remove(at); at = to; }
      if (L.Count < 26) continue; int n = L.Count; for (int k = 0; k < 6; k++) { var R = new List<double[]>(); for (int i = 0; i < n; i++) { var a = L[(i + n - 1) % n]; var p = L[i]; var d = L[(i + 1) % n]; R.Add(new[] { (a[0] + 2 * p[0] + d[0]) / 4, (a[1] + 2 * p[1] + d[1]) / 4 }); } L = R; }
      var keep = new List<int>(); int from = 0; keep.Add(0); for (int i = 2; i <= n; i++) { bool ok = i - from <= 16; var a = L[from]; var d = L[i % n]; double lx = d[0] - a[0], ly = d[1] - a[1], ll = Math.Sqrt(lx * lx + ly * ly) + 1e-6; for (int j = from + 1; ok && j < i; j++) if (Math.Abs((L[j][0] - a[0]) * ly - (L[j][1] - a[1]) * lx) / ll > .7) ok = false; if (!ok) { from = i - 1; keep.Add(from); } }
      int K = keep.Count; if (K < 3) continue; var F0 = new int[K]; var B0 = new int[K]; for (int i = 0; i < K; i++) { var a = L[keep[(i + K - 1) % K]]; var p = L[keep[i]]; var d = L[keep[(i + 1) % K]]; double tx = d[0] - a[0], t2 = d[1] - a[1], l = Math.Sqrt(tx * tx + t2 * t2) + 1e-6; double nx = -t2 / l, ny = tx / l;   // (outward, y down)
        double ox = p[0] + nx * .35, oy = p[1] + ny * .35; F0[i] = m.UV(X(ox), Y(oy), zf + .004, nx, -ny, 0, us, vm); B0[i] = m.UV(X(ox), Y(oy), -.045, nx, -ny, 0, us, vm); }
      for (int i = 0; i < K; i++) { int j = (i + 1) % K; m.Quad(B0[i], B0[j], F0[j], F0[i]); } }
    // the clothespin
    foreach (int sd in new[] { 0, 1 }) { double z0 = sd == 0 ? .03 : -.075, z1 = sd == 0 ? .075 : -.03, w = .026, y0 = -.115, y1 = .05; double[][] q = { new[] { -w, y0 }, new[] { w, y0 }, new[] { w, y1 }, new[] { -w, y1 } }; m.Quad(m.UV(-w, y0, z1, 0, 0, 1, up, vm), m.UV(w, y0, z1, 0, 0, 1, up, vm), m.UV(w, y1, z1, 0, 0, 1, up, vm), m.UV(-w, y1, z1, 0, 0, 1, up, vm));
      for (int i = 0; i < 4; i++) { var a = q[i]; var d = q[(i + 1) % 4]; double nx = Math.Sign(d[1] - a[1]), ny = -Math.Sign(d[0] - a[0]); m.Quad(m.UV(a[0], a[1], z1, nx, ny, 0, up, vm), m.UV(a[0], a[1], z0, nx, ny, 0, up, vm), m.UV(d[0], d[1], z0, nx, ny, 0, up, vm), m.UV(d[0], d[1], z1, nx, ny, 0, up, vm)); } }
    var o2 = new Bitmap(W, W, PixelFormat.Format32bppArgb); for (int y = 0; y < W; y++) for (int x = 0; x < W; x++) { var p = b.GetPixel(x, y); double r = p.R, g = p.G, e = p.B; double lo = Math.Min(r, Math.Min(g, e)); double k = Ss(6.5, 4, D[x + 1, y + 1]) * Ss(185, 235, lo); r = Mix(r, 240, k); g = Mix(g, 206, k); e = Mix(e, 152, k); o2.SetPixel(x, y, Color.FromArgb(p.A, (int)r, (int)g, (int)e)); }
    for (int y = 0; y < S; y++) for (int x = 0; x < S; x++) o2.SetPixel(cx + x, cy + y, x < S / 2 ? Color.FromArgb(255, 178, 118, 64) : Color.FromArgb(255, 236, 200, 146));
    o2.Save(png, ImageFormat.Png); b.Dispose(); return m; }
  static double Hs(int x, int y) { unchecked { uint h = (uint)(x * 374761393 + y * 668265263); h = (h ^ (h >> 13)) * 1274126177; return ((h ^ (h >> 16)) & 0xffffff) / (double)0xffffff; } }
  static double Ns(double x, double y) { int i = (int)Math.Floor(x), j = (int)Math.Floor(y); double f = x - i, g = y - j; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); return (Hs(i, j) * (1 - f) + Hs(i + 1, j) * f) * (1 - g) + (Hs(i, j + 1) * (1 - f) + Hs(i + 1, j + 1) * f) * g; }
  // the garland's picture: its five colours in columns of 80 px at the left (wide, so that they do not run into each other when small), the seven planks painted at x 400 .. 1024
  static readonly int[] PlankCols = { 11, 12, 19, 1, 5 };
  public static void PlankTex(string file) { int H = 512; var b = new Bitmap(1024, H); for (int c = 0; c < 5; c++) for (int y = 0; y < H; y++) { double t = 1 - (y + .5) / H; var q = C[PlankCols[c]]; var k = Color.FromArgb(255, (int)Mix(q[0], q[3], t), (int)Mix(q[1], q[4], t), (int)Mix(q[2], q[5], t)); for (int x = 0; x < 80; x++) b.SetPixel(c * 80 + x, y, k); }
    double ph = H / 7.0; for (int y = 0; y < H; y++) for (int x = 0; x < 624; x++) { int p = (int)(y / ph); double v = y - p * ph; double tone = Hs(p, 77); double cut = 150 + 330 * Hs(p, 5); int half = x < cut ? 0 : 1; tone = .6 * tone + .4 * Hs(p, 90 + half);
      // one or two knots a plank; the grain runs round them
      double bend = 0, ring = 0; for (int k = 0; k < 2; k++) { double kx = 60 + 500 * Hs(p * 3 + k, 11), ky = ph * (.3 + .4 * Hs(p * 3 + k, 12)), dx = (x - kx) / 17, dy = (v - ky) / 8.5, d = Math.Sqrt(dx * dx + dy * dy); if (Hs(p * 3 + k, 13) < .4) continue; bend += 11 * Math.Sign(v - ky) * Math.Exp(-(x - kx) * (x - kx) / 1100) * Math.Exp(-Math.Abs(v - ky) / 22); if (d < 1.15) ring = Math.Max(ring, (.55 + .45 * Math.Sin(d * 11)) * Ss(1.15, .75, d)); }
      double yy = v - bend + 5 * Ns(x / 130.0 + p * 9 + half * 5, p); double gr = Ns(x / 85.0 + p * 31 + half * 13, yy / 4.2) * .55 + Ns(x / 34.0 + p * 17, yy / 1.9) * .3 + Ns(x / 9.0, yy / 1.2) * .15;
      double sh = .8 + .1 * tone + .3 * (gr - .5) - .22 * ring; sh *= 1 - .5 * Ss(5, 0, v) * 0 - .42 * Ss(ph - 7, ph, v); sh += .13 * Ss(6, 1.5, v) * Ss(0, 1.5, v); if (v < 1.2) sh *= .5; if (Math.Abs(x - cut) < 1.4) sh *= .5; else if (x > cut && x - cut < 4) sh += .07;
      foreach (double nx in new[] { 14.0, cut - 12, cut + 13, 610 }) foreach (double ny in new[] { ph * .28, ph * .72 }) { double d = Math.Sqrt((x - nx) * (x - nx) + (v - ny) * (v - ny)); if (d < 3) sh *= .45; else if (d < 4.2 && v > ny) sh += .1; }
      sh *= .8 + .2 * Ss(0, 46, x) * Ss(624, 578, x); sh *= .84 + .16 * Ss(0, 50, y);
      b.SetPixel(400 + x, y, Color.FromArgb(255, (int)Math.Min(255, Mix(214, 226, tone) * sh), (int)Math.Min(255, Mix(150, 166, tone) * sh), (int)Math.Min(255, Mix(92, 104, tone) * sh))); }
    b.Save(file, ImageFormat.Png); }
  // the paw print: the picture of the attendance sheet, k of its strength; what is clear is brown too, so no light edge shows when it is small
  public static void PawTex(string sheet, string file, double k) { int W = 256; var b = new Bitmap(W, W, PixelFormat.Format32bppArgb);
    using (var s = new Bitmap(sheet)) using (var g = Graphics.FromImage(b)) { g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality; g.DrawImage(s, new Rectangle(4, 4, W - 8, W - 8), new Rectangle(704, 840, 160, 160), GraphicsUnit.Pixel); }
    for (int y = 0; y < W; y++) for (int x = 0; x < W; x++) { var p = b.GetPixel(x, y); b.SetPixel(x, y, p.A == 0 ? Color.FromArgb(0, 104, 70, 38) : Color.FromArgb((int)Math.Round(p.A * k), p.R, p.G, p.B)); }
    b.Save(file, ImageFormat.Png); b.Dispose(); }
  // pictures of the light: ray (soft sides, thin streaks, gone at both ends), long (a shadow that fades), spark (a bright middle and its glow)
  public static void Tex(string id, string file) { int w = 64, h = 64; if (id == "ray") { w = 128; h = 128; } var L = new List<double[]>(); if (id == "garlandglow") { w = 512; h = 256; foreach (double y in Ropes) for (int i = 0; i <= 8; i++) { double x = 2 * (i / 8.0 * .94 + .03) - 1; L.Add(new[] { x * (GW - .12), y - SAG * (1 - x * x) - .055 }); } for (int i = 0; i < 10; i++) L.Add(new[] { (2 * i / 9.0 - 1) * (GW - .3), 3.36 - .05 * Math.Sin(i * 2.1) }); } var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { double u = (x + .5) / w, v = 1 - (y + .5) / h, a = 0; double[] c = { 255, 255, 255 };
      if (id == "garlandglow") { double X = -2.45 + 4.9 * u, Y = .45 + 3.15 * v; foreach (var p in L) { double d = (X - p[0]) * (X - p[0]) + (Y - p[1]) * (Y - p[1]); a += .34 * Math.Exp(-d / .022) + .36 * Math.Exp(-d / .15); } a = Math.Min(1, a) * Ss(0, .07, u) * Ss(1, .93, u) * Ss(0, .1, v) * Ss(1, .94, v); b.SetPixel(x, y, Color.FromArgb(255, (int)(255 * a), (int)(172 * a), (int)(86 * a))); }
      else if (id == "ray") { double q = (u - .5) * 2; double wide = .55 + .45 * (1 - v); a = Math.Pow(Math.Max(0, 1 - Math.Abs(q) / wide), 1.4); a *= .72 + .28 * Math.Sin(u * 31 + 1) * Math.Sin(u * 13 + .4); a *= Ss(0, .22, v) * Ss(1, .55, v); a = Math.Max(0, a); b.SetPixel(x, y, Color.FromArgb(255, (int)(c[0] * a), (int)(c[1] * a), (int)(c[2] * a))); }
      else if (id == "fx_long") { double q = Math.Abs(u - .5) * 2, wide = .62 + .3 * v; a = Ss(wide, wide * (.62 - .3 * v), q) * Ss(1, .15, v) * Ss(0, .05, v);  b.SetPixel(x, y, Color.FromArgb((int)(255 * a), 12, 14, 34)); }
      else { double q = Math.Sqrt((u - .5) * (u - .5) + (v - .5) * (v - .5)) * 2; a = Math.Max(0, Math.Exp(-q * q * 7) * .5 + Math.Exp(-q * q * 90) * 1.0 - .002 * q); a *= Ss(1, .8, q); a = Math.Min(1, a);  double core = Math.Exp(-q * q * 110); b.SetPixel(x, y, Color.FromArgb(255, (int)Mix(c[0] * a, 255, core), (int)Mix(c[1] * a, 255, core), (int)Mix(c[2] * a, 235, core))); } }
    b.Save(file, ImageFormat.Png); }
}
'@
function Guid-Of([string]$file, [string]$extra) {
    $meta = "$file.meta"
    if (Test-Path $meta) { $m = Select-String -Path $meta -Pattern '^guid: ([0-9a-f]{32})'; if ($m) { return $m.Matches[0].Groups[1].Value } }
    $g = [guid]::NewGuid().ToString('N'); [IO.File]::WriteAllText($meta, "fileFormatVersion: 2`nguid: $g`n$extra", $utf8); return $g }
$matO = [IO.File]::ReadAllText("$dst\..\..\AIGenerated\Models\Camp3D\hat_beanie\Materials\HF3D_hat_beanie.mat") -replace "`r`n", "`n"
$matA = [IO.File]::ReadAllText("$dst\fx_glow\Materials\HF3D_fx_glow.mat") -replace "`r`n", "`n"      # light added to what lies under
$matS = [IO.File]::ReadAllText("$dst\fx_shadow\Materials\HF3D_fx_shadow.mat") -replace "`r`n", "`n"  # plain see-through
$pngMeta = [IO.File]::ReadAllText("$dst\fx_glow\HF3D_fx_glow.png.meta") -replace "`r`n", "`n"
$tmpl = [regex]::Match([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'make_model_prefabs.ps1')), '(?s)\$prefab = @"\r?\n(.*?)\r?\n"@').Groups[1].Value -replace "`r`n", "`n"
$ids = @('pin_sprout', 'pin_berry', 'pin_cream', 'pin_melon', 'pin_crown', 'pin_donut', 'pin_ribbon', 'pin_star', 'garland', 'garlandlights', 'garlandglow') + (1..24 | % { 'orn_{0:00}' -f $_ }) + @('ray', 'fx_long', 'spark', 'fx_paw', 'fx_paw2', 'fx_paw3')
foreach ($id in $ids) {
    if ($Only -and ($Only -notcontains $id)) { continue }
    $name = "HF3D_$id"; $dir = Join-Path $dst $id; $isNew = -not (Test-Path $dir); [void](New-Item -ItemType Directory -Force "$dir\Materials")
    [void](Guid-Of $dir "folderAsset: yes`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n"); [void](Guid-Of "$dir\Materials" "folderAsset: yes`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $png = Join-Path $dir "$name.png"; $m = if ($id -match "^orn_") { [Props]::Charm((Join-Path $repo "output\art\tripo_ui\cut\$id.png"), $png) } else { [Props]::Make($id) }; $kind = if ($id -match '^(ray|spark|garlandglow)') { 'add' } elseif ($id -match '^fx_(long|paw)') { 'alpha' } elseif ($id -match '^orn_') { 'cut' } elseif ($id -eq 'garlandlights') { 'lamp' } else { 'solid' }
    if ($kind -eq 'cut') { } elseif ($id -eq 'garland') { [Props]::PlankTex($png) } elseif ($id -match '^fx_paw') { [Props]::PawTex((Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_orn.png'), $png, @{ fx_paw = .96; fx_paw2 = .62; fx_paw3 = .3 }[$id]) } elseif ($kind -in 'add', 'alpha') { [Props]::Tex($id, $png) } else { [Props]::Palette($png) }
    [IO.File]::WriteAllText("$dir\$name.obj", $m.Obj($name, "$name.png"), $utf8); [IO.File]::WriteAllText("$dir\$name.mtl", "newmtl $name`nKd 1 1 1`nKa 0 0 0`nKs 0 0 0`nmap_Kd $name.png`n", $utf8)
    if (-not (Test-Path "$png.meta")) { [IO.File]::WriteAllText("$png.meta", ($pngMeta -replace '(?m)^guid: .*$', "guid: $([guid]::NewGuid().ToString('N'))"), $utf8) }
    $tg = Guid-Of $png ''; $og = Guid-Of "$dir\$name.obj" ''; [void](Guid-Of "$dir\$name.mtl" "DefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $mt = switch ($kind) { 'add' { $matA } 'alpha' { $matS } default { $matO } }
    $mt = $mt -replace '(?m)^  m_Name: HF3D_.*$', "  m_Name: $name" -replace '(m_Texture: \{fileID: 2800000, guid: )[0-9a-f]{32}', "`${1}$tg"
    if ($kind -in 'solid', 'cut', 'lamp') {   # matte, both sides
        $kw = @('_ENVIRONMENTREFLECTIONS_OFF', '_SPECULARHIGHLIGHTS_OFF'); if ($kind -eq 'cut') { $kw = @('_ALPHATEST_ON', '_EMISSION') + $kw }; if ($kind -eq 'lamp') { $kw = @('_EMISSION') + $kw }
        $mt = [regex]::Replace($mt, '(?m)^  m_ValidKeywords:.*\n(  - .*\n)*', "  m_ValidKeywords:`n" + (($kw | % { "  - $_`n" }) -join ''))
        $mt = $mt -replace '(?m)^    - _Cull: .*$', '    - _Cull: 0' -replace '(?m)^    - _EnvironmentReflections: .*$', '    - _EnvironmentReflections: 0' -replace '(?m)^    - _Smoothness: .*$', '    - _Smoothness: 0' -replace '(?m)^    - _SpecularHighlights: .*$', '    - _SpecularHighlights: 0' -replace '(?m)^  m_DoubleSidedGI: .*$', '  m_DoubleSidedGI: 1'
        if ($kind -eq 'cut') { $mt = $mt -replace '(?m)^    - _AlphaClip: .*$', '    - _AlphaClip: 1' -replace '(?m)^  m_CustomRenderQueue: .*$', '  m_CustomRenderQueue: 2450' -replace 'RenderType: Opaque', 'RenderType: TransparentCutout' }
        if ($kind -eq 'cut') { $mt = $mt -replace '(?m)^    - _EmissionColor: .*$', '    - _EmissionColor: {r: 0.26, g: 0.26, b: 0.26, a: 1}' -replace '(?m)^  m_LightmapFlags: .*$', '  m_LightmapFlags: 2'; $mt = [regex]::Replace($mt, '(?m)(^    - _EmissionMap:\n        m_Texture: )\{[^}]*\}', "`${1}{fileID: 2800000, guid: $tg, type: 3}") }   # (their own colours stay a little by night)
        if ($kind -eq 'lamp') { $mt = $mt -replace '(?m)^    - _EmissionColor: .*$', '    - _EmissionColor: {r: 2.6, g: 2.4, b: 2.1, a: 1}' -replace '(?m)^  m_LightmapFlags: .*$', '  m_LightmapFlags: 2'; $mt = [regex]::Replace($mt, '(?m)(^    - _EmissionMap:\n        m_Texture: )\{[^}]*\}', "`${1}{fileID: 2800000, guid: $tg, type: 3}") } }
    if ($id -match '^fx_paw') {   # white, and in the shade where the ground is
        $mt = $mt -replace '(?m)^    - (_BaseColor|_Color): .*$', '    - $1: {r: 0.95, g: 0.95, b: 0.95, a: 1}' -replace '(?m)^  - _RECEIVE_SHADOWS_OFF\n', '' -replace '(?m)^    - _ReceiveShadows: .*$', '    - _ReceiveShadows: 1' }
    if ($id -match '^spark') { $mt = $mt -replace '(?m)^    - _EmissionColor: .*$', '    - _EmissionColor: {r: 1.7, g: 1.7, b: 1.7, a: 1}' }
    if ($id -eq "garlandglow") { $mt = $mt -replace "(?m)^    - _EmissionColor: .*$", "    - _EmissionColor: {r: 1.25, g: 1.25, b: 1.25, a: 1}" }
    [IO.File]::WriteAllText("$dir\Materials\$name.mat", $mt, $utf8); [void](Guid-Of "$dir\Materials\$name.mat" "NativeFormatImporter:`n  externalObjects: {}`n  mainObjectFileID: 2100000`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $mods = ''; foreach ($p in @(@('m_RootOrder', '0'), @('m_LocalPosition.x', '0'), @('m_LocalPosition.y', '0'), @('m_LocalPosition.z', '0'), @('m_LocalScale.x', '1'), @('m_LocalScale.y', '1'), @('m_LocalScale.z', '1'))) { $mods += "    - target: {fileID: -8679921383154817045, guid: $og, type: 3}`n      propertyPath: $($p[0])`n      value: $($p[1])`n      objectReference: {fileID: 0}`n" }
    [IO.File]::WriteAllText("$dir\$name.prefab", ($tmpl.Replace('$name', $name).Replace('$mods', $mods).Replace('$g', $og)) + "`n", $utf8)
    [void](Guid-Of "$dir\$name.prefab" "PrefabImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    "$id $kind verts=$($m.V.Count) tris=$($m.F.Count)"
}
