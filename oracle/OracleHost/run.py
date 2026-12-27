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
import concurrent.futures
import hashlib
import json
import math
import os
from pathlib import Path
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
# The areas whose probes run in the variant of the host that may use the keychain (../README.md,
# "The keychain"). The daemon puts the variant in the cache key of these areas and no other.
KEYCHAIN_AREAS = ("Security/GenericPasswords",)
# The application identifier prefix of every app of ours that may use the keychain. It stands
# where a team's identifier would and belongs to no team or account.
APPLICATION_PREFIX = "NASHIORACL"
# What a refused golden of a quarantined probe tells the probe author (ADR-0059, ADR-0075).
REPAIR_UNDER_NEW_NAME = ("a quarantined probe is never edited in place: discard it with tools/conform --discard %s, "
                         "and give up what it asked or ask it under a new name (ADR-0059, ADR-0075)")
PROBE_ID = re.compile(r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*/[A-Za-z0-9_]+\Z")
DIAGNOSTIC = re.compile(r"(?P<path>/[^:\n]*):(?P<line>\d+):(?P<column>\d+): (?P<kind>error|warning|note): ")
UNPLACED_ERROR = re.compile(r"(<unknown>:0: )?error: ")
MAX_FILE = 16 * 1024 * 1024
MAX_TABLE = 512 * 1024 * 1024  # the table of tools/gen-registry, which grows by some 250 bytes with each probe
MAX_TEXT = 16000
MAX_TIMEOUT = 600.0
LAUNCH_ALLOWANCE = 120.0
LAUNCH_ATTEMPTS = 3  # launches of one plan before a simctl that refuses each of them ends the run
STALE_CONSOLES = 200  # leftover console FIFOs removed for one plan, whose refusals are not among those attempts
JOINT_BUILDS = 2  # failed builds of all probes together before each probe left is built by itself
ALONE_JOBS = max(1, min(8, os.cpu_count() or 1))  # builds of one probe that run at a time
ALONE_UNPLACED = "the host builds without any probe and not with this probe alone; the compiler places no error in the probe:"
NO_GOLDEN = ("quarantined", "build_error", "crash", "timeout")
HELD_WORK = os.path.join("conformance", "holdout")  # below --work: where everything about a holdout probe is kept
HELD_REPORT = os.path.join(HELD_WORK, "report.json")
HERE = os.path.dirname(os.path.abspath(__file__))
WITHHELD_LINE = "[a line that names a holdout probe is in the whole report]"
WITHHELD_LOG = "[this log is the whole console of a launch that also ran a holdout probe; it is in the whole report]"
WITHHELD_EARLIER = "what an earlier run left for this id says the opposite of this run's outcome (%s); the whole report names it"
USAGE = "oracle/run.sh [--root <dir>] [--out <dir>] [--work <dir>] [--timeout <seconds>] [--ids-file <file>] [--input <file>] [<probe-id>...]"
# A probe that is given --input reads it from the file this variable names (README.md, "Input").
INPUT_VARIABLE = "NASHI_PROBE_INPUT"
INPUT_NAME = "input.json"
CASE_MARKER = "NashiFuzz: case "
CASE_ID = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,79}\Z")
MAX_ENDED = 100
MAX_CASE_TIMEOUTS = 5
REPEATED_FAILURE_LIMIT = 20


class Stop(Exception):
    """Ends the run with an exit status and one message."""

    def __init__(self, status, message):
        Exception.__init__(self, message)
        self.status = status
        self.message = message


class RepeatedFailure(Stop):
    """The run stopped for probe repair after the repetition limit."""


class FailureStreak:
    def __init__(self, kind):
        self.kind = kind
        self.message = None
        self.count = 0

    def record(self, message):
        if message is None:
            self.count = 0
        elif message == self.message:
            self.count += 1
        else:
            self.count = 1
        self.message = message
        if self.count == REPEATED_FAILURE_LIMIT:
            raise RepeatedFailure(EXIT_FAILED, "%d consecutive probes %s with the same message:\n%s"
                       % (self.count, self.kind, shorten(message)))


class Held:
    """What the run has to keep apart (PROMPT.md §7.4): the holdout probes it was asked for, the
    areas of holdout probes that an argument it refused names, and whether anything else it has
    to say names the holdout. True when there is any of it."""

    def __init__(self):
        self.ids = []
        self.areas = set()
        self.sealed = False

    def __bool__(self):
        return bool(self.ids) or bool(self.areas) or self.sealed

    def add(self, identifier):
        if identifier not in self.ids:
            self.ids.append(identifier)

    def seal(self, areas=()):
        self.sealed = True
        self.areas.update(areas)

    def naming(self):
        """Matches a line that names a holdout probe of the run: its id, its function or a symbol
        made from it, or its file name."""
        if not self.ids:
            return None
        forms = []
        for identifier in self.ids:
            forms += [re.escape(identifier), re.escape(identifier.replace("/", "_")),
                      r"(?<![A-Za-z0-9_])" + re.escape(identifier.split("/")[2] + ".swift")]
        return re.compile("|".join(forms), re.IGNORECASE)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def shorten(text):
    """The end of a text, from the start of a line on, when the text is too long to report."""
    text = text.strip("\n")
    if len(text) <= MAX_TEXT:
        return text
    kept = text[-MAX_TEXT:]
    if text[-MAX_TEXT - 1] != "\n":
        kept = kept.partition("\n")[2]
    return "[...]\n" + kept


def read_regular(path, what, limit=MAX_FILE):
    """The bytes of a regular file. A link, a directory, a FIFO, or a device is never opened."""
    try:
        info = os.lstat(path)
    except OSError as error:
        raise ValueError("%s: %s cannot be examined (%s)" % (path, what, type(error).__name__))
    if not stat.S_ISREG(info.st_mode):
        raise ValueError("%s: %s is not a regular file" % (path, what))
    if info.st_size > limit:
        raise ValueError("%s: %s is larger than %d MiB" % (path, what, limit // (1024 * 1024)))
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(fd, "rb") as f:
            return f.read(limit + 1)
    except OSError as error:
        raise ValueError("%s: %s cannot be read (%s)" % (path, what, type(error).__name__))


def scenario_directory(name, fixture=False, source_directory=None):
    # Only own test-app directories can be named directly by a scenario job.
    if source_directory is not None:
        if (name is not None or fixture or not isinstance(source_directory, str)
                or not re.fullmatch(r"(?:Tests|\.build/app-scenarios)(?:/[A-Za-z0-9_-]+)+", source_directory)):
            raise ValueError("invalid scenario source directory")
        return source_directory
    if not isinstance(name, str) or not re.fullmatch(r"[A-Za-z0-9_-]+", name):
        raise ValueError("invalid app name")
    return (".build/app-scenarios/" if fixture else "apps/") + name


def private_app(root, name):
    """Whether apps/PINS.json below `root` marks the app `name` as private (tools/clone-apps states the format)."""
    pins = strict_json(read_regular(os.path.join(str(root), "apps", "PINS.json"), "the app pins"), "the app pins")
    entries = pins.get("apps") if isinstance(pins, dict) else None
    if not isinstance(entries, list) or not all(isinstance(e, dict) and isinstance(e.get("name"), str) for e in entries):
        raise ValueError("apps/PINS.json does not list the apps")
    found = [e for e in entries if e["name"] == name]
    # An app may be listed twice (tools/clone-apps, TARGET_APPS); one mark makes it private.
    if any("private" in e and e["private"] is not True for e in found):
        raise ValueError("apps/PINS.json: private must be true where it is stated")
    return any("private" in e for e in found)


def scenario_logs_valid(step, prefix):
    if prefix is None:
        return "logs" not in step
    logs = step.get("logs")
    return isinstance(logs, list) and all(isinstance(line, str) and line.startswith(prefix)
                                         and "\n" not in line for line in logs)


def scenario_first_reading_valid(step, action):
    """A step that launches the app says whether its wait held at the runner's first reading (oracle/README.md)."""
    if action in ("launch", "relaunch"):
        return type(step.get("waitHeldAtFirstReading")) is bool
    return "waitHeldAtFirstReading" not in step


def scenario_rotation_valid(step, planned, *, required=False):
    """The rotate observation in oracle/README.md, including compatibility with old recordings."""
    if "rotation" not in step:
        return planned["action"] != "rotate" or not (required or planned.get("windowMustFollow"))
    value = step["rotation"]
    if (planned["action"] != "rotate" or not isinstance(value, dict)
            or value.keys() != {"deviceOrientation", "windowBefore", "windowAfter", "changedAfterSeconds"}
            or value["deviceOrientation"] not in ("unknown", "portrait", "portraitUpsideDown",
                                                 "landscapeLeft", "landscapeRight", "faceUp", "faceDown")):
        return False

    def size(dimensions):
        return dimensions is None or (isinstance(dimensions, list) and len(dimensions) == 2
                and all(type(n) in (int, float) and 0 < n <= sys.float_info.max for n in dimensions))

    before, after, changed = value["windowBefore"], value["windowAfter"], value["changedAfterSeconds"]
    if not size(before) or not size(after):
        return False
    if changed is not None and (type(changed) not in (int, float) or not 0 <= changed <= 5
                                or before is None or after is None):
        return False
    if planned.get("windowMustFollow"):
        if after is None:
            return False
        width, height = after
        return width > height if planned["orientation"] == "landscape" else height > width
    return True


# Standalone launch inputs and report (oracle/README.md, version 1).

def launch_source_path(value):
    # Restrict jobs to app inputs, away from the oracle infrastructure and probes.
    if not isinstance(value, str) or not re.fullmatch(
            r"(?:apps|Tests|harness/tests|\.build/app-launch)/[A-Za-z0-9_./-]+", value):
        raise ValueError("app source must be a worktree-relative app directory")
    if any(part in ("", ".", "..") or (part.startswith(".") and part != ".build")
           for part in value.split("/")):
        raise ValueError("invalid app source path")
    return value


def launch_source_digest(files):
    return sha256(json.dumps(sorted(files.items()), ensure_ascii=True).encode())


def launch_fingerprint(directory):
    directory = Path(directory)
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
                files[child.relative_to(directory).as_posix()] = sha256(read_regular(child, "app source"))
    visit(directory)
    if not files:
        raise ValueError("empty app source")
    return launch_source_digest(files)


def validate_launch_report(report, status, digest, environment):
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


# Files the app holds beside the pinned test fonts and does not register, so that a probe makes a
# font from the file's URL. Pinned here and not in ORACLE_ENV.json, whose bytes are the environment
# hash of everything recorded so far (ADR-0296).
UNREGISTERED_FONTS = (
    ("conformance/fonts/LiberationSans-Regular.ttf", "4659bc0c58c5028dd488ec928d41d9265db43d9b669fc14ca8b0832daca7b144"),
    ("conformance/fonts/LiberationSans-Bold.ttf", "3973aa5054fb467dd5627245d3dc82e37bf16fe075756156a570455871351582"),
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

    registered = tuple((pin["test_fonts"][face]["file"], pin["test_fonts"][face]["sha256"]) for face in ("regular", "bold"))
    for file, digest in registered + UNREGISTERED_FONTS:
        try:
            same("the SHA-256 of %s" % file, sha256(read_regular(os.path.join(root, file), "the test font")), digest)
        except ValueError as error:
            differences.append(str(error))
    return differences


# ---- The probes asked for ----

def registry(root, python, work, held):
    """The table of tools/gen-registry as JSON: every probe of the tree by id. The table lists
    the holdout probes of the whole tree, so it is written below the holdout's directory of
    --work and removed as soon as it is read."""
    directory = os.path.join(work, HELD_WORK)
    path = os.path.join(directory, "registry.json")
    os.makedirs(directory, exist_ok=True)
    try:
        status, out, err = tool([python, os.path.join(root, "tools", "gen-registry"), "--root", root, "--format", "json", "--output", path])
        if status != 0:
            said = shorten(err or out)
            if "holdout" in said.lower():  # the tool reads the whole tree, whatever was asked for
                held.seal()
            raise Stop(EXIT_UNUSABLE, "tools/gen-registry refused the probe tree:\n%s" % said)
        try:
            data = read_regular(path, "the table of tools/gen-registry", MAX_TABLE)
        except ValueError as error:
            raise Stop(EXIT_FAILED, str(error))
    finally:
        if os.path.isfile(path) and not os.path.islink(path):
            os.remove(path)
        if not held:
            for empty in (directory, os.path.dirname(directory)):
                if os.path.isdir(empty) and not os.path.islink(empty) and not os.listdir(empty):
                    os.rmdir(empty)
    try:
        table = strict_json(data, "the table of tools/gen-registry")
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


def holdout_names(root):
    """The ids the paths of the holdout tree give, whatever the entries are; None when the tree
    cannot be listed."""
    base = os.path.join(root, "conformance", "holdout")
    found = []
    try:
        if not os.path.isdir(base) or os.path.islink(base):
            return found
        for module in os.listdir(base):
            for area in listed_directory(os.path.join(base, module)):
                for name in listed_directory(os.path.join(base, module, area)):
                    found.append("/".join((module, area, name[:-len(".swift")] if name.lower().endswith(".swift") else name)))
    except OSError:
        return None
    return found


def listed_directory(path):
    return os.listdir(path) if os.path.isdir(path) and not os.path.islink(path) else []


def named_holdout(text, names):
    """The areas of the holdout probes a text names (an id, a path, a function name, in any
    letter case), or None when it names nothing of the holdout. A tree that cannot be listed
    leaves no text that is known to name none."""
    if names is None:
        return set()
    areas = set()
    for name in names:
        forms = "|".join(re.escape(form) for form in (name, name.replace("/", "_")))
        if re.search(r"(%s)(?![A-Za-z0-9_])" % forms, text, re.IGNORECASE):
            areas.add(area_of(name))
    return areas if areas or "holdout" in text.lower() else None


def requested_ids(args, held):
    ids = list(args.probes)
    names = holdout_names(args.root)
    if args.ids_file is not None:
        areas = named_holdout(args.ids_file, names)
        if areas is not None:
            held.seal(areas)
        try:
            text = read_regular(args.ids_file, "the list of probe ids").decode("utf-8")
        except (ValueError, UnicodeDecodeError) as error:
            raise Stop(EXIT_UNUSABLE, str(error))
        ids.extend(line.strip() for line in text.splitlines() if line.strip())
    if not ids:
        raise Stop(EXIT_UNUSABLE, "no probe id was given")
    # Known before any message can name one of them: from here on the run speaks of the holdout
    # only in the holdout report. An argument that is no id can name a holdout probe as well.
    for identifier in sorted(set(ids)):
        if PROBE_ID.match(identifier) and os.path.lexists(os.path.join(args.root, "conformance", "holdout", identifier + ".swift")):
            held.add(identifier)
        elif not PROBE_ID.match(identifier) or names is None or identifier.lower() in [name.lower() for name in names]:
            areas = named_holdout(identifier, names)
            if areas is not None:
                held.seal(areas)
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
        self.keychain = area_of(identifier) in KEYCHAIN_AREAS
        self.source = source
        self.digest = sha256(source)
        self.status = None
        self.head = ""  # what the run says of the outcome; never cut
        self.public_head = None  # what it says outside the holdout's directory, when that differs
        self.body = ""  # diagnostics or a log
        self.shared = False  # whether the body is a console that other probes wrote to as well
        self.documents = []
        self.screenshots = []
        self.golden = None
        self.cases = None  # with --input: the cases that ended the host, each with its status and log

    def settle(self, status, detail="", shared=False):
        if self.status is None:
            self.status = status
            self.body = detail.strip("\n")
            self.shared = shared

    def overrule(self, said, public=None):
        """Makes the probe an `error` whose detail starts with what contradicts its outcome."""
        self.status = "error"
        self.head = said
        self.public_head = public

    @property
    def detail(self):
        return "\n".join(part for part in (self.head, shorten(self.body)) if part)

    def public_detail(self, held):
        """The detail for a file outside the holdout's directory of a run that names the holdout."""
        naming = held.naming()
        if self.shared and held.ids:
            body = WITHHELD_LOG
        elif naming is None:
            body = shorten(self.body)
        else:
            body = shorten("\n".join(WITHHELD_LINE if naming.search(line) else line for line in self.body.split("\n")))
        return "\n".join(part for part in (self.head if self.public_head is None else self.public_head, body) if part)

    def staged(self):
        return os.path.join("conformance", "holdout" if self.holdout else "probes", self.id + ".swift")


def area_of(identifier):
    return "/".join(identifier.split("/")[:2])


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


def probekit_link_arguments(build_dir):
    # Some source sets contribute only conformances discovered by a runtime cast.
    # Load every archive member so those conformances reach the host as well.
    return ["-I", build_dir, "-Xlinker", "-force_load", "-Xlinker",
            os.path.join(build_dir, "libProbeKit.a")]


def blame(log, stage, table_path, probes):
    """The diagnostics of a failed build by the probe they are about, and whether an error is
    about something that is not a probe. A diagnostic is about the probe whose source it is in,
    or whose row of the registration table it is in."""
    by_path = {os.path.join(stage, probe.staged()): probe.id for probe in probes}
    held = {probe.id for probe in probes if probe.holdout}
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
            place = owner
            if header.group("kind") == "note" and blocks:
                owner = blocks[-1][0]  # a note belongs to the diagnostic it follows
            if place in held and place != owner:
                # The place and the lines quoted from it are a holdout probe's; another probe's
                # diagnostics say only that, and the build log in the holdout's directory has the rest.
                blocks.append([owner, header.group("kind"), ["%s: in a holdout probe of %s (withheld)" % (header.group("kind"), area_of(place))], False])
            else:
                blocks.append([owner, header.group("kind"), [line], True])
        elif UNPLACED_ERROR.match(line):
            blocks.append([None, "error", [line], True])
        elif blocks and blocks[-1][3]:
            blocks[-1][2].append(line)
    blamed = {}
    stray = False
    for owner, kind, lines, _ in blocks:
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


def build_host(root, pin, python, build_dir, stage, output, host, probes):
    """Stages the probes, has their table written, and builds the host with them. Returns the
    compiler's status and output, and the path of the table."""
    table_path = os.path.join(stage, "RegisteredProbes.swift")
    empty_directory(stage)
    for tree in ("probes", "holdout"):
        os.makedirs(os.path.join(stage, "conformance", tree))
    for probe in probes:
        path = os.path.join(stage, probe.staged())
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(probe.source)
    status, out, err = tool([python, os.path.join(root, "tools", "gen-registry"), "--root", stage, "--output", table_path])
    if status != 0:
        raise Stop(EXIT_FAILED, "tools/gen-registry wrote no table for the probes to run:\n%s" % shorten(err or out))
    empty_directory(os.path.dirname(output))
    status, text = swiftc(pin, ["-module-name", APP_NAME] + probekit_link_arguments(build_dir) + ["-o", output]
                          + host + [table_path] + [os.path.join(stage, probe.staged()) for probe in probes])
    return status, text, table_path


def without_range_text(body):
    """Remove Swift crash-trace excerpts, which can include quotes and span source lines."""
    ranges = re.compile(r'\[[^\]\r\n]*?:(\d{1,20}):\d+ - line:(\d{1,20}):\d+\] RangeText="')
    quoted = re.compile(r'"(?:[^"\\]|\\[\s\S])*"(?=[ \t)\]]*(?:\r?\n|$))')
    pieces = []
    copied = 0
    for match in ranges.finditer(body):
        if match.start() < copied:
            continue
        excerpt = quoted.match(body, match.end() - 1)
        closing = None
        if excerpt is not None:
            closing = excerpt.end() - 1
        else:
            # Raw source can contain unescaped quotes. Its displayed range locates
            # the final source line without treating a literal quote as the delimiter.
            span = int(match.group(2)) - int(match.group(1))
            end = match.end()
            if not 0 <= span <= len(body):
                continue
            for _ in range(span):
                newline = body.find("\n", end)
                if newline == -1:
                    break
                end = newline + 1
            else:
                newline = body.find("\n", end)
                last = len(body) if newline == -1 else newline
                line = body[end:last].rstrip(" \t\r)]")
                if line.endswith('"'):
                    closing = end + len(line) - 1
        if closing is None:
            continue
        pieces.append(body[copied:match.end()] + "<source>")
        copied = closing
    pieces.append(body[copied:])
    return "".join(pieces)


def unplaced_message(probe, message):
    """Remove transient compiler artifacts while keeping names of missing symbols and files."""
    # Individual builds have numbered output directories. The stage itself is already
    # mapped back by build_alone; command lines can also name the output directory.
    message = re.sub(r"(?<=/alone/)\d+(?=/)", "<build>", message)
    message = re.sub(r"(?:/private)?/var/folders/[^/\s]+/[^/\s]+/T/", "<tmp>/", message)
    message = re.sub(r"(?:/private)?/tmp/(?=TemporaryDirectory\.)", "<tmp>/", message)
    message = re.sub(r"(?<=/)TemporaryDirectory\.[A-Za-z0-9_-]+(?=/)", "<temporary>", message)
    message = re.sub(r"(?<=<tmp>/)TemporaryDirectory\.[A-Za-z0-9_-]+(?=[\s\"'():,]|$)", "<temporary>", message)
    # Generated artifacts in temporary directories can have arbitrary parent directories.
    artifacts = r"(?:o|json|autolink|resp|filelist|dia|swiftmodule|swiftdoc|swiftdeps)"
    message = re.sub(r"(?:<tmp>|(?:/private)?/tmp)(?:/[^/\s\"'():,]+)*/(?=[^/\s\"'():,]+\." + artifacts + r"\b)",
                     "<tmp>/", message)
    names = "|".join(re.escape(name) for name in (probe.id.rsplit("/", 1)[-1], "probe_" + probe.id.replace("/", "_")))
    message = re.sub(r"(?<![\w])(?:" + names + r")(?:\.swift)?(?:-[A-Za-z0-9_-]+)?\.o\b",
                     "<probe>.o", message)
    message = re.sub(r"(?<=<tmp>/)([A-Za-z0-9_.-]+)-[0-9a-fA-F]{6,}(?=\." + artifacts + r"\b)", r"\1-<suffix>", message)
    message = re.sub(r"(?<![\w])0x[0-9a-fA-F]+\b", "<address>", message)
    message = re.sub(r"(?m)^([^\n]*<address>[^\n]*?) \+ \d+\b", r"\1 + <offset>", message)
    message = re.sub(r"(\.(?:swift|cpp|cc|c|hpp|h|mm|m)):\d+(?::\d+)?\b", r"\1:<position>", message)
    message = re.sub(r"\b(line|column)([ :])\d+(?::\d+)?\b", r"\1\2<position>", message)
    return message


def build_message(probe, body, unplaced=False):
    """Compare compiler diagnostic text, without source excerpts, locations or probe names."""
    messages = []
    if unplaced:
        body = without_range_text(body)
    lines = body.splitlines()
    caret = re.compile(r"^\s*(?:\|\s*)?[~^][~^\s]*$")
    for index, line in enumerate(lines):
        header = DIAGNOSTIC.match(line)
        if header:
            messages.append(header.group("kind") + ": " + line[header.end():])
        elif UNPLACED_ERROR.match(line):
            messages.append(UNPLACED_ERROR.sub("error: ", line, count=1))
        elif unplaced and not (caret.match(line) or re.match(r"^\s*\d+\s*\|", line)
                               or (index + 1 < len(lines) and caret.match(lines[index + 1]))):
            messages.append(line)
    message = "\n".join(messages) or body
    if unplaced:
        message = unplaced_message(probe, message)
    function = "probe_" + probe.id.replace("/", "_")
    message = re.sub(r"(?<!\d)" + str(len(function)) + re.escape(function), "<probe>", message)
    for name in (probe.staged(), function, probe.id + ".swift",
                 probe.id, probe.id.split("/")[-1] + ".swift"):
        message = message.replace(name, "<probe>")
    return message or None


def settle_unplaced(probes, unplaced, require_bare):
    require_bare()
    for probe in probes:
        if probe.id in unplaced:
            probe.head = ALONE_UNPLACED
            probe.settle("build_error", unplaced[probe.id])


def settle_build_errors(probes, diagnostics, unplaced=None, require_bare=None):
    # A gap in the known failures breaks the streak, even if a later build fills that gap.
    streak = FailureStreak("failed to build")
    pending = []
    unplaced = unplaced or {}
    for probe in probes:
        if probe.id in diagnostics:
            probe.settle("build_error", diagnostics[probe.id])
        if probe.id in unplaced:
            pending.append(probe)
            message = build_message(probe, unplaced[probe.id], unplaced=True)
        else:
            message = (build_message(probe, probe.body, unplaced=probe.head == ALONE_UNPLACED)
                       if probe.status == "build_error" else None)
        try:
            streak.record(message)
        except Stop:
            if pending:
                settle_unplaced(pending, unplaced, require_bare)
            raise


def build_alone(root, pin, python, build_dir, stage, host, probes, all_probes, require_bare, log):
    """Builds the host once with each probe by itself, a few at a time, and settles as
    `build_error` each probe that does not build that way. `require_bare` ends the run when the
    host does not build without any probe. The products are not kept, and what the compiler
    said is reported with the paths of `stage`, where the builds of all probes have them."""
    alone = os.path.join(build_dir, "alone")
    empty_directory(alone)

    def one(numbered):
        number, probe = numbered
        directory = os.path.join(alone, "%d" % number)
        own = os.path.join(directory, "stage")

        def placed(text):
            return text.replace(own + os.sep, stage + os.sep)

        try:
            status, output, table_path = build_host(root, pin, python, build_dir, own,
                                                    os.path.join(directory, "out", APP_NAME), host, [probe])
            blamed, stray = ({}, False) if status == 0 else blame(output, own, table_path, [probe])
            return status, placed(output), None if stray or probe.id not in blamed else placed(blamed[probe.id])
        finally:
            shutil.rmtree(directory, ignore_errors=True)

    # Unless the repetition limit ends the run, all placed diagnostics are settled before
    # deciding failures that require a successful bare build.
    unplaced = {}
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=ALONE_JOBS) as pool:
            for start in range(0, len(probes), ALONE_JOBS):
                batch = probes[start:start + ALONE_JOBS]
                results = list(pool.map(one, enumerate(batch, start)))
                placed = {}
                for probe, (status, output, diagnostics) in zip(batch, results):
                    log("build of the host with the probe %s alone" % probe.id, output)
                    if status != 0 and diagnostics is not None:
                        placed[probe.id] = diagnostics
                    elif status != 0:
                        unplaced[probe.id] = output
                settle_build_errors(all_probes, placed, unplaced, require_bare)
    finally:
        shutil.rmtree(alone, ignore_errors=True)
    if unplaced:
        settle_unplaced(probes, unplaced, require_bare)


def build(root, scratch, pin, python, probes, log, keychain=False):
    """Builds OracleHost.app, as the variant that may use the keychain when `keychain` says so,
    from the probes that compile. A probe with a build error is settled
    as `build_error` with its diagnostics and left out; the rest are built again without it.

    A failed build need not name every probe that does not compile, and may fail for a probe
    with an error placed in none. So after JOINT_BUILDS failed builds, or one whose errors are
    not all about probes, each probe left is built with the host by itself, which decides every
    probe that does not build alone. Every failed build after that settles a probe or ends the
    run. Only a host that does not build without any probe ends the run before that."""
    build_dir = os.path.join(scratch, "build")
    stage = os.path.join(scratch, "stage")
    empty_directory(build_dir)
    kit = swift_sources(os.path.join(root, "conformance", "ProbeKit", "Sources"), "ProbeKit")
    host = swift_sources(os.path.join(HERE, "Sources", "Core"), "the host") + swift_sources(os.path.join(HERE, "Sources", "App"), "the host")
    if keychain:
        host += entitlement_link_arguments(build_dir, BUNDLE_ID)
    status, output = swiftc(pin, ["-parse-as-library", "-module-name", "ProbeKit", "-emit-module", "-emit-module-path",
                                  os.path.join(build_dir, "ProbeKit.swiftmodule"), "-emit-library", "-static",
                                  "-o", os.path.join(build_dir, "libProbeKit.a")] + kit)
    log("build of ProbeKit", output)
    if status != 0:
        raise Stop(EXIT_FAILED, "ProbeKit does not build for the simulator:\n%s" % shorten(output))

    bare_builds = []

    def require_bare():
        if bare_builds:
            return
        directory = os.path.join(build_dir, "bare")
        try:
            status, output, _ = build_host(root, pin, python, build_dir, os.path.join(directory, "stage"),
                                           os.path.join(directory, "out", APP_NAME), host, [])
        finally:
            shutil.rmtree(directory, ignore_errors=True)
        log("build of the host without any probe", output)
        if status != 0:
            raise Stop(EXIT_FAILED, "OracleHost does not build without any probe:\n%s" % shorten(output))
        bare_builds.append(True)

    app = os.path.join(build_dir, APP_NAME + ".app")
    remaining = [probe for probe in probes if probe.status is None]
    failed = 0
    alone_built = False
    while remaining:
        status, output, table_path = build_host(root, pin, python, build_dir, stage, os.path.join(app, APP_NAME), host, remaining)
        log("build of the host with %d probes" % len(remaining), output)
        if status == 0:
            return app
        failed += 1
        blamed, stray = blame(output, stage, table_path, remaining)
        unplaced = stray or not blamed
        if unplaced and alone_built:
            raise Stop(EXIT_FAILED, "OracleHost does not build from probes that each build with it alone, and %s:\n%s"
                       % ("an error is about no probe" if stray else "no diagnostic is about a probe", shorten(output)))
        if unplaced:
            require_bare()
        else:
            settle_build_errors(probes, blamed)
            remaining = [probe for probe in remaining if probe.status is None]
        if remaining and not alone_built and (unplaced or failed >= JOINT_BUILDS):
            build_alone(root, pin, python, build_dir, stage, host, remaining, probes, require_bare, log)
            alone_built = True
            remaining = [probe for probe in remaining if probe.status is None]
    return None


def bundle(root, pin, app, classes, bundle_id=BUNDLE_ID):
    """Completes the bundle around the executable: Info.plist, the test fonts, the class names.
    Only the pinned test fonts are listed in UIAppFonts; the other font files are not registered."""
    def copy_font(file):
        name = os.path.basename(file)
        try:
            body = read_regular(os.path.join(root, file), "the test font")
        except ValueError as error:
            raise Stop(EXIT_FAILED, str(error))
        with open(os.path.join(app, name), "wb") as f:
            f.write(body)
        return name

    fonts = [copy_font(pin["test_fonts"][face]["file"]) for face in ("regular", "bold")]
    for file, _ in UNREGISTERED_FONTS:
        copy_font(file)
    with open(os.path.join(app, "public-classes.txt"), "w", encoding="utf-8") as f:
        f.write("".join(name + "\n" for name in classes))
    with open(os.path.join(app, "Info.plist"), "wb") as f:
        plistlib.dump({
            "CFBundleIdentifier": bundle_id,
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


# ---- The keychain (../README.md, "The keychain") ----

def entitlement_link_arguments(directory, bundle_id):
    """Writes the entitlements of an app of ours and returns the linker's arguments that put them
    into the executable, in the section Xcode writes them to for the simulator. Nothing is signed
    with them, so no account, team, certificate, or profile is needed."""
    path = os.path.join(os.path.abspath(directory), "entitlements.plist")
    identifier = "%s.%s" % (APPLICATION_PREFIX, bundle_id)
    with open(path, "wb") as f:
        plistlib.dump({"application-identifier": identifier, "keychain-access-groups": [identifier]}, f)
    return [word for argument in ("-sectcreate", "__TEXT", "__entitlements", path) for word in ("-Xlinker", argument)]


def entitlement_build_settings(directory, bundle_id):
    """The same for an app Xcode builds, as build settings by name. A debug dylib would leave the
    executable that is launched without the section, and the project's own entitlements file
    would write the section a second time."""
    words = entitlement_link_arguments(directory, bundle_id)
    words[-1] = '"%s"' % words[-1]  # a setting's words are split at spaces
    return {"OTHER_LDFLAGS": ["$(inherited)"] + words, "ENABLE_DEBUG_DYLIB": "NO", "CODE_SIGN_ENTITLEMENTS": ""}


def reset_keychain(udid):
    """Empties the keychain of the dedicated device, which removing an app does not do."""
    simctl(["keychain", udid, "reset"], "emptying the keychain")


# ---- The dedicated device (§7.2 step 2) ----

def simctl(arguments, what, timeout=600):
    status, out, err = tool(["xcrun", "simctl"] + arguments, timeout=timeout)
    if status != 0:
        raise Stop(EXIT_FAILED, "%s failed (xcrun simctl %s):\n%s" % (what, " ".join(arguments[:2]), shorten(err or out)))
    return out


def prepare_simulator(pin):
    """Creates the dedicated device if necessary and boots it."""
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
    return udid


def prepare_device(pin, app):
    """Installs the probe host on the dedicated device and returns its data container."""
    udid = prepare_simulator(pin)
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
    if type(document.get("schema")) is not int or document["schema"] != RESULT_SCHEMA:  # neither true nor 1.0 is the integer 1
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


def remove_stale_console(udid, pin, status, console):
    """Removes the one console FIFO a refusal names; whether it did."""
    if status != 17:
        return False
    paths = re.findall(r"(?m)^Unable to establish FIFO at (/[^\r\n]+): Error 17\r?$", console)
    if len(paths) != 1:
        return False
    path = paths[0]
    tmp, name = os.path.split(path)
    data = os.path.dirname(tmp)
    if (not re.fullmatch(r"launch_console-[0-9]+-[0-9]+", name)
            or not data.endswith("/" + udid + "/data")
            or path != os.path.join(data, "tmp", name)):
        return False
    differences = []
    devices = simctl_list("devices", differences)
    if devices is None:
        raise Stop(EXIT_FAILED, differences[0])
    found = named_devices(devices, pin["device"]["simulator_name"])
    if len(found) != 1 or found[0][1].get("udid") != udid or found[0][1].get("dataPath") != data:
        return False
    if os.path.islink(data) or os.path.islink(tmp) or not os.path.isdir(tmp):
        return False
    try:
        if stat.S_ISFIFO(os.lstat(path).st_mode):
            os.unlink(path)
            return True
    except FileNotFoundError:
        pass  # the FIFO has already gone
    return False


class Runner:
    def __init__(self, pin, work, udid, container, timeout, log, keychain=False):
        self.pin = pin
        self.keychain = keychain  # each launch then runs one probe, on an empty keychain
        self.work = work
        self.udid = udid
        self.directory = os.path.join(container, "Documents", "oracle")
        self.timeout = timeout
        self.log = log
        self.launches = 0
        self.input = None  # the bytes the probe of this launch reads, with --input

    def launch(self, probes, run):
        """One launch of the host for the probes, in order. Returns the journal's events and the
        console output. A launch simctl refuses (it ends with a failure and nothing is where the
        journal belongs) is made again, LAUNCH_ATTEMPTS times in all. Anything there that is not
        the journal of the launch's token was left by a host that started: the run stops. Hosts that
        crashed can leave a row of console FIFOs, and each launch meets the one of its own number: a
        refusal whose FIFO was removed is not counted, for up to STALE_CONSOLES of them."""
        self.launches += 1
        title = "run %d, launch %d" % (run, self.launches)
        attempt, removed = 1, 0
        if self.keychain:
            reset_keychain(self.udid)
        while True:
            token = "r%d-l%d-%s" % (run, self.launches, os.urandom(6).hex())
            status, console = self.start(probes, token)
            journal = os.path.join(self.directory, "out", "journal.txt")
            events = read_journal(journal, token)
            if events is not None:
                self.log(title, console)
                return events, console
            if status is None or status == 0 or os.path.lexists(journal):
                self.log(title, console)
                raise Stop(EXIT_FAILED, "the host did not start the plan it was given:\n%s" % shorten(console))
            self.log("%s: simctl refused with status %d, attempt %d of %d" % (title, status, attempt, LAUNCH_ATTEMPTS), console)
            if removed < STALE_CONSOLES and attempt < LAUNCH_ATTEMPTS and remove_stale_console(self.udid, self.pin, status, console):
                removed += 1
            elif attempt < LAUNCH_ATTEMPTS:
                attempt += 1
            else:
                raise Stop(EXIT_FAILED, "the host did not start the plan it was given: simctl refused each of %d launches, the last with status %d:\n%s"
                                        % (LAUNCH_ATTEMPTS, status, shorten(console)))

    def start(self, probes, token):
        """Writes the plan under the token and has simctl launch the host once. Returns simctl's
        exit status, or None when the host did not end in time and was terminated, and the
        console output."""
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
        environment.pop("SIMCTL_CHILD_" + INPUT_VARIABLE, None)
        given = os.path.join(self.directory, INPUT_NAME)
        if os.path.lexists(given):
            if os.path.islink(given) or not os.path.isfile(given):
                raise Stop(EXIT_FAILED, "%s is in the way and is not a regular file" % given)
            os.remove(given)
        if self.input is not None:
            with open(given, "wb") as f:
                f.write(self.input)
            environment["SIMCTL_CHILD_" + INPUT_VARIABLE] = given
        language = re.split(r"[_-]", self.pin["locale"])[0]
        argv = ["xcrun", "simctl", "launch", "--console", "--terminate-running-process", self.udid, BUNDLE_ID,
                "-AppleLocale", self.pin["locale"], "-AppleLanguages", "(%s)" % language]
        budget = LAUNCH_ALLOWANCE + len(probes) * (self.timeout + 1.0)
        try:
            done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=budget, env=environment)
        except subprocess.TimeoutExpired as error:
            tool(["xcrun", "simctl", "terminate", self.udid, BUNDLE_ID], timeout=60)
            return None, (error.stdout or b"").decode("utf-8", "replace") + "\noracle: the host did not end within %ds and was terminated\n" % budget
        except OSError as error:
            raise Stop(EXIT_FAILED, "the host cannot be launched (%s)" % type(error).__name__)
        return done.returncode, done.stdout.decode("utf-8", "replace")

    def clear(self):
        """Removes the plan and the output of the last launch, which name the probes that ran,
        from the app's data container. Whatever else is there is not the run's and stays."""
        plan, out = os.path.join(self.directory, "plan.json"), os.path.join(self.directory, "out")
        if os.path.islink(self.directory) or not os.path.isdir(self.directory):
            return
        for path in (plan, os.path.join(self.directory, INPUT_NAME)):
            if os.path.isfile(path) and not os.path.islink(path):
                os.remove(path)
        if os.path.isdir(out) and not os.path.islink(out):
            shutil.rmtree(out)
        if not os.listdir(self.directory):
            os.rmdir(self.directory)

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
        streak = FailureStreak("ended the host")
        while remaining:
            planned = remaining[:1] if self.keychain else remaining
            events, console = self.launch(planned, run)
            self.check_environment(events, console)
            expected = iter(planned)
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
                        streak.record(None)
                        probe.settle("error", "the host's registration table has no row for this probe")
                        settled += 1
                    else:
                        current = probe
                elif word in ("done", "timeout") and current is not None and rest == current.id:
                    streak.record(None)
                    if word == "timeout":
                        log, own = since_start(console, current.id)
                        current.settle("timeout", "the probe ran for more than %g seconds\n%s" % (self.timeout, log), shared=not own)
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
                log, own = since_start(console, current.id)
                current.settle("crash", log, shared=not own)
                messages = re.findall(r"(?m)(?:^|Fatal error: )(ProbeKit: [^\r\n]*)", log) if own else []
                streak.record(messages[-1] if messages else None)
                settled += 1
            if settled == 0:
                raise Stop(EXIT_FAILED, "the host ran none of the probes it was given:\n%s" % shorten(console))
            remaining = remaining[settled:]
            if ended and settled < len(planned):
                raise Stop(EXIT_FAILED, "the host ended with %d planned probes not run" % (len(planned) - settled))


def read_input(path):
    """The batch of --input: an object with a list `cases` of objects that each have an `id`."""
    try:
        data = read_regular(path, "the input")
        batch = strict_json(data, "the input")
    except ValueError as error:
        raise Stop(EXIT_UNUSABLE, str(error))
    cases = batch.get("cases") if isinstance(batch, dict) else None
    if not isinstance(cases, list) or not all(isinstance(case, dict) and isinstance(case.get("id"), str) and CASE_ID.match(case["id"]) for case in cases):
        raise Stop(EXIT_UNUSABLE, "the input is not an object with a list `cases` of objects that each have an `id` of at most 80 "
                                  "letters, digits, `_`, `.`, and `-`")
    if len({case["id"] for case in cases}) != len(cases):
        raise Stop(EXIT_UNUSABLE, "the input has a case twice")
    return batch


def last_case(log):
    """The case the probe was in when the host ended: the id on the last marker line it printed."""
    for line in reversed(log.splitlines()):
        line = line.strip()
        if line.startswith(CASE_MARKER):
            return line[len(CASE_MARKER):]
    return None


def run_cases(runner, probe, batch):
    """The runs of one probe that reads --input (README.md, "Input"). A case that ends the host
    takes no other case with it: the host is launched again with the input less that case, in
    this run and the later ones. The documents the runs are compared by are of the same cases,
    so when a case first ends the host in a later run than the first, the runs begin again."""
    ended = {}
    timeouts = 0
    again = True
    while again:
        again = False
        probe.documents, probe.screenshots = [], []
        for run in range(1, RUNS + 1):
            while True:
                pending = [case for case in batch["cases"] if case["id"] not in ended]
                runner.input = (json.dumps(dict(batch, cases=pending), sort_keys=True) + "\n").encode("utf-8")
                runner.run([probe], run)
                if probe.status not in ("crash", "timeout"):
                    break
                identifier = last_case(probe.body)
                timeouts += probe.status == "timeout"
                if probe.shared or identifier not in {case["id"] for case in pending}:
                    return  # the probe ended the host outside every case: the outcome is the probe's
                if len(ended) >= MAX_ENDED or timeouts > MAX_CASE_TIMEOUTS:
                    probe.head = "more cases ended the host than one run isolates (%d, or %d by running too long); the last one:" % (MAX_ENDED, MAX_CASE_TIMEOUTS)
                    return
                ended[identifier] = {"status": probe.status, "detail": probe.detail}
                probe.status, probe.body, probe.shared = None, "", False
                again = again or run > 1
            if probe.status is not None or again:
                break
        if probe.status is not None:
            break
    probe.cases = ended


def since_start(console, identifier):
    """What the host printed from the start of a probe on: the log of a probe that ended it, and
    whether it is that probe's alone. A console without the line of the probe's start is given
    whole, and then holds what the probes before it printed too."""
    marker = "OracleHost: start %s" % identifier
    lines = console.splitlines()
    starts = [index for index, line in enumerate(lines) if line.strip() == marker]
    return "\n".join(lines[starts[-1]:] if starts else lines), bool(starts)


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


OTHER_SET = "a probe is in one set, and a golden changes only by an oracle run that makes one (PROMPT.md §2.3)"
# What a run says of a public probe whose golden took the place of the holdout golden of the same id
# (README.md, "What is written" and "Report"): the first line of the detail, and all of it outside the holdout.
REPLACED = "the golden of an earlier run for the same id in the other set of probes was replaced by this run's golden"
NOT_REMOVED = "this run's golden was written, and the golden of an earlier run for the same id in the other set of probes could not be removed"


class OtherSet(ValueError):
    """An error of write_golden about the golden of the same id in the other set. `written` is the
    golden that this run wrote before the error, relative to --out, or None when it wrote none."""

    def __init__(self, message, written=None):
        ValueError.__init__(self, message)
        self.written = written


def golden_file(out, identifier, holdout):
    return os.path.join(out, "conformance", "goldens", *((["_holdout"] if holdout else []) + [identifier + ".json"]))


# The quarantine line of a holdout probe goes to the holdout's list, beside its list of passing
# probes, below a name the hooks keep from implementers (PROMPT.md §7.4); every other line goes
# to the public list (tools/comparator/README.md, "Documents").
QUARANTINE_LISTS = {False: ("conformance", "quarantine.txt"), True: ("conformance", "goldens", "_holdout", "quarantine.txt")}


def quarantine_path(out, holdout):
    return os.path.join(out, *QUARANTINE_LISTS[holdout])


def quarantine_file(out, holdout):
    """The path of the quarantine list of a set, or None when there is no such file yet."""
    parts = QUARANTINE_LISTS[holdout]
    directory = out
    for name in parts[:-1]:
        directory = enter(directory, name, False)
        if directory is None:
            return None
    twins = [entry for entry in os.listdir(directory) if entry.lower() == parts[-1] and entry != parts[-1]]
    if twins:
        raise ValueError("%s: %s is there in another letter case" % (os.path.join(directory, twins[0]), parts[-1]))
    path = os.path.join(directory, parts[-1])
    return path if os.path.lexists(path) else None


def quarantined(out, holdout):
    """The bytes of the quarantine list of a set and the ids it lists."""
    path = quarantine_file(out, holdout)
    existing = read_regular(path, "the quarantine list") if path is not None else b""
    listed = set()
    for line in existing.decode("utf-8", "replace").splitlines():
        words = line.split("#")[0].split()
        if words:
            listed.add(words[0])
    return existing, listed


def quarantine_listing(out, identifier):
    """The path of the quarantine list that lists the id, of either set, or None."""
    for holdout in (False, True):
        if identifier in quarantined(out, holdout)[1]:
            return quarantine_path(out, holdout)
    return None


def earlier_holdout_golden(out, identifier):
    """The holdout golden of this id that a public probe's golden replaces, or None when there is
    none. Every directory on its path must be a real directory spelled exactly so, and the golden a
    regular file spelled exactly so: anything else may hide a golden and is never removed through,
    so it raises OtherSet naming the entry."""
    parts = identifier.split("/")
    directory = out
    for name in ["conformance", "goldens", "_holdout"] + parts[:2]:
        try:
            directory = enter(directory, name, False)
        except ValueError as error:
            raise OtherSet("%s; it stands where the golden of the same id in the other set of probes would be, and nothing "
                           "is removed through it" % error)
        if directory is None:
            return None
    name = parts[2] + ".json"
    twins = [entry for entry in os.listdir(directory) if entry.lower() == name.lower() and entry != name]
    if twins:
        raise OtherSet("%s: %s is there in another letter case, where the golden of the same id in the other set of probes "
                       "would be; it is not removed" % (os.path.join(directory, twins[0]), name))
    path = os.path.join(directory, name)
    if not os.path.lexists(path):
        return None
    if not stat.S_ISREG(os.lstat(path).st_mode):
        raise OtherSet("%s: in the place of the golden of the same id in the other set of probes and not a regular file; "
                       "it is not removed" % path)
    return path


def write_golden(out, probe, data):
    """Writes the golden of a probe whose runs agreed, in place of the one an earlier oracle run
    wrote, and returns its path and the path of the golden it removed (or None), each relative to
    `out`. A quarantine line for the probe says the opposite of this outcome, and no tool may drop
    it: the golden is then not written, and the error names the list. A probe is in one set. For a
    holdout probe a public golden of the same id stands in the way, since a probe that is or was
    public never moves into the holdout: nothing is written, and the error names it. For a public
    probe the holdout golden of the same id, left from when the probe was in the holdout, is
    removed once the new golden is written, so that the id has one golden, in the set the probe
    is in; when it cannot be removed, the error says so and carries the golden written."""
    listing = quarantine_listing(out, probe.id)
    if listing is not None:
        other_set = not probe.holdout and listing == quarantine_path(out, True)
        raise (OtherSet if other_set else ValueError)("%s lists %s as quarantined, and this run would give it a golden; the list changes only by the "
                         "quarantine rules of PROMPT.md §7.2; %s" % (listing, probe.id, REPAIR_UNDER_NEW_NAME % probe.id))
    earlier = None
    if probe.holdout:
        other = golden_file(out, probe.id, False)
        if os.path.lexists(other):
            raise OtherSet("%s: a golden of an earlier run is there for the same id in the other set of probes; %s"
                           % (other, OTHER_SET))
    else:
        earlier = earlier_holdout_golden(out, probe.id)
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
    written = os.path.relpath(path, out)
    if earlier is None:
        return written, None
    try:
        os.remove(earlier)
    except OSError as error:
        raise OtherSet("%s: the golden of an earlier run for the same id in the other set of probes cannot be removed (%s)"
                       % (earlier, type(error).__name__), written)
    return written, os.path.relpath(earlier, out)


SOURCE_DIGEST = re.compile(r"[0-9a-f]{64}\Z")
CHANGED = ("the golden of an earlier oracle run, made from another source of this probe, was removed; "
           "this source has no golden (ADR-0059)")


def golden_entry(out, identifier, holdout):
    """The path of the probe's golden in one set, or None when there is none. Every directory on
    the way must be a real directory spelled exactly so, and the golden a regular file spelled
    exactly so; anything else may hide a golden and raises ValueError naming the entry."""
    parts = identifier.split("/")
    directory = out
    for name in ["conformance", "goldens"] + (["_holdout"] if holdout else []) + parts[:2]:
        directory = enter(directory, name, False)
        if directory is None:
            return None
    name = parts[2] + ".json"
    twins = [entry for entry in os.listdir(directory) if entry.lower() == name.lower() and entry != name]
    if twins:
        raise ValueError("%s: %s is there in another letter case" % (os.path.join(directory, twins[0]), name))
    path = os.path.join(directory, name)
    if not os.path.lexists(path):
        return None
    if not stat.S_ISREG(os.lstat(path).st_mode):
        raise ValueError("%s: in the place of a golden and not a regular file" % path)
    return path


def changed_golden(out, identifier, holdout, source):
    """For a probe of this source whose runs did not agree: the path of the golden in its own set
    that an earlier oracle run made from another source, which this outcome supersedes (ADR-0059),
    or None when the probe has no golden. Raises OtherSet for a golden of the id in the other set,
    and ValueError naming the golden for one of this same source or one that does not say of
    which source of this probe it is: no outcome of this source supersedes those."""
    try:
        other = golden_entry(out, identifier, not holdout)
    except ValueError as error:
        raise OtherSet("%s; it stands where the golden of the same id in the other set of probes would be" % error)
    if other is not None:
        raise OtherSet("%s: a golden of an earlier run is there for the same id in the other set of probes; %s" % (other, OTHER_SET))
    path = golden_entry(out, identifier, holdout)
    if path is None:
        return None
    data = read_regular(path, "the golden")
    try:
        golden = strict_json(data, "the golden")
    except ValueError as error:
        raise ValueError("%s: %s, so it cannot say of which source it is" % (path, error))
    digest = golden.get("source_sha256") if isinstance(golden, dict) else None
    if not isinstance(golden, dict) or golden.get("probe") != identifier or not isinstance(digest, str) or not SOURCE_DIGEST.match(digest):
        raise ValueError("%s: the golden does not name this probe and a source_sha256 of 64 hexadecimal digits" % path)
    if digest == source:
        raise ValueError("%s: a golden of an earlier run is there for this same source, whose %d runs did not agree now; one source "
                         "with two outcomes is a contradiction between oracle runs (PROMPT.md §2.3)" % (path, RUNS))
    return path


def quarantine(out, identifiers, replacing=None, *, holdout):
    """Appends the probes to the quarantine lists, each once: those of `holdout`, the ids of
    holdout probes, to the holdout's list, the others to conformance/quarantine.txt. An id that
    either list holds already gets no line. A golden that an earlier run left for one of them
    says the opposite of this outcome, and no tool may remove it: nothing is appended then, and
    the error names the golden. `replacing` maps each probe whose golden of another source the
    caller removes after the line is written (ADR-0059) to its set and source; for those,
    changed_golden decides instead."""
    replacing = replacing or {}
    for identifier in identifiers:
        if identifier in replacing:
            changed_golden(out, identifier, *replacing[identifier])
            continue
        for held in (False, True):
            if os.path.lexists(golden_file(out, identifier, held)):
                raise ValueError("%s: a golden of an earlier run is there for a probe whose %d runs did not agree; a golden "
                                 "changes only by an oracle run that makes one (PROMPT.md §2.3)" % (golden_file(out, identifier, held), RUNS))
    lists = {held: quarantined(out, held) for held in (False, True)}
    listed = lists[False][1] | lists[True][1]
    for held in (False, True):
        added = "".join("%s %s\n" % (identifier, QUARANTINE_NOTE) for identifier in identifiers
                        if (identifier in holdout) == held and identifier not in listed)
        if not added:
            continue
        directory = out
        for name in QUARANTINE_LISTS[held][:-1]:
            directory = enter(directory, name, True)
        existing = lists[held][0]
        if existing and not existing.endswith(b"\n"):
            added = "\n" + added
        fd = os.open(os.path.join(directory, QUARANTINE_LISTS[held][-1]), os.O_WRONLY | os.O_APPEND | os.O_CREAT | os.O_NOFOLLOW, 0o644)
        with os.fdopen(fd, "wb") as f:
            f.write(added.encode("utf-8"))


# ---- The run ----

class Refusing(argparse.ArgumentParser):
    """A parser that says why it refuses a command line instead of printing it and exiting."""

    def error(self, message):
        raise ValueError(message)


def inside(path, tree):
    return path == tree or path.startswith(tree.rstrip(os.sep) + os.sep)


def work_problem(work, root, out):
    """Why the run cannot clear and fill this work directory, or None. What the run removes there
    (`logs`, `shots`, `build`, `stage`, `conformance/holdout`) must be nothing it reads or
    writes elsewhere: the probe trees, the tools, the goldens, this program."""
    if os.path.lexists(work) and (os.path.islink(work) or not os.path.isdir(work)):
        return "--work %s is not a directory" % work
    real = os.path.realpath(work)
    for what, path in (("--root", root), ("--out", out), ("the run's own program", HERE)):
        if inside(os.path.realpath(path), real):
            return "--work %s is or holds %s (%s), and the run clears its work directory" % (work, what, path)
    for tree in (os.path.join(root, "conformance"), os.path.join(root, "tools"), os.path.join(root, "api-docs"),
                 os.path.join(out, "conformance"), HERE):
        if inside(real, os.path.realpath(tree)):
            return "--work %s lies in %s, which the run reads or writes, and the run clears its work directory" % (work, tree)
    return None


def command_line(argv, held):
    """The arguments, the work directory if the command line names one the run can use, and the
    Stop of a command line that is refused. Nothing is created, removed, or written here: a
    command line is judged whole before the run touches anything."""
    def options(parser, names):
        for name in names:
            parser.add_argument(name)
        return parser

    places = options(argparse.ArgumentParser(add_help=False, allow_abbrev=False), ("--root", "--out", "--work"))
    parser = options(Refusing(add_help=False, allow_abbrev=False), ("--root", "--out", "--work", "--timeout", "--ids-file", "--input"))
    parser.add_argument("probes", nargs="*")
    args, refusal = None, None
    try:
        args = parser.parse_args(argv)
    except ValueError as error:
        refusal = Stop(EXIT_UNUSABLE, "the command line cannot be used: %s\nusage: %s" % (error, USAGE))
    try:
        stated = args if args is not None else places.parse_known_args(argv)[0]
    except SystemExit:
        return None, None, refusal
    root = os.path.abspath(stated.root) if stated.root is not None else os.path.dirname(os.path.dirname(HERE))
    out = os.path.abspath(stated.out) if stated.out else root
    work = os.path.abspath(stated.work) if stated.work else os.path.join(root, "oracle", "cache", "run")
    if args is None:
        # The parser's message quotes arguments, and one of them may name a holdout probe.
        names = holdout_names(root)
        for argument in argv:
            areas = named_holdout(argument, names)
            if areas is not None:
                held.seal(areas)
    else:
        args.root, args.out = root, out
    for what, place in (("--root", root), ("--out", out)):
        if refusal is None and not os.path.isdir(place):
            refusal = Stop(EXIT_UNUSABLE, "%s %s is not a directory" % (what, place))
    problem = work_problem(work, root, out)
    if problem is not None:
        return args, None, refusal or Stop(EXIT_UNUSABLE, problem)
    if not stated.work and not os.path.isdir(root):
        work = None  # the default lies in a root that is not there, and no root is made for it
    if refusal is None:
        try:
            args.timeout = float(args.timeout if args.timeout is not None else "10")
        except ValueError:
            args.timeout = math.nan
        if not (math.isfinite(args.timeout) and 0 < args.timeout <= MAX_TIMEOUT):
            refusal = Stop(EXIT_UNUSABLE, "--timeout must be a number of seconds above 0 and at most %d" % MAX_TIMEOUT)
    return args, work, refusal


def clear_work(work):
    """Removes what an earlier run left below --work, so that whatever this run ends with, the
    report, logs, screenshots, and build products found there afterwards are its own. An entry
    that is in the way stays and stops the run, after everything else has been cleared."""
    for name in os.listdir(work):
        path = os.path.join(work, name)
        if name == "report.json" or (name.startswith("report.json.") and name.endswith(".tmp")):
            if os.path.isfile(path) and not os.path.islink(path):
                os.remove(path)
    blocked = None
    held = work
    for name in HELD_WORK.split(os.sep):
        held = os.path.join(held, name)
        if blocked is None and (os.path.islink(held) or (os.path.lexists(held) and not os.path.isdir(held))):
            blocked = held
    for path in [os.path.join(work, name) for name in ("logs", "shots", "build", "stage", "keychain")] + ([held] if blocked is None else []):
        if os.path.islink(path) or (os.path.lexists(path) and not os.path.isdir(path)):
            blocked = blocked or path
        elif os.path.isdir(path):
            shutil.rmtree(path)
    parent = os.path.dirname(held)
    if blocked is None and os.path.isdir(parent) and not os.listdir(parent):
        os.rmdir(parent)
    if not os.path.lexists(os.path.join(work, "shots")):
        os.mkdir(os.path.join(work, "shots"))  # there after every run, empty unless this run kept a screenshot
    if blocked is not None:
        raise Stop(EXIT_FAILED, "%s is in the way and is not a directory" % blocked)


def execute(args, probes_out, held):
    pin, pin_digest = load_pin(args.root)
    ids = requested_ids(args, held)
    batch = None
    if args.input is not None:
        if len(ids) != 1:
            raise Stop(EXIT_UNUSABLE, "--input is read by one probe; %d were asked for" % len(ids))
        batch = read_input(args.input)
    differences = environment_differences(args.root, pin)
    if differences:
        raise Stop(EXIT_ENVIRONMENT, "\n".join(differences))

    python = sys.executable
    rows = registry(args.root, python, args.work, held)
    for identifier in ids:
        if identifier in rows and rows[identifier]["holdout"]:
            held.add(identifier)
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

    # Build logs quote sources and launch logs name probes, the table lists them, and the app
    # holds them: with a holdout probe in the run all of it is kept in the holdout's directory.
    scratch = os.path.join(args.work, HELD_WORK) if held else args.work
    os.makedirs(scratch, exist_ok=True)
    empty_directory(os.path.join(scratch, "logs"))
    counter = [0]

    def log(title, text):
        counter[0] += 1
        with open(os.path.join(scratch, "logs", "%03d.log" % counter[0]), "w", encoding="utf-8") as f:
            f.write("# %s\n%s" % (title, text))

    for keychain in (False, True):
        group = [probe for probe in probes if probe.keychain is keychain]
        if not group:
            continue
        place = os.path.join(scratch, "keychain") if keychain else scratch
        os.makedirs(place, exist_ok=True)
        app = build(args.root, place, pin, python, group, log, keychain)
        if app is None:
            continue
        bundle(args.root, pin, app, classes)
        udid, container = prepare_device(pin, app)
        runner = Runner(pin, args.work, udid, container, args.timeout, log, keychain)
        try:
            if batch is not None:
                run_cases(runner, group[0], batch)
            for run in range(1, RUNS + 1 if batch is None else 1):
                running = [probe for probe in group if probe.status is None]
                if running:
                    runner.run(running, run)
        except BaseException:
            try:
                runner.clear()
            except OSError:
                pass  # what stopped the run is the cause to report, not this
            raise
        runner.clear()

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
        listed = [(quarantine_path(args.out, kind), quarantined(args.out, kind)[1]) for kind in (False, True)]
        listings = {probe.id: next((path for path, ids in listed if probe.id in ids), None) for probe in probes}
    except (ValueError, OSError) as error:
        raise Stop(EXIT_FAILED, "the quarantine list cannot be used, so no golden was written: %s" % error)
    for probe in probes:
        # What an earlier run left and this outcome contradicts is named, never changed: a
        # golden of the probe, or one of the same id in the other set, which the probe has left.
        # The holdout golden of a public probe whose runs agreed is replaced by write_golden below.
        places = [golden_file(args.out, probe.id, kind) for kind in (probe.holdout, not probe.holdout)]
        found = [place for place in places if os.path.lexists(place)]
        outcome, said = probe.status, None
        if probe.status in NO_GOLDEN and found:
            said = "this run gives the probe no golden (%s), and %s holds the golden of an earlier run%s; a golden changes only " \
                   "by an oracle run that makes one (PROMPT.md §2.3)" % (probe.status, found[0], ", and so does " + found[1] if len(found) > 1 else "")
        elif probe in agreed and listings[probe.id] is not None:
            outcome = "the %d runs agreed" % RUNS
            found = [listings[probe.id]]
            said = "the %d runs agreed, and %s lists the probe as quarantined; the list changes only by the quarantine rules " \
                   "of PROMPT.md §7.2; %s" % (RUNS, listings[probe.id], REPAIR_UNDER_NEW_NAME % probe.id)
        elif probe in agreed and probe.holdout and places[1] in found:
            outcome = "the %d runs agreed" % RUNS
            found = [places[1]]
            said = "the %d runs agreed, and %s holds a golden of an earlier run for the same id in the other set of probes; %s" \
                   % (RUNS, places[1], OTHER_SET)
        if said is not None:
            public = None
            if not probe.holdout and (golden_file(args.out, probe.id, True) in found or quarantine_path(args.out, True) in found):
                held.seal()  # the place named is one of the holdout's goldens or its quarantine list
                public = WITHHELD_EARLIER % outcome
            probe.overrule(said, public)
    disagreeing = [probe.id for probe in probes if probe.status == "quarantined"]
    if disagreeing:
        try:
            quarantine(args.out, disagreeing, holdout={probe.id for probe in probes if probe.holdout})
        except (ValueError, OSError) as error:
            raise Stop(EXIT_FAILED, "the quarantine list cannot be used, so no golden was written: %s" % error)
    for probe in agreed:
        if probe.status is None:
            try:
                probe.golden, removed = write_golden(args.out, probe, probe.documents[0])
                probe.settle("golden")
                if removed is not None:
                    held.seal()  # the place named is one of the holdout's goldens
                    probe.head, probe.public_head = "%s\n%s was removed" % (REPLACED, os.path.join(args.out, removed)), REPLACED
            except OtherSet as error:
                probe.settle("error")
                if error.written is None:
                    probe.head, public = "the golden cannot be written: %s" % error, WITHHELD_EARLIER % ("the %d runs agreed" % RUNS)
                else:
                    probe.head, public = "%s\n%s" % (NOT_REMOVED, error), NOT_REMOVED
                if not probe.holdout:
                    held.seal()  # the error names a place of the holdout's goldens
                    probe.public_head = public
            except (ValueError, OSError) as error:
                probe.settle("error", "the golden cannot be written: %s" % error)
    return pin_digest


def write_report(path, text):
    """Writes a report in place of nothing or of a regular file; never through a link. The
    temporary file has one name, so a run that fails here leaves nothing a later run keeps."""
    temporary = path + ".tmp"
    for taken in (path, temporary):
        if os.path.lexists(taken) and (os.path.islink(taken) or not os.path.isfile(taken)):
            raise OSError("in the way and not a regular file")
    try:
        fd = os.open(temporary, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o644)
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(text)
        os.replace(temporary, path)
    except OSError:
        try:
            os.remove(temporary)
        except OSError:
            pass
        raise


def without_holdout(report, held, probes, work):
    """What may be said of a run outside the holdout's directory (PROMPT.md §7.4): the public
    probes, the areas whose holdout probes got no golden, and where the whole report is."""
    golden = {probe.id for probe in probes if probe.status == "golden"}
    details = {probe.id: probe.public_detail(held) for probe in probes}
    public = dict(report)
    public["probes"] = [dict(entry, detail=details[entry["id"]]) for entry in report["probes"] if not entry["holdout"]]
    public["holdout_report"] = HELD_REPORT
    public["holdout_failed_areas"] = sorted({area_of(identifier) for identifier in held.ids if identifier not in golden} | held.areas)
    if report["error"] is not None:
        public["error"] = "the run stopped; it names a holdout probe, so why is in %s below --work" % HELD_REPORT if work is not None \
            else "the run stopped; it names a holdout probe, and the command line gives no --work to say why in"
    return public


def main(argv):
    probes = []
    held = Held()
    report = {"report": REPORT_VERSION, "oracle_env_sha256": None, "error": None, "probes": []}
    work = None
    trace = ""
    try:
        if sys.version_info < (3, 9):
            raise Stop(EXIT_FAILED, "this python3 is older than 3.9")
        args, usable, refusal = command_line(argv, held)
        if usable is not None:
            os.makedirs(usable, exist_ok=True)
            work = usable
            clear_work(work)
        if refusal is not None:
            raise refusal
        args.work = work
        report["oracle_env_sha256"] = execute(args, probes, held)
        statuses = {probe.status for probe in probes}
        status = EXIT_FAILED if "error" in statuses else EXIT_GOLDENS if statuses == {"golden"} else EXIT_NO_GOLDEN
    except Stop as stop:
        status = stop.status
        report["error"] = stop.message
        if isinstance(stop, RepeatedFailure):
            report["repeated_failure"] = True
    except Exception as error:  # nothing may end the run without a report and a status of the table
        status = EXIT_FAILED
        report["error"] = "the run failed: %s: %s" % (type(error).__name__, error)
        trace = traceback.format_exc()
    for probe in probes:
        probe.settle("error", "the run stopped before this probe was decided")
    for probe in probes:
        entry = {"id": probe.id, "holdout": probe.holdout, "source_sha256": probe.digest, "status": probe.status,
                 "detail": probe.detail, "screenshots": probe.screenshots}
        if probe.golden is not None:
            entry["golden"] = probe.golden
        if probe.keychain:
            entry["keychain"] = True
        if probe.cases is not None:
            entry["cases"] = probe.cases
        report["probes"].append(entry)
    report["exit"] = status

    # The whole report goes to the holdout's directory when the run names the holdout; report.json
    # and standard error then carry what without_holdout() leaves (README.md, "Report").
    if held and trace:
        report["error"] += "\n" + trace
    unwritten = []

    def elsewhere():
        public = without_holdout(report, held, probes, work)
        if any(HELD_REPORT in line for line in unwritten):
            public["error"] = "\n".join(unwritten)
        return public

    targets = ([(HELD_REPORT, lambda: report)] if held else []) + [("report.json", elsewhere if held else lambda: report)]
    failed = True
    while failed and work is not None and os.path.isdir(work):
        failed = False
        for relative, form in targets:
            path = os.path.join(work, relative)
            if any(path in line for line in unwritten):
                continue
            try:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                write_report(path, json.dumps(form(), indent=1, sort_keys=True) + "\n")
            except OSError as error:
                failed = True
                unwritten.append("%s cannot be written (%s)" % (path, type(error).__name__))
                report["error"] = "\n".join(([report["error"]] if report["error"] is not None else []) + unwritten[-1:])
                report["exit"] = status = EXIT_FAILED
                report.pop("repeated_failure", None)
    said = elsewhere()["error"] if held else report["error"]
    if said is not None:
        sys.stderr.write("oracle/run.sh: %s\n%s" % (said, "" if held else trace))
    sys.stdout.write(json.dumps(report, indent=1, sort_keys=True) + "\n")
    return status


if __name__ == "__main__":
    if sys.argv[1:2] == ["--app-tree"]:
        # Use the same process entry point so older daemons recognize a surviving Mac run.
        import app_tree
        sys.exit(app_tree.main(sys.argv[2:]))
    if sys.argv[1:2] == ["--app-scenario"]:
        import app_scenario
        sys.exit(app_scenario.main(sys.argv[2:]))
    if sys.argv[1:2] == ["--app-launch"]:
        import app_launch
        sys.exit(app_launch.main(sys.argv[2:]))
    sys.exit(main(sys.argv[1:]))
