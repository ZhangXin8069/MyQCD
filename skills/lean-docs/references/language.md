# Lean 4 语言核心

本文件整理 Lean 4 的类型系统、声明语法、归纳类型、类型类、命名空间与模块系统。
版本口径：在线 Language Reference（2026-12-25 抓取）描述 Lean 4.38.0-rc2；本库 SC
集群实测工具链为 Lean 4.33.0。新特性（尤其模块系统相关命令）使用前先核对本机版本。
来源与链接见 `sources.md`。

## 1. 心智模型：依赖类型论

- Lean 4 基于**依赖类型论**（其核心为归纳构造演算 CIC 的实现）。每个表达式都有类型，
  类型本身也是术语，可以依赖值（如 `Vector α n` 依赖长度 `n`）。
- **命题即类型，证明即项**（Curry–Howard 对应）：
  - 命题 `P : Prop` 是一个类型；证明 `h : P` 是该类型的项。
  - `Prop` 是证明无关的（proof irrelevance）：同一命题的任意两个证明定义上相等。
  - 数据/计算使用 `Type`（`Type 0`、`Type 1`、…，统一记作 `Sort (u+1)`）；`Prop`
    是 `Sort 0`。
- **宇宙（universe）**：`Type u`、`Sort u`；Lean 的宇宙**不累积**（`Type u` 不是
  `Type (u+1)` 的子类型），但每个类型都可以提升到更高宇宙（`ULift`、`.lift`）。
- **小内核**：elaborator、tactic、宏只负责构造证明项；内核只检查证明项是否具有所声明
  的类型。因此 tactic 的 bug 不会破坏可靠性，前提是内核与所用公理是可信的。
  Lean 的标准公理包括 `propext`、`Classical.choice`、`Quot.sound`（使用 classical
  推理或商类型时会出现在 `#print axioms` 中）。
- **可计算与不可计算**：`def` 默认可编译求值（`#eval`）；使用经典选择、实数/复数分析
  等不可计算内容时声明 `noncomputable def`。`theorem` 只用于证明，不产生运行时代码。

## 2. 基本语法与命令

```lean
-- 单行注释
/- 块注释，可嵌套 /-
   嵌套块注释 -/ 结束 -/
/-! 文档注释（docstring），用于生成文档 -/

-- 查询与求值
#check Nat.add_comm
#check (fun (n : Nat) => n + 1)
#print Nat.add
#eval 2 + 3
```

- 标识符允许 Unicode：`∀`、`∃`、`→`、`↦`、`λ`、`≤`、`∈`、`∑`、`∫`、`ℕ`、`ℝ`、`ℂ`。
  VS Code 中输入反斜杠命令（如 `\forall`、`\to`、`\lambda`、`\le`、`\sum`、`\R`）。
- 命令（command）在文件顶层执行，如 `def`、`theorem`、`#check`、`namespace`、
  `open`、`set_option`、`attribute`、`example`。
- `example : P := proof` 用于演示或测试，不产生可引用的声明。
- 常用选项：
  ```lean
  set_option pp.all true                 -- 打印完全展开的项，调试类型不匹配
  set_option pp.universes true           -- 显示宇宙参数
  set_option autoImplicit false          -- 禁用自动隐式变量（Mathlib 风格推荐）
  set_option maxHeartbeats 400000        -- 放宽 elaboration 时间预算
  ```

## 3. 项、函数与绑定器

```lean
-- 函数：λ 抽象与应用
#check fun (x : Nat) => x + 1
#eval (fun (x : Nat) => x + 1) 41

-- 依赖函数类型（Π 类型）：返回类型可依赖参数
#check (fun (α : Type) (x : α) => x)         -- {α : Type} → α → α（若 α 可推断）
#check ∀ (n : Nat), n = n

-- 隐式参数：花括号 {}；实例参数：[]
def myId {α : Type} (x : α) : α := x
#check myId (3 : Nat)        -- 3 被推断为 Nat
#check @myId                 -- 显示所有显式参数

-- let 与局部定义
#eval let x := 10; let y := 32; x + y

-- 依赖模式匹配
def pred? : Nat → Option Nat
  | 0 => none
  | n + 1 => some n

#eval pred? 5
```

- 箭头 `→` 是 `∀` 的非依赖简写；`A → B → C` 右结合。
- `{x : α}` 隐式绑定（由 elaborator 推断），`[inst : C α]` 类型类实例绑定，
  `{{x : α}}` / `⦃x : α⦄` 为严格隐式（只在后续显式参数需要时插入）。
- `@f` 关闭隐式参数自动插入，把全部参数显式写出。
- 控制流：`if ... then ... else ...`（需 `Decidable` 条件或 `if h : ...`）、
  `match`、`do` 块（`IO`/`MetaM`/`TacticM` 等 monad）。

## 4. 声明：def / theorem / lemma / abbrev / opaque

```lean
def double (n : Nat) : Nat := n + n

abbrev Twice (n : Nat) : Nat := 2 * n     -- 可展开的缩写，常用于记号

theorem double_eq_twice (n : Nat) : double n = Twice n := by
  unfold double Twice
  omega

lemma helper (a b : Nat) : a + b = b + a := Nat.add_comm a b

private theorem internal_fact : (1 : Nat) + 1 = 2 := by decide

noncomputable def choose0 (α : Type) [Nonempty α] : α := Classical.choice ‹Nonempty α›

opaque secret (n : Nat) : Nat := n + 1   -- 有实现但对外不可见（内核仍可信）
```

- `theorem` 与 `lemma` 在 Lean 4 中基本等价（`lemma` 是 Mathlib 常用写法）；
  文档字符串用 `/-! ... -/`（模块级）或 `/-- ... -/`（声明前）。
- **定理证明不影响计算**：`theorem` 只用于验证命题；需要运行的值用 `def`。
- `abbrev` 与 `instance` 在模块系统中默认公开其值（`@[expose]`），普通 `def` 的值
  默认私有，下游要展开需 `@[expose]`（见 §9）。
- 属性示例：
  ```lean
  @[simp] theorem add_zero' (n : Nat) : n + 0 = n := Nat.add_zero n
  @[ext] theorem point_ext ... -- 自定义外延性
  @[reducible] def ...         -- 控制定义等价展开透明度
  ```
  属性只影响 elaboration/tactic，不改变内核接受与否；`@[simp]` 是常用化简规则。

## 5. 归纳类型与结构

### 5.1 归纳类型（inductive）

```lean
inductive Nat' where
  | zero : Nat'
  | succ : Nat' → Nat'

inductive List' (α : Type) where
  | nil : List' α
  | cons : α → List' α → List' α

-- 参数化与索引
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} : α → Vec α n → Vec α (n + 1)

-- 递归与模式匹配
def Nat'.toNat : Nat' → Nat
  | .zero => 0
  | .succ n => n.toNat + 1

def Vec.length {α : Type} {n : Nat} : Vec α n → Nat
  | .nil => 0
  | .cons _ v => v.length + 1
```

- 构造子用 `.ctor` 简写或全名 `Nat'.succ`；`match` 支持嵌套/通配模式。
- 结构体（structure）本质是单构造子的归纳类型，带投影、字段语法与 η 规则：
  ```lean
  structure Point where
    x : Int
    y : Int
    deriving Repr, DecidableEq

  def origin : Point := { x := 0, y := 0 }
  #eval origin.x
  ```
- `deriving` 可自动生成 `Repr`、`DecidableEq`、`BEq`、`Inhabited`、`Ord` 等实例
  （取决于字段类型是否已有对应实例）。
- `structure` 可 `extends` 父结构，形成代数层级（Mathlib 类型类常用此模式）：
  ```lean
  structure AddSemigroup' (α : Type) where
    add : α → α → α
    add_assoc : ∀ a b c, add (add a b) c = add a (add b c)
  ```
- 递归函数的终止性由 equation compiler 检查：可用 `termination_by` 与
  `decreasing_by` 指定度量与证明；无结构递归可用良基递归 `WellFounded.fix`。
- 常见陷阱：索引族（indices）与参数（parameters）不同；模式匹配覆盖不完全会报错；
  `deriving` 失败通常因字段缺少实例。

## 6. 类型类与实例

```lean
class MyMonoid (α : Type) where
  one : α
  mul : α → α → α
  one_mul : ∀ a, mul one a = a
  mul_one : ∀ a, mul a one = a
  mul_assoc : ∀ a b c, mul (mul a b) c = mul a (mul b c)

instance : MyMonoid Nat where
  one := 1
  mul := Nat.mul
  one_mul := Nat.one_mul
  mul_one := Nat.mul_one
  mul_assoc := Nat.mul_assoc

example (n : Nat) : MyMonoid.mul MyMonoid.one n = n := by
  exact MyMonoid.one_mul n
```

- 类型类是一等公民：`class` 定义字段（可含证明字段），`instance` 提供实现；
  使用处写 `[MyMonoid α]`，tactic 与实例搜索自动合成。
- `instance` 可命名、赋优先级：`instance (priority := low) ...`；`attribute [instance]`。
- `outParam` 用于输出型参数（实例合成时不被当作需要搜索的输入），Mathlib 代数层级
  常见；不理解的读者先把它看作“由该参数反向决定”的提示。
- `default` 字段可给默认值；`to_additive`（Mathlib）自动生成加法版本。
- 实例搜索失败时检查：实例是否在作用域、是否被 `open`、类型类参数顺序、是否缺
  `Decidable` 或 `Fintype` 实例。性能问题可用 `set_option trace.Meta.synthInstance true` 观察。

## 7. 命名空间、section、变量与 open

```lean
namespace MyNamespace

section
variable (α : Type) (x : α)

def id' : α := x

#check id'            -- MyNamespace.id' 的隐式变量形式

end

end MyNamespace

open MyNamespace       -- 打开命名空间，后续可省略前缀
open scoped Matrix     -- 打开 scoped 记号/实例（如矩阵记号）
export MyNamespace (id')  -- 选择性导出
```

- `namespace ... end` 给声明加前缀；`section` 只分组变量，不改变名字。
- `variable` 声明的变量在后续声明中自动成为隐式参数（若未显式使用）；可写
  `variable {α : Type} [Inhabited α]`。
- 点号表示法（dot notation）：`x.foo` 会尝试解析 `Foo.foo x`，Mathlib 大量使用。
- `open scoped` 与 `open` 区别：前者打开 scoped 记号/实例，后者打开名字。

## 8. 化简、证明与 tactic 的入口

语言层与证明层分开看：

- `rfl`、`decide`、`omega`、`simp` 等 tactic 属于证明/elaboration 工具；
  详细用法、化简规则与调试见 `proofs-and-tactics.md`。
- 定义等价（definitional equality）由内核判定（β/δ/ι/η/ζ 归约），例如：
  ```lean
  example : (fun x : Nat => x) 3 = 3 := rfl
  example : (2 : Nat) + 2 = 4 := rfl   -- Nat 的递归定义直接归约
  ```
- `change`、`show`、`unfold`、`rw` 用于把目标改写成内核可识别的形式；不要用
  `change` 强行制造错误的定义等价。

## 9. 模块系统（较新版本特性）

Lean 4 的模块系统用于控制模块间可见性与编译期/运行期代码，语义要点如下
（详见来源 `module-system-quickstart.html`；使用前确认本机版本支持 `module`）：

- 文件顶部写 `module` 才是模块文件；**模块文件不能导入非模块文件**；非模块文件可
  导入模块文件但会失去部分增量与隔离收益。
- 可见性：
  - `import A`：把 A 的 public 作用域导入当前模块的 private 作用域；
  - `public import A`：把 A 的 public 作用域导入当前模块的 public 作用域，下游可传递获得；
  - `import all A`：放弃隔离，连带读取 A 的 private 作用域（应避免；`public import all`
    不允许）。
- 声明默认 private，`public def`/`public section` 公开到 public 作用域；`private` 可
  在 public section 中反向标记。
- 值可见性：普通 `public def` 的值仍默认 private；下游想展开定义需 `@[expose]`。
  `abbrev` 与 `instance` 若为 public 默认带 `@[expose]`；`theorem` 的证明值总是 private
  （proof irrelevance 使下游无需加载证明）。
- `meta` 控制代码阶段：`meta def` 在 elaboration 时可执行；runtime 代码与 meta 代码
  不能互相引用，除非通过允许的 import 提升（`meta import` 可把 runtime 代码提升到
  meta 阶段）；`public meta import` 传播可呈现的 meta 代码。
- 结论：日常数学文件可继续使用非模块文件；需要大型项目优化构建或封装 API 时再启用
  模块系统，并遵循“默认不 public import，确需 API 才公开”的原则。

## 10. 记号、宏与元编程入门

- Lean 的语法本身大量由宏与 elaborator 定义；自定义扩展示例：

  ```lean
  import Lean

  -- 语法与宏：把关键字展开为已有语法
  macro "my_rfl" : tactic => `(tactic| rfl)

  example : (1 : Nat) = 1 := by my_rfl

  -- 语法声明 + 宏规则
  syntax "double" term : term

  macro_rules
    | `(term| double $x:term) => `(term| $x + $x)

  #eval double 21

  -- 自定义 tactic（elab）
  open Lean Elab Tactic in
  elab "close_by_rfl" : tactic => do
    let gs ← getGoals
    match gs with
    | [_] => evalTactic (← `(tactic| rfl))
    | _ => throwError "close_by_rfl expects exactly one goal"

  example : 2 + 0 = 2 := by close_by_rfl
  ```

- 元编程 monad 速览（Mathlib 文档 `The monad map` 有完整图）：
  - `MetaM`：访问/构造表达式、环境、类型检查；
  - `TacticM`：操作目标状态；
  - `CommandElabM`：展开命令；
  - `TermElabM`：展开项。
- 学习建议：先掌握 `Functional Programming in Lean` 的 monad 章节与
  `Metaprogramming in Lean 4`，再写 tactic；宏展开错误用 `set_option trace.Macro.expansion true`。
- 注意：`syntax`/`macro`/`elab` 属于编译期扩展，普通数学证明不需要；不要把无法编译
  的宏当作稳定 API。

## 11. 惯用写法与常见坑

- 先定义小类型与函数，再声明 theorem；`example` 用于试验，不进入公共 API。
- 隐式参数让写的代码更短，但排查错误时用 `@f` 或 `set_option pp.all true` 看全貌。
- `Nat`/`Int` 与 `ℝ`/`ℂ` 的强制转换：`Nat.cast`、`Int.cast`、`↑n`；混合类型时显式标注
  `(n : ℚ)` 或用 `norm_num`，避免 elaborator 猜错类型。
- 不要用 `Float` 做需要证明的实数计算（浮点仅有近似语义）；证明用 `ℝ`/`ℚ`/`ℂ`，
  数值评估另外做。
- `#eval` 不能运行含 `noncomputable` 的定义；`#eval` 与 `#reduce` 都不同于证明。
- 声明名冲突时用命名空间限定；Mathlib 习惯把定义放进对应命名空间并用点号/`open`。
- 类型类实例不要定义在同一类型的多个等价实例上（非典型实例应加优先级或封装）。
- 修改已有库时先 `#check` 确认当前版本签名；Lean 4 与 Mathlib API 会随版本演进。
