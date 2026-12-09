#!/usr/bin/env python3
"""Reproduce the study with Python 3.12+, Lean 4.19.0, and its bundled Lake.

Default: build and audit ComparativeStudy, then execute the report's separately
pinned proof projects and finite checks. --finite executes only Python checks
and explicitly records that Lean was not checked. Standard library only.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import platform
import re
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parent
WORK = ROOT / ".verification"
OUT = WORK / "results"
REPORT = "Beacon_Finite_Closure_Mathematical_Framework.md"

# Input digests identify the delivered technical artifacts. This is an integrity
# check, not a digital signature. Update these only with a deliberate revision.
# BEGIN INPUT DIGESTS
EXPECTED_INPUTS = {
    "ComparativeStudy.lean": "11ccbd796e77341c050c0a85c3643036e3fed027362ca6cddf5f02038208e873",
    "Beacon_Finite_Closure_Mathematical_Framework.md": "61ef36e4c9765b590f54b7d36cfd187a9d07499b82b1a60e22c6a71636f02080",
    "lakefile.toml": "319f83edf99cc8791fea7cea4267dbffa59093ed229021976c6e92682e882548",
    "lake-manifest.json": "cab2ef0f54bddd5cbfbd6f32512cde1416086da7bbbcc45fce5694b59066ac52",
    "lean-toolchain": "55e97be96000b5e9e290c9e74482e5e317861499a5540353ce845471bded8cea",
    ".github/workflows/ci.yml": "946b4de4e2f9430d72b4702ebe60cdd46783bef6cad82b4442b86e25c1054e6e",
    ".gitignore": "5423dab70f07d259f551f46815ada12bcec7aa4ef9b4c24c5c4e0b5170b187ef",
}
# END INPUT DIGESTS

DEPENDENCIES = {
    "responsibility-os-mathematical-foundations": (
        "https://github.com/GhostDriftTheory/responsibility-os-foundations.git",
        "7c3f08d5abd07ee00b5f48ae2601386923302387"),
    "beacon_finite_closure_economics": (
        "https://github.com/GhostDriftTheory/beacon-finite-closure-economics.git",
        "0451ddcdfe8bf546e85adfd5b2c7150aa3a0fb18"),
}
FOUNDATION_DEPENDENCIES = {
    "responsibility-os-mathematical-foundations": (
        "https://github.com/GhostDriftTheory/responsibility-os-foundations.git",
        "911660d57f20ae9a38605120375b8ca58713a096"),
}
FILE_PATTERN = re.compile(
    r"<!-- BEGIN FILE: ([^\n]+) -->\n(`{4,})[^\n]*\n(.*?)\n\2\n<!-- END FILE -->",
    re.S,
)
FORBIDDEN_LEAN = re.compile(
    r"\b(?:sorry|admit|sorryAx|axiom|native_decide|unsafe|ofReduceBool|ofReduceNat)\b"
    r"|debug\.skipKernelTC"
)
JOBS: list[dict] = []


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def safe_relative(name):
    require(isinstance(name, str) and bool(name), "Empty embedded path")
    path = PurePosixPath(name)
    require(not path.is_absolute() and not any(
        p in ("", ".", "..") for p in name.split("/")), f"Unsafe path: {name}")
    require("\\" not in name and ":" not in name and "\0" not in name,
            f"Unsafe path: {name}")
    return path


def lean_code(text):
    """Remove nested Lean comments and strings for the source escape check."""
    out = []
    index = depth = 0
    while index < len(text):
        if depth:
            if text.startswith("/-", index):
                depth += 1
                index += 2
            elif text.startswith("-/", index):
                depth -= 1
                index += 2
            else:
                out.append("\n" if text[index] == "\n" else " ")
                index += 1
        elif text.startswith("/-", index):
            depth = 1
            out.append(" ")
            index += 2
        elif text.startswith("--", index):
            while index < len(text) and text[index] != "\n":
                index += 1
        elif text[index] == '"':
            out.append(" ")
            index += 1
            while index < len(text):
                if text[index] == "\\":
                    index += 2
                elif text[index] == '"':
                    index += 1
                    break
                else:
                    index += 1
            else:
                raise RuntimeError("Unterminated Lean string")
        else:
            out.append(text[index])
            index += 1
    require(depth == 0, "Unterminated Lean comment")
    return "".join(out)


def check_lean_source(path):
    match = FORBIDDEN_LEAN.search(lean_code(path.read_text(encoding="utf-8")))
    require(match is None, f"Disallowed proof escape in {path.name}: "
            + (match.group() if match else ""))


def source_checks():
    checked = {}
    for name, expected in EXPECTED_INPUTS.items():
        safe_relative(name)
        require(re.fullmatch(r"[0-9a-f]{64}", expected) is not None,
                f"Input digest is not finalized: {name}")
        path = ROOT / name
        require(path.is_file() and not path.is_symlink(), f"Missing regular input: {name}")
        actual = sha(path.read_bytes())
        require(actual == expected, f"Input digest mismatch: {name}")
        checked[name] = actual
        if path.suffix == ".lean":
            check_lean_source(path)
    require((ROOT / "lean-toolchain").read_text().strip() == "leanprover/lean4:v4.19.0",
            "The delivered toolchain must be Lean 4.19.0")
    print("Source identity and Lean source guard: PASS", flush=True)
    return checked


def check_manifest(project, expected):
    data = json.loads((project / "lake-manifest.json").read_text())
    require(data.get("packagesDir") == ".lake/packages", "Unexpected packages directory")
    seen = {}
    for item in data["packages"]:
        name = item["name"].strip("«»")
        require(item["type"] == "git" and name in expected and name not in seen,
                f"Unexpected or duplicate dependency: {name}")
        url, revision = expected[name]
        require(item["url"] == url and item["rev"] == revision
                and item["inputRev"] == revision and item.get("subDir") is None,
                f"Dependency pin mismatch: {name}")
        seen[name] = revision
    require(set(seen) == set(expected), "Missing pinned dependency")
    return seen


def extract_report():
    source = (ROOT / REPORT).read_text(encoding="utf-8")
    items = {}
    for match in FILE_PATTERN.finditer(source):
        name = match.group(1)
        safe_relative(name)
        require(name not in items, f"Duplicate embedded file: {name}")
        items[name] = (match.group(3) + "\n").encode("utf-8")
    markers = len(re.findall(r"^<!-- BEGIN FILE: [^\n]+ -->$", source, re.M))
    require(len(items) == markers == 32, "Incomplete or unexpected report source blocks")
    target = Path(tempfile.mkdtemp(prefix="reproduction-", dir=WORK))
    for name, content in items.items():
        destination = target.joinpath(*safe_relative(name).parts)
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(content)
    baseline = json.loads(items["source_manifest.json"])["files"]
    supplemental = json.loads(items["supplement/source_manifest.json"])
    expected_names = set(baseline) | {"source_manifest.json"}
    expected_names |= {"supplement/" + name for name in supplemental}
    expected_names.add("supplement/source_manifest.json")
    require(set(items) == expected_names, "Embedded sources differ from the two manifests")
    for prefix, manifest in (("", baseline), ("supplement/", supplemental)):
        for name, expected in manifest.items():
            require(sha(items[prefix + name]) == expected,
                    f"Embedded source digest mismatch: {prefix + name}")
    for name in items:
        if name.endswith(".lean"):
            check_lean_source(target / name)
    check_manifest(target, DEPENDENCIES)
    check_manifest(target / "foundations", FOUNDATION_DEPENDENCIES)
    print("Report extraction: 32 sources; both manifests and source guards PASS", flush=True)
    return target


def run(label, argv, cwd=ROOT):
    started = time.monotonic()
    try:
        completed = subprocess.run(argv, cwd=cwd, capture_output=True, check=False,
                                   timeout=45 * 60)
        stdout, stderr, code = completed.stdout, completed.stderr, completed.returncode
    except subprocess.TimeoutExpired as error:
        stdout = error.stdout or b""
        stderr = (error.stderr or b"") + b"\nVerification job exceeded its time limit.\n"
        code = 124
    (OUT / (label + ".stdout")).write_bytes(stdout)
    (OUT / (label + ".stderr")).write_bytes(stderr)
    JOBS.append({"label": label, "argv": list(map(str, argv)),
                 "project": str(cwd.relative_to(ROOT)) or ".", "returncode": code,
                 "elapsed_seconds": round(time.monotonic() - started, 4),
                 "stdout_sha256": sha(stdout), "stderr_sha256": sha(stderr)})
    print(f"{label}: {'PASS' if code == 0 else 'FAIL'} (exit {code})", flush=True)
    if code:
        print((stdout + b"\n" + stderr)[-12000:].decode("utf-8", errors="replace"),
              file=sys.stderr, flush=True)
        raise RuntimeError(f"{label} failed; inspect .verification/results")
    return stdout


def installed_pins(project, expected):
    check_manifest(project, expected)
    for name, (_, revision) in expected.items():
        folder = project / ".lake/packages" / name
        head = run("pin-" + name, ["git", "rev-parse", "HEAD"], folder).decode().strip()
        require(head == revision, f"Installed dependency is not pinned: {name}")
        run("clean-" + name, ["git", "diff", "--exit-code", "HEAD", "--"], folder)


AUDIT = r'''import ComparativeStudy
import AssuranceEconomics
import Lean
set_option maxHeartbeats 0
set_option maxRecDepth 100000
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let base : Array Name := #[`ComparativeStudy, `AssuranceEconomics]
  for target in base do
    unless env.header.moduleNames.contains target do
      throwError "MISSING_AUDIT_MODULE={target}"
  let upstream := env.header.moduleNames.filter fun name =>
    name.toString.startsWith "ResponsibilityOS."
  unless upstream.contains `ResponsibilityOS.AssuranceEvolution do
    throwError "MISSING_ASSURANCE_EVOLUTION_IMPORT"
  let targets := base ++ upstream.qsort Name.lt
  let declarations := env.constants.toList
  let mut totalSafe := 0
  let mut totalTheorems := 0
  let mut totalRuntime := 0
  let mut allAxioms : Array Name := #[]
  for target in targets do
    let mut safe := 0
    let mut theorems := 0
    let mut runtime := 0
    let mut used : Array Name := #[]
    for (name, info) in declarations do
      let some index := env.getModuleIdxFor? name | continue
      if env.header.moduleNames[index.toNat]! != target then continue
      if info.isUnsafe then
        runtime := runtime + 1
        continue
      safe := safe + 1
      if info.isTheorem then theorems := theorems + 1
      for ax in (← collectAxioms name) do
        unless ax == `propext || ax == `Classical.choice || ax == `Quot.sound do
          throwError "UNAPPROVED_AXIOM={ax}; MODULE={target}; DECLARATION={name}"
        unless used.contains ax do used := used.push ax
        unless allAxioms.contains ax do allAxioms := allAxioms.push ax
    if safe == 0 then throwError "EMPTY_AUDIT_MODULE={target}"
    totalSafe := totalSafe + safe
    totalTheorems := totalTheorems + theorems
    totalRuntime := totalRuntime + runtime
    logInfo m!"AUDIT_MODULE={target}; SAFE={safe}; THEOREMS={theorems}; RUNTIME_ONLY={runtime}; AXIOMS={used.qsort Name.lt |>.toList}"
  logInfo m!"AUDIT_TOTAL_MODULES={targets.size}; SAFE={totalSafe}; THEOREMS={totalTheorems}; RUNTIME_ONLY={totalRuntime}; AXIOMS={allAxioms.qsort Name.lt |>.toList}"
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--finite", action="store_true",
                        help="Run Python finite checks only; do not claim Lean verification")
    args = parser.parse_args()
    require(not WORK.is_symlink() and not OUT.is_symlink(),
            "Generated work directories must not be symlinks")
    OUT.mkdir(parents=True, exist_ok=True)
    success = False
    inputs = {}
    reproduction = None
    inherited = supplemental = None
    supplemental_results = {}
    error_text = None
    start = time.monotonic()
    try:
        require(sys.version_info >= (3, 12), "Python 3.12 or newer is required")
        require(__debug__ and not sys.flags.optimize and not os.environ.get("PYTHONOPTIMIZE"),
                "Assertions must be enabled: omit -O and unset PYTHONOPTIMIZE")
        inputs = source_checks()
        check_manifest(ROOT, DEPENDENCIES)
        reproduction = extract_report()
        if not args.finite:
            version = run("lean-version", ["lean", "--version"]).decode()
            require("version 4.19.0," in version, "Lean 4.19.0 is required")
            lake_version = run("lake-version", ["lake", "--version"]).decode()
            require("Lean version 4.19.0)" in lake_version,
                    "Lake bundled with Lean 4.19.0 is required")
            run("study-build", ["lake", "--wfail", "build"])
            installed_pins(ROOT, DEPENDENCIES)
            audit_file = WORK / "StudyAudit.lean"
            audit_file.write_text(AUDIT, encoding="utf-8")
            run("study-axioms", ["lake", "env", "lean", "-DwarningAsError=true",
                                 str(audit_file)])
        command = [sys.executable, "verify.py"] + ([] if args.finite else ["--lean"])
        run("report-verification", command, reproduction)
        inherited = json.loads((reproduction / "results/receipt.json").read_text())
        require(inherited["success"] and inherited["requested_lean"] == (not args.finite),
                "Report verification receipt does not match the requested mode")
        require(len(inherited["jobs"]) == (8 if args.finite else 24)
                and all(job["returncode"] == 0 for job in inherited["jobs"]),
                "The report verification must execute every required job successfully")
        run("supplement-verification", [sys.executable, "supplement/verify_supplement.py"],
            reproduction)
        supplemental = json.loads((reproduction / "supplement/results/receipt.json").read_text())
        require(supplemental["success"] and len(supplemental["jobs"]) == 2
                and all(job["returncode"] == 0 for job in supplemental["jobs"]),
                "Supplemental verification did not succeed")
        for name in ("beacon_math_validation", "scope_checks"):
            result = json.loads((reproduction / f"supplement/results/{name}.stdout.json").read_text())
            require(result["errors"] == 0, f"Supplemental check reported errors: {name}")
            supplemental_results[name] = result
        (OUT / "report-receipt.json").write_text(json.dumps(inherited, indent=2) + "\n")
        (OUT / "supplement-receipt.json").write_text(json.dumps(supplemental, indent=2) + "\n")
        success = True
    except Exception as error:
        error_text = f"{type(error).__name__}: {error}"
        print(error_text, file=sys.stderr, flush=True)
    finally:
        receipt = {"success": success, "mode": "finite-only" if args.finite else "full",
                   "lean_verified": success and not args.finite,
                   "python": sys.version, "platform": platform.platform(),
                   "verifier_sha256": sha(Path(__file__).read_bytes()),
                   "assertions_enabled": __debug__, "input_sha256": inputs,
                   "reproduction_directory": (str(reproduction.relative_to(ROOT))
                                              if reproduction else None),
                   "report_verification": inherited,
                   "supplement_verification": supplemental,
                   "supplement_results": supplemental_results,
                   "jobs": JOBS, "error": error_text,
                   "elapsed_seconds": round(time.monotonic() - start, 4),
                   "scope": "Declared mathematical models and separately pinned proof projects; "
                            "no operational-cost, human-usability, or historical-priority measurement"}
        (OUT / "receipt.json").write_text(json.dumps(receipt, ensure_ascii=False, indent=2) + "\n")
    if not success:
        raise SystemExit(1)
    print("PASS: finite Python checks only; Lean was NOT checked." if args.finite else
          "PASS: integrated Lean proof, transitive axiom audits, report proofs, and finite checks.")
    print("Receipt: .verification/results/receipt.json")


if __name__ == "__main__":
    main()
