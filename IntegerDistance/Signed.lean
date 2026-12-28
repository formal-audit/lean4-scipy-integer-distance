module

public import IntegerDistance.Defs
import Mathlib.Tactic.NormNum

/-! Signed subtraction and absolute value reduce in separate operations. -/

@[expose] public section

namespace IntegerDistance

private theorem fold (k z : ℤ) (hz : -2*k ≤ z) (hZ : z < 2*k) :
    signed k z = if z < -k then z + 2*k else if z < k then z else z - 2*k := by
  unfold signed
  split
  · rw [Int.emod_eq_add_self_emod, Int.emod_eq_of_lt (by omega) (by omega)]
    omega
  split
  · rw [Int.emod_eq_of_lt (by omega) (by omega)]
    omega
  · rw [← Int.sub_emod_right, Int.emod_eq_of_lt (by omega) (by omega)]
    omega

private theorem magnitude (z : ℤ) : |z| = if z < 0 then -z else z := by
  split
  · exact abs_of_neg ‹_›
  · exact abs_of_nonneg (by omega)

theorem signed_linear (k x y : ℤ) (hk : 0 < k) (hx : -k ≤ x) (hX : x < k)
    (hy : -k ≤ y) (hY : y < k) :
    signedGap k x y =
      if |x-y| < k then |x-y| else if |x-y| = k then -k else 2*k-|x-y| := by
  unfold signedGap narrowAbs
  rw [fold k (x-y) (by omega) (by omega)]
  have hr : ∀ z : ℤ, -k ≤ z → z < k →
      signed k |z| = if |z| = k then -k else |z| := by
    intro z hl hu
    rw [fold k |z| (by rw [magnitude]; split <;> omega)
      (by rw [magnitude]; split <;> omega), magnitude]
    split_ifs <;> omega
  split_ifs <;> rw [hr _ (by omega) (by omega)] <;>
    simp only [magnitude] at * <;> split_ifs at * <;> omega

theorem negative_canberra (k : ℤ) (hk : 0 < k) :
    canberra k (-k) (k-1) = -((2*k-1:ℤ):ℚ) ∧ canberra k (k-1) (-k) = 1 := by
  have hmin : narrowAbs k (-k) = -k := by
    unfold narrowAbs
    rw [abs_of_nonpos (by omega), neg_neg, fold k k (by omega) (by omega)]
    split_ifs <;> omega
  have hmax : narrowAbs k (k-1) = k-1 := by
    unfold narrowAbs
    rw [abs_of_nonneg (by omega), fold k (k-1) (by omega) (by omega)]
    split_ifs <;> omega
  unfold canberra
  rw [hmin, hmax, abs_of_nonneg (show 0 ≤ k-1 by omega), abs_of_neg (show -k < 0 by omega),
    abs_of_neg (show -k-(k-1)<0 by omega), abs_of_nonneg (show 0 ≤ k-1-(-k) by omega),
    show -(-k-(k-1)) = 2*k-1 by omega, show k-1-(-k) = 2*k-1 by omega,
    show - -k = k by omega, ← Int.cast_add, ← Int.cast_add, show -k+(k-1) = -1 by omega,
    show k-1+k = 2*k-1 by omega]
  have h : ((2*k-1:ℤ):ℚ) ≠ 0 := Int.cast_ne_zero.mpr (by omega)
  rw [Int.cast_neg, Int.cast_one, div_neg, div_one, div_self h]
  exact ⟨rfl, rfl⟩

theorem ordered_code (b o z : ℤ) (hl : -o ≤ z) (hu : z < b-o) :
    code b o z = z+o := by
  unfold code
  rw [Int.emod_add_emod, Int.emod_eq_of_lt (by omega) (by omega)]

theorem exact_gap (b o x y : ℤ) (hx : -o ≤ x) (hX : x < b-o)
    (hy : -o ≤ y) (hY : y < b-o) :
    robust b o x y = |x-y| := by
  unfold robust
  rw [ordered_code b o x hx hX, ordered_code b o y hy hY]
  dsimp
  rcases le_total x y with h | h
  · rw [max_eq_right (by omega), min_eq_left (by omega),
      Int.emod_eq_of_lt (by omega) (by omega), abs_of_nonpos (by omega)]
    omega
  · rw [max_eq_left (by omega), min_eq_right (by omega),
      Int.emod_eq_of_lt (by omega) (by omega), abs_of_nonneg (by omega)]
    omega

end IntegerDistance
