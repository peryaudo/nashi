#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of oracle/run.sh (PROMPT.md §7.2) against stand-ins for the Mac's tools.

Every test starts the real oracle/run.sh on a tree of its own, with fake_tools.py standing in
for xcrun, xcodebuild, sw_vers, and codesign. What is expected is what
oracle/OracleHost/README.md and tools/comparator/README.md say, not what run.py does.
"""
import copy
import hashlib
import importlib.machinery
import importlib.util
import json
import os
import plistlib
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
RUN = os.path.join(REPO, "oracle", "run.sh")

RUNTIME = "com.apple.CoreSimulator.SimRuntime.iOS-26-2"
DEVICE_TYPE = "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
DEVICE_NAME = "Nashi-Oracle-iPhone-17"
REGULAR = b"regular font bytes"
BOLD = b"bold font bytes"
LIBERATION = ("LiberationSans-Regular.ttf", "LiberationSans-Bold.ttf")
PIN = {
    "pinned_on": "2026-11-23",
    "xcode": {"version": "26.3", "build": "17C529"},
    "macos": {"version": "15.7.4", "build": "24G517"},
    "oracle_swift": "6.2.4",
    "runtime": {"name": "iOS 26.2", "version": "26.2", "build": "23C54", "identifier": RUNTIME},
    "device": {"name": "iPhone 17", "identifier": DEVICE_TYPE, "simulator_name": DEVICE_NAME},
    "locale": "en_US_POSIX",
    "timezone": "UTC",
    "linux_swift": "6.4.3",
    "test_fonts": {
        "family": "Test",
        "regular": {"file": "conformance/fonts/Test-Regular.ttf", "sha256": hashlib.sha256(REGULAR).hexdigest()},
        "bold": {"file": "conformance/fonts/Test-Bold.ttf", "sha256": hashlib.sha256(BOLD).hexdigest()},
    },
}
MACHINE = {
    "xcodebuild": "Xcode 26.3\nBuild version 17C529",
    "macos_version": "15.7.4",
    "macos_build": "24G517",
    "swift": "swift-driver version: 1.127 Apple Swift version 6.2.4 (swiftlang-6.2.4.1.4 clang-1700.6.4.2)\nTarget: arm64-apple-macosx15.0",
    "runtimes": [
        {"identifier": "com.apple.CoreSimulator.SimRuntime.iOS-18-6", "name": "iOS 18.6", "version": "18.6", "buildversion": "22G86", "isAvailable": True},
        {"identifier": RUNTIME, "name": "iOS 26.2", "version": "26.2", "buildversion": "23C54", "isAvailable": True},
    ],
    "devicetypes": [
        {"identifier": "com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro", "name": "iPhone 17 Pro"},
        {"identifier": DEVICE_TYPE, "name": "iPhone 17"},
    ],
    "devices": {RUNTIME: [{"udid": "OTHER-1", "name": "iPhone 17", "state": "Shutdown", "isAvailable": True, "deviceTypeIdentifier": DEVICE_TYPE}]},
}
DEDICATED = {"udid": "DEDICATED-1", "name": DEVICE_NAME, "state": "Shutdown", "isAvailable": True, "deviceTypeIdentifier": DEVICE_TYPE}
STATUSES = {"golden", "quarantined", "build_error", "crash", "timeout", "error"}
HELD = "hold" + "out"
# What README "Report" says report.json and standard error carry in place of what names the holdout.
POINTER = "the run stopped; it names a %s probe, so why is in conformance/%s/report.json below --work" % (HELD, HELD)
WITHHELD_LINE = "[a line that names a %s probe is in the whole report]" % HELD
WITHHELD_LOG = "[this log is the whole console of a launch that also ran a %s probe; it is in the whole report]" % HELD
WITHHELD_EARLIER = re.compile(r"what an earlier run left for this id says the opposite of this run's outcome \([a-z0-9_ ]+\); the whole report names it\Z")


def document(identifier, digest, value, keys=()):
    """The result document the stand-in host writes, as tools/comparator/README.md describes it."""
    return (json.dumps({"probe": identifier, "schema": 1, "source_sha256": digest, "screenshots": list(keys),
                        "records": [{"key": "v", "kind": "value", "value": value}]}, indent=2, sort_keys=True) + "\n").encode()


class OracleRunCase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="nashi-oracle-test-")
        self.addCleanup(shutil.rmtree, self.tmp, True)
        self.root = os.path.join(self.tmp, "root")
        self.out = os.path.join(self.tmp, "out")
        self.work = os.path.join(self.tmp, "work")
        self.state = os.path.join(self.tmp, "state")
        self.bin = os.path.join(self.tmp, "bin")
        for directory in (self.out, self.state, self.bin, os.path.join(self.root, "tools"), os.path.join(self.root, "oracle"),
                          os.path.join(self.root, "api-docs"), os.path.join(self.root, "conformance", "probes"),
                          os.path.join(self.root, "conformance", HELD), os.path.join(self.root, "conformance", "fonts"),
                          os.path.join(self.root, "conformance", "ProbeKit", "Sources")):
            os.makedirs(directory)
        shutil.copy(os.path.join(REPO, "tools", "gen-registry"), os.path.join(self.root, "tools", "gen-registry"))
        self.write("conformance/ProbeKit/Sources/Recorder.swift", b"// ProbeKit\n")
        self.write("conformance/fonts/Test-Regular.ttf", REGULAR)
        self.write("conformance/fonts/Test-Bold.ttf", BOLD)
        self.copy_unregistered_fonts()
        self.write("api-docs/UIKit.json", json.dumps({"symbols": [
            {"name": "UIView", "kind": "class"}, {"name": "UIView.frame", "kind": "property"}, {"name": "UILabel", "kind": "class"},
            {"name": "CGRect", "kind": "struct"}]}).encode())
        self.pin = copy.deepcopy(PIN)
        self.machine = copy.deepcopy(MACHINE)
        self.sources = {}
        for name in ("xcrun", "xcodebuild", "sw_vers", "codesign"):
            path = os.path.join(self.bin, name)
            with open(path, "w") as f:
                f.write("#!/bin/sh\nexec '%s' '%s' %s \"$@\"\n" % (sys.executable, os.path.join(HERE, "fake_tools.py"), name))
            os.chmod(path, 0o755)

    def write(self, relative, data):
        path = os.path.join(self.root, relative)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(data)

    def probe(self, identifier, held=False):
        source = ("import ProbeKit\nfunc probe_%s(_ r: Recorder) { r.record(\"v\", 1) }\n" % identifier.replace("/", "_")).encode()
        self.write("conformance/%s/%s.swift" % (HELD if held else "probes", identifier), source)
        self.sources[identifier] = hashlib.sha256(source).hexdigest()
        return identifier

    def run_oracle(self, *arguments, write_pin=True, work=None, report_file=True):
        if write_pin:
            self.write("oracle/ORACLE_ENV.json", json.dumps(self.pin, indent=2).encode())
        with open(os.path.join(self.state, "machine.json"), "w") as f:
            json.dump(self.machine, f)
        environment = dict(os.environ)
        environment["PATH"] = self.bin + os.pathsep + environment["PATH"]
        environment["FAKE_ORACLE"] = self.state
        environment.pop("SIMCTL_CHILD_TZ", None)
        done = subprocess.run([RUN, "--root", self.root, "--out", self.out, "--work", work or self.work] + list(arguments),
                              stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=environment, timeout=HANG_LIMIT)
        self.stderr = done.stderr.decode()
        try:
            self.report = json.loads(done.stdout.decode())
        except ValueError:
            self.fail("no report on standard output (status %d): %r\n%s" % (done.returncode, done.stdout[:500], self.stderr))
        self.assertEqual(self.report["report"], 1)
        self.assertEqual(self.report["exit"], done.returncode)
        self.assertEqual([p["id"] for p in self.report["probes"]], sorted(p["id"] for p in self.report["probes"]))
        for entry in self.report["probes"]:
            self.assertIn(entry["status"], STATUSES)
            self.assertEqual("golden" in entry, entry["status"] == "golden")
        self.elsewhere = None
        if report_file and os.path.isdir(self.work):
            with open(os.path.join(self.work, "report.json")) as f:
                self.elsewhere = json.load(f)
            self.assert_reports_agree()
        return done.returncode

    def assert_reports_agree(self):
        """README "Report": report.json is the report on standard output, unless the run names the
        holdout; then the whole report is in the holdout's directory, and report.json has the
        public probes, the failed holdout areas, and that file's path."""
        whole = os.path.join(self.work, "conformance", HELD, "report.json")
        if not os.path.lexists(whole):
            self.assertEqual(self.elsewhere, self.report)
            self.assertEqual([p["id"] for p in self.report["probes"] if p[HELD]], [])
            self.assertFalse(os.path.lexists(os.path.join(self.work, "conformance")))
            return
        with open(whole) as f:
            self.assertEqual(json.load(f), self.report)
        self.assertEqual(set(self.elsewhere), set(self.report) | {HELD + "_report", HELD + "_failed_areas"})
        self.assertEqual(self.elsewhere[HELD + "_report"], "conformance/%s/report.json" % HELD)
        for key in ("report", "exit", "oracle_env_sha256"):
            self.assertEqual(self.elsewhere[key], self.report[key])
        self.assertEqual(self.elsewhere["error"], None if self.report["error"] is None else POINTER)
        areas = self.elsewhere[HELD + "_failed_areas"]
        self.assertIsInstance(areas, list)
        kept = [p for p in self.report["probes"] if p[HELD]]
        if self.report["probes"]:  # a run that stopped before it read its probes: the test of that stop states the areas
            self.assertEqual(areas, sorted({"/".join(p["id"].split("/")[:2]) for p in kept if p["status"] != "golden"}))
        public = [p for p in self.report["probes"] if not p[HELD]]
        self.assertEqual(len(self.elsewhere["probes"]), len(public))
        for said, entry in zip(self.elsewhere["probes"], public):
            self.assertEqual(dict(said, detail=""), dict(entry, detail=""))
            for line in said["detail"].split("\n"):
                if line not in (WITHHELD_LINE, WITHHELD_LOG) and not WITHHELD_EARLIER.match(line):
                    self.assertIn(line, entry["detail"].split("\n"))
            for probe in kept:
                for name in (probe["id"], probe["id"].replace("/", "_"), probe["id"].split("/")[2] + ".swift"):
                    self.assertNotIn(name.lower(), said["detail"].lower())

    def entry(self, identifier):
        found = [p for p in self.report["probes"] if p["id"] == identifier]
        self.assertEqual(len(found), 1, self.report)
        return found[0]

    def statuses(self):
        return {p["id"]: p["status"] for p in self.report["probes"]}

    def calls(self, *prefix):
        try:
            with open(os.path.join(self.state, "calls.jsonl")) as f:
                calls = [json.loads(line) for line in f]
        except FileNotFoundError:
            return []
        return [c for c in calls if [c["tool"]] + c["args"][:len(prefix) - 1] == list(prefix)]

    def launches(self):
        return self.calls("xcrun", "simctl", "launch")

    def builds(self):
        return self.calls("xcrun", "--sdk", "iphonesimulator", "swiftc")

    def written(self):
        """Every file below --out, as relative paths."""
        found = []
        for base, _, files in os.walk(self.out):
            found.extend(os.path.relpath(os.path.join(base, name), self.out) for name in files)
        return sorted(found)

    def golden(self, identifier, held=False):
        return os.path.join("conformance", "goldens", "_" + HELD if held else "", identifier + ".json")

    def quarantine_lines(self):
        with open(os.path.join(self.out, "conformance", "quarantine.txt")) as f:
            return f.read().splitlines()

    def copy_unregistered_fonts(self):
        os.makedirs(os.path.join(self.root, "conformance", "fonts"), exist_ok=True)
        for name in LIBERATION:  # run.py pins their bytes itself
            shutil.copy(os.path.join(REPO, "conformance", "fonts", name), os.path.join(self.root, "conformance", "fonts", name))

    def reset(self):
        """A machine and an output tree on which nothing has run yet."""
        for path in (self.out, self.state):
            shutil.rmtree(path)
            os.makedirs(path)

    def assert_nothing_ran(self):
        self.assertEqual(self.builds(), [])
        self.assertEqual(self.calls("xcrun", "simctl", "create"), [])
        self.assertEqual(self.calls("xcrun", "simctl", "install"), [])
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.written(), [])


class Goldens(OracleRunCase):
    def test_three_agreeing_runs_make_goldens_in_both_sets(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/kept", held=True)
        self.probe("Foundation/Data/not_asked")
        status = self.run_oracle(b, a)
        self.assertEqual(status, 0, self.stderr)
        self.assertEqual(self.statuses(), {a: "golden", b: "golden"})
        self.assertEqual(self.written(), sorted([self.golden(a), self.golden(b, held=True)]))
        for identifier, held in ((a, False), (b, True)):
            with open(os.path.join(self.out, self.golden(identifier, held)), "rb") as f:
                self.assertEqual(f.read(), document(identifier, self.sources[identifier], 1))
            entry = self.entry(identifier)
            self.assertEqual(entry["golden"], self.golden(identifier, held))
            self.assertEqual(entry["holdout"], held)
            self.assertEqual(entry["source_sha256"], self.sources[identifier])
        with open(os.path.join(self.root, "oracle", "ORACLE_ENV.json"), "rb") as f:
            self.assertEqual(self.report["oracle_env_sha256"], hashlib.sha256(f.read()).hexdigest())
        self.assertIsNone(self.report["error"])
        self.assertEqual(len(self.launches()), 3)
        with open(os.path.join(self.state, "counts.json")) as f:
            self.assertEqual(json.load(f), {a: 3, b: 3})

    def test_the_host_is_launched_in_the_pinned_locale_and_time_zone(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        for call in self.launches():
            arguments = call["args"]
            self.assertEqual(arguments[arguments.index("-AppleLocale") + 1], "en_US_POSIX")
            self.assertEqual(arguments[arguments.index("-AppleLanguages") + 1], "(en)")
            self.assertEqual(call["tz"], "UTC")
            self.assertEqual(arguments[4:6], ["FAKE-0000-0002", "dev.nashi.OracleHost"])

    def test_the_app_is_built_for_the_pinned_runtime_with_fonts_and_class_names(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        builds = self.builds()
        self.assertEqual(len(builds), 2)
        for call in builds:
            target = call["args"][call["args"].index("-target") + 1]
            self.assertRegex(target, r"\A(arm64|x86_64)-apple-ios26\.2-simulator\Z")
            self.assertEqual(call["args"][call["args"].index("-swift-version") + 1], "6")
        self.assertIn(os.path.join(self.root, "conformance", "ProbeKit", "Sources", "Recorder.swift"), builds[0]["args"])
        archive = builds[0]["args"][builds[0]["args"].index("-o") + 1]
        link = builds[1]["args"]
        index = link.index("-force_load")
        self.assertEqual(link[index - 1:index + 3], ["-Xlinker", "-force_load", "-Xlinker", archive])
        sources = [a for a in builds[1]["args"] if a.endswith(".swift")]
        self.assertEqual(sorted(os.path.basename(s) for s in sources),
                         ["HostRun.swift", "RegisteredProbes.swift", "SnapshotSelfTest.swift", "count.swift", "main.swift"])
        installed = os.path.join(self.state, "installed")
        with open(os.path.join(installed, "Info.plist"), "rb") as f:
            info = plistlib.load(f)
        self.assertEqual(info["CFBundleExecutable"], "OracleHost")
        self.assertEqual(info["MinimumOSVersion"], "26.2")
        self.assertEqual(info["UIAppFonts"], ["Test-Regular.ttf", "Test-Bold.ttf"])
        with open(os.path.join(installed, "Test-Bold.ttf"), "rb") as f:
            self.assertEqual(f.read(), BOLD)
        for name in LIBERATION:  # in the bundle and, by the list above, not registered
            with open(os.path.join(installed, name), "rb") as f, open(os.path.join(REPO, "conformance", "fonts", name), "rb") as original:
                self.assertEqual(f.read(), original.read())
        with open(os.path.join(installed, "public-classes.txt")) as f:
            self.assertEqual(f.read(), "UILabel\nUIView\n")
        self.assertEqual(len(self.calls("codesign")), 1)

    def test_the_staged_source_is_the_source_that_was_hashed(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        with open(os.path.join(self.work, "stage", "conformance", "probes", a + ".swift"), "rb") as f:
            self.assertEqual(hashlib.sha256(f.read()).hexdigest(), self.sources[a])
        with open(os.path.join(self.out, self.golden(a))) as f:
            self.assertEqual(json.load(f)["source_sha256"], self.sources[a])

    def test_ids_come_from_the_file_too(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/other")
        listed = os.path.join(self.tmp, "ids.txt")
        with open(listed, "w") as f:
            f.write("%s\n\n" % b)
        self.assertEqual(self.run_oracle("--ids-file", listed, a), 0, self.stderr)
        self.assertEqual(self.statuses(), {a: "golden", b: "golden"})

    def test_a_golden_replaces_the_one_of_an_earlier_run(self):
        a = self.probe("Foundation/Data/count")
        path = os.path.join(self.out, self.golden(a))
        os.makedirs(os.path.dirname(path))
        with open(path, "w") as f:
            f.write("old")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        with open(path, "rb") as f:
            self.assertEqual(f.read(), document(a, self.sources[a], 1))
        self.assertEqual(os.listdir(os.path.dirname(path)), ["count.json"])

    def test_screenshots_stay_out_of_the_tree_of_goldens(self):
        a = self.probe("UIKit/View/shot")
        self.machine["probes"] = {a: {"screenshots": ["whole", "part.1"]}}
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(self.entry(a)["screenshots"], ["shots/UIKit/View/shot/whole.png", "shots/UIKit/View/shot/part.1.png"])
        with open(os.path.join(self.work, "shots", "UIKit", "View", "shot", "whole.png"), "rb") as f:
            self.assertEqual(f.read(), b"\x89PNG\r\n\x1a\nwhole run 1")
        self.assertEqual(self.written(), [self.golden(a)])
        with open(os.path.join(self.out, self.golden(a)), "rb") as f:
            self.assertEqual(f.read(), document(a, self.sources[a], 1, ["whole", "part.1"]))


class Keychain(OracleRunCase):
    """oracle/README.md, "The keychain"."""

    def links(self):
        """The host's link commands, with the entitlements each one puts into the executable."""
        found = []
        for call in self.builds():
            arguments = call["args"]
            if arguments[arguments.index("-module-name") + 1] == "OracleHost":
                found.append((arguments, arguments.index("-sectcreate") if "-sectcreate" in arguments else None))
        return found

    def test_only_a_listed_area_gets_the_host_that_may_use_the_keychain(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Security/GenericPasswords/add")
        self.assertEqual(self.run_oracle(b, a), 0, self.stderr)
        self.assertEqual(self.statuses(), {a: "golden", b: "golden"})
        self.assertEqual({p["id"]: p.get("keychain") for p in self.report["probes"]}, {a: None, b: True})
        (ordinary, none), (variant, index) = self.links()
        self.assertIsNone(none)
        self.assertNotIn("__entitlements", ordinary)
        self.assertEqual(variant[index - 1:index + 6:2], ["-Xlinker"] * 4)
        self.assertEqual(variant[index:index + 5:2], ["-sectcreate", "__TEXT", "__entitlements"])
        self.assertEqual(sorted(os.path.basename(s) for s in ordinary if s.endswith(".swift")).count("add.swift"), 0)
        self.assertEqual(sorted(os.path.basename(s) for s in variant if s.endswith(".swift")).count("count.swift"), 0)
        with open(variant[index + 6], "rb") as f:
            self.assertEqual(plistlib.load(f), {"application-identifier": "NASHIORACL.dev.nashi.OracleHost",
                                                 "keychain-access-groups": ["NASHIORACL.dev.nashi.OracleHost"]})
        self.assertEqual(len(self.launches()), 6)

    def test_every_launch_of_a_listed_probe_runs_it_alone_on_an_emptied_keychain(self):
        a = self.probe("Security/GenericPasswords/add")
        b = self.probe("Security/GenericPasswords/read", held=True)
        self.machine["probes"] = {name: {"leaves_keychain_item": True} for name in (a, b)}
        with open(os.path.join(self.state, "keychain.json"), "w") as f:
            json.dump(["left by an earlier job"], f)
        self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
        for identifier, held in ((a, False), (b, True)):
            with open(os.path.join(self.out, self.golden(identifier, held)), "rb") as f:
                self.assertEqual(f.read(), document(identifier, self.sources[identifier], 0))
        self.assertEqual(len(self.launches()), 6)
        order = [c["args"][1] for c in self.calls("xcrun", "simctl") if c["args"][1] in ("keychain", "launch")]
        self.assertEqual(order, ["keychain", "launch"] * 6)

    def test_the_ordinary_host_leaves_the_keychain_alone(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(self.calls("xcrun", "simctl", "keychain"), [])
        self.assertEqual([arguments for arguments, index in self.links() if index is not None], [])

    def test_a_keychain_that_cannot_be_emptied_ends_the_run_before_any_launch(self):
        a = self.probe("Security/GenericPasswords/add")
        self.machine["simctl_fails"] = "keychain"
        self.assertNotEqual(self.run_oracle(a), 0)
        self.assertIn("emptying the keychain", self.report["error"])
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.written(), [])


class Quarantine(OracleRunCase):
    def test_a_run_that_differs_quarantines_and_makes_no_golden(self):
        for values in ([1, 1, 2], [1, 2, 1], [2, 1, 1], [1, 1.0, 1]):
            with self.subTest(values=values):
                self.reset()
                a = self.probe("Foundation/Data/flaky")
                b = self.probe("Foundation/Data/steady")
                self.machine["probes"] = {a: {"values": values}}
                self.assertEqual(self.run_oracle(a, b), 1, self.stderr)
                self.assertEqual(self.statuses(), {a: "quarantined", b: "golden"})
                self.assertEqual(self.written(), sorted([self.golden(b), "conformance/quarantine.txt"]))
                self.assertEqual(self.quarantine_lines(), ["Foundation/Data/flaky oracle: 3 runs did not agree"])

    def test_the_line_is_appended_once_and_after_what_is_there(self):
        a = self.probe("Foundation/Data/flaky")
        b = self.probe("Foundation/Data/listed")
        self.machine["probes"] = {a: {"values": [1, 2, 3]}, b: {"values": [1, 2, 3]}}
        os.makedirs(os.path.join(self.out, "conformance"))
        with open(os.path.join(self.out, "conformance", "quarantine.txt"), "w") as f:
            f.write("# kept\nFoundation/Data/listed an earlier note")
        self.assertEqual(self.run_oracle(a, b), 1, self.stderr)
        expected = ["# kept", "Foundation/Data/listed an earlier note", "Foundation/Data/flaky oracle: 3 runs did not agree"]
        self.assertEqual(self.quarantine_lines(), expected)
        self.assertEqual(self.statuses(), {a: "quarantined", b: "quarantined"})
        os.remove(os.path.join(self.state, "counts.json"))  # the stand-in's count of runs, so that the runs differ again
        self.assertEqual(self.run_oracle(a, b), 1, self.stderr)
        self.assertEqual(self.quarantine_lines(), expected)

    def held_quarantine_lines(self):
        with open(os.path.join(self.out, "conformance", "goldens", "_" + HELD, "quarantine.txt")) as f:
            return f.read().splitlines()

    def test_the_line_of_a_holdout_probe_goes_to_the_holdouts_list_and_never_to_the_public_one(self):
        """PROMPT.md §7.4: conformance/quarantine.txt is read by every role, so no holdout id is written there."""
        a = self.probe("Foundation/Data/flaky")
        h = self.probe("Foundation/Data/held_flaky", held=True)
        k = self.probe("Foundation/Data/held_steady", held=True)
        self.machine["probes"] = {a: {"values": [1, 2, 3]}, h: {"values": [1, 2, 3]}}
        self.assertEqual(self.run_oracle(a, h, k), 1, self.stderr)
        self.assertEqual(self.statuses(), {a: "quarantined", h: "quarantined", k: "golden"})
        self.assertEqual(self.quarantine_lines(), ["Foundation/Data/flaky oracle: 3 runs did not agree"])
        self.assertEqual(self.held_quarantine_lines(), ["Foundation/Data/held_flaky oracle: 3 runs did not agree"])
        public_list = os.path.join("conformance", "quarantine.txt")
        held_list = os.path.join("conformance", "goldens", "_" + HELD, "quarantine.txt")
        self.assertEqual(self.written(), sorted([self.golden(k, True), public_list, held_list]))
        self.assertNotIn("held_", "\n".join(self.quarantine_lines()))
        # Once more: each list has its line once, and a holdout run alone makes no public list.
        os.remove(os.path.join(self.state, "counts.json"))
        self.assertEqual(self.run_oracle(a, h, k), 1, self.stderr)
        self.assertEqual(self.held_quarantine_lines(), ["Foundation/Data/held_flaky oracle: 3 runs did not agree"])
        self.reset()
        h = self.probe("Foundation/Data/held_flaky", held=True)
        self.machine["probes"] = {h: {"values": [1, 2, 3]}}
        self.assertEqual(self.run_oracle(h), 1, self.stderr)
        self.assertEqual(self.written(), [held_list])

    def test_a_line_in_either_list_keeps_a_probe_of_either_set_from_a_golden(self):
        public_list = os.path.join(self.out, "conformance", "quarantine.txt")
        held_list = os.path.join(self.out, "conformance", "goldens", "_" + HELD, "quarantine.txt")
        for index, (listing, held) in enumerate(((public_list, True), (held_list, False), (held_list, True))):
            with self.subTest(listing=os.path.relpath(listing, self.out), held=held):
                identifier = "Foundation/Data/listed_%d" % index
                self.reset()
                a = self.probe(identifier, held=held)
                os.makedirs(os.path.dirname(listing), exist_ok=True)
                with open(listing, "w") as f:
                    f.write(identifier + " an earlier note\n")
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertIn("the 3 runs agreed, and %s lists the probe as quarantined" % listing, self.entry(a)["detail"])
                self.assertEqual(self.written(), [os.path.relpath(listing, self.out)])
                self.assertNotIn("_" + HELD, json.dumps(self.elsewhere))
                if (listing, held) == (held_list, False):  # that the holdout's list names it is in the whole report only
                    self.assertRegex(self.elsewhere["probes"][0]["detail"], WITHHELD_EARLIER)
                # A run that disagrees adds no second line, in either list.
                self.reset()
                a = self.probe(identifier, held=held)
                os.makedirs(os.path.dirname(listing), exist_ok=True)
                with open(listing, "w") as f:
                    f.write(identifier + " an earlier note\n")
                self.machine["probes"] = {a: {"values": [1, 2, 3]}}
                self.assertEqual(self.run_oracle(a), 1, self.stderr)
                self.assertEqual(self.written(), [os.path.relpath(listing, self.out)])
                with open(listing) as f:
                    self.assertEqual(f.read(), identifier + " an earlier note\n")

    def test_a_holdout_quarantine_list_that_is_not_a_regular_file_stops_before_any_golden(self):
        for make in (os.mkfifo, os.mkdir, lambda path: os.symlink(os.path.join(self.tmp, "elsewhere.txt"), path)):
            with self.subTest(make=make):
                self.reset()
                a = self.probe("Foundation/Data/steady")
                h = self.probe("Foundation/Data/held_flaky", held=True)
                self.machine["probes"] = {h: {"values": [1, 2, 3]}}
                directory = os.path.join(self.out, "conformance", "goldens", "_" + HELD)
                os.makedirs(directory)
                make(os.path.join(directory, "quarantine.txt"))
                self.assertEqual(self.run_oracle(a, h), 4, self.stderr)
                self.assertIn("quarantine", self.report["error"])
                self.assertFalse(os.path.lexists(os.path.join(self.out, self.golden(a))))
                self.assertFalse(os.path.lexists(os.path.join(self.tmp, "elsewhere.txt")))
                self.assertFalse(os.path.lexists(os.path.join(self.out, "conformance", "quarantine.txt")))

    def test_a_quarantine_list_that_is_not_a_regular_file_stops_before_any_golden(self):
        def link(path):
            os.symlink(os.path.join(self.tmp, "elsewhere.txt"), path)

        def twin(path):
            with open(os.path.join(os.path.dirname(path), "Quarantine.TXT"), "w") as f:
                f.write("")

        for make in (link, os.mkfifo, os.mkdir, twin):
            with self.subTest(entry=make.__name__):
                self.reset()
                a = self.probe("Foundation/Data/flaky")
                b = self.probe("Foundation/Data/steady")
                self.machine["probes"] = {a: {"values": [1, 2, 3]}}
                os.makedirs(os.path.join(self.out, "conformance"))
                path = os.path.join(self.out, "conformance", "quarantine.txt")
                make(path)
                self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                self.assertIn("quarantine", self.report["error"])
                self.assertFalse(os.path.exists(os.path.join(self.out, "conformance", "goldens")))
                self.assertFalse(os.path.exists(os.path.join(self.tmp, "elsewhere.txt")))
                self.assertNotIn("golden", self.statuses().values())


class ProbesThatFail(OracleRunCase):
    def test_repeated_crashes_stop_before_the_next_probe(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(22)]
        self.machine["probes"] = {i: {"crash_on": [1], "crash_message": "same failure"} for i in ids}
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertIs(self.report["repeated_failure"], True)
        self.assertEqual(self.report["error"], "20 consecutive probes ended the host with the same message:\nProbeKit: same failure")
        self.assertEqual(self.statuses(), {i: "crash" if n < 20 else "error" for n, i in enumerate(ids)})
        self.assertEqual(len(self.launches()), 20)
        with open(os.path.join(self.state, "counts.json")) as f:
            self.assertEqual(json.load(f), {i: 1 for i in ids[:20]})

    def test_crash_streak_resets_on_a_different_message_or_completion(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(42)]
        self.machine["probes"] = {i: {"crash_on": [1], "crash_message": "same failure"} for i in ids}
        self.machine["probes"][ids[19]]["crash_message"] = "another failure"
        del self.machine["probes"][ids[39]]
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertIsNone(self.report["error"])
        self.assertEqual(self.statuses(), {i: "golden" if n == 39 else "crash" for n, i in enumerate(ids)})
        self.assertEqual(self.written(), [self.golden(ids[39])])

    def test_repeated_build_errors_stop_in_joint_and_individual_builds(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(32)]
        for individual in (False, True):
            with self.subTest(individual=individual):
                self.reset()
                self.machine["names_one_probe"] = individual
                self.machine["table_errors"] = {i: "invalid reference to probe_" + i.replace("/", "_") for i in ids}
                self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
                self.assertIs(self.report["repeated_failure"], True)
                self.assertEqual(self.report["error"], "20 consecutive probes failed to build with the same message:\nerror: invalid reference to <probe>")
                self.assertEqual(self.statuses(), {i: "build_error" if n < 20 else "error" for n, i in enumerate(ids)})
                self.assertEqual(self.launches(), [])
                if individual:
                    self.assertLess(len(self.probes_built()), 32)
                else:
                    self.assertEqual(len(self.probes_built()), 1)

    def test_build_streak_resets_on_a_different_message_or_probe_that_builds(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(42)]
        self.machine["build_errors"] = {i: "same failure" for i in ids}
        self.machine["build_errors"][ids[19]] = "another failure"
        del self.machine["build_errors"][ids[39]]
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertIsNone(self.report["error"])
        self.assertEqual(self.statuses(), {i: "golden" if n == 39 else "build_error" for n, i in enumerate(ids)})
        self.assertEqual(self.written(), [self.golden(ids[39])])

    def test_repeated_unplaced_diagnostics_stop_individual_builds(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(32)]
        message = "error: compile command failed due to signal 11"
        self.machine["compiler_dies_on"] = {i: message for i in ids}
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertEqual(self.report["error"], "20 consecutive probes failed to build with the same message:\n" + message)
        self.assertEqual(self.statuses(), {i: "build_error" if n < 20 else "error" for n, i in enumerate(ids)})
        self.assertLess(len(self.probes_built()), 32)
        self.assertEqual(self.launches(), [])

    def test_repeated_unplaced_diagnostics_ignore_transient_build_details(self):
        ids = [self.probe("Foundation/Data/p%02d%s" % (n, "_" * (n % 5))) for n in range(32)]
        diagnostics = {}
        for n, identifier in enumerate(ids):
            temporary = ("/private/var/folders/aa/session%02d/T/TemporaryDirectory.random%02d" % (n, n)
                         if n % 2 else "/tmp/session%02d" % n)
            name = identifier.rsplit("/", 1)[-1] + (".swift" if n % 2 else "")
            obj = "%s/%s-%06x.o" % (temporary, name, n)
            function = "probe_" + identifier.replace("/", "_")
            excerpt = 'let source%d = "text%d"\n' % (n, n) + "  moreSource\n" * (n % 3) + "  return source%d" % n
            diagnostics[identifier] = (
                "Undefined symbols for architecture arm64:\n"
                "  \"_missingSymbol\", referenced from:\n"
                "      helper() in %s\n"
                "Program arguments: swift-frontend @SOURCE@ -o @OUTPUT@ -output-file-map %s/map-%06x.json "
                "-module-cache-path /tmp/TemporaryDirectory.cache%02d\n"
                "While compiling @SOURCE@:%d:%d\n"
                "    let value%d = missingSymbol\n"
                "%s^\n"
                'While lowering ([@SOURCE@:%d:%d - line:%d:%d] RangeText="%s")\n'
                'While emitting SIL function "@$s10OracleHost%d%syyF"\n'
                "0 swift-frontend 0x%x helper + %d\n"
                "error: link command failed with exit code 1"
                % (obj, temporary, n, n, n + 2, n + 3, n, " " * (n + 1),
                   n + 2, n + 3, n + 3 + n % 3, n + 4, excerpt,
                   len(function), function, 0x1000 + n, n + 4))
        self.machine["compiler_dies_on"] = diagnostics
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertIs(self.report["repeated_failure"], True)
        self.assertIn("20 consecutive probes failed to build with the same message:", self.report["error"])
        self.assertIn('"_missingSymbol"', self.report["error"])
        self.assertIn('line:<position>] RangeText="<source>"', self.report["error"])
        self.assertIn('While emitting SIL function "@$s10OracleHost<probe>yyF"', self.report["error"])
        self.assertEqual(self.statuses(), {i: "build_error" if n < 20 else "error" for n, i in enumerate(ids)})
        self.assertLess(len(self.probes_built()), 32)
        self.assertEqual(self.launches(), [])

    def test_repeated_unplaced_diagnostics_ignore_the_probe_set_directory(self):
        ids = [self.probe("Foundation/Data/p%02d" % n, held=n % 2 == 1) for n in range(32)]
        message = "While compiling @SOURCE@:3:10\nerror: compile command failed due to signal 11"
        self.machine["compiler_dies_on"] = {i: message for i in ids}
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertIs(self.report["repeated_failure"], True)
        source = os.path.join(self.work, "conformance", HELD, "stage", "<probe>")
        self.assertEqual(self.report["error"], "20 consecutive probes failed to build with the same message:\n"
                         "While compiling %s:<position>\nerror: compile command failed due to signal 11" % source)
        self.assertEqual(self.statuses(), {i: "build_error" if n < 20 else "error" for n, i in enumerate(ids)})
        self.assertLess(len(self.probes_built()), 32)
        self.assertEqual(self.launches(), [])

    def test_different_unplaced_diagnostics_with_the_same_final_error_do_not_stop(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(23)]
        self.machine["compiler_dies_on"] = {
            i: 'While lowering [@SOURCE@:3:10 - line:4:1] RangeText="let value%d = 1\nreturn value%d"\n'
               "ld: Undefined symbols for architecture arm64: _missing%02d\n"
               "error: link command failed with exit code 1" % (n, n, n) for n, i in enumerate(ids[:21])
        }
        # A later joint build with its own failure checks the streak again, including
        # the already decided unplaced diagnostics.
        self.machine["notes_into"] = {ids[21]: ["p22", "func helper() {}"]}
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertIsNone(self.report["error"])
        self.assertNotIn("repeated_failure", self.report)
        self.assertEqual(self.statuses(), {i: "build_error" if n < 22 else "golden" for n, i in enumerate(ids)})
        self.assertEqual(self.written(), [self.golden(ids[-1])])

    def test_a_crash_gets_no_golden_and_its_log_and_spares_the_others(self):
        for run in (1, 2, 3):
            with self.subTest(run=run):
                self.reset()
                a = self.probe("Foundation/Data/a_first")
                b = self.probe("Foundation/Data/b_crash")
                c = self.probe("Foundation/Data/c_last")
                self.machine["probes"] = {b: {"crash_on": [run]}}
                self.assertEqual(self.run_oracle(a, b, c), 1, self.stderr)
                self.assertEqual(self.statuses(), {a: "golden", b: "crash", c: "golden"})
                self.assertEqual(self.written(), sorted([self.golden(a), self.golden(c)]))
                detail = self.entry(b)["detail"]
                self.assertIn("ProbeKit: boom in Foundation/Data/b_crash", detail)
                self.assertTrue(detail.startswith("OracleHost: start Foundation/Data/b_crash"), detail)
                self.assertNotIn("a_first", detail)
                # One more launch for the probes after the crash; the crashed probe is not run again.
                self.assertEqual(len(self.launches()), 4)
                with open(os.path.join(self.state, "counts.json")) as f:
                    self.assertEqual(json.load(f), {a: 3, b: run, c: 3})

    def test_a_timeout_gets_no_golden(self):
        a = self.probe("Foundation/Data/a_slow")
        b = self.probe("Foundation/Data/b_fine")
        self.machine["probes"] = {a: {"timeout_on": [2]}}
        self.assertEqual(self.run_oracle("--timeout", "2.5", a, b), 1, self.stderr)  # limit: input, stated back in the plan
        self.assertEqual(self.statuses(), {a: "timeout", b: "golden"})
        self.assertIn("2.5 seconds", self.entry(a)["detail"])
        self.assertEqual(self.written(), [self.golden(b)])
        with open(os.path.join(self.state, "plans.jsonl")) as f:  # what the stand-in host read from Documents/oracle/plan.json
            plan = json.loads(f.read().splitlines()[-1])
        self.assertEqual(plan["plan"], 1)
        self.assertEqual(plan["timeout_seconds"], 2.5)
        self.assertEqual((plan["locale"], plan["timezone"]), ("en_US_POSIX", "UTC"))
        self.assertRegex(plan["run"], r"\A[A-Za-z0-9_-]+\Z")
        self.assertEqual(plan["probes"], [{"id": b, "source_sha256": self.sources[b]}])

    def test_a_done_line_that_was_not_finished_is_not_a_result(self):
        a = self.probe("Foundation/Data/cut")
        self.machine["probes"] = {a: {"unfinished_done_on": [3]}}
        self.assertEqual(self.run_oracle(a), 1, self.stderr)
        self.assertEqual(self.statuses(), {a: "crash"})
        self.assertEqual(self.written(), [])

    def test_a_host_that_dies_between_probes_is_launched_again(self):
        a = self.probe("Foundation/Data/a_first")
        b = self.probe("Foundation/Data/b_last")
        self.machine["probes"] = {a: {"die_after_on": [1]}}
        self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
        self.assertEqual(len(self.launches()), 4)

    def test_a_build_error_goes_back_with_its_diagnostics(self):
        a = self.probe("Foundation/Data/a_wrong")
        b = self.probe("Foundation/Data/b_right")
        c = self.probe("Foundation/Data/c_untyped", held=True)
        self.machine["build_errors"] = {a: "cannot find 'y' in scope"}
        self.machine["table_errors"] = {c: "cannot convert value of type '(Recorder) async -> ()'"}
        self.machine["warnings"] = {b: "variable was never used"}
        self.assertEqual(self.run_oracle(a, b, c), 1, self.stderr)
        self.assertEqual(self.statuses(), {a: "build_error", b: "golden", c: "build_error"})
        detail = self.entry(a)["detail"]
        self.assertIn("a_wrong.swift:3:9: error: cannot find 'y' in scope", detail)
        self.assertIn("note: declared here", detail)
        self.assertIn("let x = y", detail)
        self.assertNotIn("c_untyped", detail)
        self.assertIn("RegisteredProbes.swift", self.entry(c)["detail"])
        self.assertIn("cannot convert value", self.entry(c)["detail"])
        self.assertEqual(self.written(), [self.golden(b)])
        # ProbeKit once, the host with all three, the host again with the one that compiles.
        builds = self.builds()
        self.assertEqual(len(builds), 3)
        last = [os.path.basename(a) for a in builds[2]["args"] if "/stage/conformance/" in a]
        self.assertEqual(last, ["b_right.swift"])
        # The run names a holdout probe, so the table that lists it is kept in the holdout's directory (PROMPT.md §7.4).
        self.assertFalse(os.path.lexists(os.path.join(self.work, "stage")))
        with open(os.path.join(self.work, "conformance", HELD, "stage", "RegisteredProbes.swift")) as f:
            table = f.read()
        self.assertIn("probe_Foundation_Data_b_right", table)
        self.assertNotIn("a_wrong", table)
        self.assertNotIn("c_untyped", table)
        with open(os.path.join(self.state, "counts.json")) as f:
            self.assertEqual(json.load(f), {b: 3})

    def test_when_no_probe_builds_nothing_is_launched(self):
        a = self.probe("Foundation/Data/a_wrong")
        self.machine["build_errors"] = {a: "cannot find 'y' in scope"}
        self.assertEqual(self.run_oracle(a), 1, self.stderr)
        self.assertEqual(self.statuses(), {a: "build_error"})
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.calls("xcrun", "simctl", "create"), [])

    def failing(self, count, of, held_at=()):
        """`of` probes of one area, the first `count` of which do not compile, each with a
        message of its own. Returns the ids and the messages by id."""
        ids = [self.probe("Foundation/Data/p%02d" % n, held=n in held_at) for n in range(of)]
        messages = {identifier: "cannot find 'missing%02d' in scope" % n for n, identifier in enumerate(ids[:count])}
        self.machine["build_errors"] = messages
        return ids, messages

    def probes_built(self):
        """The probes of each build of the host, in the order of the builds."""
        return [sorted(os.path.basename(a)[:-len(".swift")] for a in build["args"] if "/stage/conformance/" in a)
                for build in self.builds()[1:]]

    def assert_each_has_its_own_diagnostics(self, messages):
        for identifier, message in messages.items():
            detail = self.entry(identifier)["detail"]
            self.assertIn("%s.swift:3:9: error: %s" % (identifier.split("/")[2], message), detail)
            for other in messages.values():
                if other != message:
                    self.assertNotIn(other, detail)

    def test_one_probe_that_does_not_compile_is_decided_in_two_builds_of_the_host(self):
        ids, messages = self.failing(1, of=12)
        self.machine["names_one_probe"] = True
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "build_error" if i in messages else "golden" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertEqual([len(built) for built in self.probes_built()], [12, 11])

    def test_every_probe_is_decided_when_the_compiler_names_one_failing_probe_a_build(self):
        # More failing probes than any fixed number of builds of the whole host could name.
        ids, messages = self.failing(9, of=12, held_at=(4,))
        self.machine["names_one_probe"] = True
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "build_error" if i in messages else "golden" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertEqual(self.written(), sorted(self.golden(i) for i in ids[9:]))
        # All, all but the one named, each of the ten left by itself, and the three that compile.
        names = [i.split("/")[2] for i in ids]
        built = self.probes_built()
        self.assertEqual(built[:2], [names, names[1:]])
        self.assertEqual(sorted(built[2:12]), [[name] for name in names[2:]])
        self.assertEqual(built[12:], [names[9:]])
        with open(os.path.join(self.state, "counts.json")) as f:
            self.assertEqual(json.load(f), {i: 3 for i in ids[9:]})
        # The builds of one probe leave nothing behind, and the app is the one of the last build.
        build = os.path.join(self.work, "conformance", HELD, "build")
        self.assertEqual(sorted(os.listdir(build)), ["OracleHost.app", "ProbeKit.swiftmodule", "libProbeKit.a"])

    def test_every_probe_is_decided_when_none_compiles(self):
        ids, messages = self.failing(12, of=12)
        self.machine["names_one_probe"] = True
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "build_error" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertEqual([len(built) for built in self.probes_built()], [12, 11] + [1] * 10)
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.calls("xcrun", "simctl", "create"), [])
        self.assertEqual(self.written(), [])

    def test_a_compiler_that_names_every_failing_probe_needs_no_build_of_one_probe(self):
        ids, messages = self.failing(9, of=12)
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "build_error" if i in messages else "golden" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertEqual([len(built) for built in self.probes_built()], [12, 3])

    def test_probes_that_compile_alone_and_not_together_are_decided_by_the_builds_after(self):
        ids, messages = self.failing(3, of=6)
        self.machine["names_one_probe"] = True
        self.machine["notes_into"] = {ids[3]: ["p04", "func helper() { let seen = 1 }"]}
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "build_error" if i in ids[:4] else "golden" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertIn("p03.swift:4:6: error: invalid redeclaration of 'helper()'", self.entry(ids[3])["detail"])
        self.assertEqual([len(built) for built in self.probes_built()], [6, 5, 1, 1, 1, 1, 3, 2])
        self.assertEqual(self.probes_built()[-1], ["p04", "p05"])

    UNPLACED = "the host builds without any probe and not with this probe alone"

    def test_a_probe_the_host_does_not_build_with_for_no_reason_placed_in_it_is_a_build_error(self):
        self.unplaced_alone(())

    def test_a_holdout_probe_the_host_does_not_build_with_for_no_reason_placed_in_it_is_a_build_error(self):
        self.unplaced_alone((3,))

    def unplaced_alone(self, held_at):
        # A compiler that crashes on the probe, and a linker that fails: an error about no probe, and no error line at all.
        for said in ("error: compile command failed due to signal 11", "ld: Undefined symbols for architecture arm64"):
            with self.subTest(said=said):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                ids, messages = self.failing(2, of=5, held_at=held_at)
                self.machine["names_one_probe"] = True
                self.machine["compiler_dies_on"] = {ids[3]: said}
                self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
                self.assertIsNone(self.report["error"])
                self.assertEqual(self.statuses(), {i: "build_error" if i in messages or i == ids[3] else "golden" for i in ids})
                self.assert_each_has_its_own_diagnostics(messages)
                detail = self.entry(ids[3])["detail"]
                self.assertTrue(detail.startswith(self.UNPLACED), detail)
                self.assertIn(said, detail)
                # All, all but the one named, the three left alone, the host without any probe, the two that build.
                self.assertEqual([len(built) for built in self.probes_built()], [5, 4, 1, 1, 1, 0, 2])
                self.assertEqual(self.probes_built()[-1], ["p02", "p04"])
                self.assertEqual(self.written(), sorted(self.golden(i, held=n in held_at) for n, i in enumerate(ids) if n in (2, 4)))

    def test_a_first_build_that_fails_for_no_reason_placed_in_a_probe_decides_every_probe(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(6)]
        messages = {ids[n]: "cannot find 'missing%02d' in scope" % n for n in (1, 2, 5)}
        self.machine["build_errors"] = messages
        self.machine["names_one_probe"] = True
        self.machine["compiler_dies_on"] = {ids[0]: "error: compile command failed due to signal 11"}
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual(self.statuses(), {i: "golden" if i in (ids[3], ids[4]) else "build_error" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertTrue(self.entry(ids[0])["detail"].startswith(self.UNPLACED))
        # All, the host without any probe, each of the six alone, the two that build.
        self.assertEqual([len(built) for built in self.probes_built()], [6, 0] + [1] * 6 + [2])

    def test_diagnostics_of_a_build_of_one_probe_name_the_stage_and_its_logs_are_kept_in_id_order(self):
        ids, messages = self.failing(4, of=5)
        self.machine["names_one_probe"] = True
        self.assertEqual(self.run_oracle(*ids), 1, self.stderr)
        self.assertEqual([len(built) for built in self.probes_built()], [5, 4, 1, 1, 1, 1])
        for identifier in ids[:4]:  # the first two were named by builds of all probes, the others by builds of one
            self.assertIn("%s:3:9: error: %s" % (os.path.join(self.work, "stage", "conformance", "probes", identifier + ".swift"),
                                                 messages[identifier]), self.entry(identifier)["detail"])
        logs = os.path.join(self.work, "logs")
        titles = []
        for name in sorted(os.listdir(logs)):
            with open(os.path.join(logs, name)) as f:
                titles.append(f.readline().strip())
        self.assertEqual(titles[3:6], ["# build of the host with the probe %s alone" % i for i in ids[2:]])
        with open(os.path.join(logs, "004.log")) as f:
            self.assertIn(messages[ids[2]], f.read())

    def test_a_host_that_does_not_build_without_any_probe_ends_the_run_after_the_probes_with_diagnostics(self):
        ids = [self.probe("Foundation/Data/p%02d" % n) for n in range(6)]
        messages = {ids[n]: "cannot find 'missing%02d' in scope" % n for n in (0, 1, 5)}
        self.machine["build_errors"] = messages
        self.machine["names_one_probe"] = True
        self.machine["compiler_dies_on"] = {ids[3]: "error: compile command failed due to signal 11"}
        self.machine["bare_error"] = "error: unable to load standard library for target"
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertIn("OracleHost does not build without any probe", self.report["error"])
        self.assertIn("unable to load standard library", self.report["error"])
        # The probe after the one that stopped the run has its diagnostics as well.
        self.assertEqual(self.statuses(), {i: "build_error" if i in messages else "error" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        self.assertEqual([len(built) for built in self.probes_built()], [6, 5, 1, 1, 1, 1, 0])
        self.assertEqual(sorted(os.listdir(os.path.join(self.work, "build"))), ["OracleHost.app", "ProbeKit.swiftmodule", "libProbeKit.a"])
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.written(), [])

    def test_probes_that_build_alone_and_together_fail_for_no_reason_placed_in_a_probe_end_the_run(self):
        ids, messages = self.failing(2, of=5)
        self.machine["names_one_probe"] = True
        self.machine["dies_together"] = [ids[2], ids[4]]
        self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
        self.assertIn("probes that each build with it alone, and an error is about no probe", self.report["error"])
        self.assertEqual(self.statuses(), {i: "build_error" if i in messages else "error" for i in ids})
        self.assert_each_has_its_own_diagnostics(messages)
        # All, the host without any probe, each of the five alone, and the three that build alone.
        self.assertEqual([len(built) for built in self.probes_built()], [5, 0, 1, 1, 1, 1, 1, 3])
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.written(), [])

    def test_an_error_that_is_about_no_probe_ends_the_run(self):
        a = self.probe("Foundation/Data/count")
        for key in ("host_error", "probekit_error"):
            with self.subTest(key=key):
                self.machine = copy.deepcopy(MACHINE)
                self.machine[key] = "cannot find type 'Recorder' in scope"
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertIn("cannot find type 'Recorder'", self.report["error"])
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.launches(), [])
                self.assertEqual(self.written(), [])

    def test_an_error_about_no_probe_ends_the_run_whatever_is_said_of_probes(self):
        unplaced = ["<unknown>:0: error: no such module 'ProbeKit'", "error: unable to load standard library for target"]
        for key, value in [("host_error", "no such module 'ProbeKit'")] + [("unplaced_error", line) for line in unplaced]:
            for asked in (1, 2):
                with self.subTest(key=key, value=value, asked=asked):
                    self.reset()
                    self.machine = copy.deepcopy(MACHINE)
                    a = self.probe("Foundation/Data/a_blamed")
                    b = self.probe("Foundation/Data/b_other")
                    self.machine["build_errors"] = {a: "no such module 'ProbeKit'"}
                    self.machine[key] = value
                    ids = [a, b][:asked]
                    self.assertEqual(self.run_oracle(*ids), 4, self.stderr)
                    self.assertIn("OracleHost does not build without any probe", self.report["error"])
                    self.assertIn(value, self.report["error"])
                    self.assertEqual(self.statuses(), {identifier: "error" for identifier in ids})
                    # ProbeKit, the host with the probes, the host without any: no probe is built alone.
                    self.assertEqual([len(built) for built in self.probes_built()], [asked, 0])
                    self.assertEqual(self.launches(), [])
                    self.assertEqual(self.written(), [])

    def test_a_document_that_is_not_the_probes_result_is_an_error(self):
        wrong = {
            "another probe": {"replace": ["Foundation/Data/odd", "Foundation/Data/other"]},
            "another schema": {"replace": ['"schema": 1', '"schema": 2']},
            "a boolean schema": {"replace": ['"schema": 1', '"schema": true']},
            "a floating-point schema": {"replace": ['"schema": 1', '"schema": 1.0']},
            "a schema in a string": {"replace": ['"schema": 1', '"schema": "1"']},
            "a schema in a list": {"replace": ['"schema": 1', '"schema": [1]']},
            "no schema": {"replace": ['"schema": 1', '"schema": null']},
            "another source": {"replace": ['"source_sha256": "', '"source_sha256": "0']},
            "no records": {"raw": '{"probe": "Foundation/Data/odd", "schema": 1, "records": []}\n'},
            "a key twice": {"replace": ['"schema": 1', '"schema": 1, "schema": 1']},
            "not JSON": {"raw": "{\n"},
            "NaN": {"replace": ['"value": 1', '"value": NaN']},
            "not an object": {"raw": "[]\n"},
            "no final newline": {"raw": '{"probe": "Foundation/Data/odd"}'},
            "a trap": {"replace": ['"schema": 1', '"schema": 1, "status": "trap"']},
            "a screenshot path": {"replace": ['"screenshots": []', '"screenshots": ["../x"]']},
            "no document": {"no_result": True},
            "a link": {"result_is_link": True},
            "a screenshot that was not written": {"screenshots": ["a", "b"], "screenshots_unwritten": ["b"]},
            "no row in the table": {"missing": True},
        }
        for name, behavior in wrong.items():
            with self.subTest(document=name):
                self.reset()
                a = self.probe("Foundation/Data/odd")
                b = self.probe("Foundation/Data/sound")
                self.machine["probes"] = {a: behavior}
                self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                self.assertEqual(self.statuses(), {a: "error", b: "golden"})
                self.assertNotEqual(self.entry(a)["detail"], "")
                self.assertEqual(self.written(), [self.golden(b)])

    def test_something_in_the_way_of_a_golden_is_not_written_through(self):
        a = "Foundation/Data/blocked"
        elsewhere = os.path.join(self.tmp, "elsewhere")
        goldens = os.path.join(self.out, "conformance", "goldens")

        def file_is_link():
            os.makedirs(os.path.join(goldens, "Foundation", "Data"))
            os.symlink(os.path.join(elsewhere, "file.json"), os.path.join(goldens, "Foundation", "Data", "blocked.json"))

        def file_is_directory():
            os.makedirs(os.path.join(goldens, "Foundation", "Data", "blocked.json"))

        def file_is_fifo():
            os.makedirs(os.path.join(goldens, "Foundation", "Data"))
            os.mkfifo(os.path.join(goldens, "Foundation", "Data", "blocked.json"))

        def file_in_another_case():
            os.makedirs(os.path.join(goldens, "Foundation", "Data"))
            with open(os.path.join(goldens, "Foundation", "Data", "Blocked.JSON"), "w") as f:
                f.write("kept")

        def area_is_link():
            os.makedirs(os.path.join(goldens, "Foundation"))
            os.symlink(elsewhere, os.path.join(goldens, "Foundation", "Data"))

        def module_in_another_case():
            os.makedirs(os.path.join(goldens, "foundation"))

        def module_is_file():
            os.makedirs(goldens)
            with open(os.path.join(goldens, "Foundation"), "w") as f:
                f.write("kept")

        def goldens_is_link():
            os.makedirs(os.path.join(self.out, "conformance"))
            os.symlink(elsewhere, goldens)

        for make in (file_is_link, file_is_directory, file_is_fifo, file_in_another_case, area_is_link, module_in_another_case,
                     module_is_file, goldens_is_link):
            with self.subTest(entry=make.__name__):
                self.reset()
                shutil.rmtree(elsewhere, True)
                os.makedirs(elsewhere)
                self.probe(a)
                make()
                before = self.written()
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(self.statuses(), {a: "error"})
                if make is goldens_is_link:
                    # The holdout's quarantine list lies below it, so whether it lists the probe cannot be told.
                    self.assertRegex(self.report["error"], r"^the quarantine list cannot be used, so no golden was written: .*goldens: not a directory$")
                    self.assertEqual(self.entry(a)["detail"], "the run stopped before this probe was decided")
                else:
                    self.assertIn("golden cannot be written", self.entry(a)["detail"])
                self.assertEqual(os.listdir(elsewhere), [])
                self.assertEqual(self.written(), before)


class Environment(OracleRunCase):
    def test_any_disagreement_with_the_pin_stops_before_anything_is_built(self):
        def other_device_type(m):
            m["devices"][RUNTIME].append(dict(DEDICATED, deviceTypeIdentifier="com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro"))

        def other_runtime(m):
            m["devices"]["com.apple.CoreSimulator.SimRuntime.iOS-18-6"] = [dict(DEDICATED)]

        def two_devices(m):
            m["devices"][RUNTIME].extend([dict(DEDICATED), dict(DEDICATED, udid="DEDICATED-2")])

        changes = {
            "Xcode version": lambda m: m.update(xcodebuild="Xcode 26.4\nBuild version 17C529"),
            "Xcode build": lambda m: m.update(xcodebuild="Xcode 26.3\nBuild version 17C530"),
            "Xcode unreadable": lambda m: m.update(xcodebuild="xcode-select: error: no developer tools"),
            "macOS version": lambda m: m.update(macos_version="15.7.5"),
            "macOS build": lambda m: m.update(macos_build="24G518"),
            "Swift version": lambda m: m.update(swift=m["swift"].replace("6.2.4 ", "6.2.5 ")),
            "runtime missing": lambda m: m["runtimes"].pop(1),
            "runtime twice": lambda m: m["runtimes"].append(dict(m["runtimes"][1])),
            "runtime build": lambda m: m["runtimes"][1].update(buildversion="23C55"),
            "runtime version": lambda m: m["runtimes"][1].update(version="26.2.1"),
            "runtime name": lambda m: m["runtimes"][1].update(name="iOS 26.2 beta"),
            "runtime unavailable": lambda m: m["runtimes"][1].update(isAvailable=False),
            "device type missing": lambda m: m["devicetypes"].pop(1),
            "device type name": lambda m: m["devicetypes"][1].update(name="iPhone 17e"),
            "device of another type": other_device_type,
            "device on another runtime": other_runtime,
            "two dedicated devices": two_devices,
            "device unavailable": lambda m: m["devices"][RUNTIME].append(dict(DEDICATED, isAvailable=False)),
            "runtimes not JSON": lambda m: m.update(list_garbage="runtimes"),
            "devices not JSON": lambda m: m.update(list_garbage="devices"),
            "no sw_vers": lambda m: m.update(absent_tools=["sw_vers"]),
            "no xcodebuild": lambda m: m.update(absent_tools=["xcodebuild"]),
        }
        a = self.probe("Foundation/Data/count")
        for name, change in changes.items():
            with self.subTest(change=name):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                change(self.machine)
                self.assertEqual(self.run_oracle(a), 3, self.stderr)
                self.assertTrue(self.report["error"])
                self.assertEqual(self.report["probes"], [])
                self.assert_nothing_ran()

    def test_what_simctl_does_not_state_stops_before_anything_is_built(self):
        a = self.probe("Foundation/Data/count")
        fields = [("runtimes", key, what) for key, what in (("name", "name"), ("version", "version"), ("buildversion", "build"))]
        fields.append(("devicetypes", "name", "name"))
        for kind, key, what in fields:
            for value in ("absent", None, 26.2, ["23C54"]):
                with self.subTest(kind=kind, key=key, value=value):
                    self.reset()
                    self.machine = copy.deepcopy(MACHINE)
                    if value == "absent":
                        del self.machine[kind][1][key]
                    else:
                        self.machine[kind][1][key] = value
                    self.assertEqual(self.run_oracle(a), 3, self.stderr)
                    self.assertIn("%s cannot be observed" % what, self.report["error"])
                    self.assertIn('"%s"' % key, self.report["error"])
                    self.assertEqual(self.report["probes"], [])
                    self.assert_nothing_ran()

    def test_a_changed_pin_or_font_stops_too(self):
        a = self.probe("Foundation/Data/count")
        self.pin["oracle_swift"] = "6.2.3"
        self.assertEqual(self.run_oracle(a), 3)
        self.assertIn("the Swift version is 6.2.4, pinned is 6.2.3", self.report["error"])
        self.assert_nothing_ran()
        self.pin = copy.deepcopy(PIN)
        self.write("conformance/fonts/Test-Bold.ttf", BOLD + b"!")
        self.assertEqual(self.run_oracle(a), 3)
        self.assertIn("Test-Bold.ttf", self.report["error"])
        self.assert_nothing_ran()
        os.remove(os.path.join(self.root, "conformance", "fonts", "Test-Bold.ttf"))
        self.assertEqual(self.run_oracle(a), 3)
        self.assert_nothing_ran()

    def test_a_changed_or_missing_unregistered_font_stops_too(self):
        a = self.probe("Foundation/Data/count")
        for name in LIBERATION:
            path = os.path.join(self.root, "conformance", "fonts", name)
            with open(path, "rb") as f:
                original = f.read()
            for change in ("changed", "missing", "link"):
                with self.subTest(name=name, change=change):
                    os.remove(path)
                    if change == "changed":
                        self.write("conformance/fonts/" + name, original + b"!")
                    elif change == "link":
                        os.symlink(os.path.join(REPO, "conformance", "fonts", name), path)
                    self.assertEqual(self.run_oracle(a), 3, self.stderr)
                    self.assertIn(name, self.report["error"])
                    self.assert_nothing_ran()
                    if os.path.lexists(path):
                        os.remove(path)
                    self.write("conformance/fonts/" + name, original)

    def test_a_host_in_another_locale_or_time_zone_stops_without_a_golden(self):
        a = self.probe("Foundation/Data/count")
        for key, value in (("host_locale", "en_US"), ("host_timezone", "GMT")):
            with self.subTest(key=key):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine[key] = value
                self.assertEqual(self.run_oracle(a), 3, self.stderr)
                self.assertIn(value, self.report["error"])
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(len(self.launches()), 1)
                self.assertEqual(self.written(), [])

    def test_an_unusable_pin_is_refused(self):
        a = self.probe("Foundation/Data/count")

        def without(*keys):
            pin = copy.deepcopy(PIN)
            target = pin
            for key in keys[:-1]:
                target = target[key]
            del target[keys[-1]]
            return json.dumps(pin).encode()

        texts = {
            "not JSON": b"{",
            "an array": b"[]",
            "key twice": json.dumps(PIN).encode().replace(b'"locale"', b'"timezone": "UTC", "locale"'),
            "no runtime build": without("runtime", "build"),
            "no simulator name": without("device", "simulator_name"),
            "no locale": without("locale"),
            "no font digest": without("test_fonts", "bold", "sha256"),
            "a number": json.dumps(dict(PIN, oracle_swift=6.2)).encode(),
            "font outside": json.dumps(dict(PIN, test_fonts=dict(PIN["test_fonts"], bold={"file": "../x.ttf", "sha256": "0"}))).encode(),
            "version": json.dumps(dict(PIN, runtime=dict(PIN["runtime"], version="26.2 -Xfrontend"))).encode(),
        }
        for name, text in texts.items():
            with self.subTest(pin=name):
                self.write("oracle/ORACLE_ENV.json", text)
                self.assertEqual(self.run_oracle(a, write_pin=False), 2, self.stderr)
                self.assert_nothing_ran()
        path = os.path.join(self.root, "oracle", "ORACLE_ENV.json")
        for make in (lambda: os.symlink(os.path.join(self.tmp, "pin.json"), path), lambda: os.mkfifo(path), lambda: os.mkdir(path), lambda: None):
            os.remove(path) if os.path.lexists(path) and not os.path.isdir(path) else None
            with open(os.path.join(self.tmp, "pin.json"), "w") as f:
                json.dump(PIN, f)
            make()
            self.assertEqual(self.run_oracle(a, write_pin=False), 2, self.stderr)
            self.assert_nothing_ran()
            if os.path.isdir(path):
                os.rmdir(path)


class Device(OracleRunCase):
    def test_the_dedicated_device_is_created_only_when_absent(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        created = self.calls("xcrun", "simctl", "create")
        self.assertEqual([c["args"][2:] for c in created], [[DEVICE_NAME, DEVICE_TYPE, RUNTIME]])
        self.assertEqual([c["args"][2:] for c in self.calls("xcrun", "simctl", "bootstatus")], [["FAKE-0000-0002", "-b"]])

    def test_an_existing_dedicated_device_is_booted_and_used(self):
        a = self.probe("Foundation/Data/count")
        self.machine["devices"][RUNTIME].append(dict(DEDICATED))
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(self.calls("xcrun", "simctl", "create"), [])
        self.assertEqual([c["args"][2:] for c in self.calls("xcrun", "simctl", "bootstatus")], [["DEDICATED-1", "-b"]])
        self.assertEqual({c["args"][4] for c in self.launches()}, {"DEDICATED-1"})
        self.assertEqual([c["args"][2] for c in self.calls("xcrun", "simctl", "install")], ["DEDICATED-1"])

    def test_a_simulator_that_refuses_ends_the_run(self):
        a = self.probe("Foundation/Data/count")
        for command in ("create", "bootstatus", "install", "get_app_container"):
            with self.subTest(command=command):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine["simctl_fails"] = command
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertIn("the simulator refused", self.report["error"])
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.written(), [])
        self.machine = copy.deepcopy(MACHINE)
        self.machine["container_answer"] = "relative/path"
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.machine = copy.deepcopy(MACHINE)
        self.machine["codesign_fails"] = True
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertEqual(self.launches(), [])

    def test_a_host_that_does_not_follow_the_journal_ends_the_run(self):
        a = self.probe("Foundation/Data/count")
        cases = [{"host": "silent"}, {"host": "other_token"}, {"host": "no_progress"}, {"host": "line_after_end"},
                 {"probes": {a: {"garbage_after": True}}}, {"probes": {a: {"out_of_order": True}}}]
        for case in cases:
            with self.subTest(case=case):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine.update(case)
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.written(), [])

    def state_lines(self, name):
        try:
            with open(os.path.join(self.state, name)) as f:
                return [json.loads(line) for line in f]
        except FileNotFoundError:
            return []

    def launch_logs(self):
        """The title and the text of every log of a launch, in the order written."""
        logs = os.path.join(self.work, "logs")
        found = []
        for name in sorted(os.listdir(logs)):
            with open(os.path.join(logs, name)) as f:
                title, _, text = f.read().partition("\n")
            if title.startswith("# run "):
                found.append((title, text))
        return found

    def test_a_launch_simctl_refuses_is_made_again_and_runs_nothing(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/other")
        for refused in ([1], [2], [3, 4], [1, 2, 4, 6, 7]):
            for leaves in (False, True):
                with self.subTest(refused=refused, leaves=leaves):
                    self.reset()
                    self.machine = copy.deepcopy(MACHINE)
                    self.machine.update(launch_refused_on=refused, refusal_leaves_output=leaves)
                    self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
                    self.assertEqual(self.statuses(), {a: "golden", b: "golden"})
                    for probe in (a, b):
                        with open(os.path.join(self.out, self.golden(probe)), "rb") as f:
                            self.assertEqual(f.read(), document(probe, self.sources[probe], 1))
                    self.assertEqual(len(self.launches()), 3 + len(refused))
                    started, turned_away = self.state_lines("plans.jsonl"), self.state_lines("refused-plans.jsonl")
                    self.assertEqual(len(started), 3)
                    self.assertEqual(len(turned_away), len(refused))
                    with open(os.path.join(self.state, "counts.json")) as f:
                        self.assertEqual(json.load(f), {a: 3, b: 3})
                    # Every launch has a token of its own, and a launch made again is the same launch of the same run.
                    tokens = [plan["run"] for plan in started + turned_away]
                    self.assertEqual(len(set(tokens)), len(tokens))
                    self.assertEqual([plan["run"].rsplit("-", 1)[0] for plan in started], ["r1-l1", "r2-l2", "r3-l3"])
                    order = sorted(set(range(1, 4 + len(refused))) - set(refused))  # the calls that started the host
                    for number, plan in zip(refused, turned_away):
                        follows = started[[n > number for n in order].index(True)]
                        self.assertEqual(plan["run"].rsplit("-", 1)[0], follows["run"].rsplit("-", 1)[0])
                        self.assertEqual(dict(plan, run=""), dict(follows, run=""))
                    logs = self.launch_logs()
                    self.assertEqual(len(logs), 3 + len(refused))
                    said = [(title, text) for title, text in logs if "simctl refused" in title]
                    self.assertEqual(len(said), len(refused))
                    for title, text in said:
                        self.assertRegex(title, r"\A# run \d, launch \d: simctl refused with status 17, attempt [12] of 3\Z")
                        self.assertIn("Unable to establish FIFO", text)
                        self.assertNotIn("OracleHost:", text)

    def test_stale_console_fifo_is_removed_and_the_same_plan_is_retried(self):
        a = self.probe("Foundation/Data/count")
        data = os.path.join(self.state, "devices", DEDICATED["udid"], "data")
        tmp = os.path.join(data, "tmp")
        os.makedirs(tmp)
        stale = os.path.join(tmp, "launch_console-123-456")
        other = os.path.join(tmp, "launch_console-123-457")
        for path in (stale, other):
            os.mkfifo(path)
        self.machine["devices"][RUNTIME].append(dict(DEDICATED, dataPath=data))
        self.machine["refusal_path"] = stale
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(self.statuses(), {a: "golden"})
        self.assertEqual(len(self.launches()), 4)
        refused, = self.state_lines("refused-plans.jsonl")
        retried = self.state_lines("plans.jsonl")[0]
        self.assertNotEqual(refused["run"], retried["run"])
        self.assertEqual(dict(refused, run=""), dict(retried, run=""))
        self.assertFalse(os.path.lexists(stale))
        self.assertTrue(stat.S_ISFIFO(os.lstat(other).st_mode))

    def test_a_row_of_stale_console_fifos_is_cleared_up_to_the_limit(self):
        run = load_source("nashi_oracle_run_under_test", os.path.join(os.path.dirname(HERE), "run.py"))
        a = self.probe("Foundation/Data/count")
        for count, status in ((5, 0), (run.STALE_CONSOLES + 3, 4)):
            with self.subTest(count=count):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                data = os.path.join(self.state, "devices", DEDICATED["udid"], "data")
                tmp = os.path.join(data, "tmp")
                os.makedirs(tmp)
                row = [os.path.join(tmp, "launch_console-%d-1" % (9000 + n)) for n in range(count)]
                for path in row:
                    os.mkfifo(path)
                self.machine["devices"][RUNTIME].append(dict(DEDICATED, dataPath=data))
                self.machine["refusal_row"] = row
                self.assertEqual(self.run_oracle(a), status, self.stderr)
                left = [path for path in row if os.path.lexists(path)]
                if status == 0:
                    self.assertEqual(self.statuses(), {a: "golden"})
                    self.assertEqual((left, len(self.launches())), ([], count + 3))
                else:
                    self.assertIn("simctl refused each of 3 launches, the last with status 17:", self.report["error"])
                    self.assertEqual((left, len(self.launches())), (row[-3:], run.STALE_CONSOLES + 3))

    def test_other_launch_refusals_never_remove_the_named_entry(self):
        a = self.probe("Foundation/Data/count")
        for kind in ("status", "device", "directory", "name", "regular", "link", "folder", "tmp_link", "case", "hidden", "other_root"):
            with self.subTest(kind=kind):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                data = os.path.join(self.state, "devices", DEDICATED["udid"], "data")
                self.machine["devices"][RUNTIME].append(dict(DEDICATED, dataPath=data))
                tmp = os.path.join(data, "tmp")
                os.makedirs(tmp)
                if kind == "tmp_link":
                    os.rmdir(tmp)
                    target = os.path.join(self.state, "elsewhere")
                    os.mkdir(target)
                    os.symlink(target, tmp)
                elif kind == "device":
                    tmp = os.path.join(self.state, "devices", "OTHER-1", "data", "tmp")
                    os.makedirs(tmp)
                elif kind == "directory":
                    tmp = data
                elif kind == "other_root":
                    tmp = os.path.join(self.state, "other", DEDICATED["udid"], "data", "tmp")
                    os.makedirs(tmp)
                name = {"name": "other-123-456", "case": "Launch_console-123-456", "hidden": ".launch_console-123-456"}.get(kind, "launch_console-123-456")
                path = os.path.join(tmp, name)
                if kind == "regular":
                    with open(path, "wb") as f:
                        f.write(b"not a FIFO")
                elif kind == "folder":
                    os.mkdir(path)
                elif kind == "link":
                    os.symlink(os.path.join(tmp, "missing"), path)
                else:
                    os.mkfifo(path)
                mode = os.lstat(path).st_mode
                status = 1 if kind == "status" else 17
                self.machine.update(refusal_path=path, refusal_status=status)
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(len(self.launches()), 3)
                self.assertEqual(len(self.state_lines("refused-plans.jsonl")), 3)
                self.assertEqual(os.lstat(path).st_mode, mode)
                self.assertIn("simctl refused each of 3 launches, the last with status %d:" % status, self.report["error"])

    def test_a_simctl_that_refuses_every_launch_ends_the_run_after_three(self):
        a = self.probe("Foundation/Data/count")
        for case in ({"launch_refused_on": "always"}, {"launch_refused_on": "always", "refusal_leaves_output": True},
                     {"launch_refused_on": "always", "refusal_status": 1}, {"launch_refused_on": [2, 3, 4]}):
            with self.subTest(case=case):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine.update(case)
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.written(), [])
                status = case.get("refusal_status", 17)
                self.assertIn("the host did not start the plan it was given: simctl refused each of 3 launches, the last with status %d:" % status,
                              self.report["error"])
                self.assertIn("Unable to establish FIFO", self.report["error"])
                ran = 0 if case["launch_refused_on"] == "always" else 1
                self.assertEqual(len(self.launches()), ran + 3)
                self.assertEqual(len(self.state_lines("plans.jsonl")), ran)
                self.assertEqual([title for title, _ in self.launch_logs()][ran:],
                                 ["# run %d, launch %d: simctl refused with status %d, attempt %d of 3" % (ran + 1, ran + 1, status, n)
                                  for n in (1, 2, 3)])
                self.assertFalse(os.path.lexists(os.path.join(self.state, "container", "Documents", "oracle")))

    def test_the_refusals_of_one_launch_do_not_count_against_the_next(self):
        a = self.probe("Foundation/Data/count")
        self.machine["launch_refused_on"] = [1, 2, 4, 5, 7, 8]
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(len(self.launches()), 9)

    def test_a_host_that_started_and_wrote_no_journal_is_not_launched_again(self):
        a = self.probe("Foundation/Data/count")
        for mode in ("silent", "other_token"):
            with self.subTest(mode=mode):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine["host"] = mode
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertEqual(len(self.launches()), 1)
                self.assertIn("the host did not start the plan it was given:", self.report["error"])
                self.assertNotIn("simctl refused", self.report["error"])
                self.assertEqual([title for title, _ in self.launch_logs()], ["# run 1, launch 1"])
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.written(), [])

    def test_a_failure_that_left_anything_for_a_journal_is_not_launched_again(self):
        # Only a host that started leaves an entry where the journal belongs, whatever it holds.
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/crashes")
        cases = [{"launch_refused_on": [1], "refusal_leaves_journal": kind, "refusal_leaves_output": leaves}
                 for kind in ("other_token", "not_utf8", "empty", "directory", "link") for leaves in (False, True)]
        cases += [{"launch_refused_on": [2], "refusal_leaves_journal": "other_token", "refusal_leaves_output": True},
                  {"host": "other_token", "probes": {b: {"crash_on": [1]}}}]
        for case in cases:
            with self.subTest(case=case):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine.update(case)
                self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                first = case.get("launch_refused_on", [1])[0]
                self.assertEqual(len(self.launches()), first)
                self.assertIn("the host did not start the plan it was given:", self.report["error"])
                self.assertNotIn("simctl refused", self.report["error"])
                self.assertEqual([title for title, _ in self.launch_logs()], ["# run %d, launch %d" % (n, n) for n in range(1, first + 1)])
                self.assertEqual(self.statuses(), {a: "error", b: "error"})
                self.assertEqual(self.written(), [])
                if "host" in case:  # the host ran the plan once and is not given it again
                    self.assertEqual(len(self.state_lines("plans.jsonl")), 1)
                    self.assertNotIn("Unable to establish FIFO", self.report["error"])
                else:
                    self.assertIn("Unable to establish FIFO", self.report["error"])

    def test_a_failure_without_a_journal_is_bounded_whoever_failed(self):
        # simctl's status does not say whether simctl or a host that wrote nothing failed.
        a = self.probe("Foundation/Data/count")
        self.machine["host"] = "dies_silent"
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertEqual(len(self.launches()), 3)
        self.assertIn("simctl refused each of 3 launches, the last with status 134", self.report["error"])
        self.assertEqual(self.statuses(), {a: "error"})
        self.assertEqual(self.written(), [])

    def test_a_host_that_ends_with_a_failure_after_its_journal_is_not_a_refusal(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/crashes")
        self.machine["probes"] = {b: {"crash_on": [1]}}
        self.assertEqual(self.run_oracle(a, b), 1, self.stderr)
        self.assertEqual(self.statuses(), {a: "golden", b: "crash"})
        self.assertEqual(len(self.launches()), 3)
        self.assertEqual([title for title, _ in self.launch_logs()], ["# run %d, launch %d" % (n, n) for n in (1, 2, 3)])

    def test_output_of_an_earlier_launch_is_not_read(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        shutil.rmtree(self.out)
        os.makedirs(self.out)
        self.machine["host"] = "silent"
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertEqual(self.written(), [])


class Failures(OracleRunCase):
    """README "Exit statuses": a failure of the file system is status 4 with a report, never a status that means a finished run."""

    def container(self, *names):
        return os.path.join(self.state, "container", "Documents", "oracle", *names)

    def test_a_work_path_that_is_not_a_directory_is_refused(self):
        a = self.probe("Foundation/Data/count")
        taken = os.path.join(self.tmp, "taken")
        for make in (lambda: open(taken, "w").close(), lambda: os.mkfifo(taken), lambda: os.symlink(os.path.join(self.tmp, "nowhere"), taken)):
            with self.subTest():
                make()
                self.assertEqual(self.run_oracle(a, work=taken), 2, self.stderr)
                self.assertIn(taken, self.report["error"])
                self.assert_nothing_ran()
                os.remove(taken)

    def test_something_in_the_way_in_the_container_ends_the_run_with_a_report(self):
        a = self.probe("Foundation/Data/count")

        def out_is_file():
            os.makedirs(self.container())
            with open(self.container("out"), "w") as f:
                f.write("left")

        def out_is_fifo():
            os.makedirs(self.container())
            os.mkfifo(self.container("out"))

        def directory_is_file():
            os.makedirs(os.path.dirname(self.container()))
            with open(self.container(), "w") as f:
                f.write("left")

        def plan_is_directory():
            os.makedirs(self.container("plan.json"))

        for make in (out_is_file, out_is_fifo, directory_is_file, plan_is_directory):
            with self.subTest(entry=make.__name__):
                self.reset()
                make()
                self.assertEqual(self.run_oracle(a), 4, self.stderr)
                self.assertIn(self.container(), self.report["error"])
                self.assertEqual(self.statuses(), {a: "error"})
                self.assertEqual(self.launches(), [])
                self.assertEqual(self.written(), [])

    def test_a_report_file_that_cannot_be_written_is_status_4_with_the_report_printed(self):
        a = self.probe("Foundation/Data/count")
        os.makedirs(os.path.join(self.work, "report.json"))
        self.assertEqual(self.run_oracle(a, report_file=False), 4, self.stderr)
        self.assertIn("report.json", self.report["error"])
        self.assertEqual(self.statuses(), {a: "golden"})

    def test_a_screenshot_that_cannot_be_kept_ends_the_run_with_a_report(self):
        a = self.probe("UIKit/View/shot")
        self.machine["probes"] = {a: {"screenshots": ["whole"]}}
        self.machine["host_blocks_shots"] = os.path.join(self.work, "shots", "UIKit")
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertIn("the run failed", self.report["error"])
        self.assertEqual(self.statuses(), {a: "error"})
        self.assertEqual(self.written(), [])


class CommandLine(OracleRunCase):
    """README "Command line": a command line is judged whole before the run creates or removes anything."""

    def start(self, *arguments):
        environment = dict(os.environ, PATH=self.bin + os.pathsep + os.environ["PATH"], FAKE_ORACLE=self.state)
        done = subprocess.run([RUN] + list(arguments), stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=environment, timeout=HANG_LIMIT)
        report = json.loads(done.stdout.decode())
        self.assertEqual(report["exit"], done.returncode)
        return done.returncode, report, done.stderr.decode()

    def assert_no_tool_was_asked(self):
        """Nothing but run.sh looking for its python3."""
        with open(os.path.join(self.state, "calls.jsonl")) as f:
            calls = [json.loads(line) for line in f]
        self.assertTrue(calls)
        for call in calls:
            self.assertEqual((call["tool"], call["args"]), ("xcrun", ["-f", "python3"]))

    def test_a_root_that_is_not_there_is_refused_and_not_made(self):
        missing = os.path.join(self.tmp, "no", "such", "root")
        status, report, stderr = self.start("--root", missing, "Foundation/Data/count")
        self.assertEqual(status, 2, stderr)
        self.assertEqual(report["error"], "--root %s is not a directory" % missing)
        self.assertEqual(stderr, "oracle/run.sh: --root %s is not a directory\n" % missing)
        self.assertFalse(os.path.lexists(os.path.join(self.tmp, "no")))
        self.assert_no_tool_was_asked()

    def test_an_out_that_is_not_there_is_refused_and_not_made(self):
        a = self.probe("Foundation/Data/count")
        shutil.rmtree(self.out)
        self.assertEqual(self.run_oracle(a), 2, self.stderr)
        self.assertEqual(self.report["error"], "--out %s is not a directory" % self.out)
        self.assertFalse(os.path.lexists(self.out))

    def test_the_default_work_directory_is_below_the_root(self):
        a = self.probe("Foundation/Data/count")
        self.write("oracle/ORACLE_ENV.json", json.dumps(self.pin).encode())
        with open(os.path.join(self.state, "machine.json"), "w") as f:
            json.dump(self.machine, f)
        status, report, stderr = self.start("--root", self.root, "--out", self.out, a)
        self.assertEqual(status, 0, stderr)
        with open(os.path.join(self.root, "oracle", "cache", "run", "report.json")) as f:
            self.assertEqual(json.load(f), report)

    def test_asking_for_help_is_a_command_line_that_is_refused_with_a_report(self):
        a = self.probe("Foundation/Data/count")
        for request in (["--help"], ["-h"], ["--help", a]):
            with self.subTest(request=request):
                self.assertEqual(self.run_oracle(*request), 2, self.stderr)
                self.assertIn("the command line cannot be used", self.report["error"])
                self.assertIn("usage: oracle/run.sh [--root <dir>]", self.report["error"])
                self.assert_nothing_ran()

    def test_a_work_directory_the_run_reads_or_writes_is_refused_and_nothing_in_it_is_removed(self):
        a = self.probe("Foundation/Data/count")
        self.probe("Foundation/Data/kept", held=True)
        self.probe("logs/Area/in_a_module_named_as_the_logs")
        self.write("oracle/ORACLE_ENV.json", json.dumps(self.pin).encode())
        for relative in ("conformance/%s/Foundation/Data/earlier.json" % HELD, "logs/earlier.log", "shots/earlier.png"):
            for top in (self.root, self.out):
                os.makedirs(os.path.dirname(os.path.join(top, relative)), exist_ok=True)
                with open(os.path.join(top, relative), "w") as f:
                    f.write("not the run's to remove")

        def everything():
            found = []
            for top in (self.root, self.out):
                for base, directories, names in os.walk(top):
                    found.extend(os.path.join(base, name) for name in names + directories)
            return sorted(found + os.listdir(self.tmp))

        linked = os.path.join(self.tmp, "linked")
        os.symlink(self.root, linked)
        before = everything()
        places = [self.root, self.out, self.tmp, linked, os.path.join(linked, "conformance"), os.path.join(self.root, "conformance"),
                  os.path.join(self.root, "conformance", "probes"), os.path.join(self.root, "tools", "work"),
                  os.path.join(self.root, "api-docs"), os.path.join(self.out, "conformance", "work")]
        for work in places:
            with self.subTest(work=work):
                self.assertEqual(self.run_oracle(a, work=work, report_file=False, write_pin=False), 2, self.stderr)
                self.assertIn("--work %s " % work, self.report["error"])
                self.assertEqual(self.report["probes"], [])
                self.assertEqual(everything(), before)
                self.assert_no_tool_was_asked()


class Requests(OracleRunCase):
    def test_a_request_that_cannot_be_used_runs_nothing(self):
        a = self.probe("Foundation/Data/count")
        requests = [
            [], [a, a], ["Foundation/Data"], ["Foundation/Data/count.swift"], ["../Data/count"], ["Foundation/Data/absent"],
            ["foundation/data/count"], ["1Foundation/Data/count"], ["Foundation/Data/count\n"], ["--no-such-option", a],
            ["--timeout", "0", a], ["--timeout", "-1", a], ["--timeout", "nan", a], ["--timeout", "inf", a],  # limit: rejected input, nothing runs
            ["--timeout", "601", a], ["--timeout", "1e999", a], ["--timeout", "soon", a],  # limit: rejected input, nothing runs
            ["--ids-file", os.path.join(self.tmp, "absent.txt")], ["--ids-file", self.tmp],
        ]
        for request in requests:
            with self.subTest(request=request):
                self.assertEqual(self.run_oracle(*request), 2, self.stderr)
                self.assertTrue(self.report["error"])
                self.assert_nothing_ran()

    def test_a_probe_tree_that_gen_registry_refuses_runs_nothing(self):
        a = self.probe("Foundation/Data/count")
        os.symlink("count.swift", os.path.join(self.root, "conformance", "probes", "Foundation", "Data", "linked.swift"))
        self.assertEqual(self.run_oracle(a), 2, self.stderr)
        self.assertIn("gen-registry", self.report["error"])
        self.assert_nothing_ran()

    def test_a_table_of_more_than_16_mib_is_read(self):
        a = self.probe("Foundation/Data/count")
        tool = os.path.join(self.root, "tools", "gen-registry")
        with open(tool, encoding="utf-8") as f:
            real = f.read()
        os.remove(tool)
        self.write("tools/gen-registry-real", real.encode("utf-8"))
        self.write("tools/gen-registry", b"""import os, subprocess, sys
status = subprocess.call([sys.executable, __file__ + "-real"] + sys.argv[1:])
if status == 0 and "json" in sys.argv:
    with open(sys.argv[sys.argv.index("--output") + 1], "a") as f:
        f.write(" " * (17 * 1024 * 1024))
sys.exit(status)
""")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(len(self.written()), 1)

    def test_an_api_list_that_cannot_be_read_ends_the_run(self):
        a = self.probe("Foundation/Data/count")
        self.write("api-docs/Foundation.json", b'{"symbols": [{"name": "NSObject"}]}')
        self.assertEqual(self.run_oracle(a), 2, self.stderr)
        self.assertEqual(self.launches(), [])
        self.assertEqual(self.written(), [])

    def test_api_docs_that_name_no_class_run_nothing(self):
        a = self.probe("Foundation/Data/count")

        def no_file():
            os.remove(os.path.join(self.root, "api-docs", "UIKit.json"))

        def no_directory():
            shutil.rmtree(os.path.join(self.root, "api-docs"))

        def no_class():
            self.write("api-docs/UIKit.json", json.dumps({"symbols": [{"name": "CGRect", "kind": "struct"}]}).encode())

        def no_symbol():
            self.write("api-docs/UIKit.json", b'{"symbols": []}')

        def other_names_only():
            no_file()
            self.write("api-docs/UIKit.txt", b"UIView\n")
            self.write("api-docs/.hidden.json", json.dumps({"symbols": [{"name": "UIView", "kind": "class"}]}).encode())

        for make in (no_file, no_directory, no_class, no_symbol, other_names_only):
            with self.subTest(tree=make.__name__):
                shutil.rmtree(os.path.join(self.root, "api-docs"), True)
                os.makedirs(os.path.join(self.root, "api-docs"))
                self.write("api-docs/UIKit.json", json.dumps({"symbols": [{"name": "UIView", "kind": "class"}]}).encode())
                make()
                self.assertEqual(self.run_oracle(a), 2, self.stderr)
                self.assertIn("api-docs", self.report["error"])
                self.assertEqual(self.report["probes"], [])
                self.assert_nothing_ran()


def load_source(name, path):
    loader = importlib.machinery.SourceFileLoader(name, path)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class HeldApart(OracleRunCase):
    """PROMPT.md §7.4: what a run says of a holdout probe is in files below a path the hooks keep
    implementers from reading; everything else has the failed areas and that path. README
    "Holdout probes" states the two places this holds for only once the oracle daemon reads them
    elsewhere: standard output and the screenshots. The quarantine line is kept apart too."""

    MARKER = "zebra_marker_of_the_source"
    NAME = "kept_apart"

    def setUp(self):
        super().setUp()
        self.kept_from_implementers = load_source("nashi_pretool_hook", os.path.join(REPO, ".claude", "hooks", "pretool.py")).HOLDOUT_PATH
        self.k = "Foundation/Data/" + self.NAME
        source = ("import ProbeKit\n// %s\nfunc probe_Foundation_Data_%s(_ r: Recorder) { r.record(\"v\", 1) }\n" % (self.MARKER, self.NAME)).encode()
        self.write("conformance/%s/%s.swift" % (HELD, self.k), source)
        self.sources[self.k] = hashlib.sha256(source).hexdigest()
        self.a = self.probe("Foundation/Data/count")

    def exposed(self):
        """Every file of --work, --out, and the app's data container that names the probe or
        quotes it, in its path or its bytes, outside the paths kept from implementers."""
        found = []
        for top in (self.work, self.out, os.path.join(self.state, "container")):
            for base, _, names in os.walk(top):
                for name in names:
                    path = os.path.join(base, name)
                    relative = os.path.relpath(path, top)
                    if self.kept_from_implementers.search(relative):
                        continue
                    with open(path, "rb") as f:
                        body = f.read()
                    if any(text in relative or text.encode() in body for text in (self.MARKER, self.NAME)):
                        found.append(relative)
        return sorted(found)

    def assert_held_apart(self, exposed=()):
        for text in (self.MARKER, self.NAME):
            self.assertNotIn(text, self.stderr)
        self.assertEqual(self.exposed(), sorted(exposed))
        self.assertRegex("conformance/%s/report.json" % HELD, self.kept_from_implementers)
        self.assertEqual(self.elsewhere[HELD + "_report"], "conformance/%s/report.json" % HELD)
        self.assertEqual([p["id"] for p in self.elsewhere["probes"]], [p["id"] for p in self.report["probes"] if not p[HELD]])

    def test_every_kind_of_result_of_a_holdout_probe_is_kept_apart(self):
        said = "cannot find '%s' in scope" % self.MARKER
        kinds = {
            "golden": ({}, {}, 0, []),
            "quarantined": ({"values": [1, 2, 3]}, {}, 1, []),
            "build_error": ({}, {"build_errors": {self.k: said}}, 1, []),
            "crash": ({"crash_on": [2]}, {}, 1, []),
            "timeout": ({"timeout_on": [1]}, {}, 1, []),
            "error": ({"replace": ['"schema": 1', '"schema": 2']}, {}, 4, []),
        }
        for status, (behavior, machine, code, exposed) in kinds.items():
            with self.subTest(status=status):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine.update(machine)
                self.machine["probes"] = {self.k: behavior}
                self.assertEqual(self.run_oracle(self.a, self.k), code, self.stderr)
                self.assertEqual(self.statuses(), {self.a: "golden", self.k: status})
                self.assert_held_apart(exposed)
                self.assertEqual(self.elsewhere[HELD + "_failed_areas"], [] if status == "golden" else ["Foundation/Data"])
                self.assertIsNone(self.elsewhere["error"])
                # The author of the probe still gets all of it, in the holdout's directory.
                with open(os.path.join(self.work, "conformance", HELD, "report.json")) as f:
                    whole = {p["id"]: p for p in json.load(f)["probes"]}[self.k]
                self.assertEqual(whole["status"], status)
                if status == "quarantined":
                    with open(os.path.join(self.out, "conformance", "goldens", "_" + HELD, "quarantine.txt")) as f:
                        self.assertEqual(f.read(), "%s oracle: 3 runs did not agree\n" % self.k)
                    self.assertFalse(os.path.lexists(os.path.join(self.out, "conformance", "quarantine.txt")))
                if status == "build_error":
                    self.assertIn(said, whole["detail"])
                if status == "crash":
                    self.assertIn("boom in " + self.k, whole["detail"])
                logs = os.path.join(self.work, "conformance", HELD, "logs")
                self.assertTrue(os.listdir(logs))
                self.assertFalse(os.path.lexists(os.path.join(self.work, "logs")))
                self.assertFalse(os.path.lexists(os.path.join(self.work, "build")))

    def test_a_golden_of_a_holdout_probe_is_only_below_the_holdout_goldens(self):
        self.assertEqual(self.run_oracle(self.k), 0, self.stderr)
        self.assertEqual(self.written(), [self.golden(self.k, held=True)])
        self.assertRegex(self.golden(self.k, held=True), self.kept_from_implementers)
        self.assert_held_apart()
        self.assertEqual(self.elsewhere["probes"], [])

    def test_a_screenshot_of_a_holdout_probe_is_where_the_daemon_fetches_it(self):
        self.machine["probes"] = {self.k: {"screenshots": ["whole"]}}
        self.assertEqual(self.run_oracle(self.k), 0, self.stderr)
        self.assert_held_apart(["shots/Foundation/Data/%s/whole.png" % self.NAME])

    def test_what_stops_a_run_that_names_a_holdout_probe_is_kept_apart(self):
        pointer = POINTER

        def host_does_not_build():
            self.machine["host_error"] = "cannot find type '%s' in scope" % self.MARKER
            return [self.a, self.k], 4, self.MARKER

        def environment_differs():
            self.machine["xcodebuild"] = "Xcode 26.4\nBuild version 17E100"
            return [self.a, self.k], 3, "26.4"

        def asked_twice():
            return [self.k, self.a, self.k], 2, "the probe %s was asked for twice" % self.k

        def the_run_fails():
            self.machine["probes"] = {self.k: {"screenshots": ["whole"]}}
            self.machine["host_blocks_shots"] = os.path.join(self.work, "shots", "Foundation")
            return [self.k], 4, "Traceback"

        for make in (host_does_not_build, environment_differs, asked_twice, the_run_fails):
            with self.subTest(stop=make.__name__):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                ids, code, reason = make()
                self.assertEqual(self.run_oracle(*ids), code, self.stderr)
                self.assertEqual(self.stderr, "oracle/run.sh: %s\n" % pointer)
                self.assertEqual(self.elsewhere["error"], pointer)
                self.assertEqual(self.elsewhere[HELD + "_failed_areas"], ["Foundation/Data"])
                self.assert_held_apart()
                with open(os.path.join(self.work, "conformance", HELD, "report.json")) as f:
                    self.assertIn(reason, json.load(f)["error"])

    def test_a_public_probes_diagnostics_do_not_quote_a_holdout_probe(self):
        quoted = "func helper() { let %s = 1 }" % self.MARKER
        self.machine["notes_into"] = {self.a: [self.NAME, quoted]}
        self.assertEqual(self.run_oracle(self.a, self.k), 1, self.stderr)
        self.assertEqual(self.statuses(), {self.a: "build_error", self.k: "golden"})
        detail = self.entry(self.a)["detail"]
        self.assertIn("count.swift:4:6: error: invalid redeclaration of 'helper()'", detail)
        self.assertEqual(detail.splitlines()[-1], "note: in a %s probe of Foundation/Data (withheld)" % HELD)
        for text in (self.MARKER, self.NAME):
            self.assertNotIn(text, detail)
        self.assert_held_apart()
        # The log of that build, in the holdout's directory, has what was withheld.
        logs = os.path.join(self.work, "conformance", HELD, "logs")
        texts = []
        for name in sorted(os.listdir(logs)):
            with open(os.path.join(logs, name)) as f:
                texts.append(f.read())
        self.assertEqual([quoted in text for text in texts], [False, True, False, False, False, False], texts)

    def test_a_public_probes_log_holds_nothing_a_holdout_probe_of_the_same_launch_printed(self):
        z = self.probe("Foundation/Data/z_crash")
        printed = "recorded value 42"  # a line of the holdout probe's output that does not name it
        for lost in (True, False):
            with self.subTest(start_line_lost=lost):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine["probes"] = {z: {"crash_on": [1], "start_not_printed": lost}, self.k: {"says": [printed]}}
                self.assertEqual(self.run_oracle(self.k, z), 1, self.stderr)
                self.assertEqual(self.statuses(), {self.k: "golden", z: "crash"})
                elsewhere = {p["id"]: p for p in self.elsewhere["probes"]}[z]["detail"]
                if lost:
                    # Without the line of its own start, the log is the whole console of the launch.
                    self.assertIn("OracleHost: start %s\n%s\nOracleHost: done %s\n" % (self.k, printed, self.k), self.entry(z)["detail"])
                    self.assertEqual(elsewhere, WITHHELD_LOG)
                else:
                    self.assertEqual(elsewhere, "OracleHost: start %s\nFatal error: ProbeKit: boom in %s" % (z, z))
                    self.assertEqual(self.entry(z)["detail"], elsewhere)
                self.assertNotIn(printed, json.dumps(self.elsewhere))
                self.assert_held_apart()

    def test_a_public_probes_diagnostics_do_not_name_a_holdout_probe_in_any_form(self):
        forms = ["cannot convert 'probe_Foundation_Data_%s' to the expected type" % self.NAME,
                 "'helper()' is also declared in %s.swift" % self.NAME,
                 "undefined symbol $s10OracleHost30probe_Foundation_Data_%syy" % self.NAME,
                 "ambiguous with a declaration of %s" % self.k]
        for said in forms:
            with self.subTest(said=said):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine["build_errors"] = {self.a: said}
                self.assertEqual(self.run_oracle(self.a, self.k), 1, self.stderr)
                self.assertEqual(self.statuses(), {self.a: "build_error", self.k: "golden"})
                self.assertIn(said, self.entry(self.a)["detail"])
                lines = self.elsewhere["probes"][0]["detail"].split("\n")
                self.assertEqual(lines[0], WITHHELD_LINE)
                self.assertIn("    let x = y", lines)
                self.assert_held_apart()

    def test_an_argument_that_is_no_id_and_names_a_holdout_probe_is_kept_apart(self):
        listed = os.path.join(self.tmp, "ids.txt")
        with open(listed, "w") as f:
            f.write("%s and more\n" % self.k)
        requests = [["conformance/%s/%s.swift" % (HELD, self.k)], [self.k + ".swift"], [self.k.upper()], ["--ids-file", listed],
                    ["--no-such-option=" + self.k, self.a], [self.a, "probe_" + self.k.replace("/", "_")]]
        for request in requests:
            with self.subTest(request=request):
                self.assertEqual(self.run_oracle(*request), 2, self.stderr)
                self.assertEqual(self.stderr, "oracle/run.sh: %s\n" % POINTER)
                self.assertEqual(self.elsewhere["error"], POINTER)
                self.assertEqual(self.elsewhere[HELD + "_failed_areas"], ["Foundation/Data"])
                self.assertNotIn(self.NAME, self.stderr.lower())
                self.assert_held_apart()
                self.assertIn(self.NAME, self.report["error"].lower())
                self.assert_nothing_ran()

    def test_an_argument_that_is_no_id_and_names_no_holdout_probe_is_named(self):
        for request, said in ([self.a + ".swift"], repr(self.a + ".swift")), (["--no-such-option", self.a], "--no-such-option"):
            with self.subTest(request=request):
                self.assertEqual(self.run_oracle(*request), 2, self.stderr)
                self.assertIn(said, self.stderr)
                self.assertEqual(self.elsewhere, self.report)

    def test_a_tree_refused_for_its_holdout_is_kept_apart_when_only_public_probes_are_asked_for(self):
        entry = "zebra_linked_entry"
        os.symlink(self.NAME + ".swift", os.path.join(self.root, "conformance", HELD, "Foundation", "Data", entry + ".swift"))
        self.assertEqual(self.run_oracle(self.a), 2, self.stderr)
        self.assertEqual(self.stderr, "oracle/run.sh: %s\n" % POINTER)
        self.assertEqual(self.elsewhere["error"], POINTER)
        self.assertIn("gen-registry", self.report["error"])
        self.assertNotIn(entry, self.stderr + json.dumps(self.elsewhere))
        self.assert_held_apart()
        self.assert_nothing_ran()

    def test_a_note_in_another_public_probe_is_quoted(self):
        b = self.probe("Foundation/Data/other")
        quoted = "func helper() { let seen = 1 }"
        self.machine["notes_into"] = {self.a: ["other", quoted]}
        self.assertEqual(self.run_oracle(self.a, b), 1, self.stderr)
        self.assertEqual(self.statuses(), {self.a: "build_error", b: "golden"})
        self.assertIn("other.swift:2:6: note: 'helper()' previously declared here\n" + quoted, self.entry(self.a)["detail"])

    def test_a_run_without_a_holdout_probe_keeps_nothing_apart_and_says_why_it_stopped(self):
        self.machine["xcodebuild"] = "Xcode 26.4\nBuild version 17E100"
        self.assertEqual(self.run_oracle(self.a), 3, self.stderr)
        self.assertIn("the Xcode version is 26.4, pinned is 26.3", self.stderr)
        self.assertEqual(self.elsewhere, self.report)
        self.assertNotIn(HELD + "_report", self.elsewhere)
        self.assertFalse(os.path.lexists(os.path.join(self.work, "conformance")))

    def test_a_holdout_report_that_cannot_be_written_is_status_4_and_named(self):
        path = os.path.join(self.work, "conformance", HELD, "report.json")
        elsewhere = os.path.join(self.tmp, "elsewhere.json")
        for name, blocked in (("a directory", {"host_makes_directory": path}), ("a link", {"host_makes_link": [elsewhere, path]})):
            with self.subTest(entry=name):
                self.reset()
                self.machine = copy.deepcopy(MACHINE)
                self.machine.update(blocked)
                self.assertEqual(self.run_oracle(self.a, self.k, report_file=False), 4, self.stderr)
                self.assertIn("%s cannot be written" % path, self.report["error"])
                self.assertEqual(self.stderr, "oracle/run.sh: %s cannot be written (OSError)\n" % path)
                self.assertEqual(self.statuses(), {self.a: "golden", self.k: "golden"})
                with open(os.path.join(self.work, "report.json")) as f:
                    said = json.load(f)
                self.assertEqual((said["exit"], [p["id"] for p in said["probes"]]), (4, [self.a]))
                self.assertEqual(said["error"], "%s cannot be written (OSError)" % path)
                self.assertFalse(os.path.lexists(elsewhere))
                self.assertTrue(os.path.isdir(path) or os.path.islink(path))


class LeftOver(OracleRunCase):
    """.claude/agents/nashi-implementer.md R57: what an earlier run left is replaced or removed
    by the run that owns it, or the run fails naming it; a golden and a quarantine line are named and
    never changed."""

    def leave(self, relative, body="left by an earlier run"):
        path = os.path.join(self.work, relative)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(body)

    def kept(self):
        found = []
        for base, directories, names in os.walk(self.work):
            found.extend(os.path.relpath(os.path.join(base, name), self.work) for name in names + [d for d in directories if not os.listdir(os.path.join(base, d))])
        return sorted(found)

    def test_a_run_that_stops_early_leaves_nothing_of_an_earlier_run_in_work(self):
        a = self.probe("Foundation/Data/count")

        def environment_differs():
            self.machine["xcodebuild"] = "Xcode 26.4\nBuild version 17E100"
            return [a], 3

        stops = {"a bad timeout": lambda: (["--timeout", "0", a], 2), "an option nobody knows": lambda: (["--no-such-option", a], 2),  # limit: rejected input, nothing runs
                 "no such probe": lambda: (["Foundation/Data/absent"], 2), "another environment": environment_differs}
        for name, make in stops.items():
            with self.subTest(stop=name):
                self.machine = copy.deepcopy(MACHINE)
                for relative in ("report.json", "logs/001.log", "shots/Foundation/Data/count/whole.png", "build/OracleHost.app/OracleHost",
                                 "stage/RegisteredProbes.swift", "conformance/%s/report.json" % HELD, "conformance/%s/logs/001.log" % HELD,
                                 "conformance/%s/stage/conformance/%s/Foundation/Data/kept.swift" % (HELD, HELD)):
                    self.leave(relative)
                arguments, code = make()
                self.assertEqual(self.run_oracle(*arguments), code, self.stderr)
                self.assertEqual(self.kept(), ["report.json", "shots"])
                self.assertEqual(self.elsewhere["exit"], code)

    def test_a_run_replaces_the_working_output_of_an_earlier_one(self):
        a = self.probe("UIKit/View/shot")
        b = self.probe("UIKit/View/held", held=True)
        self.machine["probes"] = {a: {"screenshots": ["whole"]}}
        self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
        self.assertIn("conformance/%s/report.json" % HELD, self.kept())
        self.leave("shots/UIKit/View/gone/whole.png")
        self.leave("conformance/%s/logs/999.log" % HELD)
        self.machine["probes"] = {}
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        kept = self.kept()
        self.assertEqual([name for name in kept if name.startswith(("shots", "conformance"))], ["shots"])
        self.assertIn("logs/001.log", kept)
        self.assertEqual(self.entry(a)["screenshots"], [])

    def test_something_in_the_way_in_work_ends_the_run_and_is_not_written_through(self):
        a = self.probe("Foundation/Data/count")
        elsewhere = os.path.join(self.tmp, "elsewhere")

        def link(path):
            os.symlink(elsewhere, path)

        def file(path):
            with open(path, "w") as f:
                f.write("kept")

        for relative in ("logs", "shots", "build", "stage", "conformance", "conformance/" + HELD):
            for make in (link, file, os.mkfifo):
                with self.subTest(entry=relative, kind=make.__name__):
                    self.reset()
                    shutil.rmtree(self.work, True)
                    shutil.rmtree(elsewhere, True)
                    os.makedirs(elsewhere)
                    path = os.path.join(self.work, relative)
                    os.makedirs(os.path.dirname(path))
                    make(path)
                    self.assertEqual(self.run_oracle(a, report_file=False), 4, self.stderr)
                    self.assertIn("%s is in the way and is not a directory" % path, self.report["error"])
                    self.assert_nothing_ran()
                    self.assertEqual(os.listdir(elsewhere), [])
                    self.assertTrue(os.path.lexists(path) and not os.path.isdir(path) or os.path.islink(path))

    def test_a_report_is_not_written_through_a_link(self):
        a = self.probe("Foundation/Data/count")
        elsewhere = os.path.join(self.tmp, "elsewhere.json")
        os.makedirs(self.work)
        os.symlink(elsewhere, os.path.join(self.work, "report.json"))
        self.assertEqual(self.run_oracle(a, report_file=False), 4, self.stderr)
        self.assertIn("report.json cannot be written", self.report["error"])
        self.assertFalse(os.path.lexists(elsewhere))
        self.assertTrue(os.path.islink(os.path.join(self.work, "report.json")))

    def test_a_golden_of_an_earlier_run_is_named_when_this_run_gives_none(self):
        outcomes = {
            "quarantined": ({"values": [1, 2, 3]}, {}),
            "crash": ({"crash_on": [1]}, {}),
            "timeout": ({"timeout_on": [3]}, {}),
            "build_error": ({}, {"build_errors": {"Foundation/Data/was_golden": "cannot find 'y' in scope"}}),
        }
        for held in (False, True):
            for outcome, (behavior, machine) in outcomes.items():
                with self.subTest(outcome=outcome, held=held):
                    self.reset()
                    shutil.rmtree(os.path.join(self.root, "conformance"))
                    self.setUp_tree()
                    self.machine = copy.deepcopy(MACHINE)
                    a = self.probe("Foundation/Data/was_golden", held=held)
                    b = self.probe("Foundation/Data/steady")
                    self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
                    place = os.path.join(self.out, self.golden(a, held))
                    with open(place, "rb") as f:
                        before = f.read()
                    self.machine.update(machine)
                    self.machine["probes"] = {a: behavior}
                    os.remove(os.path.join(self.state, "counts.json"))
                    self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                    self.assertEqual(self.statuses(), {a: "error", b: "golden"})
                    detail = self.entry(a)["detail"]
                    self.assertIn("this run gives the probe no golden (%s), and %s holds the golden of an earlier run" % (outcome, place), detail)
                    if outcome == "build_error":
                        self.assertIn("cannot find 'y' in scope", detail)
                    with open(place, "rb") as f:
                        self.assertEqual(f.read(), before)
                    self.assertEqual(self.written(), sorted([self.golden(a, held), self.golden(b)]))

    def test_a_golden_of_the_same_id_in_the_other_set_is_named_and_spares_the_other_probes(self):
        # Every outcome of a holdout probe beside a public golden, and every outcome that gives a public
        # probe no golden beside a holdout golden; the public probe whose runs agree is the next test's.
        for held in (False, True):
            for outcome, behavior in (("quarantined", {"values": [1, 2, 3]}), ("crash", {"crash_on": [2]}), ("timeout", {"timeout_on": [1]}),
                                      ("the 3 runs agreed", {})):
                if not held and outcome == "the 3 runs agreed":
                    continue
                with self.subTest(outcome=outcome, held=held):
                    self.reset()
                    shutil.rmtree(os.path.join(self.root, "conformance"))
                    self.setUp_tree()
                    self.machine = copy.deepcopy(MACHINE)
                    a = self.probe("Foundation/Data/moved", held=held)  # it was in the other set when its golden was made
                    b = self.probe("Foundation/Data/steady")
                    stale = os.path.join(self.out, self.golden(a, not held))
                    os.makedirs(os.path.dirname(stale))
                    with open(stale, "w") as f:
                        f.write("of an earlier run")
                    self.machine["probes"] = {a: behavior}
                    self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                    self.assertIsNone(self.report["error"])
                    self.assertEqual(self.statuses(), {a: "error", b: "golden"})
                    self.assertIn(stale, self.entry(a)["detail"].split("\n")[0])
                    self.assertIn(outcome, self.entry(a)["detail"].split("\n")[0])
                    with open(stale) as f:
                        self.assertEqual(f.read(), "of an earlier run")
                    self.assertEqual(self.written(), sorted([self.golden(a, not held), self.golden(b)]))
                    self.assertEqual(self.stderr, "")
                    if not held:  # the place named is one of the holdout's goldens: only the whole report names it
                        said = {p["id"]: p for p in self.elsewhere["probes"]}[a]["detail"].split("\n")[0]
                        self.assertRegex(said, WITHHELD_EARLIER)
                        self.assertIn(outcome, said)
                        self.assertNotIn("_" + HELD, json.dumps(self.elsewhere))

    def moved(self, extra=()):
        """A public probe with a holdout golden of an earlier run, and a probe beside it."""
        self.reset()
        shutil.rmtree(os.path.join(self.root, "conformance"))
        self.setUp_tree()
        self.machine = copy.deepcopy(MACHINE)
        a = self.probe("Foundation/Data/moved")  # it was a holdout probe when its golden was made
        b = self.probe("Foundation/Data/steady")
        stale = os.path.join(self.out, self.golden(a, True))
        os.makedirs(os.path.dirname(stale))
        with open(stale, "w") as f:
            f.write("of an earlier run")
        return a, b, stale

    def test_a_public_probe_whose_runs_agree_replaces_the_holdout_golden_of_its_id(self):
        a, b, stale = self.moved()
        self.assertEqual(self.run_oracle(a, b), 0, self.stderr)
        self.assertIsNone(self.report["error"])
        self.assertEqual(self.statuses(), {a: "golden", b: "golden"})
        self.assertEqual(self.entry(a)["golden"], self.golden(a))
        with open(os.path.join(self.out, self.golden(a)), "rb") as f:
            self.assertEqual(f.read(), document(a, self.sources[a], 1))
        self.assertFalse(os.path.lexists(stale))
        self.assertEqual(self.written(), sorted([self.golden(a), self.golden(b)]))
        replaced = "the golden of an earlier run for the same id in the other set of probes was replaced by this run's golden"
        self.assertEqual(self.entry(a)["detail"].split("\n"), [replaced, "%s was removed" % stale])
        self.assertEqual(self.entry(b)["detail"], "")
        self.assertEqual(self.stderr, "")
        # The whole report names the file removed; report.json says only that the golden was replaced.
        said = {p["id"]: p for p in self.elsewhere["probes"]}[a]
        self.assertEqual((said["status"], said["detail"]), ("golden", replaced))
        self.assertNotIn("_" + HELD, json.dumps(self.elsewhere))
        self.assertEqual(self.elsewhere[HELD + "_failed_areas"], [])
        # Run again, the id has one golden: nothing more is removed and nothing is said of the other set.
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual(self.entry(a)["detail"], "")
        self.assertEqual(self.written(), sorted([self.golden(a), self.golden(b)]))

    def test_a_quarantine_line_still_keeps_the_holdout_golden_of_a_moved_probe(self):
        a, b, stale = self.moved()
        listing = os.path.join(self.out, "conformance", "quarantine.txt")
        with open(listing, "w") as f:
            f.write("%s oracle: 3 runs did not agree\n" % a)
        self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
        self.assertEqual(self.statuses(), {a: "error", b: "golden"})
        self.assertIn("lists the probe as quarantined", self.entry(a)["detail"])
        with open(stale) as f:
            self.assertEqual(f.read(), "of an earlier run")
        self.assertEqual(self.written(), sorted([self.golden(a, True), self.golden(b), "conformance/quarantine.txt"]))

    def test_no_holdout_golden_is_removed_for_a_probe_this_run_did_not_agree_on(self):
        a, b, stale = self.moved()
        # Not asked for: the run of the other probe leaves it.
        self.assertEqual(self.run_oracle(b), 0, self.stderr)
        self.assertTrue(os.path.isfile(stale))
        # Asked for and given no golden: named, and kept (the outcomes of the test above, here for a moved probe).
        for outcome, behavior in (("quarantined", {"values": [1, 2, 3]}), ("crash", {"crash_on": [1]}), ("timeout", {"timeout_on": [2]})):
            with self.subTest(outcome=outcome):
                a, b, stale = self.moved()
                self.machine["probes"] = {a: behavior}
                self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
                self.assertIn("this run gives the probe no golden (%s), and %s holds the golden of an earlier run" % (outcome, stale),
                              self.entry(a)["detail"])
                with open(stale) as f:
                    self.assertEqual(f.read(), "of an earlier run")
                self.assertEqual(self.written(), sorted([self.golden(a, True), self.golden(b)]))
        with self.subTest(outcome="build_error"):
            a, b, stale = self.moved()
            self.machine["build_errors"] = {a: "cannot find 'y' in scope"}
            self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
            self.assertIn("this run gives the probe no golden (build_error), and %s holds" % stale, self.entry(a)["detail"])
            self.assertEqual(self.written(), sorted([self.golden(a, True), self.golden(b)]))

    def holdout_tree(self):
        """Every entry below the holdout's goldens in --out, with its kind, links not followed."""
        found = []
        for base, dirs, names in os.walk(os.path.join(self.out, "conformance", "goldens", "_" + HELD)):
            for name in dirs + names:
                path = os.path.join(base, name)
                found.append((os.path.relpath(path, self.out), stat.S_IFMT(os.lstat(path).st_mode)))
        return sorted(found)

    def test_nothing_is_removed_through_an_entry_that_is_not_what_it_should_be(self):
        elsewhere = os.path.join(self.tmp, "elsewhere")

        def directory_link(stale):  # the area's directory of the holdout's goldens is a link
            area = os.path.dirname(stale)
            os.rename(area, elsewhere)
            os.symlink(elsewhere, area)

        def golden_link(stale):
            os.rename(stale, os.path.join(elsewhere, "moved.json"))
            os.symlink(os.path.join(elsewhere, "moved.json"), stale)

        def golden_directory(stale):
            os.remove(stale)
            os.makedirs(os.path.join(stale, "inside"))

        def golden_fifo(stale):
            os.remove(stale)
            os.mkfifo(stale)

        def golden_case(stale):
            os.rename(stale, os.path.join(os.path.dirname(stale), "Moved.json"))

        def area_case(stale):
            area = os.path.dirname(stale)
            os.rename(area, os.path.join(os.path.dirname(area), "data"))

        def module_file(stale):
            module = os.path.dirname(os.path.dirname(stale))
            shutil.rmtree(module)
            with open(module, "w") as f:
                f.write("not a directory")

        # An entry on the path of the area's directory may hide the holdout golden of every probe of the
        # area, so each public probe of the area is refused; a probe of another module is not.
        for make, area_wide in ((directory_link, True), (golden_link, False), (golden_directory, False), (golden_fifo, False),
                                (golden_case, False), (area_case, True), (module_file, True)):
            with self.subTest(entry=make.__name__):
                a, b, stale = self.moved()
                c = self.probe("UIKit/Other/apart")
                shutil.rmtree(elsewhere, True)
                os.makedirs(elsewhere)
                make(stale)
                before = sorted(os.listdir(elsewhere))
                tree = self.holdout_tree()
                self.assertEqual(self.run_oracle(a, b, c), 4, self.stderr)
                self.assertIsNone(self.report["error"])
                refused = [a, b] if area_wide else [a]
                self.assertEqual(self.statuses(), {a: "error", b: "error" if area_wide else "golden", c: "golden"})
                for identifier in refused:
                    first = self.entry(identifier)["detail"].split("\n")[0]
                    self.assertIn("the golden cannot be written: ", first)
                    self.assertIn(os.path.join(self.out, "conformance", "goldens", "_" + HELD), first)
                    self.assertFalse(os.path.lexists(os.path.join(self.out, self.golden(identifier))))
                    said = {p["id"]: p for p in self.elsewhere["probes"]}[identifier]["detail"].split("\n")[0]
                    self.assertRegex(said, WITHHELD_EARLIER)
                self.assertEqual(sorted(os.listdir(elsewhere)), before)
                self.assertEqual(self.holdout_tree(), tree)
                for identifier in {b, c} - set(refused):
                    self.assertTrue(os.path.isfile(os.path.join(self.out, self.golden(identifier))))
                self.assertNotIn("_" + HELD, json.dumps(self.elsewhere))

    def test_a_holdout_golden_that_cannot_be_removed_leaves_the_new_golden_and_names_it(self):
        if os.geteuid() == 0:
            self.skipTest("root removes a file from a directory it may not write")
        a, b, stale = self.moved()
        area = os.path.dirname(stale)
        os.chmod(area, 0o555)
        self.addCleanup(os.chmod, area, 0o755)
        self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
        self.assertEqual(self.statuses(), {a: "error", b: "golden"})
        lines = self.entry(a)["detail"].split("\n")
        self.assertEqual(lines[0], "this run's golden was written, and the golden of an earlier run for the same id in the other set of probes could not be removed")
        self.assertIn("%s: the golden of an earlier run for the same id in the other set of probes cannot be removed" % stale, lines[1])
        self.assertTrue(os.path.isfile(stale))
        with open(os.path.join(self.out, self.golden(a)), "rb") as f:
            self.assertEqual(f.read(), document(a, self.sources[a], 1))
        said = {p["id"]: p for p in self.elsewhere["probes"]}[a]["detail"]
        self.assertEqual(said, lines[0])

    def test_a_golden_in_both_sets_is_named_twice(self):
        a = self.probe("Foundation/Data/moved")
        places = [os.path.join(self.out, self.golden(a, held)) for held in (False, True)]
        for place in places:
            os.makedirs(os.path.dirname(place))
            with open(place, "w") as f:
                f.write("of an earlier run")
        self.machine["probes"] = {a: {"values": [1, 2, 3]}}
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertIn("%s holds the golden of an earlier run, and so does %s" % tuple(places), self.entry(a)["detail"])
        self.assertEqual(self.written(), sorted([self.golden(a), self.golden(a, True)]))

    def test_an_error_that_names_an_earlier_golden_keeps_its_first_line_after_a_long_log(self):
        a = self.probe("Foundation/Data/was_golden")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.machine["build_errors"] = {a: "x" * 20000}
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        lines = self.entry(a)["detail"].split("\n")
        self.assertIn("this run gives the probe no golden (build_error), and %s holds" % os.path.join(self.out, self.golden(a)), lines[0])
        self.assertEqual(lines[1], "[...]")
        self.assertIn("note: declared here", lines[-1])

    def test_a_report_that_was_not_finished_is_not_kept(self):
        a = self.probe("Foundation/Data/count")
        for name in ("report.json.tmp", "report.json.4242.tmp"):
            self.leave(name)
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual([name for name in os.listdir(self.work) if name.startswith("report")], ["report.json"])
        os.remove(os.path.join(self.work, "report.json"))
        os.makedirs(os.path.join(self.work, "report.json"))
        self.assertEqual(self.run_oracle(a, report_file=False), 4, self.stderr)
        self.assertEqual([name for name in os.listdir(self.work) if name.startswith("report")], ["report.json"])

    def setUp_tree(self):
        for name in ("probes", HELD):
            os.makedirs(os.path.join(self.root, "conformance", name))
        self.write("conformance/ProbeKit/Sources/Recorder.swift", b"// ProbeKit\n")
        self.write("conformance/fonts/Test-Regular.ttf", REGULAR)
        self.write("conformance/fonts/Test-Bold.ttf", BOLD)
        self.copy_unregistered_fonts()

    def test_a_quarantine_line_is_named_when_this_run_agrees(self):
        a = self.probe("Foundation/Data/listed")
        b = self.probe("Foundation/Data/steady")
        os.makedirs(os.path.join(self.out, "conformance"))
        listing = os.path.join(self.out, "conformance", "quarantine.txt")
        with open(listing, "w") as f:
            f.write("Foundation/Data/listed oracle: 3 runs did not agree\n")
        self.assertEqual(self.run_oracle(a, b), 4, self.stderr)
        self.assertEqual(self.statuses(), {a: "error", b: "golden"})
        self.assertIn("the 3 runs agreed, and %s lists the probe as quarantined" % listing, self.entry(a)["detail"])
        self.assertIn("discard it with tools/conform --discard Foundation/Data/listed, and give up what it asked or ask it under a new name",
                      self.entry(a)["detail"])
        self.assertEqual(self.written(), sorted([self.golden(b), "conformance/quarantine.txt"]))
        self.assertEqual(self.quarantine_lines(), ["Foundation/Data/listed oracle: 3 runs did not agree"])

    def test_the_writers_the_daemon_uses_name_what_disagrees_and_change_nothing(self):
        run = load_source("nashi_oracle_run_under_test", os.path.join(os.path.dirname(HERE), "run.py"))
        for held in (False, True):
            with self.subTest(held=held):
                self.reset()
                probe = run.Probe("Foundation/Data/count", held, b"source")
                place = os.path.join(self.out, self.golden(probe.id, held))
                self.assertEqual(run.write_golden(self.out, probe, b"first\n"), (self.golden(probe.id, held), None))
                with self.assertRaisesRegex(ValueError, re.escape(place) + ": a golden of an earlier run is there"):
                    run.quarantine(self.out, ["Foundation/Data/other", probe.id], holdout=set())
                self.assertEqual(self.written(), [self.golden(probe.id, held)])
                run.quarantine(self.out, ["Foundation/Data/other"], holdout=set())
                other = run.Probe("Foundation/Data/other", held, b"source")
                with self.assertRaisesRegex(ValueError, r"quarantine\.txt lists Foundation/Data/other as quarantined"):
                    run.write_golden(self.out, other, b"second\n")
                self.assertEqual(self.written(), sorted([self.golden(probe.id, held), "conformance/quarantine.txt"]))
                self.assertEqual(self.quarantine_lines(), ["Foundation/Data/other oracle: 3 runs did not agree"])
                # A golden is replaced by the golden of a later run that agrees (PROMPT.md §2.3 item 3).
                run.write_golden(self.out, probe, b"later\n")
                with open(place, "rb") as f:
                    self.assertEqual(f.read(), b"later\n")
                moved = run.Probe(probe.id, not held, b"source")
                if not held:
                    # A holdout probe gets no golden beside a public one: a probe that is or was public never moves into the holdout.
                    with self.assertRaisesRegex(run.OtherSet, re.escape(place) + ": a golden of an earlier run is there for the same id in the other set"):
                        run.write_golden(self.out, moved, b"moved\n")
                    self.assertFalse(os.path.lexists(os.path.join(self.out, self.golden(probe.id, not held))))
                    with open(place, "rb") as f:
                        self.assertEqual(f.read(), b"later\n")
                    continue
                # A public probe's golden replaces the holdout golden of its id, written first and removed after.
                self.assertEqual(run.write_golden(self.out, moved, b"moved\n"), (self.golden(probe.id), self.golden(probe.id, True)))
                self.assertFalse(os.path.lexists(place))
                with open(os.path.join(self.out, self.golden(probe.id)), "rb") as f:
                    self.assertEqual(f.read(), b"moved\n")
                self.assertEqual(self.written(), sorted([self.golden(probe.id), "conformance/quarantine.txt"]))
                # A write that fails removes nothing.
                again = run.Probe("Foundation/Data/again", True, b"source")
                held_place = os.path.join(self.out, self.golden(again.id, True))
                run.write_golden(self.out, again, b"held\n")
                os.makedirs(os.path.join(self.out, self.golden(again.id)))  # the public golden's name is taken by a directory
                with self.assertRaisesRegex(ValueError, "in the way of the golden and not a regular file"):
                    run.write_golden(self.out, run.Probe(again.id, False, b"source"), b"public\n")
                with open(held_place, "rb") as f:
                    self.assertEqual(f.read(), b"held\n")

    def test_the_quarantine_writer_takes_the_place_of_a_golden_of_another_source_only(self):
        """ADR-0059: run.quarantine with `replacing` appends the line beside a golden of another
        source, which the caller removes, and refuses a golden of this source, one without a
        source, and a golden of the other set; nothing is appended when it refuses."""
        run = load_source("nashi_oracle_run_under_test", os.path.join(os.path.dirname(HERE), "run.py"))
        identifier = "Foundation/Data/count"
        source = hashlib.sha256(b"now").hexdigest()
        cases = (("of another source", False, document(identifier, hashlib.sha256(b"before").hexdigest(), 1), None),
                 ("of this source", False, document(identifier, source, 1), "for this same source"),
                 ("of no source", False, b'{"probe": "Foundation/Data/count"}\n', "does not name this probe and a source_sha256"),
                 ("of another probe", False, document("Foundation/Data/other", hashlib.sha256(b"before").hexdigest(), 1),
                  "does not name this probe and a source_sha256"),
                 ("not JSON", False, b"{", "cannot say of which source it is"),
                 ("in the other set", True, document(identifier, hashlib.sha256(b"before").hexdigest(), 1), "in the other set"))
        for what, other_set, body, refused in cases:
            with self.subTest(what):
                self.reset()
                place = os.path.join(self.out, self.golden(identifier, other_set))
                os.makedirs(os.path.dirname(place))
                with open(place, "wb") as f:
                    f.write(body)
                if refused is None:
                    self.assertEqual(run.changed_golden(self.out, identifier, False, source), place)
                    run.quarantine(self.out, [identifier], {identifier: (False, source)}, holdout=set())
                    self.assertEqual(self.quarantine_lines(), ["%s oracle: 3 runs did not agree" % identifier])
                else:
                    with self.assertRaisesRegex(ValueError, re.escape(place) + ".*" + refused):
                        run.quarantine(self.out, [identifier], {identifier: (False, source)}, holdout=set())
                    self.assertEqual(self.written(), [self.golden(identifier, other_set)])
                with open(place, "rb") as f:
                    self.assertEqual(f.read(), body)
        self.reset()
        self.assertIsNone(run.changed_golden(self.out, identifier, False, source))

    def test_the_container_keeps_neither_plan_nor_output_and_what_is_not_the_runs_stays(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/crashes")
        self.machine["probes"] = {b: {"crash_on": [3]}}
        directory = os.path.join(self.state, "container", "Documents", "oracle")
        self.assertEqual(self.run_oracle(a, b), 1, self.stderr)
        self.assertFalse(os.path.lexists(directory))
        with open(os.path.join(self.state, "plans.jsonl")) as f:
            self.assertEqual(len(f.read().splitlines()), len(self.launches()))
        os.makedirs(directory)
        with open(os.path.join(directory, "not-the-runs.txt"), "w") as f:
            f.write("kept")
        self.machine["host"] = "line_after_end"  # the run stops with status 4 after a launch
        self.assertEqual(self.run_oracle(a), 4, self.stderr)
        self.assertEqual(os.listdir(directory), ["not-the-runs.txt"])


class Contract(unittest.TestCase):
    """The parts of README.md that the code and the tests above stand on."""

    def setUp(self):
        with open(os.path.join(os.path.dirname(HERE), "README.md")) as f:
            self.readme = f.read()
        with open(os.path.join(os.path.dirname(HERE), "run.py")) as f:
            self.program = f.read()

    def test_the_versions_are_the_documented_ones(self):
        self.assertIn("| `report` 1 |", self.readme)
        self.assertIn("| `plan` 1 |", self.readme)
        self.assertRegex(self.program, r"(?m)^REPORT_VERSION = 1$")
        self.assertRegex(self.program, r"(?m)^PLAN_VERSION = 1$")
        with open(os.path.join(os.path.dirname(HERE), "Sources", "Core", "HostRun.swift")) as f:
            self.assertRegex(f.read(), r"static let version = 1\n")

    def test_the_statuses_and_exit_statuses_are_documented(self):
        table = self.readme.split("| `status` |")[1]
        self.assertEqual(set(re.findall(r"(?m)^\| `([a-z_]+)` \|", table.split("\n## ")[0])), STATUSES)
        found = re.search(r"(?m)^STATUSES = \((.*)\)$", self.program)
        self.assertEqual(set(re.findall(r'"([a-z_]+)"', found.group(1))), STATUSES)
        exits = self.readme.split("## Exit statuses")[1].split("\n## ")[0]
        self.assertEqual(re.findall(r"(?m)^\| (\d) \|", exits), ["0", "1", "2", "3", "4"])

    def test_what_a_replaced_holdout_golden_is_called_is_documented(self):
        report = " ".join(self.readme.split("## Report")[1].split("\n## ")[0].split())
        for name in ("REPLACED", "NOT_REMOVED"):
            sentence = re.search(r'(?m)^%s = "([^"]+)"$' % name, self.program)
            self.assertIsNotNone(sentence, name)
            self.assertIn("`%s`" % sentence.group(1), report)

    def test_what_stands_in_for_the_holdout_is_documented(self):
        report = " ".join(self.readme.split("## Report")[1].split("\n## ")[0].split())
        for sentence in (POINTER, WITHHELD_LINE, WITHHELD_LOG,
                         "what an earlier run left for this id says the opposite of this run's outcome (<outcome>); the whole report names it"):
            self.assertIn("`%s`" % sentence, report)

    def test_the_number_of_launches_of_one_plan_is_the_documented_one(self):
        self.assertRegex(self.program, r"(?m)^LAUNCH_ATTEMPTS = 3\b")
        self.assertIn("three times in all", " ".join(self.readme.split("## What the run does")[1].split("\n## ")[0].split()))

    def test_the_journal_words_are_documented(self):
        journal = self.readme.split("## Journal")[1].split("\n## ")[0]
        self.assertEqual(set(re.findall(r"(?m)^\| `([a-z]+)", journal)), {"begin", "env", "stop", "start", "done", "timeout", "missing", "end"})

    def test_the_quarantine_line_is_one_the_comparator_reads(self):
        with open(os.path.join(REPO, "tools", "comparator", "README.md")) as f:
            self.assertIn("one probe id as the first word of a line, anything after it is a note", f.read())
        self.assertIn("`<id> oracle: 3 runs did not agree`", self.readme)

    def test_run_sh_is_a_script_bash_accepts(self):
        self.assertTrue(os.access(RUN, os.X_OK))
        self.assertEqual(subprocess.run(["bash", "-n", RUN]).returncode, 0)
        with open(RUN) as f:
            self.assertIn("SPDX-License-Identifier: Apache-2.0", f.read())


if __name__ == "__main__":
    # `make lint` names this file alone: without arguments it runs the tests of the daemon's run
    # job (test_daemon.py) with its own, and a missing test_daemon.py is an error, not a skip.
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "harness", "tests"))
    import in_parts
    in_parts.main(("__main__", "test_daemon"))
