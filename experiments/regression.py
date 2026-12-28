"""Cross-check binade thresholds, Python products and the release count helper."""

from collections import Counter
from math import ceil, floor
from random import Random

import numpy as np
from correction import compiled
from sklearn.model_selection._split import _validate_shuffle_split as original

D = 2**53


def quota_model(n, a):
    """Return the predicted release counts for an exact complementary pair."""
    left, right = n * a, n * (D - a)
    q, r = divmod(left, D)
    t = 2 * (D - r)
    g = 1 << max(0, left.bit_length() - 53)
    h = 1 << max(0, right.bit_length() - 53)
    return q + int(t <= g), n - q - int(t <= h)


def run(helper, n, x, y):
    try:
        return helper(n, y, x)
    except (TypeError, ValueError) as exc:
        return type(exc).__name__, str(exc).split(",")[0]


def validate(patched, n, x, y, counts):
    a = int(x * D)
    assert a + int(y * D) == D
    assert x == a / D and y == (D - a) / D
    assert quota_model(n, a) == counts
    if sum(counts) > n:
        assert run(original, n, x, y)[0] == "ValueError"
    elif counts[0] > 0:
        assert original(n, y, x) == counts
    q = a * n // D
    expected = counts if sum(counts) == n else (q, n - q)
    if expected[0] > 0:
        assert patched(n, y, x) == expected
    else:
        assert run(patched, n, x, y)[0] == "ValueError"


def sweep(patched, pairs):
    records = Counter()
    changed = set()
    for x, y in pairs:
        a = int(x * D)
        exact = x == a / D and y == (D - a) / D
        for n in range(100, 10001):
            c = floor(x * n), ceil(y * n)
            e = sum(c) - n
            assert min(c) > 0 and abs(e) <= 1
            records["all"] += 1
            records["omitted"] += int(e < 0)
            records["rejected"] += int(e > 0)
            if exact:
                assert quota_model(n, a) == c
                records["exact"] += 1
                records["loss"] += int(e < 0)
                records["over"] += int(e > 0)
                records["both"] += int(e == 0 and c[0] != a * n // D)
                if e:
                    changed.add(x)
                    validate(patched, n, x, y, c)
            elif e:
                assert run(patched, n, x, y) == run(original, n, x, y)
    print("sweep", dict(records))
    print("exact train fractions with coverage failures", sorted(changed))


def boundary_tests(patched):
    rng = Random(727)
    errors = Counter()
    for _ in range(30000):
        n = rng.randrange(2, 2 ** rng.randint(2, 52) + 1)
        k = rng.randrange(1, n)
        a = (k * D) // n + rng.randrange(-1, 2)
        x, y = a / D, (D - a) / D
        c = floor(x * n), ceil(y * n)
        validate(patched, n, x, y, c)
        errors[sum(c) - n] += 1
    assert set(errors) == {-1, 0, 1}
    print("targeted boundary trials, excess frequencies", sorted(errors.items()))


def controls(patched):
    cases = [
        (100, 0.4, 0.4),
        (100, 0.35, 0.65),
        (100, 40, 60),
        (100, 1, 0.3),
        (100, 0.7, 20),
        (100, 91, 10),
        (100, 0.9, 0.4),
        (20, None, 0.25),
        (20, 0.75, None),
        (20, 0.01, 0.5),
        (100, 0.93, 0.07),
        (90, 0.7, 0.3),
        (10, 0.7, 0.29999999999999993),
        (10, 1 - 0.8, np.nextafter(0.8, 0)),
        (10, 0.75, 0.0),
        (1000, np.float32(0.25), np.float32(0.25)),
    ]
    for n, x, y in cases:
        assert run(patched, n, x, y) == run(original, n, x, y)
    for t in [int, np.int32, np.int64]:
        assert patched(t(180), 0.65, 0.35) == (62, 118)
    for f in [np.float16, np.float32, np.float64]:
        x = f(1) - f(0.8)
        y = f(0.8)
        assert sum(patched(10, y, x)) == 10
    print("subsampling, integral, omitted-size, validation and scalar controls passed")


if __name__ == "__main__":
    fixed = compiled()["_validate_shuffle_split"]
    controls(fixed)
    boundary_tests(fixed)
    print("percent literals, n from 100 through 10000")
    sweep(fixed, [(i / 100, (100 - i) / 100) for i in range(1, 100)])
    print("test fraction at least half, train computed by subtraction")
    sweep(fixed, [(1 - i / 100, i / 100) for i in range(50, 100)])
