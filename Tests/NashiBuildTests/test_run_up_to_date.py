# SPDX-License-Identifier: Apache-2.0
"""`nashi run` on a project path runs an app that is up to date (docs/spec/nashi/RunUpToDate.md)."""
import base64
import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import unittest

REPOSITORY = Path(__file__).resolve().parents[2]
HANG_LIMIT = 300

# Runs the command given after the log in this process, writing each program it starts to the log. With
# NASHI_TEST_EDIT, the named file is rewritten as the first compiler of the app is started.
WATCH = '''import json, os, runpy, sys
log, command = sys.argv[1], sys.argv[2]
edit = json.loads(os.environ.get("NASHI_TEST_EDIT", "null"))
def hook(event, arguments):
    if event != "subprocess.Popen":
        return
    program, words = str(arguments[0]), [str(word) for word in arguments[1]]
    with open(log, "a") as stream:
        stream.write(os.path.basename(program) + "\\n")
    if edit and "-module-name" in words and "-emit-object" not in words and not os.path.exists(log + ".edited"):
        open(log + ".edited", "w").close()
        with open(edit[0], "w") as stream:
            stream.write(edit[1])
sys.addaudithook(hook)
sys.argv = sys.argv[2:]
runpy.run_path(command, run_name="__main__")
'''

MANIFEST = '''// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "App",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "App", resources: [.process("pic.png")])],
    swiftLanguageModes: [.v6]
)
'''

SWIFTPM_MAIN = '''import UIKit
func label(_ value: Any) -> String { "one file" }
let picture = Bundle.main.path(forResource: "pic", ofType: "png")!
#if swift(>=6.0)
let build = "swift6"
#else
let build = "swift5"
#endif
print("line one", try! Data(contentsOf: URL(fileURLWithPath: picture)).count, build,
      Bundle.main.infoDictionary?["Flavor"] as! String, label(1))
'''

PROJECT_MAIN = '''import UIKit
import Greeting
func label(_ value: Any) -> String { "one file" }
let note = Bundle.main.path(forResource: "note", ofType: "txt")!
#if EXTRA
let build = "extra"
#else
let build = "plain"
#endif
print("line one", try! String(contentsOfFile: note, encoding: .utf8), build,
      Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String, greeting, label(1))
'''

ADDED_FILE = 'func label(_ value: Int) -> String { "two files" }\n'

PACKAGE = '''// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "Greeting", products: [.library(name: "Greeting", targets: ["Greeting"])],
                      targets: [.target(name: "Greeting")])
'''

PBXPROJ = '''// !$*UTF8*$!
{
    rootObject = project;
    objects = {
        project = { isa = PBXProject; mainGroup = root; buildConfigurationList = projectConfigs;
            targets = (app,); packageReferences = (package,); };
        root = { isa = PBXGroup; children = (sources,); sourceTree = "<group>"; };
        sources = { isa = PBXFileSystemSynchronizedRootGroup; path = Sources; sourceTree = "<group>"; };
        app = { isa = PBXNativeTarget; name = App; productType = "com.apple.product-type.application";
            buildConfigurationList = targetConfigs; buildPhases = ();
            fileSystemSynchronizedGroups = (sources,); packageProductDependencies = (product,); };
        package = { isa = XCLocalSwiftPackageReference; relativePath = Packages/Greeting; };
        product = { isa = XCSwiftPackageProductDependency; productName = Greeting; package = package; };
        projectConfigs = { isa = XCConfigurationList; buildConfigurations = (pd,); };
        targetConfigs = { isa = XCConfigurationList; buildConfigurations = (td,); };
        pd = { isa = XCBuildConfiguration; name = Debug; buildSettings = { SWIFT_VERSION = 5.0; }; };
        td = { isa = XCBuildConfiguration; name = Debug; buildSettings = {
            PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES;
            PRODUCT_BUNDLE_IDENTIFIER = org.nashi.app; MARKETING_VERSION = 1.0;
            CURRENT_PROJECT_VERSION = 1; }; };
    };
}
'''

DESCRIPTION = '''name: App
packages:
  Greeting:
    path: Packages/Greeting
targets:
  App:
    type: application
    platform: iOS
    sources: [Sources]
    dependencies:
      - package: Greeting
    settings:
      SWIFT_VERSION: 5.0
      GENERATE_INFOPLIST_FILE: YES
      PRODUCT_BUNDLE_IDENTIFIER: org.nashi.app
      MARKETING_VERSION: "1.0"
      CURRENT_PROJECT_VERSION: 1
'''

PIXEL = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")


def write(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(content if isinstance(content, bytes) else content.encode())


def replace(path, old, new):
    text = path.read_text()
    if text.count(old) != 1:
        raise AssertionError(f"{path}: expected one {old!r}")
    path.write_text(text.replace(old, new))


class RunUpToDateTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-uptodate-")
        self.addCleanup(scratch.cleanup)
        self.scratch = Path(scratch.name).resolve()
        self.package = self.scratch / "app"
        self.command = REPOSITORY / "nashi"
        self.watch = self.scratch / "watch.py"
        self.watch.write_text(WATCH)
        self.environment = dict(os.environ)

    def nashi(self, *args, edit=None):
        log = self.scratch / "programs"
        log.unlink(missing_ok=True)
        Path(str(log) + ".edited").unlink(missing_ok=True)
        environment = dict(self.environment)
        if edit:
            environment["NASHI_TEST_EDIT"] = json.dumps([str(edit[0]), edit[1]])
        result = subprocess.run([sys.executable, self.watch, log, self.command, *args], cwd=self.scratch,
                                env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.programs = log.read_text().split() if log.exists() else []
        return result

    def run_app(self, *, built, edit=None):
        """What the app of the project printed, after checking whether a build ran for it."""
        result = self.nashi("run", str(self.package), "--wait", "--json", edit=edit)
        self.assertEqual(result.returncode, 0, result.stderr)
        session = json.loads(result.stdout)["session"]
        if built:
            self.assertIn("swiftc", self.programs)
        else:
            # The app is the only program started: no compiler and no SwiftPM.
            self.assertEqual(self.programs, ["App"])
        return (self.scratch / ".nashi/sessions" / session / "output.log").read_text()

    def assert_new_app(self, expected, edit=None):
        self.assertEqual(self.run_app(built=True, edit=edit), expected + "\n")
        self.assertEqual(self.run_app(built=False), expected + "\n")

    def assert_broken_build(self, source):
        original = source.read_text()
        sessions = set((self.scratch / ".nashi/sessions").iterdir())
        source.write_text(original + '#error("broken on purpose")\n')
        for attempt in range(2):
            with self.subTest(attempt=attempt):
                result = self.nashi("run", str(self.package), "--json")
                self.assertEqual(result.returncode, 3, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertRegex(result.stderr, r"main\.swift:\d+:\d+: error: broken on purpose")
                self.assertIn("swiftc", self.programs)
                self.assertNotIn("App", self.programs)
                self.assertEqual(set((self.scratch / ".nashi/sessions").iterdir()), sessions)
        source.write_text(original)

    def make_swiftpm(self):
        write(self.package / "Package.swift", MANIFEST)
        write(self.package / "Sources/App/main.swift", SWIFTPM_MAIN)
        write(self.package / "Sources/App/pic.png", PIXEL)
        write(self.package / "Info.plist", plistlib.dumps(
            {"CFBundleExecutable": "App", "CFBundleIdentifier": "org.nashi.app", "Flavor": "sweet"}))

    def make_project(self, description):
        if description == "xcodeproj":
            write(self.package / "App.xcodeproj/project.pbxproj", PBXPROJ)
        else:
            write(self.package / "project.yml", DESCRIPTION)
        write(self.package / "Sources/main.swift", PROJECT_MAIN)
        write(self.package / "Sources/note.txt", "first note")
        write(self.package / "Packages/Greeting/Package.swift", PACKAGE)
        write(self.package / "Packages/Greeting/Sources/Greeting/Greeting.swift",
              'public let greeting = "hello"\n')

    def test_a_swiftpm_package_is_built_again_after_each_change(self):
        self.make_swiftpm()
        size = len(PIXEL)
        self.assert_new_app(f"line one {size} swift6 sweet one file")
        source = self.package / "Sources/App/main.swift"
        replace(source, '"line one"', '"line two"')
        self.assert_new_app(f"line two {size} swift6 sweet one file")
        with (self.package / "Sources/App/pic.png").open("ab") as stream:
            stream.write(b"tail")
        self.assert_new_app(f"line two {size + 4} swift6 sweet one file")
        replace(self.package / "Package.swift", "[.v6]", "[.v5]")
        self.assert_new_app(f"line two {size + 4} swift5 sweet one file")
        added = self.package / "Sources/App/Added.swift"
        added.write_text(ADDED_FILE)
        self.assert_new_app(f"line two {size + 4} swift5 sweet two files")
        added.unlink()
        self.assert_new_app(f"line two {size + 4} swift5 sweet one file")
        replace(self.package / "Info.plist", "sweet", "tart")
        self.assert_new_app(f"line two {size + 4} swift5 tart one file")
        self.assert_broken_build(source)
        self.assert_new_app(f"line two {size + 4} swift5 tart one file")

    def check_project(self, description, change_build):
        self.make_project(description)
        self.assert_new_app("line one first note plain 1.0 hello one file")
        source = self.package / "Sources/main.swift"
        replace(source, '"line one"', '"line two"')
        self.assert_new_app("line two first note plain 1.0 hello one file")
        (self.package / "Sources/note.txt").write_text("second note")
        self.assert_new_app("line two second note plain 1.0 hello one file")
        change_build()
        self.assert_new_app("line two second note extra 1.0 hello one file")
        added = self.package / "Sources/Added.swift"
        added.write_text(ADDED_FILE)
        self.assert_new_app("line two second note extra 1.0 hello two files")
        added.unlink()
        self.assert_new_app("line two second note extra 1.0 hello one file")
        replace(self.package / "Packages/Greeting/Sources/Greeting/Greeting.swift", "hello", "goodbye")
        self.assert_new_app("line two second note extra 1.0 goodbye one file")
        (self.package / "Packages/Greeting/Sources/Greeting/More.swift").write_text("#error(\"more\")\n")
        failed = self.nashi("run", str(self.package))
        self.assertEqual(failed.returncode, 3, failed.stderr)
        self.assertIn("error: more", failed.stderr)
        (self.package / "Packages/Greeting/Sources/Greeting/More.swift").unlink()
        # The package is as the published build read it again, so nothing is built.
        self.assertEqual(self.run_app(built=False), "line two second note extra 1.0 goodbye one file\n")
        self.assert_broken_build(source)
        self.assert_new_app("line two second note extra 1.0 goodbye one file")

    def test_an_xcode_project_is_built_again_after_each_change(self):
        self.check_project("xcodeproj", lambda: replace(
            self.package / "App.xcodeproj/project.pbxproj", "CURRENT_PROJECT_VERSION = 1;",
            "CURRENT_PROJECT_VERSION = 1; SWIFT_ACTIVE_COMPILATION_CONDITIONS = EXTRA;"))

    def test_a_project_description_is_built_again_after_each_change(self):
        self.check_project("yml", lambda: replace(
            self.package / "project.yml", "      SWIFT_VERSION: 5.0\n",
            "      SWIFT_VERSION: 5.0\n      SWIFT_ACTIVE_COMPILATION_CONDITIONS: EXTRA\n"))

    def test_included_descriptions_configuration_files_and_variables_are_inputs(self):
        self.make_project("yml")
        replace(self.package / "project.yml", "name: App\n", "name: App\ninclude: [more.yml]\n")
        replace(self.package / "project.yml", "    sources: [Sources]\n",
                "    sources: [Sources]\n    configFiles: {Debug: app.xcconfig}\n")
        write(self.package / "more.yml", "settings:\n  MARKETING_UNUSED: ${NASHI_TEST_VALUE}\n")
        write(self.package / "app.xcconfig", '#include? "local.xcconfig"\n')
        self.environment["NASHI_TEST_VALUE"] = "one"
        self.assert_new_app("line one first note plain 1.0 hello one file")
        write(self.package / "local.xcconfig", "SWIFT_ACTIVE_COMPILATION_CONDITIONS = EXTRA\n")
        self.assert_new_app("line one first note extra 1.0 hello one file")
        write(self.package / "more.yml", "settings:\n  MARKETING_UNUSED: ${NASHI_TEST_VALUE}!\n")
        self.assert_new_app("line one first note extra 1.0 hello one file")
        self.environment["NASHI_TEST_VALUE"] = "two"
        self.assert_new_app("line one first note extra 1.0 hello one file")

    def test_a_copied_folder_counts_its_hidden_files(self):
        self.make_project("yml")
        replace(self.package / "project.yml", "    sources: [Sources]\n",
                "    sources:\n      - Sources\n      - {path: Folder, type: folder}\n")
        write(self.package / "Folder/.hidden", "one")
        self.assert_new_app("line one first note plain 1.0 hello one file")
        write(self.package / "Folder/.hidden", "three")
        self.assert_new_app("line one first note plain 1.0 hello one file")
        # A hidden file that no build reads is no change.
        write(self.package / "Sources/.main.swift.swp", "editor")
        self.assertEqual(self.run_app(built=False), "line one first note plain 1.0 hello one file\n")

    def test_the_record_decides_and_an_installed_app_runs_as_it_is(self):
        self.make_swiftpm()
        size = len(PIXEL)
        first = f"line one {size} swift6 sweet one file"
        built = self.nashi("build", str(self.package), "--configuration", "release", "--json")
        self.assertEqual(built.returncode, 0, built.stderr)
        executable = Path(json.loads(built.stdout)["executable"])
        self.assertEqual(self.run_app(built=False), first + "\n")
        record = self.package / ".build/nashi/release/App.inputs.json"

        record.unlink()  # A build without a record is out of date.
        self.assert_new_app(first)
        self.assertTrue(record.is_file())

        source = self.package / "Sources/App/main.swift"
        replace(source, '"line one"', '"line two"')
        installed = self.scratch / "installed"
        shutil.copytree(executable.parent, installed)
        self.assertEqual(self.nashi("install", "fixed", str(installed / "App")).returncode, 0)
        result = self.nashi("run", "fixed", "--wait")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.programs, ["App"])
        session = result.stdout.strip()
        self.assertEqual((self.scratch / ".nashi/sessions" / session / "output.log").read_text(), first + "\n")

        second = f"line two {size} swift6 sweet one file"
        self.assert_new_app(second)
        # The configuration last published is the one built.
        self.assertEqual((self.package / ".build/nashi/latest").readlink(), Path("release/App.app/App"))

        # A build that SwiftPM or nashi itself refuses has the same status as a compiler's error.
        plist = self.package / "Info.plist"
        saved = plist.read_bytes()
        plist.unlink()
        result = self.nashi("run", str(self.package), "--json")
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertEqual(result.stdout, "")
        self.assertIn("expected one Info.plist", json.loads(result.stderr)["error"]["message"])
        plist.write_bytes(saved)
        self.assert_new_app(second)

        saved = record.read_text()
        for name, content in (("truncated", saved[:-2]), ("no inputs", '{"version": 1, "inputs": []}'),
                              ("twice", json.dumps({"version": 1, "inputs": json.loads(saved)["inputs"][:1] * 2})),
                              ("unknown kind", '{"version": 1, "inputs": [["other", "x", null]]}')):
            with self.subTest(name=name):
                record.write_text(content)
                result = self.nashi("run", str(self.package))
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn(f"{record}: malformed build input record", result.stderr)
                self.assertEqual(self.programs, [])
        record.unlink()
        record.symlink_to(source)
        result = self.nashi("run", str(self.package))
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn(f"{record} must be a regular file", result.stderr)

    def assert_malformed_plist_fails_the_build(self, plist):
        original = plist.read_text()
        sessions = set((self.scratch / ".nashi/sessions").iterdir())
        for name, content in (("mismatched tag", "<plist><dict><key>a</dict></plist>"),
                              ("bad date", "<plist><date>yesterday</date></plist>")):
            with self.subTest(name=name):
                plist.write_text(content)
                for command in (["run", str(self.package)], ["run", str(self.package), "--json"]):
                    result = self.nashi(*command)
                    self.assertEqual(result.returncode, 3, result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn(f"{plist}: malformed property list: ", result.stderr)
                    self.assertNotIn("Traceback", result.stderr)
                    self.assertNotIn("App", self.programs)
                self.assertEqual(set((self.scratch / ".nashi/sessions").iterdir()), sessions)
        plist.write_text(original)

    def test_a_malformed_property_list_of_a_package_fails_the_build(self):
        self.make_swiftpm()
        output = f"line one {len(PIXEL)} swift6 sweet one file"
        self.assert_new_app(output)
        self.assert_malformed_plist_fails_the_build(self.package / "Info.plist")
        self.assert_new_app(output)

    def test_a_wrongly_shaped_asset_catalog_of_a_package_fails_the_build(self):
        self.make_swiftpm()
        self.assert_new_app(f"line one {len(PIXEL)} swift6 sweet one file")
        replace(self.package / "Package.swift", '.process("pic.png")',
                '.process("pic.png"), .process("Media.xcassets")')
        write(self.package / "Sources/App/Media.xcassets/Contents.json", '{"info": 5}')
        result = self.nashi("run", str(self.package))
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertEqual(result.stdout, "")
        self.assertNotIn("Traceback", result.stderr)
        self.assertNotIn("App", self.programs)

    def test_a_malformed_property_list_of_a_project_fails_the_build(self):
        self.make_project("xcodeproj")
        replace(self.package / "App.xcodeproj/project.pbxproj", "CURRENT_PROJECT_VERSION = 1;",
                "CURRENT_PROJECT_VERSION = 1; INFOPLIST_FILE = Info.plist;")
        write(self.package / "Info.plist", plistlib.dumps({}))
        output = "line one first note plain 1.0 hello one file"
        self.assert_new_app(output)
        self.assert_malformed_plist_fails_the_build(self.package / "Info.plist")
        self.assert_new_app(output)

    def test_an_edit_made_during_a_build_is_a_change(self):
        self.make_swiftpm()
        size = len(PIXEL)
        source = self.package / "Sources/App/main.swift"
        edited = SWIFTPM_MAIN.replace('"line one"', '"line two"')
        second = f"line two {size} swift6 sweet one file\n"
        self.assertEqual(self.run_app(built=True, edit=(source, edited)), second)
        self.assertEqual(self.run_app(built=True), second)
        self.assertEqual(self.run_app(built=False), second)

    def test_a_change_of_the_nashi_it_is_built_against_is_a_change(self):
        root = self.scratch / "nashi-copy"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        root.mkdir()
        shutil.copy2(REPOSITORY / "nashi", root / "nashi")
        shutil.copy2(REPOSITORY / "nashi_notifications.py", root / "nashi_notifications.py")
        for fonts in ("liberation-fonts", "biz-udgothic", "m-plus-rounded-1c"):
            shutil.copytree(REPOSITORY / "ThirdParty" / fonts, root / "ThirdParty" / fonts)
        compiler = root / "swiftc"
        compiler.write_text(f'#!/bin/sh\nexec "{flags["swiftc"]}" "$@"\n')
        compiler.chmod(0o755)
        modules = root / "modules"
        modules.mkdir()
        flags["swiftc"] = str(compiler)
        flags["swiftc_flags"] += ["-I", str(modules)]
        write(root / ".build/nashi-target/flags.json", json.dumps(flags))
        self.command = root / "nashi"
        self.make_swiftpm()
        output = f"line one {len(PIXEL)} swift6 sweet one file"
        self.assert_new_app(output)

        def append(path, text):
            with path.open("a") as stream:
                stream.write(text)

        for name, change in (
                ("the command", lambda: append(root / "nashi", "# changed\n")),
                ("the compiler", lambda: append(compiler, "# changed\n")),
                ("the target's flags", lambda: append(root / ".build/nashi-target/flags.json", "\n")),
                ("a module added", lambda: (modules / "New.swiftmodule").write_text("new")),
                ("a module removed", lambda: (modules / "New.swiftmodule").unlink()),
                ("a default font", lambda: append(root / "ThirdParty/biz-udgothic/LICENSE.txt", "\n")),
                ("a named font", lambda: append(root / "ThirdParty/m-plus-rounded-1c/LICENSE.txt", "\n"))):
            with self.subTest(name=name):
                change()
                self.assert_new_app(output)


if __name__ == "__main__":
    unittest.main()
