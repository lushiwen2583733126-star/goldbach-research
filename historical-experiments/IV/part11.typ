#pg[A11　/　原反例与带符号判据][重数、负权和三素因子区域]
令 $lambda(m)=(-1)^(Omega(m))$，按重数计。旧模型
$ a_N^±(m)=sigma bold(1)_((m,N)=1) (1±lambda(m)) product_(p divides m,p ∤ N) (p-1)/(p-2) $
满足 (E)。确切地，把 $1±lambda$ 外的乘法部分（去掉 $sigma$）记为 $w_N$，令 $alpha=mu*w_N$。它只支撑于平方自由数，$alpha(p)=-1$ 或 $1/(p-2)$，分别对应 $p divides N$ 或 $p ∤ N$。若 $(d,N)=1$，则
$ w_N (d k)=w_N (d) sum_(b divides k,(b,d)=1)alpha(b), quad
 sigma w_N (d) product_(p ∤ d)(1+alpha(p)/p)=d/phi(d). $
以 $Y=N/d$ 分割 $b<=sqrt(Y)$。小项用 $lambda$ 的完全乘法性及莫比乌斯和的任意对数节省。大项用 $sum abs(alpha(b))/sqrt(b)<=N^(o(1))$，误差 $ll Y^(3/4)N^(o(1))$。故逐模误差 $ll Y/L^A$，求和仍可。正号在素数上为零，负号给 $F_N arrow.r 2$，A10 两端均达到。它们并未给出真素数的下限。
 
== 第三稿第 20–23 页
恢复真素数权。以下固定 $a=0.115,b=0.357$。记 $j(m)=sum_(N^a<=p<N^b)nu_p (m)$，$nu_p$ 为重数，定义
$ W(m)=bold(1)_(P^-(m)>=N^a)(1-j(m)/2), quad
 (B_N,LL_N)=1/(sigma X_0) sum_(m in I)theta(N-m)W(m)(1,lambda(m)). $
$B_N-LL_N$ 只保留奇数重数项。每个素数贡献 2。合数若有至少五个因子，因 $3b>1$，至多两个因子达到 $N^b$，故权非正。三因子项仅 $j=1$ 时为正，系数为 1。令 $Q_N$ 为这些命中的归一化总量。得到精确不等式
$ 2F_N>=B_N-LL_N-Q_N . $
负权若直接换成绝对值，会破坏这个推论。重数在逐项不等式中必须保留。估主项时平方倍数总计 $O(N^(1-a)L)$，可以另算。
 
按 A8 上筛每个标记 $p$ 后的余因子至 $N^a$，以 $b_0 (v)=b(v)$（$v<=1/4$）或 $1/2-v$（其后）记剩余水平。后一段使用普通 BV 和线性上筛。三因子 $p r s$ 满足 $N^a<=p<N^b<=r<=s$。写 $v=log p/L$，$w=log r/L$。普通质量除以 $X_0$ 后的极限为
$ V=integral_a^(1-2b) (dif v)/v integral_b^((1-v)/2) (dif w)/(w(1-v-w)) =
 integral_a^(1-2b) log((1-v-b)/b)/(v(1-v)) dif v. $
用短边 $p$（指数至多 0.286）可直接得到 $Q_N<= H_* V+o(1)$。故旧余量为
$ D(a)-R-H_* V=0.047214094632 dots, quad R=1/2 integral_a^b G(b_0 (v)/a)/(v b_0 (v)) dif v. $
