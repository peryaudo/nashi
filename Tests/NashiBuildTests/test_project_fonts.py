# SPDX-License-Identifier: Apache-2.0
"""An app built from a project draws text with no font variable set (docs/spec/nashi/Resources.md)."""
import collections
import json
import os
from pathlib import Path
import signal
import struct
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels


REPOSITORY = Path(__file__).resolve().parents[2]
SOURCE = '''import SwiftUI

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 20) {
                Text("Hello").foregroundStyle(Color(red: 1, green: 0, blue: 0))
                Text("こんにちは").foregroundStyle(Color(red: 0, green: 0, blue: 1))
            }
            .font(.largeTitle)
        }
    }
}
'''
DESCRIPTION = '''name: Sample
options:
  bundleIdPrefix: org.nashi
targets:
  Sample:
    type: application
    platform: iOS
    deploymentTarget: "18.0"
    sources: [Sources]
    info:
      path: Generated/Info.plist
      properties: {}
'''
PROJECT = '''// !$*UTF8*$!
{
    rootObject = project;
    objects = {
        project = { isa = PBXProject; mainGroup = root;
            buildConfigurationList = projectConfigs; targets = (app,); };
        root = { isa = PBXGroup; children = (group,); sourceTree = "<group>"; };
        group = { isa = PBXGroup; path = Sources; children = (swift,); sourceTree = "<group>"; };
        swift = { isa = PBXFileReference; path = App.swift; sourceTree = "<group>"; };
        app = { isa = PBXNativeTarget; name = Sample; productType = "com.apple.product-type.application";
            buildConfigurationList = targetConfigs; buildPhases = (sources,); };
        sources = { isa = PBXSourcesBuildPhase; files = (sourceBuild,); };
        sourceBuild = { isa = PBXBuildFile; fileRef = swift; };
        projectConfigs = { isa = XCConfigurationList; buildConfigurations = (pd,); };
        targetConfigs = { isa = XCConfigurationList; buildConfigurations = (td,); };
        pd = { isa = XCBuildConfiguration; name = Debug; buildSettings = { SWIFT_VERSION = 5.0; }; };
        td = { isa = XCBuildConfiguration; name = Debug; buildSettings = {
            PRODUCT_NAME = "$(TARGET_NAME)"; GENERATE_INFOPLIST_FILE = YES;
            PRODUCT_BUNDLE_IDENTIFIER = org.nashi.sample; MARKETING_VERSION = 1.0;
            CURRENT_PROJECT_VERSION = 1; }; };
    };
}
'''
FONTS = {".nashi-system-fonts": "liberation-fonts", ".nashi-fallback-fonts": "biz-udgothic",
         ".nashi-named-fonts": "m-plus-rounded-1c"}


class ProjectFontsTests(unittest.TestCase):
    def check_app_draws_text(self, name, description):
        with tempfile.TemporaryDirectory(prefix="nashi-project-fonts-") as scratch:
            package = Path(scratch) / "app"
            for path, text in ((name, description), ("Sources/App.swift", SOURCE)):
                (package / path).parent.mkdir(parents=True, exist_ok=True)
                (package / path).write_text(text)
            environment = {key: value for key, value in os.environ.items()
                           if not key.startswith("NASHI_SYSTEM_FONT_")}

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            bundle = Path(command("build")["bundle"])
            for directory, source in FONTS.items():
                originals = REPOSITORY / "ThirdParty" / source
                self.assertEqual({path.name: path.read_bytes() for path in (bundle / directory).iterdir()},
                                 {path.name: path.read_bytes() for path in originals.iterdir()})
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                image = Path(scratch) / "screen.png"
                command("screenshot", "-o", image)
            finally:
                os.kill(pid, signal.SIGTERM)
            data = image.read_bytes()
            width, height = struct.unpack(">II", data[16:24])
            pixel = png_pixels(data)
            colors = collections.Counter(pixel(x, y) for x in range(width) for y in range(height))
            # Only the text has these colors; the system's own parts are black and white.
            for script, color in (("Latin", (255, 0, 0)), ("Japanese", (0, 0, 255))):
                with self.subTest(script=script):
                    self.assertGreater(colors[color], 100)

    def test_app_of_a_project_description_draws_text(self):
        self.check_app_draws_text("project.yml", DESCRIPTION)

    def test_app_of_an_xcode_project_draws_text(self):
        self.check_app_draws_text("Sample.xcodeproj/project.pbxproj", PROJECT)


if __name__ == "__main__":
    unittest.main()
