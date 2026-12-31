"""Exact local-state handoff diagnostic for the native C19 third step.

The reference trajectory has no writes after its initial preparation. Each
copied-patch trajectory is a separate diagnostic intervention: it transplants
selected states from both time layers into a quiet lattice. It does not claim
that the substrate naturally resets the surrounding sites.
"""

from dataclasses import dataclass
from fractions import Fraction as Q

from two_step_probe import OFFSETS, POSITIVE, advance, preparation
from three_step_probe import THIRD_SITE

QUIET = ((Q(0), Q(0), Q(19)), (Q(0), Q(0), Q(0)))
SIDE_SITES = frozenset(
    {(2, 0, 0), (2, -1, 0), (2, 1, 0), (2, 0, -1), (2, 0, 1)}
)
SIX_SITE_PATCH = SIDE_SITES | {THIRD_SITE}
FULL_HALO = {THIRD_SITE} | {
    tuple(THIRD_SITE[i] + offset[i] for i in range(3))
    for offset, _ in OFFSETS
}
FOURTH_SITE = (4, 0, 0)


@dataclass(frozen=True)
class TwoLayerPatch:
    """An explicit finite record of chi and psi on two consecutive layers."""

    sites: tuple
    old_values: tuple
    now_values: tuple


def encode_patch(first, second, sites):
    ordered = tuple(sorted(sites))
    return TwoLayerPatch(
        ordered,
        tuple(first(site) for site in ordered),
        tuple(second(site) for site in ordered),
    )


def copied_patch_output(h, patch: TwoLayerPatch):
    old_values = dict(zip(patch.sites, patch.old_values))
    now_values = dict(zip(patch.sites, patch.now_values))

    def old(site):
        return old_values.get(site, QUIET)

    def now(site):
        return now_values.get(site, QUIET)

    return advance(old, now, h)(THIRD_SITE)


def probe_local_state(h: Q, x: Q, y: Q, z: Q):
    initial = preparation(x, y, z)
    first = advance(initial, initial, h)
    second = advance(initial, first, h)
    native = advance(first, second, h)(THIRD_SITE)
    return {
        "native": native,
        "middle_site_only": copied_patch_output(
            h, encode_patch(first, second, {POSITIVE})
        ),
        "five_side_sites": copied_patch_output(
            h, encode_patch(first, second, SIDE_SITES)
        ),
        "six_site_patch": copied_patch_output(
            h, encode_patch(first, second, SIX_SITE_PATCH)
        ),
        "full_halo": copied_patch_output(
            h, encode_patch(first, second, FULL_HALO)
        ),
    }


def native_front_trace(h: Q, x: Q, y: Q, z: Q):
    """Track the untouched wavefront at distances two, three, and four."""
    initial = preparation(x, y, z)
    first = advance(initial, initial, h)
    second = advance(initial, first, h)
    third = advance(first, second, h)
    fourth = advance(second, third, h)
    return (
        second(POSITIVE),
        third(THIRD_SITE),
        fourth(FOURTH_SITE),
    )


if __name__ == "__main__":
    print(f"middle site: {POSITIVE}; six-site patch: {sorted(SIX_SITE_PATCH)}")
    result = probe_local_state(Q(1, 10), Q(1), Q(1), Q(1))
    for name, (chi, psi) in result.items():
        print(f"{name}: chi0={float(chi[0]):.12g}, "
              f"psi0={float(psi[0]):.12g}, psi2={float(psi[2]):.12g}")
    for site, state in zip((POSITIVE, THIRD_SITE, FOURTH_SITE),
                           native_front_trace(Q(1, 10), Q(1), Q(1), Q(1))):
        print(f"native front {site}: psi2={float(state[1][2]):.12g}")
