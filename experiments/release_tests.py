"""Run the wheel's split tests in a fresh process for each mode."""

import sys
from contextlib import nullcontext
from pathlib import Path

import pytest
from correction import corrected
from sklearn.model_selection import _split

if __name__ == "__main__":
    if sys.argv[1:] not in ([], ["--baseline"]):
        raise SystemExit("usage: release_tests.py [--baseline]")
    suite = Path(_split.__file__).parent / "tests" / "test_split.py"
    with nullcontext() if sys.argv[1:] else corrected():
        raise SystemExit(
            pytest.main(
                [
                    "-q",
                    "--rootdir",
                    str(suite.parents[2]),
                    "--confcutdir",
                    str(suite.parents[2]),
                    "-rs",
                    "-p",
                    "no:cacheprovider",
                    str(suite),
                ]
            )
        )
