# Pastes the Meshy-made UI pictures (2026-12-15, user: "레시피 아이콘, 마시멜로 미니게임에 필요한 이미지는 meshy ai 사용해서
# 추가해줘. 기존 아트풍과 비슷하게") into AIGenerated/UI/FixedMap/fm_s1.png. Sources: output/art/meshy_ui/hfm_*.png
# (Nano Banana Pro in the Meshy web workspace, style ref output/art/meshy_ui/style_ref.png = four fm_char item icons).
# Each picture's flat background is cut away by a flood fill from the border (a small colour step between neighbours and a
# limit on the distance to the border colour), only the biggest object is kept (drops a floating shadow), edges are
# softened, then the object is fitted into its box. Places (top-left, pixels) and FMClient.lua R entries:
#   recipe   (1716, 860) 256 x 256  -> R.recipebook (replaces the hand-drawn card of hud_icons.ps1 -Only "1716,860"); since
#            2026-12-15 later hfm_recipe2_1.png, made with the gathering icons (herb, logs, mallet, board) as style ref
#            (output/art/meshy_ui/style_ref_gather.png), user: "기존 채집 아이콘과 같은 아트풍으로 레시피 아이콘"
#            2026-12-16: hfm_recipe3_2.png (a chunky gingham cookbook and spoon), style ref = the cooking icons pan,
#            board, pot, menu board (style_ref_cook.png), user: "조리하는 아이콘 이미지랑 비슷하게 맞춰줘"
#            2026-12-16 later: dropped; R.recipebook now uses the menu board of the R.icons grid;
#            the box now holds the flame below
#   flame    (1716, 860) 256 x 256  -> R.roastflame: hfm_flame_1.png, soft painted flames in the bg_camp style (2026-12-16)
#   campfire (384, 1792) 320 x 256  -> R.roastfire
#            2026-12-16: hfm_firebase.png (stones and glowing logs only, no flames; style ref = the bg_camp picture
#            output/art/meshy_ui/style_ref_bgcamp.png), the flames are drawn by FMClient; user: "마시멜로 불 기존 미니게임 이미지랑 맞춰줘"
#   mallow   (704, 1792) 256 x 256  -> R.mallow
#   stick    (960, 1792) 640 x 64   -> R.roaststick
# Run again after fm_atlas.ps1 has rebuilt fm_s1.png. -Preview <dir> also saves each cut picture alone.
param([string]$Preview)
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$atlas = Join-Path $root "Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/UI/FixedMap/fm_s1.png"
$src = Join-Path $root "output/art/meshy_ui"
if (-not ('MeshyCut' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class MeshyCut {
  public static Bitmap Cut(string path, int tol, int step) {
    Bitmap bmp;
    using (var s = new Bitmap(path)) { bmp = new Bitmap(s.Width, s.Height, PixelFormat.Format32bppArgb); using (var g = Graphics.FromImage(bmp)) g.DrawImage(s, 0, 0, s.Width, s.Height); }
    int w = bmp.Width, h = bmp.Height; var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
    var p = new byte[d.Stride * h]; Marshal.Copy(d.Scan0, p, 0, p.Length); int S = d.Stride;
    double kb = 0, kg = 0, kr = 0; int n = 0;
    for (int x = 0; x < w; x += 4) foreach (int y in new[] { 0, h - 1 }) { int i = y * S + x * 4; kb += p[i]; kg += p[i + 1]; kr += p[i + 2]; n++; }
    kb /= n; kg /= n; kr /= n;
    Func<int, double> dist = i => Math.Sqrt((p[i] - kb) * (p[i] - kb) + (p[i + 1] - kg) * (p[i + 1] - kg) + (p[i + 2] - kr) * (p[i + 2] - kr));
    Func<int, int, int> diff = (a, b) => Math.Max(Math.Abs(p[a] - p[b]), Math.Max(Math.Abs(p[a + 1] - p[b + 1]), Math.Abs(p[a + 2] - p[b + 2])));
    var bg = new bool[w * h]; var q = new Queue<int>();
    for (int x = 0; x < w; x++) foreach (int y in new[] { 0, h - 1 }) { int k = y * w + x; if (!bg[k] && dist(y * S + x * 4) <= tol) { bg[k] = true; q.Enqueue(k); } }
    for (int y = 0; y < h; y++) foreach (int x in new[] { 0, w - 1 }) { int k = y * w + x; if (!bg[k] && dist(y * S + x * 4) <= tol) { bg[k] = true; q.Enqueue(k); } }
    int[] dx = { 1, -1, 0, 0 }, dy = { 0, 0, 1, -1 };
    while (q.Count > 0) {
      int k = q.Dequeue(), x = k % w, y = k / w, i = y * S + x * 4;
      for (int j = 0; j < 4; j++) { int nx = x + dx[j], ny = y + dy[j]; if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue; int nk = ny * w + nx; if (bg[nk]) continue; int ni = ny * S + nx * 4;
        if (diff(i, ni) <= step && dist(ni) <= tol) { bg[nk] = true; q.Enqueue(nk); } }
    }
    // keep only the biggest object (a floating shadow is a separate blob)
    var lab = new int[w * h]; int best = 0, bestN = 0, cur = 0;
    for (int k0 = 0; k0 < w * h; k0++) {
      if (bg[k0] || lab[k0] != 0) continue; cur++; int cnt = 0; lab[k0] = cur; q.Enqueue(k0);
      while (q.Count > 0) { int k = q.Dequeue(), x = k % w, y = k / w; cnt++;
        for (int j = 0; j < 4; j++) { int nx = x + dx[j], ny = y + dy[j]; if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue; int nk = ny * w + nx; if (bg[nk] || lab[nk] != 0) continue; lab[nk] = cur; q.Enqueue(nk); } }
      if (cnt > bestN) { bestN = cnt; best = cur; }
    }
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int k = y * w + x, i = y * S + x * 4;
      if (lab[k] != best) { p[i + 3] = 0; continue; }
      bool edge = false;   // within two pixels of the background: soften by how far it is from the background colour
      for (int yy = Math.Max(0, y - 2); yy <= Math.Min(h - 1, y + 2) && !edge; yy++) for (int xx = Math.Max(0, x - 2); xx <= Math.Min(w - 1, x + 2); xx++) if (lab[yy * w + xx] != best) { edge = true; break; }
      double a = edge ? Math.Max(.2, Math.Min(1, (dist(i) - tol) / (kr > 180 && kb > 180 && kg < 90 ? 150.0 : 70.0))) : 1;   // (a magenta key: a wider soft edge)
      if (edge && a < 1) {   // take the background colour back out of an edge pixel (no purple or grey fringe; 2026-12-16)
        double[] kc = { kb, kg, kr }; for (int c = 0; c < 3; c++) p[i + c] = (byte)Math.Max(0, Math.Min(255, Math.Round((p[i + c] - (1 - a) * kc[c]) / a)));
      }
      p[i + 3] = (byte)Math.Round(255 * a);
    }
    Marshal.Copy(p, 0, d.Scan0, p.Length); bmp.UnlockBits(d);
    // crop to the object
    int x0 = w, y0 = h, x1 = -1, y1 = -1;
    for (int k = 0; k < w * h; k++) if (lab[k] == best) { int x = k % w, y = k / w; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    var crop = bmp.Clone(new Rectangle(x0, y0, x1 - x0 + 1, y1 - y0 + 1), PixelFormat.Format32bppArgb); bmp.Dispose(); return crop;
  }
  public static string Place(Bitmap atlas, Bitmap pic, int bx, int by, int bw, int bh, int pad) {
    double s = Math.Min((bw - 2.0 * pad) / pic.Width, (bh - 2.0 * pad) / pic.Height);
    int w = (int)Math.Round(pic.Width * s), h = (int)Math.Round(pic.Height * s);
    for (int y = by; y < by + bh; y++) for (int x = bx; x < bx + bw; x++) atlas.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0));
    using (var g = Graphics.FromImage(atlas)) {
      g.CompositingMode = System.Drawing.Drawing2D.CompositingMode.SourceOver; g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
      g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality;
      g.DrawImage(pic, new Rectangle(bx + (bw - w) / 2, by + (bh - h) / 2, w, h));
    }
    return w + "x" + h + " aspect " + (pic.Width / (double)pic.Height).ToString("0.000");
  }
}
'@
}
$items = @(
    @{ n = "flame"; file = "hfm_flame_1"; tol = 60; step = 10; box = 1716, 860, 256, 256; pad = 4 },
    @{ n = "campfire"; file = "hfm_firebase"; tol = 60; step = 10; box = 384, 1792, 320, 256; pad = 6 },
    @{ n = "mallow"; tol = 12; step = 3; box = 704, 1792, 256, 256; pad = 8 },
    @{ n = "stick"; tol = 16; step = 6; box = 960, 1792, 640, 64; pad = 4 }
)
$tmp = "$atlas.tmp.png"
$a = New-Object System.Drawing.Bitmap $atlas
$b = $a.Clone([System.Drawing.Rectangle]::new(0, 0, $a.Width, $a.Height), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb); $a.Dispose()
foreach ($it in $items) {
    $pic = [MeshyCut]::Cut((Join-Path $src "$(if ($it.file) { $it.file } else { "hfm_$($it.n)" }).png"), $it.tol, $it.step)
    if ($Preview) { New-Item -ItemType Directory -Force $Preview | Out-Null; $pic.Save((Join-Path $Preview "$($it.n)_cut.png")) }
    $r = [MeshyCut]::Place($b, $pic, $it.box[0], $it.box[1], $it.box[2], $it.box[3], $it.pad)
    "$($it.n): $r at $($it.box -join ',')"
    $pic.Dispose()
}
$b.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
Move-Item -Force $tmp $atlas
