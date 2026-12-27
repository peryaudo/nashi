#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/record_files.py: the one list of record files, and the check that no build, unit test,
probe or tools/conform reads one (land-result.md; ADR-0340)."""
import ast
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT
import record_files


class ListTests(unittest.TestCase):
    def test_the_list(self):
        for path in ("DECISIONS.md", "THIRD_PARTY_NOTICES.md", "NOTICE", "docs/spec/M/A.md", "docs/api-usage.md",
                     "docs/known-gaps-notes.md"):
            self.assertTrue(record_files.is_record(path), path)
        for path in ("docs/known-gaps.md", "docs/known-gaps/M/A.md", "api-docs/M.json", "Sources/NOTICE",
                     "ThirdParty/objc4/NOTICE", "docs.md", "BACKLOG.md", "NOTES_FOR_HUMAN.md", "conformance/PASSING.txt"):
            self.assertFalse(record_files.is_record(path), path)

    def test_nothing_built_or_judged_in_this_tree_reads_one(self):
        readers = record_files.readers(str(ROOT))
        self.assertEqual(readers, [], "\n".join(readers))

    def test_resolution_paths_named_for_attribution_or_scheduling_have_no_readers(self):
        paths = ["Tests/NashiBuildTests/test_build.py", "Tests/NashiRuntimeTests/NashiBuildTests.swift",
                 "harness/tests/test_dispatch.py", "harness/tests/test_flaky_loop.py",
                 "harness/tests/test_hang_limits.py", "harness/tests/test_record_files.py"]
        for path in paths:
            self.assertTrue((ROOT / path).is_file(), path)
        readers = list(record_files.resolution_readers(str(ROOT), paths))
        self.assertEqual(readers, [], "\n".join(readers))

    def test_resolution_scan_finds_live_judge_inputs_in_this_tree(self):
        paths = ["Tests/app-recordings/harness_xcodegen-launch.json", "Tests/XcodeGenLaunchApp/scenario.json"]
        readers = list(record_files.resolution_readers(str(ROOT), paths))
        self.assertTrue(any(line.startswith("harness/app-recording:") and line.endswith("Tests/app-recordings")
                            for line in readers), readers)
        self.assertTrue(any(line.startswith("harness/tests/test_oracle_app_scenario.py:")
                            and line.endswith("Tests/XcodeGenLaunchApp") for line in readers), readers)


class ReaderTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.git("init", "-qb", "main")

    def git(self, *args):
        subprocess.run(["git", "-C", self.root, *args], check=True, capture_output=True, timeout=HANG_LIMIT)

    def readers(self, path, text):
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
        (self.root / path).write_text(text)
        self.git("add", "-A")
        found = record_files.readers(str(self.root))
        (self.root / path).unlink()
        return found

    def test_a_read_by_a_build_a_test_a_probe_or_conform_is_found(self):
        cases = (
            ("Package.swift", 'let text = read("NOTICE")\n'),
            ("Makefile", "check:\n\tcat DECISIONS.md\n"),
            ("Sources/M/a.swift", 'let memo = "docs/spec/M/A.md" // why\n'),
            ("Tests/T/a.py", 'open(ROOT / "docs" / "note.md")\n'),
            ("Tests/T/b.py", 'path = os.path.join(ROOT, "../../THIRD_PARTY_NOTICES.md")\n'),
            ("conformance/probes/M/A/p.swift", 'let url = root.appending(path: "DECISIONS.md")\n'),
            ("tools/conform", '#!/usr/bin/env python3\nopen("docs/api-usage.md")\n'),
            ("tools/comparator/judge.py", 'open(os.path.join(root, "DECISIONS.md"))\n'),
            ("tools/build", "#!/bin/bash\ncp NOTICE out # the notice\n"),
            # After a root held in a variable.
            ("tools/build", '#!/bin/bash\ncat "$root/DECISIONS.md"\n'),
            ("tools/build-harfbuzz", '#!/bin/bash\ncat "${root}/docs/spec/M/A.md"\n'),
            ("tools/build", '#!/bin/bash\ncat "$root"/NOTICE\n'),
            ("tools/build", '#!/bin/bash\nls "$root/docs"\n'),
            ("Makefile", "check:\n\tcat $(SRCDIR)/THIRD_PARTY_NOTICES.md\n"),
            ("Tests/T/c.py", 'open(f"{ROOT}/NOTICE")\n'),
            ("Tests/T/d.py", 'open(ROOT + "/docs/spec/M/A.md")\n'),
            ("Sources/M/b.swift", 'let path = "\\(root)/docs/api-usage.md"\n'),
            ("Sources/M/c.swift", 'let path = "\\(root)/./DECISIONS.md"\n'),
            ("Tests/T/e.py", 'open("Tests/T/../../DECISIONS.md")\n'),
            # After a root put in by %-formatting.
            ("Tests/T/f.py", 'open("%s/DECISIONS.md" % ROOT)\n'),
            ("Tests/T/g.py", 'open("%s/docs/spec/a.md" % ROOT)\n'),
            ("Tests/T/h.py", 'open("%(root)s/NOTICE" % names)\n'),
            ("tools/conform", '#!/usr/bin/env python3\nopen("%r/./THIRD_PARTY_NOTICES.md" % root)\n'),
            ("tools/build", '#!/bin/bash\ncat "$(printf "%s/NOTICE" "$root")"\n'),
            # Every tree and harness module that a unit test or tools/conform reads.
            ("fuzz/M/check.py", 'open("NOTICE")\n'),
            ("fuzz/minimize/tests/test_a.py", 'open("NOTICE")\n'),
            ("conformance/verification/verify.py", 'open("NOTICE")\n'),
            ("harness/flaky_observations.py", 'open("NOTICE")\n'),
            ("harness/check_details.py", 'open("NOTICE")\n'),
        )
        for path, text in cases:
            with self.subTest(path=path):
                found = self.readers(path, text)
                self.assertEqual(len(found), 1, found)
                self.assertTrue(found[0].startswith(path + ":"), found)

    def test_a_comment_a_known_gap_a_document_and_another_tree_are_no_reader(self):
        cases = (
            ("Sources/M/a.swift", "// docs/spec/M/A.md\n/* NOTICE\n docs/repacker.md */\nlet a = 1 // DECISIONS.md\n"),
            ("Tests/T/a.py", '"""See docs/spec/M/A.md."""\nx = 1  # NOTICE\n'),
            ("tools/build", "#!/bin/bash\ntrue # docs/x.md\n"),
            ("tools/comparator/judge.py", 'GAPS = ("docs", "known-gaps.md")\nopen("docs/known-gaps/M/A.md")\n'),
            ("Sources/M/notes.md", "docs/spec/M/A.md\n"),
            ("harness/land", 'open("DECISIONS.md")\n'),
            ("Sources/M/b.swift", 'let a = "ThirdParty/objc4/NOTICE", b = "https://developer.apple.com/docs/a"\n'),
            ("tools/build", '#!/bin/bash\ncat "$root/ThirdParty/objc4/NOTICE" "$root/docs/known-gaps/M/A.md"\n'),
        )
        for path, text in cases:
            with self.subTest(path=path):
                self.assertEqual(self.readers(path, text), [])

    def test_the_harness_modules_the_readers_import_are_readers(self):
        listed = subprocess.run(["git", "-C", ROOT, "ls-files", "-z"], check=True, capture_output=True,
                                text=True, timeout=HANG_LIMIT).stdout.split("\0")[:-1]
        modules = {path[len("harness/"):-len(".py")]: path for path in listed
                   if re.fullmatch(r"harness/\w+\.py", path)}
        imported, queue = set(), [path for path in listed
                                  if record_files.READERS.match(path) and not record_files.NOT_READERS.match(path)]
        while queue:
            path = ROOT / queue.pop()
            if path.is_symlink() or not path.is_file():
                continue
            data = path.read_bytes()
            if path.suffix != ".py" and not data.startswith(b"#!/usr/bin/env python3"):
                continue
            for node in ast.walk(ast.parse(data)):
                names = ([alias.name for alias in node.names] if isinstance(node, ast.Import)
                         else [node.module] if isinstance(node, ast.ImportFrom) else [])
                for name in names:
                    if name in modules and modules[name] not in imported:
                        imported.add(modules[name])
                        queue.append(modules[name])
        self.assertIn("harness/flaky_observations.py", imported)
        self.assertEqual([path for path in sorted(imported) if not record_files.READERS.match(path)], [])

    def test_a_symbolic_link_to_a_record_file_is_a_reader(self):
        (self.root / "Tests").mkdir()
        (self.root / "NOTICE").write_text("notice\n")
        (self.root / "docs").mkdir()
        (self.root / "docs/a.md").write_text("a\n")
        os.symlink("../NOTICE", self.root / "Tests/notice")
        os.symlink("../docs", self.root / "Tests/memos")
        self.git("add", "-A")
        self.assertEqual(record_files.readers(str(self.root)),
                         ["Tests/memos: links to docs", "Tests/notice: links to NOTICE"])

    def test_the_command_fails_on_a_reader_and_on_no_repository(self):
        (self.root / "harness").mkdir()
        shutil.copy2(ROOT / "harness/record_files.py", self.root / "harness")
        (self.root / "Makefile").write_text("check:\n\tcat NOTICE\n")

        def check():
            return subprocess.run([self.root / "harness/record_files.py", "--check"], capture_output=True, text=True,
                                  timeout=HANG_LIMIT, env=dict(os.environ, GIT_CEILING_DIRECTORIES=str(self.root.parent)))

        self.git("add", "-A")
        done = check()
        self.assertEqual(done.returncode, 1, done)
        self.assertIn("record-files: Makefile:2: names NOTICE", done.stdout)
        shutil.rmtree(self.root / ".git")
        done = check()
        self.assertEqual(done.returncode, 3, done)
        self.assertIn("cannot look for readers", done.stderr)


if __name__ == "__main__":
    unittest.main()
