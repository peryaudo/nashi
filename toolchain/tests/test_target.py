#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the target the patch series defines, run by `make check` through test_build.py.

They run the compiler that toolchain/build kept of the last job that ended with status 0 in
$NASHI_TOOLCHAIN_DIR/build, as a frontend, and link and run nothing: for <arch>-nashi-linux-gnu, aarch64 and x86_64, `#if os(iOS)` is true and
os(Linux) false, Objective-C interop is on by default, the platform is `nashi`, the object file
is ELF, and the `os(iOS)` part of acceptance test 4 (toolchain/acceptance/4-ios-conditions/
OSCondition.swift) passes the type checker, which stops at its `#error` for a plain Linux triple.
The target is held to the triple the oracle compiles probes for, <arch>-apple-ios<version>-simulator
with the version of oracle/ORACLE_ENV.json (oracle/OracleHost/run.py): its conditions are those of
that triple, and so are its availability diagnostics, at that version when the triple names none
and at the version the triple names (<arch>-nashi-linux<version>-gnu). The diagnostics of iOS are
written into target/Availability.swift and checked by the frontend's own -verify, for the iOS
triple and for the Nashi triple alike.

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
AVAILABILITY = os.path.join(HERE, "target", "Availability.swift")
ORACLE_ENV = os.path.join(ROOT, "oracle", "ORACLE_ENV.json")
IOS_ARCH = {"aarch64": "arm64", "x86_64": "x86_64"}
DIAGNOSTIC = re.compile(r"^\S*?([^/\s]+\.swift:[0-9]+:[0-9]+: (?:error|warning|note): .*)$", re.M)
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


def conditions_of(triple_os, arch, objc, simulator=False):
    """What Conditions.swift must report for a 64-bit little-endian target."""
    return {"os(iOS)": triple_os == "iOS", "os(anyAppleOS)": triple_os == "iOS", "os(Linux)": triple_os == "Linux",
            "os(Android)": triple_os == "Android", "os(macOS)": False, "_runtime(_ObjC)": objc, "_runtime(_Native)": not objc,
            "arch(arm64)": arch == "arm64", "arch(x86_64)": arch == "x86_64", "targetEnvironment(simulator)": simulator,
            "_endian(little)": True, "_pointerBitWidth(_64)": True}


def nashi_triple(arch, version=""):
    return "%s-nashi-linux%s-gnu" % (arch, version)


def ios_triple(arch, version):
    """The triple the oracle compiles for on a machine of `arch`, at the iOS `version`."""
    return "%s-apple-ios%s-simulator" % (IOS_ARCH[arch], version)


def oracle_ios_version():
    """The version of the pinned iOS runtime, as major.minor."""
    with open(ORACLE_ENV) as f:
        version = json.load(f)["runtime"]["version"]
    if re.fullmatch(r"[1-9][0-9]*\.[0-9]+", version) is None:
        raise AssertionError("%s: the runtime version %r is not <major>.<minor>" % (ORACLE_ENV, version))
    return version


def unusable(tool, built, swiftc, pin, patches):
    """Why the compiler `swiftc` with the record `built` cannot be tried in a tree whose series are
    those of the directory `patches`, swift's on the pinned commit `pin`; None when it can. The
    compiler is built from each series of the tree, or from a longer one that begins with it.
    """
    if not isinstance(built, dict) or built.get("schema") != 1 or built.get("compiler") != swiftc:
        return "the record is not the record of %s" % swiftc
    source = built["sources"]["swift"]
    if source["base"] != pin:
        return "the compiler was built from swift at %s, and the pin is %s" % (source["base"], pin)
    for repository, patches_of in sorted(tool.series(patches).items()):
        source = built["sources"].get(repository)
        if source is None:
            return "the compiler was built without the series of %s that this tree has" % repository
        wanted = []
        for name, path, digest in patches_of:
            with open(path, "rb") as f:
                wanted.append({"name": name, "sha256": hashlib.sha256(tool.renumbered(f.read(), len(source["patches"]))).hexdigest()})
        if len(source["patches"]) < len(wanted) or source["patches"][:len(wanted)] != wanted:
            return ("the compiler was built from the series %s of %s, which does not begin with the series of this tree, %s"
                    % ([p["name"] for p in source["patches"]], repository, [p["name"] for p in wanted]))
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

    def test_the_conditions_of_the_nashi_target_are_those_of_the_ios_simulator_with_objective_c_interop(self):
        for triple, (arch, condition_arch, machine) in NASHI.items():
            with self.subTest(triple=triple):
                self.assertEqual(self.conditions(triple), conditions_of("iOS", condition_arch, objc=True, simulator=True))
        for triple in ("arm64-nashi-linux-gnu", "aarch64-nashi-linux17.0-gnu"):
            with self.subTest(triple=triple):
                self.assertEqual(self.conditions(triple), conditions_of("iOS", "arm64", objc=True, simulator=True))

    def test_the_conditions_equal_those_of_the_triple_the_oracle_compiles_for(self):
        for arch in IOS_ARCH:
            with self.subTest(arch=arch):
                nashi, ios = self.conditions(nashi_triple(arch)), self.conditions(ios_triple(arch, oracle_ios_version()))
                self.assertEqual(nashi, ios)
                self.assertTrue(nashi["os(iOS)"] and nashi["_runtime(_ObjC)"] and nashi["targetEnvironment(simulator)"])
        device = self.conditions("arm64-apple-ios17.0")
        nashi = self.conditions("aarch64-nashi-linux-gnu")
        self.assertEqual({name for name in nashi if nashi[name] != device[name]}, {"targetEnvironment(simulator)"})

    def test_other_linux_triples_keep_their_conditions(self):
        for triple, triple_os, arch in (("aarch64-unknown-linux-gnu", "Linux", "arm64"), ("x86_64-unknown-linux-gnu", "Linux", "x86_64"),
                                        ("aarch64-nashi-linux-musl", "Linux", "arm64"), ("aarch64-nashi-linux-android", "Android", "arm64"),
                                        ("aarch64-nashiX-linux-gnu", "Linux", "arm64"), ("aarch64-Nashi-linux-gnu", "Linux", "arm64"),
                                        ("aarch64-pc-linux-gnu", "Linux", "arm64")):
            with self.subTest(triple=triple):
                self.assertEqual(self.conditions(triple), conditions_of(triple_os, arch, objc=False))

    def test_objective_c_interop_can_still_be_turned_off_and_on_by_flag(self):
        self.assertEqual(self.conditions("aarch64-nashi-linux-gnu", "-disable-objc-interop"),
                         conditions_of("iOS", "arm64", objc=False, simulator=True))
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

    def test_a_version_in_the_triple_changes_neither_the_platform_nor_the_module_triple(self):
        for arch in IOS_ARCH:
            triple = nashi_triple(arch, "17.0")
            with self.subTest(triple=triple):
                status, out, err = self.frontend("-print-target-info", "-target", triple)
                self.assertEqual(status, 0, err)
                info = json.loads(out)
                self.assertEqual({key: info["target"][key] for key in ("triple", "unversionedTriple", "moduleTriple", "platform")},
                                 {"triple": triple, "unversionedTriple": nashi_triple(arch), "moduleTriple": nashi_triple(arch),
                                  "platform": "nashi"})
                self.assertEqual(info["paths"]["runtimeLibraryPaths"], [os.path.join(info["paths"]["runtimeResourcePath"], "nashi")])
        status, out, err = self.frontend("-print-target-info", "-target", "aarch64-unknown-linux17.0-gnu")
        self.assertEqual((status, json.loads(out)["target"]["moduleTriple"]), (0, "aarch64-unknown-linux17.0-gnu"))

    # Availability. What iOS gives is stated in Availability.swift and, for the small sources
    # written here, in the test; the iOS triple is run beside the Nashi triple each time, so a
    # statement that is not what this compiler gives for iOS fails as well.

    def verify(self, triple, *flags):
        """(status, stderr) of the frontend checking Availability.swift's expected diagnostics for `triple`."""
        status, out, err = self.frontend("-typecheck", "-parse-stdlib", "-verify", "-target", triple, *flags, AVAILABILITY)
        return status, err

    def diagnostics(self, triple, source, *flags):
        """(status, the diagnostics as `<file>:<line>:<column>: <kind>: <text>`) of type checking `source` for `triple`."""
        status, out, err = self.frontend("-typecheck", "-parse-stdlib", "-diagnostic-style", "llvm", "-target", triple, *flags, source)
        found = DIAGNOSTIC.findall(err)
        self.assertEqual(len(found), len(re.findall(r"\b(?:error|warning|note): ", err)), "a diagnostic outside the source:\n" + err)
        return status, found

    def source(self, name, text):
        path = os.path.join(self.work.name, name)
        with open(path, "w") as f:
            f.write(text)
        return path

    def test_the_availability_diagnostics_are_those_stated_for_ios(self):
        pin = oracle_ios_version()
        self.assertEqual(pin, "26.2", "Availability.swift states the diagnostics of iOS 26.2 as those of the pinned runtime")
        v17, extension = ("-verify-additional-prefix", "v17-"), ("-verify-additional-prefix", "ext-")
        for arch in IOS_ARCH:
            for version, flags, prefixes in (("", (), ()), ("26.2", (), ()), ("17.0", (), v17),
                                             ("", ("-application-extension",), extension),
                                             ("17.0", ("-application-extension",), v17 + extension)):
                with self.subTest(arch=arch, version=version, flags=flags):
                    self.assertEqual(self.verify(ios_triple(arch, version or pin), *flags, *prefixes), (0, ""))
                    self.assertEqual(self.verify(nashi_triple(arch, version), *flags, *prefixes), (0, ""))
                    ios = self.diagnostics(ios_triple(arch, version or pin), AVAILABILITY, *flags)
                    self.assertEqual(self.diagnostics(nashi_triple(arch, version), AVAILABILITY, *flags), ios)
                    self.assertEqual(ios[0], 1)

    def test_the_expected_diagnostics_fail_where_the_version_or_the_platform_is_another(self):
        pin = oracle_ios_version()
        for triple, flags in ((ios_triple("aarch64", pin), ("-verify-additional-prefix", "v17-")), (ios_triple("aarch64", "17.0"), ()),
                              (nashi_triple("aarch64"), ("-verify-additional-prefix", "v17-")), (nashi_triple("aarch64", "17.0"), ()),
                              (nashi_triple("aarch64"), ("-verify-additional-prefix", "ext-")),
                              (nashi_triple("aarch64"), ("-application-extension",)),
                              ("arm64-apple-macosx15.0", ()), ("aarch64-unknown-linux-gnu", ())):
            with self.subTest(triple=triple, flags=flags):
                status, err = self.verify(triple, *flags)
                self.assertEqual(status, 1, err)
                self.assertIn("error: ", err)

    def test_other_linux_triples_have_no_availability_platform(self):
        for triple in ("aarch64-unknown-linux-gnu", "x86_64-unknown-linux-gnu", "aarch64-nashi-linux-musl", "aarch64-nashi-linux-android",
                       "aarch64-Nashi-linux-gnu", "aarch64-unknown-linux17.0-gnu"):
            with self.subTest(triple=triple):
                self.assertEqual(self.diagnostics(triple, AVAILABILITY), (0, []))

    def test_without_a_version_the_target_deploys_to_the_ios_of_the_oracle(self):
        pin = oracle_ios_version()
        major, minor = (int(part) for part in pin.split("."))
        source = self.source("Pin.swift", "@available(iOS %s, *)\nfunc atThePin() {}\n@available(iOS %s.1, *)\nfunc afterThePin() {}\n"
                             "func uses() {\n  atThePin()\n  afterThePin()\n}\n" % (pin, pin))
        after = ["Pin.swift:7:3: error: 'afterThePin()' is only available in iOS %s.1 or newer" % pin,
                 "Pin.swift:7:3: note: add 'if #available' version check",
                 "Pin.swift:5:6: note: add '@available' attribute to enclosing global function"]
        at = [line.replace("7:3", "6:3").replace("afterThePin", "atThePin").replace(pin + ".1", pin) for line in after]
        earlier = "%d.%d" % ((major, minor - 1) if minor else (major - 1, 0))
        for arch in IOS_ARCH:
            for version, expected in (("", (1, after)), (pin, (1, after)), (pin + ".1", (0, [])), ("%d.0" % (major + 1), (0, [])),
                                      (earlier, (1, at + after))):
                with self.subTest(arch=arch, version=version):
                    self.assertEqual(self.diagnostics(nashi_triple(arch, version), source), expected)
                    self.assertEqual(self.diagnostics(ios_triple(arch, version or pin), source), expected)

    def canonical(self):
        """(a source whose declarations are introduced at the versions of `introduced`, by name; the function that states
        the diagnostics of iOS for the names it is given): `uses` calls every declaration, in the order of `introduced`."""
        introduced = (("in26", "26.0", "26.0"), ("in19", "19", "26.0"), ("in26_1", "26.1", "26.1"), ("in27", "27.0", "27.0"),
                      ("in28", "28.0", "28.0"))
        text = "".join("@available(iOS %s, *)\nfunc %s() {}\n" % (written, name) for name, written, said in introduced)
        text += "func uses() {\n%s}\n" % "".join("  %s()\n" % name for name, written, said in introduced)
        first = 2 * len(introduced) + 1

        def refused(names):
            self.assertLessEqual(set(names), {name for name, written, said in introduced})
            lines = []
            for index, (name, written, said) in enumerate(introduced):
                if name in names:
                    lines += ["Canonical.swift:%d:3: error: '%s()' is only available in iOS %s or newer" % (first + 1 + index, name, said),
                              "Canonical.swift:%d:3: note: add 'if #available' version check" % (first + 1 + index),
                              "Canonical.swift:%d:6: note: add '@available' attribute to enclosing global function" % first]
            return (1 if lines else 0), lines
        return self.source("Canonical.swift", text), refused

    def test_a_version_in_the_triple_deploys_to_what_an_ios_triple_with_that_version_deploys_to(self):
        # An iOS triple deploys to 26 for every 19.x and to the major version plus 7 for 20 to 25; `@available(iOS 19, *)`
        # is read as iOS 26.0 on both.
        source, refused = self.canonical()
        every = ("in26", "in19", "in26_1", "in27", "in28")
        for arch in IOS_ARCH:
            for version, names in (("18.2", every), ("19.0", every[2:]), ("19", every[2:]), ("19.5", every[2:]), ("20.0", every[4:]),
                                   ("20.1", every[4:]), ("21.0", ()), ("25.0", ()), ("25.4", ()), ("26.0", every[2:]), ("26.1", every[3:]),
                                   ("27.0", every[4:]), ("28.0", ())):
                with self.subTest(arch=arch, version=version):
                    self.assertEqual(self.diagnostics(ios_triple(arch, version), source), refused(names))
                    self.assertEqual(self.diagnostics(nashi_triple(arch, version), source), refused(names))

    def test_a_major_version_of_zero_in_the_triple_deploys_to_the_ios_of_the_oracle(self):
        # Unlike an iOS triple, which takes the lowest version it knows for a major version of 0.
        source, refused = self.canonical()
        self.assertEqual(oracle_ios_version(), "26.2", "the test states what iOS 26.2 refuses")
        at_the_pin = refused(("in27", "in28"))
        for arch in IOS_ARCH:
            self.assertEqual(self.diagnostics(ios_triple(arch, oracle_ios_version()), source), at_the_pin)
            for version in ("", "0", "0.0", "0.0.0", "0.5", "0.5.1"):
                with self.subTest(arch=arch, version=version):
                    self.assertEqual(self.diagnostics(nashi_triple(arch, version), source), at_the_pin)
            self.assertNotEqual(self.diagnostics(nashi_triple(arch, "26.0"), source), at_the_pin)

    def test_swift_runtime_features_do_not_follow_the_deployment_version(self):
        source = self.source("Opaque.swift", "protocol P {}\nstruct S: P {}\nfunc opaque() -> some P { S() }\n")
        self.assertEqual(self.diagnostics("x86_64-apple-ios12.0-simulator", source),
                         (1, ["Opaque.swift:3:18: error: 'some' return types are only available in iOS 13.0.0 or newer",
                              "Opaque.swift:3:6: note: add '@available' attribute to enclosing global function"]))
        for arch in IOS_ARCH:
            with self.subTest(arch=arch):
                self.assertEqual(self.diagnostics(nashi_triple(arch, "12.0"), source), (0, []))

    def module(self, triple, name="Library"):
        """A directory with the module `name` for `triple`: one function introduced in iOS 99 and one without availability."""
        directory = os.path.join(self.work.name, "module-%d" % len(os.listdir(self.work.name)))
        os.mkdir(directory)
        source = self.source("%s-%s.swift" % (name, os.path.basename(directory)),
                             "@available(iOS 99, *)\npublic func introducedInIOS99() {}\npublic func always() {}\n")
        status, out, err = self.frontend("-emit-module", "-parse-stdlib", "-parse-as-library", "-module-name", name, "-target", triple,
                                         "-o", os.path.join(directory, name + ".swiftmodule"), source)
        self.assertEqual((status, err), (0, ""))
        return directory

    def test_availability_holds_across_modules_of_the_target(self):
        client = self.source("Client.swift", "import Library\nfunc uses() {\n  always()\n  introducedInIOS99()\n}\n")
        expected = (1, ["Client.swift:4:3: error: 'introducedInIOS99()' is only available in iOS 99 or newer",
                        "Client.swift:4:3: note: add 'if #available' version check",
                        "Client.swift:2:6: note: add '@available' attribute to enclosing global function"])
        pin = oracle_ios_version()
        for arch in IOS_ARCH:
            for made, used in (("", ""), ("17.0", ""), (pin, ""), ("", pin), ("17.0", "17.0"), ("17.0", "18.2"), ("19.0", ""),
                               ("19.5", "26.0"), ("26.0", "19.0"), ("20.0", "27.0"), ("27.0", "20.0"), ("0.5", ""), ("", "0.5")):
                with self.subTest(arch=arch, made=made, used=used):
                    self.assertEqual(self.diagnostics(nashi_triple(arch, used), client, "-I", self.module(nashi_triple(arch, made))),
                                     expected)
            with self.subTest(arch=arch, triple="ios"):
                self.assertEqual(self.diagnostics(ios_triple(arch, pin), client, "-I", self.module(ios_triple(arch, "17.0"))), expected)

    def test_a_module_made_for_a_later_ios_is_refused_in_the_words_used_for_ios(self):
        client = self.source("Importer.swift", "import Library\n")
        pin = oracle_ios_version()
        later = "%d.0" % (int(pin.split(".")[0]) + 1)
        for arch in IOS_ARCH:
            for made, used, said in ((later, "", (pin, later)), ("", "17.0", ("17.0", pin)), ("17.1", "17.0", ("17.0", "17.1"))):
                with self.subTest(arch=arch, made=made, used=used):
                    for triple_of, made_version, used_version in ((nashi_triple, made, used), (ios_triple, made or pin, used or pin)):
                        directory = self.module(triple_of(arch, made_version))
                        status, found = self.diagnostics(triple_of(arch, used_version), client, "-I", directory)
                        self.assertEqual((status, found),
                                         (1, ["Importer.swift:1:8: error: compiling for iOS %s, but module 'Library' has a minimum "
                                              "deployment target of iOS %s: %s" % (said + (os.path.join(directory, "Library.swiftmodule"),))]))

    def test_a_module_of_the_target_is_refused_by_the_versions_the_triples_deploy_to(self):
        # iOS compares and names the versions as the two triples write them; the target those they deploy to.
        client = self.source("Importer.swift", "import Library\n")
        pin = oracle_ios_version()
        self.assertEqual(pin, "26.2", "the test states which versions lie before and after iOS 26.2")
        for arch in IOS_ARCH:
            for made, used, said in (("20.0", "", (pin, "27.0")), ("19.0", "18.2", ("18.2", "26")), ("", "19.0", ("26", pin)),
                                     ("0.5", "17.0", ("17.0", pin)), ("25.0", "27.0", ("27.0", "32.0"))):
                with self.subTest(arch=arch, made=made, used=used):
                    directory = self.module(nashi_triple(arch, made))
                    self.assertEqual(self.diagnostics(nashi_triple(arch, used), client, "-I", directory),
                                     (1, ["Importer.swift:1:8: error: compiling for iOS %s, but module 'Library' has a minimum "
                                          "deployment target of iOS %s: %s" % (said + (os.path.join(directory, "Library.swiftmodule"),))]))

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
