# MyQCD form 审计与补齐报告（2026-12-29）

## 目标

按当前全局 form 技能（`references/` 的 complex 库框架、文档与注释规范、交付流程和
验收矩阵）补齐 MyQCD 在上一轮 `~form` 中未完成的要求：根 `AGENTS.md` 托管块同步与
校验、复杂库打包/测试/技能索引/审计豁免登记、README 用户契约、Read the Docs 版本同步点、
技能特化与指针、本次任务文档与最终 Git 交付。

## 冲突表摘要

| 对象/类型 | 当前位置 | 预期规则 | 冲突 | 处理 |
|---|---|---|---|---|
| 根规则/托管块 | `AGENTS.md` | 通过 `form-agents-sync.sh` 维护完整 form 块并 `--check` | 旧块缺标签边界、大文件闸门、参考子库规则、技能计数和本地例外 | 用临时内容文件经同步脚本更新；块外原文保留；`--check` 通过 |
| 技能索引/计数 | `skills/AGENTS.md` | `当前 N/N`、`## 技能表（N/N）`，与根规则计数一致 | 缺少计数与标题计数 | 补为 `当前 5/5` 与 `## 技能表（5/5）`；根块登记 5/5 |
| form 特化技能 | `skills/form/SKILL.md`、`AGENTS.md` | 保留通用流程并明确本库语言、目录、入口、例外、验收 | 旧版只有简化流程，缺触发/错误处理/交付与例外结构 | 重写为当前复杂库特化版本（145 行），并更新 `AGENTS.md` 指针 |
| 技能指针 | `skills/lean-docs/` | 每个示例文件在 SKILL/AGENTS 有用途指针 | `examples/04`、`05`、`07`、`08` 与 `.tex` 未在 SKILL 明示 | 在 `SKILL.md` 示例地图补齐 01–08 与生成 `.tex` 说明 |
| 文档索引 | `docs/AGENTS.md` | 每个跟踪的 top-level `docs/*.md` 在 `docs/AGENTS.md` 被索引 | 4 个既有报告与本次报告未索引，产生 `DOC_INDEX_MISSING` | 新增正式文档索引条目（含本报告） |
| 文档/RTD 版本 | `docs/{en,zh}/overview.md`、`install.md` | 与 `0.6.0` 同步，install 含版本断言，双语言围栏一致 | 缺席版本号与断言 | 双语言同步 `0.6.0`、补 `assert myqcd.__version__ == "0.6.0"`，构建命令改用 `data/release_check/` |
| README 用户契约 | `README.md`、`README.zh-CN.md` | 首屏覆盖平台、致谢、安装/自检、状态/退出码、常见问题，开发者材料文末 | 缺平台表、致谢、状态码/常见问题、开发者说明 | 双语言补齐对应章节，保持中英顺序对应 |
| sdist 清单 | `MANIFEST.in` | complex 库要求 `prune` 非正式测试/构建/数据/文档/日志/参考/技能并排除二进制缓存 | 仅 `prune myqcd/testing` 和 `.pytest_cache` | 补全 `prune` 与 `global-exclude`；重新构建 sdist 验证包含/排除项 |
| 本地 PDF | `docs/formalization.pdf` | 本地生成物；不破坏文档边界，根 `.gitignore` 忽略 | 用户要求留存本地 PDF，但不入库 | 保持 98,781 B、11 页本地 PDF；`README` 记录编译命令；`git check-ignore` 确认忽略 |
| 本地测试端口 | `myqcd/testing/myqcd/` | complex 库测试端口分层 | 本库仅有非正式 pytest 树，无包内正式快速端口 | 登记为本地架构例外；`MANIFEST.in` 排除、`pytest.ini` 声明、根块记录 |
| 历史日志生命周期 | `logs/v*.txt` | 全局 complex 框架 tag 后清理报告副本 | 本库原有约定长期保留历史证据快照 | 本地原约定优先，登记为只读例外，不在格式批次删除 |
| 注释语言 | `myqcd/**` 既有注释/docstring、Lean 中文说明 | complex 库第一方代码注释/docstring 为英文 | 历史大量中文注释；当前不改写业务逻辑 | 登记既有历史中文注释为只读例外；新写非形式化 Python 注释按英文规范，docs/logs/skills 正文中文为主 |
| 根文件例外 | `pyproject.toml`、`MANIFEST.in`、`README.zh-CN.md` | 复杂库根文件白名单及例外登记 | 旧根块根文件白名单未列全 | 根块登记构建/发布/双语契约例外 |
| RTD 固定文件 | `docs/<lang>/{.readthedocs.yaml,conf.py,index.rst,requirements.txt}` | 合法固定文件名例外 | 全局旧审计曾报 DOC_EXTENSION；现脚本识别 RTD 源目录 | 登记本地例外；`docs/.gitignore` 保持 `en/`、`zh/` 放行 |
| 任务文档 | `docs/` | form Step 8 要求任务 Markdown 文档记录目标/冲突/改动/证据/恢复 | 上轮缺任务文档 | 新增本文件并纳入最终提交 |

## 改动清单

- 根规则与技能：`AGENTS.md`（经 `form-agents-sync.sh` 同步 `form-skill` 标记块）、
  `skills/AGENTS.md`、`skills/form/SKILL.md`、`skills/form/AGENTS.md`、
  `skills/lean-docs/SKILL.md`。
- 文档与 README：`README.md`、`README.zh-CN.md`、
  `docs/AGENTS.md`、`docs/en/overview.md`、`docs/zh/overview.md`、
  `docs/en/install.md`、`docs/zh/install.md`、本文件 `docs/form_audit_20261229.md`。
- 打包：`MANIFEST.in`（补 complex 库 prune/global-exclude 规则）。
- 无业务 Python 代码、版本号、Lean 形式化定理或已发布产物改动；
  `docs/formalization.pdf` 保持本地忽略状态。

## 验证证据

- `form-audit.sh --root /home/zhangxin/MyQCD --strict --quiet`：补齐索引后
  findings=0、errors=0、warnings=0，exit=0。
- `form-agents-sync.sh --root ... --content data/tmp/form_agents_block.md --check --quiet`：
  exit=0；`form-snapshot-verify.sh --quiet`：exit=0。
- `form-data-tracking-check.sh --quiet`：exit=0；`form-large-files-check.sh --quiet`：exit=0。
- `git diff --check`：exit=0；旧路径/标签边界与技能指针检查无当前可执行旧路径。
- 定向测试（`test_myqcd_formalization.py`、`test_myqcd_formalization_data_contract.py`、
  `test_myqcd_docs_contract.py`）：95 passed；双语言 Sphinx `-W`：`build succeeded.`。
- 全量 `python -m pytest -q`：**407 passed in 283.78s**。
- 新 `MANIFEST.in` 构建 `myqcd-0.6.0.tar.gz` 并审计 tar：排除
  `docs/logs/refer/skills/data/myqcd/testing/AGENTS.md/__pycache__`，包含
  `py.typed`、双语 README、`pyproject.toml`、`MANIFEST.in` 与 formalization Lean/TeX 资产，
  `SOURCES.txt` 无 `/home/`。
- `docs/formalization.pdf`：98,781 B、11 页；`git check-ignore -v docs/formalization.pdf`
  输出 `.gitignore:8:*`，确认不入库。
- git 交付：本任务改动与日志提交普通推送 GitLab/Gitee，最终标签在日志提交上创建并验证三端同步。

## 未决项

- 既有历史中文代码注释/docstring 未逐文件翻译（只读例外，避免大范围无关改动）。
- 本地忽略的 `build/`、`dist/`、`myqcd.egg-info/`、`.pytest_cache/` 未删除（未持有删除授权）。
- 外部 ReadTheDocs 控制台配置与本轮未涉及的远端构建状态不在本地可验证范围；沿用既有
  GitHub 镜像 → RTD 自动构建验证路径。

## 恢复方法

- 本轮修改可按提交回退；如需只撤销文档契约，用 `git revert <commit>` 恢复
  `README*.md`、`docs/`、`MANIFEST.in` 与技能索引；根规则恢复可用
  `git show <parent>:AGENTS.md` 对照 `form-agents-sync.sh` 标记块。
- `docs/formalization.pdf` 为忽略本地文件，可按 `myqcd/formalization/README.md` 的
  XeLaTeX 命令重新生成，不影响 Git 历史。
- 已推送标签不通过改写恢复；新增修复使用新提交和新标签。

## 新版 form（12 维作用域覆盖）复核记录

2026-12-29 全局 form 技能新增 `references/scope-coverage.md`，要求每次 `~form` 输出
12 行覆盖表并逐项留证；本节补录本次复核证据，原整改内容与恢复方法不变。

| # | 维度 | 适用 | 本次证据（命令输出或 `文件:行号`） | 结论 | 处理 |
|---|---|---|---|---|---|
| 1 | 目录与根文件 | complex | `git ls-files` 顶层仅 `data/docs/logs/myqcd/refer/skills`；根文件仅 `.gitignore/.gitmodules/AGENTS.md/LICENSE/MANIFEST.in/README*.md/pyproject.toml/pytest.ini`；`git check-ignore` 显示 `docs/formalization.pdf` 被 `.gitignore:8:*` 忽略、RTD 源与发布文件放行 | 通过 | 保留本地 PDF 本地忽略例外；根块已登记根文件例外 |
| 2 | 命名与标签边界 | complex | `form-audit --strict` findings=0/errors=0/warnings=0；`git grep -nE '\b(stab\|dev\|bug\|test)[0-9]+...' -- '*.py' '*.lean' '*.sh' '*.md'` 无命中；`AGENTS.md:44` 登记标签边界 | 通过 | 标签仅出现在日志/版本引用与规则说明；观察 `tag-chain.sh --check` 历史标签问题见第 12 行 |
| 3 | 代码注释与 docstring | complex | `myqcd/wick.py:1-12` 为英文契约 docstring；`AGENTS.md:88` 登记既有历史中文代码注释/docstring（含 Lean 中文说明）只读例外；`form-audit` 未报问题 | 通过（本地例外） | 新写非形式化 Python 注释用英文；历史中文不批量翻译 |
| 4 | README | complex | `wc -l`：`README.md` 244、`README.zh-CN.md` 225；`grep '^## '` 验证双语章节对应且 `For developers`/`开发者说明` 位于文末；语言切换、平台表、致谢、状态码/常见问题、最小示例均在首屏或用户契约区；`docs/en/formalization.md` 等代码块经 docs-contract 测试 | 通过 | 保持双语同步；后续命令/版本变更时同步两侧 |
| 5 | docs 与 RTD | complex | `git ls-files docs/en`/`docs/zh` 各 59 文件；`docs/.gitignore` 仅放行 `en/zh`；双站 `python -m sphinx -b html -W` 均 `build succeeded.`；`python_blocks=104 asserts=104 skipped=0 missing=[]`；`grep 0.6.0` 命中 `pyproject.toml`、`myqcd/__init__.py`、两侧 `conf.py`、`overview.md`、`install.md` | 通过（本地页面结构例外） | 保留既有领域分页与多章节 toctree，不缩减为 PyQCU 七节 15 文件模板；`docs/AGENTS.md` 已索引全部跟踪文档；本地忽略 PDF 见 `myqcd/formalization/README.md` |
| 6 | skills | complex | `for d in skills/*/` 均含 `SKILL.md`+`AGENTS.md`；frontmatter `name` 与目录名 5/5 一致；`skills/AGENTS.md` 有 `当前 5/5`、`## 技能表（5/5）`；references/scripts/examples 文件均有 SKILL/AGENTS 指针；无 `.opencode/skills` 镜像 | 通过 | `skills/form/SKILL.md` 已补新版 12 维覆盖表、局部例外与 follow 标签规则 |
| 7 | 各类接口 | complex | 5 个 CLI `--help`（`myqcd`、`operator_audit`、`pyqcd_theory_audit`、`formalization`、`formalization.data_contract`）全部 rc=0；`python -m myqcd --paper-id __missing_paper__` rc=2；`myqcd/__init__.py` 等 20 个模块有 `__all__`；`git ls-files` 无第一方 `.h/.c/.cpp/.cu` C ABI 文件（仅 `refer/` 上游） | 通过（C ABI 不适用） | 状态与退出码语义已写入双 README；无 C ABI/共享协议同步点 |
| 8 | logs 与报告生命周期 | complex | `logs/.gitignore` 仅放行 `AGENTS.md/README.md/*.txt`；`git ls-files logs` 39 项；`git show stab13:logs/v2026122913-2.txt` exit=0 可读；`AGENTS.md:89` 登记历史日志保留为本地只读例外；日志命名均通过 `form-audit` | 通过（本地例外） | 历史日志快照长期保留，不按全局 tag 后清理生命周期删除；新日志按时间戳命名并更新 `logs/AGENTS.md` |
| 9 | data 与缓存/凭据 | complex | `git ls-files data` 仅 `.gitignore/AGENTS.md/README.md`；`data/.gitignore` 为 `* + !.gitignore/!AGENTS.md/!README.md`；`form-data-tracking-check.sh --quiet` rc=0；`form-audit` 凭据扫描无 ERROR | 通过 | 运行数据/缓存仅落 `data/` 或 `logs/data/` 忽略区；不 `git add -f` |
| 10 | 测试 | complex | `git ls-files` 显示测试集中于 `myqcd/testing/myqcd/test_*.py`（`pytest.ini` 声明）；`python -m pytest -q` 定向 95 passed；同代码树全量基线 407 passed（2026-12-29 283.78s）；`compileall` exit=0 | 通过（本地测试端口例外） | 既有非正式 pytest 树为唯一测试树，sdist 通过 `MANIFEST.in` 排除；无包内正式快速端口，根 `AGENTS.md` 已登记 |
| 11 | 打包/发布 | complex | `.gitignore` 为 `*`+扩展白名单+`.*`+发布放行块；`git check-ignore -v --no-index` 证明 `pyproject.toml`/`MANIFEST.in`/RTD 源放行、`docs/formalization.pdf` 忽略；`MANIFEST.in` 含元文件、源码、formalization 资产与 `prune build/dist/data/docs/logs/refer/skills/myqcd/testing`、global-exclude；sdist 重建审计排除 docs/logs/refer/skills/data/testing/AGENTS，包含 py.typed/README/pyproject/MANIFEST/Lean+TeX 且 `SOURCES.txt` 无 `/home/`；`twine check` PASSED；`logs/v2026122911.txt` 为 0.6.0 发布台账 | 通过 | 发布仍仅发 sdist；下一次版本发布按 README/checklist 与任务日志继续留证 |
| 12 | refer 与 Git 交付 | complex | `git ls-files -s -- refer/git-rep`：7 个参考子库均为 `160000` gitlink（PyQCD 等），4 个映射符号链接为 `120000` 只读链接；`git submodule status -- refer/git-rep` 均与固定提交一致；`refer/git-rep/README.md` 记录来源/提交/许可，分析文档在 `refer/git-rep/docs/`；`form-large-files-check.sh` 通过；`git diff --check` 通过；`tag-chain.sh --check` 报告 `stab9`–`stab13` 5 个历史标签缺少 `follow` 前缀（均已推送，按硬闸门不改写） | 通过（历史标签链例外待授权） | 既有已推送标签保持原样；新注解标签使用 `follow <前标签>, ...` 格式；如需修复历史标签链须用户明确确认改写已推送标签 |

覆盖 12/12；其中第 3、5、8、10、12 项按根 `AGENTS.md` 登记的本地例外或硬闸门限制处理，
并在最终报告中复述。历史已推送标签 `stab9`–`stab13` 的 follow 前缀修复需单独显式授权，
本次不改写标签对象。
