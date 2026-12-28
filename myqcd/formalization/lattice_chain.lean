import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Data.Complex.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Abel
import Mathlib.Analysis.SpecialFunctions.Log.Basic

open Matrix
open scoped Matrix

/-!
# 格点 QCD 推导链：组态 → 场强张量 / 传播子 → 2pt → 有效质量 → 3pt → 裸矩阵元

本文件是 MyQCD 的 Lean 4 正式形式化入口（由 `myqcd.formalization` 暴露）：

1. **组态 → 场强张量**：`GaugeConfig`/`GaugeMap`，有符号路径乘积 `pathProd`，
   plaquette、四路径 Clover 项 `cloverTerm` 与反对称场强张量 `fieldStrength`；
   证明路径端点变换、规范协变、反对称性以及场强/Wilson 圈迹的规范不变性。
2. **组态 → 传播子**：`Propagator D` 为 Dirac 算符矩阵 `D` 的双侧逆，证明唯一性、
   `D (S η) = η`、`γ5 D γ5 = Dᴴ → γ5 S γ5 = Sᴴ` 及传播子两点迹的定义无关性。
3. **中间量 → 2pt → 有效质量**：单态/两态谱表示、夸克与 Wilson 圈两点函数，
   有效质量 `m_eff(t) = -(1/δt) log(C(t+δt)/C(t))`；证明单态精确等于能量、
   振幅缩放不变与两态激发态振幅为零的基态恢复。
4. **3pt（连通图与非连通图）→ 裸矩阵元**：定义介子连通/非连通三点函数的 Wick
   收缩与总分解，证明非连通项因子化为闭合夸克环迹乘两点迹、环迹为零时非连通项
   消失；以比值法定义裸矩阵元，证明公共因子相消、单态谱表示与两态基态极限下
   精确提取裸矩阵元，并形式化双态拟合跃迁项与胶子非连通真空减除恒等式。

来源（`refer/` 本地只读文档与 PyQCD 代码，详见 `myqcd/formalization/README.md`）：
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90,107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249,380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858`

边界：这是有限维复矩阵代数与谱模型层面的精确证明，不替代真实系综、非微扰
矩阵元、连续极限或完整圈积分验证。文件末尾的 `#latex_export` 会读取 Lean 环境
生成同目录 `lattice_chain.tex`（定理陈述与公理审计自动导出）。
-/

namespace LatticeChain

/-- 4 维周期格点（每方向长度 3，仅作有限代数模型）。 -/
abbrev Site := Fin 4 → ZMod 3
abbrev Dir := Fin 4
abbrev ColorMatrix := Matrix (Fin 3) (Fin 3) ℂ

/-- 沿 `+μ` 方向平移一格。 -/
def shiftPos (x : Site) (μ : Dir) : Site := x + Pi.single μ (1 : ZMod 3)

/-- 沿 `-μ` 方向平移一格。 -/
def shiftNeg (x : Site) (μ : Dir) : Site := x - Pi.single μ (1 : ZMod 3)

lemma shiftPos_comm (x : Site) (μ ν : Dir) :
    shiftPos (shiftPos x μ) ν = shiftPos (shiftPos x ν) μ := by
  simp [shiftPos, add_comm, add_left_comm]

lemma shiftNeg_comm (x : Site) (μ ν : Dir) :
    shiftNeg (shiftNeg x μ) ν = shiftNeg (shiftNeg x ν) μ := by
  simp [shiftNeg, sub_eq_add_neg, add_assoc, add_comm, add_left_comm]

lemma shiftPos_shiftNeg (x : Site) (μ : Dir) :
    shiftPos (shiftNeg x μ) μ = x := by
  simp [shiftPos, shiftNeg]

lemma shiftNeg_shiftPos (x : Site) (μ : Dir) :
    shiftNeg (shiftPos x μ) μ = x := by
  simp [shiftPos, shiftNeg]

/-- 带显式双侧逆的规范链接组态（对应色空间 3×3 复矩阵）。 -/
structure GaugeConfig where
  U : Site → Dir → ColorMatrix
  Uinv : Site → Dir → ColorMatrix
  left_inv : ∀ x μ, Uinv x μ * U x μ = 1
  right_inv : ∀ x μ, U x μ * Uinv x μ = 1

/-- 局域规范变换。 -/
structure GaugeMap where
  g : Site → ColorMatrix
  ginv : Site → ColorMatrix
  left_inv : ∀ x, ginv x * g x = 1
  right_inv : ∀ x, g x * ginv x = 1

/-- 规范链接变换 `U_μ(x) ↦ g(x) U_μ(x) g(x+μ)^{-1}`。 -/
def GaugeConfig.gauge (c : GaugeConfig) (h : GaugeMap) : GaugeConfig where
  U x μ := h.g x * c.U x μ * h.ginv (shiftPos x μ)
  Uinv x μ := h.g (shiftPos x μ) * c.Uinv x μ * h.ginv x
  left_inv x μ := by
    simp only [Matrix.mul_assoc]
    rw [← Matrix.mul_assoc (h.ginv x) (h.g x) (c.U x μ * h.ginv (shiftPos x μ))]
    rw [h.left_inv x, Matrix.one_mul]
    rw [← Matrix.mul_assoc (c.Uinv x μ) (c.U x μ) (h.ginv (shiftPos x μ))]
    rw [c.left_inv x μ, Matrix.one_mul, h.right_inv (shiftPos x μ)]
  right_inv x μ := by
    simp only [Matrix.mul_assoc]
    rw [← Matrix.mul_assoc (h.ginv (shiftPos x μ)) (h.g (shiftPos x μ))
      (c.Uinv x μ * h.ginv x)]
    rw [h.left_inv (shiftPos x μ), Matrix.one_mul]
    rw [← Matrix.mul_assoc (c.U x μ) (c.Uinv x μ) (h.ginv x)]
    rw [c.right_inv x μ, Matrix.one_mul, h.right_inv x]

/-- 有符号方向：`true` 表示 `+μ`，`false` 表示 `-μ`。 -/
abbrev SignedDir := Bool × Dir

/-- 从 `x` 沿有符号方向走一步。 -/
def stepSite (x : Site) (e : SignedDir) : Site :=
  if e.1 then shiftPos x e.2 else shiftNeg x e.2

/-- 从 `x` 出发沿有符号方向的链接矩阵；负方向使用相应起点的逆链接。 -/
def linkAt (c : GaugeConfig) (x : Site) (e : SignedDir) : ColorMatrix :=
  if e.1 then c.U x e.2 else c.Uinv (shiftNeg x e.2) e.2

/-- 路径终点。 -/
def lastSite (x : Site) : List SignedDir → Site
  | [] => x
  | e :: rest => lastSite (stepSite x e) rest

/-- 沿路径的链接乘积 `P[U]`。 -/
def pathProd (c : GaugeConfig) (x : Site) : List SignedDir → ColorMatrix
  | [] => 1
  | e :: rest => linkAt c x e * pathProd c (stepSite x e) rest

lemma linkAt_gauge (c : GaugeConfig) (h : GaugeMap) (x : Site) (e : SignedDir) :
    linkAt (c.gauge h) x e = h.g x * linkAt c x e * h.ginv (stepSite x e) := by
  obtain ⟨s, μ⟩ := e
  cases s
  · -- negative direction
    simp [linkAt, GaugeConfig.gauge, stepSite, shiftPos_shiftNeg]
  · simp [linkAt, GaugeConfig.gauge, stepSite]

/-- 开路径端点变换公式：`P[U] ↦ Ω(start) P[U] Ω(end)^{-1}`。 -/
theorem pathProd_gauge (c : GaugeConfig) (h : GaugeMap) (x : Site)
    (steps : List SignedDir) :
    pathProd (c.gauge h) x steps =
      h.g x * pathProd c x steps * h.ginv (lastSite x steps) := by
  induction steps generalizing x with
  | nil =>
      simp [pathProd, lastSite, h.right_inv x]
  | cons e rest ih =>
      simp only [pathProd, lastSite]
      rw [linkAt_gauge]
      rw [ih (stepSite x e)]
      simp only [Matrix.mul_assoc]
      rw [← Matrix.mul_assoc (h.ginv (stepSite x e)) (h.g (stepSite x e))
        (pathProd c (stepSite x e) rest * h.ginv (lastSite (stepSite x e) rest))]
      rw [h.left_inv (stepSite x e), Matrix.one_mul]

/-- 闭合路径的迹在规范变换下不变。 -/
lemma trace_conj_mul (g ginv A : ColorMatrix) (h : ginv * g = 1) :
    (g * A * ginv).trace = A.trace := by
  calc
    (g * A * ginv).trace = (ginv * (g * A)).trace := by
      rw [Matrix.trace_mul_comm (g * A) ginv]
    _ = ((ginv * g) * A).trace := by rw [← Matrix.mul_assoc]
    _ = (1 * A).trace := by rw [h]
    _ = A.trace := by rw [one_mul]

theorem closedPath_trace_gauge_invariant (c : GaugeConfig) (h : GaugeMap)
    (x : Site) (steps : List SignedDir) (hclosed : lastSite x steps = x) :
    (pathProd (c.gauge h) x steps).trace = (pathProd c x steps).trace := by
  rw [pathProd_gauge, hclosed]
  exact trace_conj_mul (h.g x) (h.ginv x) (pathProd c x steps) (h.left_inv x)

/-- 标准正向 `(μ,ν)` plaquette 的四步路径。 -/
def plaquetteSteps (μ ν : Dir) : List SignedDir :=
  [(true, μ), (true, ν), (false, μ), (false, ν)]

/-- 正向 plaquette `P_{μν}(x)`。 -/
def plaquette (c : GaugeConfig) (x : Site) (μ ν : Dir) : ColorMatrix :=
  pathProd c x (plaquetteSteps μ ν)

/-- Clover 项的四个闭路顶点步骤（对应文献 eq:clover_Q）。 -/
def cloverSteps1 (μ ν : Dir) : List SignedDir :=
  [(true, μ), (true, ν), (false, μ), (false, ν)]

def cloverSteps2 (μ ν : Dir) : List SignedDir :=
  [(true, ν), (false, μ), (false, ν), (true, μ)]

def cloverSteps3 (μ ν : Dir) : List SignedDir :=
  [(false, ν), (true, μ), (true, ν), (false, μ)]

def cloverSteps4 (μ ν : Dir) : List SignedDir :=
  [(false, μ), (false, ν), (true, μ), (true, ν)]

/-- Clover 项 `Q_{μν}(x)`（文献 eq:clover_Q）。 -/
def cloverTerm (c : GaugeConfig) (x : Site) (μ ν : Dir) : ColorMatrix :=
  pathProd c x (cloverSteps1 μ ν)
  - pathProd c x (cloverSteps2 μ ν)
  + pathProd c x (cloverSteps3 μ ν)
  + pathProd c x (cloverSteps4 μ ν)

lemma lastSite_cloverSteps1 (x : Site) (μ ν : Dir) :
    lastSite x (cloverSteps1 μ ν) = x := by
  simp [lastSite, cloverSteps1, stepSite, shiftPos, shiftNeg, Bool.false_eq_true]
  abel

lemma lastSite_cloverSteps2 (x : Site) (μ ν : Dir) :
    lastSite x (cloverSteps2 μ ν) = x := by
  simp [lastSite, cloverSteps2, stepSite, shiftPos, shiftNeg, Bool.false_eq_true]
  abel

lemma lastSite_cloverSteps3 (x : Site) (μ ν : Dir) :
    lastSite x (cloverSteps3 μ ν) = x := by
  simp [lastSite, cloverSteps3, stepSite, shiftPos, shiftNeg, Bool.false_eq_true]
  abel

lemma lastSite_cloverSteps4 (x : Site) (μ ν : Dir) :
    lastSite x (cloverSteps4 μ ν) = x := by
  simp [lastSite, cloverSteps4, stepSite, shiftPos, shiftNeg, Bool.false_eq_true]
  abel

lemma cloverSteps_closed (x : Site) (μ ν : Dir) :
    lastSite x (cloverSteps1 μ ν) = x
    ∧ lastSite x (cloverSteps2 μ ν) = x
    ∧ lastSite x (cloverSteps3 μ ν) = x
    ∧ lastSite x (cloverSteps4 μ ν) = x :=
  ⟨lastSite_cloverSteps1 x μ ν, lastSite_cloverSteps2 x μ ν,
    lastSite_cloverSteps3 x μ ν, lastSite_cloverSteps4 x μ ν⟩

/-- Clover 项按 `g(x) Q g(x)^{-1}` 变换。 -/
theorem cloverTerm_gauge (c : GaugeConfig) (h : GaugeMap) (x : Site)
    (μ ν : Dir) :
    cloverTerm (c.gauge h) x μ ν =
      h.g x * cloverTerm c x μ ν * h.ginv x := by
  obtain ⟨h1, h2, h3, h4⟩ := cloverSteps_closed x μ ν
  unfold cloverTerm
  rw [pathProd_gauge c h x (cloverSteps1 μ ν), h1]
  rw [pathProd_gauge c h x (cloverSteps2 μ ν), h2]
  rw [pathProd_gauge c h x (cloverSteps3 μ ν), h3]
  rw [pathProd_gauge c h x (cloverSteps4 μ ν), h4]
  simp [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_add, Matrix.add_mul,
    Matrix.mul_assoc]

/-- 格点场强张量（Clover 反对称形式，文献 eq:F_from_clover）；
`a` 为格距参数（`a ≠ 0` 时由调用方保证）。 -/
noncomputable def fieldStrength (a : ℂ) (c : GaugeConfig) (x : Site) (μ ν : Dir) : ColorMatrix :=
  (-Complex.I / (8 * a ^ 2)) • (cloverTerm c x μ ν - cloverTerm c x ν μ)

theorem fieldStrength_gauge (a : ℂ) (c : GaugeConfig) (h : GaugeMap)
    (x : Site) (μ ν : Dir) :
    fieldStrength a (c.gauge h) x μ ν =
      h.g x * fieldStrength a c x μ ν * h.ginv x := by
  unfold fieldStrength
  rw [cloverTerm_gauge, cloverTerm_gauge]
  simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.smul_mul, Matrix.mul_smul,
    Matrix.mul_assoc]

theorem fieldStrength_antisymm (a : ℂ) (c : GaugeConfig) (x : Site)
    (μ ν : Dir) :
    fieldStrength a c x ν μ = -fieldStrength a c x μ ν := by
  unfold fieldStrength
  rw [← neg_sub (cloverTerm c x μ ν) (cloverTerm c x ν μ)]
  simp only [smul_neg]

theorem fieldStrength_trace_gauge_invariant (a : ℂ) (c : GaugeConfig)
    (h : GaugeMap) (x : Site) (μ ν : Dir) :
    (fieldStrength a (c.gauge h) x μ ν).trace =
      (fieldStrength a c x μ ν).trace := by
  rw [fieldStrength_gauge]
  exact trace_conj_mul (h.g x) (h.ginv x) (fieldStrength a c x μ ν) (h.left_inv x)


/-- 正向 plaquette 路径闭合。 -/
lemma plaquetteSteps_closed (x : Site) (μ ν : Dir) :
    lastSite x (plaquetteSteps μ ν) = x := by
  simpa only [plaquetteSteps, cloverSteps1] using lastSite_cloverSteps1 x μ ν

/-- plaquette 按共轭变换 `g(x) P g(x)^{-1}`。 -/
theorem plaquette_gauge (c : GaugeConfig) (h : GaugeMap) (x : Site)
    (μ ν : Dir) :
    plaquette (c.gauge h) x μ ν = h.g x * plaquette c x μ ν * h.ginv x := by
  unfold plaquette
  rw [pathProd_gauge c h x (plaquetteSteps μ ν), plaquetteSteps_closed]

/-- 闭合 Wilson 圈（plaquette 的迹）。 -/
def wilsonLoop (c : GaugeConfig) (x : Site) (μ ν : Dir) : ℂ :=
  (plaquette c x μ ν).trace

theorem wilsonLoop_trace_gauge_invariant (c : GaugeConfig) (h : GaugeMap)
    (x : Site) (μ ν : Dir) :
    wilsonLoop (c.gauge h) x μ ν = wilsonLoop c x μ ν := by
  unfold wilsonLoop
  rw [plaquette_gauge]
  exact trace_conj_mul (h.g x) (h.ginv x) (plaquette c x μ ν) (h.left_inv x)

section Propagator

variable {N : ℕ}

/-- Dirac 算符的传播子 `S_F = D^{-1}`（文档 eq:prop_inverse）。 -/
structure Propagator (D : Matrix (Fin N) (Fin N) ℂ) where
  S : Matrix (Fin N) (Fin N) ℂ
  left_inv : S * D = 1
  right_inv : D * S = 1

/-- 传播子作为 `D` 的双侧逆的唯一性。 -/
theorem propagator_unique {D : Matrix (Fin N) (Fin N) ℂ}
    (P₁ P₂ : Propagator D) : P₁.S = P₂.S := by
  calc
    P₁.S = P₁.S * 1 := by rw [Matrix.mul_one]
    _ = P₁.S * (D * P₂.S) := by rw [P₂.right_inv]
    _ = (P₁.S * D) * P₂.S := by rw [Matrix.mul_assoc]
    _ = 1 * P₂.S := by rw [P₁.left_inv]
    _ = P₂.S := by rw [Matrix.one_mul]

/-- 传播子解 Dirac 方程：对任意源 `η`，`D (S η) = η`。 -/
theorem propagator_solves_dirac_equation {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) (η : Fin N → ℂ) :
    D *ᵥ (P.S *ᵥ η) = η := by
  rw [Matrix.mulVec_mulVec, P.right_inv, Matrix.one_mulVec]

/-- 矩阵级 `γ5`-Hermiticity：`γ5 D γ5 = Dᴴ` 推出 `γ5 S γ5 = Sᴴ`。 -/
theorem propagator_gamma5_hermiticity (γ5 : Matrix (Fin N) (Fin N) ℂ)
    (hγ2 : γ5 * γ5 = 1)
    {D : Matrix (Fin N) (Fin N) ℂ}
    (hD : γ5 * D * γ5 = Matrix.conjTranspose D)
    (P : Propagator D) :
    γ5 * P.S * γ5 = Matrix.conjTranspose P.S := by
  let T := γ5 * Matrix.conjTranspose P.S * γ5
  have h_adj : Matrix.conjTranspose P.S * Matrix.conjTranspose D = 1 := by
    have h := congrArg Matrix.conjTranspose P.right_inv
    simpa [Matrix.conjTranspose_mul, Matrix.conjTranspose_one] using h
  have h2 : Matrix.conjTranspose P.S * (γ5 * D * γ5) = 1 := by
    rw [hD]
    exact h_adj
  have hT : T * D = 1 := by
    have h := congrArg (fun A => γ5 * A * γ5) h2
    simpa [T, Matrix.mul_assoc, hγ2] using h
  have hTS : T = P.S := by
    calc
      T = T * 1 := by rw [Matrix.mul_one]
      _ = T * (D * P.S) := by rw [P.right_inv]
      _ = (T * D) * P.S := by rw [Matrix.mul_assoc T D P.S]
      _ = 1 * P.S := by rw [hT]
      _ = P.S := by rw [Matrix.one_mul]
  have h := congrArg (fun A => γ5 * A * γ5) hTS.symm
  calc
    γ5 * P.S * γ5 = γ5 * (γ5 * Matrix.conjTranspose P.S * γ5) * γ5 := h
    _ = (γ5 * γ5) * Matrix.conjTranspose P.S * (γ5 * γ5) := by
      simp only [Matrix.mul_assoc]
    _ = Matrix.conjTranspose P.S := by
      rw [hγ2, Matrix.one_mul, Matrix.mul_one]

/-- 从传播子 `S` 与插入矩阵 `Γ` 构造夸克双线性两点函数的矩阵代理。 -/
def propagatorTwoPointTrace {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) (Γ : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (Γ * P.S).trace

/-- 传播子唯一性推出该两点函数定义与所选双侧逆实现无关。 -/
theorem propagatorTwoPointTrace_unique {D : Matrix (Fin N) (Fin N) ℂ}
    (P₁ P₂ : Propagator D) (Γ : Matrix (Fin N) (Fin N) ℂ) :
    propagatorTwoPointTrace P₁ Γ = propagatorTwoPointTrace P₂ Γ := by
  unfold propagatorTwoPointTrace
  rw [propagator_unique P₁ P₂]

end Propagator

/-- 单态谱表示的关联函数 `C(t) = A e^{-E t}`。 -/
noncomputable def spectralCorrelator (A E : ℝ) (t : ℕ) : ℝ :=
  A * Real.exp (-E * (t : ℝ))

/-- 文档 eq:effective_mass 的有效质量定义：
`m_eff(t) = -(1/δt) ln(C(t+δt)/C(t))`。 -/
noncomputable def effectiveMass (C : ℕ → ℝ) (t δ : ℕ) : ℝ :=
  -(1 / (δ : ℝ)) * Real.log (C (t + δ) / C t)

/-- 单态指数关联函数的有效质量严格等于 `E`（平台极限）。 -/
theorem effectiveMass_spectral (A E : ℝ) (hA : 0 < A)
    (t δ : ℕ) (hδ : 0 < δ) :
    effectiveMass (spectralCorrelator A E) t δ = E := by
  have hAne : A ≠ 0 := ne_of_gt hA
  have hδne : (δ : ℝ) ≠ 0 := by exact_mod_cast hδ.ne'
  have hratio :
      spectralCorrelator A E (t + δ) / spectralCorrelator A E t
        = Real.exp (-E * (δ : ℝ)) := by
    unfold spectralCorrelator
    rw [mul_div_mul_left (c := A) _ _ hAne]
    rw [← Real.exp_sub]
    congr 1
    push_cast
    ring
  unfold effectiveMass
  rw [hratio, Real.log_exp]
  field_simp [hδne]

/-- 关联函数乘以非零常数不改变有效质量。 -/
theorem effectiveMass_const_mul (C : ℕ → ℝ) (c : ℝ) (hc : c ≠ 0)
    (t δ : ℕ) :
    effectiveMass (fun n => c * C n) t δ = effectiveMass C t δ := by
  unfold effectiveMass
  rw [mul_div_mul_left _ _ hc]

/-- 两态谱表示截断：`C(t)=A₀e^{-E₀t}+A₁e^{-E₁t}`。 -/
noncomputable def twoStateCorrelator (A₀ E₀ A₁ E₁ : ℝ) (t : ℕ) : ℝ :=
  A₀ * Real.exp (-E₀ * (t : ℝ)) + A₁ * Real.exp (-E₁ * (t : ℝ))

/-- 激发态振幅为零时，两态模型的 `m_eff(t)` 精确回到基态能量 `E₀`。 -/
theorem effectiveMass_twoState_ground (A₀ E₀ E₁ : ℝ) (hA₀ : 0 < A₀)
    (t δ : ℕ) (hδ : 0 < δ) :
    effectiveMass (twoStateCorrelator A₀ E₀ 0 E₁) t δ = E₀ := by
  have hfun : twoStateCorrelator A₀ E₀ 0 E₁ = spectralCorrelator A₀ E₀ := by
    funext t
    simp [twoStateCorrelator, spectralCorrelator]
  rw [hfun]
  exact effectiveMass_spectral A₀ E₀ hA₀ t δ hδ

/-- 夸克两点函数的单态谱形式（文档 eq:2pt_nucleon/eq:spectral_decomposition 的代理）。 -/
noncomputable def quarkTwoPoint (A E : ℝ) (t : ℕ) : ℝ := spectralCorrelator A E t

theorem quarkTwoPoint_effectiveMass (A E : ℝ) (hA : 0 < A)
    (t δ : ℕ) (hδ : 0 < δ) :
    effectiveMass (quarkTwoPoint A E) t δ = E :=
  effectiveMass_spectral A E hA t δ hδ

/-- Wilson 圈两点函数（静态夸克-反夸克势的单态近似） `W(t)=W₀e^{-Vt}`。 -/
noncomputable def wilsonLoopTwoPoint (W₀ V : ℝ) (t : ℕ) : ℝ := spectralCorrelator W₀ V t

theorem wilsonLoop_effectiveMass (W₀ V : ℝ) (hW₀ : 0 < W₀)
    (t δ : ℕ) (hδ : 0 < δ) :
    effectiveMass (wilsonLoopTwoPoint W₀ V) t δ = V :=
  effectiveMass_spectral W₀ V hW₀ t δ hδ


section ThreePoint

variable {N : ℕ}

/-- 介子连通三点函数的 Wick 收缩（文档 eq:meson_wick）：全局负号来自
费米子环；三个传播子切片与源/流/汇插入矩阵按迹连接。 -/
noncomputable def connectedThreePoint
    (Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  -(Γsnk * Msnkτ * ΓJ * Mτ0 * Γsrc * M0snk).trace

/-- 闭合夸克环迹 `Tr[Γ_J M^{-1}(τ,τ)]`。 -/
noncomputable def quarkLoopTrace
    (ΓJ Mττ : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (ΓJ * Mττ).trace

/-- 两点函数迹因子 `Tr[Γ_snk M^{-1}(t_sep,0) Γ_src M^{-1}(0,t_sep)]`。 -/
noncomputable def threePointTwoPointTrace
    (Γsrc Γsnk Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (Γsnk * Msep0 * Γsrc * M0sep).trace

/-- 介子非连通三点函数（文档 eq:meson_disc）：闭合夸克环 × 两点迹。 -/
noncomputable def disconnectedThreePoint
    (Γsrc ΓJ Γsnk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  quarkLoopTrace ΓJ Mττ * threePointTwoPointTrace Γsrc Γsnk Msep0 M0sep

theorem disconnectedThreePoint_factorized
    (Γsrc ΓJ Γsnk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) :
    disconnectedThreePoint Γsrc ΓJ Γsnk Mττ Msep0 M0sep
      = quarkLoopTrace ΓJ Mττ * threePointTwoPointTrace Γsrc Γsnk Msep0 M0sep := rfl

/-- 连通 + 非连通总三点函数。 -/
noncomputable def threePointTotal
    (Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  connectedThreePoint Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk
    + disconnectedThreePoint Γsrc ΓJ Γsnk Mττ Msep0 M0sep

theorem threePoint_total_decomposition
    (Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) :
    threePointTotal Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk Mττ Msep0 M0sep
      = connectedThreePoint Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk
        + disconnectedThreePoint Γsrc ΓJ Γsnk Mττ Msep0 M0sep := rfl

/-- 同位旋单态/矢量对称性下，若闭合夸克环迹为零，则非连通贡献为零。 -/
theorem disconnectedThreePoint_zero_of_loop_zero
    (Γsrc ΓJ Γsnk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ)
    (hloop : quarkLoopTrace ΓJ Mττ = 0) :
    disconnectedThreePoint Γsrc ΓJ Γsnk Mττ Msep0 M0sep = 0 := by
  simp [disconnectedThreePoint, hloop]

/-- 三点/两点比值法（文档 eq:ratio_method），复矩阵元版本。 -/
noncomputable def threePointRatio (C3pt C2pt : ℂ) : ℂ :=
  C3pt / C2pt

/-- 裸矩阵元：复比值法定义（文档 eq:ratio_limit 的代数定义）。 -/
noncomputable def bareMatrixElement (C3pt C2pt : ℂ) : ℂ :=
  threePointRatio C3pt C2pt

/-- 实数谱表示使用的裸矩阵元比值。 -/
noncomputable def bareMatrixElementReal (C3pt C2pt : ℝ) : ℝ :=
  C3pt / C2pt

/-- 公共非零因子（如重叠因子的平方/指数衰减）在比值中相消。 -/
theorem bareMatrixElement_scale (C3pt C2pt c : ℂ)
    (hc : c ≠ 0) (hC2pt : C2pt ≠ 0) :
    bareMatrixElement (c * C3pt) (c * C2pt) = bareMatrixElement C3pt C2pt := by
  unfold bareMatrixElement threePointRatio
  field_simp [hc, hC2pt]

/-- 单态因子分解 `C3pt = A M` 与 `C2pt = A` 时，比值精确给出裸矩阵元。 -/
theorem bareMatrixElement_factorized (A M : ℂ) (hA : A ≠ 0) :
    bareMatrixElement (A * M) A = M := by
  unfold bareMatrixElement threePointRatio
  field_simp [hA]

/-- 单态谱表示的夸克三点函数 `C3pt(t)=A M e^{-E t}`。 -/
noncomputable def threePointSpectralSingle (A M E : ℝ) (t_sep : ℕ) : ℝ :=
  A * M * Real.exp (-E * (t_sep : ℝ))

/-- 单态谱表示下，三点/两点比值精确等于裸矩阵元 `M`（文档 eq:ratio_limit）。 -/
theorem bareMatrixElement_spectral_single (A M E : ℝ) (hA : 0 < A) (t_sep : ℕ) :
    bareMatrixElementReal (threePointSpectralSingle A M E t_sep)
      (spectralCorrelator A E t_sep) = M := by
  have hAne : A ≠ 0 := ne_of_gt hA
  unfold bareMatrixElementReal threePointSpectralSingle spectralCorrelator
  field_simp [hAne, Real.exp_ne_zero]

/-- 四态谱分解的三点关联函数（文档 eq:spectral_decomp）：
基态-基态、激发态-激发态与两个跃迁项。 -/
noncomputable def threePointTwoState
    (A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ : ℝ) (t_sep τ : ℕ) : ℝ :=
  A₀ ^ 2 * M₀₀ * Real.exp (-E₀ * (t_sep : ℝ))
    + A₁ ^ 2 * M₁₁ * Real.exp (-E₁ * (t_sep : ℝ))
    + A₁ * A₀ * M₁₀
        * (Real.exp (-E₁ * ((t_sep - τ : ℕ) : ℝ)) * Real.exp (-E₀ * (τ : ℝ)))
    + A₀ * A₁ * M₀₁
        * (Real.exp (-E₀ * ((t_sep - τ : ℕ) : ℝ)) * Real.exp (-E₁ * (τ : ℝ)))

/-- 两态谱表示的两点函数。 -/
noncomputable def twoPointTwoState (A₀ A₁ E₀ E₁ : ℝ) (t : ℕ) : ℝ :=
  A₀ ^ 2 * Real.exp (-E₀ * (t : ℝ)) + A₁ ^ 2 * Real.exp (-E₁ * (t : ℝ))

/-- 激发态振幅为零时，三点/两点比值精确给出基态裸矩阵元 `M₀₀`。 -/
theorem bareMatrixElement_twoState_ground
    (A₀ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ : ℝ) (hA₀ : 0 < A₀)
    (t_sep τ : ℕ) :
    bareMatrixElementReal
      (threePointTwoState A₀ 0 E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ t_sep τ)
      (twoPointTwoState A₀ 0 E₀ E₁ t_sep) = M₀₀ := by
  have hAne : A₀ ≠ 0 := ne_of_gt hA₀
  have h3 : threePointTwoState A₀ 0 E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ t_sep τ
      = A₀ ^ 2 * M₀₀ * Real.exp (-E₀ * (t_sep : ℝ)) := by
    simp [threePointTwoState]
  have h2 : twoPointTwoState A₀ 0 E₀ E₁ t_sep
      = A₀ ^ 2 * Real.exp (-E₀ * (t_sep : ℝ)) := by
    simp [twoPointTwoState]
  rw [h3, h2]
  have hA2 : A₀ ^ 2 ≠ 0 := pow_ne_zero 2 hAne
  unfold bareMatrixElementReal
  field_simp [hA2, Real.exp_ne_zero]

/-- 双态拟合的跃迁项解析形式（文档 eq:two_state_simple）。 -/
noncomputable def twoStateRatio (c₀ c₁ ΔE : ℝ) (t_sep τ : ℕ) : ℝ :=
  c₀ + c₁ * (Real.exp (-ΔE * ((t_sep - τ : ℕ) : ℝ)) + Real.exp (-ΔE * (τ : ℝ)))

/-- 无激发态污染（`c₁ = 0`）时，双态拟合比值退化为裸矩阵元 `c₀`。 -/
theorem twoStateRatio_no_excited (c₀ ΔE : ℝ) (t_sep τ : ℕ) :
    twoStateRatio c₀ 0 ΔE t_sep τ = c₀ := by
  simp [twoStateRatio]

/-- 胶子非连通三点函数的单组态真空减除（文档 eq:gluon_disconnected）。 -/
noncomputable def vacuumSubtractedProduct (O C Omean Cmean : ℝ) : ℝ :=
  (O - Omean) * (C - Cmean)

/-- 真空减除乘积展开：扣除流与两点函数各自真空期望值后的交叉项。 -/
theorem vacuumSubtractedProduct_expand (O C Omean Cmean : ℝ) :
    vacuumSubtractedProduct O C Omean Cmean
      = O * C - O * Cmean - Omean * C + Omean * Cmean := by
  unfold vacuumSubtractedProduct
  ring

end ThreePoint

end LatticeChain

/-! ## Lean 内部 LaTeX 导出（与形式化定理陈述同步） -/

open Lean Elab Command

namespace LatticeLatex

partial def latexVar (n : Name) : String :=
  match n.toString with
  | "A₀" => "A_0"
  | "A₁" => "A_1"
  | "E₀" => "E_0"
  | "E₁" => "E_1"
  | "P₁" => "P_1"
  | "P₂" => "P_2"
  | "W₀" => "W_0"
  | "μ" => "\\mu"
  | "ν" => "\\nu"
  | "η" => "\\eta"
  | "γ5" => "\\gamma_5"
  | "Γ" => "\\Gamma"
  | "δ" => "\\delta"
  | "τ" => "\\tau"
  | "ΔE" => "\\Delta E"
  | "c₀" => "c_0"
  | "c₁" => "c_1"
  | "M₀₀" => "M_{00}"
  | "M₁₁" => "M_{11}"
  | "M₁₀" => "M_{10}"
  | "M₀₁" => "M_{01}"
  | "t_sep" => "t_{\\mathrm{sep}}"
  | "Γsrc" => "\\Gamma_{\\mathrm{src}}"
  | "ΓJ" => "\\Gamma_J"
  | "Γsnk" => "\\Gamma_{\\mathrm{snk}}"
  | "Msnkτ" => "S_{\\mathrm{snk},\\tau}"
  | "Mτ0" => "S_{\\tau,0}"
  | "M0snk" => "S_{0,\\mathrm{snk}}"
  | "Mττ" => "S_{\\tau,\\tau}"
  | "Msep0" => "S_{t_{\\mathrm{sep}},0}"
  | "M0sep" => "S_{0,t_{\\mathrm{sep}}}"
  | "Omean" => "O_{\\mathrm{mean}}"
  | "Cmean" => "C_{\\mathrm{mean}}"
  | s =>
      if n.isAnonymous then "\\_"
      else "\\mathrm{" ++ (s.replace "_" "\\_") ++ "}"

partial def latexConstName (n : Name) : String :=
  let s := n.toString
  match s with
  | "LatticeChain.Site" => "\\Site"
  | "LatticeChain.Dir" => "\\Dir"
  | "LatticeChain.ColorMatrix" => "\\ColorMatrix"
  | "LatticeChain.GaugeConfig" => "\\GaugeConfig"
  | "LatticeChain.GaugeMap" => "\\GaugeMap"
  | "LatticeChain.SignedDir" => "\\SignedDir"
  | "LatticeChain.pathProd" => "\\pathProd"
  | "LatticeChain.lastSite" => "\\lastSite"
  | "LatticeChain.plaquette" => "\\plaquette"
  | "LatticeChain.cloverTerm" => "\\cloverTerm"
  | "LatticeChain.fieldStrength" => "\\fieldStrength"
  | "LatticeChain.wilsonLoop" => "\\wilsonLoop"
  | "LatticeChain.Propagator" => "\\Propagator"
  | "LatticeChain.propagatorTwoPointTrace" => "\\twoPointTrace"
  | "LatticeChain.effectiveMass" => "\\effMass"
  | "LatticeChain.spectralCorrelator" => "\\specCorr"
  | "LatticeChain.twoStateCorrelator" => "\\twoStateCorr"
  | "LatticeChain.quarkTwoPoint" => "\\quarkTwoPoint"
  | "LatticeChain.wilsonLoopTwoPoint" => "\\wilsonTwoPoint"
  | "LatticeChain.connectedThreePoint" => "\\connectedThreePoint"
  | "LatticeChain.quarkLoopTrace" => "\\quarkLoopTrace"
  | "LatticeChain.threePointTwoPointTrace" => "\\threePointTwoPointTrace"
  | "LatticeChain.disconnectedThreePoint" => "\\disconnectedThreePoint"
  | "LatticeChain.threePointTotal" => "\\threePointTotal"
  | "LatticeChain.threePointRatio" => "\\threePointRatio"
  | "LatticeChain.bareMatrixElement" => "\\bareMatrixElement"
  | "LatticeChain.bareMatrixElementReal" => "\\bareMatrixElementReal"
  | "LatticeChain.threePointSpectralSingle" => "\\threePointSpectralSingle"
  | "LatticeChain.threePointTwoState" => "\\threePointTwoState"
  | "LatticeChain.twoPointTwoState" => "\\twoPointTwoState"
  | "LatticeChain.twoStateRatio" => "\\twoStateRatio"
  | "LatticeChain.vacuumSubtractedProduct" => "\\vacuumSubtractedProduct"
  | "Matrix.trace" => "\\tr"
  | "Real.exp" => "\\exp"
  | "Real.log" => "\\log"
  | "Matrix" => "\\operatorname{Mat}"
  | "Fin" => "\\mathrm{Fin}"
  | "List" => "\\mathrm{List}"
  | "Prod" => "\\times"
  | "Nat" => "\\mathbb{N}"
  | "Real" => "\\mathbb{R}"
  | "Complex" => "\\mathbb{C}"
  | "Sequence" => "\\mathbb{N}"
  | "Bool" => "\\mathsf{Bool}"
  | _ =>
      let t := s.replace "LatticeChain." ""
      "\\mathrm{" ++ (t.replace "_" "\\_") ++ "}"

mutual
partial def latexListElems (locals : List String) (e : Expr) : List String :=
  match e.getAppFn with
  | .const n _ =>
      match n.toString with
      | "List.nil" => []
      | "List.cons" =>
          let args := e.getAppArgs
          if args.size >= 3 then
            exprToLatex locals args[1]! :: latexListElems locals args[2]!
          else [exprToLatex locals e]
      | _ => [exprToLatex locals e]
  | _ => [exprToLatex locals e]

partial def appToLatex (locals : List String) (e : Expr) : String :=
  let fn := e.getAppFn
  let args := e.getAppArgs
  let arg (i : Nat) := args[args.size - i]!
  match fn with
  | .const n _ =>
      let s := n.toString
      match s with
      | "LatticeChain.GaugeMap.g" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ ").\\mathrm{g}(" ++
              exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.GaugeMap.ginv" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ ").\\mathrm{ginv}(" ++
              exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.GaugeConfig.gauge" =>
          if args.size >= 2 then
            "\\operatorname{gauge}(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.Propagator" =>
          if args.size >= 1 then
            "\\Propagator(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\Propagator"
      | "Ne" =>
          if args.size >= 2 then
            exprToLatex locals (arg 2) ++ " \\ne " ++ exprToLatex locals (arg 1)
          else "\\ne"
      | "LatticeChain.Propagator.S" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ").\\mathrm{S}"
          else latexConstName n
      | "LatticeChain.pathProd" =>
          if args.size >= 3 then
            "\\pathProd(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.lastSite" =>
          if args.size >= 2 then
            "\\lastSite(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.plaquette" =>
          if args.size >= 4 then
            "\\plaquette(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.cloverTerm" =>
          if args.size >= 4 then
            "\\cloverTerm(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.fieldStrength" =>
          if args.size >= 5 then
            "\\fieldStrength(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.wilsonLoop" =>
          if args.size >= 4 then
            "\\wilsonLoop(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.propagatorTwoPointTrace" =>
          if args.size >= 2 then
            "\\twoPointTrace(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.effectiveMass" =>
          if args.size >= 3 then
            "\\effMass(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.spectralCorrelator" =>
          if args.size >= 3 then
            "\\specCorr(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoStateCorrelator" =>
          if args.size >= 5 then
            "\\twoStateCorr(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.quarkTwoPoint" =>
          if args.size >= 3 then
            "\\quarkTwoPoint(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.wilsonLoopTwoPoint" =>
          if args.size >= 3 then
            "\\wilsonTwoPoint(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.connectedThreePoint" =>
          if args.size >= 6 then
            "\\connectedThreePoint(" ++ exprToLatex locals (arg 6) ++ ","
              ++ exprToLatex locals (arg 5) ++ "," ++ exprToLatex locals (arg 4)
              ++ "," ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.quarkLoopTrace" =>
          if args.size >= 2 then
            "\\quarkLoopTrace(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointTwoPointTrace" =>
          if args.size >= 4 then
            "\\threePointTwoPointTrace(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.disconnectedThreePoint" =>
          if args.size >= 6 then
            "\\disconnectedThreePoint(" ++ exprToLatex locals (arg 6) ++ ","
              ++ exprToLatex locals (arg 5) ++ "," ++ exprToLatex locals (arg 4)
              ++ "," ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointTotal" =>
          if args.size >= 9 then
            "\\threePointTotal(" ++ exprToLatex locals (arg 9) ++ ","
              ++ exprToLatex locals (arg 8) ++ "," ++ exprToLatex locals (arg 7)
              ++ "," ++ exprToLatex locals (arg 6) ++ "," ++ exprToLatex locals (arg 5)
              ++ "," ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointRatio" =>
          if args.size >= 2 then
            "\\threePointRatio(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.bareMatrixElement" =>
          if args.size >= 2 then
            "\\bareMatrixElement(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.bareMatrixElementReal" =>
          if args.size >= 2 then
            "\\bareMatrixElementReal(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointSpectralSingle" =>
          if args.size >= 4 then
            "\\threePointSpectralSingle(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointTwoState" =>
          if args.size >= 10 then
            "\\threePointTwoState(" ++ exprToLatex locals (arg 10) ++ ","
              ++ exprToLatex locals (arg 9) ++ "," ++ exprToLatex locals (arg 8)
              ++ "," ++ exprToLatex locals (arg 7) ++ "," ++ exprToLatex locals (arg 6)
              ++ "," ++ exprToLatex locals (arg 5) ++ "," ++ exprToLatex locals (arg 4)
              ++ "," ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoPointTwoState" =>
          if args.size >= 5 then
            "\\twoPointTwoState(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoStateRatio" =>
          if args.size >= 5 then
            "\\twoStateRatio(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.vacuumSubtractedProduct" =>
          if args.size >= 4 then
            "\\vacuumSubtractedProduct(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "Matrix.trace" =>
          if args.size >= 1 then "\\tr(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\tr"
      | "Matrix.conjTranspose" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ")^{\\dagger}"
          else "\\dagger"
      | "Matrix.mulVec" =>
          if args.size >= 2 then
            "\\operatorname{mulVec}(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else "\\operatorname{mulVec}"
      | "HAdd.hAdd" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " + " ++ exprToLatex locals (arg 1)
          else "+"
      | "HSub.hSub" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " - " ++ exprToLatex locals (arg 1)
          else "-"
      | "HMul.hMul" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " \\cdot " ++ exprToLatex locals (arg 1)
          else "\\cdot"
      | "HDiv.hDiv" =>
          if args.size >= 2 then "\\frac{" ++ exprToLatex locals (arg 2) ++ "}{" ++ exprToLatex locals (arg 1) ++ "}"
          else "/"
      | "Neg.neg" =>
          if args.size >= 1 then "-(" ++ exprToLatex locals (arg 1) ++ ")"
          else "-"
      | "LT.lt" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " < " ++ exprToLatex locals (arg 1)
          else "<"
      | "LE.le" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " \\le " ++ exprToLatex locals (arg 1)
          else "\\le"
      | "GT.gt" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " > " ++ exprToLatex locals (arg 1)
          else ">"
      | "GE.ge" =>
          if args.size >= 2 then exprToLatex locals (arg 2) ++ " \\ge " ++ exprToLatex locals (arg 1)
          else "\\ge"
      | "OfNat.ofNat" =>
          if args.size >= 2 then exprToLatex locals (arg 2) else "?"
      | "Prod.mk" =>
          if args.size >= 2 then
            "\\langle " ++ exprToLatex locals (arg 2) ++ ",\\, "
              ++ exprToLatex locals (arg 1) ++ "\\rangle"
          else "\\langle\\rangle"
      | "List.cons" =>
          "\\bigl[" ++ String.intercalate ",\\; " (latexListElems locals e) ++ "\\bigr]"
      | "List.nil" => "\\bigl[\\bigr]"
      | "Prod" =>
          if args.size >= 2 then
            exprToLatex locals (arg 2) ++ " \\times " ++ exprToLatex locals (arg 1)
          else "\\times"
      | "List" =>
          if args.size >= 1 then
            "\\mathrm{List}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\mathrm{List}"
      | "Fin" =>
          if args.size >= 1 then
            "\\mathrm{Fin}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\mathrm{Fin}"
      | "Real.exp" =>
          if args.size >= 1 then "\\exp(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\exp"
      | "Real.log" =>
          if args.size >= 1 then "\\log(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\log"
      | _ =>
          let nS := latexConstName n
          if args.size == 0 then nS
          else nS ++ "(" ++ String.intercalate ", " (args.toList.map (exprToLatex locals)) ++ ")"
  | _ =>
      "(" ++ exprToLatex locals fn ++ ")("
        ++ String.intercalate ", " (args.toList.map (exprToLatex locals)) ++ ")"

partial def exprToLatex (locals : List String) (e : Expr) : String :=
  match e.eq? with
  | some (_, lhs, rhs) =>
      exprToLatex locals lhs ++ " = " ++ exprToLatex locals rhs
  | none =>
      match e with
      | .bvar idx =>
          match locals[idx]? with
          | some name => name
          | none => "x_{" ++ toString idx ++ "}"
      | .const n _ => latexConstName n
      | .lit (.natVal k) => toString k
      | .lit (.strVal s) => "\\text{" ++ s ++ "}"
      | .mdata _ body => exprToLatex locals body
      | .forallE n ty body bi =>
          let tyS := exprToLatex locals ty
          let nS := latexVar n
          let bodyS := exprToLatex (nS :: locals) body
          if body.hasLooseBVar 0 then
            let bind := match bi with
              | .default => "(" ++ nS ++ " : " ++ tyS ++ ")"
              | .implicit => "{" ++ nS ++ " : " ++ tyS ++ "}"
              | .strictImplicit => "\\{" ++ nS ++ " : " ++ tyS ++ "\\}"
              | .instImplicit => "[" ++ nS ++ " : " ++ tyS ++ "]"
            "\\forall\\, " ++ bind ++ ",\\; " ++ bodyS
          else
            "(" ++ tyS ++ ") \\to " ++ bodyS
      | .app .. => appToLatex locals e
      | .lam n ty body _ =>
          "\\lambda " ++ latexVar n ++ " : " ++ exprToLatex locals ty ++ ",\\; "
            ++ exprToLatex (latexVar n :: locals) body
      | .letE n _ value body _ =>
          "\\mathsf{let}\\; " ++ latexVar n ++ " := " ++ exprToLatex locals value
            ++ "\\;\\mathsf{in}\\; " ++ exprToLatex (latexVar n :: locals) body
      | .proj s idx base =>
          let field := match s.toString, idx with
            | "LatticeChain.GaugeMap", 0 => "g"
            | "LatticeChain.GaugeMap", 1 => "ginv"
            | "LatticeChain.Propagator", 0 => "S"
            | _, i => "proj" ++ toString i
          "(" ++ exprToLatex locals base ++ ").\\mathrm{" ++ field ++ "}"
      | .sort _ => "\\mathrm{Sort}"
      | _ => "\\text{?}"
end

end LatticeLatex

open LatticeLatex in
elab "#latex_export" : command => do
  let env ← getEnv
  let fileName ← getFileName
  let outPath := fileName.replace ".lean" ".tex"
  let sections : List (String × List Name) :=
    [ ("Configuration to field strength",
       [`pathProd_gauge, `closedPath_trace_gauge_invariant, `plaquette_gauge,
        `cloverTerm_gauge, `fieldStrength_gauge, `fieldStrength_antisymm,
        `fieldStrength_trace_gauge_invariant, `wilsonLoop_trace_gauge_invariant]),
      ("Configuration to propagator",
       [`propagator_unique, `propagator_solves_dirac_equation,
        `propagator_gamma5_hermiticity, `propagatorTwoPointTrace_unique]),
      ("Two-point correlators and effective mass",
       [`effectiveMass_const_mul, `effectiveMass_spectral,
        `effectiveMass_twoState_ground, `quarkTwoPoint_effectiveMass,
        `wilsonLoop_effectiveMass]),
      ("Three-point functions, connected and disconnected diagrams, and bare matrix elements",
       [`disconnectedThreePoint_factorized, `threePoint_total_decomposition,
        `disconnectedThreePoint_zero_of_loop_zero, `bareMatrixElement_scale,
        `bareMatrixElement_factorized, `bareMatrixElement_spectral_single,
        `bareMatrixElement_twoState_ground, `twoStateRatio_no_excited,
        `vacuumSubtractedProduct_expand]) ]
  let mut body := ""
  for (sectionTitle, names) in sections do
    body := body ++ "\\section*{" ++ sectionTitle ++ "}\n"
    for name in names do
      let some ci := env.find? (`LatticeChain ++ name)
        | throwError "declaration LatticeChain.{name} not found"
      let statement := exprToLatex [] ci.type
      let axioms ← liftCoreM (Lean.collectAxioms (`LatticeChain ++ name))
      let axiomText := String.intercalate ", " (axioms.toList.map Name.toString)
      body := body
        ++ "\\begin{theorem}[\\texttt{" ++ name.toString.replace "_" "\\_" ++ "}]\n"
        ++ "\\[\n  " ++ statement ++ "\n\\]\n"
        ++ "\\end{theorem}\n"
        ++ "\\noindent \\zh{公理审计（}Lean \\texttt{collectAxioms}\\zh{）：}"
        ++ "\\texttt{" ++ axiomText.replace "_" "\\_" ++ "} \\zh{。}\n\n"
  let doc :=
    "\\documentclass{article}\n"
    ++ "\\usepackage{fontspec}\n"
    ++ "\\usepackage{amsmath,amssymb,amsthm}\n"
    ++ "\\usepackage[margin=2.5cm]{geometry}\n"
    ++ "\\setmainfont{DejaVu Serif}\n"
    ++ "\\newfontfamily\\zhfont{Droid Sans Fallback}\n"
    ++ "\\newcommand{\\zh}[1]{{\\zhfont #1}}\n"
    ++ "\\newtheorem{theorem}{Theorem}\n"
    ++ "\\newcommand{\\Site}{\\mathrm{Site}}\n"
    ++ "\\newcommand{\\Dir}{\\mathrm{Dir}}\n"
    ++ "\\newcommand{\\ColorMatrix}{\\mathrm{Mat}_{3}(\\mathbb{C})}\n"
    ++ "\\newcommand{\\GaugeConfig}{\\mathsf{GaugeConfig}}\n"
    ++ "\\newcommand{\\GaugeMap}{\\mathsf{GaugeMap}}\n"
    ++ "\\newcommand{\\SignedDir}{\\mathsf{SignedDir}}\n"
    ++ "\\newcommand{\\pathProd}{\\operatorname{P}}\n"
    ++ "\\newcommand{\\lastSite}{\\operatorname{last}}\n"
    ++ "\\newcommand{\\plaquette}{\\operatorname{Plaq}}\n"
    ++ "\\newcommand{\\cloverTerm}{\\operatorname{Clover}}\n"
    ++ "\\newcommand{\\fieldStrength}{F}\n"
    ++ "\\newcommand{\\wilsonLoop}{W}\n"
    ++ "\\newcommand{\\Propagator}{\\mathsf{Propagator}}\n"
    ++ "\\newcommand{\\twoPointTrace}{\\operatorname{T}}\n"
    ++ "\\newcommand{\\effMass}{m_{\\mathrm{eff}}}\n"
    ++ "\\newcommand{\\specCorr}{C_{\\mathrm{spec}}}\n"
    ++ "\\newcommand{\\twoStateCorr}{C^{(2)}}\n"
    ++ "\\newcommand{\\quarkTwoPoint}{C_q}\n"
    ++ "\\newcommand{\\wilsonTwoPoint}{C_W}\n"
    ++ "\\newcommand{\\connectedThreePoint}{C^{(3)}_{\\mathrm{conn}}}\n"
    ++ "\\newcommand{\\disconnectedThreePoint}{C^{(3)}_{\\mathrm{disc}}}\n"
    ++ "\\newcommand{\\threePointTotal}{C^{(3)}}\n"
    ++ "\\newcommand{\\quarkLoopTrace}{\\operatorname{L}}\n"
    ++ "\\newcommand{\\threePointTwoPointTrace}{\\operatorname{T}^{(2)}}\n"
    ++ "\\newcommand{\\threePointRatio}{R_{3\\mathrm{pt}}}\n"
    ++ "\\newcommand{\\bareMatrixElement}{\\mathcal{M}}\n"
    ++ "\\newcommand{\\bareMatrixElementReal}{\\mathcal{M}}\n"
    ++ "\\newcommand{\\threePointSpectralSingle}{C^{(3)}_{\\mathrm{spec}}}\n"
    ++ "\\newcommand{\\threePointTwoState}{C^{(3)}_{2\\mathrm{st}}}\n"
    ++ "\\newcommand{\\twoPointTwoState}{C^{(2)}_{2\\mathrm{st}}}\n"
    ++ "\\newcommand{\\twoStateRatio}{R_{2\\mathrm{st}}}\n"
    ++ "\\newcommand{\\vacuumSubtractedProduct}{\\operatorname{Vac}}\n"
    ++ "\\newcommand{\\tr}{\\operatorname{tr}}\n"
    ++ "\\title{Lattice QCD Derivation Chain: Lean 4 Formalization}\n"
    ++ "\\date{Generated by Lean from \\texttt{" ++ fileName.replace "_" "\\_" ++ "}}\n"
    ++ "\\begin{document}\n\\maketitle\n"
    ++ "\\noindent \\zh{本文件由} Lean \\zh{文件} \\texttt{" ++ fileName.replace "_" "\\_" ++ "} "
    ++ "\\zh{中的} \\texttt{\\#latex\\_export} \\zh{命令自动导出；所有定理陈述与公理审计均直接取自} Lean \\zh{环境。}\n\n"
    ++ "\\noindent \\zh{文献依据：格点} QCD \\zh{场强张量、传播子、} Wilson \\zh{线与关联函数文档，以及} PyQCD Smear/OPE \\zh{实现；来源路径见} MyQCD \\zh{的} \\texttt{myqcd.formalization} \\zh{模块。}\n\n"
    ++ body
    ++ "\\end{document}\n"
  IO.FS.writeFile outPath doc
  IO.println s!"LaTeX written to {outPath}"

#latex_export
