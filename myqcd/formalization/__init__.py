"""Lean 4 格点 QCD 推导链：组态→场强/传播子→2pt→有效质量→3pt→顺序源/重子→有限系综/极限。

本子包把 ``lattice_chain.lean`` 中的 Lean 4 形式化作为 MyQCD 的正式功能暴露：
- 每个阶段给出定理名称、来源文档位置与边界；
- ``audit_formalization`` 校验 Lean/LaTeX 资产同步、定理声明与来源可追溯；
- ``data_contract`` 提供真实数值关联函数数据的 JSON 契约与物理边界声明；
- ``python -m myqcd.formalization`` 输出机器可读审计报告。

严格证明覆盖有限维矩阵代数、传播子行列式刻画、时间分块切片与 Schur 补
分块逆、有限维对角能谱矩阵展开、矩阵迹 Wick 收缩模型、有限维外代数上的
任意配对高斯归一化与四变量（两对）Grassmann 高斯 Wick 定理、有限系综/
有限群模型与一维实分析积分；矩阵迹模型不是从 Grassmann 路径积分推导一般
Wick 定理，外代数模型仍不替代无限维 Grassmann 泛函积分或一般 2n 点路径
积分，有限分块与有限群/积分代理不替代非微扰 QCD 矩阵元、完整四维圈积分
或 SU(3) Haar 测度路径积分。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Any, Sequence

FORMALIZATION_DIR = Path(__file__).resolve().parent
LEAN_SOURCE = FORMALIZATION_DIR / "lattice_chain.lean"
LATEX_DOCUMENT = FORMALIZATION_DIR / "lattice_chain.tex"
README = FORMALIZATION_DIR / "README.md"


@dataclass(frozen=True)
class StageSpec:
    """形式化推导链的一个阶段。"""

    stage_id: str
    title: str
    summary: str
    theorems: tuple[str, ...]
    source_refs: tuple[str, ...]

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)


STAGES: tuple[StageSpec, ...] = (
    StageSpec(
        stage_id="configuration_to_field_strength",
        title="组态→场强张量",
        summary=(
            "从规范链接路径乘积定义 plaquette、Clover 项与反对称场强张量，"
            "证明路径端点变换、规范协变、反对称性与迹不变。"
        ),
        theorems=(
            "pathProd_gauge",
            "plaquette_gauge",
            "cloverTerm_gauge",
            "fieldStrength_gauge",
            "fieldStrength_antisymm",
            "fieldStrength_trace_gauge_invariant",
            "closedPath_trace_gauge_invariant",
            "wilsonLoop_trace_gauge_invariant",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184",
            "refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035",
        ),
    ),
    StageSpec(
        stage_id="configuration_to_propagator",
        title="组态→传播子（双侧逆、行列式刻画与时空分块切片）",
        summary=(
            "将夸克传播子形式化为 Dirac 算符的双侧逆，证明双侧逆唯一性、"
            "源方程求解、γ5-Hermiticity 与传播子两点函数定义无关性；并由"
            "Mathlib 非奇异逆证明传播子存在当且仅当 det(D)≠0 且 S=D⁻¹。"
            "进一步按时间指标把传播子矩阵切成时空块，证明块乘法卷积规则、"
            "传播子双侧逆的块卷积方程、时间局域 Dirac 算符传播子的逐片解耦与"
            "显式存在性、四维有限格点 Site 到时间×空间切片的显式等价，以及"
            "两块 Schur 补显式分块逆。"
        ),
        theorems=(
            "propagator_unique",
            "propagator_solves_dirac_equation",
            "propagator_gamma5_hermiticity",
            "propagatorTwoPointTrace_unique",
            "propagator_det_ne_zero",
            "propagator_nonempty_iff_det_ne_zero",
            "propagator_eq_nonsing_inv",
            "timeBlock_mul",
            "timeBlockPropagator_left",
            "timeBlockPropagator_right",
            "timeBlock_timeLocalDirac",
            "timeLocalPropagator_blocks_eq",
            "timeLocalDirac_propagator",
            "latticeTimeBlock_mul",
            "schurComplementBlockInverse_inverse",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111",
        ),
    ),
    StageSpec(
        stage_id="two_point_and_effective_mass",
        title="有限维谱模型→2pt/3pt→有效质量",
        summary=(
            "从有限维对角能谱与演化矩阵出发，严格展开两点和三点矩阵元的谱分解，"
            "并证明两态实谱形式是该矩阵模型的显式实例；再以单态/两态谱表示定义"
            "夸克与 Wilson 圈两点函数，证明振幅缩放不变、单态有效质量精确等于"
            "能量以及激发态振幅为零时回到基态能量。"
        ),
        theorems=(
            "realExpC_add",
            "twoPointMatrix_eq_spectral",
            "threePointMatrix_eq_spectral",
            "twoPointMatrix_twoState",
            "threePointMatrix_twoState",
            "twoPointTwoState_eq_matrix",
            "threePointTwoState_eq_matrix",
            "effectiveMass_const_mul",
            "effectiveMass_spectral",
            "effectiveMass_twoState_ground",
            "quarkTwoPoint_effectiveMass",
            "wilsonLoop_effectiveMass",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:107-135",
        ),
    ),
    StageSpec(
        stage_id="three_point_and_bare_matrix_elements",
        title="3pt 矩阵迹模型（连通/非连通）→裸矩阵元",
        summary=(
            "以矩阵迹显式定义介子连通/非连通三点函数（有限矩阵 Wick 收缩模型，"
            "并非从 Grassmann 路径积分推导 Wick 定理），证明闭合夸克环迹为零时"
            "非连通项消失；以比值法定义裸矩阵元，证明公共因子相消、单态谱表示"
            "与两态基态极限下精确提取裸矩阵元。"
        ),
        theorems=(
            "disconnectedThreePoint_zero_of_loop_zero",
            "bareMatrixElement_scale",
            "bareMatrixElement_factorized",
            "bareMatrixElement_spectral_single",
            "bareMatrixElement_twoState_ground",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:380-417",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225",
            "refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858",
        ),
    ),
    StageSpec(
        stage_id="sequential_source_and_baryon_three_point",
        title="顺序源构造、重子/核子 3pt 与三夸克自旋-颜色投影",
        summary=(
            "定义顺序传播子 Σ=SΓS，证明辅助 Dirac 方程左右形式、解唯一性及"
            "连通三点函数的顺序传播子迹等价；定义蒸馏 perambulator 与广义"
            "perambulator，形式化重子三点函数蒸馏迹、两点函数两个 u 夸克交换"
            "反对称性、三色 Levi-Civita 张量的反对称/循环/平方归一化，及其"
            "行列式变换与三夸克颜色单态收缩的交换/Pauli 消失；构造显式 4×4 "
            "DeGrand–Rossi gamma 矩阵，证明 Clifford 平方/反对易、Hermitian 性、"
            "γ5 对角化以及正宇称/手征投影算符的幂等、正交、分解与迹为 2；"
            "进一步定义电荷共轭矩阵 C=γ₂γ₄、双夸克自旋矩阵 Cγ₅ 与其反对称/平方/"
            "gamma 转置关系，并证明三夸克颜色×旋量收缩在反对称自旋下交换对称、"
            "在对称自旋下交换反号及全同夸克 Pauli 型消失。"
        ),
        theorems=(
            "sequentialPropagator_left_dirac",
            "sequentialPropagator_right_dirac",
            "sequentialPropagator_unique",
            "connectedThreePoint_eq_sequential",
            "baryonThreePointDistillation_cyclic",
            "baryonTwoPointWick_antisymm",
            "epsilonColor_antisymm",
            "epsilonColor_cyclic",
            "epsilonColor_sum_sq",
            "epsilonTransform_eq_det",
            "threeQuarkColorContract_swap12",
            "threeQuarkColorContract_zero_of_equal",
            "positiveParityProjector_idempotent",
            "chiralityProjector_add",
            "leftChiralityProjector_idempotent",
            "rightChiralityProjector_idempotent",
            "chiralityProjector_orthogonal",
            "drGamma_sq",
            "drGamma_anticommute",
            "drGamma_hermitian",
            "drGamma5_eq_diag",
            "drGamma5_sq",
            "drGamma5_hermitian",
            "drGamma5_anticommute",
            "drParityProjector_idempotent",
            "drParityProjector_trace",
            "drChiralityProjector_add",
            "drLeftChiralityProjector_idempotent",
            "drRightChiralityProjector_idempotent",
            "drChiralityProjector_orthogonal",
            "drChiralityProjector_traces",
            "drChargeConj_transpose",
            "drChargeConj_sq",
            "drChargeConj_gamma_transpose",
            "drDiquarkSpin_transpose",
            "drDiquarkSpin_sq",
            "threeQuarkSpinColorContract_swap_of_skew",
            "threeQuarkSpinColorContract_swap_of_symm",
            "threeQuarkSpinColorContract_zero_of_equal_of_symm",
            "threeQuarkSpinColorContract_diquark_swap12",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:266-315",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:225-240",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:322-365",
            "refer/git-rep/PyQCD/refer/docs/格点QCD蒸馏方法解析.tex:154-228",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的维克收缩与傅里叶变换.tex:74-94",
            "refer/git-rep/PyQCD/pyqcd/lattice/_gamma.py:145-176",
        ),
    ),
    StageSpec(
        stage_id="finite_ensemble_and_physical_limits",
        title="有限系综、有限群 Haar 平均、连续外推、高斯/蝌蚪/Feynman 参数积分与重组化矩阵元",
        summary=(
            "定义有限样本系综平均并证明常数、加法、减法与真空减除协方差恒等式；"
            "证明 ZMod 3 与任意有限群上 Haar 平均的平移/左右乘不变性与归一化；"
            "证明 O(a²) 连续外推模型在 a→0 时收敛到连续值；并形式化重组化矩阵元"
            "与裸三点/两点比值的代数关系、一维 Euclidean 高斯积分、一维标量单圈"
            "蝌蚪积分及其有限动量截断极限，以及实区间 Feynman 参数恒等式。"
        ),
        theorems=(
            "finiteEnsembleMean_const",
            "finiteEnsembleMean_add",
            "finiteEnsembleMean_sub",
            "finiteEnsembleCovariance_eq",
            "finiteHaarAverage_shift",
            "finiteHaarAverage_const",
            "finiteGroupHaarAverage_left_mul",
            "finiteGroupHaarAverage_right_mul",
            "finiteGroupHaarAverage_const",
            "linearContinuumExtrapolation_tendsto",
            "renormalizedMatrixElement_from_ratio",
            "gaussianIntegral_one_dimensional",
            "oneLoopTadpole1D",
            "oneLoopTadpoleFiniteCutoff",
            "oneLoopTadpoleFiniteCutoff_tendsto",
            "feynmanParameterIdentity",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:242-264",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:373-400",
            "refer/git-rep/PyQCD/refer/docs/胶子PDF连续极限.tex:204-211",
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:380-417",
            "refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:91-162",
        ),
    ),
    StageSpec(
        stage_id="grassmann_exterior_wick_model",
        title="有限维外代数 Grassmann 模型、任意 n 对归一化与四变量高斯 Wick 定理",
        summary=(
            "用 Mathlib 外代数构造有限维 Grassmann 模型：生成元反对易/幂零，"
            "顶系数泛函与满次数外积行列式公式、非顶次数零化、生成元列表乘积零化"
            "与规范顶单项式归一化；在四个 Grassmann 变量（两对规范配对）上定义"
            "高斯权重与期望泛函，证明正规化 ω(1)=1、一/三点矩为零、任意线性形式"
            "的二点辛协方差与四点 Pfaffian Wick 展开；并证明任意 n 对规范配对"
            "高斯权重的归一化 ω(1)=1。该外代数模型是显式有限维定理，不冒充"
            "一般 2n 点无限维 Grassmann 路径积分。"
        ),
        theorems=(
            "grassmannGen_anticommute",
            "grassmannGen_sq_zero",
            "grassmannTopCoeff_prod_list_eq_zero",
            "grassmannTopCoeff_canonicalTop",
            "grassmannTopCoeff4_det",
            "grassmannGaussian_normalization",
            "grassmannWick_one_point",
            "grassmannWick_two_point",
            "grassmannWick_three_point",
            "grassmannWick_four_point",
            "grassmannGaussian_normalization_general",
        ),
        source_refs=(
            "refer/git-rep/PyQCD/refer/docs/格点QCD中的维克收缩与傅里叶变换.tex:74-94",
        ),
    ),
)

_DECL_RE = re.compile(
    r"^\s*(?:theorem|lemma)\s+([A-Za-z_][A-Za-z0-9_']*)\b",
    re.MULTILINE,
)
_REF_LINES_RE = re.compile(r":(\d+)(?:-(\d+))?$")
_AXIOM_AUDIT_RE = re.compile(
    r"\\noindent \\zh\{公理审计（\}Lean \\texttt\{collectAxioms\}\\zh\{）：\}"
    r"(?:\\texttt\{([^}]*)\}|\\text\{\(none\)\})"
)
_STANDARD_AXIOMS = frozenset({"propext, Classical.choice, Quot.sound", ""})


def chain() -> tuple[StageSpec, ...]:
    """返回形式化推导链的阶段定义。"""

    return STAGES


def theorem_names() -> tuple[str, ...]:
    """按阶段顺序返回全部形式化定理名。"""

    return tuple(name for stage in STAGES for name in stage.theorems)


def source_references() -> tuple[str, ...]:
    """返回全部来源引用（去重并保持顺序）。"""

    refs: list[str] = []
    for stage in STAGES:
        for ref in stage.source_refs:
            if ref not in refs:
                refs.append(ref)
    return tuple(refs)


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    digest.update(path.read_bytes())
    return digest.hexdigest()


def _check_source_refs(root: Path) -> tuple[list[str], list[str]]:
    """校验来源路径存在且行号范围不超过文件行数。"""

    failed: list[str] = []
    missing: list[str] = []
    for ref in source_references():
        match = _REF_LINES_RE.search(ref)
        rel = ref[: match.start()] if match else ref
        path = root / rel
        if not path.is_file():
            missing.append(ref)
            continue
        if match:
            start = int(match.group(1))
            end = int(match.group(2) or start)
            line_count = sum(1 for _ in path.open(encoding="utf-8"))
            if start < 1 or end < start or end > line_count:
                failed.append(f"source_ref_line_range:{ref} (lines={line_count})")
    return failed, missing


def audit_formalization(root: Path | str | None = None) -> dict[str, Any]:
    """校验 Lean 形式化资产、定理覆盖、LaTeX 同步与来源引用。"""

    checks: dict[str, bool] = {}
    failed: list[str] = []
    missing_sources: list[str] = []

    files_ok = LEAN_SOURCE.is_file() and LATEX_DOCUMENT.is_file()
    checks["assets_present"] = files_ok
    if not files_ok:
        failed.append("assets_missing")
        lean_text = ""
        latex_text = ""
    else:
        lean_text = LEAN_SOURCE.read_text(encoding="utf-8")
        latex_text = LATEX_DOCUMENT.read_text(encoding="utf-8")

    declared = set(_DECL_RE.findall(lean_text))
    required = theorem_names()
    missing_decls = [name for name in required if name not in declared]
    checks["lean_theorems_declared"] = not missing_decls
    if missing_decls:
        failed.extend(f"missing_lean_declaration:{name}" for name in missing_decls)

    no_admit = not re.search(r"\b(?:sorry|admit)\b", lean_text)
    checks["lean_has_no_sorry_or_admit"] = no_admit
    if not no_admit:
        failed.append("lean_contains_sorry_or_admit")

    checks["latex_exporter_present"] = "#latex_export" in lean_text
    if not checks["latex_exporter_present"]:
        failed.append("latex_exporter_missing")

    latex_theorem_count = latex_text.count("\\begin{theorem}")
    checks["latex_theorem_count_matches"] = latex_theorem_count == len(required)
    if not checks["latex_theorem_count_matches"]:
        failed.append(
            f"latex_theorem_count_mismatch:{latex_theorem_count}!={len(required)}"
        )
    missing_latex = [
        name
        for name in required
        if f"\\texttt{{{name.replace('_', chr(92) + '_')}}}" not in latex_text
    ]
    checks["latex_contains_all_theorem_names"] = not missing_latex
    if missing_latex:
        failed.extend(f"missing_latex_theorem:{name}" for name in missing_latex)
    latex_closed = "\\begin{document}" in latex_text and "\\end{document}" in latex_text
    checks["latex_document_complete"] = latex_closed
    if not latex_closed:
        failed.append("latex_document_incomplete")

    axiom_entries = _AXIOM_AUDIT_RE.findall(latex_text)
    nonstandard_axioms = sorted(
        {entry for entry in axiom_entries if entry not in _STANDARD_AXIOMS}
    )
    axioms_ok = (
        len(axiom_entries) == len(required) and not nonstandard_axioms
    )
    checks["latex_axioms_standard_and_complete"] = axioms_ok
    if len(axiom_entries) != len(required):
        failed.append(
            f"latex_axiom_audit_count_mismatch:{len(axiom_entries)}!={len(required)}"
        )
    for entry in nonstandard_axioms:
        failed.append(f"nonstandard_latex_axiom:{entry}")

    source_checked = root is not None
    if root is not None:
        ref_failed, missing_sources = _check_source_refs(Path(root).resolve())
        failed.extend(ref_failed)
        checks["source_references_resolve"] = (
            not missing_sources
            and not any(entry.startswith("source_ref_") for entry in failed)
        )

    status = "verified" if not failed else "failed"
    return {
        "schema": "myqcd-lean-formalization-v1",
        "status": status,
        "stage_count": len(STAGES),
        "theorem_count": len(required),
        "stages": [stage.to_dict() for stage in STAGES],
        "lean_source": str(LEAN_SOURCE),
        "latex_document": str(LATEX_DOCUMENT),
        "lean_sha256": _sha256(LEAN_SOURCE) if LEAN_SOURCE.is_file() else None,
        "latex_sha256": _sha256(LATEX_DOCUMENT) if LATEX_DOCUMENT.is_file() else None,
        "checks": checks,
        "failed_checks": failed,
        "missing_sources": missing_sources,
        "source_inventory_checked": source_checked,
        "source_references": list(source_references()),
    }


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=None,
        help="MyQCD 仓库根目录（提供时校验 refer 来源路径）",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="输出完整 JSON 报告",
    )
    args = parser.parse_args(argv)
    report = audit_formalization(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            json.dumps(
                {
                    "status": report["status"],
                    "stage_count": report["stage_count"],
                    "theorem_count": report["theorem_count"],
                    "failed_checks": len(report["failed_checks"]),
                    "missing_sources": len(report["missing_sources"]),
                    "lean_source": report["lean_source"],
                    "latex_document": report["latex_document"],
                },
                ensure_ascii=False,
                indent=2,
            )
        )
    ok = report["status"] == "verified" and not report["missing_sources"]
    return 0 if ok else 1


__all__ = [
    "FORMALIZATION_DIR",
    "LATEX_DOCUMENT",
    "LEAN_SOURCE",
    "README",
    "STAGES",
    "StageSpec",
    "audit_formalization",
    "chain",
    "main",
    "source_references",
    "theorem_names",
]

if __name__ == "__main__":  # pragma: no cover - CLI entry
    raise SystemExit(main())
