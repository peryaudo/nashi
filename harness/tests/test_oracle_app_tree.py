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
import time
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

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
            args = SimpleNamespace(kind="app-tree", probes=[], app_source_text=self.request.app_source(source), area=None)
            self.assertIsNone(self.request.publish(queue, "test", str(ROOT), args))
            self.assertEqual(json.loads((queue / "test.json").read_text()), self.job)

    def test_ordinary_request_retries_a_legacy_unknown_kind_with_the_original_source(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "harness").mkdir()
            (root / "harness/oracle-daemon").touch()
            source = root / "app.swift"
            source.write_text(self.source)

            def publish(queue, job_id, worktree, args):
                source.write_text("changed after request")
                (root / "oracle/results" / (job_id + ".json")).write_text(json.dumps({
                    "id": job_id, "kind": "app-tree", "ok": False, "error": "unknown job kind 'app-tree'"}))

            def fallback(args, worktree, job_id):
                self.assertEqual(args.app_source_text, self.source)
                self.assertEqual(worktree, str(root))
                self.assertNotEqual(job_id, "initial")
                return 0

            with patch.object(self.request, "git", side_effect=[str(root), str(root / ".git")]), \
                    patch.object(self.request, "new_job_id", side_effect=["initial", "retry"]), \
                    patch.object(self.request, "publish", side_effect=publish), \
                    patch.object(self.request.subprocess, "Popen"), \
                    patch.object(self.request, "checkout_app_tree", side_effect=fallback) as checked, \
                    patch.object(sys, "argv", ["oracle-request", "--kind", "app-tree", "--app-source", str(source)]):
                self.assertEqual(self.request.main(), 0)
                checked.assert_called_once()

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

    def test_keychain_flag_reaches_the_runner_and_only_when_asked(self):
        args = SimpleNamespace(kind="app-tree", app_source_text=self.source, keychain=True)
        self.assertEqual(self.request.app_job_fields(args, str(ROOT)), {"worktree": str(ROOT), "source": self.source, "keychain": True})
        args.keychain = False
        self.assertNotIn("keychain", self.request.app_job_fields(args, str(ROOT)))
        sent = []

        def remote(script, **kwargs):
            sent.append(script)
            return (4, b"", "stop here") if "exec python3" in script else (0, b"", "")

        with patch.object(self.daemon, "remote_raw", side_effect=remote), patch.object(self.daemon, "reached"):
            for keychain in (True, False):
                sent.clear()
                self.daemon.job_app_tree(dict(self.job, keychain=keychain))
                command = [script for script in sent if "exec python3" in script]
                self.assertEqual(len(command), 1)
                self.assertEqual(command[0].endswith(" --keychain"), keychain)
        with patch.object(self.daemon, "remote_raw") as untouched:
            self.assertEqual(self.daemon.job_app_tree(dict(self.job, keychain="yes"))["exit"], 2)
            untouched.assert_not_called()

    def test_mac_app_tree_build_and_capture_of_the_keychain_variant(self):
        with patch.dict(sys.modules, {"run": self.run}):
            runner = load("app_tree_mac_keychain", ROOT / "oracle/OracleHost/app_tree.py")
        for keychain in (True, False):
            with self.subTest(keychain=keychain), tempfile.TemporaryDirectory() as work:
                links = []

                def swiftc(pin, arguments):
                    links.append(arguments)
                    return 0, ""

                with patch.object(self.run, "swiftc", side_effect=swiftc), patch.object(self.run, "tool", return_value=(0, "", "")), \
                        patch.object(self.run, "bundle"):
                    runner.build(str(ROOT), work, {"runtime": {"version": "26.2"}}, self.source.encode(), keychain)
                self.assertEqual("__entitlements" in links[-1], keychain)
                calls = []
                with patch.object(self.run, "prepare_simulator", return_value="device"), \
                        patch.object(runner, "uninstall_if_present"), \
                        patch.object(self.run, "simctl", side_effect=lambda a, what: calls.append(a[0])
                                     or (_ for _ in ()).throw(self.run.Stop(4, "enough")) if a[0] == "install" else calls.append(a)):
                    with self.assertRaises(self.run.Stop):
                        runner.capture({"locale": "en_US", "timezone": "UTC"}, "app", keychain)
                self.assertEqual(["keychain", "device", "reset"] in calls, keychain)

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

    def test_shared_daemon_yields_after_current_job_for_verifier_or_source_change(self):
        for change in ("handoff", "source"):
            with self.subTest(change=change), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                state, queue, results = root / "state", root / "oracle/queue", root / "results"
                queue.mkdir(parents=True)
                state.mkdir()
                for identifier in ("first", "second"):
                    (queue / (identifier + ".json")).write_text(json.dumps({"id": identifier, "kind": "ping"}))
                calls = []
                with (state / "oracle-handoff.lock").open("a+") as turn:
                    def handler(job):
                        calls.append(job["id"])
                        if change == "handoff":
                            fcntl.flock(turn, fcntl.LOCK_EX | fcntl.LOCK_NB)
                        return {"ok": True}

                    with patch.multiple(self.daemon, ROOT=str(root), STATE=str(state), QUEUE=str(queue), RESULTS=str(results),
                                        UNREACHABLE=str(state / "unreachable"), KINDS={"ping": handler}), \
                            patch.object(self.daemon, "set_aside_broken_cache"), patch.object(sys, "argv", ["oracle-daemon"]), \
                            patch.object(self.daemon, "source_changed", side_effect=lambda: change == "source" and bool(calls)):
                        self.assertEqual(self.daemon.main(), 0)
                    self.assertEqual(calls, ["first"])
                    self.assertTrue((results / "first.json").is_file())
                    self.assertTrue((queue / "second.json").is_file())
                    self.assertFalse((results / "second.json").exists())

    def test_a_fuzz_batch_goes_ahead_of_area_jobs_that_have_not_waited_long(self):
        with tempfile.TemporaryDirectory() as directory:
            now = 2_000_000_000

            def job(age, name, probes):
                path = Path(directory) / ("%015d-%s.json" % ((now - age) * 1000, name))
                path.write_text(json.dumps({"id": name, "kind": "run", "probes": probes}))

            area = ["conformance/probes/M/A/a.swift", "conformance/probes/M/A/b.swift"]
            job(self.daemon.PATIENCE_SECONDS + 1, "long", area)
            job(300, "area", area)
            job(200, "one", area[:1])
            job(100, "fuzz-a", ["fuzz/M/batches/1.json"])
            job(50, "fuzz-b", ["fuzz/N/batches/2.json"])
            with patch.object(self.daemon.time, "time", return_value=now):
                ordered = sorted(map(str, Path(directory).iterdir()), key=self.daemon.job_order)
                self.assertEqual([Path(path).stem.split("-", 1)[1] for path in ordered], ["long", "fuzz-a", "fuzz-b", "area", "one"])
                # What cannot be read stands in nobody's way: it comes first and is rejected.
                (Path(directory) / "broken.json").write_text("{")
                (Path(directory) / "list.json").write_text("[]")
                ordered = sorted(map(str, Path(directory).iterdir()), key=self.daemon.job_order)
                names = [Path(path).stem.split("-", 1)[-1] for path in ordered]
                self.assertEqual((set(names[:5]), names[5:]), ({"long", "fuzz-a", "fuzz-b", "broken", "list"}, ["area", "one"]))

    def test_changed_daemon_source_is_detected(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "daemon"
            source.write_bytes(b"old")
            with patch.multiple(self.daemon, __file__=str(source), DAEMON_SOURCE=self.daemon.hashlib.sha256(b"old").digest()):
                self.assertFalse(self.daemon.source_changed())
                source.write_bytes(b"new")
                self.assertTrue(self.daemon.source_changed())

    def test_oracle_outage_can_end_wait_for_a_daemon_turn(self):
        with tempfile.TemporaryDirectory() as directory:
            marker = Path(directory) / "unreachable"
            marker.touch()
            with patch.object(self.daemon, "UNREACHABLE", str(marker)), \
                    patch.object(self.daemon.time, "monotonic", side_effect=[0, 0, 1]), \
                    patch.object(self.daemon.time, "sleep"):
                wait = self.daemon.oracle_turn_wait(1)  # limit: a patched clock runs it out
                wait()
                with self.assertRaisesRegex(self.daemon.Unreachable, "waiting for the oracle turn"):
                    wait()

    def test_handoff_state_rejects_nonregular_locks_and_malformed_owner(self):
        with tempfile.TemporaryDirectory() as directory, patch.object(self.daemon, "STATE", directory):
            root = Path(directory)
            (root / "dir").mkdir()
            (root / "link").symlink_to(root / "dir")
            os.mkfifo(root / "fifo")
            for name in ("dir", "link", "fifo"):
                with self.subTest(name=name), self.assertRaises((OSError, ValueError)):
                    self.daemon.service_lock(name)
            (root / "oracle-handoff-owner").write_text("invalid")
            with self.assertRaisesRegex(ValueError, "invalid oracle-handoff-owner"):
                self.daemon.supports_handoff("1 2")

    def test_legacy_daemon_is_retired_only_after_draining_existing_job(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            state, queue = root / "harness/state", root / "oracle/queue"
            state.mkdir(parents=True)
            queue.mkdir(parents=True)
            (queue / "pending.json").write_text("{}")
            script = root / "harness/oracle-daemon"
            script.write_text("""import fcntl, os, time
from pathlib import Path
root = Path(__file__).resolve().parents[1]
with (root / 'harness/state/oracle.lock').open('a+') as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    lock.write(str(os.getpid()) + '\\n')
    lock.flush()
    (root / 'ready').touch()
    time.sleep(0.5)
    (root / 'finished').touch()
    (root / 'oracle/queue/pending.json').unlink()
    time.sleep(HANG_LIMIT)
""".replace("HANG_LIMIT", str(HANG_LIMIT)))
            process = subprocess.Popen([sys.executable, str(script)])
            try:
                deadline = time.monotonic() + HANG_LIMIT
                while not (root / "ready").exists() and time.monotonic() < deadline:
                    time.sleep(0.02)
                self.assertTrue((root / "ready").exists())
                real_sleep = time.sleep

                def bounded_sleep(seconds):
                    self.assertLess(time.monotonic(), deadline, "the legacy daemon did not yield")
                    real_sleep(seconds)

                with patch.multiple(self.daemon, STATE=str(state), UNREACHABLE=str(state / "unreachable")), patch.object(self.daemon.time, "sleep", side_effect=bounded_sleep), \
                        (state / "oracle-handoff.lock").open("a+") as turn, (state / "oracle.lock").open("a+") as lock:
                    fcntl.flock(turn, fcntl.LOCK_EX)
                    self.daemon.acquire_checkout_turn(str(root), lock, self.daemon.oracle_turn_wait(HANG_LIMIT))
                    self.assertTrue((root / "finished").exists())
                    self.assertFalse((queue / "pending.json").exists())
                    self.assertEqual(process.wait(timeout=HANG_LIMIT), -15)
            finally:
                if process.poll() is None:
                    process.terminate()
                    process.wait(timeout=HANG_LIMIT)

    def test_live_test_preserves_oracle_unavailable_status(self):
        with patch("subprocess.run", return_value=subprocess.CompletedProcess([], 6, "not available", "")), redirect_stdout(io.StringIO()):
            self.assertEqual(live_test(), 6)
        with patch("subprocess.run", return_value=subprocess.CompletedProcess([], 4, "failed tree", "")):
            with self.assertRaisesRegex(AssertionError, "failed tree"):
                live_test()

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
            runner.uninstall_if_present("device", runner.BUNDLE_ID)
            simctl.assert_called_once_with(["listapps", "device"], "listing installed apps")


def keychain_source():
    """An app that adds, reads, and deletes a generic password of its own, and shows each status
    as the x of a view of its own: the i-th status is the view at y = 10 i."""
    return """import Security
import UIKit
class KeychainTreeDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let item: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                   kSecAttrService as String: "org.nashi.KeychainTree", kSecAttrAccount as String: "account"]
        var attributes = item
        attributes[kSecValueData as String] = Data("secret".utf8)
        var query = item
        query[kSecReturnData as String] = true
        var found: CFTypeRef?
        let added = SecItemAdd(attributes as CFDictionary, nil)
        let read = SecItemCopyMatching(query as CFDictionary, &found)
        let same: OSStatus = (found as? Data) == Data("secret".utf8) ? 0 : 1
        let statuses = [added, read, same, SecItemDelete(item as CFDictionary)]
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        for (index, status) in statuses.enumerated() {
            controller.view.addSubview(UIView(frame: CGRect(x: CGFloat(status), y: CGFloat(10 * index), width: 7, height: 5)))
        }
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(KeychainTreeDelegate.self))
"""


def keychain_probe():
    """The probe the live judge runs in the probe host of a listed area: it adds, reads, and
    deletes a generic password of its own."""
    return """// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import Security

func probe_Security_GenericPasswords_hostRecording(_ r: Recorder) {
    let item: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                               kSecAttrService as String: "org.nashi.KeychainHost", kSecAttrAccount as String: "account"]
    var attributes = item
    attributes[kSecValueData as String] = Data("secret".utf8)
    var query = item
    query[kSecReturnData as String] = true
    var found: CFTypeRef?
    r.record("add", Int(SecItemAdd(attributes as CFDictionary, nil)))
    r.record("read", Int(SecItemCopyMatching(query as CFDictionary, &found)))
    r.record("same", (found as? Data) == Data("secret".utf8))
    r.record("delete", Int(SecItemDelete(item as CFDictionary)))
}
"""


def request_tree(text, *options, kind="app-tree"):
    """The daemon's answer for an app, or None when the oracle did not answer."""
    with tempfile.TemporaryDirectory() as scratch:
        source = Path(scratch) / "main.swift"
        source.write_text(text)
        try:
            done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", kind, "--app-source", str(source), *options,
                                   "--checkout-daemon", "--timeout", str(24 * HANG_LIMIT)], capture_output=True, text=True, timeout=25 * HANG_LIMIT)
        except subprocess.TimeoutExpired:
            print("oracle app-tree: no result within the verification deadline")
            return None
        if done.returncode == 6:
            print(done.stdout.rstrip("\n") or done.stderr.rstrip("\n"))
            return None
        testcase = unittest.TestCase()
        testcase.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        result = json.loads(done.stdout)
        testcase.assertTrue(result["ok"])
        if kind == "app-tree":
            testcase.assertEqual(result["schema"], 1)
        return result


def live_test():
    """Run explicitly through the shared daemon on a configured oracle."""
    result = request_tree(app_source())
    if result is None:
        return 6
    testcase = unittest.TestCase()
    daemon = load("app_tree_live_daemon", ROOT / "harness/oracle-daemon")
    classes = daemon.run_module().public_class_names(str(ROOT))
    testcase.assertEqual(result["tree"]["class"], "UIWindow" if "UIWindow" in classes else "<private>")
    views = [node for node in descendants(result["tree"])
             if node["class"] == "UIView" and node["frame"] == [10, 20, 100, 40]]
    testcase.assertEqual(len(views), 1)
    testcase.assertEqual(views[0]["backgroundColor"], [1, 0, 0, 1])
    # The host that may use the keychain: every call gives 0 and the data reads back.
    kept = request_tree(keychain_source(), "--keychain")
    if kept is None:
        return 6
    statuses = {node["frame"][1]: node["frame"][0] for node in descendants(kept["tree"]) if node["frame"][2:] == [7, 5]}
    testcase.assertEqual(statuses, {0: 0, 10: 0, 20: 0, 30: 0})
    # And the probe host itself, in the variant the listed areas get.
    host = request_tree(keychain_probe(), kind="host-probe")
    if host is None:
        return 6
    recorded = {record["key"]: record["value"] for record in host["document"]["records"]}
    testcase.assertEqual(recorded, {"add": 0, "read": 0, "same": True, "delete": 0})
    print("oracle app-tree: PASS (source %s, environment %s)" % (result["source_sha256"], result["oracle_env_sha256"]))
    return 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        sys.exit(live_test())
    else:
        unittest.main()
