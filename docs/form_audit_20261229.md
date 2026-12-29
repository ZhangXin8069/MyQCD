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
