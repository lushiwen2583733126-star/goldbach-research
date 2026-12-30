// 本文为独立 Typst 源文件，不依赖网络。建议 Typst 0.15.2。
// 页码按物理页。附带的 Python 程序独立于排版。
#set document(title: "最小素因子、带符号筛与孤立例外", author: "Codex 辅助研究 · 第四稿", date: datetime(year: 2026, month: 12, day: 30))
#let ink=rgb("#162C43")
#let sea=rgb("#006C66")
#let red=rgb("#A83D25")
#let grey=rgb("#475E72")
#let rule=rgb("#C1D2D8")
#let fog=rgb("#EAF5F2")
#let sand=rgb("#FFF2E9")
#let sans=("Noto Sans","Noto Sans SC","Microsoft YaHei")
#let serif=("Libertinus Serif","Noto Serif SC","SimSun")
#let mono=("Consolas","DejaVu Sans Mono","Noto Sans SC")
#set text(font:serif,lang:"zh",region:"CN",size:11.7pt,fill:ink)
#set par(justify:true,leading:.94em,spacing:1.12em)
#set page(paper:"a4",margin:(x:20mm,top:21mm,bottom:21mm),
 header:context [
  #set text(font:sans,size:8.1pt,fill:grey)
  #text(fill:sea,weight:650)[解析数论  /  二元哥德巴赫问题] #h(1fr) 审稿与继续研究 #h(1em) IV #h(1em) 2026.12.30
  #v(4pt)
  #line(length:100%,stroke:.65pt+rule)
 ],
 footer:context [
  #line(length:100%,stroke:.65pt+rule)
  #v(3pt)
  #set text(font:sans,size:8.1pt,fill:grey)
  #text(fill:red,weight:650)[研究草稿 · 强哥德巴赫猜想未证] #h(1fr) 最小素因子、带符号筛与孤立例外 #h(1.4em) #text(weight:700,fill:ink)[#counter(page).display("01") / #counter(page).final().at(0)]
 ])
#show strong: set text(font:sans,weight:680,fill:ink)
#show raw: set text(font:mono,size:9.7pt,fill:grey)
#show math.equation: set text(size:1.035em)
#show math.equation.where(block:true): set block(above:.85em,below:.85em)
#show heading.where(level:1): it => block(above:0pt,below:14pt)[#text(font:sans,size:19pt,fill:ink,weight:730)[#it.body]]
#show heading.where(level:2): it => block(above:1.05em,below:.56em)[#text(font:sans,size:12.1pt,fill:sea,weight:660)[#it.body]]
#let tag(s)=block(above:0pt,below:8pt)[#text(font:sans,size:9pt,fill:sea,weight:650,tracking:.44pt)[#s]]
#let pg(s,t)={pagebreak();tag(s);heading(level:1,t)}
#let info(s,alert:false)=block(fill:if alert {sand} else {fog},stroke:(left:2pt+if alert {red} else {sea}),inset:(x:11pt,y:9pt),above:.95em,below:.95em,width:100%,breakable:false)[#s]
#let tiny(t)=text(font:sans,size:9pt,fill:grey)[#t]
#let cite(url,s)=link(url,text(fill:sea,s))
#let tab(..opts)={
 set text(font:sans,size:9.65pt)
 set par(leading:.58em,justify:false)
 set table(stroke:(x,y)=>(bottom:.52pt+rule),inset:(x:6pt,y:6pt),fill:(x,y)=>if y==0 {fog})
 table(..opts)
}
#let PP=math.bb("P")
#let FF=math.cal("F")
#let ff=math.cal("f")
#let LL=math.cal("L")
#let EE=math.cal("E")
#let HH=math.cal("H")
#let RR=math.bb("R")
#let ZZ=math.bb("Z")
#let Mj=math.frak("M")
#let Mn=math.frak("m")
#let ll=$≪$
#let gg=$≫$
#let divides=$∣$
#let asymp=$≍$
#let gcd=math.op("gcd")
#let lcm=math.op("lcm")
#let Re=math.op("Re")
#let Var=math.op("Var")
#let supp=math.op("supp")
#let eps=math.epsilon
#let vartheta=$ϑ$
#let chiE=math.chi
#let lpf=math.op("lpf")
#let oc=$→$
#let gap=$Delta$

#let safe(s)=text(fill:sea,weight:650,font:sans,s)
#tag[第四稿　/　审稿结论与新结果]
#text(font:sans,weight:740,size:23pt)[最小素因子、带符号筛与孤立例外]
#v(6pt)
#text(font:sans,size:11.6pt,fill:grey)[同一归一化下的逐点改进，及分布信息的适用边界]

#info(alert:true)[
*没有证明强哥德巴赫猜想。* 本稿将第三稿的带符号余量从约 $0.047214$ 提高到 $0.070276$ 以上，仍缺对每个充分大偶数的消去估计。所有新推导均待外部复核，不主张优先权。
]
#tab(columns:(1.32fr,1.12fr,1.5fr),
 [*对象*],[*前三稿复核*],[*第四稿*],
 [二阶矩上极限，经典工具],[$<5.48671$],[保留，独立于强化输入],
 [同一上极限，强化输入],[$<4.16440$],[#safe[$<4.14653$]],
 [沿 $F_N arrow.r 0$ 的下极限],[$>1.71169$],[#safe[$>1.71858$]],
 [原权重的 $2F_N+LL_N$],[$>=0.0467-o(1)$],[#safe[$>=0.070276-o(1)$]],
 [几乎所有偶数的 $T_N-1$],[$O((log log X)/(log X))$],[$O_B ((log X)^(-B))$，任意固定 $B$])
#v(2pt)
上表的强化输入为 Lichtman 预印本的命题 3.2、5.2 加上良分解余项线性筛。这里按原文陈述调用，未独立重证其谱估计。表中不能把上界和反例门槛之间的距离当作证明完成度。
== 读者可以先检查的三件事
*一　标记两个素因子。* 固定已知因子后对余因子再做一次 Buchstab 分解。两次标记可合成一个模数系数。额外空间有严格的参数范围。
 
*二　保留所有组。* 对 $q alpha$ 的小分母频率取原像。其余分母含 $q$ 的弧在圆周上的重叠数可控。由此消除旧稿截去大组带来的误差。
 
*三　构造一条固定的整数序列。* 同时模拟小素因子排除、全频率的任意对数精度、半水平等差数列估计及指定目标的近全水平整除统计，仍能在无穷多个目标完全缺解。该序列容许合数进入支撑，不能当成真素数的反例。
 
== 仍须跨过的二阶矩区间
@FIG1@

#tiny[阅读路径　A 部分逐条审稿，B 部分给出强化推导，C 部分检验平均与逐点之间的距离，D 部分说明新理论、证书、文献与后续方向。]
