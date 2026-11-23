<#
Turns the flat magenta (or green) background of a generated picture transparent, so the picture can go to image-to-3D
without a coloured fringe. The background colour is read from the four corners; pixels close to it become transparent,
pixels a little further get partial transparency, and the leftover tint is pulled out of edge pixels (de-spill).
Usage: key_background.ps1 -In a.png -Out a_cut.png [-Tol 70] [-Soft 50]
#>
param([Parameter(Mandatory)][string]$In, [Parameter(Mandatory)][string]$Out, [int]$Tol = 70, [int]$Soft = 50)
Add-Type -AssemblyName System.Drawing
if (-not ('BgKey' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class BgKey {
  public static string Run(string inPath, string outPath, int tol, int soft) {
    using (var src = new Bitmap(inPath)) using (var bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb)) {
      using (var g = Graphics.FromImage(bmp)) g.DrawImage(src, 0, 0, src.Width, src.Height);
      int w = bmp.Width, h = bmp.Height; var r = new Rectangle(0, 0, w, h); var d = bmp.LockBits(r, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
      var p = new byte[d.Stride * h]; Marshal.Copy(d.Scan0, p, 0, p.Length);
      // background = average of four 8x8 corner patches (BGRA order)
      double kb = 0, kg = 0, kr = 0; int n = 0;
      foreach (var c in new[] { new[] { 0, 0 }, new[] { w - 8, 0 }, new[] { 0, h - 8 }, new[] { w - 8, h - 8 } })
        for (int y = c[1]; y < c[1] + 8; y++) for (int x = c[0]; x < c[0] + 8; x++) { int i = y * d.Stride + x * 4; kb += p[i]; kg += p[i + 1]; kr += p[i + 2]; n++; }
      kb /= n; kg /= n; kr /= n;
      bool magenta = kr > kg + 60 && kb > kg + 60;   // otherwise a green screen
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        int i = y * d.Stride + x * 4; double b = p[i], gg = p[i + 1], rr = p[i + 2];
        double dist = Math.Sqrt((b - kb) * (b - kb) + (gg - kg) * (gg - kg) + (rr - kr) * (rr - kr));
        double a = dist <= tol ? 0 : dist >= tol + soft ? 1 : (dist - tol) / soft;
        // a darker magenta shadow cast on the background is background too: red and blue both far above green
        if (magenta) { double ex = Math.Min(rr, b) - gg; if (ex > 90) a = 0; else if (ex > 60) a = Math.Min(a, (90 - ex) / 30); }
        if (a < 1) {   // de-spill: take the key colour's excess channel back down on edge pixels
          if (magenta) { double m = Math.Min(rr, b), lim = gg + (m - gg) * a; if (m > lim) { rr = Math.Min(rr, lim + (rr - m)); b = Math.Min(b, lim + (b - m)); } }
          else { double lim = Math.Max(rr, b); if (gg > lim) gg = lim + (gg - lim) * a; }
        }
        p[i] = (byte)b; p[i + 1] = (byte)gg; p[i + 2] = (byte)rr; p[i + 3] = (byte)Math.Round(255 * a);
      }
      Marshal.Copy(p, 0, d.Scan0, p.Length); bmp.UnlockBits(d); bmp.Save(outPath, ImageFormat.Png);
      return (magenta ? "magenta" : "green") + " key " + (int)kr + "," + (int)kg + "," + (int)kb;
    }
  }
}
'@
}
[BgKey]::Run((Resolve-Path $In).Path, [System.IO.Path]::GetFullPath($Out), $Tol, $Soft)
