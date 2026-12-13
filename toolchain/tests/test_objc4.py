#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the Objective-C runtime: the port of objc4 to ELF and glibc in ThirdParty/objc4
(its elf/README.md says what the port is). `make check` runs them through test_build.py.

The runtime is built here with ThirdParty/objc4/elf/build, twice: as it ships, and with
`--debug`, where the runtime's own assertions and its checks of lock order are compiled in.
The programs of toolchain/tests/objc4/ are compiled as Objective-C for the Nashi target of this
machine, linked against each build and run. A program counts the checks it makes and prints the
count in its last line; the number expected is written here, so a program that stops early, or
a check that is not reached, fails like a check that is wrong. What a program must abort on is
run as a mode of its own, and the signal and the runtime's message are compared.

The compiler is the pinned clang: the one in the build tree of toolchain/build
($NASHI_TOOLCHAIN_DIR/build/nashi/llvm-linux-<arch>/bin/clang), accepted only if it reports the
commit that toolchain/PINS.json pins llvm-project to. No patch of the series touches
llvm-project, so that clang is the pinned one whatever job last ran. Without it every test here
fails and says to run toolchain/build.

Blocks are tried with the Blocks runtime the toolchain ships: libBlocksRuntime.so beside the
standard library of the compiler that toolchain/build kept, the one test_target.py tries, found
and judged usable as there. Without it the tests of blocks fail and say why; the others do not
need it.

The port has a messenger for aarch64 and one for x86_64, and the build takes the machine's. On
another machine the build is refused with status 2, which the one test that does not need the
runtime checks; the others fail and say so. Each architecture's messenger is also assembled for
its own triple on a machine of either (test_messengers.py).
"""
import os
import platform
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SOURCES = os.path.join(HERE, "objc4")
PORT = os.path.join(ROOT, "ThirdParty", "objc4", "elf")
BUILD = os.path.join(PORT, "build")
PINS = os.path.join(ROOT, "toolchain", "PINS.json")
SECONDS = 300
VARIANTS = ("release", "debug")
SUPPORTED = ("aarch64", "x86_64")
OBJC_RUNTIME = "ios-26.2"
# What the library needs of the dynamic loader itself, by architecture.
LOADER_NEEDED = {"aarch64": [], "x86_64": ["ld-linux-x86-64.so.2"]}
# What the library exports on one architecture alone: compiled Objective-C calls the struct-return
# and floating-point-return forms on x86_64, and Swift reads the packed isa's mask on aarch64.
ARCHITECTURE_EXPORTS = {
    "aarch64": ["objc_absolute_packed_isa_class_mask"],
    "x86_64": ("objc_msgSend_stret objc_msgSend_fpret objc_msgSend_fp2ret objc_msgSendSuper_stret objc_msgSendSuper2_stret "
               "objc_msgLookup_stret objc_msgLookup_fpret objc_msgLookup_fp2ret objc_msgLookupSuper2_stret "
               "method_invoke_stret _objc_msgForward_stret").split(),
}

sys.path.insert(0, HERE)
import test_target  # noqa: E402


def pinned_clang():
    """(the clang of the build tree, None), or (None, why it cannot be used)."""
    import json
    tool = test_target.load_tool()
    with open(PINS) as f:
        (commit,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "llvm-project"]
    clang = os.path.join(tool.toolchain_dir(), "build", tool.SUBDIR, "llvm-linux-%s" % platform.machine(), "bin", "clang")
    advice = "; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)"
    if not os.path.isfile(clang):
        return None, "there is no pinned clang at %s%s" % (clang, advice)
    try:
        run = subprocess.run((clang, "--version"), stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
    except (OSError, subprocess.TimeoutExpired) as error:
        return None, "%s --version cannot be run (%s)%s" % (clang, error, advice)
    if run.returncode != 0 or commit not in run.stdout:
        return None, ("%s is not built from llvm-project at the pinned commit %s (it says: %s)%s"
                      % (clang, commit, run.stdout.strip().splitlines()[:1], advice))
    return clang, None


class Toolchain:
    """The pinned clang and the two builds of the runtime, made once for all the tests."""

    instance = None
    problem = None

    def __init__(self):
        self.clang, problem = pinned_clang()
        if problem is not None:
            raise AssertionError(problem)
        if platform.machine() not in SUPPORTED:
            raise AssertionError("the port of objc4 has no messenger for %s (ThirdParty/objc4/elf/README.md)" % platform.machine())
        self.triple = "%s-nashi-linux-gnu" % platform.machine()
        self.work = tempfile.mkdtemp(prefix="nashi-objc4-test-")
        self.runtime = {}
        for variant in VARIANTS:
            out = os.path.join(self.work, "runtime-" + variant)
            run = subprocess.run([sys.executable, "-B", BUILD, "--clang", self.clang, "--out", out]
                                 + (["--debug"] if variant == "debug" else []),
                                 stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
            if run.returncode != 0:
                raise AssertionError("ThirdParty/objc4/elf/build failed for the %s build with status %d:\n%s%s"
                                     % (variant, run.returncode, run.stdout, run.stderr))
            self.runtime[variant] = out

    @classmethod
    def get(cls):
        if cls.instance is None and cls.problem is None:
            try:
                cls.instance = cls()
            except AssertionError as error:
                cls.problem = str(error)
        if cls.problem is not None:
            raise AssertionError(cls.problem)
        return cls.instance

    @classmethod
    def discard(cls):
        if cls.instance is not None:
            shutil.rmtree(cls.instance.work, ignore_errors=True)
        cls.instance = cls.problem = None

    def tool(self, name):
        return os.path.join(os.path.dirname(self.clang), name)

    def checked(self, command, cwd=None):
        run = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=cwd)
        if run.returncode != 0:
            raise AssertionError("%s failed with status %d:\n%s%s" % (" ".join(command), run.returncode, run.stdout, run.stderr))
        return run.stdout

    def compile(self, variant, directory, source, flags=()):
        """Compile one source of toolchain/tests/objc4 for the runtime `variant`; the object file."""
        target = os.path.join(directory, os.path.basename(source) + ".o")
        command = [self.clang, "-target", self.triple, "-g", "-O1", "-Wall", "-Wno-unknown-warning-option", "-fPIC",
                   "-I", os.path.join(self.runtime[variant], "include"), "-I", SOURCES]
        if source.endswith(".m"):
            command += ["-fobjc-runtime=" + OBJC_RUNTIME, "-fobjc-exceptions"]
        self.checked(command + list(flags) + ["-c", os.path.join(SOURCES, source), "-o", target])
        return target

    def link(self, variant, target, objects, shared=False, flags=(), objcrt=1):
        """Link objects against the runtime `variant` with `objcrt` copies of objcrt.o."""
        lib = os.path.join(self.runtime[variant], "lib")
        registration = []
        for copy in range(objcrt):
            registration.append(os.path.join(os.path.dirname(target), "objcrt-%d-%s.o" % (copy, os.path.basename(target))))
            shutil.copyfile(os.path.join(lib, "objcrt.o"), registration[-1])
        self.checked([self.clang, "-target", self.triple, "-fuse-ld=lld"] + (["-shared"] if shared else [])
                     + list(objects) + registration + ["-L", lib, "-lobjc", "-lpthread", "-ldl",
                                                       "-Wl,-rpath," + lib, "-Wl,-rpath,$ORIGIN", "-o", target] + list(flags))
        return target

    def program(self, variant, name, sources, flags=(), link_flags=(), objcrt=1):
        """Build the program `name` from sources of toolchain/tests/objc4; its path."""
        directory = os.path.join(self.work, "%s-%s" % (name, variant))
        os.makedirs(directory, exist_ok=True)
        objects = [self.compile(variant, directory, source, flags) for source in sources]
        return self.link(variant, os.path.join(directory, name), objects, flags=link_flags, objcrt=objcrt)


def tearDownModule():
    Toolchain.discard()


def execute(command, env=None):
    """(exit status or negative signal, stdout, stderr) of a test program."""
    environment = {key: value for key, value in os.environ.items() if not key.startswith("OBJC_")}
    environment.update(env or {})
    run = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, env=environment)
    return run.returncode, run.stdout, run.stderr


class Case(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        cls.toolchain = Toolchain.get()

    def passes(self, name, checks, sources=None, flags=(), before=""):
        """The program runs in both builds of the runtime and reports exactly `checks` checks, after the lines `before`."""
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.toolchain.program(variant, name, sources or [name + ".m"], flags)
                status, out, err = execute([program])
                self.assertEqual((status, out), (0, "%sdone %s: %d checks\n" % (before, name, checks)), err)
                self.assertEqual(err, "")

    def aborts(self, program, arguments, out, message, env=None):
        """The program prints `out`, then the runtime's `message` (a regular expression), and ends by SIGABRT."""
        status, stdout, stderr = execute([program] + list(arguments), env)
        self.assertEqual((status, stdout), (-signal.SIGABRT, out), stderr)
        self.assertRegex(stderr, message)


class Library(Case):
    """What ThirdParty/objc4/elf/build makes."""

    def dynamic(self, variant):
        library = os.path.join(self.toolchain.runtime[variant], "lib", "libobjc.so.A")
        readelf = self.toolchain.tool("llvm-readelf")
        entries = self.toolchain.checked([readelf, "-d", "-W", library])
        symbols = {}
        for line in self.toolchain.checked([readelf, "--dyn-syms", "-W", library]).splitlines():
            fields = line.split()
            if len(fields) == 8 and fields[0].rstrip(":").isdigit():
                symbols[fields[7].split("@")[0]] = (fields[4], fields[6])  # binding, section index
        return entries, symbols

    def test_the_build_makes_a_shared_library_of_its_own_with_its_registration_object_and_headers(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                out = self.toolchain.runtime[variant]
                for name in ("lib/libobjc.so.A", "lib/objcrt.o", "include/objc/runtime.h", "include/objc/message.h",
                             "include/objc/NSObject.h", "include/objc/objc-internal.h", "include/TargetConditionals.h"):
                    self.assertTrue(os.path.isfile(os.path.join(out, name)), name)
                self.assertEqual(os.readlink(os.path.join(out, "lib", "libobjc.so")), "libobjc.so.A")
                entries, symbols = self.dynamic(variant)
                self.assertRegex(entries, r"\(SONAME\)\s+Library soname: \[libobjc\.so\.A\]")
                needed = sorted(re.findall(r"\(NEEDED\)\s+Shared library: \[([^\]]+)\]", entries))
                # glibc, and the C++ and unwinding runtimes of the toolchain; no Blocks runtime, no Swift.
                # On x86_64 the thread-local variables of a shared library are reached through
                # __tls_get_addr of the dynamic loader; aarch64 reaches them through TLS descriptors.
                self.assertEqual(needed, sorted(["libc.so.6", "libgcc_s.so.1", "libm.so.6", "libstdc++.so.6"]
                                                + LOADER_NEEDED[platform.machine()]))
                self.assertRegex(entries, r"\(FLAGS_1\).*NODELETE")

    def test_the_library_exports_what_compiled_objective_c_refers_to_and_nothing_of_cxx_or_libc(self):
        wanted = ("objc_msgSend objc_msgSendSuper objc_msgSendSuper2 objc_msgLookup objc_msgLookupSuper2 _objc_msgForward method_invoke "
                  "objc_retain objc_release objc_autorelease objc_storeStrong objc_retainBlock objc_alloc objc_alloc_init objc_allocWithZone "
                  "objc_opt_class objc_opt_new objc_opt_self objc_opt_isKindOfClass objc_opt_respondsToSelector "
                  "objc_autoreleasePoolPush objc_autoreleasePoolPop objc_autoreleaseReturnValue objc_retainAutoreleaseReturnValue "
                  "objc_retainAutoreleasedReturnValue objc_unsafeClaimAutoreleasedReturnValue objc_retainAutorelease "
                  "objc_initWeak objc_storeWeak objc_loadWeak objc_loadWeakRetained objc_destroyWeak objc_copyWeak objc_moveWeak "
                  "objc_sync_enter objc_sync_exit objc_getProperty objc_setProperty objc_setProperty_atomic objc_setProperty_nonatomic "
                  "objc_setProperty_atomic_copy objc_setProperty_nonatomic_copy objc_copyStruct objc_enumerationMutation "
                  "objc_exception_throw objc_exception_rethrow objc_begin_catch objc_end_catch objc_terminate __objc_personality_v0 "
                  "objc_ehtype_vtable OBJC_EHTYPE_id _objc_empty_cache OBJC_CLASS_$_NSObject OBJC_METACLASS_$_NSObject "
                  "OBJC_CLASS_$_Protocol objc_getClass objc_setAssociatedObject objc_getAssociatedObject class_addMethod "
                  "objc_allocateClassPair objc_registerClassPair objc_debug_isa_class_mask "
                  "objc_debug_taggedpointer_classes objc_debug_taggedpointer_ext_classes _objc_elf_register_image").split() + ARCHITECTURE_EXPORTS[platform.machine()]
        # The packed isa of aarch64 has its mask as an absolute symbol; the isa of the x86_64
        # simulator is the class pointer itself, and upstream defines no such symbol for it.
        absent = [name for machine, names in ARCHITECTURE_EXPORTS.items() if machine != platform.machine()
                  for name in names if name not in ARCHITECTURE_EXPORTS[platform.machine()]]
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                entries, symbols = self.dynamic(variant)
                defined = {name for name, (binding, section) in symbols.items() if section != "UND"}
                self.assertEqual([name for name in wanted if name not in defined], [])
                self.assertEqual([name for name in absent if name in defined], [])
                # The runtime's C++ and its cover for libc's __cxa_atexit stay inside it: exported, they
                # would replace operator new or the exit handlers of every other library of the process.
                self.assertEqual(sorted(name for name in defined if name.startswith(("_Z", "__cxa_"))), [])
                undefined = {name: binding for name, (binding, section) in symbols.items() if section == "UND"}
                # It loads without a Blocks runtime: what it names of one is weak.
                blocks = {name: binding for name, binding in undefined.items() if "Block" in name}
                self.assertEqual(set(blocks.values()), {"WEAK"}, blocks)
                self.assertIn("_Block_copy", blocks)
                self.assertEqual(sorted(name for name in undefined if name.startswith(("swift_", "dispatch_", "_dyld", "mach_"))), [])

    def test_the_build_refuses_a_compiler_that_is_not_there_and_reports_one_that_fails(self):
        with tempfile.TemporaryDirectory(prefix="nashi-objc4-build-test-") as work:
            out = os.path.join(work, "out")
            run = subprocess.run([sys.executable, "-B", BUILD, "--clang", os.path.join(work, "no-clang"), "--out", out],
                                 stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
            self.assertEqual((run.returncode, run.stdout), (2, ""))
            self.assertIn("is not an executable file", run.stderr)
            self.assertFalse(os.path.exists(os.path.join(out, "lib", "libobjc.so.A")))
            for name in ("clang", "clang++"):
                with open(os.path.join(work, name), "w") as f:
                    f.write("#!/bin/sh\necho 'standin: error: refused' >&2\nexit 3\n")
                os.chmod(os.path.join(work, name), 0o755)
            run = subprocess.run([sys.executable, "-B", BUILD, "--clang", os.path.join(work, "clang"), "--out", out],
                                 stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
            self.assertEqual((run.returncode, run.stdout), (1, ""))
            self.assertIn("standin: error: refused", run.stderr)
            self.assertIn("exit status 3", run.stderr)
            self.assertFalse(os.path.exists(os.path.join(out, "lib", "libobjc.so.A")))
            run = subprocess.run([sys.executable, "-B", BUILD, "--out", out],
                                 stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
            self.assertEqual(run.returncode, 2)


class Runtime(Case):
    """The programs of toolchain/tests/objc4: one behavior of the runtime each."""

    def test_classes_compiled_into_an_image_are_registered_loaded_and_initialized(self):
        self.passes("classes", 86)

    def test_the_options_of_the_environment_are_read(self):
        program = self.toolchain.program("release", "classes", ["classes.m"])
        status, out, err = execute([program], {"OBJC_PRINT_LOAD_METHODS": "YES"})
        self.assertEqual((status, out), (0, "done classes: 86 checks\n"), err)
        loads = re.findall(r"^objc\[[0-9]+\]: LOAD: (\+\[.* load\])$", err, re.M)
        self.assertEqual(loads, ["+[Animal load]", "+[Dog load]", "+[Animal(Loaded) load]"])
        status, out, err = execute([program], {"OBJC_HELP": "YES"})
        self.assertEqual(status, 0, err)
        self.assertRegex(err, r"(?m)^objc\[[0-9]+\]: OBJC_PRINT_LOAD_METHODS: log calls to class and category \+load methods$")

    def test_a_message_reaches_its_method_with_every_argument_and_returns_every_kind_of_result(self):
        self.passes("msgsend", 1266)

    def test_an_unanswered_message_is_resolved_or_forwarded_with_its_arguments(self):
        self.passes("forwarding", 34)

    def test_the_struct_and_floating_point_return_forms_send_look_up_and_forward(self):
        if platform.machine() == "x86_64":
            # objc_msgSend_stret, _fpret, _fp2ret, the super, lookup and method_invoke forms, and
            # forwarding through each, from the lookup and from the cache.
            self.passes("returns_x86_64", 58, ["returns_x86_64.m", "lookup-x86_64.S"])
        else:
            # aarch64 returns every structure and floating-point value in registers or through x8
            # with objc_msgSend itself (msgsend.m): the library has none of these forms.
            for variant in VARIANTS:
                with self.subTest(variant=variant):
                    _, symbols = Library.dynamic(self, variant)
                    self.assertEqual(sorted(name for name in ARCHITECTURE_EXPORTS["x86_64"] if name in symbols), [])

    def test_an_unanswered_message_without_a_forward_handler_aborts_naming_it(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.toolchain.program(variant, "forwarding", ["forwarding.m"])
                self.aborts(program, ["unrecognized"], "sending\n",
                            r"^objc\[[0-9]+\]: -\[Lazy neverImplemented:\]: unrecognized selector sent to instance 0x[0-9a-f]+ "
                            r"\(no message forward handler is installed\)\n$")
                self.aborts(program, ["unrecognized-class"], "sending\n",
                            r"^objc\[[0-9]+\]: \+\[LazyChild noClassMethod\]: unrecognized selector sent to instance 0x[0-9a-f]+ ")

    def test_categories_add_to_and_replace_in_a_class(self):
        self.passes("categories", 38)

    def test_protocols_are_registered_and_conformance_is_found(self):
        self.passes("protocols", 50)

    def test_weak_references_are_cleared_when_the_object_is_deallocated(self):
        self.passes("weak", 20, flags=["-fobjc-arc"])

    def test_the_weak_reference_functions_keep_the_table_right(self):
        self.passes("weakapi", 24)

    def test_autorelease_pools_release_what_they_hold_when_popped(self):
        self.passes("autorelease", 26)

    def test_associated_objects_follow_their_policy_and_their_owner(self):
        self.passes("associated", 36)

    def test_reference_counts_overflow_into_the_side_table_and_hold_under_threads(self):
        self.passes("refcount", 21)

    def test_locks_and_thread_local_state_hold_under_threads(self):
        self.passes("threads", 19)

    def test_the_runtime_survives_fork_in_parent_and_child(self):
        self.passes("fork", 5)

    def test_exceptions_reach_the_handler_for_their_class_through_the_runtime_s_frames(self):
        self.passes("exceptions", 16)

    def test_an_uncaught_exception_reaches_its_handler_and_aborts(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.toolchain.program(variant, "exceptions", ["exceptions.m"])
                status, out, err = execute([program, "uncaught"])
                self.assertEqual((status, out), (-signal.SIGABRT, "throwing\nuncaught handler: SmallProblem 99\n"), err)

    def test_a_c_program_uses_the_runtime_without_registering_an_image(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.toolchain.program(variant, "capi", ["capi.c"], objcrt=0)
                self.assertEqual(execute([program]), (0, "done capi: 12 checks\n", ""))


class Images(Case):
    """Image registration: several images, an image loaded later, and registrations that are refused."""

    def images(self, variant, grown):
        """The program of images.m with its three libraries, the first built with LIB_GROWN if `grown`; (program, plugin)."""
        toolchain = self.toolchain
        directory = os.path.join(toolchain.work, "images-%s-%s" % (variant, "grown" if grown else "same"))
        os.makedirs(directory, exist_ok=True)
        lib_flags = ["-DLIB_GROWN"] if grown else []
        library = toolchain.link(variant, os.path.join(directory, "libimagelib.so"),
                                 [toolchain.compile(variant, directory, "imagelib.m", lib_flags)], shared=True)
        plain = toolchain.link(variant, os.path.join(directory, "libimageplain.so"),
                               [toolchain.compile(variant, directory, "imageplain.c")], shared=True)
        # The plugin is compiled against the library as it is, like a plugin built after the library grew.
        plugin = toolchain.link(variant, os.path.join(directory, "libimageplugin.so"),
                                [toolchain.compile(variant, directory, "imageplugin.m", lib_flags)], shared=True, flags=[library])
        # The program is compiled against the library as it was.
        objects = [toolchain.compile(variant, directory, source) for source in ("images.m", "images_more.m")]
        program = toolchain.link(variant, os.path.join(directory, "images"), objects,
                                 flags=[library, plain, "-Wl,--export-dynamic", "-Wl,--no-as-needed"])
        return program, plugin

    def test_images_register_in_dependency_order_and_work_across_each_other(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program, plugin = self.images(variant, grown=False)
                self.assertEqual(execute([program, plugin]),
                                 (0, "layout: LibBase 16, own at 12, own2 at 16, Derived 24\ndone images: 72 checks\n", ""))

    def test_the_ivars_of_a_subclass_move_when_the_superclass_in_another_image_has_grown(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program, plugin = self.images(variant, grown=True)
                self.assertEqual(execute([program, plugin]),
                                 (0, "layout: LibBase 64, own at 68, own2 at 72, Derived 80\ndone images: 72 checks\n", ""))

    def imageinfo(self, variant, kind):
        """The program of imageinfo.m, with the entry `kind` of imageinfo_extra.c after its own if `kind` is given."""
        toolchain = self.toolchain
        directory = os.path.join(toolchain.work, "imageinfo-%s-%s" % (variant, kind))
        os.makedirs(directory, exist_ok=True)
        objects = [toolchain.compile(variant, directory, "imageinfo.m")]
        if kind is not None:
            objects.append(toolchain.compile(variant, directory, "imageinfo_extra.c", ["-DIMAGEINFO_" + kind]))
        return toolchain.link(variant, os.path.join(directory, "imageinfo"), objects)

    def test_the_image_info_of_an_image_is_what_holds_for_all_of_its_object_files(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                found = "instance property of the category: found\nclass property of the category: %s\nmethods: 3 4\n"
                self.assertEqual(execute([self.imageinfo(variant, None)]), (0, found % "found", ""))
                self.assertEqual(execute([self.imageinfo(variant, "OLD")]), (0, found % "absent", ""))
                self.aborts(self.imageinfo(variant, "VERSION"), [], "",
                            r"^objc\[[0-9]+\]: \S*imageinfo: objc_imageinfo entry 1 has version 7; the runtime knows version 0\n$")
                self.aborts(self.imageinfo(variant, "HALF"), [], "",
                            r"^objc\[[0-9]+\]: \S*imageinfo: the objc_imageinfo section has 12 bytes, which is not a whole "
                            r"number of entries\n$")

    def test_an_image_that_would_register_twice_is_refused(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                once = self.toolchain.program(variant, "registered_once", ["registered_twice.m"])
                self.assertEqual(execute([once]), (0, "main reached\n", ""))
                twice = self.toolchain.program(variant, "registered_twice", ["registered_twice.m"], objcrt=2)
                self.aborts(twice, [], "", r"^objc\[[0-9]+\]: \S*registered_twice registered twice "
                                           r"\(is objcrt\.o linked into it more than once\?\)\n$")

    def test_a_registration_of_another_format_version_is_refused(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.toolchain.program(variant, "bad_registration", ["bad_registration.c"], objcrt=0)
                self.aborts(program, [], "registering\n",
                            r"^objc\[[0-9]+\]: an image registered with version 99 and 3 sections of the registration format; "
                            r"this runtime reads version 1 with 15 sections ")


def blocks_runtime():
    """(libBlocksRuntime.so of the kept toolchain, None), or (None, why there is none)."""
    import json
    tool = test_target.load_tool()
    with open(PINS) as f:
        (pin,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "swift"]
    swiftc, problem = test_target.compiler_to_try(tool, os.path.join(tool.toolchain_dir(), "build"), pin, test_target.PATCHES)
    if problem is not None:
        return None, problem
    library = os.path.join(os.path.dirname(os.path.dirname(swiftc)), "lib", "swift", "linux", "libBlocksRuntime.so")
    if not os.path.isfile(library):
        return None, "the toolchain of %s ships no Blocks runtime at %s" % (swiftc, library)
    return library, None


class Blocks(Case):
    """Blocks with the Blocks runtime of the toolchain in the process (ThirdParty/objc4/elf/README.md)."""

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.library, problem = blocks_runtime()
        if problem is not None:
            raise AssertionError(problem)
        cls.linked = [cls.library, "-Wl,-rpath," + os.path.dirname(cls.library)]

    def program(self, variant, name, sources, flags=(), link_flags=None, objcrt=1):
        """A program compiled with blocks and linked against the Blocks runtime, or against `link_flags` in its place."""
        return self.toolchain.program(variant, name, sources, ["-fblocks"] + list(flags),
                                      self.linked if link_flags is None else link_flags, objcrt)

    def library_of(self, variant, name, source, flags=(), link_flags=(), objcrt=1):
        """A shared library of one source; its path. It registers with the runtime unless `objcrt` is 0."""
        directory = os.path.join(self.toolchain.work, "blocks-libraries-%s" % variant)
        os.makedirs(directory, exist_ok=True)
        return self.toolchain.link(variant, os.path.join(directory, "lib%s.so" % name),
                                   [self.toolchain.compile(variant, directory, source, ["-fblocks"] + list(flags))],
                                   shared=True, flags=link_flags, objcrt=objcrt)

    def class_names(self, variant):
        """The names of the classes of blocks on the stack, on the heap and global ones, as the runtime reports them."""
        status, out, err = execute([self.program(variant, "blocks_names", ["blocks_names.m"])])
        self.assertEqual((status, err), (0, ""), out)
        names = out.split()
        self.assertEqual(out, " ".join(names) + "\n")
        self.assertEqual(len(names), 3)
        self.assertEqual(len(set(names)), 3, names)
        for name in names:
            self.assertRegex(name, r"^[A-Za-z_][A-Za-z0-9_]*$")
        return names

    def runs(self, program, name, checks):
        status, out, err = execute([program])
        self.assertEqual((status, out), (0, "done %s: %d checks\n" % (name, checks)), err)
        self.assertEqual(err, "")

    def test_the_blocks_runtime_is_the_one_library_of_the_toolchain_and_needs_only_libc(self):
        entries = self.toolchain.checked([self.toolchain.tool("llvm-readelf"), "-d", "-W", self.library])
        self.assertRegex(entries, r"\(SONAME\)\s+Library soname: \[libBlocksRuntime\.so\]")
        self.assertEqual(re.findall(r"\(NEEDED\)\s+Shared library: \[([^\]]+)\]", entries), ["libc.so.6"])
        # The dispatch library beside it brings the same one, so a process with both has one.
        dispatch = os.path.join(os.path.dirname(self.library), "libdispatch.so")
        needed = re.findall(r"\(NEEDED\)\s+Shared library: \[([^\]]+)\]",
                            self.toolchain.checked([self.toolchain.tool("llvm-readelf"), "-d", "-W", dispatch]))
        self.assertIn("libBlocksRuntime.so", needed)

    def test_the_runtime_exports_the_class_of_blocks_and_still_needs_no_blocks_runtime(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                library = os.path.join(self.toolchain.runtime[variant], "lib", "libobjc.so.A")
                readelf = self.toolchain.tool("llvm-readelf")
                symbols = self.toolchain.checked([readelf, "--dyn-syms", "-W", library])
                self.assertRegex(symbols, r"(?m)^\s*[0-9]+: [0-9a-f]+\s+[0-9]+ OBJECT\s+GLOBAL\s+DEFAULT\s+[0-9]+ OBJC_CLASS_\$_NSBlock$")
                self.assertNotIn("BlocksRuntime", self.toolchain.checked([readelf, "-d", "-W", library]))

    def test_blocks_are_copied_released_and_counted_as_objects_and_keep_what_they_capture(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                self.runs(self.program(variant, "blocks", ["blocks.m"]), "blocks", 110)

    def test_blocks_are_objects_in_a_program_that_holds_the_areas_itself(self):
        # Without position-independent code the linker copies the areas into the program, and
        # every library, the Blocks runtime included, uses the copies.
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.program(variant, "blocks_fixed", ["blocks.m"], ["-fno-pic"], self.linked + ["-no-pie"])
                relocations = self.toolchain.checked([self.toolchain.tool("llvm-readelf"), "-r", "-W", program])
                copy = {"aarch64": "R_AARCH64_COPY", "x86_64": "R_X86_64_COPY"}[platform.machine()]
                self.assertRegex(relocations, copy + r"\s+[0-9a-f]+\s+_NSConcreteStackBlock\b")
                self.runs(program, "blocks", 110)

    def test_under_arc_a_method_keeps_a_block_it_was_passed_and_the_block_what_it_captured(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                self.runs(self.program(variant, "blocks_arc", ["blocks_arc.m"], ["-fobjc-arc"]), "blocks_arc", 36)

    def test_without_a_blocks_runtime_a_block_is_called_and_copying_one_aborts_naming_what_is_missing(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                program = self.program(variant, "blocks_none", ["blocks_none.m"],
                                       ["-Xclang", "-fblocks-runtime-optional"], link_flags=[])
                needed = self.toolchain.checked([self.toolchain.tool("llvm-readelf"), "-d", "-W", program])
                self.assertNotIn("BlocksRuntime", needed)
                self.aborts(program, [], "called: 2\nretaining\n",
                            r"^objc\[[0-9]+\]: objc_retainBlock: the process has no Blocks runtime \(_Block_copy\)\n$")

    def test_a_blocks_runtime_that_arrives_with_a_library_that_does_not_register_is_met_at_the_first_use_of_a_block(self):
        for variant in VARIANTS:
            program = self.program(variant, "blocks_late", ["blocks_late.m"], link_flags=[])
            readelf = self.toolchain.tool("llvm-readelf")
            self.assertNotIn("BlocksRuntime", self.toolchain.checked([readelf, "-d", "-W", program]))
            library = self.library_of(variant, "blockslate", "blocks_late_lib.c", link_flags=self.linked, objcrt=0)
            self.assertNotIn("objc_elf", self.toolchain.checked([readelf, "--syms", "-W", library]))
            for scope in ("global", "local"):
                for first in ("retainBlock", "copy", "retain", "release", "global"):
                    with self.subTest(variant=variant, scope=scope, first=first):
                        status, out, err = execute([program, library, scope, first])
                        self.assertEqual((status, out, err), (0, "done blocks_late: 20 checks\n", ""))

    def host(self, variant):
        program = self.program(variant, "blocks_host", ["blocks_host.c"], link_flags=[], objcrt=0)
        self.assertNotIn("BlocksRuntime", self.toolchain.checked([self.toolchain.tool("llvm-readelf"), "-d", "-W", program]))
        return program

    def plugin(self, variant):
        return self.library_of(variant, "blocksplugin", "blocks_plugin.m", link_flags=self.linked)

    def test_a_blocks_runtime_that_arrives_with_a_library_loaded_for_itself_makes_its_blocks_objects(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                status, out, err = execute([self.host(variant), self.plugin(variant)])
                self.assertEqual((status, out, err), (0, "loaded 1\ndone blocks_plugin: 9 checks\n", ""))

    def test_a_second_blocks_runtime_in_the_process_is_refused(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                fake = self.library_of(variant, "blocksfake", "blocks_fake.c", ["-DFAKE_COMPLETE"])
                self.aborts(self.host(variant), [self.plugin(variant), fake], "loaded 1\ndone blocks_plugin: 9 checks\n",
                            r"^objc\[[0-9]+\]: a second Blocks runtime in the process: \S*/libblocksfake\.so, after "
                            r"\S*/libBlocksRuntime\.so, whose blocks the runtime has made objects\n$")
                # The other way around: the stand-in is taken, and the real one refused.
                status, out, err = execute([self.host(variant), fake])
                self.assertEqual((status, out, err), (0, "loaded 1 (nothing to run)\n", ""))
                self.aborts(self.host(variant), [fake, self.plugin(variant)], "loaded 1 (nothing to run)\n",
                            r"^objc\[[0-9]+\]: a second Blocks runtime in the process: \S*/libBlocksRuntime\.so, after "
                            r"\S*/libblocksfake\.so, ")

    def test_a_blocks_runtime_that_lacks_what_the_runtime_needs_is_refused_naming_it(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                partial = self.library_of(variant, "blockspartial", "blocks_fake.c", ["-DFAKE_PARTIAL"])
                self.aborts(self.host(variant), [partial], "",
                            r"^objc\[[0-9]+\]: the Blocks runtime of the process \(\S*/libblockspartial\.so\) has no "
                            r"_NSConcreteMallocBlock; ")

    def test_an_area_of_the_blocks_runtime_that_is_not_empty_is_refused(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                used = self.library_of(variant, "blocksinuse", "blocks_fake.c", ["-DFAKE_IN_USE"])
                self.aborts(self.host(variant), [used], "",
                            r"^objc\[[0-9]+\]: _NSConcreteStackBlock of the Blocks runtime \(\S*/libblocksinuse\.so\) is in use "
                            r"already; ")

    def test_a_class_with_the_name_of_a_class_of_blocks_is_refused_when_the_blocks_runtime_arrives(self):
        for variant in VARIANTS:
            with self.subTest(variant=variant):
                host = self.host(variant)
                plugin = self.plugin(variant)
                # The heap class name differs from the symbol that supplies its storage.
                for taken in self.class_names(variant):
                    with self.subTest(name=taken):
                        named = self.library_of(variant, "blocksnamed", "blocks_named.m", ["-DBLOCK_CLASS_NAME=" + taken])
                        self.aborts(host, [named, plugin], "loaded 1 (nothing to run)\n",
                                    r"^objc\[[0-9]+\]: the class %s for blocks cannot be made: a class of that "
                                    r"name is registered already\n$" % re.escape(taken))


class Unsupported(unittest.TestCase):
    def test_the_build_refuses_a_machine_it_has_no_messenger_for(self):
        wrapper = ("import platform, runpy, sys\nplatform.machine = lambda: %r\nsys.argv = [%r, '--clang', '/bin/true', '--out', sys.argv[1]]\n"
                   "runpy.run_path(%r, run_name='__main__')\n" % ("riscv64", BUILD, BUILD))
        with tempfile.TemporaryDirectory(prefix="nashi-objc4-build-test-") as work:
            run = subprocess.run([sys.executable, "-B", "-c", wrapper, os.path.join(work, "out")],
                                 stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
            self.assertEqual((run.returncode, run.stdout), (2, ""))
            self.assertRegex(run.stderr, r"^build: the port has no messenger for \S+ \(it has one for: aarch64, x86_64\)\n$")
            self.assertFalse(os.path.exists(os.path.join(work, "out")))


if __name__ == "__main__":
    unittest.main()
