---
name: lean-docs
description: |
  当用户询问 Lean 4 入门、语法、依赖类型、证明与 tactic、mathlib、Lake/elan 工具链、
  VS Code 配置、项目构建与版本配对，或需要 Lean 应用示例、形式化方案、把 QCD/物理对象
  写进 Lean、排查 Lean 报错时使用；也适用于 `~lean-docs` 显式调用、编写或审查 Lean
  文档与示例代码。参考源来自 leanprover-community.github.io、mathlib.org 及官方文档的
  整理转排，并附本库实测环境事实。
metadata:
  openclaw:
    emoji: 📘
---

# lean-docs — Lean 4 中文文档、示例与形式化指南

本技能是 MyQCD 的 Lean 4 文档入口：把官方与社区文档整理成可检索的中文知识库，
给出可直接运行的示例，并记录本库（SC 集群与当前环境）的实测工具链状态。它服务于
本库「Lean 推导 + 验证格点 QCD/理论物理」的大方向，但不把尚未实现的形式化说成已完成。

## 执行前置

遵循根 `AGENTS.md`、`skills/AGENTS.md` 与本目录 `AGENTS.md` 的公共契约。
文档整理日期为 2026-12-25，在线文档版本与本地工具链版本会漂移；回答版本敏感问题前
先查 `references/toolchain.md` 的实测记录与用户实际安装版本（`lean --version`、
`lake --version`、`lean-toolchain`）。

## 文档地图（按需读取）

| 文件 | 内容 | 何时读取 |
|---|---|---|
| `references/language.md` | Lean 4 语言核心：依赖类型、项与定义、归纳类型、结构、类型类、命名空间、模块系统、宏基础 | 问语法、类型、定义方式、模块/可见性、元编程入门 |
| `references/proofs-and-tactics.md` | 命题即类型、证明风格、tactic 速查、化简与自动化、归纳/calc、公理与 sorry 审计 | 写证明、选 tactic、证明报错、检查可信性 |
| `references/mathlib.md` | mathlib 结构、导入策略、命名与检索、代数/矩阵/分析/测度/Lie 代数覆盖、物理相关 API | 找引理、用 mathlib 类型类、判断某数学对象是否已有库 |
| `references/toolchain.md` | elan/lake/VS Code、项目模板、版本配对、缓存与网络问题、性能、本库 SC 集群实测 | 安装/建项目/构建失败/版本不匹配/缓存报错 |
| `references/physics-qcd.md` | QCD 与格点物理形式化路线、有限维矩阵/李代数/规范不变性建模、能力边界与分阶段计划 | 设计物理形式化、把公式落成 Lean 定义、规划 QCD 项目 |
| `references/learning-resources.md` | 学习路径、官方与社区资源清单、推荐顺序、提问方式 | 规划学习路线、查官方文档/教程链接 |
| `references/sources.md` | 参考来源、抓取日期、版本口径、示例验证状态 | 需要出处、许可证或验证范围 |
| `examples/README.md` | 示例文件索引、依赖、运行方式与编译状态 | 需要示例或准备运行示例 |
| `examples/01_core_basics.lean` | 核心语法与基础类型示例 | 入门语法 |
| `examples/02_tactics.lean` | 逻辑与代数 tactic 示例 | 写证明 |
| `examples/03_inductive_structures_classes.lean` | 归纳类型、结构与类型类示例 | 数据结构建模 |
| `examples/04_algebra_matrices.lean` | 群引理、有理/复数计算、2×2 矩阵、迹与共轭 | 矩阵与代数 |
| `examples/05_analysis.lean` | 连续性、导数与序列极限示例 | 分析命题 |
| `examples/06_qcd_su2_example.lean` | Pauli 矩阵、交换子与迹（SU(2) 代数骨架） | QCD 物理形式化 |
| `examples/07_metaprogramming.lean` | Lean 元编程与宏/策略入门示例 | 扩展工具 |
| `examples/08_wilson_loop_gauge_invariance.lean` | Wilson 线规范变换与闭路迹不变性 | 格点 QCD 形式化 |
| `examples/08_wilson_loop_gauge_invariance.tex` | 示例 08 由 Lean `#latex_export` 自动生成的 LaTeX 伴生产物 | 检查 Lean→LaTeX 同步 |

示例位于 `examples/`，核心 Lean 示例不依赖 mathlib；带 `import Mathlib` 的示例需要在
已配置匹配版本 mathlib 的 Lake 项目内运行。

## 核心原则

1. **版本先对齐，再谈语法与 API**：Lean 工具链、`lean-toolchain`、mathlib tag 与
   `lake-manifest.json` 必须互相匹配；本库 SC 集群实测配对是 Lean 4.33.0 ↔ mathlib
   v4.33.0。`master` 与较早的工具链混用是缓存报错与 API 不存在的首要原因。
2. **文档是可检索的地图，不是大段抄录**：本技能只做整理、转排与中文解释，具体 API
   签名以当前版本的 Mathlib API 文档和 Loogle 为准；引用来源写入 `sources.md`。
3. **示例必须可验证或有明确标签**：运行 `lean`/`lake env lean` 验证后再宣称通过；
   无法运行的示例必须标 `unverified` 并写明缺口（缺工具链、缺 mathlib 缓存等），
   不得把未编译的代码写成“已验证”。
4. **证明与数值计算分开**：Lean 证明的是精确命题；格点 QCD 的数值测量、拟合与误差
   分析在 Lean 之外完成。形式化可以覆盖定义、对称性、代数恒等式与精确重正化关系，
   但不能把“数值实验”混同于“形式化证明”。
5. **小内核与公理审计**：tactic 只生成证明项，由内核检查；提交形式化成果前检查
   `sorry`、自定义公理与 `#print axioms`，区分可计算证明与 `native_decide` 等信任扩展。
6. **渐进披露**：先读 `SKILL.md` 定位，再按上表只读需要的 reference；只在任务确实
   涉及多个领域时通读全部文档。
7. **最小可运行示例优先**：先用小类型、小矩阵（2×2）、具体数值或简单归纳证明打通
   语法，再抽象到一般 N/群/算符；QCD 形式化先做有限维代数骨架，再谈积分与测度。
8. **环境数据只落在 `data/`**：Lean 项目、下载的工具链、缓存与编译产物放
   `data/lean/` 或 `data/tmp/`；正式日志写 `logs/`，不把运行数据写进技能目录。

## Git 检查

有 Git 且本次产生文件改动时，执行 `git diff --check` 和定向复查；不自动暂存、提交或推送。
新增或修改本技能文档后，同时检查 `skills/AGENTS.md` 索引与 `references/sources.md` 口径。

## 触发时机

- 用户询问“Lean 怎么入门”“Lean 语法/类型/tactic/mathlib 怎么用”“lean-lake 怎么配”；
- 需要编写、修改、解释或审查 Lean 4 代码与证明；
- 需要把公式、代数结构、矩阵恒等式、李代数或 QCD 定义写成 Lean；
- 项目构建报错、版本与 mathlib 不匹配、`lake exe cache get`/`leantar` 失败；
- 显式输入 `~lean-docs` 或要求查找本技能中的示例。

## 工作流程

### Step 1. 分类任务并定位文档

按任务主诉选择入口，一次只读相关文档：

| 任务主诉 | 先读 | 再看 |
|---|---|---|
| 入门/概念/学习顺序 | `references/learning-resources.md`、`SKILL.md` 第 1 节 | `references/language.md` |
| 语法/定义/类型类/模块 | `references/language.md` | `examples/01_core_basics.lean`、`03_inductive_structures_classes.lean` |
| 证明卡住/选 tactic | `references/proofs-and-tactics.md` | `examples/02_tactics.lean` |
| 找 mathlib 定义/引理 | `references/mathlib.md` | API 文档、Loogle、`#check`/`exact?` |
| 构建/安装/报错 | `references/toolchain.md` | 本机 `lean --version`、`lake --version` |
| 物理/QCD 形式化 | `references/physics-qcd.md` | `examples/06_qcd_su2_example.lean` |
| 查来源/验证状态 | `references/sources.md`、`examples/README.md` | 用户环境实际编译输出 |

### Step 2. 给出答案或实现

- 概念问题：先给物理/数学图像与最小例子，再给 lean 代码；说明版本依赖与未覆盖边界。
- 写代码：遵循项目既有命名与 `lakefile` 布局，最小改动；新项目从
  `references/toolchain.md` 的最小模板开始，固定工具链与 mathlib tag。
- 物理形式化：先明确“要证明的精确命题”与“对象编码”，检查退化情形（N=0/1、矩阵
  尺寸、符号约定），再写定义与引理；不要把尚未定义的对象直接塞进 theorem。
- 引用外部 API 时优先用 `#check`、`exact?`、`apply?`、`simp?` 或 Loogle 验证名称；
  不凭记忆编造引理名。

### Step 3. 验证

```bash
# 查看环境（存在时）
lean --version
lake --version

# 在 Lean 项目根目录下验证单个文件
lake env lean path/to/File.lean

# 核心示例（无 mathlib）也可直接运行
lean examples/01_core_basics.lean
```

- 能运行则记录命令、退出码与关键输出；失败时按报错定位并修复。
- 本机缺 Lean 或 mathlib 缓存时，明确写“未验证”及原因，不伪造通过记录。
- 修改示例后同步更新 `examples/README.md` 的验证状态；修改环境事实后同步更新
  `references/toolchain.md` 日期与证据。

### Step 4. 结构化交付

按「改动内容 → 推理依据 → 验证结果 → 后续步骤」汇报，并注明引用的文档/来源与
验证版本。仅做解答无文件改动时省略改动文件清单，但仍写清验证缺口。

## 错误处理

| 场景 | 处理 |
|---|---|
| 版本不匹配 / 缓存报错 | 读 `references/toolchain.md`；先对齐 `lean-toolchain` 与 mathlib tag，再重建项目或重下缓存 |
| `leantar not found` / `bad .ltar file` | 检查 `PATH` 是否含 `lean` 与 leantar 版本；官方/conda 工具链差异见 toolchain 文档，未验证前标 `unverified` |
| 本机无 `lean`/`lake` | 不假设可编译；给出安装/`Agent1` 路径，所有示例标注未在本地编译 |
| 请求的引理名不确定 | 用 `#check`、Loogle、API 文档核对；无法核对时给概念写法并标“需确认 API 名” |
| 证明 `simp` 循环或极慢 | 用 `simp only [...]`、`simp?`、`rw` 定向重写、`set_option trace.Meta.Tactic.simp.rewrite true` 定位，必要时拆引理 |
| 用户要求复杂 QCD 形式化 | 先按 `physics-qcd.md` 做范围切分与对象建模，说明数值/测度部分边界，采用分阶段可验证小目标 |
| 外部参考站不可达 | 记录访问日期与失败事实；可先用本地 `sources.md` 与技能文档中的已整理内容，不编造新网址内容 |
| 示例无法在目标版本编译 | 修复或降级为明确标记的草案；不得保留错误 API 并宣称可运行 |
| 任务涉及多份长文档 | 按文档地图分批读取，只汇总结论与路径，不在回复中倾倒全文 |

## 注意事项

- 本目录正文是对官方/社区文档的中文整理与原创示例，不是网站镜像全文；版权与来源见
  `references/sources.md`。
- 在线文档（如 Language Reference）可能描述比本库工具链更新的 Lean 版本；使用
  `module`、新 tactic 或新 API 前先确认本机版本。
- 数学记号与物理约定要在代码旁写清（例如生成元取 `σᵢ/2` 还是 `σᵢ`，`ℂ` 上矩阵的
  共轭转置），避免“证明正确但物理量定义错”。
- 不把 `sorry`、未解 `axiom` 或未编译文件当作完成成果；诚实报告缺口。
