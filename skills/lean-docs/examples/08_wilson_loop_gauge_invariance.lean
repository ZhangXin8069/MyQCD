import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Complex.Basic

open Matrix
open scoped Matrix

/-- SU(3) 格点规范链接矩阵（此处用任意 3×3 复矩阵表示，逆由 `ginv` 显式给出）。 -/
abbrev LinkMatrix := Matrix (Fin 3) (Fin 3) ℂ

/-- 一个带双侧逆矩阵的规范变换顶点；对应文献中 `Ω(n)` 与 `Ω†(n)`。 -/
structure GaugeVertex where
  g : LinkMatrix
  ginv : LinkMatrix
  left_inv : ginv * g = 1
  right_inv : g * ginv = 1

/-- 沿路径的链接乘积 `P[U]`（按给定顺序相乘）。 -/
def productLinks : List (LinkMatrix × GaugeVertex) → LinkMatrix
  | [] => 1
  | (U, _) :: rest => U * productLinks rest

/-- 按链接源/终点顶点的规范变换 `U_i ↦ g_i U_i g_{i+1}^{-1}` 变换整条路径。 -/
def transformLinks (cur : GaugeVertex) :
    List (LinkMatrix × GaugeVertex) → List (LinkMatrix × GaugeVertex)
  | [] => []
  | (U, next) :: rest =>
      (cur.g * U * next.ginv, next) :: transformLinks next rest

/-- 路径最后一个顶点；空路径回到起点。 -/
def lastVertex (cur : GaugeVertex) :
    List (LinkMatrix × GaugeVertex) → GaugeVertex
  | [] => cur
  | (_, next) :: rest => lastVertex next rest

/-- 开路径的一般端点公式：`P[U] ↦ Ω(start) P[U] Ω(end)^{-1}`。 -/
theorem product_transform (cur : GaugeVertex)
    (steps : List (LinkMatrix × GaugeVertex)) :
    productLinks (transformLinks cur steps) =
      cur.g * productLinks steps * (lastVertex cur steps).ginv := by
  induction steps generalizing cur with
  | nil =>
      simp [productLinks, transformLinks, lastVertex, cur.right_inv]
  | cons step rest ih =>
      obtain ⟨U, next⟩ := step
      simp only [transformLinks, productLinks, lastVertex]
      rw [ih next]
      simp only [Matrix.mul_assoc]
      rw [← Matrix.mul_assoc next.ginv next.g
        (productLinks rest * (lastVertex next rest).ginv)]
      rw [next.left_inv, one_mul]

/-- 闭合 Wilson 圈的迹在局域规范变换下不变（Wilson 线文档方程 `eq:link_gauge_trans`–`eq:path_product_gauge`）。 -/
theorem wilson_loop_trace_invariant (start : GaugeVertex)
    (steps : List (LinkMatrix × GaugeVertex))
    (hclosed : lastVertex start steps = start) :
    (productLinks (transformLinks start steps)).trace =
      (productLinks steps).trace := by
  have h := product_transform start steps
  rw [hclosed] at h
  rw [h]
  calc
    (start.g * productLinks steps * start.ginv).trace
        = (start.ginv * (start.g * productLinks steps)).trace := by
          rw [Matrix.trace_mul_comm (start.g * productLinks steps) start.ginv]
    _ = ((start.ginv * start.g) * productLinks steps).trace := by
          rw [← Matrix.mul_assoc]
    _ = (1 * productLinks steps).trace := by rw [start.left_inv]
    _ = (productLinks steps).trace := by rw [one_mul]

-- 具体示例：4 条链接组成的闭合矩形/plaquette 回路
theorem four_link_wilson_loop_trace_invariant
    (a b c d : GaugeVertex) (U0 U1 U2 U3 : LinkMatrix) :
    (productLinks (transformLinks a [(U0, b), (U1, c), (U2, d), (U3, a)])).trace
      = (U0 * U1 * U2 * U3).trace := by
  simpa [productLinks, Matrix.mul_assoc] using
    wilson_loop_trace_invariant a [(U0, b), (U1, c), (U2, d), (U3, a)] rfl

#check wilson_loop_trace_invariant
#print axioms wilson_loop_trace_invariant

/-! ## Lean 内部 LaTeX 导出（与定理陈述同步）

运行本文件会通过 `#latex_export` 在相邻路径生成
`08_wilson_loop_gauge_invariance.tex`；定理陈述与公理审计直接取自带 Lean
类型环境，再由 Lean 写出 LaTeX（并可用 XeLaTeX 编译）。
-/

/-! ## Lean 内部 LaTeX 导出（与定理陈述同步） -/

open Lean Elab Command

namespace WilsonLatex

partial def latexConstName (n : Name) : String :=
  match n.toString with
  | "LinkMatrix" => "\\LinkMatrix"
  | "GaugeVertex" => "\\GaugeVertex"
  | "productLinks" => "\\productLinks"
  | "transformLinks" => "\\transformLinks"
  | "lastVertex" => "\\lastVertex"
  | "Matrix.trace" => "\\tr"
  | "List" => "\\mathrm{List}"
  | "Prod" => "\\times"
  | "GaugeVertex.g" => "g"
  | "GaugeVertex.ginv" => "ginv"
  | "Eq" => "="
  | _ => "\\mathrm{" ++ (n.toString.replace "_" "\\_") ++ "}"

partial def latexVar (n : Name) : String :=
  if n.isAnonymous then "\\_"
  else "\\mathrm{" ++ (n.toString.replace "_" "\\_") ++ "}"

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
      | .forallE n ty body _ =>
          let tyS := exprToLatex locals ty
          let nS := latexVar n
          let bodyS := exprToLatex (nS :: locals) body
          if body.hasLooseBVar 0 then
            "\\forall\\, " ++ nS ++ " : " ++ tyS ++ ",\\; " ++ bodyS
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
            | "GaugeVertex", 0 => "g"
            | "GaugeVertex", 1 => "ginv"
            | "GaugeVertex", 2 => "left_inv"
            | "GaugeVertex", 3 => "right_inv"
            | _, i => "proj" ++ toString i
          "(" ++ exprToLatex locals base ++ ").\\mathrm{" ++ field ++ "}"
      | .sort _ => "\\mathrm{Sort}"
      | _ => "\\text{?}"
where
  listElems (locals : List String) (e : Expr) : List String :=
    match e.getAppFn with
    | .const n _ =>
        match n.toString with
        | "List.nil" => []
        | "List.cons" =>
            let args := e.getAppArgs
            if args.size >= 3 then
              exprToLatex locals args[1]! :: listElems locals args[2]!
            else [exprToLatex locals e]
        | _ => [exprToLatex locals e]
    | _ => [exprToLatex locals e]

  appToLatex (locals : List String) (e : Expr) : String :=
    let fn := e.getAppFn
    let args := e.getAppArgs
    let arg (i : Nat) := args[args.size - i]!
    match fn with
    | .const n _ =>
        match n.toString with
        | "Matrix.trace" =>
            if args.size >= 1 then "\\tr(" ++ exprToLatex locals (arg 1) ++ ")"
            else "\\tr"
        | "productLinks" =>
            if args.size >= 1 then "\\productLinks(" ++ exprToLatex locals (arg 1) ++ ")"
            else "\\productLinks"
        | "transformLinks" =>
            if args.size >= 2 then
              "\\transformLinks(" ++ exprToLatex locals (arg 2) ++ ","
                ++ exprToLatex locals (arg 1) ++ ")"
            else "\\transformLinks"
        | "lastVertex" =>
            if args.size >= 2 then
              "\\lastVertex(" ++ exprToLatex locals (arg 2) ++ ","
                ++ exprToLatex locals (arg 1) ++ ")"
            else "\\lastVertex"
        | "HMul.hMul" =>
            if args.size >= 2 then
              exprToLatex locals (arg 2) ++ " \\cdot " ++ exprToLatex locals (arg 1)
            else "\\cdot"
        | "Prod" =>
            if args.size >= 2 then
              exprToLatex locals (arg 2) ++ " \\times " ++ exprToLatex locals (arg 1)
            else "\\times"
        | "List" =>
            if args.size >= 1 then
              "\\mathrm{List}(" ++ exprToLatex locals (arg 1) ++ ")"
            else "\\mathrm{List}"
        | "List.cons" =>
            "\\bigl[" ++ String.intercalate ",\\; " (listElems locals e) ++ "\\bigr]"
        | "List.nil" => "\\bigl[\\bigr]"
        | "Prod.mk" =>
            if args.size >= 2 then
              "\\langle " ++ exprToLatex locals (arg 2) ++ ",\\, "
                ++ exprToLatex locals (arg 1) ++ "\\rangle"
            else "\\langle\\rangle"
        | "GaugeVertex.g" =>
            if args.size >= 1 then
              "(" ++ exprToLatex locals (arg 1) ++ ").\\mathrm{g}"
            else "\\mathrm{g}"
        | "GaugeVertex.ginv" =>
            if args.size >= 1 then
              "(" ++ exprToLatex locals (arg 1) ++ ").\\mathrm{ginv}"
            else "\\mathrm{ginv}"
        | _ =>
            let nS := latexConstName n
            if args.size == 0 then nS
            else nS ++ "(" ++ String.intercalate ", " (args.toList.map (exprToLatex locals)) ++ ")"
    | _ =>
        "(" ++ exprToLatex locals fn ++ ")("
          ++ String.intercalate ", " (args.toList.map (exprToLatex locals)) ++ ")"

end WilsonLatex

open WilsonLatex in
elab "#latex_export" : command => do
  let env ← getEnv
  let fileName ← getFileName
  let outPath := fileName.replace ".lean" ".tex"
  let names : List Name :=
    [`product_transform, `wilson_loop_trace_invariant,
     `four_link_wilson_loop_trace_invariant]
  let mut theoremBlocks := ""
  for name in names do
    let some ci := env.find? name
      | throwError "declaration {name} not found"
    let statement := exprToLatex [] ci.type
    let axioms ← liftCoreM (Lean.collectAxioms name)
    let axiomText := String.intercalate ", " (axioms.toList.map Name.toString)
    theoremBlocks := theoremBlocks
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
    ++ "\\newcommand{\\LinkMatrix}{\\mathrm{Mat}_{3\\times 3}(\\mathbb{C})}\n"
    ++ "\\newcommand{\\GaugeVertex}{\\mathrm{GaugeVertex}}\n"
    ++ "\\newcommand{\\productLinks}{\\operatorname{P}}\n"
    ++ "\\newcommand{\\transformLinks}{\\operatorname{T}}\n"
    ++ "\\newcommand{\\lastVertex}{\\operatorname{last}}\n"
    ++ "\\newcommand{\\tr}{\\operatorname{tr}}\n"
    ++ "\\title{Lean 4 Formalization of Wilson Loop Gauge Invariance}\n"
    ++ "\\date{Generated by Lean from \\texttt{" ++ fileName.replace "_" "\\_" ++ "}}\n"
    ++ "\\begin{document}\n\\maketitle\n"
    ++ "\\noindent \\zh{本文件由} Lean \\zh{文件} \\texttt{" ++ fileName.replace "_" "\\_" ++ "} "
    ++ "\\zh{中的} \\texttt{\\#latex\\_export} \\zh{命令直接导出；下面的定理陈述与公理审计来自} Lean \\zh{环境，而非人工转写。}\n\n"
    ++ "\\noindent \\zh{文献来源：} \\texttt{refer/git-rep/PyQCD/refer/docs/}"
    ++ "\\zh{格点}QCD\\zh{中的}Wilson\\zh{线} \\texttt{.tex} "
    ++ "\\zh{（规范链接变换、路径端点公式与闭合} Wilson \\zh{圈迹不变性）。}\n\n"
    ++ "\\noindent \\zh{对象约定：} $\\LinkMatrix = \\mathrm{Mat}_{3\\times3}(\\mathbb{C})$ "
    ++ "\\zh{表示} $SU(3)$ \\zh{规范链接；} $\\GaugeVertex$ \\zh{包含} $g,g^{-1}$ "
    ++ "\\zh{及双侧逆证明；} $\\productLinks$ \\zh{为路径乘积，} $\\transformLinks$ "
    ++ "\\zh{按} $U_i\\mapsto g_i U_i g_{i+1}^{-1}$ \\zh{变换，} $\\lastVertex$ "
    ++ "\\zh{为路径终点。}\n\n"
    ++ "\\section*{Theorems exported from Lean types}\n"
    ++ theoremBlocks
    ++ "\\end{document}\n"
  IO.FS.writeFile outPath doc
  IO.println s!"LaTeX written to {outPath}"

#latex_export
