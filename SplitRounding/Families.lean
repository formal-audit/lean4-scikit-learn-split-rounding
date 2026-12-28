module

public import SplitRounding.Quotas
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

/-! # Sharpness across binary formats and minimality for binary64 -/

public section

namespace SplitRounding

private theorem step_lt (s r : ℕ) (z : ℤ) (hp : 0 < z) (hr : 0 < r) :
    step s z < 2 ^ r ↔ z < 2 ^ (s + r) := by
  have hn : z.natAbs ≠ 0 := by omega
  have hnat : z < 2 ^ (s + r) ↔ z.natAbs < 2 ^ (s + r) := by
    conv_lhs => rw [← Int.natAbs_of_nonneg hp.le]
    norm_cast
  rw [hnat, ← Nat.log2_lt hn, step, pow_lt_pow_iff_right₀ (by decide : (1 : ℤ) < 2)]
  omega

private theorem below_eight (s : ℕ) (z : ℤ) (hp : 0 < z) :
    step s z < 8 ↔ z < 4 * scale s := by
  have he : 2 ^ (s + 3) = 4 * scale s := by
    rw [show s + 3 = s + 1 + 2 by omega, pow_add _ _ 2, mul_comm]
    rfl
  rw [← he]
  exact step_lt s 3 z hp (by decide)

private theorem residues (m : ℕ) : 32 ≤ scale (2 * m + 4) ∧ scale (2 * m + 4) % 6 = 2 := by
  induction m with
  | zero => decide
  | succ m ih =>
    have hx : scale (2 * (m + 1) + 4) = scale (2 * m + 4) * 4 := by
      unfold scale
      rw [show 2 * (m + 1) + 4 + 1 = 2 * m + 4 + 1 + 2 by omega, pow_add _ _ 2]
      rfl
    rw [hx]
    omega

private theorem near_boundary {D a k : ℤ} (hl : 4 ≤ D) (hk : a * 6 = k * D - 4) :
    allocate D a 6 = (k - 1, 6 - (k - 1)) ∧ threshold D a 6 = 8 := by
  have hq : a * 6 / D = k - 1 := by
    rw [Int.ediv_eq_iff_of_pos (by omega), sub_mul, one_mul]
    omega
  have hr := Int.ediv_mul_add_emod (a * 6) D
  rw [hq, sub_mul, one_mul] at hr
  unfold allocate threshold
  rw [hq]
  exact ⟨rfl, by omega⟩

/-- Every odd precision at least five admits both failures with six samples. -/
theorem six_rows (m : ℕ) :
    let s := 2 * m + 4
    let D := scale s
    let a := (D - 2) / 3
    let c := (5 * D - 4) / 6
    admissible s a (D - a) 6 ∧ admissible s c (D - c) 6 ∧
    allocate D a 6 = (1, 5) ∧ counts s a (D - a) 6 = (1, 4) ∧
    allocate D c 6 = (4, 2) ∧ counts s c (D - c) 6 = (5, 2) := by
  let s := 2 * m + 4
  let D := scale s
  let a := (D - 2) / 3
  let c := (5 * D - 4) / 6
  have hD : 32 ≤ D ∧ D % 6 = 2 := residues m
  have big : 6 ≤ (2 : ℤ) ^ s := by
    have hx : D = 2 ^ s * 2 := pow_succ _ _
    omega
  have ha : admissible s a (D - a) 6 := by
    unfold admissible
    change 0 < a ∧ 0 < D - a ∧ a + (D - a) = D ∧ _
    omega
  have hc : admissible s c (D - c) 6 := by
    unfold admissible
    change 0 < c ∧ 0 < D - c ∧ c + (D - c) = D ∧ _
    omega
  have al : a * 6 = 2 * D - 4 := by omega
  have cl : c * 6 = 5 * D - 4 := by omega
  obtain ⟨aq, at'⟩ := near_boundary (by omega : 4 ≤ D) al
  obtain ⟨cq, ct⟩ := near_boundary (by omega : 4 ≤ D) cl
  have branch (x : ℤ) (hx : 0 < x) : step s x < 8 ↔ x < 4 * D := below_eight s x hx
  have h1 := branch (a * 6) (by omega)
  have h2 := branch ((D - a) * 6) (by omega)
  have h3 := branch (c * 6) (by omega)
  have h4 := branch ((D - c) * 6) (by omega)
  refine ⟨ha, hc, aq, ?_, cq, ?_⟩
  · change counts s a (D - a) 6 = _
    rw [decomposition _ _ _ _ ha, aq]
    unfold crosses
    rw [at', ite_eq_right (by omega), ite_eq_left (by omega)]
    decide
  · change counts s c (D - c) 6 = _
    rw [decomposition _ _ _ _ hc, cq]
    unfold crosses
    rw [ct, ite_eq_left (by omega), ite_eq_right (by omega)]
    decide

set_option maxHeartbeats 1500000 in
private theorem near_cases :
    ∀ n k : Fin 6, ∀ d : Fin 5,
      let x := (k.val : ℤ) * scale 52 - d.val
      let a := x / n.val
      let c := counts 52 a (scale 52 - a) n.val
      0 < n.val → 0 < d.val → 0 < k.val → k.val ≤ n.val → x % n.val = 0 →
        0 < c.1 → excess n.val c = 0 := by
  decide

/-- A positive training count rules out either discrepancy at smaller binary64 sizes. -/
theorem minimal_binary64 (a b n : ℤ) (h : admissible 52 a b n)
    (small : n < 6) (pos : 0 < (counts 52 a b n).1) :
    excess n (counts 52 a b n) = 0 := by
  have bound (z : ℤ) (hz : 0 < z) (hu : z < 8 * scale 52) : step 52 z ≤ 8 := by
    have hn : z.natAbs ≠ 0 := by omega
    have hm : z.natAbs < 2 ^ 56 := by norm_num [scale] at hu; omega
    have hl := (Nat.log2_lt hn).mpr hm
    exact pow_le_pow_right₀ (by decide : (1 : ℤ) ≤ 2)
      (show z.natAbs.log2 - 52 ≤ 3 by omega)
  have cls := classification 52 a b n h
  obtain ⟨ha, hb, hab, hn, _⟩ := h
  have hh := congrArg (· * n) hab
  rw [add_mul, mul_comm (scale 52)] at hh
  have hx := mul_pos ha hn
  have hy := mul_pos hb hn
  have hd : 0 < scale 52 := by decide
  have he := mul_lt_mul_of_pos_right small hd
  have hg := bound (a * n) hx (by linarith)
  have hj := bound (b * n) hy (by linarith)
  by_cases ht : 8 < threshold (scale 52) a n
  · dsimp only at cls
    omega
  clear cls hg hj
  let D := scale 52
  let k := a * n / D + 1
  let d := D - a * n % D
  have hq : 0 ≤ a * n / D := (Int.le_ediv_iff_mul_le hd).mpr (by simpa using hx.le)
  have hk : a * n / D < n := (Int.ediv_lt_iff_lt_mul hd).mpr (by omega)
  have hm := Int.emod_lt_of_pos (a * n) hd
  unfold threshold at ht
  have hd' : 0 < d ∧ d ≤ 4 := by unfold d D; omega
  have hx' : k * D - d = a * n := by
    unfold k d
    rw [add_mul, one_mul]
    have h := Int.ediv_mul_add_emod (a * n) D
    omega
  have res := near_cases ⟨n.toNat, by omega⟩ ⟨k.toNat, by omega⟩ ⟨d.toNat, by omega⟩
  dsimp only at res
  rw [Int.toNat_of_nonneg (by omega : 0 ≤ k), Int.toNat_of_nonneg hd'.1.le,
    Int.toNat_of_nonneg hn.le, hx', Int.mul_ediv_cancel _ hn.ne',
    show scale 52 - a = b by omega] at res
  exact res (by omega) (by omega) (by omega) (by omega) (by simp) pos

/-- Common decimal literals whose binary64 values are exactly complementary. -/
theorem percentages :
    let a := 3152519739159347
    let b := 5854679515581645
    let c := 6485183463413514
    let d := 2522015791327478
    admissible 52 a b 180 ∧ admissible 52 c d 25 ∧
    allocate (scale 52) a 180 = (62, 118) ∧ counts 52 a b 180 = (62, 117) ∧
    allocate (scale 52) c 25 = (17, 8) ∧ counts 52 c d 25 = (18, 8) := by
  dsimp only [admissible]
  decide

end SplitRounding
