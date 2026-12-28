module

public import SplitRounding.Defs
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! # Exact complements and the upper rounding boundary -/

public section

namespace SplitRounding

/-- A complementary split satisfies both directed quotas exactly when it agrees
with a single Euclidean division. The counts then sum to the population. -/
theorem exact_quotas (D a b n : ℤ) (c : ℤ × ℤ) (hD : 0 < D) (hab : a + b = D) :
    (quota D a b n c ↔ c = allocate D a n) ∧ excess n (allocate D a n) = 0 := by
  have h := congrArg (fun x => x * n) hab
  change (a + b) * n = D * n at h
  rw [add_mul, mul_comm D] at h
  constructor
  · unfold quota allocate
    dsimp only
    rw [Prod.ext_iff]
    dsimp only
    rw [eq_comm (a := c.1), eq_comm (a := c.2)]
    have aux : n - a * n / D = c.2 ↔ a * n / D = n - c.2 := by omega
    rw [aux, Int.ediv_eq_iff_of_pos hD, Int.ediv_eq_iff_of_pos hD]
    rw [add_mul, one_mul, sub_mul, one_mul, sub_mul]
    omega
  · unfold excess allocate
    dsimp only
    omega

/-- A lattice point with even index attracts its entire closed midpoint interval. -/
theorem even_cell (z g k : ℤ) (hg : 0 < g) :
    (nearest z g < 2 * k * g ↔ 2 * (2 * k * g - z) > g) ∧
    (nearest z g > 2 * k * g ↔ 2 * (z - 2 * k * g) > g) := by
  have hz := Int.ediv_mul_add_emod z g
  have hr := Int.emod_nonneg z hg.ne'
  have hu := Int.emod_lt_of_pos z hg
  unfold nearest
  dsimp only
  rw [add_mul, one_mul]
  rcases lt_trichotomy (z / g) (2 * k) with lo | mid | hi
  · rcases (show z / g + 2 ≤ 2 * k ∨ z / g + 1 = 2 * k by omega) with h | h
    · have hm := mul_le_mul_of_nonneg_right h hg.le
      rw [add_mul] at hm
      split <;> omega
    · have hm := congrArg (· * g) h
      rw [add_mul, one_mul] at hm
      split <;> omega
  · have hm := congrArg (· * g) mid
    split <;> omega
  · have hm := mul_le_mul_of_nonneg_right (show 2 * k + 1 ≤ z / g by omega) hg.le
    rw [add_mul, one_mul] at hm
    split <;> omega

private theorem shift_of_cut (D g z w q r : ℤ) (hd : 0 < D) (hp : 0 < g) (hg : g ≤ D)
    (hr : 0 ≤ r) (hr' : r < D) (hz : z = q * D + r)
    (cut : ∀ k : ℤ, w < k * D ↔ 2 * (k * D - z) > g) :
    w / D = q + if 2 * (D - r) ≤ g then 1 else 0 := by
  have lo := cut q
  have mid := cut (q + 1)
  have hi := cut (q + 2)
  rw [add_mul, one_mul] at mid
  rw [add_mul] at hi
  rw [Int.ediv_eq_iff_of_pos hd, add_mul]
  split <;> simp only [one_mul, zero_mul] <;> omega

private theorem product_grid {s : ℕ} {a n : ℤ} (ha : 0 < a) (ha' : a < scale s)
    (hn : 0 < n) (hn' : n ≤ 2 ^ s) :
    0 < step s (a * n) ∧ step s (a * n) ≤ scale s ∧ 2 * step s (a * n) ∣ scale s := by
  have pos := mul_pos ha hn
  have ub : a * n < 2 ^ (s + 1 + s) := by
    rw [pow_add]
    exact lt_of_lt_of_le (mul_lt_mul_of_pos_right ha' hn)
      (mul_le_mul_of_nonneg_left hn' (by unfold scale; positivity))
  have hu : (a * n).natAbs < 2 ^ (s + 1 + s) := by
    rw [← Int.natAbs_of_nonneg pos.le] at ub
    exact_mod_cast ub
  have hl := (Nat.log2_lt (n := (a * n).natAbs) (by omega)).mpr hu
  unfold step scale
  refine ⟨by positivity, pow_le_pow_right₀ (by decide) (by omega), ?_⟩
  rw [← pow_succ']
  exact pow_dvd_pow _ (by omega)

private theorem cell_at_multiple {g D : ℤ} (hg : 0 < g) (hd : 2 * g ∣ D) (z k : ℤ) :
    (nearest z g < k * D ↔ 2 * (k * D - z) > g) ∧
    (nearest z g > k * D ↔ 2 * (z - k * D) > g) := by
  obtain ⟨t, ht⟩ := hd
  rw [ht, show k * (2 * g * t) = 2 * (k * t) * g by ring]
  exact even_cell _ _ _ hg

/-- Exact decomposition of both counts into the common allocation and boundary shifts. -/
theorem decomposition (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    counts s a b n =
      ((allocate (scale s) a n).1 + crosses s a n (a * n),
       (allocate (scale s) a n).2 - crosses s a n (b * n)) := by
  obtain ⟨ha, hb, hab, hn, hu⟩ := h
  have hd : 0 < scale s := by omega
  obtain ⟨pg, lg, dg⟩ := product_grid ha (show a < scale s by omega) hn hu
  obtain ⟨pj, lj, dj⟩ := product_grid hb (show b < scale s by omega) hn hu
  have hr := Int.emod_nonneg (a * n) hd.ne'
  have hr' := Int.emod_lt_of_pos (a * n) hd
  have hz := (Int.ediv_mul_add_emod (a * n) (scale s)).symm
  have hz' : -(b * n) = (a * n / scale s - n) * scale s + a * n % scale s := by
    rw [sub_mul, mul_comm n]
    have sum := congrArg (· * n) hab
    rw [add_mul] at sum
    omega
  unfold counts allocate crosses threshold rounded
  dsimp only
  rw [shift_of_cut _ _ _ _ _ _ hd pg lg hr hr' hz
    (fun k => (cell_at_multiple pg dg (a * n) k).1)]
  have test (k : ℤ) :
      -nearest (b * n) (step s (b * n)) < k * scale s ↔
        2 * (k * scale s - -(b * n)) > step s (b * n) := by
    have h := (cell_at_multiple pj dj (b * n) (-k)).2
    rw [neg_mul] at h
    omega
  rw [shift_of_cut _ _ _ _ _ _ hd pj lj hr hr' hz' test]
  congr 1
  omega

/-- Each sign of the discrepancy has an exact interval test. -/
theorem classification (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let e := excess n (counts s a b n)
    let t := threshold (scale s) a n
    let g := step s (a * n)
    let j := step s (b * n)
    (-1 : ℤ) ≤ e ∧ e ≤ 1 ∧ (e = -1 ↔ g < t ∧ t ≤ j) ∧ (e = 1 ↔ j < t ∧ t ≤ g) := by
  dsimp only
  rw [decomposition s a b n h]
  unfold excess allocate crosses
  dsimp only
  split <;> split <;> omega

/-- A split can have the right total but violate the directed quotas on both sides. -/
theorem quota_criterion (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    quota (scale s) a b n (counts s a b n) ↔
    max (step s (a * n)) (step s (b * n)) < threshold (scale s) a n := by
  rw [(exact_quotas (scale s) a b n _ (by unfold scale; positivity) h.2.2.1).1,
      decomposition s a b n h, Prod.ext_iff, max_lt_iff]
  unfold crosses
  dsimp only
  split <;> split <;> omega

/-- Preserve every covered pair. On complementary inputs the guarded correction
conserves the total, with each coordinate changing by at most one. The exact
quota law fails precisely when both boundaries were crossed. -/
theorem guarded_repair (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let c := counts s a b n
    let r := repair s a b n
    excess n r = 0 ∧ (excess n c = 0 → r = c) ∧
    (excess n c ≠ 0 → quota (scale s) a b n r) ∧
    c.1 - 1 ≤ r.1 ∧ r.1 ≤ c.1 ∧ c.2 ≤ r.2 ∧ r.2 ≤ c.2 + 1 ∧
    (quota (scale s) a b n r ↔
      min (step s (a * n)) (step s (b * n)) < threshold (scale s) a n) := by
  have eq (c : ℤ × ℤ) := (exact_quotas (scale s) a b n c
    (by unfold scale; positivity) h.2.2.1).1
  dsimp only [repair]
  simp only [eq, decomposition s a b n h, h.2.2.1, true_and, min_lt_iff,
    Prod.ext_iff, excess, allocate, crosses]
  split <;> split <;> split <;> dsimp only <;> omega

/-- The smaller quota determines the direction of a possible discrepancy. -/
theorem direction (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    (a ≤ b → excess n (counts s a b n) ≤ 0) ∧
    (b ≤ a → 0 ≤ excess n (counts s a b n)) := by
  have hc := classification s a b n h
  dsimp only at hc
  obtain ⟨ha, hb, _, hn, _⟩ := h
  have mono (x y : ℤ) (hx : 0 < x) (hxy : x ≤ y) : step s x ≤ step s y := by
    have hy : y.natAbs ≠ 0 := by omega
    have hu := (Nat.log2_lt hy).mp (Nat.lt_succ_self _)
    have hu' : x.natAbs < 2 ^ (y.natAbs.log2 + 1) :=
      lt_of_le_of_lt (by omega) hu
    have hm := (Nat.log2_lt (n := x.natAbs) (by omega)).mpr hu'
    exact pow_le_pow_right₀ (by decide : (1 : ℤ) ≤ 2)
      (show x.natAbs.log2 - s ≤ y.natAbs.log2 - s by omega)
  constructor
  · intro hle
    have hs := mono _ _ (mul_pos ha hn) (mul_le_mul_of_nonneg_right hle hn.le)
    omega
  · intro hle
    have hs := mono _ _ (mul_pos hb hn) (mul_le_mul_of_nonneg_right hle hn.le)
    omega

end SplitRounding
