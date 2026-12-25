import Mathlib
/-!
# 04 代数与矩阵（依赖 Mathlib）

演示群论基本引理、域上计算、矩阵构造、矩阵乘法、迹与共轭不变性（2×2 情形）。
运行方式：在已配置 mathlib 的项目根目录执行 `lake env lean 04_algebra_matrices.lean`。
-/


open Matrix
open scoped Matrix

-- 群论：若 a * b = 1，则 b = a⁻¹
example {G : Type*} [Group G] (a b : G) (h : a * b = 1) : b = a⁻¹ := by
  calc
    b = a⁻¹ * (a * b) := by simp
    _ = a⁻¹ * 1 := by rw [h]
    _ = a⁻¹ := by simp

example {G : Type*} [Group G] (a : G) : a⁻¹⁻¹ = a := by simp

-- 有理数、复数与精确计算
example : (1 : ℚ) + 1 = 2 := by norm_num
example : (1 : ℂ) * Complex.I = Complex.I := by simp

-- 2×2 复矩阵
noncomputable def mat2 (a b c d : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![a, b; c, d]

noncomputable def I2 : Matrix (Fin 2) (Fin 2) ℂ := 1

example : mat2 1 0 0 1 = I2 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [mat2, I2]

example : (I2 * I2).trace = 2 := by
  simp [I2, Matrix.trace]

-- 迹的循环性（矩阵 2×2）
example (A B : Matrix (Fin 2) (Fin 2) ℂ) : (A * B).trace = (B * A).trace := by
  simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two]
  ring

-- 共轭不变性：若 g⁻¹ * g = 1，则 trace (g U g⁻¹) = trace U
example (g ginv U : Matrix (Fin 2) (Fin 2) ℂ)
    (h_left : ginv * g = 1) :
    (g * U * ginv).trace = U.trace := by
  calc
    (g * U * ginv).trace = (ginv * (g * U)).trace := by
      rw [Matrix.trace_mul_comm (g * U) ginv]
    _ = ((ginv * g) * U).trace := by
      rw [Matrix.mul_assoc]
    _ = (1 * U).trace := by rw [h_left]
    _ = U.trace := by rw [one_mul]
