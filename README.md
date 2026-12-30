# Goldbach Research Notes | 哥德巴赫研究笔记

An open collection of five AI-assisted mathematical research drafts (December 2026), computational certificates, independent cross-checks and exploratory experiments on the binary Goldbach problem.

**The strong Goldbach conjecture is NOT proved here.** These are research drafts, not peer-reviewed or fully formalized proofs. The author invites independent verification and correction. All analytic claims, external theorem applications and novelty remain subject to specialist review. AI tools (Codex and Kiro, the latter identified in its session as Claude Opus 5.5) substantially contributed to the calculations, writing and review; cross-model checks are not a substitute for independent mathematical peer review.

## Contents / 阅读顺序

| Draft | Subject | Status |
|---|---|---|
| [I](drafts/I-II/goldbach.pdf) | Short-interval candidate coefficient 0.453 under RH | Numerical certificate cross-checked; key analytic steps require review. Not a pointwise Goldbach result. |
| [II](drafts/I-II/individual.pdf) | Sufficient conditions for an individual even integer | Core inputs unproved. |
| [III](drafts/III/nextstep.pdf) | Least-prime-factor second moment and reflected primes | Conditional estimates and obstacles. |
| [IV](drafts/IV/goldbach-IV.pdf) | Refined sieve bounds, signed criteria and sparse surrogate models | Analytic details require review; effective cutoff not established. |
| [V](drafts/V/manuscript/goldbach-V-kiro.pdf) | Independent numerical audit, parity barrier and tightness | Cross-checks and finite tests; no proof of the conjecture or prior sufficient conditions. |

Read [V review](drafts/V/REVIEW.md), [research findings](drafts/V/RESEARCH.md) and [next steps](drafts/V/HANDOFF.md). The first draft's coefficient is a candidate for a narrower independent result; no claim of priority or fully established record is made. The fifth draft argues that the tested Type-I/sieve information alone cannot exclude a parity surrogate; a genuinely new parity-sensitive input remains necessary for that route. The surrogate is not a counterexample to Goldbach for true primes. Recent external formalization claims mentioned in the notes are not independently adjudicated here.

本仓库为 AI 辅助研究资料归档，欢迎独立检查或继续研究。第一稿为假定 RH 的短区间候选结果；第二至四稿为逐点充分条件与方法研究；第五稿重新计算常数、检验有限恒等式、指出奇偶障碍与当前门槛的局限。不能把有限数值检验、外部形式化声明或条件性推导理解为哥德巴赫猜想已证。

## Reproduction
Each draft includes editable Typst source and verification scripts. See [I–II](drafts/I-II/README.txt), [III](drafts/III/README-III.md), [IV](drafts/IV/README.md) and [V scripts](drafts/V/scripts/README.md) for commands, dependencies and limitations. Python 3.10+ is recommended (V needs NumPy); Typst 0.15.2 with suitable Chinese fonts builds the manuscripts. The checks validate finite calculations and selected identities, not the entire analytic proof. Historical experiments are superseded and provided for research continuity.

## License
Original code: MIT (see LICENSE). Original manuscript text, figures and research notes: CC BY 4.0 (see LICENSE-DOCUMENTS.md). External cited material is not relicensed or redistributed. No assertion is made of exclusive rights in purely machine-generated content. Attribute the repository and disclose the AI-assisted provenance when reusing material.
