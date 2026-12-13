#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the standard library of the Nashi target, run by `make check` through test_build.py.

toolchain/build builds the standard library for <arch>-nashi-linux-gnu with Objective-C interop,
against the Objective-C runtime of ThirdParty/objc4, and keeps it with the compiler
(`good_stdlib` there; its docstring, "The standard library of the target"). These tests take
the kept compiler and the kept clang as test_target.py and test_objc_metadata.py do, and give
`swiftc` the triple and nothing else of the toolchain: no resource directory, no search path, no
library, and no flag that turns off the modules swiftc imports by itself. Programs are compiled,
linked by swiftc's driver, and run.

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
- stdlib/Overlays.swift is a program of what the library holds beside the core: `async` code,
  regex literals and the overlay of the C library (`import Glibc`). `swiftc -target <triple>`
  alone compiles and links it without a word from the compiler or the linker, for the pinned
  iOS version and for an earlier one, and it prints stdlib/Overlays.expected for the target as
  for the host. stdlib/Modules.swift does the same for Synchronization, Observation and
  RegexBuilder, with stdlib/Modules.expected. Each expected file is what the program printed
  for the Linux host, read line by line against the source.
- stdlib/tasks/ is a program of Swift and Objective-C for what Concurrency does with the
  Objective-C runtime: the autorelease pool of every job, Objective-C objects in tasks, a
  completion handler of Objective-C awaited by Swift, and an `async` method of Swift called by
  Objective-C. It counts its checks as the interop program does. Its link names the Blocks
  runtime (`-lBlocksRuntime`): Swift calls it for the completion handlers, and the driver puts
  only the Objective-C runtime on the link line.
- The libraries: every module of the target with its library, each loaded from beside the
  others; one libdispatch and one Blocks runtime, the host's; the overlay of the C library
  declaring for the target what it declares for Linux; Concurrency asking for nothing that
  only Apple's libdispatch has.
- The driver compiles for the target with interop on, as the frontend does, says nothing of a
  driver it is not, and hands its command line to no other driver.
- The library is usable at every deployment version: a client that compiles for an earlier iOS
  version than the pinned one imports it, where a module built here without library evolution
  is refused. `#available` is answered at run time for the version of oracle/ORACLE_ENV.json.
  The driver links such a client in one step: it hands clang the triple without the version,
  for which clang finds the C library (`program_deployed_to` below).

The driver links for the target with lld (patch 0023), as the libraries are linked. Left to
clang, the link is the GNU linker's, which warns of a writable segment that can be executed in
every program that holds a key path or a type that conforms to AsyncSequence. Programs of both
are held to silence here, and to an image without such a segment; a linker that `-use-ld`
names is still the one taken, and no other triple is given one.

The Objective-C runtime has a messenger for aarch64 alone, so no job of toolchain/build ends
with status 0 on another machine, and every test here fails there and says so.
"""
import json
import os
import platform
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCES = os.path.join(HERE, "stdlib")
SECONDS = 600
CHECKS = 57
TASK_CHECKS = 11
OBJC_FLAGS = ("-Xfrontend", "-disable-objc-attr-requires-foundation-module")  # the programs declare the root class themselves
INTEROP_FLAGS = OBJC_FLAGS + ("-module-name", "STInterop")
# The modules of the target, each with a library of its name: stated here and held against what the kept copy holds.
MODULES = ("Swift", "SwiftOnoneSupport", "_Builtin_float", "Glibc", "_Concurrency", "_StringProcessing", "_RegexParser",
           "RegexBuilder", "Synchronization", "Observation", "Dispatch")
# What a library of the target may need that the system provides.
# The libraries of the system, and the dynamic loader of each architecture by its name.
SYSTEM_LIBRARIES = re.compile(r"((libc|libm|libstdc\+\+|libgcc_s|libpthread|libdl|librt|libutil)\.so\.[0-9]+"
                              r"|ld-linux-aarch64\.so\.1|ld-linux-x86-64\.so\.2)\Z")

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
        """Compile and link `source` for the target at the iOS `version`, in one step; the program."""
        return self.program(name, [source], *flags, triple=test_target.nashi_triple(self.arch, version))

    def silent_program(self, name, sources, *flags, triple=None):
        """As `program`, and neither the compiler nor the linker may have written a word."""
        directory = self.directory(name)
        target = os.path.join(directory, name)
        command = [self.swiftc, "-target", triple or self.triple, *flags, *sources, "-o", target]
        run = self.run_command(command, cwd=directory)
        self.assertEqual((run.returncode, run.stdout, run.stderr), (0, "", ""), " ".join(command))
        return target

    def expected(self, name, least):
        with open(os.path.join(SOURCES, name)) as f:
            text = f.read()
        self.assertGreater(text.count("\n"), least)
        return text

    def llvm(self, tool, *args):
        clang, problem = test_objc4.pinned_clang()
        self.assertIsNone(problem, problem)
        return self.checked([os.path.join(os.path.dirname(clang), tool), *args])[0]

    def dynamic(self, library):
        """(the libraries `library` needs, its run paths, its soname or None), as its dynamic section states them."""
        text = self.llvm("llvm-readelf", "-d", library)
        sonames = re.findall(r"\(SONAME\)\s+Library soname: \[(.+)\]", text)
        return (re.findall(r"\(NEEDED\)\s+Shared library: \[(.+)\]", text),
                re.findall(r"\((?:RUNPATH|RPATH)\)\s+Library r(?:un)?path: \[(.+)\]", text), sonames[0] if sonames else None)

    def symbols(self, library, which):
        return {line.split()[-1] for line in self.llvm("llvm-nm", "-D", which, library).splitlines() if line.strip()}

    def interface(self, home, module, triple, private=False):
        """The declarations of a module as its interface file states them, without the lines that name how it was compiled."""
        name = "%s.%sswiftinterface" % (triple, "private." if private else "")
        with open(os.path.join(home, module + ".swiftmodule", name)) as f:
            lines = f.read().splitlines()
        head = [line for line in lines if line.startswith("// swift-")]
        self.assertEqual(lines[:len(head)], head)
        self.assertEqual(len([line for line in head if line.startswith("// swift-module-flags: ") and "-target %s " % triple in line]), 1)
        self.assertGreater(len(lines), len(head) + 20)
        return lines[len(head):]

    def output(self, program, *args):
        """What a program that must end with status 0 wrote to standard output, run in an empty directory."""
        out, err = self.checked([program, *args], cwd=self.directory("empty"))
        return out


class Library(Case):
    def library_of(self, module):
        return "libswift%s.so" % ("Core" if module == "Swift" else module)

    def test_the_kept_compiler_has_the_modules_and_libraries_of_the_target(self):
        present = set()
        for directory, names, files in os.walk(self.home):
            present.update(os.path.relpath(os.path.join(directory, name), self.home) for name in files)
        for name in ("Swift.swiftmodule/%s.swiftmodule" % self.triple, "SwiftOnoneSupport.swiftmodule/%s.swiftmodule" % self.triple,
                     "libswiftCore.so", "libswiftSwiftOnoneSupport.so", "libobjc.so", "libBlocksRuntime.so",
                     self.arch + "/libswiftCore.so", self.arch + "/swiftrt.o", self.arch + "/objcrt.o",
                     self.arch + "/libobjc.so", self.arch + "/libBlocksRuntime.so"):
            self.assertIn(name, present)
        # Beside the core: the overlay of the C library with the module map of glibc, the modules swiftc
        # imports by itself, those a source names, and the libdispatch Concurrency runs on.
        for module in MODULES:
            for name in ("%s.swiftmodule/%s.swiftmodule" % (module, self.triple), self.library_of(module),
                         "%s/%s" % (self.arch, self.library_of(module))):
                self.assertIn(name, present)
        for name in (self.arch + "/glibc.modulemap", self.arch + "/SwiftGlibc.h", "libdispatch.so", self.arch + "/libdispatch.so"):
            self.assertIn(name, present)
        # No module is there that the list above does not state, and no library without a module.
        self.assertEqual(sorted(name for name in os.listdir(self.home) if name.endswith(".swiftmodule")),
                         sorted(module + ".swiftmodule" for module in MODULES))
        for directory in (self.home, os.path.join(self.home, self.arch)):
            self.assertEqual(sorted(name for name in os.listdir(directory) if name.startswith("libswift") and name.endswith(".so")),
                             sorted(self.library_of(module) for module in MODULES))

    def test_every_library_of_the_target_is_loaded_with_what_it_needs_from_where_it_lies(self):
        (objc,) = [name for name in os.listdir(self.home) if name.startswith("libobjc.so.")]
        for directory in (self.home, os.path.join(self.home, self.arch)):
            beside = set(os.listdir(directory))
            for module in MODULES:
                library = os.path.join(directory, self.library_of(module))
                with self.subTest(library=library):
                    needed, paths, soname = self.dynamic(library)
                    self.assertEqual((paths, soname), (["$ORIGIN"], self.library_of(module)))
                    # Linked with objcrt.o, which registers the image with the Objective-C runtime beside it.
                    self.assertIn(objc, needed)
                    self.assertIn("_objc_elf_register_image", self.symbols(library, "--undefined-only"))
                    for name in needed:
                        if not SYSTEM_LIBRARIES.match(name):
                            self.assertIn(name, beside)
            needed, paths, soname = self.dynamic(os.path.join(directory, self.library_of("_Concurrency")))
            self.assertIn("libdispatch.so", needed)
            self.assertIn("libswiftGlibc.so", needed)

    def test_the_libdispatch_and_the_blocks_runtime_of_the_target_are_the_hosts_and_no_second_ones(self):
        host = os.path.join(os.path.dirname(self.home), "linux", self.arch)
        for name in ("libdispatch.so", "libBlocksRuntime.so"):
            with open(os.path.join(host, name), "rb") as f:
                expected = f.read()
            self.assertGreater(len(expected), 1000)
            for directory in (self.home, os.path.join(self.home, self.arch)):
                with self.subTest(name=name, directory=directory):
                    with open(os.path.join(directory, name), "rb") as f:
                        self.assertEqual(f.read() == expected, True, "%s is not the library of the host" % os.path.join(directory, name))
        # libdispatch is a C library: it loads the Blocks runtime, and neither the Objective-C runtime nor Swift.
        needed, paths, soname = self.dynamic(os.path.join(self.home, "libdispatch.so"))
        self.assertEqual(soname, "libdispatch.so")
        self.assertIn("libBlocksRuntime.so", needed)
        self.assertEqual([name for name in needed if "objc" in name or "swift" in name], [])
        self.assertNotIn("_objc_elf_register_image", self.symbols(os.path.join(self.home, "libdispatch.so"), "--undefined-only"))

    def test_concurrency_asks_libdispatch_for_what_the_one_of_linux_has_and_wraps_its_jobs_in_autorelease_pools(self):
        library = os.path.join(self.home, "libswift_Concurrency.so")
        wanted = self.symbols(library, "--undefined-only")
        offered = self.symbols(os.path.join(self.home, "libdispatch.so"), "--defined-only")
        asked = {name for name in wanted if "dispatch" in name}
        self.assertIn("dispatch_async_f", asked)
        self.assertIn("dispatch_main", asked)
        # Every name is one the library exports: none carries the mark of a Mach-O alias, as the
        # headers of libdispatch write them where TARGET_OS_MAC is set.
        self.assertEqual(sorted(asked - offered), [])
        # Nothing of Apple's libdispatch and C library alone.
        for name in ("voucher_copy", "voucher_adopt", "os_release", "pthread_main_np", "qos_class_self"):
            self.assertNotIn(name, wanted)
        for name in ("objc_autoreleasePoolPush", "objc_autoreleasePoolPop"):
            self.assertIn(name, wanted)

    def test_the_overlay_of_the_c_library_declares_for_the_target_what_it_declares_for_linux(self):
        host_home, host_triple = os.path.join(os.path.dirname(self.home), "linux"), "%s-unknown-linux-gnu" % self.arch
        declared = self.interface(self.home, "Glibc", self.triple)
        self.assertEqual(declared, self.interface(host_home, "Glibc", host_triple))
        text = "\n".join(declared)
        # What the sources of the overlay give to Linux alone, by asking os(Linux).
        for name in ("public typealias sighandler_t = ", "public var SIG_DFL: ", "public var SEM_FAILED: ", "public var environ: ",
                     "public init(_ duration: Swift::Duration)", "public enum POSIXErrorCode : ", "case ENOENT"):
            self.assertIn(name, text)

    def test_the_executors_of_the_target_are_those_of_linux(self):
        host_home, host_triple = os.path.join(os.path.dirname(self.home), "linux"), "%s-unknown-linux-gnu" % self.arch

        def factory(lines):
            (start,) = [index for index, line in enumerate(lines) if "public struct PlatformExecutorFactory" in line]
            return lines[start:lines.index("}", start) + 1]

        target = self.interface(self.home, "_Concurrency", self.triple, private=True)
        found = factory(target)
        self.assertEqual(found, factory(self.interface(host_home, "_Concurrency", host_triple, private=True)))
        # Stored once, as Linux has them; Apple's are computed at every call, by whether CoreFoundation is loaded.
        self.assertEqual([line.strip() for line in found if "Executor:" in line],
                         ["@_spi(ExperimentalCustomExecutors) public static let mainExecutor: any _Concurrency::MainExecutor",
                          "@_spi(ExperimentalCustomExecutors) public static let defaultExecutor: any _Concurrency::TaskExecutor"])
        # The back deployment of an isolated deinit asks the C library of Apple whether the thread is the main one.
        self.assertEqual([line for line in target if "pthread_main_np" in line or "MainActorBackDeploy" in line], [])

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
                program = self.program(name, [source], "-module-name", "Pure", *flags, triple=triple)
                self.assertEqual(self.output(program, "one", "two"), expected)

    def test_the_triple_alone_is_enough_to_compile_link_and_run(self):
        directory = self.directory("hello")
        source = self.source(directory, "hello.swift", 'print("hello from", ["nashi"].count, "target")\n')
        run = self.run_command([self.swiftc, "-target", self.triple, source, "-o", os.path.join(directory, "hello")], cwd=directory)
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertNotIn("error:", run.stderr)
        # Nothing is said: of a module swiftc imports by itself and does not find, or of the driver.
        self.assertEqual((run.stdout, run.stderr), ("", ""))
        self.assertEqual(self.output(os.path.join(directory, "hello")), "hello from 1 target\n")

    def test_async_code_a_regex_literal_and_the_c_library_compile_link_and_run_with_the_triple_alone_and_no_warning(self):
        expected, source = self.expected("Overlays.expected", 25), os.path.join(SOURCES, "Overlays.swift")
        with open(source) as f:
            text = f.read()
        # What the program is there for: it would say nothing of the three without them.
        for part in ("import Glibc\n", " async ", "await ", "#/", "actor "):
            self.assertIn(part, text)
        for name, flags in (("overlays", ()), ("overlays-optimized", ("-O",))):
            with self.subTest(flags=flags):
                self.assertEqual(self.output(self.silent_program(name, [source], *flags)), expected)

    def test_the_same_program_prints_the_same_for_the_host(self):
        program = self.program("overlays-host", [os.path.join(SOURCES, "Overlays.swift")], triple="%s-unknown-linux-gnu" % self.arch)
        self.assertEqual(self.output(program), self.expected("Overlays.expected", 25))

    def test_synchronization_observation_and_regex_builder_work_for_the_target_as_for_the_host(self):
        expected, source = self.expected("Modules.expected", 10), os.path.join(SOURCES, "Modules.swift")
        for name, triple, flags in (("modules", self.triple, ()), ("modules-optimized", self.triple, ("-O",)),
                                    ("modules-host", "%s-unknown-linux-gnu" % self.arch, ())):
            with self.subTest(triple=triple, flags=flags):
                # The program holds key paths: for the target the linker says nothing of them (below).
                build = self.silent_program if triple == self.triple else self.program
                self.assertEqual(self.output(build(name, [source], *flags, triple=triple)), expected)

    def test_a_program_of_a_key_path_or_a_sequence_of_its_own_links_for_the_target_without_a_word(self):
        # The compiler puts a key path, and the conformance of a type to AsyncSequence, into a
        # writable section named .rodata. The GNU linker makes a segment of it that can be written
        # and executed, and of some versions warns of it at every link; lld, which the driver takes
        # for the target, makes none.
        sources = {"key-path": ("print([3, 1, 2].map(\\.description).sorted())\n", '["1", "2", "3"]\n'),
                   "sequence": ("struct Twice: AsyncSequence, AsyncIteratorProtocol {\n  var left = 2\n"
                                "  mutating func next() async -> Int? { left -= 1; return left >= 0 ? left : nil }\n"
                                "  func makeAsyncIterator() -> Twice { self }\n}\n"
                                "var seen: [Int] = []\nfor await value in Twice() { seen.append(value) }\nprint(seen)\n", "[1, 0]\n")}
        for kind, (text, printed) in sources.items():
            with self.subTest(kind=kind):
                directory = self.directory(kind)
                source = self.source(directory, "main.swift", text)
                self.assertIn("\\." if kind == "key-path" else ": AsyncSequence", text)
                for name, triple in (("target", self.triple), ("earlier", test_target.nashi_triple(self.arch, "17.0")),
                                     ("host", "%s-unknown-linux-gnu" % self.arch)):
                    with self.subTest(triple=triple):
                        program = os.path.join(directory, name)
                        run = self.run_command([self.swiftc, "-target", triple, source, "-o", program], cwd=directory)
                        self.assertEqual((run.returncode, run.stdout), (0, ""), run.stderr)
                        self.assertEqual(self.output(program), printed)
                        if triple.startswith(self.arch + "-nashi-"):
                            self.assertEqual(run.stderr, "")
                            self.assertEqual(self.segments_written_and_executed(program), [])
                # The linker clang takes by itself is still there for whoever names it, and the program is the same.
                program = os.path.join(directory, "named")
                run = self.run_command([self.swiftc, "-target", self.triple, "-use-ld=bfd", source, "-o", program], cwd=directory)
                self.assertEqual((run.returncode, run.stdout), (0, ""), run.stderr)
                self.assertEqual(self.output(program), printed)

    def segments_written_and_executed(self, image):
        """The LOAD segments of an image that are writable and executable at once, as readelf prints them."""
        lines = [line for line in self.llvm("llvm-readelf", "-l", "-W", image).splitlines() if line.split()[:1] == ["LOAD"]]
        self.assertGreaterEqual(len(lines), 2, lines)
        # Type Offset VirtAddr PhysAddr FileSiz MemSiz Flg Align: the flags are what lies between the sizes and the alignment.
        flags = ["".join(line.split()[6:-1]) for line in lines]
        for flag in flags:
            self.assertRegex(flag, r"\A[RWE]+\Z")
        return [flag for flag in flags if "W" in flag and "E" in flag]

    def tasks(self, name, main, *flags):
        directory = self.directory(name)
        helpers = os.path.join(directory, "tasks.o")
        self.checked([self.clang, "-target", self.triple, "-fno-objc-arc", "-fblocks", "-O1", "-Wall", "-Werror", "-c",
                      os.path.join(SOURCES, "tasks", "tasks.m"), "-o", helpers])
        return self.silent_program(name, [main, helpers], *OBJC_FLAGS, "-module-name", "TKTasks", *flags,
                                   "-import-objc-header", os.path.join(SOURCES, "tasks", "Tasks.h"), "-lBlocksRuntime")

    def test_concurrency_works_with_the_objective_c_runtime(self):
        for name, flags in (("tasks", ("-Onone",)), ("tasks-optimized", ("-O",))):
            with self.subTest(flags=flags):
                program = self.tasks(name, os.path.join(SOURCES, "tasks", "main.swift"), *flags)
                for attempt in range(3):  # threads take their turns as they come
                    self.assertEqual(self.output(program), "checks: %d\n" % TASK_CHECKS)

    def test_the_tasks_program_reports_a_check_that_fails(self):
        directory = self.directory("tasks-wrong")
        with open(os.path.join(SOURCES, "tasks", "main.swift")) as f:
            text = f.read()
        right = 'check(after == 0, "the pool of a job is popped when the job ends")'
        self.assertEqual(text.count(right), 1)
        main = self.source(directory, "main.swift", text.replace(right, right.replace("== 0", "== 1")))
        out = self.output(self.tasks("tasks-wrong", main, "-Onone"))
        self.assertRegex(out, r"\AFAILED \(main\.swift:[0-9]+\): the pool of a job is popped when the job ends\nchecks: %d\n\Z" % TASK_CHECKS)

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


class PropertyEncodings(Case):
    def test_swift_bool_and_int8_have_distinct_objective_c_property_and_accessor_encodings(self):
        self.checked([self.swiftc, "-target", self.triple, "-emit-module", "-module-name", "ObjectiveC",
                      "-o", os.path.join(self.work, "ObjectiveC.swiftmodule"),
                      os.path.join(SOURCES, "ObjCBoolBridge.swift")])
        ir_path = os.path.join(self.work, "ScalarProperties.ll")
        self.checked([self.swiftc, "-target", self.triple, *OBJC_FLAGS, "-I", self.work, "-emit-ir",
                      "-o", ir_path, os.path.join(SOURCES, "ScalarProperties.swift")])
        with open(ir_path) as f:
            ir = f.read()

        # Resolve the strings referenced by each metadata entry. Encodings elsewhere in the
        # IR, such as those in the ivar list, do not tell the runtime the accessor types.
        symbol = r'(@"[^"]+"|@[-.\w]+)'
        strings = dict(re.findall(r'^' + symbol + r' = [^\n]*? c"([^"]*)\\00"', ir, re.M))

        def entries(table, has_implementation):
            (line,) = re.findall(r"^@_" + table + r"_STScalarProperties = (.*)$", ir, re.M)
            implementation = r", ptr " + symbol if has_implementation else ""
            records = re.findall(r"\{ ptr " + symbol + r", ptr " + symbol + implementation + r" \}", line)
            return [(strings[record[0]], strings[record[1]]) for record in records]

        self.assertCountEqual(entries("PROPERTIES", False), [
            ("flag", "TB,N,Vflag"), ("byte", "Tc,N,Vbyte"),
        ])
        self.assertCountEqual(entries("INSTANCE_METHODS", True), [
            ("flag", "B16@0:8"), ("setFlag:", "v20@0:8B16"),
            ("byte", "c16@0:8"), ("setByte:", "v20@0:8c16"),
        ])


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

    def test_swiftc_is_its_own_driver_says_nothing_of_it_and_hands_its_command_line_to_no_other(self):
        # Upstream's swiftc runs a swift-driver that lies beside it in its place, and warns at every
        # call when there is none. What a link for the target needs is in the driver built into the
        # compiler alone, so this compiler does neither.
        home = self.directory("own-driver")
        frontend = os.path.realpath(self.swiftc)
        os.mkdir(os.path.join(home, "bin"))
        beside = os.path.join(home, "bin", os.path.basename(frontend))
        try:
            os.link(frontend, beside)
        except OSError:
            shutil.copy2(frontend, beside)
        self.assertNotEqual(os.path.basename(frontend), "swiftc")
        os.symlink(os.path.basename(frontend), os.path.join(home, "bin", "swiftc"))
        os.symlink(os.path.join(os.path.dirname(os.path.dirname(self.swiftc)), "lib"), os.path.join(home, "lib"))
        marker = os.path.join(home, "another-driver-ran")
        for name in ("swift-driver", "swift-driver-new"):
            path = self.source(os.path.join(home, "bin"), name, "#!/bin/sh\necho ran > '%s'\nexit 7\n" % marker)
            os.chmod(path, 0o755)
        source = self.source(home, "main.swift", "print(1)\n")
        for swiftc in (os.path.join(home, "bin", "swiftc"), self.swiftc):
            for triple in (self.triple, "%s-unknown-linux-gnu" % self.arch):
                with self.subTest(swiftc=swiftc, triple=triple):
                    run = self.run_command([swiftc, "-typecheck", "-target", triple, source], cwd=home)
                    self.assertEqual((run.returncode, run.stdout, run.stderr), (0, "", ""))
                    self.assertFalse(os.path.lexists(marker), "swiftc ran the swift-driver beside it")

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
            self.checked([self.swiftc, "-target", self.triple, "-parse-as-library", "-emit-module", "-module-name", "Lib",
                          *flags, module, "-emit-module-path", os.path.join(home, "Lib.swiftmodule")])
            run = self.run_command([self.swiftc, "-typecheck", "-target", earlier, "-I", home, client])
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
                    # The modules swiftc imports by itself are imported at the earlier version as well.
                    self.assertEqual(run.stderr, "")

    def test_a_program_compiled_for_an_earlier_ios_version_links_and_runs(self):
        directory = self.directory("earlier")
        source = self.source(directory, "main.swift", 'print("deployed to an earlier version:", [3, 1, 2].sorted())\n')
        program = self.program_deployed_to("17.0", "earlier", source)
        self.assertEqual(self.output(program), "deployed to an earlier version: [1, 2, 3]\n")

    def jobs(self, triple):
        """(the frontend's job, the linking job) of the driver for a program of `triple`, as it prints them."""
        directory = self.directory("jobs")
        source = self.source(directory, "main.swift", "print(1)\n")
        out, err = self.checked([self.swiftc, "-driver-print-jobs", "-target", triple, source, "-o", os.path.join(directory, "main")])
        self.assertEqual(err, "")
        jobs = [shlex.split(line) for line in out.splitlines() if line.strip()]
        (compile_job,) = [job for job in jobs if "-frontend" in job]
        (link_job,) = [job for job in jobs if os.path.basename(job[0]).startswith("clang")]
        return compile_job, link_job

    def test_the_driver_links_for_the_triple_without_its_version_what_it_compiles_for_the_triple_with_it(self):
        for written in ("aarch64", "arm64", "x86_64"):
            for version in ("17.0", "17.4.1", "5.15.0"):
                with self.subTest(arch=written, version=version):
                    triple = test_target.nashi_triple(written, version)
                    compile_job, link_job = self.jobs(triple)
                    # The sources deploy to the version; the image is linked for no version, the architecture as it was written.
                    self.assertEqual(compile_job[compile_job.index("-target") + 1], triple)
                    self.assertEqual([arg for arg in link_job if arg.startswith("--target")], ["--target=%s-nashi-linux-gnu" % written])
            compile_job, link_job = self.jobs(test_target.nashi_triple(written))
            self.assertEqual([arg for arg in link_job if arg.startswith("--target")], ["--target=%s-nashi-linux-gnu" % written])

    def test_the_driver_takes_lld_for_the_target_at_every_version_and_names_no_linker_for_another_triple(self):
        def linkers(triple, *flags):
            directory = self.directory("linkers")
            source = self.source(directory, "main.swift", "print(1)\n")
            out, err = self.checked([self.swiftc, "-driver-print-jobs", "-target", triple, *flags, source, "-o", os.path.join(directory, "main")])
            (job,) = [job for job in (shlex.split(line) for line in out.splitlines() if line.strip())
                      if os.path.basename(job[0]).startswith("clang")]
            return [arg for arg in job if arg.startswith("-fuse-ld")]

        for written in ("aarch64", "arm64", "x86_64"):
            for version in ("", "17.0"):
                with self.subTest(arch=written, version=version):
                    triple = test_target.nashi_triple(written, version)
                    self.assertEqual(linkers(triple), ["-fuse-ld=lld"])
                    self.assertEqual(linkers(triple, "-use-ld=bfd"), ["-fuse-ld=bfd"])
        for triple in ("%s-unknown-linux-gnu" % self.arch, "%s-nashi-linux-musl" % self.arch):
            with self.subTest(triple=triple):
                self.assertEqual(linkers(triple), [])
                self.assertEqual(linkers(triple, "-use-ld=lld"), ["-fuse-ld=lld"])

    def test_the_driver_hands_every_other_triple_to_clang_as_it_is_written(self):
        for triple in ("%s-unknown-linux17.0-gnu" % self.arch, "%s-unknown-linux-gnu" % self.arch, "%s-nashi-linux17.0-musl" % self.arch):
            with self.subTest(triple=triple):
                compile_job, link_job = self.jobs(triple)
                self.assertEqual([arg for arg in link_job if arg.startswith("--target")], ["--target=" + triple])

    def test_a_client_of_an_earlier_ios_version_is_compiled_linked_and_run_in_one_step_without_a_warning(self):
        expected, source = self.expected("Overlays.expected", 25), os.path.join(SOURCES, "Overlays.swift")
        for version in ("17.0", "18.2"):
            with self.subTest(version=version):
                program = self.silent_program("overlays-" + version, [source], triple=test_target.nashi_triple(self.arch, version))
                self.assertEqual(self.output(program), expected)

    def test_a_loop_over_an_async_sequence_compiles_for_the_versions_before_and_after_its_newer_method(self):
        # AsyncIteratorProtocol.next(isolation:) is introduced with iOS 18, as on iOS, and the runtime
        # that supports it is there at every version: the loop takes next() before 18 and compiles.
        directory = self.directory("for-await")
        source = self.source(directory, "main.swift", """\
struct Countdown: AsyncSequence, AsyncIteratorProtocol {
  var left: Int
  mutating func next() async -> Int? {
    left -= 1
    return left >= 0 ? left * 10 + 1 : nil
  }
  @available(iOS 18.0, *)
  mutating func next(isolation actor: isolated (any Actor)?) async -> Int? {
    left -= 1
    return left >= 0 ? left * 10 + 2 : nil
  }
  func makeAsyncIterator() -> Countdown { self }
}
var seen: [Int] = []
for await value in Countdown(left: 3) { seen.append(value) }
print(seen)
""")
        for version, expected in (("17.0", "[21, 11, 1]\n"), ("18.0", "[22, 12, 2]\n"), ("", "[22, 12, 2]\n")):
            with self.subTest(version=version):
                program = self.program("for-await-" + (version or "default"), [source],
                                       triple=test_target.nashi_triple(self.arch, version))
                self.assertEqual(self.output(program), expected)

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
                program = self.program_deployed_to("17.0", "available-earlier" + flags[0], source, *flags)
                self.assertEqual(self.output(program), expected)
            with self.subTest(deployed=self.version, flags=flags):
                self.assertEqual(self.output(self.program("available" + flags[0], [source], *flags)), expected)

    def test_available_compiles_to_the_check_of_the_platform_ios(self):
        directory = self.directory("available-ir")
        source = self.source(directory, "main.swift", 'if #available(iOS 99.5, *) { print("later") }\n')
        out, err = self.checked([self.swiftc, "-frontend", "-emit-ir", "-target", self.triple, source, "-o", "-"])
        # The check of the standard library is compiled into the client, with the platform the client is compiled for.
        self.assertRegex(out, r"call swiftcc i1 @\"\$ss31_stdlib_isOSVersionAtLeast_AEIC\w+\"\(i64 99, i64 5, i64 0\)")
        self.assertEqual(re.findall(r"call i32 @__isPlatformVersionAtLeast\(i32 ([0-9]+), ", out), ["2"])  # 2: PLATFORM_IOS


if __name__ == "__main__":
    unittest.main()
