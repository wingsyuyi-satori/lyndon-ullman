"""Audit the built library. Run with lake env python verify.py [--kernels]."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time
import tempfile
from collections import Counter

ROOT = Path(__file__).resolve().parent
BUILD = ROOT / ".lake" / "verification"
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
INTERFACES = {"Audit.kimKoberda", "Audit.rational", "Audit.kernel"}
TARGETS = {
    "LU.lyndon_ullman_relation",
    "LU.lyndon_ullman_kernel",
    "LU.lyndon_ullman",
    "LU.lyndon_ullman_real",
    "LU.lyndon_ullman_not_free",
    "LU.lyndon_ullman_explicit",
    "LU.lyndon_ullman_matrices",
    "LU.kim_koberda",
}
LEAN_REV = "eb6cafb7290e8bd5f2937522d8d804f58f02bafc"


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def check_source():
    files = []
    for folder, dirs, names in os.walk(ROOT):
        # Exclude dependencies and build products, including the proof exports.
        dirs[:] = [d for d in dirs if d not in {".lake", ".git"}]
        files.extend(Path(folder) / name for name in names if name.endswith(".lean"))
    require(ROOT / "Statement.lean" in files, "Missing independent Statement.lean")
    banned = re.compile(
        r"\b(?:sorry|admit|axiom|constant|unsafe|native_decide|ofReduceBool|ofReduceNat|"
        r"implemented_by|extern|initialize|run_tac|run_cmd|sorryAx)\b"
    )
    for path in sorted(files):
        source = path.read_text(encoding="utf-8")
        found = banned.search(source)
        if found:
            line = source.count("\n", 0, found.start()) + 1
            raise SystemExit(f"{path.relative_to(ROOT)}:{line}: flagged {found.group()!r}")
    print(f"Source screen passed for {len(files)} Lean files.", flush=True)


def check_output(lean, env):
    text = (ROOT / "Audit.lean").read_text(encoding="utf-8")
    expected = set(re.findall(r"^#print axioms ([\w.]+)$", text, re.M))
    require((TARGETS | INTERFACES) <= expected, "A target is missing from Audit.lean")
    require(len(expected) == 25, "Expected 22 project declarations and three interface checks")
    run = subprocess.run(
        [lean, "-t", "0", "Audit.lean"], cwd=ROOT, env=env,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    log = run.stdout.decode("utf-8")
    print(log, end="")
    require(run.returncode == 0, "Audit.lean failed")
    found = {}
    for name, axioms in re.findall(r"'([\w.]+)' depends on axioms:\s*\[([^\]]*)\]", log):
        require(name not in found, f"Duplicate axiom report for {name}")
        found[name] = set(x.strip() for x in axioms.split(","))
    require(set(found) == expected, f"Unexpected audit output for {set(found) ^ expected}")
    for name, axioms in found.items():
        require(axioms == ALLOWED, f"Unexpected axioms for {name}: {sorted(axioms)}")
    print(f"Axiom audit passed for {len(found)} declarations.", flush=True)


def inspect_export(path):
    """Identify the theorem records and axiom declarations in lean4export 3.1."""
    names = {0: ""}
    digest = hashlib.sha256()
    seen, axioms = set(), set()
    meta = None
    kinds = {"thm", "def", "inductive", "opaque", "quot", "axiom"}
    counts = Counter()
    with path.open("rb") as stream:
        for raw in stream:
            digest.update(raw)
            obj = json.loads(raw)
            for kind in obj.keys() & kinds:
                counts[kind] += 1
            if "in" in obj:
                part = obj.get("str", obj.get("num"))
                pre = names[part["pre"]]
                last = part["str"] if "str" in part else str(part["i"])
                names[obj["in"]] = (pre + "." if pre else "") + last
            elif "thm" in obj:
                seen.add(names[obj["thm"]["name"]])
            elif "axiom" in obj:
                axioms.add(names[obj["axiom"]["name"]])
            elif "meta" in obj:
                meta = obj["meta"]
    require(meta and meta["lean"]["githash"] == LEAN_REV, "Wrong Lean revision")
    require(meta["format"]["version"] == "3.1.0", "Unexpected export format")
    require(TARGETS <= seen, f"Missing theorems in export: {TARGETS - seen}")
    require(axioms == ALLOWED, f"Unexpected export axioms: {sorted(axioms)}")
    count = sum(counts.values())
    require(counts["quot"] == 4 and counts["axiom"] == 3, "Unexpected foundational records")
    require(counts["thm"] >= len(TARGETS), "Too few theorem declarations")
    print(f"Export contains {count} declarations. Counts: {dict(sorted(counts.items()))}")
    print(f"Export includes all {len(TARGETS)} targets and {sorted(axioms)}.")
    print(f"Export size is {path.stat().st_size} bytes. SHA256 {digest.hexdigest()}", flush=True)
    return digest.digest(), count


def check_digest(path, expected):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    require(digest.digest() == expected, "The export changed during replay")


def replay(tool, env):
    BUILD.mkdir(exist_ok=True, parents=True)
    # Each run owns its export and config, even when two audits run concurrently.
    folder = Path(tempfile.mkdtemp(prefix="run-", dir=BUILD))
    print(f"Audit directory: {folder.relative_to(ROOT).as_posix()}", flush=True)
    export = folder / "main.ndjson"
    cfg = folder / "nanoda.json"
    with export.open("wb") as stream:
        subprocess.run([tool("leanexport"), "LyndonUllman", "--", *sorted(TARGETS)],
                       cwd=ROOT, env=env, stdout=stream, check=True)
    fingerprint, count = inspect_export(export)
    cfg.write_text(json.dumps({
        "use_stdin": False, "export_file_path": str(export),
        "permitted_axioms": sorted(ALLOWED), "unpermitted_axiom_hard_error": True,
        "num_threads": 1, "nat_extension": True, "string_extension": True,
    }), encoding="utf-8")
    errors = []
    for name, args in [
        ("leanchecker", ["--from-export", export]),
        ("leanchecker-paranoid", ["--from-export", export]),
        ("lean4lean", ["--import", export]),
        ("nanoda_bin", [cfg]),
        ("con-ron", [export]),
        ("con-leche", [export]),
    ]:
        print(f"Running {name} ...", flush=True)
        start = time.monotonic()
        check_digest(export, fingerprint)
        run = subprocess.run([tool(name), *args], cwd=ROOT, env=env,
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        check_digest(export, fingerprint)
        output = run.stdout.decode("utf-8", errors="replace")
        print(output, end="")
        if name in {"lean4lean", "con-ron", "con-leche"}:
            # lean4lean counts the four primitive quotient records as one.
            expected = count - 3 if name == "lean4lean" else count
            reported = re.findall(r"(?:checked|accepted)\s+(\d+)\s+declarations", output)
            require(reported == [str(expected)], f"Unexpected declaration count from {name}")
        print(f"{name} exit {run.returncode} after {time.monotonic()-start:.1f} s", flush=True)
        if run.returncode:
            errors.append(name)
    require(not errors, f"Failed replays: {errors}")
    print("All six replays passed on the same export.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernels", action="store_true", help="also export and replay all targets")
    args = parser.parse_args()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    env = dict(os.environ, LEAN_NUM_THREADS="1", LEAN_ABORT_ON_PANIC="1")
    prefix = subprocess.check_output(["lean", "--print-prefix"], cwd=ROOT, env=env)
    folder = Path(prefix.decode("utf-8").strip()) / "bin"

    def tool(name):
        file = folder / (name + (".exe" if os.name == "nt" else ""))
        require(file.is_file(), f"Missing Lean tool {file}")
        return file

    version = subprocess.check_output([tool("lean"), "--version"], cwd=ROOT, env=env).decode()
    print(version, end="")
    require(LEAN_REV in version, "Use the toolchain pinned in lean-toolchain")
    check_source()
    # Ask Lake to rebuild any stale project modules before reading their declarations.
    subprocess.run([tool("lake"), "build"], cwd=ROOT, check=True)
    check_output(tool("lean"), env)
    if args.kernels:
        replay(tool, env)


if __name__ == "__main__":
    main()
