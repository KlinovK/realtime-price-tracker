#!/usr/bin/env python3
"""Prove the file-backed exactness test rejects an accidental Double encoding."""

from pathlib import Path
import shutil
import subprocess
import tempfile


package = Path(__file__).resolve().parent
relative_source = Path("Sources/CoinInsightSP04/DecimalProbe.swift")
original = "canonicalText = DecimalProbe.canonical(native)"
defective = "canonicalText = String(NSDecimalNumber(decimal: native).doubleValue)"

with tempfile.TemporaryDirectory(prefix="sp04-regression-") as temporary:
    fixture = Path(temporary) / "package"
    shutil.copytree(package, fixture, ignore=shutil.ignore_patterns(".build"))
    source = fixture / relative_source
    contents = source.read_text()
    if contents.count(original) != 1:
        raise SystemExit("FAIL: expected encoding mutation site missing or ambiguous")
    source.write_text(contents.replace(original, defective))
    if defective not in source.read_text():
        raise SystemExit("FAIL: encoding mutation was ineffective")
    command = [
        "swift", "test", "--package-path", str(fixture),
        "--scratch-path", str(Path(temporary) / "build"),
        "--filter", "DecimalProbeTests/testFileBackedNativeAndStringRoundTrip",
    ]
    result = subprocess.run(command, capture_output=True, text=True, check=False)
    output = result.stdout + result.stderr
    if result.returncode == 0:
        raise SystemExit("FAIL: defective Double encoding passed exact round-trip test")
    if "XCTAssertEqual failed" not in output or "Test Suite 'Selected tests' failed" not in output:
        raise SystemExit("FAIL: verifier rejected fixture for an unrelated reason\n" + output[-3000:])
    print("PASS: Double-encoded fixture failed exact file-backed round-trip assertions")

if Path(temporary).exists():
    raise SystemExit("FAIL: temporary fixture was not removed")
print("PASS: temporary fixture removed")
