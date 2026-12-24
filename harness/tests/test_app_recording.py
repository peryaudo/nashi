# SPDX-License-Identifier: Apache-2.0
"""The app-recording step (harness/app-recordings.md): script, flow and hook."""
import json
import os
import re
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True

from flow_steps import Steps

ROOT = Path(__file__).resolve().parents[2]
ITEM = "UIKit/Demo"
REQUEST = "Tests/app-recordings/UIKit_Demo.json"
BOTH = {"version": 1, "source": "Tests/DemoApp",
        "recordings": [{"kind": "app-scenario", "steps": 1}, {"kind": "app-launch"}]}

# Answers every queued job with the status in $STUB, keeping the job and the printed response.
DAEMON = r'''#!/usr/bin/env python3
import json, os, pathlib
root = pathlib.Path(__file__).resolve().parents[1]
stub = pathlib.Path(os.environ["STUB"])
status = int((stub / "status").read_text())
for path in sorted((root / "oracle/queue").glob("*.json")):
    job = json.loads(path.read_text())
    result = {"result": 1, "id": job["id"], "kind": job["kind"], "ok": status == 0, "exit": status}
    said = stub / "error"
    refusal = said.read_text() if said.exists() else "the app did not build"
    result["lines" if status == 0 else "error"] = ["a \u00e9"] if status == 0 else refusal
    with open(stub / "jobs", "a") as log:
        log.write(json.dumps(job) + "\n")
    temporary = root / "oracle/results" / (job["id"] + ".tmp")
    temporary.write_text(json.dumps(result))
    path.unlink()
    temporary.rename(temporary.with_suffix(".json"))
'''


class Script(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-app-recording-")
        self.addCleanup(scratch.cleanup)
        base = Path(scratch.name).resolve()
        self.root, self.stub = base / "root", base / "stub"
        self.stub.mkdir()
        self.answer(0)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "NASHI_"))}
        self.env.update(STUB=str(self.stub), NASHI_STATE_DIR=str(base / "state"), GIT_CONFIG_GLOBAL=os.devnull,
                        GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
                        GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
        (self.root / "harness").mkdir(parents=True)
        for name in ("app-recording", "flow_common.py", "oracle-request"):
            shutil.copy2(ROOT / "harness" / name, self.root / "harness" / name)
        (self.root / "harness/env.sh").write_text("")
        (self.root / "harness/oracle-daemon").write_text(DAEMON)
        (self.root / "harness/oracle-daemon").chmod(0o755)
        (self.root / ".gitignore").write_text(".worktrees/\noracle/\nharness/state/\n__pycache__/\n")
        self.git(self.root, "init", "-q", "-b", "main")
        self.git(self.root, "add", ".")
        self.git(self.root, "commit", "-qm", "base")
        self.wt = self.root / ".worktrees/UIKit_Demo"
        self.git(self.root, "worktree", "add", "-q", "-b", "item/UIKit_Demo", str(self.wt))
        self.write("Tests/DemoApp/src/main.swift", "// app\n")
        self.write("Tests/DemoApp/scenario.json", "{}\n")
        self.write(REQUEST, json.dumps(BOTH))
        self.commit()

    def git(self, where, *args):
        return subprocess.run(["git", "-C", str(where), *args], env=self.env, check=True,
                              capture_output=True, text=True).stdout

    def write(self, name, text):
        (self.wt / name).parent.mkdir(parents=True, exist_ok=True)
        (self.wt / name).write_text(text)

    def commit(self):
        self.git(self.wt, "add", "-A")
        self.git(self.wt, "commit", "-qm", "app")

    def answer(self, status):
        (self.stub / "status").write_text(str(status))

    def jobs(self):
        path = self.stub / "jobs"
        return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []

    def record(self, code=0):
        done = subprocess.run([str(self.root / "harness/app-recording"), "14", ITEM], cwd=self.wt, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, code, done.stdout + done.stderr)
        return json.loads(done.stdout) if done.stdout else done.stderr

    def test_a_recording_is_committed_as_returned_and_asked_again_only_for_a_changed_source(self):
        paths = ["Tests/DemoApp/recorded-trees.json", "Tests/DemoApp/recorded-launch.json"]
        self.assertEqual(self.record(), {"status": "recorded", "paths": paths})
        tree, launch = self.jobs()
        self.assertEqual((tree["kind"], tree["source_directory"], tree["steps"]),
                         ("app-scenario", "Tests/DemoApp", 1))
        self.assertEqual((launch["kind"], launch["source_dir"]), ("app-launch", "Tests/DemoApp/src"))
        for path, job in zip(paths, (tree, launch)):
            expected = {"result": 1, "id": job["id"], "kind": job["kind"], "ok": True, "exit": 0, "lines": ["a é"]}
            self.assertEqual(self.git(self.wt, "show", "HEAD:" + path),
                             json.dumps(expected, indent=1) + "\n")
            self.assertIn("App-Recording-Input: ", self.git(self.wt, "log", "-1", "--format=%B", "--", path))
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")
        self.assertEqual(self.record(), {"status": "current", "paths": paths})
        self.assertEqual(len(self.jobs()), 2)
        self.write("Tests/DemoApp/src/main.swift", "// changed\n")
        self.commit()
        self.assertEqual(self.record()["status"], "recorded")
        self.assertEqual(len(self.jobs()), 4)

    def test_a_branch_that_changes_the_daemon_has_its_scenario_answered_by_it(self):
        daemon = self.wt / "harness/oracle-daemon"
        daemon.write_text("""#!/usr/bin/env python3
import json, sys
job = json.load(sys.stdin)
print(json.dumps({"result": 1, "id": job["id"], "kind": job["kind"], "ok": True, "exit": 0, "by": "checkout"}))
""")
        self.commit()
        self.assertEqual(self.record()["status"], "recorded")
        self.assertIn('"by": "checkout"', self.git(self.wt, "show", "HEAD:Tests/DemoApp/recorded-trees.json"))
        self.assertEqual([job["kind"] for job in self.jobs()], ["app-launch"])

    def test_a_launch_without_src_is_recorded_beside_the_source(self):
        self.write("Tests/LaunchApp/main.swift", "// app\n")
        self.write(REQUEST, json.dumps({"version": 1, "source": "Tests/LaunchApp",
                                        "recordings": [{"kind": "app-launch"}]}))
        self.commit()
        self.assertEqual(self.record()["paths"], ["Tests/LaunchApp.recorded-launch.json"])
        self.assertEqual(self.jobs()[0]["source_dir"], "Tests/LaunchApp")
        self.assertEqual(self.record()["status"], "current")

    def test_a_refusal_carries_the_daemon_error_and_the_third_is_final(self):
        self.answer(4)
        head = self.git(self.wt, "rev-parse", "HEAD")
        for final in (False, False, True):
            report = self.record(1)
            self.assertEqual((report["status"], report["final"]), ("refused", final))
            self.assertIn("the app did not build", report["error"])
        self.assertEqual(len(self.jobs()), 3)
        self.assertEqual(self.git(self.wt, "rev-parse", "HEAD"), head)
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")

    def test_a_long_error_keeps_its_cause_its_beginning_and_its_end(self):
        self.answer(4)
        filler = "".join(f"  <private> frame=[{number}]\n" for number in range(3000))
        cause = "Tests.swift:139: error: launch: Step wait expired before an accepted snapshot"
        error = f"App state: launch\n{filler}{cause}\n{filler}** TEST FAILED **"
        (self.stub / "error").write_text(error)
        said = self.record(1)["error"]
        self.assertLessEqual(len(said), 24000)
        self.assertIn(cause, said)
        self.assertIn("App state: launch", said)
        self.assertIn("frame=[400]", said)
        self.assertTrue(said.endswith("** TEST FAILED **"))
        short = "App state: launch\n" + "x" * 9000 + "\n** TEST FAILED **"
        (self.stub / "error").write_text(short)
        self.assertTrue(self.record(1)["error"].endswith(short))

    def test_a_report_begins_with_the_failed_step_and_leaves_out_errors_of_null(self):
        self.answer(4)
        head = 'Failed step: allow\nLabels of the last tree the app showed:\n  "Not answered"\n\n'
        noise = "".join(f"2026 app[1] query {number} finished, error: (null)\n" for number in range(600))
        cause = "Tests.swift:251: error: allow: The permission alert is still there"
        both = "note error: (null), then error: a real one"
        for filler in ("", "x" * 90 + "\n"):
            with self.subTest(long=bool(filler)):
                (self.stub / "error").write_text(
                    f"{head}App state: allow\n{noise}{filler * 400}{cause}\n{both}\n{noise}** TEST FAILED **")
                said = self.record(1)["error"]
                self.assertTrue(said.startswith(
                    head + "the oracle daemon refused the app-scenario request (exit 4): App state: allow\n")
                    if not filler else said.startswith(head), said[:400])
                self.assertIn(cause, said)
                self.assertIn(both, said)
                self.assertEqual({line for line in said.splitlines() if "error: (null)" in line}, {both})
                self.assertNotIn("query", said)
                self.assertLessEqual(len(said), 24000)
                self.assertTrue(said.endswith("** TEST FAILED **"))

    def test_an_environment_mismatch_is_a_harness_failure(self):
        self.answer(3)
        self.assertIn("gave no usable answer (exit 3)", self.record(1))

    def test_an_unusable_request_is_refused_without_asking(self):
        for name, request in (("JSON", "{"), ("outside Tests", dict(BOTH, source="apps/demo")),
                              ("unknown field", dict(BOTH, extra=1)),
                              ("steps", dict(BOTH, recordings=[{"kind": "app-scenario", "steps": True}])),
                              ("twice", dict(BOTH, recordings=[{"kind": "app-launch"}] * 2))):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.write(REQUEST, request if isinstance(request, str) else json.dumps(request))
                self.commit()
                self.assertEqual(self.record(1)["status"], "refused")
        for name, spoil in (("uncommitted source", lambda: self.write("Tests/DemoApp/new.swift", "")),
                            ("symlink request", lambda: ((self.wt / REQUEST).unlink(),
                                                         (self.wt / REQUEST).symlink_to("/dev/null")))):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.write(REQUEST, json.dumps(BOTH))
                self.git(self.wt, "add", "-A")
                self.git(self.wt, "commit", "-qm", name, "--allow-empty")
                spoil()
                self.assertEqual(self.record(1)["status"], "refused")
        self.assertEqual(self.jobs(), [])


class FlowSteps(Steps):
    def __init__(self, reports):
        super().__init__(ROOT / "harness/flows/fix.py")
        self.reports = iter(reports)

    def app_recording_requested(self, directory, slug):
        return True

    def command(self, directory, command):
        if command.startswith("../../harness/app-recording "):
            report = next(self.reports)
            line = json.dumps(report)
            return dict(exit=1 if report["status"] == "refused" else 0, json=line, output=line, tail=line)
        if command == "../../harness/carrier-areas":
            line = json.dumps(dict(sources=False, listed=[]))
            return dict(exit=0, json=line, output=line, tail=line)
        return super().command(directory, command)

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            return {"summary": "s", "probeFindings": []}
        return super().answer(role, prompt)


class Flow(unittest.TestCase):
    def run_flow(self, *reports):
        run = FlowSteps(reports).run(dict(id=ITEM, kind="fix", milestone=14, goal="Demo"))
        tasks = [e["prompt"] for e in run["events"] if e["type"] == "nashi-implementer"]
        return run, tasks

    def test_a_refusal_and_then_the_recorded_paths_reach_the_implementer(self):
        run, tasks = self.run_flow(
            {"status": "refused", "error": "the app did not build", "final": False},
            {"status": "recorded", "paths": ["Tests/DemoApp/recorded-trees.json"]},
            {"status": "current", "paths": ["Tests/DemoApp/recorded-trees.json"]})
        self.assertEqual(run["result"]["status"], "landed")
        self.assertEqual(len(tasks), 3)
        self.assertIn("Tests/app-recordings/UIKit_Demo.json as harness/app-recordings.md", tasks[0])
        self.assertIn("the app did not build", tasks[1])
        self.assertIn("Tests/DemoApp/recorded-trees.json\nRead them", tasks[2])
        kinds = [e["type"] for e in run["events"]]
        self.assertLess(max(i for i, k in enumerate(kinds) if k == "nashi-implementer"),
                        kinds.index("nashi-reviewer"))

    def test_a_third_refusal_and_an_unreachable_oracle_end_the_run(self):
        for report, status, reason in (
                ({"status": "refused", "error": "still broken", "final": True}, "stuck", "still broken"),
                ({"status": "waiting", "paths": []}, "waiting-for-oracle", "waiting for the oracle"),
                ({"status": "nonsense"}, "stuck", "no valid result")):
            with self.subTest(report):
                run, tasks = self.run_flow(report)
                self.assertEqual(run["result"]["status"], status)
                self.assertIn(reason, run["result"]["reason"])
                self.assertEqual(len(tasks), 1)


class Driver(unittest.TestCase):
    def test_the_step_is_wanted_only_with_a_request_file_of_the_item(self):
        flow = runpy.run_path(str(ROOT / "harness/run-flow"))
        with tempfile.TemporaryDirectory() as scratch:
            driver = flow["Driver"]("fix", ITEM)
            flow["Driver"].app_recording_requested.__globals__["ROOT"] = Path(scratch)
            self.assertFalse(driver.app_recording_requested("wt", "UIKit_Demo"))
            (Path(scratch) / "wt/Tests/app-recordings").mkdir(parents=True)
            (Path(scratch) / "wt" / REQUEST).symlink_to("absent")
            self.assertTrue(driver.app_recording_requested("wt", "UIKit_Demo"))
            self.assertFalse(driver.app_recording_requested("wt", "UIKit_Other"))


class Guard(unittest.TestCase):
    def test_the_hook_refuses_a_worker_edit_of_a_recording(self):
        worktree = ROOT / ".worktrees/UIKit_Demo"
        path = "Tests/DemoApp/recorded-trees.json"
        for tool, tool_input in (("Write", {"file_path": path, "content": "{}"}),
                                 ("Bash", {"command": "echo {} > " + path})):
            event = dict(tool_name=tool, tool_input=tool_input, cwd=str(worktree), hook_event_name="PreToolUse",
                         agent_type="nashi-implementer")
            with tempfile.TemporaryDirectory() as state:
                done = subprocess.run([sys.executable, str(ROOT / ".claude/hooks/pretool.py")], input=json.dumps(event),
                                      capture_output=True, text=True, timeout=HANG_LIMIT,
                                      env=dict(os.environ, CLAUDE_PROJECT_DIR=str(ROOT), NASHI_ROLE="implementer",
                                               NASHI_STATE_DIR=state))
            self.assertEqual(done.returncode, 2, done.stderr)
            self.assertIn("only the flow writes", done.stderr)

    def test_the_flow_and_the_hook_guard_the_same_paths(self):
        protected = runpy.run_path(str(ROOT / "harness/run-flow"))["PROTECTED"]
        recording = runpy.run_path(str(ROOT / ".claude/hooks/pretool.py"))["RECORDING_PATH"]
        for path, held in (("Tests/A/recorded-trees.json", True), ("Tests/A/recorded-launch.json", True),
                           ("Tests/A.recorded-launch.json", True), ("Tests/app-recordings/A.json", False),
                           ("Tests/A/scenario.json", False), ("apps/a/recorded-trees.json", False)):
            with self.subTest(path):
                self.assertEqual(bool(protected.match(path)), held)
                self.assertEqual(bool(recording.search(path)), held)


if __name__ == "__main__":
    unittest.main()
