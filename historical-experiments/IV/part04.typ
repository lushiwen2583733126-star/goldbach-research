#pg[A4　/　第三稿第 3–4 页][任意选组的统一性与经典界]
设 $E$ 是任意一批素数 $q$，可以事后依赖所有 $A_q$。用 $a_j$ 表示 $j=q r$、$q in E$、$r in D_q$ 的指示，$X_E=sum_(q in E) B_q$。下式对所有 $E$ 用同一个误差界，
$ sum_(d<=N^(1/2-eps)) max_((h,d)=1) abs(sum_(j equiv h " mod " d)a_j-X_E/phi(d)) ll_(eps,A) N/L^A . $
先用互素总量，再换回 $X_E$。所付代价至多 $sum_(d<=sqrt(N)) phi(d)^(-1) sum_(p divides d,p>=N^(1/7)) N/p ll N^(6/7)L^2$。
 
== 大导子和小导子必须分开
将模数写成 $d=f v$，$f>1$ 为本原导子。保留 $(q r,v)=1$ 两个单变量条件。在二进块 $q asymp Q,r asymp R,f asymp W$，$Q R asymp N$。大导子时用两次截断 Perron 分开乘积区间和 $q<P^-(r)+1/2$，前一条件也把端点放在半整数。实部 $1/L$、高度 $N^4$ 足使逐项误差 $O(N^(-3))$，绝对积分只损失对数幂。两次乘法大筛再作柯西，按 $1/phi(v)$ 求和，去掉固定对数幂后为
$ sqrt((W^2+Q) Q (W^2+R) R)/W ll N/W+ N/sqrt(min(Q,R))+ W sqrt(N). $
取 $W>L^B$、$B$ 足够大。任意选组只出现在短边的模长至多 1 的系数中。
 
小导子时固定 $q$，将 $r$ 写成有序素数积再除以阶乘。每个 $q$ 的重复因子计数 $ll R/q$。固定前面的素因子，最后一颗素数在下限至少为 $q$ 的区间中。对非主本原特征用 Siegel–Walfisz。删除整除 $v$ 的素数至多损失 $O(L)$ 项。其余变量按倒数求和，再求小导子、$v$，仅损失固定对数幂。这里没有对 $E$ 要求素数定理。
 
== 从一次超额到平方
对 $N-j$ 作半水平上筛可得 $sum_(q in E)B_q b_q<=4X_E+o(X_0)$。取 $E={q:b_q>4}$。由 A2 的单组一致界，平方超额也可忽略。对 $5<=t<=6$ 的组，固定 $q$ 后就 $m/q$ 筛到 $q$，对 $q d$ 合用 BV。令 $s=(t-1)/2$，则下、上限制是
$ ell_0=ff(s)/omega(t), quad k_0=FF(s)/omega(t), quad ell_0+k_0<=4. $
末式由 $omega(t)>=1/2$ 和 $J(s)<=s$ 得出。其余组取 $ell_0=0$。上下越界均指按 $lambda_q$ 加权的一次误差趋零，下文相同。用弦界 $b^2<=4b-ell_0 (4-ell_0)$、$integral_5^6 ell_0 omega dif t=U_0-4$，
#info[$ limsup T_N <= (16+integral_5^6 ell_0^2 omega dif t)/C = 5.48670597636 dots . $]
