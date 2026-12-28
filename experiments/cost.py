"""Alternate the release and patched helpers outside the cost of patch compilation."""

from statistics import median
from timeit import timeit

from correction import compiled
from sklearn.model_selection._split import _validate_shuffle_split as original


def bench(n, train, test, helper):
    times = [[], []]
    calls = 20000
    for trial in range(10):
        for i in (trial % 2, 1 - trial % 2):
            validate = [original, helper][i]
            elapsed = timeit(
                lambda validate=validate: validate(n, test, train), number=calls
            )
            times[i].append(elapsed / calls * 1e6)
    print(n, train, test, *(round(median(row), 3) for row in times))


if __name__ == "__main__":
    patch = compiled()["_validate_shuffle_split"]
    print("n train test, median microseconds per call, release and guarded")
    for case in [
        (180, 0.35, 0.65),
        (180, 0.4, 0.6),
        (100, 0.4, 0.4),
        (180, None, 0.25),
        (100, 70, 30),
    ]:
        bench(*case, patch)
