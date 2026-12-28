# The UI pictures of 2026-12-24 (user: "ui 디자인 개선은 먼저 tripo로 원화 그리기 진행"): cuts the Tripo sheets output/art/tripo_ui/ui_a.png
# (arrow, acorn, letters, badges) and bars_a.png / bars_b.png (bar frame, window planks, scroll, bar fill) and lays them
# into a new sheet AIGenerated/UI/FixedMap/fm_ui.png (1024 x 1024, FMClient texture 10 = TexUi). The cutter is the one of
# tripo_menu_icons.ps1 (its TripoCut class is read from there), without its search for holes. Drawn here, not on Tripo: the
# white paw print, the feathered band and the toast strip. Prints the R lines for FMClient. -Preview <file>: the sheet on green.
param([string]$Preview)
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.Drawing, PresentationCore, WindowsBase
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path; $art = "$root\output\art\tripo_ui"
$out = "$root\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_ui.png"
$src = [regex]::Match([IO.File]::ReadAllText("$PSScriptRoot\tripo_menu_icons.ps1"), "(?s)TypeDefinition @'\r?\n(.*?)\r?\n'@").Groups[1].Value
$src = $src.Replace('dist(k) < 34', 'false')
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging;
public static class UiMake {
  // the glossy bar in white: its light and dark kept, its colour taken out (tinted in the game), its corners rounded
  public static Bitmap Gloss(Bitmap s, Rectangle r) {
    var b = new Bitmap(r.Width, r.Height, PixelFormat.Format32bppArgb); var l = new double[r.Width, r.Height];
    for (int y = 0; y < r.Height; y++) for (int x = 0; x < r.Width; x++) { var c = s.GetPixel(r.X + x, r.Y + y); l[x, y] = .3 * c.R + .59 * c.G + .11 * c.B; }
    double mid = l[r.Width / 2, r.Height / 2]; double rad = r.Height * .34;
    for (int y = 0; y < r.Height; y++) for (int x = 0; x < r.Width; x++) {
      double v = Math.Max(0, Math.Min(1, .80 + (l[x, y] - mid) / mid * .75)); int g = (int)(v * 255);
      double dx = Math.Max(0, Math.Max(rad - x - .5, x + .5 - (r.Width - rad))), dy = Math.Max(0, Math.Max(rad - y - .5, y + .5 - (r.Height - rad)));
      double a = Math.Max(0, Math.Min(1, rad - Math.Sqrt(dx * dx + dy * dy) + .5)); b.SetPixel(x, y, Color.FromArgb((int)(a * 255), g, g, g)); }
    return b; }
  // a target zone on a bar (2026-12-24, user: "프로그레스바에 색상에 블러가 적용된게 이상해 퀄리티 좋게"): a clean slab with small round
  // corners, a dark rim, a bright line under its upper edge and a shade at its foot; drawn four times as large, so its edges are smooth
  public static Bitmap Band(int w, int h) {
    int S = 4, W = w * S, H = h * S; var big = new Bitmap(W, H, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(big)) { g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
      Action<double, double, double, double, double, int, int> box = (x, y, ww, hh, r, c0, c1) => { using (var p = new System.Drawing.Drawing2D.GraphicsPath()) { float X = (float)x * S, Y = (float)y * S, Q = (float)ww * S, Z = (float)hh * S, D = (float)r * 2 * S;
        p.AddArc(X, Y, D, D, 180, 90); p.AddArc(X + Q - D, Y, D, D, 270, 90); p.AddArc(X + Q - D, Y + Z - D, D, D, 0, 90); p.AddArc(X, Y + Z - D, D, D, 90, 90); p.CloseFigure();
        using (var br = new System.Drawing.Drawing2D.LinearGradientBrush(new RectangleF(X, Y - 1, Q, Z + 2), Color.FromArgb(c0, c0, c0), Color.FromArgb(c1, c1, c1), 90f)) g.FillPath(br, p); } };
      box(0, 0, w, h, 17, 128, 104); box(6, 6, w - 12, h - 12, 12, 246, 206); box(13, 12, w - 26, h * .17, 6, 255, 255); }
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb); using (var g = Graphics.FromImage(b)) { g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality; g.DrawImage(big, new Rectangle(0, 0, w, h)); }
    big.Dispose(); return b; }
  // how a marshmallow browns, 0 .. 1.2 (FMClient ROASTC), as one smooth strip
  public static Bitmap Toast(int w, int h) {
    double[,] c = { { 0, 255, 250, 240 }, { .3, 250, 232, 190 }, { .6, 238, 184, 96 }, { .82, 204, 132, 58 }, { 1, 110, 60, 28 }, { 1.2, 40, 26, 18 } };
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb); double rad = h * .34;
    for (int x = 0; x < w; x++) { double v = 1.2 * x / (w - 1); int i = 0; while (i < 4 && v > c[i + 1, 0]) i++; double f = (v - c[i, 0]) / (c[i + 1, 0] - c[i, 0]);
      for (int y = 0; y < h; y++) { double t = (double)y / h, s = t < .18 ? 1.08 : 1.02 - .2 * t; Func<int, int> q = k => (int)Math.Max(0, Math.Min(255, (c[i, k] + (c[i + 1, k] - c[i, k]) * f) * s));
        double dx = Math.Max(0, Math.Max(rad - x - .5, x + .5 - (w - rad))), dy = Math.Max(0, Math.Max(rad - y - .5, y + .5 - (h - rad)));
        double a = Math.Max(0, Math.Min(1, rad - Math.Sqrt(dx * dx + dy * dy) + .5)); b.SetPixel(x, y, Color.FromArgb((int)(a * 255), q(1), q(2), q(3))); } }
    return b; }
}
'@
function Read-Sheet([string]$f) {   # (Tripo hands out WebP pictures named .png: Windows' own decoder reads them)
    $s = [IO.File]::OpenRead($f); $d = [Windows.Media.Imaging.BitmapDecoder]::Create($s, 'PreservePixelFormat', 'OnLoad'); $e = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($d.Frames[0])); $m = New-Object IO.MemoryStream; $e.Save($m); $s.Close(); return (New-Object Drawing.Bitmap $m) }
$ui = Read-Sheet "$art\ui_a.png"; $ba = Read-Sheet "$art\bars_a.png"; $bb = Read-Sheet "$art\bars_b.png"
$a = New-Object Drawing.Bitmap 1024, 1024, ([Drawing.Imaging.PixelFormat]::Format32bppArgb); $g = [Drawing.Graphics]::FromImage($a)
$g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $inv = [Globalization.CultureInfo]::InvariantCulture
function Lay([string]$name, $c, [int]$x, [int]$y, [int]$maxW, [int]$maxH) {
    $s = [Math]::Min(1.0, [Math]::Min($maxW / $c.Width, $maxH / $c.Height)); $w = [int]($c.Width * $s); $h = [int]($c.Height * $s)
    $script:g.DrawImage($c, (New-Object Drawing.Rectangle $x, $y, $w, $h))
    '    {0} = {{ 10, {1}, {2}, {3}, {4}, {5} }},' -f $name, ($x / 1024).ToString('0.#####', $inv), (1 - ($y + $h) / 1024).ToString('0.#####', $inv), ($w / 1024).ToString('0.#####', $inv), ($h / 1024).ToString('0.#####', $inv), ($w / $h).ToString('0.####', $inv) }
Lay 'u_frame' ([TripoCut]::Cut($ba, 295, 8, 600, 144)) 4 4 580 132
Lay 'u_blue' ([TripoCut]::Cut($ba, 305, 436, 575, 140)) 4 140 580 124
Lay 'u_night' ([TripoCut]::Cut($ba, 305, 576, 575, 126)) 4 268 580 124
Lay 'u_scroll' ([TripoCut]::Cut($ba, 295, 703, 595, 144)) 4 392 580 132
Lay 'u_gloss' ([UiMake]::Gloss($bb, (New-Object Drawing.Rectangle 275, 204, 637, 90))) 4 528 580 90
Lay 'u_band' ([UiMake]::Band(256, 84)) 4 628 256 84
Lay 'u_toast' ([UiMake]::Toast(384, 64)) 4 724 384 64
Lay 'u_arrow' (& "$PSScriptRoot\guide_arrow.ps1" -Bitmap) 600 268 256 256   # (2026-12-28: the plump yellow arrow; the wooden one stays in ui_a.png)
Lay 'u_acorn' ([TripoCut]::Cut($ui, 755, 15, 230, 270)) 860 4 160 160
Lay 'u_moon' ([TripoCut]::Cut($ui, 765, 485, 255, 255)) 860 170 160 160
Lay 'u_tools' ([TripoCut]::Cut($ui, 278, 762, 248, 245)) 860 336 160 160
Lay 'u_bolt' ([TripoCut]::Cut($ui, 526, 762, 246, 245)) 860 502 160 160
Lay 'u_letter' ([TripoCut]::Cut($ui, 20, 335, 290, 220)) 600 532 256 200
Lay 'u_letter2' ([TripoCut]::Cut($ui, 500, 325, 270, 285)) 600 736 256 280
$p = New-Object Drawing.Bitmap 128, 128, ([Drawing.Imaging.PixelFormat]::Format32bppArgb); $q = [Drawing.Graphics]::FromImage($p); $q.SmoothingMode = 'AntiAlias'; $wb = [Drawing.Brushes]::White
$path = New-Object Drawing.Drawing2D.GraphicsPath; $path.AddClosedCurve([Drawing.PointF[]]@((New-Object Drawing.PointF 64, 58), (New-Object Drawing.PointF 92, 82), (New-Object Drawing.PointF 94, 108), (New-Object Drawing.PointF 64, 106), (New-Object Drawing.PointF 34, 108), (New-Object Drawing.PointF 36, 82)), .6); $q.FillPath($wb, $path)
foreach ($t in @(@(18, 56, -28), @(46, 28, -8), @(82, 28, 8), @(110, 56, 28))) { $q.ResetTransform(); $q.TranslateTransform($t[0], $t[1]); $q.RotateTransform($t[2]); $q.FillEllipse($wb, -12, -17, 24, 34) }
$q.Dispose(); Lay 'u_paw' $p 270 628 84 84
if (Test-Path "$art\gramophone_b.png") { $gr = Read-Sheet "$art\gramophone_b.png"
    # its backdrop is a plain light grey inside a white sticker line: the grey goes, the line stays
    $src2 = $src.Replace('kb = 192, kg = 150, kr = 118', 'kb = 214, kg = 214, kr = 214').Replace('TripoCut', 'GreyCut').Replace('>= 226', '>= 240'); Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src2
    Lay 'u_gram' ([GreyCut]::Cut($gr, 240, 140, 560, 740)) 860 668 160 200 }
$g.Dispose(); $a.Save($out, [Drawing.Imaging.ImageFormat]::Png)
if ($Preview) { $v = New-Object Drawing.Bitmap 1024, 1024; $h = [Drawing.Graphics]::FromImage($v); $h.Clear([Drawing.Color]::FromArgb(90, 130, 70)); $h.DrawImage($a, 0, 0, 1024, 1024); $h.Dispose(); $v.Save($Preview) }
