"""Execute MCP-exported local test fixtures; never reads target Lua files."""
import ctypes
import json
import sys
from pathlib import Path


def main():
    sources = json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
    lib = ctypes.CDLL(str(Path(sys.argv[2]).resolve(strict=True)))
    lib.luaL_newstate.restype = ctypes.c_void_p
    lib.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lib.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lib.luaL_loadstring.restype = ctypes.c_int
    lib.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    lib.lua_pcall.restype = ctypes.c_int
    lib.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
    lib.lua_tolstring.restype = ctypes.c_void_p
    lib.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lib.lua_close.argtypes = [ctypes.c_void_p]
    state = lib.luaL_newstate()
    if not state:
        raise RuntimeError('Lua VM creation failed')

    def value():
        size = ctypes.c_size_t()
        pointer = lib.lua_tolstring(state, -1, ctypes.byref(size))
        return ctypes.string_at(pointer, size.value).decode('utf-8') if pointer else ''

    def run(source):
        lib.lua_settop(state, 0)
        if lib.luaL_loadstring(state, source.encode('utf-8')) or lib.lua_pcall(state, 0, 1, 0):
            raise RuntimeError(value())
        return value()

    try:
        lib.luaL_openlibs(state)
        run('__CREATOR__={new=function() return {} end}; __EX_VARIABLE__={clientScript=function() return nil end}; factories={}')
        for name, source in sources.items():
            if not name.isidentifier() or not name.isascii():
                raise ValueError('Invalid factory identifier')
            run(source + '\n factories["' + name + '"] = this')
        result = run('''
local report = factories.KitchenLevelSmokeTest.RunChecks(factories)
local lines = {}
for _, case in ipairs(report.cases) do
    lines[#lines+1] = (case.passed and 'PASS ' or 'FAIL ') .. case.name .. ' ' .. case.reason
end
lines[#lines+1] = 'RESULT ' .. report.passed .. ' passed, ' .. report.failed .. ' failed'
return table.concat(lines, '\\n')
''')
        print('Isolated Lua logic only; Unity lifecycle, camera, collision and RPC are unverified.')
        print(result)
        return int(any(line.startswith('FAIL ') for line in result.splitlines()))
    finally:
        lib.lua_close(state)


if __name__ == '__main__':
    raise SystemExit(main())
