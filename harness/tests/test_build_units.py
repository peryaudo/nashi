# SPDX-License-Identifier: Apache-2.0
"""tools/build keeps a unit of the Nashi target only where a full build would make the same program
(harness/target-reuse.md).

A scratch tree holds the real tools/build, harness/build_units.py and Sources/UIKit/build-module,
a few lines of Swift for every module, and a stand-in for build-frameworks that compiles a module
Base with a C header. The compiler is Nashi's. The command nashi of the tree prints what it reads
of the chain Base -> UIKit -> SwiftUI -> nashi.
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

COPIED = ("tools/build", "harness/checkout_env.py", "harness/target_modules.py", "harness/build_units.py",
          "Sources/UIKit/build-module", "toolchain/SWIFT_VERSION")

FRAMEWORKS = '''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, os, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))

def kept_swiftc():
    return %(swiftc)r

def main():
    shaper = subprocess.run([os.path.join(HERE, "..", "..", "tools", "build-harfbuzz")], capture_output=True, text=True, check=True)
    shaped = json.loads(shaper.stdout)["swiftc_flags"]
    out = sys.argv[sys.argv.index("--out") + 1]
    shutil.rmtree(out, True)
    include, lib = os.path.join(out, "include"), os.path.join(out, "lib")
    os.makedirs(os.path.join(include, "CBase"))
    os.makedirs(lib)
    for name in ("base.h", "module.modulemap"):
        shutil.copy(os.path.join(HERE, "c", name), os.path.join(include, "CBase", name))
    triple = os.uname().machine + "-nashi-linux-gnu"
    # CryptoKit links the C interface to libcrypto: an empty one.
    subprocess.run(["ar", "rcs", os.path.join(lib, "libNashiCrypto.a")], check=True)
    subprocess.run([kept_swiftc(), "-target", triple, "-module-name", "Base", "-package-name", "NashiUI", "-parse-as-library", "-O", "-wmo",
                    "-enable-library-evolution", "-emit-module", "-emit-module-path", os.path.join(include, "Base.swiftmodule"),
                    "-emit-library", "-module-link-name", "Base", "-module-cache-path", os.path.join(out, "module-cache"),
                    "-I", include, *shaped, os.path.join(HERE, "Base.swift"), "-o", os.path.join(lib, "libBase.so")], check=True)
    flags = {"version": 1, "triple": triple, "swiftc": kept_swiftc(), "clang": os.path.join(os.path.dirname(kept_swiftc()), "clang"),
             "swiftc_flags": ["-I", include, "-module-cache-path", os.path.join(out, "module-cache")], "clang_flags": [],
             "link_flags": ["-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib]}
    with open(os.path.join(out, "flags.json"), "w") as f:
        json.dump(flags, f)

if __name__ == "__main__":
    main()
'''
BASE = '''// SPDX-License-Identifier: Apache-2.0
import CBase

public func baseBody() -> Int { 1 }
public func baseHeader() -> Int { Int(base_constant()) + shaped() }
#if SHAPED
private func shaped() -> Int { 1 + 2 }
#else
private func shaped() -> Int { 0 }
#endif
@inlinable public func baseInline() -> Int { 3 }
package func basePackage() -> Int { 4 }
'''
HEADER = "// SPDX-License-Identifier: Apache-2.0\nstatic inline int base_constant(void) { return 2; }\n"
UIKIT = '''// SPDX-License-Identifier: Apache-2.0
import Base

public func uiBody() -> Int { baseBody() * 1000 + baseHeader() * 100 + baseInline() * 10 }
@inlinable public func uiInline() -> Int { 5 }
package func uiPackage() -> Int { 6 }
'''
SWIFTUI = '''// SPDX-License-Identifier: Apache-2.0
import UIKit

public func swiftUI() -> String { "\\(uiBody()) \\(uiInline()) \\(uiPackage())" + extra() }
'''
EXTRA = '// SPDX-License-Identifier: Apache-2.0\nfunc extra() -> String { "" }\n'
MAIN = '// SPDX-License-Identifier: Apache-2.0\nimport SwiftUI\nprint(swiftUI())\n'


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
        write("ThirdParty/effective-tld-names/EffectiveTLDNames.swift", "// SPDX-License-Identifier: Apache-2.0\n")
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

    def test_a_body_of_swiftui(self):
        self.change("Sources/SwiftUI/A.swift", '"\\(uiBody())', '"b\\(uiBody())')
        self.check(["SwiftUI"], "b1230 5 6\n")

    def test_a_body_of_uikit(self):
        self.change("Sources/UIKit/UIKit.swift", "* 1000", "* 2000")
        self.check(["UIKit"], "2230 5 6\n")

    def test_a_body_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/Base.swift", "Int { 1 }", "Int { 7 }")
        self.check(["frameworks"], "7230 5 6\n")

    def test_a_public_declaration(self):
        self.change("Sources/UIKit/UIKit.swift", "package func uiPackage", "public func uiNew() {}\npackage func uiPackage")
        units = self.check(None, "1230 5 6\n")
        self.assertIn("UIKit", units)
        self.assertIn("SwiftUI", units)
        self.assertNotIn("frameworks", units)
        self.assertNotIn("QuartzCore", units)

    def test_an_inlinable_body(self):
        self.change("Sources/UIKit/UIKit.swift", "uiInline() -> Int { 5 }", "uiInline() -> Int { 8 }")
        units = self.check(None, "1230 8 6\n")
        self.assertIn("SwiftUI", units)
        self.assertNotIn("frameworks", units)

    def test_an_inlinable_body_of_the_frameworks(self):
        self.change("Sources/ObjCRuntime/Base.swift", "Int { 3 }", "Int { 9 }")
        units = self.check(None, "1290 5 6\n")
        self.assertIn("UIKit", units)

    def test_a_package_declaration(self):
        self.change("Sources/UIKit/UIKit.swift", "package func uiPackage() -> Int { 6 }",
                    "package func uiPackage(_ x: Int = 4) -> Int { x }")
        units = self.check(None, "1230 5 4\n")
        self.assertIn("SwiftUI", units)

    def test_a_c_header(self):
        self.change("Sources/ObjCRuntime/c/base.h", "return 2", "return 4")
        units = self.check(None, "1430 5 6\n")
        self.assertIn("UIKit", units)

    def test_a_flag(self):
        self.change("Sources/ObjCRuntime/build-frameworks", '"-wmo",', '"-wmo", "-D", "OTHER",')
        self.assertIn("frameworks", self.check(None, "1230 5 6\n"))
        self.change("tools/build", '"-parse-as-library", "-O", "-whole-module-optimization"', '"-parse-as-library", "-Onone", "-whole-module-optimization"')
        self.assertGreater(len(self.check(None, "1230 5 6\n")), 5)

    def test_the_shaper_the_frameworks_run_is_a_tool_of_theirs(self):
        self.change("tools/build-harfbuzz", '"swiftc_flags": []', '"swiftc_flags": ["-D", "SHAPED"]')
        units = self.check(None, "1530 5 6\n")
        self.assertIn("frameworks", units)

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
        self.assertIn("frameworks", self.check(None, "1230 5 6\n"))
        self.assertGreater(len(self.build("force")[0]), 5)
        (self.tree / "ThirdParty/some-font/font.ttf").write_text("a third font\n")
        self.assertEqual(self.build()[0][-1], "nashi")
        self.assertEqual(self.build()[0], [])

    def later(self, unit):
        names = ["frameworks", "Symbols", "CoreImage", "QuartzCore", "UIKit"]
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
        self.assertEqual(self.build("1")[0], self.later("frameworks"))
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


if __name__ == "__main__":
    unittest.main()
