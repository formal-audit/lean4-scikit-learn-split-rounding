module

public import SplitRounding.Quotas
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

/-! # Sharpness across binary formats and minimality for binary64 -/

public section

namespace SplitRounding

/-- Every odd precision at least five admits both failures with six samples. -/
theorem six_rows (m : ℕ) :
    let s := 2 * m + 4
    let D := scale s
    let a := (D - 2) / 3
    let c := (5 * D - 4) / 6
    admissible s a (D - a) 6 ∧ admissible s c (D - c) 6 ∧
    allocate D a 6 = (1, 5) ∧ counts s a (D - a) 6 = (1, 4) ∧
    allocate D c 6 = (4, 2) ∧ counts s c (D - c) 6 = (5, 2) := by
  sorry

/-- A positive training count rules out either discrepancy at smaller binary64 sizes. -/
theorem minimal_binary64 (a b n : ℤ) (h : admissible 52 a b n)
    (small : n < 6) (pos : 0 < (counts 52 a b n).1) :
    excess n (counts 52 a b n) = 0 := by
  sorry

/-- Common decimal literals whose binary64 values are exactly complementary. -/
theorem percentages :
    let a := 3152519739159347
    let b := 5854679515581645
    let c := 6485183463413514
    let d := 2522015791327478
    admissible 52 a b 180 ∧ admissible 52 c d 25 ∧
    allocate (scale 52) a 180 = (62, 118) ∧ counts 52 a b 180 = (62, 117) ∧
    allocate (scale 52) c 25 = (17, 8) ∧ counts 52 c d 25 = (18, 8) := by
  sorry

end SplitRounding
