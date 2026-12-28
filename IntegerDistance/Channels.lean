module

public import IntegerDistance.Defs
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! A channel difference is an oriented arc on the cycle of length b. -/

@[expose] public section

namespace IntegerDistance

theorem wrap {b : ℕ} (x y : Fin b) :
    delta x y = if y ≤ x then gap x y else (b : ℤ) - gap x y := by
  unfold delta gap
  split
  · rw [Int.emod_eq_of_lt (by omega) (by omega), abs_of_nonneg (by omega)]
  · rw [Int.emod_eq_add_self_emod, Int.emod_eq_of_lt (by omega) (by omega),
      abs_of_nonpos (by omega)]
    omega

theorem complementary {b : ℕ} {x y : Fin b} (h : x ≠ y) :
    delta x y + delta y x = (b : ℤ) := by
  rw [wrap, wrap]
  unfold gap
  rw [abs_sub_comm]
  split_ifs <;> omega

theorem agreement {b : ℕ} (x y : Fin b) :
    delta x y = delta y x ↔ x = y ∨ 2 * gap x y = b := by
  by_cases h : x = y
  · simp [h]
  have hs := complementary h
  rw [wrap x y] at hs ⊢
  split_ifs at hs ⊢ <;> omega

private theorem absolute (z : ℤ) : |z| = if z < 0 then -z else z := by
  split
  · exact abs_of_neg ‹_›
  · exact abs_of_nonneg (by omega)

theorem directed_triangle {b : ℕ} (x y z : Fin b) :
    delta x z ≤ delta x y + delta y z := by
  simp only [wrap, gap, absolute]
  split_ifs <;> omega

private theorem bounded {b : ℕ} {x y : Fin b} (h : x ≠ y) :
    1 ≤ delta x y ∧ delta x y ≤ (b:ℤ)-1 ∧ 1 ≤ gap x y ∧ gap x y ≤ (b:ℤ)-1 := by
  simp only [wrap, gap, absolute]
  split_ifs <;> omega

private theorem scaled {a c b : ℤ} (ha : a ≤ b) (hc : 1 ≤ c) (hb : 0 ≤ b) :
    a ≤ b * c := by
  exact ha.trans (by simpa only [mul_one] using mul_le_mul_of_nonneg_left hc hb)

theorem distortion {b d : ℕ} (x y : Vec b d) :
    directed x y ≤ ((b : ℤ)-1)*linear x y ∧ linear x y ≤ ((b : ℤ)-1)*directed x y := by
  unfold directed linear
  rw [Finset.mul_sum, Finset.mul_sum]
  constructor
  · apply Finset.sum_le_sum
    intro i _
    by_cases h : x i = y i
    · simp [h, delta, gap]
    obtain ⟨_, hd, hg, _⟩ := bounded h
    exact scaled hd hg (by omega)
  · apply Finset.sum_le_sum
    intro i _
    by_cases h : x i = y i
    · simp [h, delta, gap]
    obtain ⟨hd, _, _, hg⟩ := bounded h
    exact scaled hg hd (by omega)

theorem reversal {b : ℕ} (x y z : Fin b) (hxy : y.val = x.val + 1)
    (hz : z.val + 2 ≤ x.val) :
    gap x y < gap x z ∧ delta x z < delta x y ∧ delta x y = (b : ℤ)-1 := by
  simp only [wrap, gap, absolute]
  split_ifs <;> omega

end IntegerDistance
