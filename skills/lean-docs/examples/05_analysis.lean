import Mathlib
/-!
# 05 分析、极限与导数（依赖 Mathlib）

演示连续性、导数与序列极限的最小证明。
运行方式：在已配置 mathlib 的项目根目录执行 `lake env lean 05_analysis.lean`。
-/


-- 连续性
example : Continuous (fun x : ℝ => 3 * x + 1) := by
  continuity

example (x : ℝ) : ContinuousAt (fun y : ℝ => y ^ 2) x := by
  fun_prop

-- 导数：x² 在 x 处导数为 2x
example (x : ℝ) : HasDerivAt (fun y : ℝ => y ^ 2) (2 * x) x := by
  simpa using hasDerivAt_pow 2 x

-- 导数：exp 的导数
example (x : ℝ) : HasDerivAt Real.exp (Real.exp x) x :=
  Real.hasDerivAt_exp x

-- 序列极限：1 / (n + 1) → 0
example : Filter.Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) Filter.atTop (nhds 0) := by
  simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
