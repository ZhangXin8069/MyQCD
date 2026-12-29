# Lean 4 形式化推导链

`myqcd.formalization` 是 MyQCD 的 Lean 4 正式功能，覆盖以下格点 QCD 推导链：

1. **组态→场强张量**：有限周期规范链接组态、有符号路径乘积、plaquette、
   四路径 Clover 项、反对称场强张量、规范协变与迹不变性；
2. **组态→传播子（含时空分块切片）**：把夸克传播子定义为 Dirac 矩阵的双侧逆，
   证明唯一性、源方程、γ5-Hermiticity、传播子两点迹的定义无关性；由 Mathlib
   非奇异逆证明传播子存在当且仅当 $\det D\ne 0$，且 $S=D^{-1}$。进一步按时间
   指标把矩阵切成时空块，证明块乘法卷积规则、传播子双侧逆的块卷积方程、时间
   局域 Dirac 算符传播子的逐片解耦与显式存在性，把有限周期格点
   $\mathrm{Site}=\mathrm{Fin}\,4\to\mathbb{Z}/3\mathbb{Z}$ 显式拆成
   $\mathbb{Z}/3\mathbb{Z}\times(\mathrm{Fin}\,3\to\mathbb{Z}/3\mathbb{Z})$
   并得到格点时间块乘法规则，同时形式化两块矩阵的 Schur 补显式分块逆；
3. **有限维谱模型→两点/三点函数→有效质量**：从有限维对角虚时演化矩阵严格展开
   两点与三点矩阵元的谱分解，证明两态实谱形式是该矩阵模型的具体实例；再证明
   夸克与 Wilson 圈关联函数的振幅缩放不变性、单态有效质量精确等于能量
   $m_{\mathrm{eff}}(t)=E$；
4. **3pt 矩阵迹模型（连通/非连通）→裸矩阵元**：以矩阵迹显式定义介子连通/非连通
   三点函数（有限矩阵 Wick 收缩模型，并非从 Grassmann 路径积分推导 Wick 定理），
   证明闭合夸克环迹为零时非连通项消失、比值法裸矩阵元提取、公共因子相消以及
   单态与两态基态精确提取；
5. **顺序源构造与重子/核子 3pt**：有限矩阵顺序传播子 `Σ = S Γ S` 的左右辅助
   Dirac 方程、解唯一性与连通 3pt 的顺序迹等价；蒸馏 perambulator/广义
   perambulator 定义、重子 3pt 蒸馏迹循环不变性、重子 2pt 两个 `u` 夸克交换
   反对称性，三色 Levi-Civita 张量的反对称、循环与平方归一化，其行列式变换
   `∑ ε U U U = det(U) ε`，三夸克颜色单态收缩的交换反对称与全同消失，以及
   正宇称/手征投影算符的幂等、分解和正交性；进一步构造显式 4×4 DeGrand–Rossi
   gamma 矩阵并证明 Clifford 平方/反对易、Hermitian 性、γ₅ 对角化及显式 4×4
   正宇称/手征投影算符的幂等、正交、分解与迹为 2；进一步定义电荷共轭矩阵
   $C=\gamma_2\gamma_4$ 与双夸克顶点 $C\gamma_5$，证明二者反对称、平方为 $-1$
   及 $C\gamma_i^T=-\gamma_i C$ 关系，并形式化三夸克颜色×旋量收缩
   $\sum_{abc\alpha\beta}\epsilon_{abc}S_{\alpha\beta}q_1^a{}_\alpha q_2^b{}_\beta q_3^c{}_\mu$：
   反对称自旋下交换前两夸克不变、对称自旋下交换反号、对称自旋且两夸克全同时
   Pauli 型消失；
6. **有限系综、有限群 Haar 平均、连续外推、高斯/蝌蚪/Feynman 参数积分与重组化
   矩阵元**：有限样本系综平均的线性性与真空减除协方差恒等式，`ZMod 3` 及任意
   有限群 Haar 平均的平移/左右乘不变性与归一化，`O(a²)` 连续外推模型在
   `a → 0` 时的 `Tendsto` 极限，`M^R = Z M^bare` 与 3pt/2pt 比值的代数关系，
   一维 Euclidean 高斯积分 $\int dx\,e^{-b x^2}=\sqrt{\pi/b}$，一维标量单圈
   蝌蚪积分 $\int dp\,(p^2+m^2)^{-1}=\pi/|m|$ 及其有限截断
   $\int_{-L}^{L} dp\,(p^2+m^2)^{-1}=2\arctan(L/m)/m$ 与 `L → ∞` 极限，以及实
   区间 Feynman 参数恒等式 $\int_0^1 dt\,(tA+(1-t)B)^{-2}=1/(AB)$；
7. **有限维外代数 Grassmann 模型与四变量高斯 Wick 定理**：用 Mathlib
   `ExteriorAlgebra` 构造有限维 Grassmann 代数 $\Lambda(\mathbb{C}^{2n})$，
   定义外代数基、顶系数泛函与生成元，证明生成元反对易/幂零、满次数外积顶系数
   的行列式公式和非顶次数零化；在四个 Grassmann 变量（两对规范配对）上定义
   高斯权重与期望泛函，证明正规化 $\omega(1)=1$、一/三点矩为零、任意线性形式
   的二点辛协方差与四点 Pfaffian Wick 展开；并证明任意生成元列表的非满次数零化、
   规范顶单项式顶系数为 $1$，以及任意 $n$ 对规范配对高斯权重归一化 $\omega(1)=1$。
   该模型是显式有限维外代数定理，不冒充一般 $2n$ 点无限维 Grassmann 路径积分。

## 证明强度与边界

- 真正证明的有限维命题包括：规范链接协变与迹不变、传播子存在与行列式刻画、
  传播子时间块卷积与时间局域解耦、`Site` 时间切片等价与 Schur 补分块逆、
  有限维对角能谱矩阵的 2pt/3pt 谱分解、有效质量极限、颜色 Levi-Civita 与
  三夸克颜色收缩、显式 4×4 DeGrand–Rossi gamma Clifford 代数与自旋投影算符、
   电荷共轭/双夸克矩阵关系与三夸克自旋-颜色交换对称性及 Pauli 型消失、
   有限维外代数生成元反对易/幂零、列表乘积零化与任意 `n` 对高斯归一化、
   四变量高斯模型 0–4 点 Wick 定理、有限样本协方差、有限群 Haar 平均、一维高斯/
  蝌蚪/有限截断积分与实区间 Feynman 参数恒等式。
- 3pt 连通/非连通迹公式、重子蒸馏迹与顺序源迹均为**显式有限矩阵模型定义**，
  不是从 Grassmann 路径积分推导 Wick 定理；三夸克自旋-颜色部分仅覆盖局域旋量
  与颜色 ε 指标收缩，不含完整时空/动量结构；时间分块模型不包含完整四维
  Wilson hopping 解析解；四变量 Grassmann 模型不替代一般 $2n$ 点无限维路径积分。
- 已移除仅靠定义展开的 `rfl` 定理（如非连通因子化和总分解）与重复的标量代数
  恒等式，不再把它们作为独立定理计数。

## 复现

```python
from myqcd import formalization

report = formalization.audit_formalization()
assert report["status"] == "verified"
assert report["stage_count"] == 7
assert report["theorem_count"] == 107
assert {stage.stage_id for stage in formalization.chain()} == {
    "configuration_to_field_strength",
    "configuration_to_propagator",
    "two_point_and_effective_mass",
    "three_point_and_bare_matrix_elements",
    "sequential_source_and_baryon_three_point",
    "finite_ensemble_and_physical_limits",
    "grassmann_exterior_wick_model",
}
print(report["theorem_count"])
```

## 真实数值数据契约

`data_contract` 校验数值关联函数 JSON 的 schema、来源标注、有限值、数组形状、
样本维度、样本均值一致性，计算样本 mean/jackknife 误差摘要（含 3pt/2pt 比值
样本摘要）与三点/两点比值派生量；文件入口还支持可选的期望 SHA-256 校验。它不
认证数据来自真实格点系综。`scope_contract()` 逐项声明有限形式化模型与尚未
形式化的完整 QCD 边界。

```python
from myqcd.formalization import data_contract

payload = {
    "schema": data_contract.DATA_SCHEMA,
    "provenance": {
        "data_origin": "synthetic_fixture",
        "source": "documentation contract example",
    },
    "ensemble": {
        "id": "demo",
        "n_configs": 2,
        "lattice_spacing_fm": 0.1,
        "lattice_shape": [24, 24, 24, 48],
    },
    "channels": [
        {
            "name": "two_point",
            "kind": "two_point",
            "time": [0, 1],
            "values": [1.0, 0.5],
            "samples": [[1.0, 0.5], [1.0, 0.5]],
        }
    ],
}
contract = data_contract.validate_correlator_data(payload)
assert contract["status"] == "verified"
assert "synthetic_fixture_is_not_real_ensemble_data" in contract["warnings"]
scope = data_contract.scope_contract()
assert any(item["id"] == "full_loop_integrals" for item in scope["items"])
print(contract["channel_count"])
```

## 产物与 Lean 生成的 LaTeX

- Lean 源文件：`myqcd/formalization/lattice_chain.lean`；
- Lean 通过 `#latex_export` 命令自动写出 `myqcd/formalization/lattice_chain.tex`，
  定理陈述与 `collectAxioms` 公理审计直接读取 Lean 环境，不人工转写；
  有限 `decide` 定理无额外公理，其余为标准公理 `propext, Classical.choice, Quot.sound`；
- 本地编译好的 PDF 留在 `docs/formalization.pdf`（被根 `.gitignore` 白名单规则
  忽略，不入库）；完整的 XeLaTeX 编译与复制命令见
  `myqcd/formalization/README.md` 的复现段；
- 随包 `.tex` 使用 `fontspec` 与 DejaVu Serif / Droid Sans Fallback 字体，
  经 XeLaTeX 编译通过；
- 命令行审计：`python -m myqcd.formalization --root . --json`；
- 数据契约入口：`python -m myqcd.formalization.data_contract --input data.json --json`；
- 可选文件摘要认证：`python -m myqcd.formalization.data_contract --input data.json --sha256 <hex>`；
- 物理范围契约：`python -m myqcd.formalization.data_contract --scope`。

## 边界

Lean 证明是有限维矩阵代数、谱模型、有限样本/有限群代理与 `O(a²)` 外推模型层面
的精确命题；`data_contract` 只校验数值 JSON 结构与有限性，不认证真实系综数据，也
不验证完整非微扰 QCD 矩阵元、QCD 连续极限、完整圈积分或 SU(3) Haar 测度路径积分。

## 来源引用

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
