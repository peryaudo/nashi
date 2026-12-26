#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A failed check that harness/land goes on with (land-result.md, "A failed check that is continued")."""
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
sys.path.insert(0, str(ROOT / "harness/tests"))
from hang_limit import HANG_LIMIT
import test_land_builds as scratch
import test_land_records as records

SUITE = "python3 harness/tests/test_long_run.py"
PROBES = "tools/conform --changed Demo"
CASE = "test_a (__main__.Example.test_a)"
OTHER = "test_b (__main__.Example.test_b)"
# The stand-in check prints .git/report and keeps .git/run as tools/check's record of a whole run.
CHECK = '''root=$(cd "$(git rev-parse --git-common-dir)/.." && pwd)
echo x >> "$root/.git/checks"
[ -f "$root/.git/report" ] || exit 0
cat "$root/.git/report"
mkdir -p .build
[ ! -f "$root/.git/run" ] || cp "$root/.git/run" .build/check-run.json
exit 1
'''


def entry(case=CASE, repair="harness/flaky-long-run"):
    return f"{SUITE}\t{case}\t{repair}\n"


def block(command, *lines, status=1):
    return "".join(line + "\n" for line in ("$ " + command, *lines, f"make check: FAILED (status {status}): {command}"))


class LandListedTests(unittest.TestCase):
    git = scratch.LandBuilds.git
    write = scratch.LandBuilds.write

    def setUp(self):
        scratch.LandBuilds.setUp(self)
        self.write("check.sh", CHECK)
        self.git("add", "check.sh")
        self.git("commit", "-qm", "a check that fails on request")
        # The record of a wait for the root belongs to the scratch repository.
        self.env["NASHI_STATE_DIR"] = str(self.root / "harness/state")
        self.wt = self.root / ".worktrees/Demo_First"
        scratch.LandBuilds.item(self, "First", "Sources/first.swift", "func first() {}\n")

    def fails(self, *commands, cases=(CASE,), report=None, run=True):
        """The next check fails these commands, each with these cases."""
        commands = commands or (SUITE,)
        said = report or ("".join(block(command, *("FAIL: " + case for case in cases)) for command in commands)
                          + "make check: FAILED: " + "; ".join(commands) + "\n")
        self.write(".git/report", said)
        if run:
            self.write(".git/run", json.dumps(dict(version=1, failed=list(commands))))

    def land(self, *options):
        done = subprocess.run(["harness/land", "Demo/First", *options], cwd=self.root, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertTrue(done.stdout, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(done.returncode, 0 if report["status"] == "merged" else 1, report)
        return report

    def failed_check(self, **fails):
        self.fails(*fails.pop("commands", ()), **fails)
        report = self.land()
        self.assertEqual(report["status"], "check-failed", report)
        return report

    def listed(self, *entries):
        """Main gets the entries."""
        self.write("harness/flaky-tests.txt", "".join(entries))
        self.git("commit", "-qm", "list flaky tests", "--", "harness/flaky-tests.txt")

    def checks(self):
        return len((self.root / ".git/checks").read_text().split())

    def assert_anew(self, why):
        tip = self.git("rev-parse", "HEAD", where=self.wt)
        main = self.git("rev-parse", "main")
        report = self.land("--listed")
        self.assertEqual(report["status"], "anew", report)
        self.assertIn(why, report["reason"])
        # Nothing is judged, rebased or merged.
        self.assertEqual((self.checks(), self.git("rev-parse", "HEAD", where=self.wt), self.git("rev-parse", "main")),
                         (1, tip, main))

    def test_an_entry_after_the_check_lets_the_landing_go_on(self):
        self.assertIs(self.failed_check()["continuable"], True)
        self.listed(entry())
        report = self.land("--listed")
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "kept")
        self.assertIn("main lists by now every case", report["judged"]["why"])
        self.assertEqual(self.checks(), 1)
        self.assertIn("Sources/first.swift", self.git("ls-tree", "-r", "--name-only", "main").split())

    def test_a_landing_without_the_option_checks_again(self):
        self.failed_check()
        self.listed(entry())
        (self.root / ".git/report").unlink()
        report = self.land()
        self.assertEqual((report["status"], report["judged"]["way"], self.checks()), ("merged", "checked", 2), report)

    def continued_then(self, build_status):
        """Continues a check, onto a main whose new source makes the landing build, which ends so."""
        self.failed_check()
        self.listed(entry())
        self.write("Sources/other.swift", "func other() {}\n")
        self.git("add", "Sources/other.swift")
        self.git("commit", "-qm", "another source")
        self.write(".git/status-Demo_First", build_status)
        report = self.land("--listed")
        (self.root / ".git/status-Demo_First").unlink()
        (self.root / ".git/report").unlink()
        return report

    def assert_checks_again(self):
        report = self.land()
        self.assertEqual((report["status"], report["judged"]["way"], self.checks()), ("merged", "checked", 2), report)

    def test_a_continued_landing_that_fails_its_build_leaves_no_passed_check(self):
        self.assertEqual(self.continued_then("3")["status"], "check-failed")
        self.assert_checks_again()

    def test_a_continued_landing_that_errs_leaves_no_passed_check(self):
        self.assertEqual(self.continued_then("5")["status"], "error")
        self.assert_checks_again()

    def test_a_continued_check_stands_through_the_wait_for_a_clean_root_alone(self):
        self.failed_check()
        self.listed(entry())
        self.write("dirt", "")
        self.assertEqual(self.waiting_land("--listed")["status"], "root-dirty")
        (self.root / "dirt").unlink()
        report = self.land("--listed")
        self.assertEqual((report["status"], report["judged"]["way"], self.checks()), ("merged", "kept", 1), report)

    def test_a_failure_after_the_wait_of_a_continued_check_checks_again(self):
        self.failed_check()
        self.listed(entry())
        self.write("dirt", "")
        self.assertEqual(self.waiting_land("--listed")["status"], "root-dirty")
        (self.root / "dirt").unlink()
        self.write("Sources/other.swift", "func other() {}\n")
        self.git("add", "Sources/other.swift")
        self.git("commit", "-qm", "another source")
        self.write(".git/status-Demo_First", "3")
        self.assertEqual(self.land("--listed")["status"], "check-failed")
        (self.root / ".git/status-Demo_First").unlink()
        (self.root / ".git/report").unlink()
        self.assert_checks_again()

    def waiting_land(self, *options):
        """A landing whose root stays dirty, on a clock that waits no time."""
        done = subprocess.run([sys.executable, "-c", records.REPLACED_CLOCK, "inf", "Demo/First", *options],
                              cwd=self.root, env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertTrue(done.stdout, done.stderr)
        return json.loads(done.stdout)

    def test_the_kept_check_serves_one_time(self):
        self.failed_check()
        self.assert_anew("main does not list every failure")
        self.listed(entry())
        self.assert_anew("no whole failed check")

    def test_no_entry_means_anew(self):
        self.failed_check()
        self.assert_anew("main does not list every failure")

    def test_an_unlisted_case_beside_a_listed_one(self):
        self.failed_check(cases=(CASE, OTHER))
        self.listed(entry())
        self.assert_anew("main does not list every failure of " + SUITE)

    def test_a_failed_probe_beside_a_listed_case(self):
        report = (block(SUITE, "FAIL: " + CASE) + block(PROBES, "FAIL Demo/One/alpha")
                  + f"make check: FAILED: {SUITE}; {PROBES}\n")
        self.failed_check(commands=(SUITE, PROBES), report=report)
        self.listed(entry())
        self.assert_anew("main does not list every failure of " + PROBES)

    def test_a_case_without_a_name(self):
        self.failed_check(report=block(SUITE, "The runner failed.") + f"make check: FAILED: {SUITE}\n")
        self.listed(entry())
        self.assert_anew("main does not list every failure")

    def test_a_cut_report(self):
        self.failed_check(report=block(SUITE, "make check: ... earlier output omitted ...", "FAIL: " + CASE)
                          + f"make check: FAILED: {SUITE}\n")
        self.listed(entry())
        self.assert_anew("the report is cut")

    def test_a_report_without_its_end(self):
        self.failed_check(report=block(SUITE, "FAIL: " + CASE))
        self.listed(entry())
        self.assert_anew("the report is not whole")

    def test_a_status_other_than_1(self):
        self.failed_check(report=block(SUITE, "FAIL: " + CASE, status=2) + f"make check: FAILED: {SUITE}\n")
        self.listed(entry())
        self.assert_anew("not a failure of named cases")

    def test_a_check_that_did_not_run_everything_is_not_kept(self):
        self.assertNotIn("continuable", self.failed_check(run=False))
        self.listed(entry())
        self.assert_anew("no whole failed check")

    def test_a_malformed_run_record_is_named(self):
        self.fails(run=False)
        self.write(".git/run", "{}")
        report = self.land()
        self.assertEqual(report["status"], "check-failed", report)
        self.assertNotIn("continuable", report)
        self.assertIn("not a record of version 1", report["listed_record"])

    def test_a_commit_made_since_the_check(self):
        self.failed_check()
        self.listed(entry())
        self.write(".worktrees/Demo_First/Sources/first.swift", "func changed() {}\n")
        self.git("commit", "-qm", "changed", "--", "Sources/first.swift", where=self.wt)
        self.assert_anew("commit changed since the check")

    def test_a_file_changed_since_the_check(self):
        self.failed_check()
        self.listed(entry())
        self.write(".worktrees/Demo_First/Sources/first.swift", "func changed() {}\n")
        report = self.land("--listed")
        self.assertEqual((report["status"], self.checks()), ("dirty", 1), report)

    def test_a_report_changed_since_the_check(self):
        self.failed_check()
        self.listed(entry())
        with (self.wt / ".build/check.out").open("a") as out:
            out.write("more\n")
        self.assert_anew("the report changed")

    def test_an_entry_the_item_itself_repairs(self):
        self.failed_check()
        self.listed(entry(repair="Demo/First"))
        self.assert_anew("main does not list every failure")


if __name__ == "__main__":
    unittest.main()
