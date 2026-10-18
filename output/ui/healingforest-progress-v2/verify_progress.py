import ctypes, json, pathlib
root = pathlib.Path(__file__).resolve().parents[3]
dll = ctypes.CDLL(str(root/'Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll'))
dll.luaL_newstate.restype=ctypes.c_void_p
dll.luaL_openlibs.argtypes=[ctypes.c_void_p]
dll.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
dll.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
dll.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.POINTER(ctypes.c_size_t)]
dll.lua_tolstring.restype=ctypes.c_char_p
dll.lua_close.argtypes=[ctypes.c_void_p]
data=json.loads(pathlib.Path(__file__).with_name('progress-test-input.json').read_text(encoding='utf-8'))
for name,source in data.items():
 vm=dll.luaL_newstate();dll.luaL_openlibs(vm)
 try:
  status=dll.luaL_loadstring(vm,source.encode('utf-8'))
  if not status and name=='harness': status=dll.lua_pcallk(vm,0,0,0,0,None)
  if status: raise RuntimeError(dll.lua_tolstring(vm,-1,None).decode('utf-8'))
  if name=='candidate': print('Proposed full client syntax: PASS (Lua 5.3)')
 finally: dll.lua_close(vm)
