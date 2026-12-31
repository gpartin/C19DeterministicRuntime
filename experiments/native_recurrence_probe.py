"""Longer untouched native C19 state trace with exact-prefix controls.

The same pinned full-force update is used for Fraction and floating-point
runs. Floating point is exploratory after the exact prefix; it does not
establish long-time stability or instability of the exact lattice action.
"""

from fractions import Fraction as Q
from math import sqrt

from two_step_probe import OFFSETS, advance, preparation

QUIET_CHI = (0, 0, 19)
HALO_OFFSETS = ((0, 0, 0),) + tuple(offset for offset, _ in OFFSETS)


def trajectory(h, x, y, z, steps):
    initial = preparation(x, y, z)
    states = [initial, initial]  # time layers -1 and 0
    for _ in range(steps):
        states.append(advance(states[-2], states[-1], h))
    return states


def sample(states, step):
    state = states[step + 1]
    origin = state((0, 0, 0))
    receiver = state((2, 0, 0))
    front = state((step, 0, 0))
    return {
        "origin_psi2": origin[1][2],
        "receiver_psi2": receiver[1][2],
        "front_chi0": front[0][0],
        "front_psi0": front[1][0],
        "front_psi2": front[1][2],
    }


def moving_halo(states, step):
    """Two-layer 19-site state relative to the chi₂=19 background."""
    values = []
    for state in (states[step], states[step + 1]):
        for offset in HALO_OFFSETS:
            site = (step + offset[0], offset[1], offset[2])
            chi, psi = state(site)
            values.extend(float(chi[j] - QUIET_CHI[j]) for j in range(3))
            values.extend(float(psi[j]) for j in range(3))
    return values


def best_gain_and_residual(before, after):
    """Fit one real gain; residual 0 would mean identical translated shape."""
    inner = lambda a, b: sum(u * v for u, v in zip(a, b))
    aa = inner(before, before)
    bb = inner(after, after)
    if aa == 0 or bb == 0:
        raise ValueError("a nonzero state is needed for a shape comparison")
    ab = inner(before, after)
    gain = ab / aa
    residual = sqrt(max(0.0, bb - 2 * gain * ab + gain * gain * aa) / bb)
    return gain, residual


def linear_high_mode_step_square(h):
    """h²ω² for the linearized psi₀ mode at native transport level 64."""
    return h * h * (19 * 19 + 2 * 64)


if __name__ == "__main__":
    for h in (0.05, 0.1):
        states = trajectory(h, 1.0, 1.0, 1.0, 10)
        print(f"h={h}, linear high-mode h2omega2={linear_high_mode_step_square(h):.5g}")
        for step in (2, 4, 6, 8, 10):
            result = sample(states, step)
            print(f"  step={step}: origin psi2={float(result['origin_psi2']):.9g}, "
                  f"front chi0={float(result['front_chi0']):.9g}, "
                  f"front psi2={float(result['front_psi2']):.9g}")
        for step in (2, 3):
            gain, residual = best_gain_and_residual(
                moving_halo(states, step), moving_halo(states, step + 1))
            print(f"  translated halo {step}->{step + 1}: "
                  f"best gain={gain:.6g}, shape residual={residual:.6g}")
