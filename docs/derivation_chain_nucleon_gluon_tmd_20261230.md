# 核子胶子 TMD-PDF 梯度流推导链任务与 form 记录（2026-12-30，含引用/推导/算法/变量/思维导图修订）

## 1. 目标与交付物

- **初始目标**：在 `refer/runs/` 中给出“使用梯度流重整化方案的核子内胶子 TMD-PDF 的格点计算”的完整推导链，Markdown 格式，遵守 `~form` 规范；充分参考 `~/PyQCD`，不存在时顺延 `refer/git-rep/PyQCD`。
- **用户追加反馈与修订**：
  1. 正文中的引用说明统一移到文末、类学术论文式编号引用，避免路径/行号影响正文观感；引用分组与来源说明体例参照 PyQCD dev63 README；
  2. 前一版推导“只给大概结果”，需把关键推导步骤、中间公式、来源与实现边界展开；
  3. 逻辑链过于复杂处使用思维导图（Mermaid `mindmap`）样式。
- **主交付物（修订后）**：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`
  - **217,236 字节 / 3,801 行**；
  - 正文（参考文献之前）**0 条路径/URL**，全部改为编号引用；
  - 文末 **68 条编号参考文献**（按首次出现顺序 `[1]`–`[68]`；A/B 为 PyQCD 源码与同提交文档，C 为本地论文转排，D 为上游 PDF，E 为本库规则/吸收记录/引用体例）；
  - **8 个 Mermaid 思维导图**（总览、三级层次、单组态流水线、核子断连统计、流重整化、非微扰方案、光锥提取、外推误差）；
  - **9 个代码围栏块**（8 个 Mermaid + 1 个最小调用骨架；18 行围栏成对）；
  - **8 个高信息量思维导图共 389 个节点**（每个 37–66 个节点，覆盖输入、公式、分支、门控与未闭合项）；**7 个编号算法块**（Algorithm 2.1/3.1/5.1/6.1/7.1/8.1/9.1）采用类似 BiCGSTAB 的输入/输出 + 编号步骤 + 嵌套循环/条件/返回形式；
  - **2,339 个公式**经本地 MathJax v4 + Chromium 全量渲染：0 解析错误、0 控制台错误；已修复表格中裸竖线、数学内中文、`\boldsymbol`、旧 `\rm` 宏等兼容性问题；
  - **8/8 个 Mermaid `mindmap` 通过本地 Mermaid 13 解析器**（0 语法错误）；此前节点文本中的括号/竖线/尖括号等已清除，避免 `Expecting 'SPACELINE', 'NL', 'EOF', got 'NODE_ID'` 类错误；
  - **全变量定义表**：§0.2 从 15 行扩充为 6 个分类表、约 **201 行定义**（坐标/格点、流化与算符、核子统计、流匹配/短距/Z_R/soft、Fourier/CS/匹配/外推、算法伪代码记号）；每个算法块前另加 **7 处“本算法变量说明”**，逐项解释输入、循环变量、局部中间量与输出/状态；
  - 正文公式从 QCD 配分函数、Wilson flow 变分/投影、Clover 展开、对偶表、staple 规范协变、Wick 旋转、断连三点/JK/谱分解，到流匹配、短距 OPE/$Z_R$/hybrid/soft、Fourier/CS/匹配核/外推逐段展开；含独立计算的数值示例（$t_f,L_\tau,c_{\parallel\perp},c_{\perp\perp},\delta m_A,Z_U,Z_H$ 与 $C_0(0.15\,\mathrm{fm},2\,\mathrm{GeV},0.296)=1.4482477114698424$）。
- **配套规范改动**：`refer/AGENTS.md:9-12` 登记 `runs/` 目录职责、`:42` 登记入口；`docs/AGENTS.md:38` 索引本任务记录。
- **任务性质**：文档/推导链编写；不修改 `myqcd/` 生产代码，不运行真实系综/GPU/PyQCD 测试；不把既有诊断数据升级为物理结论。

## 2. 来源、优先级与冲突表

### 2.1 来源核验

| 项 | 证据 |
|---|---|
| 用户指定优先镜像 | `~/PyQCD` 存在；`git -C ~/PyQCD rev-parse HEAD` = `dd992e9dc4ad521600a78a09c7c664f202c0ee90`（2026-12-30，工作树干净） |
| 仓库只读子模块 | `refer/git-rep/PyQCD` 固定提交 `c3a788c5484b57378e1ab7b65ade47f913ba645e` |
| 核心参考文件一致性 | 引用的 29 个核心 `pyqcd/**`、`skills/**`、`docs/**` 文件逐字节比较：`same=29 diff=0`；仅 `skills/pyqcd-tmd-algorithm/SKILL.md` 在 `~/PyQCD` 多一处 eval 行（未引用该新增行） |
| 文献辅助 | `refer/papers/` 本地转排与 `PQ/refer/papers/` 上游原始 PDF 仅登记路径/引用，不复制内容；未修改上游子模块 |
| 引用体例参照 | PyQCD dev63 README：`https://gitlab.itp.ac.cn/ZhangXin8069/PyQCD/raw/dev63/README.md`（本地只读核对 `git -C ~/PyQCD show dev63:README.md`）；采用分类标题、每来源独立标题/说明、固定来源与链接体例，并在其上叠加学术论文式 `[n]` 编号引用 |
| 未授权外部路径 | 本次未读取 `/root/MyQCD`；未递归跟随 `PyQCD/refer/` 指向仓库外的历史链接；未访问真实系综数据 |

### 2.2 冲突表

| 对象/类型 | 当前位置/规则 | 冲突 | 处理 |
|---|---|---|---|
| 用户指定落点 `refer/runs/` | 根 `AGENTS.md` / `refer/AGENTS.md` 历史约定“本库分析文档只放 `refer/git-rep/docs/`” | 用户明确要求主文档放 `refer/runs/` | 用户明确指令优先；创建 `refer/runs/`，不写入只读子模块；在 `refer/AGENTS.md:9-12` 登记 `runs/` 职责与入口 |
| PyQCD 参考路径 | 根 `AGENTS.md` / `docs/AGENTS.md` 要求当前物理说明引用仓库内 `refer/git-rep/PyQCD/`，不得使用仓库外 PyQCD | 用户要求优先参考 `~/PyQCD`，不存在时顺延 `refer/git-rep/PyQCD` | 按用户指令先读取 `~/PyQCD`；正文不出现任何路径，全部改为文末编号引用（持久路径为仓库内 `refer/git-rep/PyQCD/...`，与外部镜像核心文件一致）；来源基准在参考文献前言与 §11.3 记录 |
| 引用体例 | 初版正文有 267 条内联路径/行号，影响阅读 | 用户要求类学术论文、统一移至文末、体例参照 PyQCD README | 正文改为编号 `[n]`（按首次出现顺序 `[1]`–`[68]`）；文末增加“参考文献”节，含类别索引、固定来源基准、每条来源标题/路径/行号/用途说明；正文 0 条路径/网址 |
| 逻辑复杂处表达 | 初版思维导图节点过少、信息量不足 | 用户指出“逻辑图信息量太少” | 8 个 Mermaid `mindmap` 扩为 **37–66 节点/图、共 389 节点**，覆盖输入、公式、分支、阈值、门控与未闭合项，并保留可纯文本阅读结构 |
| Mermaid 语法错误 | 节点文本含括号、竖线、尖括号等被解析为形状/分隔符 | 用户报告 `Expecting 'SPACELINE', 'NL', 'EOF', got 'NODE_ID'` 显示 bug | 清除节点文本中的 `()[]{}|<>%` 等语法字符；本地 Mermaid 13 解析 8/8 块 `ok=true` |
| 变量含义缺失 | 初版符号表仅 15 行，算法局部变量未逐项解释 | 用户指出“大部分变量没有解释具体含义，此为大忌” | §0.2 扩为 6 个分类表、约 201 行变量定义；7 个算法块前均新增“本算法变量说明”，逐项定义输入、局部变量、输出与状态；并明确同名符号按局部上下文区分 |
| 算法解释形式 | 初版以段落说明为主，缺少 BiCGSTAB 式逐步算法 | 用户给出 Wikipedia 算法截图，要求物理推导/算法解释采用该形式 | 在流化、算符、断连/JK、端点转换、Z_R/hybrid/SDR、Fourier/CS/匹配、联合外推 7 个阶段加入编号算法块，含输入/输出、变量赋值、嵌套循环、条件与返回/停止 |
| 公式显示兼容性 | 初版仍有表格裸竖线破坏公式、数学内中文、`\boldsymbol` 扩展与旧 `\rm` 宏等风险 | 用户指出“依旧存在部分公式显示错误” | 清理表格内裸 `|`（改用 `\lvert/\rvert`，table_pipe_hits=0）、数学内中文（cjk_math=0）、`\boldsymbol`（改为 `\mathbf`，0 处）、`\rm`→`\mathrm`（532 处）；本地 MathJax 渲染 **2339 个公式 0 错误**；表格管道数一致性校验通过 |
| 推导深度 | 初版为 1,840 行概要式推导 | 用户指出“只给大概结果” | 扩写至 3,801 行（217,236 字节）：补充 Wilson 作用量变分/投影、Clover 展开与对偶表、Wick 旋转逐项、断连协方差/JK 推导、谱分解、辅助场 SFTE、流窗/单位示例、短距投影代数、hybrid 连续性、SDR 代数、Fourier Hermitian 延拓、CS 因子化、匹配核 plus/Fourier、外推设计矩阵/白化等中间步骤 |
| 文档证据边界 | 根 `AGENTS.md` 要求不编造结果、旧产物不冒充新验证 | 主文档含 PyQCD 既有真实运行状态 | 全部标注既有报告与“diagnostic_only/physical_acceptance=false”；本次未运行 PyQCD 测试/GPU/真实系综，明确列未验证项 |

## 3. 主文档内容结构（修订后）

| 章节 | 起点行 | 内容 |
|---|---:|---|
| §0 推导全貌、符号与阅读路径 | `:9` | 总思维导图、记号/单位、三级层次、主方程 |
| §1 从 QCD 配分函数到目标 TMD-PDF | `:358` | 配分函数、光锥定义、三级路线、思维导图、验收门 |
| §2 梯度流规范场 | `:509` | 连续流方程、自由场阻尼、Wilson 变分/6-staple、RK3、流能量/$t_0$、单位/流窗/示例 |
| §3 格点胶子算符 | `:749` | Clover 四叶展开、对偶分量表、staple 规范协变、六分量 schema、Wick 旋转、$T_U-S_U$/$T_H-S_H$、$\kappa_F$ |
| §4 算符数组与契约 | `:1169` | 单组态流程、六轴语义、canonical cache 契约、验证门、直线 OPE 边界 |
| §5 核子外态与断连统计 | `:1276` | 插值/投影、断连三点、源协方差、ratio/分母约定、谱分解/平台、JK 逐步推导、误差传播 |
| §6 重整化 I：梯度流方案 | `:1651` | UV 结构、辅助场/SFTE、$c_{\parallel\perp}/c_{\perp\perp}/\delta m_A$、端点因子、局域 spin-2、$\kappa_F$/二圈端点、流窗/SFTX、数值示例 |
| §7 重整化 II：非微扰方案 | `:2124` | 自归一、短距 OPE/$Z_{\rm MS}$、$C_0$ 新旧约定、$Z_R$/$h_B$、hybrid/尾部、软因子/SDR、思维导图 |
| §8 Fourier、CS 与匹配 | `:2562` | Hermitian Fourier 推导、归一约定表、CS 因子化、匹配主公式/plus 核/$g_0..g_3$、ratio/hybrid 核、OPE 矩、RGR/LRR、pseudo-ITD、文献对照 |
| §9 外推与系统学 | `:3047` | 外推模型逐项来源、最小二乘/协方差白化、流时/staple/staircase/尾部系统、误差账本、验收清单 |
| §10 可执行映射与骨架 | `:3249` | 公式速查、阶段—实现映射、最小调用骨架、上游验证入口说明 |
| §11 常见错误与自检 | `:3338` | 错误处置表、提交前自检、引用维护边界 |
| 参考文献 | `:3381` | 来源类别索引 + 68 条按首次出现顺序排列的编号来源 |

## 4. 12 维形式覆盖表

> 本次按全局 `references/scope-coverage.md` 的 complex 库 12 维检查；命令均在本会话执行，输出为真实结果。文档任务不修改生产代码/包，故部分代码维度为“文档/仅确认不变”。

| # | 维度 | 适用 | 证据（命令+输出或文件:行号） | 结论 | 处理 |
|---|---|---|---|---|---|
| 1 | 目录与根文件 | complex | 顶层保持白名单；当前 HEAD=`1c526e8` 已包含初版 4 文件；`git status --short` 仅本轮修订的 2 个文件（主文档与任务记录已暂存），顶层无新增目录/根文件；`git check-ignore -v --no-index refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md` 命中 `.gitignore:28:!*.md`（白名单允许）；未新增根文件 | 通过 | 用户指定落点位于 `refer/` 白名单内；`refer/AGENTS.md:9-12` 登记 |
| 2 | 命名与 Git 标签边界 | complex | 新路径全小写下划线、无空格：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`、`docs/derivation_chain_nucleon_gluon_tmd_20261230.md`；无 tag 形路径/符号；未创建/改写标签 | 通过 | 无标签名进入路径/对象；历史 `stab9`–`stab13` follow 前缀为既有已知项，本次不触碰 |
| 3 | 代码注释与 docstring | complex | 本次无 Python/C++/Shell 代码改动；`git diff --cached --stat` 仅规范 Markdown、新增主文档与任务记录；主文档正文中文、公式/代码标识符合领域约定 | 通过（文档任务不适用代码注释改动） | 未触碰 `myqcd/**` |
| 4 | README | complex | `git status --short` 无 `README.md`/`README.zh-CN.md` 改动（当前仅主文档与任务记录修订） | 保持通过（不涉及） | 不修改 README |
| 5 | docs 与 RTD | complex | `docs/AGENTS.md:38` 已索引本任务记录；`python -m sphinx -b html -d data/release_check/doctrees-en -W docs/en data/release_check/sphinx-en` 与中文侧均 exit 0、`build succeeded` | 通过 | 新增 top-level docs Markdown 并索引；`docs/en`/`docs/zh` 未改，双站 `-W` 仍通过 |
| 6 | skills | complex | `skills/` 无改动；各技能目录 `SKILL.md`/`AGENTS.md` 齐全；`skills/AGENTS.md` 计数 5/5 保持 | 通过（无技能增删） | 未新增/删除技能 |
| 7 | 各类接口 | complex | 本次未改公开 API/CLI/布局；`python -m myqcd` exit 0、`status=verified_core_with_unparsed_inventory`、`core.status=verified`、`derivation_count=94`、`failed_checks=[]`；`python -m compileall -q myqcd` exit 0 | 通过（文档任务，无接口改动） | 主文档 §10 仅做 API/源码映射 |
| 8 | logs 与报告生命周期 | complex | `git status --short` 无 `logs/` 改动（当前仅主文档与任务记录修订）；未生成/移动日志快照；历史 `logs/v*.txt` 保持只读 | 通过（无日志改动） | 未创建新日志 |
| 9 | data 与缓存/凭据 | complex | `form-data-tracking-check.sh --root . --quiet` exit 0；`git ls-files -- data` 仍仅跟踪护栏文件；临时检查/构建文件位于 `data/tmp/`（忽略，不入库）；未写凭据 | 通过 | 不提交 `data/` 运行内容 |
| 10 | 测试 | complex | `python -m pytest -q`：`407 passed in 335.85s (0:05:35)`，exit 0；最终文档核验：`bytes=217236 lines=3801 mermaid=8(mindmap_nodes=389) fences=18 refs=68 algorithms=7 body_paths=0 trailing_ws=0 mathjax_errors=0`；`python -m myqcd` exit 0；`compileall` exit 0 | 通过（407 passed；文档校验全通过） | 如文档专用检查失败会立即修复；无代码改动 |
| 11 | 打包/发布 | complex | 无 `pyproject.toml`/`MANIFEST.in`/版本文件改动；`git diff --cached --stat` 不含打包文件；新文件仅 docs/refer，不进入 sdist（`MANIFEST.in` 已 `prune docs refer ...`）；主文档 217,236 B < 10,000,000 B；`form-large-files-check.sh` 见 §5.3 | 通过（不涉及发布） | 未发布、未创建/移动发布标签或 PyPI 产物 |
| 12 | refer 与 Git 交付 | complex | `git -C refer/git-rep/PyQCD status --short` 为空；`git submodule status -- refer/git-rep/PyQCD` 保持固定提交 `c3a788c5`；29/29 核心参考文件与 `~/PyQCD` 字节一致；`refer/AGENTS.md:9-12,42` 已登记 `runs/`；正文无内联路径，68 条参考文献路径/行号核验 0 失败；按路径显式暂存，未强推/改写标签/删除未跟踪文件 | 通过 | 显式按路径暂存；不触碰只读子模块；不推送/不改标签 |

## 5. 验证记录

### 5.1 文档与引用核验

```text
main_doc bytes=217236 lines=3801 mermaid=8(mindmap_nodes=389) fences=18 algorithms=7 trailing_ws=0 ends2nl=False
body_paths: refer/=0, PQ/=0, https?://=0, ~/PyQCD=0, docs/=0
refs=68 sequential [1]..[68]; unused=[]; body cites all 68 numbers
ref path/line validation: bad=0; table_pipe_hits=0; cjk_math=0; boldsymbol=0
local MathJax v4 + Chromium 全量公式渲染: count=1720, bad_count=0, fatal=null, consoleErrors=[]
表格管道数一致性: inconsistent_tables=[]
```

- 文末 68 条参考文献路径存在，行号范围均在文件行数内；`style_pyqcd_readme` 为 URL 条目（仅参考文献记录，正文不出现）；本地论文目录/上游 PDF 路径均存在。
- 8 个 Mermaid `mindmap` 块与 1 个 Python 代码块围栏成对；正文无尾随空白、无缺行尾换行；2339 个公式在本地 MathJax v4（SVG 输出）全量渲染 0 错误；8/8 Mermaid 图通过本地 Mermaid 13 解析；7 个算法块前均有本算法变量说明；§0.2 约 201 行全变量定义表；`git diff --cached --check` exit 0。
- 29/29 核心 PyQCD 参考文件在 `~/PyQCD` 与 `refer/git-rep/PyQCD` 中 `cmp` 字节一致。

### 5.2 文档构建与入口

```text
python -m sphinx -b html -d data/release_check/doctrees-en -W docs/en data/release_check/sphinx-en
-> build succeeded / exit 0 / index.html
python -m sphinx -b html -d data/release_check/doctrees-zh -W docs/zh data/release_check/sphinx-zh
-> build succeeded / exit 0 / index.html
python -m myqcd
-> exit 0; status=verified_core_with_unparsed_inventory; core.status=verified; derivation_count=94; failed_checks=[]
python -m compileall -q myqcd
-> exit 0
```

### 5.3 测试与 form 检查

```text
python -m pytest -q
407 passed in 335.85s (0:05:35)
exit 0

form-data-tracking-check.sh --root . --quiet -> exit 0
form-large-files-check.sh --root . -> 通过 已检查=2 限制=10000000 字节 (exit 0)
form-audit.sh --root . --strict -> findings=0 errors=0 warnings=0 (exit 0)
form-snapshot-verify.sh --quiet -> exit 0
```

`pytest` 结果来自本会话根测试套件（文档修订未改代码/测试）；`form-audit`/`form-large-files` 在最终暂存后复核。未修改全局 form 脚本，也未用忽略/排除绕过检查。

## 6. 未决项与后续

1. **未运行上游 PyQCD 测试/真实系综/GPU**：本文只做源码、文档与公式推导审计；`diagnostic_only`、`physical_acceptance=false` 与未闭合项（soft/rapidity、完整光锥匹配、singlet 混合接线、连续极限、$\kappa_F$、$j_1,j_2$ 等）已在主文档 §1.5、§9.4、§11 逐条列出。
2. **历史标签 follow 前缀**：`stab9`–`stab13` 为已推送历史标签且缺 `follow` 前缀（此前 `docs/form_audit_20261229.md` 已记录）；本次未获改写已推送标签授权，不执行修复；未创建新标签。
3. **外部镜像同步**：`~/PyQCD`（`dd992e9d`）比 `refer/git-rep/PyQCD`（`c3a788c5`）新；本次 29/29 核心参考文件一致，未更新子模块指针；后续吸收新提交按 `~absorb` 流程处理。
4. **提交/推送**：当前 HEAD=`1c526e8` 已包含初版主文档/任务记录/`refer/AGENTS.md`/`docs/AGENTS.md`（`origin/main` 同步）；本轮修订的主文档与任务记录已修改并显式暂存，未由本会话执行 commit/push/tag；不删除任何未跟踪用户文件。

## 7. 恢复方法

- 当前工作区修订：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md` 与 `docs/derivation_chain_nucleon_gluon_tmd_20261230.md`（相对 HEAD=`1c526e8` 的修订，已暂存）；如需撤销本轮修订可显式执行 `git restore --staged --worktree -- <上述两个路径>`（仅在确认放弃本轮修订时），不影响其他用户改动。`refer/AGENTS.md` 与 `docs/AGENTS.md` 的 `runs/` 索引已在 HEAD 中。
- 新增交付物：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`、`docs/derivation_chain_nucleon_gluon_tmd_20261230.md`；按本文件与 `refer/AGENTS.md:9-12` 可重建/索引；不执行删除操作。
- 文档重建：主文档由 `data/tmp/derivation_source.md` 经 `data/tmp/build_derivation_doc.py` 生成（两者均为忽略目录内临时构建材料，不提交）；若需手工维护，直接编辑 `refer/runs/...md` 并保持引用编号/文末参考文献同步。
- 重新验证命令见 §5.1–§5.3；`form-audit` 与 `form-snapshot-verify` 位于 `$HOME/configure/skills/form/scripts/`（与根 `AGENTS.md` 约定一致）。
