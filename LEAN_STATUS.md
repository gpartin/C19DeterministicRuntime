# Lean proof status

Source: `gpartin/C19Core@49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
Lean 4.36.0; Lake pins C19Core and Mathlib. The local build uses the shared
C19Workspace package cache. No native action or field equation changed.

The package proves the positive-receiver formula from two applications of
the pinned `next` update. Its explicit Cauchy preparation places `chi₀=x`
and `psi₂=y` at the origin, `chi₀=z` at `(2,0,0)`, and `chi₂=19` everywhere.
Both initial time layers are equal. No wave output is assigned.

Main result in `C19DeterministicRuntime/TwoStep.lean`:

```text
liveZ(h,z) = z[1 - h²(48 + 3z¹⁰/19⁸)]
prepared_two_step_response:
  psi₂((2,0,0), step 2) = (32/361) h⁴ x y liveZ(h,z)
```

The supporting Lean theorems expose the derivation:

- `five_two_bond_paths`, `two_bond_weight_eight`: five native two-bond
  paths and total weighted path sum eight.
- `profile_transport`: the corresponding finite-support area profile has
  Laplacian `-16 h²xy` at the second receiver.
- `first_area_from_local`: the actual native first update produces the
  predicted area at an initially empty background site.
- `prepared_first_transport`: the prepared first update produces the
  `-16 h²xy` transport value; this has no transport assumption.
- `prepared_first_live_chi`: the receiver's chi becomes `liveZ(h,z)` under
  its native spring and relaxation terms.
- `prepared_two_step_response`: combines those results with the native
  second update. It has no transport premise or fitted coefficient.
- `zero_receiver_two_step_output`: with the receiver's initial `chi₀=0`,
  its second-step `psi₂` is zero for all source amplitudes and time steps.

The printed axiom audits contain only Lean's standard `propext`,
`Classical.choice`, and `Quot.sound`. There is no `sorry` or custom axiom.

The Python control also prepares a negative receiver at `(-2,0,0)` and
reports its output. That negative-side statement and formal equivalence of
the two preparations at the positive receiver remain open. The exact Rust
handoff implements only the first prepared step. The theorem establishes
a prepared two-step native response, not restoration, fan-out, a composable
logic gate, intelligence, or an operating system.

`EXPERIMENT_02.md` now tests one more unmodified native step. It finds a
third-site wave even when the proposed intermediate `psi₂` port is zero.
This third-step control is exact-fraction computation, not yet a Lean
theorem; it narrows the claim of direct composability for this preparation.
`EXPERIMENT_03.md` tests a two-layer six-site state snapshot that reproduces
the third-site Ψ vector in exact arithmetic across 12 prepared controls,
but gives a different χ vector. `Locality.next_locality` proves the general
one-step closed-neighborhood dependency from the pinned update: the
previous target state and the current target plus 18 neighbors determine
both next field vectors. `Locality.stepPort_correct` factors the same update
through 18 complex component values, including the area and chi
Laplacians computed from the halo. This one-step port is not closed under
further evolution. Sufficiency of the smaller six-site snapshot for Ψ
beyond the tested controls, and self-reproduction of a complete port,
are not Lean theorems.

`EXPERIMENT_04.md` extends the untouched trajectory numerically and checks
its first five steps against exact fractions. Its recurrence and stability
observations are finite-run diagnostics, not Lean theorems.

Build: `lake build C19DeterministicRuntime`.
