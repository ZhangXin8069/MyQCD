# myqcd.formalization — Lean 4 格点 QCD 推导链与数值数据契约

本目录把 Lean 4 形式化作为 `myqcd` 的正式功能，覆盖以下格点 QCD 推导链：

1. **组态 → 场强张量**：`lattice_chain.lean` 中定义规范链接组态、有符号路径乘积、
   plaquette、Clover 项与反对称场强张量；证明路径端点变换公式、plaquette/Clover/
   场强协变、场强反对称、场强与 Wilson 圈迹的规范不变性。
2. **组态 → 传播子（含时空分块切片）**：将传播子定义为 Dirac 算符矩阵的双侧逆，
   证明双侧逆唯一性、Dirac 方程求解、`γ5`-Hermiticity `γ5 S γ5 = Sᴴ`、传播子
   两点函数定义无关性；使用 Mathlib 非奇异逆证明 `Nonempty (Propagator D) ↔
   D.det ≠ 0` 且 `S = D⁻¹`。进一步按时间指标把矩阵切成 `T × B` 时空块，证明
   块乘法卷积规则、传播子双侧逆的块卷积方程、时间局域 Dirac 算符传播子的逐片
   解耦与显式存在性，把四维有限格点 `Site = Fin 4 → ZMod 3` 显式拆成
   `ZMod 3 × (Fin 3 → ZMod 3)` 并得到格点时间块乘法规则，同时形式化两块矩阵的
   Schur 补显式分块逆。
3. **有限维谱模型 → 2pt/3pt → 有效质量**：定义有限维对角虚时演化矩阵，严格展开
   2pt/3pt 矩阵元的谱分解，证明两态实谱形式（4 项）是该 2×2 矩阵模型的具体实例；
   再定义并证明单态/两态有效质量、振幅缩放不变性与基态恢复。
4. **3pt 矩阵迹模型（连通/非连通）→ 裸矩阵元**：以矩阵迹显式定义介子连通/非连通
   三点函数（有限矩阵 Wick 收缩模型；**不是**从 Grassmann 路径积分推导 Wick 定理），
   证明闭合夸克环迹为零时非连通项消失、比值法裸矩阵元提取、公共因子相消、
   单态与两态基态精确提取。
5. **顺序源构造与重子/核子 3pt**：定义有限矩阵顺序传播子 `Σ = S Γ S`，证明
   左右辅助 Dirac 方程 `D Σ = Γ S`、`Σ D = S Γ`、辅助方程解唯一性以及连通 3pt
   的顺序迹等价；定义蒸馏 perambulator 与广义 perambulator，形式化重子 3pt
   蒸馏迹 `Tr[Φ_B J Φ_A γ5 τ† γ5]` 的循环不变性、重子 2pt 两个 `u` 夸克交换项
   的反号，三色 Levi-Civita 张量的反对称、循环与平方归一化 `∑ ε² = 6`，其
   行列式变换 `∑_{abc} ε_{abc} U_{ai}U_{bj}U_{ck} = det(U) ε_{ijk}`，三夸克
   颜色单态收缩 `∑ ε v₁v₂v₃` 的交换反对称与全同消失，正宇称/手征投影
   算符的幂等、分解与正交性；并构造显式 4×4 DeGrand–Rossi gamma 矩阵，证明
   Clifford 平方/反对易、Hermitian 性、γ5 对角化及显式 4×4 投影算符幂等、正交、
   分解与迹为 2；定义电荷共轭矩阵 `C = γ₂γ₄` 与双夸克顶点 `Cγ₅`，证明其
   反对称、平方为 `-1` 及 `C γᵢᵀ = -γᵢ C` 关系，并形式化三夸克颜色×旋量收缩
   `∑ ε_{abc} S_{αβ} q₁^a_α q₂^b_β q₃^{cμ}`：反对称自旋下交换前两夸克不变、
   对称自旋下交换反号、对称自旋与全同夸克时 Pauli 型消失。
6. **有限系综、有限群 Haar 平均、连续外推、高斯/蝌蚪/Feynman 参数积分与重组化
   矩阵元**：定义有限样本系综平均并证明常数、加法、减法与真空减除协方差恒等式；
   证明 `ZMod 3` 与任意有限群上 Haar 平均的平移/左右乘不变性与归一化；证明
   `c₀ + c₁ a²` 在 `a → 0` 时的 `Tendsto` 极限；形式化重组化矩阵元
   `M^R = Z M^bare` 与 3pt/2pt 比值的代数关系、一维 Euclidean 高斯积分
   `∫ dx exp(-b x²) = √(π/b)`、一维标量单圈蝌蚪积分 `∫ dp (p² + m²)⁻¹ = π/|m|`
   及其有限截断 `∫_{-L}^{L} dp (p² + m²)⁻¹ = 2 arctan(L/m)/m` 与 `L→∞` 极限，
   以及实区间 Feynman 参数恒等式 `∫₀¹ dt (tA + (1-t)B)⁻² = 1/(AB)`。
7. **有限维外代数 Grassmann 模型与四变量高斯 Wick 定理**：用 Mathlib
   `ExteriorAlgebra` 构造 `GrassmannVector n = Fin (2n) → ℂ` 与
   `GrassmannAlgebra n = Λ(ℂ^{2n})`，定义外代数基、顶系数泛函与生成元，证明
   生成元反对易/幂零、满次数外积顶系数的行列式公式和非顶次数零化；在四个
   Grassmann 变量（两对规范配对 `θ₀θ₁`、`θ₂θ₃`）上定义规范化高斯权重与期望
   泛函，证明 `ω(1)=1`、一/三点矩为零、任意线性形式的二点辛协方差与四点
   Pfaffian Wick 展开；并证明一般生成元列表乘积的非满次数零化、规范顶单项式
   顶系数为 1，以及任意 `n` 对规范配对 Grassmann 高斯权重归一化 `ω(1)=1`。
   该模型是显式有限维外代数定理，不是一般 2n 点无限维 Grassmann 路径积分。

证明共 7 阶段 107 条定理/引理，全部通过 Lean `#latex_export` 同步导出到
`lattice_chain.tex`；`collectAxioms` 审计显示有限 `decide` 定理无额外公理，
其余为标准公理 `propext`、`Classical.choice`、`Quot.sound`。审计脚本同时校验
LaTeX 中每条定理的公理审计完整且仅含标准公理。

## 证明强度与边界

- **严格证明的有限维命题**：规范链接协变与迹不变、传播子存在性与行列式刻画、
  传播子时间块卷积与时间局域解耦、`Site` 时间切片等价与 Schur 补分块逆、
  有限维对角能谱的 2pt/3pt 谱展开、两态实谱形式的矩阵实现、有效质量极限、
  三色 Levi-Civita 与三夸克颜色收缩、投影算符代数、电荷共轭 `C`/双夸克 `Cγ₅`
  矩阵关系与三夸克自旋-颜色交换对称性/Pauli 型消失、有限样本协方差、有限群
  Haar 平均、一维高斯/蝌蚪/有限截断积分与实区间 Feynman 参数恒等式。
- **显式有限矩阵模型定义（非 Grassmann 推导）**：连通/非连通 3pt 迹公式、
  顺序传播子 `SΓS`、蒸馏 perambulator、重子蒸馏迹与两个 `u` 夸克的 Wick 组合；
  它们只刻画相应矩阵迹模型的代数性质，不声称从第一性原理路径积分推导 Wick 定理；
  三夸克自旋-颜色部分仅覆盖局域旋量指标收缩与颜色 ε 收缩，不含完整的时空/动量
  分布结构；时间分块模型不包含完整四维 Wilson hopping 解析解。
- **非形式化边界**：真实系综、非微扰 QCD 矩阵元、QCD 连续极限、完整四维圈积分
  与 SU(3) 连续 Haar 测度路径积分保持在有限模型/函数解析代理之外。
- 仅靠定义展开的 `rfl` 定理（非连通因子化、总分解）与重复标量恒等式已从定理
  目录移除，避免把定义重述充作证明。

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
- `refer/git-rep/PyQCD/pyqcd/lattice/_gamma.py:145-176`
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

### 编译 `lattice_chain.tex` 为 PDF

在仓库根目录执行（中间文件放在 `data/tmp/`，最终 PDF 放在 `docs/formalization.pdf`；
该 PDF 是本地生成物，被根 `.gitignore` 的 `*` 白名单规则忽略、不入库）：

```bash
mkdir -p data/tmp/latex-build
xelatex -interaction=nonstopmode -halt-on-error \
  -output-directory data/tmp/latex-build \
  myqcd/formalization/lattice_chain.tex
cp data/tmp/latex-build/lattice_chain.pdf docs/formalization.pdf
git check-ignore -v docs/formalization.pdf   # 应显示被 .gitignore 忽略
```

当前仓库工作区已留下编译好的 `docs/formalization.pdf`（107 条定理，11 页），
供本地查阅；重新生成时使用上述命令即可。

## 边界

证明是有限维矩阵代数、谱模型、有限样本/有限群代理、`O(a²)` 连续外推模型、投影
算符代数以及一维高斯/蝌蚪/Feynman 参数积分代理；`data_contract` 只校验数值 JSON
结构、有限性、样本均值与可选文件摘要，不认证真实系综数据，也不声称验证完整非微扰
QCD 矩阵元、完整 QCD 连续极限、完整四维圈积分或 SU(3) Haar 测度路径积分；Clover
项采用文献四路径定义，但 `a` 为零时的物理归一化需调用方保证。
