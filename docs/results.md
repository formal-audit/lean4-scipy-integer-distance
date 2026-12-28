# Results and proof map

All references below refer to the [manuscript](paper/main.pdf) and [definitions](../IntegerDistance/Defs.lean). The [Challenge](../Palomar/Challenge.lean) states the targets. The [Solution](../Palomar/Solution.lean) supplies their proof terms. [Metadata](../Palomar/formalization.yaml) links theorem labels to the checks.

| Manuscript result | Lean declaration | Claim |
| --- | --- | --- |
| Channels | [`wrap`](../IntegerDistance/Channels.lean), `agreement` | Directed cycle formula and equality only for equal or antipodal inputs |
| Channels | `directed_triangle`, `distortion`, `reversal` | Oriented triangle inequality, sharp multiplicative comparison of linear and directed sums, nearest-neighbor reversal |
| Symmetry | [`reversal_identity`](../IntegerDistance/Symmetry.lean), `same_orientation` | Exact relation between the signed changes of squared Euclidean and city-block distances |
| Symmetry | `symmetric_bound`, `sharp` | Uniform bound by counting possible first coordinates, attained in dimension one for even moduli |
| Signed inputs | [`signed_linear`](../IntegerDistance/Signed.lean), `negative_canberra` | Signed folding with a negative endpoint, asymmetric denominator in the Canberra formula |
| Ordered encoding | `ordered_code`, `exact_gap` | No wrap in the ordered gap even across the signed endpoints |

## What the program does

The [release replay](results/replay.txt) checks all ordered singleton byte pairs. In unsigned Euclidean distance the wrong fraction is $127/256$, whereas the asymmetric fraction is $127/128$. An asymmetric pair can contain a correct direction. For signed bytes $16256/65536$ ordered distances are wrong despite symmetry. The [candidate](../experiments/guard.py) recovers every singleton value in this sweep.

For $b=256$, the [exact convolution](../experiments/replay.py) gives 49,538 balanced choices among $256^3$ RGB vectors for any fixed query. This enumeration and the interpretation through square roots are mathematical and computational consequences of the Lean identities. The example in the [figure](figures/palette.svg) changes just the red channel. Its linear nearest neighbor has a red value of 129. The release selects 126.

The [regression tests](../experiments/test_guard.py) cover extreme values, mixed widths, integer gaps above the binary64 precision boundary, weighting, quadratic cross terms, an unregistered callable and floating inputs. The [release suite](results/scipy-tests.txt) exercises the installed distance module. The [upstream probe](results/upstream.txt) tests source bodies using release helpers.

## Compatibility and cost

For small integers direct conversion to double is sufficient. The candidate uses unsigned ordered subtraction for homogeneous wide integer inputs. An object-array fallback for signed and unsigned combinations lacking a common integer dtype can be expensive. Wide gaps and the final norm can still round. The patch leaves `sqeuclidean` and the native pairwise kernels untouched, so they retain their conversion limit.

Widening changes the dtype of integer-valued reductions such as `cityblock` and may affect consumers expecting an integer. The wide path allocates temporaries and can cost substantially more than a single subtraction. In the [timing sample](results/timing.txt), a length-65,536 signed 64-bit Euclidean call took about 437 microseconds with the candidate and 129 with the release. The small-integer case benefited from conversion before the norm on this machine. Timing varies with memory layout, load and the linear algebra backend.
