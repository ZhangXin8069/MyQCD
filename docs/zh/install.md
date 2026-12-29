# 安装

```bash
pip install myqcd
```

依赖：

- Python 3.10 或更新版本；
- SymPy 1.12 或更新版本。

完整测试套件当前在 Python 3.12 + SymPy 1.14 上执行。Python 3.10、3.11 与
3.13 已声明并预期可用，但未在本机自动验证。

## 源码安装

```bash
pip install .
```

## 版本检查

```python
import myqcd

assert myqcd.__version__ == "0.6.0"
```

## 文档构建

```bash
python -m sphinx -b html -W docs/en data/release_check/sphinx-en
python -m sphinx -b html -W docs/zh data/release_check/sphinx-zh
```

## 证据边界

安装包后可以使用代数、算符与图层。`python -m myqcd` 在
`refer/papers/INDEX.md` 可用时会附加论文公式清单；文件缺失时自动跳过清单并以
`verified_core_without_inventory` 报告，核心检查仍然执行。纯安装环境下
`python -m myqcd` 与 `python -m myqcd.operator_audit` 均可用；后者的输出根目录
默认是当前工作目录。
