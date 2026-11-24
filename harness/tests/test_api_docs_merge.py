#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/api-docs-merge, the merge driver of api-docs/<Module>.json, and of the places that
register it, run by `make check` through test_merge_request.py.

DriverTest hands the real driver three files, as git does, one case of its docstring at a time.
RegisterTest runs `--register` in throwaway repositories. The other classes build a repository
with a root worktree on main and a shard worktree on shard-0 whose main holds the driver, the
repository's own .gitattributes, and an api-docs file, and run the real harness/merge-request,
harness/item, and harness/shards there: what cycle 13 could not do (replay two units that append to
the same file, revert one of them, merge main back into the shard) and what must stay refused (the
same entry changed differently).
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DRIVER = os.path.join(REPO, "tools", "api-docs-merge")
MERGE_REQUEST = os.path.join(REPO, "harness", "merge-request")
ITEM = os.path.join(REPO, "harness", "item")
SHARDS = os.path.join(REPO, "harness", "shards")
ATTRIBUTES = os.path.join(REPO, ".gitattributes")
DOC = "api-docs/Foundation.json"
KEY = "merge.nashi-api-docs.driver"


def entry(name, kind="method", declaration=None, **more):
    made = {"name": name, "kind": kind, "declaration": declaration or "func %s()" % name}
    made.update({"availability": {"iOS": "8.0", "macOS": "10.10"}, "deprecated": False, "area": "Foundation/X"})
    made.update(more)
    return made


def text(symbols, ascii_only=False, **top):
    """A document as the spec authors write it."""
    document = dict({"module": "Foundation"}, **top)
    document["symbols"] = symbols
    return json.dumps(document, indent=2, ensure_ascii=ascii_only) + "\n"


A, B, C, D = entry("a"), entry("b"), entry("c"), entry("d")


def registered(root):
    """The driver's definition for a root whose path holds nothing the shell or git would read: the
    driver at its four arguments, and every status but 0 and 1 answered with 129, which git takes
    for a failed merge and never for a conflict."""
    return '%s %%O %%A %%B %%P || { s=$?; [ "$s" -eq 1 ] || s=129; exit "$s"; }' % os.path.join(root, "tools", "api-docs-merge")


class DriverTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dir = os.path.realpath(self.tmp.name)

    def put(self, name, content):
        path = os.path.join(self.dir, name)
        with open(path, "wb") as f:
            f.write(content if isinstance(content, bytes) else content.encode("utf-8"))
        return path

    def drive(self, base, ours, theirs, shown="api-docs/Foundation.json"):
        """Runs the driver on the three contents; returns (exit status, what <ours> holds afterwards, stderr)."""
        paths = [self.put(name, content) for name, content in (("base", base), ("ours", ours), ("theirs", theirs))]
        proc = subprocess.run([DRIVER] + paths + ([shown] if shown else []), cwd=self.dir, capture_output=True, text=True, timeout=60)
        self.assertEqual(proc.stdout, "")
        with open(paths[1], "rb") as f:
            after = f.read()
        for name, content in (("base", base), ("theirs", theirs)):
            with open(os.path.join(self.dir, name), "rb") as f:
                self.assertEqual(f.read(), content if isinstance(content, bytes) else content.encode("utf-8"), name + " was written to")
        self.assertEqual([n for n in os.listdir(self.dir) if n not in ("base", "ours", "theirs")], [], "the driver left a file behind")
        return proc.returncode, after.decode("utf-8", "surrogateescape"), proc.stderr

    def assertMerges(self, base, ours, theirs, expected):
        status, after, stderr = self.drive(text(base), text(ours), text(theirs))
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text(expected))

    def assertConflict(self, base, ours, theirs, *named):
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual(status, 1, stderr)
        self.assertEqual(after, ours, "a conflict must leave <ours> as it was")
        lines = stderr.splitlines()
        self.assertEqual(len(lines), len(named), stderr)
        for line, part in zip(lines, named):
            self.assertTrue(line.startswith("api-docs-merge: api-docs/Foundation.json: conflict: "), line)
            self.assertIn(part, line)

    def assertMalformed(self, base, ours, theirs, role, part):
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual(status, 2, stderr)
        self.assertEqual(after.encode("utf-8", "surrogateescape"), ours if isinstance(ours, bytes) else ours.encode("utf-8"),
                         "a refused input must leave <ours> as it was")
        lines = stderr.splitlines()
        self.assertEqual(len(lines), 1, stderr)
        self.assertTrue(lines[0].startswith("api-docs-merge: api-docs/Foundation.json (%s, %s): " % (role, os.path.join(self.dir, role))), stderr)
        self.assertIn(part, lines[0])

    # Entries one side added

    def test_entries_only_ours_added_are_kept(self):
        self.assertMerges([A], [A, B, C], [A], [A, B, C])

    def test_entries_only_theirs_added_are_kept(self):
        self.assertMerges([A], [A], [A, B, C], [A, B, C])

    def test_both_sides_appending_keeps_ours_in_its_order_then_theirs_in_theirs(self):
        self.assertMerges([A], [A, C, B], [A, entry("z"), D], [A, C, B, entry("z"), D])

    def test_an_entry_theirs_added_in_the_middle_goes_after_ours(self):
        self.assertMerges([A, B], [A, B, C], [A, D, B], [A, B, C, D])

    def test_unrelated_additions_change_no_other_line(self):
        ours, theirs = text([A, B, C]), text([A, B, D])
        status, after, stderr = self.drive(text([A, B]), ours, theirs)
        self.assertEqual((status, stderr), (0, ""))
        kept = ours.splitlines(True)
        merged = after.splitlines(True)
        # Every line of ours is there in order; what was put in is exactly the lines of the new entry.
        added = text([D]).splitlines(True)[3:-2]
        self.assertEqual(merged[:len(kept) - 3], kept[:-3])
        self.assertEqual(merged[len(kept) - 3:], ["    },\n"] + added + kept[-2:])

    # Removal

    def test_an_entry_theirs_removed_and_ours_left_unchanged_is_removed(self):
        self.assertMerges([A, B, C], [A, B, C, D], [A, C], [A, C, D])

    def test_an_entry_ours_removed_and_theirs_left_unchanged_stays_removed(self):
        self.assertMerges([A, B, C], [A, C], [A, B, C, D], [A, C, D])

    def test_an_entry_both_sides_removed_is_removed(self):
        self.assertMerges([A, B, C], [A, C], [B, C], [C])

    # The same thing done on both sides

    def test_an_entry_both_sides_added_identically_is_kept_once(self):
        self.assertMerges([A], [A, B, C], [A, D, B], [A, B, C, D])

    def test_an_entry_both_sides_changed_identically_is_kept_once(self):
        changed = entry("b", deprecated=True)
        self.assertMerges([A, B], [A, changed, C], [A, changed], [A, changed, C])

    # A change on one side

    def test_an_entry_only_theirs_changed_takes_theirs_at_ours_place(self):
        changed = entry("b", deprecated=True)
        self.assertMerges([A, B, C], [A, B, C, D], [A, changed, C], [A, changed, C, D])

    def test_an_entry_only_ours_changed_keeps_ours(self):
        changed = entry("b", deprecated=True)
        self.assertMerges([A, B, C], [A, changed, C], [A, B, C, D], [A, changed, C, D])

    def test_ours_reordering_is_kept(self):
        self.assertMerges([A, B, C], [C, A, B], [A, B, C, D], [C, A, B, D])

    def test_a_corrected_declaration_is_a_removal_and_an_addition(self):
        fixed = entry("b", declaration="func b() throws")
        self.assertMerges([A, B], [A, B, C], [A, fixed], [A, C, fixed])

    # Identity

    def test_kind_and_declaration_tell_entries_of_one_name_apart(self):
        overload = entry("a", declaration="func a(_: Int)")
        other_kind = entry("a", kind="property")
        self.assertMerges([A], [A, overload], [A, other_kind], [A, overload, other_kind])

    def test_the_where_clause_tells_two_overloads_apart(self):
        unit = entry("M.+(_:_:)", kind="operator", declaration="static func + (l: M<U>, r: M<U>) -> M<U>", where="U : Unit")
        dimension = dict(unit, where="U : Dimension")
        changed = dict(dimension, deprecated=True)
        self.assertMerges([unit, dimension], [unit, dimension, B], [unit, changed], [unit, changed, B])

    def test_two_entries_of_one_identity_are_refused_on_every_side(self):
        twice = text([A, B, entry("b", deprecated=True)])
        good = text([A, B])
        named = 'two entries of `symbols` have the identity {"name": "b", "kind": "method", "declaration": "func b()"}'
        self.assertMalformed(twice, good, good, "base", named)
        self.assertMalformed(good, twice, good, "ours", named)
        self.assertMalformed(good, good, twice, "theirs", named)

    def test_two_entries_with_the_same_where_clause_are_one_identity(self):
        twice = text([entry("b", where="U : Unit"), entry("b", where="U : Unit", deprecated=True)])
        self.assertMalformed(text([A]), text([A]), twice, "theirs", '"where": "U : Unit"')

    # Real conflicts

    def test_the_same_entry_changed_differently_is_a_conflict(self):
        self.assertConflict(text([A, B]), text([A, entry("b", deprecated=True)]), text([A, entry("b", area="Foundation/Y")]),
                            'the entry {"name": "b", "kind": "method", "declaration": "func b()"} is changed in ours and changed in theirs, differently')

    def test_an_entry_changed_in_ours_and_removed_in_theirs_is_a_conflict(self):
        self.assertConflict(text([A, B]), text([A, entry("b", deprecated=True)]), text([A]), "is changed in ours and removed in theirs")

    def test_an_entry_removed_in_ours_and_changed_in_theirs_is_a_conflict(self):
        self.assertConflict(text([A, B]), text([A]), text([A, entry("b", deprecated=True)]), "is removed in ours and changed in theirs")

    def test_an_entry_both_sides_added_differently_is_a_conflict(self):
        self.assertConflict(text([A]), text([A, B]), text([A, entry("b", deprecated=True)]), "is added in ours and added in theirs, differently")

    def test_every_conflict_is_named(self):
        self.assertConflict(text([A, B, C]), text([A, entry("b", deprecated=True), entry("c", deprecated=True)]), text([A]),
                            '"name": "b"', '"name": "c"')

    def test_a_conflict_is_not_hidden_by_changes_that_merge(self):
        self.assertConflict(text([A, B]), text([A, entry("b", deprecated=True), C]), text([A, D]), '"name": "b"')

    def test_values_of_different_types_are_different(self):
        self.assertConflict(text([A]), text([A, entry("b", deprecated=1)]), text([A, entry("b", deprecated=True)]), '"name": "b"')
        self.assertConflict(text([A]), text([A, entry("b", since=1)]), text([A, entry("b", since=1.0)]), '"name": "b"')

    def test_the_same_keys_in_another_order_are_a_different_entry(self):
        turned = {key: B[key] for key in reversed(list(B))}
        self.assertEqual(turned, B)
        self.assertConflict(text([A]), text([A, B]), text([A, turned]), '"name": "b"')

    def test_a_differing_top_level_key_is_a_conflict(self):
        base = text([A])
        self.assertConflict(base, text([A, B]), text([A, C], module="Other"), 'the top-level key "module" differs between ours and theirs')
        self.assertConflict(base, text([A, B], version=2), text([A, C]), 'the top-level key "version" differs')
        self.assertConflict(base, text([A, B]), text([A, C], version=2), 'the top-level key "version" differs')
        # Even when only one side changed it: the driver merges entries and nothing else.
        self.assertConflict(text([A], version=1), text([A], version=1), text([A], version=2), 'the top-level key "version" differs')

    def test_top_level_keys_in_another_order_are_a_conflict(self):
        ours = json.dumps({"module": "Foundation", "version": 1, "symbols": [A]}, indent=2) + "\n"
        theirs = json.dumps({"version": 1, "module": "Foundation", "symbols": [A]}, indent=2) + "\n"
        self.assertConflict(ours, ours, theirs, "the top-level keys are in a different order")

    def test_symbols_standing_elsewhere_in_theirs_is_no_conflict_and_ours_place_is_kept(self):
        ours = json.dumps({"module": "Foundation", "symbols": [A, B]}, indent=2) + "\n"
        theirs = json.dumps({"symbols": [A, C], "module": "Foundation"}, indent=2) + "\n"
        status, after, stderr = self.drive(text([A]), ours, theirs)
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text([A, B, C]))

    def test_other_top_level_keys_are_kept_where_they_stand(self):
        ours = json.dumps({"symbols": [A, B], "module": "Foundation", "note": {"k": [1, 2]}}, indent=2) + "\n"
        theirs = json.dumps({"symbols": [A, C], "module": "Foundation", "note": {"k": [1, 2]}}, indent=2) + "\n"
        base = json.dumps({"symbols": [A], "module": "Foundation", "note": {"k": [1, 2]}}, indent=2) + "\n"
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, json.dumps({"symbols": [A, B, C], "module": "Foundation", "note": {"k": [1, 2]}}, indent=2) + "\n")

    def test_theirs_moving_entries_is_a_conflict(self):
        self.assertConflict(text([A, B, C]), text([A, B, C, D]), text([C, A, B]), "theirs moved entries the base holds")

    def test_both_sides_moving_entries_alike_is_no_conflict(self):
        self.assertMerges([A, B, C], [C, A, B, D], [C, A, B], [C, A, B, D])

    # The form of the result

    def test_the_result_is_in_the_form_the_spec_authors_write(self):
        status, after, _ = self.drive(text([A]), text([A, B]), text([A, C]))
        self.assertEqual(status, 0)
        self.assertEqual(after, json.dumps({"module": "Foundation", "symbols": [A, B, C]}, indent=2) + "\n")
        self.assertTrue(after.startswith('{\n  "module": "Foundation",\n  "symbols": [\n    {\n      "name": "a",\n      "kind": "method",\n'))
        self.assertTrue(after.endswith('      "area": "Foundation/X"\n    }\n  ]\n}\n'))

    def test_the_key_order_of_each_entry_is_kept(self):
        odd = {"declaration": "func o()", "url": "u", "kind": "method", "zeta": 1, "name": "o", "alpha": {"z": 1, "a": 2}}
        status, after, _ = self.drive(text([A]), text([A, B]), text([A, odd]))
        self.assertEqual(status, 0)
        self.assertEqual(after, text([A, B, odd]))
        self.assertLess(after.index('"zeta"'), after.index('"alpha"'))

    def test_non_ascii_written_as_it_is_stays_as_it_is(self):
        mine, yours = entry("b", note="café \U0001f600"), entry("c", note="日本")
        status, after, stderr = self.drive(text([A]), text([A, mine]), text([A, yours]))
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text([A, mine, yours]))
        self.assertIn("café", after)
        self.assertIn("日本", after)

    def test_non_ascii_written_as_escapes_stays_escaped(self):
        mine, yours = entry("b", note="café \U0001f600"), entry("c", note="日本")
        status, after, stderr = self.drive(text([A], True), text([A, mine], True), text([A, yours], True))
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text([A, mine, yours], True))
        self.assertIn("caf\\u00e9 \\ud83d\\ude00", after)
        self.assertIn("\\u65e5\\u672c", after)

    def test_ours_without_non_ascii_takes_theirs_way_of_writing_it(self):
        yours = entry("c", note="日本")
        for ascii_only in (False, True):
            with self.subTest(ascii_only=ascii_only):
                status, after, stderr = self.drive(text([A]), text([A, B]), text([A, yours], ascii_only))
                self.assertEqual((status, stderr), (0, ""))
                self.assertEqual(after, text([A, B, yours], ascii_only))

    def test_ours_way_of_writing_non_ascii_decides_when_the_sides_differ(self):
        mine, yours = entry("b", note="café"), entry("c", note="日本")
        status, after, _ = self.drive(text([A]), text([A, mine], True), text([A, yours], False))
        self.assertEqual(status, 0)
        self.assertEqual(after, text([A, mine, yours], True))

    def test_a_file_that_writes_non_ascii_both_ways_is_refused(self):
        mixed = text([A, entry("b", note="café")]).replace('"func a()"', '"func a()"').replace('"a"', '"\\u00e5"', 1)
        self.assertIn("\\u00e5", mixed)
        self.assertIn("café", mixed)
        self.assertMalformed(text([A]), mixed, text([A]), "ours", "not in the form the spec authors write")

    def test_a_side_in_another_layout_is_refused_and_not_reformatted(self):
        good = text([A, B])
        document = {"module": "Foundation", "symbols": [A, C]}
        for name, other in (("4 spaces", json.dumps(document, indent=4) + "\n"), ("one line", json.dumps(document) + "\n"),
                            ("no final newline", json.dumps(document, indent=2)), ("two final newlines", json.dumps(document, indent=2) + "\n\n"),
                            ("CRLF", (json.dumps(document, indent=2) + "\n").replace("\n", "\r\n")),
                            ("a float written long", text([A, entry("c", since=1.5)]).replace("1.5", "1.50")),
                            ("a byte order mark", b"\xef\xbb\xbf" + (json.dumps(document, indent=2) + "\n").encode())):
            with self.subTest(name):
                part = "not JSON" if name == "a byte order mark" else "not in the form the spec authors write"
                self.assertMalformed(text([A]), other, good, "ours", part)
                self.assertMalformed(text([A]), good, other, "theirs", part)

    def test_a_base_in_another_layout_is_read_all_the_same(self):
        base = json.dumps({"module": "Foundation", "symbols": [A, B]}, indent=4)
        status, after, stderr = self.drive(base, text([A, B, C]), text([A, D]))
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text([A, C, D]))

    def test_the_mode_of_ours_is_kept(self):
        paths = [self.put(name, content) for name, content in (("base", text([A])), ("ours", text([A, B])), ("theirs", text([A, C])))]
        os.chmod(paths[1], 0o640)
        self.assertEqual(subprocess.run([DRIVER] + paths, capture_output=True, timeout=60).returncode, 0)
        self.assertEqual(os.stat(paths[1]).st_mode & 0o777, 0o640)

    # No common ancestor

    def test_an_empty_base_means_both_sides_added_the_file(self):
        status, after, stderr = self.drive("", text([A, B]), text([C, A]))
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, text([A, B, C]))
        self.assertConflict("", text([A, B]), text([entry("b", deprecated=True)]), "is added in ours and added in theirs, differently")

    def test_an_empty_ours_or_theirs_is_refused(self):
        self.assertMalformed(text([A]), "", text([A]), "ours", "not JSON")
        self.assertMalformed(text([A]), text([A]), "", "theirs", "not JSON")
        self.assertMalformed("\n", text([A]), text([A]), "base", "not JSON")

    # Inputs that are not such a document

    def test_input_that_is_not_the_documented_shape_is_refused_on_every_side(self):
        good = text([A, B])
        nested = "[" * 100000 + "]" * 100000
        cases = [
            ("not JSON", "{\n  \"module\": \n", "not JSON"),
            ("truncated", good[:-20], "not JSON"),
            ("conflict markers", good.replace("    {\n", "<<<<<<< ours\n    {\n", 1), "not JSON"),
            ("not UTF-8", b'{\n  "module": "\xff",\n  "symbols": []\n}\n', "not UTF-8"),
            ("an array", json.dumps([A], indent=2) + "\n", "the document is not an object"),
            ("a string", '"symbols"\n', "the document is not an object"),
            ("no symbols", json.dumps({"module": "Foundation"}, indent=2) + "\n", "the document has no array `symbols`"),
            ("symbols an object", json.dumps({"module": "Foundation", "symbols": {"a": A}}, indent=2) + "\n", "the document has no array `symbols`"),
            ("symbols null", json.dumps({"module": "Foundation", "symbols": None}, indent=2) + "\n", "the document has no array `symbols`"),
            ("an entry that is a string", text([A, "b"]), "entry 1 of `symbols` is not an object"),
            ("an entry that is an array", text([[A]]), "entry 0 of `symbols` is not an object"),
            ("no name", text([A, {"kind": "method", "declaration": "func b()"}]), "entry 1 of `symbols` has no string `name`"),
            ("no kind", text([{"name": "b", "declaration": "func b()"}]), "entry 0 of `symbols` has no string `kind`"),
            ("no declaration", text([{"name": "b", "kind": "method"}]), "entry 0 of `symbols` has no string `declaration`"),
            ("a name that is a number", text([dict(B, name=1)]), "entry 0 of `symbols` has no string `name`"),
            ("a declaration that is null", text([dict(B, declaration=None)]), "entry 0 of `symbols` has no string `declaration`"),
            ("a where that is a list", text([entry("b", where=["U : Unit"])]), "entry 0 of `symbols` has a `where` that is not a string"),
            ("a key twice in an entry", text([A, B]).replace('"deprecated": false', '"area": "Foundation/Y"', 1), 'the key "area" appears twice in one object'),
            ("symbols twice", '{\n  "symbols": [],\n  "symbols": []\n}\n', 'the key "symbols" appears twice in one object'),
            ("NaN", text([entry("b", since=1.5)]).replace("1.5", "NaN"), "NaN is not a JSON number"),
            ("Infinity", text([entry("b", since=1.5)]).replace("1.5", "-Infinity"), "-Infinity is not a JSON number"),
            ("a number out of range", text([entry("b", since=1.5)]).replace("1.5", "1e999"), "the number 1e999 is out of range"),
            ("nested too deeply", nested, "not JSON"),
        ]
        for name, bad, part in cases:
            for role in ("base", "ours", "theirs"):
                with self.subTest(name, role=role):
                    contents = {"base": text([A]), "ours": good, "theirs": good}
                    contents[role] = bad
                    self.assertMalformed(contents["base"], contents["ours"], contents["theirs"], role, part)

    def test_a_lone_surrogate_cannot_be_written_and_is_refused(self):
        bad = text([entry("b", note="x")]).replace('"x"', '"\\ud800"')
        self.assertMalformed(text([A]), text([A]), bad, "theirs", "cannot be written again")

    def run_on(self, paths):
        return subprocess.run([DRIVER] + paths, cwd=self.dir, capture_output=True, text=True, timeout=60)

    def test_what_is_not_a_regular_file_is_refused_without_being_opened(self):
        good = text([A, B])
        for kind in ("directory", "fifo", "symlink", "dangling symlink"):
            for index, role in enumerate(("base", "ours", "theirs")):
                with self.subTest(kind, role=role):
                    paths = [self.put(name + "-" + kind + role, good) for name in ("base", "ours", "theirs")]
                    target = paths[index] + ".target"
                    os.rename(paths[index], target)
                    if kind == "directory":
                        os.mkdir(paths[index])
                    elif kind == "fifo":
                        os.mkfifo(paths[index])
                    elif kind == "symlink":
                        os.symlink(target, paths[index])
                    else:
                        os.symlink(target + ".none", paths[index])
                    proc = self.run_on(paths)
                    self.assertEqual(proc.returncode, 2, proc.stderr)
                    self.assertEqual(proc.stderr, "api-docs-merge: %s (%s): not a regular file\n" % (paths[index], role))
                    if role != "ours":
                        with open(paths[1]) as f:
                            self.assertEqual(f.read(), good)

    def test_a_missing_or_unreadable_file_is_a_failure_of_the_driver(self):
        good = text([A, B])
        for index, role in enumerate(("base", "ours", "theirs")):
            with self.subTest(role=role):
                paths = [self.put(name + "-missing" + role, good) for name in ("base", "ours", "theirs")]
                os.unlink(paths[index])
                proc = self.run_on(paths)
                self.assertEqual(proc.returncode, 3, proc.stderr)
                self.assertEqual(proc.stderr, "api-docs-merge: %s (%s): cannot be read: No such file or directory\n" % (paths[index], role))

    @unittest.skipIf(os.geteuid() == 0, "root writes into a read-only directory")
    def test_a_result_that_cannot_be_written_is_a_failure_of_the_driver(self):
        locked = os.path.join(self.dir, "locked")
        os.mkdir(locked)
        ours = os.path.join(locked, "ours")
        with open(ours, "w") as f:
            f.write(text([A, B]))
        os.chmod(locked, 0o555)
        self.addCleanup(os.chmod, locked, 0o755)
        proc = self.run_on([self.put("base", text([A])), ours, self.put("theirs", text([A, C]))])
        self.assertEqual(proc.returncode, 3, proc.stderr)
        self.assertIn("the result cannot be written: Permission denied", proc.stderr)
        with open(ours) as f:
            self.assertEqual(f.read(), text([A, B]))

    def test_usage_errors_exit_2_and_write_nothing(self):
        paths = [self.put(name, text([A])) for name in ("base", "ours", "theirs")]
        for argv in ([], paths[:2], paths + ["p", "extra"], ["--help"], ["--register", "x"]):
            with self.subTest(argv=argv):
                proc = self.run_on(argv)
                self.assertEqual(proc.returncode, 2, proc.stderr)
                self.assertTrue(proc.stderr.startswith("usage: tools/api-docs-merge "), proc.stderr)

    def test_without_the_path_the_diagnostics_name_the_files_given(self):
        status, _, stderr = self.drive(text([A]), text([A, B]), text([A, entry("b", deprecated=True)]), shown=None)
        self.assertEqual(status, 1)
        self.assertTrue(stderr.startswith("api-docs-merge: %s: conflict: " % os.path.join(self.dir, "ours")), stderr)

    # The files of this repository

    def test_every_api_docs_file_of_the_repository_is_a_document_the_driver_merges(self):
        directory = os.path.join(REPO, "api-docs")
        names = sorted(n for n in os.listdir(directory) if n.endswith(".json"))
        self.assertTrue(names, "the repository has no api-docs/*.json")
        for name in names:
            with self.subTest(name):
                with open(os.path.join(directory, name), "rb") as f:
                    raw = f.read()
                document = json.loads(raw)
                added = entry("nashiTestOnlyEntry")
                grown = (json.dumps(dict(document, symbols=document["symbols"] + [added]), indent=2, ensure_ascii=False) + "\n").encode()
                paths = [self.put("base", raw), self.put("ours", raw), self.put("theirs", grown)]
                proc = self.run_on(paths + ["api-docs/" + name])
                self.assertEqual((proc.returncode, proc.stderr), (0, ""))
                with open(paths[1], "rb") as f:
                    merged = f.read()
                self.assertEqual(merged, grown)
                self.assertEqual(merged[:len(raw) - len(b"\n    }\n  ]\n}\n")], raw[:-len(b"\n    }\n  ]\n}\n")])

    def test_the_repository_names_the_driver_for_api_docs_files_only(self):
        proc = subprocess.run(["git", "-C", REPO, "check-attr", "-z", "merge", "--", "api-docs/Foundation.json", "api-docs/UIKit.json",
                               "api-docs/sub/x.json", "docs/x.json", "api-docs/x.txt"], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        fields = proc.stdout.split("\0")
        self.assertEqual(dict(zip(fields[0::3], fields[2::3])), {
            "api-docs/Foundation.json": "nashi-api-docs", "api-docs/UIKit.json": "nashi-api-docs",
            "api-docs/sub/x.json": "unspecified", "docs/x.json": "unspecified", "api-docs/x.txt": "unspecified"})


class Fixture(unittest.TestCase):
    """A repository whose main holds the driver, the repository's .gitattributes, and an api-docs file,
    with a shard worktree. Nothing registers the driver: that is left to the script under test."""

    ROOT_NAME = "repo"
    WITH_ATTRIBUTES = True

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, self.ROOT_NAME)
        self.shard = os.path.join(self.root, ".worktrees", "shard-0")
        self.mq = os.path.join(self.root, ".worktrees", "merge-queue")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.makedirs(os.path.join(self.root, "harness"))
        os.makedirs(os.path.join(self.root, "tools"))
        self.git(self.root, "init", "-q", "-b", "main")
        self.write(self.root, "Makefile", "check:\n\t@true\n")
        self.write(self.root, ".gitignore", ".worktrees/\nharness/state/\n")
        self.write(self.root, "harness/critical-paths.txt", "# globs\ncrit/**\n")
        self.write(self.root, "harness/push-main", "#!/bin/sh\nexit 0\n")
        os.chmod(os.path.join(self.root, "harness/push-main"), 0o755)
        shutil.copy(DRIVER, os.path.join(self.root, "tools", "api-docs-merge"))
        self.write(self.root, "other.txt", "base\n")
        self.write(self.root, DOC, text([A, B]))
        tracked = ["Makefile", ".gitignore", "harness", "tools", "other.txt", "api-docs"]
        if self.WITH_ATTRIBUTES:
            shutil.copy(ATTRIBUTES, os.path.join(self.root, ".gitattributes"))
            tracked.append(".gitattributes")
        self.git(self.root, "add", "--", *tracked)
        self.git(self.root, "commit", "-q", "-m", "base")
        self.git(self.root, "worktree", "add", "-q", "-b", "shard-0", self.shard, "main")
        self.clock = 1700000000

    def git(self, cwd, *args):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc.stdout

    def write(self, top, name, content):
        path = os.path.join(top, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)

    def read(self, top, name=DOC):
        with open(os.path.join(top, name), encoding="utf-8") as f:
            return f.read()

    def commit(self, unit, files, top=None):
        """Commits files ({name: text}) under the unit's trailer, in the shard unless told otherwise; returns the commit's name."""
        top = top or self.shard
        self.clock += 60
        for name, content in files.items():
            self.write(top, name, content)
            self.git(top, "add", "--", name)
        date = "%d +0000" % self.clock
        proc = subprocess.run(["git", "-C", top, "commit", "-q", "-F", "-", "--"] + list(files),
                              input="[M1][x] Change %d\n\nBody.\n\nItem: %s\n" % (self.clock, unit),
                              env=dict(self.env, GIT_AUTHOR_DATE=date, GIT_COMMITTER_DATE=date), capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        return self.git(top, "rev-parse", "HEAD").strip()

    def append(self, unit, *entries):
        """Commits in the shard, as the unit, the api-docs file with the entries put at its end."""
        symbols = json.loads(self.read(self.shard))["symbols"]
        return self.commit(unit, {DOC: text(symbols + list(entries))})

    def request(self, unit):
        proc = subprocess.run([sys.executable, MERGE_REQUEST, "--item", unit, "--reviewers", "1", "--json"],
                              cwd=self.shard, env=self.env, capture_output=True, text=True, timeout=300)
        self.assertIn(proc.returncode, (0, 1), proc.stdout + proc.stderr)
        result = json.loads(proc.stdout)
        self.assertEqual(proc.returncode, 0 if result["merged"] else 1)
        return result

    def revert(self, unit):
        return subprocess.run([ITEM, "revert", unit], cwd=self.shard, env=self.env, capture_output=True, text=True, timeout=300)

    def on_main(self):
        return self.git(self.root, "show", "main:" + DOC)

    def names(self, document):
        return [e["name"] for e in json.loads(document)["symbols"]]

    def config(self, top):
        proc = subprocess.run(["git", "-C", top, "config", "--get-all", KEY], env=self.env, capture_output=True, text=True)
        return proc.stdout.splitlines()

    def assertClean(self, top):
        self.assertEqual(self.git(top, "status", "--porcelain", "--untracked-files=no"), "")
        self.assertEqual(self.git(top, "ls-files", "--unmerged"), "")

    def assertMerged(self, result):
        self.assertEqual((result["merged"], result["status"], result["shard_synced"]), (True, "merged", True), result)
        self.assertEqual(self.git(self.root, "rev-parse", "main").strip(), result["main"])
        self.assertEqual(self.git(self.shard, "rev-list", "--count", "HEAD..main").strip(), "0", "main was not merged back into the shard")
        for top in (self.root, self.shard, self.mq):
            self.assertClean(top)


class RegisterTest(Fixture):
    def register(self, cwd, tool=DRIVER):
        return subprocess.run([tool, "--register"], cwd=cwd, env=self.env, capture_output=True, text=True, timeout=60)

    def expected(self):
        return registered(self.root)

    def test_register_names_the_root_worktree_s_driver_from_every_worktree(self):
        self.git(self.root, "worktree", "add", "-q", "--detach", self.mq, "main")
        os.makedirs(os.path.join(self.shard, "deep", "er"))
        for cwd in (self.shard, self.root, self.mq, os.path.join(self.shard, "deep", "er"), os.path.join(self.root, "tools")):
            with self.subTest(cwd=cwd):
                self.git(self.root, "config", "--unset-all", KEY) if self.config(self.root) else None
                proc = self.register(cwd)
                self.assertEqual((proc.returncode, proc.stdout, proc.stderr), (0, "", ""))
                for top in (self.root, self.shard, self.mq):
                    self.assertEqual(self.config(top), [self.expected()])
        # The one definition is in the configuration every worktree shares.
        self.assertEqual(self.git(self.root, "config", "--local", "--get", KEY).strip(), self.expected())

    def test_register_again_changes_nothing(self):
        self.assertEqual(self.register(self.shard).returncode, 0)
        path = os.path.join(self.root, ".git", "config")
        with open(path) as f:
            before = f.read()
        self.assertIn("api-docs-merge %O %A %B %P", before)
        os.chmod(path, 0o444)
        os.chmod(os.path.dirname(path), 0o555)
        self.addCleanup(os.chmod, os.path.dirname(path), 0o755)
        # Nothing is written when the definition is the wanted one: it works on a configuration that cannot be written.
        for cwd in (self.shard, self.root):
            proc = self.register(cwd)
            self.assertEqual((proc.returncode, proc.stderr), (0, ""))
        with open(path) as f:
            self.assertEqual(f.read(), before)

    def test_register_replaces_another_definition_and_several(self):
        self.git(self.root, "config", KEY, "false")
        self.assertEqual(self.register(self.shard).returncode, 0)
        self.assertEqual(self.config(self.shard), [self.expected()])
        self.git(self.root, "config", "--add", KEY, "true")
        self.git(self.root, "config", "--add", KEY, self.expected())
        self.assertEqual(len(self.config(self.shard)), 3)
        self.assertEqual(self.register(self.shard).returncode, 0)
        self.assertEqual(self.config(self.shard), [self.expected()])

    def test_the_registered_command_passes_on_merged_and_conflict_and_answers_every_failure_with_129(self):
        self.assertEqual(self.register(self.shard).returncode, 0)
        command = self.config(self.root)[0]
        work = os.path.join(os.path.dirname(self.root), "work")
        os.makedirs(work)
        tool = os.path.join(self.root, "tools", "api-docs-merge")

        def run(base, ours, theirs):
            for name, content in (("O", base), ("A", ours), ("B", theirs)):
                if content is None:
                    if os.path.exists(os.path.join(work, name)):
                        os.unlink(os.path.join(work, name))
                else:
                    self.write(work, name, content)
            line = command.replace("%O", "O").replace("%A", "A").replace("%B", "B").replace("%P", "api-docs/X.json")
            return subprocess.run(["sh", "-c", line], cwd=work, env=self.env, capture_output=True, text=True, timeout=60)

        changed = entry("b", deprecated=True)
        cases = [
            ("merged", (text([A]), text([A, B]), text([A, C])), 0, ""),
            ("conflict", (text([A, B]), text([A, changed]), text([A, entry("b", area="Foundation/Y")])), 1, "conflict: the entry"),
            ("malformed, the driver's 2", (text([A]), text([A, B]), "{"), 129, "not JSON"),
            ("unreadable, the driver's 3", (text([A]), text([A, B]), None), 129, "cannot be read"),
        ]
        for name, files, status, said in cases:
            with self.subTest(case=name):
                proc = run(*files)
                self.assertEqual(proc.returncode, status, proc.stderr)
                self.assertIn(said, proc.stderr)
                self.assertEqual(self.read(work, "A"), text([A, B, C]) if status == 0 else files[1])
        with self.subTest(case="the driver cannot be run, the shell's 126"):
            os.chmod(tool, 0o644)
            self.assertEqual(run(text([A]), text([A, B]), text([A, C])).returncode, 129)
            self.assertEqual(self.read(work, "A"), text([A, B]))
        with self.subTest(case="the driver is missing, the shell's 127"):
            os.unlink(tool)
            self.assertEqual(run(text([A]), text([A, B]), text([A, C])).returncode, 129)
            self.assertEqual(self.read(work, "A"), text([A, B]))

    @unittest.skipIf(os.geteuid() == 0, "root writes a read-only configuration")
    def test_a_definition_that_cannot_be_set_is_a_failure(self):
        os.chmod(os.path.join(self.root, ".git"), 0o555)
        self.addCleanup(os.chmod, os.path.join(self.root, ".git"), 0o755)
        proc = self.register(self.shard)
        self.assertEqual(proc.returncode, 3, proc.stderr)
        self.assertTrue(proc.stderr.startswith("api-docs-merge: git config could not set merge.nashi-api-docs."), proc.stderr)

    def test_outside_a_repository_register_fails(self):
        outside = os.path.dirname(self.root)
        proc = subprocess.run([DRIVER, "--register"], cwd=outside, env=dict(self.env, GIT_CEILING_DIRECTORIES=outside),
                              capture_output=True, text=True, timeout=60)
        self.assertEqual(proc.returncode, 3, proc.stderr)
        self.assertTrue(proc.stderr.startswith("api-docs-merge: not inside a git repository"), proc.stderr)


class OddRootTest(Fixture):
    """The path of the repository goes through the shell that git runs the driver with."""

    ROOT_NAME = "re po's $HOME \"x\""

    def test_the_driver_runs_from_a_root_whose_path_the_shell_would_split(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.assertMerged(self.request("U/b"))
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main(), text([A, B, D, C]))


class PercentRootTest(Fixture):
    """Git expands %O, %A, %B, %P, and %% in the whole command, the path of the driver included."""

    ROOT_NAME = "re%Apo %O 100%% %P"

    def test_the_driver_runs_from_a_root_whose_path_git_would_expand(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.assertMerged(self.request("U/b"))
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main(), text([A, B, D, C]))
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)


class MergeQueueTest(Fixture):
    def test_two_units_that_append_to_one_file_merge_first_then_second(self):
        self.append("U/a", C)
        self.append("U/b", D, entry("e"))
        self.assertEqual(self.config(self.root), [])
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.config(self.root), [registered(self.root)])
        self.assertEqual(self.on_main(), text([A, B, C]))
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main(), text([A, B, C, D, entry("e")]))
        self.assertEqual(self.read(self.shard), text([A, B, C, D, entry("e")]))

    def test_two_units_that_append_to_one_file_merge_second_then_first(self):
        self.append("U/a", C)
        self.append("U/b", D, entry("e"))
        first = self.request("U/b")
        self.assertMerged(first)
        self.assertEqual(self.on_main(), text([A, B, D, entry("e")]))
        # The shard still holds both units; main came back into it without a conflict.
        self.assertEqual(self.read(self.shard), text([A, B, C, D, entry("e")]))
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main(), text([A, B, D, entry("e"), C]))
        self.assertEqual(sorted(self.names(self.read(self.shard))), ["a", "b", "c", "d", "e"])

    def test_three_units_in_the_order_last_first_middle(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.append("U/c", entry("e"))
        for unit in ("U/c", "U/a", "U/b"):
            self.assertMerged(self.request(unit))
        self.assertEqual(self.on_main(), text([A, B, entry("e"), C, D]))

    def test_a_unit_of_several_commits_on_the_file_is_replayed_whole(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.append("U/a", entry("e"))
        symbols = json.loads(self.read(self.shard))["symbols"]
        self.commit("U/b", {DOC: text([dict(s, deprecated=True) if s["name"] == "d" else s for s in symbols])})
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main(), text([A, B, entry("d", deprecated=True)]))
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main(), text([A, B, entry("d", deprecated=True), C, entry("e")]))

    def test_the_same_entry_added_differently_is_still_lost(self):
        before = self.commit("U/x", {DOC: text([A, B, C])}, top=self.root)
        self.append("U/b", entry("c", deprecated=True), D)
        result = self.request("U/b")
        self.assertEqual((result["merged"], result["status"], result["judged"]), (False, "lost", False), result)
        self.assertIn("the unit's commits do not apply to main on their own", result["reason"])
        self.assertIn('api-docs-merge: api-docs/Foundation.json: conflict: the entry {"name": "c", "kind": "method", '
                      '"declaration": "func c()"} is added in ours and added in theirs, differently', result["detail"])
        self.assertEqual(self.git(self.root, "rev-parse", "main").strip(), before)
        self.assertEqual(self.on_main(), text([A, B, C]))
        self.assertClean(self.mq)
        self.assertEqual(self.git(self.mq, "rev-parse", "HEAD").strip(), before)
        # Asked again it is lost again, and nothing has changed.
        self.assertEqual(self.request("U/b")["status"], "lost")
        self.assertEqual(self.git(self.root, "rev-parse", "main").strip(), before)

    def test_an_entry_changed_on_main_and_differently_by_the_unit_is_still_lost(self):
        self.commit("U/a", {DOC: text([A, entry("b", deprecated=True)])})
        self.commit("U/b", {DOC: text([A, entry("b", deprecated=True, area="Foundation/Y")])})
        result = self.request("U/b")
        self.assertEqual((result["status"], result["judged"]), ("lost", False), result)
        self.assertIn("conflict: the entry", result["detail"])
        self.assertClean(self.mq)

    def test_a_file_the_driver_cannot_read_is_lost_and_never_merged_by_lines(self):
        self.append("U/a", C)
        broken = self.read(self.shard).replace('"func c()"', '"func c()",\n      "declaration": "func c()"')
        self.commit("U/a", {DOC: broken})
        other = self.commit("U/x", {DOC: text([A, B, D])}, top=self.root)
        result = self.request("U/a")
        self.assertEqual((result["status"], result["judged"]), ("lost", False), result)
        self.assertIn('the key "declaration" appears twice in one object', result["detail"])
        self.assertEqual(self.git(self.root, "rev-parse", "main").strip(), other)
        self.assertClean(self.mq)
        # The driver refused the file, which is no conflict, and the result does not call it one.
        self.assertFailedNotConflicted(result, "git cherry-pick failed with status 128")

    def assertFailedNotConflicted(self, result, failure):
        self.assertEqual((result["merged"], result["status"], result["judged"]), (False, "lost", False), result)
        self.assertTrue(result["reason"].startswith("not judged (lost): " + failure), result)
        self.assertIn("the merge driver of api-docs", result["reason"])
        self.assertNotIn("do not apply to main", result["reason"])
        self.assertNotIn("conflict:", result.get("detail", ""))
        self.assertNotIn("without a readable trailer", result["reason"])

    def break_driver(self, how):
        tool = os.path.join(self.root, "tools", "api-docs-merge")
        os.chmod(tool, 0o644) if how == "not executable" else os.unlink(tool)

    def restore_driver(self):
        tool = os.path.join(self.root, "tools", "api-docs-merge")
        shutil.copy(DRIVER, tool)
        os.chmod(tool, 0o755)
        self.assertClean(self.root)

    def test_a_driver_that_is_missing_or_cannot_be_run_is_a_failure_of_git_and_no_conflict(self):
        self.append("U/a", C)
        other = self.commit("U/x", {DOC: text([A, B, D])}, top=self.root)
        for how in ("not executable", "missing"):
            with self.subTest(driver=how):
                self.break_driver(how)
                result = self.request("U/a")
                self.assertFailedNotConflicted(result, "git cherry-pick failed with status 128")
                self.assertEqual(self.git(self.root, "rev-parse", "main").strip(), other)
                self.assertClean(self.mq)
                self.assertEqual(self.git(self.mq, "rev-parse", "HEAD").strip(), other)
        # Nothing was left behind: with the driver back the same request merges.
        self.restore_driver()
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main(), text([A, B, D, C]))

    def test_a_driver_that_fails_while_a_revert_is_read_is_a_failure_and_no_stray_commit(self):
        subprocess.run([DRIVER, "--register"], cwd=self.shard, env=self.env, check=True, timeout=60)
        # A commit that names no unit, a unit's commit on the same file, and git's revert of the first.
        self.write(self.shard, DOC, text([A, B, C]))
        self.git(self.shard, "commit", "-q", "-m", "stray", "--", DOC)
        stray = self.git(self.shard, "rev-parse", "HEAD").strip()
        self.append("U/b", D)
        self.git(self.shard, "revert", "--no-edit", stray)
        self.assertEqual(self.read(self.shard), text([A, B, D]))
        self.break_driver("missing")
        result = self.request("U/b")
        self.assertFailedNotConflicted(result, "git merge-tree failed with status 128")
        self.assertEqual(self.on_main(), text([A, B]))
        self.restore_driver()
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main(), text([A, B, D]))

    def test_the_queue_is_lost_when_the_driver_cannot_be_registered(self):
        if os.geteuid() == 0:
            self.skipTest("root writes a read-only configuration")
        self.append("U/a", C)
        os.makedirs(os.path.join(self.root, "harness", "state"))
        os.chmod(os.path.join(self.root, ".git"), 0o555)
        self.addCleanup(os.chmod, os.path.join(self.root, ".git"), 0o755)
        result = self.request("U/a")
        self.assertEqual((result["status"], result["judged"]), ("lost", False), result)
        self.assertIn("the merge driver of api-docs could not be registered", result["reason"])
        self.assertIn("status 3", result["reason"])
        self.assertEqual(self.on_main(), text([A, B]))


class WithoutTheAttributeTest(Fixture):
    """The same repository without the .gitattributes line: git merges the file by lines, as in cycle 13."""

    WITH_ATTRIBUTES = False

    def test_the_second_unit_is_lost_and_the_revert_fails_without_the_attribute(self):
        first = self.append("U/a", C)
        self.append("U/b", D)
        state = self.git(self.shard, "rev-parse", "HEAD")
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.splitlines()[-1], "item: could not revert %s cleanly; the shard needs attention" % first)
        self.assertEqual(self.git(self.shard, "rev-parse", "HEAD"), state)
        result = self.request("U/b")
        self.assertEqual((result["status"], result["judged"]), ("lost", False), result)
        self.assertIn("the unit's commits do not apply to main on their own", result["reason"])
        self.assertEqual(self.on_main(), text([A, B]))


class ItemRevertTest(Fixture):
    def test_reverting_the_first_unit_leaves_the_second_unit_s_entries(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.append("U/a", entry("e"))
        self.assertEqual(self.config(self.root), [])
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(proc.stdout.splitlines()[-1], "item: reverted 2 commits of U/a")
        self.assertEqual(self.config(self.root), [registered(self.root)])
        self.assertEqual(self.read(self.shard), text([A, B, D]))
        self.assertClean(self.shard)
        self.assertEqual(self.git(self.shard, "show", "HEAD:" + DOC), text([A, B, D]))
        # What is left is the second unit alone, and it merges.
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main(), text([A, B, D]))

    def test_reverting_the_second_unit_leaves_the_first_unit_s_entries(self):
        self.append("U/a", C)
        self.append("U/b", D)
        proc = self.revert("U/b")
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(self.read(self.shard), text([A, B, C]))

    def test_reverting_a_unit_after_its_sibling_merged(self):
        self.append("U/a", C)
        self.append("U/b", D)
        self.assertMerged(self.request("U/b"))
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(self.read(self.shard), text([A, B, D]))
        self.assertEqual(self.git(self.shard, "diff", "--stat", "main", "HEAD"), "")

    def test_an_entry_another_unit_changed_cannot_be_reverted(self):
        first = self.append("U/a", C)
        self.commit("U/b", {DOC: text([A, B, entry("c", deprecated=True)])})
        state = (self.git(self.shard, "rev-parse", "HEAD"), self.git(self.shard, "status", "--porcelain", "--untracked-files=all"))
        for _ in range(2):
            proc = self.revert("U/a")
            self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
            lines = proc.stderr.splitlines()
            self.assertEqual(lines[-1], "item: could not revert %s cleanly; the shard needs attention" % first)
            self.assertIn('api-docs-merge: api-docs/Foundation.json: conflict: the entry {"name": "c", "kind": "method", '
                          '"declaration": "func c()"} is changed in ours and removed in theirs', lines)
            self.assertNotIn("item: reverted", proc.stdout)
            self.assertEqual((self.git(self.shard, "rev-parse", "HEAD"), self.git(self.shard, "status", "--porcelain", "--untracked-files=all")), state)
            self.assertClean(self.shard)
            self.assertEqual(self.read(self.shard), text([A, B, entry("c", deprecated=True)]))

    def assertFailedNotConflicted(self, proc, sha, head):
        self.assertEqual(proc.returncode, 3, proc.stdout + proc.stderr)
        last = proc.stderr.splitlines()[-1]
        self.assertTrue(last.startswith("item: git merge-tree failed with status 128 on %s: " % sha), proc.stderr)
        self.assertNotIn("could not revert", proc.stderr)
        self.assertNotIn("conflict:", proc.stderr)
        self.assertNotIn("item: reverted", proc.stdout)
        self.assertEqual(self.git(self.shard, "rev-parse", "HEAD"), head)
        self.assertClean(self.shard)

    def test_a_driver_that_is_missing_or_cannot_be_run_fails_the_revert_and_is_no_conflict(self):
        first = self.append("U/a", C)
        self.append("U/b", D)
        head = self.git(self.shard, "rev-parse", "HEAD")
        tool = os.path.join(self.root, "tools", "api-docs-merge")
        for how in ("not executable", "missing"):
            with self.subTest(driver=how):
                os.chmod(tool, 0o644) if how == "not executable" else os.unlink(tool)
                self.assertFailedNotConflicted(self.revert("U/a"), first, head)
        # Nothing was left behind: with the driver back the same revert is made.
        shutil.copy(DRIVER, tool)
        os.chmod(tool, 0o755)
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(self.read(self.shard), text([A, B, D]))

    def test_a_file_the_driver_cannot_read_fails_the_revert_and_is_no_conflict(self):
        first = self.append("U/a", C)
        broken = text([A, B, C, D]).replace('"func d()"', '"func d()",\n      "declaration": "func d()"')
        self.commit("U/b", {DOC: broken})
        head = self.git(self.shard, "rev-parse", "HEAD")
        proc = self.revert("U/a")
        self.assertFailedNotConflicted(proc, first, head)
        self.assertIn('the key "declaration" appears twice in one object', proc.stderr)
        self.assertEqual(self.read(self.shard), broken)

    @unittest.skipIf(os.geteuid() == 0, "root writes a read-only configuration")
    def test_a_revert_stops_when_the_driver_cannot_be_registered(self):
        self.append("U/a", C)
        head = self.git(self.shard, "rev-parse", "HEAD")
        os.chmod(os.path.join(self.root, ".git"), 0o555)
        self.addCleanup(os.chmod, os.path.join(self.root, ".git"), 0o755)
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 3, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.splitlines()[-1], "item: the merge driver of api-docs (tools/api-docs-merge --register) could not be registered")
        self.assertEqual(self.git(self.shard, "rev-parse", "HEAD"), head)

    def test_listing_and_showing_a_unit_define_nothing(self):
        self.append("U/a", C)
        for command in ("commits", "diff"):
            proc = subprocess.run([ITEM, command, "U/a"], cwd=self.shard, env=self.env, capture_output=True, text=True, timeout=60)
            self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertEqual(self.config(self.root), [])


class ShardsInitTest(Fixture):
    """harness/shards with what it reads beside it: env.sh, the toolchain's version, and the number of shards."""

    def setUp(self):
        super().setUp()
        for name in ("shards", "env.sh"):
            shutil.copy(os.path.join(REPO, "harness", name), os.path.join(self.root, "harness", name))
        self.write(self.root, "toolchain/SWIFT_VERSION", "0.0\n")
        self.write(self.root, "harness/concurrency.json", '{"shards": 2}\n')
        self.git(self.root, "add", "--", "harness/shards", "harness/env.sh", "toolchain/SWIFT_VERSION", "harness/concurrency.json")
        self.git(self.root, "commit", "-q", "-m", "harness")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")

    def init(self, cwd):
        script = os.path.join(cwd, "harness", "shards")
        return subprocess.run([script, "init"], cwd=cwd, env=self.env, capture_output=True, text=True, timeout=120)

    def test_init_defines_the_driver_and_does_so_again_from_a_shard(self):
        expected = [registered(self.root)]
        self.assertEqual(self.config(self.root), [])
        proc = self.init(self.root)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(proc.stdout.splitlines(), [os.path.join(self.root, ".worktrees", "shard-%d" % n) for n in (0, 1)])
        self.assertEqual(self.config(self.root), expected)
        self.git(self.root, "config", KEY, "false")
        proc = self.init(self.shard)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(self.config(os.path.join(self.root, ".worktrees", "shard-1")), expected)
        # With the definition init made, main with one unit's entries merges into a shard that holds another's.
        self.append("U/a", C)
        self.commit("U/x", {DOC: text([A, B, D])}, top=self.root)
        self.git(self.shard, "merge", "-q", "--no-edit", "main")
        self.assertEqual(self.read(self.shard), text([A, B, C, D]))

    @unittest.skipIf(os.geteuid() == 0, "root writes a read-only configuration")
    def test_init_fails_when_the_driver_cannot_be_registered(self):
        os.chmod(os.path.join(self.root, ".git"), 0o555)
        self.addCleanup(os.chmod, os.path.join(self.root, ".git"), 0o755)
        proc = self.init(self.root)
        self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.splitlines()[-1], "shards: the merge driver of api-docs (tools/api-docs-merge --register) could not be registered")
        self.assertEqual(proc.stdout, "")


del Fixture  # a base class only: it has no tests of its own to load


if __name__ == "__main__":
    unittest.main()
