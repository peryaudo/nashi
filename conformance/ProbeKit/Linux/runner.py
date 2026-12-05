# SPDX-License-Identifier: Apache-2.0
"""The Linux probe runner (PROMPT.md §7.1): builds the registered probes into the host through the
build daemon, runs them, and writes for each the result document the comparator judges.

`tools/conform` calls `Runner(root).run(...)` before it judges this repository's tree. What the
runner does, the files it owns, its protocol with the host, and what each failure becomes are
stated in README.md beside this file; the result document itself is the contract of
tools/comparator/README.md ("Documents"), and the table of probes that of tools/gen-registry.
"""
import fcntl
import hashlib
import json
import math
import os
import re
import resource
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import threading
import time

PLAN_VERSION = 1
RESULT_SCHEMA = 1
TABLE_FORMAT = 2
CACHE_VERSION = 3
# The format before: this one without `sources`. And the one before that: without `found` too.
FORMER_CACHE_VERSION = 2
FIRST_CACHE_VERSION = 1
UNUSABLE, FAILED = 2, 3
# The status of a run whose build a signal or the memory limit of its scope ended, and ended
# again with fewer compile jobs: a verdict on no probe (README.md, "Builds that are ended").
LIMITED = 6
PUBLIC, HOLDOUT = "public", "holdout"
PROBE_ID = re.compile(r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*/[A-Za-z0-9_]+\Z")
FUNCTION = re.compile(r"probe_[A-Za-z0-9_]+\Z")
MODULE_NAME = re.compile(r"[A-Za-z][A-Za-z0-9_]*\Z")
CLASS_NAME = re.compile(r"[A-Za-z_][A-Za-z0-9_.]*\Z")
TIMEZONE = re.compile(r"[A-Za-z0-9_+/-]{1,255}\Z")
DIGEST = re.compile(r"[0-9a-f]{64}\Z")
TRAP_MARKER = "nashi: unimplemented API reached: "
TRAP_END = " (declared at "
SELF_MODULE = "ProbeKitSelfTest"
SELF_AREA = "Host"
SELF_PROBES = ("crash", "environment", "modules", "ok", "run_loop", "timeout", "trap")
# The framework modules the probe `modules` imports and names: the dependencies of ProbeStage.
SELF_MODULES = ("Combine",)
SELF_TRAP = "ProbeKitSelfTest.trap(_:with:)"
SELF_CRASH = "ProbeKitSelfTest: this probe ends the host"
SELF_PRINTED = "ProbeKitSelfTest: printed on standard output"
HOST_REFUSED, HOST_ENVIRONMENT, HOST_TIMEOUT = 64, 65, 70
MAX_FILE = 16 * 1024 * 1024
MAX_LOG = 1024 * 1024
MAX_DETAIL = 4000
MAX_TIMEOUT = 600.0
DEFAULT_TIMEOUT = 10.0
# Set by tools/conform for the judges' own tests, which never build or run the repository's probes.
SELFTEST = "NASHI_CONFORM_SELFTEST"
# Set by harness/merge-request to a value of its own for the judges of one attempt: a run that
# finds the results of a run of the same session on the same tree judges those (README.md, "Sessions").
SESSION = "NASHI_CONFORM_SESSION"
SESSION_NAME = re.compile(r"[0-9a-f]{16,64}\Z")
# 2: the key holds whether the host's hash seed was pinned; a record of format 1 was made by a
# host whose seed nothing pinned, and is never judged again (ADR-0056, RULEBOOK R57).
SESSION_FORMAT = 2
# Swift's hash seed is random in every process unless this is 1, and the toolchain's Foundation
# answers some lookups by it (ADR-0056): the host runs with it set, like TZ and LANG.
DETERMINISTIC_HASHING = "SWIFT_DETERMINISTIC_HASHING"
MAX_BUILD_LOG = 64 * 1024 * 1024
# What one run may spend on finding the probes that do not compile: builds asked for, and seconds
# from the first of them until another may be asked for (README.md, "What a run does": the
# seconds of the parts that were built at the first asking are not counted).
MAX_BUILDS = 200
MAX_BUILD_SECONDS = 3600.0
APART_FROM = 25
# How often a build that was ended is asked for again, each time with fewer CPUs for its jobs.
ENDED_RETRIES = 2
# Where harness/limited takes the number of CPUs a command started in the worktree may see.
CPUS_REQUEST = (".harness", "limited", "cpus")
LIMITS_TIMEOUT = 60
# The probes of the tree one build holds at most, an area apart (README.md, "Parts").
PART_PROBES = 2048
# The line harness/limited ends a build's log with (README.md, "Builds that are ended").
LIMIT_REACHED = re.compile(r"harness/limited: the memory limit of (?P<limit>\d{1,18}) bytes was reached and the kernel killed (?P<killed>\d{1,9}) "
                           r"of the command's processes \(memory\.peak (?P<peak>\d{1,18} bytes|cannot be read)\)\Z")
# The lines by which the compiler's driver and clang say that a command of theirs was killed
# from outside, by SIGKILL or SIGTERM. A compiler that ends itself by another signal has crashed
# on what it was given, which is an error placed in no probe.
KILLED = re.compile(r"(?:[A-Za-z0-9_+.-]+: )?error: (?:(?P<command>[A-Za-z0-9_+.-]+) command failed due to signal (?P<number>9|15)\b"
                    r"|unable to execute command: (?P<word>Killed|Terminated)\b)")
# What harness/limited starts every line of its own with, and the one such line beside
# LIMIT_REACHED with which it still runs the command.
LIMITER_SAYS = "harness/limited: "
LIMITER_FALLBACK = "harness/limited: cgroup scope unavailable; falling back to ulimit"
SAYS_ERROR = re.compile(r"\berror:")
LOG_END = 64 * 1024
# What shows that a build was ended, when no line of the log does.
SILENT = "it failed and its log names no error, as that of a build does which a signal or the memory limit of its scope ended"
# What the message of the status LIMITED says of the cause, by what showed the end of the build:
# only the line of harness/limited establishes that it was the memory limit of the scope.
ADVICE = {
    "memory": "the build needs more memory than the memory limit harness/limited gives it (NASHI_MEM_MAX), or fewer sources in one build",
    "killed": "nothing in the log says who sent the signal; the kernel sends it at the memory limit harness/limited gives the build "
              "(NASHI_MEM_MAX) when harness/limited cannot watch its scope, and when the machine itself is out of memory",
    "silent": "nothing in the log says what ended it; the memory limit harness/limited gives the build (NASHI_MEM_MAX) ends one this way "
              "when harness/limited cannot watch its scope, and so does a signal",
}
PACKAGE_FILE = "Package.swift"
PACKAGE_TIMEOUT = 300
COLOR = re.compile(r"\x1b\[[0-9;]*m")
DIAGNOSTIC = re.compile(r"(?P<file>[^:\s][^:]*):(?P<line>\d{1,9}):(?P<column>\d{1,9}): (?P<severity>error|warning): (?P<message>.*)\Z")
PLAN_PROBES = 500
STAGED = """// SPDX-License-Identifier: Apache-2.0
// Generated by conformance/ProbeKit/Linux/runner.py for the stage. Do not edit.
import ProbeKit

extension ProbeHostStage {
    public static var token: String? { "%s" }
    public static var table: [RegisteredProbe] { registeredProbes() }
}
"""
# What git keeps in the stage's directory; everything else there is one run's and goes with it.
STAGE_KEPT = (".gitignore", "Stage.swift")


class Stop(Exception):
    """Ends the run with an exit status of tools/conform and one message. The message never
    names a holdout probe or quotes anything of one."""

    def __init__(self, status, message):
        Exception.__init__(self, message)
        self.status = status
        self.message = message


class TreeRefused(Stop):
    """tools/gen-registry refused the probe tree; the comparator says what is wrong with it."""

    def __init__(self, message):
        Stop.__init__(self, UNUSABLE, message)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def kind_of(mode):
    for test, name in ((stat.S_ISLNK, "a symbolic link"), (stat.S_ISDIR, "a directory"), (stat.S_ISREG, "a regular file"),
                       (stat.S_ISFIFO, "a FIFO"), (stat.S_ISSOCK, "a socket")):
        if test(mode):
            return name
    return "a device"


def read_regular(path, what, limit=MAX_FILE):
    """The bytes of a regular file of at most `limit` bytes. A symbolic link, a directory, a
    FIFO, a socket, or a device is never opened, followed, or waited for."""
    try:
        mode = os.lstat(path).st_mode
    except OSError as error:
        raise ValueError("%s cannot be examined (%s)" % (what, type(error).__name__))
    if not stat.S_ISREG(mode):
        raise ValueError("%s is %s, not a regular file" % (what, kind_of(mode)))
    try:
        handle = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
        with os.fdopen(handle, "rb") as f:
            if not stat.S_ISREG(os.fstat(f.fileno()).st_mode):
                raise ValueError("%s is not a regular file" % what)
            data = f.read(limit + 1)
    except OSError as error:
        raise ValueError("%s cannot be read (%s)" % (what, type(error).__name__))
    if len(data) > limit:
        raise ValueError("%s is larger than %d bytes" % (what, limit))
    return data


def strict_json(data, what):
    """A JSON document in which no object states a key twice and no literal is outside JSON."""
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise ValueError("%s states a key twice" % what)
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


def same(a, b):
    """Equality that keeps JSON's types apart: true is not 1 and 2 is not 2.0."""
    if type(a) is not type(b):
        return False
    if isinstance(a, dict):
        return a.keys() == b.keys() and all(same(a[key], b[key]) for key in a)
    if isinstance(a, list):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    return a == b


def shorten(text):
    text = text.strip("\n")
    mark = "[...]\n"
    return text if len(text) <= MAX_DETAIL else mark + text[len(text) - MAX_DETAIL + len(mark):]


def one_line(text):
    return "".join(c if c.isprintable() else "\\u{%x}" % ord(c) for c in text)


def no_core():
    """Runs in the host before it starts. A core limit of one byte is the kernel's mark for a
    process whose crash goes to no core handler, so a probe that crashes ends the host at once."""
    if resource.getrlimit(resource.RLIMIT_CORE)[1] != 0:
        resource.setrlimit(resource.RLIMIT_CORE, (1, 1))


def matches(probe_id, prefix):
    return prefix is None or probe_id == prefix or probe_id.startswith(prefix + "/")


def module_of(probe_id):
    return probe_id.split("/")[0]


# In `found` of excluded.json: what follows the signature of a probe found in a build under a
# filter, and what stands between the findings of several builds.
UNDER = " under "
OR = " | "


def found_under(alone, scope):
    """What the list keeps for a probe found not to compile, on its source and the package, in
    a build of the probes under `scope` (None: of every probe)."""
    return alone if scope is None else alone + UNDER + scope


def found_holds(found, alone, whole, scope):
    """Whether one finding says of a build of the probes under `scope` that the probe does not
    compile; `alone` is the signature of the probe's source and the package, `whole` that of
    this build with the probe. It does when it was made on this very build, or on this source
    and package in a build of every probe or of the probes under a filter that takes in this
    one's. What a narrower build found says nothing of a wider one, which holds declarations
    the narrower lacked."""
    key, _, where = found.partition(UNDER)
    return found == whole or (key == alone and (not where or (scope is not None and matches(scope, where))))


def found_live(found, alone, whole, unchanged):
    """The findings of an entry that may still hold for the build each was made in: all of
    them while nothing in the tree has changed, otherwise the one of this build and those made
    on the probe's source and the package as they are."""
    return [one for one in found.split(OR) if unchanged or one == whole or one.partition(UNDER)[0] == alone]


def found_also(earlier, new, alone, whole, scope):
    """An entry's findings with one more, of this build. A finding that an earlier one covers
    is not added: the wider build's is the one every narrower build goes by."""
    held = earlier.split(OR) if earlier else []
    if new in held or (new != whole and any(one != whole and found_holds(one, alone, whole, scope) for one in held)):
        return earlier
    return OR.join(held + [new])


def swift_command(root):
    """The `swift` of PATH, or the pinned toolchain harness/env.sh would put there; None without either."""
    found = shutil.which("swift")
    if found:
        return found
    try:
        version = read_regular(os.path.join(root, "toolchain", "SWIFT_VERSION"), "toolchain/SWIFT_VERSION").decode("utf-8").strip()
    except (ValueError, UnicodeDecodeError):
        return None
    home = os.environ.get("NASHI_TOOLCHAIN_DIR") or os.path.join(os.path.expanduser("~"), ".local", "toolchains")
    pinned = os.path.join(home, "swift-%s-RELEASE-ubuntu24.04-%s" % (version, os.uname().machine), "usr", "bin", "swift")
    return pinned if version and os.access(pinned, os.X_OK) else None


def module_spellings(name):
    """The bytes a source has to hold to name the module of a target: the target's name, and
    the name as the compiler spells a module (every character an identifier cannot hold as `_`)."""
    return {name.encode("utf-8"), re.sub(r"[^A-Za-z0-9_]", "_", name).encode("utf-8")}


class Probe:
    def __init__(self, identifier, holdout, function, source):
        self.id = identifier
        self.holdout = holdout
        self.function = function
        self.source = source
        self.digest = sha256(source)
        self.first = False
        self.status = None
        self.detail = ""
        self.trap = None
        self.document = None

    def settle(self, status, detail="", trap=None, document=None):
        self.status, self.detail, self.trap, self.document = status, shorten(detail), trap, document

    def tree_parts(self):
        return ("conformance", "holdout" if self.holdout else "probes") + tuple(self.id.split("/")[:2]) + (self.id.split("/")[2] + ".swift",)

    def staged_parts(self):
        """Where the source is compiled. The compiler takes no two files of one name, so the
        file is named after the function; a holdout probe gets a name that says nothing. The
        compiler takes the sources in the order of their paths, and a probe that is `first`
        lies where it gets to it before the others of its set."""
        if self.holdout:
            return ("conformance", "holdout", "%s_%s.swift" % ("again" if self.first else "held", sha256(self.id.encode())[:24]))
        return ("again" if self.first else "probes", self.function + ".swift")

    def result_parts(self):
        name = tuple(self.id.split("/"))
        return (("_holdout",) if self.holdout else ()) + name[:2] + (name[2] + ".json",)

    def shown(self):
        """The probe in a message that anyone may read."""
        return "a holdout probe of %s" % "/".join(self.id.split("/")[:2]) if self.holdout else self.id

    def result_document(self):
        """The bytes of the probe's result document: the host's for a probe that ran to its
        end, otherwise the document of tools/comparator/README.md ("Documents") with a status."""
        if self.status == "ok":
            return self.document
        document = {"probe": self.id, "schema": RESULT_SCHEMA, "source_sha256": self.digest, "status": self.status, "detail": self.detail}
        if self.status == "trap":
            document["trap"] = self.trap
        return (json.dumps(document, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode("utf-8", "replace")


def check_document(data, probe):
    """Whether what the host wrote is the result document of this probe and this source."""
    if not data.endswith(b"\n"):
        raise ValueError("it does not end with a newline")
    document = strict_json(data, "it")
    if not isinstance(document, dict):
        raise ValueError("it is not an object")
    if document.get("probe") != probe.id:
        raise ValueError("it is not of this probe")
    if type(document.get("schema")) is not int or document["schema"] != RESULT_SCHEMA:
        raise ValueError("it is not of schema %d" % RESULT_SCHEMA)
    if document.get("source_sha256") != probe.digest:
        raise ValueError("it is of another source than the one staged")
    if document.get("status", "ok") != "ok":
        raise ValueError("it has a status, which only the runner writes")
    if not isinstance(document.get("records"), list) or not document["records"]:
        raise ValueError("it has no records")


def stage_token(rows, probes):
    """The token of a stage: of the bytes of its table and of the ids and source hashes of its probes."""
    return sha256(("stage %d\n%s\n" % (PLAN_VERSION, sha256(rows))).encode() + b"".join(("%s %s\n" % (p.id, p.digest)).encode() for p in probes))


def trap_name(text):
    """The API named by the last report of `nashiUnimplemented` in what the host printed, or None."""
    for line in reversed(text.splitlines()):
        start = line.find(TRAP_MARKER)
        end = line.rfind(TRAP_END)
        if start >= 0 and end > start + len(TRAP_MARKER) and line.endswith(")"):
            return line[start + len(TRAP_MARKER):end]
    return None


def since_start(log, identifier):
    """What the host printed from the start of a probe on."""
    marker = "ProbeHost: start %s" % identifier
    lines = log.splitlines()
    starts = [index for index, line in enumerate(lines) if line == marker]
    return "\n".join(lines[starts[-1] + 1:] if starts else lines)


class Session:
    """A finished run. The lock is held until `close`, so that the results are judged as this
    run left them."""

    def __init__(self, results, lock, left_out=frozenset()):
        self.results = results
        # The ids of the probes of the build that do not compile, of both sets when both were
        # built. They may name holdout probes: nothing prints them.
        self.left_out = frozenset(left_out)
        self._lock = lock

    def close(self):
        if self._lock is not None:
            os.close(self._lock)
            self._lock = None


class Runner:
    launch_allowance = 30.0
    self_timeout = 0.3
    # The time each of the other probes of the self-check may run, whatever --timeout says.
    self_check_timeout = DEFAULT_TIMEOUT
    max_builds = MAX_BUILDS
    max_build_seconds = MAX_BUILD_SECONDS
    part_probes = PART_PROBES
    # More probes than this that an earlier run left out on something that has changed are built
    # apart from the others first: about what one job of the compiler takes, and so what one
    # failed build of all names when they are staged first.
    apart_from = APART_FROM
    clock = staticmethod(time.monotonic)

    def __init__(self, root, gateway=None, registry=None, limiter=None, host=None, pinned_hashing=True):
        self.root = os.path.abspath(root)
        if type(pinned_hashing) is not bool:
            raise Stop(UNUSABLE, "whether the host's hash seed is pinned is true or false")
        # False only for `tools/conform --retract-chance-passes`, which needs runs of a random seed.
        self.pinned_hashing = pinned_hashing
        self.real_build = gateway is None
        self.gateway = gateway or [os.path.join(self.root, "harness", "build-request")]
        self.registry = registry or [sys.executable, "-B", os.path.join(self.root, "tools", "gen-registry")]
        self.limiter = [os.path.join(self.root, "harness", "limited")] if limiter is None else limiter
        self.host = host or os.path.join(self.root, ".build", "debug", "ProbeHost")
        linux = ("conformance", "ProbeKit", "Linux")
        self.self_probes = os.path.join(self.root, *linux, "SelfProbes")
        self.stage_parts = linux + ("Stage",)
        self.stage = os.path.join(self.root, *self.stage_parts)
        self.work_parts = (".build", "conform")
        # Everything that may name a holdout probe lies below a path the hooks close (R56).
        self.sealed_parts = self.work_parts + ("conformance", "holdout")
        self.sealed = os.path.join(self.root, *self.sealed_parts)
        self.results = os.path.join(self.sealed, "results")
        self.public_results = os.path.join(self.root, *self.work_parts, "results")
        self.launches = 0
        self.builds = 0
        # The clock when the first build of the part being built was asked for, the builds asked
        # for of that part, and, from the first failed build of the run on, what the seconds
        # of the budget are counted from: the first build of the part that build was of.
        self.part_started = None
        self.part_builds = 0
        self.build_started = None
        self.left_out = (0, 0)
        # Of the parts a run builds one after another: the probes they hold together, and the
        # probes the parts already built left out.
        self.parts_probes = None
        self.parts_left_out = 0
        # The CPUs asked of harness/limited for the builds of this run; None: as many as it gives.
        self.cpus = None
        self.environment = None
        self.targets = ()

    # ---- files the runner owns ----

    def own(self, parts):
        """Makes the directory at `parts` below the root, which must consist of real directories."""
        path = self.root
        for part in parts:
            path = os.path.join(path, part)
            try:
                mode = os.lstat(path).st_mode
            except FileNotFoundError:
                try:
                    os.mkdir(path)
                except FileExistsError:
                    pass
                continue
            if not stat.S_ISDIR(mode):
                raise Stop(FAILED, "%s is %s, where the runner keeps a directory" % (os.path.relpath(path, self.root), kind_of(mode)))
        return path

    def empty(self, parts):
        path = self.own(parts)
        shutil.rmtree(path)
        os.mkdir(path)
        return path

    @staticmethod
    def replace(path, data):
        """Writes a file in one step, in place of whatever is not a directory there."""
        temporary = os.path.join(os.path.dirname(path), ".tmp-%d-%s" % (os.getpid(), os.path.basename(path)))
        with open(temporary, "wb") as f:
            f.write(data)
        os.replace(temporary, path)

    def result_path(self, base, probe, create):
        """The path of a probe's result below `base`, or None when it is not there and is not
        to be made. Nothing is written or removed through an entry that is not what it should
        be, or beside another spelling of a name on the path."""
        parts = probe.result_parts()
        secret = probe.holdout
        path = base
        for index, part in enumerate(parts):
            last = index == len(parts) - 1
            twins = sorted(name for name in os.listdir(path) if name != part and name.casefold() == part.casefold())
            where = "the path of the result of %s" % probe.shown() if secret else os.path.relpath(os.path.join(path, part), self.root)
            if twins:
                raise Stop(FAILED, "%s: another entry of its directory differs from it only in letter case%s; remove it"
                           % (where, "" if secret else " (%s)" % ", ".join(twins)))
            path = os.path.join(path, part)
            try:
                mode = os.lstat(path).st_mode
            except FileNotFoundError:
                if not create:
                    return None
                if not last:
                    os.mkdir(path)
                continue
            if stat.S_ISDIR(mode) == last:
                raise Stop(FAILED, "%s is %s, where the runner keeps a %s; remove it" % (where, kind_of(mode), "file" if last else "directory"))
        return path

    def bases(self, probe):
        return (self.results,) if probe.holdout else (self.results, self.public_results)

    # ---- inputs ----

    def pin(self):
        """The time zone of oracle/ORACLE_ENV.json, which both hosts run in. The pinned locale
        is not used: the host cannot set its default locale (README.md, "Environment")."""
        try:
            pin = strict_json(read_regular(os.path.join(self.root, "oracle", "ORACLE_ENV.json"), "oracle/ORACLE_ENV.json"), "oracle/ORACLE_ENV.json")
        except ValueError as error:
            raise Stop(UNUSABLE, str(error))
        if not isinstance(pin, dict) or not isinstance(pin.get("timezone"), str) or not TIMEZONE.match(pin["timezone"]):
            raise Stop(UNUSABLE, "oracle/ORACLE_ENV.json does not name a time zone")
        return pin["timezone"]

    def public_classes(self):
        """The class names of api-docs/<Module>.json, for snapshots. Without any, the set is
        empty, and ProbeKit stops every probe that takes a snapshot."""
        directory = os.path.join(self.root, "api-docs")
        names = set()
        try:
            files = sorted(name for name in os.listdir(directory) if name.endswith(".json") and not name.startswith("."))
        except FileNotFoundError:
            return []
        except OSError as error:
            raise Stop(UNUSABLE, "api-docs cannot be listed (%s)" % type(error).__name__)
        for name in files:
            what = "api-docs/" + one_line(name)
            try:
                document = strict_json(read_regular(os.path.join(directory, name), what), what)
                for symbol in document["symbols"]:
                    if symbol["kind"] == "class":
                        if not isinstance(symbol["name"], str) or not CLASS_NAME.match(symbol["name"]) or not symbol["name"].split(".")[-1]:
                            raise ValueError("%s names a class that is not a name" % what)
                        names.add(symbol["name"].split(".")[-1])
            except (KeyError, TypeError):
                raise Stop(UNUSABLE, "%s is not a list of symbols with name and kind" % what)
            except ValueError as error:
                raise Stop(UNUSABLE, str(error))
        return sorted(names)

    def tool(self, argv, timeout, cwd=None):
        """Runs a tool without input. Returns (status, standard output, standard error)."""
        try:
            done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, cwd=cwd)
        except subprocess.TimeoutExpired:
            raise Stop(FAILED, "%s gave no answer within %d seconds" % (one_line(" ".join(argv[:3])), timeout))
        except OSError as error:
            raise Stop(FAILED, "%s cannot be run (%s)" % (argv[0], type(error).__name__))
        return done.returncode, done.stdout, done.stderr.decode("utf-8", "replace")

    def discover(self):
        """Every probe of the tree, by the table of tools/gen-registry, with its source."""
        listing = os.path.join(self.sealed, "table.json")
        if os.path.lexists(listing):
            if os.path.isdir(listing) and not os.path.islink(listing):
                raise Stop(FAILED, "%s is a directory, where the runner keeps a file; remove it" % os.path.relpath(listing, self.root))
            os.unlink(listing)
        # The table names the holdout probes, so it is asked for as a file in the sealed directory.
        status, _, err = self.tool(self.registry + ["--root", self.root, "--format", "json", "--output", listing], 300)
        if status == 1:
            self.replace(os.path.join(self.sealed, "gen-registry.txt"), err.encode("utf-8", "replace"))
            raise TreeRefused("tools/gen-registry refuses the probe tree; `tools/gen-registry --check` says why")
        if status != 0:
            raise Stop(FAILED, "tools/gen-registry failed with status %d" % status)
        probes = []
        try:
            table = strict_json(read_regular(listing, "the table of tools/gen-registry"), "the table of tools/gen-registry")
            if type(table.get("schema")) is not int or table["schema"] != TABLE_FORMAT:
                raise ValueError("the table of tools/gen-registry is not of format %d" % TABLE_FORMAT)
            seen = set()
            for row in table["probes"]:
                identifier, holdout, function = row["id"], row["holdout"], row["function"]
                if not (isinstance(identifier, str) and PROBE_ID.match(identifier) and type(holdout) is bool and isinstance(function, str)
                        and FUNCTION.match(function)) or identifier in seen or function.casefold() in seen:
                    raise ValueError("the table of tools/gen-registry has a row that cannot be used")
                seen.update((identifier, function.casefold()))
                probe = Probe(identifier, holdout, function, b"")
                if row["path"] != "/".join(probe.tree_parts()):
                    raise ValueError("the table of tools/gen-registry places a probe where its id does not")
                probes.append(probe)
        except (ValueError, KeyError, TypeError, AttributeError) as error:
            raise Stop(FAILED, str(error))
        for probe in probes:
            if probe.id.split("/")[0] == SELF_MODULE:
                raise Stop(UNUSABLE, "the module name %s belongs to the runner's own probes; no probe of the tree may use it" % SELF_MODULE)
            try:
                probe.source = read_regular(os.path.join(self.root, *probe.tree_parts()), "the source of %s" % probe.shown())
            except ValueError as error:
                raise Stop(FAILED, str(error))
            probe.digest = sha256(probe.source)
        return sorted(probes, key=lambda probe: probe.id)

    def own_probes(self, without=()):
        """The runner's own probes by name; `without` names those a build has no part of ProbeKit for (target.py)."""
        probes = {}
        for name in SELF_PROBES:
            if name in without:
                continue
            identifier = "%s/%s/%s" % (SELF_MODULE, SELF_AREA, name)
            path = os.path.join(self.self_probes, SELF_MODULE, SELF_AREA, name + ".swift")
            try:
                source = read_regular(path, os.path.relpath(path, self.root))
            except ValueError as error:
                raise Stop(FAILED, str(error))
            probes[name] = Probe(identifier, False, "probe_" + identifier.replace("/", "_"), source)
        return probes

    # ---- the stage and the build ----

    def files_signature(self, tops, apart=()):
        """A signature of the files below `tops` (paths), by the path, size, and modification
        time the build system goes by. The stage, a name that begins with a dot, and the
        directories `apart` are not entered."""
        digest = hashlib.sha256()
        for top in tops:
            pending = [top]
            while pending:
                path = pending.pop()
                try:
                    info = os.lstat(path)
                except OSError:
                    continue
                if stat.S_ISDIR(info.st_mode):
                    if path != self.stage and path not in apart:
                        try:
                            pending.extend(os.path.join(path, name) for name in sorted(os.listdir(path), reverse=True) if not name.startswith("."))
                        except OSError:
                            pass
                else:
                    digest.update(("%s\0%d\0%d\0%d\n" % (os.path.relpath(path, self.root), info.st_mode, info.st_size, info.st_mtime_ns)).encode("utf-8", "surrogateescape"))
        return digest.hexdigest()

    def stage_targets(self):
        """The targets of Package.swift a probe may be compiled against: those the target at the
        stage depends on, directly or not, each with its directory and with the targets it
        depends on in turn, directly or not. SwiftPM reads the manifest (`swift package
        dump-package`); its text is never scanned (RULEBOOK R50). None when that cannot be
        told (no manifest, no answer of SwiftPM, no target at the stage): every probe is then
        taken to be compiled against all of the package, which costs builds and decides nothing."""
        if self.targets == ():
            # Asked once in a run, and said once when it cannot be told.
            self.targets = self.read_targets()
        return self.targets

    def read_targets(self):
        def untold(why):
            sys.stderr.write("conform: %s, so every probe is taken to depend on every source of the package\n" % why)
            return None

        try:
            mode = os.lstat(os.path.join(self.root, PACKAGE_FILE)).st_mode
        except FileNotFoundError:
            return None
        except OSError as error:
            return untold("%s cannot be examined (%s)" % (PACKAGE_FILE, type(error).__name__))
        if not stat.S_ISREG(mode):
            # SwiftPM is not asked to open what may never answer.
            return untold("%s is %s, not a regular file" % (PACKAGE_FILE, kind_of(mode)))
        swift = swift_command(self.root)
        if swift is None:
            return untold("swift is neither on PATH nor at the pinned toolchain to read the targets of %s" % PACKAGE_FILE)
        # SwiftPM keeps its working files in a scratch directory; the tree is left as it is.
        with tempfile.TemporaryDirectory(prefix="conform-package-") as scratch:
            try:
                done = subprocess.run([swift, "package", "--package-path", self.root, "--scratch-path", scratch, "dump-package"],
                                      stdin=subprocess.DEVNULL, capture_output=True, timeout=PACKAGE_TIMEOUT)
            except subprocess.TimeoutExpired:
                return untold("swift package dump-package did not answer within %d seconds" % PACKAGE_TIMEOUT)
            except OSError as error:
                return untold("swift package dump-package could not be run (%s)" % type(error).__name__)
        if done.returncode != 0:
            return untold("swift package dump-package failed on %s with status %d" % (PACKAGE_FILE, done.returncode))
        directory, uses = {}, {}
        try:
            for target in json.loads(done.stdout.decode("utf-8"))["targets"]:
                name, kind, path = target["name"], target["type"], target.get("path")
                if type(name) is not str or not name or name in directory or type(kind) is not str or not (path is None or type(path) is str):
                    raise ValueError
                # Without a path SwiftPM takes the directory of the target's name below Sources or Tests.
                directory[name] = os.path.normpath(os.path.join(self.root, path if path is not None else os.path.join("Tests" if kind == "test" else "Sources", name)))
                uses[name] = set()
                for dependency in target["dependencies"]:
                    (form, value), = dependency.items()
                    if form in ("byName", "target"):
                        if type(value[0]) is not str:
                            raise ValueError
                        uses[name].add(value[0])
                    elif form != "product":
                        raise ValueError
        except (ValueError, KeyError, TypeError, IndexError, AttributeError):
            return untold("swift package dump-package printed no list of targets with name, type, and dependencies for %s" % PACKAGE_FILE)

        def below(name):
            reached, waiting = set(), [name]
            while waiting:
                for used in uses.get(waiting.pop(), ()):
                    # A dependency that names no target of the package is a product of another one.
                    if used in uses and used not in reached:
                        reached.add(used)
                        waiting.append(used)
            return reached

        staged = [name for name in directory if directory[name] == self.stage]
        if len(staged) != 1:
            return untold("%s has no one target at %s" % (PACKAGE_FILE, "/".join(self.stage_parts)))
        return {name: (directory[name], below(name)) for name in below(staged[0])}

    def package_signatures(self, own):
        """What the probes are compiled against, by the size and modification time the build
        system goes by, with the runner's own probes: the signature of all of it, and a
        function that gives for a probe the signature of what its source can reach of it.

        A source reaches a target the stage depends on only by naming its module, or through a
        target that does. So a probe whose bytes hold the name of no such module is compiled
        against none of them, whatever else its text says, and a change below `Sources/` of
        another module is no change of what the probe was found on. Everything that is not the
        directory of such a target (the manifest, ThirdParty, the toolchain, the host) is of
        every probe, and so is every target the generated files of the stage name."""
        tops = [os.path.join(self.root, *top.split("/")) for top in (
            PACKAGE_FILE, "Sources", "ThirdParty", "toolchain", "conformance/ProbeKit/Sources", "conformance/ProbeKit/Linux/Host",
            "conformance/ProbeKit/Linux/Stage/Stage.swift")]
        targets = self.stage_targets()
        if targets is None:
            whole = self.with_sources(self.files_signature(tops), own)
            return whole, lambda probe: whole
        apart = {directory for directory, _ in targets.values()}
        rest = self.files_signature(tops, apart)
        # A target is signed with everything below its directory, another target's files too.
        own_files = {name: self.files_signature([directory]) for name, (directory, _) in targets.items()}
        spelled = {name: module_spellings(name) for name in targets}
        signatures = {}

        def of(names):
            names = frozenset(names)
            if names not in signatures:
                signatures[names] = self.with_sources(sha256("\n".join([rest] + ["%s %s" % (name, own_files[name]) for name in sorted(names)]).encode()), own)
            return signatures[names]

        def named(data):
            reached = set()
            for name in targets:
                if any(spelling in data for spelling in spelled[name]):
                    reached |= {name} | targets[name][1]
            return reached

        always = named(STAGED.encode())
        return of(targets), lambda probe: of(always | named(probe.source))

    def package_signature(self, own):
        """What every probe is compiled against: the package's own sources, by the size and
        modification time the build system goes by, and the runner's own probes."""
        return self.package_signatures(own)[0]

    @staticmethod
    def with_sources(signature, probes):
        """A signature of `signature` and the sources of `probes`."""
        return sha256(signature.encode() + b"".join(("\n%s %s" % (probe.id, probe.digest)).encode() for probe in probes))

    def earlier_run(self, tree, sources, keys, probes, others, scope=None):
        """What earlier runs kept in `excluded.json`, for a build of `probes`, the probes under
        `scope`, in a tree whose other probes are `others`; `tree` is the signature of
        everything in it, and `keys` gives the signatures a probe may have been found on. Returns
        - the probes of this build that are known not to compile, each with its diagnostics
          and the signature it was found on, which is still its own;
        - whether nothing at all has changed since the list was written;
        - the ids of the probes of this build that did not compile on something that has
          changed since, which a build of this run has to name before they are left out;
        - the same two among `others`, which the list goes on to hold for the run that
          builds them; the first of these also holds what another build found of a probe of
          this one, which this build neither goes by nor settles;
        - the ids the list marks as carried through a change of the tree by runs that did not
          build them: no build has said of them that they still do not compile beside the
          probes as they are now;
        - whether no probe of the tree has changed since the list was written (`sources` is the
          signature of them all), whatever has changed of the package."""
        nothing = {}, False, set(), {}, set(), set(), False
        path = os.path.join(self.sealed, "excluded.json")
        if not os.path.lexists(path):
            return nothing
        try:
            cache = strict_json(read_regular(path, "the list of probes that do not build"), "the list of probes that do not build")
            former = isinstance(cache, dict) and cache.get("cache") == FIRST_CACHE_VERSION and "found" not in cache
            if not isinstance(cache, dict) or (cache.get("cache") not in (CACHE_VERSION, FORMER_CACHE_VERSION) and not former) \
                    or not isinstance(cache.get("signature"), str) or (cache.get("cache") == CACHE_VERSION) != ("sources" in cache) \
                    or not isinstance(cache.get("probes"), dict) or not all(isinstance(detail, str) for detail in cache["probes"].values()) \
                    or not (former or isinstance(cache.get("found"), dict) and all(isinstance(key, str) for key in cache["found"].values())
                            and cache["found"].keys() == cache["probes"].keys()) \
                    or not all(isinstance(cache.get(name, []), list) and all(isinstance(identifier, str) for identifier in cache.get(name, []))
                               for name in ("earlier", "carried")) or not isinstance(cache.get("sources", ""), str):
                raise ValueError("the list of probes that do not build is not in the runner's format")
        except ValueError as error:
            sys.stderr.write("conform: %s; it is ignored and written again\n" % error)
            return nothing
        unchanged = cache["signature"] == tree
        built = {probe.id: probe for probe in probes}
        rest = {probe.id: probe for probe in others}
        # A list of the former format says of no probe what it was found on: every one is tried again.
        unsettled = set(cache.get("earlier", [])) | (set(cache["probes"]) if former else set())
        kept, pending, carried, elsewhere = {}, unsettled & set(built), {}, unsettled & set(rest)
        for identifier, detail in cache["probes"].items():
            if identifier in unsettled:
                continue
            found = cache["found"][identifier]
            if identifier in built:
                alone, whole = keys(built[identifier])
                live = found_live(found, alone, whole, unchanged)
                if any(found_holds(one, alone, whole, scope) for one in live):
                    kept[identifier] = (detail, OR.join(live))
                elif live:
                    # Found in another build (of other probes, or under a narrower filter), on
                    # what is as it was: it says nothing of this build and still holds for
                    # that one. The probe is built here, and the list keeps the entry, with
                    # the finding of this build beside it when this build finds the probe too.
                    carried[identifier] = (detail, OR.join(live))
                else:
                    pending.add(identifier)
            elif identifier in rest:
                # Of a probe this run does not build, only what its own source and the package say can be told.
                live = found_live(found, keys(rest[identifier])[0], None, unchanged)
                if live:
                    carried[identifier] = (detail, OR.join(live))
                else:
                    elsewhere.add(identifier)
        return kept, unchanged, pending, carried, elsewhere, set(cache.get("carried", [])) & set(cache["probes"]), cache.get("sources") == sources

    def remember(self, tree, excluded, earlier=(), carried=(), sources=""):
        """Keeps the probes found not to compile, each with the signature it was found on, the
        signature of the tree the list was written for and that of its probes alone, the ids
        of the probes an earlier run found on something that has changed and that no build has
        settled since, and the ids of the entries kept through a change of the tree by a run
        that did not build them."""
        cache = {"cache": CACHE_VERSION, "signature": tree, "sources": sources,
                 "probes": {identifier: detail for identifier, (detail, _) in excluded.items()},
                 "found": {identifier: found for identifier, (_, found) in excluded.items()}, "earlier": sorted(earlier),
                 "carried": sorted(set(carried) & set(excluded))}
        self.replace(os.path.join(self.sealed, "excluded.json"), (json.dumps(cache, indent=1, sort_keys=True) + "\n").encode("utf-8", "replace"))

    def write_stage(self, probes):
        """Copies the probes into the stage, has tools/gen-registry write their table, and
        returns the stage's token. A file that has not changed is left as it is, so that the
        build compiles only what is new."""
        tree = self.empty(self.sealed_parts + ("tree",))
        for directory in ("probes", "holdout"):
            os.makedirs(os.path.join(tree, "conformance", directory))
        wanted = {}
        for probe in probes:
            path = os.path.join(tree, *probe.tree_parts())
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as f:
                f.write(probe.source)
            wanted[probe.staged_parts()] = probe.source
        sealed = self.own(self.stage_parts + ("conformance", "holdout"))
        table = os.path.join(sealed, "RegisteredProbes.swift")
        if os.path.islink(table) or os.path.isdir(table):
            raise Stop(FAILED, "%s is not a regular file; remove it" % os.path.relpath(table, self.root))
        status, _, err = self.tool(self.registry + ["--root", tree, "--output", table], 300)
        if status != 0:
            self.replace(os.path.join(self.sealed, "gen-registry.txt"), err.encode("utf-8", "replace"))
            raise Stop(FAILED, "tools/gen-registry wrote no table for the stage (status %d); what it said is in %s"
                       % (status, os.path.join(*self.sealed_parts, "gen-registry.txt")))
        try:
            rows = read_regular(table, "the table of the stage")
        except ValueError as error:
            raise Stop(FAILED, str(error))
        token = stage_token(rows, probes)
        wanted[("conformance", "holdout", "RegisteredProbes.swift")] = rows
        wanted[("conformance", "holdout", "Staged.swift")] = (STAGED % token).encode()
        homes = {parts[:length] for parts in wanted for length in range(1, len(parts))}
        for base, directories, files in os.walk(self.stage, topdown=False):
            for name in files + directories:
                path = os.path.join(base, name)
                parts = tuple(os.path.relpath(path, self.stage).split(os.sep))
                if len(parts) == 1 and name in STAGE_KEPT:
                    continue
                if os.path.islink(path) or not os.path.isdir(path):
                    if parts not in wanted:
                        os.unlink(path)
                elif parts in wanted:
                    shutil.rmtree(path)
                elif parts not in homes:
                    os.rmdir(path)
        for parts in sorted(homes):
            self.own(self.stage_parts + parts)
        for parts, data in wanted.items():
            path = os.path.join(self.stage, *parts)
            try:
                if os.path.islink(path) or read_regular(path, "a staged file") != data:
                    self.replace(path, data)
            except ValueError:
                self.replace(path, data)
        return token, table, rows.decode("utf-8", "replace").splitlines()

    def unstage(self):
        """Takes the stage away. Every build of the package compiles what lies there, so nothing
        of a run stays for a build that is not the run's own."""
        try:
            if not stat.S_ISDIR(os.lstat(self.stage).st_mode):
                return
        except FileNotFoundError:
            return
        for name in os.listdir(self.stage):
            path = os.path.join(self.stage, name)
            if name in STAGE_KEPT:
                continue
            if os.path.islink(path) or not os.path.isdir(path):
                os.unlink(path)
            else:
                shutil.rmtree(path)

    def begin_part(self):
        """Called before the builds of each part of a run (a run of one build has one part)."""
        self.part_builds = 0

    def seconds(self, now):
        """The seconds of the budget that have passed: from the first build of the part in
        which a build of this run first failed; while none has failed, from the first build
        of the part being built."""
        return now - (self.part_started if self.build_started is None else self.build_started)

    def spent(self, now):
        """Whether the builds or the seconds of the budget are used up."""
        return self.builds >= self.max_builds or self.seconds(now) > self.max_build_seconds

    def request_build(self):
        """Asks the build daemon for a build. Returns None when it succeeded, otherwise the
        diagnostics of the failed build. A run asks for no more builds than its budget allows:
        a failed build names few of the probes that do not compile, so a cause shared by many
        probes would otherwise be found one build at a time, with the lock held. The seconds
        run on whether the builds since failed or succeeded: the builds of a search by halving
        that succeed end no run. The first build of a part is not stopped for the seconds: no
        build of the part has failed, and when it succeeds nothing is asked for after it.

        A build that a signal or the memory limit of its scope ended is no failed build: what
        it says is of no probe. It is asked for again with fewer CPUs for its compile jobs, at
        most ENDED_RETRIES times, and a build that is ended every time ends the run with the
        status LIMITED (README.md, "Builds that are ended")."""
        now = self.clock()
        first = self.part_builds == 0
        if first and self.build_started is None:
            self.part_started = now
        if self.builds >= self.max_builds or (not first and self.seconds(now) > self.max_build_seconds):
            raise Stop(FAILED, "%s after %d builds in %d seconds, with %d of the %d probes left out so far because they do not "
                               "compile; one run asks for at most %d builds and for none after %d seconds. The probes found are kept, so the "
                               "next run goes on from them; when that many probes do not compile, look for a cause they share"
                       % ("a part of the run is yet to be built" if first and self.builds else "the build still fails",
                          self.builds, self.seconds(now), self.left_out[0], self.left_out[1], self.max_builds, self.max_build_seconds))
        self.part_builds += 1
        answer, ended = self.one_build()
        again = 0
        while ended is not None:
            shown, kind = ended
            fewer = None if again == ENDED_RETRIES or self.spent(self.clock()) else self.fewer_cpus()
            if fewer is None:
                raise Stop(LIMITED, "the build was ended, not failed by the compiler: %s. It was asked for %s, and each one ended that way; the last "
                                    "had %s for its compile jobs, and its log is %s. This is a verdict on no probe: %s"
                           % (shown, "once" if again == 0 else "%d times" % (again + 1),
                              "every CPU harness/limited gives" if self.cpus is None else "%d CPU%s" % (self.cpus, "" if self.cpus == 1 else "s"),
                              one_line(str(answer.get("log"))), ADVICE[kind]))
            again += 1
            self.cpus = fewer
            # Counts only: a line of standard error names no probe (R56).
            sys.stderr.write("conform: build %d was ended, not failed by the compiler (%s); it is asked for again with %d CPU%s for its compile jobs\n"
                             % (self.builds, shown, fewer, "" if fewer == 1 else "s"))
            sys.stderr.flush()
            answer, ended = self.one_build()
        if answer is not None and self.build_started is None:
            self.build_started = self.part_started
        return answer

    def one_build(self):
        """One build by the build daemon. Returns its answer (None for a build that
        succeeded) and, for a build that was ended, what shows that and of which kind of
        ADVICE it is (otherwise None)."""
        self.builds += 1
        # The request to harness/limited is there for the build alone: the host and whatever
        # else is started in the worktree keep their CPUs.
        if self.cpus is not None:
            self.ask_cpus(self.cpus)
        try:
            status, out, err = self.tool(self.gateway + ["--json"], 4000, cwd=self.root)
        finally:
            if self.cpus is not None:
                self.withdraw_cpus()
        if status == 4:
            raise Stop(FAILED, "the build daemon did not answer")
        try:
            answer = strict_json(out, "the answer of harness/build-request")
            if not isinstance(answer, dict) or type(answer.get("build_ok")) is not bool or not isinstance(answer.get("diagnostics"), list):
                raise ValueError("the answer of harness/build-request is not the object it documents")
            for item in answer["diagnostics"]:
                if not (isinstance(item, dict) and isinstance(item.get("file"), str) and type(item.get("line")) is int and type(item.get("column")) is int
                        and isinstance(item.get("severity"), str) and isinstance(item.get("message"), str)):
                    raise ValueError("the answer of harness/build-request holds a diagnostic that is not one")
        except ValueError as error:
            raise Stop(FAILED, "%s (status %d): %s" % (error, status, one_line(err[-300:])))
        if status not in (0, 3) or (status == 0) != answer["build_ok"]:
            raise Stop(FAILED, "harness/build-request ended with status %d, which does not fit its answer" % status)
        if answer["build_ok"]:
            return None, None
        # What harness/limited says of the scope, and what the compiler says of a command
        # that was killed, stand whatever else the build printed: a build that lost a process
        # may name errors that are none of any source.
        log = answer.get("log")
        reached = self.limit_ended(log)
        if reached is not None:
            return answer, (reached, "memory")
        killed = self.signal_ended(log)
        if killed is not None:
            return answer, (killed, "killed")
        if not any(item["severity"] == "error" for item in answer["diagnostics"]):
            text = self.log_text(log)
            answer["diagnostics"] = self.log_diagnostics(text)
            if text is not None and not SAYS_ERROR.search(COLOR.sub("", text)):
                refused = [line for line in text.splitlines() if line.startswith(LIMITER_SAYS) and line != LIMITER_FALLBACK and not LIMIT_REACHED.match(line)]
                if refused:
                    # The command was not run: nothing was built, and nothing ended a build.
                    raise Stop(FAILED, "harness/limited did not run the build: %s; the log is %s" % (one_line(refused[-1][:300]), one_line(log)))
                return answer, (SILENT, "silent")
        return answer, None

    def log_end(self, log):
        """The last LOG_END bytes of a build's log, or None when there is no log to read
        them from: a log that cannot be read is the failure of whoever goes on to need it."""
        if not isinstance(log, str) or not os.path.isabs(log):
            return None
        try:
            if not stat.S_ISREG(os.lstat(log).st_mode):
                return None
            handle = os.open(log, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
            with os.fdopen(handle, "rb") as f:
                size = os.fstat(f.fileno()).st_size
                f.seek(max(0, size - LOG_END))
                return f.read(LOG_END).decode("utf-8", "replace")
        except OSError:
            return None

    def signal_ended(self, log):
        """What the compiler wrote at the end of a build's log about a command of the build
        that SIGKILL or SIGTERM ended (KILLED), or None when it wrote no such line."""
        for line in (self.log_end(log) or "").splitlines():
            killed = KILLED.match(COLOR.sub("", line))
            if killed:
                number = int(killed.group("number")) if killed.group("number") else {"Killed": 9, "Terminated": 15}[killed.group("word")]
                return "signal %d ended %s of it, and no line of harness/limited says that the memory limit of its scope was reached" % (
                    number, "the %s command" % killed.group("command") if killed.group("command") else "a command")
        return None

    def limit_ended(self, log):
        """What harness/limited wrote at the end of a build's log about the end of the build:
        that the kernel killed a process of it at the memory limit. None when it wrote no
        such line, or when there is no log to read it from: a log that cannot be read is the
        failure of whoever goes on to need it."""
        for line in (self.log_end(log) or "").splitlines():
            reached = LIMIT_REACHED.match(line)
            if reached and int(reached.group("killed")) > 0:
                peak = reached.group("peak")
                return "the kernel killed %s of its processes at the memory limit of its scope, %s bytes (harness/limited; the scope's memory.peak %s)" % (
                    reached.group("killed"), reached.group("limit"), "was " + peak if peak[0].isdigit() else peak)
        return None

    def limits(self):
        """What harness/limited gives a command started in the worktree now: `cpus` and
        `memory_max`, in bytes (its `--limits`)."""
        status, out, _ = self.tool(self.limiter + ["--limits"], LIMITS_TIMEOUT, cwd=self.root)
        try:
            if status != 0:
                raise ValueError
            answer = strict_json(out, "it")
            if not isinstance(answer, dict) or not all(type(answer.get(name)) is int and answer[name] >= 1 for name in ("cpus", "memory_max")):
                raise ValueError
        except ValueError:
            raise Stop(FAILED, "the limiter (harness/limited --limits) did not say how many CPUs and how much memory a build gets (status %d)" % status)
        return answer

    def fewer_cpus(self):
        """Half the CPUs the last build had, or None when it had one. Without a limiter the
        builds have the CPUs of this process."""
        had = self.cpus if self.cpus is not None else self.limits()["cpus"] if self.limiter else len(os.sched_getaffinity(0))
        return max(1, had // 2) if had > 1 else None

    def ask_cpus(self, count):
        """Asks harness/limited for at most `count` CPUs for every command started in the
        worktree while the file is there: the build daemon passes nothing of a request on, so
        the file harness/limited reads there is the way. It is there while a build is waited
        for and at no other time."""
        directory = self.own(CPUS_REQUEST[:-1])
        self.replace(os.path.join(directory, CPUS_REQUEST[-1]), b"%d\n" % count)

    def forget_cpus(self):
        """Takes away what a run asked of harness/limited, this one or one that was killed,
        and with it the number this run goes by."""
        self.cpus = None
        self.withdraw_cpus()

    def withdraw_cpus(self):
        """Takes the request to harness/limited away. A directory there is in the way of
        every build of the worktree, which harness/limited refuses to start beside it, and
        ends the run."""
        path = os.path.join(self.root, *CPUS_REQUEST)
        try:
            mode = os.lstat(path).st_mode
        except (FileNotFoundError, NotADirectoryError):
            return
        except OSError as error:
            raise Stop(FAILED, "%s cannot be examined (%s)" % ("/".join(CPUS_REQUEST), type(error).__name__))
        if stat.S_ISDIR(mode):
            raise Stop(FAILED, "%s is a directory, where the runner keeps a file; remove it" % "/".join(CPUS_REQUEST))
        os.unlink(path)

    def log_text(self, log):
        """The log of a failed build, or None when the build daemon names none."""
        if not isinstance(log, str) or not os.path.isabs(log):
            return None
        try:
            return read_regular(log, "the build log", MAX_BUILD_LOG).decode("utf-8", "replace")
        except ValueError as error:
            raise Stop(FAILED, "the build failed, and %s" % error)

    def log_diagnostics(self, text):
        """The diagnostics in the log of a failed build for which the build daemon listed no
        error; `text` is the log (None: there is none). The compiler colors its diagnostics
        where the terminal type allows, and the daemon's list then misses them; the log is
        read without the colors."""
        if text is None:
            return []
        found = []
        for line in text.splitlines():
            match = DIAGNOSTIC.match(COLOR.sub("", line))
            if match:
                item = dict(match.groupdict(), line=int(match.group("line")), column=int(match.group("column")))
                item["file"] = os.path.relpath(item["file"], self.root) if os.path.isabs(item["file"]) else item["file"]
                if item not in found:
                    found.append(item)
        return found

    def blame(self, answer, staged, table, rows):
        """The error diagnostics of a failed build by the probe they are about (the probe whose
        staged source or whose row of the table they are in), and the errors about no probe."""
        by_path = {os.path.join(self.stage, *probe.staged_parts()): probe for probe in staged}
        blamed, stray = {}, []
        for item in answer["diagnostics"]:
            if item["severity"] != "error":
                continue
            path = os.path.normpath(os.path.join(self.root, item["file"]))
            owner = by_path.get(path)
            if owner is None and path == table and 1 <= item["line"] <= len(rows):
                named = [probe for probe in staged if '"%s"' % probe.id in rows[item["line"] - 1]]
                owner = named[0] if len(named) == 1 else None
            if owner is None:
                inside = path == self.stage or path.startswith(self.stage + os.sep)
                stray.append("an error in the stage that is about no probe" if inside
                             else "%s:%d:%d: error: %s" % (item["file"], item["line"], item["column"], item["message"]))
            else:
                place = "/".join(owner.tree_parts()) if path != table else "the registration table"
                blamed.setdefault(owner.id, []).append("%s:%d:%d: error: %s" % (place, item["line"], item["column"], item["message"]))
        return {identifier: "\n".join(lines) for identifier, lines in blamed.items()}, stray

    def attempt(self, staged):
        """Stages `staged`, asks for a build, and returns the stage's token, the answer of a
        failed build (None for one that succeeded), the diagnostics by probe, and the rest."""
        token, table, rows = self.write_stage(sorted(staged, key=lambda probe: probe.id))
        answer = self.request_build()
        blamed, stray = self.blame(answer, staged, table, rows) if answer is not None else ({}, [])
        return token, answer, blamed, stray

    def outside(self, own, answer, blamed, stray):
        """The stop for a build that fails with none of the tree's probes staged."""
        mine = sorted(probe.id for probe in own if probe.id in blamed)
        if mine:
            return Stop(FAILED, "the runner's own probes do not build:\n%s" % "\n".join(blamed[identifier] for identifier in mine))
        if stray:
            return Stop(FAILED, "the build fails outside the probes, so no probe can be run:\n%s" % "\n".join(stray[:20]))
        return Stop(FAILED, "the build failed without an error the build daemon could place; its log is %s" % one_line(str(answer.get("log"))))

    def culprit(self, candidates, own, stray):
        """The probe behind a failed build whose errors the compiler placed in no probe (a
        declaration that meets one outside its file, an error of the linker). The build without
        any probe of the tree must succeed, or the failure is not theirs and ends the run; the
        probe is then the last of the shortest run of `candidates` with which the build fails.
        Returns the probe, what the build said of it, and whether that was placed in it."""
        _, answer, blamed, bare = self.attempt(own)
        if answer is not None:
            raise self.outside(own, answer, blamed, bare)
        builds, fails, blamed = 0, len(candidates), {}
        while fails - builds > 1:
            middle = (builds + fails) // 2
            _, answer, placed, found = self.attempt(candidates[:middle] + own)
            if answer is None:
                builds = middle
            else:
                fails, blamed, stray = middle, placed, found
        probe = candidates[fails - 1]
        if probe.id in blamed:
            return probe, blamed[probe.id], True
        # An error placed elsewhere may quote another probe of the build; a public result quotes no holdout probe.
        quotable = probe.holdout or not any(other.holdout for other in candidates[:fails])
        detail = "the build fails with this probe and builds without it, and the compiler places the error in no probe"
        return probe, "\n".join([detail] + (stray[:20] if quotable else [])), False

    def build(self, probes, own, others=(), scope=None):
        """Stages the probes and builds the host, leaving out the probes that do not compile.
        Returns the stage's token and what the compiler said about each probe left out.
        `others` are the probes of the tree that this run does not build, and `scope` is the
        filter the probes built are the ones under (None: the build is of every probe)."""
        own = list(own.values())
        package, reached = self.package_signatures(own)
        among = self.with_sources(package, probes)
        everyone = sorted(probes + list(others), key=lambda probe: probe.id)
        tree = self.with_sources(package, everyone)
        sources = self.with_sources("", everyone)

        def keys(probe):
            """The signatures of what a probe may be found not to compile on: its source and
            what it can reach of the package, for an error in the probe; the whole build, for
            an error elsewhere."""
            return self.with_sources(reached(probe), [probe]), sha256(("%s\n%s" % (among, probe.id)).encode())

        kept, unchanged, pending, carried, elsewhere, doubted, same_probes = self.earlier_run(tree, sources, keys, probes, others, scope)
        # An entry that is kept was found on a source and on a part of the package that are as
        # they were. While no probe has changed either, nothing it is compiled with has, and it
        # stands as after no change at all.
        still = unchanged or same_probes
        # The signatures are written anew below, and say of an entry this build does not settle
        # only that its probe's source and what it reaches of the package are as they were.
        # Once other probes have changed, such an entry is marked, and the run that builds its
        # probe stages it once as after any change of other probes, whatever the signatures say then.
        unsettled = set(carried) if not still else set(carried) & doubted

        def found(probe, placed):
            """What the list keeps for a probe this build found: where it was found (in its
            own source or row, under this build's filter, or by the search, on this very
            build), beside what other builds found of it that still holds for them."""
            alone, whole = keys(probe)
            earlier = (kept.get(probe.id) or carried.get(probe.id) or (None, None))[1]
            return found_also(earlier, found_under(alone, scope) if placed else whole, alone, whole, scope)

        def keep(left):
            # The entries still to be staged once stay in the list, marked: the signatures
            # written here are of the tree as it is, and no build has had them beside it yet.
            self.remember(tree, dict(carried, **dict(trusted, **excluded)), left, (unsettled | set(trusted)) - set(excluded), sources)

        def counts():
            """The probes left out so far and the probes built, of every part of the run."""
            return self.parts_left_out + len(excluded), len(probes) if self.parts_probes is None else self.parts_probes

        def failed():
            # Counts only: a line of standard error names no probe (R56).
            sys.stderr.write("conform: build %d failed; %d of %d probes are left out so far because they do not compile\n" % ((self.builds,) + counts()))

        # The compiler stops at the first sources it cannot compile, so a failed build names
        # some of the probes that do not compile, not all of them. Every failed round leaves
        # out at least one probe that was staged; request_build ends a run that asks for more
        # builds than its budget. What a round found is kept at once, so a run that is stopped
        # does not have to find it again.
        #
        # `kept` are left out as they are while no probe has changed. After a change of one
        # the first build of all stages them too; when it fails they stay left out, named or not.
        # `pending` are the probes an earlier run left out on a source of their own or a part
        # of the package that has changed: none of them is left out on what that run found.
        # A few are found by the builds of all: once a failed build has named probes, the
        # pending ones it did not name are staged first, so that the compiler gets to them
        # together in the next build. More than a failed build names are first built apart
        # from every other probe, as often as it takes: `named` are the ones those builds
        # name, and the build of all then stages them first and, when it fails on one of
        # them, leaves the others of them out as well.
        trusted = {identifier: entry for identifier, entry in kept.items() if not still or identifier in doubted}
        excluded = {identifier: entry for identifier, entry in kept.items() if identifier not in trusted}
        apart = [probe for probe in probes if probe.id in pending]
        if len(apart) <= self.apart_from or len(apart) == len(probes) - len(excluded):
            apart = []
        settled, named = bool(apart), {}
        if apart:
            sys.stderr.write("conform: %d probes that an earlier run left out are built apart from the others first\n" % len(apart))
        for probe in apart:
            probe.first = True
        while apart:
            self.left_out = counts()
            _, answer, blamed, stray = self.attempt(apart + own)
            if answer is None:
                break
            if any(probe.id in blamed for probe in own):
                raise self.outside(own, answer, blamed, stray)
            if blamed:
                named.update(blamed)
            else:
                # It breaks the build of whatever it is in.
                probe, detail, placed = self.culprit(apart, own, stray)
                excluded[probe.id] = (detail, found(probe, placed))
                pending.discard(probe.id)
            apart = [probe for probe in apart if probe.id not in named and probe.id not in excluded]
            keep(elsewhere | pending)
            sys.stderr.write("conform: build %d, of those probes alone, failed; it and the builds before it named %d of them\n" % (self.builds, len(named)))
            sys.stderr.flush()
        if settled:
            # The others compile beside one another: the build of all takes them as any probe.
            pending &= set(named)
            for probe in probes:
                probe.first = probe.id in named
        moved = settled
        while True:
            staged = [probe for probe in probes if probe.id not in excluded]
            self.left_out = counts()
            token, answer, blamed, stray = self.attempt(staged + own)
            if answer is None:
                break
            if not staged or any(probe.id in blamed for probe in own):
                raise self.outside(own, answer, blamed, stray)
            if blamed:
                by_id = {probe.id: probe for probe in staged}
                excluded.update((identifier, (detail, found(by_id[identifier], True))) for identifier, detail in blamed.items())
            elif not trusted:
                probe, detail, placed = self.culprit(staged, own, stray)
                excluded[probe.id] = (detail, found(probe, placed))
            again = {identifier: entry for identifier, entry in trusted.items() if identifier not in excluded}
            excluded.update(again)
            trusted = {}
            beside = {}
            if any(identifier in excluded for identifier in named):
                # The compiler got to the probes staged first, and those of them it did not
                # name here it named in the build of them alone.
                by_id = {probe.id: probe for probe in staged}
                beside = {identifier: (detail, found(by_id[identifier], True)) for identifier, detail in named.items() if identifier not in excluded}
                excluded.update(beside)
                named = {}
            pending -= set(excluded)
            keep(elsewhere | pending)
            failed()
            if again:
                sys.stderr.write("conform: %d of them were not named by this build and stay left out as an earlier run found them, "
                                 "their sources and the package being as they were\n" % len(again))
            if beside:
                sys.stderr.write("conform: %d of them were not named by this build and stay left out as the build of them alone named them\n" % len(beside))
            if blamed and pending and not moved:
                moved = True
                for probe in staged:
                    probe.first = probe.id in pending
                sys.stderr.write("conform: %d probes that an earlier run left out are staged first from here on\n" % len(pending))
            sys.stderr.flush()
        # The build succeeded with whatever of them was still staged.
        trusted = {}
        keep(elsewhere)
        excluded = {identifier: detail for identifier, (detail, _) in excluded.items()}
        try:
            mode = os.stat(self.host).st_mode
        except OSError:
            mode = 0
        if not stat.S_ISREG(mode) or not os.access(self.host, os.X_OK):
            raise Stop(FAILED, "the build succeeded and left no host at %s" % os.path.relpath(self.host, self.root))
        return token, excluded

    # ---- running ----

    def host_environment(self, timezone):
        environment = {key: value for key, value in os.environ.items() if not key.startswith("LC_") and key not in ("LANG", "LANGUAGE")}
        environment.update(TZ=timezone, LANG="C", LC_ALL="C", SWIFT_BACKTRACE="enable=no")
        environment.pop(DETERMINISTIC_HASHING, None)
        if self.pinned_hashing:
            environment[DETERMINISTIC_HASHING] = "1"
        return environment

    def host_process(self, parts, token, timeout, timezone, classes, batch):
        """Launches the host once with a plan for `batch`, kept in a new directory below
        `parts`. Returns that directory, the host's exit status, whether it had to be killed,
        and the end of what it printed."""
        self.launches += 1
        directory = os.path.join(self.root, *parts, "%d" % self.launches)
        for name in ("out", "cwd"):
            os.makedirs(os.path.join(directory, name))
        plan = ["plan %d" % PLAN_VERSION, "stage %s" % token, "timeout_ms %d" % max(1, round(timeout * 1000)), "timezone %s" % timezone]
        plan += ["class %s" % name for name in classes] + ["probe %s %s" % (probe.id, probe.digest) for probe in batch]
        self.replace(os.path.join(directory, "plan.txt"), ("\n".join(plan) + "\n").encode())
        log_path = os.path.join(directory, "log.txt")
        killed = False
        try:
            with open(log_path, "wb") as log:
                process = subprocess.Popen(self.limiter + [self.host, os.path.join(directory, "plan.txt"), os.path.join(directory, "out")],
                                           stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT, cwd=os.path.join(directory, "cwd"),
                                           env=self.host_environment(timezone), start_new_session=True, preexec_fn=no_core)
                try:
                    process.wait(timeout * len(batch) + self.launch_allowance)
                except subprocess.TimeoutExpired:
                    killed = True
                finally:
                    # Whatever the probes left running goes with the host.
                    try:
                        os.killpg(process.pid, signal.SIGKILL)
                    except OSError:
                        pass
                    status = process.wait()
        except OSError as error:
            raise Stop(FAILED, "the host cannot be launched (%s)" % type(error).__name__)
        with open(log_path, "rb") as f:
            f.seek(max(0, os.path.getsize(log_path) - MAX_LOG))
            log = f.read().decode("utf-8", "replace")
        return directory, status, killed, log

    def launch_once(self, batch, token, timeout, timezone, classes, parts, strict=False):
        """One launch of the host for `batch`. Settles the probes the launch got to and returns
        how many those are. A host that ends in a probe that was not the first of its launch,
        or between two probes, may have been ended by what an earlier probe left behind: the
        probe it ended in is not settled, and the launch after this one starts with it. With
        `strict`, for probes that leave nothing behind, either is a journal that does not fit."""
        directory, status, killed, log = self.host_process(parts, token, timeout, timezone, classes, batch)
        kept = os.path.relpath(directory, self.root)
        how = "was killed" if killed else "ended with status %d" % status if status >= 0 else "ended by signal %d" % -status
        try:
            lines = read_regular(os.path.join(directory, "out", "journal.txt"), "the journal").decode("utf-8").split("\n")[:-1]
        except (ValueError, UnicodeDecodeError):
            lines = []
        if not lines or lines[0] != "begin " + token:
            # No probe had started, so the log holds nothing of a probe.
            raise Stop(FAILED, "the host %s before it began the plan:\n%s" % (how, shorten(log)))
        if len(lines) < 2 or not lines[1].startswith("env ") or len(lines[1].split(" ")) != 3:
            raise Stop(FAILED, "the host %s without reporting its locale and time zone" % how)
        self.environment = tuple(lines[1].split(" ")[1:])
        misfit = Stop(FAILED, "the host's journal does not fit the plan (the host %s); the launch is in %s"
                      % (how, kept))
        if lines[2:3] == ["stop environment"]:
            # Only this line says so: a probe may end the host with the same status.
            if len(lines) != 3 or status != HOST_ENVIRONMENT:
                raise misfit
            raise Stop(FAILED, "the host cannot run in the time zone %s that oracle/ORACLE_ENV.json pins; its time zone is %s"
                       % (timezone, one_line(self.environment[1])))
        events = [tuple(line.split(" ")) for line in lines[2:]]
        settled, current, ended = 0, None, False
        for event in events:
            expected = batch[settled] if settled < len(batch) else None
            if ended or (event != ("end",) and (len(event) != 2 or expected is None or event[1] != expected.id)):
                raise misfit
            if event == ("end",):
                if current is not None or expected is not None or status != 0:
                    raise misfit
                ended = True
            elif event[0] == "start" and current is None:
                current = expected
            elif event[0] == "done" and current is not None:
                try:
                    document = read_regular(os.path.join(directory, "out", "%d.json" % settled), "the document")
                    check_document(document, current)
                except ValueError as error:
                    raise Stop(FAILED, "the host wrote for %s something that is not its result document: %s" % (current.shown(), error))
                current.settle("ok", document=document)
                current, settled = None, settled + 1
            elif event[0] == "timeout" and current is not None and status == HOST_TIMEOUT:
                current.settle("timeout", "the probe ran longer than %g seconds" % timeout)
                current, settled = None, settled + 1
                ended = True
            elif event[0] == "missing" and current is None:
                raise Stop(FAILED, "the host was built without %s, which is staged" % expected.shown())
            else:
                raise misfit
        if current is not None:
            output = since_start(log, current.id)
            trap = None if killed or status == 0 else trap_name(output)
            if killed:
                current.settle("timeout", "the host did not end the probe after %g seconds and was killed" % timeout)
            elif settled > 0:
                if strict:
                    raise misfit
                return settled
            elif trap is not None:
                current.settle("trap", output, trap=trap)
            else:
                current.settle("crash", "the host %s while the probe ran\n%s" % (how, output))
            settled += 1
        elif not ended and (strict or settled == 0 or killed):
            raise misfit
        return settled

    def launch(self, probes, token, timeout, timezone, classes, parts=None, strict=False):
        """Runs the probes in order. A probe that ends the host takes no other probe with it:
        the host is launched again for the probes the launch did not settle."""
        remaining = list(probes)
        while remaining:
            remaining = remaining[self.launch_once(remaining[:PLAN_PROBES], token, timeout, timezone, classes,
                                                   parts or self.sealed_parts + ("launch",), strict):]

    def self_check(self, own, token, timezone, without=()):
        """Runs the runner's own probes and requires of each the outcome it was written for:
        the real host, built by the real build, is checked in every run. `own` holds every one
        of them but those `without` names, which a host built without a part of ProbeKit does
        not hold (target.py); nothing is required of those."""
        if sorted(own) != sorted(set(SELF_PROBES) - set(without)) or not set(without) <= set(SELF_PROBES) - {"ok"}:
            raise Stop(FAILED, "the runner's self-check was given other probes than its own: %s" % ", ".join(sorted(own)))
        parts = self.work_parts + ("self-check",)
        directory, status, _, log = self.host_process(parts, "0" * 64, self.self_check_timeout, timezone, [], [own["ok"]])
        if status != HOST_REFUSED or os.listdir(os.path.join(directory, "out")):
            raise Stop(FAILED, "the runner's self-check failed: the host did not refuse a plan of another stage than its own (status %d)" % status)
        # `crash` and `trap` end the host, so each leads a launch; no probe here leaves anything behind.
        self.launch([own[name] for name in ("crash", "environment", "modules", "ok", "run_loop") if name in own], token, self.self_check_timeout, timezone, [], parts, strict=True)
        for name, timeout in (("trap", self.self_check_timeout), ("timeout", self.self_timeout)):
            if name in own:
                self.launch([own[name]], token, timeout, timezone, [], parts, strict=True)

        def records(name):
            probe = own.get(name)
            if probe is None or probe.status != "ok":
                return None
            document = strict_json(probe.document, "the document")
            expected = {"probe", "records", "schema", "screenshots", "source_sha256"}
            return document["records"] if set(document) == expected and same(document["screenshots"], []) else None

        def value(key, content):
            return {"key": key, "kind": "value", "value": content}

        outcome = {name: (probe.status, probe.trap, probe.detail) for name, probe in own.items()}
        checks = {
            "ok": same(records("ok"), [value("values", [2, 4, 6]), value("sum", 0.3), value("text", "nashi")]),
            "environment": same(records("environment"), [value("locale", self.environment[0]), value("timezone", self.environment[1]),
                                                         value("deterministic_hashing", ["1"] if self.pinned_hashing else [])]),
            "modules": same(records("modules"), [value("imported", list(SELF_MODULES))]),
            "run_loop": same(records("run_loop"), [value("finished", True), value("ran", ["perform", "queue"]), value("main_thread", True)]),
            "trap": outcome.get("trap", ())[:2] == ("trap", SELF_TRAP),
            "crash": outcome.get("crash", ())[:1] == ("crash",) and SELF_CRASH in outcome["crash"][2] and SELF_PRINTED in outcome["crash"][2],
            "timeout": outcome.get("timeout", ())[:1] == ("timeout",),
        }
        failed = sorted(name for name, passed in checks.items() if not passed and name in own)
        if failed:
            raise Stop(FAILED, "the runner's self-check failed, so no result of this host can be trusted: %s"
                       % "; ".join("%s is %s %s" % (name, own[name].status, one_line((own[name].document or own[name].detail.encode()).decode("utf-8", "replace"))[:600])
                                   for name in failed))

    # ---- the run ----

    def run(self, prefix=None, kinds=(PUBLIC,), timeout=DEFAULT_TIMEOUT, modules=None):
        """Builds the probes of `kinds`, runs them, and writes their result documents. With
        `prefix`, only the probes under it are built and run (README.md, "Filters"). With
        `modules`, a collection of module names, every probe is built, only the probes of those
        modules (and under `prefix`) are run, and every probe of another module that the build
        left out because it does not compile gets its document too (README.md, "Modules").
        Returns a Session; judge its `results` and close it."""
        if modules is not None:
            if isinstance(modules, (str, bytes)) or not all(isinstance(name, str) and MODULE_NAME.match(name) for name in modules):
                raise Stop(UNUSABLE, "the modules to run are named by the first component of a probe's id")
            modules = frozenset(modules)
        if isinstance(timeout, bool) or not isinstance(timeout, (int, float)) or not math.isfinite(timeout) or not 0.001 <= timeout <= MAX_TIMEOUT:
            raise Stop(UNUSABLE, "the time a probe may run must be between 0.001 and %d seconds" % MAX_TIMEOUT)
        if self.real_build and os.environ.get(SELFTEST):
            raise Stop(FAILED, "a test of the judges asked for a build through the build daemon (%s is set); a test gives the runner a "
                               "stand-in for harness/build-request, and the probes of the repository are built and run by the check itself" % SELFTEST)
        self.own(self.work_parts)
        lock = os.open(os.path.join(self.root, *self.work_parts, "runner.lock"), os.O_RDWR | os.O_CREAT | os.O_CLOEXEC | os.O_NOFOLLOW, 0o644)
        handled = threading.current_thread() is threading.main_thread()

        def terminated(number, frame):
            raise Stop(FAILED, "the run was ended by signal %d" % number)

        previous = signal.signal(signal.SIGTERM, terminated) if handled else None
        try:
            fcntl.flock(lock, fcntl.LOCK_EX)
            try:
                self.forget_cpus()
                results, left_out = self.settle(prefix, kinds, timeout, modules)
                return Session(results, lock, left_out)
            finally:
                self.unstage()
                if self.cpus is not None:
                    self.forget_cpus()
        except BaseException:
            os.close(lock)
            raise
        finally:
            if handled:
                signal.signal(signal.SIGTERM, previous)

    def session_key(self, probes, own, kinds, timeout, timezone, classes):
        """A signature of everything a result of a run depends on: the package, by what the
        build goes by; every probe of the tree and the runner's own, by their bytes; this
        file; the sets built; the time a probe may run; the time zone; whether the hash seed
        is pinned; the class names."""
        try:
            mine = sha256(read_regular(os.path.abspath(__file__), "runner.py"))
        except ValueError as error:
            raise Stop(FAILED, str(error))
        parts = (self.with_sources(self.package_signature(list(own.values())), probes), mine, ",".join(sorted(kinds)), repr(float(timeout)), timezone,
                 "%s=%s" % (DETERMINISTIC_HASHING, "1" if self.pinned_hashing else "unset")) + tuple(classes)
        return sha256("\0".join(parts).encode("utf-8", "surrogateescape"))

    def session_file(self):
        return os.path.join(self.sealed, "session.json")

    def earlier_session(self, session, key, prefix, modules, selected):
        """The ids the build left out in an earlier run of this session on this very tree that
        ran every probe this run is to run, or None when there is no such run to judge again."""
        path = self.session_file()
        if not os.path.lexists(path):
            return None
        try:
            kept = strict_json(read_regular(path, "the record of the session's run"), "the record of the session's run")
            if not isinstance(kept, dict) or kept.get("format") != SESSION_FORMAT or not isinstance(kept.get("session"), str) \
                    or not isinstance(kept.get("key"), str) or not (kept.get("prefix") is None or isinstance(kept["prefix"], str)) \
                    or not (kept.get("modules") is None or isinstance(kept["modules"], list) and all(isinstance(name, str) for name in kept["modules"])) \
                    or not isinstance(kept.get("left_out"), list) or not all(isinstance(identifier, str) for identifier in kept["left_out"]):
                raise ValueError("the record of the session's run is not in the runner's format")
        except ValueError as error:
            sys.stderr.write("conform: %s; it is ignored\n" % error)
            return None
        if kept["session"] != session or kept["key"] != key or kept["prefix"] is not None:
            return None
        if kept["modules"] is not None and (modules is None or not modules <= set(kept["modules"])):
            return None
        if not all(self.result_path(self.results, probe, create=False) for probe in selected):
            return None
        return set(kept["left_out"])

    def forget_session(self):
        path = self.session_file()
        if os.path.lexists(path):
            if os.path.isdir(path) and not os.path.islink(path):
                raise Stop(FAILED, "%s is a directory, where the runner keeps a file; remove it" % os.path.relpath(path, self.root))
            os.unlink(path)

    def parts(self, built, scope):
        """The builds of a run: the probes to build in parts, each with the filter its build
        is the one of. The module of the stage takes memory with every source in it, in the
        build system and in every compiler that reads the module, so a run of more probes than
        `part_probes` builds them module by module, and a module of more than that area by
        area (README.md, "Parts"). The division goes by the probes alone, never by the machine:
        the same tree is built in the same parts wherever it is built. A run under a filter
        that names an area or a probe is one build whatever it holds: no filter is narrower
        than those."""
        most = self.part_probes
        if len(built) <= most or (scope is not None and "/" in scope):
            return [(scope, built)]

        def by(depth, probes):
            groups = {}
            for probe in probes:
                groups.setdefault("/".join(probe.id.split("/")[:depth]), []).append(probe)
            return sorted(groups.items())

        parts = []
        for module, probes in by(1, built):
            parts += [(module, probes)] if len(probes) <= most and scope is None else by(2, probes)
        if len(parts) > self.max_builds:
            raise Stop(FAILED, "the %d probes to build are %d parts, each a build, and one run asks for at most %d builds"
                       % (len(built), len(parts), self.max_builds))
        # Counts only: a line of standard error names no probe (R56).
        sys.stderr.write("conform: %d probes are more than one build holds (%d); they are built in %d parts\n" % (len(built), most, len(parts)))
        sys.stderr.flush()
        return parts

    def settle(self, prefix, kinds, timeout, modules=None):
        """The run itself, under the lock. Returns the directory of the results to judge and
        the ids of the probes the build left out."""
        self.own(self.sealed_parts)
        self.own(self.sealed_parts + ("results",))
        self.own(self.work_parts + ("results",))
        session = os.environ.get(SESSION) or None
        if session is not None and not SESSION_NAME.match(session):
            raise Stop(UNUSABLE, "%s names no session: it is 16 to 64 lowercase hexadecimal digits" % SESSION)
        if session is None:
            self.forget_session()
            self.empty(self.sealed_parts + ("launch",))
            self.empty(self.work_parts + ("self-check",))
        timezone = self.pin()
        classes = self.public_classes()
        probes = self.discover()
        own = self.own_probes()
        selected = [probe for probe in probes if matches(probe.id, prefix) and (HOLDOUT if probe.holdout else PUBLIC) in kinds
                    and (modules is None or module_of(probe.id) in modules)]
        if session is not None:
            key = self.session_key(probes, own, kinds, timeout, timezone, classes)
            left_out = self.earlier_session(session, key, prefix, modules, selected)
            if left_out is not None:
                sys.stderr.write("conform: this session has run these probes on this very tree (%s); its results are judged again, and nothing is built or run\n"
                                 % os.path.relpath(self.session_file(), self.root))
                sys.stderr.flush()
                return self.results, left_out
            self.forget_session()
            self.empty(self.sealed_parts + ("launch",))
            self.empty(self.work_parts + ("self-check",))
        # A result of an earlier run never outlives the run that was to replace it.
        for probe in selected:
            for base in self.bases(probe):
                path = self.result_path(base, probe, create=False)
                if path is not None:
                    os.unlink(path)
        # A run that judges no holdout probe hands none to the build, and a run under a filter
        # hands it the probes under the filter: a probe is one file that needs no other probe.
        # With modules the build is of every probe (README.md, "Modules").
        scope = prefix if modules is None else None
        built = [probe for probe in probes if (not probe.holdout or HOLDOUT in kinds) and matches(probe.id, scope)]
        chosen = {probe.id for probe in selected}
        parts = self.parts(built, scope)
        self.parts_probes, self.parts_left_out = len(built), 0
        excluded = {}
        for area, part in parts:
            taken = {probe.id for probe in part}
            self.begin_part()
            token, left = self.build(part, own, [probe for probe in probes if probe.id not in taken], area)
            self.parts_left_out += len(left)
            excluded.update(left)
            self.self_check(own, token, timezone)
            mine = [probe for probe in selected if probe.id in taken]
            if modules is not None:
                # A change in one module's probes can stop a probe of another module in the
                # same build from compiling: what the build says of those is written too, in
                # place of whatever an earlier run left for them.
                more = [probe for probe in part if probe.id in left and probe.id not in chosen and matches(probe.id, prefix)]
                mine += more
                selected += more
            for probe in mine:
                if probe.id in left:
                    probe.settle("build_error", left[probe.id])
            self.launch([probe for probe in mine if probe.status is None], token, timeout, timezone, classes)
        # Written when every part is settled: a run that stops leaves no result.
        for probe in selected:
            for base in self.bases(probe):
                self.replace(self.result_path(base, probe, create=True), probe.result_document())
        if session is not None:
            kept = {"format": SESSION_FORMAT, "session": session, "key": key, "prefix": prefix, "modules": None if modules is None else sorted(modules),
                    "left_out": sorted(excluded)}
            self.replace(self.session_file(), (json.dumps(kept, indent=1, sort_keys=True) + "\n").encode("utf-8", "replace"))
        return self.results, set(excluded)
