# SPDX-License-Identifier: Apache-2.0
"""tools/build keeps a unit of the Nashi target only where a full build would make the same program
(harness/target-reuse.md).

A scratch tree holds the real tools/build, harness/build_units.py and Sources/UIKit/build-module,
a few lines of Swift for every module, and a stand-in for build-frameworks whose units are a C
header, a C object and the modules Bottom, Middle and Base, each importing the one before. The compiler is Nashi's. The command nashi of the tree prints what it reads
of the chain Bottom -> Middle -> Base -> UIKit -> SwiftUI -> nashi.
"""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True

COPIED = ("tools/build", "harness/aac_library.py", "harness/env.sh", "harness/checkout_env.py", "harness/target_modules.py",
          "harness/build_units.py", "harness/build_kind.py", "harness/optional_libraries.py",
          "harness/relocation.py", "harness/first_build.py", "harness/compiler_threads.py", "Sources/UIKit/build-module", "toolchain/SWIFT_VERSION")

FRAMEWORKS = '''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import importlib.machinery, importlib.util, json, os, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
# The bottom of the frameworks, their middle and their end, behind a C header and a C object.
UNIT_NAMES = ("frameworks.headers", "frameworks.object", "frameworks.bottom", "frameworks.middle", "frameworks.base", "frameworks.audio-backend")

def kept_swiftc():
    return %(swiftc)r

def loaded(path):
    loader = importlib.machinery.SourceFileLoader("stand_in_build_units", path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module

def main():
    sys.dont_write_bytecode = True
    build_units = loaded(os.path.join(HERE, "..", "..", "harness", "build_units.py"))
    shaper = subprocess.run([os.path.join(HERE, "..", "..", "tools", "build-harfbuzz")], capture_output=True, text=True, check=True)
    shaped = json.loads(shaper.stdout)["swiftc_flags"]
    out = sys.argv[sys.argv.index("--out") + 1]
    with open(sys.argv[sys.argv.index("--reuse") + 1]) as f:
        request = json.load(f)
    include, lib, objects = (os.path.join(out, name) for name in ("include", "lib", "obj"))
    triple = os.uname().machine + "-nashi-linux-gnu"
    clang = os.path.join(os.path.dirname(kept_swiftc()), "clang")
    linked = os.path.join(objects, "linked.o")

    def empty():
        shutil.rmtree(out, True)

    def headers(trace):
        os.makedirs(os.path.join(include, "CBase"))
        os.makedirs(lib, exist_ok=True)
        for name in ("base.h", "module.modulemap"):
            shutil.copy(os.path.join(HERE, "c", name), os.path.join(include, "CBase", name))
        # CryptoKit links the C interface to libcrypto: an empty one.
        subprocess.run(["ar", "rcs", os.path.join(lib, "libNashiCrypto.a")], check=True)

    def compiled_object(trace):
        os.makedirs(objects, exist_ok=True)
        subprocess.run([clang, "--no-default-config", "-target", triple, "-fPIC", "-c", os.path.join(HERE, "object", "linked.c"), "-o", linked], check=True)
        os.makedirs(os.path.join(include, "CObject"))
        for name in sorted(os.listdir(os.path.join(HERE, "object"))):
            if name.endswith((".h", ".modulemap")):
                shutil.copy(os.path.join(HERE, "object", name), os.path.join(include, "CObject", name))

    def swift(module, sources, extra, linked_files=()):
        # What the system says of this module's flags, as pkg-config does: in no unit's files.
        answers = os.path.join(HERE, "..", "..", "answers", module)
        if os.path.isfile(answers):
            with open(answers) as f:
                extra = [*extra, *f.read().split()]
        command = [kept_swiftc(), "-target", triple, "-module-name", module, "-package-name", "NashiUI", "-parse-as-library", "-O", "-wmo",
                   "-enable-library-evolution", "-emit-module", "-emit-module-path", os.path.join(include, module + ".swiftmodule"),
                   "-emit-library", "-module-link-name", module, "-Xlinker", "-soname", "-Xlinker", "lib%%s.so" %% module,
                   "-module-cache-path", os.path.join(out, "module-cache"),
                   "-I", include, "-L", lib, "-Xlinker", "-rpath", "-Xlinker", "$ORIGIN", *extra, *sources,
                   *(word for path in linked_files for word in ("-Xlinker", path)),
                   "-o", os.path.join(lib, "lib%%s.so" %% module)]

        def build(trace):
            subprocess.run(command[:1] + ["-emit-loaded-module-trace", "-emit-loaded-module-trace-path", trace] + command[1:], check=True)

        outputs = [os.path.join("include", module + suffix) for suffix in (".swiftmodule", ".swiftdoc", ".swiftsourceinfo")]
        return build_units.Unit("frameworks." + module.lower(), build=build, outputs=outputs + [os.path.join("lib", "lib%%s.so" %% module)],
                                claims=[os.path.join(HERE, module.lower()), *(source for source in sources if os.path.dirname(source) == HERE)],
                                command=command, linked=lambda: linked_files)

    def sources(directory):
        return [os.path.join(HERE, directory, name) for name in sorted(os.listdir(os.path.join(HERE, directory)))]

    def audio(trace):
        stamp = build_units.digest(request["aac"]["key"])
        for path in (os.path.join(out, "aac-input"), os.path.join(lib, "libNashiAudio.so")):
            with open(path, "w") as stream:
                stream.write(stamp)

    units = [
        build_units.Unit("frameworks.headers", build=headers, claims=[os.path.join(HERE, "c")],
                         outputs=[os.path.join("include", "CBase"), os.path.join("lib", "libNashiCrypto.a")]),
        build_units.Unit("frameworks.object", build=compiled_object, claims=[os.path.join(HERE, "object")],
                         outputs=[os.path.join("include", "CObject"), os.path.join("obj", "linked.o")]),
        swift("Bottom", sources("bottom"), []),
        swift("Middle", sources("middle"), ["-lBottom"]),
        swift("Base", [os.path.join(HERE, "Base.swift"), *sources("base")], ["-lMiddle", "-lBottom", *shaped], [linked]),
        build_units.Unit("frameworks.audio-backend", build=audio, command=request["aac"]["key"],
                         outputs=["aac-input", "lib/libNashiAudio.so"]),
    ]
    build_units.make_units(request, out, units, empty)
    flags = {"version": 1, "triple": triple, "swiftc": kept_swiftc(), "clang": clang,
             "swiftc_flags": ["-I", include, "-module-cache-path", os.path.join(out, "module-cache")], "clang_flags": [],
             "link_flags": ["-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib]}
    with open(os.path.join(out, "optional-libraries.json"), "w") as f:
        found = subprocess.run(["pkg-config", "--exists", "libheif"])
        if found.returncode not in (0, 1):
            sys.exit(found.returncode)
        json.dump({"version": 1, "libraries": {"libheif": found.returncode == 0}}, f)
    with open(os.path.join(out, "flags.json"), "w") as f:
        json.dump(flags, f)

if __name__ == "__main__":
    main()
'''
BOTTOM = '''// SPDX-License-Identifier: Apache-2.0
import CBase

#if canImport(Base)
private let later = 9
#else
private let later = 0
#endif
#if FLAGGED
private let flagged = 1
#else
private let flagged = 0
#endif
public func bottomBody() -> Int { 0 + later + flagged }
public func bottomHeader() -> Int { Int(base_constant()) }
@inlinable public func bottomInline() -> Int { 0 }
package func bottomPackage() -> Int { 4 }
'''
MIDDLE = '''// SPDX-License-Identifier: Apache-2.0
import Bottom

#if FLAGGED
private let flagged = 1
#else
private let flagged = 0
#endif
public func middleBody() -> Int { bottomBody() + 0 + flagged }
public func middleHeader() -> Int { bottomHeader() }
@inlinable public func middleInline() -> Int { bottomInline() + 0 }
package func middlePackage() -> Int { 4 }
'''
BASE = '''// SPDX-License-Identifier: Apache-2.0
import CBase
import CObject
import Middle

public func baseBody() -> Int { 1 }
#if FLAGGED
private let flagged = 1
#else
private let flagged = 0
#endif
public func baseHeader() -> Int { middleHeader() + middleBody() + middleInline() + Int(linked_value()) + Int(linked_constant()) + shaped() + flagged }
#if SHAPED
private func shaped() -> Int { 1 + 2 }
#else
private func shaped() -> Int { 0 }
#endif
@inlinable public func baseInline() -> Int { 3 }
package func basePackage() -> Int { 4 }
'''
HEADER = "// SPDX-License-Identifier: Apache-2.0\nstatic inline int base_constant(void) { return 2; }\n"
LINKED_HEADER = ("// SPDX-License-Identifier: Apache-2.0\nint linked_value(void);\n"
                 "static inline int linked_constant(void) { return 0; }\n")
OBJECT = "// SPDX-License-Identifier: Apache-2.0\nint linked_value(void) { return 0; }\n"
UIKIT = '''// SPDX-License-Identifier: Apache-2.0
import Base
internal import NashiPublicSuffixes

public func uiBody() -> Int { baseBody() * 1000 + baseHeader() * 100 + baseInline() * 10 }
@inlinable public func uiInline() -> Int { 5 }
package func uiPackage() -> Int { 5 + nashiPublicSuffixes.count }
'''
SWIFTUI = '''// SPDX-License-Identifier: Apache-2.0
import UIKit

public func swiftUI() -> String { "\\(uiBody()) \\(uiInline()) \\(uiPackage())" + extra() }
'''
EXTRA = '// SPDX-License-Identifier: Apache-2.0\nfunc extra() -> String { "" }\n'
MAIN = '// SPDX-License-Identifier: Apache-2.0\nimport SwiftUI\nprint(swiftUI())\n'


FRAMEWORK_UNITS = ("frameworks.headers", "frameworks.object", "frameworks.bottom", "frameworks.middle", "frameworks.base", "frameworks.audio-backend")


def nashi_swiftc():
    """The swiftc the build of the frameworks of this worktree uses."""
    path = str(ROOT / "Sources/ObjCRuntime/build-frameworks")
    loader = importlib.machinery.SourceFileLoader("build_frameworks_for_reuse_tests", path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module.kept_swiftc()


class ReuseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-build-units-")
        cls.addClassCleanup(scratch.cleanup)
        cls.template = Path(scratch.name) / "template"
        cls.tree = Path(scratch.name) / "tree"
        cls.make_tree(cls.template)
        # One tree for every case, at one path: records name files by where they are.
        shutil.copytree(cls.template, cls.tree, symlinks=True)
        done = cls.run_build(cls.tree)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)
        cls.built = Path(scratch.name) / "built"
        shutil.copytree(cls.tree, cls.built, symlinks=True)

    @classmethod
    def make_tree(cls, tree):
        def write(name, text, mode=0o644):
            path = tree / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
            path.chmod(mode)

        for name in COPIED:
            (tree / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / name, tree / name)
        subprocess.run(["git", "init", "-q"], cwd=tree, check=True, timeout=HANG_LIMIT)
        inventory = runpy.run_path(str(ROOT / "harness/target_modules.py"))
        write("harness/limited", '#!/bin/sh\nif [ "$1" = swift ]; then exit 0; fi\nexec "$@"\n', 0o755)
        write("tools/build-harfbuzz", "#!/bin/sh\necho '{\"swiftc_flags\": [], \"link_flags\": []}'\n", 0o755)
        write("conformance/ProbeKit/Linux/target.py", "")
        write("Sources/ObjCRuntime/build-frameworks", FRAMEWORKS % dict(swiftc=nashi_swiftc()), 0o755)
        write("Sources/ObjCRuntime/Base.swift", BASE)
        write("Sources/ObjCRuntime/c/base.h", HEADER)
        write("Sources/ObjCRuntime/c/module.modulemap", 'module CBase { header "base.h" export * }\n')
        write("Sources/ObjCRuntime/object/linked.c", OBJECT)
        write("Sources/ObjCRuntime/object/linked.h", LINKED_HEADER)
        write("Sources/ObjCRuntime/object/module.modulemap", 'module CObject { header "linked.h" export * }\n')
        write("Sources/ObjCRuntime/bottom/Bottom.swift", BOTTOM)
        write("Sources/ObjCRuntime/middle/Middle.swift", MIDDLE)
        write("Sources/ObjCRuntime/base/Extra.swift", "// SPDX-License-Identifier: Apache-2.0\nfunc baseExtra() {}\n")
        for module in ("ImageIO", "CoreFoundation", "NashiRuntime", "CoreGraphics", "Foundation"):
            (tree / "Sources" / module).mkdir(parents=True)
        for module in (*inventory["TARGET_SWIFT_MODULES"], "QuartzCore"):
            directory = "Sources/NashiHost/Swift" if module == "NashiHost" else "Sources/" + module
            write(directory + "/A.swift", "// SPDX-License-Identifier: Apache-2.0\npublic func in%s() {}\n" % module)
        write("Sources/UIKit/UIKit.swift", UIKIT)
        write("Sources/UIKit/SystemIcons/Icons.swift", "// SPDX-License-Identifier: Apache-2.0\n")
        write("Sources/SwiftUI/A.swift", SWIFTUI)
        write("Sources/SwiftUI/Extra.swift", EXTRA)
        write("Sources/nashi/main.swift", MAIN)
        write("ThirdParty/material-symbols/rounded-24px.svgs", "icons\n")
        write("Sources/UIKit/PublicSuffixes/PublicSuffixes.swift",
              "// SPDX-License-Identifier: Apache-2.0\npackage var nashiPublicSuffixes: [String] { ETLD_NAMES_LIST }\n")
        write("ThirdParty/effective-tld-names/EffectiveTLDNames.swift",
              '// SPDX-License-Identifier: Apache-2.0\nlet ETLD_NAMES_LIST: [String] = ["ac"]\n')
        write("ThirdParty/some-font/font.ttf", "a font\n")

    def setUp(self):
        # Each case starts from the built tree, at the path it was built at.
        shutil.rmtree(self.tree)
        shutil.copytree(self.built, self.tree, symlinks=True)

    @classmethod
    def run_build(cls, tree, every=""):
        env = dict(os.environ, NASHI_EVERY_UNIT=every)
        return subprocess.run([sys.executable, "-B", "tools/build", "--json"], cwd=tree, env=env, capture_output=True, text=True, timeout=HANG_LIMIT)

    def build(self, every="", status=0):
        """A build; returns (the units made, the report)."""
        done = self.run_build(self.tree, every)
        self.assertEqual(done.returncode, status, done.stdout + done.stderr)
        report = json.loads(done.stdout)
        lines = Path(report["log"]).read_text().splitlines()
        made = [line.split()[2].rstrip(":") for line in lines if line.startswith("tools/build: unit ") and " made in " in line]
        return made, report

    def program(self):
        return subprocess.run([str(self.tree / ".build/nashi-target/bin/nashi")], capture_output=True, text=True, check=True, timeout=HANG_LIMIT).stdout

    def change(self, path, old, new):
        path = self.tree / path
        text = path.read_text()
        self.assertEqual(text.count(old), 1, path)
        path.write_text(text.replace(old, new))

    def check(self, made, output):
        """The incremental build made just `made` and its program says `output`, which a build of everything says too.
        `made` is None for any units. The command nashi may follow: an internal declaration is in a module too."""
        units, report = self.build()
        self.assertEqual(report["interface_differences"], [])
        if made is not None:
            self.assertEqual([unit for unit in units if unit != "nashi" or "nashi" in made], made)
        self.assertEqual(self.program(), output)
        everything, report = self.build("force")
        self.assertGreater(len(everything), 5)
        self.assertEqual(report["interface_differences"], [])
        self.assertEqual(self.program(), output)
        return units

    def test_nothing_changed_makes_nothing(self):
        self.assertEqual(self.program(), "1230 5 6\n")
        self.assertEqual(self.build()[0], [])

    def test_changing_aac_prefix_only_makes_the_audio_backend_and_its_client(self):
        host = self.tree.parent / "aac-host"
        host.mkdir(exist_ok=True)
        setting = host / ".nashi.env"
        env = dict(os.environ, HOME=str(host), NASHI_EVERY_UNIT="")
        env.setdefault("NASHI_TOOLCHAIN_DIR", str(Path.home() / ".local/toolchains"))

        def build(sources):
            command = " && ".join([". harness/env.sh"] * sources + ['exec "$@"'])
            done = subprocess.run(["bash", "-c", command, "aac-build", sys.executable, "-B", "tools/build", "--json"],
                                  cwd=self.tree, env=env, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
            keys = {name: json.loads((self.records() / f"{name}.json").read_text())["inputs"]
                    for name in self.later("frameworks.headers")}
            log = Path(json.loads(done.stdout)["log"]).read_text()
            made = [line.split()[2].rstrip(":") for line in log.splitlines()
                    if line.startswith("tools/build: unit ") and " made in " in line]
            return keys, made

        original, _ = build(1)
        setting.write_text(f'NASHI_AAC_LIBRARY_PREFIX="{host / "ffmpeg"}"\n')
        once, made = build(1)
        affected = {"frameworks.audio-backend", "AVFAudio"}
        self.assertEqual(original.keys(), once.keys())
        self.assertEqual({name for name in original if original[name] != once[name]}, affected)
        self.assertEqual(set(made), affected)
        self.assertEqual(build(3), (once, []))
        setting.unlink()
        self.assertEqual(build(1), (original, ["frameworks.audio-backend", "AVFAudio"]))

    def test_aac_input_stamp_refuses_a_fifo(self):
        stamp = self.tree / ".build/nashi-target/frameworks/aac-input"
        stamp.unlink()
        os.mkfifo(stamp)
        _, report = self.build(status=3)
        self.assertIn(f"{stamp} is not a regular file", report["tail"])

    def test_a_body_of_swiftui(self):
        self.change("Sources/SwiftUI/A.swift", '"\\(uiBody())', '"b\\(uiBody())')
        self.check(["SwiftUI"], "b1230 5 6\n")

    def test_a_body_of_uikit(self):
        self.change("Sources/UIKit/UIKit.swift", "* 1000", "* 2000")
        self.check(["UIKit"], "2230 5 6\n")

    def test_the_suffix_list_makes_its_module_and_uikit_again(self):
        self.change("ThirdParty/effective-tld-names/EffectiveTLDNames.swift", '["ac"]', '["ac", "ad"]')
        self.check(["NashiPublicSuffixes", "UIKit"], "1230 5 7\n")

    def test_a_body_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/Base.swift", "Int { 1 }", "Int { 7 }")
        self.check(["frameworks.base"], "7230 5 6\n")

    def test_a_body_at_the_bottom_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/bottom/Bottom.swift", "0 + later", "1 + later")
        self.check(["frameworks.bottom"], "1330 5 6\n")

    def test_a_body_in_the_middle_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/middle/Middle.swift", "bottomBody() + 0", "bottomBody() + 1")
        self.check(["frameworks.middle"], "1330 5 6\n")

    def test_a_later_module_is_not_offered_to_an_earlier_unit(self):
        # Base.swiftmodule of the earlier build is there; a build of everything makes Bottom before it.
        self.change("Sources/ObjCRuntime/bottom/Bottom.swift", "0 + later", "2 + later")
        self.assertTrue((self.tree / ".build/nashi-target/frameworks/include/Base.swiftmodule").is_file())
        self.check(["frameworks.bottom"], "1430 5 6\n")

    def test_public_and_package_declarations_of_the_frameworks(self):
        cases = (("bottom/Bottom.swift", "package func bottomPackage", "public func bottomNew() {}\npackage func bottomPackage", "frameworks.bottom"),
                 ("middle/Middle.swift", "package func middlePackage", "public func middleNew() {}\npackage func middlePackage", "frameworks.middle"),
                 ("Base.swift", "package func basePackage", "public func baseNew() {}\npackage func basePackage", "frameworks.base"),
                 ("bottom/Bottom.swift", "bottomPackage() -> Int { 4 }", "bottomPackage(_ x: Int = 4) -> Int { x }", "frameworks.bottom"),
                 ("middle/Middle.swift", "middlePackage() -> Int { 4 }", "middlePackage(_ x: Int = 4) -> Int { x }", "frameworks.middle"),
                 ("Base.swift", "basePackage() -> Int { 4 }", "basePackage(_ x: Int = 4) -> Int { x }", "frameworks.base"))
        for path, old, new, unit in cases:
            with self.subTest(new=new):
                self.setUp()
                self.change("Sources/ObjCRuntime/" + path, old, new)
                units = self.check(None, "1230 5 6\n")
                self.assertEqual(units[0], unit)
                self.assertNotIn("frameworks.headers", units)

    def test_an_inlinable_body_at_the_bottom_reaches_a_unit_that_loads_it_through_another(self):
        self.change("Sources/ObjCRuntime/bottom/Bottom.swift", "bottomInline() -> Int { 0 }", "bottomInline() -> Int { 6 }")
        units = self.check(None, "1830 5 6\n")
        self.assertIn("frameworks.base", units)
        self.assertNotIn("frameworks.object", units)

    def test_an_inlinable_body_in_the_middle_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/middle/Middle.swift", "bottomInline() + 0", "bottomInline() + 4")
        units = self.check(None, "1630 5 6\n")
        self.assertIn("frameworks.base", units)
        self.assertNotIn("frameworks.bottom", units)

    def test_a_linked_object(self):
        self.change("Sources/ObjCRuntime/object/linked.c", "return 0", "return 5")
        units = self.check(None, "1730 5 6\n")
        self.assertEqual(units, ["frameworks.object", "frameworks.base"])

    def test_a_new_and_a_deleted_file_in_the_frameworks(self):
        for unit in ("bottom", "middle", "base"):
            with self.subTest(unit=unit):
                self.setUp()
                more = self.tree / "Sources/ObjCRuntime" / unit / "More.swift"
                more.write_text("// SPDX-License-Identifier: Apache-2.0\nfunc more%s() {}\n" % unit)
                self.assertEqual(self.check(None, "1230 5 6\n")[0], "frameworks." + unit)
                more.unlink()
                self.assertEqual(self.check(None, "1230 5 6\n")[0], "frameworks." + unit)

    def test_a_unit_made_again_removes_its_old_files_and_no_other(self):
        include = self.tree / ".build/nashi-target/frameworks/include"
        header = self.tree / "Sources/ObjCRuntime/object/more.h"
        header.write_text("// SPDX-License-Identifier: Apache-2.0\n")
        self.build()
        self.assertTrue((include / "CObject/more.h").is_file())
        header.unlink()
        self.build()
        self.assertFalse((include / "CObject/more.h").exists())
        self.assertTrue((include / "CBase/base.h").is_file())
        self.assertTrue((include / "Base.swiftmodule").is_file())
        self.assertEqual(self.program(), "1230 5 6\n")

    def test_a_file_a_unit_no_longer_declares_is_removed(self):
        script = self.tree / "Sources/ObjCRuntime/build-frameworks"
        out = self.tree / ".build/nashi-target/frameworks"
        made = '        os.makedirs(os.path.join(include, "CObject"))\n'
        declared = 'os.path.join("obj", "linked.o")]),'
        # A stopped build forgets the record: only what include/ and lib/ hold can still be told.
        for between, gone in (("nothing", ("include/old.h", "lib/old", "obj/old")),
                              ("a compile error", ("include/old.h", "lib/old", "obj/old")),
                              ("a stopped build", ("include/old.h", "lib/old"))):
            with self.subTest(between=between):
                self.setUp()
                original = script.read_text()
                self.change(script, made, made + '        for path in ("include/old.h", "lib/old", "obj/old"):\n'
                                                 '            open(os.path.join(out, path), "w").close()\n')
                self.change(script, declared, 'os.path.join("obj", "linked.o"), "include/old.h", "lib/old", "obj/old"]),')
                self.build()
                for path in ("include/old.h", "lib/old", "obj/old"):
                    self.assertTrue((out / path).is_file(), path)
                # The tree goes back to the declaration without them.
                script.write_text(original)
                if between == "a compile error":
                    source = self.tree / "Sources/ObjCRuntime/object/linked.c"
                    text = source.read_text()
                    source.write_text(text + "broken\n")
                    self.build(status=3)
                    source.write_text(text)
                elif between == "a stopped build":
                    (self.records() / "building.json").write_text(json.dumps({"unit": "frameworks.object"}))
                self.build()
                for path in gone:
                    self.assertFalse((out / path).exists(), path)
                self.assertTrue((out / "include/CBase/base.h").is_file())
                self.assertEqual(self.program(), "1230 5 6\n")

    def test_a_file_that_no_unit_made_fails_the_build(self):
        self.change("Sources/ObjCRuntime/build-frameworks", '        os.makedirs(os.path.join(include, "CBase"))\n',
                    '        os.makedirs(os.path.join(include, "CBase"))\n        open(os.path.join(include, "stray.h"), "w").close()\n')
        _, report = self.build(status=3)
        self.assertIn("include/stray.h was made by no unit", Path(report["log"]).read_text())

    def test_a_stopped_build_in_the_frameworks(self):
        for unit in ("frameworks.bottom", "frameworks.middle", "frameworks.base", "frameworks.audio-backend"):
            with self.subTest(unit=unit):
                self.setUp()
                (self.records() / "building.json").write_text(json.dumps({"unit": unit}))
                self.assertEqual(self.build()[0], self.later(unit))
                self.assertEqual(self.program(), "1230 5 6\n")
                (self.records() / (unit + ".json")).unlink()
                self.assertEqual(self.build()[0], self.later(unit))

    def test_a_compile_error_in_the_frameworks_keeps_the_later_units(self):
        for unit, path in (("bottom", "bottom/Bottom.swift"), ("middle", "middle/Middle.swift"), ("base", "Base.swift")):
            with self.subTest(unit=unit):
                self.setUp()
                source = self.tree / "Sources/ObjCRuntime" / path
                text = source.read_text()
                source.write_text(text + "func broken() { nothing() }\n")
                self.build(status=3)
                self.assertTrue((self.tree / ".build/nashi-target/frameworks/lib/libBase.so").is_file() or unit == "base")
                source.write_text(text)
                self.assertEqual(self.build()[0], ["frameworks." + unit])
                self.assertEqual(self.program(), "1230 5 6\n")

    def test_a_damaged_output_of_the_frameworks_is_made_again(self):
        for unit, library in (("bottom", "libBottom.so"), ("middle", "libMiddle.so"), ("base", "libBase.so")):
            with self.subTest(unit=unit):
                self.setUp()
                (self.tree / ".build/nashi-target/frameworks/lib" / library).write_bytes(b"cut")
                self.assertEqual(self.build()[0], ["frameworks." + unit])
                self.assertEqual(self.program(), "1230 5 6\n")

    def test_the_check_reports_a_differing_interface_of_a_unit_of_the_frameworks(self):
        record = self.records() / "frameworks.middle.json"
        saved = json.loads(record.read_text())
        saved["interface"] = "0" * 64
        record.write_text(json.dumps(saved))
        _, report = self.build("force")
        self.assertEqual(report["interface_differences"], ["frameworks.middle"])

    def test_a_public_declaration(self):
        self.change("Sources/UIKit/UIKit.swift", "package func uiPackage", "public func uiNew() {}\npackage func uiPackage")
        units = self.check(None, "1230 5 6\n")
        self.assertIn("UIKit", units)
        self.assertIn("SwiftUI", units)
        self.assertEqual([unit for unit in units if unit.startswith("frameworks")], [])
        self.assertNotIn("QuartzCore", units)

    def test_an_inlinable_body(self):
        self.change("Sources/UIKit/UIKit.swift", "uiInline() -> Int { 5 }", "uiInline() -> Int { 8 }")
        units = self.check(None, "1230 8 6\n")
        self.assertIn("SwiftUI", units)
        self.assertEqual([unit for unit in units if unit.startswith("frameworks")], [])

    def test_an_inlinable_body_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/Base.swift", "Int { 3 }", "Int { 9 }")
        units = self.check(None, "1290 5 6\n")
        self.assertIn("UIKit", units)
        self.assertIn("frameworks.base", units)

    def test_a_package_declaration(self):
        self.change("Sources/UIKit/UIKit.swift", "package func uiPackage() -> Int { 5 + nashiPublicSuffixes.count }",
                    "package func uiPackage(_ x: Int = 4) -> Int { x }")
        units = self.check(None, "1230 5 4\n")
        self.assertIn("SwiftUI", units)

    def test_a_c_header(self):
        self.change("Sources/ObjCRuntime/c/base.h", "return 2", "return 4")
        units = self.check(None, "1430 5 6\n")
        self.assertIn("UIKit", units)

    def assert_every_framework_unit(self, units):
        self.assertEqual([unit for unit in units if unit.startswith("frameworks.")], list(FRAMEWORK_UNITS))

    def test_a_flag(self):
        self.change("Sources/ObjCRuntime/build-frameworks", '"-wmo",', '"-wmo", "-D", "OTHER",')
        self.assert_every_framework_unit(self.check(None, "1230 5 6\n"))
        self.change("tools/build", '"-parse-as-library", "-O", "-whole-module-optimization"', '"-parse-as-library", "-Onone", "-whole-module-optimization"')
        self.assertGreater(len(self.check(None, "1230 5 6\n")), 5)

    def test_a_flag_of_one_unit_of_the_frameworks(self):
        # Only the command of the unit changes: no file that it or every unit reads.
        for module, unit in (("Bottom", "frameworks.bottom"), ("Middle", "frameworks.middle"), ("Base", "frameworks.base")):
            with self.subTest(unit=unit):
                self.setUp()
                answers = self.tree / "answers" / module
                answers.parent.mkdir()
                answers.write_text("-D FLAGGED\n")
                # A newer time of a source, with the same content, has the build ask the units.
                os.utime(self.tree / "Sources/ObjCRuntime/Base.swift")
                units = self.check(None, "1330 5 6\n")
                self.assertEqual(units[0], unit)

    def test_a_c_header_that_a_later_unit_of_the_frameworks_makes(self):
        self.change("Sources/ObjCRuntime/object/linked.h", "return 0", "return 5")
        units = self.check(None, "1730 5 6\n")
        self.assertEqual(units[0], "frameworks.object")
        self.assertIn("frameworks.base", units)
        self.assertNotIn("frameworks.headers", units)

    def test_the_shaper_the_frameworks_run_is_a_tool_of_theirs(self):
        self.change("tools/build-harfbuzz", '"swiftc_flags": []', '"swiftc_flags": ["-D", "SHAPED"]')
        self.assert_every_framework_unit(self.check(None, "1530 5 6\n"))

    def test_a_new_and_a_deleted_file(self):
        (self.tree / "Sources/SwiftUI/More.swift").write_text("// SPDX-License-Identifier: Apache-2.0\nfunc more() {}\n")
        self.check(["SwiftUI"], "1230 5 6\n")
        (self.tree / "Sources/SwiftUI/More.swift").unlink()
        self.check(["SwiftUI"], "1230 5 6\n")
        (self.tree / "Sources/SwiftUI/Extra.swift").unlink()
        self.change("Sources/SwiftUI/A.swift", " + extra()", "")
        self.check(["SwiftUI"], "1230 5 6\n")

    def test_a_file_that_no_rule_knows_makes_everything(self):
        (self.tree / "ThirdParty/some-font/font.ttf").write_text("another font\n")
        self.assert_every_framework_unit(self.check(None, "1230 5 6\n"))
        self.assertGreater(len(self.build("force")[0]), 5)
        (self.tree / "ThirdParty/some-font/font.ttf").write_text("a third font\n")
        self.assertEqual(self.build()[0][-1], "nashi")
        self.assertEqual(self.build()[0], [])

    def later(self, unit):
        names = [*FRAMEWORK_UNITS, "Symbols", "CoreImage", "QuartzCore", "NashiPublicSuffixes", "UIKit"]
        inventory = runpy.run_path(str(ROOT / "harness/target_modules.py"))
        names += [name for name in inventory["TARGET_SWIFT_MODULES"] if name not in names] + list(inventory["TARGET_EXECUTABLES"])
        return names[names.index(unit):]

    def records(self):
        return self.tree / ".build/nashi-target/records"

    def test_a_missing_or_unreadable_record_makes_the_unit_and_all_after_it(self):
        (self.records() / "SwiftData.json").unlink()
        self.assertEqual(self.build()[0], self.later("SwiftData"))
        (self.records() / "SwiftUI.json").write_text("{")
        self.assertEqual(self.build()[0], self.later("SwiftUI"))

    def test_a_stopped_build_makes_the_unit_and_all_after_it(self):
        (self.records() / "building.json").write_text(json.dumps({"unit": "SwiftData"}))
        self.assertEqual(self.build()[0], self.later("SwiftData"))
        self.assertFalse((self.records() / "building.json").exists())

    def test_a_compile_error_makes_that_unit_again_and_keeps_the_later_ones(self):
        self.change("Sources/SwiftUI/A.swift", " + extra()", " + nothing()")
        self.build(status=3)
        self.change("Sources/SwiftUI/A.swift", " + nothing()", " + extra()")
        self.assertEqual(self.build()[0], ["SwiftUI"])

    def test_a_damaged_output_is_made_again(self):
        (self.tree / ".build/nashi-target/SwiftData/lib/libSwiftData.so").write_bytes(b"cut")
        self.assertEqual(self.build()[0], ["SwiftData"])

    def test_the_check_makes_every_unit_that_was_kept(self):
        self.assertEqual(self.build("1")[0], [])
        self.change("Sources/SwiftUI/A.swift", '"\\(uiBody())', '"c\\(uiBody())')
        self.assertEqual(self.build()[0], ["SwiftUI"])
        self.assertEqual(self.build("1")[0], self.later("frameworks.headers"))
        self.assertEqual(self.build("1")[0], [])

    def test_the_check_reports_an_interface_that_differs_from_the_record(self):
        record = self.records() / "Symbols.json"
        saved = json.loads(record.read_text())
        saved["interface"] = "0" * 64
        record.write_text(json.dumps(saved))
        units, report = self.build("force")
        self.assertIn("Symbols", units)
        self.assertEqual(report["interface_differences"], ["Symbols"])

    def test_the_documentation_and_source_locations_of_a_module_are_not_read(self):
        """What a unit's interface leaves out: a later compile makes the same with them changed or gone."""
        out = self.tree / ".build/nashi-target"
        flags = json.loads((out / "flags.json").read_text())

        def compiled():
            made = self.tree / "Client.swiftmodule"
            done = subprocess.run([flags["swiftc"], "-target", flags["triple"], "-module-name", "Client", "-package-name", "NashiUI",
                            "-parse-as-library", "-O",
                            "-whole-module-optimization", "-enable-library-evolution", *flags["swiftc_flags"],
                            "-emit-module", "-emit-module-path", str(made), str(self.tree / "Sources/SwiftUI/A.swift"),
                            str(self.tree / "Sources/SwiftUI/Extra.swift")], check=False, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 0, done.stderr[-3000:])
            return made.read_bytes()

        def unread():
            return {path.name: path.read_bytes() for path in (out / "UIKit/include").iterdir() if path.suffix in (".swiftdoc", ".swiftsourceinfo")}

        module = out / "UIKit/include/UIKit.swiftmodule"
        before, earlier, interface = compiled(), unread(), module.read_bytes()
        self.assertEqual(sorted(earlier), ["UIKit.swiftdoc", "UIKit.swiftsourceinfo"])
        # Documentation and a moved line change those two files and nothing else UIKit offers, so SwiftUI is kept.
        self.change("Sources/UIKit/UIKit.swift", "public func uiBody()", "\n\n/// What the body returns.\npublic func uiBody()")
        self.assertEqual(self.build()[0], ["UIKit"])
        later = unread()
        self.assertEqual(module.read_bytes(), interface)
        for name in earlier:
            self.assertNotEqual(later[name], earlier[name], name)
        self.assertEqual(compiled(), before)
        for path in out.rglob("*"):
            if path.suffix in (".swiftdoc", ".swiftsourceinfo"):
                path.unlink()
        self.assertEqual(compiled(), before)

    def test_every_unit_takes_only_its_words(self):
        _, report = self.build("yes", status=3)
        self.assertIn("NASHI_EVERY_UNIT is 'yes'", report["tail"])


class DeclarationTests(unittest.TestCase):
    """What the units of the real build-frameworks say they read."""

    @classmethod
    def setUpClass(cls):
        path = str(ROOT / "Sources/ObjCRuntime/build-frameworks")
        loader = importlib.machinery.SourceFileLoader("build_frameworks_declarations", path)
        frameworks = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(frameworks)
        cls.names = frameworks.UNIT_NAMES
        units_of = frameworks.build_units()
        planned = []
        # Plan the build as tools/build asks for it and make nothing.
        units_of.make_units = lambda request, out, units, empty: planned.extend(units)
        frameworks.build_units = lambda: units_of
        scratch = tempfile.TemporaryDirectory(prefix="nashi-declarations-")
        cls.addClassCleanup(scratch.cleanup)
        cls.out = Path(scratch.name) / "out"
        frameworks.build(str(cls.out), frameworks.kept_swiftc(), HANG_LIMIT, str(ROOT / "ThirdParty"), None,
                         str(ROOT / "Sources/Foundation"), None, str(ROOT / "Sources"), {})
        cls.units = {unit.name: unit for unit in planned}

    def test_the_units_are_those_named(self):
        self.assertEqual(tuple(self.units), self.names)

    def test_every_source_and_search_directory_of_a_command_is_claimed(self):
        checked = 0
        for name, unit in self.units.items():
            claims = [str(claim) for claim in unit.claims]
            words = [word for command in unit.command if isinstance(command, list) for word in command]
            for index, word in enumerate(words):
                if not word.startswith((str(ROOT / "Sources") + os.sep, str(ROOT / "ThirdParty") + os.sep)):
                    continue
                inside = any(word == claim or word.startswith(claim + os.sep) for claim in claims)
                # A search directory is read as far as what is claimed in it.
                if os.path.isdir(word) and index and words[index - 1] in ("-I", "-iquote", "-isystem"):
                    inside = inside or any(claim.startswith(word + os.sep) for claim in claims)
                self.assertTrue(inside, "%s does not claim %s" % (name, word))
                checked += 1
        self.assertGreater(checked, 300)

    def test_static_archives_and_objects_of_a_link_are_inputs(self):
        object_of_the_runtime = str(self.out / "lib/swift/nashi" / os.uname().machine / "objcrt.o")
        swift = self.names[self.names.index("frameworks.NashiRuntime"):]
        for name in self.names:
            self.assertEqual(object_of_the_runtime in self.units[name].linked(), name in swift, name)
        self.assertIn(str(self.out / "obj/Foundation-AppleICUResources.o"), self.units["frameworks.Foundation"].linked())
        archives = [os.path.basename(path) for path in self.units["frameworks.NashiFontBackend"].linked()]
        self.assertIn("libnashi-harfbuzz.a", archives)

    def test_a_command_does_not_depend_on_what_the_output_directory_holds_yet(self):
        # A first build plans before the host plugins are staged, a later one after.
        words = [word for unit in self.units.values() for command in unit.command if isinstance(command, list) for word in command]
        servers = {words[index + 1].split("#")[1] for index, word in enumerate(words) if word == "-external-plugin-path"}
        self.assertEqual(len(servers), 1)
        self.assertTrue(os.path.isfile(servers.pop()))

    def test_no_output_is_that_of_two_units(self):
        outputs = [path for unit in self.units.values() for path in unit.outputs]
        for path in outputs:
            self.assertEqual([other for other in outputs if other == path or other.startswith(path + os.sep)], [path])


if __name__ == "__main__":
    import in_parts
    in_parts.main()
