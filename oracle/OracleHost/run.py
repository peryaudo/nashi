#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The oracle run (PROMPT.md §7.2), started on the Mac by oracle/run.sh.

    oracle/run.sh [--root <dir>] [--out <dir>] [--work <dir>] [--timeout <seconds>]
                  [--ids-file <file>] [<probe-id>...]

oracle/OracleHost/README.md is the statement of everything this program shares with another:
the command line and exit statuses, the report, the plan and journal of the host app, and what
is written where. This file follows that document; the tests hold it to it.

Written for the Python 3.9 that comes with Xcode: no syntax or library newer than that.
"""
import argparse
import hashlib
import json
import math
import os
import platform
import plistlib
import re
import shutil
import stat
import subprocess
import sys
import traceback

REPORT_VERSION = 1
PLAN_VERSION = 1
RESULT_SCHEMA = 1
TABLE_FORMAT = 2
RUNS = 3

EXIT_GOLDENS = 0
EXIT_NO_GOLDEN = 1
EXIT_UNUSABLE = 2
EXIT_ENVIRONMENT = 3
EXIT_FAILED = 4

STATUSES = ("golden", "quarantined", "build_error", "crash", "timeout", "error")
BUNDLE_ID = "dev.nashi.OracleHost"
APP_NAME = "OracleHost"
QUARANTINE_NOTE = "oracle: %d runs did not agree" % RUNS
PROBE_ID = re.compile(r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*/[A-Za-z0-9_]+\Z")
DIAGNOSTIC = re.compile(r"(?P<path>/[^:\n]*):(?P<line>\d+):(?P<column>\d+): (?P<kind>error|warning|note): ")
UNPLACED_ERROR = re.compile(r"(<unknown>:0: )?error: ")
MAX_FILE = 16 * 1024 * 1024
MAX_TEXT = 16000
MAX_TIMEOUT = 600.0
LAUNCH_ALLOWANCE = 120.0
BUILD_ROUNDS = 8
HERE = os.path.dirname(os.path.abspath(__file__))


class Stop(Exception):
    """Ends the run with an exit status and one message."""

    def __init__(self, status, message):
        Exception.__init__(self, message)
        self.status = status
        self.message = message


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def shorten(text):
    text = text.strip("\n")
    return text if len(text) <= MAX_TEXT else "[...]\n" + text[-MAX_TEXT:]


def read_regular(path, what):
    """The bytes of a regular file. A link, a directory, a FIFO, or a device is never opened."""
    try:
        info = os.lstat(path)
    except OSError as error:
        raise ValueError("%s: %s cannot be examined (%s)" % (path, what, type(error).__name__))
    if not stat.S_ISREG(info.st_mode):
        raise ValueError("%s: %s is not a regular file" % (path, what))
    if info.st_size > MAX_FILE:
        raise ValueError("%s: %s is larger than 16 MiB" % (path, what))
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(fd, "rb") as f:
            return f.read(MAX_FILE + 1)
    except OSError as error:
        raise ValueError("%s: %s cannot be read (%s)" % (path, what, type(error).__name__))


def strict_json(data, what):
    """A JSON document in which no object states a key twice and no literal is outside JSON."""
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise ValueError("%s states the key %r twice" % (what, key))
            result[key] = value
        return result

    def constant(name):
        raise ValueError("%s holds %s, which is not JSON" % (what, name))

    try:
        return json.loads(data.decode("utf-8"), object_pairs_hook=pairs, parse_constant=constant)
    except UnicodeDecodeError:
        raise ValueError("%s is not UTF-8" % what)
    except json.JSONDecodeError as error:
        raise ValueError("%s is not JSON (%s)" % (what, error.msg))
    except RecursionError:
        raise ValueError("%s is nested too deeply" % what)


def tool(argv, timeout=300, env=None):
    """Runs a tool without input. Returns (status, standard output, standard error); the status
    is None when the tool is missing or did not finish in time."""
    try:
        done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, env=env)
    except FileNotFoundError:
        return None, "", "%s: not found" % argv[0]
    except subprocess.TimeoutExpired as error:
        return None, (error.stdout or b"").decode("utf-8", "replace"), "%s: no answer within %ds" % (" ".join(argv[:3]), timeout)
    except OSError as error:
        return None, "", "%s: %s" % (argv[0], type(error).__name__)
    return done.returncode, done.stdout.decode("utf-8", "replace"), done.stderr.decode("utf-8", "replace")


# ---- ORACLE_ENV.json and the environment (§7.2 step 6) ----

ENV_STRINGS = (
    ("xcode", "version"), ("xcode", "build"), ("macos", "version"), ("macos", "build"), ("oracle_swift",),
    ("runtime", "name"), ("runtime", "version"), ("runtime", "build"), ("runtime", "identifier"),
    ("device", "name"), ("device", "identifier"), ("device", "simulator_name"), ("locale",), ("timezone",),
    ("test_fonts", "regular", "file"), ("test_fonts", "regular", "sha256"),
    ("test_fonts", "bold", "file"), ("test_fonts", "bold", "sha256"),
)


def load_pin(root):
    path = os.path.join(root, "oracle", "ORACLE_ENV.json")
    try:
        data = read_regular(path, "the pinned environment")
        pin = strict_json(data, "oracle/ORACLE_ENV.json")
    except ValueError as error:
        raise Stop(EXIT_UNUSABLE, str(error))
    for keys in ENV_STRINGS:
        value = pin
        for key in keys:
            value = value.get(key) if isinstance(value, dict) else None
        if not isinstance(value, str) or not value or "\n" in value:
            raise Stop(EXIT_UNUSABLE, "oracle/ORACLE_ENV.json: %s is missing or not a string" % ".".join(keys))
    if not re.match(r"\d+(\.\d+){0,2}\Z", pin["runtime"]["version"]):
        raise Stop(EXIT_UNUSABLE, "oracle/ORACLE_ENV.json: runtime.version is not a version number")
    for face in ("regular", "bold"):
        name = pin["test_fonts"][face]["file"]
        parts = name.split("/")
        if os.path.isabs(name) or any(part in ("", ".", "..") for part in parts):
            raise Stop(EXIT_UNUSABLE, "oracle/ORACLE_ENV.json: test_fonts.%s.file is not a path inside the repository" % face)
    return pin, sha256(data)


def observe(argv, pattern, what, differences):
    status, out, err = tool(argv)
    found = re.search(pattern, out) if status == 0 else None
    if not found:
        differences.append("%s cannot be observed: `%s` gave %s" % (what, " ".join(argv), shorten(err or out) or "nothing"))
        return None
    return found.group(1)


def simctl_list(kind, differences):
    status, out, err = tool(["xcrun", "simctl", "list", kind, "-j"])
    if status == 0:
        try:
            listed = strict_json(out.encode("utf-8"), "simctl list %s" % kind).get(kind)
            if isinstance(listed, (list, dict)):
                return listed
        except (ValueError, AttributeError):
            pass
    differences.append("the simulator's %s cannot be listed: %s" % (kind, shorten(err or out) or "nothing"))
    return None


def named_devices(devices, name):
    """Every simulator device of that name, as (runtime identifier, device)."""
    found = []
    for runtime, entries in sorted(devices.items()):
        for device in entries if isinstance(entries, list) else []:
            if isinstance(device, dict) and device.get("name") == name:
                found.append((runtime, device))
    return found


def device_differences(pin, devices):
    """What is wrong with the devices that carry the dedicated device's name; none is not wrong."""
    name = pin["device"]["simulator_name"]
    found = named_devices(devices, name)
    if len(found) > 1:
        return ["%d simulator devices are named %s; the dedicated device must be the only one" % (len(found), name)]
    differences = []
    for runtime, device in found:
        if runtime != pin["runtime"]["identifier"]:
            differences.append("the device %s runs %s, pinned is %s" % (name, runtime, pin["runtime"]["identifier"]))
        if device.get("deviceTypeIdentifier") != pin["device"]["identifier"]:
            differences.append("the device %s is a %s, pinned is %s" % (name, device.get("deviceTypeIdentifier"), pin["device"]["identifier"]))
        if device.get("isAvailable") is not True:
            differences.append("the device %s is not available" % name)
        if not isinstance(device.get("udid"), str) or not re.match(r"[A-Za-z0-9-]+\Z", device.get("udid")):
            differences.append("the device %s has no usable identifier" % name)
    return differences


def environment_differences(root, pin):
    """Every disagreement between ORACLE_ENV.json and what the machine says of itself."""
    differences = []

    def same(what, actual, pinned):
        if actual != pinned:
            differences.append("%s is %s, pinned is %s" % (what, actual, pinned))

    def observed(what, argv, pattern, pinned):
        actual = observe(argv, pattern, what, differences)
        if actual is not None:  # observe() has recorded what cannot be observed
            same(what, actual, pinned)

    def stated(what, entry, key, pinned):
        if not isinstance(entry.get(key), str):
            differences.append("%s cannot be observed: simctl states no string \"%s\" for %s" % (what, key, entry.get("identifier")))
        else:
            same(what, entry[key], pinned)

    observed("the Xcode version", ["xcodebuild", "-version"], r"(?m)^Xcode (\S+)$", pin["xcode"]["version"])
    observed("the Xcode build", ["xcodebuild", "-version"], r"(?m)^Build version (\S+)$", pin["xcode"]["build"])
    observed("the macOS version", ["sw_vers", "-productVersion"], r"\A(\S+)\s*\Z", pin["macos"]["version"])
    observed("the macOS build", ["sw_vers", "-buildVersion"], r"\A(\S+)\s*\Z", pin["macos"]["build"])
    observed("the Swift version", ["xcrun", "swiftc", "--version"], r"Apple Swift version (\S+)", pin["oracle_swift"])

    runtimes = simctl_list("runtimes", differences)
    if runtimes is not None:
        matching = [r for r in runtimes if isinstance(r, dict) and r.get("identifier") == pin["runtime"]["identifier"]]
        if len(matching) != 1:
            differences.append("%d installed runtimes have the pinned identifier %s" % (len(matching), pin["runtime"]["identifier"]))
        else:
            stated("the runtime's name", matching[0], "name", pin["runtime"]["name"])
            stated("the runtime's version", matching[0], "version", pin["runtime"]["version"])
            stated("the runtime's build", matching[0], "buildversion", pin["runtime"]["build"])
            if matching[0].get("isAvailable") is not True:
                differences.append("the pinned runtime is not available")
    types = simctl_list("devicetypes", differences)
    if types is not None:
        matching = [t for t in types if isinstance(t, dict) and t.get("identifier") == pin["device"]["identifier"]]
        if len(matching) != 1:
            differences.append("%d device types have the pinned identifier %s" % (len(matching), pin["device"]["identifier"]))
        else:
            stated("the device type's name", matching[0], "name", pin["device"]["name"])
    devices = simctl_list("devices", differences)
    if devices is not None:
        differences.extend(device_differences(pin, devices))

    for face in ("regular", "bold"):
        font = pin["test_fonts"][face]
        try:
            same("the SHA-256 of %s" % font["file"], sha256(read_regular(os.path.join(root, font["file"]), "the test font")), font["sha256"])
        except ValueError as error:
            differences.append(str(error))
    return differences


# ---- The probes asked for ----

def registry(root, python):
    """The table of tools/gen-registry as JSON: every probe of the tree by id."""
    status, out, err = tool([python, os.path.join(root, "tools", "gen-registry"), "--root", root, "--format", "json"])
    if status != 0:
        raise Stop(EXIT_UNUSABLE, "tools/gen-registry refused the probe tree:\n%s" % shorten(err or out))
    try:
        table = strict_json(out.encode("utf-8"), "the table of tools/gen-registry")
        if table.get("schema") != TABLE_FORMAT:
            raise ValueError("the table of tools/gen-registry is not of format %d" % TABLE_FORMAT)
        rows = {}
        for row in table["probes"]:
            if not (isinstance(row["id"], str) and isinstance(row["path"], str) and isinstance(row["holdout"], bool)) or row["id"] in rows:
                raise ValueError("the table of tools/gen-registry has a row that cannot be used")
            rows[row["id"]] = row
        return rows
    except (ValueError, KeyError, TypeError, AttributeError) as error:
        raise Stop(EXIT_FAILED, str(error))


def requested_ids(args):
    ids = list(args.probes)
    if args.ids_file is not None:
        try:
            text = read_regular(args.ids_file, "the list of probe ids").decode("utf-8")
        except (ValueError, UnicodeDecodeError) as error:
            raise Stop(EXIT_UNUSABLE, str(error))
        ids.extend(line.strip() for line in text.splitlines() if line.strip())
    if not ids:
        raise Stop(EXIT_UNUSABLE, "no probe id was given")
    seen = set()
    for identifier in ids:
        if not PROBE_ID.match(identifier):
            raise Stop(EXIT_UNUSABLE, "%r is not a probe id <Module>/<Area>/<name>" % identifier)
        if identifier in seen:
            raise Stop(EXIT_UNUSABLE, "the probe %s was asked for twice" % identifier)
        seen.add(identifier)
    return sorted(ids)


class Probe:
    def __init__(self, identifier, holdout, source):
        self.id = identifier
        self.holdout = holdout
        self.source = source
        self.digest = sha256(source)
        self.status = None
        self.detail = ""
        self.documents = []
        self.screenshots = []
        self.golden = None

    def settle(self, status, detail=""):
        if self.status is None:
            self.status = status
            self.detail = shorten(detail)

    def staged(self):
        return os.path.join("conformance", "holdout" if self.holdout else "probes", self.id + ".swift")


# ---- Building OracleHost.app (§7.2 step 1) ----

def empty_directory(path):
    if os.path.islink(path) or (os.path.lexists(path) and not os.path.isdir(path)):
        raise Stop(EXIT_FAILED, "%s is in the way and is not a directory" % path)
    if os.path.isdir(path):
        shutil.rmtree(path)
    os.makedirs(path)


def swift_sources(directory, what):
    try:
        names = sorted(name for name in os.listdir(directory) if name.endswith(".swift") and not name.startswith("."))
    except OSError:
        names = []
    if not names:
        raise Stop(EXIT_FAILED, "%s has no Swift sources in %s" % (what, directory))
    return [os.path.join(directory, name) for name in names]


def swiftc(pin, arguments):
    machine = {"arm64": "arm64", "aarch64": "arm64", "x86_64": "x86_64"}.get(platform.machine())
    if machine is None:
        raise Stop(EXIT_FAILED, "this machine (%s) builds for no simulator" % platform.machine())
    target = "%s-apple-ios%s-simulator" % (machine, pin["runtime"]["version"])
    status, out, err = tool(["xcrun", "--sdk", "iphonesimulator", "swiftc", "-target", target, "-swift-version", "6", "-Onone",
                             "-diagnostic-style=llvm"] + arguments, timeout=3600)
    return status, (out + err)


def blame(log, stage, table_path, probes):
    """The diagnostics of a failed build by the probe they are about, and whether an error is
    about something that is not a probe. A diagnostic is about the probe whose source it is in,
    or whose row of the registration table it is in."""
    by_path = {os.path.join(stage, probe.staged()): probe.id for probe in probes}
    try:
        with open(table_path, encoding="utf-8") as f:
            rows = f.read().splitlines()
    except OSError:
        rows = []
    blocks = []
    for line in log.splitlines():
        header = DIAGNOSTIC.match(line)
        if header:
            owner = by_path.get(header.group("path"))
            number = int(header.group("line"))
            if owner is None and header.group("path") == table_path and 1 <= number <= len(rows):
                named = [probe.id for probe in probes if '"%s"' % probe.id in rows[number - 1]]
                owner = named[0] if len(named) == 1 else None
            if header.group("kind") == "note" and blocks:
                owner = blocks[-1][0]  # a note belongs to the diagnostic it follows
            blocks.append([owner, header.group("kind"), [line]])
        elif UNPLACED_ERROR.match(line):
            blocks.append([None, "error", [line]])
        elif blocks:
            blocks[-1][2].append(line)
    blamed = {}
    stray = False
    for owner, kind, lines in blocks:
        if owner is not None:
            blamed.setdefault(owner, {"error": False, "lines": []})
            blamed[owner]["lines"].extend(lines)
            blamed[owner]["error"] = blamed[owner]["error"] or kind == "error"
        elif kind == "error":
            stray = True
    return {identifier: "\n".join(entry["lines"]) for identifier, entry in blamed.items() if entry["error"]}, stray


def public_class_names(root):
    """The class names of api-docs/<Module>.json: the classes that have a documentation page."""
    names = set()
    directory = os.path.join(root, "api-docs")
    try:
        files = sorted(name for name in os.listdir(directory) if name.endswith(".json") and not name.startswith("."))
    except OSError as error:
        raise Stop(EXIT_UNUSABLE, "api-docs cannot be listed (%s)" % type(error).__name__)
    if not files:
        raise Stop(EXIT_UNUSABLE, "api-docs holds no <Module>.json, so no class is known to have a documentation page")
    for name in files:
        try:
            document = strict_json(read_regular(os.path.join(directory, name), "the API list"), "api-docs/" + name)
            for symbol in document["symbols"]:
                if symbol["kind"] == "class":
                    if not isinstance(symbol["name"], str) or not re.match(r"[A-Za-z_][A-Za-z0-9_.]*\Z", symbol["name"]):
                        raise ValueError("api-docs/%s names a class that is not a name" % name)
                    names.add(symbol["name"].split(".")[-1])
        except (KeyError, TypeError) as error:
            raise Stop(EXIT_UNUSABLE, "api-docs/%s is not a list of symbols with name and kind" % name)
        except ValueError as error:
            raise Stop(EXIT_UNUSABLE, str(error))
    if not names:
        raise Stop(EXIT_UNUSABLE, "api-docs lists no symbol of kind class in %s" % ", ".join(files))
    return sorted(names)


def build(root, work, pin, python, probes, log):
    """Builds OracleHost.app from the probes that compile. A probe with a build error is settled
    as `build_error` with its diagnostics and left out; the rest are built again without it."""
    build_dir = os.path.join(work, "build")
    stage = os.path.join(work, "stage")
    empty_directory(build_dir)
    kit = swift_sources(os.path.join(root, "conformance", "ProbeKit", "Sources"), "ProbeKit")
    host = swift_sources(os.path.join(HERE, "Sources", "Core"), "the host") + swift_sources(os.path.join(HERE, "Sources", "App"), "the host")
    status, output = swiftc(pin, ["-parse-as-library", "-module-name", "ProbeKit", "-emit-module", "-emit-module-path",
                                  os.path.join(build_dir, "ProbeKit.swiftmodule"), "-emit-library", "-static",
                                  "-o", os.path.join(build_dir, "libProbeKit.a")] + kit)
    log("build of ProbeKit", output)
    if status != 0:
        raise Stop(EXIT_FAILED, "ProbeKit does not build for the simulator:\n%s" % shorten(output))

    app = os.path.join(build_dir, APP_NAME + ".app")
    table_path = os.path.join(stage, "RegisteredProbes.swift")
    remaining = [probe for probe in probes if probe.status is None]
    for _ in range(BUILD_ROUNDS):
        if not remaining:
            return None
        empty_directory(stage)
        for tree in ("probes", "holdout"):
            os.makedirs(os.path.join(stage, "conformance", tree))
        for probe in remaining:
            path = os.path.join(stage, probe.staged())
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as f:
                f.write(probe.source)
        status, out, err = tool([python, os.path.join(root, "tools", "gen-registry"), "--root", stage, "--output", table_path])
        if status != 0:
            raise Stop(EXIT_FAILED, "tools/gen-registry wrote no table for the probes to run:\n%s" % shorten(err or out))
        empty_directory(app)
        status, output = swiftc(pin, ["-module-name", APP_NAME, "-I", build_dir, "-L", build_dir, "-lProbeKit",
                                      "-o", os.path.join(app, APP_NAME)] + host + [table_path]
                                + [os.path.join(stage, probe.staged()) for probe in remaining])
        log("build of the host with %d probes" % len(remaining), output)
        if status == 0:
            return app
        blamed, stray = blame(output, stage, table_path, remaining)
        if stray:
            raise Stop(EXIT_FAILED, "OracleHost does not build, and an error is about no probe:\n%s" % shorten(output))
        if not blamed:
            raise Stop(EXIT_FAILED, "OracleHost does not build, and no diagnostic is about a probe:\n%s" % shorten(output))
        for probe in remaining:
            if probe.id in blamed:
                probe.settle("build_error", blamed[probe.id])
        remaining = [probe for probe in remaining if probe.status is None]
    raise Stop(EXIT_FAILED, "OracleHost still does not build after %d rounds of leaving probes out" % BUILD_ROUNDS)


def bundle(root, pin, app, classes):
    """Completes the bundle around the executable: Info.plist, the test fonts, the class names."""
    fonts = []
    for face in ("regular", "bold"):
        name = os.path.basename(pin["test_fonts"][face]["file"])
        try:
            body = read_regular(os.path.join(root, pin["test_fonts"][face]["file"]), "the test font")
        except ValueError as error:
            raise Stop(EXIT_FAILED, str(error))
        with open(os.path.join(app, name), "wb") as f:
            f.write(body)
        fonts.append(name)
    with open(os.path.join(app, "public-classes.txt"), "w", encoding="utf-8") as f:
        f.write("".join(name + "\n" for name in classes))
    with open(os.path.join(app, "Info.plist"), "wb") as f:
        plistlib.dump({
            "CFBundleIdentifier": BUNDLE_ID,
            "CFBundleExecutable": APP_NAME,
            "CFBundleName": APP_NAME,
            "CFBundlePackageType": "APPL",
            "CFBundleInfoDictionaryVersion": "6.0",
            "CFBundleShortVersionString": "1.0",
            "CFBundleVersion": "1",
            "CFBundleSupportedPlatforms": ["iPhoneSimulator"],
            "MinimumOSVersion": pin["runtime"]["version"],
            "UIDeviceFamily": [1],
            "UILaunchScreen": {},
            "UIAppFonts": fonts,
        }, f)
    status, out, err = tool(["codesign", "--force", "--sign", "-", "--timestamp=none", app])
    if status != 0:
        raise Stop(EXIT_FAILED, "the app cannot be signed for the simulator:\n%s" % shorten(err or out))


# ---- The dedicated device (§7.2 step 2) ----

def simctl(arguments, what, timeout=600):
    status, out, err = tool(["xcrun", "simctl"] + arguments, timeout=timeout)
    if status != 0:
        raise Stop(EXIT_FAILED, "%s failed (xcrun simctl %s):\n%s" % (what, " ".join(arguments[:2]), shorten(err or out)))
    return out


def prepare_device(pin, app):
    """Creates the dedicated device if there is none, boots it, installs the app. Returns the
    device's identifier and the app's data container."""
    differences = []
    devices = simctl_list("devices", differences)
    if devices is None:
        raise Stop(EXIT_FAILED, differences[0])
    differences = device_differences(pin, devices)
    if differences:
        raise Stop(EXIT_ENVIRONMENT, "\n".join(differences))
    found = named_devices(devices, pin["device"]["simulator_name"])
    if found:
        udid = found[0][1]["udid"]
    else:
        udid = simctl(["create", pin["device"]["simulator_name"], pin["device"]["identifier"], pin["runtime"]["identifier"]],
                      "creating the dedicated device").strip()
        if not re.match(r"[A-Za-z0-9-]+\Z", udid):
            raise Stop(EXIT_FAILED, "creating the dedicated device gave no identifier: %r" % udid[:200])
    simctl(["bootstatus", udid, "-b"], "booting the dedicated device", timeout=900)
    tool(["xcrun", "simctl", "terminate", udid, BUNDLE_ID], timeout=60)
    simctl(["install", udid, app], "installing the app")
    container = simctl(["get_app_container", udid, BUNDLE_ID, "data"], "finding the app's data container").strip()
    if not os.path.isabs(container) or not os.path.isdir(container):
        raise Stop(EXIT_FAILED, "the app's data container is not a directory: %r" % container[:500])
    return udid, container


# ---- Running the probes (§7.2 steps 3 and 5) ----

def read_journal(path, token):
    """The events of a launch, or None when the host did not get as far as starting this plan."""
    try:
        lines = read_regular(path, "the journal").decode("utf-8").split("\n")
    except (ValueError, UnicodeDecodeError):
        return None
    lines = lines[:-1]  # a line without its newline was not finished
    if not lines or lines[0] != "begin " + token:
        return None
    return [line.partition(" ")[::2] for line in lines[1:]]


def check_document(data, probe):
    """Whether the host's document is the result document of this probe and this source."""
    if not data.endswith(b"\n"):
        raise ValueError("the result document does not end with a newline")
    document = strict_json(data, "the result document")
    if not isinstance(document, dict):
        raise ValueError("the result document is not an object")
    if document.get("probe") != probe.id:
        raise ValueError("the result document is of the probe %r" % (document.get("probe"),))
    if document.get("schema") != RESULT_SCHEMA or isinstance(document.get("schema"), bool):
        raise ValueError("the result document is not of schema %d" % RESULT_SCHEMA)
    if document.get("source_sha256") != probe.digest:
        raise ValueError("the result document is of another source than the one built")
    if document.get("status", "ok") != "ok":
        raise ValueError("the result document has the status %r" % (document.get("status"),))
    records = document.get("records")
    if not isinstance(records, list) or not records:
        raise ValueError("the result document has no records")
    keys = document.get("screenshots", [])
    if not isinstance(keys, list) or not all(isinstance(key, str) and re.match(r"[A-Za-z0-9_-][A-Za-z0-9._-]*\Z", key) for key in keys):
        raise ValueError("the result document lists screenshots that are not file names")
    return keys


class Runner:
    def __init__(self, pin, work, udid, container, timeout, log):
        self.pin = pin
        self.work = work
        self.udid = udid
        self.directory = os.path.join(container, "Documents", "oracle")
        self.timeout = timeout
        self.log = log
        self.launches = 0

    def launch(self, probes, run):
        """One launch of the host for the probes, in order. Returns the journal's events and the
        console output."""
        self.launches += 1
        token = "r%d-l%d-%s" % (run, self.launches, os.urandom(6).hex())
        out = os.path.join(self.directory, "out")
        if os.path.islink(self.directory) or os.path.islink(out):
            raise Stop(EXIT_FAILED, "%s holds a symbolic link where the host's directory belongs" % self.directory)
        for path in (self.directory, out):
            if os.path.lexists(path) and not os.path.isdir(path):
                raise Stop(EXIT_FAILED, "%s is in the way and is not a directory" % path)
        os.makedirs(self.directory, exist_ok=True)
        if os.path.lexists(out):
            shutil.rmtree(out)
        plan = {"plan": PLAN_VERSION, "run": token, "timeout_seconds": self.timeout, "locale": self.pin["locale"],
                "timezone": self.pin["timezone"], "probes": [{"id": probe.id, "source_sha256": probe.digest} for probe in probes]}
        with open(os.path.join(self.directory, "plan.json"), "w", encoding="utf-8") as f:
            json.dump(plan, f)
        environment = dict(os.environ)
        environment["SIMCTL_CHILD_TZ"] = self.pin["timezone"]
        language = re.split(r"[_-]", self.pin["locale"])[0]
        argv = ["xcrun", "simctl", "launch", "--console", "--terminate-running-process", self.udid, BUNDLE_ID,
                "-AppleLocale", self.pin["locale"], "-AppleLanguages", "(%s)" % language]
        budget = LAUNCH_ALLOWANCE + len(probes) * (self.timeout + 1.0)
        try:
            done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=budget, env=environment)
            console = done.stdout.decode("utf-8", "replace")
        except subprocess.TimeoutExpired as error:
            console = (error.stdout or b"").decode("utf-8", "replace") + "\noracle: the host did not end within %ds and was terminated\n" % budget
            tool(["xcrun", "simctl", "terminate", self.udid, BUNDLE_ID], timeout=60)
        except OSError as error:
            raise Stop(EXIT_FAILED, "the host cannot be launched (%s)" % type(error).__name__)
        self.log("run %d, launch %d" % (run, self.launches), console)
        events = read_journal(os.path.join(out, "journal.txt"), token)
        if events is None:
            raise Stop(EXIT_FAILED, "the host did not start the plan it was given:\n%s" % shorten(console))
        return events, console

    def check_environment(self, events, console):
        if not events or events[0][0] != "env":
            raise Stop(EXIT_FAILED, "the host ended before it reported its environment:\n%s" % shorten(console))
        try:
            seen = strict_json(events[0][1].encode("utf-8"), "the host's environment")
            pairs = [(seen["locale"], seen["locale_expected"], "locale", self.pin["locale"]),
                     (seen["timezone"], seen["timezone_expected"], "time zone", self.pin["timezone"])]
        except (ValueError, KeyError, TypeError):
            raise Stop(EXIT_FAILED, "the host's report of its environment cannot be read: %s" % events[0][1][:500])
        differences = ["the host's %s is %s, pinned is %s (which the host reads as %s)" % (what, actual, pinned, expected)
                       for actual, expected, what, pinned in pairs if not isinstance(actual, str) or actual != expected]
        if differences:
            raise Stop(EXIT_ENVIRONMENT, "\n".join(differences))
        if len(events) > 1 and events[1][0] == "stop":
            raise Stop(EXIT_FAILED, "the host stopped for its environment, which it reported as the pinned one: %s" % events[0][1][:500])

    def collect(self, probe, run):
        """The document of a probe the host journaled as done, with its screenshots kept from the first run."""
        out = os.path.join(self.directory, "out")
        data = read_regular(os.path.join(out, "results", probe.id + ".json"), "the result document")
        keys = check_document(data, probe)
        shots = []
        for key in keys:
            shots.append((key, read_regular(os.path.join(out, "shots", probe.id, key + ".png"), "the screenshot")))
        if run == 1:
            for key, body in shots:
                relative = os.path.join("shots", probe.id, key + ".png")
                os.makedirs(os.path.dirname(os.path.join(self.work, relative)), exist_ok=True)
                with open(os.path.join(self.work, relative), "wb") as f:
                    f.write(body)
                probe.screenshots.append(relative)
        probe.documents.append(data)

    def run(self, probes, run):
        """Runs every probe once, launching the host again after each probe that ended it."""
        remaining = list(probes)
        while remaining:
            events, console = self.launch(remaining, run)
            self.check_environment(events, console)
            expected = iter(remaining)
            current = None
            settled = 0
            ended = False
            for word, rest in events[1:]:
                if ended:
                    raise Stop(EXIT_FAILED, "the host's journal goes on after its end: %s %s" % (word, rest))
                if word == "end" and current is None and rest == "":
                    ended = True
                elif word in ("start", "missing") and current is None:
                    probe = next(expected, None)
                    if probe is None or probe.id != rest:
                        raise Stop(EXIT_FAILED, "the host's journal names %r out of the plan's order" % rest)
                    if word == "missing":
                        probe.settle("error", "the host's registration table has no row for this probe")
                        settled += 1
                    else:
                        current = probe
                elif word in ("done", "timeout") and current is not None and rest == current.id:
                    if word == "timeout":
                        current.settle("timeout", "the probe ran for more than %g seconds\n%s" % (self.timeout, since_start(console, current.id)))
                    else:
                        try:
                            self.collect(current, run)
                        except ValueError as error:
                            current.settle("error", str(error))
                    current = None
                    settled += 1
                else:
                    raise Stop(EXIT_FAILED, "the host's journal has a line that does not fit: %s %s" % (word, rest))
            if current is not None:
                current.settle("crash", since_start(console, current.id))
                settled += 1
            if settled == 0:
                raise Stop(EXIT_FAILED, "the host ran none of the probes it was given:\n%s" % shorten(console))
            remaining = remaining[settled:]
            if ended and remaining:
                raise Stop(EXIT_FAILED, "the host ended with %d planned probes not run" % len(remaining))


def since_start(console, identifier):
    """What the host printed from the start of a probe on: the log of a probe that ended it."""
    marker = "OracleHost: start %s" % identifier
    lines = console.splitlines()
    starts = [index for index, line in enumerate(lines) if line.strip() == marker]
    return "\n".join(lines[starts[-1]:] if starts else lines)


# ---- Goldens and quarantine (§7.2 step 4) ----

def enter(directory, name, create):
    """The entry `name` of a directory, which must be spelled exactly so and be a real directory.
    Another spelling of the name is refused: the oracle's file system would take it for the same."""
    twins = [entry for entry in os.listdir(directory) if entry.lower() == name.lower() and entry != name]
    if twins:
        raise ValueError("%s: %s is there in another letter case" % (os.path.join(directory, twins[0]), name))
    path = os.path.join(directory, name)
    if not os.path.lexists(path):
        if not create:
            return None
        os.mkdir(path)
    elif os.path.islink(path) or not os.path.isdir(path):
        raise ValueError("%s: not a directory" % path)
    return path


def write_golden(out, probe, data):
    parts = probe.id.split("/")
    directory = out
    for name in ["conformance", "goldens"] + (["_holdout"] if probe.holdout else []) + parts[:2]:
        directory = enter(directory, name, True)
    name = parts[2] + ".json"
    twins = [entry for entry in os.listdir(directory) if entry.lower() == name.lower() and entry != name]
    if twins:
        raise ValueError("%s: %s is there in another letter case" % (os.path.join(directory, twins[0]), name))
    path = os.path.join(directory, name)
    if os.path.lexists(path) and (os.path.islink(path) or not os.path.isfile(path)):
        raise ValueError("%s: in the way of the golden and not a regular file" % path)
    temporary = os.path.join(directory, ".%s.%d.tmp" % (name, os.getpid()))
    with open(temporary, "wb") as f:
        f.write(data)
    os.replace(temporary, path)
    return os.path.relpath(path, out)


def quarantine(out, identifiers):
    """Appends the probes to conformance/quarantine.txt, each once."""
    directory = enter(out, "conformance", True)
    twins = [entry for entry in os.listdir(directory) if entry.lower() == "quarantine.txt" and entry != "quarantine.txt"]
    if twins:
        raise ValueError("%s: quarantine.txt is there in another letter case" % os.path.join(directory, twins[0]))
    path = os.path.join(directory, "quarantine.txt")
    existing = b""
    if os.path.lexists(path):
        existing = read_regular(path, "the quarantine list")
    listed = set()
    for line in existing.decode("utf-8", "replace").splitlines():
        words = line.split("#")[0].split()
        if words:
            listed.add(words[0])
    added = "".join("%s %s\n" % (identifier, QUARANTINE_NOTE) for identifier in identifiers if identifier not in listed)
    if not added:
        return
    if existing and not existing.endswith(b"\n"):
        added = "\n" + added
    fd = os.open(path, os.O_WRONLY | os.O_APPEND | os.O_CREAT | os.O_NOFOLLOW, 0o644)
    with os.fdopen(fd, "wb") as f:
        f.write(added.encode("utf-8"))


# ---- The run ----

def parse_arguments(argv):
    parser = argparse.ArgumentParser(prog="oracle/run.sh", add_help=True)
    parser.add_argument("--root", default=os.path.dirname(os.path.dirname(HERE)))
    parser.add_argument("--out")
    parser.add_argument("--work")
    parser.add_argument("--timeout", default="10")
    parser.add_argument("--ids-file")
    parser.add_argument("probes", nargs="*")
    try:
        args = parser.parse_args(argv)
    except SystemExit as error:
        if error.code == 0:
            raise
        raise Stop(EXIT_UNUSABLE, "the command line cannot be used")
    try:
        args.timeout = float(args.timeout)
    except ValueError:
        args.timeout = math.nan
    if not (math.isfinite(args.timeout) and 0 < args.timeout <= MAX_TIMEOUT):
        raise Stop(EXIT_UNUSABLE, "--timeout must be a number of seconds above 0 and at most %d" % MAX_TIMEOUT)
    args.root = os.path.abspath(args.root)
    args.out = os.path.abspath(args.out) if args.out else args.root
    args.work = os.path.abspath(args.work) if args.work else os.path.join(args.root, "oracle", "cache", "run")
    for what, path in (("--root", args.root), ("--out", args.out)):
        if not os.path.isdir(path):
            raise Stop(EXIT_UNUSABLE, "%s %s is not a directory" % (what, path))
    if os.path.lexists(args.work) and not os.path.isdir(args.work):
        raise Stop(EXIT_UNUSABLE, "--work %s is not a directory" % args.work)
    return args


def execute(args, probes_out):
    pin, pin_digest = load_pin(args.root)
    ids = requested_ids(args)
    differences = environment_differences(args.root, pin)
    if differences:
        raise Stop(EXIT_ENVIRONMENT, "\n".join(differences))

    python = sys.executable
    rows = registry(args.root, python)
    unknown = [identifier for identifier in ids if identifier not in rows]
    if unknown:
        raise Stop(EXIT_UNUSABLE, "no probe of the tree has the id %s" % ", ".join(unknown))
    classes = public_class_names(args.root)
    for identifier in ids:
        try:
            source = read_regular(os.path.join(args.root, rows[identifier]["path"]), "the probe source")
        except ValueError as error:
            raise Stop(EXIT_UNUSABLE, str(error))
        probes_out.append(Probe(identifier, rows[identifier]["holdout"], source))
    probes = probes_out

    os.makedirs(args.work, exist_ok=True)
    for name in ("logs", "shots"):
        empty_directory(os.path.join(args.work, name))
    counter = [0]

    def log(title, text):
        counter[0] += 1
        with open(os.path.join(args.work, "logs", "%03d.log" % counter[0]), "w", encoding="utf-8") as f:
            f.write("# %s\n%s" % (title, text))

    app = build(args.root, args.work, pin, python, probes, log)
    if app is not None:
        bundle(args.root, pin, app, classes)
        udid, container = prepare_device(pin, app)
        runner = Runner(pin, args.work, udid, container, args.timeout, log)
        for run in range(1, RUNS + 1):
            running = [probe for probe in probes if probe.status is None]
            if running:
                runner.run(running, run)

    agreed = []
    for probe in probes:
        if probe.status is None:
            if len(probe.documents) != RUNS:
                probe.settle("error", "the probe has %d documents after %d runs" % (len(probe.documents), RUNS))
            elif any(document != probe.documents[0] for document in probe.documents):
                probe.settle("quarantined", "the %d runs did not record the same" % RUNS)
            else:
                agreed.append(probe)
    try:
        disagreeing = [probe.id for probe in probes if probe.status == "quarantined"]
        if disagreeing:
            quarantine(args.out, disagreeing)
    except (ValueError, OSError) as error:
        raise Stop(EXIT_FAILED, "the quarantine list cannot be appended to, so no golden was written: %s" % error)
    for probe in agreed:
        try:
            probe.golden = write_golden(args.out, probe, probe.documents[0])
            probe.settle("golden")
        except (ValueError, OSError) as error:
            probe.settle("error", "the golden cannot be written: %s" % error)
    return pin_digest


def main(argv):
    probes = []
    report = {"report": REPORT_VERSION, "oracle_env_sha256": None, "error": None, "probes": []}
    work = None
    try:
        if sys.version_info < (3, 9):
            raise Stop(EXIT_FAILED, "this python3 is older than 3.9")
        args = parse_arguments(argv)
        work = args.work
        report["oracle_env_sha256"] = execute(args, probes)
        statuses = {probe.status for probe in probes}
        status = EXIT_FAILED if "error" in statuses else EXIT_GOLDENS if statuses == {"golden"} else EXIT_NO_GOLDEN
    except Stop as stop:
        status = stop.status
        report["error"] = stop.message
        sys.stderr.write("oracle/run.sh: %s\n" % stop.message)
    except Exception as error:  # nothing may end the run without a report and a status of the table
        status = EXIT_FAILED
        report["error"] = "the run failed: %s: %s" % (type(error).__name__, error)
        sys.stderr.write("oracle/run.sh: %s\n%s" % (report["error"], traceback.format_exc()))
    for probe in probes:
        probe.settle("error", "the run stopped before this probe was decided")
    for probe in probes:
        entry = {"id": probe.id, "holdout": probe.holdout, "source_sha256": probe.digest, "status": probe.status,
                 "detail": probe.detail, "screenshots": probe.screenshots}
        if probe.golden is not None:
            entry["golden"] = probe.golden
        report["probes"].append(entry)
    report["exit"] = status
    text = json.dumps(report, indent=1, sort_keys=True) + "\n"
    if work is not None and os.path.isdir(work):
        try:
            with open(os.path.join(work, "report.json"), "w", encoding="utf-8") as f:
                f.write(text)
        except OSError as error:
            unwritten = "%s cannot be written (%s)" % (os.path.join(work, "report.json"), type(error).__name__)
            sys.stderr.write("oracle/run.sh: %s\n" % unwritten)
            report["error"] = unwritten if report["error"] is None else "%s\n%s" % (report["error"], unwritten)
            report["exit"] = status = EXIT_FAILED
            text = json.dumps(report, indent=1, sort_keys=True) + "\n"
    sys.stdout.write(text)
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
