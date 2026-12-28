"""Argument order, metric dispatch, exact counts and integer controls."""

import numpy as np
import scipy
from scipy.spatial import distance as d

from guard import guarded


def singleton(a, b, dtype):
    x, y = np.array([a], dtype), np.array([b], dtype)
    print(f"{dtype.__name__}  {a}  {b}  exact gap {abs(a-b)}")
    names = ("euclidean", "minkowski", "cityblock", "chebyshev", "sqeuclidean",
             "seuclidean", "mahalanobis", "canberra")
    args = {"seuclidean": ([1.],), "mahalanobis": ([[1.]],)}
    for name in names:
        f = getattr(d, name)
        extra = args.get(name, ())
        print(f"  {name:14s} {f(x,y,*extra):.8g}  {f(y,x,*extra):.8g}")


def controls():
    u = np.array([0], np.uint8)
    v = u + 1
    for tag, metric in (("string", "euclidean"), ("function", d.euclidean),
                        ("wrapper", lambda x, y: d.euclidean(x, y))):
        print(f"  {tag:10s} cdist {d.cdist([u],[v],metric)[0,0]:g}"
              f"  pdist {d.pdist([u,v],metric)[0]:g}")
    source = np.array([128, 128, 128], dtype=np.uint8)
    palette = np.array([[129, 128, 128], [126, 128, 128]], dtype=np.uint8)
    dist = d.euclidean(source, palette)
    print("  RGB distances", dist.tolist(), "chosen red", palette[dist.argmin(), 0])
    doubled = np.stack([source, source])
    ref = [sum((int(i)-int(j))**2 for i, j in zip(x, y))
           for x, y in zip(doubled, palette)]
    print("  exact RGB squared distances", ref)


def enumerate_bytes():
    for dtype in (np.int8, np.uint8):
        bounds = np.iinfo(dtype)
        x = np.arange(int(bounds.min), int(bounds.max)+1, dtype=dtype)
        u, v = x[:, None, None], x[None, :, None]
        calc = d.euclidean(u, v)
        exact = abs(x.astype(int)[:, None] - x.astype(int)[None, :])
        print(f"  {dtype.__name__} pairs {calc.size}  incorrect {np.sum(calc != exact)}"
              f"  asymmetric {np.sum(calc != calc.T)}")


def counts(b):
    frequencies = [0]*(2*b-1)
    for y in range(b):
        frequencies[(-y) % b - y + b - 1] += 1
    counts = np.array([1], dtype=object)
    for n in range(1, 5):
        counts = np.convolve(counts, np.array(frequencies, dtype=object))
        assert counts.sum() == b**n
        print(f"  d={n}  balanced {counts[len(counts)//2]}/{b**n}")


if __name__ == "__main__":
    print("NumPy", np.__version__, "SciPy", scipy.__version__)
    print("Release: forward and reverse")
    singleton(0, 1, np.uint8)
    singleton(127, -1, np.int8)
    singleton(-128, 127, np.int8)
    controls()
    enumerate_bytes()
    print("Counting model at b=256")
    counts(256)
    print("Equal after conversion?", float(2**53) == float(2**53+1))
    print("Candidate: forward and reverse")
    with guarded():
        singleton(0, 1, np.uint8)
        singleton(-128, 127, np.int8)
        singleton(2**53, 2**53+1, np.uint64)
        controls()
        enumerate_bytes()
