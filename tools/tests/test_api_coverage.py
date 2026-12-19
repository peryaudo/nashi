#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/api-coverage: `python3 tools/tests/test_api_coverage.py`.

Every test but those of RealTreeTest builds a small tree (api-docs, public probes, the list of
passing probes, Sources) in a temporary directory and runs the real tool on it with --root, one
sentence of the tool's docstring at a time. RealTreeTest runs the tool on this repository.
"""
import json
import os
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(REPO, "tools", "api-coverage")
TIMEOUT = 120
BODY = "import ProbeKit\nfunc probe(_ r: Recorder) {\n%s\n}\n"


def symbol(name, kind="method", probe="Kit/Area/compile_x", **more):
    made = {"name": name, "kind": kind, "declaration": "decl %s" % name, "availability": {"iOS": "13.0", "macOS": "10.15"},
            "deprecated": False, "area": "Kit/Area", "compileProbe": probe}
    made.update(more)
    return made


class Tree(unittest.TestCase):
    """A tree with one compile probe that passes, Kit/Area/compile_x, and nothing else."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        for parts in (("conformance", "probes"), ("conformance", "holdout"), ("Sources", "Kit")):
            os.makedirs(os.path.join(self.root, *parts))
        self.put("oracle/ORACLE_ENV.json", json.dumps({"runtime": {"version": "26.2"}}))
        self.probe("Kit/Area/compile_x")
        self.passing("Kit/Area/compile_x")

    def put(self, path, content):
        full = os.path.join(self.root, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "wb") as f:
            f.write(content if isinstance(content, bytes) else content.encode("utf-8"))
        return full

    def probe(self, probe_id, code="    r.record(\"k\", 1)", kind="probes"):
        return self.put("conformance/%s/%s.swift" % (kind, probe_id), BODY % code)

    def probes(self, code, count, stem="behavior"):
        for index in range(count):
            self.probe("Kit/Area/%s_%d" % (stem, index), code)

    def passing(self, *ids):
        self.put("conformance/PASSING.txt", "".join(probe_id + "\n" for probe_id in sorted(ids)))

    def docs(self, *symbols, module="Kit", raw=None):
        text = raw if raw is not None else json.dumps({"module": module, "symbols": list(symbols)}, indent=2) + "\n"
        return self.put("api-docs/%s.json" % module, text)

    def tool(self, *arguments, module="Kit"):
        return subprocess.run([sys.executable, TOOL, module, "--root", self.root] + list(arguments), stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, timeout=TIMEOUT)

    def report(self, *arguments, status=0):
        done = self.tool("--json", *arguments)
        self.assertEqual(done.returncode, status, done.stdout + done.stderr)
        self.assertEqual(done.stderr, "")
        return json.loads(done.stdout)

    def unusable(self, *arguments, says):
        """The run reports nothing: status 3, an empty standard output, and one diagnostic that holds `says`."""
        done = self.tool(*arguments)
        self.assertEqual(done.returncode, 3, done.stdout + done.stderr)
        self.assertEqual(done.stdout, "")
        lines = done.stderr.splitlines()
        self.assertEqual(len(lines), 1, done.stderr)
        self.assertTrue(lines[0].startswith("api-coverage: "), done.stderr)
        self.assertIn(says, lines[0])
        return lines[0]

    def names(self, items):
        return [item["name"] for item in items]


class CoverageTest(Tree):
    def test_a_symbol_with_a_passing_compile_probe_and_no_trap_is_covered(self):
        self.docs(symbol("T.a()"))
        report = self.report()
        self.assertEqual((report["symbols"], report["current"], report["covered"], report["coverage"]), (1, 1, 1, "100.0"))
        self.assertEqual(report["noCompileProbe"], [])
        self.assertEqual(report["traps"], [])
        self.assertIs(report["complete"], True)
        self.assertEqual(report["areas"], {"Kit/Area": {"current": 1, "covered": 1, "noCompileProbe": 0, "traps": 0, "fewProbes": 1}})

    def test_type_index_is_never_covered_even_with_a_passing_compile_probe(self):
        probe = "Kit/TypeIndex/compile_indexed"
        self.probe(probe)
        self.passing("Kit/Area/compile_x", probe)
        self.docs(symbol("T.a()"), symbol("Indexed", kind="struct", area="Kit/TypeIndex", probe=probe))
        verdicts = self.put("verdicts.json", json.dumps({"probes": [
            {"id": name, "result": "PASS"} for name in ("Kit/Area/compile_x", probe)
        ]}))
        for listed in (True, False):
            self.put("conformance/TARGET_AREAS.txt", "Kit/Area\n" + ("Kit/TypeIndex\n" if listed else ""))
            for arguments in ((), ("--verdicts", verdicts)):
                with self.subTest(listed=listed, arguments=arguments):
                    report = self.report("--complete", *arguments, status=1)
                    self.assertEqual((report["current"], report["covered"], report["coverage"]), (2, 1, "50.0"))
                    self.assertEqual(report["areas"]["Kit/TypeIndex"]["covered"], 0)
                    self.assertEqual(report["areas"]["Kit/Area"]["covered"], 1)
                    self.assertEqual(self.names(report["noCompileProbe"]), ["Indexed"])
                    self.assertEqual(report["noCompileProbe"][0]["reason"],
                                     "its passing compile probe only establishes a TypeIndex declaration")
                    self.assertFalse(report["complete"])

    def test_behavior_probes_count_after_an_inventory_moves_modules(self):
        self.docs(symbol("T.a()", probe="Foreign/Area/compile"))
        self.probe("Foreign/Area/compile")
        self.passing("Foreign/Area/compile")
        for index in range(3):
            self.probe(f"Foreign/Area/behavior_{index}", "    _ = T.a()")
        self.probe("Foreign/Other/unrelated", "    _ = T.a()")
        report = self.report()
        self.assertEqual(report["covered"], 1)
        self.assertEqual(report["fewProbes"], [])
        os.unlink(os.path.join(self.root, "conformance/probes/Foreign/Area/behavior_2.swift"))
        self.assertEqual(self.report()["fewProbes"][0]["probes"], 2)

    def test_deprecated_symbols_and_symbols_ios_lacks_are_not_in_the_denominator(self):
        self.docs(symbol("T.a()"), symbol("T.old()", deprecated=True, probe=None),
                  symbol("T.mac()", availability={"iOS": None, "macOS": "10.15"}, probe=None))
        report = self.report()
        self.assertEqual((report["symbols"], report["current"], report["covered"], report["coverage"]), (3, 1, 1, "100.0"))
        self.assertEqual(report["noCompileProbe"], [])
        self.assertEqual(report["fewProbes"][0]["name"], "T.a()")
        self.assertEqual(len(report["fewProbes"]), 1)

    def test_pinned_ios_version_excludes_later_symbols(self):
        self.docs(symbol("T.exact()", availability={"iOS": "26.2.0"}, probe=None),
                  symbol("T.earlier()", availability={"iOS": "26.1"}),
                  symbol("T.later()", availability={"iOS": "26.10"}, probe=None),
                  symbol("T.new()", availability={"iOS": "27.0"}, probe=None))
        report = self.report("--complete", status=1)
        self.assertEqual((report["symbols"], report["current"], report["covered"]), (4, 2, 1))
        self.assertEqual(self.names(report["noCompileProbe"]), ["T.exact()"])
        self.assertEqual(self.names(report["laterThanOracle"]), ["T.later()", "T.new()"])
        self.assertEqual([(item["introduced"], item["oracleVersion"]) for item in report["laterThanOracle"]],
                         [("26.10", "26.2"), ("27.0", "26.2")])
        self.assertIn("  Kit/Area: T.new() [method]: iOS 27.0 > 26.2", self.tool().stdout.splitlines())

    def test_oracle_version_input_must_be_usable(self):
        self.docs(symbol("T.a()"))
        path = os.path.join(self.root, "oracle/ORACLE_ENV.json")
        os.unlink(path)
        self.unusable(says="oracle/ORACLE_ENV.json does not exist")
        for version in (None, True, 26.2, "NaN", "26..2", "26.2\n", ""):
            with self.subTest(version=version):
                self.put("oracle/ORACLE_ENV.json", json.dumps({"runtime": {"version": version}}))
                self.unusable(says="runtime.version must be an iOS version")
        self.put("oracle/ORACLE_ENV.json", '{"runtime":{"version":"26.2","version":"27.0"}}')
        self.unusable(says="oracle/ORACLE_ENV.json is not a JSON document")
        os.unlink(path)
        for kind in ("symlink", "fifo", "directory", "case", "hidden"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    os.symlink("not-there", path)
                elif kind == "fifo":
                    os.mkfifo(path)
                elif kind == "directory":
                    os.mkdir(path)
                else:
                    alternative = os.path.join(self.root, "oracle", "oracle_env.json" if kind == "case" else ".ORACLE_ENV.json")
                    with open(alternative, "w") as out:
                        out.write('{"runtime":{"version":"26.2"}}')
                self.unusable(says="oracle/ORACLE_ENV.json")
                if kind == "directory":
                    os.rmdir(path)
                elif kind in ("case", "hidden"):
                    os.unlink(alternative)
                else:
                    os.unlink(path)

    def test_an_availability_that_does_not_name_ios_is_current_and_named(self):
        self.docs(symbol("T.a()"), symbol("T.unknown()", availability={}, probe=None))
        report = self.report()
        self.assertEqual((report["current"], report["covered"], report["coverage"]), (2, 1, "50.0"))
        self.assertEqual(self.names(report["availabilityNotStated"]), ["T.unknown()"])
        self.assertEqual(self.names(report["noCompileProbe"]), ["T.unknown()"])
        text = self.tool().stdout
        self.assertIn("Availability that does not name iOS, counted as current (1):\n  Kit/Area: T.unknown() [method]\n", text)

    def test_the_coverage_is_rounded_down_so_that_only_all_is_100(self):
        self.docs(*[symbol("T.m%d()" % index) for index in range(2999)] + [symbol("T.missing()", probe=None)])
        report = self.report()
        self.assertEqual((report["current"], report["covered"], report["coverage"]), (3000, 2999, "99.9"))
        self.assertIs(report["complete"], False)
        self.docs(symbol("T.a()"), symbol("T.b()"), symbol("T.c()", probe=None))
        self.assertEqual(self.report()["coverage"], "66.6")

    def test_without_a_current_symbol_the_coverage_is_not_defined(self):
        self.docs(symbol("T.old()", deprecated=True))
        report = self.report()
        self.assertEqual((report["symbols"], report["current"], report["covered"]), (1, 0, 0))
        self.assertIsNone(report["coverage"])
        done = self.tool()
        self.assertEqual(done.returncode, 0)
        self.assertEqual(done.stdout.splitlines()[0], "api-coverage: Kit: no current symbol among the 1 of api-docs/Kit.json; the coverage is not defined")

    def test_the_text_states_the_coverage_and_the_counts_of_each_area(self):
        self.docs(symbol("T.a()"), symbol("U.b()", probe=None, area="Kit/Other"))
        lines = self.tool().stdout.splitlines()
        self.assertEqual(lines[0], "api-coverage: Kit: API coverage 50.0% (1 of 2 current symbols; api-docs/Kit.json holds 2)")
        self.assertEqual(lines[1], "Linux verdicts: conformance/PASSING.txt")
        self.assertIn("  Kit/Area: 1, 1, 0, 0, 1", lines)
        self.assertIn("  Kit/Other: 1, 0, 1, 0, 1", lines)
        self.assertIn("  Kit/Other: U.b() [method]: api-docs names no compile probe", lines)

    def test_overloads_that_share_a_name_are_shown_with_their_declarations(self):
        self.docs(symbol("T.a()", probe=None, declaration="func a() -> Int"),
                  symbol("T.a()", probe=None, declaration="func a<S>() -> S", where="S : P"))
        lines = self.tool().stdout.splitlines()
        self.assertIn("  Kit/Area: T.a() [method] `func a() -> Int`: api-docs names no compile probe", lines)
        self.assertIn("  Kit/Area: T.a() [method] `func a<S>() -> S where S : P`: api-docs names no compile probe", lines)


class CompileProbeTest(Tree):
    def missing(self, probe):
        self.docs(symbol("T.a()", probe=probe))
        report = self.report()
        self.assertEqual((report["current"], report["covered"]), (1, 0))
        self.assertEqual(len(report["noCompileProbe"]), 1)
        return report["noCompileProbe"][0]["reason"]

    def test_no_compile_probe_named(self):
        self.assertEqual(self.missing(None), "api-docs names no compile probe")
        entry = symbol("T.a()")
        del entry["compileProbe"]
        self.docs(entry)
        self.assertEqual(self.report()["noCompileProbe"][0]["reason"], "api-docs names no compile probe")

    def test_a_compile_probe_that_is_no_file_of_the_tree(self):
        self.assertEqual(self.missing("Kit/Area/compile_gone"), "its compile probe Kit/Area/compile_gone is not a public probe of the tree")

    def test_a_listed_compile_probe_whose_source_is_gone_does_not_pass(self):
        self.passing("Kit/Area/compile_x", "Kit/Area/compile_gone")
        self.assertEqual(self.missing("Kit/Area/compile_gone"), "its compile probe Kit/Area/compile_gone is not a public probe of the tree")

    def test_a_compile_probe_that_is_not_listed_as_passing(self):
        self.probe("Kit/Area/compile_y")
        self.assertEqual(self.missing("Kit/Area/compile_y"), "its compile probe Kit/Area/compile_y is not listed in conformance/PASSING.txt")

    def test_a_compile_probe_of_the_holdout_is_not_a_public_probe(self):
        self.probe("Kit/Area/compile_h", kind="holdout")
        self.passing("Kit/Area/compile_x", "Kit/Area/compile_h")
        self.assertEqual(self.missing("Kit/Area/compile_h"), "its compile probe Kit/Area/compile_h is not a public probe of the tree")

    @unittest.skipIf(os.geteuid() == 0, "root reads a directory without permissions")
    def test_the_holdout_is_never_opened(self):
        self.probe("Kit/Area/secret", "    T().a()", kind="holdout")
        self.put("conformance/goldens/_holdout/PASSING.txt", "Kit/Area/secret\n")
        for path in ("conformance/holdout", "conformance/goldens/_holdout"):
            os.chmod(os.path.join(self.root, path), 0)
            self.addCleanup(os.chmod, os.path.join(self.root, path), 0o755)
        self.docs(symbol("T.a()"))
        report = self.report()
        self.assertEqual((report["covered"], report["fewProbes"][0]["probes"]), (1, 0))


class VerdictsTest(Tree):
    def verdicts(self, document, raw=None):
        return self.put("verdicts.json", raw if raw is not None else json.dumps(document))

    def document(self, **results):
        return {"ok": False, "mode": "plain", "probes": [{"id": "Kit/Area/" + name, "result": result, "details": []} for name, result in results.items()]}

    def test_the_document_decides_in_place_of_the_list(self):
        for name in ("compile_y", "compile_z", "compile_w", "compile_q", "compile_n"):
            self.probe("Kit/Area/" + name)
        self.passing("Kit/Area/compile_y", "Kit/Area/compile_z", "Kit/Area/compile_w", "Kit/Area/compile_q", "Kit/Area/compile_n")
        self.docs(symbol("T.x()"), symbol("T.y()", probe="Kit/Area/compile_y"), symbol("T.z()", probe="Kit/Area/compile_z"),
                  symbol("T.w()", probe="Kit/Area/compile_w"), symbol("T.q()", probe="Kit/Area/compile_q"), symbol("T.n()", probe="Kit/Area/compile_n"))
        path = self.verdicts(self.document(compile_x="PASS", compile_y="FAIL", compile_z="TRAP", compile_w="QUARANTINED", compile_q="NO_GOLDEN"))
        report = self.report("--verdicts", path)
        self.assertEqual(report["verdicts"], path)
        self.assertEqual((report["current"], report["covered"]), (6, 1))
        self.assertEqual({item["name"]: item["reason"] for item in report["noCompileProbe"]}, {
            "T.y()": "its compile probe Kit/Area/compile_y is FAIL",
            "T.z()": "its compile probe Kit/Area/compile_z is TRAP",
            "T.w()": "its compile probe Kit/Area/compile_w is QUARANTINED",
            "T.q()": "its compile probe Kit/Area/compile_q is NO_GOLDEN",
            "T.n()": "its compile probe Kit/Area/compile_n has no verdict in the document",
        })

    def test_the_list_is_not_needed_with_a_document(self):
        os.remove(os.path.join(self.root, "conformance", "PASSING.txt"))
        self.docs(symbol("T.x()"))
        self.assertEqual(self.report("--verdicts", self.verdicts(self.document(compile_x="PASS")))["covered"], 1)

    def test_a_verdict_does_not_stand_in_for_the_source(self):
        self.docs(symbol("T.x()", probe="Kit/Area/compile_gone"))
        report = self.report("--verdicts", self.verdicts(self.document(compile_gone="PASS")))
        self.assertEqual(report["noCompileProbe"][0]["reason"], "its compile probe Kit/Area/compile_gone is not a public probe of the tree")

    def test_documents_that_cannot_be_used(self):
        self.docs(symbol("T.x()"))
        twice = self.document(compile_x="PASS")
        twice["probes"] *= 2
        for raw, says in (
            ("{", "is not a JSON document that can be used"),
            ("[]", "an object with the array \"probes\""),
            ("{\"probes\": {}}", "an object with the array \"probes\""),
            (json.dumps({"probes": [{"id": "Kit/Area/compile_x", "result": "pass"}]}), "probes[0] has no probe id with one of the results"),
            (json.dumps({"probes": [{"id": "Kit/Area", "result": "PASS"}]}), "probes[0] has no probe id with one of the results"),
            (json.dumps({"probes": ["Kit/Area/compile_x"]}), "probes[0] has no probe id with one of the results"),
            (json.dumps(twice), "Kit/Area/compile_x has two verdicts"),
            (b"\xff\xfe", "it is not UTF-8 text"),
        ):
            with self.subTest(raw=raw):
                self.unusable("--verdicts", self.verdicts(None, raw=raw), says=says)

    def test_a_document_that_is_not_a_regular_file(self):
        self.docs(symbol("T.x()"))
        self.unusable("--verdicts", os.path.join(self.root, "nothing.json"), says="cannot be read: No such file or directory")
        self.unusable("--verdicts", self.root, says="is not a regular file")
        fifo = os.path.join(self.root, "fifo.json")
        os.mkfifo(fifo)
        self.unusable("--verdicts", fifo, says="is not a regular file")


class TrapTest(Tree):
    def test_a_trap_that_names_a_symbol_uncovers_it(self):
        self.docs(symbol("T.a()"), symbol("T.b()"))
        self.put("Sources/Kit/T.swift", "extension T {\n    public func a() {\n        nashiUnimplemented(\"T.a()\")\n    }\n}\n")
        report = self.report()
        self.assertEqual((report["current"], report["covered"], report["coverage"]), (2, 1, "50.0"))
        self.assertEqual(report["noCompileProbe"], [])
        self.assertEqual([(item["name"], item["calls"]) for item in report["traps"]], [("T.a()", [{"file": "Sources/Kit/T.swift", "line": 3}])])
        self.assertEqual(report["areas"]["Kit/Area"]["traps"], 1)
        self.assertIs(report["complete"], False)
        text = self.tool().stdout
        self.assertIn("Unimplemented traps (1):\n  Kit/Area: T.a() [method]: Sources/Kit/T.swift:3\n", text)

    def test_the_macro_of_the_objective_c_sources_is_a_trap(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/Deep/T.m", "- (void)a {\n    NASHI_UNIMPLEMENTED( \"T.a()\" );\n}\n")
        report = self.report()
        self.assertEqual(report["covered"], 0)
        self.assertEqual(report["traps"][0]["calls"], [{"file": "Sources/Kit/Deep/T.m", "line": 2}])

    def test_a_trap_in_the_sources_of_another_module_counts_by_its_name(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Other/T.swift", "func a() { nashiUnimplemented(\"T.a()\") }\nfunc b() { nashiUnimplemented(\"X.b()\") }\nlet f = nashiUnimplemented\n")
        report = self.report()
        self.assertEqual(report["covered"], 0)
        self.assertEqual(report["traps"][0]["calls"], [{"file": "Sources/Other/T.swift", "line": 1}])
        self.assertEqual(report["otherTraps"], [])
        self.assertEqual(report["mentions"], [])

    def test_overloads_that_share_the_name_are_all_trapped(self):
        self.docs(symbol("T.a()", declaration="func a() -> Int"), symbol("T.a()", declaration="func a() -> String"), symbol("T.b()"))
        self.put("Sources/Kit/T.swift", "func a() -> Int { nashiUnimplemented(\"T.a()\") }\n")
        report = self.report()
        self.assertEqual((report["covered"], len(report["traps"])), (1, 2))

    def test_every_call_that_names_the_symbol_is_given(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/A.swift", "\n\nfunc a() { nashiUnimplemented(\n    \"T.a()\") }\n")
        self.put("Sources/Kit/B.swift", "func a() { nashiUnimplemented(\"T.a()\", file: f) }\n")
        self.assertEqual(self.report()["traps"][0]["calls"], [{"file": "Sources/Kit/A.swift", "line": 3}, {"file": "Sources/Kit/B.swift", "line": 1}])

    def test_a_trap_of_the_module_that_names_no_symbol_is_listed_and_not_complete(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/T.swift", "func b() { nashiUnimplemented(\"T.b()\") }\n")
        report = self.report()
        self.assertEqual((report["covered"], report["traps"]), (1, []))
        self.assertEqual(report["otherTraps"], [{"file": "Sources/Kit/T.swift", "line": 1, "name": "T.b()"}])
        self.assertIs(report["complete"], False)
        self.assertIn("Traps in Sources/Kit whose text is no symbol of api-docs/Kit.json (1):\n  Sources/Kit/T.swift:1: \"T.b()\"\n", self.tool().stdout)

    def test_a_use_of_the_word_that_is_not_a_call_with_a_literal_is_a_mention(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/T.swift", "// calls nashiUnimplemented when asked\nfunc a(n: String) { nashiUnimplemented(n) }\n"
                                        "#define NASHI_UNIMPLEMENTED(api) f(api)\nlet m = nashiUnimplementedMessage(\"T.a()\")\nlet k = my_nashiUnimplemented(\"T.a()\")\n")
        report = self.report()
        self.assertEqual((report["covered"], report["traps"], report["otherTraps"]), (1, [], []))
        self.assertEqual(report["mentions"], [{"file": "Sources/Kit/T.swift", "line": line} for line in (1, 2, 3)])
        self.assertIn("Other mentions of the trap in Sources/Kit, not attributed (3):\n  Sources/Kit/T.swift:1\n", self.tool().stdout)

    def test_a_mention_in_the_module_makes_it_not_complete(self):
        for source in ("public func a() { nashiUnimplemented(#function) }\n", "public func a() { nashiUnimplemented(#\"T.a()\"#) }\n",
                       "- (void)a { NASHI_UNIMPLEMENTED(@\"T.a()\"); }\n", "public func a(n: String) { nashiUnimplemented(n) }\n"):
            with self.subTest(source=source):
                self.docs(symbol("T.a()"))
                self.put("Sources/Kit/T.swift", source)
                report = self.report()
                self.assertEqual((report["traps"], report["otherTraps"]), ([], []))
                self.assertEqual(report["mentions"], [{"file": "Sources/Kit/T.swift", "line": 1}])
                self.assertIs(report["complete"], False)
                self.assertEqual(self.tool("--complete").returncode, 1)
                self.assertIs(self.report("--complete", status=1)["complete"], False)
        self.put("Sources/Kit/T.swift", "public func a() {}\n")
        self.assertIs(self.report("--complete")["complete"], True)

    def test_a_tree_without_sources_has_no_trap(self):
        os.rmdir(os.path.join(self.root, "Sources", "Kit"))
        os.rmdir(os.path.join(self.root, "Sources"))
        self.docs(symbol("T.a()"))
        report = self.report()
        self.assertEqual((report["covered"], report["traps"]), (1, []))

    def test_sources_that_are_not_regular_files_in_real_directories(self):
        self.docs(symbol("T.a()"))
        target = self.put("elsewhere/T.swift", "func a() { nashiUnimplemented(\"T.a()\") }\n")
        link = os.path.join(self.root, "Sources", "Kit", "T.swift")
        os.symlink(target, link)
        self.unusable(says="Sources/Kit/T.swift is a symbolic link")
        os.remove(link)
        os.symlink(os.path.dirname(target), os.path.join(self.root, "Sources", "Linked"))
        self.unusable(says="Sources/Linked is a symbolic link")
        os.remove(os.path.join(self.root, "Sources", "Linked"))
        os.mkfifo(link)
        self.unusable(says="Sources/Kit/T.swift is a FIFO")
        os.remove(link)
        os.rmdir(os.path.join(self.root, "Sources", "Kit"))
        os.rmdir(os.path.join(self.root, "Sources"))
        self.put("Sources", "not a directory\n")
        self.unusable(says="Sources is a regular file, not a directory")

    def test_hidden_files_and_files_that_are_not_text_are_read(self):
        self.docs(symbol("T.a()"), symbol("T.b()"))
        self.put("Sources/Kit/.hidden/.T.swift", "func a() { nashiUnimplemented(\"T.a()\") }\n")
        self.put("Sources/Kit/blob.bin", b"\xff\x00\nNASHI_UNIMPLEMENTED(\"T.b()\")\xfe")
        report = self.report()
        self.assertEqual(report["covered"], 0)
        self.assertEqual([item["calls"][0] for item in report["traps"]],
                         [{"file": "Sources/Kit/.hidden/.T.swift", "line": 1}, {"file": "Sources/Kit/blob.bin", "line": 2}])


class ProbeCountTest(Tree):
    def few(self, *arguments):
        return {item["name"]: item["probes"] for item in self.report(*arguments)["fewProbes"]}

    def test_a_member_named_in_fewer_than_three_probes_is_listed_with_the_count(self):
        self.docs(symbol("T.two()"), symbol("T.three()"), symbol("T.none()"))
        self.probes("    T().two()\n    T().three()", 2)
        self.probe("Kit/Other/third", "    _ = T().three")
        self.assertEqual(self.few(), {"T.two()": 2, "T.none()": 0})
        report = self.report()
        self.assertEqual(report["areas"]["Kit/Area"]["fewProbes"], 2)
        self.assertEqual((report["covered"], report["complete"]), (3, True))
        text = self.tool().stdout
        self.assertIn("Fewer than 3 probes, counted as the docstring of tools/api-coverage says (2):\n"
                      "  Kit/Area: T.two() [method]: at most 2\n  Kit/Area: T.none() [method]: at most 0\n", text)

    def test_one_probe_counts_once_however_often_it_names_the_member(self):
        self.docs(symbol("T.a()"))
        self.probes("    T().a()\n    T().a()\n    T().a()", 1)
        self.assertEqual(self.few(), {"T.a()": 1})

    def test_the_name_counts_as_a_whole_word_only(self):
        self.docs(symbol("P.map(_:)"), symbol("T.value", kind="property"))
        self.probes("    p.mapError { $0 }.tryMap { $0 }.map2()\n    _ = t.values + t.currentValue + t.value_", 3)
        self.assertEqual(self.few(), {"P.map(_:)": 0, "T.value": 0})
        self.probes("    p.map{ $0 }\n    _ = t.value", 3, stem="named")
        self.assertEqual(self.few(), {})

    def test_the_compile_probes_api_docs_names_are_not_counted(self):
        self.docs(symbol("T.a()"), symbol("T.b()", probe="Kit/Area/compile_b"))
        self.probe("Kit/Area/compile_x", "    _ = T.a")
        self.probe("Kit/Area/compile_b", "    _ = T.a")
        self.probes("    T().a()", 1)
        self.assertEqual(self.few()["T.a()"], 1)
        self.probe("Kit/Area/compile_unnamed", "    _ = T.a")
        self.probes("    T().a()", 1, stem="more")
        self.assertNotIn("T.a()", self.few())

    def test_probes_of_another_module_and_of_the_holdout_are_not_counted(self):
        self.docs(symbol("T.a()"))
        for index in range(3):
            self.probe("Else/Area/p%d" % index, "    T().a()")
            self.probe("Kit/Area/h%d" % index, "    T().a()", kind="holdout")
        self.assertEqual(self.few(), {"T.a()": 0})

    def test_an_initializer_counts_by_its_type_or_the_word_init(self):
        self.docs(symbol("Outer.Thing.init(a:)", kind="init"), symbol("Lone.init()", kind="init"))
        self.probe("Kit/Area/b0", "    _ = Outer.Thing(a: 1)")
        self.probe("Kit/Area/b1", "    let t: Outer.Thing = .init(a: 1)")
        self.probe("Kit/Area/b2", "    let u: U = .init(a: 1)")
        self.probe("Kit/Area/b3", "    _ = Outer.Things(a: 1) + initial")
        self.assertEqual(self.few(), {"Lone.init()": 2})
        os.remove(os.path.join(self.root, "conformance", "probes", "Kit", "Area", "b2.swift"))
        self.assertEqual(self.few(), {"Outer.Thing.init(a:)": 2, "Lone.init()": 1})

    def test_an_operator_counts_by_its_spelling(self):
        self.docs(symbol("T.==(_:_:)", kind="operator"), symbol("T.*=(_:_:)", kind="operator"), symbol("T.Stride...<(_:_:)", kind="operator"))
        self.probes("    _ = a == b\n    c *= 2", 2)
        self.probe("Kit/Area/third", "    _ = a == b")
        self.assertEqual(self.few(), {"T.*=(_:_:)": 2, "T.Stride...<(_:_:)": 0})

    def test_what_code_uses_without_naming_it_is_not_counted_and_the_number_is_given(self):
        self.docs(symbol("T", kind="struct"), symbol("K", kind="class"), symbol("E", kind="enum"), symbol("P", kind="protocol"),
                  symbol("T:P", kind="conformance"), symbol("T.Output", kind="typealias"), symbol("P.Failure", kind="associatedtype"),
                  symbol("T.receive(subscriber:)", requirementOf="P"), symbol("T.description", kind="property", requirementOf="CustomStringConvertible"),
                  symbol("T.subscript(_:)", kind="subscript"), symbol("W.projectedValue", kind="property"), symbol("W.wrappedValue", kind="property"),
                  symbol("F.callAsFunction()"),
                  symbol("T.odd name()"), symbol("T.thing", kind="macro"), symbol("init()", kind="init"), symbol("T.make()", kind="init"),
                  symbol("T.plus(_:_:)", kind="operator"),
                  symbol("E.finished", kind="case"), symbol("globalFunction(_:)", kind="function"))
        report = self.report()
        self.assertEqual(report["notCounted"], {"unnamed": 7, "requirement": 2, "implicit": 4, "unread": 5})
        self.assertEqual({item["name"] for item in report["fewProbes"]}, {"E.finished", "globalFunction(_:)"})
        text = self.tool().stdout
        self.assertIn("Probes not counted (18):\n  7: a type, protocol,", text)
        self.assertIn("\n  5: a name or kind this tool cannot read\n", text)

    def test_a_reason_without_symbols_is_not_printed(self):
        self.docs(symbol("T.a()"))
        self.assertTrue(self.tool().stdout.endswith("\nProbes not counted (0):\n"))

    def test_a_probe_that_is_not_utf8(self):
        self.docs(symbol("T.a()"))
        self.put("conformance/probes/Kit/Area/bad.swift", b"\xff\xfe")
        self.unusable(says="conformance/probes/Kit/Area/bad.swift cannot be read: it is not UTF-8 text")


class InputTest(Tree):
    def test_no_api_docs_file(self):
        self.unusable(says="api-docs/Kit.json does not exist")

    def test_an_api_docs_file_that_is_not_a_regular_file(self):
        target = self.docs(symbol("T.a()"), module="Real")
        os.symlink(target, os.path.join(self.root, "api-docs", "Kit.json"))
        self.unusable(says="api-docs/Kit.json cannot be read: it is a symbolic link, not a regular file")
        os.remove(os.path.join(self.root, "api-docs", "Kit.json"))
        os.mkdir(os.path.join(self.root, "api-docs", "Kit.json"))
        self.unusable(says="api-docs/Kit.json cannot be read: it is a directory, not a regular file")
        os.rmdir(os.path.join(self.root, "api-docs", "Kit.json"))
        os.mkfifo(os.path.join(self.root, "api-docs", "Kit.json"))
        self.unusable(says="api-docs/Kit.json cannot be read: it is a FIFO, not a regular file")

    def test_another_spelling_of_the_file_name(self):
        self.docs(symbol("T.a()"))
        self.put("api-docs/kit.json", "{}")
        self.unusable(says="kit.json differs only in letter case from Kit.json")
        os.remove(os.path.join(self.root, "api-docs", "Kit.json"))
        self.unusable(says="kit.json differs only in letter case from Kit.json")

    def test_documents_that_are_not_what_the_tool_reads(self):
        good = symbol("T.a()")
        for raw, says in (
            ("", "is not a JSON document that can be used"),
            ("{\"module\": \"Kit\", \"symbols\": [], \"symbols\": []}", "is not a JSON document that can be used"),
            (b"\xff", "it is not UTF-8 text"),
            ("[]", "must be an object with \"module\": \"Kit\""),
            (json.dumps({"module": "Other", "symbols": []}), "must be an object with \"module\": \"Kit\""),
            (json.dumps({"module": "Kit", "symbols": {}}), "must be an object with \"module\": \"Kit\""),
            (json.dumps({"module": "Kit"}), "must be an object with \"module\": \"Kit\""),
            (json.dumps({"module": "Kit", "symbols": [good, "T.b()"]}), "symbols[1] is not an object"),
        ):
            with self.subTest(raw=raw):
                self.docs(raw=raw)
                self.unusable(says=says)

    def test_entries_that_are_malformed(self):
        def without(key):
            entry = symbol("T.a()")
            del entry[key]
            return entry
        for entry, says in (
            (without("name"), "symbols[1] has no \"name\" that is a string"),
            (symbol(""), "symbols[1] has no \"name\" that is a string"),
            (symbol("T.a()", kind=7), "symbols[1] has no \"kind\" that is a string"),
            (without("area"), "symbols[1] has no \"area\" that is a string"),
            (without("deprecated"), "symbols[1] (T.a()): \"deprecated\" must be true or false"),
            (symbol("T.a()", deprecated="false"), "\"deprecated\" must be true or false"),
            (symbol("T.a()", deprecated=0), "\"deprecated\" must be true or false"),
            (symbol("T.a()", deprecated=None), "\"deprecated\" must be true or false"),
            (without("availability"), "\"availability\" must be an object"),
            (symbol("T.a()", availability=["iOS"]), "\"availability\" must be an object"),
            (symbol("T.a()", availability={"iOS": 13}), "\"availability.iOS\" must be a version or null"),
            (symbol("T.a()", availability={"iOS": "13.0 beta"}), "\"availability.iOS\" must be a version or null"),
            (symbol("T.a()", availability={"iOS": ""}), "\"availability.iOS\" must be a version or null"),
            (symbol("T.a()", availability={"iOS": False}), "\"availability.iOS\" must be a version or null"),
            (symbol("T.a()", probe="compile_x"), "\"compileProbe\" must be a probe id or null"),
            (symbol("T.a()", probe="Kit/Area/compile_x\n"), "\"compileProbe\" must be a probe id or null"),
            (symbol("T.a()", probe=["Kit/Area/compile_x"]), "\"compileProbe\" must be a probe id or null"),
            (symbol("T.a()", area="Other/Area"), "\"area\" must be Kit/<Area>"),
            (symbol("T.a()", area="Kit"), "\"area\" must be Kit/<Area>"),
            (symbol("T.a()", requirementOf=True), "\"requirementOf\" must be a string"),
            (symbol("T.a()", declaration=3), "\"declaration\" must be a string"),
            (symbol("T.a()", where=None), "\"where\" must be a string"),
        ):
            with self.subTest(says=says, entry=entry):
                self.docs(symbol("T.first()"), entry)
                self.unusable(says=says)

    def test_an_entry_that_is_there_twice(self):
        self.docs(symbol("T.a()"), symbol("T.b()"), symbol("T.a()"))
        self.unusable(says="symbols[2] (T.a()) is there twice with the same kind, declaration, and where clause")
        self.docs(symbol("T.a()"), symbol("T.a()", where="S : P"), symbol("T.a()", kind="property"), symbol("T.a()", declaration="other"))
        self.assertEqual(self.report()["current"], 4)

    def test_no_record_of_passing_probes(self):
        self.docs(symbol("T.a()"))
        os.remove(os.path.join(self.root, "conformance", "PASSING.txt"))
        self.unusable(says="conformance/PASSING.txt does not exist")

    def test_a_list_of_passing_probes_that_cannot_be_used(self):
        self.docs(symbol("T.a()"))
        self.put("conformance/PASSING.txt", "Kit/Area/compile_x\nKit/Area/compile_x\n")
        self.unusable(says="conformance/PASSING.txt:2: 'Kit/Area/compile_x' is listed twice")
        self.put("conformance/PASSING.txt", "compile_x\n")
        self.unusable(says="conformance/PASSING.txt:1: 'compile_x' is not a probe id")
        os.remove(os.path.join(self.root, "conformance", "PASSING.txt"))
        os.mkfifo(os.path.join(self.root, "conformance", "PASSING.txt"))
        self.unusable(says="conformance/PASSING.txt cannot be read: it is a FIFO, not a regular file")

    def test_a_probe_tree_that_cannot_be_judged(self):
        self.docs(symbol("T.a()"))
        target = self.put("elsewhere.swift", BODY % "")
        link = os.path.join(self.root, "conformance", "probes", "Kit", "Area", "linked.swift")
        os.symlink(target, link)
        self.unusable(says="conformance/probes/Kit/Area/linked.swift is a symbolic link")
        os.remove(link)
        self.put("conformance/probes/Kit/stray.swift", BODY % "")
        self.unusable(says="conformance/probes/Kit/stray.swift is not at <Module>/<Area>/<name>.swift")
        os.remove(os.path.join(self.root, "conformance", "probes", "Kit", "stray.swift"))
        self.put("conformance/probes/Kit/Area/COMPILE_X.swift", BODY % "")
        self.unusable(says="differ only in case")

    def test_a_tree_without_public_probes(self):
        self.docs(symbol("T.a()"))
        os.rename(os.path.join(self.root, "conformance", "probes"), os.path.join(self.root, "conformance", "moved"))
        self.unusable(says="conformance/probes is missing")
        os.rename(os.path.join(self.root, "conformance"), os.path.join(self.root, "moved"))
        self.unusable(says="has no conformance directory")
        os.symlink(os.path.join(self.root, "moved"), os.path.join(self.root, "conformance"))
        self.unusable(says="conformance is a symbolic link")

    def test_other_spellings_of_the_names_that_are_read(self):
        self.docs(symbol("T.a()"))
        self.put("conformance/passing.txt", "")
        self.unusable(says="passing.txt differs only in letter case from PASSING.txt")
        os.remove(os.path.join(self.root, "conformance", "passing.txt"))
        os.mkdir(os.path.join(self.root, "conformance", "Probes"))
        self.unusable(says="Probes differs only in letter case from probes")

    def test_a_root_that_is_no_directory(self):
        done = subprocess.run([sys.executable, TOOL, "Kit", "--root", os.path.join(self.root, "nothing")], capture_output=True, text=True, timeout=TIMEOUT)
        self.assertEqual((done.returncode, done.stdout), (3, ""))
        self.assertIn("is not a directory", done.stderr)


class CommandLineTest(Tree):
    def test_wrong_command_lines(self):
        self.docs(symbol("T.a()"))
        for arguments in ([], ["Kit", "Kit"], ["Kit/Area"], ["../Kit"], ["9Kit"], ["Kit\n"], ["Kit", "--unknown"], ["Kit", "--verdicts"], ["Kit", "--verd", "x"], ["--json"]):
            with self.subTest(arguments=arguments):
                done = subprocess.run([sys.executable, TOOL, "--root", self.root] + arguments, capture_output=True, text=True, timeout=TIMEOUT)
                self.assertEqual(done.returncode, 2, done.stdout + done.stderr)
                self.assertEqual(done.stdout, "")
                self.assertTrue(done.stderr.startswith("api-coverage: "), done.stderr)

    def test_complete_fails_a_module_that_is_not(self):
        self.docs(symbol("T.a()"))
        done = self.tool("--complete")
        self.assertEqual(done.returncode, 0, done.stderr)
        plain = self.tool()
        self.assertEqual(done.stdout, plain.stdout)
        self.docs(symbol("T.a()"), symbol("T.b()", probe=None))
        self.assertEqual(self.tool().returncode, 0)
        done = self.tool("--complete")
        self.assertEqual(done.returncode, 1)
        self.assertEqual(done.stdout, self.tool().stdout)
        self.assertIs(self.report("--complete", status=1)["complete"], False)

    def test_complete_fails_on_a_trap(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/T.swift", "func a() { nashiUnimplemented(\"T.a()\") }\n")
        self.assertEqual(self.tool("--complete").returncode, 1)
        self.put("Sources/Kit/T.swift", "func z() { nashiUnimplemented(\"T.z()\") }\n")
        self.assertEqual(self.report()["covered"], 1)
        self.assertEqual(self.tool("--complete").returncode, 1)
        self.put("Sources/Kit/T.swift", "func a() {}\n")
        self.assertEqual(self.tool("--complete").returncode, 0)

    def test_complete_does_not_ask_for_three_probes(self):
        self.docs(symbol("T.a()"))
        self.assertEqual(len(self.report("--complete")["fewProbes"]), 1)

    def test_the_json_document_has_the_keys_the_docstring_names(self):
        self.docs(symbol("T.a()"))
        report = self.report()
        self.assertEqual(sorted(report), sorted(["version", "module", "verdicts", "symbols", "current", "covered", "coverage", "availabilityNotStated", "laterThanOracle",
                                                 "noCompileProbe", "traps", "otherTraps", "mentions", "fewProbes", "notCounted", "areas", "complete"]))
        self.assertEqual((report["version"], report["module"], report["verdicts"]), (1, "Kit", "conformance/PASSING.txt"))
        with open(TOOL) as f:
            docstring = f.read().split('"""')[1]
        for key in report:
            self.assertIn("`%s`" % key, docstring)

    def test_nothing_is_written(self):
        self.docs(symbol("T.a()"))

        def listing():
            return sorted((path, tuple(sorted(names))) for path, _, names in os.walk(self.root))
        before = listing()
        self.tool()
        self.assertEqual(listing(), before)


class StatusTest(Tree):
    """Each failure has the status the docstring gives it and no other
    (.claude/agents/nashi-implementer.md R54)."""

    def test_the_docstring_gives_each_status_one_meaning(self):
        with open(TOOL) as f:
            docstring = f.read().split('"""')[1]
        statuses = docstring.split("Exit status:")[1]
        for status in ("0 the report", "1 with --complete", "2 a wrong", "3 an input", "4 standard", "5 the tool"):
            self.assertEqual(statuses.count(status), 1, status)

    def test_a_name_that_is_not_text_is_a_malformed_input_with_and_without_json(self):
        for key in ("name", "kind", "declaration", "where", "requirementOf"):
            with self.subTest(key=key):
                entry = symbol("T.a()", where="X == Y", requirementOf="P")
                entry[key] += "\ud800"
                self.docs(entry)
                said = self.unusable(says="api-docs/Kit.json: symbols[0]")
                self.assertIn("\"%s\" holds half of a surrogate pair" % key, said)
                self.assertNotIn("internal error", said)
                self.assertEqual(self.unusable("--json", says="api-docs/Kit.json: symbols[0]"), said)
        self.docs(symbol("T.\U0001F600()"))
        self.assertEqual(self.tool().returncode, 0)

    @unittest.skipIf(os.geteuid() == 0, "the superuser reads every directory")
    def test_inputs_that_may_not_be_read_are_unusable_inputs(self):
        self.docs(symbol("T.a()"))
        self.put("Sources/Kit/Inner/T.swift", "func a() {}\n")
        self.probe("Kit/Area/behavior")
        for path in ("conformance", "conformance/probes", "conformance/probes/Kit", "conformance/probes/Kit/Area", "conformance/probes/Kit/Area/behavior.swift",
                     "conformance/PASSING.txt", "api-docs", "api-docs/Kit.json", "Sources", "Sources/Kit", "Sources/Kit/Inner", "Sources/Kit/Inner/T.swift"):
            with self.subTest(path=path):
                full = os.path.join(self.root, path)
                mode = os.stat(full).st_mode
                os.chmod(full, 0)
                try:
                    said = self.unusable(says="Permission denied")
                finally:
                    os.chmod(full, mode)
                self.assertNotIn("internal error", said)
                self.assertNotIn(self.root, said)
                self.assertIn(path.split("/")[0], said)
        self.assertEqual(self.tool().returncode, 0)

    def test_a_report_that_cannot_be_written_has_its_own_status(self):
        self.docs(symbol("T.a()"), symbol("T.b()", probe=None))
        for arguments in ([], ["--json"], ["--complete"], ["--json", "--complete"]):
            with self.subTest(arguments=arguments):
                with open("/dev/full", "wb") as full:
                    done = subprocess.run([sys.executable, TOOL, "Kit", "--root", self.root] + arguments, stdin=subprocess.DEVNULL, stdout=full,
                                          stderr=subprocess.PIPE, text=True, timeout=TIMEOUT)
                self.assertEqual(done.returncode, 4, done.stderr)
                self.assertEqual(done.stderr, "api-coverage: standard output cannot be written: No space left on device\n")

    def test_a_reader_that_left_has_the_status_of_a_report_not_written(self):
        self.docs(*(symbol("T.member%d()" % index, probe=None) for index in range(4000)))
        for arguments in ([], ["--json"]):
            with self.subTest(arguments=arguments):
                reading, writing = os.pipe()
                os.close(reading)
                try:
                    done = subprocess.run([sys.executable, TOOL, "Kit", "--root", self.root] + arguments, stdin=subprocess.DEVNULL, stdout=writing,
                                          stderr=subprocess.PIPE, text=True, timeout=TIMEOUT)
                finally:
                    os.close(writing)
                self.assertEqual(done.returncode, 4, done.stderr)
                self.assertEqual(done.stderr, "api-coverage: standard output cannot be written: Broken pipe\n")

    def test_a_closed_standard_output_has_the_status_of_a_report_not_written(self):
        self.docs(symbol("T.a()"))
        done = subprocess.run([sys.executable, TOOL, "Kit", "--root", self.root], stdin=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True,
                              timeout=TIMEOUT, preexec_fn=lambda: os.close(1))
        self.assertEqual(done.returncode, 4, done.stderr)
        self.assertTrue(done.stderr.startswith("api-coverage: standard output cannot be written: "), done.stderr)
        self.assertEqual(len(done.stderr.splitlines()), 1)

    def test_help_that_cannot_be_written_has_that_status_too(self):
        with open("/dev/full", "wb") as full:
            done = subprocess.run([sys.executable, TOOL, "--help"], stdin=subprocess.DEVNULL, stdout=full, stderr=subprocess.PIPE, text=True, timeout=TIMEOUT)
        self.assertEqual(done.returncode, 4, done.stderr)
        self.assertEqual(done.stderr, "api-coverage: standard output cannot be written: No space left on device\n")
        done = subprocess.run([sys.executable, TOOL, "--help"], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=TIMEOUT)
        self.assertEqual((done.returncode, done.stderr), (0, ""))
        self.assertIn("--complete", done.stdout)

    def test_a_verdicts_path_that_is_not_utf8_is_printed_as_given(self):
        self.docs(symbol("T.a()"))
        path = os.path.join(os.fsencode(self.root), b"v\xff.json")
        with open(path, "w") as f:
            json.dump({"probes": [{"id": "Kit/Area/compile_x", "result": "PASS"}]}, f)
        for arguments in ([], [b"--json"]):
            with self.subTest(arguments=arguments):
                done = subprocess.run([sys.executable, TOOL, "Kit", "--root", self.root, b"--verdicts", path] + arguments, stdin=subprocess.DEVNULL,
                                      capture_output=True, timeout=TIMEOUT)
                self.assertEqual((done.returncode, done.stderr), (0, b""))
                self.assertIn(b"100.0", done.stdout)
        self.assertIn(b"Linux verdicts: " + path + b"\n", subprocess.run([sys.executable, TOOL, "Kit", "--root", self.root, b"--verdicts", path],
                                                                         capture_output=True, timeout=TIMEOUT).stdout)

    def test_a_failure_of_the_tool_itself_has_its_own_status(self):
        self.docs(symbol("T.a()"))
        done = subprocess.run([sys.executable, "-c", "import sys\nsys.argv = [%r, 'Kit', '--root', %r, '--json']\nimport runpy\n"
                               "import json\njson.dumps = lambda *a, **k: (_ for _ in ()).throw(RuntimeError('the machinery broke'))\n"
                               "runpy.run_path(%r, run_name='__main__')\n" % (TOOL, self.root, TOOL)],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=TIMEOUT)
        self.assertEqual(done.returncode, 5, done.stdout + done.stderr)
        self.assertEqual(done.stdout, "")
        self.assertEqual(done.stderr, "api-coverage: internal error: RuntimeError: the machinery broke\n")


class RealTreeTest(unittest.TestCase):
    """The tool reads this repository: every api-docs file as the spec authors write it."""

    def test_every_module_of_api_docs_is_reported(self):
        modules = sorted(name[:-5] for name in os.listdir(os.path.join(REPO, "api-docs")) if name.endswith(".json"))
        self.assertIn("Combine", modules)
        self.assertTrue({"CoreText", "SwiftUI", "SwiftData", "UserNotifications"}.issubset(modules))
        for module in modules:
            with self.subTest(module=module):
                done = subprocess.run([sys.executable, TOOL, module, "--json"], capture_output=True, text=True, timeout=TIMEOUT)
                self.assertEqual(done.returncode, 0, done.stderr)
                report = json.loads(done.stdout)
                if module in {"UIKit", "CoreText", "SwiftUI", "SwiftData", "UserNotifications"} and report["symbols"] == 0:
                    self.assertEqual(report["current"], 0)
                else:
                    self.assertGreater(report["current"], 0)
                self.assertLessEqual(report["covered"], report["current"])
                self.assertLessEqual(report["current"], report["symbols"])
                self.assertEqual(sum(area["current"] for area in report["areas"].values()), report["current"])
                self.assertEqual(sum(area["covered"] for area in report["areas"].values()), report["covered"])
                uncovered = {(item["name"], item["kind"], item.get("declaration"), item.get("where")) for item in report["noCompileProbe"] + report["traps"]}
                self.assertEqual(len(uncovered), report["current"] - report["covered"])


del Tree  # a base class only: it has no tests of its own to load


if __name__ == "__main__":
    unittest.main()
