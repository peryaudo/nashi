#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the standard library of the Nashi target, run by `make check` through test_build.py.

toolchain/build builds the standard library for <arch>-nashi-linux-gnu with Objective-C interop,
against the Objective-C runtime of ThirdParty/objc4, and keeps it with the compiler
(`good_stdlib` there; its docstring, "The standard library of the target"). These tests take
the kept compiler and the kept clang as test_target.py and test_objc_metadata.py do, and give
`swiftc` the triple and nothing else of the toolchain: no resource directory, no search path, no
library. Programs are compiled, linked by swiftc's driver, and run.

- stdlib/Pure.swift imports nothing and prints what does not depend on the platform. It is built
  for the target, unoptimized and optimized, and for the Linux host, whose standard library has
  no Objective-C interop; all must print stdlib/Pure.expected, which is what the program prints
  when the official toolchain of the pinned release builds it for Linux.
- stdlib/interop/ is a program of Swift and Objective-C: Swift classes as Objective-C classes
  (named, mangled, generic, without an Objective-C ancestor), Objective-C objects in Swift,
  dispatch through AnyObject, casts that ask the Objective-C runtime, weak references and
  uniqueness across the two, `_ObjectiveCBridgeable` and the box of a value that is not
  bridgeable. It counts its checks; the number is written here. It declares the root class and
  the runtime's functions by hand and uses no Foundation: the target has none yet, so what
  the standard library does only with Foundation's classes (a String as an NSString, an Array as
  an NSArray, an Error as an NSError) is not tried here.
- The driver compiles for the target with interop on, as the frontend does.
- The library is usable at every deployment version: a client that compiles for an earlier iOS
  version than the pinned one imports it, where a module built here without library evolution
  is refused. `#available` is answered at run time for the version of oracle/ORACLE_ENV.json.
  A source is compiled for such a triple and linked for the triple without a version: the
  driver hands the triple to clang as it is written, and clang finds no C library for one with
  a version, so a link for it fails (`program_deployed_to` below).

The Objective-C runtime has a messenger for aarch64 alone, so no job of toolchain/build ends
with status 0 on another machine, and every test here fails there and says so.
"""
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCES = os.path.join(HERE, "stdlib")
SECONDS = 600
CHECKS = 57
NO_IMPLICIT = ("-Xfrontend", "-disable-implicit-concurrency-module-import",
               "-Xfrontend", "-disable-implicit-string-processing-module-import")
INTEROP_FLAGS = NO_IMPLICIT + ("-Xfrontend", "-disable-objc-attr-requires-foundation-module", "-module-name", "STInterop")

sys.path.insert(0, HERE)
import test_objc4  # noqa: E402
import test_target  # noqa: E402


class Case(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        tool = test_target.load_tool()
        build = os.path.join(tool.toolchain_dir(), "build")
        with open(test_target.PINS) as f:
            (pin,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "swift"]
        swiftc, problem = test_target.compiler_to_try(tool, build, pin, test_target.PATCHES)
        if problem is not None:
            raise AssertionError(problem)
        advice = "; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)"
        try:
            cls.swiftc, cls.triple = tool.good_stdlib(build)
            cls.clang = tool.good_clang(build)
        except tool.Failed as error:
            raise AssertionError(str(error) + advice)
        if cls.swiftc != swiftc:
            raise AssertionError("the standard library is that of %s, and the compiler to try is %s" % (cls.swiftc, swiftc))
        cls.tool, cls.arch = tool, platform.machine()
        cls.home = os.path.join(os.path.dirname(os.path.dirname(swiftc)), "lib", "swift", tool.SUBDIR)
        cls.version = test_target.oracle_ios_version()
        cls.work = tempfile.mkdtemp(prefix="nashi-stdlib-test-")
        cls.addClassCleanup(shutil.rmtree, cls.work, True)

    def run_command(self, command, cwd=None):
        return subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=cwd or self.work)

    def checked(self, command, cwd=None):
        """(stdout, stderr) of a command that must end with status 0."""
        run = self.run_command(command, cwd)
        self.assertEqual(run.returncode, 0, "%s\n%s%s" % (" ".join(command), run.stdout, run.stderr))
        return run.stdout, run.stderr

    def directory(self, name):
        path = os.path.join(self.work, name)
        os.makedirs(path, exist_ok=True)
        return path

    def source(self, directory, name, text):
        path = os.path.join(directory, name)
        with open(path, "w") as f:
            f.write(text)
        return path

    def program(self, name, sources, *flags, triple=None):
        """Compile and link the program `name` with swiftc's driver, for the target or for `triple`; its path."""
        directory = self.directory(name)
        target = os.path.join(directory, name)
        self.checked([self.swiftc, "-target", triple or self.triple, *flags, *sources, "-o", target], cwd=directory)
        return target

    def program_deployed_to(self, version, name, source, *flags):
        """Compile `source` for the target at the iOS `version` and link it for the target; the program.

        The two steps are apart because the driver cannot link for a triple with a version: it gives
        the triple to clang as it is, and clang finds no C library for `<arch>-nashi-linux<version>-gnu`.
        """
        directory = self.directory(name)
        obj = os.path.join(directory, name + ".o")
        self.checked([self.swiftc, "-target", test_target.nashi_triple(self.arch, version), *flags, "-module-name", "main",
                      "-c", source, "-o", obj], cwd=directory)
        return self.program(name, [obj])

    def output(self, program, *args):
        """What a program that must end with status 0 wrote to standard output, run in an empty directory."""
        out, err = self.checked([program, *args], cwd=self.directory("empty"))
        return out


class Library(Case):
    def test_the_kept_compiler_has_the_modules_and_libraries_of_the_target(self):
        present = set()
        for directory, names, files in os.walk(self.home):
            present.update(os.path.relpath(os.path.join(directory, name), self.home) for name in files)
        for name in ("Swift.swiftmodule/%s.swiftmodule" % self.triple, "SwiftOnoneSupport.swiftmodule/%s.swiftmodule" % self.triple,
                     "libswiftCore.so", "libswiftSwiftOnoneSupport.so", "libobjc.so", "libBlocksRuntime.so",
                     self.arch + "/libswiftCore.so", self.arch + "/swiftrt.o", self.arch + "/objcrt.o",
                     self.arch + "/libobjc.so", self.arch + "/libBlocksRuntime.so"):
            self.assertIn(name, present)

    def test_the_library_is_linked_against_the_objective_c_runtime_beside_it_and_registers_its_classes(self):
        clang, problem = test_objc4.pinned_clang()
        self.assertIsNone(problem, problem)
        readelf, nm = (os.path.join(os.path.dirname(clang), name) for name in ("llvm-readelf", "llvm-nm"))
        for library in (os.path.join(self.home, "libswiftCore.so"), os.path.join(self.home, self.arch, "libswiftCore.so")):
            with self.subTest(library=library):
                dynamic, _ = self.checked([readelf, "-d", library])
                needed = re.findall(r"\(NEEDED\)\s+Shared library: \[(.+)\]", dynamic)
                (soname,) = re.findall(r"\(SONAME\)\s+Library soname: \[(.+)\]",
                                       self.checked([readelf, "-d", os.path.join(os.path.dirname(library), "libobjc.so")])[0])
                self.assertIn(soname, needed)
                self.assertIn("libBlocksRuntime.so", needed)
                # The two are loaded from where the library lies, so each must lie there under the name asked for.
                self.assertEqual(re.findall(r"\((?:RUNPATH|RPATH)\)\s+Library r(?:un)?path: \[(.+)\]", dynamic), ["$ORIGIN"])
                for name in (soname, "libBlocksRuntime.so"):
                    self.assertTrue(os.path.isfile(os.path.join(os.path.dirname(library), name)), name)
                symbols, _ = self.checked([nm, "-D", "--defined-only", library])
                defined = {line.split()[-1] for line in symbols.splitlines() if line.strip()}
                # The root class of Swift's own classes, the check `#available` compiles to, a bridging entry point.
                for symbol in ("OBJC_CLASS_$__TtCs12_SwiftObject", "__isPlatformVersionAtLeast", "swift_bridgeObjectRetain",
                               "_swift_stdlib_bridgeErrorToNSError"):
                    self.assertIn(symbol, defined)
                sections, _ = self.checked([readelf, "-S", "-W", library])
                self.assertRegex(sections, r"\sobjc_classlist\s")
                undefined, _ = self.checked([nm, "-D", "--undefined-only", library])
                # Foundation and CoreFoundation are looked up at run time: the library loads without them.
                wanted = {line.split()[-1] for line in undefined.splitlines() if line.strip()}
                self.assertIn("objc_msgSend", wanted)
                self.assertEqual(sorted(name for name in wanted if re.search(r"(^|_)(NS|CF)[A-Z]|^OBJC_", name)),
                                 ["OBJC_CLASS_$_NSObject", "OBJC_METACLASS_$_NSObject"])  # the root class, of the Objective-C runtime


class Programs(Case):
    def test_a_program_of_the_standard_library_alone_prints_the_same_for_the_target_and_for_the_host(self):
        with open(os.path.join(SOURCES, "Pure.expected")) as f:
            expected = f.read()
        self.assertGreater(expected.count("\n"), 25)
        source = os.path.join(SOURCES, "Pure.swift")
        for name, triple, flags in (("pure-target", self.triple, ("-Onone",)), ("pure-target-optimized", self.triple, ("-O",)),
                                    ("pure-host", "%s-unknown-linux-gnu" % self.arch, ("-Onone",))):
            with self.subTest(triple=triple, flags=flags):
                program = self.program(name, [source], *NO_IMPLICIT, "-module-name", "Pure", *flags, triple=triple)
                self.assertEqual(self.output(program, "one", "two"), expected)

    def test_the_triple_alone_is_enough_to_compile_link_and_run(self):
        directory = self.directory("hello")
        source = self.source(directory, "hello.swift", 'print("hello from", ["nashi"].count, "target")\n')
        run = self.run_command([self.swiftc, "-target", self.triple, source, "-o", os.path.join(directory, "hello")], cwd=directory)
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertNotIn("error:", run.stderr)
        self.assertEqual(self.output(os.path.join(directory, "hello")), "hello from 1 target\n")

    def interop(self, name, *flags):
        directory = self.directory(name)
        helpers = os.path.join(directory, "helpers.o")
        out, err = self.checked([self.clang, "-target", self.triple, "-fobjc-arc", "-O1", "-Wall", "-Werror", "-c",
                                 os.path.join(SOURCES, "interop", "helpers.m"), "-o", helpers])
        return self.program(name, [os.path.join(SOURCES, "interop", "main.swift"), helpers], *INTEROP_FLAGS, *flags,
                            "-import-objc-header", os.path.join(SOURCES, "interop", "Interop.h"))

    def test_swift_and_objective_c_work_on_each_others_objects(self):
        for name, flags in (("interop", ("-Onone",)), ("interop-optimized", ("-O",))):
            with self.subTest(flags=flags):
                self.assertEqual(self.output(self.interop(name, *flags)), "checks: %d\n" % CHECKS)

    def test_the_interop_program_reports_a_check_that_fails(self):
        # What the test above rests on: a wrong answer is printed, and the count alone does not pass.
        directory = self.directory("interop-wrong")
        with open(os.path.join(SOURCES, "interop", "main.swift")) as f:
            text = f.read()
        right = 'check(STSendTwice(doubler, 21) == 42, "Objective-C calls the @objc method")'
        self.assertEqual(text.count(right), 1)
        main = self.source(directory, "main.swift", text.replace(right, right.replace("== 42", "== 43")))
        helpers = os.path.join(directory, "helpers.o")
        self.checked([self.clang, "-target", self.triple, "-fobjc-arc", "-c", os.path.join(SOURCES, "interop", "helpers.m"), "-o", helpers])
        program = self.program("interop-wrong", [main, helpers], *INTEROP_FLAGS, "-Onone",
                               "-import-objc-header", os.path.join(SOURCES, "interop", "Interop.h"))
        out = self.output(program)
        self.assertRegex(out, r"\AFAILED \(main\.swift:[0-9]+\): Objective-C calls the @objc method\nchecks: %d\n\Z" % CHECKS)


class Driver(Case):
    def conditions(self, triple):
        out, err = self.checked([self.swiftc, "-typecheck", "-parse-stdlib", "-target", triple, test_target.CONDITIONS])
        return dict(test_target.WARNING.findall(err))

    def test_the_driver_compiles_for_the_target_with_objc_interop_as_the_frontend_does(self):
        for arch in ("aarch64", "x86_64"):
            with self.subTest(arch=arch):
                found = self.conditions(test_target.nashi_triple(arch))
                self.assertEqual((found["_runtime(_ObjC)"], found["_runtime(_Native)"], found["os(iOS)"]), ("true", "false", "true"))
                found = self.conditions("%s-unknown-linux-gnu" % arch)
                self.assertEqual((found["_runtime(_ObjC)"], found["_runtime(_Native)"], found["os(iOS)"]), ("false", "true", "false"))

    def test_objc_interop_can_still_be_turned_off_through_the_driver(self):
        out, err = self.checked([self.swiftc, "-typecheck", "-parse-stdlib", "-target", self.triple, "-Xfrontend", "-disable-objc-interop",
                                 test_target.CONDITIONS])
        self.assertEqual(dict(test_target.WARNING.findall(err))["_runtime(_ObjC)"], "false")


class Versions(Case):
    def test_a_client_of_an_earlier_ios_version_imports_the_library_where_a_module_without_evolution_is_refused(self):
        directory = self.directory("versions")
        earlier = test_target.nashi_triple(self.arch, "17.0")
        module = self.source(directory, "Lib.swift", "public func answer() -> Int { 42 }\n")
        client = self.source(directory, "client.swift", "import Lib\nprint(answer(), [1, 2].count)\n")
        for name, flags in (("fragile", ()), ("resilient", ("-enable-library-evolution",))):
            home = self.directory(os.path.join("versions", name))
            self.checked([self.swiftc, "-target", self.triple, *NO_IMPLICIT, "-parse-as-library", "-emit-module", "-module-name", "Lib",
                          *flags, module, "-emit-module-path", os.path.join(home, "Lib.swiftmodule")])
            run = self.run_command([self.swiftc, "-typecheck", "-target", earlier, *NO_IMPLICIT, "-I", home, client])
            with self.subTest(module=name):
                if name == "fragile":
                    # The standard library was made for the same triple as this module, and passes where it does not.
                    self.assertNotEqual(run.returncode, 0)
                    self.assertRegex(run.stderr, r"error: compiling for iOS 17\.0, but module 'Lib' has a minimum deployment "
                                                 r"target of iOS %s" % re.escape(self.version))
                    self.assertNotIn("module 'Swift'", run.stderr)
                else:
                    self.assertEqual(run.returncode, 0, run.stderr)
                    self.assertNotIn("error:", run.stderr)

    def test_a_program_compiled_for_an_earlier_ios_version_links_and_runs(self):
        directory = self.directory("earlier")
        source = self.source(directory, "main.swift", 'print("deployed to an earlier version:", [3, 1, 2].sorted())\n')
        program = self.program_deployed_to("17.0", "earlier", source, *NO_IMPLICIT)
        self.assertEqual(self.output(program), "deployed to an earlier version: [1, 2, 3]\n")

    def asked(self):
        """The versions a program asks `#available` for, with the answer of the pinned iOS version."""
        major, minor = (int(part) for part in self.version.split("."))
        return [("17.0", True), ("%d.%d" % (major, minor), True), ("%d.%d.1" % (major, minor), False),
                ("%d.%d" % (major, minor + 1), False), ("%d.0" % (major + 1), False), ("%d.0" % major, True), ("18.6", True)]

    def test_available_is_answered_at_run_time_for_the_pinned_ios_version(self):
        directory = self.directory("available")
        lines = ['if #available(iOS %s, *) { print("%s true") } else { print("%s false") }' % (version, version, version)
                 for version, answer in self.asked()]
        source = self.source(directory, "main.swift", "\n".join(lines) + "\n")
        expected = "".join("%s %s\n" % (version, "true" if answer else "false") for version, answer in self.asked())
        # Deployed to 17.0 every later version is asked at run time; at the default only those after the pinned one.
        for flags in (("-Onone",), ("-O",)):
            with self.subTest(deployed="17.0", flags=flags):
                program = self.program_deployed_to("17.0", "available-earlier" + flags[0], source, *NO_IMPLICIT, *flags)
                self.assertEqual(self.output(program), expected)
            with self.subTest(deployed=self.version, flags=flags):
                self.assertEqual(self.output(self.program("available" + flags[0], [source], *NO_IMPLICIT, *flags)), expected)

    def test_available_compiles_to_the_check_of_the_platform_ios(self):
        directory = self.directory("available-ir")
        source = self.source(directory, "main.swift", 'if #available(iOS 99.5, *) { print("later") }\n')
        out, err = self.checked([self.swiftc, "-frontend", "-emit-ir", "-target", self.triple,
                                 "-disable-implicit-concurrency-module-import", "-disable-implicit-string-processing-module-import",
                                 source, "-o", "-"])
        # The check of the standard library is compiled into the client, with the platform the client is compiled for.
        self.assertRegex(out, r"call swiftcc i1 @\"\$ss31_stdlib_isOSVersionAtLeast_AEIC\w+\"\(i64 99, i64 5, i64 0\)")
        self.assertEqual(re.findall(r"call i32 @__isPlatformVersionAtLeast\(i32 ([0-9]+), ", out), ["2"])  # 2: PLATFORM_IOS


if __name__ == "__main__":
    unittest.main()
