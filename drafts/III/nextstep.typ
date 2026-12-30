// 可编辑研究笔记。Typst 0.15.2 排版，不需要联网或额外数据。
#set document(title: "最小素因子与反射素数的二阶矩", author: "Codex 生成的条件性研究草稿", date: datetime(year: 2026, month: 12, day: 29))
#let ink=rgb("#132C46")
#let teal=rgb("#006B62")
#let warm=rgb("#AB4226")
#let grey=rgb("#476072")
#let linecol=rgb("#C6D6D9")
#let paper=rgb("#ECF6F4")
#let sans=("Noto Sans", "Noto Sans SC", "Microsoft YaHei")
#let serif=("Libertinus Serif","Noto Serif SC","SimSun")
#let monof=("Consolas","DejaVu Sans Mono","Noto Sans SC")
#set text(lang:"zh",region:"CN",font:serif,size:11.7pt,fill:ink)
#set par(justify:true, leading:0.96em, spacing:1.15em)
#set page(paper:"a4", margin:(x:20.5mm,top:22mm,bottom:22mm),
  header:context [
    #set text(font:sans,size:8.3pt,fill:grey)
    #text(fill:teal,weight:650)[解析数论  /  研究笔记] #h(1fr) 二元哥德巴赫问题 · III #h(1.1em) 2026.12.29
    #v(4pt)
    #line(length:100%,stroke:0.7pt+linecol)
  ],
  footer:context [
    #line(length:100%,stroke:0.7pt+linecol)
    #v(3pt)
    #set text(font:sans,size:8.2pt,fill:grey)
    #text(fill:warm,weight:600)[研究草稿 · 二元猜想仍未证明] #h(1fr) 最小素因子与反射素数的二阶矩 #h(1.2em) #text(weight:650,fill:ink)[#counter(page).display("01") / #counter(page).final().at(0)]
  ])
#show strong: set text(font:sans,weight:660,fill:ink)
#show math.equation: set text(size:1.04em)
#show math.equation.where(block:true): set block(above:0.95em,below:0.94em)
#show heading.where(level:1): it => block(above:0pt,below:17pt)[
  #text(font:sans,size:20pt,fill:ink,weight:720)[#it.body]
]
#show heading.where(level:2): it => block(above:1.35em,below:0.74em)[
  #text(font:sans,size:12.6pt,fill:teal,weight:670)[#it.body]
]
#let over(t) = block(above:0pt,below:10pt)[#text(font:sans,fill:teal,weight:650,size:9pt,tracking:.55pt)[#t]]
#let tiny(t) = text(font:sans,size:8.7pt,fill:grey)[#t]
#let boxit(body,alert:false) = block(fill:if alert {rgb("#FCF3EB")} else {paper},stroke:(left:2.3pt+if alert {warm} else {teal}),inset:(x:12pt,y:10pt),width:100%,above:.9em,below:.9em,breakable:false)[#body]
#let ch(num,label,title) = {
  pagebreak()
  over[#num #h(.7em) / #h(.7em) #label]
  heading(level:1,title)
}
#let citeurl(url,body)=link(url,text(fill:teal,body))
#let mono(t) = text(font:monof, size:.92em,t)
#let Rr=math.op("Re")
#let supp=math.op("supp")
#let Sc=math.frak("S")
#let gg=$≫$
#let ll=$≪$
#let divides=$∣$
#let asymp=$≍$
#let lcm=math.op("lcm")
#let gcd=math.op("gcd")
#let arccos=math.op("arccos")
#let Var=math.op("Var")
#let sgn=math.op("sgn")
#let HH=math.cal("H")
#let PP=math.bb("P")
#let RRb=math.cal("R")
#let SS=math.frak("S")
#let lpr=math.op("lpf")

#let bF=math.cal("F")
#let bf=math.cal("f")
#let EE=math.cal("E")
#let MM=math.frak("M")
#let mm=math.frak("m")
#let liou=math.op("Liou")
#let diag=math.op("diag")
#let Prob=math.op("Prob")
#let eps=math.epsilon
#let mtbl(..args)={
 set table(inset:(x:7pt,y:6pt),stroke:(x,y)=>(bottom:0.5pt+linecol))
 table(fill:(x,y)=>if y==0 {paper},..args)
}
#over[逐点问题   /   第三稿   ·   接第二稿第 8 至 12 页]
= 最小素因子与反射素数的二阶矩

沿用第二稿的区间、正权、最小因子分组、非对角二阶矩 $T_N$。核心问题是能否对每个充分大的偶数都把这个量压到 $1.56$。本稿得到几个较小的上界，并找到一种在整除数据近乎完备时仍然存在的障碍。*没有完成强哥德巴赫猜想的证明。*

#mtbl(columns:(1.6fr,1.13fr,2.7fr),
  [*使用的输入*],[*界或极限*],[*适用范围*],
  [第二稿第 11 页],[$<10.073$],[原来的逐点上极限估计。],
  [经典分布定理],[$<5.48671$],[整批选取高值组，再扣掉小因子必有的质量。],
  [再用卷积命题],[$<4.16440$],[经第 5 至 9 页及第 19 页补篇得到。],
  [平方平均论证],[$1+o(1)$],[几乎所有偶数，例外个数见第 15 页。],
  [若存在无穷反例],[$>1.71169$],[沿反例序列的下极限，使用同一卷积输入。],
  [原定目标],[$<=1.56$],[若对上极限成立，充分大偶数有解。])

== 两个容易混淆的数字
*对原二阶矩的估计*　即使按最强一档计算，上界仍比 $1.56$ 高约 $2.6044$。反例必须达到的新下界本身也是一条可用门槛。若能将上极限压到 $1.71169$，一样可以排除充分大反例。

*改用带符号的相关和*　第 20 至 22 页把充分条件改为一个归一化次弧积分的上极限不超过 $0.046$，尺度和对象都有变化。它没有把原二阶矩降至 $0.046$。

== 先看结论的边界
*把整除统计单独推至极限，也有缺口。* 对第 11 页定义的非负权重类，假设整除信息有任意小于 1 的分布指数，则 $T_N$ 的普遍最优上极限常数约为 $1.971002$。第二稿的正号权正好达到它，而且素数一侧完全没有命中。这个常数不是真素数的下界。

#boxit(alert:true)[*证据等级。* 这里的数值来自渐近论证，区间程序只检验常数。本稿未经同行复核。最需要独立核验的是将 Lichtman 预印本命题 5.2 用于任意选组的步骤，以及第 7 页长变量估计。第 3 至 4 页、第 11 至 15 页的主要结论不依赖这两步。带符号的判据用到第 5 页的卷积估计，但可避开第 7 页的倒数相位。]

#tiny[阅读顺序　先读第 2、9、11、16 页可把握结论。第 5 至 8 页给出强化估计的技术细节。第 17 页列出复算办法，第 18 页列出来源。第 19 至 23 页给出更强上界和独立的带符号判据。]

#ch[01][量与尺度][保留原来的非对角二阶矩]
令 $N$ 沿偶数趋于无穷，$L=log N$，$I=(N/3,N/2]$，$X_0=abs(I)/L$，$theta(n)=(log n)bold(1)_(n in PP)$。写
$ sigma=product_(p divides N) p/(p-1) product_(p ∤ N) (p(p-2))/(p-1)^2 ,
quad F_N=1/(sigma X_0) sum_(m in I ∩ PP) theta(N-m). $
局部因子按素数取积，$sigma gg 1$。只用 $m in I$ 的表示。若 $F_N>0$，即有一对素数之和等于 $N$。

令 $q$ 跑遍 $N^(1/7)<=q<=sqrt(N/3)$ 中的素数，$lpr$ 表示最小素因子。定义
$ D_q={r in ZZ:q r in I, lpr(r)>=q}, quad B_q=abs(D_q), quad M=sum_q B_q, $
$ A_q=sum_(r in D_q) theta(N-q r), quad b_q=A_q/(sigma B_q), quad lambda_q=B_q/M. $
只取非空组。令 $u=log q/L$，$t=1/u-1$，$1<t<=6$。后面常用
#boxit[
 $ T_N=1/(sigma^2 M) sum_q 1/B_q sum_(r,s in D_q,r!=s) theta(N-q r)theta(N-q s)
  =sum_q lambda_q b_q^2+o(1). $
 差额非负地从平方和扣除，绝对值至多 $L^2 sqrt(N)/(sigma^2 M)$。]
== 组的极限权重
置 $J(t)=t omega(t)$，$omega$ 是 Buchstab 函数。$J=1$ 于 $[1,2]$，其后 $J'(t)=J(t-1)/(t-1)$。对固定的分段连续有界函数 $h$，
$ B_q=(1+o(1)) X_0/(q u) omega(t), quad
  1/X_0 sum_q B_q h(t) -> integral_1^6 h(t)omega(t) dif t. $
第一式来自粗糙数渐近式。在靠近 $t=1$ 时，$I/q$ 内只有素数符合要求，直接用素数定理即可。第二式用素数分部求和及 $dif u/u^2=-dif t$。故
$ M/X_0 -> C=J(7)-1=2.93021636 dots . $

少数 $q divides N$ 的组权重和为 $o(1)$。最小素因子大于 $sqrt(N/3)$ 的合数只能是两个与 $sqrt N$ 同阶的素数之积，普通计数 $O(N/L^2)$。以 $theta(N-m)$ 加权后，用二维上界筛同时筛 $r$ 与 $N-q r$，得到 $O(sigma N/L^2)$，可忽略。

#ch[02][经典工具 · 分布][任意挑出一批组，仍可用大筛]
设 $E$ 是任意一批 $q$，可依赖 $N$ 和全部命中数。以 $a_m$ 表示 $m=q r$、$q in E$、$r in D_q$ 的指示函数。令 $X_E=sum_(q in E) B_q$。对任何固定 $epsilon,A>0$，有
$ sum_(d<=N^(1/2-epsilon)) max_(gcd(j,d)=1)
  abs(sum_(m equiv j " mod " d) a_m - X_E/phi(d)) ll_(epsilon,A) N/L^A . $ 
这里没有假设 $E$ 中的素数均匀分布。

== 证明
先用总质量中与 $d$ 互素的部分作主项。替回 $X_E$ 的代价至多
$ sum_(d<=sqrt N) 1/phi(d) sum_(p divides d,p>=N^(1/7)) N/p ll N^(6/7) L^2 . $
用特征正交，写模数 $d=f v$，$f>1$ 为本原导子。二进分块 $q asymp Q,r asymp R,f asymp W$，$Q R asymp N$。把与 $v$ 互素的条件分别保留在两个变量里。对 $W>L^B$，用截断 Perron 公式分离乘积区间及 $q<lpr(r)+1/2$。乘积区间端点也移到半整数，取实部 $1/L$、高度 $N^4$，各项截断误差 $O(N^(-3))$，绝对积分仅损失对数幂。

略去固定次对数，$1/phi(f v) ll 1/(phi(v)phi(f))$。两次乘法大筛和柯西给出每块在求和 $v$ 后的上界
$ sqrt((W^2+Q)Q(W^2+R)R)/W
  ll N/W+N/sqrt(min(Q,R))+W sqrt(N). $
因 $min(Q,R) gg N^(1/7)$，取足够大 $B$ 即可。小导子不分离。固定 $q$，把 $r$ 按素因子数展开为有序素数乘积除以阶乘。重复素因子对每个 $q$ 至多造成 $O(R/q)$ 的误差。固定其余因子，最后一个素数在长度上限至少为 $q$ 的范围取值，用 Siegel–Walfisz，删去整除 $v$ 的素数至多损失 $O(L)$ 项。对其余因子按倒数求和，再求导子与 $v$，损失至多固定次对数。

#boxit[*推论。* 对 $m$ 筛 $N-m$，略去整除 $N$ 的筛素数。线性上筛取参数 2，得到 $sum_(q in E) B_q b_q <=4 X_E+o(X_0)$，误差对 $E$ 一致。取 $E={q:b_q>4}$ 即得 $sum lambda_q (b_q-4)_+=o(1)$。]

#ch[03][经典工具 · 改进][一个下界也能降低平方和上界]
记 $c=e^(-gamma)$。再定义 $K(t)=1$ 于 $[1,2]$，之后 $K'(t)=-K(t-1)/(t-1)$。它等于狄克曼函数 $rho(t-1)$。把标准线性筛函数乘以 $c$ 后记为 $bF,bf$。有
$ G=J+K, quad g=J-K, quad bF(s)=G(s)/s, quad bf(s)=g(s)/s quad (s>=1). $
这是由初值和 $G'(s)=bf(s-1)$、$g'(s)=bF(s-1)$ 直接得到的。$bF$ 递减至 $c$，$bf$ 递增至 $c$，$K(s)->0$。当 $0<s<1$ 时继续用 $bF(s)=2/s, bf(s)=0$。

== 对有标记的素因子再筛一次
对每个 $q$，从 $m=N-p$、$p$ 素数、$m in I$、$q divides m$ 出发，筛 $m/q$ 的小素因子。若 $q ∤ N$，主质量为 $abs(I)/phi(q)$，水平可取 $N^(1/2-epsilon)/q$。误差在 $q$ 上相加，用 Bombieri–Vinogradov 控制模数 $q d$，每个模数只有有限个这样的大素因子。筛积为 $(1+o(1))sigma c/log q$，$q$ 处的局部修正为 $1+O(1/q)$。
取 $5<=t<=6$，由第 2 页的 $B_q$ 得
$ ell_(0) (t)=bf((t-1)/2)/omega(t) <= b_q <= bF((t-1)/2)/omega(t)=k_(0) (t). $
此处及以后，这种组界表示上下越界量的 $lambda_q$ 加权和趋零。所有 $b_q=O(1)$，因为可在 $I/q$ 上对 $r,N-q r$ 作二维上界筛，筛到 $N^(1/14)$，且 $B_q gg N/(q L)$。故平方和也可忽略越界量。

这里 $ell_0+k_0<=4$，可用 $omega>=1/2$ 和 $2<=s<=5/2$ 上的显式式子核实。令其余组 $ell_0=0$。利用 $(b-ell_0)(b+ell_0-4)<=0$ 以及第二稿的总量上界 $U_0=2G(7/2)$，得到
#boxit[
 $ C limsup T_N <= 4U_0 - integral_5^6 ell_0 dot (4-ell_0) omega dif t
  =16+integral_5^6 ell_0^2 omega dif t. $
 因 $integral_5^6 ell_0 omega dif t=U_0-4$，得 $limsup T_N <5.48671$。只使用第 3 页的组界时为 $4 U_0/C<5.71486$。]
== 如何得到总量上界
对 $m=N-p$ 直接筛到 $N^(1/7)$，用半水平及线性筛，筛参数趋于 $7/2$。局部筛积为 $(1+o(1))sigma c/log(N^(1/7))$，所以总质量至多 $(2G(7/2)+o(1))sigma X_0$。丢弃素数 $m$ 后可作合数总量的上界。单组估计中 $omega>=1/2$ 可由 $J'=omega(t-1)$ 逐段归纳。

#ch[04][强化估计 · 外部输入][带一个指定素因子的模数]
本页到第 9 页给出一条更强推导。取 $mu_*=25/128$，$0<v<=mu_*$，$d(v)=(1+v)/2$，$b(v)=d(v)-v$。暂让 $v$ 远离零。用 $a_j$ 表示下列两种序列之一，写 $X=sum_j a_j$。

+ *素数序列*　$j=N-m$，$m in I$，权为 $theta(j)$。
+ *乘积序列*　$j=q r$ 如第 3 页，但只选 $11/50<=u<=1/2-delta$ 的任意一批 $q ∤ N$。这里 $delta>0$ 固定且可任意小。

设 $p asymp N^v$ 是不整除 $N$ 的标记素数，$abs(xi_p)<=1$。设 $w_d$ 是水平 $N^(b(v)-eta)$ 的良分解权，即对该水平的任意两因子分拆，它是两个相应长度、有界系数的狄利克雷卷积。$eta>0$ 是任意小的固定余量。记
$ R(k)=sum_(j equiv N " mod " k) a_j - 1/phi(k) sum_(gcd(j,k)=1) a_j. $
#boxit[*本稿需要的结论*　对任意 $A>0$ 和两类序列均有
$ sum_(p,d, gcd(p d,N)=1) xi_p w_d R(p d) ll N/L^A . $]
== 怎样使用 Lichtman 的命题 5.2
原变量拆为 $j=n m'$，二进长度 $U V asymp x asymp N$。短因子有界，符合辅助互素版 Siegel–Walfisz 条件，且最小素因子超过 $x^(1/(log log x)^3)$。另一因子有界。三个模数系数各自有界并支撑在与 $N$ 互素的数上。记 $theta_*=7/32$。该命题要求下列不等式各有固定幂的严格余量，且 $N<x^(1+epsilon)$：
$ Q_1<U, quad U^2 Q_2 Q_3^2<x, quad
  max(N^(theta_*),(U Q_3/Q_2)^(2theta_*)) U Q_1 Q_2^5 Q_3^2 < x^2 . $
取 $N^kappa<=U<=N^(.391)$，把 $w$ 拆到 $Q_1=U N^(-zeta)$ 和 $Q_3=N^(b(v)-eta)/Q_1$，令 $Q_2 asymp N^v$。其中 $0<zeta ll min(eta,kappa)$。不计余量，后三个幂指数分别是
$ 2b(v)+v=1, quad theta_*+1+4v<=2, quad 1+4v+2theta_(*) (b(v)-v)<2. $
减去 $eta$ 后均有余量。$b(v)>=103/256>.391$，分拆可行。各模数段向下分块只会改善条件。真正需要验证的是短因子的选择，见以下两页。

#ch[05][强化估计 · 拆分][保证任意选组不破坏短因子分布]
以下几个小正常数按顺序选取。先固定 $delta,eta$ 和 $v$ 的正下界，再取充分小的 $kappa$，最后取 $zeta$ 和卷积命题的余量。记 $z_0=x^(1/(log log x)^3)$，第一类用 $x=N/2$，乘积序列用 $x=N/3$。短槽与其余变量的长度乘积与 $x$ 同阶。

== 乘积中的合数余因子
若 $r$ 是合数，则它是至多三个不小于 $q$ 的素数之积，最小的一个至多 $N^(.39)$。把它选作 $n$，把 $q$、任意选组的系数以及其余因子都给 $m'$。各素因子按区间分块后，短边只是素数的区间指示函数。这一步容许相同素数。也可直接丢掉含平方的原项，其总数 $ll N^(1-11/50)$，每项被模数权重复计算至多 $N^(o(1))$ 次。

== 两处素数的处理
对第一类序列的 $j$，或第二类中为素数的 $r$，用 $Lambda$ 限制最小素因子 $>z_0$。后者再除以 $log r$。换回素数时，多出的素数幂总数有固定幂节省，包括先对 $q$ 求和的情形。Heath–Brown 恒等式取阶数 3，展开成最多六个变量。每个槽带 $1$、$log$ 或莫比乌斯权，并均限制为 $z_0$ 粗糙。莫比乌斯槽至多 $(2N)^(1/3)$。

只要有一个槽在 $[N^kappa,N^(.391)]$，它就可作短边。其余合并到另一边。对数可归一化。对小导子，粗糙限制与 Siegel–Walfisz 相容。对 $1$ 和 $log$ 用小素数的截断容斥，对莫比乌斯权用 $mu$ 与所有 $z_0$ 光滑数的指示函数卷积。光滑乘数 $>N^(kappa/2)$ 的倒数和，用 Rankin 参数 $1/log z_0$ 得任意对数节省。删掉与辅助模数 $k$ 不互素的项，若 $tau(k)$ 超过任意预定对数幂就用平凡界，否则只需删 $O(log L)$ 个大素数的倍数。大导子用单个剩余类的平凡计数。

== 截断和系数
区间、素因子的次序及 $1/log r$ 可在比值 $1+L^(-B)$ 的小盒上处理。跨边界盒的总量由一维区间长度估计，乘积边界和两素因子相等的边界均为 $O(N L^(-B+O(1))+N^(1-c_1))$，$c_1>0$。大于 $L^B$ 的卷积系数截掉。两种误差都可用柯西和 $sum_(j<=N) tau(j)^k ll_k N L^(O_(k) (1))$ 吸收，因模数计数还有至多 $tau(abs(N-j))^(O(1))$ 的重数。先定所需精度再取 $B$。余下多项式对数个盒可用任意次对数节省。

对盒子截断再具体说明。原始乘积不含任何小于固定幂的素因子，恒等式中的小槽则可能很小。只在总乘积、原有序素因子的边界及 $r$ 的对数权上作窄盒近似，恒等式本身的单变量截点直接保留。对长槽若改用分部求和，其对数权全变差仅损失对数幂。第二类中 $r$ 为素数时 $r>=q$ 由 $q<=sqrt(N/3)$ 自动满足，$1/log r$ 可用原区间内的部分求和处理。

#ch[06][强化估计 · 长变量][把频率与标记素数一起求和]
若没有中等长度槽，所有非小槽都是自由整数槽。第一类至多两个。两个时直接用 Lichtman 命题 3.2，原样保留乘积区间和二进长槽。其小因子乘积 $<=N^(4kappa+o(1))$，总模数 $<=N^(.598)$，严小于该命题允许的 $(x/N^(4kappa))^(2/3-3epsilon)$。只有一个时直接按剩余类计数。小槽和对数因子的处理同原文第 3 节，第一类取该命题的粗糙截点，必要时在分解前统一尺度 $x=N/2$，满足 $x<j<=2x$。

第二类的 $r<=N^(.78)$，至多一个长槽。用至多 $floor((log L)^2)$ 阶容斥展开该槽的粗糙限制，乘数为 $N^(o(1))$。误差由相应阶的素因子组合数控制，平均上界为 $(O(log L))^k/k!$，再用第 6 页的约数矩估计。于是固定 $n=q k'$，$k'<=N^(6kappa)$，只剩一段长约 $Y=N/n$ 的自由变量 $l$。这里 $k'$ 包含小槽和容斥乘数。写 $p asymp P$，$d asymp B$，$D=P B$，只需考虑 $(p d,n N)=1$。

== 长变量的一致估计
把区间边界在 $Y N^(-kappa)$ 的尺度光滑化，边界误差总计节省固定幂。零频率给出长度除以 $p d$，与互素主项之差每项 $O(tau(p d)/phi(p d))$。泊松求和后只须保留 $0<abs(h)<=Z=N^(3kappa) D/Y$。若 $Z<1$，非零频率的总贡献已有幂节省。否则 $n>=N^(.39)$。写 $e(x)=exp(2pi i x)$。用互反式
$ e((h N overline(n))/(p d))=
  e((-h N overline(p d))/n) e((h N)/(n p d)). $
横线指对相应分母取逆。提出 $Y/D$ 后，傅里叶权和最后的光滑相位按 $h,p,d$ 分部求和，代价 $N^(O(kappa))$。剩余矩形和由模 $n$ 的有限傅里叶矩阵控制。

此处要求 $P<=N^(.198)$，因 $Z<=N^(.1+9kappa)$，且 $n>=N^(.39)$，足以保证以下注入性。把 $(h,p)$ 按 $h overline(p) mod n$ 合并。因 $4P Z<n$，碰撞只能有 $h p'=h' p$，其数 $ll P Z L^2$。相同 $p$ 给 $O(P Z)$ 对。不同 $p$ 要求 $p divides h$、$p' divides h'$，也只有 $O(P Z)$ 对。$d$ 按逆元合并的平方范数至多 $O(B(1+B/n))$。傅里叶矩阵带乘子 $N$ 的算子范数为 $sqrt(n gcd(n,N))$，且 $(n,N)<=k'$。故每个 $n$ 的非零频率贡献至多
#boxit[
 $ N^(O(kappa)) Y/D sqrt((n+B) P Z B)
  <= N^(O(kappa)) Y sqrt((n+B)/Y). $
 $n/Y<=N^(-2delta+12kappa)$，$B/Y<=N^(-v/2+6kappa)$，先取 $kappa$ 足够小便节省固定幂。再对 $n$ 求和，完成第 5 页的估计。]
这里的 $N^(O(kappa))$ 可取固定次幂损失。在长变量改为单位尺度后，光滑函数第 $j$ 阶导数的积分为 $O_j(N^(j kappa))$。令 $h$、$p$、$d$ 各除以各自的长度上限，相位的频率参数为 $O(N^(3kappa))$，逐变量各求一次导即可完成矩形分离。

#ch[07][强化估计 · 应用][从分布命题到可变筛水平]
对第 5 页任一序列，筛 $N-j$，省略整除 $N$ 的筛素数。用 $sigma X/L$ 归一化，记筛到 $N^a$ 后的量为 $S(a)$。若 $X$ 很小，则以下不等式先乘回 $X$，统一按 $X_0$（乘积序列）或 $abs(I)$（素数序列）计 $o(1)$ 误差。

== 标记最先被筛掉的素数
对 $p$ 在指数带 $[v,v+Delta)$，先筛满足 $p divides N-j$ 的 $(N-j)/p$。分别以 $N^v$ 和 $N^(v+Delta)$ 代替筛限 $p$ 得到两侧估计。使用公共水平 $N^(b(v+Delta)-eta)$ 的 Iwaniec 良分解余项线性筛，先把整带合并成一条非负序列。故余项权不依赖具体的 $p$，标记素数还可任意选子集。分成对数个二进段使用第 5 页。

把主项中与模数互素的原质量换成全质量，原素因子均大于固定幂，按第 3 页计误差即可。局部主项为 $X/phi(p d)$。以 $X/(phi(p)phi(d))$ 代替时，只对 $p divides d$ 有差异，总误差有幂节省。若需限制 $d$ 无平方因子，在分拆 $d=d_1 d_3$ 后分别限制两因子，再用 $sum_(k divides gcd(d_1,d_3)) mu(k)$。对 $k>L^B$ 用 $k^2 divides d$ 及 $N/(p d)+1$ 按约数矩控制，小 $k$ 可分离。

令筛余量及带宽趋零，取 $s=(1/v-1)/2$。由于 $s>=2.06$，全程可用参数大于 2 的良分解余项筛。最小因子在 $dif v$ 内的质量上下界依次为
$ bf(s) (dif v)/v^2 , quad bF(s) (dif v)/v^2 . $
以上是对固定区间积分的简写。对任意标记子集应在带内保留 $sum 1/phi(p)$，不假定子集有连续密度。

== 从任意小的固定起点积分
对 $0<w<a<=mu_*$，由普通半水平分布及线性筛，$S(w)$ 在 $2g(1/(2w))$ 与 $2G(1/(2w))$ 之间。两端在 $w$ 趋零时均为 $c/w+o(1)$，因为 $g<=c s<=G$ 且 $G-g=2K->0$。扣去 $[w,a)$，令 $w$ 最后趋零，得到
#boxit[
 $ 2g((1/a+1)/2)-c <= S(a) <= 2G((1/a+1)/2)-c $
 两端均容许 $o(1)$。常数 $-c$ 来自 $1/w$ 与 $1/w+1$ 相差的那一项。]

对稀疏选组，上述上下界的严谨表述是用 $X$ 乘各自主项，外加对所有选组统一的加性误差。没有用极小的 $X$ 去除一个只对全序列成立的余项。

#ch[08][强化估计 · 合并][上界降到 4.16885，反例门槛升至 1.71169]
对素数序列在 $a=1/7$ 应用上一页。由 $X ∼ abs(I)$、第 2 页和素数定理，
$ D-o(1)<=F_N+ C sum_q lambda_q b_q <= U+o(1), $
$ D=2g(4)-c=3.83298967 dots, quad U=2G(4)-c=4.02742322 dots . $
对乘积序列用 $a=mu_*$，得 $H=2G(153/50)-c=3.44200171 dots$。由 $theta<=L$，选出 $b_q>H$ 的组，令 $delta$ 最后趋零，第 2 页的极限权重表明右端丢弃区间的贡献趋零。故 $u>=11/50$ 各组有加权意义的 $b_q<=H$。当 $u<=11/50$，经典筛给出 $b_q<=4/((t-1)omega(t))<=22/7<H$，这里用 $omega>=1/2$。

令 $t_*=103/25$。对 $t_*<=t<=6$ 取 $p=q$ 作为第 8 页的标记，选择上越界或下越界的组分别估计，得到更精确的
$ ell(t)=2g(t/2)/J(t) <= b_q <= k(t)=4/J(t), quad ell+k<=H. $
最后一步由 $J(t)>=t/2$ 及 $J(t/2)<=1+log 2$ 得到。其余组令 $ell=0$。于是 $b^2<=H b-ell(H-ell)$ 可在加权和下使用。因 $integral_(t_*)^6 ell omega dif t=U-H$，
#boxit[
 $ limsup T_N <= (H^2 + integral_(t_*)^6 ell(t)^2 omega(t) dif t)/C <4.16885 . $ 
 复算程序用两种精度包围右侧。该上界仍高于 $1.56$ 约 $2.609$。]

== 反例必须付出的代价
对 $y=1.3155$ 及 $P_y=integral_(t_*)^6 (y-k(t))_+^2 omega(t) dif t$，展开 $(b-y)^2$。若 $F_N=0$，或沿某序列 $F_N->0$，则
$ liminf T_N >= (2y D+P_y)/C-y^2 >1.71169. $
更一般地，$F_N >= D-(C(T_N+y^2)-P_y)/(2y)-o(1)$。原目标若达成，用普通柯西即得 $liminf F_N >= D-C sqrt(1.56)>0.17315$。这些渐近结论都没有给出有效的有限起点。

#ch[09][反向检验 · 一][哪一步丢掉了联合分布信息]
只保留上一页用到的分组上下界和总质量时，可以反过来构造恰好逼近上界的连续模型。它说明继续优化最后那条二次不等式的空间很小。

== 把与主项无关的松弛剥离
在 $1<=t<=6$ 上用质量元 $dif nu=omega(t) dif t$。取 $F=0$。在 $t_*<=t<=6$ 上放置 $b(t)=ell(t)$，其质量积分为 $U-H$。在 $1<=t<t_*$ 选质量恰为 1 的区域，把 $b$ 置为 $H$，其余置零。区域可选在 $1<=t<3$，因为
$ integral_1^3 omega(t) dif t >= log 2 + 1/2 >1. $
这一区域满足 $u>=1/4$，故没有撞到小 $u$ 另有的较低上界。于是
$ integral b dif nu=U, quad
 integral b^2 dif nu=H^2+integral_(t_*)^6 ell^2 dif nu . $
这只证明第 9 页那些约束的松弛问题可以取等。没有构造出与所有筛数据同时相容的整数序列。第 11 页会给出更强的整数模型。

== 怎样单独检查第 7 页的影响
如果在长变量分支只按余数类逐个计数，对较大的 $u$ 把第 8 页的水平降为 $min(d(v),1-u)$ 并留固定小余量。对 $u<=103/256$ 无变化。对 $u>103/256$，记 $d=1-u$，$a=min(mu_*,d/3)$。在 $v=2d-1$ 分段积分可得另一上界
$ h(u)=G(d/a)/d+bF(d/(2d-1))-c . $
这是因为从分段点继续到 $a$，扣除的下筛主项为 $(G(d/(2d-1))-G(d/a))/d$。分段点以下仍按第 8 页计算。短槽长度至多 $N^(.391)$，在此区域可改取 $N^(.31)$，因为 $r<=N^(.598)$。此时 $d-a>=1/3$，仍有足够空间。
#boxit[在第 9 页的分子加入
$ integral_(103/256)^(1/2) (h(u)(h(u)-H)_+)/(u(1-u)) dif u $
便得到较弱的 $4.28315$ 上界。这里 $t<2$，组权重恰为 $dif u/(u(1-u))$。]
#ch[10][反向检验 · 二][接近全水平的整除信息，究竟值多少]
把 $theta(N-m)$ 换成任意非负权 $a(m)<=L^B$，$B$ 固定。$F_N,A_q,b_q,T_N$ 同步替换。设对每个 $epsilon,A>0$ 都有
$ sum_(d<=N^(1-epsilon)) abs(sum_(m in I, d divides m) a(m) -
  (bold(1)_(gcd(d,N)=1) abs(I))/phi(d)) ll_(epsilon,A) N/L^A . $ 
称这一假设为 $(E)$。它只规定零剩余类的总和，未假定真素数已满足它。以下常数在此权重类中是尖锐的。

== 用上界把所有组同时卡住
令 $r_(0) (t)=K(t)/J(t)$，$b_±=1 plus.minus r_0$。对每个 $q$ 筛 $m/q$，余下水平 $N^(1-epsilon)/q$，筛参数趋于 $t$。第 4 页的推导给出
$ b_-(t)<= b_q <= b_+(t) $
两侧越界在 $lambda$ 加权平方和下趋零。为说明从一次误差到二次误差的转换，先做固定截断。在 $3/4$ 水平筛 $m/q$，参数至少 $1/2$，上界为固定常数加一个余项。由 $(E)$ 及模数重数，余项加权一范数为任意对数负幂，且 $b_q ll L^B$。故超出固定截断的平方可忽略。再令 $epsilon$ 趋零。边缘组 $q>sqrt(N/3)$ 也用 $3/4$ 水平、筛至 $N^(1/3)$，逐 $q$ 的主项 $ll sigma X_0/q$，总贡献 $o(sigma X_0)$。

对 $m$ 本身筛到 $N^(1/7)$，总质量在 $g(7)$ 与 $G(7)$ 之间。恰有
$ integral_1^6 b_+ omega dif t=g(7), quad integral_1^6 b_- omega dif t=G(7)-2. $
前一式由 $g'(t+1)=G(t)/t$ 和 $g(2)=0$ 得出。故 $F_N->0$ 强迫所有组在加权平方意义上逼近 $b_+$。对全体权重，
#boxit[
 $ T_N<= T_+ +o(1), quad T_+ =1+(2(1-K(7))+P)/C, quad
 P=integral_1^6 (K(t)^2)/(t J(t)) dif t . $
 更精确地，$F_N>=(C/4)(T_+ - T_N)-o(1)$，因为 $0<=b_q<=b_+<=2$ 时平方差至多为一次差的四倍。]

#ch[11][反向检验 · 三][达到上界的整数模型]
令 $lambda(m)=(-1)^(Omega(m))$ 为刘维尔函数，$Omega$ 按重数计数。与分组权重 $lambda_q$ 的下标记号区分。取
$ w_(N) (m)=bold(1)_(gcd(m,N)=1) product_(p divides m,p ∤ N) (p-1)/(p-2),
 quad a^(±) (m)=sigma w_(N) (m)(1 plus.minus lambda(m)). $
这两组权非负且只增长到对数幂。对素数 $m in I$，正号权恒为零。负号权除至多一个例外外为 $(2+o(1))sigma$，故相应的 $F_N$ 趋于 2。

== 两组都满足上一页的强假设
取无平方因子支撑的乘法函数 $alpha$，若 $p divides N$ 则 $alpha(p)=-1$，否则 $alpha(p)=1/(p-2)$。当 $(d,N)=1$ 时
$ w_(N) (d k)=w_(N) (d) sum_(b divides k,(b,d)=1) alpha(b), quad
 sigma w_(N) (d) product_(p ∤ d)(1+alpha(p)/p)=d/phi(d). $
置 $Y=N/d>=N^epsilon$。欧拉乘积给出 $sum abs(alpha(b))/b ll (log L)^(O(1))$ 和 $sum abs(alpha(b))/sqrt(b) <=N^(o(1))$，第二式可用 $sum_(p divides N) 1/sqrt(p)=o(L)$。于是 $b>sqrt(Y)$ 的计数和主项尾部均 $ll Y^(3/4) N^(o(1))$。

对 $b<=sqrt(Y)$，普通部分按区间长计数，带符号部分用完全乘法性和 $sum_(n<=x) lambda(n) ll_A x/(log x)^A$。后式由 $lambda(n)=sum_(k^2 divides n) mu(n/k^2)$ 及经典莫比乌斯和界推出。故每个 $d$ 的误差 $ll_(A,epsilon) Y/L^A$，求和仍有任意对数节省。不互素时两边都为零。

== 不必另外猜测带符号粗糙数的分布
正号权满足第 11 页的取等条件。负号权因 $F_N->2$ 及总质量上界，强迫分组趋于 $b_-$。两种极限分别为
#boxit[
 $ T_+ approx 1.971002, quad T_- = 1-(2(1-K(7))-P)/C approx 0.605942 . $
 因而只用 $(E)$、非负性及对数幂大小限制，不能推出 $T_N<=1.56+o(1)$。该模型没有满足反射数必须真为素数的支撑条件，亦未声称模拟所有非零剩余类。]
两组模型还可检验第 20 页的带符号条件。它们都满足 $(E)$，所以第 20 页对无符号项的推导可直接在该假设下进行，得到 $B_N>=D_a-R-o(1)>0.939-o(1)$。正号模型在其支撑上 $lambda(m)=1$，负号模型则恒为 $-1$。新条件确实能分辨这一对输入。

#ch[12][真素数 · 频率分解][把未知量写成次弧上的一个向量]
回到真素数。令 $X<N<=2X$，$L_X=log X$，$P=L_X^k$，$k$ 为固定大整数。对每组置 $Y=X/q$，先限于
$ X^(1/7)<=q<=sqrt(X)/L_X^B, quad q ∤ N . $
其中 $B=B(k)$ 足够大。截去右端的组权总量 $O_(B) (log L_X/L_X)$，由第 2 页和素数分部求和可得。因 $b_q ll 1$，对一、二阶矩均可忽略。仍只计入原定义中的 $q$。

写 $N=q l+b$，$1<=b<q$。在圆周 $bb(R)/bb(Z)$ 上展开。记 $J_0=I/q$，$e(x)=exp(2pi i x)$，
$ S_(q b)(alpha)=sum_(1<=j<=3Y) theta(q j+b) e(j alpha), quad
 R_(q,J_0)(alpha)=sum_(r in J_0,lpr(r)>=q) e(r alpha). $
由正交性，$A_q=integral_0^1 S_(q b) R_(q,J_0) e(-l alpha) dif alpha$。取主弧为各既约 $a/d$、$d<=P$ 的半径 $P/Y$ 邻域之并，记 $MM_q$，余集为 $mm_q$。这些邻域在大 $X$ 时互不相交。定义实数
#boxit[
 $ z_q=1/(sigma B_q) integral_(mm_q) S_(q b)(alpha) R_(q,J_0)(alpha) e(-l alpha) dif alpha . $
 对截去的组令 $z_q=0$。次弧关于取负不变，故积分为实数。向量内积为 $⟨ x,y ⟩_lambda=sum_q lambda_q x_q y_q$。]
== 主弧的逐点结论
令 $bold(1)$ 为常数向量。下页证明
$ lim_(k->infinity) limsup_(X->infinity) max_(X<N<=2X,2 divides N)
 norm(bold(b)-bold(1)-bold(z))_lambda =0. $
这比只写形式上的主项更强，允许先固定一个很大的 $k$，且对每个 $N$ 同时有效。因而在相同的迭代极限下，
$ T_N=1+2 ⟨ bold(1),bold(z) ⟩_lambda +norm(bold(z))_lambda^2+o(1). $
第 15 页对绝大多数偶数控制这个向量，第 16 页指出要把结论提升到每个偶数还缺什么。

#ch[13][真素数 · 主弧][为什么主项对每个偶数都可控]
记 $W(beta)=sum_(1<=j<=3Y)e(j beta)$，$abs(beta)<=P/Y$，$d<=P$。对充分大的 $X$ 有 $q>d$，记 $bar(q)$ 为模 $d$ 的逆元，$d=1$ 时相位按 1 计。把两边分别按剩余类展开，
$ S_(q b)(a/d+beta) =
 q/phi(q) mu(d)/phi(d) e(-a b bar(q)/d) W(beta)+E_1, $
$ R_(q,J_0)(a/d+beta)=mu(d)/phi(d) R_(q,J_0)(beta)+E_2. $
第一式的相位来自变量代换 $j mapsto q j+b$。第二式由粗糙数的 Siegel–Walfisz 估计得到，因为 $r$ 与 $d$ 互素。以 $c_(d) (N)$ 表示 Ramanujan 和，乘上 $e(-l a/d)$ 后对 $a$ 求和，出现 $c_(d) (N bar(q))=c_(d) (N)$。

== 误差怎样汇总
对固定 $k$ 及任意所需的 $A$，取 $B$ 充分大。第 3 页的小导子论证和分部求和给出 $max abs(E_2) ll Y/L_X^A$，对 和 $J_0$ 同量级的任意子区间也一致。另有
$ sum_q max_(b,d,a,beta) abs(E_1) ll X/L_X^A. $
这是对 $q d$ 用 Bombieri–Vinogradov 的最大区间形式，取最大值时可先对 $d<=P$ 求和，分部求和只损失 $O(1+P)$，非互素类的素数和离散端点贡献均可吸收。总弧长 $O(P^3/Y)$，两原和至多 $O(Y L_X)$。由 $lambda_q ll 1/q$ 及 $B_q gg Y/L_X$，这些误差除以 $sigma B_q$ 后的加权一、二次矩对任意预定对数幂均可做小。

把 $W R e(-l beta)$ 的积分扩到整圆，得 $B_q$。由几何级数和 Parseval，截尾至多 $O(sqrt(Y B_q/P))$。故主项除以 $sigma B_q$ 后得到
$ q/(phi(q)sigma) sum_(d<=P) (mu(d)^2 c_(d) (N))/phi(d)^2. $
全级数等于 $sigma$。绝对和 $ll sigma$，插入 $log d$ 后 $ll sigma log L_X$。这是因为 $p ∤ N$ 的增量绝对收敛，另有 $sum_(p divides N) (log p)/p ll log L_X$，在 $p=L_X$ 处分割即可。故相对尾部为 $O(1/k)$。这给出上一页的迭代极限。

#ch[14][真素数 · 次弧][对几乎所有偶数，二阶矩趋近 1]
#boxit[
 对任意固定 $A>0$，在 $X<N<=2X$ 的偶数中，除去 $O_(A) (X/(log X)^A)$ 个例外，均有
 $ T_N=1+O_(A) ((log log X)/(log X)). $
 因而目标 $1.56$ 对几乎所有偶数成立。没有排除无限多个稀疏例外。]
== 次弧上的粗糙数和
在 $J_0$ 的量级内任取子区间 $J_1$。对每个 $H_1>0$，先取 $k$ 足够大，则
$ sup_(alpha in mm_q) abs(R_(q,J_1)(alpha)) ll Y/L_X^(H_1). $
用狄利克雷逼近取 $abs(alpha-a/d)<=1/d^2$、$P<d<=Y/P$，取整可将端点放宽一倍。单素数项用 Vaughan 界再分部求和。多素因子仍用有序乘积。分为两个变量 $s asymp S,r asymp R$，$S R asymp Y$，两者均 $gg X^(1/7)$。一次柯西后，两个 $r$ 所允许的 $s$ 的交集仍为区间，故平方至多为固定对数幂乘以
$ S R (S+sum_(1<=h<=2R) min(S,1/norm(h alpha))) ll
  L_X Y^2 (1/S+1/R+1/d+d/Y). $
这里 $norm(x)$ 是到最近整数的距离，末式按每段至多 $d/2$ 个相邻整数分块，用模 1 间距至少 $1/(2d)$。重复因子的幂节省同前。

== 平方和与移动区间
先把 $N$ 分成 $O(L_X^Z)$ 段，每段用固定端点定义 $J_1$，其中 $Z$ 先取充分大。对固定段及 $q$，把 $l$ 延到全体整数，小弧积分的平方和由 Parseval 控制。连同 $b$ 求和时，$sum_b integral abs(S_(q b))^2 ll X L_X^2$。除以各自的 $(sigma B_q)^2$，按 $1/q$ 求和，再求各段，得到
$ sum_N sum_q lambda_q abs(z_(q,"固定"))^2 ll X L_X^(Z+4-2H_1). $
移动端点对完整计数的归一化变化是 $O(L_X^(2-Z))$。主弧由第 14 页一致估计，主项只随区间计数改变，故可转回移动端点。截断级数的相对尾部在 $N$ 上平均为 $O(P^(-1/2))$，因为 $abs(c_(d) (N))<=(d,N)$，平均至多 $2tau(d)$。依次选 $Z,H_1,k,B$，用马尔可夫不等式，保留组的加权平方误差可小于任意预定对数负幂。加回右端丢弃组便得结论。
#ch[15][数学新工具 · 对接检验][平方量能看见什么，漏掉什么]
查阅 OpenAI 公开的两组预印本后，分别尝试用平方能量与共享指标来组织这个问题。下面的恒等式来自本稿的线性代数计算。两篇预印本均未在这里作为素数分布定理使用。

== 由平方和转向带符号的投影
Synthetic arithmetic cohomology I 的双轴公式中出现 Artin 零点上重数的平方和；在宽度消失的情形，它对应一阶上同调的长度。这里的对象却是由 $N-q r$ 平移产生的次弧系数。缺少把该系数实现为那类除子并控制其长度的比较定理。

本稿作一个可检验的替代计算。令 $m_z=⟨bold(1),bold(z)⟩_lambda$，$E_z=norm(bold(z))_lambda^2$。极限顺序同第 13 页。三个不同的检验为
#mtbl(columns:(1.3fr,1.55fr,2.05fr),
  [*检验*],[*所需数值*],[*可推出的结论*],
  [只控能量],[$E_z<=0.062$],[柯西给出 $T_N<1.56+o(1)$。],
  [保留符号],[$2m_z+E_z<=0.56$],[与原上极限目标等价。],
  [只控投影],[$m_z<=0.30$],[第 9 页给 $liminf F_N>0.023$。])
若有反例序列，第 9 页同一平方展开给出 $liminf E_z>= (2(y-1)D+P_y)/C-y^2+1>0.09550$，其平均投影至少为 $D/C-1>0.308$。这里把 $liminf$ 理解为先沿该序列、再令 $k$ 趋于无穷。

== 共享指标的张量检验
Arithmetic tensor geometry 给特定对角张量的近似构造成本下界，含实范数和二进整除两种误差。这里共享的是组号 $q$。令 $P$ 为从候选坐标取组平均的线性映射，则 $T_N$ 的主部为 $norm(P a/sigma)_lambda^2$。把第 12 页的两组输入中心化到 $sigma w_N$，残差分别是 $v$ 和 $-v$。二阶张量完全相同，
$ v ⊗ v=(-v) ⊗ (-v), $
但未中心化的两个极限相差 $4(1-K(7))/C>1.365$。因此仅识别中心化二阶张量、再配上整除主项，仍无法辨别这一对模型。必须再控制与基准向量的交叉项，或独立证明能量本身足够小。

#block(width:100%,height:103pt,above:1em,below:.3em)[
  #set text(font:sans,size:8pt,fill:grey)
  #place(dx:18pt,dy:82pt,line(length:396pt,stroke:0.5pt+linecol))
  #place(dx:4pt,dy:79pt)[0]
  #place(dx:18pt,dy:45pt,line(length:396pt,stroke:0.5pt+linecol))
  #place(dx:4pt,dy:42pt)[1]
  #place(dx:18pt,dy:8pt,line(length:396pt,stroke:0.5pt+linecol))
  #place(dx:4pt,dy:5pt)[2]
  #place(dx:15.0pt,dy:91pt)[1]
  #place(dx:94.2pt,dy:91pt)[2]
  #place(dx:173.4pt,dy:91pt)[3]
  #place(dx:252.6pt,dy:91pt)[4]
  #place(dx:331.8pt,dy:91pt)[5]
  #place(dx:411.0pt,dy:91pt)[6]
  #place(curve(fill:none,stroke:(paint:teal,thickness:1.45pt), curve.move((18.00pt, 8.000pt)), curve.line((21.96pt, 8.000pt)), curve.line((25.92pt, 8.000pt)), curve.line((29.88pt, 8.000pt)), curve.line((33.84pt, 8.000pt)), curve.line((37.80pt, 8.000pt)), curve.line((41.76pt, 8.000pt)), curve.line((45.72pt, 8.000pt)), curve.line((49.68pt, 8.000pt)), curve.line((53.64pt, 8.000pt)), curve.line((57.60pt, 8.000pt)), curve.line((61.56pt, 8.000pt)), curve.line((65.52pt, 8.000pt)), curve.line((69.48pt, 8.000pt)), curve.line((73.44pt, 8.000pt)), curve.line((77.40pt, 8.000pt)), curve.line((81.36pt, 8.000pt)), curve.line((85.32pt, 8.000pt)), curve.line((89.28pt, 8.000pt)), curve.line((93.24pt, 8.000pt)), curve.line((97.20pt, 8.000pt)), curve.line((101.16pt, 11.443pt)), curve.line((105.12pt, 14.439pt)), curve.line((109.08pt, 17.074pt)), curve.line((113.04pt, 19.411pt)), curve.line((117.00pt, 21.500pt)), curve.line((120.96pt, 23.380pt)), curve.line((124.92pt, 25.082pt)), curve.line((128.88pt, 26.630pt)), curve.line((132.84pt, 28.047pt)), curve.line((136.80pt, 29.348pt)), curve.line((140.76pt, 30.549pt)), curve.line((144.72pt, 31.660pt)), curve.line((148.68pt, 32.692pt)), curve.line((152.64pt, 33.654pt)), curve.line((156.60pt, 34.552pt)), curve.line((160.56pt, 35.394pt)), curve.line((164.52pt, 36.185pt)), curve.line((168.48pt, 36.929pt)), curve.line((172.44pt, 37.631pt)), curve.line((176.40pt, 38.294pt)), curve.line((180.36pt, 38.912pt)), curve.line((184.32pt, 39.476pt)), curve.line((188.28pt, 39.992pt)), curve.line((192.24pt, 40.464pt)), curve.line((196.20pt, 40.894pt)), curve.line((200.16pt, 41.287pt)), curve.line((204.12pt, 41.646pt)), curve.line((208.08pt, 41.973pt)), curve.line((212.04pt, 42.272pt)), curve.line((216.00pt, 42.544pt)), curve.line((219.96pt, 42.791pt)), curve.line((223.92pt, 43.016pt)), curve.line((227.88pt, 43.221pt)), curve.line((231.84pt, 43.406pt)), curve.line((235.80pt, 43.574pt)), curve.line((239.76pt, 43.727pt)), curve.line((243.72pt, 43.864pt)), curve.line((247.68pt, 43.988pt)), curve.line((251.64pt, 44.099pt)), curve.line((255.60pt, 44.199pt)), curve.line((259.56pt, 44.288pt)), curve.line((263.52pt, 44.368pt)), curve.line((267.48pt, 44.439pt)), curve.line((271.44pt, 44.503pt)), curve.line((275.40pt, 44.559pt)), curve.line((279.36pt, 44.610pt)), curve.line((283.32pt, 44.655pt)), curve.line((287.28pt, 44.695pt)), curve.line((291.24pt, 44.731pt)), curve.line((295.20pt, 44.762pt)), curve.line((299.16pt, 44.791pt)), curve.line((303.12pt, 44.816pt)), curve.line((307.08pt, 44.838pt)), curve.line((311.04pt, 44.857pt)), curve.line((315.00pt, 44.875pt)), curve.line((318.96pt, 44.890pt)), curve.line((322.92pt, 44.904pt)), curve.line((326.88pt, 44.916pt)), curve.line((330.84pt, 44.926pt)), curve.line((334.80pt, 44.935pt)), curve.line((338.76pt, 44.943pt)), curve.line((342.72pt, 44.951pt)), curve.line((346.68pt, 44.957pt)), curve.line((350.64pt, 44.962pt)), curve.line((354.60pt, 44.967pt)), curve.line((358.56pt, 44.971pt)), curve.line((362.52pt, 44.975pt)), curve.line((366.48pt, 44.978pt)), curve.line((370.44pt, 44.981pt)), curve.line((374.40pt, 44.984pt)), curve.line((378.36pt, 44.986pt)), curve.line((382.32pt, 44.988pt)), curve.line((386.28pt, 44.989pt)), curve.line((390.24pt, 44.991pt)), curve.line((394.20pt, 44.992pt)), curve.line((398.16pt, 44.993pt)), curve.line((402.12pt, 44.994pt)), curve.line((406.08pt, 44.995pt)), curve.line((410.04pt, 44.995pt)), curve.line((414.00pt, 44.996pt))))
  #place(curve(fill:none,stroke:(paint:warm,thickness:1.45pt), curve.move((18.00pt, 82.000pt)), curve.line((21.96pt, 82.000pt)), curve.line((25.92pt, 82.000pt)), curve.line((29.88pt, 82.000pt)), curve.line((33.84pt, 82.000pt)), curve.line((37.80pt, 82.000pt)), curve.line((41.76pt, 82.000pt)), curve.line((45.72pt, 82.000pt)), curve.line((49.68pt, 82.000pt)), curve.line((53.64pt, 82.000pt)), curve.line((57.60pt, 82.000pt)), curve.line((61.56pt, 82.000pt)), curve.line((65.52pt, 82.000pt)), curve.line((69.48pt, 82.000pt)), curve.line((73.44pt, 82.000pt)), curve.line((77.40pt, 82.000pt)), curve.line((81.36pt, 82.000pt)), curve.line((85.32pt, 82.000pt)), curve.line((89.28pt, 82.000pt)), curve.line((93.24pt, 82.000pt)), curve.line((97.20pt, 82.000pt)), curve.line((101.16pt, 78.557pt)), curve.line((105.12pt, 75.561pt)), curve.line((109.08pt, 72.926pt)), curve.line((113.04pt, 70.589pt)), curve.line((117.00pt, 68.500pt)), curve.line((120.96pt, 66.620pt)), curve.line((124.92pt, 64.918pt)), curve.line((128.88pt, 63.370pt)), curve.line((132.84pt, 61.953pt)), curve.line((136.80pt, 60.652pt)), curve.line((140.76pt, 59.451pt)), curve.line((144.72pt, 58.340pt)), curve.line((148.68pt, 57.308pt)), curve.line((152.64pt, 56.346pt)), curve.line((156.60pt, 55.448pt)), curve.line((160.56pt, 54.606pt)), curve.line((164.52pt, 53.815pt)), curve.line((168.48pt, 53.071pt)), curve.line((172.44pt, 52.369pt)), curve.line((176.40pt, 51.706pt)), curve.line((180.36pt, 51.088pt)), curve.line((184.32pt, 50.524pt)), curve.line((188.28pt, 50.008pt)), curve.line((192.24pt, 49.536pt)), curve.line((196.20pt, 49.106pt)), curve.line((200.16pt, 48.713pt)), curve.line((204.12pt, 48.354pt)), curve.line((208.08pt, 48.027pt)), curve.line((212.04pt, 47.728pt)), curve.line((216.00pt, 47.456pt)), curve.line((219.96pt, 47.209pt)), curve.line((223.92pt, 46.984pt)), curve.line((227.88pt, 46.779pt)), curve.line((231.84pt, 46.594pt)), curve.line((235.80pt, 46.426pt)), curve.line((239.76pt, 46.273pt)), curve.line((243.72pt, 46.136pt)), curve.line((247.68pt, 46.012pt)), curve.line((251.64pt, 45.901pt)), curve.line((255.60pt, 45.801pt)), curve.line((259.56pt, 45.712pt)), curve.line((263.52pt, 45.632pt)), curve.line((267.48pt, 45.561pt)), curve.line((271.44pt, 45.497pt)), curve.line((275.40pt, 45.441pt)), curve.line((279.36pt, 45.390pt)), curve.line((283.32pt, 45.345pt)), curve.line((287.28pt, 45.305pt)), curve.line((291.24pt, 45.269pt)), curve.line((295.20pt, 45.238pt)), curve.line((299.16pt, 45.209pt)), curve.line((303.12pt, 45.184pt)), curve.line((307.08pt, 45.162pt)), curve.line((311.04pt, 45.143pt)), curve.line((315.00pt, 45.125pt)), curve.line((318.96pt, 45.110pt)), curve.line((322.92pt, 45.096pt)), curve.line((326.88pt, 45.084pt)), curve.line((330.84pt, 45.074pt)), curve.line((334.80pt, 45.065pt)), curve.line((338.76pt, 45.057pt)), curve.line((342.72pt, 45.049pt)), curve.line((346.68pt, 45.043pt)), curve.line((350.64pt, 45.038pt)), curve.line((354.60pt, 45.033pt)), curve.line((358.56pt, 45.029pt)), curve.line((362.52pt, 45.025pt)), curve.line((366.48pt, 45.022pt)), curve.line((370.44pt, 45.019pt)), curve.line((374.40pt, 45.016pt)), curve.line((378.36pt, 45.014pt)), curve.line((382.32pt, 45.012pt)), curve.line((386.28pt, 45.011pt)), curve.line((390.24pt, 45.009pt)), curve.line((394.20pt, 45.008pt)), curve.line((398.16pt, 45.007pt)), curve.line((402.12pt, 45.006pt)), curve.line((406.08pt, 45.005pt)), curve.line((410.04pt, 45.005pt)), curve.line((414.00pt, 45.004pt))))
  #place(dx:43pt,dy:13pt)[#text(fill:teal,weight:670)[$b_+$]]
  #place(dx:43pt,dy:69pt)[#text(fill:warm,weight:670)[$b_-$]]
  #place(dx:430pt,dy:91pt)[$t$]
]
#tiny[两组模型的极限组均值 $1 plus.minus K(t)/J(t)$。$1<=t<=2$ 时余因子全是素数，两条曲线相差 2。]

#ch[16][数值审计][哪些数字可以用纯整数复算]
#mono[verify_nextstep.py] 只依赖 Python 标准库。运行 #mono[python verify_nextstep.py]，需要加密网格时在末尾加 #mono[128000]。默认每单位 64000 格。下表把两次复算结果向外放宽。所列区间包围的是解析表达式的值。

#mtbl(columns:(2.05fr,1fr,1fr),
 [*量*],[*下端*],[*上端*],
 [$C$],[2.93021636],[2.93021637],
 [$D$],[3.83298966],[3.83298968],
 [$H$],[3.44200171],[3.44200172],
 [第 4 页的右侧除以 $C$],[5.486704],[5.486708],
 [第 9 页的右侧],[4.168841],[4.168849],
 [第 9 页的反例下限表达式],[1.7116914],[1.7116916],
 [$T_+$],[1.970999],[1.971005],
 [$T_-$],[0.605939],[0.605945])
== 误差账本
$J,K$ 在每个开单位段上满足 $abs(J'),abs(K')<=1$，$abs(J″),abs(K″)<=2$，且 $0<=K<=1<=J<=t$。因此 $J(t)/t$ 和 $K(t)/t$ 二阶导数的绝对值至多为 6。每小格的梯形余项至多为步长立方的一半。程序按单位段递推，使用 $10^(16)$ 倍定点整数，两端分别向外舍入。$c$ 用 $g(11)/11<=c<=G(11)/11$ 包围。

其余积分使用每格端点和函数单调性分别包围各因子，不假设整个被积函数单调。例如第 9 页的校正积分是
$ integral_(103/25)^6 (4 g(t/2)^2)/(t J(t)) dif t. $
分子用两端的 $g$ 值，分母反向选端点。小数显示按最近值舍入，断言使用整数端点。另一条第 10 页的积分也在程序中，便于隔离第 7 页的证明风险。

#boxit(alert:true)[*证书范围。* 数值程序不检验素数分布或渐近误差，更没有逐个检查无穷多个偶数。即使全部通过，也不构成对筛法推导的机器形式化验证。]

#ch[17][来源与复核][原始输入、适用条件和仍缺的估计]
== 分布与筛法
+ Jared Duker Lichtman，#citeurl("https://arxiv.org/pdf/2309.08522")[Primes in arithmetic progressions to large moduli, and Goldbach beyond the square-root barrier]。本稿使用命题 5.2 的三模数卷积界及命题 3.2 的双长变量界，拆分思路参照其第 3、5 节。只用允许随尺度增长的剩余类版本。论文给出的 Goldbach 上界本身不能直接当作 $T_N$ 的界。
+ H. Iwaniec 的良分解余项线性筛，参见 Friedlander 与 Iwaniec，#emph[Opera de Cribro]，定理 12.19、12.20，以及 #citeurl("https://www.utupub.fi/server/api/core/bitstreams/f503d109-dd79-47c9-b71d-c4f15fe9c4fd/content#page=30")[Matomäki 与 Shao 的附录 A，引理 A.1]。本稿用此版本时，筛参数严格大于 2。
+ 经典输入还包括素数定理、Buchstab 粗糙数定理、Siegel–Walfisz、Bombieri–Vinogradov、乘法大筛、Heath–Brown 恒等式与 Vaughan 素数三角和估计。后者所用形状为 $O((Y/sqrt(d)+Y^(4/5)+sqrt(Y d)) log^4 Y)$，可对照 #citeurl("https://www.mathematik.uni-rostock.de/storages/uni-rostock/Alle_MNF/Mathematik/Struktur/Lehrstuehle/Algebra/papers/Goldbach.Linnik.pdf#page=26")[相关次弧估计]。

== 用户指定的两个方向
+ OpenAI，#citeurl("https://github.com/openai/math/tree/main/preprints/Synthetic-arithmetic-cohomology-I-Construction-and-Riemann-Roch-December-25-2026")[Synthetic arithmetic cohomology I. Construction and Riemann–Roch]。题名中的 cohomology 为“上同调”。本稿检查双轴能量公式能否提供需要的次弧范数界。
+ OpenAI，#citeurl("https://github.com/openai/math/blob/main/preprints/Arithmetic-tensor-geometry-December-11-2026/README.md")[Arithmetic tensor geometry]。本稿检验了对角共享指标与二阶张量，未建立其近似构造成本和素数命中率的定量联系。

== 复核优先级
先查第 5 页所引的卷积估计及其假设，再查第 6 页变量截断和第 7 页的倒数相位。跳过这些页仍可独立检验经典界、极限模型及几乎处处结果。最后需要逐点排除第 16 页描述的大幅正偏差。即使将来得到渐近正下界，也还要给出有效起点并衔接有限验证，才能证明所有偶数的命题。
== 这三层证据如何区分
原始文献提供分布命题，本文从中推导新的组界。新推导的学术优先权没有查定。第 19 至 23 页属于同一草稿的后续推导，引用前文的命题时保留相同的依赖。所有“逐点”均指不平均偶数 $N$，仍允许在该偶数内部对素因子 $q$ 求和。

#ch[18][补篇 · 再分一次模数][把上界再降到 4.16440]
这一补篇有两个目的。第一，把最先筛掉的素因子再向右推一小段。第二，给下一页的带符号判据准备更长的标记区间。以下仍使用第 5 页的命题，保留所有严格余量。

== 越过原来最紧的条件
当 $mu_*<=v<=1/4$，改用 $b(v)=57/64-5v/2$，$d(v)=v+b(v)$。对 $v<=19/96$，$b(v)>=19/48>.391$。第 5 页的分拆继续适用。后三个幂指数分别不超过 1、2、2，其中第二个等于 $theta_*+2 b(v)+5v=2$，减去水平余量即可。第 7 页的长变量证明也仍适用。

对第一类序列，还要处理 $19/96<v<=1/4$。令 $w=log U/L$ 为短槽指数。若 $w<=b(v)-eta$，沿用原分拆。否则把标记素数放进第一模数因子。因 $b(v)-v>=1/64$，可把良分解权的第一段取为长度 $U N^(-v-zeta)$，与标记素数卷积，另外一段作为第二个模数因子，第三个为 1。第一段卷积重数有界，因为每个数只有有界个这么大的素因子。略去余量时后三个指数变成
$ w+d(v), quad theta_*+5d(v)-3w, quad
  5d(v)-3w+2theta_(*) (2w-d(v)). $
第一项小于 1。后两项随 $w$ 递减，在 $w=b(v)$ 处分别等于 2 和 $2-theta_*+2theta_(*) (b(v)-v)<2$。实际 $w$ 可小 $eta$，但水平减去 $eta$ 给第二项带来 $5eta$ 的节省，足够抵消 $3eta+4zeta$。

== 逐点上界的增益
置 $a_*=19/96$，$s=b(v)/v$。在 $[mu_*,a_*]$ 上，$2<=s<=2.06$，故可在两类序列上继续扣去
$ Delta H=integral_(mu_*)^(a_*) g(s)/(v b(v)) dif v, quad H_*=H-Delta H . $
新组的下界 $ell=bf(s)/omega(1/v-1)$ 至多 0.12，上界至多 2。原区间也仍有 $ell+k<=H_*$。第 9 页的平方不等式因此改进为
#boxit[
 $ limsup T_N <= (H_*^2+integral_(t_*)^6 ell(t)^2 omega(t) dif t + 0.12 Delta H)/C <4.16440 . $
 积分仍取旧区间。新增下界平方的积分用 $0.12 Delta H$ 包住。原始 $T_N$ 和 $1.56$ 均未改动。]

#ch[19][补篇 · 换一个目标][只要求一个带符号的平均不太大]
这里改走一条直接给出 $F_N$ 下界的路，无需先证明 $T_N<=1.56$。设 $a=0.115$，$b=0.357$，$P^(-) (m)=lpr(m)$。只对 $m in I$ 赋权
$ W(m)=bold(1)_(P^(-) (m)>=N^a)
  (1-1/2 sum_(N^a<=p<N^b) nu_(p) (m)), quad
  cal(L)_N=1/(sigma X_0) sum_(m in I) theta(N-m) lambda(m) W(m). $
这里 $nu_(p) (m)$ 为 $p$ 在 $m$ 中的重数，$lambda(m)=(-1)^(Omega(m))$。命中素数 $m$ 时 $W(m)=1$，$lambda(m)=-1$。下面先估计不带 $lambda$ 的部分。

== 无符号部分
记 $B_N$ 为上式去掉 $lambda(m)$ 后的量。第 8 页给出粗糙数总量下界 $D_a=2g((1/a+1)/2)-c$。对每个被标记的 $p$ 筛 $(N-j)/p$ 到 $N^a$，用上筛。剩余水平指数为
$ b_(0) (v)=cases((1-v)/2 quad & v<=25/128, 57/64-5v/2 quad & 25/128<v<=1/4, 1/2-v quad & 1/4<v<=b). $
前两段使用第 5、19 页，参数 $(b_(0) (v))/a>2$。末段只用普通 Bombieri–Vinogradov 和线性筛，允许参数低于 2。筛法先按不同素因子各计一次。重数额外部分来自 $p^2 divides m$，合计至多 $O(N^(1-a) L)$，可忽略。因此
$ B_N>=D_a-R-o(1), quad R=1/2 integral_a^b G((b_(0) (v))/a)/(v b_(0) (v)) dif v . $

== 哪些奇数重数的合数还会造成损失
以下按重数计，即使含有平方也成立。$B_N-cal(L)_N$ 给每个奇数重数的 $m$ 两倍权。五个及以上素因子的合数至少有三个小于 $N^b$，故权非正。三素因子中，因 $3b>1$，至少一个小于 $N^b$。仅当恰有一个时 $2W=1$。记这些三素因子数的归一化命中量为 $Q_N$。于是
#boxit[
 $ 2F_N >= B_N-cal(L)_N-Q_N . $
 负权的方向很重要。丢弃奇数重数合数的负贡献会增大 $B_N-cal(L)_N$ 的上界，从而使 $F_N$ 下界变弱。按重数计使这个不等式对每个 $m$ 的系数都成立。]

#ch[20][补篇 · 常数与缺口][正余量约 0.047，剩下一个相关和]
把上一页留下的合数写成 $m=p r s$，$N^a<=p<N^b<=r<=s$。用素数定理和两次分部求和，其普通个数除以 $X_0$ 趋于
$ V=integral_a^(1-2b) (dif v)/v integral_b^((1-v)/2) (dif w)/(w(1-v-w))
   =integral_a^(1-2b) log((1-v-b)/b)/(v(1-v)) dif v . $
对这些乘积组成的序列筛 $N-m$ 到 $N^(a_*)$。第 5 页选短边时可直接取 $p$，因为 $a<=v<=1-2b=0.286$，它本身满足所需的分布假设。其余因子合并在长边，第 6 页的分盒仍适用。普通半水平分布由第 3 页同法给出。故 $Q_N<=H_* V+o(1)$，此处甚至不需要第 7 页的倒数相位估计。

#mtbl(columns:(1.95fr,1fr,1fr),
  [*量*],[*下端*],[*上端*],
  [$D_a$],[4.867950],[4.867969],
  [$R$],[3.928158],[3.928743],
  [$V$],[0.259348],[0.259423],
  [$H_*$],[3.440046],[3.440071],
  [$D_a-R-H_* V$],[0.046775],[0.047640])
#boxit[
 $ 2F_N >= 0.0467-cal(L)_N-o(1). $
 若能证明 $limsup cal(L)_N<=0.046$，则 $liminf F_N>=0.00035$。若有无穷多个反例，沿它们必须有 $liminf cal(L)_N>=0.0467$。]
== 怎样理解这道条件
$W$ 只需识别筛限和指定区间里的素因子个数。它不按某个数是否已有哥德巴赫表示来选择。可是 $cal(L)_N$ 确实包含 $-F_N$，与原问题有交叠。好处在于它把缺少的符号消去写成一次和，可以检验各类算术估计是否真能识别奇偶。

普通无反射的对照 $X_0^(-1) sum_(m in I) lambda(m)W(m)$ 趋于
$ -K(1/a)-1/2 integral_a^b K((1-v)/a)/(v(1-v)) dif v <=0 . $
由粗糙数的刘维尔和递推即得，见下页。由此猜测相关和小是自然的，但加入 $theta(N-m)$ 后的逐点估计仍然未证。
#ch[21][补篇 · 把条件再剥一层][只剩一条次弧积分需要逐点压住]
定义 $e(t)=exp(2pi i t)$，保留补篇的 $a,b,W$，记
$ Z(alpha)=sum_(m in I) lambda(m)W(m)e(m alpha), quad
  P(alpha)=sum_(j in N-I) theta(j)e(j alpha). $
两者的乘积取第 $N$ 个傅里叶系数，正好给出 $sigma X_0 cal(L)_N$。取 $X<N<=2X$，$P_0=(log X)^k$，主弧取 $d<=P_0$ 的既约 $h/d$ 的 $P_0/X$ 邻域，余集记 $mm$。这里 $k$ 取足够大的固定值。

== 主弧的符号
最小素因子不小于 $N^a$ 的数按素因子个数拆开。每剥掉一个最小素因子，刘维尔权反号，所以普通 Buchstab 递推中的 $J$ 换成 $-K$。具体说，素数项系数为 $-1$，其余按最小因子的指数积分，系数满足
$ -K(x)=-1+integral_1^(x-1) K(t)/t dif t quad (x>=2). $
再按每个标记因子各剥一次，就得到第 21 页的常数，记为 $C_W<=0$。重复大素因子仍有固定幂节省。

当 $d<=P_0$，所有候选与 $d$ 互素。对带标记的有序素数乘积固定其余变量，最后一个素数仍可用区间型 Siegel–Walfisz。故在主弧内，两和分别有因子 $mu(d)/phi(d)$，对 $P$ 的剩余部分用连续整数和取代。主弧积分按第 14 页的方法补成整圆，得
$ cal(L)_N =
  C_W/sigma sum_(d<=P_0) (mu(d)^2 c_(d) (N))/phi(d)^2
   + 1/(sigma X_0) integral_(mm) P(alpha)Z(alpha)e(-N alpha) dif alpha+o(1). $
截断级数与 $sigma$ 的相对误差 $O(1/k)$，故 $k$ 充分大时主项非正。截尾用 $sum abs(lambda W)^2 ll X/L$ 与几何级数，误差 $O(sqrt(L/P_0))$。

#boxit[*最终未证条件。* 上式的归一化次弧积分若对所有充分大偶数的上极限至多 $0.046$，就能推出充分大偶数有解。只需上界，无需取绝对值，也无需得到 $o(1)$。但仅凭两个和各自的平方积分，用柯西只能得到 $O(L/sigma)$。]

#ch[22][补篇 · 独立检查][平均为何可行，逐点为何还没有得到]
对第 22 页的次弧积分，固定任意 $A>0$。给定 $k$ 足够大，除去 $O_(A) (X/(log X)^A)$ 个偶数，积分除以 $sigma X_0$ 后的绝对值小于 $(log X)^(-1)$。这里 $k$ 随 $A$ 选取，主弧和次弧均在整个二进区间共用。

== 冻结变化的区间与筛限
将 $[X,2X]$ 分成 $O(L_X^B)$ 段。在每段内冻结 $I$、$N-I$、$N^a$ 和 $N^b$。区间端点移动至多 $O(X/L_X^B)$。有素数跨过筛限的候选至多
$ O(X/L_X^B + X^(1-a)) , $
因为素数 $p$ 在相对宽度 $O(L_X^(-B))$ 的窄带内时，可直接对 $X/p$ 求和。两组系数逐项至多为常数和 $O(L_X)$。由 Parseval 和柯西，截到任意弧集的积分因冻结而产生的误差至多 $O(X L_X^(1-B/2)+X^(1-a/2) L_X)$。这里改变的是系数，不冻结相位 $e(-N alpha)$。

对固定段，把 $N$ 的平方和延到全部整数。Vaughan 界使 $sup_(mm) abs(P) ll X/L_X^R$，任意固定 $R$ 只要求 $k$ 足够大。故各段的未归一化平方和合计至多
$ O(L_X^B X^2/L_X^(2R) dot X). $
先取 $B>8$ 再取 $R$，除以归一化因子并应用马尔可夫不等式即可。这一论证不能用来删除最后一个例外。

== 可单独重做的检查
#mono[verify_nextstep.py] 包含补篇的三段积分。格点 $v$ 的余下水平 $b_(0) (v)$ 逐段递减，故 $G((b_(0) (v))/a)$ 可按两端包围。三因子积分的对数可由 $J((1-v)/b)-1$ 计算。$Delta H$ 的最后一格在 $19/96$ 处截断，程序用零和整格作下界和上界。

#boxit[这条路线将反例的必要条件从“表示数等于零”改写为一个特定的正向频率偏差。要证明它在所有 $N$ 上不可能出现，仍需新的消去估计。第 22 页的相关和包含真实素数项，这一点不能绕开。]
#ch[23][补篇 · 可复现性][三种核查各自能发现什么]
== 代数与计数
#mono[python check_identities.py] 只使用标准库。对预设的 17 个偶数，最小为 60，最大为 1000000，程序从两个方向建立同一张分组表。一种逐个扫描 $m$ 并找最小素因子，另一种先固定 $q$ 再扫描 $r$。所有分界采用整数幂比较。用整数命中指示检验第 2 页平方展开中的对角扣除，并另行核对第 20 页按重数计的符号。

#mtbl(columns:(2fr,1fr,2.3fr),
 [*检验对象*],[*数量*],[*检查内容*],
 [候选位置],[518113],[带符号不等式的逐项方向。],
 [非空分组],[544],[两种枚举与有序非对角对。],
 [三素因子区域],[4109],[按因子大小直接判断，含重数。],
 [逐项不等式严格的位置],[4014],[负权确实给出严格不等式。],
 [互反式],[414],[按有理数模 1 精确比较。])
还在五组素数段与频率段中检验了第 7 页的碰撞等价，包括非平凡重复比值。有限样本无法验证余项的一致性。

== 数值与理论应分开复核
+ #mono[python verify_nextstep.py] 检验筛函数、积分和舍入。再用参数 #mono[128000] 重算。更细的区间与原区间相容。
+ 第 5 至 8 页、第 19 页要作解析复核。尤其应核对短槽的辅助互素条件，筛余项能否保持三因子形式，以及增长剩余类是否始终为固定的 $N$。这些不由计算程序判定。
+ 第 15、23 页的量词是“对每个预定 $A$ 可以选一次参数”。把 $A$ 改成随 $X$ 增长的函数，再要求例外数小于 1，并无依据。

#boxit[*仍缺的结果。* 第 9、19 页给出了同一二阶矩上的逐点改进。第 20 至 22 页把存在性归约到另一个带符号的充分条件。两者都没有提供逐点排除反例所需的次弧消去。]
// APPEND
