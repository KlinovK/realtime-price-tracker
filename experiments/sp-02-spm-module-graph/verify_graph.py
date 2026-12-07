#!/usr/bin/env python3
"""Check the SP-02 candidate graph using SwiftPM's dumped manifest metadata."""

import argparse
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent
TCA = "ComposableArchitecture"
ALLOWED = {
    "CIDomain": set(),
    "CIApplicationServices": {"CIDomain"},
    "Networking": {"CIDomain", "CIApplicationServices"},
    "Persistence": {"CIDomain", "CIApplicationServices"},
    "DesignSystem": set(),
    "MarketsFeature": {"CIDomain", "CIApplicationServices", TCA},
    "AssetDetailsFeature": {"CIDomain", TCA},
    "PortfolioFeature": {"CIDomain", TCA},
    "AIAnalysisFeature": {TCA},
    "AppFeature": {
        "CIDomain", "CIApplicationServices", "Networking", "Persistence",
        "DesignSystem", "MarketsFeature", "AssetDetailsFeature", "PortfolioFeature",
        "AIAnalysisFeature", TCA,
    },
}
EXTERNAL_IMPORTS = {"SwiftUI", TCA}


def dependencies(target):
    result = set()
    for dependency in target["dependencies"]:
        if "byName" in dependency:
            result.add(dependency["byName"][0])
        elif "product" in dependency:
            result.add(dependency["product"][0])
        else:
            raise ValueError(f"unknown dependency shape: {dependency}")
    return result


def check(manifest, source_root):
    targets = {target["name"]: target for target in manifest["targets"]}
    errors = []
    if set(targets) != set(ALLOWED) | {"CoinInsightSP02Tests"}:
        errors.append("unexpected target set")
    for name, allowed in ALLOWED.items():
        if name not in targets:
            continue
        actual = dependencies(targets[name])
        unexpected = actual - allowed
        if unexpected:
            errors.append(f"{name} prohibited dependency: {sorted(unexpected)}")
        directory = source_root / (targets[name].get("path") or f"Sources/{name}")
        for source in directory.rglob("*.swift"):
            for module in re.findall(r"^import\s+(\w+)", source.read_text(), re.MULTILINE):
                if module in ALLOWED and module not in actual:
                    errors.append(f"{source.relative_to(source_root)} undeclared import: {module}")
                if name == "CIDomain" and module not in {"Swift"}:
                    errors.append(f"CIDomain prohibited import: {module}")
                if name == "AIAnalysisFeature" and module not in (actual | EXTERNAL_IMPORTS):
                    errors.append(f"AIAnalysisFeature prohibited import: {module}")
    edges = {name: dependencies(targets[name]) & set(ALLOWED) for name in ALLOWED if name in targets}
    visiting, visited = set(), set()

    def visit(name):
        if name in visiting:
            errors.append(f"cycle at {name}")
            return
        if name in visited:
            return
        visiting.add(name)
        for child in edges.get(name, set()):
            visit(child)
        visiting.remove(name)
        visited.add(name)

    for name in edges:
        visit(name)
    return errors, edges


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest-json", type=pathlib.Path)
    args = parser.parse_args()
    if args.manifest_json:
        manifest = json.loads(args.manifest_json.read_text())
    else:
        manifest = json.loads(subprocess.check_output(["swift", "package", "dump-package"], cwd=ROOT))
    errors, edges = check(manifest, ROOT)
    for name, dependencies_ in edges.items():
        print(f"{name}: {', '.join(sorted(dependencies_)) or '(none)'}")
    if errors:
        for error in errors:
            print(f"FAIL: {error}", file=sys.stderr)
        return 1
    print("PASS: candidate graph and source imports")
    return 0


if __name__ == "__main__":
    sys.exit(main())
