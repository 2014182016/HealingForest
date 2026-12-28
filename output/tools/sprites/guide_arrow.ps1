# The guide's arrow (2026-12-28, user: "make the guide arrow more casual"): a plump, round, sunny yellow arrow with a white
# sticker line, in place of the carved wooden one cut from the Tripo sheet. Drawn here from distance fields (a round box and
# a round triangle melted together), 4 x 4 samples a pixel, no outside picture. 224 x 256, at (600, 268) of
# AIGenerated/UI/FixedMap/fm_ui.png (FMClient texture 10, R.u_arrow). It is symmetric, so it reads the same turned any way.
#   guide_arrow.ps1                  puts it into fm_ui.png (every other pixel keeps its value) and prints the R line
#   guide_arrow.ps1 -Preview <file>  only draws it, on grass, sand and sea, upright and turned, large and as in the game
#   guide_arrow.ps1 -Bitmap          hands the picture to the caller (tripo_ui_atlas.ps1)
param([string]$Preview, [switch]$Bitmap)
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.Drawing
if (-not ('GuideArrow' -as [type])) { Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging;
public static class GuideArrow {
  public const int W = 224, H = 256; const double CX = 112;
  static double Clamp(double v, double a, double b) { return v < a ? a : (v > b ? b : v); }
  static double Step(double a, double b, double v) { double t = Clamp((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); }
  static double Box(double x, double y, double cx, double cy, double hw, double hh, double r) {
    double dx = Math.Abs(x - cx) - hw + r, dy = Math.Abs(y - cy) - hh + r;
    return Math.Min(Math.Max(dx, dy), 0) + Math.Sqrt(Math.Max(dx, 0) * Math.Max(dx, 0) + Math.Max(dy, 0) * Math.Max(dy, 0)) - r; }
  static double Tri(double x, double y, double[] p, double r) {
    double best = 1e9, side = 1e9;
    for (int i = 0; i < 3; i++) { int j = (i + 1) % 3; double ex = p[j * 2] - p[i * 2], ey = p[j * 2 + 1] - p[i * 2 + 1], vx = x - p[i * 2], vy = y - p[i * 2 + 1];
      double t = Clamp((vx * ex + vy * ey) / (ex * ex + ey * ey), 0, 1), qx = vx - ex * t, qy = vy - ey * t;
      best = Math.Min(best, qx * qx + qy * qy); side = Math.Min(side, ex * vy - ey * vx); }
    return (side > 0 ? -1 : 1) * Math.Sqrt(best) - r; }
  static readonly double[] Head = { 47, 137, 177, 137, 112, 203 };
  static double D(double x, double y) {   // the arrow's edge: below 0 inside
    double a = Box(x, y, CX, 84, 39, 65, 26), b = Tri(x, y, Head, 28), k = 16;
    double h = Clamp(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h); }
  static void Mix(double[] c, int rgb, double t) { t = Clamp(t, 0, 1);
    c[0] += (((rgb >> 16) & 255) - c[0]) * t; c[1] += (((rgb >> 8) & 255) - c[1]) * t; c[2] += ((rgb & 255) - c[2]) * t; }
  static double Capsule(double x, double y, double x0, double y0, double x1, double y1, double r) {
    double ex = x1 - x0, ey = y1 - y0, l = ex * ex + ey * ey, t = l > 0 ? Clamp(((x - x0) * ex + (y - y0) * ey) / l, 0, 1) : 0;
    double qx = x - x0 - ex * t, qy = y - y0 - ey * t; return Math.Sqrt(qx * qx + qy * qy) - r; }
  static double Sample(double x, double y, double[] c) {   // the colour in c, returns how solid it is
    double d = D(x, y); if (d > 17.5) return 0;
    c[0] = c[1] = c[2] = 255; if (d > 8) return 1;          // the white sticker line
    c[0] = 0x9c; c[1] = 0x52; c[2] = 0x1c; if (d > 0) return 1;   // the warm brown rim
    double f = D(x, y + 11);                                 // the face stands 11 px over its own thick foot
    c[0] = 0xf0; c[1] = 0x8a; c[2] = 0x1e; if (f > 0) return 1;
    c[0] = 0xff; c[1] = 0xe7; c[2] = 0x6e; Mix(c, 0xffcf3c, Step(30, 120, y)); Mix(c, 0xffb42a, Step(120, 222, y));
    double nx = D(x + .5, y) - D(x - .5, y), ny = D(x, y + .5) - D(x, y - .5);
    Mix(c, 0xfff6bf, Step(-9, -5, d) * Clamp(-.45 * nx - .9 * ny, 0, 1) * .95);   // a light edge at the top left
    double s = Math.Min(Capsule(x, y, 90, 46, 90, 78, 6.5), Capsule(x, y, 90, 97, 90, 97, 6.5));
    if (s < 0) Mix(c, 0xffffff, .88);                        // the shine: a long drop and a small one
    return 1; }
  public static Bitmap Draw() {
    const int S = 4; var b = new Bitmap(W, H, PixelFormat.Format32bppArgb); var c = new double[3];
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { double a = 0, r = 0, g = 0, l = 0;
      for (int j = 0; j < S; j++) for (int i = 0; i < S; i++) { double q = Sample(x + (i + .5) / S, y + (j + .5) / S, c); if (q > 0) { a += q; r += c[0]; g += c[1]; l += c[2]; } }
      b.SetPixel(x, y, a > 0 ? Color.FromArgb((int)Math.Round(a / (S * S) * 255), (int)(r / a), (int)(g / a), (int)(l / a)) : Color.FromArgb(0, 255, 255, 255)); }
    return b; }
  public static void Put(Bitmap sheet, Bitmap s, int X, int Y) { for (int y = 0; y < s.Height; y++) for (int x = 0; x < s.Width; x++) sheet.SetPixel(X + x, Y + y, s.GetPixel(x, y)); }
}
'@ }
$pic = [GuideArrow]::Draw()
if ($Bitmap) { return $pic }
if ($Preview) {
    $v = New-Object Drawing.Bitmap 1100, 330; $g = [Drawing.Graphics]::FromImage($v); $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'; $i = 0
    foreach ($c in '#7fc23a', '#e9cf9c', '#3fc3e6') { $g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($c))), $i * 260, 0, 260, 330); $g.DrawImage($pic, $i * 260 + 18, 36, 224, 256); $i++ }
    $g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#7fc23a'))), 780, 0, 320, 330); $i = 0
    foreach ($r in 0, 90, 180, -90) { $g.ResetTransform(); $g.TranslateTransform(860 + 150 * ($i % 2), 90 + 150 * [Math]::Floor($i / 2)); $g.RotateTransform($r); $g.DrawImage($pic, -38, -44, 77, 88); $i++ }
    $g.Dispose(); $v.Save($Preview); $v.Dispose(); "preview $Preview"; return }
$dst = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_ui.png')).Path
$ms = New-Object IO.MemoryStream (, [IO.File]::ReadAllBytes($dst)); $sheet = New-Object Drawing.Bitmap $ms
[GuideArrow]::Put($sheet, $pic, 600, 268); $sheet.Save($dst, [Drawing.Imaging.ImageFormat]::Png); $sheet.Dispose(); $ms.Dispose()
$n = [Globalization.CultureInfo]::InvariantCulture; $f = '0.#####'
'    u_arrow = {{ 10, {0}, {1}, {2}, {3}, {4} }},' -f (600 / 1024).ToString($f, $n), (1 - (268 + 256) / 1024).ToString($f, $n), (224 / 1024).ToString($f, $n), (256 / 1024).ToString($f, $n), (224 / 256).ToString('0.####', $n)
