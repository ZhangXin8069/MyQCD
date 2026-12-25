# Mathlib 使用与检索指南

Mathlib 是 Lean 4 的社区数学形式化库，覆盖从基础逻辑到代数、分析、拓扑、测度、
数论、范畴论等大量内容。本文件整理其使用约定、检索方法、核心领域与物理相关接口。
在线文档入口：
- 社区主页与文档总览：<https://leanprover-community.github.io/>、
  <https://leanprover-community.github.io/documentation.html>
- 库镜像站：<https://mathlib.org/>
- API 文档：<https://leanprover-community.github.io/mathlib4_docs/>
- 声明搜索 Loogle：<https://loogle.lean-lang.org/>

## 1. 版本与仓库结构

- Mathlib 随 Lean 工具链更新，**每个 Lean 版本需要匹配的 mathlib tag**。本库 SC
  集群实测（2026-12-19）：Lean 4.33.0 ↔ mathlib `v4.33.0`（commit
  `db584cd6d46c92f209a44c0f1c829460d327499d`）。`master` 可能要求更高的 Lean
  （实测当时其 `lean-toolchain` 为 `leanprover/lean4:v4.38.0-rc1`），不能与旧工具链混用。
- 仓库主体目录（按主题）大致包括：`Mathlib/Algebra/`、`Mathlib/Analysis/`、
  `Mathlib/LinearAlgebra/`、`Mathlib/Topology/`、`Mathlib/MeasureTheory/`、
  `Mathlib/NumberTheory/`、`Mathlib/Data/`、`Mathlib/Order/`、`Mathlib/Logic/`、
  `Mathlib/CategoryTheory/`、`Mathlib/Tactic/`、`Mathlib/Util/` 等；具体文件路径会随
  版本移动，查 API 文档最可靠。
- 导入策略：
  ```lean
  import Mathlib                           -- 一次性导入整个库（简单，但构建慢）
  import Mathlib.Tactic                    -- 只导入 tactic（适合小文件/工具）
  import Mathlib.Data.Matrix.Basic         -- 按主题精确导入（需确认当前路径）
  ```

  大型项目建议按需 import，减少 elaboration 与 `.olean` 加载开销；Mathlib 自身有
  严格的 import 规范。

## 2. 检索与证明辅助

| 工具/命令 | 用途 | 入口/提示 |
|---|---|---|
| Mathlib API 文档 | 查定义、定理签名、所属文件 | <https://leanprover-community.github.io/mathlib4_docs/> |
| Loogle | 按类型形状/名字搜索声明 | <https://loogle.lean-lang.org/>，支持 `|-` 类型模式 |
| `#check e` / `#check @f` | 看表达式/定义签名 | 显式参数用 `@` |
| `#print foo` | 看定义/定理/公理依赖 | `#print axioms foo` 审计公理 |
| `exact?` | 搜索能直接关闭目标的引理 | Mathlib 环境；会生成建议 |
| `apply?` | 搜索可应用的引理 | 比 `exact?` 更宽松 |
| `rw?` | 搜索可重写的引理 | Mathlib |
| `simp?` | 生成 `simp only [...]` 建议 | Mathlib |
| `loogle` 官网 | 支持按结论形状搜索 | 配合 `exact?` 使用 |
| `library_search`（旧名） | 历史名称，现多为 `exact?` | 新环境用 `exact?` |

搜索技巧：
- 先写下你**期望的结论签名**，再查 Loogle；例如搜 `∀ n : Nat, n + 0 = n` 会找到
  `Nat.add_zero`。
- 结论是等式优先看 `_apply`（矩阵条目）、`_iff`（逻辑等价）、`_def`（定义展开）、
  `_left`/`_right`（左右版本）。
- 不知道命名空间时用 `#check` 加猜想名，或先 `import Mathlib` 在交互环境用
  `exact?`/Loogle 查。

## 3. 命名约定（便于猜引理名）

Mathlib 命名规范（详见
<https://mathlib.org/contribute/naming.html>）：

- 定理名描述**结论**而不是证明；用 `.` 分层命名空间，用 `_` 连接描述片段。
  例如 `Nat.add_comm`、`Finset.sum_comm`、`Continuous.add`、`Set.inter_comm`。
- 常见后缀/片段：`_apply`（应用到参数/矩阵条目）、`_iff`（`↔` 版本）、`_def`
  （定义等价）、`_eq`、`_mono`、`_inj`、`_left`/`_right`、`_of_...`（条件版本）、
  `_self`（自反/特殊情形）、`not_...`（否定）。
- 代数结构名与实例名遵循层级名（如 `CommRing`、`LinearMap`、`Submodule`）；
  假设通常由类型类实例自动注入，引理签名隐式参数多。
- 仅凭记忆猜名字容易出错：用 `#check`/Loogle 验证，不要编造不存在的 API。

## 4. 代数层级与线性代数

- 基础类型类（Mathlib 以类型类组织代数结构）：
  `Add`/`AddSemigroup`/`AddMonoid`/`AddCommMonoid`/`AddGroup`/`AddCommGroup`、
  `Semigroup`/`Monoid`/`Group`/`CommMonoid`/`CommGroup`、
  `Semiring`/`Ring`/`CommRing`/`Field`、`LinearOrder` 等。
  使用处写 `[Group G]`、`[CommRing R]`，具体运算 `*`、`+`、`⁻¹`、`^` 由实例解析。
- 模与向量空间：`Module R M`（对半环/环统一），线性映射 `M →ₗ[R] N` 或
  `LinearMap R M N`，线性等价 `M ≃ₗ[R] N`，子模 `Submodule R M`，基 `Basis`，
  维数 `Module.finrank`（文档中 `LinearAlgebra.Dimension.Finrank`）。
- 矩阵（来自 `Mathlib.Data.Matrix.Basic` 等）：
  - `Matrix m n α` 本质是 `m → n → α`，索引类型 `m n` 可以是任意类型（常用 `Fin m`）；
  - 用 `Matrix.of (fun i j => ...)` 构造；字面量记法如
    `![![a, b], ![c, d]]`（二维）或 `!![a, b; c, d]`（取决于版本/导入），使用前
    `open Matrix` / `open scoped Matrix` 并核对版本；
  - 条目取法 `M i j`；加法/乘法 `M + N`、`M * N`（乘法需 `Fintype` 等条件，
    用 `open scoped Matrix` 打开记号）；转置 `Mᵀ`；矩阵-向量乘 `M *ᵥ v`、
    `v ᵥ* M`；行列式 `M.det`、迹 `M.trace`；
  - 特殊线性群 `Matrix.SpecialLinearGroup n R`、一般线性群等；
  - 文档建议：做计算/条目证明用矩阵，做无坐标的抽象证明用 `LinearMap`。
- 双线性/二次型：`LinearMap.BilinForm R M`、`QuadraticForm R M`、
  `LinearMap.BilinMap`；与矩阵互相转换（如 `BilinForm.toMatrix`）。
- 表示论与群论：群作用、子群、商群、有限群、特征标/表示论等均有覆盖（见
  <https://leanprover-community.github.io/mathlib-overview.html> 的 Group theory /
  Representation theory）。

## 5. 分析、拓扑与测度

- 实数/复数：`ℝ`、`ℂ`、`ℚ`、`ℤ`、`ℕ`；`ℝ` 是完备有序域，`ℂ` 是代数闭域。
- 拓扑与连续性：`Continuous f`、`Filter`、`Filter.Tendsto f l₁ l₂`、`nhds`、
  `MetricSpace`、`TopologicalSpace`；自动 prove 函数性质可用 `continuity`、`fun_prop`。
- 微分与积分：`HasDerivAt f f' x`、`Differentiable`、`ContDiff`、
  `MeasureTheory.Measure`、`∫ x, f x ∂μ`、`Integrable`；`MeasureTheory` 覆盖测度、
  积分、收敛定理等（overview §Measures and integral calculus）。
- 范数/内积空间：`NormedSpace`、`NormedAddCommGroup`、`InnerProductSpace`、
  希尔伯特空间、有界线性映射等；`Analysis/Normed/` 下有大量内容。
- 调和分析、复分析、分布理论、概率论等目录均有覆盖；多项式与幂级数见
  `RingTheory`/`Algebra` 分区。
- 测度论与 Haar 测度：`Topological algebra` 下覆盖局部紧 Hausdorff 群上的 Haar
  测度（overview 列出），可用于有限维紧群上的积分定义（但完整 QCD 非微扰路径积分
  并未在 Mathlib 中形式化）。

## 6. Lie 代数与物理相关结构

- Mathlib 覆盖 Lie 代数（`LieAlgebra`、`LieRing`、`LieModule` 等）及
  Clifford 代数、外代数、张量代数、结合代数等（`Algebras over a ring` 分区）。
- 物理常见对象建议编码路线：
  1. **具体矩阵模型**：`Matrix (Fin N) (Fin N) ℂ` + `trace`/`det`/乘法，易计算、易
     用 `ext i j` 与 `fin_cases` 证明具体恒等式；
  2. **抽象群/李代数类型类**：用 Mathlib 的 `Group`、`LieAlgebra` 定义公理结构，
     适合一般 N 与结构定理；
  3. **物理专用结构（SU(N)、规范场、格点）**：Mathlib 没有现成的完整格点 QCD 库；
     可用矩阵/群/子群/线性映射自行定义，并只在需要处引入 Mathlib 引理。
- 注意约定差异：物理文献常用 Hermitian 生成元 `Tᵃ = λᵃ/2`，而 Lie 代数结构常写成
  反 Hermitian 或乘 `i` 的版本；形式化时把归一化与 `I` 因子明确写入定义，避免
  “结论正确但物理量差一个 `2` 或 `I`”。见 `physics-qcd.md`。

## 7. Mathlib 风格与贡献

- 贡献指南与规范（官方文档总览列出）：
  - 如何贡献：<https://leanprover-community.github.io/contribute/index.html>
  - Git 指南：<https://leanprover-community.github.io/contribute/git.html>
  - 命名约定：<https://mathlib.org/contribute/naming.html>
  - 代码风格：<https://mathlib.org/contribute/style.html>
  - 文档风格：<https://leanprover-community.github.io/contribute/doc.html>
- 风格要点（用于写自研库也推荐）：
  - 用 `Mathlib` 风格类型类与 `@[simp]`/`@[ext]`/`@[gcongr]` 注解；
  - 定理声明尽量一般化（少写不必要假设），但耦合太多实例时可拆分辅助引理；
  - 避免 `set_option autoImplicit true` 的隐式变量魔法，显式声明变量与宇宙；
  - 提供 docstring；公开 API 用命名空间组织；不要用 `sorry` 提交；
  - 新定理补 `@[simp]` 前评估重写方向与性能，避免循环或过大展开。
- 测试与 lint：Mathlib 有 `lake exe lint` 等工具（具体可执行目标随版本变化，查
  `Mathlib` 贡献指南与项目 `lakefile`）。自研项目至少用 `lake build` + `#print axioms` +
  grep `sorry` 作验收。

## 8. 常见误区

- **把 `import Mathlib` 当成零成本**：大型文件导入耗时明显；小示例可改用
  `import Mathlib.Tactic` 或具体模块。
- **凭记忆写 API**：Mathlib 更新快，定理名/签名随版本变动；用 `#check`、Loogle、
  API 文档确认。
- **忘记 `open scoped`**：矩阵乘法 `*`、转置 `ᵀ`、大运算符 `∑`/`∏` 等记号常需
  `open scoped Matrix`/`BigOperators`（具体记号的 scope 以本机为准）。
- **`simp` 依赖未导入引理**：只导入局部模块时某些 `@[simp]` 规则不存在；补 import。
- **误解类型类参数**：矩阵 `*`、标量乘法、强制转换可能解析到不同实例；用
  `#check` 与类型标注固定下来。
- **把 Mathlib 主题列表当完备**：overview 页面自己也提示可能过时，最终以当前 API
  文档为准。
