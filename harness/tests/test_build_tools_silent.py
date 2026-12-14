# SPDX-License-Identifier: Apache-2.0
"""The normal build requires silent framework tools whenever it runs them."""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
FRAMEWORKS = "Sources/ObjCRuntime/build-frameworks"
UIKIT = "Sources/UIKit/build-module"


class BuildToolsSilentTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-build-tools-")
        self.addCleanup(scratch.cleanup)
        self.tree = Path(scratch.name)
        subprocess.run(["git", "init", "-q"], cwd=self.tree, check=True, timeout=10)
        for name in ("tools/build", "harness/checkout_env.py", "toolchain/SWIFT_VERSION"):
            destination = self.tree / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, destination)
        (self.tree / "ThirdParty").mkdir()
        (self.tree / "Sources/Combine").mkdir(parents=True)
        self.script("harness/limited", 'printf "limiter notice\\n" >&2\n'
                    'if [ "$1" = swift ]; then exit 0; fi\nexec "$@"\n')
        self.script(FRAMEWORKS, "exit 0\n")
        flags = dict(version=1, triple="stand-in", swiftc="/bin/true", clang="/bin/true",
                     swiftc_flags=[], clang_flags=[], link_flags=[])
        self.script(UIKIT, 'mkdir -p "$4"\n'
                    f"""printf '%s\\n' '{json.dumps(flags)}' > "$4/flags.json"\n""")
        probekit = self.tree / "conformance/ProbeKit/Linux/target.py"
        probekit.parent.mkdir(parents=True)
        probekit.write_text("pass\n")

    def script(self, name, body):
        path = self.tree / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("#!/bin/sh\nset -eu\n" + body)
        path.chmod(0o755)

    def build(self, status):
        done = subprocess.run(["python3", "tools/build", "--json", "--cpus", "1"],
                              cwd=self.tree, capture_output=True, text=True, timeout=10)
        self.assertEqual(done.returncode, status, done.stdout + done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(report["ok"], status == 0)
        self.assertEqual(report["target_ok"], status == 0)
        return report, Path(report["log"]).read_bytes()

    def test_silent_build_then_reuses_current_output(self):
        _, log = self.build(0)
        self.assertIn(f"$ {self.tree / FRAMEWORKS} --out ".encode(), log)
        self.assertIn(f"$ {self.tree / UIKIT} --frameworks ".encode(), log)
        self.assertIn(b"\nlimiter notice\n", log)
        _, log = self.build(0)
        self.assertNotIn(FRAMEWORKS.encode(), log)
        self.assertNotIn(UIKIT.encode(), log)

    def test_either_tool_fails_on_output_to_either_stream(self):
        for tool in (FRAMEWORKS, UIKIT):
            for stream in (1, 2):
                with self.subTest(tool=tool, stream=stream):
                    path = self.tree / tool
                    original = path.read_text()
                    try:
                        self.script(tool, f"printf 'stand-in output\\n' >&{stream}\n")
                        report, log = self.build(3)
                    finally:
                        path.write_text(original)
                    self.assertIn(b"\nstand-in output\n", log)
                    self.assertIn(f"tools/build: error: {tool} ended with status 0 but wrote output:\n"
                                  "stand-in output\n", report["tail"])

    def test_single_byte_without_newline_fails(self):
        self.script(FRAMEWORKS, "printf ' ' >&2\n")
        report, log = self.build(3)
        self.assertIn(b"\n \n", log)
        self.assertIn(f"{FRAMEWORKS} ended with status 0 but wrote output:\n \n", report["tail"])

    def test_nonzero_status_keeps_existing_diagnostic(self):
        self.script(UIKIT, "printf 'stand-in failure\\n' >&2\nexit 7\n")
        report, log = self.build(3)
        self.assertIn(b"\nstand-in failure\n", log)
        self.assertIn(f"tools/build: error: {UIKIT} ended with status 7\n", report["tail"])


if __name__ == "__main__":
    unittest.main()
