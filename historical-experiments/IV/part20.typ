#pg[C4　/　不舍弃右端组][对额外频率用覆盖次数，对其余频率用消去]
== 第三类频率
若 $q alpha$ 不在上述小分母弧内，Dirichlet 逼近给既约 $h/d$，$P<d<=Y/P$ 且误差至多 $1/d^2$。取整边界可将常数略作放宽。对任意所需的 $R>0$，先取 $k$ 足够大，则
$ abs(R_(q,J)(q alpha)) ll_R Y L_X^(-R). $
单素数用 Vaughan 界 $(Y/sqrt(d)+Y^(4/5)+sqrt(Y d))log^4 Y$ 后分部求和。多素数有序展开，按一个因子与剩余乘积分为长 $U,V$ 两串，$U V asymp Y$，$min(U,V) gg X^(1/7)$。对第一串用柯西，第二串差为 $h$ 时，第一串区间仍为区间。平方去掉固定对数幂后至多
$ U V(U+sum_(1<=h<=2V)min(U,norm(h q alpha)^(-1))) ll L_X Y^2 (1/U+1/V+1/d+d/Y). $
末式按连续至多 $d/2$ 项分块，用间距 $>=1/(2d)$。重复因子总量 $ll Y/q$ 足够。
 
== 在所有组上合并
将 $N$ 分为 $O(L_X^Z)$ 段，每段把 $I/q$ 冻结为段首的 $J$。端点差 $O(Y/L_X^Z+1)$。完整命中数除以 $sigma B_q$ 的变化 $ll L_X^(2-Z)$，公共主项也只改变 $O(L_X^(1-Z))$。因此只需对冻结的两类非公共频率求均方。取 $X^(1/7)<=q<=sqrt(X)$ 的所有素数作上包络，对实际组 $lambda_q ll 1/q$，$B_q gg Y/L_X$。
 
固定一段，在每个 $q$ 上把 $N$ 的平方和延到全部整数，用 Parseval。额外原像对归一化平方误差的贡献至多
$ ll L_X^2 sum_q 1/q integral_(E_q) abs(S(alpha))^2 dif alpha
 ll L_X^2 X^(-1/7)(1+P^3) integral_0^1 abs(S(alpha))^2 dif alpha. $
这里仅用 $abs(R_(q,J))<=O(Y)$。第三类贡献 $ll L_X^(2-2R)(sum_q 1/q) integral abs(S)^2$。有 $sum_q 1/q=O(1)$，$integral abs(S)^2 ll X L_X^2$。乘上段数，先取 $Z$ 再取 $R,k$，两项都可控制在任意预定的 $X L_X^(-H)$ 以内。结合 C1 中的平均级数尾部和马尔可夫不等式，即证所述组平方误差。用 A1 的对角界和柯西即得 $T_N$ 的结论。
 
#info[这个证明只用了 $S$ 的平方积分界和小分母近似。因此若固定权列 $f(n) ll log(2n)$ 满足对任意固定 $A$，$sup_alpha abs(sum_(n<=X)(f(n)-theta(n))e(n alpha)) ll_A X/(log^A X)$，由分部求和，结论对换成 $f$ 的二阶矩也成立。下一组反例将用到这点。]
