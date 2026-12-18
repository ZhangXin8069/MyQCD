# MyQCD 环境指纹（2026-12-19 实测）

本文件只记录**与 MyQCD 运行、测试和 Lean/mathlib 形式化相关**的实测事实；
所有命令均在登录节点 `login10` 或 `Agent1` 作业内采集。

## 1. 节点与 Slurm 分区

| 项 | 值 | 采集命令 |
|---|---|---|
| 登录节点 | `login10`，Hygon C86 7185 32-core（64 线程） | `hostname`、`lscpu` |
| 会话 CPU 亲和性 | `os.cpu_count()=64`，但交互 shell 常被限到 **2 个 CPU** | `python -c "import os; print(os.cpu_count(), len(os.sched_getaffinity(0)))"` |
| 内存 | 251 GiB | `free -g` |
| 操作系统 | CentOS Linux 7.6.1810（glibc 2.17） | `cat /etc/redhat-release` |
| 共享文件系统 | `/public` 挂载为 parastor 并行文件系统；冷读 `.olean` 大量缺页会阻塞在 `parastor lock_blkgrp_sync` | `/proc/<pid>/task/*/stack` |
| DCU | 登录节点不可见（`No DRM devices available`） | `rocm-smi -i` |
| `kshctest` | 398 节点，32 核/节点，126500 MB/节点 | `sinfo -p kshctest` |
| `kshdtest01` | 199 节点，32 核/节点，126500 MB/节点，`dcu:Hygon:4` | `sinfo -p kshdtest01` |
| **`Agent1`（MyQCD 专用计算分区）** | **75 节点，32 核/节点，126500 MB/节点，无 GRES** | `sinfo -p Agent1 -o "%P %N %c %m %D %G"` |
| `Agent1` 限制 | `DefaultTime=1-00:00:00`、`MaxTime=1-00:00:00`、`DefMemPerCPU=3569`、`MaxNodes=UNLIMITED`、`TotalCPUs=2400` | `scontrol show partition Agent1` |
| `Agent1` 实测分配 | `--cpus-per-task=8` 得到 `AllocTRES billing=8,cpu=8,mem=28552M,node=1` | `sacct -j <jobid> --format=AllocTRES` |

要点：`Agent1` 按 `DefMemPerCPU=3569` 以 CPU 数配内存，必须显式写
`--cpus-per-task`；该分区没有 DCU，不需要 `--gres`。登录节点共享且常被限到 2 CPU，
完整 MyQCD 测试在登录节点超过 300 s 未完成，应提交 `Agent1` 作业。

## 2. base Python 环境

`CONDA_PREFIX=/public/home/scnq0utpop/miniforge3`，`conda activate base` 后：

| 项 | 值 | 采集命令 |
|---|---|---|
| Python | 3.10.11（conda-forge，2023-05-10） | `python --version` |
| SymPy | 1.13.1 | `python -c "import sympy; print(sympy.__version__)"` |
| numpy / scipy | 2.2.6 / 1.15.3 | `python -m pip list` |
| Sphinx / build / twine | 8.1.3 / 1.6.1 / 7.0.0 | `python -m pip list` |
| pytest | **初始缺失**；本次 `python -m pip install -q pytest` 后为 9.2.0 | `python -m pytest --version` |
| git | 2.30.2 | `git --version` |
| mamba / conda | mamba 2.9.0 / conda 26.7.1，channels 仅 `conda-forge` | `mamba --version`、`conda config --show channels` |

MyQCD 依赖只有 `sympy>=1.12`（`pyproject.toml`），因此 base 可直接运行审计入口；
测试需要另装 `pytest`（窗口里用的是 pip，未使用 mamba 改 base）。

## 3. mamba 与包缓存坑

- mamba 可执行文件：`/public/home/scnq0utpop/miniforge3/bin/mamba`。
- **已有包缓存里的软链被物化成普通文件**：扫描 `~/miniforge3/pkgs/**/info/paths.json`
  发现 2177 个 `softlink` 条目在磁盘上是普通文件（例如
  `libuv-1.52.1-h280c20c_1/lib/libuv.so` 实际是 967800 字节普通文件，而元数据要求
  `libuv.so -> libuv.so.1.0.0`）。此时 `mamba create/install` 链接阶段报：

  ```text
  error libmamba Unexpected error while linking package 'libuv':
  filesystem error: cannot copy symlink: Invalid argument [<pkgs>/lib/libuv.so] [<env>/lib/libuv.so]
  ```

  `--always-copy` 仍失败。**可行修法**：不改旧缓存，改用新的包缓存目录让 mamba 重新
  解压（实测新解压会正确保留软链）：

  ```bash
  CONDA_PKGS_DIRS=$PWD/data/conda-pkgs mamba create -y -n lean4 -c conda-forge lean4
  ```

  新缓存位于工作区 `data/`（被 `.gitignore` 排除）。不要删除或改写旧包缓存。

## 4. mamba 安装的 Lean 4 环境

- 环境名：`lean4`（`$HOME/miniforge3/envs/lean4`，3.4 GB）。
- 包：conda-forge `lean4 4.33.0 h6c1889d_0`（下载总量约 722 MB；依赖含
  `libuv`、`gmp`、`cadical`、`gcc_impl_linux-64 15.3.0` 等）。
- 实测版本：

  ```text
  Lean (version 4.33.0, commit 5da8a13c67369827303c441170d2f4051339df4c, Release)
  Lake version 5.0.0-src+5da8a13 (Lean version 4.33.0)
  ```

- 编译器冒烟（`lean` 直接执行）：

  ```lean
  theorem one_plus_one : (1 : Nat) + 1 = 2 := by decide
  #check one_plus_one
  ```

  输出 `one_plus_one : 1 + 1 = 2`，退出码 0。耗时受 parastor 冷读影响很大：
  登录节点实测 `wall=10.66 s`（`user=0.46 s, sys=0.73 s`）；同文件在 `Agent1`
  作业内实测 `wall=67.73 s`（`user=0.31 s, sys=1.10 s`），CPU 时间很小，几乎全部
  耗在共享文件系统缺页/读取上。

## 5. mathlib 项目

项目固定在 `data/lean/myqcd_lean`（仓库 `data/` 忽略区内，新增/重建不会入库）。

| 项 | 值 |
|---|---|
| Lean toolchain | `leanprover/lean4:v4.33.0`（与 conda `lean4 4.33.0` 一致） |
| mathlib 固定版本 | tag `v4.33.0`，commit `db584cd6d46c92f209a44c0f1c829460d327499d` |
| 上游 master 探测 | 2026-12-19 `master` 的 `lean-toolchain` 为 `leanprover/lean4:v4.38.0-rc1`，与 conda-forge 4.33.0 不匹配，不能直接用 `rev = "master"` |
| `lake update` 网络注意 | GitHub 在 HTTP/2 下易连接重置/Git 挂起；设置 `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1` 后 `git fetch`/依赖检出成功；工程改用 mathlib manifest 的固定 commit 手工生成 manifest（未等待 `lake update` 完整退出） |
| mathlib 缓存解压 | `lake exe cache get` 下载 8690 个 `.ltar` 到 `~/.cache/mathlib/` 后，conda-forge `lean4 4.33.0` 自带 `leantar 0.1.19` 全部报 `bad .ltar file`（0 解压）；`lake build` `unverified` |

详细步骤与验收结果见 `references/lean-mathlib.md`。

## 6. 已确认的边界与未验证项

| 项 | 状态 |
|---|---|
| 登录节点做完整 pytest | 2 CPU shell 亲和性下 >300 s 未完成，改在 `Agent1` |
| `kshctest`/`kshdtest01` 作业 | MyQCD 默认不使用；仅保留作为集群分区事实记录 |
| DCU | MyQCD 纯 Python/SymPy/Lean，不使用 DCU |
| `Agent1` 上完整测试通过 | **377 passed, 1 warning in 792.19 s（0:13:12）**；作业 131889477 用 `--cpus-per-task=8`，`sacct` 显示 `COMPLETED`、退出码 0 |
| mathlib `lake exe cache get` / `lake build` | `cache get` 下载 8690 个 `.ltar`（约 171 MB）后 `leantar 0.1.19` 解压失败（`bad .ltar file`）；`lake build` 未验证 |
