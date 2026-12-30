from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import pymupdf as fitz
from io import BytesIO
import json
pdfmetrics.registerFont(TTFont('CJK',r'C:\Windows\Fonts\msyh.ttc',subfontIndex=0))
ink='#182F48';sea='#006D65';red='#AD452A';grey='#4E687A';outline='#BBCFD5';light='#EBF6F3'
def make(height,paint):
    s=BytesIO()
    c=canvas.Canvas(s,pagesize=(480,height),pageCompression=1,invariant=1)
    def txt(x,y,t,col=ink,sz=9,align='c',num=False):
        c.setFillColor(HexColor(col))
        c.setFont('Helvetica-Bold' if num else 'CJK',sz)
        {'l':c.drawString,'r':c.drawRightString,'c':c.drawCentredString}[align](x,y,t)
    def line(x,y,xx,yy,col=outline,width=.7):
        c.setLineWidth(width);c.setStrokeColor(HexColor(col));c.line(x,y,xx,yy)
    def poly(pts,col):
        p=c.beginPath();p.moveTo(*pts[0])
        for v in pts[1:]:p.lineTo(*v)
        p.close();c.setFillColor(HexColor(col));c.drawPath(p,fill=1,stroke=0)
    paint(c,txt,line,poly)
    c.showPage();c.save()
    d=fitz.open(stream=s.getvalue(),filetype='pdf')
    svg=d[0].get_svg_image(text_as_path=True)
    return '#image(bytes('+json.dumps(svg,ensure_ascii=False)+'),width:100%)'
def main(c,txt,line,poly):
    x=lambda n:12+453*(n-1)/4.6
    y=54
    poly([(x(1.71858),47),(x(4.14653),47),(x(4.14653),61),(x(1.71858),61)],'#FBE5D9')
    line(x(1),y,467,y,outline,1.2)
    line(x(1.71858),y,x(4.14653),y,red,1.8)
    txt((x(1.71858)+x(4.14653))/2,68,'现有界仍允许反例落入此区间',red,9)
    for value,desc,top,out,col,align in [(1,'典型值',True,9,sea,'l'),(1.56,'原目标',False,60,sea,'c'),(1.71858,'反例门槛',True,100,red,'c'),(4.14653,'新上界',False,x(4.14653),red,'c'),(5.48671,'经典上界',True,467,grey,'r')]:
        xx=x(value)
        y2=y+17 if top else y-17
        line(xx,y,xx,y2,col,.9)
        c.setFillColor(HexColor(col));c.circle(xx,y,2.9,fill=1,stroke=0)
        txt(out,88 if top else 22,str(value),col,11,align,True)
        txt(out,75 if top else 8,desc,ink,8.4,align)
def tags(c,txt,line,poly):
    mu=25/128;k=25/224
    x=lambda v:30+(v-.06)*247/(1/7-.06)
    y=lambda w:18+w*695
    l=.06;r=1/7
    pts=lambda q:[(x(i),y(j)) for i,j in q]
    poly(pts([(l,0),(l,l),(mu/2,mu/2),(r,mu-r),(r,0)]),'#DFEFED')
    poly(pts([(mu/2,mu/2),(k,k),(r,25/96-4*r/3),(r,mu-r)]),'#FCE4D6')
    for a,b in [((l,l),(k,k)),((k,k),(r,25/96-4*r/3))]:
        line(x(a[0]),y(a[1]),x(b[0]),y(b[1]),ink,1)
    line(x(mu/2),y(mu/2),x(r),y(mu-r),red,1)
    line(x(l),y(0),x(r)+8,y(0),grey);line(x(l),y(0),x(l),102,grey)
    for v,t in [(l,'0.06'),(mu/2,'25/256'),(k,'25/224'),(r,'1/7')]:
        line(x(v),y(0),x(v),y(0)-3,grey);txt(x(v),4,t,grey,8)
    txt(12,98,'w',grey,9,'c',True);txt(293,16,'v',grey,9,'c',True)
    txt(134,42,'第一段',sea,9)
    line(196,84,220,103,red);txt(224,100,'第二段',red,8.3,'l')
    txt(320,89,'合并两个标记的范围',ink,10,'l')
    txt(320,69,'第一段  v + w ≤ 25/128',sea,8.3,'l')
    txt(320,51,'第二段  v + w > 25/128',red,8.3,'l')
    txt(320,29,'上边界由 w = v 与增量为零',grey,8.1,'l')
    txt(320,16,'的直线中较低的一条给出。',grey,8.1,'l')
def get_figures():
    return {1:make(105,main),2:make(110,tags)}
