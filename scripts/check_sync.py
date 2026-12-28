"""Check the public proof interface, theorem map, axiom transcript and document links."""

import json
import re
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
LIB = "SplitRounding"
PAL = ROOT / "Palomar"
DOC = ROOT / "docs"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def check_interface():
    cfg = json.loads((PAL / "comparator.json").read_text())
    names = cfg["theorem_names"]
    require(
        names and len(names) == len(set(names)), "Comparator list is empty or repeated"
    )
    require(
        set(cfg["permitted_axioms"]) == {"propext", "Quot.sound", "Classical.choice"},
        "Unexpected axiom allowlist",
    )
    require(cfg["enable_nanoda"], "Independent kernel disabled")
    challenge = (PAL / "Challenge.lean").read_text()
    defs = (ROOT / LIB / "Defs.lean").read_text()
    require(challenge.startswith(defs + "\n"), "Challenge definitions differ")
    require(
        len(challenge.splitlines()) <= 1000 and len(challenge.encode()) <= 102400,
        "Challenge exceeds source limits",
    )
    for side in ("Challenge", "Solution"):
        require(
            cfg[side.lower() + "_module"] == f"Palomar.{side}",
            side + " module mismatch",
        )
        text = (PAL / (side + ".lean")).read_text()
        require(
            "namespace " + LIB + "Challenge\n" in text, "Missing comparison namespace"
        )
        actual = re.findall(r"^theorem (\w+)\b", text, flags=re.MULTILINE)
        require(
            [LIB + "Challenge." + key for key in actual] == names,
            side + " target mismatch",
        )
    modules = {
        file.relative_to(ROOT).with_suffix("").as_posix().replace("/", ".")
        for file in (ROOT / LIB).rglob("*.lean")
    }
    audit = (ROOT / "scripts/Audit.lean").read_text()
    imports = set(re.findall(r"^import all (.*)$", audit, flags=re.MULTILINE))
    require(
        imports == modules | {LIB, "Palomar.Solution"}, "Incomplete audit import list"
    )
    for module in imports | {"scripts.Audit"}:
        src = (ROOT / (module.replace(".", "/") + ".lean")).read_text()
        require(src.startswith("module\n"), f"No module header in {module}")
        require(
            not re.search(
                r"\b(sorry|admit|axiom(?=\s+\w+\s*[:(])|native_decide|implemented_by)\b",
                src,
            ),
            f"Check proof dependencies in {module}",
        )
    logged = (DOC / "results/lean.txt").read_text()
    require(
        sorted(re.findall(r"^(\S+) uses ", logged, flags=re.MULTILINE)) == sorted(names),
        "Axiom transcript differs from Comparator targets",
    )
    return names


def check_documents(names):
    meta = (PAL / "formalization.yaml").read_text()
    mapping = re.findall(
        r'    - source: "([^"]+)"\n      lean: (\S+)\n'
        r"      module: Palomar\.Solution\n      status: proved",
        meta,
    )
    require([key for _, key in mapping] == names, "Check metadata alignment")
    tex = (DOC / "paper/main.tex").read_text()
    labels = re.findall(r"\\label\{(thm:[^}]+)\}", tex)
    require(
        set(labels) == {tag for tag, _ in mapping} and len(labels) == len(set(labels)),
        "Check theorem labels",
    )
    require(
        tex.count(r"\begin{theorem}") == tex.count(r"\begin{proof}") == len(labels),
        "Check manuscript proof coverage",
    )
    guide = (DOC / "results.md").read_text()
    for _, full in mapping:
        name = full.split(".")[-1]
        require(
            "`" + name + "`" in guide and ("\\lean{" + name + "}") in tex,
            f"Unmapped theorem {full}",
        )
    require((DOC / "paper/main.pdf").read_bytes().startswith(b"%PDF"), "Missing PDF")
    for page in [ROOT / "README.md", *DOC.rglob("*.md")]:
        for raw in re.findall(r"\]\(([^)]+)\)", page.read_text()):
            part = urlsplit(raw)
            if not part.scheme and part.path:
                target = (page.parent / unquote(part.path)).resolve()
                require(
                    target.is_relative_to(ROOT) and target.exists(),
                    f"{page.name} links to {raw}",
                )


if __name__ == "__main__":
    check_documents(check_interface())
    print("Proof interface, manuscript, theorem map and local links agree.")
