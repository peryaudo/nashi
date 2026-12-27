# SPDX-License-Identifier: Apache-2.0
"""Landing telemetry fixtures for landing-rows.md, version 1."""
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
import fcntl
import hashlib
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import landing_rows as rows


class Redactor:
    names = {"fictionalprivatecase": {"Demo/Shapes"}}

    def named(self, value):
        return {name: areas for name, areas in self.names.items() if name in value.lower()}

    def safe(self, value):
        return "sha256:" + hashlib.sha256(value.encode()).hexdigest() if self.named(value) else value


class LandingRows(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.state = self.root / "state"
        environment = patch.dict(os.environ, NASHI_STATE_DIR=str(self.state), NASHI_DISPATCH_RUN_ID="run-a")
        environment.start()
        self.addCleanup(environment.stop)
        cpu = patch.object(rows, "cpu", return_value=31.5)
        cpu.start()
        self.addCleanup(cpu.stop)
        self.file = self.state / "landings.jsonl"

    def finish(self, landing, **answer):
        return landing.finish(dict(status="merged", **answer), self.root)

    def test_simultaneous_completions_and_check_samples(self):
        first = rows.begin(self.root, "Demo/First")
        second = rows.begin(self.root, "Demo/Second")
        with first.checking("check") as a:
            with second.checking("check") as b:
                a["early"] = False
                b["early"] = False
            self.assertEqual(b["start_sample"], {"cpu_busy_15_min": 31.5, "other_checks": 1})
            self.assertEqual(b["end_sample"], b["start_sample"])
        self.assertEqual(a["start_sample"], {"cpu_busy_15_min": 31.5, "other_checks": 0})
        with ThreadPoolExecutor(max_workers=2) as pool:
            keys = set(pool.map(self.finish, (first, second)))
        saved = rows.load_rows(self.file)
        self.assertEqual(set(saved), keys)
        self.assertEqual({row["run"] for row in saved.values()}, {"run-a"})
        report = rows.report(saved.values(), time.time() - rows.DAY, time.time() + rows.DAY)
        hourly = report["checks_by_utc_hour"].values()
        self.assertEqual(sum(hour.get("0", 0) for hour in hourly), 1)
        self.assertEqual(sum(hour.get("1", 0) for hour in hourly), 1)

    def test_recovery_and_pruning(self):
        killed = rows.begin(self.root, "Demo/Killed")
        stopped = rows.begin(self.root, "Demo/Stopped")
        killed.row["pid"] = 1
        stopped.row["pid"] = 2
        killed.flush()
        stopped.flush()
        now = time.time()
        expired = rows.base("f" * 32, "Demo/Expired", None, None)
        expired.update(end=now - rows.RETENTION - 1, status="merged")
        rows.save_rows(self.file, {expired["id"]: expired})
        processes = {1: (None, "gone"), 2: (stopped.row["process"], "T")}
        with patch.object(rows, "process", side_effect=processes.__getitem__):
            rows.maintain(self.state)
        self.finish(stopped)
        saved = rows.load_rows(self.file)
        self.assertEqual(set(saved), {killed.row["id"], stopped.row["id"]})
        self.assertEqual({row["cause"] for row in saved.values()}, {"process-gone", "stopped"})
        for row in saved.values():
            self.assertEqual((row["status"], row["recovered"], row["end_sample"]), ("interrupted", True, None))

    def test_origin_keeps_public_units_and_collapses_private_verdicts_to_areas(self):
        landing = rows.begin(self.root, "Demo/Shapes")
        key = landing.finish({"status": "check-failed"}, self.root)
        secret = Redactor().safe("Demo/Shapes/fictionalprivatecase")
        judge = self.root / "judge.out"
        judge.write_text(f"FAIL: Demo/Shapes/{secret}\n")
        signature = [("tools/conform --changed Demo", secret), ("tools/test", "PublicCase")]
        verdict = {"main": [signature[0]], "item": [signature[1]]}
        with patch.object(rows, "area_map", return_value=Redactor()):
            rows.record_origin(self.state, key, self.root, judge, signature, verdict)
        result = rows.load_rows(self.file)[key]["failures"]
        self.assertEqual(result, [
            {"command": None, "unit": "Demo/Shapes", "holdout": True, "verdict": "main"},
            {"command": "tools/test", "unit": "PublicCase", "holdout": False, "verdict": "item"},
        ])
        self.assertNotIn(secret, self.file.read_text())

    def test_backfill_is_once_and_only_uses_known_fields(self):
        archive = self.state / "history" / "Demo_Shapes.saved"
        archive.mkdir(parents=True)
        (archive / "meta.json").write_text(json.dumps({"id": "Demo/Shapes", "run_id": "archived"}))
        now = time.time()
        start, end = (datetime.fromtimestamp(value, timezone.utc).isoformat() for value in (now - 2, now + 2))
        log = archive / "log"
        log.write_text(f"{start} shell start [.] harness/land Demo/Shapes\n"
                       f"{end} shell end 4s exit 0 [.] harness/land Demo/Shapes\n")
        (archive / "Demo_Shapes-3.out").write_text(json.dumps({
            "item": "Demo/Shapes", "status": "merged", "phases": {"total_s": 1}, "check_wait_s": 0.5,
        }))
        with patch.object(rows, "area_map", return_value=Redactor()):
            rows.backfill(self.root, self.state)
            log.unlink()
            rows.backfill(self.root, self.state)
        row, = rows.load_rows(self.file).values()
        self.assertEqual((row["run"], row["status"], row["backfilled"]), ("archived", "merged", True))
        self.assertEqual(row["phases"], {"total_s": 1})
        self.assertEqual(row["waits"], {"check_wait_s": 0.5})
        self.assertIsNone(row["start_sample"])
        self.assertIsNone(row["checks"][0]["end"])

    def test_recovery_keeps_a_result_checkpointed_before_failed_publication(self):
        landing = rows.begin(self.root, "Demo/Shapes")
        with patch.object(rows, "save_rows", side_effect=OSError):
            self.assertEqual(self.finish(landing), landing.row["id"])
        rows.maintain(self.state)
        saved = rows.load_rows(self.file)[landing.row["id"]]
        self.assertEqual((saved["status"], saved["cause"], saved["recovered"]), ("merged", "merged", True))
        self.assertEqual(list((self.state / "landings-pending").iterdir()), [])

    def test_a_leftover_temporary_file_and_a_bad_entry_leave_other_rows_usable(self):
        landing = rows.begin(self.root, "Demo/Shapes")
        pending = self.state / "landings-pending"
        (pending / "tmp12345678").write_text('{"partial":')
        (pending / ".tmp-interrupted").write_text("")
        (pending / ("a" * 32 + ".json")).write_text('{"partial":')
        with patch("sys.stderr", new_callable=io.StringIO) as diagnostics:
            with landing.checking("check") as check:
                pass
            key = self.finish(landing)
        self.assertIn("skipped invalid staging entry", diagnostics.getvalue())
        saved = rows.load_rows(self.file)
        self.assertEqual(set(saved), {key})
        self.assertEqual(check["start_sample"]["other_checks"], 0)
        self.assertEqual(saved[key]["status"], "merged")

    def test_a_held_lock_preserves_check_end_result_and_verdict(self):
        first = rows.begin(self.root, "Demo/First")
        second = rows.begin(self.root, "Demo/Second")
        judge = self.root / "judge.out"
        judge.write_text("")
        signature = [("tools/test", "PublicCase")]
        failures = [{"command": "tools/test", "unit": "PublicCase", "holdout": False, "verdict": None}]
        with (self.state / "landings.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            with patch.object(rows, "LOCK_WAIT_S", 0):  # limit: force immediate contention on the held lock
                with first.checking("check") as check:
                    pass
                with second.checking("check") as peer:
                    self.assertEqual(peer["start_sample"]["other_checks"], 0)
                with patch.object(rows, "report_failures", return_value=failures):
                    failed = first.finish({"status": "check-failed", "output": str(judge),
                                           "check_wait_s": 1.25}, self.root)
                merged = self.finish(second)
                with patch.object(rows, "area_map", return_value=Redactor()):
                    rows.record_origin(self.state, failed, self.root, judge, signature, {"item": signature})
                self.assertFalse(self.file.exists())
                self.assertIsNotNone(check["end"])
        rows.maintain(self.state)
        saved = rows.load_rows(self.file)
        self.assertEqual(set(saved), {failed, merged})
        self.assertEqual(saved[failed]["status"], "check-failed")
        self.assertEqual(saved[failed]["waits"], {"check_wait_s": 1.25})
        self.assertEqual(saved[failed]["checks"][0]["end"], check["end"])
        self.assertEqual(saved[failed]["failures"], [dict(failures[0], verdict="item")])
        self.assertEqual(saved[merged]["status"], "merged")
        self.assertEqual(list((self.state / "landings-verdicts").iterdir()), [])

    def test_unwritable_ledger_does_not_replace_it(self):
        self.state.mkdir()
        self.file.symlink_to(self.root / "missing")
        landing = rows.begin(self.root, "Demo/Shapes")
        self.assertEqual(self.finish(landing), landing.row["id"])
        self.assertTrue(self.file.is_symlink())
        self.assertFalse((self.root / "missing").exists())


if __name__ == "__main__":
    unittest.main()
