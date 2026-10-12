"""Restore only source bytes verified against the previous recovery manifest or MCP snapshot."""
import hashlib
import json
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
HERE = Path(__file__).resolve().parent
manifest = json.loads((HERE / 'recovery_result.json').read_text(encoding='utf-8-sig'))
known = json.loads((HERE / 'known_source_recovery.json').read_text(encoding='utf-8'))
report = []
for row in manifest:
    relative = row['Path'].replace('\\', '/')
    target = (ROOT / relative).resolve()
    if not target.is_relative_to(ROOT) or not relative.startswith(('Assets/', 'Packages/')) or target.suffix != '.lua':
        raise RuntimeError('Unsafe recovery target: ' + relative)
    expected = row['BackupHash'].lower()
    candidates = []
    saved = json.loads((HERE / 'session_recovery_candidates.json').read_text(encoding='utf-8'))
    if relative in saved:
        candidates.append(('Previous MCP source with verified hash', saved[relative].encode('utf-8')))
    if relative in known:
        data = known[relative].encode('utf-8')
        expected = hashlib.sha256(data).hexdigest()
        candidates.append(('MCP exported source', data))
    current = target.read_bytes()
    candidates.append(('Already restored', current))
    unwrapped = current
    prefix = b'function CreateLuaInstance(tableId); '
    suffix = b'\n_G[tableId] = this\nreturn this\nend\n'
    while unwrapped.startswith(prefix) and unwrapped.endswith(suffix):
        unwrapped = unwrapped[len(prefix):-len(suffix)]
        candidates.append(('Build wrapper removed with verified hash', unwrapped))
    paths = [relative]
    if '/Script/Template/' in relative:
        paths.append(relative.replace('/Script/Template/', '/Script/'))
    for path in paths:
        prior_project = Path('C:/Users/User/ZammySmithProjects/New Project') / path
        if prior_project.is_file():
            candidates.append(('Original project copy with verified hash', prior_project.read_bytes()))
        result = subprocess.run(['git', 'show', 'HEAD:' + path], cwd=ROOT, capture_output=True)
        if result.returncode == 0:
            candidates.append(('Git blob with verified hash', result.stdout))
            normalized = result.stdout.replace(b'\r\n', b'\n')
            candidates.extend([('Git normalized LF with verified hash', normalized), ('Git normalized CRLF with verified hash', normalized.replace(b'\n', b'\r\n'))])
    for origin, data in list(candidates):
        if b'\x00' not in data:
            candidates.append((origin + ' recorded build envelope', prefix + data + suffix))
        plain = data.removeprefix(b'\xef\xbb\xbf')
        candidates.extend([(origin + ' BOM removed', plain), (origin + ' BOM retained', b'\xef\xbb\xbf' + plain)])
    selected = next(((origin, data) for origin, data in candidates if hashlib.sha256(data).hexdigest() == expected), None)
    if selected is None:
        report.append({'path': relative, 'restored': False, 'reason': 'No source candidate matches recorded pre-build hash'})
        continue
    origin, data = selected
    if current != data:
        temporary = target.with_suffix('.lua.recovery_pending')
        if temporary.exists():
            raise RuntimeError('Recovery temporary already exists: ' + str(temporary))
        temporary.write_bytes(data)
        os.replace(temporary, target)
    report.append({'path': relative, 'restored': hashlib.sha256(target.read_bytes()).hexdigest() == expected, 'origin': origin, 'hash': expected})
(HERE / 'playable_recovery_result.json').write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
failed = [item for item in report if not item['restored']]
print(json.dumps({'verified': len(report)-len(failed), 'total':len(report), 'unresolved':failed}, ensure_ascii=False))
