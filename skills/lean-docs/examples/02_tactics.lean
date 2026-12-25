import Mathlib
/-!
# 02 证明与 tactic 示例（依赖 Mathlib）

运行方式：在已配置匹配版本 mathlib 的 Lake 项目根目录执行
`lake env lean 02_tactics.lean`。若本机没有 mathlib 缓存，此文件为未编译状态。
-/


-- 逻辑：蕴含与精确匹配
example (P Q : Prop) (hp : P) (himp : P → Q) : Q := by
  exact himp hp

example (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  rcases h with ⟨hp, hq⟩
  exact ⟨hq, hp⟩

example (P Q : Prop) (hp : P) : P ∨ Q := by
  left
  exact hp

example (P Q : Prop) (h : P ∨ Q) : Q ∨ P := by
  rcases h with hp | hq
  · right
    exact hp
  · left
    exact hq

example (P Q : Prop) (h : P → Q) (hq : ¬ Q) : ¬ P := by
  intro hp
  exact hq (h hp)

example (P : Prop) : ¬¬ P → P := by
  intro h
  by_contra hp
  exact h hp

-- apply / refine / obtain / have / suffices
example (P Q : Prop) (h : P → Q) (hp : P) : Q := by
  apply h
  exact hp

example (P Q : Prop) (h : P ∧ Q) : P := by
  obtain ⟨hp, _⟩ := h
  exact hp

example (a b : ℝ) : a + b = b + a := by
  have h : a + b = b + a := add_comm a b
  exact h

example (P Q : Prop) (hp : P) (h : P → Q) : Q := by
  suffices hp' : P by exact h hp'
  exact hp

-- 等式重写与 calc
example (a b : ℝ) (h : a = b) : a ^ 2 = b ^ 2 := by
  rw [h]

example (a b c : ℝ) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := by
  calc
    a ≤ b := h1
    _ ≤ c := h2

-- 简化与算术
example (n : ℕ) : n + 0 = n := by simp

example (n : ℕ) : n + 0 = n := by simp only [Nat.add_zero]

example (n : ℕ) (h : n + 0 = 5) : n = 5 := by
  simpa using h

example (a b : ℕ) : a + b = b + a := by omega

example (x y : ℝ) : (x + y) ^ 2 = x ^ 2 + 2 * x * y + y ^ 2 := by ring

example (x : ℝ) (hx : 0 ≤ x) : 0 < x + 1 := by linarith

example : (3 : ℚ) / 4 + 1 / 4 = 1 := by norm_num

example (x : ℝ) : 0 ≤ x ^ 2 := by positivity

example : (3 : Nat) < 5 := by decide

-- 归纳与分情况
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

example (n : ℕ) : n = 0 ∨ ∃ m, n = m + 1 := by
  cases n with
  | zero => left; rfl
  | succ m => right; exact ⟨m, rfl⟩

-- 存在量词
example : ∃ n : ℕ, n + n = 6 := by
  refine ⟨3, ?_⟩
  norm_num

-- 外延性
example (f g : ℕ → ℕ) (h : ∀ n, f n = g n) : f = g := by
  funext n
  exact h n

-- 互推/等价
example {P Q : Prop} (h : P ↔ Q) (hp : P) : Q := by
  rw [h] at hp
  exact hp
