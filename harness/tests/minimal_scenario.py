# SPDX-License-Identifier: Apache-2.0
"""Own-source fixture for the live app-scenario judge (oracle/README.md)."""
import json
import os
from decimal import Decimal
from pathlib import Path
import plistlib
import shutil

from test_oracle_app_tree import app_source, descendants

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
    return {"archiveVersion": "1", "classes": {}, "objectVersion": "56",
            "objects": objects, "rootObject": project}


def input_text(tree):
    """Decode the app-owned public byte bars and require its focus marker."""
    markers = [node for node in descendants(tree)
               if node["class"] == "UIView" and node["rootFrame"] == [10, 250, 180, 40]]
    if len(markers) != 1:
        raise ValueError(f"expected one public input marker, found {len(markers)}")
    marker = markers[0]
    if marker["backgroundColor"] != [0, 1, 0, 1]:
        raise ValueError("input marker does not show successful focus")
    encoded = bytearray()
    for index, bar in enumerate(marker["children"]):
        frame = bar["frame"]
        if (bar["class"] != "UIView" or len(frame) != 4 or frame[:2] != [0, index * 5]
                or frame[3] != 3 or type(frame[2]) not in (int, float, Decimal)
                or not 1 <= frame[2] <= 256 or frame[2] != int(frame[2])):
            raise ValueError(f"invalid input byte bar at index {index}")
        encoded.append(int(frame[2]) - 1)
    return encoded.decode("utf-8")


def add_ballast(app, files=320, size=82_000_000):
    """Gives the app of `create` a resource folder of as many files and bytes as the files that the
    first private app's scenarios lay in, so that a live request carries that much."""
    ballast = app / "src/Ballast"
    ballast.mkdir()
    for number in range(files):
        (ballast / f"piece{number}.bin").write_bytes(os.urandom(size // files + (number < size % files)))
    path = app / "src/MinimalApp.xcodeproj/project.pbxproj"
    document = plistlib.loads(path.read_bytes())
    objects = document["objects"]
    objects["B0" * 12] = {"isa": "PBXFileReference", "path": "Ballast", "sourceTree": "<group>",
                          "lastKnownFileType": "folder"}
    objects["B1" * 12] = {"isa": "PBXBuildFile", "fileRef": "B0" * 12}
    main = objects[document["rootObject"]]["mainGroup"]
    objects[main]["children"].append("B0" * 12)
    next(o for o in objects.values() if o["isa"] == "PBXResourcesBuildPhase")["files"].append("B1" * 12)
    path.write_bytes(plistlib.dumps(document))


def create(app, *, launch_only=False, tap_only=False, live_interactions=False):
    source = app / "src"
    shutil.copytree(ROOT / "Tests/NashiBuildTests/MinimalApp", source)
    # One source builds on both hosts. The gesture changes real view geometry so the
    # oracle's structural wait establishes that the tap completed before capture.
    swift = app_source().replace("y: 20, width: 100", "y: 180, width: 100").replace(
        "class TreeAppDelegate:", """final class ScenarioInputView: UIView, UIKeyInput {
    private var received = ""
    var autocapitalizationType: UITextAutocapitalizationType = .none
    private let marker = UIView()
    override init(frame: CGRect) {
        super.init(frame: frame)
        marker.frame = bounds
        marker.backgroundColor = .white
        marker.isUserInteractionEnabled = false
        addSubview(marker)
    }
    required init?(coder: NSCoder) { fatalError("Scenario input is constructed in code") }
    override var canBecomeFirstResponder: Bool { true }
    var hasText: Bool { !received.isEmpty }
    func insertText(_ text: String) {
        received.append(contentsOf: text)
        for character in text {
            scenarioLog("typed \\(character)")
        }
        renderReceivedText()
    }
    func deleteBackward() {
        if !received.isEmpty { received.removeLast() }
        renderReceivedText()
    }
    func acquireFocus() {
        if becomeFirstResponder(), isFirstResponder { marker.backgroundColor = .green }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { acquireFocus() }
    }
    private func renderReceivedText() {
        for child in marker.subviews { child.removeFromSuperview() }
        for (index, byte) in received.utf8.enumerated() {
            let bar = UIView(frame: CGRect(x: 0, y: CGFloat(index) * 5,
                                           width: CGFloat(byte) + 1, height: 3))
            bar.backgroundColor = .blue
            bar.isUserInteractionEnabled = false
            marker.addSubview(bar)
        }
    }
}

class TreeAppDelegate:""").replace(
        "    var window: UIWindow?", """    var window: UIWindow?
    @objc func tapped(_ recognizer: UITapGestureRecognizer) {
        guard let view = recognizer.view else { return }
        scenarioLog("hit")
        view.frame.size.width = 120
        view.backgroundColor = .blue
    }""").replace("        controller.view.addSubview(view)", """        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        controller.view.addSubview(view)
        let input = ScenarioInputView(frame: CGRect(x: 10, y: 250, width: 180, height: 40))
        controller.view.addSubview(input)""").replace("        window.makeKeyAndVisible()", """        window.makeKeyAndVisible()
        input.acquireFocus()""")
    if launch_only:
        swift = app_source()
    elif tap_only:
        swift = app_source().replace("y: 20, width: 100", "y: 180, width: 100").replace(
            "    var window: UIWindow?", """    var window: UIWindow?
    @objc func tapped(_ recognizer: UITapGestureRecognizer) {
        scenarioLog("hit")
        recognizer.view?.frame.size.width = 120
    }""").replace("        controller.view.addSubview(view)", """        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        controller.view.addSubview(view)""")
    if live_interactions:
        swift = swift.replace("view.frame.size.width = 120", """view.frame.size.width += 20
        view.accessibilityFrame = view.frame""").replace(
            "        controller.view.addSubview(view)", """        view.isAccessibilityElement = true
        view.accessibilityLabel = "Tap target"
        view.accessibilityFrame = view.frame
        controller.view.addSubview(view)""").replace("        input.acquireFocus()\n", "")
    if not launch_only:
        swift = swift.replace("import UIKit", """import UIKit
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

func scenarioLog(_ message: String) {
    print("Scenario: " + message)
    fflush(nil)
}""", 1)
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
    input_field = {"classes": ["UIView"], "width": [180, 180], "height": [40, 40], "region": [0, 0, 1, 1]}
    scenario = {"version": 1, "project": project.name, "target": "MinimalApp", "fixtures": [],
                "steps": [{"id": "launch", "action": "launch", "wait": {"snapshot": {
                    "fixtures": [], "changed": False, "match": [selector, input_field]}}},
                    {"id": "tap", "action": "tap", "coordinate": [selector], "wait": {"snapshot": {
                        "fixtures": [], "changed": True, "match": [changed, input_field]}}},
                    {"id": "type", "action": "type", "coordinate": [input_field], "text": "café",
                     "wait": {"snapshot": {"fixtures": [], "changed": True, "match": [input_field]}}}]}
    if live_interactions:
        # The pinned iPhone 17's 402-by-874 point window is recorded in the
        # scenario snapshot selection tests. These points are inside the app's views.
        scenario["steps"][1].pop("coordinate")
        scenario["steps"][1]["point"] = [60 / 402, 200 / 874]
        scenario["steps"][1]["wait"]["snapshot"]["match"] = [changed]
        scenario["steps"].insert(2, {"id": "element-tap", "action": "tap",
                                     "element": {"type": "any", "label": "Tap target"},
                                     "wait": {"snapshot": {"fixtures": [], "changed": True,
                                                           "match": [dict(selector, width=[140, 140])]}}})
        typed = scenario["steps"][3]
        typed.pop("coordinate")
        typed["point"] = [100 / 402, 270 / 874]
        typed["text"] = "abc"
    if tap_only:
        scenario["steps"] = scenario["steps"][:2]
        scenario["steps"][0]["wait"]["snapshot"]["match"] = [selector]
        scenario["steps"][1]["wait"]["snapshot"]["match"] = [changed]
    if not launch_only:
        scenario["logPrefix"] = "Scenario: "
    if launch_only:
        scenario["steps"] = [{"id": "launch", "action": "launch", "wait": {"snapshot": {
            "fixtures": [], "changed": False}}}]
    (app / "scenario.json").write_text(json.dumps(scenario), encoding="utf-8")
    return scenario
