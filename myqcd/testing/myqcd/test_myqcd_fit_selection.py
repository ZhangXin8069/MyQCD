"""统计模块吸收的拟合窗口、AIC、锚点与两态模型测试。"""

from __future__ import annotations

import math

import pytest

from myqcd import statistics


def test_physical_interval_strict_bounds() -> None:
    assert statistics.physical_t_separation_interval(0.105, 0.65, 0.90) == (7, 8)
    assert statistics.physical_t_separation_interval(0.0897, 0.65, 0.90) == (8, 10)
    assert statistics.physical_t_separation_interval(0.0775, 0.65, 0.90) == (9, 11)
    assert statistics.physical_t_separation_interval(0.105, 0.65) == (7, None)
    assert statistics.physical_t_separation_interval(0.1, 0.5, 0.9) == (6, 8)
    assert statistics.physical_t_separation_interval(0.1, 0.0, 0.3) == (1, 2)
    with pytest.raises(ValueError):
        statistics.physical_t_separation_interval(0.105, 0.90, 0.65)
    with pytest.raises(ValueError):
        statistics.physical_t_separation_interval(0.105, 0.62, 0.63)
    with pytest.raises(ValueError):
        statistics.physical_t_separation_interval(0.0, 0.65, 0.90)
    with pytest.raises(ValueError):
        statistics.physical_t_separation_interval(0.105, -0.1, 0.90)


def test_contiguous_windows_and_omission() -> None:
    windows = statistics.contiguous_t_windows([7, 8, 10])
    assert len(windows) == 6
    assert windows[0] == (7, 7)
    assert (7, 10) in windows and (8, 10) in windows and (10, 10) in windows
    assert statistics.contiguous_t_windows([5]) == [(5, 5)]
    assert statistics.omission_count(12, 7) == 5
    with pytest.raises(ValueError):
        statistics.contiguous_t_windows([8, 7])
    with pytest.raises(ValueError):
        statistics.contiguous_t_windows([7, 7])
    with pytest.raises(ValueError):
        statistics.contiguous_t_windows([7.5, 8.0])
    with pytest.raises(ValueError):
        statistics.contiguous_t_windows([])
    with pytest.raises(ValueError):
        statistics.omission_count(5, 7)


def test_aic_penalty_weights_and_fallback_score() -> None:
    assert statistics.omission_penalized_aic(10.0, 2, 3) == pytest.approx(20.0)
    weights = statistics.aic_weights([10.0, 12.0, 13.0])
    assert sum(weights) == pytest.approx(1.0, abs=1e-14)
    expected = [math.exp(-value / 2) for value in (0.0, 2.0, 3.0)]
    total = sum(expected)
    for got, want in zip(weights, expected):
        assert got == pytest.approx(want / total, abs=1e-15)
    mixed = statistics.aic_weights([2.0, float("nan"), float("inf")])
    assert mixed[0] == pytest.approx(1.0)
    assert mixed[1:] == (0.0, 0.0)
    none_finite = statistics.aic_weights([float("nan"), float("inf")])
    assert all(math.isnan(value) for value in none_finite)
    stable = statistics.aic_weights([-1e6, -1e6 + 2.0])
    assert stable[1] / stable[0] == pytest.approx(math.exp(-1.0), abs=1e-12)
    assert statistics.complex_fallback_score(3.0, 4.0) == 5.0
    with pytest.raises(ValueError):
        statistics.omission_penalized_aic(1.0, -1, 0)


def test_anchor_index_and_reconstruction() -> None:
    z = [index * 0.1 for index in range(5)]
    anchor = statistics.anchor_index(z, 0.3)
    assert anchor == 2
    assert statistics.anchor_index(z, 0.25) == 2
    assert statistics.anchor_index(z, 0.1) == 0
    ratio = [1.0 + 0.0j, 2.0 + 1.0j, 4.0 + 2.0j, 6.0 + 3.0j, 8.0 + 4.0j]
    factors = statistics.adjacent_anchor_factors(ratio, anchor)
    assert math.isnan(factors[0])
    assert factors[1] == pytest.approx(ratio[1] / ratio[0], abs=1e-15)
    assert factors[2] == pytest.approx(ratio[2] / ratio[1], abs=1e-15)
    assert factors[3] == pytest.approx(ratio[3] / ratio[2], abs=1e-15)
    assert factors[4] == pytest.approx(ratio[4] / ratio[2], abs=1e-15)
    reconstructed = statistics.reconstruct_adjacent_amplitudes(
        ratio[0], factors, anchor
    )
    for got, want in zip(reconstructed, ratio):
        assert got == pytest.approx(want, abs=1e-14)
    scaled = statistics.reconstruct_adjacent_amplitudes(
        2.5 - 0.5j, factors, anchor
    )
    for got, want in zip(scaled, [ (2.5 - 0.5j) * value for value in ratio ]):
        assert got == pytest.approx(want, abs=1e-14)
    with pytest.raises(ValueError):
        statistics.anchor_index([0.1, 0.2], 0.05)
    with pytest.raises(ValueError):
        statistics.adjacent_anchor_factors(ratio, 5)
    with pytest.raises(ValueError):
        statistics.reconstruct_adjacent_amplitudes(ratio[0], factors, 5)


def test_two_state_models_counts_and_gap_conversion() -> None:
    T, tau = 7.0, 3.0
    c0, c1, c2, delta = 0.5, 0.2, -0.05, 0.4
    expected = (
        c0
        + c1 * (math.exp(-delta * (T - tau)) + math.exp(-delta * tau))
        + c2 * math.exp(-delta * T)
    )
    assert statistics.symmetric_two_state_ratio(
        T, tau, c0, c1, c2, delta
    ) == pytest.approx(expected, abs=1e-14)
    assert statistics.symmetric_two_state_parameter_count(1, 1, False) == 4
    assert statistics.symmetric_two_state_parameter_count(1, 2, False) == 7
    assert statistics.symmetric_two_state_parameter_count(3, 1, True) == 10
    assert statistics.symmetric_two_state_parameter_count(2, 2, True) == 13
    out = statistics.joint_c2_rational_models(
        T, tau, A0=2.0, E0=0.5, r_overlap=0.1, M=0.7, B=0.15, D=-0.03, delta_e=delta
    )
    exp_dt = math.exp(-delta * T)
    denominator = 1.0 + 0.1 * exp_dt
    expected_c2 = 2.0 * math.exp(-0.5 * T) * denominator
    expected_ratio = (
        0.7 + 0.15 * (math.exp(-delta * tau) + math.exp(-delta * (T - tau)))
        - 0.03 * exp_dt
    ) / denominator
    assert out["C2"] == pytest.approx(expected_c2, abs=1e-14)
    assert out["ratio"] == pytest.approx(expected_ratio, abs=1e-14)
    assert statistics.joint_c2_rational_parameter_count(1, 1, False) == 7
    assert statistics.joint_c2_rational_parameter_count(2, 3, True) == 22
    delta_lattice = statistics.gap_lattice_from_gev(0.5, 0.1)
    assert delta_lattice == pytest.approx(0.1 * 0.5 / statistics.HBARC_GEV_FM)
    assert statistics.gap_gev_from_lattice(delta_lattice, 0.1) == pytest.approx(0.5)
    with pytest.raises(ValueError):
        statistics.symmetric_two_state_ratio(T, tau, c0, c1, c2, -0.1)
    with pytest.raises(ValueError):
        statistics.joint_c2_rational_models(
            T, tau, A0=1.0, E0=0.5, r_overlap=-1.0, M=0.0, B=0.0, D=0.0, delta_e=0.0
        )
