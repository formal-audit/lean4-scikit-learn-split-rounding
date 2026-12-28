"""Apply the unified diff to a private source stream and overlay the affected functions."""

import ast
import hashlib
import subprocess
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch

import sklearn
from sklearn.model_selection import _split as impl

RELEASE = "c8906abec0bb3af831928d4c3689c904ff59ed49e5dc99c4038f72d91ec2d093"
DIFF = Path(__file__).with_name("complement.patch")


def compiled():
    source = Path(impl.__file__).read_bytes()
    if sklearn.__version__ != "1.10.0" or hashlib.sha256(source).hexdigest() != RELEASE:
        raise RuntimeError("Expected the scikit-learn 1.10.0 release implementation")
    edited = subprocess.run(
        ["patch", "--batch", "--silent", "-o", "-", str(Path(impl.__file__))],
        input=DIFF.read_bytes(),
        stdout=subprocess.PIPE,
        check=True,
    ).stdout
    tree = ast.parse(edited)
    functions = [
        f
        for f in tree.body
        if isinstance(f, ast.FunctionDef) and f.name in {"_validate_shuffle_split"}
    ]
    if len(functions) != 1:
        raise RuntimeError("Unexpected module layout")
    namespace = vars(impl).copy()
    exec(  # noqa: S102
        compile(ast.Module(body=functions, type_ignores=[]), str(DIFF), "exec"),
        namespace,
    )
    return {f.name: namespace[f.name] for f in functions}


@contextmanager
def corrected():
    """Use in a single-threaded test process. Installed files stay unchanged."""
    with patch.multiple(impl, **compiled()):
        yield
