import ctypes
import json
import pathlib

here = pathlib.Path(__file__).resolve().parent
root = here.parents[1]
dll = ctypes.CDLL(str(root / 'Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll'))
dll.luaL_newstate.restype = ctypes.c_void_p
dll.luaL_openlibs.argtypes = [ctypes.c_void_p]
dll.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
dll.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
dll.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
dll.lua_tolstring.restype = ctypes.c_char_p
dll.lua_close.argtypes = [ctypes.c_void_p]
vm = dll.luaL_newstate()
dll.luaL_openlibs(vm)

def run(source):
    status = dll.luaL_loadstring(vm, source.encode('utf-8'))
    if not status:
        status = dll.lua_pcallk(vm, 0, 0, 0, 0, None)
    if status:
        raise RuntimeError(dll.lua_tolstring(vm, -1, None).decode('utf-8'))

try:
    run('__CREATOR__={new=function() local v={} created=v; return v end}; factories={}; HF_RUNTIME_SOURCES={}')
    sources = json.loads((here / 'sources.json').read_text(encoding='utf-8'))
    for name, source in sources.items():
        if name in ('KitchenRuntimeServer', 'KitchenRuntimeClient'):
            assert ']====]' not in source
            run('HF_RUNTIME_SOURCES[' + json.dumps(name) + ']=[====[' + source + ']====]')
        else:
            run(source)
            run('factories[' + json.dumps(name) + ']=created')
    run('''
        local report=factories.KitchenRuntimeTests.Create().Run(factories)
        print('KitchenRuntimeTests: '..report.passed..' passed, '..report.failed..' failed')
        for _,case in ipairs(report.cases) do
            if not case.passed then print('FAIL '..case.name..': '..case.reason) end
        end
        assert(report.failed==0, tostring(report.failed)..' behavioral tests failed')
    ''')
finally:
    dll.lua_close(vm)
