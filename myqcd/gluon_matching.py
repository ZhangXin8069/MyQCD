"""胶子短距 OPE、ratio-scheme 匹配核与单态 RGR/LRR 的独立审计模块。

本模块吸收 PyQCD 2026-12-26 检出（提交 ``c3a788c5``，0.5.22）中新增的
``pyqcd/renorm/_gluon_short_distance.py`` 与 ``_gluon_matching.py`` 的
物理公式，并按 MyQCD 约定独立重写；不 import ``refer/``、不复制上游代码。
对应来源记录与吸收边界见 ``docs/absorb_pyqcd_20261226.md``。

约定：
- 真耦合 ``alpha_s``；局域 OPE 系数内部用 ``a_s = alpha_s/(4*pi)``，
  匹配核用 ``alpha_s*C_A/(2*pi)``（gg/坐标 gq）或 ``alpha_s*C_F/(8*pi)``
  （动量 gq 对称化），不要混用两套口径。
- 坐标空间对数 ``L_z = ln(z^2 mu^2 e^{2 gamma_E}/4)``，``z`` 用 fm 输入、
  经 ``HBARC_GEV_FM`` 换成 GeV^-1。
- 动量空间 ``log_scale = ln(4 x^2 P_z^2/mu^2)``。
- 本模块只覆盖解析/有限维代数；不验证真实系综数据、圈积分收敛或非微扰
  TMD/PDF 结论，输出为 SymPy 表达式或数值（由输入类型决定）。
"""

from __future__ import annotations

import math
from typing import Mapping

import sympy as sp

CA = sp.Integer(3)
CF = sp.Rational(4, 3)
TR = sp.Rational(1, 2)
HBARC_GEV_FM = 0.1973269804
EULER_GAMMA = sp.EulerGamma
CL2_PI_OVER_3 = sp.Float("1.01494160640965362502", 25)

APV_N_A = sp.Rational(153, 125)
APV_B_R = sp.Rational(32, 81)
APV_D1 = sp.Rational(-3397, 20736)
APV_R_A0 = APV_N_A * (1 + APV_D1)

RGR_P_TILDE2_NF3 = sp.Matrix(
    [
        [sp.Integer(-1), sp.Rational(16, 9)],
        [sp.Integer(1), sp.Rational(-16, 9)],
    ]
)

_PROJECTION_ALIASES = {
    "T": "T",
    "T_U": "T",
    "T_U ": "T",
    "S": "S",
    "S_U": "S",
    "T-S": "T-S",
    "T_MINUS_S": "T-S",
    "T_U-S_U": "T-S",
    "TS": "T-S",
}

_GG_CHANNELS = (
    "unpolar",
    "unpolar_c",
    "unpolar_tijz",
    "unpolar_zijz",
    "helicity",
    "helicity_tijz",
    "helicity_tijz_minus_ijtz",
    "helicity_zijt_plus_ijtz",
    "helicity_zijz",
    "helicity_tijt",
    "trans1",
    "trans2",
    "trans_zijz",
)

_HELICITY_R = {
    "tijz": lambda u: 5 * u - 2 * u**2,
    "tijz_minus_ijtz": lambda u: 4 - 3 * u + 2 * u**2,
    "zijt_plus_ijtz": lambda u: -4 + 13 * u - 6 * u**2,
    "zijz": lambda u: -2 + 6 * u - 2 * u**2,
    "tijt": lambda u: 2 + 4 * u - 2 * u**2,
}
_HELICITY_N = {
    "tijz": lambda u: -30 * u**3 + 45 * u**2 - 24 * u + 10,
    "tijz_minus_ijtz": lambda u: -42 * u**3 + 69 * u**2 - 36 * u + 10,
    "zijt_plus_ijtz": lambda u: -18 * u**3 + 21 * u**2 - 12 * u + 10,
    "zijz": lambda u: -30 * u**3 + 42 * u**2 - 18 * u + 10,
    "tijt": lambda u: -30 * u**3 + 48 * u**2 - 30 * u + 10,
}
_HELICITY_A = {
    "tijz": lambda u: 2 * u - 1,
    "tijz_minus_ijtz": lambda u: 2 * u - 3,
    "zijt_plus_ijtz": lambda u: 2 * u + 1,
    "zijz": lambda u: 2 * u,
    "tijt": lambda u: 2 * u - 4,
}
_HELICITY_B = {
    "tijz": lambda u: 6 * u**2 - 6 * u + 1,
    "tijz_minus_ijtz": lambda u: 10 * u**2 - 14 * u + 3,
    "zijt_plus_ijtz": lambda u: 2 * u**2 + 2 * u - 1,
    "zijz": lambda u: 8 * u**2 - 6 * u,
    "tijt": lambda u: 8 * u**2 - 14 * u + 4,
}
_HELICITY_GQ_F = {
    "tijz": lambda u: -2 * (1 - u),
    "tijz_minus_ijtz": lambda u: -2 * u * (1 - u),
    "zijt_plus_ijtz": lambda u: -(4 - 2 * u) * (1 - u),
    "zijz": lambda u: -(u + 3) * (1 - u),
    "tijt": lambda u: (1 - u) ** 2,
}


def _sym(value):
    return sp.sympify(value)


def _is_number(value) -> bool:
    return bool(value.is_number)


def _positive(value, name: str):
    expr = _sym(value)
    if _is_number(expr):
        try:
            numeric = float(sp.N(expr))
        except (TypeError, ValueError) as exc:  # pragma: no cover - defensive
            raise ValueError(f"{name} 必须是有限正数") from exc
        if not math.isfinite(numeric) or numeric <= 0.0:
            raise ValueError(f"{name} 必须是有限正数")
    return expr


def _finite(value, name: str):
    expr = _sym(value)
    if _is_number(expr):
        try:
            numeric = float(sp.N(expr))
        except (TypeError, ValueError) as exc:  # pragma: no cover - defensive
            raise ValueError(f"{name} 必须是有限数") from exc
        if not math.isfinite(numeric):
            raise ValueError(f"{name} 必须是有限数")
    return expr


def _zero(expr) -> bool:
    simplified = sp.simplify(_sym(expr))
    if simplified == 0:
        return True
    if simplified.is_number:
        try:
            return abs(complex(sp.N(simplified))) <= 1e-15
        except (TypeError, ValueError):  # pragma: no cover - defensive
            return False
    return False


def _as_float(value) -> float:
    return float(sp.N(_sym(value)))


def projection_key(projection: str) -> str:
    """规范化局部投影名 ``T``/``S``/``T-S``（支持 ``_U`` 等别名）。"""

    key = str(projection).strip()
    if key not in _PROJECTION_ALIASES:
        raise ValueError("projection 必须是 T、S 或 T-S")
    return _PROJECTION_ALIASES[key]


def agl_alpha_factor(alpha_s):
    """返回局域短距 OPE 使用的 ``a_s = alpha_s/(4*pi)``。"""

    return _positive(alpha_s, "alpha_s") / (4 * sp.pi)


def short_distance_log(z_fm, mu_gev):
    """返回局域短距对数 ``L_z = ln(z_gev^2 mu^2 e^{2 gamma_E}/4)``。"""

    z = _finite(z_fm, "z_fm")
    mu = _positive(mu_gev, "mu_gev")
    if _is_number(z) and _zero(z):
        raise ValueError("L_z 在 z=0 处发散")
    z_gev_inv = sp.Abs(z) / HBARC_GEV_FM
    return sp.log(z_gev_inv**2 * mu**2 / 4) + 2 * EULER_GAMMA


def local_spin2_coefficients(projection: str, alpha_s, L_z) -> dict[str, sp.Expr]:
    """自旋 2 局域短距系数 ``(C_g^(2), C_sigma^(2))``（NLO）。"""

    key = projection_key(projection)
    a_s = agl_alpha_factor(alpha_s)
    L = _finite(L_z, "L_z")
    if key == "T":
        cg_const, cs_num = 20, 40
    elif key == "S":
        cg_const, cs_num = 12, 24
    else:
        cg_const, cs_num = 16, 32
    return {
        "C_g": 1 + a_s * (5 * L + cg_const),
        "C_sigma": a_s * (cs_num - 32 * L) / 9,
    }


def local_scalar_coefficients(alpha_s, L_z) -> dict[str, sp.Expr]:
    """标量局域 OPE 系数 ``(C_g^(0), C_m^(0))``（NLO）。"""

    a_s = agl_alpha_factor(alpha_s)
    L = _finite(L_z, "L_z")
    return {
        "C_g": 1 + a_s * CA * (sp.Rational(9, 2) - 2 * L),
        "C_m": a_s * CF * (L - sp.Rational(2, 3)),
    }


def local_tensor_projections(X_g, Y_g) -> dict[str, sp.Expr]:
    """静止态局域投影 ``D_T, D_S, D_{T-S}, D_{T+S}``。"""

    X = _finite(X_g, "X_g")
    Y = _finite(Y_g, "Y_g")
    return {
        "D_T": sp.Rational(2, 3) * X + sp.Rational(1, 6) * Y,
        "D_S": -sp.Rational(2, 3) * X + sp.Rational(1, 6) * Y,
        "D_T_minus_S": sp.Rational(4, 3) * X,
        "D_T_plus_S": sp.Rational(1, 3) * Y,
    }


def local_short_distance_ope(
    projection: str,
    alpha_s,
    L_z,
    X_g,
    X_sigma=0,
    Y_g=0,
    Y_m=0,
):
    """静止态短距 OPE 矩阵元 ``h_A^{OPE}(z, mu)``（NLO）。"""

    key = projection_key(projection)
    spin2 = local_spin2_coefficients(key, alpha_s, L_z)
    scalar = local_scalar_coefficients(alpha_s, L_z)
    xg = _finite(X_g, "X_g")
    xs = _finite(X_sigma, "X_sigma")
    yg = _finite(Y_g, "Y_g")
    ym = _finite(Y_m, "Y_m")
    scalar_part = sp.Rational(1, 6) * scalar["C_g"] * yg + 2 * scalar["C_m"] * ym
    tensor_part = spin2["C_g"] * xg + spin2["C_sigma"] * xs
    if key == "T":
        return sp.Rational(2, 3) * tensor_part + scalar_part
    if key == "S":
        return -sp.Rational(2, 3) * tensor_part + scalar_part
    return sp.Rational(4, 3) * tensor_part


def local_zms_reference(
    projection: str,
    alpha_s,
    L_z,
    X_g=1,
    X_sigma=0,
    Y_g=0,
    Y_m=0,
    normalized: bool = True,
):
    """局域短距参照 ``Z_MS^{abs}`` 或 ``Z_MS^{norm} = h_OPE / D_A``。"""

    key = projection_key(projection)
    h = local_short_distance_ope(
        key, alpha_s, L_z, X_g, X_sigma, Y_g, Y_m
    )
    if not normalized:
        return sp.simplify(h)
    projections = local_tensor_projections(X_g, Y_g)
    denominator_key = {
        "T": "D_T",
        "S": "D_S",
        "T-S": "D_T_minus_S",
    }
    denominator = projections[denominator_key[key]]
    if _zero(denominator):
        raise ZeroDivisionError("局域分母 D_A 为零")
    return sp.simplify(h / denominator)


def local_mixing_factors(
    X_g_flowed, Y_g_flowed, X_g, Y_g
) -> dict[str, sp.Expr]:
    """局域混合因子 ``zeta_eff,T/S/T-S``（flowed 与 MSbar 投影之比）。"""

    xf = _finite(X_g_flowed, "X_g_flowed")
    yf = _finite(Y_g_flowed, "Y_g_flowed")
    x = _finite(X_g, "X_g")
    y = _finite(Y_g, "Y_g")
    den_t = 4 * x + y
    den_s = -4 * x + y
    for denominator in (den_t, den_s, x):
        if _zero(denominator):
            raise ZeroDivisionError("局域投影分母为零")
    return {
        "zeta_eff_T": sp.simplify((4 * xf + yf) / den_t),
        "zeta_eff_S": sp.simplify((-4 * xf + yf) / den_s),
        "zeta_eff_T_minus_S": sp.simplify(xf / x),
    }


def _gluon_endpoint_b(alpha_s, L_f, nf=3):
    """GF 端点垂直因子 ``b1,b2``（与 PyQCD ``_nnlo`` 的一致 NLO/NNLO 闭式）。"""

    a_s = agl_alpha_factor(alpha_s)
    L = _finite(L_f, "L_f")
    nf_expr = _finite(nf, "nf")
    b1 = CA * L
    b2 = (
        (sp.Rational(7, 3) * CA**2 - sp.Rational(2, 3) * CA * TR * nf_expr)
        * L**2
        + (
            CA**2 * (sp.Rational(34, 9) - 2 * sp.pi**2 / 3)
            - sp.Rational(26, 9) * CA * TR * nf_expr
        )
        * L
        + CA**2
        * (
            sp.Rational(196, 27)
            + sp.pi
            - sp.pi**2 / 6
            - 4 * sp.pi / 3 * CL2_PI_OVER_3
            + (72 + 2 * sp.pi**2 / 3) * sp.log(2)
            - sp.Rational(10, 3) * sp.log(2) ** 2
            - sp.Rational(123, 2) * sp.log(3)
            + 4 * sp.polylog(2, sp.Rational(1, 4))
        )
        - CA * TR * nf_expr / 27 * (89 + 3 * sp.pi**2)
    )
    return a_s, b1, b2


def normalized_endpoint_factor(
    alpha_s,
    L_f,
    j1=0,
    j2=0,
    order: int = 2,
    nf=3,
):
    """局域归一化梯度流端点因子 ``K_norm = zeta_eff / zeta_U``。

    ``j1, j2`` 是显式输入的局部混合展开系数；``order`` 只支持 1 或 2。
    """

    if order not in (1, 2):
        raise ValueError("order 必须是 1 或 2")
    a_s, b1, b2 = _gluon_endpoint_b(alpha_s, L_f, nf)
    j1s = _finite(j1, "j1")
    j2s = _finite(j2, "j2")
    value = 1 + a_s * (j1s - 2 * b1)
    if order == 2:
        value += a_s**2 * (
            j2s + 3 * b1**2 - 2 * b2 - 2 * b1 * j1s
        )
    return value


def short_distance_c0(z_fm, mu_gev, alpha_s, zs_fm=None):
    """胶子 ratio 方案短距系数 ``C_0 = 1 + alpha_s C_A/(2*pi) * c_0``。"""

    alpha = _positive(alpha_s, "alpha_s")
    mu = _positive(mu_gev, "mu_gev")
    z = _finite(z_fm, "z_fm")
    a_bar = alpha * CA / (2 * sp.pi)
    z_abs = sp.Abs(z)
    if zs_fm is not None:
        zs = _positive(zs_fm, "zs_fm")
        z_eff = sp.Min(z_abs, zs)
    else:
        z_eff = z_abs
    if _is_number(z_eff) and _zero(z_eff):
        return sp.Integer(1)
    if _is_number(z_eff):
        # 数值路径用精确表达式求值，保留 z=0 约定与 hybrid 冻结语义。
        L = (
            sp.log((_as_float(z_eff) / HBARC_GEV_FM) ** 2 * _as_float(mu) ** 2 / 4)
            + 2 * EULER_GAMMA
        )
        return 1 + _as_float(a_bar) * (sp.Rational(5, 6) * L + sp.Rational(8, 3))
    L = sp.log((z_eff / HBARC_GEV_FM) ** 2 * mu**2 / 4) + 2 * EULER_GAMMA
    return 1 + a_bar * (sp.Rational(5, 6) * L + sp.Rational(8, 3))


def rgr_natural_scale(z_fm, c=1):
    """自然尺度 ``mu_i = c * 2 e^{-gamma_E} / |z_gev^{-1}|``（GeV）。"""

    z = _finite(z_fm, "z_fm")
    c_expr = _positive(c, "c")
    if _is_number(z) and _zero(z):
        raise ValueError("自然尺度在 z=0 处发散")
    return c_expr * 2 * sp.exp(-EULER_GAMMA) * HBARC_GEV_FM / sp.Abs(z)


def _poly_q(x):
    return x**2 - x + 1


def _poly_r(x):
    return 12 * x**3 - 18 * x**2 + 28 * x - 11


def _poly_j(x):
    return -36 * x**4 + 72 * x**3 - 78 * x**2 + 32 * x - 3


def _ratio_piecewise(x, q_gev, mu_gev):
    gt = (
        2 * _poly_q(x) ** 2 / (x - 1) * sp.log((x - 1) / x)
        + _poly_r(x) / (6 * (x - 1))
    )
    mid = (
        2
        * _poly_q(x) ** 2
        / (1 - x)
        * sp.log(4 * q_gev**2 * x * (1 - x) / mu_gev**2)
        + _poly_j(x) / (6 * (1 - x))
    )
    neg = (
        2 * _poly_q(x) ** 2 / (1 - x) * sp.log((1 - x) / (-x))
        + _poly_r(x) / (6 * (1 - x))
    )
    return sp.Piecewise(
        (gt, x > 1),
        (mid, sp.And(x > 0, x < 1)),
        (neg, x < 0),
        (sp.nan, True),
    )


def ratio_kernel(xi, q_gev, mu_gev):
    """项目 ``unpolar_c`` ratio 核括号内函数（不含 alpha_s 与 plus 分布）。"""

    x = _finite(xi, "xi")
    q = _positive(q_gev, "q_gev")
    mu = _positive(mu_gev, "mu_gev")
    if _is_number(x) and (_zero(x) or _zero(x - 1)):
        raise ValueError("ratio 核在 xi=0 或 xi=1 处无定义")
    return sp.simplify(_ratio_piecewise(x, q, mu))


def ratio_kernel_coordinate(u, L_z):
    """坐标空间 ``unpolar_c`` ratio 核括号内函数（``0<u<1``）。"""

    x = _finite(u, "u")
    L = _finite(L_z, "L_z")
    if _is_number(x) and (_as_float(x) <= 0 or _as_float(x) >= 1):
        raise ValueError("坐标核定义域要求 0 < u < 1")
    q2 = _poly_q(x) ** 2
    return (
        -2 * q2 / (1 - x) * L
        - 4 * (1 + sp.log(1 - x)) / (1 - x)
        - sp.Rational(4, 3) * x**3
        + 2 * x**2
        - 2 * x
        + sp.Rational(16, 3)
    )


def hybrid_kernel_addition(xi, q_gev, zs_fm):
    """``C_hybrid = C_ratio + abar * [5/6 (...)]`` 的 Si 附加项。"""

    x = _finite(xi, "xi")
    q = _positive(q_gev, "q_gev")
    zs = _positive(zs_fm, "zs_fm")
    if _is_number(x) and _zero(x - 1):
        raise ValueError("hybrid 附加项在 xi=1 处无定义")
    k = 1 - x
    s_y = q * zs / HBARC_GEV_FM
    return sp.Rational(5, 6) * (
        -1 / sp.Abs(k) + 2 * sp.Si(k * s_y) / (sp.pi * k)
    )


def direct_kernel_delta(q_gev, mu_gev):
    """direct 核相对 ratio 核的 delta 系数 ``(5/6)ln(mu^2/4q^2)+8/3``。"""

    q = _positive(q_gev, "q_gev")
    mu = _positive(mu_gev, "mu_gev")
    return sp.Rational(5, 6) * sp.log(mu**2 / (4 * q**2)) + sp.Rational(8, 3)


def momentum_scale_log(x, pz_gev, mu_gev):
    """动量空间对数 ``ln(4 (x P_z)^2 / mu^2)``。"""

    x_expr = _finite(x, "x")
    pz = _positive(pz_gev, "pz_gev")
    mu = _positive(mu_gev, "mu_gev")
    return sp.log(4 * (x_expr * pz) ** 2 / mu**2)


def _check_channel(channel: str, allowed) -> None:
    if channel not in allowed:
        raise ValueError(f"未知 channel={channel!r}")


def _helicity_key(channel: str):
    if channel == "helicity":
        return "tijz"
    if channel.startswith("helicity_"):
        key = channel[len("helicity_") :]
        if key in _HELICITY_R:
            return key
    return None


def _momentum_log_middle(x, log_scale):
    return log_scale + sp.log((1 - x) / x)


def _gg_momentum_raw(channel, xi, log_scale):
    _check_channel(channel, _GG_CHANNELS)
    x = _finite(xi, "xi")
    L = _finite(log_scale, "log_scale")
    if _is_number(x) and (_zero(x) or _zero(x - 1)):
        raise ValueError("动量空间核在 xi=0 或 xi=1 处无定义")

    def piece(gt, mid, neg):
        return sp.Piecewise(
            (gt, x > 1),
            (mid, sp.And(x > 0, x < 1)),
            (neg, x < 0),
            (sp.nan, True),
        )

    if channel == "unpolar":
        q2 = _poly_q(x) ** 2
        p = 13 - 8 * x - 30 * x**2 + 32 * x**3 - 20 * x**4
        return piece(
            2 * q2 / (x - 1) * sp.log((x - 1) / x)
            + _poly_r(x) / (6 * (x - 1)),
            2 * q2 / (1 - x) * _momentum_log_middle(x, L)
            + p / (6 * (1 - x)),
            2 * q2 / (1 - x) * sp.log((1 - x) / (-x))
            + _poly_r(x) / (6 * (1 - x)),
        )
    if channel == "unpolar_c":
        q2 = _poly_q(x) ** 2
        return piece(
            q2 / (x - 1) * sp.log((x - 1) / x)
            + _poly_r(x) / (12 * (x - 1)),
            q2 / (1 - x) * _momentum_log_middle(x, L)
            + _poly_j(x) / (12 * (1 - x)),
            q2 / (1 - x) * sp.log((1 - x) / (-x))
            + _poly_r(x) / (12 * (1 - x)),
        )
    if channel in ("unpolar_tijz", "unpolar_zijz"):
        q2 = _poly_q(x) ** 2
        outer = _gg_momentum_raw("unpolar_c", x, L)
        if channel == "unpolar_tijz":
            p = -24 * x**4 + 48 * x**3 - 60 * x**2 + 20 * x + 9
        else:
            p = -20 * x**4 + 32 * x**3 - 42 * x**2 + 16 * x + 13
        middle = q2 / (1 - x) * _momentum_log_middle(x, L) + p / (12 * (1 - x))
        return sp.Piecewise((outer, sp.Or(x > 1, x < 0)), (middle, True))
    if channel == "trans1":
        p = 2 * x**4 - 2 * x**3 - 12 * x**2 + 4 * x + 5
        return piece(
            2 * x**2 / (x - 1) * sp.log((x - 1) / x)
            + (2 * x + 1) / (x - 1),
            2 * x**2 / (1 - x) * _momentum_log_middle(x, L)
            + p / (3 * (1 - x)),
            2 * x**2 / (1 - x) * sp.log((1 - x) / (-x))
            + (2 * x + 1) / (1 - x),
        )
    if channel == "trans2":
        outer = _gg_momentum_raw("trans1", x, L)
        middle = 2 * x**2 / (1 - x) * _momentum_log_middle(x, L) + 3 * (1 + x)
        return sp.Piecewise((outer, sp.Or(x > 1, x < 0)), (middle, True))
    if channel == "trans_zijz":
        p = -2 * x**4 + 2 * x**3 - 6 * x**2 - 4 * x + 13
        return piece(
            x**2 / (x - 1) * sp.log((x - 1) / x)
            + (2 * x + 1) / (2 * (x - 1)),
            x**2 / (1 - x) * _momentum_log_middle(x, L)
            + p / (6 * (1 - x)),
            x**2 / (1 - x) * sp.log((1 - x) / (-x))
            + (2 * x + 1) / (2 * (1 - x)),
        )
    hel = _helicity_key(channel)
    if hel is not None:
        pref = 2 * x * (2 * x**2 - 3 * x + 2)
        const = (12 * x**2 - 12 * x + 10) / (3 * (x - 1))
        return piece(
            pref / (x - 1) * sp.log((x - 1) / x) + const,
            pref / (1 - x) * _momentum_log_middle(x, L)
            + _HELICITY_N[hel](x) / (3 * (1 - x)),
            pref / (1 - x) * sp.log((1 - x) / (-x))
            - const,
        )
    raise ValueError(f"未处理的 gg momentum channel={channel!r}")


def gluon_momentum_kernel_gg(channel, xi, log_scale, alpha_s=sp.Rational(296, 1000)):
    """胶子胶子一圈动量空间匹配核（含 ``alpha_s*C_A/(2*pi)``）。"""

    alpha = _positive(alpha_s, "alpha_s")
    return alpha * CA / (2 * sp.pi) * _gg_momentum_raw(
        channel, xi, log_scale
    )


def _gq_momentum_single(channel, xi, log_scale):
    _check_channel(channel, _GG_CHANNELS)
    x = _finite(xi, "xi")
    L = _finite(log_scale, "log_scale")
    if _is_number(x) and (_zero(x) or _zero(x - 1)):
        raise ValueError("动量空间核在 xi=0 或 xi=1 处无定义")
    if channel.startswith("trans"):
        return sp.Integer(0)
    q2 = x**2 - 2 * x + 2

    def piece(gt, mid, neg):
        return sp.Piecewise(
            (gt, x > 1),
            (mid, sp.And(x > 0, x < 1)),
            (neg, x < 0),
            (sp.nan, True),
        )

    if channel in ("unpolar", "unpolar_c", "unpolar_tijz", "unpolar_zijz"):
        if channel == "unpolar":
            c_gt, c_neg = (-2, 1), (2, -1)
            mid_poly = -2 * x + 3
        elif channel == "unpolar_c":
            c_gt, c_neg = (-2, 3), (2, -3)
            mid_poly = -4 * x**2 + 6 * x + 1
        elif channel == "unpolar_tijz":
            c_gt, c_neg = (-2, 1), (2, -1)
            mid_poly = -2 * x**2 + 6 * x - 3
        else:
            c_gt, c_neg = (-2, 5), (2, -5)
            mid_poly = 6 * x - 1
        return piece(
            -2 * q2 * sp.log((x - 1) / x) + c_gt[0] * x + c_gt[1],
            2 * q2 * _momentum_log_middle(x, L) + mid_poly,
            2 * q2 * sp.log((1 - x) / (-x)) + c_neg[0] * x + c_neg[1],
        )
    hel = _helicity_key(channel)
    if hel is not None:
        return piece(
            2 * x * (x - 2) * sp.log((x - 1) / x) + _HELICITY_A[hel](x),
            -2 * x * (x - 2) * _momentum_log_middle(x, L)
            + _HELICITY_B[hel](x),
            2 * x * (2 - x) * sp.log((1 - x) / (-x)) - _HELICITY_A[hel](x),
        )
    raise ValueError(f"未处理的 gq momentum channel={channel!r}")


def gluon_momentum_kernel_gq(channel, xi, log_scale, alpha_s=sp.Rational(296, 1000)):
    """胶子夸克动量空间匹配核（±xi 对称化，前因子 ``alpha_s*C_F/(8*pi)``）。"""

    alpha = _positive(alpha_s, "alpha_s")
    _check_channel(channel, _GG_CHANNELS)
    x = _finite(xi, "xi")
    L = _finite(log_scale, "log_scale")
    if _is_number(x) and (_zero(x) or _zero(sp.Abs(x) - 1)):
        raise ValueError("对称化动量核在 xi=0、±1 处无定义")
    if channel.startswith("trans"):
        return sp.Integer(0)
    plus = _gq_momentum_single(channel, x, L)
    minus = _gq_momentum_single(channel, -x, L)
    value = plus - minus if _helicity_key(channel) is not None else plus + minus
    return alpha * CF / (8 * sp.pi) * value


def _gg_coordinate_raw(channel, u, L_z):
    _check_channel(channel, _GG_CHANNELS)
    x = _finite(u, "u")
    L = _finite(L_z, "L_z")
    if _is_number(x) and (_as_float(x) <= 0 or _as_float(x) >= 1):
        raise ValueError("坐标核定义域要求 0 < u < 1")
    q2 = _poly_q(x) ** 2
    log1 = sp.log(1 - x)
    if channel == "unpolar":
        return (
            -2 * q2 / (1 - x) * L
            - 4 * (1 + log1) / (1 - x)
            - 4 * x**3
            + 6 * x**2
            - 6 * x
            + 8
        )
    if channel == "unpolar_c":
        return (
            -2 * q2 / (1 - x) * L
            - 4 * (1 + log1) / (1 - x)
            - sp.Rational(4, 3) * x**3
            + 2 * x**2
            - 2 * x
            + sp.Rational(16, 3)
        )
    if channel == "unpolar_tijz":
        return (
            -2 * q2 / (1 - x) * L
            - (3 + 4 * log1) / (1 - x)
            + sp.Rational(19, 3)
            - 3 * x
            + 4 * x**2
            - sp.Rational(10, 3) * x**3
        )
    if channel == "unpolar_zijz":
        return (
            -2 * q2 / (1 - x) * L
            - 2 * (1 + 2 * log1) / (1 - x)
            - 4 * x**3
            + 6 * x**2
            - 4 * x
            + 6
        )
    if channel == "trans1":
        return (
            -2 * x**2 / (1 - x) * L
            - 4 * (1 + log1) / (1 - x)
            + sp.Rational(14, 3)
            - sp.Rational(2, 3) * x**3
        )
    if channel == "trans2":
        return (
            -2 * x**2 / (1 - x) * L
            - (3 + 4 * log1) / (1 - x)
            + 5
            - x
        )
    if channel == "trans_zijz":
        return (
            -2 * x**2 / (1 - x) * L
            - 2 * (1 + 2 * log1) / (1 - x)
            + sp.Rational(16, 3)
            - 2 * x
            + sp.Rational(2, 3) * x**3
        )
    hel = _helicity_key(channel)
    if hel is not None:
        return (
            -2 * x**2 * (2 * x**2 - 3 * x + 2) / (1 - x) * L
            - 4 * x * log1 / (1 - x)
            - x**2 * _HELICITY_R[hel](x) / (1 - x)
        ) / x
    raise ValueError(f"未处理的 gg coordinate channel={channel!r}")


def gluon_coordinate_kernel_gg(channel, u, L_z, alpha_s=sp.Rational(296, 1000)):
    """胶子胶子一圈坐标空间匹配核（含 ``alpha_s*C_A/(2*pi)``）。"""

    alpha = _positive(alpha_s, "alpha_s")
    return alpha * CA / (2 * sp.pi) * _gg_coordinate_raw(channel, u, L_z)


def _gq_coordinate_raw(channel, u, L_z):
    _check_channel(channel, _GG_CHANNELS)
    x = _finite(u, "u")
    L = _finite(L_z, "L_z")
    if _is_number(x) and (_as_float(x) <= 0 or _as_float(x) >= 1):
        raise ValueError("坐标核定义域要求 0 < u < 1")
    if channel.startswith("trans"):
        return sp.Integer(0)
    q2 = x**2 - 2 * x + 2
    if channel == "unpolar":
        return -q2 * L + 3 * x**2 - 6 * x + 4
    if channel == "unpolar_c":
        return q2 * (1 - L)
    if channel == "unpolar_tijz":
        return -q2 * L + 2 * x**2 - 2 * x + 1
    if channel == "unpolar_zijz":
        return -q2 * L + 3 * x**2 - 2 * x
    hel = _helicity_key(channel)
    if hel is not None:
        return -x * (2 - x) * L + _HELICITY_GQ_F[hel](x)
    raise ValueError(f"未处理的 gq coordinate channel={channel!r}")


def gluon_coordinate_kernel_gq(channel, u, L_z, alpha_s=sp.Rational(296, 1000)):
    """胶子夸克一圈坐标空间匹配核（含 ``alpha_s*C_F/(2*pi)``）。"""

    alpha = _positive(alpha_s, "alpha_s")
    return alpha * CF / (2 * sp.pi) * _gq_coordinate_raw(channel, u, L_z)


def _harmonic(n, order=1):
    if n < 0:
        raise ValueError("n 必须为非负整数")
    return sp.harmonic(n, order) if order in (1, 2) else sum(
        sp.Rational(1, k**order) for k in range(1, n + 1)
    )


def _check_n(n):
    if isinstance(n, bool) or not isinstance(n, (int, sp.Integer)):
        if getattr(n, "is_integer", False):
            n = int(n)
        else:
            raise ValueError("n 必须为非负整数")
    if n < 0:
        raise ValueError("n 必须为非负整数")
    return int(n)


def ope_moment_coefficients(channel: str, n, alpha_s, L_z) -> dict[str, sp.Expr]:
    """leading-twist OPE 矩系数 ``(C_{n,g/g}, C_{n,g/q})``。"""

    if channel not in ("unpolar", "helicity"):
        raise ValueError("channel 必须是 'unpolar' 或 'helicity'")
    n_int = _check_n(n)
    alpha = _positive(alpha_s, "alpha_s")
    L = _finite(L_z, "L_z")
    n_f = sp.Integer(n_int)
    h1 = _harmonic(n_int, 1)
    h2 = _harmonic(n_int, 2)
    if channel == "unpolar":
        c_gg = 1 + alpha * CA / (2 * sp.pi) * (
            (
                2 * h1
                - 1
                + 4 / (n_f + 2)
                - 2 / (n_f + 3)
                + 2 / (n_f + 4)
            )
            * L
            - 2 * (h1**2 + h2)
            + 4 * h1
            - 2
            + 8 / (n_f + 1)
            - 6 / (n_f + 2)
            + 6 / (n_f + 3)
            - 4 / (n_f + 4)
        )
        c_gq = alpha * CF / (2 * sp.pi) * (
            (n_f**2 + 5 * n_f + 8) * (1 - L) + 4
        ) / ((n_f + 1) * (n_f + 2) * (n_f + 3))
    else:
        c_gg = 1 + alpha * CA / (2 * sp.pi) * (
            (
                2 * h1
                - sp.Rational(1, 2)
                + 2 / (n_f + 1)
                - 2 / (n_f + 2)
                + 4 / (n_f + 3)
            )
            * L
            - 2 * (h1**2 + h2)
            + 3 * h1
            - sp.Rational(3, 2)
            + 3 / (n_f + 1)
            + 3 / (n_f + 2)
            - 2 / (n_f + 3)
        )
        c_gq = -alpha * CF / (2 * sp.pi) * (
            (n_f + 4) / ((n_f + 2) * (n_f + 3)) * L
            + 2 / ((n_f + 1) * (n_f + 2))
        )
    return {"C_gg": c_gg, "C_gq": c_gq}


def ratio_moment_shift(channel: str, alpha_s, L_z, moment_ratio):
    """ratio-scheme 分母的 moment shift ``delta C_{g/g}``。"""

    if channel not in ("unpolar", "helicity"):
        raise ValueError("channel 必须是 'unpolar' 或 'helicity'")
    alpha = _positive(alpha_s, "alpha_s")
    L = _finite(L_z, "L_z")
    ratio = _finite(moment_ratio, "moment_ratio")
    if channel == "unpolar":
        return (
            -alpha
            * CF
            / (2 * sp.pi)
            * ratio
            * (2 - sp.Rational(4, 3) * L)
        )
    return alpha * CF / (2 * sp.pi) * ratio / 12 * (5 * L + 4)


def ratio_moment_coefficients(
    channel: str, n, alpha_s, L_z, moment_ratio
) -> dict[str, sp.Expr]:
    """ratio-scheme 矩系数 ``C^{ratio}_{n,g/g}`` 与 ``C_{n,g/q}``。"""

    if channel not in ("unpolar", "helicity"):
        raise ValueError("channel 必须是 'unpolar' 或 'helicity'")
    base = ope_moment_coefficients(channel, n, alpha_s, L_z)
    ref_n = 0 if channel == "unpolar" else 1
    ref = ope_moment_coefficients(channel, ref_n, alpha_s, L_z)
    shift = ratio_moment_shift(channel, alpha_s, L_z, moment_ratio)
    c_gg = base["C_gg"] - (ref["C_gg"] - 1) + shift
    return {"C_gg": sp.expand(c_gg), "C_gq": base["C_gq"], "delta_gg": shift}


def lo_splitting_function(name: str, x):
    """LO 单态 splitting 正则部分（不含 plus 与 delta）。"""

    if name not in ("P_gg", "P_gq", "P_qg", "P_qq"):
        raise ValueError("name 必须是 P_gg/P_gq/P_qg/P_qq")
    xs = _finite(x, "x")
    if _is_number(xs) and (_as_float(xs) <= 0 or _as_float(xs) >= 1):
        raise ValueError("splitting function 定义域要求 0 < x < 1")
    if name == "P_gg":
        return 2 * CA * (xs / (1 - xs) + (1 - xs) / xs + xs * (1 - xs))
    if name == "P_gq":
        return CF * (1 + (1 - xs) ** 2) / xs
    if name == "P_qg":
        return TR * (xs**2 + (1 - xs) ** 2)
    return CF * (1 + xs**2) / (1 - xs)


def lo_splitting_delta(name: str, nf=3):
    """LO splitting 的 delta(1-x) 系数。"""

    if name not in ("P_gg", "P_gq", "P_qg", "P_qq"):
        raise ValueError("name 必须是 P_gg/P_gq/P_qg/P_qq")
    nf_expr = _finite(nf, "nf")
    if _is_number(nf_expr) and _as_float(nf_expr) < 0:
        raise ValueError("nf 必须非负")
    if name == "P_gg":
        return (11 * CA - 4 * TR * nf_expr) / 6
    if name == "P_qq":
        return sp.Rational(3, 2) * CF
    return sp.Integer(0)


def lo_splitting_moment(name: str, n, nf=3):
    """LO splitting 的 Mellin 矩 ``int_0^1 x^n P(x) dx``（含 plus）。"""

    if name not in ("P_gg", "P_gq", "P_qg", "P_qq"):
        raise ValueError("name 必须是 P_gg/P_gq/P_qg/P_qq")
    n_int = _check_n(n)
    nf_expr = _finite(nf, "nf")
    if _is_number(nf_expr) and _as_float(nf_expr) < 0:
        raise ValueError("nf 必须非负")
    if name == "P_qq":
        return CF * (-_harmonic(n_int, 1) - _harmonic(n_int + 2, 1) + sp.Rational(3, 2))
    if name == "P_qg":
        return TR * (
            2 / (n_int + 3) - 2 / (n_int + 2) + 1 / (n_int + 1)
        )
    if n_int < 1:
        raise ValueError(f"{name} 的 n=0 矩在 x->0 发散")
    if name == "P_gq":
        return CF * (
            2 / n_int - 2 / (n_int + 1) + 1 / (n_int + 2)
        )
    return (
        2
        * CA
        * (
            -_harmonic(n_int + 1, 1)
            + sp.Rational(1, n_int)
            - sp.Rational(1, n_int + 1)
            + sp.Rational(1, n_int + 2)
            - sp.Rational(1, n_int + 3)
        )
        + lo_splitting_delta("P_gg", nf)
    )


def _re_generalized_expint(nu, s):
    """``Re E_nu(-s)`` 的收敛级数实现（``nu`` 非正整数、``s>0``）。"""

    nu_f = float(nu)
    s_f = float(s)
    if not math.isfinite(nu_f) or nu_f <= 0:
        raise ValueError("nu 必须是有限正数")
    if not math.isfinite(s_f) or s_f <= 0:
        raise ValueError("s 必须是有限正数")
    a = 1.0 - nu_f
    if a == 0.0 or (a < 0.0 and a == math.floor(a)):
        raise ValueError("nu 不得为正整数")
    branch = (
        s_f ** (nu_f - 1.0)
        * math.cos(math.pi * (nu_f - 1.0))
        * math.gamma(a)
    )
    total = 1.0 / a
    coeff = 1.0
    n = 0
    while True:
        n += 1
        coeff *= s_f / n
        term = coeff / (a + n)
        total += term
        if n > s_f + 50 and abs(term) <= 1e-17 * max(abs(total), 1.0):
            break
        if n > 10000:
            raise ArithmeticError("generalized exponential integral series 未收敛")
    return branch - total


def apv_renormalon_sum(alpha_s, nf=3):
    """T-S 单态 APV renormalon 主值和 ``S_APV(alpha_s)``（nf=3）。"""

    nf_f = float(sp.N(_sym(nf)))
    if nf_f != 3.0:
        raise ValueError("S_APV 常数仅在 nf=3 参考下给出")
    alpha = _positive(alpha_s, "alpha_s")
    alpha_f = _as_float(alpha)
    beta0 = 11.0 - 2.0 / 3.0 * nf_f
    s = 2.0 * math.pi / (beta0 * alpha_f)
    e1 = _re_generalized_expint(1.0 + float(APV_B_R), s)
    e2 = _re_generalized_expint(float(APV_B_R), s)
    return (
        -(2.0 * math.pi * float(APV_N_A) / beta0)
        * math.exp(-s)
        * (e1 + float(APV_D1) * e2)
    )


def singlet_rgr_evolution(alpha_s_mu, alpha_s_mu_i, nf=3):
    """T-S 单态 RGR 矩阵 ``A_U``、``J`` 与 ``exp(A_U J)``。"""

    nf_f = float(sp.N(_sym(nf)))
    if nf_f != 3.0:
        raise ValueError("P_tilde2 矩阵仅在 nf=3 参考下给出")
    alpha_mu = _positive(alpha_s_mu, "alpha_s_mu")
    alpha_i = _positive(alpha_s_mu_i, "alpha_s_mu_i")
    beta0 = 11 - sp.Rational(2, 3) * 3
    J = 2 / beta0 * sp.log(alpha_i / alpha_mu)
    A_u = sp.Rational(3, 2) * sp.eye(2) - RGR_P_TILDE2_NF3
    expm = sp.simplify((A_u * J).exp())
    return {"A_U": A_u, "J": J, "expm": expm}


def t_minus_s_rgr_reference(
    z_fm,
    mu_gev,
    alpha_s_mu,
    mu_init_gev=None,
    alpha_s_mu_i=None,
    X_sigma_over_X_g=0,
    include_lrr: bool = False,
    scale_c=1,
):
    """T-S 归一化短距参照 ``c(mu_i) exp(A_U J) w``（可含 LRR）。"""

    if alpha_s_mu_i is None:
        raise ValueError("必须提供 alpha_s_mu_i")
    z = _positive(sp.Abs(_finite(z_fm, "z_fm")), "z_fm")
    if _is_number(_finite(z_fm, "z_fm")) and _zero(_finite(z_fm, "z_fm")):
        raise ValueError("z_fm 必须非零")
    mu_target = _positive(mu_gev, "mu_gev")
    alpha_target = _positive(alpha_s_mu, "alpha_s_mu")
    alpha_i = _positive(alpha_s_mu_i, "alpha_s_mu_i")
    if mu_init_gev is None:
        mu_i = rgr_natural_scale(z, c=scale_c)
    else:
        mu_i = _positive(mu_init_gev, "mu_init_gev")
    z_gev = z / HBARC_GEV_FM
    L_z_i = sp.log((mu_i * z_gev) ** 2 / 4) + 2 * EULER_GAMMA
    coef = local_spin2_coefficients("T-S", alpha_i, L_z_i)
    c_g = coef["C_g"]
    if include_lrr:
        apv = apv_renormalon_sum(alpha_i)
        lrr = _as_float(mu_i * z_gev) * (
            apv - float(APV_R_A0) * _as_float(alpha_i)
        )
        c_g = c_g + lrr
    c_vector = sp.Matrix([[c_g], [coef["C_sigma"]]])
    w_vector = sp.Matrix(
        [[sp.Integer(1)], [_finite(X_sigma_over_X_g, "X_sigma_over_X_g")]]
    )
    evo = singlet_rgr_evolution(alpha_target, alpha_i)
    value = (c_vector.T * evo["expm"] * w_vector)[0, 0]
    return _as_float(value)


__all__ = [
    "APV_B_R",
    "APV_D1",
    "APV_N_A",
    "APV_R_A0",
    "CA",
    "CF",
    "CL2_PI_OVER_3",
    "EULER_GAMMA",
    "HBARC_GEV_FM",
    "RGR_P_TILDE2_NF3",
    "TR",
    "agl_alpha_factor",
    "apv_renormalon_sum",
    "direct_kernel_delta",
    "gluon_coordinate_kernel_gg",
    "gluon_coordinate_kernel_gq",
    "gluon_momentum_kernel_gg",
    "gluon_momentum_kernel_gq",
    "hybrid_kernel_addition",
    "local_mixing_factors",
    "local_scalar_coefficients",
    "local_short_distance_ope",
    "local_spin2_coefficients",
    "local_tensor_projections",
    "local_zms_reference",
    "lo_splitting_delta",
    "lo_splitting_function",
    "lo_splitting_moment",
    "momentum_scale_log",
    "normalized_endpoint_factor",
    "ope_moment_coefficients",
    "projection_key",
    "ratio_kernel",
    "ratio_kernel_coordinate",
    "ratio_moment_coefficients",
    "ratio_moment_shift",
    "rgr_natural_scale",
    "short_distance_c0",
    "short_distance_log",
    "singlet_rgr_evolution",
    "t_minus_s_rgr_reference",
]
