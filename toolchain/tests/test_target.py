#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the target the patch series defines, run by `make check` through test_build.py.

They run the compiler that toolchain/build kept of the last job that ended with status 0 in
$NASHI_TOOLCHAIN_DIR/build, as a frontend, and link and run nothing: for <arch>-nashi-linux-gnu, aarch64 and x86_64, `#if os(iOS)` is true and
os(Linux) false, Objective-C interop is on by default, the platform is `nashi`, the object file
is ELF, and the `os(iOS)` part of acceptance test 4 (toolchain/acceptance/4-ios-conditions/
OSCondition.swift) passes the type checker, which stops at its `#error` for a plain Linux triple.

The compiler is the copy that toolchain/build's record (build/nashi-built.json) names as `kept`.
The build tree is shared and a job builds in place, so the compiler in the tree is not what is
tried: the record and the copy stay as they are while a job runs and after one that failed or
was killed, and so does what these tests say (`compiler_to_try` below). Only a record without
`kept`, of the tool before it kept copies, stands for the compiler in the tree; a job that
begins on it keeps a copy first and rewrites it. The compiler is tried only if
the record says that it was built from the pinned commit and from a series that begins with
every patch of toolchain/patches as it is in this tree (`unusable` below decides that). Without
such a compiler every test here fails, and the failure says whether a job is running: wait for
it, or build first (toolchain/README.md). A compiler built from a longer
series is tried as it is, so that a tree whose series is behind the one that was built can still
be judged. In the longer series the same patches have other subjects (`[PATCH 1/4]` for
`[PATCH 1/3]`) and so other digests: the patches of this tree are compared as `git format-patch`
writes them in a series of the length that was built (`renumbered` of toolchain/build).

No standard library exists for the target yet, so the sources given to the frontend either need
none (target/Conditions.swift, with -parse-stdlib) or are checked against a module named Swift
that is compiled here from target/MinimalStdlib.swift.
"""
import hashlib
import importlib.machinery
import importlib.util
import json
import os
import platform
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TOOL = os.path.join(ROOT, "toolchain", "build")
PINS = os.path.join(ROOT, "toolchain", "PINS.json")
PATCHES = os.path.join(ROOT, "toolchain", "patches")
CONDITIONS = os.path.join(HERE, "target", "Conditions.swift")
STDLIB = os.path.join(HERE, "target", "MinimalStdlib.swift")
OS_CONDITION = os.path.join(ROOT, "toolchain", "acceptance", "4-ios-conditions", "OSCondition.swift")
SECONDS = 300
NASHI = {"aarch64-nashi-linux-gnu": ("aarch64", "arm64", 183), "x86_64-nashi-linux-gnu": ("x86_64", "x86_64", 62)}
NO_IMPLICIT = ("-disable-implicit-concurrency-module-import", "-disable-implicit-string-processing-module-import")
WARNING = re.compile(r"^\S*Conditions\.swift:[0-9]+:[0-9]+: warning: (\S+)=(true|false)$", re.M)


def load_tool():
    loader = importlib.machinery.SourceFileLoader("nashi_toolchain_build_for_target", TOOL)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    loader.exec_module(module)
    return module


def conditions_of(triple_os, arch, objc):
    """What Conditions.swift must report for a 64-bit little-endian target."""
    return {"os(iOS)": triple_os == "iOS", "os(anyAppleOS)": triple_os == "iOS", "os(Linux)": triple_os == "Linux",
            "os(Android)": triple_os == "Android", "os(macOS)": False, "_runtime(_ObjC)": objc, "_runtime(_Native)": not objc,
            "arch(arm64)": arch == "arm64", "arch(x86_64)": arch == "x86_64", "targetEnvironment(simulator)": False,
            "_endian(little)": True, "_pointerBitWidth(_64)": True}


def unusable(tool, built, swiftc, pin, patches):
    """Why the compiler `swiftc` with the record `built` cannot be tried in a tree whose swift series is
    the directory `patches` on the pinned commit `pin`; None when it can.
    """
    if not isinstance(built, dict) or built.get("schema") != 1 or built.get("compiler") != swiftc:
        return "the record is not the record of %s" % swiftc
    source = built["sources"]["swift"]
    if source["base"] != pin:
        return "the compiler was built from swift at %s, and the pin is %s" % (source["base"], pin)
    wanted = []
    for name, path, digest in tool.series(patches)["swift"]:
        with open(path, "rb") as f:
            wanted.append({"name": name, "sha256": hashlib.sha256(tool.renumbered(f.read(), len(source["patches"]))).hexdigest()})
    if len(source["patches"]) < len(wanted) or source["patches"][:len(wanted)] != wanted:
        return ("the compiler was built from the series %s, which does not begin with the series of this tree, %s"
                % ([p["name"] for p in source["patches"]], [p["name"] for p in wanted]))
    return None


def job_runs(tool, build):
    """True while a job of toolchain/build holds the lock of the build tree `build`."""
    try:
        lock = tool.open_regular(os.path.join(build, tool.LOCK_NAME), os.O_RDONLY)
    except FileNotFoundError:
        return False
    try:
        return tool.locked(lock)
    finally:
        os.close(lock)


def compiler_to_try(tool, build, pin, patches):
    """(the compiler to try, None), or (None, why there is none and what to do), for the build tree
    `build` and a tree whose swift series is the directory `patches` on the pinned commit `pin`.

    The compiler is the one toolchain/build's record names (`good_compiler` there), whether or not a job runs.
    """
    try:
        swiftc, built = tool.good_compiler(build)
        problem = unusable(tool, built, tool.compiler_path(build), pin, patches)
    except tool.Failed as error:
        problem = str(error)
    except (KeyError, TypeError, AttributeError) as error:
        problem = "%s lacks what a record of schema 1 holds (%s: %s)" % (os.path.join(build, tool.BUILT_NAME), type(error).__name__, error)
    if problem is None:
        return swiftc, None
    if job_runs(tool, build):
        return None, problem + "; a job of toolchain/build is running: wait for its exit line with status 0 (toolchain/build --status)"
    return None, problem + "; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)"


class Target(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tool = load_tool()
        with open(PINS) as f:
            (pin,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "swift"]
        cls.swiftc, problem = compiler_to_try(tool, os.path.join(tool.toolchain_dir(), "build"), pin, PATCHES)
        if problem is not None:
            raise AssertionError(problem)
        cls.work = tempfile.TemporaryDirectory(prefix="nashi-target-test-")
        cls.addClassCleanup(cls.work.cleanup)

    def frontend(self, *args):
        run = subprocess.run((self.swiftc, "-frontend") + args, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                             timeout=SECONDS, cwd=self.work.name)
        return run.returncode, run.stdout, run.stderr

    def conditions(self, triple, *flags):
        status, out, err = self.frontend("-typecheck", "-parse-stdlib", "-diagnostic-style", "llvm", "-target", triple, *flags,
                                         CONDITIONS)
        self.assertEqual(status, 0, err)
        found = WARNING.findall(err)
        self.assertEqual(len(found), len(dict(found)), "a condition was reported twice:\n" + err)
        self.assertNotIn("error:", err)
        return {name: value == "true" for name, value in found}

    def minimal_stdlib(self, triple, *flags):
        """A directory with a module Swift for `triple`, compiled from MinimalStdlib.swift."""
        directory = os.path.join(self.work.name, "stdlib-%s-%d" % (triple, len(os.listdir(self.work.name))))
        os.mkdir(directory)
        status, out, err = self.frontend("-emit-module", "-parse-stdlib", "-module-name", "Swift", "-target", triple, *flags,
                                         "-o", os.path.join(directory, "Swift.swiftmodule"), STDLIB)
        self.assertEqual((status, err), (0, ""))
        return directory

    def test_the_conditions_of_the_nashi_target_are_those_of_ios_with_objective_c_interop(self):
        for triple, (arch, condition_arch, machine) in NASHI.items():
            with self.subTest(triple=triple):
                self.assertEqual(self.conditions(triple), conditions_of("iOS", condition_arch, objc=True))
        self.assertEqual(self.conditions("arm64-nashi-linux-gnu"), conditions_of("iOS", "arm64", objc=True))

    def test_the_os_and_runtime_conditions_equal_those_of_an_ios_device_triple(self):
        nashi, ios = self.conditions("aarch64-nashi-linux-gnu"), self.conditions("arm64-apple-ios17.0")
        self.assertEqual(nashi, ios)
        self.assertTrue(nashi["os(iOS)"] and nashi["_runtime(_ObjC)"])

    def test_other_linux_triples_keep_their_conditions(self):
        for triple, triple_os, arch in (("aarch64-unknown-linux-gnu", "Linux", "arm64"), ("x86_64-unknown-linux-gnu", "Linux", "x86_64"),
                                        ("aarch64-nashi-linux-musl", "Linux", "arm64"), ("aarch64-nashi-linux-android", "Android", "arm64"),
                                        ("aarch64-nashiX-linux-gnu", "Linux", "arm64"), ("aarch64-Nashi-linux-gnu", "Linux", "arm64"),
                                        ("aarch64-pc-linux-gnu", "Linux", "arm64")):
            with self.subTest(triple=triple):
                self.assertEqual(self.conditions(triple), conditions_of(triple_os, arch, objc=False))

    def test_objective_c_interop_can_still_be_turned_off_and_on_by_flag(self):
        self.assertEqual(self.conditions("aarch64-nashi-linux-gnu", "-disable-objc-interop"), conditions_of("iOS", "arm64", objc=False))
        self.assertEqual(self.conditions("aarch64-unknown-linux-gnu", "-enable-objc-interop"), conditions_of("Linux", "arm64", objc=True))

    def test_the_platform_of_the_target_is_nashi_and_the_triple_is_kept(self):
        for triple, (arch, condition_arch, machine) in NASHI.items():
            with self.subTest(triple=triple):
                status, out, err = self.frontend("-print-target-info", "-target", triple)
                self.assertEqual(status, 0, err)
                info = json.loads(out)
                target = info["target"]
                self.assertEqual({key: target[key] for key in ("triple", "unversionedTriple", "moduleTriple", "platform", "arch",
                                                               "pointerWidthInBits")},
                                 {"triple": triple, "unversionedTriple": triple, "moduleTriple": triple, "platform": "nashi",
                                  "arch": arch, "pointerWidthInBits": 64})
                resources = info["paths"]["runtimeResourcePath"]
                self.assertEqual(info["paths"]["runtimeLibraryPaths"], [os.path.join(resources, "nashi")])
        status, out, err = self.frontend("-print-target-info", "-target", "aarch64-unknown-linux-gnu")
        self.assertEqual((status, json.loads(out)["target"]["platform"]), (0, "linux"))

    def test_the_frontend_compiles_the_os_part_of_acceptance_test_4_for_the_target(self):
        for triple in NASHI:
            with self.subTest(triple=triple):
                stdlib = self.minimal_stdlib(triple)
                status, out, err = self.frontend("-typecheck", "-target", triple, "-I", stdlib, *NO_IMPLICIT, OS_CONDITION)
                self.assertEqual((status, out, err), (0, "", ""))
                dumped = self.frontend("-dump-ast", "-target", triple, "-I", stdlib, *NO_IMPLICIT, OS_CONDITION)
                self.assertEqual(dumped[0], 0, dumped[2])
                self.assertIn("osConditionBranch", dumped[1])

    def test_the_same_source_stops_at_its_error_for_a_plain_linux_triple(self):
        for triple in ("%s-unknown-linux-gnu" % arch for arch in ("aarch64", "x86_64")):
            with self.subTest(triple=triple):
                stdlib = self.minimal_stdlib(triple)
                status, out, err = self.frontend("-typecheck", "-diagnostic-style", "llvm", "-target", triple, "-I", stdlib,
                                                 *NO_IMPLICIT, OS_CONDITION)
                self.assertEqual(status, 1, err)
                self.assertEqual(re.findall(r"error: .*", err), ["error: os(iOS) is false for this target"])

    def test_the_object_file_of_the_target_is_elf_for_its_architecture(self):
        for triple, (arch, condition_arch, machine) in NASHI.items():
            with self.subTest(triple=triple):
                stdlib = self.minimal_stdlib(triple)
                source, object_ = os.path.join(self.work.name, "empty-%s.swift" % arch), os.path.join(self.work.name, "%s.o" % arch)
                with open(source, "w") as f:
                    f.write("public func nashiTargetProbe() {}\n")
                status, out, err = self.frontend("-c", "-O", "-parse-as-library", "-module-name", "Probe", "-target", triple,
                                                 "-I", stdlib, *NO_IMPLICIT, source, "-o", object_)
                self.assertEqual((status, err), (0, ""))
                with open(object_, "rb") as f:
                    header = f.read(20)
                self.assertEqual(header[:6], b"\x7fELF\x02\x01", "not a 64-bit little-endian ELF file")
                self.assertEqual(int.from_bytes(header[16:18], "little"), 1, "not a relocatable object")
                self.assertEqual(int.from_bytes(header[18:20], "little"), machine)


if __name__ == "__main__":
    unittest.main()
