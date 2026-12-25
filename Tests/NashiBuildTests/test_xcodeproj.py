# SPDX-License-Identifier: Apache-2.0
import json
import os
import plistlib
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT


REPOSITORY = Path(__file__).resolve().parents[2]
PROJECT = '''// !$*UTF8*$!
{
    rootObject = project;
    objects = {
        project = { isa = PBXProject; mainGroup = root;
            buildConfigurationList = projectConfigs; targets = (app,);
            packageReferences = (package,); };
        root = { isa = PBXGroup; children = (group, resource); sourceTree = "<group>"; };
        group = { isa = PBXGroup; path = "Source Files"; children = (swift,); sourceTree = "<group>"; };
        swift = { isa = PBXFileReference; path = main.swift; sourceTree = "<group>"; };
        resource = { isa = PBXFileReference; path = Data.txt; sourceTree = SOURCE_ROOT; };
        app = { isa = PBXNativeTarget; name = Demo; productType = "com.apple.product-type.application";
            buildConfigurationList = targetConfigs; buildPhases = (sources, resources);
            packageProductDependencies = (product,); };
        sources = { isa = PBXSourcesBuildPhase; files = (sourceBuild,); };
        resources = { isa = PBXResourcesBuildPhase; files = (resourceBuild,); };
        sourceBuild = { isa = PBXBuildFile; fileRef = swift; settings = { COMPILER_FLAGS = "-D FEATURE"; }; };
        resourceBuild = { isa = PBXBuildFile; fileRef = resource; settings = { ATTRIBUTES = (OnDemandResource,); }; };
        projectConfigs = { isa = XCConfigurationList; buildConfigurations = (pd, pr); };
        targetConfigs = { isa = XCConfigurationList; buildConfigurations = (td, tr); };
        pd = { isa = XCBuildConfiguration; name = Debug; buildSettings = { SWIFT_VERSION = 5.0; OTHER = debug; }; };
        pr = { isa = XCBuildConfiguration; name = Release; buildSettings = { SWIFT_VERSION = 5.0; OTHER = release; }; };
        td = { isa = XCBuildConfiguration; name = Debug; buildSettings = { OTHER = target; CUSTOM = (one, "two words"); }; };
        tr = { isa = XCBuildConfiguration; name = Release; buildSettings = { SWIFT_VERSION = 6.0; }; };
        package = { isa = XCRemoteSwiftPackageReference; repositoryURL = "https://example.org/pkg";
            requirement = { kind = exactVersion; version = 1.2.3; }; };
        product = { isa = XCSwiftPackageProductDependency; productName = Library; package = package; };
    };
}
'''


class PinnedAppPackageTests(unittest.TestCase):
    """A remote package of a pinned app is built from apps/<name>/packages/, wherever in the clone
    apps/PINS.json says the project is. The repository is one of the test's own, with a copy of nashi."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name).resolve()
        shutil.copy2(REPOSITORY / "nashi", self.root / "nashi")
        shutil.copy2(REPOSITORY / "nashi_notifications.py", self.root / "nashi_notifications.py")
        (self.root / ".build/nashi-target").mkdir(parents=True)
        shutil.copy(REPOSITORY / ".build/nashi-target/flags.json", self.root / ".build/nashi-target")
        # A build stages the default fonts from beside the command.
        for fonts in ("liberation-fonts", "biz-udgothic", "m-plus-rounded-1c"):
            shutil.copytree(REPOSITORY / "ThirdParty" / fonts, self.root / "ThirdParty" / fonts)
        package = self.root / "apps/demo/packages/pkg"
        self.write(package / "Package.swift", '// swift-tools-version: 6.0\nimport PackageDescription\n'
                   'let package = Package(name: "pkg", products: [.library(name: "Library", targets: ["Library"])],\n'
                   '                      targets: [.target(name: "Library")])\n')
        self.write(package / "Sources/Library/Library.swift", 'public let greeting = "from the pinned package"\n')
        self.write(package / ".gitignore", ".build/\n")
        git = ["git", "-C", str(package), "-c", "user.name=t", "-c", "user.email=t@example.invalid",
               "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false"]
        for arguments in (["init", "--quiet"], ["add", "."], ["commit", "--quiet", "-m", "pkg"]):
            subprocess.run([*git, *arguments], check=True, capture_output=True, timeout=HANG_LIMIT)
        self.commit = subprocess.check_output([*git, "rev-parse", "HEAD"], text=True, timeout=HANG_LIMIT).strip()

    def write(self, path, text):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def app(self, relative, stated):
        """The app at `relative` of the clone, with `stated` as its project_directory."""
        entry = {"name": "demo", "packages": [{"name": "pkg", "url": "https://example.org/pkg",
                                               "commit": self.commit}]}
        if stated is not None:
            entry["project_directory"] = stated
        self.write(self.root / "apps/PINS.json", json.dumps({"schema": 1, "apps": [entry]}))
        directory = self.root / "apps/demo/src" / relative
        generated = ('PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES; SWIFT_VERSION = 5.0; '
                     'PRODUCT_BUNDLE_IDENTIFIER = org.example.demo; MARKETING_VERSION = 1.0; '
                     'CURRENT_PROJECT_VERSION = 1;')
        self.write(directory / "Demo.xcodeproj/project.pbxproj",
                   PROJECT.replace('buildPhases = (sources, resources);', 'buildPhases = (sources);')
                   .replace('settings = { COMPILER_FLAGS = "-D FEATURE"; };', '')
                   .replace('OTHER = target; CUSTOM = (one, "two words");', generated)
                   .replace('SWIFT_VERSION = 6.0;', generated))
        self.write(directory / "Source Files/main.swift", "import Library\nprint(greeting)\n")
        return subprocess.run([self.root / "nashi", "build", directory, "--json"], capture_output=True,
                              text=True, timeout=HANG_LIMIT)

    def test_the_package_of_an_app_in_a_subdirectory_or_at_the_top_is_built(self):
        for relative, stated in (("ios/app", "ios/app"), ("", None)):
            with self.subTest(relative=relative):
                result = self.app(relative, stated)
                self.assertEqual(result.returncode, 0, result.stderr)
                executable = json.loads(result.stdout)["executable"]
                self.assertEqual(subprocess.check_output([executable], text=True, timeout=HANG_LIMIT),
                                 "from the pinned package\n")

    def test_a_directory_that_the_pins_do_not_name_is_no_pinned_app(self):
        outside = self.root / "outside"
        outside.mkdir()
        for relative, stated in (("ios", None), ("ios", "other"), ("ios", "../src/absent")):
            with self.subTest(relative=relative, stated=stated):
                result = self.app(relative, stated)
                self.assertEqual(result.returncode, 1, result.stdout)
                self.assertIn("remote package dependencies require a pinned app checkout", result.stderr)


class XcodeProjectTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.project = self.root / "Demo.xcodeproj"
        self.project.mkdir()
        self.file = self.project / "project.pbxproj"
        self.file.write_text(PROJECT)
        (self.root / "Source Files").mkdir()
        (self.root / "Source Files/main.swift").touch()
        (self.root / "Data.txt").touch()

    def build(self, project, *args, status=0):
        result = subprocess.run([REPOSITORY / "nashi", "build", project, "--json", *args],
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, status, result.stderr)
        if status:
            self.assertEqual(result.stdout, "")
            return json.loads(result.stderr)["error"]["message"]
        return json.loads(result.stdout)

    def test_directory_build_selects_application_target(self):
        generated = ('PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES; '
                     'PRODUCT_BUNDLE_IDENTIFIER = org.example.demo; MARKETING_VERSION = 1.0; '
                     'CURRENT_PROJECT_VERSION = 1; '
                     'INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES; '
                     'INFOPLIST_KEY_UILaunchScreen_Generation = YES;')
        self.file.write_text(PROJECT.replace('packageProductDependencies = (product,);', '')
                             .replace('buildPhases = (sources, resources);', 'buildPhases = (sources);')
                             .replace('settings = { COMPILER_FLAGS = "-D FEATURE"; };', '')
                             .replace('OTHER = target; CUSTOM = (one, "two words");', generated)
                             .replace('SWIFT_VERSION = 6.0;', 'SWIFT_VERSION = 6.0; ' + generated))
        (self.root / "Source Files/main.swift").write_text('print("application target")\n')
        for configuration in ("debug", "release"):
            with self.subTest(configuration=configuration):
                result = subprocess.run([REPOSITORY / "nashi", "build", self.root, "--json",
                                         "--configuration", configuration],
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                executable = Path(json.loads(result.stdout)["executable"])
                self.assertEqual(executable, self.root / f".build/nashi/{configuration}/Demo.app/Demo")
                self.assertEqual(subprocess.check_output([executable], text=True, timeout=HANG_LIMIT), "application target\n")
                info = plistlib.loads((executable.parent / "Info.plist").read_bytes())
                self.assertEqual(info["UIApplicationSceneManifest"], {})
                self.assertIn("unsupported generated Info.plist setting INFOPLIST_KEY_UILaunchScreen_Generation",
                              result.stderr)

    def test_directory_build_expands_explicit_info_plist(self):
        settings = ('PRODUCT_NAME = "$(TARGET_NAME)"; INFOPLIST_FILE = "$(SRCROOT)/App Info.plist"; '
                    'PRODUCT_BUNDLE_IDENTIFIER = "$(ORG).demo"; ORG = org.example;')
        self.file.write_text(PROJECT.replace('packageProductDependencies = (product,);', '')
                             .replace('buildPhases = (sources, resources);', 'buildPhases = (sources);')
                             .replace('settings = { COMPILER_FLAGS = "-D FEATURE"; };', '')
                             .replace('OTHER = target; CUSTOM = (one, "two words");', settings))
        (self.root / "Source Files/main.swift").write_text('print("application target")\n')
        path = self.root / "App Info.plist"
        info = {"CFBundleExecutable": "$(EXECUTABLE_NAME)",
                "CFBundleIdentifier": "$(PRODUCT_BUNDLE_IDENTIFIER)",
                "CFBundleName": "${PRODUCT_NAME}", "CFBundlePackageType": "APPL",
                "CFBundleShortVersionString": "2.3", "CFBundleVersion": "45",
                "Custom": [True, 7, {"Name": "App $(TARGET_NAME)"}]}
        path.write_bytes(plistlib.dumps(info))
        result = self.build(self.root)
        executable = Path(result["executable"])
        self.assertEqual(subprocess.check_output([executable], text=True, timeout=HANG_LIMIT), "application target\n")
        self.assertEqual(plistlib.loads((executable.parent / "Info.plist").read_bytes()),
                         {**info, "CFBundleExecutable": "Demo", "CFBundleIdentifier": "org.example.demo",
                          "CFBundleName": "Demo", "Custom": [True, 7, {"Name": "App Demo"}]})
        self.assertEqual(plistlib.loads(path.read_bytes()), info)

        path.write_bytes(plistlib.dumps({**info, "Custom": "$(UNDEFINED_SETTING)"}))
        self.assertIn("undefined build setting UNDEFINED_SETTING", self.build(self.root, status=1))
        self.assertTrue(executable.is_file())
        path.write_bytes(plistlib.dumps(info))
        self.file.write_text(self.file.read_text().replace("ORG = org.example;", 'ORG = "$(ORG)";'))
        self.assertIn("cyclic build setting ORG", self.build(self.root, status=1))
        self.assertTrue(executable.is_file())

        path.unlink()
        self.file.write_text(self.file.read_text().replace('ORG = "$(ORG)";', 'ORG = org.example;'))
        (self.root / ".App Info.plist").write_bytes(plistlib.dumps(info))
        (self.root / "app info.plist").write_bytes(plistlib.dumps(info))
        self.assertIn("App Info.plist", self.build(self.root, status=1))
        for kind in ("directory", "symlink", "fifo"):
            with self.subTest(kind=kind):
                if kind == "directory":
                    path.mkdir()
                elif kind == "symlink":
                    path.symlink_to(self.root / ".App Info.plist")
                else:
                    os.mkfifo(path)
                self.assertIn("must be a regular file", self.build(self.root, status=1))
                if kind == "directory":
                    path.rmdir()
                else:
                    path.unlink()
        path.write_bytes(b"not a plist")
        self.assertIn("Invalid file", self.build(self.root, status=1))
        path.write_bytes(plistlib.dumps(["not a dictionary"]))
        self.assertIn("expected an Info.plist dictionary", self.build(self.root, status=1))
        path.write_bytes(plistlib.dumps(info).replace(b"</dict>\n</plist>",
                                                     b"<key>CFBundleName</key><string>Duplicate</string></dict>\n</plist>"))
        self.assertIn("duplicate property list key CFBundleName", self.build(self.root, status=1))

    def test_directory_build_merges_generated_and_explicit_info_plist(self):
        settings = ('PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES; '
                    'INFOPLIST_FILE = Info.plist; PRODUCT_BUNDLE_IDENTIFIER = org.example.demo; '
                    'MARKETING_VERSION = 2.3; CURRENT_PROJECT_VERSION = 45; '
                    'INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;')
        project = (PROJECT.replace('packageProductDependencies = (product,);', '')
                   .replace('buildPhases = (sources, resources);', 'buildPhases = (sources);')
                   .replace('settings = { COMPILER_FLAGS = "-D FEATURE"; };', '')
                   .replace('OTHER = target; CUSTOM = (one, "two words");', settings))
        self.file.write_text(project)
        (self.root / "Source Files/main.swift").write_text('print("application target")\n')
        path = self.root / "Info.plist"
        path.write_bytes(plistlib.dumps({"Custom": [True, "$(PRODUCT_NAME)"]}))
        executable = Path(self.build(self.root)["executable"])
        expected = {"CFBundleExecutable": "Demo", "CFBundleIdentifier": "org.example.demo",
                    "CFBundleName": "Demo", "CFBundlePackageType": "APPL",
                    "CFBundleShortVersionString": "2.3", "CFBundleVersion": "45",
                    "Custom": [True, "Demo"], "UIApplicationSceneManifest": {}}
        self.assertEqual(plistlib.loads((executable.parent / "Info.plist").read_bytes()), expected)

        self.file.write_text(project.replace('MARKETING_VERSION = 2.3; CURRENT_PROJECT_VERSION = 45;', ''))
        path.write_bytes(plistlib.dumps({"Custom": [True, "$(PRODUCT_NAME)"],
                                         "CFBundleShortVersionString": "3.4", "CFBundleVersion": "56"}))
        self.build(self.root)
        self.assertEqual(plistlib.loads((executable.parent / "Info.plist").read_bytes()),
                         {**expected, "CFBundleShortVersionString": "3.4", "CFBundleVersion": "56"})

    def test_directory_build_inherits_compilation_conditions(self):
        settings = ('PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES; '
                    'PRODUCT_BUNDLE_IDENTIFIER = org.example.demo; MARKETING_VERSION = 1.0; '
                    'CURRENT_PROJECT_VERSION = 1;')
        project = (PROJECT.replace('packageProductDependencies = (product,);', '')
                   .replace('buildPhases = (sources, resources);', 'buildPhases = (sources);')
                   .replace('settings = { COMPILER_FLAGS = "-D FEATURE"; };', '')
                   .replace('OTHER = debug;', 'SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";')
                   .replace('OTHER = release;', 'SWIFT_ACTIVE_COMPILATION_CONDITIONS = RELEASE;')
                   .replace('OTHER = target; CUSTOM = (one, "two words");', settings +
                            ' SWIFT_ACTIVE_COMPILATION_CONDITIONS = "$(inherited) $(MY_FLAGS)"; MY_FLAGS = FEATURE;')
                   .replace('SWIFT_VERSION = 6.0;', 'SWIFT_VERSION = 6.0; ' + settings +
                            ' SWIFT_ACTIVE_COMPILATION_CONDITIONS = FEATURE;'))
        self.file.write_text(project)
        (self.root / "Source Files/main.swift").write_text('''
#if DEBUG
print("debug")
#endif
#if RELEASE
print("release")
#endif
#if FEATURE
print("feature")
#endif
''')
        debug = Path(self.build(self.root)["executable"])
        release = Path(self.build(self.root, "--configuration", "release")["executable"])
        self.assertEqual(subprocess.check_output([debug], text=True), "debug\nfeature\n")
        self.assertEqual(subprocess.check_output([release], text=True), "feature\n")
        self.file.write_text(project.replace('$(MY_FLAGS)', '$(MISSING_FLAGS)'))
        self.assertIn("undefined build setting MISSING_FLAGS", self.build(self.root, status=1))
        self.assertEqual(subprocess.check_output([debug], text=True), "debug\nfeature\n")

    def test_explicit_phases_and_configurations(self):
        debug = self.build(self.project, "--plan")
        release = self.build(self.project, "--configuration", "release")
        self.assertEqual(debug["configuration"], "Debug")
        self.assertEqual(release["configuration"], "Release")
        self.assertEqual(debug["project_build_settings"], {"SWIFT_VERSION": "5.0", "OTHER": "debug"})
        target, = debug["targets"]
        self.assertEqual(target["name"], "Demo")
        self.assertEqual(target["sources"], ["Source Files/main.swift"])
        self.assertEqual(target["resources"], ["Data.txt"])
        self.assertEqual(target["build_settings"], {"SWIFT_VERSION": "5.0", "OTHER": "target",
                                                   "CUSTOM": ["one", "two words"]})
        expected_file_settings = [
            {"path": "Source Files/main.swift", "phase": "PBXSourcesBuildPhase",
             "settings": {"COMPILER_FLAGS": "-D FEATURE"}},
            {"path": "Data.txt", "phase": "PBXResourcesBuildPhase",
             "settings": {"ATTRIBUTES": ["OnDemandResource"]}},
        ]
        self.assertEqual(target["file_build_settings"], expected_file_settings)
        self.assertEqual(release["targets"][0]["file_build_settings"], expected_file_settings)
        self.assertEqual(release["targets"][0]["build_settings"], {"SWIFT_VERSION": "6.0", "OTHER": "release"})
        self.assertEqual(target["package_dependencies"], [{"product": "Library",
                          "repository": "https://example.org/pkg", "requirement": {"kind": "exactVersion", "version": "1.2.3"}}])

    def test_local_package_products_with_and_without_reference(self):
        project = PROJECT.replace(
            'isa = XCRemoteSwiftPackageReference; repositoryURL = "https://example.org/pkg";\n'
            '            requirement = { kind = exactVersion; version = 1.2.3; };',
            'isa = XCLocalSwiftPackageReference; relativePath = "Packages/Library";')
        self.file.write_text(project)
        plan = self.build(self.project)
        self.assertEqual(plan["package_dependencies"], [{"path": "Packages/Library"}])
        self.assertEqual(plan["targets"][0]["package_dependencies"],
                         [{"product": "Library", "path": "Packages/Library"}])
        self.file.write_text(project.replace("productName = Library; package = package;", "productName = Library;"))
        plan = self.build(self.project)
        self.assertEqual(plan["package_dependencies"], [{"path": "Packages/Library"}])
        self.assertEqual(plan["targets"][0]["package_dependencies"], [{"product": "Library"}])

    def test_localized_variant_group_resources(self):
        project = PROJECT.replace(
            'resource = { isa = PBXFileReference; path = Data.txt; sourceTree = SOURCE_ROOT; };',
            '''resource = { isa = PBXVariantGroup; name = Localizable.strings;
                children = (en, fr); sourceTree = "<group>"; };
            en = { isa = PBXFileReference; name = en; path = en.lproj/Localizable.strings; sourceTree = "<group>"; };
            fr = { isa = PBXFileReference; name = fr; path = fr.lproj/Localizable.strings; sourceTree = "<group>"; };''')
        self.file.write_text(project)
        localized = ["en.lproj/Localizable.strings", "fr.lproj/Localizable.strings"]
        for name in localized:
            path = self.root / name
            path.parent.mkdir()
            path.touch()
        target = self.build(self.project)["targets"][0]
        self.assertEqual(target["resources"], localized)
        self.assertEqual(target["file_build_settings"][1:], [
            {"path": name, "phase": "PBXResourcesBuildPhase", "settings": {"ATTRIBUTES": ["OnDemandResource"]}}
            for name in localized])
        (self.root / localized[0]).unlink()
        self.assertIn(localized[0], self.build(self.project, status=1))

    def test_framework_phase_settings_keep_unresolved_references(self):
        project = PROJECT.replace("buildPhases = (sources, resources);", "buildPhases = (sources, resources, frameworks);")
        project = project.replace("        sourceBuild = {", """        frameworks = { isa = PBXFrameworksBuildPhase; files = (sdkBuild, productBuild); };
        sdk = { isa = PBXFileReference; path = System/Library/Frameworks/Example.framework; sourceTree = SDKROOT; };
        sdkBuild = { isa = PBXBuildFile; fileRef = sdk; settings = { ATTRIBUTES = (Weak,); }; };
        productBuild = { isa = PBXBuildFile; productRef = product; settings = { ATTRIBUTES = (Weak,); }; };
        sourceBuild = {""")
        self.file.write_text(project)
        target = self.build(self.project)["targets"][0]
        self.assertEqual(target["file_build_settings"][2:], [
            {"phase": "PBXFrameworksBuildPhase", "path": "System/Library/Frameworks/Example.framework",
             "source_tree": "SDKROOT", "settings": {"ATTRIBUTES": ["Weak"]}},
            {"phase": "PBXFrameworksBuildPhase", "package_product": target["package_dependencies"][0],
             "settings": {"ATTRIBUTES": ["Weak"]}},
        ])

    def test_external_configurations_are_diagnosed_at_each_level(self):
        project = PROJECT.replace("children = (group, resource);", "children = (group, resource, configFile, configFolder);")
        project = project.replace("        app = {", """        configFile = { isa = PBXFileReference; path = Config/Build.xcconfig; sourceTree = "<group>"; };
        configFolder = { isa = PBXFileSystemSynchronizedRootGroup; path = Config; sourceTree = "<group>"; };
        app = {""")
        (self.root / "Config").mkdir()
        (self.root / "Config/Build.xcconfig").write_text("SWIFT_VERSION = 6.0\n")
        direct = "baseConfigurationReference = configFile;"
        anchor = "baseConfigurationReferenceAnchor = configFolder;"
        relative = "baseConfigurationReferenceRelativePath = Build.xcconfig;"
        for owner, references in (("project", ("pd", "pr")), ("Demo", ("td", "tr"))):
            for configuration, ref in zip(("Debug", "Release"), references):
                for fields in (direct, anchor + relative, anchor, relative):
                    with self.subTest(owner=owner, configuration=configuration, fields=fields):
                        marker = f"{ref} = {{ isa = XCBuildConfiguration;"
                        self.file.write_text(project.replace(marker, marker + fields))
                        message = self.build(self.project, "--configuration", configuration.lower(), status=1)
                        keys = [key for key in ("baseConfigurationReference", "baseConfigurationReferenceAnchor",
                                                "baseConfigurationReferenceRelativePath") if key + " =" in fields]
                        self.assertEqual(message, f"external build configuration files are unsupported in "
                                                  f"{owner} {configuration}: " + ", ".join(keys))
                        other = "release" if configuration == "Debug" else "debug"
                        self.assertEqual(self.build(self.project, "--configuration", other)["configuration"],
                                         other.capitalize())

    def test_invalid_project_data(self):
        for contents in ("{", PROJECT.replace("fileRef = swift;", "fileRef = missing;"),
                         PROJECT.replace("files = (sourceBuild,)", "files = (sourceBuild, sourceBuild,)"),
                         PROJECT.replace("rootObject = project;", 'rootObject = project; "rootObject" = project;')):
            with self.subTest(contents=contents):
                self.file.write_text(contents)
                self.build(self.project, status=1)

    def test_project_file_requires_exact_regular_entry(self):
        self.file.unlink()
        (self.project / ".project.pbxproj").write_text(PROJECT)
        (self.project / "Project.pbxproj").write_text(PROJECT)
        self.build(self.project, status=1)
        for kind in ("directory", "symlink", "fifo"):
            with self.subTest(kind=kind):
                if kind == "directory":
                    self.file.mkdir()
                elif kind == "symlink":
                    self.file.symlink_to(self.project / "Project.pbxproj")
                else:
                    os.mkfifo(self.file)
                self.assertIn("must be a regular file", self.build(self.project, status=1))
                if kind == "directory":
                    self.file.rmdir()
                else:
                    self.file.unlink()

    def test_source_and_resource_require_regular_files(self):
        for path in (self.root / "Source Files/main.swift", self.root / "Data.txt"):
            path.unlink()
            self.build(self.project, status=1)
            for kind in ("directory", "symlink", "fifo"):
                with self.subTest(path=path.name, kind=kind):
                    if kind == "directory":
                        path.mkdir()
                    elif kind == "symlink":
                        path.symlink_to(self.file)
                    else:
                        os.mkfifo(path)
                    self.assertIn("must be a regular file", self.build(self.project, status=1))
                    if kind == "directory":
                        path.rmdir()
                    else:
                        path.unlink()
            path.touch()

    def test_pinned_countries_application(self):
        root = REPOSITORY / "apps/clean-architecture-swiftui/src"
        if not root.exists():
            self.skipTest("pinned app absent; restore with tools/clone-apps clean-architecture-swiftui")
        plan = self.build(root / "CountriesSwiftUI.xcodeproj")
        targets = {target["name"]: target for target in plan["targets"]}
        self.assertEqual(set(targets), {"CountriesSwiftUI", "UnitTests"})
        app = targets["CountriesSwiftUI"]
        self.assertEqual(app["product_type"], "com.apple.product-type.application")
        self.assertEqual(app["sources"], sorted(str(path.relative_to(root)) for path in
                                                (root / "CountriesSwiftUI").rglob("*.swift")))
        self.assertEqual(len(app["sources"]), 36)
        self.assertEqual(app["resources"], ["CountriesSwiftUI/Resources/Assets.xcassets",
                                             "CountriesSwiftUI/Resources/Localizable.xcstrings"])
        self.assertEqual(app["empty_asset_catalogs"], ["CountriesSwiftUI/Resources/Preview Assets.xcassets"])
        self.assertEqual(app["package_dependencies"], [{"product": "EnvironmentOverrides",
                          "repository": "https://github.com/nalexn/EnvironmentOverrides",
                          "requirement": {"kind": "upToNextMajorVersion", "minimumVersion": "0.0.4"}}])
        self.assertEqual(app["build_settings"]["SWIFT_VERSION"], "5.0")
        self.assertEqual(targets["UnitTests"]["target_dependencies"], ["CountriesSwiftUI"])


if __name__ == "__main__":
    unittest.main()
