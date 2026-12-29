"""Lean 4 格点 QCD 推导链正式功能的资产与审计测试。"""

from __future__ import annotations

import json
from pathlib import Path

from myqcd import formalization

ROOT = Path(__file__).resolve().parents[3]


def test_formalization_assets_and_audit_pass() -> None:
    report = formalization.audit_formalization(ROOT)
    assert report["status"] == "verified"
    assert report["stage_count"] == 7
    assert report["theorem_count"] == 107
    assert report["failed_checks"] == []
    assert report["missing_sources"] == []
    assert all(report["checks"].values())

    assert formalization.LEAN_SOURCE.is_file()
    assert formalization.LATEX_DOCUMENT.is_file()
    assert report["lean_sha256"] and report["latex_sha256"]

    latex_text = formalization.LATEX_DOCUMENT.read_text(encoding="utf-8")
    assert latex_text.count("\\begin{theorem}") == report["theorem_count"]
    assert "\\end{document}" in latex_text
    lean_text = formalization.LEAN_SOURCE.read_text(encoding="utf-8")
    assert "#latex_export" in lean_text
    assert "sorry" not in lean_text and "admit" not in lean_text


def test_formalization_chain_metadata_and_sources() -> None:
    stages = formalization.chain()
    assert [stage.stage_id for stage in stages] == [
        "configuration_to_field_strength",
        "configuration_to_propagator",
        "two_point_and_effective_mass",
        "three_point_and_bare_matrix_elements",
        "sequential_source_and_baryon_three_point",
        "finite_ensemble_and_physical_limits",
        "grassmann_exterior_wick_model",
    ]
    assert formalization.theorem_names()[:2] == ("pathProd_gauge", "plaquette_gauge")
    assert "fieldStrength_antisymm" in formalization.theorem_names()
    assert "propagator_gamma5_hermiticity" in formalization.theorem_names()
    assert "effectiveMass_spectral" in formalization.theorem_names()
    names = formalization.theorem_names()
    assert "propagator_nonempty_iff_det_ne_zero" in names
    assert "propagator_eq_nonsing_inv" in names
    assert "timeBlock_mul" in names
    assert "timeBlockPropagator_left" in names
    assert "timeBlockPropagator_right" in names
    assert "timeBlock_timeLocalDirac" in names
    assert "timeLocalPropagator_blocks_eq" in names
    assert "timeLocalDirac_propagator" in names
    assert "latticeTimeBlock_mul" in names
    assert "schurComplementBlockInverse_inverse" in names
    assert "twoPointMatrix_eq_spectral" in names
    assert "threePointMatrix_eq_spectral" in names
    assert "twoPointMatrix_twoState" in names
    assert "threePointMatrix_twoState" in names
    assert "twoPointTwoState_eq_matrix" in names
    assert "threePointTwoState_eq_matrix" in names
    assert "disconnectedThreePoint_factorized" not in names
    assert "threePoint_total_decomposition" not in names
    assert "twoStateRatio_no_excited" not in names
    assert "vacuumSubtractedProduct_expand" not in names
    assert "bareMatrixElement_spectral_single" in names
    assert "sequentialPropagator_unique" in formalization.theorem_names()
    assert "baryonThreePointDistillation_cyclic" in formalization.theorem_names()
    assert "epsilonColor_sum_sq" in formalization.theorem_names()
    assert "epsilonTransform_eq_det" in formalization.theorem_names()
    assert "threeQuarkColorContract_swap12" in formalization.theorem_names()
    assert "threeQuarkColorContract_zero_of_equal" in formalization.theorem_names()
    assert "positiveParityProjector_idempotent" in formalization.theorem_names()
    assert "chiralityProjector_add" in formalization.theorem_names()
    assert "leftChiralityProjector_idempotent" in formalization.theorem_names()
    assert "rightChiralityProjector_idempotent" in formalization.theorem_names()
    assert "chiralityProjector_orthogonal" in names
    assert "drGamma_sq" in names
    assert "drGamma_anticommute" in names
    assert "drGamma_hermitian" in names
    assert "drGamma5_eq_diag" in names
    assert "drGamma5_anticommute" in names
    assert "drParityProjector_idempotent" in names
    assert "drParityProjector_trace" in names
    assert "drChiralityProjector_traces" in names
    assert "drChargeConj_transpose" in names
    assert "drChargeConj_sq" in names
    assert "drChargeConj_gamma_transpose" in names
    assert "drDiquarkSpin_transpose" in names
    assert "drDiquarkSpin_sq" in names
    assert "threeQuarkSpinColorContract_swap_of_skew" in names
    assert "threeQuarkSpinColorContract_swap_of_symm" in names
    assert "threeQuarkSpinColorContract_zero_of_equal_of_symm" in names
    assert "threeQuarkSpinColorContract_diquark_swap12" in names
    assert "grassmannGen_anticommute" in names
    assert "grassmannGen_sq_zero" in names
    assert "grassmannTopCoeff4_det" in names
    assert "grassmannGaussian_normalization" in names
    assert "grassmannWick_one_point" in names
    assert "grassmannWick_two_point" in names
    assert "grassmannWick_three_point" in names
    assert "grassmannWick_four_point" in names
    assert "grassmannTopCoeff_prod_list_eq_zero" in names
    assert "grassmannTopCoeff_canonicalTop" in names
    assert "grassmannGaussian_normalization_general" in names
    assert "finiteEnsembleCovariance_eq" in formalization.theorem_names()
    assert "finiteHaarAverage_shift" in formalization.theorem_names()
    assert "finiteHaarAverage_const" in formalization.theorem_names()
    assert "finiteGroupHaarAverage_left_mul" in formalization.theorem_names()
    assert "finiteGroupHaarAverage_right_mul" in formalization.theorem_names()
    assert "finiteGroupHaarAverage_const" in formalization.theorem_names()
    assert "linearContinuumExtrapolation_tendsto" in formalization.theorem_names()
    assert "renormalizedMatrixElement_from_ratio" in formalization.theorem_names()
    assert "gaussianIntegral_one_dimensional" in formalization.theorem_names()
    assert "oneLoopTadpole1D" in formalization.theorem_names()
    assert "oneLoopTadpoleFiniteCutoff" in formalization.theorem_names()
    assert "oneLoopTadpoleFiniteCutoff_tendsto" in formalization.theorem_names()
    assert "feynmanParameterIdentity" in formalization.theorem_names()
    refs = formalization.source_references()
    assert any("格点QCD中的场强张量.tex" in ref for ref in refs)
    assert any("格点QCD中的Wilson线.tex" in ref for ref in refs)
    assert any("格点QCD中的传播子求解.tex" in ref for ref in refs)
    assert any("格点QCD中的关联函数.tex" in ref for ref in refs)
    assert any("格点QCD中的3pt构造.tex" in ref for ref in refs)
    assert any("格点QCD中的连通图与非连通图.tex" in ref for ref in refs)
    assert any("格点QCD蒸馏方法解析.tex" in ref for ref in refs)
    assert any("格点QCD中的维克收缩与傅里叶变换.tex" in ref for ref in refs)
    assert any("胶子PDF连续极限.tex" in ref for ref in refs)
    assert any("_gamma.py" in ref for ref in refs)
    assert any("_analyse.py" in ref for ref in refs)


def test_formalization_audit_detects_missing_theorem(
    tmp_path: Path, monkeypatch
) -> None:
    lean = tmp_path / "lattice_chain.lean"
    latex = tmp_path / "lattice_chain.tex"
    lean.write_text("#latex_export\n", encoding="utf-8")
    latex.write_text("\\begin{document}\\end{document}\n", encoding="utf-8")
    monkeypatch.setattr(formalization, "LEAN_SOURCE", lean)
    monkeypatch.setattr(formalization, "LATEX_DOCUMENT", latex)
    report = formalization.audit_formalization()
    assert report["status"] == "failed"
    assert any(
        entry.startswith("missing_lean_declaration:")
        for entry in report["failed_checks"]
    )


def test_formalization_cli_outputs_json(capsys) -> None:
    rc = formalization.main(["--root", str(ROOT), "--json"])
    assert rc == 0
    payload = json.loads(capsys.readouterr().out)
    assert payload["status"] == "verified"
    assert payload["theorem_count"] == 107
