# Lean 4 formalization chain

`myqcd.formalization` is the formal Lean 4 feature of MyQCD for the lattice-QCD
derivation chain:

1. **Configuration → field strength tensor**: finite periodic link
   configuration, signed path product, plaquette, four-path Clover term,
   antisymmetric field strength, gauge covariance and trace invariance.
2. **Configuration → propagator**: the quark propagator as the two-sided
   inverse of the Dirac matrix, uniqueness, source equation, γ5-Hermiticity
   and well-definedness of the propagator two-point trace.
3. **Intermediate quantities → two-point → effective mass**: single- and
   two-state spectral forms for quark and Wilson-loop correlators, amplitude
   scaling invariance and exact single-state effective mass
   $m_{\mathrm{eff}}(t)=E$.

## Reproduce

```python
from myqcd import formalization

report = formalization.audit_formalization()
assert report["status"] == "verified"
assert report["stage_count"] == 3
assert report["theorem_count"] == 17
assert {stage.stage_id for stage in formalization.chain()} == {
    "configuration_to_field_strength",
    "configuration_to_propagator",
    "two_point_and_effective_mass",
}
print(report["theorem_count"])
```

## Artifacts and Lean-generated LaTeX

- Lean source: `myqcd/formalization/lattice_chain.lean`.
- Lean writes `myqcd/formalization/lattice_chain.tex` through its
  `#latex_export` command; theorem statements and `collectAxioms` audits are
  read directly from the Lean environment, not transcribed by hand.
- The bundled `.tex` compiles with XeLaTeX using `fontspec` and the DejaVu
  Serif / Droid Sans Fallback fonts.
- Command-line audit: `python -m myqcd.formalization --root . --json`.

## Boundary

The Lean proofs are exact finite-dimensional matrix-algebra and spectral-model
statements. They do not verify real ensembles, nonperturbative matrix elements,
continuum limits, full loop integrals or Haar-measure path integrals.

## Source references

- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90,107-135`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
