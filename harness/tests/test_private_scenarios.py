#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scenarios of a private app: carried, replayed and recorded (harness/app-recordings.md), on an
app of the test's own."""
import io
import json
import os
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

sys.dont_write_bytecode = True
sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

import test_oracle_app_scenario as scenarios
from flow_steps import Steps

ROOT = Path(__file__).resolve().parents[2]
ITEM = "Own/Reader"


def git_environment(**more):
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "NASHI_"))}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
               GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid", **more)
    return env


class Scratch(unittest.TestCase):
    """A root checkout with the harness files of this one, and items' worktrees."""

    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="nashi-private-scenarios-")
        self.addCleanup(temporary.cleanup)
        self.base = Path(temporary.name).resolve()
        self.root = self.base / "root"
        self.env = git_environment(NASHI_STATE_DIR=str(self.base / "state"))

    def put(self, where, name, text):
        (where / name).parent.mkdir(parents=True, exist_ok=True)
        (where / name).write_text(text)

    def git(self, where, *args):
        return subprocess.run(["git", "-C", str(where), *args], env=self.env, check=True,
                              capture_output=True, text=True, timeout=HANG_LIMIT).stdout

    def repository(self, files, backlog):
        (self.root / "harness").mkdir(parents=True)
        for name in files:
            shutil.copy2(ROOT / "harness" / name, self.root / "harness" / name)
        self.put(self.root, ".gitignore", ".worktrees/\noracle/\nharness/state/\napps/*/private/\n__pycache__/\n")
        self.put(self.root, "BACKLOG.md", backlog)
        self.put(self.root, "apps/PINS.json", json.dumps(
            {"schema": 1, "apps": [{"index": 1, "name": "own", "private": True}]}))
        self.git(self.root, "init", "-q", "-b", "main")
        self.git(self.root, "add", ".")
        self.git(self.root, "commit", "-qm", "base")


class Carried(Scratch):
    BACKLOG = ("- [ ] app Own/Reader -- `tools/app-scenario own --scenario reader` exits 0, with `private/live/`.\n"
               "- [ ] app Own/Settings after=Own/Reader -- `for s in settings start; do tools/app-scenario own "
               "--scenario $s; done` exits 0.\n")
    PRIVATE = "apps/own/private/"
    HELD = {"scenarios/reader/scenario.json": "reader", "scenarios/reader/fixtures/old": "old",
            "scenarios/settings/scenario.json": "settings", "scenarios/start/scenario.json": "start",
            "live/check.py": "live", "other/kept": "other", "scenario.json": "launch"}

    def setUp(self):
        super().setUp()
        self.repository(("item", "private-scenarios"), self.BACKLOG)
        for name, text in self.HELD.items():
            self.put(self.root, self.PRIVATE + name, text)

    def item(self, verb, item, code=0):
        done = subprocess.run([str(self.root / "harness/item"), verb, item], cwd=self.root, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, code, done.stderr)
        return done

    def held(self):
        top = self.root / self.PRIVATE
        return {str(p.relative_to(top)): p.read_text() for p in top.rglob("*") if p.is_file()}

    def test_two_items_bring_back_only_what_they_changed_of_what_their_goals_name(self):
        self.item("start", ITEM)
        self.item("start", "Own/Settings")
        reader = self.root / ".worktrees/Own_Reader" / self.PRIVATE
        settings = self.root / ".worktrees/Own_Settings" / self.PRIVATE
        self.assertEqual((reader / "scenarios/reader/scenario.json").read_text(), "reader")
        self.assertEqual((reader / "other/kept").read_text(), "other")
        for worktree, mine in ((reader, "R"), (settings, "S")):
            for name in ("scenarios/reader/scenario.json", "scenarios/settings/scenario.json", "live/check.py",
                         "other/kept", "scenario.json"):
                self.put(worktree, name, mine)
        (reader / "scenarios/reader/fixtures/old").unlink()
        self.put(reader, "scenarios/reader/fixtures/new", "new")
        self.put(settings, "scenarios/start/recorded-trees.json", "trees")
        self.item("park", ITEM)
        self.item("abandon", "Own/Settings")
        self.assertEqual(self.held(), {
            "scenarios/reader/scenario.json": "R", "scenarios/reader/fixtures/new": "new",
            "scenarios/settings/scenario.json": "S", "scenarios/start/scenario.json": "start",
            "scenarios/start/recorded-trees.json": "trees", "live/check.py": "R", "other/kept": "other",
            "scenario.json": "launch"})
        self.assertFalse((self.root / ".worktrees/Own_Reader").exists())
        self.assertEqual(self.git(self.root, "status", "--porcelain"), "")
        # A parked item's next worktree starts from what the root holds now.
        self.item("start", ITEM)
        self.assertEqual((reader / "scenarios/reader/scenario.json").read_text(), "R")

    def test_park_and_abandon_take_the_slug_that_the_dispatcher_passes(self):
        for verb in ("park", "abandon"):
            with self.subTest(verb):
                self.item("start", ITEM)
                worktree = self.root / ".worktrees/Own_Reader"
                self.put(worktree, self.PRIVATE + "scenarios/reader/scenario.json", verb)
                self.item(verb, "Own_Reader")
                self.assertFalse(worktree.exists())
                self.assertEqual(self.held()["scenarios/reader/scenario.json"], verb)

    def test_a_first_scenario_reaches_a_root_without_a_private_directory(self):
        shutil.rmtree(self.root / "apps/own")
        self.item("start", ITEM)
        self.put(self.root / ".worktrees/Own_Reader", self.PRIVATE + "scenarios/reader/scenario.json", "first")
        self.item("park", ITEM)
        self.assertEqual(self.held(), {"scenarios/reader/scenario.json": "first"})

    def test_a_removed_scenario_directory_stays_in_the_root(self):
        self.item("start", ITEM)
        shutil.rmtree(self.root / ".worktrees/Own_Reader" / self.PRIVATE / "scenarios")
        self.item("park", ITEM)
        self.assertEqual(self.held(), self.HELD)

    def test_a_link_stops_the_start_and_the_removal(self):
        link = self.root / self.PRIVATE / "scenarios/reader/linked"
        link.symlink_to(self.root / "BACKLOG.md")
        done = self.item("start", ITEM, 1)
        self.assertIn("neither a file nor a directory", done.stderr)
        self.assertNotIn("linked", done.stderr)
        self.assertFalse((self.root / ".worktrees/Own_Reader").exists())
        link.unlink()
        self.item("start", ITEM)
        worktree = self.root / ".worktrees/Own_Reader"
        (worktree / self.PRIVATE / "scenarios/reader/scenario.json").unlink()
        (worktree / self.PRIVATE / "scenarios/reader/scenario.json").symlink_to("/dev/null")
        self.item("park", ITEM, 1)
        self.assertTrue(worktree.is_dir())
        self.assertEqual(self.held(), self.HELD)


def private_scenario_app(root, name="reader"):
    """The app "own" below `root` with its one-step recording as the scenario `name`."""
    app, report = scenarios.private_app_of(root)
    target = app / "private/scenarios" / name
    target.mkdir(parents=True)
    for part in ("scenario.json", "fixtures", "recorded-trees.json"):
        (app / "private" / part).rename(target / part)
    return app, target, report


class Replayed(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)

    def replay(self, *argv, build="exit 0", tree=None):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        (self.root / "actual.json").write_text(json.dumps(tree))
        nashi = self.root / "nashi"
        nashi.write_text(f"""#!/bin/sh
if [ $1 = build ]; then {build}; fi
if [ $1 = tree ]; then cat '{self.root / "actual.json"}'; fi
if [ $1 = run ]; then
  echo "$@" > '{self.root / "ran"}'
  id={'a' * 32}; mkdir -p .nashi/sessions/$id
  echo "Own: Bedtime Waltz" > .nashi/sessions/$id/output.log
  sleep {HANG_LIMIT} >/dev/null 2>&1 & echo $! > .nashi/sessions/$id/pid
  echo "{{\\"session\\": \\"$id\\"}}"
fi
""")
        nashi.chmod(0o755)
        replay = runner["replay"]
        with patch.dict(runner["main"].__globals__, {
                "APPS_ROOT": self.root,
                "replay": lambda *args, **kwargs: replay(*args, nashi=nashi, **kwargs)}), \
                patch.object(sys, "argv", ["app-scenario", *argv]), \
                redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()) as error:
            status = runner["main"]()
        return status, out.getvalue(), error.getvalue()

    def test_the_named_scenario_is_replayed_and_logs_beside_it(self):
        app, directory, report = private_scenario_app(self.root)
        tree = report["steps"][0]["tree"]
        status, out, error = self.replay("own", "--scenario", "reader", tree=tree)
        self.assertEqual((status, out), (0, "step 0: PASS\n"), error)
        self.assertIn(str(directory / "fixtures"), (self.root / "ran").read_text())
        status, out, error = self.replay("own", "--scenario", "reader", build="exit 3", tree=tree)
        self.assertEqual(error, "app-scenario: failed (ValueError); see apps/own/private/scenarios/reader/replay.log\n")
        self.assertTrue((directory / "replay.log").is_file())
        self.assertFalse((app / "private/replay.log").exists())
        # Without --scenario the app's own scenario is read, and there is none here.
        status, out, error = self.replay("own", tree=tree)
        self.assertEqual((status, out), (1, ""))

    def test_a_recording_older_than_its_scenario_is_refused(self):
        _, directory, report = private_scenario_app(self.root)
        (directory / "scenario.json").write_bytes((directory / "scenario.json").read_bytes() + b"\n")
        status, _, _ = self.replay("own", "--scenario", "reader", tree=report["steps"][0]["tree"])
        self.assertEqual(status, 1)
        self.assertIn("invalid or stale", (directory / "replay.log").read_text())

    def test_a_name_that_is_no_name_and_an_app_that_is_not_private_are_refused(self):
        scenarios.private_app_of(self.root, marked=False)
        for argv in (("own", "--scenario", "reader"), ("own", "--scenario", "..")):
            with self.subTest(argv):
                status, _, error = self.replay(*argv)
                self.assertEqual(status, 1)
                self.assertIn("scenario", error)


class Oracle(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.daemon = scenarios.load("scenario_daemon", ROOT / "harness/oracle-daemon")

    def test_the_request_names_the_scenario_of_an_app_only(self):
        request = scenarios.load("scenario_request", ROOT / "harness/oracle-request")
        args = request.arguments(["--kind", "app-scenario", "--app", "own", "--scenario", "reader"])
        self.assertEqual(request.app_job_fields(args, "w"), {"worktree": "w", "app": "own", "scenario": "reader"})
        for argv in (["--kind", "app-scenario", "--source-directory", "Tests/A", "--scenario", "reader"],
                     ["--kind", "app-scenario", "--app", "own", "--scenario", "../x"],
                     ["--kind", "app-scenario", "--app", "own", "--fixture", "--scenario", "reader"],
                     ["--kind", "ping", "--scenario", "reader"]):
            with self.subTest(argv), redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                request.arguments(argv)

    def job(self, outputs, **more):
        synced_paths = []

        def snapshot(run, worktree, archive_path, synced):
            synced_paths.extend(synced[-3:])
            with scenarios.tarfile.open(archive_path, "w") as archive:
                archive.add(self.root / synced[-2], arcname=synced[-2])
            return {synced[-2]: scenarios.app_scenario.run.sha256((self.root / synced[-2]).read_bytes()),
                    "oracle/ORACLE_ENV.json": "env"}

        job = dict({"id": "test", "kind": "app-scenario", "probes": [], "app": "own", "scenario": "reader"}, **more)
        with patch.object(self.daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(self.daemon, "snapshot", side_effect=snapshot), patch.object(self.daemon, "reached"), \
                patch.object(self.daemon, "remote_raw", side_effect=[(0, b"", ""), (0, b"", ""), outputs]) as remote:
            result = self.daemon.job_app_scenario(job)
        return result, synced_paths, remote

    def test_the_daemon_reads_and_writes_the_scenario_directory(self):
        app, directory, report = private_scenario_app(self.root)
        (app / "src/App.swift").write_text("")
        report["oracle_env_sha256"] = "env"
        (directory / "recorded-trees.json").unlink()
        result, synced, remote = self.job((0, json.dumps(report).encode(), ""))
        below = "apps/own/private/scenarios/reader/"
        self.assertEqual(synced, ["apps/own/src", below + "scenario.json", below + "fixtures"])
        self.assertTrue(remote.call_args.args[0].endswith("--private --scenario reader"))
        self.assertEqual((result["ok"], result["private_recording"]), (True, below + "recorded-trees.json"), result)
        self.assertTrue((directory / "recorded-trees.json").is_file())
        self.assertFalse((app / "private/recorded-trees.json").exists())
        failure = {"result": 1, "exit": 3, "ok": False, "error": "crash after Sunrise Lullaby"}
        result, _, _ = self.job((3, json.dumps(failure).encode(), ""))
        self.assertEqual(result["error"], "the scenario of a private app failed; why is in "
                         + below + "oracle-error.txt")
        self.assertIn("Sunrise Lullaby", (directory / "oracle-error.txt").read_text())

    def test_a_scenario_that_is_not_there_records_nothing(self):
        app, directory, _ = private_scenario_app(self.root)
        (app / "src/App.swift").write_text("")
        for more, status in (({"scenario": "absent"}, 4), ({"scenario": "../x"}, 2),
                             ({"source_directory": "Tests/A"}, 2)):
            with self.subTest(more):
                result, _, remote = self.job((0, b"", ""), **more)
                self.assertEqual((result["ok"], result["exit"]), (False, status), result)
                remote.assert_not_called()
        (directory / "scenario.json").unlink()
        with patch.object(self.daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(self.daemon, "remote_raw") as remote:
            result = self.daemon.job_app_scenario(
                {"id": "test", "probes": [], "app": "own", "scenario": "reader"})
        self.assertFalse(result["ok"])
        self.assertFalse((directory / "scenario.json").exists())
        remote.assert_not_called()

    def test_the_mac_reads_the_scenario_it_is_told(self):
        app_scenario = scenarios.app_scenario
        app, directory, _ = private_scenario_app(self.root)
        with patch.object(app_scenario.run, "empty_directory"), \
                patch.object(app_scenario, "manifest", side_effect=OSError("stop")) as manifest, \
                self.assertRaisesRegex(OSError, "stop"):
            app_scenario.execute(self.root, self.root / "work", "own", {}, private=True, scenario="reader")
        self.assertEqual(manifest.call_args.args[0], directory)
        with patch.object(app_scenario, "execute", side_effect=app_scenario.run.Stop(3, "stop")) as execute, \
                patch.object(app_scenario.run, "load_pin", return_value=({}, "env")), \
                patch.object(app_scenario.run, "environment_differences", return_value=[]), \
                redirect_stdout(io.StringIO()):
            app_scenario.main(["--root", str(self.root), "--work", str(self.root / "work"), "--app", "own",
                               "--private", "--scenario", "reader"])
        self.assertEqual(execute.call_args.kwargs["scenario"], "reader")


# Answers a private scenario's job as harness/oracle-daemon does, with the status in $STUB.
DAEMON = r'''#!/usr/bin/env python3
import json, os, pathlib
root = pathlib.Path(__file__).resolve().parents[1]
stub = pathlib.Path(os.environ["STUB"])
status = int((stub / "status").read_text())
for path in sorted((root / "oracle/queue").glob("*.json")):
    job = json.loads(path.read_text())
    where = "apps/%s/private/scenarios/%s/" % (job["app"], job["scenario"])
    if (stub / "old").exists():
        where = "apps/%s/private/" % job["app"]
    result = {"result": 1, "id": job["id"], "kind": job["kind"], "ok": status == 0, "exit": status}
    if status == 0:
        (pathlib.Path(job["worktree"]) / (where + "recorded-trees.json")).write_text(job["id"] + " Sunrise Lullaby")
        result.update(private_recording=where + "recorded-trees.json", steps=2, unmatched_requests=0)
    else:
        result["error"] = "the scenario of a private app failed; why is in " + where + "oracle-error.txt"
    with open(stub / "jobs", "a") as log:
        log.write(json.dumps(job) + "\n")
    temporary = root / "oracle/results" / (job["id"] + ".tmp")
    temporary.write_text(json.dumps(result))
    path.unlink()
    temporary.rename(temporary.with_suffix(".json"))
'''


class Recorded(Scratch):
    BELOW = "apps/own/private/scenarios/reader/"

    def setUp(self):
        super().setUp()
        self.stub = self.base / "stub"
        self.stub.mkdir()
        self.answer(0)
        self.env["STUB"] = str(self.stub)
        self.repository(("item", "private-scenarios", "app-recording", "flow_common.py", "oracle-request",
                         "recording_pixels.py", "scenario_assets.py"),
                        "- [ ] app Own/Reader -- `tools/app-scenario own --scenario reader` exits 0.\n")
        (self.root / "tools").mkdir(exist_ok=True)
        shutil.copy2(ROOT / "tools/next-work", self.root / "tools/next-work")
        self.put(self.root, "harness/env.sh", "")
        self.put(self.root, "harness/oracle-daemon", DAEMON)
        (self.root / "harness/oracle-daemon").chmod(0o755)
        self.git(self.root, "add", ".")
        self.git(self.root, "commit", "-qm", "daemon")
        subprocess.run([str(self.root / "harness/item"), "start", ITEM], cwd=self.root, env=self.env, check=True,
                       capture_output=True, timeout=HANG_LIMIT)
        self.wt = self.root / ".worktrees/Own_Reader"
        self.put(self.wt, self.BELOW + "scenario.json", "{}")
        self.put(self.wt, self.BELOW + "fixtures/answer", "1")

    def answer(self, status):
        (self.stub / "status").write_text(str(status))

    def jobs(self):
        path = self.stub / "jobs"
        return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []

    def record(self, code=0):
        done = subprocess.run([str(self.root / "harness/app-recording"), "14", ITEM], cwd=self.wt, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, code, done.stdout + done.stderr)
        self.assertNotIn("Sunrise", done.stdout + done.stderr)
        return json.loads(done.stdout) if done.stdout else done.stderr

    def test_a_scenario_is_recorded_again_only_when_it_its_fixtures_or_its_recording_changed(self):
        path = self.BELOW + "recorded-trees.json"
        self.assertEqual(self.record(), {"status": "recorded", "paths": [path],
                                         "answers": [{"path": path, "steps": 2, "unmatched_requests": 0}]})
        job = self.jobs()[0]
        self.assertEqual((job["app"], job["scenario"], job["worktree"]), ("own", "reader", str(self.wt)))
        self.assertEqual(self.record(), {"status": "current", "paths": [path]})
        for count, name in enumerate(("fixtures/answer", "scenario.json", "recorded-trees.json"), 2):
            with self.subTest(name):
                self.put(self.wt, self.BELOW + name, "[2]")
                self.assertEqual(self.record()["status"], "recorded")
                self.assertEqual(len(self.jobs()), count)
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")

    def test_refusals_hand_on_the_diagnostic_path_and_the_third_is_final(self):
        self.answer(4)
        for count, final in ((1, False), (2, False), (3, True)):
            report = self.record(1)
            self.assertEqual((report["status"], report["final"]), ("refused", final), count)
            self.assertIn("why is in " + self.BELOW + "oracle-error.txt", report["error"])
        # harness/oracle-request says with 6 that the oracle did not answer.
        (self.wt / "harness/oracle-request").write_text("#!/bin/sh\nexit 6\n")
        self.assertEqual(self.record()["status"], "waiting")

    def test_a_daemon_that_records_elsewhere_is_a_failure(self):
        (self.stub / "old").touch()
        self.assertIn("did not record " + self.BELOW.rstrip("/"), self.record(1))

    def test_an_item_without_a_scenario_yet_asks_nothing(self):
        (self.wt / self.BELOW / "scenario.json").unlink()
        self.assertEqual(self.record(), {"status": "none"})
        self.assertEqual(self.jobs(), [])


GOAL = "`tools/app-scenario own --scenario reader` exits 0."
RECORDING = "apps/own/private/scenarios/reader/recorded-trees.json"


class FlowSteps(Steps):
    """An app item whose command fails at first and passes after the recording."""

    def __init__(self, reports, exits, changes=False, statuses=()):
        super().__init__(ROOT / "harness/flows/fix.py")
        self.reports, self.exits, self.changes = iter(reports), iter(exits), changes
        self.statuses = iter(statuses)

    def start_git(self, directory, *args):
        assert args == ("status", "--porcelain", "--untracked-files=all"), args
        self.events.append(dict(type="status"))
        return SimpleNamespace(stdout=next(self.statuses, ""))

    def private_scenarios_named(self, slug):
        return True

    def branch_changes(self, directory, paths):
        return self.changes and not paths

    def command(self, directory, command):
        if command.startswith("../../harness/app-recording "):
            line = json.dumps(next(self.reports))
            return dict(exit=0, json=line, output=line, tail=line)
        if command.startswith("tools/app-scenario "):
            code = next(self.exits)
            return dict(exit=code, json="", output="", tail=f"exit {code}")
        if command == "../../harness/carrier-areas":
            line = json.dumps(dict(sources=False, listed=[]))
            return dict(exit=0, json=line, output=line, tail=line)
        return super().command(directory, command)

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            return {"summary": "s", "probeFindings": []}
        return super().answer(role, prompt)


class Flow(unittest.TestCase):
    def run_flow(self, steps):
        run = steps.run(dict(id=ITEM, kind="app", milestone=14, goal=GOAL))
        tasks = [e["prompt"] for e in run["events"] if e["type"] == "nashi-implementer"]
        commands = [e["command"] for e in run["events"] if e["type"] == "nashi-runner"]
        return run["result"], tasks, commands

    def test_a_command_that_passes_after_the_recording_lands_with_nothing_to_commit(self):
        result, tasks, commands = self.run_flow(FlowSteps(
            [{"status": "recorded", "paths": [RECORDING], "answers": [{"path": RECORDING, "steps": 2}]},
             {"status": "current", "paths": [RECORDING]}], [1, 0]))
        self.assertEqual((result["status"], result["forPlanner"]["exit"]), ("landed", 0))
        self.assertEqual(len(tasks), 2)
        self.assertIn("apps/<app>/private/scenarios/<name>/scenario.json", tasks[0])
        self.assertIn(RECORDING, tasks[1])
        self.assertIn('"steps":2', tasks[1])
        self.assertIn(f"harness/item abandon {ITEM}", commands)
        self.assertFalse([c for c in commands if c.startswith("harness/land ")])

    def test_uncommitted_changes_go_back_to_the_implementer_before_the_item_ends(self):
        current = {"status": "current", "paths": [RECORDING]}
        steps = FlowSteps([current, current], [1, 0], statuses=[" M Sources/UIKit/A.swift\n"])
        result, tasks, commands = self.run_flow(steps)
        self.assertEqual(result["status"], "landed")
        self.assertEqual(len(tasks), 2)
        self.assertIn("uncommitted changes", tasks[1])
        self.assertIn(" M Sources/UIKit/A.swift", tasks[1])
        # The command and the removal come only once the worktree is clean.
        self.assertEqual(commands.count("tools/app-scenario own --scenario reader"), 2)
        self.assertEqual(commands.count(f"harness/item abandon {ITEM}"), 1)

    def test_changes_that_stay_uncommitted_end_the_item_stuck_with_its_worktree(self):
        current = {"status": "current", "paths": [RECORDING]}
        steps = FlowSteps([current] * 3, [1], statuses=["?? new.swift\n"] * 3)
        result, _, commands = self.run_flow(steps)
        self.assertEqual(result["status"], "stuck")
        self.assertIn("new.swift", result["reason"])
        self.assertNotIn(f"harness/item abandon {ITEM}", commands)

    def test_an_item_with_a_commit_or_a_failing_command_goes_on_to_review(self):
        current = {"status": "current", "paths": [RECORDING]}
        for name, steps in (("commit", FlowSteps([current], [1], changes=True)),
                            ("failing", FlowSteps([current], [1, 1]))):
            with self.subTest(name):
                _, _, commands = self.run_flow(steps)
                self.assertNotIn(f"harness/item abandon {ITEM}", commands)
                self.assertTrue([c for c in commands if c.startswith("harness/land ")])


class Driver(unittest.TestCase):
    def test_the_step_is_wanted_for_an_item_whose_goal_named_scenarios(self):
        flow = runpy.run_path(str(ROOT / "harness/run-flow"))
        with tempfile.TemporaryDirectory() as state, patch.dict(os.environ, NASHI_STATE_DIR=state):
            driver = flow["Driver"]("fix", ITEM)
            self.assertFalse(driver.private_scenarios_named("Own_Reader"))
            path = Path(state) / "private-scenarios/Own_Reader.json"
            path.parent.mkdir()
            for names, wanted in (([], False), (["reader"], True)):
                path.write_text(json.dumps({"scenarios": names}))
                self.assertIs(driver.private_scenarios_named("Own_Reader"), wanted)


if __name__ == "__main__":
    unittest.main()
