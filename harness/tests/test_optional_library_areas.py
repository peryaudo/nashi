# SPDX-License-Identifier: Apache-2.0
"""Optional area selection, recording and lint, with pkg-config in both states."""
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
sys.path.insert(0, str(ROOT / "conformance/ProbeKit/Linux"))
from hang_limit import HANG_LIMIT
import optional_libraries
import test_modules
import test_runner

AREA = "ImageIO/HEIC"
LIST = "conformance/OPTIONAL_LIBRARIES.txt"
PROBE = AREA + "/sample"
TRAP = AREA + "/trap"
UNLISTED = "ImageIO/Other/example"


class OptionalAreas(test_modules.CommandCase):
    def setUp(self):
        super().setUp()
        self.tree.write(LIST, AREA + " libheif\n")
        self.tree.write("conformance/TARGET_AREAS.txt", "# All fixtures run on the toolchain build.\n")
        self.tree.write("gateway", test_runner.GATEWAY.replace(
            "rows = open(table).read().splitlines()",
            'if not os.path.exists(table):\n    print(json.dumps({"build_ok": True, "diagnostics": []}))\n    sys.exit(0)\n'
            "rows = open(table).read().splitlines()"))
        for identifier in (PROBE, TRAP, UNLISTED):
            self.tree.probe(identifier)
            self.tree.golden(identifier)
        self.tree.probe(AREA + "/second_set", held=True)
        self.tree.golden(AREA + "/second_set", held=True)

    def built(self, present):
        pc = Path(self.tree.path("pkgconfig", "libheif.pc"))
        pc.parent.mkdir(exist_ok=True)
        if present:
            pc.write_text("Name: libheif\nDescription: stand-in\nVersion: 1\n")
        else:
            pc.unlink(missing_ok=True)
        with patch.dict(os.environ, {"PKG_CONFIG_LIBDIR": str(pc.parent), "PKG_CONFIG_PATH": ""}):
            actual = optional_libraries.available("libheif", HANG_LIMIT)
        self.assertIs(actual, present)
        self.tree.write(".build/nashi-target/frameworks/" + optional_libraries.RECORD,
                        json.dumps({"version": 1, "libraries": {"libheif": actual}}))

    def report(self, *args, status):
        code, output, errors = self.conform("--json", *args)
        self.assertEqual(code, status, output + errors)
        self.assertNotIn("second_set", output + errors)
        return json.loads(output)

    def test_both_builds_and_nightly_record(self):
        self.built(True)
        self.report("--holdout", "--record", status=0)
        status_file = Path(self.tree.path("conformance/STATUS.json"))
        previous = json.loads(status_file.read_text())["modules"]["ImageIO"]["areas"]["HEIC"]
        listed = Path(self.tree.path("conformance/PASSING.txt"))
        self.assertIn(PROBE, listed.read_text().splitlines())
        pending = AREA + "/unlisted"
        self.tree.probe(pending)
        self.tree.golden(pending)
        self.tree.probe(PROBE, "crash")
        self.tree.golden(PROBE)
        self.tree.probe(TRAP, "trap")
        self.tree.golden(TRAP)
        report = self.report("--holdout", "--no-write", status=1)
        self.assertEqual(report["optional_skips"], {})
        self.assertEqual({p["id"]: p["result"] for p in report["ratchet"]["probes"]},
                         {PROBE: "FAIL", TRAP: "TRAP"})
        self.assertIn(AREA, report["overfit"])

        self.built(False)
        before = len(self.tree.gateway_calls())
        report = self.report("--holdout", "--record", "--rebaseline", status=0)
        self.assertEqual(report["optional_skips"], {AREA: {"public": 3, "library": "libheif"}})
        self.assertNotIn(AREA, report["areas"])
        self.assertEqual(report["overfit"], [])
        self.assertEqual(report["ratchet"]["probes"], [])
        self.assertEqual(report["nightly"]["regressed"], [])
        self.assertEqual(next(p["result"] for p in report["probes"] if p["id"] == UNLISTED), "PASS")
        self.assertEqual(json.loads(status_file.read_text())["modules"]["ImageIO"]["areas"]["HEIC"], previous)
        self.assertIn(PROBE, listed.read_text().splitlines())
        self.assertNotIn(pending, listed.read_text().splitlines())
        self.assertTrue(all("ImageIO_HEIC" not in path for call in self.tree.gateway_calls()[before:] for path in call))
        with self.assertRaises(FileNotFoundError):
            self.tree.result(PROBE)
        replay = self.report("--root", self.tree.root, "--no-write", "--filter", AREA, status=0)
        self.assertEqual(replay["optional_skips"], report["optional_skips"])

    def test_a_deleted_listed_probe_violates_the_ratchet_without_its_library(self):
        self.built(True)
        self.report("--holdout", "--record", status=0)
        self.built(False)
        Path(self.tree.path("conformance/probes", PROBE + ".swift")).unlink()
        report = self.report("--ratchet", "--modules", "ImageIO", status=1)
        self.assertEqual(report["optional_skips"], {AREA: {"public": 1, "library": "libheif"}})
        self.assertEqual(report["ratchet"]["probes"], [
            {"id": PROBE, "result": "MISSING",
             "details": ["the probe is listed as passing but its source is gone"]},
        ])

    def test_check_smoke_omits_only_the_unavailable_area(self):
        self.built(True)
        self.report("--holdout", "--record", status=0)
        smoke = self.tree.write("smoke.txt", AREA + "\nImageIO/Other\n")
        self.tree.probe(PROBE, "trap")
        self.tree.golden(PROBE)
        code, output, errors = self.conform("--smoke", smoke, "--area", AREA)
        self.assertEqual(code, 1, output + errors)
        self.assertIn("RATCHET " + PROBE + " is listed in PASSING.txt and is now TRAP", output)
        self.built(False)
        code, output, errors = self.conform("--smoke", smoke, "--area", AREA)
        self.assertEqual(code, 0, output + errors)
        self.assertIn("LEFT OUT " + AREA + ": 2 public probes (libheif absent from the build)", output)
        self.assertIn("ImageIO/Other: 1 public and 0 holdout probes run", output)
        self.assertNotIn("OVERFIT " + AREA, output)

    def test_a_bad_build_record_cannot_excuse_a_probe(self):
        self.built(True)
        path = Path(self.tree.path(".build/nashi-target/frameworks", optional_libraries.RECORD))
        for document in (
            '{"version":1,"libraries":{"libheif":true,"libheif":false}}',
            '{"version":1,"libraries":{"libheif":0}}',
            '{"version":1,"libraries":{}}',
        ):
            with self.subTest(document=document):
                path.write_text(document)
                code, output, errors = self.conform("--filter", AREA, "--no-write")
                self.assertEqual(code, 3, output + errors)
                self.assertIn(optional_libraries.RECORD, errors)
        path.unlink()
        code, output, errors = self.conform("--filter", AREA, "--no-write")
        self.assertEqual(code, 3, output + errors)
        self.assertIn(optional_libraries.RECORD, errors)

    def test_an_optional_area_can_be_listed_before_it_has_probes(self):
        self.built(False)
        self.tree.write(LIST, AREA + " libheif\nImageIO/Future libheif\n")
        report = self.report("--filter", "ImageIO/Future", "--no-write", status=0)
        self.assertEqual(report["optional_skips"], {"ImageIO/Future": {"public": 0, "library": "libheif"}})

    def test_lint_refuses_bad_entries_and_removals(self):
        path = Path(self.tree.path(LIST))
        for content, diagnostic in (
            ("ImageIO/HEIC missing\n", "unknown optional library"),
            ("ImageIO/HEIC libheif\nimageio/heic libheif\n", "lists an area twice"),
            ("ImageIO libheif\n", "must name an area and a library"),
        ):
            with self.subTest(content=content):
                path.write_text(content)
                code, _, error = self.conform("--optional-libraries")
                self.assertEqual(code, 2)
                self.assertIn(diagnostic, error)
        path.write_text(AREA + " libheif\n")
        for args in (("init", "-q"), ("add", "--", LIST),
                     ("-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "list")):
            subprocess.run(["git", *args], cwd=self.tree.root, check=True, timeout=HANG_LIMIT)
        self.assertEqual(self.conform("--optional-libraries")[0], 0)
        path.write_text("ImageIO/Other libheif\n")
        code, _, error = self.conform("--optional-libraries")
        self.assertEqual(code, 1)
        self.assertIn("no longer lists " + AREA, error)

    def test_lint_requires_a_regular_file_at_the_exact_path(self):
        path = Path(self.tree.path(LIST))
        path.unlink()
        for kind in ("missing", "hidden", "case", "symlink", "fifo", "directory"):
            with self.subTest(kind=kind):
                other = None
                if kind in ("hidden", "case"):
                    other = path.with_name("." + path.name if kind == "hidden" else path.name.lower())
                    other.write_text(AREA + " libheif\n")
                elif kind == "symlink":
                    path.symlink_to(path.with_name("missing.txt"))
                elif kind == "fifo":
                    os.mkfifo(path)
                elif kind == "directory":
                    path.mkdir()
                try:
                    code, _, error = self.conform("--optional-libraries")
                    self.assertEqual(code, 2)
                    diagnostic = (f"{other.relative_to(self.tree.root)} differs only in case from {path.name}"
                                  if kind == "case" else LIST)
                    self.assertIn(diagnostic, error)
                finally:
                    if other is not None:
                        other.unlink()
                    if kind == "directory":
                        path.rmdir()
                    elif kind in ("fifo", "symlink"):
                        path.unlink()


if __name__ == "__main__":
    unittest.main()
