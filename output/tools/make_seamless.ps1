<#
Makes a ground tile repeat without visible seams.
1. Crops a margin off every side (removes a painted border such as the dark rim on the grass tile) and scales back up.
2. Wrap-blend, once across and once down: the tile is mixed with a copy of itself shifted by half. Near the tile's edges the
   shifted copy is used, so the left edge meets the right edge (and top meets bottom) with the same pixels; in the middle the
   original is used, which hides the shifted copy's own seam. The weight eases smoothly between the two.
Usage: make_seamless.ps1 -In tile.png -Out tile_seamless.png [-Crop 0.05] [-Blend 0.25]
#>
param([Parameter(Mandatory)][string]$In, [Parameter(Mandatory)][string]$Out, [double]$Crop = 0.05, [double]$Blend = 0.25)
Add-Type -AssemblyName System.Drawing
if (-not ('Seamless' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class Seamless {
  static double Ease(double t) { t = Math.Max(0, Math.Min(1, t)); return t * t * (3 - 2 * t); }
  // one pass: horizontal when across is true, vertical otherwise
  static byte[] Pass(byte[] src, int w, int h, bool across, double blend) {
    var dst = new byte[src.Length]; int n = across ? w : h; double band = n * blend;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int p = across ? x : y; double a = Ease(Math.Min(p, n - 1 - p) / band);   // 0 at the edges, 1 in the middle
      int sx = across ? (x + w / 2) % w : x, sy = across ? y : (y + h / 2) % h;
      int i = (y * w + x) * 4, j = (sy * w + sx) * 4;
      for (int c = 0; c < 4; c++) dst[i + c] = (byte)Math.Round(src[i + c] * a + src[j + c] * (1 - a));
    }
    return dst;
  }
  public static void Run(string inPath, string outPath, double crop, double blend) {
    using (var im = new Bitmap(inPath)) {
      int W = im.Width, H = im.Height, cx = (int)(W * crop), cy = (int)(H * crop);
      using (var bmp = new Bitmap(W, H, PixelFormat.Format32bppArgb)) {
        using (var g = Graphics.FromImage(bmp)) { g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
          g.DrawImage(im, new Rectangle(0, 0, W, H), new Rectangle(cx, cy, W - 2 * cx, H - 2 * cy), GraphicsUnit.Pixel); }
        var r = new Rectangle(0, 0, W, H); var d = bmp.LockBits(r, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        var buf = new byte[d.Stride * H]; Marshal.Copy(d.Scan0, buf, 0, buf.Length);
        buf = Pass(Pass(buf, W, H, true, blend), W, H, false, blend);
        Marshal.Copy(buf, 0, d.Scan0, buf.Length); bmp.UnlockBits(d); bmp.Save(outPath, ImageFormat.Png);
      }
    }
  }
}
'@
}
[Seamless]::Run((Resolve-Path $In).Path, [System.IO.Path]::GetFullPath($Out), $Crop, $Blend)
"saved $Out"
