"""Exact local-state sufficiency controls for the prepared third step."""

from fractions import Fraction as Q
import unittest

from local_state_port_probe import (FULL_HALO, SIX_SITE_PATCH,
                                    native_front_trace, probe_local_state)


class LocalStatePortTests(unittest.TestCase):
    def test_port_footprints(self):
        self.assertEqual(len(SIX_SITE_PATCH), 6)
        self.assertEqual(len(FULL_HALO), 19)

    def test_single_site_misses_half_the_unprepared_front(self):
        result = probe_local_state(Q(1, 10), Q(1), Q(1), Q(0))
        self.assertEqual(result["native"][1][0], Q(-4, 296875))
        self.assertEqual(result["middle_site_only"][1][0],
                         result["native"][1][0] / 2)

    def test_full_halo_reproduces_both_fields(self):
        for h in (Q(1, 20), Q(1, 10), Q(1, 5)):
            for x, y, z in ((1, 1, 0), (1, 1, 1), (2, 3, 1), (-2, 3, -1)):
                with self.subTest(h=h, x=x, y=y, z=z):
                    result = probe_local_state(h, Q(x), Q(y), Q(z))
                    self.assertEqual(result["full_halo"], result["native"])
                    self.assertEqual(result["six_site_patch"][1],
                                     result["native"][1])

    def test_third_component_needs_target_site_as_well_as_side_sites(self):
        result = probe_local_state(Q(1, 10), Q(1), Q(1), Q(1))
        self.assertEqual(result["middle_site_only"][1][2], 0)
        self.assertEqual(result["five_side_sites"][1][2], 0)
        self.assertNotEqual(result["native"][1][2], 0)
        self.assertEqual(result["six_site_patch"][1][2], result["native"][1][2])
        self.assertNotEqual(result["middle_site_only"][1][0],
                            result["native"][1][0])
        self.assertNotEqual(result["six_site_patch"][0], result["native"][0])

    def test_untouched_front_attenuates_and_changes_shape(self):
        second, third, fourth = native_front_trace(Q(1, 10), Q(1), Q(1), Q(1))
        self.assertGreater(abs(second[1][2]), abs(third[1][2]))
        self.assertGreater(abs(third[1][2]), abs(fourth[1][2]))
        self.assertNotEqual(third[1][0] / second[1][0],
                            third[1][2] / second[1][2])


if __name__ == "__main__":
    unittest.main()
