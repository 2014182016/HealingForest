"""Read-only Windows Restart Manager query for one explicitly supplied file."""
import ctypes as c
from ctypes import wintypes as w
import json
import sys

class UNIQUE_PROCESS(c.Structure):
    _fields_ = [('pid', w.DWORD), ('start', w.FILETIME)]

class PROCESS_INFO(c.Structure):
    _fields_ = [('process', UNIQUE_PROCESS), ('app', w.WCHAR * 256), ('service', w.WCHAR * 64),
                ('type', c.c_int), ('status', w.ULONG), ('session', w.DWORD), ('restartable', w.BOOL)]

rm = c.WinDLL('rstrtmgr')
session = w.DWORD()
key = c.create_unicode_buffer(33)
code = rm.RmStartSession(c.byref(session), 0, key)
if code:
    raise OSError(code, 'RmStartSession')
try:
    paths = (w.LPCWSTR * 1)(sys.argv[1])
    code = rm.RmRegisterResources(session, 1, paths, 0, None, 0, None)
    if code:
        raise OSError(code, 'RmRegisterResources')
    needed, count, reason = w.UINT(), w.UINT(), w.DWORD()
    code = rm.RmGetList(session, c.byref(needed), c.byref(count), None, c.byref(reason))
    records = (PROCESS_INFO * needed.value)()
    count.value = needed.value
    if code == 234:
        code = rm.RmGetList(session, c.byref(needed), c.byref(count), records, c.byref(reason))
    if code:
        raise OSError(code, 'RmGetList')
    print(json.dumps([{'pid': p.process.pid, 'app':p.app, 'type':p.type, 'restartable':bool(p.restartable)} for p in records[:count.value]], ensure_ascii=False))
finally:
    rm.RmEndSession(session)
