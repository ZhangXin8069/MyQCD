# Agent 日志索引

## git-history-large-files-audit - stage - 2026-10-20 00:39:59 +0800
- 主任务: 审计并清理远程 Git 历史中大于 10MB 的文件
- 日志文件: logs/v202610200039.txt
- 文件大小: 3186 bytes
- 触发原因: 阶段成果
- 关键内容: 列出远端可达历史中 3 个大文件并等待破坏性操作确认
- 验证: path, size, required sections, conflict markers
- 批次状态: in-progress

## git-history-large-files-cleanup - final - 2026-10-20 01:03:58 +0800
- 主任务: 删除远端 Git 历史中大于 10MB 的文件并完成本地和远端历史瘦身
- 日志文件: logs/v2026102001.txt
- 文件大小: 5087 bytes
- 触发原因: 任务完成
- 关键内容: 已删除 3 个大文件，重写并推送 main 与 11 个标签，独立远端克隆验证通过
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## form-myqcd-20261020 - final - 2026-10-20 01:27:59 +0800
- 主任务: MyQCD ~form 整改：清理 logs/.DS_Store、同步根 form 标记块并完成验证
- 日志文件: logs/v2026102001-2.txt
- 文件大小: 8556 bytes
- 触发原因: 任务完成
- 关键内容: 完成唯一格式冲突清理、精确忽略与根规则同步；全部测试和审计通过，未提交或推送
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer-wick-audit-20261020 - final - 2026-10-20 03:23:11 +0800
- 主任务: 分析新增参考文档与代码并合并有效内容
- 日志文件: logs/v2026102003.txt
- 文件大小: 7166 bytes
- 触发原因: 任务完成
- 关键内容: 审计两个新增参考子模块，记录上游错误与许可边界，独立实现并验证 Wick 精确味道配对枚举。
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## tag-dev5-20261020 - final - 2026-10-20 03:34:49 +0800
- 主任务: 创建 dev5 开发快照标签
- 日志文件: logs/v2026102003-2.txt
- 文件大小: 4139 bytes
- 触发原因: 任务完成
- 关键内容: 检查 dev4 以来变更与全历史标签链，创建并验证本地附注标签 dev5，未推送。
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer-docs-20261021 - final - 2026-10-21 04:25:08 +0800
- 主任务: 整理参考子库 refer
- 日志文件: logs/v2026102104.txt
- 文件大小: 6535 bytes
- 触发原因: 任务完成
- 关键内容: 修正 refer 文档/索引漂移，补全 git-rep 子模块说明，复验两套选集 36/35 页
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## tag-dev6-20261021 - final - 2026-10-21 04:27:19 +0800
- 主任务: ~tag:dev
- 日志文件: logs/v2026102104-2.txt
- 文件大小: 4217 bytes
- 触发原因: 任务完成
- 关键内容: 在 HEAD 创建本地注释标签 dev6，记录子模块与日志提交，明确 refer 改动未纳入且未推送
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## tag-dev7-20261022 - final - 2026-10-22 14:19:51 +0800
- 主任务: ~tag:dev
- 日志文件: logs/v2026102214.txt
- 文件大小: 4842 bytes
- 触发原因: 任务完成
- 关键内容: 在 HEAD 创建并验证本地附注标签 dev7，完成测试、历史链与格式审计
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer-git-rep-sync-20261022 - stage - 2026-10-22 18:35:26 +0800
- 主任务: 同步 refer/git-rep 子模块到最新远端版本
- 日志文件: logs/v202610221835.txt
- 文件大小: 4064 bytes
- 触发原因: 阶段成果
- 关键内容: PyQCD 与 PyQCU 已快进到 origin/main；两个 GitHub 子模块因连接拒绝未更新
- 验证: path, size, required sections, conflict markers
- 批次状态: in-progress
## refer-git-rep-sync-20261022-final - final - 2026-10-22 18:39:10 +0800
- 主任务: 同步 refer/git-rep 四个子模块到最新远端版本
- 日志文件: logs/v2026102218.txt
- 文件大小: 5122 bytes
- 触发原因: 任务完成
- 关键内容: 四个子模块均已初始化并与各自上游最新提交同步；LQCD 最小相关测试通过，FeynCalc 因缺少 Wolfram 运行时未测试
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## pyqcd-physics-refocus-20261022 - final - 2026-10-22 19:30:13 +0800
- 主任务: 重构 MyQCD 为 PyQCD 格点 QCD 物理说明库
- 日志文件: logs/v2026102219.txt
- 文件大小: 8147 bytes
- 触发原因: 任务完成
- 关键内容: 定位、目录、参考路径和子模块已重构；根测试与公式审计通过，课程 PDF 全量视觉验收保留为后续步骤
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## remove-deprecated-lqcd-course-20261022 - final - 2026-10-22 19:45:27 +0800
- 主任务: 删除 MyQCD 已弃用的课程内容
- 日志文件: logs/v2026102219-2.txt
- 文件大小: 6621 bytes
- 触发原因: 任务完成
- 关键内容: 课程文档、技能、生成/验证代码、日志和缓存已删除；现行引用清零，测试、报告编译和严格格式审计通过
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## absorb-pyqcd-docs-20261022 - final - 2026-10-22 20:10:06 +0800
- 主任务: 用 ~absorb 将 PyQCD docs 中的格点 QCD 物理文档吸收到 MyQCD docs
- 日志文件: logs/v2026102220.txt
- 文件大小: 6167 bytes
- 触发原因: 任务完成
- 关键内容: 完整审计 175 个候选文件，按固定提交吸收 163 个物理文档；哈希、PDF、TeX、测试、公式审计、理论审计和格式审计均完成
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## gluon-tmd-review-20261023 - final - 2026-10-23 00:27:45 +0800
- 主任务: 恢复并完成核子胶子 TMD-PDF 格点 QCD 详尽理论综述
- 日志文件: logs/v2026102300.txt
- 文件大小: 7108 bytes
- 触发原因: 任务完成
- 关键内容: 恢复会话 01a16448-8ccb-7f82-8652-5cfaafcbdeae；完成 43 页综述的文献修订、编译、公式/引用/格式与根测试验证；严格格式审计仅有 21 条既有只读快照路径告警
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## gluon-tmd-algorithm-figures-20261023 - final - 2026-10-23 00:50:47 +0800
- 主任务: 为核子胶子 TMD-PDF 综述补充 BiCGSTAB 算法、详细物理解释与图形化表达
- 日志文件: logs/v2026102300-2.txt
- 文件大小: 6992 bytes
- 触发原因: 任务完成
- 关键内容: 新增 1 个单页 Unpreconditioned BiCGSTAB 算法、2 个求解器/传播子物理子节、4 幅原生 TikZ 图，并把求解误差纳入预算、验收和复现清单；论文扩至 49 页且通过编译、引用、图形与格式验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## gluon-tmd-formulas-visual-20261023 - final - 2026-10-23 01:00:29 +0800
- 主任务: 增强核子胶子 TMD-PDF 理论综述的公式密度与版面层次
- 日志文件: logs/v2026102301.txt
- 文件大小: 6395 bytes
- 触发原因: 任务完成
- 关键内容: 新增 16 个编号关系、4 个关键公式卡、1 个物理判据框和 1 个尺度审计框；重构摘要框、章节标题规则与图题样式；论文扩至 50 页并通过编译、公式、引用、图形和格式验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## gluon-tmd-review-supplement - final - 2026-10-23 01:13:47 +0800
- 主任务: 充实核子胶子 TMD-PDF 综述并完成 PDF 与审计验证
- 日志文件: logs/v2026102301-2.txt
- 文件大小: 6951 bytes
- 触发原因: 任务完成
- 关键内容: 综合 PyQCD docs 的实现层材料，扩充综述公式、表格、物理解释和验收门控，并完成编译、格式、公式与 Git 验证。
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## gluon-tmd-review-resume-final - final - 2026-10-23 02:02:40 +0800
- 主任务: 完成核子胶子 TMD-PDF 教程型专著最终交付
- 日志文件: logs/v2026102302.txt
- 文件大小: 6298 bytes
- 触发原因: 任务完成
- 关键内容: 轻量恢复旧会话断点，完成 152 页教程型专著最终编译、PDF 替换、公式/引用/格式/来源/PDF 与根测试验证。
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## pyqcd-reference-monograph-resume-final-20261023 - final - 2026-10-23 05:36:16 +0800
- 主任务: 恢复并完成 PyQCD 全量参考专著，完成 dev7 以来改动复审与稳定交付
- 日志文件: logs/v2026102305.txt
- 文件大小: 7688 bytes
- 触发原因: 任务完成
- 关键内容: 恢复超长会话断点，完成 391 页专著、163/87 覆盖、双轴复审微调、全量测试与稳定交付证据
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-init-dev9-20261031 - final - 2026-10-31 23:32:35 +0800
- 主任务: MyQCD diff -> init -> verify -> commit/push -> dev9 tag -> final log
- 日志文件: logs/v2026103123.txt
- 文件大小: 12869 bytes
- 触发原因: 任务完成
- 关键内容: 补齐 6 个维护目录 AGENTS.md，提交并推送 main，创建并推送 dev9，保留既有 PyQCD 指针变化
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## submodule-update - final - 2026-11-09 07:44:24 +0800
- 主任务: 更新子模块
- 日志文件: logs/v2026110907.txt
- 文件大小: 4718 bytes
- 触发原因: 任务完成
- 关键内容: 初始化 3 个子模块; PyQCD 指针更新到 2e6c868 (0.2.1), 另两个保持原 pin
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-release - final - 2026-11-09 08:14:19 +0800
- 主任务: 吸收参考库并发布 myqcd 0.1.0
- 日志文件: logs/v2026110908.txt
- 文件大小: 9063 bytes
- 触发原因: 任务完成
- 关键内容: 同步 4 个参考库子模块; 新增算符/费曼图层; PyPI myqcd 0.1.0 发布并从远程复验; gitlab+gitee 双推
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-docs-release - final - 2026-11-09 09:12:10 +0800
- 主任务: 增加算符/费曼图展示并发布 myqcd 0.1.3
- 日志文件: logs/v2026110909.txt
- 文件大小: 8213 bytes
- 触发原因: 任务完成
- 关键内容: 16 个算符表、3 张 SVG 图、标准值对照、双语 README、完整 PyPI links、skills/myqcd-release; PyPI 0.1.3 与 RTD 构建验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-release-hardening - general - 2026-11-09 09:16:00 +0800
- 主任务: 修复 py.typed 跟踪与可复现构建
- 日志文件: logs/v20261109091600.txt
- 文件大小: 2223 bytes
- 触发原因: 一般记录
- 关键内容: py.typed 被白名单忽略；补跟踪并从 HEAD 重建 sdist；/tmp 满改用 data 运行区
- 验证: path, size, required sections, conflict markers
- 批次状态: in-progress
## myqcd-latex-docs - final - 2026-11-09 09:58:26 +0800
- 主任务: LaTeX 算符/费曼图文档与 myqcd 0.1.4
- 日志文件: logs/v2026110909-2.txt
- 文件大小: 6657 bytes
- 触发原因: 任务完成
- 关键内容: 启用 MathJax/dollarmath; 复杂算符实例; 自能/sunset 图; 环形/平行边/外部腿布局; PyPI 0.1.4 与 RTD 验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-audit-hardening - final - 2026-11-09 10:18:42 +0800
- 主任务: 启用自动监督并发布 myqcd 0.1.5
- 日志文件: logs/v2026110910.txt
- 文件大小: 4655 bytes
- 触发原因: 任务完成
- 关键内容: agent-nudge enabled/watch active; OSError 降级; operator_audit 30 项; PyPI 0.1.5; 双推 3fc4ee7
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## agent-supervision - general - 2026-11-09 10:26:24 +0800
- 主任务: 将 agent 监督间隔改为 30s
- 日志文件: logs/v20261109102624.txt
- 文件大小: 1880 bytes
- 触发原因: 一般记录
- 关键内容: 重启 watcher 为 idle-seconds=30/poll=5；保留失败恢复与空闲注入；PID 925413
- 验证: path, size, required sections, conflict markers
- 批次状态: in-progress
## myqcd-content-expansion - final - 2026-11-09 11:05:31 +0800
- 主任务: 扩充 myqcd 内容并发布 0.2.0
- 日志文件: logs/v2026110911.txt
- 文件大小: 4847 bytes
- 触发原因: 任务完成
- 关键内容: 9 个模块、16 个测试、42 个双语页; 文档 10.06×、总量 4.41×; PyPI 0.2.0 与 RTD 验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## myqcd-content-expansion - final - 2026-11-09 11:29:50 +0800
- 主任务: 扩充 myqcd 内容并发布 0.3.0
- 日志文件: logs/v2026110911-2.txt
- 文件大小: 3623 bytes
- 触发原因: 任务完成
- 关键内容: 5 个模块、5 个测试、4 个双语页; 文档 10.81×、总量 4.91×; PyPI 0.3.0 与 RTD 验证
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer更新+方向文档+环境技能 - final - 2026-12-19 04:33:52 +0800
- 主任务: 更新 refer/git-rep、新增 myqcd-env-scnq 与 Lean 形式化大方向
- 日志文件: logs/v2026121904.txt
- 文件大小: 11500 bytes
- 触发原因: 任务完成
- 关键内容: 子模块更新 PyQCD 0.5.21/feyncalc；Agent1 377 passed；新增 Lean 形式化大方向；Lean 4.33.0 经 mamba 安装；mathlib cache get 因 leantar 0.1.19 失败
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-intro - final - 2026-12-25 04:52:55 +0800
- 主任务: 简述 Lean 入门
- 日志文件: logs/v2026122504.txt
- 文件大小: 6010 bytes
- 触发原因: 任务完成
- 关键内容: Lean 4 入门知识简述；核实本机无 Lean 工具链，引用 SC 集群实测现状
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-docs - final - 2026-12-25 05:38:23 +0800
- 主任务: 创建 skills/lean-docs：Lean 4 整理文档与示例
- 日志文件: logs/v2026122505.txt
- 文件大小: 8836 bytes
- 触发原因: 任务完成
- 关键内容: 新增 Lean 4 中文文档 7 篇与 7 个示例；全部示例在官方 4.33.0+mathlib v4.33.0 下编译通过；记录来源与验证状态
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer-update-comp - final - 2026-12-25 08:52:43 +0800
- 主任务: 更新参考子库 refer/git-rep
- 日志文件: logs/v2026122508.txt
- 文件大小: 6366 bytes
- 触发原因: 任务完成
- 关键内容: PyQCD 更新至 0.5.22（9c98d9cb）、feyncalc 恢复至 409416c5；README 同步；提交 f0096ae 已推送；377 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## pyqcd-absorb-20261226 - final - 2026-12-26 11:23:01 +0800
- 主任务: 更新参考子库并吸收 PyQCD 更新
- 日志文件: logs/v2026122611.txt
- 文件大小: 7535 bytes
- 触发原因: 任务完成
- 关键内容: PyQCD 更新至 c3a788c（0.5.22）；181/181 吸收账本（adapt 6/reference-only 175）；新增 gluon_matching 与 bare-fit 统计规则；394 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-syntax-brief - final - 2026-12-28 09:12:55 +0800
- 主任务: 简报 Lean 4 语法
- 日志文件: logs/v2026122809.txt
- 文件大小: 5945 bytes
- 触发原因: 任务完成
- 关键内容: Lean 4 语法速览：声明/项/归纳结构/类型类/作用域/tactic/导入与常见坑
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-latex-output - final - 2026-12-28 09:23:19 +0800
- 主任务: Lean 输出 LaTeX 能力
- 日志文件: logs/v2026122809-2.txt
- 文件大小: 4673 bytes
- 触发原因: 任务完成
- 关键内容: Lean 核心无内建 LaTeX 导出；自定义命令实测可输出 LaTeX 字符串，ppExpr 需进一步翻译
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-wilson-proof - final - 2026-12-28 09:45:45 +0800
- 主任务: Lean 形式化 Wilson 圈规范不变性定理
- 日志文件: logs/v2026122809-3.txt
- 文件大小: 4548 bytes
- 触发原因: 任务完成
- 关键内容: 新增 08_wilson_loop_gauge_invariance.lean；Lean 4.33.0 + mathlib v4.33.0 编译通过，无 sorry，标准公理
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## lean-system-latex - final - 2026-12-28 10:36:51 +0800
- 主任务: 系统环境 mamba 安装 Lean 与 Wilson 示例 LaTeX 同步
- 日志文件: logs/v2026122810.txt
- 文件大小: 6461 bytes
- 触发原因: 任务完成
- 关键内容: mamba lean4 4.33.0 安装并接入 PATH；08 Wilson 示例新增 #latex_export 自动生成 .tex 并通过 XeLaTeX 编译
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## refer-mapping-sync - final - 2026-12-28 11:17:20 +0800
- 主任务: 同步 PyQCD 参考映射文档
- 日志文件: logs/v2026122811.txt
- 文件大小: 4668 bytes
- 触发原因: 任务完成
- 关键内容: 修复 huangcl 链接跟踪；同步 8 个映射与只读边界文档；61 路径验证通过；提交 07d52bf 已推送
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-chain - final - 2026-12-28 13:58:54 +0800
- 主任务: Lean 4 格点 QCD 推导链正式功能
- 日志文件: logs/v2026122813.txt
- 文件大小: 9223 bytes
- 触发原因: 任务完成
- 关键内容: 新增 myqcd.formalization：17 条 Lean 定理、Lean 生成 LaTeX、审计 CLI、双语文档与测试；400 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-3pt-bare-me - final - 2026-12-28 14:32:44 +0800
- 主任务: Lean 3pt/连通非连通/裸矩阵元形式化
- 日志文件: logs/v2026122814.txt
- 文件大小: 8270 bytes
- 触发原因: 任务完成
- 关键内容: 新增 9 条 3pt 连通/非连通与裸矩阵元 Lean 定理并同步 LaTeX、元数据、测试和双语文档；全量 400 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-baryon-data-contract - final - 2026-12-28 15:23:23 +0800
- 主任务: 顺序源/重子3pt与真实数值数据契约形式化
- 日志文件: logs/v2026122815.txt
- 文件大小: 8586 bytes
- 触发原因: 任务完成
- 关键内容: 新增 18 条 Lean 定理（顺序源、重子3pt、有限系综/Haar/连续外推/高斯积分/重组化矩阵元）与数值数据契约；44 定理，全量 406 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-color-tadpole-auth - final - 2026-12-28 16:28:46 +0800
- 主任务: 颜色行列式、三夸克颜色收缩、一维蝌蚪积分与数据认证
- 日志文件: logs/v2026122816.txt
- 文件大小: 7699 bytes
- 触发原因: 任务完成
- 关键内容: 新增 4 条 Lean 定理（SU(3) epsilon 行列式、三夸克颜色交换/Pauli 消失、一维蝌蚪积分）与数据样本均值/SHA-256 认证；48 定理，全量 407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-projectors-feynman-jackknife - final - 2026-12-28 17:03:44 +0800
- 主任务: 自旋/手征投影、Feynman 参数恒等式与 jackknife 摘要
- 日志文件: logs/v2026122817.txt
- 文件大小: 7289 bytes
- 触发原因: 任务完成
- 关键内容: 新增 6 条 Lean 定理（投影算符代数、实区间 Feynman 参数恒等式）与数据契约 jackknife 摘要；54 定理，全量 407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-finite-group-cutoff - final - 2026-12-28 17:38:25 +0800
- 主任务: 有限群 Haar 平均、有限截断蝌蚪积分与比值样本摘要
- 日志文件: logs/v2026122817-2.txt
- 文件大小: 7229 bytes
- 触发原因: 任务完成
- 关键内容: 新增 5 条 Lean 定理（一般有限群 Haar 平均、有限截断蝌蚪积分及 L→∞ 极限）与 3pt/2pt 比值 jackknife 摘要；59 定理，全量 407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## release-0.4.0-readthedocs - final - 2026-12-28 19:51:44 +0800
- 主任务: myqcd 0.4.0 发布：push、tag 与 ReadTheDocs 对齐
- 日志文件: logs/v2026122819.txt
- 文件大小: 8705 bytes
- 触发原因: 任务完成
- 关键内容: 版本 0.4.0 发布 PyPI，GitLab/Gitee/GitHub 同步 ee128b2，ReadTheDocs 中英文构建完成并验证 0.4.0 页面；准备创建 stab8
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## rtd-mathjax-svg-fix - final - 2026-12-28 21:08:00 +0800
- 主任务: 修复 ReadTheDocs 公式与符号显示错误
- 日志文件: logs/v2026122821.txt
- 文件大小: 6992 bytes
- 触发原因: 任务完成
- 关键内容: 定位 jsDelivr 上 MathJax 4 CHTML 动态资源失效；切换至 cdnjs 单文件 MathJax 3 SVG 并验证线上中英文全部页面
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-rigor-audit - final - 2026-12-28 22:30:16 +0800
- 主任务: Lean 形式化严格化整改：传播子存在性、有限维谱分解与空洞定理清理
- 日志文件: logs/v2026122822.txt
- 文件大小: 8611 bytes
- 触发原因: 任务完成
- 关键内容: 删除 4 个 rfl/平凡定理，新增 10 条真实证明（传播子 det 刻画、有限维矩阵谱分解、两态矩阵实现）；65 定理，407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-explicit-gamma-projectors - final - 2026-12-28 23:11:23 +0800
- 主任务: 显式 DeGrand–Rossi gamma 矩阵与 4x4 自旋投影形式化
- 日志文件: logs/v2026122823.txt
- 文件大小: 7197 bytes
- 触发原因: 任务完成
- 关键内容: 新增 14 条定理：显式 4x4 gamma Clifford/Hermitian/gamma5 与显式自旋/手征投影算符性质；79 定理，407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-spacetime-block-propagator - final - 2026-12-28 23:51:01 +0800
- 主任务: 传播子时空分块切片、时间局域解耦与 Schur 补分块逆形式化
- 日志文件: logs/v2026122823-2.txt
- 文件大小: 8187 bytes
- 触发原因: 任务完成
- 关键内容: 新增 8 条定理：时间块卷积、时间局域传播子解耦、Site 时间切片等价与 Schur 补显式逆；87 定理，407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## formalization-three-quark-spin-color - final - 2026-12-29 00:11:55 +0800
- 主任务: 电荷共轭矩阵、双夸克 Cγ5 顶点与三夸克自旋-颜色收缩形式化
- 日志文件: logs/v2026122900.txt
- 文件大小: 7941 bytes
- 触发原因: 任务完成
- 关键内容: 新增 9 条定理：显式电荷共轭/双夸克矩阵关系与三夸克自旋-颜色交换对称/Pauli 消失；96 定理，407 passed
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## release-0.5.0-grassmann-wick - final - 2026-12-29 01:26:41 +0800
- 主任务: myqcd 0.5.0 发布：有限外代数 Grassmann Wick 定理与全文档/技能/接口同步
- 日志文件: logs/v2026122901.txt
- 文件大小: 10736 bytes
- 触发原因: 任务完成
- 关键内容: 新增 8 条 Grassmann 外代数 Wick 定理（7 阶段 104 定理），同步文档/技能/接口与测试，发布 PyPI 0.5.0、RTD 双语与 Git 三端；准备 stab9
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## release-0.6.0-general-pair-pdf - final - 2026-12-29 11:02:32 +0800
- 主任务: myqcd 0.6.0 发布：任意 n 对外代数高斯归一化与 docs/formalization.pdf
- 日志文件: logs/v2026122911.txt
- 文件大小: 9866 bytes
- 触发原因: 任务完成
- 关键内容: 新增 3 条一般外代数/任意 n 对高斯归一化定理（7 阶段 107 定理），补充 PDF 编译说明并生成被忽略的 docs/formalization.pdf，发布 PyPI 0.6.0/RTD；准备 stab10
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## form-audit-push-tag - final - 2026-12-29 12:56:28 +0800
- 主任务: form 格式审计与仓库边界核验
- 日志文件: logs/v2026122912.txt
- 文件大小: 4352 bytes
- 触发原因: 任务完成
- 关键内容: form-audit strict findings=0；snapshot/data/large-files/myqcd/diff 通过；407 passed；日志归档后创建并推送 stab11
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## form-complex-compliance-push-tag - final - 2026-12-29 13:36:43 +0800
- 主任务: 补齐复杂库 form 要求：根规则/技能/README/版本/打包/索引与任务文档
- 日志文件: logs/v2026122913.txt
- 文件大小: 7081 bytes
- 触发原因: 任务完成
- 关键内容: form-audit 0/0/0；同步根 AGENTS 托管块、技能计数与技能、MANIFEST、双语 README/RTD 版本与文档索引；407 passed；准备 stab12
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## form-check-push-tag-stab13 - final - 2026-12-29 13:44:14 +0800
- 主任务: form 复验与 push-tag checkpoint
- 日志文件: logs/v2026122913-2.txt
- 文件大小: 3099 bytes
- 触发原因: 任务完成
- 关键内容: form-audit 0/0/0；agents-sync/snapshot/data/large/diff 全通过；归档日志并创建 stab13
- 验证: path, size, required sections, conflict markers
- 批次状态: complete
## form-v2-scope-coverage-push-tag - final - 2026-12-29 14:16:04 +0800
- 主任务: 新版 form：12 维作用域覆盖审计与 follow 标签规则
- 日志文件: logs/v2026122914.txt
- 文件大小: 8137 bytes
- 触发原因: 任务完成
- 关键内容: 完成 12 维覆盖审计与证据留档；补齐根规则/技能/任务报告；407/95 基线；创建 follow stab13 的 stab14，历史 5 标签缺 follow 受硬闸门未改写
- 验证: path, size, required sections, conflict markers
- 批次状态: complete

## gluon-tmd-derivation-expand-push-tag - final - 2026-12-30 18:26:42 +0800
- 主任务: 梯度流核子胶子 TMD-PDF 推导链修订与 push~tag 交付
- 日志文件: logs/v2026123018.txt
- 文件大小: 5245 bytes
- 触发原因: 任务完成
- 关键内容: 完成编号参考文献、推导深化、8 个思维导图、7 个算法块、约 201 行变量定义与公式/Mermaid 兼容性修复；提交 3c48526；归档日志后创建 follow stab14 的 stab15
- 验证: form-audit 0/0/0；MathJax 2339 公式 0 错误；Mermaid 8/8；Sphinx 双语 -W 通过；407 passed 基线；日志提交后普通推送 main 与 stab15
- 批次状态: complete
