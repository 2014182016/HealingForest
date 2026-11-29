# Makes the forest's two trees by hand (2026-11-29, user: "나무 모델링을 예쁘게 다시 고쳐줘. 지금 너무 빈틈이 많아").
# Until now they were the prototype's lighter copies of AI-made models (proto/export_trees.js): thinning those out had
# left holes in the leaves. These are built from closed shapes only, so there is nothing to see through:
#   tree_round : a trunk and a crown of overlapping leaf balls
#   tree_pine  : a trunk and four stacked cones with closed undersides
# Both are 1 tall and at most .36 from the trunk, like the old ones, so nothing else changes (sizes, spacing, picking).
# Output: proto/tree_round.txt and proto/tree_pine.txt in the format bake_scene.ps1 (Proto) reads:
#   "V x y z nx ny nz r g b" (model space, sRGB 0-255) and "F a b c" (0-based).
# Then: bake_scene.ps1 -Only lite,forest
# -Preview <dir> also writes a plain side view of each tree as a PNG (a check of the shape, not a game picture).
param([string]$Preview, [string]$Round = 'clump')   # -Round: which form the tree takes (blob, twin, tiers, egg, parasol, clump)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Add-Type -AssemblyName System.Drawing
$src = @'
using System; using System.Collections.Generic; using System.Globalization; using System.IO; using System.Text;
using System.Drawing; using System.Drawing.Imaging;
public class Tree {
  public List<double[]> V = new List<double[]>();   // x y z nx ny nz r g b
  public List<int[]> F = new List<int[]>();
  static double Hash(double a, double b, double c) { double s = Math.Sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453; return s - Math.Floor(s); }
  static double[] Mix(double[] a, double[] b, double t) { t = Math.Max(0, Math.Min(1, t)); return new[] { a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t }; }
  static double[] Rgb(int hex) { return new[] { (double)(hex >> 16 & 255), (double)(hex >> 8 & 255), (double)(hex & 255) }; }
  int Add(double x, double y, double z, double nx, double ny, double nz, double[] c) { V.Add(new[] { x, y, z, nx, ny, nz, c[0], c[1], c[2] }); return V.Count - 1; }

  // a leaf ball: an icosphere (sub = 1: 80 faces, 2: 320), its points pushed in and out a little so it is not a perfect ball.
  // lo / hi: the colours at its underside and its top; tint: this ball's own shade
  public double Taper = 0;
  public void Ball(double cx, double cy, double cz, double rx, double ry, int sub, double bump, int lo, int hi, double tint, double seed) {
    double t = (1 + Math.Sqrt(5)) / 2; var p = new List<double[]>();
    foreach (var q in new[] { new[] { -1, t, 0 }, new[] { 1, t, 0 }, new[] { -1, -t, 0 }, new[] { 1, -t, 0 }, new[] { 0, -1, t }, new[] { 0, 1, t }, new[] { 0, -1, -t }, new[] { 0, 1, -t }, new[] { t, 0, -1 }, new[] { t, 0, 1 }, new[] { -t, 0, -1 }, new[] { -t, 0, 1 } }) { double l = Math.Sqrt(q[0] * q[0] + q[1] * q[1] + q[2] * q[2]); p.Add(new[] { q[0] / l, q[1] / l, q[2] / l }); }
    var f = new List<int[]> { new[] { 0, 11, 5 }, new[] { 0, 5, 1 }, new[] { 0, 1, 7 }, new[] { 0, 7, 10 }, new[] { 0, 10, 11 }, new[] { 1, 5, 9 }, new[] { 5, 11, 4 }, new[] { 11, 10, 2 }, new[] { 10, 7, 6 }, new[] { 7, 1, 8 },
      new[] { 3, 9, 4 }, new[] { 3, 4, 2 }, new[] { 3, 2, 6 }, new[] { 3, 6, 8 }, new[] { 3, 8, 9 }, new[] { 4, 9, 5 }, new[] { 2, 4, 11 }, new[] { 6, 2, 10 }, new[] { 8, 6, 7 }, new[] { 9, 8, 1 } };
    for (int s = 0; s < sub; s++) { var mid = new Dictionary<long, int>(); var nf = new List<int[]>();
      Func<int, int, int> m = (a, b) => { long k = a < b ? (long)a * 100000 + b : (long)b * 100000 + a; int i; if (mid.TryGetValue(k, out i)) return i;
        double x = p[a][0] + p[b][0], y = p[a][1] + p[b][1], z = p[a][2] + p[b][2], l = Math.Sqrt(x * x + y * y + z * z); p.Add(new[] { x / l, y / l, z / l }); mid[k] = p.Count - 1; return p.Count - 1; };
      foreach (var q in f) { int a = m(q[0], q[1]), b = m(q[1], q[2]), c = m(q[2], q[0]); nf.Add(new[] { q[0], a, c }); nf.Add(new[] { q[1], b, a }); nf.Add(new[] { q[2], c, b }); nf.Add(new[] { a, b, c }); } f = nf; }
    int b0 = V.Count; double[] L = Rgb(lo), H = Rgb(hi);
    // Taper: how much narrower the ball is at its top than at its middle (an egg: wide below, slimmer above)
    foreach (var q in p) { double k = 1 + (Hash(q[0] * 3 + seed, q[1] * 3, q[2] * 3) - .5) * 2 * bump, w = 1 - Taper * q[1]; double x = cx + q[0] * rx * k * w, y = cy + q[1] * ry * k, z = cz + q[2] * rx * k * w;
      var c = Mix(L, H, (q[1] + 1) / 2 * .85 + (Hash(q[0] * 7, q[1] * 7 + seed, q[2] * 7) - .5) * .25); Add(x, y, z, q[0], q[1], q[2], new[] { c[0] * tint, c[1] * tint, c[2] * tint }); }
    foreach (var q in f) F.Add(new[] { b0 + q[0], b0 + q[1], b0 + q[2] }); }

  // a round post from (y0, r0) to (y1, r1), closed at both ends
  public void Post(double y0, double r0, double y1, double r1, int n, int lo, int hi) { double[] L = Rgb(lo), H = Rgb(hi); int b = V.Count;
    for (int i = 0; i < n; i++) { double a = i * 2 * Math.PI / n, c = Math.Cos(a), s = Math.Sin(a), sh = .85 + .3 * Hash(i, y0, 1);
      Add(c * r0, y0, s * r0, c, 0, s, new[] { L[0] * sh, L[1] * sh, L[2] * sh }); Add(c * r1, y1, s * r1, c, 0, s, new[] { H[0] * sh, H[1] * sh, H[2] * sh }); }
    for (int i = 0; i < n; i++) { int j = (i + 1) % n; F.Add(new[] { b + i * 2, b + i * 2 + 1, b + j * 2 + 1 }); F.Add(new[] { b + i * 2, b + j * 2 + 1, b + j * 2 }); }
    int t = Add(0, y1, 0, 0, 1, 0, H), u = Add(0, y0, 0, 0, -1, 0, L);
    for (int i = 0; i < n; i++) { int j = (i + 1) % n; F.Add(new[] { t, b + j * 2 + 1, b + i * 2 + 1 }); F.Add(new[] { u, b + i * 2, b + j * 2 }); } }

  // one tier of a pine: a cone from a wavy rim (y0, r) up to its tip (y1), with a closed underside drawn darker
  public void Cone(double y0, double r, double y1, int n, int rim, int tip, int under, double seed) { double[] R = Rgb(rim), T = Rgb(tip), U = Rgb(under); int b = V.Count;
    double sl = r / (y1 - y0), nl = Math.Sqrt(1 + sl * sl);
    for (int i = 0; i < n; i++) { double a = i * 2 * Math.PI / n, c = Math.Cos(a), s = Math.Sin(a), k = 1 + (Hash(i, seed, 2) - .5) * .16, dy = (i % 2 == 0 ? -.02 : .015), sh = .88 + .24 * Hash(i, seed, 5);
      Add(c * r * k, y0 + dy, s * r * k, c / nl, sl / nl, s / nl, new[] { R[0] * sh, R[1] * sh, R[2] * sh });
      // the same place again for the underside, facing down
      Add(c * r * k, y0 + dy, s * r * k, 0, -1, 0, U); }
    int t = Add(0, y1, 0, 0, 1, 0, T), u = Add(0, y0 + .03, 0, 0, -1, 0, U);
    for (int i = 0; i < n; i++) { int j = (i + 1) % n; F.Add(new[] { t, b + j * 2, b + i * 2 }); F.Add(new[] { u, b + i * 2 + 1, b + j * 2 + 1 }); } }

  // every face gets its own three points, facing the way the face does and all of one colour: the low-poly, cut-stone look
  public void Flat() { var nv = new List<double[]>(); var nf = new List<int[]>();
    foreach (var f in F) { var a = V[f[0]]; var b = V[f[1]]; var c = V[f[2]];
      double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2], nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, l = Math.Sqrt(nx * nx + ny * ny + nz * nz);
      if (l < 1e-12) continue; nx /= l; ny /= l; nz /= l;
      // facing out: the same side as the points' own directions
      if (nx * (a[3] + b[3] + c[3]) + ny * (a[4] + b[4] + c[4]) + nz * (a[5] + b[5] + c[5]) < 0) { nx = -nx; ny = -ny; nz = -nz; }
      double r = (a[6] + b[6] + c[6]) / 3, g = (a[7] + b[7] + c[7]) / 3, bl = (a[8] + b[8] + c[8]) / 3; int i0 = nv.Count;
      foreach (var q in new[] { a, b, c }) nv.Add(new[] { q[0], q[1], q[2], nx, ny, nz, r, g, bl }); nf.Add(new[] { i0, i0 + 1, i0 + 2 }); }
    V = nv; F = nf; }
  // 1 tall, standing on y = 0
  public void Fit() { double lo = 1e9, hi = -1e9; foreach (var v in V) { lo = Math.Min(lo, v[1]); hi = Math.Max(hi, v[1]); } double k = 1 / (hi - lo); foreach (var v in V) { v[0] *= k; v[1] = (v[1] - lo) * k; v[2] *= k; } }
  public double Wide() { double r = 0; foreach (var v in V) r = Math.Max(r, Math.Sqrt(v[0] * v[0] + v[2] * v[2])); return r; }
  public void Save(string path) { var inv = CultureInfo.InvariantCulture; var sb = new StringBuilder();
    foreach (var v in V) sb.Append("V " + v[0].ToString("0.#####", inv) + " " + v[1].ToString("0.#####", inv) + " " + v[2].ToString("0.#####", inv) + " " + v[3].ToString("0.####", inv) + " " + v[4].ToString("0.####", inv) + " " + v[5].ToString("0.####", inv) + " " +
      (int)Math.Max(0, Math.Min(255, Math.Round(v[6]))) + " " + (int)Math.Max(0, Math.Min(255, Math.Round(v[7]))) + " " + (int)Math.Max(0, Math.Min(255, Math.Round(v[8]))) + "\n");
    foreach (var f in F) sb.Append("F " + f[0] + " " + f[1] + " " + f[2] + "\n");
    File.WriteAllText(path, sb.ToString(), new UTF8Encoding(false)); }

  // a plain side view from a little above (one flat colour a face, as the game draws it), to check the shape
  public void Picture(string path, double turn) { int W = 420, H = 520; var bmp = new Bitmap(W, H, PixelFormat.Format24bppRgb); var zb = new double[W * H]; for (int i = 0; i < zb.Length; i++) zb[i] = -1e9;
    using (var g = Graphics.FromImage(bmp)) g.Clear(Color.FromArgb(214, 226, 200));
    double ca = Math.Cos(turn), sa = Math.Sin(turn), ce = Math.Cos(.42), se = Math.Sin(.42); double[] sun = { .45, .8, .4 };
    Func<double[], double[]> P = v => { double x = v[0] * ca + v[2] * sa, z = -v[0] * sa + v[2] * ca, y = v[1] - .5; double y2 = y * ce - z * se, z2 = y * se + z * ce; return new[] { W / 2 + x * 440, H / 2 - y2 * 440, z2 }; };
    foreach (var f in F) { var a = V[f[0]]; var b = V[f[1]]; var c = V[f[2]]; var pa = P(a); var pb = P(b); var pc = P(c);
      double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2], nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, nl = Math.Sqrt(nx * nx + ny * ny + nz * nz) + 1e-12;
      // lit by its smooth directions, as the game does
      double lit = 0; foreach (var q in new[] { a, b, c }) lit += Math.Max(0, q[3] * sun[0] + q[4] * sun[1] + q[5] * sun[2]) / 3; lit = .5 + .6 * lit;
      double r = (a[6] + b[6] + c[6]) / 3 * lit, gg = (a[7] + b[7] + c[7]) / 3 * lit, bb = (a[8] + b[8] + c[8]) / 3 * lit; var col = Color.FromArgb((int)Math.Min(255, r), (int)Math.Min(255, gg), (int)Math.Min(255, bb));
      int x0 = (int)Math.Max(0, Math.Floor(Math.Min(pa[0], Math.Min(pb[0], pc[0])))), x1 = (int)Math.Min(W - 1, Math.Ceiling(Math.Max(pa[0], Math.Max(pb[0], pc[0]))));
      int y0 = (int)Math.Max(0, Math.Floor(Math.Min(pa[1], Math.Min(pb[1], pc[1])))), y1 = (int)Math.Min(H - 1, Math.Ceiling(Math.Max(pa[1], Math.Max(pb[1], pc[1]))));
      double den = (pb[1] - pc[1]) * (pa[0] - pc[0]) + (pc[0] - pb[0]) * (pa[1] - pc[1]); if (Math.Abs(den) < 1e-9) continue;
      for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) { double w0 = ((pb[1] - pc[1]) * (x - pc[0]) + (pc[0] - pb[0]) * (y - pc[1])) / den, w1 = ((pc[1] - pa[1]) * (x - pc[0]) + (pa[0] - pc[0]) * (y - pc[1])) / den, w2 = 1 - w0 - w1;
        if (w0 < 0 || w1 < 0 || w2 < 0) continue; double z = w0 * pa[2] + w1 * pb[2] + w2 * pc[2]; if (z <= zb[y * W + x]) continue; zb[y * W + x] = z; bmp.SetPixel(x, y, col); } }
    bmp.Save(path, ImageFormat.Png); bmp.Dispose(); }

  // kind: the crown's form (2026-11-29 user: "동그란 나무는 다른 형태로 다시 만들어줘")
  //   tiers  : three flattened balls, one on the other, wide below and small on top
  //   egg    : one big faceted ball, a little taller than wide
  //   parasol: a wide flat crown on a tall trunk, with a small dome on it
  //   clump  : the first try, a cluster of eight balls
  public static Tree Round(string kind) { var t = new Tree();
    // twin (2026-11-29 user: "HF3D_farforest에 적용된 나무와 비슷하지만 퀄리티 있게"): the far forest's stand-in tree made properly —
    // a trunk, a big leaf ball and a smaller one above it, set a little to one side, in the far forest's dark greens. The same
    // proportions (bake_scene.ps1 Forest: trunk to 1.3 s, balls at 1.9 s and 2.9 s of radius 1.15 s and .78 s, 3.64 s tall), but
    // round and softly shaded from a dark underside to a lighter top, with a flared foot.
    if (kind == "twin") { t.Post(0, .085, .05, .06, 9, 0x4a321d, 0x5a3e24); t.Post(.05, .06, .37, .045, 9, 0x5a3e24, 0x6e4c2c);
      t.Ball(0, .52, 0, .315, .285, 2, .035, 0x1f4a1c, 0x4f8c3a, 1, 41);
      t.Ball(.055, .795, -.027, .215, .2, 2, .035, 0x275623, 0x5c9c42, 1.02, 42);
      t.Fit(); return t; }
    // blob (2026-11-29, from a picture the user gave: "이런 나무로 다시 만들어줘"): a tall, slim tree of chunky leaf lumps heaped
    // into a cone — three low down, three above them turned the other way, two, then one and a small tip — every face flat
    // (Flat), in bright yellow-greens, on a short red-brown trunk
    if (kind == "blob") { t.Post(0, .06, .04, .045, 6, 0x7a3f24, 0x8f4e2e); t.Post(.04, .045, .2, .036, 6, 0x8f4e2e, 0xa05a36);
      int lo = 0x2c7a34, hi = 0x62bd52;   // green (2026-11-29 user: "색깔을 초록색으로"); the first try was a yellow-green, 0x5f8f26 - 0xa9d348
      for (int i = 0; i < 3; i++) { double a = i * 2 * Math.PI / 3 + .3; t.Ball(Math.Cos(a) * .115, .33 + .02 * i, Math.Sin(a) * .115, .19, .17, 1, .17, lo, hi, .9 + .06 * i, 51 + i); }
      for (int i = 0; i < 3; i++) { double a = i * 2 * Math.PI / 3 + 1.35; t.Ball(Math.Cos(a) * .095, .52 + .02 * i, Math.Sin(a) * .095, .17, .16, 1, .17, lo, hi, .95 + .05 * i, 61 + i); }
      for (int i = 0; i < 2; i++) { double a = i * Math.PI + .8; t.Ball(Math.Cos(a) * .065, .7 + .025 * i, Math.Sin(a) * .065, .145, .14, 1, .17, lo, hi, 1 + .05 * i, 71 + i); }
      t.Ball(.01, .85, .01, .115, .12, 1, .17, lo, hi, 1.05, 81); t.Ball(0, .95, 0, .065, .08, 1, .15, lo, hi, 1.08, 82);
      t.Fit(); foreach (var v in t.V) { v[0] *= .84; v[2] *= .84; }   // slimmer, as in the picture
      t.Flat(); return t; }
    if (kind == "tiers") { t.Post(0, .075, .06, .052, 8, 0x5f4126, 0x74512f); t.Post(.06, .052, .42, .038, 8, 0x74512f, 0x8a6238);
      t.Ball(0, .47, 0, .36, .15, 2, .05, 0x347e35, 0x6fb851, .97, 1); t.Ball(.01, .67, .01, .285, .14, 2, .05, 0x3f8f3d, 0x82c95c, 1, 2); t.Ball(-.01, .85, 0, .195, .13, 2, .05, 0x4c9d44, 0x98d86a, 1.03, 3);
      t.Fit(); return t; }
    if (kind == "egg") { t.Post(0, .075, .06, .052, 8, 0x5f4126, 0x74512f); t.Post(.06, .052, .4, .04, 8, 0x74512f, 0x8a6238);
      // 2026-11-29 (user: "커다란 하나의 달걀형으로"): one big egg that is most of the tree, on a short trunk — wide low down,
      // slimmer toward the top, and smooth (hardly any bumps)
      t.Post(.06, .052, .3, .042, 8, 0x74512f, 0x8a6238); t.Taper = .2; t.Ball(0, .6, 0, .385, .43, 2, .02, 0x3a863a, 0x8ed162, 1, 5); t.Taper = 0; t.Fit(); return t; }
    if (kind == "parasol") { t.Post(0, .075, .06, .05, 8, 0x5f4126, 0x74512f); t.Post(.06, .05, .62, .036, 8, 0x74512f, 0x8a6238);
      t.Ball(0, .7, 0, .37, .14, 2, .05, 0x347e35, 0x7cc257, .98, 7); t.Ball(.02, .84, .01, .23, .15, 2, .05, 0x469840, 0x98d86a, 1.03, 8);
      t.Fit(); return t; }
    t.Post(0, .07, .06, .05, 8, 0x5f4126, 0x74512f); t.Post(.06, .05, .5, .036, 8, 0x74512f, 0x8a6238);
    // the crown: a big ball, five round it a little lower, two above — each overlaps its neighbours, so no sky shows through
    t.Ball(0, .64, 0, .27, .25, 2, .07, 0x3f8f3d, 0x86cc5f, 1, 1);
    for (int i = 0; i < 5; i++) { double a = i * 2 * Math.PI / 5 + .4, d = .165 + .02 * (i % 2); t.Ball(Math.Cos(a) * d, .54 + .035 * (i % 3), Math.Sin(a) * d, .185 + .012 * (i % 2), .165, 1, .08, 0x378236, 0x7cc257, .93 + .05 * (i % 3), 10 + i); }
    t.Ball(.07, .82, .05, .19, .17, 1, .08, 0x4c9d44, 0x98d86a, 1.03, 30); t.Ball(-.08, .77, -.07, .18, .16, 1, .08, 0x469840, 0x8fd264, 1, 31);
    t.Fit(); return t; }
  // ---- the forest's dressing (2026-11-29, the user's choice of the previews: "추천 조합" — sizes by distance, a shade and
  // some autumn trees, birches near the camp, ground cover). Shade/Autumn recolour the leaves (the green faces) of a tree. ----
  static bool Leafy(double[] v) { return v[7] > v[6] * 1.08; }
  public void Shade(double k, double hue) { foreach (var v in V) if (Leafy(v)) { v[6] *= k * (1 + .07 * hue); v[7] *= k; v[8] *= k * (1 - .1 * hue); } }
  public void Autumn(int hex) { double[] b = Rgb(hex); foreach (var v in V) if (Leafy(v)) { double l = (v[6] + v[7] + v[8]) / 3 / 120; v[6] = b[0] * l; v[7] = b[1] * l; v[8] = b[2] * l; } }
  // a post somewhere else than the middle
  public void PostAt(double x, double z, double y0, double r0, double y1, double r1, int n, int lo, int hi) { int b = V.Count; Post(y0, r0, y1, r1, n, lo, hi); for (int i = b; i < V.Count; i++) { V[i][0] += x; V[i][2] += z; } }
  // a thin leaf from the middle out: a diamond tilted up
  public void Leaf(double ang, double len, double wid, double tilt, int col) { double ca = Math.Cos(ang), sa = Math.Sin(ang), ct = Math.Cos(tilt), st = Math.Sin(tilt); var c = Rgb(col);
    double mx = ca * len * .45 * ct, my = .02 + len * .45 * st + .04, mz = sa * len * .45 * ct;
    int b = Add(0, .02, 0, 0, 1, 0, c), tp = Add(ca * len * ct, .02 + len * st, sa * len * ct, 0, 1, 0, c), l = Add(mx - sa * wid, my, mz + ca * wid, 0, 1, 0, c), r = Add(mx + sa * wid, my, mz - ca * wid, 0, 1, 0, c);
    F.Add(new[] { b, l, tp }); F.Add(new[] { b, tp, r }); }
  // a birch: a white trunk with dark bands and a slim crown of light yellow-green balls
  public static Tree Birch() { var t = new Tree();
    for (int i = 0; i < 7; i++) { double y0 = i * .08; bool band = i % 3 == 1; t.Post(y0, .045 - i * .002, y0 + .08, .043 - i * .002, 7, band ? 0x35302a : 0xe4ded0, band ? 0x47403a : 0xf2eee4); }
    t.Ball(0, .62, 0, .2, .2, 1, .1, 0x6fa63a, 0xb9de6a, 1, 1); t.Ball(.06, .8, -.03, .16, .15, 1, .1, 0x7db342, 0xc8e77a, 1, 2);
    t.Ball(-.08, .74, .06, .13, .12, 1, .1, 0x76ac3e, 0xc0e272, 1, 3); t.Ball(0, .93, 0, .09, .08, 1, .1, 0x86bb48, 0xd2ec84, 1, 4); t.Fit(); return t; }
  // ground cover, in units of about one land unit (FMRules sizes them): a bush, a rock, two mushrooms, a few flowers
  public static Tree Bush() { var t = new Tree(); t.Ball(0, .32, 0, .5, .36, 1, .14, 0x2f6e2c, 0x6fae48, 1, 5); t.Ball(.22, .3, .12, .3, .24, 1, .14, 0x34772f, 0x78b84e, 1, 6); t.Flat(); return t; }
  public static Tree Rock() { var t = new Tree(); t.Ball(0, .16, 0, .46, .3, 1, .22, 0x77746c, 0xb4afa2, 1, 7); t.Flat(); return t; }
  public static Tree Mush() { var t = new Tree(); t.Post(0, .055, .2, .045, 7, 0xe8dcc0, 0xf4ecd8); t.Ball(0, .22, 0, .15, .09, 1, .05, 0xa8341f, 0xe0563c, 1, 8);
    t.PostAt(.2, .1, 0, .035, .13, .03, 6, 0xe8dcc0, 0xf4ecd8); t.Ball(.2, .145, .1, .1, .06, 1, .05, 0xa8341f, 0xe0563c, 1, 9); t.Flat(); return t; }
  public static Tree Flowers() { var t = new Tree(); int[] cols = { 0xf2a6c4, 0xfff1a6, 0xffffff, 0xc7a6f2, 0xff9a7a };
    for (int i = 0; i < 6; i++) { double a = i * 1.7, r = .12 + .08 * (i % 3), x = Math.Cos(a) * r, z = Math.Sin(a) * r, h = .22 + .06 * (i % 2);
      t.PostAt(x, z, 0, .012, h, .01, 4, 0x3e8a32, 0x4f9e3c); t.Ball(x, h + .03, z, .05, .035, 0, 0, cols[i % 5], cols[i % 5], 1, 10 + i); t.Leaf(a + 1, .12, .03, .4, 0x4f9e3c); }
    t.Flat(); return t; }
  // the oak forest (2026-11-29, the user's pick of the theme previews: "참나무 숲과 빈터" — "이런 느낌으로"): a wide oak, a young
  // tree for the camp's edge, and a fern for the floor. Not scaled to 1 tall: they keep the preview's proportions.
  public static Tree Oak() { var t = new Tree(); t.Post(0, .09, .32, .06, 8, 0x4a321d, 0x5e4127);
    t.Ball(0, .52, 0, .44, .22, 2, .08, 0x2c5f26, 0x5c9b3e, 1, 21); t.Ball(.2, .64, .1, .27, .16, 1, .1, 0x336b2c, 0x68a846, 1, 22);
    t.Ball(-.19, .62, -.12, .25, .15, 1, .1, 0x2f6629, 0x62a242, 1, 23); t.Ball(0, .75, 0, .21, .13, 1, .1, 0x3a7531, 0x72b24e, 1, 24); return t; }
  public static Tree Sapling() { var t = new Tree(); t.Post(0, .025, .22, .018, 5, 0x5f4126, 0x74512f); t.Ball(0, .3, 0, .13, .13, 1, .1, 0x4c9d44, 0x98d86a, 1, 61); return t; }
  public static Tree Fern() { var t = new Tree(); for (int i = 0; i < 8; i++) t.Leaf(i * 2 * Math.PI / 8 + .2, .55 + .1 * (i % 2), .09, .55 + .15 * (i % 3), i % 2 == 0 ? 0x4c9a38 : 0x67b549); t.Flat(); return t; }
  public static Tree Pine() { var t = new Tree();
    t.Post(0, .065, .05, .048, 8, 0x4f3620, 0x6b4a2b); t.Post(.05, .048, .34, .034, 8, 0x6b4a2b, 0x7d5932);
    // four tiers, each sitting well down over the one below. Their greens are the round tree's (2026-11-29 user: "이 나무의 색상을 둥근
    // 나무 색상과 비슷하게"): they were a darker, bluer green (0x2a6a3c - 0x62b266)
    t.Cone(.2, .36, .57, 11, 0x3f8f3d, 0x6fb851, 0x2f7231, 1); t.Cone(.37, .295, .72, 10, 0x469840, 0x7cc257, 0x337a35, 2);
    t.Cone(.55, .225, .87, 9, 0x4c9d44, 0x86cc5f, 0x37823a, 3); t.Cone(.71, .15, 1.0, 8, 0x55a84a, 0x98d86a, 0x3c8a3e, 4);
    t.Fit(); return t; }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
if ($Preview) { foreach ($k in 'blob', 'twin', 'tiers', 'egg', 'parasol', 'clump') { [Tree]::Round($k).Picture((Join-Path $Preview "tree_round_$k.png"), .6) } }
# three trees are mixed in the forest (2026-11-29): tree_round (the cluster of leaf balls), tree_blob (the heap of chunky lumps), tree_pine
foreach ($n in 'round', 'blob', 'pine') {
    $t = if ($n -eq 'round') { [Tree]::Round($Round) } elseif ($n -eq 'blob') { [Tree]::Round('blob') } else { [Tree]::Pine() }
    $t.Save((Join-Path $here "proto\tree_$n.txt"))
    "tree_$n : points $($t.V.Count) faces $($t.F.Count) widest $([Math]::Round($t.Wide(), 3))"
    if ($Preview) { $t.Picture((Join-Path $Preview "tree_$n.png"), .6) }
}
# the dressed forest (2026-11-29): shades and autumn colours of the round tree, shades of the pine, the birch, and the ground
# cover. FMRules gives each forest tree a shade (c: 1 dark, 2 as made, 3 light, 4 orange, 5 yellow) and the game draws the
# matching model; FMClient LANDMODEL and bake_scene.ps1 map the names.
$extra = [ordered]@{
  'tree_round_d' = { $t = [Tree]::Round($Round); $t.Shade(.84, -.3); $t }; 'tree_round_l' = { $t = [Tree]::Round($Round); $t.Shade(1.13, .4); $t }
  'tree_round_ao' = { $t = [Tree]::Round($Round); $t.Autumn(0xe0823a); $t }; 'tree_round_ay' = { $t = [Tree]::Round($Round); $t.Autumn(0xe8c34c); $t }
  'tree_pine_d' = { $t = [Tree]::Pine(); $t.Shade(.84, -.2); $t }; 'tree_pine_l' = { $t = [Tree]::Pine(); $t.Shade(1.12, .3); $t }
  'tree_birch' = { [Tree]::Birch() }; 'tree_birch_l' = { $t = [Tree]::Birch(); $t.Shade(1.1, .3); $t }
  'tree_oak' = { [Tree]::Oak() }; 'tree_sapling' = { [Tree]::Sapling() }; 'cover_fern' = { [Tree]::Fern() }
  'cover_bush' = { [Tree]::Bush() }; 'cover_rock' = { [Tree]::Rock() }; 'cover_mush' = { [Tree]::Mush() }; 'cover_flower' = { [Tree]::Flowers() }
}
foreach ($k in $extra.Keys) { $t = & $extra[$k]; $t.Save((Join-Path $here "proto\$k.txt")); "$k : points $($t.V.Count) faces $($t.F.Count)"; if ($Preview) { $t.Picture((Join-Path $Preview "$k.png"), .6) } }
