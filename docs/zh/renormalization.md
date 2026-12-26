# 重正化

`myqcd` 提供双线性重正化的代数部件：Dirac 投影器、颜色迹、算符量纲与
混合矩阵。它不计算圈积分，也不对真实系综拟合 Z 因子。

## RI/MOM 条件

对截肢顶点 $\Lambda_\Gamma(p)$ 与投影器 $P_\Gamma$，在 $p^2=\mu^2$ 处的
RI/MOM 条件示意为

$$
Z_\Gamma\,
\mathrm{Tr}\left[P_\Gamma\Lambda_\Gamma(p)\right]_{p^2=\mu^2}
=
\mathrm{Tr}\left[P_\Gamma\Lambda_\Gamma^{(0)}(p)\right]_{p^2=\mu^2}.
$$

树级顶点就是 Dirac 矩阵本身。这里使用的投影器是 16 个双线性
$S,P,V_\mu,A_\mu,T_{\mu\nu}$。

## 投影器归一化

| 结构 | 矩阵 | 树级迹 |
|---|---|---|
| $S$ | $1$ | $4$ |
| $P$ | $\gamma_5$ | $4$ |
| $V_\mu$ | $\gamma_\mu$ | $4$ |
| $A_\mu$ | $\gamma_\mu\gamma_5$ | $4$ |
| $T_{\mu\nu}$ | $\sigma_{\mu\nu}$ | $4$ |

在 Euclidean 基中张量基的 Gram 符号为负；投影器归一化必须使用对应的
$g_A$ 因子，不能假定所有迹都是 $+4$。

## 混合矩阵

一组算符 $\mathcal{O}_i$ 的重正化为

$$
\mathcal{O}_i^{R}
=\sum_j Z_{ij}\mathcal{O}_j .
$$

代数层可以检查给定 $Z$ 矩阵可逆、树级 $Z^{(0)}=1$；它不推导圈阶系数。

## 复现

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

## 投影器代数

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

## 胶子短距匹配

`myqcd.gluon_matching` 吸收 PyQCD 0.5.22 引入的代数短距构件：局域
$T/S/T-S$ NLO OPE 系数、$Z_{\mathrm{MS}}^{\mathrm{norm/abs}}$、
ratio 方案系数 $C_0$、`unpolar_c` ratio 核与 LO 单态 splitting 求和规则。
实现采用
$C_0=1+\frac{\alpha_s C_A}{2\pi}\left(\frac56 L_z+\frac83\right)$ 与
$L_z=\log(z^2\mu^2 e^{2\gamma_E}/4)$；局域自旋 2 系数满足
$C_{T-S}=(C_T+C_S)/2$。下面数值检查使用参考点
$z=0.15\,\mathrm{fm}$、$\mu=2\,\mathrm{GeV}$、$\alpha_s=0.296$。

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

## 边界

本包在 `myqcd.gluon_matching` 中包含局域 NLO 短距 OPE 系数、ratio 方案系数与
选定胶子匹配核，但不声称完成完整 RI/MOM 分析：圈积分、带外线旋量的投影器、
非微扰 Z 因子与连续极限外推属于独立任务。
