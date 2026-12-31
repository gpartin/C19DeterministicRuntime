# Exact two-step native cascade control

Source action: pinned C19Core `49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
`experiments/two_step_probe.py` translates the real-field restriction of
the complete pinned matter and chi gradients, all eighteen directed C19
neighbors, and the centered two-layer update. It uses `Fraction` throughout.
Lean now proves the positive-receiver formula from the pinned native update
for an explicit preparation with the source and positive receiver. The Python
probe also places a negative receiver at `(-2,0,0)`; equivalence of these
two preparations at the positive receiver is still a separate formal check.
See `LEAN_STATUS.md` for the exact Lean theorem and scope.

Prepare the initial two layers identically. Everywhere, `chi_2=19`.
At the origin set `chi_0=x`, `psi_2=y`. At sites `(+2,0,0)` and
`(-2,0,0)` set `chi_0=z` and `chi_0=-z`. There are no later writes.

The full-force replay gives, at the positive adjacent site after one step,

```text
psi_0(+1, step 1) = -4 h² x y / 19
chi_0(+1, step 1) = 4 h² (x + z)
```

The second equality matters: the prepared receiver also affects the
neighbor's chi. It does **not** spoil the first matter product.
At the positive receiver, the first-step chi is

```text
z_live = z [1 - h² (48 + 3 z^10 / 19^8)].
```

After the second step, the matter readouts are

```text
psi_2(+2, step 2) =  32 h^4 x y z_live / 19²
psi_2(-2, step 2) = -32 h^4 x y z_live / 19².
```

The exact stencil has five two-bond routes from the source to `+2`:
one face/face route of weight `4` and four edge/edge routes of weight
`1` each, totaling `8`. The route enumeration is an independent
control on the second-step transport coefficient.

These closed expressions were checked against independent exact full-force
replay on the four Boolean pairs and signed/zero controls. The positive
formula is also a Lean theorem for the explicitly prepared positive-side
state. The negative-side formula remains exact arithmetic evidence.

For `h=1/10`, `z=1`, the positive output is zero for `00`, `01`, `10`
and is exactly `883145278129/191595820556281250` (about `4.61e-6`)
for `11`. Reading `output != 0` gives an ideal AND truth table. Inverting
that *external readout* would give NAND; the substrate has not generated
a restored NAND output. The first product for `11` is `-1/475`, so the
second signal has only about `0.00219` of its magnitude. No noise margin,
fan-out under load, long-running stability, or repeatable gate chaining
has been established.

Run:

```text
python experiments/two_step_probe.py --h 1/10 --x 1 --y 1 --z 1
python -m unittest discover -s experiments -p test_two_step_probe.py
```

Next research gate: test whether the attenuated positive output can directly
drive another native stage under the same evolution, including fan-out and
restoration. The prepared two-step response is a theorem, not a composable
gate or a substrate-level NAND implementation.
