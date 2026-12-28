"""Local median call times on matching one-dimensional NumPy arrays."""

import statistics
import timeit

import numpy as np
from scipy.spatial.distance import euclidean

from guard import guarded


def sample(x, y):
    trials = max(10, 30000 // x.size)
    values = timeit.repeat(lambda: euclidean(x, y), repeat=9, number=trials)
    return statistics.median(values)*1e6/trials


if __name__ == "__main__":
    print("dtype length release_us candidate_us")
    for dtype in (np.uint8, np.int64, np.float64):
        for n in (3, 65536):
            x = (np.arange(n) % 200).astype(dtype)
            y = x + 1
            before = sample(x, y)
            with guarded():
                after = sample(x, y)
            print(dtype.__name__, n, f"{before:.2f}", f"{after:.2f}")
