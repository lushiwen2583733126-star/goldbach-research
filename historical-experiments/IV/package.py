from pathlib import Path
import shutil,zipfile,hashlib,sys,subprocess,os,json
import pymupdf as fitz
import typst
base=Path(__file__).resolve().parent
out=base.parent/'outputs'
out.mkdir(exist_ok=True)
src=base/'study.typ';pdf=base/'study.pdf'
pyfiles=['verify.py','rigorous.py','twotag.py','signed.py','check_regions.py','tests.py','quadrature.py']
def capture(root,args):
    return subprocess.run(['python','-B']+args,cwd=root,capture_output=True,encoding='utf-8',check=True).stdout
record={'reference.txt':['verify.py'],'quadrature-12.txt':['quadrature.py','12'],'quadrature-20.txt':['quadrature.py','20']}
for fn,args in record.items():
    if '--run' in sys.argv or not (base/fn).exists():
        print('running',args,flush=True)
        (base/fn).write_text(capture(base,args),encoding='utf-8')
for s,d in [(src,out/'goldbach-IV.typ'),(pdf,out/'goldbach-IV.pdf')]:
    shutil.copyfile(s,d)
zipout=out/'goldbach-IV-source.zip'
with zipfile.ZipFile(zipout,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=8) as z:
    for n in ['README.md',*pyfiles,*record.keys()]:
        z.write(base/n,n)
    z.write(src,'goldbach-IV.typ')
with zipfile.ZipFile(zipout) as z:
    assert z.testzip() is None
    v=base/'reopened'
    z.extractall(v)
    assert (v/'goldbach-IV.typ').read_bytes()==src.read_bytes()
newdoc=typst.compile(str(v/'goldbach-IV.typ'),root=str(v))
f=fitz.open(out/'goldbach-IV.pdf')
g=fitz.open(stream=newdoc,filetype='pdf')
assert len(f)==len(g)==33
print('links',sum(len(p.get_links()) for p in f))
for k,(p,q) in enumerate(zip(f,g)):
    assert p.get_text()==q.get_text() and '�' not in p.get_text(),k
    assert p.get_pixmap(matrix=fitz.Matrix(.75,.75)).samples==q.get_pixmap(matrix=fitz.Matrix(.75,.75)).samples,k
    assert not any(r[0]<36 or r[2]>558 or r[3]>785 for r in p.get_text('blocks') if 40<r[1]<788),k
print('PDF compiled and all pages matched the reopened source rendering')
if '--compare' in sys.argv:
    for fn,args in record.items():
        print('recheck',args,flush=True)
        assert capture(v,args)==(v/fn).read_text(encoding='utf-8'),fn
print('verifying previous hashes')
for line in json.loads((base/'prior_hashes.json').read_text(encoding='utf-8-sig')):
    assert hashlib.sha256(Path(line['Path']).read_bytes()).hexdigest().upper()==line['Hash']
for c in out.iterdir():
    print(c.name,c.stat().st_size)
