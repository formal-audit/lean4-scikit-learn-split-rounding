"""Exercise ordered, shuffled, grouped and stratified paths on the release."""

from contextlib import nullcontext
from fractions import Fraction
from math import ceil, floor

import numpy as np
import sklearn
from correction import corrected
from sklearn.model_selection import (
    GroupShuffleSplit,
    ShuffleSplit,
    StratifiedShuffleSplit,
    train_test_split,
)


def exact_counts(n, train, test):
    """Use fractions of supplied binary values, or decimal strings for decimal intent."""
    x, y = Fraction(train), Fraction(test)
    if not (0 < x < 1 and 0 < y < 1 and x + y == 1):
        raise ValueError("Expected a positive complementary pair")
    return floor(n * x), ceil(n * y)


def ordered(n, train, test):
    try:
        left, right = train_test_split(
            range(n), train_size=train, test_size=test, shuffle=False
        )
    except ValueError as error:
        if "sum of train_size and test_size" not in str(error):
            raise
        return "over"
    assert left + right == list(range(len(left) + len(right)))
    return len(left), len(right)


def examples(fixed):
    print("mode", "guarded" if fixed else "release")
    for n, x, y, original, quota in [
        (6, 1 - (1 - 1 / 3), 1 - 1 / 3, (1, 4), (1, 5)),
        (6, 0.8333333333333333, 1 - 0.8333333333333333, "over", (4, 2)),
        (10, 1 - 0.8, 0.8, (1, 8), (1, 9)),
        (10, 0.7, 1 - 0.7, "over", (6, 4)),
        (180, 0.35, 0.65, (62, 117), (62, 118)),
        (25, 0.72, 0.28, "over", (17, 8)),
        (20, 0.35, 0.65, (7, 13), (6, 14)),
    ]:
        assert exact_counts(n, x, y) == quota
        result = ordered(n, x, y)
        assert result == (quota if fixed and n != 20 else original)
        print(n, x, y, "products", n * x, n * y, "counts", result, "exact", quota)
    assert ordered(90, 0.7, 0.3) == (62, 27)
    assert ordered(90, None, 0.3) == (63, 27)
    assert ordered(100, 0.93, 0.07) == "over"
    assert ordered(100, None, 0.07) == (92, 8)
    assert ordered(175270, 0.7, 0.3) == (122688, 52581)
    for n, x, y in [(90, "0.7", "0.3"), (100, "0.93", "0.07")]:
        chosen = exact_counts(n, x, y)
        assert ordered(n, *chosen) == chosen
        print(
            n,
            x,
            y,
            "sum error",
            Fraction(float(x)) + Fraction(float(y)) - 1,
            "release policy",
            ordered(n, float(x), float(y)),
            "decimal",
            chosen,
        )
    series = np.zeros(180)
    series[-1] = 100
    _, holdout = train_test_split(
        series, train_size=0.35, test_size=0.65, shuffle=False
    )
    mse = np.mean(holdout**2)
    assert mse == (10000 / 118 if fixed else 0)
    print(
        "ordered synthetic series, last value 100, zero forecast, MSE",
        round(float(mse), 5),
    )

    options = {"n_splits": 1, "train_size": 0.35, "test_size": 0.65, "random_state": 0}
    for cls in [ShuffleSplit, StratifiedShuffleSplit]:
        train, test = next(cls(**options).split(series, np.arange(180) % 2))
        missing = sorted(set(range(180)).difference(train, test))
        assert len(missing) == (0 if fixed else 1)
        print(cls.__name__, "omitted", missing)

    groups = np.repeat(np.arange(10), [1] * 5 + [1000] + [1] * 4)
    splitter = GroupShuffleSplit(
        n_splits=1, train_size=1 - 0.8, test_size=0.8, random_state=0
    )
    train, test = next(splitter.split(groups, groups=groups))
    missing = np.setdiff1d(np.arange(groups.size), np.union1d(train, test))
    assert len(missing) == (0 if fixed else 1000)
    print(
        "GroupShuffleSplit, omitted groups",
        np.unique(groups[missing]).tolist(),
        "omitted rows",
        len(missing),
    )
    half = np.float16(0.5)
    try:
        train_test_split(range(2049), train_size=half, test_size=half)
    except ValueError as error:
        assert "test_size" in str(error) and "float16" in str(error)
        print("train_test_split float16 halves", type(error).__name__)
    else:
        raise AssertionError("Unexpected float16 acceptance")
    for n in [2049, 32784, 65519]:
        train, test = next(
            ShuffleSplit(
                n_splits=1, train_size=half, test_size=half, random_state=0
            ).split(range(n))
        )
        assert (len(train), len(test)) == (
            (n // 2, n - n // 2) if fixed else (int(half * n), int(half * n))
        )
        print("ShuffleSplit float16 halves", n, "omitted", n - len(train) - len(test))


if __name__ == "__main__":
    print("scikit-learn", sklearn.__version__, "NumPy", np.__version__)
    for fixed in (False, True):
        with corrected() if fixed else nullcontext():
            examples(fixed)
