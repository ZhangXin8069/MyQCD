# AGENTS.md — MyQCD skills

本目录存放 MyQCD 项目的 agent 技能库。MyQCD 以解释
`refer/git-rep/PyQCD` 中的格点 QCD 物理为核心，`{~skill-name}` 触发。
当前 5/5 项技能；各技能的 `SKILL.md` 描述触发与工作流，`AGENTS.md` 给出目录约束。

## 技能表（5/5）

| 技能 | 用途 |
|---|---|
| `form` | MyQCD 命名、目录、数据/日志边界、测试布局与 Git 交付格式治理 |
| `lean-docs` | Lean 4 中文文档、语法/证明/mathlib/工具链参考、物理/QCD 形式化路线与可验证示例 |
| `long-context-monograph` | 大体量只读资料的全量覆盖、分批评审、专著合并、LaTeX 与机器证据治理 |
| `myqcd-release` | PyPI、Read the Docs、双语 README、算符/费曼图文档与 GitLab/Gitee 双远端发布 |
| `myqcd-env-scnq` | SC 集群登录节点与 Agent1 专用计算分区、mamba 环境、Lean/mathlib 形式化工具链配置 |

对外部 PyQCD 内容的说明写入 `refer/git-rep/docs/`；不修改
`refer/git-rep/PyQCD/` 子模块工作树。
