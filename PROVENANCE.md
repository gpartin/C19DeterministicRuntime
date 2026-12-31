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
The positive cascade formula is now a compiled Lean theorem for an explicit
source and positive receiver preparation. The Python replay also prepares
a negative receiver; its negative output and equivalence to the positive-only
Lean preparation are not yet Lean theorems. See `LEAN_STATUS.md` for the
exact theorem and scope, and `EXPERIMENT_01.md` for the replay preparation.

The older calculator at `C:\Papers\paper_experiments\computational_universe`
uses a different scalar-chi model. Its logic-gate and processor reports
do not establish gates under the pinned two-vector action.

The third-step control in `EXPERIMENT_02.md` is derived by replaying the
pinned update from the same initial Cauchy layers. Its receiver-suppressed
comparison changes one second-layer component only as a sensitivity
diagnostic; it is not itself a native C19 trajectory.

The two-layer patch copies in `EXPERIMENT_03.md` are also diagnostic
interventions. The reference third-step trajectory is native and unmodified;
the patch copies isolate which local state determines its next output.
`Locality.next_locality` and `Locality.stepPort_correct` formalize the
one-step field dependency under the pinned action. They do not assert that
the compact port or a copied patch is generated again by subsequent
native evolution.

The longer recurrence probe in `EXPERIMENT_04.md` uses the same pinned
gradient translation in floating point after an exact-fraction prefix.
Its linearized step-size guard is an analytic check of the pinned update,
not a full nonlinear stability proof or a physical clock calibration.
