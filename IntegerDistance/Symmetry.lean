module

public import IntegerDistance.Channels
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring

/-! Balance under transposition of the arguments, for arbitrary input dimensions. -/

@[expose] public section

namespace IntegerDistance

theorem reversal_identity {b d : ℕ} (x y : Vec b d) :
    squared x y - squared y x = (b:ℤ) * (directed x y - directed y x) := by
  unfold squared directed
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  by_cases h : x i = y i
  · simp [h]
  calc
    _ = (delta (x i) (y i) + delta (y i) (x i)) *
        (delta (x i) (y i) - delta (y i) (x i)) := by ring
    _ = _ := by rw [complementary h]

theorem same_orientation {b d : ℕ} (x y : Vec b (d+1)) :
    (squared x y = squared y x ↔ directed x y = directed y x) ∧
    (squared x y < squared y x ↔ directed x y < directed y x) := by
  have hb : 0 < (b:ℤ) := by have := (x 0).isLt; omega
  rw [← sub_eq_zero (a := squared x y), ← sub_neg (a := squared x y),
    reversal_identity, mul_eq_zero, or_iff_right hb.ne', sub_eq_zero]
  refine ⟨Iff.rfl, ?_⟩
  rw [← mul_zero (b:ℤ), mul_lt_mul_iff_right₀ hb, sub_neg]

private theorem first {b : ℕ} {x y z : Fin b}
    (he : decide (x = y) = decide (x = z))
    (h : delta x y - delta y x = delta x z - delta z x) : y = z := by
  by_cases hxy : x = y
  · simp [hxy] at he
    exact he
  have hxz : x ≠ z := by simpa [hxy] using he.symm
  have hs := complementary hxy
  have ht := complementary hxz
  have heq : delta x y = delta x z := by omega
  simp only [wrap, gap] at heq
  split_ifs at heq
  · rw [abs_of_nonneg (by omega), abs_of_nonneg (by omega)] at heq
    omega
  · rw [abs_of_nonneg (by omega), abs_of_nonpos (by omega)] at heq
    omega
  · rw [abs_of_nonpos (by omega), abs_of_nonneg (by omega)] at heq
    omega
  · rw [abs_of_nonpos (by omega), abs_of_nonpos (by omega)] at heq
    omega

theorem symmetric_bound {b d : ℕ} (x : Vec b (d+1)) :
    Fintype.card (agrees x) ≤ 2 * b^d := by
  let f : agrees x → Bool × Vec b d := fun y =>
    (decide (x 0 = y.val 0), fun i => y.val i.succ)
  have hinj : Function.Injective f := by
    intro y z h
    have hd : decide (x 0 = y.val 0) = decide (x 0 = z.val 0) := congrArg Prod.fst h
    have ht : (fun i : Fin d => y.val i.succ) = fun i => z.val i.succ :=
      congrArg Prod.snd h
    apply Subtype.ext
    funext i
    refine Fin.cases ?_ (fun j => congrFun ht j) i
    apply first hd
    have hy := y.property
    have hz := z.property
    simp only [directed, Fin.sum_univ_succ] at hy hz
    simp_rw [show ∀ j : Fin d, y.val j.succ = z.val j.succ from fun j => congrFun ht j] at hy
    omega
  simpa [Vec, Fintype.card_fun] using Fintype.card_le_of_injective f hinj

theorem sharp (k : ℕ) (hk : 0 < k) (x : Vec (2*k) 1) :
    Fintype.card (agrees x) = 2 := by
  refine le_antisymm (by simpa using symmetric_bound (d := 0) x) ?_
  let a : Fin (2*k) := ⟨if (x 0).val < k then (x 0).val + k else (x 0).val - k,
    by split <;> omega⟩
  have ha : a ≠ x 0 ∧ 2 * gap (x 0) a = (2*k:ℕ) := by
    unfold gap
    dsimp [a]
    split <;> simp only [Fin.ext_iff]
    · rw [abs_of_nonpos (by omega)]
      omega
    · rw [abs_of_nonneg (by omega)]
      omega
  let f : Bool → agrees x
    | false => ⟨x, rfl⟩
    | true => ⟨fun _ => a, by simp only [directed, Fin.sum_univ_one, agreement, ha.2, or_true]⟩
  have hinj : Function.Injective f := by
    intro i j h
    have he := congrArg (fun y : agrees x => y.val 0) h
    cases i <;> cases j
    · rfl
    · exact (ha.1 he.symm).elim
    · exact (ha.1 he).elim
    · rfl
  simpa using Fintype.card_le_of_injective f hinj

end IntegerDistance
