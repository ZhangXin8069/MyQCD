# 梯度流重整化方案下核子内胶子 TMD-PDF 的格点计算：完整推导链

> **文档定位**：本文给出从格点 QCD 配分函数与 Wilson flow 出发，经过胶子非定域算符、核子断连矩阵元、梯度流方案转换、非微扰重整化、Fourier 变换、Collins–Soper 核与 LaMET 匹配，直到光锥胶子 TMD-PDF 的完整推导链，并逐段映射到 PyQCD 的源码实现与证据边界。
>
> **状态声明**：这是一条“数学与算法推导链完整、实现覆盖逐段标明”的路线图，不是物理数值结果。PyQCD 当前真实系综产物仍为 `diagnostic_only`、`physical_acceptance=false`；只有非零横向分离 `b_perp`、有限 staple 长度 `ell`、真实核子胶子三点、同几何 soft/rapidity 处理、完整胶子匹配与多尺度误差验证同时闭合，才能称第一版完整物理链（`PQ/skills/pyqcd-tmd-chain/SKILL.md:11-25`）。
>
> **日期**：2026-12-30。

## 0. 阅读约定、来源与符号

### 0.1 推导链主线（先看全貌）

```text
Euclidean SU(3) gauge links U_mu(x)
  │  Wilson flow (4D, RK3): d/dt V = Z[V] V -> V_{t_f}
  ▼
Flowed Clover F_{mu nu}(x;t_f), dual \tilde F, traceless su(3) projection
  │  staple Wilson line W_square(x,y;L), endpoint y=x+z z_hat+b_perp
  ▼
O_U(z,b;t_f) = (T_U - S_U),  O_H(z,b;t_f) = (T_H - S_H)
  │  full-channel OPE tensor (2,4,6,nz,nb,Nt), \pm z raw orientations
  ▼
Nucleon 2pt C_2 (nopol/pol35) and disconnected 3pt C_3 = <C_2 O> - <C_2><O>
  │  ground-state extraction (plateau / two-state fit), jackknife/bootstrap
  ▼
Bare matrix element c_0(z,b;P_z,t_f)  ──► ratio/self-Z_R/hybrid/Z_R/soft
  │  flow-to-MSbar endpoint conversion Z_U,Z_H; kappa_F; local spin-2
  ▼
Renormalized coordinate-space matrix element h_R(z,b;P_z;mu,zeta)
  │  Fourier in z: x \tilde g(x,b;P_z) (cos / Hermitian)
  │  two-momentum ratio -> CS kernel K(b); soft/rapidity factorization
  ▼
Hybrid/LaMET one-loop matching C^hybrid_{g/j}, quark-gluon mixing Z_{ij}
  │  continuum/P_z/m_pi/L extrapolation, Fourier tail, systematics
  ▼
Light-cone gluon TMD-PDF  x g(x,b_perp;mu,zeta)  (物理接受仍需全部门通过)
```

这条链的三个层次必须严格分开，不能相互冒充（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:1-27`）：

1. **格点有限流时间裸观测量**：由流化场构造的 `C_3/C_2`、比值和裸矩阵元；
2. **梯度流方案到 `MS-bar` 准算符/坐标矩阵元**：小流时间展开、Wilson 线线质量、端点系数、绝对场归一化 `kappa_F`；
3. **准/伪分布到光锥 TMD-PDF**：LaMET 或 pseudo-ITD 匹配、软函数/快度演化、胶子–夸克单态混合与连续极限。

### 0.2 记号表

| 记号 | 含义 | 约定/落点 |
|---|---|---|
| `x=(x,y,z,t)` | 格点坐标 | 代码数组轴序 `(Nt,Nz,Ny,Nx)`；Lorentz 标签 `(x,y,z,t)=(0,1,2,3)` |
| `U_mu(x)` | 裸 SU(3) 规范链接 | 形状 `(...,4,3,3)`；方向标签 `0=x,1=y,2=z,3=t` |
| `V_{t_f}(x)` | 流化规范链接 | 无量纲流时间 `hat_tau = t_f/a^2`；物理时间 `t_f` 单位 GeV^-2 |
| `f(x;t_f)` | 任意流化场 | 下文用 `t_f` 专指流时间，避免与插入时间混淆 |
| `z, b_perp, ell` | 纵向分离、横向位移、staple 臂长 | 低层观察量用格点整数；进入 Fourier/匹配时换 fm 或 GeV^-1 |
| `P_z` | 核子纵向动量 | 格点单位为 `2π p_z/(N_l a)`；Fourier 中 `lambda = z_gev P_z_gev` |
| `t_sep` 或 `dt` | 源–汇时间分离 | 核子两点/三点的时间轴 |
| `t_ins` 或 `dtau` | 算符插入相对源的时间 | 与 `t_f` 完全独立；不得混用符号 |
| `C_2, C_3` | 核子两点、胶子断连三点 | `C_2` 有 `nopol`/`pol35` 极化投影；`C_3` 需真空扣除 |
| `O_U, O_H` | 非极化/螺旋度胶子算符组合 | `O_U=T_U-S_U`，`O_H=T_H-S_H` |
| `h_B, c_0, h_R` | 裸/比值/重整化坐标矩阵元 | `h_R` 进入 Fourier；不同文献的 `h` 归一化可能差整体常数 |
| `mu, zeta` | UV 标度与快度标度 | `zeta_z=(2|y|P_z)^2` 为 PyQCD 混合匹配约定 |
| `alpha_s, a_s, bar_alpha` | 强耦合及其组合 | `a_s=alpha_s/(4π)`；`bar_alpha=alpha_s C_A/(2π)`；不得混用口径 |
| `kappa_F` | 连续 `gF` 与代码 Clover 场的树级归一 | 代码可选传 `kappa_F`，平方后作用于双局域；当前诊断未固定 |
| `PQ` | 下文源码引用前缀 | `PQ = refer/git-rep/PyQCD`（仓库根相对路径） |

### 0.3 参考来源与路径约定

- **本次实际优先阅读的镜像**：按用户指令先读取 `~/PyQCD`（存在；`git HEAD = dd992e9dc4ad521600a78a09c7c664f202c0ee90`，2026-12-30）；仓库内只读子模块为 `refer/git-rep/PyQCD`（`git HEAD = c3a788c5484b57378e1ab7b65ade47f913ba645e`）。对本文引用的核心源码、报告与技能参考逐文件比较，二者**字节一致**（除 `skills/pyqcd-tmd-algorithm/SKILL.md` 一处新增 eval 行外）；下文统一使用可移植的仓库相对路径 `PQ` 前缀加相对路径与行号（形如 `PQ` 前缀 + 相对路径 + `:` + 行号），这些行号在 `~/PyQCD` 与 `refer/git-rep/PyQCD` 中同时成立。
- 这是对根 `AGENTS.md`“当前文档引用仓库内 `refer/git-rep/PyQCD/`，不得使用仓库外 PyQCD 路径”与用户本轮“充分参考 `~/PyQCD`，不存在时顺延 `refer/git-rep/PyQCD`”冲突的显式处理：**过程按用户指令先读 `~/PyQCD`，持久文档引用全部转写为仓库内路径**；未修改任何上游文件。
- 外部文献参考入口：`refer/papers/`（本地英中 LaTeX 转排）、`PQ/refer/papers/`（上游原始 PDF）、`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md` 与 `gradient_flow_gluon.md`（上游理论推导笔记）。本文为独立中文综合，不复制上游源码或大段正文。
- 证据等级词表（沿用 PyQCD 四状态）：**实现存在**（有函数/接口）、**测试通过**（受控输入断言）、**方案闭合**（soft/rapidity/flow/matching/尺度明确）、**真实数据验证**（真实逐组态核子三点+系统扫描+误差账本）。本文在每节标注所处等级或缺口。
- 数学源码索引集中列在第 12 节；下文关键引用尽量直接给出 `PQ` 前缀加相对路径与行号，便于逐条核对。

---

## 1. 从格点 QCD 配分函数到目标 TMD-PDF

### 1.1 Euclidean 格点 QCD 的起点

取四维 Euclidean 格点，规范场为 SU(3) 链接变量 $U_\mu(x)$，方向标签 $(x,y,z,t)=(0,1,2,3)$，代码存储轴序为 $(N_t,N_z,N_y,N_x)$，颜色矩阵在最后两轴（`PQ/pyqcd/operator/_gluon_ope.py:63-76`）。配分函数写为

$$
Z=\int\prod_{x,\mu}dU_\mu(x)\,e^{-S_W[U]},\qquad
S_W[U]=-\frac{1}{g_0^2}\sum_{P}\operatorname{Re}\operatorname{Tr}U_P ,
$$

其中 $U_P$ 为基本 plaquette；在模拟中常以 $\beta=6/g_0^2$ 参数化。物理量由规范不变算符的路径积分期望值给出：

$$
\langle\mathcal O\rangle
=\frac{1}{Z}\int dU\,e^{-S_W[U]}\mathcal O[U].
$$

连接连续场与格点链接的树级字典为

$$
U_\mu(x)=\exp\!\left[i a g_0 A_\mu(x+a\hat\mu/2)+\mathcal O(a^2)\right],
\qquad
A_\mu^{\rm code}\sim a A_\mu^{\rm cont},
\qquad
F_{\mu\nu}^{\rm code}\sim a^2 F_{\mu\nu}^{\rm cont}
$$

（`PQ/skills/pyqcd-gluon-renorm/references/physics-contract.md:16-24`）。因此格点场强与连续 $gF$ 之间存在一个必须显式声明的树级归一化因子 $\kappa_F$；它是后文梯度流匹配与物理接受门的必要输入，而不能默认为 1。

### 1.2 目标物理量：光锥胶子 TMD-PDF

光锥坐标取 $n^2=0$、$P^+=P\cdot n$，横向指标 $i=1,2$（垂直于 $z$ 方向与光锥）。一个明确的坐标空间/共线归一化约定为（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:951-992`）

$$
x\,g(x,\mu)=\frac{1}{2\pi P^+}\int d\xi^-\,e^{-ixP^+\xi^-}
\left\langle P\left|F^{+i,a}(\xi^-)W^{ab}(\xi^-,0)F^{+i,b}(0)\right|P\right\rangle_\mu ,
$$

$$
x\,\Delta g(x,\mu)=\frac{i}{2\pi P^+}\int d\xi^-\,e^{-ixP^+\xi^-}
\left\langle P,S_L\left|F^{+i,a}(\xi^-)W^{ab}(\xi^-,0)
\widetilde F^{+i,b}(0)\right|P,S_L\right\rangle_\mu ,
$$

其中 $W^{ab}$ 是沿负光锥方向的伴随 Wilson 线，
$\widetilde F^{\mu\nu}=\tfrac12\epsilon^{\mu\nu\rho\sigma}F_{\rho\sigma}$。
把两条场强插入放到横向坐标 $b_\perp$，并把 Wilson 线推广为连接 $(\xi^-,b_\perp)$ 与 $(0,0)$ 的 staple 型规范链，就得到坐标空间胶子 TMD 关联函数；对 $b_\perp$ 作 Fourier 变换即得到横向动量空间分布。本文的目标是其在格点大动量方法下的准 TMD 对应量及其与光锥量的匹配：

$$
f_{g/N}^{[\Gamma]}(x,b_\perp;\mu,\zeta)
\;\longleftarrow\;
\widetilde g^{\,[\Gamma]}(x,b_\perp;P_z,\mu,\zeta_z,\text{scheme})
\;\longleftarrow\;
h_g^{\rm flow}(z,b_\perp;P_z,t_f,\ell).
$$

**必须区分“共线 PDF”和“TMD”**：上式在 $b_\perp=0$ 或对 $b_\perp$ 积分后回到共线 PDF；非零 $b_\perp$ 需要额外处理横向 Wilson 线与软/快度因子。PyQCD 文档明确警告：纵向直线 OPE 结果只能称 quasi-PDF 或原型，不能冒充完整 TMD（`PQ/skills/pyqcd-tmd-chain/SKILL.md:11-25`；`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:1-35`）。

### 1.3 三类算符与投影：非极化、螺旋度及完整张量基的边界

对一条沿 $z$ 方向的 Wilson 线，横向平面上的场强双局域张量可写为

$$
M_{\mu\nu;\rho\sigma}(z,b_\perp)
=\sum_{\boldsymbol x}\operatorname{Tr}\!\left[
F_{\mu\nu}(x+z\hat z+b_\perp)\,W_{\rm st}(x+z\hat z+b_\perp,x)\,
F_{\rho\sigma}(x)\,W_{\rm st}^\dagger(x+z\hat z+b_\perp,x)
\right]_{\rm traceless},
$$

具体颜色闭合次序和代码中的 $W(x,y)$ 约定将在第 3 节给出。PyQCD 当前生产算符采用两个组合（`PQ/pyqcd/renorm/_tmd.py:1-120,602-633`）：

$$
\mathcal O_U=T_U-S_U
=(M_{tx;tx}+M_{ty;ty})-2M_{xy;xy},
\qquad
\mathcal O_H=T_H-S_H
=(H_{tx;tx}+H_{ty;ty})-2H_{xy;xy},
$$

其中 $H_{\mu\nu;\mu\nu}$ 把一个端点的 $F_{\mu\nu}$ 换成对偶场强 $\widetilde F_{\mu\nu}$（代码把对偶放在原点端点，`PQ/pyqcd/renorm/_tmd.py:636-764`）。$\mathcal O_U$ 是前向非极化组合，$\mathcal O_H$ 是螺旋度组合；文献中的线性极化胶子 TMD（如 $h_1^{\perp g}$）需要额外的张量基分量，不能由当前两个组合替代（`PQ/skills/pyqcd-tmd-chain/SKILL.md:95-105`）。

还要注意一个实现层的细节：schema-v2 数组的 `channel=1` 的 `component=0`（历史 `combined`）存的是 $T_H+S_H$，不是物理螺旋度目标；物理目标必须由 `component 1 − component 2` 重建（或由 `match_one(helicity_mode="helicity_physical")` / `physical_helicity_ratio` 重建）（`PQ/pyqcd/renorm/_tmd.py:602-633`；`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1880-1974`）。

### 1.4 PyQCD 当前链的验收边界

PyQCD 把整条路线分成六个阶段并给出逐阶段最小门（`PQ/skills/pyqcd-tmd-chain/SKILL.md:27-60`）：

| 阶段 | 代码入口 | 输入 → 输出 | 进入下一阶段的最小门 |
|---|---|---|---|
| 1. 流化 | `renorm/_gradient_flow.py` | 裸链接 `U` → `V_{t_f}`、流能量 | 形状、幺正性、步长稳定、流定义一致 |
| 2. 算符 | `operator/_gluon_ope.py`、`renorm/_tmd.py` | `V_{t_f}` → Clover/对偶与 `O` | 端点、路径、Lorentz 指派、颜色闭合 |
| 3. 外态/断连 | `analysis/_tmd_ratio.py` | `C_2`、`O`、`C_2*O` → 真空扣除 ratio、`c_0` | 共享组态索引、多 `t_sep`、平台/协方差 |
| 4. 重整化 | `renorm/_zr.py`、`_hybrid.py`、`_gluon_short_distance.py`、`_nnlo.py`、`_line_mass.py`、`_tail.py` | `c_0`/`h_B`、soft → `Z_R`、`h_R`、短距/端点因子 | 同流时间/表示/几何方案与误差明确；`kappa_F`/C0 口径核对 |
| 5. 提取/匹配 | `renorm/_tmdextract.py`、`_matching.py`、`_gluon_matching.py`、`_gluon_short_distance.py` | `h_R` → cos/sin quasi、CS、matched PDF、局域 OPE/RGR-LRR | 两个 `P_z`、Fourier 偶奇、`alpha_s→0` 单位核；singlet 混合按通道取用 |
| 6. 连续极限 | `renorm/_extrapolate.py` | 多 `a/P_z/t_f/\ell` → 外推与误差带 | 协方差/系统窗/有限体积与拟合稳定性 |

截至本任务所依据的 PyQCD 真实系综运行（12 组态，`PQ/docs/summary_tmd_full_production_20261101.md`），**数据链**已覆盖输入/缓存、统计/图表、ratio、格点端 Fourier 与诊断性产物；但 **soft/rapidity 没有测量、微扰光锥匹配未施加、只有单一格距且无连续极限**，因此最终状态保持 `diagnostic_only` 与 `physical_acceptance=false`。本文明确定位是“完整推导链”，不是把诊断产物升级为物理 TMD-PDF。

---

## 2. 梯度流规范场

### 2.1 连续 Wilson flow 方程与平滑半径

Euclidean Yang–Mills 场 $B_\mu(t_f,x)$ 满足梯度流方程（Lüscher 2010；`PQ/pyqcd/renorm/_gradient_flow.py:1-36`）

$$
\partial_{t_f}B_\mu(t_f,x)=D_\nu G_{\nu\mu}(t_f,x),
\qquad
B_\mu(0,x)=A_\mu(x),
$$

$$
G_{\mu\nu}=\partial_\mu B_\nu-\partial_\nu B_\mu+[B_\mu,B_\nu],
\qquad
D_\mu=\partial_\mu+[B_\mu,\ \cdot\ ].
$$

它等价于规范场沿 Yang–Mills 作用量负梯度方向扩散。自由场极限下动量空间解为

$$
B_\mu(k,t_f)=e^{-t_f k^2}A_\mu(k),
$$

所以流时间带来的平滑尺度是

$$
r_{\rm flow}=\sqrt{8t_f}=a\sqrt{8\hat\tau},
\qquad
\hat\tau\equiv\frac{t_f}{a^2}.
$$

对一条两端各有场强插入的胶子双局域算符，自由场阻尼因子为 $e^{-2t_f k^2}$（两端各一个场强）；这是为什么流时间能压低高动量/短距噪声，也解释了后文流窗 $\sqrt{8t_f}<|z|,|b_\perp|$ 的来源。注意：这是**四维**动量阻尼；若只在三维空间做 flow，必须重新计算 matching 系数，不能沿用四维结果（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:30-62`；`PQ/docs/gradient_flow.md:60-75`）。

### 2.2 格点 Wilson flow 与三阶 RK 积分

在格点上，流量右端由 6-staple 求和 $\Omega_\mu(x)$ 构成：

$$
\dot V_\mu(x)=Z_\mu[V](x)\,V_\mu(x),
\qquad
Z_\mu[V](x)=P_{\rm ah}\!\left[\Omega_\mu(x)V_\mu^\dagger(x)\right],
$$

$$
P_{\rm ah}[M]=\frac{M-M^\dagger}{2}
-\frac{\operatorname{Tr}(M-M^\dagger)}{2N_c}\mathbf 1 .
$$

$P_{\rm ah}$ 把任意矩阵投影到无迹反厄米 $\mathfrak{su}(3)$ 子空间，因此 $Z_\mu^\dagger=-Z_\mu$、$\operatorname{Tr}Z_\mu=0$，指数 $\exp(\epsilon Z_\mu)\in SU(3)$（数值上代码再以行列式归一保证 $\det=1$）。代码的 `flow_derivative`、`su3_exp`、`wilson_flow_step`、`wilson_flow` 分别在 `PQ/pyqcd/renorm/_gradient_flow.py:130-343`。三阶 Runge–Kutta（Lüscher 2010 Eq.(3.8)）为

$$
\begin{aligned}
W_0&=V_{t_f},\\
W_1&=\exp\!\left(\frac{\epsilon}{4}Z(W_0)\right)W_0,\\
W_2&=\exp\!\left(\frac{8\epsilon}{9}Z(W_1)-\frac{17\epsilon}{36}Z(W_0)\right)W_1,\\
V_{t_f+\epsilon}&=\exp\!\left(\frac{3\epsilon}{4}Z(W_2)
-\frac{8\epsilon}{9}Z(W_1)+\frac{17\epsilon}{36}Z(W_0)\right)W_2 .
\end{aligned}
$$

`wilson_flow(U, tau, eps=0.01, n_steps=None)` 将无量纲目标时间 $\tau=t_f/a^2$ 等分为 `ceil(tau/eps)` 个固定步长 RK3 步；$\tau=0$ 原样返回 $U$，不修改输入（`PQ/pyqcd/renorm/_gradient_flow.py:346-405`）。工程上每个流时间 `tau` 都应从同一原始组态独立流化；不得把一个流时间的 $V_{t_f}$ 接到另一个流时间继续演化（`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:92-102`）。

### 2.3 流能量、尺度 $t_0$ 与数值校验

格点流能量密度使用无迹 Clover 场强 $F_{\mu\nu}$（Hermitian 生成元归一 $\operatorname{Tr}(T^aT^b)=\delta^{ab}/2$）：

$$
E(t_f,x)=\frac14 G^a_{\mu\nu}(t_f,x)G^a_{\mu\nu}(t_f,x)
=\sum_{\mu<\nu}\operatorname{Re}\operatorname{Tr}\!\left[F_{\mu\nu}(t_f,x)F_{\mu\nu}(t_f,x)\right],
$$

代码入口 `flow_action_density` 先逐点去掉 Clover 单位阵迹再求和（`PQ/pyqcd/renorm/_gradient_flow.py:463-500`）。这与 `wilson_action_density` 的 plaquette 平均是不同离散定义；做单调性/步长检查时必须使用声明的那个定义（`PQ/pyqcd/renorm/_gradient_flow.py:412-462`）。标准尺度 $t_0$ 由

$$
t_0^2\left\langle E(t_0)\right\rangle=0.3
$$

定义；代码 `scale_setting_t0` 在每个探针流时间都从同一初始 `U` 独立演化，在 $(\tau^2\langle E\rangle,\tau)$ 上线性反插值（最多三次把搜索上界 $\tau_{\max}$ 乘 4；`PQ/pyqcd/renorm/_gradient_flow.py:503-564`）。

最低数值校验门包括：$V^\dagger V\approx\mathbf 1$、减小 RK 步长后流场/观测量稳定、$E(t_f)$ 或 `t^2 E` 按声明定义满足预期、输入链接近似幺正。通过测试只说明受控输入断言，不等于真实系综物理结果（`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:1-40`）。

### 2.4 流时间、单位换算与流窗

代码中的 `tau` 是**无量纲** $\hat\tau=t_f/a^2$；而所有微扰系数中的 $t_f$ 必须用 GeV$^{-2}$，长度 $z$ 必须用 GeV$^{-1}$ 或 fm。代码采用 `GEV_FM = 5.067730716 GeV·fm`（`_gradient_flow_quasi.py`）或 `HBARC_GEV_FM = 0.1973269804 GeV·fm`（`_gluon_matching.py`/`_gluon_short_distance.py`）以及历史 `fm_to_GeV = 0.197`（`_soft.py`/`_hybrid.py`/`_tmdextract.py`）。这些 0.166% 级常数差属于必须记录的系统误差/同步点：

$$
t_f^{\rm GeV^{-2}}=\hat\tau\,\left(a_{\rm fm}\cdot 5.067730716\right)^2,
\qquad
z_{\rm GeV^{-1}}=n_z\,a_{\rm fm}\cdot 5.067730716
=\frac{n_z\,a_{\rm fm}}{0.1973269804\ {\rm GeV\cdot fm}},
\qquad n_z=\frac{z}{a}.
$$

（不同模块的常数约定见第 6.6 和第 11 节：`_gradient_flow_quasi.py` 用 `GEV_FM=5.067730716`；`_gluon_matching.py`/`_gluon_short_distance.py` 用 `HBARC_GEV_FM=0.1973269804`；`_soft.py`/`_hybrid.py`/`_tmdextract.py` 用历史 `fm_to_GeV=0.197`；必须按所调用函数使用的常数换算。）

**流窗**：场平滑半径 $\sqrt{8t_f}$ 必须小于纵向和横向分离，且不能吞掉核子尺度；物理上要求

$$
\frac{a^2}{t_f}\ll 1,\qquad
\sqrt{8t_f}\ll |z|,\ |b_\perp|,\qquad
t_f P_z^2\ll 1,\qquad
t_f\Lambda_{\rm QCD}^2\ll 1,
\qquad
P_z^2\gg M_N^2 ,
$$

对应代码的硬窗判据（`PQ/pyqcd/renorm/_tmdextract.py:687-742`）：

$$
\texttt{flow\_scale\_mask}(z/a,\tau,r_f)
=\bigl(z>0\bigr)\land\bigl(\sqrt{8\tau}<r_f\,z/a\bigr)
\quad(\text{可另行选择是否保留 }z=0\text{ 局域点}).
$$

流窗内的 $(z,b)$ 集合随流时间变化；跨流时比较必须先取所有待比较流时间的**共同窗交集**，窗内无点时应判“不可判定”，不能默认判为一致或显著（`PQ/docs/gluon_tmd_analysis_notes_20261029.md:2-45`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:240-300`）。例如在 $b\le4$ 网格上，$\tau/a^2=1$ 半径约 $2.83a$，$\tau=2$ 半径 $4.00a$、$\tau=3$ 半径 $4.90a$，晚流时在 $b\le4$ 全部出窗；把 $b$ 扩到 6 后三个流时才出现共同窗 $z\ge5,b=5,6$（历史诊断示例，说明窗的几何限制，不是普适数值结论；`PQ/docs/gluon_tmd_analysis_notes_20261029.md:52-96`）。

---

## 3. 格点胶子算符：Clover、对偶、Wilson 线与双局域张量

### 3.1 Clover 场强与无迹投影

代码用四叶 Clover 离散定义场强（`PQ/pyqcd/operator/_gluon_ope.py:27-40,929-1037`）：

$$
F_{\mu\nu}^{\rm clov}(x)
=-\frac{i}{8}\sum_{q=1}^{4}\left(P_q(x)-P_q^\dagger(x)\right),
\qquad
F_{\nu\mu}=-F_{\mu\nu},
$$

其中 $P_q$ 是以 $x$ 周围四个相邻顶点为起点的同 $(\mu,\nu)$ 取向 plaquette（路径见代码）；输出为 Hermitian 矩阵张量。`plaquette_clover` 本身**不做颜色迹投影**（legacy 行为）；在 TMD 层，`_traceless_color_field` 逐点执行

$$
F_{\mu\nu}(x)\longmapsto F_{\mu\nu}(x)-\frac{1}{N_c}\operatorname{Tr}F_{\mu\nu}(x)\,\mathbf 1
$$

（`PQ/pyqcd/renorm/_tmd.py:545-555`），保证两个场强都只含 $\mathfrak{su}(N_c)$ 连接场部分。注意：`pyqcd.gauge.clover_field_strength` 默认 `traceless=True` 与 legacy `plaquette_clover` 的未去迹结果不同；不能把两者混写进同一归一化对比（`PQ/pyqcd/operator/_gluon_ope.py:930-940`；`PQ/skills/pyqcd-gluon-renorm/references/physics-contract.md:35-48`）。四叶离散在平移/反射下对称，其树级展开满足 $F_{\mu\nu}^{\rm clov}=a^2 F_{\mu\nu}^{\rm cont}+\mathcal O(a^4)$。

### 3.2 对偶场强与 Euclidean 符号约定

Euclidean 下取坐标顺序 $(x,y,z,t)=(0,1,2,3)$ 与 $\epsilon^{xyzt}=+1$，对偶定义为

$$
\widetilde F_{\mu\nu}=\frac12\epsilon_{\mu\nu\rho\sigma}F_{\rho\sigma}.
$$

代码 `build_tensor4` 显式生成 $\tfrac12\epsilon$ 系数表，`compute_dual_field_strength(F_dict,\mu,\nu)` 按反对称键查询自动补负号（`PQ/pyqcd/operator/_gluon_ope.py:900-929,1038-1106`）。在 $F_{\mu\nu}=-F_{\nu\mu}$ 下，与 TMD 三个 primitive 有关的恒等式为

$$
\widetilde F_{tx}=-F_{yz},\qquad
\widetilde F_{ty}=-F_{zx},\qquad
\widetilde F_{xy}=F_{zt}
$$

（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:784-845`）。这些符号由 $\epsilon^{xyzt}=+1$ 固定，不能按分量字母猜测；代码中的 `tensor4` 查表就是为了避免手写符号错误。注意双局域张量里的场强顺序、方向标签（$0=x,1=y,2=z,3=t$）与数组轴（$t,z,y,x$）的映射为 `axis=3-direction`（`PQ/pyqcd/renorm/_tmd.py:40-64`）。

### 3.3 Staple Wilson 线、端点与路径顺序

代码的基础表示 staple 从起点 $x$ 出发，依次走

$$
x\;\xrightarrow{\ -L\hat z\ }\;x-L\hat z
\;\xrightarrow{\ +b_\perp\hat b\ }\;x-L\hat z+b_\perp\hat b
\;\xrightarrow{\ +(L+z)\hat z\ }\;y=x+z\hat z+b_\perp\hat b,
$$

即总位移为 $z\hat z+b_\perp\hat b$；反向走链接使用共轭转置 $U^\dagger$（`PQ/pyqcd/renorm/_tmd.py:260-310`；`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:42-86`）。用路径有序乘积写成

$$
W_{\rm st}(x,y;L)=\mathcal P\prod_{\ell\in\text{上述路径}}U_\ell^{\pm 1},
\qquad
W_{\rm st}^\dagger(x,y;L)=W_{\rm st}(y,x;L).
$$

$L$ 是独立于 $z$ 的 staple 臂长（`L=None` 时低层接口取 `max(|z_list|)` 或 `|z|`）。在规范变换 $U_\mu(x)\to\Omega(x)U_\mu(x)\Omega^\dagger(x+\hat\mu)$ 下，

$$
W_{\rm st}(x,y)\longrightarrow \Omega(x)W_{\rm st}(x,y)\Omega^\dagger(y),
$$

因此颜色闭合的双局域迹是规范不变量。二维横向位移 $(b_x,b_y)$ 的接口 `staple_wilson_line_2d` / `full_channel_tmd_ope_time_2d` 还显式接受 `transverse_order=(0,1)` 或 `(1,0)`，分别对应先走 $b_x$ 再走 $b_y$ 或相反：有限格距下两条非交换路径乘积不同，属于不同的离散算符，`transverse_order` 必须进入 cache/ratio 元数据，不能合并（`PQ/pyqcd/renorm/_tmd.py:313-380,767-885`；`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:120-145`）。

颜色归一化参数 `color_normalization` 取 `'fundamental_trace'`（因子 1）或 `'adjoint'`（因子 2），后者对应 $\operatorname{Tr}_{\rm fund}$ 与伴随分量 $\tfrac12$ 归一的换算；代码要求显式传入，非法值直接拒绝（`PQ/pyqcd/renorm/_tmd.py:480-494`）。

### 3.4 双局域颜色闭合矩阵元

对给定矢量场张量 `fields` 与起点/终点场强，代码的计算核为

$$
M^{(\rm code)}_{\rm pair}(x)
=\kappa_{\rm color}\,
\operatorname{Tr}\!\left[
F_{\nu}(x)\,W_{\rm st}(x,y;L)\,
F_{\mu}(y)\,W_{\rm st}^\dagger(x,y;L)
\right],
\qquad
y=x+z\hat z+b_\perp\hat b ,
$$

其中 $F_{\mu},F_{\nu}$ 已逐点无迹投影；$\kappa_{\rm color}=1$（基础迹）或 $2$（伴随归一）；$(\mu,\nu)$ 取 `(3,i),(3,j),(i,j)`，$i=(z\_dir+1)\bmod 3$、$j=(z\_dir+2)\bmod 3$ 为纵向之外的两个空间方向（`PQ/pyqcd/renorm/_tmd.py:512-633`）。之所以必须先乘 `F_nu W` 与 `F_mu W†` 再取 `ab,ba` 迹，而不能先形成 `W†W`，是因为后者会把被 Wilson 线分隔的两个非相邻端点提前抵消成局域 $\mathbf 1$（`PQ/pyqcd/renorm/_tmd.py:512-544`）。

低层空间求和有两种入口：

- `tmd_matrix_elements`：逐点计算后取空间平均/总和（`spatial_sum=True` 时对空间求和并再做时间平均），返回 `(nz,nb)`；
- `tmd_matrix_elements_time` / `full_channel_tmd_ope_time`：只对每个时间片做空间求和、保留 $N_t$ 轴，供断连三点 $C_3(t_{\rm sep},t_{\rm ins})$ 与 OPE 时间片使用（`PQ/pyqcd/renorm/_tmd.py:935-1047,636-764`）。

对非极化局部组合，代码在空间求和**之前**用 `_checked_real_part` 检查逐点结果没有显著虚部，防止空间上交替的虚部被求和抵消成“看似实数”；complex64 自动放宽阈值，但拒绝实质虚部（`PQ/pyqcd/renorm/_tmd.py:192-235`）。螺旋度通道则保留复数到统计/相位投影层。

### 3.5 Euclidean 到 Minkowski 的映射：为什么是 $T_U-S_U$ 和 $T_H-S_H$

#### 3.5.1 非极化通道

Minkowski 约定 $\eta_{\mu\nu}=\operatorname{diag}(1,-1,-1,-1)$、$\epsilon_{\rm M}^{0123}=+1$；取 Wick 旋转 $x^0_{\rm M}=-i x^t_{\rm E}$、$A_t^{\rm E}=-i A_0^{\rm M}$，得到（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:64-105`）

$$
F^{\rm E}_{ti}=-i F^{\rm M}_{0i},\qquad
F^{\rm E}_{ij}=F^{\rm M}_{ij},
\qquad
\widetilde F^{\rm M}_{0i}=\widetilde F^{\rm E}_{ti},
\qquad
\widetilde F^{\rm M}_{ij}=-i\widetilde F^{\rm E}_{ij}.
$$

Minkowski 非极化双局域组合取

$$
\mathcal O_U^{\rm M}
=\sum_{i=x,y}M^{\rm M}_{0i;i0}+2M^{\rm M}_{xy;yx}.
$$

逐项 Wick 旋转：由 $F_{i0}=-F_{0i}$、$F_{0i}^{\rm M}=iF_{ti}^{\rm E}$ 得

$$
M^{\rm M}_{0i;i0}
=-\left\langle F^{\rm M}_{0i}WF^{\rm M}_{0i}\right\rangle
=-(i)^2\left\langle F^{\rm E}_{ti}WF^{\rm E}_{ti}\right\rangle
=U^{\rm E}_{ti},
$$

而空间分量不带 $i$ 相位，$F_{yx}^{\rm E}=-F_{xy}^{\rm E}$ 给出

$$
2M^{\rm M}_{xy;yx}
=-2\left\langle F^{\rm E}_{xy}WF^{\rm E}_{xy}\right\rangle
=-2U^{\rm E}_{xy}.
$$

于是

$$
\boxed{\mathcal O_U^{\rm E}(z,b;t_f)
=T_U^{\rm E}-S_U^{\rm E}
=\left(U^{\rm E}_{tx}+U^{\rm E}_{ty}\right)-2U^{\rm E}_{xy}.}
$$

这就是代码中 `channel=unpolarized, component=combined = Mtiti − Mijij` 的物理来源；负号不是拟合选择，而是场强反对称性和 Wick 旋转固定的（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:585-637`）。代码的 `primitives` 把 `(3,i),(3,j),(i,j)` 分别记为 `ti,tj,ij`，令 `mtiti=ti+tj`、`mijij=2*ij`，unpolarized 取 `mtiti-mijij`（`PQ/pyqcd/renorm/_tmd.py:602-633`）。物理非极化取 even-$z$ 组合：

$$
\mathcal O_{U,\rm even}(n)
=\mathcal O_U(+n\hat z)+\mathcal O_U(-n\hat z),
\qquad n>0,
$$

代码 orientation 2=直接相加，**没有 $1/2$ 因子**（`PQ/pyqcd/renorm/_tmd.py:53-56,750-760`）。

#### 3.5.2 螺旋度通道

Minkowski 螺旋度张量双局域取（第二端用对偶场强）

$$
\mathcal O_{\Delta g}^{\rm M}
=\sum_{i=x,y}\widetilde M^{\rm M}_{0i;0i}
+2\widetilde M^{\rm M}_{xy;xy},
$$

其中 $\widetilde M^{\rm M}_{0i;0i}=\langle F^{\rm M}_{0i}W\widetilde F^{\rm M}_{0i}\rangle$。由电/磁分解 $E_i=F^{\rm M}_{0i}$、$F^{\rm M}_{ij}=-\epsilon_{ijk}B_k$，该结构对应 $E_xB_x+E_yB_y-2B_zE_z$；逐项 Wick 旋转给出

$$
\widetilde M^{\rm M}_{0i;0i}=+iH^{\rm E}_{ti},
\qquad
2\widetilde M^{\rm M}_{xy;xy}=-2iH^{\rm E}_{xy},
$$

去掉共同相位 $i$ 后，格点基底中的物理目标是

$$
\boxed{\mathcal O_H^{\rm E}(z,b;t_f)
=T_H^{\rm E}-S_H^{\rm E}
=\left(H^{\rm E}_{tx}+H^{\rm E}_{ty}\right)-2H^{\rm E}_{xy},}
$$

其中（按第 3.4 节颜色闭合约定，$W_{\rm st}(y,x;L)=W_{\rm st}^\dagger(x,y;L)$，代码把 dual 放在原点 $x$ 端点）

$$
H^{\rm E}_{\mu\nu}(z,b)=\sum_{\boldsymbol x}\operatorname{Tr}\!\left[
F^{\rm E}_{\mu\nu}(y)\,W_{\rm st}(y,x;L)\,
\widetilde F^{\rm E}_{\mu\nu}(x)\,W_{\rm st}^\dagger(y,x;L)\right]
=\sum_{\boldsymbol x}\operatorname{Tr}\!\left[
\widetilde F^{\rm E}_{\mu\nu}(x)\,W_{\rm st}(x,y;L)\,
F^{\rm E}_{\mu\nu}(y)\,W_{\rm st}^\dagger(x,y;L)\right].
$$螺旋度自旋相关部分对纵向分离取 odd：

$$
\mathcal O_{H,\rm odd}(n)
=\mathcal O_H(+n\hat z)-\mathcal O_H(-n\hat z),
\qquad n>0,
$$

代码 orientation 3=直接相减，同样没有 $1/2$ 因子（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:215-286,699-783,846-879`；`PQ/pyqcd/renorm/_tmd.py:602-633`）。注意：schema-v2 的 `channel=1, component=0` 在原始 OPE 中是历史 $T_H+S_H$ 组合，不是物理目标；`match_one(..., helicity_mode="helicity_physical")` 或 `physical_helicity_ratio` 通过 `component 1 − component 2` 重建 $T_H-S_H$（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:330-587`；`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1880-1974`）。`T_H+S_H` 与 `T_H` 只能作为显式诊断。

#### 3.5.3 树级场归一化 `kappa_F`

连续算符通常写成 $g^2FWF$ 或 $(gF)^2$ 形式；格点 Clover 场 $F^{\rm code}$ 与连续 $gF$ 的关系必须写成

$$
(gF)_{\rm cont}=\kappa_F(a,t_f)\,F^{\rm code},
\qquad
\mathcal O_{\rm cont}\sim \kappa_F^2\,\mathcal O_{\rm code}
$$

（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:130-153`）。PyQCD 的 `match_one` 接受可选正数 `kappa_F`，在施加端点系数时按 `kappa_F**2` 作用于双局域；若不提供 `kappa_F`，metadata 明确记录绝对场归一化未完成，不能把该结果当作绝对归一化的 `MS-bar` 矩阵元（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:266-587`）。`physical_acceptance=True` 的硬门要求显式 `kappa_F`、独立验证标记 `absolute_normalization_validated=True`、非空 `normalization_provenance`、全 True 的 `window_mask`、`helicity_physical` 以及 `z0_policy="spin2_local"`；这只是输入条件门，不会自动替你证明物理正确（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:390-490`）。

---

## 4. 从流场到格点算符数组：算法、schema 与契约

### 4.1 单组态计算顺序

对一个给定组态 $U$、流时间 $\hat\tau$、$(z,b_\perp)$ 网格和 staple 长度 $\ell$，PyQCD 的物理执行顺序如下（`PQ/pyqcd/renorm/_tmd.py:1048-1073`；`PQ/pyqcd/renorm/_gradient_flow.py:346-405`）：

1. **输入校验**：检查规范场形状 `(Nt,Nz,Ny,Nx,4,Nc,Nc)`、方向标签、dtype/后端、首链接幺正性等；流参数 $\hat\tau\ge0$、步长 $\epsilon>0$ 有限。
2. **独立流化**：对每个 $\hat\tau$ 从同一原始 $U$ 调用
   `V = wilson_flow(U, tau, eps)`，得到流场 $V_{\hat\tau}$；不同 $\hat\tau$ 不得串接演化。
3. **场强与对偶**：在同一个 $V_{\hat\tau}$ 上计算 Clover 场强 $F_{\mu\nu}$；逐点去迹；对螺旋度通道按需要计算 $\widetilde F_{\mu\nu}$（`PQ/pyqcd/operator/_gluon_ope.py:929-1106`）。
4. **构造 staple**：对每个 $(z,b_\perp)$ 构造一条三段/三段 staircase 的 $W_{\rm st}(x,y;L)$，并在一次调用内复用于 $M_{ti;ti},M_{tj;tj},M_{ij;ij}$ 三个 pair（`PQ/pyqcd/renorm/_tmd.py:636-764`）。
5. **颜色闭合与空间求和**：按第 3.4 节公式逐点计算、无迹投影、取颜色迹；对非极化局部组合先做虚部门控；按时间片空间求和得到 OPE 数组。
6. **原始方向与组合**：分别保留 $+z/-z$ 两个 raw orientation，按 schema 组织 `sum/diff`；组合只在明确的通道/方向轴中进行，不在 raw OPE 阶段提前取实部或强行偶化（`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:42-120`）。
7. **端点转换/归一**：如需 `MS-bar` 准算符，调用 `match_one` 施加 $Z_U/Z_H$、line mass、局域 $z=0$ 策略和可选 $\kappa_F$；这一步不执行光锥 LaMET 匹配（见第 6、8 节）。

对流水线 `pipeline.step_tmd`，一个 $\hat\tau$ 只调用一次 `wilson_flow`，同一 $V_{\hat\tau}$ 同时供 TMD 算符与 $t^2E$ 使用；这是**调用内复用**，不是跨调用或跨流时间的隐式缓存（`PQ/skills/pyqcd-tmd-algorithm/SKILL.md:75-100`；`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:150-180`）。

### 4.2 Full-channel OPE schema

`full_channel_tmd_ope_time` 返回复数数组，轴与取值固定为（`PQ/pyqcd/renorm/_tmd.py:53-64,636-764`）：

$$
\texttt{(channel, orientation, component, z, b, Nt)}
\quad\longleftrightarrow\quad
(2,4,6,n_z,n_b,N_t).
$$

| 轴 | 取值/顺序 | 含义 |
|---|---|---|
| `channel` | `0=unpolarized`, `1=helicity` | 非极化/螺旋度通道 |
| `orientation` | `0=+z`, `1=-z`, `2=sum`, `3=diff` | raw 方向与直接和/差；**不乘 $1/2$** |
| `component` | `0=combined`, `1=Mtiti`, `2=Mijij`, `3=ti`, `4=tj`, `5=ij` | 六分量，便于检查 tensor identity |
| `z` | 非负整数序列 | 纵向分离 $z/a$ |
| `b` | 整数序列（可负） | 横向位移 $b_\perp/a$ |
| `Nt` | 时间片数 | 每片的空间求和值，供断连三点使用 |

其中：

- `ti = M_{ti;ti}`、`tj = M_{tj;tj}`、`ij = M_{ij;ij}` 是三个基础 pair；`Mtiti = ti + tj`，`Mijij = 2*ij`；
- 对非极化，`combined = Mtiti - Mijij`；
- 对螺旋度，原始 `component 0` 仍按 legacy 定义为 `Mtiti + Mijij`（便于兼容历史诊断），物理目标 `T_H-S_H` 需要 `component 1 - component 2`（见第 3.5.2 节）；
- `dual` 放在原点端点；最终 helicity 相位投影不在该函数内施加，必须保留复数到 ratio/统计层（`PQ/pyqcd/renorm/_tmd.py:636-764`）。

二维横向版本 `full_channel_tmd_ope_time_2d` 的轴为 `(channel, orientation, component, z, b_x, b_y, Nt)`，形状 `(2,4,6,nz,nbx,nby,Nt)`；`b_x,b_y` 分别对应显式横向方向，`transverse_order` 必须进入 cache/ratio 元数据（`PQ/pyqcd/renorm/_tmd.py:767-885`）。

端点转换函数 `match_one` 的输入/输出轴为

$$
(\text{projection}, \text{channel}, \text{orientation}, \text{component}, z, t)
\quad\text{即}\quad (\,2,2,4,\ge3,n_z,N_t\,),
$$

它输出同形的 complex128 数组与 metadata；`channel 0/1` 分别使用 $Z_U$、$Z_H$ 端点因子，`z=0` 按 `z0_policy` 处理，`window_mask` False 位置置 NaN，`kappa_F` 可乘平方，metadata 明确写 `light_cone_matching="not_applied"`（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:266-587`）。

### 4.3 调用内复用、显式持久缓存与 canonical 身份

低层 `tmd_matrix_elements` / `tmd_matrix_elements_time` 的 Clover/staple 复用只存在于一次调用；`flow_gauge_for_config`、`compute_vertices_multi`、`compute_2pt_multi`、`compute_tmd_ope_time` 等才是显式持久缓存入口（`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:100-180`）。持久缓存有严格契约：

1. 用排序键、无空白、`ensure_ascii=True`、`allow_nan=False` 生成 canonical JSON，对 UTF-8 字节取 SHA-256；
2. HDF5 顶层只允许唯一 `data` dataset，属性同时保存 `pyqcd_cache_contract_json` 与 `pyqcd_cache_contract_sha256`，加载时重算并比较；
3. 完整校验 shape、dtype、`np.isfinite`、lattice 尺寸、conf_id、算法/artifact 版本、流时间、`eps`、`z_dir/b_dir`、有序 `z_list/b_list`、`staple_length`、`color_normalization` 等物理身份；二维缓存还必须绑定 `b_x/b_y`、两个横向方向和 `transverse_order`；
4. cache miss 时不得创建目录、不得隐式 cast/降级或复用旧 3D cache；写入先写同目录临时文件再 `os.replace` 原子发布。

细节与测试证据见 `PQ/skills/pyqcd-tmd-algorithm/references/validation.md:100-220` 和 `PQ/pyqcd/pipeline/_tmd9.py:514-903`。

### 4.4 直线 OPE、固定规范 FF 与 TMD 的边界

PyQCD 同时保留直线 OPE 接口 `gluon_ope_operator_z0` / `gluon_ope_channel`（沿 $\pm z$ 的直线 Wilson 线）与固定规范 FF 变体 `gluon_ff_operator_z0`（无 Wilson 线，仅适用于固定规范系综）。这些接口用于历史基线、交叉检查或 $b_\perp\to0$ 直線极限，**不能替代非零 $b_\perp$ 的规范不变 staple TMD 算符**；`gluon_ope_operator_z0` 的 legacy 路径默认未去迹 Clover、可对同对 $+z$ 只保存实部，这些都与 `_tmd` 的逐点无迹、复数保留契约不同（`PQ/pyqcd/operator/_gluon_ope.py:1-170,1200-1623`）。

### 4.5 几何与场强验证门

在把数组送入外态/统计前，至少应看到以下证据（`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:210-289`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:1-100`）：

| 检查 | 必须看到的证据 |
|---|---|
| 流 | $V^\dagger V\approx \mathbf 1$、减小步长稳定、按声明定义检查 $E(t_f)$ |
| 场强 | Clover 反对称、对偶定义与 Lorentz 指派一致、两端逐点去迹；$F\to F+c(x)\mathbf 1$ 不改变双局域 |
| 路径 | 每段链长/端点正确；反向路径与共轭关系成立；$WW^\dagger\approx\mathbf 1$ 仅作幺正性检查 |
| 极限 | $b_\perp\to0$ 回到直线基准、$z\to0$ 为局域极限、独立 $\ell$ 可区分 |
| 规范性 | 规范变换前后最终标量不变、颜色指标闭合 |
| 数组 | shape/dtype/finite、正负方向 raw 保留、orientation 无额外 $1/2$、cache 身份匹配 |

未通过几何门时，结果只能称“接口/测试骨架”，不能进入 soft、CS 或 PDF 解释。

---

## 5. 核子外态：两点、断连三点、真空扣除与基态提取

### 5.1 核子插值算符与两点投影

核子（质子）两点函数由源/汇插值算符和传播子收缩得到。PyQCD 使用 DeGrand–Rossi γ 矩阵约定，`proton_interpolator(variant)` 的 `Cg5g4` 变体取

$$
\Gamma_{\rm src}=\Gamma_{\rm sink}=\gamma_7\gamma_4,
\qquad \gamma_7=\gamma_3\gamma_1,
$$

对应 Nordstrom 约定中的 $C\gamma_5\gamma_4$（`PQ/pyqcd/lattice/_gamma.py:455-501`；`PQ/pyqcd/pipeline/_steps.py:2160-2170`）。两点极化投影为（`PQ/pyqcd/pipeline/_steps.py:2160-2255`）

$$
P_{\rm nopol}=\frac12(\gamma_0+\gamma_4),
\qquad
P_{\rm pol35}=P_{\rm nopol}\,(i\gamma_3\gamma_5).
$$

代码的源分辨 v3 两点缓存保留完整的 `complex128` 形状 `(source,dt)`，并记录 `polarization=nopol|pol35`、投影定义、`Cg5g4`、反周期边界与 `time_axis_order="source,sink"`；旧 v2 实数 nopol 缓存不能作为 helicity 输入（`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:116-135`；`PQ/pyqcd/pipeline/_tmd9.py:1630-1790`）。这里的关键物理点是：

- `nopol` 与 `pol35` 都是**完整复数**两点关联，不能在协方差/ratio 之前提前取实部或虚部；
- 所有极化通道、动量、`t_sep`、插入时间必须共享同一组态索引；source 轴必须保留，source-averaged `(t,)` C2 会被拒绝而不是广播；
- `pol35` 的虚部结构携带螺旋度相位信息；物理螺旋度信号最终由 $R_H$ 的 $i$ 相位投影提取（见 5.3）。

### 5.2 胶子断连三点关联函数与真空扣除

#### 5.2.1 路径积分来源

在核子外态 $|P\rangle$ 中，胶子双局域算符的所有夸克线都闭合（它是纯胶子算符），因此其与核子插值算符的连通收缩由核子两点与胶子圈通过路径积分耦合产生。定义源在 $0$、汇在 $t_{\rm sep}$、胶子算符在 $t_{\rm ins}$（$0<t_{\rm ins}<t_{\rm sep}$）的关联函数：

$$
C_2(t_{\rm sep};P_z,\Gamma_2)
=\sum_{\boldsymbol x}e^{-i\mathbf P\cdot\boldsymbol x}
\left\langle N_\Gamma(\boldsymbol x,t_{\rm sep})\bar N_\Gamma(0)\right\rangle ,
$$

$$
C_3^g(t_{\rm sep},t_{\rm ins};z,b;P_z,\Gamma_2)
=\left\langle C_2(t_{\rm sep};\Gamma_2)\,
O_{z,b}^{g,\Gamma}(t_{\rm ins})\right\rangle
-\left\langle C_2(t_{\rm sep};\Gamma_2)\right\rangle
\left\langle O_{z,b}^{g,\Gamma}(t_{\rm ins})\right\rangle .
$$

第二项是真空期望/真空圈减除；其中 $O_{z,b}$ 是流化规范场上的空间求和胶子算符（第 3、4 节）。对非极化，$\Gamma_2={\rm nopol}$，$O$ 取 $T_U-S_U$；对螺旋度，$O$ 取 $T_H-S_H$，配合 `pol35` 两点（`PQ/docs/report_gluon_tmd_gradient_flow_20260828.tex:385-471`；`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:75-110`）。

#### 5.2.2 逐源 ensemble 协方差实现

设 $c=1,\dots,N_c$ 为组态，$s=1,\dots,N_s$ 为源时间。代码的 ensemble 估计量在固定源 $s$ 上先做组态协方差，再对源平均：

$$
\begin{aligned}
\overline{C_2}_s(t_{\rm sep})&=\frac1{N_c}\sum_c C_{2,c,s}(t_{\rm sep}),\\
\overline{O}_s(z,b;t_{\rm ins})&=\frac1{N_c}\sum_c O_{c,s}(z,b;t_{\rm ins}),\\
\overline{C_2O}_s&=\frac1{N_c}\sum_c C_{2,c,s}\,O_{c,s},\\
C_3^g(z,b;t_{\rm sep},t_{\rm ins})
&=\frac1{N_s}\sum_s\left[
\overline{C_2O}_s
-\overline{C_2}_s\,\overline{O}_s\right],\\
C_2(t_{\rm sep})&=\frac1{N_cN_s}\sum_{c,s}C_{2,c,s}(t_{\rm sep}).
\end{aligned}
$$

当输入已经是源平均数组时，上式退化为直接按组态定义 $\langle C_2O\rangle-\langle C_2\rangle\langle O\rangle$；若保留源轴，则上式正确保留了同一源处的关联（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:399-601` 的 `covariance_ratio_estimator` 文档与实现；`PQ/pyqcd/analysis/_tmd_ratio.py:271-338`）。注意代码曾保留名为 `_disconnected_ratio` 的旧包装，当前只接受 `estimator="ensemble"`；逐组态 legacy ratio 已删除，不能作为生产入口（`PQ/pyqcd/analysis/_tmd_ratio.py:271-338`）。

单组态 $N_c=1$ 时，固定源上的 $\overline{C_2O}_s-\overline{C_2}_s\overline{O}_s\equiv0$，因此断连三点恒等为零；同时 delete-one jackknife 至少需要 $N_c\ge2$。这是“真空扣除不是数值技巧，而是 ensemble 估计量定义的一部分”的直接结果。

### 5.3 比值、分母约定与螺旋度相位投影

对每个通道与方向，定义比值

$$
R(z,b;t_{\rm sep},t_{\rm ins},\dots)
=\frac{C_3^g(z,b;t_{\rm sep},t_{\rm ins})}{C_2(t_{\rm sep})}.
$$

PyQCD 的 `calculate_gradient_flow_ratios` / `calculate_gradient_flow_tmd_ratios` 把轴组织为（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:639-892,1055-1175`）

$$
\texttt{(channel, z\_orientation, component, direction, z, b, tsep, insertion, momentum)}
$$

（二维版本再把 `z,b` 换成 `z,b_x,b_y`；`tseps` 列表对应 `tsep` 轴，`insertion` 轴覆盖 $0\ldots \max(tsep)$，实际有效范围由源时/反周期平移决定；`calculate_gradient_flow_tmd_ratios_from_configurations` 要求逐组态 OPE/C2 按显式 `conf_ids` 顺序堆叠并保存 `input_index_sha256`，拒绝 source-averaged C2，`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1296-1427`）。

具体分母约定：

- 对偶极化/螺旋度，**分子协方差使用通道自己的 C2 投影**（unpolarized 用 `nopol`，helicity 用 `pol35`），而**分母固定使用 `channel=0` 的 `nopol` C2**（`calculate_gradient_flow_ratios` 中 `denominator_by_dt = twopt[0,direction]`）；因此
  $$
  R_U=\frac{\langle C_2^{\rm nopol}O_U\rangle-
  \langle C_2^{\rm nopol}\rangle\langle O_U\rangle}
  {C_2^{\rm nopol}},
  \qquad
  R_H=\frac{\langle C_2^{\rm pol35}O_H\rangle-
  \langle C_2^{\rm pol35}\rangle\langle O_H\rangle}
  {C_2^{\rm nopol}} .
  $$
- `denominator_mode="complex"`（ratio-v3 默认）保留复数分母；`denominator_mode="real"` 先对分母取实部（donghx/旧 ensemble 约定）。两约定只差 $C_2/\operatorname{Re}C_2$ 相位因子；跨约定比较必须显式声明。注意分子 $C_3$ 仍用完整复数 `correlator`，不会因 `denominator_mode="real"` 而截断（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:399-460`；`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:75-115`）。
- **不能在协方差/ratio 之前取实/虚部**：对螺旋度，最终在物理投影层取
  $$
  R_{H,\rm phys}=\operatorname{Re}[-iR_H]=\operatorname{Im}R_H,
  $$
  但这一步必须在完整复数真空扣除、$C_3/C_2$ 与 bootstrap/jackknife 之后进行；`pol35` 的虚部不是误差，也不是可以直接丢弃的诊断量（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:267-286`；`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1880-1974`）。
- 对非极化的物理投影：`channel=0, orientation=even_sum, component=combined`（先取 `Re` 仅在需要时按文档门控），即 $O_{U,\rm even}=T_U-S_U$ 的 $+z$ 与 $-z$ 之和。
- 对螺旋度物理投影：先 `component=1−2` 得到 $T_H-S_H$，再取 `orientation=odd_difference` 的 $+z/-z$ 差，最后取 `Im`；`component=0` 的 legacy $T_H+S_H$ 不能直接当作物理结果。

### 5.4 谱分解、平台与两态拟合

#### 5.4.1 两点与三点的谱表示

插入完备的核子激发态 $|n\rangle$（质量 $m_n$，基态 $n=0$），有

$$
C_2(t_{\rm sep})
=\sum_{n=0}^\infty A_n e^{-m_n t_{\rm sep}},
\qquad
A_n=\langle 0|N|n\rangle\langle n|\bar N|0\rangle ,
$$

$$
C_3^g(t_{\rm sep},t_{\rm ins})
=\sum_{n,m=0}^\infty B_{nm}\,
e^{-m_n t_{\rm ins}}\,e^{-m_m(t_{\rm sep}-t_{\rm ins})},
\qquad
B_{nm}=\langle 0|N|n\rangle\langle n|O^g|m\rangle\langle m|\bar N|0\rangle .
$$

因此比值在携带正确投影归一化后为

$$
R(t_{\rm sep},t_{\rm ins})
=\frac{B_{00}}{A_0}
+\sum_{(n,m)\ne(0,0)}
\frac{B_{nm}}{A_0}\,
e^{-(m_n-m_0)t_{\rm ins}}
e^{-(m_m-m_0)(t_{\rm sep}-t_{\rm ins})}.
$$

$B_{00}/A_0=\langle 0|O^g|0\rangle$ 是目标基态矩阵元。注意两类污染：$n=0,m>0$ 随 $t_{\rm sep}-t_{\rm ins}$ 衰减，但 $n>0,m=0$ 随 $t_{\rm ins}$ 衰减；固定插入点 $t_{\rm ins}$ 时，后者不随 $t_{\rm sep}$ 消失，所以“$t_{\rm sep}$ 越大越平台”并不自动成立。PyQCD 对固定窗口使用对称两态有效模型（`PQ/pyqcd/analysis/_tmd_ratio.py:9-12,610-780`）：

$$
R(t_{\rm sep},t_{\rm ins})
=c_0+c_1 e^{-\Delta E\,t_{\rm ins}}
+c_1 e^{-\Delta E\,(t_{\rm sep}-t_{\rm ins})}
+\text{更高激发态},
$$

其中 $c_0$ 是裸基态矩阵元拟合值，$c_1$ 为共同激发态系数（模型具体由 `_disconnected` / `_fitter` 实现）；平台均值由 `plateau_c0` 在窗口 `dt∈[dt_start,dt_end]`、`dtau∈[front,dt-back]`（默认 `cut=6`，前后各 3）内直接平均，作为协方差奇异时的备份（`PQ/pyqcd/analysis/_tmd_ratio.py:1516-1812`）。

#### 5.4.2 平台、激发态与拟合风险

选择平台窗口时必须同时满足：

- **三点平台**：有效基态振幅 $B_{00,\rm eff}(t_{\rm sep})$ 在窗口内平坦，不能只看某个联合拟合显著；窗口边界/拟合模型变化应给出一致的 $c_0$；
- **噪声 horizon**：$C_2$ 一旦进入噪声区，$C_3/C_2$ 误差按 $1/|C_2|$ 放大；`select_plateau_window` 用 C2 信噪比 horizon 定窗口上界，并用 ratio 误差增长门控，避免用 ratio 自身挑最优窗口（`PQ/pyqcd/analysis/_tmd_ratio.py:1516-1731`）；
- **参数可辨识**：相关参数会互相交换显著性；例如固定插入时间下 $B_{00}$ 与 $B_{01}$ 强反相关，单参数 $B_{00}$ 的高显著可能被组合 $P(t_{\rm ins})=B_{00}+B_{01}e^{-\Delta E t_{\rm ins}}$ 抵消；应报告组合量与平台检验（`PQ/docs/gluon_tmd_analysis_notes_20261029.md:80-145`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:230-300`）；
- **协方差秩**：$N_c$ 组态 delete-one jackknife 的协方差秩最多 $N_c-1$；自由度不足时多参数联合拟合会退化，`chi2/dof` 小不等于参数被约束；
- **拟合状态与物理接受分离**：代码返回 `fit_status`、`effective_rank`、`sample_rank`、`fit_quality_status`、`physical_result_status`；历史脚本的 `c0` 显著性不能自动升级为物理矩阵元或 physical acceptance（`PQ/pyqcd/analysis/_tmd_ratio.py:610-790`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:192-231`）。

### 5.5 统计重采样、delete-one jackknife 与误差

#### 5.5.1 中心值与 delete-one

记 $N=N_c$。对每个观测量 $o$（可以是 $(z,b,\text{component},\dots)$ 的组合），令

$$
C_3=\frac1N\sum_c \mathcal C_{3,c}\quad\text{（或上面的逐源协方差定义）},
\qquad
C_2=\frac1N\sum_c C_{2,c}.
$$

代码 `covariance_ratio_estimator` 的 delete-one 复制品为：剔除组态 $k$ 后重新计算 $C_3^{(-k)}$、$C_2^{(-k)}$，再

$$
R^{(-k)}=\frac{C_3^{(-k)}}{C_2^{(-k)}},
\qquad
\bar R_{JK}=\frac1N\sum_{k=1}^N R^{(-k)},
$$

$$
\sigma_{\operatorname{Re}R}
=\sqrt{\frac{N-1}{N}\sum_{k=1}^N
\left(\operatorname{Re}R^{(-k)}-\operatorname{Re}\bar R_{JK}\right)^2},
$$

$$
\sigma_{\operatorname{Im}R}
=\sqrt{\frac{N-1}{N}\sum_{k=1}^N
\left(\operatorname{Im}R^{(-k)}-\operatorname{Im}\bar R_{JK}\right)^2},
$$

$$
R_{JK,\rm bias\,corr.}
=N\,R-(N-1)\bar R_{JK}.
$$

实/虚误差分开保存；协方差由同一组 delete-one 复制品构造（`store_jackknife_samples=True`），不能实/虚独立造样本。`do_jackknife=False` 时误差与 jackknife 均值必须写 NaN，不能填 0 伪装成零误差。完整实现与返回六/七元组见 `PQ/pyqcd/analysis/_gradient_flow_ratio.py:399-601`。

#### 5.5.2 Bootstrap 与索引纪律

非 jackknife 路径（旧 TMD ratio 工作流）用 bootstrap 重采样数 `bootstrap_samples`（默认 200，生产应显式提高并记录）；`Nsample` 是重采样轴，不能与 `Nconf` 混同（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1055-1175`；`PQ/pyqcd/analysis/_tmd_ratio.py:610-790`）。源分辨 v3 入口把 `conf_ids`、`source_resolved_c2=True`、`c2_source_length`、`input_index_schema` 与 `input_index_sha256` 写入结果；任何跨 `z,b,ell,tau,±z,P_z` 的统计量必须共享同一组态索引/顺序，不能各自排序后合并（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1296-1427`）。

#### 5.5.3 误差传播到 $c_0$ 与下游

从 ratio 到 $c_0$ 的拟合在重采样副本上逐样本进行；协方差/SVD 参数、窗口与 `chi2` 需保存。若某 $(z,b)$ 的协方差奇异或样本不足，状态应标为 `statistically_unidentifiable`，不能静默用伪逆给出看似有限的参数。单位、方向、`tsep` 交集、`flow_tau` 等 metadata 应与样本轴绑定。

---

## 6. 重整化 I：非定域胶子双局域的 UV 结构与梯度流方案

### 6.1 非定域 Wilson 线算符的 UV 发散

即使把场强插入处理成有限格距裸算符，非定域双局域算符仍有两类 UV 结构：

1. **Wilson 线自能/线质量**：沿线的自能贡献正比于线长 $|z|$ 的线性发散；在连续极限中通常写为 $e^{\delta m|z|}$ 的指数因子（不同文献对 $\delta m$ 符号约定相反）。
2. **端点与短距 Wilson 线发散**：当两个场强插入靠近（$z,b_\perp\to0$）或 Wilson 线回到同一点时，出现端点对数发散与算符混合；局域 $z=0$ 极限不能直接套用非局域端点公式。

对固定 $z\ne0$，若没有显式方案转换，改变流时间会同时改变 UV scheme、Wilson 线自能和短距 OPE 系数，因此不能把“流时间扫描”简单解释为降噪。梯度流提供一个**短距 scheme**：正流时间使流化场光滑、流化局域规范不变算符在 $t_f>0$ 有限，但非定域 Wilson 线算符仍需小流时间展开、端点系数和线质量转换（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:287-330`）。

### 6.2 小流时间展开与辅助场推导

在 $t_f$ 足够小、格距足够细且不吞没物理分离的窗口，有 scheme 匹配关系

$$
\mathcal O^{\rm GF}(t_f,z,b)
=\sum_k C_k(t_f,\mu,z,b)\,\mathcal O_k^{\rm MSbar}(z,b;\mu)
+\mathcal O(t_f),
$$

其中 $O(t_f)$ 包含高维算符、$t_f/z^2$ 和 $t_f\Lambda_{\rm QCD}^2$ 修正。对非定域 Wilson 线，关键是把线匹配化为局域 current 匹配（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:331-450`；`PQ/skills/donghx/Markdown/gradient_flow_gluon.md:38-115`）：

1. 引入一维伴随辅助场 $h_v$ 描述沿空间类方向 $v$ 的 Wilson 线：
   $$
   \mathcal L_h=\bar h_v(x)\,(i v\cdot D)h_v(x),
   $$
   积分掉 $h_v$ 后其传播子给出
   $$
   \langle h_v(x)\bar h_v(0)\rangle\propto W_v(x,0)\,\theta(v\cdot x).
   $$
2. 相对于 Wilson 线方向 $v$（本文取 $v\parallel z$），把场强分解为
   $$
   g_\parallel^{\mu\nu}=\frac{v^\mu v^\nu}{v^2},\qquad
   g_\perp^{\mu\nu}=g^{\mu\nu}-g_\parallel^{\mu\nu},
   $$
   $$
   F_{\parallel\perp}^{\mu\nu}
   =g_\parallel^{\mu\alpha}g_\perp^{\nu\beta}F_{\alpha\beta},
   \qquad
   F_{\perp\perp}^{\mu\nu}
   =g_\perp^{\mu\alpha}g_\perp^{\nu\beta}F_{\alpha\beta}.
   $$
   对 $v$ 沿 $z$ 的直线，$F_{tx},F_{ty},F_{xy}$ 都不含 $z$ 指标，属于 $F_{\perp\perp}$ 类型。
3. 定义局域 currents
   $$
   J_{\parallel\perp}^{\mu\nu}=gF_{\parallel\perp}^{\mu\nu}h_v,
   \qquad
   J_{\perp\perp}^{\mu\nu}=gF_{\perp\perp}^{\mu\nu}h_v,
   $$
   分别计算它们在 GF 与 ${\rm MSbar}$ 方案下的短距匹配：
   $$
   J_i^{\rm GF,R}(t_f,x)
   =c_i(t_f,\mu)\,J_i^{\rm MSbar}(x,\mu)+\mathcal O(t_f),
   \qquad i\in\{\parallel\perp,\perp\perp\}.
   $$
4. 由于辅助场已吸收 Wilson 线自能，不同位置的局域 current 之间除已减除的线质量外不再产生新的 UV 发散；两端匹配系数相乘，得到双局域关系
   $$
   \mathcal O_{ij}^{\rm GF,R}(t_f,z)
   =e^{\delta m_A(t_f)|z|}\,
   c_i(t_f,\mu)c_j(t_f,\mu)\,
   \mathcal O_{ij}^{\rm MSbar}(z,\mu)
   +\mathcal O(t_f).
   $$
   反向转换即
   $$
   \boxed{
   \mathcal O_{ij}^{\rm MSbar}(z,\mu)
   =\frac{e^{-\delta m_A(t_f)|z|}}
   {c_i(t_f,\mu)c_j(t_f,\mu)}
   \,\mathcal O_{ij}^{\rm GF,R}(t_f,z)
   +\mathcal O(t_f).}
   $$

#### 6.2.1 一圈匹配系数与线质量

定义

$$
L_\tau(\mu)\equiv\ln\!\left(2\mu^2t_f e^{\gamma_E}\right),
\qquad t_f\ \text{单位 GeV}^{-2}.
$$

Brambilla–Wang 的一圈结果（在 SU(3) 中 $C_A=3$）为

$$
\boxed{c_{\parallel\perp}(t_f,\mu)=1+\mathcal O(\alpha_s^2),}
$$

$$
\boxed{c_{\perp\perp}(t_f,\mu)
=1+\frac{\alpha_s(\mu)C_A}{4\pi}L_\tau(\mu)
+\mathcal O(\alpha_s^2),}
$$

$$
\boxed{\delta m_A(t_f)
=-\frac{\alpha_s(\mu)C_A}{4\pi}\sqrt{\frac{2\pi}{t_f}}
+\mathcal O(\alpha_s^2).}
$$

（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:370-450`；`PQ/skills/donghx/Markdown/gradient_flow_gluon.md:392-459`。）符号约定必须与代码一致：PyQCD `_gradient_flow_quasi.coefficients` 返回上述 $\delta m_A$（负值），并在 `match_one` 中乘

$$
\texttt{line}(z)=\exp\!\left(-\delta m_A\,|z_{\rm GeV^{-1}}|\right)
=\exp\!\left(+\frac{\alpha_s C_A}{4\pi}
\sqrt{\frac{2\pi}{t_f}}\,|z|\right),
$$

同时按端点类型乘 $1/c_i c_j$（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:147-226,440-460`）。这与上式反转换中的 $e^{-\delta m_A|z|}$ 完全一致。若采用其他文献的 $\delta m$ 反号约定，必须把线质量因子和端点系数同步改写，不能只改一处。

### 6.3 非极化与螺旋度的端点因子

对 $v\parallel z$：

- **非极化**：$F_{tx},F_{ty},F_{xy}$ 的两个端点都属于 $F_{\perp\perp}$，因此 $T_U$ 与 $S_U$ 共用同一因子：

  $$
  \boxed{
  Z_U(t_f,z;\mu)=\kappa_F^2\,
  \frac{e^{-\delta m_A|z|}}
  {c_{\perp\perp}^2(t_f,\mu)},}
  $$

  $$
  \mathcal O_U^{\rm MSbar}
  =Z_U\left(T_U^{\rm GF}-S_U^{\rm GF}\right)
  +\mathcal O(t_f).
  $$

  建议先分别乘 $T_U,S_U$ 再相减，以保留三个数组（$T_U,S_U,T_U-S_U$）做 tensor identity 检查（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:515-637`）。

- **螺旋度**：$H_{\mu\nu}=F_{\mu\nu}W\widetilde F_{\mu\nu}$ 中，dual 把原点端从 $\perp\perp$ 映到 $\parallel\perp$（或反之），所以每个 primitive 的匹配乘积是 $c_{\parallel\perp}c_{\perp\perp}$：

  $$
  \boxed{
  Z_H(t_f,z;\mu)=\kappa_F^2\,
  \frac{e^{-\delta m_A|z|}}
  {c_{\parallel\perp}(t_f,\mu)c_{\perp\perp}(t_f,\mu)},}
  $$

  $$
  \mathcal O_{H,\rm odd}^{\rm MSbar}
  =Z_H\left[(T_H-S_H)^{\rm GF}(+z)
  -(T_H-S_H)^{\rm GF}(-z)\right]
  +\mathcal O(t_f).
  $$

  代码中 $H$ 的 dual 放在原点端点；$\widetilde F_{tx}=-F_{yz}$、$\widetilde F_{ty}=-F_{zx}$、$\widetilde F_{xy}=F_{zt}$（第 3.2 节），因此三项都含一个 $\parallel\perp$ 端点；这给出 $Z_H$ 的候选端点因子化一圈匹配（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:699-938`；`PQ/skills/donghx/Markdown/gradient_flow_gluon.md:511-700`）。**严格限定**：Brambilla–Wang 直接给出了局域 $c_{\parallel\perp},c_{\perp\perp}$ 及 $C_{\parallel\perp}=c_{\parallel\perp}^2$、$C_{\perp\perp}=c_{\perp\perp}^2$；Euclidean helicity 双局域的完整 partonic matching 并未在该文献中单独给出，$C_{\Delta g}=c_{\parallel\perp}c_{\perp\perp}$ 属于端点因子化的推导结果，应通过独立的一圈 helicity partonic 计算验证，并检查 dual 与 flow matching 的可交换性、Euclidean 相位与额外张量混合（`PQ/skills/donghx/Markdown/gradient_flow_gluon.md:662-700`）。代码 metadata 把 `helicity_physical` 与 `legacy_plus_combined` 分开，后者只能诊断（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:266-587`）。

### 6.4 $z=0$ 局域 spin-2 转换与策略

$z=0$ 时 Wilson 线退化，非局域端点公式不再适用；代码默认 `z0_policy="nan"`（输出 NaN，`nan_fail_closed`），或 `"reject"` 直接拒绝。对非极化局域组合可使用局部 spin-2 转换（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:198-226,500-560`）：

$$
C_{\rm loc}(t_f,\mu)
=1+\frac{\alpha_s C_A}{4\pi}
\left[\frac{11}{3}\left(\ln(2\mu^2t_f)+\gamma_E\right)+\frac{7}{3}\right]
+\mathcal O(\alpha_s^2),
$$

$$
R_{\rm loc,MS}=(2-C_{\rm loc})\,R_{\rm loc,flow}.
$$

`local_spin2_coefficients` 返回 `(C_loc, 2-C_loc, t_gev)`；`match_one` 的 `z0_policy="spin2_local"` 只改写无极化物理组合的局域点（默认优先作用于无迹/连接场 projection），其他局域分量仍保持 NaN。`z0_policy="legacy_endpoint"` 仅用于显式复现旧端点外推，不能声明 `physical_acceptance`。

### 6.5 绝对场归一化、端点阶数与物理接受门

`match_one` 把端点转换拆成以下可控层次（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:266-587`）：

- `endpoint_order=1`（默认）：使用重求和形式 $1/c_{\perp\perp}^2$、$1/(c_{\parallel\perp}c_{\perp\perp})$，与历史产物逐位冻结；
- `endpoint_order=2`：调用 `_nnlo.gluon_endpoint_factor` 的严格二圈级数逆，含两圈端点系数；与 `order=1` 差 $O(\alpha_s^2)$，不能在同一张表中混用；
- `kappa_F`：可选有限正数，按 `kappa_F**2` 乘双局域；未提供时 metadata 明记绝对归一化未完成，而不是默认 1；
- **物理接受门** `physical_acceptance=True` 要求：显式 `kappa_F`、`absolute_normalization_validated=True`、非空 `normalization_provenance`、显式且全 True 的 `window_mask`、`helicity_mode="helicity_physical"`、`z0_policy="spin2_local"`。这些只是输入条件门；即使全通过，metadata 仍明记 `light_cone_matching="not_applied"`，所以不能据此宣称完整 TMD 方案闭合。

特别注意 `match_one` 输出轴仍保留 `(projection,channel,orientation,component,z,t)`；它不改变 raw 正负方向、不做 Fourier，也不应用 soft/rapidity/LaMET 核。`endpoint_order=2` 只是两端点/局域归一化的两圈入口，不等于两圈 LaMET 匹配核（后者在 `tmd_matching_hybrid` 中只接受一圈，`matching_order=2` 会抛 `NotImplementedError`；`PQ/pyqcd/renorm/_tmdextract.py:772-975`）。

### 6.6 流时窗口、自然尺度与 SFTX 的边界

小流时间展开的有效窗口至少要求（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:287-330`）：

$$
\frac{a^2}{t_f}\ll1,\qquad
\sqrt{8t_f}\ll |z|,\ |b_\perp|,\qquad
t_f P_z^2\ll1,\qquad
t_f\Lambda_{\rm QCD}^2\ll1.
$$

若选自然流时标度

$$
\mu_\tau=\frac{e^{-\gamma_E/2}}{\sqrt{2t_f}},
\qquad
L_\tau(\mu_\tau)=0,
$$

一圈显式对数消失，但线质量因子 $e^{-\delta m_A|z|}$ 仍然存在，且需把结果演化到统一分析标度 $\mu$；自然尺度不是免除 matching 的理由（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:585-637`）。

SFTX（small-flow-time expansion）在代码中的另一入口是局域算符匹配系数 `sftx_gluon_matching_coeff`（`PQ/pyqcd/renorm/_tmdextract.py:1032-1069`）：

$$
O_{\rm MSbar}(\mu)
=\left[1+\frac{\alpha_s(\mu)}{4\pi}c(t_f,\mu)\right]O_{\rm flow}(t_f),
\qquad
c(t_f,\mu)=2b_0\left[\ln(2\mu^2t_f)+\gamma_E\right],
$$

其中 $b_0=11-2N_f/3$。这是局域算符（如能量密度/能动张量类）的 SFTX 一圈系数；**不要把它与 6.2 节非定域 Wilson 线端点转换 $Z_U,Z_H$ 或第 8 节准 TMD 匹配核混为同一个系数**。`match_one` 只完成有限流端点转换，metadata 状态为 `flow_to_MSbar_quasi_scheme_conversion_diagnostic`；它不执行 soft、rapidity、LaMET 或连续极限（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:1-100`；`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:1-75`）。

---

## 7. 重整化 II：自重整化、$Z_R$、短距 OPE、hybrid 与软因子

### 7.1 $z=0$ 归一化与自重整化比值

最简单的形状归一化是逐样本、逐横向 $b$ 除 $z=0$ 裸矩阵元：

$$
h_R^{(z0)}(z,b;P_z)=\frac{c_0(z,b;P_z)}{c_0(0,b;P_z)}.
$$

代码 `pipeline._tmd9.self_renormalize(c0)` 对 `(Nsample,nz,nb)` 输入逐样本执行 $c_0[:,0:1,:]$ 归一；它保留复数 dtype、拒绝 NaN/Inf 和零分母、`z=0` 必须是轴 1 首元素；返回的 `norm` 是视图（`PQ/pyqcd/pipeline/_tmd9.py:3736-3819`）。它是**形状归一化诊断**，不是完整的 $Z_R(z,a,\mu)$、零动量混合方案或 soft/rapidity subtraction；在 metadata 中必须明确写出这一性质（`PQ/docs/report_gluon_tmd_gradient_flow_20260828.tex:440-479`）。

另一种“自重整化比值”是选短距参考点 $z_s$：

$$
R(z,b)=\frac{O(z,b)}{O(z_s,b)}
\qquad(\texttt{self\_renormalized\_ratio},\ \text{默认 }z_s=2),
$$

它只适用于同一 $b$ 网格/同一矩阵元数组，分母为零时 NumPy 可能产生 inf/nan，需要调用方检查（`PQ/pyqcd/renorm/_tmd.py:1076-1093`）。这两种比值不能与下面的非微扰 $Z_R$ 参数化混为同一物。

### 7.2 短距局域 OPE、$Z_{\rm MS}$ 与张量投影

#### 7.2.1 局域 short-distance OPE 系数

在短距 $z\to0$ 区域，非局域矩阵元可写成局域算符的 OPE。PyQCD 的胶子局域 NLO 系数（`a_s=\alpha_s/(4\pi)`，$L_z=\ln(\mu^2z^2e^{2\gamma_E}/4)$，$z$ 单位 GeV$^{-1}$）为（`PQ/pyqcd/renorm/_gluon_short_distance.py:206-280`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:20-60`）：

| 投影 | $C_g^{(2)}$ | $C_\Sigma^{(2)}$ |
|---|---|---|
| $T$ | $1+a_s(5L_z+20)$ | $a_s(40-32L_z)/9$ |
| $S$ | $1+a_s(5L_z+12)$ | $a_s(24-32L_z)/9$ |
| $T-S$ | $1+a_s(5L_z+16)$ | $a_s(32-32L_z)/9$ |

标量系数为

$$
C_g^{(0)}=1+a_s C_A\left(\frac92-2L_z\right),
\qquad
C_m^{(0)}=a_s C_F\left(L_z-\frac23\right).
$$

局部静态张量投影关系：

$$
D_T=\frac23X_g+\frac16Y_g,\quad
D_S=-\frac23X_g+\frac16Y_g,\quad
D_{T-S}=\frac43X_g,\quad
D_{T+S}=\frac13Y_g.
$$

相应的 OPE 矩阵元：

$$
h_T^{\rm OPE}
=\frac23\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right)
+\frac16 C_g^{(0)}Y_g+2C_m^{(0)}Y_m,
$$

$$
h_S^{\rm OPE}
=-\frac23\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right)
+\frac16 C_g^{(0)}Y_g+2C_m^{(0)}Y_m,
$$

$$
h_{T-S}^{\rm OPE}
=\frac43\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right),
$$

其中 $X_g,X_\Sigma,Y_g,Y_m$ 是局域/静止态矩阵元分量。绝对与归一参照分别为

$$
Z_{\rm MS}^{\rm abs}=h^{\rm OPE},
\qquad
Z_{\rm MS}^{\rm norm}=\frac{h^{\rm OPE}}{D_A}
\quad(A=T,S,T-S),
$$

其中 $D_A$ 取对应的 $D_T,D_S,D_{T-S}$；代码函数 `gluon_local_short_distance_ope`、`gluon_local_zms_reference`、`gluon_local_mixing_from_projection` 实现这些代数（`PQ/pyqcd/renorm/_gluon_short_distance.py:281-381`）。局域混合因子为

$$
\zeta_{{\rm eff},T}=\frac{4X_{g,f}+Y_{g,f}}{4X_g+Y_g},\qquad
\zeta_{{\rm eff},S}=\frac{-4X_{g,f}+Y_{g,f}}{-4X_g+Y_g},\qquad
\zeta_{{\rm eff},T-S}=\frac{X_{g,f}}{X_g}.
$$

显式归一化端点因子（含调用方必须给出的局域混合系数 $j_1,j_2$）为

$$
K_{\rm norm}
=1+a_s(j_1-2b_1)
+a_s^2\left(j_2+3b_1^2-2b_2-2b_1j_1\right),
\qquad
b_1=C_A L_f,
$$

其中 $b_2$ 来自 `_nnlo` 两圈闭式，$j_1,j_2$ 在参考材料中没有数值闭式，必须由调用方显式提供；$j_1=j_2=0$ 时 $K_{\rm norm}$ 退化为 `gluon_endpoint_factor('U')` 的 $K_g$（`PQ/pyqcd/renorm/_gluon_short_distance.py:382-418`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:40-60`）。

#### 7.2.2 $Z_{\rm MS}(z,\mu)$ 形式

`_zr.py` 的一圈 ${\rm MSbar}$ 因子为（`PQ/pyqcd/renorm/_zr.py:229-256`）：

$$
Z_{\rm MS}(z_{\rm GeV},\mu)
=1+\frac{\alpha_s(\mu)C_A}{4\pi}
\left[\frac53\log\!\left(\frac{z_{\rm GeV}^2\mu^2}
{4e^{-2\gamma_E}}\right)+3\right]+O(\alpha_s^2)
=1+a_s C_A\left(\frac53L_z+3\right)+\cdots .
$$

这里 $L_z=\ln(\mu^2z^2e^{2\gamma_E}/4)$；注意它与 7.3 节的 $C_0$（ratio 方案短距系数）不是同一个量：$C_0$ 使用 $\bar\alpha=\alpha_sC_A/(2\pi)$ 和常数 $8/3$，且 $z=0$ 有显式局域约定；虽然对数项系数在 $SU(3)$ 下同阶，常数项/适用范围不同，不得直接互换。

### 7.3 胶子 ratio 短距系数 $C_0$ 与新老约定

PyQCD 当前实现的胶子 ratio-scheme 短距系数为（`PQ/pyqcd/renorm/_gluon_short_distance.py:429-478`）：

$$
C_0(z,\mu;z_s)
=1+\bar\alpha\left[\frac56 L_z(z_{\rm eff})+\frac83\right],
\qquad
\bar\alpha=\frac{\alpha_s C_A}{2\pi},
\qquad
L_z(z_{\rm eff})=\ln\!\left(\frac{\mu^2z_{\rm eff}^2e^{2\gamma_E}}4\right),
$$

其中 $z_{\rm eff}=\min(|z|,z_s)$（未给 $z_s$ 时 $z_{\rm eff}=|z|$）；$z=0$ 按局域约定 $C_0(0)=1$，不对 $z=0$ 取对数。代码 `gluon_short_distance_c0` 给出数值示例：$z=0.15$ fm、$\mu=2$ GeV、$\alpha_s=0.296$ 时 $C_0=1.4482477114698424$。

**历史约定**：`_tmdextract.scheme_c0_coefficient` 使用旧的

$$
c_0^{\rm old}(z)=\frac56 L_z(z_{\rm eff})+\frac32,
\qquad z_{\rm eff}=\min(|z|,0.25\ {\rm fm}),
$$

并令 $z=0$ 时 $c_0=0$；`apply_scheme_c0_correction` 以 $-\alpha_s C_A/(2\pi)c_0$ 修正（`PQ/pyqcd/renorm/_tmdextract.py:433-497`）。新函数用常数 $8/3$（对 $C_0$ 常数 $16/3$），旧函数用 $3/2$（对 $C_0$ 常数 $3$）；这是**方案/常数版本差异**，不能在同一数据集或同一张表中混用，报告必须注明使用哪一个入口与 $z_s$（`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:1-20,60-90`；`docs/absorb_pyqcd_20261226.md`（本库） 的胶子匹配适配矩阵也明确记录了这一边界）。

### 7.4 非微扰 $Z_R$ 全局参数化与 $h_B$ 数据集

#### 7.4.1 $Z_R$ 的指数参数化

代码 `th_ZR` 使用如下拟合形式（`z` 由 fm 换到 GeV$^{-1}$，`a` 是格距 GeV$^{-1}$；`PQ/pyqcd/renorm/_zr.py:331-368`）：

$$
\begin{aligned}
\ln Z_R(z)
={}&k\frac{z_{\rm GeV}}{a\ln(a\Lambda)}
+\frac{5C_A}{3b_0}
\ln\!\left(\frac{\ln(1/(a\Lambda))}{\ln(\mu/\Lambda)}\right)
+\frac12\ln\!\left(1+\frac{d}{\ln(a\Lambda)}\right)^2\\
&+(m_0+m_2a^2)z_{\rm GeV}
+f_1a+f_2a^2,
\end{aligned}
$$

其中 nf=3 时 $b_0=9$（代码冻结 `_B0_NF3`，不随外部 nf 变化）；参数 $(k,d,m_0,m_2,\Lambda,f_1,f_2)$ 由数据拟合。这个形式把线性发散（$kz/[a\ln(a\Lambda)]$）、质量平移、对数重求和和格距修正组织在一起；它本身是拟合参数化，不是从第一性原理唯一导出的闭式。

#### 7.4.2 对数 $h_B$ 的分段拟合

`th_hB` 对 `z_gev <= z1_gev`（默认 `z1_fm=0.301`）用短距 $Z_{\rm MS}$ 加线性质量项，对长距用非微扰节点 $g_1,\dots,g_{14}$（`PQ/pyqcd/renorm/_zr.py:268-328`）：

$$
\begin{aligned}
\log h_B(z)
={}&\frac{k z_{\rm GeV}}{a\ln(a\Lambda)}
+\frac{5C_A}{3b_0}\ln\!\left(\frac{-\ln(a\Lambda)}{\ln(\mu/\Lambda)}\right)
+\frac12\ln\!\left(1+\frac{d}{\ln(a\Lambda)}\right)^2
+f_1a+f_2a^2\\
&+\begin{cases}
\ln\!\left(1+\dfrac{\alpha_s(\mu)C_A}{4\pi}
\left[\dfrac53\ln\!\left(\dfrac{z_{\rm GeV}^2\mu^2}{4e^{-2\gamma_E}}\right)+3\right]\right)
+(m_0+m_2a^2)z_{\rm GeV}, & z\le z_1,\\[1ex]
g_j\ \text{（逐节点按输入顺序）}, & z>z_1.
\end{cases}
\end{aligned}
$$

`build_hB_dataset` 先把比值 $c_0(z)$ 用 $z=0$ 归一为 $h_B(z)=c_0(z)/c_0(0)$，再线性插值到目标 $z$ 网格；输入要求 $z$ 从 0 开始、严格递增、$c_0(0)\ne0$，插值后 $h_B$ 必须有限且 $>0$（`PQ/pyqcd/renorm/_zr.py:544-627`）。全局拟合 `fit_ZR` 使用 21 个参数 $(k,d,m_0,m_2,\Lambda,g_1\ldots g_{14},f_1,f_2)$ 的联合 $\chi^2$，`fit_ZR_samples` 对每个 bootstrap/jackknife 样本重拟合，收集参数分布（`PQ/pyqcd/renorm/_zr.py:925-1012`）。它属于“参数化非微扰方案骨架”，需要多样本协方差、多系综/多流时间一致性和独立方案交叉检查；不能只看单次拟合的 $\chi^2$。

### 7.5 Hybrid 方案、大 $\lambda$ 尾与 Fourier 尾部

#### 7.5.1 短距/长距拼接

`hR_z_Pz` 与 `tmd_renormalize_hybrid` 实现 hybrid 方案（`PQ/pyqcd/renorm/_hybrid.py:96-185`；`PQ/pyqcd/pipeline/_tmd9.py:3822-3905`）：给定拼接点 $z_s$，对每个 $z$ 计算 $\lambda=z_{\rm GeV}P_z$，并取

$$
h_R(z,b;P_z)=
\begin{cases}
\dfrac{h_R(z,b;P_z)}{h_R(z,b;P_z=0)}, & |z|<z_s,\\[2ex]
\dfrac{h_R(z,b;P_z)}{Z_R(z)}\,\eta_s,
\qquad \eta_s=\dfrac{Z_R(z_s^{\rm long})}{h_R(z_s^{\rm long},b;P_z=0)},
& |z|\ge z_s.
\end{cases}
$$

其中长距锚点 $z_s^{\rm long}$ 是 $|z|\ge z_s$ 的首个节点（`hR_z_Pz` 的 docstring 写作 `η_s = zr_fit[0]/hR_0[0]` 于长距侧，`tmd_renormalize_hybrid` 明确用首个长距索引 `switch_index`）。在 $z=z_s$ 处两段相等：

$$
\frac{h(z_s,P_z)}{h(z_s,0)}
=\frac{h(z_s,P_z)}{Z_R(z_s)}\frac{Z_R(z_s)}{h(z_s,0)},
$$

因此连续拼接；但 $Z_R$ 的拟合误差与 $h_R(z,0)$ 的归一误差都会进入 $\eta_s$，需要协方差传播。`tmd_renormalize_hybrid` 当前把输入转成 `float`，只支持实数语义（会丢弃复数虚部）；螺旋度复数通道不能直接依赖该入口（`PQ/pyqcd/pipeline/_tmd9.py:3822-3905` 的 Notes）。

#### 7.5.2 大 $\lambda$ 外推与 Fourier 截断

大 $\lambda$ 尾部模型为（`PQ/pyqcd/renorm/_hybrid.py:188-327`）：

$$
h_R(\lambda)\sim l_1\,\lambda^{-a_1}\,e^{-\lambda/\lambda_0},
\qquad \lambda=z_{\rm GeV}P_z,
$$

`fit_hR_lambda` 在 $[\lambda_{\min},\lambda_{\max}]$ 用加权 $\chi^2$ 拟合 $(l_1,a_1,\lambda_0)$，要求区间内至少 4 个正 $\lambda$ 节点，并用 Jacobian 秩检查参数可识别性（对角权重或完整 bootstrap 协方差 + pinv）；`hR_lambda` 在 $\lambda\le\lambda_{\rm extra}$ 插值、之外用解析尾，默认不允许超出实测最大 $\lambda$ 外推；`hR_x` 可显式选择尾部模型 `'none'`、`'power_exp'`、`'la_nla'`，默认 `'none'` 与历史行为逐位一致但截断误差未量化（`PQ/pyqcd/renorm/_hybrid.py:330-574`）。`hR_x` 的 Fourier 约定是

$$
\texttt{transform='cos'}:\quad
\frac1\pi\int_0^{\lambda_{\max}}\cos(x\lambda)h_R(\lambda)\,d\lambda,
$$

$$
\texttt{transform='hermitian'}:\quad
\frac1\pi\int_0^{\lambda_{\max}}
\left[\cos(x\lambda)\operatorname{Re}h_R
+\sin(x\lambda)\operatorname{Im}h_R\right]d\lambda,
$$

数值上用 4096 个均匀 $\lambda$ 节点和固定左端梯形增量；它与 `_tmdextract.quasi_tmd_pdf` 的标准梯形 $1/(2\pi P_z)$ 归一不同，不能把两者结果直接相加或混用（第 8.1 节）。

### 7.6 矩形 Wilson 圈软因子与 SDR

#### 7.6.1 矩形 Wilson 圈

`_soft.Z_E(gauge,r,b_perp,...)` 调用 `pyqcd.gauge.wilson_rectangle` 计算平面内矩形 Wilson 圈的空间平均归一（`PQ/pyqcd/gauge/_observables.py:285-371`；`PQ/pyqcd/renorm/_soft.py:201-229`）：

$$
Z_E(r,b_\perp;1/a)
=\left\langle \frac1{N_c}\operatorname{Re}\operatorname{Tr}
W_{\square}(x;r,b_\perp)\right\rangle_x ,
$$

路径为沿 $z$ 方向 $r$ 步、横方向 $b_\perp$ 步、反向 $r$ 步、反向 $b_\perp$ 步，回程显式共轭转置；零长度返回单位圈 1。`sqrt_Z_E` 要求 $Z_E$ 为严格正实数（复数须虚部为零）后开方；`rapidity_subtraction(h,...)` 返回

$$
h^{\rm sub}(z,b_\perp)=\frac{h(z,b_\perp)}{\sqrt{Z_E(r,b_\perp;1/a)}}.
$$

#### 7.6.2 一圈 ${\rm MSbar}$ 参照与 SDR 因子

`msbar_tmd_reference_matrix_element` 的一圈短距参考矩阵元为（`PQ/pyqcd/renorm/_soft.py:264-364`）：

$$
h_{\rm MSbar}(z,b_\perp;\mu)
=1+\frac{\alpha_sC_F}{2\pi}\left[
\frac12+\frac32\ln\!\left(\frac{\mu^2(b_\perp^2+z^2)e^{\gamma_E}}4\right)
-\frac{2z}{b_\perp}\arctan\!\left(\frac{z}{b_\perp}\right)\right]
+\mathcal O(\alpha_s^2),
$$

要求 $b_\perp>0$，$z,b_\perp$ 采用 fm 或显式 GeV$^{-1}$；对数参数须为正。SDR 因子与完整链（`PQ/pyqcd/renorm/_soft.py:367-473`）：

$$
Z_O(1/a,\mu,\Gamma)
=\frac{h_{\rm ref}}
{\sqrt{Z_E(r_{\rm ref},b_{\rm ref};1/a)}\,h_{\rm MSbar}^{\rm ref}},
$$

$$
h^{\rm SDR}(z,b_\perp;\mu)
=\frac{h_{\rm target}/\sqrt{Z_E(r_{\rm target},b_{\rm target})}}
{Z_O(1/a,\mu,\Gamma)}
=\frac{(h_{\rm target}/\sqrt{Z_E^{\rm target}})}
{(h_{\rm ref}/\sqrt{Z_E^{\rm ref}})/h_{\rm MSbar}^{\rm ref}}.
$$

若 target=reference，该式回到 $h_{\rm MSbar}^{\rm ref}$。注意：`h_MSbar` 是短距微扰参考矩阵元，不是完整 soft 函数；`Z_E` 必须与主算符共享流时间、表示、方向、转角和长度，否则只是形式比。PyQCD 的 `soft_function_intrinsic(R_square,...)` 实际返回线性归一 `R/R[0]`（不是平方），仅是内禀软函数归一框架；`tmd_matching_hybrid` 的 `soft_factor=1` 与 `cs_kernel=0` 会在 metadata 标为 proxy 并保持 `physical_acceptance=False`（`PQ/pyqcd/renorm/_tmdextract.py:743-771,772-975`；`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:175-185`）。当前真实系综主链没有显式测量同几何矩形 Wilson 圈软因子；因此 soft/rapidity 仍是未闭合项，不能用默认值替代测量。

---

## 8. 从格点矩阵元到光锥 TMD-PDF：Fourier、CS 核与匹配

### 8.1 准 TMD 的 Fourier 变换约定

#### 8.1.1 `quasi_tmd_pdf` 的离散公式

`_tmdextract.quasi_tmd_pdf` 接受正半轴 $z\ge0$ 的 $h_R(z,b;P_z)$，按 Hermitian 延拓 $h_R(-z)=h_R(z)^*$，在 $z\in[0,z_{\max}]$ 上做标准梯形积分（`PQ/pyqcd/renorm/_tmdextract.py:1-60,133-264`）：

$$
\begin{aligned}
x\,\widetilde g(x,b_\perp;P_z)
&=\frac{1}{\mathcal N}\frac{1}{2\pi P_z}
\int_{-\infty}^{\infty}dz\,e^{-i x P_z z}\,h_R(z,b_\perp;P_z)\\
&=\frac{1}{2\pi P_z\,\mathcal N}\,
2\int_0^{z_{\max}}dz\,
\left[\cos(xP_z z)\operatorname{Re}h_R(z)
+\sin(xP_z z)\operatorname{Im}h_R(z)\right],
\end{aligned}
$$

$$
\mathcal N=\frac{P_z^2}{P_t^2},
\qquad
P_t=\sqrt{M_N^2+P_z^2}\ \ (M_N=0.94\ {\rm GeV}\ \text{默认}),
$$

其中 $z$ 在公式中为 GeV$^{-1}$，代码输入 `z_grid` 为 fm 并用 `fm_to_GeV` 换到 GeV$^{-1}$；`n_pts` 在输入 $z$ 支撑上均匀细化后逐列线性插值，再用端点半权梯形积分；`z_max` 只截断不补尾；`pz_gev` 必须严格正、`z_grid` 必须从 0 开始且严格递增。代码同时保留 `quasi_pdf_gluon` 的正弦 collinear 交叉通道与 `ioffe_time_distribution` 的 $(1/\pi)\int_0\cos$ 约定；它们与本式归一化不同，不能混用（`PQ/pyqcd/renorm/_tmdextract.py:133-327`）。

`_tmd.invariant_amplitude` 是另一条早期入口，基于不变振幅 $M_{pp}(\nu,b_\perp)$：

$$
-M_{pp}(\nu,b_\perp)=\frac12\int_{-1}^1dx\,e^{-ix\nu}\,x\,g(x,b_\perp)
\quad\Longrightarrow\quad
x\,g(x,b_\perp)=-\frac2\pi\int_0^\infty d\nu\,
\cos(x\nu)\operatorname{Re}M_{pp}(\nu,b_\perp),
$$

代码要求显式给 `nu_grid`（非负、从 0 开始、严格递增、与 $M_{pp}$ 首维等长），用梯形积分截断到 $\nu_{\max}$；不处理 $\nu$ 轴插值，也不除以 $p_0^2$（`PQ/pyqcd/renorm/_tmd.py:1100-1169`）。`_hybrid.hR_x` 使用 $(1/\pi)\int_0^{\lambda_{\max}}\cos(x\lambda)h_R(\lambda)d\lambda$ 的 $\lambda=zP_z$ 约定；与 `quasi_tmd_pdf` 的 $1/(2\pi P_z)$、$P_z^2/P_t^2$ 和 $z$-空间积分前因子不同，**不能在同一个结果中叠加或混称同一归一化**（`PQ/pyqcd/renorm/_hybrid.py:412-574`）。

#### 8.1.2 偶/奇对称性与支持

- 非极化 $O_U=T_U-S_U$ 在 $z\to-z$ 下为偶（对同位旋/前向定义），physical orientation 取 $+z$ 与 $-z$ 之和；代码 `even_sum` 不除 2，若需要传统平均应显式除 2 并在所有副本一致执行。
- 螺旋度 $O_H=T_H-S_H$ 的纵向自旋相关部分为奇，取 $+z$ 与 $-z$ 之差；在 $z=0$ 理论上为零，数值上的 $O(10^{-15})$ 残差只是数值零，不得当物理信号。
- 复数输入按 $h(-z)=h(z)^*$ 延拓；若取实部过早、或强行偶化，会丢掉 $T_H+S_H$ 诊断与 helicity 相位结构。`quasi_tmd_pdf` 对实输入只积 $\cos\cdot\operatorname{Re}$；对复输入才加入 $\sin\cdot\operatorname{Im}$（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:846-879`；`PQ/pyqcd/renorm/_tmdextract.py:133-264`）。

### 8.2 Collins–Soper 核提取

#### 8.2.1 因子化与比值定义

按 PyQCD 的混合匹配约定，坐标空间 TMD 矩阵元的快度演化写为

$$
h_R(z,b_\perp;P_z,\mu,\zeta_z)
\propto \mathcal A(z,b_\perp;\mu)\,
\exp\!\left[\frac12\ln\!\left(\frac{\zeta_z}{\zeta_{\rm ref}}\right)K(b_\perp;\mu)\right],
\qquad
\zeta_z=(2|y|P_z)^2,
$$

其中 $K(b_\perp;\mu)$ 为 Collins–Soper 核（部分文献记 $\gamma_\zeta$；与文献定义可能有符号、$1/2$ 因子或 $\zeta$ 归一差异，必须按自身 factorization convention 对齐）。在相同 $z,b_\perp,\mu$（以及相同 flow/staple/方案）下取两个正动量 $P_{z1}\ne P_{z2}$ 的比值，若共同的 $\mathcal A$、软归一和端点因子对 $P_z$ 不变，则

$$
\frac{h_R(z_{\rm ref},b;P_{z1})}
{h_R(z_{\rm ref},b;P_{z2})}
\sim\left(\frac{P_{z1}}{P_{z2}}\right)^{K(b)}
\quad\Longrightarrow\quad
K(b)=\frac{\ln\left|h_R(P_{z1})/h_R(P_{z2})\right|}
{\ln(P_{z1}/P_{z2})}.
$$

PyQCD 提供两级实现：

- `cs_kernel_from_ratio(hR_pz1,hR_pz2,pz1,pz2)`：取 $z$ 轴第 0 行（$z=0$）的比值，按 $K=\ln|h_1/h_2|/\ln(pz_1/pz_2)$ 返回；适用于 LPC 2020 比值法的历史入口（`PQ/pyqcd/renorm/_tmdextract.py:535-578`）。
- `cs_kernel_two_momentum(c01,c02,pz1_gev,pz2_gev,z_ref=1,...)`：直接吃未归一的裸 $c_0(z,b)$，可选 $\texttt{z\_ref}$（默认 1，因为 $z=0$ 处 $c_0$ 没有 Wilson 线信息）、误差显著性门、同号门与显式 `k_clip`；默认不 clip，异常值应暴露而不是悄悄截断（`PQ/pyqcd/renorm/_tmdextract.py:579-686`）。
- `collins_soper_kernel(R_b,b_list,z_list,pz_gev)` 用逐 $b$ 的线性回归 $\ln R\sim a\ln P_z+b$ 提取斜率，误差由残差估计；它只做统计回归，不对 $R>0$ 以外输入做额外保护（`PQ/pyqcd/renorm/_tmd.py:1172-1214`）。

#### 8.2.2 适用条件与误差门

在把上式当作 CS 核证据前必须满足：至少两个正 $P_z$、同一 $(z,b,\ell,t_f)$、同一流方案/表示/几何、相同的 `nopol` 分母约定和 Fourier/匹配约定；$h_R$ 的符号翻转或分母趋零不能进入对数；误差门控 `errors + min_significance` 必须同时给出（否则抛 ValueError），`require_same_sign=True` 可显式拒绝异号 $b$ 点；`k_clip` 只能在显式 opt-in 时使用。若没有同几何 soft/rapidity 和完整 matching，两动量比值只能给出“方案内诊断核”，不能单独证明物理 TMD 方案闭合（`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:1-90,150-190`；`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:175-205`）。

### 8.3 软/快度因子分解与一圈 TMD 混合匹配

#### 8.3.1 混合匹配的离散因子化

`tmd_matching_hybrid` 实现一圈胶子 TMD 混合匹配（`PQ/pyqcd/renorm/_tmdextract.py:772-975`；`PQ/docs/report_gluon_tmd_gradient_flow_20260828.tex:500-543`）：

$$
x\,\widetilde g(x,b_\perp)
=\int\frac{dy}{|y|}\,
C^{\rm hybrid}\!\left(\frac{x}{y},\lambda_s,\frac{\mu}{yP_z}\right)
\frac{y\,g(y,b_\perp;\mu)}{\sqrt{S_I(b_\perp,\mu)}}\,
\exp\!\left[\frac12\ln\!\left(\frac{\zeta_z}{\zeta_{\rm ref}}\right)K(b_\perp;\mu)\right],
$$

其中 $\zeta_z=(2|y|P_z)^2$、$\zeta_{\rm ref}=(2p_{z,\rm scale})^2$，$S_I$ 是输入的内禀软函数（函数内部除以 $\sqrt{S_I}$，因此调用者要传原始 $S_I$，不是它的平方根），耦合口径为真耦合 $\alpha_s$ 与 $C$ 中的 $\alpha_s C_A/(2\pi)$。代码的离散结构是

$$
C^{\rm hybrid}(\xi)
=\delta(1-\xi)+\frac{\alpha_s C_A}{2\pi}g(\xi,y),
\qquad
\texttt{out}=\operatorname{interp}(x;y,v)
-\frac{\alpha_s C_A}{2\pi}K_{\rm mat}v,
$$

$$
v(y,b)=\frac{y\,g(y,b)}{\sqrt{S_I(b)}}\,
\exp\!\left[\frac12\ln\!\left(\frac{\zeta_z(y)}{\zeta_{\rm ref}}\right)K(b)\right],
$$

只在固定一圈做一次线性作用，不反演矩阵、不把已修正量再次乘入；`matching_order` 只接受 1，传 2 抛 `NotImplementedError`。`cs_kernel`、`soft_factor`、`x_tmd` 必须显式传入；若用 `K=0` 或 `S_I=1` 的 proxy，metadata 的 `proxy_terms` 会列出并保持 `physical_acceptance=False`；`alpha_s` 应与端点转换使用同一值（`PQ/pyqcd/renorm/_tmdextract.py:772-975`）。

#### 8.3.2 一圈核 $g_0,\dots,g_3$ 与 plus 处方

`_matching._matching_kernels` 按 $\xi<0$、$0<\xi<1$、$\xi>1$ 三分区，并加共同截断项（`PQ/pyqcd/renorm/_matching.py:138-207`）：

$$
g_0(\xi,y)=\frac56\left[-\frac{1}{|1-\xi|}
+\frac{2\operatorname{Si}\big((1-\xi)|y|\lambda_s\big)}
{\pi(1-\xi)}\right],
$$

$$
g_1(\xi,y)\ (\xi<0)
=-\frac{2(1-\xi+\xi^2)^2}{1-\xi}
\ln\frac{\xi}{\xi-1}
-\frac{11-28\xi+18\xi^2-12\xi^3}{6(1-\xi)},
$$

$$
g_2(\xi,y)\ (0<\xi<1)
=\frac{2(1-\xi+\xi^2)^2}{1-\xi}
\left[-\ln\frac{\mu^2}{4y^2P_z^2}+\ln\big(\xi(1-\xi)\big)\right]
-\frac{15-56\xi+102\xi^2-96\xi^3+48\xi^4}{6(1-\xi)},
$$

$$
g_3(\xi,y)\ (\xi>1)
=\frac{2(1-\xi+\xi^2)^2}{1-\xi}
\ln\frac{\xi}{\xi-1}
+\frac{11-28\xi+18\xi^2-12\xi^3}{6(1-\xi)}.
$$

这里 $\lambda_s=\lambda_{s,\rm fm}/(\hbar c)\,P_z$ 是无量纲截断；各核返回的是被 plus 处方作用的括号内函数（不含 $\delta(1-\xi)$ 与 plus 减除），离散实现用固定 $x$ 减除：

$$
(Kf)(x)=\int d\xi\left[
R(\xi,|x/\xi|P_z)\frac{f(x/\xi)}{|\xi|}
-R(\xi,|x|P_z)f(x)\right],
$$

积分域与截断 $\lambda_s$ 必须一致；不能把带 plus 的核直接当普通函数卷积（`PQ/pyqcd/renorm/_matching.py:1-90,273-369`）。

#### 8.3.3 胶子 ratio 核、hybrid 附加项与 $C_0$

项目 note 的 `unpolar_c` 动量 ratio 核（括号内函数，不含 $\bar\alpha$ 与 $\delta$/plus）为（`PQ/pyqcd/renorm/_gluon_matching.py:606-671`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:60-95`）：

$$
Q(\xi)=\xi^2-\xi+1,\quad
R(\xi)=12\xi^3-18\xi^2+28\xi-11,\quad
J(\xi)=-36\xi^4+72\xi^3-78\xi^2+32\xi-3,
$$

$$
K^{gg}_{\rm ratio}(\xi,q,\mu)=
\begin{cases}
\dfrac{2Q^2}{\xi-1}\ln\dfrac{\xi-1}{\xi}
+\dfrac{R}{6(\xi-1)}, & \xi>1,\\[2ex]
\dfrac{2Q^2}{1-\xi}\ln\dfrac{4q^2\xi(1-\xi)}{\mu^2}
+\dfrac{J}{6(1-\xi)}, & 0<\xi<1,\\[2ex]
\dfrac{2Q^2}{1-\xi}\ln\dfrac{1-\xi}{-\xi}
+\dfrac{R}{6(1-\xi)}, & \xi<0.
\end{cases}
$$

Hybrid 附加项与 direct 核相对 ratio 核的 $\delta$ 附加分别为

$$
\Delta K_{\rm hybrid}(\xi,q,z_s)
=\frac56\left[-\frac{1}{|1-\xi|}
+\frac{2\operatorname{Si}\big((1-\xi)qz_s/\hbar c\big)}
{\pi(1-\xi)}\right],
$$

$$
\Delta K_{\rm direct}(q,\mu)
=\frac56\ln\frac{\mu^2}{4q^2}+\frac83.
$$

`gluon_ratio_kernel` 与统一论文 `unpolar_c` 核精确差因子 2；旧 `_matching.C_gluon_ratio` 与 `gluon_ratio_kernel` 在 $0<\xi<1$ 还差 $2(1-\xi)(1+\xi^2)$ 项，契约测试已逐区锁定这些历史关系；不能把不同套核静默统一（`PQ/pyqcd/renorm/_gluon_matching.py:1-110,606-718`；`PQ/pyqcd/renorm/_matching.py:536-589`）。

坐标空间 gg 核（未极化）为（`PQ/pyqcd/renorm/_gluon_matching.py:503-563`）：

$$
C_{gg}^{(1),\rm unpolar,coord}(u,L_z)
=\frac{\alpha_s C_A}{2\pi}\left[
-\frac{2q(u)^2}{1-u}L_z
-\frac{4(1+\ln(1-u))}{1-u}
-4u^3+6u^2-6u+8\right],
\quad q(u)=u^2-u+1,
$$

定义域 $0<u<1$；括号外可加 $\delta(1-u)$ 并在 plus 处方下作用。代码还实现 $T/S/T-S$ 局域短距系数、$\mathrm{Si}$ 截断和 `unpolar`/`helicity`/`trans` 通道的动量与坐标核（通道表见 `PQ/pyqcd/renorm/_gluon_matching.py:1-160,247-589`）。

### 8.4 局域 OPE 矩、单态混合、DGLAP 与 RGR/LRR

#### 8.4.1 单态混合矩阵与 $\alpha_s\to0$ 极限

在 singlet 扇区，胶子与夸克 singlet 分布通过矩阵卷积混合：

$$
\begin{pmatrix}\widetilde g\\ \widetilde\Sigma\end{pmatrix}
(x,P_z)
=\int_{-1}^1\frac{dy}{|y|}
\begin{pmatrix}
C_{gg} & C_{gq}\\
C_{qg} & C_{qq}
\end{pmatrix}
\!\left(\frac{x}{y},\frac{\mu}{|y|P_z},\dots\right)
\begin{pmatrix}g\\ \Sigma\end{pmatrix}(y,\mu)
+\delta_{\rm power}.
$$

PyQCD 的矩阵/单态核提供 $Z_{ij}=\delta_{ij}+\frac{\alpha_s C_A}{2\pi}M_{ij}$ 的结构、gg 与 gq 的一圈动量/坐标核、OPE 矩与 ratio-scheme 矩修正；实现要求 $\alpha_s\to0$ 时回到单位核，但**当前生产链尚未把完整 quark–gluon singlet mixing 接入真实数据匹配**（`PQ/skills/pyqcd-tmd-chain/SKILL.md:38-55`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:60-107`；`PQ/docs/summary_tmd_full_production_20261101.md`）。

#### 8.4.2 矩系数、矩修正与 LO splitting

`gluon_ope_moment_coefficients(channel,n,alpha_s,L_z)` 给出 leading-twist 矩系数 $(C_{n,g/g},C_{n,g/q})$，支持 `unpolar`/`helicity` 与 $n\ge0$；`gluon_ratio_moment_shift` 给出 ratio-scheme 分母带来的单圈 shift：

$$
\delta C_{g/g}^{\rm unpolar}
=-\frac{\alpha_s C_F}{2\pi}\,r\,
\left(2-\frac43 L_z\right),
\qquad
\delta C_{g/g}^{\rm helicity}
=+\frac{\alpha_s C_F}{2\pi}\,\frac{r}{12}\,
\left(5L_z+4\right),
$$

其中 $r$ 在非极化为 $a_2^\Sigma/a_2^g$、在螺旋度为 $\Delta a_3^\Sigma/\Delta a_3^g$；`gluon_ratio_moment_coefficients` 用参考阶 $n_{\rm ref}=0$（unpolar）或 $1$（helicity）构造 ratio 矩（`PQ/pyqcd/renorm/_gluon_matching.py:750-856`）。`lo_splitting_function/delta/moment` 实现 LO 单态 splitting 函数、$\delta$ 系数与 Mellin 矩；$n=0$ 夸克数守恒、$n=1$ 动量求和规则在契约中断言（`PQ/pyqcd/renorm/_gluon_matching.py:857-964`）。

#### 8.4.3 T−S RGR/LRR 参照

对 $n_f=3$，`singlet_rgr_evolution` 使用固定

$$
\widetilde P_2=\begin{pmatrix}-1&16/9\\1&-16/9\end{pmatrix},
\qquad
A_U=\frac32\mathbf 1-\widetilde P_2,
\qquad
J=\frac{2}{\beta_0}\ln\frac{\alpha_s(\mu_i)}{\alpha_s(\mu)},
\qquad
\beta_0=9,
$$

并用 $\exp(A_UJ)$ 给出 RGR 演化矩阵（`PQ/pyqcd/renorm/_gluon_matching.py:1046-1078`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:95-107`）。LRR 部分 `gluon_apv_renormalon_sum` 用 APV 主值的广义指数积分表达，`gluon_t_minus_s_rgr_reference` 在自然尺度 $\mu_i=c\cdot2e^{-\gamma_E}/|z|$ 上加入可选的 LRR 项；这些函数是 $T-S$ 通道的 reference/scaffold，缺少完整两圈 matching 与真实数据验证，不能直接当作物理演化结果（`PQ/pyqcd/renorm/_gluon_short_distance.py:480-594`）。

### 8.5 Pseudo-ITD 与 LaMET 的等价位置

除了直接在 $x$-空间做 Fourier/LaMET，另一条路线是先形成 reduced pseudo-ITD

$$
\mathfrak M_U(\nu,z^2,\mu)
=\frac{\mathcal M_U(\nu,z^2,\mu)}
{\mathcal M_U(0,z^2,\mu)},
$$

螺旋度用 odd-in-$z$ 的自旋相关不变振幅对应的零点归一化；短距离 OPE 为

$$
\mathfrak M_U(\nu,z^2,\mu)
=\int_0^1du\,C_U(u,z^2\mu^2,\alpha_s)\,
\mathfrak I_g(u\nu,\mu)+O(z^2\Lambda_{\rm QCD}^2),
$$

$$
\mathfrak M_H(\nu,z^2,\mu)
=\int_0^1du\,C_H(u,z^2\mu^2,\alpha_s)\,
\Delta\mathfrak I_g(u\nu,\mu)+O(z^2\Lambda_{\rm QCD}^2).
$$

$C_U$ 与 $C_H$ 是通道相关核；文献中的 HYP/ratio/hybrid 结果不能不经修改地套到 thin-link 四维流方案（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:1056-1090`）。PyQCD 有 `ioffe_time_distribution` 等组件，但当前生产主线以 `hR`→Fourier/准 TMD 为主；若使用 pseudo-ITD 路线，必须在 metadata、核与归一化上单独闭合。

---

## 9. 多尺度外推、系统误差与物理接受

### 9.1 联合外推模型

`_extrapolate.hR_form` 在固定 $x$ 处对 $(a,P_z,m_\pi,L)$ 使用 8 参数线性模型（`PQ/pyqcd/renorm/_extrapolate.py:154-311`）：

$$
\begin{aligned}
f(x;a,P_z,m_\pi,L)={}&xg_0
+a^2 f_x+a^4 l_x+a^2P_z^2 h_x
+\frac{d_x}{P_z^2}+\frac{b_x}{P_z}\\
&+k_x\left(m_\pi^2-m_{\pi,\rm phy}^2\right)
+c_x e^{-L a m_\pi},
\end{aligned}
$$

其中 $a$ 以 GeV$^{-1}$ 计，$P_z,m_\pi$ 以 GeV 计，$L$ 为空间格点数；线性设计矩阵行顺序为

$$
[1,\ a^2,\ a^4,\ a^2P_z^2,\ 1/P_z^2,\ 1/P_z,\ m_\pi^2-m_{\pi,\rm phy}^2,\ e^{-La m_\pi}],
$$

对应参数名 `(xg0,fx,lx,hx,dx,bx,kx,cx)`。`fit_hR_PDF_extrap` 对每个 $x$ 点用 `lstsq` 解 8 参数无权重拟合，返回截距 `xg0` 与残差标准误；`fit_hR_PDF_extrap_boot` 用样本协方差白化（等价 $C^{-1}$ 加权），固定 `lx=hx=bx=cx=0`，只拟合 `(xg0,fx,dx,kx)`，并对每个 bootstrap/jackknife 副本循环得到 `xg0(x)` 误差带（`PQ/pyqcd/renorm/_extrapolate.py:218-482`）。

外推的目标是 $a\to0$、$P_z\to\infty$、$m_\pi\to m_{\pi,\rm phy}$、$L\to\infty$ 的联合极限 `xg0`。代码要求设计矩阵可识别（数据自由度 >0、秩足够），否则抛 `ValueError`；它只覆盖给定模型下的线性/加权估计，不替调用者证明模型无系统偏差。合格的外推需要多 $a$、多 $P_z$、多 $m_\pi$、多体积的数据和协方差，单格距/单系综无法完成连续极限（`PQ/docs/summary_tmd_full_production_20261101.md`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:150-190`）。

### 9.2 流时、staple、Fourier 截断与尾部系统

| 系统源 | 数学/代码控制 | 当前边界 |
|---|---|---|
| 流时间 $t_f$ | 小流时间窗口 + 多 $\hat\tau$ 线性/AIC 外推；流窗 $\sqrt{8t_f}<|z|,|b|$ | 真实生产只有单一/少量流时，窗口与流量系统需扫描（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:287-330`） |
| 流窗 | `flow_scale_mask`；跨流时先取共同窗交集 | $b$ 小/$\tau$ 大时无窗内格点，必须标“不可判定”（`PQ/pyqcd/renorm/_tmdextract.py:687-742`；`PQ/docs/gluon_tmd_analysis_notes_20261029.md:52-96`） |
| staple 长度 $\ell$ | `scan_staple_length` / `fit_staple_plateau` 做常数平台；`L` 是独立几何参数 | 低层 `L=None` 默认取 `|z|`，未扫描时不能宣称 $b_\perp$ 依赖/软因子闭合（`PQ/pyqcd/renorm/_tmd.py:260-310,1221-1497`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:130-160`） |
| 二维 staircase | `transverse_order` 进入 cache/ratio 元数据；不同路径是不同离散算符 | 真实诊断 run 中 $(0,1)$ 与 $(1,0)$ 在 $b_y=1$ 有 $O(2\%)$ 差异，不能合并（`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:150-175`） |
| Fourier 截断 | `z_max` / `lambda_s` 截断；`hR_x` 可选 `power_exp`/`la_nla` 尾；`fit_hR_lambda` | `quasi_tmd_pdf` 默认不补尾；`hR_x` 默认 `none`，截断误差需显式扫描（`PQ/pyqcd/renorm/_tmdextract.py:133-264`；`PQ/pyqcd/renorm/_hybrid.py:330-574`） |
| 匹配阶/混合 | 一圈 `g0..g3`、`tmd_matching_hybrid`；两圈 endpoint 仅 `match_one(order=2)` | 两圈 LaMET 核缺失；singlet 混合与真实数据接线未闭合；`matching_order=2` 抛错（`PQ/pyqcd/renorm/_tmdextract.py:772-975`） |
| 绝对归一化 | `kappa_F`、`K_norm`、`Z_MS` norm/abs、`C0` 新旧常数 | `j1,j2` 无闭式；`kappa_F` 未固定时不能声称绝对 `MS-bar` 矩阵元（`PQ/pyqcd/renorm/_gluon_short_distance.py:281-478`；`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:130-153`） |
| 单位常数 | `GEV_FM=5.067730716`、`HBARC_GEV_FM=0.1973269804`、`fm_to_GeV=0.197` | 0.166% 差异必须按调用模块记录并做敏感性检查（`PQ/pyqcd/renorm/_soft.py:1-85`；`PQ/pyqcd/renorm/_tmdextract.py:1-60`） |

**误差账本的最低字段**：统计误差（jackknife/bootstrap/协方差秩）、平台/窗口漂移、流时与流窗、staple 与 staircase、格距/有限体积/手征外推、Fourier 截断/尾部、匹配阶与 singlet 混合、soft/rapidity 未测量项、绝对归一化 `kappa_F`。PyQCD 真实运行报告明确把统计、平台窗漂移、流时相对效应、staircase 相对 L2、soft/rapidity 和 matching/mixing 分列，不能把“数据链跑完”当成“物理接受”（`PQ/docs/report_tmd_full_production_20261101.tex:273-300`；`PQ/docs/summary_tmd_full_production_20261101.md`）。

### 9.3 PyQCD 当前真实运行的证据等级

以 `PQ/docs/summary_tmd_full_production_20261101.md` 为证（12 组态，`beta6.20_mu-0.2770_ms-0.2400_L24x72`，单一格距；本文引用其状态，不复述为本次新运行结果）：

| 层级 | 已具备的可追溯证据 | 结论词 |
|---|---|---|
| 输入与缓存 | 组态/顶点/2pt/flow/OPE canonical HDF5 链 | 实现/测试通过 |
| 统计与图表 | 1D/2D ratio、JK、平台、Fourier、CS 诊断、误差账本 | 诊断数据链 |
| flow-to-MSbar 端点转换 | `match_one`、`kappa_F`/窗口/`z=0` 政策、局域 spin-2、二圈端点入口 | 方案转换诊断（真实数据未闭合 `kappa_F` 等） |
| 光锥 soft/rapidity | 有 `Z_E`/SDR 接口与参考公式，但真实系综无同几何测量 | **未验证/未闭合** |
| 微扰 matching/mixing | 有 `g0..g3`、ratio/hybrid 核、矩/RGR 参考；真实生产按要求未施加完整非格点匹配 | **未闭合** |
| 连续极限 | 只有单一格距/系综，无多 $a/P_z/m_\pi/L$ 扫描 | **未验证** |

因此最终物理表述只能是：**当前 PyQCD 产物是梯度流胶子准 TMD 矩阵元/比值的诊断链，不是完整光锥胶子 TMD-PDF**；在上述缺口关闭前，`status=diagnostic_only`、`physical_acceptance=false`（`PQ/docs/summary_tmd_full_production_20261101.md`；`PQ/skills/pyqcd-tmd-chain/SKILL.md:95-105`）。

---

## 10. 可执行映射与最小复现路径

### 10.1 阶段—数学对象—PyQCD 实现映射

| 阶段 | 数学对象/公式 | PyQCD 入口（`PQ` 前缀） | 输入 → 输出 | 关键门/状态 |
|---|---|---|---|---|
| 流化 | $\dot V=Z[V]V$；RK3 式 | `pyqcd/renorm/_gradient_flow.py:279-405`（`flow_derivative`,`wilson_flow_step`,`wilson_flow`） | 裸 `U` + `tau,eps` → `V_tau` | 幺正性/步长稳定/E 定义一致 |
| 流能量/尺度 | $E(t_f)=\sum_{\mu<\nu}\mathrm{ReTr}F^2$；$t_0$ | 同文件 `:412-564` | `V_tau` → 流能量、`t0` | 能量与作用量定义不混用 |
| 场强 | $F=-i/8\sum(P-P^\dagger)$；$\tilde F=\frac12\epsilon F$ | `pyqcd/operator/_gluon_ope.py:929-1106` | `V` → Clover/dual | 未去迹 legacy vs TMD 去迹区分 |
| staple/算符 | $W_{\rm st}$、$M_{\mu\nu;\rho\sigma}$ | `pyqcd/renorm/_tmd.py:260-310,512-885` | `V,z,b,L` → `(2,4,6,nz,nb,Nt)` | 端点/路径/颜色闭合/无实质虚部 |
| 二维 staircase | $b_x,b_y,\texttt{transverse\_order}$ | 同文件 `:313-380,767-885` | `V,z,bx,by,order` → `(2,4,6,nz,nbx,nby,Nt)` | 路径顺序进 cache/ratio |
| 端点转换 | $Z_U,Z_H,Z_{\rm loc}$；$\kappa_F$ | `pyqcd/renorm/_gradient_flow_quasi.py:147-587` | schema OPE → matched + metadata | 默认 `z=0` NaN；物理接受硬门；不含光锥匹配 |
| 核子 2pt | $P_{\rm nopol},P_{\rm pol35}$；`Cg5g4` | `pyqcd/pipeline/_steps.py:2160-2255`；`pyqcd/lattice/_gamma.py:455-510` | 传播子/顶点 → 源分辨复数 C2 | full complex、反周期、共享 conf 索引 |
| 断连 ratio | $C_3=\langle C_2O\rangle-\langle C_2\rangle\langle O\rangle$；$R=C_3/C_2$ | `pyqcd/analysis/_gradient_flow_ratio.py:399-892,1055-1427` | OPE + C2 → ratio/JK/误差 | 至少 2 config；源分辨/索引/分母模式 |
| 格点提取/平台 | $R=c_0+\cdots$；`plateau_c0` | `pyqcd/analysis/_tmd_ratio.py:610-1313,1516-1812` | C2 + OPE → `c0`/平台/状态 | 激发态、SNR horizon、协方差秩 |
| 短距 OPE/局域 | $C_g,C_\Sigma$；$Z_{\rm MS}^{\rm norm}$；$C_0$ | `pyqcd/renorm/_gluon_short_distance.py:155-478` | $\alpha_s,z/\mu$ → 系数 | 新旧 $c_0$ 常数不混用；$j_1,j_2$ 需外部给 |
| $Z_R$/$h_B$ | $\ln Z_R$；`th_hB`；`fit_ZR` | `pyqcd/renorm/_zr.py:229-368,544-627,925-1012` | $c_0$ 样本 + 格距 → $Z_R$/参数分布 | 21 参数/多样本协方差/参数化假设 |
| Hybrid | $h_R$ 分段拼接；$\lambda$ 尾；Fourier | `pyqcd/renorm/_hybrid.py:96-574` | $h_R(P_z),h_R(0),Z_R,z_s$ → $h_R(\lambda)$/准 PDF | `hR_x` 与 `quasi_tmd_pdf` 归一不同；`tmd_renormalize_hybrid` 实数 |
| Soft/SDR | $Z_E$、$h_{\rm MSbar}$、$Z_O$ | `pyqcd/renorm/_soft.py:201-473` | gauge+矩阵元 → $h^{\rm SDR}$ | 同几何/流时/表示；当前真实链未测量 |
| Fourier/CS | `quasi_tmd_pdf`；`cs_kernel_two_momentum` | `pyqcd/renorm/_tmdextract.py:133-327,535-686` | $h_R$ → $x\tilde g$、$K(b)$ | 正 $P_z$、显式误差门、无隐式 clip |
| TMD 匹配 | $C^{\rm hybrid}$、$g_0..g_3$、$S_I$、$K$ | `pyqcd/renorm/_tmdextract.py:743-975`；`_matching.py:138-369` | $y g(y,b)$ + 显式 $K,S$ → $x\tilde g$ | 一圈；proxy 标注；`matching_order=2` 不支持 |
| 胶子核/矩 | `gluon_ratio_kernel`、`g0..g3`、OPE 矩、RGR | `pyqcd/renorm/_gluon_matching.py:247-1078` | 运动学/通道 → 核/矩 | 通道/耦合口径/因子 2 契约；singlet 接线缺口 |
| 联合外推 | 8 参数 `hR_form`；bootstrap 白化 | `pyqcd/renorm/_extrapolate.py:154-482` | 多尺度 `rows` → `xg0(x)`/误差 | 可识别性；多 $a/P_z/m_\pi/L$ 数据需求 |
| 缓存/契约 | canonical JSON+SHA-256、唯一 HDF5 dataset | `pyqcd/pipeline/_tmd9.py:514-903` | 数组+contract → HDF5/loader | shape/dtype/finite/身份严格匹配 |

### 10.2 最小骨架（只示例调用顺序，非本轮运行脚本）

以下 API 形状来自上述源码/docstring；实际生产必须按具体 `channel/component/projection` 和配置元数据组装，不能直接复制为物理结论：

```python
# 1) flow + raw full-channel OPE (per configuration, per flow time)
V_tau = wilson_flow(U, tau, eps=0.01)
ope = full_channel_tmd_ope_time(
    V_tau, z_list, b_list, z_dir=2, b_dir=0, L=staple_length,
    color_normalization="fundamental_trace",
)  # shape (2, 4, 6, nz, nb, Nt)

# 2) optional finite-flow endpoint conversion (not light-cone matching)
matched, meta = match_one(
    ope, tau=tau, a_fm=a_fm, mu_gev=mu, alpha_s=alpha_s,
    z0_policy="spin2_local" if use_spin2_local else "nan",
    helicity_mode="helicity_physical",
    window_mask=flow_window_mask,
    kappa_F=kappa_F,  # only after independent normalization validation
)
# meta["light_cone_matching"] == "not_applied"

# 3) disconnected ratio with shared source-resolved C2 (schema in code)
result = calculate_gradient_flow_tmd_ratios_from_configurations(
    ope_by_conf, twopt_by_conf, conf_ids,
    tseps=tseps, b_values=b_values,
    denominator_mode="complex",
    do_jackknife=True,
    store_jackknife_samples=True,
)

# 4) ground-state extraction (within validated plateau/window; status-gated)
c0 = plateau_c0(ratio, dt_max=dt_max, dt_start=dt_start,
                dt_end=dt_end, cut=cut)

# 5) renormalization/extraction: choose one explicitly documented chain
#    self_renormalize -> hR; or hybrid/Z_R; or SDR (soft/Z_E) when available
#    then Fourier/CS/matching with explicit external inputs
# xg = quasi_tmd_pdf(hR_z, z_fm, b_fm, pz_gev=...)
# K  = cs_kernel_two_momentum(c0_pz1, c0_pz2, pz1_gev, pz2_gev,
#                             z_ref=1, errors=errs, min_significance=...)
# xg_matched = tmd_matching_hybrid(..., cs_kernel=K, soft_factor=S_I,
#                                  x_tmd=yg, ...)
```

### 10.3 上游验证入口（说明，不是本轮新执行结果）

PyQCD 文档给出的参考控制/契约入口包括（`PQ/skills/pyqcd-tmd-chain/SKILL.md:74-80`；`PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md:100-107`；`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:100-180`）：

```text
python -m pyqcd.testing.demos.tmd_gradient_flow
python -m pyqcd.testing.tmd.pdf_workflow --smoke
python -m pyqcd.testing.tmd.verify_pdf_workflow <run_dir>
python -B -m pyqcd.testing._gradient_flow_gluon_contract
python -B -m pyqcd.testing._gluon_matching_short_distance_contract
python -B -m pyqcd.testing._tmd9_hybrid_contract
python -B -m pyqcd.testing.tmd.audit_finite_b_inputs \
  --run-dir <run_dir> --conf-ids <ids> --out <audit.json>
```

这些入口只证明代码契约/形状/局部数值或诊断链；即使通过，也不能替代真实逐组态核子三点、同几何 soft/rapidity、完整匹配和连续极限。**本次任务为文档/推导链编写，没有运行 PyQCD 测试、没有运行真实系综或 GPU，也没有把旧日志当成本轮验证结果。**

---

## 11. 常见错误、边界与自检清单

### 11.1 常见混淆与错误处理

| 现象/错误 | 根因 | 正确处理 |
|---|---|---|
| 把梯度流当 rapidity subtraction | 流只平滑 UV，不消除软/快度演化 | soft/rapidity 必须同几何独立测量；`Z_E`/`S_I` 与流场/表示/几何匹配（`PQ/skills/pyqcd-tmd-algorithm/references/validation.md:1-90`） |
| 三维 flow 或 HYP 场套四维 thin-link 系数 | scheme 不同；HYP 是预涂抹 | 固定 thin-link + 4D flow；3D/HYP 需独立系数与方案（`PQ/docs/gradient_flow.md:60-90`） |
| `tau`/`t` 单位混用 | `tau=t/a²` 无量纲，系数里是 GeV$^{-2}$ | 显式做 $t_f=\hat\tau(a_{\rm fm}\cdot 5.067730716)^2$；检查模块常数（第 6.6 节） |
| 直线 OPE 冒充 TMD | 缺少非零 $b_\perp$ / 横向 Wilson 线 | $b_\perp$ 非零、finite $\ell$、staircase 几何齐备才称 TMD（`PQ/skills/pyqcd-tmd-chain/SKILL.md:11-25`） |
| `b_perp` 有参数但路径空段 | 几何错误/路径未产生横向位移 | 逐段检查链接/端点/链长；`b=0` 才可退化为直线检查（`PQ/skills/pyqcd-tmd-algorithm/references/geometry.md:210-260`） |
| 把 $z=0$ 代入非局域端点公式 | Wilson 线退化，对数/端点发散 | 默认 `z=0` NaN；仅显式 `spin2_local`（无极化）或 `legacy_endpoint` 诊断（`PQ/pyqcd/renorm/_gradient_flow_quasi.py:266-587`） |
| dual 符号/端点放错 | 坐标系 $\epsilon^{xyzt}$ 与 Wick 相位约定不同 | 用 `build_tensor4`/源恒等式 $\widetilde F_{tx}=-F_{yz}$ 等；dual 置原点端点的代码约定统一直到最后（第 3.2、3.5.2 节） |
| 把 `channel=1, component=0` 当物理螺旋度 | 原始 OPE 的 combined 是历史 $T_H+S_H$ | 物理目标 `component 1−2 = T_H−S_H`，再取 odd/`Im`（`PQ/pyqcd/analysis/_gradient_flow_ratio.py:1880-1974`） |
| 提前对 `pol35` 取实/虚部 | 相位信息在统计/协方差之前 | 全复数完成 vacuum subtraction、ratio、JK/bootstrap；最后取 `Re[-iR_H]`（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:880-938`） |
| 用 `pol35` 当分母或 `real`/`complex` 混用 | 分母约定未声明 | 分母固定 channel0 `nopol`；显式声明 `denominator_mode`；跨模式比较必须说明相位差（`PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md:75-115`） |
| 单组态做断连三点 | 真空扣除恒等为零 | 至少 2 config 做 JK；单 config 只允许诊断/报错（`PQ/pyqcd/analysis/_tmd_ratio.py:271-338`） |
| 把 `t_sep` 窗口内联合拟合的高显著当平台 | 激发态/相关参数交换显著性；$C_2$ 噪声 | 检查有效振幅平台、C2 SNR horizon、组合量、多窗口/多 $t_{\rm sep}$；保存状态（第 5.4 节） |
| 不处理协方差秩亏 | $N_c$ 个 JK 复制品秩 $\le N_c-1$ | 限制参数/使用 plateau 备份/报告 `statistically_unidentifiable`；不得伪逆冒充约束（`PQ/skills/pyqcd-statistics/SKILL.md` 与 `PQ/skills/pyqcd-tmd-algorithm/references/validation.md:1-90`） |
| 把 `self_renormalize` 当完整 $Z_R$ | 它只是 $z=0$ 形状归一诊断 | 完整方案需 $Z_R$/hybrid + soft/rapidity；metadata 写明（第 7.1、7.4、7.5 节） |
| 新/旧 $c_0$ 混用 | 旧 `scheme_c0_coefficient` 常数 $3/2$，新 `C0` 常数 $8/3$ | 同一表只用一套并记录入口/参数；不要相加/相互替代（第 7.3 节） |
| 在 hybrid 后又乘 $e^{-\delta m|z|}$ | 非微扰 ratio/hybrid 已含线质量减除 | 检查方案是否已吸收线质量；避免重复乘（`PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md:638-698`） |
| `soft_factor=1` / `cs_kernel=0` 当测量值 | 默认代理 | 显式传入并在 metadata 标 proxy；`physical_acceptance=False`；不要让默认值掩盖未测量（`PQ/pyqcd/renorm/_tmdextract.py:772-975`） |
| 隐式 clip CS 核 / 用 `cs_kernel_from_ratio` 的 $z=0$ 点 | 默认行为不同/归一点噪声 | 生产用 `cs_kernel_two_momentum(z_ref=1,...)`；`k_clip` 只在显式 opt-in 时使用；错误/异号门控（第 8.2 节） |
| 一套核混 `C_gluon_ratio` 与 `gluon_ratio_kernel` | 历史公式差因子 2/多项式项 | 按 `gluon-short-distance.md` 和契约测试选定同一版本，并在报告中记录（第 8.3 节） |
| 把 `hR_x` 和 `quasi_tmd_pdf` 的 Fourier 归一化相加 | $1/\pi$ 与 $1/(2\pi P_z)$、$P_z^2/P_t^2$ 不同 | 明确入口/约定；不同时叠加（第 8.1 节） |
| 只给单格距/单系综就宣物理结果 | 无连续极限/多尺度扫描 | 只写 `diagnostic_only`；列出未验证项（第 9.3 节） |
| 用旧 PDF/日志/拼图当当前验证 | 历史产物≠当前工作树本轮验证 | 明确来源、提交、运行条件与退出码；未运行项标“未执行”（根 `AGENTS.md` 公共契约） |

### 11.2 一条“物理完整链”的最低验收清单

1. **几何/场强**：流场幺正、Clover/dual 恒等式、端点/路径/颜色闭合、$b_\perp\to0$ 直线极限、$z\to0$ 局域极限、finite $\ell$ 平台；二维 staircase 有独立路径标签。
2. **外态**：真实核子 2pt/断连 3pt、源分辨/共享配置索引、真空扣除、多个 $t_{\rm sep}$ 与插入时间、稳定平台/激发态拟合证据。
3. **梯度流方案**：明确 thin-link 4D flow、流时窗口与共同窗、端点转换 $Z_U/Z_H$、$z=0$ 策略、线质量、绝对归一化 $\kappa_F$ 及 provenance。
4. **非微扰重整化**：$Z_R$/hybrid 或 ratio/self 方案在同流时/同表示/同几何下闭合；$C_0$ 版本、$j_1,j_2$、单位常数声明清楚；误差/协方差传播闭合。
5. **软/快度**：同几何 $Z_E$/soft 因子、rapidity subtraction/演化与 $K(b)$（两个以上正 $P_z$、同 $z/b$、显式误差门），不以 proxy 代替测量。
6. **Fourier/匹配**：Fourier 偶奇/归一约定固定，尾部模型和截断误差量化；一圈/两圈核、$g_0..g_3$、singlet mixing、$\alpha_s\to0$ 单位核核对；kinematic scale 与 $\alpha_s$ 在端点转换与匹配间一致。
7. **连续/系统极限**：多格距/动量/流时/π质量/体积的联合外推、协方差加权、拟合可识别性、误差账本；至少排除/量化 target-mass、higher-twist、有限体积和截断。
8. **状态管理**：`status`、`physical_acceptance`、`proxy_terms`、`light_cone_matching`、`window_mask`、`z0`/helicity 模式、cache contract SHA 全部可追溯；未闭合项显式列出。

---

## 12. 源码、文献与维护索引

### 12.1 核心源码/文档索引（仓库根相对，`PQ = refer/git-rep/PyQCD`）

| 文件 | 关键行号（本次核对） | 用途 |
|---|---|---|
| `PQ/pyqcd/renorm/_gradient_flow.py` | `1-110`, `279-405`, `463-564` | Wilson flow 方程、RK3、流能/尺度 $t_0$ |
| `PQ/pyqcd/operator/_gluon_ope.py` | `27-76`, `900-1106`, `1200-1706` | Clover、对偶、Lorentz pair、直线 OPE/FF 对照 |
| `PQ/pyqcd/renorm/_tmd.py` | `40-120`, `260-310`, `512-885`, `935-1214` | staple、颜色闭合、full-channel OPE、权值/CS 早期入口 |
| `PQ/pyqcd/renorm/_gradient_flow_quasi.py` | `1-100`, `147-226`, `266-587` | 有限流端点转换、$z=0$/helicity 策略、接受门 |
| `PQ/pyqcd/renorm/_soft.py` | `1-85`, `201-473` | 矩形 Wilson 圈、$h_{\rm MSbar}$、SDR 链 |
| `PQ/pyqcd/renorm/_zr.py` | `229-368`, `544-627`, `925-1012` | $Z_{\rm MS}$、$Z_R$/$h_B$ 参数化、拟合/样本环 |
| `PQ/pyqcd/renorm/_hybrid.py` | `96-574` | hybrid 拼接、$\lambda$ 外推/Fourier、尾部模型 |
| `PQ/pyqcd/renorm/_gluon_short_distance.py` | `1-90`, `155-594` | 局域 NLO OPE、$Z_{\rm MS}^{norm}$、$C_0$、RGR/LRR 参考 |
| `PQ/pyqcd/renorm/_gluon_matching.py` | `1-160`, `247-718`, `750-964`, `1046-1078` | gg/gq 核、ratio 核、hybrid/direct 附加、OPE 矩、RGR |
| `PQ/pyqcd/renorm/_tmdextract.py` | `1-125`, `133-327`, `433-497`, `535-975`, `1032-1098` | Fourier、CS 核、hybrid 匹配、SFTX 系数 |
| `PQ/pyqcd/renorm/_matching.py` | `1-90`, `138-369`, `536-589` | $g_0..g_3$、plus 离散矩阵、旧胶子 ratio 核 |
| `PQ/pyqcd/analysis/_gradient_flow_ratio.py` | `399-601`, `639-892`, `1055-1175`, `1296-1427`, `1880-1974` | ratio 估计量、JK、TMD 显式 $b$ 轴、显式配置顺序、物理 helicity 投影 |
| `PQ/pyqcd/analysis/_tmd_ratio.py` | `1-120`, `271-338`, `610-1313`, `1516-1812` | 断连三点/ratio、平台/窗口、状态元数据 |
| `PQ/pyqcd/renorm/_extrapolate.py` | `154-482` | 8 参数联合外推、bootstrap 白化 |
| `PQ/pyqcd/pipeline/_tmd9.py` | `514-903`, `1630-1790`, `3736-3974` | canonical cache/contract、极化 C2、自归一/hybrid |
| `PQ/pyqcd/pipeline/_steps.py` | `2160-2255` | `nopol`/`pol35` 投影、两点极化 |
| `PQ/pyqcd/lattice/_gamma.py` | `455-510` | 质子插值 `Cg5`/`Cg5g4` 等变体 |
| `PQ/pyqcd/gauge/_observables.py` | `285-371` | `wilson_rectangle` 矩形 Wilson 圈定义 |
| `PQ/skills/donghx/Markdown/gluon_gradient_flow_matching.md` | `1-27`, `30-153`, `155-286`, `287-450`, `515-698`, `699-938`, `939-1178` | 胶子流匹配主推导、Wick 旋转、端点/线质量、LaMET |
| `PQ/skills/donghx/Markdown/gradient_flow_gluon.md` | `1-165`, `392-700`, `701-899` | 胶子流算符补充推导、helicity 限定、历史状态 |
| `PQ/skills/pyqcd-tmd-chain/SKILL.md` | `1-130` | 六阶段全链导航、完成条件、状态措辞 |
| `PQ/skills/pyqcd-tmd-algorithm/SKILL.md` | `1-148` | 算法契约、Step 0、门控顺序、数据流 |
| `PQ/skills/pyqcd-tmd-algorithm/references/geometry.md` | `1-289` | 几何/流窗/路径/staple/缓存边界 |
| `PQ/skills/pyqcd-tmd-algorithm/references/renormalization.md` | `1-211` | 端点转换、断连/ratio、软/Z_R/CS/匹配/外推边界 |
| `PQ/skills/pyqcd-tmd-algorithm/references/validation.md` | `1-323` | 四状态、门控、canonical cache、已测/未测边界 |
| `PQ/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md` | `1-107` | 胶子短距/匹配核/RGR 约定与警告 |
| `PQ/docs/report_gluon_tmd_gradient_flow_20260828.tex` | `105-550`, `585-784` | 算法总览、六阶段、状态与边界报告 |
| `PQ/docs/summary_tmd_full_production_20261101.md` | 全文 | 12 组态真实运行汇总、诊断状态/未验证项 |
| `PQ/docs/report_tmd_full_production_20261101.tex` | `34-300` | 生产结果展示、误差账本、未闭合项 |
| `PQ/docs/gluon_tmd_analysis_notes_20261029.md` | `1-168`, `230-338` | 流窗/平台/协方差/统计/工程经验 |
| `PQ/docs/gradient_flow.md` | `1-120`, `150-300` | 梯度流/准 PDF 历史约定、scheme 注意 |
| `PQ/docs/plan_tmd_full_production_20261101.md` | `1-160` | 生产计划、资源与物理状态边界 |

### 12.2 本地与上游文献入口

本地 `refer/papers/` 的英中 LaTeX 转排（只读辅助，不覆盖 PyQCD 约定）：

- `refer/papers/Properties_Uses_Wilson_Flow_latex/`：Wilson flow 的性质与使用（Lüscher 2010）；
- `refer/papers/Perturbative_Analysis_Gradient_Flow_latex/`：梯度流的微扰分析（Lüscher–Weisz 2011）；
- `refer/papers/Quasi_PDF_Gradient_Flow_latex/`：准 PDF 与梯度流（Monahan–Orginos 2017）；
- `refer/papers/Off_LightCone_Wilson_Line_Flow_latex/`：非光锥 Wilson 线算符与梯度流（对应 arXiv:2312.05032）；
- `refer/papers/Accessing_Gluon_PDF_LaMET_latex/`：LaMET 中的胶子分布；
- `refer/papers/Gluon_Pseudo_Short_Distances_latex/`：胶子伪分布短距行为；
- `refer/papers/CS_Kernel_Quasi_TMDWF_latex/`：从准 TMD 波函数确定 CS 核；
- `refer/papers/TMD_Soft_Function_LaMET_latex/`：LaMET 计算 TMD 软函数；
- `refer/papers/First_Nucleon_Gluon_PDF_LaMET_latex/`：核子胶子 PDF 的 LaMET 格点计算；
- `refer/papers/Essential_Papers_on_Lattice_QCD_Parton_Physics_latex/` 与 `格点QCD部分子物理精华论文选_latex/`：本地导读文选（含梯度流/胶子 PDF/TMD 章节）。

上游只读论文 PDF 目录 `PQ/refer/papers/` 中与本链直接相关的原始文献（仅登记路径，不复制内容）：

- `PQ/refer/papers/Properties_and_uses_of_the_Wilson_flow_in_lattice_QCD_Luscher_2010.pdf`
- `PQ/refer/papers/Perturbative_analysis_of_the_gradient_flow_in_non-abelian_gauge_theories_Luscher_Weisz_2011.pdf`
- `PQ/refer/papers/Quasi_parton_distributions_and_the_gradient_flow_Monahan_Orginos_2017.pdf`
- `PQ/refer/papers/Off-lightcone_Wilson-line_operators_in_gradient_flow.pdf`
- `PQ/refer/papers/Accessing gluon parton distributions in large momentum effective theory.pdf`
- `PQ/refer/papers/Gluon_Transverse-Momentum-Dependent_Distributions_from_Large-Momentum_Effective_Theory_Zhu_2022.pdf`
- `PQ/refer/papers/One-loop_matching_for_gluon_lattice_TMDs_Schindler_2022.pdf`
- `PQ/refer/papers/Leading-twist_gluon_transverse_momentum_dependent_distributions_from_large-momentum_Xie_2025.pdf`
- `PQ/refer/papers/Renormalization_of_nonlocal_gluon_operators_on_the_lattice_Gavriel_2024.pdf`
- `PQ/refer/papers/Renormalization_of_transverse-momentum-dependent_parton_distribution_on_the_lattice_Zhang_2022.pdf`
- `PQ/refer/papers/Nonperturbative Determination of Collins-Soper Kernel from Quasi Transverse-Momentum Dependent Wave Functions.pdf`
- `PQ/refer/papers/TMD_Soft_Function_from_Large-Momentum_Effective_Theory_Ji_2019.pdf`
- `PQ/refer/papers/Lattice-QCD Calculations of TMD Soft Function Through Large-Momentum Effective Theory.pdf`
- `PQ/refer/papers/Systematic_Study_of_the_Self-Renormalized_Nucleon_Gluon_PDF_in_Large-Momentum_Effective_NieMiera_2025.pdf`
- `PQ/refer/papers/Unpolarized gluon PDF of the nucleon from lattice QCD in the continuum limit.pdf`
- `PQ/refer/papers/Accessing_the_Gluon_Momentum_Fraction_of_Nucleons_through_the_Gradient_Flow_Edwards_2026.pdf`
- `PQ/refer/papers/Energy-momentum_tensor_from_the_Yang-Mills_gradient_flow_Suzuki_2013.pdf`

文献约定与 PyQCD 源码/同提交文档冲突时，以 `PQ` 源码及其同提交文档为准；本地转排只用于公式追溯和术语对照（`refer/AGENTS.md:22-33`；`refer/git-rep/README.md`）。

### 12.3 本文件自检边界与后续补充方向

- **已核对**：按用户指令先读取 `~/PyQCD`（commit `dd992e9d`），并与仓库内 `refer/git-rep/PyQCD`（commit `c3a788c5`）对第 12.1 节核心文件做字节比较；正文引用统一转写为仓库内 `PQ` 前缀路径与行号。
- **未执行**：未运行 PyQCD 测试/真实系综/GPU/集群任务；未修改只读参考子模块；未对物理数值结果作新声称；所有“当前真实运行状态”均来自 `PQ/docs/` 的既有报告，不能冒充本轮验证。
- **后续补充**：若要把推导链升级为“方案闭合/真实数据验证”，优先按第 11.2 节补齐同几何 soft/rapidity、完整胶子–夸克 singlet mixing、两圈匹配核/完整演化、多格距/动量/体积/手征外推，以及绝对场归一化 `kappa_F` 与 `j_1,j_2` 的独立验证；任何升级必须保留 raw/intermediate、协方差/系统误差账本和 current-version 代码证据。
