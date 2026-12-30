// 可编辑研究笔记。Typst 0.15.2 排版，示意图内嵌，不需要联网或额外数据。
#set document(title: "指定偶数的哥德巴赫判据", author: "Codex 生成的条件性研究草稿", date: datetime(year: 2026, month: 12, day: 29))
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
#set par(justify:true, leading:0.88em, spacing:1.0em)
#set page(paper:"a4", margin:(x:20.5mm,top:22mm,bottom:22mm),
  header:context [
    #set text(font:sans,size:8.3pt,fill:grey)
    #text(fill:teal,weight:650)[解析数论  /  研究笔记] #h(1fr) 二元哥德巴赫问题 · II #h(1.1em) 2026.12.29
    #v(4pt)
    #line(length:100%,stroke:0.7pt+linecol)
  ],
  footer:context [
    #line(length:100%,stroke:0.7pt+linecol)
    #v(3pt)
    #set text(font:sans,size:8.2pt,fill:grey)
    #text(fill:warm,weight:600)[条件性归约 · 核心上界未证] #h(1fr) 指定偶数的哥德巴赫判据 #h(1.2em) #text(weight:650,fill:ink)[#counter(page).display("01") / #counter(page).final().at(0)]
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

#over[逐点问题    /    一条可被反例推翻的充分条件]
#text(size:25pt,weight:730,font:sans)[从三条线性式的上界到指定偶数]
#v(7pt)
#text(font:sans,fill:grey,size:12pt)[如果某个很大的偶数没有表示，合数一侧必须出现多大的异常？]

#boxit(alert:true)[
  *研究状态*　以下给出一份条件性归约草稿。第 2 页的三素数上界与第 8 页的平均上界分别是充分条件，均未证明。文中的归约没有把黎曼假设作为前提，也不由前一篇短区间结论推出。它不能据此宣布强哥德巴赫猜想成立。所有结果均待独立审查。
]
== 把目标锁定在一个 $N$
令 $N$ 为偶数，$L=log N$，$I=(N/3,N/2]$，$theta(n)=(log n)bold(1)_(n in PP)$，其中 $PP$ 是素数集。定义
$ sigma=product_(p divides N) p/(p-1) product_(p ∤ N) (p(p-2))/(p-1)^2,
 quad F_N=(sum_(m in I inter PP) theta(N-m))/((sigma abs(I))/L). $
$F_N$ 是指定 $N$ 的部分素数对数经对数加权并除以预测量后的值。选左半段排除了交换加数的重复。命题只要求它大于零。

#boxit[
  *候选命题*　若第 2 页条件在 $a=1/100$、$eta=1/10000$、$K=8/5$ 下成立，则对一切充分大的偶数 $N$，
  $ F_N>0.009, quad
  \# {p in I inter PP : N-p in PP} > 0.009 (sigma abs(I))/L^2 . $
  右式只用到了 $theta(N-p)<=L$。它给出预测数量级的一个固定比例，不给出渐近等式，也没有给出有效起点。
]

== 一句话说明为什么会有门槛
用一个非负筛权把候选整数 $m$ 分成两部分。素数的权重恰为 1。筛法能算清全部权重的总和，也能算清再要求 $N-m$ 是素数后的加权总和。如果素数 $m$ 完全没有命中，多出来的负担只能落在合数 $m=q r$ 上。再按最小素因子 $q$ 分组，平方后就会强迫很多不同的 $r,s$ 同时命中。

#boxit[*另一条判据见第 8 页。* 它只比较一个平方平均。对同一个量，文中得到上极限小于 10.073，目标是压到 1.56。第 12 页给出一对筛法模型，解释为何仅凭整除统计无法跨过最后的差距。]

#tiny[与近作的关系　Y. Yang 的 2026 年 12 月预印本用两个递增线性式的一侧精确估计推出渐近式。本稿改用三条线性式和平均上界，换取固定的乘性余量。两套假设并无已证的强弱顺序。]

#ch[01][第一条路的未证输入][三素数的单边平均估计]
对固定 $0<a<1/4, 0<eta<1/10$，取 $Y=N^(a) (1+eta)^j<=sqrt(N/2)$，$j$ 为非负整数。记
$ J=(Y,(1+eta)Y], quad M=N/Y, quad
  RRb={r in ZZ: M/(3(1+eta))<r<=M/2, lpr(r)>=Y}. $
$lpr(r)$ 是最小素因子。$r$ 可以是合数，且 $r>1$。令 $H=M/L$。下文 $ll$ 表示左侧的绝对值至多是右侧的常数倍，$o(1)$ 表示趋于零。上界筛给出 $abs(RRb) ll_(a) H$，第 6 页会用到这个事实。

对 $r,s in RRb$ 且 $r!=s$，定义
$ T_(r s)= (log Y)/(eta Y) sum_(q in J inter PP) theta(N-r q) theta(N-s q), $
$ Sc_(r s)=product_p (1-nu_p/p)/(1-1/p)^3, quad
  nu_p=\# {b " mod " p : b(N-r b)(N-s b) equiv 0 " mod " p}. $
这三条线性式是 $q,N-r q,N-s q$。没有一项是 $N-q$。$Sc_(r s)$ 是局部密度的乘积，若某个素数造成完全阻塞则为零。

#boxit(alert:true)[
  *条件 $HH(a,eta,K)$　尚未证明。* 要求随偶数 $N$ 趋向无穷，对上面所有 $Y$ 一致有
  $ sum_(r,s in RRb, r!=s) (T_(r s)- K Sc_(r s))_+ = o(sigma^2 H^2). $
  这里 $u_+=max(u,0)$。允许个别素数三元组超过界，只限制全部超额之和。平均的是斜率，不能再对 $N$ 取平均。
]

== 门槛公式
若 $0<a<beta<1/4$ 且 $2 beta+a<1/2$，则本稿的推导给出
$ liminf_(N->infinity, 2 divides N) F_N >=
  1/beta - a/beta^2 - sqrt(K)(1/beta-1) rho(eta), $
$ rho(eta)=3(1+eta)-2/(1+eta). $
固定一个 $0<K<16/9$，若条件对任意小的固定 $a,eta$ 成立，令 $beta$ 从下方趋近 $1/4$，右侧可趋于 $4-3sqrt(K)>0$。要得到第 1 页具体数值，只需一组固定参数。不能把 $16/9$ 本身当作有正余量的值。

#ch[02][归约 · 第一步][一个在素数上恰好等于 1 的筛权]
置 $R=N^beta$。定义局部量 $h_(p)(m)=(1-p bold(1)_(p divides m))/(p-1)$，并记
$ h_(d)(m)=mu(d)^2 product_(p divides d) h_(p)(m), quad
  G_R=sum_(d<=R) (mu(d)^2)/(phi(d)), $
$ V_(R)(m)=sum_(d<=R) h_(d)(m), quad W(m)=(V_(R)(m)/G_R)^2. $
$mu$ 为莫比乌斯函数，$phi$ 为欧拉函数。$G_R=log R+O(1)$，因为其狄利克雷级数提出 $zeta(1+z)$ 后余因子在零处取 1，且在零的邻域绝对收敛。$W>=0$，每个素数 $m>R$ 都有 $W(m)=1$。

== 两种平均的差别
当 $m$ 均匀遍历模 $p$ 剩余类时，$h_p$ 均值为零，二次矩为 $1/(p-1)$。中国剩余定理给出 $h_d$ 的周期正交性。因此对端点与 $N$ 同阶的固定比例区间 $I'$，
$ sum_(m in I') W(m) = abs(I')/G_R + o(N/L)
   = (1/beta+o(1)) abs(I')/L . $
写 $V_(R)(m)=sum_(d<=R,d divides m) lambda_d$，其中
$ lambda_d=mu(d)d/phi(d) sum_(j<=R/d,gcd(j,d)=1) (mu(j)^2)/(phi(j)), quad
   abs(lambda_d) ll L^2. $
故上述整区间计数只产生 $O(R^2 L^4)$ 量级以内的端点误差。由此也有 $W(m) ll L^2 tau(m)^2$，$tau$ 为约数函数。

== 加上 $N-m$ 为素数的要求
改用 $theta(N-m)$ 加权。对 $m$ 可取的剩余类，须排除 $m equiv N " mod " p$。用 $E_p$ 表示在其余 $p-1$ 个类上的均匀平均，$E$ 表示对不同 $p$ 独立取这些平均。第 4 页证明
$ sum_(m in I) W(m)theta(N-m) = (1/beta+o(1)) (sigma abs(I))/L. $

#boxit[
  *能使用的分布定理。* 对模数 $d<=N^(1/2-epsilon)$，Bombieri–Vinogradov 定理允许把既约剩余类上的 $theta$ 计数换成区间长度除以 $phi(d)$，绝对误差总和 $ll_A N/L^A$。附带固定次 $tau(d)$ 权也可用，对该权用柯西不等式，配合单模数误差 $ll (N L^2)/d$ 及约数矩即可。下页的额外小因子使模数最多为 $N^(2beta+a)$。
]

#ch[03][归约 · 第二步][两次截断和小素因子的代价]
把 $E(h_d h_e)$ 写成双狄利克雷级数。其局部因子为
$ A_(p)(X,Y)=1+E_(p)(h_p)(X+Y)+E_(p)(h_p^2)X Y . $
这里 $X=p^(-s),Y=p^(-t)$ 只在本页表示形式变量。若 $p divides N$ 则 $h_p$ 恒为 $1/(p-1)$。否则 $E_p h_p=-1/(p-1)^2$，由 $h_p^2=1/(p-1)-(p-2)/(p-1) h_p$ 得二次矩。

== 把主项写成调和和
设 $C_p=(1-X Y/p) A_p$。对 $p ∤ N$，$C_p$ 的非常数项系数绝对值之和 $ll p^(-2)$。对 $p divides N$ 则 $ll 1/p$。把 $product C_p$ 展开成系数 $c(u,v)$，有
$ sum_(u,v) abs(c(u,v))(1+log(u v)) ll (log L)^(O(1)), quad
  sum_(u,v) c(u,v)= product_p C_(p)(1,1)=sigma. $
第一式对 $p divides N$ 按 $p<=L^2$ 和 $p>L^2$ 分开，分别用 Mertens 定理和 $sum_(p divides N) log p<=L$。第二式可以用 $C_(p)(1,1)=(1-1/p)E_(p)((1+h_p)^2)$ 直接核算。提出的因子为 $zeta(1+s+t)$，故
$ E(V_(R)^2)=sum_(u,v)c(u,v) sum_(j<=R/max(u,v)) 1/j
   =sigma log R+O((log L)^(O(1))). $
内和与 $log R$ 的差至多 $O(1+log(u v))$，包括上界小于 1 时。用第 3 页分布定理展开 $W$ 即得该页加权式。每个模数对应的除数对最多 $tau(d)^2$ 个。不既约的同余类没有贡献，因为 $N-m$ 为素数且大于模数。

== 去掉 $m$ 有小素因子的部分
对素数 $q<=N^a$ 且 $q divides m$，$h_(q)(m)=-1$，故恰有
$ V_(R)(m)=sum_(R/q<d<=R,q ∤ d) h_(d)(m). $
若 $q divides N$，目标素数不可能出现。否则 $E$ 下 $q divides m$ 的概率为 $1/(q-1)$。去掉 $q$ 处因子 $A_q$ 后仍提出同一个 ζ 因子，余乘积值变为 $sigma (1-1/q)/sigma_q$，$sigma_q$ 为 $sigma$ 的局部因子。

两个截断都落在 $(R/q,R]$，内层调和和等于 $log q+O(1+log(u v))$。事实上区间上端为 $R/max(u,v)$，下端为 $R/(q min(u,v))$。即使截断为空，所损失的 $log q$ 也被这个误差吸收。求和时
$ sum_(q<=N^a,q ∤ N) (log q)/(q sigma_q) <= a L+O(1). $
这给出小因子部分的上界 $(a/beta^2+o(1))sigma abs(I)/L$。用了并集上界，允许重复。展开三个除数时同一模数的重数至多为 $tau(d)^3$，仍在分布定理范围内。

#ch[04][归约 · 第三步][沿最小素因子分组]
对 $m in I$ 且所有素因子均大于 $N^a$，$W(m)$ 有一个有用的近似。令
$ w(m)=(sum_(d divides m) mu(d) (1- (log d)/(beta L))_+)^2 . $
则 $W(m)=w(m)+O_(a,beta)(1/L)$。事实上，$m$ 只有有界个素因子。第 3 页的 $lambda_d$ 公式中，$d/phi(d)=1+O_(a)(N^(-a))$，内和去掉与 $d$ 不互素的项只损失 $O_(a)(L N^(-a))$。再用 $G_R=beta L+O(1)$ 即得近似。这个估计对下文略微放宽的区间同样成立。

== 把每个合数放进一个矩形
令 $m=q r$，其中 $q=lpr(m)$。若 $m$ 是合数，则 $N^a<q<=sqrt(N/2)$。按第 2 页的 $J$ 分组，必有 $r in RRb$。在这个矩形上引入与 $q$ 无关的权
$ a_r=(sum_(d divides r)mu(d)((1-(log d)/(beta L))_+ -
   (1-(log (d Y))/(beta L))_+))^2. $
当 $q ∤ r$ 时，$W(q r)=a_r+O_(a,beta,eta)(1/L)$。这是把 $q$ 替换成 $Y$ 引起的均匀误差，$a_r$ 也一致有界。对 $q divides r$ 的情形，所有块中候选的数目为 $O(N^(1-a))$，即便乘以 $L$ 也可忽略。

*误差不能直接乘上 $L$ 后丢弃。* 所有保留的 $m$ 中，满足 $N-m$ 为素数的至多 $O_(a)(sigma N/L^2)$ 个。对 $m,N-m$ 同时用二维上界筛，筛至 $N^c$，其中 $0<c<min(a,1/20)$，局部乘积即给出此界。因此把真实合数上的 $W$ 换成 $a_r$ 所产生的带权误差仅为 $O(sigma N/L^2)$。

== 不重复多算大块
保留整个矩形只会增大上界。写 $A_Y=sum_(r in RRb)a_r$，$P_Y=\#(J inter PP)$，则
$ sum_Y P_Y A_Y <= (1/beta-1+o(1)) rho(eta) abs(I)/L. $
所有乘积位于 $I'=(N/(3(1+eta)), (1+eta)N/2]$，长度为 $rho(eta)abs(I)$。若 $q$ 不是最小素因子，则同一个 $m$ 至少有两个相近素因子，下一页给出这部分的估计。其余乘积唯一，先把权换回 $W$，再对 $I'$ 用第 3 页的普通均值并扣除权恰为 1 的素数项即可。

#boxit[*尺度检查。* 每个矩形中 $P_Y=O_(eta)(Y/(log Y))$，$A_Y ll H$。由于 $log Y>=a L$，对一个矩形作 $o(sigma N/L^2)$ 的一致误差，累加 $O_(eta)(L)$ 个矩形后仍足够。]

#ch[05][归约 · 第四步][奇异级数在大因子上的平均]
先补全第 5 页的计数。相近素因子 $p,q$ 的比值在 $[(1+eta)^(-1),1+eta]$ 内，且二者至少为 $N^a$。若 $m=p q$，两者均与 $sqrt(N)$ 同阶，候选数 $O(N/L^2)$。否则，余下因子仍无小于 $N^a$ 的素因子且至少为 $N^a$，上界筛给出至多 $O_(a)(N/(p q L))$ 种选择。由
$ sum_(N^a<=p<=N) 1/p sum_(p/(1+eta)<=q<=(1+eta)p) 1/q ≪_(a) 1/L $
得到总计 $O_(a)(N/L^2)$。每个数至多对应有界次。普通换权的 $O(1/L)$ 误差也只乘上 $O_(a)(N/L)$ 个无小因子整数。

== 需要的平均式
对第 5 页的权，一致有
$ sum_(r,s in RRb,r!=s) a_r a_s Sc_(r s)
   <= sigma^2 (A_Y^2 + o(H^2)). $
若 $gcd(r s,N)>1$，左项为零。对于其余项，$p divides N$ 时局部比 $Sc_(r s,p)/sigma_p^2=1$。若 $p ∤ N r s$，则比值为
$ cases(1+1/(p-2) quad & r equiv s " mod " p,
 1-1/(p-2)^2 quad & r ≢ s " mod " p). $
这是在两个独立均匀非零剩余类上均值恰为 1 的函数，碰撞概率为 $1/(p-1)$。当 $p=3$ 时不碰撞的一项是零，不能把它除掉。

== 固定小素数与尾部
对任一固定模数 $d$，所有 $r$ 最终都与 $d$ 互素。按权 $a_r$ 计，各既约类的总权为 $A_Y/phi(d)+o(H)$。证明时写出 $r$ 的有序素因子列表，固定除最后一个外的所有因子。最后一个素数大于等于 $N^a$，在一个实区间内变动，权关于其对数为有界变差的分段多项式。等素因子造成的平方倍数总数 $O(M N^(-a))$。用固定模数的算术级数素数定理及分部求和，误差 $ll_(a,d) M/L^3$，因为前面各因子乘积的倒数和有界。故可对 $p<=z$ 的有限乘积逐项求均值。

对 $p>z>=3$，除 $p divides r s$ 带来的 $1+O_(a)(N^(-a))$ 总因子外，局部比值至多为 $1+3 bold(1)_(p divides (r-s))/p$。下一页控制展开后的尾和。

#ch[06][归约 · 第五步][从三素数上界推回两素数下界]
第 6 页尾乘积展开后，非空项都有 $d>z$，系数至多 $3^(omega(d))/d$，$omega(d)$ 表示不同素因子数。若 $d<=N^(a/2)$，固定 $r$ 后，对 $s equiv r " mod " d$ 用一维上界筛（在等差数列参数上筛至 $N^(a/10)$），有 $O_(a)(H/phi(d))$ 个候选。小素数局部比值乘积至多 $O((log z)^3)$。故这部分对归一化平均的影响至多为
$ O_(a)((log z)^3 sum_(d>z) 3^(omega(d))/(d phi(d)))=o_(z->infinity)(1). $
对 $d>N^(a/2)$，固定 $r!=s$，总贡献至多 $N^(-a/2)4^(omega(abs(r-s)))=o(1)$。先令 $N$ 趋于无穷，随后让 $z$ 趋于无穷，即得第 6 页平均式。

== 唯一调用未证条件的地方
写 $B_q=sum_(r in RRb) a_r theta(N-r q)$。展开平方，$r=s$ 的对角部分每个 $q$ 至多 $O(H L^2)=o(H^2)$。非对角部分用第 2 页的 $HH$，因 $a_r>=0$ 且有界，再用上页的平均式与 $P_Y ∼ eta Y/(log Y)$，有
$ 1/P_Y sum_(q in J inter PP) B_q^2 <= K sigma^2 A_Y^2 + o(sigma^2 H^2). $
用柯西不等式再开平方，得到
$ sum_(q in J inter PP) B_q <= P_Y sigma (sqrt(K) A_Y+o(H)). $
每个块的 $P_Y H ll_(a,eta) N/L^2$，块数为 $O_(eta)(L)$，所以一致误差加起来仍是 $o(sigma N/L)$。即使某一块 $A_Y$ 极小，也没有除以它。

== 结算
将第 3 页的加权总和分为素数、小素因子合数和其余合数三部分。除以 $sigma abs(I)/L$，得到
$ 1/beta <= F_N + a/beta^2 + sqrt(K)(1/beta-1)rho(eta) + o(1). $
这正是第 2 页的公式。取 $beta=61/250$，有 $2beta+a=0.498$。
#boxit[
 $ 1/beta - a/beta^2 - sqrt(8/5)(1/beta-1)rho(1/10000)
   = 0.00928 dots > 0.009 . $
  这只是固定参数留出的余量。未知的误差收敛速度使它不能用于一个具体给定的有限 $N$。
]

#ch[07][另一条路 · 一][只测一个平均量]
现在换一套独立判据，保留 $I,L,theta,sigma,F_N$ 的定义。它不需要前面第 2 页的条件，也没有给每对斜率单独设上限。令 $z=N^(1/7)$。下文 $q$ 只取素数，且 $z<=q<=sqrt(N/3)$。定义
$ D_q={r in ZZ : q r in I, lpr(r)>=q}, quad B_q=abs(D_q),
 quad A_q=sum_(r in D_q) theta(N-q r), quad M=sum_q B_q. $
每个合数 $m=q r$ 都指定 $q$ 为最小素因子，允许平方。若 $q divides N$，则 $A_q=0$。空组忽略。定义无量纲量
#boxit[
 $ T_N=1/(sigma^2 M) sum_q 1/B_q
  sum_(r,s in D_q, r!=s) theta(N-q r)theta(N-q s). $
  所有项都在合数一侧，$r,s>=q>1$。先给 $q$ 分配权重 $B_q/M$，再看同组两个不同候选的命中数。这个式子没有直接调用 $F_N$。
]
== 在同一个量上比较
#set table(inset:(x:7pt,y:6pt),stroke:(x,y)=>(bottom:0.5pt+linecol))
#table(columns:(1.45fr,1fr,2.8fr),fill:(x,y)=>if y==0 {paper},
  [*问题*],[*数值*],[*精确含义*],
  [若有无穷多反例],[$>=1.56454$],[沿反例序列，$T_N$ 的下极限至少为此值。],
  [可用的充分条件],[$<=1.56$],[若全体偶数的上极限至多为此值，充分大的偶数都有解。],
  [本稿推出的上界],[$<10.073$],[采用标准分布定理与线性筛的上极限估计，不用 RH。])
#v(3pt)
*这里尚有实质差距。* 即使能说明典型的 $N$ 满足第二行，也可能恰好漏掉所有反例。第三行和第二行的比值只比较估计常数，不能解释成完成百分比。

== 一个不用枚举斜率对的恒等式
令 $b_q=A_q/(sigma B_q)$，$lambda_q=B_q/M$。由于 $theta<=L$，全部对角项对 $T_N$ 的影响至多 $L^2 sqrt(N)/(sigma^2 M)=o(1)$，其中 $M asymp N/L$ 见下一页。于是
$ T_N=sum_q lambda_q b_q^2+o(1)
   =(sum_q lambda_q b_q)^2 + sum_q lambda_q (b_q-sum_j lambda_j b_j)^2+o(1). $
这也揭示了判据的难处。它同时控制合数命中的平均水平和不同组的波动，不会凭平方自动降低证明难度。

#ch[08][另一条路 · 二][反例必须使多少合数组异常]
令 $omega$ 在本节表示 Buchstab 函数。写 $J(u)=u omega(u)$，则 $J(u)=1$（$1<=u<=2$），$J'(u)=J(u-1)/(u-1)$（$u>2$）。取
$ C_0=J(7)-1=2.930216 dots, quad D_0=4log(5/2)=3.665162 dots, $
$ U_0=4(1+integral_2^(5/2) (log(t-1))/t dif t)=4.186441 dots . $
第 11 页给出足以验证所有舍入数值的区间算法。

== 普通计数与对数加权计数
Buchstab 定理给出 $I$ 内没有小于 $z$ 的素因子的数共 $(J(7)+o(1))abs(I)/L$。扣除素数，得 $M=(C_0+o(1))abs(I)/L$。该渐近值已扣去了最小素因子 $q>sqrt(N/3)$ 的合数，它们只能是两个与 $sqrt(N)$ 同阶的素数相乘，只有 $O(N/L^2)$ 个。

这批边缘合数对加权计数也可忽略。固定这样的 $q$，在长约 $sqrt(N)$ 的区间对 $r,N-q r$ 同时用上界筛，得到 $O(sigma sqrt(N)/L^2)$ 对。再乘以 $O(sqrt(N)/L)$ 个 $q$ 及权上界 $L$，总计 $O(sigma N/L^2)$。

对 $m in I$ 上的序列 $theta(N-m)$，筛去 $m$ 的所有小于 $z$ 的素因子。Bombieri–Vinogradov 定理给出水平 $N^(1/2-epsilon)$，局部密度为 $1/(p-1)$（$p ∤ N$）及零（$p divides N$）。由 Mertens 定理，筛积为 $(1+o(1))sigma e^(-gamma)/(log z)$，$gamma$ 为欧拉常数。大于筛限且整除 $N$ 的素数对乘积的影响为 $1+o(1)$。

用线性筛，先固定 $epsilon$ 再令其趋零。筛参数趋于 $7/2$，下、上函数分别为 $(2 e^gamma log(s-1))/s$ 与 $(2 e^gamma)/s (1+integral_2^(s-1) (log(t-1))/t dif t)$。因此
$ D_0-o(1) <= F_N + (sum_q A_q)/((sigma abs(I))/L) <= U_0+o(1). $

== 代回第 8 页
柯西不等式给出 $F_N >= D_0-C_0 sqrt(T_N+o(1))-o(1)$。因此若 $F_N=0$，就必须有 $T_N>=(D_0/C_0)^2-o(1)$。反过来若 $limsup T_N<=1.56$，则 $liminf F_N >= D_0-C_0 sqrt(1.56)>0.005$。这些极限只沿偶数取。

#boxit[*第一道检验。* 反例序列还必须满足 $sum_q lambda_q b_q >= D_0/C_0-o(1)>1.2508$。这涉及平均值。使用平方平均的目的，是把未证输入完全写为不相同的两条反射式同时命中的次数。]

#ch[09][另一条路 · 三][单组上界怎样从大筛得到]
令 $u=(log q)/L$，$X=N/q$。我们需要一致估计
$ b_q<=4/(1-u)+o(1)<=8+o(1). $
若 $q divides N$ 则显然。否则 $B_q gg X/L$，因为区间 $I/q$ 内的素数均为合格候选。以下核实粗糙数集合 $D_q$（每个素因子都不小于 $q$） 的算术级数分布，避免直接把素数版定理套在合数上。

== 粗糙数在算术级数中的分布
对任意固定 $epsilon,A>0$，置 $D=X^(1/2-epsilon)$。有
$ sum_(d<=D) max_(gcd(b,d)=1) abs(
 \# {r in D_q : r equiv b " mod " d} - B_q/phi(d))
 ll_(epsilon,A) X/(log X)^A . $
按素因子数分组，每个因子都不小于 $q>=X^(1/7)$，共至多 7 个。单素数项用 Bombieri–Vinogradov。其余把有序素数乘积按重数 $k$ 除以 $k!$。这会低估有重复素因子的项。单模数、单既约类的此类项数至多
$ sum_(q<=p<=sqrt(X)) (X/(p^2 d)+1) ll X/(q d)+sqrt(X). $
对模数求和仍节省一个固定幂。把主项中与模数互素的计数换成全计数也无妨。损失至多 $sum_(d<=D) 1/phi(d) sum_(p divides d,p>=q) X/p ll X (log X)^2/q$。

== 有序卷积的误差
把一个素数因子与其他因子的乘积分开，二进分块后长度 $M_1 M_2 asymp X$，两者均 $gg q$。用特征正交，设导子 $f asymp F$，模数 $d=f v$。保留两个系数中与 $v$ 互素的限制。外层 $sum 1/phi(v)$ 只损失对数幂，内层有 $1/F$ 和对数因子。总乘积的区间限制用截断 Perron 公式分离，端点移到半整数，截断高度 $X^3$，每项误差 $O(X^(-2))$，变换的绝对积分只损失对数幂。

当 $F>(log X)^B$ 时，两次乘法大筛加柯西给出每块（略去固定次对数）
$ sqrt((F^2+M_1)M_1(F^2+M_2)M_2)/F
  ll X/F + X/sqrt(q) + F sqrt(X). $
$B$ 取足够大即可。小导子另行处理，不作 Perron 分离。固定其余因子，在素数变量上用 Siegel–Walfisz 定理，删掉整除 $v$ 的素数至多损失 $O(log X)$ 项。各块求和后仍有任意次对数节省。

#ch[10][另一条路 · 四][从单组界到全体平方平均]
对 $r in D_q$ 筛 $N-q r$，只用不整除 $N q$ 的素数。每个筛模给出一个既约剩余类，故可用第 10 页估计。线性筛取水平 $D$、筛限 $D^(1/2)$，参数 2 的上函数值为 $e^gamma$。此时乘积为 $(1+o(1)) sigma e^(-gamma)/(log(D^(1/2)))$，略去 $q$ 的修正是 $1+o(1)$。若需要固定次约数权，可与第 3 页一样用平凡界及柯西吸收。由 $theta<=L$，先固定 $epsilon$ 再让它趋零，即得
$ A_q <= (4/(1-u)+o(1)) sigma B_q. $

== 用最小因子的大小减少损失
直接把 $b_q^2$ 换成 $8 b_q$ 只能得到 $limsup T_N<=8 U_0/C_0$。令 $h=31/5$，$m(u)=4/(1-u)$。在 $0<=b_q<=m(u)+o(1)$ 上，凸性给出
$ b_q^2 <= h b_q + m(u)(m(u)-h)_+ + o(1). $
余项仅在 $u>1-4/h=11/31>1/3$ 有贡献。此时 $q^3>N$，所以 $D_q$ 中只有素数，$B_q=(1+o(1))abs(I)/(q(1-u)L)$。按 $q$ 求和，由素数定理分部求和，令 $v=u/(1-u)$，$v_0=h/4-1=11/20$，得到
$ E=integral_(v_0)^1 4(1+v)(4(1+v)-h) (dif v)/v
   = (16-4h)log(1/v_0)+(32-4h)(1-v_0)+8(1-v_0^2). $
第 8 页的平均恒等式与第 9 页上界于是给出
#boxit[
 $ limsup_(N->infinity, 2 divides N) T_N <= (h U_0+E)/C_0 <10.073 . $
  若有无穷多反例，沿它们有 $sum lambda_q b_q >= D_0/C_0-o(1)$。结合单组上界 8，$b_q>1.2$ 的组至少占总权的 $(D_0/C_0-1.2)/6.8-o(1)>0.007$。权重是每组的候选合数数目，不能直接换成素数 $q$ 的个数。
]
== 怎样检查常数
由递推在每个开单位段内有 $J(u)<=u$、$abs(J')<=1$、$abs(J'')<=2$，故 $(J(u)/u)''$ 的绝对值至多为 6。跨一个网格长 $h'$ 的梯形积分误差不超过 $(h')^3/2$。程序取步长 $10^(-5)$，在整数点分段，以整数定点向外舍入。对数用反双曲正切级数，$U_0$ 的积分把 $log(1+t)/(2+t)$ 在 $0<=t<=1/2$ 展开，各系数绝对值不超过 1。

#ch[11][反向检验][对这两条路线，常规整除统计缺了什么]
这是一组针对本稿的奇偶障碍检验。设 $lambda(m)=(-1)^(Omega(m))$，其中 $Omega$ 按重数计素因子个数。将 $theta(N-m)$ 暂时换成两组非负权重
$ a^(±) (m)=sigma w_(N)(m)(1 plus.minus lambda(m)), quad
 w_(N)(m)=bold(1)_(gcd(m,N)=1) product_(p divides m,p ∤ N) (p-1)/(p-2). $
对素数 $m in I$，正号权一律为零，负号权除至多一个例外外约为 $2sigma$。可是在每个固定 $epsilon>0$ 下，对所有 $d<=N^(1-epsilon)$ 且 $gcd(d,N)=1$，两组都满足
#boxit[
 $ sum_(m in I,d divides m) a^(±) (m)
  = abs(I)/phi(d)+O_(epsilon,A)(N/(d L^A)) $
  其中 $A$ 可任意大。若 $d$ 与 $N$ 不互素，两组都为零。这里只比较模数整除 $m$ 的统计，没有要求所有剩余类都匹配。
]
== 验证
定义仅支撑在无平方因子数上的乘法函数 $alpha$。当 $p divides N$ 时 $alpha(p)=-1$，否则为 $1/(p-2)$。写 $m=d k$，则
$ w_(N)(d k)=w_(N)(d) sum_(b divides k, gcd(b,d)=1) alpha(b). $
置 $X=N/d$。有 $sum abs(alpha(b))/b ll (log L)^(O(1))$，而 $sum abs(alpha(b))/sqrt(b)<=N^(o(1))$。后一界来自 $p ∤ N$ 上的绝对收敛以及 $sum_(p divides N) 1/sqrt(p)=o(L)$。于是 $b>sqrt(X)$ 的尾部用平凡计数就节省了固定幂。

对较小的 $b$，普通项按长度除以 $b$ 计数。带符号项用 $lambda$ 的完全乘法性和 $sum_(j<=y)lambda(j) ≪_A y/(log y)^A$，此式由 $lambda(n)=sum_(k^2 divides n)mu(n/k^2)$ 和经典莫比乌斯和界推出。因为 $X/b>=sqrt(X)$，对数节省一致。最后
$ sigma w_(N)(d) product_(p ∤ d)(1+alpha(p)/p)=d/phi(d). $
这证明了两组整除统计的估计。

== 为什么三素数条件能识别这个对照组
在第 2 页的第一块 $Y=N^a$ 取 $r,s$ 都是互异且不整除 $N$ 的大素数，$q$ 亦为素数。则 $r q,s q$ 都有两个素因子。除去整除 $N$ 的少数 $q$，两项正号权都约为 $2sigma$。它们的乘积是基准 $sigma^2$ 的约 4 倍。对这些素数斜率，第 6 页同样的平均论证使局部预测仍为 $sigma^2$，所以正号模型通不过 $K=1.6$ 的检验。该模型不是真正的素数序列。

#ch[12][复核与资料][最后究竟还缺什么]
*第一条路缺第 2 页的 $HH$。* 它要求一族三条线性式同时取素数时的平均超额可控。关键是对每个目标 $N$ 都要一致。第 7 页的柯西步骤没有给出这个上界。要求三条线性式的代价，不能用常数从 1 放宽到 1.6 的变化单独评估。

*第二条路缺第 8 页的 $T_N$ 上界。* 它允许把所有组汇总，但组内同时出现两次素数的相关性仍在。第 10 页的分布定理只控制单个线性式。把同一组内的两次事件当成独立事件会抹掉这个困难。

*即使解决任一条路，仍有有限起点问题。* 两条条件性结论都只适用于充分大的偶数。要和已有的有限验证衔接，需要把常数和阈值做成有效界，并覆盖两者之间的全部范围。

== 如何复算
#boxit[
  #text(font:monof,size:10pt)[#raw("python verify_individual.py")]
  #v(5pt)
  Python 3.9 及以上版本，只用标准库。程序用分数、整数平方根、带尾项的级数和区间递推复查数值。另核对了局部因子、斜率平均及截断恒等式的有限实例。数值检查不包括两条未证条件和无穷估计。
]
== 依据及与前文的区别
*线性式的转换。* #citeurl("https://hexagonmath.org/pdf/2612.07812v1")[Yueer Yang，2026 年 12 月 24 日预印本] 用一侧素数对上界处理二元问题。本稿借用了固定一个乘法变量、再取二次矩的想法。这里按最小素因子分组，用非负平方权或直接用粗糙数，保留 $q$ 的素数条件。

*分布与筛法。* #citeurl("https://people.math.harvard.edu/~landesman/assets/analytic-number-theory-notes.pdf#page=81")[Landesman 讲义，第 13、14 节] 给出 Bombieri–Vinogradov 与乘法大筛背景。线性筛的微分方程与假设可查 #citeurl("https://arxiv.org/pdf/1811.03008#page=14")[Merikoski，第 3 节]，粗糙数的渐近式见 #citeurl("https://arxiv.org/pdf/1603.07212#page=3")[Buchstab 函数与筛余计数]。第 10 页写出了本稿所需的卷积版估计。

*筛法的奇偶障碍。* 参见 #citeurl("https://terrytao.wordpress.com/2014/11/21/a-general-parity-problem-obstruction/")[Tao 关于奇偶障碍的讨论]。第 12 页的构造针对 $m$ 的整除统计，不能据此断言所有可能的方法均无效。
#v(7pt)
#boxit[*最直接的下一步。* 先处理 $N^(1/3)<q<=sqrt(N/3)$。这时余因子 $r,s$ 本身都是素数，且 $sum B_q/M$ 在该范围趋于 $(log 2)/C_0$。这可由第 11 页相同的分部求和得到。这一段约占 23.7% 的候选权重，适合检验新方法，但即使拿下这一段也还需控制其余部分。]

#tiny[研究记录截至 2026 年 12 月 29 日。数值和推导是本次探索的工作结果，未主张学界优先权。]
