# 工具链、安装与项目构建

本文件整理 Lean 4 的安装、Lake 项目结构、版本配对、缓存与网络排障，以及本库 SC
集群的实测环境事实。在线安装指南：
<https://docs.lean-lang.org/lean4/doc/quickstart.html>；在线实验：
<https://live.lean-lang.org/>。本库实测事实来自 `skills/myqcd-env-scnq/SKILL.md` 与
`skills/myqcd-env-scnq/references/lean-mathlib.md`（2026-12-19），当前环境检查见 §7。

## 1. 安装路线

### 1.1 推荐：VS Code + Lean 4 扩展

官方推荐流程（2026-12-25 抓取 quickstart）：

1. 安装 VS Code（<https://code.visualstudio.com/>）；
2. 安装官方 Lean 4 扩展（Marketplace 或 `vscode:extension/leanprover.lean4`）；
3. 在 VS Code 中打开扩展 Setup Guide（`Documentation > Docs: Show Setup Guide…`）
   按引导完成 elan/工具链设置。

编辑器功能：语法高亮、补全、Infoview（目标与假设）、错误诊断、符号输入、跳转到定义。

### 1.2 命令行：elan 工具链管理器

- Lean 项目通过 `lean-toolchain` 文件指定工具链，例如：

  ```text
  leanprover/lean4:v4.33.0
  ```

- 官方 manual installation 页面（<https://docs.lean-lang.org/lean4/install/manual>）给出
  elan 安装步骤；安装后 `lean --version`、`lake --version` 可用。
- 也可用在线编辑器 <https://live.lean-lang.org/> 做一次性试验，不需要本地安装。
- 不要同时混用 conda 包、官方 tarball 与 elan 的多套 `lean`/`lake`；先确认
  `command -v lean`、`lean --version`、`command -v lake` 指向同一工具链。

### 1.3 SC 集群：mamba 环境

本库 SC 集群（登录节点 `login10`，计算分区 `Agent1`）的实测流程（详见
`skills/myqcd-env-scnq`，不要改系统级配置）：

```bash
export CONDA_PKGS_DIRS=$HOME/MyQCD/data/conda-pkgs
mamba create -y -n lean4 -c conda-forge lean4
export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
lean --version       # 实测 Lean 4.33.0
lake --version       # 实测 Lake 5.0.0-src+5da8a13
```

- 不要直接用默认 `~/miniforge3/pkgs` 缓存（软链物化缺陷会报
  `cannot copy symlink: Invalid argument`）；用隔离的 `CONDA_PKGS_DIRS`。
- 任何调用 `lake` 的 shell 都必须把 `lean4/bin` 放进 `PATH`，否则
  `lake exe cache get` 可能报 `leantar not found in Lean sysroot`。
- 重构建/完整测试提交 `Agent1` 作业；登录节点共享且 CPU 亲和性常只有 2 核。

## 2. 项目最小结构

```text
myproj/
├── lean-toolchain            # leanprover/lean4:v4.33.0
├── lakefile.toml             # 项目名、依赖 mathlib rev、lean_lib
├── lake-manifest.json        # 依赖锁文件（lake update 生成/维护）
├── MyProj.lean               # 根模块
├── MyProj/Basic.lean
└── .lake/                    # 构建产物与依赖源码（勿手改）
```

最小 `lakefile.toml`（与 SC 集群实测一致）：

```toml
name = "myqcd_lean"
version = "0.1.0"
defaultTargets = ["MyQcdLean"]

[leanOptions]
pp.unicode.fun = true

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "v4.33.0"

[[lean_lib]]
name = "MyQcdLean"
```

`lean-toolchain`：

```text
leanprover/lean4:v4.33.0
```

注意 `v` 前缀：缺 `v` 可能被警告为非 release toolchain。`lake new <name> math`
在正常网络下可生成模板；本机 SC 实测 `lake new ... math-lax` 因 Reservoir 网络失败，
故手工写项目文件更可靠。**toolchain 与 mathlib tag 必须严格匹配。**

## 3. Lake 常用命令与流程

```bash
# 在项目根目录
lake update                     # 解析/拉取依赖，写 lake-manifest.json
MATHLIB_NO_CACHE_ON_UPDATE=1 lake update   # 只更新依赖，不在 update 阶段拉缓存
lake exe cache get              # 下载 mathlib 预编译 .olean 缓存（推荐先做）
lake build                      # 构建项目
lake env lean MyProj/Basic.lean # 用当前包/依赖环境检查单个文件
lake clean                      # 清理构建产物（谨慎，确认无未保存产物）
```

- `lake exe cache get` 首次会编译 `Cache` 工具并下载缓存；需要网络可达
  `mathlib4.lean-cache.cloud`。
- 缓存解压位置通常在 `~/.cache/mathlib/`（由 mathlib 缓存工具管理）；磁盘与时间预算
  要留足。
- 只检查语法/类型而不构建整个项目时，用 `lake env lean <file>`；但它仍需要依赖
  `.olean` 已存在（缓存或已构建）。
- 大型依赖拉取/构建耗时以十分钟计；建议在 `Agent1` 或给足超时，不要因几分钟无输出
  误判死锁。

## 4. 版本配对与升级

| 项 | 本库实测值 | 来源 |
|---|---|---|
| Lean | 4.33.0（commit `5da8a13c...`） | SC 集群 mamba 包 `lean4 4.33.0` |
| Lake | `5.0.0-src+5da8a13` | `lake --version` |
| mathlib | tag `v4.33.0`，commit `db584cd6d46c92f209a44c0f1c829460d327499d` | 仓库 lean-toolchain / git |
| mathlib master（当时探测） | 要求 `leanprover/lean4:v4.38.0-rc1`，与 4.33.0 不兼容 | 2026-12-19 探测 |
| Language Reference 在线版 | 2026-12-25 抓取时覆盖 4.38.0-rc2 | 官方文档标题 |

升级流程：确定目标 Lean 版本 → 找到对应 mathlib tag（通常是同名 release tag）→ 更新
`lean-toolchain` 与 `lakefile.toml` 的 `rev` → 新目录或清理旧 `.lake` 依赖后
`lake update` → `lake exe cache get` → `lake build` → 检查示例与 API 变化。不要只改
`lean-toolchain` 而保留旧 mathlib。

## 5. 网络、缓存与故障排查

| 症状 | 原因/处理 |
|---|---|
| `failed to connect to github.com` / `git fetch --tags` 挂起 | GitHub 网络波动或 HTTP/2 问题；导出 `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1`、`GIT_TERMINAL_PROMPT=0` 后重试 |
| `Reservoir lookup failed` / curl 35（`lake new ... math-lax`） | `reservoir.lean-lang.org` 不可达；手工创建 `lean-toolchain`、`lakefile.toml` 与源文件，固定 mathlib tag |
| `lake update` 中断后报“未跟踪文件将被覆盖” | 克隆/checkout 不完整；新建项目目录重做，不要中途 kill 进程 |
| `leantar not found in Lean sysroot` | `lean` 不在 `PATH`；把工具链 `bin` 目录放进 `PATH` 后重试 |
| `lake exe cache get` 下载后全部 `bad .ltar file` | `leantar` 过旧，不支持 mathlib 新 LTR3 缓存编码（SC conda 实测 `leantar 0.1.19` 失败；官方 4.33.0 发布包 `leantar 0.1.20` 在 `data/tmp` 临时项目实测解压 8690 个缓存文件成功，2026-12-25）；需匹配版本工具链的 newer `leantar`，未验证前标 `unverified`，不得宣称 `lake build` 通过 |
| 构建看似卡住、CPU 时间很小 | `/public`（parastor）冷读大 `.olean` 很慢；给足超时或提交 `Agent1`，检查 `/proc/<pid>/task/*/stack` 是否等文件系统 |
| `lake build` 报某引理不存在 | 版本/导入问题：核对 mathlib tag、`import` 模块，必要时 `#check` 或 Loogle |
| 内存/磁盘不足 | 缓存与 `data/` 项目体积大；清理未使用项目目录或更换 `data/tmp` 位置前先确认 |
| 多个 Lean 版本冲突 | `lean --version` 与 `lean-toolchain` 不一致；检查 `PATH` 顺序与 elan/conda 冲突 |

## 6. 编辑器与日常开发

- VS Code + Lean 4 扩展：看 Infoview 的 goal state；错误悬停显示期望/实际类型；
  保存自动检查；卡住时执行 `Lean: Restart File`/重载窗口。
- 常用符号输入（反斜杠补全，以扩展为准）：`\forall` → ∀，`\exists` → ∃，
  `\to` → →，`\lambda` → λ，`\le` → ≤，`\ge` → ≥，`\sum` → ∑，`\prod` → ∏，
  `\int` → ∫，`\R` → ℝ，`\C` → ℂ，`\N` → ℕ，`\Z` → ℤ，`\Q` → ℚ。
- 文件头建议：`import Mathlib`（实验）或按需 `import Mathlib.Tactic` / 具体模块；
  不使用 mathlib 的核心示例只依赖默认 prelude。
- 调试输出：`#check`、`#eval`、`#print`、`#print axioms`、`set_option pp.all true`；
  `#guard_msgs` 可用于测试期望错误信息（语法以本机版本为准）。
- 项目内的非正式实验文件可放 `data/tmp/`；不要留下未验证的临时 `.lean` 在技能目录。

## 7. 本机与 SC 集群实测记录

### 7.1 SC 集群（2026-12-19 实测，来自 `myqcd-env-scnq`）

- 登录节点 `login10`：Hygon C86 7185 32-core（64 线程），251 GiB RAM；交互 shell
  亲和性常被限到 2 个逻辑 CPU。
- `Agent1` 分区：75 节点 × 32 核 × 126500 MB，无 GRES，时限 1 天；
  `--cpus-per-task=8` 对完整 pytest 实测 `377 passed in 792.19 s`。
- Lean 4 冒烟：`lean Smoke.lean` 登录节点 wall 10.66 s，输出
  `one_plus_one : 1 + 1 = 2`。
- mathlib 项目位于 `data/lean/myqcd_lean`，`lake update` 已按 manifest 固定依赖
  commit；`lake exe cache get` 因 `leantar 0.1.19` 对 LTR3 缓存报
  `bad .ltar file` 失败（exit=1）；`lake build` 与 `lake env lean` 当时**未验证**。
- 官方 Lean 4.33.0 tarball 的 `leantar` 曾抽出到
  `data/lean/official_extract/lean-4.33.0-linux/bin/leantar`，当时未获执行授权未验证。

### 7.2 当前 WSL 开发环境（`comp`，2026-12-25 检查；2026-12-28 更新）

- 初始状态（2026-12-25）：`command -v lean lake elan` 无输出；`data/lean/` 不存在。
- 2026-12-28 已按用户授权用 mamba 安装到系统用户环境：在
  `mamba create -y -n lean4 -c conda-forge lean4` 创建的
  `/home/zhangxin/miniforge3/envs/lean4` 中安装 Lean 4.33.0（commit
  `5da8a13c...`）、Lake `5.0.0-src+5da8a13`、`leantar 0.1.19`；并在
  `/home/zhangxin/.local/bin` 建立 `lean`/`lake`/`leantar` 符号链接（该目录已在
  `PATH` 中）。`lean --version` 与 `lake --version` 已通过；核心示例
  `01_core_basics.lean` 用系统 `lean` 编译 exit=0。
- 先前文档验证在 `data/tmp/lean-docs-check` 下载官方 Lean 4.33.0 release tarball
  （commit `d8b18978...`，`leantar 0.1.20`）并拉取 mathlib `v4.33.0`（commit
  `db584cd6...`）；`lake update` 触发缓存下载并解压 8690 个 `.ltar` 成功，5 个
  Mathlib 示例 + 2 个核心示例全部 `exit=0`。在该项目内使用系统 mamba `lake env lean`
  运行 `08_wilson_loop_gauge_invariance.lean`（2026-12-28）亦 exit=0。
- 注意：系统 conda 工具的 `leantar 0.1.19` 尚未用于重新下载 mathlib 缓存；SC 集群
  mathlib 缓存/构建状态仍以 `skills/myqcd-env-scnq` 记录为准（当时 `unverified`）。
- 若在本机下载官方工具链做临时校验，仍应放在 `data/tmp/` 并记录验证结果；
  这类校验不等于 SC 集群 mathlib 项目已构建成功。

## 8. 测试、精度与验收建议

- 最小验收：
  ```bash
  lean --version
  lake build
  grep -RIn --include='*.lean' -E '\b(sorry|admit)\b' MyProj || true
  ```
  对关键定理追加 `#print axioms theorem_name`。
- 形式化项目建议把“项目构建成功、无 `sorry`、核心定理公理审计、示例可运行”写入
  README 或 CI；不要在 CI 中默认依赖网络下载 mathlib，缓存或预构建镜像更稳定。
- 模块系统（`module`/`public import`/`@[expose]`）用于大型项目优化，语法与可见性
  规则见 `language.md` §9；启用前核对工具链版本与 Mathlib 当前是否支持。
- 数据与安全：Lean 项目、缓存、下载包放 `data/`（被 Git 忽略）；不修改系统级配置，
  不删除旧 mamba 缓存，不把凭据或私有 URL 写入项目文件。
