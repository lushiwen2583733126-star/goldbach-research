# 复算脚本

Python 3.10+，依赖 numpy（测试环境：Python 3.14.7，numpy 2.6.0）。在本目录运行：

```text
python -B run_all.py          # 全部，约 7 分钟（N = 1e8 的部分需约 2 GB 内存）
python -B run_all.py --quick  # 跳过 1e8 与常数复算中的慢项
```

| 脚本 | 内容 | 与原稿的差别 |
|---|---|---|
| `sieve_cheb.py` | J、K（Buchstab 与平移 Dickman）、G、g、𝓕、𝒻；自适应 Gauss–Legendre；自检 | 原稿用有理 Taylor 模型；这里用 34 次 Chebyshev 分段与方法步 |
| `constants_independent.py` | 第二至第四稿的约 40 个常数 | I±、ΔQ 直接作二重/二维积分，不用原稿闭式 |
| `class_volumes.py` | 第 33 页的类体积 V_kj、Σh V、C_W；奇偶模型 a± 的全部极限；与第四稿筛界的一致性检验 | 原稿无此表 |
| `exponent_tests.py` | Lichtman 命题 5.2 四个条件的精确线性规划；A5/A7/B1/B3/B4 指数域；B3 的尖锐性 | 原稿 `check_regions.py` 枚举顶点；这里随机加对抗配置、求最大最小松弛 |
| `finite_N.py` | 真素数的精确有限 N 计算：F、S(a)、B、ℒ、Q、Z、T_N、类 D_kj 与含局部因子的 D̂_kj、奇偶模型 | 原稿无真素数的大 N 计算 |
| `bruteforce_check.py` | 纯 Python 试除，逐项对照 `finite_N.py`；第四稿 N=452、m=175 负面对照 | — |
| `draft1_check.py` | 第一稿证书：B 的分数精确积分、Ŵ ≥ 0 的二阶 Taylor 证书、几何因子与 C_* | 原稿用 Bernstein/de Casteljau 整数算法 |
| `theta0_sensitivity.py` | 经典余量对 Lichtman 命题中 θ 的敏感度（θ = 7/32 与 θ = 0） | 条件性参考，θ = 0 未确立 |
| `scan_N.py` | 连续偶数扫描：F、ℒ、2F+ℒ、Σh D̂、T 的分布、极值与超过门槛的个数。用法 `python -B scan_N.py 2000000 800`（约 90 秒），`python -B scan_N.py 20000000 200`（约 270 秒）；不在 `run_all.py` 中 | — |

所有结果是浮点计算（双精度），用作独立交叉检验，不是有理数证书。参考输出在 `../logs/`。
