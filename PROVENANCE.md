# Pinned mathematical sources

- C19Core action, field equations, and exact directed 19-point stencil:
  `gpartin/C19Core@49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
  Relevant source: `C19Core/Geometry.lean`,
  `C19Core/Compatibility/Infinite.lean`, and
  `C19Core/Extensions/InfiniteDynamics.lean`.
- First prepared product theorem:
  `gpartin/LeanLanglandDerivation@f7c725be720ccfc7b9e2364e40e7f3c313f6f109`,
  `LeanLanglandDerivation/Stage20NativeWaveProduct.lean`, especially
  `native_first_product_step` and `native_chi_face_step`.

The Rust stencil and adjoint calculation are a **manual translation** of
these pinned definitions for one integer-input preparation. A passing unit
test does not prove compiler correctness or equivalence for arbitrary C19
histories. Before broadening the simulator, formalize and test a general
step relation using the shared C19Workspace Lean environment.

The exact two-step diagnostic in `experiments/two_step_probe.py` follows
the same pinned field equations on the real-valued prepared histories.
Its general cascade formula is currently a tested mathematical conjecture
for this translation, not a compiled Lean theorem. Local second-receiver
and stencil-route facts are now compiled Lean theorems; see
`LEAN_STATUS.md` for the exact hypotheses and remaining bridge, and
`EXPERIMENT_01.md` for the input preparation.

The older calculator at `C:\Papers\paper_experiments\computational_universe`
uses a different scalar-chi model. Its logic-gate and processor reports
do not establish gates under the pinned two-vector action.
