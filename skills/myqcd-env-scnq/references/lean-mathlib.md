# mamba 配置 Lean 4 与 mathlib v4.33.0（SC 集群实测，2026-12-19）

本文件记录用环境里的 mamba 安装 Lean 4、再用 Lake 配置 mathlib v4.33.0 的完整
步骤、实测结果与踩坑。对应项目位于 `data/lean/myqcd_lean`（`data/` 被 Git 忽略）。

## 1. 版本配对：为什么必须用 mathlib v4.33.0

- mamba/conda-forge 当前提供 `lean4 4.33.0`（及 4.32.2）；安装后
  `lean --version` 为 `Lean (version 4.33.0, commit 5da8a13c67369827303c441170d2f4051339df4c, Release)`，
  `lake --version` 为 `Lake version 5.0.0-src+5da8a13 (Lean version 4.33.0)`。
- mathlib4 在 2026-12-19 的 `master` 的 `lean-toolchain` 为
  `leanprover/lean4:v4.38.0-rc1`，不匹配 conda-forge 的 4.33.0；
- mathlib4 tag `v4.33.0`（commit `db584cd6d46c92f209a44c0f1c829460d327499d`）的
  `lean-toolchain` 为 `leanprover/lean4:v4.33.0`，与 conda 环境完全匹配。

因此 `lakefile.toml` 固定 `rev = "v4.33.0"`，`lean-toolchain` 写
`leanprover/lean4:v4.33.0`（注意 `v` 前缀；`lake new ... math-lax` 生成的
`leanprover/lean4:4.33.0` 会被警告为 non-release toolchain）。

## 2. mamba 安装 Lean 4 环境

```bash
export CONDA_PKGS_DIRS=$HOME/MyQCD/data/conda-pkgs
mamba create -y -n lean4 -c conda-forge lean4
```

- 原因：默认 `~/miniforge3/pkgs` 中 2177 个 `softlink` 元数据条目被解压成普通
  文件，libmamba 链接时报 `filesystem error: cannot copy symlink: Invalid argument`；
  `--always-copy` 也不能绕过。指定新的 `CONDA_PKGS_DIRS` 后 mamba 重新解压并正确
  创建软链（实测成功）。
- 下载约 722 MB，环境 `$HOME/miniforge3/envs/lean4` 占 3.4 GB，含
  `gcc_impl_linux-64 15.3.0`（`cc`/`gcc`）、`cadical`、`gmp`、`libuv`、`lean`、
  `lake`、`leantar` 等。
- **任何调用 `lake` 的 shell 都先导出 PATH**：

  ```bash
  export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
  ```

  只用绝对路径调用 `lake` 而不改 PATH 时，`lake exe cache get` 构建
  `Cache.Hashing` 会因 `lean --print-prefix` 找不到 `lean` 而报
  `leantar not found in Lean sysroot. This toolchain may predate nightly-2026-03-09.`
  （`leantar` 实际就在 `lean4/bin/leantar`，实测 0.1.19）。

## 3. 手工创建 mathlib 项目（比 `lake new math-lax` 可靠）

`lake new <name> math-lax` 会查询 Reservoir 并在本机报
`error: external command 'curl' exited with code 35` / `Reservoir lookup failed`，
且生成的 `lakefile.toml` 默认 `rev = "master"`。本机实测可用的是手工写最小项目：

```text
data/lean/myqcd_lean/
├── lean-toolchain          # leanprover/lean4:v4.33.0
├── lakefile.toml
├── MyQcdLean.lean          # import MyQcdLean.Basic
└── MyQcdLean/Basic.lean    # import Mathlib.Tactic; theorem ... := by norm_num
```

`lakefile.toml`：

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

`MyQcdLean/Basic.lean`（冒烟定理）：

```lean
import Mathlib.Tactic

theorem myqcd_lean_smoke : (1 : ℚ) + 1 = 2 := by
  norm_num
```

## 4. 网络环境变量与拉取依赖

GitHub 在本机 HTTP/2 下间歇连接失败或 `git fetch --tags` 挂起；设置：

```bash
export GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=http.version
export GIT_CONFIG_VALUE_0=HTTP/1.1
```

github.com 的 `raw.githubusercontent.com`、`reservoir.lean-lang.org` 本次连接被
重置；`mathlib4.lean-cache.cloud`（mathlib 缓存服务器）可达。

mathlib v4.33.0 的 `lake-manifest.json` 固定了 8 个依赖的 commit：

| 包 | commit |
|---|---|
| `plausible` | `b7eb3304aeae834b12dda98993a37f6a41f6f0bb` |
| `LeanSearchClient` | `5f4d51b81cbd3f6b32b156bfad9056621a040404` |
| `importGraph` | `16f02aa7642864af59f1ff0e384a015994db9118` |
| `proofwidgets` | `4be2e3d5087eeb272cf5a8853b8f9dd025ef5957` |
| `aesop` | `3448c0bcc5ce01b2d1546e483ec3620e32df3d0e` |
| `Qq` | `92c15be17b7caf78c2ad767ec40f89052d908d81` |
| `batteries` | `4488d40d070b9700d4d5a6aa342f0d40c31b2a2d` |
| `Cli` | `6130a47896ce867c6a4a55373441e59e565bad0f` |

正常入口：

```bash
cd $HOME/MyQCD/data/lean/myqcd_lean
export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
export GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
lake update                       # 会克隆 mathlib 及上述依赖
MATHLIB_NO_CACHE_ON_UPDATE=1 lake update   # 如只想更新依赖，不进 post_update 拉缓存
lake exe cache get                # 拉取预编译 .olean 缓存
lake build                        # 构建 MyQcdLean
```

**中断恢复/卡住时的确定性修复**（本轮实际采用并验证了依赖 commit 与缓存结果）：

1. 不要在 `lake update` 的 clone/checkout 中途杀进程；否则 `.lake/packages/mathlib`
   会留下未跟踪文件，下一次 checkout 报“未跟踪的文件将会因为检出操作而被覆盖”。
2. 若 `lake update` 卡在 GitHub fetch，先检查 `.lake/packages/` 下已有目录的 HEAD
   是否等于上表（mathlib 为 `db584cd6d46c92f209a44c0f1c829460d327499d`）；缺失的包
   可按如下方式单包固定 commit 拉取：

   ```bash
   git init .lake/packages/<name>
   git -C .lake/packages/<name> remote add origin <url>
   git -C .lake/packages/<name> fetch --depth 1 origin <rev>
   git -C .lake/packages/<name> checkout --detach FETCH_HEAD
   ```

3. 按 mathlib 的 `lake-manifest.json` 复制 8 个依赖条目，再在 `packages` 首位加入
   mathlib 条目（`url=https://github.com/leanprover-community/mathlib4`、
   `scope=leanprover-community`、`name=mathlib`、`rev=db584cd6...`、
   `inputRev=v4.33.0`、`configFile=lakefile.lean`），顶部加项目名
   `"name": "myqcd_lean"`、`"packagesDir": ".lake/packages"`、
   `"lakeDir": ".lake"`、`"fixedToolchain": false`，存为项目根
   `lake-manifest.json`。
4. 直接执行 `lake exe cache get`（它先编译 `Cache` 工具再下载缓存）。在登录节点
   上 `/public` 是 parastor 并行文件系统，冷读大量 `.olean` 的缺页可能很慢
   （`/proc/<pid>/task/*/stack` 会看到 `parastor lock_blkgrp_sync`）；给足超时或
   提交 `Agent1` 作业，不要误判为死锁而中途杀掉。

## 5. 验收与实测结果

```bash
export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
cd $HOME/MyQCD/data/lean/myqcd_lean
lake build
lake env lean MyQcdLean/Basic.lean
```

- Lean 4 编译器冒烟：`lean Smoke.lean` 输出 `one_plus_one : 1 + 1 = 2`，
  登录节点 wall 10.66 s（user 0.46 s、sys 0.73 s）；`Agent1` 作业内 wall 67.73 s
  （user 0.31 s、sys 1.10 s；受 parastor 缺页影响）。
- `lake update` / 依赖拉取：mathlib v4.33.0 与 8 个依赖已按各自 manifest commit
  检出在 `.lake/packages/`，项目根 `lake-manifest.json` 已按 mathlib manifest 生成；
  GitHub 间歇断连和 parastor 冷读使一次 `lake update` 耗时很长，依赖已通过显式
  单包 fetch + 生成 manifest 固定。
- `lake exe cache get`：**失败（exit=1）**。已下载 8690 个 `.ltar`（约 171 MB 到
  `~/.cache/mathlib/`），但 `leantar` 解压 0/8690 全部报 `bad .ltar file`。
  根因：conda-forge `lean4 4.33.0` 自带的 `leantar` 为 **0.1.19**，而 mathlib
  v4.33.0 的 LTR3 缓存使用了新的 `OUTPUT_HASH_*` 编码（0.1.19 源码只识别旧编码）；
  需要更新版本的 `leantar` 才能解压。官方 Lean 4.33.0 toolchain tarball 已下载并
  抽出其 `leantar` 到 `data/lean/official_extract/lean-4.33.0-linux/bin/leantar`
  （2,692,960 bytes），但**未获执行授权，本机未验证其版本与解压**。
- `lake build`（导入 `Mathlib.Tactic` 的 `MyQcdLean`）：**未验证**——没有解压出
  mathlib 预编译 `.olean` 缓存；不得把 `lake build`/`lake env lean` 宣称为通过。

## 6. 回滚与边界

- 不删除、不改写 `~/miniforge3/pkgs` 旧缓存；新缓存 `data/conda-pkgs` 与项目
  `data/lean/` 全在 Git 忽略区，删除/重建只影响本地运行数据，不影响已跟踪文件。
- 需要回滚 Lean 环境时可 `mamba env remove -n lean4`（会删除环境，属破坏性操作，
  需按运行时规则确认）；本技能默认只读查询，不执行删除。
- Lean/mathlib 的事实仅代表本机实测的 4.33.0/v4.33.0 组合；换 Lean 版本必须重新
  对齐 mathlib tag 与缓存。
