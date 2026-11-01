"""Bundle current Lua sources for run_foundation_tests.py and verify patched files against MCP contentHash."""
import hashlib, json, sys
from pathlib import Path
S = 'Assets/Vulcanus/MyAssets/CampingRestaurant/Scripts/'
MCP = {  # contentHash returned by gameframework.patch_lua_script (2026-11-01)
    S+'CRProfileGateway.lua': 'b12fee848255da77524140aa292e5578f1d4e8fea563e2cf50a5346017c4651f',
    S+'CRProfileRepository.lua': 'e9fa2e170f890cba9e78d96d4801e8a45f93fe7dd3ff218a9de26415a79c3945',
    S+'CRServerBootstrap.lua': 'd1be7e47a74196b9d2dbc710b9f27dca662e2d5a71764af7f0082210d6cfa653',
    S+'CRCampingSession.lua': 'b469e2cd77ee16b386fa7e46e1924f674253761c23b474dd41148ae037789533',
    S+'CRCampingTests.lua': '9be4d27111bb687df7a5f923088a424e406f8c12e81763761665dce042018fdf',
    S+'CRPersistenceTests.lua': 'a445774bb749c13e1e890b4f82d5487ba2225f718c7db8dc6579c3e6ad75888f',
    S+'CRGameplayServer.lua': 'ba48039c6c49c078e6f2552f69648f3a16a75c493651887e5dee7797065911bd',
}
def text(p): return Path(p).read_bytes().decode('utf-8')
bad = [p for p, h in MCP.items() if hashlib.sha256(Path(p).read_bytes()).hexdigest() != h]
if bad: sys.exit('MCP hash mismatch: ' + ', '.join(bad))
out = Path('output/camping-ledger')
for src, dst in [('output/camping-persistence/test-sources-final.json', 'persistence-sources.json'),
                 ('output/camping-gameplay/input-farming-final-sources.json', 'camping-sources.json')]:
    keys = json.loads(Path(src).read_text(encoding='utf-8')).keys()
    (out/dst).write_text(json.dumps({k: text(k) for k in keys}, ensure_ascii=False), encoding='utf-8')
(out/'runtime-sources.json').write_text(json.dumps({'CRServerBootstrap': text(S+'CRServerBootstrap.lua'),
    'CRClientBootstrap': text(S+'CRClientBootstrap.lua')}, ensure_ascii=False), encoding='utf-8')
print('Patched source hashes match MCP contentHash:', len(MCP), 'files')
