#!/usr/bin/env python3
"""Disposable negative cases for the SP-02 boundary check and SwiftPM cycles."""

import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent
with tempfile.TemporaryDirectory(prefix="sp02-negative-") as temporary:
    scratch = pathlib.Path(temporary)
    manifest = json.loads(subprocess.check_output(["swift", "package", "dump-package"], cwd=ROOT))
    markets = next(target for target in manifest["targets"] if target["name"] == "MarketsFeature")
    markets["dependencies"].append({"byName": ["Networking", None]})
    if sum(dependency.get("byName", [None])[0] == "Networking" for dependency in markets["dependencies"]) != 1:
        raise SystemExit("FAIL: forbidden-edge mutation was not applied exactly once")
    graph_file = scratch / "invalid-graph.json"
    graph_file.write_text(json.dumps(manifest))
    boundary = subprocess.run(
        [sys.executable, str(ROOT / "verify_graph.py"), "--manifest-json", str(graph_file)],
        cwd=ROOT, capture_output=True, text=True, check=False,
    )
    if boundary.returncode == 0 or "MarketsFeature prohibited dependency" not in boundary.stderr:
        raise SystemExit(f"FAIL: forbidden edge was not rejected for the expected reason (exit {boundary.returncode}): {boundary.stderr.strip()}")
    print("PASS: prohibited MarketsFeature -> Networking edge rejected")

    package_copy = scratch / "cycle"
    shutil.copytree(ROOT, package_copy, ignore=shutil.ignore_patterns(".build", ".swiftpm"))
    package_file = package_copy / "Package.swift"
    original = package_file.read_text()
    needle = '.target(name: "CIDomain", path: "Sources/Domain")'
    replacement = '.target(name: "CIDomain", dependencies: ["AppFeature"], path: "Sources/Domain")'
    if original.count(needle) != 1:
        raise SystemExit("FAIL: cycle mutation source was not found exactly once")
    mutated = original.replace(needle, replacement)
    if mutated.count(replacement) != 1:
        raise SystemExit("FAIL: cycle mutation was not applied exactly once")
    package_file.write_text(mutated)
    cycle = subprocess.run(
        ["swift", "package", "describe", "--package-path", str(package_copy)],
        cwd=package_copy, capture_output=True, text=True, check=False,
        env=os.environ.copy(),
    )
    if cycle.returncode == 0 or "cyclic dependency" not in cycle.stderr.lower():
        raise SystemExit(f"FAIL: cycle was not rejected for the expected reason (exit {cycle.returncode}): {cycle.stderr.strip()}")
    print("PASS: SwiftPM rejected CIDomain -> AppFeature cycle")
