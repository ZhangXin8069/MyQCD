import Lean

/-!
# 07 宏、语法扩展与简单 tactic（依赖 Lean 核心，不依赖 Mathlib）

演示 `macro`、`syntax`/`macro_rules` 与 `elab` 自定义 tactic。
运行方式：`lean 07_metaprogramming.lean`（需要 Lean 4 工具链）。
-/

open Lean Elab Tactic

-- 宏：my_rfl 展开为 rfl tactic
macro "my_rfl" : tactic => `(tactic| rfl)

example : (1 : Nat) = 1 := by my_rfl

-- 语法扩展 + 宏规则：double_nat 42 展开为 42 + 42
syntax "double_nat" term : term

macro_rules
  | `(term| double_nat $x:term) => `(term| $x + $x)

#eval double_nat 21

-- 自定义 tactic：要求恰有一个目标并用 rfl 关闭
elab "close_by_rfl" : tactic => do
  let gs ← getGoals
  match gs with
  | [_] => evalTactic (← `(tactic| rfl))
  | _ => throwError "close_by_rfl expects exactly one goal"

example : 2 + 0 = 2 := by close_by_rfl
