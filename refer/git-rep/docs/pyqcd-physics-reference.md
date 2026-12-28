# PyQCD 参考索引

本文件只索引 PyQCD 子模块中的只读资料，不复制、不转排、不修改上游内容。

## 路径与来源

- 源码根：`refer/git-rep/PyQCD/`
- 上游参考根：`refer/git-rep/PyQCD/refer/`
- 上游 URL：<https://gitlab.itp.ac.cn/zhangxin8069/PyQCD.git>
- 当前检出：`c3a788c5484b57378e1ab7b65ade47f913ba645e`（2026-12-26 更新）
- 已吸收文档入口：`docs/pyqcd_reference/README.md`

## 本库便捷映射（只读）

仓库根下以下符号链接指向 PyQCD 内部参考树，便于从仓库根直接检索；链接本身不复制内容，
不得经其写入子模块，也不得递归跟随 `PyQCD/refer/` 中指向仓库外的历史链接：

| 仓库根路径 | 指向 PyQCD 内部路径 |
|---|---|
| `refer/donghx` | `refer/git-rep/PyQCD/refer/donghx` |
| `refer/huangcl` | `refer/git-rep/PyQCD/refer/huangcl` |
| `refer/sush` | `refer/git-rep/PyQCD/refer/sush` |
| `refer/zhangxin` | `refer/git-rep/PyQCD/refer/zhangxin` |
| `refer/git-rep/EasyDistillation` | `refer/git-rep/PyQCD/refer/git-rep/EasyDistillation` |
| `refer/git-rep/LQCD_Master` | `refer/git-rep/PyQCD/refer/git-rep/LQCD_Master` |
| `refer/git-rep/LQCD_Skills` | `refer/git-rep/PyQCD/refer/git-rep/LQCD_Skills` |
| `refer/git-rep/lamet-agent` | `refer/git-rep/PyQCD/refer/git-rep/lamet-agent` |

`refer/books/`、`refer/papers/` 是本库本地转排目录，不等同于上游
`refer/git-rep/PyQCD/refer/books/`、`refer/git-rep/PyQCD/refer/papers/`。

## 一级入口

| 路径（仓库根相对） | 内容 | 主要用途 |
|---|---|---|
| `refer/git-rep/PyQCD/refer/books/` | 4 部著作的英/中 LaTeX 与 PDF，共 670 个文件 | 格点 QCD、量子场论、禁闭与谱学 |
| `refer/git-rep/PyQCD/refer/papers/` | 91 个原始论文 PDF | 梯度流、OPE、LaMET、重整化、PDF/TMD 与数值结果 |
| `refer/donghx/` | 质子两点函数、OPE、梯度流胶子 PDF 历史代码 | flow-to-quasi、算符与关联函数对照 |
| `refer/zhangxin/` | 胶子 PDF 全流程、输入输出与分析框架 | 从场强到 Fourier、matching 和统计 |
| `refer/huangcl/` | Chroma 多步流水线、RK3、ratio、matching、拟合 | 流程和数值实现交叉核验 |
| `refer/sush/` | 蒸馏、Wick 收缩、重采样和谱学分析 | 收缩拓扑与统计基元 |
| `refer/git-rep/EasyDistillation/` | 蒸馏工具与参考分析 | 只读参考 |
| `refer/git-rep/LQCD_Master/` | 格点 QCD 参考实现 | 只读参考 |
| `refer/git-rep/LQCD_Skills/` | LQCD 参考技能/资料 | 只读参考 |
| `refer/git-rep/lamet-agent/` | LaMET 参考资料 | 只读参考 |
| `refer/git-rep/PyQCD/pyqcd/renorm/` | 胶子短距 OPE、ratio 核与 RGR/LRR | `_gluon_short_distance.py`、`_gluon_matching.py`（0.5.22 新增） |
| `refer/git-rep/PyQCD/pyqcd/analysis/` | bare-fit 时间窗/AIC/锚点/两态模型 | `_bare_fit.py`（0.5.22 新增） |
| `refer/git-rep/PyQCD/skills/` | PyQCD 领域技能与 onboarding | `pyqcd-gluon-renorm/references/gluon-short-distance.md` 等 |
| `refer/git-rep/PyQCD/docs/` | PyQCD 吸收报告与笔记 | `absorb_refer_20261225.md`（只读参考） |

## 主题映射

下表路径均为仓库根相对路径：`refer/zhangxin/`、`refer/huangcl/`、`refer/sush/`
是上表便捷映射；`refer/git-rep/PyQCD/refer/papers/`、`refer/git-rep/PyQCD/refer/books/`
等上游原始目录保持规范路径。

| 主题 | 优先资料 |
|---|---|
| 格点 QCD 基础 | `refer/git-rep/PyQCD/refer/books/INTRODUCTION_TO_LATTICE_QCD_latex/`、`refer/git-rep/PyQCD/refer/books/Quantum_Chromodynamics_on_the_Lattice_latex/` |
| Wilson/gradient flow | `refer/git-rep/PyQCD/refer/papers/Properties_and_uses_of_the_Wilson_flow_in_lattice_QCD_Luscher_2010.pdf`、`refer/git-rep/PyQCD/refer/papers/Perturbative_analysis_of_the_gradient_flow_in_non-abelian_gauge_theories_Luscher_Weisz_2011.pdf` |
| 胶子 OPE 与非定域算符 | `refer/git-rep/PyQCD/refer/papers/Accessing gluon parton distributions in large momentum effective theory.pdf`、`refer/zhangxin/gluon_pdf_full_workflow.py` |
| 准 PDF/LaMET | `refer/git-rep/PyQCD/refer/papers/Parton Physics on Euclidean Lattice.pdf`、`refer/git-rep/PyQCD/refer/papers/Parton Physics from Large-Momentum Effective Field Theory.pdf`、`refer/git-rep/PyQCD/refer/papers/Factorization Theorem Relating Euclidean and Light-Cone Parton Distributions.pdf` |
| 非局域算符重整化 | `refer/git-rep/PyQCD/refer/papers/A complete non-perturbative renormalization prescription for quasi-PDFs.pdf`、`refer/git-rep/PyQCD/refer/papers/A Hybrid Renormalization Scheme for Quasi Light-Front Correlations in Large-Momentum Effective Theory.pdf` |
| 胶子 TMD 与 CS 核 | `refer/git-rep/PyQCD/refer/papers/Nonperturbative Determination of Collins-Soper Kernel from Quasi Transverse-Momentum Dependent Wave Functions.pdf`、`refer/git-rep/PyQCD/refer/papers/Lattice-QCD Calculations of TMD Soft Function Through Large-Momentum Effective Theory.pdf` |
| 强子关联函数与谱学 | `refer/git-rep/PyQCD/refer/books/INTRODUCTION_TO_LATTICE_QCD_latex/chapters/sec17_correlators.tex`、`refer/git-rep/PyQCD/refer/books/INTRODUCTION_TO_LATTICE_QCD_latex/chapters/sec18_hadron_spectrum.tex` |
| Wick 收缩与蒸馏 | `refer/sush/_distillation/corr_wick.py`、`refer/sush/_distillation/corr_contraction.py` |
| 统计与拟合 | `refer/zhangxin/lsq_tools.py`、`refer/huangcl/_0xxx/fit_tools.py`、`refer/sush/_distillation/analyse.py`、`refer/git-rep/PyQCD/pyqcd/analysis/_bare_fit.py` |
| 胶子短距匹配 | `refer/git-rep/PyQCD/pyqcd/renorm/_gluon_matching.py`、`refer/git-rep/PyQCD/pyqcd/renorm/_gluon_short_distance.py`、`refer/git-rep/PyQCD/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md` |

## 使用边界

- 原始 PDF 和上游代码的版权、许可与可再分发条件以各地上游文件为准，未逐项核验的内容不得复制进主包。
- `refer/git-rep/PyQCD/refer/papers/` 没有项目级 `INDEX.md`；文件身份以上游路径和文件本身为准，不从文件名
  推断未经验证的版本。
- `refer/git-rep/` 中的子模块和部分符号链接可能指向仓库外路径；`refer/` 下的便捷映射
  仅用于只读检索，不得写入目标子模块。工具不得递归跟随指向仓库外的历史链接。
- `refer/books/`、`refer/papers/` 为本库本地转排，不能与上游同名目录或便捷映射混同。
- 历史代码中的集群绝对路径、旧轴序或一次性脚本只作为来源证据，不能直接当作可复现接口。
