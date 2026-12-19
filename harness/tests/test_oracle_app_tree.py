#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""App-tree job contract (oracle/README.md), with an explicit live oracle test."""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile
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

    def test_mac_capture_replaces_previous_output_and_terminates_app(self):
        with patch.dict(sys.modules, {"run": self.run}):
            runner = load("app_tree_mac", ROOT / "oracle/OracleHost/app_tree.py")
        with tempfile.TemporaryDirectory() as container:
            path = Path(container) / "tmp/nashi-app-tree.json"
            path.parent.mkdir()
            path.write_text("old capture")
            pin = {"locale": "en_US", "timezone": "UTC"}

            def launch(argv, env):
                self.assertFalse(path.exists())
                self.assertEqual(argv[:4], ["xcrun", "simctl", "launch", "--terminate-running-process"])
                self.assertEqual(env["SIMCTL_CHILD_TZ"], "UTC")
                path.write_text(json.dumps({"schema": 1, "probe": "App/Tree/KeyWindow", "screenshots": [],
                                            "records": [{"key": "tree", "kind": "snapshot", "value": self.tree}]}))
                return 0, "", ""

            with patch.object(self.run, "prepare_device", return_value=("device", container)), \
                    patch.object(self.run, "tool", side_effect=launch) as tool, patch.object(self.run, "simctl") as simctl:
                self.assertEqual(runner.capture(pin, "app"), self.tree)
                tool.assert_called_once()
                simctl.assert_called_once_with(["terminate", "device", self.run.BUNDLE_ID], "terminating the app")


def live_test():
    """Run explicitly through the shared daemon on a configured oracle."""
    with tempfile.TemporaryDirectory() as scratch:
        source = Path(scratch) / "main.swift"
        source.write_text(app_source())
        done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", "app-tree", "--app-source", str(source)],
                              capture_output=True, text=True, timeout=1860)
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


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        live_test()
    else:
        unittest.main()
