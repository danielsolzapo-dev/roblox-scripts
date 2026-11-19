"""Compile the PC modules and test their runtime using deterministic local mocks."""
from pathlib import Path
import subprocess
import sys
import tempfile
root = Path(__file__).resolve().parents[1]
luau = str(Path(sys.argv[1]).resolve())
compiler = str(Path(sys.argv[2]).resolve())
for module in ('PCSupport', 'PCSuite'):
    subprocess.run([sys.executable, str(root/'scripts'/('sync_pc_support.py' if module == 'PCSupport' else 'sync_pc_suite.py')), '--check'], check=True)
    subprocess.run([compiler, '-O1', '--null', str(root/'RobloxUILibrary'/f'{module}.luau')], check=True)
subprocess.run([luau, str(root/'tests/pc_support.luau')], check=True)
source = (root/'RobloxUILibrary/PCSuite.luau').read_text(encoding='utf-8')
fixture = (root/'tests/pc_suite.luau').read_text(encoding='utf-8').replace('-- INSERT PC SUITE', 'local initPCSuite = (function()\n'+source+'\nend)()')
with tempfile.NamedTemporaryFile(mode='w', encoding='utf-8', suffix='.luau', prefix='_pc_fixture_', dir=root/'tests', delete=False) as f:
    path = Path(f.name)
    f.write(fixture)
try:
    subprocess.run([luau, str(path)], check=True)
finally:
    path.unlink()
