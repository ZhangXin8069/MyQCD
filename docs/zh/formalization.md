# Lean 4 形式化推导链

`myqcd.formalization` 是 MyQCD 的 Lean 4 正式功能，覆盖以下格点 QCD 推导链：

1. **组态→场强张量**：有限周期规范链接组态、有符号路径乘积、plaquette、
   四路径 Clover 项、反对称场强张量、规范协变与迹不变性；
2. **组态→传播子**：把夸克传播子定义为 Dirac 矩阵的双侧逆，证明唯一性、
   源方程、γ5-Hermiticity 与传播子两点迹的定义无关性；
3. **中间量→两点函数→有效质量**：夸克与 Wilson 圈关联函数的单态/两态谱表示、
   振幅缩放不变性，以及单态有效质量精确等于能量
   $m_{\mathrm{eff}}(t)=E$；
4. **3pt（连通图与非连通图）→裸矩阵元**：介子连通/非连通三点函数的 Wick 收缩
   与总分解、非连通因子化与环迹为零消失、比值法裸矩阵元提取、公共因子相消、
   单态与两态基态精确提取、双态拟合跃迁项以及真空减除恒等式。

## 复现

```python
from myqcd import formalization

report = formalization.audit_formalization()
assert report["status"] == "verified"
assert report["stage_count"] == 4
assert report["theorem_count"] == 26
assert {stage.stage_id for stage in formalization.chain()} == {
    "configuration_to_field_strength",
    "configuration_to_propagator",
    "two_point_and_effective_mass",
    "three_point_and_bare_matrix_elements",
}
print(report["theorem_count"])
```

## 产物与 Lean 生成的 LaTeX

- Lean 源文件：`myqcd/formalization/lattice_chain.lean`；
- Lean 通过 `#latex_export` 命令自动写出 `myqcd/formalization/lattice_chain.tex`，
  定理陈述与 `collectAxioms` 公理审计直接读取 Lean 环境，不人工转写；
- 随包 `.tex` 使用 `fontspec` 与 DejaVu Serif / Droid Sans Fallback 字体，
  经 XeLaTeX 编译通过；
- 命令行审计：`python -m myqcd.formalization --root . --json`。

## 边界

Lean 证明是有限维矩阵代数与谱模型层面的精确命题，不验证真实系综、
非微扰矩阵元、连续极限、完整圈积分或 Haar 测度路径积分。

## 来源引用

- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90,107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249,380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858`
