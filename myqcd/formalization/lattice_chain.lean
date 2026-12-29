import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Data.Complex.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Abel
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.ExteriorAlgebra.Basis
import Mathlib.Tactic.NoncommRing
import Mathlib.Data.List.OfFn
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

open Matrix
open scoped Matrix
open MeasureTheory intervalIntegral

/-!
# 格点 QCD 形式化推导链：有限维模型与严格证明

本文件是 MyQCD 的 Lean 4 正式形式化入口（由 `myqcd.formalization` 暴露）：

1. **组态 → 场强张量**：`GaugeConfig`/`GaugeMap`（显式双侧逆的复矩阵链接），
   有符号路径乘积 `pathProd`，plaquette、四路径 Clover 项 `cloverTerm` 与反对称
   场强张量 `fieldStrength`；证明路径端点变换、规范协变、反对称性与迹不变。
2. **组态 → 传播子（含时空分块切片）**：将传播子定义为 Dirac 算符矩阵的双侧逆，
   证明唯一性、`D (S η) = η`、`γ5 D γ5 = Dᴴ → γ5 S γ5 = Sᴴ`、两点迹定义无关性，
   并用 Mathlib 非奇异逆证明 `Nonempty (Propagator D) ↔ D.det ≠ 0` 且 `S = D⁻¹`；
   进一步形式化时间切片块乘法、传播子块卷积方程、时间局域 Dirac 传播子的逐片
   解耦、`Site` 到时间×空间坐标的显式等价以及两块 Schur 补分块逆。
3. **有限维谱模型 → 2pt/3pt → 有效质量**：定义有限维对角虚时演化矩阵，严格展开
   2pt 与 3pt 矩阵元的谱分解，并证明两态实谱形式是 2×2 对角能谱矩阵模型的具体
   实例；再证明单态/两态有效质量性质。
4. **3pt 矩阵迹模型 → 裸矩阵元**：以矩阵迹显式定义连通/非连通三点函数（有限
   矩阵 Wick 收缩模型，**不是**从 Grassmann 路径积分推导 Wick 定理），证明闭合
   夸克环迹为零时非连通项消失，以及比值法在单态/两态基态因子化下提取裸矩阵元。
5. **顺序源与重子/核子 3pt（有限矩阵模型）**：顺序传播子 `Σ = S Γ S` 的辅助
   Dirac 方程与唯一性、重子蒸馏迹循环性、两 `u` 夸克交换反号、三色 Levi-Civita
   反对称/循环/归一化与行列式变换、三夸克颜色单态收缩的交换与 Pauli 消失，以及
   正宇称/手征投影算符的幂等、分解与正交性；并构造电荷共轭矩阵 `C=γ₂γ₄`、
   双夸克顶点 `Cγ₅` 及其反对称/平方/gamma 转置关系，证明三夸克颜色×旋量
   收缩在反对称自旋下交换对称、在对称自旋下交换反号及全同夸克 Pauli 型消失。
6. **有限系综、有限群、连续外推与积分代理**：有限样本平均与协方差恒等式、
   `ZMod 3` 与任意有限群 Haar 平均、`O(a²)` 外推 `Tendsto` 极限、一维高斯积分、
   一维标量蝌蚪积分及有限截断极限、实区间 Feynman 参数恒等式。这些是显式有限
   代理，不是完整 QCD 连续极限、非微扰矩阵元、四维圈积分或 SU(3) Haar 路径积分。
7. **有限维外代数 Grassmann 模型、任意 n 对归一化与四变量高斯 Wick 定理**：
   用 Mathlib `ExteriorAlgebra` 构造 `GrassmannAlgebra n = Λ(ℂ^{2n})`，证明
   生成元反对易/幂零、满次数外积顶系数的行列式公式、非顶次数零化、生成元
   列表乘积零化与规范顶单项式归一化；在两对（四个）Grassmann 变量上定义
   规范化高斯权重与期望泛函，证明 `ω(1)=1`、一/三点矩为零、二点辛协方差与
   四点 Pfaffian Wick 展开；并证明任意 `n` 对规范配对高斯权重的归一化
   `ω(1)=1`。该模型是显式有限维外代数定理，不冒充一般 2n 点无限维
   Grassmann 路径积分。

来源（`refer/` 本地只读文档与 PyQCD 代码，详见 `myqcd/formalization/README.md`）：
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90,107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249,380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:225-240,266-315,322-365`
- `refer/git-rep/PyQCD/refer/docs/格点QCD蒸馏方法解析.tex:154-228`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的维克收缩与傅里叶变换.tex:74-94`
- `refer/git-rep/PyQCD/refer/docs/胶子PDF连续极限.tex:204-211`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:91-162,797-858`

边界：这是有限维复矩阵代数、有限外代数、有限和、实分析与显式有限样本/有限群
模型的精确证明；时间分块模型不给出完整四维 Wilson hopping 解析解；四变量
Grassmann 模型是显式有限维外代数 Wick 定理，不替代一般 2n 点无限维 Grassmann
路径积分；矩阵迹 Wick 收缩、蒸馏迹、有限群平均与一维/截断积分均作为显式模型或
代理，不声称完成真实系综、非微扰 QCD 矩阵元、连续极限或四维完整圈积分的形式化。
文件末尾的 `#latex_export` 读取 Lean 环境生成同目录 `lattice_chain.tex`
（定理陈述与公理审计自动导出）。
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

/-- 由非零行列式构造 Dirac 矩阵的传播子（使用 Mathlib 的 `D⁻¹`）。 -/
noncomputable def propagatorOfDetNeZero {D : Matrix (Fin N) (Fin N) ℂ}
    (hD : D.det ≠ 0) : Propagator D where
  S := D⁻¹
  left_inv := by
    have hu : IsUnit D.det := isUnit_iff_ne_zero.mpr hD
    exact Matrix.nonsing_inv_mul D hu
  right_inv := by
    have hu : IsUnit D.det := isUnit_iff_ne_zero.mpr hD
    exact Matrix.mul_nonsing_inv D hu

/-- 若 `D` 存在双侧逆传播子，则 `D` 的行列式非零。 -/
theorem propagator_det_ne_zero {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) : D.det ≠ 0 :=
  Matrix.det_ne_zero_of_right_inverse P.right_inv

/-- 传播子存在当且仅当 Dirac 矩阵行列式非零。 -/
theorem propagator_nonempty_iff_det_ne_zero {D : Matrix (Fin N) (Fin N) ℂ} :
    Nonempty (Propagator D) ↔ D.det ≠ 0 := by
  constructor
  · intro h
    obtain ⟨P⟩ := h
    exact propagator_det_ne_zero P
  · intro h
    exact ⟨propagatorOfDetNeZero h⟩

/-- 任意传播子的 `S` 都等于 Mathlib 规范的非奇异逆 `D⁻¹`。 -/
theorem propagator_eq_nonsing_inv {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) : P.S = D⁻¹ := by
  have hD : IsUnit D.det := isUnit_iff_ne_zero.mpr (propagator_det_ne_zero P)
  calc
    P.S = 1 * P.S := by rw [Matrix.one_mul]
    _ = (D⁻¹ * D) * P.S := by rw [Matrix.nonsing_inv_mul D hD]
    _ = D⁻¹ * (D * P.S) := by rw [Matrix.mul_assoc]
    _ = D⁻¹ * 1 := by rw [P.right_inv]
    _ = D⁻¹ := by rw [Matrix.mul_one]

end Propagator

section SpacetimeBlockPropagator

/-- 任意有限指标矩阵的双侧逆结构，用于时空分块传播子模型。 -/
structure MatrixPropagator {I : Type*} [Fintype I] [DecidableEq I]
    (D : Matrix I I ℂ) where
  S : Matrix I I ℂ
  left_inv : S * D = 1
  right_inv : D * S = 1

/-- 按时间指标 `T` 对时空-内部指标 `T × B` 的矩阵做块切片。 -/
def timeBlock {T B : Type*} (A : Matrix (T × B) (T × B) ℂ) (t₁ t₂ : T) :
    Matrix B B ℂ :=
  fun b₁ b₂ => A (t₁, b₁) (t₂, b₂)

/-- 时间分块矩阵乘法规则：乘积的第 `(t₁,t₃)` 块等于全部中间时间块乘积之和。 -/
theorem timeBlock_mul {T B : Type*} [Fintype T] [Fintype B]
    (A Bm : Matrix (T × B) (T × B) ℂ) (t₁ t₃ : T) :
    timeBlock (A * Bm) t₁ t₃ =
      ∑ t₂ : T, timeBlock A t₁ t₂ * timeBlock Bm t₂ t₃ := by
  ext b₁ b₃
  simp [timeBlock, Matrix.mul_apply, Matrix.sum_apply, Fintype.sum_prod_type]

/-- 单位矩阵的时间块：同时间块为单位矩阵，不同时间块为零矩阵。 -/
theorem timeBlock_one {T B : Type*} [DecidableEq T] [DecidableEq B] (t₁ t₂ : T) :
    timeBlock (1 : Matrix (T × B) (T × B) ℂ) t₁ t₂ =
      if t₁ = t₂ then 1 else 0 := by
  ext b₁ b₂
  by_cases h : t₁ = t₂
  · subst h
    by_cases hb : b₁ = b₂
    · subst hb
      simp [timeBlock]
    · simp [timeBlock, Matrix.one_apply, hb]
  · simp [timeBlock, Matrix.one_apply, h]

/-- 传播子双侧逆矩阵恒等式切开到时间片块：`S * D = 1` 的块卷积形式。 -/
theorem timeBlockPropagator_left {T B : Type*} [Fintype T] [Fintype B]
    [DecidableEq T] [DecidableEq B]
    (D : Matrix (T × B) (T × B) ℂ) (P : MatrixPropagator D)
    (t₁ t₃ : T) :
    ∑ t₂ : T, timeBlock P.S t₁ t₂ * timeBlock D t₂ t₃ =
      if t₁ = t₃ then 1 else 0 := by
  have h := timeBlock_mul P.S D t₁ t₃
  rw [P.left_inv, timeBlock_one] at h
  exact h.symm

/-- 传播子双侧逆矩阵恒等式切开到时间片块：`D * S = 1` 的块卷积形式。 -/
theorem timeBlockPropagator_right {T B : Type*} [Fintype T] [Fintype B]
    [DecidableEq T] [DecidableEq B]
    (D : Matrix (T × B) (T × B) ℂ) (P : MatrixPropagator D)
    (t₁ t₃ : T) :
    ∑ t₂ : T, timeBlock D t₁ t₂ * timeBlock P.S t₂ t₃ =
      if t₁ = t₃ then 1 else 0 := by
  have h := timeBlock_mul D P.S t₁ t₃
  rw [P.right_inv, timeBlock_one] at h
  exact h.symm

/-- 时间局域 Dirac 矩阵：同一时间片由 `A t` 作用，跨时间片块为零。 -/
def timeLocalDirac {T B : Type*} [DecidableEq T] (A : T → Matrix B B ℂ) :
    Matrix (T × B) (T × B) ℂ :=
  fun x y => if x.1 = y.1 then A x.1 x.2 y.2 else 0

/-- 时间局域 Dirac 矩阵的切片：对角切片为 `A t`，非对角切片为零。 -/
theorem timeBlock_timeLocalDirac {T B : Type*} [DecidableEq T]
    (A : T → Matrix B B ℂ) (t₁ t₂ : T) :
    timeBlock (timeLocalDirac A) t₁ t₂ = if t₁ = t₂ then A t₁ else 0 := by
  classical
  ext b₁ b₂
  by_cases h : t₁ = t₂
  · subst h
    simp [timeBlock, timeLocalDirac]
  · simp [timeBlock, timeLocalDirac, h]

/-- 时间局域 Dirac 算符的传播子仍然时间局域，且对角片等于 `A t₁` 的逆 `Ainv t₁`。 -/
theorem timeLocalPropagator_blocks_eq {T B : Type*} [Fintype T] [Fintype B]
    [DecidableEq T] [DecidableEq B]
    (A Ainv : T → Matrix B B ℂ) (hleft : ∀ t, Ainv t * A t = 1)
    (P : MatrixPropagator (timeLocalDirac A)) (t₁ t₂ : T) :
    timeBlock P.S t₁ t₂ = if t₁ = t₂ then Ainv t₁ else 0 := by
  classical
  by_cases h : t₁ = t₂
  · subst h
    have hl := timeBlockPropagator_right (timeLocalDirac A) P t₁ t₁
    have hsum : (∑ t : T, timeBlock (timeLocalDirac A) t₁ t * timeBlock P.S t t₁) =
        A t₁ * timeBlock P.S t₁ t₁ := by
      rw [Finset.sum_eq_single t₁]
      · rw [timeBlock_timeLocalDirac]; simp
      · intro t _ ht
        rw [timeBlock_timeLocalDirac]
        have ht' : t₁ ≠ t := Ne.symm ht
        simp [ht']
      · intro hnot
        exact (hnot (Finset.mem_univ t₁)).elim
    rw [hsum] at hl
    have hdiag : A t₁ * timeBlock P.S t₁ t₁ = 1 := by
      simpa using hl
    simp only [if_true]
    calc timeBlock P.S t₁ t₁
        = (Ainv t₁ * A t₁) * timeBlock P.S t₁ t₁ := by rw [hleft, Matrix.one_mul]
      _ = Ainv t₁ * (A t₁ * timeBlock P.S t₁ t₁) := by rw [Matrix.mul_assoc]
      _ = Ainv t₁ * 1 := by rw [hdiag]
      _ = Ainv t₁ := by rw [Matrix.mul_one]
  · have hl := timeBlockPropagator_right (timeLocalDirac A) P t₁ t₂
    have hsum : (∑ t : T, timeBlock (timeLocalDirac A) t₁ t * timeBlock P.S t t₂) =
        A t₁ * timeBlock P.S t₁ t₂ := by
      rw [Finset.sum_eq_single t₁]
      · rw [timeBlock_timeLocalDirac]; simp
      · intro t _ ht
        rw [timeBlock_timeLocalDirac]
        have ht' : t₁ ≠ t := Ne.symm ht
        simp [ht']
      · intro hnot
        exact (hnot (Finset.mem_univ t₁)).elim
    rw [hsum] at hl
    have hzero : A t₁ * timeBlock P.S t₁ t₂ = 0 := by
      simpa [h] using hl
    simp only [if_neg h]
    calc timeBlock P.S t₁ t₂
        = 1 * timeBlock P.S t₁ t₂ := by rw [Matrix.one_mul]
      _ = (Ainv t₁ * A t₁) * timeBlock P.S t₁ t₂ := by rw [hleft]
      _ = Ainv t₁ * (A t₁ * timeBlock P.S t₁ t₂) := by rw [Matrix.mul_assoc]
      _ = Ainv t₁ * 0 := by rw [hzero]
      _ = 0 := by rw [Matrix.mul_zero]

/-- 时间局域 Dirac 矩阵的乘积仍时间局域，且第 `t` 片是逐片矩阵乘积。 -/
theorem timeLocalDirac_mul {T B : Type*} [Fintype T] [Fintype B] [DecidableEq T]
    (A C : T → Matrix B B ℂ) :
    timeLocalDirac A * timeLocalDirac C =
      timeLocalDirac (fun t => A t * C t) := by
  classical
  ext x y
  rcases x with ⟨t₁, b₁⟩
  rcases y with ⟨t₂, b₂⟩
  simp only [timeLocalDirac, Matrix.mul_apply, Fintype.sum_prod_type]
  by_cases h : t₁ = t₂
  · subst h
    rw [Finset.sum_eq_single t₁]
    · simp
    · intro t _ ht
      have ht' : t₁ ≠ t := Ne.symm ht
      simp [ht', ht]
    · intro hnot
      exact (hnot (Finset.mem_univ t₁)).elim
  · rw [if_neg h]
    apply Finset.sum_eq_zero
    intro t _
    by_cases ht1 : t₁ = t
    · subst ht1
      simp [h]
    · simp [ht1]

/-- 全 1 分块的时间局域矩阵就是单位矩阵。 -/
theorem timeLocalDirac_one {T B : Type*} [DecidableEq T] [DecidableEq B] :
    timeLocalDirac (fun _ : T => (1 : Matrix B B ℂ)) = 1 := by
  ext x y
  by_cases h1 : x.1 = y.1 <;> by_cases h2 : x.2 = y.2 <;>
    simp [timeLocalDirac, Matrix.one_apply, Prod.ext_iff, h1, h2]

/-- 逐片双侧可逆的时间局域 Dirac 算符存在显式时间局域传播子。 -/
theorem timeLocalDirac_propagator {T B : Type*} [Fintype T] [Fintype B]
    [DecidableEq T] [DecidableEq B]
    (A Ainv : T → Matrix B B ℂ)
    (hleft : ∀ t, Ainv t * A t = 1) (hright : ∀ t, A t * Ainv t = 1) :
    Nonempty (MatrixPropagator (timeLocalDirac A)) := by
  refine ⟨{
    S := timeLocalDirac Ainv
    left_inv := ?_
    right_inv := ?_ }⟩
  · rw [timeLocalDirac_mul]
    have : (fun t => Ainv t * A t) = fun _ => (1 : Matrix B B ℂ) := funext hleft
    rw [this, timeLocalDirac_one]
  · rw [timeLocalDirac_mul]
    have : (fun t => A t * Ainv t) = fun _ => (1 : Matrix B B ℂ) := funext hright
    rw [this, timeLocalDirac_one]

/-- 把四维有限格点 `Site = Fin 4 → ZMod 3` 拆成时间坐标与三维空间坐标。 -/
abbrev TimeCoordinate := ZMod 3
abbrev SpaceCoordinate := Fin 3 → ZMod 3
abbrev LatticeInternal := Fin 3 × Fin 4

def siteTimeSplit : Site ≃ TimeCoordinate × SpaceCoordinate where
  toFun x := (x 0, fun i : Fin 3 => x i.succ)
  invFun p := ![p.1, p.2 0, p.2 1, p.2 2]
  left_inv x := by
    funext i
    fin_cases i <;> simp
  right_inv p := by
    apply Prod.ext
    · simp
    · funext i
      fin_cases i <;> simp

/-- 格点时空 × 内部自由度与“时间 ×（空间 × 内部）”的显式等价。 -/
def latticeSliceEquiv :
    Site × LatticeInternal ≃ TimeCoordinate × (SpaceCoordinate × LatticeInternal) :=
  (siteTimeSplit.prodCongr (Equiv.refl LatticeInternal)).trans (Equiv.prodAssoc _ _ _)

/-- 格点传播子在时间 `t₁,t₂` 之间的时空-内部块。 -/
noncomputable def latticeTimeBlock
    (A : Matrix (Site × LatticeInternal) (Site × LatticeInternal) ℂ)
    (t₁ t₂ : TimeCoordinate) :
    Matrix (SpaceCoordinate × LatticeInternal) (SpaceCoordinate × LatticeInternal) ℂ :=
  timeBlock (Matrix.reindex latticeSliceEquiv latticeSliceEquiv A) t₁ t₂

/-- 格点时空分块传播子的块乘法规则（从 `Site` 切片通过显式等价得到）。 -/
theorem latticeTimeBlock_mul
    (A Bm : Matrix (Site × LatticeInternal) (Site × LatticeInternal) ℂ)
    (t₁ t₃ : TimeCoordinate) :
    latticeTimeBlock (A * Bm) t₁ t₃ =
      ∑ t₂ : TimeCoordinate, latticeTimeBlock A t₁ t₂ * latticeTimeBlock Bm t₂ t₃ := by
  unfold latticeTimeBlock
  have hre : Matrix.reindex latticeSliceEquiv latticeSliceEquiv (A * Bm) =
      Matrix.reindex latticeSliceEquiv latticeSliceEquiv A *
        Matrix.reindex latticeSliceEquiv latticeSliceEquiv Bm := by
    simp [Matrix.reindexAlgEquiv]
  rw [hre]
  exact timeBlock_mul _ _ _ _

/-- 两块 Schur 补传播子的显式分块逆（`A` 与 `D - C A⁻¹ B` 可逆时）。 -/
noncomputable def schurComplementBlockInverse {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n]
    (A : Matrix m m ℂ) (B : Matrix m n ℂ) (C : Matrix n m ℂ) (D : Matrix n n ℂ)
    [Invertible A] [Invertible (D - C * ⅟A * B)] : Matrix (m ⊕ n) (m ⊕ n) ℂ :=
  fromBlocks
    (⅟A + ⅟A * B * ⅟(D - C * ⅟A * B) * C * ⅟A)
    (-(⅟A * B * ⅟(D - C * ⅟A * B)))
    (-(⅟(D - C * ⅟A * B) * C * ⅟A))
    (⅟(D - C * ⅟A * B))

/-- 上述 Schur 补分块矩阵确实是 `[[A,B],[C,D]]` 的双侧逆。 -/
theorem schurComplementBlockInverse_inverse {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n]
    (A : Matrix m m ℂ) (B : Matrix m n ℂ) (C : Matrix n m ℂ) (D : Matrix n n ℂ)
    [Invertible A] [Invertible (D - C * ⅟A * B)] :
    schurComplementBlockInverse A B C D * fromBlocks A B C D = 1 ∧
      fromBlocks A B C D * schurComplementBlockInverse A B C D = 1 := by
  let _ : Invertible (fromBlocks A B C D) := Matrix.fromBlocks₁₁Invertible A B C D
  have hS : schurComplementBlockInverse A B C D = ⅟(fromBlocks A B C D) := by
    rw [schurComplementBlockInverse, ← Matrix.invOf_fromBlocks₁₁_eq]
  constructor
  · rw [hS]
    exact invOf_mul_self (fromBlocks A B C D)
  · rw [hS]
    exact mul_invOf_self (fromBlocks A B C D)

end SpacetimeBlockPropagator

section SpectralMatrixModel

/-- 实指数提升到复数，用于有限能谱演化矩阵。 -/
noncomputable def realExpC (x : ℝ) : ℂ := (Real.exp x : ℂ)

/-- 实指数加法性质在复数中的提升。 -/
theorem realExpC_add (x y : ℝ) : realExpC (x + y) = realExpC x * realExpC y := by
  unfold realExpC
  rw [Real.exp_add]
  norm_num

/-- 有限能谱指标：`none` 为基态，`some i` 为激发态。 -/
abbrev StateIndex (n : ℕ) := Option (Fin n)

/-- 对角虚时演化矩阵 `diag(e^{-E_k t})`。 -/
noncomputable def spectralEvolution (n : ℕ) (E : StateIndex n → ℝ) (t : ℕ) :
    Matrix (StateIndex n) (StateIndex n) ℂ :=
  Matrix.diagonal (fun k => realExpC (-(E k) * (t : ℝ)))

/-- 有限维对角能谱模型中的两点矩阵元
`⟨0|O(t) O†(0)|0⟩`（以 `none` 分量表示源/汇真空指标）。 -/
noncomputable def twoPointMatrix (n : ℕ) (E : StateIndex n → ℝ)
    (O : Matrix (StateIndex n) (StateIndex n) ℂ) (t : ℕ) : ℂ :=
  (Matrix.conjTranspose O * spectralEvolution n E t * O) none none

/-- 有限维对角能谱模型中的三点矩阵元。 -/
noncomputable def threePointMatrix (n : ℕ) (E : StateIndex n → ℝ)
    (Osnk J Osrc : Matrix (StateIndex n) (StateIndex n) ℂ)
    (t_sep τ : ℕ) : ℂ :=
  (Matrix.conjTranspose Osnk * spectralEvolution n E (t_sep - τ) * J *
    spectralEvolution n E τ * Osrc) none none

/-- 从有限维对角能谱与演化矩阵严格展开两点谱分解：
`C₂(t) = ∑_k <0|O|k><k|O†|0> e^{-E_k t}`。 -/
theorem twoPointMatrix_eq_spectral (n : ℕ) (E : StateIndex n → ℝ)
    (O : Matrix (StateIndex n) (StateIndex n) ℂ) (t : ℕ) :
    twoPointMatrix n E O t =
      ∑ k : StateIndex n,
        (star (O k none) * O k none) * realExpC (-(E k) * (t : ℝ)) := by
  unfold twoPointMatrix
  simp only [Matrix.mul_apply, spectralEvolution, Matrix.diagonal_apply,
    Matrix.conjTranspose_apply]
  simp [mul_left_comm, mul_comm]

/-- 从有限维对角能谱与演化矩阵严格展开三点四态谱分解。 -/
theorem threePointMatrix_eq_spectral (n : ℕ) (E : StateIndex n → ℝ)
    (Osnk J Osrc : Matrix (StateIndex n) (StateIndex n) ℂ)
    (t_sep τ : ℕ) :
    threePointMatrix n E Osnk J Osrc t_sep τ =
      ∑ i : StateIndex n, ∑ j : StateIndex n,
        star (Osnk i none) * realExpC (-(E i) * ((t_sep - τ : ℕ) : ℝ)) *
          J i j * realExpC (-(E j) * (τ : ℝ)) * Osrc j none := by
  unfold threePointMatrix
  have hU2 : ∀ i j : StateIndex n,
      (spectralEvolution n E τ * Osrc) i j =
        realExpC (-(E i) * (τ : ℝ)) * Osrc i j := by
    intro i j
    rw [spectralEvolution, Matrix.diagonal_mul]
  have hU1 : ∀ i j : StateIndex n,
      (spectralEvolution n E (t_sep - τ) *
          (J * (spectralEvolution n E τ * Osrc))) i j =
        realExpC (-(E i) * ((t_sep - τ : ℕ) : ℝ)) *
          ∑ k : StateIndex n, J i k * (realExpC (-(E k) * (τ : ℝ)) * Osrc k j) := by
    intro i j
    rw [spectralEvolution, Matrix.diagonal_mul]
    congr 1
    simp only [Matrix.mul_apply, hU2]
  rw [show Matrix.conjTranspose Osnk * spectralEvolution n E (t_sep - τ) * J *
        spectralEvolution n E τ * Osrc =
      Matrix.conjTranspose Osnk * (spectralEvolution n E (t_sep - τ) *
        (J * (spectralEvolution n E τ * Osrc))) by
        simp only [Matrix.mul_assoc]]
  rw [Matrix.mul_apply]
  simp only [Matrix.conjTranspose_apply, hU1, Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro i _
  refine Finset.sum_congr rfl ?_
  intro j _
  ring

/-- 两态能谱。 -/
noncomputable def twoStateEnergy (E₀ E₁ : ℝ) : StateIndex 1 → ℝ
  | none => E₀
  | some _ => E₁

/-- 只作用于真空列的源/汇算符矩阵模型。 -/
noncomputable def sourceOperator (a₀ a₁ : ℂ) : Matrix (StateIndex 1) (StateIndex 1) ℂ :=
  fun i j => if j = none then (if i = none then a₀ else a₁) else 0

/-- 两态之间的流插入矩阵 `J_{ij}`。 -/
noncomputable def transitionOperator (M₀₀ M₁₁ M₁₀ M₀₁ : ℂ) :
    Matrix (StateIndex 1) (StateIndex 1) ℂ :=
  fun i j =>
    match i, j with
    | none, none => M₀₀
    | some _, some _ => M₁₁
    | some _, none => M₁₀
    | none, some _ => M₀₁

/-- 两态矩阵模型的两点关联（复形式）。 -/
noncomputable def twoPointTwoStateComplex (A₀ A₁ E₀ E₁ : ℝ) (t : ℕ) : ℂ :=
  (A₀ : ℂ) ^ 2 * realExpC (-(E₀) * (t : ℝ))
    + (A₁ : ℂ) ^ 2 * realExpC (-(E₁) * (t : ℝ))

/-- 两态矩阵模型的三点关联（复形式）。 -/
noncomputable def threePointTwoStateComplex
    (A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ : ℝ) (t_sep τ : ℕ) : ℂ :=
  (A₀ : ℂ) ^ 2 * (M₀₀ : ℂ) * realExpC (-(E₀) * (t_sep : ℝ))
    + (A₁ : ℂ) ^ 2 * (M₁₁ : ℂ) * realExpC (-(E₁) * (t_sep : ℝ))
    + (A₁ : ℂ) * (A₀ : ℂ) * (M₁₀ : ℂ) *
        (realExpC (-(E₁) * ((t_sep - τ : ℕ) : ℝ)) * realExpC (-(E₀) * (τ : ℝ)))
    + (A₀ : ℂ) * (A₁ : ℂ) * (M₀₁ : ℂ) *
        (realExpC (-(E₀) * ((t_sep - τ : ℕ) : ℝ)) * realExpC (-(E₁) * (τ : ℝ)))

/-- 两态矩阵模型的两点谱分解恒等式。 -/
theorem twoPointMatrix_twoState (A₀ A₁ E₀ E₁ : ℝ) (t : ℕ) :
    twoPointMatrix 1 (twoStateEnergy E₀ E₁)
      (sourceOperator (A₀ : ℂ) (A₁ : ℂ)) t =
    twoPointTwoStateComplex A₀ A₁ E₀ E₁ t := by
  rw [twoPointMatrix_eq_spectral]
  simp [twoStateEnergy, sourceOperator, twoPointTwoStateComplex,
    StateIndex, Fintype.sum_option]
  ring

/-- 两态矩阵模型的三点四态谱分解恒等式（要求 `τ ≤ t_sep`）。 -/
theorem threePointMatrix_twoState
    (A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ : ℝ) (t_sep τ : ℕ) (hτ : τ ≤ t_sep) :
    threePointMatrix 1 (twoStateEnergy E₀ E₁)
      (sourceOperator (A₀ : ℂ) (A₁ : ℂ))
      (transitionOperator (M₀₀ : ℂ) (M₁₁ : ℂ) (M₁₀ : ℂ) (M₀₁ : ℂ))
      (sourceOperator (A₀ : ℂ) (A₁ : ℂ)) t_sep τ =
    threePointTwoStateComplex A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ t_sep τ := by
  rw [threePointMatrix_eq_spectral]
  simp [twoStateEnergy, sourceOperator, transitionOperator, threePointTwoStateComplex,
    StateIndex, Fintype.sum_option]
  have hcast : ((t_sep - τ : ℕ) : ℝ) = (t_sep : ℝ) - (τ : ℝ) := Nat.cast_sub hτ
  have h0 : realExpC (-(E₀ * ((t_sep - τ : ℕ) : ℝ))) * realExpC (-(E₀ * (τ : ℝ)))
      = realExpC (-(E₀ * (t_sep : ℝ))) := by
    rw [← realExpC_add, hcast]
    congr 1
    ring
  have h1 : realExpC (-(E₁ * ((t_sep - τ : ℕ) : ℝ))) * realExpC (-(E₁ * (τ : ℝ)))
      = realExpC (-(E₁ * (t_sep : ℝ))) := by
    rw [← realExpC_add, hcast]
    congr 1
    ring
  rw [← h0, ← h1]
  ring

end SpectralMatrixModel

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

/-- 连通 + 非连通总三点函数（定义性求和，不作为独立定理计入）。 -/
noncomputable def threePointTotal
    (Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk Mττ Msep0 M0sep : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  connectedThreePoint Γsrc ΓJ Γsnk Msnkτ Mτ0 M0snk
    + disconnectedThreePoint Γsrc ΓJ Γsnk Mττ Msep0 M0sep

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

/-- 已定义的两态实谱形式与矩阵模型复形式的对应。 -/
theorem twoPointTwoState_eq_matrix (A₀ A₁ E₀ E₁ : ℝ) (t : ℕ) :
    ((twoPointTwoState A₀ A₁ E₀ E₁ t : ℝ) : ℂ) =
      twoPointTwoStateComplex A₀ A₁ E₀ E₁ t := by
  unfold twoPointTwoState twoPointTwoStateComplex realExpC
  push_cast
  ring

/-- 已定义的两态三点实谱形式与矩阵模型复形式的对应。 -/
theorem threePointTwoState_eq_matrix
    (A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ : ℝ) (t_sep τ : ℕ) :
    ((threePointTwoState A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ t_sep τ : ℝ) : ℂ) =
      threePointTwoStateComplex A₀ A₁ E₀ E₁ M₀₀ M₁₁ M₁₀ M₀₁ t_sep τ := by
  unfold threePointTwoState threePointTwoStateComplex realExpC
  push_cast
  ring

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

end ThreePoint


section SequentialAndBaryon

variable {N : ℕ}

/-- 顺序传播子（文档 eq:sequential_def 的有限矩阵代理）：`Σ = S Γ S`。
动量投影相位在有限矩阵模型中并入 `S` 或 `Γ`；这里保留矩阵结构。 -/
noncomputable def sequentialPropagator
    (S Γ : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  S * Γ * S

/-- 顺序传播子满足左辅助 Dirac 方程 `D Σ = Γ S`（文档 eq:sequential_dirac）。 -/
theorem sequentialPropagator_left_dirac {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) (Γ : Matrix (Fin N) (Fin N) ℂ) :
    D * sequentialPropagator P.S Γ = Γ * P.S := by
  unfold sequentialPropagator
  calc
    D * (P.S * Γ * P.S) = (D * P.S) * Γ * P.S := by
      simp only [Matrix.mul_assoc]
    _ = (1 : Matrix (Fin N) (Fin N) ℂ) * Γ * P.S := by rw [P.right_inv]
    _ = Γ * P.S := by rw [Matrix.one_mul]

/-- 顺序传播子满足右辅助 Dirac 方程 `Σ D = S Γ`。 -/
theorem sequentialPropagator_right_dirac {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) (Γ : Matrix (Fin N) (Fin N) ℂ) :
    sequentialPropagator P.S Γ * D = P.S * Γ := by
  unfold sequentialPropagator
  calc
    (P.S * Γ * P.S) * D = P.S * Γ * (P.S * D) := by
      simp only [Matrix.mul_assoc]
    _ = P.S * Γ * 1 := by rw [P.left_inv]
    _ = P.S * Γ := by rw [Matrix.mul_one]

/-- 辅助 Dirac 方程 `D Σ = Γ S` 的解唯一，即顺序源只需一次辅助求逆。 -/
theorem sequentialPropagator_unique {D : Matrix (Fin N) (Fin N) ℂ}
    (P : Propagator D) (Γ Seq : Matrix (Fin N) (Fin N) ℂ)
    (h : D * Seq = Γ * P.S) :
    Seq = sequentialPropagator P.S Γ := by
  calc
    Seq = 1 * Seq := by rw [Matrix.one_mul]
    _ = (P.S * D) * Seq := by rw [P.left_inv]
    _ = P.S * (D * Seq) := by rw [Matrix.mul_assoc]
    _ = P.S * (Γ * P.S) := by rw [h]
    _ = sequentialPropagator P.S Γ := by
      unfold sequentialPropagator
      rw [Matrix.mul_assoc]

/-- 当三个传播子切片由同一 `S` 表示时，连通三点函数可写成顺序传播子形式。 -/
theorem connectedThreePoint_eq_sequential
    (Γsrc ΓJ Γsnk : Matrix (Fin N) (Fin N) ℂ)
    (S : Matrix (Fin N) (Fin N) ℂ) :
    connectedThreePoint Γsrc ΓJ Γsnk S S S
      = -(Γsnk * sequentialPropagator S ΓJ * Γsrc * S).trace := by
  unfold connectedThreePoint sequentialPropagator
  simp only [Matrix.mul_assoc]

/-- 蒸馏 perambulator `V† S V'`（文档 eq:perambulator）。 -/
noncomputable def distillationPerambulator
    (V V' S : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  Matrix.conjTranspose V * S * V'

/-- 广义 perambulator `V_f† S_f Γ S_i V_i`（文档 def:gen_perambulator）。 -/
noncomputable def generalizedPerambulator
    (Vf Vi Sf Γ Si : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  Matrix.conjTranspose Vf * (Sf * Γ * Si) * Vi

/-- 重子/核子三点函数的蒸馏迹公式（文档 eq:baryon_3pt_distillation）。 -/
noncomputable def baryonThreePointDistillation
    (ΦB J ΦA γ5 τ : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (ΦB * J * ΦA * γ5 * Matrix.conjTranspose τ * γ5).trace

/-- 重子三点函数迹在循环置换下不变。 -/
theorem baryonThreePointDistillation_cyclic
    (ΦB J ΦA γ5 τ : Matrix (Fin N) (Fin N) ℂ) :
    baryonThreePointDistillation ΦB J ΦA γ5 τ
      = (J * ΦA * γ5 * Matrix.conjTranspose τ * γ5 * ΦB).trace := by
  unfold baryonThreePointDistillation
  calc
    (ΦB * J * ΦA * γ5 * Matrix.conjTranspose τ * γ5).trace
        = (ΦB * (J * ΦA * γ5 * Matrix.conjTranspose τ * γ5)).trace := by
          simp only [Matrix.mul_assoc]
    _ = ((J * ΦA * γ5 * Matrix.conjTranspose τ * γ5) * ΦB).trace := by
          rw [Matrix.trace_mul_comm]
    _ = (J * ΦA * γ5 * Matrix.conjTranspose τ * γ5 * ΦB).trace := by
          simp only [Matrix.mul_assoc]

/-- 重子两点函数直接收缩项（文档 eq:baryon_wick 第一项）。 -/
noncomputable def baryonTwoPointDirect
    (ΦB ΦA τd τu1 τu2 : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (ΦB * τd * τu1 * τu2 * ΦA).trace

/-- 重子两点函数交换两个 `u` 夸克的收缩项（文档 eq:baryon_wick 第二项）。 -/
noncomputable def baryonTwoPointExchange
    (ΦB ΦA τd τu1 τu2 : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  (ΦB * τd * τu2 * τu1 * ΦA).trace

/-- 重子两点 Wick 组合 `直接项 - 交换项`。 -/
noncomputable def baryonTwoPointWick
    (ΦB ΦA τd τu1 τu2 : Matrix (Fin N) (Fin N) ℂ) : ℂ :=
  baryonTwoPointDirect ΦB ΦA τd τu1 τu2
    - baryonTwoPointExchange ΦB ΦA τd τu1 τu2

/-- 交换两个 `u` 夸克使重子两点 Wick 组合反号（费米子交换反对称性）。 -/
theorem baryonTwoPointWick_antisymm
    (ΦB ΦA τd τu1 τu2 : Matrix (Fin N) (Fin N) ℂ) :
    baryonTwoPointWick ΦB ΦA τd τu1 τu2
      = - baryonTwoPointWick ΦB ΦA τd τu2 τu1 := by
  unfold baryonTwoPointWick baryonTwoPointDirect baryonTwoPointExchange
  ring

/-- 三色 Levi-Civita 张量 `ε_{abc}` 的显式分量模型。 -/
def epsilonColor (a b c : Fin 3) : ℤ :=
  if (a.val = 0 ∧ b.val = 1 ∧ c.val = 2) ∨
      (a.val = 1 ∧ b.val = 2 ∧ c.val = 0) ∨
      (a.val = 2 ∧ b.val = 0 ∧ c.val = 1) then 1
  else if (a.val = 0 ∧ b.val = 2 ∧ c.val = 1) ∨
      (a.val = 1 ∧ b.val = 0 ∧ c.val = 2) ∨
      (a.val = 2 ∧ b.val = 1 ∧ c.val = 0) then -1
  else 0

/-- 三色 Levi-Civita 张量前两个指标反对称。 -/
theorem epsilonColor_antisymm (a b c : Fin 3) :
    epsilonColor a b c = - epsilonColor b a c := by
  revert a b c
  decide

/-- 三色 Levi-Civita 张量循环不变。 -/
theorem epsilonColor_cyclic (a b c : Fin 3) :
    epsilonColor a b c = epsilonColor b c a := by
  revert a b c
  decide

/-- 三色 Levi-Civita 张量归一化 `∑_{abc} ε_{abc}² = 3! = 6`。 -/
theorem epsilonColor_sum_sq :
    (∑ a : Fin 3, ∑ b : Fin 3, ∑ c : Fin 3, epsilonColor a b c ^ 2) = 6 := by
  decide

/-- 三色 Levi-Civita 张量在一般 3×3 矩阵下的三线性收缩（SU(3) 颜色对称性代理）。 -/
noncomputable def epsilonTransform
    (U : Matrix (Fin 3) (Fin 3) ℂ) (i j k : Fin 3) : ℂ :=
  ∑ a : Fin 3, ∑ b : Fin 3, ∑ c : Fin 3,
    (epsilonColor a b c : ℂ) * U a i * U b j * U c k

/-- 三色 Levi-Civita 收缩的行列式恒等式
`∑_{abc} ε_{abc} U_{ai} U_{bj} U_{ck} = det(U) ε_{ijk}`。 -/
theorem epsilonTransform_eq_det (U : Matrix (Fin 3) (Fin 3) ℂ) (i j k : Fin 3) :
    epsilonTransform U i j k = U.det * (epsilonColor i j k : ℂ) := by
  unfold epsilonTransform
  simp only [Fin.sum_univ_three]
  fin_cases i <;> fin_cases j <;> fin_cases k <;>
    simp [epsilonColor, Matrix.det_fin_three] <;> ring

/-- 三个颜色向量的重子颜色单态收缩 `∑_{abc} ε_{abc} v₁ᵃ v₂ᵇ v₃ᶜ`。 -/
noncomputable def threeQuarkColorContract (v1 v2 v3 : Fin 3 → ℂ) : ℂ :=
  ∑ a : Fin 3, ∑ b : Fin 3, ∑ c : Fin 3,
    (epsilonColor a b c : ℂ) * v1 a * v2 b * v3 c

/-- 交换前两个夸克颜色向量使重子颜色收缩反号。 -/
theorem threeQuarkColorContract_swap12 (v1 v2 v3 : Fin 3 → ℂ) :
    threeQuarkColorContract v2 v1 v3 = - threeQuarkColorContract v1 v2 v3 := by
  unfold threeQuarkColorContract
  simp only [Fin.sum_univ_three]
  simp [epsilonColor]
  ring

/-- 两个夸克颜色向量相同时重子颜色收缩为零（颜色版 Pauli 排斥）。 -/
theorem threeQuarkColorContract_zero_of_equal (v v3 : Fin 3 → ℂ) :
    threeQuarkColorContract v v v3 = 0 := by
  have h := threeQuarkColorContract_swap12 v v v3
  have hsum : threeQuarkColorContract v v v3 + threeQuarkColorContract v v v3 = 0 := by
    nth_rewrite 1 [h]
    simp
  have h2 : (2 : ℂ) * threeQuarkColorContract v v v3 = 0 := by
    calc
      (2 : ℂ) * threeQuarkColorContract v v v3
          = threeQuarkColorContract v v v3 + threeQuarkColorContract v v v3 := by ring
      _ = 0 := hsum
  exact (mul_eq_zero.mp h2).resolve_left (by norm_num)

/-- 正宇称/正能投影算符 `P₊ = (1 + γ)/2`（自旋投影的有限矩阵代理）。 -/
noncomputable def positiveParityProjector
    (γ : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  (1 / 2 : ℂ) • ((1 : Matrix (Fin N) (Fin N) ℂ) + γ)

/-- 若 `γ² = 1`，则 `P₊` 是幂等投影算符。 -/
theorem positiveParityProjector_idempotent
    (γ : Matrix (Fin N) (Fin N) ℂ) (hγ2 : γ * γ = 1) :
    positiveParityProjector γ * positiveParityProjector γ
      = positiveParityProjector γ := by
  unfold positiveParityProjector
  rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  have h1 : ((1 : Matrix (Fin N) (Fin N) ℂ) + γ) * (1 + γ)
      = (2 : ℂ) • (1 + γ) := by
    simp only [Matrix.add_mul, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, hγ2]
    simp only [two_smul]
    abel
  rw [h1, smul_smul]
  congr 1
  norm_num

/-- 左手征投影算符 `P_L = (1 - γ5)/2`。 -/
noncomputable def leftChiralityProjector
    (γ5 : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  (1 / 2 : ℂ) • ((1 : Matrix (Fin N) (Fin N) ℂ) - γ5)

/-- 右手征投影算符 `P_R = (1 + γ5)/2`。 -/
noncomputable def rightChiralityProjector
    (γ5 : Matrix (Fin N) (Fin N) ℂ) : Matrix (Fin N) (Fin N) ℂ :=
  (1 / 2 : ℂ) • ((1 : Matrix (Fin N) (Fin N) ℂ) + γ5)

/-- 手征投影分解 `P_L + P_R = 1`。 -/
theorem chiralityProjector_add (γ5 : Matrix (Fin N) (Fin N) ℂ) :
    leftChiralityProjector γ5 + rightChiralityProjector γ5 = 1 := by
  unfold leftChiralityProjector rightChiralityProjector
  rw [← smul_add]
  have h1 : ((1 : Matrix (Fin N) (Fin N) ℂ) - γ5) + (1 + γ5)
      = (2 : ℂ) • (1 : Matrix (Fin N) (Fin N) ℂ) := by
    simp only [two_smul]
    abel
  rw [h1, smul_smul]
  norm_num

/-- 若 `γ5² = 1`，则 `P_L` 为幂等投影。 -/
theorem leftChiralityProjector_idempotent
    (γ5 : Matrix (Fin N) (Fin N) ℂ) (hγ2 : γ5 * γ5 = 1) :
    leftChiralityProjector γ5 * leftChiralityProjector γ5
      = leftChiralityProjector γ5 := by
  unfold leftChiralityProjector
  rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  have h1 : ((1 : Matrix (Fin N) (Fin N) ℂ) - γ5) * (1 - γ5)
      = (2 : ℂ) • (1 - γ5) := by
    simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one, hγ2]
    simp only [two_smul]
    abel
  rw [h1, smul_smul]
  congr 1
  norm_num

/-- 若 `γ5² = 1`，则 `P_R` 为幂等投影。 -/
theorem rightChiralityProjector_idempotent
    (γ5 : Matrix (Fin N) (Fin N) ℂ) (hγ2 : γ5 * γ5 = 1) :
    rightChiralityProjector γ5 * rightChiralityProjector γ5
      = rightChiralityProjector γ5 := by
  unfold rightChiralityProjector
  rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  have h1 : ((1 : Matrix (Fin N) (Fin N) ℂ) + γ5) * (1 + γ5)
      = (2 : ℂ) • (1 + γ5) := by
    simp only [Matrix.add_mul, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, hγ2]
    simp only [two_smul]
    abel
  rw [h1, smul_smul]
  congr 1
  norm_num

/-- 手征投影正交性 `P_L P_R = 0`。 -/
theorem chiralityProjector_orthogonal
    (γ5 : Matrix (Fin N) (Fin N) ℂ) (hγ2 : γ5 * γ5 = 1) :
    leftChiralityProjector γ5 * rightChiralityProjector γ5 = 0 := by
  unfold leftChiralityProjector rightChiralityProjector
  rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  have h1 : ((1 : Matrix (Fin N) (Fin N) ℂ) - γ5) * (1 + γ5) = 0 := by
    simp only [Matrix.sub_mul, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, hγ2]
    abel
  rw [h1, smul_zero]

end SequentialAndBaryon

section DiracSpinModel

/-- 4 维旋量空间上的复矩阵。 -/
abbrev SpinMatrix := Matrix (Fin 4) (Fin 4) ℂ

/-- PyQCD DeGrand--Rossi 基的 `γ₁`（x 方向）。 -/
def drGamma1 : SpinMatrix :=
  !![0, 0, 0, Complex.I;
     0, 0, Complex.I, 0;
     0, -Complex.I, 0, 0;
     -Complex.I, 0, 0, 0]

/-- PyQCD DeGrand--Rossi 基的 `γ₂`（y 方向）。 -/
def drGamma2 : SpinMatrix :=
  !![0, 0, 0, -1;
     0, 0, 1, 0;
     0, 1, 0, 0;
     -1, 0, 0, 0]

/-- PyQCD DeGrand--Rossi 基的 `γ₃`（z 方向）。 -/
def drGamma3 : SpinMatrix :=
  !![0, 0, Complex.I, 0;
     0, 0, 0, -Complex.I;
     -Complex.I, 0, 0, 0;
     0, Complex.I, 0, 0]

/-- PyQCD DeGrand--Rossi 基的 `γ₄`（t 方向）。 -/
def drGamma4 : SpinMatrix :=
  !![0, 0, 1, 0;
     0, 0, 0, 1;
     1, 0, 0, 0;
     0, 1, 0, 0]

/-- 以 `Fin 4` 索引的四个 DeGrand--Rossi gamma 矩阵。 -/
def drGamma : Fin 4 → SpinMatrix
  | 0 => drGamma1
  | 1 => drGamma2
  | 2 => drGamma3
  | 3 => drGamma4

/-- 四个 DeGrand--Rossi gamma 矩阵各自平方为 1。 -/
theorem drGamma_sq (i : Fin 4) : drGamma i * drGamma i = 1 := by
  fin_cases i <;>
    (ext r c <;> fin_cases r <;> fin_cases c <;>
      simp [drGamma, drGamma1, drGamma2, drGamma3, drGamma4, Matrix.mul_apply,
        Fin.sum_univ_four, Complex.I_mul_I])

/-- 不同方向的 DeGrand--Rossi gamma 矩阵两两反对易。 -/
theorem drGamma_anticommute (i j : Fin 4) (hij : i ≠ j) :
    drGamma i * drGamma j = - drGamma j * drGamma i := by
  fin_cases i <;> fin_cases j <;>
    (try contradiction) <;>
    (ext r c <;> fin_cases r <;> fin_cases c <;>
      simp [drGamma, drGamma1, drGamma2, drGamma3, drGamma4, Matrix.mul_apply,
        Fin.sum_univ_four, Complex.I_mul_I])

/-- 四个 DeGrand--Rossi gamma 矩阵均为 Hermitian 矩阵。 -/
theorem drGamma_hermitian (i : Fin 4) :
    Matrix.conjTranspose (drGamma i) = drGamma i := by
  fin_cases i <;>
    (ext r c <;> fin_cases r <;> fin_cases c <;>
      simp [drGamma, drGamma1, drGamma2, drGamma3, drGamma4])

/-- `γ₅ = γ₁γ₂γ₃γ₄`。 -/
noncomputable def drGamma5 : SpinMatrix :=
  drGamma1 * drGamma2 * drGamma3 * drGamma4

/-- `diag(1,1,-1,-1)` 的显式对角矩阵模型。 -/
noncomputable def drGamma5Diag : SpinMatrix :=
  Matrix.diagonal (fun i : Fin 4 => if i = 0 ∨ i = 1 then (1 : ℂ) else -1)

/-- DeGrand--Rossi `γ₅` 的显式对角形式 `diag(1,1,-1,-1)`。 -/
theorem drGamma5_eq_diag : drGamma5 = drGamma5Diag := by
  have hmat : drGamma5 = !![1,0,0,0; 0,1,0,0; 0,0,-1,0; 0,0,0,-1] := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [drGamma5, drGamma1, drGamma2, drGamma3, drGamma4, Matrix.mul_apply,
        Fin.sum_univ_four, Complex.I_mul_I]
  rw [hmat]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [drGamma5Diag, Matrix.diagonal_apply]

/-- `γ₅² = 1`。 -/
theorem drGamma5_sq : drGamma5 * drGamma5 = 1 := by
  rw [drGamma5_eq_diag]
  unfold drGamma5Diag
  have hdiag : (fun i : Fin 4 =>
      (if i = 0 ∨ i = 1 then (1 : ℂ) else -1) *
        (if i = 0 ∨ i = 1 then (1 : ℂ) else -1)) = fun _ => 1 := by
    funext i
    fin_cases i <;> norm_num
  rw [Matrix.diagonal_mul_diagonal, hdiag, Matrix.diagonal_one]

/-- `γ₅` 为 Hermitian 矩阵。 -/
theorem drGamma5_hermitian : Matrix.conjTranspose drGamma5 = drGamma5 := by
  rw [drGamma5_eq_diag]
  unfold drGamma5Diag
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.diagonal_apply]

/-- `γ₅` 与每个 `γ_i` 反对易。 -/
theorem drGamma5_anticommute (i : Fin 4) :
    drGamma5 * drGamma i = - drGamma i * drGamma5 := by
  fin_cases i <;>
    (ext r c <;> fin_cases r <;> fin_cases c <;>
      simp [drGamma5_eq_diag, drGamma5Diag, drGamma, drGamma1, drGamma2, drGamma3,
        drGamma4, Matrix.mul_apply, Fin.sum_univ_four])

/-- 显式 4×4 正宇称投影算符 `P₊ = (1+γ₄)/2`。 -/
noncomputable def drParityProjector : SpinMatrix := positiveParityProjector drGamma4

/-- 显式 4×4 左手征投影算符 `P_L = (1-γ₅)/2`。 -/
noncomputable def drLeftChiralityProjector : SpinMatrix :=
  leftChiralityProjector drGamma5

/-- 显式 4×4 右手征投影算符 `P_R = (1+γ₅)/2`。 -/
noncomputable def drRightChiralityProjector : SpinMatrix :=
  rightChiralityProjector drGamma5

theorem drGamma4_sq : drGamma4 * drGamma4 = 1 := by
  simpa [drGamma] using drGamma_sq (3 : Fin 4)

/-- 显式 4×4 正宇称投影算符幂等。 -/
theorem drParityProjector_idempotent :
    drParityProjector * drParityProjector = drParityProjector :=
  positiveParityProjector_idempotent drGamma4 drGamma4_sq

/-- 显式 4×4 正宇称投影算符迹为 2。 -/
theorem drParityProjector_trace : drParityProjector.trace = 2 := by
  have h4 : drGamma4.trace = 0 := by
    simp [drGamma4, Matrix.trace, Fin.sum_univ_four]
  unfold drParityProjector positiveParityProjector
  simp [Matrix.trace_add, Matrix.trace_smul, Matrix.trace_one, h4]
  norm_num

/-- 显式 4×4 手征投影分解 `P_L + P_R = 1`。 -/
theorem drChiralityProjector_add :
    drLeftChiralityProjector + drRightChiralityProjector = 1 :=
  chiralityProjector_add drGamma5

/-- 显式 4×4 左手征投影幂等。 -/
theorem drLeftChiralityProjector_idempotent :
    drLeftChiralityProjector * drLeftChiralityProjector
      = drLeftChiralityProjector :=
  leftChiralityProjector_idempotent drGamma5 drGamma5_sq

/-- 显式 4×4 右手征投影幂等。 -/
theorem drRightChiralityProjector_idempotent :
    drRightChiralityProjector * drRightChiralityProjector
      = drRightChiralityProjector :=
  rightChiralityProjector_idempotent drGamma5 drGamma5_sq

/-- 显式 4×4 手征投影正交 `P_L P_R = 0`。 -/
theorem drChiralityProjector_orthogonal :
    drLeftChiralityProjector * drRightChiralityProjector = 0 :=
  chiralityProjector_orthogonal drGamma5 drGamma5_sq

/-- 显式 4×4 左右手征投影的迹均为 2。 -/
theorem drChiralityProjector_traces :
    drLeftChiralityProjector.trace = 2 ∧
      drRightChiralityProjector.trace = 2 := by
  have h5 : drGamma5.trace = 0 := by
    rw [drGamma5_eq_diag]
    simp [drGamma5Diag, Matrix.diagonal_apply, Matrix.trace, Fin.sum_univ_four]
  constructor
  · unfold drLeftChiralityProjector leftChiralityProjector
    simp [Matrix.trace_sub, Matrix.trace_smul, Matrix.trace_one, h5]
    norm_num
  · unfold drRightChiralityProjector rightChiralityProjector
    simp [Matrix.trace_add, Matrix.trace_smul, Matrix.trace_one, h5]
    norm_num

end DiracSpinModel

section ThreeQuarkSpinColor

/-- DeGrand--Rossi 基下的电荷共轭矩阵 `C = γ₂ γ₄`。 -/
noncomputable def drChargeConj : SpinMatrix :=
  drGamma2 * drGamma4

/-- 自旋-0 双夸克顶点矩阵 `C γ₅`。 -/
noncomputable def drDiquarkSpin : SpinMatrix :=
  drChargeConj * drGamma5

/-- 电荷共轭矩阵反对称 `Cᵀ = -C`。 -/
theorem drChargeConj_transpose : drChargeConjᵀ = -drChargeConj := by
  ext r c <;> fin_cases r <;> fin_cases c <;>
    simp [drChargeConj, drGamma2, drGamma4, Matrix.mul_apply, Fin.sum_univ_four]

/-- 电荷共轭矩阵平方为 `-1`。 -/
theorem drChargeConj_sq : drChargeConj * drChargeConj = -1 := by
  ext r c <;> fin_cases r <;> fin_cases c <;>
    simp [drChargeConj, drGamma2, drGamma4, Matrix.mul_apply, Fin.sum_univ_four]

/-- 电荷共轭矩阵满足 `C γ_iᵀ = - γ_i C`（四个 DeGrand--Rossi gamma 方向）。 -/
theorem drChargeConj_gamma_transpose (i : Fin 4) :
    drChargeConj * (drGamma i)ᵀ = - drGamma i * drChargeConj := by
  fin_cases i <;>
    (ext r c <;> fin_cases r <;> fin_cases c <;>
      simp [drChargeConj, drGamma, drGamma1, drGamma2, drGamma3, drGamma4,
        Matrix.mul_apply, Fin.sum_univ_four, Complex.I_mul_I])

/-- 双夸克顶点 `Cγ₅` 反对称：`(Cγ₅)ᵀ = -Cγ₅`。 -/
theorem drDiquarkSpin_transpose : drDiquarkSpinᵀ = -drDiquarkSpin := by
  ext r c <;> fin_cases r <;> fin_cases c <;>
    simp [drDiquarkSpin, drChargeConj, drGamma5_eq_diag, drGamma5Diag,
      drGamma2, drGamma4, Matrix.mul_apply, Matrix.mul_diagonal,
      Matrix.vecMul_diagonal, Matrix.transpose_apply, Fin.sum_univ_four]

/-- 双夸克顶点矩阵平方为 `-1`。 -/
theorem drDiquarkSpin_sq : drDiquarkSpin * drDiquarkSpin = -1 := by
  ext r c <;> fin_cases r <;> fin_cases c <;>
    simp [drDiquarkSpin, drChargeConj, drGamma5_eq_diag, drGamma5Diag,
      drGamma2, drGamma4, Matrix.mul_apply, Matrix.mul_diagonal,
      Matrix.vecMul_diagonal, Fin.sum_univ_four]

/-- 夸克场的有限维颜色×旋量指标函数（12 个复分量）。 -/
abbrev QuarkSpinColor := Fin 3 → Fin 4 → ℂ

/-- 三夸克重子插值算符的有限自旋-颜色收缩：
`∑_{abcαβ} ε_{abc} S_{αβ} q₁^a_α q₂^b_β q₃^c_μ`（输出旋量指标 `μ`）。 -/
noncomputable def threeQuarkSpinColorContract (S : SpinMatrix)
    (q1 q2 q3 : QuarkSpinColor) : Fin 4 → ℂ :=
  fun μ => ∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
    (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
      q1 x.1 x.2 * q2 y.1 y.2 * q3 c μ

lemma sum_swap_composite (F : Fin 3 × Fin 4 → Fin 3 × Fin 4 → Fin 3 → ℂ) :
    (∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3, F x y c) =
      ∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3, F y x c := by
  rw [Finset.sum_comm]

lemma transpose_apply_eq (S : SpinMatrix) (i j : Fin 4) : Sᵀ i j = S j i := rfl

/-- 反对称自旋张量与反对称颜色 ε 的乘积在交换前两个夸克时不变。 -/
theorem threeQuarkSpinColorContract_swap_of_skew (S : SpinMatrix)
    (hS : Sᵀ = -S) (q1 q2 q3 : QuarkSpinColor) :
    threeQuarkSpinColorContract S q2 q1 q3 =
      threeQuarkSpinColorContract S q1 q2 q3 := by
  funext μ
  unfold threeQuarkSpinColorContract
  calc
    (∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
      (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
        q2 x.1 x.2 * q1 y.1 y.2 * q3 c μ)
        = ∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
          (epsilonColor y.1 x.1 c : ℂ) * S y.2 x.2 *
            q2 y.1 y.2 * q1 x.1 x.2 * q3 c μ := by
            exact sum_swap_composite (fun x y c =>
              (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
                q2 x.1 x.2 * q1 y.1 y.2 * q3 c μ)
    _ = ∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
          (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
            q1 x.1 x.2 * q2 y.1 y.2 * q3 c μ := by
          apply Finset.sum_congr rfl
          intro x _
          apply Finset.sum_congr rfl
          intro y _
          apply Finset.sum_congr rfl
          intro c _
          have hcol := epsilonColor_antisymm y.1 x.1 c
          have hsp : S y.2 x.2 = - S x.2 y.2 := by
            have h := congr_fun (congr_fun hS y.2) x.2
            simp only [Matrix.neg_apply, transpose_apply_eq] at h
            rw [h]
            ring
          simp only [hcol, hsp]
          push_cast
          ring

/-- 对称自旋张量与反对称颜色 ε 的乘积在交换前两个夸克时反号。 -/
theorem threeQuarkSpinColorContract_swap_of_symm (S : SpinMatrix)
    (hS : Sᵀ = S) (q1 q2 q3 : QuarkSpinColor) :
    threeQuarkSpinColorContract S q2 q1 q3 =
      - threeQuarkSpinColorContract S q1 q2 q3 := by
  funext μ
  unfold threeQuarkSpinColorContract
  calc
    (∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
      (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
        q2 x.1 x.2 * q1 y.1 y.2 * q3 c μ)
        = ∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
          (epsilonColor y.1 x.1 c : ℂ) * S y.2 x.2 *
            q2 y.1 y.2 * q1 x.1 x.2 * q3 c μ := by
            exact sum_swap_composite (fun x y c =>
              (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
                q2 x.1 x.2 * q1 y.1 y.2 * q3 c μ)
    _ = - (∑ x : Fin 3 × Fin 4, ∑ y : Fin 3 × Fin 4, ∑ c : Fin 3,
          (epsilonColor x.1 y.1 c : ℂ) * S x.2 y.2 *
            q1 x.1 x.2 * q2 y.1 y.2 * q3 c μ) := by
          rw [← Finset.sum_neg_distrib]
          apply Finset.sum_congr rfl
          intro x _
          rw [← Finset.sum_neg_distrib]
          apply Finset.sum_congr rfl
          intro y _
          rw [← Finset.sum_neg_distrib]
          apply Finset.sum_congr rfl
          intro c _
          have hcol := epsilonColor_antisymm y.1 x.1 c
          have hsp : S y.2 x.2 = S x.2 y.2 := by
            have h := congr_fun (congr_fun hS y.2) x.2
            simp only [transpose_apply_eq] at h
            exact h.symm
          simp only [hcol, hsp]
          push_cast
          ring

/-- 对称自旋张量下，两个全同色-旋量夸克的三夸克收缩为零（Pauli 型消失）。 -/
theorem threeQuarkSpinColorContract_zero_of_equal_of_symm (S : SpinMatrix)
    (hS : Sᵀ = S) (q q3 : QuarkSpinColor) :
    threeQuarkSpinColorContract S q q q3 = 0 := by
  funext μ
  have hswap := congr_fun (threeQuarkSpinColorContract_swap_of_symm S hS q q q3) μ
  simp only [Pi.neg_apply] at hswap
  have hsum : threeQuarkSpinColorContract S q q q3 μ +
      threeQuarkSpinColorContract S q q q3 μ = 0 := by
    nth_rewrite 1 [hswap]
    simp
  have h2 : (2 : ℂ) * threeQuarkSpinColorContract S q q q3 μ = 0 := by
    rw [two_mul]
    exact hsum
  exact (mul_eq_zero.mp h2).resolve_left (by norm_num)

/-- 对反对称双夸克自旋顶点 `Cγ₅`，三夸克自旋-颜色收缩交换前两个夸克不变。 -/
theorem threeQuarkSpinColorContract_diquark_swap12
    (q1 q2 q3 : QuarkSpinColor) :
    threeQuarkSpinColorContract drDiquarkSpin q2 q1 q3 =
      threeQuarkSpinColorContract drDiquarkSpin q1 q2 q3 :=
  threeQuarkSpinColorContract_swap_of_skew drDiquarkSpin
    drDiquarkSpin_transpose q1 q2 q3

end ThreeQuarkSpinColor

section EnsembleAndLimits

/-- 有限系综平均 `E[f] = (1/n) ∑ f_i`（真实数值系综的有限样本契约代理）。 -/
noncomputable def finiteEnsembleMean {n : ℕ} (f : Fin n → ℂ) : ℂ :=
  (∑ i : Fin n, f i) / (n : ℂ)

theorem finiteEnsembleMean_const {n : ℕ} (c : ℂ) (hn : n ≠ 0) :
    finiteEnsembleMean (fun _i : Fin n => c) = c := by
  unfold finiteEnsembleMean
  rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
  have hn' : (n : ℂ) ≠ 0 := by exact_mod_cast hn
  field_simp [hn']

theorem finiteEnsembleMean_add {n : ℕ} (f g : Fin n → ℂ) :
    finiteEnsembleMean (fun i => f i + g i)
      = finiteEnsembleMean f + finiteEnsembleMean g := by
  unfold finiteEnsembleMean
  rw [Finset.sum_add_distrib]
  ring

theorem finiteEnsembleMean_sub {n : ℕ} (f g : Fin n → ℂ) :
    finiteEnsembleMean (fun i => f i - g i)
      = finiteEnsembleMean f - finiteEnsembleMean g := by
  unfold finiteEnsembleMean
  rw [Finset.sum_sub_distrib]
  ring

/-- 有限系综中的真空减除协方差。 -/
noncomputable def finiteEnsembleCovariance {n : ℕ} (f g : Fin n → ℂ) : ℂ :=
  finiteEnsembleMean (fun i =>
    (f i - finiteEnsembleMean f) * (g i - finiteEnsembleMean g))

/-- 有限系综协方差恒等式 `E[(f-Ef)(g-Eg)] = E[fg] - Ef·Eg`（真空减除）。 -/
theorem finiteEnsembleCovariance_eq {n : ℕ} (f g : Fin n → ℂ) (hn : n ≠ 0) :
    finiteEnsembleCovariance f g
      = finiteEnsembleMean (fun i => f i * g i)
        - finiteEnsembleMean f * finiteEnsembleMean g := by
  have hn' : (n : ℂ) ≠ 0 := by exact_mod_cast hn
  unfold finiteEnsembleCovariance finiteEnsembleMean
  set Sf : ℂ := ∑ i : Fin n, f i
  set Sg : ℂ := ∑ i : Fin n, g i
  set Sfg : ℂ := ∑ i : Fin n, f i * g i
  have hpoint : (fun i : Fin n => (f i - Sf / (n : ℂ)) * (g i - Sg / (n : ℂ)))
      = fun i => f i * g i - (Sf / (n : ℂ)) * g i
          - f i * (Sg / (n : ℂ)) + (Sf / (n : ℂ)) * (Sg / (n : ℂ)) := by
    funext i
    ring
  rw [hpoint]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_sub_distrib]
  rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
  rw [← Finset.mul_sum, ← Finset.sum_mul]
  change (Sfg - (Sf / (n : ℂ)) * Sg - Sf * (Sg / (n : ℂ))
        + (n : ℂ) * ((Sf / (n : ℂ)) * (Sg / (n : ℂ)))) / (n : ℂ)
      = Sfg / (n : ℂ) - Sf / (n : ℂ) * (Sg / (n : ℂ))
  field_simp [hn']
  ring

/-- 有限群 `ZMod 3` 上的 Haar 平均（Haar 路径积分测度的有限群代理）。 -/
noncomputable def finiteHaarAverage (f : ZMod 3 → ℂ) : ℂ :=
  (1 / (3 : ℂ)) * ∑ g : ZMod 3, f g

/-- 有限群 Haar 平均在平移下不变（Haar 测度不变性的有限群版本）。 -/
theorem finiteHaarAverage_shift (f : ZMod 3 → ℂ) (a : ZMod 3) :
    finiteHaarAverage (fun x => f (x + a)) = finiteHaarAverage f := by
  unfold finiteHaarAverage
  congr 1
  let e : ZMod 3 ≃ ZMod 3 := Equiv.addRight a
  exact Fintype.sum_equiv e (fun x => f (x + a)) f (fun x => rfl)

/-- 离散格距 `a` 下的 `O(a²)` 连续外推模型（连续极限的数值外推代理）。 -/
noncomputable def linearContinuumExtrapolation (c₀ c₁ a : ℝ) : ℝ :=
  c₀ + c₁ * a ^ 2

/-- 当格距 `a → 0` 时，`c₀ + c₁ a²` 收敛到连续值 `c₀`。 -/
theorem linearContinuumExtrapolation_tendsto (c₀ c₁ : ℝ) :
    Filter.Tendsto (fun a : ℝ => linearContinuumExtrapolation c₀ c₁ a)
      (nhds 0) (nhds c₀) := by
  have hcont : Continuous (fun a : ℝ => linearContinuumExtrapolation c₀ c₁ a) := by
    unfold linearContinuumExtrapolation
    exact continuous_const.add (continuous_const.mul (continuous_id.pow 2))
  have h := hcont.tendsto 0
  simpa [linearContinuumExtrapolation] using h

/-- 重组化后的非微扰矩阵元 `M^R = Z M^bare`（非微扰矩阵元契约的代数代理）。 -/
noncomputable def renormalizedMatrixElement (Z bare : ℂ) : ℂ :=
  Z * bare

/-- 由三点/两点比值得到重组化矩阵元。 -/
theorem renormalizedMatrixElement_from_ratio
    (Z C3pt C2pt : ℂ) (hC2pt : C2pt ≠ 0) :
    renormalizedMatrixElement Z (bareMatrixElement C3pt C2pt)
      = Z * C3pt / C2pt := by
  unfold renormalizedMatrixElement bareMatrixElement threePointRatio
  field_simp [hC2pt]

/-- 有限群 Haar 平均的归一化：常数函数平均仍为原常数。 -/
theorem finiteHaarAverage_const (c : ℂ) :
    finiteHaarAverage (fun _x : ZMod 3 => c) = c := by
  unfold finiteHaarAverage
  rw [Finset.sum_const, Finset.card_univ, ZMod.card]
  ring

section GeneralFiniteGroupHaar

variable {G : Type*} [nonempty : Nonempty G] [fintype : Fintype G]

/-- 任意有限群上的归一化 Haar 平均（有限群 Haar 测度代理）。 -/
noncomputable def finiteGroupHaarAverage (f : G → ℂ) : ℂ :=
  (1 / (Fintype.card G : ℂ)) * ∑ g : G, f g

/-- 有限群 Haar 平均归一化：常数函数平均仍为原常数。 -/
theorem finiteGroupHaarAverage_const (c : ℂ) :
    finiteGroupHaarAverage (fun _x : G => c) = c := by
  unfold finiteGroupHaarAverage
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  have hcard : (Fintype.card G : ℂ) ≠ 0 := by
    exact_mod_cast Fintype.card_ne_zero
  field_simp [hcard]

variable [group : Group G]

omit nonempty in
/-- 有限群 Haar 平均在左乘下不变。 -/
theorem finiteGroupHaarAverage_left_mul (f : G → ℂ) (a : G) :
    finiteGroupHaarAverage (fun x => f (a * x))
      = finiteGroupHaarAverage f := by
  unfold finiteGroupHaarAverage
  congr 1
  let e : G ≃ G := Equiv.mulLeft a
  exact Fintype.sum_equiv e (fun x => f (a * x)) f (fun x => rfl)

omit nonempty in
/-- 有限群 Haar 平均在右乘下不变。 -/
theorem finiteGroupHaarAverage_right_mul (f : G → ℂ) (a : G) :
    finiteGroupHaarAverage (fun x => f (x * a))
      = finiteGroupHaarAverage f := by
  unfold finiteGroupHaarAverage
  congr 1
  let e : G ≃ G := Equiv.mulRight a
  exact Fintype.sum_equiv e (fun x => f (x * a)) f (fun x => rfl)

end GeneralFiniteGroupHaar

/-- 一维 Euclidean 高斯积分（完整圈积分的高斯积分基础代理）：
`∫ dx exp(-b x²) = sqrt(π / b)`。 -/
theorem gaussianIntegral_one_dimensional (b : ℝ) :
    ∫ x : ℝ, Real.exp (-b * x ^ 2) = Real.sqrt (Real.pi / b) := by
  exact integral_gaussian b

/-- 一维 Euclidean 单圈标量蝌蚪积分（动量积分代理）：
`∫ dp (p² + m²)⁻¹ = π / |m|`。 -/
theorem oneLoopTadpole1D (m : ℝ) (hm : m ≠ 0) :
    ∫ p : ℝ, (m ^ 2 + p ^ 2)⁻¹ = Real.pi / |m| := by
  have hmpos : 0 < |m| := abs_pos.mpr hm
  have hfun : (fun p : ℝ => (m ^ 2 + p ^ 2)⁻¹)
      = fun p : ℝ => (|m| ^ 2 + p ^ 2)⁻¹ := by
    funext p
    rw [sq_abs]
  rw [hfun]
  have h1 : (fun p : ℝ => (|m| ^ 2 + p ^ 2)⁻¹)
      = fun p : ℝ => (|m| ^ 2)⁻¹ * (1 + (p / |m|) ^ 2)⁻¹ := by
    funext p
    field_simp [hmpos.ne']
  rw [h1]
  rw [MeasureTheory.integral_const_mul]
  rw [MeasureTheory.Measure.integral_comp_div (fun y : ℝ => (1 + y ^ 2)⁻¹) |m|]
  rw [integral_univ_inv_one_add_sq]
  simp only [smul_eq_mul, abs_of_pos hmpos]
  field_simp [hmpos.ne']

/-- 有限动量截断 `[-L,L]` 的一维标量蝌蚪积分：
`∫_{-L}^{L} dp (p² + m²)⁻¹ = 2 arctan(L/m)/m`（`m>0`）。 -/
theorem oneLoopTadpoleFiniteCutoff (m L : ℝ) (hm : 0 < m) :
    (∫ p : ℝ in (-L)..L, (m ^ 2 + p ^ 2)⁻¹)
      = 2 * Real.arctan (L / m) / m := by
  have h := integral_inv_sq_add_sq (a := -L) (b := L) (c := m) hm.ne'
  have harg : -L / m = -(L / m) := by ring
  rw [h, harg, Real.arctan_neg]
  field_simp [hm.ne']
  ring

/-- 截断 `L→∞` 时一维标量蝌蚪积分收敛到 `π/m`。 -/
theorem oneLoopTadpoleFiniteCutoff_tendsto (m : ℝ) (hm : 0 < m) :
    Filter.Tendsto (fun L : ℝ => ∫ p : ℝ in (-L)..L, (m ^ 2 + p ^ 2)⁻¹)
      Filter.atTop (nhds (Real.pi / m)) := by
  have hdiv : Filter.Tendsto (fun L : ℝ => L / m) Filter.atTop Filter.atTop := by
    have h := Filter.Tendsto.atTop_div_const hm (Filter.tendsto_id)
    simpa using h
  have harctan : Filter.Tendsto (fun L : ℝ => Real.arctan (L / m))
      Filter.atTop (nhds (Real.pi / 2)) := by
    have h := Real.tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds
    exact h.comp hdiv
  have hres : Filter.Tendsto (fun L : ℝ => 2 * Real.arctan (L / m) / m)
      Filter.atTop (nhds (2 * (Real.pi / 2) / m)) := by
    exact (tendsto_const_nhds.mul harctan).div_const m
  have hsimp : 2 * (Real.pi / 2) / m = Real.pi / m := by
    field_simp [hm.ne']
  rw [← hsimp]
  exact hres.congr' (Filter.Eventually.of_forall (fun L => by
    simp only [oneLoopTadpoleFiniteCutoff m L hm]))

/-- 实区间 Feynman 参数恒等式：对正数 `A,B`，
`∫_0^1 dt / (tA + (1-t)B)² = 1/(AB)`（四维 Feynman 参数化的标量代理）。 -/
theorem feynmanParameterIdentity (A B : ℝ) (hA : 0 < A) (hB : 0 < B) :
    (∫ t : ℝ in (0 : ℝ)..1, (t * A + (1 - t) * B)⁻¹ ^ 2) = (A * B)⁻¹ := by
  have huIcc : Set.uIcc (0 : ℝ) 1 = Set.Icc (0 : ℝ) 1 := Set.uIcc_of_le (by norm_num)
  have hLpos : ∀ t ∈ Set.uIcc (0 : ℝ) 1, 0 < t * A + (1 - t) * B := by
    intro t ht
    rw [huIcc] at ht
    rcases ht with ⟨ht0, ht1⟩
    rcases le_total A B with hABle | hBAle
    · have hnonneg : 0 ≤ (1 - t) * (B - A) :=
        mul_nonneg (sub_nonneg.mpr ht1) (sub_nonneg.mpr hABle)
      nlinarith
    · have hnonneg : 0 ≤ t * (A - B) :=
        mul_nonneg ht0 (sub_nonneg.mpr hBAle)
      nlinarith
  by_cases hAB : A = B
  · subst B
    have hfun : (fun t : ℝ => (t * A + (1 - t) * A)⁻¹ ^ 2) = fun _ => A⁻¹ ^ 2 := by
      funext t
      have hlin : t * A + (1 - t) * A = A := by ring
      rw [hlin]
    rw [hfun, intervalIntegral.integral_const]
    simp only [sub_zero, one_smul]
    field_simp [hA.ne']
  · have hABne : A - B ≠ 0 := sub_ne_zero.mpr hAB
    let L : ℝ → ℝ := fun t => t * A + (1 - t) * B
    let g : ℝ → ℝ := fun t => -(((A - B) * L t)⁻¹)
    have hLderiv : ∀ t : ℝ, HasDerivAt L (A - B) t := by
      intro t
      have h1 : HasDerivAt (fun y : ℝ => y * A) A t := by
        simpa using (hasDerivAt_id t).mul_const A
      have h2 : HasDerivAt (fun y : ℝ => (1 - y) * B) (-B) t := by
        simpa using ((hasDerivAt_const t (1 : ℝ)).sub (hasDerivAt_id t)).mul_const B
      have hsum_fun : (fun y : ℝ => y * A + (1 - y) * B)
          = (fun y : ℝ => y * A) + fun y : ℝ => (1 - y) * B := by
        funext y
        rfl
      have h := h1.add h2
      rw [← hsum_fun] at h
      change HasDerivAt (fun y : ℝ => y * A + (1 - y) * B) (A - B) t
      simpa [sub_eq_add_neg] using h
    have hderiv : ∀ t ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt g ((L t)⁻¹ ^ 2) t := by
      intro t ht
      have hLpos_t : 0 < L t := hLpos t ht
      have hLne : L t ≠ 0 := hLpos_t.ne'
      have hprod : HasDerivAt (fun y : ℝ => (A - B) * L y) ((A - B) * (A - B)) t :=
        (hLderiv t).const_mul (A - B)
      have hprodne : (A - B) * L t ≠ 0 := mul_ne_zero hABne hLne
      have hinv := hprod.inv hprodne
      have hneg := hinv.neg
      have heq : -(-((A - B) * (A - B)) / ((A - B) * L t) ^ 2) = (L t)⁻¹ ^ 2 := by
        field_simp [hABne, hLne]
      exact hneg.congr_deriv heq
    have hLcont : Continuous L := by
      unfold L
      fun_prop
    have hLposL : ∀ x ∈ Set.uIcc (0 : ℝ) 1, L x ≠ 0 := by
      intro x hx
      exact (hLpos x hx).ne'
    have hcont : ContinuousOn (fun t : ℝ => (L t)⁻¹ ^ 2) (Set.uIcc (0 : ℝ) 1) := by
      exact (hLcont.continuousOn.inv₀ hLposL).pow 2
    have hint : IntervalIntegrable (fun t : ℝ => (L t)⁻¹ ^ 2) volume 0 1 :=
      hcont.intervalIntegrable
    have hcalc := intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint
    rw [hcalc]
    have hL0 : L 0 = B := by unfold L; ring
    have hL1 : L 1 = A := by unfold L; ring
    unfold g
    rw [hL0, hL1]
    field_simp [hABne, hA.ne', hB.ne']
    ring

end EnsembleAndLimits

section GrassmannWickModel


/-! ## 有限维 Grassmann/外代数与四变量高斯 Wick 模型

本段用 Mathlib 的典范外代数 `ExteriorAlgebra ℂ (Fin (2n) → ℂ)` 构造有限维
Grassmann 代数：生成元满足反对易与幂零关系，顶系数泛函由外代数基的顶单项式
坐标给出，并证明满次数外积的行列式公式与非顶次数的零化。随后在四个 Grassmann
变量（两对规范配对）上定义高斯权重与期望泛函，严格证明正规化、一/三点零矩、
二点协方差与四点 Pfaffian Wick 展开。这里的四变量模型是显式有限维外代数
定理，不冒充无限维 Grassmann 路径积分或完整 QCD 路径积分。

-/
abbrev GrassmannVector (n : ℕ) := Fin (2 * n) → ℂ

/-- 有限维 `2n` 变量 Grassmann 外代数 `Λ(ℂ^{2n})`。 -/
abbrev GrassmannAlgebra (n : ℕ) := ExteriorAlgebra ℂ (GrassmannVector n)
/-- `ℂ^{2n}` 的标准坐标基。 -/
noncomputable def grassmannBasis (n : ℕ) : Module.Basis (Fin (2 * n)) ℂ (GrassmannVector n) :=
  Pi.basisFun ℂ (Fin (2 * n))
/-- 以 `Finset (Fin (2n))` 为指标的外代数典范基。 -/
noncomputable def grassmannExtBasis (n : ℕ) :
    Module.Basis (Finset (Fin (2 * n))) ℂ (GrassmannAlgebra n) :=
  (grassmannBasis n).ExteriorAlgebra
/-- 顶次数坐标线性泛函（取满集合的基坐标）。 -/
noncomputable def grassmannTopCoeff (n : ℕ) : GrassmannAlgebra n →ₗ[ℂ] ℂ :=
  (grassmannExtBasis n).coord Finset.univ
/-- 顶系数泛函的函数式接口包装（用于清晰的定理陈述与导出）。 -/
noncomputable def grassmannTopEval (n : ℕ) (x : GrassmannAlgebra n) : ℂ :=
  grassmannTopCoeff n x

/-- 外代数生成元映射 `u ↦ [u]` 的接口包装。 -/
noncomputable def grassmannIota (n : ℕ) (u : GrassmannVector n) : GrassmannAlgebra n :=
  ExteriorAlgebra.ι ℂ u

/-- 外积多线性映射的接口包装。 -/
noncomputable def grassmannIotaMulti (n k : ℕ) (v : Fin k → GrassmannVector n) :
    GrassmannAlgebra n :=
  ExteriorAlgebra.ιMulti ℂ k v
/-- 由函数创建矩阵的接口包装（用于清晰的定理陈述与导出）。 -/
def grassmannMatrixOf {m n : Type*} (f : m → n → ℂ) : Matrix m n ℂ :=
  Matrix.of f

/-- 指标列表长度的接口包装（用于清晰的定理陈述与导出）。 -/
def grassmannListLen (n : ℕ) (l : List (Fin (2 * n))) : ℕ := l.length

/-- 顶系数在典范外基上的取值：仅满集合为 `1`。 -/
lemma grassmannTopCoeff_extBasis (n : ℕ) (s : Finset (Fin (2 * n))) :
    grassmannTopCoeff n (grassmannExtBasis n s) = if s = Finset.univ then 1 else 0 := by
  classical
  simp [grassmannTopCoeff, Finsupp.single_apply]

/-- 顶系数与 `Λ^{2n}` 上外幂对偶坐标一致。 -/
lemma grassmannTopCoeff_eq_topDual (n : ℕ) (x : GrassmannAlgebra n) (hx : x ∈ (⋀[ℂ]^(2 * n) (GrassmannVector n) : Submodule ℂ (GrassmannAlgebra n))) :
    grassmannTopCoeff n x =
      (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
        ⟨Finset.univ, by simp⟩) ⟨x, hx⟩ := by
  classical
  let sTop : Set.powersetCard (Fin (2 * n)) (2 * n) := ⟨Finset.univ, by simp⟩
  let B : Module.Basis (Set.powersetCard (Fin (2 * n)) (2 * n)) ℂ
      (⋀[ℂ]^(2 * n) (GrassmannVector n)) := Module.Basis.exteriorPower (2 * n) (grassmannBasis n)
  have huniq : ∀ s : Set.powersetCard (Fin (2 * n)) (2 * n), s = sTop := by
    intro s
    apply Subtype.ext
    apply Finset.eq_univ_of_card
    simpa using s.prop
  let c : ℂ := B.repr ⟨x, hx⟩ sTop
  have hsum : (∑ s, B.repr ⟨x, hx⟩ s • B s) = ⟨x, hx⟩ := by
    simpa using (B.sum_repr ⟨x, hx⟩)
  have hcollapse : (∑ s, B.repr ⟨x, hx⟩ s • B s) = c • B sTop := by
    apply Finset.sum_eq_single (s := Finset.univ)
      (f := fun s => B.repr ⟨x, hx⟩ s • B s) sTop
    · intro s _ hs
      exact absurd (huniq s) hs
    · intro hnot
      exact absurd (Finset.mem_univ sTop) hnot
  have hx_eq : (⟨x, hx⟩ : ⋀[ℂ]^(2 * n) (GrassmannVector n)) = c • B sTop := by
    rw [← hsum]
    exact hcollapse
  have hveq : (B sTop : GrassmannAlgebra n) = grassmannExtBasis n Finset.univ := by
    have h := ExteriorAlgebra.basis_eq_coe_basis (b := grassmannBasis n) sTop
    -- h : grassmannExtBasis n ↑sTop = ↑(B sTop)
    simpa [grassmannExtBasis, B, sTop] using h.symm
  have hψ : (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
      ⟨Finset.univ, by simp⟩) (B sTop) = 1 := by
    rw [← exteriorPower.basis_repr_apply]
    simp [B, sTop]
  have hψ_full : (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
      ⟨Finset.univ, by simp⟩) ⟨x, hx⟩ = c := by
    calc (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
          ⟨Finset.univ, by simp⟩) ⟨x, hx⟩
        = (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
          ⟨Finset.univ, by simp⟩) (c • B sTop) := by
            simpa using congrArg (exteriorPower.ιMultiDual ℂ (2 * n) (grassmannBasis n)
              ⟨Finset.univ, by simp⟩) hx_eq
      _ = c * 1 := by
            rw [map_smul, hψ]
            simp
      _ = c := by simp
  rw [hψ_full]
  have htop : grassmannTopCoeff n x = c := by
    rw [show x = c • (B sTop : GrassmannAlgebra n) by
      exact congr_arg Subtype.val hx_eq]
    rw [map_smul, hveq, grassmannTopCoeff_extBasis]
    simp [c]
  exact htop

/-- 满次数外积 `v₀∧…∧v_{2n-1}` 的顶系数等于坐标矩阵行列式。 -/
lemma grassmannExteriorTopDet (n : ℕ) (v : Fin (2 * n) → GrassmannVector n) :
    grassmannTopCoeff n (ExteriorAlgebra.ιMulti ℂ (2 * n) v) =
      (Matrix.of fun i j =>
        (grassmannBasis n).coord
          (Finset.orderEmbOfFin (Finset.univ : Finset (Fin (2 * n))) (by simp) j)
          (v i)).det := by
  classical
  have hx : ExteriorAlgebra.ιMulti ℂ (2 * n) v ∈
      (⋀[ℂ]^(2 * n) (GrassmannVector n) : Submodule ℂ (GrassmannAlgebra n)) :=
    ExteriorAlgebra.ιMulti_range (R := ℂ) (2 * n) (Set.mem_range_self v)
  rw [grassmannTopCoeff_eq_topDual n _ hx]
  let s : Set.powersetCard (Fin (2 * n)) (2 * n) := ⟨Finset.univ, by simp⟩
  have h := exteriorPower.ιMultiDual_apply_ιMulti ℂ (2 * n) (grassmannBasis n) s v
  simp only [Set.powersetCard.ofFinEmbEquiv_symm_apply] at h
  rw [← h]
  congr 1


/-- 顶系数在任何非顶次数 `k ≠ 2n` 的齐次外幂上为零。 -/
lemma grassmannTopCoeff_eq_zero_of_degree_ne (n k : ℕ) (x : GrassmannAlgebra n)
    (hx : x ∈ (⋀[ℂ]^k (GrassmannVector n) : Submodule ℂ (GrassmannAlgebra n))) (hk : k ≠ 2 * n) :
    grassmannTopCoeff n x = 0 := by
  classical
  unfold grassmannTopCoeff grassmannExtBasis Module.Basis.ExteriorAlgebra
  rw [Module.Basis.coord_apply, Module.Basis.repr_reindex_apply]
  let U : Finset (Fin (2 * n)) := Finset.univ
  let sTop : Set.powersetCard (Fin (2 * n)) U.card := ⟨U, by simp⟩
  have hk' : k ≠ U.card := by
    have hU : U.card = 2 * n := by simp [U]
    rwa [hU]
  have hzero := DirectSum.IsInternal.collectedBasis_repr_of_mem_ne
    (DirectSum.Decomposition.isInternal
      (fun i => (⋀[ℂ]^i (GrassmannVector n) : Submodule ℂ (GrassmannAlgebra n))))
    (fun i => Module.Basis.exteriorPower i (grassmannBasis n))
    (i := k) (j := U.card) (a := sTop) hk' hx
  rw [Set.powersetCard.prodEquiv_symm_apply]
  convert hzero using 2
  apply Sigma.ext
  · rfl
  · apply heq_of_eq
    apply Subtype.ext
    rfl


/-- 有限 `2n` 个 Grassmann 变量的外代数生成元 `θᵢ`。 -/
noncomputable def grassmannGen (n : ℕ) (i : Fin (2 * n)) : GrassmannAlgebra n :=
  ExteriorAlgebra.ι ℂ (grassmannBasis n i)

/-- 生成元两两反对易：`θᵢ θⱼ + θⱼ θᵢ = 0`。 -/
theorem grassmannGen_anticommute (n : ℕ) (i j : Fin (2 * n)) :
    grassmannGen n i * grassmannGen n j + grassmannGen n j * grassmannGen n i = 0 := by
  simp [grassmannGen]

/-- 每个 Grassmann 生成元平方为零：`θᵢ² = 0`。 -/
theorem grassmannGen_sq_zero (n : ℕ) (i : Fin (2 * n)) :
    grassmannGen n i * grassmannGen n i = 0 := by
  simp [grassmannGen]

/-- 生成元指标列表乘积的函数式接口包装。 -/
noncomputable def grassmannListProd (n : ℕ) (l : List (Fin (2 * n))) :
    GrassmannAlgebra n :=
  (l.map (grassmannGen n)).prod

/-- 规范顶单项式 `θ₀θ₁⋯θ_{2n-1}` 的接口包装。 -/
noncomputable def grassmannCanonicalTopProduct (n : ℕ) : GrassmannAlgebra n :=
  (List.ofFn fun i : Fin (2 * n) => grassmannGen n i).prod

/-- 四点（两对）Grassmann 模型的生成元（`θ₀,θ₁,θ₂,θ₃`）。 -/
noncomputable def grassmannGen4 (i : Fin 4) : GrassmannAlgebra 2 :=
  ExteriorAlgebra.ι ℂ (grassmannBasis 2 i)

/-- 第一对规范配对生成元 `θ₀ θ₁`。 -/
noncomputable def grassmannPair0 : GrassmannAlgebra 2 := grassmannGen4 0 * grassmannGen4 1
/-- 第二对规范配对生成元 `θ₂ θ₃`。 -/
noncomputable def grassmannPair1 : GrassmannAlgebra 2 := grassmannGen4 2 * grassmannGen4 3
/-- 四变量规范化高斯权重 `exp(θ₀θ₁ + θ₂θ₃) = (1+θ₀θ₁)(1+θ₂θ₃)`。 -/
noncomputable def grassmannWeight : GrassmannAlgebra 2 := (1 + grassmannPair0) * (1 + grassmannPair1)
/-- Grassmann 高斯泛函 `ω(x) = topCoeff(G·x)`（正规化后 `ω(1)=1`）。 -/
noncomputable def grassmannExpectation (x : GrassmannAlgebra 2) : ℂ := grassmannTopCoeff 2 (grassmannWeight * x)

/-- 两个 Grassmann 线性形式的规范辛协方差（两对配对之和）。 -/
noncomputable def grassmannCovariance (u v : GrassmannVector 2) : ℂ :=
  u 0 * v 1 - u 1 * v 0 + u 2 * v 3 - u 3 * v 2

lemma grassmannTopCoeff_one_zero : grassmannTopCoeff 2 (1 : GrassmannAlgebra 2) = 0 := by
  apply grassmannTopCoeff_eq_zero_of_degree_ne 2 0 1
  · simp [ExteriorAlgebra.exteriorPower]
  · norm_num

lemma grassmannTopCoeff_iotaMulti6_zero (v : Fin 6 → GrassmannVector 2) :
    grassmannTopCoeff 2 (ExteriorAlgebra.ιMulti ℂ 6 v) = 0 := by
  exact grassmannTopCoeff_eq_zero_of_degree_ne 2 6 (ExteriorAlgebra.ιMulti ℂ 6 v)
    (ExteriorAlgebra.ιMulti_range (R := ℂ) 6 (Set.mem_range_self v))
    (by norm_num)

lemma grassmannTopCoeff_iotaMulti8_zero (v : Fin 8 → GrassmannVector 2) :
    grassmannTopCoeff 2 (ExteriorAlgebra.ιMulti ℂ 8 v) = 0 := by
  exact grassmannTopCoeff_eq_zero_of_degree_ne 2 8 (ExteriorAlgebra.ιMulti ℂ 8 v)
    (ExteriorAlgebra.ιMulti_range (R := ℂ) 8 (Set.mem_range_self v))
    (by norm_num)

lemma grassmannOrderEmbOfFin_univ_apply (k : ℕ) (j : Fin k) :
    (Finset.univ : Finset (Fin k)).orderEmbOfFin (by simp) j = j := by
  have h : OrderEmbedding.id (Fin k) =
      (Finset.univ : Finset (Fin k)).orderEmbOfFin (by simp) := by
    apply Finset.orderEmbOfFin_unique'
    intro x
    simp
  exact (congr_fun (congr_arg DFunLike.coe h) j).symm

lemma grassmannTopCoeff4_det_raw (v : Fin 4 → GrassmannVector 2) :
    grassmannTopCoeff 2 (ExteriorAlgebra.ιMulti ℂ 4 v) =
      (Matrix.of fun i j => v i j).det := by
  rw [grassmannExteriorTopDet]
  congr 1
  ext i j
  simp [grassmannBasis, grassmannOrderEmbOfFin_univ_apply]

/-- 四个 Grassmann 线性形式的满次数顶系数等于其 4×4 系数矩阵行列式。 -/
lemma grassmannTopCoeff4_det (v : Fin 4 → GrassmannVector 2) :
    grassmannTopEval 2 (grassmannIotaMulti 2 4 v) =
      (grassmannMatrixOf fun i j => v i j).det := by
  simpa [grassmannTopEval, grassmannIotaMulti, grassmannMatrixOf]
    using grassmannTopCoeff4_det_raw v

lemma grassmann_prod_gen_pair (u v : GrassmannVector 2) :
    grassmannPair0 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) =
      ExteriorAlgebra.ιMulti ℂ 4 ![grassmannBasis 2 0, grassmannBasis 2 1, u, v] := by
  simp [grassmannPair0, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_gen_pair1 (u v : GrassmannVector 2) :
    grassmannPair1 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) =
      ExteriorAlgebra.ιMulti ℂ 4 ![grassmannBasis 2 2, grassmannBasis 2 3, u, v] := by
  simp [grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_gen_pair0_pair1 (u v : GrassmannVector 2) :
    grassmannPair0 * grassmannPair1 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) =
      ExteriorAlgebra.ιMulti ℂ 6
        ![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3, u, v] := by
  simp [grassmannPair0, grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_uv_degree2 (u v : GrassmannVector 2) :
    (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) =
      ExteriorAlgebra.ιMulti ℂ 2 ![u, v] := by
  simp [ExteriorAlgebra.ιMulti_apply]

lemma grassmannWeight_mul_expand (x : GrassmannAlgebra 2) :
    grassmannWeight * x = x + grassmannPair0 * x + grassmannPair1 * x + grassmannPair0 * grassmannPair1 * x := by
  unfold grassmannWeight
  noncomm_ring

lemma grassmannTopCoeff_iotaMulti2_zero (v : Fin 2 → GrassmannVector 2) :
    grassmannTopCoeff 2 (ExteriorAlgebra.ιMulti ℂ 2 v) = 0 := by
  exact grassmannTopCoeff_eq_zero_of_degree_ne 2 2 (ExteriorAlgebra.ιMulti ℂ 2 v)
    (ExteriorAlgebra.ιMulti_range (R := ℂ) 2 (Set.mem_range_self v))
    (by norm_num)

lemma grassmann_det_four_forms_pfaffian (u0 u1 u2 u3 : GrassmannVector 2) :
    (Matrix.of fun i j => (![u0, u1, u2, u3] : Fin 4 → GrassmannVector 2) i j).det =
      grassmannCovariance u0 u1 * grassmannCovariance u2 u3 - grassmannCovariance u0 u2 * grassmannCovariance u1 u3 + grassmannCovariance u0 u3 * grassmannCovariance u1 u2 := by
  rw [Matrix.det_succ_row_zero]
  simp [Fin.sum_univ_four, Matrix.det_fin_three, grassmannCovariance, Matrix.submatrix_apply, Fin.succAbove]
  ring

lemma grassmann_det_rows_01 (u v : GrassmannVector 2) :
    (Matrix.of fun i j =>
      (![grassmannBasis 2 0, grassmannBasis 2 1, u, v] : Fin 4 → GrassmannVector 2) i j).det =
      u 2 * v 3 - u 3 * v 2 := by
  rw [grassmann_det_four_forms_pfaffian]
  simp [grassmannCovariance, grassmannBasis, Pi.basisFun_apply]
  ring

lemma grassmann_det_rows_23 (u v : GrassmannVector 2) :
    (Matrix.of fun i j =>
      (![grassmannBasis 2 2, grassmannBasis 2 3, u, v] : Fin 4 → GrassmannVector 2) i j).det =
      u 0 * v 1 - u 1 * v 0 := by
  rw [grassmann_det_four_forms_pfaffian]
  simp [grassmannCovariance, grassmannBasis, Pi.basisFun_apply]
  ring

lemma grassmannTopCoeff_pair0_mul (u v : GrassmannVector 2) :
    grassmannTopCoeff 2 (grassmannPair0 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v))) =
      u 2 * v 3 - u 3 * v 2 := by
  rw [show grassmannPair0 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v)) =
      grassmannPair0 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) by
        simp only [mul_assoc]
      ]
  rw [grassmann_prod_gen_pair, grassmannTopCoeff4_det_raw, grassmann_det_rows_01]

lemma grassmannTopCoeff_pair1_mul (u v : GrassmannVector 2) :
    grassmannTopCoeff 2 (grassmannPair1 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v))) =
      u 0 * v 1 - u 1 * v 0 := by
  rw [show grassmannPair1 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v)) =
      grassmannPair1 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) by
        simp only [mul_assoc]
      ]
  rw [grassmann_prod_gen_pair1, grassmannTopCoeff4_det_raw, grassmann_det_rows_23]

lemma grassmannTopCoeff_pair01_mul (u v : GrassmannVector 2) :
    grassmannTopCoeff 2 (grassmannPair0 * grassmannPair1 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v))) = 0 := by
  rw [show grassmannPair0 * grassmannPair1 * ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v)) =
      grassmannPair0 * grassmannPair1 * (ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v) by
        simp only [mul_assoc]
      ]
  rw [grassmann_prod_gen_pair0_pair1, grassmannTopCoeff_iotaMulti6_zero]

lemma grassmannTopCoeff_uv_zero (u v : GrassmannVector 2) :
    grassmannTopCoeff 2 ((ExteriorAlgebra.ι ℂ u) * (ExteriorAlgebra.ι ℂ v)) = 0 := by
  rw [grassmann_prod_uv_degree2, grassmannTopCoeff_iotaMulti2_zero]

/-- 四变量 Grassmann 高斯模型两点 Wick 定理（任意线性形式）。 -/
theorem grassmannWick_two_point (u v : GrassmannVector 2) :
    grassmannExpectation (grassmannIota 2 u * grassmannIota 2 v) =
      grassmannCovariance u v := by
  unfold grassmannIota
  unfold grassmannExpectation
  rw [grassmannWeight_mul_expand]
  simp only [map_add]
  rw [grassmannTopCoeff_uv_zero, grassmannTopCoeff_pair0_mul, grassmannTopCoeff_pair1_mul, grassmannTopCoeff_pair01_mul]
  unfold grassmannCovariance
  ring



lemma grassmann_prod_pair0_degree2 :
    grassmannPair0 = ExteriorAlgebra.ιMulti ℂ 2
      ![grassmannBasis 2 0, grassmannBasis 2 1] := by
  simp [grassmannPair0, grassmannGen4, ExteriorAlgebra.ιMulti_apply]

lemma grassmann_prod_pair1_degree2 :
    grassmannPair1 = ExteriorAlgebra.ιMulti ℂ 2
      ![grassmannBasis 2 2, grassmannBasis 2 3] := by
  simp [grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply]

lemma grassmann_prod_pair01_degree4 :
    grassmannPair0 * grassmannPair1 = ExteriorAlgebra.ιMulti ℂ 4
      ![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3] := by
  simp [grassmannPair0, grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmannTopCoeff_gPair0_zero : grassmannTopCoeff 2 grassmannPair0 = 0 := by
  rw [grassmann_prod_pair0_degree2, grassmannTopCoeff_iotaMulti2_zero]

lemma grassmannTopCoeff_gPair1_zero : grassmannTopCoeff 2 grassmannPair1 = 0 := by
  rw [grassmann_prod_pair1_degree2, grassmannTopCoeff_iotaMulti2_zero]

lemma grassmannTopCoeff_gPair01_one : grassmannTopCoeff 2 (grassmannPair0 * grassmannPair1) = 1 := by
  rw [grassmann_prod_pair01_degree4, grassmannTopCoeff4_det_raw]
  have hmat : (Matrix.of fun i j =>
      (![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3] :
        Fin 4 → GrassmannVector 2) i j) = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [grassmannBasis, Pi.basisFun_apply]
  rw [hmat, Matrix.det_one]

/-- 高斯泛函正规化：`ω(1) = 1`。 -/
theorem grassmannGaussian_normalization :
    grassmannExpectation (1 : GrassmannAlgebra 2) = 1 := by
  unfold grassmannExpectation
  rw [grassmannWeight_mul_expand 1]
  simp only [map_add, mul_one]
  rw [grassmannTopCoeff_one_zero, grassmannTopCoeff_gPair0_zero, grassmannTopCoeff_gPair1_zero,
    grassmannTopCoeff_gPair01_one]
  ring

lemma grassmann_prod_four_forms (u0 u1 u2 u3 : GrassmannVector 2) :
    (ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3) =
      ExteriorAlgebra.ιMulti ℂ 4 ![u0, u1, u2, u3] := by
  simp [ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair0_four (u0 u1 u2 u3 : GrassmannVector 2) :
    grassmannPair0 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3)) =
      ExteriorAlgebra.ιMulti ℂ 6
        ![grassmannBasis 2 0, grassmannBasis 2 1, u0, u1, u2, u3] := by
  simp [grassmannPair0, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair1_four (u0 u1 u2 u3 : GrassmannVector 2) :
    grassmannPair1 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3)) =
      ExteriorAlgebra.ιMulti ℂ 6
        ![grassmannBasis 2 2, grassmannBasis 2 3, u0, u1, u2, u3] := by
  simp [grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair01_four (u0 u1 u2 u3 : GrassmannVector 2) :
    grassmannPair0 * grassmannPair1 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3)) =
      ExteriorAlgebra.ιMulti ℂ 8
        ![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3,
          u0, u1, u2, u3] := by
  simp [grassmannPair0, grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

/-- 四变量 Grassmann 高斯模型四点 Wick 定理（三项 Pfaffian 展开）。 -/
theorem grassmannWick_four_point (u0 u1 u2 u3 : GrassmannVector 2) :
    grassmannExpectation (grassmannIota 2 u0 * grassmannIota 2 u1 *
      grassmannIota 2 u2 * grassmannIota 2 u3) =
      grassmannCovariance u0 u1 * grassmannCovariance u2 u3 - grassmannCovariance u0 u2 * grassmannCovariance u1 u3 + grassmannCovariance u0 u3 * grassmannCovariance u1 u2 := by
  unfold grassmannIota
  unfold grassmannExpectation
  rw [grassmannWeight_mul_expand]
  simp only [map_add]
  have h0 : grassmannTopCoeff 2 ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3)) =
      (Matrix.of fun i j =>
        (![u0, u1, u2, u3] : Fin 4 → GrassmannVector 2) i j).det := by
    rw [grassmann_prod_four_forms, grassmannTopCoeff4_det_raw]
  have h1 : grassmannTopCoeff 2 (grassmannPair0 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3))) = 0 := by
    rw [grassmann_prod_pair0_four, grassmannTopCoeff_iotaMulti6_zero]
  have h2 : grassmannTopCoeff 2 (grassmannPair1 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3))) = 0 := by
    rw [grassmann_prod_pair1_four, grassmannTopCoeff_iotaMulti6_zero]
  have h3 : grassmannTopCoeff 2 (grassmannPair0 * grassmannPair1 * ((ExteriorAlgebra.ι ℂ u0) * (ExteriorAlgebra.ι ℂ u1) *
      (ExteriorAlgebra.ι ℂ u2) * (ExteriorAlgebra.ι ℂ u3))) = 0 := by
    rw [grassmann_prod_pair01_four, grassmannTopCoeff_iotaMulti8_zero]
  rw [h0, h1, h2, h3]
  rw [grassmann_det_four_forms_pfaffian]
  ring


lemma grassmannTopCoeff_iotaMulti_ne_four {k : ℕ} (hk : k ≠ 4) (v : Fin k → GrassmannVector 2) :
    grassmannTopCoeff 2 (ExteriorAlgebra.ιMulti ℂ k v) = 0 := by
  exact grassmannTopCoeff_eq_zero_of_degree_ne 2 k (ExteriorAlgebra.ιMulti ℂ k v)
    (ExteriorAlgebra.ιMulti_range (R := ℂ) k (Set.mem_range_self v))
    (by simpa using hk)

lemma grassmann_prod_single_form (u : GrassmannVector 2) :
    ExteriorAlgebra.ι ℂ u = ExteriorAlgebra.ιMulti ℂ 1 ![u] := by
  simp [ExteriorAlgebra.ιMulti_apply]

lemma grassmann_prod_pair0_single (u : GrassmannVector 2) :
    grassmannPair0 * ExteriorAlgebra.ι ℂ u =
      ExteriorAlgebra.ιMulti ℂ 3 ![grassmannBasis 2 0, grassmannBasis 2 1, u] := by
  simp [grassmannPair0, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair1_single (u : GrassmannVector 2) :
    grassmannPair1 * ExteriorAlgebra.ι ℂ u =
      ExteriorAlgebra.ιMulti ℂ 3 ![grassmannBasis 2 2, grassmannBasis 2 3, u] := by
  simp [grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair01_single (u : GrassmannVector 2) :
    grassmannPair0 * grassmannPair1 * ExteriorAlgebra.ι ℂ u =
      ExteriorAlgebra.ιMulti ℂ 5
        ![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3, u] := by
  simp [grassmannPair0, grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

/-- 奇数个 Grassmann 线性形式的一点期望为零。 -/
theorem grassmannWick_one_point (u : GrassmannVector 2) :
    grassmannExpectation (grassmannIota 2 u) = 0 := by
  unfold grassmannIota
  unfold grassmannExpectation
  rw [grassmannWeight_mul_expand]
  simp only [map_add]
  rw [grassmann_prod_pair0_single, grassmann_prod_pair1_single, grassmann_prod_pair01_single]
  rw [grassmann_prod_single_form]
  simp only [grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (1 : ℕ) ≠ 4),
    grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (3 : ℕ) ≠ 4),
    grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (5 : ℕ) ≠ 4)]
  ring

lemma grassmann_prod_three_forms (u v w : GrassmannVector 2) :
    ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w =
      ExteriorAlgebra.ιMulti ℂ 3 ![u, v, w] := by
  simp [ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair0_three (u v w : GrassmannVector 2) :
    grassmannPair0 * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) =
      ExteriorAlgebra.ιMulti ℂ 5
        ![grassmannBasis 2 0, grassmannBasis 2 1, u, v, w] := by
  simp [grassmannPair0, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair1_three (u v w : GrassmannVector 2) :
    grassmannPair1 * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) =
      ExteriorAlgebra.ιMulti ℂ 5
        ![grassmannBasis 2 2, grassmannBasis 2 3, u, v, w] := by
  simp [grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

lemma grassmann_prod_pair01_three (u v w : GrassmannVector 2) :
    grassmannPair0 * grassmannPair1 *
      (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) =
      ExteriorAlgebra.ιMulti ℂ 7
        ![grassmannBasis 2 0, grassmannBasis 2 1, grassmannBasis 2 2, grassmannBasis 2 3, u, v, w] := by
  simp [grassmannPair0, grassmannPair1, grassmannGen4, ExteriorAlgebra.ιMulti_apply, mul_assoc]

/-- 三个 Grassmann 线性形式的三点期望为零。 -/
theorem grassmannWick_three_point (u v w : GrassmannVector 2) :
    grassmannExpectation (grassmannIota 2 u * grassmannIota 2 v * grassmannIota 2 w) = 0 := by
  unfold grassmannIota
  unfold grassmannExpectation
  rw [show grassmannWeight * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v *
      ExteriorAlgebra.ι ℂ w) =
      (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) +
      grassmannPair0 * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) +
      grassmannPair1 * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v * ExteriorAlgebra.ι ℂ w) +
      grassmannPair0 * grassmannPair1 * (ExteriorAlgebra.ι ℂ u * ExteriorAlgebra.ι ℂ v *
        ExteriorAlgebra.ι ℂ w) by
    unfold grassmannWeight
    noncomm_ring]
  simp only [map_add]
  rw [grassmann_prod_pair0_three, grassmann_prod_pair1_three, grassmann_prod_pair01_three]
  rw [grassmann_prod_three_forms]
  simp only [grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (3 : ℕ) ≠ 4),
    grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (5 : ℕ) ≠ 4),
    grassmannTopCoeff_iotaMulti_ne_four (by norm_num : (7 : ℕ) ≠ 4)]
  ring


/-- 规范配对 `k` 的偶指标 `2k`。 -/
def grassmannPairEven (n : ℕ) (k : Fin n) : Fin (2 * n) :=
  ⟨2 * k.val, by omega⟩

/-- 规范配对 `k` 的奇指标 `2k+1`。 -/
def grassmannPairOdd (n : ℕ) (k : Fin n) : Fin (2 * n) :=
  ⟨2 * k.val + 1, by omega⟩

/-- 生成元列表的乘积等于对应 `ιMulti` 外积。 -/
lemma grassmann_prod_list_eq_iotaMulti (n : ℕ) (l : List (Fin (2 * n))) :
    (l.map (grassmannGen n)).prod =
      ExteriorAlgebra.ιMulti ℂ l.length
        (fun i : Fin l.length => grassmannBasis n (l.get i)) := by
  rw [ExteriorAlgebra.ιMulti_apply]
  conv_lhs => rw [← List.ofFn_get l]
  rw [List.map_ofFn]
  simp [Function.comp_def, grassmannGen]



/-- 非满次数 `2n` 的生成元列表乘积顶系数为零。 -/
lemma grassmannTopCoeff_prod_list_eq_zero_raw (n : ℕ) (l : List (Fin (2 * n)))
    (hl : l.length ≠ 2 * n) :
    grassmannTopCoeff n ((l.map (grassmannGen n)).prod) = 0 := by
  rw [grassmann_prod_list_eq_iotaMulti]
  apply grassmannTopCoeff_eq_zero_of_degree_ne n l.length _
  · exact ExteriorAlgebra.ιMulti_range (R := ℂ) l.length (Set.mem_range_self _)
  · exact hl

/-- 规范顶单项式 `θ₀θ₁⋯θ_{2n-1}` 的顶系数为 `1`。 -/
lemma grassmannTopCoeff_canonicalTop_raw (n : ℕ) :
    grassmannTopCoeff n
      ((List.ofFn fun i : Fin (2 * n) => grassmannGen n i).prod) = 1 := by
  have hprod : (List.ofFn fun i : Fin (2 * n) => grassmannGen n i).prod =
      ExteriorAlgebra.ιMulti ℂ (2 * n) (grassmannBasis n) := by
    rw [ExteriorAlgebra.ιMulti_apply]
    simp [grassmannGen]
  rw [hprod, grassmannExteriorTopDet]
  have hmat : (Matrix.of (fun i j : Fin (2 * n) =>
      (grassmannBasis n).coord
        (Finset.orderEmbOfFin (Finset.univ : Finset (Fin (2 * n))) (by simp) j)
        (grassmannBasis n i)) : Matrix (Fin (2 * n)) (Fin (2 * n)) ℂ) = 1 := by
    ext i j
    simp [grassmannBasis, Module.Basis.coord_apply, Pi.basisFun_repr,
      grassmannOrderEmbOfFin_univ_apply, Matrix.one_apply, Pi.single_apply, eq_comm]
  rw [hmat, Matrix.det_one]

/-- 非满次数 `2n` 的生成元列表乘积顶系数为零（接口形式）。 -/
theorem grassmannTopCoeff_prod_list_eq_zero (n : ℕ) (l : List (Fin (2 * n)))
    (hl : grassmannListLen n l ≠ 2 * n) :
    grassmannTopEval n (grassmannListProd n l) = 0 := by
  simpa [grassmannListLen, grassmannListProd, grassmannTopEval]
    using grassmannTopCoeff_prod_list_eq_zero_raw n l hl

/-- 规范顶单项式 `θ₀θ₁⋯θ_{2n-1}` 的顶系数为 `1`（接口形式）。 -/
theorem grassmannTopCoeff_canonicalTop (n : ℕ) :
    grassmannTopEval n (grassmannCanonicalTopProduct n) = 1 := by
  simpa [grassmannCanonicalTopProduct, grassmannTopEval]
    using grassmannTopCoeff_canonicalTop_raw n

/-- 将 `Fin (2n)` 指标投影到其规范配对编号 `i / 2`。 -/
noncomputable def grassmannPairProjection (n : ℕ) (i : Fin (2 * n)) : Fin n :=
  ⟨i.val / 2, by omega⟩

lemma grassmannPairProjection_even (n : ℕ) (k : Fin n) :
    grassmannPairProjection n (grassmannPairEven n k) = k := by
  ext
  simp [grassmannPairProjection, grassmannPairEven]

lemma grassmannPairProjection_odd (n : ℕ) (k : Fin n) :
    grassmannPairProjection n (grassmannPairOdd n k) = k := by
  ext
  simp [grassmannPairProjection, grassmannPairOdd]
  omega

/-- 指标 `i` 所属的规范配对是否属于配对子集 `T`。 -/
abbrev grassmannPairSelected (n : ℕ) (T : Finset (Fin n)) (i : Fin (2 * n)) : Prop :=
  grassmannPairProjection n i ∈ T

/-- 将含 `if p i then θᵢ else 1` 的列表乘积化为筛选后的生成元乘积。 -/
lemma grassmann_list_prod_map_ite_gen (n : ℕ) (p : Fin (2 * n) → Bool)
    (l : List (Fin (2 * n))) :
    (l.map fun i => if p i then grassmannGen n i else 1).prod =
      ((l.filter p).map (grassmannGen n)).prod := by
  induction l with
  | nil => simp
  | cons a t ih =>
      by_cases h : p a = true
      · simp [h, ih]
      · have h' : p a = false := Bool.eq_false_iff.mpr h
        simp [h', ih]

/-- 配对子集 `T` 对应的规范配对生成元乘积。 -/
noncomputable def grassmannPairProductGen (n : ℕ) (T : Finset (Fin n)) :
    GrassmannAlgebra n :=
  (List.ofFn fun i : Fin (2 * n) =>
    if decide (grassmannPairSelected n T i) then grassmannGen n i else 1).prod

/-- `n` 对 Grassmann 变量的有限规范高斯权重（配对子集展开形式）。 -/
noncomputable def grassmannGaussianWeightGen (n : ℕ) : GrassmannAlgebra n :=
  ∑ T : Finset (Fin n), grassmannPairProductGen n T

/-- `n` 对 Grassmann 模型的高斯期望泛函 `ω(x) = topCoeff(G x)`。 -/
noncomputable def grassmannGaussianExpectationGen (n : ℕ) (x : GrassmannAlgebra n) : ℂ :=
  grassmannTopCoeff n (grassmannGaussianWeightGen n * x)

lemma grassmannPairProductGen_eq_filter (n : ℕ) (T : Finset (Fin n)) :
    grassmannPairProductGen n T =
      (((List.ofFn (id : Fin (2 * n) → Fin (2 * n))).filter
        (grassmannPairSelected n T)).map (grassmannGen n)).prod := by
  classical
  let p : Fin (2 * n) → Bool := fun i => decide (grassmannPairSelected n T i)
  change (List.ofFn fun i : Fin (2 * n) =>
    if p i then grassmannGen n i else 1).prod =
      (((List.ofFn (id : Fin (2 * n) → Fin (2 * n))).filter p).map
        (grassmannGen n)).prod
  have hmap : (List.ofFn fun i : Fin (2 * n) =>
      if p i then grassmannGen n i else 1) =
      (List.ofFn (id : Fin (2 * n) → Fin (2 * n))).map
        (fun i : Fin (2 * n) => if p i then grassmannGen n i else 1) := by
    rw [List.map_ofFn]
    simp
  rw [hmap, grassmann_list_prod_map_ite_gen n p (List.ofFn (id : Fin (2 * n) → Fin (2 * n)))]

lemma grassmannPairSelected_even_false (n : ℕ) (T : Finset (Fin n)) (k : Fin n)
    (hk : k ∉ T) : ¬ grassmannPairSelected n T (grassmannPairEven n k) := by
  simp [grassmannPairSelected, grassmannPairProjection_even, hk]

lemma grassmannPairProductGen_topCoeff_of_ne_univ (n : ℕ) (T : Finset (Fin n))
    (hT : T ≠ Finset.univ) : grassmannTopCoeff n (grassmannPairProductGen n T) = 0 := by
  classical
  have hmissing : ∃ k : Fin n, k ∉ T := by
    by_contra h
    push Not at h
    exact hT (Finset.eq_univ_of_forall h)
  obtain ⟨k, hk⟩ := hmissing
  let l := List.ofFn (id : Fin (2 * n) → Fin (2 * n))
  have hlen_l : l.length = 2 * n := by simp [l]
  have hi0mem : grassmannPairEven n k ∈ l := by simp [l]
  have hi0false : ¬ grassmannPairSelected n T (grassmannPairEven n k) :=
    grassmannPairSelected_even_false n T k hk
  let p : Fin (2 * n) → Bool := fun i => decide (grassmannPairSelected n T i)
  have hne : (l.filter p).length ≠ 2 * n := by
    intro hEq
    have hEq' : (l.filter p).length = l.length := by
      rw [hEq, hlen_l]
    have hall := (List.length_filter_eq_length_iff).mp hEq'
    exact hi0false (of_decide_eq_true (hall _ hi0mem))
  rw [grassmannPairProductGen_eq_filter]
  exact grassmannTopCoeff_prod_list_eq_zero_raw n _ hne

lemma grassmannPairProductGen_topCoeff_univ (n : ℕ) :
    grassmannTopCoeff n (grassmannPairProductGen n Finset.univ) = 1 := by
  classical
  let l := List.ofFn (id : Fin (2 * n) → Fin (2 * n))
  let p : Fin (2 * n) → Bool := fun i => decide (grassmannPairSelected n Finset.univ i)
  have hp : ∀ i, i ∈ l → p i = true := by
    intro i _
    simp [p, grassmannPairSelected]
  rw [grassmannPairProductGen_eq_filter]
  have hfilter : l.filter p = l := List.filter_eq_self.mpr hp
  rw [hfilter]
  have hmap : l.map (grassmannGen n) = List.ofFn fun i : Fin (2 * n) => grassmannGen n i := by
    simp [l, List.map_ofFn]
  rw [hmap]
  exact grassmannTopCoeff_canonicalTop_raw n

/-- 任意 `n` 对规范配对 Grassmann 高斯权重的归一化 `ω(1)=1`。 -/
theorem grassmannGaussian_normalization_general (n : ℕ) :
    grassmannGaussianExpectationGen n (1 : GrassmannAlgebra n) = 1 := by
  unfold grassmannGaussianExpectationGen grassmannGaussianWeightGen
  rw [mul_one, map_sum]
  rw [Finset.sum_eq_single Finset.univ]
  · exact grassmannPairProductGen_topCoeff_univ n
  · intro T _ hT
    exact grassmannPairProductGen_topCoeff_of_ne_univ n T hT
  · intro hnot
    exact absurd (Finset.mem_univ _) hnot

end GrassmannWickModel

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
  | "_i" => "\\_"
  | "_x" => "\\_"
  | "Seq" => "\\Sigma"
  | "ΦB" => "\\Phi_B"
  | "ΦA" => "\\Phi_A"
  | "τd" => "\\tau_d"
  | "τu1" => "\\tau_{u_1}"
  | "τu2" => "\\tau_{u_2}"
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
  | "LatticeChain.MatrixPropagator" => "\\MatrixPropagator"
  | "LatticeChain.timeBlock" => "\\timeBlock"
  | "LatticeChain.timeLocalDirac" => "\\timeLocalDirac"
  | "LatticeChain.TimeCoordinate" => "\\TimeCoordinate"
  | "LatticeChain.SpaceCoordinate" => "\\SpaceCoordinate"
  | "LatticeChain.LatticeInternal" => "\\LatticeInternal"
  | "LatticeChain.siteTimeSplit" => "\\siteTimeSplit"
  | "LatticeChain.latticeSliceEquiv" => "\\latticeSliceEquiv"
  | "LatticeChain.latticeTimeBlock" => "\\latticeTimeBlock"
  | "LatticeChain.schurComplementBlockInverse" => "\\schurBlockInv"
  | "Matrix.fromBlocks" => "\\fromBlocks"
  | "LatticeChain.propagatorTwoPointTrace" => "\\twoPointTrace"
  | "LatticeChain.effectiveMass" => "\\effMass"
  | "LatticeChain.spectralCorrelator" => "\\specCorr"
  | "LatticeChain.twoStateCorrelator" => "\\twoStateCorr"
  | "LatticeChain.quarkTwoPoint" => "\\quarkTwoPoint"
  | "LatticeChain.wilsonLoopTwoPoint" => "\\wilsonTwoPoint"
  | "LatticeChain.StateIndex" => "\\StateIndex"
  | "LatticeChain.realExpC" => "\\realExpC"
  | "LatticeChain.spectralEvolution" => "\\spectralEvolution"
  | "LatticeChain.twoPointMatrix" => "\\twoPointMatrix"
  | "LatticeChain.threePointMatrix" => "\\threePointMatrix"
  | "LatticeChain.twoStateEnergy" => "\\twoStateEnergy"
  | "LatticeChain.sourceOperator" => "\\sourceOperator"
  | "LatticeChain.transitionOperator" => "\\transitionOperator"
  | "LatticeChain.twoPointTwoStateComplex" => "\\twoPointTwoStateComplex"
  | "LatticeChain.threePointTwoStateComplex" => "\\threePointTwoStateComplex"
  | "LatticeChain.SpinMatrix" => "\\SpinMatrix"
  | "LatticeChain.drGamma" => "\\drGamma"
  | "LatticeChain.drGamma1" => "\\drGammaOne"
  | "LatticeChain.drGamma2" => "\\drGammaTwo"
  | "LatticeChain.drGamma3" => "\\drGammaThree"
  | "LatticeChain.drGamma4" => "\\drGammaFour"
  | "LatticeChain.drGamma5" => "\\drGammaFive"
  | "LatticeChain.drGamma5Diag" => "\\drGammaFiveDiag"
  | "LatticeChain.drParityProjector" => "\\drParityProjector"
  | "LatticeChain.drLeftChiralityProjector" => "\\drLeftChiralityProjector"
  | "LatticeChain.drRightChiralityProjector" => "\\drRightChiralityProjector"
  | "LatticeChain.drChargeConj" => "\\drChargeConj"
  | "LatticeChain.drDiquarkSpin" => "\\drDiquarkSpin"
  | "LatticeChain.QuarkSpinColor" => "\\QuarkSpinColor"
  | "LatticeChain.threeQuarkSpinColorContract" => "\\threeQuarkSpinColorContract"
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
  | "LatticeChain.sequentialPropagator" => "\\seqProp"
  | "LatticeChain.distillationPerambulator" => "\\distPeramb"
  | "LatticeChain.generalizedPerambulator" => "\\genPeramb"
  | "LatticeChain.baryonThreePointDistillation" => "\\baryonThreePoint"
  | "LatticeChain.baryonTwoPointDirect" => "\\baryonTwoPointDirect"
  | "LatticeChain.baryonTwoPointExchange" => "\\baryonTwoPointExchange"
  | "LatticeChain.baryonTwoPointWick" => "\\baryonTwoPointWick"
  | "LatticeChain.epsilonColor" => "\\epsilonColor"
  | "LatticeChain.epsilonTransform" => "\\epsilonTransform"
  | "LatticeChain.threeQuarkColorContract" => "\\threeQuarkColorContract"
  | "LatticeChain.positiveParityProjector" => "\\positiveParityProjector"
  | "LatticeChain.leftChiralityProjector" => "\\leftChiralityProjector"
  | "LatticeChain.rightChiralityProjector" => "\\rightChiralityProjector"
  | "LatticeChain.GrassmannVector" => "\\GrassmannVector"
  | "LatticeChain.GrassmannAlgebra" => "\\GrassmannAlgebra"
  | "LatticeChain.grassmannTopCoeff" => "\\grassmannTopCoeff"
  | "LatticeChain.grassmannGen" => "\\grassmannGen"
  | "LatticeChain.grassmannPair0" => "\\grassmannPairZero"
  | "LatticeChain.grassmannPair1" => "\\grassmannPairOne"
  | "LatticeChain.grassmannWeight" => "\\grassmannWeight"
  | "LatticeChain.grassmannExpectation" => "\\grassmannExpectation"
  | "LatticeChain.grassmannCovariance" => "\\grassmannCovariance"
  | "LatticeChain.grassmannGaussianExpectationGen" => "\\grassmannExpectationGen"
  | "LatticeChain.grassmannGaussianWeightGen" => "\\grassmannWeightGen"
  | "LatticeChain.grassmannPairProductGen" => "\\grassmannPairProduct"
  | "LatticeChain.grassmannTopEval" => "\\grassmannTopEval"
  | "LatticeChain.grassmannIota" => "\\grassmannIota"
  | "LatticeChain.grassmannIotaMulti" => "\\grassmannIotaMulti"
  | "LatticeChain.grassmannMatrixOf" => "\\grassmannMatrixOf"
  | "LatticeChain.grassmannListProd" => "\\grassmannListProd"
  | "LatticeChain.grassmannCanonicalTopProduct" => "\\grassmannCanonicalTopProduct"
  | "LatticeChain.grassmannListLen" => "\\grassmannListLen"
  | "ExteriorAlgebra.ιMulti" => "\\gIotaMulti"
  | "ExteriorAlgebra.ι" => "\\gIota"
  | "Matrix.of" => "\\operatorname{Matrix.of}"
  | "LatticeChain.finiteEnsembleMean" => "\\ensMean"
  | "LatticeChain.finiteEnsembleCovariance" => "\\ensCov"
  | "LatticeChain.finiteHaarAverage" => "\\haarAvg"
  | "LatticeChain.finiteGroupHaarAverage" => "\\haarAvg"
  | "LatticeChain.linearContinuumExtrapolation" => "\\continuumExtrap"
  | "LatticeChain.renormalizedMatrixElement" => "\\renormME"
  | "Matrix.trace" => "\\tr"
  | "Matrix.det" => "\\det"
  | "Int" => "\\mathbb{Z}"
  | "Finset.univ" => "\\mathrm{univ}"
  | "Real.exp" => "\\exp"
  | "Real.log" => "\\log"
  | "Real.sqrt" => "\\sqrt"
  | "Real.pi" => "\\pi"
  | "Real.arctan" => "\\arctan"
  | "Filter.atTop" => "+\\infty"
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
      | "LatticeChain.MatrixPropagator" =>
          if args.size >= 1 then
            "\\MatrixPropagator(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\MatrixPropagator"
      | "LatticeChain.timeBlock" =>
          if args.size >= 3 then
            "\\timeBlock(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else "\\timeBlock"
      | "LatticeChain.timeLocalDirac" =>
          if args.size >= 1 then
            "\\timeLocalDirac(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\timeLocalDirac"
      | "LatticeChain.latticeTimeBlock" =>
          if args.size >= 3 then
            "\\latticeTimeBlock(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else "\\latticeTimeBlock"
      | "LatticeChain.schurComplementBlockInverse" =>
          if args.size >= 6 then
            "\\schurBlockInv(" ++ exprToLatex locals (arg 6) ++ ","
              ++ exprToLatex locals (arg 5) ++ "," ++ exprToLatex locals (arg 4)
              ++ "," ++ exprToLatex locals (arg 3) ++ ")"
          else "\\schurBlockInv"
      | "Matrix.fromBlocks" =>
          if args.size >= 4 then
            "\\fromBlocks(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else "\\fromBlocks"
      | "LatticeChain.threeQuarkSpinColorContract" =>
          if args.size >= 4 then
            "\\threeQuarkSpinColorContract(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else "\\threeQuarkSpinColorContract"
      | "Matrix.transpose" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ")^{\\mathsf{T}}"
          else "\\mathsf{T}"
      | "Invertible" =>
          if args.size >= 1 then
            "\\operatorname{Invertible}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\operatorname{Invertible}"
      | "ite" =>
          if args.size >= 4 then
            "\\operatorname{if}\\;" ++ exprToLatex locals (arg 4)
              ++ "\\;\\operatorname{then}\\;" ++ exprToLatex locals (arg 2)
              ++ "\\;\\operatorname{else}\\;" ++ exprToLatex locals (arg 1)
          else "\\operatorname{ite}"
      | "ExteriorAlgebra.ιMulti" =>
          if args.size >= 1 then
            "\\gIotaMulti(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\gIotaMulti"
      | "ExteriorAlgebra.ι" =>
          if args.size >= 1 then
            "\\gIota(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\gIota"
      | "LatticeChain.grassmannMatrixOf" =>
          if args.size >= 1 then
            "\\grassmannMatrixOf(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\grassmannMatrixOf"
      | "Ne" =>
          if args.size >= 2 then
            exprToLatex locals (arg 2) ++ " \\ne " ++ exprToLatex locals (arg 1)
          else "\\ne"
      | "LatticeChain.Propagator.S" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ").\\mathrm{S}"
          else latexConstName n
      | "LatticeChain.MatrixPropagator.S" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ").\\mathrm{S}"
          else "\\mathrm{S}"
      | "Invertible.invOf" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ ")^{-1}"
          else "\\operatorname{invOf}"
      | "And" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ ") \\land ("
              ++ exprToLatex locals (arg 1) ++ ")"
          else "\\land"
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
      | "LatticeChain.sequentialPropagator" =>
          if args.size >= 2 then
            "\\seqProp(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.distillationPerambulator" =>
          if args.size >= 3 then
            "\\distPeramb(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.generalizedPerambulator" =>
          if args.size >= 5 then
            "\\genPeramb(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.baryonThreePointDistillation" =>
          if args.size >= 5 then
            "\\baryonThreePoint(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.baryonTwoPointDirect" =>
          if args.size >= 5 then
            "\\baryonTwoPointDirect(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.baryonTwoPointExchange" =>
          if args.size >= 5 then
            "\\baryonTwoPointExchange(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.baryonTwoPointWick" =>
          if args.size >= 5 then
            "\\baryonTwoPointWick(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.epsilonColor" =>
          if args.size >= 3 then
            "\\epsilonColor(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.finiteEnsembleMean" =>
          if args.size >= 1 then
            "\\ensMean(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.finiteEnsembleCovariance" =>
          if args.size >= 2 then
            "\\ensCov(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.finiteHaarAverage" =>
          if args.size >= 1 then
            "\\haarAvg(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.finiteGroupHaarAverage" =>
          if args.size >= 1 then
            "\\haarAvg(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.linearContinuumExtrapolation" =>
          if args.size >= 3 then
            "\\continuumExtrap(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.renormalizedMatrixElement" =>
          if args.size >= 2 then
            "\\renormME(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.epsilonTransform" =>
          if args.size >= 4 then
            "\\epsilonTransform(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threeQuarkColorContract" =>
          if args.size >= 3 then
            "\\threeQuarkColorContract(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.positiveParityProjector" =>
          if args.size >= 1 then
            "\\positiveParityProjector(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.leftChiralityProjector" =>
          if args.size >= 1 then
            "\\leftChiralityProjector(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.rightChiralityProjector" =>
          if args.size >= 1 then
            "\\rightChiralityProjector(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "intervalIntegral" =>
          if args.size >= 4 then
            let a := exprToLatex locals (arg 3)
            let b := exprToLatex locals (arg 2)
            match arg 4 with
            | .lam n _ body _ =>
                let nS := latexVar n
                "\\int_{" ++ a ++ "}^{" ++ b ++ "} "
                  ++ exprToLatex (nS :: locals) body
            | f => "\\int_{" ++ a ++ "}^{" ++ b ++ "} " ++ exprToLatex locals f
          else latexConstName n
      | "Filter.atTop" => "+\\infty"
      | "LatticeChain.StateIndex" =>
          if args.size >= 1 then
            "\\StateIndex(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\StateIndex"
      | "LatticeChain.realExpC" =>
          if args.size >= 1 then
            "\\realExpC(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\realExpC"
      | "LatticeChain.spectralEvolution" =>
          if args.size >= 3 then
            "\\spectralEvolution(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoPointMatrix" =>
          if args.size >= 4 then
            "\\twoPointMatrix(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointMatrix" =>
          if args.size >= 7 then
            "\\threePointMatrix(" ++ exprToLatex locals (arg 7) ++ ","
              ++ exprToLatex locals (arg 6) ++ "," ++ exprToLatex locals (arg 5)
              ++ "," ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoStateEnergy" =>
          if args.size >= 2 then
            "\\twoStateEnergy(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.sourceOperator" =>
          if args.size >= 2 then
            "\\sourceOperator(" ++ exprToLatex locals (arg 2) ++ ","
              ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.transitionOperator" =>
          if args.size >= 4 then
            "\\transitionOperator(" ++ exprToLatex locals (arg 4) ++ ","
              ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.twoPointTwoStateComplex" =>
          if args.size >= 5 then
            "\\twoPointTwoStateComplex(" ++ exprToLatex locals (arg 5) ++ ","
              ++ exprToLatex locals (arg 4) ++ "," ++ exprToLatex locals (arg 3)
              ++ "," ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "LatticeChain.threePointTwoStateComplex" =>
          if args.size >= 10 then
            "\\threePointTwoStateComplex(" ++ exprToLatex locals (arg 10) ++ ","
              ++ exprToLatex locals (arg 9) ++ "," ++ exprToLatex locals (arg 8)
              ++ "," ++ exprToLatex locals (arg 7) ++ "," ++ exprToLatex locals (arg 6)
              ++ "," ++ exprToLatex locals (arg 5) ++ "," ++ exprToLatex locals (arg 4)
              ++ "," ++ exprToLatex locals (arg 3) ++ "," ++ exprToLatex locals (arg 2)
              ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "Star.star" =>
          if args.size >= 1 then
            "\\overline{" ++ exprToLatex locals (arg 1) ++ "}"
          else "\\overline{\\cdot}"
      | "Complex.ofReal" =>
          if args.size >= 1 then
            "\\operatorname{ofReal}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\operatorname{ofReal}"
      | "Nonempty" =>
          if args.size >= 1 then
            "\\operatorname{Nonempty}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\operatorname{Nonempty}"
      | "Iff" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ " \\leftrightarrow "
              ++ exprToLatex locals (arg 1) ++ ")"
          else "\\leftrightarrow"
      | "Option.none" => "\\mathrm{none}"
      | "Option.some" =>
          if args.size >= 1 then
            "\\mathrm{some}(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\mathrm{some}"
      | "Int.cast" =>
          if args.size >= 1 then
            let x := arg 1
            match x.getAppFn with
            | .const nm _ =>
                let ns := nm.toString
                if ns == "HAdd.hAdd" || ns == "HSub.hSub" then
                  "(" ++ exprToLatex locals x ++ ")"
                else exprToLatex locals x
            | _ => exprToLatex locals x
          else "\\mathrm{Int.cast}"
      | "Nat.cast" =>
          if args.size >= 1 then
            let x := arg 1
            match x.getAppFn with
            | .const nm _ =>
                let ns := nm.toString
                if ns == "HAdd.hAdd" || ns == "HSub.hSub" then
                  "(" ++ exprToLatex locals x ++ ")"
                else exprToLatex locals x
            | _ => exprToLatex locals x
          else "\\mathrm{Nat.cast}"
      | "Matrix.det" =>
          if args.size >= 1 then
            "\\det(" ++ exprToLatex locals (arg 1) ++ ")"
          else "\\det"
      | "abs" =>
          if args.size >= 1 then
            "\\left|" ++ exprToLatex locals (arg 1) ++ "\\right|"
          else "|\\cdot|"
      | "Abs.abs" =>
          if args.size >= 1 then
            "\\left|" ++ exprToLatex locals (arg 1) ++ "\\right|"
          else "|\\cdot|"
      | "Inv.inv" =>
          if args.size >= 1 then
            "(" ++ exprToLatex locals (arg 1) ++ ")^{-1}"
          else "^{-1}"
      | "Finset.univ" => "\\mathrm{univ}"
      | "Finset.sum" =>
          if args.size >= 2 then
            let set := exprToLatex locals (arg 2)
            match arg 1 with
            | .lam n ty body _ =>
                let nS := latexVar n
                if set == "\\mathrm{univ}" then
                  "\\sum_{" ++ nS ++ " : " ++ exprToLatex locals ty ++ "} "
                    ++ exprToLatex (nS :: locals) body
                else
                  "\\sum_{" ++ nS ++ " \\in " ++ set ++ "} "
                    ++ exprToLatex (nS :: locals) body
            | body => "\\sum_{x \\in " ++ set ++ "} " ++ exprToLatex locals body
          else latexConstName n
      | "HPow.hPow" =>
          if args.size >= 2 then
            "(" ++ exprToLatex locals (arg 2) ++ ")^{" ++ exprToLatex locals (arg 1) ++ "}"
          else "^"
      | "Filter.Tendsto" =>
          if args.size >= 3 then
            "\\operatorname{Tendsto}(" ++ exprToLatex locals (arg 3) ++ ","
              ++ exprToLatex locals (arg 2) ++ "," ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "nhds" =>
          if args.size >= 1 then
            "\\operatorname{nhds}(" ++ exprToLatex locals (arg 1) ++ ")"
          else latexConstName n
      | "ZMod" =>
          if args.size >= 1 then
            "\\mathbb{Z}/" ++ exprToLatex locals (arg 1) ++ "\\mathbb{Z}"
          else "\\mathbb{Z}/n\\mathbb{Z}"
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
          if args.size >= 2 then
            let wrap (x : Expr) : String :=
              match x.getAppFn with
              | .const nm _ =>
                  let ns := nm.toString
                  if ns == "HAdd.hAdd" || ns == "HSub.hSub" then
                    "(" ++ exprToLatex locals x ++ ")"
                  else exprToLatex locals x
              | _ => exprToLatex locals x
            wrap (arg 2) ++ " \\cdot " ++ wrap (arg 1)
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
      | "MeasureTheory.integral" =>
          if args.size >= 2 then
            match arg 1 with
            | .lam n ty body _ =>
                let nS := latexVar n
                "\\int_{" ++ nS ++ " : " ++ exprToLatex locals ty ++ "} "
                  ++ exprToLatex (nS :: locals) body
            | body => "\\int " ++ exprToLatex locals body
          else latexConstName n
      | "Real.sqrt" =>
          if args.size >= 1 then "\\sqrt{" ++ exprToLatex locals (arg 1) ++ "}"
          else "\\sqrt"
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
              | .instImplicit => "[" ++ tyS ++ "]"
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
            | "LatticeChain.MatrixPropagator", 0 => "S"
            | _, i => "proj" ++ toString i
          "(" ++ exprToLatex locals base ++ ").\\mathrm{" ++ field ++ "}"
      | .sort _ => "\\mathrm{Type}"
      | _ => "\\text{?}"
end

end LatticeLatex

open LatticeLatex in
elab "#latex_export" : command => do
  let env ← getEnv
  let fileName ← getFileName
  let displayName := (fileName.splitOn "/").getLast?.getD fileName
  let outPath := fileName.replace ".lean" ".tex"
  let sections : List (String × List Name) :=
    [ ("Configuration to field strength",
       [`pathProd_gauge, `closedPath_trace_gauge_invariant, `plaquette_gauge,
        `cloverTerm_gauge, `fieldStrength_gauge, `fieldStrength_antisymm,
        `fieldStrength_trace_gauge_invariant, `wilsonLoop_trace_gauge_invariant]),
      ("Configuration to propagator and spacetime block slicing",
       [`propagator_unique, `propagator_solves_dirac_equation,
        `propagator_gamma5_hermiticity, `propagatorTwoPointTrace_unique,
        `propagator_det_ne_zero, `propagator_nonempty_iff_det_ne_zero,
        `propagator_eq_nonsing_inv,
        `timeBlock_mul, `timeBlockPropagator_left, `timeBlockPropagator_right,
        `timeBlock_timeLocalDirac, `timeLocalPropagator_blocks_eq,
        `timeLocalDirac_propagator, `latticeTimeBlock_mul,
        `schurComplementBlockInverse_inverse]),
      ("Finite-dimensional spectral model and two-point effective mass",
       [`realExpC_add, `twoPointMatrix_eq_spectral, `threePointMatrix_eq_spectral,
        `twoPointMatrix_twoState, `threePointMatrix_twoState,
        `twoPointTwoState_eq_matrix, `threePointTwoState_eq_matrix,
        `effectiveMass_const_mul, `effectiveMass_spectral,
        `effectiveMass_twoState_ground, `quarkTwoPoint_effectiveMass,
        `wilsonLoop_effectiveMass]),
      ("Three-point functions, connected and disconnected diagrams, and bare matrix elements",
       [`disconnectedThreePoint_zero_of_loop_zero, `bareMatrixElement_scale,
        `bareMatrixElement_factorized, `bareMatrixElement_spectral_single,
        `bareMatrixElement_twoState_ground]),
      ("Sequential source, baryon/nucleon three-point, and finite color antisymmetry",
       [`sequentialPropagator_left_dirac, `sequentialPropagator_right_dirac,
        `sequentialPropagator_unique, `connectedThreePoint_eq_sequential,
        `baryonThreePointDistillation_cyclic, `baryonTwoPointWick_antisymm,
        `epsilonColor_antisymm, `epsilonColor_cyclic, `epsilonColor_sum_sq,
        `epsilonTransform_eq_det, `threeQuarkColorContract_swap12,
        `threeQuarkColorContract_zero_of_equal,
        `positiveParityProjector_idempotent, `chiralityProjector_add,
        `leftChiralityProjector_idempotent, `rightChiralityProjector_idempotent,
        `chiralityProjector_orthogonal, `drGamma_sq, `drGamma_anticommute,
        `drGamma_hermitian, `drGamma5_eq_diag, `drGamma5_sq, `drGamma5_hermitian,
        `drGamma5_anticommute, `drParityProjector_idempotent,
        `drParityProjector_trace, `drChiralityProjector_add,
        `drLeftChiralityProjector_idempotent, `drRightChiralityProjector_idempotent,
        `drChiralityProjector_orthogonal, `drChiralityProjector_traces,
        `drChargeConj_transpose, `drChargeConj_sq,
        `drChargeConj_gamma_transpose, `drDiquarkSpin_transpose,
        `drDiquarkSpin_sq, `threeQuarkSpinColorContract_swap_of_skew,
        `threeQuarkSpinColorContract_swap_of_symm,
        `threeQuarkSpinColorContract_zero_of_equal_of_symm,
        `threeQuarkSpinColorContract_diquark_swap12]),
      ("Finite ensemble, finite-group Haar average, continuum extrapolation, Gaussian integral, tadpole loop, Feynman parameter identity, and renormalized matrix elements",
       [`finiteEnsembleMean_const, `finiteEnsembleMean_add, `finiteEnsembleMean_sub,
        `finiteEnsembleCovariance_eq, `finiteHaarAverage_shift,
        `finiteHaarAverage_const, `finiteGroupHaarAverage_left_mul,
        `finiteGroupHaarAverage_right_mul, `finiteGroupHaarAverage_const,
        `linearContinuumExtrapolation_tendsto,
        `renormalizedMatrixElement_from_ratio,
        `gaussianIntegral_one_dimensional, `oneLoopTadpole1D,
        `oneLoopTadpoleFiniteCutoff, `oneLoopTadpoleFiniteCutoff_tendsto,
        `feynmanParameterIdentity]),
      ("Finite-dimensional Grassmann/exterior algebra and four-variable Gaussian Wick model",
       [`grassmannGen_anticommute, `grassmannGen_sq_zero,
        `grassmannTopCoeff_prod_list_eq_zero, `grassmannTopCoeff_canonicalTop,
        `grassmannTopCoeff4_det, `grassmannGaussian_normalization,
        `grassmannWick_one_point, `grassmannWick_two_point,
        `grassmannWick_three_point, `grassmannWick_four_point,
        `grassmannGaussian_normalization_general]) ]
  let mut body := ""
  for (sectionTitle, names) in sections do
    body := body ++ "\\section*{" ++ sectionTitle ++ "}\n"
    for name in names do
      let some ci := env.find? (`LatticeChain ++ name)
        | throwError "declaration LatticeChain.{name} not found"
      let statement := exprToLatex [] ci.type
      let axioms ← liftCoreM (Lean.collectAxioms (`LatticeChain ++ name))
      let axiomText := String.intercalate ", " (axioms.toList.map Name.toString)
      let axiomDisplay :=
        if axiomText.isEmpty then "\\text{(none)}"
        else "\\texttt{" ++ axiomText.replace "_" "\\_" ++ "}"
      body := body
        ++ "\\begin{theorem}[\\texttt{" ++ name.toString.replace "_" "\\_" ++ "}]\n"
        ++ "\\[\n  " ++ statement ++ "\n\\]\n"
        ++ "\\end{theorem}\n"
        ++ "\\noindent \\zh{公理审计（}Lean \\texttt{collectAxioms}\\zh{）：}"
        ++ axiomDisplay ++ " \\zh{。}\n\n"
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
    ++ "\\newcommand{\\MatrixPropagator}{\\mathsf{MatProp}}\n"
    ++ "\\newcommand{\\timeBlock}{\\operatorname{blk}}\n"
    ++ "\\newcommand{\\timeLocalDirac}{\\operatorname{Dirac}_{\\mathrm{loc}}}\n"
    ++ "\\newcommand{\\TimeCoordinate}{\\mathrm{Time}}\n"
    ++ "\\newcommand{\\SpaceCoordinate}{\\mathrm{Space}}\n"
    ++ "\\newcommand{\\LatticeInternal}{\\mathrm{Internal}}\n"
    ++ "\\newcommand{\\siteTimeSplit}{\\operatorname{split}}\n"
    ++ "\\newcommand{\\latticeSliceEquiv}{\\operatorname{slice}}\n"
    ++ "\\newcommand{\\latticeTimeBlock}{\\operatorname{blk}_{\\mathrm{lat}}}\n"
    ++ "\\newcommand{\\schurBlockInv}{\\operatorname{SchurInv}}\n"
    ++ "\\newcommand{\\fromBlocks}{\\operatorname{fromBlocks}}\n"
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
    ++ "\\newcommand{\\seqProp}{\\operatorname{Seq}}\n"
    ++ "\\newcommand{\\distPeramb}{\\tau}\n"
    ++ "\\newcommand{\\genPeramb}{\\mathcal{J}}\n"
    ++ "\\newcommand{\\baryonThreePoint}{C^{(3)}_{\\mathrm{baryon}}}\n"
    ++ "\\newcommand{\\baryonTwoPointDirect}{C^{(2),\\mathrm{dir}}_{\\mathrm{baryon}}}\n"
    ++ "\\newcommand{\\baryonTwoPointExchange}{C^{(2),\\mathrm{ex}}_{\\mathrm{baryon}}}\n"
    ++ "\\newcommand{\\baryonTwoPointWick}{C^{(2)}_{\\mathrm{baryon}}}\n"
    ++ "\\newcommand{\\epsilonColor}{\\varepsilon}\n"
    ++ "\\newcommand{\\epsilonTransform}{\\operatorname{T}_{\\varepsilon}}\n"
    ++ "\\newcommand{\\threeQuarkColorContract}{\\operatorname{B}_{\\varepsilon}}\n"
    ++ "\\newcommand{\\positiveParityProjector}{P_{+}}\n"
    ++ "\\newcommand{\\leftChiralityProjector}{P_L}\n"
    ++ "\\newcommand{\\rightChiralityProjector}{P_R}\n"
    ++ "\\newcommand{\\ensMean}{\\operatorname{E}}\n"
    ++ "\\newcommand{\\ensCov}{\\operatorname{Cov}}\n"
    ++ "\\newcommand{\\haarAvg}{\\operatorname{Haar}}\n"
    ++ "\\newcommand{\\continuumExtrap}{\\operatorname{Cont}}\n"
    ++ "\\newcommand{\\renormME}{M^{R}}\n"
    ++ "\\newcommand{\\StateIndex}{\\mathrm{State}}\n"
    ++ "\\newcommand{\\realExpC}{\\operatorname{ReExp}}\n"
    ++ "\\newcommand{\\spectralEvolution}{\\mathcal{U}}\n"
    ++ "\\newcommand{\\twoPointMatrix}{C^{(2)}_{\\mathrm{mat}}}\n"
    ++ "\\newcommand{\\threePointMatrix}{C^{(3)}_{\\mathrm{mat}}}\n"
    ++ "\\newcommand{\\twoStateEnergy}{E^{\\mathrm{2st}}}\n"
    ++ "\\newcommand{\\sourceOperator}{\\mathcal{O}_{\\mathrm{op}}}\n"
    ++ "\\newcommand{\\transitionOperator}{\\mathcal{J}_{\\mathrm{op}}}\n"
    ++ "\\newcommand{\\twoPointTwoStateComplex}{C^{(2),\\mathbb{C}}_{2\\mathrm{st}}}\n"
    ++ "\\newcommand{\\threePointTwoStateComplex}{C^{(3),\\mathbb{C}}_{2\\mathrm{st}}}\n"
    ++ "\\newcommand{\\SpinMatrix}{\\mathrm{Mat}_{4}(\\mathbb{C})}\n"
    ++ "\\newcommand{\\drGamma}{\\gamma}\n"
    ++ "\\newcommand{\\drGammaOne}{\\gamma_1}\n"
    ++ "\\newcommand{\\drGammaTwo}{\\gamma_2}\n"
    ++ "\\newcommand{\\drGammaThree}{\\gamma_3}\n"
    ++ "\\newcommand{\\drGammaFour}{\\gamma_4}\n"
    ++ "\\newcommand{\\drGammaFive}{\\gamma_5}\n"
    ++ "\\newcommand{\\drGammaFiveDiag}{\\gamma_5^{\\mathrm{diag}}}\n"
    ++ "\\newcommand{\\drParityProjector}{P_{+}^{(4)}}\n"
    ++ "\\newcommand{\\drLeftChiralityProjector}{P_L^{(4)}}\n"
    ++ "\\newcommand{\\drRightChiralityProjector}{P_R^{(4)}}\n"
    ++ "\\newcommand{\\drChargeConj}{C}\n"
    ++ "\\newcommand{\\drDiquarkSpin}{C\\gamma_5}\n"
    ++ "\\newcommand{\\QuarkSpinColor}{\\mathrm{QuarkSpinColor}}\n"
    ++ "\\newcommand{\\threeQuarkSpinColorContract}{\\operatorname{B}_{sc}}\n"
    ++ "\\newcommand{\\GrassmannVector}{\\mathrm{GrassmannVector}}\n"
    ++ "\\newcommand{\\GrassmannAlgebra}{\\Lambda}\n"
    ++ "\\newcommand{\\grassmannTopCoeff}{\\operatorname{top}}\n"
    ++ "\\newcommand{\\grassmannGen}{\\theta}\n"
    ++ "\\newcommand{\\grassmannPairZero}{\\theta_0\\theta_1}\n"
    ++ "\\newcommand{\\grassmannPairOne}{\\theta_2\\theta_3}\n"
    ++ "\\newcommand{\\grassmannWeight}{G}\n"
    ++ "\\newcommand{\\grassmannExpectation}{\\omega}\n"
    ++ "\\newcommand{\\grassmannCovariance}{C}\n"
    ++ "\\newcommand{\\grassmannTopEval}{\\operatorname{top}}\n"
    ++ "\\newcommand{\\grassmannIota}{\\iota}\n"
    ++ "\\newcommand{\\grassmannIotaMulti}{\\bigwedge}\n"
    ++ "\\newcommand{\\grassmannMatrixOf}{\\operatorname{mat}}\n"
    ++ "\\newcommand{\\grassmannListProd}{\\operatorname{Prod}}\n"
    ++ "\\newcommand{\\grassmannCanonicalTopProduct}{\\Theta_{\\mathrm{top}}}\n"
    ++ "\\newcommand{\\grassmannListLen}{\\operatorname{len}}\n"
    ++ "\\newcommand{\\grassmannExpectationGen}{\\omega_n}\n"
    ++ "\\newcommand{\\grassmannWeightGen}{G_n}\n"
    ++ "\\newcommand{\\grassmannPairProduct}{\\operatorname{PairProd}}\n"
    ++ "\\newcommand{\\gIota}{\\iota}\n"
    ++ "\\newcommand{\\gIotaMulti}{\\bigwedge}\n"
    ++ "\\newcommand{\\tr}{\\operatorname{tr}}\n"
    ++ "\\title{Lattice QCD Derivation Chain: Lean 4 Formalization}\n"
    ++ "\\date{Generated by Lean from \\texttt{" ++ displayName.replace "_" "\\_" ++ "}}\n"
    ++ "\\begin{document}\n\\maketitle\n"
    ++ "\\noindent \\zh{本文件由} Lean \\zh{文件} \\texttt{" ++ displayName.replace "_" "\\_" ++ "} "
    ++ "\\zh{中的} \\texttt{\\#latex\\_export} \\zh{命令自动导出；所有定理陈述与公理审计均直接取自} Lean \\zh{环境。}\n\n"
    ++ "\\noindent \\zh{文献依据：格点} QCD \\zh{场强张量、传播子、} Wilson \\zh{线与关联函数文档，以及} PyQCD Smear/OPE \\zh{实现；来源路径见} MyQCD \\zh{的} \\texttt{myqcd.formalization} \\zh{模块。}\n\n"
    ++ body
    ++ "\\end{document}\n"
  IO.FS.writeFile outPath doc
  IO.println s!"LaTeX written to {outPath}"

#latex_export
