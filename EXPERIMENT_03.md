# Two-layer local-state port control

Source: unchanged C19Core action and 19-point geometry at
`49a92eebe11889fa9c152906d7bf5aa3e10b93ff`. The native reference
trajectory continues the prepared state through step three with no writes.
All calculations use `Fraction` in `experiments/local_state_port_probe.py`.

We record both fields, all three components, at selected sites in the
first and second time layers. A separate diagnostic places that recorded
patch into an otherwise quiet lattice and applies the same native update.
This copied-patch run is **not** a trajectory produced by the original
preparation; it asks which local state is sufficient to determine the next
field values at `(3,0,0)`.

For `h=1/10, x=y=z=1`:

| Recorded sites | Third-site `chi₀` | Third-site `psi₀` | Third-site `psi₂` |
| --- | ---: | ---: | ---: |
| Untouched native trajectory | `0.101184` | `-1.34718879183e-5` | `6.23961124638e-8` |
| Middle site `(2,0,0)` only | `-0.00768` | `-6.73497892984e-6` | `0` |
| Five sites in the `x=2` cross-section | `-0.000512` | approximately `-1.34718879183e-5` | `0` |
| Those five plus target `(3,0,0)` | `0.093248` | **exactly equal to native** | **exactly equal to native** |
| Full 19-site target neighborhood | **exactly equal to native** | **exactly equal to native** | **exactly equal to native** |

The five cross-section sites are `(2,0,0)`, `(2,±1,0)`, and `(2,0,±1)`.
The six-site, two-layer snapshot contains 72 complex field components in
the general C19 state: six sites × two time layers × two fields × three
components. It reproduces the full **Ψ vector** in 12 tested combinations
of step size and signed inputs, but it fails to reproduce χ. The full
19-site neighborhood snapshot contains 228 components under the same
recording scheme and reproduces **both fields** in those controls. The
tests do not establish a universally minimal patch.

Lean theorem `C19DeterministicRuntime.next_locality` proves the general
one-step locality rule from the pinned native update: the previous target
state and the current target plus 18 neighbors determine both next field
vectors. `stepPort_correct` factors that update through a compact port of
18 complex values: old and current Ψ and χ, plus the current area and chi
Laplacians. Those latter two values still require the neighboring fields;
the compact port is not a closed dynamical state. Neither theorem reduces
the general neighborhood to six sites.

With `z=0`, copying only the middle site's complete two-layer state gives
exactly half of the native third-site `psi₀` for `h=1/10, x=y=1`. Even the
complete middle-site chi/psi state therefore misses neighboring wave
information. The target site's own state is also needed to reproduce its
nonzero `psi₂` at step three.

The full neighborhood or its derived gradients gives an exact **one-step
state input**, not a composable logic gate. The native run has not restored
the attenuated signal, isolated a complete reusable patch, or reproduced a
translated copy of such a patch after the next step. Those properties must
be tested on the untouched trajectory; copying a patch cannot establish
them. In particular, chi cannot be omitted from a valid state handoff.

As a further untouched-trajectory control at `h=1/10, x=y=z=1`, the
forward `psi₂` values at distances two, three, and four are about
`4.6094e-6`, `6.2396e-8`, and `8.1016e-10`. The wavefront attenuates over
these steps. At the second and third sites, `psi₀` and `psi₂` also change
by different ratios, so the local field vector does not recur by a single
gain factor in this case.

Reproduce:

```text
python experiments/local_state_port_probe.py
python -m unittest discover -s experiments -p "test_*probe.py"
```
