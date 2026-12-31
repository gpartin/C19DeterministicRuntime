"""Controls for the longer native trace and its numerical approximation."""

from fractions import Fraction as Q
from math import isclose
import unittest

from native_recurrence_probe import (linear_high_mode_step_square,
                                     sample, trajectory)


class NativeRecurrenceTests(unittest.TestCase):
    def test_float_trace_matches_exact_prefix(self):
        for h in (Q(1, 20), Q(1, 10)):
            exact = trajectory(h, Q(1), Q(1), Q(1), 5)
            approximate = trajectory(float(h), 1.0, 1.0, 1.0, 5)
            for step in range(1, 6):
                for key, value in sample(exact, step).items():
                    with self.subTest(h=h, step=step, component=key):
                        self.assertTrue(isclose(
                            float(value), float(sample(approximate, step)[key]),
                            rel_tol=1e-11, abs_tol=1e-24))

    def test_exact_front_fades_through_fifth_step(self):
        states = trajectory(Q(1, 10), Q(1), Q(1), Q(1), 5)
        front = [abs(sample(states, step)["front_psi2"])
                 for step in range(2, 6)]
        self.assertTrue(all(left > right > 0
                            for left, right in zip(front, front[1:])))

    def test_exact_local_vector_is_not_a_scaled_copy(self):
        states = trajectory(Q(1, 10), Q(1), Q(1), Q(1), 3)
        second = sample(states, 2)
        third = sample(states, 3)
        self.assertNotEqual(
            third["front_chi0"] * second["front_psi0"],
            third["front_psi0"] * second["front_chi0"])

    def test_linear_high_mode_step_guard(self):
        self.assertLess(linear_high_mode_step_square(Q(1, 20)), 4)
        self.assertGreater(linear_high_mode_step_square(Q(1, 10)), 4)


if __name__ == "__main__":
    unittest.main()
