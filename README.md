# When a byte distance depends on argument order

The nearest palette color can depend on which argument holds the query. In SciPy 1.18.1, increasing a byte channel by one can cost 255. Decreasing it by two costs 2.

[Paper](docs/paper/main.pdf) · [Lean results](docs/results.md) · [Verification](docs/verification.md) · [Prior reports](docs/prior-work.md) · [Reference correction](experiments/guard.py)

```python
import numpy as np
from scipy.spatial import distance

u = np.array([0], np.uint8)
v = np.array([1], np.uint8)
print(distance.euclidean(u, v), distance.euclidean(v, u))  # 255.0 1.0
print(distance.cdist([u], [v], "euclidean"))              # [[1.]]

x = np.array([-128], np.int8)
y = np.array([127], np.int8)
print(distance.canberra(x, y), distance.canberra(y, x))    # -255.0 1.0
```

## Prior work

[Issue 9961](https://github.com/scipy/scipy/issues/9961) documents the unsigned symptom. [Upstream main](https://github.com/scipy/scipy/blob/2abb38d46c506749707cc1f00302f8106f9c3eb9/scipy/spatial/distance/_distance.py#L416-L432) promotes before subtraction. The [source probe](docs/results/upstream.txt) recovers the byte distances. Wide integers require more care because casting adjacent values above $2^{53}$ to binary64 can erase the gap. The proofs quantify how often reversal is visible and give an integer encoding that preserves the gap. See the [release history and directed-distance literature](docs/prior-work.md).

![Nearest palette entry under linear and modular distances](docs/figures/palette.svg)

The [release](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L483-L501) subtracts vectors before the norm can widen their elements. For unsigned inputs this measures directed travel on a cycle. For signed inputs the difference folds, and taking the absolute value at the most negative integer can produce a negative result.

## How often does reversal matter?

Fix any vector of positive dimension and choose another uniformly among byte vectors of that dimension. In the exact model of the release's unsigned differences, **at most 1/128** of second vectors give the same Euclidean distance in both orders. The bound is sharp in one channel. The direction of the error under reversal is identical for city-block and Euclidean distance. These statements precede final floating-point rounding. No assumption about user data enters the count.

The [replay](docs/results/replay.txt) checks every singleton byte pair against integer arithmetic and counts balanced vectors by exact convolution. The [Lean proofs](IntegerDistance.lean) cover arbitrary moduli, the sharp bound, the signed absolute value and an order-preserving encoding. Python experiments connect that model to the release. The [candidate](experiments/guard.py) keeps wide gaps distinct until conversion and passes the [installed distance tests](docs/results/scipy-tests.txt).

## Check locally

```sh
lake exe cache get
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3.14 -m pip install -r experiments/requirements.txt
bash scripts/check.sh
bash docs/paper/build.sh
```

Use a Python 3.14 environment for the scripts. See the [verification guide](docs/verification.md) for platform details and the upstream probe. The [Challenge](Palomar/Challenge.lean) and [Solution](Palomar/Solution.lean) share the [definitions](IntegerDistance/Defs.lean).

[Credits](docs/CREDITS.md) · [License](LICENSE)
