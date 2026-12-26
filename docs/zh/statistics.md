# 统计

`myqcd.statistics` 仅用标准库实现 jackknife 重采样、确定性 bootstrap 与
有效质量估计。

## Jackknife

对 $N$ 个样本 $x_i$，leave-one-out 估计与均值协方差为

$$
\bar x_{(-i)}=\frac{\sum_j x_j-x_i}{N-1},
\qquad
\widehat{\mathrm{Cov}}
=\frac{N-1}{N}\sum_i
\left(\bar x_{(-i)}-\bar x\right)
\left(\bar x_{(-i)}-\bar x\right)^T.
$$

## Bootstrap 与有效质量

Bootstrap 指标由带种子的 `random.Random` 生成，结果可复现。关联函数的
有效质量为

$$
m_{\mathrm{eff}}(t)=\log\frac{C(t)}{C(t+1)}.
$$

## 复现

```python
import math

from myqcd import statistics

samples = [(1.0, 2.0), (2.0, 4.0), (3.0, 6.0), (4.0, 8.0)]
assert statistics.jackknife_mean(samples) == (2.5, 5.0)
covariance = statistics.jackknife_covariance(samples)
assert covariance[0][0] > 0
assert statistics.bootstrap_indices(4, 5, seed=7) == statistics.bootstrap_indices(4, 5, seed=7)
result = statistics.bootstrap_mean([1.0, 2.0, 3.0, 4.0], 50, seed=3)
assert result["stderr"] >= 0
masses = statistics.effective_mass([math.exp(-t) for t in range(4)])
assert all(abs(mass - 1.0) < 1e-12 for mass in masses)
print(result)
```

## 拟合窗口与 AIC 规则

`myqcd.statistics` 还吸收 PyQCD `fit_bare` 层的确定性拟合窗口规则：严格
物理区间 $t_{\min}<Ta<t_{\max}$、连续 $T$ 子窗、省略惩罚
$\mathrm{AIC}=\chi^2+2k+2N_{\mathrm{omit}}$、归一化 AIC 权重、
相邻/锚点商重建、对称两态模型以及 GeV 与格点能隙换算。

```python
from myqcd import statistics

assert statistics.physical_t_separation_interval(0.1053, 0.6, 1.5) == (6, 14)
windows = statistics.contiguous_t_windows([6, 7, 8])
assert (6, 8) in windows and len(windows) == 6
assert statistics.omission_count(10, 7) == 3
assert statistics.omission_penalized_aic(4.0, 3, 2) == 14.0
weights = statistics.aic_weights([10.0, 12.0, 13.0])
assert abs(sum(weights) - 1.0) < 1e-14
z = [0.0, 0.1, 0.2, 0.3, 0.4]
anchor = statistics.anchor_index(z, 0.25)
assert anchor == 2
ratio = [1.0, 2.0, 4.0, 6.0, 8.0]
factors = statistics.adjacent_anchor_factors(ratio, anchor)
reconstructed = statistics.reconstruct_adjacent_amplitudes(ratio[0], factors, anchor)
assert all(abs(a - b) < 1e-12 for a, b in zip(reconstructed, ratio))
model = statistics.symmetric_two_state_ratio(7.0, 3.0, 0.5, 0.2, -0.05, 0.4)
import math
assert abs(model - (0.5 + 0.2 * (math.exp(-0.4 * 3.0) + math.exp(-0.4 * 4.0)) - 0.05 * math.exp(-0.4 * 7.0))) < 1e-12
print(model)
```

## 比对

| 量 | MyQCD | 标准 |
|---|---|---|
| Jackknife 均值 | leave-one-out 均值 | 相同 |
| 协方差因子 | $(N-1)/N$ | 相同 |
| Bootstrap | 带种子重采样 | 相同 |
| 有效质量 | $\log(C_t/C_{t+1})$ | 相同 |

Jackknife 协方差是**均值**的协方差，不是单个组态的协方差。Bootstrap
不能替代真实系综或连续极限外推。
