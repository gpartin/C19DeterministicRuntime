# Direct third-step chaining control

Source action and update: pinned C19Core
`49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
The first two steps use the preparation in `EXPERIMENT_01.md` and the
exact-fraction implementation in `experiments/two_step_probe.py`. The third
step is `advance(first, second, h)` with **no writes or new preparation**.
This is an executable mathematical control, not a Lean proof of step three.

We tested whether the second receiver's `psi₂` at `(2,0,0)` can act as the
input to a new handoff at `(3,0,0)`. The first handoff produces a `psi₀`
wave at a neighboring site, so `psi₀` at the third site is the direct
comparison. We also recorded its `psi₂` component. The exact native
three-bond weighted route sum from the origin to `(3,0,0)` is 32.

At `h=1/10`, the native trajectories give:

| Initial `(x,y,z)` | Middle `psi₂`, step 2 | Third `psi₀`, step 3 | Third `psi₂`, step 3 |
| --- | ---: | ---: | ---: |
| `(0,0,0)` | 0 | 0 | 0 |
| `(1,1,0)` | 0 | **`-4/296875`** | 0 |
| `(1,1,1)` | `4.60941828e-6` | `-1.34718879e-5` | `6.23961125e-8` |

For `z=0`, further exact-fraction tests at `h=1/20, 1/10, 1/5` and
`(x,y)=(1,1),(2,3),(-2,3),(0,3)` all satisfy
`psi₀((3,0,0),step 3) = -(256/19)h⁶xy`. This is a tested identity, not yet
a Lean theorem or a general formula for arbitrary preparations.

The zero-middle-output case is the decisive port control: two histories
with the same middle `psi₂=0` give different third-site `psi₀`. Thus the
third-site field cannot be determined from that middle component alone.
The earlier wave and the rest of the local state remain active.

For `(x,y,z)=(1,1,1)`, a separate diagnostic sets **only** the middle
`psi₂` in the second layer to zero immediately before computing step three.
This altered layer is not a native trajectory. It measures the sensitivity
of the next update to that one component. The resulting contributions are

```text
third psi₀ change from middle psi₂ =  1.86317539002e-9
third psi₂ change from middle psi₂ = -8.62944391166e-12
```

Each is about 0.0138% of its corresponding full third-site value and has
the opposite sign. The full native third-site signal therefore carries
substantial history outside the proposed middle output port.

**Conclusion:** the wave continues and still distinguishes the chosen
Boolean cases, but this preparation does not provide a clean scalar output
port that can be read and reused as the same native input. This does not
exclude another native encoding using more of the local chi/psi state or a
different prepared configuration. The most valuable next step is to define
a complete local input/output state and its required isolation and margin,
then test it under unmodified evolution and formalize the working relation
in Lean.

Reproduce:

```text
python experiments/three_step_probe.py
python -m unittest discover -s experiments -p "test_*probe.py"
```
