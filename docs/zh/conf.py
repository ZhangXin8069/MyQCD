"""Sphinx configuration for the Chinese myqcd site.

The documentation build deliberately does not import myqcd or SymPy; it only
documents the public interfaces, formalization artifacts, and audit contracts.
"""

project = "myqcd（中文）"
copyright = "2026, ZhangXin8069"
author = "ZhangXin8069"

version = "0.4"
release = "0.4.0"

extensions = ["myst_parser", "sphinx.ext.mathjax"]
myst_enable_extensions = ["dollarmath", "amsmath"]
source_suffix = {".rst": "restructuredtext", ".md": "markdown"}
master_doc = "index"
language = "zh_CN"
html_search_language = "zh"
html_theme = "sphinx_rtd_theme"
html_static_path = ["_static"]
exclude_patterns = ["_build"]
