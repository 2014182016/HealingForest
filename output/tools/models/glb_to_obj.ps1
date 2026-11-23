# Converts one GLB (glTF 2.0 binary) to OBJ + MTL + JPG so Unity's own model importer can read it.
# Usage: glb_to_obj.ps1 -Glb <file.glb> -OutDir <dir> -Name <HF3D_id> [-MaxTexture 1024]
# -K / -Tx -Ty -Tz bake a move and a scale into the vertices: p' = (p - T) * K (the size printed is the baked one).
# Prints: "<Name> verts=<n> tris=<n> size=<x>,<y>,<z> min=<x>,<y>,<z>" (GLB units, after node transforms).
# Handles: several nodes / primitives (merged), node matrix or TRS, uint8/16/32 indices, float or normalised UVs,
# base-colour image embedded in the GLB or beside it. Stops (exit 1) on Draco / meshopt compression.
param([Parameter(Mandatory)][string]$Glb, [Parameter(Mandatory)][string]$OutDir, [Parameter(Mandatory)][string]$Name, [int]$MaxTexture = 1024, [double]$K = 1, [double]$Tx = 0, [double]$Ty = 0, [double]$Tz = 0)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Web.Extensions
$src = @'
using System; using System.Collections; using System.Collections.Generic; using System.Globalization; using System.IO; using System.Text;
using System.Drawing; using System.Drawing.Imaging; using System.Web.Script.Serialization;
public static class GlbToObj {
  static byte[] bin; static Dictionary<string, object> J;
  static object[] Arr(object o) { if (o == null) return new object[0]; var l = o as ArrayList; if (l != null) return l.ToArray(); return (object[])o; }
  static Dictionary<string, object> D(object o) { return (Dictionary<string, object>)o; }
  static bool Has(Dictionary<string, object> d, string k) { return d.ContainsKey(k) && d[k] != null; }
  static int I(object o) { return Convert.ToInt32(o, CultureInfo.InvariantCulture); }
  static double F(object o) { return Convert.ToDouble(o, CultureInfo.InvariantCulture); }
  static double[] Mul(double[] a, double[] b) { var r = new double[16]; for (int c = 0; c < 4; c++) for (int w = 0; w < 4; w++) { double s = 0; for (int k = 0; k < 4; k++) s += a[k * 4 + w] * b[c * 4 + k]; r[c * 4 + w] = s; } return r; }
  static double[] Ident() { return new double[] { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 }; }
  static double[] Local(Dictionary<string, object> n) {
    if (Has(n, "matrix")) { var a = Arr(n["matrix"]); var m = new double[16]; for (int i = 0; i < 16; i++) m[i] = F(a[i]); return m; }
    double tx = 0, ty = 0, tz = 0, qx = 0, qy = 0, qz = 0, qw = 1, sx = 1, sy = 1, sz = 1;
    if (Has(n, "translation")) { var a = Arr(n["translation"]); tx = F(a[0]); ty = F(a[1]); tz = F(a[2]); }
    if (Has(n, "rotation")) { var a = Arr(n["rotation"]); qx = F(a[0]); qy = F(a[1]); qz = F(a[2]); qw = F(a[3]); }
    if (Has(n, "scale")) { var a = Arr(n["scale"]); sx = F(a[0]); sy = F(a[1]); sz = F(a[2]); }
    return new double[] {
      (1 - 2 * (qy * qy + qz * qz)) * sx, (2 * (qx * qy + qz * qw)) * sx, (2 * (qx * qz - qy * qw)) * sx, 0,
      (2 * (qx * qy - qz * qw)) * sy, (1 - 2 * (qx * qx + qz * qz)) * sy, (2 * (qy * qz + qx * qw)) * sy, 0,
      (2 * (qx * qz + qy * qw)) * sz, (2 * (qy * qz - qx * qw)) * sz, (1 - 2 * (qx * qx + qy * qy)) * sz, 0,
      tx, ty, tz, 1 };
  }
  // reads accessor a as doubles, comps values per element
  static double[] Read(int a, out int comps) {
    var acc = D(Arr(J["accessors"])[a]); string type = (string)acc["type"]; int ct = I(acc["componentType"]); int count = I(acc["count"]);
    comps = type == "SCALAR" ? 1 : type == "VEC2" ? 2 : type == "VEC3" ? 3 : type == "VEC4" ? 4 : 16;
    bool norm = Has(acc, "normalized") && (bool)acc["normalized"];
    int size = ct == 5120 || ct == 5121 ? 1 : ct == 5122 || ct == 5123 ? 2 : 4;
    var res = new double[count * comps]; if (!Has(acc, "bufferView")) return res;
    var bv = D(Arr(J["bufferViews"])[I(acc["bufferView"])]);
    int off = (Has(bv, "byteOffset") ? I(bv["byteOffset"]) : 0) + (Has(acc, "byteOffset") ? I(acc["byteOffset"]) : 0);
    int stride = Has(bv, "byteStride") ? I(bv["byteStride"]) : size * comps;
    for (int i = 0; i < count; i++) for (int c = 0; c < comps; c++) {
      int p = off + i * stride + c * size; double v;
      switch (ct) {
        case 5120: v = (sbyte)bin[p]; if (norm) v = Math.Max(v / 127.0, -1); break;
        case 5121: v = bin[p]; if (norm) v /= 255.0; break;
        case 5122: v = BitConverter.ToInt16(bin, p); if (norm) v = Math.Max(v / 32767.0, -1); break;
        case 5123: v = BitConverter.ToUInt16(bin, p); if (norm) v /= 65535.0; break;
        case 5125: v = BitConverter.ToUInt32(bin, p); break;
        default: v = BitConverter.ToSingle(bin, p); break;
      }
      res[i * comps + c] = v;
    }
    return res;
  }
  static string N(double v) { return v.ToString("0.######", CultureInfo.InvariantCulture); }
  public static string Run(string glb, string outDir, string name, int maxTex, double K, double tx, double ty, double tz) {
    byte[] all = File.ReadAllBytes(glb);
    if (all.Length < 20 || BitConverter.ToUInt32(all, 0) != 0x46546C67) throw new Exception("not a GLB file: " + glb);
    int jl = (int)BitConverter.ToUInt32(all, 12); if (BitConverter.ToUInt32(all, 16) != 0x4E4F534A) throw new Exception("not a GLB file (no JSON chunk): " + glb);
    string json = Encoding.UTF8.GetString(all, 20, jl);
    int bo = 20 + jl; bin = new byte[0];
    if (bo + 8 <= all.Length) { int bl = (int)BitConverter.ToUInt32(all, bo); bin = new byte[bl]; Buffer.BlockCopy(all, bo + 8, bin, 0, bl); }
    var ser = new JavaScriptSerializer(); ser.MaxJsonLength = int.MaxValue; J = D(ser.DeserializeObject(json));
    if (Has(J, "extensionsRequired")) foreach (object e in Arr(J["extensionsRequired"])) { string s = (string)e; if (s.Contains("draco") || s.Contains("meshopt")) throw new Exception("compressed GLB is not supported (" + s + "): " + glb); }
    var nodes = Arr(J["nodes"]); var meshes = Arr(J["meshes"]);
    var roots = new List<int>();
    if (Has(J, "scenes")) { var sc = D(Arr(J["scenes"])[Has(J, "scene") ? I(J["scene"]) : 0]); foreach (object n in Arr(sc["nodes"])) roots.Add(I(n)); }
    else for (int i = 0; i < nodes.Length; i++) roots.Add(i);
    var sb = new StringBuilder(); sb.Append("mtllib " + name + ".mtl\no " + name + "\nusemtl " + name + "\n");
    var faces = new StringBuilder(); int vbase = 0, verts = 0, tris = 0; int matIndex = -1;
    double[] mn = { 1e30, 1e30, 1e30 }, mx = { -1e30, -1e30, -1e30 };
    var stack = new Stack<KeyValuePair<int, double[]>>(); foreach (int r in roots) stack.Push(new KeyValuePair<int, double[]>(r, Ident()));
    while (stack.Count > 0) {
      var it = stack.Pop(); var node = D(nodes[it.Key]); double[] m = Mul(it.Value, Local(node));
      if (Has(node, "children")) foreach (object c in Arr(node["children"])) stack.Push(new KeyValuePair<int, double[]>(I(c), m));
      if (!Has(node, "mesh")) continue;
      foreach (object po in Arr(D(meshes[I(node["mesh"])])["primitives"])) {
        var prim = D(po); if (Has(prim, "mode") && I(prim["mode"]) != 4) continue;
        var at = D(prim["attributes"]); if (!Has(at, "POSITION")) throw new Exception("primitive without POSITION: " + glb);
        if (matIndex < 0 && Has(prim, "material")) matIndex = I(prim["material"]);
        int c3; double[] pos = Read(I(at["POSITION"]), out c3); int n = pos.Length / 3;
        double[] nor = Has(at, "NORMAL") ? Read(I(at["NORMAL"]), out c3) : null;
        int c2 = 2; double[] uv = Has(at, "TEXCOORD_0") ? Read(I(at["TEXCOORD_0"]), out c2) : null;
        for (int i = 0; i < n; i++) {
          double x = pos[i * 3], y = pos[i * 3 + 1], z = pos[i * 3 + 2];
          double wx = m[0] * x + m[4] * y + m[8] * z + m[12], wy = m[1] * x + m[5] * y + m[9] * z + m[13], wz = m[2] * x + m[6] * y + m[10] * z + m[14];
          wx = (wx - tx) * K; wy = (wy - ty) * K; wz = (wz - tz) * K;
          mn[0] = Math.Min(mn[0], wx); mn[1] = Math.Min(mn[1], wy); mn[2] = Math.Min(mn[2], wz); mx[0] = Math.Max(mx[0], wx); mx[1] = Math.Max(mx[1], wy); mx[2] = Math.Max(mx[2], wz);
          sb.Append("v ").Append(N(wx)).Append(' ').Append(N(wy)).Append(' ').Append(N(wz)).Append('\n');
        }
        for (int i = 0; i < n; i++) { double u = uv != null ? uv[i * c2] : 0, v = uv != null ? 1 - uv[i * c2 + 1] : 0; sb.Append("vt ").Append(N(u)).Append(' ').Append(N(v)).Append('\n'); }
        for (int i = 0; i < n; i++) {
          double x = nor != null ? nor[i * 3] : 0, y = nor != null ? nor[i * 3 + 1] : 1, z = nor != null ? nor[i * 3 + 2] : 0;
          double wx = m[0] * x + m[4] * y + m[8] * z, wy = m[1] * x + m[5] * y + m[9] * z, wz = m[2] * x + m[6] * y + m[10] * z; double l = Math.Sqrt(wx * wx + wy * wy + wz * wz); if (l < 1e-12) { wx = 0; wy = 1; wz = 0; l = 1; }
          sb.Append("vn ").Append(N(wx / l)).Append(' ').Append(N(wy / l)).Append(' ').Append(N(wz / l)).Append('\n');
        }
        int ci; double[] idx; if (Has(prim, "indices")) idx = Read(I(prim["indices"]), out ci); else { idx = new double[n]; for (int i = 0; i < n; i++) idx[i] = i; }
        for (int i = 0; i + 2 < idx.Length; i += 3) { faces.Append('f'); for (int k = 0; k < 3; k++) { int q = (int)idx[i + k] + vbase + 1; faces.Append(' ').Append(q).Append('/').Append(q).Append('/').Append(q); } faces.Append('\n'); tris++; }
        vbase += n; verts += n;
      }
    }
    if (verts == 0) throw new Exception("no triangles found: " + glb);
    Directory.CreateDirectory(outDir);
    File.WriteAllText(Path.Combine(outDir, name + ".obj"), sb.ToString() + faces.ToString(), new UTF8Encoding(false));
    // base colour picture
    bool tex = false;
    if (matIndex >= 0 && Has(J, "materials")) {
      var mat = D(Arr(J["materials"])[matIndex]);
      if (Has(mat, "pbrMetallicRoughness")) { var pbr = D(mat["pbrMetallicRoughness"]);
        if (Has(pbr, "baseColorTexture")) {
          var t = D(Arr(J["textures"])[I(D(pbr["baseColorTexture"])["index"])]); var im = D(Arr(J["images"])[I(t["source"])]); byte[] data = null;
          if (Has(im, "bufferView")) { var bv = D(Arr(J["bufferViews"])[I(im["bufferView"])]); int o = Has(bv, "byteOffset") ? I(bv["byteOffset"]) : 0; int l = I(bv["byteLength"]); data = new byte[l]; Buffer.BlockCopy(bin, o, data, 0, l); }
          else if (Has(im, "uri")) { string u = (string)im["uri"]; if (u.StartsWith("data:")) data = Convert.FromBase64String(u.Substring(u.IndexOf(',') + 1)); else data = File.ReadAllBytes(Path.Combine(Path.GetDirectoryName(glb), Uri.UnescapeDataString(u))); }
          if (data != null) using (var ms = new MemoryStream(data)) using (var bmp = new Bitmap(ms)) {
            int w = bmp.Width, h = bmp.Height; double k = Math.Min(1.0, (double)maxTex / Math.Max(w, h)); int nw = Math.Max(1, (int)Math.Round(w * k)), nh = Math.Max(1, (int)Math.Round(h * k));
            using (var dst = new Bitmap(nw, nh, PixelFormat.Format24bppRgb)) { using (var g = Graphics.FromImage(dst)) { g.Clear(Color.White); g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.DrawImage(bmp, 0, 0, nw, nh); }
              ImageCodecInfo enc = null; foreach (var c in ImageCodecInfo.GetImageEncoders()) if (c.MimeType == "image/jpeg") enc = c;
              var ep = new EncoderParameters(1); ep.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 96L); dst.Save(Path.Combine(outDir, name + ".jpg"), enc, ep); tex = true; }
          }
        }
      }
    }
    File.WriteAllText(Path.Combine(outDir, name + ".mtl"), "newmtl " + name + "\nKd 1 1 1\nKa 0 0 0\nKs 0 0 0\n" + (tex ? "map_Kd " + name + ".jpg\n" : ""), new UTF8Encoding(false));
    return name + " verts=" + verts + " tris=" + tris + " size=" + N(mx[0] - mn[0]) + "," + N(mx[1] - mn[1]) + "," + N(mx[2] - mn[2]) + " min=" + N(mn[0]) + "," + N(mn[1]) + "," + N(mn[2]) + (tex ? "" : " notexture");
  }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing, System.Web.Extensions
try { [GlbToObj]::Run((Resolve-Path $Glb).Path, [IO.Path]::GetFullPath($OutDir), $Name, $MaxTexture, $K, $Tx, $Ty, $Tz) }
catch { $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }; Write-Output ("ERROR " + $e.Message); exit 1 }
