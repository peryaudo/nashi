#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/land keeps a passed `make check` through a conflict in record files alone, and through no
other (land-result.md, "A passed check kept through a conflict in record files"; ADR-0340).

The scratch repository of test_land_builds. `make check` and `make check-records` are stand-ins that
log their runs. Another writer commits on main during the first check, the landing stops, and the
stop is resolved as the flow resolves it, through harness/preland-lints --continue-rebase.
"""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import unittest

sys.path.append(str(Path(__file__).resolve().parent))
import test_land_builds as scratch
from test_land_builds import HANG_LIMIT, HOOK, ROOT

RECORDS = ("DECISIONS.md", "THIRD_PARTY_NOTICES.md", "NOTICE", "docs/note.md")
MAKEFILE = "check:\n\t@sh check.sh\ncheck-records:\n\t@sh records.sh\n"
LOG = 'echo "$slug" >> "$root/.git/%s"\n'


class LandRecordsTests(unittest.TestCase):
    git = scratch.LandBuildsTests.git
    write = scratch.LandBuildsTests.write
    during = scratch.LandBuildsTests.during
    writes = scratch.LandBuildsTests.writes
    builds = scratch.LandBuildsTests.builds
    on_main = scratch.LandBuildsTests.on_main

    def setUp(self):
        scratch.LandBuildsTests.setUp(self)
        # rebase_forms is what the hook reads where the landing redacts paths.
        for path in ("harness/preland-lints", "harness/rebase_forms.py"):
            shutil.copy2(ROOT / path, self.root / path)
        self.write("Makefile", MAKEFILE)
        # commit-main asks it about DECISIONS.md, whose text here is no ADR.
        self.write("harness/adr-purpose", "#!/bin/sh\nexit 0\n")
        (self.root / "harness/adr-purpose").chmod(0o755)
        self.write("check.sh", HOOK % "check" + LOG % "checks")
        self.write("records.sh", HOOK % "records" + LOG % "records"
                   + '[ ! -f "$root/.git/records-fail" ] || exit 1\n')
        for path in RECORDS:
            self.write(path, "base\n")
        self.git("add", ".")
        self.git("commit", "-qm", "record files")
        self.env["NASHI_REBASE_OWNERS"] = "1"
        self.wt = self.root / ".worktrees/Demo_First"

    def start_item(self, changes):
        subprocess.run(["harness/item", "start", "Demo/First"], cwd=self.root, env=self.env, check=True,
                       capture_output=True, timeout=HANG_LIMIT)
        for path, text in changes.items():
            self.write(f".worktrees/Demo_First/{path}", text)
        self.git("add", "--", *changes, where=self.wt)
        self.git("commit", "-qm", "the item", where=self.wt)

    def land(self):
        done = subprocess.run(["harness/land", "Demo/First"], cwd=self.root, env=self.env, capture_output=True,
                              text=True, timeout=HANG_LIMIT)
        self.assertTrue(done.stdout, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(done.returncode, 0 if report["status"] == "merged" else 1, report)
        return report

    def resolve(self, texts, also=None):
        """Resolves the paused rebase; `also` changes the worktree further before it goes on."""
        for path, text in texts.items():
            self.write(f".worktrees/Demo_First/{path}", text)
        self.git("add", "--", *texts, where=self.wt)
        if also:
            also()
        done = subprocess.run(["harness/preland-lints", "--continue-rebase", "Demo/First"], cwd=self.root,
                              env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(json.loads(done.stdout), {"status": "clean"}, done.stderr)

    def stopped_after_a_passed_check(self, paths=("DECISIONS.md",), item=None, main_also=""):
        """An item whose check passed while main took other lines into the same files."""
        self.start_item({**{path: "item\n" for path in paths}, "Sources/first.swift": "func first() {}\n", **(item or {})})
        self.during("check", "First", "".join(self.writes(path, "main\n") for path in paths) + main_also)
        report = self.land()
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(report["judged"]["way"], "checked")
        self.assertEqual(self.runs("checks"), 1)

    def runs(self, log):
        path = self.root / ".git" / log
        return len(path.read_text().split()) if path.exists() else 0

    def both(self, paths):
        return {path: "main\nitem\n" for path in paths}

    def assert_checked_again(self, why):
        report = self.land()
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "checked", report)
        self.assertIn(why, report["judged"]["why"])
        self.assertEqual(self.runs("checks"), 2)
        return report

    def assert_kept(self):
        report = self.land()
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "kept", report)
        self.assertIn("in record files", report["judged"]["why"])
        self.assertEqual((self.runs("checks"), self.runs("records")), (1, 1))
        self.assertIn("Sources/first.swift", self.on_main())

    def test_a_conflict_in_each_record_file_keeps_the_check(self):
        for number, path in enumerate(RECORDS):
            with self.subTest(path=path):
                if number:
                    self.setUp()
                self.stopped_after_a_passed_check([path])
                self.resolve(self.both([path]))
                self.assert_kept()
                self.assertEqual(self.git("show", "main:" + path), "main\nitem\n")

    def test_conflicts_in_all_record_files_keep_the_check_and_the_build_of_new_code_still_runs(self):
        self.stopped_after_a_passed_check(RECORDS, main_also=self.writes("Sources/other.swift"))
        self.resolve(self.both(RECORDS))
        self.assert_kept()
        self.assertEqual(self.builds(), ["Demo_First"])

    def test_a_conflict_in_api_docs_runs_the_whole_check(self):
        path = "api-docs/Demo.json"
        self.stopped_after_a_passed_check(["DECISIONS.md", path])
        self.resolve(self.both(["DECISIONS.md", path]))
        self.assert_checked_again("stopped outside the record files")
        self.assertEqual(self.runs("records"), 0)

    def test_a_source_conflict_beside_a_record_file_runs_the_whole_check(self):
        paths = ["DECISIONS.md", "Sources/base.swift"]
        self.start_item({path: "// item\n" for path in paths})
        self.during("check", "First", "".join(self.writes(path, "// main\n") for path in paths))
        self.assertEqual(self.land()["status"], "conflict")
        self.resolve({path: "// main\n// item\n" for path in paths})
        self.assert_checked_again("stopped outside the record files")

    def test_a_change_beside_the_resolution_runs_the_whole_check(self):
        base = "conformance/goldens/Demo/First/a.json"

        def changing(path, text):
            def change():
                self.write(f".worktrees/Demo_First/{path}", text)
                self.git("add", "--", path, where=self.wt)
            return change

        def mode():
            os.chmod(self.wt / "Sources/first.swift", 0o755)
            self.git("add", "--", "Sources/first.swift", where=self.wt)

        def delete():
            self.git("rm", "-q", "--", "Sources/base.swift", where=self.wt)

        cases = {
            "source": changing("Sources/first.swift", "func first() {}\n// more\n"),
            "test": changing("Tests/DemoTests/a.swift", "// test\n"),
            "probe": changing("conformance/probes/Demo/First/a.swift", "// probe\n"),
            "golden": changing(base, "{}\n"),
            "known gap": changing("docs/known-gaps/Demo/First.md", "gap\n"),
            "all gaps": changing("docs/known-gaps.md", "gap\n"),
            "build file": changing("Package.swift", "// package\n"),
            "new path": changing("unlisted.txt", "new\n"),
            "mode": mode,
            "deleted path": delete,
        }
        for number, (name, change) in enumerate(cases.items()):
            with self.subTest(name):
                if number:
                    self.setUp()
                self.stopped_after_a_passed_check()
                self.resolve(self.both(["DECISIONS.md"]), also=change)
                report = self.assert_checked_again("differs outside the record files")
                self.assertEqual(self.runs("records"), 0, report)

    def test_a_commit_after_the_passed_check_is_another_tip(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        self.write(".worktrees/Demo_First/docs/later.md", "later\n")
        self.git("add", "--", "docs/later.md", where=self.wt)
        self.git("commit", "-qm", "later", where=self.wt)
        self.assert_checked_again("another tip")

    def test_a_failing_check_of_the_record_files_runs_the_whole_check(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        self.write(".git/records-fail", "")
        self.assert_checked_again("a check of the record files failed")
        self.assertEqual(self.runs("records"), 1)

    def test_an_unreadable_record_of_the_passed_check_is_said_and_not_trusted(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        path = Path(self.git("rev-parse", "--git-path", "nashi-passed.json", where=self.wt).strip())
        path.write_text("{")
        self.assert_checked_again("cannot be read")

    def test_a_landing_again_without_a_stop_runs_the_whole_check(self):
        self.start_item({"Sources/first.swift": "func first() {}\n"})
        self.during("check", "First", "touch dirt\n")
        self.assertEqual(self.land()["status"], "root-dirty")
        os.unlink(self.root / "dirt")
        self.assert_checked_again("no rebase has stopped")


if __name__ == "__main__":
    unittest.main()
