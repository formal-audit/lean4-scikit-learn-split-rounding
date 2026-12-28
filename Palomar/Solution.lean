module

public import SplitRounding

@[expose] public section

open SplitRounding

namespace SplitRoundingChallenge

theorem exact_quotas (D a b n : ℤ) (c : ℤ × ℤ) (hD : 0 < D) (hab : a + b = D) :
    (quota D a b n c ↔ c = allocate D a n) ∧ excess n (allocate D a n) = 0 :=
  SplitRounding.exact_quotas D a b n c hD hab

theorem even_cell (z g k : ℤ) (hg : 0 < g) :
    (nearest z g < 2 * k * g ↔ 2 * (2 * k * g - z) > g) ∧
    (nearest z g > 2 * k * g ↔ 2 * (z - 2 * k * g) > g) :=
  SplitRounding.even_cell z g k hg

theorem decomposition (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    counts s a b n =
      ((allocate (scale s) a n).1 + crosses s a n (a * n),
       (allocate (scale s) a n).2 - crosses s a n (b * n)) :=
  SplitRounding.decomposition s a b n h

theorem classification (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let e := excess n (counts s a b n)
    let t := threshold (scale s) a n
    let g := step s (a * n)
    let j := step s (b * n)
    (-1 : ℤ) ≤ e ∧ e ≤ 1 ∧ (e = -1 ↔ g < t ∧ t ≤ j) ∧ (e = 1 ↔ j < t ∧ t ≤ g) :=
  SplitRounding.classification s a b n h

theorem quota_criterion (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    quota (scale s) a b n (counts s a b n) ↔
    max (step s (a * n)) (step s (b * n)) < threshold (scale s) a n :=
  SplitRounding.quota_criterion s a b n h

theorem six_rows (m : ℕ) :
    let s := 2 * m + 4
    let D := scale s
    let a := (D - 2) / 3
    let c := (5 * D - 4) / 6
    admissible s a (D - a) 6 ∧ admissible s c (D - c) 6 ∧
    allocate D a 6 = (1, 5) ∧ counts s a (D - a) 6 = (1, 4) ∧
    allocate D c 6 = (4, 2) ∧ counts s c (D - c) 6 = (5, 2) :=
  SplitRounding.six_rows m

theorem minimal_binary64 (a b n : ℤ) (h : admissible 52 a b n)
    (small : n < 6) (pos : 0 < (counts 52 a b n).1) :
    excess n (counts 52 a b n) = 0 :=
  SplitRounding.minimal_binary64 a b n h small pos

theorem percentages :
    let a := 3152519739159347
    let b := 5854679515581645
    let c := 6485183463413514
    let d := 2522015791327478
    admissible 52 a b 180 ∧ admissible 52 c d 25 ∧
    allocate (scale 52) a 180 = (62, 118) ∧ counts 52 a b 180 = (62, 117) ∧
    allocate (scale 52) c 25 = (17, 8) ∧ counts 52 c d 25 = (18, 8) :=
  SplitRounding.percentages

theorem guarded_repair (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let c := counts s a b n
    let r := repair s a b n
    excess n r = 0 ∧ (excess n c = 0 → r = c) ∧
    (excess n c ≠ 0 → quota (scale s) a b n r) ∧
    c.1 - 1 ≤ r.1 ∧ r.1 ≤ c.1 ∧ c.2 ≤ r.2 ∧ r.2 ≤ c.2 + 1 ∧
    (quota (scale s) a b n r ↔
      min (step s (a * n)) (step s (b * n)) < threshold (scale s) a n) :=
  SplitRounding.guarded_repair s a b n h

theorem direction (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    (a ≤ b → excess n (counts s a b n) ≤ 0) ∧
    (b ≤ a → 0 ≤ excess n (counts s a b n)) :=
  SplitRounding.direction s a b n h

end SplitRoundingChallenge
