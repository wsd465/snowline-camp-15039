"""Run the two actual Godot projects and the deliberately wrong assertion."""
import json, os, platform, subprocess, tempfile
from pathlib import Path
root=Path(__file__).resolve().parent
exe=os.environ.get("GODOT","godot")
print(platform.system(),platform.version(),platform.machine(),"Python",platform.python_version(),flush=True)
with tempfile.TemporaryDirectory() as td:
    for target,negative,expected in [('reference',False,0),('reference',True,1),('starter',False,1)]:
        args=['--headless','--path',target,'--script','res://tests/run.gd']
        if negative:args+=['--','negative']
        print('$ godot',' '.join(args),flush=True)
        r=subprocess.run([exe,*args],cwd=root,env=dict(os.environ,EVIDENCE=td),capture_output=True,timeout=45)
        print(r.stdout.decode('utf8').replace(chr(13),'').strip())
        print('exit',r.returncode)
        if r.stderr:print(r.stderr.decode('utf8','replace'))
        assert r.returncode==expected and not r.stderr
        out=Path(td)/('negative.json' if negative else 'results.json')
        result=json.loads(out.read_text('utf8'))
        fails=[c['id'] for c in result['checks'] if not c['ok']]
        if negative:assert fails==['R2.boundary']
        elif target=='reference':assert not fails
        else:assert 'R2.boundary' in fails and 'R1.win' in fails
        if os.environ.get('SAVE_RUNS')=='1':
            (root/'evidence'/('negative.json' if negative else target+'.json')).write_bytes(out.read_bytes())
        out.unlink()
print('Godot 15039 | reference, negative control and incomplete starter | PASS')

