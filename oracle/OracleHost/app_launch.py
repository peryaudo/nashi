# SPDX-License-Identifier: Apache-2.0
"""Standalone app launch log contract (oracle/README.md, version 1)."""
import argparse
import json
import os
from pathlib import Path
import plistlib
import re
import stat
import subprocess
import time

import run
from app_tree import uninstall_if_present

BUNDLE_ID = "dev.nashi.OracleLaunch"
PREFIX = "NASHI_LAUNCH: "
END = "NASHI_LAUNCH_ACTIVE"


def source_path(value):
    # Restrict jobs to app inputs, away from the oracle infrastructure and probes.
    if not isinstance(value, str) or not re.fullmatch(
            r"(?:apps|Tests|harness/tests|\.build/app-launch)/[A-Za-z0-9_./-]+", value):
        raise ValueError("app source must be a worktree-relative app directory")
    if any(part in ("", ".", "..") or (part.startswith(".") and part != ".build")
           for part in value.split("/")):
        raise ValueError("invalid app source path")
    return value


def source_digest(files):
    return run.sha256(json.dumps(sorted(files.items()), ensure_ascii=True).encode())


def fingerprint(directory):
    files = {}
    def visit(path):
        if not stat.S_ISDIR(path.lstat().st_mode):
            raise ValueError("app source directory must be a real directory")
        names = sorted(p for p in path.iterdir() if not p.name.startswith("."))
        if len({p.name.casefold() for p in names}) != len(names):
            raise ValueError("case-colliding app source entries")
        for child in names:
            if stat.S_ISDIR(child.lstat().st_mode):
                visit(child)
            else:
                files[child.relative_to(directory).as_posix()] = run.sha256(run.read_regular(child, "app source"))
    visit(directory)
    if not files:
        raise ValueError("empty app source")
    return source_digest(files)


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
    status, out, err = run.tool([
        "xcodebuild", "-project", str(projects[0]), "-target", projects[0].stem,
        "-configuration", "Debug", "-sdk", "iphonesimulator",
        "CONFIGURATION_BUILD_DIR=" + str(products), "SYMROOT=" + str(work / "build"),
        "OBJROOT=" + str(work / "objects"), "CODE_SIGNING_ALLOWED=NO",
        "IPHONEOS_DEPLOYMENT_TARGET=" + pin["runtime"]["version"],
        "PRODUCT_BUNDLE_IDENTIFIER=" + BUNDLE_ID], timeout=900)
    if status != 0:
        raise ValueError("app build failed: " + run.shorten(out + err))
    apps = list(products.glob("*.app"))
    if len(apps) != 1:
        raise ValueError("build must produce one application")
    info = plistlib.loads(run.read_regular(apps[0] / "Info.plist", "built app Info.plist"))
    if info.get("CFBundleIdentifier") != BUNDLE_ID:
        raise ValueError("built app has wrong bundle identifier")
    return apps[0]


def capture(app, work, pin):
    udid = run.prepare_simulator(pin)
    uninstall_if_present(udid, BUNDLE_ID)
    try:
        run.simctl(["install", udid, str(app)], "installing launch app")
    except BaseException:
        uninstall_if_present(udid, BUNDLE_ID)
        raise
    try:
        log = work / "console.log"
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
                    raise ValueError("launch console failed (status %d)" % status)
    finally:
        run.simctl(["uninstall", udid, BUNDLE_ID], "uninstalling launch app")


def validate_report(report, status, digest, environment):
    if (not isinstance(report, dict) or type(report.get("result")) is not int
            or report["result"] != 1 or type(report.get("exit")) is not int
            or report["exit"] != status or status not in (0, 2, 3, 4)
            or report.get("ok") is not (status == 0)):
        raise ValueError("invalid app-launch report")
    if status == 0:
        if (report.get("source_sha256") != digest or report.get("oracle_env_sha256") != environment
                or not isinstance(report.get("lines"), list)
                or any(not isinstance(line, str) or "\n" in line or "\r" in line for line in report["lines"])):
            raise ValueError("app-launch report has invalid inputs or lines")
    elif not isinstance(report.get("error"), str) or not report["error"]:
        raise ValueError("app-launch failure has no diagnostic")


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
        source = args.root.resolve() / source_path(args.source)
        digest = fingerprint(source)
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
