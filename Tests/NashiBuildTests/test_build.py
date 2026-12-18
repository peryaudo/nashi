# SPDX-License-Identifier: Apache-2.0
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
MANIFEST = """// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
let package = Package(
    name: "MinimalApp",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "MinimalApp")]
)
"""


class BuildTests(unittest.TestCase):
    def make_package(self, scratch, manifest=MANIFEST):
        package = Path(scratch) / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", package)
        (package / "Package.swift").write_text(manifest)
        return package

    def test_build_and_compiler_diagnostics(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            command = [REPOSITORY / "nashi", "build", package, "--json"]
            built = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(built.returncode, 0, built.stderr)
            paths = json.loads(built.stdout)
            executable = Path(paths["executable"])
            bundle = Path(paths["bundle"])
            self.assertEqual(executable, bundle / "MinimalApp")
            self.assertEqual((bundle / "Info.plist").read_bytes(),
                             (package / "Info.plist").read_bytes())
            linked = subprocess.run(["ldd", executable], capture_output=True, text=True)
            self.assertEqual(linked.returncode, 0, linked.stderr)
            libraries = dict(line.strip().split(" => ", 1) for line in linked.stdout.splitlines()
                             if " => " in line)
            self.assertIn("libUIKit.so", libraries)
            self.assertEqual(Path(libraries["libUIKit.so"].split(" (", 1)[0]).resolve(),
                             (REPOSITORY / ".build/nashi-target/UIKit/lib/libUIKit.so").resolve())
            run = subprocess.run([executable], capture_output=True, text=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "MinimalApp\n")

            source = package / "Sources/MinimalApp/main.swift"
            source.write_text("import UIKit\nlet count: Int = \"wrong\"\n")
            failed = subprocess.run(command, capture_output=True, text=True)
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            direct = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-module-name", "MinimalApp",
                 "-swift-version", "6", "-Onone", "-DSWIFT_PACKAGE", "-DDEBUG",
                 "-package-name", "minimal_app", *flags["swiftc_flags"], str(source), *flags["link_flags"],
                 "-o", str(Path(scratch) / "direct")],
                cwd=package, capture_output=True, text=True)
            self.assertNotEqual(direct.returncode, 0)
            self.assertEqual(failed.returncode, 3)
            self.assertEqual(failed.stderr, direct.stderr)
            self.assertEqual(failed.stdout, "")
            run = subprocess.run([executable], capture_output=True, text=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "MinimalApp\n")

    def test_manifest_compiler_failure_has_build_status(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch, MANIFEST + '\n#error("broken manifest")\n')
            failed = subprocess.run([REPOSITORY / "nashi", "build", package],
                                    capture_output=True, text=True)
            self.assertEqual(failed.returncode, 3, failed.stderr)
            self.assertEqual(failed.stdout, "")
            self.assertRegex(failed.stderr, r"Package\.swift:\d+:\d+: error: broken manifest")

    def test_swiftpm_compilation_conditions_and_package_access(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text('''import UIKit
package func configuration() -> String {
    #if DEBUG
    return "debug"
    #else
    return "release"
    #endif
}
#if SWIFT_PACKAGE
print("SwiftPM " + configuration())
#else
print("missing SWIFT_PACKAGE")
#endif
''')
            for configuration in ("debug", "release"):
                with self.subTest(configuration=configuration):
                    built = subprocess.run([REPOSITORY / "nashi", "build", package,
                                            "--configuration", configuration, "--json"],
                                           capture_output=True, text=True)
                    self.assertEqual(built.returncode, 0, built.stderr)
                    executable = json.loads(built.stdout)["executable"]
                    run = subprocess.run([executable], capture_output=True, text=True)
                    self.assertEqual(run.returncode, 0, run.stderr)
                    self.assertEqual(run.stdout, f"SwiftPM {configuration}\n")

            (package / "Package.swift").write_text(
                MANIFEST.replace('name: "MinimalApp")]', 'name: "MinimalApp", packageAccess: false)]'))
            failed = subprocess.run([REPOSITORY / "nashi", "build", package],
                                    capture_output=True, text=True)
            self.assertEqual(failed.returncode, 3, failed.stderr)
            self.assertEqual(failed.stdout, "")
            self.assertRegex(failed.stderr, r"main\.swift:\d+:\d+: error: .*package name")

    def test_manifest_swift_language_mode(self):
        cases = (
            (MANIFEST, "6"),
            (MANIFEST.replace("swift-tools-version: 6.0", "swift-tools-version: 5.9")
             .replace(".v18", ".v17"), "5"),
            (MANIFEST.replace('targets: [.executableTarget(name: "MinimalApp")]',
                              'targets: [.executableTarget(name: "MinimalApp")], swiftLanguageModes: [.v5]'), "5"),
            (MANIFEST.replace('targets: [.executableTarget(name: "MinimalApp")]',
                              'targets: [.executableTarget(name: "MinimalApp")], swiftLanguageModes: [.v6, .v5]'), "6"),
        )
        for manifest, expected in cases:
            with self.subTest(manifest=manifest), tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
                package = self.make_package(scratch, manifest)
                source = package / "Sources/MinimalApp/main.swift"
                source.write_text('''import UIKit
#if swift(>=6.0)
print("6")
#else
print("5")
#endif
''')
                built = subprocess.run([REPOSITORY / "nashi", "build", package, "--json"],
                                       capture_output=True, text=True)
                self.assertEqual(built.returncode, 0, built.stderr)
                executable = json.loads(built.stdout)["executable"]
                run = subprocess.run([executable], capture_output=True, text=True)
                self.assertEqual(run.returncode, 0, run.stderr)
                self.assertEqual(run.stdout, expected + "\n")

    def test_rejects_unsupported_settings_and_resources(self):
        cases = (
            ('swiftSettings: [.define("FEATURE")]', "build settings"),
            ('swiftSettings: [.unsafeFlags(["-D", "FEATURE"])]', "build settings"),
            ('swiftSettings: [.enableUpcomingFeature("ExistentialAny")]', "build settings"),
            ('swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]', "build settings"),
            ('swiftSettings: [.swiftLanguageMode(.v5)]', "build settings"),
            ('linkerSettings: [.linkedLibrary("m")]', "build settings"),
            ('resources: [.copy("Data.txt")]', "resources"),
            ('resources: [.process("Data.txt")]', "resources"),
        )
        for setting, reason in cases:
            with self.subTest(setting=setting), tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
                manifest = MANIFEST.replace('name: "MinimalApp")]', f'name: "MinimalApp", {setting})]')
                package = self.make_package(scratch, manifest)
                if reason == "resources":
                    (package / "Sources/MinimalApp/Data.txt").write_text("resource")
                built = subprocess.run([REPOSITORY / "nashi", "build", package],
                                       capture_output=True, text=True)
                self.assertEqual(built.returncode, 1, built.stderr)
                self.assertEqual(built.stdout, "")
                self.assertIn(f"nashi: app target MinimalApp has unsupported {reason}",
                              built.stderr.splitlines())

    def test_plist_requires_exactly_one_regular_file(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            plist = package / "Info.plist"
            original = plist.read_bytes()
            command = [REPOSITORY / "nashi", "build", package]

            def rejected(message):
                result = subprocess.run(command, capture_output=True, text=True)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertIn(message, result.stderr.splitlines())

            plist.unlink()
            for name in (".Info.plist", "info.plist"):
                (package / name).write_bytes(original)
            rejected("nashi: expected one Info.plist at the package root or in the app target")
            for kind in ("symlink", "directory", "fifo"):
                with self.subTest(kind=kind):
                    if kind == "symlink":
                        plist.symlink_to(package / "info.plist")
                    elif kind == "directory":
                        plist.mkdir()
                    else:
                        os.mkfifo(plist)
                    rejected(f"nashi: {plist} must be a regular file")
                    if kind == "directory":
                        plist.rmdir()
                    else:
                        plist.unlink()
            plist.write_bytes(original)
            target_plist = package / "Sources/MinimalApp/Info.plist"
            target_plist.write_bytes(original)
            rejected("nashi: expected one Info.plist at the package root or in the app target")

if __name__ == "__main__":
    unittest.main()
