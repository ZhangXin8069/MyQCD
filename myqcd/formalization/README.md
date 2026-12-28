# myqcd.formalization — Lean 4 格点 QCD 推导链与数值数据契约

本目录把 Lean 4 形式化作为 `myqcd` 的正式功能，覆盖以下格点 QCD 推导链：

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
5. **顺序源构造与重子/核子 3pt**：定义有限矩阵顺序传播子 `Σ = S Γ S`，证明
   左右辅助 Dirac 方程 `D Σ = Γ S`、`Σ D = S Γ`、辅助方程解唯一性以及连通 3pt
   的顺序迹等价；定义蒸馏 perambulator 与广义 perambulator，形式化重子 3pt
   蒸馏迹 `Tr[Φ_B J Φ_A γ5 τ† γ5]` 的循环不变性、重子 2pt 两个 `u` 夸克交换项
   的反号，三色 Levi-Civita 张量的反对称、循环与平方归一化 `∑ ε² = 6`，其
   行列式变换 `∑_{abc} ε_{abc} U_{ai}U_{bj}U_{ck} = det(U) ε_{ijk}`，三夸克
   颜色单态收缩 `∑ ε v₁v₂v₃` 的交换反对称与全同消失，以及正宇称/手征投影
   算符的幂等、分解与正交性。
6. **有限系综、有限群 Haar 平均、连续外推、高斯/蝌蚪/Feynman 参数积分与重组化
   矩阵元**：定义有限样本系综平均并证明常数、加法、减法与真空减除协方差恒等式；
   证明 `ZMod 3` 与任意有限群上 Haar 平均的平移/左右乘不变性与归一化；证明
   `c₀ + c₁ a²` 在 `a → 0` 时的 `Tendsto` 极限；形式化重组化矩阵元
   `M^R = Z M^bare` 与 3pt/2pt 比值的代数关系、一维 Euclidean 高斯积分
   `∫ dx exp(-b x²) = √(π/b)`、一维标量单圈蝌蚪积分 `∫ dp (p² + m²)⁻¹ = π/|m|`
   及其有限截断 `∫_{-L}^{L} dp (p² + m²)⁻¹ = 2 arctan(L/m)/m` 与 `L→∞` 极限，
   以及实区间 Feynman 参数恒等式 `∫₀¹ dt (tA + (1-t)B)⁻² = 1/(AB)`。

证明共 6 阶段 59 条定理，全部通过 Lean `#latex_export` 同步导出到
`lattice_chain.tex`；`collectAxioms` 审计显示有限 `decide` 定理无额外公理，
其余为标准公理 `propext`、`Classical.choice`、`Quot.sound`。

## 数值数据契约与物理范围

`data_contract.py` 提供 `validate_correlator_data()`、`validate_correlator_file()`
和 `scope_contract()`：

- 关联函数 JSON 必须匹配 `myqcd-lattice-correlator-data-contract-v1`，包含
  `provenance`、`ensemble` 与 `channels`；校验有限值、四维格点形状、严格递增时间轴、
  样本配置数、样本均值一致性、非负误差，计算样本 mean/jackknife 误差摘要（含
  `three_point/two_point` 比值样本摘要）与比值派生量；文件入口支持 `--sha256 <hex>`
  校验期望文件摘要；
- `provenance.data_origin` 必须标记为 `real_ensemble`、`synthetic_fixture` 或
  `derived`；合成样本会给出警告，契约不认证其物理来源；
- `scope_contract()` 逐项列出有限形式化模型、仅契约项与未形式化边界；完整非微扰 QCD
  矩阵元、QCD 连续极限、完整圈积分和 SU(3) Haar 测度路径积分仍标记为
  `not_formalized`；有限群 `ZMod 3` 平均、一维高斯/蝌蚪积分与实区间 Feynman 参数
  恒等式只作为显式声明的有限代理，本契约不把代理提升为完整 QCD 结论。

```bash
python -m myqcd.formalization.data_contract --input data.json --json
python -m myqcd.formalization.data_contract --input data.json --sha256 <hex>
python -m myqcd.formalization.data_contract --scope
```

## 来源

- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:373-400`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:225-240`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:266-315`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:322-365`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/refer/docs/格点QCD蒸馏方法解析.tex:154-228`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的维克收缩与傅里叶变换.tex:74-94`
- `refer/git-rep/PyQCD/refer/docs/胶子PDF连续极限.tex:204-211`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:91-162`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858`

## 复现

```bash
export PATH="/home/zhangxin/miniforge3/envs/lean4/bin:$PATH"
cd /path/to/mathlib-project     # lean-toolchain v4.33.0 + mathlib v4.33.0
lake env lean /home/zhangxin/MyQCD/myqcd/formalization/lattice_chain.lean
# 自动写出 myqcd/formalization/lattice_chain.tex
python -m myqcd.formalization --root /home/zhangxin/MyQCD --json
python -m myqcd.formalization.data_contract --input /path/to/data.json --json
```

## 边界

证明是有限维矩阵代数、谱模型、有限样本/有限群代理、`O(a²)` 连续外推模型、投影
算符代数以及一维高斯/蝌蚪/Feynman 参数积分代理；`data_contract` 只校验数值 JSON
结构、有限性、样本均值与可选文件摘要，不认证真实系综数据，也不声称验证完整非微扰
QCD 矩阵元、完整 QCD 连续极限、完整四维圈积分或 SU(3) Haar 测度路径积分；Clover
项采用文献四路径定义，但 `a` 为零时的物理归一化需调用方保证。
