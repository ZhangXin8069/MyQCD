# AGENTS.md — MyQCD docs

先读根 `AGENTS.md`。本目录只保存 Markdown、TeX、PDF 和图片形式的人工维护文档、
报告与来源快照。

- `docs/en/` 与 `docs/zh/` 是 Read the Docs 源目录；其中的 `conf.py`、
  `requirements.txt` 和 `.readthedocs.yaml` 是构建入口，属于允许的例外。
  站点构建不得 `import myqcd`，也不依赖原生库或 CUDA。

- 当前物理说明必须引用仓库内 `refer/git-rep/PyQCD/`；不得使用仓库外 PyQCD 路径。
- `docs/pyqcd_reference/` 是固定提交的只读快照，不按当前接口回写或批量改写。
- 来源定位、公式审计结果与理论解释分开陈述；旧 PDF、日志或局部编译不能冒充本轮验证。
- 当前 `docs/.gitignore` 对子目录有忽略规则；新增文件后先用 `git check-ignore -v <path>`
  核对跟踪范围，不得用强制暂存绕过边界。

交付前至少运行 `git diff --check` 和根 `AGENTS.md` 指定的严格格式审计。

- ReadTheDocs 模式参考 `~/PyQCU/docs`：仓库根不设 `.readthedocs.yaml`，配置分别位于
  `docs/en/.readthedocs.yaml` 与 `docs/zh/.readthedocs.yaml`；两侧 `conf.py` 保持
  `version`/`release` 与包版本一致，`requirements.txt` 锁定 Sphinx/RTD 主题/MyST
  下限；`docs/zh/conf.py` 使用 `language = "zh_CN"` 与 `html_search_language = "zh"`。
  RTD 项目为 `myqcd`（英文）与 `myqcd-zh`（中文），URL 分别为
  `https://myqcd.readthedocs.io/en/latest/` 与 `https://myqcd.readthedocs.io/zh-cn/latest/`。
- 数学公式固定使用单文件 MathJax 3 SVG（`cdnjs.cloudflare.com`）并设置
  `myst_update_mathjax = False`，避免 Sphinx 9/MyST 默认的 MathJax 4 CHTML 从
  jsDelivr 动态加载字体/子包在受限网络下失败；修改 `conf.py` 后须用真实浏览器或
  MathJax 页面探针验证公式与符号渲染。

- `docs/formalization.pdf` 是 Lean 生成 LaTeX 的本地编译产物，按根 `.gitignore` 白名单规则忽略、不入库；XeLaTeX 编译命令见 `myqcd/formalization/README.md`。

## 正式文档索引

- `docs/absorb_pyqcd_20261226.md`：PyQCD 0.5.22 吸收记录与适配落点。
- `docs/absorb_reference_libraries_20261109.md`：参考库吸收矩阵与来源记录。
- `docs/content_expansion_ledger_20261109.md`：文档内容扩展台账。
- `docs/pypi_release_audit_myqcd_20261109.md`：PyPI 发布审计记录。
- `docs/form_audit_20261229.md`：本次 form 审计冲突表、补齐改动、验证证据与恢复方法。
- `docs/derivation_chain_nucleon_gluon_tmd_20261230.md`：梯度流核子胶子 TMD-PDF 完整推导链任务与 form 记录。
- `docs/en/`、`docs/zh/`：Read the Docs 双语站点源目录（页面清单由 `index.rst` 维护）。
