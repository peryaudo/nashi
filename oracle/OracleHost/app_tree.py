#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Mac side of the app-tree job, version 1 (oracle/README.md)."""
import argparse
import json
import os
import platform
import plistlib
import re
import subprocess
import sys
import time

import run

BUNDLE_ID = "dev.nashi.OracleAppTree"


def build(root, work, pin, source, keychain=False):
    kit = run.swift_sources(os.path.join(root, "conformance", "ProbeKit", "Sources"), "ProbeKit")
    status, output = run.swiftc(pin, ["-parse-as-library", "-module-name", "ProbeKit", "-emit-module",
                                    "-emit-module-path", os.path.join(work, "ProbeKit.swiftmodule"),
                                    "-emit-library", "-static", "-o", os.path.join(work, "libProbeKit.a")] + kit)
    if status != 0:
        raise run.Stop(run.EXIT_FAILED, "ProbeKit did not build:\n" + run.shorten(output))
    capture = os.path.join(root, "oracle", "OracleHost", "Sources", "AppTree")
    machine = {"arm64": "arm64", "aarch64": "arm64", "x86_64": "x86_64"}.get(platform.machine())
    if machine is None:
        raise run.Stop(run.EXIT_FAILED, "unsupported simulator architecture")
    target = "%s-apple-ios%s-simulator" % (machine, pin["runtime"]["version"])
    obj = os.path.join(work, "Capture.o")
    status, out, err = run.tool(["xcrun", "--sdk", "iphonesimulator", "clang", "-target", target,
                                 "-c", os.path.join(capture, "Capture.c"), "-o", obj])
    if status != 0:
        raise run.Stop(run.EXIT_FAILED, "capture constructor did not build:\n" + run.shorten(err or out))
    app = os.path.join(work, run.APP_NAME + ".app")
    os.mkdir(app)
    main = os.path.join(work, "main.swift")
    with open(main, "wb") as stream:
        stream.write(source)
    args = ["-module-name", run.APP_NAME] + run.probekit_link_arguments(work) + ["-o", os.path.join(app, run.APP_NAME),
            main, os.path.join(capture, "Capture.swift"), obj]
    if keychain:
        # As the probe host's variant is linked.
        args += run.entitlement_link_arguments(work, BUNDLE_ID)
    status, output = run.swiftc(pin, args)
    if status != 0:
        # Swift supports both a top-level entry point and an @main declaration.
        status, library_output = run.swiftc(pin, ["-parse-as-library"] + args)
        if status != 0:
            raise run.Stop(run.EXIT_FAILED, "the app did not build:\n" + run.shorten(output + "\n" + library_output))
    run.bundle(root, pin, app, run.public_class_names(root), bundle_id=BUNDLE_ID)
    return app


def uninstall_if_present(udid, bundle_id):
    """List installed apps first, so an absent app is distinct from a failed uninstall."""
    listed = run.simctl(["listapps", udid], "listing installed apps")
    converted = subprocess.run(["plutil", "-convert", "xml1", "-o", "-", "-"], input=listed.encode("utf-8"),
                               capture_output=True, timeout=60)
    if converted.returncode != 0:
        raise run.Stop(run.EXIT_FAILED, "installed apps could not be read: " + converted.stderr.decode("utf-8", "replace"))
    apps = plistlib.loads(converted.stdout)
    if not isinstance(apps, dict):
        raise ValueError("installed apps is not a dictionary")
    if bundle_id in apps:
        run.simctl(["uninstall", udid, bundle_id], "uninstalling the earlier app")


def capture(pin, app, keychain=False):
    udid = run.prepare_simulator(pin)
    uninstall_if_present(udid, BUNDLE_ID)
    if keychain:
        run.reset_keychain(udid)
    try:
        run.simctl(["install", udid, app], "installing the app-tree app")
    except BaseException:
        uninstall_if_present(udid, BUNDLE_ID)
        raise
    try:
        return capture_installed(pin, udid)
    finally:
        run.simctl(["uninstall", udid, BUNDLE_ID], "uninstalling the app-tree app")


def capture_installed(pin, udid):
    container = run.simctl(["get_app_container", udid, BUNDLE_ID, "data"], "finding the app-tree data container").strip()
    if not os.path.isabs(container) or not os.path.isdir(container):
        raise run.Stop(run.EXIT_FAILED, "the app-tree data container is not a directory")
    path = os.path.join(container, "tmp", "nashi-app-tree.json")
    if os.path.lexists(path):
        raise run.Stop(run.EXIT_FAILED, "a fresh app-tree container already has a capture")
    environment = dict(os.environ, SIMCTL_CHILD_TZ=pin["timezone"])
    language = re.split(r"[_-]", pin["locale"])[0]
    status, out, err = run.tool(["xcrun", "simctl", "launch", "--terminate-running-process", udid, BUNDLE_ID,
                                 "-AppleLocale", pin["locale"], "-AppleLanguages", "(%s)" % language], env=environment)
    if status != 0:
        raise run.Stop(run.EXIT_FAILED, "launching the app failed:\n" + run.shorten(err or out))
    deadline = time.monotonic() + 30
    while not os.path.lexists(path):
        if time.monotonic() >= deadline:
            raise run.Stop(run.EXIT_FAILED, "the app did not capture a key window within 30 seconds")
        time.sleep(0.05)
    document = run.strict_json(run.read_regular(path, "the app-tree capture"), "the app-tree capture")
    if (not isinstance(document, dict) or type(document.get("schema")) is not int
            or document["schema"] != run.RESULT_SCHEMA or document.get("probe") != "App/Tree/KeyWindow"
            or document.get("screenshots") != []):
        raise ValueError("the app-tree capture has the wrong schema or identity")
    records = document.get("records")
    if (not isinstance(records, list) or len(records) != 1 or not isinstance(records[0], dict)
            or records[0].get("kind") != "snapshot" or records[0].get("key") != "tree"
            or not isinstance(records[0].get("value"), dict)):
        raise ValueError("the app-tree capture must contain one tree snapshot")
    return records[0]["value"]


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True)
    parser.add_argument("--work", required=True)
    parser.add_argument("--keychain", action="store_true")
    args = parser.parse_args(argv)
    result = {"result": 1, "ok": False}
    try:
        pin, digest = run.load_pin(args.root)
        differences = run.environment_differences(args.root, pin)
        if differences:
            raise run.Stop(run.EXIT_ENVIRONMENT, "\n".join(differences))
        source = run.read_regular(os.path.join(args.root, "oracle", "app-source.swift"), "the app source")
        run.empty_directory(args.work)
        app = build(args.root, args.work, pin, source, args.keychain)
        tree = capture(pin, app, args.keychain)
        result.update(ok=True, exit=0, schema=run.RESULT_SCHEMA, source_sha256=run.sha256(source),
                      oracle_env_sha256=digest, tree=tree)
    except run.Stop as error:
        result.update(exit=error.status, error=error.message)
    except Exception as error:
        result.update(exit=run.EXIT_FAILED, error="%s: %s" % (type(error).__name__, error))
    print(json.dumps(result, allow_nan=False))
    return result["exit"]


if __name__ == "__main__":
    sys.exit(main())
