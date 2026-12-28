# PyQCD 外部源码参考

本目录保存外部源码的只读 Git 子模块。所有子模块固定在上游提交，不在其工作树内写入
文件；MyQCD 只引用路径与行号，不复制内容。

| 子模块 | 上游 | 当前检出 | 用途 | 许可 |
|---|---|---|---|---|
| `PyQCD` | <https://gitlab.itp.ac.cn/zhangxin8069/PyQCD.git> | `c3a788c5484b57378e1ab7b65ade47f913ba645e` | 格点 QCD 主包、物理文档、历史参考代码（唯一事实源） | MIT |
| `feyncalc` | <https://github.com/FeynCalc/feyncalc.git> | `409416c5aeef552ad9e04c5027831f03fba18d75` | γ 代数、SU(N) 颜色、张量化简参考 | GPL-3.0（只读参考，不复制） |
| `LQCD_Wickcontraction_reduce` | <https://github.com/YuhangJia123/LQCD_Wickcontraction_reduce.git> | `033d607cdb753e98ddc6c26dff594f319d8406f2` | Wick 收缩归约与 Dirac 索引图参考 | 无 LICENSE（只读参考，不复制） |
| `syhep` | <https://github.com/mardsouza/syhep> | `77d3d4861ef3556acdd1e3a757a6efbe6598428e` | SymPy 高能物理符号计算参考 | GPL-3.0（只读参考，不复制） |
| `RGBeta` | <https://github.com/aethomsen/RGBeta> | `946db15bdb489a772aa26272f527081708527920` | QCD/EFT 重整化群 beta 函数参考 | MIT |
| `pyfeyn2` | <https://github.com/APN-Pucky/pyfeyn2> | `d5de3ea0f0dd929be800b8a5dd377f9fec7fa0cf` | Python 费曼图绘制与 TikZ/DOT 渲染参考 | GPL-3.0（只读参考，不复制） |
| `pyfeyngen` | <https://github.com/paulhenry46/pyfeyngen> | `530a357467944e53320ce72e3e4683cbb771f0d2` | 粒子语法 → TikZ-Feynman 生成参考 | MIT |

2026-12-19 更新记录：`PyQCD` 从 `2e6c868f4573b50746acdc7ad9dad2d7af4e9a0a` 更新至
`cb38a0b6e7f29c69572267e13b7127bd9a4dfa47`（0.5.21），`feyncalc` 从
`1ee480093293a01a82b3e365d026808f1d4e1c17` 更新至
`409416c5aeef552ad9e04c5027831f03fba18d75`；其余子模块已检出上游当前 HEAD
（与表中固定提交一致）。

2026-12-25 更新记录：`PyQCD` 上游 `origin/main` 当时已重写，该日 HEAD 为
`9c98d9cb1b8e388a81dd113697955f971461af78`（0.5.22，本地子模块 `__version__` 核对）；
工作树由 `2e6c868f4573b50746acdc7ad9dad2d7af4e9a0a`（dev37）更新至该提交，并修正
超级项目指针（上一记录中的 `cb38a0b6e7f29c69572267e13b7127bd9a4dfa47` 在本地子模块
对象库中不存在）。`feyncalc` 工作树由 `1ee480093293a01a82b3e365d026808f1d4e1c17`
恢复至表中固定提交 `409416c5aeef552ad9e04c5027831f03fba18d75`（上游 `origin/master`
当前 HEAD）；其余 5 个子模块与表中固定提交一致。

2026-12-26 更新记录：`PyQCD` 上游 `origin/main` 再次重写，当前 HEAD 为
`c3a788c5484b57378e1ab7b65ade47f913ba645e`（版本仍为 0.5.22）；该提交新增胶子短距
OPE/匹配核、bare-fit AIC/锚点规则、Blending BI 筛选与 onboarding 文档。MyQCD 的吸收
矩阵与适配落点见 `docs/absorb_pyqcd_20261226.md`；其余 6 个子模块核对为表中固定提交，
未改动。

PyQCD 子模块内部另有只读参考树 `refer/git-rep/PyQCD/refer/`，收录书籍、论文、历史代码
和外部软件来源。MyQCD 不复制这些内容，也不在其工作树内写入文件。

为便于从仓库根读取 PyQCD 内部参考树，以下只读符号链接指向对应子目录：
`refer/donghx`、`refer/huangcl`、`refer/sush`、`refer/zhangxin` →
`refer/git-rep/PyQCD/refer/<同名目录>`；
`refer/git-rep/EasyDistillation`、`refer/git-rep/LQCD_Master`、
`refer/git-rep/LQCD_Skills`、`refer/git-rep/lamet-agent` →
`refer/git-rep/PyQCD/refer/git-rep/<同名目录>`。
`refer/books/`、`refer/papers/` 是本库本地转排目录，不等同于上游同名目录；上游原始
书籍/论文目录仍以 `refer/git-rep/PyQCD/refer/` 下的规范路径为准。

## 本库入口

- 物理说明总入口：`docs/pyqcd_physics/README.md`
- PyQCD 参考主题映射：`refer/git-rep/docs/pyqcd-physics-reference.md`
- 外部库吸收报告：`docs/absorb_reference_libraries_20261109.md`

## 维护边界

- 子模块工作树只读；更新子模块时先检查本地状态、上游差异、许可证和测试条件。
- 新增外部内容必须先登记来源、固定提交与许可证；GPL-3.0 或无许可证内容只能按数学恒等式
  独立重写，禁止复制源码。
- 不通过 `refer/` 下的便捷映射符号链接写入或修改子模块；不递归跟随 `PyQCD/refer/`
  中的历史符号链接，不读取链接指向的仓库外路径。
- 不自动初始化子模块内部的嵌套参考树；需要时显式使用 `--recursive`。
