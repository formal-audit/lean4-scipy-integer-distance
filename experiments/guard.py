"""Reference fix for integer arrays in the SciPy 1.18.1 vector functions."""

from contextlib import contextmanager, ExitStack
from hashlib import sha256
from inspect import getsource
from unittest.mock import patch

import numpy as np
from scipy.spatial import distance


DIGEST = "e0cd0871d483a355eaf656ee0849e6579af45f579f33ec4ca326df2626b3f196"


def _integer_pair(u, v):
    return u.dtype.kind in "iu" and v.dtype.kind in "iu"


def difference(u, v):
    """Form the integer gap before any inexact conversion to binary64."""
    if not _integer_pair(u, v):
        return u - v
    if max(u.itemsize, v.itemsize) < 8:
        return u.astype(np.float64) - v.astype(np.float64)
    dtype = np.result_type(u, v)
    if dtype.kind == "f":  # Signed and unsigned without a common integer dtype.
        return (u.astype(object) - v.astype(object)).astype(np.float64)
    a, b = u.astype(np.uint64), v.astype(np.uint64)
    if dtype.kind == "i":
        a += np.uint64(1 << 63)
        b += np.uint64(1 << 63)
    gap = (np.maximum(a, b) - np.minimum(a, b)).astype(np.float64)
    return np.where(a < b, -gap, gap)


def canberra_terms(u, v):
    if _integer_pair(u, v):
        return (abs(difference(u, v)), abs(u.astype(np.float64)),
                abs(v.astype(np.float64)))
    v = v.astype(np.float64, copy=False)
    return abs(u - v), abs(u.astype(np.float64) if u.dtype.kind == "i" else u), abs(v)


@contextmanager
def guarded():
    """Run the release with local substitutions, in a single-threaded process."""
    if sha256(getsource(distance).encode()).hexdigest() != DIGEST:
        raise RuntimeError("Expected SciPy 1.18.1 distance.py")
    with ExitStack() as stack:
        stack.enter_context(patch.object(distance, "_wide_difference", difference, create=True))
        stack.enter_context(patch.object(distance, "_terms", canberra_terms, create=True))
        for name in ("minkowski", "cityblock", "chebyshev", "mahalanobis", "canberra"):
            fn = getattr(distance, name)
            source = getsource(fn)
            if name == "canberra":
                source = source.replace("_validate_vector(v, dtype=np.float64)",
                                        "_validate_vector(v)")
                target = "abs_uv = abs(u - v)\n        abs_u = abs(u)\n        abs_v = abs(v)"
                assert source.count(target) == 1
                source = source.replace(target, "abs_uv, abs_u, abs_v = _terms(u, v)")
            else:
                header, body = source.rsplit('"""', 1)
                assert "u - v" in body
                source = header + '"""' + body.replace("u - v", "_wide_difference(u, v)")
            changes = {}
            exec(compile(source, "<integer vector distances>", "exec"), changes)
            stack.callback(setattr, fn, "__code__", fn.__code__)
            fn.__code__ = changes[name].__code__
        yield
