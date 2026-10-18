"""Read source backups only; never read or mutate project Lua assets."""
import hashlib
import json
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
OLD = Path('C:/Users/User/.codex/visualizations/2026/10/11/01a12a9b-ec56-73c0-a634-323cd4f6796c')
inventory = json.loads((HERE / 'current-inventory.json').read_text(encoding='utf-8'))
prior = json.loads((ROOT / 'output/customer-visits/recovery-plan.json').read_text(encoding='utf-8'))
expected = {x['relativePath']: x['backupHash'] for x in prior['files']}
sources = json.loads((HERE / 'mcp-recovery-sources.json').read_text(encoding='utf-8'))
older_receipt = json.loads((ROOT / 'Assets/Vulcanus/MyAssets/FrameworkTestLevel/playable_recovery_result.json').read_text(encoding='utf-8'))
for row in older_receipt:
    expected.setdefault(row['path'], row['hash'])
visit_validation = json.loads((ROOT / 'output/customer-visits/validation.json').read_text(encoding='utf-8'))
for row in visit_validation['changedFiles']:
    if row['path'].endswith('/CustomerVisitTests.lua'):
        expected[row['path']] = row['sha256']
latest_paths = [
    'Assets/Vulcanus/MyAssets/Script/LevelTest/KitchenRuntimeServer.lua',
    'Assets/Vulcanus/MyAssets/Script/Presentation/KitchenRuntimeClient.lua',
    'Assets/Vulcanus/MyAssets/Script/Presentation/KitchenPresentation.lua',
    'Assets/Vulcanus/MyAssets/Script/Presentation/PresentationDirector.lua',
    'Assets/Vulcanus/MyAssets/Script/Tests/KitchenRuntimeTests.lua',
    'Assets/Vulcanus/MyAssets/Script/Tests/PresentationTests.lua',
]
hashof = lambda b: hashlib.sha256(b).hexdigest()
for path in latest_paths:
    expected[path] = hashof(sources[path].encode('utf-8'))
archives = []
for path in list(OLD.glob('*.zip')) + list(Path('C:/Users/User/.codex/visualizations/2026/10/17').rglob('*.zip')):
    with zipfile.ZipFile(path) as archive:
        for info in archive.infolist():
            if info.filename.endswith('.lua'):
                data = archive.read(info)
                if not data.startswith(b'\x1b'):
                    archives.append((path.name + ':' + info.filename, data))
def collect(value, origin):
    if isinstance(value, dict):
        for key, text in value.items():
            if isinstance(text, str) and ('__CREATOR__' in text or 'function ' in text):
                raw = text.encode('utf-8')
                plain = raw.removeprefix(b'\xef\xbb\xbf').replace(b'\r\n', b'\n')
                for data in [raw, plain, plain.replace(b'\n', b'\r\n'), b'\xef\xbb\xbf' + plain, b'\xef\xbb\xbf' + plain.replace(b'\n', b'\r\n')]:
                    archives.append((origin + ':' + key, data))
            elif isinstance(text, (dict, list)):
                collect(text, origin + ':' + key)
    elif isinstance(value, list):
        for text in value:
            collect(text, origin)
for path in list((ROOT / 'Assets/Vulcanus/MyAssets/PresentationAssets').glob('*sources.json')) + list(Path('C:/Users/User/.codex/visualizations/2026/10').rglob('*sources.json')):
    collect(json.loads(path.read_text(encoding='utf-8-sig')), str(path))
chosen = {}
rows = []
for item in inventory:
    if not item['bytecode']:
        continue
    path = item['path']
    candidates = []
    if path in sources:
        candidates.append(('MCP source snapshot', sources[path].encode('utf-8')))
    wanted = expected.get(path)
    if wanted:
        candidates += archives
        match = next(((origin, data) for origin, data in candidates if hashof(data) == wanted), None)
    else:
        match = None
    if match:
        origin, data = match
        chosen[path] = data.decode('utf-8')
        rows.append(dict(path=path, verified=True, hash=wanted, origin=origin))
    else:
        rows.append(dict(path=path, verified=False, expected=wanted, candidate=path in sources))
(HERE / 'verified-sources.json').write_text(json.dumps(chosen), encoding='utf-8')
(HERE / 'recovery-preflight.json').write_text(json.dumps(rows, indent=2), encoding='utf-8')
print(json.dumps(dict(verified=len(chosen), total=len(rows), unresolved=[x for x in rows if not x['verified']]), indent=2))
