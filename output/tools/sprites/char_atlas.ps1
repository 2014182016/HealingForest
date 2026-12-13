# Character screen icons (2026-12-01) -> Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/UI/FixedMap/fm_char.png (2048 x 2048,
# 8 x 8 cells of 256) and the rect lines output/tools/sprites/char_atlas_rects.txt (pasted into FMClient.lua R, texture 7).
#   items: output/art/char_acc/<picture>.png (Tripo Nano Banana pictures on flat light grey): the grey is flood-filled
#          away from the border, the object cropped and fitted into its cell
#   faces: the Pspsps face textures (T_Chibi_Emo_XX, see-through): the band of the features is cropped
# Usage (repository root): powershell -ExecutionPolicy Bypass -File output/tools/sprites/char_atlas.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
if (-not ('CharKey' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class CharKey {
  // flood fill from the border through light, grey, smoothly changing pixels; returns the cut-out cropped to the object
  public static Bitmap Cut(string path, int tol) {
    using (var src = new Bitmap(path)) {
      var bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
      using (var g = Graphics.FromImage(bmp)) g.DrawImage(src, 0, 0, src.Width, src.Height);
      int w = bmp.Width, h = bmp.Height; var r = new Rectangle(0, 0, w, h);
      var d = bmp.LockBits(r, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
      var p = new byte[d.Stride * h]; Marshal.Copy(d.Scan0, p, 0, p.Length);
      var bg = new bool[w * h]; var q = new Queue<int>();
      // background: light grey, or close to the colour of the four corners (a coloured background for a white object)
      int c0 = 5 * d.Stride + 5 * 4; int kb = p[c0], kg = p[c0 + 1], kr = p[c0 + 2];
      bool tinted = Math.Max(kr, Math.Max(kg, kb)) - Math.Min(kr, Math.Min(kg, kb)) > 20;
      Func<int, bool> greyish = i => { int b = p[i], gg = p[i + 1], rr = p[i + 2];
        if (tinted) return Math.Abs(b - kb) + Math.Abs(gg - kg) + Math.Abs(rr - kr) < 90;
        int mx = Math.Max(rr, Math.Max(gg, b)), mn = Math.Min(rr, Math.Min(gg, b)); return mx - mn < 14 && mx > 150; };
      for (int x = 0; x < w; x++) { q.Enqueue(x); q.Enqueue((h - 1) * w + x); }
      for (int y = 0; y < h; y++) { q.Enqueue(y * w); q.Enqueue(y * w + w - 1); }
      while (q.Count > 0) {
        int k = q.Dequeue(); if (bg[k]) continue; int i = (k / w) * d.Stride + (k % w) * 4;
        if (!greyish(i)) continue; bg[k] = true;
        int x = k % w, y = k / w;
        foreach (var n in new[] { k - 1, k + 1, k - w, k + w }) {
          if (n < 0 || n >= w * h || bg[n]) continue; int nx = n % w; if (Math.Abs(nx - x) > 1) continue;
          int j = (n / w) * d.Stride + nx * 4;
          if (Math.Abs(p[j] - p[i]) + Math.Abs(p[j + 1] - p[i + 1]) + Math.Abs(p[j + 2] - p[i + 2]) <= tol) q.Enqueue(n);
        }
      }
      var rowN = new int[h]; var colN = new int[w];
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        int k = y * w + x, i = y * d.Stride + x * 4;
        if (bg[k]) { p[i + 3] = 0; continue; }
        rowN[y]++; colN[x]++;
        // a soft edge: pixels touching the background and close to grey fade
        bool edge = (x > 0 && bg[k - 1]) || (x < w - 1 && bg[k + 1]) || (y > 0 && bg[k - w]) || (y < h - 1 && bg[k + w]);
        if (edge && greyish(i)) p[i + 3] = 110;
      }
      // the box: rows and columns with a few object pixels (a stray speck far away does not count)
      int x0 = 0, y0 = 0, x1 = w - 1, y1 = h - 1;
      while (x0 < w - 1 && colN[x0] < 18) x0++; while (x1 > x0 && colN[x1] < 18) x1--;
      while (y0 < h - 1 && rowN[y0] < 18) y0++; while (y1 > y0 && rowN[y1] < 18) y1--;
      Marshal.Copy(p, 0, d.Scan0, p.Length); bmp.UnlockBits(d);
      var crop = bmp.Clone(new Rectangle(x0, y0, x1 - x0 + 1, y1 - y0 + 1), PixelFormat.Format32bppArgb); bmp.Dispose();
      return crop;
    }
  }
  // the box round every pixel with some alpha
  public static Rectangle Box(Bitmap b) {
    int x0 = b.Width, y0 = b.Height, x1 = 0, y1 = 0;
    for (int y = 0; y < b.Height; y++) for (int x = 0; x < b.Width; x++) if (b.GetPixel(x, y).A > 20) { if (x < x0) x0 = x; if (y < y0) y0 = y; if (x > x1) x1 = x; if (y > y1) y1 = y; }
    return new Rectangle(x0, y0, x1 - x0 + 1, y1 - y0 + 1);
  }
}
'@
}
$items = [ordered]@{
    hat_hiking = 'icon_hiking'; glasses_red = 'v2_icon_redglasses'; hat_straw = 'hat_straw'; hat_chef = 'icon_chef'; hat_beanie = 'hat_beanie'
    glasses_round = 'v2_glasses_round'; glasses_sun = 'v2_glasses_sun'; glasses_heart = 'v2_glasses_heart'
    cloth_apron = 'cloth_apron'; cloth_apron_basic = 'icon_apron_basic'; cloth_scarf = 'cloth_scarf'; cloth_vest = 'cloth_vest'
    body_bag = 'icon_breadbag'; bag_backpack = 'bag_backpack'
    tool_pan = 'icon_pan'; tool_spade = 'icon_spade'; tool_baton = 'icon_baton'; tool_whirligig = 'icon_whirligig'; tool_fish = 'icon_fish'; tool_meat = 'icon_meat'
    grill = 'grill'
}
$faces = '03', '04', '06', '08', '11', '13', '14', '15', '20', '22'
$SIZE = 2048; $CELL = 256
$atlas = New-Object Drawing.Bitmap $SIZE, $SIZE, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($atlas); $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
$inv = [Globalization.CultureInfo]::InvariantCulture
$lines = New-Object Collections.Generic.List[string]
$n = 0
function Put($bmp, [string]$name, [double]$fill) {
    $cx = ($script:n % 8) * $CELL; $cy = [math]::Floor($script:n / 8) * $CELL; $script:n++
    $k = [math]::Min(($CELL * $fill) / $bmp.Width, ($CELL * $fill) / $bmp.Height)
    $w = $bmp.Width * $k; $h = $bmp.Height * $k
    $g.DrawImage($bmp, [single]($cx + ($CELL - $w) / 2), [single]($cy + ($CELL - $h) / 2), [single]$w, [single]$h)
    $u = ($cx + 2) / $SIZE; $v = 1 - ($cy + $CELL - 2) / $SIZE; $wh = ($CELL - 4) / $SIZE
    $script:lines.Add(('ci_{0} = {{ 7, {1}, {2}, {3}, {3}, 1 }}' -f $name, $u.ToString('0.#####', $inv), $v.ToString('0.#####', $inv), $wh.ToString('0.#####', $inv)))
}
foreach ($kv in $items.GetEnumerator()) {
    $src = Join-Path $root "output\art\char_acc\$($kv.Value).png"
    if (-not (Test-Path $src)) { Write-Host "missing $src"; $n++; continue }
    $cut = [CharKey]::Cut($src, 9); Put $cut $kv.Key 0.9; $cut.Save((Join-Path $root "output\art\char_acc\cut_$($kv.Key).png")); $cut.Dispose()
}
# faces: the features band of each face texture, drawn on a cat-face disc in the game
$emo = Join-Path $root 'Assets\Vulcanus\MyAssets\ImportAssets\Suriyun\Pspsps\Textures\Emotions'
foreach ($f in $faces) {
    $b = [Drawing.Bitmap]::FromFile((Join-Path $emo "T_Chibi_Emo_$f.png"))
    $box = [CharKey]::Box($b)
    $pad = [int]($box.Width * .06)
    $r = New-Object Drawing.Rectangle ([math]::Max(0, $box.X - $pad)), ([math]::Max(0, $box.Y - $pad)), ([math]::Min($b.Width - $box.X + $pad, $box.Width + 2 * $pad)), ([math]::Min($b.Height - $box.Y + $pad, $box.Height + 2 * $pad))
    $c = $b.Clone($r, [Drawing.Imaging.PixelFormat]::Format32bppArgb); $b.Dispose()
    Put $c "face_$f" 0.92; $c.Dispose()
}
$g.Dispose()
$out = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_char.png'
$atlas.Save($out, [Drawing.Imaging.ImageFormat]::Png); $atlas.Dispose()
[IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'char_atlas_rects.txt'), $lines)
"atlas $out, $($lines.Count) icons"

# the build-window thumbnails live in the bottom half (2026-12-13)
& (Join-Path $PSScriptRoot 'build_thumbs_atlas.ps1')
