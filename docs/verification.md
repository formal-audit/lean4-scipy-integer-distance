# Verification

Use Linux x86-64 with Git, an elan installation, bubblewrap, CPython 3.14 and a TeX distribution providing pdfLaTeX, Latin Modern, amsmath, amsthm, booktabs, microtype and hyperref. Commands run from the repository root.

## Lean and independent kernels

```sh
lake exe cache get
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3 scripts/check_sync.py
```

The [toolchain](../lean-toolchain) and [manifest](../lake-manifest.json) pin the compiler and dependencies. The [audit](../scripts/Audit.lean) imports private declarations as well as public ones. It traverses their transitive axiom dependencies, allowing only `propext`, `Quot.sound` and `Classical.choice`. The [transcript](results/axioms.txt) lists Solution theorems. Only the [Challenge](../Palomar/Challenge.lean) contains deliberate proof placeholders. Comparator checks the [Solution](../Palomar/Solution.lean) against it in Lean and NanoDa. The synchronization script checks definitions, alignment with [metadata](../Palomar/formalization.yaml), result references, module coverage and local links.

## Software and paper

```sh
python3.14 -m venv .lake/replay
. .lake/replay/bin/activate
python -m pip install -r experiments/requirements.txt
bash scripts/check.sh
bash docs/paper/build.sh
```

The [reproduction suite](../scripts/check.sh) checks the pinned experiments and compares generated outputs with their recorded files. The paper build writes `.lake/paper/main.pdf` using the sources under [paper](paper/). Compare its text with the [distributed PDF](paper/main.pdf) using `pdftotext`. TeX versions can affect pagination. The reference runs used CPython 3.14.10, NumPy 2.5.5 and SciPy 1.18.1 on Linux x86-64.

## Release correspondence

SciPy 1.18.1 was read at [e4e854e](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py). The [candidate](../experiments/guard.py) requires a SHA-256 match on the installed module. The experiments use NumPy arrays with default dispatch.

| Release source | Computation | Model or observation |
| --- | --- | --- |
| [Minkowski and Euclidean](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L483-L540) | Subtract before applying weights or the norm | `delta`, `squared` for unsigned inputs and exact norms |
| [Squared Euclidean](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L577-L592) | Convert integer inputs before subtraction | Independent byte control |
| [Standardized Euclidean](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L939-L945) | Delegate with inverse variance weights | Same wrapped differences for unit variance |
| [City block](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L985-L991), [Chebyshev](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L1094-L1099) | Subtract and take absolute values in the input dtype | `directed` or `signedGap` before accumulation or maximum |
| [Mahalanobis](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L1033-L1039) | Form the signed difference before the quadratic form | Unit inverse covariance and an off-diagonal regression test |
| [Canberra](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L1190-L1202) | Convert only `v` before taking absolute values | `canberra` with exact widened arithmetic |
| [Registry](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L1635-L1654), [Euclidean entry](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L1710-L1717) | Registered type defaults to double | [pdist](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L2123-L2137) and [cdist](https://github.com/scipy/scipy/blob/e4e854eaa8f18d807cd3496028e257e36caa93cc/scipy/spatial/distance.py#L2917-L2931) recognize callable names. A lambda bypasses this conversion. |

The mathematical model uses exact arithmetic after each indicated fixed-width operation. Norm implementations, weighted alternatives, final casting and accumulation are checked experimentally where stated. Default NumPy promotion is relevant for mixed dtypes. The formal domain consists of matching channel types.

## Additional checks

```sh
python -m pip install pytest==9.2.0 hypothesis==6.177.1
python experiments/scipy_tests.py release
python experiments/scipy_tests.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python experiments/timing.py
rsvg-convert -f pdf docs/figures/palette.svg -o .lake/palette.pdf
```

[Release test run](results/scipy-tests.txt) · [Timing sample](results/timing.txt). The script injects code in the current process and restores it on exit. Run in isolation without worker threads. The release tests may skip cases depending on optional backends. The displayed figure is regenerated in SVG by [figure.py](../experiments/figure.py). The paper includes its PDF rendering.

The [main-source probe](../experiments/upstream.py) accepts `scipy/spatial/distance/_distance.py` from [2abb38d](https://github.com/scipy/scipy/blob/2abb38d46c506749707cc1f00302f8106f9c3eb9/scipy/spatial/distance/_distance.py). From an existing SciPy Git checkout named by `SCIPY_TREE`, run

```sh
git -C "$SCIPY_TREE" show 2abb38d46c506749707cc1f00302f8106f9c3eb9:scipy/spatial/distance/_distance.py > .lake/upstream_distance.py
python experiments/upstream.py .lake/upstream_distance.py | diff -u docs/results/upstream.txt -
```

The probe checks a source digest, extracts the function bodies without decorators and uses the installed release's array-namespace and promotion helpers. It exercises unweighted NumPy arrays only. It gives [source-level evidence](results/upstream.txt) independent of the release patch. A complete development build lies outside this experiment.
