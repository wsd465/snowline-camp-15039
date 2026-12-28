"""Build an isolated student archive from a clean checkout, without solutions or grader."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import csv, hashlib, io, sys
root = Path(__file__).resolve().parents[1]
out = Path(sys.argv[1]) if len(sys.argv) > 1 else root.parent / '15039-student.zip'
with (root/'SOURCES.csv').open(encoding='utf-8-sig',newline='') as f:
    headers, *rows = csv.reader(f)
keep = [row for row in rows if row[0].startswith(('starter/', 'brief/', 'engine/', 'vendor/', 'assets/', 'licenses/')) or row[0]=='SOURCES.md']
table = io.StringIO(newline='')
csv.writer(table).writerows([headers, *keep])
with ZipFile(out, 'x', ZIP_DEFLATED) as z:
    for row in keep:
        data = (root/row[0]).read_bytes()
        assert hashlib.sha256(data).hexdigest() == row[-1], row[0]
        z.writestr(row[0], data)
    z.writestr('SOURCES.csv', table.getvalue().encode('utf-8-sig'))
print(out.name, len(keep)+1, 'files')

