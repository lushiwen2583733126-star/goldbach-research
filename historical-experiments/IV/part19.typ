#pg[C3　/　新的平均估计][回到整数轴，把大模数组也保留下来]
#info[
*命题。* 对任意固定 $A,B>0$，除 $O_(A,B)(X/L_X^A)$ 个偶数外，
$ T_N=1+O_(A,B)(L_X^(-B)), quad X<N<=2X. $
本页与下页不调用 A5。实际证明的是 $sum lambda_q abs(b_q-1)^2$ 也能取得任意固定的对数节省。]
 
取 $chi$ 为固定光滑函数，支撑在 $(1/4,2)$，在 $[1/2,4/3]$ 等于 1。令
$ S(alpha)=sum_n theta(n)chi(n/X)e(n alpha), quad V(beta)=sum_n chi(n/X)e(n beta), $
$ R_(q,J)(gamma)=sum_(r in J,P^-(r)>=q)e(r gamma), quad Y=X/q. $
于是 $A_q$ 是 $S(alpha)R_(q,I/q)(q alpha)$ 的第 $N$ 个系数。此处直接对整数 $N$ 作傅里叶分析。只要 $q r in I$ 就有 $chi((N-q r)/X)=1$，所以并未改权。
 
== 第一类频率　公共主弧
令 $P=L_X^k$，取 $alpha=h/d+beta$，$(h,d)=1$、$d<=P$、$abs(beta)<=P/X$。对全部原组 $q>P$。在 $J$ 为 $I/q$ 或同尺度子区间时，Siegel–Walfisz 给出
$ S(alpha)=mu(d)/phi(d) V(beta)+O(X L_X^(-H)), $
$ R_(q,J)(q alpha)=mu(d)/phi(d) R_(q,J)(q beta)+O(Y L_X^(-H)). $
误差的 $H$ 可在固定 $k$ 后任取。第二式中 $q h$ 仍为既约分子。用 A4 的有序素数积证明，重复因子可忽略。总弧长 $ll P^3/X$。将主项积分补到整圆，利用
$ abs(V(beta)) ll_j X (1+X norm(beta))^(-j), $
其中 $norm(beta)$ 为到最近整数的距离。故每个既约分数的截尾在除以 $B_q$ 后为 $O_j (P^(1-j))$，可吸收全部分数。完整积分给 $B_q$。公共主弧最终贡献 $S_P (N)/sigma$ 加任意对数负幂误差（按 $sigma B_q$ 归一化）。
 
== 第二类频率　额外的原像
当 $q alpha$ 距既约 $a/d$ 至多 $P/Y$ 时，$alpha$ 距 $(a+h d)/(q d)$ 至多 $P/X$，$0<=h<q$。恰有一个分子能约去 $q$，对应公共主弧。其余约分后分母正是 $q d$。用 $E_q$ 表示这些额外区间去掉公共主弧后的并。不同 $q$ 的既约中心不会相同，因为 $q>P>=d$。全部分母 $<=sqrt(X) P$，不同中心的圆周距离至少 $1/(X P^2)$。所以每点同时落入至多 $O(1+P^3)$ 个 $E_q$。
