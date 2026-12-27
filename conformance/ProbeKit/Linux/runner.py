# SPDX-License-Identifier: Apache-2.0
"""The Linux probe runner (PROMPT.md §7.1): builds the registered probes into the host through the
build daemon, runs them, and writes for each the result document the comparator judges.

`tools/conform` calls `Runner(root).run(...)` before it judges this repository's tree. What the
runner does, the files it owns, its protocol with the host, and what each failure becomes are
stated in README.md beside this file; the result document itself is the contract of
tools/comparator/README.md ("Documents"), and the table of probes that of tools/gen-registry.
"""
import contextlib
import copy
import fcntl
import hashlib
import itertools
import json
import math
import os
import queue
import re
import resource
import shlex
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import threading
import time
import traceback

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT
import optional_libraries
import parttimes

PLAN_VERSION = 2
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
TIME = re.compile(r"[0-9]{1,15}\Z")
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
# The areas whose target probes keep the machine's clock, each with what they measure there
# (README.md, "The clock of a probe"). An area is here or not as a whole.
MACHINE_CLOCK = {
    "Combine/FoundationIntegration": "dispatch and operation queues' threads, and their now against DispatchTime.now()",
    "Foundation/ProcessInfo": "the process's uptime and unique strings against the machine's monotonic clock",
    "Foundation/Threading": "threads and operation queues that sleep and wait on one another",
    "Foundation/URLSessionChallenges": "loading threads with run loops of their own, which the probe waits for on semaphores",
}
HOST_REFUSED, HOST_ENVIRONMENT, HOST_TIMEOUT = 64, 65, 70
MAX_FILE = 16 * 1024 * 1024
MAX_TABLE = 512 * 1024 * 1024  # a table of tools/gen-registry, which grows with each probe
MAX_LOG = 1024 * 1024
MAX_DETAIL = 4000
MAX_TIMEOUT = 600.0
DEFAULT_TIMEOUT = 10.0
# The wall-clock time after which the host ends a probe whatever it waited for, as
# HostWatchdog.wallBoundSeconds of Host/main.swift states it (README.md, "The time of a probe").
WALL_BOUND = 600.0
# Set by tools/conform for the judges' own tests, which never build or run the repository's probes.
SELFTEST = "NASHI_CONFORM_SELFTEST"
# Set by harness/merge-request to a value of its own for the judges of one attempt: a run that
# finds the results of a run of the same session on the same tree judges those (README.md, "Sessions").
SESSION = "NASHI_CONFORM_SESSION"
SESSION_NAME = re.compile(r"[0-9a-f]{16,64}\Z")
# 2: the key holds whether the host's hash seed was pinned; a record of format 1 was made by a
# host whose seed nothing pinned, and is never judged again (ADR-0056,
# .claude/agents/nashi-implementer.md R57).
SESSION_FORMAT = 2
# Swift's hash seed is random in every process unless this is 1, and the toolchain's Foundation
# answers some lookups by it (ADR-0056): the host runs with it set, like TZ and LANG.
DETERMINISTIC_HASHING = "SWIFT_DETERMINISTIC_HASHING"
# The font files the host for the Nashi target registers before its first probe: those of
# `test_fonts` in oracle/ORACLE_ENV.json. They are found from this file, since a runner may have another root.
HOST_FONTS = "NASHI_PROBE_HOST_FONTS"
TEST_FONTS = [os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "fonts", name)
              for name in ("BIZUDGothic-Regular.ttf", "BIZUDGothic-Bold.ttf")]
MAX_BUILD_LOG = 64 * 1024 * 1024
# What one run may spend on finding the probes that do not compile: builds asked for, and seconds
# from the first of them until another may be asked for. The first build of each part is no
# build of the search, and its seconds do not count while no build has failed (README.md,
# "What a run does" and "Parts").
MAX_BUILDS = 400
MAX_BUILD_SECONDS = 3600.0
FIRST_FROM = 25
# How often a build that was ended is asked for again, each time with fewer CPUs for its jobs.
ENDED_RETRIES = 2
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
# A missing module is a fatal import diagnostic: the frontend can continue semantic analysis but
# suppresses later diagnostics. The spelling of an unconditional import is independent of compiler
# settings (README.md, "A module the build lacks").
NO_MODULE = re.compile(r"no such module '(?P<module>\w+)'\Z")
PLAIN_IMPORT = re.compile(rb"^(?P<before>(?:@preconcurrency )?import (?P<scoped>(?:typealias|struct|class|enum|protocol|let|var|func) )?)"
                          rb"(?P<module>\w+)(?(scoped)\.\w+)[ \t]*$", re.M)
CONDITION = re.compile(rb"^[ \t]*#if\b", re.M)
# A failed build names the probes of the compiler's jobs that failed before the build system
# stopped the others, a few of all that do not compile (README.md, "What a run does"). The line
# its log puts before the command line of such a job; of that command line, what is the job's
# own (its outputs, its primary sources) and so no part of a type-check of other sources; and
# how long such a type-check may take. Every option of the frontend that names an output file is
# one of JOB_OPTIONS or is spelled -emit-<what>-path, -serialize-<what>-path or -save-<what>-path,
# each followed by the path; a job of few primary sources has them on its command line, one per
# primary source, where a larger one has them in its -supplementary-output-file-map (swift-driver,
# FrontendJobHelpers.swift).
FAILED_FRONTEND = "Failed frontend command:"
JOB_FLAGS = {"-c", "-index-system-modules", "-color-diagnostics"}
JOB_OPTIONS = {"-primary-file", "-primary-filelist", "-o", "-filelist", "-supplementary-output-file-map", "-index-unit-output-path",
               "-index-store-path", "-const-gather-protocols-file", "-diagnostic-style"}
OUTPUT_OPTION = re.compile(r"-(?:emit|serialize|save)-[a-z0-9-]+-path\Z")
TYPE_CHECK_TIMEOUT = 4000
# What a frontend of a type-check takes: each reads every source of the stage (1.7 GB measured with
# the modules of M6). Parts that hold a slot can type-check at one time and share what is free;
# half of it stays for the other worktrees.
FRONTEND_MEMORY = 2 * 1024 ** 3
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
# The record of the sources of probes found not to compile that the worktrees of one repository
# share (README.md, "Shared with other worktrees"): its format, where it lies below the main
# checkout, git's common directory's parent, and how long git may take to say where that is.
SHARED_FORMAT = 1
TIMES_FORMAT = 3
# A part whose time by an earlier run is more than this share of that run's phase runs its probes in
# several hosts at once, each given this many pieces of them, one after another.
LONG_PART = 1 / 3
PIECES_PER_HOST = 4
SHARED_PARTS = (".build", "conform", "conformance", "holdout", "shared")
GIT_TIMEOUT = 60
# The runner of a real build asks git for the record; a runner with stand-ins shares none unless given one.
ASK_GIT = object()
# The parts of a run built and run at once (README.md, "At once"): the variable that keeps the serial
# run, how many parts at once at most (the slots, below the worktree, of the builds of stages of
# tools/build), and where in a slot the stage and the host of each build are.
SERIAL = "NASHI_CONFORM_SERIAL"
HOST_STARTS = 3  # how often the system is asked to start the host before the run stops
AT_ONCE = max(1, len(os.sched_getaffinity(0)) // 4)  # each build of a stage uses every CPU; a quarter as many run at once
SLOTS = 3 * AT_ONCE  # parts held at once: a host runs its probes on one CPU, and only AT_ONCE of the parts compile
STAGES = (".build", "stages")
# How long a part waits for the lock of its slot before it takes the slot for another run's.
SLOT_WAIT = 5.0
SLOT_STAGE = {"toolchain": ("package", "conformance", "ProbeKit", "Linux", "Stage"), "target": ("target", "stage")}
SLOT_HOST = {"toolchain": ("package", ".build", "debug", "ProbeHost"), "target": ("target", "probes", "bin", "ProbeHost")}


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
            status = os.fstat(f.fileno())
            if not stat.S_ISREG(status.st_mode):
                raise ValueError("%s is not a regular file" % what)
            # Asking for the limit at once reserves that much address space for every small file:
            # after some thousand files fork is refused.
            size = min(status.st_size, limit)
            data = f.read(size + 1)
            if size < len(data) <= limit:  # it has grown since
                data += f.read(limit + 1 - len(data))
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


def shorten(text, limit=MAX_DETAIL):
    text = text.strip("\n")
    mark = "[...]\n"
    return text if len(text) <= limit else mark + text[len(text) - limit + len(mark):]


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


def whole_finding(among, identifier):
    return sha256(("%s\n%s" % (among, identifier)).encode())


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
        # The counted time of the run in milliseconds, where the host told one.
        self.counted = None

    def settle(self, status, detail="", trap=None, document=None, counted=None):
        self.status, self.detail, self.trap, self.document = status, shorten(detail), trap, document
        self.counted = counted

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


def list_bytes(cache):
    """The bytes of excluded.json that hold `cache`."""
    return (json.dumps(cache, indent=1, sort_keys=True) + "\n").encode("utf-8", "replace")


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


class Cancelled(Stop):
    """Ends a part of a run at once (README.md, "At once") because another part, or the run of
    the other build, stopped: the stop of that one is the run's."""

    def __init__(self):
        Stop.__init__(self, FAILED, "the run was stopped by another part of it")


class Budget:
    """What the parts of a run count together: the builds asked for, the clock from which the
    seconds of the budget run once a build has failed, its first failure diagnostic, the probes
    of all parts and those the parts left out so far, and the launches of the host."""

    def __init__(self):
        self.lock = threading.Lock()
        self.builds = 0
        # Of those, the first build of each part, which the bound on builds leaves out.
        self.first_builds = 0
        self.build_started = None
        self.first_failure = None
        self.parts_probes = None
        self.parts_left_out = 0
        self.launches = 0

    def launch(self):
        with self.lock:
            self.launches += 1
            return self.launches


class Shared:
    """The record, shared by every worktree of the repository, of the sources of probes that a
    build of some run named as not compiling, for one kind of build (README.md, "Shared with
    other worktrees"). It decides no verdict: a probe it holds with the source it has now is
    staged first, as one an earlier run of the worktree left out, and is left out only when a
    build of this run names it."""

    def __init__(self, directory, kind):
        self.directory = directory
        self.times_path = os.path.join(directory, "part-times-%s.json" % kind)
        self.path = os.path.join(directory, "not-compiled-%s.json" % kind)
        self.lock_path = os.path.join(directory, "lock")
        self.usable = True
        self.mutex = threading.Lock()

    def give_up(self, why):
        self.usable = False
        sys.stderr.write("conform: %s; this run shares no record of probes that do not compile with other worktrees\n" % why)

    def locked(self, act):
        """`act()` with the record's lock held, or None when the record cannot be used."""
        with self.mutex:
            if not self.usable:
                return None
            try:
                os.makedirs(self.directory, exist_ok=True)
            except OSError as error:
                self.give_up("the directory of the shared record cannot be made (%s)" % type(error).__name__)
                return None
            mode = os.lstat(self.directory).st_mode
            if not stat.S_ISDIR(mode):
                self.give_up("the directory of the shared record is %s" % kind_of(mode))
                return None
            try:
                handle = os.open(self.lock_path, os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC, 0o644)
            except OSError as error:
                self.give_up("the lock of the shared record cannot be opened (%s)" % type(error).__name__)
                return None
            try:
                if not stat.S_ISREG(os.fstat(handle).st_mode):
                    self.give_up("the lock of the shared record is not a regular file")
                    return None
                fcntl.flock(handle, fcntl.LOCK_EX)
                return act()
            finally:
                os.close(handle)

    def read(self):
        """What the record holds: by probe, the digests of the sources found not to compile, each
        with the roots of the worktrees whose builds found it. A record that is not there holds
        nothing; one that cannot be used is said so and is written again by the next change."""
        if not os.path.lexists(self.path):
            return {}
        what = "the shared record of probes that do not compile"
        try:
            record = strict_json(read_regular(self.path, what), what)
            if not isinstance(record, dict) or sorted(record) != ["format", "probes"] or not same(record["format"], SHARED_FORMAT) \
                    or not isinstance(record["probes"], dict) \
                    or not all(PROBE_ID.match(identifier) and isinstance(found, dict) and found
                               and all(DIGEST.match(digest) and isinstance(roots, list) and roots and len(set(roots)) == len(roots)
                                       and all(isinstance(root, str) and os.path.isabs(root) for root in roots)
                                       for digest, roots in found.items())
                               for identifier, found in record["probes"].items()):
                raise ValueError("%s is not in the runner's format" % what)
        except ValueError as error:
            sys.stderr.write("conform: %s; it is ignored and written again\n" % error)
            return {}
        return {identifier: {digest: set(roots) for digest, roots in found.items()} for identifier, found in record["probes"].items()}

    def times(self):
        """By a part's module or area, the seconds its builds and launches took when a run last
        ran it: what a run at once orders and divides its parts by, and nothing else."""
        return self.timed()["seconds"]

    def phase(self):
        """The seconds from the start of the last recorded run to its end, 0 when none says."""
        return self.timed()["phase"]

    def timed(self):
        none = {"phase": 0, "seconds": {}}

        def seconds_of(value):
            return type(value) in (int, float) and math.isfinite(value) and value >= 0

        def read():
            if not os.path.lexists(self.times_path):
                return none
            what = "the record of the times of the parts"
            try:
                record = strict_json(read_regular(self.times_path, what), what)
                if not isinstance(record, dict) or sorted(record) != ["format", "phase", "seconds"] or not same(record["format"], TIMES_FORMAT) \
                        or not isinstance(record["seconds"], dict) or not seconds_of(record["phase"]) \
                        or not all(map(seconds_of, record["seconds"].values())):
                    raise ValueError("%s is not in the runner's format" % what)
            except ValueError as error:
                sys.stderr.write("conform: %s; it is ignored and written again\n" % error)
                return none
            return record
        return self.locked(read) or none

    def keep_times(self, seconds, phase=None):
        """Adds the times of the parts that ran to the record, in place of their earlier ones,
        and the length of the run when it is given."""
        earlier = self.timed()

        def change():
            record = {"format": TIMES_FORMAT, "phase": earlier["phase"] if phase is None else round(phase, 1),
                      "seconds": dict(earlier["seconds"], **{scope: round(value, 1) for scope, value in seconds.items()})}
            self.write(self.times_path, record)
        self.locked(change)

    def write(self, path, record):
        temporary = None
        try:
            handle, temporary = tempfile.mkstemp(dir=self.directory, prefix=".tmp-")
            with os.fdopen(handle, "wb") as f:
                f.write((json.dumps(record, indent=1, sort_keys=True) + "\n").encode())
            os.replace(temporary, path)
        except OSError as error:
            if temporary is not None and os.path.lexists(temporary):
                os.unlink(temporary)
            self.give_up("the shared record cannot be written (%s)" % type(error).__name__)

    def known(self):
        """The digests of the sources the record holds, by probe."""
        return {identifier: set(found) for identifier, found in (self.locked(self.read) or {}).items()}

    def note(self, root, failed, compiled):
        """What a build of the worktree at `root` found, probes by id with their digests: `failed`
        did not compile, and `compiled` did. A source that compiled loses the mark of this
        worktree, and the probe loses the marks of worktrees that are gone, whatever their source; the
        marks of other worktrees stay, for their trees may differ from this one."""
        def change():
            held = self.read()
            for identifier, digest in compiled.items():
                for source, roots in held.get(identifier, {}).items():
                    roots -= {other for other in roots if (other == root and source == digest) or not os.path.isdir(other)}
            for identifier, digest in failed.items():
                held.setdefault(identifier, {}).setdefault(digest, set()).add(root)
            probes = {identifier: {digest: sorted(roots) for digest, roots in sorted(found.items()) if roots} for identifier, found in sorted(held.items())}
            record = {"format": SHARED_FORMAT, "probes": {identifier: found for identifier, found in probes.items() if found}}
            self.write(self.path, record)
        if failed or compiled:
            self.locked(change)


def available_memory():
    """The bytes the machine can give without swapping, or None when it does not say."""
    try:
        with open("/proc/meminfo") as f:
            return next(int(line.split()[1]) * 1024 for line in f if line.startswith("MemAvailable:"))
    except (OSError, ValueError, IndexError, StopIteration):
        return None


def frontends(sources, cpus, parts=1):
    """How many frontends share a type-check of so many sources, beside the other `parts` that may
    make one: one a CPU, as far as they fit in the part's share of half of the memory that is
    free. The share count can affect which diagnostics the compiler places in
    individual files (docs/harness/probe-typecheck-cost.md)."""
    memory = available_memory()
    fit = cpus if memory is None else memory // (2 * max(1, parts) * FRONTEND_MEMORY)
    return max(1, min(sources, cpus, fit))


class Pool:
    """The slots of the builds of stages of one tools/conform process (README.md, "At once"): at
    most `size` parts are built and run at once, each in a slot of its own, and at most `builders`
    of them build or type-check at once; shared by the runs of both builds. A slot is held by one part from its staging to the end of its launches, under
    the lock `.build/stages/<n>/lock`, so no two runs stage into one directory. It also makes the
    build of the worktree that every build of a stage goes by once, and stops every part when one
    stops."""

    def __init__(self, root, size=None, builders=None):
        self.root = os.path.abspath(root)
        self.builders = builders or (AT_ONCE if size is None else size)
        self.size = size = size or SLOTS
        self.compiling = threading.BoundedSemaphore(self.builders)
        # No more hosts run at once than parts are held, however many a part that is divided has.
        self.hosting = threading.BoundedSemaphore(size)
        self.slots = queue.Queue()
        for slot in range(1, size + 1):
            self.slots.put(slot)
        self.cancelled = threading.Event()
        self.lock = threading.Lock()
        self.children = set()
        self.based = None
        self.base_lock = threading.Lock()
        self.users = 0
        self.core = None
        # The moment the times of its parts count from, of both runs that share it.
        self.origin = time.monotonic()

    def enter(self):
        """A run begins to use the pool. While one does, the core limit of this process is the one
        byte no_core gives a host, which every host inherits: a host started from a thread is
        given nothing to run before it starts (preexec_fn is not safe beside threads)."""
        with self.lock:
            if self.users == 0:
                self.core = resource.getrlimit(resource.RLIMIT_CORE)
                if self.core[1] != 0:
                    resource.setrlimit(resource.RLIMIT_CORE, (1, self.core[1]))
            self.users += 1

    def leave(self):
        with self.lock:
            self.users -= 1
            if self.users == 0:
                resource.setrlimit(resource.RLIMIT_CORE, self.core)

    def take(self):
        while True:
            if self.cancelled.is_set():
                raise Cancelled()
            try:
                slot = self.slots.get(timeout=0.2)
            except queue.Empty:
                continue
            directory = os.path.join(self.root, *STAGES, "%d" % slot)
            os.makedirs(directory, exist_ok=True)
            lock = os.open(os.path.join(directory, "lock"), os.O_RDWR | os.O_CREAT | os.O_CLOEXEC | os.O_NOFOLLOW, 0o644)
            # A process forked in another thread holds the lock of a slot that was just given back
            # until it executes its program; another run holds it for as long as it runs.
            deadline = time.monotonic() + SLOT_WAIT
            while True:
                try:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                    break
                except BlockingIOError:
                    if time.monotonic() < deadline and not self.cancelled.is_set():
                        time.sleep(0.05)
                        continue
                os.close(lock)
                self.slots.put(slot)
                raise Stop(FAILED, "%s is held by another run of this worktree; no two runs stage into one directory"
                           % os.path.join(*STAGES, "%d" % slot))
            return slot, lock

    def permit(self):
        """One of the `builders` places of those that compile, waited for until there is one."""
        return self.held_place(self.compiling)

    def place(self):
        """One of the `size` places of the hosts that run, waited for until there is one."""
        return self.held_place(self.hosting)

    @contextlib.contextmanager
    def held_place(self, places):
        while not places.acquire(timeout=0.2):
            self.check()
        try:
            self.check()
            yield
        finally:
            places.release()

    def held(self):
        """How many parts hold a slot now."""
        return self.size - self.slots.qsize()

    def give(self, slot, lock):
        os.close(lock)
        self.slots.put(slot)

    def base(self, runner):
        """The build of the worktree, with its stages empty, that the builds of stages go by: it
        makes the steps for the Nashi target, which no build of a stage makes again. Made once;
        a failure stops every run that asks for it with the same stop."""
        with self.base_lock:
            if self.based is None:
                try:
                    runner.base_build()
                    self.based = True
                except Stop as stop:
                    self.based = stop
            if self.based is not True:
                raise self.based

    def started(self, process):
        with self.lock:
            if self.cancelled.is_set():
                self.end(process)
                raise Cancelled()
            self.children.add(process)

    def ended(self, process):
        with self.lock:
            self.children.discard(process)

    @staticmethod
    def end(process):
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except OSError:
            pass

    def cancel(self):
        """Stops every part: what each has started is killed, and none starts anything more."""
        with self.lock:
            self.cancelled.set()
            for process in list(self.children):
                self.end(process)

    def check(self):
        if self.cancelled.is_set():
            raise Cancelled()


def first_stop(stops):
    """Of the stops of parts, or of runs, in their order, the one that is the run's: the first
    that is not a cancellation."""
    real = [stop for stop in stops if stop is not None and not isinstance(stop, Cancelled)]
    return real[0] if real else next(stop for stop in stops if stop is not None)


class Session:
    """A finished run. The lock is held until `close`, so that the results are judged as this
    run left them."""

    def __init__(self, results, lock, left_out=frozenset(), repetitions=(), times=None, unavailable=None, optional_record=None):
        self.results = results
        # The counted milliseconds, or None, of each probe this session ran, by (holdout, id).
        # They may name holdout probes: nothing prints them.
        self.times = dict(times or {})
        self.repetitions = repetitions
        self.unavailable = dict(unavailable or {})
        self.optional_record = optional_record
        # The ids of the probes of the build that do not compile, of both sets when both were
        # built. They may name holdout probes: nothing prints them.
        self.left_out = frozenset(left_out)
        self._lock = lock

    def close(self):
        if self._lock is not None:
            os.close(self._lock)
            self._lock = None


class Runner:
    repetitions = 1
    requested_areas = frozenset()
    launch_allowance = 90.0
    wall_bound = WALL_BOUND
    self_timeout = 0.3
    # The time each of the other probes of the self-check may run, whatever --timeout says.
    self_check_timeout = HANG_LIMIT
    max_builds = MAX_BUILDS
    max_build_seconds = MAX_BUILD_SECONDS
    part_probes = PART_PROBES
    # More probes than this that an earlier run left out on something that has changed are staged
    # first from the first build of a part on: about what one batch of the compiler takes, and
    # so what one failed build of all names at least when they are staged first.
    first_from = FIRST_FROM
    clock = staticmethod(time.monotonic)
    # The build a stage of this runner is for, in a build of a stage (tools/build --stage).
    kind = "toolchain"
    # What the parts of a run count together (Budget).
    builds = property(lambda self: self.budget.builds, lambda self, value: setattr(self.budget, "builds", value))
    build_started = property(lambda self: self.budget.build_started, lambda self, value: setattr(self.budget, "build_started", value))
    parts_probes = property(lambda self: self.budget.parts_probes, lambda self, value: setattr(self.budget, "parts_probes", value))
    parts_left_out = property(lambda self: self.budget.parts_left_out, lambda self, value: setattr(self.budget, "parts_left_out", value))
    launches = property(lambda self: self.budget.launches)

    def __init__(self, root, gateway=None, registry=None, limiter=None, host=None, pinned_hashing=True, at_once=None, pool=None):
        self.root = os.path.abspath(root)
        if type(pinned_hashing) is not bool:
            raise Stop(UNUSABLE, "whether the host's hash seed is pinned is true or false")
        # False only for `tools/conform --retract-chance-passes`, which needs runs of a random seed.
        self.pinned_hashing = pinned_hashing
        self.real_build = gateway is None
        self.gateway = gateway or [os.path.join(self.root, "tools", "build")]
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
        # What one kind of build left is read by no run of the other (harness/build-kinds.md).
        self.build_kind = "work" if os.environ.get("NASHI_BUILD_KIND") == "work" else "full"
        self.kind_suffix = "-work" if self.build_kind == "work" else ""
        self.list_name = "excluded%s.json" % self.kind_suffix
        self.results = os.path.join(self.sealed, "results")
        self.public_results = os.path.join(self.root, *self.work_parts, "results")
        self.budget = Budget()
        # Whether the parts are built and run at once, in slots of a Pool (README.md, "At once"):
        # in a run through tools/build unless NASHI_CONFORM_SERIAL is set; a run with a
        # stand-in for the gateway is serial unless it is asked for.
        if at_once is not None and type(at_once) is not bool:
            raise Stop(UNUSABLE, "whether the parts are built at once is true or false")
        self.at_once = (self.real_build and not os.environ.get(SERIAL)) if at_once is None else at_once
        self.pool = pool
        # Of the runner of one part of a run at once: its slot, the CPUs the last build of its
        # stage had, the directory below the sealed one of what it keeps of its own, and what
        # it does with what it keeps of the list of probes that do not compile.
        self.slot = None
        self.slot_cpus = None
        self.area_parts = None
        self.merger = None
        self.quiet_list = False
        self.timing = {"base": 0.0, "builds": 0.0, "runs": 0.0}
        self.times = {}
        # The record of the part being run (parttimes.Part), None outside one.
        self.record = None
        # Of the part being run: how many hosts run its probes at once, and why its next build is made.
        self.hosts = 1
        self.why = None
        # Whether a part at once type-checks the probes an earlier run left out before its first build.
        self.checks_first = self.real_build
        self.optional_areas = {}
        self.optional_record = None
        self.unavailable = {}
        # The clock when the first build of the part being built was asked for, the builds asked
        # for of that part, and, from the first failed build of the run on, what the seconds
        # of the budget are counted from: the first build of the part that build was of.
        self.part_started = None
        self.part_builds = 0
        self.left_out = (0, 0)
        self.diagnostic_names = {}
        # The CPUs asked of harness/limited for the builds of this run; None: as many as it gives.
        self.cpus = None
        self.environment = None
        # The NASHI_CLOCK of this runner's hosts; only the host for the Nashi target has one.
        self.probe_clock = None
        self.targets = ()
        # Of a run at once: the package's signatures, the part of each probe, what each part's
        # runner last kept of the list, and what the list holds of the other probes.
        self.signatures = None
        self.owners, self.lists, self.normal = {}, {}, None
        # The record of probes that do not compile shared with the other worktrees (Shared), None for none.
        self.shared = ASK_GIT if self.real_build else None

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
                    try:
                        os.mkdir(path)
                    except FileExistsError:
                        # The run of the other build at once made it a moment ago.
                        if not stat.S_ISDIR(os.lstat(path).st_mode):
                            raise Stop(FAILED, "%s is %s, where the runner keeps a directory; remove it" % (where, kind_of(os.lstat(path).st_mode)))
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
        """Runs a tool without input. Returns (status, standard output, standard error). In a run
        at once the tool is one of the processes the pool kills when the run stops."""
        if self.pool is None:
            try:
                done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, cwd=cwd)
            except subprocess.TimeoutExpired:
                raise Stop(FAILED, "%s gave no answer within %d seconds" % (one_line(" ".join(argv[:3])), timeout))
            except OSError as error:
                raise Stop(FAILED, "%s cannot be run (%s)" % (argv[0], type(error).__name__))
            return done.returncode, done.stdout, done.stderr.decode("utf-8", "replace")
        try:
            process = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=cwd, start_new_session=True)
        except OSError as error:
            raise Stop(FAILED, "%s cannot be run (%s)" % (argv[0], type(error).__name__))
        try:
            self.pool.started(process)
            try:
                out, err = process.communicate(timeout=timeout)
            except subprocess.TimeoutExpired:
                raise Stop(FAILED, "%s gave no answer within %d seconds" % (one_line(" ".join(argv[:3])), timeout))
        finally:
            self.pool.ended(process)
            if process.poll() is None:
                self.pool.end(process)
                process.communicate()
        self.pool.check()
        return process.returncode, out, err.decode("utf-8", "replace")

    def tools_at_once(self, commands, timeout, cwd=None):
        """Runs tools without input, all at once, with no thread of this process for any of
        them: each writes its standard error to a file of its own and its standard output to
        nothing. Returns (status, standard error) of each, in order. Every one is killed when
        one cannot be started, when the run stops, or when they have not all ended within
        `timeout` seconds of the first start."""
        started, said = [], []
        deadline = time.monotonic() + timeout
        try:
            for argv in commands:
                err = tempfile.TemporaryFile()
                said.append(err)
                try:
                    process = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=err, cwd=cwd, start_new_session=True)
                except OSError as error:
                    raise Stop(FAILED, "%s cannot be run (%s)" % (argv[0], type(error).__name__))
                started.append(process)
                if self.pool is not None:
                    self.pool.started(process)
            for argv, process in zip(commands, started):
                try:
                    process.wait(timeout=max(0, deadline - time.monotonic()))
                except subprocess.TimeoutExpired:
                    raise Stop(FAILED, "%s gave no answer within %d seconds" % (one_line(" ".join(argv[:3])), timeout))
        finally:
            for process in started:
                if self.pool is not None:
                    self.pool.ended(process)
                if process.poll() is None:
                    Pool.end(process)
                    process.wait()
            answers = []
            for process, err in zip(started, said):
                err.seek(0)
                answers.append((process.returncode, err.read().decode("utf-8", "replace")))
                err.close()
            for err in said[len(started):]:
                err.close()
        if self.pool is not None:
            self.pool.check()
        return answers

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
            table = strict_json(read_regular(listing, "the table of tools/gen-registry", MAX_TABLE), "the table of tools/gen-registry")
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
        dump-package`); its text is never scanned (.claude/agents/nashi-implementer.md
        R50). None when that cannot be told (no manifest, no answer of SwiftPM, no target at the
        stage): every probe is then taken to be compiled against all of the package, which costs
        builds and decides nothing."""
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
            "conformance/ProbeKit/Linux/Stage/Stage.swift", "conformance/ProbeKit/Linux/runner.py", "tools/build")]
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
        path = self.list_path()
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
            if not self.quiet_list:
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
                live = found_live(found, *keys(rest[identifier]), unchanged)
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
        self.replace(self.list_path(), list_bytes(cache))
        if self.merger is not None:
            self.merger(cache)

    def kept_parts(self):
        """The directory below the root of what this runner keeps of its own below the sealed one:
        the sealed directory itself, or that of its part in a run at once."""
        return self.area_parts or self.sealed_parts

    def list_path(self):
        return os.path.join(self.root, *self.kept_parts(), self.list_name)

    def shared_record(self):
        """The record shared with the other worktrees of the repository, below its main
        checkout, which git names as the parent of its common directory; None when there is
        none, which is said on standard error once."""
        if self.shared is ASK_GIT:
            self.shared = None
            argv = ["git", "-C", self.root, "rev-parse", "--path-format=absolute", "--git-common-dir"]
            try:
                status, out, err = self.tool(argv, GIT_TIMEOUT)
            except Stop as stop:
                status, out, err = None, b"", stop.message
            common = out.decode("utf-8", "replace").strip("\n")
            if status != 0 or not os.path.isabs(common) or "\n" in common:
                sys.stderr.write("conform: git does not say where the repository of this tree is (%s); this run shares no record of probes "
                                 "that do not compile with other worktrees\n" % one_line(err.strip() or "status %s" % status))
            else:
                self.shared = Shared(os.path.join(os.path.dirname(common), *SHARED_PARTS), self.kind + self.kind_suffix)
        return self.shared

    def write_stage(self, probes):
        """Copies the probes into the stage, has tools/gen-registry write their table, and
        returns the stage's token. A file that has not changed is left as it is, so that the
        build compiles only what is new."""
        tree = self.empty(self.kept_parts() + ("tree",))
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
            self.replace(os.path.join(self.root, *self.kept_parts(), "gen-registry.txt"), err.encode("utf-8", "replace"))
            raise Stop(FAILED, "tools/gen-registry wrote no table for the stage (status %d); what it said is in %s"
                       % (status, os.path.join(*self.kept_parts(), "gen-registry.txt")))
        try:
            rows = read_regular(table, "the table of the stage", MAX_TABLE)
        except ValueError as error:
            raise Stop(FAILED, str(error))
        token = stage_token(rows, probes)
        if self.slot is not None and self.kind == "toolchain":
            # The stage of a slot holds what git keeps in the worktree's, as the stage of the package does.
            kept = os.path.join(self.root, "conformance", "ProbeKit", "Linux", "Stage", "Stage.swift")
            if os.path.lexists(kept):
                try:
                    wanted[("Stage.swift",)] = read_regular(kept, "Stage.swift of the stage")
                except ValueError as error:
                    raise Stop(FAILED, str(error))
        wanted[("conformance", "holdout", "RegisteredProbes.swift")] = rows
        wanted[("conformance", "holdout", "Staged.swift")] = (STAGED % token).encode()
        homes = {parts[:length] for parts in wanted for length in range(1, len(parts))}
        for base, directories, files in os.walk(self.stage, topdown=False):
            for name in files + directories:
                path = os.path.join(base, name)
                parts = tuple(os.path.relpath(path, self.stage).split(os.sep))
                if len(parts) == 1 and name in STAGE_KEPT and parts not in wanted:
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
        return self.builds - self.budget.first_builds >= self.max_builds or self.seconds(now) > self.max_build_seconds

    def request_build(self, counted=True):
        """Asks tools/build for a build. Returns None when it succeeded, otherwise the
        diagnostics of the failed build. A run asks for no more builds than its budget allows, the
        first build of each part apart:
        a failed build names few of the probes that do not compile, so a cause shared by many
        probes would otherwise be found one build at a time, with the lock held. The seconds
        run on whether the builds since failed or succeeded: the builds of a search by halving
        that succeed end no run. The first build of a part is not stopped by the budget: it
        searches for nothing, and when it succeeds nothing is asked for after it.

        A build that a signal or the memory limit of its scope ended is no failed build: what
        it says is of no probe. It is asked for again with fewer CPUs for its compile jobs, at
        most ENDED_RETRIES times, and a build that is ended every time ends the run with the
        status LIMITED (README.md, "Builds that are ended").

        The uncounted worktree build prepares an empty stage for the later builds of probes.
        It is outside the parts' build budget."""
        if self.pool is not None:
            self.pool.check()
        began = time.monotonic()
        now = self.clock()
        first = self.part_builds == 0
        with self.budget.lock:
            if counted:
                if first and self.build_started is None:
                    self.part_started = now
                if not first and self.spent(now):
                    raise Stop(FAILED, "the build still fails after %d builds of parts and %d of the search in %d seconds, with %d of the %d "
                                       "probes left out so far because they do not compile; one run asks for at most %d builds of the search, "
                                       "beside the first of each part, and for none after %d seconds. The probes found are kept, so the next run "
                                       "goes on from them; when that many probes do not compile, look for a cause they share"
                               % (self.budget.first_builds, self.builds - self.budget.first_builds, self.seconds(now), self.left_out[0],
                                  self.left_out[1], self.max_builds, self.max_build_seconds) +
                               ("\nFirst failing build:\n" + self.budget.first_failure if self.budget.first_failure else ""))
                # Taken here, under the lock, so that parts at once never ask for more than the budget.
                self.builds += 1
                self.part_builds += 1
                self.budget.first_builds += first
        answer, ended = self.one_build(counted, reserved=counted)
        again = 0
        while ended is not None:
            shown, kind = ended
            fewer = None if again == ENDED_RETRIES or (counted and self.spent(self.clock())) else self.fewer_cpus()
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
            answer, ended = self.one_build(counted)
        with self.budget.lock:
            if counted and answer is not None and self.build_started is None:
                self.build_started = self.part_started
            self.timing["builds" if counted else "base"] += time.monotonic() - began
        return answer

    def permit(self):
        """What a build or a type-check of a part at once holds while it runs (Pool.permit)."""
        return contextlib.nullcontext() if self.slot is None else self.pool.permit()

    def one_build(self, counted=True, reserved=False):
        """One build by tools/build. Returns its answer (None for a build that
        succeeded) and, for a build that was ended, what shows that and of which kind of
        ADVICE it is (otherwise None). The runner of a part of a run at once asks for the
        build of the stage of its slot, with the CPUs it asks for in the request."""
        if counted and not reserved:
            with self.budget.lock:
                self.builds += 1
        arguments = ["--json"] + ([] if self.cpus is None else ["--cpus", "%d" % self.cpus])
        if self.slot is not None:
            arguments += ["--slot", "%d" % self.slot, "--stage", self.kind]
        with self.permit():
            began = time.monotonic()
            status, out, err = self.tool(self.gateway + arguments, 4000, cwd=self.root)
        if status == 4:
            raise Stop(FAILED, "tools/build did not answer")
        try:
            answer = strict_json(out, "the answer of tools/build")
            if not isinstance(answer, dict) or type(answer.get("build_ok")) is not bool or not isinstance(answer.get("diagnostics"), list):
                raise ValueError("the answer of tools/build is not the object it documents")
            for item in answer["diagnostics"]:
                if not (isinstance(item, dict) and isinstance(item.get("file"), str) and type(item.get("line")) is int and type(item.get("column")) is int
                        and isinstance(item.get("severity"), str) and isinstance(item.get("message"), str)):
                    raise ValueError("the answer of tools/build holds a diagnostic that is not one")
            cpu = parttimes.build_cpu(answer)
        except ValueError as error:
            raise Stop(FAILED, "%s (status %d): %s" % (error, status, one_line(err[-300:])))
        if status not in (0, 3) or (status == 0) != answer["build_ok"]:
            raise Stop(FAILED, "tools/build ended with status %d, which does not fit its answer" % status)
        if self.slot is not None:
            if answer.get("slot") != self.slot or answer.get("build") != self.kind:
                raise Stop(FAILED, "tools/build answered for another stage than that of slot %d for the %s" % (self.slot, self.kind))
            cpus = answer.get("cpus")
            self.slot_cpus = cpus if type(cpus) is int and cpus > 0 else None
        if counted and self.record is not None:
            self.record.build(time.monotonic() - began, cpu, self.why, self.public_left_out, answer["build_ok"])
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
            if text is None:
                raise Stop(FAILED, "tools/build failed without diagnostics or an absolute build log path")
            answer["diagnostics"] = self.log_diagnostics(text)
            answer["failure_output"] = self.failure_output(text, log)
            if not SAYS_ERROR.search(COLOR.sub("", text)) and not answer["failure_output"].startswith("compiler aborted:"):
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
        had = self.cpus if self.cpus is not None else self.slot_cpus if self.slot_cpus is not None else self.limits()["cpus"] if self.limiter \
            else len(os.sched_getaffinity(0))
        return max(1, had // 2) if had > 1 else None

    def forget_cpus(self):
        """Forgets the number of CPUs a run asked its builds to use after one was ended."""
        self.cpus = None

    def log_text(self, log):
        """The log of a failed build, or None when tools/build names none."""
        if not isinstance(log, str) or not os.path.isabs(log):
            return None
        try:
            return read_regular(log, "the build log", MAX_BUILD_LOG).decode("utf-8", "replace")
        except ValueError as error:
            raise Stop(FAILED, "the build failed, and %s" % error)

    def log_diagnostics(self, text):
        """The diagnostics in the log of a failed build for which tools/build listed no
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

    def failure_output(self, text, log):
        """Summarize a failed command whose error has no source location."""
        lines = COLOR.sub("", text or "").splitlines()
        abort = [line for line in lines if re.search(r"(?:signal 6\b|Assertion .* failed|Assertion failed:|LLVM ERROR:)", line)]
        if abort:
            context = [line for line in lines if re.match(r"\s*(?:\d+\.\s+)?While ", line)]
            return "compiler aborted:\n" + "\n".join(abort + context)
        # The command's output ends with the build driver's own failure explanation.
        commands = [index for index, line in enumerate(lines) if line.startswith("$ ")]
        output = lines[commands[-1]:] if commands else lines
        # Leave room for the probe's explanation while retaining the command and its output.
        limit = MAX_DETAIL - 256
        if commands:
            command = output[0]
            command = command[:1000] + (" [...]" if len(command) > 1000 else "")
            return command + "\n" + shorten("\n".join(output[1:]), limit - len(command) - 1)
        return shorten("\n".join(output), limit) or "failed build; log: %s" % one_line(str(log))

    def named_holdout(self, detail):
        """The holdout identifiers a diagnostic may quote, from the discovered probe table."""
        text = detail.casefold()
        words = set(re.findall(r"[a-z0-9_]+", text))
        words.update(re.findall(r"(?:conformance/holdout|goldens/_holdout)/([a-z0-9_]+/[a-z0-9_]+/[a-z0-9_]+)", text))
        return [probe for word in words for probe in self.diagnostic_names.get(word, ())]

    def protect_failure(self, detail, staged):
        """A diagnostic that may quote a holdout source belongs in the sealed report."""
        held = [probe for probe in staged if probe.holdout]
        if not held:
            return detail
        parts = self.sealed_parts + ("build-failure-%s-%s.txt" % (self.slot or 0, sha256(detail.encode())[:24]),)
        self.own(parts[:-1])
        self.replace(os.path.join(self.root, *parts), detail.encode("utf-8", "replace"))
        return "build diagnostic withheld for %s; report: %s" % (
            ", ".join(sorted({"/".join(probe.id.split("/")[:2]) for probe in held})), "/".join(parts))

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
                place = "an error in the stage that is about no probe" if inside else item["file"]
                stray.append("%s:%d:%d: error: %s" % (place, item["line"], item["column"], item["message"]))
            else:
                place = "/".join(owner.tree_parts()) if path != table else "the registration table"
                blamed.setdefault(owner.id, []).append("%s:%d:%d: error: %s" % (place, item["line"], item["column"], item["message"]))
        return {identifier: "\n".join(lines) for identifier, lines in blamed.items()}, stray

    def blame_importers(self, staged, blamed):
        """Adds to `blamed` the probes that import, in so many words, a module of which the build
        said in another probe that there is none. The frontend suppresses diagnostics after the
        first such import, so a build names one probe of a job, however many import the module;
        the sources of one build
        are compiled with the same modules, so the others' imports fail as that one's did."""
        missing = set()
        for probe in staged:
            for line in blamed.get(probe.id, "").splitlines():
                said = NO_MODULE.search(line)
                if said and probe.id.split("/")[0] != SELF_MODULE:
                    missing.add(said["module"].encode())
        added = 0
        for probe in staged if missing else ():
            if probe.id in blamed or probe.id.split("/")[0] == SELF_MODULE or CONDITION.search(probe.source):
                continue
            lines = ["%s:%d:%d: error: no such module '%s'" % ("/".join(probe.tree_parts()), probe.source.count(b"\n", 0, at.start()) + 1,
                                                               len(at["before"]) + 1, at["module"].decode())
                     for at in PLAIN_IMPORT.finditer(probe.source) if at["module"] in missing]
            if lines:
                blamed[probe.id] = lines[0]
                added += 1
        if added:
            sys.stderr.write("conform: %d more probes import a module that build %d does not have\n" % (added, self.builds))

    def attempt(self, staged, check=False):
        """Stages `staged`, asks for a build, and returns the stage's token, the answer of a
        failed build (None for one that succeeded), the diagnostics by probe, the rest, and
        whether a type-check ran. With `check`, a failed build that names probes is followed by
        a type-check of every source of the stage (type_check), and the probes it names are
        named as well."""
        token, table, rows = self.write_stage(sorted(staged, key=lambda probe: probe.id))
        if self.record is not None:
            self.public_left_out = len(self.part_public_ids.difference(probe.id for probe in staged))
        answer = self.request_build()
        blamed, stray = self.blame(answer, staged, table, rows) if answer is not None else ({}, [])
        if answer is not None:
            if not blamed and stray and answer.get("tail"):
                stray.append(answer.get("failure_output") or self.failure_output(self.log_text(answer.get("log")), answer.get("log")))
            if not blamed and not stray:
                stray = [answer.get("failure_output") or "failed build; log: %s" % one_line(str(answer.get("log")))]
            # Keep the first failed build even if the subsequent search exhausts the budget.
            with self.budget.lock:
                if self.budget.first_failure is None:
                    detail = "\n".join(list(blamed.values())[:20] + stray[:20])
                    held = [probe for probe in staged if probe.holdout and (probe.id in blamed or stray)]
                    self.budget.first_failure = self.protect_failure(detail, held + self.named_holdout(detail))
        self.blame_importers(staged, blamed)
        checked = None
        if check and blamed:
            began = time.monotonic()
            checked = self.type_check(answer, staged, table, rows)
            more = {identifier: detail for identifier, detail in (checked or {}).items() if identifier not in blamed}
            blamed.update(more)
            self.blame_importers(staged, blamed)
            with self.budget.lock:
                self.timing["builds"] += time.monotonic() - began
            if more:
                # Counts only: a line of standard error names no probe (R56).
                sys.stderr.write("conform: the type-check of the stage of build %d named %d more probes that do not compile\n" % (self.builds, len(more)))
        for probe in staged:
            if not probe.holdout and probe.id in blamed:
                detail = blamed[probe.id]
                blamed[probe.id] = self.protect_failure(detail, self.named_holdout(detail))
        return token, answer, blamed, stray, checked is not None

    def in_stage(self, path):
        return os.path.normpath(path).startswith(self.stage + os.sep)

    def stage_job(self, log):
        """Of the log of a failed build, the command line of the first frontend job that failed
        whose primary sources all lie in the stage, and the sources of the stage's module that
        it names (its file list, or the stage's sources among its arguments); None when the
        log holds no such job."""
        try:
            text = self.log_text(log)
        except Stop:
            text = None
        lines = [] if text is None else text.splitlines()
        for index, line in enumerate(lines[:-1]):
            if COLOR.sub("", line).strip() != FAILED_FRONTEND:
                continue
            try:
                argv = shlex.split(COLOR.sub("", lines[index + 1]))
            except ValueError:
                continue
            if len(argv) < 3 or not os.path.isabs(argv[0]) or argv[1] != "-frontend" or "-c" not in argv:
                continue
            primaries = [argv[at + 1] for at in range(len(argv) - 1) if argv[at] == "-primary-file"]
            if not primaries or not all(self.in_stage(path) for path in primaries):
                continue
            lists = [argv[at + 1] for at in range(len(argv) - 1) if argv[at] == "-filelist"]
            if lists:
                try:
                    sources = read_regular(lists[0], "the file list of the stage's module").decode("utf-8", "replace").splitlines()
                except ValueError:
                    return argv, None
            else:
                sources = [word for word in argv if word.endswith(".swift") and self.in_stage(word)]
            return argv, sorted(set(os.path.normpath(path) for path in sources))
        return None

    def typecheck_job(self):
        """The command line of a frontend job of the stage as it is (tools/build --typecheck-job),
        or None when it gives none."""
        arguments = ["--json", "--stage", self.kind, "--typecheck-job"]
        if self.slot is not None:
            arguments += ["--slot", str(self.slot)]
        status, out, err = self.tool(self.gateway + arguments, 4000, cwd=self.root)
        try:
            answer = strict_json(out, "the answer of tools/build")
            job = answer.get("job") if isinstance(answer, dict) else False
            if status != 0 or not isinstance(answer, dict) or "slot" not in answer or answer["slot"] != self.slot or answer.get("build") != self.kind \
                    or "job" not in answer or not (job is None or isinstance(job, list) and len(job) > 2 and all(isinstance(word, str) for word in job)):
                raise ValueError("tools/build did not answer with the job of the stage")
        except ValueError as error:
            raise Stop(FAILED, "%s (status %d): %s" % (error, status, one_line(err[-300:])))
        return job

    def check_first(self, staged, own, suspects):
        """Stages `staged` and the runner's own probes and type-checks those of `suspects`, among
        every source of the stage, as the failed build that would name them did: returns the
        diagnostics by probe and whether the type-check settles all of `suspects`. None when
        tools/build gives no job to check them with."""
        if self.slot is None and not self.base_ready:
            self.unstage()
            self.base_build()
            self.base_ready = True
        probes = sorted(staged + own, key=lambda probe: probe.id)
        _, table, rows = self.write_stage(probes)
        began = time.monotonic()
        primaries = sorted(os.path.join(self.stage, *probe.staged_parts()) for probe in staged if probe.id in suspects)
        with self.permit():
            job = self.typecheck_job()
            if job is None:
                return None
            sources = sorted(set(os.path.normpath(word) for word in job if word.endswith(".swift") and self.in_stage(word)))
            result = self.frontends_check(job, sources, primaries, probes, table, rows)
        with self.budget.lock:
            self.timing["builds"] += time.monotonic() - began
        if result is None:
            return None
        blamed, conclusive = result
        self.blame_importers(staged, blamed)
        for identifier, detail in blamed.items():
            # As a build says it: each error once, and of a probe with a missing import that alone.
            said = list(dict.fromkeys(detail.splitlines()))
            blamed[identifier] = "\n".join([line for line in said if NO_MODULE.search(line)] or said)
        for probe in staged:
            if not probe.holdout and probe.id in blamed:
                blamed[probe.id] = self.protect_failure(blamed[probe.id], self.named_holdout(blamed[probe.id]))
        return blamed, conclusive

    def type_check(self, answer, staged, table, rows):
        with self.permit():
            return self.checked(answer, staged, table, rows)

    def checked(self, answer, staged, table, rows):
        """The diagnostics by probe of a type-check of every source of the stage, which the
        failed build `answer` compiled. The build system stops every job of a build once one
        has failed, so a failed build names the probes of the jobs that failed first and not
        those of the jobs it stopped (README.md, "What a run does"). The type-check is the
        command line of a failed job of the stage's module, from the build's log, with its own
        outputs and primary sources taken away, given every source of the module as primary
        sources, a share to each of as many frontends at once as the build had CPUs (those
        tools/build gave the build of a slot, those asked for, or every one). None when the
        log holds no such job, so that no frontend ran; nothing when a frontend was
        ended. A share whose sources give an error in no file names nothing."""
        job = self.stage_job(answer.get("log"))
        if job is None:
            return None
        argv, sources = job
        missing = any(item["severity"] == "error" and NO_MODULE.fullmatch(item["message"]) for item in answer.get("diagnostics", []))
        result = self.frontends_check(argv, sources, sources, staged, table, rows, self.builds, missing)
        return None if result is None else result[0]

    def frontends_check(self, argv, sources, primaries, staged, table, rows, build=None, missing=False):
        """A type-check by the command line `argv` of a frontend job of the stage, of the sources
        `primaries` among `sources`, a share to each of several frontends: the diagnostics by
        probe and whether every source of `primaries` was checked, or None when `sources` are
        not those of `staged`. `build` is the number of the failed build the job is of, None for the type-check
        before a part's first build, and `missing` says that it found a module missing."""
        of = "before a part's first build" if build is None else "of build %d" % build
        expected = {os.path.join(self.stage, *probe.staged_parts()) for probe in staged} | {table}
        if sources is None or not expected <= set(sources):
            sys.stderr.write("conform: the %s does not compile the sources of this stage; no type-check follows it\n"
                             % ("job of the stage " + of if build is None else "failed job " + of))
            return None
        base, skip = [argv[0], "-frontend", "-typecheck"], False
        for word in argv[2:]:
            if skip:
                skip = False
            elif word in JOB_OPTIONS or OUTPUT_OPTION.match(word):
                skip = True
            elif word not in JOB_FLAGS and not (word.endswith(".swift") and self.in_stage(word)):
                base.append(word)
        work = self.own(self.kept_parts() + ("type-check",))
        for name in os.listdir(work):
            path = os.path.join(work, name)
            if os.path.isdir(path) and not os.path.islink(path):
                shutil.rmtree(path)
            else:
                os.unlink(path)
        every = os.path.join(work, "sources")
        self.replace(every, ("\n".join(sources) + "\n").encode())
        count = frontends(len(primaries), self.slot_cpus or self.cpus or len(os.sched_getaffinity(0)),
                          min(self.pool.held(), self.pool.builders) if self.pool is not None else 1)

        def command(name, share):
            mine = os.path.join(work, name)
            self.replace(mine, ("\n".join(share) + "\n").encode())
            return self.limiter + base + ["-diagnostic-style", "llvm", "-filelist", every, "-primary-filelist", mine]

        def was_ended(status, err):
            lines = [COLOR.sub("", line) for line in err.splitlines()]
            return status < 0 or status in (128 + 9, 128 + 15) or any(LIMIT_REACHED.match(line) or KILLED.search(line) for line in lines)

        def unplaced(status, err):
            return status == 1 and not any(item["severity"] == "error" for item in self.log_diagnostics(err))

        commands = [command("primary-%d" % index, primaries[index::count]) for index in range(count)]
        done = None
        # The compiler suppresses diagnostics after a fatal missing import, even while it spends
        # time type-checking the bodies. Resolve imports with the very same primary shares first
        # when the failed build saw that error, and require it in every answer before using them.
        if self.kind == "toolchain" and "-show-diagnostics-after-fatal" not in base and missing:
            action = len(self.limiter) + 2
            imports = self.tools_at_once([argv[:action] + ["-resolve-imports"] + argv[action + 1:] for argv in commands],
                                         TYPE_CHECK_TIMEOUT, cwd=self.root)

            def missing_import(status, err):
                if status != 1 or was_ended(status, err):
                    return False
                errors = [line for line in COLOR.sub("", err).splitlines() if SAYS_ERROR.search(line)]
                if len(errors) != 1:
                    return False
                match = DIAGNOSTIC.match(errors[0])
                return match is not None and match["severity"] == "error" and NO_MODULE.fullmatch(match["message"]) is not None

            if all(missing_import(*result) for result in imports):
                done = imports
        if done is None:
            done = self.tools_at_once(commands, TYPE_CHECK_TIMEOUT, cwd=self.root)
        # An error in no file is of the command line when the frontend gives one for a source that
        # compiles too, and else of the sources of its share, which the builds go on to search.
        refused = False
        if any(not was_ended(*answer) and unplaced(*answer) for answer in done):
            compiles = os.path.join(self.stage, *next(probe for probe in staged if probe.id == "%s/%s/ok" % (SELF_MODULE, SELF_AREA)).staged_parts())
            answer = self.tools_at_once([command("primary-own", [compiles])], TYPE_CHECK_TIMEOUT, cwd=self.root)[0]
            refused = not was_ended(*answer) and (answer[0] not in (0, 1) or unplaced(*answer))
        items, ended, silent = [], False, 0
        for index, (status, err) in enumerate(done):
            if was_ended(status, err):
                ended = True
                continue
            found = self.log_diagnostics(err)
            if unplaced(status, err) and not refused:
                silent += 1
            elif status not in (0, 1) or unplaced(status, err):
                said = os.path.join(*self.kept_parts(), "type-check", "said-%d.txt" % index)
                self.replace(os.path.join(self.root, said), err.encode("utf-8", "replace"))
                raise Stop(FAILED, "the type-check of the stage %s ended with status %d%s; what it said is in %s"
                           % (of if build is None else "after build %d" % build, status, "" if status != 1 else " and named no error in a file", said))
            items += found
        if silent:
            sys.stderr.write("conform: %d of the %d frontends of the type-check of the stage %s gave an error in no file; the builds find its source\n"
                             % (silent, count, of))
        if ended:
            sys.stderr.write("conform: a frontend of the type-check of the stage %s was ended; the build names what it named\n" % of)
            return {}, False
        blamed, stray = self.blame({"diagnostics": items}, staged, table, rows)
        return blamed, not silent and not stray

    def outside(self, own, answer, blamed, stray):
        """The stop for a build that fails with none of the tree's probes staged."""
        mine = sorted(probe.id for probe in own if probe.id in blamed)
        if mine:
            return Stop(FAILED, "the runner's own probes do not build:\n%s" % "\n".join(blamed[identifier] for identifier in mine))
        if answer.get("failure_output") and not any(item["severity"] == "error" for item in answer["diagnostics"]):
            output = answer["failure_output"]
            held = self.named_holdout(output)
            if held:
                return Stop(FAILED, self.protect_failure(output, held))
            return Stop(FAILED, "the build failed without an error tools/build could place; its log is %s\n%s" %
                        (one_line(str(answer.get("log"))), output))
        if stray:
            if answer.get("tail"):
                output = answer.get("failure_output") or self.failure_output(self.log_text(answer.get("log")), answer.get("log"))
                if output not in stray:
                    stray.append(output)
            output = "\n".join(stray[:20])
            return Stop(FAILED, "the build fails outside the probes, so no probe can be run:\n%s" %
                        self.protect_failure(output, self.named_holdout(output)))
        return Stop(FAILED, "the build failed without an error tools/build could place; its log is %s" % one_line(str(answer.get("log"))))

    def crashed_on(self, log, candidates):
        """The probes of `candidates` whose staged source the stack dump of a compiler that
        crashed names in what it was doing ("3.\tWhile type-checking ... at <file>:7:53")."""
        try:
            text = self.log_text(log)
        except Stop:
            text = None
        doing = "\n".join(line for line in (text or "").splitlines() if re.match(r"\s*\d+\.\s+While ", line))
        named = {os.path.normpath(path) for path in re.findall(r"/[^\s\":\[\]@()]+\.swift", doing)}
        return [probe for probe in candidates if os.path.join(self.stage, *probe.staged_parts()) in named]

    def culprit(self, candidates, own, stray, log=None):
        """The probe behind a failed build whose errors the compiler placed in no probe (a
        declaration that meets one outside its file, an error of the linker). The build without
        any probe of the tree must succeed, or the failure is not theirs and ends the run; the
        probe is then the last of the shortest run of `candidates` with which the build fails.
        When `log`, of the build of them all, names some as what the compiler crashed on, and
        the build of these alone fails, they are the candidates: two small builds, not a dozen.
        Returns the probe, what the build said of it, and whether that was placed in it."""
        self.why = "the search for the probe behind an error that names none"
        _, answer, blamed, bare, _ = self.attempt(own)
        if answer is not None:
            raise self.outside(own, answer, blamed, bare)
        blamed, suspects = {}, self.crashed_on(log, candidates)
        if suspects and len(suspects) < len(candidates):
            _, answer, placed, found, _ = self.attempt(suspects + own)
            if answer is not None:
                candidates, blamed, stray = suspects, placed, found
        builds, fails = 0, len(candidates)
        while fails - builds > 1:
            middle = (builds + fails) // 2
            _, answer, placed, found, _ = self.attempt(candidates[:middle] + own)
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
        output = "\n".join((list(blamed.values()) + stray)[:20])
        if not probe.holdout:
            output = self.protect_failure(output, self.named_holdout(output) + ([] if quotable else candidates[:fails]))
        return probe, "\n".join([detail, output]), False

    def build(self, probes, own, others=(), scope=None):
        """Stages the probes and builds the host, leaving out the probes that do not compile.
        Returns the stage's token and what the compiler said about each probe left out.
        `others` are the probes of the tree that this run does not build, and `scope` is the
        filter the probes built are the ones under (None: the build is of every probe)."""
        self.part_public_ids = {probe.id for probe in probes if not probe.holdout}
        own = list(own.values())
        package, reached = self.package_signatures(own)
        among = self.with_sources(package, probes)
        everyone = sorted(probes + list(others), key=lambda probe: probe.id)
        public_names = {probe.id.split("/")[-1].casefold() for probe in everyone if not probe.holdout}
        self.diagnostic_names = {}
        for probe in everyone:
            if probe.holdout:
                self.diagnostic_names.setdefault(probe.function.casefold(), []).append(probe)
                self.diagnostic_names.setdefault(probe.id.casefold(), []).append(probe)
                name = probe.id.split("/")[-1].casefold()
                if name not in public_names:
                    self.diagnostic_names.setdefault(name, []).append(probe)
        tree = self.with_sources(package, everyone)
        sources = self.with_sources("", everyone)

        def keys(probe):
            """The signatures of what a probe may be found not to compile on: its source and
            what it can reach of the package, for an error in the probe; the whole build, for
            an error elsewhere."""
            return self.with_sources(reached(probe), [probe]), whole_finding(among, probe.id)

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
            # A confirmation can stage a union of areas that no single filter describes.
            finding = found_under(alone, scope) if placed and not self.requested_areas else whole
            return found_also(earlier, finding, alone, whole, scope)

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
        # together in the next build. More than one batch of the compiler holds are staged
        # first from the first build on. The driver splits a module's sources into consecutive batches of
        # at most 25, and into no fewer batches than it has CPUs, so a stage of few sources
        # gets batches of one or two and a failed build names a few; a build of all fills
        # the batches, and the ones the compiler starts with hold the pending probes alone.
        trusted = {identifier: entry for identifier, entry in kept.items() if not still or identifier in doubted}
        excluded = {identifier: entry for identifier, entry in kept.items() if identifier not in trusted}
        # What a run of this or another worktree found not to compile with the source each
        # probe has now is tried as `pending` is, and the list of this worktree keeps none of it.
        shared = None if self.requested_areas else self.shared_record()
        known = shared.known() if shared is not None else {}
        hinted = {probe.id for probe in probes if probe.digest in known.get(probe.id, ()) and probe.id not in kept and probe.id not in pending}
        if hinted:
            sys.stderr.write("conform: %d probes that a run of this or another worktree found not to compile with the source they have now "
                             "are tried as the probes an earlier run left out are\n" % len(hinted))
        pending |= hinted
        if self.checks_first:
            # A whole-build finding still holds when this part's sources and package
            # match. Changes elsewhere do not make it a question for the frontend.
            for probe in probes:
                entry = trusted.get(probe.id)
                if entry is not None and keys(probe)[1] in entry[1].split(OR):
                    excluded[probe.id] = trusted.pop(probe.id)
        ahead = [probe for probe in probes if probe.id in pending]
        moved = self.first_from < len(ahead) < len(probes) - len(excluded)
        for probe in probes:
            probe.first = moved and probe.id in pending
        if moved:
            sys.stderr.write("conform: %d probes that an earlier run left out are staged first from the first build on\n" % len(ahead))
        # The stage only loses probes from one round to the next, so a type-check of it names
        # every probe whose error a later one could name, but for one that fails only once a
        # probe left out no longer declares what it uses; the builds find that one and every
        # error a type-check does not find. One type-check a build of a part, then.
        checked = False
        self.why = "the part's first build"
        suspects = set(trusted) | (pending - set(excluded))
        if suspects and self.checks_first:
            # One type-check of the probes in question decides what a failed build would name.
            staged = [probe for probe in probes if probe.id not in excluded]
            self.left_out = counts()
            named = self.check_first(staged, own, suspects)
            if named is not None:
                by_id = {probe.id: probe for probe in staged}
                # An error in the runner's own probes is the build's to report.
                blamed, conclusive = {identifier: detail for identifier, detail in named[0].items() if identifier in by_id}, named[1]
                excluded.update((identifier, (detail, found(by_id[identifier], True))) for identifier, detail in blamed.items())
                if shared is not None:
                    shared.note(self.root, {identifier: by_id[identifier].digest for identifier in blamed}, {})
                trusted = {} if conclusive else {identifier: entry for identifier, entry in trusted.items() if identifier not in blamed}
                pending -= set(excluded)
                if blamed:
                    keep(elsewhere | (pending - hinted))
                sys.stderr.write("conform: the type-check before a part's first build was of %d probes an earlier run left out and names %d%s\n"
                                 % (len(suspects), len(blamed), "" if conclusive else "; it does not settle the others"))
                sys.stderr.flush()
        while True:
            staged = [probe for probe in probes if probe.id not in excluded]
            self.left_out = counts()
            token, answer, blamed, stray, ran = self.attempt(staged + own, check=not checked)
            checked = checked or ran
            if answer is None:
                self.base_ready = True
                break
            if not staged or any(probe.id in blamed for probe in own):
                raise self.outside(own, answer, blamed, stray)
            if blamed:
                by_id = {probe.id: probe for probe in staged}
                excluded.update((identifier, (detail, found(by_id[identifier], True))) for identifier, detail in blamed.items())
                if shared is not None:
                    shared.note(self.root, {identifier: by_id[identifier].digest for identifier in blamed}, {})
            elif not trusted:
                probe, detail, placed = self.culprit(staged, own, stray, answer.get("log"))
                excluded[probe.id] = (detail, found(probe, placed))
            again = {identifier: entry for identifier, entry in trusted.items() if identifier not in excluded}
            excluded.update(again)
            trusted = {}
            pending -= set(excluded)
            keep(elsewhere | (pending - hinted))
            failed()
            self.why = "leaving out what build %d named" % self.builds
            if again:
                sys.stderr.write("conform: %d of them were not named by this build and stay left out as an earlier run found them, "
                                 "their sources and the package being as they were\n" % len(again))
            if blamed and pending and not moved:
                moved = True
                for probe in staged:
                    probe.first = probe.id in pending
                sys.stderr.write("conform: %d probes that an earlier run left out are staged first from here on\n" % len(pending))
            sys.stderr.flush()
        # The build succeeded with whatever of them was still staged.
        trusted = {}
        keep(elsewhere)
        if shared is not None:
            # What this build leaves out on an error in the probe, found by this run or kept from an earlier one, is in the record as well.
            by_id = {probe.id: probe for probe in probes}
            placed = {identifier: by_id[identifier].digest for identifier, (_, where) in excluded.items()
                      if any(one != keys(by_id[identifier])[1] for one in where.split(OR))}
            shared.note(self.root, placed, {probe.id: probe.digest for probe in staged})
        excluded = {identifier: detail for identifier, (detail, _) in excluded.items()}
        try:
            mode = os.stat(self.host).st_mode
        except OSError:
            mode = 0
        if not stat.S_ISREG(mode) or not os.access(self.host, os.X_OK):
            raise Stop(FAILED, "the build succeeded and left no host at %s" % os.path.relpath(self.host, self.root))
        return token, excluded

    # ---- running ----

    def clock_of(self, probe):
        """The NASHI_CLOCK of a host that runs `probe`, or None for the machine's clock
        (README.md, "The clock of a probe")."""
        area = probe.id.rsplit("/", 1)[0]
        return None if area in MACHINE_CLOCK else self.probe_clock

    def host_environment(self, timezone):
        environment = {key: value for key, value in os.environ.items()
                       if not key.startswith("LC_") and key not in ("LANG", "LANGUAGE", "NASHI_CLOCK")}
        environment.update(TZ=timezone, LANG="C", LC_ALL="C", SWIFT_BACKTRACE="enable=no")
        fonts = os.path.join(self.root, "conformance", "fonts")
        environment["NASHI_SYSTEM_FONT_REGULAR"] = os.path.join(fonts, "LiberationSans-Regular.ttf")
        environment["NASHI_SYSTEM_FONT_BOLD"] = os.path.join(fonts, "LiberationSans-Bold.ttf")
        environment["NASHI_SYSTEM_FONT_JAPANESE_REGULAR"] = os.path.join(fonts, "BIZUDGothic-Regular.ttf")
        environment["NASHI_SYSTEM_FONT_JAPANESE_BOLD"] = os.path.join(fonts, "BIZUDGothic-Bold.ttf")
        # The oracle app has these from its launch (`UIAppFonts` in oracle/OracleHost/run.py).
        environment[HOST_FONTS] = os.pathsep.join(TEST_FONTS)
        # The italic faces of the same release lie with the bundled defaults (ADR-0271).
        bundled = os.path.join(self.root, "ThirdParty", "liberation-fonts")
        environment["NASHI_SYSTEM_FONT_ITALIC"] = os.path.join(bundled, "LiberationSans-Italic.ttf")
        environment["NASHI_SYSTEM_FONT_BOLD_ITALIC"] = os.path.join(bundled, "LiberationSans-BoldItalic.ttf")
        environment["NASHI_NAMED_FONT_MARU_GOTHIC"] = os.path.join(self.root, "ThirdParty", "m-plus-rounded-1c",
                                                                   "MPLUSRounded1c-Regular.ttf")
        environment.pop(DETERMINISTIC_HASHING, None)
        if self.pinned_hashing:
            environment[DETERMINISTIC_HASHING] = "1"
        return environment

    @staticmethod
    def start_host(command, **options):
        """The host's process. The system may refuse to start one for a moment; nothing of a
        probe has run then, so it is asked again, HOST_STARTS times in all."""
        for attempt in range(1, HOST_STARTS + 1):
            try:
                return subprocess.Popen(command, **options)
            except OSError:
                if attempt == HOST_STARTS:
                    raise
                time.sleep(attempt)

    def host_process(self, parts, token, timeout, timezone, classes, batch):
        """Launches the host once with a plan for `batch`, kept in a new directory below
        `parts`. Returns that directory, the host's exit status, whether it had to be killed,
        and the end of what it printed."""
        if self.pool is not None:
            self.pool.check()
        directory = os.path.join(self.root, *parts, "%d" % self.budget.launch())
        for name in ("out", "cwd"):
            os.makedirs(os.path.join(directory, name))
        plan = ["plan %d" % PLAN_VERSION, "stage %s" % token, "timeout_ms %d" % max(1, round(timeout * 1000)), "timezone %s" % timezone]
        plan += ["class %s" % name for name in classes] + ["probe %s %s" % (probe.id, probe.digest) for probe in batch]
        self.replace(os.path.join(directory, "plan.txt"), ("\n".join(plan) + "\n").encode())
        log_path = os.path.join(directory, "log.txt")
        environment = self.host_environment(timezone)
        clock = self.clock_of(batch[0])
        if clock is not None:
            environment["NASHI_CLOCK"] = clock
        used = [0.0]
        with contextlib.nullcontext() if self.slot is None else self.pool.place():
            status, killed, seconds = self.run_host(directory, log_path, timeout, environment, used)
        if self.record is not None:
            self.record.launch(seconds, used[0])
        with open(log_path, "rb") as f:
            f.seek(max(0, os.path.getsize(log_path) - MAX_LOG))
            log = f.read().decode("utf-8", "replace")
        return directory, status, killed, log

    def run_host(self, directory, log_path, timeout, environment, used):
        """The host's process for the plan in `directory`: its exit status, whether it had to be
        killed, and the seconds it took."""
        killed, began = False, time.monotonic()
        try:
            with open(log_path, "wb") as log:
                process = self.start_host(self.limiter + [self.host, os.path.join(directory, "plan.txt"), os.path.join(directory, "out")],
                                           stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT, cwd=os.path.join(directory, "cwd"),
                                           env=environment, start_new_session=True, preexec_fn=no_core if self.pool is None else None)
                if self.pool is not None:
                    try:
                        self.pool.started(process)
                    except Cancelled:
                        process.wait()
                        raise
                try:
                    killed = not self.wait_for_host(process, os.path.join(directory, "out", "journal.txt"), timeout, used)
                finally:
                    # Whatever the probes left running goes with the host.
                    try:
                        os.killpg(process.pid, signal.SIGKILL)
                    except OSError:
                        pass
                    status = process.wait()
                    if self.pool is not None:
                        self.pool.ended(process)
                        # A host the pool killed says nothing of the probes.
                        self.pool.check()
        except OSError as error:
            raise Stop(FAILED, "the host cannot be launched (%s: %s)" % (type(error).__name__, error.strerror))
        return status, killed, time.monotonic() - began

    def probe_bound(self, timeout):
        """The wall-clock time a probe of this limit may take: the self-check's limit is longer
        than the bound, and the host ends no probe before its limit."""
        return max(self.wall_bound, timeout)

    def wait_for_host(self, process, journal, timeout, used=None):
        """Waits for the host to end, for as long as its journal goes on growing: False when
        nothing was added to it for the wall-clock bound of a probe and the launch allowance."""
        size, since = None, time.monotonic()
        while True:
            try:
                process.wait(min(0.1, self.launch_allowance))
                return True
            except subprocess.TimeoutExpired:
                pass
            # The last sample of a host that goes on is what it used, less at most one wait.
            if used is not None:
                used[0] = max(used[0], parttimes.process_cpu(process.pid))
            try:
                now = os.lstat(journal).st_size
            except FileNotFoundError:
                now = None
            if now != size:
                size, since = now, time.monotonic()
            elif time.monotonic() - since > self.probe_bound(timeout) + self.launch_allowance:
                return False

    def timeout_detail(self, timeout, counted, waiting):
        """What the host's line `timeout` says, in words. `counted` and `waiting` are its
        milliseconds."""
        passed = "the probe ran longer than %g seconds" % timeout if counted >= round(timeout * 1000) \
            else "the probe passed the wall-clock bound of %g seconds" % self.probe_bound(timeout)
        return "%s: %.3f seconds counted, %.3f seconds more waiting for a processor" % (passed, counted / 1000, waiting / 1000)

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
        settled, current, counted, ended = 0, None, None, False
        for event in events:
            expected = batch[settled] if settled < len(batch) else None
            words = 4 if event[0] in ("timeout", "time") else 2
            if ended or (event != ("end",) and (len(event) != words or expected is None or event[1] != expected.id
                                                or not all(TIME.match(word) for word in event[2:]))):
                raise misfit
            if event == ("end",):
                if current is not None or expected is not None or status != 0:
                    raise misfit
                ended = True
            elif event[0] == "start" and current is None:
                current, counted = expected, None
            elif event[0] == "time" and current is not None and counted is None:
                counted = int(event[2])
            elif event[0] == "done" and current is not None:
                try:
                    document = read_regular(os.path.join(directory, "out", "%d.json" % settled), "the document")
                    check_document(document, current)
                except ValueError as error:
                    raise Stop(FAILED, "the host wrote for %s something that is not its result document: %s" % (current.shown(), error))
                current.settle("ok", document=document, counted=counted)
                current, settled = None, settled + 1
            elif event[0] == "timeout" and current is not None and status == HOST_TIMEOUT:
                current.settle("timeout", self.timeout_detail(timeout, int(event[2]), int(event[3])), counted=int(event[2]))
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
                current.settle("timeout", "the host added nothing to its journal for %g seconds and was killed; it says no "
                               "counted or waiting time" % (self.probe_bound(timeout) + self.launch_allowance))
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
            # One process has one clock: a launch ends where the next probe has the other.
            clock = self.clock_of(remaining[0])
            batch = list(itertools.takewhile(lambda probe: self.clock_of(probe) == clock, remaining[:PLAN_PROBES]))
            remaining = remaining[self.launch_once(batch, token, timeout, timezone, classes,
                                                   parts or self.sealed_parts + ("launch",), strict):]

    def launch_divided(self, probes, token, timeout, timezone, classes):
        """`launch`, in `hosts` hosts at once when there are more than one: the probes, in order,
        in pieces that each host takes one after another. Every probe runs once, in a host
        that has run no more probes before it than in one launch of them all."""
        if self.hosts <= 1 or len(probes) < 2:
            return self.launch(probes, token, timeout, timezone, classes)
        size = math.ceil(len(probes) / (self.hosts * PIECES_PER_HOST))
        pieces = queue.Queue()
        for at in range(0, len(probes), size):
            pieces.put(probes[at:at + size])
        failures = []

        def work():
            while not failures:
                try:
                    piece = pieces.get_nowait()
                except queue.Empty:
                    return
                try:
                    self.launch(piece, token, timeout, timezone, classes)
                except BaseException as error:
                    failures.append(error)

        others = [threading.Thread(target=work, daemon=True) for _ in range(min(self.hosts, pieces.qsize()) - 1)]
        for other in others:
            other.start()
        work()
        for other in others:
            other.join()
        if failures:
            # A host that was stopped for another's failure says nothing of its own.
            raise next((error for error in failures if not isinstance(error, Cancelled)), failures[0])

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
            raise Stop(FAILED, "a test of the judges asked for a build through tools/build (%s is set); a test gives the runner a "
                               "stand-in for tools/build, and the probes of the repository are built and run by the check itself" % SELFTEST)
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
                return Session(results, lock, left_out, self.repeated_results(), self.times,
                               self.unavailable, self.optional_record)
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
                 "%s=%s" % (DETERMINISTIC_HASHING, "1" if self.pinned_hashing else "unset"),
                 "NASHI_BUILD_KIND=%s" % os.environ.get("NASHI_BUILD_KIND", ""),
                 json.dumps(self.unavailable, sort_keys=True)) + tuple(classes)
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
        # Counts only: a line of standard error names no probe (R56).
        sys.stderr.write("conform: %d probes are more than one build holds (%d); they are built in %d parts\n" % (len(built), most, len(parts)))
        sys.stderr.flush()
        return parts

    # ---- the parts at once ----

    def slot_paths(self, slot):
        """The stage of a slot below the root, and the host its build makes."""
        home = STAGES + ("%d" % slot,)
        return home + SLOT_STAGE[self.kind], os.path.join(self.root, *(home + SLOT_HOST[self.kind]))

    def base_build(self):
        """Prepare the worktree's package and Nashi target with its stages empty.
        If this build fails, the failure is outside the probes (README.md, "At once")."""
        answer = self.request_build(counted=False)
        if answer is not None:
            blamed, stray = self.blame(answer, [], None, [])
            raise self.outside([], answer, blamed, stray)

    def part_runner(self, index, slot):
        """The runner of part `index` of this run, in `slot`: this runner's own, with the stage,
        the host, the build and what it keeps of its own of that part and slot."""
        part = copy.copy(self)
        part.stage_parts, part.host = self.slot_paths(slot)
        part.stage = os.path.join(self.root, *part.stage_parts)
        part.slot, part.slot_cpus, part.cpus, part.environment = slot, None, None, None
        part.part_started, part.part_builds, part.left_out = None, 0, (0, 0)
        part.area_parts = self.sealed_parts + ("parts", "%d" % index)
        # What is wrong with the list as it was is said once, when it is read for `normalized`.
        part.quiet_list = True
        part.merger = lambda cache: self.merge_list(index, cache)
        signatures = self.signatures
        part.package_signatures = lambda own: signatures
        return part

    def normalized(self, probes, signatures, parts):
        """What a run of parts one after another holds in excluded.json, for the probes of every
        part but the first, when the first part begins its builds: the list as it was, read as
        a build of none of them reads it (README.md, "At once")."""
        package, reached = signatures
        everyone = sorted(probes, key=lambda probe: probe.id)
        tree, sources = self.with_sources(package, everyone), self.with_sources("", everyone)
        part_signatures = {}
        for _, part in parts:
            among = self.with_sources(package, part)
            part_signatures.update((probe.id, among) for probe in part)

        def keys(probe):
            among = part_signatures.get(probe.id)
            whole = None if among is None else whole_finding(among, probe.id)
            return self.with_sources(reached(probe), [probe]), whole

        _, unchanged, _, carried, elsewhere, doubted, same_probes = self.earlier_run(
            tree, sources, keys, [], everyone)
        unsettled = set(carried) if not (unchanged or same_probes) else set(carried) & doubted
        return {"cache": CACHE_VERSION, "signature": tree, "sources": sources, "probes": {identifier: detail for identifier, (detail, _) in carried.items()},
                "found": {identifier: found for identifier, (_, found) in carried.items()}, "earlier": sorted(elsewhere), "carried": sorted(unsettled)}

    def merge_list(self, index, cache):
        """excluded.json of a run at once: of the probes of each part, what that part's runner
        last kept of them, and of every other probe what `normalized` holds, as a run of the
        parts one after another leaves it."""
        with self.budget.lock:
            self.lists[index] = cache
            kept = {"probes": {}, "found": {}, "earlier": [], "carried": []}
            for number, held in [(None, self.normal)] + sorted(self.lists.items()):
                mine = lambda identifier: self.owners.get(identifier) == number
                if number is None:
                    mine = lambda identifier: self.owners.get(identifier) not in self.lists
                for identifier in held["probes"]:
                    if mine(identifier):
                        kept["probes"][identifier], kept["found"][identifier] = held["probes"][identifier], held["found"][identifier]
                kept["earlier"] += [identifier for identifier in held["earlier"] if mine(identifier)]
                kept["carried"] += [identifier for identifier in held["carried"] if mine(identifier)]
            merged = {"cache": CACHE_VERSION, "signature": self.normal["signature"], "sources": self.normal["sources"], "probes": kept["probes"],
                      "found": kept["found"], "earlier": sorted(set(kept["earlier"])), "carried": sorted(set(kept["carried"]) & set(kept["probes"]))}
            self.replace(os.path.join(self.sealed, self.list_name), list_bytes(merged))

    def longest_first(self, parts):
        """The order in which a run at once takes its parts, so that none that takes long begins
        when the others are done: the parts no earlier run timed, by their probes, and then the
        others by their time (README.md, "At once")."""
        shared = self.shared_record()
        seconds = {} if shared is None else shared.times()
        return sorted(range(len(parts)), key=lambda index: (-seconds.get(parts[index][0], math.inf), -len(parts[index][1])))

    def hosts_of(self, parts):
        """By part, how many hosts run its probes: more than one for a part whose time by an
        earlier run is more than LONG_PART of that run's (README.md, "At once")."""
        shared = self.shared_record()
        if shared is None:
            return [1] * len(parts)
        times, longest = shared.times(), shared.phase() * LONG_PART
        return [1 if longest <= 0 else max(1, min(self.pool.size, len(part), math.ceil(times.get(area, 0) / longest))) for area, part in parts]

    def at_once_parts(self, parts, own, probes, part_of):
        """Builds, self-checks and runs the parts at once, each in a slot of the pool with a
        runner of its own (README.md, "At once"), and returns what `part_of` returned for each,
        in the order of the parts. A part that stops stops the others; the stop of the first
        part, in their order, that did not stop for another's is the run's."""
        pool = self.pool
        if pool is None:
            pool = self.pool = Pool(self.root)
        pool.enter()
        try:
            # The builds of stages go by the build of the worktree; nothing of a run is staged there meanwhile.
            self.unstage()
            pool.base(self)
            self.signatures = self.package_signatures(list(own.values()))
            owners = {probe.id: index for index, (_, part) in enumerate(parts) for probe in part}
            self.owners, self.lists = owners, {}
            self.normal = self.normalized(probes, self.signatures, parts if self.checks_first else ())
            first = None
            if os.path.lexists(self.list_path()):
                try:
                    first = read_regular(self.list_path(), "the list of probes that do not build")
                except ValueError:
                    first = None
            self.empty(self.sealed_parts + ("parts",))
            for index in range(len(parts)):
                directory = self.own(self.sealed_parts + ("parts", "%d" % index))
                data = list_bytes(self.normal) if index > 0 else first
                if data is not None:
                    self.replace(os.path.join(directory, self.list_name), data)
            done, stops = [None] * len(parts), [None] * len(parts)
            hosts = self.hosts_of(parts)
            if max(hosts, default=1) > 1:
                sys.stderr.write("conform: %d part%s took more than a third of an earlier run; each runs its probes in several hosts at once, %s\n"
                                 % (sum(one > 1 for one in hosts), "" if sum(one > 1 for one in hosts) == 1 else "s",
                                    ", ".join("%s in %d" % (parts[index][0], one) for index, one in enumerate(hosts) if one > 1)))
            order = queue.Queue()
            for index in self.longest_first(parts):
                order.put(index)

            def work():
                while not pool.cancelled.is_set():
                    try:
                        index = order.get_nowait()
                    except queue.Empty:
                        return
                    try:
                        slot, lock = pool.take()
                    except Stop as stop:
                        stops[index] = stop
                        pool.cancel()
                        return
                    try:
                        area, part = parts[index]
                        runner = self.part_runner(index, slot)
                        runner.hosts = hosts[index]
                        done[index] = part_of(runner, area, part, self.own_probes())
                    except Stop as stop:
                        stops[index] = stop
                        pool.cancel()
                    except BaseException as error:
                        # The traceback may quote the path of a holdout probe: it is kept below the sealed directory (R56).
                        kept = self.sealed_parts + ("parts", "%d" % index, "failure.txt")
                        try:
                            self.replace(os.path.join(self.root, *kept), traceback.format_exc().encode("utf-8", "replace"))
                        except OSError:
                            pass
                        stops[index] = Stop(FAILED, "a part of the run failed in the runner itself (%s); the traceback is in %s" % (type(error).__name__, "/".join(kept)))
                        pool.cancel()
                    finally:
                        try:
                            self.part_runner(index, slot).unstage()
                        finally:
                            pool.give(slot, lock)

            workers = [threading.Thread(target=work, daemon=True) for _ in range(min(pool.size, len(parts)))]
            for worker in workers:
                worker.start()
            try:
                for worker in workers:
                    while worker.is_alive():
                        worker.join(0.2)
            except BaseException:
                pool.cancel()
                for worker in workers:
                    worker.join(60)
                raise
            if any(stop is not None for stop in stops):
                raise first_stop(stops)
            # A part no worker took was left for a cancel of the pool from outside this run.
            if any(result is None for result in done):
                raise Cancelled()
            return done
        finally:
            pool.leave()

    def repeated_results(self):
        return tuple(os.path.join(self.results, "run-%d" % number) for number in range(2, self.repetitions + 1))

    def requested(self, probe):
        return not self.requested_areas or "/".join(probe.id.split("/")[:2]) in self.requested_areas

    def forget_other_kind(self):
        """Empties the results and forgets the session's run when a run of the other kind of
        build left them, and says whether it did. The runners of both builds of one run judge one
        directory of results, beside which its kind is kept; a tree without that record holds
        results of a full run. Two runners must not be in here at once (tools/conform)."""
        marker = os.path.join(os.path.dirname(self.results), "results-kind")
        kept = "full"
        if os.path.lexists(marker):
            try:
                kept = read_regular(marker, "the record of the kind of the results").decode("utf-8", "replace")
            except ValueError as error:
                raise Stop(FAILED, str(error))
        if kept == self.build_kind:
            return False
        for path in (self.results, self.public_results):
            self.empty(tuple(os.path.relpath(path, self.root).split(os.sep)))
        self.forget_session()
        self.replace(marker, self.build_kind.encode())
        return True

    def unavailable_areas(self, prefix, modules):
        self.optional_record = None
        if not any((not self.requested_areas or area in self.requested_areas)
                   and (modules is not None or matches(area, prefix) or matches(prefix or area, area))
                   for area in self.optional_areas):
            return {}
        # Determine availability before staging any probe. Parallel stages all use this base.
        self.unstage()
        if self.at_once and self.pool is None:
            self.pool = Pool(self.root)
        if self.pool is None:
            self.base_build()
        else:
            self.pool.base(self)
        self.optional_record = self.read_optional_record()
        return {area: library for area, library in self.optional_areas.items() if not self.optional_record[library]}

    def read_optional_record(self):
        path = os.path.join(self.root, ".build", "nashi-target", "frameworks", optional_libraries.RECORD)
        try:
            return optional_libraries.read(path)
        except ValueError as error:
            raise Stop(FAILED, str(error)) from error

    def settle(self, prefix, kinds, timeout, modules=None):
        """The run itself, under the lock. Returns the directory of the results to judge and
        the ids of the probes the build left out."""
        self.own(self.sealed_parts)
        self.own(self.sealed_parts + ("results",))
        self.own(self.work_parts + ("results",))
        self.forget_other_kind()
        # Shared with the copies that run parts.
        self.times = {}
        session = os.environ.get(SESSION) or None
        if session is not None and not SESSION_NAME.match(session):
            raise Stop(UNUSABLE, "%s names no session: it is 16 to 64 lowercase hexadecimal digits" % SESSION)
        if session is None:
            self.forget_session()
            self.empty(self.sealed_parts + ("launch",))
            self.empty(self.work_parts + ("self-check",))
        repetitions = self.repeated_results()
        if repetitions and session is not None:
            raise Stop(UNUSABLE, "repeated observations require a fresh runner session")
        for base in repetitions:
            self.own(tuple(os.path.relpath(base, self.root).split(os.sep)))
        timezone = self.pin()
        classes = self.public_classes()
        probes = self.discover()
        self.unavailable = self.unavailable_areas(prefix, modules)
        own = self.own_probes()
        selected = [probe for probe in probes if self.requested(probe) and matches(probe.id, prefix) and (HOLDOUT if probe.holdout else PUBLIC) in kinds
                    and (modules is None or module_of(probe.id) in modules)]

        def available(probe):
            return probe.id.rsplit("/", 1)[0] not in self.unavailable

        if session is not None:
            key = self.session_key(probes, own, kinds, timeout, timezone, classes)
            left_out = self.earlier_session(session, key, prefix, modules, [probe for probe in selected if available(probe)])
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
            for base in self.bases(probe) + repetitions:
                path = self.result_path(base, probe, create=False)
                if path is not None:
                    os.unlink(path)
        selected = [probe for probe in selected if available(probe)]
        # A run that judges no holdout probe hands none to the build, and a run under a filter
        # hands it the probes under the filter: a probe is one file that needs no other probe.
        # With modules the build is of every probe (README.md, "Modules").
        scope = prefix if modules is None else None
        built = [probe for probe in probes if available(probe) and self.requested(probe) and (not probe.holdout or HOLDOUT in kinds) and matches(probe.id, scope)]
        chosen = {probe.id for probe in selected}
        parts = self.parts(built, scope)
        self.parts_probes, self.parts_left_out = len(built), 0
        self.base_ready = self.optional_record is not None
        excluded = {}
        began = time.monotonic()
        self.whole_phase = False
        records, order_of = [], {id(part): number for number, (_, part) in enumerate(parts)}
        whole = []

        def part_of(runner, area, part, own):
            """Builds, self-checks and runs one part with `runner`. Returns what its build left
            out and the probes of other modules it writes the documents of too."""
            taken = {probe.id for probe in part}
            number = order_of[id(part)]
            runner.record = parttimes.Part(runner.kind, number, area, sum(not probe.holdout for probe in part), time.monotonic())
            records.append(runner.record)
            runner.begin_part()
            token, left = runner.build(part, own, [probe for probe in probes if probe.id not in taken], area)
            if self.optional_record is not None and self.read_optional_record() != self.optional_record:
                raise Stop(FAILED, "optional library availability changed between builds")
            with self.budget.lock:
                self.parts_left_out += len(left)
            ran = time.monotonic()
            runner.self_check(own, token, timezone)
            mine, more = [probe for probe in selected if probe.id in taken], []
            if modules is not None:
                # A change in one module's probes can stop a probe of another module in the
                # same build from compiling: what the build says of those is written too, in
                # place of whatever an earlier run left for them.
                more = [probe for probe in part if probe.id in left and probe.id not in chosen and matches(probe.id, prefix)]
                mine += more
            repeated = []
            for base in (None,) + repetitions:
                attempt = mine if base is None else [copy.copy(probe) for probe in mine]
                for probe in attempt:
                    probe.settle(None)
                    if probe.id in left:
                        probe.settle("build_error", left[probe.id])
                runner.launch_divided([probe for probe in attempt if probe.status is None], token, timeout, timezone, classes)
                if base is not None:
                    repeated.append((base, attempt))
                else:
                    self.times.update({(probe.holdout, probe.id): probe.counted for probe in attempt})
            runner.record.ended = time.monotonic()
            if at_once or self.real_build:
                sys.stderr.write("".join(line + "\n" for line in [parttimes.line(runner.record, origin)] + parttimes.build_lines(runner.record)))
                sys.stderr.flush()
            # The time of a part that ran only some of its probes says nothing of the next run.
            if len(mine) == len(part):
                whole.append(runner.record)
            runner.record = None
            with self.budget.lock:
                self.timing["runs"] += time.monotonic() - ran
            return left, more, repeated

        # A run of one part has nothing to run beside it, unless it shares a pool with the run of
        # the other build (tools/conform), whose builds must not meet the worktree's stages.
        at_once = self.at_once and (len(parts) > 1 or self.pool is not None)
        origin = self.pool.origin if self.pool is not None else began
        if at_once:
            done = self.at_once_parts(parts, own, probes, part_of)
            shared = None if self.requested_areas else self.shared_record()
            if shared is not None:
                complete = prefix is None and modules is None and not self.unavailable and {PUBLIC, HOLDOUT} <= set(kinds)
                self.whole_phase = complete and len(whole) == len(records)
                shared.keep_times(
                    {record.scope: record.build_seconds + record.host_seconds for record in whole if record.scope}
                    if prefix is None else {},
                    time.monotonic() - origin if self.whole_phase and getattr(self, "other", None) is None else None,
                )
        else:
            done = [part_of(self, area, part, own) for area, part in parts]
        for left, more, _ in done:
            excluded.update(left)
            selected += more
        # Counts and seconds only: a line of standard error names no probe (R56).
        if at_once or self.real_build:
            sys.stderr.write("conform: %d part%s built and run %s in %d seconds: %d builds of %d seconds%s, self-checks and launches of %d seconds%s\n"
                         % (len(parts), "" if len(parts) == 1 else "s", "at most %d at once" % self.pool.size if at_once else "one after another",
                            time.monotonic() - began, self.builds, self.timing["builds"], "" if not (at_once or self.timing["base"]) else
                            " after the build of the worktree of %d seconds" % self.timing["base"], self.timing["runs"],
                            ", summed over the parts" if at_once else ""))
            if records:
                sys.stderr.write(parttimes.summary(records, origin, time.monotonic(), len(os.sched_getaffinity(0))) + "\n")
            sys.stderr.flush()
        # Written when every part is settled: a run that stops leaves no result.
        for probe in selected:
            for base in self.bases(probe):
                self.replace(self.result_path(base, probe, create=True), probe.result_document())
        for _, _, repeated in done:
            for base, attempt in repeated:
                for probe in attempt:
                    self.replace(self.result_path(base, probe, create=True), probe.result_document())
        if session is not None:
            kept = {"format": SESSION_FORMAT, "session": session, "key": key, "prefix": prefix, "modules": None if modules is None else sorted(modules),
                    "left_out": sorted(excluded)}
            self.replace(self.session_file(), (json.dumps(kept, indent=1, sort_keys=True) + "\n").encode("utf-8", "replace"))
        return self.results, set(excluded)
