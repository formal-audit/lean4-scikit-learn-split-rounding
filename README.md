# When complementary split sizes lose an observation

[Manuscript](docs/paper/main.pdf) · [Theorems](docs/results.md) · [Source and prior work](docs/prior-work.md) · [Verification](docs/verification.md)

The Python floats `0.35` and `0.65` add to one **even before rounding the sum**. On 180 observations, scikit-learn 1.10.0 can leave the last observation out of both sets.

```python
from fractions import Fraction
from sklearn.model_selection import train_test_split

assert Fraction(.35) + Fraction(.65) == 1
train, test = train_test_split(
    range(180), train_size=.35, test_size=.65, shuffle=False
)
print(len(train), len(test), test[-1])  # 62 117 178
```

An ordered evaluation misses index 179, the newest observation. In a [grouped example](docs/results/reproduce.txt), a single omitted group contains 1,000 rows. With `train_size=.72` and `test_size=.28` on 25 rows the error goes the other way. The computed sizes add to 26 and the validator raises `ValueError`.

![Distances to the two integer boundaries in the ordered example](docs/figures/split.svg)

The [validator](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2458-L2495) takes a floor for training and a ceiling for testing. It multiplies in floating point first. Both exact products in the example lie $36/2^{53}$ from an integer. Only the test product rounds onto that integer. The ceiling loses the fractional part that would have supplied the final test row.

## Prior work

A [2021 report](https://stackoverflow.com/questions/67684768) traces a missing row to multiplication by `.7` and `.3`. Those stored fractions sum to $1-2^{-54}$. [scikit-learn issue 5948](https://github.com/scikit-learn/scikit-learn/issues/5948) explains why a caller might deliberately leave some observations unused.

The example above removes that ambiguity. Its fractions are exact complements. Lean establishes when the rounded products change the total in either direction and gives the smallest binary64 examples with a positive training size.

## What the proof settles

The [model](SplitRounding/Defs.lean) defines the directed inequalities independently of the rounded calculation. For complementary binary inputs at precision $p$, with an exactly represented sample size $n\le 2^{p-1}$ and no exponent clipping, Lean checks the following results.

* [The coverage test](SplitRounding/Quotas.lean) gives both counts from a single remainder and the spacings at the products. The total differs from $n$ by at most one. An omission requires a larger test share, and an excess requires a larger training share.
* [The sharp examples](SplitRounding/Families.lean) give both errors on six rows in every odd precision from five bits onward. With positive computed training size, six is the least such population for binary64.
* The [guarded correction](experiments/complement.patch) preserves totals that already match and recomputes mismatches for exact complements using integer ratios. The proof identifies when the retained counts can still differ from exact floor and ceiling.

The API leaves the treatment of near-integer products open. The conservation result concerns exact complements.

## Choosing a split

The guard leaves inexact complements such as `.7` and `.3` unchanged. Supply a single size to let the library compute its complement. For a precise decimal policy, compute integer counts from decimal strings and pass those counts. For example, `train_size=63, test_size=27` covers 90 rows. The [executable reference](experiments/reproduce.py) demonstrates both policies and the consequences of mixing them.

```sh
lake exe cache get
lake build
lake env lean scripts/Audit.lean | diff -u docs/results/lean.txt -
lake env lake comparator --config=Palomar/comparator.json
```

The [verification guide](docs/verification.md) gives the pinned experiment environment, release tests and paper build. [Challenge](Palomar/Challenge.lean) · [Solution](Palomar/Solution.lean) · [Metadata](Palomar/formalization.yaml) · [Credits](docs/CREDITS.md) · [License](LICENSE) · [Notice](NOTICE)
