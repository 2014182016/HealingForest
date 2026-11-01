"""Run MCP-exported Lua source in an isolated Lua VM, without Unity or Scene changes.

The JSON input must be the source texts returned by the Editor MCP read-back.
This runner deliberately never reads target-project .lua files directly.
"""
import argparse
import ctypes
import json
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--source-json', required=True)
    parser.add_argument('--lua-library', required=True)
    parser.add_argument('--suite', default='FrameworkTests')
    parser.add_argument('--runtime-source-json', help='MCP-exported runtime sources for adapter tests')
    args = parser.parse_args()
    if not args.suite.isidentifier() or not args.suite.isascii():
        raise ValueError('Invalid suite identifier')
    sources = json.loads(Path(args.source_json).read_text(encoding='utf-8'))
    library = ctypes.CDLL(str(Path(args.lua_library).resolve(strict=True)))
    library.luaL_newstate.restype = ctypes.c_void_p
    library.luaL_openlibs.argtypes = [ctypes.c_void_p]
    library.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    library.luaL_loadstring.restype = ctypes.c_int
    library.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    library.lua_pcall.restype = ctypes.c_int
    library.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
    library.lua_tolstring.restype = ctypes.c_void_p
    library.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
    library.lua_close.argtypes = [ctypes.c_void_p]
    state = library.luaL_newstate()
    if not state:
        raise RuntimeError('Could not create isolated Lua VM')

    def stack_text():
        size = ctypes.c_size_t()
        pointer = library.lua_tolstring(state, -1, ctypes.byref(size))
        return ctypes.string_at(pointer, size.value).decode('utf-8') if pointer else ''

    def execute(source):
        library.lua_settop(state, 0)
        code = library.luaL_loadstring(state, source.encode('utf-8'))
        if code:
            raise RuntimeError(stack_text())
        code = library.lua_pcall(state, 0, 1, 0)
        if code:
            raise RuntimeError(stack_text())
        return stack_text()

    try:
        library.luaL_openlibs(state)
        if hasattr(library, 'luaopen_cjson'):
            library.luaopen_cjson.argtypes = [ctypes.c_void_p]
            library.luaopen_cjson.restype = ctypes.c_int
            library.lua_setglobal.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
            library.luaopen_cjson(state)
            library.lua_setglobal(state, b'cjson')
            execute('package.loaded.cjson = cjson')
        version = execute('return _VERSION')
        execute('__CREATOR__ = {new = function() return {} end}; HF_FACTORIES = {}')
        if args.runtime_source_json:
            runtime_sources = json.loads(Path(args.runtime_source_json).read_text(encoding='utf-8'))
            def lua_string(value):
                return '"' + ''.join('\\%03d' % byte for byte in value.encode('utf-8')) + '"'
            execute('HF_RUNTIME_SOURCES = {' + ','.join(
                '[' + lua_string(name) + ']=' + lua_string(source)
                for name, source in runtime_sources.items()) + '}')
        for relative_path, source in sources.items():
            name = Path(relative_path).stem
            # Names are generated class identifiers, never executable caller input.
            if not name.isidentifier() or not name.isascii():
                raise ValueError('Invalid class identifier: ' + name)
            execute(source + '\nHF_FACTORIES["' + name + '"] = this\n')
        execute('HF_SUITE = HF_FACTORIES["' + args.suite + '"]')
        result = execute('''
local report = HF_SUITE.Create({}).Run(HF_FACTORIES)
local lines = {}
for _, case in ipairs(report.cases) do
    lines[#lines + 1] = (case.passed and 'PASS ' or 'FAIL ') .. case.name ..
        (case.passed and '' or ': ' .. case.reason)
end
lines[#lines + 1] = 'RESULT ' .. report.passed .. ' passed, ' .. report.failed .. ' failed'
return table.concat(lines, '\\n')
''')
        print('Isolated runtime:', version)
        print('Engine stub: __CREATOR__.new only; adapters are test doubles.')
        print(result)
        return 1 if any(line.startswith('FAIL ') for line in result.splitlines()) else 0
    finally:
        library.lua_close(state)


if __name__ == '__main__':
    raise SystemExit(main())
