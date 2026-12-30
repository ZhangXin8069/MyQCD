# 核子胶子 TMD-PDF 梯度流推导链任务与 form 记录（2026-12-30）

## 1. 目标与交付物

- **用户目标**：在 `refer/runs/` 中给出“使用梯度流重整化方案的核子内胶子 TMD-PDF 的格点计算”的完整推导链，Markdown 格式，遵守 `~form` 规范；充分参考 `~/PyQCD`，当其不存在时顺延充分参考 `refer/git-rep/PyQCD`。
- **主交付物**：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`（114,621 字节，1840 行；6 个围栏成对，267 条 `PQ/...:行号` 引用全部通过存在性与行号范围核验，16 条本地路径引用全部存在）。
- **配套规范改动**：`refer/AGENTS.md` 新增 `runs/` 目录职责与入口；`docs/AGENTS.md` 索引本任务记录。
- **任务性质**：文档/推导链编写，不修改 `myqcd/` 生产代码，不运行真实系综/GPU，不创建新物理数值结论。

## 2. 来源、优先级与冲突表

### 2.1 来源核验

| 项 | 证据 |
|---|---|
| 用户指定优先镜像 | `~/PyQCD` 存在；`git -C ~/PyQCD rev-parse HEAD` = `dd992e9dc4ad521600a78a09c7c664f202c0ee90`（2026-12-30，工作树干净） |
| 仓库只读子模块 | `refer/git-rep/PyQCD` 固定提交 `c3a788c5484b57378e1ab7b65ade47f913ba645e` |
| 核心参考文件一致性 | 对本文引用的 29 个核心 `pyqcd/**`、`skills/**`、`docs/**` 文件逐字节比较：`same=29 diff=0`；仅 `skills/pyqcd-tmd-algorithm/SKILL.md` 在 `~/PyQCD` 多一处 eval 行（未作为核心公式引用） |
| 文献辅助 | `refer/papers/` 本地转排目录与 `PQ/refer/papers/` 上游原始 PDF 仅登记路径/引用，不复制内容；未修改上游子模块 |
| 未授权外部路径 | 未读取 `/root/MyQCD`；未递归跟随 `PQ/refer/` 指向仓库外的历史链接；未访问真实系综数据 |

### 2.2 冲突表

| 对象/类型 | 当前位置/规则 | 冲突 | 处理 |
|---|---|---|---|
| 用户指定落点 `refer/runs/` | 根 `AGENTS.md` / `refer/AGENTS.md` 历史约定“本库分析文档只放 `refer/git-rep/docs/`” | 用户明确要求主文档放 `refer/runs/` | 用户明确指令优先；创建 `refer/runs/`，不写入只读子模块；在根目录白名单 `refer/` 内，并在 `refer/AGENTS.md:9-12` 登记 `runs/` 职责与入口 |
| PyQCD 参考路径 | 根 `AGENTS.md` / `docs/AGENTS.md` 要求当前物理说明引用仓库内 `refer/git-rep/PyQCD/`，不得使用仓库外 PyQCD | 用户要求优先参考 `~/PyQCD`，不存在时顺延 `refer/git-rep/PyQCD` | 按用户指令先读取 `~/PyQCD`；持久正文引用统一转写为仓库内 `PQ = refer/git-rep/PyQCD` 路径/行号（两处核心文件逐字节一致）；来源信息在正文 §0.3 与 §12.3 透明登记 |
| 新目录规范 | `refer/AGENTS.md` 原只列 `git-rep/PyQCD/`、`papers/`、`books/` | 新增 `runs/` 无索引 | 更新 `refer/AGENTS.md` 目录说明、边界与入口；不新增根文件/顶层目录 |
| 本地论文引用 | `refer/papers/` 与上游同名目录不同 | 文档同时引用本地转排与 `PQ/refer/papers/` | 正文 §12.2 明确区分“本地转排/上游只读 PDF”；不复制上游内容 |
| 文档证据边界 | 根 `AGENTS.md` 要求不编造结果、旧产物不冒充新验证 | 主文档包含 PyQCD 既有真实运行状态 | 全部标注来源 `PQ/docs/...` 与“既有报告，不是本次新运行”；本次未运行 PyQCD 测试/GPU/真实系综，明确列未验证项 |

## 3. 主文档内容结构

主文档按 13 个章节组织（`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`）：

| 章节 | 起点行 | 内容 |
|---|---:|---|
| §0 阅读约定、来源与符号 | `:9` | 全链流程图、符号表、三级层次、来源与证据词表 |
| §1 从格点 QCD 到目标 TMD-PDF | `:75` | 配分函数、光锥定义、算符投影、验收边界 |
| §2 梯度流规范场 | `:177` | 连续流方程、RK3、$E(t)$/$t_0$、单位与流窗 |
| §3 格点胶子算符 | `:296` | Clover、对偶、staple、颜色闭合、Wick 旋转、`κ_F` |
| §4 算符数组与契约 | `:503` | 单组态流程、schema、二维 staircase、canonical cache、几何门 |
| §5 核子外态与断连三点 | `:589` | 核子投影、真空扣除、ratio/JK、谱分解与平台 |
| §6 重整化 I：梯度流方案 | `:797` | 辅助场 SFTE、端点/线质量、$Z_U/Z_H$、$z=0$、SFTX 边界 |
| §7 重整化 II：$Z_R$/short-distance/hybrid/soft | `:1009` | 自归一、$Z_R$/$h_B$、$C_0$、hybrid、矩形 Wilson 圈/SDR |
| §8 Fourier、CS 核与匹配 | `:1287` | `quasi_tmd_pdf`、CS 核、$g_0..g_3$、ratio/hybrid 核、RGR/LRR |
| §9 外推与系统学 | `:1571` | 8 参数联合外推、误差账本、当前 PyQCD 证据等级 |
| §10 可执行映射 | `:1629` | 阶段→源码/函数/行号表、最小调用骨架、上游验证入口说明 |
| §11 常见错误与验收清单 | `:1718` | 错误处置表、物理完整链 8 项最低验收清单 |
| §12 源码与文献索引 | `:1760` | 32 个核心源码/文档路径、本地/上游文献入口、自检边界 |

## 4. 12 维形式覆盖表

> 本次按全局 `references/scope-coverage.md` 的 complex 库 12 维检查；命令均在本会话执行，输出为真实结果。文档任务不修改生产代码/包，故部分代码维度为“文档/仅确认不变”。

| # | 维度 | 适用 | 证据（命令+输出或文件:行号） | 结论 | 处理 |
|---|---|---|---|---|---|
| 1 | 目录与根文件 | complex | `git ls-files \| cut -d/ -f1 \| sort -u` 顶层保持白名单；`git status --short` 仅 `M refer/AGENTS.md`、`?? refer/runs/`、新 docs 记录；`git check-ignore -v --no-index refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md` 命中 `.gitignore:28:!*.md`（白名允许，可跟踪）；未新增根文件 | 通过 | 用户指定落点位于 `refer/` 白名单内；`refer/AGENTS.md:9-12` 登记新目录 |
| 2 | 命名与 Git 标签边界 | complex | 新路径 `refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`、`docs/derivation_chain_nucleon_gluon_tmd_20261230.md` 全小写下划线，无空格；`git grep -nE '\b(stab\|dev\|bug\|test)[0-9]+' -- <新文件>` 无命中；未创建/改写标签 | 通过 | 无标签名进入路径/对象；历史 `stab9`–`stab13` follow 前缀为既有已知项，本次不触碰 |
| 3 | 代码注释与 docstring | complex | 本次无 Python/C++/Shell 代码新增或修改；`git diff --stat` 仅 `refer/AGENTS.md` + 新增 Markdown；主文档全文中文推导、`refer/AGENTS.md:3-12` 中文说明 | 通过（文档任务不适用代码注释改动） | 未触碰 `myqcd/**`；无新增代码注释 |
| 4 | README | complex | `git status --short` 无 `README.md`/`README.zh-CN.md` 改动；根 README 既有发布契约保持；未新增根文件 | 保持通过（不涉及） | 不修改 README，避免重复/版本漂移 |
| 5 | docs 与 RTD | complex | `docs/AGENTS.md` 已登记本任务记录；`python -m sphinx -b html -d data/release_check/doctrees-en -W docs/en data/release_check/sphinx-en` → `sphinx_en_exit=0`、`build succeeded`；中文侧 `sphinx_zh_exit=0`、`build succeeded`；`index.html` 两侧生成 | 通过 | 新增 top-level docs Markdown 并索引；未改动 `docs/en`/`docs/zh` 源，双站 `-W` 仍通过 |
| 6 | skills | complex | `skills/` 无改动；`for d in skills/*/; do [ -f "$d/SKILL.md" ] && [ -f "$d/AGENTS.md" ] || echo "$d"; done` 无输出；`skills/AGENTS.md` 技能计数 5/5 保持 | 通过（无技能增删） | 未新增/删除技能；技能索引不变 |
| 7 | 各类接口 | complex | 本次未改公开 API/CLI/布局；`python -m myqcd` 退出码 0、`status=verified_core_with_unparsed_inventory`、`core.status=verified`、`derivation_count=94`、`failed_checks=[]`；`python -m compileall -q myqcd` 退出码 0 | 通过（文档任务，无接口改动） | 主文档 §10 仅做 API/源码映射，未改接口 |
| 8 | logs 与报告生命周期 | complex | `git status --short` 无 `logs/` 改动；未生成/移动日志快照；本任务记录在 `docs/` 顶层而非 tag 归档目录；历史 `logs/v*.txt` 保持只读 | 通过（无日志改动） | 未创建新日志；历史 tag 生命周期规则未被本次改写 |
| 9 | data 与缓存/凭据 | complex | `form-data-tracking-check.sh --root . --quiet` 退出码 0；`git ls-files -- data` 仍仅跟踪护栏文件（`.gitignore`/`AGENTS.md`/`README.md`）；临时检查 JSON/日志写入 `data/tmp/`（`.gitignore:28` 等忽略规则，不入库）；未写凭据 | 通过 | 不提交 `data/` 运行内容；临时产物留 `data/tmp/` |
| 10 | 测试 | complex | `python -m pytest -q`：`407 passed in 335.85s (0:05:35), exit 0`；文档专用核验脚本：`main_doc bytes=114621 lines=1840 fences=6 pq_refs=267 bad_pq_refs=0 local_path_refs=16 missing=[] trailing_ws=0 ends_newline=True`；`python -m myqcd` exit 0；`compileall` exit 0 | 通过（407 passed） | 如文档专用检查失败会立即修复；无代码改动 |
| 11 | 打包/发布 | complex | 无 `pyproject.toml`/`MANIFEST.in`/版本文件改动；`git diff --stat` 不含打包文件；新文件仅 docs/refer，不进入 sdist（`MANIFEST.in` 已 `prune docs refer ...`）；主文档大小 114,621 B < 10,000,000 B；`form-large-files-check.sh` 见验证记录 | 通过（不涉及发布） | 未发布、未创建/移动任何发布标签或 PyPI 产物 |
| 12 | refer 与 Git 交付 | complex | `git -C refer/git-rep/PyQCD status --short` 为空（子模块工作树未改）；`git submodule status -- refer/git-rep/PyQCD` 保持固定提交；`git diff --name-only` 仅 local docs/refer 规范与新增文档；267 条 `PQ/...:line` 引用核验 0 失败；`~/PyQCD` 与子模块 29/29 核心文件字节一致；未执行 `git push --force`/改写标签/删除未跟踪文件 | 通过 | 显式按路径暂存本任务文件（禁止 `git add -A`/`.`）；不触碰只读子模块；不推送/不改标签 |

## 5. 验证记录

### 5.1 文档与引用核验

```text
main_doc: refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md
bytes=114621 lines=1840 fences=6 pq_refs=267 bad_pq_refs=0
local_path_refs=16 missing=[] trailing_ws=0 ends_newline=True
```

- 267 条 `PQ/<path>:<line-range>` 引用全部检查：路径存在于 `refer/git-rep/PyQCD`，行号范围在对应文件行数内；本机同时核验 `~/PyQCD` 中 29/29 核心文件与子模块 `cmp` 字节一致（diff=0）。
- 新增文档路径 `git check-ignore -v --no-index` 命中 `.gitignore:28:!*.md`，属于白名单放行而非忽略；未用 `git add -f`。
- `git diff --check`：exit 0；新增文件无尾随空白、无缺行尾换行。

### 5.2 文档构建与入口

```text
python -m sphinx -b html -d data/release_check/doctrees-en -W docs/en data/release_check/sphinx-en
-> build succeeded / sphinx_en_exit=0 / index.html 45125 B
python -m sphinx -b html -d data/release_check/doctrees-zh -W docs/zh data/release_check/sphinx-zh
-> build succeeded / sphinx_zh_exit=0 / index.html 41238 B
python -m myqcd
-> exit 0; status=verified_core_with_unparsed_inventory; core.status=verified; derivation_count=94; failed_checks=[]
python -m compileall -q myqcd
-> compileall_exit=0
```

### 5.3 测试与 form 检查

```text
python -m pytest -q
407 passed in 335.85s (0:05:35)
exit 0

form-data-tracking-check.sh --root . --quiet -> exit 0
form-large-files-check.sh --root . -> 通过 已检查=4 限制=10000000 字节（exit 0）
form-audit.sh --root . --strict -> `# form-audit root=/home/zhangxin/MyQCD class=complex findings=0 errors=0 warnings=0`（exit 0）
form-snapshot-verify.sh --quiet -> exit 0
```

`form-audit`/`form-large-files` 详细输出见本轮最终汇报；本次没有修改全局 form 脚本，也未用忽略/排除绕过检查。

## 6. 未决项与后续

1. **未运行上游 PyQCD 测试/真实系综/GPU**：本文只做源码、文档与公式推导审计；所有权重、完整 matching、soft/rapidity、连续极限证据缺口已在主文档 §9.3、§11.2 逐条列出。
2. **历史标签 follow 前缀**：`stab9`–`stab13` 为已推送历史标签且缺 `follow` 前缀（此前 `docs/form_audit_20261229.md` 已记录）；本次未获改写已推送标签授权，不执行 `tag-chain.sh --repair`；新任务未创建标签。
3. **外部镜像同步**：`~/PyQCD`（`dd992e9d`）比 `refer/git-rep/PyQCD`（`c3a788c5`）新；本次 29/29 核心参考文件一致，未更新子模块指针；若后续吸收新提交，按 `~absorb` 审核流程处理。
4. **提交/推送**：本任务只完成文件写入与 form 核验，未执行 commit/push/tag；不删除任何未跟踪用户文件。

## 7. 恢复方法

- 已跟踪文件修改：`refer/AGENTS.md`、`docs/AGENTS.md`；如仅撤销本次改动（未提交前）可显式执行 `git restore -- refer/AGENTS.md docs/AGENTS.md`，不影响其他用户改动。
- 新增交付物：`refer/runs/nucleon_gluon_tmd_pdf_gradient_flow_derivation_chain.md`、`docs/derivation_chain_nucleon_gluon_tmd_20261230.md`；按本文件与 `refer/AGENTS.md:9-12` 可重建/索引；不执行删除操作。
- 重新验证命令见 §5.1–§5.3；`form-audit` 与 `form-snapshot-verify` 脚本位于 `$HOME/configure/skills/form/scripts/`（与根 `AGENTS.md` 约定一致）。
