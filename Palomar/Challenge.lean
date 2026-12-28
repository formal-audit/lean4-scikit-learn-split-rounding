module

public import Mathlib.Algebra.Order.Ring.Int

/-!
# Counts for a split at complementary binary fractions

A precision of `s + 1` bits uses the common denominator `scale s`.
Exact products and rounded products use units of the reciprocal denominator.
The model assumes an exact sample count and no exponent clipping.
-/

@[expose] public section

namespace SplitRounding

def scale (s : ℕ) : ℤ := 2 ^ (s + 1)

/-- Exact floor on the training quota, exact ceiling on the test quota. -/
def quota (D a b n : ℤ) (c : ℤ × ℤ) : Prop :=
  c.1 * D ≤ a * n ∧ a * n < (c.1 + 1) * D ∧
  (c.2 - 1) * D < b * n ∧ b * n ≤ c.2 * D

/-- Exact calculation for complementary inputs, using one Euclidean division. -/
def allocate (D a n : ℤ) : ℤ × ℤ :=
  let q := a * n / D
  (q, n - q)

/-- Ties select the multiple of `g` with even quotient. -/
def nearest (z g : ℤ) : ℤ :=
  let q := z / g
  let r := z % g
  if 2 * r < g ∨ 2 * r = g ∧ q % 2 = 0 then q * g else (q + 1) * g

/-- Binade spacing clamped below by one unit of exact input. -/
def step (s : ℕ) (z : ℤ) : ℤ := 2 ^ (z.natAbs.log2 - s)

def rounded (s : ℕ) (z : ℤ) : ℤ := nearest z (step s z)

/-- The count calculation before the checks for oversubscription and empty training. -/
def counts (s : ℕ) (a b n : ℤ) : ℤ × ℤ :=
  (rounded s (a * n) / scale s, -((-rounded s (b * n)) / scale s))

def excess (n : ℤ) (c : ℤ × ℤ) : ℤ := c.1 + c.2 - n

def admissible (s : ℕ) (a b n : ℤ) : Prop :=
  0 < a ∧ 0 < b ∧ a + b = scale s ∧ 0 < n ∧ n ≤ 2 ^ s

/-- Twice the distance to the next strictly larger training boundary. -/
def threshold (D a n : ℤ) : ℤ := 2 * (D - a * n % D)

def crosses (s : ℕ) (a n z : ℤ) : ℤ :=
  if threshold (scale s) a n ≤ step s z then 1 else 0

/-- Recompute only mismatched totals at exact complements. -/
def repair (s : ℕ) (a b n : ℤ) : ℤ × ℤ :=
  let c := counts s a b n
  if a + b = scale s ∧ c.1 + c.2 ≠ n then allocate (scale s) a n else c

end SplitRounding

open SplitRounding

namespace SplitRoundingChallenge

/-- A complementary split satisfies both directed quotas exactly when it agrees
with a single Euclidean division. The counts then sum to the population. -/
theorem exact_quotas (D a b n : ℤ) (c : ℤ × ℤ) (hD : 0 < D) (hab : a + b = D) :
    (quota D a b n c ↔ c = allocate D a n) ∧ excess n (allocate D a n) = 0 := by sorry

/-- A lattice point with even index attracts its entire closed midpoint interval. -/
theorem even_cell (z g k : ℤ) (hg : 0 < g) :
    (nearest z g < 2 * k * g ↔ 2 * (2 * k * g - z) > g) ∧
    (nearest z g > 2 * k * g ↔ 2 * (z - 2 * k * g) > g) := by sorry

/-- Exact decomposition of both counts into the common allocation and boundary shifts. -/
theorem decomposition (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    counts s a b n =
      ((allocate (scale s) a n).1 + crosses s a n (a * n),
       (allocate (scale s) a n).2 - crosses s a n (b * n)) := by sorry

/-- Each sign of the discrepancy has an exact interval test. -/
theorem classification (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    let e := excess n (counts s a b n)
    let t := threshold (scale s) a n
    let g := step s (a * n)
    let j := step s (b * n)
    (-1 : ℤ) ≤ e ∧ e ≤ 1 ∧ (e = -1 ↔ g < t ∧ t ≤ j) ∧ (e = 1 ↔ j < t ∧ t ≤ g) := by sorry

/-- A split can have the right total but violate the directed quotas on both sides. -/
theorem quota_criterion (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    quota (scale s) a b n (counts s a b n) ↔
    max (step s (a * n)) (step s (b * n)) < threshold (scale s) a n := by sorry

/-- Every odd precision at least five admits both failures with six samples. -/
theorem six_rows (m : ℕ) :
    let s := 2 * m + 4
    let D := scale s
    let a := (D - 2) / 3
    let c := (5 * D - 4) / 6
    admissible s a (D - a) 6 ∧ admissible s c (D - c) 6 ∧
    allocate D a 6 = (1, 5) ∧ counts s a (D - a) 6 = (1, 4) ∧
    allocate D c 6 = (4, 2) ∧ counts s c (D - c) 6 = (5, 2) := by sorry

/-- A positive training count rules out either discrepancy at smaller binary64 sizes. -/
theorem minimal_binary64 (a b n : ℤ) (h : admissible 52 a b n)
    (small : n < 6) (pos : 0 < (counts 52 a b n).1) :
    excess n (counts 52 a b n) = 0 := by sorry

/-- Common decimal literals whose binary64 values are exactly complementary. -/
theorem percentages :
    let a := 3152519739159347
    let b := 5854679515581645
    let c := 6485183463413514
    let d := 2522015791327478
    admissible 52 a b 180 ∧ admissible 52 c d 25 ∧
    allocate (scale 52) a 180 = (62, 118) ∧ counts 52 a b 180 = (62, 117) ∧
    allocate (scale 52) c 25 = (17, 8) ∧ counts 52 c d 25 = (18, 8) := by sorry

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
      min (step s (a * n)) (step s (b * n)) < threshold (scale s) a n) := by sorry

/-- The smaller quota determines the direction of a possible discrepancy. -/
theorem direction (s : ℕ) (a b n : ℤ) (h : admissible s a b n) :
    (a ≤ b → excess n (counts s a b n) ≤ 0) ∧
    (b ≤ a → 0 ≤ excess n (counts s a b n)) := by sorry

end SplitRoundingChallenge
