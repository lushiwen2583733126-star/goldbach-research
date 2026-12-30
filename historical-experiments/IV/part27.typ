#pg[D1　/　把交叉项放回上同调][用分离的光滑函数精确读出带符号和]
本页与 D2 是独立的条件性对接。采用 OpenAI《Synthetic arithmetic cohomology I》2026 年 12 月 25 日版定理 1.3、2.8、定义 5.9、推论 5.10 的陈述及其谱假设。只取基域有理数、平凡伽罗瓦群。以下不把该系列的黎曼假设论证视为已独立通过，A 至 C 完全不依赖本页。
 
对实光滑紧支撑函数 $p$ 记 $mu(p)=integral p(t)dif t$，$nu(p)=integral e^t p(t)dif t$。当 $p>=0$，选择双轴除子 $D_p=(mu(p)[infinity],0[infinity];-p)$，第一个调整宽度为零。按该文陈述，
$ E(p)=ell H_"arith"^1 (D_p)=1/2 sum_rho abs(integral p(t)e^(rho t)dif t)^2, $
其中 $rho$ 计 ζ 非平凡零点及其重数。令 $D(p,q)=E(p+q)-E(p)-E(q)$。后面只对非负函数取长度，带符号差放在外面做。
 
== 制造与平移相配的局部函数
取 $h=1/(20N)$。取非负光滑函数 $phi$ 支撑于 $(-1,1)$ 且积分为 1，另取 $0<=psi<=1$ 支撑于 $(-2,2)$、在 $[-1,1]$ 上等于 1。记 $c_j=lambda(N-j)W(N-j)$，对 $j in N-I$ 定义
$ p(t)=e^(-t) phi(t/h)/h, quad q_± (t)=sum_j (±c_j)_+ psi((t-log j)/h). $
两组函数各与 $p$ 支撑分离，且 $nu(p)=1$。在推论 5.10 中，正向位移 $log n$ 的有限处质量为 $Lambda(n)$，负向位移不贡献。因为相邻整数对数间距大于 $3h$，严格有
$ integral e^t p(t)q_± (t+log n)dif t=(±c_n)_+ $
（区间外 $c_n=0$）。无穷处正向位移密度为 $1/(1-e^(-2u))$，在此支撑上有界，合计 $O(h sum abs(c_j))=O(1/L)$。
 
于是令 $q=q_+-q_-$、$D_N=D(p,q_+)-D(p,q_-)$，推论给出
#info[
$ sum_j c_j Lambda(j)=mu(p)nu(q)+nu(p)mu(q)-D_N+O(1/L). $
左端去除高次素数幂只付出 $O(sqrt(N) L^2)$。两次的 $E(p)$ 相消，剩下四个上同调长度。它需要估计长度的混合差，逐个知道长度非负还不够。]
