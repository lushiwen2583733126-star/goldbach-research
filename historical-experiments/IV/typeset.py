from pathlib import Path
import typst,pymupdf as fitz
import sys,io
ROOT=Path(__file__).resolve().parent
doc='\n\n'.join(p.read_text(encoding='utf-8') for p in sorted(ROOT.glob('part??.typ')))
if '@FIG' in doc:
    from figures import get_figures
    for k,s in get_figures().items():doc=doc.replace('@FIG'+str(k)+'@',s)
src=ROOT/'study.typ'
src.write_text(doc+'\n',encoding='utf-8')
try:
    bs=typst.compile(str(src),root=str(ROOT))
except Exception as e:
    print(getattr(e,'diagnostic',str(e))[:3500])
    raise SystemExit(2)
(ROOT/'study.pdf').write_bytes(bs)
f=fitz.open(stream=bs,filetype='pdf')
print(f'{len(f)} pages, {len(bs)} bytes.')
for j,p in enumerate(f):
    blocks=[z for z in p.get_text('blocks') if z[1]>39 and z[1]<788]
    if not blocks:print(j+1,'empty');continue
    bottom=max(z[3] for z in blocks)
    w=max(z[2] for z in blocks)
    print(f'{j+1:2d} {len(p.get_text()):4d} {bottom:3.0f} {w:3.0f} {blocks[0][4].splitlines()[0][:24]}')
    if str(j+1) in sys.argv or 'all' in sys.argv:
        p.get_pixmap(matrix=fitz.Matrix(1.18,1.18),alpha=False).save(str(ROOT/f'study-{j+1:02d}.png'))
