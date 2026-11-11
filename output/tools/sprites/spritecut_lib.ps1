# Shared sprite-sheet cutter (System.Drawing). Dot-source it: . "$PSScriptRoot\spritecut_lib.ps1"
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class SpriteCut {
    public static Bitmap Key(string path) {
        Bitmap src = new Bitmap(path);
        Bitmap bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(bmp)) g.DrawImage(src, 0, 0, src.Width, src.Height);
        src.Dispose();
        Rectangle r = new Rectangle(0, 0, bmp.Width, bmp.Height);
        BitmapData d = bmp.LockBits(r, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int n = d.Stride * bmp.Height; byte[] p = new byte[n];
        Marshal.Copy(d.Scan0, p, 0, n);
        // Background colour from the top-left corner (BGRA order).
        double mb = p[0], mg = p[1], mr = p[2];
        for (int i = 0; i < n; i += 4) {
            double b = p[i], g = p[i + 1], rr = p[i + 2];
            double m = Math.Min(rr, b) - g;              // how magenta the pixel is
            double a = 1 - (m - 40) / (150 - 40);
            if (a < 0) a = 0; if (a > 1) a = 1;
            if (a > 0 && a < 1) {                        // unmix the background from edge pixels
                rr = (rr - (1 - a) * mr) / a; g = (g - (1 - a) * mg) / a; b = (b - (1 - a) * mb) / a;
            }
            if (a == 0) { rr = g = b = 0; }
            p[i] = (byte)Math.Max(0, Math.Min(255, b)); p[i + 1] = (byte)Math.Max(0, Math.Min(255, g));
            p[i + 2] = (byte)Math.Max(0, Math.Min(255, rr)); p[i + 3] = (byte)(a * 255);
        }
        Marshal.Copy(p, 0, d.Scan0, n); bmp.UnlockBits(d);
        return bmp;
    }
    static bool Any(byte[] p, int stride, int x0, int y0, int x1, int y1) {
        for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) if (p[y * stride + x * 4 + 3] > 24) return true;
        return false;
    }
    // Bounding box of the object in a grid cell; it grows while the object runs past the cell border.
    public static Rectangle Box(Bitmap bmp, int grid, int cell) {
        Rectangle all = new Rectangle(0, 0, bmp.Width, bmp.Height);
        BitmapData d = bmp.LockBits(all, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        int n = d.Stride * bmp.Height; byte[] p = new byte[n]; Marshal.Copy(d.Scan0, p, 0, n); bmp.UnlockBits(d);
        int cw = bmp.Width / grid, ch = bmp.Height / grid, cx = (cell - 1) % grid, cy = (cell - 1) / grid;
        int x0 = cx * cw + cw / 8, x1 = (cx + 1) * cw - 1 - cw / 8, y0 = cy * ch + ch / 8, y1 = (cy + 1) * ch - 1 - ch / 8;
        bool grew = true;
        while (grew) {
            grew = false;
            if (x0 > 0 && Any(p, d.Stride, x0, y0, x0, y1)) { x0--; grew = true; }
            if (x1 < bmp.Width - 1 && Any(p, d.Stride, x1, y0, x1, y1)) { x1++; grew = true; }
            if (y0 > 0 && Any(p, d.Stride, x0, y0, x1, y0)) { y0--; grew = true; }
            if (y1 < bmp.Height - 1 && Any(p, d.Stride, x0, y1, x1, y1)) { y1++; grew = true; }
        }
        while (x0 < x1 && !Any(p, d.Stride, x0, y0, x0, y1)) x0++;
        while (x1 > x0 && !Any(p, d.Stride, x1, y0, x1, y1)) x1--;
        while (y0 < y1 && !Any(p, d.Stride, x0, y0, x1, y0)) y0++;
        while (y1 > y0 && !Any(p, d.Stride, x0, y1, x1, y1)) y1--;
        return Rectangle.FromLTRB(x0, y0, x1 + 1, y1 + 1);
    }
    public static void Draw(Graphics g, Bitmap sheet, Rectangle box, int quarterTurns, float x, float y, float w, float h, float pad) {
        Bitmap part = sheet.Clone(box, PixelFormat.Format32bppArgb);
        for (int i = 0; i < quarterTurns; i++) part.RotateFlip(RotateFlipType.Rotate90FlipNone);
        float s = Math.Min((w - pad * 2) / part.Width, (h - pad * 2) / part.Height);
        float dw = part.Width * s, dh = part.Height * s;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.CompositingQuality = CompositingQuality.HighQuality;
        using (ImageAttributes at = new ImageAttributes()) {
            at.SetWrapMode(WrapMode.TileFlipXY);
            g.DrawImage(part, new Rectangle((int)Math.Round(x + (w - dw) / 2), (int)Math.Round(y + (h - dh) / 2), (int)Math.Round(dw), (int)Math.Round(dh)),
                0, 0, part.Width, part.Height, GraphicsUnit.Pixel, at);
        }
        part.Dispose();
    }
    public static void Sprite(Bitmap sheet, int grid, int cell, string output, int w, int h, int quarterTurns) {
        Rectangle box = Box(sheet, grid, cell);
        using (Bitmap o = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
            using (Graphics g = Graphics.FromImage(o)) { g.Clear(Color.Transparent); Draw(g, sheet, box, quarterTurns, 0, 0, w, h, 2); }
            o.Save(output, ImageFormat.Png);
        }
        Console.WriteLine("{0}  cell {1}  box {2}x{3}  ->  {4}x{5}", System.IO.Path.GetFileName(output), cell, box.Width, box.Height, w, h);
    }
    // Scales a picture to the given width (height follows the aspect); quality 0 writes PNG, otherwise JPEG.
    public static void Resize(string path, string output, int width, long quality) {
        using (Bitmap src = new Bitmap(path)) {
            int w = Math.Min(width, src.Width), h = (int)Math.Round(src.Height * (double)w / src.Width);
            using (Bitmap o = new Bitmap(w, h, quality > 0 ? PixelFormat.Format24bppRgb : PixelFormat.Format32bppArgb)) {
                using (Graphics g = Graphics.FromImage(o)) {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    if (quality == 0) g.Clear(Color.Transparent);
                    using (ImageAttributes at = new ImageAttributes()) { at.SetWrapMode(WrapMode.TileFlipXY);
                        g.DrawImage(src, new Rectangle(0, 0, w, h), 0, 0, src.Width, src.Height, GraphicsUnit.Pixel, at); }
                }
                if (quality > 0) {
                    ImageCodecInfo codec = null; foreach (ImageCodecInfo c in ImageCodecInfo.GetImageEncoders()) if (c.MimeType == "image/jpeg") codec = c;
                    EncoderParameters ep = new EncoderParameters(1); ep.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality);
                    o.Save(output, codec, ep);
                } else o.Save(output, ImageFormat.Png);
            }
        }
    }
    public static void Atlas(Bitmap sheet, int grid, string output, int size) {
        int c = size / grid;
        using (Bitmap o = new Bitmap(size, size, PixelFormat.Format32bppArgb)) {
            using (Graphics g = Graphics.FromImage(o)) {
                g.Clear(Color.Transparent);
                for (int i = 1; i <= grid * grid; i++) Draw(g, sheet, Box(sheet, grid, i), 0, ((i - 1) % grid) * c, ((i - 1) / grid) * c, c, c, c * 0.04f);
            }
            o.Save(output, ImageFormat.Png);
        }
        Console.WriteLine("{0}  atlas {1}x{1}", System.IO.Path.GetFileName(output), size);
    }
}
'@
