# Untouched recurrence and step-size control

Source: unchanged C19Core action and exact 19-point stencil at
`49a92eebe11889fa9c152906d7bf5aa3e10b93ff`.
`experiments/native_recurrence_probe.py` applies the same pinned gradient
translation with no writes after the initial preparation. Its first five
steps are checked against exact `Fraction` evolution; longer traces use
floating point and are diagnostic only. The integer step and lattice
coordinates here are computational indices, not chi-calibrated physical
time or distance.

For `x=y=z=1`, the `psi₂` value at the leading site `(n,0,0)` is:

| Update step `n` | `h=1/20` | `h=1/10` |
| ---: | ---: | ---: |
| 2 | `4.87535e-7` | `4.60942e-6` |
| 4 | `2.41795e-13` | `8.10155e-10` |
| 6 | `1.23312e-19` | `1.10682e-13` |
| 8 | `7.36540e-26` | `1.72310e-17` |
| 10 | `4.74956e-32` | `2.87120e-21` |

The leading signal is strongly attenuated in both tested runs. This does
**not** mean all field energy vanishes. At step 10, `psi₂` at the original
site is about `-0.7814` for `h=1/20` and `-7.8462` for `h=1/10`;
the nearby state oscillates and redistributes. Ten steps do not establish
an asymptotic stability or instability theorem.

We also compare the full chi/psi state in two consecutive time layers on
a 19-site neighborhood translated with the leading site. After subtracting
the `chi₂=19` background, we fit one real gain to the 228 state entries.
A residual of zero would mean identical translated shape up to that gain.
The residuals for steps 2→3 and 3→4 are about `0.993` and `0.690` at
`h=1/20`, and `0.998` and `0.996` at `h=1/10`. The early full-state pattern
does not recur by a simple gain and translation. This Euclidean comparison
is a computational shape diagnostic, not an inhabitant's distance measure.

## Linearized step-size guard

At the homogeneous `chi=(0,0,19), psi=0` background, the native matter
gradient linearized in `psi₀` is `19² psi₀ + 2 lap(psi₀)`. A stencil mode
with exact transport eigenvalue `λ` therefore has linear squared frequency
`ω²=361+2λ` in the centered update. The exact C19 cosine symbol is affine
in each cosine coordinate separately, so its maximum occurs at a cube
corner; evaluating those corners gives `λ=64` and `ω²=489`. For positive
frequency, bounded generic oscillations of the centered linear recurrence
require `h²ω²<4`; the boundary has a repeated root.

Thus `h=1/20` gives `h²ω²=1.2225` at that high mode, while `h=1/10`
gives `4.89`. The latter permits a linear high-frequency numerical
instability. This is a linearization and arithmetic check, not a Lean
stability theorem for the nonlinear prepared state; it does not by itself
explain the observed origin amplitude.

**Current result:** neither tested run supplies a restored, translated,
complete chi/psi state port at the leading edge. A compact one-step port
still requires fresh neighbor gradients at every step. The most valuable
next investigation is a native localized periodic or traveling state whose
complete chi/psi neighborhood recurs with a controlled margin under a
step size inside the linear guard. Such a state would need proof and
perturbation tests before it could serve as a retained bit or reusable gate.

Reproduce:

```text
python experiments/native_recurrence_probe.py
python -m unittest discover -s experiments -p "test_*probe.py"
```
