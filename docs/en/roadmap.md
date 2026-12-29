# Roadmap

## Major direction

The library's major direction is to use strict Lean derivations to formalize
and verify lattice QCD and the formal logic of broader theoretical physics.
Lean formalization is a declared direction, not a completed verification
claim. The current finite checkpoint is an executable 7-stage Lean chain
(107 exported theorems: matrix/propagator blocks, spin-color contractions,
finite exterior-algebra arbitrary-pair Gaussian normalization and four-variable
Gaussian Wick model, finite ensemble
and one-dimensional integral proxies); general path integrals and continuum
QCD remain open.

The current checkpoint is an exact algebraic audit layer. The next content
targets, in dependency order:

1. **Renormalization projectors.** External-spinor RI/MOM projectors for
   $S,P,V,A,T$, tree-level normalization and mixing-matrix checks.
2. **Wilson-path algebra.** Symbolic path ordering, staples, clover and
   gradient-flow operator composition.
3. **Diagram symmetry factors.** A catalog with explicit particle-content
   assumptions, never silent automatic assignment.
4. **Matching kernels.** Tree-level and one-loop structural kernels with
   clearly marked unverified boundaries.
5. **More executable examples.** Random differential tests for Fierz, color
   traces and topology.
6. **Documentation coverage.** API reference, glossary, notation and
   migration notes are already present; the remaining work is depth, not
   navigation.

## Content ledger

`docs/content_expansion_ledger_20261109.md` tracks the baseline, current
line counts and the 10× target. The ledger is updated after each batch.

## Non-goals

The roadmap does not add a numerical contraction engine, a Mathematica
replacement, a loop-integral library or an ensemble-fit framework.
