# 来源、版本口径与验证状态

本文件记录 `skills/lean-docs` 的参考来源、抓取日期、版本口径、整理原则与示例验证状态。
本技能正文是中文整理与原创示例，不是任何网站的全文镜像；遇到版本差异以官方文档与
本机编译器为准。

## 1. 在线参考来源（2026-12-25 抓取/核对）

| 来源 | URL | 本技能使用方式 |
|---|---|---|
| Lean Community 首页 | <https://leanprover-community.github.io/> | 社区入口、文档/项目/社区链接结构 |
| Lean Community 学习资源 | <https://leanprover-community.github.io/learn.html> | 学习路径与教材/教程清单（`learning-resources.md`） |
| Mathlib 文档总览 | <https://leanprover-community.github.io/documentation.html> | Divio 四象限文档分类、指南/参考/解释资源表 |
| Mathlib 官网镜像 | <https://mathlib.org/> | 社区主页镜像与贡献规范入口（naming/style） |
| Mathlib 主题概览 | <https://leanprover-community.github.io/mathlib-overview.html> | 数学领域覆盖地图（`mathlib.md`） |
| Mathlib API 文档 | <https://leanprover-community.github.io/mathlib4_docs/> | 查找定义/定理签名的权威入口 |
| Mathlib Tactic 索引 | <https://leanprover-community.github.io/mathlib4_docs/tactics.html> | tactic 名称与分类参考 |
| Loogle 声明搜索 | <https://loogle.lean-lang.org/> | 按名字或结论形状搜索引理 |
| Lean 4 安装指南 | <https://docs.lean-lang.org/lean4/doc/quickstart.html> | VS Code + Lean 4 扩展推荐安装流程 |
| Lean 4 Language Reference | <https://lean-lang.org/doc/reference/latest/> | 语言语义、章节结构、模块系统等（抓取时覆盖 4.38.0-rc2） |
| Theorem Proving in Lean 4 | <https://lean-lang.org/theorem_proving_in_lean4/> | 类型论与证明教材入口 |
| Functional Programming in Lean | <https://lean-lang.org/functional_programming_in_lean/> | Lean 编程与 monad 教材入口 |
| Mathematics in Lean | <https://github.com/leanprover-community/mathematics_in_lean> | 数学形式化主教材入口 |
| Glimpse of Lean | <https://github.com/PatrickMassot/GlimpseOfLean> | 快速实战教程入口 |
| Natural Number Game | <https://adam.math.hhu.de/#/g/hhu-adam/NNG4> | 交互入门教程入口 |
| Module System Quickstart | <https://leanprover-community.github.io/extras/module-system-quickstart.html> | `language.md` §9 可见性/phase 整理 |
| Mathlib 命名规范 | <https://mathlib.org/contribute/naming.html> | `mathlib.md` 命名约定 |
| Mathlib 代码风格 | <https://mathlib.org/contribute/style.html> | 贡献/风格要点 |
| Mathlib 文档风格 | <https://leanprover-community.github.io/contribute/doc.html> | 文档风格入口 |
| Lean 4 tactic cheatsheet | <https://leanprover-community.github.io/papers/lean-tactics.pdf> | 常用 tactic 速查来源之一 |
| Lean 4 Glossary | <https://leanprover-community.github.io/glossary.html> | 术语表核对 |
| MWE 说明 | <https://leanprover-community.github.io/mwe.html> | 提问时提供最小可复现示例 |
| Zulip Chat | <https://leanprover.zulipchat.com/> | 社区问答入口 |
| Mathlib GitHub | <https://github.com/leanprover-community/mathlib4> | 源码、issue 与贡献入口 |

## 2. 本库本地事实来源

- `skills/myqcd-env-scnq/SKILL.md`：SC 集群（`login10`/`Agent1`）mamba
  `lean4 4.33.0`、mathlib `v4.33.0`、`lake exe cache get` 失败与 parastor 性能等
  2026-12-19 实测记录；`skills/myqcd-env-scnq/references/lean-mathlib.md` 有详细命令与 manifest 经验。
- 根 `AGENTS.md`、`skills/AGENTS.md`：仓库边界、命名/日志/数据规则。
- 本技能写作时的本地检查（2026-12-25）：当前 WSL 环境初始无 `lean`/`lake`/`elan`
  与 `data/lean/`；为验证示例在 `data/tmp/` 下载官方 Lean 4.33.0 工具链（见 §4）。

## 3. 版本口径（重要）

- Language Reference 在线版在 2026-12-25 抓取时标题写覆盖 **Lean 4.38.0-rc2**；
  该版本可能高于本库固定工具链。涉及 `module`、`meta`、`grind`、新语法/API 时，
  必须先确认本机 `lean --version` 与 `lean-toolchain`。
- 本库 SC 集群实测配对：**Lean 4.33.0 + mathlib v4.33.0**（见
  `skills/myqcd-env-scnq`）。mathlib `master` 当时要求 `leanprover/lean4:v4.38.0-rc1`，
  与 4.33.0 不兼容。
- 本次在 `data/tmp/` 用于校验示例的官方发布包为 `lean-4.33.0-linux.tar.zst`
  （`lean --version` 报 `4.33.0, commit d8b18978322de05a8f3dba51ef03cf5461676c17`，
  `lake 5.0.0-src+d8b1897`，`leantar 0.1.20`）；这与 SC 集群 conda 包报告的 commit
  字符串不同（技能记录为 `5da8a13c...`），两者都属于 4.33.0 系列，但不混同来源。
- Mathlib API 名称随版本变化；本技能示例验证以实际编译结果为准（见 §4），
  未编译的片段不作“已通过”声明。

## 4. 示例验证状态（2026-12-25；2026-12-28 增补 08）

| 文件 | 依赖 | 验证命令 | 状态 |
|---|---|---|---|
| `../examples/01_core_basics.lean` | 仅 Lean 核心 | `data/tmp/lean43-extract/.../bin/lean <repo>/skills/lean-docs/examples/01_core_basics.lean` | 通过（exit=0） |
| `../examples/02_tactics.lean` | Mathlib | `lake env lean <repo>/skills/lean-docs/examples/02_tactics.lean` | 通过（exit=0） |
| `../examples/03_inductive_structures_classes.lean` | Mathlib | `lake env lean <repo>/skills/lean-docs/examples/03_inductive_structures_classes.lean` | 通过（exit=0） |
| `../examples/04_algebra_matrices.lean` | Mathlib | `lake env lean <repo>/skills/lean-docs/examples/04_algebra_matrices.lean` | 通过（exit=0） |
| `../examples/05_analysis.lean` | Mathlib | `lake env lean <repo>/skills/lean-docs/examples/05_analysis.lean` | 通过（exit=0） |
| `../examples/06_qcd_su2_example.lean` | Mathlib | `lake env lean <repo>/skills/lean-docs/examples/06_qcd_su2_example.lean` | 通过（exit=0） |
| `../examples/07_metaprogramming.lean` | `import Lean`（核心） | `data/tmp/lean43-extract/.../bin/lean <repo>/skills/lean-docs/examples/07_metaprogramming.lean` | 通过（exit=0） |
| `../examples/08_wilson_loop_gauge_invariance.lean` | Mathlib + 系统 mamba Lean 4.33.0 | `lake env lean /home/zhangxin/MyQCD/skills/lean-docs/examples/08_wilson_loop_gauge_invariance.lean` | 通过（exit=0；无 sorry；标准公理；生成同名 `.tex`，XeLaTeX exit=0） |

- 全部示例在 2026-12-25 实际编译通过（exit=0）：01、07 用官方 Lean 4.33.0 直接运行；
  02–06 在临时项目 `data/tmp/lean-docs-check`（`lean-toolchain` = `leanprover/lean4:v4.33.0`，
  mathlib `v4.33.0` commit `db584cd6...`，缓存 8690 个文件解压成功）用 `lake env lean`
  运行。验证命令与摘要保存在 `data/tmp/lean-docs-check/verify.log`（`data/` 被 Git 忽略）。
- `08_wilson_loop_gauge_invariance.lean`（2026-12-28 新增）：对应
  `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
  的 Wilson 线规范变换与闭合 Wilson 圈迹不变定理；在本机 `data/tmp/lean-docs-check`
  的 Lean 4.33.0 + mathlib v4.33.0 环境用 `lake env lean` 编译通过（exit=0），
  `#print axioms` 仅依赖标准公理 `[propext, Classical.choice, Quot.sound]`。
  文件内 `#latex_export` 命令从 Lean 环境导出准确 LaTeX，生成同目录
  `08_wilson_loop_gauge_invariance.tex`；XeLaTeX 编译 exit=0（2026-12-28 实测）。
  系统用户环境已通过 mamba 安装 Lean 4.33.0（`/home/zhangxin/miniforge3/envs/lean4`，
  `lean`/`lake`/`leantar` 链接到 `/home/zhangxin/.local/bin`，在 PATH 上）。
- 验证范围限制：这是 WSL 本机用官方 4.33.0 发布包（`leantar 0.1.20`）做的临时项目
  校验，**不是** SC 集群 conda `lean4 4.33.0`（`leantar 0.1.19`）的复验；SC 集群的
  mathlib 缓存/构建状态仍以 `skills/myqcd-env-scnq` 记录为准（当时 `unverified`）。
- 验证过程中 `lake update` 首次因 GitHub 连接超时导致 `batteries` clone 失败（curl 28），
  重试后成功；未修改系统配置，所有下载与项目都在 `data/tmp/`。

## 5. 版权与引用

- Lean 4、Mathlib 及其文档站点内容版权归各自作者/社区所有（Mathlib4 采用 Apache-2.0
  许可证；网站另见页脚 LICENSE 链接）。本技能的正文是对公开文档的概念整理与中文
  改写，引用少量 API 名称、命令与示例；不批量复制受版权保护的原文或整站内容。
- 若需引用 Mathlib 或其文档，参见社区 cite 页面：
  <https://leanprover-community.github.io/cite.html>。
- 发现本技能内容与当前官方文档冲突时，以官方最新文档与本机验证结果为准，并更新
  本文件、对应 reference 与 `../examples/README.md` 的验证记录。
