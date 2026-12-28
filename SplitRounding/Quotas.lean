module

public import SplitRounding.Defs
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! # Exact complements and the upper rounding boundary -/

public section

namespace SplitRounding

/-- A complementary split satisfies both directed quotas exactly when it agrees
with a single Euclidean division. The counts then sum to the population. -/
theorem exact_quotas (D a b n : ℤ) (c : ℤ × ℤ) (hD : 0 < D) (hab : a + b = D) :
    (quota D a b n c ↔ c = allocate D a n) ∧ excess n (allocate D a n) = 0 := by
  sorry

/-- A lattice point with even index attracts its entire closed midpoint interval. -/
theorem even_cell (z g k : ℤ) (hg : 0 < g) :
    (nearest z g < 2 * k * g ↔ 2 * (2 * k * g - z) > g) ∧
    (nearest z g > 2 * k * g ↔ 2 * (z - 2 * k * g) > g) := by
  sorry

/-- Exact decomposition of both counts into the common allocation and boundary shifts. -/
theorem decomposition (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    counts s a b n =
      ((allocate (scale s) a n).1 + crosses s a n (a * n),
       (allocate (scale s) a n).2 - crosses s a n (b * n)) := by
  sorry

/-- Each sign of the discrepancy has an exact interval test. -/
theorem classification (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let e := excess n (counts s a b n)
    let t := threshold (scale s) a n
    let g := step s (a * n)
    let j := step s (b * n)
    (-1 : ℤ) ≤ e ∧ e ≤ 1 ∧ (e = -1 ↔ g < t ∧ t ≤ j) ∧ (e = 1 ↔ j < t ∧ t ≤ g) := by
  sorry

/-- A split can have the right total but violate the directed quotas on both sides. -/
theorem quota_criterion (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    quota (scale s) a b n (counts s a b n) ↔
    max (step s (a * n)) (step s (b * n)) < threshold (scale s) a n := by
  sorry

end SplitRounding
