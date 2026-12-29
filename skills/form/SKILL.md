---
name: form
description: |
  当用户要求审计或整改 MyQCD 的命名、目录结构、代码框架、文档、日志、数据、
  测试布局、仓库清洁度、Read the Docs 文档站点或 Git 交付格式时使用；也用于
  同步根 `AGENTS.md` form 标记块、生成任务文档、执行 `~form` / `~diff` /
  `~init` / `~tag(dev)` 收尾或检查标签名边界。
metadata:
  openclaw:
    emoji: 📐
---

# form — MyQCD 格式治理

遵循根 `AGENTS.md` 的「技能执行公共契约」与 form 章节；本库为 **complex** 库，
主导语言为 Python（根包与技能脚本），交付文档和参考转排使用 LaTeX/Markdown。
通用命名矩阵、快照证据、复杂库框架和 12 维作用域覆盖矩阵读取全局 form 技能的 `references/`
（`FORM_SKILL_DIR=${FORM_SKILL_DIR:-$HOME/configure/skills/form}`），每次审计先读
`references/scope-coverage.md` 并在任务报告/最终汇报输出 12 行覆盖表；本库目录白名单、
已批准例外、验证命令和入口以根 `AGENTS.md` 为准。两者冲突时根 `AGENTS.md` 的本地
规则优先，并登记在本次 `docs/` 任务文档的冲突表中。

## 目录职责

| 路径 | 职责与边界 |
|---|---|
| `myqcd/` | Python 主包：公式审计、算符/费曼图、`formalization` Lean 资产与数据契约；正式资产受 `MANIFEST.in` 控制 |
| `myqcd/testing/myqcd/` | 本库批准的非正式 pytest 套件；不随 sdist 交付，`pytest.ini` 只声明该测试树 |
| `skills/` | 维护技能；每个技能有 `SKILL.md`、`AGENTS.md`，索引计数在 `skills/AGENTS.md` |
| `skills/form/` | 本文件与 `AGENTS.md`；不复制全局 form 脚本，审计脚本位于全局 configure 技能树 |
| `docs/` | 正式 Markdown、TeX、PDF 与图片；`docs/en/`、`docs/zh/` 为 per-language Sphinx/RTD 源 |
| `logs/` | `AGENTS.md` 索引、生成的 `.gitignore` 与 `vYYYYMMDD[HH[MM[SS]]][-N].txt` 历史日志快照 |
| `data/` | 不入库运行数据；仅跟踪 `.gitignore`、`AGENTS.md`、`README.md`，运行与缓存由 `data/.gitignore` 排除 |
| `refer/` | 只读参考树；`refer/git-rep/PyQCD/` 为 PyQCD 唯一源码事实源，外部子模块元数据见 `.gitmodules` 与 `refer/git-rep/README.md` |

## 不可破坏的不变量

1. `data/` 仅跟踪 `.gitignore`、`AGENTS.md`、`README.md`；`form-data-tracking-check.sh`
   必须通过，不以 `git add -f` 绕过。
2. Agent 指令文件唯一名称是 `AGENTS.md`；发现 `AGENT.md` 先合并去重再删除单数文件并
   同步全部现行引用。
3. `logs/` 仅跟踪允许扩展名（`log/json/tsv/csv/txt`）与 `AGENTS.md`、`.gitignore`；
   日志文件按 `vYYYYMMDD[HH[MM[SS]]][-N].txt` 命名，不允许 `.DS_Store`。
4. `refer/**` 保留上游目录名与只读内容；不修改 `refer/git-rep/PyQCD/` 子模块工作树，
   当前可执行文件与现行文档只使用仓库内 `refer/git-rep/PyQCD/` 路径。
5. 根文件与顶层目录遵守根 `AGENTS.md` 的 form 白名单；根构建/发布例外
   （`pyproject.toml`、`MANIFEST.in`、`README.zh-CN.md`）在根规则中登记，不新增未登记根文件。
6. 标签名只用于版本定位和版本引用，禁止进入文件、目录、对象、函数、变量、配置键或
   测试标识；历史标签不被改写或删除。
7. 禁止 `git add -A`/`git add .`、force push、删除未跟踪用户文件和向仓库外写入。

## 本库特化规则

- **命名与语言**：Python 模块/文件全小写加下划线，私有模块 `_` 前缀；类型大驼峰，
  函数/变量小写下划线，模块常量全大写下划线；领域缩写 `QCD/TMD/SU3` 可保留大写。
  既有历史中文代码注释/docstring 登记为只读例外；新写或实质改写的非形式化 Python 代码注释
  使用规范英文，`docs/`、`logs/`、`skills/` 正文中文为主，README 与 RTD 双站中英对应。
- **文档站点**：每语言独立 `docs/<lang>/{.readthedocs.yaml,conf.py,index.rst,requirements.txt}`；
  仓库根不放 `.readthedocs.yaml`；`conf.py` 的 `version`/`release` 与
  `pyproject.toml`、`myqcd/__init__.py` 同批同步；`overview.md` 写当前版本，`install.md`
  保留版本断言；双语围栏代码块逐字节一致；每次改 `docs/` 运行双语言
  `python -m sphinx -b html -W`（输出放 `data/`）。站点用户入口只写安装后公共入口，
  不引用仅源码存在的 `testing/`。
- **README**：根 `README.md` 与 `README.zh-CN.md` 成对，首屏覆盖定位、平台/运行时能力、
  致谢、安装与自检、入口与最小示例、输入输出/状态码与常见问题、文档/仓库/许可证；
  `## For developers` / `## 开发者说明` 置于文末，列出源码构建、测试、文档构建、`skills/`、
  `logs/` 和 `data/` 边界。
- **正式化/发布资产**：`myqcd/formalization/` 的 `.lean/.tex/.md` 由
  `[tool.setuptools.package-data]` 与 `MANIFEST.in` 保留；`myqcd/testing/` 被 `prune`；
  `MANIFEST.in` 同时 `prune build/dist/data/docs/logs/refer/skills` 并排除缓存/二进制。
  本地编译的 `docs/formalization.pdf` 保留在工作区，由根 `.gitignore` 的 `*` 白名单规则忽略，
  用 `git check-ignore -v docs/formalization.pdf` 证明不入库；编译命令记录在
  `myqcd/formalization/README.md`。
- **测试与复现**：
  - `python -m pytest`（根非正式测试套件；当前发布基线 407 passed）；
  - `python -m compileall -q myqcd`；
  - `python -m myqcd`、`python -m myqcd.operator_audit --root .`、
    `python -m myqcd.pyqcd_theory_audit --root .`、`python -m myqcd.formalization --root .`；
  - 修改 Lean/文档/打包时追加 `lake env lean myqcd/formalization/lattice_chain.lean`（所需
    Lean 4.33.0 + mathlib v4.33.0 环境）、XeLaTeX 编译、sdist/twine 内容审计与本地隔离 venv 复验。
- **form 审计入口**：
  ```bash
  FORM_SKILL_DIR="${FORM_SKILL_DIR:-$HOME/configure/skills/form}"
  "$FORM_SKILL_DIR/scripts/form-audit.sh" --root "$(git rev-parse --show-toplevel)" --strict --quiet
  "$FORM_SKILL_DIR/scripts/form-snapshot-verify.sh" --quiet
  "$FORM_SKILL_DIR/scripts/form-data-tracking-check.sh" --root "$(git rev-parse --show-toplevel)" --quiet
  "$FORM_SKILL_DIR/scripts/form-large-files-check.sh" --root "$(git rev-parse --show-toplevel)"
  ```
  若运行环境只有 `/root/configure/skills/form` 路径，将 `FORM_SKILL_DIR` 指向该只读技能树；
  不修改全局脚本。
- **本地批准例外（登记在根 `AGENTS.md`）**：
  1. RTD 固定文件名 `docs/<lang>/{.readthedocs.yaml,conf.py,index.rst,requirements.txt}`；MyQCD
     既有双语领域分页结构（每侧 59 个跟踪文件与当前 toctree）按本地原约定保留，不缩减为
     PyQCU 七节 15 文件模板；
  2. `docs/formalization.pdf` 为本地忽略产物；
  3. `myqcd/testing/myqcd/**` 是本库唯一测试树（非正式 pytest 端口），sdist 通过 `prune` 排除；
  4. 既有历史中文代码注释/docstring（含 Lean 形式化中文说明）为只读例外，历史 `logs/v*.txt`
     快照按本库约定长期保留，不按全局 tag 删除生命周期移除；
  5. 根文件 `pyproject.toml`、`MANIFEST.in`、`README.zh-CN.md` 为构建/发布/双语契约例外。

## 工作流程

1. **只读锁定与审计**：确认 Git 根、分支、工作区状态、顶层目录、语言树与忽略规则；执行
   `form-audit --strict`、快照、data、large-files、`git diff --check`、`python -m myqcd`；
   按全局 `scope-coverage.md` 生成 12 维覆盖表（维度/适用类型/本次命令输出或 `文件:行号`
   证据/结论/处理），`form-audit` exit 0 不能替代 #3–#7、#10–#12 的语义检查。
2. **建立冲突表**：逐项列出 `对象/类型/当前位置/预期规则/冲突/处理`；先判资产合法还是布局真违规，
   合法例外精确登记到根 `AGENTS.md`，不整体 `--exclude` 或关闭审计。
3. **生成/同步根规则**：读取根 `AGENTS.md`，将本库特化 form 区块写入临时文件并用
   `form-agents-sync.sh --root <root> --content <file>` 更新标记块，再用 `--check` 验证
   幂等一致（不得手工改写标记块或覆盖块外本地约定）。
4. **分批整改**：按目录/移动/引用/文档/测试/清理/Git 依赖顺序执行；每批后运行最小相关验证，
   不保留断链旧引用；技能目录增删时同步 `skills/AGENTS.md` 两处计数与根规则技能数。
5. **文档与任务报告**：更新相关 `AGENTS.md`/README/技能表/代码注释；在 `docs/` 写入本次
   技术任务 Markdown 文档，记录目标、冲突表摘要、12 维覆盖表、改动、验证证据、未决项与
   恢复方法；历史日志原件保持只读。
6. **功能复现与收尾**：运行根 `pytest`、编译/入口冒烟、旧路径搜索、`git diff --check`、
   form-audit `--strict`、快照验证、data/large-files 闸门；仅逐个暂存本任务文件，写清晰提交
   消息并普通推送；确认本地/远程分支与标签一致，新注解标签的说明以
   `follow <前一标签>, ...` 开头（通过 `tag-chain.sh --check` 检查）；既有已推送标签不得在
   未获明确授权时改写或删除。

## 验收证据

| 维度 | 证据 | 通过条件 |
|---|---|---|
| 目录/命名 | `form-audit.sh --strict` TSV 与退出码 | findings=0 或例外逐条登记且有依据 |
| 规则快照 | `form-snapshot-verify.sh --quiet` | 退出码 0 |
| 根规则同步 | `form-agents-sync.sh --check` | 标记块一致，块外本地约定保留 |
| 文档/注释 | 双 README、`docs/`、RTD 双站 `sphinx -W`、示例块 | 结构/版本/围栏一致，示例通过；外部网页标未验证 |
| 打包/测试边界 | `MANIFEST.in`、`pytest.ini`、sdist 审计、`pytest` | 非正式树排除、正式资产包含、测试全通过 |
| 数据/大文件/Git | 专项脚本、`git diff --check`、远端与标签 | 仅白名单跟踪，单文件 ≤10,000,000 B，推送一致 |

## 错误处理

| 场景 | 处理 |
|---|---|
| `form-audit` 有 findings | 区分真实违规与合法例外；真实违规立即整改，合法例外精确登记后重跑 |
| `form-agents-sync.sh --check` 失败 | 用 `--content` 重新同步标记块，不手工覆盖；检查标记唯一且顺序正确 |
| 文档版本漂移 | 同步 `pyproject.toml`、`myqcd/__init__.py`、`docs/{en,zh}/conf.py`、`overview.md`、`install.md` 并重跑 `sphinx -W` |
| sdist 混入测试/文档/缓存 | 修正 `MANIFEST.in` 的 `prune`/`global-exclude` 后重新构建并审计 `tar -tzf` 与 `SOURCES.txt` |
| 大文件/数据边界命中 | 停止提交该批次，列出路径与超限字节数；不静默提升阈值或 `git add -f` |
| 权限路径不存在 | 使用 `$HOME/configure` 等价技能树并在任务文档记录实际命令；不改全局配置 |

## 注意事项

- 全局 form 参考与本地规则冲突时以根 `AGENTS.md` 的本地明确约定为准，并登记冲突表；
  例如本库历史日志保留、非正式测试树和既有中文注释均属于已批准本地例外。
- 禁止用删除未跟踪用户文件的方式“让审计通过”；本地 `build/`、`dist/`、`myqcd.egg-info/`、
  `.pytest_cache/` 被忽略但不自动清理。
- 不编造未执行的测试、远端状态或压缩包内容；发布批次必须记录真实 sha256、sdist 体积、
  安装复验与远端标签证据。
