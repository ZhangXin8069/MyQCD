# AGENTS.md — MyQCD

## 项目边界

- 本库的核心定位是解释 `refer/git-rep/PyQCD/` 中的物理，专注 QCD，尤其是格点
  QCD、胶子算符、梯度流、重正化、匹配和 TMD-PDF。本库的大方向是使用严格的
  Lean 推导加验证格点 QCD 或更多理论物理领域的形式化逻辑。主包 `myqcd/` 提供可执行公式
  审计；`docs/` 保存物理说明与报告；`refer/papers/`、`refer/books/` 保存本地
  LaTeX 文献辅助；`skills/` 保存维护技能；`logs/` 保存机器证据；`data/` 保存
  不入库的运行数据。
- `docs/pyqcd_reference/` 保存从 PyQCD 固定提交吸收的只读文档快照；其正文中的历史
  绝对路径和旧接口不构成当前运行入口。
- `refer/git-rep/PyQCD/` 是唯一 PyQCD 源码事实源，
  `refer/git-rep/PyQCD/refer/` 是其只读参考树（含 `refer/` 下指向其子目录的只读
  映射符号链接）。不得修改或移动上游子模块内容；除
  经明确吸收任务审核并登记 SHA-256 的 `docs/` 快照外，不得复制其内容，新增说明
  写入 `refer/git-rep/docs/`。
- 不在未获明确授权时读取 `/root/MyQCD` 之外的目录，也不得退回使用仓库外同级 PyQCD。
  真实系综或 GPU 验证必须另行确认资源与运行时，不能用旧产物冒充新验证结果。
- 一次任务只修改相关文件；不得用 `git add -A`、强制推送、删除未跟踪用户文件或改写
  已推送标签来解决格式问题。

## 技能执行公共契约

1. 先读本文件、目标目录最近的 `AGENTS.md` 和对应 `SKILL.md`，再检查相关代码与入口。
2. 先执行只读审计和功能基线，列出批次、验证命令与回退点；计划内低风险整改可直接执行。
3. 修改后运行最小相关验证；全库改动还必须运行根测试、语法检查、旧引用搜索和严格审计。
4. 不编造物理结论、测试结果、远端状态或文件证据；未执行或不具备条件的验证明确标记为缺口。
5. 完成后按「改动内容 → 推理依据 → 验证结果 → 后续步骤」汇报。

<!-- form-skill:start -->
## form 格式约定

> 本库原有明确约定与本节通用规则冲突时，以原有约定为准；用户明确指令优先于二者。

- 库类型：`complex`。
- 主导语言：根包与技能脚本为 Python；交付文档和参考转排为 LaTeX/Markdown；其余资源为数据或图片。
- 文件、函数、变量、对象命名：Python 文件与模块全小写下划线，包私有模块 `_` 前缀；
  类型大驼峰；普通函数与变量小写下划线；模块级常量全大写下划线。数学/领域缩写可保留
  标准大写（`QCD`、`TMD`、`SU3`）；`__init__.py`、`__main__.py` 为语言强制例外。
- 名称质量与标签边界：名称清晰、简短、语义完整；Git 标签名（`stabN`、`devN` 等）只可作
  版本引用，禁止进入路径、对象、函数、变量、配置键或测试标识。
- 顶层目录白名单：`data/`、`docs/`、`logs/`、`myqcd/`、`refer/`、`skills/`。
- 根文件白名单：`README.md`、`README.zh-CN.md`、`LICENSE`、`.gitignore`、`.gitmodules`、
  `pytest.ini`、`pyproject.toml`（setuptools 根构建入口）、`MANIFEST.in`（sdist 清单）、
  `AGENTS.md` 及 agent 配置文件；新增根文件需先登记理由。
- Agent 指令文件唯一名称是 `AGENTS.md`；`AGENT.md` 是历史输入错误，不是兼容别名。
  同目录同时存在两者时，先合并有效内容到 `AGENTS.md` 并去重，再删除 `AGENT.md` 并同步引用。
- 技能索引与计数：当前 `5/5` 项技能，以 `skills/AGENTS.md` 为唯一索引；新增/删除技能时同步
  `skills/AGENTS.md` 的 `当前 N/N`、`## 技能表（N/N）` 与根规则中的技能数量。
- 文档、日志、数据：
  - `docs/` 只放 Markdown、TeX、PDF 和图片；`docs/en/`、`docs/zh/` 为 per-language
    ReadTheDocs/Sphinx 源目录，`docs/.gitignore` 只保留允许的站点源；根目录不设
    `.readthedocs.yaml`；`docs/formalization.pdf` 为本地编译 PDF，按根 `.gitignore` 忽略。
  - `logs/` 只跟踪 `AGENTS.md`、生成的 `.gitignore` 和 `log/json/tsv/csv/txt` 文件；
    日志命名使用 `vYYYYMMDD[HH[MM[SS]]][-N].txt`；历史日志快照按本库约定保留，不允许 `.DS_Store`。
  - `data/` 只跟踪 `.gitignore`、`AGENTS.md`、`README.md`；运行内容、缓存与图片由
    `data/.gitignore` 排除，`scripts/form-data-tracking-check.sh` 必须在提交/推送前通过。
- 测试入口与功能复现：
  - 测试入口：`python -m pytest`（当前发布基线 407 passed）；非正式测试树为
    `myqcd/testing/myqcd/`，由 `pytest.ini` 声明，sdist 通过 `MANIFEST.in` 排除。
  - 快速复现：`python -m compileall -q myqcd`；`python -m myqcd`；
    `python -m myqcd.operator_audit --root .`；`python -m myqcd.pyqcd_theory_audit --root .`；
    `python -m myqcd.formalization --root .`。
  - 文档构建：`python -m sphinx -b html -W docs/en <输出目录>` 与 `docs/zh` 双语言均须通过；
    `conf.py` 的 `version`/`release`、`overview.md` 版本与 `install.md` 版本断言随发布同步。
  - Lean 形式化复验：在匹配的 Lean 4.33.0 + mathlib v4.33.0 项目运行
    `lake env lean myqcd/formalization/lattice_chain.lean` 与 XeLaTeX；编译/PDF 说明见
    `myqcd/formalization/README.md`。
- 覆盖矩阵：每次 `~form` 审计先读取全局 `references/scope-coverage.md`，在任务报告与最终
  汇报中输出 12 行覆盖表（维度/适用/命令输出或 `文件:行号` 证据/结论/处理），不得仅以
  `form-audit` exit 0 替代语义维度检查。
- 格式验证入口：
  `FORM_SKILL_DIR="${FORM_SKILL_DIR:-$HOME/configure/skills/form}"`；
  `"$FORM_SKILL_DIR/scripts/form-audit.sh" --root "$(git rev-parse --show-toplevel)" --strict --quiet`；
  `"$FORM_SKILL_DIR/scripts/form-snapshot-verify.sh" --quiet`。
  历史环境若仅提供 `/root/configure/skills/form`，使用该只读路径等价执行。
- 参考 Git 库：统一以 submodule 放在 `refer/git-rep/<name>`；`refer/git-rep/README.md` 记录
  每个子库的路径、来源、固定提交、用途与许可/致谢；本库分析文档只放 `refer/git-rep/docs/`；
  子库工作树只读，不修改或复制上游内容。PyQCD 唯一源码事实源是仓库内
  `refer/git-rep/PyQCD/`，仓库外同级 PyQCD 不再作为有效入口。
- Git 交付与清理边界：按 `~form` 批准范围逐个暂存本任务文件（禁止 `git add -A`/`git add .`），
  分批次提交并普通推送；禁止强推、改写或删除已推送标签。每个暂存批次运行
  `form-data-tracking-check.sh` 与 `form-large-files-check.sh`；除用户明确授权外禁止提交单个
  大于 `10,000,000` 字节的文件。不得删除未跟踪用户文件。
- 标签链格式：新建注解标签的说明以 `follow <前一标签>, ...` 开头，便于 `tag-chain.sh --check`；
  既有已推送的历史标签不得在未获明确授权时改写或删除。
- 本地已批准例外：
  1. ReadTheDocs 固定文件名 `docs/<lang>/{.readthedocs.yaml,conf.py,index.rst,requirements.txt}`；
     MyQCD 既有双语领域分页结构（每侧 59 个跟踪文件、当前 toctree 与页面集合）按本地原约定
     保留，不缩减为 PyQCU 七节 15 文件模板；
  2. `docs/formalization.pdf` 为本地忽略 PDF（根 `.gitignore` 的 `*` 白名单规则排除）；
  3. `myqcd/testing/myqcd/**` 为本库唯一非正式 pytest 测试树，不随 sdist 发行；当前无包内正式
     测试端口，登记为本地测试端口架构例外；
  4. 既有历史中文代码注释/docstring（含 Lean 形式化中文说明）与历史 `logs/v*.txt` 证据快照
     保留为只读例外，不在格式治理批次中批量翻译/删除；新写或实质改写的非形式化 Python 代码
     注释遵循英文规范，`docs/`、`logs/`、`skills/` 正文以中文为主；
  5. 根文件 `pyproject.toml`、`MANIFEST.in`、`README.zh-CN.md` 为构建/发布/双语契约例外。
<!-- form-skill:end -->
