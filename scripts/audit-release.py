"""Read-only release audit; run with Python 3.11+ from any directory."""
import json, re, tomllib
from pathlib import Path
r=Path(__file__).resolve().parent.parent
v=(r/'VERSION').read_text().strip()
l=r/'launcher'
lock=tomllib.loads((l/'src-tauri/Cargo.lock').read_text())
versions={'VERSION':v,'Cargo.toml':tomllib.loads((l/'src-tauri/Cargo.toml').read_text())['package']['version'],'Cargo.lock':next(p['version'] for p in lock['package'] if p['name']=='larp-launcher'),'tauri.conf.json':json.loads((l/'src-tauri/tauri.conf.json').read_text())['version'],'package.json':json.loads((l/'package.json').read_text())['version'],'CHANGELOG.md':re.search(r'^## (\d+\.\d+\.\d+)',(r/'CHANGELOG.md').read_text(),re.M)[1]}
print(json.dumps(versions,indent=2))
if not re.fullmatch(r'\d+\.\d+\.\d+',v) or any(x!=v for x in versions.values()): raise SystemExit('Version mismatch')
print('Release metadata consistent')
