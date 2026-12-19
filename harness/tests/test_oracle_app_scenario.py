#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scenario format and live contract (oracle/README.md)."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
import app_scenario


class ScenarioTests(unittest.TestCase):
    def test_manifest_and_fixtures(self):
        doc, _ = app_scenario.manifest(ROOT / "apps/clean-architecture-swiftui")
        self.assertEqual([step["id"] for step in doc["steps"]],
                         ["launch", "search", "country", "flag", "close", "back"])
        self.assertEqual(len(doc["fixtures"]), 4)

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
            for changed in (dict(base, version=True), dict(base, steps=[]),
                            dict(base, fixtures=base["fixtures"] * 2)):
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


def live():
    clone = subprocess.run([str(ROOT / "tools/clone-apps"), "clean-architecture-swiftui"], cwd=ROOT)
    if clone.returncode:
        return clone.returncode
    done = subprocess.run([str(ROOT / "harness/oracle-request"), "--kind", "app-scenario",
                           "--app", "clean-architecture-swiftui", "--checkout-daemon", "--timeout", "21600"],
                          cwd=ROOT, capture_output=True, text=True, timeout=21660)
    if done.returncode:
        print(done.stdout + done.stderr)
        return done.returncode
    result = json.loads(done.stdout)
    test = unittest.TestCase()
    test.assertIs(result["ok"], True)
    test.assertEqual(result["schema"], 1)
    test.assertEqual([step["id"] for step in result["steps"]],
                     ["launch", "search", "country", "flag", "close", "back"])
    print("oracle app-scenario: six validated snapshots")
    return 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--live"]:
        sys.exit(live())
    unittest.main()
