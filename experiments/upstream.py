"""Replay unweighted vector function bodies from a pinned source checkout.

The runtime helpers are those of the reference installation. This source probe
does not build or exercise the complete development distribution.
"""

import ast
from hashlib import sha256
from pathlib import Path
import sys

import numpy as np
from scipy._lib._array_api import array_namespace, xp_promote


DIGEST = "f072489ae84f41fd441a8f1fa8d6d3d756be69117c7c9e1540c703a550ef73c2"


def load(path):
    data = Path(path).read_bytes()
    if sha256(data).hexdigest() != DIGEST:
        raise RuntimeError("Expected scipy/spatial/distance/_distance.py at 2abb38d")
    env = {"np": np, "array_namespace": array_namespace, "xp_promote": xp_promote}
    for node in ast.parse(data).body:
        if isinstance(node, ast.FunctionDef) and node.name in {
                "minkowski", "euclidean", "cityblock", "chebyshev", "canberra"}:
            node.decorator_list = []
            exec(compile(ast.Module([node], []), "<upstream>", "exec"), env)
    return env


if __name__ == "__main__":
    funcs = load(sys.argv[1])
    for dtype, a, b in [(np.uint8, 0, 1), (np.int8, -128, 127),
                        (np.uint64, 2**53, 2**53+1)]:
        u, v = np.array([a], dtype), np.array([b], dtype)
        print(dtype.__name__, a, b)
        for name in ("euclidean", "cityblock", "chebyshev", "canberra"):
            f = funcs[name]
            print(f"  {name:12s} {f(u,v):.8g} {f(v,u):.8g}")
