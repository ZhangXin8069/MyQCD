# 梯度流重整化方案下核子内胶子 TMD-PDF 的格点计算：完整推导链

> **定位与状态**：本文从格点 QCD 配分函数出发，逐式推导梯度流重整化方案下核子胶子 TMD-PDF 的格点计算链，并把每一步对应到 PyQCD 的实现、近似条件与证据边界。这是“数学与算法推导链”，不是新的物理数值结果：PyQCD 当前真实系综生产仍为 `diagnostic_only`、`physical_acceptance=false`，未完成软/快度、完整光锥匹配与连续极限的门控。
>
> **引用约定**：正文采用学术论文式编号引用（如 `[1]`、`[2,3]`）；所有源码、同提交文档、论文与来源说明统一列于文末“参考文献”，正文不插入路径与网址。参考文献分组与来源说明体例参照 PyQCD dev63 README 的致谢/来源组织方式（见文末 E 组）；PyQCD 源码引用的持久基准为只读子模块，本次同时按用户指令先读取外部优先镜像并逐文件核对核心引用一致性，完整来源与固定提交统一见文末来源基准。
>
> **日期**：2026-12-30（修订：编号参考文献、推导细节展开、复杂逻辑链思维导图）。

## 0. 推导全貌、符号与阅读路径

### 0.1 总思维导图

```mermaid
mindmap
  root((梯度流核子胶子TMD PDF全链))
    约定与目标
      坐标轴 t z y x 与方向 0 1 2 3
      光锥目标 x g x b mu zeta
      三级层次 裸流观测量 准算符 光锥PDF
      四状态 实现 测试 方案闭合 真实数据
    1 流化
      V_tau 从同一U独立流化
      Z = P_ah Ω V†
      RK3 三阶段 W1 W2
      流能量 E = sum ReTr F F
      流窗 sqrt 8 tau 小于 z 与 b
      共同窗交集与不可判定
    2 胶子算符
      Clover F = -i/8 sum P-P†
      去迹 F_TL = F - TrF/Nc I
      对偶 Ftilde = 1/2 eps F
      staple 路径 -L z 到 +b 到 +L加z 方向z
      颜色闭合 Tr F W F W†
      O_U = T_U - S_U
      O_H = T_H - S_H 奇z
      schema 2x4x6xnzxnbxNt
    3 核子外态
      C2 nopol 与 pol35
      Cg5g4 反周期与source轴
      C3 = 共源协方差 C2O 减 C2 O
      R = C3 除 C2nopol
      complex与real分母模式
      JK删除一组 R减k 误差偏置
      谱展开与两态模型
      plateau SNR horizon
    4 梯度流重整化
      辅助场 h_v 给 Wilson线
      F垂直垂直与F平行垂直
      c_perp = 1 + as CA Ltau
      delta_m = -as CA sqrt 2pi/t
      Z_U = line 除 c_perp²
      Z_H = line 除 c_par c_perp
      z=0 spin2 或 NaN
      kappa_F 绝对归一与接受门
      SFTX 与端点转换区分
    5 非微扰与soft
      self_renormalize z0形状诊断
      Z_R 21参数 h_B短距长距
      C0 新8/3 旧3/2
      hybrid 短距比值与长距ZR
      大lambda尾 l1 lambda^-a1 exp
      矩形圈 Z_E 与 h_MSbar
      SDR Z_O 与 h_SDR
      proxy不能冒充测量
    6 光锥提取
      Hermitian延拓 h负z 等于 h z 共轭
      cos Re 与 sin Im
      quasi_tmd_pdf 与 hR_x 归一区分
      CS K = ln ratio 除 ln Pz ratio
      g0到g3 与 plus 处方
      Si截断 lambda_s
      ratio核与hybrid附加
      singlet混合与RGR
    7 外推与验收
      8参数 xg0 + a2 + a4 + a2Pz2 + 1/Pz2 + 1/Pz + mpi2 + exp
      协方差白化 L^-1 A
      多尺度可识别性与误差带
      流时 staple staircase Fourier尾
      误差账本与停用条件
      未闭合 soft rapidity matching continuum
```

### 0.2 符号、变量与单位总表（所有公式变量均有定义）

> **使用规则**：正文与算法中出现的每个变量，必须在本节总表或对应算法块前的“本算法变量说明”中给出具体含义、单位/取值域与上下文；同一字母在不同章节偶然复用时（例如 $L$ 可表示 staple 长度或空间格点数，$k$ 可表示流步号/K-space 变量），以该处局部变量说明为准并在公式旁重复标注。变量定义不足的公式不得进入交付稿。

#### 0.2.1 坐标、格点、群与连续场

| 符号 | 具体含义 | 单位/取值/约定 |
|---|---|---|
| $a$ | 格距 | 低层格点单位；换算时 $a_{\rm fm}$ 为 fm，$a_{\rm GeV^{-1}}$ 为 GeV$^{-1}$ |
| $a_{\rm fm}, a_{\rm GeV^{-1}}$ | fm 与 GeV$^{-1}$ 单位的格距 | $a_{\rm GeV^{-1}}=a_{\rm fm}\cdot\mathrm{GEV\_FM}$ |
| $\hbar c$ | 能量×长度换算常数 | PyQCD 中 `GEV_FM=5.067730716 GeV$^{-1}$·fm$^{-1}$`，`HBARC_GEV_FM=0.1973269804 GeV·fm`，历史 `fm_to_GeV=0.197 GeV·fm` |
| $N_c$ | 颜色数 | SU(3) 中 $N_c=3$；颜色指标 $a,b,c=1,\dots,N_c$ |
| $N_t,N_z,N_y,N_x$ | 时间与三个空间方向格点数 | 规范场数组轴序 $(N_t,N_z,N_y,N_x)$ |
| $N_l$ | 动量量子化所用空间长度 | $P_z=2\pi p_z/(N_l a)$ |
| $p_z$ | 格点整数纵向动量标签 | 整数，如 $P200$ 对应 $p_z=2$ |
| $x=(x,y,z,t)$ | 格点坐标四元组 | Lorentz 方向标签 $(x,y,z,t)=(0,1,2,3)$，轴映射 `axis=3-direction` |
| $\hat\mu,\hat\nu,\hat z,\hat b$ | 对应方向的单位格点平移 | $\hat\mu$ 表示方向 $\mu$ 的单位步 |
| $U_\mu(x)$ | 裸 SU(3) 规范链接 | 形状 `(Nt,Nz,Ny,Nx,4,3,3)`；$U_\mu(x)\to\Omega(x)U_\mu(x)\Omega^\dagger(x+\hat\mu)$ |
| $\Omega(x)$ | 格点规范变换矩阵 | $\Omega(x)\in SU(3)$ |
| $g_0$ | 裸强耦合 | Wilson 作用量中的耦合 |
| $\beta$ | Wilson 作用量参数 | $\beta=2N_c/g_0^2=6/g_0^2$ |
| $S_W[U]$ | Wilson 规范作用量 | 见 §1.1 |
| $P_{\mu\nu}(x)$ | 基本 plaquette | $U_\mu(x)U_\nu(x+\hat\mu)U_\mu^\dagger(x+\hat\nu)U_\nu^\dagger(x)$ |
| $P_q(x),q=1,\dots,4$ | Clover 四片 plaquette | 围绕 $x$ 的四叶 Clover 离散 |
| $A_\mu,B_\mu$ | 连续规范场与流化规范场 | $B_\mu(0)=A_\mu$ |
| $G_{\mu\nu},F_{\mu\nu}$ | 连续场强与格点 Clover 场强 | $F_{\mu\nu}^{\rm code}\sim a^2F_{\mu\nu}^{\rm cont}$ |
| $F_{\mu\nu}^{\rm clov},F_{\mu\nu}^{\rm TL}$ | 四叶 Clover 场强与去迹版本 | $F^{\rm TL}=F-\operatorname{Tr}(F)\mathbf1/N_c$ |
| $\widetilde F_{\mu\nu}$ | 对偶场强 | $\widetilde F_{\mu\nu}=\frac12\epsilon_{\mu\nu\rho\sigma}F_{\rho\sigma}$ |
| $F^{\rm E},F^{\rm M},\widetilde F^{\rm E},\widetilde F^{\rm M}$ | Euclidean/Minkowski 场强与对偶 | 见 §3.5.1 的 Wick 旋转字典 |
| $\epsilon_{\mu\nu\rho\sigma}$ | Levi-Civita 张量 | 取 $\epsilon^{\rm E}_{xyzt}=+1$ 与 $\epsilon^{\rm M}_{0123}=+1$ |
| $\eta_{\mu\nu}$ | Minkowski 度规 | $\operatorname{diag}(1,-1,-1,-1)$ |
| $E_i,B_i$ | 色电场/色磁场分量 | $E_i=F^{\rm M}_{0i}$，$F^{\rm M}_{ij}=-\epsilon_{ijk}B_k$ |
| $D_\mu$ | 协变导数 | $D_\mu=\partial_\mu+[A_\mu,\cdot]$ 或相应流化场版本 |
| $T^a,T_{\rm adj}^a$ | 基础/伴随表示生成元 | 归一 $\operatorname{Tr}(T^aT^b)=\frac12\delta^{ab}$ |
| $C_A,C_F,T_R$ | SU(3) Casimir | $C_A=3$，$C_F=4/3$，$T_R=1/2$ |
| $\alpha_s$ | 强耦合 | 无下标时为相应标度处的真耦合；须与 $\kappa_F$ 等同批约定 |
| $a_s$ | $\alpha_s/(4\pi)$ | 局域短距系数使用 |
| $\bar\alpha$ | $\alpha_s C_A/(2\pi)$ | 胶子 ratio/hybrid 核使用 |
| $\mu$ | UV 重整化标度 | GeV；具体客体（端点/短距/匹配）在上下文标明 |
| $\zeta$ | TMD 快度标度 | 通常与 $\zeta_z,\zeta_{\rm ref}$ 联用；见 §8 |
| $\Gamma$ | 极化/洛伦兹投影标签 | 取非极化/螺旋度或具体 Dirac/张量投影；算法局部定义见正文 |
| $M_N$ | 核子质量 | 默认示例 $0.94$ GeV |
| $\Lambda_{\rm QCD}$ | QCD 标度参数 | GeV；在对数中与 $\Lambda$ 同义时上下文说明 |

#### 0.2.2 流化、几何与算符变量

| 符号 | 具体含义 | 单位/取值/约定 |
|---|---|---|
| $t_f$ | 物理流时间 | GeV$^{-2}$；不可与插入时间 $t_{\rm ins}$ 混用 |
| $\hat\tau$ | 无量纲流时间 | $\hat\tau=t_f/a^2$；代码梯度流接口的 `tau` |
| $\epsilon$ | Wilson flow RK3 步长 | 无量纲（$\Delta t/a^2$），默认 $0.01$，建议 $\lesssim0.05$ |
| $n_{\rm step},n$ | RK3 总步数 | $n=\lceil\hat\tau/\epsilon\rceil$ 或调用者显式给出 |
| $\Delta$ | 实际单步流时间 | $\Delta=\hat\tau/n$ |
| $k$ | 流步序号（§2）或 jackknife 被剔组态号（§5）或匹配动量分数（§8） | 局部上下文定义，不跨节复用含义 |
| $W_0,W_1,W_2$ | RK3 中间场 | $W_0=V$；$W_1,W_2$ 见 §2.2.2 |
| $Z_0,Z_1,Z_2$ | RK3 三阶段 $\mathfrak{su}(3)$ 生成元 | $Z_i=P_{\rm ah}[\Omega(W_i)W_i^\dagger]$ |
| $V,V_{t_f},V_\mu(x)$ | 流化链接场 | $V_\mu(x)$ 的分量；$V_{t_f}$ 是整个流场 |
| $\Omega_\mu(x)$ | 6-staple 和 | 6 个正反 staple 的链接和；与规范变换 $\Omega(x)$ 区别靠下标 |
| $P_{\rm ah}[M]$ | 无迹反厄米投影 | $P_{\rm ah}[M]=(M-M^\dagger)/2-\operatorname{Tr}(M-M^\dagger)\mathbf1/(2N_c)$ |
| $s_3(A)$ | 经行列式归一的 $SU(3)$ 指数 | $\operatorname{proj}_{SU(3)}(e^A)$，用于 RK3 更新 |
| $E(t_f,x),E_k$ | 流能量密度与第 $k$ 步流能量 | $E=\sum_{\mu<\nu}\operatorname{Re}\operatorname{Tr}(F_{\mu\nu}^2)$ |
| $t_0$ | 尺度设定流时间 | $t_0^2\langle E(t_0)\rangle=0.3$ |
| $r_{\rm flow}$ | 流平滑半径 | $r_{\rm flow}=\sqrt{8t_f}=a\sqrt{8\hat\tau}$ |
| $z$ | 纵向分离 | 低层格点整数 $z/a$；匹配时 $z_{\rm fm}$ 或 $z_{\rm GeV^{-1}}$ |
| $b_\perp$ | 横向位移大小/向量 | 一维接口为整数 $b$；二维接口用 $(b_x,b_y)$ |
| $b_x,b_y$ | 二维横向分量 | 格点单位；顺序由 `transverse_order` 指定 |
| $L$ | staple 臂长（§3–§7）或空间格点数（§9） | 单位格点/无量纲；§9 外推中空间格点数记 $L_s$ 以避免混淆 |
| $L_s$ | 空间线性尺寸（格点数） | §9 外推与有限体积项使用 |
| $\ell$ | staple 臂长的物理记法 | 与 $L$ 同义时上下文说明；常用格点单位 |
| $x_{\rm dir},z_{\rm dir},b_{\rm dir},i,j$ | 方向标签与横向两方向 | 空间方向 $0,1,2$；$i=(z\_dir+1)\bmod3$，$j=(z\_dir+2)\bmod3$ |
| $W_{\rm st}(x,y;L)$ | staple Wilson 线 | 从 $x$ 到 $y=x+z\hat z+b_\perp\hat b$ 的路径有序乘积；$W_{\rm st}^\dagger=W_{\rm st}(y,x;L)$ |
| $W_\square(x;r,b_\perp)$ | 矩形 Wilson 圈 | 沿 $z$ 走 $r$ 步、横向 $b_\perp$ 步再返回的闭合圈 |
| $\mathcal P$ | 路径有序乘积符号 | 按路径顺序左乘链接/生成元 |
| $M_{\mu\nu;\rho\sigma}(x)$ | 双局域胶子矩阵元 | $\kappa_{\rm color}\operatorname{Tr}[F_{\rho\sigma}(x)W_{\rm st}(x,y;L)F_{\mu\nu}(y)W_{\rm st}^\dagger(x,y;L)]$（两端已去迹） |
| $\kappa_{\rm color}$ | 颜色归一因子 | 基础迹 $1$；伴随归一 $2$ |
| $ti,tj,ij$ | 三个基础 Lorentz pair 的局域矩阵元 | $ti=M_{ti;ti}$，$tj=M_{tj;tj}$，$ij=M_{ij;ij}$ |
| $M_{titi},M_{ijij}$ | 组合矩阵元 | $M_{titi}=ti+tj$，$M_{ijij}=2ij$ |
| $T_U,S_U,T_H,S_H$ | 非极化/螺旋度 temporal 与 spatial 组合 | $T_U=M_{titi}$，$S_U=M_{ijij}$；$T_H$ 用对偶原点端点 |
| $O_U,O_H$ | 非极化/螺旋度算符组合 | $O_U=T_U-S_U$，$O_H=T_H-S_H$；原始 schema 的 helicity `combined` 是 $T_H+S_H$ |
| $O_{\rm even},O_{\rm odd}$ | 偶/奇 $z$ 投影 | $O_{\rm even}=O(+z)+O(-z)$，$O_{\rm odd}=O(+z)-O(-z)$，均不默认除 $1/2$ |
| $\text{channel}$ | 通道标签 | $0=$非极化，$1=$螺旋度 |
| $\text{orientation}$ | 方向轴 | $0=+z$，$1=-z$，$2=+z+(-z)$，$3=+z-(-z)$ |
| $\text{component}$ | 六分量轴 | $0=\mathrm{combined}$，$1=M_{titi}$，$2=M_{ijij}$，$3=ti$，$4=tj$，$5=ij$ |
| $\kappa_F$ | 连续 $gF$ 与 Clover 代码场的树级归一 | $(gF)_{\rm cont}=\kappa_F F_{\rm code}$；双局域乘 $\kappa_F^2$ |
| $O^{\rm flow},O^{\rm GF,R},O^{\rm MSbar}$ | 流化裸算符/去局域 UV 流化算符/$\overline{\rm MS}$ 算符 | 由上下文区分是否含局域 UV 减除 |
| $\text{line}(z)$ | 线质量指数因子 | $\exp(-\delta m_A\lvert z_{\rm GeV^{-1}}\rvert)$ |

#### 0.2.3 核子关联、谱提取与统计变量

| 符号 | 具体含义 | 单位/取值/约定 |
|---|---|---|
| $N_\Gamma(x,t)$ | 带极化投影 $\Gamma$ 的核子插值算符 | 源/汇的色单态插值 |
| $\Gamma_2$ | 两点投影标签 | `nopol` 或 `pol35`；局部也可表示其他投影，按公式说明 |
| $\Gamma_{\rm src},\Gamma_{\rm sink}$ | 源/汇 Dirac 插值结构 | `Cg5g4` 时均取 $\gamma_7\gamma_4$ |
| $\gamma_0,\gamma_3,\gamma_4,\gamma_5,\gamma_7$ | DeGrand–Rossi γ 矩阵 | 库内约定；$\gamma_7=\gamma_3\gamma_1$ |
| $P_{\rm nopol}$ | 非极化投影矩阵 | $\frac12(\gamma_0+\gamma_4)$ |
| $P_{\rm pol35}$ | 双极化投影矩阵 | $P_{\rm nopol}(i\gamma_3\gamma_5)$ |
| $C_2(t_{\rm sep};P_z,\Gamma_2)$ | 核子两点关联函数 | 源分辨/源平均版本按上下文注明；$t_{\rm sep}$ 为源–汇时间分离 |
| $C_2^{\rm nopol},C_2^{\rm pol35}$ | 两个投影两点函数 | 完整复数；可带 `(source,dt)` 轴 |
| $O_{z,b}^{g,\Gamma}(t_{\rm ins})$ | 流化胶子算符在 $t_{\rm ins}$ 时间片的空间求和 | 单位格点/归一按所在节说明 |
| $C_3^g(t_{\rm sep},t_{\rm ins};z,b;P_z,\Gamma_2)$ | 断连胶子三点函数（已真空扣除） | 定义见 §5.3.1 |
| $C_{3,U},C_{3,H}$ | 非极化/螺旋度断连协方差分子 | 分别用 `nopol`/`pol35` 的 $C_2$ 乘 $O$ 后扣除 |
| $N_c,N_s$ | 组态数与源时数 | 正偶数/正整数；$N_c=1$ 时 $C_3$ 恒零 |
| $c,s$ | 组态索引、源时索引 | $c=1,\dots,N_c$；$s=1,\dots,N_s$ |
| $t_{\rm sep},dt$ | 源到汇的格点时间分离 | 整数格点单位 |
| $t_{\rm ins},dtau$ | 算符插入相对源的时间 | 整数格点单位；与 $t_f$ 独立 |
| $t_i,t_0$ | 插入时间/源时间变量的具体别名 | 在 §5 谱分解中 $t_i$ 等价于 $t_{\rm ins}$；$t_0$ 为源时 |
| $\overline{C_2}_s,\overline{O}_s,\overline{C_2O}_s$ | 固定源 $s$ 的组态平均 | 定义见 §5.3.2 |
| $C_{3,s}$ | 固定源 $s$ 的真空扣除协方差 | $\overline{C_2O}_s-\overline{C_2}_s\overline{O}_s$ |
| $C_2^{\rm den}$ | ratio 分母 | `complex` 模式取 $C_2$，`real` 模式取 $\operatorname{Re}C_2$ |
| $R,R_U,R_H$ | ratio $C_3/C_2^{\rm den}$ 及通道版本 | 完整复数；不提前实虚投影 |
| $R_{H,\rm phys}$ | 物理螺旋度投影 | $\operatorname{Re}[-iR_H]=\operatorname{Im}R_H$ |
| $R^{(-k)}$ | 剔除组态 $k$ 后的 leave-one-out ratio | delete-one jackknife 样本 |
| $\bar R_{\rm JK}$ | leave-one-out 样本均值 | $N_c^{-1}\sum_kR^{(-k)}$ |
| $R_{\rm BC}$ | jackknife 偏差修正估计 | $N_c R-(N_c-1)\bar R_{\rm JK}$ |
| $\sigma_{\operatorname{Re}R},\sigma_{\operatorname{Im}R}$ | ratio 实/虚部 jackknife 误差 | 公式见 §5.6.3 |
| $A_n,B_{nm}$ | 两点/三点谱展开系数 | $A_n=\langle0\lvert N\lvert n\rangle\langle n\lvert\bar N\lvert0\rangle$ 等 |
| $m_n,m_i,m_0$ | 核子本征态质量/基态质量 | GeV（格点单位） |
| $\Delta E,\Delta E_n$ | 激发态能隙 | $m_n-m_0$ 或模型拟合参数 `dE` |
| $c_0$ | 裸基态矩阵元 | 拟合/平台提取结果；$c_1$ 为激发态系数 |
| $B_{00},B_{01},P(t_{\rm ins})$ | 两态谱参数与固定插入时间的物理组合 | $P(t_{\rm ins})=B_{00}+B_{01}e^{-\Delta E t_{\rm ins}}$ |
| $B_{00,\rm eff}(t_{\rm sep})$ | 逐 $t_{\rm sep}$ 有效基态振幅 | 用于平台判据 |
| $N_{\rm data},N_{\rm rep},N_{\rm sample}$ | 数据点数、重采样副本数 | 不同轴不得混用 |
| $\mathrm{JK},\mathrm{BC}$ | jackknife 与偏差修正标记 | 用于变量下标 |

#### 0.2.4 梯度流匹配、短距 OPE、$Z_R$/hybrid 与 soft 变量

| 符号 | 具体含义 | 单位/取值/约定 |
|---|---|---|
| $L_\tau(\mu)$ | 流对数 | $\ln(2\mu^2t_fe^{\gamma_E})$；$t_f$ 用 GeV$^{-2}$ |
| $\mu_\tau$ | 自然流时标度 | $e^{-\gamma_E/2}/\sqrt{2t_f}$，使 $L_\tau(\mu_\tau)=0$ |
| $c_{\parallel\perp}$ | 平行–垂直端点系数 | 一圈 $1+\mathcal O(\alpha_s^2)$，见 §6.3.4 |
| $c_{\perp\perp}$ | 垂直–垂直端点系数 | $1+\alpha_sC_A L_\tau/(4\pi)+\cdots$ |
| $\delta m_A$ | 伴随 Wilson 线线质量 | $-\alpha_sC_A\sqrt{2\pi/t_f}/(4\pi)+\cdots$，GeV |
| $Z_U,Z_H$ | 非极化/螺旋度端点/线质量转换因子 | 公式见 §6.4，含可选 $\kappa_F^2$ |
| $C_{\rm loc},R_{\rm loc,MS},R_{\rm loc,flow}$ | 局域 spin-2 转换系数与矩阵元 | $R_{\rm loc,MS}=(2-C_{\rm loc})R_{\rm loc,flow}$ |
| $h_v(x)$ | 一维伴随辅助场 | 满足 $\mathcal L_h=\bar h_v iv\cdot D h_v$ |
| $\mathcal L_h$ | 辅助场拉氏量 | 给出 Wilson 线传播子 |
| $g_\parallel^{\mu\nu},g_\perp^{\mu\nu}$ | 相对 Wilson 线方向的平行/垂直投影 | 见 §6.3.3 |
| $F_{\parallel\perp},F_{\perp\perp}$ | 平行–垂直/垂直–垂直场强分量 | 由上述投影定义 |
| $J_{\parallel\perp},J_{\perp\perp}$ | 局域胶子–辅助场 current | $gF_{\parallel\perp}h_v$、$gF_{\perp\perp}h_v$ |
| $c_i,c_j$ | 两个端点的局域 current 匹配系数 | 取 $c_{\parallel\perp}$ 或 $c_{\perp\perp}$ |
| $Z_{\rm MS}(z,\mu)$ | 短距 ${\rm MSbar}$ 因子（$Z_R$ 短距段使用） | $1+a_s C_A(\frac53L_z+3)+\cdots$ |
| $L_z$ | 短距对数 | $\ln(\mu^2z^2e^{2\gamma_E}/4)$，$z$ 用 GeV$^{-1}$ |
| $z_{\rm GeV},z_{\rm GeV^{-1}},z_{\rm fm}$ | 同一纵向距离的不同单位表示 | 按上下文/换算常数转换 |
| $X_g,X_\Sigma,Y_g,Y_m$ | 局域短距矩阵元分量 | 胶子张量/夸克 singlet/标量分量 |
| $C_g^{(2)},C_\Sigma^{(2)},C_g^{(0)},C_m^{(0)}$ | 局域 NLO 匹配系数 | 公式见 §7.3.1 |
| $D_T,D_S,D_{T-S},D_{T+S}$ | 静态局域投影分母 | 由 $X_g,Y_g$ 线性组合 |
| $h_A^{\rm OPE},h_T^{\rm OPE},h_S^{\rm OPE},h_{T-S}^{\rm OPE}$ | 局域 OPE 矩阵元 | $A=T,S,T-S$ |
| $Z_{\rm MS}^{\rm abs},Z_{\rm MS}^{\rm norm}$ | 绝对/归一短距参照因子 | $Z_{\rm MS}^{\rm norm}=h^{\rm OPE}/D_A$ |
| $\zeta_{{\rm eff},T},\zeta_{{\rm eff},S},\zeta_{{\rm eff},T-S}$ | 局域混合因子 | flowed 与 ${\rm MSbar}$ 投影之比 |
| $j_1,j_2$ | 局域混合 $\zeta_{\rm eff}=1+a_sj_1+a_s^2j_2$ 的输入系数 | 需调用方提供，无通用数值闭式 |
| $K_{\rm norm}$ | 归一化端点因子 | 含 $j_1,j_2,b_1,b_2$，见 §7.3.1 |
| $b_1,b_2$ | 胶子端点一圈/两圈系数 | $b_1=C_A L_f$；$b_2$ 来自两圈闭式 |
| $L_f$ | 流对数（两圈模块记法） | $L_f=\ln(2\mu^2t_f)+\gamma_E$，与 $L_\tau$ 对应 |
| $C_0(z,\mu;z_s)$ | 胶子 ratio 方案短距系数 | $1+\bar\alpha(\frac56L_z+\frac83)$；$z=0$ 时 $1$ |
| $c_0^{\rm old},C_0^{\rm old}$ | 历史旧版短距系数 | $c_0^{\rm old}=\frac56L_z+\frac32$；勿与新 $8/3$ 混用 |
| $z_{\rm eff},z_s$ | 冻结尺度/混合拼接点 | $z_{\rm eff}=\min(\lvert z\rvert,z_s)$；$z_s$ 单位 fm 或 GeV$^{-1}$ 按上下文 |
| $Z_R(z)$ | 非微扰 $Z_R$ 重整化因子 | $Z_R=\exp(\ln Z_R)$，参数化见 §7.5.1 |
| $k,d,m_0,m_2,\Lambda,f_1,f_2$ | $Z_R/h_B$ 拟合背景参数 | 单位随公式；$\Lambda$ 为 QCD 标度拟合参数 |
| $g_j,g_1\dots g_{14}$ | $h_B$ 长距非微扰节点参数 | 逐节点拟合，非闭式 |
| $h_B(z)$ | 经 $z=0$ 归一的短距/长距桥接数据 | $h_B=c_0(z)/c_0(0)$ |
| $z_1,z_{1,\rm GeV}$ | $h_B$ 短距/长距分界 | 默认 $z_1\approx0.301$ fm |
| $\eta_s$ | hybrid 长距归一锚点 | $Z_R(z_s^{\rm long})/h_R(z_s^{\rm long};P_z=0)$ |
| $\lambda$ | Ioffe 时间变量 | $\lambda=z_{\rm GeV^{-1}}P_z$ |
| $l_1,a_1,\lambda_0$ | 大 $\lambda$ 尾模型参数 | $h_R\sim l_1\lambda^{-a_1}e^{-\lambda/\lambda_0}$ |
| $\lambda_{\rm extra},\lambda_{\max}$ | 插值/外推分界与积分上限 | 无量纲 ($\lambda$) |
| $Z_E(r,b_\perp;1/a)$ | 矩形 Wilson 圈软因子 | 空间平均的 $\operatorname{Re}\operatorname{Tr}W_\square/N_c$ |
| $r$ | $Z_E$ 纵向矩形边长 | 格点单位 |
| $\sqrt{Z_E}$ | 软因子平方根 | 严格正实 |
| $h_{\rm MSbar}(z,b_\perp;\mu)$ | 一圈 ${\rm MSbar}$ 参考矩阵元 | 公式见 §7.7.2 |
| $Z_O(1/a,\mu,\Gamma)$ | SDR 短距重整化因子 | $h_{\rm ref}/(\sqrt{Z_E^{\rm ref}}h_{\rm MSbar}^{\rm ref})$ |
| $h^{\rm SDR}$ | SDR 重整化 TMD 矩阵元 | 完整链见 §7.7.2 |
| $R_{\rm square},S_I(b_\perp,\mu)$ | 内禀软函数框架输入与原始软函数 | `soft_function_intrinsic` 实际返回 $R/R[0]$ |
| $\mathrm{proxy\_terms}$ | 代理项元数据 | 标出 `cs_kernel=0`/`soft_factor=1` 等未测量占位 |

#### 0.2.5 Fourier、CS 核、匹配、演化与外推变量

| 符号 | 具体含义 | 单位/取值/约定 |
|---|---|---|
| $h_R(z,b_\perp;P_z;\mu,\zeta)$ | 重整化坐标空间胶子矩阵元 | 正半轴 $z\ge0$；复/实按通道 |
| $f_{g/N}^{[\Gamma]}(x,b_\perp;\mu,\zeta)$ | 光锥胶子 TMD-PDF | $\Gamma$ 非极化/螺旋度投影 |
| $g(x,\mu),\Delta g(x,\mu)$ | 共线胶子/螺旋度分布 | $x$ 为纵向动量分数 |
| $\widetilde g^{\,[\Gamma]}(x,b_\perp;P_z,\mu,\zeta_z)$ | 准 TMD 分布 | 由 $h_R$ Fourier 变换得到 |
| $x,b_\perp,y$ | 动量分数、横向坐标、卷积积分变量 | $x,y\in(-1,1)$ 按支持；$b_\perp$ 单位 fm/GeV$^{-1}$ 按上下文 |
| $P_z,P_t$ | 核子纵向动量与能量分量 | GeV；$P_t=\sqrt{M_N^2+P_z^2}$ |
| $\mathcal N$ | 准 TMD Fourier 归一因子 | $\mathcal N=P_z^2/P_t^2$ |
| $z_{\max},n_{\rm pts}$ | Fourier 积分上限与插值节点数 | $z_{\max}$ 单位 fm 或 GeV$^{-1}$；$n_{\rm pts}\ge2$ |
| $I(x)$ | 正半轴 Fourier 积分值 | $2\int_0^{z_{\max}}dz[\cos(xP_zz)\operatorname{Re}h_R+\sin(xP_zz)\operatorname{Im}h_R]$ |
| $\Phi_g^{[\Gamma]}(x,b_\perp;\mu,\zeta)$ | 坐标空间 TMD 关联函数定义 | 见 §1.2 |
| $\mathcal M_U^{\rm M},M_{\mu\nu;\rho\sigma}^{\rm M}$ | Minkowski 双局域矩阵元 | 见 §3.5.2 |
| $M_{pp}(\nu,b_\perp)$ | 不变振幅 | $\nu$ 为 Ioffe 时间节点；$x g=-(2/\pi)\int\cos(x\nu)\operatorname{Re}M_{pp}$ |
| $\nu,\nu_{\rm grid}$ | Ioffe 时间及节点 | $\nu$ 无量纲；节点从 0 起严格递增 |
| $\mathfrak M_U,\mathfrak M_H,\mathfrak I_g,\Delta\mathfrak I_g$ | reduced pseudo-ITD 与光锥 ITD | $C_U,C_H$ 为其匹配核；$u$ 为卷积变量 |
| $\zeta_z,\zeta_{\rm ref}$ | 快度标度与参考标度 | $\zeta_z=(2\lvert y\rvert P_z)^2$，$\zeta_{\rm ref}=(2p_{z,\rm scale})^2$ |
| $p_{z,\rm scale}$ | 参考快度标度动量 | GeV；`pz_scale` 参数 |
| $K(b_\perp)$ | Collins–Soper 核（斜率） | $K=\ln\lvert h_R(P_{z1})/h_R(P_{z2})\rvert/\ln(P_{z1}/P_{z2})$；符号/因子与文献定义对齐 |
| $z_{\rm ref}$ | 提取 CS 核的参考 $z$ 行 | 工程默认 $1$（$z=0$ 无 Wilson 线信息） |
| $\mathrm{err},\mathrm{min\_significance}$ | CS 比值误差与显著性阈值 | `errors` 与 `min_significance` 参数；$s=\lvert R\rvert/\mathrm{err}$ |
| $\xi$ | 动量分数比 $\xi=x/y$ | 匹配核三分区变量 |
| $\lambda_s,\lambda_{s,\rm fm}$ | 大 $\lambda$ 截断与 fm 输入 | $\lambda_s=\lambda_{s,\rm fm}P_z/\mathrm{HBARC}$（无量纲） |
| $\operatorname{Si}(x)$ | 正弦积分 | $\int_0^x\sin t/t\,dt$；$g_0$ 截断项出现 |
| $g_0,g_1,g_2,g_3,g(\xi,y)$ | 一圈混合匹配分区核与总核 | 公式见 §8.4.2 |
| $C^{\rm hybrid}(\xi)$ | 混合方案一圈匹配核 | $\delta(1-\xi)+\frac{\alpha_sC_A}{2\pi}g(\xi,y)$ |
| $C_{gg},C_{gq},C_{qg},C_{qq}$ | singlet 扇区匹配矩阵元/核 | 按通道与投影取值 |
| $K^{gg}_{\rm ratio}(\xi,q,\mu)$ | ratio 方案 gg 动量核 | 括号内函数；$q=\lvert p_z\rvert$ 部分子动量 GeV |
| $Q(\xi),R(\xi),J(\xi)$ | ratio 核多项式 | $Q=\xi^2-\xi+1$，$R=12\xi^3-18\xi^2+28\xi-11$，$J=-36\xi^4+72\xi^3-78\xi^2+32\xi-3$ |
| $\Delta K_{\rm hybrid},\Delta K_{\rm direct}$ | hybrid/direct 附加项 | 公式见 §8.4.4 |
| $K_{\rm mat}$ | plus 处方的离散核矩阵 | 形状 `(len(x),len(y))`；contains quadrature weights and subtraction |
| $v(y,b),\mathrm{rap},\mathrm{tree},\mathrm{matched}$ | 匹配算法局部变量 | $v$ 卷积输入；$\mathrm{rap}$ 快度演化；$\mathrm{tree}$ 树级插值；$\mathrm{matched}$ 输出 |
| $C_{n,g/g},C_{n,g/q},C_{n,gg}^{\rm ratio},C_{n,gq}^{\rm ratio}$ | leading-twist OPE 矩系数 | $n$ 为矩阶；$H_n,H_n^{(2)}$ 调和数 |
| $\delta C_{g/g}^{\rm unpolar/helicity}$ | ratio 方案矩修正 | 式中 $r$ 为矩比 $a_2^\Sigma/a_2^g$ 或 $\Delta a_3^\Sigma/\Delta a_3^g$ |
| $P_{gg},P_{gq},P_{qg},P_{qq}$ | LO DGLAP splitting 函数/矩 | 变量 $x$/$n$；$n_f$ 活跃味数 |
| $\widetilde P_2,A_U,\beta_0,J$ | T−S RGR 矩阵及演化参数 | $n_f=3$ 时 $\beta_0=9$；$J=(2/\beta_0)\ln(\alpha_s(\mu_i)/\alpha_s(\mu))$ |
| $\alpha_s(\mu_i),\mu_i$ | 匹配尺度处耦合与自然尺度 | $\mu_i=c\cdot2e^{-\gamma_E}/\lvert z\rvert$（`rgr_natural_scale`） |
| $S_{\rm APV},N_A,b_R,d_1,r_{A0},s$ | APV renormalon 和参数 | $s=2\pi/(\beta_0\alpha)$；常量见 §8.5.4/参考条目 |
| $a,P_z,m_\pi,m_{\pi,\rm phy},L_s$ | 外推的格距、动量、π 质量、物理 π 质量、空间尺寸 | $a$ 用 GeV$^{-1}$，$P_z,m_\pi$ 用 GeV，$L_s$ 无量纲 |
| $xg_0,f_x,l_x,h_x,d_x,b_x,k_x,c_x$ | 8 参数外推模型系数 | 分别为连续极限、$a^2$、$a^4$、$a^2P_z^2$、$1/P_z^2$、$1/P_z$、$m_\pi^2$、有限体积项系数 |
| $f(x;a,P_z,m_\pi,L_s)$ | 外推模型函数值 | 固定 $x$ 的线性模型，见 §9.2 |
| $A_i,A,d,B,c,\hat c$ | 设计矩阵行/矩阵、数据向量/样本矩阵、参数向量/估计 | 行定义见 §9.2；$d$ 为均值数据，$B$ 为含样本轴数据 |
| $C,L_{\rm chol},A_w,B_w$ | 样本协方差、Cholesky 因子、白化矩阵 | $C=L_{\rm chol}L_{\rm chol}^T$；$A_w=L_{\rm chol}^{-1}A_{\rm free}$，$B_w=L_{\rm chol}^{-1}B$；$L_{\rm chol}$ 与空间尺寸 $L_s$ 区分 |
| $\chi^2,\sigma_{\hat xg_0},N_{\rm data}$ | 拟合残差、截距标准误、数据点数 | 自由度 $\max(N_{\rm data}-8,1)$；可识别性另查秩/条件数 |
| $xg_0,\mathrm{xg0\_mean},\mathrm{xg0\_std},\mathrm{samples\_out}$ | 连续外推结果、均值、样本标准差与逐副本样本 | `fit_hR_PDF_extrap_boot` 返回约定 |
| $\mathrm{ddof},\mathrm{max\_x}$ | 标准差自由度参数与 $x$ 截断 | `ddof=0` 为逐样本标准差；默认 `max_x=1.0` |

**符号冲突的处理原则**：PyQCD 代码中 `tau` 在梯度流接口里专指无量纲流时间 $\hat\tau$，而在旧分析文档里也被用来表示插入时间；本文统一写作 $t_f$（流时间）与 $t_{\rm ins}$（插入时间），$dt=t_{\rm sep}$ 表示源–汇分离。$L$ 在算符几何处是 staple 长度，在 §9 外推处显式改记 $L_s$ 表示空间格点数；Cholesky 因子改记 $L_{\rm chol}$。$k$ 在 §2 是流步号、§5 是 jackknife 剔除组态号、§8 是动量分数，各处均有局部定义。

#### 0.2.6 算法伪代码记号

- `$x\leftarrow y$` 表示把 $y$ 的值赋给 $x$；等号 `$=$` 用于定义/约束或数学相等，按上下文区分。
- `for $k=1,\dots,n$` / `while` 表示循环；缩进表示嵌套步骤；`如果 ... 则 ...` 表示分支或门控；`返回` 终止算法并输出所列对象。
- `NaN` 表示按约定不可用/被 mask 的数值；`proxy` 表示未测量时显式使用的占位值（不是物理测量）。
- 代码参数名（`tau`、`a_fm` 等）与数学符号的对应在“本算法变量说明”中逐项给出；局部变量名不得与全局符号表冲突，若同名则按该处说明重新解释（如 $k$ 的流步号/jackknife 编号/动量分数含义）。



### 0.3 三级层次与证据状态

推导链必须严格区分三个层次，不能互相替代 [1,2]：

1. **格点有限流裸观测量**：裸链接经四维 Wilson flow 得到 $V_{t_f}$，再构造 Clover 双局域算符；与核子外态形成断连三点并提取裸矩阵元 $c_0(z,b;P_z,t_f)$。
2. **梯度流方案到 $\overline{\mathrm{MS}}$ 准算符/坐标矩阵元**：通过小流时间展开（SFTE）、Wilson 线辅助场、端点系数、线质量、局部 spin-2 转换与绝对场归一化 $\kappa_F$，得到准矩阵元或坐标空间 scheme 链 $h_R(z,b;P_z;\mu,\zeta)$。
3. **准/伪分布到光锥 TMD-PDF**：通过 Fourier 变换、Collins–Soper 核、soft/rapidity 因子与 LaMET/pseudo-ITD 匹配核，再联合连续极限得到光锥 TMD-PDF $f_{g/N}^{[\Gamma]}(x,b_\perp;\mu,\zeta)$。

证据等级沿用 PyQCD 四状态 [3,4]：**实现存在**（接口/函数可调用）、**测试通过**（受控输入断言）、**方案闭合**（soft/rapidity/flow/matching/尺度明确）、**真实数据验证**（真实逐组态核子三点、系统扫描和误差账本齐全）。后文的推导会标明每步依赖的假设和当前实现状态；通过代码测试不等于物理方案闭合。

### 0.4 推导链的总体方程

把整条链写成一个主方程，后续各节逐项展开：

$$
\begin{aligned}
&f_{g/N}^{[\Gamma]}(x,b_\perp;\mu,\zeta)\\
&\quad\leftarrow
\widetilde f_{g/N}^{[\Gamma]}(x,b_\perp;P_z,\mu,\zeta_z)
=\mathcal M\!\left[
\frac{1}{\mathcal N}\int\frac{dz}{2\pi P_z}e^{-ixP_zz}
\,Z_{ij}(t_f,z;\mu)\,\kappa_F^2\,
\left\langle P\left|O_{ij}^{\mathrm{flow}}(z,b_\perp;t_f)\right|P\right\rangle_{\mathrm{conn}}
\right]\\
&\quad\leftarrow
h_R(z,b_\perp;P_z;\mu)
\leftarrow
\frac{C_3^g(z,b_\perp;t_{\mathrm{sep}},t_{\mathrm{ins}})}{C_2(t_{\mathrm{sep}})}
\leftarrow
\left\{C_2,\;O_{ij}^{\mathrm{flow}}=\text{Clover+staple}\right\}
\leftarrow
\left\{U_\mu(x),\;V_{t_f}\right\}.
\end{aligned}
$$

其中 $\mathcal M$ 概括 Fourier/CS/soft/rapidity/匹配及外推操作；$Z_{ij}$ 是第 6–7 节的端点、短距或 hybrid 重整化因子；$O_{ij}^{\mathrm{flow}}$ 是第 3–4 节的 TMD 算符组合；$\langle\cdot\rangle_{\mathrm{conn}}$ 是第 5 节的断连真空扣除与源/组态平均。下面按“格点输入 → 关联函数 → 重整化 → 光锥提取 → 外推”展开。

---

## 1. 从 QCD 配分函数到目标 TMD-PDF

### 1.1 Euclidean 格点 QCD 的起点

四维 Euclidean 格点上，规范场由 $SU(3)$ 链接变量 $U_\mu(x)$ 表示。Wilson 规范作用量为

$$
S_W[U]
=\frac{2N_c}{g_0^2}\sum_{x}\sum_{\mu<\nu}
\left[1-\frac{1}{N_c}\operatorname{Re}\operatorname{Tr}
P_{\mu\nu}(x)\right],
\qquad
P_{\mu\nu}(x)=U_\mu(x)U_\nu(x+\hat\mu)U_\mu^\dagger(x+\hat\nu)U_\nu^\dagger(x),
$$

其中 $N_c=3$，$g_0$ 是裸耦合，模拟常用 $\beta=2N_c/g_0^2=6/g_0^2$ 参数化。配分函数与算符期望值为

$$
Z=\int\prod_{x,\mu}dU_\mu(x)\,e^{-S_W[U]},\qquad
\langle\mathcal O\rangle
=\frac{1}{Z}\int\prod_{x,\mu}dU_\mu(x)\,e^{-S_W[U]}\mathcal O[U].
$$

格点链接与连续规范场的关系在树级为

$$
U_\mu(x)=\exp\!\left[i a g_0 A_\mu(x+a\hat\mu/2)+\mathcal O(a^2)\right],
$$

从而

$$
A_\mu^{\mathrm{code}}\sim a A_\mu^{\mathrm{cont}},\qquad
F_{\mu\nu}^{\mathrm{code}}\sim a^2 F_{\mu\nu}^{\mathrm{cont}},
\qquad
(gF)_{\mu\nu}^{\mathrm{cont}}=\kappa_F(a,t_f)F_{\mu\nu}^{\mathrm{code}}
$$

（$\kappa_F$ 的物理含义与归一化门见 3.6 与 6.5 节）[1,5]。除特别说明外，本文使用 $c=\hbar=1$ 的自然单位，另在涉及格距换算时显式保留 $\hbar c$ 的 GeV·fm 常数。

### 1.2 目标物理量：光锥胶子 TMD-PDF

取一个光锥矢量 $n^\mu$（$n^2=0$）、$P^+=P\cdot n$，横向指标 $i=x,y$。先回忆共线（对 $b_\perp$ 积分后）的胶子分布定义 [1]：

$$
x\,g(x,\mu)=\frac{1}{2\pi P^+}\int d\xi^-\,e^{-ixP^+\xi^-}
\left\langle P\left|F^{+i,a}(\xi^-)W^{ab}(\xi^-,0)F^{+i,b}(0)\right|P\right\rangle_\mu ,
$$

$$
x\,\Delta g(x,\mu)=\frac{i}{2\pi P^+}\int d\xi^-\,e^{-ixP^+\xi^-}
\left\langle P,S_L\left|F^{+i,a}(\xi^-)W^{ab}(\xi^-,0)
\widetilde F^{+i,b}(0)\right|P,S_L\right\rangle_\mu ,
$$

其中 $W^{ab}$ 是沿负光锥方向的伴随 Wilson 线，$\widetilde F^{\mu\nu}=\frac12\epsilon^{\mu\nu\rho\sigma}F_{\rho\sigma}$。这里把 $x$ 与 $2P^+$、整体 $i$ 因子写进定义；不同文献可能差一个整体常数，不改变 $(T-S)$ 的相对张量结构，但必须在数据链中固定同一约定。

为了得到 TMD，需要把两条场强插入从同一光锥点分离到横向坐标 $b_\perp$，并把 Wilson 线推广为连接 $(\xi^-,b_\perp)$ 与 $(0,0)$ 的 staple 型规范链。于是坐标空间胶子 TMD 关联函数可以抽象写成

$$
\Phi_{g}^{[\Gamma]}(x,b_\perp;\mu,\zeta)
=\int\frac{d\xi^-}{2\pi P^+}e^{-ixP^+\xi^-}
\left\langle P\left|F_{a}^{\mu\nu}(\xi^-,b_\perp)\,
\mathcal W^{ab}_{\mathrm{staple}}(\xi^-,b_\perp;0,0)\,
F_{b}^{\rho\sigma}(0)\right|P\right\rangle_{\Gamma,\mu,\zeta},
$$

其中 $\Gamma$ 表示非极化/螺旋度等投影，$\zeta$ 是快度标尺；对 $b_\perp$ 作二维 Fourier 变换得到横向动量空间 $k_\perp$ 分布，而对 $b_\perp$ 积分（或取 $b_\perp\to0$ 的共线极限）回到共线 PDF。当前 PyQCD 明确支持非极化与螺旋度两个通道，未覆盖线性极化等完整 TMD 张量基；`T_U-S_U` 不是完整张量混合矩阵的替代 [1,2]。

### 1.3 为什么需要“准 TMD + 匹配”而不是直接光锥

格点上直接可实现的是**空间类**分离 $(z,b_\perp)$：$z$ 沿空间 $z$ 方向，$b_\perp$ 在横向平面，Wilson 线是空间类 staple。它与光锥定义之间由大动量有效理论（LaMET）或 pseudo-ITD 因子化联系。令 $h_g^{\mathrm{flow}}(z,b_\perp;P_z,t_f,\ell)$ 是格点矩阵元，则完整链是

$$
\begin{aligned}
\text{bare GF correlator}
&\xrightarrow{\;C_3/C_2,\ \text{fit}\;}
c_0(z,b_\perp;P_z,t_f)\\
&\xrightarrow{\;Z_{ij},\,\kappa_F\;}
h_R(z,b_\perp;P_z;\mu,\zeta)\\
&\xrightarrow{\;\text{Fourier/CS/soft}\;}
\widetilde g^{\,[\Gamma]}(x,b_\perp;P_z,\mu,\zeta_z)\\
&\xrightarrow{\;\text{LaMET/pseudo-ITD}\;}
f_{g/N}^{[\Gamma]}(x,b_\perp;\mu,\zeta)\\
&\xrightarrow{\;a,P_z,m_\pi,L\to\cdots\;}
f_{g/N}^{\mathrm{cont}}.
\end{aligned}
$$

直线 OPE（$b_\perp=0$）只是这条链在共线方向的子情形或原型：它不能替代非零 $b_\perp$ 的 TMD；同样，流化只解决 UV 平滑和短距 scheme 问题，不替代 soft/rapidity、微扰匹配或连续极限 [2,6,7]。

### 1.4 复杂逻辑的思维导图

```mermaid
mindmap
  root((三级层次与接口边界))
    格点有限流裸量
      U链接与核子外态
      Wilson flow V_tau
      Clover与对偶F
      staple与颜色闭合
      full channel 2x4x6
      C2 nopol与pol35
      C3 真空扣除
      ratio与JK
      plateau与c0
    流方案准量符
      辅助场h_v
      c_par与c_perp
      delta_m与line因子
      Z_U与Z_H
      z0 spin2与NaN策略
      kappa_F归一
      短距OPE与Z_MS
      Z_R与h_B
      hybrid拼接与尾
      Z_E与SDR
    光锥TMD PDF
      Fourier cos与sin
      CS核K
      soft与rapidity
      g0到g3匹配
      plus处方与Si截断
      singlet混合
      OPE矩与RGR
      连续极限与误差
    状态边界
      实现存在
      测试通过
      方案闭合
      真实数据验证
      当前生产diagnostic_only
```

### 1.5 PyQCD 当前链的验收门

PyQCD 将全链分为六个阶段并定义最小进入条件 [2,4]：

| 阶段 | 输入 → 输出 | 进入下一阶段的最低门 | 当前状态（既有真实运行报告） |
|---|---|---|---|
| 1. 流化 | 裸 $U$ → $V_{t_f}$、流能量 | 形状、幺正性、步长稳定、流定义一致 | 已验证输入/缓存与流化链 |
| 2. 算符 | $V_{t_f}$ → Clover/对偶、$O$ | 端点、路径、Lorentz 指派、颜色闭合 | full-channel/2D 链表与几何契约 |
| 3. 外态/断连 | $C_2,O,C_2O$ → 真空扣除 ratio、$c_0$ | 共享组态索引、多 $t_{\mathrm{sep}}$、平台/协方差 | 12 组态诊断 run；平台/窗口风险 |
| 4. 重整化 | $c_0$/$h_B$、soft → $Z_R$、$h_R$、端点/局域短距 | 同流时/表示/几何方案明确；$\kappa_F$/C0 口径 | 端点/短距/混合模块齐套，但 soft、$\kappa_F$、完整 $Z_R$ 真实接线未闭合 |
| 5. 提取/匹配 | $h_R$ → cos/sin quasi、CS、matched PDF | 两个 $P_z$、Fourier 偶奇、$\alpha_s\to0$ 单位核 | Fourier/CS/匹配核原型；真实 run 未施加完整光锥匹配 |
| 6. 连续极限 | 多 $a,P_z,t_f,\ell$ → 外推与误差带 | 协方差/系统窗/有限体积/拟合稳定 | 单格距、单系综，无连续极限 |

根据既有生产汇总，**soft/rapidity 未测量、微扰光锥匹配未施加、只有单一格距且无连续极限**，因此结果保持 `diagnostic_only` 与 `physical_acceptance=false` [8,9]。下面推导每一步的公式与成立条件，并在每节末尾指出实现与缺口。

---

## 2. 梯度流规范场

### 2.1 连续流方程与自由场阻尼

Euclidean 场强与协变导数为

$$
G_{\mu\nu}=\partial_\mu B_\nu-\partial_\nu B_\mu+[B_\mu,B_\nu],
\qquad
D_\mu=\partial_\mu+[B_\mu,\ \cdot\ ].
$$

Wilson flow（梯度流）定义为沿 Yang–Mills 作用量负梯度的扩散方程 [10–12]：

$$
\partial_{t_f}B_\mu(t_f,x)=D_\nu G_{\nu\mu}(t_f,x),
\qquad B_\mu(0,x)=A_\mu(x),
$$

其中 $t_f$ 是有质量量纲 $[t_f]=-2$ 的流时间。该方程在规范变换 $B_\mu\to\Omega B_\mu\Omega^\dagger+\Omega\partial_\mu\Omega^\dagger$ 下协变；$B_\mu(t_f,x)$ 是裸场在尺度 $t_f$ 处的规范协变平滑版本。

#### 2.1.1 自由场极限的推导

忽略非阿贝尔项，令

$$
B_\mu(t_f,x)=\int\frac{d^4k}{(2\pi)^4}\,e^{ik\cdot x}\,
B_\mu(t_f,k),
$$

则 $\partial_{t_f}B_\mu=-k^2 B_\mu$（利用 $D_\nu G_{\nu\mu}\to\partial_\nu(\partial_\nu B_\mu-\partial_\mu B_\nu)$ 且 $\partial_\nu B_\nu=0$），解得

$$
B_\mu(t_f,k)=e^{-t_f k^2}A_\mu(k).
$$

因此每个流化规范场携带高斯阻尼 $e^{-t_f k^2}$；一个含两端场强的双局域算符携带 $e^{-2t_f k^2}$。把高斯因子写成实空间热核宽度可得平滑半径

$$
r_{\mathrm{flow}}=\sqrt{8t_f}=a\sqrt{8\hat\tau},
\qquad \hat\tau\equiv \frac{t_f}{a^2}.
$$

一端的场强在流时间 $t_f$ 内的平滑半径为 $\sqrt{8t_f}$；因此后文的流窗要求 $r_{\mathrm{flow}}\ll |z|,|b_\perp|$ 并非经验选择，而是自由场阻尼的尺度分离条件。注意：这里流动的是四维所有方向；若只在三维空间方向做 flow，四维阻尼变为 $e^{-t_f\mathbf k^2}$（时间方向不阻尼），其 UV 结构、端点匹配系数和 finite flow 性质必须重新计算，不能套用四维结果 [1,13]。

### 2.2 格点 Wilson flow：从 Wilson 作用量到 6-staple 投影

#### 2.2.1 Wilson 作用量的链接导数

对 $S_W[U]=\frac{2N_c}{g_0^2}\sum_{x,\mu<\nu}[1-\frac1{N_c}\operatorname{Re}\operatorname{Tr}P_{\mu\nu}(x)]$ 关于链接 $U_\mu(x)$ 变分。包含 $U_\mu(x)$ 的 plaquette 有两类：以 $x$ 为起点的 $P_{\mu\nu}(x)$，以及以 $x-\hat\nu$ 为起点的 $P_{\mu\nu}(x-\hat\nu)$（其中 $U_\mu(x)$ 出现在中间/末尾）。把两类 plaquette 连同 $\mu\leftrightarrow\nu$、正反方向合并，得到 6 个 staple 的和：

$$
\Omega_\mu(x)=
\sum_{\nu\ne\mu}\left[
U_\nu(x)U_\mu(x+\hat\nu)U_\nu^\dagger(x+\hat\mu)
+U_\nu^\dagger(x-\hat\nu)U_\mu(x-\hat\nu)U_\nu(x-\hat\nu+\hat\mu)
\right].
$$

前一项是正向 staple（从 $x$ 经 $+\nu,\;+\mu,\;-\nu$），后一项是负向 staple（从 $x$ 经 $-\nu,\;+\mu,\;+\nu$）。对 $U_\mu(x)$ 做群上的左变分可得到

$$
\frac{\partial S_W}{\partial U_\mu(x)}U_\mu^\dagger(x)\ \propto\
\Omega_\mu(x)U_\mu^\dagger(x)-\text{h.c.}
$$

（这里略去与 $2N_c/g_0^2$ 相关的整体归一，物理流的阶梯生成元由投影后的 $Z_\mu$ 定义）。把 $X_\mu=\Omega_\mu U_\mu^\dagger$ 投影到无迹反厄米部分：

$$
P_{\mathrm{ah}}[M]=\frac{M-M^\dagger}{2}
-\frac{\operatorname{Tr}(M-M^\dagger)}{2N_c}\mathbf 1,
\qquad
Z_\mu[V](x)=P_{\mathrm{ah}}\!\left[\Omega_\mu(x)V_\mu^\dagger(x)\right].
$$

于是流方程写成

$$
\dot V_\mu(x)=Z_\mu[V](x)\,V_\mu(x),
\qquad V_\mu(0,x)=U_\mu(x).
$$

**为什么取这个投影**：$Z_\mu$ 是 $\mathfrak{su}(N_c)$ 代数元，满足 $Z_\mu^\dagger=-Z_\mu$、$\operatorname{Tr}Z_\mu=0$；对任意实数步长 $\epsilon$，指数 $e^{\epsilon Z_\mu}$ 满足

$$
(e^{\epsilon Z_\mu})^\dagger e^{\epsilon Z_\mu}
=e^{-\epsilon Z_\mu}e^{\epsilon Z_\mu}=\mathbf 1,
\qquad
\det(e^{\epsilon Z_\mu})=e^{\operatorname{Tr}(\epsilon Z_\mu)}=1,
$$

故更新 $V_\mu\mapsto e^{\epsilon Z_\mu}V_\mu$ 保持在 $SU(N_c)$ 流形内。若不做投影，Wilson 导数会包含单位阵迹和反厄米共轭部分，导致链接矩阵离开 $SU(N_c)$。

#### 2.2.2 格点步骤与三阶 RK3

取单步 $\epsilon$，Lüscher 的三阶 Runge–Kutta（RK3）格式为 [10–12]：

$$
\begin{aligned}
W_0&=V_{t_f},\\
W_1&=\exp\!\left(\frac{\epsilon}{4}Z(W_0)\right)W_0,\\
W_2&=\exp\!\left(\frac{8\epsilon}{9}Z(W_1)-\frac{17\epsilon}{36}Z(W_0)\right)W_1,\\
V_{t_f+\epsilon}&=\exp\!\left(\frac{3\epsilon}{4}Z(W_2)
-\frac{8\epsilon}{9}Z(W_1)+\frac{17\epsilon}{36}Z(W_0)\right)W_2.
\end{aligned}
$$

代码实现中 `su3_exp` 对小范数矩阵使用 Taylor 级数、对大范数使用 scaling-and-squaring，并在最后按行列式归一，保证数值演化不会因浮点舍入离开 $SU(3)$；`wilson_flow` 对给定 $\hat\tau$ 使用固定步数 `ceil(tau/eps)`（实际步长 $\hat\tau/n_{\mathrm{step}}$），默认 $\epsilon=0.01$，建议 $\epsilon\lesssim 0.05$ [10]。在固定流时间的生产请求中，每个 $\hat\tau$ 都应从同一原始组态独立流化；不能用一个流时间的 $V_{t_f}$ 作为另一个流时间的初值（否则两个流时间不独立且缓存身份错误）[6]。

### 2.3 流能量、$t_0$ 尺度与数值校验

#### 2.3.1 流能量密度

采用 Hermitian 生成元归一 $\operatorname{Tr}(T^aT^b)=\delta^{ab}/2$，连续流能量密度为

$$
E(t_f,x)=\frac14 G_{\mu\nu}^aG_{\mu\nu}^a
=\sum_{\mu<\nu}\operatorname{Re}\operatorname{Tr}\!\left[F_{\mu\nu}(t_f,x)F_{\mu\nu}(t_f,x)\right].
$$

格点上用四叶 Clover 场强 $F_{\mu\nu}$（见 3.1 节）近似 $G_{\mu\nu}$，并在逐格点去迹后再求 $\operatorname{Re}\operatorname{Tr}(F_{\mu\nu}^2)$；代码的 `flow_action_density` 就是这个定义。它与 `wilson_action_density` 的 plaquette 平均

$$
s_W(x)=\frac16\sum_{\mu<\nu}\left[1-\frac{1}{N_c}\operatorname{Re}\operatorname{Tr}P_{\mu\nu}(x)\right]
$$

是两个不同的离散观测量：$s_W$ 直接来自 Wilson 作用量，`flow_action_density` 用 Clover 的 $G^2$ 近似连续流能量。判断流是否“下降”时应使用对应定义的观测量，不要混用；在粗糙随机场上，Clover 能量在很小流时间可能出现非单调，这是有限格距离散效应，不是 flow 方程错误 [10]。

#### 2.3.2 尺度 $t_0$

标准 $t_0$ 由

$$
t_0^2\left\langle E(t_0)\right\rangle=0.3
$$

定义（文献常用目标值 $0.3$）[10–12]。代码 `scale_setting_t0` 在探针区间 $\tau_{\min}\ldots\tau_{\max}$ 上对每个探针从同一初态 $U$ 独立流化，计算 $f(\tau)=\tau^2\langle E(\tau)\rangle$，找到 $f(\tau)$ 跨过目标值的相邻区间后，在 $(f,\tau)$ 上线性反插值得到 $\tau_0$；如果区间未跨过目标，最多把上界 ×4 扩大三次。注意该代码每次 probe 都从 $U$ 重新演化，而不是接到前一个探针继续流化；这在实现上是慢但独立的检查 [7,10]。

#### 2.3.3 最低数值校验

1. **群性质**：每个 $V_{t_f}$ 满足 $V^\dagger V\approx\mathbf 1$、$\det V\approx1$；可抽样检查首链接或全场的最大偏差。
2. **步长收敛**：同一 $\hat\tau$ 用小步长 $\epsilon$ 与更小 $\epsilon/2$（或不同步数）比较流场/算符；RK3 应在小步长下稳定收敛。
3. **流定义**：使用声明的流能量定义检查下降或 $t^2E$ 的单调性；不要把 `wilson_action_density` 与 `flow_action_density` 混作同一个单调性断言。
4. **输入校验**：链接形状、dtype、后端、$\hat\tau\ge0$、$\epsilon>0$；非法值应显式拒绝而不是静默继续。

### 2.4 流时间单位、流窗与共同窗

#### 2.4.1 单位换算

格点接口的 $\hat\tau=t_f/a^2$ 是无量纲数；所有微扰对数里的 $t_f$ 必须用 GeV$^{-2}$，$z$ 必须用 GeV$^{-1}$ 或 fm。若 $a_{\mathrm{fm}}$ 为 fm 单位格距，则

$$
t_f^{\mathrm{GeV^{-2}}}=\hat\tau\,(a_{\mathrm{fm}}\cdot \mathrm{GEV\_FM})^2,
\qquad
\mathrm{GEV\_FM}\equiv 5.067730716\ {\mathrm{GeV^{-1}\,fm^{-1}}},
$$

$$
z_{\mathrm{GeV^{-1}}}=n_z\,a_{\mathrm{fm}}\cdot \mathrm{GEV\_FM},
\qquad n_z\equiv z/a,
\qquad
z_{\mathrm{fm}}=n_z\,a_{\mathrm{fm}}.
$$

代码中并存三套常数：`GEV_FM=5.067730716`（流量端点/两圈模块）、`HBARC_GEV_FM=0.1973269804`（胶子匹配模块）与历史 `fm_to_GeV=0.197`（部分旧分析模块）；它们数值差约 $0.166\%$。同一公式中必须使用对应模块的常数，不能把不同模块的换算混进同一个 $L_\tau$、$L_z$ 或 $\zeta$；报告应注明所用的 $\hbar c$ 约定 [14,15]。

#### 2.4.2 流窗

由于流化场在半径 $\sqrt{8t_f}$ 内被平滑，要求算符两端的物理分离明显大于平滑半径：

$$
\sqrt{8t_f}<|z|,
\qquad
\sqrt{8t_f}<|b_\perp|,
$$

同时在短距离展开有效区内还应有

$$
\frac{a^2}{t_f}\ll1,
\qquad
t_f P_z^2\ll1,
\qquad
t_f\Lambda_{\mathrm{QCD}}^2\ll1,
\qquad
P_z^2\gg M_N^2 .
$$

代码的 `flow_scale_mask(z/a,tau,radius_factor)` 实现硬窗

$$
\mathrm{mask}(z)=\bigl(z>0\bigr)\land
\left(\sqrt{8\hat\tau}<r_f\,z/a\right),
$$

可用 `include_local` 单独决定是否保留 $z=0$ 局域点；$z=0$ 不能仅因被 mask 包含就被当作满足非局域流窗，它只能作为单独的局域转换输入 [4,16]。

#### 2.4.3 共同窗与几何示例

在 $b\in[0,4]$、$z\in[0,12]$ 的网格上，三个流时间的半径 $r_{\mathrm{flow}}/a=\sqrt{8\hat\tau}$ 分别为：

| $\hat\tau$ | $r_{\mathrm{flow}}/a=\sqrt{8\hat\tau}$ | 满足 $\sqrt{8\hat\tau}<z,b$ 的格点（$b\le4$） |
|---:|---:|---|
| 1 | 2.828 | $b=3,4$（$z\ge3$） |
| 2 | 4.000 | 0 个（$b\le4$ 无 $>4$ 的 $b$） |
| 3 | 4.899 | 0 个 |

因此在该网格上只有 $\hat\tau=1$ 存在非零流窗格点，无法做跨流时外推；把 $b$ 扩到 6 后，$\hat\tau=1$ 的窗内集合为 $b=3..6,z=3..12$（40 点），$\hat\tau=2,3$ 为 $b=5,6,z=5..12$（各 16 点），三者共同窗交集为 $z\ge5,b=5,6$ 的 16 点。跨流时比较只能在这个交集内做，且必须同时报告靠近流半径的边界子集 $(z,b)\in\{(5,5),(5,6),(6,5),(6,6)\}$；窗内无点时结论必须写“不可判定”，不能落入“一致/显著”的默认分支 [4,17]。这些数字是 PyQCD 历史诊断 run 的几何示例，不是普适参数；它们清楚说明了流窗如何把可用 $(z,b)$ 集合与流时间绑定。

---

### 2.5 算法形式：Wilson flow 轨迹（BiCGSTAB 式逐步伪代码）

**本算法变量说明**：

- 输入参数：$U$ 为裸链接场；$\hat\tau$ 为目标无量纲流时间；$\epsilon$ 为最大步长；$n_{\rm step}$ 为可选显式步数。
- 流场与步长：$V$ 为当前流化链接场，初始 $V=U$；$k$ 为当前流步序号（从 0 计数）；$n$ 为总步数；$\Delta=\hat\tau/n$ 为实际单步流时间。
- 流生成元：$\Omega(W)$ 为 6-staple 和；$P_{\rm ah}$ 为无迹反厄米投影；$Z_0,Z_1,Z_2$ 是 RK3 三个阶段的生成元；$W_0,W_1,W_2$ 是中间链接场；$s_3(A)=\operatorname{proj}_{SU(3)}(e^A)$ 为保持行列式为 1 的 $SU(3)$ 指数。
- 观测量与状态：$F_{\mu\nu}$ 为 Clover 场强；$E_k=\sum_{\mu<\nu}\operatorname{Re}\operatorname{Tr}(F_{\mu\nu}^2)$ 是第 $k$ 步流能量；$\lVert V^\dagger V-\mathbf1\rVert_\infty$ 为链接幺正性偏差；输出 $V$、步数/步长、流历史与状态。

**算法 2.1（单组态 Wilson flow 到指定流时间）**

输入：初始链接 $U$、目标无量纲流时间 $\hat\tau\ge0$、最大步长 $\epsilon>0$、可选显式步数 $n_{\mathrm{step}}$；输出：$V_{\hat\tau}$ 与可选流历史。约定：$\Omega(V)$ 为 6-staple 和，$P_{\mathrm{ah}}$ 为无迹反厄米投影，$s_3(A)=\operatorname{proj}_{SU(3)}(e^A)$ 为经行列式归一的 $SU(3)$ 指数。

1. 检查 $U$ 的形状与群性质；若 $\hat\tau=0$，令 $V\leftarrow U$ 并返回。
2. 若 $n_{\mathrm{step}}$ 未给出，取 $n=\lceil\hat\tau/\epsilon\rceil$；否则取 $n=n_{\mathrm{step}}$，检查 $n\ge1$ 与 $\hat\tau/n\le\epsilon$。
3. 令 $\Delta\leftarrow\hat\tau/n$，$V\leftarrow U$，$k\leftarrow0$。
4. 当 $k<n$ 时执行：
    1. 令 $k\leftarrow k+1$，$W_0\leftarrow V$，$Z_0\leftarrow P_{\mathrm{ah}}[\Omega(W_0)W_0^\dagger]$。
    2. 令 $W_1\leftarrow s_3(\Delta Z_0/4)W_0$，$Z_1\leftarrow P_{\mathrm{ah}}[\Omega(W_1)W_1^\dagger]$。
    3. 令 $W_2\leftarrow s_3(8\Delta Z_1/9-17\Delta Z_0/36)W_1$，$Z_2\leftarrow P_{\mathrm{ah}}[\Omega(W_2)W_2^\dagger]$。
    4. 令 $V\leftarrow s_3(3\Delta Z_2/4-8\Delta Z_1/9+17\Delta Z_0/36)W_2$。
    5. 若需要流历史：计算 Clover $F_{\mu\nu}$ 与 $E_k=\sum_{\mu<\nu}\operatorname{Re}\operatorname{Tr}(F_{\mu\nu}^2)$，并检查 $\lVert V^\dagger V-\mathbf1\rVert_\infty$；若违反门限则记录失败状态。
    6. 若 $k=n$，退出循环；否则回到第 4 步。
5. 返回 $V$、步数/步长、流历史与状态。

这个流程对应 `wilson_flow` 的固定步长 RK3；若在优化/GPU 路径中复用 `V_tau`，必须保证同一 $\hat\tau$ 内复用而不同 $\hat\tau$ 独立流化 [6,10]。

---

## 3. 格点胶子算符：场强、对偶、Wilson 线与欧氏/闵氏映射

### 3.1 Clover 场强与其离散误差

#### 3.1.1 四叶 Clover 的显式构造

以格点 $x$ 为中心，取四个相邻顶点的同 $(\mu,\nu)$ 取向 plaquette：

$$
\begin{aligned}
P_1(x)&=U_\mu(x)U_\nu(x+\hat\mu)U_\mu^\dagger(x+\hat\nu)U_\nu^\dagger(x),\\
P_2(x)&=U_\nu(x)U_\mu^\dagger(x-\hat\mu+\hat\nu)U_\nu^\dagger(x-\hat\mu)U_\mu(x-\hat\mu),\\
P_3(x)&=U_\mu^\dagger(x-\hat\mu)U_\nu^\dagger(x-\hat\mu-\hat\nu)U_\mu(x-\hat\mu-\hat\nu)U_\nu(x-\hat\nu),\\
P_4(x)&=U_\nu^\dagger(x-\hat\nu)U_\mu(x-\hat\nu)U_\nu(x+\hat\mu-\hat\nu)U_\mu^\dagger(x),
\end{aligned}
$$

它们分别对应以 $x$ 周围四个顶点为起点的四个等面积小方格（具体矩阵顺序可按循环轮换改变，取迹/反厄米组合结果相同）。定义

$$
F_{\mu\nu}^{\mathrm{clov}}(x)
=-\frac{i}{8}\sum_{q=1}^4\left(P_q(x)-P_q^\dagger(x)\right).
$$

**为什么是 $-i/8$ 与四叶对称**：

1. 在树级，单个 Wilson plaquette 的 Baker–Campbell–Hausdorff 展开给出
   $$
   P_{\mu\nu}(x)=\exp\!\left(i a^2 g F_{\mu\nu}(x)
   +\frac{i a^3 g}{2}\left[\cdots\right]+\mathcal O(a^4)\right),
   $$
   其中 $a^2$ 项是场强，$a^3$ 项包含协变导数/对易项；四叶在 $\pm\mu,\pm\nu$ 方向对称求和后，奇次幂项（尤其 $\mathcal O(a^3)$ 项）成对抵消，留下
   $$
   \frac{1}{4}\sum_{q=1}^4 P_q(x)
   =\mathbf 1+i a^2 g F_{\mu\nu}(x)+\mathcal O(a^4).
   $$
   又 $P_q^\dagger$ 的展开为 $\mathbf 1-i a^2 g F_{\mu\nu}+\mathcal O(a^4)$，故
   $$
   -\frac{i}{8}\sum_{q=1}^4(P_q-P_q^\dagger)
   =-\frac{i}{8}\cdot 4\cdot\left(2i a^2 g F_{\mu\nu}
   +\mathcal O(a^4)\right)
   =a^2 g F_{\mu\nu}+\mathcal O(a^4).
   $$
   精确系数：每项 $P_q-P_q^\dagger=2i a^2 g F_{\mu\nu}+\mathcal O(a^4)$，四片求和为 $8i a^2gF$，乘 $-i/8$ 得 $a^2gF_{\mu\nu}$。所以
   $$
   F_{\mu\nu}^{\mathrm{clov}}(x)=a^2 g F_{\mu\nu}^{\mathrm{cont}}(x)+\mathcal O(a^4).
   $$
   这与代码中 Clover 场强是无量纲格点对象、连续 $gF$ 需乘 $\kappa_F$ 的说明一致 [1,5,18]。

2. **Hermiticity**：$P_q-P_q^\dagger$ 是反厄米矩阵；乘以 $-i$ 后得到厄米矩阵，因此 $F_{\mu\nu}^{\mathrm{clov\dagger}}=F_{\mu\nu}^{\mathrm{clov}}$；交换 $\mu\leftrightarrow\nu$ 会使 plaquette 取逆/共轭，组合后满足 $F_{\nu\mu}=-F_{\mu\nu}$。代码在 `mu>nu` 请求时直接按反对称性取负，避免重复计算 [18]。
3. **无迹投影**：在 TMD 双局域中，代码逐点执行
   $$
   F_{\mu\nu}^{\mathrm{TL}}(x)=F_{\mu\nu}(x)-\frac{1}{N_c}\operatorname{Tr}F_{\mu\nu}(x)\,\mathbf 1 .
   $$
   若给场强加上任意逐点单位阵分量 $c(x)\mathbf 1$，由于闭合颜色圈里 $\operatorname{Tr}(W\mathbf 1 W^\dagger)=\operatorname{Tr}\mathbf 1$ 的贡献与两端场强解耦，加入常数项只改变可吸收的整体归一；显式去迹使颜色张量只含 $\mathfrak{su}(N_c)$ 连接场部分，并与代码约定的“无迹 Clover”一致 [18,19]。注意 legacy 直线 OPE 的 `plaquette_clover` 未去迹，而 TMD 层显式去迹；两者不能混作同一归一 [18]。

### 3.2 对偶场强与 Euclidean 分量表

#### 3.2.1 定义与符号

取 Euclidean 坐标顺序 $(x,y,z,t)=(0,1,2,3)$，Levi-Civita 约定 $\epsilon^{xyzt}=+1$（即 $\epsilon_{0123}=+1$ 的 Euclidean 张量；下标用同一符号约定）。对偶张量定义为

$$
\widetilde F_{\mu\nu}=\frac12\epsilon_{\mu\nu\rho\sigma}F_{\rho\sigma}.
$$

利用 $F_{\rho\sigma}=-F_{\sigma\rho}$，在 4D 中每个对偶分量把两个指标映射到另外两个方向。对 TMD 三个基础 pair $(tx),(ty),(xy)$，由 $\epsilon^{xyzt}=+1$ 逐项计算得

$$
\widetilde F_{tx}=-F_{yz},
\qquad
\widetilde F_{ty}=-F_{zx},
\qquad
\widetilde F_{xy}=F_{zt}.
$$

例如 $\widetilde F_{tx}=\frac12(\epsilon_{txyz}F_{yz}+\epsilon_{txzy}F_{zy})$：$(t,x,y,z)=(3,0,1,2)$ 相对 $(x,y,z,t)$ 的排列 [3,0,1,2] 逆序数为 3，故 $\epsilon_{txyz}=-1$；第二项符号相反且 $F_{zy}=-F_{yz}$，于是总和为 $-F_{yz}$。其余两式同理。代码用 $\frac12\epsilon$ 查表实现 `compute_dual_field_strength`，并要求反对称键自动补负号，就是为了避免手写符号错误 [1,18]。

\(\widetilde F^E_{\mu\nu}\) 的完整独立分量可由上述三式与反对称性得到；在 `x,y,z,t` 标签下：

| 独立分量 | 值 | 独立分量 | 值 |
|---|---|---|---|
| $\widetilde F_{tx}$ | $-F_{yz}$ | $\widetilde F_{ty}$ | $-F_{zx}$ |
| $\widetilde F_{xy}$ | $F_{zt}$ | $\widetilde F_{tz}$ | $+F_{yz}$ |
| $\widetilde F_{yt}$ | $+F_{zx}$ | $\widetilde F_{yx}$ | $-F_{zt}$ |

（其余由 $\widetilde F_{\nu\mu}=-\widetilde F_{\mu\nu}$ 得到。）这张表也直接说明了螺旋度通道中为什么 dual 会把一个端点从 $F_{\perp\perp}$ 类型变成 $F_{\parallel\perp}$ 类型：例如 $x$ 方向的 $F_{tx}$ dual 成 $-F_{yz}$，出现 $z$ 指标。

### 3.3 Staple Wilson 线与路径几何

#### 3.3.1 路径定义与规范协变性

基础表示 staple 从起点 $x$ 沿下列三段路径连到终点 $y=x+z\hat z+b_\perp\hat b$：

$$
x\;\xrightarrow{\;-L\hat z\;}\;x-L\hat z
\;\xrightarrow{\;+b_\perp\hat b\;}\;x-L\hat z+b_\perp\hat b
\;\xrightarrow{\;+(L+z)\hat z\;}\;x+z\hat z+b_\perp\hat b=y,
$$

其中 $L\ge0$ 是独立于 $z$ 的 staple 臂长（若未显式扫描，低层接口常默认 $L=|z|$ 或 `max(|z_list|)`，这只是一个具体离散几何，不代表已做 $L\to\infty$ 平台外推）。沿正方向走 $U_\mu$，沿反方向走 $U_\mu^\dagger$，路径有序乘积记为

$$
W_{\mathrm{st}}(x,y;L)=\mathcal P\prod_{\ell\in\text{path}}U_\ell^{\pm1},
\qquad
W_{\mathrm{st}}^\dagger(x,y;L)=W_{\mathrm{st}}(y,x;L).
$$

在规范变换 $U_\mu(x)\to\Omega(x)U_\mu(x)\Omega^\dagger(x+\hat\mu)$ 下，每一段链接按端点协变变换，乘积给出

$$
W_{\mathrm{st}}(x,y;L)\longrightarrow \Omega(x)\,W_{\mathrm{st}}(x,y;L)\,\Omega^\dagger(y).
$$

因此若两个场强分别位于 $x$ 和 $y$，颜色闭合

$$
\operatorname{Tr}\!\left[F_{\mu\nu}^{\mathrm{TL}}(y)\,
W_{\mathrm{st}}(x,y;L)\,
F_{\rho\sigma}^{\mathrm{TL}}(x)\,
W_{\mathrm{st}}^\dagger(x,y;L)\right]
$$

在规范变换下为

$$
\operatorname{Tr}\!\left[\Omega(y)F(y)\Omega^\dagger(y)\,
\Omega(x)W\Omega^\dagger(y)\cdots\right]
\Rightarrow\ \operatorname{Tr}\!\left[F(y)WF(x)W^\dagger\right].
$$

具体代码闭合次序为

$$
M_{\mu\nu;\rho\sigma}(x)
=\kappa_{\mathrm{color}}\operatorname{Tr}\!\left[
F_{\rho\sigma}(x)\,W_{\mathrm{st}}(x,y;L)\,
F_{\mu\nu}(y)\,W_{\mathrm{st}}^\dagger(x,y;L)\right],
$$

其中 $F_{\mu\nu}$ 在终点 $y$，$F_{\rho\sigma}$ 在起点 $x$；对对角分量 $(\mu\nu)=(\rho\sigma)$ 就是 $F(x)WF(y)W^\dagger$ 的循环等价形式。必须先分别乘 `F_nu W` 与 `F_mu W†` 再取 `ab,ba` 迹，不能先形成 $W^\dagger W=\mathbf 1$，否则会把被 Wilson 线分隔的两个非相邻端点错误抵消成局域算符 [19]。

**共线极限**：$b_\perp=0$ 时 staple 退化为沿 $z$ 的直线加返回段；若 $L=0$ 则仅剩从 $x$ 到 $y=x+z\hat z$ 的直线（具体窗口/返回段长度按代码约定清除）。$b_\perp\to0$ 的结果应与直线 OPE 基准一致，这是几何验证门之一；$z\to0$ 则退化为局域算符，但非局域端点公式在 $z=0$ 失效（见 6.4 节）。颜色归一 `color_normalization` 取基础迹 $1$ 或伴随归一 $2$；后者对应 $\operatorname{Tr}_{\mathrm{fund}}$ 与伴随分量 $\frac12$ 归一的换算，必须在 metadata 中注明 [19]。

#### 3.3.2 二维横向 staircase

当横向位移有两个分量 $(b_x,b_y)$ 时，若纵向方向为 $z\_dir$、另外两个空间方向为 $x\_dir,y\_dir$，代码支持两种显式路径顺序：

$$
\texttt{transverse\_order}=(0,1):\quad
-L\hat z\to b_x\hat x\to b_y\hat y\to (L+z)\hat z,
$$

$$
\texttt{transverse\_order}=(1,0):\quad
-L\hat z\to b_y\hat y\to b_x\hat x\to (L+z)\hat z.
$$

终点相同，但 $U_x$ 与 $U_y$ 不对易，有限格距下两条路径乘积不同，属于不同的离散算符；`transverse_order` 必须进入缓存/ratio 元数据，不能把两种 staircase 合并。PyQCD 的二维 diagnostic run 中，在某些 $b_y=1$ 格点上两种顺序的相对 L2 差约 $1.8\%$–$2.0\%$，而 $b_y=0$ 时逐元素一致（因为只有一条非零横向段）[6,19,20]。这说明二维数据在连续极限前必须把路径顺序当作离散系统误差，而不是数值噪声。

### 3.4 双局域矩阵元和 full-channel schema

#### 3.4.1 六个分量

对给定纵向方向 $z\_dir$，令 $i=(z\_dir+1)\bmod 3$、$j=(z\_dir+2)\bmod 3$（代码循环顺序；$z\_dir=2$ 时 $i=0=x,j=1=y$），三个基础 pair 为 $(t,i)$、$(t,j)$、$(i,j)$。定义

$$
t_i=M_{ti;ti},\quad t_j=M_{tj;tj},\quad ij=M_{ij;ij},
$$

（对螺旋度通道把起点场强换成对偶场强），并令

$$
M_{titi}=t_i+t_j,\qquad M_{ijij}=2\,ij.
$$

代码 `full_channel_tmd_ope_time` 对 `channel=unpolarized` 定义 `combined = mtiti - mijij`；对 `channel=helicity` 原始 `combined = mtiti + mijij`（历史诊断组合，见 3.5.2 节的物理目标说明）。因此数组的 `component` 轴六项依次为

$$
(0,1,2,3,4,5)=(\mathrm{combined},\,M_{titi},\,M_{ijij},\,t_i,\,t_j,\,ij).
$$

此外 `orientation` 轴四项为

$$
(0:+z,\quad 1:-z,\quad 2:+z\,+(-z),\quad 3:+z\,-(-z)),
$$

其中 sum/diff 直接相加相减，**不乘 $1/2$**；若要传统平均必须显式再除 2 并在所有样本一致执行。`full_channel_tmd_ope_time` 的输出轴为

$$
\texttt{(channel, orientation, component, z, b, Nt)}=(2,4,6,n_z,n_b,N_t),
$$

空间轴 $(1,2,3)$ 在每时间片求和而保留 $N_t$ 轴；二维版本把最后的空间轴换成独立的 $(b_x,b_y)$ 并返回 $(2,4,6,n_z,n_{b_x},n_{b_y},N_t)$ [6,19]。单通道 `tmd_matrix_elements` 则对空间求和并再做时间平均，返回 $(n_z,n_b)$；`tmd_matrix_elements_time` 保留时间轴。对非极化局部组合，代码在空间求和前用 `_checked_real_part` 拒绝实质虚部；螺旋度/combined 通道保留完整复数到 ratio 层 [19,21]。

#### 3.4.2 颜色归一与场强投影

场强颜色闭合有两种常用归一：

$$
\operatorname{Tr}_{\mathrm{fund}}[F_{\mathrm{adj}}\cdots]\quad(\kappa_{\mathrm{color}}=1),
\qquad
2\operatorname{Tr}_{\mathrm{fund}}[F\cdots]\quad(\kappa_{\mathrm{color}}=2).
$$

后者来自伴随生成元归一 $\operatorname{Tr}(T^aT^b)=\frac12\delta^{ab}$ 与基本迹的换算；代码把归一因子写成显式参数 `color_normalization`，只接受 `fundamental_trace`/`adjoint`，并在 metadata/缓存契约中保存，避免下游误用 [19]。

### 3.5 Euclidean 与 Minkowski 的逐项映射

#### 3.5.1 Wick 旋转约定

Minkowski 度规取 $\eta_{\mu\nu}=\operatorname{diag}(1,-1,-1,-1)$，Levi-Civita 约定 $\epsilon_{\mathrm{M}}^{0123}=+1$；Euclidean 取 $\epsilon_{\mathrm{E}}^{xyzt}=+1$。Wick 旋转写作

$$
x^0_{\mathrm{M}}=-i x^t_{\mathrm{E}},
\qquad A_t^{\mathrm{E}}=-i A_0^{\mathrm{M}},
$$

则场强满足

$$
F^{\mathrm{E}}_{ti}=-iF^{\mathrm{M}}_{0i},
\qquad
F^{\mathrm{E}}_{ij}=F^{\mathrm{M}}_{ij},
\qquad
F^{\mathrm{M}}_{0i}=+iF^{\mathrm{E}}_{ti},
\qquad
F^{\mathrm{M}}_{ij}=F^{\mathrm{E}}_{ij}.
$$

对偶张量同时要按指标位置变换：

$$
\widetilde F^{\mathrm{M}}_{0i}=\widetilde F^{\mathrm{E}}_{ti},
\qquad
\widetilde F^{\mathrm{M}}_{ij}=-i\widetilde F^{\mathrm{E}}_{ij}.
$$

这两个关系的来源是：时间指标与空间指标在 $\epsilon$ 的变换中分别携带 $i$ 相位，dual 交换电/磁张量后与 $F$ 的变换相差一个相对相位；代码直接使用 Euclidean $\epsilon$ 表构造 $\widetilde F^{\mathrm{E}}$，不能再在 OPE 输出后额外乘一个时间相位 [1]。

#### 3.5.2 非极化组合：$T_U-S_U$ 的完整推导

定义 Euclidean 双局域基本量（按第 3.4 节颜色闭合，简写为 $U_{\mu\nu}^E$）

$$
U_{\mu\nu}^E(z)
=\sum_{\mathbf{x}}\operatorname{Tr}\!\left[
F_{\mu\nu}^E(x+z\hat z)\,W\,
F_{\mu\nu}^E(x)\,W^\dagger\right]_{\mathrm{TL}}.
$$

Minkowski 非极化张量结构取（注意第二场强指标反向）

$$
\mathcal O_U^{\mathrm{M}}
=\sum_{i=x,y}M^{\mathrm{M}}_{0i;i0}+2M^{\mathrm{M}}_{xy;yx},
\qquad
M^{\mathrm{M}}_{\mu\nu;\rho\sigma}
=\operatorname{Tr}\!\left[F^{\mathrm{M}}_{\mu\nu}(z)W^\dagger
F^{\mathrm{M}}_{\rho\sigma}(0)W\right].
$$

逐项变换：

- 时间–空间项：$F^{\mathrm{M}}_{0i}=iF^{\mathrm{E}}_{ti}$，$F^{\mathrm{M}}_{i0}=-F^{\mathrm{M}}_{0i}=-iF^{\mathrm{E}}_{ti}$，故
  $$
  M^{\mathrm{M}}_{0i;i0}
  =\operatorname{Tr}\!\left[(iF^{\mathrm{E}}_{ti})W^\dagger
  (-iF^{\mathrm{E}}_{ti})W\right]
  =U^{\mathrm{E}}_{ti}.
  $$
- 空间项：$F^{\mathrm{M}}_{xy}=F^{\mathrm{E}}_{xy}$，$F^{\mathrm{M}}_{yx}=-F^{\mathrm{E}}_{xy}$，故
  $$
  M^{\mathrm{M}}_{xy;yx}
  =\operatorname{Tr}\!\left[F^{\mathrm{E}}_{xy}W^\dagger
  (-F^{\mathrm{E}}_{xy})W\right]
  =-U^{\mathrm{E}}_{xy}.
  $$

相加得

$$
\boxed{
\mathcal O_U^{\mathrm{E}}(z,b;t_f)
=T_U^{\mathrm{E}}-S_U^{\mathrm{E}}
=\left(U^{\mathrm{E}}_{tx}+U^{\mathrm{E}}_{ty}\right)-2U^{\mathrm{E}}_{xy}.}
$$

这里负号来自 $F_{i0}=-F_{0i}$ 与 $F_{yx}=-F_{xy}$ 以及 $(i)(-i)=+1$ 的组合，不是“选择看起来更平滑的符号”；若不按反向指标写入 $M_{0i;i0}$，就会错误得到 $T_U+S_U$。物理非极化取 $z\to-z$ 的偶组合：

$$
\mathcal O_{U,\mathrm{even}}^E(z)
=\mathcal O_U^E(+z)+\mathcal O_U^E(-z),
\qquad z>0,
$$

代码 `orientation=even_sum` 直接相加、不除 2；若需要在连续定义中的平均，必须显式除以 2 并同步所有样本/误差 [1,22]。

#### 3.5.3 螺旋度组合：$T_H-S_H$、dual 端点与 odd 投影

Minkowski 螺旋度双局域（第二场强用对偶）取

$$
\mathcal O_{\Delta g}^{\mathrm{M}}
=\sum_{i=x,y}\widetilde M^{\mathrm{M}}_{0i;0i}
+2\widetilde M^{\mathrm{M}}_{xy;xy},
\qquad
\widetilde M^{\mathrm{M}}_{\mu\nu;\rho\sigma}
=\operatorname{Tr}\!\left[
F^{\mathrm{M}}_{\mu\nu}(z)W^\dagger
\widetilde F^{\mathrm{M}}_{\rho\sigma}(0)W\right].
$$

先用电磁分量核对：$F^{\mathrm{M}}_{0i}=E_i$，$F^{\mathrm{M}}_{ij}=-\epsilon_{ijk}B_k$；$\widetilde F^{\mathrm{M}}_{0i}=B_i$，$\widetilde F^{\mathrm{M}}_{ij}=\epsilon_{ijk}E_k$。于是

$$
\mathcal O_{\Delta g}^{\mathrm{M}}
\sim E_xB_x+E_yB_y-2B_zE_z,
$$

其中最后一项 $-2B_zE_z$ 来自 $F^{\mathrm{M}}_{xy}=-B_z$、$\widetilde F^{\mathrm{M}}_{xy}=E_z$；负号是物理的 $E\cdot B$ 自旋结构，不是约定选择。

再作 Wick 旋转：使用 $\widetilde F^{\mathrm{M}}_{0i}=\widetilde F^{\mathrm{E}}_{ti}$ 与 $\widetilde F^{\mathrm{M}}_{ij}=-i\widetilde F^{\mathrm{E}}_{ij}$：

- 时间项：
  $$
  \widetilde M^{\mathrm{M}}_{0i;0i}
  =\operatorname{Tr}\!\left[(iF^{\mathrm{E}}_{ti})W^\dagger
  \widetilde F^{\mathrm{E}}_{ti}W\right]
  =+i\,H^{\mathrm{E}}_{ti};
  $$
- 空间项：
  $$
  2\widetilde M^{\mathrm{M}}_{xy;xy}
  =2\operatorname{Tr}\!\left[F^{\mathrm{E}}_{xy}W^\dagger
  (-i\widetilde F^{\mathrm{E}}_{xy})W\right]
  =-2i\,H^{\mathrm{E}}_{xy}.
  $$

因此整个 Minkowski 螺旋度算符与 Euclidean 组合相差共同相位 $i$：

$$
\mathcal O_{\Delta g}^{\mathrm{M}}
=i\left(H^{\mathrm{E}}_{tx}+H^{\mathrm{E}}_{ty}-2H^{\mathrm{E}}_{xy}\right)
=i\left(T_H^{\mathrm{E}}-S_H^{\mathrm{E}}\right),
$$

$$
\boxed{
\mathcal O_H^{\mathrm{E}}(z,b;t_f)=T_H^{\mathrm{E}}-S_H^{\mathrm{E}}
=\left(H^{\mathrm{E}}_{tx}+H^{\mathrm{E}}_{ty}\right)-2H^{\mathrm{E}}_{xy}.}
$$

代码中 $H_{\mu\nu}$ 的原点端点使用对偶场强 $\widetilde F^E_{\mu\nu}$；按 $W_{\mathrm{st}}(y,x)=W^\dagger_{\mathrm{st}}(x,y)$ 的闭合约定，可写成

$$
H^{\mathrm{E}}_{\mu\nu}(z,b)
=\sum_{\mathbf{x}}\operatorname{Tr}\!\left[
\widetilde F^{\mathrm{E}}_{\mu\nu}(x)\,W_{\mathrm{st}}(x,y;L)\,
F^{\mathrm{E}}_{\mu\nu}(y)\,W_{\mathrm{st}}^\dagger(x,y;L)\right]
=\sum_{\mathbf{x}}\operatorname{Tr}\!\left[
F^{\mathrm{E}}_{\mu\nu}(y)\,W_{\mathrm{st}}(y,x;L)\,
\widetilde F^{\mathrm{E}}_{\mu\nu}(x)\,W_{\mathrm{st}}^\dagger(y,x;L)\right].
$$

由 3.2 节，$\widetilde F_{tx}=-F_{yz}$ 等使每个螺旋度 primitive 一个端点为 $\perp\perp$、另一个端点为 $\parallel\perp$；这将在 6.3 节决定端点匹配因子 $Z_H$。

**为什么螺旋度取 odd 投影**：纵向自旋相关结构在 $z\to-z$ 下为奇，因此物理螺旋度目标取

$$
\mathcal O_{H,\mathrm{odd}}^E(z)=\mathcal O_H^E(+z)-\mathcal O_H^E(-z),
\qquad z>0,
$$

代码 `orientation=odd_difference` 直接相减无 $1/2$；$z=0$ 处理论上为零，数值 $10^{-15}$ 级残差只是数值零，不应误判为信号。旧资料常用的 $T_H+S_H$ 改变了 $B_zE_z$ 项的相对符号，只可作为诊断；当前 OPE schema 的 `channel=1, component=0` 原始保存的正是历史 `combined = T_H+S_H`，因此物理螺旋度必须在后处理中显式取 `component 1 − component 2`（或用 `physical_helicity_ratio` 的物理选项），再取 odd 与最终相位投影 [1,19,21,22]。

### 3.6 树级场归一化 $\kappa_F$ 与算符基边界

连续文献常把胶子算符写成含显式 $g^2$ 或 $(gF)$ 的形式。格点 Clover 场与连续 $gF$ 之间的关系必须用树级归一显式表示：

$$
(gF)_{\mu\nu}^{\mathrm{cont}}=\kappa_F(a,t_f)F_{\mu\nu}^{\mathrm{code}},
\qquad
O_{\mathrm{cont}}=\kappa_F^2\,O_{\mathrm{code}}.
$$

在一圈流动匹配系数中，$F_{\mathrm{code}}$ 的 $a^2$ 量纲和 Clover 格点归一都被吸收到 $\kappa_F$；若 $\kappa_F$ 没有独立验证，只能得到“相对/形状归一化”的准算符，不能声称绝对 $\overline{\mathrm{MS}}$ 矩阵元。PyQCD 的端点转换接受可选正数 $\kappa_F$，按平方作用于双局域；不提供时 metadata 明确写“绝对场归一化未完成”，而 `physical_acceptance=True` 的硬门要求独立验证标记、$\kappa_F$、全 True 窗口、物理 helicity、非 legacy $z=0$ 和非空 provenance [1,23]。此外，当前算符只覆盖非极化与螺旋度两个组合；线性极化胶子 TMD（如 $h_1^{\perp g}$）需要额外张量基和相应匹配，不能把 $T_U-S_U$ 当作完整 TMD 张量分解 [2]。


---

### 3.7 算法形式：Clover/双局域 OPE 与 full-channel 数组

**本算法变量说明**：

- 输入：$V_{\hat\tau}$ 为流化规范场；`z_list`、`b_list` 为按格点单位的纵向/横向位移列表；`z_dir`、`b_dir` 为空间方向标签；$L$ 为 staple 臂长；`color_normalization` 指定基础迹 $1$ 或伴随 $2$；二维模式下 `transverse_order` 指定 $b_x,b_y$ 路径顺序。
- 场强：$F_{\mu\nu}$ 为四叶 Clover 场强；$F_{\mu\nu}^{\rm TL}=F_{\mu\nu}-\operatorname{Tr}(F_{\mu\nu})\mathbf1/N_c$ 为去迹场强；$\widetilde F_{\mu\nu}$ 为对偶场强；三个 pair 由 $i=(z\_dir+1)\bmod3$、$j=(z\_dir+2)\bmod3$ 给出 $(3,i),(3,j),(i,j)$。
- 几何与闭合：$W_{\rm st}(x,y;L)$ 为从 $x$ 到 $y=x+z\hat z+b_\perp\hat b$ 的 staple；$\kappa_{\rm color}$ 为颜色归一因子；$M_{\mu\nu;\mu\nu}(x)=\kappa_{\rm color}\operatorname{Tr}[F_{\mu\nu}(x)WF_{\mu\nu}(y)W^\dagger]$。
- 六分量：$ti=M_{ti;ti}$、$tj=M_{tj;tj}$、$ij=M_{ij;ij}$；$M_{titi}=ti+tj$，$M_{ijij}=2ij$；`combined` 对非极化为 $M_{titi}-M_{ijij}$，对螺旋度原始组合为 $M_{titi}+M_{ijij}$。`orientation` 四个槽为 $+z$、$-z$、$+z+(-z)$、$+z-(-z)$；$\texttt{Nt}$ 为保留的时间片轴。输出数组形状为 `(2,4,6,nz,nb,Nt)`。

**算法 3.1（单组态、单流时间、给定 $(z,b)$ 网格的 full-channel OPE）**

输入：流场 $V_{\hat\tau}$、`z_list`、`b_list`、`z_dir/b_dir`、`L`、`color_normalization`、二维 `transverse_order`；输出：六轴复数数组 `(2,4,6,nz,nb,Nt)` 与 metadata。

1. 检查 $V$ 的七维形状、方向、网格重复/负值/布尔值与颜色归一；二维模式检查三个空间方向互异及 `transverse_order` 合法。
2. 对三个空间平面对 $(3,i),(3,j),(i,j)$ 计算四叶 Clover 场强 $F_{\mu\nu}$，逐点做无迹投影得到 $F_{\mu\nu}^{\mathrm{TL}}$；按 $\widetilde F_{\mu\nu}=\frac12\epsilon_{\mu\nu\rho\sigma}F_{\rho\sigma}$ 构造对偶场强。
3. 对每个 $z\in\texttt{z\_list}$、$b\in\texttt{b\_list}$ 执行：
    1. 令 $W\leftarrow W_{\mathrm{st}}(x,y;L)$，其中 $y=x+z\hat z+b\hat b$；若二维则按 `transverse_order` 依次乘 $b_x,b_y$ 段。
    2. 对三个 pair 计算 $M_{\mu\nu;\mu\nu}(x)=\kappa_{\mathrm{color}}\operatorname{Tr}[F_{\mu\nu}(x)W F_{\mu\nu}(y)W^\dagger]$；螺旋度把原点端点 $F$ 换为 $\widetilde F$。
    3. 对 $+z$ 与 $-z$ 分别重复，保留 raw 方向；若 $z=0$ 两方向相同也按 schema 保留槽位。
    4. 在每个时间片 $t$ 对空间格点求和；令 $ti=M_{ti;ti}$、$tj=M_{tj;tj}$、$ij=M_{ij;ij}$，$M_{titi}=ti+tj$，$M_{ijij}=2ij$；非极化 combined 为 $M_{titi}-M_{ijij}$，螺旋度原始 combined 为 $M_{titi}+M_{ijij}$。
    5. 按 orientation 存 $+z$、$-z$、$+z+(-z)$、$+z-(-z)$（不乘 1/2）。
4. 对非极化局部结果在空间求和前检查虚部残差门；螺旋度保持完整复数；若输入含 NaN/Inf 或非有限则拒绝。
5. 返回六轴数组、通道/方向/分量标签、几何与归一 metadata。

该算法的几何/缓存契约见 [6,19,24]。

---

## 4. 从流场到格点算符数组：计算顺序、schema 与契约

### 4.1 单组态计算流程

对每个组态 $U$、流时间 $t_f=\hat\tau a^2$、$(z,b_\perp)$ 网格和 staple 长度 $\ell$，计算严格按下列顺序进行：

```mermaid
mindmap
  root((单组态与数组流水线))
    输入校验
      U形状Nt Nz Ny Nx 4 Nc Nc
      方向0 1 2 3与轴3减dir
      tau非负 eps正有限
      z非负 b可负 不重复
      首链接幺正性
    独立流化
      每个tau从同一U
      RK3 固定步数ceil tau eps
      同tau复用V给TMD与t2E
      禁止跨tau串接
    场强
      Clover四叶 F
      去迹 F_TL
      dual表 epsilon xyzt +1
      同调用缓存三个pair
    staple与闭合
      路径 -Lz 到 +b 到 +L加z 方向z
      反向链接U†
      颜色闭合 F W F W†
      color normalization 1或2
      二维staircase order01或10
    数组组装
      channel 0unpol 1heli
      orientation +z -z sum diff
      component 0combined 1Mtiti 2Mijij 3ti 4tj 5ij
      full shape 2 4 6 nz nb Nt
      空间求和保留Nt
      unpol虚部门控
      helicity保持复数
    缓存与下游
      canonical JSON SHA256
      HDF5唯一data dataset
      shape dtype finite 身份检查
      endpoint转换match_one
      ratio与平台
```

1. **输入校验**：验证规范场形状 $(N_t,N_z,N_y,N_x,4,N_c,N_c)$、方向标签、dtype/后端、首链接幺正性；$\hat\tau\ge0$、$\epsilon>0$ 有限；$z\_dir\ne b\_dir$ 且为空间方向 $0,1,2$；$z,b$ 列表不得含布尔/重复/非法类型（$z$ 非负、$b$ 可负）。
2. **每个 $\hat\tau$ 独立流化**：从同一原始 $U$ 调用四维 Wilson flow 得到 $V_{\hat\tau}$；同一次调用内可将同一 $V_{\hat\tau}$ 供 TMD 算符与 $t^2E$ 使用，但不得把不同 $\hat\tau$ 的流场串接。
3. **场强与对偶**：在 $V_{\hat\tau}$ 上计算 Clover 场强 $F_{ti},F_{tj},F_{ij}$；逐点去迹；螺旋度通道在原点端点使用对偶场强 $\widetilde F_{ti},\widetilde F_{tj},\widetilde F_{ij}$。同一次 `tmd_matrix_elements` 调用只预计算三个基础场强，复用于对应的三个 pair；若缓存持久化，必须按 4.3 节保存完整身份。
4. **staple 构造**：对每个 $(z,b)$ 构造一条 staple $W_{\mathrm{st}}(x,y;L)$，复用于 $(ti),(tj),(ij)$ 三个 pair；不同 $(z,b)$ 重新构造。
5. **颜色闭合与空间求和**：按 3.3–3.4 节逐个格点计算 $M_{\mu\nu;\rho\sigma}$，对非极化局部组合先检查没有实质虚部（`_checked_real_part`），再对每个时间片的空间轴求和并保留 $N_t$。
6. **方向与组合**：分别计算 $+z$ 与 $-z$ 方向，按 `orientation` 组装 sum/diff（无 $1/2$）；`combined` 按通道定义组合六分量；螺旋度保留完整复数，不做最终相位投影。
7. **下游转换**：可选的端点转换 `match_one`（第 6 节）读取六轴 OPE 数组，施加 $Z_U/Z_H$、line mass、$z=0$ 策略及可选 $\kappa_F$；返回的 metadata 必须保留 `light_cone_matching=not_applied`、窗口与接受门状态。
8. **比值/平台/重整化**：OPEs 与核子源分辨 C2 进入第 5 节的断连 ratio 与 ground-state 拟合；之后按第 6–8 节选择重整化与提取路径。

调用内复用与持久缓存必须分开：`tmd_matrix_elements`/`tmd_matrix_elements_time` 的场强/staple 复用于一次调用；`flow_gauge_for_config`、`compute_tmd_ope_time_2d`/`compute_tmd_ope_time` 等显式持久缓存则要按 canonical JSON/SHA-256 校验身份。低层 `tmd_matrix_elements` 不提供跨调用或跨 $\hat\tau$ 的隐式缓存 [4,19,24]。

### 4.2 数组轴与六分量语义

`full_channel_tmd_ope_time` 的输出轴为

$$
\underbrace{(\text{channel}=2)}_{0:\text{unpol},\,1:\text{helicity}}
\times\underbrace{(\text{orientation}=4)}_{+z,\,-z,\,+z+(-z),\,+z-(-z)}
\times\underbrace{(\text{component}=6)}_{\text{combined},\,\text{Mtiti},\,\text{Mijij},\,ti,\,tj,\,ij}
\times n_z\times n_b\times N_t .
$$

- 对非极化，`combined = Mtiti - Mijij` 直接是物理 $T_U-S_U$；对螺旋度，原始 `combined = Mtiti + Mijij` 是旧诊断组合，物理目标 $T_H-S_H$ 必须由 `component 1 - component 2` 重建（可调用 `match_one(helicity_mode="helicity_physical")` 或 `physical_helicity_ratio`）。
- $N_t$ 轴是每个时间片的空间求和值，用于断连三点 $C_3(t_{\mathrm{sep}},t_{\mathrm{ins}})$；`full_channel` 不把时间平均掉；单通道 `tmd_matrix_elements` 才做时间平均。
- 对非极化局部输出，逐点 `O` 的虚部超过阈值会被 `_checked_real_part` 拒绝，避免空间求和把交替虚部抵消成“看似实数”；complex64 自动放宽阈值但仍拒绝实质虚部。螺旋度通道绝不提前取实/虚部。
- 输出数组的 dtype 是 CPU 端的输入 dtype（如 complex128/complex64），但 `full_channel` 不会在内部把复数投影成实数；需要实数诊断时由调用者显式处理并记录 [19]。

二维版本 `full_channel_tmd_ope_time_2d` 的轴为 `(channel, orientation, component, z, b_x, b_y, Nt)`，且显式记录 `transverse_order`；读取/分析时须按有序 $(b_x,b_y)$ 与路径顺序选择 artifact，不能把不同二维网格或反序路径互相替代 [6,19]。

### 4.3 Canonical 缓存契约与数据流

持久缓存的目的是避免重复流化/OPE，但必须防止跨组态、跨流时、跨方向、跨几何误命中。PyQCD 的契约可概括为：

1. **canonical 标识**：将 schema、conf_id、算法/artifact 版本、dtype/精度、lattice 尺寸（NT、全部空间维）、`tau`、`eps`、方向、有序 `z_list/b_list`、`staple_length`、`color_normalization` 等写入 contract；以排序键、无空白、`ensure_ascii=True`、`allow_nan=False` 生成 canonical JSON，并对其 UTF-8 字节取 SHA-256。
2. **HDF5 存储**：顶层只允许唯一 `data` dataset；属性同时保存 `pyqcd_cache_contract_json` 与 `pyqcd_cache_contract_sha256`。加载时重算 JSON SHA 并比较，再检查 shape、dtype、`np.isfinite`，拒绝 NaN/Inf、缺 dataset、额外 dataset、shape/dtype 不符。
3. **物理身份**：flow 缓存含 algorithm、dtype/precision、shape、lattice、conf_id、tau、eps；OPE 缓存额外含 `z_dir/b_dir`、有序 `z_list/b_list`、`staple_length`、`color_normalization`；full-channel 缓存另存 channel/orientation/component labels 与六轴 shape；2D 缓存另存 `b_x/b_y` 网格、两横向方向与 `transverse_order`。旧 3D `tmd_ope_time.v1` 不得命中 full-channel v2 或 2D v3。
4. **原子写入**：先在同目录临时文件完成数据与属性，再用 `os.replace` 发布；失败保持旧文件完整，临时文件清理不参与完成判定。纯 loader 不应因 cache miss 创建缺失目录。
5. **严格拒绝**：cache miss 时不得隐式 cast、降级或复用旧产物；v2 实数 nopol C2 不得迁移为 v3 helicity 输入。

这些契约的完整字段与测试证据见 [4,24]。在分析层，`tsep` 是缓存内已有轴时可零成本扩展（扩展后须把旧区间结果逐位复现比较），而 `b` 轴属于几何轴，改动 `b_list` 必须重新流化/重算 OPE；不要用“同一份代码重算”当作独立性证明，而应以已发布缓存的重叠切片逐位一致性评估 [4,17]。

### 4.4 几何与算符验证门

在进入外态/统计之前，至少需要下列证据（缺一不可；任一失败则结果只能称接口/测试骨架）：

| 检查 | 数学/实现检查 | 失败后果 |
|---|---|---|
| 流 | $V^\dagger V\approx\mathbf 1$、$\det V\approx1$、步长收敛、声明的流能量定义检查 | 流场偏离 SU(3) 或流时间定义错误 |
| 场强 | Clover 反厄米组合→厄米、$F_{\nu\mu}=-F_{\mu\nu}$、逐点去迹、对偶表与 3.2 节恒等式一致 | 算符张量结构错误、端点类型误判 |
| 路径 | staple 各段链接数/端点 $y=x+z\hat z+b_\perp$ 正确；反向与共轭一致；$W W^\dagger\approx\mathbf1$ 只作幺正性检查 | 规范协变性或几何错误 |
| 极限 | $b_\perp\to0$ 回直线基准、$z\to0$ 局域极限、独立 $\ell$ 可区分、二维 staircase 路径顺序显式 | 把非共线错误当归一化 |
| 规范性 | 最终标量规范不变、颜色指标闭合、`kappa_color` 记录正确 | 物理矩阵元不成立 |
| 数组/缓存 | 六轴 shape、dtype、finite、raw ±z 保留、orientation 无 $1/2$、cache JSON/SHA 身份完整 | 下游静默错轴或混流时 |

### 4.5 直线 OPE、固定规范 FF 与 TMD 的边界

直线 OPE 接口（`gluon_ope_operator_z0`/`gluon_ope_channel`）沿 $\pm z$ 构造直线 Wilson 线，支持 legacy dual、unpolarized、helicity、custom 等显式 `OPEChannelSpec`；固定规范 FF 接口无 Wilson 线，仅适用于已固定规范系综。它们用于历史基线、$b_\perp\to0$ 交叉检查或系统误差对照，**不替代非零 $b_\perp$ 的规范不变 staple TMD**。此外 legacy 直线路径默认未去迹 Clover、可只保存实部，而 TMD 层显式去迹并保留复数，两者不能在归一化或 cache 上混用 [6,18]。

---

## 5. 核子外态：两点、断连三点、真空扣除与基态提取

### 5.1 逻辑结构思维导图

```mermaid
mindmap
  root((核子外态与断连矩阵元))
    核子两点C2
      质子插值Cg5g4
      gamma7 = gamma3 gamma1
      nopol = 0.5 gamma0+gamma4
      pol35 = P+ i gamma3 gamma5
      source与dt轴
      反周期时间边界
      完整complex128
      旧v2实数禁止复用
    胶子算符OPE
      full channel六分量
      逐时间片空间求和
      正负z raw保留
      helicity dual原点
      物理heli为component1减2
    断连三点C3
      源时平移相对时间
      同源组态协方差
      C3 = mean C2O 减 mean C2 mean O
      单组态恒等零
      多tsep与插入窗
      真空扣除
    比值R
      分母channel0 nopol
      分子nopol或pol35
      complex或real分母模式
      相位C2除Re C2
      helicity取Im R_H
      不提前取实虚部
    统计与提取
      delete-one JK
      R减k 与均值与误差
      偏差修正N R 减 N-1 JK
      bootstrap副本
      协方差秩最多Nc减1
      NaN掩码insertion超过tsep
      谱展开C2与C3
      两态模型c0 c1 dE
      有效振幅与组合量
      plateau SNR horizon
```

### 5.2 核子插值算符与两点投影

#### 5.2.1 插值算符

PyQCD 使用 DeGrand–Rossi γ 矩阵约定；质子插值算符 `Cg5g4` 变体的源/汇 Dirac 结构为

$$
\Gamma_{\mathrm{src}}=\Gamma_{\mathrm{sink}}=\gamma_7\gamma_4,
\qquad
\gamma_7=\gamma_3\gamma_1,
$$

对应 Nordstrom 约定中的 $C\gamma_5\gamma_4$。另有 `Cg5`、`Cg5g3`、`offdiag01`、`offdiag02`、`offdiag12` 等变体，切换源/汇的 γ 结构；当前 TMD 两点使用经验证的 `Cg5g4` 共享 Dirac 收缩 [24–26]。这类选择影响核子态投影和部分 parity/自旋混合，不能在不同插值变体之间静默混用。

#### 5.2.2 两点极化投影

对核子两点，项目使用两个投影：

$$
P_{\mathrm{nopol}}=\frac12(\gamma_0+\gamma_4),
\qquad
P_{\mathrm{pol35}}=P_{\mathrm{nopol}}\,(i\gamma_3\gamma_5).
$$

`nopol` 是宇称/能量投影 $P_+$，`pol35` 在其上附加 $i\gamma_3\gamma_5$ 的自旋结构；这里的 $\gamma_3$ 对应 $z$ 方向（按库内 DeGrand–Rossi 索引），`Cg5g4` 是共享两点的 Dirac 插值器约定 [24,26]。代码的源分辨 v3 两点缓存保存：

- `complex128` 数组，轴 `(source,dt)` 或包含 `conf` 后的更高轴；
- `polarization` 字段为 `nopol`/`pol35`，以及投影定义、`diag_interpolator="Cg5g4"`；
- 反周期时间边界与 `time_axis_order="source,sink"`；
- 旧 v2 实数 nopol 缓存缺少极化身份且把 nopol 压成实数，不得被 v3 helicity loader 复用。

**为什么必须保留复数**：即使 `nopol` 在理想对称下可近似实，真实动量关联函数可含显著虚部；`pol35` 的虚部结构是螺旋度相位信号的来源。若在真空扣除/ratio/协方差之前取实部或虚部，会丢失相位并破坏 helicity 投影。两点/三点的极化定义和共轭矩阵必须在下游保持同一约定 [20,24]。

### 5.3 胶子断连三点与真空扣除

#### 5.3.1 路径积分与连通收缩

考虑源在时间 $0$、汇在 $t_{\mathrm{sep}}$、胶子双局域算符在 $t_{\mathrm{ins}}$ 的三点函数。核子两点算符为

$$
C_2(t_{\mathrm{sep}};P_z,\Gamma_2)
=\sum_{\mathbf{x}}e^{-i\mathbf P\cdot\mathbf{x}}
\left\langle N_{\Gamma_2}(\mathbf{x},t_{\mathrm{sep}})
\bar N_{\Gamma_2}(0)\right\rangle ,
$$

其中 $N_{\Gamma_2}$ 是带 $P_{\mathrm{nopol}}$ 或 $P_{\mathrm{pol35}}$ 投影的质子插值算符。胶子算符是纯规范双线性，其与核子插值算符的 Wick 收缩没有直接相连的夸克线，只有通过路径积分规范场产生的真空关联；定义断连三点为

$$
C_3^g(t_{\mathrm{sep}},t_{\mathrm{ins}};z,b;P_z,\Gamma_2)
=\left\langle C_2(t_{\mathrm{sep}};\Gamma_2)\,
O_{z,b}^{g,\Gamma}(t_{\mathrm{ins}})\right\rangle
-\left\langle C_2(t_{\mathrm{sep}};\Gamma_2)\right\rangle
\left\langle O_{z,b}^{g,\Gamma}(t_{\mathrm{ins}})\right\rangle .
$$

第二项就是真空扣除：若不减掉 $\langle C_2\rangle\langle O\rangle$，单圈真空期望会混入核子矩阵元；在格点 ensemble 中，只有当 $C_2$ 与 $O$ 的关联显式保留时才能得到物理断连贡献。对非极化取 $\Gamma_2={\mathrm{nopol}}$，$O=O_U$；对螺旋度取 $\Gamma_2={\mathrm{pol35}}$，$O=O_H$（或按通道定义使用对应组合），具体分母/投影约定见 5.4 节 [1,7,20]。

**单组态的零结果**：如果 ensemble 只有一个组态 $N_c=1$，在固定源上

$$
\overline{C_2O}_s-\overline{C_2}_s\overline{O}_s
=C_{2,1,s}O_{1,s}-C_{2,1,s}O_{1,s}=0,
$$

因此单组态断连三点恒等为零，不能作为物理矩阵元；同时 delete-one jackknife 至少需要 $N_c\ge2$。这不是实现 bug，而是 ensemble 协方差定义的直接结果 [21,27]。

#### 5.3.2 源分辨 ensemble 估计量的精确形式

设 $c=1,\dots,N_c$ 为组态，$s=1,\dots,N_s$ 为源时间。代码把每个组态的 OPE 时间片按相对时间平移、对每个源时构造 `(Nconf, NT, dt_max, nz, nb)` 数组，再在固定源 $s$ 上做组态协方差，最后对源平均：

$$
\begin{aligned}
\overline{C_2}_s(t_{\mathrm{sep}})&=\frac1{N_c}\sum_c C_{2,c,s}(t_{\mathrm{sep}}),\\
\overline{O}_s(z,b;t_{\mathrm{ins}})&=\frac1{N_c}\sum_c O_{c,s}(z,b;t_{\mathrm{ins}}),\\
\overline{C_2O}_s&=\frac1{N_c}\sum_c C_{2,c,s}(t_{\mathrm{sep}})\,O_{c,s}(z,b;t_{\mathrm{ins}}),\\
C_3^g(z,b;t_{\mathrm{sep}},t_{\mathrm{ins}})
&=\frac1{N_s}\sum_s\left[
\overline{C_2O}_s-\overline{C_2}_s\overline{O}_s\right],\\
C_2(t_{\mathrm{sep}})&=\frac1{N_cN_s}\sum_{c,s}C_{2,c,s}(t_{\mathrm{sep}}).
\end{aligned}
$$

如果输入已经是源平均数组，上式退化为按组态定义 $\langle C_2O\rangle-\langle C_2\rangle\langle O\rangle$；若保留源轴，则逐源协方差正确保留了同源关联，避免把不同源时间错配。代码的 `covariance_ratio_estimator` 对同一公式做了无偏/逐副本扩展，`run_disconnected_tmd_ratio` 与 `calculate_gradient_flow_tmd_ratios_from_configurations` 保持相同的源分辨输入契约 [21,27]。

**相对时间平移**：对每个源时 $t_0$，OPE 在时间片 $t$ 的值对应插入时间 $t_{\mathrm{ins}}=t-t_0$（按反周期边界处理），C2 的 $dt$ 轴对应 $t_{\mathrm{sep}}$；代码把 `ope` 按 source 轴 roll 成相对时间数组，然后截取 $dt_{\max}$。因此 OPE 与 C2 的 `source` 轴长度必须严格一致，source-averaged C2 会被拒绝而不是广播成伪 source 轴 [20,21]。

### 5.4 比值估计量、分母约定与 helicity 相位

#### 5.4.1 比值定义

对每个通道、方向、$(z,b)$ 和 $(t_{\mathrm{sep}},t_{\mathrm{ins}})$，定义

$$
R(z,b;t_{\mathrm{sep}},t_{\mathrm{ins}})
=\frac{C_3^g(z,b;t_{\mathrm{sep}},t_{\mathrm{ins}})}{C_2(t_{\mathrm{sep}})}.
$$

`calculate_gradient_flow_ratios` / `calculate_gradient_flow_tmd_ratios` 的输出轴为

$$
(\text{channel},\,\text{z\_orientation},\,\text{component},\,\text{direction},\,z,\,b,\,t_{\mathrm{sep}},\,t_{\mathrm{ins}},\,\text{momentum}),
$$

二维版本把 $z,b$ 换成 $z,b_x,b_y$；`tseps` 列表与输出 `tsep` 轴一一对应，不要求升序；`insertion` 轴覆盖 $0\ldots\max(tseps)$，但只有满足源时/反周期有效范围的格点有意义（例如插入时间超过 $t_{\mathrm{sep}}$ 的格点按约定写 NaN，审计须先核对 NaN 掩码后再统计）。`calculate_gradient_flow_tmd_ratios_from_configurations` 按调用者给定的 `conf_ids` 顺序堆叠逐组态数组，不做隐式排序，并保存 `conf_ids`、`source_resolved_c2=True`、`input_index_schema` 与 `input_index_sha256` [21]。

#### 5.4.2 分母约定与投影规则

对非极化与螺旋度：

- **分子协方差**：非极化使用 `nopol` C2 与 $O_U$；螺旋度使用 `pol35` C2 与 $O_H$。即
  $$
  C_{3,U}=\left\langle C_2^{\mathrm{nopol}}O_U\right\rangle-\left\langle C_2^{\mathrm{nopol}}\right\rangle\left\langle O_U\right\rangle,
  \qquad
  C_{3,H}=\left\langle C_2^{\mathrm{pol35}}O_H\right\rangle-\left\langle C_2^{\mathrm{pol35}}\right\rangle\left\langle O_H\right\rangle.
  $$
- **分母**：两个通道的分母都固定为 channel 0 的 `nopol` 两点 $C_2^{\mathrm{nopol}}$，以便相位/归一可比较；代码在循环中 `denominator_by_dt = twopt[0,direction]`。
- **分母模式**：`denominator_mode="complex"`（默认 ratio-v3）保留分母复数；`denominator_mode="real"` 取分母实部（历史 ensemble 约定）。两者相差相位因子 $C_2/\operatorname{Re}C_2$；对给定数据 P400 等动量下可能显著，跨模式比较必须显式声明。注意分子 $C_3$ 始终使用完整复数 `correlator`，不会因 `denominator_mode="real"` 被截断 [20,21]。
- **物理螺旋度相位投影**：在完整复数 ratio 之后取
  $$
  R_{H,\mathrm{phys}}=\operatorname{Re}[-iR_H]=\operatorname{Im}R_H .
  $$
  因为对 $R=a+ib$，$-iR=b-ia$，实部就是 $b$。这一步必须在真空扣除、$C_3/C_2$、jackknife/bootstrap 之后做；`pol35` 的实/虚部都不能提前截断，也不能用 `pol35` 代替分母或把 `pol35` 与 `nopol` 混为一个数组。代码 `physical_helicity_ratio` 默认取 `component 1 − component 2 = T_H-S_H` 及 `odd_difference`，并拒绝把 legacy `combined`（$T_H+S_H$）当物理结果 [1,21]。
- **非极化物理投影**：`channel=0, orientation=even_sum, component=combined = T_U-S_U`；物理输出阶段按约定取实部（`Re`）并保留误差/状态。

### 5.5 谱分解、平台与两态模型

#### 5.5.1 两点和三点的谱表示

在核子动量 $P_z$ 下插入完备的相互作用本征态 $|n\rangle$（质量 $m_n$，基态 $n=0$）：

$$
C_2(t_{\mathrm{sep}})
=\sum_{n=0}^\infty \langle 0|N|n\rangle\langle n|\bar N|0\rangle
e^{-m_n t_{\mathrm{sep}}}
\equiv\sum_{n=0}^\infty A_n e^{-m_n t_{\mathrm{sep}}},
$$

$$
C_3^g(t_{\mathrm{sep}},t_{\mathrm{ins}})
=\sum_{n,m=0}^\infty
\langle 0|N|n\rangle\langle n|O^g|m\rangle\langle m|\bar N|0\rangle
e^{-m_n t_{\mathrm{ins}}}e^{-m_m(t_{\mathrm{sep}}-t_{\mathrm{ins}})}
\equiv\sum_{n,m}B_{nm}e^{-m_n t_{\mathrm{ins}}}e^{-m_m(t_{\mathrm{sep}}-t_{\mathrm{ins}})}.
$$

这里假设 $0<t_{\mathrm{ins}}<t_{\mathrm{sep}}$，并把源放在 $0$、汇放在 $t_{\mathrm{sep}}$；对 $t_{\mathrm{ins}}$ 靠近源/汇的边界时间排序和反周期边界必须按代码的源时平移与截断处理。比值展开为

$$
R(t_{\mathrm{sep}},t_{\mathrm{ins}})
=\frac{B_{00}}{A_0}
+\sum_{(n,m)\ne(0,0)}
\frac{B_{nm}}{A_0}\,
e^{-(m_n-m_0)t_{\mathrm{ins}}}
e^{-(m_m-m_0)(t_{\mathrm{sep}}-t_{\mathrm{ins}})}.
$$

令 $\Delta E_{n}=m_n-m_0$：

$$
R(t_{\mathrm{sep}},t_{\mathrm{ins}})
=\langle 0|O^g|0\rangle
+\sum_{n>0,m=0}\frac{B_{n0}}{A_0}e^{-\Delta E_n t_{\mathrm{ins}}}
+\sum_{n=0,m>0}\frac{B_{0m}}{A_0}e^{-\Delta E_m(t_{\mathrm{sep}}-t_{\mathrm{ins}})}
+\cdots .
$$

可见两类污染不对称：

- $n>0,m=0$ 项只随 $t_{\mathrm{ins}}$ 衰减；若插入点固定在源附近，它随 $t_{\mathrm{sep}}$ 增大不会消失，必须用足够大的 $t_{\mathrm{ins}}$ 或与 $t_{\mathrm{ins}}$ 相关的模型扣除。
- $n=0,m>0$ 项随 $t_{\mathrm{sep}}-t_{\mathrm{ins}}$ 衰减；若插入点靠近汇，它可能成为主导污染。
- 只有同时让 $t_{\mathrm{ins}}$ 和 $t_{\mathrm{sep}}-t_{\mathrm{ins}}$ 足够大，两端的激发态才都衰减；格点数据通常用对称窗口和两态模型联合拟合。

#### 5.5.2 对称两态有效模型

保留基态和第一激发态（$n,m\in\{0,1\}$），并把 $t_{\mathrm{ins}}$ 与 $t_{\mathrm{sep}}-t_{\mathrm{ins}}$ 的贡献按对称方式合并，PyQCD 的工作模型为

$$
R(t_{\mathrm{sep}},t_{\mathrm{ins}})
=c_0+c_1 e^{-\Delta E\,t_{\mathrm{ins}}}
+c_1 e^{-\Delta E\,(t_{\mathrm{sep}}-t_{\mathrm{ins}})}
+\cdots ,
$$

其中 $c_0$ 为裸基态矩阵元，$c_1$ 为共同激发态系数，$\Delta E$ 为能隙；该模型对应代码 `model_ratio` 的参数 `(c0,c1,dE)`（见 `_tmd_ratio.py` 顶部与拟合入口）。对固定插入时间，若把 $C_2$ 的指数衰减除干净，剩下来的物理组合往往是

$$
P(t_{\mathrm{ins}})=B_{00}+B_{01}e^{-\Delta E t_{\mathrm{ins}}},
$$

而不是单独一个 $B_{00}$；$B_{00}$ 与 $B_{01}$ 在拟合中可能强反相关，单看 $B_{00}$ 的高显著度会被相关组合抵消。平台分析应报告 $P(t_{\mathrm{ins}})$ 或有效振幅 $B_{00,\mathrm{eff}}(t_{\mathrm{sep}})$ 的稳定性，并用同一批重采样副本传播组合量的误差 [4,17,27]。

#### 5.5.3 平台提取、窗口与状态

代码提供两种互补的基态提取：

1. **平台均值 `plateau_c0`**：在固定窗口 $dt\in[dt_{\mathrm{start}},dt_{\mathrm{end}}]$、$dtau\in[\text{front},dt-\text{back}]$ 内对 ratio 样本直接平均，得到每个 $(sample,z,b)$ 的 $c_0$；默认窗口示例 `dt_start=7,dt_end=10,cut=6`（前后各 3 个插入时间截断），窗口内无点时输出 NaN。它避免奇异协方差求逆，但不对平台质量作推断；平台状态元数据另行判断 $\chi^2/dof$、Q 值、样本秩和质量。
2. **联合两态拟合**：用每个 $(z,b)$ 的 `(t_sep,t_ins)` 窗口数据做参数 $(c_0,c_1,\Delta E)$ 的协方差加权拟合；输出逐样本 $c_0$、拟合质量、有效秩、样本秩与状态。若设计矩阵秩不足、样本不足或 $\chi^2$ 异常，状态标为不可辨识，不应用伪逆硬凑参数。

选择窗口还要通过 **C2 SNR horizon**：$C_2$ 进入噪声区后，$C_3/C_2$ 的误差按 $1/|C_2|$ 放大，任何“平台”都可能是噪声放大；`select_plateau_window` 取 $C_2$ 仍满足最小信噪比的最大 $t_{\mathrm{sep}}$ 作为窗口上界，并可用 ratio 误差增长门控。窗口选择应由分母/误差数据决定，不能按 ratio 自身显著性挑最优窗口，否则会产生 look-elsewhere 偏差 [4,27]。

**常见陷阱（来自 PyQCD 实际诊断经验）**：

- 把 $t_{\mathrm{sep}}$ 从 10 扩到 16 时，重叠的 $(t_{\mathrm{sep}},t_{\mathrm{ins}})$ 数据应逐位不变；若复现检查同时改了 C2 拟合区间上下界，得到的差异是假差异。
- 在固定插入时间下 $B_{00}$ 与 $B_{01}$ 强相关，必须报告相应物理组合或平台判据；不能用单参数显著性替代平台证据。
- $N_c$ 个组态的 delete-one 副本协方差秩最多 $N_c-1$；10 组态、7 参数联合拟合容易秩亏，`chi2/dof` 小不等于参数被约束。
- 样本轴与 observable 轴重排（如把 `(nconf,Nobs,Nmom)` 直接 reshape）会让误差复算“看似通过”；应用 `moveaxis(0,-1)` 后检查 `|mean(JK)-R|/err` 应在噪声内。
- 插入时间超过 $t_{\mathrm{sep}}$ 的位置按约定写 NaN；审计器必须从产物轴元数据推导有效范围，不能按固定轴长猜。

### 5.6 统计重采样：delete-one jackknife 的逐步推导

#### 5.6.1 中心估计量

对固定观测量 $o$（可为 $(z,b,\text{component},\dots)$ 组合），设组态索引 $c=1,\dots,N$，定义（为简洁先省略源平均，代码在源分辨版本中把 $C_2O$ 与 $C_2$ 的源平均保留）：

$$
C_3=\frac1N\sum_{c=1}^N \mathcal C_{3,c},\qquad
C_2=\frac1N\sum_{c=1}^N C_{2,c},\qquad
R=\frac{C_3}{C_2},
$$

其中 $\mathcal C_{3,c}$ 可以是逐组态的 $C_2O$ 或真空扣除后的协方差贡献；在源分辨版本中，先按 5.3.2 节对源平均，再按组态做同样运算。代码 `covariance_ratio_estimator` 用 `sum_o`、`sum_c`、`oc_mean_source` 等数组一次算出中心量与全部 leave-one-out 量，返回 `(c3_central, c2_central, jk_mean, jk_bias_corrected, error_real, error_imag)`（可选第 7 项 `ratio_jackknife`）[21]。

#### 5.6.2 Leave-one-out 公式

记

$$
S_{\mathcal O}=\sum_c O_c,\qquad
S_2=\sum_c C_{2,c},\qquad
S_{O2}=\sum_c O_c C_{2,c},
\qquad
S_{OO2}=\sum_c O_c^2.
$$

剔除组态 $k$ 后（$N_-=N-1$）：

$$
O^{(-k)}=\frac{S_{\mathcal O}-O_k}{N_-},
\qquad
C_2^{(-k)}=\frac{S_2-C_{2,k}}{N_-},
$$

$$
(C_2O)^{(-k)}=\frac{S_{O2}-O_kC_{2,k}}{N_-},
\qquad
C_3^{(-k)}=(C_2O)^{(-k)}-O^{(-k)}C_2^{(-k)}.
$$

对源分辨估计量也完全同理：$S_{\mathcal O}$ 等是所有组态和源的相应和，代码将 `own_oc`、`own_o_times_total_c`、`total_o_times_own_c` 等展开成等价公式；其核心就是“从总和减去被剔组态的 own 项再除 $N-1$”。然后

$$
R^{(-k)}=\frac{C_3^{(-k)}}{C_2^{(-k)}}.
$$

#### 5.6.3 Jackknife 均值、误差与偏差修正

标准 delete-one jackknife 统计量为

$$
\bar R_{\mathrm{JK}}=\frac1N\sum_{k=1}^N R^{(-k)},
$$

$$
\sigma_{\operatorname{Re}R}
=\sqrt{\frac{N-1}{N}\sum_{k=1}^N
\left(\operatorname{Re}R^{(-k)}-\operatorname{Re}\bar R_{\mathrm{JK}}\right)^2},
$$

$$
\sigma_{\operatorname{Im}R}
=\sqrt{\frac{N-1}{N}\sum_{k=1}^N
\left(\operatorname{Im}R^{(-k)}-\operatorname{Im}\bar R_{\mathrm{JK}}\right)^2},
$$

$$
R_{\mathrm{BC}}=N\,R-(N-1)\bar R_{\mathrm{JK}}.
$$

实部和虚部的误差分开保存；协方差必须从同一组 delete-one 复制品构造（`store_jackknife_samples=True` 输出末尾的 `nconf` 轴），不能实/虚独立造样本。`do_jackknife=False` 时误差与 jackknife 均值必须显式写 NaN，不能留下 0 误差伪装成高精度；jackknife 至少需要 $N\ge2$。代码在中心或 jackknife 分母 $C_2$ 为零/非有限时抛 `FloatingPointError`，不静默输出 inf [21]。

#### 5.6.4 Bootstrap 与索引纪律

非 jackknife 路径（旧 TMD ratio 工作流）使用 bootstrap 重采样数 `bootstrap_samples`（默认 200；生产需显式提高并记录）。`Nsample`（重采样副本轴）不能与 `Nconf`（原始组态数）混同；bootstrap 样本必须保留共享组态索引，使 $C_2$、$O$、ratio 与后续 Fourier/CS/拟合在同一个重采样副本中进行。`calculate_gradient_flow_tmd_ratios_from_configurations` 将 `conf_ids` 转为固定顺序并写入 `input_index_sha256`，`source_resolved_c2=True` 与 `input_index_schema` 供后续跨 `z,b,tsep` 对齐审计；任何重排、source 轴缺失或跨组态无序堆叠都应报错，不得隐式广播或补零 [4,21]。

### 5.7 误差传播到裸矩阵元与状态

从 ratio 到 $c_0$ 的拟合在每个重采样副本上独立进行；拟合协方差、SVD 截断、$\chi^2/dof$、有效秩、样本秩和平台状态随 $c_0$ 一起保存。若某 $(z,b)$ 的协方差奇异、样本数不足或设计矩阵不可识别，应输出 `statistically_unidentifiable` 或相应失败状态，不能静默用最小范数伪逆得到看似有限的参数。对前向 TMD 分析，还要确保只有正纵向动量、至少两个样本的 `c0_plateau` 且状态可辨识时才能进入准 TMD/PDF 提取；该数据状态门只证明输入可追溯，仍不证明 soft/rapidity 与连续极限闭合 [4,27]。


---

### 5.8 算法形式：断连三点、比值与 delete-one jackknife

**本算法变量说明**：

- 输入/索引：`conf_ids` 为组态 ID 显式顺序（$c=1,\dots,N_c$ 为其位置索引）；`tseps` 为源–汇分离列表（$t_{\rm sep}$）；`b_values` 为显式 $b_\perp$ 网格；`denominator_mode` 取 `complex` 或 `real`；源时索引 $s=1,\dots,N_s$；`channel`、`direction`、`insertion`、`momentum` 对应 OPE/ratio 轴的通道、方向、插入时间与动量标签。
- 逐源中间量：$C_{2,c,s}$ 为组态 $c$、源 $s$ 的两点函数；$O_{c,s}$ 为按相对时间平移到插入时间的胶子 OPE 切片；$\overline{C_2O}_s$、$\overline{C_2}_s$、$\overline{O}_s$ 分别为固定源 $s$ 的组态平均；$C_{3,s}$ 为该源真空扣除后的协方差。
- 比值量：$C_3$ 为源平均后的 $C_3$；$C_2$ 为组态和源平均的两点；$C_2^{\rm den}$ 为按 `denominator_mode` 选出的分母；$R=C_3/C_2^{\rm den}$（复数）。
- Jackknife 量：$R^{(-k)}$ 为剔除组态 $k$ 后的 ratio；$\bar R_{\rm JK}$ 为 $N_c$ 个 $R^{(-k)}$ 的均值；$\sigma_{\operatorname{Re}R}$、$\sigma_{\operatorname{Im}R}$ 为实/虚部标准误；$R_{\rm BC}=N_cR-(N_c-1)\bar R_{\rm JK}$ 为偏差修正值；未启用 jackknife 时这些字段写 `NaN`。
- 审计字段：`input_index_sha256` 为 `conf_ids` 的确定性哈希；`source_resolved_c2=True` 表示保留源轴；`insertion>tsep` 槽按约定写 `NaN`。

**算法 5.1（固定源时的 $C_3$、ratio 与 delete-one jackknife）**

输入：逐组态 OPE、源分辨 $C_2$（`nopol`/`pol35`）、`conf_ids`、`tseps`、`b_values`、分母模式；输出：ratio、中心量、JK 样本/误差与状态。

1. 检查 `conf_ids` 非空、不重复、显式顺序；堆叠逐组态数组；验证 OPE/C2 shape、source 轴长度、dtype/finite、极化身份；若 C2 缺少 source 轴则拒绝而不是广播。
2. 对每个 `channel`、`direction`、`tsep`、`insertion`、`momentum` 构造相对时间切片：
    1. 对每个源时 $s$，取 $C_{2,c,s}(t_{\mathrm{sep}})$ 与按相对时间平移后的 $O_{c,s}(t_{\mathrm{ins}})$。
    2. 计算 $\overline{C_2O}_s=N_c^{-1}\sum_c C_{2,c,s}O_{c,s}$、$\overline{C_2}_s=N_c^{-1}\sum_c C_{2,c,s}$、$\overline{O}_s=N_c^{-1}\sum_c O_{c,s}$。
    3. 令 $C_{3,s}\leftarrow\overline{C_2O}_s-\overline{C_2}_s\overline{O}_s$；若 $N_c=1$ 则恒等为零，标记不可用。
    4. 令 $C_3\leftarrow N_s^{-1}\sum_s C_{3,s}$，$C_2\leftarrow(N_cN_s)^{-1}\sum_{c,s}C_{2,c,s}$。
3. 令 $C_2^{\mathrm{den}}$ 按 `denominator_mode` 取 $C_2$ 或 $\operatorname{Re}C_2$；检查非零与非有限；令 $R\leftarrow C_3/C_2^{\mathrm{den}}$（不提前取实部/虚部）。
4. 若启用 delete-one jackknife：
    1. 对 $k=1,\dots,N_c$，从总和中剔除组态 $k$，重算 $C_3^{(-k)}$ 与 $C_2^{(-k)}$，令 $R^{(-k)}\leftarrow C_3^{(-k)}/C_2^{(-k)}$。
    2. 计算 $\bar R_{\mathrm{JK}}=N_c^{-1}\sum_kR^{(-k)}$。
    3. 计算 $\sigma_{\operatorname{Re}R}=\sqrt{\frac{N_c-1}{N_c}\sum_k(\operatorname{Re}R^{(-k)}-\operatorname{Re}\bar R_{\mathrm{JK}})^2}$，虚部同理；偏差修正为 $R_{\mathrm{BC}}=N_cR-(N_c-1)\bar R_{\mathrm{JK}}$。
    4. 若未启用 JK，则均值/误差/偏差字段写 NaN。
5. 只对约定无效的 `insertion>tsep` 槽位写 NaN；保存 `conf_ids`、`input_index_sha256`、`source_resolved_c2`、分母模式与状态 metadata。
6. 对螺旋度物理投影，最终计算 $R_H^{\mathrm{phys}}=\operatorname{Re}[-iR_H]=\operatorname{Im}R_H$；非极化按 even/combined/Re 约定输出。
7. 返回 ratio、JK 样本/误差/中心量与状态。

此算法与 [21,27] 的估计量/轴约定一致；平台与拟合步骤见 5.5 节。

---

## 6. 重整化 I：非定域胶子双局域的 UV 结构与梯度流方案

### 6.1 逻辑图：从流化裸场到端点/短距/非微扰方案

```mermaid
mindmap
  root((梯度流重整化逻辑))
    紫外问题
      Wilson线线性自能
      端点顶点修正
      张量混合T S T-S
      短距对数
      z到0退化
    小流时间展开
      O_GF = sum C_k O_MS
      辅助场h_v
      L_h = hbar i v·D h
      传播子给Wilson线
      F平行垂直与垂直垂直
      J平行垂直与J垂直垂直
      端点系数相乘
    一圈系数
      L_tau = ln 2 mu² t exp gammaE
      c_par = 1 + O as²
      c_perp = 1 + as CA L_tau
      delta_m = -as CA sqrt 2pi/t
      line = exp -delta_m z
      高斯积分校验
    端点因子
      Z_U = kappa² line 除 c_perp²
      Z_H = kappa² line 除 c_par c_perp
      T_U与S_U先换再减
      H dual交换端点类型
      T_H减S_H为物理
      T_H加S_H为诊断
      z0 spin2转换
    接受与边界
      kappa_F独立验证
      窗口mask全True
      helicity_physical
      z0 spin2_local
      endpoint_order 1或2
      自然尺度Ltau=0
      SFTX与端点转换不同
      两圈端点不是两圈LaMET
```

### 6.2 非定域 Wilson 线算符的 UV 结构

考虑一个沿空间 $z$ 方向的双局域算符 $F_{\mu\nu}(z)WF_{\rho\sigma}(0)W^\dagger$。即使场强本身是复合算符，仍有以下 UV 来源：

1. **Wilson 线自能**：沿线的胶子交换给出一条线性正比于 $|z|$ 的指数因子；在坐标空间表现为 $e^{\delta m_A|z|}$ 型线质量（不同文献对 $\delta m_A$ 取反号）。
2. **端点发散**：场强插入与 Wilson 线相接的端点有自身顶点修正；当 $z\to0$ 时 Wilson 线退化，端点的短距对数变为局域算符的短距 OPE。
3. **顶角与张量混合**：带指标 $\mu\nu$ 的场强在 Wilson 线方向 $v$ 附近分为平行/垂直两类，产生不同的匹配因子；不同 Lorentz 投影（$T,S,T-S$ 等）在短距 OPE 中可能与局域算符混合。
4. **短距 Wilson 线**：$z$ 小但非零时，Wilson 线自身短距行为产生对数项，必须在 matching/ratio 方案中明确处理。

直接说“做了梯度流就自动重整化”是不准确的：正流时间使流化场光滑，使流化**局域**规范不变算符在 $t_f>0$ 有限；但一个带有限长度 Wilson 线的非局域算符仍定义在流方案中，必须与小流时间展开的端点/线质量/短距系数一起转换到 $\overline{\mathrm{MS}}$ 或其他方案。否则改变 $t_f$ 同时改变 UV scheme、Wilson 线自能和短距 OPE 系数，不能把流时扫描解释为纯“降噪” [1,13,28,29]。

### 6.3 小流时间展开与辅助场推导

#### 6.3.1 小流时间展开

在流时间 $t_f$ 足够小、但格距满足 $a^2/t_f\ll1$ 且不吞没物理分离时，流化算符可按未流化算符展开：

$$
\mathcal O^{\mathrm{GF}}(t_f,z)
=\sum_k C_k(t_f,\mu,z)\,\mathcal O_k^{\mathrm{MSbar}}(z;\mu)
+\mathcal O(t_f),
$$

其中 $O(t_f)$ 包含高维算符、$t_f/z^2$、$t_f\Lambda_{\mathrm{QCD}}^2$ 修正。对流化规范场正流时间的有限性定理保证流化局域算符无需额外 UV 减除；非局域算符的额外 Wilson 线结构则由端点/线质量因子处理 [11,12,30,31]。

#### 6.3.2 辅助场表示

把 Wilson 线写成沿空间类方向 $v$ 的一维伴随辅助场 $h_v$ 的传播子。取

$$
\mathcal L_h=\bar h_v(x)\,(i v\cdot D)h_v(x),
\qquad v\cdot D=v^\mu(\partial_\mu+[A_\mu,\cdot]).
$$

其运动方程与一维路径有序传播子给出

$$
\langle h_v(x)\bar h_v(0)\rangle
=\mathcal P\exp\!\left(ig\int_0^\infty ds\,v^\mu A_\mu^a(0+sv)(T_{\mathrm{adj}}^a)\right)
\equiv W_v(x,0)\,\theta(v\cdot x),
$$

（积分上限与 $\theta$ 依赖时间排序；具体方向可由 $v\to -v$ 翻转）。按路径有序指数展开第一、二阶项可以看到：

- 零阶为单位阵；
- 一阶项是沿直线的 $A_\mu$ 积分；
- 二阶项给出 $T^aT^b$ 路径排序乘积，正好对应 Wilson 线的离散/连续定义。

因此把 $h_v$ 积分掉后，非局域 Wilson 线的重整化可以化为两个局域 current 的重整化，接头处由辅助场线质量补偿。

#### 6.3.3 平行/垂直分解与局域 current

相对 Wilson 线方向 $v$，定义投影

$$
g_\parallel^{\mu\nu}=\frac{v^\mu v^\nu}{v^2},
\qquad
g_\perp^{\mu\nu}=g^{\mu\nu}-g_\parallel^{\mu\nu},
$$

$$
F_{\parallel\perp}^{\mu\nu}
=g_\parallel^{\mu\alpha}g_\perp^{\nu\beta}F_{\alpha\beta},
\qquad
F_{\perp\perp}^{\mu\nu}
=g_\perp^{\mu\alpha}g_\perp^{\nu\beta}F_{\alpha\beta}.
$$

对 $v\parallel z$：

- $F_{\parallel\perp}$ 含一个 $z$ 指标：$F_{zt},F_{zx},F_{zy}$（按反对称性 $F_{tz}=-F_{zt}$ 等）；
- $F_{\perp\perp}$ 两个指标都在横向/时间子空间：$F_{tx},F_{ty},F_{xy}$（以及其反对称）。

定义局域 current

$$
J_{\parallel\perp}^{\mu\nu}=gF_{\parallel\perp}^{\mu\nu}h_v,
\qquad
J_{\perp\perp}^{\mu\nu}=gF_{\perp\perp}^{\mu\nu}h_v.
$$

二者在流方案中的短距匹配分别写成

$$
J_i^{\mathrm{GF,R}}(t_f,x)
=c_i(t_f,\mu)\,J_i^{\mathrm{MSbar}}(x,\mu)+\mathcal O(t_f),
\qquad i\in\{\parallel\perp,\perp\perp\}.
$$

#### 6.3.4 一圈匹配系数与线质量

令

$$
L_\tau(\mu)\equiv\ln\!\left(2\mu^2t_f e^{\gamma_E}\right),
\qquad [t_f]={\mathrm{GeV}}^{-2}.
$$

在 SU(3)（$C_A=3$）的一圈计算中得到 [1,22,32,33]：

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

说明其结构：

- $c_{\parallel\perp}$ 的一圈系数为零；$c_{\perp\perp}$ 的一圈对数来自顶点/场强 current 在流方案与 $\overline{\mathrm{MS}}$ 之间的 UV 差异，$L_\tau$ 中的 $\mu$ 与 $t_f$ 依赖来自匹配尺度归一；
- $\delta m_A$ 的量纲为 $[1/\sqrt{t_f}]=1$；在只有流尺度 $\sqrt{t_f}$ 的一阶微扰计算中，线性发散只能以 $1/\sqrt{t_f}$ 形式出现，系数包含 $C_A$ 与 $\sqrt{2\pi}$；符号约定与 $\mathcal O^{\mathrm{GF}}$ 的定义方向相关，必须与指数因子保持一致。

**符号约定核对**：PyQCD `_gradient_flow_quasi.coefficients` 返回上式 $\delta m_A$（负值），`match_one` 中乘

$$
\texttt{line}(z)=\exp\!\left(-\delta m_A\,|z_{\mathrm{GeV^{-1}}}|\right)
=\exp\!\left(+\frac{\alpha_s C_A}{4\pi}
\sqrt{\frac{2\pi}{t_f}}\,|z|\right).
$$

若按另一文献把 $\delta m_A$ 定义成反号，则线质量因子和 bilocal 公式需同步改成 $e^{+\delta m'|z|}$；不能只改其中一处 [1,23]。

#### 6.3.5 一圈积分结构的量纲与高斯校验

完整的一圈匹配系数需要对外部流场与内部胶子动量做 Feynman 积分，结果已被 Brambilla–Wang 等文献给出 [1,32,33]。这里给出可自行复核的积分结构，帮助理解为什么结果必然形如 $L_\tau$ 与 $t_f^{-1/2}$：

1. **局部 current 的一圈顶点/波函数修正**：在流方案中，流场内线传播子带有高斯因子 $e^{-2t_f k^2}$，而 ${\mathrm{MSbar}}$ 对照计算没有该因子；在共同 IR 正则化下，二者 IR 极点相同，差值只含 UV 有限部分：
   $$
   \int_0^{\infty}\frac{dk}{k}\,
   \frac{1}{k^2}\left[\cdots\right]
   \sim \ln\!\left(\mu\sqrt{2t_f e^{\gamma_E}}\right)
   =\frac12\ln\!\left(2\mu^2t_f e^{\gamma_E}\right)
   =\frac12 L_\tau(\mu).
   $$
   经过 $C_A$ 与 $4\pi$ 归一后即得到
   $c_{\perp\perp}=1+\frac{\alpha_s C_A}{4\pi}L_\tau+\cdots$；
   $c_{\parallel\perp}$ 在同阶无此对数，故 $1+\mathcal O(\alpha_s^2)$。
2. **Wilson 线自能/线质量**：辅助场自能的一圈修正对横向动量做积分，其流高斯截断带来一个基本积分：
   $$
   \int_0^\infty dk\,e^{-2t_f k^2}
   =\frac{\sqrt{\pi}}{2\sqrt{2t_f}}.
   $$
   这给出量纲上唯一允许的 $1/\sqrt{t_f}$ 依赖；再乘上一圈自能的色因子 $C_A$、$1/(4\pi)$ 归一以及 Feynman 参数积分产生的剩余常数后，文献结果写成
   $$
   \delta m_A(t_f)
   =-\frac{\alpha_sC_A}{4\pi}
   \sqrt{\frac{2\pi}{t_f}}+\mathcal O(\alpha_s^2).
   $$
   这里高斯积分本身给出 $\sqrt{\pi/8t_f}$ 型因子，最终 $\sqrt{2\pi/t_f}$ 的系数来自完整的一圈自能/顶点积分与 $1/(4\pi)$ 归一；不能只凭量纲猜出该常数。它说明线质量不是任意拟合参数，而是一圈自能 + 流高斯的必然结构；两圈项则来自更高阶自能/顶点图，必须另算（见两圈端点系数入口）[1,14]。
3. **端点相乘**：辅助场把 Wilson 线化为传播子后，$z\ne0$ 的两端顶点修正独立相乘，因此出现 $c_i c_j$ 与指数 $e^{\delta m|z|}$；这正是 6.3.6 节双局域公式的来源。$z=0$ 时两端重合，需改用局域算符的短距转换，不能用上述端点相乘外推。

注意：上述是“积分结构 + 文献系数”的推导校验，不是从头重算完整一圈 Feynman 图；正式使用前仍应核对 $\alpha_s$ 口径、$C_A$、$\hbar c$ 和符号约定 [1,23]。

#### 6.3.6 从局域 current 到双局域

在辅助场表示下，两个不同位置的局域 current 之间除了已被线质量吸收的自能外不再产生新的 UV 发散；端点 matching 系数直接相乘：

$$
\mathcal O_{ij}^{\mathrm{GF,R}}(t_f,z)
=e^{\delta m_A(t_f)|z|}\,
c_i(t_f,\mu)c_j(t_f,\mu)\,
\mathcal O_{ij}^{\mathrm{MSbar}}(z;\mu)
+\mathcal O(t_f).
$$

取逆变换：

$$
\boxed{
\mathcal O_{ij}^{\mathrm{MSbar}}(z;\mu)
=\frac{e^{-\delta m_A(t_f)|z|}}
{c_i(t_f,\mu)c_j(t_f,\mu)}
\,\mathcal O_{ij}^{\mathrm{GF,R}}(t_f,z)
+\mathcal O(t_f).}
$$

这里的 $\mathcal O_{ij}^{\mathrm{GF,R}}$ 表示已去除流方案局部 UV 的流化算符；实际格点数据是裸流化 $O^{\mathrm{GF}}$ 时，需把 $Z_{ij}$ 与 $\kappa_F^2$ 合并到 conversion 中，并在 metadata 中分开记录绝对归一与端点转换状态 [3,23]。

### 6.4 非极化与螺旋度的端点因子

#### 6.4.1 非极化：两个端点都是 $F_{\perp\perp}$

对 $v\parallel z$，$F_{tx},F_{ty},F_{xy}$ 都不含 $z$ 指标，均为 $F_{\perp\perp}$ 类型。因此 $T_U=U_{tx}^E+U_{ty}^E$ 与 $S_U=2U_{xy}^E$ 的每个端点匹配系数都是 $c_{\perp\perp}$，两项共用

$$
\boxed{
Z_U(t_f,z;\mu)=\kappa_F^2\,
\frac{e^{-\delta m_A|z|}}
{c_{\perp\perp}^2(t_f,\mu)}.}
$$

于是

$$
T_U^{\mathrm{MSbar}}=Z_U T_U^{\mathrm{GF}},\qquad
S_U^{\mathrm{MSbar}}=Z_U S_U^{\mathrm{GF}},
\qquad
\mathcal O_U^{\mathrm{MSbar}}=Z_U(T_U^{\mathrm{GF}}-S_U^{\mathrm{GF}}).
$$

建议先分别转换 $T_U,S_U$ 再相减，保留三数组以检查张量恒等式和 $\kappa_F$ 作用；因为 $Z_U$ 与 $z$ 的符号无关（只依赖 $|z|$），它也可以与 even 投影交换，但生产分析推荐在逐组态/逐方向阶段先乘 [1,23]。展开到一圈：

$$
\frac{1}{c_{\perp\perp}^2}
=1-2\frac{\alpha_s C_A}{4\pi}L_\tau
+\mathcal O(\alpha_s^2).
$$

#### 6.4.2 螺旋度：dual 交换端点类型

螺旋度 primitive 是 $H_{\mu\nu}=F_{\mu\nu}W\widetilde F_{\mu\nu}$。由 3.2 节：

- $H_{tx}=F_{tx}W\widetilde F_{tx}$：第一端 $F_{tx}$ 属于 $F_{\perp\perp}$；$\widetilde F_{tx}=-F_{yz}$ 属于 $F_{\parallel\perp}$；
- $H_{ty}=F_{ty}W\widetilde F_{ty}$：$\widetilde F_{ty}=-F_{zx}$ 属于 $F_{\parallel\perp}$；
- $H_{xy}=F_{xy}W\widetilde F_{xy}$：$\widetilde F_{xy}=F_{zt}$ 属于 $F_{\parallel\perp}$。

所以每个螺旋度 primitive 的匹配系数都是 $c_{\perp\perp}c_{\parallel\perp}$，而不是 $c_{\perp\perp}^2$ 或 $c_{\parallel\perp}^2$：

$$
H_{\mu\nu}^{\mathrm{MSbar}}(z)
=\frac{e^{-\delta m_A|z|}}
{c_{\parallel\perp}c_{\perp\perp}}
H_{\mu\nu}^{\mathrm{GF,R}}(z).
$$

定义

$$
\boxed{
Z_H(t_f,z;\mu)=\kappa_F^2\,
\frac{e^{-\delta m_A|z|}}
{c_{\parallel\perp}(t_f,\mu)c_{\perp\perp}(t_f,\mu)}.}
$$

物理螺旋度目标（$T_H-S_H$，odd $z$）的 conversion 为

$$
\mathcal O_{H,\mathrm{odd}}^{\mathrm{MSbar}}
=Z_H\left[(T_H-S_H)^{\mathrm{GF}}(+z)
-(T_H-S_H)^{\mathrm{GF}}(-z)\right]
+\mathcal O(t_f).
$$

**严格限定**：Brambilla–Wang 直接给出的局域 current 系数是 $c_{\parallel\perp},c_{\perp\perp}$ 以及 $C_{\parallel\perp}=c_{\parallel\perp}^2,C_{\perp\perp}=c_{\perp\perp}^2$；Euclidean 螺旋度双局域的完整 partonic 两圈/独立计算与该端点因子化假设仍需独立检验，特别是 dual 与 flow matching 的可交换性、Euclidean 相位/张量混合。因此在当前证据等级中 $Z_H$ 是候选端点因子化一圈转换，不是已完全验证的螺旋度全阶方案；旧 $T_H+S_H$ 只是诊断，不能通过乘以某个整体常数变成 $T_H-S_H$ [1,20,22]。

### 6.5 $z=0$ 局域 spin-2 转换与策略

当 $z=0$ 时 Wilson 线退化，非局域端点因子公式（含 $e^{-\delta m\lvert z\rvert}$ 与 $1/c^2$ 的端点组合）不再适用；若把 $z=0$ 直接送入同一条非局域转换，会产生非物理的外推。PyQCD 因此把 $z=0$ 作为显式策略：

1. `z0_policy="nan"`（默认）：输出 $z=0$ 位置为 NaN，metadata 标 `nan_fail_closed`。
2. `z0_policy="reject"`：输入含 $z=0$ 立即拒绝。
3. `z0_policy="spin2_local"`：仅对非极化物理组合 $M_{titi}-M_{ijij}$ 的局域点应用局域 spin-2 转换：
   $$
   C_{\mathrm{loc}}(t_f,\mu)
   =1+\frac{\alpha_s C_A}{4\pi}
   \left[\frac{11}{3}\left(\ln(2\mu^2t_f)+\gamma_E\right)+\frac{7}{3}\right]
   +\mathcal O(\alpha_s^2),
   $$
   $$
   R_{\mathrm{loc,MS}}=(2-C_{\mathrm{loc}})\,R_{\mathrm{loc,flow}}.
   $$
   这里 $2-C_{\mathrm{loc}}=1-\frac{\alpha_sC_A}{4\pi}[\frac{11}{3}(\ln(2\mu^2t_f)+\gamma_E)+\frac{7}{3}]$；`local_spin2_coefficients` 返回 $(C_{\mathrm{loc}},2-C_{\mathrm{loc}},t_f)$，代码只将后者用于无极化组合局域点，其他分量仍为 NaN。若存在多个场强 projection，`spin2_local` 优先只作用于无迹连接场 projection（projection index 1，若有两个 projection），不把该系数静默套用于 legacy 未去迹投影。
4. `z0_policy="legacy_endpoint"`：显式复现历史非局域端点外推的 opt-in，仅诊断，不能声明 `physical_acceptance`。

这个策略的核心是：局域 $z=0$ 的短距 OPE 系数必须从局域算符计算或专用 spin-2 公式得到，不能拿非局域公式做 $z\to0$ 插值；而 $z=0$ 归一化又是后续 ratio/自归一常见的分母，必须明确它是局域/matching 输入还是形状归一 [20,23]。

### 6.6 绝对归一化 $\kappa_F$、端点阶数与物理接受门

#### 6.6.1 $\kappa_F$

格点 Clover 场 $F_{\mathrm{code}}$ 与连续 $gF$ 之间由

$$
(gF)_{\mathrm{cont}}=\kappa_F(a,t_f)F_{\mathrm{code}}
$$

联系；双局域算符整体按 $\kappa_F^2$ 缩放。$\kappa_F$ 可由树级格点归一、微扰匹配或独立非微扰验证得到；在没有独立验证时不能默认 $\kappa_F=1$。PyQCD `match_one` 接受可选正数 `kappa_F`，在其存在时施加 $\kappa_F^2$；metadata 记录 `kappa_F_provided`、`absolute_normalization_validated`、`normalization_provenance` 与 `absolute_field_normalization_complete`，从而把“相对形状归一化”和“绝对场归一化”分开 [5,23]。

#### 6.6.2 端点阶数：重求和 vs 严格级数

`match_one(endpoint_order=1)` 使用重求和形式 $1/c_{\perp\perp}^2$、$1/(c_{\parallel\perp}c_{\perp\perp})$；`endpoint_order=2` 使用两圈端点系数的严格级数逆。若某个端点组合写成

$$
\zeta=1+c_1a_s+c_2a_s^2+\mathcal O(a_s^3),
\qquad a_s=\frac{\alpha_s}{4\pi},
$$

则其倒数必须按

$$
\frac1\zeta
=1-c_1a_s+(c_1^2-c_2)a_s^2+\mathcal O(a_s^3)
$$

展开，而不能直接用未截断的有理函数再展开。代码 `_nnlo` 对胶子端点 $U$（垂直–垂直，$2b$）、$H$（混合，$p+b$）、$P$（平行–平行，$2p$）给出 $(c_1,c_2)$，`gluon_endpoint_factor` 返回上述严格逆；`match_one` 的 `endpoint_order=2` 调用它。注意：

- `endpoint_order=2` 是**端点/局域归一化的两圈入口**，不包含两圈 LaMET 匹配核；
- 重求和（order=1）与严格级数（order=2）在 $O(a_s^2)$ 有差，不能把两者混在同一张表或同一拟合中；
- 两圈 $D_\Gamma$ 局域归一化与端点系数使用同一 $L_f=\ln(2\mu^2t_f)+\gamma_E$ 口径，但所引用的 $\hbar c$ 常数必须与端点/匹配一致 [14,15,23]。

#### 6.6.3 物理接受门

`match_one(..., physical_acceptance=True)` 不是自动执行物理近似，而是要求调用者满足并声明：

- 显式 `kappa_F` 且 `absolute_normalization_validated=True`，提供非空 `normalization_provenance`；
- 显式且全 True 的 `window_mask`（流窗/有效域）；
- `helicity_mode="helicity_physical"`（不是 legacy plus）；
- `z0_policy="spin2_local"`（不是 legacy endpoint）；
- 输入为有限复数、形状为六轴且 component 至少 3，按合法策略完成转换。

即便这些条件都满足，metadata 仍写 `light_cone_matching="not_applied"`，所以不能据此声称完整光锥 TMD 匹配或物理方案闭合 [23]。

### 6.7 流时窗口、自然尺度与 SFTX 的进一步区分

#### 6.7.1 自然尺度

定义

$$
\mu_\tau=\frac{e^{-\gamma_E/2}}{\sqrt{2t_f}},
\qquad
\ln\!\left(2\mu_\tau^2t_f e^{\gamma_E}\right)=0.
$$

在 $\mu=\mu_\tau$ 处一圈显式对数 $L_\tau$ 消失，但线质量 $e^{-\delta m_A|z|}$ 与 $c_{\perp\perp}$ 的两圈/常数部分仍然存在；此外实验/格点分析通常要用统一的 $\mu$（如 $2$ GeV）比较不同流时/矩阵元，需从 $\mu_\tau$ 演化回统一 $\mu$。因此“在自然尺度 $L_\tau=0$”只是简化一圈表达式，不是免除 matching/尺度演化的理由 [1,22]。

#### 6.7.2 SFTX 与端点转换的区别

PyQCD 另有局域算符的 SFTX 一圈系数（`sftx_gluon_matching_coeff`）：

$$
O_{\mathrm{MSbar}}(\mu)
=\left[1+\frac{\alpha_s(\mu)}{4\pi}c(t_f,\mu)\right]O_{\mathrm{flow}}(t_f),
\qquad
c(t_f,\mu)=2b_0\left[\ln(2\mu^2t_f)+\gamma_E\right],
\qquad
b_0=11-\frac{2}{3}N_f.
$$

这个系数用于局域算符（如流能量/能动张量类）的小流时间展开；它**不是**非定域 Wilson 线的端点系数 $c_{\parallel\perp}/c_{\perp\perp}$，也不是 LaMET 匹配核 $g(\xi)$。完整推导/数据链中必须按对象分别标记：局域 SFTX、非定域端点转换、短距 $Z_R$/hybrid、soft/rapidity SDR、光锥匹配 $C$，不能把同一 $\alpha_s$ 或同一对数项混在一起重复乘 [1,14,16]。

#### 6.7.3 数值示例（按公式独立计算，不是模拟数据）

取一组示例参数（仅用于验证公式/单位换算）：$a=0.0775$ fm、$\hat\tau=0.5$、$\mu=2.0$ GeV、$\alpha_s=0.25$、$C_A=3$、$|z|/a=2$、$\kappa_F=1$。

1. 流时间物理单位：
   $$
   t_f=\hat\tau(a\cdot5.067730716)^2
   =0.5\times(0.0775\times5.067730716)^2
   \approx 0.0771259\ {\mathrm{GeV}}^{-2}.
   $$
2. 流对数：
   $$
   L_\tau=\ln(2\mu^2t_f e^{\gamma_E})
   \approx 0.0943416.
   $$
3. 端点系数：
   $$
   c_{\parallel\perp}=1,\qquad
   c_{\perp\perp}=1+\frac{0.25\times3}{4\pi}L_\tau
   \approx 1.0056306.
   $$
4. 线质量：
   $$
   \delta m_A
   =-\frac{0.25\times3}{4\pi}\sqrt{\frac{2\pi}{0.0771259}}
   \approx -0.538693\ {\mathrm{GeV}}.
   $$
5. $|z|=2a=0.155$ fm 换算 $|z|=0.785498$ GeV$^{-1}$；线因子
   $$
   e^{-\delta m_A|z|}
   =e^{0.538693\times0.785498}
   \approx 1.526751.
   $$
6. 端点因子（$\kappa_F=1$）：
   $$
   Z_U=\frac{e^{-\delta m_A|z|}}{c_{\perp\perp}^2}
   \approx \frac{1.526751}{1.0056306^2}
   \approx 1.509702,
   $$
   $$
   Z_H=\frac{e^{-\delta m_A|z|}}{c_{\parallel\perp}c_{\perp\perp}}
   \approx 1.518203.
   $$
7. 自然尺度 $\mu_\tau=e^{-\gamma_E/2}/\sqrt{2t_f}\approx 1.90785$ GeV；它使 $L_\tau(\mu_\tau)=0$，与上面 $\mu=2$ GeV 的 $L_\tau\approx0.0943$ 不同。

这组数字可用于检查代码单位换算、指数符号和 $Z_U/Z_H$ 公式；它们不是任何真实组态上的矩阵元结果，也不说明 $\kappa_F=1$ 已经验证 [1,23]。

---

### 6.8 算法形式：有限流端点转换（`match_one`）

**本算法变量说明**：

- 输入数组与参数：输入是六轴 OPE 数组，轴为 `(projection, channel, orientation, component, z, t)`；`tau` 对应 $\hat\tau$；`a_fm` 为 fm 格距；`mu_gev` 为 $\mu$（GeV）；`alpha_s` 为 $\alpha_s$；`z0_policy`、`helicity_mode`、`endpoint_order`、`legacy_z0`、`legacy_plus_combined` 为转换策略标志；`window_mask` 为流窗布尔掩码；`kappa_F` 为绝对场归一。
- 中间物理量：$t_f=\hat\tau(a_{\rm fm}\mathrm{GEV\_FM})^2$；$L_\tau=\ln(2\mu^2t_fe^{\gamma_E})$；$c_{\parallel\perp}$、$c_{\perp\perp}$ 为端点系数；$\delta m_A$ 为线质量；$f_U=\kappa_F^2/c_{\perp\perp}^2$（省略 $fs$）与 $f_H=\kappa_F^2/(c_{\parallel\perp}c_{\perp\perp})$；$z_{\rm GeV^{-1}}=n_za_{\rm fm}\mathrm{GEV\_FM}$；$\text{line}(z)=\exp(-\delta m_Az_{\rm GeV^{-1}})$。
- 接受门与输出字段：`physical_acceptance` 为物理接受声明；`scheme_conversion` 记录端点阶数/是否含 $\kappa_F$；`window_valid`、`window` 记录掩码状态；`z0_status` 记录 $z=0$ 处理（`nan_fail_closed`/`spin2_local_unpolarized_combined`/legacy）；`helicity_status` 记录物理差或 legacy 和；`light_cone_matching="not_applied"` 表示未做光锥匹配。`matched` 为同形 complex128 输出。

**算法 6.1（从六轴流化 OPE 到端点转换结果与 metadata）**

输入：六轴 OPE 数组、`tau`、`a_fm`、`mu_gev`、`alpha_s`、策略标志；输出：`matched` 复数数组与 metadata。

1. 规范化 `z0_policy`、`helicity_mode`、`legacy_z0`、`legacy_plus_combined`、`endpoint_order`；检查输入为六维复数数组、`channel=2`、`component>=3`、各轴非空且有限。
2. 若 `physical_acceptance=True`：检查 `kappa_F` 显式且为正、`absolute_normalization_validated=True`、`normalization_provenance` 非空、`window_mask` 显式且全 True、`helicity_mode=helicity_physical`、`z0_policy=spin2_local`；任一不满足则抛出错误。
3. 换算物理流时间 $t_f=\hat\tau(a_{\mathrm{fm}}\,\mathrm{GEV\_FM})^2$；若 $\hat\tau,a_{\mathrm{fm}},\mu\le0$ 或非有限则拒绝。
4. 计算 $L_\tau=\ln(2\mu^2t_fe^{\gamma_E})$、$c_{\parallel\perp}=1$、$c_{\perp\perp}=1+\frac{\alpha_sC_A}{4\pi}L_\tau$、$\delta m_A=-\frac{\alpha_sC_A}{4\pi}\sqrt{\frac{2\pi}{t_f}}$。
5. 若 `endpoint_order=1`：令 $f_U=c_{\perp\perp}^{-2}$、$f_H=(c_{\parallel\perp}c_{\perp\perp})^{-1}$；若 `endpoint_order=2`：用两圈严格级数逆函数 `gluon_endpoint_factor("U"/"H")` 替代；其他阶数拒绝。
6. 令 $z_{\mathrm{GeV^{-1}}}=n_z a_{\mathrm{fm}}\mathrm{GEV\_FM}$，逐 $z$ 乘 line $=\exp(-\delta m_Az_{\mathrm{GeV^{-1}}})$；复制输入为 complex128；若给 `kappa_F` 则乘 $\kappa_F^2$。
7. 对通道因子与 line 做广播相乘；按 `component 1±2` 重建 combined；螺旋度按 `helicity_mode` 取差（物理）或和（legacy 诊断）。
8. 处理 $z=0$：按 `z0_policy` 输出 NaN、拒绝、对非极化局域组合乘 $2-C_{\mathrm{loc}}$，或显式 legacy 标记；若给 `window_mask`，False 位置写 NaN。
9. 写 metadata：`scheme_conversion`、`endpoint_order`、`kappa_F` 与验证状态、`window_valid`、`window`、`physical_acceptance`、`helicity_status`、`z0_status` 与 `light_cone_matching="not_applied"`。
10. 返回 `matched` 与 metadata；不执行 soft/rapidity、Fourier 或 LaMET 匹配。

实现与门控细节见 [14,20,23]。

---

## 7. 重整化 II：自重整化、$Z_R$、短距 OPE、hybrid 与软因子

### 7.1 逻辑图：多种非微扰方案的关系

```mermaid
mindmap
  root((非微扰重整化方案))
    形状归一化
      c0除以z0
      self_renormalize
      首z必须为0
      分母非零有限
      保留复数
      metadata诊断标记
    自重整化比值
      O z 除以 O z_s
      默认z_s为2索引
      噪点放大需自检
    短距OPE与ratio
      L_z = ln mu²z²e2g /4
      局域T S T-S表
      标量C_g0 C_m0
      投影D_T D_S D_T-S
      h_OPE与Z_MSabs
      Z_MSnorm = h_OPE 除 D_A
      zeta_eff
      K_norm与j1 j2
      Z_MS = 1+as CA 5/3 L+3
      C0 = 1+abar 5/6 L+8/3
      旧c0常数3/2 vs 新8/3
      z_eff = min z z_s
    全局Z_R与h_B
      lnZ_R指数参数化
      线性发散k
      质量m0 m2
      对数重求和5CA/3b0
      f1 a f2 a²
      th_hB短距用Z_MS
      长距节点g1到g14
      build_hB按z0归一
      fit_ZR 21参数
      fit_ZR_samples逐副本
    hybrid
      abs z 小于 z_s 用比值
      abs z 大于等于 z_s 用Z_R
      eta_s连续性锚点
      lambda = z_gev P_z
      hR_lambda插值
      尾部l1 lambda^-a1 exp
      hR_x cos或hermitian
      tail none power_exp la_nla
      tmd_renormalize_hybrid仅实数
    soft与SDR
      矩形圈Z_E
      路径+R +T -R -T
      sqrt_Z_E严格正
      h_MSbar一圈参考
      Z_O = h_ref 除 sqrtZE hMS
      h_SDR = target减软 除 Z_O
      soft_function_intrinsic线性R/R0
      proxy_terms与physical_acceptance false
```

### 7.2 自重整化与 $z=0$ 形状归一化

#### 7.2.1 为什么先讨论“自重整化”

对固定横向 $b_\perp$，多个 $z$ 点的裸矩阵元常除以一个短距参考点来消除与 $z$ 无关的整体乘性因子。最常见的两种：

1. **$z=0$ 归一化**：逐样本、逐 $b$ 定义
   $$
   h_R^{(z0)}(z,b;P_z)=\frac{c_0(z,b;P_z)}{c_0(0,b;P_z)}.
   $$
   `self_renormalize(c0)` 对形状 `(Nsample,nz,nb)` 的输入取 `c0[:,0:1,:]` 作分母；要求 $z$ 轴首元素对应 $z=0$、全部有限、分母不为零；保留复数 dtype，返回 `(hR,norm)`，其中 `norm` 是视图。这个归一化的名字虽叫“自重整化”，但它是**形状归一化诊断**：能消除 $z$ 无关乘积因子，却不自动等于完整的 $Z_R(z,a,\mu)$、零动量 hybrid 或 soft/rapidity subtraction；metadata 必须明确写出 [7,24]。
2. **短距参考比值**：
   $$
   R(z,b)=\frac{O(z,b)}{O(z_s,b)}
   $$
   （`self_renormalized_ratio` 默认 $z_s=2$ 索引；注意"索引 2"与物理 fm 距离的对应需按网格/单位明确）。它要求分母 $O(z_s,b)$ 非零且同 $b$ 网格；当 $O(z_s)$ 有噪声或 $z_s$ 落在大 $b$ 时，比值会放大误差。代码不自动检查分母统计质量，调用方须自检 [19]。
3. **$z=0$ 与短距参考不能混为同一方案**：$z=0$ 是局域点，可能需要局域 spin-2/短距 OPE 处理；$z_s$ 是非局域短距点，通常需要与 $Z_R$ 或短距 OPE 配合。二者在误差传播和物理定义上不同。

#### 7.2.2 自归一化对误差的影响

若 $c_0(z)=A(z)X$ 且 $c_0(0)=A(0)X$（$X$ 为与 $z$ 无关的整体因子），则 $h_R^{(z0)}(z)=A(z)/A(0)$ 与 $X$ 无关；但若 $A(0)$ 含统计噪声或与 $A(z)$ 相关，比值误差必须通过共享重采样副本传播，不能把分子分母误差独立相加。对复数通道，$h_R$ 必须保留相位；在取物理实/虚投影之前不能丢掉分母的相位。若 $c_0(0)$ 接近零（如某些大 $b$/动量下信号弱），应标为不可用而不是静默产生大数 [4,21]。

### 7.3 短距局域 OPE、$Z_{\mathrm{MS}}$ 与投影关系

#### 7.3.1 为什么需要短距 OPE

当 $z$ 处于短距区域但非零时，非局域矩阵元可按局域算符展开：

$$
h_A(z,\mu)
=\int_0^1 du\,C_A(u,z^2\mu^2,\alpha_s)\,
\langle O_{\mathrm{local}}^A(u)\rangle_\mu
+\mathcal O(z^2\Lambda_{\mathrm{QCD}}^2),
$$

其中 $A=T,S,T-S$ 等是 Lorentz/极化投影，$C_A$ 是短距系数。局域算符的矩阵元可以用静态/对称投影矩阵元 $X_g,X_\Sigma,Y_g,Y_m$ 表示；匹配系数 $C_g,C_\Sigma,C_g^{(0)},C_m^{(0)}$ 由微扰计算给出。PyQCD 的局域 NLO 表为（$a_s=\alpha_s/(4\pi)$，$L_z=\ln(\mu^2z^2e^{2\gamma_E}/4)$，$z$ 单位 GeV$^{-1}$）[15,34]：

| 投影 | $C_g^{(2)}$ | $C_\Sigma^{(2)}$ |
|---|---|---|
| $T$ | $1+a_s(5L_z+20)$ | $a_s(40-32L_z)/9$ |
| $S$ | $1+a_s(5L_z+12)$ | $a_s(24-32L_z)/9$ |
| $T-S$ | $1+a_s(5L_z+16)$ | $a_s(32-32L_z)/9$ |

标量系数：

$$
C_g^{(0)}=1+a_s C_A\left(\frac92-2L_z\right),
\qquad
C_m^{(0)}=a_sC_F\left(L_z-\frac23\right).
$$

静态张量投影关系：

$$
D_T=\frac23X_g+\frac16Y_g,\qquad
D_S=-\frac23X_g+\frac16Y_g,\qquad
D_{T-S}=\frac43X_g,\qquad
D_{T+S}=\frac13Y_g.
$$

由此得到局域 OPE 矩阵元：

$$
h_T^{\mathrm{OPE}}
=\frac23\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right)
+\frac16 C_g^{(0)}Y_g+2C_m^{(0)}Y_m,
$$

$$
h_S^{\mathrm{OPE}}
=-\frac23\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right)
+\frac16 C_g^{(0)}Y_g+2C_m^{(0)}Y_m,
$$

$$
h_{T-S}^{\mathrm{OPE}}
=\frac43\left(C_g^{(2)}X_g+C_\Sigma^{(2)}X_\Sigma\right).
$$

绝对与归一参照为

$$
Z_{\mathrm{MS}}^{\mathrm{abs}}=h^{\mathrm{OPE}},
\qquad
Z_{\mathrm{MS}}^{\mathrm{norm}}=\frac{h^{\mathrm{OPE}}}{D_A}
\quad(A=T,S,T-S),
$$

其中 $D_A$ 取 $D_T,D_S,D_{T-S}$；因此 $Z_{\mathrm{MS}}^{\mathrm{norm}}=Z_{\mathrm{MS}}^{\mathrm{abs}}/D_A$ 是代数恒等式。局域混合因子由 flowed 投影 $(X_{g,f},Y_{g,f})$ 与 ${\mathrm{MSbar}}$ 投影 $(X_g,Y_g)$ 的比给出：

$$
\zeta_{{\mathrm{eff}},T}=\frac{4X_{g,f}+Y_{g,f}}{4X_g+Y_g},\qquad
\zeta_{{\mathrm{eff}},S}=\frac{-4X_{g,f}+Y_{g,f}}{-4X_g+Y_g},\qquad
\zeta_{{\mathrm{eff}},T-S}=\frac{X_{g,f}}{X_g}.
$$

归一化端点因子

$$
K_{\mathrm{norm}}
=1+a_s(j_1-2b_1)
+a_s^2\left(j_2+3b_1^2-2b_2-2b_1j_1\right),
\qquad
b_1=C_A L_f,
$$

其中 $b_2$ 由两圈端点闭式给出；$j_1,j_2$ 是局域混合 $\zeta_{\mathrm{eff}}=1+a_s j_1+a_s^2j_2$ 的输入，参考材料没有数值闭式，必须由调用方显式提供。$j_1=j_2=0$ 时 $K_{\mathrm{norm}}$ 退化到胶子端点 $U$ 的一圈/两圈因子 [14,15,34]。

#### 7.3.2 $Z_{\mathrm{MS}}(z,\mu)$ 的一圈形式

PyQCD 另给出 $Z_{\mathrm{MS}}$（用于 $Z_R$ 的短距段）：

$$
Z_{\mathrm{MS}}(z_{\mathrm{GeV}},\mu)
=1+\frac{\alpha_s(\mu)C_A}{4\pi}
\left[\frac53\log\!\left(\frac{z_{\mathrm{GeV}}^2\mu^2}{4e^{-2\gamma_E}}\right)+3\right]
+\mathcal O(\alpha_s^2).
$$

由于 $\log(z^2\mu^2/(4e^{-2\gamma_E}))=\log(z^2\mu^2/4)+2\gamma_E=L_z$，可写成

$$
Z_{\mathrm{MS}}(z,\mu)=1+a_s C_A\left(\frac53L_z+3\right)+\mathcal O(a_s^2).
$$

注意 $Z_{\mathrm{MS}}$ 与 7.4 节的 $C_0$ 不是同一个短距对象：$Z_{\mathrm{MS}}$ 的对数/常数组合对应 $Z_R$ 的短距 ${\mathrm{MSbar}}$ 匹配段（$h_B$ 的短距修正），$C_0$ 是胶子 ratio 方案短距系数（用 $\bar\alpha=\alpha_sC_A/(2\pi)$，常数 $8/3$，且 $z=0$ 显式约定为 1）；二者不能互相替代或重复相乘 [15,34,35]。

### 7.4 胶子 ratio 短距系数 $C_0$ 与新旧约定

胶子 ratio scheme 的短距系数（当前实现）为 [15,34]：

$$
C_0(z,\mu;z_s)
=1+\bar\alpha\left[\frac56L_z(z_{\mathrm{eff}})+\frac83\right],
\qquad
\bar\alpha=\frac{\alpha_sC_A}{2\pi},
\qquad
z_{\mathrm{eff}}=\min(|z|,z_s),
$$

$$
L_z(z_{\mathrm{eff}})
=\ln\!\left(\frac{\mu^2z_{\mathrm{eff}}^2e^{2\gamma_E}}4\right),
$$

$z=0$ 时按局域约定 $C_0(0)=1$（不对零取对数）。给 $z_s$ 时用冻结尺度 $z_{\mathrm{eff}}$ 防止大 $z$ 处对数发散；不给时 $z_s$ 等价于不冻结（或 $z_s\to\infty$）。代码的数值参考点：

- $z=0.15$ fm、$\mu=2$ GeV、$\alpha_s=0.296$、$C_A=3$：
  $L_z\approx0.605978$，$C_0\approx1.4482477114698424$。这个数值在种子契约中被锁定，是检验匹配模块实现的重要对照 [15,34]。

**历史旧约定**：旧 `scheme_c0_coefficient` 使用

$$
c_0^{\mathrm{old}}(z)=\frac56L_z(z_{\mathrm{eff}})+\frac32,
\qquad z_{\mathrm{eff}}=\min(|z|,0.25\ {\mathrm{fm}}),
$$

且 $z=0$ 时 $c_0^{\mathrm{old}}=0$；`apply_scheme_c0_correction` 按 $-\alpha_sC_A/(2\pi)c_0$ 施加修正。旧入口与新入口的常数 $3/2$ vs $8/3$（对应 $C_0$ 常数 $3$ vs $16/3$）是不同版本的方案约定，不能在一个表/一次拟合里混用；当前吸收记录也明确记录了新旧边界 [15,16,34,36]。

### 7.5 $Z_R$ 全局参数化、$h_B$ 数据集与拟合

#### 7.5.1 $\ln Z_R$ 的参数化结构

`th_ZR` 使用如下指数形式（$z_{\mathrm{GeV}}$、$a_{\mathrm{GeV^{-1}}}$、$\Lambda$ 均用 GeV 单位；$n_f=3$ 时 $b_0=9$）[35]：

$$
\begin{aligned}
\ln Z_R(z)
={}&k\frac{z_{\mathrm{GeV}}}{a_{\mathrm{GeV^{-1}}}\ln(a_{\mathrm{GeV^{-1}}}\Lambda)}
+\frac{5C_A}{3b_0}
\ln\!\left(\frac{\ln(1/(a_{\mathrm{GeV^{-1}}}\Lambda))}{\ln(\mu/\Lambda)}\right)\\
&+\frac12\ln\!\left(1+\frac{d}{\ln(a_{\mathrm{GeV^{-1}}}\Lambda)}\right)^2
+(m_0+m_2a^2)z_{\mathrm{GeV}}
+f_1a+f_2a^2,
\end{aligned}
$$

其中 $(k,d,m_0,m_2,\Lambda,f_1,f_2)$ 为拟合参数。各项的物理/拟合角色：

- $k\,z/[a\ln(a\Lambda)]$：线性发散项，参数 $k$ 吸收 Wilson 线线性发散；用 $\ln(a\Lambda)$ 在低能区正则化/重求和；
- $(m_0+m_2a^2)z$：质量平移（$m_0$ 连续 + $m_2 a^2$ 离散修正）；
- $\frac{5C_A}{3b_0}\ln(\ln(1/(a\Lambda))/\ln(\mu/\Lambda))$：一圈对数字典/尺度演化项的近似参数化；
- $\frac12\ln(1+d/\ln(a\Lambda))^2$：参数 $d$ 的二次对数/重求和修正；
- $f_1a+f_2a^2$：格距离散化修正。

这是**拟合方案**，不是从第一性原理唯一导出的闭式；不同 $n_f$/$\hbar c$/拟合窗口会给出不同参数，必须与数据/误差一起报告。$Z_R$ 在长距处作为非微扰重整化因子，用于 hybrid 拼接。

#### 7.5.2 $h_B$ 的分段构造

`th_hB` 对 $z_{\mathrm{GeV}}\le z_{1,\mathrm{GeV}}$（默认 $z_1\approx0.301$ fm）使用短距 $Z_{\mathrm{MS}}$ + 质量项，对长距使用非微扰节点 $g_1,\dots,g_{14}$：

$$
\begin{aligned}
\ln h_B(z)
={}&\frac{k z_{\mathrm{GeV}}}{a\ln(a\Lambda)}
+\frac{5C_A}{3b_0}\ln\!\left(\frac{-\ln(a\Lambda)}{\ln(\mu/\Lambda)}\right)
+\frac12\ln\!\left(1+\frac{d}{\ln(a\Lambda)}\right)^2
+f_1a+f_2a^2\\
&+\begin{cases}
\ln\!\left[1+\dfrac{\alpha_s(\mu)C_A}{4\pi}
\left(\dfrac53\ln\dfrac{z_{\mathrm{GeV}}^2\mu^2}{4e^{-2\gamma_E}}+3\right)\right]
+(m_0+m_2a^2)z_{\mathrm{GeV}}, & z\le z_1,\\[1ex]
g_j, & z>z_1.
\end{cases}
\end{aligned}
$$

短距段中的对数项与 $Z_{\mathrm{MS}}$ 一致（$L_z\to z_{\mathrm{GeV}}$），保证 $h_B$ 在短距与 ${\mathrm{MSbar}}$ 匹配；长距节点 $g_j$ 是完全非微扰的拟合自由度。`build_hB_dataset` 先用 `c0(z=0)` 归一 $h_B(z)=c_0(z)/c_0(0)$，然后线性插值到目标 $z$ 网格（默认从 $0.15$ fm 起、步长 $0.05$ fm 等），要求输入 $z$ 从 0 开始且严格递增、$c_0(0)\ne0$，插值结果全部有限且 $>0$；否则 `ValueError` 拒绝 [35]。

#### 7.5.3 拟合与误差

`fit_ZR` 对多个系综/流时数据集联合最小化 $\chi^2/dof$（参数长度 21：$(k,d,m_0,m_2,\Lambda,g_1\dots g_{14},f_1,f_2)$）；$j_1,j_2$ 不在该拟合参数里（它们属于局域混合输入，见 7.3 节）。`fit_ZR_samples` 对每个 bootstrap/jackknife 样本重拟合，协方差矩阵跨样本固定（沿用原版约定），失败样本记 NaN 不中断整个循环；返回参数分布供误差估计。需要特别注意：21 个参数联合拟合需要足够多的 $z$ 点、多样本/多系综覆盖和良好可辨识性，不能用单次拟合的 $\chi^2$ 小来证明方案闭合 [4,35]。

### 7.6 Hybrid 方案、大 $\lambda$ 尾与 Fourier 尾部

#### 7.6.1 拼接公式与连续性推导

给定拼接点 $z_s$，代码 `hR_z_Pz` / `tmd_renormalize_hybrid` 对每个有限 $z$ 和 $P_z$ 定义

$$
h_R(z,b;P_z)=
\begin{cases}
\dfrac{h_R(z,b;P_z)}{h_R(z,b;P_z=0)}, & |z|<z_s,\\[2ex]
\dfrac{h_R(z,b;P_z)}{Z_R(z)}\,\eta_s,
\qquad \eta_s=\dfrac{Z_R(z_s^{\mathrm{long}})}{h_R(z_s^{\mathrm{long}},b;P_z=0)},
& |z|\ge z_s,
\end{cases}
$$

其中 $z_s^{\mathrm{long}}$ 是 $|z|\ge z_s$ 的第一个长距节点。验证拼接点连续：

$$
\lim_{|z|\to z_s^-}h_R(z,P_z)
=\frac{h_R(z_s,P_z)}{h_R(z_s,0)},
\qquad
\lim_{|z|\to z_s^+}h_R(z,P_z)
=\frac{h_R(z_s,P_z)}{Z_R(z_s)}
\frac{Z_R(z_s)}{h_R(z_s,0)}
=\frac{h_R(z_s,P_z)}{h_R(z_s,0)}.
$$

因此短距比值与长距 $Z_R$ 锚定在 $z_s$ 连续；代价是 $\eta_s$ 继承了 $Z_R(z_s)$ 与 $h_R(z_s,0)$ 的误差，且长距点的归一取决于锚点。代码 `hR_z_Pz` 将 $z$ 换成无量纲 Ioffe 时间 $\lambda=z_{\mathrm{GeV}}P_z$ 返回 `(lambda_,res)`；二维样本时逐列计算，复数输入保留（float64 输入输出 float64）但分母为零/非有限会报错 [24,37]。`tmd_renormalize_hybrid` 把输入强制转 float，只支持实数语义，复数通道会丢弃虚部；因此螺旋度复数结果不能直接套用该入口 [24]。

#### 7.6.2 大 $\lambda$ 尾部与拟合

大 $\lambda=zP_z$ 区域用模型

$$
h_R(\lambda)\sim l_1\,\lambda^{-a_1}\,e^{-\lambda/\lambda_0}
\qquad(\lambda>0)
$$

描述长距衰减。`fit_hR_lambda` 在区间 $[\lambda_{\min},\lambda_{\max}]$ 选择至少 4 个正节点，最小化加权 $\chi^2$：

$$
\chi^2(l_1,a_1,\lambda_0)
=\frac1{N_\lambda}
(\mathbf m-\mathbf d)^T C^{-1}(\mathbf m-\mathbf d),
\qquad m_i=l_1\lambda_i^{-a_1}e^{-\lambda_i/\lambda_0},
$$

权重 $C$ 可用逐 $\lambda$ 对角样本方差或完整 bootstrap 协方差（pinv 处理秩亏，但先检查秩 $\ge3$）；拟合后检查 Jacobian 关于 $(l_1,a_1,\lambda_0)$ 的秩与权重半正定性，防止退化参数组合。`hR_lambda` 在 $\lambda\le\lambda_{\mathrm{extra}}$ 用数据网格线性插值、之外用上述解析尾（默认 `allow_extrapolation=False` 时超出实测最大 $\lambda$ 的点置 NaN），并将 $z$ 网格的误差/协方差传播到每个副本 [37]。

#### 7.6.3 Fourier 尾部模型

`hR_x` 的 Fourier 变换为

$$
\texttt{cos}:\quad \frac1\pi\int_0^{\lambda_{\max}}
\cos(x\lambda)h_R(\lambda)\,d\lambda,
$$

$$
\texttt{hermitian}:\quad \frac1\pi\int_0^{\lambda_{\max}}
\left[\cos(x\lambda)\operatorname{Re}h_R
+\sin(x\lambda)\operatorname{Im}h_R\right]d\lambda,
$$

默认用 4096 个均匀 $\lambda$ 节点与固定左端梯形增量；`tail_model` 可取 `none`（默认，截断在 $\lambda_{\max}$ 不补尾）、`power_exp`（把已拟合的 $l_1,a_1,\lambda_0$ 从 $\lambda_{\max}$ 积到 $\infty$ 的 Gauss–Laguerre 补尾）或 `la_nla`（长距渐近 $(C+B/\lambda)e^{-\eta\lambda}$ 的解析 $E_1$ 补尾）；metadata 记录 `tail_model`、`tail_relative_to_cut` 等。注意 `hR_x` 的 $(1/\pi)$ 归一和 `quasi_tmd_pdf` 的 $1/(2\pi P_z)\times P_z^2/P_t^2$ 归一不同，不能把二者输出相加或混为同一结果；`hR_x` 默认 `tail_model="none"` 时截断误差不能自动声称已量化 [16,37]。

### 7.7 矩形 Wilson 圈、软因子与 SDR 链

#### 7.7.1 矩形 Wilson 圈 $Z_E$

对给定流化规范场和矩形尺寸 $(r,b_\perp)$，定义空间平均的归一化矩形 Wilson 圈 [38,39]：

$$
Z_E(r,b_\perp;1/a)
=\left\langle \frac1{N_c}\operatorname{Re}\operatorname{Tr}
W_{\square}(x;r,b_\perp)\right\rangle_x,
$$

其中 $W_\square$ 路径为沿 $z$ 方向 $r$ 步、沿横向 $b_\perp$ 步、反向 $r$ 步、反向 $b_\perp$ 步（回程用 $U^\dagger$，零长度返回单位圈 $1$）。`sqrt_Z_E` 要求 $Z_E$ 严格正实（复数虚部为零）后开方；`rapidity_subtraction` 计算

$$
h^{\mathrm{sub}}(z,b_\perp)=\frac{h(z,b_\perp)}{\sqrt{Z_E(r,b_\perp;1/a)}}.
$$

因子 $1/\sqrt{Z_E}$ 的几何动机：软因子对应矩形 Wilson 圈的一半（两个端点/两个 Wilson 线段的几何平均）；完整 TMD 软因子通常需要同几何的矩形/双 staple 测量，并在四维 flow 下与主算符共享流时间、表示、方向、转角与长度。PyQCD 的 `Z_E` 明确复用 `wilson_rectangle`，不主张默认 $Z_E=1$；若使用 `soft_factor=1` 或 `S_I=1` 的 proxy，metadata 必须标 `proxy_terms` 并保持 `physical_acceptance=False` [16,20,38]。

#### 7.7.2 一圈 ${\mathrm{MSbar}}$ 参考与 SDR 因子

`msbar_tmd_reference_matrix_element` 给出短距 TMD 矩阵元的一圈 ${\mathrm{MSbar}}$ 参考：

$$
h_{\mathrm{MSbar}}(z,b_\perp;\mu)
=1+\frac{\alpha_sC_F}{2\pi}\left[
\frac12+\frac32\ln\!\left(\frac{\mu^2(b_\perp^2+z^2)e^{\gamma_E}}4\right)
-\frac{2z}{b_\perp}\arctan\!\left(\frac{z}{b_\perp}\right)\right]
+\mathcal O(\alpha_s^2),
$$

要求 $b_\perp>0$，$z$ 可正可负（$\arctan$ 奇函数、对数用平方），$z,b_\perp$ 以 fm 或显式 GeV$^{-1}$ 给入，对数参数为正；$C_F=4/3$。它是一圈短距参考，不是完整非微扰软因子。

定义 SDR 因子与完整 SDR 重整化矩阵元：

$$
Z_O(1/a,\mu,\Gamma)
=\frac{h_{\mathrm{ref}}}
{\sqrt{Z_E(r_{\mathrm{ref}},b_{\mathrm{ref}};1/a)}\,h_{\mathrm{MSbar}}^{\mathrm{ref}}},
$$

$$
h^{\mathrm{SDR}}(z,b_\perp;\mu)
=\frac{h_{\mathrm{target}}/\sqrt{Z_E(r_{\mathrm{target}},b_{\mathrm{target}};1/a)}}
{Z_O(1/a,\mu,\Gamma)}
=\frac{(h_{\mathrm{target}}/\sqrt{Z_E^{\mathrm{target}}})}
{(h_{\mathrm{ref}}/\sqrt{Z_E^{\mathrm{ref}}})/h_{\mathrm{MSbar}}^{\mathrm{ref}}}.
$$

**代数检查**：若 target=reference，则

$$
h^{\mathrm{SDR}}(z_{\mathrm{ref}},b_{\mathrm{ref}})
=\frac{h_{\mathrm{ref}}/\sqrt{Z_E^{\mathrm{ref}}}}
{(h_{\mathrm{ref}}/\sqrt{Z_E^{\mathrm{ref}}})/h_{\mathrm{MSbar}}^{\mathrm{ref}}}
=h_{\mathrm{MSbar}}^{\mathrm{ref}},
$$

即在参考点回到 ${\mathrm{MSbar}}$ 参考；这正是“短距参考定标 + 目标点做软因子扣除”的 SDR 逻辑。若 target 发生除以零/软因子非正/参考因子为零，代码显式报错而不是返回 NaN/inf [38]。

#### 7.7.3 软函数框架与当前缺口

`soft_function_intrinsic(R_square,b_perp,mu)` 实际返回线性比值 $R/R[0]$（不是平方），只是内禀软函数归一化框架；它不能自动代表已测量的软函数。真实生产链若未显式测量同几何矩形 Wilson 圈/软因子，就不能用 `soft_factor=1` 代替；`tmd_matching_hybrid` 的 `soft_factor` 参数要传原始 $S_I$（函数内部除以 $\sqrt{S_I}$），若传 proxy 1 会在 metadata 标出并保持 `physical_acceptance=False`。PyQCD 真实生产报告明确把 soft/rapidity 列为未测量项，这是当前不能输出物理 TMD-PDF 的主要缺口之一 [8,16,20]。


---

### 7.8 算法形式：$Z_R$ 拟合、hybrid 拼接、SDR 与尾部

**本算法变量说明**：

- 输入：$c_0(z,b)$ 为逐样本裸矩阵元；$z$ 为格点/物理距离网格；$a$ 为格距；$z_1$ 为长短距分界（fm）；$s$ 为样本编号；$\mu$ 为重整化标度；$z_s$ 为 hybrid 拼接点；`tail_model` 为尾模型开关。
- $Z_R/h_B$ 变量：$h_B(z)=c_0(z)/c_0(0)$；$L_z=\ln(\mu^2z^2e^{2\gamma_E}/4)$；$Z_{\rm MS}$ 为一圈短距因子；$g_j$ 为长距非微扰节点；$Z_R(z)=\exp(\ln Z_R)$；$z_s^{\rm long}$ 为首个 $z\ge z_s$ 的节点；$\eta_s=Z_R(z_s^{\rm long})/h_R(z_s^{\rm long};P_z=0)$ 为拼接锚点。
- Hybrid/尾部变量：$\lambda=z_{\rm GeV^{-1}}P_z$；$l_1,a_1,\lambda_0$ 为尾模型参数；$h_R$ 为拼接后的坐标矩阵元；`tail_model` 取 `none`/`power_exp`/`la_nla`，metadata 记录 `tail_relative_to_cut`。
- Soft/SDR 变量：$Z_E(r,b)$ 为矩形 Wilson 圈软因子；$r,b$ 为矩形边长/横向宽度；$\sqrt{Z_E}$ 为其严格正平方根；$h_{\rm MSbar}^{\rm ref}$ 为一圈 ${\rm MSbar}$ 参考；$Z_O=h_{\rm ref}/(\sqrt{Z_E^{\rm ref}}h_{\rm MSbar}^{\rm ref})$；$h^{\rm SDR}$ 为目标 SDR 矩阵元；`soft_factor`/`cs_kernel` 若为 proxy 需写入 `proxy_terms` 并置 `physical_acceptance=False`。

**算法 7.1（非微扰 $Z_R$/hybrid、soft SDR 与 Fourier 尾部）**

输入：裸/比值 $c_0(z,b)$ 样本、$z$ 网格、格距 $a$、规范场/流场、参考点、$\mu$、尾部选项；输出：$h_R$、$Z_R$、$h^{\mathrm{SDR}}$ 与 metadata。

1. 对每个样本与 $b$ 计算 $h_B(z)=c_0(z)/c_0(0)$；检查 $z=0$ 在首点、分母非零、全部有限且 $h_B>0$；将 $z$ 网格插值到声明节点。
2. 短距段（$z\le z_1$）计算 $L_z=\ln(\mu^2z^2e^{2\gamma_E}/4)$ 与 $Z_{\mathrm{MS}}$；长距段放置节点 $g_j$；构造 `log hB` 数据集。
3. 拟合 $Z_R$：在参数 $(k,d,m_0,m_2,\Lambda,g_j,f_1,f_2)$ 上最小化 $\chi^2/dof$；检查初值/收敛/协方差；对每个 bootstrap/jackknife 副本重复 `fit_ZR_samples` 得到参数分布。
4. 构造 $Z_R(z)=\exp(\ln Z_R(z))$；检查长距节点非零、结果有限。
5. Hybrid 拼接：选 $z_s$；对 $|z|<z_s$ 令 $h_R=h(P_z)/h(P_z=0)$；对 $|z|\ge z_s$ 取首个长距节点 $z_s^{\mathrm{long}}$，令 $\eta_s=Z_R(z_s^{\mathrm{long}})/h(z_s^{\mathrm{long}};P_z=0)$，$h_R=(h(P_z)/Z_R)\eta_s$；检查拼接点连续。
6. 将 $z$ 换为 $\lambda=z_{\mathrm{GeV^{-1}}}P_z$；在大 $\lambda$ 区域拟合 $h_R(\lambda)\approx l_1\lambda^{-a_1}e^{-\lambda/\lambda_0}$（至少 4 个正节点、协方差加权、Jacobian 秩 $\ge3$）；按 `tail_model` 选择 `none`/`power_exp`/`la_nla` 尾部并记录截断量级。
7. 若做 SDR：计算矩形 Wilson 圈 $Z_E(r,b)=\langle\operatorname{Re}\operatorname{Tr}W_\square/N_c\rangle$，取严格正平方根；计算 $h_{\mathrm{MSbar}}$ 一圈参考；令 $Z_O=h_{\mathrm{ref}}/(\sqrt{Z_E^{\mathrm{ref}}}h_{\mathrm{MSbar}}^{\mathrm{ref}})$，$h^{\mathrm{SDR}}=(h_{\mathrm{target}}/\sqrt{Z_E^{\mathrm{target}}})/Z_O$。
8. 若 `soft_factor=1`/`cs_kernel=0` 是 proxy，写入 `proxy_terms` 并保持 `physical_acceptance=False`；检查软因子严格正、参考因子非零。
9. 返回 $h_R$、$Z_R$、$h^{\mathrm{SDR}}$、尾部结果与 metadata。

对应实现/限制见 [16,35,37,38]。

---

## 8. 从坐标空间矩阵元到光锥 TMD-PDF：Fourier、CS 核与匹配

### 8.1 逻辑图：提取与匹配的全链

```mermaid
mindmap
  root((光锥TMD提取与匹配))
    坐标矩阵元hR
      z与b坐标
      Pz与mu与zeta
      正半轴起点z=0
      偶通道unpol
      奇通道helicity
    Fourier变换
      h负z 等于 h z 的复共轭
      cos配Re sin配Im
      quasi_tmd_pdf
      factor 1除2piPz
      norm Pz²除Pt²
      Pt = sqrt MN²+Pz²
      z_max截断
      不补尾
      hR_x用1除pi与lambda
      invariant_amplitude用nu
      quasi_pdf_gluon正弦
    归一约定对照
      quasi_tmd_pdf 2piPz与Pz²Pt²
      hR_x 1除pi与lambda网格4096
      ioffe 1除pi
      不可相加
      tail_model none power_exp la_nla
    CS核K
      快度演化exp 1/2 ln zeta ratio K
      zeta_z = 4 y² Pz²
      K = ln ratio 除 ln Pz ratio
      cs_kernel_from_ratio用z0
      cs_kernel_two_momentum用z_ref
      errors与min_significance
      require_same_sign
      k_clip显式
      collins_soper回归斜率
    匹配
      C_hybrid = delta 1-xi + as CA 2pi g
      g0..g3三分区
      g0含Si截断lambda_s
      plus处方固定x减除
      x与y网格均匀
      树级插值减coupling矩阵乘v
      不反演矩阵
      zeta按y不按x
      S_I输入原始
      matching_order只接受1
    singlet与演化
      gg与gq核
      unpolar_c与旧核差因子2
      OPE矩
      ratio moment shift
      LO splitting
      RGR A_U = 3/2 I - P2tilde
      J = 2除beta0 ln alpha_i除alpha_mu
      nf=3限制
      APV与LRR
      两圈LaMET核缺失
```

### 8.2 Fourier 变换的推导与约定

#### 8.2.1 正半轴数据的 Hermitian 延拓

设 $h(z)\equiv h_R(z,b_\perp;P_z)$ 定义在物理半轴 $z\ge0$。由于场强矩阵元的 Hermiticity/反粒子对称性，负半轴按

$$
h(-z)=h(z)^*
$$

延拓。写 $h(z)=a(z)+i\,b(z)$（$a,b\in\mathbb R$），$z>0$，则对实数 $k=xP_z$：

$$
\begin{aligned}
\int_{-\infty}^{\infty}dz\,e^{-ikz}h(z)
&=\int_0^\infty dz\left[e^{-ikz}h(z)+e^{+ikz}h(z)^*\right]\\
&=\int_0^\infty dz\left[
(\cos kz-i\sin kz)(a+ib)
+(\cos kz+i\sin kz)(a-ib)\right]\\
&=2\int_0^\infty dz\left[\cos(kz)\,a(z)
+\sin(kz)\,b(z)\right].
\end{aligned}
$$

这一步说明：**实部配 cos、虚部配 sin**，不是可选风格；若 $h$ 为实函数（$b=0$）只剩 cos 通道；若提前丢掉虚部，螺旋度/复相位信息的 sin 项就会丢失。对 $h_R(z)$ 的积分上限若截断在 $z_{\max}$，上式只保留 $0\le z\le z_{\max}$。

#### 8.2.2 `quasi_tmd_pdf` 的归一化

PyQCD 的 `quasi_tmd_pdf` 把 Fourier 定义写成（$z$ 用 GeV$^{-1}$，$P_z$ 用 GeV）[16]：

$$
\begin{aligned}
x\,\widetilde g(x,b_\perp;P_z)
&=\frac{1}{\mathcal N}\frac1{2\pi P_z}
\int_{-\infty}^{\infty}dz\,e^{-ixP_z z}h_R(z,b_\perp;P_z)\\
&=\frac{2}{2\pi P_z\,\mathcal N}
\int_0^{z_{\max}}dz\left[
\cos(xP_z z)\operatorname{Re}h_R(z)
+\sin(xP_z z)\operatorname{Im}h_R(z)\right],
\end{aligned}
$$

其中

$$
\mathcal N=\frac{P_z^2}{P_t^2},
\qquad
P_t=\sqrt{M_N^2+P_z^2},\qquad M_N=0.94\ \mathrm{GeV}.
$$

代码的实际数值步骤：

1. 输入 `hR_z` 可为 `(nz,)` 或 `(nz,nb)`，`z_grid` 为 fm；拒绝重复 $z$、负 $z$、首点非 0、非有限值；
2. 按 `z_grid` 排序（或要求已排序；代码会 `argsort` 并拒绝重复），在 `[z_grid[0], z_upper]` 上以 `n_pts` 均匀细化，逐列线性插值实部和虚部；
3. `zz = z_int_fm / fm_to_GeV` 换成 GeV$^{-1}$；`phase = x ⊗ (zz*Pz)`；`integral = cos @ (hr.real*weights) + sin @ (hr.imag*weights)`（复输入有 `sin` 项）；
4. `integral *= 2`（来自正负 $z$ Hermitian 延拓）；`out = integral / (2π Pz) / norm`；
5. 输出对单 $b$ 压成一维 `(len(x),)`，多 $b$ 为 `(len(x),nb)`。`pz_gev` 必须严格正；负 $P_z$ 会把 $x$ 镜像并使 $1/P_z$ 归一符号翻转，$P_z=0$ 使归一奇异，因此代码显式拒绝 [16]。

**与其它 Fourier 入口的区别**（不可混用）：

| 入口 | 输入/变量 | 归一化 | 用途/备注 |
|---|---|---|---|
| `quasi_tmd_pdf` | $h_R(z)$、$z$ fm；$x,P_z$ | $\frac{1}{2\pi P_z}\frac{P_z^2}{P_t^2}\times2\int_0^{z_{\max}}$ | 准 TMD；代码标准梯形权重；不补尾 |
| `quasi_pdf_gluon` | 共线 $h_z$、$z$ fm | 正弦变换的共线准 PDF 归一 | $b\to0$ 交叉通道；不是 TMD 替代 |
| `invariant_amplitude` | $M_{pp}(\nu,b)$、显式 $\nu$ 网格 | $-\frac2\pi\int_0^{\nu_{\max}}\cos(x\nu)\operatorname{Re}M_{pp}\,d\nu$ | 早期 Ioffe-time/不变振幅入口；不处理 $\nu$ 插值 |
| `ioffe_time_distribution` | $H(\lambda)$、$\lambda$ 网格 | $(1/\pi)\int_0^{\lambda_{\max}}\cos(x\lambda)$ | 伪分布/ITD 分析；与 `quasi_tmd_pdf` 前因子不同 |
| `hR_x` | $h_R(\lambda)$、$\lambda=zP_z$ | $(1/\pi)\int_0^{\lambda_{\max}}\cos$（或 hermitian） | hybrid 链；4096 均匀节点；可补 `power_exp`/`la_nla` 尾 |

这里的 `quasi_pdf_gluon` 正弦变换针对共线通道，$x=0$ 处常需显式保护；`invariant_amplitude` 的 $\nu$ 换元需要用标准梯形/自写积分且必须显式给 `nu_grid`（非负、从 0 开始、严格递增、与 $M_{pp}$ 首维等长），否则报错而不是猜测周期或单位动量 [16,19]。`hR_x` 的 4096 均匀节点/固定左端梯形归一与 `quasi_tmd_pdf` 的标准梯形权重不同，两者不能相加；若从 hybrid 入口转到 `quasi_tmd_pdf` 前因子，必须用明确的重归一公式并做数值一致性检查 [16,37]。

### 8.3 Collins–Soper 核的因子化推导

#### 8.3.1 快度演化因子

在 TMD 因子化中，坐标空间 TMD 分布 $f(x,b_\perp;\mu,\zeta)$ 满足 Collins–Soper 演化（具体符号/因子约定随文献）：其对数对快度标度 $\zeta$ 的导数由 CS 核 $K(b_\perp;\mu)$ 控制。按 PyQCD 混合匹配约定，矩阵元写成

$$
h_R(z,b_\perp;P_z,\mu,\zeta_z)
\propto \mathcal A(z,b_\perp;\mu)\,
\exp\!\left[\frac12\ln\!\left(\frac{\zeta_z}{\zeta_{\mathrm{ref}}}\right)K(b_\perp;\mu)\right],
\qquad
\zeta_z=(2|y|P_z)^2,
$$

其中 $\mathcal A$ 汇总所有与 $P_z$ 无关（或已匹配掉）的短距/软/矩阵元部分；因子 $1/2$ 与 $\zeta$ 定义相关，不能在其他文献约定中省略或重复。若 $K$ 与 $P_z$ 无关（在固定 $b,\mu$ 下），同一几何、同一 $z$、同一 $\mu$ 的两个动量 $P_{z1},P_{z2}$ 取比值：

$$
\frac{h_R(z_{\mathrm{ref}},b;P_{z1})}
{h_R(z_{\mathrm{ref}},b;P_{z2})}
=\frac{\mathcal A(z_{\mathrm{ref}},b)}
{\mathcal A(z_{\mathrm{ref}},b)}
\exp\!\left[\frac12\ln\!\left(\frac{P_{z1}^2}{P_{z2}^2}\right)
K(b)\right]
=\left(\frac{P_{z1}}{P_{z2}}\right)^{K(b)},
$$

因为 $\frac12\ln(\zeta_1/\zeta_2)=\frac12\ln((P_{z1}/P_{z2})^2)=\ln(P_{z1}/P_{z2})$。取绝对值并解出

$$
\boxed{
K(b)=\frac{\ln\left|h_R(z_{\mathrm{ref}},b;P_{z1})/
h_R(z_{\mathrm{ref}},b;P_{z2})\right|}
{\ln(P_{z1}/P_{z2})}.}
$$

实际抽取要点：

- 若 $h_R$ 为复数或符号翻转，取绝对值/同号筛选必须显式；异号或分母趋零不能直接进对数。
- $z_{\mathrm{ref}}$ 不能默认用 $z=0$：$z=0$ 处没有 Wilson 线信息，且可能被局域归一化/噪声主导；工程入口 `cs_kernel_two_momentum` 默认 $z_{\mathrm{ref}}=1$（最低含 Wilson 线的分离），而 `cs_kernel_from_ratio` 取 $z=0$ 行，二者适用场景不同。
- 同一比值法还要求两个 $P_z$ 使用同一 $z,b,\hat\tau,\ell$、同一方案/匹配、同一分母模式；若其中一个 $P_z$ 的 $h_R$ 符号或归一不同，必须记录/门控。
- 线性回归入口 `collins_soper_kernel` 对多个 $P_z$ 逐 $b$ 拟合 $\ln R\sim a\ln P_z+b$，斜率为 $K$（文档记作 $\gamma_\zeta$）；误差用残差 $\sqrt{\sum r^2/(n-2)}$，但需输入 $R_b$ 全为正；无显式正/有限校验，调用方要自检。

工程函数的行为 [16,19,20]：

- `cs_kernel_from_ratio(hR_pz1,hR_pz2,pz1,pz2)`：取 $z$ 维第 0 行（$z=0$）的比值，形状校验/有限校验后按上述公式返回；它不处理 $z_{\mathrm{ref}}$ 选择，也不做误差/符号门。
- `cs_kernel_two_momentum(c01,c02,pz1_gev,pz2_gev,z_ref=1,k_clip=None,errors=None,min_significance=None,require_same_sign=False)`：取 `z_ref` 行；若给 `errors` 必须同时给 `min_significance`，按 `|ratio|/err < min_significance` 置 NaN；`require_same_sign=True` 时两动量异号置 NaN；`k_clip` 仅在显式给定时截断；默认不截断，让异常值暴露。
- 这些门控只保证统计可辨识性；即使通过，两动量比值也只是 CS 核的方案内诊断，需与同几何 soft/rapidity 及完整 matching 结合才能讨论物理 TMD 演化 [4,20]。

### 8.4 混合匹配的因子化与离散化推导

#### 8.4.1 匹配主公式

对胶子 TMD，在 singlet 扇区把准 TMD $\widetilde g$ 与光锥 TMD $g$/$q$ 联系起来的混合匹配形式为 [1,16,40,41]：

$$
x\,\widetilde g(x,b_\perp)
=\int\frac{dy}{|y|}\,
C^{\mathrm{hybrid}}\!\left(\frac{x}{y},\lambda_s,\frac{\mu}{yP_z}\right)
\frac{y\,g(y,b_\perp;\mu)}{\sqrt{S_I(b_\perp,\mu)}}\,
\exp\!\left[\frac12\ln\!\left(\frac{\zeta_z}{\zeta_{\mathrm{ref}}}\right)K(b_\perp;\mu)\right],
$$

其中 $\zeta_z=(2\lvert y\rvert P_z)^2$、$\zeta_{\mathrm{ref}}=(2p_{z,\mathrm{scale}})^2$；注意快度演化因子按**积分变量 $y$**（输入部分子动量）取值，而不是按输出 $x$；若按 $x$ 索引会把卷积核与演化次序错误交换。$S_I$ 是内禀软函数（原始输入，函数内部除以 $\sqrt{S_I}$）。混合核

$$
C^{\mathrm{hybrid}}(\xi)
=\delta(1-\xi)+\frac{\alpha_s C_A}{2\pi}g(\xi,y),
\qquad
\xi=\frac{x}{y},
$$

固定一圈阶数下代码执行一次线性作用而非解矩阵方程：

$$
\widetilde f(x)
=\operatorname{interp}(x;y,v)-\frac{\alpha_sC_A}{2\pi}
\left(K_{\mathrm{mat}}v\right)(x),
\qquad
v(y,b)=\frac{y\,g(y,b)}{\sqrt{S_I(b)}}\,
e^{\frac12\ln(\zeta_z/\zeta_{\mathrm{ref}})K(b)}.
$$

**不要反演矩阵**：在观点上 $C^{-1}=1-\frac{\alpha_s C_A}{2\pi}g+\mathcal O(\alpha_s^2)$ 的逆与一次作用差高阶项；代码只在固定一圈做 `tree - coupling*(K@v)`，不引入未计算的二阶项。`matching_order=2` 直接抛 `NotImplementedError`，因为两圈 LaMET 核 $g^{(2)}$ 不在实现中；两圈入口仅限端点/局域归一化 [16,42]。

#### 8.4.2 分区核 $g_0,\dots,g_3$ 与 plus 处方

匹配核按 $\xi<0$、$0<\xi<1$、$\xi>1$ 三分区，并加共同截断项 [20,42]：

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

**这些结构的来源/含义**：

- $g_1,g_2,g_3$ 对应三区间的实/虚胶子分裂核；$(1-\xi+\xi^2)^2$ 来自胶子极化求和/传播子组合，$1/(1-\xi)$ 对应对称/plus 端点；
- $g_2$ 的 $\ln[\mu^2/(4y^2P_z^2)]+\ln[\xi(1-\xi)]$ 等价于坐标空间匹配的 $\ln[\mu^2/(4p_z^2\xi(1-\xi))]$ 的动量形式；代码把 `log_scale` 定义成 $\ln(4x^2P_z^2/\mu^2)$，在中间区用 `log_scale + ln((1-ξ)/ξ)`，与上式一致；
- $g_0$ 的 $-\frac{1}{|1-\xi|}$ 是坐标空间截断的傅里叶变换项；$\operatorname{Si}$ 项来自对 Wilson 线长度/collinear 截断 $\lambda_s$ 的有限积分：
  $$
  \int_0^{z_s}\frac{dz}{z}\sin(kz)
  =\operatorname{Si}(k z_s),
  $$
  所以当 $\lambda_s\to\infty$ 时 $g_0$ 回到无截断 plus 核，有限 $\lambda_s$ 保留大 $\lambda$ 截断依赖；
- 核值返回**括号内函数**，不含 $\delta(1-\xi)$ 与 plus 减除；必须通过 plus 处方作用：

$$
(Kf)(x)=\int d\xi\left[
R(\xi,|x/\xi|P_z)\frac{f(x/\xi)}{|\xi|}
-R(\xi,|x|P_z)f(x)\right].
$$

代码 `_matching_matrix(y_grid,x_grid,pz_gev,mu,lambda_s)` 在 $\xi$ 积分上取分段 Gauss–Legendre（`xi_max` 半宽、`quadrature_order` 默认 48），对每个 $x$ 行构造 $K_{xy}$ 矩阵；第一项通过线性插值把 $R(\xi,|x/\xi|P_z)f(x/\xi)/|\xi|$ 落到 $y$ 网格，第二项在同一 $\xi$ 积分节点上以固定 $|x|$ 减除，保证常数测试函数被 plus 核作用为零。plus 积分的截断半宽必须与减除域一致，否则常数函数不抵消；离散矩阵也要检查输出 $x$ 落在 $y$ 网格支撑内 [16,42]。

#### 8.4.3 从坐标核到动量核的推导结构（Fourier/plus）

坐标空间匹配核 $C(u,L_z)$ 与动量空间核 $C(\xi)$ 通过 Fourier 变换联系：

$$
\tilde C(\xi)=\int du\,e^{i(\xi-1)uP_z}\,C(u,L_z),
\qquad
L_z=\ln\!\left(\frac{\mu^2z^2e^{2\gamma_E}}4\right),
$$

其中 $u$ 是坐标分数，$z$ 与 $1/P_z$ 共轭。对 $C$ 的 $\ln z$ 项做 Fourier 得到 $1/(1-\xi)$ 型 plus 核（分别对应 $\xi<0$、$0<\xi<1$、$\xi>1$ 的解析延拓与对数支路）；有限 $\lambda_s$ 截断把坐标积分上限 $z_s$ 带进来，给出

$$
\int_0^{z_s}\frac{dz}{z}\sin((1-\xi)qz)
=\operatorname{Si}\big((1-\xi)qz_s\big),
$$

这就是 $g_0$ 中 $\operatorname{Si}$ 项的来源；当 $\lambda_s\to\infty$，$\operatorname{Si}\to\pi/2$ 给出通常的 plus 端点核。$C_0$（ratio 方案短距系数，第 7.4 节）与 $C(u,L_z)$ 的关系是：ratio 方案将非微扰矩阵元除以短距参考，使坐标核的常数/对数部分在 $u\to0$ 的局域极限被 $C_0$ 吸收；两者必须配套使用，不能用 $C_0$ 代替整个动量匹配核，也不能在已经乘 $C_0$ 的矩阵元上再重复乘 $C^{\mathrm{hybrid}}$ 的同一短距项 [1,15,16,34]。

#### 8.4.4 Ratio 核、hybrid 附加项与 direct 项

项目 note 的 `unpolar_c` 动量 ratio 核（括号内函数，不含 $\bar\alpha$ 与 $\delta$/plus）为 [15,43]：

$$
Q(\xi)=\xi^2-\xi+1,\quad
R(\xi)=12\xi^3-18\xi^2+28\xi-11,\quad
J(\xi)=-36\xi^4+72\xi^3-78\xi^2+32\xi-3,
$$

$$
K^{gg}_{\mathrm{ratio}}(\xi,q,\mu)=
\begin{cases}
\dfrac{2Q^2}{\xi-1}\ln\dfrac{\xi-1}{\xi}
+\dfrac{R}{6(\xi-1)}, & \xi>1,\\[2ex]
\dfrac{2Q^2}{1-\xi}\ln\dfrac{4q^2\xi(1-\xi)}{\mu^2}
+\dfrac{J}{6(1-\xi)}, & 0<\xi<1,\\[2ex]
\dfrac{2Q^2}{1-\xi}\ln\dfrac{1-\xi}{-\xi}
+\dfrac{R}{6(1-\xi)}, & \xi<0.
\end{cases}
$$

Hybrid 附加项与 direct 核相对 ratio 核的 $\delta$ 附加：

$$
\Delta K_{\mathrm{hybrid}}(\xi,q,z_s)
=\frac56\left[-\frac{1}{|1-\xi|}
+\frac{2\operatorname{Si}\big((1-\xi)qz_s/\hbar c\big)}
{\pi(1-\xi)}\right],
$$

$$
\Delta K_{\mathrm{direct}}(q,\mu)
=\frac56\ln\frac{\mu^2}{4q^2}+\frac83.
$$

使用这些核时必须固定版本口径：`unpolar_c` 项目核与统一论文 `unpolar_c` 核精确差因子 2；旧 `C_gluon_ratio` 与 `gluon_ratio_kernel` 在 $0<\xi<1$ 还差 $2(1-\xi)(1+\xi^2)$ 项，契约已逐区锁定。不能把不同版本的核静默合并；若使用 ratio 方案的 $C_0$，它属于局域短距系数（第 7.4 节），与动量空间核的 $\delta(1-\xi)$/plus 结构是不同但相互配合的对象，必须按方案定义配套使用 [15,42,43]。

### 8.5 坐标空间 gg/gq 核、OPE 矩、单态混合与 RGR/LRR

#### 8.5.1 坐标空间核

PyQCD 的胶子–胶子坐标核（未极化）为 [43]：

$$
C_{gg}^{(1),\mathrm{unpolar,coord}}(u,L_z)
=\frac{\alpha_sC_A}{2\pi}\left[
-\frac{2q(u)^2}{1-u}L_z
-\frac{4(1+\ln(1-u))}{1-u}
-4u^3+6u^2-6u+8\right],
\quad q(u)=u^2-u+1,\ 0<u<1.
$$

胶子–夸克坐标核（$C_F$）中非极化通道为

$$
C_{gq}^{(1),\mathrm{unpolar,coord}}(u,L_z)
=\frac{\alpha_sC_F}{2\pi}\left[
-(u^2-2u+2)L_z+3u^2-6u+4\right],
$$

`unpolar_c` 为 $\frac{\alpha_sC_F}{2\pi}q_2(u)(1-L_z)$（$q_2=u^2-2u+2$）；transversity 系列在 gq 通道原始函数为零；helicity 系列使用不同的 $R,N,A,B,GQ$ 多项式表（代码内置通道表，见参考条目）。坐标空间和动量空间核通过 Fourier 变换相联系；在同一个项目中必须使用同一组匹配核/投影定义，不能把坐标核和动量核的数值直接比较而忽略 Fourier 归一 [15,43]。

#### 8.5.2 Leading-twist OPE 矩与 ratio moment shift

`gluon_ope_moment_coefficients(channel,n,alpha_s,L_z)` 给出 leading-twist 矩系数 $(C_{n,g/g},C_{n,g/q})$，支持 `unpolar` 与 `helicity`、$n\ge0$（涉及调和数 $H_n,H_n^{(2)}$）；代码还提供 `gluon_ratio_moment_shift` 与 `gluon_ratio_moment_coefficients`。单圈 ratio 分母的 moment shift 为

$$
\delta C_{g/g}^{\mathrm{unpolar}}
=-\frac{\alpha_s C_F}{2\pi}\,r\,
\left(2-\frac43L_z\right),
\qquad
\delta C_{g/g}^{\mathrm{helicity}}
=+\frac{\alpha_s C_F}{2\pi}\,\frac{r}{12}\,
\left(5L_z+4\right),
$$

其中 $r=a_2^\Sigma/a_2^g$（unpolar）或 $\Delta a_3^\Sigma/\Delta a_3^g$（helicity）。`gluon_ratio_moment_coefficients` 取参考阶 $n_{\mathrm{ref}}=0$（unpolar）或 $1$（helicity）定义 ratio 矩：

$$
C_{n,gg}^{\mathrm{ratio}}
=C_{n,gg}^{\mathrm{base}}
-\left(C_{n_{\mathrm{ref}},gg}^{\mathrm{base}}-1\right)+\delta C_{g/g},
\qquad
C_{n,gq}^{\mathrm{ratio}}=C_{n,gq}^{\mathrm{base}}.
$$

这些矩系数用于 cross-check 匹配核的 Mellin 变换与 ratio 方案；它们本身不是完整 PDF 拟合结果 [15,43]。

#### 8.5.3 单态混合矩阵与 DGLAP

在 singlet 扇区，胶子与夸克 singlet 通过矩阵卷积混合：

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
+\delta_{\mathrm{power}}.
$$

代码中的矩阵/匹配结构要求 $\alpha_s\to0$ 时回到单位核；但**当前真实生产链没有把完整 quark–gluon singlet mixing 接入数据匹配**，只实现核/矩/矩阵代数与局部契约。LO 单态 splitting 函数/矩（`lo_splitting_function/delta/moment`）满足 $n=0$ 夸克数守恒与 $n=1$ 动量求和规则，可作为核对；它们与 full matching 是不同层次 [2,8,43]。

#### 8.5.4 RGR/LRR 与两圈缺口

对 $n_f=3$，`singlet_rgr_evolution` 使用

$$
\widetilde P_2=\begin{pmatrix}-1&16/9\\1&-16/9\end{pmatrix},
\qquad
A_U=\frac32\mathbf 1-\widetilde P_2,
\qquad
\beta_0=9,
\qquad
J=\frac{2}{\beta_0}\ln\frac{\alpha_s(\mu_i)}{\alpha_s(\mu)},
$$

并用 $\exp(A_UJ)$ 做 T−S 通道的 RGR 演化（`scipy.linalg.expm`）；APV renormalon 和 `gluon_apv_renormalon_sum` 用广义指数积分实现，`gluon_t_minus_s_rgr_reference` 在自然尺度 $\mu_i=c\cdot2e^{-\gamma_E}/|z|$ 上可加 LRR 项。它们服务于 T−S ratio scheme 的长距/演化参照，不能替代完整两圈 LaMET 匹配核；`nf≠3` 时 RGR 函数显式拒绝 [15,34,43]。两圈端点/局域系数有 `_nnlo` 入口（`match_one(endpoint_order=2)`、`gluon_endpoint_factor`、`local_ratio_factor`），但两圈 LaMET 核 $g^{(2)}(\xi)$ 不在当前实现中，`matching_order=2` 明确拒绝 [14,16]。

### 8.6 Pseudo-ITD 与 LaMET 的等价位置

除直接在 $x$-空间 Fourier 做 LaMET 外，可以先形成 reduced pseudo-ITD：

$$
\mathfrak M_U(\nu,z^2,\mu)
=\frac{\mathcal M_U(\nu,z^2,\mu)}
{\mathcal M_U(0,z^2,\mu)},
$$

螺旋度用 odd-in-$z$ 的自旋相关不变振幅和对应的零点归一化；短距离 OPE 写为

$$
\mathfrak M_U(\nu,z^2,\mu)
=\int_0^1du\,C_U(u,z^2\mu^2,\alpha_s)\,
\mathfrak I_g(u\nu,\mu)+O(z^2\Lambda_{\mathrm{QCD}}^2),
$$

$$
\mathfrak M_H(\nu,z^2,\mu)
=\int_0^1du\,C_H(u,z^2\mu^2,\alpha_s)\,
\Delta\mathfrak I_g(u\nu,\mu)+O(z^2\Lambda_{\mathrm{QCD}}^2),
$$

其中 $C_U$ 与 $C_H$ 是通道相关核，不能把一个通道/重正化方案（HYP、ratio、hybrid）的系数不加修改地套到 thin-link 四维流方案。PyQCD 有 `ioffe_time_distribution` 等组件，但当前主线以 `hR → Fourier/准 TMD → hybrid matching` 为主；若使用 pseudo-ITD 路线，必须单独闭合核、归一和匹配 [1,16]。

### 8.7 文献与实现对照

- 梯度流方法基础：Lüscher、Lüscher–Weisz、Monahan–Orginos [11,12,28–31]；
- 非光锥 Wilson 线梯度流与端点/线质量：Brambilla–Wang [32,33]；
- 胶子 LaMET/准 PDF/短距 OPE：[40,41,44]；
- 胶子 TMD/匹配/CS 核/软函数：[45–52]；
- 非定域胶子算符重整化与核子胶子 PDF 现状：[53–59]；
- PyQCD 实现与证据边界：[7,9,15,16,42,43,60,61]。

文献结果与 PyQCD 源码/同提交文档冲突时，以源码与同提交文档为准；本地论文转排与导读文选只作公式追溯和术语对照 [62–65]。

---

### 8.8 算法形式：Fourier、CS 核与混合匹配

**本算法变量说明**：

- Fourier 变量：$h_R(z,b;P_z)$ 为正半轴坐标矩阵元；$z$ 网格以 fm 输入、在积分中换为 GeV$^{-1}$；$P_z$ 为纵向动量；$P_t=\sqrt{M_N^2+P_z^2}$；$\mathcal N=P_z^2/P_t^2$；$n_{\rm pts}$ 为细分节点数；$z_{\max}$ 为积分上限；$I(x)$ 为加权积分；$x\widetilde g(x)$ 为准 TMD；`x_grid` 为输出动量分数网格。
- CS 变量：$z_{\rm ref}$ 为选定的 $z$ 参考行；$R=h_R(z_{\rm ref},b;P_{z1})/h_R(z_{\rm ref},b;P_{z2})$ 为两动量比值；`errors` 为比值误差；`min_significance` 为最小显著性阈值；$s=\lvert R\rvert/\mathrm{err}$ 为显著性；$K(b)=\ln\lvert R\rvert/\ln(P_{z1}/P_{z2})$；`require_same_sign` 与 `k_clip` 为显式门控选项。
- 匹配变量：$x,y$ 为输出/输入动量分数网格；$\xi=x/y$；$\lambda_s$ 为无量纲大 $\lambda$ 截断；$S_I$ 为原始内禀软函数；$K(b)$ 为 CS 核；$\zeta_z=(2\lvert y\rvert P_z)^2$、$\zeta_{\rm ref}=(2p_{z,\rm scale})^2$；$\mathrm{rap}=\exp[\frac12\ln(\zeta_z/\zeta_{\rm ref})K(b)]$；$v=yg(y,b)\mathrm{rap}/\sqrt{S_I}$；$K_{\rm mat}$ 为 plus 离散核矩阵；$\mathrm{tree}$ 为树级插值；$\mathrm{matched}$ 为匹配结果；`proxy_terms`、`light_cone_matching`、`physical_acceptance` 为状态字段。

**算法 8.1（从 $h_R$ 到准 TMD、$K(b)$ 与 matched 结果）**

输入：$h_R(z,b;P_z)$、$z/b$ 网格、$P_z$、$\mu$、$x/y$ 网格、原始 $S_I$、显式 $K(b)$、匹配选项；输出：$x\widetilde g$、$K(b)$、matched 结果与 metadata。

1. **Fourier 准 TMD**：
    1. 检查 $z$ 从 0 开始、严格递增、有限；$P_z>0$；确定 $x$ 网格；令 $P_t=\sqrt{M_N^2+P_z^2}$（默认 $M_N=0.94$ GeV），$\mathcal N=P_z^2/P_t^2$。
    2. 在 $z$ 支撑内取 $n_{\mathrm{pts}}$ 均匀节点并逐列线性插值 $\operatorname{Re}h_R$、$\operatorname{Im}h_R$；将 $z$ 换算为 GeV$^{-1}$。
    3. 对每个 $x$：计算 $I(x)=2\int_0^{z_{\max}}dz[\cos(xP_zz)\operatorname{Re}h_R+\sin(xP_zz)\operatorname{Im}h_R]$（标准梯形权重）；令 $x\widetilde g(x)=I(x)/(2\pi P_z\mathcal N)$。
    4. 若启用尾部模型，按 7.6.3 节加尾；否则记录 $z_{\max}$ 截断；返回 $x\widetilde g$ 与 metadata。
2. **CS 核提取**：
    1. 选 $z_{\mathrm{ref}}=1$（或显式行）；检查两个正动量 $P_{z1}\ne P_{z2}$、同一 $z/b$、同一流时/方案；令 $R=h_R(z_{\mathrm{ref}},b;P_{z1})/h_R(z_{\mathrm{ref}},b;P_{z2})$。
    2. 若给 `errors`，检查非负且 `min_significance` 显式；令显著性 $s=|R|/\mathrm{err}$，$s<\texttt{min\_significance}$ 的点置 NaN；若 `require_same_sign` 且两动量矩阵元异号也置 NaN。
    3. 令 $K(b)=\ln|R|/\ln(P_{z1}/P_{z2})$；仅在显式给 `k_clip` 时截断；返回 $K$ 与门控掩码。
3. **混合匹配**：
    1. 验证 $x/y$ 网格均匀、严格递增、无零节点；令 $\lambda_s=\lambda_{s,\mathrm{fm}}/\mathrm{HBARC}\cdot P_z$；检查显式 `cs_kernel` 与原始 `soft_factor` $S_I$（不是平方根）。
    2. 对每个 $b$：令 $\zeta_z=(2\lvert y\rvert P_z)^2$，$\zeta_{\mathrm{ref}}=(2p_{z,\mathrm{scale}})^2$，$\mathrm{rap}=\exp[\frac12\ln(\zeta_z/\zeta_{\mathrm{ref}})K(b)]$，$v=yg(y,b)\cdot\mathrm{rap}/\sqrt{S_I}$。
    3. 组装 plus 核矩阵 $K_{\mathrm{mat}}$：对每个 $x$ 行计算 $g_0+g_i$ 分区核并用固定 $x$ 的减除项实现 plus；检查输出 $x$ 在 $y$ 支撑内。
    4. 令 $\mathrm{tree}=\operatorname{interp}(x;y,v)$，$\mathrm{matched}=\mathrm{tree}-(\alpha_sC_A/(2\pi))K_{\mathrm{mat}}v$；不做矩阵逆。
    5. Metadata 写 `status=one_loop_hybrid_matching_diagnostic`、proxy 项、`light_cone_matching=one_loop_gg_only_diagnostic`、`physical_acceptance=False`。
4. 返回傅里叶结果、$K(b)$、matched 结果与 metadata。

对应实现与已知限制见 [16,20,42]。

---

## 9. 多尺度外推、系统误差与物理接受

### 9.1 逻辑图：外推与误差控制

```mermaid
mindmap
  root((多尺度外推与误差控制))
    单点数据
      a格距 GeV^-1
      Pz GeV
      mpi GeV
      L空间格点数
      tau流时
      staple长度
      staircase顺序
    外推模型项
      xg0目标截距
      a² fx 与 a⁴ lx
      a²Pz² hx 混合
      dx除Pz²
      bx除Pz
      kx乘mpi²减mpi_phys²
      cx 乘 exp负L a mpi
    拟合算法
      按x收集rows
      设计矩阵A八列
      普通最小二乘lstsq
      协方差C与Cholesky L
      白化A_w L^-1 A
      白化B_w L^-1 B
      free参数xg0 fx dx kx
      固定lx hx bx cx为0
      设计矩阵秩与自由度
      条件数检测
      逐样本拟合得误差带
    系统与尾部
      共同流窗交集
      流时线性与AIC
      staple平台fit
      二维staircase差异
      lambda尾拟合
      hR_x tail补全
      Fourier截断误差
      尾部相对cut量级
    误差账本
      统计JK或bootstrap
      协方差秩Nc减1
      C2拟合区间
      平台窗口漂移
      组合量 P 在 t_ins
      kappa_F与j1 j2
      hbar c常数0.166 percent
      soft与rapidity未测
      matching与mixing未闭
      连续极限未完成
    验收清单
      几何场强门
      外态平台门
      方案转换门
      soft与CS门
      Fourier匹配门
      连续外推门
      状态与metadata
```

### 9.2 联合外推模型的推导与各项来源

对固定 $x$，把准 TMD/匹配后矩阵元（或 $x$-空间结果）写成多尺度函数 $f(x;a,P_z,m_\pi,L)$。PyQCD 使用 8 参数线性模型 [66]：

$$
\begin{aligned}
f(x;a,P_z,m_\pi,L)
={}&xg_0+a^2f_x+a^4l_x+a^2P_z^2h_x
+\frac{d_x}{P_z^2}+\frac{b_x}{P_z}\\
&+k_x\left(m_\pi^2-m_{\pi,\mathrm{phy}}^2\right)
+c_x e^{-L a m_\pi},
\end{aligned}
$$

其中 $a$ 以 GeV$^{-1}$ 计，$P_z,m_\pi$ 以 GeV 计，$L$ 为空间格点数。逐项来源/含义：

| 项 | 来源/含义 | 拟合参数含义 |
|---|---|---|
| $xg_0$ | 联合极限 $a\to0,P_z\to\infty,m_\pi\to m_{\pi,\mathrm{phy}},L\to\infty$ 的目标分布 | 物理外推截距 |
| $a^2 f_x$ | 标准 $\mathcal O(a^2)$ 格点离散化（Symanzik）修正 | 二次格距系数 |
| $a^4 l_x$ | 更高阶格距修正/拟合残留 | 四次格距系数 |
| $a^2P_z^2 h_x$ | 格距与动量混合的离散/高 twist 修正 | 交叉系统项 |
| $d_x/P_z^2$ | target-mass/幂次修正（twist-4 类） | 动量二次抑制项 |
| $b_x/P_z$ | 线性 $1/P_z$ 幂修正/有限动量系统项 | 动量线性抑制项 |
| $k_x(m_\pi^2-m_{\pi,\mathrm{phy}}^2)$ | 手征外推的一阶 π 质量修正 | 手征系数 |
| $c_x e^{-L a m_\pi}$ | 有限体积指数修正（最小像质量 / Lüscher 型） | 体积系数 |

对应设计矩阵行（代码顺序）：

$$
\mathbf A_i=
\left[1,\ a_i^2,\ a_i^4,\ a_i^2P_{z,i}^2,\
\frac1{P_{z,i}^2},\ \frac1{P_{z,i}},\
m_{\pi,i}^2-m_{\pi,\mathrm{phy}}^2,\
e^{-L_i a_i m_{\pi,i}}\right].
$$

把每个尺度的数据写成向量 $\mathbf d$（或矩阵 $B$ 含 bootstrap 副本），模型为 $\mathbf f=\mathbf A\mathbf c$。普通最小二乘解为

$$
\hat{\mathbf c}=(\mathbf A^T\mathbf A)^{-1}\mathbf A^T\mathbf d,
\qquad
\hat xg_0=\hat c_0,
$$

当设计矩阵列相关/点数不足时 $A^TA$ 奇异；代码要求数据自由度 `N_data - n_params > 0` 且设计矩阵满秩，否则抛 `ValueError`（`fit_hR_PDF_extrap`）。标准误差由残差估计：

$$
\chi^2=\frac{\|\mathbf d-\mathbf A\hat{\mathbf c}\|^2}{\max(N_{\mathrm{data}}-8,1)},
\qquad
\sigma_{\hat xg_0}
=\sqrt{\chi^2\left[(A^TA)^{-1}\right]_{00}}.
$$

协方差加权路径 `fit_hR_PDF_extrap_boot` 的代数：

1. 对每个 $x$ 收集 $B$（形状 $N_{\mathrm{data}}\times N_{\mathrm{rep}}$，每列一个 bootstrap/jackknife 副本）；
2. 对样本协方差 $C=\operatorname{cov}(B)$ 做 Cholesky 分解 $C=LL^T$（非正定/奇异时捕获 `LinAlgError`，警告并退回单位阵）；
3. 白化：
   $$
   A_w=L^{-1}A_{\mathrm{free}},\qquad
   B_w=L^{-1}B;
   $$
   白化后最小二乘残差范数 $\|\Delta_w\|^2=(B-Ac)^T C^{-1}(B-Ac)$，等价于协方差加权；设计矩阵只保留自由列；
4. bootstrap 路径固定高阶/混合系统项 $l_x=h_x=b_x=c_x=0$，自由拟合 $(xg_0,f_x,d_x,k_x)$（4 参数）；均值列与逐样本列用同一白化矩阵求解，得到 `xg0_mean` 与 `samples_out`；
5. 误差带由逐副本 `xg0` 样本标准差（`ddof=0`）给出；样本数不足 2 时为 NaN，不伪造误差。

**可识别性检查**：代码 `_require_extrap_identifiable` 检查自由设计矩阵的秩、自由度与条件数；若某 $x$ 点没有匹配数据、设计列相关或拟合失败，应报错/标状态，不能静默给出伪结果。高层联合外推需要多格距、多动量、多 π 质量/体积数据；只有单格距/单系综时无法估计这些系统项，模型即使能数值拟合也不代表连续极限 [4,8,66]。

### 9.3 流时、staple、staircase 与 Fourier 截断

#### 9.3.1 流时/流窗外推

小流时间展开在 $\hat\tau\to0$ 且满足流窗时有效；实际数据可在多个 $\hat\tau$ 上做线性小流时模型（如 $M(\hat\tau)=M_0+c\hat\tau$ 或 AIC 权重外推），但必须先检查共同流窗交集：不同 $\hat\tau$ 的 $r_{\mathrm{flow}}$ 不同，可用于比较的 $(z,b)$ 集合不同，跨流时比较只能在共同窗内进行。晚流时（如 $b\le4,\hat\tau\ge2$）没有共同窗格点时，不能把“窗内为空”当作“流时无关”；应标为不可判定或扩大 $b$ 轴后重新计算（$b$ 轴属于几何轴，必须重算 OPE 与缓存）[4,16,17]。

#### 9.3.2 Staple 长度与路径顺序

staple 长度 $\ell$ 是独立几何参数；类 Wilson 线算符在 $\ell\to\infty$ 时应趋于平台（或按指数衰减消除端点污染），代码提供 `scan_staple_length`/`fit_staple_plateau` 做常数平台拟合，异常/样本不足返回 NaN 状态。未扫描 $\ell$ 时，`L=|z|` 只是特定离散几何，不能宣称端点/软因子闭合。二维横向 staircase 的路径顺序不同也是离散算符系统误差；两种顺序必须在同一连续极限/同一匹配框架中分别处理，不能合并成同一数据集而不记录 [6,19,20]。

#### 9.3.3 大 $\lambda$ 尾、Fourier 截断与尾部误差

`fit_hR_lambda` 拟合 $l_1\lambda^{-a_1}e^{-\lambda/\lambda_0}$ 用于 $|z|$ 支撑之外的插值/外推；`hR_x` 的 `tail_model` 可选 `none`（只积到 $\lambda_{\max}$，截断误差未补）、`power_exp`（同一幂指数模型的 Gauss–Laguerre 尾积分）与 `la_nla`（长距渐近 $(C+B/\lambda)e^{-\eta\lambda}$ 的解析 $E_1$ 尾）。`quasi_tmd_pdf` 默认 `z_max=z_grid[-1]` 且不补尾，若数据支撑有限，$x\to0$ 或 $x$ 较大处的 Fourier 截断误差必须由系统扫描/尾模型估计；不能把 `tail_model="none"` 的输出当作无知尾误差的结果。metadata 中的 `tail_relative_to_cut`、`lambda_max`、`lambda_extra`、尾部参数必须进入误差账本 [16,37]。

### 9.4 误差账本与物理接受状态

**最低误差账本字段**：

1. **统计**：jackknife/bootstrap 误差、协方差条件数、样本秩/有效秩、窗口均值误差；$N_c$ 个组态的 delete-one 协方差秩最多 $N_c-1$。
2. **拟合/平台**：$C_2$ 拟合区间与敏感窗、ratio 平台窗、两态/单态拟合 $\chi^2/dof$、Q 值、参数相关矩阵、组合量 $P(t_{\mathrm{ins}})$ 的误差。
3. **流时/流窗**：各 $\hat\tau$ 的 $r_{\mathrm{flow}}$、共同窗/interior 子集、流时线性/AIC 外推、自然尺度/$\mu$ 变化。
4. **几何**：$\ell$ 平台、二维 staircase 顺序、有限体积 $e^{-L a m_\pi}$、边界/周期绕回。
5. **Fourier/匹配**：$z_{\max}$、`lambda_s`、尾部模型、Fourier 网格/插值、一圈 vs 两圈端点、singlet mixing、$\alpha_s$ 口径、匹配尺度。
6. **归一/方案**：$\kappa_F$、$j_1,j_2$、$C_0$ 新旧版本、$\hbar c$ 常数差异（0.166% 级）、分母 `complex/real` 模式。
7. **未测量项**：soft/rapidity、完整光锥匹配、连续极限；这些未闭合项不能以默认 proxy/旧产物替代。

PyQCD 现有真实运行汇总（12 组态、`diagnostic_only`、`physical_acceptance=false`）明确列出：输入/缓存与统计图表链可追溯，但 **soft/rapidity 未测量、微扰 light-cone matching 未施加、只有单一格距且无连续极限**；生产报告把统计中位、平台窗漂移、流时相对效应、staircase 相对 L2、soft/rapidity 和 matching/mixing 分列，不能把“数据链跑完”当成“物理接受” [8,9,60,61]。

### 9.5 一条物理完整链的最低验收清单

1. **几何/场强**：$V^\dagger V\approx\mathbf1$、流步长收敛、声明的流能量定义、Clover 反对称/对偶恒等式、端点/路径/颜色闭合、$b_\perp\to0$ 直线基准、$z\to0$ 局域极限、独立 $\ell$ 平台、二维 staircase 标签。
2. **外态**：真实核子 2pt/断连 3pt、源分辨与共享 conf/源索引、真空扣除、多个 $t_{\mathrm{sep}}$ 与插入时间、两步/多态拟合与有效振幅平台、协方差可辨识。
3. **流方案**：thin-link 四维 flow、共同流窗/流时扫描、$Z_U/Z_H$、线质量、$z=0$ 策略、$\kappa_F$ 独立验证及 provenance、端点阶数版本一致。
4. **非微扰重整化**：$Z_R$/hybrid 或 ratio/self 方案闭合、$C_0$ 版本、$j_1,j_2$、单位常数、协方差传播；重复乘线质量/重复 short-distance 检查。
5. **Soft/rapidity**：同几何 $Z_E$/soft 因子、SDR/rapidity subtraction、两个以上正 $P_z$ 的 CS 核提取与误差/同号门、不把 proxy 1 当测量。
6. **Fourier/匹配**：偶奇与归一约定固定、Hermitian 延拓/实虚部处理正确、尾部/截断误差量化、一圈/两圈核与 singlet mixing、$\alpha_s\to0$ 单位核、端点/匹配使用同一 $\alpha_s$ 与 $\hbar c$。
7. **连续/系统极限**：多 $a,P_z,\hat\tau,m_\pi,L$ 联合外推、协方差白化、设计矩阵可识别、误差账本；至少量化/排除 target-mass、higher-twist、有限体积、staple 与 Fourier 截断。
8. **状态管理**：`status`、`physical_acceptance`、`proxy_terms`、`light_cone_matching`、`window_mask`、`z0`/helicity 模式、cache SHA/conf 顺序全部可追溯；未闭合项显式列出，不能用旧 PDF/日志/图表代替当前验证。


---

### 9.6 算法形式：多尺度联合外推与 bootstrap 误差带

**本算法变量说明**：

- 输入/尺度：`rows` 为逐尺度数据行；$a$ 为格距（GeV$^{-1}$）；$P_z$ 为纵向动量（GeV）；$m_\pi$ 为 π 质量（GeV）；$m_{\pi,\rm phy}$ 为其物理值；$L_s$ 为空间格点数；$x$ 为动量分数；`max_x` 为 $x$ 窗口上限；$N_{\rm data}$ 为某 $x$ 点收集的数据行数。
- 模型参数：$xg_0$（连续极限截距）、$f_x$（$a^2$）、$l_x$（$a^4$）、$h_x$（$a^2P_z^2$）、$d_x$（$1/P_z^2$）、$b_x$（$1/P_z$）、$k_x$（手征项）、$c_x$（有限体积项）；设计矩阵行 $A_i$ 由这 8 个基函数组成；$\mathbf c$ 为参数向量，$\hat{\mathbf c}$ 为其估计。
- 数据/协方差：$\mathbf d$ 为均值数据向量；$B$ 为样本矩阵（每列一个副本）；$C=\operatorname{cov}(B)$ 为样本协方差；$L_{\rm chol}$ 为 $C=L_{\rm chol}L_{\rm chol}^T$ 的 Cholesky 因子；$A_w=L_{\rm chol}^{-1}A_{\rm free}$、$B_w=L_{\rm chol}^{-1}B$ 为白化矩阵；`free` 列在 bootstrap 路径为 $(xg_0,f_x,d_x,k_x)$，固定 $l_x=h_x=b_x=c_x=0$。
- 误差/状态：$\chi^2=\lVert d-A\hat c\rVert^2/\max(N_{\rm data}-8,1)$；$\sigma_{\hat xg_0}$ 为截距标准误；`samples_out` 为逐副本截距；`xg0_mean`/`xg0_std` 为均值/逐样本标准差（`ddof=0`）；样本数不足 2 或设计不可识别时写 `NaN`/报错，不伪造有限结果。

**算法 9.1（固定 $x$ 的 8 参数线性外推与协方差白化）**

输入：多尺度数据行（每行含 $a$、$P_z$、$m_\pi$、$L$、$x$、$h_R$ 与样本轴）、$x$ 网格、`max_x`、是否 bootstrap；输出：`xg0(x)`、误差带与可识别性状态。

1. 校验每行尺度/x/样本有限性及形状；筛选 $0\le x\le\texttt{max\_x}$；若某点无数据或设计矩阵不满秩，报错/标不可辨识。
2. 对每个目标 $x$ 执行：
    1. 构造设计矩阵的每一行 $A_i=[1,a_i^2,a_i^4,a_i^2P_{z,i}^2,1/P_{z,i}^2,1/P_{z,i},m_{\pi,i}^2-m_{\pi,\mathrm{phy}}^2,e^{-L_i a_i m_{\pi,i}}]$。
    2. 若普通最小二乘：解 $\hat c=\arg\min\lVert A c-d\rVert^2$；计算残差 $\chi^2=\lVert d-A\hat c\rVert^2/\max(N_{\mathrm{data}}-8,1)$ 与 $\sigma_{\hat xg_0}=\sqrt{\chi^2[(A^TA)^{-1}]_{00}}$。
    3. 若 bootstrap/协方差路径：从样本矩阵 $B$ 计算 $C=\operatorname{cov}(B)$ 并做 Cholesky 分解 $C=LL^T$；令 $A_w=L^{-1}A_{\mathrm{free}}$、$B_w=L^{-1}B$，固定 $l_x=h_x=b_x=c_x=0$，只解 $(xg_0,f_x,d_x,k_x)$；对每个副本重复得到 `samples_out`（若协方差非正定则捕获异常并警告回退）。
    4. 检查设计矩阵秩、数据自由度与条件数；失败则停止并返回状态而不是伪造有限参数。
    5. 由逐副本 `xg0` 计算样本标准差（`ddof=0`）；样本数 $<2$ 时写 NaN。
3. 汇总每个 $x$ 的 `xg0`、误差、样本、窗口与外推 metadata；返回。

对应实现见 [66]；联合外推只有在多 $a/P_z/m_\pi/L$ 数据覆盖下才有物理意义。

---

## 10. 可执行映射、公式索引与最小复现骨架

### 10.1 主链公式速查

| 阶段 | 主公式/对象 | 关键条件 | 来源/实现条目 |
|---|---|---|---|
| 流化 | $\dot V_\mu=Z_\mu[V]V_\mu,\ Z_\mu=P_{\mathrm{ah}}[\Omega_\mu V_\mu^\dagger]$ | $V^\dagger V=\mathbf1$、步长收敛 | [6,10] |
| 场强 | $F^{\mathrm{clov}}_{\mu\nu}=-\frac{i}{8}\sum_{q=1}^4(P_q-P_q^\dagger)$ | 去迹、反厄米组合、对偶表 | [5,18] |
| 非极化 | $O_U=T_U-S_U=(M_{ti;ti}+M_{tj;tj})-2M_{ij;ij}$ | even 取向、无 $1/2$ | [1,19] |
| 螺旋度 | $O_H=T_H-S_H$，physical 由 `component 1−2` 重建 | odd 取向、保留复数到 `Im R_H` | [19,21,22] |
| 断连 ratio | $C_3=\langle C_2O\rangle-\langle C_2\rangle\langle O\rangle$，$R=C_3/C_2$ | 至少 2 组态；源分辨；分母 nopol | [21,27] |
| 端点转换 | $Z_U=\kappa_F^2e^{-\delta m_A\lvert z\rvert}/c_{\perp\perp}^2$，$Z_H=\kappa_F^2e^{-\delta m_A\lvert z\rvert}/(c_{\parallel\perp}c_{\perp\perp})$ | 非零 $z$；$z=0$ 显式策略 | [14,23] |
| 短距 ratio | $C_0=1+\frac{\alpha_sC_A}{2\pi}[\frac56L_z+\frac83]$ | 新常数 $8/3$；旧 $3/2$ 不混用 | [15,34] |
| $Z_R$/hybrid | $\ln Z_R$ 参数化；$h_R$ 短距比值与长距 $Z_R$ 拼接 | 锚点连续、$Z_R$ 误差传播 | [35,37] |
| soft/SDR | $Z_E$ 矩形 Wilson 圈、$h_{\mathrm{MSbar}}$、$Z_O$、$h^{\mathrm{SDR}}$ | 同几何/流时/表示；不可用 proxy 冒充测量 | [20,38] |
| Fourier | $x\tilde g=\frac{1}{\mathcal N}\frac{1}{2\pi P_z}\int dz e^{-ixP_zz}h_R$ | $z$ 从 0 开始、正 $P_z$、尾部/截断控制 | [16,37] |
| CS 核 | $K(b)=\ln\lvert h_R(P_{z1})/h_R(P_{z2})\rvert/\ln(P_{z1}/P_{z2})$ | 同 $z,b,\mu$；误差/同号门；显式 $z_{\mathrm{ref}}$ | [16,20] |
| 匹配 | $C^{\mathrm{hybrid}}=\delta(1-\xi)+\frac{\alpha_sC_A}{2\pi}g(\xi,y)$ | 一圈；plus 处方；显式 $K,S_I$ | [16,42] |
| 联合外推 | 8 参数 $xg_0+a^2f_x+\cdots$ 设计矩阵 | 多尺度、协方差白化、可识别性 | [66] |

### 10.2 阶段—实现—数据契约映射

| 阶段 | 数学对象/函数职责 | 输入 → 输出（形状/字段） | 关键门/状态 | 参考条目 |
|---|---|---|---|---|
| 流化 | Wilson flow RK3、流能、$t_0$ | 裸 $U$ + $\hat\tau,\epsilon$ → $V_{\hat\tau}$、$E$ | 幺正性/步长/流定义 | [10] |
| 场强 | Clover/dual、直线 OPE/FF 对照 | $V$ → 6 个 Lor pair 场强 | 未去迹 legacy vs TMD 去迹区分 | [18] |
| 算符 | staple/二维 staircase、颜色闭合 | $V,z,b,L$ → $(2,4,6,n_z,n_b,N_t)$ | 端点/路径/颜色/虚部门 | [19] |
| 端点转换 | $Z_U/Z_H$、$z=0$、$\kappa_F$ | schema OPE → matched + metadata | 默认 $z=0$ NaN；physical_acceptance 硬门 | [14,23] |
| 核子两点 | `Cg5g4`、`nopol`、`pol35` | 传播子/顶点 → 源分辨 `complex128` $(source,dt)$ | 复数、反周期、共享 conf/源轴 | [24–26] |
| 断连 ratio | ensemble 协方差、JK/bootstrap | OPE + C2 → ratio/JK/误差 | $N_c\ge2$、显式 conf 顺序、分母模式 | [21] |
| 平台/提取 | 两态模型、`plateau_c0`、SNR horizon | C2 + ratio → `c0`/状态 | 激发态/窗口/协方差秩/不可辨识 | [27] |
| 短距 OPE | 局域 NLO 系数、$Z_{\mathrm{MS}}$ norm/abs、$C_0$ | $\alpha_s,L_z$ → 系数/参照 | 新旧 $c_0$ 常数、$j_1,j_2$ 输入 | [15,34] |
| $Z_R$/hybrid | `th_hB`、`fit_ZR`、`hR_z_Pz`、`hR_x` | $c_0$ 样本 + 格距 → $Z_R$/$h_R(\lambda)$/准 PDF | 21 参数、锚点、尾部、复数限制 | [35,37] |
| Soft/SDR | $Z_E$、$h_{\mathrm{MSbar}}$、$Z_O$ | gauge+矩阵元 → $h^{\mathrm{SDR}}$ | 同几何/流时/表示；真实链未测量 | [38] |
| Fourier/CS/匹配 | `quasi_tmd_pdf`、`cs_kernel_two_momentum`、`tmd_matching_hybrid` | $h_R$ + 显式 $K,S_I$ → matched 准 TMD | 正 $P_z$、误差门、无隐式 clip、一圈限制 | [16,42] |
| 胶子核/矩/RGR | gg/gq 核、ratio 核、OPE 矩、RGR | 运动学/通道 → 核/矩/演化矩阵 | 版本/因子 2 契约、$n_f=3$ 限制 | [43] |
| 联合外推 | 8 参数模型、协方差白化 | 多尺度 $rows$ → $xg_0(x)$/误差 | 可识别性、多 $a/P_z/m_\pi/L$ 数据 | [66] |
| 缓存/契约 | canonical JSON+SHA、HDF5 唯一 dataset | 数组+contract → HDF5/loader | shape/dtype/finite/身份严格匹配 | [4,24] |

### 10.3 最小调用骨架（示例，不是本轮新运行结果）

以下仅列依赖顺序与关键参数，具体轴/状态必须以源码契约为准：

```python
# 1) 流化 + full-channel OPE（逐组态、逐流时间独立执行；同次调用内复用场强）
V_tau = wilson_flow(U, tau, eps=0.01)
ope = full_channel_tmd_ope_time(
    V_tau, z_list, b_list, z_dir=2, b_dir=0, L=staple_length,
    color_normalization="fundamental_trace",
)  # (2, 4, 6, nz, nb, Nt)

# 2) 可选有限流端点转换（不是光锥 LaMET 匹配）
matched, meta = match_one(
    ope, tau=tau, a_fm=a_fm, mu_gev=mu, alpha_s=alpha_s,
    z0_policy="spin2_local" if use_spin2_local else "nan",
    helicity_mode="helicity_physical",
    window_mask=flow_window_mask,
    kappa_F=kappa_F,  # 仅在独立归一化验证后传入
)
# meta["light_cone_matching"] == "not_applied"

# 3) 断连 ratio：显式 conf_ids 顺序、source-resolved C2、共享 JK/bootstrap 轴
result = calculate_gradient_flow_tmd_ratios_from_configurations(
    ope_by_conf, twopt_by_conf, conf_ids,
    tseps=tseps, b_values=b_values,
    denominator_mode="complex",
    do_jackknife=True,
    store_jackknife_samples=True,
)

# 4) 基态平台/拟合（窗口需通过 C2 SNR horizon 与平台/秩检查）
c0 = plateau_c0(ratio, dt_max=dt_max, dt_start=dt_start,
                dt_end=dt_end, cut=cut)

# 5) 显式选择重整化/提取路径：self_renormalize 或 hybrid/Z_R 或 SDR；
#    Fourier / CS / hybrid matching 的输入要显式提供并记录
# xg = quasi_tmd_pdf(hR_z, z_fm, b_fm, pz_gev=...)
# K  = cs_kernel_two_momentum(c0_pz1, c0_pz2, pz1_gev, pz2_gev,
#                             z_ref=1, errors=errs, min_significance=...)
# xg_matched = tmd_matching_hybrid(..., cs_kernel=K, soft_factor=S_I,
#                                  x_tmd=yg, ...)
```

### 10.4 上游验证入口（说明，不冒充本轮执行）

PyQCD 文档给出的契约/冒烟入口包括 [2,4,15]：`python -m pyqcd.testing.demos.tmd_gradient_flow`、`python -m pyqcd.testing.tmd.pdf_workflow --smoke`、`python -m pyqcd.testing.tmd.verify_pdf_workflow <run_dir>`、`python -B -m pyqcd.testing._gradient_flow_gluon_contract`、`_gluon_matching_short_distance_contract`、`_tmd9_hybrid_contract`、`python -B -m pyqcd.testing.tmd.audit_finite_b_inputs --run-dir <run_dir> --conf-ids <ids> --out <audit.json>`。这些入口证明代码契约/形状/受控数值或诊断链，不替代真实核子三点、soft/rapidity、完整匹配和连续极限；本次文档任务未运行 PyQCD 测试/GPU/真实系综。

---

## 11. 常见错误、边界与自检

### 11.1 常见混淆与错误处置

| 现象/错误 | 根因 | 正确处理 |
|---|---|---|
| 把梯度流当 rapidity subtraction | 流只平滑 UV，不消除软/快度演化 | soft/rapidity 必须同几何独立测量；$Z_E$/$S_I$ 与流场/表示/几何匹配 [4,38] |
| 三维 flow 或 HYP 场套四维 thin-link 系数 | scheme 不同；HYP 是预涂抹 | 固定 thin-link + 4D flow；3D/HYP 需独立系数与方案 [1,13] |
| `tau`/`t` 混用、`fm_to_GeV` 与 `HBARC` 混用 | 无量纲 $\hat\tau$ vs GeV$^{-2}$；0.166% 常数差 | 显式换算；同一公式固定同一 $\hbar c$ 口径 [14,15] |
| 直线 OPE 冒充 TMD | 缺非零 $b_\perp$ / 横向 Wilson 线 | 非零 $b_\perp$、finite $\ell$、staircase 几何齐备才称 TMD [2,6] |
| `b_perp` 有参数但路径空段/端点错 | 几何错误 | 逐段检查链接/端点/链长；$b=0$ 才退化为直线基准 [6] |
| 把 $z=0$ 代入非局域端点公式 | Wilson 线退化 | 默认 `z=0` NaN；仅显式 `spin2_local`（非极化）或 `legacy_endpoint` 诊断 [23] |
| dual 符号/端点放错 | 坐标系 $\epsilon^{xyzt}$ 与 Wick 相位约定不同 | 用 $\frac12\epsilon$ 表/源恒等式 $\widetilde F_{tx}=-F_{yz}$ 等；dual 原点端点约定统一直到最终 [1,18] |
| 把 `channel=1, component=0` 当物理螺旋度 | 原始 OPE 的 combined 是历史 $T_H+S_H$ | 物理目标 `component 1−2 = T_H−S_H`，再取 odd/`Im` [19,21] |
| 提前对 `pol35` 取实/虚部 | 相位信息在统计/协方差之前 | 全复数完成 vacuum subtraction、ratio、JK/bootstrap；最后取 `Re[-iR_H]=Im R_H` [20,21] |
| 用 `pol35` 当分母或 `complex`/`real` 混用 | 分母约定未声明 | 分母固定 channel0 `nopol`；显式声明 `denominator_mode`；跨模式比较说明相位差 [20] |
| 单组态做断连三点 | 真空扣除恒等为零 | 至少 2 config 做 JK；单 config 只允许诊断/报错 [27] |
| 固定插入点只看 $B_{00}$ 显著度 | $B_{00}$ 与 $B_{01}$ 强相关；$C_2$ 噪声放大 | 检查有效振幅平台、$C_2$ SNR horizon、组合量 $P(t_{\mathrm{ins}})$、窗口/多 $t_{\mathrm{sep}}$ [4,17,27] |
| 不处理协方差秩亏 | $N_c$ 个 JK 复制品秩 $\le N_c-1$ | 限制参数/使用 plateau 备份/报告不可辨识；不得伪逆冒充约束 [4,67] |
| 把 `self_renormalize` 当完整 $Z_R$ | 它只是 $z=0$ 形状归一诊断 | 完整方案需 $Z_R$/hybrid + soft/rapidity；metadata 写明 [24,35,37] |
| 新/旧 $c_0$ 混用 | 旧常数 $3/2$，新常数 $8/3$ | 同一表只用一套并记录入口/参数；不要相加或相互替代 [15,16,34] |
| 在 hybrid 后又乘线质量 | 非微扰 ratio/hybrid 已包含线质量减除时重复 | 检查方案是否已吸收线质量；避免重复乘 $e^{-\delta m\lvert z\rvert}$ [1,37] |
| `soft_factor=1` / `cs_kernel=0` 当测量值 | 默认代理 | 显式传入并在 metadata 标 proxy；`physical_acceptance=False`；不得用默认值掩盖未测量 [16] |
| 隐式 clip CS 核/用 $z=0$ 提取 | 默认行为不同/归一点噪声 | 生产用 `cs_kernel_two_momentum(z_ref=1,...)`；`k_clip` 只在显式 opt-in 时使用；误差/同号门控 [16] |
| 混用 `C_gluon_ratio` 与 `gluon_ratio_kernel` | 历史公式差因子 2/多项式项 | 按参考约定与契约选定同一版本并记录 [15,42,43] |
| 把 `hR_x` 与 `quasi_tmd_pdf` 的 Fourier 归一化相加 | $1/\pi$ 与 $1/(2\pi P_z)$、$P_z^2/P_t^2$ 不同 | 明确入口/约定；不能同时叠加 [16,37] |
| 单格距/单系综就宣物理结果 | 无连续极限/多尺度扫描 | 只写 `diagnostic_only`；列出未验证项 [4,8] |
| 用旧 PDF/日志/拼图当当前验证 | 历史产物≠当前工作树本轮验证 | 明确来源、提交、运行条件与退出码；未运行项标“未执行” [4,63] |

### 11.2 自检清单（提交/合并前）

1. **引用与来源**：正文所有引用均为文末编号；没有游离路径/网址；每条参考文献的路径/行号/固定提交可核对；本次来源基准和外部镜像一致性已记录。
2. **公式链一致**：非极化 $T_U-S_U$、螺旋度 $T_H-S_H$、`component 1−2`、even/odd 取向、复共轭/相位顺序无自相矛盾；每处转换的 $\hbar c$、$\alpha_s$、$\kappa_F$、$z_s$ 口径明确。
3. **实现状态**：未把已测试/原型/诊断状态写成真实数据验证；soft/rapidity、完整匹配、连续极限、$\kappa_F$、$j_1,j_2$ 等缺口显式列出。
4. **数值可复现**：输入数组轴、shape、dtype、finite、cache SHA、conf 顺序、seed/重采样数、流窗/拟合窗口、尾部模型与误差账本可追溯。
5. **文档质量**：思维导图/Mermaid 语法可解析；数学公式、表格、代码围栏闭合；无尾随空白；严格格式审计与文档构建通过。

### 11.3 文献与来源的维护边界

本地论文转排、上游 PDF、PyQCD 子模块与同提交文档均为只读参考；引用冲突时以 PyQCD 源码/同提交文档为准。本库对 `runs/` 的索引与边界由 [63] 维护；PyQCD 固定提交/来源由 [64] 维护；吸收与版本差异见 [36] 及 [65]。新增引用时应优先复用已有编号源，避免把同一文件拆成大量重复条目；若引用新论文或新源码行，按同一序号体系统一加入文末。引用体例参照 PyQCD dev63 README [68]。

---

## 参考文献
> 正文采用学术论文式方括号编号引用，按首次出现顺序编号为 `[1]`–`[N]`；完整来源、路径、行号、固定提交与用途统一列于本节，正文不穿插路径或网址。来源类别、分组标题与每条来源的独立说明方式参照 PyQCD dev63 README 的致谢/来源体例；文末给出按类别的编号索引。
>
> **来源基准**：A/B 组 PyQCD 条目以仓库内只读子模块 `refer/git-rep/PyQCD` 固定提交 `c3a788c5484b57378e1ab7b65ade47f913ba645e`（0.5.22，MIT License；上游 <https://gitlab.itp.ac.cn/ZhangXin8069/PyQCD>）为持久引用；本次按用户指令先读取的外部镜像 `~/PyQCD` 为 `dd992e9dc4ad521600a78a09c7c664f202c0ee90`，所引用核心文件逐字节一致。论文条目只登记本地转排或只读 PDF 路径，不复制原文。

### 来源类别索引
- **A. PyQCD 源码（参考实现）**：[10]、[14]、[16]、[18]、[19]、[21]、[23]、[24]、[25]、[26]、[27]、[34]、[35]、[37]、[38]、[39]、[42]、[43]、[66]
- **B. PyQCD 同提交技能与文档（源码约定与边界）**：[1]、[2]、[3]、[4]、[5]、[6]、[7]、[8]、[9]、[13]、[15]、[17]、[20]、[22]、[60]、[61]、[67]
- **C. 本地论文转排（`refer/papers/`）**：[11]、[28]、[30]、[32]、[40]、[44]、[45]、[46]、[55]、[62]
- **D. 上游原始论文（`refer/git-rep/PyQCD/refer/papers/`）**：[12]、[29]、[31]、[33]、[41]、[47]、[48]、[49]、[50]、[51]、[52]、[53]、[54]、[56]、[57]、[58]、[59]
- **E. 本库规则、吸收记录与引用体例**：[36]、[63]、[64]、[65]、[68]

### 参考文献列表

**[1] PyQCD — 胶子 unpolarized/helicity flow matching 推导笔记**（来源类别 B）

`refer/git-rep/PyQCD/skills/donghx/Markdown/gluon_gradient_flow_matching.md`，行 `1-1178`

详细推导四维 Wilson flow、Euclidean/Minkowski 约定、辅助场 Wilson-line matching、端点系数/线质量、unpolarized/helicity 因子与 LaMET/pseudo-ITD 层次。

**[2] PyQCD — pyqcd-tmd-chain 全链导航**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-tmd-chain/SKILL.md`，行 `1-105`

给出梯度流胶子 TMD-PDF 六阶段接口地图、最小门、完成条件与状态降级措辞。

**[3] PyQCD — pyqcd-tmd-algorithm 算法契约**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-tmd-algorithm/SKILL.md`，行 `1-148`

给出 Step 0 算法契约、推荐数据流、分析四道门、停止条件与实现边界。

**[4] PyQCD — TMD 验证与缓存契约参考**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-tmd-algorithm/references/validation.md`，行 `1-323`

给出四种证据状态、门控顺序、canonical persistence gates、ratio 分析层错误案例、轴扩展与数据审计经验。

**[5] PyQCD — 胶子裸观测量物理契约**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-gluon-renorm/references/physics-contract.md`，行 `1-164`

给出方向/量纲、链接归一、Clover/dual、Wilson line 结构、Fourier 约定与未闭合 blocker 列表。

**[6] PyQCD — TMD 几何参考**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-tmd-algorithm/references/geometry.md`，行 `1-289`

给出坐标与量纲、Wilson flow/Clover/对偶/staple 几何、流窗、二维 staircase、直线 OPE 通道与几何验证门。

**[7] PyQCD — 梯度流重整化核子胶子 TMD-PDF 报告**（来源类别 B）

`refer/git-rep/PyQCD/docs/report_gluon_tmd_gradient_flow_20260828.tex`，行 `1-789`

给出六阶段总览、算法与源码落点、状态/极限/证据等级、未验证项与参考索引。

**[8] PyQCD — 梯度流核子胶子 TMD-PDF 全链计算结果汇总**（来源类别 B）

`refer/git-rep/PyQCD/docs/summary_tmd_full_production_20261101.md`，行 `1-73`

记录 12 组态真实运行的产物/资源/平台质量/风险与 diagnostic_only、physical_acceptance=false 状态。

**[9] PyQCD — 12 组态 TMD 全链生产报告**（来源类别 B）

`refer/git-rep/PyQCD/docs/report_tmd_full_production_20261101.tex`，行 `1-327`

展示 12 组态生产结果、ratio/平台/CS/Fourier 诊断、误差账本与未闭合项。

**[10] PyQCD — 梯度流（Wilson flow）数值引擎与约定**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_gradient_flow.py`，行 `1-110,195-564`

给出 Wilson flow 连续方程、6-staple Ω_μ、P_ah 投影、RK3 公式、su3_exp、流能量与 t0 尺度设定；规定数组轴序、方向标签与无量纲 tau=t/a²。

**[11] Lüscher 2010 — Wilson flow 的性质与用途（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Properties_Uses_Wilson_Flow_latex/`

对应 arXiv:1006.4518；本地英中 LaTeX 转排，用于推导和术语核对。

**[12] Lüscher 2010 — Properties and uses of the Wilson flow in lattice QCD**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Properties_and_uses_of_the_Wilson_flow_in_lattice_QCD_Luscher_2010.pdf`

Wilson flow 方程、平滑性、RK3 与 t0 尺度定义的上游原始文献。

**[13] PyQCD — Gradient-flow quark/gluon PDF 项目交接文档**（来源类别 B）

`refer/git-rep/PyQCD/docs/gradient_flow.md`，行 `1-895`

记录 thin-link 4D flow 与 3D/HYP 的区别、N406 外推约定、GF-to-quasi 与 LaMET 两步链、当前未解决项与历史交接。

**[14] PyQCD — 两圈端点与局域归一化系数**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_nnlo.py`，行 `1-120,223-248,368-437,461-507`

给出两圈有限转换 D_Γ、胶子端点 U/H/P 的严格级数逆、短距 C0 的 NLO/NNLO 系数及 ħc 约定；明确不包含两圈 LaMET 核。

**[15] PyQCD — 胶子短距 OPE/匹配/RGR 参考**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-gluon-renorm/references/gluon-short-distance.md`，行 `1-107`

给出 a_s 与 a_bar 口径、L_z、局域 NLO 表、Z_MS、C0、ratio/direct/hybrid 核、OPE 矩与 RGR/LRR 的约定和边界。

**[16] PyQCD — 准 TMD 提取、CS 核、hybrid matching 与 SFTX**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_tmdextract.py`，行 `1-125,133-327,433-497,535-975,1032-1098`

给出 quasi_tmd_pdf/quasi_pdf_gluon/ioffe_time_distribution、scheme_c0 历史入口、CS 核、flow_scale_mask、soft_function_intrinsic、tmd_matching_hybrid 与 SFTX 系数。

**[17] PyQCD — 梯度流胶子准 TMD 比值分析笔记**（来源类别 B）

`refer/git-rep/PyQCD/docs/gluon_tmd_analysis_notes_20261029.md`，行 `1-345`

记录复比值、流窗、配对 JK、功效、平台、协方差秩、轴扩展、缓存隔离与数据审计的实测经验。

**[18] PyQCD — Clover/对偶场强与直线 OPE 内核**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py`，行 `1-170,900-1106,1200-1706`

给出四叶 Clover 场强、½ε 对偶张量、Lorentz pair 指派、直线 Wilson 线 OPE 与固定规范 FF 对照；记录 legacy 未去迹与 TMD 去迹的差异。

**[19] PyQCD — 胶子 TMD 算符、staple 与矩阵元**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_tmd.py`，行 `1-180,237-310,480-885,888-1214`

给出三段 staple Wilson 线、二维 staircase、颜色闭合、full-channel OPE schema、梯度流矩阵元、自重整化比值、invariant amplitude 与早期 CS 入口。

**[20] PyQCD — TMD 重整化参考**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-tmd-algorithm/references/renormalization.md`，行 `1-211`

给出 finite-flow endpoint conversion、断连 ratio、source-resolved 双极化 C2、软/Z_R/hybrid、CS/匹配与统计边界。

**[21] PyQCD — 断连 ratio、delete-one jackknife 与显式 b 轴**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/analysis/_gradient_flow_ratio.py`，行 `399-601,639-892,1055-1175,1296-1427,1880-1974`

给出 covariance_ratio_estimator 的复数中心量/JK/误差、ratio-v2/v3 轴、显式 conf_ids 顺序与 source-resolved 审计字段、physical_helicity_ratio 相位投影。

**[22] PyQCD — Gradient Flow for Gluon Unpolarized and Helicity Operators**（来源类别 B）

`refer/git-rep/PyQCD/skills/donghx/Markdown/gradient_flow_gluon.md`，行 `1-899`

补充给出 Wilson-line 算符、辅助场、parallel/perp 分解、Minkowski/Wick 旋转、GF decaying 系数、helicity 限定与数据顺序。

**[23] PyQCD — 有限流端点转换与接受门**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_gradient_flow_quasi.py`，行 `1-100,131-226,266-587`

给出 c_parallel/c_perp、delta_m、Z_U/Z_H、z=0 局域 spin-2、kappa_F、endpoint_order、helicity_mode 与 physical_acceptance 硬门。

**[24] PyQCD — canonical cache、极化 C2 与流水线重整化**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/pipeline/_tmd9.py`，行 `514-903,1630-1790,1982-2081,3736-3974`

给出 canonical JSON+SHA-256+HDF5 契约、source-resolved nopol/pol35 C2、compute_2pt_polarizations_multi、self_renormalize 与 tmd_renormalize_hybrid。

**[25] PyQCD — DeGrand-Rossi γ 矩阵与质子插值算符**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/lattice/_gamma.py`，行 `440-501`

给出 Cg5/Cg5g3/Cg5g4/offdiag 变体的 Γ_src、Γ_sink，其中 γ7=γ3γ1；说明 Cg5g4=γ7γ4。

**[26] PyQCD — 核子两点极化投影**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/pipeline/_steps.py`，行 `2150-2255`

给出 TWO_POINT_POLARIZATIONS、nopol=0.5(γ0+γ4)、pol35=P+(iγ3γ5) 与 Cg5g4 共享 Dirac 收缩的源码约定。

**[27] PyQCD — 断连三点 ratio、平台与状态元数据**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/analysis/_tmd_ratio.py`，行 `1-120,271-338,610-1313,1516-1812`

给出 C3/C2 模型 R=c0+c1 e^{-dE dtau}+c1 e^{-dE(dt-dtau)}、_run_disconnected_ratio、run_disconnected_tmd_ratio、select_plateau_window、plateau_c0 与 fit/plateau 状态字段。

**[28] Monahan–Orginos 2017 — 准部分子分布与梯度流（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Quasi_PDF_Gradient_Flow_latex/`

对应 arXiv:1612.01584；用于流化 quasi-PDF 方案与自重整化的背景对照。

**[29] Monahan–Orginos 2017 — Quasi parton distributions and the gradient flow**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Quasi_parton_distributions_and_the_gradient_flow_Monahan_Orginos_2017.pdf`

梯度流准部分子分布方案与流化算符背景。

**[30] Lüscher–Weisz 2011 — 梯度流微扰分析（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Perturbative_Analysis_Gradient_Flow_latex/`

对应 arXiv:1101.0963；用于梯度流微扰展开和幂次计数核对。

**[31] Lüscher–Weisz 2011 — Perturbative analysis of the gradient flow in non-abelian gauge theories**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Perturbative_analysis_of_the_gradient_flow_in_non-abelian_gauge_theories_Luscher_Weisz_2011.pdf`

梯度流微扰展开与有限性分析。

**[32] Brambilla–Wang — 梯度流中的非光锥 Wilson 线算符（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Off_LightCone_Wilson_Line_Flow_latex/`

对应 arXiv:2312.05032；给出 Wilson 线辅助场匹配、端点系数与线质量的一圈结果。

**[33] Brambilla–Wang 2024 — Off-lightcone Wilson-line operators in gradient flow**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Off-lightcone_Wilson-line_operators_in_gradient_flow.pdf`

非光锥 Wilson 线算符在梯度流下的辅场匹配与一圈端点/线质量系数；对应 arXiv:2312.05032。

**[34] PyQCD — 胶子短距 OPE、C0 与 RGR/LRR 参照**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_gluon_short_distance.py`，行 `1-90,155-594`

给出局域 T/S/T-S spin-2 系数、标量系数、投影关系、Z_MS norm/abs、zeta_eff、K_norm、C0 与 T-S RGR/LRR 参照。

**[35] PyQCD — Z_MS、Z_R 与 h_B 参数化拟合**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_zr.py`，行 `1-120,229-368,544-627,925-1012`

给出 Z_MS 一圈式、th_ZR/th_hB 分段参数化、build_hB_dataset、fit_ZR 与逐样本 fit_ZR_samples。

**[36] MyQCD — PyQCD 0.5.22 吸收记录**（来源类别 E）

`docs/absorb_pyqcd_20261226.md`，行 `1-95`

本地记录胶子匹配/短距系数等吸收处置与未验证边界。

**[37] PyQCD — hybrid 拼接、lambda 尾与 Fourier 尾部**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_hybrid.py`，行 `1-574`

给出 z<z_s/长距拼接、连续锚点 eta_s、hR_lambda 拟合与插值外推、hR_x 的 cos/hermitian 变换与 tail_model。

**[38] PyQCD — 矩形 Wilson 圈软因子与 SDR 链**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_soft.py`，行 `1-85,97-473`

给出 Z_E、sqrt(Z_E)、rapidity subtraction、一圈 MS-bar 参考矩阵元、Z_O 与完整 SDR 链。

**[39] PyQCD — 矩形 Wilson 圈定义**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/gauge/_observables.py`，行 `285-371`

给出 rectangle 路径 +μ^R -> +ν^T -> -μ^R -> -ν^T、回程 U†、Re Tr/Nc 归一以及 R=0/T=0 单位圈快速路径。

**[40] LaMET 中的胶子部分子分布（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Accessing_Gluon_PDF_LaMET_latex/`

对应 arXiv:1808.10824；用于胶子 quasi-PDF 的匹配核与算符背景。

**[41] Accessing gluon parton distributions in large momentum effective theory**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Accessing gluon parton distributions in large momentum effective theory.pdf`

胶子 LaMET 分布与匹配核的原始文献之一。

**[42] PyQCD — g0..g3 plus 离散矩阵与旧胶子 ratio 核**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_matching.py`，行 `1-90,127-369,536-589`

给出分区匹配核 g0..g3、Si 截断项、plus 处方离散矩阵 _matching_matrix、hR_PDF 与旧 C_gluon_ratio 入口。

**[43] PyQCD — 胶子 gg/gq 匹配核、ratio 核、OPE 矩与 RGR**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_gluon_matching.py`，行 `1-160,200-718,750-964,1046-1098`

给出 gg/gq 动量/坐标一圈核、unpolar_c 三段 ratio 核、hybrid Si 附加、direct delta、leading-twist OPE 矩、ratio moment shift、LO splitting 与 T-S RGR/APV。

**[44] 胶子伪分布的短距行为（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Gluon_Pseudo_Short_Distances_latex/`

对应 arXiv:1910.13963；用于短距 OPE、ratio 方案与混杂修正的背景。

**[45] 从准 TMD 波函数确定 Collins–Soper 核（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/CS_Kernel_Quasi_TMDWF_latex/`

对应 arXiv:2204.00200；用于两动量准 TMD 比值与 CS 核提取的文献对照。

**[46] LaMET 计算 TMD 软函数（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/TMD_Soft_Function_LaMET_latex/`

对应 arXiv:2005.14572；用于矩形 Wilson 圈软因子和 SDR 的文献背景。

**[47] Zhu et al. 2022 — Gluon transverse-momentum-dependent distributions from LaMET**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Gluon_Transverse-Momentum-Dependent_Distributions_from_Large-Momentum_Effective_Theory_Zhu_2022.pdf`

胶子 TMD 的 LaMET 匹配与 TMD 因子化背景。

**[48] Schindler et al. 2022 — One-loop matching for gluon lattice TMDs**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/One-loop_matching_for_gluon_lattice_TMDs_Schindler_2022.pdf`

胶子格点 TMD 的一圈匹配核对照文献。

**[49] Xie et al. 2025 — Leading-twist gluon TMD distributions from LaMET**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Leading-twist_gluon_transverse_momentum_dependent_distributions_from_large-momentum_Xie_2025.pdf`

leading-twist 胶子 TMD 匹配核与投影的近期文献对照。

**[50] Nonperturbative determination of Collins–Soper kernel from quasi-TMD wave functions**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Nonperturbative Determination of Collins-Soper Kernel from Quasi Transverse-Momentum Dependent Wave Functions.pdf`

两动量准 TMD 比值提取 CS 核的格点文献。

**[51] Ji et al. 2019 — TMD soft function from LaMET**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/TMD_Soft_Function_from_Large-Momentum_Effective_Theory_Ji_2019.pdf`

LaMET 软函数与矩阵元因子化的背景。

**[52] Lattice-QCD calculations of TMD soft function through LaMET**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Lattice-QCD Calculations of TMD Soft Function Through Large-Momentum Effective Theory.pdf`

格点上计算 TMD 软函数的 LaMET 路线。

**[53] Gavriel et al. 2024 — Renormalization of nonlocal gluon operators on the lattice**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Renormalization_of_nonlocal_gluon_operators_on_the_lattice_Gavriel_2024.pdf`

非定域胶子算符格点重整化与混合的背景。

**[54] Zhang et al. 2022 — Renormalization of TMD parton distribution on the lattice**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Renormalization_of_transverse-momentum-dependent_parton_distribution_on_the_lattice_Zhang_2022.pdf`

格点 TMD 算符自重整化与 Wilson 线几何的背景。

**[55] 核子胶子 PDF 的 LaMET 格点计算（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/First_Nucleon_Gluon_PDF_LaMET_latex/`

对应 arXiv:2505.13321；用于核子胶子分布格点计算现状的对照。

**[56] NieMiera et al. 2025 — Systematic study of the self-renormalized nucleon gluon PDF**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Systematic_Study_of_the_Self-Renormalized_Nucleon_Gluon_PDF_in_Large-Momentum_Effective_NieMiera_2025.pdf`

自重整化核子胶子 PDF 的系统研究，梯度流方案与 hybrid/ratio 背景。

**[57] Unpolarized gluon PDF of the nucleon from lattice QCD in the continuum limit**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Unpolarized gluon PDF of the nucleon from lattice QCD in the continuum limit.pdf`

核子非极化胶子 PDF 连续极限格点计算对照。

**[58] Edwards et al. 2026 — Accessing the gluon momentum fraction of nucleons through gradient flow**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Accessing_the_Gluon_Momentum_Fraction_of_Nucleons_through_the_Gradient_Flow_Edwards_2026.pdf`

梯度流方法研究核子胶子动量分数的近期文献。

**[59] Suzuki 2013 — Energy-momentum tensor from the Yang-Mills gradient flow**（来源类别 D）

`refer/git-rep/PyQCD/refer/papers/Energy-momentum_tensor_from_the_Yang-Mills_gradient_flow_Suzuki_2013.pdf`

流能量密度、SFTX 与局域算符匹配的背景文献。

**[60] PyQCD — 流时稳定性与统计能力报告**（来源类别 B）

`refer/git-rep/PyQCD/docs/report_gluon_tmd_flow_scan_20261029.tex`，行 `1-1016`

记录 9 组态诊断 run 的流窗、配对差值、流时漂移、平台与统计功效分析。

**[61] PyQCD — TMD 全链生产计划**（来源类别 B）

`refer/git-rep/PyQCD/docs/plan_tmd_full_production_20261101.md`，行 `1-230`

记录 12 组态生产范围、资源门、物理状态边界与阶段验收。

**[62] 格点 QCD 部分子物理精华论文选（本地 LaTeX 转排）**（来源类别 C）

`refer/papers/Essential_Papers_on_Lattice_QCD_Parton_Physics_latex/`

本地导读文选（另含中文目录 `refer/papers/格点QCD部分子物理精华论文选_latex/`），含梯度流与胶子 PDF/TMD 章节。

**[63] MyQCD — refer 目录规则**（来源类别 E）

`refer/AGENTS.md`，行 `1-47`

记录 refer 目录职责、PyQCD 只读映射、runs/ 入口与引用边界。

**[64] MyQCD — PyQCD 外部源码参考说明**（来源类别 E）

`refer/git-rep/README.md`，行 `1-61`

记录 PyQCD 子模块来源/固定提交/许可与只读边界。

**[65] MyQCD — PyQCD 参考索引**（来源类别 E）

`refer/git-rep/docs/pyqcd-physics-reference.md`，行 `1-78`

本地索引 PyQCD 子模块、参考树与论文/书籍入口。

**[66] PyQCD — 多尺度联合外推与 bootstrap 白化**（来源类别 A）

`refer/git-rep/PyQCD/pyqcd/renorm/_extrapolate.py`，行 `1-482`

给出 8 参数 hR_form 设计矩阵、fit_hR_PDF_extrap、fit_hR_PDF_extrap_boot 的协方差白化与参数固定约定。

**[67] PyQCD — pyqcd-statistics 统计契约**（来源类别 B）

`refer/git-rep/PyQCD/skills/pyqcd-statistics/SKILL.md`，行 `1-174`

给出重采样、协方差、不可辨识状态与 TMD 统计门控约定。

**[68] PyQCD dev63 README — 引用体例参照**（来源类别 E）

`https://gitlab.itp.ac.cn/ZhangXin8069/PyQCD/raw/dev63/README.md`

本文参考文献的分组标题、每个来源独立说明以及固定来源/链接/认可的排版体例参照；本地只读核对使用 `git -C ~/PyQCD show dev63:README.md`。
