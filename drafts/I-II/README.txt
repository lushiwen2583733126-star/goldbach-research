哥德巴赫研究笔记  |  2026 年 12 月 29 日

两篇草稿均未经独立同行审查。没有证明强哥德巴赫猜想。
individual.typ 是指定偶数的两条充分条件。第 2 页与第 8 页的核心输入未证。
goldbach.typ 是假定 RH 的短区间推导，不能推出每个偶数都可表示。
两篇可分别阅读，第二篇不依赖第一篇，第一篇也不依赖第二篇。

在解压目录用 Python 3.9 或以上版本复算，不需要第三方包。
python verify_individual.py
python verify_goldbach.py --self-test --cross-check

两套检查只核验有限数值和选定恒等式，不核验整份分析证明。
第一套的 T 由同组两次命中的异项定义，1.56 是充分目标，10.073 是草稿推导的上界。
第二套的 0.453 是充分大的实数上的区间长度系数，绝不是逐点结论。

如要改动正文，可用 Typst 0.15.2 编译两个 .typ 文件。图形已内嵌。
本次排版用 Noto Serif SC、Noto Sans SC、Consolas 及 Typst 自带数学字体。
typst compile individual.typ
typst compile goldbach.typ
