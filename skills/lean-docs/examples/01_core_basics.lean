/-!
# 01 核心语法与基础证明（仅依赖默认 prelude）

本文件不导入 Mathlib，演示：
- 命题即类型、`rfl`、`decide`、`omega`；
- 函数、递归定义与归纳类型；
- 结构体、模式匹配、基础类型类与命名空间。

运行方式：`lean 01_core_basics.lean`（需要 Lean 4 工具链，不依赖 mathlib）。
-/

-- 查询类型与求值
#check Nat
#check (fun (n : Nat) => n + 1)
#eval 2 + 3

-- 命题即类型：证明就是该类型的项
theorem one_plus_one : (1 : Nat) + 1 = 2 := by decide

example (n : Nat) : n = n := rfl

example (α : Type) (x : α) : x = x := rfl

-- 函数定义与递归
def double (n : Nat) : Nat := n + n

#eval double 21

theorem double_eq_two_mul (n : Nat) : double n = 2 * n := by
  unfold double
  omega

-- 归纳类型与模式匹配
inductive Color where
  | red
  | green
  | blue
  deriving DecidableEq, Repr

def isRed : Color → Bool
  | .red => true
  | _ => false

#eval isRed .red
#eval isRed .blue

-- 参数化归纳类型 + 结构递归：树的大小
inductive Tree (α : Type) where
  | leaf : Tree α
  | node : Tree α → α → Tree α → Tree α

def Tree.size {α : Type} : Tree α → Nat
  | .leaf => 0
  | .node l _ r => l.size + 1 + r.size

#eval Tree.size (.node .leaf (42 : Nat) (.node .leaf 7 .leaf))

-- 结构体与投影
structure Vec2 where
  x : Int
  y : Int
  deriving Repr, DecidableEq

def Vec2.add (a b : Vec2) : Vec2 :=
  { x := a.x + b.x, y := a.y + b.y }

#eval Vec2.add ⟨1, 2⟩ ⟨3, 4⟩

example (a b : Vec2) : (Vec2.add a b).x = a.x + b.x := rfl

-- 类型类与实例（手写简化版）
class BinaryOp (α : Type) where
  op : α → α → α
  assoc : ∀ a b c : α, op (op a b) c = op a (op b c)

instance : BinaryOp Nat where
  op := Nat.add
  assoc := Nat.add_assoc

example (a b c : Nat) :
    BinaryOp.op (BinaryOp.op a b) c = BinaryOp.op a (BinaryOp.op b c) := by
  exact BinaryOp.assoc a b c

-- 命名空间与限定名
namespace Demo

def answer : Nat := 42

theorem answer_eq : answer = 42 := rfl

end Demo

#check Demo.answer
#eval Demo.answer
