"""真实数值关联函数数据契约与物理边界声明测试。"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path

from myqcd import formalization
from myqcd.formalization import data_contract


def _payload() -> dict[str, object]:
    return {
        "schema": data_contract.DATA_SCHEMA,
        "provenance": {
            "data_origin": "synthetic_fixture",
            "source": "unit-test synthetic fixture",
        },
        "ensemble": {
            "id": "demo-ensemble",
            "n_configs": 2,
            "lattice_spacing_fm": 0.1,
            "lattice_shape": [24, 24, 24, 48],
            "pion_mass_mev": 300.0,
        },
        "channels": [
            {
                "name": "pion_2pt",
                "kind": "two_point",
                "time": [0, 1, 2],
                "values": [2.0, 1.0, 0.5],
                "errors": [0.1, 0.05, 0.02],
                "samples": [[2.1, 1.0, 0.5], [1.9, 1.0, 0.5]],
            },
            {
                "name": "pion_3pt",
                "kind": "three_point",
                "t_sep": 2,
                "tau": [0, 1],
                "values": [0.6, 0.9],
                "errors": [0.03, 0.04],
                "two_point_ref": "pion_2pt",
                "samples": [[0.62, 0.88], [0.58, 0.92]],
            },
            {
                "name": "bare_me",
                "kind": "matrix_element",
                "value": 1.2,
                "error": 0.1,
                "t_sep_min": 2,
                "z": 3,
                "samples": [1.1, 1.3],
            },
        ],
    }


def test_valid_correlator_contract_and_ratio() -> None:
    report = data_contract.validate_correlator_data(_payload())
    assert report["status"] == "verified"
    assert report["errors"] == []
    assert report["warnings"] == ["synthetic_fixture_is_not_real_ensemble_data"]
    assert report["channel_count"] == 3
    assert report["ensemble"]["id"] == "demo-ensemble"
    ratio = report["derived_ratios"]["pion_3pt"]
    assert ratio["two_point_ref"] == "pion_2pt"
    assert ratio["two_point_at_t_sep"] == 0.5
    assert ratio["ratio"] == [1.2, 1.8]
    ratio_summary = ratio["sample_summary"]
    assert ratio_summary["n_configs"] == 2
    assert abs(ratio_summary["jackknife_error"][0] - 0.04) < 1e-12
    assert abs(ratio_summary["jackknife_error"][1] - 0.04) < 1e-12
    summaries = report["sample_summaries"]
    assert summaries["pion_2pt"]["n_configs"] == 2
    assert abs(summaries["pion_2pt"]["jackknife_error"][0] - 0.1) < 1e-12
    assert abs(summaries["pion_3pt"]["jackknife_error"][0] - 0.02) < 1e-12
    assert abs(summaries["bare_me"]["jackknife_error"] - 0.1) < 1e-12


def test_invalid_correlator_contract_detects_errors() -> None:
    payload = _payload()
    payload["schema"] = "wrong-schema"
    payload["ensemble"]["lattice_shape"] = [24, 24, 24]
    payload["channels"][0]["samples"] = [[2.0, 1.0, 0.5]]
    payload["channels"][1]["tau"] = [0, 2]
    payload["channels"][1]["two_point_ref"] = "missing_2pt"
    payload["channels"][1]["values"] = [float("nan"), 0.9]
    report = data_contract.validate_correlator_data(payload)
    assert report["status"] == "failed"
    joined = "\n".join(report["errors"])
    assert "schema_mismatch" in joined
    assert "lattice_shape_must_be_4_positive_ints" in joined
    assert "samples_config_count_mismatch" in joined
    assert "tau_must_be_less_than_t_sep" in joined
    assert "two_point_ref_missing" in joined
    assert "contains_nonfinite_or_nonnumber" in joined


def test_derived_origin_and_real_ensemble_label_are_supported() -> None:
    payload = _payload()
    payload["provenance"]["data_origin"] = "derived"
    report = data_contract.validate_correlator_data(payload)
    assert report["status"] == "verified"
    assert report["warnings"] == []
    assert "real_ensemble" in data_contract.SUPPORTED_DATA_ORIGINS


def test_data_contract_file_and_cli(tmp_path: Path, capsys) -> None:
    path = tmp_path / "correlators.json"
    path.write_text(json.dumps(_payload()), encoding="utf-8")
    report = data_contract.validate_correlator_file(path)
    assert report["status"] == "verified"

    rc = data_contract.main(["--input", str(path), "--json"])
    assert rc == 0
    payload = json.loads(capsys.readouterr().out)
    assert payload["schema"] == data_contract.REPORT_SCHEMA
    assert payload["status"] == "verified"
    assert len(payload["derived_ratios"]) == 1

    missing = data_contract.validate_correlator_file(tmp_path / "missing.json")
    assert missing["status"] == "failed"
    assert missing["errors"][0].startswith("input_read_error:")

    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    authenticated = data_contract.validate_correlator_file(
        path, expected_sha256=digest
    )
    assert authenticated["status"] == "verified"
    assert authenticated["file_sha256"] == digest
    tampered = data_contract.validate_correlator_file(
        path, expected_sha256="0" * 64
    )
    assert tampered["status"] == "failed"
    assert any(
        error.startswith("file_sha256_mismatch:")
        for error in tampered["errors"]
    )


def test_sample_mean_consistency_is_enforced() -> None:
    payload = _payload()
    payload["channels"][0]["samples"][0][0] = 3.0
    payload["channels"][1]["samples"][0][0] = 0.7
    payload["channels"][2]["samples"] = [1.0, 1.0]
    report = data_contract.validate_correlator_data(payload)
    assert report["status"] == "failed"
    joined = "\n".join(report["errors"])
    assert "pion_2pt.sample_mean_mismatch" in joined
    assert "pion_3pt.sample_mean_mismatch" in joined
    assert "bare_me.sample_mean_mismatch" in joined


def test_scope_contract_covers_formalized_and_open_boundaries() -> None:
    scope = data_contract.scope_contract()
    assert scope["schema"] == data_contract.SCOPE_SCHEMA
    assert scope["status"] == "verified"
    by_id = {item["id"]: item for item in scope["items"]}
    assert by_id["sequential_source"]["status"] == "formalized_finite_matrix_model"
    assert (
        by_id["spacetime_block_propagator"]["status"]
        == "formalized_finite_matrix_block_model"
    )
    assert (
        by_id["baryon_nucleon_three_point"]["status"]
        == "formalized_finite_matrix_color_and_spin_model"
    )
    assert (
        by_id["grassmann_four_variable_wick_model"]["status"]
        == "formalized_four_variable_exterior_model"
    )
    assert (
        by_id["grassmann_general_pair_normalization"]["status"]
        == "formalized_general_pair_exterior_model"
    )
    assert by_id["finite_ensemble_average"]["status"] == "formalized_finite_sample_model"
    assert by_id["finite_group_haar_average"]["status"] == "formalized_finite_group_proxy"
    assert (
        by_id["continuum_extrapolation"]["status"]
        == "formalized_quadratic_limit_proxy"
    )
    assert (
        by_id["one_dimensional_gaussian_integral"]["status"]
        == "formalized_integral_proxy"
    )
    assert by_id["one_loop_tadpole_proxy"]["status"] == "formalized_integral_proxy"
    assert (
        "finiteGroupHaarAverage_left_mul"
        in by_id["finite_group_haar_average"]["lean_theorems"]
    )
    assert (
        "oneLoopTadpoleFiniteCutoff_tendsto"
        in by_id["one_loop_tadpole_proxy"]["lean_theorems"]
    )
    assert (
        "timeLocalPropagator_blocks_eq"
        in by_id["spacetime_block_propagator"]["lean_theorems"]
    )
    assert (
        "threeQuarkSpinColorContract_diquark_swap12"
        in by_id["baryon_nucleon_three_point"]["lean_theorems"]
    )
    assert (
        "grassmannWick_four_point"
        in by_id["grassmann_four_variable_wick_model"]["lean_theorems"]
    )
    assert (
        "grassmannGaussian_normalization_general"
        in by_id["grassmann_general_pair_normalization"]["lean_theorems"]
    )
    assert (
        by_id["feynman_parameter_identity"]["status"]
        == "formalized_integral_proxy"
    )
    assert by_id["renormalized_matrix_element"]["status"] == "formalized_algebraic_proxy"
    assert by_id["real_ensemble_data"]["status"] == "contract_only"
    assert by_id["nonperturbative_matrix_element"]["status"] == "not_formalized"
    assert by_id["continuum_qcd_limit"]["status"] == "not_formalized"
    assert by_id["full_loop_integrals"]["status"] == "not_formalized"
    assert by_id["su3_haar_path_integral"]["status"] == "not_formalized"

    theorem_names = set(formalization.theorem_names())
    for item in scope["items"]:
        for name in item["lean_theorems"]:
            assert name in theorem_names


def test_scope_cli(capsys) -> None:
    rc = data_contract.main(["--scope"])
    assert rc == 0
    payload = json.loads(capsys.readouterr().out)
    assert payload["schema"] == data_contract.SCOPE_SCHEMA
    assert payload["status"] == "verified"
