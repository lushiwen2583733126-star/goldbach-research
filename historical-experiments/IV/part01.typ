#pg[A1　/　独立重建][从有限恒等式到逐点判据]
令偶数 $N$ 趋于无穷，$L=log N$，$I=(N/3,N/2]$，$X_0=abs(I)/L$，$abs(I)=N/6$ 取实长度。记 $theta(n)=(log n)bold(1)_(n in PP)$，只在素数上取值。所有素因子均按正整数的通常分解定义。设
$ sigma=product_(p divides N) p/(p-1) product_(p ∤ N) (p(p-2))/(p-1)^2,
quad F_N= (sum_(m in I ∩ PP) theta(N-m))/(sigma X_0). $
这里 $sigma gg 1$，至多为 $O(log log N)$。局部因子来自在模 $p$ 的既约类中排除一个剩余类，再除以 $1-1/p$。当 $p divides N$ 时，没有额外排除。故 $p=2$ 的因子是 2。

在 $N^(1/7)<=q<=sqrt(N/3)$ 的素数上定义
$ D_q={r:q r in I, P^-(r)>=q}, quad B_q=abs(D_q), quad A_q=sum_(r in D_q)theta(N-q r), $
$ M=sum_q B_q, quad b_q=A_q/(sigma B_q), quad lambda_q=B_q/M, quad m_1=sum_q lambda_q b_q. $
空组略去。$P^-$ 表示最小素因子。允许 $q divides r$。只要 $q divides N$ 就有 $A_q=0$。按 *有序*、不同的 $r,s$ 计算原二阶矩，记 $D_"diag"$ 为对角扣除量。
$ T_N=1/(sigma^2 M) sum_q 1/B_q sum_(r,s in D_q,r!=s) theta(N-q r)theta(N-q s). $
#info[
$ T_N=m_1^2+Var_lambda (b)-D_"diag", quad
D_"diag"=1/(sigma^2 M) sum_q (sum_(r in D_q) theta(N-q r)^2)/B_q. $
$ 0<= D_"diag" <= (L^2 sqrt(N))/(sigma^2 M). $
令 $S(a)$ 为 $m in I$、$P^-(m)>=N^a$ 上 $theta(N-m)$ 之和除以 $sigma X_0$。精确地，
$ S(1/7)=F_N+(M/X_0)m_1+E_N, $
其中 $E_N$ 只含最小素因子大于 $sqrt(N/3)$ 的合数，且 $E_N>=0$。]
这些式子只需展开平方并按最小素因子作不交分割。边缘合数恰有两个素因子，均与 $sqrt(N)$ 同阶。固定较小者，对较大者 $r$ 和 $N-q r$ 作二维上界筛，得 $O(sigma sqrt(N)/L^2)$ 对。再乘 $O(sqrt(N)/L)$ 个 $q$ 和权上界 $L$，即 $E_N=O(1/L)$。仅用普通计数 $O(N/L^2)$ 再乘 $L$ 会损失这个节省。
 
下页证明 $M/X_0 arrow.r C$。所以只要 $S(1/7)>=D-o(1)$，就有
$ F_N>= D-C sqrt(T_N)-o(1). $
这里可用下一页的 $b_q=O(1)$。$F_N>0$ 保证有表示，$F_N=0$ 只说明本窗口缺解。强猜想的反例一定满足后者。
