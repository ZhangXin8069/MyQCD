import Mathlib
/-!
# 06 QCD 代数示例：SU(2) 的 Pauli 矩阵与迹

演示如何用 Lean/Mathlib 的 2×2 复矩阵形式化 QCD/SU(2) 的基本代数骨架：
- Pauli 矩阵 σx, σy, σz 的平方；
- 交换子 [σx, σy] = 2 i σz（按本文件矩阵约定）；
- 迹：Tr σz = 0、Tr(σz²) = 2；
- 矩阵迹的循环性与共轭不变性（规范变换下闭路迹不变的最小模型）。

物理约定：本文件直接使用 Pauli 矩阵 σᵃ 而非 Tᵃ = σᵃ/2；若换用 Tᵃ，交换子
系数会相应变化（见 references/physics-qcd.md §2）。

运行方式：在已配置 mathlib 的项目根目录执行 `lake env lean 06_qcd_su2_example.lean`。
本文件不是完整格点 QCD 形式化，只是已验证的有限维代数起点。
-/


open Matrix
open scoped Matrix

noncomputable def sigmaX : Matrix (Fin 2) (Fin 2) ℂ :=
  !![0, 1; 1, 0]

noncomputable def sigmaY : Matrix (Fin 2) (Fin 2) ℂ :=
  !![0, -Complex.I; Complex.I, 0]

noncomputable def sigmaZ : Matrix (Fin 2) (Fin 2) ℂ :=
  !![1, 0; 0, -1]

noncomputable def matCommutator (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin 2) (Fin 2) ℂ :=
  A * B - B * A

lemma sigmaX_mul_self : sigmaX * sigmaX = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [sigmaX, Matrix.mul_apply, Fin.sum_univ_two]

lemma sigmaY_mul_self : sigmaY * sigmaY = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [sigmaY, Matrix.mul_apply, Fin.sum_univ_two, Complex.I_mul_I]

lemma sigmaZ_mul_self : sigmaZ * sigmaZ = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [sigmaZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma comm_sigmaX_sigmaY :
    matCommutator sigmaX sigmaY = (2 * Complex.I) • sigmaZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [matCommutator, sigmaX, sigmaY, sigmaZ] <;>
    ring

lemma trace_sigmaZ : sigmaZ.trace = 0 := by
  simp [sigmaZ, Matrix.trace]

lemma trace_sigmaZ_sq : (sigmaZ * sigmaZ).trace = 2 := by
  rw [sigmaZ_mul_self]
  simp [Matrix.trace]

-- 迹的循环性（2×2 情形）
lemma trace_mul_comm_2x2 (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    (A * B).trace = (B * A).trace := by
  simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two]
  ring

-- 共轭不变性：规范变换 g U g⁻¹ 的迹等于 U 的迹
lemma trace_conj_2x2 (g ginv U : Matrix (Fin 2) (Fin 2) ℂ)
    (h_left : ginv * g = 1) :
    (g * U * ginv).trace = U.trace := by
  calc
    (g * U * ginv).trace = (ginv * (g * U)).trace := by
      rw [trace_mul_comm_2x2 (g * U) ginv]
    _ = ((ginv * g) * U).trace := by
      rw [Matrix.mul_assoc]
    _ = (1 * U).trace := by rw [h_left]
    _ = U.trace := by rw [one_mul]
