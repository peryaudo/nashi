#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the Objective-C metadata the compilers emit for the Nashi target, run by `make check`
through test_build.py.

The runtime of the target is the port of objc4 in ThirdParty/objc4. It learns of an image from
`objcrt.o`, which hands it the image's metadata sections: the ELF sections named in
ThirdParty/objc4/elf/objcrt.h, the Mach-O names without the leading `__`. These tests hold the
two compilers to that:

- clang, as toolchain/build keeps it for the target beside the kept compiler (`good_clang`
  there): it is unpatched and reads a configuration file for `-target <arch>-nashi-linux-gnu`
  (toolchain/README.md, "The clang of the target"). The tests of it name the target and nothing
  else: no runtime, no registration object, no library of the runtime. The file is found by
  the triple as it is written, so the two compilers are held to the same triples: what swiftc
  takes for the target is what clang finds a file for, but for an OS version of one component,
  which is stated here as the difference it is.
- swiftc, the compiler toolchain/build kept of the last good build (found and judged as in
  test_target.py), for `@objc` classes, extensions and protocols.

What is tried: the sections and class symbols of an object file of each compiler, for aarch64
and x86_64 (objc_metadata/Freestanding.*, which include nothing); the runtime clang is told of
when swiftc imports a header; the link line of swiftc's driver; and a program in which classes
compiled by clang and classes compiled by swiftc are found by `objc_getClass` before `main` and
then used across the two languages (objc_metadata/main.m), in one image, with the classes in a
shared library, and linked by swiftc's driver with unused sections collected. The program runs
against both builds of the runtime and counts its checks; the number is written here. A program
compiled by clang alone (objc_metadata/objc_only.m) is linked by the driver as well: none of its
objects asks for the runtime's library, so the driver's link line has to. The same program is
compiled and linked by the clang of the target alone, and the driver links it with that clang,
found beside it, and with lld (patch 0023), or the linker `-use-ld` names. A configuration file has no conditions,
so a relocatable link would take the registration object into its output: it names the runtime's
library by its file, which both linkers refuse in such a link, and the relocatable link that
works is the one made without the file. Both are tried here.

The objects of the larger program are compiled as test_objc4.py compiles its programs, by the
pinned clang of the build tree, which has no configuration file and is told the runtime there.

The target has no standard library and no Swift runtime yet (toolchain/README.md). The Swift
sources are therefore checked against a module named Swift compiled here from
objc_metadata/Stdlib.swift, are written to call nothing of the Swift runtime, and are linked
with objc_metadata/SwiftRuntimeStandIn.c, which defines the one data symbol of that runtime the
metadata of a class names. The header Objective-C sees of the Swift classes is written by hand
(objc_metadata/SwiftClasses.h). The driver is given a resource directory made here, with
objcrt.o of the runtime's build, an empty swiftrt.o, and the stand-in as libswiftCore.so.

The runtime has a messenger for aarch64 alone, so the program runs on aarch64; elsewhere the
tests that need it fail and say so, as those of test_objc4.py do.
"""
import os
import platform
import re
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SOURCES = os.path.join(HERE, "objc_metadata")
OBJCRT_H = os.path.join(ROOT, "ThirdParty", "objc4", "elf", "objcrt.h")
SECONDS = 300
ARCHES = ("aarch64", "x86_64")
CHECKS = 95
SWIFT_FLAGS = ("-parse-stdlib", "-disable-implicit-concurrency-module-import", "-disable-implicit-string-processing-module-import")
CLASS_FLAGS = ("-parse-as-library", "-O", "-enforce-exclusivity=unchecked", "-disable-objc-attr-requires-foundation-module",
               "-validate-tbd-against-ir=missing")
SECTION = re.compile(r"^\s*\[\s*\d+\]\s+(\S+)\s+(\S+)\s+[0-9a-f]+\s+[0-9a-f]+\s+([0-9a-f]+)\s", re.M)
SWIFT_SELECTORS = {"value", "init", "dealloc"}  # what the object of Freestanding.swift sends by selector
NO_START_STOP_GC = ["-Xlinker", "-z", "-Xlinker", "nostart-stop-gc"]

sys.path.insert(0, HERE)
import test_objc4  # noqa: E402
import test_target  # noqa: E402


def scanned_sections():
    """The names of the sections an image hands to the runtime: the list of objcrt.h."""
    with open(OBJCRT_H) as f:
        text = f.read()
    start = text.index("#define OBJC_ELF_SECTIONS(X)")
    names = re.findall(r"^\s*X\(\s*\w+\s*,\s*(\w+)\s*\)", text[start:text.index("enum objc_elf_section_kind", start)], re.M)
    if len(names) < 10 or len(set(names)) != len(names) or "objc_classlist" not in names:
        raise AssertionError("%s: the list OBJC_ELF_SECTIONS was not understood: %s" % (OBJCRT_H, names))
    return set(names)


def tearDownModule():
    test_objc4.Toolchain.discard()


class Case(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        import json
        tool = test_target.load_tool()
        with open(test_target.PINS) as f:
            (pin,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "swift"]
        cls.tool = tool
        cls.swiftc, problem = test_target.compiler_to_try(tool, os.path.join(tool.toolchain_dir(), "build"), pin, test_target.PATCHES)
        if problem is not None:
            raise AssertionError(problem)
        cls.clang, problem = test_objc4.pinned_clang()
        if problem is not None:
            raise AssertionError(problem)
        try:
            cls.target_clang = tool.good_clang(os.path.join(tool.toolchain_dir(), "build"))
        except tool.Failed as error:
            raise AssertionError("%s; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)" % error)
        cls.version = test_target.oracle_ios_version()
        cls.scanned = scanned_sections()
        cls.work = tempfile.mkdtemp(prefix="nashi-objc-metadata-test-")
        cls.addClassCleanup(shutil.rmtree, cls.work, True)

    def run_checked(self, command, cwd=None):
        """(stdout, stderr) of a command that must end with status 0."""
        run = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=cwd or self.work)
        self.assertEqual(run.returncode, 0, "%s\n%s%s" % (" ".join(command), run.stdout, run.stderr))
        return run.stdout, run.stderr

    def llvm(self, name, *args):
        return self.run_checked([os.path.join(os.path.dirname(self.clang), name)] + list(args))[0]

    def directory(self, name):
        path = os.path.join(self.work, name)
        os.makedirs(path, exist_ok=True)
        return path

    def stdlib(self, triple):
        """A directory with the module Swift for `triple`, compiled from Stdlib.swift."""
        directory = os.path.join(self.work, "stdlib-" + triple)
        if not os.path.isdir(directory):
            os.mkdir(directory)
            out, err = self.run_checked([self.swiftc, "-frontend", "-emit-module", "-module-name", "Swift", "-target", triple, *SWIFT_FLAGS,
                                         "-o", os.path.join(directory, "Swift.swiftmodule"), os.path.join(SOURCES, "Stdlib.swift")])
            self.assertEqual(err, "")
        return directory

    def swift_command(self, triple, module, source, header, *flags):
        return [self.swiftc, "-frontend", "-module-name", module, "-target", triple, *SWIFT_FLAGS, *CLASS_FLAGS,
                "-I", self.stdlib(triple), "-module-cache-path", self.directory("module-cache"),
                "-import-objc-header", os.path.join(SOURCES, header), *flags, os.path.join(SOURCES, source)]

    def swift_object(self, triple, module, source, header, target, *flags):
        """Compile one Swift source of objc_metadata with its bridging header; the object file."""
        out, err = self.run_checked(self.swift_command(triple, module, source, header, "-c", "-o", target, *flags))
        self.assertNotIn("error:", err)
        return target

    def sections(self, obj):
        """{name: bytes} of the sections of an object file whose names begin with objc_, summed by name."""
        found = {}
        for name, kind, size in SECTION.findall(self.llvm("llvm-readelf", "-S", "-W", obj)):
            if name.startswith("objc_"):
                self.assertEqual(kind, "PROGBITS", name)
                found[name] = found.get(name, 0) + int(size, 16)
        return found

    def class_symbols(self, obj):
        """(defined, undefined): the OBJC_CLASS_$_ and OBJC_METACLASS_$_ symbols of an object file."""
        defined, undefined = set(), set()
        for line in self.llvm("llvm-nm", obj).splitlines():
            fields = line.split()
            if fields[-1].startswith(("OBJC_CLASS_$_", "OBJC_METACLASS_$_")):
                (undefined if fields[-2] == "U" else defined).add(fields[-1])
                self.assertIn(fields[-2], ("U", "D"), line)
        return defined, undefined

    def image_info(self, obj):
        """The (version, flags) words of the objc_imageinfo section of an object file of one entry."""
        dump = self.llvm("llvm-readelf", "-x", "objc_imageinfo", obj)
        (words,) = re.findall(r"^0x00000000 ([0-9a-f]{8}) ([0-9a-f]{8})\s", dump, re.M)
        return tuple(int.from_bytes(bytes.fromhex(word), "little") for word in words)


def both(*names):
    return ["OBJC_%s_$_%s" % (kind, name) for name in names for kind in ("CLASS", "METACLASS")]


class ObjectFiles(Case):
    """What each compiler puts into an object file, for both architectures."""

    def test_swiftc_emits_the_metadata_of_objc_classes_into_the_sections_the_runtime_scans(self):
        for arch in ARCHES:
            triple = arch + "-nashi-linux-gnu"
            with self.subTest(triple=triple):
                obj = self.swift_object(triple, "NMStatic", "Freestanding.swift", "Freestanding.h",
                                        os.path.join(self.directory("static"), "Freestanding-%s.o" % arch))
                self.assertRegex(self.llvm("llvm-readelf", "-h", obj), r"Class:\s+ELF64")
                sections = self.sections(obj)
                # Three classes, one category (the extension), two protocols with a reference each, the
                # class the inline function of the header names, and one entry of image information.
                self.assertEqual({name: size for name, size in sections.items() if name != "objc_selrefs"},
                                 {"objc_classlist": 24, "objc_catlist": 8, "objc_protolist": 16, "objc_protorefs": 16,
                                  "objc_classrefs": 8, "objc_imageinfo": 8})
                # One pointer per selector the object sends, each selector once.
                self.assertEqual(sections["objc_selrefs"], 8 * len(SWIFT_SELECTORS))
                self.assertEqual(sorted(re.findall(r"\bL_selector\((\w+)\)", self.llvm("llvm-readelf", "-s", "-W", obj))),
                                 sorted(SWIFT_SELECTORS))
                self.assertEqual(set(sections) - self.scanned, set())
                defined, undefined = self.class_symbols(obj)
                self.assertEqual(defined, set(both("NMFirst", "_TtC8NMStatic8NMSecond")))
                self.assertEqual(undefined, set(both("NMBase", "_TtCs12_SwiftObject")))
                version, flags = self.image_info(obj)
                self.assertEqual(version, 0)
                # objc-abi.h of objc4: the Swift ABI version of the image is 7 (SwiftVersion5), and
                # categories may hold class properties.
                self.assertEqual((flags >> 8) & 0xff, 7)
                self.assertEqual(flags & 0x40, 0x40)

    def test_the_symbols_swiftc_emits_for_an_objc_class_pass_its_own_validation(self):
        # The compiler checks the public symbols of the IR against the list it derives from the
        # declarations; that list named the class symbols as Mach-O does. CLASS_FLAGS asks for the check.
        self.assertIn("-validate-tbd-against-ir=missing", CLASS_FLAGS)
        for arch in ARCHES:
            triple = arch + "-nashi-linux-gnu"
            with self.subTest(triple=triple):
                command = self.swift_command(triple, "NMStatic", "Freestanding.swift", "Freestanding.h", "-emit-ir", "-o",
                                             os.path.join(self.directory("static"), "Freestanding-%s.ll" % arch))
                out, err = self.run_checked(command)
                self.assertNotIn("TBD", err)
                with open(command[command.index("-o") + 1]) as f:
                    ir = f.read()
                for symbol in both("NMFirst", "_TtC8NMStatic8NMSecond"):
                    self.assertRegex(ir, r'(?m)^@"%s" = (?!external |extern_weak |internal |private |hidden )' % re.escape(symbol))

    def test_clang_emits_the_metadata_into_the_sections_the_runtime_scans_for_the_target_alone(self):
        for triple in [arch + suffix for arch in ARCHES for suffix in ("-nashi-linux-gnu", "-nashi-linux17.0-gnu")]:
            with self.subTest(triple=triple):
                obj = os.path.join(self.directory("static"), "freestanding-%s.o" % triple)
                out, err = self.run_checked([self.target_clang, "-target", triple, "-fPIC", "-O1", "-Wall",
                                             "-Werror", "-c", os.path.join(SOURCES, "freestanding.m"), "-o", obj])
                self.assertEqual(err, "")
                sections = self.sections(obj)
                # Two classes, one category, one protocol, one class and one superclass referred to.
                self.assertEqual({name: size for name, size in sections.items() if name != "objc_selrefs"},
                                 {"objc_classlist": 16, "objc_catlist": 8, "objc_protolist": 8, "objc_classrefs": 8,
                                  "objc_superrefs": 8, "objc_imageinfo": 8})
                # value is the one selector sent as a message; alloc and init go through objc_alloc_init.
                self.assertEqual(sections["objc_selrefs"], 8)
                self.assertEqual(set(sections) - self.scanned, set())
                defined, undefined = self.class_symbols(obj)
                self.assertEqual((defined, undefined), (set(both("NMBase", "NMThird")), set()))
                version, flags = self.image_info(obj)
                self.assertEqual((version, (flags >> 8) & 0xff, flags & 0x40), (0, 0, 0x40))


class Configuration(Case):
    """The Objective-C runtime clang compiles for, by the triple it is given."""

    def runtimes(self, clang, *flags):
        """The -fobjc-runtime arguments of the compile job `clang` plans for an Objective-C source and `flags`."""
        run = subprocess.run([clang, *flags, "-###", "-c", os.path.join(SOURCES, "freestanding.m")], stdin=subprocess.DEVNULL,
                             capture_output=True, text=True, timeout=SECONDS, cwd=self.work)
        self.assertEqual(run.returncode, 0, run.stderr)
        (job,) = [shlex.split(line) for line in run.stderr.splitlines() if '"-cc1"' in line]
        return [arg for arg in job if arg.startswith("-fobjc-runtime=")]

    def test_clang_compiles_for_the_runtime_of_the_pinned_ios_version_on_the_nashi_triples(self):
        for arch in ARCHES:
            for flags in (("-target", arch + "-nashi-linux-gnu"), ("--target=%s-nashi-linux-gnu" % arch,),
                          ("-target", arch + "-nashi-linux17.0-gnu")):
                with self.subTest(flags=flags):
                    self.assertEqual(self.runtimes(self.target_clang, *flags), ["-fobjc-runtime=ios-" + self.version])
        self.assertEqual(self.runtimes(os.path.join(os.path.dirname(self.target_clang), "clang++"), "-target", "aarch64-nashi-linux-gnu"),
                         ["-fobjc-runtime=ios-" + self.version])

    def compiles_for_ios(self, triple):
        """Whether swiftc compiles sources written for iOS on `triple`: what the target is to it."""
        source = os.path.join(self.work, "os.swift")
        with open(source, "w") as f:
            f.write('#if os(iOS)\n#warning("for iOS")\n#else\n#warning("for another")\n#endif\n')
        run = subprocess.run([self.swiftc, "-frontend", "-typecheck", "-parse-stdlib", "-diagnostic-style", "llvm", "-target", triple, source],
                             stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=self.work)
        self.assertEqual(run.returncode, 0, run.stderr)
        (said,) = re.findall(r"warning: for (iOS|another)$", run.stderr, re.M)
        return said == "iOS"

    def test_swiftc_and_clang_take_the_same_triples_for_the_target(self):
        # clang has a file per way to write the architecture, and finds it for an OS version with a minor component.
        # For a version of one component it looks for no other name (toolchain/README.md): there the two differ.
        self.assertEqual(sorted(self.tool.NASHI_TRIPLES), ["%s-nashi-linux-gnu" % arch for arch in ("aarch64", "arm64", "x86_64")])
        ios, gnu = ["-fobjc-runtime=ios-" + self.version], ["-fobjc-runtime=gcc"]
        for written in self.tool.NASHI_TRIPLES:
            for version in ("", "17.0", "5.15.0", "0.5"):
                triple = written.replace("-linux-", "-linux%s-" % version)
                with self.subTest(triple=triple):
                    self.assertEqual((self.compiles_for_ios(triple), self.runtimes(self.target_clang, "-target", triple)), (True, ios))
            for version in ("17", "0"):
                triple = written.replace("-linux-", "-linux%s-" % version)
                with self.subTest(triple=triple):
                    self.assertEqual((self.compiles_for_ios(triple), self.runtimes(self.target_clang, "-target", triple)), (True, gnu))
        for triple in ("amd64-nashi-linux-gnu", "riscv64-nashi-linux-gnu", "armv7-nashi-linux-gnu", "i686-nashi-linux-gnu",
                       "aarch64-nashi-linux-gnu2.31", "arm64-nashi-linux17.0-gnu2.31", "aarch64-nashi-linux-gnueabihf",
                       "aarch64-nashi-linux-musl", "aarch64-nashiX-linux-gnu", "aarch64-Nashi-linux-gnu", "aarch64-unknown-linux-gnu"):
            with self.subTest(triple=triple):
                self.assertEqual((self.compiles_for_ios(triple), self.runtimes(self.target_clang, "-target", triple)), (False, gnu))

    def test_other_triples_keep_the_gnu_runtime_and_a_flag_still_names_another(self):
        for triple in ("aarch64-unknown-linux-gnu", "x86_64-unknown-linux-gnu", "aarch64-nashi-linux-musl"):
            with self.subTest(triple=triple):
                self.assertEqual(self.runtimes(self.target_clang, "-target", triple), ["-fobjc-runtime=gcc"])
        nashi = ("-target", "aarch64-nashi-linux-gnu")
        self.assertEqual(self.runtimes(self.target_clang, *nashi, "-fobjc-runtime=ios-9.0"), ["-fobjc-runtime=ios-9.0"])
        self.assertEqual(self.runtimes(self.target_clang, *nashi, "--no-default-config"), ["-fobjc-runtime=gcc"])

    def test_the_clang_of_the_build_tree_reads_no_configuration_file(self):
        # Every worktree links the runtime's own library and the programs of test_objc4.py with it,
        # each with a link line of its own.
        self.assertNotEqual(os.path.dirname(os.path.realpath(self.clang)), os.path.dirname(os.path.realpath(self.target_clang)))
        self.assertEqual(self.runtimes(self.clang, "-target", "aarch64-nashi-linux-gnu"), ["-fobjc-runtime=gcc"])

    def test_a_link_of_the_target_gets_the_registration_object_the_library_and_keeps_the_sections(self):
        arch = platform.machine()
        with open(os.path.join(self.work, "input.o"), "w"):
            pass
        directory = os.path.dirname(self.target_clang)
        objcrt = os.path.join(directory, "..", "lib", "swift", "nashi", arch, "objcrt.o")
        self.assertTrue(os.path.isfile(objcrt), objcrt)

        def link(*flags):
            run = subprocess.run([self.target_clang, *flags, "-###", "input.o", "-o", "program"], stdin=subprocess.DEVNULL,
                                 capture_output=True, text=True, timeout=SECONDS, cwd=self.work)
            self.assertEqual(run.returncode, 0, run.stderr)
            (job,) = [shlex.split(line) for line in run.stderr.splitlines() if '"input.o"' in line]
            return job

        # The library is named by its file, the shared library: a relocatable link is refused it.
        library = "-l:libobjc.so"
        named = (library, "-lobjc", "nostart-stop-gc")
        written = sorted(triple for triple, of in self.tool.NASHI_TRIPLES.items() if of == arch)
        self.assertIn(arch + "-nashi-linux-gnu", written)
        for flags in [("-target", triple) for triple in written] + [("-target", arch + "-nashi-linux-gnu", "-shared"),
                                                                    ("-target", arch + "-nashi-linux-gnu", "-fuse-ld=lld"),
                                                                    ("-target", arch + "-nashi-linux17.0-gnu")]:
            with self.subTest(flags=flags):
                job = link(*flags)
                self.assertEqual([arg for arg in job if arg.endswith("objcrt.o")], [objcrt])
                self.assertLess(job.index("input.o"), job.index(objcrt))
                self.assertEqual(job.count(library), 1)
                self.assertNotIn("-lobjc", job)
                self.assertLess(job.index(objcrt), job.index(library))
                self.assertEqual(job.count("nostart-stop-gc"), 1)
                self.assertEqual(job[job.index("nostart-stop-gc") - 1], "-z")
        for flags in (("-target", arch + "-unknown-linux-gnu"), ("-target", arch + "-nashi-linux-gnu", "--no-default-config")):
            with self.subTest(flags=flags):
                job = link(*flags)
                self.assertEqual([arg for arg in job if arg.endswith("objcrt.o") or arg in named], [])
        # The file has no conditions (toolchain/README.md): without it a link without start
        # files and a relocatable link have none of the three. With it the relocatable link is
        # planned with the shared library, which the linker refuses (Program below).
        for flag in ("-nostartfiles", "-nostdlib", "-r"):
            with self.subTest(flag=flag):
                job = link("-target", arch + "-nashi-linux-gnu", flag, "--no-default-config")
                self.assertEqual([arg for arg in job if arg.endswith("objcrt.o") or arg in named], [])
        job = link("-target", arch + "-nashi-linux-gnu", "-r")
        self.assertEqual([arg for arg in job if arg in named], [library, "nostart-stop-gc"])
        # A compile job takes none of the three, and says nothing of them.
        out, err = self.run_checked([self.target_clang, "-target", arch + "-nashi-linux-gnu", "-Wall", "-Werror", "-c",
                                     os.path.join(SOURCES, "SwiftRuntimeStandIn.c"), "-o", os.path.join(self.work, "c-source.o")])
        self.assertEqual(err, "")


class Importer(Case):
    """The Objective-C runtime swiftc names to the clang that imports headers."""

    def runtimes(self, triple, *flags):
        """The -fobjc-runtime arguments of the importer's clang invocation for `triple`."""
        run = subprocess.run([self.swiftc, "-frontend", "-typecheck", "-parse-stdlib", "-dump-clang-diagnostics", "-target", triple,
                              *flags, test_target.CONDITIONS], stdin=subprocess.DEVNULL, capture_output=True, text=True,
                             timeout=SECONDS, cwd=self.work)
        self.assertEqual(run.returncode, 0, run.stderr)
        (line,) = re.findall(r"^clang importer cc1 args: (.*)$", run.stderr, re.M)
        return [arg for arg in shlex.split(line) if arg.startswith("-fobjc-runtime=")]

    def test_the_importer_compiles_for_the_runtime_of_the_pinned_ios_version_on_every_nashi_triple(self):
        self.assertEqual(self.version, "26.2", "patch 0004 carries the default version the importer names; see toolchain/README.md")
        for arch in ARCHES:
            for version in ("", "17.0", "12.0", "26.2", "27.0"):
                triple = test_target.nashi_triple(arch, version)
                with self.subTest(triple=triple):
                    self.assertEqual(self.runtimes(triple), ["-fobjc-runtime=ios-" + self.version])

    def test_other_triples_keep_their_runtime_and_a_flag_still_names_another(self):
        self.assertEqual(self.runtimes("aarch64-unknown-linux-gnu", "-enable-objc-interop"), ["-fobjc-runtime=ios-7.0"])
        self.assertEqual(self.runtimes("aarch64-nashi-linux-musl", "-enable-objc-interop"), ["-fobjc-runtime=ios-7.0"])
        self.assertEqual(self.runtimes("arm64-apple-ios17.0-simulator"), ["-fobjc-runtime=ios-17.0.0"])
        self.assertEqual(self.runtimes("aarch64-nashi-linux-gnu", "-disable-objc-interop"), [])
        self.assertEqual(self.runtimes("aarch64-nashi-linux-gnu", "-Xcc", "-fobjc-runtime=ios-9.0"), ["-fobjc-runtime=ios-9.0"])

    def test_an_inline_function_of_a_header_gets_the_entry_points_of_that_runtime(self):
        # objc_alloc_init is an entry point of the runtime of iOS 12.2 and later; for iOS 7.0 clang
        # sends alloc and init as messages.
        for arch in ARCHES:
            for triple in (arch + "-nashi-linux-gnu", arch + "-nashi-linux17.0-gnu"):
                with self.subTest(triple=triple):
                    ir = os.path.join(self.directory("static"), "inline-%s.ll" % triple)
                    self.run_checked(self.swift_command(triple, "NMStatic", "Freestanding.swift", "Freestanding.h", "-emit-ir", "-o", ir))
                    with open(ir) as f:
                        text = f.read()
                    (body,) = re.findall(r"(?ms)^define [^\n]*@NMMakeBase\(\).*?^}", text)
                    self.assertIn("@objc_alloc_init(", body)
                    self.assertNotIn("@objc_msgSend", body)
        ir = os.path.join(self.directory("static"), "inline-ios7.ll")
        self.run_checked(self.swift_command("aarch64-nashi-linux-gnu", "NMStatic", "Freestanding.swift", "Freestanding.h", "-emit-ir",
                                            "-o", ir, "-Xcc", "-fobjc-runtime=ios-7.0"))
        with open(ir) as f:
            (body,) = re.findall(r"(?ms)^define [^\n]*@NMMakeBase\(\).*?^}", f.read())
        self.assertNotIn("@objc_alloc_init(", body)
        self.assertIn("@objc_msgSend", body)


class Driver(Case):
    """The link line of swiftc's driver."""

    def link_job(self, triple, *flags):
        """(the arguments of the link job, the resource directory given) for an object file and `flags`."""
        resources = os.path.join(self.work, "resources-for-jobs")
        with open(os.path.join(self.work, "input.o"), "w"):
            pass
        run = subprocess.run([self.swiftc, "-driver-print-jobs", "-target", triple, "-resource-dir", resources, *flags, "input.o"],
                             stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=self.work)
        self.assertEqual(run.returncode, 0, run.stderr)
        jobs = [shlex.split(line) for line in run.stdout.splitlines()]
        (job,) = [job for job in jobs if "input.o" in job and not job[0].endswith("swift-autolink-extract")]
        return job, resources

    @staticmethod
    def holds(job, sequence):
        return any(job[i:i + len(sequence)] == sequence for i in range(len(job) - len(sequence) + 1))

    def test_an_executable_and_a_shared_library_of_the_target_get_the_registration_object_and_keep_its_sections(self):
        for arch in ARCHES:
            for flags in (("-o", "program"), ("-emit-library", "-o", "libthing.so")):
                with self.subTest(arch=arch, flags=flags):
                    job, resources = self.link_job(arch + "-nashi-linux-gnu", *flags)
                    directory = os.path.join(resources, "nashi", arch)
                    self.assertEqual([arg for arg in job if arg.endswith(("objcrt.o", "swiftrt.o"))],
                                     [os.path.join(directory, "swiftrt.o"), os.path.join(directory, "objcrt.o")])
                    self.assertLess(job.index(os.path.join(directory, "objcrt.o")), job.index("input.o"))
                    self.assertTrue(self.holds(job, NO_START_STOP_GC), job)
                    self.assertEqual(job.count("nostart-stop-gc"), 1)
                    # The line is complete: clang's configuration file for the target must not add to it.
                    self.assertEqual(job.count("--no-default-config"), 1)
                    # objcrt.o calls the runtime; its library comes behind the objects that need it.
                    self.assertEqual(job.count("-lobjc"), 1)
                    self.assertLess(job.index("input.o"), job.index("-lobjc"))

    def test_without_start_files_no_registration_object_is_linked_and_the_sections_are_still_kept(self):
        job, resources = self.link_job("aarch64-nashi-linux-gnu", "-nostartfiles", "-o", "program")
        self.assertEqual([arg for arg in job if arg.endswith(("objcrt.o", "swiftrt.o"))], [])
        self.assertNotIn("-lobjc", job)
        self.assertTrue(self.holds(job, NO_START_STOP_GC), job)
        self.assertEqual(job.count("--no-default-config"), 1)

    def test_other_triples_keep_their_link_line(self):
        for triple in ("aarch64-unknown-linux-gnu", "x86_64-unknown-linux-gnu", "aarch64-nashi-linux-musl"):
            with self.subTest(triple=triple):
                job, resources = self.link_job(triple, "-o", "program")
                self.assertEqual([os.path.basename(arg) for arg in job if arg.endswith(("objcrt.o", "swiftrt.o"))], ["swiftrt.o"])
                self.assertNotIn("nostart-stop-gc", job)
                self.assertNotIn("-lobjc", job)
                self.assertNotIn("--no-default-config", job)


class Program(Case):
    """Classes of both compilers in a running program: objc_metadata/main.m."""

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.toolchain = test_objc4.Toolchain.get()
        cls.triple = cls.toolchain.triple

    def objects(self, variant):
        """The object files of the program for the runtime `variant`: (main, [the classes of both compilers and the stand-in])."""
        directory = self.directory("program-" + variant)
        include = os.path.join(self.toolchain.runtime[variant], "include")
        main, classes, standin = (self.toolchain.compile(variant, directory, os.path.join(SOURCES, name), ("-Werror",))
                                  for name in ("main.m", "classes.m", "SwiftRuntimeStandIn.c"))
        swift = self.swift_object(self.triple, "NMClasses", "Classes.swift", "Classes.h", os.path.join(directory, "Classes.swift.o"),
                                  "-Xcc", "-I" + include)
        # What the Swift object needs of a Swift runtime is the one symbol the stand-in defines.
        undefined = {line.split()[-1] for line in self.llvm("llvm-nm", "-u", swift).splitlines()}
        self.assertEqual({name for name in undefined if not name.startswith(("objc_", "OBJC_", "_objc_"))}, {"$sBOWV"})
        return main, [classes, swift, standin]

    def passes(self, program):
        status, out, err = test_objc4.execute([program])
        self.assertEqual((status, out), (0, "done metadata: %d checks\n" % CHECKS), err)
        self.assertEqual(err, "")

    def test_classes_of_clang_and_of_swiftc_in_one_image_are_found_at_start_and_work_together(self):
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                main, classes = self.objects(variant)
                self.passes(self.toolchain.link(variant, os.path.join(self.directory("program-" + variant), "one-image"), [main] + classes))

    def test_classes_in_a_shared_library_are_found_at_the_start_of_the_program_that_links_it(self):
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                main, classes = self.objects(variant)
                directory = self.directory("program-" + variant)
                self.toolchain.link(variant, os.path.join(directory, "libnmclasses.so"), classes, shared=True)
                self.passes(self.toolchain.link(variant, os.path.join(directory, "with-library"), [main],
                                                flags=("-L", directory, "-lnmclasses")))

    def test_without_the_registration_object_no_class_of_the_image_is_found(self):
        # What the tests above rest on: the classes are found because the image registers its sections.
        variant = "release"
        main, classes = self.objects(variant)
        program = self.toolchain.link(variant, os.path.join(self.directory("program-" + variant), "unregistered"), [main] + classes,
                                      objcrt=0)
        status, out, err = test_objc4.execute([program])
        self.assertNotEqual(status, 0)
        self.assertNotIn("done metadata", out)
        self.assertEqual(err.count("check failed: at_start[i] != Nil"), 7, err)

    def resources(self, variant):
        """A resource directory for the driver: what the target will hold beside its standard library."""
        resources = self.directory("resources-" + variant)
        arch_directory = os.path.join(resources, "nashi", platform.machine())
        if not os.path.isdir(arch_directory):
            os.makedirs(arch_directory)
            lib = os.path.join(self.toolchain.runtime[variant], "lib")
            shutil.copyfile(os.path.join(lib, "objcrt.o"), os.path.join(arch_directory, "objcrt.o"))
            empty = os.path.join(resources, "empty.c")
            with open(empty, "w") as f:
                f.write("")
            self.run_checked([self.clang, "-target", self.triple, "-fPIC", "-c", empty, "-o", os.path.join(arch_directory, "swiftrt.o")])
            self.run_checked([self.clang, "-target", self.triple, "-fuse-ld=lld", "-shared", "-fPIC",
                              os.path.join(SOURCES, "SwiftRuntimeStandIn.c"), "-o", os.path.join(resources, "nashi", "libswiftCore.so")])
        return resources

    def test_a_program_linked_by_the_driver_with_unused_sections_collected_finds_the_classes_of_both_compilers(self):
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                main, (classes, swift, standin) = self.objects(variant)
                directory = self.directory("program-" + variant)
                lib = os.path.join(self.toolchain.runtime[variant], "lib")
                # Why the driver passes -z nostart-stop-gc: lld, asked to collect, drops the class list
                # clang emitted, which nothing but the __start_ and __stop_ symbols refers to.
                collected = os.path.join(directory, "collected")
                self.run_checked([self.clang, "-target", self.triple, "-fuse-ld=lld", "-Wl,--gc-sections", main, classes, swift, standin,
                                  os.path.join(lib, "objcrt.o"), "-L", lib, "-lobjc", "-o", collected])
                self.assertEqual(self.linked_sections(collected)["objc_classlist"], 16)
                program = os.path.join(directory, "by-driver")
                out, err = self.run_checked([self.swiftc, "-target", self.triple, "-resource-dir", self.resources(variant),
                                             "-tools-directory", os.path.dirname(self.clang), "-use-ld=lld", "-Xlinker", "--gc-sections",
                                             "-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib, main, classes, swift, "-o", program])
                # Four classes of clang and two of swiftc.
                self.assertEqual(self.linked_sections(program)["objc_classlist"], 48)
                self.assertRegex(self.llvm("llvm-readelf", "-d", "-W", program), r"\(NEEDED\)\s+Shared library: \[libobjc\.so\.A\]")
                self.passes(program)

    def test_a_program_of_objective_c_alone_linked_by_the_driver_finds_its_class_at_start(self):
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                directory = self.directory("alone-" + variant)
                alone = self.toolchain.compile(variant, directory, os.path.join(SOURCES, "objc_only.m"), ("-Werror",))
                lib = os.path.join(self.toolchain.runtime[variant], "lib")
                program = os.path.join(directory, "alone")
                self.run_checked([self.swiftc, "-target", self.triple, "-resource-dir", self.resources(variant),
                                  "-tools-directory", os.path.dirname(self.clang), "-use-ld=lld",
                                  "-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib, alone, "-o", program])
                self.assertEqual(self.linked_sections(program)["objc_classlist"], 8)
                self.assertRegex(self.llvm("llvm-readelf", "-d", "-W", program), r"\(NEEDED\)\s+Shared library: \[libobjc\.so\.A\]")
                status, out, err = test_objc4.execute([program])
                self.assertEqual((status, out, err), (0, "done alone: 3 checks\n", ""))

    def alone(self, variant, name, *flags):
        """objc_only.m compiled and linked for the target by clang alone, with `flags` at the link; the program."""
        directory = self.directory("plain-" + variant)
        runtime = self.toolchain.runtime[variant]
        lib = os.path.join(runtime, "lib")
        obj = os.path.join(directory, "objc_only.o")
        out, err = self.run_checked([self.target_clang, "-target", self.triple, "-Wall", "-Werror", "-Wno-unknown-warning-option",
                                     "-I", os.path.join(runtime, "include"), "-I", test_objc4.SOURCES, "-c",
                                     os.path.join(SOURCES, "objc_only.m"), "-o", obj])
        self.assertEqual(err, "")
        program = os.path.join(directory, name)
        self.run_checked([self.target_clang, "-target", self.triple, *flags, obj, "-L", lib, "-Wl,-rpath," + lib, "-o", program])
        return program

    def test_a_program_compiled_and_linked_by_clang_for_the_target_alone_finds_its_class_at_start(self):
        for variant in test_objc4.VARIANTS:
            for name, flags in (("default-linker", ()), ("lld-collected", ("-fuse-ld=lld", "-Wl,--gc-sections"))):
                with self.subTest(variant=variant, flags=flags):
                    program = self.alone(variant, name, *flags)
                    self.assertEqual(self.linked_sections(program)["objc_classlist"], 8)
                    self.assertRegex(self.llvm("llvm-readelf", "-d", "-W", program), r"\(NEEDED\)\s+Shared library: \[libobjc\.so\.A\]")
                    status, out, err = test_objc4.execute([program])
                    self.assertEqual((status, out, err), (0, "done alone: 3 checks\n", ""))

    def test_the_same_program_linked_without_the_configuration_file_registers_nothing(self):
        # What the test above rests on: the class is found because the configuration file links objcrt.o.
        program = self.alone("release", "unconfigured", "--no-default-config", "-Wl,--no-as-needed", "-lobjc")
        status, out, err = test_objc4.execute([program])
        self.assertNotEqual(status, 0)
        self.assertNotIn("done alone", out)
        self.assertIn("check failed: at_start != Nil", err)

    def test_a_relocatable_link_with_the_configuration_file_is_refused_and_leaves_no_object(self):
        # Such an object would hold objcrt.o, and the image linked from it would register twice.
        # The directories of both libraries named objc are given: neither is taken into an object.
        for variant in test_objc4.VARIANTS:
            for linker in ((), ("-fuse-ld=lld",)):
                for directories in ((), ("-L", os.path.join(self.toolchain.runtime[variant], "lib"))):
                    with self.subTest(variant=variant, linker=linker, directories=directories):
                        directory = self.directory("refused-" + variant)
                        self.alone(variant, "whole")
                        obj, merged = os.path.join(self.directory("plain-" + variant), "objc_only.o"), os.path.join(directory, "merged.o")
                        run = subprocess.run([self.target_clang, "-target", self.triple, *linker, "-r", obj, *directories, "-o", merged],
                                             stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=directory)
                        self.assertEqual(run.returncode, 1, run.stderr)
                        self.assertRegex(run.stderr, r"(attempted static link of dynamic object \S*libobjc\.so|"
                                                     r"(cannot find|unable to find library) -l:libobjc\.so)")
                        self.assertFalse(os.path.lexists(merged), merged)

    def test_a_relocatable_link_made_without_the_configuration_file_gives_an_object_whose_image_registers_once(self):
        # The link of the image adds the registration object, once.
        for variant in test_objc4.VARIANTS:
            for linker in ((), ("-fuse-ld=lld",)):
                with self.subTest(variant=variant, linker=linker):
                    directory = self.directory("relocatable-" + variant)
                    self.alone(variant, "whole")
                    lib = os.path.join(self.toolchain.runtime[variant], "lib")
                    obj, merged = os.path.join(self.directory("plain-" + variant), "objc_only.o"), os.path.join(directory, "merged.o")
                    self.run_checked([self.target_clang, "-target", self.triple, *linker, "--no-default-config", "-r", obj, "-o", merged])
                    self.assertEqual(self.linked_sections(merged)["objc_classlist"], 8)
                    self.assertEqual([line for line in self.llvm("llvm-nm", merged).splitlines() if "objc_elf_image_init" in line], [])
                    program = os.path.join(directory, "from-merged")
                    self.run_checked([self.target_clang, "-target", self.triple, *linker, merged, "-L", lib, "-Wl,-rpath," + lib,
                                      "-o", program])
                    self.assertEqual(len([line for line in self.llvm("llvm-nm", program).splitlines() if "objc_elf_image_init" in line]), 1)
                    status, out, err = test_objc4.execute([program])
                    self.assertEqual((status, out, err), (0, "done alone: 3 checks\n", ""))

    def test_a_shared_library_and_its_program_linked_by_clang_for_the_target_alone_each_register(self):
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                main, classes = self.objects(variant)
                directory = self.directory("plain-library-" + variant)
                lib = os.path.join(self.toolchain.runtime[variant], "lib")
                plain = [self.target_clang, "-target", self.triple, "-L", lib, "-Wl,-rpath," + lib]
                self.run_checked(plain + ["-shared", *classes, "-o", os.path.join(directory, "libnmclasses.so")])
                program = os.path.join(directory, "with-library")
                self.run_checked(plain + [main, "-L", directory, "-lnmclasses", "-Wl,-rpath," + directory, "-o", program])
                self.passes(program)

    def test_the_driver_links_with_the_clang_beside_it_and_lld_unless_another_is_named_and_the_image_registers_once(self):
        self.assertEqual(os.path.join(os.path.dirname(self.swiftc), "clang"), self.target_clang)
        for variant in test_objc4.VARIANTS:
            with self.subTest(variant=variant):
                directory = self.directory("beside-" + variant)
                alone = self.toolchain.compile(variant, directory, os.path.join(SOURCES, "objc_only.m"), ("-Werror",))
                lib = os.path.join(self.toolchain.runtime[variant], "lib")
                resources = self.resources(variant)
                # Why the driver passes --no-default-config: its link line names objcrt.o, and with
                # the configuration file the image holds a second one.
                twice = os.path.join(directory, "twice")
                self.run_checked([self.target_clang, "-target", self.triple, os.path.join(resources, "nashi", platform.machine(), "objcrt.o"),
                                  alone, "-L", lib, "-lobjc", "-Wl,-rpath," + lib, "-o", twice])
                status, out, err = test_objc4.execute([twice])
                self.assertEqual((status, out), (-signal.SIGABRT, ""), err)
                self.assertRegex(err, r"\(is objcrt\.o linked into it more than once\?\)\n$")
                program = os.path.join(directory, "alone")
                out, err = self.run_checked([self.swiftc, "-v", "-target", self.triple, "-resource-dir", resources,
                                             "-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib, alone, "-o", program])
                (job,) = [shlex.split(line) for line in (out + err).splitlines() if " --target=%s " % self.triple in line + " "]
                self.assertEqual(job[0], self.target_clang)
                self.assertEqual(job.count("--no-default-config"), 1)
                # The linker of the target is lld, as for its libraries: clang's own choice, the
                # GNU linker, warns of a segment at every link of a program that holds a key path.
                self.assertEqual([arg for arg in job if arg.startswith("-fuse-ld")], ["-fuse-ld=lld"])
                self.assertEqual(self.linked_sections(program)["objc_classlist"], 8)
                status, out, err = test_objc4.execute([program])
                self.assertEqual((status, out, err), (0, "done alone: 3 checks\n", ""))
                # A linker that is named is the one taken, and the image registers the same.
                named = os.path.join(directory, "alone-named")
                out, err = self.run_checked([self.swiftc, "-v", "-target", self.triple, "-resource-dir", resources, "-use-ld=bfd",
                                             "-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib, alone, "-o", named])
                (job,) = [shlex.split(line) for line in (out + err).splitlines() if " --target=%s " % self.triple in line + " "]
                self.assertEqual([arg for arg in job if arg.startswith("-fuse-ld")], ["-fuse-ld=bfd"])
                self.assertEqual(self.linked_sections(named)["objc_classlist"], 8)
                status, out, err = test_objc4.execute([named])
                self.assertEqual((status, out, err), (0, "done alone: 3 checks\n", ""))

    def test_the_driver_finds_the_registration_object_the_build_installed_and_clang_links_the_same_file(self):
        arch = platform.machine()
        with open(os.path.join(self.work, "input.o"), "w"):
            pass
        run = subprocess.run([self.swiftc, "-driver-print-jobs", "-target", self.triple, "input.o", "-o", "program"],
                             stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=self.work)
        self.assertEqual(run.returncode, 0, run.stderr)
        (objcrt,) = [arg for line in run.stdout.splitlines() for arg in shlex.split(line) if arg.endswith("objcrt.o")]
        self.assertTrue(os.path.isfile(objcrt), objcrt)
        self.assertEqual(os.path.realpath(objcrt), os.path.realpath(os.path.join(os.path.dirname(self.target_clang), "..", "lib", "swift",
                                                                                "nashi", arch, "objcrt.o")))
        # It is the registration object of the runtime of this tree: the names it defines and needs are the same.
        built = os.path.join(self.toolchain.runtime["release"], "lib", "objcrt.o")
        names = [[line.split()[-2:] for line in self.llvm("llvm-nm", "-g", path).splitlines()] for path in (objcrt, built)]
        self.assertEqual(names[0], names[1])
        self.assertTrue(names[0])

    def linked_sections(self, image):
        return {name: int(size, 16) for name, kind, size in SECTION.findall(self.llvm("llvm-readelf", "-S", "-W", image))
                if name.startswith("objc_")}


if __name__ == "__main__":
    unittest.main()
