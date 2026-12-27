# SPDX-License-Identifier: Apache-2.0
"""App scenario version 1 (oracle/README.md)."""
import argparse
import base64
import json
import math
import os
from pathlib import Path
import plistlib
import re
import shutil
import sys
import threading
import uuid
import xml.etree.ElementTree as ET

import run

# Of the scenario's own, so that its data is apart from the other oracle apps'.
BUNDLE_ID = "dev.nashi.OracleScenario"
# A scenario names an XcodeGen description by its file name. The daemon then sends the project that
# harness/xcodegen_project.py writes for it under this name (oracle/README.md).
DESCRIPTION = "project.yml"
# How much of a screen the head of a failed run's report names.
LABEL_COUNT, LABEL_LENGTH = 40, 100
GENERATED_PROJECT = "NashiGenerated.xcodeproj"
# The actions after the launch that are no input to the app, with the fields of each and their values.
# `nashi set orientation` and `nashi permission` take the same words.
DEVICE_ACTIONS = {"rotate": {"orientation": ("portrait", "landscape")},
                  "permission": {"service": ("notifications",), "answer": ("grant", "deny")}}
# The steps that launch the app; a `relaunch` (oracle/README.md) ends it first.
LAUNCHES, RELAUNCH_LIMIT = ("launch", "relaunch"), 3
SIDEWAYS_PERMISSION = ("permission step while the device is on its side: a tap on the right button of the "
                       "system's alert reaches the other one, so rotate to portrait first")
# The portrait window of the pinned device (oracle/ORACLE_ENV.json; docs/spec/UIKit/AppLaunch.md).
WINDOW = (402, 874)
# A `swipe` step (oracle/README.md): the shortest way in points, the finger's speed in points a second
# and the seconds it rests before it lifts. Sources/AppScenario/ScenarioTests.swift states the last two too.
SWIPE_MINIMUM, SWIPE_SPEED, SWIPE_REST = 20, 200, 0.5


def manifest(directory):
    data = run.read_regular(str(directory / "scenario.json"), "scenario")
    doc = run.strict_json(data, "scenario")
    def require(condition, what):
        if not condition:
            raise ValueError("invalid scenario " + what)
    def name(value):
        return isinstance(value, str) and re.fullmatch(r"[A-Za-z0-9_-]+", value)
    def element(value):
        return (isinstance(value, dict) and value.keys() <= {"type", "label", "labelPrefix"}
                and value.get("type") in ("staticText", "button", "searchField", "textField", "image", "any")
                and not ("label" in value and "labelPrefix" in value)
                and all(isinstance(value[key], str) and value[key]
                        for key in ("label", "labelPrefix") if key in value))
    def numbers(value, length, maximum):
        return (isinstance(value, list) and len(value) == length
                and all(type(n) in (int, float) and 0 <= n <= maximum and math.isfinite(n) for n in value))
    def selector(value):
        if not isinstance(value, dict) or not {"width", "height", "region"} <= value.keys() <= {
                "width", "height", "region", "classes", "point", "order"}:
            return False
        if not all(numbers(value[key], 2, 10000) and value[key][0] <= value[key][1]
                   for key in ("width", "height")):
            return False
        region = value["region"]
        return (numbers(region, 4, 1) and region[0] <= region[2] and region[1] <= region[3]
                and ("point" not in value or numbers(value["point"], 2, 1))
                and ("order" not in value or value["order"] in ("top", "front"))
                and ("classes" not in value or (isinstance(value["classes"], list)
                     and 0 < len(value["classes"]) <= 16
                     and all(isinstance(c, str) and c for c in value["classes"])
                     and len(set(value["classes"])) == len(value["classes"]))))
    def selectors(value):
        return isinstance(value, list) and 0 < len(value) <= 8 and all(selector(s) for s in value)
    def structural_wait(value):
        if not isinstance(value, dict) or not {"fixtures", "changed"} <= value.keys() <= {
                "fixtures", "changed", "match"}:
            return False
        fixtures = value["fixtures"]
        return (type(value["changed"]) is bool and isinstance(fixtures, list)
                and all(type(i) is int and 0 <= i < len(doc["fixtures"]) for i in fixtures)
                and len(set(fixtures)) == len(fixtures)
                and ("match" not in value or selectors(value["match"])))
    require(isinstance(doc, dict) and {"version", "project", "target", "fixtures", "steps"} <= set(doc) <= {"version", "project", "target", "fixtures", "steps", "logPrefix", "arguments"}
            and type(doc.get("version")) is int and doc["version"] == 1, "version or fields")
    require("logPrefix" not in doc or (isinstance(doc["logPrefix"], str) and bool(doc["logPrefix"])
            and "\n" not in doc["logPrefix"] and "\r" not in doc["logPrefix"]), "log prefix")
    require(isinstance(doc.get("project"), str) and (doc["project"] == DESCRIPTION
            or doc["project"].endswith(".xcodeproj") and name(doc["project"][:-10]))
            and name(doc.get("target")), "project or target")
    arguments = doc.get("arguments", [])
    require(isinstance(arguments, list) and len(arguments) <= 64
            and all(isinstance(a, str) and a and "\0" not in a for a in arguments), "launch arguments")
    require(isinstance(doc.get("fixtures"), list) and len(doc["fixtures"]) <= 1024, "fixtures")
    seen = set()
    for fixture in doc["fixtures"]:
        require(isinstance(fixture, dict) and set(fixture) == {"method", "url", "file", "contentType"}, "fixture")
        require(all(isinstance(v, str) and v for v in fixture.values()), "fixture fields")
        key = fixture["method"], fixture["url"]
        require(key not in seen and fixture["url"].startswith(("http://", "https://")), "fixture URL")
        seen.add(key)
        require(re.fullmatch(r"fixtures/[A-Za-z0-9_-]+\.[A-Za-z0-9]+", fixture["file"]), "fixture file")
        require(not (directory / "fixtures").is_symlink(), "fixture directory")
        run.read_regular(str(directory / fixture["file"]), "fixture")
    require(isinstance(doc.get("steps"), list) and 1 <= len(doc["steps"]) <= 30, "steps")
    seen = set()
    sideways = False
    relaunches = 0
    for index, step in enumerate(doc["steps"]):
        require(isinstance(step, dict) and name(step.get("id")) and step["id"] not in seen, "step id")
        seen.add(step["id"])
        action = step.get("action")
        require(action == "launch" if index == 0
                else action in ("tap", "press", "swipe", "type", "relaunch", *DEVICE_ACTIONS), "action")
        relaunches += action == "relaunch"
        require(relaunches <= RELAUNCH_LIMIT, "relaunch count: more than %d" % RELAUNCH_LIMIT)
        wait = step.get("wait")
        require(element(wait) or (isinstance(wait, dict) and set(wait) == {"snapshot"}
                and structural_wait(wait["snapshot"])
                and (action not in LAUNCHES or not wait["snapshot"]["changed"])), "wait")
        fields = {"id", "action", "wait"}
        if action == "launch" and "reactivate" in step:
            fields.add("reactivate")
            require(type(step["reactivate"]) is bool, "launch reactivation")
        for field, values in DEVICE_ACTIONS.get(action, {}).items():
            fields.add(field)
            require(step.get(field) in values, action + " " + field)
        require(action != "permission" or not sideways, SIDEWAYS_PERMISSION)
        if action == "rotate":
            if "windowMustFollow" in step:
                fields.add("windowMustFollow")
                require(type(step["windowMustFollow"]) is bool, "rotate windowMustFollow")
            sideways = step["orientation"] == "landscape"
        if action in ("tap", "press", "swipe", "type"):
            require("element" in step or "coordinate" in step or "point" in step, "action target")
            if "point" in step:
                fields.add("point")
                require(numbers(step["point"], 2, 1) and all(n < 1 for n in step["point"])
                        and "coordinate" not in step, "action point")
            if "element" in step:
                fields.add("element")
                require(element(step["element"]), "action element")
            if "coordinate" in step:
                fields.add("coordinate")
                require(selectors(step["coordinate"]), "action coordinate")
        if action == "press":
            fields.add("duration")
            duration = step.get("duration")
            require(type(duration) in (int, float) and 0.5 <= duration <= 3, "press duration")
        if action == "swipe":
            fields.add("by")
            by = step.get("by")
            require(isinstance(by, list) and len(by) == 2 and all(type(n) is int for n in by), "swipe offset")
            window = WINDOW[::-1] if sideways else WINDOW
            # Before the length, which a number too large for a float would not have.
            require(all(abs(n) < size for n, size in zip(by, window)), "swipe leaves the window")
            require(math.hypot(*by) >= SWIPE_MINIMUM, "swipe shorter than %d points" % SWIPE_MINIMUM)
            # Where the start is an element's or a selector's, the runner and the replay check the end.
            if "point" in step and "element" not in step:
                require(all(0 <= n * size + d < size for n, d, size in zip(step["point"], by, window)),
                        "swipe leaves the window")
        if action == "type":
            fields.add("text")
            require(isinstance(step.get("text"), str) and step["text"], "typed text")
        require(set(step) == fields, "step fields")
    return doc, data


def without_null_errors(text):
    """`text` without the lines whose only error is `(null)` (harness/app-recordings.md, "Step report")."""
    return "\n".join(line for line in text.split("\n")
                     if "error: (null)" not in line or "error: " in line.replace("error: (null)", ""))


def log_lines(path, prefix):
    data = run.read_regular(str(path), "app log")
    return [line.decode("utf-8") for line in data.split(b"\n")[:-1]
            if line.startswith(prefix.encode("utf-8"))]


def served_mark(exchange, index):
    """The file that says fixture `index` was served: to the running process, or, set aside by the
    runner before a relaunch, to an earlier one."""
    mark = exchange / ("served-%d" % index)
    earlier = exchange / ("earlier-served-%d" % index)
    return earlier if not os.path.lexists(mark) and os.path.lexists(earlier) else mark


def command(argv, timeout=900, env=None):
    status, out, err = run.tool([str(arg) for arg in argv], timeout=timeout, env=env)
    if status != 0:
        # Lines of no error would push the one that matters out of the end that is kept.
        said = without_null_errors(out + err)
        raise run.Stop(run.EXIT_FAILED, "%s failed (%s):\n%s" % (argv[0], status, run.shorten(said)))
    return out


def project_for(project, target_name, instrumentation, kit, exchange, pin):
    """Add a test target and link the recorder into the copied app project."""
    path = project / "project.pbxproj"
    doc = plistlib.loads(command(["plutil", "-convert", "xml1", "-o", "-", path]).encode())
    objects = doc["objects"]
    root_id = doc["rootObject"]
    root = objects[root_id]
    matches = [key for key in root["targets"] if objects[key]["name"] == target_name
               and objects[key]["productType"] == "com.apple.product-type.application"]
    if len(matches) != 1:
        raise ValueError("scenario target is not a unique application target")
    app_id = matches[0]
    app = objects[app_id]

    def add(isa, **fields):
        key = uuid.uuid4().hex[:24].upper()
        objects[key] = dict(isa=isa, **fields)
        return key

    def file(path, kind):
        ref = add("PBXFileReference", path=str(path), sourceTree="<absolute>", lastKnownFileType=kind)
        objects[root["mainGroup"]]["children"].append(ref)
        return add("PBXBuildFile", fileRef=ref)

    def phase(target, isa):
        return next(objects[key] for key in target["buildPhases"] if objects[key]["isa"] == isa)

    sources = phase(app, "PBXSourcesBuildPhase")["files"]
    for name, kind in (("Install.m", "sourcecode.c.objc"), ("Capture.swift", "sourcecode.swift"),
                       ("FixtureProtocol.swift", "sourcecode.swift")):
        sources.append(file(instrumentation / name, kind))
    resources = phase(app, "PBXResourcesBuildPhase")["files"]
    for name, kind in (("scenario.json", "text.json"), ("public-classes.txt", "text"), ("fixtures", "folder")):
        resources.append(file(exchange / name, kind))
    for key in objects[app["buildConfigurationList"]]["buildConfigurations"]:
        settings = objects[key]["buildSettings"]
        settings.update(PRODUCT_BUNDLE_IDENTIFIER=BUNDLE_ID, CODE_SIGNING_ALLOWED="NO",
                        ONLY_ACTIVE_ARCH="YES",
                        IPHONEOS_DEPLOYMENT_TARGET=pin["runtime"]["version"],
                        SWIFT_INCLUDE_PATHS=["$(inherited)", str(kit)],
                        OTHER_LDFLAGS=["$(inherited)", "-force_load", str(kit / "libProbeKit.a")])
        entitled = run.entitlement_build_settings(str(kit), BUNDLE_ID)
        settings["OTHER_LDFLAGS"] += entitled.pop("OTHER_LDFLAGS")[1:]
        settings.update(entitled)
    product = add("PBXFileReference", explicitFileType="wrapper.cfbundle", path="NashiScenario.xctest",
                  sourceTree="BUILT_PRODUCTS_DIR")
    objects[root["productRefGroup"]]["children"].append(product)
    test_sources = add("PBXSourcesBuildPhase", buildActionMask=2147483647,
                       files=[file(instrumentation / name, "sourcecode.swift") for name in
                              ("ScenarioTests.swift", "SnapshotSelection.swift")],
                       runOnlyForDeploymentPostprocessing=0)
    frameworks = add("PBXFrameworksBuildPhase", buildActionMask=2147483647, files=[], runOnlyForDeploymentPostprocessing=0)
    config = add("XCBuildConfiguration", name="Debug", buildSettings={
        "PRODUCT_NAME": "$(TARGET_NAME)", "PRODUCT_BUNDLE_IDENTIFIER": "dev.nashi.OracleScenarioTests",
        "GENERATE_INFOPLIST_FILE": "YES", "SWIFT_VERSION": "5.0", "TEST_TARGET_NAME": target_name,
        "CODE_SIGNING_ALLOWED": "NO", "SDKROOT": "iphonesimulator", "ONLY_ACTIVE_ARCH": "YES",
        "IPHONEOS_DEPLOYMENT_TARGET": pin["runtime"]["version"]})
    configs = add("XCConfigurationList", buildConfigurations=[config], defaultConfigurationName="Debug",
                  defaultConfigurationIsVisible=0)
    proxy = add("PBXContainerItemProxy", containerPortal=root_id, proxyType=1, remoteGlobalIDString=app_id,
                remoteInfo=target_name)
    dependency = add("PBXTargetDependency", target=app_id, targetProxy=proxy)
    test = add("PBXNativeTarget", name="NashiScenario", productName="NashiScenario", productReference=product,
               productType="com.apple.product-type.bundle.ui-testing", buildConfigurationList=configs,
               buildPhases=[test_sources, frameworks], buildRules=[], dependencies=[dependency])
    root["targets"].append(test)
    root.setdefault("attributes", {}).setdefault("TargetAttributes", {})[test] = {"TestTargetID": app_id}
    path.write_bytes(plistlib.dumps(doc))
    scheme = ET.Element("Scheme", version="1.7")
    def reference(parent, identifier, name, buildable):
        ET.SubElement(parent, "BuildableReference", BuildableIdentifier="primary",
                      BlueprintIdentifier=identifier, BuildableName=buildable, BlueprintName=name,
                      ReferencedContainer="container:" + project.name)
    build = ET.SubElement(scheme, "BuildAction", parallelizeBuildables="YES", buildImplicitDependencies="YES")
    entries = ET.SubElement(build, "BuildActionEntries")
    for identifier, name, product_name in ((app_id, target_name, objects[app["productReference"]]["path"]),
                                           (test, "NashiScenario", "NashiScenario.xctest")):
        entry = ET.SubElement(entries, "BuildActionEntry", buildForTesting="YES", buildForRunning="YES",
                              buildForProfiling="NO", buildForArchiving="NO", buildForAnalyzing="YES")
        reference(entry, identifier, name, product_name)
    action = ET.SubElement(scheme, "TestAction", buildConfiguration="Debug", shouldUseLaunchSchemeArgsEnv="NO")
    testable = ET.SubElement(ET.SubElement(action, "Testables"), "TestableReference", skipped="NO")
    reference(testable, test, "NashiScenario", "NashiScenario.xctest")
    environment = ET.SubElement(action, "EnvironmentVariables")
    for key, value in (("NASHI_SCENARIO_EXCHANGE", str(exchange)), ("NASHI_SCENARIO_LOCALE", pin["locale"]), ("NASHI_SCENARIO_TZ", pin["timezone"])):
        ET.SubElement(environment, "EnvironmentVariable", key=key, value=value, isEnabled="YES")
    schemes = project / "xcshareddata" / "xcschemes"
    schemes.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(scheme).write(schemes / "NashiScenario.xcscheme", encoding="utf-8", xml_declaration=True)


def unmatched_requests(exchange):
    requests = []
    for path in sorted(exchange.glob("unmatched-*.json")):
        value = run.strict_json(run.read_regular(str(path), "unmatched request"), "unmatched request")
        if (not isinstance(value, dict) or set(value) != {"method", "url"}
                or not all(isinstance(item, str) for item in value.values())):
            raise ValueError("invalid unmatched request: " + path.name)
        requests.append(value)
    return requests


def diagnostic_file(path):
    if not path.exists() and not path.is_symlink():
        return "(not recorded)"
    return run.read_regular(str(path), path.name).decode("utf-8", "replace")


def crash_paths(target):
    directory = Path.home() / "Library/Logs/DiagnosticReports"
    return set(directory.glob(target + "-*.ips")) | set(directory.glob("NashiScenario-Runner-*.ips"))


def own_crash_frames(frames, images, target):
    own_images = {target, target + ".debug.dylib", "NashiScenario", "NashiScenario.debug.dylib"}
    if not isinstance(frames, list):
        raise ValueError("invalid crash frame list")
    result = []
    for frame in frames:
        image_index = frame["imageIndex"]
        if type(image_index) is not int or image_index < 0:
            raise ValueError("invalid crash frame image index")
        image = images[image_index]
        if image.get("name") in own_images:
            result.append({"image": image["name"], "symbol": frame.get("symbol"),
                           "imageOffset": frame.get("imageOffset")})
    return result


def crash_diagnostics(paths, target):
    reports = []
    for path in sorted(paths):
        try:
            data = run.read_regular(str(path), "crash report").decode("utf-8")
            # An IPS report has a single-line metadata object before its JSON body.
            _, _, body = data.partition("\n")
            report = run.strict_json(body.encode(), "crash report")
            exception = report["exception"]
            termination = report["termination"]
            images = report["usedImages"]
            frames = []
            for thread in report["threads"]:
                frames.extend(own_crash_frames(thread.get("frames", []), images, target))
            summary = {"signal": exception.get("signal"), "exceptionType": exception.get("type"),
                       "termination": termination, "frames": frames}
            if "lastExceptionBacktrace" in report:
                summary["lastExceptionBacktrace"] = own_crash_frames(report["lastExceptionBacktrace"], images, target)
            reports.append(summary)
        except (ValueError, KeyError, TypeError, IndexError, UnicodeError) as error:
            reports.append({"report": path.name, "error": str(error)})
    return reports


def failed_wait_snapshot(exchange):
    marker = exchange / "failed-wait.txt"
    if not marker.exists() and not marker.is_symlink():
        return ""
    index = diagnostic_file(marker)
    if not re.fullmatch(r"[0-9]|[12][0-9]", index):
        raise ValueError("invalid failed wait step index")
    lines = ["In-process snapshot, step " + index + ":",
             diagnostic_file(exchange / ("scene-state-" + index + ".txt"))]
    path = exchange / ("tree-" + index + ".json")
    if not path.exists() and not path.is_symlink():
        return "\n".join(lines + ["(no window snapshot recorded)"]) + "\n"
    tree = run.strict_json(run.read_regular(str(path), "failed wait snapshot"), "failed wait snapshot")
    node = snapshot_value(tree)
    def number(value):
        return type(value) in (int, float) or value in ("NaN", "+Infinity", "-Infinity")
    def rectangle(value):
        return isinstance(value, list) and len(value) == 4 and all(number(n) for n in value)
    def visit(view, depth):
        if (not isinstance(view, dict) or not isinstance(view.get("class"), str)
                or not isinstance(view.get("children"), list)
                or type(view.get("isHidden")) is not bool
                or not number(view.get("alpha"))
                or not rectangle(view.get("frame")) or not rectangle(view.get("rootFrame"))):
            raise ValueError("invalid failed wait snapshot node")
        line = ("  " * depth + view["class"] + " frame=" + json.dumps(view["frame"])
                + " rootFrame=" + json.dumps(view["rootFrame"])
                + " hidden=" + json.dumps(view["isHidden"]) + " alpha=" + json.dumps(view["alpha"]))
        if "text" in view:
            text = view["text"]
            if not isinstance(text, dict) or "string" not in text or (text["string"] is not None
                    and not isinstance(text["string"], str)):
                raise ValueError("invalid failed wait snapshot text")
            line += " text=" + json.dumps(text["string"])
        lines.append(line)
        for child in view["children"]:
            visit(child, depth + 1)
    visit(node, 0)
    return "\n".join(lines) + "\n"


def snapshot_value(tree):
    if (not isinstance(tree, dict) or tree.get("schema") != run.RESULT_SCHEMA
            or tree.get("probe") != "App/Scenario/Step" or tree.get("screenshots") != []
            or not isinstance(tree.get("records"), list) or len(tree["records"]) != 1
            or not isinstance(tree["records"][0], dict)
            or tree["records"][0].get("kind") != "snapshot"
            or tree["records"][0].get("key") != "tree"
            or "value" not in tree["records"][0]):
        raise ValueError("invalid step snapshot")
    return tree["records"][0]["value"]


def failure_diagnostics(exchange, crashes, target, message):
    def diagnostic(read):
        try:
            return read()
        except ValueError as error:
            return "(could not read diagnostic: " + str(error) + ")"
    state = diagnostic(lambda: diagnostic_file(exchange / "app-state.txt"))
    unmatched = diagnostic(lambda: unmatched_requests(exchange))
    stderr = diagnostic(lambda: diagnostic_file(exchange / "app-stderr.txt"))
    action = exchange / "action-point.txt"
    point = diagnostic(lambda: diagnostic_file(action)) if action.exists() or action.is_symlink() else ""
    # What SpringBoard showed where a permission step found no button to tap.
    shown = exchange / "springboard.txt"
    alert = ""
    if shown.exists() or shown.is_symlink():
        lines = diagnostic(lambda: diagnostic_file(shown)).splitlines()
        # Its whole hierarchy is mostly containers of the home screen.
        named = [line for line in lines if any(kind in line for kind in ("Alert", "Sheet", "Button", "StaticText"))]
        alert = "SpringBoard:\n" + run.shorten("\n".join(named)) + "\n"
    return (point + alert + "App state: " + state + "\nUnmatched requests: " + json.dumps(unmatched)
            + "\nApp standard error:\n" + stderr + "\nCrash reports: "
            + json.dumps(crash_diagnostics(crashes, target)) + "\n"
            + diagnostic(lambda: failed_wait_snapshot(exchange)) + message)


def screen_labels(node):
    """The accessibility labels and texts of a snapshot's views that are not hidden, in order, once each."""
    found = []
    def visit(view):
        if view.get("isHidden") is True:
            return
        elements = [view.get("accessibility"), *view.get("accessibilityElements", [])]
        labels = [element.get("label") for element in elements if isinstance(element, dict)]
        if not any(labels) and isinstance(view.get("text"), dict):
            labels = [view["text"].get("string")]
        found.extend(label for label in labels if isinstance(label, str) and label and label not in found)
        for child in view.get("children", []):
            visit(child)
    visit(node)
    return found


def failure_header(exchange):
    """What a failed run's report begins with (harness/app-recordings.md, "Step report"): the step the
    test was at and the labels of the last tree the app gave; nothing where the test never ran."""
    state = exchange / "app-state.txt"
    if not state.exists() and not state.is_symlink():
        return ""
    try:
        step = re.match(r"([A-Za-z0-9_-]+): ", diagnostic_file(state))
        samples = {int(found[1]): path for path in exchange.glob("sample-tree-*.json")
                   if (found := re.fullmatch(r"sample-tree-([0-9]+)\.json", path.name))}
        if samples:
            last = samples[max(samples)]
            tree = run.strict_json(run.read_regular(str(last), "last snapshot"), "last snapshot")
            labels = screen_labels(snapshot_value(tree))
            lines = ["  " + json.dumps(label[:LABEL_LENGTH]) for label in labels[:LABEL_COUNT]] or ["  (none)"]
            if len(labels) > LABEL_COUNT:
                lines.append("  [%d more]" % (len(labels) - LABEL_COUNT))
        else:
            lines = ["  (no tree recorded)"]
    except (ValueError, TypeError, AttributeError, UnicodeError, OSError) as error:
        step, lines = None, ["  (could not read diagnostic: %s)" % error]
    return ("Failed step: %s\nLabels of the last tree the app showed:\n%s\n\n"
            % (step[1] if step else "(unknown)", "\n".join(lines)))


def take_screenshots(exchange, udid, done):
    """Answers the test's shot-request-<step> files with the simulator's screen until `done` is set."""
    index = 0
    while not done.wait(0.05):
        if not (exchange / ("shot-request-%d" % index)).exists():
            continue
        partial = exchange / "shot-partial.png"
        status, _, err = run.tool(["xcrun", "simctl", "io", udid, "screenshot", "--type=png", str(partial)], timeout=60)
        if status != 0:
            (exchange / "shot-error.txt").write_text("simctl io screenshot failed (%s): %s" % (status, run.shorten(err)))
            return
        os.replace(partial, exchange / ("shot-%d.png" % index))
        index += 1


class WindowDidNotTurn(run.Stop):
    """The runner stopped at an explicit windowMustFollow check."""

    def __init__(self, message, observation):
        super().__init__(run.EXIT_FAILED, message)
        self.observation = observation


def rotation_observation(exchange, step):
    name = "rotation-" + step["id"] + ".json"
    data = run.strict_json(run.read_regular(str(exchange / name), "rotation observation"), "rotation observation")
    if not run.scenario_rotation_valid({"rotation": data}, step, required=True):
        raise ValueError("invalid rotation observation for " + step["id"])
    return data


def window_failure(exchange, steps):
    marker = exchange / "window-did-not-turn.txt"
    if not os.path.lexists(marker):
        return None
    name = diagnostic_file(marker)
    step = next((step for step in steps if step["id"] == name and step.get("windowMustFollow")), None)
    if step is None:
        raise ValueError("invalid window turn diagnostic")
    observation = rotation_observation(exchange, dict(step, windowMustFollow=False))
    if run.scenario_rotation_valid({"rotation": observation}, step, required=True):
        raise ValueError("window turn diagnostic contradicts the observation")
    size = observation["windowAfter"] or observation["windowBefore"]
    dimensions = "%g by %g points" % tuple(size) if size else "unavailable"
    message = (f"{name}: The simulator's window did not turn to {step['orientation']}. "
               f"Window size: {dimensions}. Tap an app button that sets the supported orientations "
               "and calls requestGeometryUpdate on its window scene, then wait for a UIWindow of the turned size.")
    return WindowDidNotTurn(failure_header(exchange) + message, observation)


def execute(root, work, app_name, pin, limit=None, *, fixture=False, source_directory=None, screenshots=False,
            private=False, project_directory="", scenario=None):
    app = root / run.scenario_directory(app_name, fixture, source_directory)
    if project_directory and any(not part or part.startswith(".") for part in project_directory.split("/")):
        raise ValueError("invalid project directory")
    # A private app's scenario and fixtures are in its ignored directory, apart from its source.
    directory = app / "private" if private else app
    if scenario is not None:
        if not private or not re.fullmatch(r"[A-Za-z0-9_-]+", scenario):
            raise ValueError("invalid scenario name")
        directory = directory / "scenarios" / scenario
    doc, data = manifest(directory)
    if limit is not None and (type(limit) is not int or not 1 <= limit <= len(doc["steps"])):
        raise ValueError("invalid scenario step count")
    full_run = limit is None or limit == len(doc["steps"])
    doc["steps"] = doc["steps"][:limit]
    run.empty_directory(str(work))
    source = work / "src"
    shutil.copytree(app / "src", source)
    exchange = work / "exchange"
    exchange.mkdir()
    (exchange / "scenario.json").write_text(json.dumps(doc), encoding="utf-8")
    shutil.copytree(directory / "fixtures", exchange / "fixtures")
    (exchange / "public-classes.txt").write_text("\n".join(sorted(run.public_class_names(str(root)))) + "\n")
    kit = work / "kit"
    kit.mkdir()
    status, output = run.swiftc(pin, ["-parse-as-library", "-module-name", "ProbeKit", "-emit-module",
                                     "-emit-module-path", str(kit / "ProbeKit.swiftmodule"), "-emit-library",
                                     "-static", "-o", str(kit / "libProbeKit.a")] +
                               run.swift_sources(str(root / "conformance/ProbeKit/Sources"), "ProbeKit"))
    if status != 0:
        raise run.Stop(run.EXIT_FAILED, "ProbeKit did not build:\n" + run.shorten(output))
    project = source / project_directory / (GENERATED_PROJECT if doc["project"] == DESCRIPTION else doc["project"])
    project_for(project, doc["target"], root / "oracle/OracleHost/Sources/AppScenario", kit, exchange, pin)
    udid = run.prepare_simulator(pin)
    # Data an earlier run left would keep the app from asking for its fixtures.
    import app_tree
    app_tree.uninstall_if_present(udid, BUNDLE_ID)
    run.reset_keychain(udid)
    existing_crashes = crash_paths(doc["target"])
    done = threading.Event()
    photographer = threading.Thread(target=take_screenshots, args=(exchange, udid, done), daemon=True)
    if screenshots:
        (exchange / "screenshots").touch()
        photographer.start()
    try:
        command(["xcodebuild", "-project", project, "-scheme", "NashiScenario", "-destination",
                 "platform=iOS Simulator,id=" + udid, "-derivedDataPath", work / "derived",
                 "-packageCachePath", work / "package-cache",
                 "-clonedSourcePackagesDirPath", work / "source-packages",
                 "-parallel-testing-enabled", "NO", "test"], timeout=1500)
        required = (range(len(doc["fixtures"])) if full_run else
                    sorted({index for step in doc["steps"]
                            for index in step["wait"].get("snapshot", {}).get("fixtures", [])}))
        for index in required:
            fixture = doc["fixtures"][index]
            run.read_regular(str(served_mark(exchange, index)), "served fixture " + fixture["url"])
        snapshots = []
        for index, step in enumerate(doc["steps"]):
            tree = run.strict_json(run.read_regular(str(exchange / ("tree-%d.json" % index)), "step snapshot"), "step snapshot")
            try:
                value = snapshot_value(tree)
            except ValueError as error:
                raise ValueError("invalid step snapshot for " + step["id"]) from error
            record = {"id": step["id"], "tree": value}
            if step["action"] in LAUNCHES:
                held = run.read_regular(str(exchange / ("first-reading-%d.txt" % index)), "first reading")
                if held not in (b"true", b"false"):
                    raise ValueError("invalid first reading for " + step["id"])
                record["waitHeldAtFirstReading"] = held == b"true"
            if step["action"] == "rotate":
                record["rotation"] = rotation_observation(exchange, step)
            if "logPrefix" in doc:
                record["logs"] = log_lines(exchange / ("log-%d.txt" % index), doc["logPrefix"])
            if screenshots:
                record["screenshot"] = base64.b64encode((exchange / ("shot-%d.png" % index)).read_bytes()).decode()
            snapshots.append(record)
        return snapshots, run.sha256(data), unmatched_requests(exchange)
    except (run.Stop, ValueError) as error:
        if isinstance(error, run.Stop) and error.status == run.EXIT_FAILED:
            refusal = window_failure(exchange, doc["steps"])
            if refusal is not None:
                raise refusal from error
        served = [fixture["url"] for index, fixture in enumerate(doc["fixtures"])
                  if served_mark(exchange, index).is_file()]
        message = error.message if isinstance(error, run.Stop) else str(error)
        diagnostic = failure_diagnostics(exchange, crash_paths(doc["target"]) - existing_crashes,
                                         doc["target"], message + "\nServed fixtures: " + json.dumps(served))
        raise run.Stop(error.status if isinstance(error, run.Stop) else run.EXIT_FAILED,
                       failure_header(exchange) + diagnostic) from error
    finally:
        done.set()
        if screenshots:
            photographer.join()
            for path in exchange.glob("shot-*.png"):
                path.unlink()  # The Mac keeps no screenshot (PROMPT.md §7.8).
        app_tree.uninstall_if_present(udid, BUNDLE_ID)


def remove_inputs(args):
    """The source the run was sent and the work directory, which holds the copy it built."""
    source = args.root.resolve() / run.scenario_directory(args.app, args.fixture, args.source_directory) / "src"
    for path in (source, args.work.resolve()):
        if os.path.lexists(path):
            shutil.rmtree(path)


def main(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--work", required=True, type=Path)
    parser.add_argument("--app")
    parser.add_argument("--source-directory")
    parser.add_argument("--fixture", action="store_true")
    parser.add_argument("--steps", type=int, choices=range(1, 31))
    parser.add_argument("--screenshots", action="store_true")
    parser.add_argument("--private", action="store_true")
    parser.add_argument("--scenario")
    parser.add_argument("--project-directory", default="")
    parser.add_argument("--assets", action="store_true",
                        help="the app's source holds a scenario's assets: remove it and the work directory after the run")
    args = parser.parse_args(argv)
    result = {"result": 1, "ok": False}
    try:
        run.scenario_directory(args.app, args.fixture, args.source_directory)
        root, work = args.root.resolve(), args.work.resolve()
        pin, digest = run.load_pin(str(root))
        differences = run.environment_differences(str(root), pin)
        if differences:
            raise run.Stop(run.EXIT_ENVIRONMENT, "\n".join(differences))
        steps, scenario_digest, unmatched = execute(root, work, args.app, pin, args.steps, fixture=args.fixture, source_directory=args.source_directory,
                                                    screenshots=args.screenshots, private=args.private,
                                                    project_directory=args.project_directory, scenario=args.scenario)
        result.update(ok=True, exit=0, schema=run.RESULT_SCHEMA, oracle_env_sha256=digest,
                      scenario_sha256=scenario_digest, steps=steps, unmatched_requests=unmatched)
    except WindowDidNotTurn as error:
        result.update(exit=error.status, error=error.message, failure="windowDidNotTurn",
                      rotation=error.observation)
    except run.Stop as error:
        result.update(exit=error.status, error=error.message)
    except Exception as error:
        result.update(exit=run.EXIT_FAILED, error="%s: %s" % (type(error).__name__, error))
    finally:
        # Here, on the Mac, so that a run whose requester timed out or lost the connection removes them too.
        if args.assets:
            try:
                remove_inputs(args)
            except (OSError, ValueError) as error:
                result = {"result": 1, "ok": False, "exit": run.EXIT_FAILED,
                          "error": "removing the assets failed: %s\n%s" % (error, result.get("error", ""))}
    print(json.dumps(result, allow_nan=False))
    return result["exit"]
