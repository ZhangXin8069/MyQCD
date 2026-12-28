# myqcd.formalization — Lean 4 格点 QCD 推导链

本目录把 Lean 4 形式化作为 `myqcd` 的正式功能，覆盖用户要求的格点 QCD 推导链：

1. **组态 → 场强张量**：`lattice_chain.lean` 中定义规范链接组态、有符号路径乘积、
   plaquette、Clover 项与反对称场强张量；证明路径端点变换公式、plaquette/Clover/
   场强协变、场强反对称、场强与 Wilson 圈迹的规范不变性。
2. **组态 → 传播子**：将传播子定义为 Dirac 算符矩阵的双侧逆，证明双侧逆唯一性、
   Dirac 方程求解、`γ5`-Hermiticity `γ5 S γ5 = Sᴴ` 与传播子两点函数定义无关性。
3. **中间量 → 2pt → 有效质量**：定义单态/两态谱表示、夸克两点函数、Wilson 圈两点
   函数与有效质量 `m_eff(t) = -(1/δt) ln(C(t+δt)/C(t))`；证明振幅缩放不变性、单态
   有效质量精确等于能量，以及激发态振幅为零时两态模型回到基态能量。
4. **3pt（连通图与非连通图）→ 裸矩阵元**：定义介子连通/非连通三点函数的 Wick
   收缩（源-流-汇传播子矩阵组成的迹、闭合夸克环迹乘两点迹）与总分解；证明
   非连通项因子化、环迹为零时非连通项消失；以比值法定义裸矩阵元并证明公共
   因子相消、单态谱表示与两态基态极限下精确提取裸矩阵元；同时形式化双态拟合
   跃迁项 `c₀ + c₁[e^{-ΔE(t_sep-τ)} + e^{-ΔE τ}]` 与胶子非连通真空减除恒等式。

证明共 4 阶段 26 条定理，全部通过 Lean `#latex_export` 同步导出到
`lattice_chain.tex`，并使用 `collectAxioms` 审计为标准公理 `propext`、
`Classical.choice`、`Quot.sound`。

Lean 源文件中的 `#latex_export` 命令读取 Lean 环境中的定理类型与 `collectAxioms`
结果，自动生成同目录 `lattice_chain.tex`；该 `.tex` 经 XeLaTeX 编译通过。`myqcd.formalization`
提供 `audit_formalization()` 检查资产、定理名、LaTeX 同步与 `refer/` 来源路径。

## 来源

- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90,107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249,380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858`

## 复现

```bash
export PATH="/home/zhangxin/miniforge3/envs/lean4/bin:$PATH"
cd /path/to/mathlib-project     # lean-toolchain v4.33.0 + mathlib v4.33.0
lake env lean /home/zhangxin/MyQCD/myqcd/formalization/lattice_chain.lean
# 自动写出 myqcd/formalization/lattice_chain.tex
python -m myqcd.formalization --root /home/zhangxin/MyQCD --json
```

## 边界

证明是有限维矩阵代数/谱模型代理，不声称验证真实系综、非微扰矩阵元、连续极限、
完整圈积分或 Haar 测度路径积分；Clover 项采用文献四路径定义，但 `a` 为零时的
物理归一化需调用方保证。
