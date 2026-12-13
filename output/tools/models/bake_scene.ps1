# Bakes the camp's scenery of output/prototype/camp3d_game.html (its three.js shaders and generated meshes) into plain
# OBJ + texture files Unity's model importer reads, with hand-written materials and wrapper prefabs:
#   ground tiles (forest floor, the wide land, the painting, shore and sea, the road's bare earth), the far forest's
#   stand-in trees, wild flowers, the string-light wires and bulbs, lighter trees / bushes / rocks (a sixth of the faces,
#   one flat colour per face), the ruined workshop, and flat helpers (shadow blob, lamp glow, placing disc, ring, grid).
# Coordinates: the prototype's ground (X right, Z toward the camera) is written as OBJ (-X, Y, -Z); Unity mirrors X on
# import, which gives the game's world (X right, Z away from the camera) under HF3D_World.
# Usage: bake_scene.ps1 [-Only ground,far,flowers,wires,lite,forest,water,flat,ruin,sakura]   (forest: after LandDump.lua wrote land.txt)
param([string[]]$Only)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
$root = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\Models\Camp3D'
# the AI-generated models bake_scene reads from (workshop, bushes, rocks) were moved under AIGenerated\ (2026-12-13)
$ai = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\Models\Camp3D'
$proto = Join-Path $repo 'output\prototype\ai3d_test'
$utf8 = New-Object Text.UTF8Encoding($false)
if ($Only -and $Only.Count -eq 1) { $Only = $Only[0].Split(',') }
function Want([string]$k) { (-not $Only) -or ($Only -contains $k) }
Add-Type -AssemblyName System.Drawing
$src = @'
using System; using System.Collections.Generic; using System.Globalization; using System.IO; using System.Text; using System.Threading.Tasks;
using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public class Img {
  public int w, h; public byte[] px;   // BGRA
  public static Img Load(string path) { using (var b0 = new Bitmap(path)) using (var b = new Bitmap(b0.Width, b0.Height, PixelFormat.Format32bppArgb)) { using (var g = Graphics.FromImage(b)) g.DrawImage(b0, 0, 0, b0.Width, b0.Height);
      var im = new Img(); im.w = b.Width; im.h = b.Height; im.px = new byte[im.w * im.h * 4]; var d = b.LockBits(new Rectangle(0, 0, im.w, im.h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < im.h; y++) Marshal.Copy(new IntPtr(d.Scan0.ToInt64() + (long)y * d.Stride), im.px, y * im.w * 4, im.w * 4); b.UnlockBits(d); return im; } }
  public static Img New(int w, int h) { var im = new Img(); im.w = w; im.h = h; im.px = new byte[w * h * 4]; return im; }
  public void Set(int x, int y, double r, double g, double b, double a) { int k = (y * w + x) * 4; px[k] = B(b); px[k + 1] = B(g); px[k + 2] = B(r); px[k + 3] = B(a); }
  static byte B(double v) { return (byte)Math.Max(0, Math.Min(255, Math.Round(v))); }
  public void Save(string path, bool jpg) { using (var b = new Bitmap(w, h, jpg ? PixelFormat.Format24bppRgb : PixelFormat.Format32bppArgb)) {
      var d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, b.PixelFormat); int bpp = jpg ? 3 : 4; var row = new byte[w * bpp];
      for (int y = 0; y < h; y++) { for (int x = 0; x < w; x++) { int k = (y * w + x) * 4; row[x * bpp] = px[k]; row[x * bpp + 1] = px[k + 1]; row[x * bpp + 2] = px[k + 2]; if (!jpg) row[x * 4 + 3] = px[k + 3]; }
        Marshal.Copy(row, 0, new IntPtr(d.Scan0.ToInt64() + (long)y * d.Stride), w * bpp); }
      b.UnlockBits(d);
      if (jpg) { ImageCodecInfo enc = null; foreach (var c in ImageCodecInfo.GetImageEncoders()) if (c.MimeType == "image/jpeg") enc = c; var ep = new EncoderParameters(1); ep.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 90L); b.Save(path, enc, ep); }
      else b.Save(path, ImageFormat.Png); } }
  // bilinear, linear-light RGB; u, v from the top-left
  public void Sample(double u, double v, double[] o) { double x = Math.Max(0, Math.Min(w - 1.001, u * w - .5)), y = Math.Max(0, Math.Min(h - 1.001, v * h - .5)); int x0 = (int)x, y0 = (int)y; double fx = x - x0, fy = y - y0;
    for (int c = 0; c < 4; c++) { int cc = c == 3 ? 3 : 2 - c; double a = px[(y0 * w + x0) * 4 + cc], b = px[(y0 * w + x0 + 1) * 4 + cc], e = px[((y0 + 1) * w + x0) * 4 + cc], f = px[((y0 + 1) * w + x0 + 1) * 4 + cc];
      if (c < 3) { a = M.Lin(a); b = M.Lin(b); e = M.Lin(e); f = M.Lin(f); } else { a /= 255; b /= 255; e /= 255; f /= 255; }
      o[c] = (a * (1 - fx) + b * fx) * (1 - fy) + (e * (1 - fx) + f * fx) * fy; } }
}
public static class M {
  static double[] lut; public static double Lin(double v) { if (lut == null) { var l = new double[256]; for (int i = 0; i < 256; i++) l[i] = Math.Pow(i / 255.0, 2.2); lut = l; } return lut[(int)Math.Max(0, Math.Min(255, v))]; }
  public static double Out(double v) { return Math.Pow(Math.Max(0, Math.Min(1, v)), 1 / 2.2) * 255; }
  public static double Fr(double v) { return v - Math.Floor(v); }
  public static double H21(double x, double y) { return Fr(Math.Sin(x * 127.1 + y * 311.7) * 43758.5453); }
  public static double Vn(double x, double y) { double ix = Math.Floor(x), iy = Math.Floor(y), fx = x - ix, fy = y - iy; fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy);
    double a = H21(ix, iy), b = H21(ix + 1, iy), c = H21(ix, iy + 1), d = H21(ix + 1, iy + 1); return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy; }
  public static double Fbm(double x, double y) { return .5 * Vn(x, y) + .3 * Vn(x * 2.1 + 3.1, y * 2.1 + 3.1) + .2 * Vn(x * 4.3 + 7.7, y * 4.3 + 7.7); }
  public static double Ss(double a, double b, double x) { double t = Math.Max(0, Math.Min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); }
  public static double Mix(double a, double b, double t) { return a + (b - a) * t; }
  public static string N(double v) { return v.ToString("0.#####", CultureInfo.InvariantCulture); }
  public static void Hsl(double h, double s, double l, out double r, out double g, out double b) { double q = l < .5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q; r = Hue(p, q, h + 1.0 / 3); g = Hue(p, q, h); b = Hue(p, q, h - 1.0 / 3); }
  static double Hue(double p, double q, double t) { t = Fr(t); if (t < 1.0 / 6) return p + (q - p) * 6 * t; if (t < .5) return q; if (t < 2.0 / 3) return p + (q - p) * (2.0 / 3 - t) * 6; return p; }
}
// a mesh whose faces each take one flat colour from a small palette picture
public class Mesh {
  public List<double> v = new List<double>(), vn = new List<double>(); public List<int> f = new List<int>();   // f: a, b, c, colour index
  List<int> pal = new List<int>(); Dictionary<int, int> palIx = new Dictionary<int, int>();
  public int Col(double r, double g, double b) { int R = (int)Math.Max(0, Math.Min(255, r)), G = (int)Math.Max(0, Math.Min(255, g)), B = (int)Math.Max(0, Math.Min(255, b)); int key = (R >> 2) << 12 | (G >> 2) << 6 | (B >> 2); int i;
    if (!palIx.TryGetValue(key, out i)) { i = pal.Count; pal.Add(R << 16 | G << 8 | B); palIx[key] = i; } return i; }
  public int V(double x, double y, double z, double nx, double ny, double nz) { v.Add(x); v.Add(y); v.Add(z); vn.Add(nx); vn.Add(ny); vn.Add(nz); return v.Count / 3 - 1; }
  public void F(int a, int b, int c, int col) { f.Add(a); f.Add(b); f.Add(c); f.Add(col); }
  public int Tris { get { return f.Count / 4; } }
  // another mesh (a model as its own OBJ has it) stood at X, Zp of the prototype's ground, sized S and turned as its Entity
  // would be (deg = the Entity's turn about Y): exactly where FMView3D would put a clone of the model
  public void Add(Mesh src, double X, double Zp, double S, double deg) { int b = v.Count / 3; double t = deg * Math.PI / 180, c = Math.Cos(t), s = Math.Sin(t); var map = new int[src.pal.Count];
    for (int i = 0; i < map.Length; i++) map[i] = Col(src.pal[i] >> 16 & 255, src.pal[i] >> 8 & 255, src.pal[i] & 255);
    for (int i = 0; i < src.v.Count; i += 3) { double x = -src.v[i], y = src.v[i + 1], z = src.v[i + 2], nx = -src.vn[i], ny = src.vn[i + 1], nz = src.vn[i + 2];
      V(X + S * (x * c + z * s), S * y, Zp - S * (-x * s + z * c), nx * c + nz * s, ny, -(-nx * s + nz * c)); }
    for (int i = 0; i < src.f.Count; i += 4) F(b + src.f[i], b + src.f[i + 1], b + src.f[i + 2], map[src.f[i + 3]]); }
  // world = prototype ground coordinates; written mirrored for Unity (see the header)
  public string fmt = "0.#####", nfmt = "0.#####";   // how finely places and directions are written (a forest piece: coarser, the files are big)
  string Nf(double x, string f) { return x.ToString(f, CultureInfo.InvariantCulture); }
  public void Save(string dir, string name, bool mirror) { Directory.CreateDirectory(dir); int n = 1; while (n * n < pal.Count) n *= 2; int size = Math.Max(8, n * 4); var im = Img.New(size, size);
    for (int i = 0; i < size * size; i++) { int k = Math.Min(pal.Count - 1, (i / size / 4) * n + (i % size) / 4); int c = pal.Count > 0 ? pal[Math.Max(0, k)] : 0xffffff; im.Set(i % size, i / size, c >> 16 & 255, c >> 8 & 255, c & 255, 255); }
    im.Save(Path.Combine(dir, name + ".png"), false);
    var sb = new StringBuilder(); sb.Append("mtllib " + name + ".mtl\no " + name + "\nusemtl " + name + "\n"); double s = mirror ? -1 : 1;
    for (int i = 0; i < v.Count; i += 3) sb.Append("v ").Append(Nf(s * v[i], fmt)).Append(' ').Append(Nf(v[i + 1], fmt)).Append(' ').Append(Nf(s * v[i + 2], fmt)).Append('\n');
    for (int i = 0; i < pal.Count; i++) sb.Append("vt ").Append(M.N(((i % n) * 4 + 2.0) / size)).Append(' ').Append(M.N(1 - ((i / n) * 4 + 2.0) / size)).Append('\n');
    for (int i = 0; i < vn.Count; i += 3) sb.Append("vn ").Append(Nf(s * vn[i], nfmt)).Append(' ').Append(Nf(vn[i + 1], nfmt)).Append(' ').Append(Nf(s * vn[i + 2], nfmt)).Append('\n');
    for (int i = 0; i < f.Count; i += 4) { sb.Append('f'); for (int k = 0; k < 3; k++) { int q = f[i + k] + 1; sb.Append(' ').Append(q).Append('/').Append(f[i + 3] + 1).Append('/').Append(q); } sb.Append('\n'); }
    File.WriteAllText(Path.Combine(dir, name + ".obj"), sb.ToString(), new UTF8Encoding(false));
    File.WriteAllText(Path.Combine(dir, name + ".mtl"), "newmtl " + name + "\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd " + name + ".png\n", new UTF8Encoding(false)); }
  static readonly double T = (1 + Math.Sqrt(5)) / 2;
  static readonly double[] IV = { -1, T, 0, 1, T, 0, -1, -T, 0, 1, -T, 0, 0, -1, T, 0, 1, T, 0, -1, -T, 0, 1, -T, T, 0, -1, T, 0, 1, -T, 0, -1, -T, 0, 1 };
  static readonly int[] IF = { 0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1 };
  // a ball of 20 faces, turned by yaw
  public void Ball(double x, double y, double z, double sx, double sy, double sz, double yaw, int col) { int b = v.Count / 3; double L = Math.Sqrt(1 + T * T), c = Math.Cos(yaw), s = Math.Sin(yaw);
    for (int i = 0; i < 36; i += 3) { double px = IV[i] / L, py = IV[i + 1] / L, pz = IV[i + 2] / L, rx = px * c + pz * s, rz = -px * s + pz * c; V(x + rx * sx, y + py * sy, z + rz * sz, rx, py, rz); }
    for (int i = 0; i < 60; i += 3) F(b + IF[i], b + IF[i + 1], b + IF[i + 2], col); }
  // a tube of n sides from a to b
  public void Tube(double ax, double ay, double az, double bx, double by, double bz, double ra, double rb, int n, int col) { int b0 = v.Count / 3; double dx = bx - ax, dy = by - ay, dz = bz - az, l = Math.Sqrt(dx * dx + dy * dy + dz * dz); if (l < 1e-9) return; dx /= l; dy /= l; dz /= l;
    double ux = Math.Abs(dy) > .9 ? 1 : 0, uy = Math.Abs(dy) > .9 ? 0 : 1, uz = 0; double px = uy * dz - uz * dy, py = uz * dx - ux * dz, pz = ux * dy - uy * dx, pl = Math.Sqrt(px * px + py * py + pz * pz); px /= pl; py /= pl; pz /= pl;
    double qx = dy * pz - dz * py, qy = dz * px - dx * pz, qz = dx * py - dy * px;
    for (int i = 0; i < n; i++) { double a = i * 2 * Math.PI / n, cs = Math.Cos(a), sn = Math.Sin(a), nx = px * cs + qx * sn, ny = py * cs + qy * sn, nz = pz * cs + qz * sn; V(ax + nx * ra, ay + ny * ra, az + nz * ra, nx, ny, nz); V(bx + nx * rb, by + ny * rb, bz + nz * rb, nx, ny, nz); }
    for (int i = 0; i < n; i++) { int a0 = b0 + i * 2, a1 = a0 + 1, c0 = b0 + ((i + 1) % n) * 2, c1 = c0 + 1; F(a0, c0, a1, col); F(a1, c0, c1, col); } }
}
public static class Bake {
  const double MAPW = 32; static readonly double MAPD = 18 / Math.Sin(50 * Math.PI / 180), X0 = -16, Z0 = -MAPD / 2;
  static double WX(double x) { return X0 + MAPW * x; } static double WZ(double y) { return Z0 + MAPD * y; }
  static readonly double COVEX0 = 8, COVEX1 = 28, COVEZ0 = -(MAPD / 2 + 7.5), COVEZ1 = Z0 + MAPD * 1.75 + 6;
  static double SandX(double z) { return 11.45 + .14 * Math.Min(z, MAPD / 2); }
  // 2026-12-07: the land goes on north of the camp to NORTHZ, and past CAPEZ (above the head of the cove) it runs east to CAPEX (the prototype's NORTH)
  static readonly double NORTHZ = Z0 + MAPD * -.75, CAPEZ = Z0 + MAPD * -.44, CAPEX = 27; static double LandX1(double z) { return z < CAPEZ ? CAPEX : MAPW / 2; }
  static bool InLand(double x, double z, double m) { return (x >= WX(-1) - m && x <= LandX1(z - m) + m && z >= NORTHZ - m && z <= WZ(1.75) + m) || (x >= SandX(z) - .6 - m && x <= COVEX1 + .6 + m && z >= COVEZ0 - m && z <= COVEZ1 + m); }
  static void Srgb(double r, double g, double b, double[] o) { o[0] = M.Lin(r); o[1] = M.Lin(g); o[2] = M.Lin(b); }
  class Rng { long s; public Rng(long seed) { s = seed; } public double Next() { s = s * 16807 % 2147483647; return s / 2147483647.0; } }

  // ---- the ground, shore and sea as tiles of one picture (x0..x1, z0..z1 of the prototype's ground, ppu pixels a unit) ----
  public static string Ground(string groundJpg, string outDir, double x0, double x1, double z0, double z1, int ppu, int nx, int nz) {
    var paint = Img.Load(groundJpg); int W = (int)Math.Round((x1 - x0) * ppu), H = (int)Math.Round((z1 - z0) * ppu); var buf = new float[W * H * 3];
    double t = 1.3, PI = Math.PI, hz = MAPD / 2; var under = new double[3]; Srgb(44, 79, 38, under);
    double lx0 = WX(-1) - 3, lx1 = CAPEX + 3, lz0 = NORTHZ - 3, lz1 = WZ(1.75) + 3;
    Parallel.For(0, H, j => { var c = new double[4]; var a = new double[3]; var b = new double[3]; var sand = new double[3]; var w = new double[3];
      for (int i = 0; i < W; i++) { double px = x0 + (i + .5) / ppu, pz = z0 + (j + .5) / ppu; double r = under[0], g = under[1], bl = under[2];
        // the wide land: the painting's clean grass, mirrored tile after tile, fading into the forest floor past its edge
        if (px >= lx0 && px <= lx1 && pz >= lz0 && pz <= lz1) { double twx = .43 * 32, twz = .62 * MAPD, qx = (px + 3.7) / twx, qz = (pz + 1.3) / twz, fx = M.Fr(qx), fz = M.Fr(qz);
          double mx = ((long)Math.Floor(qx) & 1) == 1 ? 1 - fx : fx, mz = ((long)Math.Floor(qz) & 1) == 1 ? 1 - fz : fz; paint.Sample(.35 + .43 * mx, .02 + .62 * mz, c);
          double k = .94 + .1 * M.Fbm(px * .35, pz * .35), o = Math.Max(Math.Max(WX(-1) - px, px - LandX1(pz)), Math.Max(NORTHZ - pz, pz - WZ(1.75))), e = M.Ss(-.5, 2.5, o + (M.Fbm(px * .6, pz * .6) - .5) * 1.5) * .8;
          r = M.Mix(c[0] * k, under[0], e); g = M.Mix(c[1] * k, under[1], e); bl = M.Mix(c[2] * k, under[2], e); }
        // the painting over the old one-screen camp, its left and lower edges fading out raggedly
        if (px >= -16 && px <= 16 && pz >= -hz && pz <= hz) { paint.Sample((px + 16) / 32, (pz + hz) / MAPD, c); double e = Math.Min(Math.Min(px + 16, hz - pz), pz + hz + Math.Max(0, px - 8) * 3) /* the top edge fades too, not over the beach (2026-12-07) */, al = M.Ss(.2, 2.6, e + (M.Fbm(px * .8, pz * .8) - .5) * 1.4);
          r = M.Mix(r, c[0], al); g = M.Mix(g, c[1], al); bl = M.Mix(bl, c[2], al); }
        // the shore: wet and dry sand, the water with its ripples and foam (one still moment of the prototype's shader)
        if (px >= COVEX0 && px <= COVEX1 + 1 && pz >= COVEZ0 && pz <= COVEZ1) { double wob = (M.Fbm(pz * .45, 1.7) - .5) * .6, zc = Math.Min(pz, hz);
          double dx = px - (13.2 + .128 * zc + wob), dzz = Math.Min(pz - COVEZ0, COVEZ1 - pz) - 2 + (M.Fbm(px * .45, 5.3) - .5) * .9, df = (COVEX1 - .6) - px + (M.Fbm(pz * .5, 8.1) - .5) * .6;
          double d = -1.2 * Math.Log(Math.Exp(-dx / 1.2) + Math.Exp(-dzz / 1.2) + Math.Exp(-df / 1.2));
          double wv = .12 + .14 * Math.Sin(t * 1.1 + pz * .35) + .06 * Math.Sin(t * 2.3 - pz * .7), dw = d + wv;
          double ds = Math.Min(Math.Min(px - (11.45 + .14 * zc + wob * .7), Math.Min(pz - COVEZ0, COVEZ1 - pz)), (COVEX1 + .6) - px), outside = Math.Max(px - 16, Math.Abs(pz) - hz);
          double sandA = M.Ss(-.25, .35, ds + (M.Fbm(px * 2, pz * 2) - .5) * .5) * M.Ss(.2, 2.8, outside + (M.Fbm(px * .9 + 9, pz * .9 + 9) - .5) * 1.4);
          Srgb(204, 178, 134, a); Srgb(232, 212, 172, b); double sf = M.Fbm(px * 2.3, pz * 2.3), sk = .94 + .1 * M.Vn(px * 11, pz * 11), damp = M.Ss(-.9, -.1, d + .3);
          for (int q = 0; q < 3; q++) sand[q] = M.Mix(a[q], b[q], sf) * sk * (1 - .2 * damp);
          Srgb(100, 206, 222, a); Srgb(44, 180, 224, b); double w1 = M.Ss(0, 1.1, d), w2 = M.Ss(2.5, 11, d); var deep = new double[3]; Srgb(24, 138, 204, deep);
          for (int q = 0; q < 3; q++) w[q] = M.Mix(M.Mix(a[q], b[q], w1), deep[q], w2);
          double qx = px * .9 + t * .06, qz = pz * .9 - t * .04, r1 = Math.Abs(M.Fbm(qx, qz) - .5), r2 = Math.Abs(M.Fbm(qx * 1.6 + 4.1, qz * 1.6 - t * .05) - .5);
          double rip = M.Ss(.014, 0, Math.Min(r1, r2)) * (.3 - .18 * M.Ss(1, 9, d)); w[0] = M.Mix(w[0], .85, rip); w[1] = M.Mix(w[1], .98, rip); w[2] = M.Mix(w[2], 1, rip);
          double foam = M.Ss(.3 * (.5 + M.Fbm(px * 2.5 + t * .25, pz * 2.5 + t * .25)), 0, dw);
          double ph = M.Fr(t * .16 + M.Fbm(pz * .2, 0) * .4), L = M.Mix(2, .25, ph);
          foam = Math.Max(foam, M.Ss(.1, 0, Math.Abs(dw - L)) * Math.Sin(ph * PI) * M.Ss(.3, .6, M.Fbm(px * 3 + 2, pz * 3 + 2)) * .8);
          double spark = (M.Vn(px * 6 + t * .8, pz * 6 + t * .3) * M.Vn(px * 3.3 - t * .4, pz * 3.3 - t * .4) * 1.6 >= .985) ? .35 : 0;
          w[0] = M.Mix(w[0], .96, foam) + spark; w[1] = M.Mix(w[1], 1, foam) + spark; w[2] = M.Mix(w[2], 1, foam) + spark;
          double wa = M.Ss(-.03, .03, dw), al = Math.Max(Math.Max(sandA, damp * .4), wa);
          r = M.Mix(r, M.Mix(sand[0], w[0], wa), al); g = M.Mix(g, M.Mix(sand[1], w[1], wa), al); bl = M.Mix(bl, M.Mix(sand[2], w[2], wa), al); }
        int k3 = (j * W + i) * 3; buf[k3] = (float)r; buf[k3 + 1] = (float)g; buf[k3 + 2] = (float)bl; } });
    // the bare earth of the road from the hall down to the land's foot, and under the workshop (the painting's brown patch)
    var plot = Plot(paint); double PXX = 32.0 / 1280, PXZ = MAPD / 720, pw = .225 * 1280, phh = plot.h * 1280.0 / paint.w;
    var decals = new List<double[]>(); int di = 0; for (double y = .93; y < 1.8; y += .075, di++) decals.Add(new double[] { WX(.5 + Math.Sin(di * 1.3) * 10 / 1280), WZ(y), 150 * PXX, 150 * phh / pw * 1.25 * PXZ, di % 2 });
    decals.Add(new double[] { WX(.198), WZ(.2 + 30.0 / 720), pw * .8 * PXX, phh * .8 * PXZ, 0 });
    foreach (var dc in decals) { int i0 = Math.Max(0, (int)((dc[0] - dc[2] / 2 - x0) * ppu)), i1 = Math.Min(W - 1, (int)((dc[0] + dc[2] / 2 - x0) * ppu)), j0 = Math.Max(0, (int)((dc[1] - dc[3] / 2 - z0) * ppu)), j1 = Math.Min(H - 1, (int)((dc[1] + dc[3] / 2 - z0) * ppu)); var c = new double[4];
      for (int j = j0; j <= j1; j++) for (int i = i0; i <= i1; i++) { double u = (x0 + (i + .5) / ppu - dc[0]) / dc[2] + .5, vv = (z0 + (j + .5) / ppu - dc[1]) / dc[3] + .5; if (u < 0 || u > 1 || vv < 0 || vv > 1) continue; if (dc[4] > 0) u = 1 - u;
        plot.Sample(u, vv, c); int k3 = (j * W + i) * 3; for (int q = 0; q < 3; q++) buf[k3 + q] = (float)M.Mix(buf[k3 + q], c[q], c[3]); } }
    { var pm = Img.New(plot.w, plot.h); for (int i = 0; i < plot.px.Length; i += 4) { int a = plot.px[i + 3]; pm.px[i] = plot.px[i]; pm.px[i + 1] = plot.px[i + 1]; pm.px[i + 2] = plot.px[i + 2]; pm.px[i + 3] = (byte)a; }
      pm.Save(Path.Combine(outDir, "..\\tile_plot\\HF3D_tile_plot.png"), false); }   // plain colour and alpha, as the flat helpers
    // tiles
    Directory.CreateDirectory(outDir); int tw = W / nx, th = H / nz; var names = new StringBuilder();
    for (int tz = 0; tz < nz; tz++) for (int tx = 0; tx < nx; tx++) { var im = Img.New(tw, th); for (int j = 0; j < th; j++) for (int i = 0; i < tw; i++) { int k3 = ((tz * th + j) * W + tx * tw + i) * 3; im.Set(i, j, M.Out(buf[k3]), M.Out(buf[k3 + 1]), M.Out(buf[k3 + 2]), 255); }
      string name = "HF3D_ground_" + tx + tz; im.Save(Path.Combine(outDir, name + ".jpg"), true);
      double ax = x0 + tx * tw / (double)ppu, bx = ax + tw / (double)ppu, az = z0 + tz * th / (double)ppu, bz = az + th / (double)ppu, eu = .5 / tw, ev = .5 / th;
      // corners (prototype X, Z) -> OBJ (-X, 0, -Z); u along X, v = 1 at the far edge (z = az)
      var sb = new StringBuilder("mtllib " + name + ".mtl\no " + name + "\nusemtl " + name + "\n");
      sb.Append("v " + M.N(-ax) + " 0 " + M.N(-az) + "\nv " + M.N(-bx) + " 0 " + M.N(-az) + "\nv " + M.N(-bx) + " 0 " + M.N(-bz) + "\nv " + M.N(-ax) + " 0 " + M.N(-bz) + "\n");
      sb.Append("vt " + M.N(eu) + " " + M.N(1 - ev) + "\nvt " + M.N(1 - eu) + " " + M.N(1 - ev) + "\nvt " + M.N(1 - eu) + " " + M.N(ev) + "\nvt " + M.N(eu) + " " + M.N(ev) + "\nvn 0 1 0\n");
      sb.Append("f 1/1/1 2/2/1 3/3/1\nf 1/1/1 3/3/1 4/4/1\nf 3/3/1 2/2/1 1/1/1\nf 4/4/1 3/3/1 1/1/1\n");
      File.WriteAllText(Path.Combine(outDir, name + ".obj"), sb.ToString(), new UTF8Encoding(false));
      File.WriteAllText(Path.Combine(outDir, name + ".mtl"), "newmtl " + name + "\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd " + name + ".jpg\n", new UTF8Encoding(false)); names.Append(name).Append(' '); }
    return names.ToString() + "(" + W + "x" + H + ") plot " + M.N(pw * .8 * PXX) + " x " + M.N(phh * .8 * PXZ);
  }
  // the brown patch of the painting, with a soft edge (cutSprites of the prototype)
  static Img Plot(Img G) { int px = (int)Math.Floor(.1 * G.w), py = (int)Math.Floor(.045 * G.h), pw = (int)Math.Ceiling(.225 * G.w), ph = (int)Math.Ceiling(.235 * G.h); var o = Img.New(pw, ph); var a = new byte[pw * ph]; var b = new byte[pw * ph];
    for (int y = 0; y < ph; y++) for (int x = 0; x < pw; x++) { int k = ((py + y) * G.w + px + x) * 4; a[y * pw + x] = (byte)(G.px[k + 2] > G.px[k + 1] * 1.02 ? 1 : 0); }
    Func<byte[], int, int, int> sum = (s, x, y) => { int n = 0; for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) { int X = x + dx, Y = y + dy; if (X >= 0 && Y >= 0 && X < pw && Y < ph) n += s[Y * pw + X]; } return n; };
    for (int y = 0; y < ph; y++) for (int x = 0; x < pw; x++) b[y * pw + x] = (byte)(sum(a, x, y) >= 5 ? 1 : 0);
    for (int y = 0; y < ph; y++) for (int x = 0; x < pw; x++) { int k = ((py + y) * G.w + px + x) * 4; o.Set(x, y, G.px[k + 2], G.px[k + 1], G.px[k], Math.Round(255.0 * sum(b, x, y) / 9)); }
    return o; }

  // ---- the far forest: stand-in trees (two leaf balls on a trunk) out to where the fog closes in; and the list of the
  // near ring's trees (real models, placed by the game) ----
  // ---- what the camera can ever see (2026-11-27, user: "諛곌꼍 ?섎Т媛 ?ㅼ뿉 ?덈Т 留롮븘 移대찓??媛곷룄?먯꽌 蹂댁씠吏 ?딅뒗 嫄??쒓굅"). The
  // reachable views of FMView3D on the wide land: focus inside M.Clamp's box for each zoom (.6 - 1.6, m = .42 / zoom), tilt
  // TILT 44 - 64 degrees, any turn (Q / E, the two-finger twist); distance d = MAPD sin 50 / 2 / tan(fov / 2) / zoom, vertical
  // fov 35 (Editor log "fov=35"), screens up to 2.2 : 1 wide. A tree counts as seen when its foot, middle or top, widened by
  // its crown, falls inside one of those frustums. Fog and what stands in front are not counted (a tree kept may still be hidden).
  static List<double[]> cams;
  static void Cams() { cams = new List<double[]>(); double hf = 17.5 * Math.PI / 180, half = MAPD * Math.Sin(50 * Math.PI / 180) / 2;
    foreach (double zoom in new[] { .6, .75, .9, 1.1, 1.3, 1.6 }) { double m = .42 / zoom, d = half / Math.Tan(hf) / zoom, fy0 = Math.Min(.5, -.75 + .8 * m), fy1 = Math.Max(.9, 1.75 - .8 * m);
      for (int ix = 0; ix <= 8; ix++) for (int iy = 0; iy <= 8; iy++) { double fx = -1 + m + (.78 - (-1 + m)) * ix / 8, fy = fy0 + (fy1 - fy0) * iy / 8;
        int ymax = 360; int.TryParse(Environment.GetEnvironmentVariable("HF3D_VIEW_YAW") ?? "180", out ymax);
        foreach (double el in new[] { 44.0, 51, 58, 64 }) for (int yd = -ymax; yd <= ymax; yd += 5) { double e = el * Math.PI / 180, yw = yd * Math.PI / 180;
          double fxw = WX(fx), fzw = WZ(fy), dx = Math.Sin(yw), dz = Math.Cos(yw);
          // camera place; forward f (looking down by e), right r, up u = r x f
          double cx = fxw - dx * d * Math.Cos(e), cy = d * Math.Sin(e), cz = fzw - dz * d * Math.Cos(e);
          double f0 = dx * Math.Cos(e), f1 = -Math.Sin(e), f2 = dz * Math.Cos(e), r0 = dz, r2 = -dx;
          double u0 = -r2 * f1, u1 = r2 * f0 - r0 * f2, u2 = r0 * f1;
          cams.Add(new[] { cx, cy, cz, f0, f1, f2, r0, r2, u0, u1, u2 }); } } } }
  public static int SeenN, HiddenN;
  public static bool Seen(double px, double pz, double top, double rad) { if (cams == null) Cams(); double tv = Math.Tan(17.5 * Math.PI / 180), th = tv * 2.2;
    foreach (var c in cams) for (int k = 0; k < 3; k++) { double py = top * k / 2, vx = px - c[0], vy = py - c[1], vz = pz - c[2];
      double z = vx * c[3] + vy * c[4] + vz * c[5]; if (z < -rad) continue;
      double sx = vx * c[6] + vz * c[7], sy = vx * c[8] + vy * c[9] + vz * c[10], zz = Math.Max(z, .01);
      if (Math.Abs(sx) <= zz * th + rad * 1.2 && Math.Abs(sy) <= zz * tv + rad * 1.2) { SeenN++; return true; } }
    HiddenN++; return false; }
  public static string Forest(string outDir, string ringLua) { var rng = new Rng(11); var near = new StringBuilder(); int nn = 0; SeenN = 0; HiddenN = 0;
    for (double x = WX(-1) - 6; x < COVEX1 + 8; x += 4) for (double z = NORTHZ - 8; z < COVEZ1 + 8; z += 4) { double px = x + rng.Next() * 2.4, pz = z + rng.Next() * 2.4;
      if (!InLand(px, pz, .6) && InLand(px, pz, 4.6)) { double s = 4.2 + rng.Next() * 2.1, rot = rng.Next() * 6.28; rng.Next(); if (Seen(px, pz, s * 1.7, s * .55)) { near.Append(Ring(px, pz, s, rot, rng)); nn++; } else rng.Next(); } }
    // (2026-12-07: the row along the top of the camp is gone: the land goes on north there, and its trees are the north zone's)
    for (double x = WX(-.95); x < WX(-.95) /* was WX(.86) */; x += 3) { double px = x + rng.Next() * 1, pz = Z0 + .2 + rng.Next() * .8, s = 3.9 + rng.Next() * 1.8, rot = rng.Next() * 6.28; rng.Next(); if (Seen(px, pz, s * 1.7, s * .55)) { near.Append(Ring(px, pz, s, rot, rng)); nn++; } else rng.Next(); }
    int ringHidden = HiddenN;
    var m = new Mesh(); int trunk = m.Col(0x5a, 0x3e, 0x24), nf = 0;
    for (double x = -110; x < 70; x += 4.6) for (double z = -78; z < 80; z += 4.6) { double px = x + rng.Next() * 3.2, pz = z + rng.Next() * 3.2;
      if (InLand(px, pz, 4.6) || !InLand(px, pz, 32)) continue; /* a belt 32 units deep: further out the camera never looks (tilt 44 degrees or more) */ double s = 1.8 + rng.Next() * .8;
      if (!Seen(px, pz, 3.7 * s, 1.15 * s)) { rng.Next(); rng.Next(); rng.Next(); rng.Next(); continue; } nf++; /* the four draws a kept tree takes, so the kept ones stay where they were */
      m.Tube(px, 0, pz, px, 1.3 * s, pz, .28 * s, .2 * s, 5, trunk);
      double h = .28 + rng.Next() * .06, l = .2 + rng.Next() * .08, r, g, b; M.Hsl(h, .5, l, out r, out g, out b); m.Ball(px, 1.9 * s, pz, 1.15 * s, 1.15 * s * .9, 1.15 * s, rng.Next() * 6, m.Col(r * 255, g * 255, b * 255));
      M.Hsl(h, .5, l + .04, out r, out g, out b); m.Ball(px + .2 * s, 2.9 * s, pz - .1, 1.15 * s * .68, 1.15 * s * .64, 1.15 * s * .68, rng.Next() * 6, m.Col(r * 255, g * 255, b * 255)); }
    { var sea = new StringBuilder(); foreach (var q in Seas) sea.Append(M.N(Math.Round(q[0], 3)) + " " + M.N(Math.Round(q[1], 3)) + "\n"); File.WriteAllText(Path.Combine(Path.GetDirectoryName(ringLua), "sea.txt"), sea.ToString(), new UTF8Encoding(false)); }
    m.Save(outDir, "HF3D_farforest", true); File.WriteAllText(ringLua, "-- the forest's near ring: { x, y (land), size, turn (degrees), kind (1 round, 2 pine) }\nlocal RING = {" + near.ToString() + "}\n", new UTF8Encoding(false));
    return "far trees " + nf + " tris " + m.Tris + ", ring trees " + nn + " (left out as never seen: ring " + ringHidden + ", far " + (HiddenN - ringHidden) + ")"; }
  public static List<double[]> Rings = new List<double[]>(); public static Dictionary<string, Mesh> Lites = new Dictionary<string, Mesh>();
  // 2026-11-29 (user): the trees round the land can be cleared, so (1) they are pulled in onto the grass (it ends 3 units past the
  // land; what a tree stood past the land's edge is cut to a third, 1.6 units at most), and (2) those across the water (x past the
  // land's right edge) are no ring trees any more: they are kept in Seas and baked as dark stand-in trees like the far forest's,
  // which cannot be cleared (Chunks).
  public static List<double[]> Seas = new List<double[]>();
  static double Pull(double o) { return o <= .3 ? o : Math.Min(1.6, .3 + (o - .3) * .3); }
  static string Ring(double px, double pz, double s, double rot, Rng rng) { int kind = rng.Next() < .62 ? 1 : 2;
    double ox = px, oz = pz; if (px > LandX1(pz)) { Seas.Add(new[] { px, pz }); return ""; }
    { double L = WX(-1), T = NORTHZ, Bz = WZ(1.75), Rx = CAPEX; if (px < L) px = L - Pull(L - px); if (px > Rx) px = Rx; if (pz < T) pz = T - Pull(T - pz); if (pz > Bz) pz = Bz + Pull(pz - Bz); }
    // no tree on the beach (2026-11-29 user: "나무가 해변에 있으면 안돼"): the sand runs past the land's top and bottom edges, so a tree pulled in there
    // (or one of the top edge row) would stand on it. One that came from beyond the cove's ends goes back there as a dark stand-in; the others are left out.
    if (pz > CAPEZ && px > SandX(pz) - 1.5) { if (oz < COVEZ0 || oz > COVEZ1) Seas.Add(new[] { ox, oz }); return ""; }
    Rings.Add(new[] { px, pz, Math.Round(s, 2), (int)(rot * 180 / Math.PI), kind }); return "{" + M.N(Math.Round((px - X0) / MAPW, 4)) + "," + M.N(Math.Round((pz - Z0) / MAPD, 4)) + "," + M.N(Math.Round(s, 2)) + "," + (int)(rot * 180 / Math.PI) + "," + kind + "},"; }
  // ---- the forest as a few ready-made pieces (2026-11-23: a tree an Entity was too heavy). The near ring's trees, never
  // touched by the game, in squares of 28 units (HF3D_ring_<n>); the land's forest (land.txt, FMRules Land) in cells of
  // cx x cy of the land (HF3D_fc_<n>). The game hides a cell's piece and stands its trees one by one once one of them is cut. ----
  public static string Chunks(string landTxt, string outDir, string lua, double cx, double cy, int ringTarget, int chunkTarget) { var inv = CultureInfo.InvariantCulture; var sb = new StringBuilder();
    var rk = new Dictionary<long, Mesh>(); var rl = new List<Mesh>();
    // (2026-11-29) the trees round the land are land things too now (land.txt lines that end in "ring", FMRules V.ring): they are
    // still baked as the pieces HF3D_ring_<n>, in squares of 28 units, with the turn and size the game stands a single tree with
    var rof = new Dictionary<int, int>();
    // the kinds of the land (FMRules genLand) with their shades (kind + c, 2026-11-29) and the ground cover: the model and how big
    // it is drawn (FMClient LANDMODEL keeps the same table)
    var model = new Dictionary<string, object[]> { { "treeA", new object[] { "HF3D_tree_blob_lite", 2.6 } }, { "treeB", new object[] { "HF3D_tree_round_lite", 2.5 } }, { "treeC", new object[] { "HF3D_tree_pine_lite", 2.7 } }, { "bush", new object[] { "HF3D_bush_round_lite", 1.0 } },
      { "bushD", new object[] { "HF3D_bush_round_lite", 1.25 } }, { "bushL", new object[] { "HF3D_bush_flower_lite", 1.35 } },
      { "treeB1", new object[] { "HF3D_tree_round_d_lite", 2.5 } }, { "treeB2", new object[] { "HF3D_tree_round_lite", 2.5 } }, { "treeB3", new object[] { "HF3D_tree_round_l_lite", 2.5 } },
      { "treeB4", new object[] { "HF3D_tree_round_ao_lite", 2.5 } }, { "treeB5", new object[] { "HF3D_tree_round_ay_lite", 2.5 } },
      { "treeC1", new object[] { "HF3D_tree_pine_d_lite", 2.7 } }, { "treeC2", new object[] { "HF3D_tree_pine_lite", 2.7 } }, { "treeC3", new object[] { "HF3D_tree_pine_l_lite", 2.7 } },
      { "treeD2", new object[] { "HF3D_tree_birch_lite", 2.7 } }, { "treeD3", new object[] { "HF3D_tree_birch_l_lite", 2.7 } },
      { "coverBush", new object[] { "HF3D_cover_bush_lite", 1.2 } }, { "coverRock", new object[] { "HF3D_cover_rock_lite", 1.1 } }, { "coverMush", new object[] { "HF3D_cover_mush_lite", 1.8 } }, { "coverFlower", new object[] { "HF3D_cover_flower_lite", 1.6 } },
      { "treeE2", new object[] { "HF3D_tree_oak_lite", 2.933 } }, { "treeF2", new object[] { "HF3D_tree_sapling_lite", 2.267 } }, { "coverFern", new object[] { "HF3D_cover_fern_lite", 1.25 } } };
    var fk = new Dictionary<long, int>(); var fl = new List<Mesh>(); var of = new SortedDictionary<int, int>(); int n = 0, maxId = 0;
    // trees first; a ground cover thing ("own <tree id>") goes into the piece of its tree, so the two are hidden and stood together
    var rows = new List<string[]>(); foreach (var line in File.ReadLines(landTxt)) { var p = line.Trim().Split(' '); if (p.Length >= 7 && p[0] == "L" && Array.IndexOf(p, "free") < 0) rows.Add(p); }
    foreach (int pass in new[] { 0, 1 }) foreach (var p in rows) { int oi = Array.IndexOf(p, "own"); if ((oi >= 0) != (pass == 1)) continue;
      int id = int.Parse(p[1]); double x = double.Parse(p[3], inv), y = double.Parse(p[4], inv), s = double.Parse(p[5], inv), g = double.Parse(p[6], inv);
      object[] md; if (!model.TryGetValue(p[2], out md)) continue;
      int own = oi >= 0 ? int.Parse(p[oi + 1]) : 0; int c;
      // 2026-12-09 (user: "이제는 영역별로 나무가 없어지기 때문에 각자 한 묶음으로"): a thing that stands in a zone (land.txt "z <n>",
      // LandDump.lua) is part of that zone's piece HF3D_fc_<n>, whether a forest tree or one of the trees round the land;
      // only what stands in no zone is still cut into cells and squares (the pieces after the zones')
      { int zi = Array.IndexOf(p, "z"); int zn = zi >= 0 && own == 0 ? int.Parse(p[zi + 1]) : 0;
        if (zn > 0) { while (fl.Count < 7) fl.Add(new Mesh { fmt = "0.###", nfmt = "0.##" });
          fl[zn - 1].Add(Lites[(string)md[0]], WX(x), WZ(y), s * g * (double)md[1], 180 + id * 47 % 360); of[id] = zn; n++; maxId = Math.Max(maxId, id); continue; } }
      if (Array.IndexOf(p, "ring") >= 0 || (own > 0 && rof.ContainsKey(own))) { Mesh rm;
        if (own > 0) rm = rl[rof[own] - 1];
        else { double wx = WX(x), wz = WZ(y); long rkey = (long)Math.Floor(wx / 28 + 100) * 1000 + (long)Math.Floor(wz / 28 + 100); if (!rk.TryGetValue(rkey, out rm)) { rm = new Mesh(); rm.fmt = "0.###"; rm.nfmt = "0.##"; rk[rkey] = rm; rl.Add(rm); } }
        rm.Add(Lites[(string)md[0]], WX(x), WZ(y), s * g * (double)md[1], 180 + id * 47 % 360); rof[id] = rl.IndexOf(rm) + 1; n++; maxId = Math.Max(maxId, id); continue; }
      int ix;
      if (own > 0 && of.TryGetValue(own, out c)) ix = c - 1;
      else { long key = (long)Math.Floor((x + 1) / cx) * 1000 + (long)Math.Floor(y / cy); if (!fk.TryGetValue(key, out ix)) { ix = fl.Count; fk[key] = ix; fl.Add(new Mesh { fmt = "0.###", nfmt = "0.##" }); } }
      fl[ix].Add(Lites[(string)md[0]], WX(x), WZ(y), s * g * (double)md[1], 180 + id * 47 % 360); of[id] = ix + 1; n++; maxId = Math.Max(maxId, id); }
    // the trees across the water (sea.txt, written by -Only far): dark stand-in trees like the far forest's, in pieces of their own that
    // no land thing belongs to, so they always stand. The Scene has ringTarget ring pieces: these fill the ones the land's ring leaves.
    { string seaTxt = Path.Combine(Path.GetDirectoryName(landTxt), "sea.txt"); var sea = new List<double[]>();
      if (File.Exists(seaTxt)) foreach (var line in File.ReadLines(seaTxt)) { var p = line.Split(' '); if (p.Length >= 2) sea.Add(new[] { double.Parse(p[0], inv), double.Parse(p[1], inv) }); }
      sea.Sort((a, b) => a[1].CompareTo(b[1])); int groups = Math.Max(1, ringTarget - rl.Count), first = rl.Count; var srng = new Rng(23);
      for (int i = 0; i < sea.Count; i++) { int gi = first + i * groups / sea.Count; while (rl.Count <= gi) { var nm = new Mesh(); nm.fmt = "0.###"; nm.nfmt = "0.##"; rl.Add(nm); }
        var m = rl[gi]; double px = sea[i][0], pz = sea[i][1], s = 1.8 + srng.Next() * .8; int trunk = m.Col(0x5a, 0x3e, 0x24);
        m.Tube(px, 0, pz, px, 1.3 * s, pz, .28 * s, .2 * s, 5, trunk);
        double h = .28 + srng.Next() * .06, lt = .2 + srng.Next() * .08, r, g, b; M.Hsl(h, .5, lt, out r, out g, out b); m.Ball(px, 1.9 * s, pz, 1.15 * s, 1.15 * s * .9, 1.15 * s, srng.Next() * 6, m.Col(r * 255, g * 255, b * 255));
        M.Hsl(h, .5, lt + .04, out r, out g, out b); m.Ball(px + .2 * s, 2.9 * s, pz - .1, 1.15 * s * .68, 1.15 * s * .64, 1.15 * s * .68, srng.Next() * 6, m.Col(r * 255, g * 255, b * 255)); }
      sb.Append("sea trees " + sea.Count + " in " + (rl.Count - first) + " pieces\n"); }
    for (int i = 0; i < rl.Count; i++) { rl[i].Save(outDir, "HF3D_ring_" + (i + 1), true); sb.Append("ring " + (i + 1) + " tris " + rl[i].Tris + "\n"); }
    // the Scene has chunkTarget forest pieces: an empty one stands for a cell with nothing in it (2026-11-29: the oak forest's trails left one empty)
    while (fl.Count < chunkTarget) { var em = new Mesh { fmt = "0.###", nfmt = "0.##" }; em.Add(Lites["HF3D_cover_rock_lite"], X0 - 40, Z0 - 40, .001, 0); fl.Add(em); }   // (a speck far off the land, so the piece has a mesh to import)
    for (int i = 0; i < fl.Count; i++) { fl[i].Save(outDir, "HF3D_fc_" + (i + 1), true); sb.Append("fc " + (i + 1) + " tris " + fl[i].Tris + "\n"); }
    var l = new StringBuilder("-- the forest's ready-made pieces (bake_scene.ps1 -Only forest): n = forest things, chunks = pieces HF3D_fc_<i>, rings = pieces\n-- HF3D_ring_<i> of the trees round the land, of[land id] = the piece a thing is part of (1..chunks: HF3D_fc_, chunks + 1..chunks + rings: HF3D_ring_, 0: none)\nlocal FOREST = { n = " + n + ", chunks = " + fl.Count + ", rings = " + rl.Count + ", of = {");
    for (int id = 1; id <= maxId; id++) { int c; l.Append(of.TryGetValue(id, out c) ? c : (rof.TryGetValue(id, out c) ? fl.Count + c : 0)); if (id < maxId) l.Append(','); }
    File.WriteAllText(lua, l.ToString() + "} }\n", new UTF8Encoding(false)); return sb.ToString() + "rings " + rl.Count + " chunks " + fl.Count + " things " + n; }

  // ---- wild flowers over the open ground, in patches of one or two colours ----
  public static string Flowers(string outDir) { var rng = new Rng(23); var m = new Mesh(); int[] cols = { 0xfff6f0, 0xffd84a, 0xff9fc0, 0xb68cff, 0x8fc8ff, 0xff7a6a, 0xffffff }; int n = 0;
    int eye = m.Col(255, 209, 77), stem = m.Col(70, 130, 50);
    Func<double, double, bool> free = (x, z) => { double gx = (x - X0) / MAPW, gy = (z - Z0) / MAPD; return x < SandX(z) - 1.2 && gy > .1 && gy < 1.73 && gx > -.97 && !(gx > .22 && gx < .7 && gy > .4 && gy < .9) && !(Math.Abs(gx - .5) < .07 && gy > .88) && !(Math.Abs(gx - .5) < .14 && gy < .44); };
    for (int p = 0; p < 90; p++) { double cx = WX(-.95 + rng.Next() * 1.78), cz = WZ(.12 + rng.Next() * 1.6); if (!free(cx, cz)) continue; int a = cols[(int)(rng.Next() * 7)], b = cols[(int)(rng.Next() * 7)], cnt = 5 + (int)(rng.Next() * 12);
      for (int i = 0; i < cnt; i++) { double an = rng.Next() * 6.283, d = Math.Sqrt(rng.Next()) * 1.4, x = cx + Math.Cos(an) * d, z = cz + Math.Sin(an) * d; double sc = .9 + rng.Next() * .5; int c = rng.Next() < .7 ? a : b; if (!free(x, z)) continue;
        Flower(m, x, z, sc * 1.5, M.H21(x, z) * 6.283, m.Col(c >> 16 & 255, c >> 8 & 255, c & 255), eye, stem); n++; } }
    m.Save(outDir, "HF3D_flowers", true); return "flowers " + n + " tris " + m.Tris; }
  static void Flower(Mesh m, double x, double z, double s, double yaw, int col, int eye, int stem) { double h = .14 * s;
    m.Tube(x, 0, z, x, h, z, .008 * s, .006 * s, 3, stem);
    for (int k = 0; k < 5; k++) { double a = yaw + k * 1.2566, c = Math.Cos(a), sn = Math.Sin(a), r0 = .012 * s, r1 = .085 * s, wd = .034 * s;
      int v0 = m.V(x + c * r0, h, z + sn * r0, 0, 1, 0), v1 = m.V(x + c * (r0 + r1) / 2 - sn * wd, h + .012 * s, z + sn * (r0 + r1) / 2 + c * wd, 0, 1, 0), v2 = m.V(x + c * r1, h + .02 * s, z + sn * r1, 0, 1, 0), v3 = m.V(x + c * (r0 + r1) / 2 + sn * wd, h + .012 * s, z + sn * (r0 + r1) / 2 - c * wd, 0, 1, 0);
      m.F(v0, v1, v2, col); m.F(v0, v2, v3, col); }
    int e0 = m.V(x, h + .03 * s, z, 0, 1, 0), b0 = m.v.Count / 3; for (int k = 0; k < 4; k++) { double a = k * Math.PI / 2; m.V(x + Math.Cos(a) * .024 * s, h + .008 * s, z + Math.Sin(a) * .024 * s, 0, 1, 0); }
    for (int k = 0; k < 4; k++) m.F(e0, b0 + (k + 1) % 4, b0 + k, eye); }

  // ---- string lights: sagging wires between the tops of the posts, and the bulbs along them ----
  public static string Wires(string outDir) { double[][] P = { new[] { .262, .475 }, new[] { .5, .44 }, new[] { .762, .475 }, new[] { .79, .79 }, new[] { .245, .79 } }; int[][] Wi = { new[] { 0, 1 }, new[] { 1, 2 }, new[] { 4, 3 } };
    var wire = new Mesh(); var bulb = new Mesh(); int wc = wire.Col(0x24, 0x18, 0x12), bc = bulb.Col(0xff, 0xe2, 0xa8); var lua = new StringBuilder();
    foreach (var w in Wi) { double ax = WX(P[w[0]][0]), az = WZ(P[w[0]][1]), bx = WX(P[w[1]][0]), bz = WZ(P[w[1]][1]), mx = (ax + bx) / 2, mz = (az + bz) / 2, my = 2.5 - .8; double lx = ax, ly = 2.5, lz = az;
      for (int i = 1; i <= 16; i++) { double t = i / 16.0, u = 1 - t, x = u * u * ax + 2 * u * t * mx + t * t * bx, y = u * u * 2.5 + 2 * u * t * my + t * t * 2.5, z = u * u * az + 2 * u * t * mz + t * t * bz; wire.Tube(lx, ly, lz, x, y, z, .018, .018, 3, wc); lx = x; ly = y; lz = z; }
      for (int i = 1; i < 9; i++) { double t = i / 9.0, u = 1 - t, x = u * u * ax + 2 * u * t * mx + t * t * bx, y = u * u * 2.5 + 2 * u * t * my + t * t * 2.5, z = u * u * az + 2 * u * t * mz + t * t * bz; bulb.Ball(x, y - .06, z, .085, .1, .085, 0, bc);
        lua.Append("{" + M.N(Math.Round((x - X0) / MAPW, 4)) + "," + M.N(Math.Round((z - Z0) / MAPD, 4)) + "," + M.N(Math.Round(y, 2)) + "},"); } }
    wire.Save(outDir, "HF3D_wires", true); bulb.Save(outDir, "HF3D_bulbs", true); bulb.Save(outDir, "HF3D_bulbs_on", true); return "local BULBS = {" + lua + "}"; }

  // ---- a lighter copy of a model: vertices gathered into grid cells until about `target` faces are left; every face takes
  // one flat colour from the model's picture (so cutting faces cannot smear the picture) ----
  public static string Lite(string obj, string jpg, string outDir, string name, int target, bool leafy) {
    var V = new List<double>(); var VT = new List<double>(); var F = new List<int>(); var inv = CultureInfo.InvariantCulture;
    foreach (var line in File.ReadLines(obj)) { if (line.Length < 3) continue; if (line[0] == 'v' && line[1] == ' ') { var p = line.Split(' '); V.Add(double.Parse(p[1], inv)); V.Add(double.Parse(p[2], inv)); V.Add(double.Parse(p[3], inv)); }
      else if (line[0] == 'v' && line[1] == 't') { var p = line.Split(' '); VT.Add(double.Parse(p[1], inv)); VT.Add(double.Parse(p[2], inv)); }
      else if (line[0] == 'f') { var p = line.Split(' '); for (int k = 1; k <= 3; k++) { var q = p[k].Split('/'); F.Add(int.Parse(q[0]) - 1); F.Add(q.Length > 1 && q[1].Length > 0 ? int.Parse(q[1]) - 1 : -1); } } }
    var tex = Img.Load(jpg); int nt = F.Count / 6; double[] mn = { 1e9, 1e9, 1e9 }, mx = { -1e9, -1e9, -1e9 }; for (int i = 0; i < V.Count; i++) { mn[i % 3] = Math.Min(mn[i % 3], V[i]); mx[i % 3] = Math.Max(mx[i % 3], V[i]); }
    double lo = 1e-4, hi = Math.Max(mx[0] - mn[0], Math.Max(mx[1] - mn[1], mx[2] - mn[2])) / 4; Mesh best = null;
    for (int it = 0; it < 22; it++) { double h = Math.Sqrt(lo * hi); var m = Cluster(V, VT, F, tex, mn, h, leafy); if (best == null || Math.Abs(m.Tris - target) < Math.Abs(best.Tris - target)) best = m; if (m.Tris > target) lo = h; else hi = h; }
    Lites[name] = best; best.Save(outDir, name, false); return name + " tris " + nt + " -> " + best.Tris; }
  static Mesh Cluster(List<double> V, List<double> VT, List<int> F, Img tex, double[] mn, double h, bool leafy) { var m = new Mesh(); var cell = new Dictionary<long, int>(); int nv = V.Count / 3; var map = new int[nv]; var sum = new List<double>(); var cnt = new List<int>();
    for (int i = 0; i < nv; i++) { long cx = (long)((V[i * 3] - mn[0]) / h), cy = (long)((V[i * 3 + 1] - mn[1]) / h), cz = (long)((V[i * 3 + 2] - mn[2]) / h), key = (cz * 1048576 + cy) * 1048576 + cx; int id;
      if (!cell.TryGetValue(key, out id)) { id = cnt.Count; cell[key] = id; cnt.Add(0); sum.Add(0); sum.Add(0); sum.Add(0); } map[i] = id; cnt[id]++; sum[id * 3] += V[i * 3]; sum[id * 3 + 1] += V[i * 3 + 1]; sum[id * 3 + 2] += V[i * 3 + 2]; }
    int nc = cnt.Count; var pos = new double[nc * 3]; for (int i = 0; i < nc; i++) for (int k = 0; k < 3; k++) pos[i * 3 + k] = sum[i * 3 + k] / cnt[i];
    var nor = new double[nc * 3]; var seen = new HashSet<long>(); var faces = new List<int>(); var c = new double[4];
    for (int t = 0; t < F.Count; t += 6) { int a = map[F[t]], b = map[F[t + 2]], d = map[F[t + 4]]; if (a == b || b == d || a == d) continue;
      int s0 = Math.Min(a, Math.Min(b, d)), s2 = Math.Max(a, Math.Max(b, d)), s1 = a + b + d - s0 - s2; long key = ((long)s0 * 2097152 + s1) * 2097152 + s2; if (!seen.Add(key)) continue;
      double ux = pos[b * 3] - pos[a * 3], uy = pos[b * 3 + 1] - pos[a * 3 + 1], uz = pos[b * 3 + 2] - pos[a * 3 + 2], vx = pos[d * 3] - pos[a * 3], vy = pos[d * 3 + 1] - pos[a * 3 + 1], vz = pos[d * 3 + 2] - pos[a * 3 + 2];
      double nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx; foreach (int q in new[] { a, b, d }) { nor[q * 3] += nx; nor[q * 3 + 1] += ny; nor[q * 3 + 2] += nz; }
      double r = 200, g = 200, bl = 200; if (F[t + 1] >= 0) { double u = (VT[F[t + 1] * 2] + VT[F[t + 3] * 2] + VT[F[t + 5] * 2]) / 3, v = (VT[F[t + 1] * 2 + 1] + VT[F[t + 3] * 2 + 1] + VT[F[t + 5] * 2 + 1]) / 3; tex.Sample(M.Fr(u), M.Fr(1 - v), c); r = M.Out(c[0]); g = M.Out(c[1]); bl = M.Out(c[2]); }
      if (leafy && r > g * .95 && bl < r * .8 && r + g + bl < 400) { r = 54; g = 110; bl = 40; }
      faces.Add(a); faces.Add(b); faces.Add(d); faces.Add(m.Col(r, g, bl)); }
    for (int i = 0; i < nc; i++) { double l = Math.Sqrt(nor[i * 3] * nor[i * 3] + nor[i * 3 + 1] * nor[i * 3 + 1] + nor[i * 3 + 2] * nor[i * 3 + 2]); if (l < 1e-12) m.V(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2], 0, 1, 0); else m.V(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2], nor[i * 3] / l, nor[i * 3 + 1] / l, nor[i * 3 + 2] / l); }
    m.f = faces; return m; }

  // ---- a model as the prototype draws it (2026-11-24): the mesh camp3d_game.html makes in the browser, written out by
  // proto/export_trees.js ("V x y z nx ny nz r g b" per corner, "F a b c" per face, model space = the OBJ's). Corners and
  // their smooth directions are kept; each face takes the mean of its corners' colours (one flat colour per face) ----
  public static string Proto(string txt, string outDir, string name) { var inv = CultureInfo.InvariantCulture; var m = new Mesh(); var col = new List<int>();
    foreach (var line in File.ReadLines(txt)) { if (line.Length < 3) continue; var p = line.Split(' ');
      if (p[0] == "V") { m.V(double.Parse(p[1], inv), double.Parse(p[2], inv), double.Parse(p[3], inv), double.Parse(p[4], inv), double.Parse(p[5], inv), double.Parse(p[6], inv)); col.Add(int.Parse(p[7]) << 16 | int.Parse(p[8]) << 8 | int.Parse(p[9])); }
      else if (p[0] == "F") { int a = int.Parse(p[1]), b = int.Parse(p[2]), c = int.Parse(p[3]); int ca = col[a], cb = col[b], cc = col[c];
        m.F(a, b, c, m.Col(((ca >> 16 & 255) + (cb >> 16 & 255) + (cc >> 16 & 255)) / 3.0, ((ca >> 8 & 255) + (cb >> 8 & 255) + (cc >> 8 & 255)) / 3.0, ((ca & 255) + (cb & 255) + (cc & 255)) / 3.0)); } }
    Lites[name] = m; m.Save(outDir, name, false); return name + " (prototype) tris " + m.Tris; }
  // a lighter copy made before (its OBJ and palette picture as Mesh.Save wrote them), read back for the forest's pieces
  // without making it again
  public static string Load(string obj, string png, string name) { var inv = CultureInfo.InvariantCulture; var im = Img.Load(png); var m = new Mesh(); var P = new List<double>(); var N = new List<double>(); var T = new List<double>();
    foreach (var line in File.ReadLines(obj)) { if (line.Length < 3) continue; var p = line.Split(' ');
      if (p[0] == "v") { P.Add(double.Parse(p[1], inv)); P.Add(double.Parse(p[2], inv)); P.Add(double.Parse(p[3], inv)); }
      else if (p[0] == "vn") { N.Add(double.Parse(p[1], inv)); N.Add(double.Parse(p[2], inv)); N.Add(double.Parse(p[3], inv)); }
      else if (p[0] == "vt") { T.Add(double.Parse(p[1], inv)); T.Add(double.Parse(p[2], inv)); } }
    for (int i = 0; i < P.Count; i += 3) m.V(P[i], P[i + 1], P[i + 2], N[i], N[i + 1], N[i + 2]);
    foreach (var line in File.ReadLines(obj)) { if (line.Length < 3 || line[0] != 'f') continue; var p = line.Split(' '); var q = new int[3]; int t = 0;
      for (int k = 0; k < 3; k++) { var s = p[k + 1].Split('/'); q[k] = int.Parse(s[0]) - 1; t = int.Parse(s[1]) - 1; }
      int x = Math.Min(im.w - 1, (int)(T[t * 2] * im.w)), y = Math.Min(im.h - 1, (int)((1 - T[t * 2 + 1]) * im.h)), o = (y * im.w + x) * 4;
      m.F(q[0], q[1], q[2], m.Col(im.px[o + 2], im.px[o + 1], im.px[o])); }
    Lites[name] = m; return name + " (kept) tris " + m.Tris; }

  // ---- moving water (2026-11-23): a sheet over the sea whose picture of ripple lines repeats, so the game can slide it
  // (Material mainTextureOffset), and a 1 x 1 upright sheet of falling streaks for the waterfall (the game sizes it) ----
  public static string Water(string dir) { Directory.CreateDirectory(dir); int S = 256; var im = Img.New(S, S); var rng = new Rng(5);
    int[][] k = new int[7][]; double[] ph = new double[7];
    for (int i = 0; i < 7; i++) { k[i] = new[] { (int)(rng.Next() * 7) - 3, (int)(rng.Next() * 7) - 3 }; if (k[i][0] == 0 && k[i][1] == 0) k[i][0] = 1; ph[i] = rng.Next() * 6.28; }
    for (int y = 0; y < S; y++) for (int x = 0; x < S; x++) { double u = x / (double)S, v = y / (double)S, fv = 0;
      for (int i = 0; i < 7; i++) fv += Math.Sin(6.2832 * (k[i][0] * u + k[i][1] * v) + ph[i]) / (1 + .25 * i);
      double a = M.Ss(.13, 0, Math.Abs(fv)) * .5; im.Set(x, y, 217, 250, 255, 255 * a); }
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
      double r = 120 + (255 - 120) * wv, g = 215 + (255 - 215) * wv, b = 235 + (255 - 235) * wv, al = a + (1 - a) * wv * .6; st.Set(x, y, r, g, b, 255 * al); }
    st.Save(Path.Combine(dir, "HF3D_fall.png"), false);
    File.WriteAllText(Path.Combine(dir, "HF3D_fall.obj"), "mtllib HF3D_fall.mtl\no HF3D_fall\nusemtl HF3D_fall\nv -0.5 0 0\nv 0.5 0 0\nv 0.5 1 0\nv -0.5 1 0\nvt 0 0\nvt 1 0\nvt 1 1\nvt 0 1\nvn 0 0 1\nf 1/1/1 2/2/1 3/3/1\nf 1/1/1 3/3/1 4/4/1\n", new UTF8Encoding(false));
    File.WriteAllText(Path.Combine(dir, "HF3D_fall.mtl"), "newmtl HF3D_fall\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd HF3D_fall.png\n", new UTF8Encoding(false));
    return "sea sheet rows " + n; }

  // ---- flat helpers: a 1 x 1 square lying on the ground with a picture (round shadow, lamp glow, placing disc, ring, grid) ----
  public static void Flat(string dir, string name, int size, Func<double, double, double[]> pix) { Directory.CreateDirectory(dir); var im = Img.New(size, size);
    for (int y = 0; y < size; y++) for (int x = 0; x < size; x++) { var p = pix((x + .5) / size * 2 - 1, (y + .5) / size * 2 - 1); double pa = name == "HF3D_fx_glow" ? Math.Min(1, p[3]) : 1; im.Set(x, y, p[0] * pa, p[1] * pa, p[2] * pa, p[3] * 255); }   /* plain colour and alpha (2026-11-24: colour times alpha was drawn twice dark under plain alpha blending, and the materials had been additive); the lamp glow alone keeps colour times alpha, it is added light. Was: colour times alpha: the engine adds the colour and keeps (1 - alpha) of what lies under */ im.Save(Path.Combine(dir, name + ".png"), false); Quad(dir, name, 1, 1, ".png"); }
  public static void Quad(string dir, string name, double w, double d, string ext) { Directory.CreateDirectory(dir); double x = w / 2, z = d / 2;
    File.WriteAllText(Path.Combine(dir, name + ".obj"), "mtllib " + name + ".mtl\no " + name + "\nusemtl " + name + "\nv " + M.N(x) + " 0 " + M.N(z) + "\nv " + M.N(-x) + " 0 " + M.N(z) + "\nv " + M.N(-x) + " 0 " + M.N(-z) + "\nv " + M.N(x) + " 0 " + M.N(-z) + "\nvt 0 1\nvt 1 1\nvt 1 0\nvt 0 0\nvn 0 1 0\nf 1/1/1 2/2/1 3/3/1\nf 1/1/1 3/3/1 4/4/1\nf 3/3/1 2/2/1 1/1/1\nf 4/4/1 3/3/1 1/1/1\n", new UTF8Encoding(false));
    File.WriteAllText(Path.Combine(dir, name + ".mtl"), "newmtl " + name + "\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\nmap_Kd " + name + ext + "\n", new UTF8Encoding(false)); }
  public static void Flats(string root) { Func<string, string> D = id => Path.Combine(root, id);
    Flat(D("fx_shadow"), "HF3D_fx_shadow", 64, (x, y) => { double r = Math.Sqrt(x * x + y * y); return new[] { 0.0, 0, 0, .42 * M.Ss(1, .25, r) }; });
    Flat(D("fx_glow"), "HF3D_fx_glow", 64, (x, y) => { double r = Math.Sqrt(x * x + y * y), a = r < .3 ? M.Mix(.7, .35, r / .3) : r < .7 ? M.Mix(.35, .06, (r - .3) / .4) : M.Mix(.06, 0, Math.Min(1, (r - .7) / .3)); double q = 1 / .7; return new[] { 255.0 * q, 176 * q, 96 * q, a }; });   // the colour fades with the light (it is added to the ground)
    Flat(D("fx_ok"), "HF3D_fx_ok", 64, (x, y) => new[] { 95.0, 224, 122, .6 * M.Ss(1, .94, Math.Sqrt(x * x + y * y)) });
    Flat(D("fx_no"), "HF3D_fx_no", 64, (x, y) => new[] { 255.0, 106, 90, .6 * M.Ss(1, .94, Math.Sqrt(x * x + y * y)) });
    Flat(D("fx_ring"), "HF3D_fx_ring", 128, (x, y) => { double r = Math.Sqrt(x * x + y * y); return new[] { 255.0, 216, 74, M.Ss(.86, .9, r) * M.Ss(1, .97, r) }; });
    Flat(D("fx_zone"), "HF3D_fx_zone", 8, (x, y) => new[] { 255.0, 255, 255, .09 });
    Flat(D("under"), "HF3D_under", 8, (x, y) => new[] { 44.0, 79, 38, 1 }); Quad(D("under"), "HF3D_under", 400, 400, ".png");   // the forest floor under everything
    // the placing grid: 12 x 8 squares of 32 pixels of the old screen, white lines
    Flat(D("fx_grid"), "HF3D_fx_grid", 512, (x, y) => { double gx = M.Fr((x + 1) / 2 * 12 + .5), gy = M.Fr((y + 1) / 2 * 8 + .5); double d = Math.Min(Math.Abs(gx - .5) * 512 / 12, Math.Abs(gy - .5) * 512 / 8); return new[] { 255.0, 255, 255, d < 1.2 ? .3 : 0 }; }); }
  // the ruined workshop: the same model with its picture turned grey-brown
  public static void Grey(string jpgIn, string jpgOut) { var im = Img.Load(jpgIn); for (int i = 0; i < im.px.Length; i += 4) { im.px[i] = (byte)(im.px[i] * 0x73 / 255); im.px[i + 1] = (byte)(im.px[i + 1] * 0x80 / 255); im.px[i + 2] = (byte)(im.px[i + 2] * 0x8c / 255); } im.Save(jpgOut, true); }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing

# ---- asset files round the baked ones: .meta (GUID kept once made), material, wrapper prefab ----
function Meta-Guid([string]$file, [string]$body) {
    $meta = "$file.meta"
    if (Test-Path $meta) { $m = Select-String -Path $meta -Pattern '^guid: ([0-9a-f]{32})'; if ($m) { return $m.Matches[0].Groups[1].Value } }
    $g = [guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($meta, "fileFormatVersion: 2`nguid: $g`n$body", $utf8)
    return $g
}
$texMeta = (Get-Content (Join-Path $ai 'workshop\HF3D_workshop.jpg.meta') -Raw) -replace "`r`n", "`n"
$texMeta = $texMeta.Substring($texMeta.IndexOf('TextureImporter:'))
$matTpl = (Get-Content (Join-Path $ai 'workshop\Materials\HF3D_workshop.mat') -Raw) -replace "`r`n", "`n"
$prefabTpl = (Get-Content (Join-Path $root 'tile_path\HF3D_tile_path.prefab') -Raw) -replace "`r`n", "`n"
$tplObjGuid = (Select-String -Path (Join-Path $root 'tile_path\HF3D_tile_path.obj.meta') -Pattern '^guid: ([0-9a-f]{32})').Matches[0].Groups[1].Value
# kind: 'flat' (point-sampled palette), 'ground' (clamped), 'alpha' (see-through picture), 'tex' (as the models')
function Asset([string]$id, [string]$name, [string]$ext, [string]$kind, [hashtable]$mat) {
    $dir = Join-Path $root $id
    $tm = $texMeta
    if ($kind -eq 'flat') { $tm = $tm -replace 'enableMipMap: 1', 'enableMipMap: 0' -replace 'filterMode: 1', 'filterMode: 0' -replace 'textureCompression: 1', 'textureCompression: 0' }
    if ($kind -eq 'ground') { $tm = $tm -replace 'wrapU: 0', 'wrapU: 1' -replace 'wrapV: 0', 'wrapV: 1' }
    if ($kind -eq 'alpha') { $tm = $tm -replace 'wrapU: 0', 'wrapU: 1' -replace 'wrapV: 0', 'wrapV: 1' }
    $tg = Meta-Guid (Join-Path $dir "$name$ext") $tm
    $og = Meta-Guid (Join-Path $dir "$name.obj") ''
    [void](Meta-Guid (Join-Path $dir "$name.mtl") '')
    $md = Join-Path $dir 'Materials'; [void](New-Item -ItemType Directory -Force $md)
    [void](Meta-Guid $md "folderAsset: yes`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $m = $matTpl -replace 'm_Name: HF3D_workshop', "m_Name: $name" -replace 'guid: 83236a4e179fb3e49a734ccce5c0c91b', "guid: $tg"
    if ($kind -eq 'alpha' -or $kind -eq 'wave') {
        $m = $m -replace '(?m)^    - _Blend: .*$', '    - _Blend: 0' -replace '(?m)^    - _Surface: .*$', '    - _Surface: 1' -replace '(?m)^    - _SrcBlend: .*$', '    - _SrcBlend: 5' -replace '(?m)^    - _DstBlend: .*$', '    - _DstBlend: 10' -replace '(?m)^    - _ZWrite: .*$', '    - _ZWrite: 0' -replace '(?m)^    - _ReceiveShadows: .*$', '    - _ReceiveShadows: 0'
        $m = $m -replace 'RenderType: Opaque', 'RenderType: Transparent' -replace 'm_CustomRenderQueue: -1', "m_CustomRenderQueue: $(if ($mat.queue) { $mat.queue } else { 3000 })" -replace 'disabledShaderPasses: \[\]', "disabledShaderPasses:`n  - DepthOnly`n  - SHADOWCASTER"
        $m = $m -replace '  - _SPECULARHIGHLIGHTS_OFF', "  - _SPECULARHIGHLIGHTS_OFF`n  - _SURFACE_TYPE_TRANSPARENT"
    }
    # light that is added to what lies under it (a lamp's pool on the ground): black base, the picture's alpha, an emission
    # (ContainsKey: "$mat.add" on a hashtable without that key is its Add method, which counts as true)
    if ($mat.ContainsKey('add') -and $mat['add']) { $m = $m -replace '(?m)^    - _Blend: .*$', '    - _Blend: 2' -replace '(?m)^    - _DstBlend: .*$', '    - _DstBlend: 1' }
    if ($mat.emit) { $m = $m -replace '_EmissionColor: \{[^}]*\}', "_EmissionColor: {$($mat.emit)}" -replace '  m_ValidKeywords:', "  m_ValidKeywords:`n  - _EMISSION" -replace 'm_LightmapFlags: 4', 'm_LightmapFlags: 2'
        if ($mat.emitMap) { $m = $m -replace '(?s)(- _EmissionMap:\s+m_Texture: )\{fileID: 0\}', "`$1{fileID: 2800000, guid: $tg, type: 3}" } }
    if ($mat.color) { $m = $m -replace '_BaseColor: \{[^}]*\}', "_BaseColor: {$($mat.color)}" -replace '(?m)^    - _Color: \{[^}]*\}', "    - _Color: {$($mat.color)}" }
    $mf = Join-Path $md "$name.mat"
    [IO.File]::WriteAllText($mf, $m, $utf8)
    [void](Meta-Guid $mf "NativeFormatImporter:`n  externalObjects: {}`n  mainObjectFileID: 2100000`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $pf = Join-Path $dir "$name.prefab"
    [IO.File]::WriteAllText($pf, ($prefabTpl -replace $tplObjGuid, $og -replace 'HF3D_tile_path', $name), $utf8)
    [void](Meta-Guid $pf "PrefabImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
}

$scene = Join-Path $root 'scene'
if (Want 'ground') {
    [void](New-Item -ItemType Directory -Force (Join-Path $root 'tile_plot'))
    $gj = Join-Path $proto 'ground.jpg'; if (-not (Test-Path $gj)) { $gj = Join-Path $repo 'output/prototype/HealingForestV2/a/ground.jpg' }   # the same painting, where this PC keeps it
    [Bake]::Ground($gj, (Join-Path $root 'ground2'), -52, 30, -36, 36, 40, 2, 2)   # z0 -20 -> -36 (2026-12-07: the land north of the camp)
    foreach ($t in '00', '10', '01', '11') { Asset 'ground2' "HF3D_ground_$t" '.jpg' 'ground' @{} }
    # the bare earth under a building: 5.76 x (the patch's own shape) units
    $pl = [Drawing.Image]::FromFile((Join-Path $root 'tile_plot\HF3D_tile_plot.png')); $ratio = $pl.Height / $pl.Width; $pl.Dispose()
    [Bake]::Quad((Join-Path $root 'tile_plot'), 'HF3D_tile_plot', 5.76, (5.76 * $ratio * 1.30541), '.png')   # 1.30541 = a screen pixel's depth over its width on the ground
    Asset 'tile_plot' 'HF3D_tile_plot' '.png' 'alpha' @{ queue = 2450 }
}
# the forest's pieces need the ring's list (far) and the lighter models (lite) of the same run
if ((Want 'forest') -and $Only) { $Only = @($Only) + 'lite' }
if (Want 'far') { [Bake]::Forest($scene, (Join-Path $here 'ring.lua')); Asset 'scene' 'HF3D_farforest' '.png' 'flat' @{} }
if (Want 'flowers') { [Bake]::Flowers($scene); Asset 'scene' 'HF3D_flowers' '.png' 'flat' @{} }
if (Want 'wires') {
    [Bake]::Wires($scene) | Set-Content (Join-Path $here 'bulbs.lua') -Encoding UTF8
    Asset 'scene' 'HF3D_wires' '.png' 'flat' @{}; Asset 'scene' 'HF3D_bulbs' '.png' 'flat' @{ color = 'r: 0.8, g: 0.76, b: 0.66, a: 1' }
    Asset 'scene' 'HF3D_bulbs_on' '.png' 'flat' @{ emit = 'r: 3, g: 2.2, b: 1.1, a: 1' }
}
if (Want 'lite') {
    foreach ($r in @(@('tree_round', 1500, $false), @('tree_blob', 1500, $false), @('tree_pine', 1500, $false), @('tree_round_d', 1500, $false), @('tree_round_l', 1500, $false), @('tree_round_ao', 1500, $false), @('tree_round_ay', 1500, $false), @('tree_pine_d', 1500, $false), @('tree_pine_l', 1500, $false), @('tree_birch', 1500, $false), @('tree_birch_l', 1500, $false), @('cover_bush', 1500, $false), @('cover_rock', 1500, $false), @('cover_mush', 1500, $false), @('cover_flower', 1500, $false), @('tree_oak', 1500, $false), @('tree_sapling', 1500, $false), @('cover_fern', 1500, $false), @('bush_round', 1600, $true), @('bush_flower', 1600, $true), @('rock_big', 1800, $false), @('rock_group', 1800, $false))) {
        $id = $r[0]
        # the trees: the prototype's own lighter mesh (proto/export_trees.js), not one made here (2026-11-24, by request)
        $pt = Join-Path $here "proto\$id.txt"
        $lo = Join-Path $root "${id}_lite\HF3D_${id}_lite.obj"
        if ((($id -like 'tree_*') -or ($id -like 'cover_*')) -and (Test-Path $pt)) { [Bake]::Proto($pt, (Join-Path $root "${id}_lite"), "HF3D_${id}_lite") }
        # the bushes and rocks already made are kept as they are (made again, their pictures of now would change them)
        elseif ((Test-Path $lo) -and -not $env:HF3D_REMAKE_LITE) { [Bake]::Load($lo, (Join-Path $root "${id}_lite\HF3D_${id}_lite.png"), "HF3D_${id}_lite"); continue }
        else { [Bake]::Lite((Join-Path $ai "$id\HF3D_$id.obj"), (Join-Path $ai "$id\HF3D_$id.jpg"), (Join-Path $root "${id}_lite"), "HF3D_${id}_lite", $r[1], $r[2]) }
        Asset "${id}_lite" "HF3D_${id}_lite" '.png' 'flat' @{}
    }
}
# the cherry tree as the prototype makes it (makeSakura, written by proto/export_trees.js); the Tripo one came out as pink blobs
if (Want 'sakura') {
    $d = Join-Path $root 'tree_cherry'
    [Bake]::Proto((Join-Path $here 'proto\tree_cherry.txt'), $d, 'HF3D_tree_cherry')
    Asset 'tree_cherry' 'HF3D_tree_cherry' '.png' 'flat' @{}
    foreach ($f in 'HF3D_tree_cherry.jpg', 'HF3D_tree_cherry.jpg.meta') { $p = Join-Path $d $f; if (Test-Path $p) { Remove-Item $p } }
}
if (Want 'forest') {
    $fd = Join-Path $root 'forest'
    # how many ring pieces the Scene has (their .meta files stay when the pieces are made again)
    $ringTarget = @(Get-ChildItem $fd -Filter 'HF3D_ring_*.obj.meta' -ErrorAction SilentlyContinue).Count
    $chunkTarget = @(Get-ChildItem $fd -Filter 'HF3D_fc_*.obj.meta' -ErrorAction SilentlyContinue).Count
    if (Test-Path $fd) { Get-ChildItem $fd -File | Where-Object { $_.Name -notlike '*.meta' } | Remove-Item }
    $out = [Bake]::Chunks((Join-Path $here 'land.txt'), $fd, (Join-Path $here 'forest.lua'), .4, .45, $ringTarget, $chunkTarget); $out
    foreach ($m in [regex]::Matches($out, '(?m)^(ring|fc) (\d+) ')) { Asset 'forest' ("HF3D_" + $m.Groups[1].Value + "_" + $m.Groups[2].Value) '.png' 'flat' @{} }
}
if (Want 'water') {
    [Bake]::Water((Join-Path $root 'water'))
    # a second copy of each sheet under its own name (the game slides each by itself)
    foreach ($n in 'HF3D_sea', 'HF3D_fall') { $wd = Join-Path $root 'water'
        Copy-Item (Join-Path $wd "$n.png") (Join-Path $wd "${n}_b.png") -Force
        foreach ($x in '.obj', '.mtl') { [IO.File]::WriteAllText((Join-Path $wd "${n}_b$x"), ([IO.File]::ReadAllText((Join-Path $wd "$n$x")) -replace $n, "${n}_b"), $utf8) } }
    Asset 'water' 'HF3D_sea_b' '.png' 'wave' @{ queue = 2461 }; Asset 'water' 'HF3D_fall_b' '.png' 'wave' @{ queue = 3006 }
    # 'wave': a see-through picture that repeats (the game slides it)
    Asset 'water' 'HF3D_sea' '.png' 'wave' @{ queue = 2460 }; Asset 'water' 'HF3D_fall' '.png' 'wave' @{ queue = 3005 }
}
if (Want 'flat') {
    [Bake]::Flats($root)
    Asset 'under' 'HF3D_under' '.png' 'tex' @{}
    Asset 'fx_shadow' 'HF3D_fx_shadow' '.png' 'alpha' @{ queue = 2460; color = 'r: 0, g: 0, b: 0, a: 1' }
    Asset 'fx_glow' 'HF3D_fx_glow' '.png' 'alpha' @{ queue = 2470; add = $true; color = 'r: 0, g: 0, b: 0, a: 1'; emit = 'r: 0.9, g: 0.9, b: 0.9, a: 1'; emitMap = $true }
    foreach ($k in 'ok', 'no', 'ring', 'zone', 'grid') { Asset "fx_$k" "HF3D_fx_$k" '.png' 'alpha' @{ queue = 3010 } }
}
# a flame (2026-11-29, user: a campfire put down burns): a teardrop of fire on two crossed upright quads (1 wide, 1.4
# tall, standing on its base), added light like the lamp glow (colour times alpha, black base, emission). The game makes
# it flicker by scaling it each frame (FMClient A.view3d). AssetBox has no looping fire effect (only one-shot ones).
if (Want 'flame') {
    $d = Join-Path $root 'fx_flame'; [void](New-Item -ItemType Directory -Force $d)
    [void](Meta-Guid $d "folderAsset: yes`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $FW = 64; $FH = 128; $im = [Img].GetMethod("New").Invoke($null, @([int]$FW, [int]$FH))   # (::New would be the constructor)
    function SS([double]$e0, [double]$e1, [double]$x) { $t = [Math]::Max([double]0, [Math]::Min([double]1, [double]($x - $e0) / ($e1 - $e0))); $t * $t * (3 - 2 * $t) }
    for ($y = 0; $y -lt $FH; $y++) {
        $t = 1 - ($y + .5) / $FH                                   # 0 at the base, 1 at the tip
        $hw = .92 * [Math]::Sin([Math]::PI * [Math]::Pow([Math]::Max([double]0, [double]($t - .02) / .98), .62))   # half width of the flame at this height
        for ($x = 0; $x -lt $FW; $x++) {
            $u = [Math]::Abs((($x + .5) / $FW) * 2 - 1)
            $outer = if ($hw -gt .001) { 1 - (SS .7 1 ($u / $hw)) } else { 0 }
            $core = if ($hw -gt .001) { (1 - (SS .2 .55 ($u / $hw))) * (1 - (SS .45 .8 $t)) } else { 0 }
            $a = $outer * (.55 + .45 * (1 - $t)) * (SS 0 .08 $t)
            $r = 255; $g = 110 + 120 * $core + 40 * (1 - $t); $b = 30 + 150 * $core
            $pa = [Math]::Min([double]1, [double]$a)
            $im.Set($x, $y, $r * $pa, [Math]::Min([double]255, [double]$g) * $pa, $b * $pa, 255 * $a)
        }
    }
    $im.Save((Join-Path $d 'HF3D_fx_flame.png'), $false)
    $q = { param($x0, $z0, $x1, $z1) "v $x0 0 $z0`nv $x1 0 $z1`nv $x1 1.4 $z1`nv $x0 1.4 $z0`n" }
    $obj = "mtllib HF3D_fx_flame.mtl`no HF3D_fx_flame`nusemtl HF3D_fx_flame`n" + (& $q -.5 0 .5 0) + (& $q 0 -.5 0 .5) +
        "vt 0 0`nvt 1 0`nvt 1 1`nvt 0 1`nvn 0 0 1`n" +
        "f 1/1/1 2/2/1 3/3/1`nf 1/1/1 3/3/1 4/4/1`nf 3/3/1 2/2/1 1/1/1`nf 4/4/1 3/3/1 1/1/1`n" +
        "f 5/1/1 6/2/1 7/3/1`nf 5/1/1 7/3/1 8/4/1`nf 7/3/1 6/2/1 5/1/1`nf 8/4/1 7/3/1 5/1/1`n"
    [IO.File]::WriteAllText((Join-Path $d 'HF3D_fx_flame.obj'), $obj, $utf8)
    [IO.File]::WriteAllText((Join-Path $d 'HF3D_fx_flame.mtl'), "newmtl HF3D_fx_flame`nKd 1 1 1`nKa 0 0 0`nKs 0 0 0`nmap_Kd HF3D_fx_flame.png`n", $utf8)
    Asset 'fx_flame' 'HF3D_fx_flame' '.png' 'alpha' @{ queue = 3008; add = $true; color = 'r: 0, g: 0, b: 0, a: 1'; emit = 'r: 1.2, g: 1.1, b: 1, a: 1'; emitMap = $true }
}
if (Want 'ruin') {
    $d = Join-Path $root 'workshop_ruin'; [void](New-Item -ItemType Directory -Force $d)
    ((Get-Content (Join-Path $ai 'workshop\HF3D_workshop.obj') -Raw) -replace 'HF3D_workshop', 'HF3D_workshop_ruin') | Set-Content (Join-Path $d 'HF3D_workshop_ruin.obj') -Encoding Ascii -NoNewline
    [IO.File]::WriteAllText((Join-Path $d 'HF3D_workshop_ruin.mtl'), "newmtl HF3D_workshop_ruin`nKd 1 1 1`nKa 0 0 0`nKs 0 0 0`nmap_Kd HF3D_workshop_ruin.jpg`n", $utf8)
    [Bake]::Grey((Join-Path $ai 'workshop\HF3D_workshop.jpg'), (Join-Path $d 'HF3D_workshop_ruin.jpg'))
    Asset 'workshop_ruin' 'HF3D_workshop_ruin' '.jpg' 'tex' @{}
}
'done'
