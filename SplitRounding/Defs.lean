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
