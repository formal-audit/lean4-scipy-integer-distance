module

public import Mathlib.Data.Fintype.BigOperators
public import Mathlib.Data.Rat.Cast.Order

/-! Linear distances, modular subtraction and a widening rule for integer channels. -/

@[expose] public section

namespace IntegerDistance

abbrev Vec (b d : ℕ) := Fin d → Fin b

def gap {b : ℕ} (x y : Fin b) : ℤ := |(x.val : ℤ)-y.val|

def delta {b : ℕ} (x y : Fin b) : ℤ := ((x.val : ℤ)-y.val) % b

def linear {b d : ℕ} (x y : Vec b d) : ℤ := ∑ i, gap (x i) (y i)

def directed {b d : ℕ} (x y : Vec b d) : ℤ := ∑ i, delta (x i) (y i)

def squared {b d : ℕ} (x y : Vec b d) : ℤ := ∑ i, delta (x i) (y i) ^ 2

abbrev agrees {b d : ℕ} (x : Vec b d) := {y : Vec b d // directed x y = directed y x}

/-- Two's-complement reduction with half-width k. -/
def signed (k z : ℤ) := (z+k) % (2*k) - k

def narrowAbs (k z : ℤ) := signed k |z|

def signedGap (k x y : ℤ) := narrowAbs k (signed k (x-y))

/-- In the Canberra denominator the first operand retains its signed integer dtype. -/
def canberra (k x y : ℤ) : ℚ :=
  (|x-y| : ℤ) / ((narrowAbs k x : ℚ) + (|y| : ℤ))

/-- Encode the interval [-o,b-o) in unsigned order before finding the gap. -/
def code (b o z : ℤ) := (z % b + o) % b

def robust (b o x y : ℤ) :=
  let u := code b o x
  let v := code b o y
  (max u v - min u v) % b

end IntegerDistance

open IntegerDistance
namespace IntegerDistanceChallenge

theorem wrap {b : ℕ} (x y : Fin b) :
    delta x y = if y ≤ x then gap x y else (b : ℤ) - gap x y := by sorry

theorem agreement {b : ℕ} (x y : Fin b) :
    delta x y = delta y x ↔ x = y ∨ 2 * gap x y = b := by sorry

theorem directed_triangle {b : ℕ} (x y z : Fin b) :
    delta x z ≤ delta x y + delta y z := by sorry

theorem distortion {b d : ℕ} (x y : Vec b d) :
    directed x y ≤ ((b : ℤ)-1)*linear x y ∧ linear x y ≤ ((b : ℤ)-1)*directed x y := by sorry

theorem reversal {b : ℕ} (x y z : Fin b) (hxy : y.val = x.val + 1)
    (hz : z.val + 2 ≤ x.val) :
    gap x y < gap x z ∧ delta x z < delta x y ∧ delta x y = (b : ℤ)-1 := by sorry

theorem reversal_identity {b d : ℕ} (x y : Vec b d) :
    squared x y - squared y x = (b:ℤ) * (directed x y - directed y x) := by sorry

theorem same_orientation {b d : ℕ} (x y : Vec b (d+1)) :
    (squared x y = squared y x ↔ directed x y = directed y x) ∧
    (squared x y < squared y x ↔ directed x y < directed y x) := by sorry

theorem symmetric_bound {b d : ℕ} (x : Vec b (d+1)) :
    Fintype.card (agrees x) ≤ 2 * b^d := by sorry

theorem sharp (k : ℕ) (hk : 0 < k) (x : Vec (2*k) 1) :
    Fintype.card (agrees x) = 2 := by sorry

theorem signed_linear (k x y : ℤ) (hk : 0 < k) (hx : -k ≤ x) (hX : x < k)
    (hy : -k ≤ y) (hY : y < k) :
    signedGap k x y =
      if |x-y| < k then |x-y| else if |x-y| = k then -k else 2*k-|x-y| := by sorry

theorem negative_canberra (k : ℤ) (hk : 0 < k) :
    canberra k (-k) (k-1) = -((2*k-1:ℤ):ℚ) ∧ canberra k (k-1) (-k) = 1 := by sorry

theorem ordered_code (b o z : ℤ) (hl : -o ≤ z) (hu : z < b-o) :
    code b o z = z+o := by sorry

theorem exact_gap (b o x y : ℤ) (hx : -o ≤ x) (hX : x < b-o)
    (hy : -o ≤ y) (hY : y < b-o) :
    robust b o x y = |x-y| := by sorry

end IntegerDistanceChallenge
