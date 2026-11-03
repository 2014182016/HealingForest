// Isolated Lua 5.3 runner over tolua.dll (same approach as Tests/Legacy/run_foundation_tests.py).
// Usage: RunLua.exe <suite> <lua file>... ; prints SHA-256 of each file so it can be matched to MCP contentHash.
using System; using System.IO; using System.Text; using System.Runtime.InteropServices; using System.Security.Cryptography; using System.Collections.Generic;
static class K { [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr LoadLibraryW(string p); }
static class L {
  [DllImport("tolua")] public static extern IntPtr luaL_newstate();
  [DllImport("tolua")] public static extern void luaL_openlibs(IntPtr s);
  [DllImport("tolua")] public static extern int luaL_loadstring(IntPtr s, byte[] src);
  [DllImport("tolua")] public static extern int lua_pcall(IntPtr s, int nargs, int nres, int err);
  [DllImport("tolua")] public static extern IntPtr lua_tolstring(IntPtr s, int idx, out UIntPtr len);
  [DllImport("tolua")] public static extern void lua_settop(IntPtr s, int idx);
  [DllImport("tolua")] public static extern void lua_close(IntPtr s);
  [DllImport("tolua")] public static extern int luaopen_cjson(IntPtr s);
  [DllImport("tolua")] public static extern void lua_setglobal(IntPtr s, string name);
}
static class P {
  static IntPtr S;
  static string Top(){ UIntPtr n; var p=L.lua_tolstring(S,-1,out n); if(p==IntPtr.Zero) return ""; var b=new byte[(int)n]; Marshal.Copy(p,b,0,b.Length); return Encoding.UTF8.GetString(b); }
  static string LuaString(string s){ var level="]"; while(s.Contains("]"+level+"]")) level+="="; var eq=level.Substring(1); return "["+eq+"[\n"+s+"]"+eq+"]"; }
  static string Exec(string src){ L.lua_settop(S,0); var bytes=Encoding.UTF8.GetBytes(src+"\0"); if(L.luaL_loadstring(S,bytes)!=0) throw new Exception("load: "+Top()); if(L.lua_pcall(S,0,1,0)!=0) throw new Exception("run: "+Top()); return Top(); }
  static int Main(string[] a){
    if(a.Length<2){ Console.Error.WriteLine("usage: RunLua <suite> <lua files...>"); return 2; }
    var dll=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"tolua.dll"); var h=K.LoadLibraryW(dll); if(h==IntPtr.Zero){ Console.Error.WriteLine("LoadLibrary failed: "+dll+" err="+Marshal.GetLastWin32Error()); return 4; }
    S=L.luaL_newstate(); if(S==IntPtr.Zero) throw new Exception("no state");
    try{
      L.luaL_openlibs(S);
      try{ L.luaopen_cjson(S); L.lua_setglobal(S,"cjson"); Exec("package.loaded.cjson = cjson"); }catch(EntryPointNotFoundException){ Console.WriteLine("cjson: not exported"); }
      var version=Exec("return _VERSION");
      Exec("__CREATOR__ = {new = function() return {} end}; HF_FACTORIES = {}; HF_RUNTIME_SOURCES = {}");
      // Files after "--sources" are not executed: their text goes to HF_RUNTIME_SOURCES[name] for harness
      // tests that load ScriptObject source into a simulated engine (CRPersistenceTests serverHarness).
      var asSource=false;
      using(var sha=SHA256.Create()) foreach(var path in new List<string>(a).GetRange(1,a.Length-1)){
        if(path=="--sources"){ asSource=true; continue; }
        var bytes=File.ReadAllBytes(path); var name=Path.GetFileNameWithoutExtension(path);
        Console.WriteLine("SHA256 "+name+" "+BitConverter.ToString(sha.ComputeHash(bytes)).Replace("-","").ToLowerInvariant());
        var text=Encoding.UTF8.GetString(bytes); if(text.Length>0&&text[0]=='\uFEFF') text=text.Substring(1);
        if(asSource){ Exec("HF_RUNTIME_SOURCES[\""+name+"\"] = "+LuaString(text)); continue; }
        try{ Exec(text+"\nHF_FACTORIES[\""+name+"\"] = this\n"); }catch(Exception e){ Console.WriteLine("LOAD FAIL "+name+": "+e.Message); return 3; }
      }
      Exec("HF_SUITE = HF_FACTORIES[\""+a[0]+"\"]");
      var result=Exec(@"local report = HF_SUITE.Create({}).Run(HF_FACTORIES)
local lines = {}
for _, case in ipairs(report.cases) do lines[#lines+1] = (case.passed and 'PASS ' or 'FAIL ') .. case.name .. (case.passed and '' or ': ' .. case.reason) end
lines[#lines+1] = 'RESULT ' .. report.passed .. ' passed, ' .. report.failed .. ' failed'
return table.concat(lines, '\n')");
      Console.WriteLine("Isolated runtime: "+version+" (tolua.dll)");
      Console.WriteLine("Engine stub: __CREATOR__.new only; adapters are test doubles.");
      Console.WriteLine(result);
      return result.Contains("\nFAIL ")||result.StartsWith("FAIL ")?1:0;
    } finally { L.lua_close(S); }
  }
}
