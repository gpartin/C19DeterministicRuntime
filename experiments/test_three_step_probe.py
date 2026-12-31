"""Exact controls for direct third-step chaining under native evolution."""

from fractions import Fraction as Q
import unittest

from three_step_probe import probe_three_step, three_bond_weight


class ThreeStepProbeTests(unittest.TestCase):
    def test_native_three_bond_weight(self):
        self.assertEqual(three_bond_weight(), 32)

    def test_zero_intermediate_psi2_does_not_zero_third_psi0(self):
        h = Q(1, 10)
        active = probe_three_step(h, Q(1), Q(1), Q(0))
        quiet = probe_three_step(h, Q(0), Q(0), Q(0))
        self.assertEqual(active["receiver_psi2_step2"], 0)
        self.assertEqual(quiet["receiver_psi2_step2"], 0)
        self.assertEqual(active["third_psi0_step3"], Q(-4, 296875))
        self.assertEqual(quiet["third_psi0_step3"], 0)

    def test_zero_receiver_front_formula_across_inputs(self):
        # An observed exact identity for this preparation, tested across
        # step sizes and signed inputs; not yet a Lean theorem.
        for h in (Q(1, 20), Q(1, 10), Q(1, 5)):
            for x, y in ((1, 1), (2, 3), (-2, 3), (0, 3)):
                with self.subTest(h=h, x=x, y=y):
                    result = probe_three_step(h, Q(x), Q(y), Q(0))
                    self.assertEqual(result["receiver_psi2_step2"], 0)
                    self.assertEqual(result["third_psi0_step3"],
                                     -Q(256, 19) * h**6 * x * y)

    def test_receiver_psi2_is_tiny_part_of_third_output(self):
        result = probe_three_step(Q(1, 10), Q(1), Q(1), Q(1))
        for component in ("psi0", "psi2"):
            actual = result[f"third_{component}_step3"]
            direct = result[f"receiver_psi2_contribution_to_third_{component}"]
            self.assertNotEqual(actual, 0)
            self.assertNotEqual(direct, 0)
            self.assertLess(abs(direct / actual), Q(1, 1000))
            self.assertLess(actual * direct, 0)


if __name__ == "__main__":
    unittest.main()
