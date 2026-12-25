import Mathlib
/-!
# 03 归纳类型、结构体与类型类（依赖 Mathlib）

演示数据结构定义、模式匹配、`deriving`、结构投影、类型类与实例。
运行方式：在已配置 mathlib 的项目根目录执行 `lake env lean 03_inductive_structures_classes.lean`。
-/


-- 归纳表达式语言：AST、求值与结构递归
inductive Expr where
  | const : ℤ → Expr
  | add : Expr → Expr → Expr
  deriving Repr, DecidableEq

def Expr.eval : Expr → ℤ
  | .const n => n
  | .add a b => a.eval + b.eval

#eval Expr.eval (.add (.const 2) (.const 3))

theorem Expr.eval_add (a b : Expr) :
    (Expr.add a b).eval = a.eval + b.eval := rfl

-- 结构体、字段与更新语法
structure Point where
  x : Int
  y : Int
  deriving Repr, DecidableEq

def Point.translate (p : Point) (dx dy : Int) : Point :=
  { x := p.x + dx, y := p.y + dy }

example (p : Point) (dx dy : Int) :
    (p.translate dx dy).x = p.x + dx := rfl

example (p : Point) : (p.translate 1 0) = { p with x := p.x + 1 } := by
  simp [Point.translate]

-- 递归索引族：长度索引向量
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} : α → Vec α n → Vec α (n + 1)

def Vec.length {α : Type} {n : Nat} : Vec α n → Nat
  | .nil => 0
  | .cons _ v => v.length + 1

-- 类型类与实例：手写简化乘法半群
class MulMonoid' (α : Type) where
  one : α
  mul : α → α → α
  one_mul : ∀ a, mul one a = a
  mul_one : ∀ a, mul a one = a
  mul_assoc : ∀ a b c, mul (mul a b) c = mul a (mul b c)

instance : MulMonoid' ℕ where
  one := 1
  mul := Nat.mul
  one_mul := Nat.one_mul
  mul_one := Nat.mul_one
  mul_assoc := Nat.mul_assoc

example (n : ℕ) : MulMonoid'.mul MulMonoid'.one n = n := by
  exact MulMonoid'.one_mul n

-- 枚举与 deriving
inductive Direction where
  | north
  | south
  | east
  | west
  deriving DecidableEq, Repr

#eval [Direction.north, Direction.south, Direction.east, Direction.west].length

-- 记录型结构与 deriving DecidableEq 的等式判定
structure Config where
  dim : Nat
  coupling : ℚ
  deriving Repr, DecidableEq, BEq

#eval Config.mk 4 (1 / 2 : ℚ) == Config.mk 4 (1 / 2 : ℚ)
