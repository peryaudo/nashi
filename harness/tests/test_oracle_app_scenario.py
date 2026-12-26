#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scenario format and live contract (oracle/README.md)."""
import base64
import copy
import json
import os
import io
from contextlib import redirect_stdout, redirect_stderr
import plistlib
import runpy
import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import tarfile
import threading
import time
import unittest
from unittest.mock import Mock, patch

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
import app_scenario
import app_tree
sys.path.insert(0, str(ROOT / "harness"))
from check_details import APP_SCENARIO_LIVE, failed_output
from test_oracle_app_tree import load, snapshot_node
import first_app_trees
import minimal_scenario


def replay_fixture(app):
    (app / "src").mkdir(parents=True)
    shutil.copytree(ROOT / first_app_trees.APP / "fixtures", app / "fixtures")
    manifest = (ROOT / first_app_trees.APP / "scenario.json").read_bytes()
    (app / "scenario.json").write_bytes(manifest)
    report = {"result": 1, "exit": 0, "ok": True, "schema": 1,
              "scenario_sha256": app_scenario.run.sha256(manifest),
              "oracle_env_sha256": app_scenario.run.sha256((ROOT / "oracle/ORACLE_ENV.json").read_bytes()),
              "unmatched_requests": [],
              "steps": [{"id": "launch", "waitHeldAtFirstReading": True,
                         "tree": snapshot_node("UIWindow", [])}]}
    (app / "recorded-trees.json").write_text(json.dumps(report))


SECRETS = ("Sunrise Lullaby", "Moonlit March", "MyPlayerView", "hum-along", "Bedtime Waltz")


def private_app_of(root, name="own", marked=True):
    """An app of the test's own below `root`, listed in apps/PINS.json, with a one-step recording."""
    app = root / "apps" / name
    (app / "private/fixtures").mkdir(parents=True)
    (app / "src").mkdir()
    entry = {"index": 1, "name": name, **({"private": True} if marked else {})}
    (root / "apps/PINS.json").write_text(json.dumps({"schema": 1, "apps": [entry]}))
    records = app / "private" if marked else app
    (records / "fixtures").mkdir(exist_ok=True)
    manifest = json.dumps({"version": 1, "project": "Own.xcodeproj", "target": "Own", "fixtures": [],
                           "logPrefix": "Own: ", "steps": [{"id": "hum-along", "action": "launch", "wait": {
                               "snapshot": {"fixtures": [], "changed": False}}}]}).encode()
    (records / "scenario.json").write_bytes(manifest)
    label = snapshot_node("UILabel", [])
    label["text"] = {"string": "Sunrise Lullaby", "pointSize": 17}
    label["accessibility"] = {"label": "Sunrise Lullaby", "frame": [0, 0, 100, 40], "traits": 1, "value": None}
    tree = snapshot_node("UIWindow", [label, snapshot_node("MyPlayerView", [])])
    report = {"result": 1, "exit": 0, "ok": True, "schema": 1,
              "scenario_sha256": app_scenario.run.sha256(manifest),
              "oracle_env_sha256": app_scenario.run.sha256((ROOT / "oracle/ORACLE_ENV.json").read_bytes()),
              "unmatched_requests": [],
              "steps": [{"id": "hum-along", "waitHeldAtFirstReading": True, "tree": tree,
                         "logs": ["Own: Bedtime Waltz"]}]}
    (records / "recorded-trees.json").write_text(json.dumps(report))
    return app, report


DEMO = ROOT / "Tests/XcodeGenLaunchApp"


def load_names():
    """What the generator of XcodeGen projects calls the description and the project."""
    generator = load("generator_names", ROOT / "harness/xcodegen_project.py")
    return generator.DESCRIPTION, generator.GENERATED_PROJECT


def described_app(root, name="own", *, private=True):
    """apps/<name> below `root`, described by the XcodeGen description of the item's own app."""
    app = root / "apps" / name
    shutil.copytree(DEMO / "src", app / "src")
    entry = {"index": 1, "name": name, **({"private": True} if private else {})}
    (root / "apps/PINS.json").write_text(json.dumps({"schema": 1, "apps": [entry]}))
    return app


class DescribedAppTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)

    def read(self, source, *extra):
        out = self.root / "out"
        shutil.rmtree(out, ignore_errors=True)
        done = subprocess.run([sys.executable, "-B", str(ROOT / "harness/xcodegen_project.py"), "--source",
                               str(source), "--out", str(out), *extra], capture_output=True, text=True,
                              timeout=HANG_LIMIT, env={"PATH": os.environ["PATH"], "DEMO_HOME": "kept"})
        return done, out

    def test_the_project_holds_sources_settings_the_local_package_and_the_generated_plist(self):
        done, out = self.read(DEMO / "src")
        self.assertEqual(done.returncode, 0, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(report, {"project": "project.yml", "target": "LaunchDemo", "missing": ["Art/Built"],
                                  "files": ["Generated/Info.plist", "NashiGenerated.xcodeproj/project.pbxproj"]})
        plist = plistlib.loads((out / "Generated/Info.plist").read_bytes())
        self.assertEqual((plist["DemoMotto"], plist["UILaunchScreen"], plist["CFBundleExecutable"]),
                         ("$(DEMO_MOTTO)", {}, "$(EXECUTABLE_NAME)"))
        objects = plistlib.loads((out / "NashiGenerated.xcodeproj/project.pbxproj").read_bytes())["objects"]
        def of(isa):
            return [value for value in objects.values() if value["isa"] == isa]
        self.assertEqual([r["relativePath"] for r in of("XCLocalSwiftPackageReference")], ["LocalKit"])
        self.assertEqual([p["productName"] for p in of("XCSwiftPackageProductDependency")], ["LocalKit"])
        self.assertEqual([r["path"] for r in of("PBXFileReference") if "path" in r and r.get("sourceTree") == "SOURCE_ROOT"],
                         ["Sources/main.swift"])
        [target] = of("PBXNativeTarget")
        [configuration] = [objects[key] for key in objects[target["buildConfigurationList"]]["buildConfigurations"]]
        settings = configuration["buildSettings"]
        self.assertEqual((configuration["name"], settings["DEMO_MOTTO"], settings["INFOPLIST_FILE"],
                          settings["SDKROOT"], settings["PRODUCT_BUNDLE_IDENTIFIER"]),
                         ("Debug", "from the settings file", "Generated/Info.plist", "iphoneos",
                          "org.nashi.LaunchDemo"))
        self.assertNotIn("CODE_SIGN_ENTITLEMENTS", settings)

    def test_the_oracle_launched_the_items_app_with_its_argument_package_and_settings(self):
        report = json.loads((DEMO / "recorded-trees.json").read_text())
        _, data = app_scenario.manifest(DEMO)
        self.assertEqual((report["ok"], report["scenario_sha256"], report["missing_files"]),
                         (True, app_scenario.run.sha256(data), ["Art/Built"]))

        def texts(node):
            own = [node["text"]["string"]] if "text" in node else []
            return own + [text for child in node["children"] for text in texts(child)]

        [step] = report["steps"]
        # The first is the local package's answer to the launch argument, the second the setting of
        # the .xcconfig file as the generated Info.plist holds it.
        self.assertEqual(texts(step["tree"]), ["Good evening", "from the settings file"])

    def test_an_environment_variable_of_the_daemon_is_not_read_into_the_project(self):
        daemon = load("environment_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root)
        text = (app / "src/project.yml").read_text().replace("UILaunchScreen: {}",
                                                             "UILaunchScreen: {}\n        Secret: ${NASHI_TEST_SECRET}")
        (app / "src/project.yml").write_text(text)
        out = self.root / "out"
        out.mkdir()
        with patch.dict(os.environ, {"NASHI_TEST_SECRET": "credential"}):
            daemon.read_project(app_scenario.run, str(app / "src"), str(out), None, None)
        self.assertEqual(plistlib.loads((out / "Generated/Info.plist").read_bytes())["Secret"], "${NASHI_TEST_SECRET}")

    def test_what_cannot_be_sent_to_the_oracle_is_refused(self):
        original = (DEMO / "src/project.yml").read_text()
        for name, change, said in (("outside", ("- Sources", "- ../elsewhere"), "outside the source directory"),
                                   ("package", ("path: LocalKit", "path: Nowhere"), "has no Package.swift")):
            with self.subTest(name):
                source = self.root / name / "src"
                shutil.copytree(DEMO / "src", source)
                (source.parent / "elsewhere").mkdir()
                (source.parent / "elsewhere/a.swift").write_text("")
                (source / "project.yml").write_text(original.replace(*change))
                done, out = self.read(source)
                self.assertEqual(done.returncode, 1, done.stdout)
                self.assertIn(said, done.stderr)
                self.assertFalse(out.exists())
        source = self.root / "taken"
        shutil.copytree(DEMO / "src", source)
        (source / "NashiGenerated.xcodeproj").mkdir()
        done, _ = self.read(source)
        self.assertIn("holds no project.yml and no single .xcodeproj" if done.returncode == 0 else "NashiGenerated",
                      done.stderr)
        self.assertEqual(done.returncode, 1)

    def test_the_items_own_app_arrives_on_the_mac_with_its_generated_project(self):
        daemon = load("own_app_daemon", ROOT / "harness/oracle-daemon")
        unpacked = self.root / "tree"
        unpacked.mkdir()

        def remote(script, stdin=None, **unused):
            if stdin is not None:
                subprocess.run(["tar", "-xf", "-", "-C", str(unpacked)], stdin=stdin, check=True, timeout=HANG_LIMIT)
            if "app-scenario" in script:
                return 3, json.dumps({"result": 1, "exit": 3, "ok": False, "error": "stop"}).encode(), ""
            return 0, b"", ""

        job = {"id": "test", "probes": [], "source_directory": "Tests/XcodeGenLaunchApp", "steps": 1}
        with patch.object(daemon, "asking_worktree", return_value=str(ROOT)), \
                patch.object(daemon, "reached"), patch.object(daemon, "remote_raw", side_effect=remote):
            self.assertEqual(daemon.job_app_scenario(job)["error"], "stop")
        source = unpacked / "Tests/XcodeGenLaunchApp/src"
        self.assertTrue((source / "NashiGenerated.xcodeproj/project.pbxproj").is_file())
        self.assertTrue((source / "Generated/Info.plist").is_file())
        self.assertTrue((source / "LocalKit/Package.swift").is_file())

    def test_a_description_is_not_queued_for_a_root_daemon_from_before_them(self):
        request = load("older_root_request", ROOT / "harness/oracle-request")
        root, worktree = self.root / "root", self.root / "worktree"
        for directory in (root, worktree):
            (directory / "harness").mkdir(parents=True)
        (root / "harness/oracle-daemon").write_text("old")
        (worktree / "harness/oracle-daemon").write_text("new")
        shutil.copytree(DEMO, worktree / "Tests/XcodeGenLaunchApp")
        places = {"--show-toplevel": str(worktree), "--git-common-dir": str(root / ".git")}
        argv = ["oracle-request", "--kind", "app-scenario", "--source-directory", "Tests/XcodeGenLaunchApp"]

        def ask():
            with patch.object(request, "git", side_effect=lambda here, what: places[what]), \
                    patch.object(request, "checkout_app_tree", return_value=0) as checkout, \
                    patch.object(request, "publish", side_effect=RuntimeError("queued")) as publish, \
                    patch.object(sys, "argv", argv):
                try:
                    request.main()
                except RuntimeError as error:
                    self.assertEqual(str(error), "queued")
            return checkout.call_count, publish.call_count

        self.assertEqual(ask(), (1, 0))
        (root / "harness/xcodegen_project.py").write_text("")
        self.assertEqual(ask(), (0, 1))
        (root / "harness/xcodegen_project.py").unlink()
        (worktree / "Tests/XcodeGenLaunchApp/scenario.json").write_text('{"project": "Own.xcodeproj"}')
        self.assertEqual(ask(), (0, 1))

    def record(self, daemon, job, *, status=0, screenshot=None, error="the build of LaunchDemo failed"):
        """One job against a stand-in Mac, which reports what it was sent."""
        sent = {}

        def snapshot(run, worktree, archive_path, synced):
            digests = {"oracle/ORACLE_ENV.json": "env"}
            with tarfile.open(archive_path, "w") as archive:
                for relative in synced:
                    path = self.root / relative
                    for found in ([path] if path.is_file() else sorted(path.rglob("*"))):
                        if found.is_file():
                            name = found.relative_to(self.root).as_posix()
                            archive.add(found, arcname=name)
                            digests[name] = app_scenario.run.sha256(found.read_bytes())
            return digests

        def remote(script, stdin=None, **unused):
            if stdin is not None:
                with tarfile.open(fileobj=io.BytesIO(stdin.read())) as archive:
                    for member in archive.getmembers():
                        sent[member.name] = archive.extractfile(member).read() if member.isfile() else None
            if "app-scenario" not in script:
                return 0, b"", ""
            sent["command"] = script
            scenario = next(value for name, value in sent.items() if name.endswith("scenario.json"))
            step = {"id": "launch", "waitHeldAtFirstReading": True, "tree": snapshot_node("UIWindow", [])}
            if screenshot:
                step["screenshot"] = base64.b64encode(screenshot).decode()
            report = {"result": 1, "exit": status, "ok": status == 0, "schema": app_scenario.run.RESULT_SCHEMA,
                      "scenario_sha256": app_scenario.run.sha256(scenario), "oracle_env_sha256": "env",
                      "unmatched_requests": [], "steps": [step]}
            if status:
                report["error"] = error
            return status, json.dumps(report).encode(), ""

        with patch.object(daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                patch.object(daemon, "upload") as upload, patch.object(daemon, "remote_raw", side_effect=remote):
            return daemon.job_app_scenario(dict({"id": "test", "kind": "app-scenario", "probes": []}, **job)), \
                sent, upload

    def test_a_private_app_without_a_scenario_records_its_launch_into_private(self):
        daemon = load("launch_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root)
        image = b"\x89PNG\r\n\x1a\nbody"
        result, sent, upload = self.record(daemon, {"app": "own", "screenshots": True}, screenshot=image)
        self.assertEqual((result["ok"], result.get("missing_files"), result.get("missing_list")),
                         (True, 1, "apps/own/private/missing-files.txt"), result)
        for text in ("LaunchDemo", "LocalKit", "Art/Built", "Generated"):
            self.assertNotIn(text, json.dumps(result))
        self.assertIn("apps/own/src/NashiGenerated.xcodeproj/project.pbxproj", sent)
        self.assertTrue(sent["command"].endswith("--app own --screenshots --private"), sent["command"])
        private = app / "private"
        scenario = json.loads((private / "scenario.json").read_text())
        self.assertEqual((scenario["project"], scenario["target"], [s["action"] for s in scenario["steps"]]),
                         ("project.yml", "LaunchDemo", ["launch"]))
        self.assertEqual(sent["apps/own/private/scenario.json"], (private / "scenario.json").read_bytes())
        self.assertEqual((private / "missing-files.txt").read_text(), "Art/Built\n")
        self.assertTrue((private / "xcodegen/NashiGenerated.xcodeproj/project.pbxproj").is_file())
        recorded = json.loads((private / "recorded-trees.json").read_text())
        self.assertEqual(upload.call_args.args[:2], (image, recorded["steps"][0]["screenshot"]))
        self.assertEqual(sorted(path.name for path in app.iterdir()), ["private", "src"])
        self.assertFalse((app / "src/NashiGenerated.xcodeproj").exists())
        # A second job takes the scenario that the first one kept.
        again, sent, _ = self.record(daemon, {"app": "own"})
        self.assertTrue(again["ok"], again)

    def test_a_private_description_that_cannot_be_read_says_why_only_in_private(self):
        daemon = load("unreadable_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root)
        text = (app / "src/project.yml").read_text().replace("path: LocalKit", "path: SecretKit")
        (app / "src/project.yml").write_text("moonlitMarch: 1\n" + text)
        result, sent, _ = self.record(daemon, {"app": "own"})
        self.assertEqual((result["ok"], result["error"]), (False,
                         "the scenario of a private app failed; why is in apps/own/private/oracle-error.txt"))
        self.assertEqual(sent, {})
        self.assertIn("SecretKit", (app / "private/oracle-error.txt").read_text())
        self.assertIn("moonlitMarch", (app / "private/xcodegen.log").read_text())
        self.assertFalse((app / "private/scenario.json").exists())

    def test_the_report_of_a_private_app_names_only_the_private_file(self):
        daemon = load("report_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root)
        shown = ('Failed step: launch\nLabels of the last tree the app showed:\n  "%s"\n\nApp state: launch\n'
                 'LaunchDemo: %s\nTests.swift:1: error: %s' % SECRETS[:3])
        result, _, _ = self.record(daemon, {"app": "own"}, status=4, error=shown)
        self.assertEqual((app / "private/oracle-error.txt").read_text(), shown + "\n")
        recording = runpy.run_path(str(ROOT / "harness/app-recording"))
        said = json.dumps(dict(result, id="test", kind="app-scenario")).encode()
        with patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], 4, said, b"")), \
                self.assertRaises(recording["Invalid"]) as refused:
            recording["ask"]([], "app-scenario")
        self.assertEqual(recording["clipped"](str(refused.exception)),
                         "the oracle daemon refused the app-scenario request (exit 4): "
                         "the scenario of a private app failed; why is in apps/own/private/oracle-error.txt")

    def test_a_public_app_without_a_scenario_keeps_it_only_after_a_recording(self):
        daemon = load("public_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root, private=False)
        result, _, _ = self.record(daemon, {"app": "own"}, status=4)
        self.assertEqual(result["exit"], 4, result)
        self.assertFalse((app / "scenario.json").exists())
        result, sent, _ = self.record(daemon, {"app": "own"})
        self.assertEqual((result["ok"], result["missing_files"]), (True, ["Art/Built"]), result)
        self.assertEqual(sent["apps/own/scenario.json"], (app / "scenario.json").read_bytes())
        self.assertTrue((app / "fixtures").is_dir())
        self.assertFalse((app / "private").exists())

    def test_launch_arguments_are_strings_and_reach_the_mac_and_the_replay(self):
        self.assertEqual(load_names(), (app_scenario.DESCRIPTION, app_scenario.GENERATED_PROJECT))
        manifest, _ = app_scenario.manifest(DEMO)
        self.assertEqual((manifest["project"], manifest["arguments"]), ("project.yml", ["--demo-evening"]))
        for invalid in ("-a", [1], [""], ["a\0"], ["a"] * 65):
            with self.subTest(invalid=invalid):
                (self.root / "scenario.json").write_text(json.dumps(dict(manifest, arguments=invalid)))
                with self.assertRaisesRegex(ValueError, "launch arguments"):
                    app_scenario.manifest(self.root)
        swift = (ROOT / "oracle/OracleHost/Sources/AppScenario/ScenarioTests.swift").read_text()
        self.assertIn("+ (manifest.arguments ?? [])", swift)
        with patch.object(app_scenario.run, "empty_directory"), patch.object(app_scenario.shutil, "copytree"), \
                patch.object(app_scenario.run, "swiftc", return_value=(0, "")), \
                patch.object(app_scenario.run, "swift_sources", return_value=[]), \
                patch.object(app_scenario.run, "public_class_names", return_value=[]), \
                patch.object(app_scenario, "project_for", side_effect=OSError("stop")) as built, \
                self.assertRaisesRegex(OSError, "stop"):
            (self.root / "Tests/Demo").mkdir(parents=True)
            shutil.copy(DEMO / "scenario.json", self.root / "Tests/Demo")
            shutil.copytree(DEMO / "fixtures", self.root / "Tests/Demo/fixtures")
            work = self.root / "work"
            work.mkdir()
            app_scenario.execute(self.root, work, None, {}, source_directory="Tests/Demo")
        self.assertEqual(built.call_args.args[0], work / "src/NashiGenerated.xcodeproj")


def give_project_directory(root, relative):
    pins = json.loads((root / "apps/PINS.json").read_text())
    pins["apps"][0]["project_directory"] = relative
    (root / "apps/PINS.json").write_text(json.dumps(pins))


def nested_app(root, name="own"):
    """A described app whose description is in src/ios and names a file beside that directory."""
    app = described_app(root, name)
    (app / "src").rename(app / "ios")
    (app / "src/Shared").mkdir(parents=True)
    (app / "ios").rename(app / "src/ios")
    (app / "src/Shared/Beside.swift").write_text("let beside = 1\n")
    text = (app / "src/ios/project.yml").read_text().replace("- Sources", "- Sources\n      - ../Shared")
    (app / "src/ios/project.yml").write_text(text)
    give_project_directory(root, "ios")
    return app


class ProjectDirectoryTests(unittest.TestCase):
    """An app whose project is not at the top of its clone (tools/clone-apps, `project_directory`)."""

    setUp = DescribedAppTests.setUp
    read = DescribedAppTests.read
    record = DescribedAppTests.record

    def sources(self, out, relative):
        objects = plistlib.loads((out / relative).read_bytes())["objects"]
        return sorted(o["path"] for o in objects.values() if o.get("sourceTree") == "SOURCE_ROOT" and "path" in o)

    def test_the_generator_reads_the_directory_and_files_beside_it_but_none_beyond_the_clone(self):
        app = nested_app(self.root)
        done, out = self.read(app / "src", "--directory", "ios")
        self.assertEqual(done.returncode, 0, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual((report["project"], report["target"], report["files"]),
                         ("project.yml", "LaunchDemo",
                          ["ios/Generated/Info.plist", "ios/NashiGenerated.xcodeproj/project.pbxproj"]))
        self.assertEqual(self.sources(out, "ios/NashiGenerated.xcodeproj/project.pbxproj"),
                         ["../Shared/Beside.swift", "Sources/main.swift"])
        (app / "elsewhere").mkdir()
        (app / "elsewhere/a.swift").write_text("")
        text = (app / "src/ios/project.yml").read_text().replace("- ../Shared", "- ../../elsewhere")
        (app / "src/ios/project.yml").write_text(text)
        done, out = self.read(app / "src", "--directory", "ios")
        self.assertEqual(done.returncode, 1, done.stdout)
        self.assertIn("outside the source directory", done.stderr)
        self.assertFalse(out.exists())
        for directory in ("..", "../elsewhere", "absent"):
            with self.subTest(directory):
                done, out = self.read(app / "src", "--directory", directory)
                self.assertEqual(done.returncode, 1, done.stdout)
                self.assertFalse(out.exists())

    def test_the_recording_of_an_app_in_a_subdirectory_sends_the_whole_clone(self):
        daemon = load("nested_daemon", ROOT / "harness/oracle-daemon")
        app = nested_app(self.root)
        result, sent, _ = self.record(daemon, {"app": "own"})
        self.assertTrue(result["ok"], result)
        for name in ("Shared/Beside.swift", "ios/project.yml", "ios/Generated/Info.plist",
                     "ios/NashiGenerated.xcodeproj/project.pbxproj"):
            self.assertIn("apps/own/src/" + name, sent)
        self.assertTrue(sent["command"].endswith("--app own --private --project-directory ios"), sent["command"])
        self.assertTrue((app / "private/xcodegen/ios/NashiGenerated.xcodeproj/project.pbxproj").is_file())
        self.assertEqual(json.loads((app / "private/scenario.json").read_text())["project"], "project.yml")

    def test_a_project_directory_that_leaves_the_clone_records_nothing(self):
        daemon = load("leaving_daemon", ROOT / "harness/oracle-daemon")
        app = described_app(self.root)
        shutil.copytree(app / "src", self.root / "beyond")
        (app / "src/out").symlink_to(self.root / "beyond")
        give_project_directory(self.root, "out")
        result, sent, _ = self.record(daemon, {"app": "own"})
        self.assertEqual((result["ok"], sent), (False, {}), result)
        self.assertIn("leads out of the clone", (app / "private/oracle-error.txt").read_text())

    def test_the_mac_builds_the_project_in_the_directory(self):
        work = self.root / "work"
        (self.root / "Tests/Demo").mkdir(parents=True)
        shutil.copy(DEMO / "scenario.json", self.root / "Tests/Demo")
        shutil.copytree(DEMO / "fixtures", self.root / "Tests/Demo/fixtures")
        work.mkdir()
        with patch.object(app_scenario.run, "empty_directory"), patch.object(app_scenario.shutil, "copytree"), \
                patch.object(app_scenario.run, "swiftc", return_value=(0, "")), \
                patch.object(app_scenario.run, "swift_sources", return_value=[]), \
                patch.object(app_scenario.run, "public_class_names", return_value=[]), \
                patch.object(app_scenario, "project_for", side_effect=OSError("stop")) as built:
            with self.assertRaisesRegex(OSError, "stop"):
                app_scenario.execute(self.root, work, None, {}, source_directory="Tests/Demo", project_directory="ios")
            self.assertEqual(built.call_args.args[0], work / "src/ios/NashiGenerated.xcodeproj")
            for leaving in ("..", "ios/..", "/ios", ".git"):
                with self.subTest(leaving), self.assertRaisesRegex(ValueError, "invalid project directory"):
                    app_scenario.execute(self.root, work, None, {}, source_directory="Tests/Demo",
                                         project_directory=leaving)
            self.assertEqual(built.call_count, 1)
        with patch.object(app_scenario, "execute", side_effect=app_scenario.run.Stop(3, "stop")) as execute, \
                patch.object(app_scenario.run, "load_pin", return_value=({}, "env")), \
                patch.object(app_scenario.run, "environment_differences", return_value=[]), \
                redirect_stdout(io.StringIO()):
            app_scenario.main(["--root", str(self.root), "--work", str(work), "--app", "own",
                               "--project-directory", "ios"])
        self.assertEqual(execute.call_args.kwargs["project_directory"], "ios")


class PrivateAppTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)

    def replay(self, tree, build="exit 0", ran=":"):
        """tools/app-scenario on the app "own" below self.root, with a stand-in for nashi."""
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        (self.root / "actual.json").write_text(json.dumps(tree))
        nashi = self.root / "nashi"
        nashi.write_text(f"""#!/bin/sh
if [ $1 = build ]; then {build}; fi
if [ $1 = tree ]; then cat '{self.root / "actual.json"}'; fi
if [ $1 = run ]; then
  {ran}
  id={'a' * 32}; mkdir -p .nashi/sessions/$id
  echo "Own: Moonlit March" > .nashi/sessions/$id/output.log
  sleep {HANG_LIMIT} >/dev/null 2>&1 & echo $! > .nashi/sessions/$id/pid
  echo "{{\\"session\\": \\"$id\\"}}"
fi
""")
        nashi.chmod(0o755)
        replay = runner["replay"]
        with patch.dict(runner["main"].__globals__, {
                "APPS_ROOT": self.root,
                "replay": lambda *args, **kwargs: replay(*args, nashi=nashi, **kwargs)}), \
                patch.object(sys, "argv", ["app-scenario", "own"]), \
                redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()) as error:
            status = runner["main"]()
        return status, out.getvalue(), error.getvalue()

    def test_a_replay_builds_and_runs_the_project_directory(self):
        app, report = private_app_of(self.root)
        (app / "src/ios").mkdir()
        built = self.root / "built"
        record = f"echo $2 >> '{built}'"
        tree = report["steps"][0]["tree"]
        for relative, source in ((None, app / "src"), ("ios", app / "src/ios")):
            with self.subTest(relative=relative):
                if relative:
                    give_project_directory(self.root, relative)
                built.unlink(missing_ok=True)
                self.replay(tree, build=record, ran=record)
                self.assertEqual(built.read_text().split(), [str(source), str(source)])
        (app / "src/out").symlink_to(self.root)
        give_project_directory(self.root, "out")
        built.unlink()
        status, _, _ = self.replay(tree, build=record, ran=record)
        self.assertEqual((status, built.exists()), (1, False))
        self.assertIn("leads out of the clone", (app / "private/replay.log").read_text())

    def assert_no_text_of_the_app(self, *texts):
        for secret in SECRETS:
            for text in texts:
                self.assertNotIn(secret, text)

    def test_a_private_replay_reads_private_and_reports_only_step_class_and_numbers(self):
        app, report = private_app_of(self.root)
        status, out, error = self.replay(report["steps"][0]["tree"])
        self.assertEqual(status, 1, out + error)
        self.assertEqual(out.splitlines(), ["step 0: FAIL: logs: expected 1 lines, got 1; first differing at [0]"])
        self.assert_no_text_of_the_app(out, error)
        actual = copy.deepcopy(report["steps"][0]["tree"])
        actual["children"][0]["text"]["string"] = actual["children"][0]["accessibility"]["label"] = "Moonlit March"
        actual["children"][1]["alpha"] = 0.5
        status, out, error = self.replay(actual)
        self.assertEqual(status, 1, out + error)
        self.assertRegex(out, r'step 0: FAIL: tree\[0\] UIWindow\.children\[0\] UILabel\.accessibility\.label: '
                              r'expected "<text \d+>", got "<text \d+>"\n')
        self.assertIn("tree[0] UIWindow.children[1] <app class", out)
        self.assertIn(".alpha: expected 1, got 0.5\n", out)
        self.assert_no_text_of_the_app(out, error)
        log = (app / "private/replay.log").read_text()
        for secret in ("Moonlit March", "Bedtime Waltz"):
            self.assertIn(secret, log)

    def test_the_launch_arguments_of_a_scenario_are_replayed(self):
        app, report = private_app_of(self.root, marked=False)
        data = (app / "scenario.json").read_bytes()
        changed = json.dumps(dict(json.loads(data), arguments=["--demo", "two words"])).encode()
        (app / "scenario.json").write_bytes(changed)
        report["scenario_sha256"] = app_scenario.run.sha256(changed)
        (app / "recorded-trees.json").write_text(json.dumps(report))
        said = self.root / "arguments"
        self.replay(report["steps"][0]["tree"], ran=f"printf '%s\\n' \"$@\" > '{said}'")
        self.assertIn("--arg=--demo\n--arg=two words\n", said.read_text())

    def test_a_private_build_failure_keeps_its_diagnostics_in_private(self):
        app, report = private_app_of(self.root)
        status, out, error = self.replay(report["steps"][0]["tree"],
                                         build="echo 'MyPlayerView.swift: error: Sunrise Lullaby' >&2; exit 3")
        self.assertEqual((status, out), (1, ""))
        self.assertEqual(error, "app-scenario: failed (ValueError); see apps/own/private/replay.log\n")
        self.assertIn("MyPlayerView.swift: error: Sunrise Lullaby", (app / "private/replay.log").read_text())

    def test_an_unmarked_app_is_replayed_as_before(self):
        app, report = private_app_of(self.root, marked=False)
        status, out, error = self.replay(report["steps"][0]["tree"])
        self.assertEqual(status, 1, error)
        self.assertEqual(out, "hum-along: FAIL: logs: expected ['Own: Bedtime Waltz'], got ['Own: Moonlit March']\n")
        self.assertFalse((app / "private/replay.log").exists())

    def test_a_link_in_the_place_of_private_files_is_not_followed(self):
        app, report = private_app_of(self.root)
        outside = self.root / "outside"
        outside.write_text("kept")
        (app / "private/replay.log").symlink_to(outside)
        status, out, error = self.replay(report["steps"][0]["tree"])
        self.assertEqual((status, out, outside.read_text()), (1, "", "kept"), error)
        self.assert_no_text_of_the_app(error)
        (app / "private").rename(self.root / "elsewhere")
        (app / "private").symlink_to(self.root / "elsewhere")
        status, out, error = self.replay(report["steps"][0]["tree"])
        self.assertEqual((status, out), (1, ""))
        self.assertIn("private: expected a directory", error)
        daemon = load("private_link_daemon", ROOT / "harness/oracle-daemon")
        with patch.object(daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(daemon, "remote_raw") as remote:
            result = daemon.job_app_scenario({"id": "test", "probes": [], "app": "own"})
        self.assertEqual((result["exit"], result["error"]), (4, "apps/own/private must be a directory"))
        remote.assert_not_called()

    def job(self, daemon, app, outputs):
        (app / "src/App.swift").write_text("")
        synced_paths = []

        def snapshot(run, worktree, archive_path, synced):
            synced_paths.extend(synced[-3:])
            path = synced[-2]
            with tarfile.open(archive_path, "w") as archive:
                archive.add(self.root / path, arcname=path)
            return {path: app_scenario.run.sha256((self.root / path).read_bytes()), "oracle/ORACLE_ENV.json": "env"}

        job = {"id": "test", "kind": "app-scenario", "probes": [], "app": "own"}
        with patch.object(daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                patch.object(daemon, "remote_raw", side_effect=[(0, b"", ""), (0, b"", ""), outputs]) as remote:
            result = daemon.job_app_scenario(job)
        return result, synced_paths, remote.call_args.args[0]

    def test_the_oracle_writes_a_private_recording_and_returns_no_text(self):
        daemon = load("private_daemon", ROOT / "harness/oracle-daemon")
        app, report = private_app_of(self.root)
        report["oracle_env_sha256"] = "env"
        (app / "private/oracle-error.txt").write_text("an earlier job's")
        (app / "private/recorded-trees.json").unlink()
        result, synced, command = self.job(daemon, app, (0, json.dumps(report).encode(), ""))
        self.assertEqual(synced, ["apps/own/src", "apps/own/private/scenario.json", "apps/own/private/fixtures"])
        self.assertTrue(command.endswith("--app own --private"), command)
        self.assertEqual((result["ok"], result["steps"], result["private_recording"]),
                         (True, 1, "apps/own/private/recorded-trees.json"), result)
        self.assert_no_text_of_the_app(json.dumps(result))
        self.assertEqual(json.loads((app / "private/recorded-trees.json").read_text()),
                         dict(report, id="test", kind="app-scenario"))
        self.assertFalse((app / "private/oracle-error.txt").exists())
        self.assertFalse((app / "recorded-trees.json").exists())

    def test_a_private_oracle_failure_keeps_its_diagnostics_in_private(self):
        daemon = load("private_failure_daemon", ROOT / "harness/oracle-daemon")
        app, report = private_app_of(self.root)
        recorded = (app / "private/recorded-trees.json").read_bytes()
        failure = {"result": 1, "exit": 3, "ok": False, "error": "crash after Sunrise Lullaby"}
        for outputs, status in (((3, json.dumps(failure).encode(), ""), 3), ((0, b"Moonlit March", ""), 4)):
            result, _, _ = self.job(daemon, app, outputs)
            self.assertEqual((result["ok"], result["exit"], result["error"]), (False, status,
                             "the scenario of a private app failed; why is in apps/own/private/oracle-error.txt"))
        self.assertEqual((app / "private/recorded-trees.json").read_bytes(), recorded)
        self.assertIn("the app-scenario report is not JSON", (app / "private/oracle-error.txt").read_text())

    def test_the_mac_reads_a_private_scenario_beside_the_source(self):
        app, _ = private_app_of(self.root)
        with patch.object(app_scenario.run, "empty_directory"), \
                patch.object(app_scenario.shutil, "copytree", side_effect=OSError("stop")) as copy_source, \
                self.assertRaisesRegex(OSError, "stop"):
            app_scenario.execute(self.root, self.root / "work", "own", {}, private=True)
        self.assertEqual(copy_source.call_args.args[0], app / "src")
        with patch.object(app_scenario, "execute", side_effect=app_scenario.run.Stop(3, "stop")) as execute, \
                patch.object(app_scenario.run, "load_pin", return_value=({}, "env")), \
                patch.object(app_scenario.run, "environment_differences", return_value=[]), \
                redirect_stdout(io.StringIO()):
            app_scenario.main(["--root", str(self.root), "--work", str(self.root / "work"), "--app", "own", "--private"])
        self.assertIs(execute.call_args.kwargs["private"], True)

    def test_app_launch_does_not_take_a_private_app(self):
        daemon = load("private_launch_daemon", ROOT / "harness/oracle-daemon")
        private_app_of(self.root)
        with patch.object(daemon, "asking_worktree", return_value=str(self.root)), \
                patch.object(daemon, "snapshot") as snapshot:
            result = daemon.job_app_launch({"probes": [], "source_dir": "apps/own/src"})
        self.assertEqual((result["exit"], result["error"]), (2, "app-launch does not take a private app"))
        snapshot.assert_not_called()


DEVICE_STEPS = [{"id": "allow", "action": "permission", "service": "notifications", "answer": "grant"},
                {"id": "turn", "action": "rotate", "orientation": "landscape"},
                {"id": "turn-back", "action": "rotate", "orientation": "portrait"},
                {"id": "refuse", "action": "permission", "service": "notifications", "answer": "deny"}]


class DeviceStepTests(unittest.TestCase):
    def manifest(self, *steps):
        wait = {"snapshot": {"fixtures": [], "changed": False}}
        document = {"version": 1, "project": "project.yml", "target": "Own", "fixtures": [],
                    "steps": [{"wait": wait, **step} for step in ({"id": "launch", "action": "launch"}, *steps)]}
        with tempfile.TemporaryDirectory() as directory:
            (Path(directory) / "scenario.json").write_text(json.dumps(document))
            return app_scenario.manifest(Path(directory))[0]

    def test_a_scenario_turns_the_device_and_answers_a_permission_at_any_step(self):
        read = self.manifest(*DEVICE_STEPS)
        self.assertEqual([step["action"] for step in read["steps"]],
                         ["launch", "permission", "rotate", "rotate", "permission"])

    def test_a_permission_step_while_the_device_is_on_its_side_is_refused_with_the_reason(self):
        allow, turn, back = DEVICE_STEPS[:3]
        reason = ("^invalid scenario permission step while the device is on its side: a tap on the right button "
                  "of the system's alert reaches the other one, so rotate to portrait first$")
        tap = {"id": "tap", "action": "tap", "point": [0.5, 0.5]}
        for name, steps in (("at once", (turn, allow)), ("after another step", (turn, tap, allow))):
            with self.subTest(name), self.assertRaisesRegex(ValueError, reason):
                self.manifest(*steps)
        self.assertEqual(len(self.manifest(turn, back, allow)["steps"]), 4)

    def test_a_device_step_with_other_values_or_fields_is_refused(self):
        allow, turn = DEVICE_STEPS[0], DEVICE_STEPS[1]
        for name, step, said in (
                ("orientation", dict(turn, orientation="upside-down"), "rotate orientation"),
                ("no orientation", {"id": "turn", "action": "rotate"}, "rotate orientation"),
                ("service", dict(allow, service="camera"), "permission service"),
                ("answer", dict(allow, answer="reset"), "permission answer"),
                ("no answer", {k: v for k, v in allow.items() if k != "answer"}, "permission answer"),
                ("target", dict(turn, point=[0.5, 0.5]), "step fields"),
                ("foreign field", dict(turn, answer="grant"), "step fields")):
            with self.subTest(name), self.assertRaisesRegex(ValueError, "invalid scenario " + said):
                self.manifest(step)
        with self.assertRaisesRegex(ValueError, "invalid scenario action"):
            wait = {"snapshot": {"fixtures": [], "changed": False}}
            with tempfile.TemporaryDirectory() as directory:
                (Path(directory) / "scenario.json").write_text(json.dumps({
                    "version": 1, "project": "project.yml", "target": "Own", "fixtures": [],
                    "steps": [{**turn, "wait": wait}]}))
                app_scenario.manifest(Path(directory))

    def replay(self, command, private=None):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        tree = runner["compare"].loads(json.dumps(snapshot_node("UIWindow", [])))
        steps = [{"id": "launch", "action": "launch", "wait": {}},
                 *[{**step, "wait": {}} for step in DEVICE_STEPS]]
        records = [{"tree": tree} for _ in steps]
        records[0]["waitHeldAtFirstReading"] = True
        with patch.dict(runner["replay_steps"].__globals__, {"capture": Mock(return_value=(tree, True))}), \
                redirect_stdout(io.StringIO()) as output:
            status = runner["replay_steps"](command, steps, records, private=private)
        return status, output.getvalue()

    def test_the_replay_turns_the_session_and_answers_through_nashi(self):
        command = Mock()
        status, output = self.replay(command)
        self.assertEqual(status, 0, output)
        self.assertEqual(command.call_args_list, [
            unittest.mock.call("permission", "notifications", "grant"),
            unittest.mock.call("set", "orientation", "landscape"),
            unittest.mock.call("set", "orientation", "portrait"),
            unittest.mock.call("permission", "notifications", "deny")])

    def test_a_device_step_that_nashi_refuses_ends_the_replay_by_its_name(self):
        command = Mock(side_effect=[None, ValueError("nashi permission failed (exit 2)")])
        with self.assertRaisesRegex(ValueError, r"^turn: nashi permission failed \(exit 2\)$"):
            self.replay(command)
        self.assertEqual(command.call_count, 2)

    def test_a_private_device_step_that_fails_names_only_the_step_number(self):
        private = Mock(where="apps/own/private/replay.log")
        private.mask.side_effect = lambda value: value
        with self.assertRaises(ValueError) as raised:
            self.replay(Mock(side_effect=ValueError("Sunrise Lullaby")), private=private)
        self.assertEqual(str(raised.exception),
                         "step 1: the permission step failed (ValueError); see apps/own/private/replay.log")
        private.keep.assert_called_once_with("step 1: Sunrise Lullaby")


class PressStepTests(unittest.TestCase):
    PRESS = {"id": "hold", "action": "press", "point": [0.5, 0.25], "duration": 1.5}

    def manifest(self, step):
        return DeviceStepTests.manifest(self, step)["steps"][1]

    def test_a_press_names_its_place_as_a_tap_does_and_a_duration(self):
        for target in ({"point": [0.5, 0.25]}, {"element": {"type": "button", "label": "Hold"}},
                       {"coordinate": [{"width": [1, 2], "height": [1, 2], "region": [0, 0, 1, 1]}]}):
            for duration in (0.5, 1, 3):
                with self.subTest(target=target, duration=duration):
                    step = {"id": "hold", "action": "press", "duration": duration, **target}
                    self.assertEqual(self.manifest(step)["duration"], duration)

    def test_a_duration_outside_the_bounds_or_elsewhere_is_refused(self):
        for duration in (0.49, 3.01, 0, -1, True, "1", None, float("nan"), float("inf")):
            with self.subTest(duration), self.assertRaisesRegex(ValueError, "press duration|scenario"):
                self.manifest(dict(self.PRESS, duration=duration))
        for name, step, said in (
                ("no duration", {k: v for k, v in self.PRESS.items() if k != "duration"}, "press duration"),
                ("no target", {"id": "hold", "action": "press", "duration": 1}, "action target"),
                ("tap", dict(self.PRESS, action="tap"), "step fields")):
            with self.subTest(name), self.assertRaisesRegex(ValueError, said):
                self.manifest(step)

    def test_the_replay_holds_the_finger_for_the_duration(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        tree = runner["compare"].loads(json.dumps(snapshot_node("UIWindow", [])))
        steps = [{"id": "launch", "action": "launch", "wait": {}}, {**self.PRESS, "wait": {}},
                 {"id": "tap", "action": "tap", "point": [0.5, 0.25], "wait": {}}]
        records = [{"tree": tree} for _ in steps]
        records[0]["waitHeldAtFirstReading"] = True
        command = Mock()
        with patch.dict(runner["replay_steps"].__globals__, {"capture": Mock(return_value=(tree, True))}), \
                redirect_stdout(io.StringIO()):
            self.assertEqual(runner["replay_steps"](command, steps, records), 0)
        x, y = command.call_args_list[0].args[1].split(",")
        self.assertEqual(command.call_args_list, [unittest.mock.call("tap", f"{x},{y}", "--long", "1.5"),
                                                  unittest.mock.call("tap", f"{x},{y}")])


class SwipeStepTests(unittest.TestCase):
    SWIPE = {"id": "drag", "action": "swipe", "point": [0.5, 0.75], "by": [0, -300]}

    def manifest(self, *steps):
        return DeviceStepTests.manifest(self, *steps)["steps"][-1]

    def test_a_swipe_names_its_place_as_a_tap_does_and_an_offset(self):
        for target in ({"point": [0.5, 0.75]}, {"element": {"type": "button", "label": "Drag"}},
                       {"coordinate": [{"width": [1, 2], "height": [1, 2], "region": [0, 0, 1, 1]}]}):
            for by in ([0, -300], [20, 0], [-12, 16], [0, 218]):
                with self.subTest(target=target, by=by):
                    self.assertEqual(self.manifest({"id": "drag", "action": "swipe", "by": by, **target})["by"], by)

    def test_a_drag_shorter_than_20_points_is_refused(self):
        for by in ([19, 0], [0, -19], [0, 0], [14, 14]):
            with self.subTest(by=by), self.assertRaisesRegex(ValueError, "swipe shorter than 20 points"):
                self.manifest(dict(self.SWIPE, by=by))

    def test_a_drag_that_leaves_the_window_is_refused(self):
        # From (201, 655.5) on the window of 402 by 874, and from a place only the run knows.
        element = {"type": "button", "label": "Drag"}
        for by in ([201, 0], [-202, 0], [0, 219], [0, -656], [10 ** 400, 0]):
            with self.subTest(by=by), self.assertRaisesRegex(ValueError, "swipe leaves the window"):
                self.manifest(dict(self.SWIPE, by=by))
        for by in ([402, 0], [0, -874]):
            with self.subTest(by=by), self.assertRaisesRegex(ValueError, "swipe leaves the window"):
                self.manifest({"id": "drag", "action": "swipe", "element": element, "by": by})
        # On its side the window is 874 by 402.
        turn = {"id": "turn", "action": "rotate", "orientation": "landscape"}
        across = {"id": "drag", "action": "swipe", "element": element, "by": [500, 0]}
        self.assertEqual(self.manifest(turn, across)["by"], [500, 0])
        with self.assertRaisesRegex(ValueError, "swipe leaves the window"):
            self.manifest(turn, dict(across, by=[0, 500]))

    def test_other_offsets_and_unknown_fields_are_refused(self):
        for by in (None, 300, [300], [0, 30, 0], [0, 30.0], [0, True], ["0", 30], [0, float("nan")]):
            with self.subTest(by=by), self.assertRaisesRegex(ValueError, "swipe offset|scenario"):
                self.manifest(dict(self.SWIPE, by=by))
        for name, step, said in (
                ("no offset", {k: v for k, v in self.SWIPE.items() if k != "by"}, "swipe offset"),
                ("no target", {"id": "drag", "action": "swipe", "by": [0, 30]}, "action target"),
                ("duration", dict(self.SWIPE, duration=1), "step fields"),
                ("velocity", dict(self.SWIPE, velocity=100), "step fields"),
                ("tap", dict(self.SWIPE, action="tap"), "step fields")):
            with self.subTest(name), self.assertRaisesRegex(ValueError, said):
                self.manifest(step)

    def replay(self, step, after):
        """Replays `step` on a session whose content follows the drags the replay makes, against a
        recording whose content went `after` points down."""
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))

        def tree(y):
            window = snapshot_node("UIWindow", [snapshot_node("UIView", [])])
            window["frame"] = window["rootFrame"] = [0, 0, 402, 874]
            window["children"][0]["frame"] = window["children"][0]["rootFrame"] = [0, float(y), 100, 100]
            return runner["compare"].loads(json.dumps(window))

        position, calls = [400.0], []

        def command(*arguments):
            calls.append(arguments)
            (x0, y0), (x1, y1) = (map(float, point.split(",")) for point in arguments[1:3])
            position[0] += y1 - y0

        def capture(*_):
            return tree(position[0]), True

        steps = [{"id": "launch", "action": "launch", "wait": {}}, {**step, "wait": {}}]
        records = [{"tree": tree(400), "waitHeldAtFirstReading": True}, {"tree": tree(400 + after)}]
        with patch.dict(runner["replay_steps"].__globals__, {"capture": capture}), \
                redirect_stdout(io.StringIO()):
            return runner["replay_steps"](command, steps, records), calls

    def test_the_replay_ends_where_the_recording_did(self):
        status, calls = self.replay(self.SWIPE, -300)
        self.assertEqual(status, 0)
        # 300 points at 200 a second, and the rest of half a second.
        self.assertEqual(calls, [("swipe", "201.0,655.5", "201.0,355.5", "--duration", "1.5", "--hold", "0.5")])
        self.assertEqual(self.replay(self.SWIPE, -290)[0], 1)

    def test_the_replay_refuses_a_drag_that_leaves_the_window(self):
        step = {"id": "drag", "action": "swipe", "coordinate": [
            {"width": [1, 200], "height": [1, 200], "region": [0, 0, 1, 1]}], "by": [0, -500]}
        with self.assertRaisesRegex(ValueError, "drag: the swipe leaves the window"):
            self.replay(step, 0)

    def test_the_runner_drags_at_the_replays_speed_and_rests_as_long(self):
        swift = (ROOT / "oracle/OracleHost/Sources/AppScenario/ScenarioTests.swift").read_text()
        # Points a second at the pinned device's 3 pixels a point.
        self.assertIn("XCUIGestureVelocity(rawValue: %d)" % (app_scenario.SWIPE_SPEED * 3), swift)
        self.assertIn("thenHoldForDuration: %s)" % app_scenario.SWIPE_REST, swift)
        self.assertIn('case "tap", "press", "swipe", "type":', swift)

    def test_the_apps_scenario_passes_the_check(self):
        steps = app_scenario.manifest(ROOT / "Tests/SwipeApp")[0]["steps"]
        self.assertEqual([step["action"] for step in steps],
                         ["launch", "swipe", "swipe", "tap", "swipe", "swipe", "swipe", "swipe", "swipe"])


class FailureHeadTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.exchange = Path(temporary.name)

    def sample(self, serial, *children):
        root = snapshot_node("UIWindow", list(children))
        (self.exchange / ("sample-tree-%d.json" % serial)).write_text(json.dumps({
            "schema": app_scenario.run.RESULT_SCHEMA, "probe": "App/Scenario/Step", "screenshots": [],
            "records": [{"kind": "snapshot", "key": "tree", "value": root}]}))

    def label(self, text, **members):
        return dict(snapshot_node("UILabel", []), text={"string": text}, **members)

    def test_the_head_names_the_step_and_the_labels_of_the_last_tree(self):
        (self.exchange / "app-state.txt").write_text("allow: runningForeground (4)\n")
        self.sample(9, self.label("An earlier screen"))
        self.sample(10, self.label("Not answered"), self.label("Upright"), self.label("Upright"),
                    self.label("Unseen", isHidden=True),
                    self.label("drawn", accessibility={"label": "Spoken"}),
                    dict(snapshot_node("UIView", []), accessibilityElements=[{"label": "Element"}]))
        self.assertEqual(app_scenario.failure_header(self.exchange),
                         'Failed step: allow\nLabels of the last tree the app showed:\n'
                         '  "Not answered"\n  "Upright"\n  "Spoken"\n  "Element"\n\n')

    def test_a_long_screen_is_bounded_and_a_missing_one_is_said(self):
        self.assertEqual(app_scenario.failure_header(self.exchange), "")
        (self.exchange / "app-state.txt").write_text("launch: notRunning (1)\n")
        self.assertIn("\n  (no tree recorded)\n\n", app_scenario.failure_header(self.exchange))
        self.sample(0)
        self.assertIn("\n  (none)\n\n", app_scenario.failure_header(self.exchange))
        self.sample(1, *[self.label("x" * 500 + str(index)) for index in range(3)],
                    *[self.label("row %d" % index) for index in range(60)])
        head = app_scenario.failure_header(self.exchange)
        self.assertIn('  "%s"\n' % ("x" * 100), head)
        self.assertNotIn("x" * 101, head)
        self.assertIn('  "row 36"\n  [23 more]\n\n', head)
        self.assertNotIn('"row 37"', head)
        (self.exchange / "sample-tree-2.json").write_text("{")
        self.assertIn("(could not read diagnostic: ", app_scenario.failure_header(self.exchange))

    def test_lines_of_no_error_do_not_push_the_cause_out_of_what_the_mac_keeps(self):
        cause = "Tests.swift:1: error: allow: the alert is still there"
        noise = "2026 app[1] query finished, error: (null)\n" * 900
        both = "note error: (null), then error: a real one"
        with patch.object(app_scenario.run, "tool", return_value=(1, noise + cause + "\n" + noise + both, "")):
            with self.assertRaises(app_scenario.run.Stop) as failure:
                app_scenario.command(["xcodebuild"])
        self.assertEqual(failure.exception.message, "xcodebuild failed (1):\n%s\n%s" % (cause, both))


class ScenarioTests(unittest.TestCase):
    def compare_replay(self, expected, actual):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        parse = runner["compare"].loads
        expected, actual = (parse(json.dumps(tree)) for tree in (expected, actual))
        step = {"id": "launch", "action": "launch", "wait": {}}
        with patch.dict(runner["replay_steps"].__globals__, {"capture": Mock(return_value=(actual, True))}), \
                redirect_stdout(io.StringIO()) as output:
            result = runner["replay_steps"](Mock(), [step], [{"tree": expected, "waitHeldAtFirstReading": True}])
        return result, output.getvalue()

    def test_replay_point_and_element_type_compare_cumulative_logs(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        tree = runner["compare"].loads(json.dumps(snapshot_node("UIWindow", [self.label_tree()["children"][0]])))
        steps = [{"id": "launch", "action": "launch", "wait": {}},
                 {"id": "tap", "action": "tap", "point": [0.25, 0.75], "wait": {}},
                 {"id": "type", "action": "type", "element": {"type": "staticText", "label": "Example"},
                  "text": "café", "wait": {}}]
        logs = [[], ["Scenario: hit"], ["Scenario: hit", "Scenario: café"]]
        records = [{"tree": tree, "logs": lines} for lines in logs]
        records[0]["waitHeldAtFirstReading"] = True
        for actual, expected_status in ((logs, 0), ([[], [], logs[2]], 1)):
            command = Mock()
            with patch.dict(runner["replay_steps"].__globals__, {"capture": Mock(return_value=(tree, True))}), \
                    redirect_stdout(io.StringIO()) as output:
                status = runner["replay_steps"](command, steps, records, Mock(side_effect=actual))
            self.assertEqual(status, expected_status)
            self.assertEqual(command.call_args_list, [unittest.mock.call("tap", "25.0,30.0"),
                                                       unittest.mock.call("tap", "50.0,20.0"),
                                                       unittest.mock.call("type", "--", "café")])
            self.assertEqual("tap: FAIL: logs:" in output.getvalue(), bool(expected_status))

    def test_named_source_directory_and_log_validation(self):
        request = load("source_directory_request", ROOT / "harness/oracle-request")
        daemon = load("source_directory_daemon", ROOT / "harness/oracle-daemon")
        relative = "Tests/OwnScenario"
        args = request.arguments(["--kind", "app-scenario", "--source-directory", relative])
        self.assertEqual(request.app_job_fields(args, str(ROOT)), {"worktree": str(ROOT), "source_directory": relative})
        for bad in ("Tests/../oracle", "conformance/probes", "Tests/.hidden", "/Tests/App", "Tests/App;echo"):
            with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                request.arguments(["--kind", "app-scenario", "--source-directory", bad])
            with self.assertRaises(ValueError):
                app_scenario.run.scenario_directory(None, source_directory=bad)
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            app = root / relative
            app.mkdir(parents=True)
            minimal_scenario.create(app, tap_only=True)
            manifest, data = app_scenario.manifest(app)
            path = relative + "/scenario.json"
            digest = app_scenario.run.sha256(data)
            report = {"result": 1, "exit": 0, "ok": True, "schema": app_scenario.run.RESULT_SCHEMA,
                      "scenario_sha256": digest, "oracle_env_sha256": "env", "unmatched_requests": [],
                      "steps": [{"id": "launch", "waitHeldAtFirstReading": False,
                                 "tree": snapshot_node("UIWindow", []), "logs": []},
                                {"id": "tap", "tree": snapshot_node("UIWindow", []), "logs": ["Scenario: hit"]}]}
            def snapshot(run, worktree, archive_path, synced):
                self.assertEqual(synced[-3:], (relative + "/src", path, relative + "/fixtures"))
                with tarfile.open(archive_path, "w") as archive:
                    archive.add(root / path, arcname=path)
                return {path: digest, "oracle/ORACLE_ENV.json": "env"}
            job = {"probes": [], "source_directory": relative}
            with patch.object(daemon, "asking_worktree", return_value=str(root)), \
                    patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                    patch.object(daemon, "remote_raw") as remote:
                remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
                self.assertEqual(daemon.job_app_scenario(job), report)
                self.assertTrue(remote.call_args.args[0].endswith("--source-directory " + relative))
                for bad in (None, "Scenario: hit", [42], ["other"], ["Scenario: hit\nextra"]):
                    report["steps"][1]["logs"] = bad
                    remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
                    self.assertEqual(daemon.job_app_scenario(job)["error"], "invalid logs for step tap")
                report["steps"][1]["logs"] = ["Scenario: hit"]
                for index, bad, step in ((0, None, "launch"), (0, "false", "launch"), (1, True, "tap")):
                    broken = copy.deepcopy(report)
                    if bad is None:
                        del broken["steps"][index]["waitHeldAtFirstReading"]
                    else:
                        broken["steps"][index]["waitHeldAtFirstReading"] = bad
                    remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(broken).encode(), "")]
                    self.assertEqual(daemon.job_app_scenario(job)["error"],
                                     "invalid waitHeldAtFirstReading for step " + step)
            log = app / "log.txt"
            log.write_text("other\nScenario: hit\nScenario: partial")
            self.assertEqual(app_scenario.log_lines(log, manifest["logPrefix"]), ["Scenario: hit"])
            log.unlink()
            log.symlink_to(app / "scenario.json")
            with self.assertRaisesRegex(ValueError, "regular file"):
                app_scenario.log_lines(log, manifest["logPrefix"])

    def label_tree(self, name="UILabel"):
        label = snapshot_node(name, [])
        label["text"] = {"string": "Example", "pointSize": 17.0}
        label["accessibility"] = {"label": "Example", "frame": [0, 0, 100, 40],
                                  "traits": 1, "value": None}
        return snapshot_node("UIWindow", [label])

    def test_label_frames_within_system_font_allowance_pass(self):
        expected = self.label_tree()
        actual = copy.deepcopy(expected)
        label = actual["children"][0]
        for field in ("frame", "bounds", "rootFrame"):
            label[field] = [2, -2, 105, 38]
        label["accessibility"]["frame"] = [2, -2, 105, 38]
        self.assertEqual(self.compare_replay(expected, actual), (0, "launch: PASS\n"))

    def test_label_frames_outside_system_font_allowance_fail(self):
        expected = self.label_tree()
        for field in ("frame", "bounds", "rootFrame", "accessibility.frame"):
            for index, value, recorded in ((0, 2.01, 0), (2, 105.01, 100), (3, 37.99, 40)):
                with self.subTest(field=field, index=index):
                    actual = copy.deepcopy(expected)
                    label = actual["children"][0]
                    vector = label["accessibility"]["frame"] if field == "accessibility.frame" else label[field]
                    vector[index] = value
                    self.assertEqual(self.compare_replay(expected, actual),
                                     (1, f"launch: FAIL: tree[0].children[0] UILabel.{field}[{index}]: "
                                         f"expected {recorded}, got {value}\n"))

    def test_non_label_and_textless_label_frames_remain_strict(self):
        for name in ("UIView", "UILabel"):
            with self.subTest(name=name):
                expected = self.label_tree(name)
                if name == "UILabel":
                    del expected["children"][0]["text"]
                expected["children"][0]["frame"][2] = 100.0
                actual = copy.deepcopy(expected)
                actual["children"][0]["frame"][2] = 105.0
                self.assertEqual(self.compare_replay(expected, actual),
                                 (1, "launch: FAIL: tree[0].children[0].frame[2]: expected 100.0, got 105.0\n"))

    def test_label_allowance_is_opt_in_for_app_scenarios(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        comparator = runner["compare"]
        expected = self.label_tree()
        expected["children"][0]["frame"][2] = 100.0
        actual = copy.deepcopy(expected)
        actual["children"][0]["frame"][2] = 105.0
        self.assertEqual(self.compare_replay(expected, actual), (0, "launch: PASS\n"))
        differences = []
        comparator.compare_snapshot(comparator.loads(json.dumps(expected)), comparator.loads(json.dumps(actual)),
                                    "tree", differences, comparator.absolute(comparator.Decimal("0.333333")))
        self.assertEqual(differences, ["tree[0].children[0].frame[2]: expected 100.0, got 105.0"])

    def test_label_text_and_other_fields_remain_strict(self):
        expected = self.label_tree()
        for field, key, value, diagnostic in (
                ("text", "string", "Other", 'text.string: expected "Example", got "Other"'),
                ("text", "pointSize", 17.000001, "text.pointSize: expected 17.0, got 17.000001"),
                ("layer", "bounds", [0, 0, 105.000001, 40], "layer.bounds[2]: expected 100, got 105.000001"),
                ("layer", "position", [55, 20], "layer.position[0]: expected 50, got 55"),
                ("accessibility", "label", "Other", 'accessibility.label: expected "Example", got "Other"')):
            with self.subTest(field=field, key=key):
                actual = copy.deepcopy(expected)
                actual["children"][0][field][key] = value
                self.assertEqual(self.compare_replay(expected, actual),
                                 (1, f"launch: FAIL: tree[0].children[0] UILabel.{diagnostic}\n"))

    def views(self, *names):
        children = [snapshot_node(name, []) for name in names]
        for child in children:
            child["frame"] = [0, 0, 10, 10]
        return snapshot_node("UIWindow", children)

    def test_every_difference_of_a_step_is_printed_on_its_own_line(self):
        expected = self.views("UIView")
        actual = copy.deepcopy(expected)
        actual["children"][0]["frame"] = [5, 6, 17, 10]
        self.assertEqual(self.compare_replay(expected, actual), (1, "".join(
            f"launch: FAIL: tree[0].children[0].frame[{index}]: expected {old}, got {new}\n"
            for index, old, new in ((0, 0, 5), (1, 0, 6), (2, 10, 17)))))

    def test_differing_class_sequences_do_not_hide_the_common_front(self):
        for names, got, pair in (
                (("UIView",), '["UIView"]', 'expected "UILabel", got no node'),
                (("UIView", "UIImageView", "UIView"), '["UIView", "UIImageView", "UIView"]',
                 'expected "UILabel", got "UIImageView"'),
                (("UIView", "UIImageView"), '["UIView", "UIImageView"]', 'expected "UILabel", got "UIImageView"')):
            with self.subTest(names=names):
                expected = self.views("UIView", "UILabel")
                actual = self.views(*names)
                actual["children"][0]["frame"][2] = 17
                for child in actual["children"][1:]:
                    child["frame"][2] = 99
                self.assertEqual(self.compare_replay(expected, actual), (1,
                    f'launch: FAIL: tree[0].children: expected nodes ["UIView", "UILabel"], got {got}; first differing at [1]: {pair}\n'
                    "launch: FAIL: tree[0].children[0].frame[2]: expected 10, got 17\n"))

    def test_a_late_class_difference_in_a_long_list_is_named(self):
        expected = self.views(*["UIView"] * 30)
        for actual, pair in (
                (self.views(*["UIView"] * 25, "UIImageView", *["UIView"] * 4), 'expected "UIView", got "UIImageView"'),
                (self.views(*["UIView"] * 31), 'expected no node, got "UIView"')):
            index = 25 if len(actual["children"]) == 30 else 30
            with self.subTest(index=index):
                result, output = self.compare_replay(expected, actual)
                self.assertEqual((result, len(output.splitlines())), (1, 1))
                self.assertTrue(output.endswith(f"; first differing at [{index}]: {pair}\n"), output)

    def test_the_probe_judge_compares_no_child_of_unequal_lists(self):
        compare = runpy.run_path(str(ROOT / "tools/app-scenario"))["compare"]
        expected = self.views("UIView", "UILabel")
        actual = self.views("UIView")
        actual["children"][0]["frame"][2] = 17
        differences = []
        compare.compare_snapshot(expected, actual, "tree", differences, compare.absolute(compare.Decimal(0)))
        self.assertEqual(differences, ['tree[0].children: expected nodes ["UIView", "UILabel"], got ["UIView"]'])

    def test_label_nonfinite_frame_components_match_only_the_same_string(self):
        for special in ("NaN", "+Infinity", "-Infinity"):
            expected = self.label_tree()
            expected["children"][0]["frame"][0] = special
            for value in ("NaN", "+Infinity", "-Infinity", 0):
                with self.subTest(special=special, value=value):
                    actual = copy.deepcopy(expected)
                    actual["children"][0]["frame"][0] = value
                    result, output = self.compare_replay(expected, actual)
                    if special == value:
                        self.assertEqual((result, output), (0, "launch: PASS\n"))
                    else:
                        self.assertEqual(result, 1)
                        self.assertIn("tree[0].children[0] UILabel.frame[0]:", output)

    def test_tree_inventory(self):
        manifest = (ROOT / first_app_trees.APP / 'scenario.json').read_bytes()
        report = {"result": 1, "exit": 0, "ok": True, "schema": 1,
                  "scenario_sha256": app_scenario.run.sha256(manifest),
                  "oracle_env_sha256": "a" * 64,
                  "steps": [{"id": "launch", "tree": snapshot_node("UIWindow", [
                      snapshot_node("<private>", [snapshot_node("UILabel", [])]),
                      snapshot_node("UILabel", [])])},
                      {"id": "search", "tree": snapshot_node("UIWindow", [])}]}
        output = first_app_trees.render(report, manifest)
        self.assertIn('Steps without a recorded tree: country, flag, close, back.', output)
        self.assertIn('## launch\n\n| Recorded class | Count |\n| --- | ---: |\n'
                      '| `<private>` | 1 |\n| `UILabel` | 2 |\n| `UIWindow` | 1 |', output)
        self.assertIn('```text\nUIWindow [0, 0, 100, 40]\n'
                      '  <private> [0, 0, 100, 40]\n'
                      '    UILabel [0, 0, 100, 40]\n'
                      '  UILabel [0, 0, 100, 40]\n```', output)
        self.assertIn('## search\n\n| Recorded class | Count |\n| --- | ---: |\n'
                      '| `UIWindow` | 1 |\n\n```text\nUIWindow [0, 0, 100, 40]\n```', output)
        report['steps'][1]['id'] = 'launch'
        with self.assertRaisesRegex(ValueError, 'prefix'):
            first_app_trees.render(report, manifest)
        report['steps'].pop()
        del report['steps'][0]['tree']['children']
        with self.assertRaisesRegex(ValueError, 'invalid node'):
            first_app_trees.render(report, manifest)

    def test_live_retains_result_and_checks_inventory(self):
        manifest = (ROOT / first_app_trees.APP / 'scenario.json').read_bytes()
        report = {"result": 1, "exit": 0, "ok": True, "schema": 1,
                  "scenario_sha256": app_scenario.run.sha256(manifest),
                  "oracle_env_sha256": "a" * 64, "unmatched_requests": [],
                  "steps": [{"id": step["id"], "tree": snapshot_node("UIWindow", [])}
                            for step in json.loads(manifest)["steps"]]}
        report["steps"][0]["waitHeldAtFirstReading"] = True
        raw = json.dumps(report)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / first_app_trees.APP).mkdir(parents=True)
            (root / first_app_trees.APP / 'scenario.json').write_bytes(manifest)
            with patch(__name__ + '.ROOT', root), patch.object(subprocess, 'run') as command, \
                    patch(__name__ + '.compare_live_minimal', return_value=0) as compared, \
                    redirect_stdout(io.StringIO()):
                command.side_effect = [subprocess.CompletedProcess([], 0),
                                       subprocess.CompletedProcess([], 0, raw, '')] * 5
                self.assertEqual(live(), 1)
                retained = root / '.build/oracle-app-scenario-recorded-trees.json'
                self.assertEqual(retained.read_text(), raw)
                prefix = dict(report, steps=report["steps"][:1])
                (root / first_app_trees.RECORD).write_text(json.dumps(prefix))
                document = root / first_app_trees.DOCUMENT
                document.parent.mkdir()
                document.write_text(first_app_trees.render(prefix, manifest))
                self.assertEqual(live(), 1)
                compared.assert_not_called()
                (root / first_app_trees.RECORD).write_text(raw)
                document.write_text('stale inventory')
                self.assertEqual(live(), 1)
                compared.assert_not_called()
                document.write_text(first_app_trees.render(report, manifest))
                unrecorded = copy.deepcopy(report)
                del unrecorded["steps"][0]["waitHeldAtFirstReading"]
                (root / first_app_trees.RECORD).write_text(json.dumps(unrecorded))
                self.assertEqual(live(), 1)
                compared.assert_not_called()
                (root / first_app_trees.RECORD).write_text(raw)
                self.assertEqual(live(), 0)
                self.assertEqual(compared.call_args_list, [unittest.mock.call(root / '.build/oracle-app-scenario-live-failure.txt'),
                                                          unittest.mock.call(root / '.build/oracle-app-scenario-live-failure.txt', interactions=True)])

    def test_live_retains_failed_and_incomplete_responses(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            recorded = root / '.build/oracle-app-scenario-recorded-trees.json'
            failed = json.dumps({"ok": False, "error": "search: typing failed"})
            incomplete = json.dumps({"ok": True, "schema": 1, "unmatched_requests": [],
                                     "steps": [{"id": "launch"}]})
            with patch(__name__ + '.ROOT', root), patch.object(subprocess, 'run') as command, \
                    redirect_stdout(io.StringIO()) as output:
                command.side_effect = [subprocess.CompletedProcess([], 0),
                                       subprocess.CompletedProcess([], 1, failed, '')]
                self.assertEqual(live(), 1)
                self.assertEqual(recorded.read_text(), failed)
                self.assertIn(str(recorded), output.getvalue())
                output.truncate(0)
                output.seek(0)
                command.side_effect = [subprocess.CompletedProcess([], 0),
                                       subprocess.CompletedProcess([], 0, incomplete, '')]
                with self.assertRaises(AssertionError):
                    live()
                self.assertEqual(recorded.read_text(), incomplete)
                self.assertIn(str(recorded), output.getvalue())

    def test_tree_inventory_rejects_invalid_inputs(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            missing = root / 'missing.json'
            with self.assertRaises(FileNotFoundError):
                first_app_trees.render_file(missing, ROOT)
            duplicate = root / 'duplicate.json'
            duplicate.write_text('{"ok": true, "ok": false}')
            with self.assertRaisesRegex(ValueError, 'twice'):
                first_app_trees.render_file(duplicate, ROOT)
            link = root / 'link.json'
            link.symlink_to(duplicate)
            with self.assertRaisesRegex(ValueError, 'regular file'):
                first_app_trees.render_file(link, ROOT)
            with self.assertRaisesRegex(ValueError, 'regular file'):
                first_app_trees.render_file(root, ROOT)

    def test_own_app_fixture_manifest_and_project(self):
        with tempfile.TemporaryDirectory() as tmp:
            app = Path(tmp)
            expected = minimal_scenario.create(app)
            manifest, _ = app_scenario.manifest(app)
            self.assertEqual(manifest, expected)
            self.assertEqual(manifest["fixtures"], [])
            self.assertEqual([step["id"] for step in manifest["steps"]], ["launch", "tap", "type"])
            project = app / "src" / manifest["project"] / "project.pbxproj"
            doc = plistlib.loads(project.read_bytes())
            self.assertEqual(doc["archiveVersion"], "1")
            self.assertEqual(doc["objectVersion"], "56")
            objects = doc["objects"]
            target, = objects[doc["rootObject"]]["targets"]
            self.assertEqual(objects[target]["name"], manifest["target"])
            self.assertTrue((app / "src/Package.swift").is_file())
            self.assertTrue((app / "src/Sources/MinimalApp/main.swift").is_file())
            self.assertTrue((app / "src/OracleInfo.plist").is_file())
            planned = subprocess.run([str(ROOT / "nashi"), "build", str(project.parent), "--plan", "--json"],
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(planned.returncode, 0, planned.stderr)
            target, = json.loads(planned.stdout)["targets"]
            self.assertEqual(target["sources"], ["Sources/MinimalApp/main.swift"])

    def test_live_minimal_compares_exact_oracle_output_and_propagates_failure(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "apps").mkdir()
            diagnostic = root / "diagnostic.txt"
            leftover = root / ".build/app-scenarios/minimal-scenario-interrupted"
            leftover.mkdir(parents=True)
            recording = json.dumps({"ok": True, "steps": [
                {"id": "launch", "tree": snapshot_node("UIWindow", [])}]}) + "\n"
            captured = subprocess.CompletedProcess([], 0, recording, "")

            def replay(argv, **kwargs):
                self.assertEqual(argv[0], str(root / "tools/app-scenario"))
                self.assertEqual(argv[2:], ["--steps", "0", "--fixture"])
                app = root / ".build/app-scenarios" / argv[1]
                pieces = list((app / "src/Ballast").iterdir())
                self.assertEqual((len(pieces), sum(p.stat().st_size for p in pieces)), (320, 82_000_000))
                self.assertIn(b"Ballast", (app / "src/MinimalApp.xcodeproj/project.pbxproj").read_bytes())
                self.assertEqual(list((root / "apps").iterdir()), [])
                self.assertEqual((app / "recorded-trees.json").read_text(), recording)
                return subprocess.CompletedProcess(argv, 1, "launch: FAIL\n", "")

            with patch(__name__ + ".ROOT", root), patch(__name__ + ".request_live", return_value=captured) as request, \
                    patch.object(subprocess, "run", side_effect=replay) as compared, redirect_stdout(io.StringIO()):
                self.assertEqual(compare_live_minimal(diagnostic), 1)
                self.assertEqual(request.call_args.kwargs, {"steps": 1, "fixture": True})
                compared.assert_called_once()
            self.assertEqual(diagnostic.read_text(), recording + "\nlaunch: FAIL\n")
            self.assertEqual(list((root / "apps").iterdir()), [])
            self.assertEqual(list((root / ".build/app-scenarios").iterdir()), [leftover])

            for invalid in ([], [{"id": "tap", "tree": {}}]):
                failed = subprocess.CompletedProcess([], 0, json.dumps({"ok": True, "steps": invalid}), "")
                with patch(__name__ + ".ROOT", root), patch(__name__ + ".request_live", return_value=failed), \
                        patch.object(subprocess, "run") as compared, redirect_stdout(io.StringIO()):
                    self.assertEqual(compare_live_minimal(diagnostic), 1)
                    compared.assert_not_called()
                self.assertEqual(diagnostic.read_text(), failed.stdout)

            unavailable = subprocess.CompletedProcess([], 6, '{"ok":false,"error":"unavailable"}', "")
            with patch(__name__ + ".ROOT", root), patch(__name__ + ".request_live", return_value=unavailable), \
                    patch.object(subprocess, "run") as compared, redirect_stdout(io.StringIO()):
                self.assertEqual(compare_live_minimal(diagnostic), 6)
                compared.assert_not_called()

    def test_live_interactions_require_every_step_and_replay_full_recording(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            diagnostic = root / "diagnostic.txt"
            marker = snapshot_node("UIView", [])
            marker["rootFrame"] = [10, 250, 180, 40]
            marker["backgroundColor"] = [0, 1, 0, 1]
            for index, byte in enumerate(b"abc"):
                bar = snapshot_node("UIView", [])
                bar["frame"] = [0, index * 5, byte + 1, 3]
                marker["children"].append(bar)
            hit = "Scenario: hit"
            report = {"steps": [
                {"id": "launch", "logs": []}, {"id": "tap", "logs": [hit]},
                {"id": "element-tap", "logs": [hit, hit]},
                {"id": "type", "logs": [hit, hit, "Scenario: typed a", "Scenario: typed b", "Scenario: typed c"],
                 "tree": snapshot_node("UIWindow", [marker])}]}

            def replay(argv, **kwargs):
                self.assertEqual(argv[0], str(root / "tools/app-scenario"))
                self.assertEqual(argv[1], "--source-directory")
                self.assertEqual(len(argv), 3)
                app = root / argv[2]
                self.assertEqual(json.loads((app / "recorded-trees.json").read_text()), report)
                manifest, _ = app_scenario.manifest(app)
                self.assertEqual([step["id"] for step in manifest["steps"]], ["launch", "tap", "element-tap", "type"])
                self.assertIn("point", manifest["steps"][1])
                self.assertIn("element", manifest["steps"][2])
                self.assertIn("point", manifest["steps"][3])
                self.assertEqual(manifest["steps"][3]["text"], "abc")
                return subprocess.CompletedProcess(argv, 0, "", "")

            with patch(__name__ + ".ROOT", root), redirect_stdout(io.StringIO()), \
                    patch(__name__ + ".request_live", return_value=subprocess.CompletedProcess([], 0, json.dumps(report), "")) as request, \
                    patch.object(subprocess, "run", side_effect=replay) as compared:
                self.assertEqual(compare_live_minimal(diagnostic, interactions=True), 0)
                self.assertEqual(request.call_args.kwargs, {"source_directory": compared.call_args.args[0][2]})
                compared.assert_called_once()

            for defect in ("missing-step", "missing-log", "wrong-text"):
                broken = copy.deepcopy(report)
                if defect == "missing-step":
                    broken["steps"].pop()
                elif defect == "missing-log":
                    broken["steps"][-1]["logs"].pop()
                else:
                    broken["steps"][-1]["tree"]["children"][0]["children"].pop()
                with self.subTest(defect=defect), patch(__name__ + ".ROOT", root), redirect_stdout(io.StringIO()), \
                        patch(__name__ + ".request_live", return_value=subprocess.CompletedProcess([], 0, json.dumps(broken), "")), \
                        patch.object(subprocess, "run") as compared:
                    self.assertEqual(compare_live_minimal(diagnostic, interactions=True), 1)
                    compared.assert_not_called()
                    self.assertEqual(json.loads(diagnostic.read_text()), broken)

    def replay_loading_app(self, loading, held, recorded_held=None):
        """Replays the launch of a stand-in app: `loading` readings of a loading screen, then a list whose
        image keeps its larger size if the client came before the list, and shrinks if it came after."""
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))

        def screen(image=None):
            children = []
            if image is not None:
                row, picture = snapshot_node("UIView", []), snapshot_node("UIImageView", [])
                row["rootFrame"] = [0, 0, 300, 50]
                picture["rootFrame"] = picture["frame"] = [0, 0, image, 19]
                children = [row, picture]
            window = snapshot_node("UIWindow", children)
            window["rootFrame"] = [0, 0, 402, 874]
            return window

        readings, app = [], {"listed": 0, "client": False, "image": 21}

        def command(name, flag):
            self.assertEqual(name, "tree")
            readings.append(flag)
            listed = len(readings) > loading
            tree = screen(app["image"] if listed else None)
            app["listed"] += listed
            if flag == "--bring-client" and not app["client"]:
                app["client"] = True
                if app["listed"]:
                    app["image"] = 20
            return json.dumps(tree)

        step = {"id": "launch", "action": "launch", "wait": {"snapshot": {"fixtures": [], "changed": False,
                "match": [{"width": [300, 300], "height": [50, 50], "region": [0, 0, 1, 1]}]}}}
        parse = runner["compare"].loads
        record = {"tree": parse(json.dumps(screen(20 if held else 21))),
                  "waitHeldAtFirstReading": held if recorded_held is None else recorded_held}
        with patch.object(runner["time"], "sleep"), redirect_stdout(io.StringIO()) as output:
            status = runner["replay_steps"](command, [step], [record])
        return status, output.getvalue(), readings

    def test_the_client_arrives_in_the_recorded_order_however_long_the_app_loads(self):
        for loading in (1, 40):
            with self.subTest(loading=loading, held=True):
                status, output, readings = self.replay_loading_app(loading, True)
                self.assertEqual((status, output), (0, "launch: PASS\n"))
                # With the first reading that holds the list, and four readings after it.
                self.assertEqual(readings, ["--no-client"] * (loading + 1) + ["--bring-client"]
                                 + ["--no-client"] * 4)
            with self.subTest(loading=loading, held=False):
                status, output, readings = self.replay_loading_app(loading, False)
                self.assertEqual((status, output), (0, "launch: PASS\n"))
                # With the replay's own first reading, during the load.
                self.assertEqual(readings, ["--bring-client"] + ["--no-client"] * (loading + 3))

    def test_the_other_order_of_the_client_does_not_pass(self):
        for loading in (1, 40):
            for held in (True, False):
                with self.subTest(loading=loading, held=held):
                    status, output, _ = self.replay_loading_app(loading, held, recorded_held=not held)
                    self.assertEqual(status, 1)
                    self.assertIn("launch: FAIL: tree[0].children[1].frame[2]", output)

    def test_a_recording_without_the_first_reading_is_refused_by_name(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        with tempfile.TemporaryDirectory() as scratch:
            app = Path(scratch, "app")
            replay_fixture(app)
            manifest, data = app_scenario.manifest(app)
            pin = (ROOT / "oracle/ORACLE_ENV.json").read_bytes()
            path = app / "recorded-trees.json"
            report = json.loads(path.read_text())
            self.assertIs(runner["recording"](path, manifest, data, pin, 1)[0]["waitHeldAtFirstReading"], True)
            for bad in (None, 1, "true", "absent"):
                broken = copy.deepcopy(report)
                if bad == "absent":
                    del broken["steps"][0]["waitHeldAtFirstReading"]
                else:
                    broken["steps"][0]["waitHeldAtFirstReading"] = bad
                path.write_text(json.dumps(broken))
                with self.subTest(bad=bad), self.assertRaisesRegex(ValueError, "launch: .*waitHeldAtFirstReading"):
                    runner["recording"](path, manifest, data, pin, 1)

    def test_the_app_runs_with_the_test_fonts_as_the_system_font(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        with tempfile.TemporaryDirectory() as scratch:
            app = Path(scratch, "app")
            replay_fixture(app)
            nashi, seen = Path(scratch, "nashi"), Path(scratch, "seen")
            nashi.write_text(f"#!/bin/sh\nif [ $1 = run ]; then env | grep ^NASHI_SYSTEM_FONT_ | sort > '{seen}'; exit 1; fi\n")
            nashi.chmod(0o755)
            with patch.dict(os.environ, NASHI_SYSTEM_FONT_REGULAR="/other.ttf", NASHI_SYSTEM_FONT_ITALIC="/other.ttf"), \
                    self.assertRaisesRegex(ValueError, "nashi run failed"):
                runner["replay"](app, 0, nashi=nashi)
            fonts = [ROOT / "conformance/fonts" / f"LiberationSans-{face}.ttf" for face in ("Bold", "Regular")]
            self.assertTrue(all(font.is_file() for font in fonts))
            self.assertEqual(seen.read_text().splitlines(), [f"NASHI_SYSTEM_FONT_BOLD={fonts[0]}",
                                                             f"NASHI_SYSTEM_FONT_REGULAR={fonts[1]}"])

    def test_a_failed_replay_prints_the_end_of_what_the_app_wrote(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        with tempfile.TemporaryDirectory() as scratch:
            app = Path(scratch, "app")
            replay_fixture(app)
            nashi = Path(scratch, "nashi")
            for life in ("exit 1", f"exec sleep {HANG_LIMIT}"):
                nashi.write_text(f"""#!/bin/sh
if [ $1 = tree ]; then exit 1; fi
if [ $1 = run ]; then
  id={'a' * 32}; mkdir -p .nashi/sessions/$id
  head -c 9000 /dev/zero | tr '\\0' x > .nashi/sessions/$id/output.log
  echo "unimplemented API reached: M.f()" >> .nashi/sessions/$id/output.log
  (sleep 0.2; {life}) >/dev/null 2>&1 & echo $! > .nashi/sessions/$id/pid
  echo "{{\\"session\\": \\"$id\\"}}"
fi
""")
                nashi.chmod(0o755)
                with self.subTest(life=life), redirect_stderr(io.StringIO()) as error, self.assertRaisesRegex(ValueError, "launch: nashi tree failed"):
                    runner["replay"](app, 0, nashi=nashi)
                self.assertTrue(error.getvalue().endswith("xunimplemented API reached: M.f()\n"), error.getvalue()[-200:])
                self.assertLess(len(error.getvalue()), 4200)

    def test_committed_recording_is_accepted_for_launch_replay(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        app = ROOT / first_app_trees.APP
        manifest = json.loads((app / "scenario.json").read_bytes())
        report = json.loads((app / "recorded-trees.json").read_bytes())
        self.assertEqual([step["id"] for step in report["steps"]],
                         [step["id"] for step in manifest["steps"]])
        source = app / "src"

        def directory(path):
            # The pinned app clone is unnecessary for recording validation.
            if path == source:
                return path
            return runner["directory"](path)

        with patch.dict(runner["main"].__globals__, {"directory": directory}), \
                patch.object(sys, "argv", ["app-scenario", app.name, "--steps", "0"]), \
                patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], 37, "")) as build, \
                redirect_stderr(io.StringIO()) as error:
            self.assertEqual(runner["main"](), 1)
        self.assertEqual(error.getvalue(), "app-scenario: nashi build failed (exit 37)\n")
        build.assert_called_once_with([str(ROOT / "nashi"), "build", str(source)],
                                      cwd=unittest.mock.ANY, env=None, stdout=subprocess.PIPE,
                                      text=True, timeout=180)  # limit: the call the mock expects

    def test_fixture_replay_uses_ignored_directory(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        replay = Mock(return_value=0)
        with patch.dict(runner["main"].__globals__, {"replay": replay}), \
                patch.object(sys, "argv", ["app-scenario", "example", "--fixture", "--steps", "0"]):
            self.assertEqual(runner["main"](), 0)
        replay.assert_called_once_with(ROOT / ".build/app-scenarios/example", 0)

    def test_fixture_request_and_daemon_use_ignored_directory(self):
        request = load("fixture_request", ROOT / "harness/oracle-request")
        daemon = load("fixture_daemon", ROOT / "harness/oracle-daemon")
        args = request.arguments(["--kind", "app-scenario", "--app", "example", "--fixture", "--steps", "1"])
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            directory = root / ".build/app-scenarios/example"
            directory.mkdir(parents=True)
            minimal_scenario.create(directory, launch_only=True)
            queue = root / "jobs"
            queue.mkdir()
            request.publish(queue, "test", str(root), args)
            job = json.loads((queue / "test.json").read_text())
            self.assertIs(job["fixture"], True)
            scenario_path = ".build/app-scenarios/example/scenario.json"
            digest = app_scenario.run.sha256((root / scenario_path).read_bytes())
            report = {"result": 1, "exit": 0, "ok": True, "schema": app_scenario.run.RESULT_SCHEMA,
                      "scenario_sha256": digest, "oracle_env_sha256": "env", "unmatched_requests": [],
                      "steps": [{"id": "launch", "waitHeldAtFirstReading": True,
                                 "tree": snapshot_node("UIWindow", [])}]}

            def snapshot(run, worktree, archive_path, synced):
                self.assertEqual(synced[-3:], (".build/app-scenarios/example/src", scenario_path,
                                               ".build/app-scenarios/example/fixtures"))
                with tarfile.open(archive_path, "w") as archive:
                    archive.add(root / scenario_path, arcname=scenario_path)
                return {scenario_path: digest, "oracle/ORACLE_ENV.json": "env"}

            with patch.object(daemon, "asking_worktree", return_value=str(root)), \
                    patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                    patch.object(daemon, "remote_raw") as remote:
                remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
                self.assertEqual(daemon.job_app_scenario(job), report)
                self.assertTrue(remote.call_args.args[0].endswith("--app example --steps 1 --fixture"))
                remote.reset_mock()
                for invalid in (None, 1, "true", []):
                    self.assertEqual(daemon.job_app_scenario(dict(job, fixture=invalid))["exit"], 2)
                remote.assert_not_called()

    def test_manifest_and_fixtures(self):
        doc, _ = app_scenario.manifest(ROOT / "apps/clean-architecture-swiftui")
        self.assertEqual([step["id"] for step in doc["steps"]],
                         ["launch", "search", "country", "flag", "close", "back"])
        self.assertEqual(len(doc["fixtures"]), 3)
        self.assertNotIn("reactivate", doc["steps"][0])
        self.assertEqual(doc["steps"][0]["wait"]["snapshot"]["fixtures"], [0])
        self.assertTrue(doc["steps"][0]["wait"]["snapshot"]["match"])
        for step in doc["steps"][1:]:
            self.assertTrue(step["coordinate"])
            self.assertTrue(step["wait"]["snapshot"]["changed"])

    def test_prefix_request_and_daemon_validate_selected_steps(self):
        request = load("scenario_request", ROOT / "harness/oracle-request")
        daemon = load("scenario_daemon", ROOT / "harness/oracle-daemon")
        args = request.arguments(["--kind", "app-scenario", "--app", "clean-architecture-swiftui", "--steps", "1"])
        path = "apps/clean-architecture-swiftui/scenario.json"
        data = (ROOT / path).read_bytes()
        digest = app_scenario.run.sha256(data)
        with tempfile.TemporaryDirectory() as tmp:
            queue = Path(tmp) / "jobs"
            queue.mkdir()
            request.publish(queue, "test", str(ROOT), args)
            job = json.loads((queue / "test.json").read_text())
        self.assertEqual(job["steps"], 1)
        report = {"result": 1, "exit": 0, "ok": True, "schema": app_scenario.run.RESULT_SCHEMA,
                  "scenario_sha256": digest, "oracle_env_sha256": "env", "unmatched_requests": [],
                  "steps": [{"id": "launch", "waitHeldAtFirstReading": True,
                             "tree": snapshot_node("UIWindow", [])}]}

        # ProbeKit's schema writes non-finite floating-point values as these exact strings.
        child = snapshot_node("<private>", [])
        child["layer"]["transform"][:3] = ["NaN", "+Infinity", "-Infinity"]
        child["layer"]["cornerRadius"] = "NaN"
        child["rootFrame"][0] = "+Infinity"
        report["steps"][0]["tree"]["children"].append(child)

        def snapshot(run, worktree, archive_path, synced):
            with tarfile.open(archive_path, "w") as archive:
                archive.add(ROOT / path, arcname=path)
            return {path: digest, "oracle/ORACLE_ENV.json": "env"}

        with patch.object(daemon, "asking_worktree", return_value=str(ROOT)), \
                patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                patch.object(daemon, "remote_raw") as remote:
            remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
            self.assertEqual(daemon.job_app_scenario(job), report)
            self.assertTrue(remote.call_args.args[0].endswith("--app clean-architecture-swiftui --steps 1"))
            for invalid in (None, True, "Infinity", "nan", "0", {}, 1e309):
                with self.subTest(invalid=invalid):
                    child["layer"]["transform"][0] = invalid
                    # A JSON exponent which overflows float must still fail validation.
                    encoded = json.dumps(report).replace("[Infinity,", "[1e309,")
                    remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, encoded.encode(), "")]
                    rejected = daemon.job_app_scenario(job)
                    self.assertEqual(rejected["exit"], 4)
                    self.assertIn("step launch.tree.children[0].layer.transform", rejected["error"])
            child["layer"]["transform"][0] = "NaN"
            report["steps"].append({"id": "search", "tree": snapshot_node("UIWindow", [])})
            remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
            self.assertIn("wrong inputs or steps", daemon.job_app_scenario(job)["error"])
            remote.reset_mock()
            for invalid in (None, True, 0, -1, 1.5, "1", 7, 31):
                self.assertEqual(daemon.job_app_scenario(dict(job, steps=invalid))["exit"], 2)
            remote.assert_not_called()

    def test_screenshots_are_opt_in_and_leave_only_their_keys(self):
        request = load("scenario_request", ROOT / "harness/oracle-request")
        daemon = load("scenario_daemon", ROOT / "harness/oracle-daemon")
        name = ["--app", "clean-architecture-swiftui", "--steps", "1"]
        args = request.arguments(["--kind", "app-scenario", *name, "--screenshots"])
        job = dict(request.app_job_fields(args, str(ROOT)), id="test", kind="app-scenario", probes=[])
        self.assertIs(job["screenshots"], True)
        plain = request.app_job_fields(request.arguments(["--kind", "app-scenario", *name]), str(ROOT))
        self.assertNotIn("screenshots", plain)
        with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            request.arguments(["--kind", "env", "--screenshots"])
        path = "apps/clean-architecture-swiftui/scenario.json"
        digest = app_scenario.run.sha256((ROOT / path).read_bytes())
        image = b"\x89PNG\r\n\x1a\nbody"

        def snapshot(run, worktree, archive_path, synced):
            with tarfile.open(archive_path, "w") as archive:
                archive.add(ROOT / path, arcname=path)
            return {path: digest, "oracle/ORACLE_ENV.json": "env"}

        def ask(job, shot):
            step = {"id": "launch", "waitHeldAtFirstReading": True, "tree": snapshot_node("UIWindow", [])}
            if shot is not None:
                step["screenshot"] = base64.b64encode(shot).decode()
            report = {"result": 1, "exit": 0, "ok": True, "schema": app_scenario.run.RESULT_SCHEMA,
                      "scenario_sha256": digest, "oracle_env_sha256": "env", "unmatched_requests": [], "steps": [step]}
            remote.side_effect = [(0, b"", ""), (0, b"", ""), (0, json.dumps(report).encode(), "")]
            return daemon.job_app_scenario(job)

        with patch.object(daemon, "asking_worktree", return_value=str(ROOT)), \
                patch.object(daemon, "snapshot", side_effect=snapshot), patch.object(daemon, "reached"), \
                patch.object(daemon, "upload") as upload, patch.object(daemon, "remote_raw") as remote:
            result = ask(job, image)
            self.assertTrue(result["ok"], result)
            self.assertTrue(remote.call_args.args[0].endswith("--steps 1 --screenshots"))
            key = result["steps"][0]["screenshot"]
            self.assertRegex(key, r"\Ashots/mac/env/apps/clean-architecture-swiftui/[0-9a-f]{64}/launch\.png\Z")
            self.assertEqual(upload.call_args.args[:2], (image, key))
            upload.reset_mock()
            self.assertEqual(ask(job, None)["exit"], 4)
            self.assertEqual(ask(job, b"not an image")["exit"], 4)
            self.assertEqual(ask(dict(job, screenshots=False), image)["exit"], 4)
            self.assertTrue(ask(dict(job, screenshots=False), None)["ok"])
            self.assertEqual(daemon.job_app_scenario(dict(job, screenshots="yes"))["exit"], 2)
            upload.assert_not_called()

    def test_screenshots_of_a_source_directory_go_to_the_bucket_under_it(self):
        request = load("scenario_source_request", ROOT / "harness/oracle-request")
        daemon = load("scenario_source_daemon", ROOT / "harness/oracle-daemon")
        args = request.arguments(["--kind", "app-scenario", "--source-directory", "Tests/DemoApp", "--screenshots"])
        job = dict(request.app_job_fields(args, "worktree"), id="test", kind="app-scenario", probes=[])
        self.assertEqual((job["source_directory"], job["screenshots"]), ("Tests/DemoApp", True))
        image = b"\x89PNG\r\n\x1a\nbody"
        with tempfile.TemporaryDirectory() as tmp:
            self.root = Path(tmp)
            app = self.root / "Tests/DemoApp"
            (app / "src").mkdir(parents=True)
            (app / "fixtures").mkdir()
            (app / "scenario.json").write_text(json.dumps({
                "version": 1, "project": "Own.xcodeproj", "target": "Own", "fixtures": [],
                "steps": [{"id": "launch", "action": "launch",
                           "wait": {"snapshot": {"fixtures": [], "changed": False}}}]}))
            result, sent, upload = DescribedAppTests.record(
                self, daemon, {k: job[k] for k in ("source_directory", "screenshots")}, screenshot=image)
        self.assertTrue(result["ok"], result)
        self.assertTrue(sent["command"].endswith("--source-directory Tests/DemoApp --screenshots"), sent["command"])
        key = result["steps"][0]["screenshot"]
        self.assertRegex(key, r"\Ashots/mac/env/Tests/DemoApp/[0-9a-f]{64}/launch\.png\Z")
        self.assertEqual(upload.call_args.args[:2], (image, key))

    def test_the_mac_answers_a_screenshot_request_with_simctl(self):
        def simctl(argv, timeout):
            self.assertEqual(argv[:5], ["xcrun", "simctl", "io", "device", "screenshot"])
            Path(argv[-1]).write_bytes(b"image")
            return 0, "", ""

        for tool, name, held in ((simctl, "shot-0.png", "image"),
                                 (Mock(return_value=(1, "", "no device")), "shot-error.txt", "no device")):
            with tempfile.TemporaryDirectory() as tmp, patch.object(app_scenario.run, "tool", side_effect=tool):
                exchange, done = Path(tmp), threading.Event()
                thread = threading.Thread(target=app_scenario.take_screenshots,
                                                       args=(exchange, "device", done))
                thread.start()
                try:
                    (exchange / "shot-request-0").touch()
                    deadline = time.monotonic() + HANG_LIMIT
                    while not (exchange / name).exists() and time.monotonic() < deadline:
                        time.sleep(0.01)
                finally:
                    done.set()
                    thread.join()
                self.assertIn(held, (exchange / name).read_text())

    def test_checkout_daemon_receives_prefix_on_direct_request_and_retry(self):
        request = load("scenario_checkout_request", ROOT / "harness/oracle-request")
        for retry in (False, True):
            for limit in (None, 1):
                with self.subTest(retry=retry, limit=limit), tempfile.TemporaryDirectory() as tmp:
                    root = Path(tmp)
                    (root / "harness").mkdir()
                    (root / "harness/oracle-daemon").touch()
                    argv = ["oracle-request", "--kind", "app-scenario", "--app", "clean-architecture-swiftui",
                            "--checkout-daemon"]
                    if limit is not None:
                        argv += ["--steps", str(limit)]
                    job_id = "retry" if retry else "initial"
                    expected = {"id": job_id, "kind": "app-scenario", "probes": [], "worktree": str(ROOT),
                                "app": "clean-architecture-swiftui"}
                    if limit is not None:
                        expected["steps"] = limit

                    def publish(queue, initial_id, worktree, args):
                        (root / "oracle/results" / (initial_id + ".json")).write_text(json.dumps({
                            "id": initial_id, "kind": "app-scenario", "ok": False,
                            "error": "unknown job kind 'app-scenario'"}))

                    def run(command, **kwargs):
                        self.assertIn("--app-tree-check", command[2])
                        self.assertEqual(kwargs["cwd"], str(ROOT))
                        self.assertEqual(json.loads(kwargs["input"]), expected)
                        answer = {"id": job_id, "kind": "app-scenario", "ok": True, "exit": 0}
                        return subprocess.CompletedProcess(command, 0, json.dumps(answer), "")

                    with patch.object(request, "git", side_effect=[str(ROOT), str(root / ".git")]), \
                            patch.object(request, "new_job_id", side_effect=["initial", "retry"]), \
                            patch.object(request.filecmp, "cmp", return_value=retry), \
                            patch.object(request, "publish", side_effect=publish) as queued, \
                            patch.object(request.subprocess, "Popen"), \
                            patch.object(request.subprocess, "run", side_effect=run) as checked, \
                            patch.object(sys, "argv", argv), redirect_stdout(io.StringIO()):
                        self.assertEqual(request.main(), 0)
                        checked.assert_called_once()
                        self.assertEqual(queued.call_count, int(retry))

    def test_snapshot_geometry_and_stability(self):
        with tempfile.TemporaryDirectory() as tmp:
            executable = Path(tmp) / "snapshot-selection"
            subprocess.run(["swiftc", str(ROOT / "oracle/OracleHost/Sources/AppScenario/SnapshotSelection.swift"),
                            str(ROOT / "harness/tests/ScenarioSnapshotSelectionTests.swift"),
                            "-o", str(executable)], check=True, timeout=HANG_LIMIT)
            subprocess.run([str(executable), str(ROOT / "apps/clean-architecture-swiftui/scenario.json")],
                           check=True, timeout=HANG_LIMIT)

    def test_invalid_inputs(self):
        base = {"version": 1, "project": "Example.xcodeproj", "target": "Example",
                "steps": [{"id": "launch", "action": "launch", "wait": {"type": "button"}}],
                "fixtures": [{"method": "GET", "url": "https://example.invalid", "file": "fixtures/a.json",
                              "contentType": "application/json"}]}
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / "fixtures").mkdir()
            fixture = directory / "fixtures/a.json"
            fixture.write_text("{}")
            scenario = directory / "scenario.json"
            scenario.write_text(json.dumps(base))
            self.assertEqual(app_scenario.manifest(directory)[0], base)
            launch = base["steps"][0]
            reactivated = dict(base, steps=[dict(launch, reactivate=True)])
            scenario.write_text(json.dumps(reactivated))
            self.assertEqual(app_scenario.manifest(directory)[0], reactivated)
            selector = {"width": [10, 100], "height": [15, 80], "region": [0, 0, 1, 1]}
            snapshot = {"fixtures": [0], "changed": False, "match": [selector]}
            structural = dict(launch, wait={"snapshot": snapshot})
            tap = {"id": "tap", "action": "tap", "coordinate": [selector],
                   "wait": {"snapshot": dict(snapshot, changed=True)}}
            scenario.write_text(json.dumps(dict(base, steps=[structural, tap])))
            self.assertEqual(app_scenario.manifest(directory)[0]["steps"], [structural, tap])
            direct = {"id": "tap", "action": "tap", "point": [0, 0.75], "wait": {"type": "button"}}
            scenario.write_text(json.dumps(dict(base, steps=[launch, direct], logPrefix="Scenario: ")))
            self.assertEqual(app_scenario.manifest(directory)[0]["steps"], [launch, direct])
            for invalid in ([1, 0], [-0.01, 0], [0, 1.01], [True, 0], [0], [0, 0, 0],
                            [float("nan"), 0], [0, float("inf")], "0,0"):
                scenario.write_text(json.dumps(dict(base, steps=[launch, dict(direct, point=invalid)])))
                with self.assertRaises(ValueError):
                    app_scenario.manifest(directory)
            for invalid in (None, "", 1, "line\nbreak", "line\rbreak"):
                scenario.write_text(json.dumps(dict(base, logPrefix=invalid)))
                with self.assertRaises(ValueError):
                    app_scenario.manifest(directory)
            scenario.write_text(json.dumps(dict(base, steps=[launch, dict(direct, coordinate=[selector])])))
            with self.assertRaises(ValueError):
                app_scenario.manifest(directory)
            for invalid in (dict(snapshot, fixtures=[1]), dict(snapshot, fixtures=[True]),
                            dict(snapshot, fixtures=[0, 0]), dict(snapshot, changed=True),
                            dict(snapshot, match=[dict(selector, label="Canada")]),
                            dict(snapshot, match=[dict(selector, region=[0, 0, 2, 1])]),
                            dict(snapshot, match=[dict(selector, width=[100, 10])]),
                            dict(snapshot, match=[dict(selector, height=[0, float("inf")])]),
                            dict(snapshot, match=[dict(selector, point=[True, 1])]),
                            dict(snapshot, match=[dict(selector, order="bottom")])):
                scenario.write_text(json.dumps(dict(base, steps=[dict(launch, wait={"snapshot": invalid})])))
                with self.assertRaises(ValueError):
                    app_scenario.manifest(directory)
            for changed in (dict(base, version=True), dict(base, steps=[]),
                            dict(base, steps=[dict(launch, reactivate=1)]),
                            dict(base, steps=[launch, {"id": "tap", "action": "tap", "reactivate": True,
                                                       "element": {"type": "button"}, "wait": {"type": "button"}}]),
                            dict(base, fixtures=base["fixtures"] * 2),
                            dict(base, steps=[{"id": "launch", "action": "launch",
                                               "wait": {"type": "any", "label": "Canada", "labelPrefix": "Can"}}])):
                scenario.write_text(json.dumps(changed))
                with self.assertRaises(ValueError):
                    app_scenario.manifest(directory)
            scenario.write_text(json.dumps(base))
            fixture.unlink()
            fixture.symlink_to(scenario)
            with self.assertRaises(ValueError):
                app_scenario.manifest(directory)
            fixture.unlink()
            fixture.mkdir()
            with self.assertRaises(ValueError):
                app_scenario.manifest(directory)


    def test_failure_diagnostic_preserves_app_evidence_and_filters_frames(self):
        with tempfile.TemporaryDirectory() as tmp:
            exchange = Path(tmp)
            (exchange / "app-state.txt").write_text("country: notRunning (1)\n")
            (exchange / "app-stderr.txt").write_text("app error\n")
            request = {"method": "GET", "url": "https://example.invalid/unmatched"}
            (exchange / "unmatched-a.json").write_text(json.dumps(request))
            crash = exchange / "Example-crash.ips"
            crash_report = {
                "exception": {"signal": "SIGABRT", "type": "EXC_CRASH"},
                "termination": {"namespace": "SIGNAL", "code": 6},
                "usedImages": [{"name": "Example.debug.dylib"}, {"name": "UIKit"},
                               {"name": "NashiScenario"}],
                "threads": [{"frames": [{"imageIndex": 0, "symbol": "appFunction"},
                                        {"imageIndex": 1, "symbol": "frameworkFunction"},
                                        {"imageIndex": 2, "symbol": "testFunction"}]}],
                "lastExceptionBacktrace": [{"imageIndex": 1, "symbol": "exceptionFrameworkFunction"},
                                           {"imageIndex": 0, "symbol": "appRaisedException", "imageOffset": 42},
                                           {"imageIndex": 2, "symbol": "testTriggeredException", "imageOffset": 84}],
            }
            crash.write_text("{}\n" + json.dumps(crash_report))
            diagnostic = app_scenario.failure_diagnostics(exchange, {crash}, "Example", "[...]\nXcode output")
            head, sep, tail = diagnostic.partition("[...]\n")
            self.assertEqual((sep, tail), ("[...]\n", "Xcode output"))
            self.assertTrue(head.startswith("App state: country: notRunning (1)\n"))
            self.assertIn("Unmatched requests: " + json.dumps([request]), head)
            self.assertIn("App standard error:\napp error\n", head)
            report = json.loads(head.split("Crash reports: ", 1)[1])
            self.assertEqual(report, [{"signal": "SIGABRT", "exceptionType": "EXC_CRASH",
                                       "termination": {"namespace": "SIGNAL", "code": 6}, "frames": [
                                           {"image": "Example.debug.dylib", "symbol": "appFunction", "imageOffset": None},
                                           {"image": "NashiScenario", "symbol": "testFunction", "imageOffset": None}],
                                       "lastExceptionBacktrace": [
                                           {"image": "Example.debug.dylib", "symbol": "appRaisedException", "imageOffset": 42},
                                           {"image": "NashiScenario", "symbol": "testTriggeredException", "imageOffset": 84}]}])
            del crash_report["lastExceptionBacktrace"]
            crash.write_text("{}\n" + json.dumps(crash_report))
            del report[0]["lastExceptionBacktrace"]
            self.assertEqual(app_scenario.crash_diagnostics({crash}, "Example"), report)
            (exchange / "unmatched-a.json").write_text('{}')
            with self.assertRaises(ValueError):
                app_scenario.unmatched_requests(exchange)

    def test_failed_wait_snapshot_precedes_xcode_output(self):
        with tempfile.TemporaryDirectory() as tmp:
            exchange = Path(tmp)
            (exchange / "failed-wait.txt").write_text("1")
            (exchange / "scene-state-0.txt").write_text("Scene states: background")
            self.assertIn("(not recorded)", app_scenario.failed_wait_snapshot(exchange))
            (exchange / "scene-state-1.txt").write_text("Scene states: foregroundActive")
            (exchange / "tree-0.json").write_text("{}")
            self.assertIn("(no window snapshot recorded)", app_scenario.failed_wait_snapshot(exchange))
            child = {"class": "UILabel", "frame": [1, 2, 3, 4], "rootFrame": [1, 2, 3, 4], "alpha": 0.5,
                     "isHidden": True, "text": {"string": "Canada\nOttawa"}, "children": []}
            root = {"class": "<private>", "frame": [0, 0, 10, 20], "rootFrame": [0, 0, 10, 20], "alpha": 1,
                    "isHidden": False, "children": [child]}
            tree = {"schema": app_scenario.run.RESULT_SCHEMA, "probe": "App/Scenario/Step",
                    "screenshots": [], "records": [{"kind": "snapshot", "key": "tree", "value": root}]}
            path = exchange / "tree-1.json"
            path.write_text(json.dumps(tree))
            point = "Step search: tap at screen point (20.0, 30.0)\nIn-process views under the point:\nUIView\n"
            (exchange / "action-point.txt").write_text(point)
            diagnostic = app_scenario.failure_diagnostics(exchange, set(), "Example", "[...]\nXcode output")
            self.assertTrue(diagnostic.startswith(point + "App state: "))
            self.assertTrue(diagnostic.endswith(
                'In-process snapshot, step 1:\nScene states: foregroundActive\n'
                '<private> frame=[0, 0, 10, 20] rootFrame=[0, 0, 10, 20] hidden=false alpha=1\n'
                '  UILabel frame=[1, 2, 3, 4] rootFrame=[1, 2, 3, 4] hidden=true alpha=0.5 text="Canada\\nOttawa"\n'
                '[...]\nXcode output'))
            child["rootFrame"][0] = "NaN"
            path.write_text(json.dumps(tree))
            self.assertIn('rootFrame=["NaN", 2, 3, 4]', app_scenario.failed_wait_snapshot(exchange))
            path.unlink()
            path.symlink_to(exchange / "tree-0.json")
            with self.assertRaises(ValueError):
                app_scenario.failed_wait_snapshot(exchange)

    def test_a_missing_permission_button_shows_what_springboard_held(self):
        with tempfile.TemporaryDirectory() as tmp:
            exchange = Path(tmp)
            without = app_scenario.failure_diagnostics(exchange, set(), "Example", "xcode")
            self.assertNotIn("SpringBoard:", without)
            (exchange / "springboard.txt").write_text(
                "  Other, {{0, 0}, {10, 10}}\n  Alert, label: 'Notify?'\n    Button, label: 'Permit'\n")
            diagnostic = app_scenario.failure_diagnostics(exchange, set(), "Example", "xcode")
            self.assertTrue(diagnostic.startswith(
                "SpringBoard:\n  Alert, label: 'Notify?'\n    Button, label: 'Permit'\nApp state: "), diagnostic)

    def test_failed_live_result_preserves_full_diagnostic_head(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            exchange = root / "exchange"
            exchange.mkdir()
            (exchange / "app-state.txt").write_text("launch: runningForeground (4)\n")
            (exchange / "app-stderr.txt").write_text("App loading countries\n" * 250)
            (exchange / "failed-wait.txt").write_text("0")
            (exchange / "scene-state-0.txt").write_text("Scene states: foregroundActive")
            request = {"method": "GET", "url": "https://example.invalid/missing"}
            (exchange / "unmatched-a.json").write_text(json.dumps(request))
            labels = [{"class": "UILabel", "frame": [10, index * 40, 300, 40],
                       "rootFrame": [10, index * 40, 300, 40],
                       "alpha": 1, "isHidden": False, "children": [],
                       "text": {"string": "Country row %d" % index}} for index in range(80)]
            window = {"class": "UIWindow", "frame": [0, 0, 390, 844], "alpha": 1,
                      "rootFrame": [0, 0, 390, 844],
                      "isHidden": False, "children": labels}
            tree = {"schema": app_scenario.run.RESULT_SCHEMA, "probe": "App/Scenario/Step",
                    "screenshots": [], "records": [{"kind": "snapshot", "key": "tree", "value": window}]}
            (exchange / "tree-0.json").write_text(json.dumps(tree))
            xcode = "Earlier Xcode build output\n" + ("Xcode log " + "x" * 89 + "\n") * 160
            with patch.object(app_scenario.run, "tool", return_value=(1, xcode, "")):
                with self.assertRaises(app_scenario.run.Stop) as failure:
                    app_scenario.command(["xcodebuild"])
            message = failure.exception.message
            self.assertIn("[...]", message)
            self.assertNotIn("Earlier Xcode build output", message)
            self.assertEqual(len(message.split("[...]\n", 1)[1]), 15999)
            diagnostic = app_scenario.failure_diagnostics(exchange, set(), "Example", message)
            self.assertGreater(len(diagnostic), 20000)
            self.assertIn('text="Country row 79"', diagnostic)
            raw = json.dumps({"ok": False, "exit": 3, "error": diagnostic})
            capture = io.StringIO()
            with patch(__name__ + ".ROOT", root), patch.object(subprocess, "run", side_effect=[
                    subprocess.CompletedProcess([], 0),
                    subprocess.CompletedProcess([], 3, raw, "")]), redirect_stdout(capture):
                self.assertEqual(live(), 3)
            self.assertEqual((root / ".build/oracle-app-scenario-live-failure.txt").read_text(), raw)
            printed = capture.getvalue()
            self.assertTrue(printed.startswith(diagnostic + "\n"))
            self.assertEqual(failed_output(APP_SCENARIO_LIVE, printed, None), printed.rstrip("\n"))

    def test_build_uses_probe_kit_deployment_and_work_directory_caches(self):
        pin = {"runtime": {"version": "26.2"}, "locale": "en_US", "timezone": "UTC"}
        project = {
            "rootObject": "project",
            "objects": {
                "project": {"targets": ["app"], "mainGroup": "group", "productRefGroup": "products"},
                "group": {"children": []},
                "products": {"children": []},
                "app": {"name": "Example", "productType": "com.apple.product-type.application",
                        "buildPhases": ["sources", "resources"], "productReference": "product",
                        "buildConfigurationList": "configs"},
                "configs": {"buildConfigurations": ["debug", "release"]},
                "debug": {"buildSettings": {"IPHONEOS_DEPLOYMENT_TARGET": "18.0"}},
                "release": {"buildSettings": {"IPHONEOS_DEPLOYMENT_TARGET": "18.0"}},
                "sources": {"isa": "PBXSourcesBuildPhase", "files": []},
                "resources": {"isa": "PBXResourcesBuildPhase", "files": []},
                "product": {"path": "Example.app"},
            },
        }
        scenario = {"version": 1, "project": "Example.xcodeproj", "target": "Example",
                    "steps": [{"id": "launch", "action": "launch", "wait": {"snapshot": {"fixtures": [0], "changed": False}}},
                              {"id": "tap", "action": "tap", "element": {"type": "button"}, "wait": {"type": "button"}}],
                    "fixtures": [{"method": "GET", "url": "https://example.invalid",
                                  "file": "fixtures/a.json", "contentType": "application/json"},
                                 {"method": "GET", "url": "https://example.invalid/later",
                                  "file": "fixtures/a.json", "contentType": "application/json"}]}
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            work = root / "work"
            app = root / "apps/example"
            project_file = app / "src/Example.xcodeproj/project.pbxproj"
            project_file.parent.mkdir(parents=True)
            original = plistlib.dumps(project)
            project_file.write_bytes(original)
            (app / "fixtures").mkdir()
            (app / "fixtures/a.json").write_text("{}")
            (app / "scenario.json").write_text(json.dumps(scenario))
            commands = []
            expected_count = 1
            serve_later = False
            first_reading = "true"

            def command(argv, **kwargs):
                commands.append(argv)
                if argv[0] == "plutil":
                    return original.decode()
                self.assertEqual(argv[0], "xcodebuild")
                copied = work / "src/Example.xcodeproj/project.pbxproj"
                objects = plistlib.loads(copied.read_bytes())["objects"]
                test_target = next(obj for obj in objects.values()
                                   if obj.get("name") == "NashiScenario"
                                   and obj.get("isa") == "PBXNativeTarget")
                test_config = objects[test_target["buildConfigurationList"]]["buildConfigurations"][0]
                test_sources = next(objects[key] for key in test_target["buildPhases"]
                                    if objects[key]["isa"] == "PBXSourcesBuildPhase")
                self.assertEqual({Path(objects[objects[key]["fileRef"]]["path"]).name
                                  for key in test_sources["files"]}, {"ScenarioTests.swift", "SnapshotSelection.swift"})
                for key in ("debug", "release", test_config):
                    self.assertEqual(objects[key]["buildSettings"]["IPHONEOS_DEPLOYMENT_TARGET"],
                                     pin["runtime"]["version"])
                    self.assertEqual(objects[key]["buildSettings"]["ONLY_ACTIVE_ARCH"], "YES")
                entitled = work / "kit/entitlements.plist"
                for key in ("debug", "release"):
                    settings = objects[key]["buildSettings"]
                    self.assertEqual(settings["OTHER_LDFLAGS"][-8:], ["-Xlinker", "-sectcreate", "-Xlinker", "__TEXT",
                                                                      "-Xlinker", "__entitlements", "-Xlinker", '"%s"' % entitled])
                    self.assertEqual((settings["ENABLE_DEBUG_DYLIB"], settings["CODE_SIGN_ENTITLEMENTS"]), ("NO", ""))
                self.assertEqual(plistlib.loads(entitled.read_bytes())["application-identifier"], "NASHIORACL.dev.nashi.OracleScenario")
                self.assertNotIn("OTHER_LDFLAGS", objects[test_config]["buildSettings"])
                for option, path in (("-packageCachePath", work / "package-cache"),
                                     ("-clonedSourcePackagesDirPath", work / "source-packages")):
                    self.assertEqual(argv[argv.index(option) + 1], path)
                exchange = work / "exchange"
                selected = json.loads((exchange / "scenario.json").read_text())
                self.assertEqual(selected["steps"], scenario["steps"][:expected_count])
                self.assertEqual(selected["fixtures"], scenario["fixtures"])
                (exchange / "served-0").touch()
                if serve_later:
                    (exchange / "served-1").touch()
                for index in range(expected_count):
                    (exchange / ("tree-%d.json" % index)).write_text(json.dumps({
                        "schema": app_scenario.run.RESULT_SCHEMA, "probe": "App/Scenario/Step",
                        "screenshots": [], "records": [{"kind": "snapshot", "key": "tree", "value": {}}]}))
                if first_reading is not None:
                    (exchange / "first-reading-0.txt").write_text(first_reading)
                return ""

            # Both apps are installed: only the scenario's own may go, with the data it left.
            removed = []
            emptied = []
            installed = subprocess.CompletedProcess([], 0, plistlib.dumps(
                {"dev.nashi.OracleScenario": {}, app_tree.BUNDLE_ID: {}}), b"")

            def simctl(arguments, what, timeout=HANG_LIMIT):
                if arguments[0] == "uninstall":
                    removed.append(arguments[1:])
                if arguments[0] == "keychain":
                    emptied.append(arguments[1:])
                return "installed apps"

            with patch.object(app_scenario, "command", side_effect=command), \
                    patch.object(app_scenario.run, "public_class_names", return_value={"UIWindow"}), \
                    patch.object(app_scenario.run, "swift_sources", return_value=["ProbeKit.swift"]), \
                    patch.object(app_scenario.run, "swiftc", return_value=(0, "")) as swiftc, \
                    patch.object(app_scenario.run, "prepare_simulator", return_value="device"), \
                    patch.object(app_scenario.run, "simctl", side_effect=simctl), \
                    patch.object(app_tree.subprocess, "run", return_value=installed):
                steps, digest, unmatched = app_scenario.execute(root, work, "example", pin, limit=1)
                self.assertEqual(digest, app_scenario.run.sha256((app / "scenario.json").read_bytes()))
                self.assertEqual(unmatched, [])
                self.assertEqual(steps, [{"id": "launch", "tree": {}, "waitHeldAtFirstReading": True}])
                expected_count = 2
                with self.assertRaisesRegex(app_scenario.run.Stop, "served fixture https://example.invalid/later"):
                    app_scenario.execute(root, work, "example", pin)
                serve_later = True
                steps, digest, unmatched = app_scenario.execute(root, work, "example", pin)
                self.assertEqual(steps, [{"id": "launch", "tree": {}, "waitHeldAtFirstReading": True},
                                         {"id": "tap", "tree": {}}])
                self.assertEqual(unmatched, [])
                self.assertEqual(project_file.read_bytes(), original)
                fixture = root / ".build/app-scenarios/example"
                fixture.parent.mkdir(parents=True)
                app.rename(fixture)
                expected_count = 1
                first_reading = "false"
                steps, digest, unmatched = app_scenario.execute(root, work, "example", pin, limit=1, fixture=True)
                self.assertEqual(steps, [{"id": "launch", "tree": {}, "waitHeldAtFirstReading": False}])
                self.assertEqual(digest, app_scenario.run.sha256((fixture / "scenario.json").read_bytes()))
                self.assertEqual(unmatched, [])
                for first_reading, said in (("yes", "invalid first reading"), (None, "first reading")):
                    with self.subTest(first_reading=first_reading), self.assertRaisesRegex(app_scenario.run.Stop, said):
                        app_scenario.execute(root, work, "example", pin, limit=1, fixture=True)
            def failing(argv, **kwargs):
                if argv[0] == "plutil":
                    return original.decode()
                (work / "exchange/app-state.txt").write_text("launch: runningForeground (4)\n")
                raise app_scenario.run.Stop(app_scenario.run.EXIT_FAILED, "xcodebuild failed")

            with patch.object(app_scenario, "command", side_effect=failing), \
                    patch.object(app_scenario.run, "public_class_names", return_value={"UIWindow"}), \
                    patch.object(app_scenario.run, "swift_sources", return_value=["ProbeKit.swift"]), \
                    patch.object(app_scenario.run, "swiftc", return_value=(0, "")), \
                    patch.object(app_scenario.run, "prepare_simulator", return_value="device"), \
                    patch.object(app_scenario.run, "simctl", return_value="installed apps"), \
                    patch.object(app_tree.subprocess, "run", return_value=installed), \
                    self.assertRaises(app_scenario.run.Stop) as failure:
                app_scenario.execute(root, work, "example", pin, limit=1, fixture=True)
            self.assertTrue(failure.exception.message.startswith(
                "Failed step: launch\nLabels of the last tree the app showed:\n  (no tree recorded)\n\n"
                "App state: launch: runningForeground"), failure.exception.message)
            self.assertEqual([argv[0] for argv in commands], ["plutil", "xcodebuild"] * 6)
            # Before and after each of the six runs.
            self.assertEqual(removed, [["device", "dev.nashi.OracleScenario"]] * 12)
            self.assertEqual(emptied, [["device", "reset"]] * 6)
            self.assertEqual(swiftc.call_args.args[0], pin)
            self.assertEqual((fixture / "src/Example.xcodeproj/project.pbxproj").read_bytes(), original)


def request_live(app, *, steps=None, fixture=False, source_directory=None):
    args = [str(ROOT / "harness/oracle-request"), "--kind", "app-scenario",
            "--checkout-daemon", "--timeout", str(24 * HANG_LIMIT)]
    args += ["--source-directory", source_directory] if source_directory else ["--app", app]
    if steps is not None:
        args += ["--steps", str(steps)]
    if fixture:
        args.append("--fixture")
    return subprocess.run(args, cwd=ROOT, capture_output=True, text=True, timeout=25 * HANG_LIMIT)


def compare_live_minimal(diagnostic, *, interactions=False):
    # The landing flow owns this invocation. The directory and recording are temporary,
    # and the recording is written only from the successful oracle response.
    fixtures = ROOT / ".build/app-scenarios"
    fixtures.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="minimal-scenario-", dir=fixtures) as scratch:
        app = Path(scratch)
        minimal_scenario.create(app, launch_only=not interactions, live_interactions=interactions)
        if not interactions:
            # A request as large as a private app's assets make it, within the time limits of one.
            minimal_scenario.add_ballast(app)
        if interactions:
            relative = str(app.relative_to(ROOT))
            captured = request_live(None, source_directory=relative)
        else:
            captured = request_live(app.name, steps=1, fixture=True)
        if captured.returncode:
            return failed_live(captured, diagnostic)
        try:
            steps = json.loads(captured.stdout)["steps"]
            expected = ["launch", "tap", "element-tap", "type"] if interactions else ["launch"]
            if [step["id"] for step in steps] != expected:
                raise ValueError("unexpected own-app step IDs")
            if interactions:
                hit = "Scenario: hit"
                typed = ["Scenario: typed " + character for character in "abc"]
                expected_logs = [[], [hit], [hit, hit], [hit, hit] + typed]
                if [step.get("logs") for step in steps] != expected_logs:
                    raise ValueError("the oracle app did not log the two hits and typed text in order")
                if minimal_scenario.input_text(steps[-1]["tree"]) != "abc":
                    raise ValueError("the oracle app did not display the typed text")
        except (ValueError, KeyError, TypeError) as error:
            diagnostic.parent.mkdir(parents=True, exist_ok=True)
            diagnostic.write_text(captured.stdout, encoding="utf-8")
            print(f"Oracle own-app scenario: {error}")
            return 1
        (app / "recorded-trees.json").write_text(captured.stdout, encoding="utf-8")
        args = (["--source-directory", relative] if interactions else
                [app.name, "--steps", "0", "--fixture"])
        result = subprocess.run([str(ROOT / "tools/app-scenario"), *args], cwd=ROOT,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        print(result.stdout, end="")
        if result.stderr:
            print(result.stderr, end="")
        if result.returncode:
            diagnostic.parent.mkdir(parents=True, exist_ok=True)
            diagnostic.write_text(captured.stdout + "\n" + result.stdout + result.stderr, encoding="utf-8")
            print("Complete oracle app-scenario replay failure: " + str(diagnostic))
            return result.returncode
        print("oracle minimal app: point tap, element tap and type snapshots and logs matched" if interactions else "oracle minimal app: launch snapshot matched")
        return 0


def failed_live(done, diagnostic):
    output = done.stdout + done.stderr
    diagnostic.parent.mkdir(parents=True, exist_ok=True)
    diagnostic.write_text(output, encoding="utf-8")
    try:
        result = json.loads(done.stdout)
        if not isinstance(result, dict) or result.get("ok") is not False or not isinstance(result.get("error"), str):
            raise ValueError("missing failure diagnostic")
        print(result["error"])
        if done.stderr:
            print(done.stderr)
    except ValueError as error:
        print("Invalid oracle app-scenario failure response: " + str(error))
        print(output)
    print("Complete oracle app-scenario failure: " + str(diagnostic))
    return done.returncode


def live():
    diagnostic = ROOT / ".build/oracle-app-scenario-live-failure.txt"
    diagnostic.unlink(missing_ok=True)
    recorded = ROOT / ".build/oracle-app-scenario-recorded-trees.json"
    recorded.unlink(missing_ok=True)
    clone = subprocess.run([str(ROOT / "tools/clone-apps"), "clean-architecture-swiftui"], cwd=ROOT)
    if clone.returncode:
        return clone.returncode
    done = request_live("clean-architecture-swiftui")
    recorded.parent.mkdir(parents=True, exist_ok=True)
    recorded.write_text(done.stdout, encoding="utf-8")
    if done.returncode:
        status = failed_live(done, diagnostic)
        print(f"Live oracle result retained at {recorded}.", flush=True)
        return status
    print(f"Live oracle result retained at {recorded}.", flush=True)
    result = json.loads(done.stdout)
    test = unittest.TestCase()
    test.assertIs(result["ok"], True)
    test.assertEqual(result["schema"], 1)
    test.assertIsInstance(result["unmatched_requests"], list)
    test.assertEqual([step["id"] for step in result["steps"]],
                     ["launch", "search", "country", "flag", "close", "back"])
    try:
        live_inventory = first_app_trees.render_file(recorded, ROOT)
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f'Invalid live first-app trees at {recorded}: {error}')
        return 1
    try:
        committed = first_app_trees.strict_json(first_app_trees.read_regular(ROOT / first_app_trees.RECORD), "recorded trees")
        if [step["id"] for step in committed["steps"]] != [step["id"] for step in result["steps"]]:
            raise ValueError("the committed recording must include every scenario step")
        if not app_scenario.run.scenario_first_reading_valid(committed["steps"][0], "launch"):
            raise ValueError("the committed recording lacks waitHeldAtFirstReading for step launch; "
                             f"the live response is retained at {recorded}")
        rendered = first_app_trees.render_file(ROOT / first_app_trees.RECORD, ROOT)
        if first_app_trees.read_regular(ROOT / first_app_trees.DOCUMENT).decode('utf-8') != rendered:
            raise ValueError('the committed tree inventory differs from its recorded trees')
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f'first-app-trees: {error}')
        print(live_inventory)
        return 1
    print("oracle app-scenario: all step snapshots validated")
    status = compare_live_minimal(diagnostic)
    return status or compare_live_minimal(diagnostic, interactions=True)


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        sys.exit(live())
    unittest.main()
