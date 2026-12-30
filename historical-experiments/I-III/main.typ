// 可编辑研究笔记。Typst 0.15.2 排版，示意图内嵌，不需要联网或额外数据。
#set document(title: "哥德巴赫数的短区间与删点下界", author: "Codex 生成的研究草稿", date: datetime(year: 2026, month: 12, day: 29))
#let ink=rgb("#132C46")
#let teal=rgb("#006B62")
#let warm=rgb("#AB4226")
#let grey=rgb("#476072")
#let linecol=rgb("#C6D6D9")
#let paper=rgb("#ECF6F4")
#let sans=("Noto Sans", "Noto Sans SC", "Microsoft YaHei")
#let serif=("Libertinus Serif","Noto Serif SC","SimSun")
#let monof=("Consolas","DejaVu Sans Mono","Noto Sans SC")
#set text(lang:"zh",region:"CN",font:serif,size:11.2pt,fill:ink)
#set par(justify:true, leading:0.92em, spacing:1.0em)
#set page(paper:"a4", margin:(x:20.5mm,top:22mm,bottom:22mm),
  header:context [
    #set text(font:sans,size:8.3pt,fill:grey)
    #text(fill:teal,weight:650)[解析数论  /  研究笔记] #h(1fr) 二元哥德巴赫问题 #h(1.1em) 2026.12.29
    #v(4pt)
    #line(length:100%,stroke:0.7pt+linecol)
  ],
  footer:context [
    #line(length:100%,stroke:0.7pt+linecol)
    #v(3pt)
    #set text(font:sans,size:8.2pt,fill:grey)
    #text(fill:warm,weight:600)[条件性推导 · 待独立复核] #h(1fr) 哥德巴赫数的短区间与删点下界 #h(1.2em) #text(weight:650,fill:ink)[#counter(page).display("01") / #counter(page).final().at(0)]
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
#let refl() = image(bytes("ARTREFLECTION"),format:"svg",width:100%,alt:"两个相对长度相同的区间，宽度相加恰好等于目标长度。")

#over[研究摘要    /    强哥德巴赫猜想的一个局部问题]
#text(size:25.5pt,weight:720,font:sans)[哥德巴赫数的短区间与删点下界]
#v(6pt)
#text(font:sans,fill:grey,size:12pt)[从一个偶数往右看多远，才能遇到足够多的两素数之和？]
#v(9pt)
#boxit[
  #text(font:sans,weight:700,fill:teal,size:10pt)[本文提出的条件性结论]
  #v(3pt)
  假定黎曼 ζ 函数的黎曼假设（RH）。对每个充分大的实数 $x$，区间
  #text(size:15pt,fill:teal)[$ (x, x+0.453 (log x)^2] $]
  中有正比例的偶数，各自至少有 $c x/(log x)^2$ 组有序奇素数表示。这里的 $c>0$ 与 $x$ 无关，比例下界也与 $x$ 无关。本文没有给出可用的起始点。
]
== 一个反向的问题
若让一段区间里的所有素数和同时消失，最少要排除多少个素数？把长度放宽到 $0.5(log x)^2$ 后，即使先从不超过右端点的素数中任意排除 2%，正比例的偶数仍各有许多组表示。这项推论允许表示数下界中的常数随之缩小。

== 两个小窗口为什么有用
取 $H=C(log x)^2$，令 $h=H/x$。若下图上面两个区间各含一个奇素数，则它们的和落在目标区间。若目标区间没有这种和，随着 $y$ 滑动，配对的两个窗口中总有一个为空。
#v(3pt)
#refl()
#tiny[图 1　同一个相对宽度 $h$ 使两个窗口的宽度之和恰为 $H$。各行横轴起点独立，圆圈表示开端点。]

== 系数从哪里来
Vynohradov 的预印本用空窗口推出均方下界，得到长度 $(log x)^2$。本文额外估算一个窗口从空到有素数的过渡区域，并用零点和在其他尺度上的已知或可下界部分，限制此处可用的均方总量。两项合起来，得到下文的系数。两份结果适用的起始范围不同。

#boxit(alert:true)[
  *结论边界*　原猜想要求每个指定偶数都有表示。这里允许窗口里有没被表示的偶数，且窗口长度随 $x$ 增长。本文是一次研究尝试，未获同行评议或端到端形式化核验。附带程序仅证明有限算术部分。
]
#tiny[阅读顺序　先读第 2 至 5 页了解论证。第 6 至 12 页证明分析估计。第 13 页给出常数证书，第 14 页列出来源与复核要点，附页为证书数据。]

#ch[01][命题与记号][把存在性转化为最少删点数]
令 $L=log x$，全篇取自然对数。固定 $C>0$，令 $I_(C)(x)=(x,x+C L^2]$。以 $R(n)$ 记满足 $p+q=n$ 的有序奇素数对的数量，允许 $p=q$。记
$ d_(C)(x) = min_D sum_(p in D) log p, $
其中 $D$ 遍历能使 $I_(C)(x)$ 中所有此类表示同时消失的素数集。只考虑 $p<=2x$ 即可。一个表示若有一个加数在 $D$ 中，就算被消去。

#boxit[
  *命题 A　删点下界。* 假定 RH。本稿给出的推导为
  $ liminf_(x->infinity) (d_(C)(x))/x >= 217/1020 (1-C_⋆/C), quad C_⋆ < 0.4527. $
  *命题 B　短区间中的表示数。* 在同一假设下，对每个固定 $C>C_⋆$，存在只依赖于 $C$ 的常数 $b,c>0$，使每个充分大的 $x$ 都满足
  $ \# {n in I_(C)(x) inter 2 ZZ : R(n)>=b x/L^2} >= c L^2. $
]
命题 A 在 $C=1/2$ 时给出 $liminf (d_(C)(x))/x>1/50$。每个被删素数的对数权重至多 $log(2x)$，故对充分大 $x$，必须删掉超过 $0.02 x/L$ 个素数。这个估计允许看完所有配对后再选要排除的素数。

*加强版。* 令 $k(C)=217/1020 (1-C_⋆/C)$。对任意固定 $0<=theta<k(C)$，先从 $[2,x+C L^2]$ 任意删去至多 $theta$ 比例的素数。把 $R$ 改为只数剩余的表示，命题 B 仍成立，常数此时可依赖 $C,theta$。

== 两条用于证明 A 的估计
取 $delta=L^2/x$，固定 $0<eta<1/2$。在 $I=[eta x,(1-eta)x]$ 上使用归一化坐标 $s=(log y)/delta$。令 $w$ 为偶、非负、光滑紧支撑函数，$integral w=1$。记 $u_n=(log(n/y))/delta$，$Lambda$ 为冯·曼戈尔特函数，定义
$ G(y)=1/(delta y) sum_(n>=2) Lambda(n) sqrt(y/n) w(u_n). $

*局部上界（第 6 至 7 页）。* 对任意固定有限组有界区间 $J$，除去 $I$ 内测度为 $o(x)$ 的中心 $y$，同时有
$ 1/(delta y) sum_(u_p in J) (log p) sqrt(y/p) <= 4 abs(J)+epsilon . $
这里 $epsilon>0$ 任意固定，$p$ 只取素数。对任意素数子集，上界仍成立。

*均方上界（第 8 至 12 页）。* 在 RH 下，
$ limsup_(x->infinity) 1/x integral_I abs(G(y)-1)^2 dif y <= B integral_RR w(u)^2 dif u. $
第 13 页给出 $B<0.761674$。省去第 10 至 12 页，可取 $B<0.845603$，得到 $C_⋆<0.503$。

#ch[02][几何估计][空窗口的两侧还要付出多少均方代价]
取任意满足删点条件的 $D$。把 $G$ 中的求和限制到未删掉的奇素数，所得函数记作 $g$。取 $a>2$，并定义
$ U(v)=4 integral_v^infinity w(u) dif u, quad
  ell(z)=a^2-(a-z)_+^2, quad
  T(w)=2/a^2 integral_0^infinity ell(U(v)) dif v. $
这里 $v,z>=0$，$t_+=max(t,0)$。我们的目标是证明，只要 $T(w)<C$，对每个随 $x$ 选取的 $D$ 都有
#boxit[
  $ liminf_(x->infinity) 1/x integral_I (a-g(y))^2 dif y >= a^2/2 (1-2 eta). $
]
== 先逐个处理没有剩余素数的间隙
在 $s=(log y)/delta$ 坐标上，用未删的奇素数对应的点分割 $I$ 的像。将间隙裁至该像内。对其中一个间隙 $(l,r)$ 和 $s in (l,r)$，相对位置 $u_p$ 落在 $[-(s-l),r-s]$ 内部的素数都无法贡献。因此在局部上界允许的中心上，
$ g(y) <= U(s-l)+U(r-s)+epsilon . $
*一致性。* 先用固定网格覆盖 $w$ 的支撑，格上取上确界。对所有格同时用第 2 页的局部上界，把截断点向外放宽至相邻格端。连续性使黎曼和误差一致趋零，两端额外至多两格。给定 $epsilon$ 后先定网格，再把格上误差取得足够小。坏中心总测度为 $o(x)$，与删法、间隙总数及位置无关。

函数 $ell$ 单调凹、$ell(0)=0$，故次可加，且斜率至多为 $2a$。于是
$ (a-g)^2 >= a^2 - ell(U(s-l)) - ell(U(r-s)) - 2a epsilon. $
在坏中心处再扣 $a^2$ 就处处有效。这样处理也覆盖了同一间隙两侧影响发生重叠的情况。

== 按实际测度求和
令 $t=(log(1+C delta))/delta$，$rho(s)=(delta exp(delta s))/x$，则 $(dif y)/x=rho(s)dif s$。只计长度 $r-l>=t$ 的间隙。$rho$ 递增，两端损失之和不超过 $a^2 T(w)rho(r)$。右端长 $t$ 的一段具有测度
$ integral_(r-t)^r rho(s) dif s = rho(r) (1-e^(-delta t))/delta > rho(r)T(w) $
对充分大的 $x$ 成立。因此该间隙至少贡献 $a^2 integral_l^(r-t) rho(s) dif s$，另扣上述全局误差。

略去零测度的端点，这正覆盖起点 $y$ 的窗口 $(y,(1+C delta)y]$ 为空的情形，至多漏掉 $I$ 最右侧宽 $O(delta x)$ 的一条。由 $y$ 与 $x-y$ 的配对，空窗口的起点至少占 $I$ 的一半。求和并令 $epsilon$ 趋零即得结论。

#tiny[为何能这样计数　每个中心只分配给一个间隙。即使计数窗口跨过别的间隙，我们也是在估计该中心的贡献，没有把相邻间隙的积分重复加入。]

#ch[03][选择权函数][把边界损失和均方上界配平]
每个 $n$ 在 $integral G(y)dif y$ 中的完整贡献为 $Lambda(n)b_delta$，其中 $b_delta=integral w(u)e^(delta u/2)dif u=1+O(delta^2)$。这是变量替换 $y=n e^(-delta u)$ 的结果。由素数定理与 $I$ 两端宽 $O(delta x)$ 的误差，
$ integral_I G(y) dif y=abs(I)+o(x), quad
  integral_I (G-g) dif y <= (1+o(1))sum_(p in D)log p + o(x). $
这里真素数幂 $p^j$（$j>=2$）的总权重为 $O(sqrt(x)L^2)$。利用 $0<=g<=G$，有 $(a-g)^2 <= (a-G)^2+2a(G-g)$。因此把上一页下界与第 2 页均方上界合并，再令 $eta$ 趋零，得到
$ 2a liminf_(x->infinity) (d_(C)(x))/x >= F(a)-B norm(w)_2^2, quad
 F(a)=a^2/2-(a-1)^2. $

== 一个可以精确积分的选择
令 $r=2/17$，$a=2/(1-r)=34/15$，$R=arccos r$。选择
$ w_0(u)=cases(a/4 sin(R-abs(u)) quad & abs(u)<=R, 0 quad & abs(u)>R). $
它的积分为 $(a(1-r))/2=1$。当 $0<=v<=R$ 时，$U(v)=a(1-cos(R-v))$，所以 $ell(U(v))=a^2 sin^2(R-v)$。记 $T_0=T(w_0)$，则
$ T_0=R-r sqrt(1-r^2), quad norm(w_0)_2^2=(a^2 T_0)/16. $
这个选择有直接的变分理由。$U'=-4w$，因而
$ T(w) norm(w)_2^2
  = 1/(4a^2) (integral_0^infinity ell(U)dif v)(integral_0^infinity (U')^2 dif v)
  >= 1/(4a^2) (integral_0^2 sqrt(ell(z))dif z)^2. $
$w_0$ 使等号成立。这只说明给定 $a$ 时上述乘积的最小值。

== 缩放和取极限的顺序
对任意 $0<t<C$，令 $w(u)=lambda w_0(lambda u)$，$lambda=T_0/t$。于是 $T(w)=t$，$norm(w)_2^2=(a^2 T_0^2)/(16t)$。它只有分段光滑性，先与非负偶的光滑紧支撑近似恒等核卷积。支撑一致有界，$L^1$ 和 $L^2$ 收敛保证 $T$ 与平方范数收敛，仍有 $T<C$。对每个固定光滑近似先取 $x->infinity$，然后移除平滑，最后令 $t$ 从下方趋近 $C$。
#boxit[
  $ F(a)=217/225, quad F(a)/(2a)=217/1020, quad
    C_⋆=B dot (289 T_0^2)/868 . $
  这给出命题 A。几何因子 $(289 T_0^2)/868$ 约为 $0.594321$，乘以第 13 页对应的 $B$ 就得到两种界。
]

#ch[04][从删点到计数][为什么配对不会全挤在几个偶数上]
以下直接证明命题 B 的加强版。固定 $0<=theta<k(C)$，由连续性取 $C_⋆<C'<C$ 使 $theta<k(C')$。以下所有计数都限于预先删去部分素数后剩余的素数。
== 第一步　从删点下界得到总表示数
令 $d=(C-C')/4$，$x'=x+d L^2$。当 $x$ 充分大时，内区间 $I_(C')(x')$ 的两端离 $I_(C)(x)$ 两端都至少有 $d L^2$ 的余量。把 $(0,2x]$ 分成宽 $h=d L^2/3$ 的半开小格，末格可短些。第 $i$ 格中有 $a_i$ 个奇素数。

标记所有和集与内区间相交的有序格对 $(i,j)$。一格至多有 $O_(C,theta)(1)$ 个配对格，所以总格对数 $M=O_(C,theta)(x/L^2)$。同一格对中的任意两项之和相差至多 $2h$，故标记格对的全部素数和都在外区间。于是
$ sum_((i,j) "标记") a_i a_j <= sum_(n in I_(C)(x)) R(n) =: P. $
每个标记格对都删掉素数个数较少的一整格，平局任选。自配对则删本格。取这些删除的并集，已足以消去内区间所有表示，而删掉的个数至多
$ sum_((i,j) "标记") min(a_i,a_j)
 <= sum_((i,j) "标记") sqrt(a_i a_j) <= sqrt(M P). $
由素数定理，预删的总对数权重至多为 $(theta+o(1))x$。命题 A 在 $x'$ 处要求总权重至少为 $(k(C')-o(1))x$，而 $x'/x->1$。所以还需删去 $≫_(C,theta) x/L$ 个素数，于是 $P ≫_(C,theta) x$。同格配对也成立，因为 $a_i^2$ 正好计入相等的有序对。
== 第二步　限制少数高峰的总贡献
第 6 至 7 页的筛估计给出 $R(n) ll x Sc(n)/L^2$，其中奇数的 $Sc$ 为零。对偶数 $n$，
$ Sc(n)=2 product_(p>2)(1-1/(p-1)^2) product_(p>2, p divides n) (p-1)/(p-2). $
令 $b(p)=((p-1)/(p-2))^2-1=2/p+O(1/p^2)$。展开平方的欧拉乘积，按每个奇无平方因子 $d$ 的倍数至多有 $C L^2/d+1$ 个来估计。由 Mertens 定理，
$ sum_(n in I_(C)(x)) Sc(n)^2 ≪_C L^2 product_(p>2)(1+b(p)/p)+ product_(2<p<=2x)(1+b(p)) ≪_C L^2. $
所以 $sum R(n)^2 ≪_C x^2/L^2$。取充分小的固定 $b>0$，满足 $R(n)<b x/L^2$ 的各项之和至多为 $P/2$。对余项用柯西不等式，其项数至少为 $(P/2)^2/(sum R(n)^2) ≫_(C,theta) L^2$。命题 B 得证。

#boxit[*另一条推论。* 逐次取一对素数并弃去这两个素数，直到再也没有可用的表示。由命题 A，所取素数对互不共用加数，数量至少为 $(k(C)/2-o(1))x/L$（无预删时）。它们的和可以相同。]

#ch[05][局部上界 · 一][平滑的 Selberg 筛权]
本节不使用 RH。以下均值取自长度与 $x$ 同阶的连续整数区间。约定 $A ll B$ 表示 $abs(A)<=c B$，其中 $c$ 为常数，$A asymp B$ 表示双向成立。参与求值的整数为正且至多 $O(x)$。固定 $0<beta<1/4$，置 $R=x^beta$，$M=log R$。取实值 $chi in C_c^infinity ((-1,1))$ 且 $chi(0)=1$，记
$ A(n)=M(sum_(d divides n) mu(d)chi((log d)/M))^2, quad
 J=integral_0^infinity abs(chi'(t))^2 dif t. $
$mu$ 为莫比乌斯函数。$A$ 非负，素数 $p>R$ 满足 $A(p)=M$。以光滑截断和卷积逼近 $[0,1]$ 上的 $1-t$，在原点归一化，可令 $J$ 任意接近 1。

== 所需的三个平均值
以 $⟨ dot ⟩$ 表示上述均值，$1<=abs(k)<=2x$。沿用第 5 页的 $Sc$，约定 $Sc(k)=Sc(abs(k))$。
$ ⟨ A(n) ⟩ = J+o(1), quad
  ⟨ A(n)^2 ⟩ ll M, quad
  ⟨ A(n) A(n+k) ⟩ = J^2 Sc(k) + o(1). $
第三式的误差绝对一致。对 $A(n) A(k-n)$ 也成立，因为两组同余条件的相容性仍只取决于两组最小公倍数的最大公因数是否整除 $k$。

*展开与变换。* 每个 $A$ 贡献两个除数变量。把同余计数替换为周期均值的总误差为 $O(M^2 R^4/x)=o(1)$。令 $chi(t)=integral_RR b(v)exp(-(1+i v)t)dif v$，其中 $b$ 是 $e^t chi(t)$ 的傅里叶反演系数，快速衰减。代入后令 $z_j=(1+i v_j)/M$，$z_S=sum_(j in S) z_j$。原有限和可先扩至所有正整数再交换积分，因为变换后绝对值的欧拉乘积至多为 $M^(O(1))$，而原截断在 $d>=R$ 为零。

*局部因子。* 把作用在同一移位上的变量放进同一组 $E$。通常每个素数的局部因子为
$ 1 + sum_E sum_(emptyset != S subset.eq E) (-1)^abs(S) p^(-1-z_S). $
两移位且 $p divides k$ 时，在此处将两组合并。对每组取出
$ product_(emptyset != S subset.eq E) zeta(1+z_S)^((-1)^abs(S)). $
对 $p divides k$ 仍按原分组取出。余下乘积在 $z=0$ 的值，单组为 1，两组为 $product_p (1-nu_p/p)(1-1/p)^(-2)$，其中 $nu_p$ 是两个移位占据的剩余类数。这正是 $Sc(k)$，包括奇数时的零因子。

== 为什么能对移位一致
先把各 $abs(v_j)$ 限于 $sqrt(M)$，余部用 $b$ 的快速衰减任意次节省 $M$ 的幂。非例外素数的剩余因子为 $1+O(p^(-2))$，一阶导数为 $O((log p)/p^2)$。例外素数处界分别为 $1+O(1/p)$ 和 $O((log p)/p)$。按 $p<=L^2$ 与 $p>L^2$ 分开，利用 Mertens 定理和 $sum_(p divides k) log p <= log(2x)$，乘积及一阶导数至多为 $(log L)^(O(1))$。这是直接对乘积求导的绝对值估计，无须除以可能为零的因子。
#ch[06][局部上界 · 二][为何“几乎处处”足以控制所有间隙]
== 平均值的主项
在上述截断内，用 $zeta(1+z)=z^(-1)(1+O(abs(z)))$。一组含 $m$ 个变量时，非空子集上的符号和为 $-1$，故提出的乘积带有 $M^(-1)$，余项受 $v_j$ 的固定次多项式控制。取 $z=0$ 的剩余乘积并替换各 ζ 因子，相对尺度 $M^(-1)$（每组）下的绝对误差至多为 $M^(-1/2)(log L)^(O(1))$ 乘以可积权。

两变量组在提出 $M^(-1)$ 后的核为 $(u_1 u_2)/(u_1+u_2)$，这里 $u_j=1+i v_j$。用
$ (u_1 u_2)/(u_1+u_2)=integral_0^infinity u_1 u_2 exp(-(u_1+u_2)t)dif t $
并对 $v_1,v_2$ 积分即得 $J$。四变量同移位时只有一组，两个 $M$ 因子只抵消一个，得到 $O(M)$。这证明了第 6 页的三个估计。

== 从筛权过渡到短区间
把 $Sc(k)$ 在正整数上取平均，均值趋于 1。事实上，展开 $product_(p>2,p divides k)(1+1/(p-2))$，系数非负，除以相应除数后的级数收敛，故可逐项取均值。偶数比例 $1/2$ 抵消因子 2，其余乘积逐素数抵消。

取任意整数 $h asymp L^2$。展开平方，利用分部求和把普通平均值转为三角权平均值，有
$ ⟨ (1/h sum_(1<=j<=h) A(n+j)-J)^2 ⟩
  = O(M/h) + o(1)=o(1). $
因此对几乎所有起点，长度为 $h$ 的窗口中素数数目至多为 $(J+o(1))h/M$。整数起点可换成实数起点，取整只影响至多两个整数。这里的起点都在 $y asymp x$，故素数均大于 $R$。

对固定的 $J_0=[a,b]$，$u_p in J_0$ 对应区间 $[y e^(delta a),y e^(delta b)]$。先把 $y/x$ 分成有限个固定小段，在每段用其最大长度向上取整覆盖。左端随 $y$ 的斜率趋于 1，故坏起点的原像仍只有 $o(x)$ 测度。让分段足够细、$beta$ 足够接近 $1/4$、$J$ 足够接近 1，且用 $log p=L+O(1)$。具体而言，若 $y/x in [u,u+rho]$，可选 $h=ceil((u+rho)x(e^(delta b)-e^(delta a)))+2$，则归一化素数权重上限为
$ (J/beta+o(1))(1+rho/u)(b-a)+o(1), $
因为 $sqrt(y/p)=1+O(delta)$。此处 $u>=eta$。先让参数使右侧小于 $4(b-a)+epsilon$，再让 $x$ 趋向无穷。有限组窗口取并集即得第 2 页的局部上界。

#boxit[
  *同时得到表示数上界。* 另取 $R=x^(1/5)$，在 $1<=m<n$ 上求和 $A(m) A(n-m)$。除去两端至多 $2R$ 个候选项，每个真实素数对贡献 $M^2$。由两移位估计及偶数上 $Sc(n) gg 1$，得到第 5 页所用的 $R(n) ll x Sc(n)/L^2$。
]

#ch[07][均方上界 · 一][把窗口计数放到对数轴上]
#set par(leading:0.84em)
本页起假定 RH。傅里叶变换约定为 $hat(f)(xi)=integral_RR f(u)e^(-i u xi) dif u$。设 $1/2+i gamma$ 遍历 ζ 函数的非平凡零点，正负纵坐标均计，保留重数。定义
$ Z(v)=sum_gamma hat(w)(delta gamma)e^(i gamma v), quad
  nu_(x)(Q)=1/x integral_RR Q(v/L) abs(Z(v))^2 dif v . $
$Z$ 实且偶，$nu_x$ 是非负偶测度。由零点计数公式，每个单位区间 $[T,T+1]$ 中有 $O(log(2+abs(T)))$ 个零点，而 $hat(w)$ 快速衰减，所以上式的零点和绝对收敛。

== 显式公式的归一化
对实偶测试函数 $hat(w)(delta t)cos(t v)$ 用 Guinand–Weil 显式公式。因零点共轭对称，其和等于 $Z(v)$。$w$ 光滑紧支撑，故测试函数在任一固定水平带中解析且快速衰减。写
$ P(v)=1/delta sum_(n>=2) (Lambda(n))/sqrt(n) w((log n-v)/delta). $
$ Z(v)= b_delta (e^(v/2)+e^(-v/2)) - P(v)-P(-v)+K(v), $
$ K(v)=1/(2pi) integral_RR hat(w)(delta t) e^(i t v)
   (Rr (Gamma')/Gamma (1/4+(i t)/2)-log pi) dif t . $
对 $v=log y$ 有 $P(v)=sqrt(y) G(y)$。由 Stirling 公式和 Plancherel 恒等式，
$ 1/x integral_RR abs(K(v)- L/delta w(v/delta))^2 dif v =o(1). $
确实，把括号中的函数记为 $m(t)$，换元 $z=delta t$，左端为
$ 1/(2pi) integral_RR abs(hat(w)(z))^2 abs(m(z/delta)/L-1)^2 dif z. $
对每个 $z!=0$，$m(z/delta)/L->1$。被积函数可用 $O(abs(hat(w)(z))^2 (1+log(2+abs(z)))^2)$ 控制，故可用支配收敛。

== 内侧的均方质量可以直接求出
对任意连续且紧支撑于 $(-1,1)$ 的 $Q$，有
#boxit[
  $ nu_(x)(Q) -> norm(w)_2^2 ( Q(0)+integral_(-1)^1 abs(t) Q(t)dif t ). $
]
设支撑限于 $abs(t)<=1-epsilon$。极点项的平方积分为 $O(x^(1-epsilon))$。原点的 $K$ 主项贡献 $Q(0)norm(w)_2^2$。由于 $delta x^(1-epsilon)->0$，各 $log n$ 附近的脉冲互不相交，也不碰原点。正半轴因而贡献
$ (norm(w)_2^2)/L^2 sum_(n>=2) (Lambda(n)^2)/n Q((log n)/L)+o(1). $
由素数定理分部求和即得正半轴积分，真素数幂的加权和为 $O(1)$。负半轴同理。

#set par(leading:0.9em)
#ch[08][均方上界 · 二][用正定函数限制临界尺度的质量]
取连续、偶、紧支撑、分段线性且只有有限折点的函数 $W$，满足
$ hat(W)>=0, quad W(1)=-1, quad W(t)<=0 quad (abs(t)>=1). $
这里 $W$ 作用在对数轴上，与素数计数权 $w$ 不同。它允许在 $abs(t)<1$ 的一部分也取负值。

== 符号检查
先证 $nu_(x)(W)>=-o(1)$。写 $a_gamma=hat(w)(delta gamma)$，这是实数，未必非负。展开积分，将 $2a_gamma a_(gamma')$ 写成 $a_gamma^2+a_(gamma')^2-(a_gamma-a_(gamma'))^2$。由于 $hat(W)>=0$，只需控制
$ L/(2x) sum_(gamma,gamma') (a_gamma-a_(gamma'))^2 hat(W)(L(gamma-gamma')). $
分段线性性给出 $hat(W)(u) ll (1+u^2)^(-1)$。记 $Delta=gamma-gamma'$。当 $abs(Delta)<=1/delta$ 时由中值定理，
$ abs(a_gamma-a_(gamma')) ll_N delta abs(Delta)(1+delta abs(gamma))^(-N). $
每个 $gamma$ 的邻点数为 $O(delta^(-1) log(2+abs(gamma)+1/delta))$。在远区用 $2a_gamma^2+2a_(gamma')^2$ 控制差平方，且按单位区间求和可得
$ sum_(abs(Delta)>1/delta) 1/Delta^2 ll delta log(2+abs(gamma)+1/delta). $
两区代回后总误差为 $O(L/x)$，因为 $sum_gamma (1+delta abs(gamma))^(-4) log(2+abs(gamma)+1/delta) ll delta^(-1) L^2$。这一步保留了 $a_gamma$ 的实际符号。

== 剩余质量落在哪里
在 $v in log I$ 上有 $v/L=1+O_(eta)(1/L)$，因此 $W(v/L)=-1+o(1)$。第 8 页的显式公式给出
$ Z(log y) = -sqrt(y)(G(y)-1)+ E(log y), quad
   integral_(log I) abs(E(v))^2 dif v=o(x). $
这是因为 $P(-v)$ 消失，$K$ 的主项远离此处，且 $b_delta=1+O(delta^2)$。两段 $plus.minus log I$ 贡献相同。对其余部分，正贡献全在内侧。用连续截断先保留 $abs(t)<1$，再让截断逼近 1。因端点邻域 $W<0$，被舍弃的内侧边条只会使上界变宽。对外侧，暂记第 10 页给出的下界为可用。于是第 2 页均方界中的常数可取
#boxit[
  $ B= W(0)/2 + integral_0^1 t W(t)dif t
      + integral_1^(3/2) (3/2-t) W(t) dif t . $
]
具体地，用 $nu_(x)(W)>=-o(1)$ 把两段的负贡献移到左侧。外侧对非负函数 $-W$ 从下方作紧支撑逼近，避开 $plus.minus log I$，再取极限。两段除以 2 后得到上式，最后用 $L^2$ 三角不等式移去 $E$。完全舍去外侧也成立，此时去掉末项。

#ch[09][外侧下界 · 一][用拉马努金和构造比较量]
对非负、紧支撑于 $(1,3/2)$ 的连续函数 $Q$，本节要证
#boxit[
  $ liminf_(x->infinity) nu_(x)(Q) >= norm(w)_2^2 integral_1^(3/2) Q(s)(3/2-s)dif s. $
]
这里沿用 Aquila 预印本第 2 节的高分母筛权思路，直接处理本稿的平滑相对区间。给出细节是为了避免把固定长度的下界直接挪用到可变长度上。本节的算术部分不需要对狄利克雷 $L$ 函数另加零点假设。

== 局部目标
取 $Y$ 使 $s=(log Y)/L$ 落在 $(1,3/2)$ 的某固定紧子区间，$H=delta Y$。存在小常数 $kappa>0$ 使 $Y^(10 kappa)<=H<=Y^(1/3-10 kappa)$。设
$ U=H Y^kappa, quad R=sqrt(Y/H)Y^(-kappa), quad
   A=sum_(U<r<=R) (mu(r)^2)/(phi(r))=log(R/U)+O(1). $
$phi$ 为欧拉函数。最后一式来自 $sum_r (mu(r)^2)/(phi(r)r^z)$ 的欧拉乘积，提出 $zeta(1+z)$ 后的因子在 $z=0$ 附近绝对收敛且在该点取 1，再与调和级数的系数卷积即可。

记 $V(t)=t^(-1/2) w((log t)/delta)$，$c_(r)(n)=sum_(a "mod" r)^* exp(2pi i a n/r)$，星号表示既约剩余类。定义
$ B_0(n)=sum_(U<r<=R) (mu(r)c_(r)(n))/(phi(r)), quad
   D(y)=sum_n B_0(n) V(n/y), $
$ S(y)=sum_n Lambda(n)V(n/y)-delta y b_delta. $
对任意固定非负光滑权 $omega$，支撑在 $(1,4)$，下两页将证明，对 $F=D$ 和 $F=S$ 均有
$ integral omega(y/Y) F(y)D(y)dif y =
 Y H ( A norm(w)_2^2 integral omega(z)z dif z+ o(log Y)). $

== 怎样拼回外侧区间
用 $S^2>=2 S D-D^2$。取非负光滑 $psi$ 支撑在 $(1,4)$，且 $sum_(j in ZZ) psi(y/2^j)=1$，令 $omega(z)=psi(z)/z^2$。有 $integral psi(z)(dif z)/z=log 2$。由显式公式，$Z(log y)$ 在此范围等于 $-S(y)/(delta sqrt(y))$ 加全段平方积分为 $o(x)$ 的误差（测度为 $(dif y)/y$）。

对 $Y=2^j$ 的每个块，将上式除以 $x H^2$，主项为 $norm(w)_2^2 (A log 2)/L^2$。乘以 $Q$ 在块上的最小值后求和。由 $A/L=3/2-s-2kappa s+o(1)$，步长为 $(log 2)/L$ 的黎曼和给出所求下界，只需最后令 $kappa$ 趋零。误差项用加权 $L^2$ 三角不等式去除。

#ch[10][外侧下界 · 二][先分离主项，再处理非主特征]
本页与下一页以 $P$ 表示随估计变化的固定次对数因子 $(log Y)^(O(1))$。由
$c_(r)(n)=sum_(d divides gcd(n,r)) d mu(r/d)$，有 $B_0(n)=sum_(d divides n,d<=R) lambda_d$，其中 $lambda_d$ 只支撑在无平方因子数上，且 $abs(lambda_d) ll (d/phi(d)) log(2R) ll P$。

== 移位展开与周期均值
对前页两个积分先除以 $H$，第二个求和变量写为 $n+j$。通用核为
$ K(n/Y,j/H)=1/H integral omega(y/Y)V(n/y)V((n+j)/y) dif y. $
由 $y=n exp(-delta u)$ 换元，$K(z,t)$ 支撑在 $z asymp 1, abs(t) ll 1$，任意固定阶导数一致有界。这里另一个 $w$ 的自变量为 $u+delta^(-1) log(1+delta t/z)$。特别地 $K(z,0)=z omega(z)norm(w)_2^2+O(delta)$。

对 $D^2$ 展开两个除数和。每对同余条件在光滑权下的计数与周期平均的误差为 $O(1)$。对全部 $j$ 的误差至多 $O(P H R^2)=o(Y)$。拉马努金和的正交性给出周期平均
$ M(j)=sum_(U<r<=R) (mu(r)^2 c_(r)(j))/(phi(r)^2), quad M(0)=A. $
因 $sum_(0<abs(j) ll H) abs(c_(r)(j)) ll H tau(r)$，非零移位的 $abs(M(j))$ 之和为 $O(P H/U)$。$tau$ 是约数函数。零移位给出第 10 页的主项。$B_0$ 的周期均值为零，故 $S$ 中的平滑中心项与 $D$ 配对，除以 $H$ 后只需 $O(P H R)$，同样可忽略。

== 素数与筛权的相关和
对 $S D$ 的未中心化部分，除以 $H$ 后需计算
$ sum_(n,j) Lambda(n) K(n/Y,j/H) sum_(d<=R,d divides (n+j)) lambda_d . $
先限于 $gcd(n,d)=1$。省去的项总计 $O(P H R)$，因为对固定 $d$，只有底数整除 $d$ 的素数幂有贡献。用模 $d$ 的特征正交展开 $n equiv -j$。主特征给出 $M(j)$，这是因为对既约 $a$ 平均 $c_(r)(a+j)$ 得 $(mu(r)c_(r)(j))/phi(r)$。补回不互素项的代价仍是 $O(P H R)$。对零移位用素数定理，非零移位用上面的绝对值和界。

非主特征由导子 $f>1$ 的本原特征 $chi$ 诱导。写 $d=f z$。用 $chi(n)$ 换掉诱导特征在 $n$ 上的值，误差仍为 $O(P H R)$，因为每个模数的特征数抵消分母 $phi(d)$。对 $j$ 上的 $gcd(j,z)=1$ 用莫比乌斯反演，写 $j=v m$、$v divides z$。未分离前，每个 $d$ 的非主部分带有公因子 $lambda_d/phi(d)$。因 $d$ 无平方因子，$gcd(f,z)=1$，抽出模为 1 的 $overline(chi)(-v)$ 后，内和为
$ sum_(n,m) Lambda(n) chi(n) overline(chi)(m) K(n/Y,v m/H). $
下一页给出绝对值求和的估计。

#boxit[*可选的独立检验。* 如果额外假定狄利克雷 GRH，下一页的 $S_chi$ 直接由显式公式得到 $ll sqrt(Y) P$。配合该页的 $U_chi$ 一次矩界，总贡献至多为 $P F sqrt(Y H) ll P Y^(1-kappa)$。正文仍给出无需这一额外假设的推导。]

#ch[11][外侧下界 · 三][本原特征求和与大筛]
把 $f$ 分成 $F<=f<2F$ 的块。对 $K$ 的第一变量作 Mellin 分离，只需对固定光滑紧支撑权 $b_1,b_2$（第一项支撑远离零）、$J=H/v ll H$ 控制
$ 1/F sum_(f asymp F) sum_(chi " mod " f)^* abs(S_chi U_chi), quad
 S_chi=sum_n Lambda(n)chi(n)b_1(n/Y), quad U_chi=sum_m overline(chi)(m)b_2(m/J). $
星号只取非主本原特征。要证对任意固定 $A_1>0$，上式为 $O(Y(log Y)^(-A_1))$。确实，外层 $sum_(z<=R) tau(z)/phi(z) ll P$，且 $1/phi(f) ll P/F$。分离时先给第一变量加固定光滑截断，再对其对数作傅里叶反演。变换系数连同第二变量的任意固定阶导数快速衰减，足以抵消第一变量虚幂求导的多项式损失。

== 小导子与短因子
若 $F<=(log Y)^B$，用 Siegel–Walfisz 定理和分部求和估计 $S_chi$，对 $U_chi$ 用 Pólya–Vinogradov 界，即有任意次对数节省。$B$ 足够大，最后选择。

否则在 $S_chi$ 用两截断均为 $Z=H Y^kappa$ 的 Vaughan 恒等式。用 $*$ 表示狄利克雷卷积。在 $n>Z$ 上，
$ Lambda=mu_(<=Z) * log - mu_(<=Z) * Lambda_(<=Z) * 1 + (mu_(>Z) * 1) * Lambda_(>Z). $
前两项中，把自由变量以外的乘积记为 $d$。$d<=Z$ 部分用 Pólya–Vinogradov，给出振荡和上界 $O(P Z sqrt(F))$。又有 $sum_(f,chi)^* abs(U_chi) ll P F^2 sqrt(H)$，当 $J<=F^2$ 用乘法大筛及柯西，不然用 Pólya–Vinogradov。故本段总贡献满足
$ E_1 ll P Z F^(3/2) sqrt(H) <= P Y^(3/4-kappa/2) H^(3/4). $

== 两个长因子
第二项中 $Z<d<=Z^2$ 给出另一因子 $gg Y/Z^2$，最后一项两因子都大于 $Z$。故分块后 $M>=N$，$M N asymp Y$，$N gg Z$，因为 $Z^3=o(Y)$。用光滑 Mellin 分离使两串系数独立。对 $U_chi$ 作泊松求和，其系数模为 $J/sqrt(f)$，对偶和为
$ sum_(ell != 0) chi(ell) hat(b)_(2)(2pi ell J/f). $
零频因非主性消失。按符号和 $abs(ell) asymp D$ 分块，Mellin 分离 $f$，成本为任意次 $(1+D J/F)^(-1)$ 的幂。将对偶和并入较短的 $N$ 串。对两个因子用柯西与乘法大筛，平方界在求和后至多为
$ P J^2/F^3 (F^2+M)M(F^2+N F/J)(N F/J)
 = O(P Y (J F^2+J M+F N+Y/F)). $
这里用到了 $M N asymp Y$。前三项均 $ll Y^(1-kappa)$，末项由 $F>(log Y)^B$ 处理。这就给出所需对数节省。

*大筛中的长度。* 具体而言，对长 $M$ 系数的二次矩使用 $(F^2+M)sum abs(a_m)^2$，对卷积串使用 $(F^2+N D)sum abs(c_j)^2$。系数按固定阶约数函数乘以 $P$ 控制，平方和至多为相应长度乘固定次对数。对偶权乘固定的分块截断，在 $f/F$ 和 $ell/D$ 的对数坐标上作傅里叶反演。其系数的 $L^1$ 范数由有限阶导数控制，故带任意次衰减。按 $D=1,2,4,dots$ 对平方根求和时，有效上界可将 $D$ 换成 $F/J$。即使 $F/J<1$，衰减仍给出该界。$J$ 极小时，原和没有非零 $m$。

#ch[12][有限证书][怎样排除采样点之间的负值]
第 9 页需要 $W$ 的傅里叶变换在整条实轴上非负。取 $n=32$，$D=10^7$，以验证程序中的整数数组 $c_j$ 定义 $W(j/n)=c_j/D$。未列出的节点取零，作偶延拓与线性插值。数组由离散线性规划找到并取整，搜索器不参与验证。
== 整个区间的符号
令 $m$ 为数组的最高下标。插值函数是平移三角形的线性组合，故
$ hat(W)(xi)=1/(n D) (sin(xi/(2n))/(xi/(2n)))^2
  P(cos(xi/n)), quad P(z)=c_0+2 sum_(j=1)^m c_j T_(j)(z). $
$T_j$ 是第一类切比雪夫多项式。程序先检查 $c_n=-D$ 且 $j>=n$ 的系数非正。再把 $P(2u-1)=sum p_k u^k$ 写成 Bernstein 形式。把系数统一乘 $m!$ 后，第 $i$ 个为
$ b_i=sum_(k=0)^i p_k binom(i,k) k! (m-k)! . $
基函数非负、和为 1。若系数未全正，就用 de Casteljau 算法对半分割，给两侧子系数同乘 $2^m$，全过程只需整数。所有叶区间都得到严格正下界。因此结论不依赖浮点求解器的容差。

#v(4pt)
#table(
 columns:(1.3fr,.65fr,.8fr,1.45fr,1.18fr), align:(left,center,center,center,center),
 fill:(i,j)=>if j==0 {paper} else if j==2 {rgb("#F4F7F9")},
 stroke:(x,y)=>(bottom:0.55pt+linecol), inset:(x:5pt,y:7pt),
 [*采用的界*],[*次数*],[*叶片数*],[*系数 $B$*],[*临界值*],
 [只计内侧],[83],[80],[$6494225783/7680000000$],[$<0.503$],
 [再计外侧],[92],[57],[$1462413241/1920000000$],[$<0.4527$],
)
#v(5pt)
$B$ 是分段一次函数与一次函数乘积的积分加端点项，逐段使用分数。程序用 Machin 恒等式和反正切交错级数夹住 $pi/2$，再以正项级数及整数平方根夹住 $T_0=pi/2-arcsin(2/17)-2sqrt(285)/289$。

== 不用程序也能核对的一组常数
取 $f(t)=(1-2abs(t))_+$，$W(t)=2f(t)-f(t-1)-f(t+1)$。变换为 $2(1-cos xi)hat(f)(xi)>=0$。只计内侧得 $B=7/8$，加外侧为 $19/24$。用第 4 页同一个几何因子，分别足以得到 $C_⋆<0.521$ 与 $C_⋆<0.471$。

#boxit[
  *复算方式*　用 Python 3.9 或以上版本运行以下命令，仅用标准库。
  #v(3pt)
  #mono[#raw("python verify_goldbach.py --self-test --cross-check")]
]
第二种算法从切比雪夫多项式的显式系数出发，逐段用幂基的常数项压住其余项的绝对值和。用 Simpson 公式精确积分，再以余弦二分和正弦级数独立夹逼几何因子，所得两个 $B$ 和第一种算法完全一致。

另对 11 点集合的全部子集、7 个目标区间做 14,336 次删点检查，并核对 6,201 个拉马努金和相关恒等式或不等式实例。有限样本只用于排错，不能替代解析证明。

#set par(leading:1.04em,spacing:1.15em)
#ch[13][文献与局限][这一步离强猜想还有多远]
#tiny[检索截至 2026 年 12 月 29 日。下列青色文字均可点击。本文的数值没有作为文献纪录使用。]

== 哪些问题已经解决或得到条件性结果
*有限范围与三素数问题。* Oliveira e Silva、Herzog、Pardi 的 #citeurl("https://doi.org/10.1090/S0025-5718-2013-02787-1")[《Mathematics of Computation》论文] 已对不超过 $4 dot 10^18$ 的偶数完成二元验证。#citeurl("https://arxiv.org/abs/1501.05438")[Helfgott 的三元证明] 处理每个大于 5 的奇数。两者均不能给出所有偶数的二元证明。

*逐点与例外集。* 李嘉旻、刘建亚的 #citeurl("https://arxiv.org/abs/2606.05224")[“1 + 1.9”预印本] 对充分大的偶数给出 $N=p+r q$，其中 $p,q$ 是素数，$r=1$ 或为不超过 $q^0.9$ 的素数。两人 #citeurl("https://mrc.sdu.edu.cn/info/1018/2193.htm")[11 月的条件性证明] 仍要求狄利克雷广义黎曼假设及额外谱假设之一。#citeurl("https://shoal.club/shoal/goldbach-spectral-bridge?lang=zh")[形式化项目的公开记录] 仍将谱假设 S 列为开放问题。另见 #citeurl("https://hexagonmath.org/pdf/2612.00686v1")[Y. Wang 的例外集预印本]。即便例外上界很小，也可能留下孤立的例外。

== 本文真正用到的思路与标准工具
*相对窗口。* #citeurl("https://arxiv.org/abs/2512.23534")[Chirre 与 Hagen] 在 RH 下给出全范围的 $123(log x)^2$。#citeurl("https://hexagonmath.org/pdf/2611.00885v2")[Vynohradov 预印本 v2，第 1、3 至 5 节] 采用相对窗口和一阶矩，给出系数 1，起点约为 4.0462。#citeurl("https://github.com/anser-software/goldbach-numbers-in-short-intervals/issues/3")[Hubbard 的后续说明] 提到低阶项修正。本稿只讨论充分大的 $x$，没有复现这些全范围计算。

*筛法与均方。* 第 6 至 7 页参考 #citeurl("https://arxiv.org/abs/math/0404188")[Green 与 Tao 第 9 节] 的除数和思路。第 8 页用 #citeurl("https://arxiv.org/pdf/1309.1526#page=6")[Carneiro、Chandee、Milinovich 引理 5]，傅里叶频率的 $2pi$ 已换算。另见 #citeurl("https://arxiv.org/abs/2108.09258")[Carneiro 等关于零点对相关的傅里叶优化]。

*外侧的额外估计。* 第 10 至 12 页改写了 #citeurl("https://hexagonmath.org/pdf/2611.01021v1#page=2")[W. Aquila 预印本第 2 节] 的高分母方法。只取基本斜率 $3/2-s$，没有使用该文更强的增量。Vaughan 恒等式、乘法大筛与 Siegel–Walfisz 定理可对照 #citeurl("https://people.math.harvard.edu/~landesman/assets/analytic-number-theory-notes.pdf#page=81")[Landesman 数论讲义第 13 至 14 节]。

#boxit(alert:true)[
  *最值得复核的三处*　第一，第 3 页的坏中心能否对所有删法统一控制。第二，第 9 页把零点系数的变号误差除以 $x$ 后是否确实消失。第三，第 12 页补全移位和后能否把对偶变量并入较短因子，且在导子分块中只损失固定次对数。
]
== 还有哪一环缺失
要用区间法逐点覆盖，窗口最终要能隔离单个偶数。缩小固定系数无法做到这一点。本文不声称解决强猜想，也未确认这些引理的首创性。

例如，假设某个集合恰好漏掉 $2^m$（$m>=2$）这些偶数，其他偶数全在集合里。长度为 $0.453(log x)^2$ 的窗口在充分大时至多碰到其中一个缺口，集合在每个窗口里几乎占满所有偶数，却仍有无穷多个例外。这是量词的示例，不是对素数和的断言。

#set par(leading:0.86em,spacing:0.90em)
#ch[附页][独立复算][两个正定函数的全部节点]
下图绘出 $W$ 的非负半轴，阴影是外侧下界可用的区间。两条曲线在 $t=1$ 同取 $-1$。正定性要求的是傅里叶变换非负，函数本身可以取负值。
#v(2pt)
#image(bytes("ARTMASK"),format:"svg",width:100%,alt:"正定函数 W 在 0 至 3 之间的两组取值，阴影为 1 至 1.5。")
#align(center)[#tiny[#text(fill:teal,weight:670)[实线　计入外侧] #h(2.4em) #text(fill:warm,weight:670)[虚线　只计内侧]]]
#v(3pt)
#tiny[每行竖线左边是起始下标 $j$，右边从该下标起依次给出最多 8 个 $c_j$。分母统一为 $10^7$，横坐标为 $j/32$，负半轴作偶延拓，超过末项的整数节点取零。表内用 ASCII 减号。]

#let coeff(body)=block(inset:(x:8pt,y:5pt),fill:rgb("#F3F6F8"),width:100%)[
 #set par(leading:.50em)
 #show raw: set text(font:monof,size:9.2pt,fill:ink)
 #body
]
#text(font:sans,size:10.8pt,weight:650,fill:teal)[计入外侧　/　次数 92]
#coeff[
```
COEFF_OUTER
```
]
#text(font:sans,size:10.8pt,weight:650,fill:warm)[只计内侧　/　次数 83]
#coeff[
```
COEFF_INNER
```
]
#tiny[与第 13 页的两种算法配合，这些整数足以复算两个有限界。先在每个格点使用同一分母，勿对各项另行取整。]
