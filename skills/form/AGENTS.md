# AGENTS.md — MyQCD form skill

先读根 `AGENTS.md`、`skills/AGENTS.md` 和本目录 `SKILL.md`。本目录维护 MyQCD 的命名、
目录、日志、数据、测试布局、文档/RTD 与 Git 交付格式规则。

- 通用 form 流程与本地特化见 `SKILL.md`；全局参考位于
  `${FORM_SKILL_DIR:-$HOME/configure/skills/form}/references/`。
- 严格审计入口见 `SKILL.md` 的「本库特化规则」；根 `AGENTS.md` 的 form 标记块必须通过
  `form-agents-sync.sh --check`。
- `refer/**` 是只读来源树；既有历史中文注释、历史日志快照、非正式测试树与本地忽略 PDF
  作为根 `AGENTS.md` 登记的本地例外，不在格式批次中静默删除或整体排除审计。
- 每次完整 `~form` 任务的冲突表、改动、验证证据与恢复方法写入 `docs/` 的 Markdown 任务文档。
