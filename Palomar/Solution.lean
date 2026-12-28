module

public import IntegerDistance

@[expose] public section

open IntegerDistance
namespace IntegerDistanceChallenge

theorem wrap {b : ℕ} (x y : Fin b) :
    delta x y = if y ≤ x then gap x y else (b : ℤ) - gap x y :=
  @IntegerDistance.wrap b x y

theorem agreement {b : ℕ} (x y : Fin b) :
    delta x y = delta y x ↔ x = y ∨ 2 * gap x y = b :=
  @IntegerDistance.agreement b x y

theorem directed_triangle {b : ℕ} (x y z : Fin b) :
    delta x z ≤ delta x y + delta y z :=
  @IntegerDistance.directed_triangle b x y z

theorem distortion {b d : ℕ} (x y : Vec b d) :
    directed x y ≤ ((b : ℤ)-1)*linear x y ∧ linear x y ≤ ((b : ℤ)-1)*directed x y :=
  @IntegerDistance.distortion b d x y

theorem reversal {b : ℕ} (x y z : Fin b) (hxy : y.val = x.val + 1)
    (hz : z.val + 2 ≤ x.val) :
    gap x y < gap x z ∧ delta x z < delta x y ∧ delta x y = (b : ℤ)-1 :=
  @IntegerDistance.reversal b x y z hxy hz

theorem reversal_identity {b d : ℕ} (x y : Vec b d) :
    squared x y - squared y x = (b:ℤ) * (directed x y - directed y x) :=
  @IntegerDistance.reversal_identity b d x y

theorem same_orientation {b d : ℕ} (x y : Vec b (d+1)) :
    (squared x y = squared y x ↔ directed x y = directed y x) ∧
    (squared x y < squared y x ↔ directed x y < directed y x) :=
  @IntegerDistance.same_orientation b d x y

theorem symmetric_bound {b d : ℕ} (x : Vec b (d+1)) :
    Fintype.card (agrees x) ≤ 2 * b^d :=
  @IntegerDistance.symmetric_bound b d x

theorem sharp (k : ℕ) (hk : 0 < k) (x : Vec (2*k) 1) :
    Fintype.card (agrees x) = 2 :=
  @IntegerDistance.sharp k hk x

theorem signed_linear (k x y : ℤ) (hk : 0 < k) (hx : -k ≤ x) (hX : x < k)
    (hy : -k ≤ y) (hY : y < k) :
    signedGap k x y =
      if |x-y| < k then |x-y| else if |x-y| = k then -k else 2*k-|x-y| :=
  @IntegerDistance.signed_linear k x y hk hx hX hy hY

theorem negative_canberra (k : ℤ) (hk : 0 < k) :
    canberra k (-k) (k-1) = -((2*k-1:ℤ):ℚ) ∧ canberra k (k-1) (-k) = 1 :=
  @IntegerDistance.negative_canberra k hk

theorem ordered_code (b o z : ℤ) (hl : -o ≤ z) (hu : z < b-o) :
    code b o z = z+o :=
  @IntegerDistance.ordered_code b o z hl hu

theorem exact_gap (b o x y : ℤ) (hx : -o ≤ x) (hX : x < b-o)
    (hy : -o ≤ y) (hY : y < b-o) :
    robust b o x y = |x-y| :=
  @IntegerDistance.exact_gap b o x y hx hX hy hY

end IntegerDistanceChallenge
