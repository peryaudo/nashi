# SPDX-License-Identifier: Apache-2.0
"""Project descriptions of XcodeGen (docs/spec/nashi/XcodeGenProject.md)."""
import json
import os
import plistlib
from pathlib import Path
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT


REPOSITORY = Path(__file__).resolve().parents[2]
DESCRIPTION = '''
name: Sample
options:
  deploymentTarget: {iOS: "18.0"}
  bundleIdPrefix: org.example
configFiles:
  Debug: Config/App.xcconfig
  Release: Config/App.xcconfig
packages:
  Greeting:
    path: Packages/Greeting
settings:
  base:
    SWIFT_VERSION: 6.0
    GENERATE_INFOPLIST_FILE: NO
  configs:
    release:
      FLAVOR: shipping
targets:
  Sample_App:
    type: application
    platform: iOS
    sources:
      - path: Sources
        excludes: ["**/*.skipped.swift"]
      - path: Fonts
        type: folder
      - path: Extra
        optional: true
      - path: Notes
        buildPhase:
          copyFiles: {destination: resources, subpath: kept/$(PRODUCT_NAME)}
    dependencies:
      - package: Greeting
    info:
      path: Sources/Info.plist
      properties:
        SampleServer: $(SERVER)
        SampleMode: $(MODE)
        SampleLandscape: false
        SampleList: [one, 2]
schemes:
  Sample:
    build:
      targets:
        Sample_App: all
    test:
      targets: [Sample_App]
'''
XCCONFIG = '''// shared values
SERVER = https:/$()/example.org // a comment
MODE = plain
#include? "Local.xcconfig"
MODE[config=Release] = hardened
'''
PACKAGE = '''// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "Greeting", products: [.library(name: "Greeting", targets: ["Greeting"])],
                      targets: [.target(name: "Greeting")])
'''


class XcodeGenProjectTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name).resolve()
        self.write("project.yml", DESCRIPTION)
        self.write("Config/App.xcconfig", XCCONFIG)
        self.write("Sources/main.swift", 'import Greeting\n#if DEBUG\nprint(greeting, "debug")\n'
                                         '#else\nprint(greeting, "release")\n#endif\n')
        self.write("Sources/Old.skipped.swift", "this does not compile\n")
        self.write("Fonts/sample.txt", "folder\n")
        self.write("Notes/note.txt", "note\n")
        self.write("Packages/Greeting/Package.swift", PACKAGE)
        self.write("Packages/Greeting/Sources/Greeting/Greeting.swift", 'public let greeting = "hello"\n')

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def tree(self):
        return sorted(str(path.relative_to(self.root)) for path in self.root.rglob("*")
                      if ".build" not in path.parts)

    def nashi(self, *args, env=None):
        return subprocess.run([REPOSITORY / "nashi", "build", self.root, "--json", *args], capture_output=True,
                              text=True, timeout=HANG_LIMIT, env={**os.environ, **(env or {})})

    def plan(self, *args, env=None):
        result = self.nashi("--plan", *args, env=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(result.stdout), result.stderr

    def failure(self, env=None):
        result = self.nashi("--plan", env=env)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertEqual(result.stdout, "")
        return json.loads(result.stderr.splitlines()[-1])["error"]["message"]

    def test_builds_an_app_with_a_local_package(self):
        before = self.tree()
        for configuration, mode in (("debug", "plain"), ("release", "hardened")):
            with self.subTest(configuration=configuration):
                result = self.nashi("--configuration", configuration)
                self.assertEqual(result.returncode, 0, result.stderr)
                executable = Path(json.loads(result.stdout)["executable"])
                self.assertEqual(executable, self.root / f".build/nashi/{configuration}/Sample_App.app/Sample_App")
                self.assertEqual(subprocess.check_output([executable], text=True, timeout=HANG_LIMIT), f"hello {configuration}\n")
                bundle = executable.parent
                self.assertEqual(plistlib.loads((bundle / "Info.plist").read_bytes()), {
                    "CFBundleIdentifier": "org.example.Sample-App", "CFBundleInfoDictionaryVersion": "6.0",
                    "CFBundleName": "Sample_App", "CFBundleExecutable": "Sample_App",
                    "CFBundleDevelopmentRegion": "en", "CFBundleShortVersionString": "1.0",
                    "CFBundleVersion": "1", "CFBundlePackageType": "APPL",
                    "SampleServer": "https://example.org", "SampleMode": mode,
                    "SampleLandscape": False, "SampleList": ["one", 2]})
                self.assertEqual((bundle / "Fonts/sample.txt").read_text(), "folder\n")
                self.assertEqual((bundle / "kept/Sample_App/note.txt").read_text(), "note\n")
        self.assertEqual(self.tree(), before)

    def test_plan_holds_settings_sources_and_schemes(self):
        plan, _ = self.plan("--configuration", "release")
        self.assertEqual(plan["configuration"], "Release")
        self.assertEqual(plan["package_dependencies"], [{"path": "Packages/Greeting"}])
        target, = plan["targets"]
        self.assertEqual(target["sources"], ["Sources/main.swift"])
        self.assertEqual(target["resources"], ["Fonts"])
        self.assertEqual(target["package_dependencies"], [{"product": "Greeting", "path": "Packages/Greeting"}])
        self.assertEqual(target["build_settings"]["FLAVOR"], "shipping")
        self.assertEqual(target["build_settings"]["SWIFT_VERSION"], "6.0")
        self.assertEqual(target["build_settings"]["IPHONEOS_DEPLOYMENT_TARGET"], "18.0")
        scheme, = plan["schemes"]
        self.assertEqual(scheme["build"]["targets"], {"Sample_App": ["run", "test", "profile", "analyze", "archive"]})
        self.assertEqual(scheme["test"]["targets"], [{"target": {"local": "Sample_App"}}])
        self.assertEqual(scheme["run"], {"config": "Debug", "executable": "Sample_App"})
        self.assertEqual(scheme["archive"], {"config": "Release"})

    def test_includes_templates_groups_and_platforms(self):
        self.write("Shared/base.yml", '''
settingGroups:
  common: {FROM_GROUP: yes, OVERRIDDEN: group}
targetTemplates:
  Library:
    type: framework
    sources: ${folder}
    settings:
      groups: [common]
      base: {OVERRIDDEN: "${target_name} ${platform}"}
''')
        self.write("Shared/Kit/kit.swift", "")
        self.write("project.yml", '''
name: Sample
include: [{path: Shared/base.yml}, {path: absent.yml, enable: "${NASHI_TEST_ABSENT}"}]
targets:
  Kit:
    templates: [Library]
    templateAttributes: {folder: Kit}
    platform: [iOS, tvOS]
''')
        plan, _ = self.plan()
        self.assertEqual([target["name"] for target in plan["targets"]], ["Kit_iOS", "Kit_tvOS"])
        first = plan["targets"][0]
        self.assertEqual(first["sources"], ["Shared/Kit/kit.swift"])
        self.assertEqual(first["build_settings"]["FROM_GROUP"], "YES")
        self.assertEqual(first["build_settings"]["OVERRIDDEN"], "Kit iOS")
        self.assertEqual(first["build_settings"]["PRODUCT_NAME"], "Kit")

    def test_auto_platform_takes_the_ios_deployment_target(self):
        for written, expected in (('"17.0"', "17.0"), ('{iOS: "17.0", tvOS: "16.0"}', "17.0")):
            with self.subTest(written=written):
                self.write("project.yml", f'''
name: Sample
options: {{deploymentTarget: {{iOS: "15.0"}}}}
targets:
  App:
    type: application
    supportedDestinations: [iOS, tvOS]
    deploymentTarget: {written}
''')
                plan, _ = self.plan()
                self.assertEqual(plan["targets"][0]["build_settings"]["IPHONEOS_DEPLOYMENT_TARGET"], expected)

    def test_info_properties_hold_when_settings_name_the_same_file(self):
        self.write("Sources/Info.plist", "stale")
        for named, composed in (("Sources/Info.plist", True), ("$(SRCROOT)/Sources/../Sources/Info.plist", True),
                                ("Other.plist", False)):
            with self.subTest(named=named):
                self.write("project.yml", DESCRIPTION.replace(
                    "    GENERATE_INFOPLIST_FILE: NO\n",
                    f"    GENERATE_INFOPLIST_FILE: NO\n    INFOPLIST_FILE: {named}\n"))
                plan, _ = self.plan()
                target, = plan["targets"]
                self.assertEqual(target["build_settings"]["INFOPLIST_FILE"], named)
                if composed:
                    self.assertEqual(target["info_properties"]["SampleMode"], "$(MODE)")
                else:
                    self.assertNotIn("info_properties", target)

    def test_every_scheme_form(self):
        self.write("project.yml", '''
name: Sample
configs: {Beta Debug: debug, Beta Release: release}
schemeTemplates:
  Built:
    build:
      targets: {"${scheme_name}": testing}
targets:
  App:
    type: application
    platform: iOS
    scheme:
      configVariants: [Beta]
      testTargets: [Tests, {name: Other, parallelizable: true}]
      environmentVariables: {A: 1}
  Tests: {type: bundle.unit-test, platform: iOS}
  Other: {type: bundle.unit-test, platform: iOS}
schemes:
  Tests:
    templates: [Built]
    test:
      targets: [{package: Kit/KitTests}, {target: {local: Other}}]
      environmentVariables: [{variable: B, value: x, isEnabled: false}]
  Listed:
    build:
      targets: {App: [run, archiving], Tests: none, Other: indexing}
''')
        plan, _ = self.plan()
        schemes = {scheme["name"]: scheme for scheme in plan["schemes"]}
        self.assertEqual(set(schemes), {"App Beta", "Tests", "Listed"})
        variant = schemes["App Beta"]
        self.assertEqual(variant["run"]["config"], "Beta Debug")
        self.assertEqual(variant["profile"]["config"], "Beta Release")
        self.assertEqual(variant["test"]["targets"], [{"target": {"local": "Tests"}},
                                                      {"target": {"local": "Other"}, "parallelizable": True}])
        self.assertEqual(variant["run"]["environmentVariables"],
                         [{"variable": "A", "value": "1", "isEnabled": True}])
        self.assertEqual(schemes["Tests"]["build"]["targets"], {"Tests": ["test", "analyze"]})
        self.assertEqual(schemes["Tests"]["test"]["targets"],
                         [{"target": {"package": "Kit/KitTests"}}, {"target": {"local": "Other"}}])
        self.assertIs(schemes["Tests"]["test"]["environmentVariables"][0]["isEnabled"], False)
        self.assertEqual(schemes["Listed"]["build"]["targets"],
                         {"App": ["run", "archive"], "Tests": [], "Other": ["test", "analyze", "archive"]})

    def test_unknown_keys_warn_and_unsupported_keys_stop(self):
        self.write("project.yml", DESCRIPTION + "surprise: 1\nx-anchor: 2\n")
        _, warnings = self.plan()
        self.assertIn("unknown key surprise in the project is ignored", warnings)
        self.assertNotIn("x-anchor", warnings)
        for old, new, key in (
                ("    platform: iOS\n", "    platform: iOS\n    preBuildScripts: [{script: make}]\n",
                 "preBuildScripts"),
                ("options:\n", "options:\n  postGenCommand: make\n", "postGenCommand"),
                ("      - path: Fonts\n", "      - path: Fonts\n        compilerFlags: -w\n", "compilerFlags"),
                ("      - package: Greeting\n", "      - framework: A.framework\n", "framework")):
            with self.subTest(key=key):
                self.assertIn(old, DESCRIPTION)
                self.write("project.yml", DESCRIPTION.replace(old, new))
                self.assertIn(key, self.failure())

    def test_malformed_descriptions_stop(self):
        for text, message in (("name: a\nname: b\n", "duplicate key name"),
                              ("- a\n", "expected a mapping"),
                              ("name: a\ninclude: project.yml\n", "cyclic include"),
                              (DESCRIPTION.replace("path: Fonts", "path: Absent"), "missing source path"),
                              (DESCRIPTION.replace("Debug: Config/App.xcconfig", "Debug: Absent.xcconfig"),
                               "missing configuration file")):
            with self.subTest(message=message):
                self.write("project.yml", text)
                self.assertIn(message, self.failure())

    def test_names_the_package_when_the_parser_is_absent(self):
        self.write("absent/yaml.py", "raise ImportError('not installed')\n")
        self.assertIn("install the package python3-yaml", self.failure(env={"PYTHONPATH": str(self.root / "absent")}))


if __name__ == "__main__":
    unittest.main()
