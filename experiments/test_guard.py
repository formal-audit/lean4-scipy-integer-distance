"""Check against Python integers and exercise the public release calls."""

from itertools import product
from math import dist
import unittest

import numpy as np
from scipy.spatial import distance as d

from guard import difference, guarded


class TestChannels(unittest.TestCase):
    def test_exhaustive(self):
        for dtype in (np.uint8, np.int8):
            x = np.arange(256).astype(dtype)
            a, b = x[:, None, None], x[None, :, None]
            expected = np.array([[int(i)-int(j) for j in x] for i in x])
            if dtype == np.uint8:
                wrapped = expected % 256
            else:
                wrapped = abs((expected + 128) % 256 - 128)
            np.testing.assert_array_equal(d.euclidean(a, b), wrapped)
            with guarded():
                np.testing.assert_array_equal(difference(a, b)[..., 0], expected)
                np.testing.assert_array_equal(d.euclidean(a, b), abs(expected))
            np.testing.assert_array_equal(d.euclidean(a, b), wrapped)

    def test_endpoints(self):
        types = (np.uint8, np.int8, np.uint32, np.int32, np.uint64, np.int64)

        def probes(dtype):
            lo, hi = np.iinfo(dtype).min, np.iinfo(dtype).max
            return np.array([lo, lo+1, 0, hi-1, hi], dtype)

        for du, dv in product(types, repeat=2):
            x, y = probes(du), probes(dv)
            expected = [[float(int(i)-int(j)) for j in y] for i in x]
            np.testing.assert_array_equal(difference(x[:, None], y), expected)

    def test_signed_extrema(self):
        a, b = np.array([-128], np.int8), np.array([127], np.int8)
        self.assertEqual(d.canberra(a, b), -255)
        self.assertEqual(d.canberra(b, a), 1)
        self.assertEqual(d.cityblock(a, a*0), -128)
        with guarded():
            self.assertEqual(d.canberra(a, b), 1)
            self.assertEqual(d.canberra(b, a), 1)
            self.assertEqual(d.canberra(a, b.astype(float)), 1)
            self.assertEqual(d.canberra(a*0, a*0), 0)
            self.assertEqual(d.cityblock(a, a*0), 128)
            self.assertEqual(d.chebyshev(a, a*0), 128)
            self.assertEqual(d.euclidean(a, b), 255)

    def test_weights_and_direction(self):
        a, b = np.array([[5, 1], [1, 4]], np.uint8)
        self.assertNotEqual(d.euclidean(a, b), dist(map(int, a), map(int, b)))
        with guarded():
            self.assertEqual(d.euclidean(a, b), 5)
            self.assertEqual(d.euclidean(a, b, w=[1, 0]), 4)
            self.assertEqual(d.cityblock(a, b, w=[2, 3]), 17)
            self.assertEqual(d.chebyshev(a, b, w=[0, 1]), 3)
            self.assertEqual(d.seuclidean(a, b, V=[1, 1]), 5)
            self.assertAlmostEqual(d.mahalanobis(a, b, [[2, 1], [1, 2]]), np.sqrt(26))
            self.assertEqual(d.cdist([a], [b], lambda u, v: d.euclidean(u, v))[0, 0], 5)
            with self.assertRaises(ValueError):
                d.euclidean(a, b, w=[1, -1])

    def test_large_adjacent(self):
        for dtype in (np.int64, np.uint64):
            x = np.array([2**53], dtype)
            with guarded():
                self.assertEqual(d.euclidean(x, x+1), 1)
                self.assertEqual(d.canberra(x, x+1), 2**-54)
                self.assertEqual(d.sqeuclidean(x, x+1), 0)

    def test_float_path(self):
        u = np.array([-3.5, 1], np.float32)
        v = np.array([0.5, -2], np.float32)
        funcs = (d.euclidean, d.minkowski, d.chebyshev, d.canberra, d.cityblock)
        original = [f(u, v) for f in funcs]
        with guarded():
            self.assertEqual([f(u, v) for f in funcs], original)


if __name__ == "__main__":
    unittest.main()
