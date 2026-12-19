#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""App-tree job contract (oracle/README.md), with an explicit live oracle test."""
import importlib.machinery
import importlib.util
from contextlib import redirect_stdout
import fcntl
import io
import json
import os
from pathlib import Path
import plistlib
import subprocess
import sys
import tarfile
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]


def load(name, filename):
    loader = importlib.machinery.SourceFileLoader(name, str(filename))
    spec = importlib.util.spec_from_loader(name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


def app_source():
    # The build fixture currently prints and exits. Give that same executable a UI entry point.
    fixture = ROOT / "Tests/NashiBuildTests/MinimalApp/Sources/MinimalApp/main.swift"
    prefix = fixture.read_text() if fixture.exists() else "import UIKit\n"
    return prefix + """
class TreeAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        let view = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 40))
        view.backgroundColor = .red
        controller.view.addSubview(view)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(TreeAppDelegate.self))
"""


def descendants(node):
    yield node
    for child in node["children"]:
        yield from descendants(child)


def snapshot_node(name, children):
    return {"class": name, "children": children, "frame": [0, 0, 100, 40], "bounds": [0, 0, 100, 40],
            "rootFrame": [0, 0, 100, 40], "alpha": 1, "isHidden": False, "backgroundColor": None,
            "tintColor": [0, 0, 1, 1], "layer": {"position": [50, 20], "bounds": [0, 0, 100, 40],
            "transform": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], "cornerRadius": 0, "opacity": 1}}


class AppTreeTests(unittest.TestCase):
    def setUp(self):
        self.daemon = load("app_tree_daemon", ROOT / "harness/oracle-daemon")
        self.request = load("app_tree_request", ROOT / "harness/oracle-request")
        self.source = app_source()
        self.run = self.daemon.run_module()
        self.job = {"id": "test", "kind": "app-tree", "probes": [], "worktree": str(ROOT), "source": self.source}
        self.tree = snapshot_node("UIWindow", [snapshot_node("UILabel", [])])

    def test_request_reads_source_and_rejects_nonregular_files(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "app.swift"
            source.write_text(self.source)
            self.assertEqual(self.request.app_source(source), self.source)
            for name, create in (("link", lambda p: p.symlink_to(source)), ("dir", lambda p: p.mkdir()),
                                 ("fifo", os.mkfifo), ("empty", lambda p: p.touch())):
                path = Path(directory) / name
                create(path)
                with self.assertRaises(self.request.Unusable):
                    self.request.app_source(path)

    def test_ordinary_request_publishes_the_app_tree_source(self):
        with tempfile.TemporaryDirectory() as directory:
            queue = Path(directory) / "jobs"
            queue.mkdir()
            source = Path(directory) / "app.swift"
            source.write_text(self.source)
            args = SimpleNamespace(kind="app-tree", probes=[], app_source=source, area=None)
            self.assertIsNone(self.request.publish(queue, "test", str(ROOT), args))
            self.assertEqual(json.loads((queue / "test.json").read_text()), self.job)

    def test_daemon_sends_source_and_returns_snapshot(self):
        sent = []
        report = {"result": 1, "ok": True, "exit": 0, "schema": 1,
                  "source_sha256": self.run.sha256(self.source.encode()),
                  "oracle_env_sha256": self.run.sha256((ROOT / "oracle/ORACLE_ENV.json").read_bytes()), "tree": self.tree}

        def remote(script, **kwargs):
            sent.append(script)
            if script == self.daemon.REMOTE_SEND:
                with tarfile.open(fileobj=kwargs["stdin"]) as archive:
                    self.assertEqual(archive.extractfile("oracle/app-source.swift").read(), self.source.encode())
                    self.assertIn("oracle/OracleHost/app_tree.py", archive.getnames())
                    self.assertIn("oracle/OracleHost/Sources/AppTree/Capture.swift", archive.getnames())
            if "exec python3" in script:
                return 0, json.dumps(report).encode(), ""
            return 0, b"", ""

        with patch.object(self.daemon, "remote_raw", side_effect=remote), patch.object(self.daemon, "reached"):
            result = self.daemon.KINDS["app-tree"](self.job)
            self.assertEqual(result, report)
            self.assertEqual(sent[:2], [self.daemon.REMOTE_BUSY, self.daemon.REMOTE_SEND])
            self.assertEqual(len(sent), 3)
            self.assertIn("OracleHost/run.py --app-tree", sent[2])
            report["source_sha256"] = "wrong"
            rejected = self.daemon.job_app_tree(self.job)
            self.assertEqual(rejected["exit"], 4)
            self.assertIn("different source", rejected["error"])
            report["source_sha256"] = self.run.sha256(self.source.encode())
            del report["tree"]["children"][0]["layer"]
            rejected = self.daemon.job_app_tree(self.job)
            self.assertEqual(rejected["exit"], 4)
            self.assertIn("invalid snapshot layer", rejected["error"])

    def test_daemon_rejects_malformed_job_before_contact(self):
        with patch.object(self.daemon, "remote_raw") as remote:
            result = self.daemon.job_app_tree(dict(self.job, source=None))
            self.assertEqual(result["exit"], 2)
            remote.assert_not_called()

    def test_checkout_verification_uses_root_oracle_lock_and_app_tree_handler(self):
        with tempfile.TemporaryDirectory() as root:
            common = str(Path(root) / ".git")
            completed = subprocess.CompletedProcess([], 0, common + "\n", "")
            result = {"result": 1, "ok": True, "exit": 0, "tree": self.tree}

            def handle(job):
                self.assertEqual(job, self.job)
                with open(Path(root) / "harness/state/oracle.lock", "a+") as other:
                    with self.assertRaises(BlockingIOError):
                        fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)
                return result

            source = io.TextIOWrapper(io.BytesIO(json.dumps(self.job).encode()))
            output = io.StringIO()
            with patch.object(self.daemon.subprocess, "run", return_value=completed), \
                    patch.object(self.daemon, "job_app_tree", side_effect=handle) as handler, \
                    patch.object(sys, "stdin", source), redirect_stdout(output):
                self.assertEqual(self.daemon.checkout_app_tree_check(1), 0)
                handler.assert_called_once_with(self.job)
            self.assertEqual(json.loads(output.getvalue()), dict(result, id="test", kind="app-tree"))
            with open(Path(root) / "harness/state/oracle.lock", "a+") as other:
                fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)

    def test_mac_capture_uses_fresh_app_container_and_uninstalls_after_capture(self):
        with patch.dict(sys.modules, {"run": self.run}):
            runner = load("app_tree_mac", ROOT / "oracle/OracleHost/app_tree.py")
        with tempfile.TemporaryDirectory() as container:
            path = Path(container) / "tmp/nashi-app-tree.json"
            path.parent.mkdir()
            pin = {"locale": "en_US", "timezone": "UTC"}
            calls = []

            def simctl(arguments, what):
                calls.append(arguments)
                if arguments[0] == "listapps":
                    return "installed apps"
                if arguments[0] == "get_app_container":
                    return container
                return ""

            def launch(argv, env):
                self.assertFalse(path.exists())
                self.assertEqual(argv[:4], ["xcrun", "simctl", "launch", "--terminate-running-process"])
                self.assertEqual(argv[5], runner.BUNDLE_ID)
                self.assertEqual(env["SIMCTL_CHILD_TZ"], "UTC")
                path.write_text(json.dumps({"schema": 1, "probe": "App/Tree/KeyWindow", "screenshots": [],
                                            "records": [{"key": "tree", "kind": "snapshot", "value": self.tree}]}))
                return 0, "", ""

            apps = {runner.BUNDLE_ID: {}, self.run.BUNDLE_ID: {}}
            conversion = subprocess.CompletedProcess([], 0, plistlib.dumps(apps), b"")
            with patch.object(self.run, "prepare_simulator", return_value="device"), \
                    patch.object(self.run, "tool", side_effect=launch) as tool, \
                    patch.object(self.run, "simctl", side_effect=simctl), \
                    patch.object(runner.subprocess, "run", return_value=conversion):
                self.assertEqual(runner.capture(pin, "app"), self.tree)
                tool.assert_called_once()
                self.assertEqual(calls, [["listapps", "device"], ["uninstall", "device", runner.BUNDLE_ID],
                                         ["install", "device", "app"], ["get_app_container", "device", runner.BUNDLE_ID, "data"],
                                         ["uninstall", "device", runner.BUNDLE_ID]])
                # A failed capture must still uninstall the isolated app.
                calls.clear()
                with self.assertRaisesRegex(self.run.Stop, "fresh app-tree container"):
                    runner.capture(pin, "app")
                self.assertEqual(calls[-1], ["uninstall", "device", runner.BUNDLE_ID])

    def test_mac_does_not_uninstall_probe_host_when_app_tree_is_absent(self):
        with patch.dict(sys.modules, {"run": self.run}):
            runner = load("app_tree_mac_absent", ROOT / "oracle/OracleHost/app_tree.py")
        conversion = subprocess.CompletedProcess([], 0, plistlib.dumps({self.run.BUNDLE_ID: {}}), b"")
        with patch.object(self.run, "simctl", return_value="installed apps") as simctl, \
                patch.object(runner.subprocess, "run", return_value=conversion):
            runner.uninstall_if_present("device")
            simctl.assert_called_once_with(["listapps", "device"], "listing installed apps")


def live_test():
    """Run explicitly through the shared daemon on a configured oracle."""
    with tempfile.TemporaryDirectory() as scratch:
        source = Path(scratch) / "main.swift"
        source.write_text(app_source())
        done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", "app-tree", "--app-source", str(source),
                               "--checkout-daemon", "--timeout", "5400"], capture_output=True, text=True, timeout=5460)
        testcase = unittest.TestCase()
        testcase.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        result = json.loads(done.stdout)
        testcase.assertTrue(result["ok"])
        testcase.assertEqual(result["schema"], 1)
        daemon = load("app_tree_live_daemon", ROOT / "harness/oracle-daemon")
        classes = daemon.run_module().public_class_names(str(ROOT))
        testcase.assertEqual(result["tree"]["class"], "UIWindow" if "UIWindow" in classes else "<private>")
        views = [node for node in descendants(result["tree"])
                 if node["class"] == "UIView" and node["frame"] == [10, 20, 100, 40]]
        testcase.assertEqual(len(views), 1)
        testcase.assertEqual(views[0]["backgroundColor"], [1, 0, 0, 1])
        print("oracle app-tree: PASS (source %s, environment %s)" % (result["source_sha256"], result["oracle_env_sha256"]))


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        live_test()
    else:
        unittest.main()
