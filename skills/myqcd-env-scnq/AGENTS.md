# AGENTS.md — myqcd-env-scnq

先读根 `AGENTS.md`、`skills/AGENTS.md` 和本目录 `SKILL.md`。本目录维护 MyQCD 在
SC 集群（登录节点 `login10`、专用计算分区 `Agent1`）上的运行与形式化工具链配置。

- 规范全文：`SKILL.md`
- 按需读取：`references/environment-facts.md`（节点、分区、Python/mamba/Lean
  指纹）、`references/lean-mathlib.md`（mamba 安装 Lean 4 与 mathlib v4.33.0）
- 可执行模板：`scripts/agent1_job_template.sh`
- 硬边界：登录节点只做功能验证与轻量检查，重测试/构建提交 `Agent1`；不改系统级
  配置，不删除或覆盖已有 mamba 包缓存；运行数据与 mathlib 项目只落在 `data/`。
- 参考来源为外部 SC 集群环境技能的格式与经验，本技能全部事实以本库实测为准。
