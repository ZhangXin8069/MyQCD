# Renormalization

`myqcd` provides the algebraic ingredients of bilinear renormalization:
Dirac projectors, color traces, operator dimensions and mixing matrices. It
does not compute loop integrals or fit Z factors to an ensemble.

## RI/MOM condition

For an amputated vertex $\Lambda_\Gamma(p)$ and a projector $P_\Gamma$, the
RI/MOM condition at $p^2=\mu^2$ is schematically

$$
Z_\Gamma\,
\mathrm{Tr}\left[P_\Gamma\Lambda_\Gamma(p)\right]_{p^2=\mu^2}
=
\mathrm{Tr}\left[P_\Gamma\Lambda_\Gamma^{(0)}(p)\right]_{p^2=\mu^2}.
$$

The tree-level vertex is the Dirac matrix itself. The projectors used here
are the 16 bilinears $S,P,V_\mu,A_\mu,T_{\mu\nu}$.

## Projector normalization

| Structure | Matrix | Tree trace |
|---|---|---|
| $S$ | $1$ | $4$ |
| $P$ | $\gamma_5$ | $4$ |
| $V_\mu$ | $\gamma_\mu$ | $4$ |
| $A_\mu$ | $\gamma_\mu\gamma_5$ | $4$ |
| $T_{\mu\nu}$ | $\sigma_{\mu\nu}$ | $4$ |

For the tensor basis the Euclidean Gram sign is negative; the projector
normalization must use the corresponding $g_A$ factor rather than assuming
all traces are $+4$.

## Mixing matrix

A set of operators $\mathcal{O}_i$ renormalizes as

$$
\mathcal{O}_i^{R}
=\sum_j Z_{ij}\mathcal{O}_j .
$$

The algebraic layer can test that a supplied $Z$ matrix is invertible and
that tree-level $Z^{(0)}=1$; it does not derive the loop coefficients.

## Reproduce

```python
import sympy as sp

from myqcd import gamma, operators

assert gamma.dirac_trace(gamma.identity()) == 4
assert gamma.dirac_trace(gamma.gamma5()) == 0
assert gamma.dirac_trace(gamma.gamma(4)) == 0
assert gamma.dirac_trace(gamma.gamma(4) * gamma.gamma(4)) == 4

values = [
    operators.BilinearOperator("O", "u", "u", structure).charge_conjugation_sign
    for structure in ("S", "P", "V4", "A4")
]
assert values == [1, 1, -1, -1]
print(values)
```

## Projector algebra

```python
import sympy as sp

from myqcd import renormalization

for name in renormalization.bilinear_projectors():
    assert sp.simplify(
        renormalization.tree_level_projection(name) - 1
    ) == 0

assert renormalization.z_factor(sp.Integer(2), sp.Integer(4)) == sp.Rational(1, 2)
assert renormalization.mixing_matrix_is_invertible(sp.eye(3))
print(renormalization.projector_table()[:2])
```

## Gluon short-distance matching

`myqcd.gluon_matching` absorbs the algebraic short-distance ingredients
introduced in PyQCD 0.5.22: local $T/S/T-S$ NLO OPE coefficients,
$Z_{\mathrm{MS}}^{\mathrm{norm/abs}}$, the ratio-scheme
coefficient $C_0$, the `unpolar_c` ratio kernel and the LO singlet splitting
sum rules. The implementation uses
$C_0=1+\frac{\alpha_s C_A}{2\pi}\left(\frac56 L_z+\frac83\right)$ and
$L_z=\log(z^2\mu^2 e^{2\gamma_E}/4)$; the local spin-2 coefficients obey
$C_{T-S}=(C_T+C_S)/2$. The numerical checks below use the reference point
$z=0.15\,\mathrm{fm}$, $\mu=2\,\mathrm{GeV}$, $\alpha_s=0.296$.

```python
import sympy as sp

from myqcd import gluon_matching as gm

alpha = sp.Rational(37, 125)
L = sp.Symbol("L")
t = gm.local_spin2_coefficients("T", alpha, L)
s = gm.local_spin2_coefficients("S", alpha, L)
ts = gm.local_spin2_coefficients("T-S", alpha, L)
assert sp.simplify(ts["C_g"] - (t["C_g"] + s["C_g"]) / 2) == 0
c0 = float(sp.N(gm.short_distance_c0(0.15, 2.0, 0.296)))
assert abs(c0 - 1.4482477114698424) < 1e-12
sum_rule = float(sp.N(gm.lo_splitting_moment("P_gg", 1))) + 2 * 3 * float(
    sp.N(gm.lo_splitting_moment("P_qg", 1))
)
assert abs(sum_rule) < 1e-12
print(c0)
```

## Boundary

The package includes local NLO short-distance OPE coefficients, ratio-scheme
coefficients and selected gluon matching kernels in `myqcd.gluon_matching`,
but does not claim a complete RI/MOM analysis: loop integrals, trace
projectors with external spinors, nonperturbative Z factors and continuum
extrapolation are separate tasks.
