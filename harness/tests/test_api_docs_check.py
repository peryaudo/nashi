# SPDX-License-Identifier: Apache-2.0
"""Branch fixtures for the changed-area judge in tools/check."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
import sys

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

CHECK = Path(__file__).resolve().parents[2] / "tools" / "api-docs-check"
AREA = "Example/Feature"
INDEX = "Example/TypeIndex"
URL = "https://developer.apple.com/documentation/example/widget"


def symbol(name, kind, area, **metadata):
    return {
        "name": name, "kind": kind, "area": area, "availability": {"iOS": "1.0"},
        "deprecated": False, "url": URL, "compileProbe": f"{area}/compile_widget",
        **metadata,
    }


class APIDocsCheckTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        for directory in ("api-docs", "conformance", "oracle"):
            (self.root / directory).mkdir()
        (self.root / "oracle/ORACLE_ENV.json").write_text(json.dumps({"runtime": {"version": "26.2"}}))
        self.docs = self.root / "api-docs/Example.json"
        self.owner = symbol("Widget", "struct", INDEX)
        self.member = symbol("Widget.value", "property", AREA)
        self.write_symbols(self.owner, self.member)
        self.targets()
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.com")
        self.commit("base")
        self.git("switch", "-q", "-c", "item/fixture")

    def git(self, *args):
        return subprocess.run(["git", *args], cwd=self.root, check=True, capture_output=True)

    def commit(self, message):
        self.git("add", "--", "api-docs", "conformance", "oracle")
        self.git("commit", "-qm", message)

    def targets(self, *areas):
        (self.root / "conformance/TARGET_AREAS.txt").write_text(
            "# target areas\n" + "".join(f"{area}\n" for area in areas), encoding="utf-8")

    def write_symbols(self, *entries):
        self.docs.write_text(json.dumps({"module": "Example", "symbols": entries}), encoding="utf-8")

    def judge(self, status, *diagnostics, inherited=(), later=(), mode="--check"):
        result = subprocess.run([CHECK, mode], cwd=self.root, capture_output=True,
                                text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, status, result.stderr)
        self.assertEqual(result.stderr.splitlines(), list(diagnostics))
        self.assertEqual(result.stdout.splitlines(),
                         [f"api-docs-check: main: {line}" for line in inherited]
                         + [f"api-docs-check: later than oracle: {line}" for line in later])

    def already_listed(self, *entries):
        self.git("switch", "-q", "main")
        self.targets(AREA)
        self.write_symbols(self.owner, self.member, *entries)
        self.commit("existing listing")
        self.git("switch", "-q", "-C", "item/fixture")

    def test_moved_coregraphics_inventory_is_checked_with_foundation_probes(self):
        self.targets("Foundation/CGFloat")
        foundation = self.root / "api-docs/Foundation.json"
        foundation.write_text(json.dumps({"module": "Foundation", "symbols": []}))
        graphics = self.root / "api-docs/CoreGraphics.json"
        entry = symbol("CGFloat", "struct", "CoreGraphics/CGFloat",
                       compileProbe="Foundation/CGFloat/compile_type_CGFloat")
        graphics.write_text(json.dumps({"module": "CoreGraphics", "symbols": [entry]}))
        self.judge(0)
        graphics.write_text(json.dumps({"module": "CoreGraphics", "symbols": [dict(entry, compileProbe=None)]}))
        self.judge(1, "api-docs-check: CoreGraphics/CGFloat: CGFloat has no compile probe")

    def test_new_listing_rejects_type_entry_left_in_index(self):
        self.targets(AREA)
        self.commit("list the feature")
        self.judge(1, f"api-docs-check: {AREA}: Widget type entry is still in {INDEX}")

    def test_new_listing_of_a_module_without_a_document_is_a_finding(self):
        self.targets("Absent/Feature", AREA)
        self.commit("list an undocumented module")
        self.judge(1, "api-docs-check: Absent/Feature: api-docs/Absent.json does not exist",
                   f"api-docs-check: {AREA}: Widget type entry is still in {INDEX}")

    def test_a_document_the_branch_removed_is_still_an_error(self):
        self.already_listed()
        self.docs.unlink()
        self.judge(2, "api-docs-check: api-docs/Example.json does not exist")

    def test_new_listing_accepts_moved_type_with_compile_probe(self):
        self.targets(AREA)
        self.write_symbols(symbol("Widget", "struct", AREA, membersTranscribed=True), self.member)
        self.commit("move type and list feature")
        self.judge(0)

    def test_unrelated_entry_change_leaves_existing_area_unjudged(self):
        self.already_listed()
        self.write_symbols(self.owner, self.member, symbol("Other", "struct", INDEX))
        self.commit("add an unlisted type")
        self.judge(0)
        self.git("switch", "-q", "main")
        self.judge(0)

    def test_moving_entry_reports_incomplete_older_type_as_mains(self):
        moved = symbol("Other", "struct", AREA)
        self.already_listed(moved)
        self.write_symbols(self.owner, self.member, dict(moved, area="Example/Destination"))
        self.judge(0, inherited=[f"{AREA}: Widget type entry is still in {INDEX}"])

    def test_missing_compile_probe_fails_beside_inherited_type_finding(self):
        self.already_listed()
        self.write_symbols(self.owner, self.member, symbol("Other", "function", AREA, compileProbe=None))
        self.judge(1, f"api-docs-check: {AREA}: Other has no compile probe",
                   inherited=[f"{AREA}: Widget type entry is still in {INDEX}"])

    def test_changed_type_in_listed_area_owns_its_existing_findings(self):
        self.owner = dict(self.owner, area=AREA, membersTranscribed=False)
        conformance = symbol("Widget:Equatable", "conformance", AREA, compileProbe=None)
        self.already_listed(conformance)
        self.write_symbols(dict(self.owner, compileProbe=f"{AREA}/compile_new"), self.member, conformance)
        self.judge(1, f"api-docs-check: {AREA}: Widget type entry has membersTranscribed false",
                   f"api-docs-check: {AREA}: Widget:Equatable has no compile probe")

    def test_changed_entry_can_leave_type_newly_incomplete(self):
        self.owner = dict(self.owner, area="Example/Unlisted", membersTranscribed=True)
        self.already_listed()
        self.write_symbols(dict(self.owner, membersTranscribed=False),
                           dict(self.member, compileProbe=f"{AREA}/compile_new"))
        self.judge(1, f"api-docs-check: {AREA}: Widget type entry has membersTranscribed false")

    def test_inheritance_uses_merge_base_after_main_advances(self):
        self.already_listed()
        self.git("switch", "-q", "main")
        self.write_symbols(dict(self.owner, area=AREA, membersTranscribed=True), self.member)
        self.commit("complete Widget on main")
        self.git("switch", "-q", "item/fixture")
        self.write_symbols(self.owner, dict(self.member, compileProbe=f"{AREA}/compile_new"))
        self.judge(0, inherited=[f"{AREA}: Widget type entry is still in {INDEX}"])

    def test_new_overload_does_not_inherit_missing_probe_from_another_entry(self):
        original = symbol("measure(_:)", "function", AREA, declaration="func measure(_: Int)", compileProbe=None)
        self.already_listed(original)
        overload = dict(original, declaration="func measure(_: Double)")
        self.write_symbols(self.owner, self.member, original, overload)
        self.judge(1, f"api-docs-check: {AREA}: measure(_:) [function] `func measure(_: Double)` has no compile probe",
                   inherited=[f"{AREA}: Widget type entry is still in {INDEX}",
                              f"{AREA}: measure(_:) [function] `func measure(_: Int)` has no compile probe"])

    def test_all_fails_on_findings_in_unchanged_listed_areas(self):
        self.already_listed(symbol("Other", "function", AREA, compileProbe=None),
                            symbol("Unlisted", "function", INDEX, compileProbe=None))
        self.judge(0)
        self.judge(1, f"api-docs-check: {AREA}: Other has no compile probe",
                   f"api-docs-check: {AREA}: Widget type entry is still in {INDEX}", mode="--all")

    def test_false_transcription_and_missing_compile_probe(self):
        self.targets(AREA)
        self.write_symbols(
            symbol("Widget", "struct", AREA, membersTranscribed=False),
            dict(self.member, compileProbe=None),
            symbol("Obsolete", "function", AREA, deprecated=True, compileProbe=None),
            symbol("OtherPlatform", "function", AREA, availability={"iOS": None}, compileProbe=None),
            symbol("CompilerRequirement", "method", AREA,
                   url="https://github.com/swiftlang/swift", compileProbe=None),
        )
        self.judge(1, f"api-docs-check: {AREA}: Widget type entry has membersTranscribed false",
                   f"api-docs-check: {AREA}: Widget.value has no compile probe")

    def test_pinned_ios_version_excludes_later_entries_but_requires_current_probe(self):
        self.targets(AREA)
        current = symbol("Current", "struct", AREA, availability={"iOS": "26.2.0"}, compileProbe=None)
        future = symbol("Later", "struct", AREA, availability={"iOS": "26.10"}, compileProbe=None)
        self.write_symbols(current, future)
        later = [f"{AREA}: Later [struct]: iOS 26.10 > 26.2"]
        for mode in ("--check", "--all"):
            self.judge(1, f"api-docs-check: {AREA}: Current has no compile probe", later=later, mode=mode)
        self.write_symbols(dict(current, compileProbe=f"{AREA}/compile_current"), future)
        for mode in ("--check", "--all"):
            self.judge(0, later=later, mode=mode)

    def test_reordering_entries_leaves_existing_area_unjudged(self):
        self.already_listed()
        self.write_symbols(self.member, self.owner)
        self.judge(0)

    def test_duplicate_entries_are_invalid(self):
        self.targets(AREA)
        self.write_symbols(self.owner, self.member, self.member)
        self.judge(2, "api-docs-check: api-docs/Example.json: symbols[2] (Widget.value)"
                   " is there twice with the same kind, declaration, and where clause")

    def test_malformed_transcription_flag_is_invalid(self):
        self.targets(AREA)
        for flag in (0, 0.0, "false", None):
            with self.subTest(flag=flag):
                self.write_symbols(symbol("Widget", "struct", AREA, membersTranscribed=flag), self.member)
                self.judge(2, "api-docs-check: api-docs/Example.json: Widget: "
                           "membersTranscribed must be true or false")

    def test_nonregular_inputs_are_invalid(self):
        self.targets(AREA)
        for kind in ("symlink", "directory", "fifo"):
            with self.subTest(kind=kind):
                self.docs.unlink()
                if kind == "symlink":
                    self.docs.symlink_to(".hidden.json")
                elif kind == "directory":
                    self.docs.mkdir()
                else:
                    os.mkfifo(self.docs)
                result = subprocess.run([CHECK, "--check"], cwd=self.root, capture_output=True,
                                        text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 2, result.stderr)
                self.assertTrue(result.stderr.startswith(
                    "api-docs-check: api-docs/Example.json cannot be read: "), result.stderr)
                if kind == "directory":
                    self.docs.rmdir()
                else:
                    self.docs.unlink()
                self.write_symbols(self.owner, self.member)

    def test_hidden_file_is_not_a_module_document(self):
        self.docs.with_name(".hidden.json").write_text("invalid JSON", encoding="utf-8")
        self.judge(0)

    def test_case_only_twin_is_invalid(self):
        self.already_listed()
        self.docs.with_name("example.json").touch()
        self.judge(2, "api-docs-check: api-docs/Example.json: example.json differs only"
                   " in letter case from Example.json, the name that is read")


if __name__ == "__main__":
    unittest.main()
