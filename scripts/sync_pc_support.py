"""Embed PCSupport into the standalone without introducing a remote dependency."""
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
path = root / 'RobloxUILibrary/Standalone.client.luau'
source = (root / 'RobloxUILibrary/PCSupport.luau').read_text(encoding='utf-8').strip()
text = path.read_text(encoding='utf-8')
begin = '-- BEGIN GENERATED PC SUPPORT\n'
end = '-- END GENERATED PC SUPPORT'
start = text.index(begin) + len(begin)
finish = text.index(end, start)
body = 'local PCSupport = (function()\n' + '\n'.join('    ' + line for line in source.splitlines()) + '\nend)()\n'
updated = text[:start] + body + text[finish:]
if '--check' in sys.argv:
    if updated != text:
        raise SystemExit('PCSupport module is out of sync')
    print('PCSupport module synchronized')
else:
    path.write_text(updated, encoding='utf-8', newline='\n')
