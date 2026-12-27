#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/land ends a `make check` whose rebase must fail, and no other (land-result.md, "A conflict
found while the check runs"; harness/land_trial.py).

The scratch repository of test_land_builds with merge drivers of its own. Another writer commits on
main while the check runs. The copy of land_trial.py looks at main every 0.2 seconds and logs the
main of every trial.
"""
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import time
import unittest
from unittest import mock

sys.path.append(str(Path(__file__).resolve().parent))
import held_at_sign
import test_api_docs_merge as api_docs
import test_land_builds as scratch
from test_land_builds import HANG_LIMIT, ROOT

sys.path.append(str(ROOT / "harness"))
import land_trial

LOOK = 0.2
# The check of a case that must be ended sleeps this long; the case is over long before.
SLEEP = 90
LINES = "".join(f"{number}\n" for number in range(1, 10))


def alive(pid):
    try:
        state = Path(f"/proc/{pid}/stat").read_text().rpartition(")")[2].split()[0]
    except (FileNotFoundError, ProcessLookupError):
        return False
    return state != "Z"


class TrialScheduleTests(unittest.TestCase):
    def test_backoff_grows_and_resets_for_a_new_main(self):
        now = 0
        check = mock.Mock(returncode=None, pid=1)
        starts = []
        counts = dict(made=0, repeated=0, given_up=0)

        def tick(**_):
            nonlocal now
            now += 1
            if now >= 400:
                return 0
            raise subprocess.TimeoutExpired("check", land_trial.POLL_S)

        def read(argv, **_):
            if argv[-1] == "HEAD":
                return subprocess.CompletedProcess(argv, 0, "tip\n", "")
            main = "first" if now < 210 else "second"
            return subprocess.CompletedProcess(argv, 0, main + "\n", "")

        def start(wt, tip, main):
            starts.append((now, main))
            return mock.Mock(returncode=0, **{"poll.return_value": 0})

        check.wait.side_effect = tick
        with mock.patch.multiple(land_trial, enable_subreaper=mock.DEFAULT, wait_for_orphans=mock.DEFAULT,
                                 stop_check=mock.DEFAULT, start=start) as calls, \
                mock.patch.object(land_trial.time, "monotonic", side_effect=lambda: now), \
                mock.patch.object(land_trial.subprocess, "run", side_effect=read), \
                mock.patch.object(land_trial.subprocess, "Popen", return_value=check), \
                mock.patch.object(land_trial, "answer_of", side_effect=[
                    (None, "first failure"), (None, "second failure"), ([], None),
                    (None, "failure on new main"), (["source"], None)]):
            result = land_trial.watched(["check"], "root", "wt", "original", counts)
        self.assertEqual(starts, [(20, "first"), (81, "first"), (202, "first"),
                                  (222, "second"), (283, "second")])
        self.assertEqual(result, (None, dict(main="second", paths=["source"]), "failure on new main"))
        self.assertEqual(counts, dict(made=5, repeated=3, given_up=0))
        calls["stop_check"].assert_called_once_with(check)


class LandTrialTests(unittest.TestCase):
    git = scratch.LandBuilds.git
    write = scratch.LandBuilds.write
    during = scratch.LandBuilds.during
    writes = scratch.LandBuilds.writes
    on_main = scratch.LandBuilds.on_main
    start = scratch.LandBuildsTests.start
    wait_for = scratch.LandBuildsTests.wait_for
    occupy_check_place = scratch.LandBuilds.occupy_check_place

    def setUp(self):
        scratch.LandBuilds.setUp(self)
        # The flow sets it for the landing whose check runs this test; `land` sets it where a case asks.
        self.env.pop("NASHI_REBASE_OWNERS", None)
        self.wt = self.root / ".worktrees/Demo_First"
        self.patch("LOOK_S = 20", f"LOOK_S = {LOOK}")
        self.patch("    result = onto\n", '    with open(Path(__file__).parents[1] / ".git/trials", "a") as log:\n'
                   '        log.write(onto + "\\n")\n    result = onto\n')
        # What the hook reads where the landing redacts paths.
        shutil.copy2(ROOT / "harness/rebase_forms.py", self.root / "harness/rebase_forms.py")
        shutil.copy2(ROOT / "harness/role_read_forms.py", self.root / "harness/role_read_forms.py")
        self.write("harness/adr-purpose", "#!/bin/sh\nexit 0\n")
        (self.root / "harness/adr-purpose").chmod(0o755)
        # `settles` merges what git cannot; `hooked` does what .git/driver-does says.
        self.write(".gitattributes", "lib/settled.txt merge=settles\nlib/hooked.txt merge=hooked\n")
        for path in ("lib/shared.txt", "lib/settled.txt", "lib/hooked.txt", "DECISIONS.md", "conformance/PASSING.txt"):
            self.write(path, LINES)
        self.git("config", "merge.settles.driver", "cat %B >> %A")
        self.git("config", "merge.hooked.driver",
                 f'if [ -f "{self.root}/.git/driver-does" ]; then . "{self.root}/.git/driver-does"; fi')
        self.git("add", ".")
        self.git("commit", "-qm", "files to merge")

    def patch(self, old, new):
        path = self.root / "harness/land_trial.py"
        text = path.read_text()
        self.assertEqual(text.count(old), 1, old)
        path.write_text(text.replace(old, new))

    def item(self, *commits):
        """An item of these commits, each {path: text}."""
        subprocess.run(["harness/item", "start", "Demo/First"], cwd=self.root, env=self.env, check=True,
                       capture_output=True, timeout=HANG_LIMIT)
        for number, changes in enumerate(commits):
            for path, text in changes.items():
                self.write(f".worktrees/Demo_First/{path}", text)
            self.git("add", "--", *changes, where=self.wt)
            self.git("commit", "-qm", f"commit {number}", where=self.wt)

    def check_does(self, *lines):
        self.during("check", "First", "\n".join([*lines, "touch .git/finished\n"]))

    def ours(self, text="item\n", path="lib/shared.txt"):
        return {path: LINES.replace("5\n", text)}

    def theirs(self, path="lib/shared.txt"):
        return self.writes(path, LINES.replace("5\n", "main\n"))

    def wait_until(self, test):
        return f"until {test}; do sleep 0.05; done"

    def wait_or_report(self, test, missing):
        """wait_until with an end: what has not come by then stands in .git/missing."""
        return (f"end=$(($(date +%s) + {held_at_sign.PATIENCE})); until {test}; do "
                f"[ $(date +%s) -lt $end ] || {{ echo '{missing}' >> .git/missing; break; }}; sleep 0.05; done")

    def land(self, owners=False):
        env = dict(self.env, **({"NASHI_REBASE_OWNERS": "1"} if owners else {}))
        began = time.monotonic()
        done = subprocess.run(["harness/land", "Demo/First"], cwd=self.root, env=env, capture_output=True,
                              text=True, timeout=HANG_LIMIT)
        self.took = time.monotonic() - began
        self.assertTrue(done.stdout, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(done.returncode, 0 if report["status"] == "merged" else 1, report)
        return report

    def trials(self):
        path = self.root / ".git/trials"
        return path.read_text().split() if path.exists() else []

    def finished(self):
        return (self.root / ".git/finished").exists()

    def left(self):
        gitdir = Path(self.git("rev-parse", "--absolute-git-dir", where=self.wt).strip())
        return sorted(path.name for path in gitdir.glob("nashi-trial-*"))

    def assert_nothing_left(self):
        self.assertEqual(self.left(), [])
        self.assertEqual(self.git("for-each-ref", "--format=%(refname)").split(),
                         ["refs/heads/item/Demo_First", "refs/heads/main"])
        self.assertEqual(self.git("worktree", "list", "--porcelain").count("worktree "), 2)
        self.assertEqual(self.git("status", "--porcelain", "--untracked-files=all"), "")

    def assert_ended(self, report, paths=("lib/shared.txt",)):
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(report["early"], dict(main=self.git("rev-parse", "main").strip(), paths=list(paths)))
        self.assertFalse(self.finished(), "the check ran to its end")
        self.assertLess(self.took, SLEEP / 2)
        self.assertEqual(report["phases"], {})
        self.assertFalse((self.wt / ".build/check.out").exists())

    def assert_ran_on(self, report):
        self.assertTrue(self.finished(), report)
        self.assertNotIn("early", report)

    def test_the_times_are_those_of_the_rule(self):
        self.assertEqual((land_trial.LOOK_S, land_trial.TRIAL_CPU_S, land_trial.RETRY_S), (20, 30, 60))
        self.assertEqual(land_trial.TRIAL_S + 2 * land_trial.END_S, 599)
        self.assertGreater(land_trial.MAX_RETRY_S, land_trial.RETRY_S)

    def test_a_conflict_ends_the_check_and_only_what_the_landing_started(self):
        self.item(self.ours())
        other = subprocess.Popen(["sleep", str(SLEEP)])
        self.addCleanup(other.wait)
        self.addCleanup(other.kill)
        self.check_does(
            "echo $$ > .git/pid-check",
            f"setsid sh -c 'echo $$ > .git/pid-detached; exec sleep {SLEEP}' > /dev/null 2>&1 &",
            f"setsid sh -c 'trap \"\" TERM; echo $$ > .git/pid-deaf; exec sleep {SLEEP}' > /dev/null 2>&1 &",
            self.wait_until("[ -s .git/pid-detached ] && [ -s .git/pid-deaf ]"),
            self.theirs(), f"sleep {SLEEP}")
        tip = None
        report = self.land()
        self.assert_ended(report)
        self.assertEqual((report["paths"], report["protected"]), (["lib/shared.txt"], False))
        for name in ("check", "detached", "deaf"):
            self.assertFalse(alive(int((self.root / f".git/pid-{name}").read_text())), name)
        self.assertIsNone(other.poll())
        self.assertNotIn("item", self.git("show", "main:lib/shared.txt"))
        tip = self.git("log", "--format=%s", "-1", "item/Demo_First").strip()
        self.assertEqual(tip, "commit 0")
        self.assert_nothing_left()

    def test_the_flow_gets_the_paused_rebase(self):
        self.item(self.ours())
        self.check_does(self.theirs(), f"sleep {SLEEP}")
        report = self.land(owners=True)
        self.assert_ended(report)
        self.assertIs(report["pending"], True)
        self.assertEqual(self.git("diff", "--name-only", "--diff-filter=U", where=self.wt), "lib/shared.txt\n")
        self.assertEqual(self.left(), [])

    def test_an_early_conflict_is_reported_while_another_check_holds_the_place(self):
        self.item(self.ours())
        self.env["NASHI_FULL_CPU_CHECKS"] = "1"
        self.check_does("touch .git/check-started", self.wait_until("[ -f .git/other-check ]"),
                        self.theirs(), f"sleep {SLEEP}")
        landing = self.start("First")
        self.wait_for((self.root / ".git/check-started").exists, landing)
        self.occupy_check_place()
        self.write(".git/other-check", "")
        out, err = landing.communicate(timeout=HANG_LIMIT)
        self.assertTrue(out, err)
        report = json.loads(out)
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(report["early"]["paths"], ["lib/shared.txt"])
        self.assertFalse(self.finished())

    def test_a_main_that_moves_twice_is_tried_twice(self):
        self.item(self.ours())
        self.check_does(self.writes("lib/other.txt", "other\n"), self.wait_until("[ -s .git/trials ]"),
                        "git rev-parse main > .git/first-main", self.theirs(), f"sleep {SLEEP}")
        self.assert_ended(self.land())
        first = (self.root / ".git/first-main").read_text().strip()
        self.assertEqual(self.trials(), [first, self.git("rev-parse", "main").strip()])
        self.assert_nothing_left()

    def test_the_same_main_is_retried_and_the_second_trial_finds_the_conflict(self):
        self.patch("\nRETRY_S = 60\n", f"\nRETRY_S = {LOOK} * 2\n")
        self.git("commit", "-qm", "shorten the trial retry delay", "--", "harness/land_trial.py")
        self.item(self.ours(path="lib/hooked.txt"))
        self.write(".git/driver-does",
                   f'if [ ! -f "{self.root}/.git/first-attempt" ]; then '
                   f'touch "{self.root}/.git/first-attempt"; exit 129; fi\nexit 1\n')
        self.check_does(self.theirs("lib/hooked.txt"), f"sleep {SLEEP}")
        report = self.land()
        self.assert_ended(report, ("lib/hooked.txt",))
        self.assertEqual(self.trials(), [self.git("rev-parse", "main").strip()] * 2)
        self.assertEqual(report["trials"], dict(made=2, repeated=1, given_up=0))
        self.assert_nothing_left()

    def test_the_new_main_takes_the_place_of_an_unanswered_trial(self):
        self.item(self.ours(path="lib/hooked.txt"))
        fd = self.root / ".git"
        wait_for_move = self.wait_until(f'[ -f "{fd}/moved" ]')
        self.write(".git/driver-does",
                   f'if [ ! -f "{fd}/moved" ]; then touch "{fd}/first-attempt"; '
                   f'{wait_for_move}; exit 129; fi\nexit 1\n')
        self.check_does(self.theirs("lib/hooked.txt"),
                        self.wait_until("[ -f .git/first-attempt ]"),
                        "git rev-parse main > .git/first-main", self.writes("lib/new.txt", "new\n"),
                        "touch .git/moved", f"sleep {SLEEP}")
        report = self.land()
        self.assert_ended(report, ("lib/hooked.txt",))
        self.assertEqual(self.trials(), [(fd / "first-main").read_text().strip(),
                                         self.git("rev-parse", "main").strip()])
        self.assertEqual(report["trials"], dict(made=2, repeated=0, given_up=1))
        self.assert_nothing_left()

    def test_waiting_for_git_does_not_spend_the_cpu_budget(self):
        real_git = shutil.which("git")
        self.assertIsNotNone(real_git)
        wrapper = self.root / "fake-bin/git"
        wrapper.parent.mkdir()
        wrapper.write_text(f'#!/bin/sh\nsleep 0.5\nexec "{real_git}" "$@"\n')
        wrapper.chmod(0o755)
        allowed_cpu = 0.2
        budget = land_trial.Budget(HANG_LIMIT, allowed_cpu)
        repo = land_trial.Repository(budget, dict(os.environ, PATH=f"{wrapper.parent}:{os.environ['PATH']}"))
        began = time.monotonic()
        status, output = repo.git("--version")
        self.assertEqual(status, 0)
        self.assertTrue(output.startswith(b"git version "))
        self.assertGreaterEqual(time.monotonic() - began, allowed_cpu)

    def test_a_conflict_in_a_record_file_alone_lets_the_check_run_on(self):
        self.item(self.ours(path="DECISIONS.md"))
        self.check_does(self.theirs("DECISIONS.md"), self.wait_until("[ -s .git/trials ]"), "sleep 1")
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual((report["status"], report["paths"]), ("conflict", ["DECISIONS.md"]))
        self.assertNotIn("trial_failed", report)
        self.assert_nothing_left()

    def test_a_conflict_in_a_test_file_lets_the_check_run_on(self):
        path = "Sources/Demo/Tests/Example.swift"
        self.item(self.ours(path=path))
        self.check_does(self.theirs(path), self.wait_until("[ -s .git/trials ]"), "sleep 1")  # limit: leave time for the trial
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual((report["status"], report["paths"]), ("conflict", [path]))
        self.assertNotIn("trial_failed", report)

    def test_a_judged_file_needs_no_worker_and_lets_the_check_run_on(self):
        self.item(self.ours(path="conformance/PASSING.txt"))
        self.check_does(self.theirs("conformance/PASSING.txt"), self.wait_until("[ -s .git/trials ]"), "sleep 1")
        report = self.land()
        self.assert_ran_on(report)
        self.assertNotIn("trial_failed", report)

    def test_a_record_stop_does_not_hide_the_stop_of_a_later_commit(self):
        self.item(self.ours(path="DECISIONS.md"), self.ours())
        self.check_does(self.writes("DECISIONS.md", "main\n").rstrip(), self.theirs(), f"sleep {SLEEP}")
        report = self.land()
        self.assertEqual(report["status"], "conflict", report)
        self.assertFalse(self.finished())
        self.assertIn("early", report)

    def test_a_conflict_a_merge_driver_settles_lets_the_check_run_on(self):
        self.item(self.ours(path="lib/settled.txt"))
        self.check_does(self.theirs("lib/settled.txt"), self.wait_until("[ -s .git/trials ]"), "sleep 1")
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual(report["status"], "merged", report)
        self.assertNotIn("trial_failed", report)
        self.assert_no_trial_directory_in_root()

    def api_docs_entries(self):
        """An item whose first commit changes an entry main changes too and whose second sets main's
        value: tools/api-docs-merge settles it by the state it reads in a rebase."""
        shared, final = api_docs.entry("shared"), api_docs.entry("shared", area="Foundation/Main")
        a, c = api_docs.A, api_docs.C
        (self.root / "tools").mkdir(exist_ok=True)
        shutil.copy2(ROOT / "tools/api-docs-merge", self.root / "tools/api-docs-merge")
        self.git("config", api_docs.KEY, api_docs.registered(str(self.root)))
        with open(self.root / ".gitattributes", "a") as attributes:
            attributes.write("api-docs/*.json merge=nashi-api-docs\n")
        self.write(api_docs.DOC, api_docs.text([a, shared]))
        self.git("add", ".gitattributes", "tools/api-docs-merge", api_docs.DOC)
        self.git("commit", "-qm", "an entry of api-docs")
        self.item({api_docs.DOC: api_docs.text([a, api_docs.entry("shared", area="Foundation/Branch"), c])},
                  {api_docs.DOC: api_docs.text([a, final, c])})
        return self.writes(api_docs.DOC, api_docs.text([a, final])), api_docs.text([a, final, c])

    def test_the_api_docs_driver_reads_the_rebase_it_settles_in_the_trial(self):
        main_changes, merged = self.api_docs_entries()
        self.check_does(main_changes, self.wait_until("[ -s .git/trials ]"), "sleep 1")
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual(report["status"], "merged", report)
        self.assertNotIn("trial_failed", report)
        self.assertEqual(self.git("show", "main:" + api_docs.DOC), merged)
        self.assert_no_trial_directory_in_root()

    def assert_no_trial_directory_in_root(self):
        self.assertEqual(list(self.root.glob(".git/**/nashi-trial-*")), [])

    def test_one_commit_that_conflicts_alone_ends_the_check_although_the_tips_merge(self):
        self.item(self.ours(), {"lib/shared.txt": LINES})
        self.check_does(self.theirs(), f"git merge-tree --write-tree main item/Demo_First > .git/tips",
                        f"sleep {SLEEP}")
        report = self.land()
        self.assertTrue((self.root / ".git/tips").read_text().strip())
        self.assert_ended(report)
        self.assert_nothing_left()

    def test_a_landing_that_is_not_disturbed_has_no_trial(self):
        self.item(self.ours())
        self.check_does(f"sleep {5 * LOOK}")
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(self.trials(), [])
        self.assertNotIn("trial_failed", report)
        self.assert_no_trial_directory_in_root()

    def test_a_trial_that_cannot_be_made_lets_the_check_run_on(self):
        self.item(self.ours(path="lib/hooked.txt"))
        self.write(".git/driver-does", "exit 129\n")
        self.check_does(self.theirs("lib/hooked.txt"), self.wait_until("[ -s .git/trials ]"), "sleep 1",
                        "rm .git/driver-does")
        report = self.land()
        self.assert_ran_on(report)
        self.assertEqual(report["status"], "merged", report)
        self.assertIn("merge-tree", report["trial_failed"])
        self.assert_no_trial_directory_in_root()

    def test_a_trial_that_takes_too_long_is_given_up(self):
        self.patch("TRIAL_S = 595", "TRIAL_S = 1")
        # Both limits of the trial, in its process and in the landing, start at the driver's pid.
        self.patch("from run_reaper import shared_oracle\n", "from run_reaper import shared_oracle\n"
                   f"sys.path.append({str(held_at_sign.HERE)!r})\nimport held_at_sign\n"
                   'subprocess, time = held_at_sign.trial_limits(Path(__file__).parents[1] / ".git/pid-driver")\n')
        self.git("commit", "-qm", "a short trial", "--", "harness/land_trial.py")
        self.item(self.ours(path="lib/hooked.txt"))
        # The driver never ends by itself, so its end is the trial's doing.
        # The driver's parent is git, and git's is the trial.
        self.write(".git/driver-does", f"awk '{{print $4}}' /proc/$PPID/stat > {self.root}/.git/pid-trial\n"
                   f"echo $$ > {self.root}/.git/pid-driver\nexec sleep {HANG_LIMIT}\n")
        self.check_does(self.theirs("lib/hooked.txt"),
                        self.wait_or_report("[ -s .git/pid-driver ]", "the merge driver wrote no .git/pid-driver"),
                        self.wait_or_report('! kill -0 "$(cat .git/pid-driver)" 2>/dev/null',
                                            "the merge driver was not ended"),
                        'kill -0 "$(cat .git/pid-driver)" 2>/dev/null || touch .git/driver-ended',
                        # Gone once the landing has read what the trial answered.
                        self.wait_or_report('! kill -0 "$(cat .git/pid-trial)" 2>/dev/null',
                                            "the landing did not collect the trial"),
                        "rm .git/driver-does")
        report = self.land()
        missing = self.root / ".git/missing"
        self.assertFalse(missing.exists(), missing.exists() and missing.read_text())
        self.assert_ran_on(report)
        self.assertTrue((self.root / ".git/driver-ended").exists())
        self.assertEqual(report["status"], "merged", report)
        self.assertIn("1 seconds", report["trial_failed"])
        self.assert_no_trial_directory_in_root()

    def test_a_killed_landing_leaves_nothing_of_its_trial(self):
        self.item(self.ours(path="lib/hooked.txt"))
        self.write(".git/driver-does", f"echo $$ > {self.root}/.git/pid-driver\nexec sleep {SLEEP}\n")
        self.check_does(self.theirs("lib/hooked.txt"), f"sleep {SLEEP}")
        process = self.start("First")
        driver = self.root / ".git/pid-driver"
        self.wait_for(lambda: driver.exists() and driver.read_text().strip(), process)
        self.assertEqual(len(self.left()), 1)
        os.killpg(process.pid, signal.SIGKILL)
        process.communicate(timeout=HANG_LIMIT)
        # Well before the trial's elapsed-time backstop.
        deadline = time.monotonic() + 10  # limit: below the elapsed backstop, so only the landing's end explains it
        while (self.left() or alive(int(driver.read_text()))) and time.monotonic() < deadline:
            time.sleep(0.05)
        self.assertFalse(alive(int(driver.read_text())))
        self.assert_nothing_left()


if __name__ == "__main__":
    unittest.main()
