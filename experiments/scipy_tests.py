"""Run SciPy's installed distance tests against either policy."""

from contextlib import nullcontext
import sys
import pytest
from guard import guarded

if __name__ == "__main__":
    args = [
        "-q", "--disable-warnings", "-p", "no:cacheprovider",
        "--pyargs", "scipy.spatial.tests.test_distance",
    ]
    with (nullcontext() if sys.argv[1:] == ["release"] else guarded()):
        raise SystemExit(pytest.main(args))
