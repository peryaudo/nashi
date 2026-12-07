#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The assembly of every architecture of the port, assembled for its own triple on a machine of
either architecture, so that the files of an architecture no machine runs cannot rot unseen.
`make check` runs this file through test_build.py.

The files are the messenger of the Objective-C runtime (ThirdParty/objc4/elf/objc-msg-<arch>-elf.S,
with the options ThirdParty/objc4/elf/build compiles it with, read from that program) and the
forward handler of Sources/ObjCRuntime (ForwardingTrampoline-<arch>.S). Each is assembled by
the pinned clang of the build tree (test_objc4.pinned_clang) for <arch>-nashi-linux-gnu, and
the object must be an ELF object of that architecture that defines, as functions, the entry
points compiled code of that architecture calls, each one with a frame description in
.eh_frame that covers it from its first to its last byte, so that an exception or a backtrace
can pass through it. What the entry points do is tried where they run, by test_objc4.py and the
tests of Sources/ObjCRuntime, on the machine's own architecture.
"""
import importlib.machinery
import importlib.util
import os
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
PORT = os.path.join(ROOT, "ThirdParty", "objc4", "elf")
OBJC_RUNTIME = os.path.join(ROOT, "Sources", "ObjCRuntime")
SECONDS = 300

sys.path.insert(0, HERE)
import test_objc4  # noqa: E402

# By architecture: the ELF machine, the file names, and the functions each file must define.
COMMON_ENTRIES = ("objc_msgSend objc_msgSendSuper objc_msgSendSuper2 objc_msgLookup objc_msgLookupSuper2 _objc_msgForward "
                  "method_invoke objc_msgSend_noarg objc_msgSend_debug objc_msgSendSuper2_debug cache_getImp "
                  "_objc_msgSend_uncached _objc_msgLookup_uncached _objc_msgForward_impcache _objc_msgNil").split()
ARCHITECTURES = {
    "aarch64": {
        "machine": "AArch64",
        "messenger": "objc-msg-arm64-elf.S",
        "trampoline": "ForwardingTrampoline-arm64.S",
        "entries": COMMON_ENTRIES + ["_objc_returnNil"],
        "handlers": ["_NashiForwardMessage"],
    },
    "x86_64": {
        "machine": "Advanced Micro Devices X86-64",
        "messenger": "objc-msg-x86_64-elf.S",
        "trampoline": "ForwardingTrampoline-x86_64.S",
        "entries": COMMON_ENTRIES + (
            "objc_msgSend_stret objc_msgSend_fpret objc_msgSend_fp2ret objc_msgSendSuper_stret objc_msgSendSuper2_stret "
            "objc_msgLookup_stret objc_msgLookup_fpret objc_msgLookup_fp2ret objc_msgLookupSuper2_stret "
            "method_invoke_stret _objc_msgForward_stret _objc_msgNil_stret _objc_msgNil_fpret _objc_msgNil_fp2ret "
            "objc_msgSend_fixup objc_msgSend_fixedup objc_msgSendSuper2_fixup objc_msgSendSuper2_fixedup "
            "objc_msgSend_stret_fixup objc_msgSend_stret_fixedup objc_msgSendSuper2_stret_fixup objc_msgSendSuper2_stret_fixedup "
            "objc_msgSend_fpret_fixup objc_msgSend_fpret_fixedup objc_msgSend_fp2ret_fixup objc_msgSend_fp2ret_fixedup "
            "objc_msgSend_stret_debug objc_msgSendSuper2_stret_debug objc_msgSend_fpret_debug objc_msgSend_fp2ret_debug "
            "_objc_msgSend_stret_uncached _objc_msgSend_fpret_uncached _objc_msgSend_fp2ret_uncached "
            "_objc_msgLookup_stret_uncached _objc_msgLookup_fpret_uncached _objc_msgLookup_fp2ret_uncached").split(),
        "handlers": ["_NashiForwardMessage", "_NashiForwardMessageStret"],
    },
}


def load(path, name):
    loader = importlib.machinery.SourceFileLoader(name, path)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    loader.exec_module(module)
    return module


def objc4_build():
    """ThirdParty/objc4/elf/build as a module, for the options it compiles assembly with."""
    return load(os.path.join(PORT, "build"), "nashi_objc4_build")


def build_frameworks():
    """Sources/ObjCRuntime/build-frameworks as a module, for the assembly it takes."""
    return load(os.path.join(OBJC_RUNTIME, "build-frameworks"), "nashi_build_frameworks")


class Messengers(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        cls.clang, problem = test_objc4.pinned_clang()
        if problem is not None:
            raise AssertionError(problem)
        cls.work = tempfile.mkdtemp(prefix="nashi-messengers-test-")

    @classmethod
    def tearDownClass(cls):
        import shutil
        shutil.rmtree(cls.work, ignore_errors=True)

    def tool(self, name):
        return os.path.join(os.path.dirname(self.clang), name)

    def run_tool(self, command):
        run = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
        self.assertEqual((run.returncode, run.stderr), (0, ""), " ".join(command) + "\n" + run.stdout)
        return run.stdout

    def assemble(self, architecture, source, flags):
        target = os.path.join(self.work, "%s-%s.o" % (architecture, os.path.basename(source)))
        self.run_tool([self.clang, "-target", "%s-nashi-linux-gnu" % architecture] + flags + ["-c", source, "-o", target])
        return target

    def functions(self, obj):
        """{name: (section index, value, size)} of the function symbols the object defines."""
        found = {}
        for line in self.run_tool([self.tool("llvm-readelf"), "--symbols", "-W", obj]).splitlines():
            fields = line.split()
            if len(fields) == 8 and fields[0].rstrip(":").isdigit() and fields[3] == "FUNC" and fields[6] != "UND":
                found[fields[7]] = (fields[6], int(fields[1], 16), int(fields[2]))
        return found

    def covered(self, obj):
        """The ranges [start, end) of .text that the frame descriptions of .eh_frame cover."""
        out = self.run_tool([self.tool("llvm-dwarfdump"), "--eh-frame", obj])
        return [(int(a, 16), int(b, 16)) for a, b in re.findall(r"\bFDE\b.*?pc=([0-9a-f]+)\.\.\.([0-9a-f]+)", out)]

    def check_object(self, architecture, obj, names):
        spec = ARCHITECTURES[architecture]
        header = self.run_tool([self.tool("llvm-readelf"), "--file-header", "-W", obj])
        self.assertRegex(header, r"Class:\s+ELF64")
        self.assertRegex(header, r"Machine:\s+%s\n" % re.escape(spec["machine"]))
        functions = self.functions(obj)
        self.assertEqual(sorted(name for name in names if name not in functions), [])
        ranges = self.covered(obj)
        self.assertTrue(ranges, "no frame description in .eh_frame")
        uncovered = [name for name in names
                     if not any(start <= functions[name][1] and functions[name][1] + functions[name][2] <= end for start, end in ranges)]
        self.assertEqual(uncovered, [])
        for name in names:
            self.assertGreater(functions[name][2], 0, name)

    def test_each_messenger_assembles_for_its_triple_with_every_entry_point_and_unwind_information(self):
        build = objc4_build()
        self.assertEqual(sorted(build.MESSENGERS), sorted(ARCHITECTURES))
        for architecture, spec in sorted(ARCHITECTURES.items()):
            with self.subTest(architecture=architecture):
                self.assertEqual(build.MESSENGERS[architecture], "elf/" + spec["messenger"])
                flags = build.flags("%s-nashi-linux-gnu" % architecture, os.path.join(PORT, "include"), False)[".S"]
                flags = flags[flags.index("-target") + 2:]  # the triple is given here
                obj = self.assemble(architecture, os.path.join(PORT, spec["messenger"]), flags)
                self.check_object(architecture, obj, spec["entries"])

    def test_each_forward_handler_assembles_for_its_triple_with_unwind_information(self):
        # build-frameworks takes the file of the machine's architecture, and it is the one here.
        names = build_frameworks().ASSEMBLY_NAMES
        self.assertEqual(sorted(names), sorted(ARCHITECTURES))
        for architecture, spec in sorted(ARCHITECTURES.items()):
            self.assertEqual(spec["trampoline"], "ForwardingTrampoline-%s.S" % names[architecture])
        for architecture, spec in sorted(ARCHITECTURES.items()):
            with self.subTest(architecture=architecture):
                obj = self.assemble(architecture, os.path.join(OBJC_RUNTIME, spec["trampoline"]), [])
                self.check_object(architecture, obj, spec["handlers"])
                # Hidden: the handler is the library's own, reached through objc_setForwardHandler.
                symbols = self.run_tool([self.tool("llvm-readelf"), "--symbols", "-W", obj])
                for name in spec["handlers"]:
                    self.assertRegex(symbols, r"FUNC\s+GLOBAL\s+HIDDEN\s+\S+\s+%s\n" % re.escape(name))

    def test_a_file_refuses_the_other_architecture(self):
        # Each file is written for one architecture and says so, rather than assembling to nothing.
        for architecture, spec in sorted(ARCHITECTURES.items()):
            other = [name for name in ARCHITECTURES if name != architecture][0]
            with self.subTest(architecture=architecture):
                target = os.path.join(self.work, "wrong-%s.o" % architecture)
                run = subprocess.run([self.clang, "-target", "%s-nashi-linux-gnu" % other, "-c",
                                      os.path.join(OBJC_RUNTIME, spec["trampoline"]), "-o", target],
                                     stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
                self.assertNotEqual(run.returncode, 0)
                self.assertIn("written for %s alone" % architecture, run.stderr)


if __name__ == "__main__":
    unittest.main()
