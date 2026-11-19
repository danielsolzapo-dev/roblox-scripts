"""Embed the PC controls into the standalone; keep source reviewable separately."""
from pathlib import Path
import sys
root = Path(__file__).resolve().parents[1]
path = root / 'RobloxUILibrary/Standalone.client.luau'
source = (root / 'RobloxUILibrary/PCSuite.luau').read_text(encoding='utf-8').strip()
text = path.read_text(encoding='utf-8')
begin, end = '-- BEGIN GENERATED PC SUITE\n', '-- END GENERATED PC SUITE'
start = text.index(begin) + len(begin)
finish = text.index(end, start)
body = 'local initPCSuite = (function()\n' + '\n'.join('    ' + line for line in source.splitlines()) + '\nend)()\n'
updated = text[:start] + body + text[finish:]
if '--check' in sys.argv:
    if updated != text:
        raise SystemExit('PCSuite module is out of sync')
    print('PCSuite module synchronized')
else:
    path.write_text(updated, encoding='utf-8', newline='\n')
