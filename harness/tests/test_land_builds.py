#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/land builds the tip it lands when main brought code meanwhile (land-result.md, ADR-0340).

Each case is a scratch repository with the real landing, item and commit-main commands and the real
failure readers. `make check` passes at once; tools/build is a stand-in that type-checks Sources/ with
the toolchain's compiler. A script in .git/ puts another writer into a check or a build.
"""
import fcntl
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT

BUILD = "tools/build --build-tests"
COPIED = [".claude/hooks/pretool.py", "harness/land", "harness/item", "harness/commit-main", "harness/env.sh",
          "harness/checkout_env.py", "harness/check-signature", "harness/check_details.py", "harness/holdout_names.py",
          "harness/failure-origin", "harness/check_worker.py", "harness/flaky_tests.py",
          "harness/flaky_observations.py", "harness/origin_worktrees.py", "tools/check", "toolchain/SWIFT_VERSION"]
HOOK = '''root=$(cd "$(git rev-parse --git-common-dir)/.." && pwd)
slug=$(basename "$(git rev-parse --show-toplevel)")
hook="$root/.git/during-%s-$slug"
if [ -f "$hook" ]; then mv "$hook" "$hook.ran" && (cd "$root" && sh "$hook.ran") || exit 9; fi
'''
STUBS = {
    "Makefile": "check:\n\t@sh check.sh\n",
    "check.sh": HOOK % "check",
    "tools/build": '#!/bin/sh\n[ "$*" = --build-tests ] || exit 2\n' + HOOK % "build" + '''echo "$slug" >> "$root/.git/builds"
if [ -f "$root/.git/pause-$slug" ]; then
    echo $$ > "$root/.git/paused"
    while [ -f "$root/.git/pause-$slug" ]; do sleep 0.05; done
    exit 3
fi
if [ -f "$root/.git/status-$slug" ]; then exit "$(cat "$root/.git/status-$slug")"; fi
[ ! -e .build/nashi-target/stage ] || { echo "stale stage"; exit 3; }
swiftc -typecheck Sources/*.swift || { echo "tools/build: build failed"; exit 3; }
''',
    "harness/limited": '#!/bin/sh\nexec "$@"\n',
    "harness/push-main": "#!/bin/sh\nexit 0\n",
    ".gitignore": ".build/\n.worktrees/\nharness/state/\n__pycache__/\n",
    "BACKLOG.md": "- [ ] fix Demo/First -- one\n- [ ] fix Demo/Second -- two\n",
    "Sources/base.swift": "func base() {}\n",
    # The failure readers want both trees of probes; the names are put together so that this file names none.
    **{"/".join(["conformance", tree, ".keep"]): "" for tree in ("holdout", "probes")},
}


class LandBuildsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        for path in COPIED:
            (self.root / path).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / path, self.root / path)
        for path, text in STUBS.items():
            self.write(path, text)
            if text.startswith("#!"):
                (self.root / path).chmod(0o755)
        self.env = {key: value for key, value in os.environ.items() if not key.startswith(("NASHI_RUN", "NASHI_ITEM"))}
        self.git("init", "-qb", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        self.git("add", ".")
        self.git("commit", "-qm", "fixture")

    def git(self, *args, where=None):
        return subprocess.run(["git", *args], cwd=where or self.root, check=True, capture_output=True,
                              text=True, timeout=HANG_LIMIT).stdout

    def write(self, path, text):
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
        (self.root / path).write_text(text)

    def item(self, name, path, text):
        subprocess.run(["harness/item", "start", "Demo/" + name], cwd=self.root, env=self.env, check=True,
                       capture_output=True, timeout=HANG_LIMIT)
        wt = f".worktrees/Demo_{name}"
        self.write(f"{wt}/{path}", text)
        self.git("add", "--", path, where=self.root / wt)
        self.git("commit", "-qm", "add " + path, where=self.root / wt)

    def during(self, phase, name, script):
        self.write(f".git/during-{phase}-Demo_{name}", "set -e\n" + script)

    def writes(self, path, text="// another writer\n"):
        """The script of another writer that commits one file on main."""
        return (f"mkdir -p {os.path.dirname(path) or '.'}\nprintf '%s' '{text}' > {path}\n"
                f"timeout 60 harness/commit-main {path} -m 'write {path}' >/dev/null\n")

    def land(self, name):
        done = subprocess.run(["harness/land", "Demo/" + name], cwd=self.root, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertTrue(done.stdout, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(done.returncode, 0 if report["status"] == "merged" else 1, report)
        return report

    def builds(self):
        path = self.root / ".git/builds"
        return path.read_text().split() if path.exists() else []

    def on_main(self):
        return self.git("ls-tree", "-r", "--name-only", "main").split()

    def lands_first_during_the_check_of_second(self, first, second):
        self.item("First", "Sources/first.swift", first)
        self.item("Second", "Sources/second.swift", second)
        self.during("check", "Second", "harness/land Demo/First > .git/first.json\n")
        report = self.land("Second")
        self.assertEqual(json.loads((self.root / ".git/first.json").read_text())["status"], "merged")
        self.assertIn("Sources/first.swift", self.on_main())
        return report

    def test_second_of_two_items_with_the_same_declaration_fails_as_its_own_build_failure(self):
        report = self.lands_first_during_the_check_of_second("func greet() {}\n", "func greet() {}\n")
        self.assertEqual(report["status"], "check-failed", report)
        self.assertNotIn("Sources/second.swift", self.on_main())
        self.assertEqual(self.builds(), ["Demo_Second"])
        self.assertGreater(report["built_s"], 0)
        self.assertGreaterEqual(report["waited_s"], 0)
        output = Path(report["output"]).read_text()
        self.assertIn("invalid redeclaration of 'greet()'", output)

        wt = self.root / ".worktrees/Demo_Second"
        signed = subprocess.run([self.root / "harness/check-signature", report["output"]], cwd=wt, env=self.env,
                                check=True, capture_output=True, text=True, timeout=HANG_LIMIT)
        units = json.loads(signed.stdout)["units"]
        self.assertEqual([unit[0] for unit in units], [BUILD])
        self.assertIn("error: invalid redeclaration of 'greet()'", units[0][1])

        origin = subprocess.run(["harness/failure-origin", "Demo/Second"], cwd=self.root, env=self.env,
                                check=True, capture_output=True, text=True, timeout=HANG_LIMIT)
        answer = json.loads(origin.stdout)
        self.assertNotIn("unavailable", answer)
        self.assertEqual((answer["item"], answer["main"], answer["varying"]), (units, [], []))

    def test_two_items_that_do_not_clash_both_land_and_the_second_builds(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.item("Second", "Sources/second.swift", "func second() {}\n")
        self.during("check", "Second", "harness/land Demo/First > .git/first.json\n"
                    "mkdir -p .worktrees/Demo_Second/.build/nashi-target/stage\n")
        report = self.land("Second")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(self.builds(), ["Demo_Second"])
        self.assertGreater(report["built_s"], 0)
        self.assertLessEqual({"Sources/first.swift", "Sources/second.swift"}, set(self.on_main()))

    def test_record_files_alone_on_main_need_no_build(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("docs/note.md") + self.writes("NOTICE"))
        report = self.land("First")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(self.builds(), [])
        self.assertNotIn("built_s", report)
        self.assertNotIn("waited_s", report)
        self.assertLessEqual({"Sources/first.swift", "docs/note.md", "NOTICE"}, set(self.on_main()))

    def test_item_of_record_files_alone_needs_no_build(self):
        self.item("First", "docs/note.md", "note\n")
        self.during("check", "First", self.writes("Sources/other.swift"))
        self.assertEqual(self.land("First")["status"], "merged")
        self.assertEqual(self.builds(), [])

    def test_backlog_commit_during_the_build_does_not_wait_for_it(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("Sources/other.swift"))
        # commit-main under `timeout` fails the build if the landing holds its lock.
        self.during("build", "First", self.writes("BACKLOG.md", "# during the build\n"))
        report = self.land("First")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(self.builds(), ["Demo_First"])
        self.assertEqual(self.git("show", "main:BACKLOG.md"), "# during the build\n")
        self.assertIn("Sources/first.swift", self.on_main())

    def test_code_brought_during_the_build_is_built_again(self):
        self.item("First", "Sources/first.swift", "func greet() {}\n")
        self.during("check", "First", self.writes("Sources/other.swift"))
        self.during("build", "First", self.writes("Sources/late.swift", "func greet() {}\n"))
        report = self.land("First")
        # The first build's worktree does not hold the late file; the second rebase brings it.
        self.assertEqual(report["status"], "check-failed", report)
        self.assertEqual(self.builds(), ["Demo_First", "Demo_First"])
        self.assertNotIn("Sources/first.swift", self.on_main())

    def test_a_build_that_could_not_run_is_an_error(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("Sources/other.swift"))
        self.write(".git/status-Demo_First", "2")
        report = self.land("First")
        self.assertEqual(report["status"], "error", report)
        self.assertIn(f"{BUILD} exited 2", report["reason"])
        self.assertNotIn("Sources/first.swift", self.on_main())

    def start(self, name):
        process = subprocess.Popen(["harness/land", "Demo/" + name], cwd=self.root, env=self.env,
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True)

        def stop():
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            process.communicate(timeout=HANG_LIMIT)

        self.addCleanup(stop)
        return process

    def wait_for(self, condition, process):
        deadline = time.monotonic() + HANG_LIMIT
        while not condition():
            self.assertIsNone(process.poll(), "the landing ended first")
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.05)

    def test_a_landing_that_builds_waits_in_line_without_the_main_lock(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("Sources/other.swift"))
        with open(self.root / ".git/nashi-land.lock", "w") as line:
            fcntl.flock(line, fcntl.LOCK_EX)
            process = self.start("First")
            # /proc/locks marks a blocked request with "->".
            self.wait_for(lambda: any(fields[1] == "->" and fields[5] == str(process.pid)
                                      for fields in map(str.split, Path("/proc/locks").read_text().splitlines())),
                          process)
            self.assertEqual(self.builds(), [])
            with open(self.root / ".git/nashi-main.lock", "w") as main:
                fcntl.flock(main, fcntl.LOCK_EX | fcntl.LOCK_NB)
            time.sleep(0.2)
        said, errors = process.communicate(timeout=HANG_LIMIT)
        report = json.loads(said)
        self.assertEqual(report["status"], "merged", (report, errors))
        self.assertGreaterEqual(report["waited_s"], 0.2)
        self.assertEqual(self.builds(), ["Demo_First"])

    def test_the_lock_of_a_killed_holder_is_free(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.item("Second", "Sources/second.swift", "func second() {}\n")
        self.during("check", "First", self.writes("Sources/one.swift"))
        self.during("check", "Second", self.writes("Sources/two.swift"))
        self.write(".git/pause-Demo_First", "")
        holder = self.start("First")
        paused = self.root / ".git/paused"
        self.wait_for(lambda: paused.exists() and paused.read_text().endswith("\n"), holder)
        with open(self.root / ".git/nashi-land.lock", "w") as line:
            with self.assertRaises(BlockingIOError):
                fcntl.flock(line, fcntl.LOCK_EX | fcntl.LOCK_NB)
        holder.kill()
        holder.wait(timeout=HANG_LIMIT)
        report = self.land("Second")
        self.assertEqual(report["status"], "merged", report)
        # The build of the killed landing still runs: the lock did not pass to it.
        os.kill(int(paused.read_text()), 0)
        self.assertNotIn("Sources/first.swift", self.on_main())


if __name__ == "__main__":
    unittest.main()
