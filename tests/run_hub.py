"""Compile and test actual embedded runtime code, without a Roblox client."""
from pathlib import Path
import subprocess
import sys
import tempfile
root=Path(__file__).resolve().parents[1]
luau=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path('luau')
compiler=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else luau.with_name('luau-compile')
subprocess.run([sys.executable,str(root/'tests/run_pc.py'),str(luau),str(compiler)],check=True)
subprocess.run([sys.executable,str(root/'tests/run_kaitun.py'),str(luau),str(compiler)],check=True)
subprocess.run([sys.executable,str(root/'scripts/sync_job_health.py'),'--check'],check=True)
subprocess.run([str(compiler),'-O0','--null',str(root/'main.lua')],check=True)
subprocess.run([str(luau),str(root/'tests/job_health.luau')],check=True)
s=(root/'RobloxUILibrary/Standalone.client.luau').read_text()
start=s.index('    local function stopJob(name,reason)')
end=s.index('    local function toggleJob(',start)
fixture=(root/'tests/job_runner.luau').read_text().replace('-- INSERT JOB RUNNER',s[start:end])
# Keep relative require paths under tests and guarantee cleanup even on failure.
with tempfile.NamedTemporaryFile(mode='w',suffix='.luau',prefix='_job_fixture_',dir=root/'tests',delete=False) as f:
    path=Path(f.name);f.write(fixture)
try:
    subprocess.run([str(luau),str(path)],check=True)
finally:
    path.unlink()
start=s.index('    local function initSessionOverview()')
end=s.index('    initSessionOverview()',start)
fixture=(root/'tests/session_overview.luau').read_text().replace('-- INSERT SESSION OVERVIEW',s[start:end])
with tempfile.NamedTemporaryFile(mode='w',suffix='.luau',prefix='_overview_fixture_',dir=root/'tests',delete=False) as f:
    path=Path(f.name);f.write(fixture)
try:
    subprocess.run([str(luau),str(path)],check=True)
finally:
    path.unlink()
print('Hub validation passed; Roblox runtime verification still required')
