# 证明与 tactic 指南

本文件覆盖命题即类型、term/tactic 两种证明风格、常用 tactic 速查表、`simp` 与自动化、
归纳与 `calc`、证明调试与公理审计。所有 tactic 名称在 Mathlib 环境下可用；核心 Lean
自带 `rfl`、`decide`、`simp`、`omega`、`grind`、`simp?` 等核心能力，具体可用性以本机
版本 `#check` / 实验为准。版本口径与来源见 `sources.md`。

## 1. 命题即类型：基本逻辑

在 Lean 的 `Prop` 中，逻辑联结词就是归纳类型（或定义展开）：

| 命题 | 构造/证明方式 | 常用引入/消去 |
|---|---|---|
| `P → Q` | `fun hP => hQ` 或 `intro hP` | 应用 `hP hQ`、`exact`、`apply` |
| `P ∧ Q` | `⟨hP, hQ⟩` 或 `constructor` | `rcases h with ⟨hP, hQ⟩`、`h.1`/`h.2` |
| `P ∨ Q` | `Or.inl hP` / `Or.inr hQ`，`left`/`right` | `rcases h with hP \| hQ` 或 `cases h` |
| `P ↔ Q` | `⟨fun hP => hQ, fun hQ => hP⟩` | `rcases h with ⟨hPQ, hQP⟩`，`h.mp`/`h.mpr` |
| `∃ x, P x` | `⟨witness, proof⟩`、`use witness` | `rcases h with ⟨x, hx⟩`、`obtain ⟨x, hx⟩ := h` |
| `¬P`（即 `P → False`） | `intro hP; ...`、`exact fun hP => ...` | `h hP`、`exfalso`、`absurd` |
| `True` / `False` | `trivial` / 无构造子 | `False.elim`、`exfalso` 从目标变 `False` |
| `x = y` | `rfl`；或 `Eq.refl`/`rw`/`calc` | `rw [h]`、`subst`、`symm` |

- **经典逻辑**：Lean 默认构造性；需要排中律/反证法时用 `Classical.em`、`by_contra`、
  `by_cases h : P`，它们引入 `Classical.choice` 等经典公理。Mathlib 的 `open Classical`
  或 `classical` tactic 可开启经典推理模式。
- **可判定性**：`decide` 需要 `Decidable P` 实例（如 `1 + 1 = 2`、有限布尔组合）。
  非可判定命题不要用 `decide`，改用证明或 `by_cases`。
- **证明无关**：`Prop` 中同一命题的所有证明等价，因此定理不会被 `#eval`（不产生代码）。

## 2. 两种证明风格

### 2.1 term mode（直接构造项）

```lean
import Mathlib

example (P Q : Prop) (hp : P) (h : P → Q) : Q := h hp

example (P Q : Prop) (h : P ∧ Q) : Q := h.2

example (a b : Nat) : a + b = b + a := Nat.add_comm a b

example (x : ℝ) : x^2 = x * x := by ring   -- 也可以直接写证明项 rfl? 用 tactic 更清楚
```

适合短证明、构造性定义、依赖类型参数；`have h : P := proof`、`let` 可复用中间项。

### 2.2 tactic mode（逐步变换目标）

```lean
import Mathlib

example (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  rcases h with ⟨hp, hq⟩
  constructor
  · exact hq
  · exact hp

example (n : ℕ) (h : n > 0) : n + 1 ≥ 2 := by
  omega
```

- `by` 后写 tactic 序列；`·` 聚焦当前分支；`<;>` 对全部目标应用。
- 编辑器 Infoview 实时显示目标 `⊢ ...` 与假设 `h : ...`；先看目标再选 tactic。

## 3. 目标操作与逻辑 tactic

| tactic | 作用 | 示例 |
|---|---|---|
| `intro h` | 引入蕴含/全称变量 | `example (P Q : Prop) : P → P := by intro h; exact h` |
| `intros` | 引入全部 `∀`/`→` | `intro` 的复数形式 |
| `exact h` | 用类型完全匹配的项关闭目标 | `exact hq` |
| `apply h` | 用结论匹配目标的引理，生成前提子目标 | `apply h; exact hp` |
| `refine ... ?_ ...` | 带洞的精确构造 | `refine ⟨?_, hq⟩` |
| `constructor` | 拆分 `∧`/`↔`/结构/归纳目标 | 生成各字段子目标 |
| `left` / `right` | 证明 `P ∨ Q` 的对应支 | 选择左/右构造子 |
| `use w` | 证明存在目标 | `use 0; simp` |
| `rcases h with ⟨a, b⟩` | 解构 `∧`/`∃`/模式 | 同时命名多个分量 |
| `obtain ⟨x, hx⟩ := h` | 等价于 `rcases`，可读性更好 | 局部提取 |
| `cases h` | 按归纳/和/析取分支 | `cases h` 生成各构造子分支 |
| `induction n with` / `induction n` | 归纳证明 | 见 §6 |
| `exfalso` | 把任意目标变成 `False` | 从矛盾证明 |
| `absurd h1 h2` | 用 `h1 : P` 与 `h2 : ¬P` 关闭目标 | |
| `by_contra h` | 反证，假设 `h : ¬目标`（或目标为 `¬P` 时假设 `P`） | Mathlib 经典 |
| `by_cases h : P` | 排中分支 `cases Classical.em P` | 生成 `h : P` 与 `h : ¬P` 两分支 |
| `contradiction` | 用矛盾假设自动关闭 | 简单情形 |
| `trivial` | 关闭 `True`、`x = x` 等简单目标 | |
| `tauto` | 命题逻辑自动证明（Mathlib） | 纯命题演算 |
| `ext` | 外延性（函数、矩阵、结构等） | `ext i j`；有 `@[ext]` 才生效 |
| `funext x` | 函数外延性 | `funext x; simp` |
| `congr` / `congr 1` | 把相等目标化为子表达式相等 | 逐层降 `f a = f b` 到 `a = b` |
| `subst h` | 用等式替换变量（可消去变量） | `h : x = y` 时 |
| `rename_i` | 重命名不可达假设 | 模式匹配产生匿名假设时 |
| `clear h` | 删除不用的假设 | 减少噪音 |
| `revert h` | 把假设移回目标（`h → 目标`） | 配合 `induction` |
| `suffices h : P by ...` | 以更强/更方便命题替代目标 | 等价于 `have` 后反向应用 |
| `show P` | 声明目标的新写法（需定义等价） | 明确中间目标 |
| `change P` | 把目标改为定义等价形式 | 与 `show` 类似 |

- `cases` / `rcases` 的模式支持 `⟨...⟩`、`|` 析取与 `rfl` 等；Mathlib 还可用
  `obtain ⟨...⟩ := ...` 与 `rename_i`。
- 结构题外延性通常需要 `ext` 引理（Mathlib 为矩阵、函数、集合等提供）；自定义结构
  可声明 `@[ext] theorem`。
- 遇到“目标与假设明显相同但 `exact` 不通过”：先用 `#check` 看隐式参数/强制转换，
  通常需要 `simpa`、`convert` 或显式类型标注。

## 4. 等式、重写与计算

| tactic | 作用 | 注意 |
|---|---|---|
| `rfl` | 定义等价/自反相等 | `1 + 1 = 2` 在 Nat 直接 `rfl` |
| `rw [h]` | 按等式 `h` 从左到右重写 | `rw [← h]` 反向；`rw [h1, h2]` 顺序 |
| `nth_rewrite n [h]` | 只重写第 n 处匹配 | 避免误改其他项 |
| `rw?` | 搜索适用重写引理（Mathlib） | 生成建议 |
| `simp` | 用 `@[simp]` 规则化简 | 见 §7 |
| `simp only [h1, h2]` | 只用指定规则 | 可预测、避免意外展开 |
| `simpa [h] using h2` | 先化简目标再 `exact h2` | 常用于类型/定义差异 |
| `unfold f g` | 展开定义 | 只对可展开的透明定义有效 |
| `dsimp` | 仅做定义等价化简 | 不应用 `@[simp]` |
| `change P` / `show P` | 改写目标表达 | 必须定义等价 |
| `conv_lhs => rw [h]` | 只重写等式左边内部 | Mathlib `conv` 模式更细粒度 |
| `calc` | 链式等式/不等式 | 见 §6 |
| `refine Eq.trans ?_ ?_` 等 | term 风格组合等式 | 可读性差时用 `calc` |

- `calc` 基本语法：

  ```lean
  import Mathlib
  example (a b c : ℕ) (h1 : a = b) (h2 : b = c) : a = c := by
    calc
      a = b := h1
      _ = c := h2
  ```

  可混合 `≤`、`<`、`=`，转述证明由 `Trans` 实例自动完成；每行右侧项可写证明。

- `conv` 适合目标局部改写；复杂嵌套时先 `intro`/`have` 拆小。

## 5. 算术与代数自动化

| tactic | 适用目标 | 备注 |
|---|---|---|
| `omega` | `Nat`/`Int` 的线性算术（Presburger） | 核心 Lean；处理加减、比较、常数乘 |
| `linarith` | 有序域（`ℝ`、`ℚ` 等）的线性不等式/等式 | Mathlib；可 `linarith [h1, h2]` 指定假设 |
| `nlinarith` | 含多项式乘法的实数不等式 | 更慢；可补 `sq_nonneg` 等提示 |
| `ring` | 交换半环上的等式 | 不处理环的除；`ring_nf` 先归一化 |
| `norm_num` | 具体数值/分数/幂计算 | 处理 `(3 : ℚ)/4 + 1/4 = 1` |
| `field_simp` | 消去分母（域） | 后可接 `ring`；注意分母非零条件 |
| `positivity` | 证明表达式为正/非负 | Mathlib；如 `x^2 + 1 > 0` |
| `gcongr` | 不等式逐项放大/缩小 | 配合 `@[gcongr]` 引理 |
| `decide` | 可判定命题的穷举/计算证明 | 需 `Decidable`；大数会慢 |
| `native_decide` | 用编译后原生代码求值 | 扩展信任基（需审计备注） |
| `bv_decide` | 位向量命题（SAT） | 依赖外部证书/求解器配置，需核版本 |
| `aesop` | 通用搜索（逻辑/简单代数/集合） | 可配置规则集；失败看 trace |
| `grind` | 核心自动 SMT 风格 tactic | 较新 Lean 4 能力；用 `grind [hints]` |
| `continuity` / `fun_prop` | 连续性/可微性/可测性等函数性质 | Mathlib；复杂函数用 `fun_prop` |
| `measurability` | 可测性自动证明 | Mathlib 测度论 |
| `ring_nf` | 环表达式正规化 | 也可用于化简 `ring_nf at h` |
| `polyrith` | 多项式理想成员（线性组合） | Mathlib；有时需点号引理 |
| `simp` | 通用化简（结合 `@[simp]`） | 见 §7 |

使用顺序建议：
1. 先看目标形状：纯逻辑 → `intro`/`rcases`/`constructor`/`exact`；
2. 数值等式 → `norm_num`、`ring`；
3. 线性算术 → `omega`（Nat/Int）或 `linarith`（有序域）；
4. 复杂化简 → `simp only` 或 `simp [相关定义]`；
5. 自动化失败时，不要盲目加 `set_option maxHeartbeats`；先拆引理、`rw` 出中间式。

## 6. 归纳、递归与计算证明

```lean
import Mathlib

-- 归纳：显式列出构造子分支
example (n : ℕ) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [ih]

-- 强归纳 / 一般归纳原理
example (n : ℕ) : n < n + 1 := by
  omega

-- cases：按构造子分类
example (n : ℕ) : n = 0 ∨ ∃ m, n = m + 1 := by
  cases n with
  | zero => left; rfl
  | succ m => right; exact ⟨m, rfl⟩

-- calc：多步等式/不等式
example (a b c : ℝ) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := by
  calc
    a ≤ b := h1
    _ ≤ c := h2

-- 递归定义 + 归纳证明
def sumTo : ℕ → ℕ
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

example (n : ℕ) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      simp only [sumTo]
      rw [mul_add, ih]
      ring
```

- 归纳变量不出现在假设中？用 `revert` 把相关假设放回目标，或 `induction ... generalizing ...`。
- 递归函数需终止证明：默认结构递归；复杂递归用 `termination_by` + `decreasing_by`：
  ```lean
  def sumList (xs : List Nat) : Nat :=
    match xs with
    | [] => 0
    | x :: xs => x + sumList xs
  termination_by xs.length

  #eval sumList [1, 2, 3]
  ```
  实际写时检查 equation compiler 给出的缺失终止条件；不要用 `partial` 做需要证明的定理。
- 归纳定义的定理通常直接 `induction` 与 `simp` 展开定义；如果定义是 `abbrev`/可展开则
  `simp [f]` 可展开，`opaque` 则不能。

## 7. `simp` 使用与调试

- `simp` 反复应用标记为 `@[simp]` 的引理；它**不保证终止**，可能展开过度或循环。
- 推荐顺序：`simp` → 过慢/失控时改 `simp only [所需引理]` → 再拆成 `rw`。
- 常用形式：
  ```lean
  example (n : ℕ) : n + 0 = n := by simp
  example (n : ℕ) : n + 0 = n := by simp only [Nat.add_zero]
  example (n : ℕ) (h : n + 0 = 5) : n = 5 := by simpa using h
  example (a b : ℝ) (h : a = b) : a + 1 = b + 1 := by simp [h]
  ```
- 在假设上化简：`simp at h`、`simp only [...] at h`；清理全部：`simp_all`（谨慎）。
- 定向展开定义：`simp [foo, bar]` 把 `foo`/`bar` 的方程加入临时 simp 集；若把大定义
  全部展开导致爆炸，改用 `rw [foo_def]` 或 `unfold foo`。
- `simp?` 会生成建议的 `simp only [...]`（Mathlib 环境）；`simp!` 会展开更多定义
  （谨慎使用）。
- 自定义 simp 引理：`@[simp] theorem foo ...`；方向可按需用 `@[simp] theorem foo` 与
  `@[simp] theorem foo_rev (h : ...) : ...`；避免同时注册双向规则导致循环。
- 观测化简过程：
  ```lean
  set_option trace.Meta.Tactic.simp.rewrite true in
  example : ... := by simp
  ```
  （选项名以本机版本为准；Mathlib 亦提供 `simp?` 输出。）

## 8. 证明工程与可信性

- **未完成证明**：`sorry` 会让文件编译通过并产生警告；`admit` 等价。提交前搜索
  `sorry`/`admit`，并在总结中如实说明。
- **公理审计**：
  ```lean
  #print axioms my_theorem
  ```
  标准数学定理通常只依赖 `propext`、`Classical.choice`、`Quot.sound`（若用到经典/
  商类型）；若出现自定义 `axiom` 或 `Lean.ofReduceBool`（`native_decide` 等）需明确说明。
- **避免不必要公理**：能用构造性证明就不用 `Classical.choice`；数值计算能用
  `decide`/`norm_num` 证明就不换成 `native_decide`；不要用 `axiom` 把待证命题直接
  当假设引入。
- **声明最小化**：每个引理把假设写全（不依赖全局 `variable` 的意外实例）；优先
  `private lemma` 处理实现细节。
- **性能**：慢文件常见原因：`simp` 展开大项、类型类搜索爆炸、`ring`/`linarith` 处理
  巨大表达式、重复 `import Mathlib`（可拆为按需 import）。Mathlib 有 `How to speed up
  a Mathlib file` 指南（链接在 `learning-resources.md`）。
- **调试类型不匹配**：
  1. 用 `#check`、`#check @f` 看真实类型；
  2. `set_option pp.all true` 看隐式参数与宇宙；
  3. 把目标拆成 `have`/`suffices` 逐步对齐；
  4. 检查强制转换 `↑` 与重载（`+`、`*`、`≤` 可能解析到不同实例）；
  5. 用 `exact?`/`apply?` 找 Mathlib 匹配引理。
- **lint 与回归**：改动库时运行项目测试/构建；Mathlib 项目有 `lake exe lint` 等
  工具（见 toolchain 文档与 Mathlib 贡献指南）。

## 9. 最小 tactic 速查（按目标形状）

| 目标/假设形状 | 首选 tactic | 备注 |
|---|---|---|
| `P → Q` | `intro h` | 然后按 `Q` 类型继续 |
| `∀ x, P x` | `intro x` / `intros` | |
| `P ∧ Q` | `constructor` / `refine ⟨?_, ?_⟩` | |
| `P ∨ Q` | `left` / `right` | |
| `∃ x, P x` | `use w` / `refine ⟨w, ?_⟩` | |
| `a = b` 可化简 | `rfl` / `simp` | `rfl` 只做定义等价 |
| 等式重写 | `rw [h]` | 反向 `← h` |
| 逻辑组合 | `tauto` / `aesop` / `grind` | 视环境与规模 |
| 线性算术 | `omega` / `linarith` | `omega` 限 Nat/Int |
| 交换环恒等式 | `ring` / `ring_nf` | 需交换半环实例 |
| 数值算术 | `norm_num` / `decide` | 可判定实例 |
| 需要假设中的 `∧`/`∃` | `rcases h with ⟨...⟩` / `obtain` | |
| 构造子分类 | `cases h` / `induction h` | |
| 展开定义 | `simp [f]` / `unfold f` | 注意爆炸 |
| 外延性 | `ext` / `funext` | 需 ext 引理 |
| 目标被 `¬` 包裹 | `intro h` / `by_contra` | |
| 用更易证的命题替换 | `suffices h : P by ...` | |

## 10. 常见证明坑

- 把 `Nat` 算术交给 `linarith`：Nat 不是有序域；优先 `omega` 或先把 `ℕ` 转成
  `ℤ`/`ℚ`（`norm_num`/`omega` 可处理部分）。
- 未提供分母非零条件就 `field_simp`：会生成额外子目标，甚至把零除当自由变量。
- 用 `simp` 整包展开大定义导致超时：改 `simp only` 或 `unfold` 指定一处。
- `rw` 找不到匹配：目标中实例/强制转换与引理不一致；用 `#check` 与 `simp only` 对齐，
  或先把表达式标注清楚类型。
- `induction` 后归纳假设太弱：`generalizing` 泛化被依赖变量，或 `revert` 假设。
- `decide` 失败：目标不属于 `Decidable` 或实例不存在；`Prop` 可判定性不等于命题真假。
- `exact` 报类型不匹配但肉眼相同：隐式参数/定义等价未展开；试 `simpa`、`convert`、
  `show` 后继续。
- `sorry` 后继续开发忘记完成：把“无 sorry”列入验收标准并用 grep 检查。
