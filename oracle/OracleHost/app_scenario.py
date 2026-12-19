# SPDX-License-Identifier: Apache-2.0
"""App scenario version 1 (oracle/README.md)."""
import argparse
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import sys
import uuid
import xml.etree.ElementTree as ET

import run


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
                and value.get("type") in ("staticText", "button", "searchField", "image", "any")
                and not ("label" in value and "labelPrefix" in value)
                and all(isinstance(value[key], str) and value[key]
                        for key in ("label", "labelPrefix") if key in value))
    require(isinstance(doc, dict) and set(doc) == {"version", "project", "target", "fixtures", "steps"}
            and type(doc.get("version")) is int and doc["version"] == 1, "version or fields")
    require(isinstance(doc.get("project"), str) and doc["project"].endswith(".xcodeproj")
            and name(doc["project"][:-10]) and name(doc.get("target")), "project or target")
    require(isinstance(doc.get("fixtures"), list) and 0 < len(doc["fixtures"]) <= 1024, "fixtures")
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
    for index, step in enumerate(doc["steps"]):
        require(isinstance(step, dict) and name(step.get("id")) and step["id"] not in seen, "step id")
        seen.add(step["id"])
        action = step.get("action")
        require(action == "launch" if index == 0 else action in ("tap", "type"), "action")
        require(element(step.get("wait")), "wait element")
        fields = {"id", "action", "wait"}
        if index:
            fields.add("element")
            require(element(step.get("element")), "action element")
        if action == "type":
            fields.add("text")
            require(isinstance(step.get("text"), str) and step["text"], "typed text")
        require(set(step) == fields, "step fields")
    return doc, data


def command(argv, timeout=900, env=None):
    status, out, err = run.tool([str(arg) for arg in argv], timeout=timeout, env=env)
    if status != 0:
        raise run.Stop(run.EXIT_FAILED, "%s failed (%s):\n%s" % (argv[0], status, run.shorten(out + err)))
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
        settings.update(PRODUCT_BUNDLE_IDENTIFIER="dev.nashi.OracleScenario", CODE_SIGNING_ALLOWED="NO",
                        IPHONEOS_DEPLOYMENT_TARGET=pin["runtime"]["version"],
                        SWIFT_INCLUDE_PATHS=["$(inherited)", str(kit)],
                        OTHER_LDFLAGS=["$(inherited)", "-force_load", str(kit / "libProbeKit.a")])
    product = add("PBXFileReference", explicitFileType="wrapper.cfbundle", path="NashiScenario.xctest",
                  sourceTree="BUILT_PRODUCTS_DIR")
    objects[root["productRefGroup"]]["children"].append(product)
    test_sources = add("PBXSourcesBuildPhase", buildActionMask=2147483647,
                       files=[file(instrumentation / "ScenarioTests.swift", "sourcecode.swift")],
                       runOnlyForDeploymentPostprocessing=0)
    frameworks = add("PBXFrameworksBuildPhase", buildActionMask=2147483647, files=[], runOnlyForDeploymentPostprocessing=0)
    config = add("XCBuildConfiguration", name="Debug", buildSettings={
        "PRODUCT_NAME": "$(TARGET_NAME)", "PRODUCT_BUNDLE_IDENTIFIER": "dev.nashi.OracleScenarioTests",
        "GENERATE_INFOPLIST_FILE": "YES", "SWIFT_VERSION": "5.0", "TEST_TARGET_NAME": target_name,
        "CODE_SIGNING_ALLOWED": "NO", "SDKROOT": "iphonesimulator",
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


def execute(root, work, app_name, pin):
    directory = root / "apps" / app_name
    doc, data = manifest(directory)
    run.empty_directory(str(work))
    source = work / "src"
    shutil.copytree(directory / "src", source)
    exchange = work / "exchange"
    exchange.mkdir()
    (exchange / "scenario.json").write_bytes(data)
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
    project = source / doc["project"]
    project_for(project, doc["target"], root / "oracle/OracleHost/Sources/AppScenario", kit, exchange, pin)
    udid = run.prepare_simulator(pin)
    # The unique bundle id keeps the app's data separate from regular oracle apps.
    import app_tree
    app_tree.BUNDLE_ID = "dev.nashi.OracleScenario"
    app_tree.uninstall_if_present(udid)
    try:
        command(["xcodebuild", "-project", project, "-scheme", "NashiScenario", "-destination",
                 "platform=iOS Simulator,id=" + udid, "-derivedDataPath", work / "derived",
                 "-packageCachePath", work / "package-cache",
                 "-clonedSourcePackagesDirPath", work / "source-packages",
                 "-parallel-testing-enabled", "NO", "test"], timeout=1500)
        for index, fixture in enumerate(doc["fixtures"]):
            run.read_regular(str(exchange / ("served-%d" % index)), "served fixture " + fixture["url"])
        snapshots = []
        for index, step in enumerate(doc["steps"]):
            tree = run.strict_json(run.read_regular(str(exchange / ("tree-%d.json" % index)), "step snapshot"), "step snapshot")
            if (tree.get("schema") != run.RESULT_SCHEMA or tree.get("probe") != "App/Scenario/Step"
                    or tree.get("screenshots") != [] or len(tree.get("records", [])) != 1
                    or tree["records"][0].get("kind") != "snapshot" or tree["records"][0].get("key") != "tree"):
                raise ValueError("invalid step snapshot for " + step["id"])
            snapshots.append({"id": step["id"], "tree": tree["records"][0]["value"]})
        return snapshots, run.sha256(data)
    except run.Stop as error:
        served = [fixture["url"] for index, fixture in enumerate(doc["fixtures"])
                  if (exchange / ("served-%d" % index)).is_file()]
        raise run.Stop(error.status, error.message + "\nServed fixtures: " + json.dumps(served)) from error
    finally:
        app_tree.uninstall_if_present(udid)


def main(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--work", required=True, type=Path)
    parser.add_argument("--app", required=True)
    args = parser.parse_args(argv)
    result = {"result": 1, "ok": False}
    try:
        if not re.fullmatch(r"[A-Za-z0-9_-]+", args.app):
            raise ValueError("invalid app name")
        root, work = args.root.resolve(), args.work.resolve()
        pin, digest = run.load_pin(str(root))
        differences = run.environment_differences(str(root), pin)
        if differences:
            raise run.Stop(run.EXIT_ENVIRONMENT, "\n".join(differences))
        steps, scenario_digest = execute(root, work, args.app, pin)
        result.update(ok=True, exit=0, schema=run.RESULT_SCHEMA, oracle_env_sha256=digest,
                      scenario_sha256=scenario_digest, steps=steps)
    except run.Stop as error:
        result.update(exit=error.status, error=error.message)
    except Exception as error:
        result.update(exit=run.EXIT_FAILED, error="%s: %s" % (type(error).__name__, error))
    print(json.dumps(result, allow_nan=False))
    return result["exit"]
