# The right-hand menu's icons (2026-12-24, user: "오른쪽 메뉴 아이콘을 다같이 바꾸고싶어. tripo3d.ai ... 우리 게임 아트풍과 비슷한 아이콘으로"):
# cuts them out of output/art/tripo_ui/menu_sheet_b.png (Tripo web workspace, Nano Banana, style reference
# output/art/tripo_ui/style_ref.png = the top left of fm_s1.png) and lays them into AIGenerated/UI/FixedMap/fm_s1.png.
# Every icon has a closed white sticker line: all that lies outside it is cleared, and so are the holes that show the
# sheet's blue. FMClient.lua's R table holds the places. Run again after fm_atlas.ps1. -Preview <file>: a picture of the set.
param([string]$Preview)
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$atlas = "$root\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_s1.png"; $sheet = "$root\output\art\tripo_ui\menu_sheet_b.png"
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class TripoCut {
  public static Bitmap Cut(Bitmap s, int cx, int cy, int cw, int ch) {
    var b = s.Clone(new Rectangle(cx, cy, cw, ch), PixelFormat.Format32bppArgb); int w = cw, h = ch;
    var d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb); var p = new byte[w * h * 4]; Marshal.Copy(d.Scan0, p, 0, p.Length);
    double kb = 192, kg = 150, kr = 118; Func<int, bool> white = k => Math.Min(p[k * 4], Math.Min(p[k * 4 + 1], p[k * 4 + 2])) >= 226;
    Func<int, double> dist = k => Math.Sqrt(Math.Pow(p[k * 4] - kb, 2) + Math.Pow(p[k * 4 + 1] - kg, 2) + Math.Pow(p[k * 4 + 2] - kr, 2));
    Func<int, bool> line = k => { double a = (p[k * 4 + 2] - kr) / (255 - kr); return a > -.12 && Math.Abs(p[k * 4] - kb - (255 - kb) * a) < 22 && Math.Abs(p[k * 4 + 1] - kg - (255 - kg) * a) < 22; };   // a mix of the blue and the white line
    var o = new bool[w * h]; var q = new Queue<int>(); Action<int> put = k => { if (!o[k] && !white(k)) { o[k] = true; q.Enqueue(k); } };
    for (int x = 0; x < w; x++) { put(x); put((h - 1) * w + x); } for (int y = 0; y < h; y++) { put(y * w); put(y * w + w - 1); }
    while (q.Count > 0) { int k = q.Dequeue(), x = k % w, y = k / w; if (x > 0) put(k - 1); if (x < w - 1) put(k + 1); if (y > 0) put(k - w); if (y < h - 1) put(k + w); }
    for (int k = 0; k < w * h; k++) if (!o[k] && dist(k) < 34) { o[k] = true; q.Enqueue(k); }   // holes: from the sheet's blue out to the white line
    while (q.Count > 0) { int k = q.Dequeue(), x = k % w, y = k / w; foreach (int j in new[] { x > 0 ? k - 1 : k, x < w - 1 ? k + 1 : k, y > 0 ? k - w : k, y < h - 1 ? k + w : k })
      if (!o[j] && !white(j) && line(j)) { o[j] = true; q.Enqueue(j); } }
    // the biggest piece only
    var lab = new int[w * h]; int best = 0, bn = 0, cur = 0;
    for (int k0 = 0; k0 < w * h; k0++) { if (o[k0] || lab[k0] != 0) continue; cur++; int n = 0; lab[k0] = cur; q.Enqueue(k0);
      while (q.Count > 0) { int k = q.Dequeue(), x = k % w, y = k / w; n++; foreach (int j in new[] { x > 0 ? k - 1 : k, x < w - 1 ? k + 1 : k, y > 0 ? k - w : k, y < h - 1 ? k + w : k }) if (!o[j] && lab[j] == 0) { lab[j] = cur; q.Enqueue(j); } }
      if (n > bn) { bn = n; best = cur; } }
    int x0 = w, y0 = h, x1 = 0, y1 = 0;
    for (int k = 0; k < w * h; k++) { int x = k % w, y = k / w;
      if (lab[k] == best) { p[k * 4 + 3] = 255; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; continue; }
      bool near = false; for (int yy = Math.Max(0, y - 1); yy <= Math.Min(h - 1, y + 1) && !near; yy++) for (int xx = Math.Max(0, x - 1); xx <= Math.Min(w - 1, x + 1); xx++) if (lab[yy * w + xx] == best) { near = true; break; }
      double a = near ? Math.Max(0, Math.Min(1, (p[k * 4] - 196) / 40.0)) : 0; p[k * 4] = p[k * 4 + 1] = p[k * 4 + 2] = 255; p[k * 4 + 3] = (byte)(255 * a); }
    Marshal.Copy(p, 0, d.Scan0, p.Length); b.UnlockBits(d); x0 = Math.Max(0, x0 - 1); y0 = Math.Max(0, y0 - 1); x1 = Math.Min(w - 1, x1 + 1); y1 = Math.Min(h - 1, y1 + 1);
    var r = b.Clone(new Rectangle(x0, y0, x1 - x0 + 1, y1 - y0 + 1), PixelFormat.Format32bppArgb); b.Dispose(); return r;
  }
  public static void Place(Bitmap a, Bitmap c, int x, int y, int n) {
    for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) a.SetPixel(x + i, y + j, Color.FromArgb(0, 0, 0, 0));
    double s = (n - 8.0) / Math.Max(c.Width, c.Height); int w = (int)(c.Width * s), h = (int)(c.Height * s);
    using (var g = Graphics.FromImage(a)) { g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality; g.DrawImage(c, new Rectangle(x + (n - w) / 2, y + (n - h) / 2, w, h)); }
  }
}
'@
# name, the cell in the sheet (x, y, w, h), the place in the atlas (x, y, side)
$items = @(@('hudatt', 20, 20, 300, 300, 1804, 268, 240), @('hudnb', 350, 20, 310, 315, 1260, 536, 256), @('hudbuild', 690, 15, 320, 310, 1540, 536, 256),
    @('hudshop', 20, 350, 310, 335, 1804, 4, 240), @('hudset', 340, 345, 338, 330, 1260, 268, 256), @('hudcheat', 695, 335, 315, 325, 1540, 268, 256),
    @('chat', 30, 735, 290, 265, 996, 268, 256), @('gift', 350, 700, 325, 300, 1804, 536, 240))
$ms = New-Object IO.MemoryStream (, [IO.File]::ReadAllBytes($atlas)); $t = New-Object Drawing.Bitmap $ms
$a = $t.Clone((New-Object Drawing.Rectangle 0, 0, $t.Width, $t.Height), [Drawing.Imaging.PixelFormat]::Format32bppArgb); $s = New-Object Drawing.Bitmap $sheet
$v = New-Object Drawing.Bitmap 1040, 260; $g = [Drawing.Graphics]::FromImage($v); $g.Clear([Drawing.Color]::FromArgb(90, 130, 70)); $i = 0
foreach ($it in $items) { $c = [TripoCut]::Cut($s, $it[1], $it[2], $it[3], $it[4]); [TripoCut]::Place($a, $c, $it[5], $it[6], $it[7])
    $g.DrawImage($a, (New-Object Drawing.Rectangle ($i * 130), 0, 130, 130), (New-Object Drawing.Rectangle $it[5], $it[6], $it[7], $it[7]), 'Pixel'); $g.DrawImage($a, (New-Object Drawing.Rectangle ($i * 130 + 30), 160, 66, 66), (New-Object Drawing.Rectangle $it[5], $it[6], $it[7], $it[7]), 'Pixel')
    "{0} {1}x{2} -> {3},{4}" -f $it[0], $c.Width, $c.Height, $it[5], $it[6]; $c.Dispose(); $i++ }
$g.Dispose(); if ($Preview) { $v.Save($Preview) }; $a.Save($atlas, [Drawing.Imaging.ImageFormat]::Png); $a.Dispose(); $s.Dispose(); $t.Dispose()
