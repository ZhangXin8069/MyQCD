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

# Use the mature single-file MathJax 3 SVG component from Cloudflare cdnjs.
# MyST's default Sphinx 9 integration selects MathJax 4 CHTML from jsDelivr,
# which pulls dynamic font/package files from jsDelivr and can fail to render
# all math when that CDN is blocked or slow.  MyST still parses dollar/LaTeX
# math; MathJax only scans the resulting MathJax-delimited nodes.
myst_update_mathjax = False
mathjax_path = "https://cdnjs.cloudflare.com/ajax/libs/mathjax/3.2.2/es5/tex-svg.js"
mathjax3_config = {
    "options": {
        "ignoreHtmlClass": "tex2jax_ignore",
        "processHtmlClass": "tex2jax_process|mathjax_process|math|output_area",
    },
    "tex": {
        "inlineMath": [["\\(", "\\)"]],
        "displayMath": [["\\[", "\\]"]],
    },
}
