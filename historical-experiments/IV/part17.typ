#pg[C1　/　第三稿第 13–16 页][复核旧主弧与次弧的量词]
写 $X<N<=2X$，$L_X=log X$，$P=L_X^k$。第三稿先取 $q<=sqrt(X)/L_X^B$，$q ∤ N$，写 $N=q l+b$、$Y=X/q$。原主弧围绕 $a/d$，$d<=P$，半径 $P/Y$。两条和分别关于 $j$ 和 $r$，系数为 $theta(q j+b)$ 及 $r in I/q$、$P^-(r)>=q$ 的指示。
 
对第一条按模 $q d$ 的剩余类展开，以 $q j+b$ 代换 $j$，得到相位 $e(-a b overline(q)/d)$ 及因子 $q mu(d)/(phi(q)phi(d))$。第二条以粗糙数 Siegel–Walfisz 得 $mu(d)/phi(d)$。再乘 $e(-l a/d)$，对 $a$ 求和，给出 $c_d (N overline(q))=c_d (N)$。BV 取前缀最大值，$B$ 必须在 $k$ 和所需精度之后选。统一误差求一次矩时用 $lambda_q/B_q ll L_X/X$，二次矩再用固定对数幂上的平凡界。扩弧误差除以组质量为 $O(sqrt(L_X/P))$。
 
== 截断的奇异级数
记 $c_d (N)=sum_(a " mod " d)^* e(a N/d)$，星号表示既约剩余类。欧拉乘积给
$ sum_(d>=1) mu(d)^2 c_d (N)/phi(d)^2=sigma, quad sum_(d>=1) mu(d)^2 abs(c_d (N))(1+log d)/phi(d)^2 ll sigma log L_X. $
$p ∤ N$ 的部分绝对收敛，$p divides N$ 的对数代价由 $sum_(p divides N) (log p)/p ll log L_X$ 控制。故逐点的相对尾部是 $O(1/k)$，要先固定 $k$，再取 $X$ 上极限，最后令 $k$ 增大。在 $N$ 上平均时，$abs(c_d (N))<=(d,N)$，$sum_(N<=2X)(d,N)<=2X tau(d)$。故绝对尾部平均 $ll P^(-1/2)$，允许对几乎所有目标取得任意预定的对数精度。
 
== 旧的次弧平方和
分 $O(L_X^Z)$ 段冻结 $I/q$，全计数归一化误差 $O(L_X^(2-Z))$，固定段的次弧平方和对 $l$ 用 Parseval，再对 $b$ 求和。若粗糙数次弧一致界为 $Y/L_X^H$，归一化加权平方和为 $O(X L_X^(Z+4-2H))$。由固定段主项和移动主项的统一控制可回到原区间。不能冻结相位里的 $N$。选 $Z,H,k,B$ 后，右端缺失组仍有 $O_B ((log L_X)/L_X)$ 的质量。故旧论证的误差量级成立。
 
#info[若 $z_q$ 为第三稿归一化次弧积分，则按上述迭代极限，$T_N=1+2sum lambda_q z_q+sum lambda_q z_q^2+o(1)$。仅控制能量至 $0.062$ 已足以过 1.56。要求交叉项加能量不超过 0.56，恰好把原目标改写了一遍。]
