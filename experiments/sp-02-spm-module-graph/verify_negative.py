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
    graph_file = scratch / "invalid-graph.json"
    graph_file.write_text(json.dumps(manifest))
    boundary = subprocess.run(
        [sys.executable, str(ROOT / "verify_graph.py"), "--manifest-json", str(graph_file)],
        cwd=ROOT, capture_output=True, text=True, check=False,
    )
    assert boundary.returncode != 0 and "MarketsFeature prohibited dependency" in boundary.stderr
    print("PASS: prohibited MarketsFeature -> Networking edge rejected")

    package_copy = scratch / "cycle"
    shutil.copytree(ROOT, package_copy, ignore=shutil.ignore_patterns(".build", ".swiftpm"))
    package_file = package_copy / "Package.swift"
    original = package_file.read_text()
    needle = '.target(name: "CIDomain", path: "Sources/Domain")'
    assert original.count(needle) == 1
    package_file.write_text(original.replace(
        needle, '.target(name: "CIDomain", dependencies: ["AppFeature"], path: "Sources/Domain")',
    ))
    cycle = subprocess.run(
        ["swift", "package", "describe", "--package-path", str(package_copy)],
        cwd=package_copy, capture_output=True, text=True, check=False,
        env=os.environ.copy(),
    )
    assert cycle.returncode != 0 and "cyclic dependency" in cycle.stderr.lower(), cycle.stderr
    print("PASS: SwiftPM rejected CIDomain -> AppFeature cycle")
