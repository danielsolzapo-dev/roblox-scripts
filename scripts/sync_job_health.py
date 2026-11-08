"""Embed the tested health module so the released hub has no new HTTP dependency."""
from pathlib import Path
import sys
root = Path(__file__).resolve().parents[1]
source = (root / 'RobloxUILibrary/JobHealth.luau').read_text().strip()
path = root / 'RobloxUILibrary/Standalone.client.luau'
text = path.read_text()
begin = '    -- BEGIN GENERATED JOB HEALTH\n'
end = '    -- END GENERATED JOB HEALTH'
start = text.index(begin) + len(begin)
finish = text.index(end, start)
body = '    kaitunRuntime.Health = (function()\n' + '\n'.join('        '+line for line in source.splitlines()) + '\n    end)().new(os.clock)\n'
updated = text[:start] + body + text[finish:]
if '--check' in sys.argv:
    if updated != text:
        raise SystemExit('Job health module is out of sync')
    print('Job health module synchronized')
else:
    path.write_text(updated)
