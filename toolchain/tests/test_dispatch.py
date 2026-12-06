#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the Swift overlay of libdispatch on the Nashi target, run by `make check` through test_build.py.

toolchain/build compiles the overlay of swift-corelibs-libdispatch at its pin, with the series
toolchain/patches/swift-corelibs-libdispatch applied, for <arch>-nashi-linux-gnu, against the
libdispatch.so that the standard library of the target already loads (`dispatch` in build; its
docstring, "The Swift overlay of libdispatch"). These tests take the kept compiler as
test_stdlib.py does and give `swiftc` the triple and nothing else.

- dispatch/Dispatch.swift is a program of `import Dispatch`: a block on a serial queue,
  asyncAfter, a group, a semaphore, a work item, DispatchTime, the identity of the main queue
  (every read of DispatchQueue.main is one object, as on iOS: patch 0003 of the series) and the
  main queue, which dispatchMain drains. It is compiled and linked with the triple alone, unoptimized,
  optimized and for an earlier iOS version, without a word from the compiler or the linker, and
  prints dispatch/Dispatch.expected. Each line of that file follows from what the program asks
  of libdispatch, never from how long a step took.
- The process holds one libdispatch, the one beside the standard library, and the overlay's
  library loads it from where it lies.
- The overlay asks libdispatch only for names the libdispatch of the target exports, and
  declares no source type that libdispatch lacks (a process or file-system object source),
  as on Linux; it declares the types a source of Nashi names.
- The headers beside the compiler are those of the pinned libdispatch, with the module map of a
  platform that is not Apple's.
"""
import os
import re
import subprocess
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCES = os.path.join(HERE, "dispatch")

sys.path.insert(0, HERE)
import test_stdlib  # noqa: E402
import test_target  # noqa: E402


class Overlay(test_stdlib.Case):
    def expected(self, name, least):
        with open(os.path.join(SOURCES, name)) as f:
            text = f.read()
        self.assertGreater(text.count("\n"), least)
        return text

    def overlay(self, directory=None):
        return os.path.join(directory or self.home, "libswiftDispatch.so")

    def test_a_program_of_dispatch_compiles_links_and_runs_for_the_target_with_the_triple_alone_and_no_warning(self):
        expected, source = self.expected("Dispatch.expected", 15), os.path.join(SOURCES, "Dispatch.swift")
        with open(source) as f:
            text = f.read()
        # What the program is there for: it would say nothing of these without them.
        for part in ("import Dispatch\n", "DispatchQueue(label:", ".asyncAfter(deadline:", "DispatchGroup()", "DispatchSemaphore(value:",
                     "DispatchWorkItem {", "DispatchTime(uptimeNanoseconds:", "DispatchQueue.main.async", "dispatchMain()",
                     "DispatchQueue.main === DispatchQueue.main"):
            self.assertIn(part, text)
        for name, flags in (("dispatch", ()), ("dispatch-optimized", ("-O",))):
            with self.subTest(flags=flags):
                self.assertEqual(self.output(self.silent_program(name, [source], *flags)), expected)
        # Built with library evolution, the module is imported by a client that compiles for an earlier iOS version.
        program = self.program_deployed_to("17.0", "dispatch-earlier", source)
        self.assertEqual(self.output(program), expected)

    def test_the_process_holds_one_libdispatch_the_one_beside_the_standard_library(self):
        program = self.program("dispatch-loaded", [os.path.join(SOURCES, "Dispatch.swift")])
        run = subprocess.run([program], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=test_stdlib.SECONDS,
                             env=dict(os.environ, LD_TRACE_LOADED_OBJECTS="1"), cwd=self.directory("empty"))
        self.assertEqual(run.returncode, 0, run.stderr)
        loaded = {}
        for line in run.stdout.splitlines():
            match = re.match(r"\s*(\S+) => (\S+) \(0x[0-9a-f]+\)\Z", line)
            if match:
                loaded[match.group(1)] = os.path.realpath(match.group(2))
        self.assertEqual(sorted(name for name in loaded if "dispatch" in name.lower()), ["libdispatch.so", "libswiftDispatch.so"])
        for name in ("libdispatch.so", "libswiftDispatch.so", "libswiftCore.so"):
            self.assertEqual(os.path.dirname(loaded[name]), os.path.realpath(self.home), name)

    def test_the_overlay_library_loads_the_libdispatch_beside_it_and_asks_it_only_for_what_it_exports(self):
        offered = self.symbols(os.path.join(self.home, "libdispatch.so"), "--defined-only")
        for directory in (self.home, os.path.join(self.home, self.arch)):
            with self.subTest(directory=directory):
                needed, paths, soname = self.dynamic(self.overlay(directory))
                self.assertEqual((paths, soname), (["$ORIGIN"], "libswiftDispatch.so"))
                self.assertIn("libdispatch.so", needed)
                self.assertTrue(os.path.isfile(os.path.join(directory, "libdispatch.so")))
                wanted = self.symbols(self.overlay(directory), "--undefined-only")
                asked = {name for name in wanted if "dispatch" in name and not name.startswith("$s")}
                for name in ("dispatch_async", "dispatch_group_create", "dispatch_semaphore_create", "dispatch_after", "dispatch_main",
                             "dispatch_time", "dispatch_block_create"):
                    self.assertIn(name, asked)
                # None carries the mark of a Mach-O alias, and none is a source type of Apple's libdispatch alone.
                self.assertEqual(sorted(asked - offered), [])
                for name in ("_dispatch_source_type_proc", "_dispatch_source_type_vnode", "_dispatch_source_type_mach_send"):
                    self.assertNotIn(name, wanted)
        with open(self.overlay(), "rb") as f, open(self.overlay(os.path.join(self.home, self.arch)), "rb") as g:
            self.assertEqual(f.read() == g.read(), True, "the two copies of the overlay's library differ")

    def test_the_overlay_declares_the_types_of_dispatch_and_no_source_type_libdispatch_lacks(self):
        text = "\n".join(self.interface(self.home, "Dispatch", self.triple))
        for declaration in ("public class DispatchQueue : Dispatch::DispatchObject", "public class DispatchGroup : Dispatch::DispatchObject",
                            "public class DispatchSemaphore : Dispatch::DispatchObject", "public class DispatchWorkItem {",
                            "public struct DispatchTime : ", "public func dispatchMain() -> Swift::Never",
                            "public func asyncAfter(deadline: Dispatch::DispatchTime"):
            self.assertIn(declaration, text)
        # What the libdispatch of Linux has no source type for is left out, as on Linux.
        for name in ("makeProcessSource", "makeFileSystemObjectSource", "DispatchSourceProcess", "DispatchSourceFileSystemObject",
                     "makeMachSendSource", "makeMemoryPressureSource"):
            self.assertNotIn(name, text)
        self.assertIn("makeTimerSource", text)
        self.assertIn("makeReadSource", text)

    def test_the_headers_beside_the_compiler_are_those_of_the_pinned_libdispatch_with_its_generic_module_map(self):
        tool = self.tool
        checkout = os.path.join(tool.toolchain_dir(), tool.DISPATCH_REPOSITORY)
        swift = os.path.dirname(self.home)
        names = tool.dispatch_header_files()
        self.assertEqual(len(names), 18)
        for name in names:
            source = os.path.join(checkout, "dispatch", "generic", "module.modulemap") if name.endswith(".modulemap") else (
                os.path.join(checkout, name))
            with self.subTest(name=name), open(os.path.join(swift, name), "rb") as f, open(source, "rb") as g:
                self.assertEqual(f.read() == g.read(), True, "%s is not %s" % (os.path.join(swift, name), source))
        with open(os.path.join(swift, "dispatch", "module.modulemap")) as f:
            text = f.read()
        self.assertIn("module Dispatch {", text)
        self.assertIn('link "dispatch"', text)
        self.assertNotIn("darwin", text.lower())


if __name__ == "__main__":
    unittest.main()
