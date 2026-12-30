#pg[C6　/　局部构造与等差数列][粗糙数模型怎样通过整除与分布检验]
先固定一个偶数 $N$，在 $N/2<j<N$ 写 $m=N-j>=1$。令 $l=log log N$，
$ z=exp(l^2), quad R=exp(l^5), quad P_z=product_(p<=z)p, quad V_z=phi(P_z)/P_z. $
取期望权
$ a_± (j)= V_z^(-1) bold(1)_((j,P_z)=1) bold(1)_((m,N)=1)(1±lambda(m)). $
由 Mertens 公式，$0<=a_± ll l^2<log j$（充分大时）。小于等于 $z$ 的 $p divides N$ 已被第一重筛排除。其余 $p divides N$ 的排除对全频率只花费 $O(l^2 N L/z)$。在既约模 $h$ 的级数中，$p divides h$ 时无损，其他至多花费 $O(l^2 L(N/(z h)+1))$。在 $m=d k,(d,N)=1$ 时同理。
 
将 $bold(1)_((j,P_z)=1)$ 容斥至 $k=floor(l^2)$ 阶。截断项和相邻阶的模数 $r$ 均 $<=z^(k+1)<=R$。误差点态由相邻阶素因子组合数控制，加权密度至多
$ V_z^(-1) (sum_(p<=z)1/p)^(k+1)/(k+1)! ll_A L^(-A). $
在 $j equiv b " mod " h$、$(b,h)=1$ 上只计 $(r,h)=1$，每项计数为长度除以 $r h$ 加 $O(1)$。在 $m=d k'$ 上只计 $(r,d)=1$，每项按 $N/(d r)$ 同样估计。因 $R=N^(o(1))$，全部端点代价可加。无符号主因子分别为 $h/phi(h)$ 或 $d/phi(d)$，这里已把超过 $z$ 的约数因子补回，相对误差 $O(L/z)$。
 
== 所需的刘维尔分布引理
对 $Y$ 趋于无穷，任意固定 $A,eps>0$，有
$ sum_(h<=Y^(1/2-eps)) max_(b " mod " h) max_(T<=Y) abs(sum_(n<=T,n equiv b " mod " h)lambda(n)) ll Y/(log^A Y). $
先证既约类。取 $U=Y^kappa$，$0<kappa<eps/4$。令 $s$ 为完全平方数的指示，$bold(1)$ 为常数 1。由 $lambda=mu*s$、$lambda*bold(1)=s$ 得精确恒等式
$ lambda=lambda_(<=U)+mu_(<=U)*s-mu_(<=U)*lambda_(<=U)*bold(1)+lambda_(>U)*(mu_(>U)*bold(1)). $
对第二项按总项数 $O(sqrt(Y U))$ 逐模估计即可。第三项需减既约类平均，固定前两因子后自由变量的误差 $O(tau(h))$，故可加。最后一项两边都大于 $U$，A4 的乘法大筛证明照用，小导子在 $lambda$ 一边取 Siegel–Walfisz。各项的既约类平均须先合回整条 $lambda$ 再估计。
