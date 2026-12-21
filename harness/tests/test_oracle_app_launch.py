# SPDX-License-Identifier: Apache-2.0
"""Standalone launch log tests (oracle/README.md)."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import tarfile
from unittest.mock import patch
from test_oracle_app_tree import load
import unittest

import minimal_scenario

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
import app_launch

SOURCE = """// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

func line(_ value: String) {
    print(value)
    fflush(nil)
}
line("NASHI_LAUNCH: main")
class LaunchDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        line("NASHI_LAUNCH: will key window \\(application.windows.contains(where: { $0.isKeyWindow }))")
        return true
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
    func applicationDidBecomeActive(_ application: UIApplication) {
        line("NASHI_LAUNCH: active")
        line("NASHI_LAUNCH_ACTIVE")
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(LaunchDelegate.self))
"""


class LaunchTests(unittest.TestCase):
    def test_complete_lines_through_activation(self):
        raw = b"simctl message\nNASHI_LAUNCH: main\nNASHI_LAUNCH: will key window false\r\nNASHI_LAUNCH: active\nNASHI_LAUNCH_ACTIVE\nNASHI_LAUNCH: later\n"
        self.assertEqual(app_launch.records(raw), ["main", "will key window false", "active"])
        self.assertIsNone(app_launch.records(raw.split(b"NASHI_LAUNCH_ACTIVE")[0]))
        self.assertIsNone(app_launch.records(b"NASHI_LAUNCH_ACTIVE"))
        self.assertIsNone(app_launch.records(b"NASHI_LAUNCH: \xff"))

    def test_source_entries(self):
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            (root / "main.swift").write_text("source")
            digest = app_launch.run.launch_fingerprint(root)
            (root / ".local").write_text("ignored")
            self.assertEqual(app_launch.run.launch_fingerprint(root), digest)
            (root / "Main.swift").write_text("collision")
            with self.assertRaisesRegex(ValueError, "case-colliding"):
                app_launch.run.launch_fingerprint(root)
            (root / "Main.swift").unlink()
            for kind in ("link", "fifo"):
                path = root / kind
                if kind == "link":
                    path.symlink_to(root / "main.swift")
                else:
                    os.mkfifo(path)
                with self.assertRaisesRegex(ValueError, "regular file"):
                    app_launch.run.launch_fingerprint(root)
                path.unlink()

    def test_source_path_validation(self):
        self.assertEqual(app_launch.run.launch_source_path(".build/app-launch/test/src"), ".build/app-launch/test/src")
        for invalid in ("apps/../oracle", "/tmp/app", "harness/tests/../../oracle", "apps//test", "oracle/queue"):
            with self.assertRaises(ValueError):
                app_launch.run.launch_source_path(invalid)

    def test_daemon_returns_only_matching_source_report(self):
        daemon = load("launch_daemon", ROOT / "harness/oracle-daemon")
        base = ROOT / ".build/app-launch"
        base.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=base) as scratch:
            source = Path(scratch)
            (source / "main.swift").write_text(SOURCE)
            relative = str(source.relative_to(ROOT))
            job = {"kind": "app-launch", "worktree": str(ROOT), "source_dir": relative, "probes": []}
            report = {"result": 1, "exit": 0, "ok": True, "source_sha256": app_launch.run.launch_fingerprint(source),
                      "oracle_env_sha256": app_launch.run.sha256((ROOT / "oracle/ORACLE_ENV.json").read_bytes()),
                      "lines": ["main", "will key window false", "active"]}
            def remote(script, **kwargs):
                if script == daemon.REMOTE_SEND:
                    with tarfile.open(fileobj=kwargs["stdin"]) as archive:
                        self.assertEqual(archive.extractfile(relative + "/main.swift").read(), SOURCE.encode())
                if "--app-launch" in script:
                    return 0, json.dumps(report).encode(), ""
                return 0, b"", ""
            with patch.object(daemon, "remote_raw", side_effect=remote) as calls, patch.object(daemon, "reached"):
                self.assertEqual(daemon.job_app_launch(job), report)
                self.assertEqual(calls.call_count, 3)
                report["source_sha256"] = "stale"
                self.assertEqual(daemon.job_app_launch(job)["exit"], 4)

    def test_report_validation(self):
        report = {"result": 1, "exit": 0, "ok": True, "source_sha256": "source",
                  "oracle_env_sha256": "env", "lines": ["main", "active"]}
        app_launch.run.validate_launch_report(report, 0, "source", "env")
        for key, value in (("result", True), ("exit", False), ("source_sha256", "other"),
                           ("lines", [1]), ("lines", ["a\nb"])):
            with self.assertRaises(ValueError):
                app_launch.run.validate_launch_report(dict(report, **{key: value}), 0, "source", "env")


def live():
    base = ROOT / ".build/app-launch"
    base.mkdir(parents=True, exist_ok=True)
    golden = base / "recorded-launch.json"
    golden.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(dir=base) as scratch:
        app = Path(scratch) / "fixture"
        minimal_scenario.create(app, launch_only=True)
        source = app / "src"
        (source / "Sources/MinimalApp/main.swift").write_text(SOURCE)
        done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", "app-launch",
                               "--app-source", str(source.relative_to(ROOT)), "--checkout-daemon",
                               "--timeout", "21600"], cwd=ROOT, capture_output=True, text=True, timeout=21660)
        print(done.stdout, end="")
        if done.returncode:
            print(done.stderr, end="", file=sys.stderr)
            return done.returncode
        report = json.loads(done.stdout)
        unittest.TestCase().assertEqual(report["lines"], ["main", "will key window false", "active"])
        golden.write_text(done.stdout)
        return subprocess.run([str(ROOT / "tools/app-launch-log"), str(source), str(golden)],
                              cwd=ROOT, timeout=600).returncode


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        sys.exit(live())
    unittest.main()
