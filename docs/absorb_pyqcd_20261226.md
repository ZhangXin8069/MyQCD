# 外部参考子库吸收报告：PyQCD 0.5.22 更新（2026-12-26）

## 1. 范围、基线与来源

- 目标 Git 根：MyQCD（`/home/zhangxin/MyQCD`，基线 `dev14` / `7072c79`）。
- 参考子库：`refer/git-rep/PyQCD`，上游 <https://gitlab.itp.ac.cn/zhangxin8069/PyQCD.git>，
  许可为 MIT；版本仍为 `0.5.22`。
- 更新区间：`9c98d9cb1b8e388a81dd113697955f971461af78`（2026-12-25 检出）
  → `c3a788c5484b57378e1ab7b65ade47f913ba645e`（2026-12-26 上游 `origin/main` 重写后 HEAD）。
- 清单来源：`git diff --name-status 9c98d9c c3a788c`，共 **181** 个变化路径
  （17 个新增 `A`、164 个修改 `M`）；逐项账本保存于
  `data/runs/absorb/20261226-pyqcd/ledger.csv`（`data/` 被 Git 忽略，可由上述 diff 重建）。
  MyQCD 工作树新增文件另由 `absorb_inventory.py --root . --base dev14 --scope all`
  记录在 `data/runs/absorb/20261226-pyqcd/myqcd_inventory.json`（3 个未跟踪新文件；
  修改文件由本报告与 diff 人工覆盖）。
- 上游自身在 `docs/absorb_refer_20261225.md` 记录了其 `refer/` 吸收；本报告只评价
  PyQCD 更新对 MyQCD 的可吸收价值，不复制上游正文或源码。

## 2. 来源、许可与安全边界

| 项 | 证据 |
|---|---|
| 上游固定提交 | `c3a788c5484b57378e1ab7b65ade47f913ba645e`（`refer/git-rep/PyQCD`，gitlink 已更新） |
| 许可 | PyQCD 根 `LICENSE` 为 MIT（Copyright 2026 ZhangXin8069）；`refer/git-rep/` 内嵌子模块只记录指针，不递归初始化 |
| 来源与版本 | 根 `README.md` / `README.zh-CN.md`、`pyqcd/renorm/_gluon_matching.py` 头注释、`skills/pyqcd-gluon-renorm/references/gluon-short-distance.md` |
| 完整性 | 子模块 commit + 逐文件状态/候选号见 `ledger.csv`；MyQCD 适配文件为独立重写，不复制上游代码 |
| 安全扫描 | 新增 17 文件文本检查未发现密钥/凭据；`subprocess`/`exec`/`rm -rf` 命中仅在 `docs/absorb_refer_20261225.md` 说明文字与上游日志中，未执行任何 PyQCD 脚本、二进制或 CUDA/KUPL 构建 |
| 动态验证 | 未运行 PyQCD 测试或 PyQCD 代码；只静态阅读公式，并在 `myqcd/` 内独立实现后运行本库测试与审计 |

## 3. 吸收处置总览（181/181 唯一处置）

| 处置 | 数量 | 说明 |
|---|---:|---|
| `adapt` | 6 | 胶子短距/匹配核 2 个实现文件、bare-fit 规则 1 个实现文件、1 个专题文档、2 个契约测试参考 |
| `reference-only` | 175 | 其余上游实现、后端/原生代码、领域技能、上线文档、日志与嵌套子模块指针 |
| `keep` | 0 | 子模块原位只读保留，不复制进 MyQCD |
| `reject` | 0 | 未发现恶意/许可冲突内容 |

分组计数（完整逐文件处置见 `ledger.csv`）：

| 分组 | reference-only | adapt |
|---|---:|---:|
| `pyqcd/einsum/` | 41 | 0 |
| `pyqcd/analysis/` | 19 | 1（`_bare_fit.py`） |
| `pyqcd/renorm/` | 16 | 2（`_gluon_short_distance.py`、`_gluon_matching.py`） |
| `cpp/kupl/`、`cpp/cuda/` | 20 | 0 |
| `pyqcd/contraction/`、`pyqcd/pipeline/` | 16 | 0 |
| `pyqcd/tools/`、`pyqcd/lattice/`、`pyqcd/operator/`、`pyqcd/vertex/`、`pyqcd/smear/`、`pyqcd/gauge/`、`pyqcd/parallel/`、`pyqcd/__init__.py` 等 | 28 | 0 |
| `pyqcd/testing/` | 2 | 2（两份契约参考值） |
| `skills/`（含 onboarding、gluon-renorm、bare-matrix、blending 等） | 18 | 1（`gluon-short-distance.md`） |
| `refer/git-rep/`（嵌套子模块指针） | 5 | 0 |
| `README.md`、`README.zh-CN.md`、`docs/`、`logs/`、`AGENTS.md` | 7 | 0 |

## 4. 关键适配矩阵

| candidate | 正向价值 | 缺陷/边界 | 本库缺口 | 处置与目标 | 验证 |
|---|---|---|---|---|---|
| `pyqcd/renorm/_gluon_short_distance.py`、`_gluon_matching.py` | 局域 T/S/T−S NLO OPE、`Z_MS` norm/abs、`ζ_eff`、`C_0=1+ā(5L_z/6+8/3)`、ratio 核与 Si 附加、OPE 矩、ratio moment shift、LO splitting、APV renormalon 和、T−S RGR | 仅 NLO/有限公式；`j_1,j_2` 无闭式；`nf=3` 限制；真实系综/连续极限未覆盖；旧 `C_0` 常数 `3/2` 与新 `8/3` 必须区分 | 原 MyQCD 仅有树级匹配、通用 Z 代数与 paper 推导，缺胶子短距/ratio/RGR 的独立公式审计 | **adapt**：新增 `myqcd/gluon_matching.py`；审计记录 `gluon_short_distance_matching`（10 项结构审计之一）；测试 12 项；双语 `renormalization.md` 增补 | 17 个新测试通过；`python -m myqcd.pyqcd_theory_audit` `overall_passed=true`、`missing_sources=0` |
| `pyqcd/analysis/_bare_fit.py` | 严格物理 T 窗口、连续子窗、省略惩罚 AIC、稳定 AIC 权重、adjacent/anchor 商重建、对称两态模型、联合 C2 有理两态、能隙换算 | 仅适配纯规则子集；`select_aic_candidates` 的完整多维 fallback 选择未移植；PyQCD 使用 NumPy 数组 API，MyQCD 用标准库标量/序列实现 | 原 `myqcd.statistics` 仅有 jackknife/bootstrap/有效质量，缺时间窗与模型选择规则 | **adapt**：扩展 `myqcd/statistics.py`；测试 `test_myqcd_fit_selection.py`（5 项）；双语 `statistics.md` 增补 | 测试通过；文档代码块契约测试通过 |
| `skills/pyqcd-gluon-renorm/references/gluon-short-distance.md` | 统一约定、数值参考点与边界说明 | 仅参考，不复制正文；部分投影变体/两圈内容未声明完成 | 与本次适配模块对应文档 | **adapt**：公式约定与边界以中文改写进模块 docstring、吸收报告与文档；原路径只读保留 | 与 `_gluon_matching.py` 数值抽查一致 |
| `pyqcd/testing/_gluon_matching_short_distance_contract.py`、`_bare_fit_and_blending_contract.py` | 契约参考值（C0=1.4482477114698424、APV 三点、LO 求和规则、窗口/AIC/锚点/两态） | 直接依赖 NumPy/SciPy 与 PyQCD 路径；Blending BI 部分未适配 | 为独立重写提供回归基准 | **adapt**：参考值/断言按 MyQCD 约定独立写入两个新测试文件；测试不 import PyQCD | 17 个新测试通过 |
| `pyqcd/vertex/_eigcompress.py`（Blending BI 筛选部分）、`skills/pyqcd-blending/` | BI 区域索引筛选与 Ω 权重契约 | 强依赖 PyQCD 数组管线；MyQCD 目前无对应数值工作流 | 无直接本地缺口 | **reference-only**：记录在账本，不新增实现 | 静态阅读 |
| `pyqcd/einsum/`（41 项）、`cpp/cuda/`、`cpp/kupl/` | 性能/后端/原生实现 | 不进入本库运行路径；不编译/不执行 | 无 MyQCD 公式审计缺口 | **reference-only** | 未执行 |
| `pyqcd/renorm/` 其余、`analysis/` 其余、`operator/`、`lattice/`、`contraction/`、`pipeline/`、`smear/`、`gauge/`、`parallel/` | 上游行为与文档更新 | 其中 `_gluon_ope`、`_gamma` 等路径仍是 MyQCD 审计来源，需保证引用仍存在且审计通过 | 已有独立审计覆盖或无需新增公式 | **reference-only**；保留子模块只读 | 三入口审计通过；`missing_sources=0` |
| `skills/pyqcd-onboarding/`、其他 `skills/`、`README*`、`docs/`、`logs/`、`refer/git-rep/` | 上游上手文档、技能与历史证据 | 不复制；嵌套子模块不递归跟随 | 仅需索引 | **reference-only**；在 `refer/git-rep/docs/pyqcd-physics-reference.md` 更新入口与当前提交 | 路径存在性审计通过 |

## 5. 本库改动与对应测试

- `myqcd/gluon_matching.py`：独立 SymPy 实现（短距 OPE/投影/Z_MS/局域混合/端点因子/C0、
  ratio 核与坐标核、Si 附加与 direct delta、gg/gq 动量/坐标核选定通道、OPE 矩与 ratio
  shift、LO splitting、APV 求和、T−S RGR 参照）；
- `myqcd/statistics.py`：新增物理时间窗、连续子窗、AIC 规则、锚点商、两态模型与能隙换算；
- `myqcd/pyqcd_theory_audit.py`：新增 `audit_gluon_short_distance_matching()`，结构审计
  从 9 项增加到 10 项；
- `myqcd/testing/myqcd/test_myqcd_gluon_matching.py`、`test_myqcd_fit_selection.py`；
- `docs/{en,zh}/renormalization.md`、`docs/{en,zh}/statistics.md`、`docs/{en,zh}/matching.md`
  双语增补；`myqcd/README.md` 模块表更新；
- `refer/git-rep/README.md` 更新 PyQCD 提交与 2026-12-26 记录；
  `refer/git-rep/docs/pyqcd-physics-reference.md` 更新当前检出与新增参考路径。

## 6. 验证与未验证边界

- 新增测试 17 项通过；文档契约相关测试通过；三入口审计（`python -m myqcd`、
  `operator_audit` 54/54、`pyqcd_theory_audit` 10 项结构审计）通过；全量
  `python -m pytest -q`：**394 passed in 262.33 s（0:04:22）**，exit=0。
- 未验证：上游 PyQCD 全量测试/CUDA/KUPL 原生构建、真实系综数据、两圈匹配核、未适配的
  projection 变体、Blending BI 管线、`select_aic_candidates` 全 fallback 逻辑；这些内容
  均为 `reference-only`，不得表述为已吸收或已验证。

## 7. 结论

本轮在固定提交 `c3a788c5` 上完成 PyQCD 更新内容的 181/181 候选处置，并独立适配了
胶子短距 OPE/匹配核与 bare-fit 拟合规则两个高价值物理/分析缺口；无 Critical 安全
问题、无许可冲突、无未处置候选。按 absorb 技能口径，本轮为“吸收完成（范围内）”，
未覆盖项均已在矩阵中标为 `reference-only` 并说明理由。
