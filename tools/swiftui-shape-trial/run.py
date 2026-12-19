#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Run the one-off language experiment after make build."""
import json
from pathlib import Path
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent


def run(label, command, expected_diagnostic=None, limited=True):
    start = time.monotonic()
    print(label, flush=True)
    prefix = [str(ROOT / "harness/limited")] if limited else []
    result = subprocess.run([*prefix, *map(str, command)],
                            cwd=ROOT, stdin=subprocess.DEVNULL,
                            stderr=subprocess.PIPE if expected_diagnostic else None, text=True)
    print(f"{label}: status={result.returncode}, elapsed={time.monotonic() - start:.3f}s",
          flush=True)
    if expected_diagnostic:
        print(result.stderr, end="", flush=True)
        if result.returncode != 1 or expected_diagnostic not in result.stderr:
            print("expected actor isolation diagnostic was not produced", flush=True)
            return 1
        return 0
    return result.returncode


def main():
    flags = json.loads((ROOT / ".build/nashi-target/flags.json").read_text())
    compiler = [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                *flags["swiftc_flags"]]
    if run("compiler version", [flags["swiftc"], "--version"]):
        return 1
    if run("resource limits", [ROOT / "harness/limited", "--limits"], limited=False):
        return 1
    with tempfile.TemporaryDirectory(prefix="swiftui-shape-", dir=ROOT / ".build") as temp:
        output = Path(temp)
        for mode in ("-Onone", "-O"):
            if run(f"{mode} library", [*compiler, mode, "-parse-as-library",
                                       "-enable-library-evolution", "-module-name", "TrialViews",
                                       "-emit-module", "-emit-module-path", output / "TrialViews.swiftmodule",
                                       "-emit-library", HERE / "TrialViews.swift",
                                       *flags["link_flags"], "-o", output / "libTrialViews.so"]):
                return 1
            if run(f"{mode} client", [*compiler, mode, "-parse-as-library",
                                      "-I", output, "-L", output, "-lTrialViews",
                                      "-Xlinker", "-rpath", "-Xlinker", output,
                                      HERE / "TrialApp.swift", *flags["link_flags"],
                                      "-o", output / "trial"]):
                return 1
            if run(f"{mode} run", [output / "trial"]):
                return 1
        return run("nonisolated caller", [*compiler, "-I", output, "-typecheck",
                                         HERE / "Isolation.swift"],
                   expected_diagnostic="error: call to main actor-isolated instance method 'render()' in a synchronous nonisolated context")


if __name__ == "__main__":
    raise SystemExit(main())
