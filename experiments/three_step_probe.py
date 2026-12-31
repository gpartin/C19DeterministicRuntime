"""Exact third-step control for the prepared native C19 cascade.

The main trajectory uses only the pinned full-force update and the initial
preparation. The optional receiver-suppressed trajectory is a diagnostic
counterfactual, not a native evolution or a proposed control mechanism.
"""

from fractions import Fraction as Q

from two_step_probe import OFFSETS, POSITIVE, advance, preparation

THIRD_SITE = (3, 0, 0)


def three_bond_weight():
    """Independent weighted route count from the origin to the third site."""
    positions = {(0, 0, 0): 1}
    for _ in range(3):
        following = {}
        for site, incoming in positions.items():
            for offset, weight in OFFSETS:
                target = tuple(site[i] + offset[i] for i in range(3))
                following[target] = following.get(target, 0) + incoming * weight
        positions = following
    return positions[THIRD_SITE]


def probe_three_step(h: Q, x: Q, y: Q, z: Q):
    initial = preparation(x, y, z)
    first = advance(initial, initial, h)
    second = advance(initial, first, h)
    third = advance(first, second, h)

    def without_receiver_psi2(site):
        chi, psi = second(site)
        if site == POSITIVE:
            return chi, (psi[0], psi[1], Q(0))
        return chi, psi

    suppressed_third = advance(first, without_receiver_psi2, h)
    actual = third(THIRD_SITE)[1]
    suppressed = suppressed_third(THIRD_SITE)[1]
    return {
        "receiver_psi2_step2": second(POSITIVE)[1][2],
        "receiver_psi0_step2": second(POSITIVE)[1][0],
        "third_psi0_step3": actual[0],
        "third_psi2_step3": actual[2],
        "third_psi0_without_receiver_psi2": suppressed[0],
        "third_psi2_without_receiver_psi2": suppressed[2],
        "receiver_psi2_contribution_to_third_psi0": actual[0] - suppressed[0],
        "receiver_psi2_contribution_to_third_psi2": actual[2] - suppressed[2],
    }


if __name__ == "__main__":
    h = Q(1, 10)
    print(f"weighted three-bond routes to {THIRD_SITE}: {three_bond_weight()}")
    for x, y, z in ((1, 1, 0), (0, 0, 0), (1, 1, 1)):
        result = probe_three_step(h, Q(x), Q(y), Q(z))
        print(f"x={x}, y={y}, z={z}")
        for key, value in result.items():
            print(f"  {key}: {float(value):.12g}")
        if z == 0:
            print(f"  exact third_psi0_step3: {result['third_psi0_step3']}")
