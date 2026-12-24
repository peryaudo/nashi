# SPDX-License-Identifier: Apache-2.0
"""Standalone app launch log contract (oracle/README.md, version 1)."""
import argparse
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import time

import run
from app_tree import uninstall_if_present

BUNDLE_ID = "dev.nashi.OracleLaunch"
PREFIX = "NASHI_LAUNCH: "
END = "NASHI_LAUNCH_ACTIVE"


def records(data):
    # Only complete, explicitly app-owned lines participate in the log.
    lines = data.split(b"\n")[:-1]
    result = []
    for line in lines:
        line = line.removesuffix(b"\r")
        if line == END.encode():
            return result
        if line.startswith(PREFIX.encode()):
            result.append(line[len(PREFIX):].decode("utf-8"))

    return None


def wait_log(path, process=None, timeout=30):
    deadline = time.monotonic() + timeout
    while True:
        data = b""
        if os.path.lexists(path):
            data = run.read_regular(path, "app launch log")
            captured = records(data)
            if captured is not None:
                return captured
        if process is not None and process.poll() is not None:
            raise ValueError("app console exited before its active marker (status %s)" % process.returncode)
        if time.monotonic() >= deadline:
            tail = run.shorten(data.decode("utf-8", "replace")) if data else "(no log)"
            raise ValueError("app did not log its active marker within %d seconds:\n%s" % (timeout, tail))
        time.sleep(0.05)


def build(source, work, pin):
    projects = sorted(source.glob("*.xcodeproj"))
    if len(projects) != 1 or not projects[0].is_dir():
        raise ValueError("source must contain exactly one Xcode project")
    products = work / "products"
    settings = run.entitlement_build_settings(str(work), BUNDLE_ID)
    status, out, err = run.tool([
        "xcodebuild", "-project", str(projects[0]), "-target", projects[0].stem,
        "-configuration", "Debug", "-sdk", "iphonesimulator",
        "CONFIGURATION_BUILD_DIR=" + str(products), "SYMROOT=" + str(work / "build"),
        "OBJROOT=" + str(work / "objects"), "CODE_SIGNING_ALLOWED=NO",
        "IPHONEOS_DEPLOYMENT_TARGET=" + pin["runtime"]["version"],
        "PRODUCT_BUNDLE_IDENTIFIER=" + BUNDLE_ID]
        + [name + "=" + (value if isinstance(value, str) else " ".join(value)) for name, value in settings.items()],
        timeout=900)
    if status != 0:
        raise ValueError("app build failed: " + run.shorten(out + err))
    apps = list(products.glob("*.app"))
    if len(apps) != 1:
        raise ValueError("build must produce one application")
    info = plistlib.loads(run.read_regular(apps[0] / "Info.plist", "built app Info.plist"))
    if info.get("CFBundleIdentifier") != BUNDLE_ID:
        raise ValueError("built app has wrong bundle identifier")
    return apps[0]


class Refused(Exception):
    """The launch console ended with a failure."""
    def __init__(self, status, name, console):
        super().__init__("launch console failed (status %d), %s:\n%s" % (status, name, run.shorten(console) or "(no log)"))
        self.status, self.console = status, console


def launch(udid, log, pin):
    """One launch; the lines logged up to the active marker."""
    language = re.split(r"[_-]", pin["locale"])[0]
    with log.open("xb") as output:
        process = subprocess.Popen(["xcrun", "simctl", "launch", "--console",
            "--terminate-running-process", udid, BUNDLE_ID, "-AppleLocale", pin["locale"],
            "-AppleLanguages", "(%s)" % language], stdin=subprocess.DEVNULL,
            stdout=output, stderr=subprocess.STDOUT,
            env=dict(os.environ, SIMCTL_CHILD_TZ=pin["timezone"]))
        try:
            return wait_log(log, process)
        finally:
            status = process.poll()
            if status is None:
                try:
                    run.simctl(["terminate", udid, BUNDLE_ID], "terminating launch app")
                    process.wait(timeout=10)
                finally:
                    if process.poll() is None:
                        process.kill()
                        process.wait()
            elif status != 0:
                raise Refused(status, log.name, run.read_regular(log, "launch console").decode("utf-8", "replace"))


def capture(app, work, pin):
    udid = run.prepare_simulator(pin)
    log = work / "console.log"
    uninstall_if_present(udid, BUNDLE_ID)
    run.reset_keychain(udid)
    try:
        run.simctl(["install", udid, str(app)], "installing launch app")
    except BaseException:
        uninstall_if_present(udid, BUNDLE_ID)
        raise
    try:
        removed = 0
        while True:
            log.unlink(missing_ok=True)
            try:
                return launch(udid, log, pin)
            except Refused as error:
                # A launch console that ended badly leaves its FIFO, which a later launch can meet.
                if removed >= run.STALE_CONSOLES or not run.remove_stale_console(udid, pin, error.status, error.console):
                    raise ValueError(str(error)) from None  # the report names the type
                removed += 1
    finally:
        run.simctl(["uninstall", udid, BUNDLE_ID], "uninstalling launch app")


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--work", required=True, type=Path)
    parser.add_argument("--source", required=True)
    args = parser.parse_args(argv)
    result = {"result": 1, "ok": False}
    try:
        pin, environment = run.load_pin(args.root)
        differences = run.environment_differences(args.root, pin)
        if differences:
            raise run.Stop(run.EXIT_ENVIRONMENT, "\n".join(differences))
        source = args.root.resolve() / run.launch_source_path(args.source)
        digest = run.launch_fingerprint(source)
        work = args.work.resolve()
        run.empty_directory(work)
        app = build(source, work, pin)
        lines = capture(app, work, pin)
        result.update(ok=True, exit=0, source_sha256=digest, oracle_env_sha256=environment, lines=lines)
    except run.Stop as error:
        result.update(exit=error.status, error=error.message)
    except Exception as error:
        result.update(exit=run.EXIT_FAILED, error=f"{type(error).__name__}: {error}")
    print(json.dumps(result, allow_nan=False))
    return result["exit"]
