# 돌길 (stonepath) as a flagstone path (2026-11-29, user: "돌길 바닥 타일도 교체" -> 판석 길). Draws the four variants
# HF3D_tile_stonepath[_2.._4].png (400 x 256, the size make_ground_tiles.ps1 lays as 100 x 64 prototype pixels) and, with
# -Install, writes them over the pictures in Models/Camp3D/tile_stonepath*/ (their .meta and GUIDs stay; Unity imports them
# on the next focus switch). Each picture: irregular flat slabs (a Voronoi pattern of seeds in an ellipse a little wider
# than one 32 px cell), grout between them, a soft earthy bed under them that fades out, so neighbouring tiles (laid every
# 28-32 px) join into one path. Ground units per pixel differ across and deep (160 vs 122 px a unit): distances are
# measured in ground units, so slabs are round on the ground, not in the picture.
# Usage: make_flagstone_tiles.ps1 -Out <folder> [-Install]
param([Parameter(Mandatory)][string]$Out, [switch]$Install)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
New-Item -ItemType Directory -Force $Out | Out-Null
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging;
public static class Flag {
    static double Clamp(double v, double a, double b) { return v < a ? a : (v > b ? b : v); }
    static double Smooth(double e0, double e1, double x) { double t = Clamp((x - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t); }
    // value noise for small speckles
    static double Hash(int x, int y, int s) { unchecked { uint h = (uint)(x * 374761393 + y * 668265263 + s * 982451653); h = (h ^ (h >> 13)) * 1274126177; return (h & 0xFFFFFF) / 16777215.0; } }
    static double Noise(double x, double y, int s) {
        int ix = (int)Math.Floor(x), iy = (int)Math.Floor(y); double fx = x - ix, fy = y - iy;
        fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy);
        double a = Hash(ix, iy, s), b = Hash(ix + 1, iy, s), c = Hash(ix, iy + 1, s), d = Hash(ix + 1, iy + 1, s);
        return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy;
    }
    public static void Draw(string path, int seed) {
        int W = 400, H = 256; double PX = 160, PZ = 122.5;           // picture pixels per ground unit (across, deep)
        var rnd = new Random(seed);
        // slab seeds on a jittered grid with a random offset (no centre to the pattern), over the cluster: a rounded
        // square of half sizes RX x RZ (ground units; a cell is .8 across and 1.04 deep), so neighbours butt together
        double RX = .5, RZ = .62, STEP = .4;
        var sx = new System.Collections.Generic.List<double>(); var sz = new System.Collections.Generic.List<double>();
        double ox = rnd.NextDouble() * STEP, oz = rnd.NextDouble() * STEP;
        for (double x = -1 + ox; x < 1; x += STEP) for (double z = -1 + oz; z < 1; z += STEP * 1.05) {
            int row = (int)Math.Round((z + 1) / (STEP * 1.05));
            sx.Add(x + (row % 2) * STEP * .5 + (rnd.NextDouble() - .5) * STEP * .55); sz.Add(z + (rnd.NextDouble() - .5) * STEP * .5);
        }
        // a tint for each slab: warm greys
        var tone = new double[sx.Count, 3];
        double[][] pal = { new[] { 186.0, 178, 162 }, new[] { 170.0, 164, 151 }, new[] { 198.0, 190, 172 }, new[] { 160.0, 154, 144 }, new[] { 180.0, 168, 150 } };
        for (int i = 0; i < sx.Count; i++) { var p = pal[rnd.Next(pal.Length)]; double k = .94 + rnd.NextDouble() * .1; tone[i, 0] = p[0] * k; tone[i, 1] = p[1] * k; tone[i, 2] = p[2] * k; }
        var bmp = new Bitmap(W, H, PixelFormat.Format32bppArgb);
        for (int py = 0; py < H; py++) for (int px = 0; px < W; px++) {
            double gx = (px - W / 2.0 + .5) / PX, gz = (py - H / 2.0 + .5) / PZ;
            // nearest and second nearest seed (ground units)
            double d1 = 9, d2 = 9; int n1 = 0;
            for (int i = 0; i < sx.Count; i++) { double dx = gx - sx[i], dz = gz - sz[i], d = Math.Sqrt(dx * dx + dz * dz); if (d < d1) { d2 = d1; d1 = d; n1 = i; } else if (d < d2) d2 = d; }
            double edge = (d2 - d1) / 2;                                  // distance to the crack between two slabs
            double ux = Math.Abs(gx) / RX, uz = Math.Abs(gz) / RZ;
            double rr = Math.Pow(Math.Pow(ux, 4) + Math.Pow(uz, 4), .25); // 1 on the cluster's rounded square
            double wob = (Noise(gx * 9, gz * 9, seed) - .5) * .16;
            // the outer edge of the slabs: the ellipse, a little ragged; a slab is cut there by a rounded border
            double outer = (1 - rr + wob) * Math.Min(RX, RZ);             // ground units inside the ellipse
            double inside = Math.Min(edge, outer);
            double slab = Smooth(.012, .026, inside);                     // 1 on a slab, 0 in the grout and outside
            // the bed: earthy grout fading out round the cluster
            double bed = 1 - Smooth(.95, 1.3, rr + wob * .6);
            double R, G, B;
            // grout / bed colour (an earthy grey-brown) with speckles
            double sp = Noise(px * .35, py * .35, seed + 7);
            R = 128 + sp * 14; G = 116 + sp * 12; B = 98 + sp * 10;
            double A = bed * .92;
            if (slab > 0) {
                // the slab: its tint, lighter toward its middle and its upper left (a soft bevel), fine grain
                double bev = Smooth(.0, .09, inside);
                double lit = 1 + .07 * (-(gx - sx[n1]) - (gz - sz[n1])) / .3;
                double grain = .93 + .1 * Noise(px * .12, py * .12, seed + n1 * 31) + .04 * (Hash(px, py, seed) - .5);
                double k = (.82 + .18 * bev) * lit * grain;
                double sr = tone[n1, 0] * k, sg = tone[n1, 1] * k, sb = tone[n1, 2] * k;
                R = R + (sr - R) * slab; G = G + (sg - G) * slab; B = B + (sb - B) * slab;
                A = Math.Max(A, slab);
            }
            bmp.SetPixel(px, py, Color.FromArgb((int)Clamp(A * 255, 0, 255), (int)Clamp(R, 0, 255), (int)Clamp(G, 0, 255), (int)Clamp(B, 0, 255)));
        }
        bmp.Save(path, ImageFormat.Png); bmp.Dispose();
    }
}
'@
$seeds = @(11, 23, 37, 53)
for ($v = 1; $v -le 4; $v++) {
    $name = if ($v -eq 1) { 'HF3D_tile_stonepath' } else { "HF3D_tile_stonepath_$v" }
    $png = Join-Path $Out "$name.png"
    [Flag]::Draw($png, $seeds[$v - 1]); "drew $png"
    if ($Install) {
        $dst = Join-Path $repo ("Assets\Vulcanus\MyAssets\HealingForest\Models\Camp3D\" + ($name -replace '^HF3D_', '') + "\$name.png")
        if (-not (Test-Path $dst)) { throw "no $dst" }
        Copy-Item $png $dst -Force; "installed $dst"
    }
}
