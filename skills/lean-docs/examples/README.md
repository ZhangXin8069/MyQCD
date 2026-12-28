# Lean 示例索引

本目录是 `skills/lean-docs` 的可运行示例。示例按“核心 Lean（无需 Mathlib）”与
“依赖 Mathlib”分组；后者必须在已配置匹配版本 mathlib 的 Lake 项目内运行
（版本配对与项目模板见 `../references/toolchain.md`）。

## 运行方式

```bash
# 核心示例（只需 lean 在 PATH）
lean 01_core_basics.lean
lean 07_metaprogramming.lean

# Mathlib 示例：在 mathlib 项目根目录（lean-toolchain 与 mathlib tag 匹配）
lake env lean /path/to/skills/lean-docs/examples/02_tactics.lean
lake env lean /path/to/skills/lean-docs/examples/03_inductive_structures_classes.lean
lake env lean /path/to/skills/lean-docs/examples/04_algebra_matrices.lean
lake env lean /path/to/skills/lean-docs/examples/05_analysis.lean
lake env lean /path/to/skills/lean-docs/examples/06_qcd_su2_example.lean
lake env lean /path/to/skills/lean-docs/examples/08_wilson_loop_gauge_invariance.lean
```

- 没有 mathlib 缓存时，Mathlib 示例无法编译；请勿把未编译状态表述为通过。
- 示例中所有输出由 `#eval`/`#check` 打印；`lake env lean` 的退出码 0 表示类型检查通过。

### 08 的 Lean 生成 LaTeX 说明

运行 `08_wilson_loop_gauge_invariance.lean` 时，文件内的 `#latex_export` 命令会从
Lean 环境读取定理类型并用 Lean 自己写出同目录的
`08_wilson_loop_gauge_invariance.tex`（定理陈述和公理审计均自动生成，非人工转写）：

```bash
# 在 mathlib 项目根目录（例如 data/tmp/lean-docs-check）执行
lake env lean /home/zhangxin/MyQCD/skills/lean-docs/examples/08_wilson_loop_gauge_invariance.lean
# 生成 .tex 后可用 XeLaTeX 编译
xelatex 08_wilson_loop_gauge_invariance.tex
```

本机（2026-12-28）实测：系统 mamba Lean 4.33.0 + mathlib v4.33.0 项目下 `lake env lean`
exit=0，生成 `.tex` 经 XeLaTeX 编译 exit=0（使用 `fontspec` + DejaVu Serif / Droid
Sans Fallback，无缺失字符）。

## 示例列表与验证状态

| 文件 | 主题 | 依赖 | 验证状态（2026-12-25；2026-12-28 更新 08） |
|---|---|---|---|
| `01_core_basics.lean` | 命题即类型、`rfl`/`decide`/`omega`、递归、归纳类型、结构体、基础类型类、命名空间 | 仅核心 Lean | 通过：官方 Lean 4.33.0 `lean` exit=0 |
| `02_tactics.lean` | 逻辑 tactic、`rw`/`calc`、`simp`、`omega`/`ring`/`linarith`/`norm_num`/`positivity`、归纳、`funext` | Mathlib | 通过：官方 Lean 4.33.0 + mathlib v4.33.0 `lake env lean` exit=0 |
| `03_inductive_structures_classes.lean` | 归纳 AST、结构体、索引族、类型类实例、`deriving` | Mathlib | 通过：官方 Lean 4.33.0 + mathlib v4.33.0 `lake env lean` exit=0 |
| `04_algebra_matrices.lean` | 群引理、`ℚ`/`ℂ` 计算、2×2 矩阵、迹与循环性、共轭不变性 | Mathlib | 通过：官方 Lean 4.33.0 + mathlib v4.33.0 `lake env lean` exit=0 |
| `05_analysis.lean` | 连续性、`HasDerivAt`、序列极限 | Mathlib | 通过：官方 Lean 4.33.0 + mathlib v4.33.0 `lake env lean` exit=0 |
| `06_qcd_su2_example.lean` | Pauli 矩阵、交换子、迹、矩阵迹循环性与共轭不变性（SU(2) 代数骨架） | Mathlib | 通过：官方 Lean 4.33.0 + mathlib v4.33.0 `lake env lean` exit=0 |
| `07_metaprogramming.lean` | `macro`、`syntax`/`macro_rules`、`elab` 自定义 tactic | 核心 Lean（`import Lean`） | 通过：官方 Lean 4.33.0 `lean` exit=0 |
| `08_wilson_loop_gauge_invariance.lean` | PyQCD Wilson 线文档的常用定理：开路径端点变换与闭合 Wilson 圈迹的规范不变性（`Fin 3` 复矩阵） | Mathlib（`Data.Matrix.Basic`、`LinearAlgebra.Matrix.Trace`、`Data.Complex.Basic`） | 通过：`lake env lean` exit=0；无 `sorry`，`#print axioms` 为标准公理；自动生成同目录 `.tex` 并经 XeLaTeX 编译 exit=0 |

> 状态说明：本目录的验证记录以实际命令输出为准；`../references/sources.md` §4 有同一
> 记录的汇总与工具链版本。全部示例已于 2026-12-25 在临时校验项目（官方 Lean 4.33.0 +
> mathlib v4.33.0，`data/tmp/lean-docs-check/`，已被 Git 忽略）实际编译并通过；证据输出
> 保存在 `data/tmp/lean-docs-check/verify.log`（不入库）。

## 示例与文档对应关系

- 入门与语言：`../references/language.md` ↔ 01、03、07
- 证明与 tactic：`../references/proofs-and-tactics.md` ↔ 02
- Mathlib：`../references/mathlib.md` ↔ 03、04、05
- QCD/物理形式化：`../references/physics-qcd.md` ↔ 04、06
- 工具链：`../references/toolchain.md` ↔ 运行说明与版本配对

## 常见问题

- **`import Mathlib` 报找不到模块**：当前目录不是 mathlib 项目，或未 `lake update`/
  `lake exe cache get`；按 `toolchain.md` 配置项目与版本。
- **`!![...]`/矩阵记号报错**：确认 `import Mathlib`、`open Matrix` 与
  `open scoped Matrix` 是否存在且版本匹配。
- **运行 core 示例报 `unknown tactic`**：确认 `lean --version` 为 Lean 4；旧版 Lean 3
  或不同工具链不支持这些语法。
- **修改示例后**：实际运行 `lean`/`lake env lean`，同步更新本表与
  `../references/sources.md` 的验证状态。
