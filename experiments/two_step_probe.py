"""Exact two-step prepared cascade under pinned C19Core V3.7 equations.

Source definitions: C19Core@49a92eebe11889fa9c152906d7bf5aa3e10b93ff,
Geometry.lean, Compatibility/Infinite.lean, Extensions/InfiniteDynamics.lean.
This is a diagnostic translation, not a Lean theorem or a composable gate.
"""

from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
import argparse

ZERO = Q(0)
ONE = Q(1)
ORIGIN = (0, 0, 0)
POSITIVE = (2, 0, 0)
NEGATIVE = (-2, 0, 0)
OFFSETS = tuple(
    (offset, 2 if sum(a * a for a in offset) == 1 else 1)
    for offset in product((-1, 0, 1), repeat=3)
    if sum(a * a for a in offset) in (1, 2)
)
assert len(OFFSETS) == 18 and sum(weight for _, weight in OFFSETS) == 24


def two_bond_paths(source=ORIGIN, receiver=POSITIVE):
    """Enumerate native directed two-bond routes without field evolution."""
    weights = dict(OFFSETS)
    paths = []
    for offset, first_weight in OFFSETS:
        middle = tuple(a+b for a, b in zip(source, offset))
        second_offset = tuple(a-b for a, b in zip(receiver, middle))
        if second_offset in weights:
            paths.append((middle, first_weight * weights[second_offset]))
    return tuple(paths)


def add(a, b):
    return tuple(u + v for u, v in zip(a, b))


def scale(a, factor):
    return tuple(factor * u for u in a)


def wedge(c, p):
    return (c[0]*p[1]-c[1]*p[0], c[0]*p[2]-c[2]*p[0],
            c[1]*p[2]-c[2]*p[1])


def adj(c, w):
    return (-c[1]*w[0]-c[2]*w[1], c[0]*w[0]-c[2]*w[2],
            c[0]*w[1]+c[1]*w[2])


def lap(field, site):
    center = field(site)
    total = (ZERO, ZERO, ZERO)
    for offset, weight in OFFSETS:
        neighbor = field(tuple(a+b for a, b in zip(site, offset)))
        total = add(total, scale(tuple(a-b for a, b in zip(center, neighbor)), weight))
    return total


def density(v):
    return sum(a*a for a in v)


def force(state, site):
    c, p = state(site)
    area_lap = lap(lambda s: wedge(*state(s)), site)
    chi_lap = lap(lambda s: state(s)[0], site)
    c_density, p_density = density(c), density(p)
    grad_p = add(scale(p, c_density + p_density),
                 scale(adj(c, area_lap), Q(2, 19**2)))
    well = 3 * (c_density - 19**2)**5 / 19**8
    grad_c = add(add(scale(c, p_density + well),
                     scale(adj(p, area_lap), Q(-2, 19**2))),
                 scale(chi_lap, 2))
    return grad_c, grad_p


def preparation(x, y, z):
    @lru_cache(None)
    def state(site):
        chi0 = x if site == ORIGIN else z if site == POSITIVE else -z if site == NEGATIVE else ZERO
        psi2 = y if site == ORIGIN else ZERO
        return (chi0, ZERO, Q(19)), (ZERO, ZERO, psi2)
    return state


def advance(old, now, h):
    @lru_cache(None)
    def next_state(site):
        old_c, old_p = old(site)
        now_c, now_p = now(site)
        grad_c, grad_p = force(now, site)
        return (tuple(2*a-b-h*h*g for a, b, g in zip(now_c, old_c, grad_c)),
                tuple(2*a-b-h*h*g for a, b, g in zip(now_p, old_p, grad_p)))
    return next_state


def probe(h, x, y, z):
    initial = preparation(x, y, z)
    first = advance(initial, initial, h)
    second = advance(initial, first, h)
    return {
        "first_product": first((1, 0, 0))[1][0],
        "first_chi": first((1, 0, 0))[0][0],
        "positive_output": second(POSITIVE)[1][2],
        "negative_output": second(NEGATIVE)[1][2],
        "positive_live_chi": first(POSITIVE)[0][0],
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--h", type=Q, default=Q(1, 10))
    parser.add_argument("--x", type=Q, default=Q(1))
    parser.add_argument("--y", type=Q, default=Q(1))
    parser.add_argument("--z", type=Q, default=Q(1))
    args = parser.parse_args()
    result = probe(args.h, args.x, args.y, args.z)
    for key, value in result.items():
        print(f"{key}={value} ({float(value):.9g})")
