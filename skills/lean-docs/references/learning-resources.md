# 学习路径与资源清单

本文件整理 Lean 4 的学习路线、官方/社区资源、术语表与提问方式。链接与标题整理自
Lean Community 的 Learning resources 与 Documentation overview 页面（2026-12-25 抓取），
完整来源清单见 `sources.md`。版本提醒：旧教程可能使用 Lean 3 或旧版 mathlib API；
现在应从 Lean 4 材料开始。

## 1. 按背景选择入门路线

### 1.1 数学背景（想形式化数学）

1. **Natural Number Game (NNG4)**（在线交互，几小时）：熟悉自然数归纳与 tactic 基本操作。
   <https://adam.math.hhu.de/#/g/hhu-adam/NNG4>
2. **Mathematics in Lean (MIL)**：标准数学形式化教材，涵盖逻辑、集合、代数、分析、
   测度、拓扑；配套 VS Code 练习。
   <https://github.com/leanprover-community/mathematics_in_lean>
3. **Mathematics in Lean 的短语手册（Mathlib Phrasebook）**：查“数学概念怎么在 Lean/Mathlib
   里说/定义”。<https://leanprover-community.github.io/mathlib-phrasebook/>
4. **Theorem Proving in Lean 4 (TPIL4)**：偏类型论基础，理解依赖类型、归纳与证明项。
   <https://lean-lang.org/theorem_proving_in_lean4/>
5. 进阶：读 Mathlib 源码与 API 文档，挑 good first issue 贡献。

### 1.2 计算机/软件工程背景（想写程序、验证与 tactic）

1. **Functional Programming in Lean**：Lean 语法、数据类型、类型类、monad、IO。
   <https://lean-lang.org/functional_programming_in_lean/>
2. **Theorem Proving in Lean 4**：补类型论与证明基础。
3. **The Hitchhiker's Guide to Logical Verification**：程序验证与逻辑。
   <https://github.com/blanchette/interactive_theorem_proving_2024/raw/main/hitchhikers_guide_2024_lmu_desktop.pdf>
4. **Metaprogramming in Lean 4**：自定义 tactic、宏、elaborator。
   <https://leanprover-community.github.io/lean4-metaprogramming-book/>
5. **Introduction to Tactic Writing in Lean**：
   <https://github.com/mirefek/lean-tactic-programming-guide>
6. **Lean 4 (Meta)programming Cookbook**：
   <https://leanprover-cookbook.github.io/lean-metaprogramming-recipes/>

### 1.3 物理背景（想形式化 QCD/理论物理）

1. 先读本目录 `physics-qcd.md` 与 `mathlib.md`，明确可形式化边界；
2. 用 NNG4 / Glimpse of Lean 熟悉目标状态与 tactic：
   <https://github.com/PatrickMassot/GlimpseOfLean>
3. 学 `Mathematics in Lean` 的代数、线性代数、分析章节，重点矩阵与群；
4. 读 `../examples/04_algebra_matrices.lean` 与 `../examples/06_qcd_su2_example.lean`，
   先跑通小矩阵，再把熟悉的一个恒等式（迹恒等式、Pauli 关系、矩阵交换子）写成 Lean；
5. 再设计有限格点规范场定义（`physics-qcd.md` §4），不要一开始就挑战连续场论。

## 2. 核心资源表

| 资源 | 类型 | 适合阶段 | 链接 |
|---|---|---|---|
| Natural Numbers Game (NNG4) | 交互教程 | 零基础 | <https://adam.math.hhu.de/#/g/hhu-adam/NNG4> |
| Glimpse of Lean | 快速实战教程 | 有数学基础、想快速上手 | <https://github.com/PatrickMassot/GlimpseOfLean> |
| Mathematics in Lean | 教材 + 练习 | 系统学习形式化数学 | <https://github.com/leanprover-community/mathematics_in_lean> |
| Mechanics of Proof | 教材（更慢节奏） | 数学背景较弱 | <https://leanprover-community.github.io/documentation.html>（文档总览中检索） |
| Theorem Proving in Lean 4 | 教材（类型论基础） | 想理解底层逻辑 | <https://lean-lang.org/theorem_proving_in_lean4/> |
| Functional Programming in Lean | 教材（编程） | 程序员 / 学元编程前 | <https://lean-lang.org/functional_programming_in_lean/> |
| The Hitchhiker's Guide to Logical Verification | 教材（程序验证） | CS 背景 | <https://github.com/blanchette/interactive_theorem_proving_2024/raw/main/hitchhikers_guide_2024_lmu_desktop.pdf> |
| Metaprogramming in Lean 4 | 教材（元编程） | 写 tactic/宏 | <https://leanprover-community.github.io/lean4-metaprogramming-book/> |
| Lean 4 Language Reference | 官方参考手册 | 查语法/语义细节 | <https://lean-lang.org/doc/reference/latest/> |
| Mathlib API documentation | API 文档 | 查定义/定理 | <https://leanprover-community.github.io/mathlib4_docs/> |
| Mathlib Documentation Overview | 文档导航（Divio 分类） | 找教程/指南/解释/参考 | <https://leanprover-community.github.io/documentation.html> |
| Mathlib Overview | 学科覆盖地图 | 看某数学领域是否已覆盖 | <https://leanprover-community.github.io/mathlib-overview.html> |
| Loogle | 声明搜索 | 找引理/定理名 | <https://loogle.lean-lang.org/> |
| Tactic cheatsheet (PDF) | 速查表 | 证明卡住时 | <https://leanprover-community.github.io/papers/lean-tactics.pdf> |
| Mathlib tactics index | tactic 全索引 | 查 Mathlib tactic | <https://leanprover-community.github.io/mathlib4_docs/tactics.html> |
| Quickstart: Module System | 新特性说明 | 大型项目/模块可见性 | <https://leanprover-community.github.io/extras/module-system-quickstart.html> |
| Lean Glossary | 术语表 | 查社区术语 | <https://leanprover-community.github.io/glossary.html> |
| Online Lean editor | 在线环境 | 零安装试验 | <https://live.lean-lang.org/> |
| Zulip Chat | 社区问答 | 提问/讨论 | <https://leanprover.zulipchat.com/> |
| Mathlib GitHub | 源码/issue | 贡献/查实现 | <https://github.com/leanprover-community/mathlib4> |

## 3. 推荐学习顺序（自定进度）

### 第 1 阶段：能看懂目标与写基本证明（1–2 周）

- 完成 NNG4 或 Glimpse of Lean 的一部分；
- 理解 `Prop`/`Type`、`→`/`∀`/`∧`/`∨`/`∃`、`rfl`/`intro`/`exact`/`apply`/`rw`/`cases`/`induction`；
- 用 VS Code 观察 Infoview，学会读报错。

### 第 2 阶段：数学与 Mathlib 入门（2–4 周）

- 跟 `Mathematics in Lean` 做若干章（逻辑、集合、代数、线性代数）；
- 掌握 `simp`/`simp only`/`omega`/`linarith`/`ring`/`norm_num`/`calc`；
- 学会用 API 文档、Loogle、`#check`、`exact?`/`apply?` 找引理。

### 第 3 阶段：项目与形式化实践（持续）

- 建一个固定版本的 Lake 项目（见 `toolchain.md`）；
- 选一个小主题（矩阵迹恒等式、群论小引理、Pauli/Gell-Mann 关系、有限格点 plaquette）；
- 以“定义 → 小例子 → 引理 → 无 sorry → `#print axioms`”为标准交付；
- 有兴趣再学元编程与自定义 tactic。

## 4. 术语速查

| 术语 | 含义 |
|---|---|
| elaborator | 把用户语法与隐式信息变成内核项的组件；tactic 在其上运行 |
| kernel | 只检查证明项/定义是否满足类型的小核心，保证可靠性 |
| tactic | 操作目标状态的证明脚本，最终生成证明项 |
| `sorry` / `admit` | 占位未完成证明，编译通过但有警告 |
| axiom / `#print axioms` | 声明或查看证明依赖的公理 |
| Mathlib | Lean 4 社区数学库（版本需与 Lean 匹配） |
| Lake | Lean 的构建与包管理工具（`lakefile.toml`/`lake-manifest.json`） |
| elan | Lean 工具链管理器（按 `lean-toolchain` 切换版本） |
| `.olean` | 编译后的 Lean 模块对象文件；Mathlib 缓存提供预编译版本 |
| `@[simp]` | 标记为 `simp` tactic 使用的化简引理 |
| `@[ext]` | 标记外延性引理供 `ext` tactic 使用 |
| `Decidable` | 命题可判定实例，`decide` tactic 需要它 |
| `noncomputable` | 使用经典选择等不可计算定义时的标记 |
| MWE | Minimal Working Example：提问时提供的最小可复现 Lean 代码 |

## 5. 如何提问与求助

- 在 Zulip 或 GitHub issue 提问时提供 **MWE**（最小可复现代码）：
  - 完整 `import` 行、Lean/Mathlib 版本（`lean --version`、`lean-toolchain`）；
  - 期望目标与完整报错（不要只贴一行）；
  - 已尝试的方法。
  参见 <https://leanprover-community.github.io/mwe.html>。
- 提问前先 `#check`/`exact?`/`simp?` 与 Loogle 搜索，常能自行解决；
- 不要在公开渠道粘贴凭据、私有代码或未授权数据。

## 6. 阅读与引用注意

- 社区教材与网页不断更新；具体章节链接可能与抓取时不同，以文档总览页
  <https://leanprover-community.github.io/documentation.html> 为准。
- Lean 4 核心与 Mathlib 的许可证、引用方式见 `sources.md`；转载/再分发文档时注明来源与
  许可，不整站复制受版权保护的正文。
- 中文文档（本技能）是二次整理与原创示例；遇到与官方文档冲突时以当前版本官方文档与
  编译器行为为准，并回写修正本目录。
