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
import shlex
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from checkout_env import without_landing
from hang_limit import HANG_LIMIT

BUILD = "tools/build --build-tests"
COPIED = ["harness/landing_rows.py", ".claude/hooks/pretool.py", "harness/land", "harness/item", "harness/commit-main", "harness/env.sh",
          "harness/checkout_env.py", "harness/check-signature", "harness/check_details.py", "harness/holdout_names.py",
          "harness/landing_clashes.py", "harness/landing_line.py", "harness/landing_group.py",
          "tools/next-work",
          "harness/failure-origin", "harness/replay_cases.py", "harness/case_said.py", "harness/check_worker.py",
          "harness/flaky_tests.py",
          "harness/flaky_observations.py", "harness/origin_worktrees.py", "harness/built_main.py",
          "harness/record_files.py", "harness/land_trial.py", "harness/listed_check.py", "harness/run_reaper.py", "harness/long_run_worker.py",
          "tools/check", "toolchain/SWIFT_VERSION", "harness/rebase_forms.py", "harness/role_read_forms.py",
          "harness/build_kind.py", "harness/work_differences.py", "harness/root_index.py",
          "harness/early_check.py", "harness/work_cpu.py"]
HOOK = '''root=$(cd "$(git rev-parse --git-common-dir)/.." && pwd)
slug=$(basename "$(git rev-parse --show-toplevel)")
hook="$root/.git/during-%s-$slug"
if [ -f "$hook" ]; then mv "$hook" "$hook.ran" && (cd "$root" && sh "$hook.ran") || exit 9; fi
'''
STUBS = {
    "Makefile": "check:\n\t@sh check.sh\n",
    "check.sh": HOOK % "check",
    "tools/build": '#!/bin/sh\nif [ "$1" = --keep-first-build ]; then\n'
    '    root=$(cd "$(git rev-parse --git-common-dir)/.." && pwd); echo "$2 $(git rev-parse HEAD)" >> "$root/.git/kept"; echo kept; exit 0\nfi\n'
    '[ "$*" = --build-tests ] || exit 2\n' + HOOK % "build" + '''echo "$slug" >> "$root/.git/builds"
if [ -f "$root/.git/pause-$slug" ]; then
    echo $$ > "$root/.git/paused"
    while [ -f "$root/.git/pause-$slug" ]; do sleep 0.05; done
    exit 3
fi
if [ -f "$root/.git/status-$slug" ]; then exit "$(cat "$root/.git/status-$slug")"; fi
[ ! -e .build/nashi-target/stage ] || { echo "stale stage"; exit 3; }
mkdir -p .build/logs
log="$PWD/.build/logs/1.log"
if swiftc -typecheck Sources/*.swift > "$log" 2>&1; then exit 0; fi
cat "$log"
echo "tools/build: build failed (1 errors, 0 warnings; log $log)"
exit 3
''',
    "harness/limited": '#!/bin/sh\nexec "$@"\n',
    "harness/push-main": "#!/bin/sh\nexit 0\n",
    "tools/load": "print('false')\n",
    "tools/claudemd-check": "#!/bin/sh\necho 'missing notice'; exit 1\n",
    ".gitignore": ".build/\n.worktrees/\n.git-bin/\nharness/state/\n__pycache__/\n",
    "BACKLOG.md": "- [ ] fix Demo/First -- one\n- [ ] fix Demo/Second -- two\n",
    "Sources/base.swift": "func base() {}\n",
    # failure-origin reads main's list, and fails without one.
    "harness/flaky-tests.txt": "",
    # The failure readers want both trees of probes; the names are put together so that this file names none.
    **{"/".join(["conformance", tree, ".keep"]): "" for tree in ("holdout", "probes")},
}


class LandBuilds(unittest.TestCase):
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
        self.env = {key: value for key, value in without_landing(os.environ).items()
                    if not key.startswith(("NASHI_RUN", "NASHI_ITEM", "NASHI_STATE_DIR"))}
        self.env.pop("NASHI_FULL_CPU_CHECKS", None)
        # A machine without a user's systemd manager, so that the builds here run as they are started
        # whatever the priority of the run these tests are in (LineBuildPriorityTests takes it away).
        self.write(".git-bin/systemd-run", "#!/bin/sh\nexit 1\n")
        (self.root / ".git-bin/systemd-run").chmod(0o755)
        self.env["PATH"] = str(self.root / ".git-bin") + os.pathsep + self.env["PATH"]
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

    def occupy_check_place(self):
        """Hold the only check place with a live ticket on the fixture's busy machine."""
        directory = self.root / ".git/nashi-check-active"
        directory.mkdir(exist_ok=True)
        path = directory / f"{time.monotonic_ns():020d}-{os.getpid()}"
        ticket = self.enterContext(path.open("x"))
        fcntl.flock(ticket, fcntl.LOCK_EX)
        ticket.write("Demo/Holder")
        ticket.flush()
        self.env["NASHI_FULL_CPU_CHECKS"] = "1"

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

    def head(self, revision):
        return self.git("rev-parse", revision).strip()

    def origin(self, name):
        done = subprocess.run(["harness/failure-origin", "Demo/" + name], cwd=self.root, env=self.env,
                              check=True, capture_output=True, text=True, timeout=HANG_LIMIT)
        return json.loads(done.stdout)


class LineCase(LandBuilds):
    def start(self, name, prefix=(), arguments=()):
        process = subprocess.Popen([*prefix, "harness/land", "Demo/" + name, *arguments], cwd=self.root, env=self.env,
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

    def blocked(self, process):
        # /proc/locks marks a blocked request with "->".
        self.wait_for(lambda: any(fields[1] == "->" and fields[5] == str(process.pid)
                                  for fields in map(str.split, Path("/proc/locks").read_text().splitlines())),
                      process)

    def join_line(self, name):
        """An item whose landing has main's code to build, started and left waiting for the line."""
        self.item(name, f"Sources/{name.lower()}.swift", f"func {name.lower()}() {{}}\n")
        self.during("check", name, self.writes(f"Sources/for{name.lower()}.swift"))
        process = self.start(name)
        self.blocked(process)
        return process

    def answer(self, process):
        said, errors = process.communicate(timeout=HANG_LIMIT)
        report = json.loads(said)
        self.assertEqual(report["status"], "merged", (report, errors))
        return report


class LandBuildsTests(LineCase):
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

        answer = self.origin("Second")
        self.assertNotIn("unavailable", answer)
        self.assertEqual((answer["item"], answer["main"], answer["varying"]), (units, [], []))
        # First's landing recorded the main it made, so the build over it is not replayed.
        self.assertEqual(answer["without_replay"], {"command": BUILD, "commit": self.head("main")})
        self.assertEqual(self.builds(), ["Demo_Second"])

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
        ledger = self.root / "harness/state/landings.jsonl"
        saved = {row["item"]: row for row in map(json.loads, ledger.read_text().splitlines())}
        self.assertEqual(set(saved), {"Demo/First", "Demo/Second"})
        self.assertEqual(saved["Demo/Second"]["id"], report["landing_row"])
        first_check, = saved["Demo/First"]["checks"]
        self.assertEqual(first_check["start_sample"]["other_checks"], 1)
        self.assertEqual(first_check["end_sample"]["other_checks"], 1)
        self.assertEqual(saved["Demo/Second"]["phases"]["built_s"], report["built_s"])

    def test_an_interface_that_differs_is_in_the_answer_of_a_merged_landing(self):
        line = "tools/build: interface differs: %s was made again from the same inputs with another interface"
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.item("Second", "Sources/second.swift", "func second() {}\n")
        # One unit is named by the check and another by the build of the tip.
        self.during("check", "Second", "echo '%s'\nharness/land Demo/First > .git/first.json\n" % (line % "UIKit"))
        self.during("build", "Second", "echo '%s'\n" % (line % "SwiftUI"))
        report = self.land("Second")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(self.builds(), ["Demo_Second"])
        self.assertEqual(report["interface_differences"], ["SwiftUI", "UIKit"])
        self.assertNotIn("interface_differences", json.loads((self.root / ".git/first.json").read_text()))

    def test_a_differing_unit_of_the_frameworks_is_in_the_answer_of_a_landing(self):
        line = "tools/build: interface differs: %s was made again from the same inputs with another interface"
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", "echo '%s'\necho '%s'\n" % (line % "frameworks.c-interfaces", line % "frameworks.Foundation"))
        report = self.land("First")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["interface_differences"], ["frameworks.Foundation", "frameworks.c-interfaces"])

    def test_a_landing_keeps_the_build_of_the_commit_that_became_main(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        # The check of an item leaves a target that was made from scratch.
        self.during("check", "First", "mkdir -p .worktrees/Demo_First/.build/nashi-target\n"
                                      ": > .worktrees/Demo_First/.build/nashi-target/all-made\n")
        began = time.time()
        report = self.land("First")
        self.assertEqual(report["first_build"], "kept", report)
        since, commit = (self.root / ".git/kept").read_text().split()
        self.assertEqual(commit, self.head("main"))
        self.assertGreaterEqual(float(since), began)
        self.assertLessEqual(float(since), time.time())

    def test_the_check_is_asked_to_take_the_kept_build_and_the_answer_says_from_which_commit(self):
        self.item("First", "harness/notes.txt", "notes\n")
        self.during("check", "First", 'test "$NASHI_KEPT_BUILD" = "$PWD/.worktrees/Demo_First"\n'
                                      "echo 'tools/build: took the kept build of 0123abc; no unit of the Nashi target was made'\n")
        report = self.land("First")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["kept_build"], "0123abc")

    def test_a_landing_whose_build_is_not_of_main_keeps_nothing(self):
        self.item("First", "harness/notes.txt", "notes\n")
        # Code comes to main during the check of an item that has none: the landing does not build it.
        self.during("check", "First", "mkdir -p .worktrees/Demo_First/.build/nashi-target\n"
                                      ": > .worktrees/Demo_First/.build/nashi-target/all-made\n"
                                      + self.writes("Sources/other.swift"))
        report = self.land("First")
        self.assertEqual(report["status"], "merged", report)
        self.assertNotIn("first_build", report)
        self.assertFalse((self.root / ".git/kept").exists())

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


RANKED = ("## M1 First app first\n"
          "- [ ] app Demo/Ranked after=Demo/Killed -- the app\n"
          "- [ ] fix Demo/Killed -- what the app waits for\n"
          "## M1 Others\n"
          "- [ ] fix Demo/Plain -- one\n"
          "- [ ] fix Demo/Late -- two\n")


class LineOrderTests(LineCase):
    """land-result.md, "The line": landings with an item command, which are not taken along."""

    def start(self, name, prefix=()):
        return super().start(name, prefix, ("--command", "true"))

    def test_the_first_rank_goes_first_then_who_waited_longest_and_a_killed_one_holds_up_nobody(self):
        with open(self.root / ".git/nashi-land.lock", "w") as line:
            fcntl.flock(line, fcntl.LOCK_EX)
            killed = self.join_line("Killed")
            plain = self.join_line("Plain")
            ranked = self.join_line("Ranked")
            late = self.join_line("Late")
            killed.kill()
            killed.wait(timeout=HANG_LIMIT)
            # The rank is that of main's backlog when the line gets free, not when they came.
            self.write("BACKLOG.md", RANKED)
            self.git("add", "--", "BACKLOG.md")
            self.git("commit", "-qm", "ranks")
            self.assertEqual(self.builds(), [])
        answers = [self.answer(process) for process in (ranked, plain, late)]
        self.assertEqual(self.builds(), ["Demo_Ranked", "Demo_Plain", "Demo_Late"])
        self.assertEqual([answer["others_waiting"] for answer in answers], [2, 1, 0])
        self.assertNotIn("rank_unread", answers[0])
        self.assertNotIn("Sources/killed.swift", self.on_main())
        self.assertEqual(list((self.root / ".git/nashi-line").iterdir()), [])

    def test_a_stopped_landing_holds_up_nobody(self):
        with open(self.root / ".git/nashi-land.lock", "w") as line:
            fcntl.flock(line, fcntl.LOCK_EX)
            older = self.join_line("Older")
            newer = self.join_line("Newer")
            os.kill(older.pid, signal.SIGSTOP)
            # Released before it has stopped, the lock could still become its own.
            self.wait_for(lambda: Path(f"/proc/{older.pid}/stat").read_text().rpartition(")")[2].split()[0] == "T",
                          older)
        report = self.answer(newer)
        self.assertEqual((report["others_waiting"], self.builds()), (0, ["Demo_Newer"]))
        os.kill(older.pid, signal.SIGCONT)
        self.answer(older)
        self.assertEqual(self.builds(), ["Demo_Newer", "Demo_Older"])

    def test_a_rank_that_cannot_be_read_is_not_the_first(self):
        self.write("tools/next-work", "raise SystemExit('no queue')\n")
        self.git("add", "--", "tools/next-work")
        self.git("commit", "-qm", "a queue that cannot be read")
        self.write("BACKLOG.md", RANKED)
        self.git("add", "--", "BACKLOG.md")
        self.git("commit", "-qm", "ranks")
        with open(self.root / ".git/nashi-land.lock", "w") as line:
            fcntl.flock(line, fcntl.LOCK_EX)
            plain = self.join_line("Plain")
            ranked = self.join_line("Ranked")
        answers = [self.answer(process) for process in (plain, ranked)]
        self.assertEqual(self.builds(), ["Demo_Plain", "Demo_Ranked"])
        for answer in answers:
            self.assertIn("no queue", answer["rank_unread"])


# What a build leaves running outlasts every wait below, so that only its being ended passes them.
LASTS = f"sleep {10 * HANG_LIMIT}"


class LineBuildPriorityTests(LineCase):
    """run-priority.md, "The build of a landing in line": a landing of a run at nice -n 5."""

    LOWER = ("nice", "-n", "5")
    MEMORY = 3 * 1024 ** 3

    def setUp(self):
        super().setUp()
        (self.root / ".git-bin/systemd-run").unlink()
        self.pids = self.root / ".git/pids"
        self.addCleanup(self.kill_left)
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("Sources/other.swift"))

    def kill_left(self):
        for pid in self.left():
            os.kill(pid, signal.SIGKILL)

    def left(self):
        """The processes the build named that still run."""
        found = []
        for pid in map(int, self.pids.read_text().split() if self.pids.exists() else []):
            try:
                state = Path(f"/proc/{pid}/stat").read_bytes().rpartition(b")")[2].split()[0]
            except (FileNotFoundError, ProcessLookupError):
                continue
            if state != b"Z":
                found.append(pid)
        return found

    def assert_all_end(self):
        deadline = time.monotonic() + HANG_LIMIT
        while self.left():
            self.assertLess(time.monotonic(), deadline, self.left())
            time.sleep(0.05)

    def test_the_build_has_normal_priority_and_what_it_had_and_leaves_nothing(self):
        normal = subprocess.run(["systemd-run", "--user", "--quiet", "--collect", "--wait", "--pipe", "nice"],
                                capture_output=True, text=True, check=True, timeout=HANG_LIMIT).stdout.strip()
        self.env["NASHI_TEST_MARK"] = "two words\nand a line"
        self.during("build", "First",
                    'nice > .git/nice\nprintf %s "$NASHI_TEST_MARK" > .git/mark\necho from-the-build\n'
                    'cat "/sys/fs/cgroup$(sed -n s/^0:://p /proc/self/cgroup)/memory.max" > .git/memory\n'
                    "sed -n s/^0:://p /proc/self/cgroup > .git/cgroup\n"
                    f"{LASTS} > /dev/null 2>&1 & echo $! > .git/pids\n")
        scope = ("systemd-run", "--user", "--scope", "-q", "--slice=nashi.slice", f"-pMemoryMax={self.MEMORY}")
        report = self.answer(self.start("First", (*scope, *self.LOWER)))
        self.assertGreater(report["built_s"], 0)
        self.assertEqual((self.root / ".git/nice").read_text().strip(), normal)
        self.assertEqual((self.root / ".git/mark").read_text(), self.env["NASHI_TEST_MARK"])
        self.assertEqual((self.root / ".git/memory").read_text().strip(), str(self.MEMORY))
        self.assertIn("/nashi.slice/", (self.root / ".git/cgroup").read_text())
        self.assertIn(".service", (self.root / ".git/cgroup").read_text().rsplit("/", 1)[1])
        self.assertEqual(len(self.pids.read_text().split()), 1)
        self.assertEqual(self.left(), [])

    def test_the_status_and_output_of_the_build_are_the_landings(self):
        self.write(".git/status-Demo_First", "2")
        self.during("build", "First", "echo from-the-build\n")
        process = self.start("First", self.LOWER)
        said, errors = process.communicate(timeout=HANG_LIMIT)
        report = json.loads(said)
        self.assertEqual(report["status"], "error", (report, errors))
        self.assertEqual(report["reason"], f"{BUILD} exited 2\nfrom-the-build")

    def ends_with_its_landing(self, number):
        # One process of the build's own, one in a scope as harness/limited makes, and the build.
        self.during("build", "First",
                    f"{LASTS} & echo $! >> .git/pids\n"
                    f"setsid systemd-run --user --scope -q --slice=nashi.slice {LASTS} & echo $! >> .git/pids\n"
                    f"echo $$ >> .git/pids\n: > .git/ready\n{LASTS}\n")
        process = self.start("First", self.LOWER)
        self.wait_for((self.root / ".git/ready").exists, process)
        scoped = self.pids.read_text().split()[1]
        self.wait_for(lambda: Path(f"/proc/{scoped}/comm").read_text() == "sleep\n", process)
        self.assertIn(".scope", Path(f"/proc/{scoped}/cgroup").read_text())
        self.assertEqual(len(self.left()), 3)
        process.send_signal(number)
        process.wait(timeout=HANG_LIMIT)
        self.assert_all_end()

    def test_the_build_ends_with_all_it_started_when_its_landing_is_killed(self):
        self.ends_with_its_landing(signal.SIGKILL)

    def test_the_build_ends_with_all_it_started_when_its_landing_is_stopped(self):
        self.ends_with_its_landing(signal.SIGTERM)

    def test_without_a_service_the_build_runs_as_started(self):
        self.write(".git-bin/systemd-run", "#!/bin/sh\nexit 1\n")
        (self.root / ".git-bin/systemd-run").chmod(0o755)
        self.during("build", "First", "nice > .git/nice\n")
        self.answer(self.start("First", self.LOWER))
        self.assertEqual(int((self.root / ".git/nice").read_text()), min(19, os.nice(0) + 5))


ERROR = "Sources/second.swift:1:6: error: invalid redeclaration of 'greet()'"
LINT = "tools/claudemd-check"


class EarlyLandingTests(LandBuilds):
    def test_enclosing_landing_variables_do_not_reach_the_scratch_land(self):
        enclosing = self.root / ".git/enclosing.json"
        enclosing.write_text("outer run")
        with patch.dict(os.environ, NASHI_LANDING_CHECK_STATE=str(enclosing),
                        NASHI_LANDING_CHECK_SIGNAL=str(enclosing)):
            fixture = LandBuilds()
            fixture.setUp()
            self.addCleanup(fixture.doCleanups)
            fixture.item("First", "Sources/first.swift", "func first() {}\n")
            self.assertEqual(fixture.land("First")["status"], "merged")
        self.assertEqual(enclosing.read_text(), "outer run")

    def test_early_failure_in_a_changed_swift_test_does_not_replay(self):
        case = "Example.testFailure"
        for item, suite, path in (
            ("First", "Demo", "Sources/Demo/Tests/Example.swift"),
            ("Second", "SwiftDeclsTests", "tools/swift-decls/Tests/Example.swift"),
        ):
            with self.subTest(path=path):
                command = f"conformance/ProbeKit/check-suites {suite}"
                self.item(item, path, "import XCTest\nfinal class Example: XCTestCase {}\n")
                report = f".worktrees/Demo_{item}/.build/check.out"
                self.write(report, f"make check: ended early for an item fault: changed XCTest suite: {case}\n"
                           f"make check: no answer: {command}\n"
                           f"$ {command}\n{path}:3: error: {case} : fixture diagnostic\n"
                           f"check-suites: failed test case {case}\n"
                           f"make check: FAILED (status 1): {command}\nmake check: FAILED: {command}\n")
                answer = self.origin(item)
                self.assertEqual(answer["item"], [[command, case]], answer)
                self.assertNotIn("unavailable", answer)
                self.assertEqual(self.builds(), [])

    def test_third_landing_completes_the_failed_check_and_first_two_do_not_replay(self):
        path = "harness/tests/test_example.py"
        command = f"python3 -B {path}"
        case = "test_failure (__main__.Example.test_failure)"
        self.item("First", path, "# changed test\n")
        state = self.root / ".git/early.json"
        self.env["NASHI_LANDING_CHECK_STATE"] = str(state)
        state.with_name(state.name + ".preland.json").write_text("1.25")
        for attempt in range(3):
            program = (
                "import os, pathlib, sys\n"
                "sys.path.insert(0, 'harness')\n"
                "import early_check\n"
                f"command, case = {command!r}, {case!r}\n"
                "body = 'FAIL: ' + case + '\\nAssertionError: fixture diagnostic'\n"
                "if signal := os.environ.get(early_check.SIGNAL):\n"
                "    from threading import Event\n"
                f"    check = early_check.Check(os.getcwd(), [{path!r}], [command, 'tools/build --build-tests'], "
                "set(), early_check.state()[2], pathlib.Path(signal))\n"
                "    check.report((command, 1, body), set)\n"
                "    Event().wait()\n"
                "print(f'$ {command}\\n{body}\\nmake check: FAILED (status 1): {command}\\nmake check: FAILED: {command}')\n"
                "sys.exit(1)\n"
            )
            self.during("check", "First", "python3 -B -c " + shlex.quote(program) + "\n")
            answer = self.land("First")
            self.assertEqual(answer["status"], "check-failed", answer)
            self.assertEqual(answer["phases"]["preland_extra_cpu_s"], 1.25)
            report = Path(answer["output"]).read_text()
            self.assertIn("AssertionError: fixture diagnostic", report)
            self.assertFalse((self.root / ".git/kept").exists())
            if attempt < 2:
                self.assertIn("ended_early_s", answer["phases"])
                self.assertIn("make check: no answer: tools/build --build-tests", report)
                origin = self.origin("First")
                self.assertEqual(origin["item"], [[command, case]], origin)
                self.assertNotIn("unavailable", origin)
                self.assertEqual(self.builds(), [])
            else:
                self.assertNotIn("ended_early_s", answer["phases"])
                self.assertNotIn("make check: no answer:", report)
        self.assertEqual(json.loads(state.read_text())["ends"], 2)
        self.assertNotIn(path, self.on_main())


class OriginWithoutReplayTests(LandBuilds):
    """failure-origin.md, "A build that is not replayed" and "Built commits of main"."""

    def setUp(self):
        super().setUp()
        self.item("First", "Sources/first.swift", "func greet() {}\n")
        self.assertEqual(self.land("First")["status"], "merged")
        self.landed = self.head("main")
        self.item("Second", "Sources/second.swift", "func greet() {}\n")
        self.wt = self.root / ".worktrees/Demo_Second"

    def record(self):
        return self.root / "harness/state/built-main.json"

    def recorded(self):
        return json.loads(self.record().read_text())["commits"]

    def report(self, lines=(ERROR,), status=3, log="", lint=False, summary=True, beside=None):
        path = self.wt / ".build/logs/1.log"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("\n".join([*lines, log]) + "\n")
        for suffix, text in (beside or {}).items():
            path.with_name(path.name + suffix).write_text(text + "\n")
        body = list(lines)
        if summary:
            body.append(f"tools/build: build failed (1 errors, 0 warnings; log {path})")
        failed = [(BUILD, status, body)] + ([(LINT, 1, ["missing notice"])] if lint else [])
        text = "".join(f"$ {command}\n" + "".join(line + "\n" for line in said)
                       + f"make check: FAILED (status {code}): {command}\n" for command, code, said in failed)
        (self.wt / ".build/check.out").write_text(
            text + "make check: FAILED: " + "; ".join(command for command, _, _ in failed) + "\n")

    def answered_without_replay(self, base=None):
        before = self.builds()
        answer = self.origin("Second")
        self.assertEqual(answer.get("without_replay"), {"command": BUILD, "commit": base or self.landed}, answer)
        self.assertEqual([unit[0] for unit in answer["item"]], [BUILD])
        self.assertEqual((answer["main"], answer["varying"]), ([], []))
        self.assertNotIn("unavailable", answer)
        self.assertEqual(self.builds(), before)
        return answer

    def replayed(self):
        before = len(self.builds())
        answer = self.origin("Second")
        self.assertNotIn("without_replay", answer)
        # The item's tree and main's each built.
        self.assertIn("Demo_Second", self.builds()[before:])
        self.assertIn("main", self.builds()[before:])
        return answer

    def test_a_compiler_or_linker_error_over_a_recorded_base_is_the_items(self):
        self.assertEqual(self.recorded(), [self.landed])
        for lines in ((ERROR,), ("\x1b[1m/a/b.c:3:1: fatal error: unknown type\x1b[0m",),
                      ("x.c:(.text+0x1a): undefined reference to `f'",),
                      ("/usr/bin/ld: a.o: multiple definition of `f'; b.o: first defined here",),
                      ("ld.lld: error: undefined symbol: f", ">>> referenced by a.c")):
            with self.subTest(lines=lines):
                self.report(lines)
                self.answered_without_replay()

    def test_a_commit_that_changes_nothing_the_build_reads_counts_as_recorded(self):
        self.write("docs/note.md", "note\n")
        self.git("add", "--", "docs/note.md")
        self.git("commit", "-qm", "note")
        self.git("rebase", "-q", "main", where=self.wt)
        self.report()
        self.answered_without_replay(self.head("main"))
        self.write("Sources/other.swift", "func other() {}\n")
        self.git("add", "--", "Sources/other.swift")
        self.git("commit", "-qm", "code nobody built")
        self.git("rebase", "-q", "main", where=self.wt)
        self.report()
        self.replayed()

    def test_a_base_with_a_broken_build_that_nobody_recorded_is_replayed(self):
        self.write("Sources/broken.swift", "func broken( {}\n")
        self.git("add", "--", "Sources/broken.swift")
        self.git("commit", "-qm", "broken")
        self.git("rebase", "-q", "main", where=self.wt)
        self.report()
        answer = self.replayed()
        self.assertEqual(answer["unavailable"], "main build failed")

    def test_a_build_the_machine_failed_is_replayed(self):
        for said in ("error: compile command failed due to signal 9 (use -v to see invocation)",
                     "tools/build: error: the module A was not built for t: the compiler ended with status -11",
                     "tools/build: error: Sources/x ended with status 137",
                     "harness/limited: the memory limit of 5 bytes was reached and the kernel killed 1 of them",
                     "LLVM ERROR: out of memory", "error: No space left on device",
                     "build-frameworks: line 3: clang: command not found", "/usr/bin/ld: cannot find -lpng",
                     "tools/build: error: swift: No such file or directory"):
            # In the report itself, and only in the log, whose middle the report leaves out.
            for where in (dict(lines=(ERROR, said)), dict(log=said), dict(beside={".package": said})):
                with self.subTest(said=said, where=list(where)):
                    self.report(**where)
                    self.replayed()

    def test_a_source_excerpt_that_quotes_a_failure_is_not_one(self):
        self.report(log='12 |     fatalError("out of memory")')
        self.answered_without_replay()

    def test_an_output_without_a_finished_build_or_an_error_at_a_file_is_replayed(self):
        cut = "make check: ... earlier output omitted ..."
        for case, report in (("no error at a file", dict(lines=("<unknown>:0: error: no input", "error: Build failed"))),
                             ("cut before the first error", dict(lines=(cut, ERROR))),
                             ("did not run to its end", dict(summary=False)),
                             ("another status", dict(status=1))):
            with self.subTest(case):
                self.report(**report)
                self.replayed()
        self.report(lines=(ERROR, cut, "tail"))
        self.answered_without_replay()
        (self.wt / ".build/logs/1.log").unlink()
        self.replayed()

    def test_the_other_failed_commands_of_the_landing_are_replayed(self):
        self.report(lint=True)
        before = self.builds()
        answer = self.origin("Second")
        self.assertEqual(answer["without_replay"]["commit"], self.landed)
        self.assertEqual([unit[0] for unit in answer["item"]], [BUILD])
        self.assertEqual(answer["main"], [[LINT, "missing notice"]])
        self.assertEqual(self.builds()[len(before):], ["main"])

    def test_a_missing_or_malformed_record_means_a_replay(self):
        self.report()
        for case, text in (("missing", None), ("not JSON", "{"), ("another version", '{"version":2,"commits":[]}'),
                           ("a repeated key", '{"version":1,"version":1,"commits":[]}'),
                           ("a repeated commit", json.dumps(dict(version=1, commits=[self.landed] * 2))),
                           ("an unknown commit", json.dumps(dict(version=1, commits=["0" * 40]))),
                           ("a directory", ...)):
            with self.subTest(case):
                self.record().unlink()
                if text is ...:
                    self.record().mkdir()
                elif text is not None:
                    self.record().write_text(text)
                answer = self.replayed()
                self.assertEqual("record_error" in answer, text is not None, answer)
                if text is ...:
                    self.record().rmdir()
                self.record().write_text("")

    def test_a_landing_that_built_the_rebased_tip_records_it(self):
        self.item("Third", "Sources/third.swift", "func third() {}\n")
        self.during("check", "Third", self.writes("Sources/other.swift"))
        self.assertEqual(self.land("Third")["status"], "merged")
        self.assertEqual(self.builds(), ["Demo_Third"])
        self.assertEqual(self.recorded(), [self.landed, self.head("main")])

    def test_a_main_whose_build_nobody_saw_is_not_recorded(self):
        self.item("Third", "docs/note.md", "note\n")
        self.during("check", "Third", self.writes("Sources/other.swift"))
        self.assertEqual(self.land("Third")["status"], "merged")
        self.assertEqual(self.recorded(), [self.landed])

    def test_a_malformed_record_is_started_anew_with_a_diagnostic(self):
        self.record().write_text("{")
        self.item("Third", "Sources/third.swift", "func third() {}\n")
        report = self.land("Third")
        self.assertEqual(report["status"], "merged", report)
        self.assertIn("started anew", report["built_record"])
        self.assertEqual(self.recorded(), [self.head("main")])

    def test_the_record_holds_the_last_two_hundred_commits(self):
        names = [f"{number:040x}" for number in range(200)]
        self.record().write_text(json.dumps(dict(version=1, commits=names)))
        self.item("Third", "Sources/third.swift", "func third() {}\n")
        self.assertEqual(self.land("Third")["status"], "merged")
        self.assertEqual(self.recorded(), [*names[1:], self.head("main")])


if __name__ == "__main__":
    unittest.main()
