# 物理与 QCD 形式化路线

本文件给出把理论物理、特别是 QCD 与格点 QCD 对象写成 Lean 4 的路线、示例与边界。
它服务于 MyQCD「Lean 推导 + 验证格点 QCD / 理论物理」大方向，但明确区分：

- **可形式化证明**：精确定义的代数恒等式、群/李代数关系、有限维矩阵对称性、格点
  规范变换下闭路迹的不变性、有限和恒等式、给定假设下的微分方程/测度论定理等；
- **数值格点计算**：Monte Carlo 采样、误差估计、拟合、有限体积外推——这些在 Lean
  之外由数值程序完成；Lean 可证明其数学依据，但不替代数值验证；
- **远期/工程量大**：非微扰 QCD 路径积分测度、完整重正化方案、TMD/PDF 的分布与
  解析延拓、连续极限等，现有 Mathlib 没有现成物理库，需要长期分阶段建设。

## 1. 物理对象如何映射到 Lean

| 物理概念 | Lean/Mathlib 编码建议 | 起点示例 |
|---|---|---|
| 复矩阵、共轭转置、迹、行列式 | `Matrix (Fin N) (Fin N) ℂ`，`Matrix.trace`、`Matrix.det`、`Matrix.conjTranspose` | `../examples/04_algebra_matrices.lean` |
| 群、有限群、表示 | Mathlib `Group`、`Subgroup`、群作用/表示；具体小群可用 `Fin`/`ZMod` | `../examples/03_inductive_structures_classes.lean` |
| SU(2) 生成元 / Pauli 矩阵 | 2×2 复矩阵 + 交换子，直接 `ext i j; fin_cases` 证明 | `../examples/06_qcd_su2_example.lean` |
| SU(N) 生成元 / Lie 代数 | 抽象 `LieAlgebra` 或用矩阵模型定义 `Tᵃ`、结构常数 `fᵃᵇᶜ`，两者用引理连接 | 本文 §3 |
| 规范变换与 Wilson loop | 矩阵乘法定义链路与闭路，证明迹在共轭下不变 | `../examples/06_qcd_su2_example.lean` |
| 格点规范场 | 有限格点 `Site` + 方向 `Dir` + 矩阵值链路场；plaquette 与作用量是有限和 | 本文 §4 |
| 费米子/Grassmann | Mathlib `ExteriorAlgebra` 构造有限维外代数；`myqcd.formalization` 已含任意配对高斯归一化与 4 变量高斯 Wick 模型（107 条导出定理之一） | `myqcd/formalization/lattice_chain.lean` Stage 7 |
| 梯度流 | 有限维常微分方程/矩阵流；Mathlib 有 ODE 与微分几何基础，但完整实现工程量大 | 本文 §5 |
| 重正化/匹配关系 | 先把 Z 因子、方案转换写成有限维代数关系；解析/分布内容后置 | 本文 §6 |
| 格点数值结果 | 不属于 Lean 证明：数值程序 + 误差分析 + 机器证据日志 | 与 `myqcd` 审计链结合 |

## 2. 约定先行：写代码前必须钉死的物理约定

物理文献与形式化代码最常见的错误不是证明失败，而是**定义约定不一致**：

1. **生成元归一化**：
   - Pauli 矩阵 `σᵃ`（`Tr(σᵃσᵇ) = 2 δᵃᵇ`）与 `Tᵃ = σᵃ/2`（`Tr(TᵃTᵇ) = (1/2)δᵃᵇ`）不同；
   - SU(N) 常用 `Tᵃ = λᵃ/2`，`[Tᵃ, Tᵇ] = i fᵃᵇᶜ Tᶜ`，`Tr(TᵃTᵇ) = T_F δᵃᵇ`（基础表示
     `T_F = 1/2`）。把归一化写入定义名与 docstring，不要留给读者。
2. **Lie 代数符号**：Hermitian 生成元的交换子是 `i f T`；若用反 Hermitian 或去掉 `i`
   的数学 Lie 代数约定，交换子关系会差一个 `Complex.I`。在 Lean 中显式写出 `(2 * Complex.I) • σZ`
   或 `Complex.I • ...`，并用 `#check` 确认标量类型是 `ℂ`。
3. **共轭转置与逆**：物理上的酉矩阵 `U† U = 1`；Mathlib 中矩阵共轭转置的 API 名与
   记号随版本确认（例如 `Matrix.conjTranspose`/`Mᴴ`，需 `open scoped Matrix`），
   写定义前用 `#check` 验证。
4. **链路方向与索引顺序**：`U_μ(x)` 是 `x → x + μ̂` 的矩阵还是逆方向，plaquette 的
   四个因子顺序，决定了变换律是 `g(x) U g(x+μ)⁻¹` 还是 `g(x+μ) U g(x)⁻¹`；
   在 docstring 中固定方向约定。
5. **格点坐标**：`Fin L` 无模加，周期边界用 `ZMod L` 或自行写周期加法；`L = 0`、`N = 0/1`
   等退化情形先声明非空/正数假设（`[Fact (0 < N)]` 或 `(hN : 0 < N)`）。
6. **实数 vs 浮点**：证明用精确 `ℝ`/`ℂ`/`ℚ`，不要用 `Float`（仅近似语义，不是域）；
   数值程序另行输出误差范围。
7. **有限维 vs 连续**：先用 `Fin 2`/`Fin 3` 小矩阵打通，再抽象到一般 `N`；连续时空、
   连续规范群积分、分布对象需要分析/测度论，不要过早承诺。

## 3. SU(2) 与一般 SU(N) 的起点

`../examples/06_qcd_su2_example.lean` 演示了最小可验证的 QCD 代数骨架：

- Pauli 矩阵 `σx, σy, σz` 作为 `Matrix (Fin 2) (Fin 2) ℂ`；
- 平方/乘积恒等式与交换子 `[σx, σy] = 2i σz`（具体符号以文件验证结果为准）；
- 迹的性质：`Tr(σx) = 0`、`Tr(σx²) = 2`；
- 共轭不变性：对满足 `g * g⁻¹ = 1` 与 `g⁻¹ * g = 1` 的矩阵，证明
  `Tr(g * U * g⁻¹) = Tr(U)`（矩阵迹循环性）。

这些是 Wilson loop 规范不变性的代数核心，但还不是完整格点规范理论。

一般 SU(N) 的形式化路线：
1. 定义 `suNGenerator` 或直接以 `Matrix (Fin N) (Fin N) ℂ` 表示 Hermitian 无迹矩阵；
2. 定义交换子 `bracket A B := A * B - B * A`；
3. 若要“抽象结构常数”，定义 `f : Fin 8 → Fin 8 → Fin 8 → ℂ`（SU(3)）或抽象有限
   指标类型，证明反对称性、Jacobi 恒等式与迹正交性；
4. 验证具体小 N（`N = 2`）与抽象 N 的关系时，先做具体 `Fin 2` 计算，再推广定义；
5. 不要试图在第一步就证明全部 SU(N) 李群性质（紧致性、指数映射满射到连通分支等），
   这些需要拓扑/流形库与大量工作；按需要裁剪。

## 4. 格点规范理论的有限定义

可在 Lean 中直接定义的有限格点对象（以 d 维周期格点为例）：

```lean
import Mathlib

open Matrix
open scoped Matrix

variable {N L : ℕ} (hN : 0 < N) (hL : 0 < L)

abbrev Site (L : ℕ) : Type := Fin 2 → ZMod L          -- 2D 周期格点（按需推广到 d 维）
abbrev Dir : Type := Fin 2
abbrev LinkMatrix (N : ℕ) := Matrix (Fin N) (Fin N) ℂ

abbrev GaugeField (N L : ℕ) : Type :=
  Site L → Dir → LinkMatrix N

-- 方向平移（以周期加法为例）
def shift (x : Site L) (μ : Dir) : Site L :=
  fun ν => if ν = μ then x ν + 1 else x ν

-- 规范变换：g : Site → 群元素（矩阵可逆/酉性作为假设）
def gaugeTransform (g : Site L → LinkMatrix N)
    (U : GaugeField N L) : GaugeField N L :=
  fun x μ => g x * U x μ * (g (shift x μ))⁻¹
```

- 上面是**定义骨架**，不是已证明的物理定理；矩阵可逆/酉群条件需作为假设或定义
  `IsUnitary`/子群结构。
- Plaquette（按固定方向约定）：
  ```lean
  def plaquette (U : GaugeField N L) (x : Site L) (μ ν : Dir) : LinkMatrix N :=
    U x μ * U (shift x μ) ν * (U (shift x ν) μ)⁻¹ * (U x ν)⁻¹
  ```
- 可证明的精确命题示例：
  - 对满足适当可逆条件的 `g`，`plaquette (gaugeTransform g U) x μ ν` 与
    `g x * plaquette U x μ ν * (g x)⁻¹` 相等（共轭）；
  - 因此 `(plaquette ...).trace = (plaquette U x μ ν).trace`（需迹循环性）；
  - 闭路 Wilson loop 的迹在规范变换下不变；有限和/作用量 `S[U]` 形式可定义。
- 不应声称已证明：路径积分 `∫ DU e^{-S}` 的严格存在、连续极限、重整化、禁闭等；
  这些远超当前 Lean/Mathlib 物理库能力，需要单独长期项目。

## 5. 梯度流、连续极限与重正化

- **梯度流**：Yang–Mills 梯度流 `dV_t/dt = -g² {∂_μ S[V_t], V_t} V_t` 是矩阵常微分
  方程。Mathlib 有 ODE 存在唯一性、微分几何、流形与纤维丛的基础，但要把规范场流实现
  为可证明形式化需要大量有限维/流形定义，建议先做有限维线性 ODE/矩阵 ODE 玩具模型。
- **连续极限**：`L → ∞`、`a → 0` 的极限论证涉及拓扑、测度收敛与物理重整化理论，
  目前不宜纳入短期目标。
- **重正化与匹配**：
  - 可起步：把乘性重正化因子、方案转换、匹配系数之间的代数关系写成有限维等式/矩阵
    关系，证明其在给定公理下的等价性；
  - 需后置：圈图积分、Gamma 函数/解析延拓、分布意义下的 TMD/PDF 定义、软函数
    非微扰参数化；Mathlib 虽覆盖分析、测度、分布、复分析等理论，但物理专用形式化
    仍需自行定义大量对象并核对文献约定。
- 与 MyQCD 现有审计链的关系：`python -m myqcd` 与 operator/PN 审计用符号公式核对
  物理恒等式；`myqcd.formalization` 提供 7 阶段 107 条 Lean 导出定理（含有限外代数
  任意配对高斯归一化与四变量高斯 Wick 模型），两者互补，不用 Lean 声称替代数值格点验证或真实系综结果。

## 6. 分阶段计划与验收标准

| 阶段 | 目标 | 验收 |
|---|---|---|
| M0 | 工具链与文档：Lean 4.33.0 + mathlib v4.33.0 可构建（或本机可用工具链） | `lake build` 通过；示例 README 状态更新；环境证据入日志 |
| M1 | 核心矩阵：2×2 复矩阵、Pauli 矩阵、迹与交换子 | 示例编译；关键定理 `#print axioms` 无 `sorry` |
| M2 | 一般 N 矩阵恒等式：迹循环性、共轭不变性、行列式乘性等 | 仅用 Mathlib 已有引理或自证；避免未验证 API |
| M3 | 有限格点骨架：格点/方向/链路/plaquette/规范变换定义 | 定义可编译；证明 plaquette 共轭与迹不变 |
| M4 | SU(3)：Gell-Mann 矩阵与结构常数、迹正交、Jacobi | 具体 3×3 计算可验证（可能用 `decide`/`norm_num` + `ext`） |
| M5 | 有限维玩具模型：离散 Ward 恒等式或规范固定代数关系 | 假设写清；结论精确；标注适用模型 |
| M6 | 重正化代数：方案转换/匹配系数的有限代数关系 | 对应公式来源写清（PyQCD/文献），证明无 `sorry` |
| M7（远期） | ODE/测度/分布：梯度流、路径积分、TMD/PDF 定义 | 独立大项目，先做范围界定与可行评估 |

每个阶段都要求：
- **先定义、后定理**：docstring 写明物理约定；
- **先小后大**：用 `Fin 2`/`Fin 3` 验证再推广到 `N`；
- **可验证**：能运行的代码必须实际编译；不能运行的明确写 `unverified`；
- **可信性**：无 `sorry`、无未说明的 `axiom`；`#print axioms` 结果留档；
- **诚实边界**：不把 toy model 结论表述为完整 QCD 结论。

## 7. 与其它文档的衔接

- 数学 API 与搜索：`mathlib.md`；
- 证明与 tactic：`proofs-and-tactics.md`；
- 示例与验证状态：`../examples/README.md`；
- SC 集群实测与缓存阻塞：`toolchain.md`、`skills/myqcd-env-scnq/SKILL.md`；
- 本库公式审计入口：根 `AGENTS.md` 与 `myqcd/` 文档。
