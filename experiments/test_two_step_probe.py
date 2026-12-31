"""Independent exact formula controls for the full two-step force replay."""

from fractions import Fraction as Q
import unittest

from two_step_probe import probe, two_bond_paths


class TwoStepProbeTests(unittest.TestCase):
    def test_native_two_bond_routes(self):
        paths = two_bond_paths()
        self.assertEqual(len(paths), 5)
        self.assertEqual(sorted(weight for _, weight in paths), [1, 1, 1, 1, 4])

    def test_boolean_truth_table_and_reflected_receiver(self):
        h = Q(1, 10)
        for x in (0, 1):
            for y in (0, 1):
                with self.subTest(x=x, y=y):
                    result = probe(h, Q(x), Q(y), Q(1))
                    self.assertEqual(result["first_product"], Q(-4, 19)*h*h*x*y)
                    # The prepared +2 receiver also springs into the +1 chi site.
                    self.assertEqual(result["first_chi"], 4*h*h*(x+1))
                    self.assertEqual(result["negative_output"],
                                     -result["positive_output"])
                    self.assertEqual(result["positive_output"] != 0, bool(x and y))

    def test_second_native_step_uses_live_receiver_chi(self):
        h = Q(1, 10)
        for x, y, z in ((2, 3, 1), (-2, 3, 1), (2, 3, 0)):
            with self.subTest(x=x, y=y, z=z):
                result = probe(h, Q(x), Q(y), Q(z))
                live = Q(z)*(1-h*h*(48+Q(3*z**10, 19**8)))
                expected = Q(32, 19**2)*h**4*x*y*live
                self.assertEqual(result["positive_live_chi"], live)
                self.assertEqual(result["positive_output"], expected)


if __name__ == "__main__":
    unittest.main()
