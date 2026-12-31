# Lean proof status

Source: `gpartin/C19Core@49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
Lean 4.36.0; the Lake manifest pins C19Core and its Mathlib dependencies.
The local build uses the shared C19Workspace package cache. No native
equations or action have been changed. A later C19Core checkout adds one
stencil moment lemma but leaves the pinned stencil and update unchanged.

Verified in `C19DeterministicRuntime/TwoBond.lean`:

- `five_two_bond_paths`: exactly five two-bond routes reach `(2,0,0)`
  from the origin under the native directed 18-neighbor stencil.
- `two_bond_weight_eight`: their face/edge weighted sum is exactly eight.

Verified in `C19DeterministicRuntime/SecondStep.lean`:

- `native_second_receiver_from_area`: under explicit zero and chi-field
  values at the second receiver, the native `next` update gives
  `psi₂(next) = -(2/361) h² z areaLap₁(now)`.
- `native_second_receiver_transport_gate`: if, in addition,
  `areaLap₁(now) = -16 h² x y`, then
  `psi₂(next) = (32/361) h⁴ x y z`.

Both modules print only Lean's standard axioms `propext`,
`Classical.choice`, and `Quot.sound`. There is no `sorry`, custom axiom,
or assumed transport lemma in the code. The second theorem's transport
equation is an explicit hypothesis, not a derived fact.

**Open bridge:** prove the area Laplacian hypothesis for
`now = next h prepared prepared` under the exact finite-support input
preparation. The route sum alone is insufficient: the complete first
native update and all first-layer field values must be carried through.
Then prove the receiver's first-layer chi value, including its relaxation,
to obtain the full two-step formula seen by the exact-fraction replay.
Only afterward test restoration and direct chaining on the native state.

Build: `lake build C19DeterministicRuntime`.
