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
4. **Three-point functions (connected and disconnected diagrams) → bare
   matrix elements**: meson connected/disconnected Wick contractions and their
   total decomposition, disconnected factorization and vanishing for a zero
   quark-loop trace, ratio-method bare matrix element extraction, common-factor
   cancellation, exact single- and two-state ground-state extraction, the
   two-state fit transition term and the vacuum-subtraction identity.
5. **Sequential source and baryon/nucleon three-point**: left/right auxiliary
   Dirac equations, uniqueness and connected three-point trace equivalence for
   the finite-matrix sequential propagator `Σ = S Γ S`; distillation
   perambulator/generalized perambulator definitions, baryon three-point
   distillation trace cyclicity, antisymmetry under exchanging the two `u`
   quarks in the baryon two-point Wick term, antisymmetry, cyclicity and
   square normalization of the three-color Levi-Civita tensor, its determinant
   transformation `∑ ε U U U = det(U) ε`, exchange antisymmetry/Pauli vanishing
   of the three-quark color-singlet contraction, and idempotence, decomposition
   and orthogonality of positive-parity/chirality projectors.
6. **Finite ensemble, finite-group Haar average, continuum extrapolation,
   Gaussian/tadpole/Feynman-parameter integrals and renormalized matrix
   elements**: linearity of the finite-sample ensemble average and the
   vacuum-subtracted covariance identity, translation/left/right-multiplication
   invariance and normalization of the `ZMod 3` and arbitrary finite-group Haar
   averages, the `Tendsto` limit `a → 0` of the `O(a²)` continuum-extrapolation
   model, the algebraic relation between `M^R = Z M^bare` and the
   three-point/two-point ratio, the one-dimensional Euclidean Gaussian integral
   $\int dx\,e^{-b x^2}=\sqrt{\pi/b}$, the one-dimensional scalar one-loop
   tadpole $\int dp\,(p^2+m^2)^{-1}=\pi/|m|$ together with its finite cutoff
   $\int_{-L}^{L} dp\,(p^2+m^2)^{-1}=2\arctan(L/m)/m$ and `L → ∞` limit, and
   the real-interval Feynman parameter identity
   $\int_0^1 dt\,(tA+(1-t)B)^{-2}=1/(AB)$.

## Reproduce

```python
from myqcd import formalization

report = formalization.audit_formalization()
assert report["status"] == "verified"
assert report["stage_count"] == 6
assert report["theorem_count"] == 59
assert {stage.stage_id for stage in formalization.chain()} == {
    "configuration_to_field_strength",
    "configuration_to_propagator",
    "two_point_and_effective_mass",
    "three_point_and_bare_matrix_elements",
    "sequential_source_and_baryon_three_point",
    "finite_ensemble_and_physical_limits",
}
print(report["theorem_count"])
```

## Real numerical data contract

`data_contract` validates the schema, provenance label, finite values, array
shapes, sample dimensions and sample-mean consistency, and computes sample
mean/jackknife-error summaries (including 3pt/2pt ratio sample summaries)
together with derived three-point/two-point ratios of numerical correlator JSON
data; the file entry point also supports optional expected-SHA-256
verification. It does not certify that data come from a real lattice ensemble.
`scope_contract()` records which finite formalization proxies exist and which
full-QCD boundaries remain open.

```python
from myqcd.formalization import data_contract

payload = {
    "schema": data_contract.DATA_SCHEMA,
    "provenance": {
        "data_origin": "synthetic_fixture",
        "source": "documentation contract example",
    },
    "ensemble": {
        "id": "demo",
        "n_configs": 2,
        "lattice_spacing_fm": 0.1,
        "lattice_shape": [24, 24, 24, 48],
    },
    "channels": [
        {
            "name": "two_point",
            "kind": "two_point",
            "time": [0, 1],
            "values": [1.0, 0.5],
            "samples": [[1.0, 0.5], [1.0, 0.5]],
        }
    ],
}
contract = data_contract.validate_correlator_data(payload)
assert contract["status"] == "verified"
assert "synthetic_fixture_is_not_real_ensemble_data" in contract["warnings"]
scope = data_contract.scope_contract()
assert any(item["id"] == "full_loop_integrals" for item in scope["items"])
print(contract["channel_count"])
```

## Artifacts and Lean-generated LaTeX

- Lean source: `myqcd/formalization/lattice_chain.lean`.
- Lean writes `myqcd/formalization/lattice_chain.tex` through its
  `#latex_export` command; theorem statements and `collectAxioms` audits are
  read directly from the Lean environment, not transcribed by hand. Finite
  `decide` theorems use no extra axioms; the others use the standard axioms
  `propext, Classical.choice, Quot.sound`.
- The bundled `.tex` compiles with XeLaTeX using `fontspec` and the DejaVu
  Serif / Droid Sans Fallback fonts.
- Command-line audit: `python -m myqcd.formalization --root . --json`.
- Data contract CLI: `python -m myqcd.formalization.data_contract --input data.json --json`.
- Optional file digest authentication: `python -m myqcd.formalization.data_contract --input data.json --sha256 <hex>`.
- Physics-scope contract CLI: `python -m myqcd.formalization.data_contract --scope`.

## Boundary

The Lean proofs are exact finite-dimensional matrix-algebra, spectral-model,
finite-sample/finite-group proxy and `O(a²)` extrapolation statements. The
`data_contract` validates numerical JSON structure and finiteness only; it does
not certify real ensembles, nonperturbative QCD matrix elements, the full QCD
continuum limit, full loop integrals or the SU(3) Haar-measure path integral.

## Source references

- `refer/git-rep/PyQCD/refer/docs/格点QCD中的场强张量.tex:99-165`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的Wilson线.tex:161-184`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的传播子求解.tex:57-111`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:45-90`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:107-135`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的关联函数.tex:373-400`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:164-249`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:225-240`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:266-315`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:322-365`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的3pt构造.tex:380-417`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的连通图与非连通图.tex:161-225`
- `refer/git-rep/PyQCD/refer/docs/格点QCD蒸馏方法解析.tex:154-228`
- `refer/git-rep/PyQCD/refer/docs/格点QCD中的维克收缩与傅里叶变换.tex:74-94`
- `refer/git-rep/PyQCD/refer/docs/胶子PDF连续极限.tex:204-211`
- `refer/git-rep/PyQCD/pyqcd/operator/_gluon_ope.py:929-1035`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:91-162`
- `refer/git-rep/PyQCD/pyqcd/analysis/_analyse.py:797-858`
