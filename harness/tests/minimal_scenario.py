# SPDX-License-Identifier: Apache-2.0
"""Own-source fixture for the live app-scenario judge (oracle/README.md)."""
import json
from pathlib import Path
import plistlib
import shutil

from test_oracle_app_tree import app_source

ROOT = Path(__file__).resolve().parents[2]


def project_document():
    objects = {}

    def add(isa, **fields):
        key = f"{len(objects) + 1:024X}"
        objects[key] = {"isa": isa, **fields}
        return key

    def configurations(settings):
        configs = [add("XCBuildConfiguration", name=name, buildSettings=settings.copy())
                   for name in ("Debug", "Release")]
        return add("XCConfigurationList", buildConfigurations=configs,
                   defaultConfigurationIsVisible=0, defaultConfigurationName="Debug")

    source = add("PBXFileReference", path="Sources/MinimalApp/main.swift",
                 sourceTree="<group>", lastKnownFileType="sourcecode.swift")
    product = add("PBXFileReference", path="MinimalApp.app", sourceTree="BUILT_PRODUCTS_DIR",
                  explicitFileType="wrapper.application", includeInIndex=0)
    products = add("PBXGroup", name="Products", sourceTree="<group>", children=[product])
    group = add("PBXGroup", sourceTree="<group>", children=[source, products])
    build_file = add("PBXBuildFile", fileRef=source)
    phases = [add("PBXSourcesBuildPhase", buildActionMask=2147483647,
                  files=[build_file], runOnlyForDeploymentPostprocessing=0)]
    for isa in ("PBXFrameworksBuildPhase", "PBXResourcesBuildPhase"):
        phases.append(add(isa, buildActionMask=2147483647, files=[], runOnlyForDeploymentPostprocessing=0))
    settings = {"SDKROOT": "iphoneos", "SWIFT_VERSION": "5.0", "TARGETED_DEVICE_FAMILY": "1",
                "PRODUCT_NAME": "$(TARGET_NAME)", "PRODUCT_BUNDLE_IDENTIFIER": "org.nashi.MinimalApp",
                "INFOPLIST_FILE": "OracleInfo.plist", "CODE_SIGNING_ALLOWED": "NO"}
    target = add("PBXNativeTarget", name="MinimalApp", productName="MinimalApp",
                 productType="com.apple.product-type.application", productReference=product,
                 buildConfigurationList=configurations(settings), buildPhases=phases,
                 buildRules=[], dependencies=[])
    project = add("PBXProject", buildConfigurationList=configurations({}),
                  compatibilityVersion="Xcode 14.0", developmentRegion="en", hasScannedForEncodings=0,
                  knownRegions=["en", "Base"], mainGroup=group, productRefGroup=products,
                  projectDirPath="", projectRoot="", targets=[target])
    return {"archiveVersion": 1, "classes": {}, "objectVersion": 56,
            "objects": objects, "rootObject": project}


def create(app):
    source = app / "src"
    shutil.copytree(ROOT / "Tests/NashiBuildTests/MinimalApp", source)
    # One source builds on both hosts. The gesture changes real view geometry so the
    # oracle's structural wait establishes that the tap completed before capture.
    swift = app_source().replace("y: 20, width: 100", "y: 180, width: 100").replace(
        "    var window: UIWindow?", """    var window: UIWindow?
    @objc func tapped(_ recognizer: UITapGestureRecognizer) {
        guard let view = recognizer.view else { return }
        view.frame.size.width = 120
        view.backgroundColor = .blue
    }""").replace("        controller.view.addSubview(view)", """        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        controller.view.addSubview(view)
        let field = UITextField(frame: CGRect(x: 10, y: 250, width: 180, height: 40))
        field.text = ""
        field.backgroundColor = .white
        controller.view.addSubview(field)""").replace("        window.makeKeyAndVisible()", """        window.makeKeyAndVisible()
        if field.becomeFirstResponder(), field.isFirstResponder {
            field.backgroundColor = .green
        }""")
    (source / "Sources/MinimalApp/main.swift").write_text(swift)
    (source / "Package.swift").write_text("""// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
let package = Package(name: "MinimalApp", platforms: [.iOS(.v18)], targets: [.executableTarget(name: "MinimalApp")])
""")
    project = source / "MinimalApp.xcodeproj"
    project.mkdir()
    (project / "project.pbxproj").write_bytes(plistlib.dumps(project_document()))
    (source / "OracleInfo.plist").write_bytes(plistlib.dumps({
        "CFBundleIdentifier": "$(PRODUCT_BUNDLE_IDENTIFIER)", "CFBundleExecutable": "$(EXECUTABLE_NAME)",
        "CFBundleName": "$(PRODUCT_NAME)", "CFBundlePackageType": "APPL", "CFBundleVersion": "1",
        "CFBundleShortVersionString": "1.0", "LSRequiresIPhoneOS": True, "UILaunchScreen": {}}))
    (app / "fixtures").mkdir()
    selector = {"classes": ["UIView"], "width": [100, 100], "height": [40, 40], "region": [0, 0, 1, 1]}
    changed = dict(selector, width=[120, 120])
    input_field = {"classes": ["UITextField"], "width": [180, 180], "height": [40, 40], "region": [0, 0, 1, 1]}
    scenario = {"version": 1, "project": project.name, "target": "MinimalApp", "fixtures": [],
                "steps": [{"id": "launch", "action": "launch", "wait": {"snapshot": {
                    "fixtures": [], "changed": False, "match": [selector, input_field]}}},
                    {"id": "tap", "action": "tap", "coordinate": [selector], "wait": {"snapshot": {
                        "fixtures": [], "changed": True, "match": [changed, input_field]}}},
                    {"id": "type", "action": "type", "coordinate": [input_field], "text": "café",
                     "wait": {"snapshot": {"fixtures": [], "changed": False, "match": [input_field]}}}]}
    (app / "scenario.json").write_text(json.dumps(scenario), encoding="utf-8")
    return scenario
