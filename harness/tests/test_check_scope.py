#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of what `make check` runs for a change: tools/check-scope, which decides it from paths,
and the Makefile, which runs what was decided. Run by `make check`.

Three things are held:
- for each kind of path, the groups and the modules selected, with the cases in which the naive
  answer (the path's own tests, the module's own probes) would let a broken judge through: a
  module that depends on the changed one, a runtime every module links, a list every module is
  judged against, a tool another group's tests read;
- a path no rule covers, a judge, and every state in which the paths cannot be told select
  everything, and a failure to decide is no scope;
- the Makefile runs exactly the steps of the groups it was told, every step in the full run, and
  nothing when the scope is not given.

The targets of a package are read by the real `swift package dump-package`, as the tool reads them.
"""
import importlib.machinery
import importlib.util
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
TOOL = os.path.join(REPO, "tools", "check-scope")
MAKEFILE = os.path.join(REPO, "Makefile")
GROUPS = ["harness", "toolchain", "apps", "swift"]
STAGE = "conformance/ProbeKit/Linux/Stage"


def load():
    loader = importlib.machinery.SourceFileLoader("check_scope", TOOL)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("check_scope", loader))
    loader.exec_module(module)
    return module


scope = load()

# A package as the fixture of these tests declares it: the stage is built from Base, Mid (which
# uses Base), Top (which uses Mid), Lone, and Runtime; Aside and its tool are built beside it.
MANIFEST = """// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Fixture",
    targets: [
        .target(name: "Runtime"),
        .target(name: "Base", dependencies: ["Runtime"]),
        .target(name: "Mid", dependencies: ["Base"]),
        .target(name: "Top", dependencies: [.target(name: "Mid")]),
        .target(name: "Lone", dependencies: ["Runtime"]),
        .testTarget(name: "BaseTests", dependencies: ["Base"]),
        .target(name: "Kit", path: "conformance/ProbeKit/Sources"),
        .target(name: "Stage", dependencies: ["Kit", "Runtime", "Top", "Lone"], path: "conformance/ProbeKit/Linux/Stage"),
        .executableTarget(name: "Host", dependencies: ["Stage"], path: "conformance/ProbeKit/Linux/Host"),
        .target(name: "Aside", path: "tools/aside/Sources/Aside"),
        .executableTarget(name: "aside", dependencies: ["Aside"], path: "tools/aside/Sources/aside"),
    ]
)
"""
TARGET_DIRECTORIES = ("Sources/Runtime", "Sources/Base", "Sources/Mid", "Sources/Top", "Sources/Lone", "Tests/BaseTests", "conformance/ProbeKit/Sources",
                      STAGE, "conformance/ProbeKit/Linux/Host", "tools/aside/Sources/Aside", "tools/aside/Sources/aside")
# The modules that have probes. Runtime has none: no probe is written against it.
PROBED = ("Base", "Mid", "Top", "Lone", "Given")


# The pinned toolchain, for a test that gives its commands another home directory.
TOOLCHAINS = os.environ.get("NASHI_TOOLCHAIN_DIR") or os.path.join(os.path.expanduser("~"), ".local", "toolchains")


def git_environment(home):
    env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_") and name not in ("NASHI_CHECK_FULL", "FULL", "NASHI_CHECK_SERIAL", "MAKEFLAGS", "MFLAGS", "MAKELEVEL")}
    env.update(HOME=home, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
               GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid", GIT_CEILING_DIRECTORIES=os.path.dirname(home),
               NASHI_TOOLCHAIN_DIR=TOOLCHAINS)
    return env


class Fixture(unittest.TestCase):
    """A tree with the fixture's package and probes. `self.package` is read once, by SwiftPM."""

    package = None

    @classmethod
    def setUpClass(cls):
        cls.shared = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.shared.cleanup)
        cls.root = os.path.join(os.path.realpath(cls.shared.name), "tree")
        cls.fill(cls.root)
        if Fixture.package is None:
            Fixture.package = scope.Package(cls.root)

    @staticmethod
    def fill(root):
        for directory in TARGET_DIRECTORIES:
            os.makedirs(os.path.join(root, directory))
            name = "main.swift" if directory.endswith(("Host", "aside")) else "File.swift"
            with open(os.path.join(root, directory, name), "w") as f:
                f.write("// SPDX-License-Identifier: Apache-2.0\n")
        for module in PROBED:
            os.makedirs(os.path.join(root, "conformance", "probes", module, "Area"))
        with open(os.path.join(root, "Package.swift"), "w") as f:
            f.write(MANIFEST)

    def decide(self, *paths):
        asked = []
        decided = scope.decide(self.root, list(paths), package=lambda: asked.append(1) or Fixture.package)
        decided.asked = len(asked)
        return decided

    def assertScope(self, paths, groups, conform):
        decided = self.decide(*paths)
        self.assertFalse(decided.full, decided.reasons)
        self.assertEqual((sorted(decided.groups), decided.conform()), (sorted(groups), conform), paths)
        return decided

    def assertFull(self, paths, reason):
        decided = self.decide(*paths)
        self.assertTrue(decided.full, paths)
        self.assertEqual(decided.words(), ["full"])
        self.assertEqual(decided.conform(), "*")
        self.assertEqual(decided.document()["groups"], GROUPS)
        self.assertIn(reason, " | ".join(decided.reasons))
        return decided


class Rules(Fixture):
    # ---- the package: builds and conformance by module ----

    def test_a_source_of_a_module_reaches_its_probes_and_those_of_every_module_that_depends_on_it(self):
        self.assertScope(["Sources/Top/File.swift"], ["swift"], ["Top"])
        # Naively Mid's probes alone; Top is built on Mid and its probes run Mid's code.
        self.assertScope(["Sources/Mid/File.swift"], ["swift"], ["Mid", "Top"])
        # Through two steps.
        self.assertScope(["Sources/Base/Deep/Nested.swift"], ["swift"], ["Base", "Mid", "Top"])
        self.assertScope(["Sources/Lone/File.swift"], ["swift"], ["Lone"])
        self.assertScope(["Sources/Lone/File.swift", "Sources/Top/File.swift"], ["swift"], ["Lone", "Top"])

    def test_a_module_that_only_uses_the_changed_one_s_dependencies_is_not_reached(self):
        decided = self.assertScope(["Sources/Mid/File.swift"], ["swift"], ["Mid", "Top"])
        self.assertNotIn("Base", decided.modules)
        self.assertNotIn("Lone", decided.modules)

    def test_a_target_without_probes_of_its_own_reaches_the_probes_of_every_module(self):
        # Runtime is linked into every module and into the host: no module's probes are its own.
        decided = self.assertScope(["Sources/Runtime/File.swift"], ["swift"], "*")
        self.assertEqual(decided.words(), ["lint", "swift", "conform=*"])

    def test_a_target_the_stage_is_not_built_from_reaches_the_build_and_no_probe(self):
        self.assertScope(["tools/aside/Sources/Aside/File.swift"], ["swift", "harness"], None)
        self.assertScope(["Tests/BaseTests/File.swift"], ["swift"], None)

    def test_a_path_below_sources_or_tests_that_lies_in_no_target_selects_everything(self):
        for path in ("Sources/Unknown/File.swift", "Sources/File.swift", "Tests/Other/File.swift", "Sources/BaseExtra/File.swift", "Sources/base/File.swift"):
            with self.subTest(path=path):
                self.assertFull([path], "%s lies in no target of Package.swift" % path)

    def test_the_manifest_and_the_stage_select_everything(self):
        for path in ("Package.swift", "Package.resolved", STAGE + "/Stage.swift", "conformance/ProbeKit/Sources/Recorder.swift",
                     "conformance/ProbeKit/Linux/Host/main.swift"):
            with self.subTest(path=path):
                self.assertFull([path], path + " is a judge")

    # ---- probes and what they are judged against ----

    def test_a_probe_or_a_golden_reaches_the_probes_of_its_module(self):
        for path in ("conformance/probes/Mid/Area/one.swift", "conformance/holdout/Mid/Area/one.swift", "conformance/goldens/Mid/Area/one.json",
                     "conformance/goldens/_holdout/Mid/Area/one.json"):
            with self.subTest(path=path):
                decided = self.assertScope([path], [], ["Mid"])
                self.assertEqual(decided.words(), ["lint", "conform=Mid"])
        # A module the toolchain provides has no target and is reached by its probes all the same.
        self.assertScope(["conformance/probes/Given/Area/one.swift"], [], ["Given"])
        self.assertScope(["conformance/probes/Given/Area/one.swift", "conformance/goldens/Top/Area/x.json"], [], ["Given", "Top"])

    def test_what_every_module_is_judged_against_reaches_the_probes_of_every_module(self):
        # Naively no probe at all: no source and no probe has changed.
        for path in ("conformance/quarantine.txt", "conformance/PASSING.txt", "conformance/goldens/_holdout/PASSING.txt", "conformance/STATUS.json"):
            with self.subTest(path=path):
                self.assertScope([path], [], "*")

    def test_the_api_docs_of_a_module_reach_what_its_sources_reach_without_the_build(self):
        self.assertScope(["api-docs/Mid.json"], [], ["Mid", "Top"])
        self.assertScope(["api-docs/Top.json"], [], ["Top"])
        # Of a runtime, and of a module the toolchain provides: the class names are read for every probe.
        self.assertScope(["api-docs/Runtime.json"], [], "*")
        self.assertScope(["api-docs/Given.json"], [], "*")
        self.assertScope(["api-docs/Aside.json"], [], "*")
        self.assertScope(["api-docs/.gitkeep"], [], None)
        self.assertFull(["api-docs/Mid.txt"], "no rule covers api-docs/Mid.txt")
        self.assertFull(["api-docs/sub/Mid.json"], "no rule covers")

    def test_other_files_of_the_conformance_tree_select_everything(self):
        for path in ("conformance/fonts/Some.ttf", "conformance/README.md", "conformance/probes/README.md", "conformance/probes/Mid",
                     "conformance/goldens/PASSING.txt", "conformance/verification/verify.py", "conformance/probes/9Mod/Area/x.swift"):
            with self.subTest(path=path):
                self.assertTrue(self.decide(path).full)

    # ---- harness, tools, toolchain: the tests that cover them ----

    def test_each_kind_of_path_selects_the_tests_that_cover_it(self):
        cases = (
            ("harness/item", ["harness"]),
            ("harness/CYCLE.md", ["harness"]),
            ("harness/git-hooks/commit-msg", ["harness"]),
            ("harness/tests/test_merge_request.py", ["harness"]),
            ("harness/usage.jsonl", ["harness"]),
            ("tools/next-work", ["harness"]),
            ("tools/api-docs-merge", ["harness"]),
            ("tools/readme-status", ["harness"]),
            ("tools/some-new-tool", ["harness"]),
            (".claude/settings.json", ["harness"]),
            (".claude/agents/nashi-reviewer.md", ["harness"]),
            (".claude/workflows/area-loop.js", ["harness"]),
            ("RULEBOOK.md", ["harness"]),
            ("CLAUDE.md", ["harness"]),
            ("PROMPT_AMENDMENTS.md", ["harness"]),
            ("harness/supervisor", ["harness"]),
            ("toolchain/build", ["toolchain"]),
            ("toolchain/patches/swift/0001-x.patch", ["toolchain"]),
            ("toolchain/acceptance/run", ["toolchain"]),
            ("toolchain/PINS.json", ["toolchain"]),
            ("tools/clone-apps", ["apps"]),
            ("apps/PINS.json", ["apps"]),
            ("docs/api-usage.md", ["apps"]),
            ("tools/api-usage/run", ["apps"]),
            ("docs/spec/Mid/Area.md", []),
            ("docs/known-gaps.md", []),
            ("README.md", []),
            ("PROGRESS.md", []),
            ("BACKLOG.md", []),
            ("DECISIONS.md", []),
            ("NOTES_FOR_HUMAN.md", []),
            ("THIRD_PARTY_NOTICES.md", []),
            ("NOTICE", []),
            ("LICENSE", []),
        )
        for path, groups in cases:
            with self.subTest(path=path):
                decided = self.assertScope([path], groups, None)
                self.assertEqual(decided.words(), ["lint"] + [group for group in GROUPS if group in groups])
        # Paths of several kinds select the union.
        decided = self.assertScope(["docs/known-gaps.md", "toolchain/build", "harness/item", "Sources/Top/File.swift", "conformance/probes/Lone/Area/a.swift"],
                                   ["toolchain", "harness", "swift"], ["Lone", "Top"])
        self.assertEqual(decided.words(), ["lint", "harness", "toolchain", "swift", "conform=Lone,Top"])
        self.assertEqual(decided.document(), {"full": False, "reasons": [], "groups": ["harness", "toolchain", "swift"], "conform": ["Lone", "Top"], "paths": 5})

    def test_a_judge_selects_everything(self):
        for path in ("Makefile", "tools/check-scope", "tools/conform", "tools/comparator/judge.py", "tools/comparator/README.md", "tools/gen-registry",
                     "conformance/ProbeKit/check-suites", "conformance/ProbeKit/Linux/runner.py", "conformance/verification/verify.py", "harness/merge-request",
                     "harness/build-request", "harness/build-daemon", "harness/limited", "harness/env.sh", "toolchain/SWIFT_VERSION", "oracle/ORACLE_ENV.json",
                     "oracle/run.sh", "oracle/OracleHost/run.py", "oracle/OracleHost/pytests/test_run.py", "oracle/OracleHost/Sources/Core/HostRun.swift",
                     "harness/oracle-daemon", "harness/oracle-request", ".claude/hooks/pretool.py", "tools/hook-test", ".gitignore", ".gitattributes",
                     "fuzz/Foundation/Generator.swift", "fuzz/Mid/Interpreter.swift", "fuzz/Mid/check.py", "fuzz/Mid/README.md", "fuzz/minimize/fuzzlib.py",
                     "fuzz/minimize/minimize", "fuzz/minimize/tests/test_fuzz.py", "conformance/regressions/Mid/s1.json", "conformance/regressions/README.md",
                     "conformance/regressions/9Mod/s1.json", "conformance/regressions/Mid/sub/s1.json"):
            with self.subTest(path=path):
                decided = self.assertFull([path], path + " is a judge or what the judges rest on")
                # Decided without a look at the package: a manifest that cannot be read does not matter.
                self.assertEqual(decided.asked, 0)
                # Beside any other path too.
                self.assertFull(["docs/known-gaps.md", path, "Sources/Top/File.swift"], path + " is a judge")

    def test_the_fuzzers_and_the_regression_cases_select_everything_by_a_rule_of_their_own(self):
        # The ratchet of the full run is what runs the tests of fuzz/minimize, each fuzzer's
        # self-check, and every regression case: a rule says so, not the absence of one.
        for path, rule in (("fuzz/Mid/Interpreter.swift", "fuzz/**"), ("fuzz/Mid/Generator.swift", "fuzz/**"), ("fuzz/minimize/fuzzlinux.py", "fuzz/**"),
                           ("conformance/regressions/Mid/s1.json", "conformance/regressions/**"), ("conformance/regressions/.gitkeep", "conformance/regressions/**")):
            with self.subTest(path=path):
                self.assertEqual(scope.rule_of(path), (rule, scope.FULL, None))
                for paths in ([path], [path, "Sources/Mid/File.swift", "conformance/probes/Mid/Area/one.swift"]):
                    decided = self.assertFull(paths, "%s is a judge or what the judges rest on (%s)" % (path, rule))
                    self.assertEqual((decided.words(), decided.conform()), (["full"], "*"))
                    self.assertNotIn("no rule covers", " ".join(decided.reasons))
        self.assertEqual([pattern for pattern, _ in scope.RULES if pattern.startswith(("fuzz", "conformance/regressions"))], ["fuzz/**", "conformance/regressions/**"])

    def test_a_path_no_rule_covers_selects_everything(self):
        for path in ("unknown.txt", "ThirdParty/objc4/runtime/objc.h", "fuzz", "Fuzz/Mid/Interpreter.swift", "conformance/regressions",
                     "conformance/Regressions/Mid/s1.json", "scripts/run", "docs", "harnes/item", "Tools/next-work",
                     "README.md.orig", "sub/README.md", "Makefile.inc", "tools", "harness", ".claude", "docs\n/x.md", "café.txt",
                     " README.md", "README.md "):
            with self.subTest(path=path):
                decided = self.assertFull([path], "no rule covers ")
                self.assertFull(["docs/known-gaps.md", path], "no rule covers ")
        # The reason spells out what a name may smuggle in.
        self.assertIn("no rule covers x\\u{a}y", self.decide("x\ny").reasons)

    def test_a_reason_never_spells_out_a_path_of_the_holdout(self):
        for path, said in (("conformance/holdout/withheld_name.swift", "no rule covers a path below conformance/holdout/"),
                           ("conformance/holdout/9Mod/Area/withheld_name.swift", "no rule covers a path below conformance/holdout/"),
                           ("conformance/goldens/_holdout/withheld_name.json", "no rule covers a path below conformance/goldens/_holdout/"),
                           ("conformance/goldens/_holdout/Mid-x/Area/withheld_name.json", "no rule covers a path below conformance/goldens/_holdout/")):
            with self.subTest(path=path):
                decided = self.assertFull([path], said)
                self.assertNotIn("withheld_name", decided.explanation() + json.dumps(decided.document()))
        # Where a rule covers the path, nothing of it is said at all.
        decided = self.assertScope(["conformance/holdout/Mid/Area/withheld_name.swift", "conformance/goldens/_holdout/Mid/Area/withheld_name.json"], [], ["Mid"])
        self.assertNotIn("withheld_name", decided.explanation() + json.dumps(decided.document()) + " ".join(decided.words()))

    def test_every_rule_is_reachable_and_names_known_groups(self):
        for pattern, reached in scope.RULES:
            with self.subTest(pattern=pattern):
                example = pattern.replace("<M>", "Mid").replace("/**", "/some/file")
                self.assertEqual(scope.rule_of(example)[0], pattern, "an earlier rule hides this one")
                if isinstance(reached, tuple):
                    self.assertLessEqual(set(reached), set(GROUPS))
                else:
                    self.assertIn(reached, ("full", "probes", "api", "judging", "target"))
        self.assertEqual(list(scope.GROUPS), GROUPS)

    def test_a_directory_pattern_does_not_match_the_directory_s_name_or_its_namesakes(self):
        self.assertIsNone(scope.rule_of("docs"))
        self.assertIsNone(scope.rule_of("docs/"))
        self.assertIsNone(scope.rule_of("docsx/a.md"))
        self.assertEqual(scope.rule_of("docs/a.md")[0], "docs/**")
        self.assertEqual(scope.rule_of("conformance/probes/Mid/Area/x.swift")[2], "Mid")
        self.assertIsNone(scope.rule_of("conformance/probes/Mid"))
        self.assertIsNone(scope.rule_of("conformance/probes/Mid-x/Area/x.swift"))


class Tool(Fixture):
    """The command on a real git repository: which paths it takes for the change."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.top = os.path.join(os.path.realpath(self.tmp.name), "repo")
        os.makedirs(self.top)
        self.env = git_environment(os.path.dirname(self.top))
        self.fill(self.top)
        self.write("docs/known-gaps.md", "gaps\n")
        self.write("harness/item", "item\n")
        self.write(".gitignore", ".build/\nignored.txt\n")
        self.write("conformance/probes/Mid/Area/one.swift", "// probe\n")
        self.git("init", "-q", "-b", "main")
        self.git("add", "--", ".")
        self.git("commit", "-q", "-m", "base")
        self.git("checkout", "-q", "-b", "shard-0")

    def write(self, name, text):
        path = os.path.join(self.top, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def git(self, *arguments):
        done = subprocess.run(["git", "-C", self.top] + list(arguments), env=self.env, capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        return done.stdout

    def tool(self, *arguments, env=None, root=None):
        return subprocess.run([sys.executable, "-B", TOOL, "--root", root or self.top] + list(arguments), env=env or self.env, capture_output=True, text=True,
                              stdin=subprocess.DEVNULL, timeout=600)

    def answer(self, *arguments, **options):
        done = self.tool("--json", *arguments, **options)
        self.assertEqual((done.returncode, done.stderr), (0, ""), done.stdout)
        return json.loads(done.stdout)

    def assertFullBecause(self, reason, *arguments, **options):
        document = self.answer(*arguments, **options)
        self.assertEqual((document["full"], document["conform"], document["groups"]), (True, "*", GROUPS), document)
        self.assertIn(reason, " | ".join(document["reasons"]))
        made = self.tool("--make", *arguments, **options)
        self.assertEqual((made.returncode, made.stdout, made.stderr), (0, "full\n", ""))

    def test_committed_staged_unstaged_and_untracked_paths_are_the_change(self):
        self.write("docs/known-gaps.md", "more\n")
        self.git("add", "--", "docs/known-gaps.md")
        self.git("commit", "-q", "-m", "docs")
        self.assertEqual(self.answer(), {"full": False, "reasons": [], "groups": [], "conform": None, "paths": 1})
        made = self.tool("--make")
        self.assertEqual((made.returncode, made.stdout, made.stderr), (0, "lint\n", ""))
        self.write("harness/item", "changed and not staged\n")
        self.assertEqual(self.answer()["groups"], ["harness"])
        self.write("Sources/Mid/New.swift", "// new and staged\n")
        self.git("add", "--", "Sources/Mid/New.swift")
        self.assertEqual((self.answer()["groups"], self.answer()["conform"]), (["harness", "swift"], ["Mid", "Top"]))
        self.write("conformance/probes/Lone/Area/untracked.swift", "// untracked\n")
        document = self.answer()
        self.assertEqual((document["groups"], document["conform"], document["paths"]), (["harness", "swift"], ["Lone", "Mid", "Top"], 4))
        made = self.tool("--make")
        self.assertEqual((made.returncode, made.stdout, made.stderr), (0, "lint harness swift conform=Lone,Mid,Top\n", ""))
        told = self.tool()
        self.assertEqual((told.returncode, told.stderr), (0, ""))
        self.assertEqual(told.stdout, "check-scope: 4 paths differ from the base; they reach the lints, harness, swift, the probes of Lone, Mid, Top; "
                                      "not reached, and judged on main: toolchain, apps, the probes of the other modules\n")

    def test_a_removed_file_and_both_names_of_a_renamed_one_are_the_change(self):
        self.git("rm", "-q", "--", "conformance/probes/Mid/Area/one.swift")
        self.assertEqual(self.answer()["conform"], ["Mid"])
        self.git("commit", "-q", "-m", "removed")
        self.assertEqual(self.answer()["conform"], ["Mid"])
        self.git("mv", "harness/item", "docs/item.md")
        document = self.answer()
        self.assertEqual((document["groups"], document["paths"]), (["harness"], 3))

    def test_asking_leaves_the_tree_as_it_is(self):
        self.write("Sources/Mid/File.swift", "// changed\n")
        before = self.git("status", "--porcelain", "--ignored", "--untracked-files=all")
        self.assertEqual(self.answer()["conform"], ["Mid", "Top"])
        self.assertEqual(self.git("status", "--porcelain", "--ignored", "--untracked-files=all"), before)
        self.assertFalse(os.path.exists(os.path.join(self.top, ".build")))

    def test_an_ignored_file_is_no_change_and_an_untracked_unknown_one_selects_everything(self):
        self.write("docs/a.md", "a\n")
        self.write("ignored.txt", "x\n")
        self.write(".build/debug/x", "x\n")
        self.assertEqual(self.answer(), {"full": False, "reasons": [], "groups": [], "conform": None, "paths": 1})
        self.write("stray.txt", "x\n")
        self.assertFullBecause("no rule covers stray.txt")

    def test_on_main_everything_is_run_whatever_the_tree_holds(self):
        self.git("checkout", "-q", "main")
        self.assertFullBecause("the tree is the branch main")
        # The state files the supervisor's session writes do not narrow the cycle's check.
        self.write("docs/known-gaps.md", "uncommitted on main\n")
        self.assertFullBecause("the tree is the branch main")
        self.write("harness/usage.jsonl", "{}\n")
        self.assertFullBecause("the tree is the branch main")

    def test_a_tree_that_does_not_differ_from_main_selects_everything(self):
        self.assertFullBecause("the tree does not differ from main")
        self.git("checkout", "-q", "--detach", "main")
        self.assertFullBecause("the tree does not differ from main")
        # A change that was made and taken back leaves no path either.
        self.git("checkout", "-q", "shard-0")
        self.write("docs/known-gaps.md", "more\n")
        self.git("commit", "-q", "-m", "docs", "--", "docs/known-gaps.md")
        self.assertFalse(self.answer()["full"])
        self.write("docs/known-gaps.md", "gaps\n")
        self.git("commit", "-q", "-m", "back", "--", "docs/known-gaps.md")
        self.assertFullBecause("the tree does not differ from main")

    def test_the_merge_queue_s_tree_is_main_plus_the_unit(self):
        self.write("toolchain/build", "job\n")
        self.git("add", "--", "toolchain/build")
        self.git("commit", "-q", "-m", "unit")
        self.git("checkout", "-q", "--detach", "HEAD")
        self.assertEqual(self.answer()["groups"], ["toolchain"])
        # Main has moved on since: what it changed differs too, and is run.
        self.git("checkout", "-q", "main")
        self.write("harness/watch", "run\n")
        self.git("add", "--", "harness/watch")
        self.git("commit", "-q", "-m", "main moves")
        self.git("checkout", "-q", "shard-0")
        self.assertEqual(self.answer()["groups"], ["harness", "toolchain"])

    def test_without_a_work_tree_or_a_base_everything_is_run(self):
        self.write("docs/a.md", "a\n")
        self.assertFullBecause("nosuch is no commit here", "--base", "nosuch")
        self.assertFullBecause("--upload-pack is no commit here", "--base=--upload-pack")
        self.assertFalse(self.answer("--base", "HEAD")["full"])
        export = os.path.join(os.path.dirname(self.top), "export")
        shutil.copytree(self.top, export, ignore=shutil.ignore_patterns(".git"))
        self.assertFullBecause("the tree is not the top of a git work tree", root=export)
        # A directory inside a work tree is not that work tree's top.
        self.assertFullBecause("the tree is not the top of a git work tree", root=os.path.join(self.top, "docs"))
        self.assertFullBecause("the tree is not the top of a git work tree", root=os.path.join(self.top, "nowhere"))

    def test_a_repository_named_by_the_environment_decides_nothing(self):
        other = os.path.join(os.path.dirname(self.top), "other")
        os.makedirs(other)
        subprocess.run(["git", "-C", other, "init", "-q", "-b", "main"], env=self.env, check=True)
        self.write("toolchain/build", "job\n")
        named = dict(self.env, GIT_DIR=os.path.join(other, ".git"), GIT_WORK_TREE=other, GIT_INDEX_FILE=os.path.join(other, ".git", "index"))
        self.assertEqual(self.answer(env=named)["groups"], ["toolchain"])

    def test_asked_for_the_full_run_nothing_else_is_looked_at(self):
        self.write("docs/a.md", "a\n")
        self.assertFullBecause("the full run was asked for", "--full")
        self.assertFullBecause("the full run was asked for", "--full", root=os.path.join(self.top, "nowhere"))

    def test_a_manifest_swiftpm_cannot_read_is_no_scope(self):
        self.write("Sources/Mid/File.swift", "// changed\n")
        self.assertEqual(self.answer()["conform"], ["Mid", "Top"])
        # The manifest is broken where git does not see it change, so that the package is asked.
        self.git("update-index", "--assume-unchanged", "Package.swift")
        self.write("Package.swift", "// swift-tools-version:6.0\nthis is not a manifest\n")
        for form in ("--json", "--make", None):
            with self.subTest(form=form):
                done = self.tool(*([form] if form else []))
                self.assertEqual((done.returncode, done.stdout), (3, ""))
                self.assertIn("check-scope: the scope could not be worked out: swift package dump-package failed on Package.swift", done.stderr)

    def test_wrong_command_lines_are_errors(self):
        for arguments in (["--make", "--json"], ["--nosuch"], ["extra"], ["--base"]):
            with self.subTest(arguments=arguments):
                done = self.tool(*arguments)
                self.assertEqual((done.returncode, done.stdout), (2, ""))


class ThisRepository(unittest.TestCase):
    """The rules against the tree they are for."""

    @classmethod
    def setUpClass(cls):
        cls.package = scope.Package(REPO)

    def decide(self, *paths):
        return scope.decide(REPO, list(paths), package=lambda: self.package)

    def test_the_stage_of_the_runner_is_a_target_and_the_framework_modules_are_built_into_it(self):
        sys.path.insert(0, os.path.join(REPO, "conformance", "ProbeKit", "Linux"))
        import runner
        self.assertEqual("/".join(runner.Runner(REPO).stage_parts), scope.STAGE)
        self.assertEqual(self.package.stage(), {"ProbeStage"})
        self.assertEqual(scope.PROBES, "conformance/probes")
        for module in runner.SELF_MODULES:
            self.assertIn("ProbeStage", self.package.reached_by(module), module)
            self.assertEqual(self.package.directory[module], "Sources/" + module)

    def test_what_the_units_of_this_repository_touch_selects_what_is_expected_today(self):
        cases = (
            (["Sources/Combine/Just.swift", "conformance/probes/Combine/Just/basic.swift", "conformance/goldens/Combine/Just/basic.json",
              "api-docs/Combine.json", "docs/spec/Combine/Just.md"], ["swift"], ["Combine"]),
            (["conformance/probes/Foundation/Data/x.swift", "api-docs/Foundation.json", "docs/spec/Foundation/Data.md"], [], "*"),
            (["conformance/probes/Foundation/Data/x.swift", "docs/spec/Foundation/Data.md"], [], ["Foundation"]),
            (["Sources/NashiRuntime/Unimplemented.swift"], ["swift"], "*"),
            (["Tests/NashiRuntimeTests/UnimplementedTests.swift"], ["swift"], None),
            (["tools/api-usage/Sources/ApiUsageCore/Scan.swift"], ["apps", "swift"], None),
            (["tools/api-usage/Tests/ApiUsageTests.swift"], ["apps", "swift"], None),
            (["toolchain/build", "toolchain/tests/test_build.py", "toolchain/README.md"], ["toolchain"], None),
            (["harness/item", "harness/tests/test_item_revert.py"], ["harness"], None),
            (["PROGRESS.md", "BACKLOG.md", "docs/known-gaps.md", "harness/usage.jsonl"], ["harness"], None),
        )
        for paths, groups, conform in cases:
            with self.subTest(paths=paths):
                decided = self.decide(*paths)
                self.assertEqual((decided.full, sorted(decided.groups), decided.conform()), (False, sorted(groups), conform), decided.reasons)

    def test_every_target_of_the_package_lies_where_a_rule_asks_the_package(self):
        # A target elsewhere would be built from paths whose rule says that nothing is built.
        for name, directory in self.package.directory.items():
            with self.subTest(target=name):
                self.assertTrue(os.path.isdir(os.path.join(REPO, directory)), directory)
                decided = self.decide(directory + "/File.swift")
                self.assertTrue(decided.full or "swift" in decided.groups, directory)
                if self.package.reached_by(name) & self.package.stage():
                    self.assertIsNotNone(decided.conform(), directory)

    def test_the_build_takes_its_compiler_from_the_pin_alone(self):
        # toolchain/** selects the toolchain's tests only because no build of the package uses
        # what lies there, save the pinned version. The day harness/env.sh or the manifest takes
        # a compiler from toolchain/ or from its build tree, that rule must go.
        with open(os.path.join(REPO, "harness", "env.sh"), encoding="utf-8") as f:
            env = f.read()
        self.assertEqual(env.count("toolchain/"), 1, "harness/env.sh reads more of toolchain/ than the pin")
        self.assertIn('"$NASHI_WT/toolchain/SWIFT_VERSION"', env)
        self.assertEqual(self.decide("toolchain/SWIFT_VERSION").full, True)
        self.assertEqual(self.decide("harness/env.sh").full, True)
        self.assertEqual(self.decide("Package.swift").full, True)
        self.assertEqual([directory for directory in self.package.directory.values() if directory.split("/")[0] in ("toolchain", "ThirdParty")], [])


def suites_of_the_makefile():
    """The XCTest suites `make test` names, as make prints them."""
    done = subprocess.run(["make", "--no-print-directory", "-n", "-C", REPO, "test"], env=git_environment(REPO), capture_output=True, text=True,
                          stdin=subprocess.DEVNULL, timeout=120)
    lines = [line for line in done.stdout.splitlines() if line.startswith("conformance/ProbeKit/check-suites ")]
    if done.returncode != 0 or len(lines) != 1:
        raise AssertionError("make -n test does not print one line of conformance/ProbeKit/check-suites: %s%s" % (done.stdout, done.stderr))
    return lines[0].split(" ", 1)[1]


SUITES = suites_of_the_makefile()


def write_executable(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)
    os.chmod(path, 0o755)


class MakeCheck(unittest.TestCase):
    """The real Makefile with a tools/check-scope that answers what the test says: which
    commands `make check` runs for each scope, as make itself lists them (`make -n`)."""

    ALWAYS = ["tools/check-scope", "tools/claudemd-check", "tools/lint-integrity", "tools/license-check", "tools/gen-registry --check",
              "tools/conform --target-areas", "tools/clone-apps --self-test", "tools/clone-apps --check", "tools/usage-log --verify", "tools/readme-check"]
    # Tests that read what any unit may change (the api-docs files, the package): run by
    # themselves whenever the group that runs them among its tests is not reached.
    APART = {"harness": "python3 harness/tests/test_api_docs_merge.py", "judges": "python3 -B conformance/ProbeKit/Linux/test_runner.py Package"}
    BY_GROUP = {
        "harness": ["python3 harness/tests/test_merge_request.py", "python3 harness/tests/test_workflow_merge.py",
                    "python3 harness/tests/test_rulebook_refs.py", "python3 harness/tests/test_check_scope.py"],
        "toolchain": ["python3 toolchain/tests/test_fetch.py", "python3 toolchain/tests/test_build.py", "python3 toolchain/acceptance/runner-tests/test_run.py"],
        "apps": ["tools/api-usage/run --check docs/api-usage.md"],
        "swift": ["conformance/ProbeKit/check-suites"],
    }
    JUDGES = ["tools/hook-test", "tools/gen-registry --self-test", "conformance/ProbeKit/check-suites --self-test",
              "python3 oracle/OracleHost/pytests/test_run.py"]
    COVERED = 'echo "make check: run with the tests of the group %s:" '
    SKIPPED = 'echo "make check: not reached by the change, judged on main:" '
    RATCHET = "if [ -x tools/conform ]; then %s; fi"
    NO_PROBE = 'echo "make check: no probe is reached by the change; the ratchet stands as judged on main"'

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.top = os.path.realpath(self.tmp.name)
        shutil.copy(MAKEFILE, os.path.join(self.top, "Makefile"))
        self.calls = os.path.join(self.top, "scope.calls")
        self.answer("full")

    def answer(self, words, status=0):
        write_executable(os.path.join(self.top, "tools", "check-scope"),
                         "#!/bin/sh\necho \"$*\" >> %s\n%sexit %d\n" % (self.calls, "echo '%s'\n" % words if words is not None else "", status))

    def make(self, *arguments, env=None):
        environment = git_environment(self.top)
        environment.update(env or {})
        return subprocess.run(["make", "--no-print-directory", "-n", "-C", self.top] + list(arguments), env=environment, capture_output=True, text=True,
                              stdin=subprocess.DEVNULL, timeout=120)

    def asked(self):
        if not os.path.exists(self.calls):
            return []
        with open(self.calls) as f:
            return f.read().splitlines()

    def commands(self, *arguments, env=None):
        """The commands of the recipe, the shell loop of the lint as one word, and the last line apart."""
        done = self.make(*arguments, env=env)
        self.assertEqual((done.returncode, done.stderr), (0, ""), done.stdout)
        lines, loop = [], False
        for line in done.stdout.splitlines():
            if line.startswith("for f in tools/* harness/* .claude/hooks/*; do"):
                loop = True
            if not loop:
                lines.append(line)
            if loop and line.startswith("done; bash -n harness/env.sh"):
                loop = False
                lines.append("<the loop over the scripts>")
        self.assertFalse(loop)
        return lines

    def expected(self, groups, ratchet, full=False):
        """The recipe for these groups, in the Makefile's order."""
        def step(command, group):
            return command if full or group in groups else self.SKIPPED + command

        def apart(group):
            return self.COVERED % group + self.APART[group] if full or group in groups else self.APART[group]

        suites = [line for line in self.full if line.startswith("conformance/ProbeKit/check-suites ") and "--self-test" not in line]
        self.assertEqual(len(suites), 1)
        lines = ["tools/check-scope ", "tools/claudemd-check", "tools/lint-integrity", "tools/license-check", step("tools/hook-test", None),
                 step("tools/gen-registry --self-test", None), "tools/gen-registry --check", "tools/conform --target-areas", "tools/clone-apps --self-test", "tools/clone-apps --check",
                 step("tools/api-usage/run --check docs/api-usage.md", "apps"), step("conformance/ProbeKit/check-suites --self-test", None),
                 "tools/usage-log --verify", "tools/readme-check", apart("harness"), apart("judges")]
        lines += [step(command, "harness") for command in self.BY_GROUP["harness"]]
        lines += [step("python3 oracle/OracleHost/pytests/test_run.py", None)] + [step(command, "toolchain") for command in self.BY_GROUP["toolchain"]]
        return lines + ["<the loop over the scripts>", step(suites[0], "swift"), self.RATCHET % ratchet]

    def check(self, words, groups, ratchet):
        self.answer(words)
        self.full = self.commands("check", "FULL=1")
        lines = self.commands("check")
        self.assertEqual(lines[:-1], self.expected(groups, ratchet))
        self.assertEqual(lines[-1], 'echo "make check: ok (scope: %s)"' % words)

    def test_the_full_run_runs_every_step(self):
        for arguments, env, asks in ((["check"], {}, True), (["check", "FULL=1"], {}, False), (["check"], {"NASHI_CHECK_FULL": "1"}, False),
                                     (["check"], {"FULL": "yes"}, False), (["lint", "test"], {}, False)):
            with self.subTest(arguments=arguments, env=env):
                if os.path.exists(self.calls):
                    os.unlink(self.calls)
                # A scope that would leave everything out, were it asked for where it must not be.
                self.answer("full" if asks else "lint")
                lines = self.commands(*arguments, env=env)
                self.full = lines
                wanted = self.expected(GROUPS, "tools/conform --ratchet", full=True)
                if "check" in arguments:
                    self.assertEqual(lines[0], "tools/check-scope " + ("--full" if "FULL=1" in arguments or "FULL" in env else ""))
                    self.assertEqual(lines[1:-1], wanted[1:])
                    self.assertEqual(lines[-1], 'echo "make check: ok (scope: full)"')
                else:
                    self.assertEqual(lines, wanted[1:-1])
                self.assertEqual(self.asked(), ["--make"] if asks else [])
                self.assertNotIn(self.SKIPPED.strip(), "\n".join(lines))

    def test_nothing_given_to_make_narrows_the_run(self):
        self.full = self.commands("check")
        whole = self.expected(GROUPS, "tools/conform --ratchet", full=True)
        narrow = ("SCOPE=lint", "SCOPE=lint conform=Mod", "CONFORM_MODULES=Mod", "RATCHET=true", "reached=@true ", "NASHI_CHECK_FULL=", "FULL=",
                  "LINT_STEPS=true", "newline=x", "SERIAL=serial")
        for given in narrow:
            with self.subTest(command_line=given):
                self.assertEqual(self.commands("check", given)[1:-1], whole[1:])
            name, value = given.split("=", 1)
            with self.subTest(environment=given):
                self.assertEqual(self.commands("check", env={name: value})[1:-1], whole[1:])
                self.assertEqual(self.commands("-e", "check", env={name: value})[1:-1], whole[1:])
        # And a scope that is narrower stays as the tool gave it.
        self.answer("lint toolchain")
        for given in ("SCOPE=lint harness conform=Mod", "RATCHET=tools/other", "CONFORM_MODULES=Mod"):
            with self.subTest(scoped=given):
                self.assertEqual(self.commands("check", given)[:-1], self.expected(["toolchain"], self.NO_PROBE))

    def test_every_step_of_the_full_run_is_one_this_test_knows(self):
        # A step added to the Makefile is either always run or belongs to a group; this list is
        # where the choice is written down, and the test of each scope holds the Makefile to it.
        self.full = self.commands("check")
        known = self.ALWAYS + self.JUDGES + [command for commands in self.BY_GROUP.values() for command in commands]
        known += [self.COVERED % group + command for group, command in self.APART.items()]
        steps = [line.rstrip() for line in self.full[:-2] if line != "<the loop over the scripts>"]
        suites = [step for step in steps if step.startswith("conformance/ProbeKit/check-suites ") and "--self-test" not in step]
        self.assertEqual(len(suites), 1)
        steps[steps.index(suites[0])] = "conformance/ProbeKit/check-suites"
        self.assertEqual(sorted(steps), sorted(known))
        self.assertEqual(self.full[-2], self.RATCHET % "tools/conform --ratchet")

    def test_the_steps_run_at_once_are_those_the_serial_run_runs_under_every_scope(self):
        # The recipe run for real, with a tools/check-scope that writes down the steps it is given
        # to run at once, and stand-ins for what else the recipe of the check runs.
        given = os.path.join(self.top, "at-once.json")
        write_executable(os.path.join(self.top, "tools", "conform"), "#!/bin/sh\n")
        write_executable(os.path.join(self.top, "harness", "env.sh"), "# nothing\n")
        for words in ("full", "lint", "lint harness", "lint toolchain", "lint apps", "lint swift", "lint harness toolchain apps swift conform=*",
                      "lint conform=Combine", "lint swift conform=Combine,UIKit"):
            with self.subTest(words=words):
                write_executable(os.path.join(self.top, "tools", "check-scope"),
                                 "#!/bin/sh\nif [ \"$1\" = --at-once ]; then shift; exec python3 -c 'import json, sys; print(json.dumps(sys.argv[1:]))' \"$@\" > %s; fi\n"
                                 "echo '%s'\n" % (given, words))
                if os.path.exists(given):
                    os.unlink(given)
                done = subprocess.run(["make", "--no-print-directory", "-C", self.top, "-o", "scope", "-o", "test", "check"], env=git_environment(self.top),
                                      capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=120)
                self.assertEqual((done.returncode, done.stderr), (0, ""), done.stdout)
                with open(given) as f:
                    steps = json.load(f)
                # Make prints one after another the lines of the recipe; the steps at once are
                # those lines, in their order, and an `@` stands before each that only names a step.
                lines = self.commands("check")
                serial = lines[1:lines.index("<the loop over the scripts>")]
                self.assertEqual([step[1:] if step.startswith("@") else step for step in steps], serial)
                self.assertEqual([step.startswith("@") for step in steps], [line.startswith(("echo \"make check: ", )) for line in serial])
                self.assertEqual(self.commands("check", env={"NASHI_CHECK_SERIAL": "1"}), lines)
                self.assertNotIn("--at-once", self.make("check").stdout)
                if words == "full":
                    whole = [step.lstrip("@") for step in steps]
        # Every step of the lint but the loop over the scripts is among those.
        known = self.ALWAYS[1:] + self.JUDGES + [c for group, commands in self.BY_GROUP.items() if group != "swift" for c in commands]
        self.assertEqual(sorted(whole), sorted(known + [self.COVERED % group + command for group, command in self.APART.items()]))

    def test_each_scope_runs_the_steps_of_its_groups_and_names_the_others(self):
        self.check("lint", [], self.NO_PROBE)
        for group in GROUPS:
            with self.subTest(group=group):
                self.check("lint " + group, [group], self.NO_PROBE)
        self.check("lint harness toolchain", ["harness", "toolchain"], self.NO_PROBE)
        self.check("lint harness toolchain apps swift", GROUPS, self.NO_PROBE)

    def test_the_ratchet_runs_for_the_modules_reached(self):
        self.check("lint conform=Combine", [], "tools/conform --ratchet --modules Combine")
        self.check("lint swift conform=Combine,UIKit", ["swift"], "tools/conform --ratchet --modules Combine,UIKit")
        # Every module: the ratchet as the full run has it, with the judges' own tests.
        self.check("lint swift conform=*", ["swift"], "tools/conform --ratchet")
        self.check("lint conform=*", [], "tools/conform --ratchet")

    def test_the_tests_of_the_judges_run_in_the_full_run_only(self):
        self.answer("lint harness toolchain apps swift conform=*")
        lines = self.commands("check")
        for command in self.JUDGES:
            self.assertIn(self.SKIPPED + command, lines)
            self.assertNotIn(command, lines)

    def test_a_test_that_reads_what_any_unit_may_change_runs_in_every_scope(self):
        # Naively the tests of the api-docs merge driver are the harness's, and the tests of the
        # repository's package the runner's; an API area changes what both read.
        for words in ("lint", "lint swift conform=Combine", "lint toolchain", "lint apps"):
            with self.subTest(words=words):
                self.answer(words)
                lines = self.commands("check")
                for command in self.APART.values():
                    self.assertEqual(lines.count(command), 1, lines)
        # Where the group runs them among its own tests, they are not run twice.
        self.answer("lint harness")
        lines = self.commands("check")
        self.assertIn(self.COVERED % "harness" + self.APART["harness"], lines)
        self.assertNotIn(self.APART["harness"], lines)
        self.assertIn("python3 harness/tests/test_merge_request.py", lines)
        self.assertIn(self.APART["judges"], lines)
        self.answer("full")
        lines = self.commands("check")
        for group, command in self.APART.items():
            self.assertIn(self.COVERED % group + command, lines)
            self.assertNotIn(command, lines)
        # The groups do run them: the harness's through test_merge_request.py, the judges' through the selftest.
        sys.path.insert(0, HERE)
        import test_merge_request
        def modules(suite):
            return {name for test in suite for name in (modules(test) if isinstance(test, unittest.TestSuite) else {type(test).__module__})}

        self.assertIn("test_api_docs_merge", modules(test_merge_request.load_tests(unittest.TestLoader(), unittest.TestSuite(), None)))
        with open(os.path.join(REPO, "tools", "conform"), encoding="utf-8") as f:
            self.assertIn('os.path.dirname(runner.__file__)', f.read())
        self.assertTrue(os.path.isfile(os.path.join(REPO, "conformance", "ProbeKit", "Linux", "test_runner.py")))

    def test_without_a_scope_nothing_is_judged(self):
        for words, status, said in ((None, 3, "tools/check-scope gave no scope (exit status 3)"), ("lint harness", 3, "tools/check-scope gave no scope (exit status 3)"),
                                    ("full", 1, "tools/check-scope gave no scope (exit status 1)"), (None, 0, "tools/check-scope printed no scope"),
                                    ("", 0, "tools/check-scope printed no scope"), ("harness", 0, "tools/check-scope printed no scope"),
                                    ("everything", 0, "tools/check-scope printed no scope"), ("conform=Combine lint", 0, "tools/check-scope printed no scope"),
                                    ("lint harnes", 0, "tools/check-scope printed no scope"), ("lint Harness", 0, "tools/check-scope printed no scope"),
                                    ("lint hooks", 0, "tools/check-scope printed no scope"), ("lint oracle", 0, "tools/check-scope printed no scope"),
                                    ("lint judges", 0, "tools/check-scope printed no scope"),
                                    ("lint conform", 0, "tools/check-scope printed no scope"), ("lint harness unknown", 0, "tools/check-scope printed no scope")):
            with self.subTest(words=words, status=status):
                self.answer(words, status)
                done = self.make("check")
                self.assertNotEqual(done.returncode, 0)
                self.assertEqual(done.stdout, "")
                self.assertIn("make check: %s; nothing was judged" % said, done.stderr)
        # A tool that is not there at all.
        os.unlink(os.path.join(self.top, "tools", "check-scope"))
        done = self.make("check")
        self.assertNotEqual(done.returncode, 0)
        self.assertEqual(done.stdout, "")
        self.assertIn("nothing was judged", done.stderr)

    def run_the_ratchet_step(self, words):
        """Runs the recipe of `check` itself, its prerequisites taken as made, with a tools/conform
        that writes down its arguments and what it is told of the scope. Returns both."""
        self.answer(words)
        seen = os.path.join(self.top, "seen")
        write_executable(os.path.join(self.top, "tools", "conform"), "#!/bin/sh\necho \"$* / full=${NASHI_CHECK_FULL-unset}\" > %s\n" % seen)
        done = subprocess.run(["make", "--no-print-directory", "-C", self.top, "-o", "scope", "-o", "lint", "-o", "test", "check"], env=git_environment(self.top),
                              capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=120)
        self.assertEqual((done.returncode, done.stderr), (0, ""), done.stdout)
        self.assertEqual(done.stdout, "make check: ok (scope: %s)\n" % words)
        with open(seen) as f:
            return f.read()

    def test_a_make_started_by_a_full_run_is_told_so_and_one_started_by_another_is_not(self):
        # The tests of the judges ask `make -n check` what the check runs; they are run by the
        # full run, with the variables of make stripped, and must see the full recipe.
        self.assertEqual(self.run_the_ratchet_step("full"), "--ratchet / full=1\n")
        self.assertEqual(self.run_the_ratchet_step("lint conform=*"), "--ratchet / full=unset\n")
        self.assertEqual(self.run_the_ratchet_step("lint harness conform=Mod,Other"), "--ratchet --modules Mod,Other / full=unset\n")


# A stand-in step writes down that it started, prints a line on standard output and one on
# standard error, and writes down that it ended. Files of the test's tree tell it more, by the
# step's name: FAIL_<name> fails it, with the status the file holds or 1; SLOW_<name> makes it take
# two seconds; HANG_<name> makes it start a process in the background and wait for it, writing
# down both process ids. While the directory RUNNING is there, each step stays in it for a moment
# and writes down how many steps were in it at once.
SHELL_STEP = ("#!/bin/sh\nname=$(basename \"$0\")\n[ \"$name\" != conform ] || { [ \"$1\" = --target-areas ] && name=target-areas; }\n"
              "echo \"$0 $*\" >> \"$STEP_LOG\"\necho \"out: $0 $*\"\necho \"err: $0 $*\" >&2\n"
              "if [ -d RUNNING ]; then : > \"RUNNING/$$\"; ls RUNNING | wc -l >> \"$STEP_LOG.peak\"; sleep 0.3; rm -f \"RUNNING/$$\"; fi\n"
              "if [ -e \"SLOW_$name\" ]; then sleep 2; fi\n"
              "if [ -e \"HANG_$name\" ]; then sleep 300 & echo \"$$ $!\" >> \"$STEP_LOG.pids\"; wait; fi\n"
              "echo \"$0 $*\" >> \"$STEP_LOG.done\"\n"
              "if [ -e \"FAIL_$name\" ]; then status=$(cat \"FAIL_$name\"); exit \"${status:-1}\"; fi\n")
# tools/conform is two steps of the check, each of which a test fails by a name of its own
# (target-areas and conform).
CONFORM_STEP = SHELL_STEP
PYTHON_STEP = ("import os, sys, time\ncommand = ' '.join(['python3'] + sys.argv)\nname = os.path.basename(sys.argv[0])\nlog = os.environ['STEP_LOG']\n"
               "with open(log, 'a') as f:\n    f.write(command + '\\n')\n"
               "print('out: ' + command, flush=True)\nprint('err: ' + command, file=sys.stderr, flush=True)\n"
               "if os.path.isdir('RUNNING'):\n    mine = os.path.join('RUNNING', str(os.getpid()))\n    open(mine, 'w').close()\n"
               "    with open(log + '.peak', 'a') as f:\n        f.write('%d\\n' % len(os.listdir('RUNNING')))\n    time.sleep(0.3)\n    os.unlink(mine)\n"
               "if os.path.exists('SLOW_' + name):\n    time.sleep(2)\n"
               "with open(log + '.done', 'a') as f:\n    f.write(command + '\\n')\n"
               "if os.path.exists('FAIL_' + name):\n    sys.exit(int(open('FAIL_' + name).read() or 1))\n")
# harness/limited as the lint asks it for the CPUs: as many as the file CPUS says, or 64.
LIMITED = ("#!/bin/sh\n[ \"$1\" = --limits ] || exit 2\n"
           "echo \"{\\\"cpus\\\": $(cat CPUS 2>/dev/null || echo 64), \\\"memory_max\\\": 1073741824}\"\n")


class RealTree(unittest.TestCase):
    """`make check` run for real, with the real Makefile and the real tools/check-scope, in a
    repository whose every other step is a stand-in that writes down that it ran and fails when
    the test says so."""

    serial = False

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.top = os.path.join(os.path.realpath(self.tmp.name), "repo")
        os.makedirs(self.top)
        self.log = os.path.join(os.path.dirname(self.top), "steps.log")
        self.env = dict(git_environment(os.path.dirname(self.top)), STEP_LOG=self.log, **({"NASHI_CHECK_SERIAL": "1"} if self.serial else {}))
        Fixture.fill(self.top)
        shutil.copy(MAKEFILE, os.path.join(self.top, "Makefile"))
        for relative in ("tools/check-scope", "tools/comparator/judge.py", "tools/comparator/compare.py", "toolchain/SWIFT_VERSION"):
            os.makedirs(os.path.dirname(os.path.join(self.top, relative)), exist_ok=True)
            shutil.copy(os.path.join(REPO, relative), os.path.join(self.top, relative))
        steps = MakeCheck.ALWAYS[1:] + MakeCheck.JUDGES + list(MakeCheck.APART.values()) + [c for commands in MakeCheck.BY_GROUP.values() for c in commands]
        for command in steps + ["tools/conform"]:
            words = command.split()
            if words[0] == "python3":
                self.write([word for word in words[1:] if word != "-B"][0], PYTHON_STEP)
            else:
                write_executable(os.path.join(self.top, words[0]), SHELL_STEP)
        write_executable(os.path.join(self.top, "tools", "conform"), CONFORM_STEP)
        write_executable(os.path.join(self.top, "harness", "limited"), LIMITED)
        self.write("harness/env.sh", "# nothing\n")
        self.write(".gitignore", "__pycache__/\n*.pyc\n.build/\nFAIL_*\nSLOW_*\nHANG_*\nRUNNING/\nCPUS\n")
        self.write("docs/known-gaps.md", "gaps\n")
        self.write("harness/item", "# a script of the harness\n")
        self.write("api-docs/Mid.json", "{}\n")
        self.write("conformance/quarantine.txt", "")
        self.write("conformance/probes/Lone/Area/one.swift", "// probe\n")
        self.git("init", "-q", "-b", "main")
        self.git("add", "--", ".")
        self.git("commit", "-q", "-m", "base")
        self.git("checkout", "-q", "-b", "shard-0")

    def write(self, name, text):
        path = os.path.join(self.top, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def git(self, *arguments):
        done = subprocess.run(["git", "-C", self.top] + list(arguments), env=self.env, capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)

    def check(self, *arguments, env=None):
        """(exit status, the steps that started in the order they did, what make printed on
        standard output and error together)."""
        for log in (self.log, self.log + ".done", self.log + ".peak", self.log + ".pids"):
            if os.path.exists(log):
                os.unlink(log)
        done = subprocess.run(["make", "--no-print-directory", "-C", self.top, "check"] + list(arguments), env=dict(self.env, **(env or {})),
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, stdin=subprocess.DEVNULL, timeout=600)
        return done.returncode, self.logged(self.log), done.stdout

    @staticmethod
    def logged(log):
        if not os.path.exists(log):
            return []
        with open(log) as f:
            return [line.rstrip() for line in f.read().splitlines()]

    @staticmethod
    def printed(said):
        """The steps whose output make printed, in the order it printed them."""
        return [line[len("out: "):].rstrip() for line in said.splitlines() if line.startswith("out: ")]

    def assertRan(self, ran, said, expected):
        """The steps that started are those expected, and their output is printed in that order;
        one after another they also started in that order."""
        self.assertEqual(self.printed(said), expected, said)
        self.assertEqual(ran if self.serial else sorted(ran), expected if self.serial else sorted(expected), said)
        for step in expected:
            self.assertIn("err: " + step, said)

    def steps(self, groups=(), ratchet=None, full=False):
        """The steps of a run for these groups, in the Makefile's order."""
        make = MakeCheck("expected")
        make.full = ["conformance/ProbeKit/check-suites " + SUITES]
        lines = make.expected(GROUPS if full else list(groups), "", full=full)[1:-1]
        # A stand-in in Python does not see the interpreter's own option.
        ran = [line.replace("python3 -B ", "python3 ") for line in lines if not line.startswith("echo ") and line != "<the loop over the scripts>"]
        return ran + (["tools/conform " + ratchet] if ratchet else [])

    def assertRuns(self, expected, *arguments):
        status, ran, said = self.check(*arguments)
        self.assertEqual(status, 0, said)
        self.assertRan(ran, said, expected)
        return said

class RealCheck(RealTree):
    """What a change of each kind runs, and that a judge the change breaks outside its own tests
    fails the check. The steps of the lint run at once here, and one after another in
    RealSerialCheck, which also holds them to the order in which they start."""

    def test_a_change_of_each_kind_runs_its_steps_and_the_lints(self):
        self.write("docs/known-gaps.md", "more\n")
        said = self.assertRuns(self.steps())
        self.assertIn("make check: ok (scope: lint)", said)
        self.assertIn("check-scope: 1 paths differ from the base; they reach the lints; not reached, and judged on main: harness, toolchain, apps, swift, the probes", said)
        self.assertIn("make check: no probe is reached by the change; the ratchet stands as judged on main", said)
        self.assertIn("make check: not reached by the change, judged on main: python3 harness/tests/test_merge_request.py", said)
        self.write("harness/item", "# changed\n")
        self.assertRuns(self.steps(["harness"]))
        self.write("toolchain/build", "job\n")
        self.assertRuns(self.steps(["harness", "toolchain"]))
        self.write("Sources/Mid/File.swift", "// changed\n")
        said = self.assertRuns(self.steps(["harness", "toolchain", "swift"], "--ratchet --modules Mid,Top"))
        self.assertIn("make check: ok (scope: lint harness toolchain swift conform=Mid,Top)", said)
        self.write("conformance/quarantine.txt", "Mid/Area/one\n")
        self.assertRuns(self.steps(["harness", "toolchain", "swift"], "--ratchet"))

    def test_a_judge_an_unknown_path_main_and_the_asking_run_everything(self):
        everything = self.steps(full=True, ratchet="--ratchet")
        for command in MakeCheck.ALWAYS[1:] + MakeCheck.JUDGES + [c for commands in MakeCheck.BY_GROUP.values() for c in commands if "check-suites" not in c]:
            self.assertEqual(everything.count(command), 1, command)
        self.assertEqual(everything[-2:], ["conformance/ProbeKit/check-suites " + SUITES, "tools/conform --ratchet"])
        # The two that a group runs among its own tests are not run a second time.
        self.assertEqual(len(everything), len(MakeCheck.ALWAYS) - 1 + len(MakeCheck.JUDGES) + sum(len(c) for c in MakeCheck.BY_GROUP.values()) + 1)
        self.write("docs/known-gaps.md", "more\n")
        self.assertRuns(everything, "FULL=1")
        self.write("stray.txt", "x\n")
        said = self.assertRuns(everything)
        self.assertIn("check-scope: the full run: no rule covers stray.txt", said)
        self.assertIn("make check: ok (scope: full)", said)
        os.unlink(os.path.join(self.top, "stray.txt"))
        self.assertRuns(self.steps())
        with open(os.path.join(self.top, "Makefile"), "a") as f:
            f.write("# a comment\n")
        said = self.assertRuns(everything)
        self.assertIn("Makefile is a judge", said)
        self.git("commit", "-q", "-m", "all of it", "--", "Makefile", "docs/known-gaps.md")
        self.git("checkout", "-q", "main")
        self.git("merge", "-q", "--ff-only", "shard-0")
        said = self.assertRuns(everything)
        self.assertIn("the tree is the branch main", said)
        self.git("checkout", "-q", "shard-0")
        said = self.assertRuns(everything)
        self.assertIn("the tree does not differ from main", said)

    def test_a_judge_that_the_change_breaks_outside_its_own_tests_fails_the_check(self):
        # An API area: its sources, its probes, its list of public symbols. Naively the build
        # and the probes of Mid. What else it can break, and what then fails:
        self.write("Sources/Mid/File.swift", "// changed\n")
        self.write("api-docs/Mid.json", "{\"changed\": true}\n")
        expected = self.steps(["swift"], "--ratchet --modules Mid,Top")
        self.assertRuns(expected)
        for broken, step in (("test_api_docs_merge.py", "python3 harness/tests/test_api_docs_merge.py"),      # the merge driver's reading of api-docs
                             ("test_runner.py", "python3 conformance/ProbeKit/Linux/test_runner.py Package"),  # the runner's reading of the package
                             ("lint-integrity", "tools/lint-integrity"),                                        # the public symbols against api-docs
                             ("gen-registry", "tools/gen-registry --check"),                                    # the table of probes
                             ("target-areas", "tools/conform --target-areas"),                                  # the list of the areas judged on the target
                             ("check-suites", "conformance/ProbeKit/check-suites " + SUITES),                   # the tests of every target
                             ("conform", "tools/conform --ratchet --modules Mid,Top")):                         # the probes of Top, built on Mid
            with self.subTest(broken=broken):
                marker = os.path.join(self.top, "FAIL_" + broken)
                with open(marker, "w") as f:
                    f.write("")
                status, ran, said = self.check()
                os.unlink(marker)
                self.assertNotEqual(status, 0, said)
                upto = expected[:expected.index(step) + 1]
                self.assertEqual(self.printed(said), upto, said)
                # At once the steps after it may have started; one after another none has.
                self.assertTrue(set(upto) <= set(ran) <= set(expected), said)
                if self.serial:
                    self.assertEqual(ran, upto, said)
                self.assertNotIn("make check: ok", said)
        # A change of the harness: what the api-docs merge driver's tests read is the harness's too.
        self.git("checkout", "-q", "--", "Sources/Mid/File.swift", "api-docs/Mid.json")
        self.write("tools/api-docs-merge", "# changed\n")
        expected = self.steps(["harness"])
        self.assertRuns(expected)
        self.assertIn("python3 harness/tests/test_merge_request.py", expected)
        self.assertNotIn(MakeCheck.APART["harness"], expected)

    def test_a_scope_that_cannot_be_worked_out_runs_nothing_and_fails(self):
        self.write("Sources/Mid/File.swift", "// changed\n")
        self.git("update-index", "--assume-unchanged", "Package.swift")
        self.write("Package.swift", "// swift-tools-version:6.0\nthis is not a manifest\n")
        status, ran, said = self.check()
        self.assertNotEqual(status, 0)
        self.assertEqual(ran, [])
        self.assertIn("check-scope: the scope could not be worked out: swift package dump-package failed on Package.swift", said)
        self.assertIn("make check: tools/check-scope gave no scope (exit status 3); nothing was judged", said)
        # The full run does not ask.
        self.assertEqual(self.printed(self.check("FULL=1")[2])[:3], ["tools/claudemd-check", "tools/lint-integrity", "tools/license-check"])


class RealSerialCheck(RealCheck):
    serial = True


class AtOnce(RealTree):
    """The steps of the lint at once: the output and the status of the serial run, within the CPUs
    harness/limited gives, and nothing left running after an interrupt."""

    def serially(self, *arguments):
        return self.check(*arguments, env={"NASHI_CHECK_SERIAL": "1"})

    @staticmethod
    def same(said):
        """What make printed, but for the line of the Makefile that its error message names."""
        return re.sub(r"\[Makefile:[0-9]+: ", "[Makefile:<line>: ", said)

    def assertAsSerial(self, *arguments):
        status, ran, said = self.check(*arguments)
        serial_status, serial_ran, serial_said = self.serially(*arguments)
        self.assertEqual((status, self.same(said)), (serial_status, self.same(serial_said)))
        return status, ran, serial_ran, said

    def test_the_output_and_the_status_are_those_of_the_serial_run(self):
        everything = self.steps(full=True, ratchet="--ratchet")
        self.write("docs/known-gaps.md", "more\n")
        status, ran, serial_ran, said = self.assertAsSerial()
        self.assertEqual(status, 0, said)
        self.assertEqual(serial_ran, self.printed(said))
        self.assertIn("make check: ok (scope: lint)", said)
        status, ran, serial_ran, said = self.assertAsSerial("FULL=1")
        self.assertEqual((status, serial_ran, self.printed(said)), (0, everything, everything), said)
        self.assertEqual(sorted(ran), sorted(everything))
        # A step that fails, the first, one in the middle, and one near the end of the lint: its own
        # output and status, and nothing of the steps after it.
        lint = everything[:-2]
        for name, step, code in (("claudemd-check", "tools/claudemd-check", "1"), ("test_workflow_merge.py", "python3 harness/tests/test_workflow_merge.py", "7"),
                                 ("test_build.py", "python3 toolchain/tests/test_build.py", "42")):
            with self.subTest(step=step):
                self.write("FAIL_" + name, code)
                status, ran, serial_ran, said = self.assertAsSerial("FULL=1")
                os.unlink(os.path.join(self.top, "FAIL_" + name))
                self.assertEqual(status, 2, said)
                self.assertIn("lint] Error %s\n" % code, said)
                upto = lint[:lint.index(step) + 1]
                self.assertEqual((serial_ran, self.printed(said)), (upto, upto), said)
                self.assertIn("err: " + step, said)
                self.assertTrue(set(upto) <= set(ran) <= set(lint), said)
                self.assertNotIn("make check: ok", said)

    def test_a_slow_step_is_printed_in_its_place_and_the_others_do_not_wait_for_it(self):
        self.write("SLOW_claudemd-check", "")
        status, ran, said = self.check("FULL=1")
        self.assertEqual(status, 0, said)
        everything = self.steps(full=True, ratchet="--ratchet")
        self.assertEqual(self.printed(said), everything)
        ended = self.logged(self.log + ".done")
        # Every other step of the lint ended while the first was still waiting.
        self.assertEqual(ended[len(everything) - 3:], ["tools/claudemd-check"] + everything[-2:], ended)
        lines = [line.rstrip() for line in said.splitlines()]
        self.assertEqual(lines.index("tools/claudemd-check") + 1, lines.index("out: tools/claudemd-check"))
        self.assertLess(lines.index("err: tools/claudemd-check"), lines.index("tools/lint-integrity"))

    def peak(self, cpus, env=None):
        with open(os.path.join(self.top, "CPUS"), "w") as f:
            f.write(cpus)
        os.makedirs(os.path.join(self.top, "RUNNING"), exist_ok=True)
        status, ran, said = self.check("FULL=1", env=env)
        self.assertEqual(status, 0, said)
        self.assertEqual(self.printed(said), self.steps(full=True, ratchet="--ratchet"))
        return max(int(line) for line in self.logged(self.log + ".peak"))

    def test_no_more_steps_run_at_once_than_harness_limited_gives_cpus(self):
        self.assertEqual(self.peak("1"), 1)
        self.assertIn(self.peak("3"), (2, 3))
        self.assertGreater(self.peak("64"), 3)
        self.assertEqual(self.peak("64", env={"NASHI_CHECK_SERIAL": "1"}), 1)

    def test_without_a_number_of_cpus_nothing_is_run(self):
        for given, said in (("0", "printed no positive number of CPUs"), ("many", "printed no positive number of CPUs"), (None, "could not be run")):
            with self.subTest(given=given):
                if given is None:
                    os.unlink(os.path.join(self.top, "harness", "limited"))
                else:
                    with open(os.path.join(self.top, "CPUS"), "w") as f:
                        f.write(given)
                status, ran, output = self.check("FULL=1")
                self.assertEqual(status, 2, output)
                self.assertEqual(ran, [])
                self.assertIn("check-scope: nothing was run: harness/limited --limits " + said, output)
                self.assertIn("lint] Error 3", output)

    def test_an_interrupt_leaves_no_step_running(self):
        everything = self.steps(full=True, ratchet="--ratchet")
        for name in ("license-check", "test_build.py"):
            self.write("HANG_" + name, "")
        self.write("toolchain/tests/test_build.py", PYTHON_STEP.replace("if os.path.exists('SLOW_' + name):",
                   "if os.path.exists('HANG_' + name):\n    import subprocess\n    child = subprocess.Popen(['sleep', '300'])\n"
                   "    with open(log + '.pids', 'a') as f:\n        f.write('%d %d\\n' % (os.getpid(), child.pid))\n    child.wait()\n"
                   "if os.path.exists('SLOW_' + name):"))
        for number, whom in ((signal.SIGINT, "the group"), (signal.SIGTERM, "make")):
            with self.subTest(signal=number, to=whom):
                for log in (self.log, self.log + ".done", self.log + ".pids"):
                    if os.path.exists(log):
                        os.unlink(log)
                # A caller that can be interrupted, even where this suite runs with the signal ignored.
                make = subprocess.Popen(["make", "--no-print-directory", "-C", self.top, "check", "FULL=1"], env=self.env, stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, start_new_session=True,
                                        preexec_fn=lambda: [signal.signal(n, signal.SIG_DFL) for n in (signal.SIGINT, signal.SIGTERM)])
                try:
                    deadline = time.monotonic() + 120
                    while len(self.logged(self.log + ".pids")) < 2 or len(self.logged(self.log + ".done")) < len(everything) - 4:
                        self.assertLess(time.monotonic(), deadline, "the steps did not start")
                        time.sleep(0.1)
                    pids = [int(pid) for line in self.logged(self.log + ".pids") for pid in line.split()]
                    for pid in pids:
                        self.assertTrue(alive(pid), pid)
                    if whom == "make":
                        make.send_signal(number)
                    else:
                        os.killpg(make.pid, number)
                    said = make.communicate(timeout=60)[0].decode()
                finally:
                    if make.poll() is None:
                        os.killpg(make.pid, signal.SIGKILL)
                        make.wait()
                self.assertNotEqual(make.returncode, 0, said)
                self.assertNotIn("make check: ok", said)
                self.assertIn("check-scope: ended by signal %d: tools/license-check; python3 toolchain/tests/test_build.py" % number, said)
                # What had ended in order is printed, and nothing after the first that had not.
                self.assertEqual(self.printed(said), everything[:everything.index("tools/license-check")], said)
                deadline = time.monotonic() + 30
                while any(alive(pid) for pid in pids) and time.monotonic() < deadline:
                    time.sleep(0.1)
                self.assertEqual([pid for pid in pids if alive(pid)], [])


    def at_once(self, *steps, stdout=subprocess.PIPE):
        return subprocess.Popen([os.path.join(self.top, "tools", "check-scope"), "--at-once"] + list(steps), cwd=self.top, env=self.env,
                                stdout=stdout, stderr=subprocess.PIPE, stdin=subprocess.DEVNULL)

    def test_a_wrong_command_line_runs_nothing(self):
        for steps in ((), ("touch ran", ""), ("@", "touch ran"), ("touch ran", " "), ("touch ran\necho b",), ("touch ran", "@ ")):
            with self.subTest(steps=steps):
                done = self.at_once(*steps)
                out, err = done.communicate(timeout=60)
                self.assertEqual((done.returncode, out), (2, b""))
                self.assertIn(b"check-scope: --at-once takes one or more steps, each one line of a recipe", err)
                self.assertFalse(os.path.exists(os.path.join(self.top, "ran")))

    def test_a_signal_the_caller_ignores_ends_nothing(self):
        for number in (signal.SIGHUP, signal.SIGINT, signal.SIGQUIT, signal.SIGTERM):
            with self.subTest(signal=number):
                started = os.path.join(self.top, "started")
                if os.path.exists(started):
                    os.unlink(started)
                ignore = lambda: signal.signal(number, signal.SIG_IGN)
                done = subprocess.Popen([os.path.join(self.top, "tools", "check-scope"), "--at-once",
                                         "touch started; sleep 1; echo survived"], cwd=self.top, env=self.env,
                                        stdout=subprocess.PIPE, stderr=subprocess.PIPE, stdin=subprocess.DEVNULL, preexec_fn=ignore)
                try:
                    deadline = time.monotonic() + 60
                    while not os.path.exists(started):
                        self.assertLess(time.monotonic(), deadline, "the step did not start")
                        time.sleep(0.05)
                    done.send_signal(number)
                    out, err = done.communicate(timeout=60)
                finally:
                    if done.poll() is None:
                        done.kill()
                        done.wait()
                self.assertEqual((done.returncode, out.decode().splitlines()[-1:]), (0, ["survived"]), err)
                self.assertNotIn(b"ended by signal", err)

    def test_a_failure_of_the_tool_itself_leaves_no_step_running(self):
        # The output of the first step cannot be written: the reader is gone. The second step,
        # which started beside it, is ended with it.
        reader, writer = os.pipe()
        os.close(reader)
        try:
            done = self.at_once("while [ ! -s pid ]; do sleep 0.05; done; echo first", "sleep 300 & echo $! > pid; wait", stdout=writer)
        finally:
            os.close(writer)
        err = done.communicate(timeout=60)[1].decode()
        self.assertEqual(done.returncode, 4, err)
        self.assertTrue(err.startswith("check-scope: the steps could not be run at once: internal error (BrokenPipeError: "), err)
        self.assertNotIn("scope could not be worked out", err)
        with open(os.path.join(self.top, "pid")) as f:
            pid = int(f.read())
        deadline = time.monotonic() + 30
        while alive(pid) and time.monotonic() < deadline:
            time.sleep(0.1)
        self.assertFalse(alive(pid))


def alive(pid):
    """Whether the process runs (a zombie has ended)."""
    try:
        with open("/proc/%d/stat" % pid) as f:
            return f.read().rsplit(")", 1)[1].split()[0] != "Z"
    except FileNotFoundError:
        return False


class Coverage(unittest.TestCase):
    """A change of what a step of `make check` runs or reads selects that step: the cases in
    which a judge outside the changed path's own tests would break unseen."""

    @classmethod
    def setUpClass(cls):
        cls.package = scope.Package(REPO)

    def selects(self, path, group):
        decided = scope.decide(REPO, [path], package=lambda: self.package)
        return decided.full or group in decided.groups

    def test_the_script_of_every_step_selects_its_step(self):
        for group, commands in MakeCheck.BY_GROUP.items():
            for command in commands:
                script = [word for word in command.split() if word != "python3"][0]
                with self.subTest(script=script):
                    self.assertTrue(os.path.isfile(os.path.join(REPO, script)), script)
                    self.assertTrue(self.selects(script, group), "%s does not select %s" % (script, group))
                    self.assertNotIn("no rule covers", " ".join(scope.decide(REPO, [script], package=lambda: self.package).reasons))
        for command in MakeCheck.JUDGES + ["tools/conform --ratchet", "tools/check-scope", MakeCheck.APART["judges"]]:
            script = [word for word in command.split() if word not in ("python3", "-B")][0]
            with self.subTest(script=script):
                self.assertTrue(os.path.isfile(os.path.join(REPO, script)), script)
                decided = scope.decide(REPO, [script], package=lambda: self.package)
                self.assertTrue(decided.full, script)
                self.assertIn("is a judge", decided.reasons[0])
        self.assertTrue(self.selects("harness/tests/test_api_docs_merge.py", "harness"))

    def test_what_a_group_s_tests_read_selects_the_group(self):
        # Files of the repository that the tests of a group open (seen by tracing them), each
        # outside the directory of the tests themselves.
        reads = {
            "harness": ["harness/CYCLE.md", "harness/item", "harness/merge-request", "harness/critical-paths.txt", "harness/git-hooks/commit-msg",
                        "harness/shards", "tools/next-work", "tools/api-docs-merge", "tools/readme-status", "tools/conform", "tools/comparator/judge.py",
                        "tools/comparator/test_conform.py", ".claude/workflows/area-loop.js", ".claude/workflows/task-loop.js", ".claude/agents/nashi-reviewer.md",
                        ".claude/agents/nashi-spec-author.md", ".claude/hooks/pretool.py", "RULEBOOK.md", "tools/check-scope", "Makefile", "Package.swift",
                        "harness/env.sh", ".gitattributes"],
            "toolchain": ["toolchain/build", "toolchain/fetch", "toolchain/PINS.json", "toolchain/acceptance/run", "toolchain/acceptance/tests.json",
                          "toolchain/tests/test_target.py", "toolchain/tests/target/Conditions.swift", "toolchain/patches/swift/0001-Basic-recognize-the-Nashi-target-and-name-its-platfo.patch",
                          "toolchain/acceptance/4-ios-conditions/OSCondition.swift", "toolchain/SWIFT_VERSION"],
            "apps": ["tools/api-usage/run", "tools/api-usage/Sources/ApiUsageCore/Scan.swift", "apps/PINS.json", "docs/api-usage.md", "harness/build-request"],
            "swift": ["Sources/NashiRuntime/Unimplemented.swift", "Sources/Combine/Just.swift", "Tests/NashiRuntimeTests/UnimplementedTests.swift",
                      "conformance/ProbeKit/Sources/Recorder.swift", "conformance/ProbeKit/Tests/RecorderTests.swift", "oracle/OracleHost/Sources/Core/HostRun.swift",
                      "oracle/OracleHost/Tests/HostRunTests.swift", "tools/api-usage/Tests/ApiUsageTests.swift", "Package.swift", "harness/build-daemon",
                      "conformance/ProbeKit/check-suites", "toolchain/SWIFT_VERSION"],
        }
        self.assertEqual(sorted(reads), sorted(GROUPS))
        # What the tests that only the full run runs read, beyond the judges themselves: the
        # oracle's tests and the comparator's run the daemon, and the oracle's read the hook; the
        # runner's read the runtime's trap report.
        for path in ("harness/oracle-daemon", "harness/oracle-request", "oracle/OracleHost/run.py", "oracle/run.sh", ".claude/hooks/pretool.py",
                     "tools/gen-registry", "tools/comparator/README.md", "harness/env.sh", "harness/build-request", "Makefile"):
            with self.subTest(judges=path):
                self.assertTrue(scope.decide(REPO, [path], package=lambda: self.package).full, path)
        decided = scope.decide(REPO, ["Sources/NashiRuntime/Unimplemented.swift"], package=lambda: self.package)
        self.assertEqual(decided.conform(), "*", "the runner's own tests read the runtime's trap report; only the ratchet over every module runs them")
        for group, paths in reads.items():
            for path in paths:
                with self.subTest(group=group, path=path):
                    self.assertTrue(self.selects(path, group), "%s does not select %s" % (path, group))


if __name__ == "__main__":
    unittest.main()
