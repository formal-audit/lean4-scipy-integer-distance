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
