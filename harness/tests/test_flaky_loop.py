#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Exercise failure-origin.md's observation and repair protocols in scratch Git repos."""
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import unittest
from unittest.mock import patch

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
import test_dispatch as dispatch_tests

COMMAND = "python3 harness/tests/test_long_run.py"
CASE = "test_wait (__main__.Runner)"
OTHER = "test_start (__main__.Runner)"
REPAIR = "harness/flaky-test_long_run"
LEDGER = "harness/state/flaky/observations.jsonl"
PY_CASE = "test_x (test_build.BuildTests.test_x)"
PY_OTHER = "test_y (test_build.BuildTests.test_y)"
PY_REPAIR = "harness/flaky-BuildTests"
LIST = "harness/flaky-tests.txt"


class FlakySyncTest(dispatch_tests.Scratch):
    def setUp(self):
        super().setUp()
        self.path = Path(self.root)
        self.tip = self.git("rev-parse", "HEAD").strip()
        self.now = time.time_ns() - 10**9
        self.observation = self.path / LEDGER
        self.observation.parent.mkdir(parents=True)

    def git(self, *command):
        return dispatch_tests.git(self.root, *command)

    def observe(self, item=dispatch_tests.ITEM, case=CASE, branch=None, stamp=None, command=COMMAND, main=None):
        with self.observation.open("a") as stream:
            self.now += 1
            stream.write(json.dumps(dict(time_ns=stamp if stamp is not None else self.now,
                                         item=item, branch=branch or self.tip, main=main or self.tip,
                                         command=command, case=case)) + "\n")

    def two_items(self, case=CASE):
        self.observe(case=case)
        self.observe("Foundation/Other", case=case)

    def run_sync(self):
        return subprocess.run(["harness/flaky", "sync"], cwd=self.root, env=dispatch_tests.scratch_env(),
                              text=True, capture_output=True, timeout=HANG_LIMIT)

    def sync(self):
        done = self.run_sync()
        self.assertEqual(done.returncode, 0, done.stderr)
        return json.loads(done.stdout)

    def assert_repair(self):
        matches = [line for line in self.backlog().splitlines() if f"fix {REPAIR} -- " in line]
        line, = matches
        self.assertGreater(self.backlog().index(line), self.backlog().index(dispatch_tests.LINE))
        return line

    def test_single_observation_does_not_list(self):
        self.observe()
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)

    def test_two_items_make_one_commit_and_one_repair(self):
        dispatch_tests.write(self.path / ".git/hooks/pre-commit", "#!/bin/sh\necho checked\n", 0o755)
        self.two_items()
        test = dict(command=COMMAND, case=CASE)
        self.assertEqual(self.sync(), [dict(repair=REPAIR, tests=[test])])
        self.assertEqual(self.git("rev-list", "--count", f"{self.tip}..HEAD").strip(), "1")
        self.assertEqual(self.git("diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD").splitlines(),
                         ["BACKLOG.md", LIST])
        self.assertEqual((self.path / LIST).read_text().splitlines()[-1], f"{COMMAND}\t{CASE}\t{REPAIR}")
        line = self.assert_repair()
        for phrase in (COMMAND, CASE, dispatch_tests.ITEM, "Foundation/Other", "idle",
                       "fully loaded", LIST, "assert at least"):
            self.assertIn(phrase, line)
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-list", "--count", f"{self.tip}..HEAD").strip(), "1")

    def test_status_shows_committed_test_and_repair(self):
        self.two_items()
        self.sync()
        dispatcher = self.load_script("tools/dispatch")
        with redirect_stdout(io.StringIO()) as output:
            self.assertEqual(dispatcher.status(True), 0)
        self.assertEqual(json.loads(output.getvalue())["flaky_tests"],
                         [dict(command=COMMAND, case=CASE, repair=REPAIR)])
        with redirect_stdout(io.StringIO()) as output:
            self.assertEqual(dispatcher.status(False), 0)
        self.assertIn(f"  {CASE} ({COMMAND}) → {REPAIR}", output.getvalue().splitlines())

    def test_invalid_ledger_entries_fail_without_mutation(self):
        for entry in ("symlink", "fifo", "directory", "malformed", "duplicate", "nonfinite", "out-of-range"):
            with self.subTest(entry=entry):
                if entry == "symlink":
                    self.observation.symlink_to(self.path / "BACKLOG.md")
                elif entry == "fifo":
                    os.mkfifo(self.observation)
                elif entry == "directory":
                    self.observation.mkdir()
                elif entry == "malformed":
                    self.observation.write_text("{")
                elif entry == "duplicate":
                    self.observe()
                    self.observation.write_bytes(self.observation.read_bytes() * 2)
                else:
                    self.observe(stamp=float("inf") if entry == "nonfinite" else 2**63)
                result = self.run_sync()
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("observations.jsonl", result.stderr)
                self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)
                if entry == "directory":
                    self.observation.rmdir()
                else:
                    self.observation.unlink()

    def test_sync_repairs_malformed_ledger_and_next_run_lists(self):
        self.observe()
        first = self.observation.read_bytes()
        with self.observation.open("ab") as stream:
            stream.write(first + b"{}\n")
        self.observe("Foundation/Other")
        with self.observation.open("ab") as stream:
            stream.write(b'{"time_ns":')

        done = self.run_sync()
        self.assertNotEqual(done.returncode, 0)
        self.assertIn("observations.jsonl:2: duplicate landing and test", done.stderr)
        self.assertIn("repaired ledger", done.stderr)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)
        rows = [json.loads(line) for line in self.observation.read_bytes().splitlines()]
        self.assertEqual([row["item"] for row in rows], [dispatch_tests.ITEM, "Foundation/Other"])

        group, = self.sync()
        self.assertEqual(group, dict(repair=REPAIR, tests=[dict(command=COMMAND, case=CASE)]))
        self.assertEqual(self.git("rev-list", "--count", f"{self.tip}..HEAD").strip(), "1")

    def test_two_cases_in_one_file_share_the_repair(self):
        self.two_items()
        self.two_items(OTHER)
        group, = self.sync()
        self.assertEqual(group, dict(repair=REPAIR, tests=[dict(command=COMMAND, case=case)
                                                          for case in (OTHER, CASE)]))
        line = self.assert_repair()
        self.assertIn(CASE, line)
        self.assertIn(OTHER, line)

    def test_two_landings_of_unchanged_item_list(self):
        self.observe()
        self.observe()
        group, = self.sync()
        self.assertEqual(group["repair"], REPAIR)

    def test_one_item_that_changes_the_test_or_its_code_does_not_list(self):
        for path in ("harness/tests/test_long_run.py", "harness/long-run"):
            with self.subTest(path=path):
                self.git("switch", "-qc", "test-branch", self.tip)
                dispatch_tests.write(self.path / path, "branch change\n")
                self.git("add", "--", path)
                self.git("commit", "-qm", "branch change")
                branch = self.git("rev-parse", "HEAD").strip()
                self.git("switch", "-q", "main")
                self.git("branch", "-D", "test-branch")
                self.observation.unlink(missing_ok=True)
                self.observe(branch=branch)
                self.observe(branch=branch)
                self.assertEqual(self.sync(), [])
                self.assertEqual(self.git("rev-parse", "main").strip(), self.tip)

    def test_old_observation_does_not_confirm(self):
        self.observe(stamp=self.now - 8 * 86400 * 10**9)
        self.observe("Foundation/Other")
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)

    def test_missing_and_closed_repairs_are_restored(self):
        self.two_items()
        self.sync()
        line = self.assert_repair()
        for replacement in ("", line.replace("[ ]", "[x]", 1) + "\n"):
            with self.subTest(replacement=replacement):
                (self.path / "BACKLOG.md").write_text(self.backlog().replace(line + "\n", replacement))
                self.commit_backlog()
                self.assertEqual(self.sync(), [])
                self.assertEqual(self.assert_repair(), line)
                self.assertNotIn("[x]", self.backlog())

    def test_landed_repair_is_not_relisted_from_old_evidence(self):
        self.two_items()
        self.sync()
        listing = self.path / LIST
        listing.write_text(listing.read_text().split(f"{COMMAND}\t")[0])
        (self.path / "BACKLOG.md").write_text(self.backlog().replace(self.assert_repair() + "\n", ""))
        self.git("commit", "-qm", "repair landed", "--", LIST, "BACKLOG.md")
        repaired = self.git("rev-parse", "HEAD")
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD"), repaired)
        self.assertNotIn(REPAIR, self.backlog())
        self.assertNotIn(CASE, listing.read_text())

    def test_failed_commit_restores_worktree_and_index(self):
        self.two_items()
        dispatch_tests.write(self.path / ".git/hooks/pre-commit", "#!/bin/sh\necho refused >&2\nexit 1\n", 0o755)
        before = [(self.path / file).read_bytes() for file in (LIST, "BACKLOG.md")]
        done = self.run_sync()
        self.assertNotEqual(done.returncode, 0)
        self.assertIn("refused", done.stderr.splitlines())
        self.assertEqual(self.git("status", "--porcelain"), "")
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)
        self.assertEqual([(self.path / file).read_bytes() for file in (LIST, "BACKLOG.md")], before)

    def test_dispatch_tick_lists_then_reads_work_and_survives_sync_failure(self):
        self.two_items()
        dispatcher = self.load_script("tools/dispatch")
        seen = []
        next_work = dispatcher.next_work

        def read_work(tip):
            work = next_work(tip)
            seen.append(REPAIR in work["listed"])
            return work

        with patch.object(dispatcher, "next_work", side_effect=read_work), patch.object(dispatcher, "start", return_value=123):
            runner = dispatcher.Loop()
            runner.tick()
            dispatch_tests.write(self.path / "harness/flaky", "#!/bin/sh\necho refused >&2\nexit 9\n", 0o755)
            runner.tick()
            runner.tick()
        self.assertEqual(seen, [True, True, True])
        events = [entry for entry in self.events() if entry["event"].startswith("flaky-")]
        self.assertEqual([entry["event"] for entry in events], ["flaky-listed", "flaky-sync-failed"])
        self.assertEqual(events[0]["tests"], [dict(command=COMMAND, case=CASE)])
        self.assertEqual(events[0]["repair"], REPAIR)
        self.assertEqual(events[1]["error"], "refused")

    # Python tests of the Swift case (check-signature.md, "Python tests of testSwiftPMBuildCommand").
    def suites(self):
        return self.load_script("tools/check").SUITES

    def fail_python(self, case, items=(dispatch_tests.ITEM, "Foundation/Other"), at=None):
        for item in items:
            self.observe(item, case, command=self.suites(), main=at, branch=at)

    def listed(self):
        return [line.split("\t")[1:] for line in (self.path / LIST).read_text().splitlines() if "\t" in line]

    def test_two_different_python_tests_in_two_items_list_nothing(self):
        self.fail_python(PY_CASE, [dispatch_tests.ITEM])
        self.fail_python(PY_OTHER, ["Foundation/Other"])
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)

    def test_python_test_failing_twice_is_listed_alone_and_repaired_by_class(self):
        self.fail_python(PY_CASE)
        self.fail_python(PY_OTHER, [dispatch_tests.ITEM])
        self.assertEqual(self.sync(), [dict(repair=PY_REPAIR, tests=[dict(command=self.suites(), case=PY_CASE)])])
        self.assertEqual(self.listed(), [[PY_CASE, PY_REPAIR]])
        self.assertIn(f"fix {PY_REPAIR} -- ", self.backlog())

    def test_swift_case_and_module_stand_ins_are_never_listed(self):
        self.fail_python("NashiBuildTests.testSwiftPMBuildCommand")
        self.fail_python("test_build (unittest.loader._FailedTest.test_build)")
        self.fail_python("setUpClass (test_build.BuildTests)")
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), self.tip)

    def test_a_self_test_case_of_check_suites_is_still_listed(self):
        command, case = "conformance/ProbeKit/check-suites --self-test", "test_x (__main__.SelfTest.test_x)"
        for item in (dispatch_tests.ITEM, "Foundation/Other"):
            self.observe(item, case, command=command)
        self.assertEqual(self.sync(), [dict(repair="harness/flaky-check-suites",
                                            tests=[dict(command=command, case=case)])])

    def land_python_repair(self, during=None):
        """Starts the queued repair, lets `during` move main, lands it and closes its line."""
        worktree = subprocess.run(["harness/item", "start", PY_REPAIR], cwd=self.root, check=True,
                                  env=dispatch_tests.scratch_env(), capture_output=True, text=True,
                                  timeout=HANG_LIMIT).stdout.strip()
        if during:
            during()
        dispatch_tests.write(Path(worktree, "docs/repaired.md"), "The test waits for its event now.\n")
        dispatch_tests.git(worktree, "add", "--", "docs/repaired.md")
        dispatch_tests.git(worktree, "commit", "-qm", "Repair the test", "--", "docs/repaired.md")
        landed = subprocess.run(["harness/land", PY_REPAIR], cwd=self.root, env=dispatch_tests.scratch_env(),
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(json.loads(landed.stdout)["status"], "merged", landed.stdout + landed.stderr)
        self.assertIn("Flaky-Repair-Record: ", self.git("log", "-1", "--format=%B"))
        subprocess.run(["tools/next-work", "--done", PY_REPAIR], cwd=self.root, check=True,
                       env=dispatch_tests.scratch_env(), capture_output=True, timeout=HANG_LIMIT)

    def test_entry_that_outlives_its_repair_is_removed_and_not_queued_again(self):
        self.fail_python(PY_CASE)
        self.sync()

        def listed_meanwhile():
            self.fail_python(PY_OTHER)
            self.sync()
            self.assertEqual(self.listed(), [[PY_CASE, PY_REPAIR], [PY_OTHER, PY_REPAIR]])

        self.land_python_repair(listed_meanwhile)
        repaired = self.git("rev-parse", "HEAD").strip()
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.listed(), [])
        self.assertNotIn(PY_REPAIR, self.backlog())
        removed = self.git("rev-parse", "HEAD").strip()
        self.assertNotEqual(removed, repaired)
        # Runs of a main, or of an item branch, without the repair list nothing.
        for case in (PY_CASE, PY_OTHER):
            self.fail_python(case)
            for item in (dispatch_tests.ITEM, "Foundation/Other"):
                self.observe(item, case, command=self.suites(), main=removed, branch=self.tip)
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), removed)
        self.fail_python(PY_CASE, at=removed)
        self.assertEqual(self.sync(), [dict(repair=PY_REPAIR, tests=[dict(command=self.suites(), case=PY_CASE)])])
        # The earlier landing is no reason to remove the new entry.
        head = self.git("rev-parse", "HEAD")
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.git("rev-parse", "HEAD"), head)
        self.assertEqual(self.listed(), [[PY_CASE, PY_REPAIR]])

    def test_entry_left_by_a_repair_that_did_not_land_stays(self):
        self.fail_python(PY_CASE)
        self.sync()
        line, = [line for line in self.backlog().splitlines() if PY_REPAIR in line]
        (self.path / "BACKLOG.md").write_text(self.backlog().replace(line + "\n", ""))
        self.commit_backlog()
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.listed(), [[PY_CASE, PY_REPAIR]])
        self.assertIn(line, self.backlog().splitlines())


AREA = dispatch_tests.ITEM
PROBE = AREA + "/varying"
VARYING = "conformance/VARYING.txt"
QUARANTINE = "conformance/quarantine.txt"


class ProbeLoopTest(dispatch_tests.Scratch):
    def setUp(self):
        super().setUp()
        self.path = Path(self.root)
        self.dispatcher = self.load_script("tools/dispatch")
        self.now = time.time_ns()
        # A waiting product item still takes priority in the queue.
        self.dispatcher.write_json(self.dispatcher.path("memory.json"), {"hold": {AREA: 1e18}})
        dispatch_tests.write(self.path / "tools/load", "#!/bin/sh\necho '{\"room\":false}'\n", 0o755)

        self.git("commit", "-qm", "load fixture", "--", "tools/load")

    def git(self, *args):
        return dispatch_tests.git(self.root, *args).strip()

    def commit(self, name, contents):
        dispatch_tests.write(self.path / name, contents)
        self.git("add", "--", name)
        self.git("commit", "-qm", "fixture record", "--", name)

    def observe(self, source, area=AREA):
        ledger = self.path / LEDGER
        ledger.parent.mkdir(parents=True, exist_ok=True)
        with ledger.open("a") as stream:
            stream.write(json.dumps(dict(time_ns=self.now, source=source, area=area)) + "\n")

    def tick(self):
        d = self.dispatcher
        with patch.object(d.time, "time_ns", return_value=self.now), patch.object(d, "start", return_value=123) as start:
            d.Loop().tick()
        return [call.args for call in start.call_args_list if call.args[1]["flow"] == d.CONFIRM]

    def end(self, flow, meta, result):
        d = self.dispatcher
        folder = Path(d.RUNS, flow)
        d.write_json(str(folder / "meta.json"), dict(meta, started=int(self.now / 10**9)))
        d.write_json(str(folder / "result.json"), result)

    def repair_lines(self, suffix):
        return [line for line in self.backlog().splitlines() if line.startswith(f"- [ ] fix {AREA}{suffix} -- ")]

    def test_nightly_observation_starts_confirmation_and_second_observation_is_throttled(self):
        item = "nightly-2026-12-14"
        self.end(item, dict(flow=self.dispatcher.NIGHTLY, id=item),
                 dict(status="clean", item=item, varying=[AREA]))
        started, = self.tick()
        ledger = self.path / LEDGER
        observed, = [json.loads(line) for line in ledger.read_text().splitlines()]
        self.assertEqual(observed, dict(time_ns=self.now, source="nightly", area=AREA))
        self.assertEqual(started[1]["areas"], [AREA])
        self.end(self.dispatcher.CONFIRM, started[1], dict(status="clean", taken_off=[]))
        self.now += 10**9
        self.observe("landing")
        self.assertEqual(self.tick(), [])
        self.assertEqual([e["event"] for e in self.events() if e["event"].startswith("varying-confirm")],
                         ["varying-confirm-started", "varying-confirm-ended"])
        self.now += self.dispatcher.CONFIRM_INTERVAL_NS
        self.assertEqual(len(self.tick()), 1)

    def test_confirm_and_nightly_are_exclusive_but_items_are_allowed(self):
        self.observe("conform")
        d = self.dispatcher
        dir_name = Path(d.RUNS, "test-run")
        d.write_json(str(dir_name / "meta.json"), {"id": "test-run", "flow": d.NIGHTLY, "pid": os.getpid()})
        self.assertEqual(self.tick(), [])
        d.write_json(str(dir_name / "meta.json"), {"id": AREA, "flow": "fix", "pid": os.getpid()})
        started, = self.tick()
        folder = Path(d.RUNS, d.CONFIRM)
        d.write_json(str(folder / "meta.json"), dict(started[1], pid=os.getpid()))
        self.assertEqual(self.tick(), [])
        self.assertFalse(d.Loop().nightly_due(d.runs()))

    def test_confirm_adds_one_repair_with_one_commit_and_displays_it(self):
        self.observe("landing")
        started, = self.tick()
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        self.commit("conformance/TARGET_AREAS.txt", AREA + "\n")
        measured = self.git("rev-parse", "HEAD")
        self.end(self.dispatcher.CONFIRM, started[1], dict(status="clean", taken_off=[PROBE]))
        self.assertEqual(self.tick(), [])
        line, = self.repair_lines("Varying")
        self.assertIn(PROBE, line)
        self.assertIn("`Sources/`", line)
        self.assertIn("Do not change a probe or golden", line)
        self.assertGreater(self.backlog().index(line), self.backlog().index(dispatch_tests.LINE))
        self.assertEqual(self.git("rev-list", "--count", f"{measured}..HEAD"), "1")
        self.assertEqual(self.tick(), [])
        self.assertEqual(self.git("rev-list", "--count", f"{measured}..HEAD"), "1")
        ended, = [event for event in self.events() if event["event"] == "varying-confirm-ended"]
        self.assertEqual(ended["taken_off"], [PROBE])
        answer = self.dispatch("status", "--json")
        self.assertEqual(answer.returncode, 0, answer.stderr)
        self.assertEqual(json.loads(answer.stdout)["flaky_probes"],
                         [dict(area=AREA, kind="varying", repair=AREA + "Varying", line=line, state="actionable")])

    def test_landed_repair_is_deferred_until_confirmation_and_restored_only_if_still_varying(self):
        for still_varying in (False, True):
            with self.subTest(still_varying=still_varying):
                if not (self.path / VARYING).exists() or not (self.path / VARYING).read_text():
                    self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
                self.assertEqual(self.tick(), [])
                line, = self.repair_lines("Varying")
                self.assertIn(f"`docs/known-gaps/{AREA}.md`", line)
                item = AREA + "Varying"
                self.now += self.dispatcher.CONFIRM_INTERVAL_NS
                self.end(item.replace("/", "_"), dict(flow="fix", id=item), dict(status="landed", item=item))
                started, = self.tick()
                self.assertEqual(started[1]["areas"], [AREA])
                self.assertEqual(self.repair_lines("Varying"), [])
                if not still_varying:
                    self.commit(VARYING, "")
                self.end(self.dispatcher.CONFIRM, started[1], dict(status="clean", taken_off=[]))
                head = self.git("rev-parse", "HEAD")
                self.assertEqual(self.tick(), [])
                self.assertEqual(self.repair_lines("Varying"), [line] if still_varying else [])
                self.assertEqual(self.git("rev-list", "--count", f"{head}..HEAD"), str(int(still_varying)))

    def test_sync_keeps_existing_planner_wording_and_recreates_a_missing_line(self):
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        custom = f"- [ ] fix {AREA}Varying -- planner goal"
        self.commit("BACKLOG.md", self.backlog() + custom + "\n")
        head = self.git("rev-parse", "HEAD")
        self.assertEqual(self.tick(), [])
        self.assertEqual(self.repair_lines("Varying"), [custom])
        self.assertEqual(self.git("rev-parse", "HEAD"), head)
        self.commit("BACKLOG.md", self.backlog().replace(custom + "\n", ""))
        self.assertEqual(self.tick(), [])
        line, = self.repair_lines("Varying")
        self.assertIn(PROBE, line)

    def test_only_quarantine_for_disagreeing_simulator_runs_queues_a_repair(self):
        self.commit(QUARANTINE, f"{AREA}/different oracle: 3 runs did not agree\n"
                               "Foundation/Other/crash oracle: timed out\n")
        self.assertEqual(self.tick(), [])
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"{AREA}/different", line)
        self.assertIn("§7.2", line)
        self.assertIn(f"`docs/known-gaps/{AREA}.md`", line)
        self.assertEqual(self.backlog().count("Quarantined -- "), 1)
        self.assertEqual(self.repair_lines("Varying"), [])

    def test_holdout_varying_and_quarantined_repairs_show_area_only(self):
        # This fresh identifier exists only in the test fixture's holdout records.
        name = "private_" + os.urandom(8).hex()
        records = "/".join(["conformance", "goldens", "_holdout"])
        self.commit(records + "/VARYING.txt", f"{AREA}/{name} 2026-12-14 2 3\n")
        self.commit(records + "/quarantine.txt", f"{AREA}/{name} oracle: 3 runs did not agree\n")
        self.assertEqual(self.tick(), [])
        self.assertEqual(len(self.repair_lines("Varying")), 1)
        self.assertEqual(len(self.repair_lines("Quarantined")), 1)
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        for text in (self.backlog(), status.stdout, status.stderr, json.dumps(self.events())):
            self.assertNotIn(name, text)
        self.assertEqual(self.backlog().count("some holdout probes"), 2)

    def test_bad_committed_record_paths_report_failure_without_a_repair(self):
        file = self.path / VARYING
        for kind in ("symlink", "directory", "wrong-case"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    file.symlink_to("quarantine.txt")
                    path = VARYING
                elif kind == "directory":
                    path = VARYING
                    dispatch_tests.write(file / "entry", "irrelevant\n")
                else:
                    path = VARYING.lower()
                    dispatch_tests.write(self.path / path, "")
                self.git("add", "--", path)
                self.git("commit", "-qm", "invalid record path", "--", path)
                head = self.git("rev-parse", "HEAD")
                status = self.dispatch("status", "--json")
                self.assertEqual((status.returncode, status.stdout), (1, ""))
                self.assertIn("conformance/VARYING.txt:", status.stderr)
                self.assertEqual(self.tick(), [])
                self.assertEqual(self.git("rev-parse", "HEAD"), head)
                self.git("rm", "-r", "--", path)
                self.git("commit", "-qm", "remove invalid record", "--", path)

    def test_untracked_hidden_fifo_is_outside_the_committed_record(self):
        hidden = (self.path / VARYING).with_name(".VARYING.txt")
        os.mkfifo(hidden)
        answer = self.dispatch("status", "--json")
        self.assertEqual(answer.returncode, 0, answer.stderr)
        self.assertEqual(json.loads(answer.stdout)["flaky_probes"], [])

    def test_confirm_flow_invokes_the_scoped_nightly(self):
        dispatch_tests.write(self.path / "tools/nightly",
                             "#!/bin/sh\n"
                             f'test "$*" = "--confirm {AREA}" || exit 2\n'
                             "echo '{\"status\":\"clean\",\"taken_off\":[]}'\n", 0o755)
        result = self.flow("nightly", {"confirm": [AREA]})
        self.assertEqual(result, dict(status="clean", taken_off=[]))

    def test_branch_only_area_cannot_block_confirmation_of_a_landed_repair(self):
        branch_only = "Foundation/BranchOnly"
        self.observe("landing", branch_only)
        self.observe("landing")
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        failed, = self.tick()
        self.assertEqual(failed[1]["areas"], [branch_only])
        line, = self.repair_lines("Varying")
        item = AREA + "Varying"
        self.end(item.replace("/", "_"), dict(flow="fix", id=item), dict(status="landed", item=item))
        self.end(self.dispatcher.CONFIRM, failed[1],
                 dict(status="failed", reason=f"no probes in: {branch_only}"))
        confirmed, = self.tick()
        self.assertEqual(confirmed[1]["areas"], [AREA])
        self.assertEqual(self.repair_lines("Varying"), [])
        self.end(self.dispatcher.CONFIRM, confirmed[1], dict(status="clean", taken_off=[]))
        self.now += 1
        self.assertEqual(self.tick(), [])
        self.assertEqual(self.repair_lines("Varying"), [line])

    def test_sync_preserves_closed_and_stuck_probe_repairs(self):
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n"
                             "Foundation/Other/stuck 2026-12-14 1 4\n")
        self.commit(QUARANTINE, f"{AREA}/different oracle: 3 runs did not agree\n")
        closed = [f"- [x] fix {AREA}{kind} -- old goal" for kind in ("Varying", "Quarantined")]
        stuck = "- [!] fix Foundation/OtherVarying -- planner goal -- stuck: blocked"
        self.commit("BACKLOG.md", self.backlog() + "\n".join([*closed, stuck]) + "\n")
        head = self.git("rev-parse", "HEAD")
        backlog = self.backlog()
        self.assertEqual(self.tick(), [])
        self.assertEqual(self.git("rev-parse", "HEAD"), head)
        self.assertEqual(self.backlog(), backlog)

    def run_scratch(self, *args, cwd=None):
        return subprocess.run(args, cwd=cwd or self.root, env=dispatch_tests.scratch_env(),
                              check=True, capture_output=True, text=True, timeout=HANG_LIMIT).stdout

    def sync_probes(self):
        self.assertEqual(json.loads(self.run_scratch("harness/flaky", "sync")), [])

    def land_repair(self, suffix, after_queue=None, *, explanation=None, repair_change=None,
                    notes="docs/known-gaps.md", explained=()):
        self.sync_probes()
        line, = self.repair_lines(suffix)
        scope = self.git("rev-parse", "HEAD")
        if after_queue is not None:
            after_queue()
        base = self.git("rev-parse", "HEAD")
        item = AREA + suffix
        worktree = self.run_scratch("harness/item", "start", item).strip()
        dispatch_tests.write(Path(worktree, notes), explanation or "Repeated observations still disagree.\n")
        paths = [notes]
        if repair_change:
            dispatch_tests.write(Path(worktree, repair_change), "// repair fixture\n")
            paths.append(repair_change)
        dispatch_tests.git(worktree, "add", "--", *paths)
        dispatch_tests.git(worktree, "commit", "-qm", "Document the remaining gap", "--", *paths)
        repaired = dispatch_tests.git(worktree, "rev-parse", "HEAD").strip()
        result = json.loads(self.run_scratch("harness/land", item))
        self.assertEqual(result["status"], "merged")
        landed = self.git("rev-parse", "HEAD")
        self.assertEqual(self.git("rev-parse", "HEAD^"), repaired)
        record = dict(landed=item, commit=repaired, scope=scope, base=base)
        if suffix == "Quarantined":
            record["explained"] = sorted(explained)
        self.assertIn(f'Probe-Repair-Record: {json.dumps(record)}',
                      self.git("log", "-1", "--format=%B").splitlines())
        self.run_scratch("tools/next-work", "--done", item)
        return landed, line

    def record_oracle(self, probe, measured, *, cached=False, clears=False):
        self.git("switch", "-qc", "item/oracle-fixture")
        result_path = "oracle/results/oracle-fixture.json"
        with (self.path / ".git/info/exclude").open("a") as stream:
            stream.write("\n/oracle/results/\n")
        reply = dict(id=probe, cached=cached, status="quarantined")
        if clears:
            (self.path / QUARANTINE).write_text("")
            reply.update(status="golden", golden=f"conformance/goldens/{probe}.json")
        dispatch_tests.write(self.path / result_path, json.dumps(dict(
            result=1, kind="run", id="oracle-fixture", exit=0 if clears else 1, ok=clears, probes=[reply])))
        self.run_scratch("harness/commit-goldens", "4", AREA, measured, result_path)
        self.git("switch", "-q", "main")
        self.git("merge", "--ff-only", "item/oracle-fixture")
        self.git("branch", "-D", "item/oracle-fixture")

    def assert_no_requeue(self, suffix):
        head = self.git("rev-parse", "HEAD")
        for _ in range(2):
            self.sync_probes()
            self.assertEqual(self.git("rev-parse", "HEAD"), head)
            self.assertEqual(self.repair_lines(suffix), [])

    def test_landed_quarantine_requeues_once_for_fresh_oracle_judgment(self):
        before = self.git("rev-parse", "HEAD")
        quarantine = f"{PROBE} oracle: 3 runs did not agree\n"
        self.commit(QUARANTINE, quarantine)
        landed, line = self.land_repair("Quarantined")
        self.assert_no_requeue("Quarantined")
        self.record_oracle(PROBE, before)
        self.assert_no_requeue("Quarantined")
        self.record_oracle(PROBE, landed, cached=True)
        self.assert_no_requeue("Quarantined")
        self.record_oracle(PROBE, landed)
        head = self.git("rev-parse", "HEAD")
        for _ in range(2):
            self.sync_probes()
            self.assertEqual(self.repair_lines("Quarantined"), [line])
            self.assertEqual(self.git("rev-list", "--count", f"{head}..HEAD"), "1")
            self.assertEqual((self.path / QUARANTINE).read_text(), quarantine)

    def test_fresh_judgment_leaves_other_known_gap_out_of_goal(self):
        other = AREA + "/other_gap"
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n"
                                f"{other} oracle: 3 runs did not agree\n")
        landed, _ = self.land_repair("Quarantined")
        self.record_oracle(PROBE, landed)
        self.sync_probes()
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"`{PROBE}`", line)
        self.assertNotIn(f"`{other}`", line)

    def test_invalid_oracle_results_fail_before_recording(self):
        head = self.git("rev-parse", "HEAD")
        self.git("switch", "-qc", "item/oracle-fixture")
        directory = self.path / "oracle/results"
        directory.mkdir(parents=True)
        path = directory / "oracle-fixture.json"
        entry = dict(id=PROBE, status="quarantined", cached=False)
        duplicate = json.dumps(dict(result=1, kind="run", id=path.stem, exit=1,
                                    ok=False, probes=[entry, entry]))
        for kind in ("missing", "case-only", "hidden", "directory", "symlink", "fifo", "duplicate", "invalid"):
            with self.subTest(kind=kind):
                arg = path
                if kind == "case-only":
                    path.write_text(duplicate)
                    arg = path.with_name(path.name.upper())
                elif kind == "hidden":
                    arg = path.with_name("." + path.name)
                    arg.write_text(duplicate)
                elif kind == "directory":
                    path.mkdir()
                elif kind == "symlink":
                    path.symlink_to(self.path / "BACKLOG.md")
                elif kind == "fifo":
                    os.mkfifo(path)
                elif kind in ("duplicate", "invalid"):
                    path.write_text(duplicate if kind == "duplicate" else "[")
                done = subprocess.run(["harness/commit-goldens", "4", AREA, head,
                                       str(arg.relative_to(self.path))],
                                      cwd=self.root, env=dispatch_tests.scratch_env(), capture_output=True,
                                      text=True, timeout=HANG_LIMIT)
                self.assertEqual((done.returncode, done.stdout), (1, ""))
                self.assertTrue(done.stderr.startswith("probe-repairs: "), done.stderr)
                self.assertEqual(self.git("rev-parse", "HEAD"), head)
                if kind == "directory":
                    path.rmdir()
                else:
                    path.unlink(missing_ok=True)
                    arg.unlink(missing_ok=True)

    def test_later_oracle_clears_quarantine(self):
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n")
        landed, _ = self.land_repair("Quarantined")
        self.record_oracle(PROBE, landed, clears=True)
        self.assertEqual((self.path / QUARANTINE).read_text(), "")
        self.assert_no_requeue("Quarantined")

    def test_later_quarantine_for_an_uncovered_probe_queues_area(self):
        quarantine = f"{PROBE} oracle: 3 runs did not agree\n"
        self.commit(QUARANTINE, quarantine)
        self.land_repair("Quarantined")
        new_probe = AREA + "/newly_quarantined"
        self.commit(QUARANTINE, quarantine + f"{new_probe} oracle: 3 runs did not agree\n")
        self.sync_probes()
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"`{new_probe}`", line)

    def test_probe_added_after_repair_was_queued_is_outside_its_scope(self):
        quarantine = f"{PROBE} oracle: 3 runs did not agree\n"
        self.commit(QUARANTINE, quarantine)
        new_probe = AREA + "/while_queued"
        self.land_repair("Quarantined", lambda: self.commit(
            QUARANTINE, quarantine + f"{new_probe} oracle: 3 runs did not agree\n"))
        self.sync_probes()
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"`{new_probe}`", line)

    def test_sync_preserves_repair_with_dependency(self):
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n")
        line = f"- [ ] fix {AREA}Quarantined after=harness/other -- planner goal"
        self.commit("BACKLOG.md", self.backlog() + line + "\n")
        head, backlog = self.git("rev-parse", "HEAD"), self.backlog()
        self.sync_probes()
        self.assertEqual((self.git("rev-parse", "HEAD"), self.backlog()), (head, backlog))

    def test_landed_varying_repair_requires_a_nightly_that_measured_its_area(self):
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        landed, line = self.land_repair("Varying")
        worktree = self.path / ".worktrees/nightly-fixture"
        self.git("worktree", "add", "--detach", str(worktree), landed)
        self.assert_no_requeue("Varying")
        for area in ("Foundation/Other", AREA):
            message = "[M4][nightly-confirm] Record probe confirmation\n\nProbe-Repair-Record: "
            message += json.dumps(dict(nightly=area, measured=landed))
            before = self.git("rev-parse", "HEAD")
            self.run_scratch("harness/commit-main", "--from-nightly", str(worktree), VARYING, "-m", message)
            self.assertEqual(self.git("rev-parse", "HEAD^"), before)
            if area != AREA:
                self.assert_no_requeue("Varying")
        self.sync_probes()
        self.assertEqual(self.repair_lines("Varying"), [line])

    def record_nightly(self):
        measured = self.git("rev-parse", "HEAD")
        worktree = self.path / ".worktrees/nightly-fixture"
        self.git("worktree", "add", "--detach", str(worktree), measured)
        message = "[M4][nightly] Record fixture result\n\nProbe-Repair-Record: "
        message += json.dumps(dict(nightly=None, measured=measured))
        self.run_scratch("harness/commit-main", "--from-nightly", str(worktree), VARYING, "-m", message)
        self.assertEqual(self.git("rev-parse", "HEAD^"), measured)
        self.git("worktree", "remove", str(worktree))

    def assert_probe_status(self, suffix, state, line=None):
        repair = AREA + suffix
        answer = self.dispatch("status", "--json")
        self.assertEqual(answer.returncode, 0, answer.stderr)
        self.assertEqual(json.loads(answer.stdout)["flaky_probes"], [
            dict(area=AREA, kind=suffix.lower(), repair=repair, line=line, state=state)])
        answer = self.dispatch("status")
        self.assertEqual(answer.returncode, 0, answer.stderr)
        label = {"explained": " (explained)", "awaiting_judgment": " (awaiting judgment)",
                 "actionable": " (no backlog line)" if line is None else ""}[state]
        self.assertIn(f"  {AREA} → {line or repair}{label}", answer.stdout.splitlines())

    def test_status_distinguishes_explained_pending_and_actionable_areas(self):
        for suffix, path, entry in (
            ("Varying", VARYING, " 2026-12-14 2 3\n"),
            ("Quarantined", QUARANTINE, " oracle: 3 runs did not agree\n"),
        ):
            with self.subTest(suffix=suffix):
                other = AREA + "/unexplained"
                self.commit(path, PROBE + entry + other + entry)
                self.assert_probe_status(suffix, "actionable")
                self.land_repair(suffix, explanation=f"- `{PROBE}`: {suffix} observations disagree.\n",
                                 explained=(PROBE,))
                self.assert_probe_status(suffix, "awaiting_judgment")
                self.commit(path, PROBE + entry)
                self.assert_probe_status(suffix, "explained")
                self.commit(path, PROBE + entry + AREA + "/new_probe" + entry)
                self.assert_probe_status(suffix, "actionable")
                self.sync_probes()
                line, = self.repair_lines(suffix)
                self.assert_probe_status(suffix, "actionable", line)
                self.commit(path, "")
                self.commit("BACKLOG.md", self.backlog().replace(line + "\n", ""))

    def test_explained_varying_probe_stays_out_after_two_nightlies_and_requeues_on_source_change(self):
        source = f"conformance/probes/{PROBE}.swift"
        self.commit(source, "// original fixture\n")
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        self.land_repair("Varying", explanation=f"- `{PROBE}`: Observations disagree.\n")
        for _ in range(2):
            self.record_nightly()
            self.assert_no_requeue("Varying")
            self.assert_probe_status("Varying", "explained")
        self.commit(source, "// changed fixture\n")
        self.assert_probe_status("Varying", "actionable")
        head = self.git("rev-parse", "HEAD")
        for _ in range(2):
            self.sync_probes()
            line, = self.repair_lines("Varying")
            self.assertIn(f"`{PROBE}`", line)
            self.assertEqual(self.git("rev-list", "--count", f"{head}..HEAD"), "1")

    def test_explained_probe_does_not_hide_a_new_probe_in_the_same_area(self):
        first = f"{PROBE} 2026-12-14 2 3\n"
        self.commit(VARYING, first)
        name = PROBE.rsplit("/", 1)[1]
        self.land_repair("Varying", explanation=f"- `{AREA}Varying`: `{name}` still varies.\n")
        self.record_nightly()
        self.assert_no_requeue("Varying")
        other = AREA + "/new_varying"
        self.commit(VARYING, first + f"{other} 2026-12-14 2 3\n")
        self.sync_probes()
        line, = self.repair_lines("Varying")
        self.assertIn(f"`{other}`", line)
        self.assertNotIn(f"`{PROBE}`", line)

    def test_explained_quarantine_ignores_fresh_oracle_result_until_golden_changes(self):
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n")
        landed, line = self.land_repair("Quarantined", explanation=f"- `{PROBE}`: Runs disagree.\n",
                                        explained=(PROBE,))
        self.record_oracle(PROBE, landed)
        self.assert_no_requeue("Quarantined")
        self.assert_probe_status("Quarantined", "explained")
        self.commit(f"conformance/goldens/{PROBE}.json", "{}\n")
        self.assert_probe_status("Quarantined", "actionable")
        self.sync_probes()
        self.assertEqual(self.repair_lines("Quarantined"), [line])

    def test_quarantine_landing_records_explanations_and_queues_only_remaining_probes(self):
        other = AREA + "/other"
        entry = " oracle: 3 runs did not agree\n"
        quarantine = PROBE + entry + other + entry
        self.commit(QUARANTINE, quarantine)
        notes = f"docs/known-gaps/{AREA}.md"
        explanation = f"- `{PROBE}`: Varies on the simulator itself.\n"
        landed, _ = self.land_repair("Quarantined", notes=notes, explanation=explanation,
                                     explained=(PROBE,))
        self.record_oracle(PROBE, landed)
        self.record_oracle(other, landed)
        self.assertEqual(self.tick(), [])
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"`{other}`", line)
        self.assertNotIn(f"`{PROBE}`", line)
        self.assertEqual((self.path / QUARANTINE).read_text(), quarantine)
        landed, _ = self.land_repair("Quarantined", notes=notes,
                                     explanation=explanation + f"- `{other}`: Varies on the simulator itself.\n",
                                     explained=(PROBE, other))
        self.record_oracle(other, landed)
        self.assertEqual(self.tick(), [])
        self.assert_no_requeue("Quarantined")
        self.assertEqual((self.path / QUARANTINE).read_text(), quarantine)
        # A new quarantine of the same identifier is separate from the explained one.
        self.commit(QUARANTINE, other + entry)
        self.commit(QUARANTINE, quarantine)
        self.assertEqual(self.tick(), [])
        line, = self.repair_lines("Quarantined")
        self.assertIn(f"`{PROBE}`", line)
        self.assertNotIn(f"`{other}`", line)
        self.assertEqual((self.path / QUARANTINE).read_text(), quarantine)

    def test_repair_after_requarantine_waits_for_fresh_oracle_judgment(self):
        quarantine = f"{PROBE} oracle: 3 runs did not agree\n"
        self.commit(QUARANTINE, quarantine)
        notes = f"docs/known-gaps/{AREA}.md"
        first, _ = self.land_repair("Quarantined", notes=notes,
                                    explanation=f"- `{PROBE}`: Varies on the simulator itself.\n",
                                    explained=(PROBE,))
        self.commit(QUARANTINE, "")
        self.commit(QUARANTINE, quarantine)
        self.assertEqual(self.tick(), [])
        second, line = self.land_repair("Quarantined", notes=notes)
        self.assertEqual(self.tick(), [])
        self.assert_no_requeue("Quarantined")
        self.assert_probe_status("Quarantined", "awaiting_judgment")
        self.record_oracle(PROBE, first)
        self.assert_no_requeue("Quarantined")
        self.record_oracle(PROBE, second)
        self.assertEqual(self.tick(), [])
        self.assertEqual(self.repair_lines("Quarantined"), [line])
        self.assertEqual((self.path / QUARANTINE).read_text(), quarantine)

    def test_invalid_quarantine_explanation_record_fails_without_queueing(self):
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n")
        for explained in ([PROBE, PROBE], [AREA + "/not_listed"], ["Other/Area/probe"], None):
            with self.subTest(explained=explained):
                parent = self.git("rev-parse", "HEAD")
                record = dict(landed=AREA + "Quarantined", commit=parent, scope=parent,
                              base=parent, explained=explained)
                self.git("commit", "--allow-empty", "-qm", "Invalid fixture record", "-m",
                         "Probe-Repair-Record: " + json.dumps(record))
                head = self.git("rev-parse", "HEAD")
                answer = self.dispatch("status", "--json")
                self.assertEqual((answer.returncode, answer.stdout), (1, ""))
                self.assertIn(f"{head}: invalid or duplicate Probe-Repair-Record trailer", answer.stderr)
                self.assertEqual(self.tick(), [])
                self.assertEqual(self.git("rev-parse", "HEAD"), head)
                self.assertEqual(self.repair_lines("Quarantined"), [])

    def test_editing_only_the_matching_gap_entry_requeues_the_probe(self):
        notes = "docs/known-gaps.md"
        explanation = f"- `{PROBE}`: Observations disagree.\n"
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        _, line = self.land_repair("Varying", explanation=explanation)
        self.commit(notes, explanation + "- Unrelated gap.\n")
        self.record_nightly()
        self.assert_no_requeue("Varying")
        self.commit(notes, explanation.replace("disagree", "vary") + "- Unrelated gap.\n")
        self.sync_probes()
        self.assertEqual(self.repair_lines("Varying"), [line])

    def test_area_file_and_legacy_file_both_explain_probes(self):
        other = AREA + "/legacy_gap"
        name = PROBE.rsplit("/", 1)[1]
        notes = f"docs/known-gaps/{AREA}.md"
        legacy = "docs/known-gaps.md"
        entry = f"- `{other}`: Legacy explanation.\n"
        self.commit(legacy, entry)
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n{other} 2026-12-14 2 3\n")
        explanation = f"- `{name}`: Observations disagree.\n"
        self.land_repair("Varying", explanation=explanation, notes=notes)
        self.record_nightly()
        self.assert_no_requeue("Varying")
        self.assert_probe_status("Varying", "explained")
        # Moving the existing entry whole into its area file preserves the explanation.
        self.commit(notes, explanation + entry)
        self.commit(legacy, "# Known gaps\n")
        self.commit("docs/known-gaps/Foundation/Other.md", explanation)
        self.assert_probe_status("Varying", "explained")
        self.commit(notes, entry)
        self.sync_probes()
        line, = self.repair_lines("Varying")
        self.assertIn(f"`{PROBE}`", line)
        self.assertNotIn(f"`{other}`", line)

    def test_invalid_committed_area_gap_file_reports_failure(self):
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        self.land_repair("Varying", explanation=f"- `{PROBE}`: Observations disagree.\n")
        notes = f"docs/known-gaps/{AREA}.md"
        file = self.path / notes
        file.parent.mkdir(parents=True)
        hidden = file.with_name("." + file.name)
        os.mkfifo(hidden)
        self.assert_probe_status("Varying", "explained")
        for kind in ("symlink", "directory", "wrong-case", "invalid-utf8"):
            with self.subTest(kind=kind):
                path = notes
                if kind == "symlink":
                    file.symlink_to("../Other.md")
                elif kind == "directory":
                    dispatch_tests.write(file / "entry", "irrelevant\n")
                elif kind == "wrong-case":
                    path = str(file.with_name(file.name.lower()).relative_to(self.path))
                    dispatch_tests.write(self.path / path, "")
                else:
                    file.write_bytes(b"\xff")
                self.git("add", "--", path)
                self.git("commit", "-qm", "invalid area gap file", "--", path)
                head = self.git("rev-parse", "HEAD")
                status = self.dispatch("status", "--json")
                self.assertEqual((status.returncode, status.stdout), (1, ""))
                self.assertIn(notes + ":", status.stderr)
                self.assertEqual(self.tick(), [])
                self.assertEqual(self.git("rev-parse", "HEAD"), head)
                self.git("rm", "-r", "--", path)
                self.git("commit", "-qm", "remove invalid area gap file", "--", path)

    def test_repair_that_changes_sources_still_requeues_after_a_nightly(self):
        self.commit(VARYING, f"{PROBE} 2026-12-14 2 3\n")
        _, line = self.land_repair("Varying", explanation=f"- `{PROBE}`: Observations disagree.\n",
                                   repair_change="Sources/Foundation/Repair.swift")
        self.assert_no_requeue("Varying")
        self.record_nightly()
        self.sync_probes()
        self.assertEqual(self.repair_lines("Varying"), [line])

    def test_repair_that_changes_probe_still_requeues_after_an_oracle_result(self):
        source = f"conformance/probes/{PROBE}.swift"
        self.commit(source, "// original fixture\n")
        self.commit(QUARANTINE, f"{PROBE} oracle: 3 runs did not agree\n")
        landed, line = self.land_repair("Quarantined", explanation=f"- `{PROBE}`: Runs disagree.\n",
                                        repair_change=source)
        self.assert_no_requeue("Quarantined")
        self.record_oracle(PROBE, landed)
        self.sync_probes()
        self.assertEqual(self.repair_lines("Quarantined"), [line])

    def test_failed_confirm_keeps_tick_running_and_retries_after_the_interval(self):
        self.observe("conform")
        started, = self.tick()
        self.end(self.dispatcher.CONFIRM, started[1], dict(status="failed", reason="build failed"))
        self.commit(QUARANTINE, f"{AREA}/different oracle: 3 runs did not agree\n")
        self.assertEqual(self.tick(), [])
        self.assertEqual(len(self.repair_lines("Quarantined")), 1)
        ended, = [event for event in self.events() if event["event"] == "varying-confirm-ended"]
        self.assertEqual((ended["ok"], ended["taken_off"]), (False, []))
        self.now += self.dispatcher.CONFIRM_INTERVAL_NS
        resumed, = self.tick()
        self.assertEqual(resumed[1]["areas"], [AREA])


if __name__ == "__main__":
    unittest.main()
