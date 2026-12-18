---
name: myqcd-env-scnq
description: |
  当在 SC 集群（登录节点 `login10`、专用计算分区 `Agent1`）上准备、运行或验证 MyQCD，
  配置 base Python/SymPy/pytest 环境与 Slurm 作业，或用 mamba 安装 Lean 4 与
  mathlib v4.33.0 形式化项目时使用；覆盖实测版本、命令、配置经验、踩坑清单与验收判据。
metadata:
  openclaw:
    emoji: 🖥️
---

# myqcd-env-scnq — SC 集群上的 MyQCD 环境与 Lean/mathlib 形式化

本技能记录 SC 集群（登录节点 `login10`、专用计算分区 `Agent1`）上**已经实测**
的 MyQCD 运行与形式化环境：base Python/SymPy/pytest、`Agent1` Slurm 作业模板、
mamba 安装 Lean 4、mathlib v4.33.0 项目与缓存配置。所有数字均于 2026-12-19 在本机
实测，不是推断；未复现的项明确标 `unverified`。

## 先看这里：硬约束

0. **专用计算分区是 `Agent1`，登录节点只做轻量检查。** `Agent1` 实测 75 节点、
   32 核/节点、126500 MB/节点、无 GRES，`DefaultTime=MaxTime=1-00:00:00`、
   `DefMemPerCPU=3569`。登录节点 `login10` 是共享节点，交互 shell 的 CPU 亲和性
   常被限到 **2 个 CPU**（`os.cpu_count()=64`、`len(os.sched_getaffinity(0))=2`）；
   完整 MyQCD pytest 在登录节点超过 300 s 未完成，在 `Agent1` 上用
   `--cpus-per-task=8` 实测 **377 passed in 792.19 s（13:12）**。所有重测试、
   完整审计和 Lean/mathlib 构建提交 `Agent1` 作业。

1. **base Python 环境开箱可用，但 pytest 需要补装。** `conda activate base` 后：
   Python 3.10.11、SymPy 1.13.1、numpy 2.2.6、scipy 1.15.3、Sphinx 8.1.3、
   build 1.6.1、twine 7.0.0；初始没有 `pytest`。本次用
   `python -m pip install -q pytest` 安装后为 9.2.0。`agent1_job_template.sh`
   的 `test` 模式即依赖 base 中的 pytest。

2. **mamba 已有包缓存有软链物化缺陷，不要直接用默认缓存装新环境。**
   `~/miniforge3/pkgs` 里有 2177 个元数据标记为 `softlink` 的条目被解压成普通
   文件（例如 libuv 的 `libuv.so` 是 967800 字节普通文件而非软链）。此时
   `mamba create` 在链接阶段报
   `filesystem error: cannot copy symlink: Invalid argument [<pkgs>/lib/libuv.so]`
   并回滚；`--always-copy` 也无效。**可行修法**是给 mamba 指定工作区内新的包缓存
   目录，由 mamba 重新下载/解压（新解压软链正确）：

   ```bash
   CONDA_PKGS_DIRS=$PWD/data/conda-pkgs mamba create -y -n lean4 -c conda-forge lean4
   ```

   不要删除或改写 `~/miniforge3/pkgs` 旧缓存，也不要改系统级配置。

3. **Lean 4 由 mamba 安装在独立环境 `lean4`。** 实测包为 conda-forge
   `lean4 4.33.0 h6c1889d_0`（下载约 722 MB，环境 3.4 GB，含 gcc 15.3.0 工具链）：

   ```bash
   export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
   lean --version
   # Lean (version 4.33.0, commit 5da8a13c67369827303c441170d2f4051339df4c, Release)
   lake --version
   # Lake version 5.0.0-src+5da8a13 (Lean version 4.33.0)
   ```

   **必须把 `lean4/bin` 放进 `PATH`**：即使直接用绝对路径调用 `lake`，Lake 构建
   mathlib 的 `Cache` 工具时会再启动 `lean --print-prefix` 查找 sysroot 下的
   `leantar`；若 `PATH` 中没有 `lean`，`lake exe cache get` 会误报
   `leantar not found in Lean sysroot`（实测踩到）。

4. **mathlib 必须与 Lean 版本严格匹配，固定在 tag `v4.33.0`。** mathlib 的
   `lean-toolchain` 在 `v4.33.0` 是 `leanprover/lean4:v4.33.0`，与 conda
   `lean4 4.33.0` 完全一致；上游 `master`（2026-12-19 探测为
   `leanprover/lean4:v4.38.0-rc1`）不兼容，不能写 `rev = "master"`。
   项目固定放在 `data/lean/myqcd_lean`（`data/` 为本库唯一运行数据落点）。
   **已知阻塞**：conda-forge `lean4 4.33.0` 自带的 `leantar` 是 0.1.19，
   不能解压 mathlib v4.33.0 的 LTR3 缓存（`lake exe cache get` 下载后全部报
   `bad .ltar file`），因此 mathlib 预编译缓存与 `lake build` 仍是 `unverified`；
   详见 `references/lean-mathlib.md` §5。

5. **GitHub 访问在网络波动时用 HTTP/1.1，并给 clone/fetch 充足时间。**
   本机到 `github.com:443` 间歇性连接失败，HTTP/2 下 `git fetch --tags --force`
   易挂起；给 git 子进程设置 `http.version=HTTP/1.1` 后
   `git ls-remote`、`git submodule update`、`lake` 拉取依赖成功：

   ```bash
   export GIT_CONFIG_COUNT=1
   export GIT_CONFIG_KEY_0=http.version
   export GIT_CONFIG_VALUE_0=HTTP/1.1
   ```

   GitHub 的 `raw.githubusercontent.com` 与 `reservoir.lean-lang.org` 在本次实测中
   连接被重置；mathlib 缓存服务器 `mathlib4.lean-cache.cloud` 可达。
   `lake new <name> math-lax` 会因 Reservoir 查询失败而不完整，且给出非 release
   toolchain 警告；按 `references/lean-mathlib.md` 手工写项目文件更可靠。

6. **不要在 clone/fetch 中途杀进程；`/public`（parastor）冷读 `.olean` 很慢。**
   首次 `lake update` 超时中断会留下未完成的 `.lake/packages/mathlib` 工作树，
   下一次 checkout 会报“未跟踪文件将被覆盖”。重试时使用新的项目目录（或先完成
   clone/checkout 再继续）。`/public` 是 parastor 并行文件系统，进程缺页可能阻塞
   在 `parastor lock_blkgrp_sync`：同一个 `lean Smoke.lean` 在登录节点实测
   wall 10.66 s（user 0.46 s / sys 0.73 s），在 `Agent1` 作业内 wall 67.73 s
   （user 0.31 s / sys 1.10 s），CPU 时间很小、几乎全耗在文件读取。因此
   `lake update`/`lake exe cache get`/`lake build` 必须给足超时（建议 30 分钟级）
   并优先提交 `Agent1`，不要因几分钟无输出误判死锁。

7. **所有运行数据、mamba 新缓存和 lean/mathlib 项目只写入 `data/`**
   （`data/tmp/`、`data/conda-pkgs/`、`data/lean/`），这些路径被 `data/.gitignore`
   忽略；正式日志仍写 `logs/`（常驻 `log` 技能）。不修改
   `refer/git-rep/PyQCD/` 等只读子模块工作树内容。

8. **MyQCD 入口固定。** 测试 `python -m pytest`；公式审计 `python -m myqcd`、
   `python -m myqcd.operator_audit --root .`、
   `python -m myqcd.pyqcd_theory_audit --root .`；语法检查
   `python -m compileall -q myqcd`；格式审计
   `$HOME/configure/skills/form/scripts/form-audit.sh --root "$PWD" --strict --quiet`
   （该脚本当前对本库 docs 构建文件给出 8 条既有 `DOC_EXTENSION` 警告，
   非本次改动引入）。

## 快速套用（环境已配置好的机器）

```bash
# ① 登录节点：MyQCD 轻量自检（单命令，秒级）
cd $HOME/MyQCD
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate base
python -c "import sys, sympy; print(sys.version.split()[0], sympy.__version__)"
python -m compileall -q myqcd

# ② Agent1：完整 pytest（实测 13:12，30 分钟时限足够）
sbatch --partition=Agent1 --nodes=1 --ntasks=1 --cpus-per-task=8 \
       --time=00:30:00 --chdir=$HOME/MyQCD \
       -o data/tmp/myqcd-test-%j.log \
       skills/myqcd-env-scnq/scripts/agent1_job_template.sh test

# ③ Agent1：三个公式审计入口
sbatch --partition=Agent1 --nodes=1 --ntasks=1 --cpus-per-task=8 \
       --time=00:30:00 --chdir=$HOME/MyQCD \
       -o data/tmp/myqcd-audit-%j.log \
       skills/myqcd-env-scnq/scripts/agent1_job_template.sh audit

# ④ Lean 4 冒烟（登录节点可做，约 10 s wall）
export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
lean --version
cat > data/tmp/Smoke.lean <<'EOF'
theorem one_plus_one : (1 : Nat) + 1 = 2 := by decide
#check one_plus_one
EOF
lean data/tmp/Smoke.lean

# ⑤ mathlib 项目构建（实测结果见 references/lean-mathlib.md）
cd $HOME/MyQCD/data/lean/myqcd_lean
lake build
```

## 从零重建

### 1. base Python + pytest

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate base
python -m pip install -q pytest
python -m pytest --version
```

### 2. 用 mamba 建 Lean 4 环境

```bash
export CONDA_PKGS_DIRS=$HOME/MyQCD/data/conda-pkgs
mamba create -y -n lean4 -c conda-forge lean4
$HOME/miniforge3/envs/lean4/bin/lean --version
$HOME/miniforge3/envs/lean4/bin/lake --version
```

不要用默认 `~/miniforge3/pkgs`（软链物化缺陷见硬约束 2）。如果必须复用旧缓存，
只能从旧缓存复制真文件/补齐软链并自担一致性风险；本技能推荐上面的隔离
`CONDA_PKGS_DIRS`。

### 3. 配置 mathlib v4.33.0 项目

完整步骤、最小 `lakefile.toml`/`lean-toolchain` 与 `lake-manifest.json` 修复经验见
[`references/lean-mathlib.md`](references/lean-mathlib.md)。核心要求：

```bash
cd $HOME/MyQCD/data/lean/myqcd_lean
export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
export GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=http.version
export GIT_CONFIG_VALUE_0=HTTP/1.1
lake update
lake exe cache get
lake build
```

`lakefile.toml` 中 mathlib 依赖必须写 `rev = "v4.33.0"`，`lean-toolchain` 写
`leanprover/lean4:v4.33.0`。首次拉取依赖较大，建议在 `Agent1` 上运行或给足超时。

## 实测基线（用来判断“是否复现成功”）

| 项 | 值 | 来源 |
|---|---|---|
| 登录节点 | `login10`，Hygon C86 7185 32-core（64 线程），251 GiB RAM | `hostname` / `lscpu` / `free -g` |
| 登录 shell 亲和性 | 64 个逻辑 CPU 中仅 2 个可用 | `os.sched_getaffinity(0)` |
| DCU | 登录节点不可见（`No DRM devices available`） | `rocm-smi -i` |
| `Agent1` 分区 | 75 节点 × 32 核 × 126500 MB，无 GRES，时限 1 天 | `sinfo -p Agent1` / `scontrol show partition Agent1` |
| `Agent1` 分配 | `--cpus-per-task=8` → `billing=8,cpu=8,mem=28552M,node=1` | `sacct -j 131889477 --format=AllocTRES` |
| base Python | 3.10.11，SymPy 1.13.1，pytest 9.2.0（本次 pip 补装） | `python -c` / `python -m pytest --version` |
| mamba / conda | mamba 2.9.0 / conda 26.7.1，仅 `conda-forge` 频道 | `mamba --version` / `conda config --show channels` |
| Lean 4 | `lean4 4.33.0 h6c1889d_0`，Lean commit `5da8a13c...`，Lake `5.0.0-src+5da8a13` | `lean --version` / `lake --version` |
| mathlib | tag `v4.33.0`，commit `db584cd6d46c92f209a44c0f1c829460d327499d` | `lean-toolchain` / git |
| `Agent1` 完整 pytest | **377 passed, 1 warning in 792.19 s**，作业 131889477 `COMPLETED` 退出码 0 | 本轮作业日志 |
| 登录节点 `python -m pytest` | >300 s 未完成（2 CPU 亲和性），不作为全量结果 | 本轮实测 |
| Lean 冒烟 | `lean Smoke.lean` 登录节点 wall 10.66 s（user 0.46 s / sys 0.73 s），输出 `one_plus_one : 1 + 1 = 2` | 本轮实测 |
| mathlib `lake exe cache get` / `lake build` | `cache get` 下载 8690 个 `.ltar`（约 171 MB）后解压失败（`leantar 0.1.19` 报 `bad .ltar file`）；`lake build` 未验证 | 本轮实测 / 见 `references/lean-mathlib.md` §5 |

## 误判清单（本轮实测踩到）

| 症状 | 真实原因 | 正确做法 |
|---|---|---|
| `python -m pytest` 报 `No module named pytest` | base 初始未装 pytest | `python -m pip install -q pytest` |
| `mamba create ... lean4` 报 `cannot copy symlink: Invalid argument` | 旧 `~/miniforge3/pkgs` 缓存的软链被物化为普通文件 | 设 `CONDA_PKGS_DIRS=$PWD/data/conda-pkgs` 重新解压；`--always-copy` 无效 |
| `git clone`/`git fetch` 报 `Failed to connect to github.com:443 after 703x ms` 或挂起 | GitHub 网络波动 / HTTP/2 问题 | 设 `http.version=HTTP/1.1` 并重试；不要中途杀进程 |
| `lake new ... math-lax` 报 `Reservoir lookup failed` / curl 35 | `reservoir.lean-lang.org` 连接被重置 | 手工创建项目文件并把 mathlib 依赖固定为 tag `v4.33.0` |
| `lake new` 警告 non-release toolchain | 生成的 `lean-toolchain` 缺少 `v` 前缀或不是 mathlib 发布版本 | 固定写 `leanprover/lean4:v4.33.0`，与 mathlib `v4.33.0` 一致 |
| `lake update` 后网络卡住或重复 fetch 很多 tag | HTTP/2 下 `git fetch --tags` 挂起或依赖较大 | 导出 `GIT_CONFIG_COUNT/KEY_0/VALUE_0=http.version=HTTP/1.1`，给足超时；在 `Agent1` 运行 |
| `lake update` 中断后重试报“未跟踪文件将被覆盖” | 克隆/checkout 被中断留下不完整工作树 | 新建项目目录重做；不要在 clone/checkout 中途杀进程 |
| `lake build` 看似卡住几分钟无输出 | `/public` 上读取 `.olean` 很慢（登录节点 2 CPU 亲和性） | 给足超时 / 提交 `Agent1`；可先用 `lean --version` 与最小项目验证 Lake 正常 |
| `lake exe cache get` 报 `leantar not found in Lean sysroot` | 用绝对路径调 `lake` 但未把 `lean4/bin` 放进 `PATH`，子进程 `lean --print-prefix` 失败 | `export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"` 后重跑 |
| `lake exe cache get` 下载成功但全部 `bad .ltar file` | conda-forge `lean4 4.33.0` 自带 `leantar 0.1.19` 不支持 mathlib v4.33.0 缓存的 LTR3 新编码 | 需更新版 `leantar`（官方 toolchain 或更高版本）；本环境未获执行授权，标 `unverified`，不得宣称 `lake build` 通过 |
| 登录节点跑全量 pytest 超时 | 共享节点 + 2 CPU 亲和性 + 测试含论文清单扫描 | 用 `Agent1` 作业 `--cpus-per-task=8 --time=00:30:00`（实测 13:12） |
| `kshdtest01` 的 DCU 作业被拒/无卡 | MyQCD 专用计算分区是 `Agent1`，不是 DCU 分区 | 默认只用 `--partition=Agent1`；需要 DCU 时另行确认资源 |

## 交接

- MyQCD 公式/来源口径：`python -m myqcd`、`myqcd.operator_audit`、
  `myqcd.pyqcd_theory_audit` 与 `myqcd/testing/`。
- 目录/命名/日志/Git 格式：`skills/form/SKILL.md`。
- PyPI / Read the Docs / 双远端发布：`skills/myqcd-release/SKILL.md`。
- 正式阶段与完成日志：常驻 `log` 技能（写 `logs/v<timestamp>.txt` 并登记
  `logs/AGENTS.md`）。
- 外部参考环境技能只作为格式与经验来源；本技能的事实全部来自本库本轮实测。
