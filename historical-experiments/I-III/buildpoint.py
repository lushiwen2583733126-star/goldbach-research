"""Typeset the math, draw the window diagram with ReportLab and prepare visual checks."""
from pathlib import Path
import sys
import os
import re
import json
import ast
sys.stdout.reconfigure(encoding="utf-8")
import subprocess
import typst
import pymupdf as fitz
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from pypdf import PdfReader

base=Path(__file__).resolve().parent
out=base.parent/'outputs'
doc=out/'individual.typ'
pdf=out/'individual.pdf'
teal='#066D65'
navy='#142E4A'
rust='#B34526'
gray='#536677'

def graphic():
    name=base/'reflection.pdf'
    c=canvas.Canvas(str(name),pagesize=(476,94),pageCompression=1)
    c.setTitle('Sliding and reflected intervals')
    c.setLineCap(1)
    def line(x,y,x1,y1,col,w=1):
        c.setLineWidth(w)
        c.setStrokeColor(HexColor(col))
        c.line(x,y,x1,y1)
    def label(x,y,t,col=navy,size=10,face='Times-Italic',right=False):
        c.setFillColor(HexColor(col))
        c.setFont(face,size)
        (c.drawRightString if right else c.drawString)(x,y,t)
    for h in [72,44,12]:
        line(59,h,459,h,'#B2C6C8',0.7)
    for i,y in enumerate([72,44,12]):
        label(10,y-3,['p','q','p + q'][i],navy,12)
    for x,y,x2,col in [(94,72,172,teal),(198,44,338,teal),(167,12,385,rust)]:
        line(x,y,x2,y,col,3.5)
        c.setStrokeColor(HexColor(col))
        c.setFillColorRGB(1,1,1)
        c.setLineWidth(1.3)
        c.circle(x,y,2.7,fill=1,stroke=1)
        c.setFillColor(HexColor(col))
        c.circle(x2,y,2.8,fill=1,stroke=0)
    label(92,81,'y',teal)
    label(150,81,'(1 + h)y',teal)
    label(186,53,'x - y',teal)
    label(308,53,'(1 + h)(x - y)',teal)
    label(165,21,'x',rust)
    label(366,21,'x + H',rust)
    for x,y,col in [(118,72,teal),(276,44,teal),(269,12,rust)]:
        line(x,y-5,x,y+5,col,1.4)
        c.setFillColor(HexColor(col)); c.circle(x,y,3.6,fill=1,stroke=0)
    c.showPage(); c.save()
    with fitz.open(name) as f:
        svg=f[0].get_svg_image(text_as_path=True)
    return svg

def table_data():
    source=(out/'verify_goldbach.py').read_text(encoding="utf-8")
    ast_data=ast.parse(source)
    return {a.targets[0].id:ast.literal_eval(a.value) for a in ast_data.body if isinstance(a,ast.Assign) and isinstance(a.value,ast.Tuple)}

def graphic_weights(data):
    name=base/'weights.pdf'
    c=canvas.Canvas(str(name),pagesize=(475,128),pageCompression=1)
    c.setTitle('Two explicit positive-definite masks')
    def xx(t):return 37+t*(421/3)
    def yy(t):return 18+(t+1.15)*31.5
    c.setFillColor(HexColor('#EDF7F5'));c.rect(xx(1),yy(-1.15),xx(1.5)-xx(1),yy(2.22)-yy(-1.15),stroke=0,fill=1)
    c.setFont('Helvetica',8.5)
    for j in [-1,0,1,2]:
        c.setLineWidth(.65 if j==0 else .35)
        c.setStrokeColor(HexColor('#658090' if j==0 else '#B9CFD4'))
        c.line(xx(0),yy(j),xx(3),yy(j))
        c.setFillColor(HexColor(gray))
        c.drawRightString(31,yy(j)-2.5,str(j))
    for j in range(7):
        t=j/2
        c.setLineWidth(.55 if t==1 else .28)
        c.setStrokeColor(HexColor('#658090' if t==1 else '#B9CFD4'))
        c.line(xx(t),yy(-1.15),xx(t),yy(2.20))
        c.drawCentredString(xx(t),5,f"{t:g}")
    c.setLineJoin(1)
    for tag,col in [('INNER_ONLY',rust),('WITH_TAIL',teal)]:
        row=data[tag]+(0,)
        c.setDash([3.0,2.4] if tag=='INNER_ONLY' else [])
        c.setLineWidth(1.65)
        c.setStrokeColor(HexColor(col))
        p=c.beginPath()
        p.moveTo(xx(0),yy(row[0]/1e7))
        for k in range(1,len(row)):
            p.lineTo(xx(k/32),yy(row[k]/1e7))
        p.lineTo(xx(3),yy(0));c.drawPath(p)
    c.setDash([])
    c.setFillColor(HexColor(navy));c.setFont('Times-Italic',9)
    c.drawString(2,114,'W(t)')
    c.drawString(469,6,'t')
    c.setFillColor(HexColor(teal));c.circle(xx(1),yy(-1),2.9,fill=1,stroke=0)
    c.setFont('Helvetica',8.3)
    c.drawString(xx(1)+15,yy(-1)-7.8,'(1, -1)')
    c.showPage();c.save()
    with fitz.open(name) as f:
        return f[0].get_svg_image(text_as_path=True)

def format_data(data):
    res=[]
    for start in range(0,len(data),8):
        res.append(f'{start:2}  |'+''.join(f'{q:10d}' for q in data[start:start+8]))
    return '\n'.join(res)

def compile_typ():
    raw=(base/'individual.typ').read_text(encoding='utf-8')
    svg=""
    raw=raw.replace('"ARTREFLECTION"',json.dumps(svg.replace('\n','')))
    data=table_data()
    if 'ARTMASK' in raw:
        raw=raw.replace('"ARTMASK"',json.dumps(graphic_weights(data).replace('\n','')))
        raw=raw.replace('COEFF_INNER',format_data(data['INNER_ONLY']))
        raw=raw.replace('COEFF_OUTER',format_data(data['WITH_TAIL']))
    doc.write_text(raw,encoding='utf-8')
    try:
        result,warns=typst.compile_with_warnings(str(doc),pdf_tags=False)
    except typst.TypstError as err:
        print('\n'.join(s[:210] for s in str(getattr(err,"diagnostic",str(err))).splitlines())[:2000])
        return False
    for w in warns[:15]:
        print(getattr(w,"diagnostic",str(w))[:600])
    pdf.write_bytes(result)
    return True

def examine():
    p=PdfReader(pdf)
    print('pdf',pdf.stat().st_size,'pages',len(p.pages),'links',sum(len(i.get('/Annots',[])) for i in p.pages))
    with fitz.open(pdf) as f:
        for i,page in enumerate(f):
            bs=[b for b in page.get_text('blocks') if b[1]>41 and b[1]<791 and b[6]==0]
            if bs:
                print(str(i+1).zfill(2),len(page.get_text()),round(min(b[0] for b in bs)),round(max(b[2] for b in bs)),round(max(b[3] for b in bs)),bs[0][4].strip()[:36].replace('\n',' '))
            else:
                print(i+1, 'no content')
        (base/'individual.txt').write_text('\n'.join(p.extract_text() for p in p.pages),encoding='utf8')
    if 'render' in sys.argv:
        args=['pdftoppm','-r','108','-png',str(pdf),str(base/'ind')]
        subprocess.run(args,check=True,capture_output=True)

if __name__=='__main__':
    if compile_typ():
        examine()
    else:
        sys.exit(1)
