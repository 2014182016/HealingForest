"""Read-only query of mapped filenames in explicitly supplied Windows process IDs."""
import ctypes as c
from ctypes import wintypes as w
import json
import sys

class MBI(c.Structure):
    _fields_ = [('base', c.c_void_p), ('allocation', c.c_void_p), ('allocationProtect', w.DWORD),
                ('partition', w.WORD), ('size', c.c_size_t), ('state', w.DWORD), ('protect', w.DWORD), ('type', w.DWORD)]

k = c.WinDLL('kernel32', use_last_error=True)
p = c.WinDLL('psapi', use_last_error=True)
k.OpenProcess.argtypes = [w.DWORD, w.BOOL, w.DWORD]
k.OpenProcess.restype = w.HANDLE
k.VirtualQueryEx.argtypes = [w.HANDLE, c.c_void_p, c.POINTER(MBI), c.c_size_t]
k.VirtualQueryEx.restype = c.c_size_t
p.GetMappedFileNameW.argtypes = [w.HANDLE, c.c_void_p, w.LPWSTR, w.DWORD]
k.CloseHandle.argtypes = [w.HANDLE]
output = []
for pid in map(int, sys.argv[1:]):
    handle = k.OpenProcess(0x0400 | 0x0010, False, pid)
    if not handle:
        output.append({'pid':pid,'error':c.get_last_error()})
        continue
    try:
        address, seen, matches = 0, set(), []
        while address < 0x0000800000000000:
            info = MBI()
            if not k.VirtualQueryEx(handle, address, c.byref(info), c.sizeof(info)):
                break
            if info.type == 0x40000 and info.allocation not in seen:
                seen.add(info.allocation)
                name = c.create_unicode_buffer(4096)
                if p.GetMappedFileNameW(handle, info.base, name, len(name)) and name.value.lower().endswith('.lua'):
                    matches.append(name.value)
            next_address = (info.base or 0) + info.size
            if next_address <= address:
                break
            address = next_address
        output.append({'pid':pid,'mappedLua':matches})
    finally:
        k.CloseHandle(handle)
print(json.dumps(output, ensure_ascii=False))
