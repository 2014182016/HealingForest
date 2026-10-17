import ctypes, json, pathlib
root = pathlib.Path(__file__).resolve().parents[3]
dll = ctypes.CDLL(str(root/'Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll'))
dll.luaL_newstate.restype = ctypes.c_void_p
dll.luaL_openlibs.argtypes = [ctypes.c_void_p]
dll.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
dll.lua_pcallk.argtypes = [ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
dll.lua_tolstring.argtypes = [ctypes.c_void_p,ctypes.c_int,ctypes.POINTER(ctypes.c_size_t)]
dll.lua_tolstring.restype = ctypes.c_char_p
dll.lua_close.argtypes = [ctypes.c_void_p]
vm=dll.luaL_newstate(); dll.luaL_openlibs(vm)
def run(source):
    status=dll.luaL_loadstring(vm,source.encode('utf-8'))
    if not status: status=dll.lua_pcallk(vm,0,0,0,0,None)
    if status: raise RuntimeError(dll.lua_tolstring(vm,-1,None).decode('utf-8'))
try:
    run('__CREATOR__={new=function() local v={} created=v; return v end}; factories={}')
    sources=json.loads((pathlib.Path(__file__).with_name('ui-flow-test-sources.json')).read_text(encoding='utf-8'))
    run('HF_RUNTIME_SOURCES={}')
    for name, source in sources.items():
        if name in ('KitchenRuntimeServer','KitchenRuntimeClient'):
            run('HF_RUNTIME_SOURCES['+json.dumps(name)+']=[====['+source+']====]')
        else:
            run(source);run('factories['+json.dumps(name)+']=created')
    run('''
      local total=0
      for _,name in ipairs({'RecipeStageTests','KitchenRuntimeTests'}) do
        local report=factories[name].Create().Run(factories)
        print(name..': '..report.passed..' passed, '..report.failed..' failed')
        for _,case in ipairs(report.cases) do if not case.passed then print('FAIL '..case.name..': '..case.reason) end end
        total=total+report.failed
      end
      assert(total==0, tostring(total)..' behavioral tests failed')
    ''')
finally:
    dll.lua_close(vm)
