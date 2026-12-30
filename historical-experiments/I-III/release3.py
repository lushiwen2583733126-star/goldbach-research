from pathlib import Path
import sys, zipfile, subprocess, tempfile, shutil
import typst
import pymupdf as fitz
from pypdf import PdfReader
here=Path(__file__).resolve().parent
out=here.parent/"outputs"
name=out/"goldbach-III-source.zip"
checks=[("reference-64k.txt","verify_nextstep.py"),("reference-128k.txt","verify_nextstep.py","128000"),("reference-checks.txt","check_identities.py")]
def run(p,cmd):
 return subprocess.run([sys.executable,"-I","-X","utf8",*cmd],cwd=p,check=True,capture_output=True).stdout.decode("utf8").replace("\r\n","\n")
for file in ("verify_nextstep.py","check_identities.py"):
 shutil.copyfile(here/file,out/file)
for file,*cmd in checks:
 result=run(out,cmd)
 assert result.rstrip().endswith("OK")
 (here/file).write_text(result,encoding="utf8")
with zipfile.ZipFile(name,"w",zipfile.ZIP_DEFLATED) as z:
 for p in (out/"nextstep.typ",out/"verify_nextstep.py",out/"check_identities.py",here/"README-III.md",here/"independent3.py",*(here/file for file,*_ in checks)):
  z.write(p,p.name)
with tempfile.TemporaryDirectory(prefix="review_",dir=here) as tmp:
 t=Path(tmp)
 with zipfile.ZipFile(name) as z:
  assert z.testzip() is None
  z.extractall(t)
 audit=subprocess.run([sys.executable,"-X","utf8","independent3.py"],cwd=t,check=True,capture_output=True)
 print(audit.stdout.decode().splitlines()[-1])
 for file,*cmd in checks:
  a=run(t,cmd)
  assert a==(t/file).read_text(encoding="utf8")
  print(file, "OK",len(a.splitlines()))
 output,w=typst.compile_with_warnings(str(t/"nextstep.typ"),pdf_tags=False)
 assert not w
 (t/"nextstep.pdf").write_bytes(output)
 def inspect(path):
  with fitz.open(path) as doc:
   assert len(doc)==24
   for page in doc:
    for x0,y0,x1,y1,*_ in page.get_text("blocks"):
     assert x0>39 and x1<555 and y0>10 and y1<830,(page.number,x0,y0,x1,y1)
   txt=[p.get_text() for p in doc]
   alltxt="".join(txt)
   assert all(s in alltxt for s in ["4.16440","5.48671","1.71169","0.0467","518113"])
   assert chr(65533) not in alltxt
   return txt
 assert inspect(t/"nextstep.pdf")==inspect(out/"nextstep.pdf")
 assert len(PdfReader(out/"nextstep.pdf").pages)==24
 print("pdf text matched; rebuild byte match",output==(out/"nextstep.pdf").read_bytes())
print("package",name.stat().st_size)
