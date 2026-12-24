# SPDX-License-Identifier: Apache-2.0
"""Standalone launch log tests (oracle/README.md)."""
import json
import os
from pathlib import Path
import plistlib
import subprocess
import sys
import tempfile
import tarfile
from unittest.mock import Mock, patch
from test_oracle_app_tree import load
import unittest

import minimal_scenario

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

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

    def test_console_exit_includes_log_tail(self):
        def exited(*args, stdout, **kwargs):
            stdout.write(b"launch diagnostic\nlast line\n")
            stdout.flush()
            return Mock(returncode=17, poll=Mock(return_value=17))

        with tempfile.TemporaryDirectory() as scratch, \
                patch.object(app_launch.run, "prepare_simulator", return_value="device"), \
                patch.object(app_launch, "uninstall_if_present"), \
                patch.object(app_launch.run, "simctl"), \
                patch.object(app_launch.subprocess, "Popen", side_effect=exited):
            with self.assertRaisesRegex(ValueError, r"(?s)launch console failed \(status 17\).*launch diagnostic\nlast line"):
                app_launch.capture(Path("fixture.app"), Path(scratch), {"locale": "en_US", "timezone": "UTC"})

    def test_a_stale_console_fifo_is_removed_and_the_launch_made_again(self):
        with tempfile.TemporaryDirectory() as scratch:
            data = Path(scratch).resolve() / "Devices/device/data"
            (data / "tmp").mkdir(parents=True)
            work = Path(scratch, "work")
            work.mkdir()
            fifos = [data / "tmp" / ("launch_console-%d-1" % number) for number in (7, 8)]
            other = data / "tmp/launch_console-9-1"
            for fifo in fifos + [other]:
                os.mkfifo(fifo)
            refusals = list(fifos)

            def started(*args, stdout, **kwargs):
                if refusals:
                    stdout.write(b"Unable to establish FIFO at %s: Error 17\nAn error was encountered\n" % bytes(refusals.pop(0)))
                    status = 17
                else:
                    stdout.write(b"NASHI_LAUNCH: main\nNASHI_LAUNCH: active\nNASHI_LAUNCH_ACTIVE\n")
                    status = None
                stdout.flush()
                return Mock(returncode=status, poll=Mock(return_value=status))

            device = ("runtime", {"udid": "device", "dataPath": str(data)})
            pin = {"locale": "en_US", "timezone": "UTC", "device": {"simulator_name": "name"}}
            with patch.object(app_launch.run, "prepare_simulator", return_value="device"), \
                    patch.object(app_launch, "uninstall_if_present"), \
                    patch.object(app_launch.run, "reset_keychain"), \
                    patch.object(app_launch.run, "simctl"), \
                    patch.object(app_launch.run, "simctl_list", return_value={}), \
                    patch.object(app_launch.run, "named_devices", return_value=[device]), \
                    patch.object(app_launch.subprocess, "Popen", side_effect=started) as popen:
                self.assertEqual(app_launch.capture(Path("fixture.app"), work, pin), ["main", "active"])
                self.assertEqual(popen.call_count, 3)
                self.assertEqual([fifo.exists() for fifo in fifos + [other]], [False, False, True])
                # A refusal that names no FIFO of this simulator is not tried again, and the report keeps its type.
                foreign = Path(scratch, "launch_console-10-1")
                os.mkfifo(foreign)
                refusals.append(foreign)
                with self.assertRaisesRegex(ValueError, r"^launch console failed \(status 17\)") as refused:
                    app_launch.capture(Path("fixture.app"), work, pin)
                self.assertIs(type(refused.exception), ValueError)
                self.assertEqual(popen.call_count, 4)
                self.assertTrue(foreign.exists())

    def test_console_retry_retains_responses_and_stops(self):
        failure = subprocess.CompletedProcess([], 1, json.dumps({"error": "ValueError: launch console failed (status 17)"}), "")
        success = subprocess.CompletedProcess([], 0, json.dumps({"lines": ["main", "active"]}), "")
        unrelated = subprocess.CompletedProcess([], 1, json.dumps({"error": "build failed"}), "")
        with tempfile.TemporaryDirectory() as scratch:
            golden = Path(scratch) / "recorded-launch.json"
            for responses, expected in (([failure, success], success), ([failure] * 3, failure), ([unrelated], unrelated)):
                with patch.object(subprocess, "run", side_effect=responses) as command:
                    self.assertIs(request_launch(ROOT / "Tests", golden), expected)
                    self.assertEqual(command.call_count, len(responses))
                self.assertEqual(golden.read_text(), expected.stdout)
                for attempt, response in enumerate(responses, 1):
                    if response is failure:
                        self.assertEqual(golden.with_name(f"failed-launch-{attempt}.json").read_text(), failure.stdout)

    def test_build_puts_the_entitlements_into_the_app(self):
        with tempfile.TemporaryDirectory() as directory:
            source, work = Path(directory) / "source", Path(directory) / "work with space"
            (source / "App.xcodeproj").mkdir(parents=True)
            (work / "products/App.app").mkdir(parents=True)
            (work / "products/App.app/Info.plist").write_bytes(plistlib.dumps({"CFBundleIdentifier": app_launch.BUNDLE_ID}))
            with patch.object(app_launch.run, "tool", return_value=(0, "", "")) as tool:
                app_launch.build(source, work, {"runtime": {"version": "26.2"}})
            settings = dict(word.split("=", 1) for word in tool.call_args.args[0] if "=" in word)
            path = work / "entitlements.plist"
            self.assertEqual(settings["OTHER_LDFLAGS"], '$(inherited) -Xlinker -sectcreate -Xlinker __TEXT '
                             '-Xlinker __entitlements -Xlinker "%s"' % path)
            self.assertEqual(settings["ENABLE_DEBUG_DYLIB"], "NO")
            self.assertEqual(settings["CODE_SIGN_ENTITLEMENTS"], "")
            identifier = "NASHIORACL." + app_launch.BUNDLE_ID
            self.assertEqual(plistlib.loads(path.read_bytes()),
                             {"application-identifier": identifier, "keychain-access-groups": [identifier]})

    def test_capture_empties_the_keychain_before_installing(self):
        calls = []

        def simctl(arguments, what):
            calls.append(arguments[0])
            if arguments[0] == "install":
                raise app_launch.run.Stop(4, "enough")

        with patch.object(app_launch.run, "prepare_simulator", return_value="device"), \
                patch.object(app_launch, "uninstall_if_present"), \
                patch.object(app_launch.run, "simctl", side_effect=simctl):
            with self.assertRaises(app_launch.run.Stop):
                app_launch.capture(Path("app"), Path("."), {"locale": "en_US", "timezone": "UTC"})
        self.assertEqual(calls, ["keychain", "install"])

    def test_first_difference(self):
        replay = load("launch_replay", ROOT / "tools/app-launch-log")
        self.assertIsNone(replay.first_difference(["main"], ["main"]))
        self.assertEqual(replay.first_difference(["main", "active"], ["main", "late"]),
                         "launch log differs at record 2: expected 'active', got 'late'")
        self.assertEqual(replay.first_difference(["main"], []),
                         "launch log differs at record 1: expected 'main', got (end of log)")
        self.assertEqual(replay.first_difference([], ["main"]),
                         "launch log differs at record 1: expected (end of log), got 'main'")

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


def request_launch(source, golden):
    # A landing returned simctl status 17 on a subsequent launch of this
    # fixture. Give a console-exit failure two fresh requests (three total).
    # Keep and print every response, including its console diagnostics.
    for attempt in range(1, 4):
        done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", "app-launch",
                               "--app-source", str(source.relative_to(ROOT)), "--checkout-daemon",
                               "--timeout", str(24 * HANG_LIMIT)], cwd=ROOT, capture_output=True, text=True, timeout=25 * HANG_LIMIT)
        golden.write_text(done.stdout)
        print(done.stdout, end="", flush=True)
        if not done.returncode:
            return done
        print(done.stderr, end="", file=sys.stderr)
        try:
            report = json.loads(done.stdout)
        except ValueError:
            return done
        if not isinstance(report, dict) or not str(report.get("error", "")).startswith("ValueError: launch console failed (status "):
            return done
        failure = golden.with_name(f"failed-launch-{attempt}.json")
        failure.write_text(done.stdout)
        print(f"Failed oracle response: {failure}", flush=True)
    return done


def live():
    base = ROOT / ".build/app-launch"
    base.mkdir(parents=True, exist_ok=True)
    golden = base / "recorded-launch.json"
    golden.unlink(missing_ok=True)
    for attempt in range(1, 4):
        golden.with_name(f"failed-launch-{attempt}.json").unlink(missing_ok=True)
    target_log = base / "target.log"
    target_log.write_bytes(b"")
    print(f"Oracle response: {golden}\nTarget log: {target_log}", flush=True)
    with tempfile.TemporaryDirectory(dir=base) as scratch:
        app = Path(scratch) / "fixture"
        minimal_scenario.create(app, launch_only=True)
        source = app / "src"
        (source / "Sources/MinimalApp/main.swift").write_text(SOURCE)
        done = request_launch(source, golden)
        if done.returncode:
            return done.returncode
        report = json.loads(done.stdout)
        target = subprocess.run([str(ROOT / "tools/app-launch-log"), str(source), str(golden),
                                 "--target-log", str(target_log)], cwd=ROOT, timeout=HANG_LIMIT)
        if target.returncode:
            return target.returncode
        unittest.TestCase().assertEqual(report["lines"], ["main", "will key window false", "active"])
        return 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        sys.exit(live())
    unittest.main()
