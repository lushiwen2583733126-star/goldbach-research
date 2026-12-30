#pg[D6　/　后续研究][最值得继续验证的一条估计]
== 下一轮优先处理合数侧的同一条单边界
对 $2<=k<=8$，把 $m$ 唯一写成 $p_1 dots p_k$，$N^a<=p_1<=dots<=p_k$，保留 $m in I$。以 $j$ 表示小于 $N^b$ 的因子个数。定义
$ V_(k j)=1/X_0 sum_(m " 属于该类")1, quad
 D_(k j)=1/(sigma X_0) sum_(m " 属于该类")theta(N-m)-V_(k j). $
B5 的合数权恰为 $h_(k j)=2-j/2$（偶数 $k$）或 $j/2$（奇数 $k$）。素数定理和 C2 给出 $sum h_(k j) V_(k j) arrow.r 4.88215115661 dots$。因而一个有明确误差预算的单边目标是
#info[$ limsup_(N arrow.r infinity,2 divides N) sum_(k,j) h_(k j)D_(k j)<=0.0623. $]
若成立，便有 $limsup Z_N<4.9445$。这仍是未证的充分条件。优先研究 $k=2$ 的两个区间及其与 $k=3$ 的联合误差，因为半素数出现的权为 2 或 $3/2$，且 C5 正号模型保留了每个偶数重数项。只证明半素数一类的界不足以完成这个目标。各项均取绝对值也会丢掉 $k=6,8$ 处可用的负号。
 
建议先寻求反射素数与 $p_1 dots p_k$ 的双线性估计，直接利用反射数的真素数支撑。用 C5 的两列作否证测试。若论证只需全频率任意对数精度、半水平 BV 和目标整除信息，则它也会错误地排除正号模型。继续提高这些信息的固定对数精度不会解决这一点。
 
== 公开数学研究的使用范围
#cite("https://github.com/openai/math")[OpenAI 数学研究仓库] 对成果的验证程度有明确区分。D1–D2 使用的原文为 #cite("https://github.com/openai/math/blob/main/preprints/Synthetic-arithmetic-cohomology-I-Construction-and-Riemann-Roch-December-25-2026/paper.pdf")[Synthetic arithmetic cohomology I. Construction and Riemann–Roch]，第 4–5、23–26 页，以及 #cite("https://github.com/openai/math/blob/main/preprints/Arithmetic-tensor-geometry-December-11-2026/paper.pdf")[Arithmetic tensor geometry]，12 月 11 日仓库版，PDF 题页标 12 月 9 日，第 2–3 页。前一文依赖的 #cite("https://github.com/openai/math/tree/main/preprints/Artin-holomorphy-and-positive-interpolation-December-25-2026")[Artin holomorphy and positive interpolation] 未在此重证。仓库中的逆哥德巴赫问题讨论加法分解，也不提供上面的估计。
 
*最后的逻辑缺口。* B2 的二阶矩门槛、B5 的相关和门槛及本页的合数条件任选一条成功即可推出充分大时成立。它们无需同时完成。即使有了渐近正下界，仍须给出有效起点并把该点以下的范围与 #cite("https://doi.org/10.1090/S0025-5718-2013-02787-1")[已有的有限验证] 衔接。本稿没有这样的起点。
