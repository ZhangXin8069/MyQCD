"""Jackknife、bootstrap 与有效质量估计（纯标准库）。"""

from __future__ import annotations

import math
import random
from statistics import mean
from typing import Sequence, Tuple


def jackknife_samples(
    samples: Sequence[Sequence[float]],
) -> Tuple[Tuple[float, ...], ...]:
    """返回 leave-one-out 样本。"""

    if len(samples) < 2:
        raise ValueError("jackknife requires at least two samples")
    width = len(samples[0])
    if any(len(sample) != width for sample in samples):
        raise ValueError("all samples must have the same dimension")
    total = tuple(
        sum(sample[index] for sample in samples)
        for index in range(width)
    )
    count = len(samples)
    return tuple(
        tuple(
            (total[index] - sample[index]) / (count - 1)
            for index in range(width)
        )
        for sample in samples
    )


def jackknife_mean(
    samples: Sequence[Sequence[float]],
) -> Tuple[float, ...]:
    """返回 jackknife 均值。"""

    return tuple(
        mean(values)
        for values in zip(*jackknife_samples(samples))
    )


def jackknife_covariance(
    samples: Sequence[Sequence[float]],
) -> Tuple[Tuple[float, ...], ...]:
    """返回 jackknife 协方差 ``(N-1)/N sum (x_i - mean)(x_j - mean)``。

    其中 ``x_i`` 是 leave-one-out 估计，``mean`` 是这些估计的均值。
    """

    if len(samples) < 2:
        raise ValueError("jackknife requires at least two samples")
    width = len(samples[0])
    jackknife = jackknife_samples(samples)
    mean_vector = tuple(
        sum(sample[index] for sample in jackknife) / len(jackknife)
        for index in range(width)
    )
    covariance = [[0.0] * width for _ in range(width)]
    for sample in jackknife:
        residual = tuple(
            sample[index] - mean_vector[index]
            for index in range(width)
        )
        for left in range(width):
            for right in range(width):
                covariance[left][right] += residual[left] * residual[right]
    factor = (len(samples) - 1) / len(samples)
    return tuple(
        tuple(factor * value for value in row)
        for row in covariance
    )


def bootstrap_indices(
    count: int, resamples: int, *, seed: int = 0
) -> Tuple[Tuple[int, ...], ...]:
    """返回确定性的 bootstrap 重采样指标。"""

    if count <= 0 or resamples <= 0:
        raise ValueError("count and resamples must be positive")
    generator = random.Random(seed)
    return tuple(
        tuple(generator.randrange(count) for _ in range(count))
        for _ in range(resamples)
    )


def bootstrap_mean(
    values: Sequence[float],
    resamples: int = 1000,
    *,
    seed: int = 0,
) -> dict[str, float]:
    """返回 bootstrap 均值与标准误。"""

    if not values:
        raise ValueError("values must be nonempty")
    indices = bootstrap_indices(len(values), resamples, seed=seed)
    means = [mean(values[index] for index in draw) for draw in indices]
    average = mean(means)
    variance = sum((value - average) ** 2 for value in means) / len(means)
    return {"mean": average, "stderr": math.sqrt(variance)}


def effective_mass(
    correlator: Sequence[float],
) -> Tuple[float, ...]:
    """返回相邻时间片的 ``log(C(t)/C(t+1))``。"""

    if len(correlator) < 2:
        raise ValueError("correlator needs at least two points")
    masses = []
    for current, following in zip(correlator, correlator[1:]):
        if current <= 0 or following <= 0:
            masses.append(float("nan"))
        else:
            masses.append(math.log(current / following))
    return tuple(masses)


HBARC_GEV_FM = 0.1973269804


def _finite_scalar(value: object, name: str) -> float:
    if isinstance(value, bool):
        raise ValueError(f"{name} 必须是有限数")
    try:
        number = float(value)  # type: ignore[arg-type]
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{name} 必须是有限数") from exc
    if not math.isfinite(number):
        raise ValueError(f"{name} 必须是有限数")
    return number


def _positive_scalar(value: object, name: str) -> float:
    number = _finite_scalar(value, name)
    if number <= 0.0:
        raise ValueError(f"{name} 必须是有限正数")
    return number


def _integer_scalar(value: object, name: str, *, minimum: int = 0) -> int:
    if isinstance(value, bool) or not isinstance(value, int):
        raise ValueError(f"{name} 必须是非负整数")
    if value < minimum:
        raise ValueError(f"{name} 必须不小于 {minimum}")
    return value


def physical_t_separation_interval(
    a_fm: float, tmin_fm: float = 0.0, tmax_fm: float | None = None
) -> tuple[int, int | None]:
    """严格物理时间窗 ``tmin_fm < T*a_fm < tmax_fm`` 的整数端点。

    吸收自 PyQCD ``analysis/_bare_fit.py`` 的纯规则；端点按严格不等式
    逐步校验，避免浮点边界误纳入端点。
    """

    a = _positive_scalar(a_fm, "a_fm")
    tmin_fm_f = _finite_scalar(tmin_fm, "tmin_fm")
    if tmin_fm_f < 0.0:
        raise ValueError("tmin_fm 必须非负")
    tmin = int(math.floor(tmin_fm_f / a) + 1)
    while tmin * a <= tmin_fm_f:
        tmin += 1
    while (tmin - 1) * a > tmin_fm_f:
        tmin -= 1
    if tmax_fm is None:
        return tmin, None
    tmax_fm_f = _finite_scalar(tmax_fm, "tmax_fm")
    if tmax_fm_f <= tmin_fm_f:
        raise ValueError("tmax_fm 必须大于 tmin_fm")
    tmax = int(math.ceil(tmax_fm_f / a) - 1)
    while tmax * a >= tmax_fm_f:
        tmax -= 1
    while (tmax + 1) * a < tmax_fm_f:
        tmax += 1
    if tmax < tmin:
        raise ValueError("物理时间窗内没有整数 T")
    return tmin, tmax


def contiguous_t_windows(t_values: Sequence[int]) -> list[tuple[int, int]]:
    """返回有序整数 ``T`` 列表的全部连续子窗（含单点窗，不补间隙）。"""

    values = list(t_values)
    if not values:
        raise ValueError("t_values 不能为空")
    integers: list[int] = []
    for value in values:
        if isinstance(value, bool):
            raise ValueError("t_values 必须是整数")
        if isinstance(value, int):
            integers.append(value)
        else:
            number = _finite_scalar(value, "t_values")
            if number != math.floor(number):
                raise ValueError("t_values 必须是整数")
            integers.append(int(number))
    if any(right <= left for left, right in zip(integers, integers[1:])):
        raise ValueError("t_values 必须严格递增")
    count = len(integers)
    return [
        (integers[left], integers[right])
        for left in range(count)
        for right in range(left, count)
    ]


def omission_count(common_size: int, candidate_size: int) -> int:
    """相对公共最大域的缺失观测数 ``N_common - N_candidate``。"""

    common = _integer_scalar(common_size, "common_size")
    candidate = _integer_scalar(candidate_size, "candidate_size")
    if candidate > common:
        raise ValueError("candidate_size 不得大于 common_size")
    return common - candidate


def omission_penalized_aic(
    chi2: float, n_params: float, n_omit: float
) -> float:
    """省略惩罚 AIC：``chi2 + 2*k + 2*N_omit``。"""

    chi2_f = float(chi2) if not isinstance(chi2, bool) else float("nan")
    k = _finite_scalar(n_params, "n_params")
    omit = _finite_scalar(n_omit, "n_omit")
    if k < 0.0 or omit < 0.0:
        raise ValueError("n_params 与 n_omit 必须非负")
    return chi2_f + 2.0 * k + 2.0 * omit


def aic_weights(scores: Sequence[float]) -> tuple[float, ...]:
    """有限 AIC 分数的归一化权重 ``exp(-(AIC-min)/2)``。"""

    values = [_finite_scalar(value, "score") if not isinstance(value, (int, float)) or isinstance(value, bool) else float(value) for value in scores]
    finite = [value for value in values if math.isfinite(value)]
    if not finite:
        return tuple(math.nan for _ in values)
    minimum = min(finite)
    raw = [math.exp(-0.5 * (value - minimum)) if math.isfinite(value) else 0.0 for value in values]
    total = sum(raw)
    return tuple(value / total for value in raw)


def complex_fallback_score(std_re: float, std_im: float) -> float:
    """复数外推的 fallback 分数 ``sqrt(SD_Re^2 + SD_Im^2)``。"""

    return math.hypot(float(std_re), float(std_im))


def anchor_index(z_values: Sequence[float], z_cut: float) -> int:
    """返回最大的 ``n`` 使 ``z_values[n] < z_cut``（严格小于）。"""

    z_cut_f = _positive_scalar(z_cut, "z_cut")
    values = [_finite_scalar(value, "z_values") for value in z_values]
    if not values:
        raise ValueError("z_values 不能为空")
    if any(value < 0.0 for value in values):
        raise ValueError("z_values 必须非负")
    if any(right <= left for left, right in zip(values, values[1:])):
        raise ValueError("z_values 必须严格递增")
    hits = [index for index, value in enumerate(values) if value < z_cut_f]
    if not hits:
        raise ValueError("没有满足 z < z_cut 的可用位移")
    return hits[-1]


def adjacent_anchor_factors(
    ratio: Sequence[float | complex], anchor: int
) -> list[float | complex]:
    """相邻商与锚点商 ``A_n = R_n/R_{n-1}``（n≤anchor），否则 ``R_n/R_anchor``。"""

    values = list(ratio)
    if not values:
        raise ValueError("ratio 不能为空")
    anchor_i = _integer_scalar(anchor, "anchor")
    if anchor_i >= len(values):
        raise ValueError("anchor 超出 z 轴")
    result: list[float | complex] = [float("nan")]
    for index in range(1, len(values)):
        numerator = values[index]
        denominator = values[index - 1] if index <= anchor_i else values[anchor_i]
        if isinstance(numerator, complex) or isinstance(denominator, complex):
            if complex(denominator) == 0:
                result.append(complex(float("nan"), 0.0))
            else:
                result.append(complex(numerator) / complex(denominator))
        else:
            if float(denominator) == 0.0:
                result.append(float("nan"))
            else:
                result.append(float(numerator) / float(denominator))
    return result


def reconstruct_adjacent_amplitudes(
    local_amplitude: float | complex,
    factors: Sequence[float | complex],
    anchor: int,
) -> list[float | complex]:
    """由局部幅度与相邻/锚点因子重建幅度链 ``M_n``。"""

    values = list(factors)
    if not values:
        raise ValueError("factors 不能为空")
    anchor_i = _integer_scalar(anchor, "anchor")
    if anchor_i >= len(values):
        raise ValueError("anchor 超出 z 轴")
    result: list[float | complex] = [local_amplitude]
    for index in range(1, len(values)):
        if index <= anchor_i:
            result.append(result[index - 1] * values[index])
        else:
            result.append(result[anchor_i] * values[index])
    return result


def _safe_exp(value: float | complex):
    try:
        return math.exp(value)
    except TypeError:
        import cmath

        return cmath.exp(value)


def symmetric_two_state_ratio(
    tsep: float,
    tau: float,
    c0: float | complex,
    c1: float | complex,
    c2: float | complex,
    delta_e: float,
) -> float | complex:
    """对称展开两态 ratio：``c0 + c1(e^{-δτ}+e^{-δ(T-τ)}) + c2 e^{-δT}``。"""

    T = _finite_scalar(tsep, "tsep")
    tau_f = _finite_scalar(tau, "tau")
    delta = _positive_scalar(delta_e, "delta_e")
    return (
        c0
        + c1 * (_safe_exp(-delta * tau_f) + _safe_exp(-delta * (T - tau_f)))
        + c2 * _safe_exp(-delta * T)
    )


def symmetric_two_state_parameter_count(
    n_z: int = 1, n_components: int = 1, share_gap_across_z: bool = False
) -> int:
    """对称两态模型参数数。"""

    z_count = _integer_scalar(n_z, "n_z", minimum=1)
    components = _integer_scalar(n_components, "n_components", minimum=1)
    if share_gap_across_z:
        return 3 * z_count * components + 1
    return z_count * (3 * components + 1)


def joint_c2_rational_models(
    tsep: float,
    tau: float,
    A0: float | complex,
    E0: float,
    r_overlap: float | complex,
    M: float | complex,
    B: float | complex,
    D: float | complex,
    delta_e: float,
) -> dict[str, float | complex]:
    """联合 C2 与对称有理两态 ratio（共享 ``r, delta``）。"""

    T = _finite_scalar(tsep, "tsep")
    tau_f = _finite_scalar(tau, "tau")
    E0_f = _positive_scalar(E0, "E0")
    delta = _positive_scalar(delta_e, "delta_e")
    exp_dT = _safe_exp(-delta * T)
    denominator = 1 + r_overlap * exp_dT
    if denominator == 0 or not math.isfinite(abs(denominator)):
        raise ValueError("有理两态 ratio 分母为零或非有限")
    c2 = A0 * _safe_exp(-E0_f * T) * denominator
    numerator = (
        M
        + B * (_safe_exp(-delta * tau_f) + _safe_exp(-delta * (T - tau_f)))
        + D * exp_dT
    )
    return {"C2": c2, "ratio": numerator / denominator}


def joint_c2_rational_parameter_count(
    n_components: int = 1, n_z: int = 1, share_across_z: bool = False
) -> int:
    """联合 C2+有理两态参数数。"""

    components = _integer_scalar(n_components, "n_components", minimum=1)
    z_count = _integer_scalar(n_z, "n_z", minimum=1)
    if share_across_z:
        return 4 + 3 * components * z_count
    return 4 + 3 * components


def gap_lattice_from_gev(
    delta_e_gev: float, a_fm: float, hbarc: float = HBARC_GEV_FM
) -> float:
    """``delta = a_fm * DeltaE_GeV / hbarc``。"""

    delta = _finite_scalar(delta_e_gev, "delta_e_gev")
    a = _positive_scalar(a_fm, "a_fm")
    hc = _positive_scalar(hbarc, "hbarc")
    return a * delta / hc


def gap_gev_from_lattice(
    delta_lattice: float, a_fm: float, hbarc: float = HBARC_GEV_FM
) -> float:
    """``DeltaE_GeV = delta * hbarc / a_fm``。"""

    delta = _finite_scalar(delta_lattice, "delta_lattice")
    a = _positive_scalar(a_fm, "a_fm")
    hc = _positive_scalar(hbarc, "hbarc")
    return delta * hc / a


__all__ = [
    "HBARC_GEV_FM",
    "adjacent_anchor_factors",
    "aic_weights",
    "anchor_index",
    "bootstrap_indices",
    "bootstrap_mean",
    "complex_fallback_score",
    "contiguous_t_windows",
    "effective_mass",
    "gap_gev_from_lattice",
    "gap_lattice_from_gev",
    "jackknife_covariance",
    "jackknife_mean",
    "jackknife_samples",
    "joint_c2_rational_models",
    "joint_c2_rational_parameter_count",
    "omission_count",
    "omission_penalized_aic",
    "physical_t_separation_interval",
    "reconstruct_adjacent_amplitudes",
    "symmetric_two_state_parameter_count",
    "symmetric_two_state_ratio",
]
