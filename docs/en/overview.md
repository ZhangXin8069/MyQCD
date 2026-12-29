# Overview

`myqcd` provides executable evidence for lattice-QCD formulas used by MyQCD.
Current release: `0.6.0`. It splits a physics report into three layers:

- SymPy derivations with explicit assumptions and pass/fail checks;
- a source registry that binds formulas to report line numbers;
- independent operator-construction and Feynman-diagram layers.

The package does not copy GPL-3.0 or unlicensed upstream source code. Reference
libraries are read-only Git submodules; every implemented identity is asserted
independently in the test suite.

## Major direction

MyQCD's major direction is to use strict Lean derivations to formalize and
verify lattice QCD and the formal logic of broader theoretical physics. The
current SymPy audit layer is the executable baseline; `myqcd.formalization`
provides an executable 7-stage Lean 4 chain with 107 exported theorems and
Lean-generated LaTeX for finite-dimensional matrix, propagator-block,
spin-color, exterior-algebra and four-variable Gaussian Wick models. General
infinite-dimensional path integrals, nonperturbative matrix elements and the
continuum limit remain outside the verified scope.

## Module map

| Module | Purpose |
|---|---|
| `myqcd.audit` | Core formula checks and paper-formula inventory |
| `myqcd.pyqcd_theory_audit` | Gamma, vertex, Wilson-line, Clover, ratio and TMD boundary audits |
| `myqcd.derivations` | SymPy derivations for lattice gauge theory, flow, LaMET, PDF/TMD and statistics |
| `myqcd.formula_registry` | Formula-to-source-to-derivation registry |
| `myqcd.latex_inventory` | Display-formula inventory for paper sources |
| `myqcd.wick` | Exact flavor-respecting Wick pairings with Grassmann signs |
| `myqcd.gamma` | DeGrand--Rossi gamma basis, trace theorem and 16 Dirac structures |
| `myqcd.color` | SU(3) generators, structure constants, Casimirs and color Fierz identity |
| `myqcd.operators` | Dirac bilinear decomposition, parity/C classification and PyQCD index mapping |
| `myqcd.feynman` | Diagram data structures, QCD rule catalog and Wick pairing graphs |
| `myqcd.diagram_export` | Zero-dependency TikZ-Feynman, DOT and SVG export |
| `myqcd.formalization` | Lean 4 derivation chain, Lean-generated LaTeX, data contract and audit CLI |

## Evidence boundary

`verified` covers only the algebra, dimensions, finite-dimensional proxies and
combinatorial identities that are actually checked. It does not claim loop
integrals, nonperturbative matrix elements, real ensembles, GPU numerics,
soft/rapidity closure or the continuum limit.
