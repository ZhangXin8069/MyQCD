# MyQCD（中文）

[English](https://gitlab.itp.ac.cn/zhangxin8069/MyQCD/-/blob/main/README.md) | **中文**

MyQCD 为 PyQCD 使用的格点 QCD 公式提供可执行审计。它把物理报告拆成
SymPy 可检查推导、来源注册表，以及独立的算符构建与费曼图层。参考库以只读
Git 子模块引入；GPL-3.0 或无许可证的上游内容一律不复制。

## 平台与运行时

| 项目 | 支持范围 |
|---|---|
| Python | 3.10+（当前测试基线：Python 3.12） |
| 核心依赖 | SymPy 1.12+ |
| 操作系统 | 纯 Python，跨平台（Linux、macOS、Windows） |
| 计算资源 | 默认仅需 CPU；无 GPU/MPI 依赖 |
| 文档构建 | Sphinx 7+、Read the Docs 主题 2+、MyST 解析器 2+（仅源码检出需要） |
| Lean 资产（可选） | 仅重编译 Lean 源码与 LaTeX 时需要 Lean 4.33.0 + mathlib v4.33.0 |

## 大方向

本库的大方向是使用严格的 Lean 推导加验证格点 QCD 或更多理论物理领域的形式化逻辑。
`myqcd.formalization` 已提供可执行的 Lean 4 推导链（组态→场强/传播子→两点函数→
有效质量→3pt 连通图/非连通图→裸矩阵元→顺序源/重子 3pt 与自旋-颜色收缩→有限系综
与物理极限代理→有限维外代数 Grassmann 模型与四变量高斯 Wick 定理及任意配对高斯归一化）及 Lean 自动
生成的 LaTeX，并提供真实数值关联函数数据的 JSON 契约；下方 SymPy 审计仍是更广范围
的基线，超出有限维/谱模型范围的物理结论仍保持开放。

## 致谢

MyQCD 基于以下开源项目与参考库构建；固定提交、地址与许可记录在
`refer/git-rep/README.md`。GPL-3.0 或无许可证上游内容仅作只读参考，不复制进包。

- [PyQCD](https://gitlab.itp.ac.cn/zhangxin8069/PyQCD) — 格点 QCD 算符、物理文档
  与主要来源参考；
- [FeynCalc](https://github.com/FeynCalc/feyncalc)、[LQCD_Wickcontraction_reduce](https://github.com/YuhangJia123/LQCD_Wickcontraction_reduce)、
  [syhep](https://github.com/mardsouza/syhep)、[RGBeta](https://github.com/aethomsen/RGBeta)、
  [pyfeyn2](https://github.com/APN-Pucky/pyfeyn2) 与
  [pyfeyngen](https://github.com/paulhenry46/pyfeyngen) — 只读数学与费曼图参考；
- [SymPy](https://www.sympy.org/) — 符号代数与精确检查；
- [Sphinx](https://www.sphinx-doc.org/)、[Read the Docs](https://readthedocs.org/)
  与 [MyST](https://myst-parser.readthedocs.io/) — 双语文档；
- [PyQCU](https://gitlab.itp.ac.cn/zhangxin8069/PyQCU) — MIT 许可的 per-language
  Read the Docs 布局参考。

## 安装

```bash
pip install myqcd
```

依赖：Python 3.10+ 与 SymPy 1.12+。完整测试套件当前在 Python 3.12 +
SymPy 1.14 上执行。

无需源码检出即可检查安装：

```bash
python -m myqcd.operator_audit
python -m myqcd
```

`python -m myqcd` 执行核心公式检查。缺少 `refer/papers/INDEX.md` 时会跳过论文
清单并报告 `verified_core_without_inventory`；核心检查仍然执行。

## 文档

* English — https://myqcd.readthedocs.io/en/latest/
* 中文 — https://myqcd.readthedocs.io/zh-cn/latest/

## 代码托管

| 平台 | 用途 | 地址 |
|---|---|---|
| GitLab（gitlab.itp.ac.cn） | 国内开发——主开发仓库 | https://gitlab.itp.ac.cn/zhangxin8069/MyQCD |
| Gitee | 国内发布——国内镜像 | https://gitee.com/zhangxin8069/MyQCD |
| GitHub | 国外发布——海外镜像 | https://github.com/zhangxin8069/MyQCD |

## 快速开始

```python
import sympy as sp

from myqcd import color, diagram_export, feynman, gamma, operators

assert gamma.gamma_basis_rank() == 16
assert gamma.trace_gamma_product((1, 1)) == 4
assert color.casimir_fundamental() == sp.Rational(4, 3)

operator = operators.BilinearOperator(
    name="O_V4", left_flavor="u", right_flavor="d", structure="V4"
)
assert operator.pyqcd_gamma_index == 4
assert operator.mass_dimension == 3

triangle = feynman.Diagram(
    vertices=("a", "b", "c"),
    edges=(
        feynman.Edge(0, 1, "gluon"),
        feynman.Edge(1, 2, "gluon"),
        feynman.Edge(2, 0, "gluon"),
    ),
)
assert triangle.loop_count == 1
assert diagram_export.to_tikz(triangle).startswith("%")
```

## 算符与费曼图

`myqcd` 提供全部 16 个 Dirac 双线性，并给出精确的宇称/C 符号、质量量纲与
PyQCD gamma 索引：

| 类别 | 结构 | 数量 |
|---|---|---|
| S | `I` | 1 |
| P | `γ₅` | 1 |
| V | `γμ` | 4 |
| A | `γμγ₅` | 4 |
| T | `σμν` | 6 |

完整表格及与标准 Dirac/SU(3) 值的逐项对照见
[算符](https://myqcd.readthedocs.io/zh-cn/latest/operators.html)。文档站用
LaTeX 渲染同一组公式。

![Sunset 两圈图](https://myqcd.readthedocs.io/zh-cn/latest/_images/sunset_two_loop.svg)

两点链图、三胶子三角图、单圈夸克自能、两圈 sunset 与 Wick 配对图的圈数，
以及 TikZ/DOT/SVG 导出见
[费曼图](https://myqcd.readthedocs.io/zh-cn/latest/diagrams.html)。

## 包内有什么

| 模块 | 内容 |
|---|---|
| `myqcd.audit` | 核心公式检查、论文清单与 JSON 报告 |
| `myqcd.pyqcd_theory_audit` | PyQCD 的 gamma、顶点、Wilson 线、Clover、ratio 与 TMD 边界审计 |
| `myqcd.derivations` | 格点规范场、梯度流、LaMET、PDF/TMD 与统计的 SymPy 推导 |
| `myqcd.formula_registry` | 公式到来源与推导入口的注册表 |
| `myqcd.latex_inventory` | 论文源文件的显示公式清单 |
| `myqcd.wick` | 精确味道 Wick 配对与 Grassmann 符号 |
| `myqcd.gamma` | DeGrand--Rossi gamma 基、迹定理与 16 个 Dirac 结构 |
| `myqcd.color` | SU(3) 生成元、结构常数、Casimir 与颜色 Fierz 恒等式 |
| `myqcd.color_traces` | SU(3) 迹、f/d 缩并与通用 Casimir 公式 |
| `myqcd.gamma_traces` | γ5 迹、epsilon 对应与手征投影迹 |
| `myqcd.operators` | Dirac 双线性分解、宇称/C 分类与 PyQCD 索引映射 |
| `myqcd.lorentz` | Euclidean epsilon 缩并、Schouten 恒等式、横向与 spin-2 投影 |
| `myqcd.fierz` | 16 基通用 Dirac Fierz 变换与精确系数 |
| `myqcd.operator_basis` | 导数算符、手征组合、颜色表示与算符表 |
| `myqcd.qcd_rules` | 符号 QCD 传播子、Ward 恒等式、顶点因子与量纲 |
| `myqcd.renormalization` | RI/MOM 投影器、Z 因子与混合矩阵代数 |
| `myqcd.wilson` | 符号 Wilson 路径乘积与规范协变检查 |
| `myqcd.matching` | 树级匹配、Fourier 前因子与 hybrid 开关 |
| `myqcd.evolution` | 单指数 RGE 演化与反常维度 |
| `myqcd.symmetry` | 顶点自同构与平行边交换计数 |
| `myqcd.lattice` | 格点动量、Fourier 相位与色散关系 |
| `myqcd.statistics` | Jackknife、bootstrap 与有效质量估计 |
| `myqcd.formalization` | Lean 4 格点 QCD 推导链（7 阶段 107 条导出定理，含有限外代数 Wick 模型）、Lean 生成 LaTeX `.tex`、数值数据契约与审计 CLI |
| `myqcd.feynman` | 图结构、QCD 规则清单、Wick 配对图与圈数 |
| `myqcd.topology` | 图不变量、同构、拓扑枚举与构造器 |
| `myqcd.diagram_export` | 零依赖 JSON、Mermaid、LaTeX、TikZ、DOT 与 SVG 导出 |
| `myqcd.operator_audit` | 算符层与图层的一键审计 |

## 入口

```bash
python -m myqcd
python -m myqcd.operator_audit --root .
python -m myqcd.pyqcd_theory_audit --root .
python -m myqcd.formalization --root .
python -m myqcd.formalization.data_contract --scope
```

`python -m myqcd.operator_audit` 在当前目录写出
`logs/data/operator_audit/operator_feynman_audit.json`；任一检查失败时返回非零
退出码。

## 状态与退出码语义

| 状态 / 行为 | 含义 |
|---|---|
| `verified` | 被调用审计的全部检查均已实际执行并通过 |
| `verified_with_unverified_boundaries` | 本地检查通过；声明的外部边界仍未验证 |
| `verified_core_without_inventory` | 安装包核心检查通过，可选论文清单被跳过 |
| `failed` | 至少一项检查失败；CLI 返回非零并报告失败检查 |
| 退出码 `0` | 命令成功，或显式报告为已验证的降级状态 |
| 退出码 `1` | 审计失败或缺少必需的本地证据 |
| 退出码 `2` | 请求输入非法（如显式请求不存在的 paper id 或 inventory 文件） |

## 常见问题

| 症状 | 可能原因 | 处理 |
|---|---|---|
| `pip install myqcd==<ver>` 找不到匹配版本 | PyPI CDN 或 simple index 滞后 | 核对固定版本后重试；不覆盖已发布版本 |
| `python -m myqcd` 报告 `verified_core_without_inventory` | 安装包缺少 `refer/papers/INDEX.md` | 预期降级；核心检查仍已执行 |
| `python -m myqcd.operator_audit` 返回非零 | 一项或多项算符/图检查失败 | 查看 `logs/data/operator_audit/operator_feynman_audit.json` 或 JSON 输出 |
| 需要重建 Lean/LaTeX 资产 | Lean/mathlib 环境不同或本机缺少工具链 | 按 `myqcd/formalization/README.md` 使用 Lean 4.33.0 + mathlib v4.33.0 与 XeLaTeX |

## 证据边界

- `verified` 只覆盖实际检查过的代数、量纲、有限维代理与组合恒等式。
- 不声称完成圈积分、非微扰矩阵元、真实系综、GPU 数值、soft/rapidity 闭环
  或连续极限。
- `myqcd.formalization` 的 Lean 4 证明限定在有限维矩阵代数与谱模型命题（附 Lean
  自动生成的 LaTeX），范围见 `formalization/README.md` 与正式文档，不提升为非微扰 QCD 结论。
- `myqcd.color` 使用厄米归一化 `Tr[T^aT^b] = +delta^{ab}/2`；`myqcd.derivations`
  中的历史 SU(3) 推导使用反厄米 `-delta^{ab}/2`。两套约定不可混用。
- 费曼图导出只保证组合结构与字符串格式，不证明具体图的对称因子或圈积分结果。

## 开发者说明

- 源码安装与测试：`pip install .`、`python -m pytest`（当前基线 407 passed）、
  `python -m compileall -q myqcd`。
- 审计入口：`python -m myqcd`、`python -m myqcd.operator_audit --root .`、
  `python -m myqcd.pyqcd_theory_audit --root .` 与
  `python -m myqcd.formalization --root .`。
- 文档构建：`python -m sphinx -b html -W docs/en data/release_check/sphinx-en`
  及对应的 `docs/zh` 构建；per-language 配置见 `docs/AGENTS.md`。
- 形式化资产与本地 PDF：见 `myqcd/formalization/README.md`（被忽略的本地 PDF 为
  `docs/formalization.pdf`）。
- 技能：`skills/` 与索引 `skills/AGENTS.md`。
- 历史证据日志：`logs/` 与 `logs/AGENTS.md`；`data/` 下的运行数据不入库，由
  `data/.gitignore` 守卫。

## 许可

MIT。见 `LICENSE`。
