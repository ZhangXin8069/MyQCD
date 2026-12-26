"""胶子短距 OPE、ratio 核与 RGR/LRR 吸收测试。"""

from __future__ import annotations

import math

import pytest
import sympy as sp

from myqcd import gluon_matching as gm


def _f(value) -> float:
    return float(sp.N(sp.sympify(value)))


def test_short_distance_log_natural_scale_and_zero() -> None:
    z_fm = 0.15
    mu_i = gm.rgr_natural_scale(z_fm)
    assert abs(_f(gm.short_distance_log(z_fm, mu_i))) < 1e-12
    with pytest.raises(ValueError):
        gm.short_distance_log(0.0, 2.0)
    with pytest.raises(ValueError):
        gm.short_distance_log(0.15, 0.0)


def test_local_spin2_projection_identities() -> None:
    alpha = 0.296
    L_z = 0.83
    T = gm.local_spin2_coefficients("T", alpha, L_z)
    S = gm.local_spin2_coefficients("S", alpha, L_z)
    TS = gm.local_spin2_coefficients("T-S", alpha, L_z)
    assert sp.simplify(TS["C_g"] - (T["C_g"] + S["C_g"]) / 2) == 0
    assert abs(_f(TS["C_sigma"] - (T["C_sigma"] + S["C_sigma"]) / 2)) < 1e-14
    assert sp.simplify(
        gm.local_spin2_coefficients("T_U", alpha, L_z)["C_g"] - T["C_g"]
    ) == 0
    projections = gm.local_tensor_projections(sp.Rational(1, 2), sp.Rational(1, 5))
    assert sp.simplify(
        projections["D_T"] + projections["D_S"] - projections["D_T_plus_S"]
    ) == 0
    assert sp.simplify(
        projections["D_T"] - projections["D_S"] - projections["D_T_minus_S"]
    ) == 0
    with pytest.raises(ValueError):
        gm.local_spin2_coefficients("boom", alpha, L_z)


def test_local_scalar_ope_and_zms() -> None:
    alpha = 0.296
    L_z = 1.1
    scalar = gm.local_scalar_coefficients(alpha, L_z)
    assert sp.simplify(
        scalar["C_g"] - (1 + gm.agl_alpha_factor(alpha) * 3 * (sp.Rational(9, 2) - 2 * L_z))
    ) == 0
    X_g, X_sigma, Y_g, Y_m = 0.5, 0.02, 0.3, 0.04
    ts = gm.local_spin2_coefficients("T-S", alpha, L_z)
    h_ts = gm.local_short_distance_ope(
        "T-S", alpha, L_z, X_g, X_sigma, Y_g, Y_m
    )
    assert sp.simplify(
        h_ts - sp.Rational(4, 3) * (ts["C_g"] * X_g + ts["C_sigma"] * X_sigma)
    ) == 0
    h_t = gm.local_short_distance_ope("T", alpha, L_z, X_g, X_sigma, Y_g, Y_m)
    t = gm.local_spin2_coefficients("T", alpha, L_z)
    expected_t = (
        sp.Rational(2, 3) * (t["C_g"] * X_g + t["C_sigma"] * X_sigma)
        + sp.Rational(1, 6) * scalar["C_g"] * Y_g
        + 2 * scalar["C_m"] * Y_m
    )
    assert sp.simplify(h_t - expected_t) == 0
    z_norm = gm.local_zms_reference(
        "T-S", alpha, L_z, X_g=X_g, X_sigma=X_sigma, normalized=True
    )
    z_abs = gm.local_zms_reference(
        "T-S", alpha, L_z, X_g=X_g, X_sigma=X_sigma, normalized=False
    )
    assert sp.simplify(
        z_norm - (ts["C_g"] + ts["C_sigma"] * (sp.Rational(X_sigma) / sp.Rational(X_g)))
    ) == 0
    assert sp.simplify(z_abs - h_ts) == 0
    projections = gm.local_tensor_projections(X_g, Y_g)
    assert sp.simplify(z_norm - z_abs / projections["D_T_minus_S"]) == 0
    z_t = gm.local_zms_reference(
        "T", alpha, L_z, X_g=X_g, X_sigma=X_sigma, Y_g=Y_g, Y_m=Y_m
    )
    assert sp.simplify(z_t - h_t / projections["D_T"]) == 0
    with pytest.raises(ZeroDivisionError):
        gm.local_zms_reference("T-S", alpha, L_z, X_g=0)


def test_local_mixing_factors() -> None:
    out = gm.local_mixing_factors(0.4, 0.2, 0.5, 0.2)
    assert _f(out["zeta_eff_T"]) == pytest.approx((4 * 0.4 + 0.2) / (4 * 0.5 + 0.2))
    assert _f(out["zeta_eff_S"]) == pytest.approx((-4 * 0.4 + 0.2) / (-4 * 0.5 + 0.2))
    assert _f(out["zeta_eff_T_minus_S"]) == pytest.approx(0.4 / 0.5)
    same = gm.local_mixing_factors(0.5, 0.2, 0.5, 0.2)
    assert all(abs(_f(value) - 1.0) < 1e-15 for value in same.values())
    with pytest.raises(ZeroDivisionError):
        gm.local_mixing_factors(0.4, 0.2, 0.0, 0.2)


def test_short_distance_c0_and_hybrid() -> None:
    value = _f(gm.short_distance_c0(0.15, 2.0, 0.296))
    assert value == pytest.approx(1.4482477114698424, abs=1e-13)
    L_z = _f(gm.short_distance_log(0.15, 2.0))
    a_bar = 0.296 * 3 / (2 * math.pi)
    assert value == pytest.approx(1.0 + a_bar * (5 / 6 * L_z + 8 / 3), abs=1e-13)
    frozen = gm.short_distance_c0(0.25, 2.0, 0.296)
    assert _f(gm.short_distance_c0(0.4, 2.0, 0.296, zs_fm=0.25)) == pytest.approx(
        _f(frozen), abs=1e-14
    )
    assert _f(gm.short_distance_c0(0.0, 2.0, 0.296)) == 1.0
    assert _f(gm.short_distance_c0(-0.15, 2.0, 0.296)) == pytest.approx(value)
    with pytest.raises(ValueError):
        gm.short_distance_c0(0.15, 2.0, 0.296, zs_fm=0.0)


def test_normalized_endpoint_factor() -> None:
    alpha = 0.31
    L_f = 1.27
    a_s = alpha / (4 * math.pi)
    b1 = 3.0 * L_f
    cl2 = 1.0149416064096536
    li2_quarter = 0.2676526390827326
    b2 = (
        (7 / 3 * 9 - 2 / 3 * 3 * 0.5 * 3) * L_f**2
        + (9 * (34 / 9 - 2 * math.pi**2 / 3) - 26 / 9 * 3 * 0.5 * 3) * L_f
        + 9
        * (
            196 / 27
            + math.pi
            - math.pi**2 / 6
            - 4 * math.pi / 3 * cl2
            + (72 + 2 * math.pi**2 / 3) * math.log(2)
            - 10 / 3 * math.log(2) ** 2
            - 123 / 2 * math.log(3)
            + 4 * li2_quarter
        )
        - 3 * 0.5 * 3 / 27 * (89 + 3 * math.pi**2)
    )
    kg = 1 - 2 * a_s * b1 + a_s**2 * (3 * b1**2 - 2 * b2)
    assert _f(gm.normalized_endpoint_factor(alpha, L_f)) == pytest.approx(kg, abs=1e-12)
    j1, j2 = 0.4, -0.7
    expected = (
        1 + a_s * (j1 - 2 * b1) + a_s**2 * (j2 + 3 * b1**2 - 2 * b2 - 2 * b1 * j1)
    )
    assert _f(gm.normalized_endpoint_factor(alpha, L_f, j1, j2)) == pytest.approx(
        expected, abs=1e-13
    )
    with pytest.raises(ValueError):
        gm.normalized_endpoint_factor(alpha, L_f, order=3)


def test_ratio_kernel_and_coordinate_literals() -> None:
    q_gev, mu_gev = 1.7, 2.0
    xi = 0.35
    q2 = (xi * xi - xi + 1) ** 2
    p_j = -36 * xi**4 + 72 * xi**3 - 78 * xi**2 + 32 * xi - 3
    expected = (
        2 * q2 / (1 - xi) * math.log(4 * q_gev**2 * xi * (1 - xi) / mu_gev**2)
        + p_j / (6 * (1 - xi))
    )
    assert _f(gm.ratio_kernel(xi, q_gev, mu_gev)) == pytest.approx(expected, abs=1e-14)
    u, L_z = 0.37, 1.4
    q2u = (u * u - u + 1) ** 2
    literal = (
        -2 * q2u / (1 - u) * L_z
        - 4 * (1 + math.log(1 - u)) / (1 - u)
        - 4 / 3 * u**3
        + 2 * u**2
        - 2 * u
        + 16 / 3
    )
    assert _f(gm.ratio_kernel_coordinate(u, L_z)) == pytest.approx(literal, abs=1e-14)
    for xi_v in (-2.3, -0.4, 0.35, 2.7):
        log_scale = _f(gm.momentum_scale_log(xi_v, q_gev, mu_gev))
        raw = gm.gluon_momentum_kernel_gg("unpolar_c", xi_v, log_scale, 0.296)
        raw = raw * (2 * math.pi) / (0.296 * 3)
        assert _f(gm.ratio_kernel(xi_v, q_gev, mu_gev)) == pytest.approx(
            _f(2 * raw), abs=2e-13
        )
    raw_coord = gm.gluon_coordinate_kernel_gg("unpolar_c", u, L_z, 0.296)
    raw_coord = raw_coord * (2 * math.pi) / (0.296 * 3)
    assert _f(gm.ratio_kernel_coordinate(u, L_z)) == pytest.approx(
        _f(raw_coord), abs=1e-13
    )
    with pytest.raises(ValueError):
        gm.ratio_kernel(1.0, q_gev, mu_gev)


def test_matching_kernel_values_and_symmetry() -> None:
    alpha = 0.296
    log_scale = 1.37
    prefix = alpha * 3 / (2 * math.pi)
    xi = 2.4
    q2 = (xi * xi - xi + 1) ** 2
    r = 12 * xi**3 - 18 * xi**2 + 28 * xi - 11
    expected = 2 * q2 / (xi - 1) * math.log((xi - 1) / xi) + r / (6 * (xi - 1))
    assert _f(gm.gluon_momentum_kernel_gg("unpolar", xi, log_scale, alpha)) == pytest.approx(
        prefix * expected, abs=1e-14
    )
    xs = 2.3
    plus = gm.gluon_momentum_kernel_gq("unpolar", xs, 0.9, 0.29)
    minus = gm.gluon_momentum_kernel_gq("unpolar", -xs, 0.9, 0.29)
    assert _f(plus - minus) == pytest.approx(0.0, abs=1e-15)
    hel_plus = gm.gluon_momentum_kernel_gq("helicity", xs, 0.9, 0.29)
    hel_minus = gm.gluon_momentum_kernel_gq("helicity", -xs, 0.9, 0.29)
    assert _f(hel_plus + hel_minus) == pytest.approx(0.0, abs=1e-15)
    assert _f(gm.gluon_momentum_kernel_gq("trans1", xs, 0.9, 0.29)) == 0.0
    u, L_z = 0.37, 1.4
    pref_gq = 0.31 * (4 / 3) / (2 * math.pi)
    literal_gq = -(u * u - 2 * u + 2) * L_z + 3 * u**2 - 6 * u + 4
    assert _f(gm.gluon_coordinate_kernel_gq("unpolar", u, L_z, 0.31)) == pytest.approx(
        pref_gq * literal_gq, abs=1e-14
    )
    with pytest.raises(ValueError):
        gm.gluon_momentum_kernel_gg("unpolar", 1.0, log_scale, alpha)
    with pytest.raises(ValueError):
        gm.gluon_coordinate_kernel_gg("unpolar", 0.0, L_z, alpha)


def test_ope_moments_and_ratio_shift() -> None:
    alpha, L_z = 0.296, 1.2
    coef = gm.ope_moment_coefficients("unpolar", 0, alpha, L_z)
    expected = 1 + alpha * 3 / (2 * math.pi) * (
        (-1 + 4 / 2 - 2 / 3 + 2 / 4) * L_z - 2 + 8 - 6 / 2 + 6 / 3 - 4 / 4
    )
    assert _f(coef["C_gg"]) == pytest.approx(expected, abs=1e-14)
    expected_gq = alpha * (4 / 3) / (2 * math.pi) * ((8 * (1 - L_z) + 4) / 6)
    assert _f(coef["C_gq"]) == pytest.approx(expected_gq, abs=1e-14)
    ratio = 0.35
    shift = gm.ratio_moment_shift("unpolar", alpha, L_z, ratio)
    assert _f(shift) == pytest.approx(_f(-coef["C_gq"] * ratio), abs=1e-14)
    ratio_coef = gm.ratio_moment_coefficients("unpolar", 0, alpha, L_z, ratio)
    assert _f(ratio_coef["C_gg"]) == pytest.approx(_f(1 + shift), abs=1e-14)
    ref = gm.ope_moment_coefficients("helicity", 1, alpha, L_z)
    shift_h = gm.ratio_moment_shift("helicity", alpha, L_z, ratio)
    assert _f(shift_h) == pytest.approx(_f(-ref["C_gq"] * ratio), abs=1e-14)
    assert _f(shift_h) == pytest.approx(
        alpha * (4 / 3) / (2 * math.pi) * ratio / 12 * (5 * L_z + 4),
        abs=1e-14,
    )
    with pytest.raises(ValueError):
        gm.ope_moment_coefficients("unpolar", -1, alpha, L_z)


def test_lo_splitting_moments_and_functions() -> None:
    assert _f(gm.lo_splitting_moment("P_qq", 0)) == 0.0
    assert _f(gm.lo_splitting_moment("P_gq", 1)) == pytest.approx(16 / 9)
    assert _f(gm.lo_splitting_moment("P_qg", 1)) == pytest.approx(1 / 6)
    nf = 3
    assert _f(
        gm.lo_splitting_moment("P_gg", 1)
        + 2 * nf * gm.lo_splitting_moment("P_qg", 1)
    ) == pytest.approx(0.0, abs=1e-14)
    assert _f(
        gm.lo_splitting_moment("P_gq", 1) + gm.lo_splitting_moment("P_qq", 1)
    ) == pytest.approx(0.0, abs=1e-14)
    x = 0.37
    assert _f(gm.lo_splitting_function("P_gq", x)) == pytest.approx(
        (4 / 3) * (1 + (1 - x) ** 2) / x, abs=1e-15
    )
    assert _f(gm.lo_splitting_delta("P_qq")) == pytest.approx(2.0)
    assert _f(gm.lo_splitting_delta("P_gg", nf)) == pytest.approx(
        (11 * 3 - 4 * 0.5 * nf) / 6
    )
    with pytest.raises(ValueError):
        gm.lo_splitting_function("P_qq", 1.0)
    with pytest.raises(ValueError):
        gm.lo_splitting_moment("P_gg", 0)


def test_apv_renormalon_sum_and_rgr_evolution() -> None:
    reference = {
        0.296: 0.42695745183955475,
        0.29812517844614284: 0.4272951022972447,
        0.5: 0.30233784822064474,
    }
    for alpha, expected in reference.items():
        assert gm.apv_renormalon_sum(alpha) == pytest.approx(expected, abs=1e-12)
    with pytest.raises(ValueError):
        gm.apv_renormalon_sum(0.3, nf=4)
    evo = gm.singlet_rgr_evolution(0.296, 0.35)
    beta0 = 9.0
    J = 2.0 / beta0 * math.log(0.35 / 0.296)
    assert _f(evo["J"]) == pytest.approx(J, abs=1e-14)
    A_u = sp.Matrix(
        [[sp.Rational(5, 2), sp.Rational(-16, 9)], [-1, sp.Rational(59, 18)]]
    )
    assert sp.simplify(evo["A_U"] - A_u) == sp.zeros(2)
    inverse_product = evo["expm"] * (A_u * (-evo["J"])).exp() - sp.eye(2)
    assert max(abs(complex(sp.N(entry))) for entry in inverse_product) < 1e-12


def test_t_minus_s_rgr_reference_literal() -> None:
    z_fm, mu_gev = 0.15, 2.0
    alpha_mu, alpha_i = 0.296, 0.35
    mu_i = gm.rgr_natural_scale(z_fm)
    z_gev = z_fm / 0.1973269804
    L_z_i = math.log((_f(mu_i) * z_gev) ** 2 / 4) + 2 * 0.5772156649015329
    a_i = alpha_i / (4 * math.pi)
    c = sp.Matrix(
        [[1 + a_i * (5 * L_z_i + 16)], [a_i * (32 - 32 * L_z_i) / 9]]
    )
    w = sp.Matrix([[1], [0.1]])
    evo = gm.singlet_rgr_evolution(alpha_mu, alpha_i)
    expected = _f((c.T * evo["expm"] * w)[0, 0])
    got = gm.t_minus_s_rgr_reference(
        z_fm, mu_gev, alpha_mu, mu_init_gev=mu_i, alpha_s_mu_i=alpha_i,
        X_sigma_over_X_g=0.1,
    )
    assert got == pytest.approx(expected, abs=1e-13)
    apv = gm.apv_renormalon_sum(alpha_i)
    lrr = _f(mu_i) * z_gev * (apv - _f(gm.APV_R_A0) * alpha_i)
    c_lrr = sp.Matrix([[c[0, 0] + lrr], [c[1, 0]]])
    expected_lrr = _f((c_lrr.T * evo["expm"] * w)[0, 0])
    got_lrr = gm.t_minus_s_rgr_reference(
        z_fm, mu_gev, alpha_mu, mu_init_gev=mu_i, alpha_s_mu_i=alpha_i,
        X_sigma_over_X_g=0.1, include_lrr=True,
    )
    assert got_lrr == pytest.approx(expected_lrr, abs=1e-13)
    with pytest.raises(ValueError):
        gm.t_minus_s_rgr_reference(z_fm, mu_gev, alpha_mu, mu_init_gev=mu_i)
