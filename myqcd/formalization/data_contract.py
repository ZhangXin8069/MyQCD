"""真实数值关联函数数据的输入契约与物理边界声明。

本模块只校验数值数据的结构、有限性与来源标注，不生成或替代真实系综数据，
也不把有限维 Lean 模型、有限维外代数四变量高斯模型或 SymPy 代理提升为
非微扰 QCD 结论。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
from pathlib import Path
from typing import Any, Sequence

DATA_SCHEMA = "myqcd-lattice-correlator-data-contract-v1"
REPORT_SCHEMA = "myqcd-lattice-correlator-data-contract-report-v1"
SCOPE_SCHEMA = "myqcd-lattice-physics-scope-contract-v1"
SUPPORTED_DATA_ORIGINS = ("real_ensemble", "synthetic_fixture", "derived")
SAMPLE_MEAN_RTOL = 1e-7
SAMPLE_MEAN_ATOL = 1e-9
_SHA256_RE = re.compile(r"^[0-9a-fA-F]{64}$")

_SCOPE_ITEMS: tuple[dict[str, Any], ...] = (
    {
        "id": "sequential_source",
        "status": "formalized_finite_matrix_model",
        "lean_theorems": (
            "sequentialPropagator_left_dirac",
            "sequentialPropagator_right_dirac",
            "sequentialPropagator_unique",
            "connectedThreePoint_eq_sequential",
        ),
        "note": "有限矩阵模型 Σ=SΓS 的辅助 Dirac 方程、唯一性与连通 3pt 迹等价；"
        "不含实际动量相位和格点空间索引。",
    },
    {
        "id": "spacetime_block_propagator",
        "status": "formalized_finite_matrix_block_model",
        "lean_theorems": (
            "timeBlock_mul",
            "timeBlockPropagator_left",
            "timeBlockPropagator_right",
            "timeBlock_timeLocalDirac",
            "timeLocalPropagator_blocks_eq",
            "timeLocalDirac_propagator",
            "latticeTimeBlock_mul",
            "schurComplementBlockInverse_inverse",
        ),
        "note": "有限矩阵时间片块卷积、传播子块卷积方程、时间局域 Dirac 传播子"
        "逐片解耦与显式存在、Site 时间×空间切片等价与两块 Schur 补显式逆；"
        "不是完整四维 Wilson hopping 解析解。",
    },
    {
        "id": "baryon_nucleon_three_point",
        "status": "formalized_finite_matrix_color_and_spin_model",
        "lean_theorems": (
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
        "note": "蒸馏迹公式、两个 u 夸克交换反对称性、三色 Levi-Civita 归一化、"
        "行列式变换、三夸克颜色单态收缩的交换/Pauli 消失、正宇称/手征投影"
        "幂等与正交，以及显式电荷共轭/双夸克矩阵关系与局域三夸克自旋-颜色"
        "交换对称/Pauli 消失；仍不是含完整时空/动量分布的三夸克收缩。",
    },
    {
        "id": "finite_ensemble_average",
        "status": "formalized_finite_sample_model",
        "lean_theorems": (
            "finiteEnsembleMean_const",
            "finiteEnsembleMean_add",
            "finiteEnsembleMean_sub",
            "finiteEnsembleCovariance_eq",
        ),
        "note": "有限样本平均与真空减除协方差恒等式；不验证抽样误差、自相关或收敛性。",
    },
    {
        "id": "finite_group_haar_average",
        "status": "formalized_finite_group_proxy",
        "lean_theorems": (
            "finiteHaarAverage_shift",
            "finiteHaarAverage_const",
            "finiteGroupHaarAverage_left_mul",
            "finiteGroupHaarAverage_right_mul",
            "finiteGroupHaarAverage_const",
        ),
        "note": "任意有限群上的归一化 Haar 平均及左右乘不变性（含 ZMod 3 特例），"
        "仅作为 Haar 平均的有限群代理；不是 SU(3) Haar 测度路径积分。",
    },
    {
        "id": "continuum_extrapolation",
        "status": "formalized_quadratic_limit_proxy",
        "lean_theorems": ("linearContinuumExtrapolation_tendsto",),
        "note": "c0 + c1 a² 在 a→0 时的 Lean Tendsto 极限；不是 QCD 连续极限的构造性证明。",
    },
    {
        "id": "one_dimensional_gaussian_integral",
        "status": "formalized_integral_proxy",
        "lean_theorems": ("gaussianIntegral_one_dimensional",),
        "note": "通过 Mathlib 形式化一维 Euclidean 高斯积分；作为圈积分的基础积分代理，"
        "不包含 QCD 圈图、维数正规化或多圈主积分。",
    },
    {
        "id": "one_loop_tadpole_proxy",
        "status": "formalized_integral_proxy",
        "lean_theorems": (
            "oneLoopTadpole1D",
            "oneLoopTadpoleFiniteCutoff",
            "oneLoopTadpoleFiniteCutoff_tendsto",
        ),
        "note": "一维 Euclidean 标量单圈蝌蚪积分、有限动量截断 ∫_{-L}^{L} dp/(p²+m²) "
        "及其 L→∞ 极限；不包含四维 QCD 圈图、重整化方案或非微扰修正。",
    },
    {
        "id": "feynman_parameter_identity",
        "status": "formalized_integral_proxy",
        "lean_theorems": ("feynmanParameterIdentity",),
        "note": "实区间 Feynman 参数恒等式 ∫_0^1 dt/(tA+(1-t)B)² = 1/(AB) "
        "(A,B>0)；是四维费曼参数化的标量代理，不包含完整 QCD 圈图积分。",
    },
    {
        "id": "renormalized_matrix_element",
        "status": "formalized_algebraic_proxy",
        "lean_theorems": ("renormalizedMatrixElement_from_ratio",),
        "note": "M^R=Z M^bare 与比值法组合的代数契约；Z 与裸矩阵元由外部输入。",
    },
    {
        "id": "grassmann_four_variable_wick_model",
        "status": "formalized_four_variable_exterior_model",
        "lean_theorems": (
            "grassmannGen_anticommute",
            "grassmannGen_sq_zero",
            "grassmannTopCoeff4_det",
            "grassmannGaussian_normalization",
            "grassmannWick_one_point",
            "grassmannWick_two_point",
            "grassmannWick_three_point",
            "grassmannWick_four_point",
        ),
        "note": "Mathlib 外代数生成的有限维 Grassmann 代数与四个 Grassmann 变量"
        "（两对规范配对）高斯模型：正规化、一/三点零矩、任意线性形式的二点"
        "辛协方差与四点 Pfaffian Wick 展开，以及满次数外积行列式公式；"
        "不是一般 2n 点无限维 Grassmann 路径积分或 QCD 费米子行列式。",
    },
    {
        "id": "grassmann_general_pair_normalization",
        "status": "formalized_general_pair_exterior_model",
        "lean_theorems": (
            "grassmannTopCoeff_prod_list_eq_zero",
            "grassmannTopCoeff_canonicalTop",
            "grassmannGaussian_normalization_general",
        ),
        "note": "任意 2n 个 Grassmann 变量的外代数生成元列表非满次数零化、"
        "规范顶单项式顶系数为 1，以及任意 n 对规范配对高斯权重归一化 ω(1)=1；"
        "一般 2n 点任意线性形式 Wick/Pfaffian 展开仍只在四变量模型上形式化。",
    },
    {
        "id": "real_ensemble_data",
        "status": "contract_only",
        "lean_theorems": (),
        "note": "validate_correlator_data 校验 JSON 结构、有限值、数组形状、来源标注、"
        "样本均值一致性并计算样本 mean/jackknife 误差摘要；文件入口可校验可选 "
        "SHA-256。它不证明数据来自真实格点系综或满足物理正定性。",
    },
    {
        "id": "nonperturbative_matrix_element",
        "status": "not_formalized",
        "lean_theorems": (),
        "note": "仅形式化比值法/重组化代数代理；非微扰 QCD 矩阵元本身未形式化。",
    },
    {
        "id": "continuum_qcd_limit",
        "status": "not_formalized",
        "lean_theorems": (),
        "note": "仅形式化 O(a²) 数值外推极限代理；完整 QCD 连续极限未形式化。",
    },
    {
        "id": "full_loop_integrals",
        "status": "not_formalized",
        "lean_theorems": (),
        "note": "仅形式化一维高斯积分、一维标量蝌蚪积分与实区间 Feynman 参数"
        "恒等式代理；完整四维单圈/多圈 QCD 积分、维数正规化与重整化方案常数"
        "未形式化。",
    },
    {
        "id": "su3_haar_path_integral",
        "status": "not_formalized",
        "lean_theorems": (),
        "note": "SU(3) Haar 测度与动力学路径积分未形式化；仅有有限群平均代理。",
    },
)


def _is_number(value: Any) -> bool:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return False
    return math.isfinite(float(value))


def _is_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _nonempty_str(value: Any) -> bool:
    return isinstance(value, str) and bool(value.strip())


def _check_number_list(
    errors: list[str],
    value: Any,
    field: str,
    length: int | None = None,
    *,
    nonnegative: bool = False,
) -> list[float] | None:
    if not isinstance(value, list):
        errors.append(f"{field}_must_be_list")
        return None
    if length is not None and len(value) != length:
        errors.append(f"{field}_length_mismatch:{len(value)}!={length}")
    if not all(_is_number(item) for item in value):
        errors.append(f"{field}_contains_nonfinite_or_nonnumber")
        return None
    numbers = [float(item) for item in value]
    if nonnegative and any(item < 0.0 for item in numbers):
        errors.append(f"{field}_contains_negative_value")
    return numbers


def _check_sample_means(
    errors: list[str],
    values: list[float] | None,
    samples: Any,
    field: str,
) -> None:
    if values is None or not isinstance(samples, list) or not samples:
        return
    if not all(isinstance(row, list) and len(row) == len(values) for row in samples):
        return
    if not all(_is_number(item) for row in samples for item in row):
        return
    n_samples = len(samples)
    for index, expected in enumerate(values):
        mean = sum(float(row[index]) for row in samples) / n_samples
        if not math.isclose(
            mean,
            expected,
            rel_tol=SAMPLE_MEAN_RTOL,
            abs_tol=SAMPLE_MEAN_ATOL,
        ):
            errors.append(
                f"{field}.sample_mean_mismatch[{index}]:{mean}!={expected}"
            )


def _check_scalar_sample_mean(
    errors: list[str],
    value: Any,
    samples: Any,
    field: str,
) -> None:
    if not _is_number(value) or not isinstance(samples, list) or not samples:
        return
    if not all(_is_number(item) for item in samples):
        return
    mean = sum(float(item) for item in samples) / len(samples)
    if not math.isclose(
        mean,
        float(value),
        rel_tol=SAMPLE_MEAN_RTOL,
        abs_tol=SAMPLE_MEAN_ATOL,
    ):
        errors.append(f"{field}.sample_mean_mismatch:{mean}!={value}")


def _normalized_table_samples(
    samples: Any, n_configs: int | None, dim: int | None
) -> list[list[float]] | None:
    if dim is None or n_configs is None or not isinstance(samples, list):
        return None
    if len(samples) != n_configs:
        return None
    if not all(
        isinstance(row, list)
        and len(row) == dim
        and all(_is_number(item) for item in row)
        for row in samples
    ):
        return None
    return [[float(item) for item in row] for row in samples]


def _normalized_scalar_samples(
    samples: Any, n_configs: int | None
) -> list[float] | None:
    if n_configs is None or not isinstance(samples, list):
        return None
    if len(samples) != n_configs or not all(_is_number(item) for item in samples):
        return None
    return [float(item) for item in samples]


def _jackknife_mean_error(values: list[float]) -> tuple[float, float | None]:
    n_values = len(values)
    if n_values == 0:
        return 0.0, None
    mean = sum(values) / n_values
    if n_values < 2:
        return mean, None
    total = sum(values)
    leave_one_out = [(total - value) / (n_values - 1) for value in values]
    variance = (n_values - 1) / n_values * sum(
        (item - mean) ** 2 for item in leave_one_out
    )
    return mean, math.sqrt(max(variance, 0.0))


def _summarize_table(
    samples: list[list[float]],
    values: list[float],
    field: str,
    warnings: list[str],
) -> dict[str, Any]:
    n_configs = len(samples)
    if n_configs < 2:
        warnings.append(f"{field}.jackknife_requires_at_least_2_configs")
        return {
            "n_configs": n_configs,
            "mean": list(values),
            "jackknife_error": None,
        }
    errors = [
        _jackknife_mean_error([row[index] for row in samples])[1]
        for index in range(len(values))
    ]
    return {
        "n_configs": n_configs,
        "mean": list(values),
        "jackknife_error": errors,
    }


def _summarize_scalar(
    samples: list[float],
    value: float,
    field: str,
    warnings: list[str],
) -> dict[str, Any]:
    n_configs = len(samples)
    if n_configs < 2:
        warnings.append(f"{field}.jackknife_requires_at_least_2_configs")
        return {
            "n_configs": n_configs,
            "mean": value,
            "jackknife_error": None,
        }
    _, error = _jackknife_mean_error(samples)
    return {
        "n_configs": n_configs,
        "mean": value,
        "jackknife_error": error,
    }


def _validate_two_point(
    errors: list[str],
    channel: dict[str, Any],
    name: str,
    n_configs: int | None,
) -> dict[str, Any] | None:
    time = channel.get("time")
    if (
        not isinstance(time, list)
        or len(time) < 2
        or not all(_is_int(item) and item >= 0 for item in time)
        or any(b <= a for a, b in zip(time, time[1:]))
    ):
        errors.append(f"{name}:time_must_be_strictly_increasing_nonnegative_ints_length_ge_2")
        time = None
    values = _check_number_list(
        errors,
        channel.get("values"),
        f"{name}.values",
        len(time) if isinstance(time, list) else None,
    )
    if "errors" in channel:
        _check_number_list(
            errors,
            channel["errors"],
            f"{name}.errors",
            len(time) if isinstance(time, list) else None,
            nonnegative=True,
        )
    if "samples" in channel:
        samples = channel["samples"]
        expected = n_configs
        if not isinstance(samples, list):
            errors.append(f"{name}.samples_must_be_list")
        elif expected is not None and len(samples) != expected:
            errors.append(f"{name}.samples_config_count_mismatch:{len(samples)}!={expected}")
        elif isinstance(time, list):
            for index, row in enumerate(samples):
                _check_number_list(
                    errors,
                    row,
                    f"{name}.samples[{index}]",
                    len(time),
                )
    _check_sample_means(errors, values, channel.get("samples"), name)
    if isinstance(time, list) and values is not None and len(values) == len(time):
        return {
            "time": list(time),
            "values": list(values),
            "samples": _normalized_table_samples(
                channel.get("samples"), n_configs, len(time)
            ),
        }
    return None


def _validate_three_point(
    errors: list[str],
    channel: dict[str, Any],
    name: str,
    n_configs: int | None,
) -> dict[str, Any]:
    t_sep = channel.get("t_sep")
    if not _is_int(t_sep) or t_sep <= 0:
        errors.append(f"{name}.t_sep_must_be_positive_int")
    tau = channel.get("tau")
    if (
        not isinstance(tau, list)
        or not tau
        or not all(_is_int(item) and item >= 0 for item in tau)
        or any(b <= a for a, b in zip(tau, tau[1:]))
    ):
        errors.append(f"{name}.tau_must_be_strictly_increasing_nonnegative_ints")
        tau = None
    elif _is_int(t_sep) and any(item >= t_sep for item in tau):
        errors.append(f"{name}.tau_must_be_less_than_t_sep")
    values = _check_number_list(
        errors,
        channel.get("values"),
        f"{name}.values",
        len(tau) if isinstance(tau, list) else None,
    )
    if "errors" in channel:
        _check_number_list(
            errors,
            channel["errors"],
            f"{name}.errors",
            len(tau) if isinstance(tau, list) else None,
            nonnegative=True,
        )
    if "samples" in channel:
        samples = channel["samples"]
        if not isinstance(samples, list):
            errors.append(f"{name}.samples_must_be_list")
        elif n_configs is not None and len(samples) != n_configs:
            errors.append(f"{name}.samples_config_count_mismatch:{len(samples)}!={n_configs}")
        elif isinstance(tau, list):
            for index, row in enumerate(samples):
                _check_number_list(
                    errors,
                    row,
                    f"{name}.samples[{index}]",
                    len(tau),
                )
    _check_sample_means(errors, values, channel.get("samples"), name)
    ref = channel.get("two_point_ref")
    if ref is not None and not _nonempty_str(ref):
        errors.append(f"{name}.two_point_ref_must_be_nonempty_string")
        ref = None
    return {
        "t_sep": t_sep if _is_int(t_sep) else None,
        "tau": list(tau) if isinstance(tau, list) else [],
        "values": values if values is not None else [],
        "samples": _normalized_table_samples(
            channel.get("samples"),
            n_configs,
            len(tau) if isinstance(tau, list) else None,
        ),
        "two_point_ref": ref,
    }


def _validate_matrix_element(
    errors: list[str],
    channel: dict[str, Any],
    name: str,
    n_configs: int | None,
) -> dict[str, Any]:
    value = channel.get("value")
    if not _is_number(value):
        errors.append(f"{name}.value_must_be_finite_number")
    if "error" in channel:
        if not _is_number(channel["error"]) or float(channel["error"]) < 0.0:
            errors.append(f"{name}.error_must_be_nonnegative_finite_number")
    if "z" in channel and (not _is_int(channel["z"]) or channel["z"] < 0):
        errors.append(f"{name}.z_must_be_nonnegative_int")
    if "t_sep_min" in channel and (
        not _is_int(channel["t_sep_min"]) or channel["t_sep_min"] < 0
    ):
        errors.append(f"{name}.t_sep_min_must_be_nonnegative_int")
    if "samples" in channel:
        samples = channel["samples"]
        if not isinstance(samples, list):
            errors.append(f"{name}.samples_must_be_list")
        elif n_configs is not None and len(samples) != n_configs:
            errors.append(f"{name}.samples_config_count_mismatch:{len(samples)}!={n_configs}")
        elif not all(_is_number(item) for item in samples):
            errors.append(f"{name}.samples_contains_nonfinite_or_nonnumber")
    _check_scalar_sample_mean(errors, value, channel.get("samples"), name)
    return {
        "value": float(value) if _is_number(value) else None,
        "samples": _normalized_scalar_samples(channel.get("samples"), n_configs),
    }


def validate_correlator_data(payload: Any) -> dict[str, Any]:
    """校验关联函数 JSON 数据契约并返回机器可读报告。"""

    errors: list[str] = []
    warnings: list[str] = []
    report: dict[str, Any] = {
        "schema": REPORT_SCHEMA,
        "status": "failed",
        "errors": errors,
        "warnings": warnings,
        "ensemble": {},
        "channel_count": 0,
        "channel_names": [],
        "derived_ratios": {},
        "sample_summaries": {},
        "file_sha256": None,
        "sample_mean_tolerance": {
            "rel": SAMPLE_MEAN_RTOL,
            "abs": SAMPLE_MEAN_ATOL,
        },
        "boundary": (
            "schema and finite-value contract only; does not certify a real lattice "
            "ensemble, nonperturbative QCD matrix element, continuum limit, loop "
            "integral or Haar path-integral measure"
        ),
    }
    if not isinstance(payload, dict):
        errors.append("payload_must_be_object")
        return report
    if payload.get("schema") != DATA_SCHEMA:
        errors.append(f"schema_mismatch:{payload.get('schema')!r}!={DATA_SCHEMA!r}")

    provenance = payload.get("provenance")
    data_origin = None
    if not isinstance(provenance, dict):
        errors.append("provenance_must_be_object")
    else:
        data_origin = provenance.get("data_origin")
        if data_origin not in SUPPORTED_DATA_ORIGINS:
            errors.append(f"provenance.data_origin_invalid:{data_origin!r}")
        if not _nonempty_str(provenance.get("source")):
            errors.append("provenance.source_must_be_nonempty_string")
        if data_origin == "synthetic_fixture":
            warnings.append("synthetic_fixture_is_not_real_ensemble_data")

    ensemble = payload.get("ensemble")
    n_configs: int | None = None
    ensemble_summary: dict[str, Any] = {}
    if not isinstance(ensemble, dict):
        errors.append("ensemble_must_be_object")
    else:
        if not _nonempty_str(ensemble.get("id")):
            errors.append("ensemble.id_must_be_nonempty_string")
        n_configs = ensemble.get("n_configs")
        if not _is_int(n_configs) or n_configs < 1:
            errors.append("ensemble.n_configs_must_be_positive_int")
            n_configs = None
        spacing = ensemble.get("lattice_spacing_fm")
        if not _is_number(spacing) or float(spacing) <= 0.0:
            errors.append("ensemble.lattice_spacing_fm_must_be_positive_finite_number")
        shape = ensemble.get("lattice_shape")
        if (
            not isinstance(shape, list)
            or len(shape) != 4
            or not all(_is_int(item) and item > 0 for item in shape)
        ):
            errors.append("ensemble.lattice_shape_must_be_4_positive_ints")
        if "pion_mass_mev" in ensemble and (
            not _is_number(ensemble["pion_mass_mev"])
            or float(ensemble["pion_mass_mev"]) <= 0.0
        ):
            errors.append("ensemble.pion_mass_mev_must_be_positive_finite_number")
        ensemble_summary = {
            "id": ensemble.get("id"),
            "n_configs": ensemble.get("n_configs"),
            "lattice_spacing_fm": ensemble.get("lattice_spacing_fm"),
            "lattice_shape": shape,
            "data_origin": data_origin,
            "source": provenance.get("source") if isinstance(provenance, dict) else None,
        }

    channels = payload.get("channels")
    two_points: dict[str, dict[str, Any]] = {}
    three_points: list[tuple[str, dict[str, Any]]] = []
    channel_names: list[str] = []
    sample_summaries: dict[str, Any] = {}
    if not isinstance(channels, list) or not channels:
        errors.append("channels_must_be_nonempty_list")
    else:
        for index, channel in enumerate(channels):
            if not isinstance(channel, dict):
                errors.append(f"channels[{index}]_must_be_object")
                continue
            name = channel.get("name")
            if not _nonempty_str(name):
                errors.append(f"channels[{index}].name_must_be_nonempty_string")
                continue
            name = str(name)
            if name in channel_names:
                errors.append(f"channels[{index}].name_duplicate:{name}")
                continue
            channel_names.append(name)
            kind = channel.get("kind")
            if kind == "two_point":
                parsed = _validate_two_point(errors, channel, name, n_configs)
                if parsed is not None:
                    two_points[name] = parsed
                    if parsed["samples"] is not None:
                        sample_summaries[name] = _summarize_table(
                            parsed["samples"], parsed["values"], name, warnings
                        )
            elif kind == "three_point":
                parsed = _validate_three_point(errors, channel, name, n_configs)
                three_points.append((name, parsed))
                if parsed["samples"] is not None and len(parsed["values"]) == len(
                    parsed["tau"]
                ):
                    sample_summaries[name] = _summarize_table(
                        parsed["samples"], parsed["values"], name, warnings
                    )
            elif kind == "matrix_element":
                parsed = _validate_matrix_element(errors, channel, name, n_configs)
                if (
                    parsed["samples"] is not None
                    and parsed["value"] is not None
                ):
                    sample_summaries[name] = _summarize_scalar(
                        parsed["samples"],
                        parsed["value"],
                        name,
                        warnings,
                    )
            else:
                errors.append(f"{name}.kind_invalid:{kind!r}")

    derived_ratios: dict[str, Any] = {}
    for name, three in three_points:
        ref = three["two_point_ref"]
        t_sep = three["t_sep"]
        if ref is None:
            continue
        if ref not in two_points:
            errors.append(f"{name}.two_point_ref_missing:{ref}")
            continue
        two = two_points[ref]
        if t_sep not in two["time"]:
            errors.append(f"{name}.two_point_ref_missing_t_sep:{t_sep}")
            continue
        at_t_sep = two["values"][two["time"].index(t_sep)]
        if at_t_sep == 0.0:
            errors.append(f"{name}.two_point_denominator_zero_at_t_sep:{t_sep}")
            continue
        if len(three["values"]) != len(three["tau"]):
            continue
        ratio_summary = None
        three_samples = three.get("samples")
        two_samples = two.get("samples")
        if three_samples is not None and two_samples is not None:
            two_index = two["time"].index(t_sep)
            denominators = [row[two_index] for row in two_samples]
            if any(value == 0.0 for value in denominators):
                errors.append(
                    f"{name}.ratio_sample_denominator_zero_at_t_sep:{t_sep}"
                )
            else:
                ratio_samples = [
                    [
                        three_samples[index][tau_index] / denominators[index]
                        for tau_index in range(len(three["tau"]))
                    ]
                    for index in range(len(three_samples))
                ]
                ratio_summary = _summarize_table(
                    ratio_samples,
                    [value / at_t_sep for value in three["values"]],
                    f"{name}.ratio",
                    warnings,
                )
        derived_ratios[name] = {
            "two_point_ref": ref,
            "t_sep": t_sep,
            "tau": list(three["tau"]),
            "two_point_at_t_sep": at_t_sep,
            "ratio": [value / at_t_sep for value in three["values"]],
            "sample_summary": ratio_summary,
        }

    report["ensemble"] = ensemble_summary
    report["channel_count"] = len(channel_names)
    report["channel_names"] = channel_names
    report["derived_ratios"] = derived_ratios
    report["sample_summaries"] = sample_summaries
    report["status"] = "verified" if not errors else "failed"
    return report


def validate_correlator_file(
    path: str | Path, expected_sha256: str | None = None
) -> dict[str, Any]:
    """读取 JSON 文件并执行关联函数数据契约校验与可选 SHA-256 认证。"""

    file_path = Path(path)
    try:
        raw_bytes = file_path.read_bytes()
        payload = json.loads(raw_bytes.decode("utf-8"))
    except OSError as exc:
        return {
            "schema": REPORT_SCHEMA,
            "status": "failed",
            "errors": [f"input_read_error:{exc}"],
            "warnings": [],
            "ensemble": {},
            "channel_count": 0,
            "channel_names": [],
            "derived_ratios": {},
            "sample_summaries": {},
            "file_sha256": None,
            "sample_mean_tolerance": {
                "rel": SAMPLE_MEAN_RTOL,
                "abs": SAMPLE_MEAN_ATOL,
            },
            "boundary": "schema, finite-value and provenance contract only",
        }
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        return {
            "schema": REPORT_SCHEMA,
            "status": "failed",
            "errors": [f"input_json_error:{exc}"],
            "warnings": [],
            "ensemble": {},
            "channel_count": 0,
            "channel_names": [],
            "derived_ratios": {},
            "sample_summaries": {},
            "file_sha256": None,
            "sample_mean_tolerance": {
                "rel": SAMPLE_MEAN_RTOL,
                "abs": SAMPLE_MEAN_ATOL,
            },
            "boundary": "schema, finite-value and provenance contract only",
        }
    digest = hashlib.sha256(raw_bytes).hexdigest()
    report = validate_correlator_data(payload)
    report["file_sha256"] = digest
    if expected_sha256 is not None:
        if not _SHA256_RE.match(expected_sha256):
            report["errors"].append("expected_sha256_must_be_64_hex")
            report["status"] = "failed"
        elif digest.lower() != expected_sha256.lower():
            report["errors"].append(
                f"file_sha256_mismatch:{digest}!={expected_sha256}"
            )
            report["status"] = "failed"
    return report


def scope_contract() -> dict[str, Any]:
    """返回有限形式化范围与未形式化物理边界的机器可读声明。"""

    return {
        "schema": SCOPE_SCHEMA,
        "status": "verified",
        "items": [dict(item) for item in _SCOPE_ITEMS],
    }


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument(
        "--input",
        type=Path,
        help="待校验的关联函数 JSON 数据文件",
    )
    group.add_argument(
        "--scope",
        action="store_true",
        help="输出物理范围契约（有限模型与未形式化边界）",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="输出完整 JSON 报告",
    )
    parser.add_argument(
        "--sha256",
        type=str,
        default=None,
        help="可选：期望的数据文件 SHA-256 十六进制摘要（与 --input 配合）",
    )
    args = parser.parse_args(argv)
    if args.scope:
        print(json.dumps(scope_contract(), ensure_ascii=False, indent=2))
        return 0
    if args.sha256 is not None and args.input is None:
        parser.error("--sha256 requires --input")
    report = validate_correlator_file(args.input, args.sha256)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            json.dumps(
                {
                    "status": report["status"],
                    "errors": len(report["errors"]),
                    "warnings": len(report["warnings"]),
                    "channel_count": report["channel_count"],
                    "derived_ratio_count": len(report["derived_ratios"]),
                },
                ensure_ascii=False,
                indent=2,
            )
        )
    return 0 if report["status"] == "verified" else 1


__all__ = [
    "DATA_SCHEMA",
    "REPORT_SCHEMA",
    "SCOPE_SCHEMA",
    "SUPPORTED_DATA_ORIGINS",
    "main",
    "scope_contract",
    "validate_correlator_data",
    "validate_correlator_file",
]

if __name__ == "__main__":  # pragma: no cover - CLI entry
    raise SystemExit(main())
