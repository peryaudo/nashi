# SPDX-License-Identifier: Apache-2.0
"""Tests of the Linux probe runner (runner.py) against stand-ins for tools/build's gateway
and for the built host. The real tools/gen-registry writes the tables, and the comparator's
judge reads the results, so both contracts are exercised from the runner's side. The real host
is checked by the runner itself in every run (README.md, "Self-check").

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import fcntl
import io
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import resource
import shutil
import stat
import subprocess
import sys
import tempfile
import textwrap
import time
import tracemalloc
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, "tools", "comparator"))
import judge  # noqa: E402
import runner  # noqa: E402

HELD = "holdout"
SECRET = "withheld_name"
# The record of a tree (tools/comparator/README.md, "Modes"): a plain run leaves all three as they
# are where git tracks any one of them.
RECORD = ("conformance/STATUS.json", "conformance/PASSING.txt", "conformance/goldens/_%s/PASSING.txt" % HELD)
KEPT = ("conform: STATUS.json and the lists of passing probes are tracked here and were left as they are; "
        "tools/nightly records them on main\n")

# Stands in for tools/build --json. It "compiles" the stage by reading it: a staged
# source that holds DOES_NOT_COMPILE gets an error, one that holds ROW_ERROR gets an error in its
# row of the table, one that holds UNPLACED an error in the host's source, one that holds
# LINKS_BADLY a failure with no diagnostic, and a successful build writes a host that behaves as
# each source says in a line `// behave: <word>`. Files directly in the stage are git's, not probes.
# In the mode `first-error` it stops as the compiler does, at the first source with an error, and
# names no other; `first-error until <n>` gives no answer from its call n + 1 on. A staged source
# that holds NEEDS_API compiles only while Sources/Api.swift exists, and one that holds
# NEEDS_DECLARATION only while another staged source holds PROVIDES_IT; one that holds
# `NEEDS_FILE <path>` compiles only while that file of the tree exists. In the mode `waves <n>` it
# compiles as the compiler was seen to: the sources in the order of their paths, n at a time,
# stopping after the first n that hold an error and naming the errors of those n and of no other;
# `waves <n> frontend` also ends the log of a failed build as swift-build does, with the command line
# of the failed job (test_settles.py); `waves <n> frontend bare` with that of a job of few primary
# sources, which has no file list and no file map but the sources and an output of each kind for
# each primary source among its arguments, as the Swift driver writes it (FrontendJobHelpers.swift).
# In the mode `batches <cpus> <jobs>` it compiles as the Swift driver splits a module and as the
# build runs the parts: the sources in the order of their paths, in max(cpus, ceil(sources / 25))
# batches of consecutive sources, the first ones one source larger where they do not come out
# even (swift-driver's batch partitions), `jobs` batches at a time, stopping after the first of
# those rounds that holds an error and naming the errors of its batches and of no other.
GATEWAY = r'''#!/usr/bin/env python3
import json, os, re, sys
root = os.getcwd()
stage = os.path.join(root, "conformance", "ProbeKit", "Linux", "Stage")
sealed = os.path.join(stage, "conformance", "holdout")
mode = open(os.path.join(root, "gateway.mode")).read().strip() if os.path.exists(os.path.join(root, "gateway.mode")) else ""
files = []
for base, _, names in os.walk(stage):
    files += [os.path.join(base, name) for name in names]
with open(os.path.join(root, "gateway.calls"), "a") as f:
    f.write(json.dumps(sorted(os.path.relpath(path, stage) for path in files)) + "\n")
if sys.argv[1:] != ["--json"]:
    sys.exit(9)
if mode == "no-answer":
    sys.exit(4)
if mode == "garbage":
    print("not json")
    sys.exit(0)
table = os.path.join(sealed, "RegisteredProbes.swift")
rows = open(table).read().splitlines()
diagnostics, behaviors, silent, sources = [], {}, mode == "silent-failure", {}
aborts, crashed = False, None
provided = any("PROVIDES_IT" in open(path).read() for path in files if path.endswith(".swift"))
if mode == "terminate":
    import signal
    os.kill(os.getppid(), signal.SIGTERM)
for path in sorted(files):
    if path == table or not path.endswith(".swift") or os.path.basename(path) == "Staged.swift" or os.path.dirname(path) == stage:
        continue
    text = open(path).read()
    relative = os.path.relpath(path, root)
    function = re.search(r"func (probe_\w+)", text).group(1)
    row = [index for index, line in enumerate(rows) if "run: %s)" % function in line]
    absent = re.search(r"^(?:@preconcurrency )?import (?:func |struct )?(Absent\w*)(?:\.\w+)?$", text, re.M)
    if absent and "#if" not in text:
        line = text.count("\n", 0, absent.start()) + 1
        diagnostics.append({"file": relative, "line": line, "column": absent.start(1) - absent.start() + 1, "severity": "error", "message": "no such module '%s'" % absent.group(1)})
    if "WARNS" in text:
        diagnostics.append({"file": relative, "line": 1, "column": 1, "severity": "warning", "message": "unused"})
    if "UNPLACED" in text:
        diagnostics.append({"file": "conformance/ProbeKit/Linux/Host/main.swift", "line": 23, "column": 8, "severity": "error",
                            "message": "invalid redeclaration of '%s'" % re.search(r"UNPLACED (\w+)", text).group(1)})
    crash = re.search(r"CRASHES_ON (\w+)(?: WITH (\w+))?", text)
    if crash and (crash.group(2) is None or any(os.path.basename(other) == "probe_Mod_Area_%s.swift" % crash.group(2) for other in files)):
        silent, crashed = True, crashed or os.path.join(os.path.dirname(path), "probe_Mod_Area_%s.swift" % crash.group(1))
    if "LINKS_BADLY" in text or "COMPILER_ABORT" in text:
        silent = True
        aborts |= "COMPILER_ABORT" in text
    sources[relative] = True
    if mode == "public-names-held" and "DOES_NOT_COMPILE" in text:
        held_source = next(other for other in files if os.path.basename(other).startswith(("held_", "again_")))
        held_function = re.search(r"func (probe_\w+)", open(held_source).read()).group(1)
        held_id = next(re.search(r'id: "([^"]+)"', line).group(1) for line in rows if "run: %s)" % held_function in line)
        diagnostics.append({"file": relative, "line": 2, "column": 5, "severity": "error", "message": "conflicts with " + held_id.split("/")[-1]})
    elif "MISSING_MEMBER" in text:
        diagnostics.append({"file": relative, "line": 2, "column": 5, "severity": "error", "message": "value of type 'AReallyLongTypeNameFromSomeFramework' has no member 'aReallyLongMemberThatTheTargetDoesNotDeclareYet'"})
    elif "DOES_NOT_COMPILE" in text or ("NEEDS_API" in text and not os.path.exists(os.path.join(root, "Sources", "Api.swift"))) \
            or ("NEEDS_DECLARATION" in text and not provided) \
            or any(not os.path.exists(os.path.join(root, needed)) for needed in re.findall(r"NEEDS_FILE (\S+)", text)):
        diagnostics.append({"file": relative, "line": 2, "column": 5, "severity": "error", "message": "cannot find 'missingAPI' in scope"})
    elif "ROW_ERROR" in text:
        diagnostics.append({"file": os.path.relpath(table, root), "line": row[0] + 1, "column": 9, "severity": "error", "message": "cannot convert value"})
    elif row:
        identifier = re.search(r'id: "([^"]+)"', rows[row[0]]).group(1)
        behave = re.search(r"// behave: (\S+)", text)
        behaviors[identifier] = behave.group(1) if behave else "self-" + identifier.split("/")[2]
if mode.startswith("first-error"):
    first = [item["file"] for item in diagnostics if item["severity"] == "error"][:1]
    diagnostics = [item for item in diagnostics if item["severity"] != "error" or item["file"] in first]
    if " until " in mode and len(open(os.path.join(root, "gateway.calls")).read().splitlines()) > int(mode.split(" until ")[1]):
        sys.exit(4)
if mode.startswith("waves "):
    size, order, named = int(mode.split(" ")[1]), sorted(sources), set()
    wrong = {item["file"] for item in diagnostics if item["severity"] == "error"}
    for start in range(0, len(order), size):
        named = {path for path in order[start:start + size] if path in wrong}
        if named:
            break
    diagnostics = [item for item in diagnostics if item["severity"] != "error" or item["file"] in named]
frontend_log = None
if mode.startswith("waves ") and mode.endswith((" frontend", " frontend bare")) and named:
    # The end of a log of swift-build whose failed job is of the stage's module: the line before the
    # job's command line, and the command line, of the stand-in frontend of test_settles.py.
    import shlex
    listed, swift = os.path.join(root, "sources-%d.list" % os.getpid()), sorted(path for path in files if path.endswith(".swift"))
    with open(listed, "w") as f:
        f.write("\n".join(swift) + "\n")
    job = [os.path.join(root, "frontend"), "-frontend", "-c", "-filelist", listed] + [word for path in sorted(named) for word in ("-primary-file", os.path.join(root, path))]
    if mode.endswith(" bare"):
        primaries = [os.path.join(root, path) for path in sorted(named)]
        job = [os.path.join(root, "frontend"), "-frontend", "-c"] + [
            word for path in swift for word in (("-primary-file", path) if path in primaries else (path,))]
        for path in primaries:
            out = "/out/" + os.path.basename(path)[:-len(".swift")]
            job += ["-emit-dependencies-path", out + ".d", "-emit-reference-dependencies-path", out + ".swiftdeps",
                    "-serialize-diagnostics-path", out + ".dia", "-emit-const-values-path", out + ".swiftconstvalues", "-o", out + ".o"]
    frontend_log = os.path.join(root, "build-%d.log" % os.getpid())
    with open(frontend_log, "w") as f:
        f.write("error: SwiftCompile normal failed with a nonzero exit code\nFailed frontend command:\n%s\n" % shlex.join(
            job + ["-module-name", "ProbeStage", "-color-diagnostics", "-o", "/out/a.o", "-index-store-path", "/out/index"]))
if mode.startswith("batches "):
    cpus, jobs = (int(word) for word in mode.split(" ")[1:3])
    order, wrong, named = sorted(sources), {item["file"] for item in diagnostics if item["severity"] == "error"}, set()
    count = max(cpus, -(-len(order) // 25))
    size, more = divmod(len(order), count)
    ends = [0]
    for index in range(count):
        ends.append(ends[-1] + size + (index < more))
    batches = [order[ends[index]:ends[index + 1]] for index in range(count)]
    for start in range(0, count, jobs):
        named = {path for batch in batches[start:start + jobs] for path in batch if path in wrong}
        if named:
            break
    diagnostics = [item for item in diagnostics if item["severity"] != "error" or item["file"] in named]
if mode == "stray":
    diagnostics.append({"file": "Sources/Foundation/Thing.swift", "line": 7, "column": 3, "severity": "error", "message": "broken elsewhere"})
if mode == "stray-in-stage":
    diagnostics.append({"file": os.path.relpath(os.path.join(sealed, "Staged.swift"), root), "line": 1, "column": 1, "severity": "error", "message": "the stage is broken"})
failed = silent or mode == "no-log" or any(item["severity"] == "error" for item in diagnostics)
answer = {"id": "x", "build_ok": not failed, "tests_ok": None, "ok": not failed, "diagnostics": diagnostics, "log": "/the/build.log", "tail": ""}
if frontend_log:
    answer["log"] = frontend_log
if mode in ("colored", "colored-fifo") and failed:
    # What tools/build answers where the compiler colors its diagnostics: an empty list.
    log = os.path.join(root, "build.log")
    if mode == "colored" :
        with open(log, "w") as f:
            f.write("$ swift build\n")
            for item in diagnostics:
                f.write("%s:%d:%d: \x1b[1;31m%s: \x1b[1;39m%s\x1b[0;0m\n\x1b[0;36m 2 |\x1b[0;0m quoted source\n" % (
                    os.path.join(root, item["file"]), item["line"], item["column"], item["severity"], item["message"]))
            f.write("error: fatalError\n")
    elif not os.path.exists(log):
        os.mkfifo(log)
    answer.update(diagnostics=[], log=log)
if silent:
    answer["log"] = os.path.join(root, "link.log")
    with open(answer["log"], "w") as f:
        f.write("Stack dump:\n0.\tProgram arguments: swift-frontend -frontend -c\n"
                "3.\tWhile evaluating request TypeCheckPrimaryFileRequest(source_file \"%s\")\n"
                "8.\tWhile type-checking-target starting at %s:7:53\n"
                "<unknown>:0: error: unable to execute command: Segmentation fault\n" % (crashed, crashed) if crashed else
                open(os.path.join(root, "compiler-abort.log")).read() if aborts else
                "error: link command failed with exit code 1\n/usr/bin/ld: undefined reference\n")
if mode == "bad-diagnostic":
    answer["diagnostics"] = [{"file": 3}]
if not failed and mode not in ("no-host", "stale-host"):
    token = re.search(r'token: String\? \{ "([0-9a-f]+)" \}', open(os.path.join(sealed, "Staged.swift")).read()).group(1)
    host = os.path.join(root, ".build", "debug", "ProbeHost")
    os.makedirs(os.path.dirname(host), exist_ok=True)
    with open(host, "w") as f:
        f.write(open(os.path.join(root, "host.py")).read().replace("@TOKEN@", token).replace("@BEHAVIORS@", json.dumps(behaviors)).replace("@ROOT@", root))
    os.chmod(host, 0o755)
print(json.dumps(answer))
sys.exit(3 if failed or mode == "mismatch" else 0)
'''

# Stands in for the built host: it speaks the protocol of README.md ("Plan", "Journal",
# "Output") and ends each probe the way the probe's source asked for.
HOST = r'''#!/usr/bin/env python3
import json, os, resource, signal, sys, time
TOKEN, BEHAVIORS, ROOT = "@TOKEN@", json.loads(r"""@BEHAVIORS@"""), "@ROOT@"
mode = open(os.path.join(ROOT, "host.mode")).read().strip() if os.path.exists(os.path.join(ROOT, "host.mode")) else ""
plan, out = sys.argv[1], sys.argv[2]
lines = open(plan).read().split("\n")
assert lines[0] == "plan 2" and lines[-1] == "", lines
fields = dict(line.split(" ", 1) for line in lines[1:-1] if not line.startswith(("probe ", "class ")))
probes = [line.split(" ")[1:] for line in lines if line.startswith("probe ")]
with open(os.path.join(ROOT, "host.launches"), "a") as f:
    f.write(json.dumps({"plan": lines[:-1], "TZ": os.environ.get("TZ"), "LC_ALL": os.environ.get("LC_ALL"), "core": resource.getrlimit(resource.RLIMIT_CORE)[0],
                        "SWIFT_BACKTRACE": os.environ.get("SWIFT_BACKTRACE"), "SWIFT_DETERMINISTIC_HASHING": os.environ.get("SWIFT_DETERMINISTIC_HASHING"),
                        "cwd": os.listdir(".")}) + "\n")
if fields["stage"] != TOKEN and mode != "any-stage":
    sys.stderr.write("ProbeHost: this host was built from another stage\n")
    sys.exit(64)
journal = open(os.path.join(out, "journal.txt"), "x")

def note(line):
    journal.write(line + "\n")
    journal.flush()
    sys.stderr.write("ProbeHost: " + line + "\n")
    sys.stderr.flush()

def die(number):
    sys.stderr.flush()
    os.kill(os.getpid(), number)
    time.sleep(10)  # limit: the signal ends it first

note("begin " + fields["stage"])
if mode == "no-environment":
    sys.exit(0)
note("env en_001 %s" % ("Mars/Olympus" if mode == "stop-environment" else "GMT"))
if mode == "stop-environment":
    note("stop environment")
    sys.exit(65)
RECORDS = {
    "ok": [{"key": "k", "kind": "value", "value": 1}],
    "self-ok": [{"key": "values", "kind": "value", "value": [2, 4, 6]}, {"key": "sum", "kind": "value", "value": 0.3}, {"key": "text", "kind": "value", "value": "nashi"}],
    # As the self-probe does: the value of the variable the host runs under, none when it is not set.
    "self-environment": [{"key": "locale", "kind": "value", "value": "en_001"}, {"key": "timezone", "kind": "value", "value": "GMT"},
                         {"key": "deterministic_hashing", "kind": "value",
                          "value": [os.environ["SWIFT_DETERMINISTIC_HASHING"]] if "SWIFT_DETERMINISTIC_HASHING" in os.environ else []}],
    "self-modules": [{"key": "imported", "kind": "value", "value": ["Combine"]}],
    "self-run_loop": [{"key": "finished", "kind": "value", "value": True}, {"key": "ran", "kind": "value", "value": ["perform", "queue"]},
                      {"key": "main_thread", "kind": "value", "value": True}],
}
RECORDS["marker-then-ok"] = RECORDS["wrong-hash"] = RECORDS["die-after"] = RECORDS["has-status"] = RECORDS["ok"]
RECORDS["ends-the-next"] = RECORDS["exit-after"] = RECORDS["ok"]
left_behind = False
if mode == "break-self-ok":
    RECORDS["self-ok"] = [{"key": "values", "kind": "value", "value": [2, 4, 6]}, {"key": "sum", "kind": "value", "value": 0.3}, {"key": "text", "kind": "value", "value": "other"}]
if mode == "break-self-modules":
    RECORDS["self-modules"][0]["value"] = []
if mode == "random-seed":
    # A host that runs under a random hash seed whatever it was launched with.
    RECORDS["self-environment"][2]["value"] = []
if mode == "integer-sum":
    RECORDS["self-ok"][1]["value"] = 0
for index, (identifier, digest) in enumerate(probes):
    behavior = BEHAVIORS.get(identifier)
    behave = behavior
    if behave in ("timed", "timed-twice"):
        behavior = "ok"
    if behavior is None:
        note("missing " + identifier)
        continue
    if behavior == "skip":
        continue
    note("start " + identifier)
    if left_behind:
        sys.stderr.write("nashi: unimplemented API reached: Left.behind() (declared at X.swift:1)\n")
        die(signal.SIGILL)
    if mode == "break-self-trap" and behavior == "self-trap":
        behavior = "crash"
    if behavior in ("trap", "self-trap"):
        api = "ProbeKitSelfTest.trap(_:with:)" if behavior == "self-trap" else "UIView.convert(_:to:) (a name) "
        sys.stderr.write("NashiRuntime/Unimplemented.swift:16: Fatal error: nashi: unimplemented API reached: %s (declared at UIKit/UIView.swift:3)\n" % api)
        die(signal.SIGILL)
    if behavior == "self-crash":
        if mode != "drop-self-print":
            print("ProbeKitSelfTest: printed on standard output", flush=True)
        sys.stderr.write("Fatal error: ProbeKitSelfTest: this probe ends the host\n")
        die(signal.SIGILL)
    if behavior == "crash":
        sys.stderr.write("boom in %s\n" % identifier)
        die(signal.SIGSEGV)
    if behavior == "exit3":
        sys.exit(3)
    if behavior == "exit65":
        sys.exit(65)
    if behavior == "exit0":
        sys.exit(0)
    if behavior in ("timeout", "self-timeout"):
        note("timeout %s 30010 2500" % identifier)
        os._exit(70)
    if behavior == "past-the-bound":
        note("timeout %s 1500 598600" % identifier)
        os._exit(70)
    if behavior == "no-times":
        note("timeout " + identifier)
        os._exit(70)
    if behavior == "waits-long":
        # Longer than the time its probe may run and the launch allowance, and within the bound.
        time.sleep(1.5)
        behavior = "ok"
    if behavior == "hang":
        time.sleep(1000)  # limit: outlasts the limit the test provokes
    if behavior == "marker-then-ok":
        sys.stderr.write("nashi: unimplemented API reached: Fake.api() (declared at X.swift:1)\n")
    if behavior != "no-document":
        document = {"probe": identifier, "schema": 1, "source_sha256": digest, "records": RECORDS.get(behavior, []), "screenshots": []}
        if behavior == "wrong-hash":
            document["source_sha256"] = "0" * 64
        if behavior == "has-status":
            document["status"] = "trap"
        text = "{}\n" if behavior == "bad-document" else json.dumps(document, indent=2, sort_keys=True) + "\n"
        with open(os.path.join(out, "%d.json" % index), "w") as f:
            f.write(text)
    if behave == "timed":
        note("time %s 9876 5" % identifier)
    if behave == "timed-twice":
        note("time %s 1 2" % identifier)
        note("time %s 1 2" % identifier)
    note("done " + identifier)
    if behavior == "die-after":
        die(signal.SIGKILL)
    if behavior == "exit-after":
        sys.exit(0)
    left_behind = behavior == "ends-the-next"
if mode == "environment-status":
    sys.exit(65)
if mode == "no-end":
    sys.exit(0)
note("end")
sys.exit(1 if mode == "end-with-status" else 0)
'''


def probe_source(identifier, behave="ok", extra=""):
    return "// SPDX-License-Identifier: Apache-2.0\nimport ProbeKit\n// behave: %s\n%s\nfunc probe_%s(_ r: Recorder) {}\n" % (
        behave, extra, identifier.replace("/", "_"))


class Tree:
    """A repository tree in a temporary directory, with stand-ins for the gateway and the host."""

    def __init__(self, case):
        self.root = os.path.realpath(tempfile.mkdtemp(prefix="nashi-runner-"))
        case.addCleanup(shutil.rmtree, self.root, True)
        self.write("oracle/ORACLE_ENV.json", json.dumps({"locale": "en_US_POSIX", "timezone": "UTC"}))
        for directory in ("probes", HELD):
            os.makedirs(self.path("conformance", directory))
        shutil.copytree(os.path.join(HERE, "SelfProbes"), self.path("conformance", "ProbeKit", "Linux", "SelfProbes"))
        self.write("gateway", GATEWAY)
        os.chmod(self.path("gateway"), 0o755)
        self.write("host.py", HOST)
        self.runner = self.new_runner()

    def new_runner(self, **options):
        made = runner.Runner(self.root, gateway=[self.path("gateway")], registry=[sys.executable, "-B", os.path.join(REPO, "tools", "gen-registry")],
                             limiter=options.pop("limiter", []), **options)
        made.launch_allowance = HANG_LIMIT
        return made

    def path(self, *parts):
        return os.path.join(self.root, *parts)

    def write(self, relative, text):
        path = self.path(*relative.split("/"))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)
        return path

    def probe(self, identifier, behave="ok", held=False, extra=""):
        return self.write("conformance/%s/%s.swift" % (HELD if held else "probes", identifier), probe_source(identifier, behave, extra))

    def mode(self, name, value):
        self.write(name + ".mode", value)

    def run(self, pinned_hashing=True, **options):
        made = self.new_runner(pinned_hashing=pinned_hashing)
        session = made.run(**options)
        session.close()
        return session

    def stop(self, case, status, **options):
        with case.assertRaises(runner.Stop) as caught:
            self.run(**options)
        case.assertEqual(caught.exception.status, status, caught.exception.message)
        return caught.exception.message

    def result(self, identifier, held=False, public=False):
        base = self.path(".build", "conform", "results") if public else self.path(".build", "conform", "conformance", "holdout", "results")
        path = os.path.join(base, *((("_holdout",) if held else ()) + tuple((identifier + ".json").split("/"))))
        with open(path, "rb") as f:
            return f.read()

    def document(self, identifier, held=False):
        return json.loads(self.result(identifier, held))

    def gateway_calls(self):
        with open(self.path("gateway.calls")) as f:
            return [json.loads(line) for line in f]

    def launches(self):
        with open(self.path("host.launches")) as f:
            return [json.loads(line) for line in f]

    def golden(self, identifier, held=False):
        """A golden that says what the stand-in host records for an `ok` probe."""
        with open(self.path("conformance", HELD if held else "probes", *(identifier + ".swift").split("/")), "rb") as f:
            digest = runner.sha256(f.read())
        document = {"probe": identifier, "schema": 1, "source_sha256": digest, "records": [{"key": "k", "kind": "value", "value": 1}], "screenshots": []}
        self.write("conformance/goldens/%s%s.json" % ("_holdout/" if held else "", identifier), json.dumps(document))

    def judged(self, held=False):
        report = judge.run(self.root, holdout=held, results_dir=self.path(".build", "conform", "conformance", "holdout", "results"), write=False)
        return {entry["id"]: (entry["result"], entry["details"]) for entry in report.entries}


class RunnerCase(unittest.TestCase):
    def setUp(self):
        self.tree = Tree(self)


class Documents(RunnerCase):
    def test_a_probe_that_finishes_gets_the_bytes_the_host_wrote_in_both_places(self):
        self.tree.probe("Mod/Area/fine")
        session = self.tree.run()
        self.assertEqual(session.results, self.tree.path(".build", "conform", "conformance", "holdout", "results"))
        data = self.tree.result("Mod/Area/fine")
        self.assertEqual(data, self.tree.result("Mod/Area/fine", public=True))
        document = json.loads(data)
        with open(self.tree.path("conformance", "probes", "Mod", "Area", "fine.swift"), "rb") as f:
            self.assertEqual(document["source_sha256"], runner.sha256(f.read()))
        self.assertEqual(document["probe"], "Mod/Area/fine")
        self.assertNotIn("status", document)
        self.assertTrue(data.endswith(b"\n"))

    def test_the_judge_reads_each_outcome_as_the_contract_says(self):
        outcomes = {"fine": "ok", "traps": "trap", "crashes": "crash", "late": "timeout", "broken": "ok"}
        for name, behave in outcomes.items():
            self.tree.probe("Mod/Area/" + name, behave, extra="DOES_NOT_COMPILE" if name == "broken" else "")
            self.tree.golden("Mod/Area/" + name)
        self.tree.probe("Mod/Area/new")
        self.tree.run(timeout=5)  # limit: the plan's probe limit; the launch waits HANG_LIMIT beyond it
        judged = self.tree.judged()
        self.assertEqual(judged["Mod/Area/fine"], ("PASS", []))
        self.assertEqual(judged["Mod/Area/traps"], ("TRAP", ['unimplemented: "UIView.convert(_:to:) (a name) "']))
        self.assertEqual(judged["Mod/Area/new"][0], "NO_GOLDEN")
        for name, status in (("crashes", "crash"), ("late", "timeout"), ("broken", "build_error")):
            self.assertEqual(judged["Mod/Area/" + name][0], "FAIL")
            self.assertIn('status "%s"' % status, judged["Mod/Area/" + name][1][0])
            document = self.tree.document("Mod/Area/" + name)
            self.assertEqual({key: document[key] for key in ("probe", "schema", "status")}, {"probe": "Mod/Area/" + name, "schema": 1, "status": status})
            self.assertRegex(document["source_sha256"], r"\A[0-9a-f]{64}\Z")

    def test_a_trap_names_the_api_and_keeps_what_the_host_printed(self):
        self.tree.probe("Mod/Area/traps", "trap")
        self.tree.run()
        document = self.tree.document("Mod/Area/traps")
        self.assertEqual(document["status"], "trap")
        self.assertEqual(document["trap"], "UIView.convert(_:to:) (a name) ")
        self.assertIn("declared at UIKit/UIView.swift:3", document["detail"])

    def test_a_report_of_an_unimplemented_api_by_a_probe_that_finished_is_no_trap(self):
        self.tree.probe("Mod/Area/prints", "marker-then-ok")
        self.tree.run()
        self.assertNotIn("status", self.tree.document("Mod/Area/prints"))

    def test_trap_name(self):
        line = "A.swift:1: Fatal error: nashi: unimplemented API reached: %s (declared at M/F.swift:9)"
        self.assertEqual(runner.trap_name("x\n" + line % "A.b(c:)" + "\ny"), "A.b(c:)")
        self.assertEqual(runner.trap_name(line % "A.b (declared at x) more"), "A.b (declared at x) more")
        self.assertEqual(runner.trap_name(line % "First.a()" + "\n" + line % "Last.b()"), "Last.b()")
        self.assertIsNone(runner.trap_name("nashi: unimplemented API reached:  (declared at M/F.swift:9)".replace(":  (", ": (")))
        self.assertIsNone(runner.trap_name("nashi: unimplemented API reached: A.b()"))
        self.assertIsNone(runner.trap_name("Fatal error: something else (declared at M/F.swift:9)"))
        self.assertIsNone(runner.trap_name(""))

    def test_a_crash_keeps_only_what_was_printed_after_the_probe_started(self):
        self.tree.probe("Mod/Area/a_first", "crash")
        self.tree.probe("Mod/Area/b_second", "crash")
        self.tree.run()
        detail = self.tree.document("Mod/Area/b_second")["detail"]
        self.assertIn("ended by signal 11", detail)
        self.assertIn("boom in Mod/Area/b_second", detail)
        self.assertNotIn("a_first", detail)

    def test_a_long_detail_is_cut_to_its_end(self):
        probe = runner.Probe("Mod/Area/x", False, "probe_Mod_Area_x", b"")
        probe.settle("crash", "a" * 10000 + "the end")
        self.assertEqual(len(probe.detail), runner.MAX_DETAIL)
        self.assertTrue(probe.detail.startswith("[...]\naaa"))
        self.assertTrue(probe.detail.endswith("the end"))
        probe.settle("crash", "a" * runner.MAX_DETAIL)
        self.assertEqual(probe.detail, "a" * runner.MAX_DETAIL)

    def test_a_probe_that_ends_the_host_takes_no_other_probe_with_it(self):
        behaviors = {"a": "ok", "b": "crash", "c": "ok", "d": "exit3", "e": "exit0", "f": "trap", "g": "timeout", "h": "ok"}
        for name, behave in behaviors.items():
            self.tree.probe("Mod/Area/" + name, behave)
        self.tree.run()
        statuses = {name: self.tree.document("Mod/Area/" + name).get("status", "ok") for name in behaviors}
        self.assertEqual(statuses, {"a": "ok", "b": "crash", "c": "ok", "d": "crash", "e": "crash", "f": "trap", "g": "timeout", "h": "ok"})
        self.assertIn("ended with status 3", self.tree.document("Mod/Area/d")["detail"])
        self.assertIn("ended with status 0", self.tree.document("Mod/Area/e")["detail"])
        plans = [[line.split(" ")[1] for line in launch["plan"] if line.startswith("probe Mod/")] for launch in self.tree.launches()]
        # A probe the host ended in leads a launch of its own before it is settled; a timeout is the host's own word.
        self.assertEqual([plan for plan in plans if plan], [["Mod/Area/" + n for n in "abcdefgh"[start:]] for start in range(8)])

    def test_what_a_probe_leaves_behind_is_not_taken_for_the_probe_after_it(self):
        for name, behave in (("a", "ends-the-next"), ("b", "ok"), ("c", "ok")):
            self.tree.probe("Mod/Area/" + name, behave)
        self.tree.run()
        for name in "abc":
            self.assertNotIn("status", self.tree.document("Mod/Area/" + name), name)
        plans = [[line.split(" ")[1] for line in launch["plan"] if line.startswith("probe Mod/")] for launch in self.tree.launches()]
        self.assertEqual([plan for plan in plans if plan], [["Mod/Area/a", "Mod/Area/b", "Mod/Area/c"], ["Mod/Area/b", "Mod/Area/c"]])

    def test_a_host_that_ends_between_two_probes_is_launched_again_for_the_rest(self):
        for behave in ("die-after", "exit-after"):
            tree = Tree(self)
            for name, how in (("a", "ok"), ("b", behave), ("c", "ok"), ("d", behave)):
                tree.probe("Mod/Area/" + name, how)
            tree.run()
            for name in "abcd":
                self.assertNotIn("status", tree.document("Mod/Area/" + name), (behave, name))
            plans = [[line.split(" ")[1] for line in launch["plan"] if line.startswith("probe Mod/")] for launch in tree.launches()]
            self.assertEqual([plan for plan in plans if plan], [["Mod/Area/" + n for n in "abcd"], ["Mod/Area/c", "Mod/Area/d"]], behave)

    def test_a_probe_that_ends_the_host_with_the_status_of_the_environment_is_a_crash(self):
        self.tree.probe("Mod/Area/a_fine")
        self.tree.probe("Mod/Area/b_exits", "exit65")
        self.tree.probe("Mod/Area/c_fine")
        self.tree.run()
        document = self.tree.document("Mod/Area/b_exits")
        self.assertEqual(document["status"], "crash")
        self.assertIn("ended with status 65", document["detail"])
        self.assertNotIn("status", self.tree.document("Mod/Area/a_fine"))
        self.assertNotIn("status", self.tree.document("Mod/Area/c_fine"))

    def test_a_host_that_never_ends_a_probe_is_killed_and_the_probe_is_a_timeout(self):
        self.tree.probe("Mod/Area/a_hangs", "hang")
        self.tree.probe("Mod/Area/b_fine")
        made = self.tree.new_runner()
        made.wall_bound = 0.2  # limit: the host that never ends runs it out
        hung = []

        def start_host(command, **options):
            """The launch that hangs gets the short allowance, counted from the moment its host is in the hanging probe."""
            process = runner.Runner.start_host(command, **options)
            plan, out = command[-2:]
            with open(plan) as f:
                first = next(line.split()[1] for line in f if line.startswith("probe "))
            made.launch_allowance = HANG_LIMIT
            if first == "Mod/Area/a_hangs":
                journal = os.path.join(out, "journal.txt")
                deadline = time.monotonic() + HANG_LIMIT
                while process.poll() is None and time.monotonic() < deadline:
                    if os.path.exists(journal) and "start %s\n" % first in Path(journal).read_text():
                        break
                    time.sleep(0.01)
                made.launch_allowance = 0.3  # limit: the host that never ends runs it out
                hung.append(first)
            return process

        made.start_host = start_host
        made.run(timeout=0.2).close()  # limit: the host that never ends runs it out; other launches wait HANG_LIMIT more
        self.assertEqual(hung, ["Mod/Area/a_hangs"])
        document = self.tree.document("Mod/Area/a_hangs")
        self.assertEqual(document["status"], "timeout")
        self.assertIn("was killed", document["detail"])
        self.assertNotIn("status", self.tree.document("Mod/Area/b_fine"))

    def test_no_host_is_killed_before_the_wall_clock_bound_of_a_probe(self):
        self.tree.probe("Mod/Area/a_waits", "waits-long")
        made = self.tree.new_runner()
        made.launch_allowance, made.wall_bound = 0.3, HANG_LIMIT  # limit: the allowance is shorter than the wait it must not cut
        made.run(timeout=0.2).close()  # limit: the probe's time is shorter than the wait it must not cut
        self.assertNotIn("status", self.tree.document("Mod/Area/a_waits"))

    def test_a_timeout_gives_the_counted_and_the_waiting_time(self):
        self.tree.probe("Mod/Area/a_late", "timeout")
        self.tree.probe("Mod/Area/b_bound", "past-the-bound")
        self.tree.run(timeout=5)  # limit: input, stated back in the detail
        late = self.tree.document("Mod/Area/a_late")
        self.assertEqual((late["status"], late["detail"]), ("timeout", "the probe ran longer than 5 seconds: "
                         "30.010 seconds counted, 2.500 seconds more waiting for a processor"))
        bound = self.tree.document("Mod/Area/b_bound")
        self.assertEqual((bound["status"], bound["detail"]), ("timeout", "the probe passed the wall-clock bound of 600 seconds: "
                         "1.500 seconds counted, 598.600 seconds more waiting for a processor"))

    def test_a_session_holds_the_counted_time_of_each_probe(self):
        self.tree.probe("Mod/Area/a_timed", "timed")
        self.tree.probe("Mod/Area/b_untimed")
        self.tree.probe("Mod/Area/c_late", "timeout")
        session = self.tree.run(timeout=5)  # limit: input; the stand-in states its own times
        self.assertEqual({identifier: time for (held, identifier), time in session.times.items() if identifier.startswith("Mod/")},
                         {"Mod/Area/a_timed": 9876, "Mod/Area/b_untimed": None, "Mod/Area/c_late": 30010})

    def test_a_second_time_line_of_one_probe_does_not_fit_the_journal(self):
        self.tree.probe("Mod/Area/a_timed", "timed-twice")
        self.assertIn("does not fit the plan", self.tree.stop(self, runner.FAILED))

    def test_a_timeout_line_without_its_times_does_not_fit_the_journal(self):
        self.tree.probe("Mod/Area/a_late", "no-times")
        self.assertIn("does not fit the plan", self.tree.stop(self, runner.FAILED))

    def test_more_probes_than_one_plan_holds_all_run(self):
        names = ["p%d" % index for index in range(5)]
        for name in names:
            self.tree.probe("Mod/Area/" + name)
        limit = runner.PLAN_PROBES
        runner.PLAN_PROBES = 2
        self.addCleanup(setattr, runner, "PLAN_PROBES", limit)
        self.tree.run()
        for name in names:
            self.assertNotIn("status", self.tree.document("Mod/Area/" + name))
        sizes = [sum(line.startswith("probe Mod/") for line in launch["plan"]) for launch in self.tree.launches()]
        self.assertEqual([size for size in sizes if size], [2, 2, 1])

    def test_two_probes_of_one_file_name_are_staged_apart_and_both_run(self):
        self.tree.probe("Mod/One/basic")
        self.tree.probe("Mod/Two/basic")
        self.tree.run()
        staged = self.tree.gateway_calls()[-1]
        self.assertIn("probes/probe_Mod_One_basic.swift", staged)
        self.assertIn("probes/probe_Mod_Two_basic.swift", staged)
        self.assertEqual(len({os.path.basename(path) for path in staged}), len(staged))
        self.assertNotIn("status", self.tree.document("Mod/One/basic"))
        self.assertNotIn("status", self.tree.document("Mod/Two/basic"))


class Launch(RunnerCase):
    def test_the_host_gets_the_plan_the_pinned_time_zone_and_a_fixed_environment(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.write("api-docs/UIKit.json", json.dumps({"symbols": [{"name": "UIView", "kind": "class"}, {"name": "UIView.frame", "kind": "property"},
                                                                       {"name": "NSLayoutConstraint.Axis", "kind": "enum"}, {"name": "Outer.Inner", "kind": "class"}]}))
        self.tree.write("oracle/ORACLE_ENV.json", json.dumps({"timezone": "Asia/Tokyo"}))
        os.environ["LC_NUMERIC"] = "de_DE"
        self.addCleanup(os.environ.pop, "LC_NUMERIC")
        self.tree.run(timeout=2.5)  # limit: input, stated back as timeout_ms
        self.assertEqual(self.tree.launches()[-1]["SWIFT_DETERMINISTIC_HASHING"], "1")
        launch = self.tree.launches()[-1]
        self.assertEqual(launch["plan"][0], "plan 2")
        self.assertRegex(launch["plan"][1], r"\Astage [0-9a-f]{64}\Z")
        self.assertEqual(launch["plan"][2:4], ["timeout_ms 2500", "timezone Asia/Tokyo"])
        self.assertEqual(launch["plan"][4:6], ["class Inner", "class UIView"])
        self.assertRegex(launch["plan"][6], r"\Aprobe Mod/Area/fine [0-9a-f]{64}\Z")
        self.assertEqual(len(launch["plan"]), 7)
        self.assertEqual((launch["TZ"], launch["LC_ALL"], launch["SWIFT_BACKTRACE"], launch["cwd"]), ("Asia/Tokyo", "C", "enable=no", []))
        self.assertEqual(launch["core"], 1 if resource.getrlimit(resource.RLIMIT_CORE)[1] else 0)

    def test_every_launch_pins_the_hash_seed_whatever_the_caller_set(self):
        # ADR-0056: Swift's hash seed is part of the judge's environment, like TZ and LANG.
        self.tree.probe("Mod/Area/fine")
        for caller in (None, "", "0", "false", "1"):
            with self.subTest(caller=caller), unittest.mock.patch.dict(os.environ):
                os.environ.pop(runner.DETERMINISTIC_HASHING, None)
                if caller is not None:
                    os.environ[runner.DETERMINISTIC_HASHING] = caller
                os.path.exists(self.tree.path("host.launches")) and os.unlink(self.tree.path("host.launches"))
                self.tree.run()
                launches = self.tree.launches()
                self.assertEqual(len(launches), 6)
                self.assertEqual({launch["SWIFT_DETERMINISTIC_HASHING"] for launch in launches}, {"1"})
                self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
                made = self.tree.new_runner()
                self.assertEqual(made.host_environment("UTC")[runner.DETERMINISTIC_HASHING], "1")

    def test_a_launch_has_the_clock_of_its_areas_and_ends_where_the_clock_changes(self):
        made = self.tree.new_runner()
        kept = sorted(runner.MACHINE_CLOCK)[0]
        probes = [runner.Probe(identifier, False, "probe", b"") for identifier in ("A/Before/one", "A/Before/two", kept + "/one", "Z/After/one")]
        launched = []

        def launch_once(batch, *arguments):
            launched.append(([probe.id for probe in batch], made.clock_of(batch[0])))
            return len(batch)

        made.launch_once = launch_once
        for clock in ("loops", None):
            with self.subTest(clock=clock):
                made.probe_clock = clock
                launched.clear()
                made.launch(probes, "0" * 64, 1, "UTC", [])
                every = [probe.id for probe in probes]
                self.assertEqual(launched, [(every[:2], "loops"), (every[2:3], None), (every[3:], "loops")] if clock else [(every, None)])
        with unittest.mock.patch.dict(os.environ, {"NASHI_CLOCK": "virtual"}):
            self.assertNotIn("NASHI_CLOCK", made.host_environment("UTC"))

    def test_the_host_is_given_the_test_fonts_the_oracle_app_has_from_its_launch(self):
        repository = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(runner.__file__)))))
        with open(os.path.join(repository, "oracle", "ORACLE_ENV.json"), encoding="utf-8") as f:
            pinned = json.load(f)["test_fonts"]
        expected = [os.path.join(repository, pinned[face]["file"]) for face in ("regular", "bold")]
        self.assertTrue(all(map(os.path.isfile, expected)))
        self.assertEqual(self.tree.new_runner().host_environment("UTC")[runner.HOST_FONTS].split(os.pathsep), expected)

    def test_the_host_is_given_all_four_system_font_faces_whatever_the_caller_set(self):
        repository = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(runner.__file__)))))
        faces = {"REGULAR": ("conformance/fonts", "Regular"), "BOLD": ("conformance/fonts", "Bold"),
                 "ITALIC": ("ThirdParty/liberation-fonts", "Italic"), "BOLD_ITALIC": ("ThirdParty/liberation-fonts", "BoldItalic")}
        expected = {"NASHI_SYSTEM_FONT_" + name: os.path.join(repository, directory, "LiberationSans-%s.ttf" % style)
                    for name, (directory, style) in faces.items()}
        self.assertTrue(all(map(os.path.isfile, expected.values())))
        made = self.tree.new_runner()
        made.root = repository
        with unittest.mock.patch.dict(os.environ, {name: "/elsewhere" for name in expected}):
            environment = made.host_environment("UTC")
        self.assertEqual({name: environment.get(name) for name in expected}, expected)

    def test_a_host_that_does_not_see_the_pin_fails_the_self_check(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.mode("host", "random-seed")
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn("self-check failed", message)
        self.assertIn("environment is ok", message)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Mod")))

    def test_only_a_runner_told_so_runs_the_host_under_a_random_seed_and_it_checks_that_the_host_does(self):
        self.tree.probe("Mod/Area/fine")
        self.assertIs(runner.Runner(self.tree.root).pinned_hashing, True)
        with unittest.mock.patch.dict(os.environ, {runner.DETERMINISTIC_HASHING: "1"}):
            self.tree.run(pinned_hashing=False)
        self.assertEqual({launch["SWIFT_DETERMINISTIC_HASHING"] for launch in self.tree.launches()}, {None})
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        self.assertNotIn(runner.DETERMINISTIC_HASHING, self.tree.new_runner(pinned_hashing=False).host_environment("UTC"))
        # A host that is pinned all the same fails the self-check of an unpinned run.
        with open(self.tree.path("host.py")) as f:
            pinned = f.read().replace("TOKEN, BEHAVIORS, ROOT = ", "os.environ['SWIFT_DETERMINISTIC_HASHING'] = '1'\nTOKEN, BEHAVIORS, ROOT = ", 1)
        self.tree.write("host.py", pinned)
        self.tree.probe("Mod/Area/fine", extra="// again")
        with self.assertRaises(runner.Stop) as caught:
            self.tree.run(pinned_hashing=False)
        self.assertIn("environment is ok", caught.exception.message)
        for value in (None, 1, "yes"):
            with self.assertRaises(runner.Stop):
                self.tree.new_runner(pinned_hashing=value)

    def test_the_self_check_runs_first_and_its_timeout_probe_alone(self):
        self.tree.run()
        plans = [[line.split(" ")[1].split("/")[2] for line in launch["plan"] if line.startswith("probe ")] for launch in self.tree.launches()]
        self.assertEqual(plans, [["ok"], ["crash", "environment", "modules", "ok", "run_loop"], ["environment", "modules", "ok", "run_loop"], ["trap"], ["timeout"]])
        self.assertEqual(self.tree.launches()[0]["plan"][1], "stage " + "0" * 64)
        self.assertNotEqual(self.tree.launches()[1]["plan"][1], "stage " + "0" * 64)
        self.assertEqual(self.tree.launches()[-1]["plan"][2], "timeout_ms 300")

    def test_the_self_check_takes_its_own_time_whatever_a_probe_may_take(self):
        self.tree.probe("Mod/Area/fine")
        for timeout, stated in ((0.001, "timeout_ms 1"), (600, "timeout_ms 600000")):
            os.path.exists(self.tree.path("host.launches")) and os.unlink(self.tree.path("host.launches"))
            self.tree.run(timeout=timeout)
            launches = self.tree.launches()
            self.assertEqual([launch["plan"][2] for launch in launches], ["timeout_ms %d" % (HANG_LIMIT * 1000)] * 4 + ["timeout_ms 300", stated])
            self.assertNotIn("status", self.tree.document("Mod/Area/fine"))

    def test_the_host_runs_under_the_limiter(self):
        self.tree.probe("Mod/Area/fine")
        # As harness/limited does, it says what it gives when asked, and runs nothing then.
        limiter = self.tree.write("limiter", "#!/bin/sh\nif [ \"$*\" = --limits ]; then echo '{\"cpus\": 4, \"memory_max\": 8589934592}'; exit 0; fi\n"
                                             "echo \"$1\" >> %s\nexec \"$@\"\n" % self.tree.path("limited.calls"))
        os.chmod(limiter, 0o755)
        made = self.tree.new_runner(limiter=[limiter])
        made.run().close()
        with open(self.tree.path("limited.calls")) as f:
            self.assertEqual(set(f.read().split()), {self.tree.path(".build", "debug", "ProbeHost")})
        self.assertEqual(runner.Runner(self.tree.root).limiter, [self.tree.path("harness", "limited")])
        self.assertEqual(runner.Runner(self.tree.root).gateway, [self.tree.path("tools", "build")])

    def test_a_failed_self_check_stops_the_run_and_writes_nothing(self):
        self.tree.probe("Mod/Area/fine")
        for mode, name in (("break-self-ok", "ok is ok"), ("break-self-trap", "trap is crash"), ("integer-sum", "ok is ok"), ("drop-self-print", "crash is crash"),
                           ("break-self-modules", "modules is ok")):
            self.tree.mode("host", mode)
            message = self.tree.stop(self, runner.FAILED)
            self.assertIn("self-check failed", message)
            self.assertIn(name, message)
            self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Mod")))

    def test_a_host_that_runs_a_plan_of_another_stage_fails_the_self_check(self):
        self.tree.mode("host", "any-stage")
        self.assertIn("did not refuse a plan of another stage", self.tree.stop(self, runner.FAILED))

    def test_a_host_of_another_stage_is_refused(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.tree.probe("Mod/Area/added")
        self.tree.mode("gateway", "stale-host")
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn("ended with status 64 before it began the plan", message)
        self.assertIn("built from another stage", message)
        self.tree.mode("gateway", "")
        self.tree.run()
        self.assertNotIn("status", self.tree.document("Mod/Area/added"))

    def test_a_host_in_another_time_zone_stops_the_run(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.mode("host", "stop-environment")
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn("cannot run in the time zone UTC", message)
        self.assertIn("Mars/Olympus", message)

    def test_a_journal_that_does_not_fit_the_plan_stops_the_run(self):
        self.tree.probe("Mod/Area/fine")
        for mode, text in (("no-environment", "without reporting its locale and time zone"), ("no-end", "journal does not fit the plan"),
                           ("end-with-status", "journal does not fit the plan"), ("environment-status", "journal does not fit the plan")):
            self.tree.mode("host", mode)
            self.assertIn(text, self.tree.stop(self, runner.FAILED), mode)
        for behave in ("skip", "no-document", "bad-document", "wrong-hash", "has-status"):
            tree = Tree(self)
            tree.probe("Mod/Area/a_odd", behave)
            tree.probe("Mod/Area/b_fine")
            message = tree.stop(self, runner.FAILED)
            self.assertRegex(message, "journal does not fit the plan|not its result document", behave)
            self.assertFalse(os.path.exists(tree.path(".build", "conform", "results", "Mod")), behave)

    def test_a_probe_the_host_was_built_without_stops_the_run(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        host = self.tree.path(".build", "debug", "ProbeHost")
        with open(host) as f:
            text = f.read()
        with open(host, "w") as f:
            f.write(text.replace('"Mod/Area/fine"', '"Mod/Area/other"'))
        self.tree.mode("gateway", "stale-host")
        self.assertIn("was built without Mod/Area/fine", self.tree.stop(self, runner.FAILED))

    def test_the_time_a_probe_may_run_must_be_a_number_in_range(self):
        for timeout in (float("nan"), float("inf"), -float("inf"), 0, -1, 0.0001, 600.5, 1e300, True, "3", None):
            message = self.tree.stop(self, runner.UNUSABLE, timeout=timeout)
            self.assertIn("between 0.001 and 600 seconds", message)
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))


class Build(RunnerCase):
    def test_compiler_abort_reports_assertion_and_while_context(self):
        # Compile a resilient module with the target compiler, then lower a client of it.
        loader = importlib.machinery.SourceFileLoader("toolchain_for_abort_fixture", os.path.join(REPO, "toolchain", "build"))
        spec = importlib.util.spec_from_loader(loader.name, loader)
        tool = importlib.util.module_from_spec(spec)
        loader.exec_module(tool)
        compiler, triple = tool.good_stdlib(os.path.join(tool.toolchain_dir(), "build"))
        base = [compiler, "-target", triple, "-swift-version", "6"]
        fixture = self.tree.write("Fixture.swift", "public struct Payload: BitwiseCopyable { public let value: Int; public init() { value = 1 } }\n")
        client = self.tree.write("Client.swift", "import Fixture\npublic func client() { let payload = Payload(); print(payload) }\n")
        built = subprocess.run(base + ["-enable-library-evolution", "-emit-module", "-module-name", "Fixture", fixture,
                                       "-emit-module-path", self.tree.path("Fixture.swiftmodule")], capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(built.returncode, 0, built.stderr)
        failed = subprocess.run(base + ["-I", self.tree.root, "-emit-object", "-parse-as-library", "-Onone", client,
                                        "-o", self.tree.path("Client.o")], capture_output=True, text=True, timeout=HANG_LIMIT, preexec_fn=runner.no_core)
        self.assertEqual(failed.returncode, -6, failed.stderr)
        assertion = next(line for line in failed.stderr.splitlines() if "Assertion" in line and "failed" in line)
        context = [line for line in failed.stderr.splitlines() if "While " in line]
        self.assertGreaterEqual(len(context), 2)
        self.tree.write("compiler-abort.log", failed.stderr)
        self.tree.probe("Mod/Area/aborts", extra="COMPILER_ABORT")
        self.tree.golden("Mod/Area/aborts")
        self.tree.run()
        detail = self.tree.document("Mod/Area/aborts")["detail"]
        self.assertIn("compiler aborted:", detail)
        self.assertIn(assertion, detail)
        for line in context:
            self.assertIn(line, detail)
        result, details = self.tree.judged()["Mod/Area/aborts"]
        self.assertEqual(result, judge.FAIL)
        self.assertIn("compiler aborted:", details[0])
        self.assertIn("While silgen emitFunction", details[0])

    def test_a_probe_that_does_not_compile_is_left_out_and_the_rest_run(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/row", extra="ROW_ERROR")
        self.tree.probe("Mod/Area/fine", extra="WARNS")
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 2)
        self.assertIn("probes/probe_Mod_Area_broken.swift", calls[0])
        self.assertEqual([path for path in calls[1] if "Mod_Area" in path], ["probes/probe_Mod_Area_fine.swift"])
        broken = self.tree.document("Mod/Area/broken")
        self.assertEqual(broken["status"], "build_error")
        self.assertEqual(broken["detail"], "conformance/probes/Mod/Area/broken.swift:2:5: error: cannot find 'missingAPI' in scope")
        row = self.tree.document("Mod/Area/row")
        self.assertEqual(row["status"], "build_error")
        self.assertRegex(row["detail"], r"\Athe registration table:\d+:9: error: cannot convert value\Z")
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))

    def test_diagnostics_the_daemon_did_not_list_are_taken_from_its_log_without_their_colors(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/row", extra="ROW_ERROR")
        self.tree.probe("Mod/Area/fine", extra="WARNS")
        self.tree.mode("gateway", "colored")
        self.tree.run()
        self.assertEqual(self.tree.document("Mod/Area/broken")["detail"], "conformance/probes/Mod/Area/broken.swift:2:5: error: cannot find 'missingAPI' in scope")
        self.assertEqual(self.tree.document("Mod/Area/row")["status"], "build_error")
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        tree = Tree(self)
        tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        tree.mode("gateway", "colored-fifo")
        self.assertIn("the build failed, and the build log is a FIFO", tree.stop(self, runner.FAILED))

    def test_a_probe_known_not_to_compile_is_not_staged_again_until_something_changes(self):
        path = self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.write("Sources/Foundation/Thing.swift", "// one\n")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 2)
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 3)
        self.assertNotIn("probes/probe_Mod_Area_broken.swift", calls[2])
        self.assertEqual(self.tree.document("Mod/Area/broken")["status"], "build_error")
        self.assertIn("cannot find 'missingAPI'", self.tree.document("Mod/Area/broken")["detail"])
        # A change of the package's sources may make it compile: it is tried again.
        self.tree.write("Sources/Foundation/Thing.swift", "// two, and longer\n")
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 5)
        self.assertIn("probes/probe_Mod_Area_broken.swift", calls[3])
        # A change of another probe may too.
        self.tree.probe("Mod/Area/fine", extra="// edited")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 7)
        # And its own source, which now compiles.
        with open(path, "w") as f:
            f.write(probe_source("Mod/Area/broken"))
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 8)
        self.assertIn("probes/probe_Mod_Area_broken.swift", calls[7])
        self.assertNotIn("status", self.tree.document("Mod/Area/broken"))

    def broken_and_fine(self, count):
        """`count` probes that do not compile and two that do, before and after them in id order."""
        broken = ["Mod/Area/broken%02d" % index for index in range(count)]
        for identifier in broken:
            self.tree.probe(identifier, extra="DOES_NOT_COMPILE")
        for identifier in ("Mod/Area/a_fine", "Mod/Area/z_fine"):
            self.tree.probe(identifier)
        return broken

    def staged(self, call):
        return sorted(path[len("probes/probe_"):-len(".swift")].replace("_", "/", 2) for path in call if path.startswith("probes/probe_Mod_Area_"))

    def excluded(self):
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            return sorted(json.load(f)["probes"])

    def test_probes_that_import_a_module_the_build_lacks_are_found_by_one_build(self):
        def fill(tree):
            for number in range(40):
                tree.probe("Mod/Area/lacks%02d" % number, extra="import Absent", held=number % 4 == 3)
            tree.probe("Mod/Area/asks", extra="#if canImport(Absent)\nimport Absent\n#endif")
            tree.probe("Mod/Area/mentions", extra="// import Absent")
            tree.probe("Mod/Area/other", extra="import AbsentToo")
            tree.probe("Mod/Area/wrong", extra="DOES_NOT_COMPILE")
            tree.probe("Mod/Area/good")
            names = ["Mod/Area/%s" % name for name in ["asks", "mentions", "other", "wrong", "good"] + ["lacks%02d" % number for number in range(40)]]
            return names

        whole = Tree(self)
        names = fill(whole)
        whole.run(kinds=("public", "holdout"))
        fill(self.tree)
        # One error a build: one build for each module that is missing, one for the other error, and one that succeeds.
        self.tree.mode("gateway", "first-error")
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            self.tree.run(kinds=("public", "holdout"))
        self.assertEqual(len(self.tree.gateway_calls()), 4)
        held = {"Mod/Area/lacks%02d" % number for number in range(3, 40, 4)}
        for name in names:
            self.assertEqual(self.tree.document(name, held=name in held), whole.document(name, held=name in held))
        statuses = {name: self.tree.document(name, held=name in held).get("status") for name in names}
        self.assertEqual({name for name, status in statuses.items() if status == "build_error"},
                         set(names) - {"Mod/Area/asks", "Mod/Area/mentions", "Mod/Area/good"})
        self.assertIn("conform: 39 more probes import a module that build 1 does not have\n", printed.getvalue())
        self.assertNotIn("lacks", printed.getvalue())

    def test_imports_of_one_declaration_of_a_missing_module_are_left_out_together(self):
        """678 probes import `CoreFoundation` by `import func CoreFoundation.name` only. Each took
        a build of its own, and the run stopped at its limit of builds with exit code 3."""
        imports = ("import func Absent.make", "import struct Absent.Thing", "@preconcurrency import func Absent.make", "import Absent")

        def fill(tree):
            for number in range(20):
                tree.probe("Mod/Area/lacks%02d" % number, extra=imports[number % 4])
            tree.probe("Mod/Area/asks", extra="#if canImport(Absent)\nimport func Absent.make\n#endif")
            tree.probe("Mod/Area/mentions", extra="// import func Absent.make")
            tree.probe("Mod/Area/good")

        whole = Tree(self)
        fill(whole)
        whole.run()
        fill(self.tree)
        self.tree.mode("gateway", "first-error")
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 2)
        self.assertIn("conform: 19 more probes import a module that build 1 does not have\n", printed.getvalue())
        for number in range(20):
            name = "Mod/Area/lacks%02d" % number
            self.assertEqual(self.tree.document(name).get("status"), "build_error")
            self.assertEqual(self.tree.document(name), whole.document(name))
        for name in ("asks", "mentions", "good"):
            self.assertNotEqual(self.tree.document("Mod/Area/" + name).get("status"), "build_error")

    def test_a_build_that_names_one_probe_at_a_time_is_repeated_until_every_one_is_left_out(self):
        """The compiler stops at the first source it cannot compile. On main 29 probes that do not
        compile took more failed builds than a limit of 16 allowed, and the run stopped with exit
        code 3 although nothing was wrong but those probes."""
        broken = self.broken_and_fine(20)
        self.tree.mode("gateway", "first-error")
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 21)
        # Each failed build leaves out exactly the probe it named, and the last one builds the rest.
        for index, call in enumerate(calls):
            self.assertEqual(self.staged(call), ["Mod/Area/a_fine"] + broken[index:] + ["Mod/Area/z_fine"], index)
        for identifier in broken:
            document = self.tree.document(identifier)
            self.assertEqual(document["status"], "build_error", identifier)
            self.assertEqual(document["detail"], "conformance/probes/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % identifier)
        for identifier in ("Mod/Area/a_fine", "Mod/Area/z_fine"):
            self.assertNotIn("status", self.tree.document(identifier))
            self.assertEqual(self.tree.document(identifier)["records"], [{"key": "k", "kind": "value", "value": 1}])
        self.assertEqual(self.excluded(), broken)
        # Known not to build, none of them is staged again.
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 22)
        self.assertEqual(self.staged(self.tree.gateway_calls()[-1]), ["Mod/Area/a_fine", "Mod/Area/z_fine"])

    def test_a_run_that_is_stopped_keeps_the_probes_it_found_not_to_compile(self):
        broken = self.broken_and_fine(6)
        self.tree.mode("gateway", "first-error until 4")
        self.assertEqual(self.tree.stop(self, runner.FAILED), "tools/build did not answer")
        self.assertEqual(len(self.tree.gateway_calls()), 5)
        self.assertEqual(self.excluded(), broken[:4])
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Mod", "Area", "a_fine.json")))
        # The next run starts from what the stopped one had found: two failed builds are left.
        self.tree.mode("gateway", "first-error")
        self.tree.run()
        calls = self.tree.gateway_calls()
        self.assertEqual(len(calls), 8)
        self.assertEqual(self.staged(calls[5]), ["Mod/Area/a_fine"] + broken[4:] + ["Mod/Area/z_fine"])
        self.assertEqual(self.staged(calls[7]), ["Mod/Area/a_fine", "Mod/Area/z_fine"])
        self.assertEqual(self.excluded(), broken)
        for identifier in broken:
            self.assertEqual(self.tree.document(identifier)["status"], "build_error", identifier)
            self.assertIn("conformance/probes/%s.swift:2:5: error: " % identifier, self.tree.document(identifier)["detail"])
        self.assertNotIn("status", self.tree.document("Mod/Area/z_fine"))
        # What a stopped run kept is of the sources it was found on: a change tries every probe again.
        self.tree.probe("Mod/Area/a_fine", extra="// edited")
        self.tree.mode("gateway", "first-error until 9")
        self.tree.stop(self, runner.FAILED)
        self.assertEqual(self.staged(self.tree.gateway_calls()[8]), ["Mod/Area/a_fine"] + broken + ["Mod/Area/z_fine"])

    def budgeted(self, builds=None, seconds=None, clock=None):
        """Runs a runner with the given budget of builds. Returns the stop (None for a run that
        finished) and what the run printed on standard error."""
        import contextlib
        import io
        made = self.tree.new_runner()
        if builds is not None:
            made.max_builds = builds
        if seconds is not None:
            made.max_build_seconds = seconds
        if clock is not None:
            made.clock = clock
        printed, stop = io.StringIO(), None
        with contextlib.redirect_stderr(printed):
            try:
                made.run().close()
            except runner.Stop as caught:
                stop = caught
        return stop, printed.getvalue()

    def test_a_run_asks_for_no_more_builds_than_its_budget_and_says_how_far_it_got(self):
        """When every probe stops compiling, a failed build still names one at a time: the run
        ends with the number of builds, not after one build for every probe."""
        broken = ["Mod/Area/broken%02d" % index for index in range(12)]
        for identifier in broken:
            self.tree.probe(identifier, extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "first-error")
        stop, printed = self.budgeted(builds=4, clock=lambda: 40.0)
        self.assertEqual((stop.status, stop.message), (runner.FAILED, (
            "the build still fails after 1 builds of parts and 4 of the search in 0 seconds, with 5 of the 12 probes left out so far because they do not "
            "compile; one run asks for at most 4 builds of the search, beside the first of each part, and for none after 3600 seconds. The probes found are kept, so the "
            "next run goes on from them; when that many probes do not compile, look for a cause they share\nFirst failing build:\n"
            "conformance/probes/Mod/Area/broken00.swift:2:5: error: cannot find 'missingAPI' in scope")))
        self.assertEqual(len(self.tree.gateway_calls()), 5)
        self.assertEqual(printed, "".join("conform: build %d failed; %d of 12 probes are left out so far because they do not compile\n" % (n, n)
                                          for n in range(1, 6)))
        self.assertEqual(self.excluded(), broken[:5])
        # Nothing of the stopped run stays in the stage, and no result was written.
        self.assertEqual([name for _, _, names in os.walk(self.tree.runner.stage) for name in names if name not in runner.STAGE_KEPT], [])
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Mod", "Area", "broken00.json")))
        # The budget is one run's: the next goes on from what was kept, and one build fewer than it needs stops it again.
        stop, _ = self.budgeted(builds=6)
        self.assertIn("after 1 builds of parts and 6 of the search", stop.message)
        self.assertIn("with 12 of the 12 probes left out", stop.message)
        self.assertEqual(len(self.tree.gateway_calls()), 12)
        stop, printed = self.budgeted(builds=1)
        self.assertEqual((stop, printed), (None, ""))
        self.assertEqual(len(self.tree.gateway_calls()), 13)
        for identifier in broken:
            self.assertEqual(self.tree.document(identifier)["status"], "build_error", identifier)

    def test_a_build_limit_reports_the_initial_shared_command_failure(self):
        self.tree.probe("Mod/Area/link", extra="LINKS_BADLY")
        stop, _ = self.budgeted(builds=0, clock=lambda: 40.0)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertIn("one run asks for at most 0 builds of the search", stop.message)
        self.assertTrue(stop.message.endswith("First failing build:\nerror: link command failed with exit code 1\n/usr/bin/ld: undefined reference"))
        self.assertEqual(len(self.tree.gateway_calls()), 1)

    def test_a_run_asks_for_no_build_after_the_time_its_builds_may_take(self):
        broken = self.broken_and_fine(6)
        self.tree.mode("gateway", "first-error")
        times = iter(range(1000, 100000, 100))
        stop, printed = self.budgeted(seconds=250, clock=lambda: float(next(times)))
        # Builds at 0, 100, and 200 seconds; at 300 none is asked for.
        self.assertEqual((stop.status, stop.message), (runner.FAILED, (
            "the build still fails after 1 builds of parts and 2 of the search in 300 seconds, with 3 of the 8 probes left out so far because they do not "
            "compile; one run asks for at most 400 builds of the search, beside the first of each part, and for none after 250 seconds. The probes found are kept, so the "
            "next run goes on from them; when that many probes do not compile, look for a cause they share\nFirst failing build:\n"
            "conformance/probes/Mod/Area/broken00.swift:2:5: error: cannot find 'missingAPI' in scope")))
        self.assertEqual(len(self.tree.gateway_calls()), 3)
        self.assertEqual(printed.count("\n"), 3)
        self.assertEqual(self.excluded(), broken[:3])
        # A build that is asked for exactly when the time is up is still asked for.
        times = iter(range(0, 100000, 100))
        stop, _ = self.budgeted(seconds=300, clock=lambda: float(next(times)))
        self.assertEqual((stop, len(self.tree.gateway_calls())), (None, 7))

    def test_the_builds_of_the_search_by_halving_count_toward_the_budget(self):
        names = ["p%d" % index for index in range(7)]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra={"p2": "// UNPLACED HostError", "p5": "// LINKS_BADLY"}.get(name, ""))
        stop, printed = self.budgeted()
        needed = len(self.tree.gateway_calls())
        self.assertEqual((stop, printed.count("\n")), (None, 2))
        self.assertGreater(needed, 7)
        # The same search on changed sources with too few builds: it stops inside the second search.
        self.tree.probe("Mod/Area/p0", extra="// edited")
        stop, printed = self.budgeted(builds=needed - 4)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertIn("the build still fails after 1 builds of parts and %d of the search in " % (needed - 4), stop.message)
        self.assertIn(", with 1 of the 7 probes left out so far", stop.message)
        self.assertEqual(len(self.tree.gateway_calls()), 2 * needed - 3)
        self.assertEqual(printed.count("\n"), 1)
        self.assertEqual(self.excluded(), ["Mod/Area/p2"])
        stop, _ = self.budgeted(builds=needed - 1)
        self.assertIsNone(stop)
        self.assertEqual(self.excluded(), ["Mod/Area/p2", "Mod/Area/p5"])

    def test_the_budget_of_a_run_is_what_the_readme_states(self):
        self.assertEqual((runner.Runner.max_builds, runner.Runner.max_build_seconds), (400, 3600.0))
        with open(os.path.join(HERE, "README.md")) as f:
            self.assertIn("One run asks for at most 400 builds of its search for the probes that do not compile, beside the\n"
                          "first build of each part (\"Parts\"; a run of one build has one part), and for none of them once\n"
                          "3600 seconds have passed since it asked for the first; a build already asked for is waited for.", f.read())

    def test_the_tests_of_the_judges_cannot_build_through_the_real_gateway(self):
        """Under tools/conform --selftest a runner that was given no stand-in for the gateway
        stops before it touches the tree; the same runner outside the tests goes on to the build."""
        import unittest.mock
        self.tree.probe("Mod/Area/fine")
        self.tree.write("tools/build", "#!/bin/sh\necho asked >> \"$(dirname \"$0\")/asked\"\nexit 4\n")
        os.chmod(self.tree.path("tools", "build"), 0o755)
        real = runner.Runner(self.tree.root, registry=self.tree.runner.registry, limiter=[])
        self.assertEqual(real.gateway, [self.tree.path("tools", "build")])
        with unittest.mock.patch.dict(os.environ, {runner.SELFTEST: "1"}):
            with self.assertRaises(runner.Stop) as caught:
                real.run()
            self.assertEqual(caught.exception.status, runner.FAILED)
            self.assertIn("a test of the judges asked for a build through tools/build (NASHI_CONFORM_SELFTEST is set)", caught.exception.message)
            self.assertFalse(os.path.exists(self.tree.path(".build")))
            self.assertFalse(os.path.exists(self.tree.path("tools", "asked")))
            # A stand-in for the gateway is what a test is to use, and it runs.
            self.tree.run()
            self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        environment = {key: value for key, value in os.environ.items() if key != runner.SELFTEST}
        with unittest.mock.patch.dict(os.environ, environment, clear=True):
            with self.assertRaises(runner.Stop) as caught:
                real.run()
        self.assertEqual((caught.exception.status, caught.exception.message), (runner.FAILED, "tools/build did not answer"))
        self.assertTrue(os.path.exists(self.tree.path("tools", "asked")))

    def test_a_list_of_excluded_probes_that_cannot_be_used_is_ignored_and_replaced(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.run()
        cache = self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")
        for text in ("{", "[]", json.dumps({"cache": 1, "signature": "x", "probes": {"Mod/Area/broken": 3}}), json.dumps({"cache": 2, "signature": "x", "probes": {}})):
            with open(cache, "w") as f:
                f.write(text)
            before = len(self.tree.gateway_calls())
            self.tree.run()
            self.assertEqual(len(self.tree.gateway_calls()), before + 2, text)
            with open(cache) as f:
                self.assertEqual(sorted(json.load(f)["probes"]), ["Mod/Area/broken"])
        os.unlink(cache)
        os.symlink(self.tree.path("gateway"), cache)
        self.tree.run()
        self.assertFalse(os.path.islink(cache))
        with open(self.tree.path("gateway")) as f:
            self.assertEqual(f.read(), GATEWAY)

    def test_an_error_outside_the_probes_stops_the_run_and_blames_no_probe(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        self.tree.probe("Mod/Area/fine", extra="// edited")
        self.tree.mode("gateway", "stray")
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn("the build fails outside the probes", message)
        self.assertIn("Sources/Foundation/Thing.swift:7:3: error: broken elsewhere", message)
        self.assertNotIn("missingAPI", message)
        # The results of the earlier run are gone: they are not results of this tree.
        for public in (False, True):
            with self.assertRaises(FileNotFoundError):
                self.tree.result("Mod/Area/fine", public=public)
            with self.assertRaises(FileNotFoundError):
                self.tree.result("Mod/Area/broken", public=public)

    def test_a_build_that_cannot_be_used_stops_the_run(self):
        self.tree.probe("Mod/Area/fine")
        expected = {"no-answer": "tools/build did not answer", "garbage": "is not JSON", "no-host": "left no host at .build/debug/ProbeHost",
                    "silent-failure": "without an error tools/build could place; its log is %s" % self.tree.path("link.log"),
                    "no-log": "the build failed, and the build log cannot be examined",
                    "bad-diagnostic": "holds a diagnostic that is not one", "stray-in-stage": "an error in the stage that is about no probe",
                    "mismatch": "does not fit its answer"}
        for mode, text in expected.items():
            self.tree.mode("gateway", mode)
            self.assertIn(text, self.tree.stop(self, runner.FAILED), mode)
        made = runner.Runner(self.tree.root, gateway=[self.tree.path("missing")], registry=self.tree.runner.registry, limiter=[])
        with self.assertRaises(runner.Stop) as caught:
            made.run()
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("cannot be run", caught.exception.message)

    def test_a_self_check_probe_that_does_not_build_stops_the_run(self):
        path = self.tree.path("conformance", "ProbeKit", "Linux", "SelfProbes", "ProbeKitSelfTest", "Host", "ok.swift")
        with open(path, "a") as f:
            f.write("// DOES_NOT_COMPILE\n")
        self.assertIn("the runner's own probes do not build", self.tree.stop(self, runner.FAILED))
        os.unlink(path)
        self.assertIn("ok.swift cannot be examined", self.tree.stop(self, runner.FAILED))

    def test_the_stage_follows_the_tree_and_is_taken_away_after_every_run(self):
        self.tree.probe("Mod/Area/stays")
        gone = self.tree.probe("Mod/Area/goes")
        stage = self.tree.path("conformance", "ProbeKit", "Linux", "Stage")
        kept = {".gitignore": "/*\n", "Stage.swift": "// what git keeps\n"}
        for name, text in kept.items():
            self.tree.write("conformance/ProbeKit/Linux/Stage/" + name, text)
        before = {name: os.stat(os.path.join(stage, name)) for name in kept}
        self.tree.run()
        self.assertEqual(sorted(path for path in self.tree.gateway_calls()[-1] if "Mod_" in path), ["probes/probe_Mod_Area_goes.swift", "probes/probe_Mod_Area_stays.swift"])
        self.assertEqual(sorted(os.listdir(stage)), sorted(kept))
        # What an earlier run that was killed, or anyone else, left there is not built.
        os.unlink(gone)
        self.tree.write("conformance/ProbeKit/Linux/Stage/probes/probe_Mod_Area_goes.swift", probe_source("Mod/Area/goes", extra="DOES_NOT_COMPILE"))
        self.tree.write("conformance/ProbeKit/Linux/Stage/probes/junk.swift", "junk")
        self.tree.write("conformance/ProbeKit/Linux/Stage/other/deep/junk.swift", "junk")
        self.tree.write("conformance/ProbeKit/Linux/Stage/junk.swift", "junk")
        os.symlink(self.tree.path("gateway"), os.path.join(stage, "probes", "link.swift"))
        os.symlink(self.tree.root, os.path.join(stage, "linked"))
        os.mkdir(os.path.join(stage, "probes", "probe_Mod_Area_new.swift"))
        self.tree.probe("Mod/Area/new")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 2)
        self.assertEqual(sorted(path for path in self.tree.gateway_calls()[-1] if "Mod_" in path or "junk" in path or "link" in path),
                         ["probes/probe_Mod_Area_new.swift", "probes/probe_Mod_Area_stays.swift"])
        self.assertEqual(sorted(os.listdir(stage)), sorted(kept))
        for name, text in kept.items():
            after = os.stat(os.path.join(stage, name))
            self.assertEqual((before[name].st_ino, before[name].st_mtime_ns), (after.st_ino, after.st_mtime_ns))
            with open(os.path.join(stage, name)) as f:
                self.assertEqual(f.read(), text)
        self.assertNotIn("status", self.tree.document("Mod/Area/new"))
        with open(self.tree.path("gateway")) as f:
            self.assertEqual(f.read(), GATEWAY)

    def test_the_stage_is_taken_away_when_the_run_stops_or_is_ended(self):
        self.tree.probe("Mod/Area/fine")
        stage = self.tree.path("conformance", "ProbeKit", "Linux", "Stage")
        for mode, text in (("stray", "fails outside the probes"), ("no-host", "left no host"), ("terminate", "the run was ended by signal 15")):
            self.tree.mode("gateway", mode)
            earlier = len(self.tree.gateway_calls()) if os.path.exists(self.tree.path("gateway.calls")) else 0
            self.assertIn(text, self.tree.stop(self, runner.FAILED), mode)
            self.assertIn("probes/probe_Mod_Area_fine.swift", self.tree.gateway_calls()[earlier])
            self.assertEqual(os.listdir(stage), [], mode)
        self.tree.mode("gateway", "")
        self.tree.mode("host", "break-self-ok")
        self.tree.stop(self, runner.FAILED)
        self.assertEqual(os.listdir(stage), [])
        # The run holds neither the lock nor the signal after it.
        import signal
        self.assertEqual(signal.getsignal(signal.SIGTERM), signal.SIG_DFL)
        other = os.open(self.tree.path(".build", "conform", "runner.lock"), os.O_RDWR)
        self.addCleanup(os.close, other)
        fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)

    def staged_probes(self):
        return [sorted(path[len("probes/probe_Mod_Area_"):-len(".swift")] for path in call if "Mod_Area" in path) for call in self.tree.gateway_calls()]

    def test_a_probe_the_compiler_crashed_on_is_tried_alone_before_any_search(self):
        names = ["p%02d" % index for index in range(40)]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra={"p07": "// CRASHES_ON p07", "p31": "// CRASHES_ON p31"}.get(name, ""))
        self.tree.run()
        self.assertEqual({name for name in names if self.tree.document("Mod/Area/" + name).get("status") == "build_error"}, {"p07", "p31"})
        self.assertRegex(self.tree.document("Mod/Area/p31")["detail"], "^the build fails with this probe and builds without it, .*\n(?s:.)*Segmentation fault")
        without = [name for name in names if name != "p07"]
        self.assertEqual(self.staged_probes(), [names, [], ["p07"], without, [], ["p31"], [name for name in without if name != "p31"]])

    def test_a_probe_the_compiler_names_and_compiles_alone_is_not_left_out_for_it(self):
        names = ["p%d" % index for index in range(7)]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra={"p5": "// CRASHES_ON p1"}.get(name, ""))
        self.tree.run()
        self.assertEqual({name for name in names if self.tree.document("Mod/Area/" + name).get("status") == "build_error"}, {"p5"})
        self.assertEqual(self.staged_probes()[:3], [names, [], ["p1"]])

    def test_two_probes_that_crash_the_compiler_only_together_are_searched_for_as_before(self):
        names = ["p%d" % index for index in range(7)]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra={"p2": "// CRASHES_ON p2 WITH p4"}.get(name, ""))
        self.tree.run()
        self.assertEqual({name for name in names if self.tree.document("Mod/Area/" + name).get("status") == "build_error"}, {"p4"})

    def test_a_probe_that_breaks_the_build_outside_its_source_is_found_and_left_out(self):
        names = ["p%d" % index for index in range(7)]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra={"p2": "// UNPLACED HostError", "p5": "// LINKS_BADLY"}.get(name, ""))
        self.tree.run()
        documents = {name: self.tree.document("Mod/Area/" + name) for name in names}
        self.assertEqual({name: document.get("status", "ok") for name, document in documents.items()},
                         dict({name: "ok" for name in names}, p2="build_error", p5="build_error"))
        self.assertEqual(documents["p2"]["detail"], "the build fails with this probe and builds without it, and the compiler places the error in no probe\n"
                         "conformance/ProbeKit/Linux/Host/main.swift:23:8: error: invalid redeclaration of 'HostError'")
        self.assertEqual(documents["p5"]["detail"], "the build fails with this probe and builds without it, and the compiler places the error in no probe\n"
                         "error: link command failed with exit code 1\n/usr/bin/ld: undefined reference")
        # The build without any probe of the tree is tried once for each, and a build that succeeds is the last.
        staged = [sorted(path[len("probes/probe_Mod_Area_"):-len(".swift")] for path in call if "Mod_Area" in path) for call in self.tree.gateway_calls()]
        self.assertEqual(staged.count([]), 2)
        self.assertEqual(staged[-1], ["p0", "p1", "p3", "p4", "p6"])
        # Known not to build, they are not staged again.
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), len(staged) + 1)
        self.assertEqual(self.tree.document("Mod/Area/p2")["status"], "build_error")

    def test_a_probe_alone_that_breaks_the_build_outside_its_source_is_left_out(self):
        self.tree.probe("Mod/Area/only", extra="// UNPLACED Stage")
        self.tree.run()
        self.assertEqual(self.tree.document("Mod/Area/only")["status"], "build_error")
        self.assertIn("invalid redeclaration of 'Stage'", self.tree.document("Mod/Area/only")["detail"])

    def test_a_stage_that_is_not_a_directory_of_the_runner_stops_the_run(self):
        elsewhere = self.tree.path("elsewhere")
        os.mkdir(elsewhere)
        os.symlink(elsewhere, self.tree.path("conformance", "ProbeKit", "Linux", "Stage"))
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn("conformance/ProbeKit/Linux/Stage is a symbolic link, where the runner keeps a directory", message)
        self.assertEqual(os.listdir(elsewhere), [])


class EarlierExclusions(RunnerCase):
    """What becomes of the probes an earlier run left out when anything has changed since
    (.claude/agents/nashi-implementer.md R57): each is tried again, none is left out before a
    build of the run has named it, and the builds that try them are few."""

    def staged(self, call):
        """The probes of Mod/Area a build was asked for: those staged first, and the others."""
        return tuple(sorted(path[len(prefix):-len(".swift")] for path in call if path.startswith(prefix)) for prefix in ("again/probe_Mod_Area_", "probes/probe_Mod_Area_"))

    def list(self):
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            kept = json.load(f)
        self.assertEqual(sorted(kept), ["cache", "carried", "earlier", "found", "probes", "signature", "sources"])
        self.assertEqual(sorted(kept["found"]), sorted(kept["probes"]))
        return sorted(kept["probes"]), kept["earlier"]

    def run_printing(self):
        import contextlib
        import io
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            self.tree.run()
        return printed.getvalue()

    def statuses(self, names):
        return {name: self.tree.document("Mod/Area/" + name).get("status", "ok") for name in names}

    def change_the_package(self):
        """A change of what every probe is compiled against."""
        self.tree.write("Sources/Api.swift", "// the API\n")

    def test_the_probes_an_earlier_run_left_out_are_staged_first_and_named_together(self):
        """On main every run after a change found the probes that do not compile from nothing,
        a few to a failed build: 39 failed builds for 114 probes."""
        names = ["p%02d" % index for index in range(48)]
        broken = [name for index, name in enumerate(names) if index % 8 == 3]
        fine = [name for name in names if name not in broken]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra="DOES_NOT_COMPILE" if name in broken else "")
        self.tree.mode("gateway", "waves 8")
        self.assertEqual(self.run_printing().count("\n"), 6)
        # From nothing: one failed build for each of the six, and the build of the rest.
        calls = self.tree.gateway_calls()
        self.assertEqual([self.staged(call) for call in calls], [([], sorted(fine + broken[index:])) for index in range(7)])
        self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken], []))
        self.change_the_package()
        printed = self.run_printing()
        # Every probe is tried where it always lies, and the failed build gets to one of the
        # six; the other five are then staged first, and one build names them all.
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[7:]], [([], names), (broken[1:], fine), ([], fine)])
        self.assertEqual(printed, "conform: build 1 failed; 1 of 48 probes are left out so far because they do not compile\n"
                                  "conform: 5 probes that an earlier run left out are staged first from here on\n"
                                  "conform: build 2 failed; 6 of 48 probes are left out so far because they do not compile\n")
        self.assertEqual(self.statuses(names), dict({name: "ok" for name in fine}, **{name: "build_error" for name in broken}))
        for name in broken:
            self.assertEqual(self.tree.document("Mod/Area/" + name)["detail"], "conformance/probes/Mod/Area/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % name)
        self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken], []))
        self.assertEqual(os.listdir(self.tree.runner.stage), [])
        # Nothing has changed since: none of them is staged, and one build is enough.
        self.assertEqual(self.run_printing(), "")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[10:]], [([], fine)])

    def test_a_probe_an_earlier_run_left_out_that_compiles_again_runs(self):
        for name, extra in (("b0", "DOES_NOT_COMPILE"), ("b1", "NEEDS_API"), ("b2", "DOES_NOT_COMPILE"), ("fine", "")):
            self.tree.probe("Mod/Area/" + name, extra=extra)
        self.tree.mode("gateway", "first-error")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 4)
        self.assertEqual(self.statuses(("b0", "b1", "b2", "fine")), {"b0": "build_error", "b1": "build_error", "b2": "build_error", "fine": "ok"})
        self.assertEqual(self.list(), (["Mod/Area/b0", "Mod/Area/b1", "Mod/Area/b2"], []))
        # Its own source is as it was; what it is compiled against now has what it lacked.
        self.change_the_package()
        self.tree.run()
        # The failed builds name b0 and then b2, and never b1: the build that succeeds with it says that it compiles.
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[4:]],
                         [([], ["b0", "b1", "b2", "fine"]), (["b1", "b2"], ["fine"]), (["b1"], ["fine"])])
        self.assertEqual(self.statuses(("b0", "b1", "b2", "fine")), {"b0": "build_error", "b1": "ok", "b2": "build_error", "fine": "ok"})
        self.assertEqual(self.tree.document("Mod/Area/b1")["records"], [{"key": "k", "kind": "value", "value": 1}])
        self.assertEqual(self.tree.document("Mod/Area/b2")["detail"], "conformance/probes/Mod/Area/b2.swift:2:5: error: cannot find 'missingAPI' in scope")
        self.assertEqual(self.list(), (["Mod/Area/b0", "Mod/Area/b2"], []))
        self.assertEqual(self.tree.judged()["Mod/Area/b1"][0], "NO_GOLDEN")
        self.assertEqual(os.listdir(self.tree.runner.stage), [])

    def test_a_probe_that_compiles_again_runs_when_the_failed_build_named_every_other(self):
        for name, extra in (("b0", "DOES_NOT_COMPILE"), ("b1", "NEEDS_API"), ("fine", "")):
            self.tree.probe("Mod/Area/" + name, extra=extra)
        self.tree.run()
        self.assertEqual(self.statuses(("b0", "b1")), {"b0": "build_error", "b1": "build_error"})
        self.change_the_package()
        self.tree.run()
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[2:]], [([], ["b0", "b1", "fine"]), (["b1"], ["fine"])])
        self.assertEqual(self.statuses(("b0", "b1", "fine")), {"b0": "build_error", "b1": "ok", "fine": "ok"})
        # And one that stops compiling again is found again.
        os.unlink(self.tree.path("Sources", "Api.swift"))
        self.tree.run()
        self.assertEqual(self.statuses(("b0", "b1", "fine")), {"b0": "build_error", "b1": "build_error", "fine": "ok"})
        self.assertEqual(self.list(), (["Mod/Area/b0", "Mod/Area/b1"], []))

    def test_every_earlier_exclusion_that_compiles_again_runs_after_one_build(self):
        for name in ("b0", "b1"):
            self.tree.probe("Mod/Area/" + name, extra="NEEDS_API")
        self.tree.run()
        self.assertEqual(self.statuses(("b0", "b1")), {"b0": "build_error", "b1": "build_error"})
        self.change_the_package()
        self.assertEqual(self.run_printing(), "")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[2:]], [([], ["b0", "b1"])])
        self.assertEqual(self.statuses(("b0", "b1")), {"b0": "ok", "b1": "ok"})
        self.assertEqual(self.list(), ([], []))

    def test_a_stopped_run_keeps_the_earlier_exclusions_it_did_not_get_to_and_none_as_found(self):
        broken = ["b0", "b1", "b2", "b3"]
        for name in broken:
            self.tree.probe("Mod/Area/" + name, extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 2)
        self.change_the_package()
        self.tree.mode("gateway", "first-error until 4")
        self.assertEqual(self.tree.stop(self, runner.FAILED), "tools/build did not answer")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[2:]],
                         [([], broken + ["fine"]), (["b1", "b2", "b3"], ["fine"]), (["b2", "b3"], ["fine"])])
        # Found on this package are the two a build of this run named; the other two are only an earlier run's.
        self.assertEqual(self.list(), (["Mod/Area/b0", "Mod/Area/b1"], ["Mod/Area/b2", "Mod/Area/b3"]))
        self.assertEqual(os.listdir(self.tree.runner.stage), [])
        self.tree.mode("gateway", "first-error")
        self.tree.run()
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[5:]], [([], ["b2", "b3", "fine"]), (["b3"], ["fine"]), ([], ["fine"])])
        self.assertEqual(self.statuses(broken + ["fine"]), dict({name: "build_error" for name in broken}, fine="ok"))
        self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken], []))

    def test_a_run_without_the_holdout_keeps_what_is_known_of_its_probes_for_the_run_that_builds_them(self):
        """A merge runs the public probes and then both sets, on one tree: what either run
        found holds for the other, and neither finds it again by a failed build."""
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/held_fine", held=True)
        both = (runner.PUBLIC, runner.HOLDOUT)
        self.tree.mode("gateway", "first-error")
        self.tree.run(kinds=both)
        self.assertEqual(len(self.tree.gateway_calls()), 3)
        self.assertEqual(self.list(), (["Mod/Area/broken", "Mod/Area/" + SECRET], []))
        for kinds, held in ((None, 0), (both, 1), (None, 0), (both, 1)):
            before = len(self.tree.gateway_calls())
            for name in ("broken", "fine"):
                os.unlink(self.tree.path(".build", "conform", "results", "Mod", "Area", name + ".json"))
            self.assertEqual(self.run_printing() if kinds is None else self.printing(kinds), "")
            calls = self.tree.gateway_calls()[before:]
            self.assertEqual([(len([path for path in call if path.startswith("conformance/holdout/held_")]), self.staged(call)) for call in calls], [(held, ([], ["fine"]))])
            self.assertEqual([path for call in calls for path in call if "again" in path], [])
            self.assertEqual(self.list(), (["Mod/Area/broken", "Mod/Area/" + SECRET], []))
            self.assertEqual(self.statuses(("broken", "fine")), {"broken": "build_error", "fine": "ok"})
        self.assertEqual(self.tree.document("Mod/Area/" + SECRET, held=True)["status"], "build_error")
        self.assertIn("cannot find 'missingAPI'", self.tree.document("Mod/Area/" + SECRET, held=True)["detail"])
        self.assertNotIn("status", self.tree.document("Mod/Area/held_fine", held=True))

    def printing(self, kinds):
        import contextlib
        import io
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            self.tree.run(kinds=kinds)
        return printed.getvalue()

    def test_a_holdout_exclusion_is_tried_again_by_the_run_that_builds_it_after_the_package_changed(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="NEEDS_API")
        both = (runner.PUBLIC, runner.HOLDOUT)
        self.tree.run(kinds=both)
        self.assertEqual(self.list(), (["Mod/Area/broken", "Mod/Area/" + SECRET], []))
        # A run that builds no holdout probe cannot say what the change did to this one, and does not keep it as found.
        self.change_the_package()
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/broken"], ["Mod/Area/" + SECRET]))
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/broken"], ["Mod/Area/" + SECRET]))
        before = len(self.tree.gateway_calls())
        self.tree.run(kinds=both)
        self.assertEqual([len([path for path in call if path.startswith("conformance/holdout/held_")]) for call in self.tree.gateway_calls()[before:]], [1])
        self.assertNotIn("status", self.tree.document("Mod/Area/" + SECRET, held=True))
        self.assertEqual(self.list(), (["Mod/Area/broken"], []))

    def many(self):
        """48 probes of which six do not compile, found by a first run, with the build as the
        compiler does it. Returns all names, the six, and the others."""
        names = ["p%02d" % index for index in range(48)]
        broken = [name for index, name in enumerate(names) if index % 8 == 3]
        for name in names:
            self.tree.probe("Mod/Area/" + name, extra="DOES_NOT_COMPILE" if name in broken else "")
        self.tree.mode("gateway", "waves 8")
        self.tree.run()
        self.assertEqual(len(self.tree.gateway_calls()), 7)
        return names, broken, [name for name in names if name not in broken]

    def test_after_a_change_of_another_probe_the_exclusions_cost_one_failed_build(self):
        """An area-loop commit changes probes and nothing the others are compiled against: on
        main each of them was then found again, a few to a failed build."""
        names, broken, fine = self.many()
        self.tree.probe("Mod/Area/p00", extra="// edited")
        self.tree.probe("Mod/Area/p99")
        printed = self.run_printing()
        # The first build tries every one, and gets to one of the six; the other five keep what the earlier run found.
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[7:]], [([], names + ["p99"]), ([], fine + ["p99"])])
        self.assertEqual(printed, "conform: build 1 failed; 6 of 49 probes are left out so far because they do not compile\n"
                                  "conform: 5 of them were not named by this build and stay left out as an earlier run found them, "
                                  "their sources and the package being as they were\n")
        self.assertEqual(self.statuses(names + ["p99"]), dict({name: "ok" for name in fine + ["p99"]}, **{name: "build_error" for name in broken}))
        for name in broken:
            self.assertEqual(self.tree.document("Mod/Area/" + name)["detail"], "conformance/probes/Mod/Area/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % name)
        self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken], []))
        # The list is now of this tree: the next run stages none of them.
        self.assertEqual(self.run_printing(), "")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[9:]], [([], fine + ["p99"])])

    def test_a_kept_exclusion_whose_own_source_changed_is_tried_until_a_build_names_it_or_it_runs(self):
        names, broken, fine = self.many()
        # Two of the six are edited: one compiles now, one still does not. Neither may be taken from the list.
        self.tree.probe("Mod/Area/" + broken[4])
        self.tree.probe("Mod/Area/" + broken[5], extra="DOES_NOT_COMPILE // edited")
        self.run_printing()
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[7:]],
                         [([], names), (broken[4:], fine), ([broken[4]], fine)])
        self.assertEqual(self.statuses(names), dict({name: "ok" for name in fine + [broken[4]]}, **{name: "build_error" for name in broken[:4] + [broken[5]]}))
        self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken[:4] + [broken[5]]], []))

    def test_every_kept_exclusion_runs_when_the_first_build_after_a_change_succeeds(self):
        for name in ("b0", "b1"):
            self.tree.probe("Mod/Area/" + name, extra="NEEDS_DECLARATION")
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/b0", "Mod/Area/b1"], []))
        self.assertEqual(self.statuses(("b0", "b1")), {"b0": "build_error", "b1": "build_error"})
        # Another probe now declares what they lacked; their sources and the package are as they were.
        self.tree.probe("Mod/Area/fine", extra="// PROVIDES_IT")
        self.assertEqual(self.run_printing(), "")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[2:]], [([], ["b0", "b1", "fine"])])
        self.assertEqual(self.statuses(("b0", "b1", "fine")), {"b0": "ok", "b1": "ok", "fine": "ok"})
        self.assertEqual(self.list(), ([], []))

    def test_a_kept_exclusion_that_only_another_probe_lets_compile_stays_until_a_build_gets_to_it(self):
        """What README.md states as the one case in which the list decides for a probe that no
        build of the run named."""
        self.tree.probe("Mod/Area/a_broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/b_needs", extra="NEEDS_DECLARATION")
        self.tree.probe("Mod/Area/fine")
        self.tree.mode("gateway", "first-error")
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/a_broken", "Mod/Area/b_needs"], []))
        self.tree.probe("Mod/Area/fine", extra="// PROVIDES_IT")
        self.run_printing()
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[3:]], [([], ["a_broken", "b_needs", "fine"]), ([], ["fine"])])
        self.assertEqual(self.statuses(("a_broken", "b_needs")), {"a_broken": "build_error", "b_needs": "build_error"})
        # A change of its own source has it tried until a build names it, and none does.
        self.tree.probe("Mod/Area/b_needs", extra="NEEDS_DECLARATION // edited")
        self.run_printing()
        self.assertEqual(self.statuses(("a_broken", "b_needs", "fine")), {"a_broken": "build_error", "b_needs": "ok", "fine": "ok"})
        self.assertEqual(self.list(), (["Mod/Area/a_broken"], []))

    def test_a_list_of_the_former_format_gives_the_probes_to_try_again(self):
        names, broken, fine = self.many()
        cache = self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")
        with open(cache) as f:
            kept = json.load(f)
        for former in ({"cache": 1, "signature": kept["signature"], "probes": kept["probes"]},
                       {"cache": 1, "signature": "x", "probes": {"Mod/Area/" + broken[0]: "old"}, "earlier": ["Mod/Area/" + name for name in broken[1:]]}):
            with open(cache, "w") as f:
                json.dump(former, f)
            before = len(self.tree.gateway_calls())
            printed = self.run_printing()
            self.assertNotIn("ignored", printed)
            # None is left out before a build names it, and the six take two failed builds, not six.
            self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[before:]], [([], names), (broken[1:], fine), ([], fine)])
            self.assertEqual(self.list(), (["Mod/Area/" + name for name in broken], []))
            self.assertEqual(self.tree.document("Mod/Area/" + broken[0])["detail"],
                             "conformance/probes/Mod/Area/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % broken[0])
        # A list that says it is of the former format and holds what only this one has is of neither.
        with open(cache, "w") as f:
            json.dump(dict(kept, cache=1), f)
        self.assertIn("is not in the runner's format; it is ignored and written again\n", self.run_printing())

    def test_a_probe_found_by_halving_is_kept_only_for_the_same_build(self):
        """The compiler placed its error in no probe, so what it failed on is the whole build."""
        self.tree.probe("Mod/Area/collides", extra="// UNPLACED HostError")
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        first = len(self.tree.gateway_calls())
        self.assertEqual(self.list(), (["Mod/Area/collides"], []))
        self.tree.run()
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[first:]], [([], ["fine"])])
        # Another probe changed: nothing of the list holds for it, and it is searched for again.
        self.tree.probe("Mod/Area/fine", extra="// edited")
        self.assertEqual(self.run_printing(), "conform: build 3 failed; 1 of 2 probes are left out so far because they do not compile\n")
        self.assertEqual(self.staged(self.tree.gateway_calls()[first + 1]), ([], ["collides", "fine"]))
        self.assertEqual((first, len(self.tree.gateway_calls())), (4, 9))
        self.assertEqual(self.statuses(("collides", "fine")), {"collides": "build_error", "fine": "ok"})

    def test_a_probe_that_left_the_tree_leaves_the_list(self):
        gone = self.tree.probe("Mod/Area/gone", extra="DOES_NOT_COMPILE")
        held = self.tree.probe("Mod/Area/" + SECRET, held=True, extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/stays", extra="DOES_NOT_COMPILE")
        self.tree.run(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertEqual(self.list(), (["Mod/Area/gone", "Mod/Area/stays", "Mod/Area/" + SECRET], []))
        os.unlink(gone)
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/stays", "Mod/Area/" + SECRET], []))
        os.unlink(held)
        self.tree.run()
        self.assertEqual(self.list(), (["Mod/Area/stays"], []))

    def test_a_list_whose_earlier_probes_cannot_be_used_is_ignored_and_one_without_them_is_used(self):
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        cache = self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")
        with open(cache) as f:
            kept = json.load(f)
        for earlier in ("Mod/Area/broken", [3], {"Mod/Area/broken": ""}, None):
            with open(cache, "w") as f:
                json.dump(dict(kept, earlier=earlier), f)
            before = len(self.tree.gateway_calls())
            self.assertEqual(self.run_printing(), "conform: the list of probes that do not build is not in the runner's format; it is ignored and written again\n"
                                                  "conform: build 1 failed; 1 of 2 probes are left out so far because they do not compile\n", earlier)
            self.assertEqual(len(self.tree.gateway_calls()), before + 2, earlier)
            self.assertEqual(self.list(), (["Mod/Area/broken"], []))
        # The list as the runner wrote it before it kept earlier exclusions.
        del kept["earlier"]
        with open(cache, "w") as f:
            json.dump(kept, f)
        before = len(self.tree.gateway_calls())
        self.assertEqual(self.run_printing(), "")
        self.assertEqual([self.staged(call) for call in self.tree.gateway_calls()[before:]], [([], ["fine"])])
        self.assertEqual(self.statuses(("broken", "fine")), {"broken": "build_error", "fine": "ok"})


class Inputs(RunnerCase):
    def test_an_unusable_pin_stops_the_run(self):
        pin = self.tree.path("oracle", "ORACLE_ENV.json")
        for text in ("{", "[]", "{}", json.dumps({"timezone": 3}), json.dumps({"timezone": "a b"}), json.dumps({"timezone": ""}), '{"timezone": "UTC", "timezone": "UTC"}'):
            with open(pin, "w") as f:
                f.write(text)
            self.tree.stop(self, runner.UNUSABLE)
        os.unlink(pin)
        self.assertIn("cannot be examined", self.tree.stop(self, runner.UNUSABLE))
        os.mkfifo(pin)
        self.assertIn("is a FIFO", self.tree.stop(self, runner.UNUSABLE))
        os.unlink(pin)
        other = self.tree.write("pin.json", json.dumps({"timezone": "UTC"}))
        os.symlink(other, pin)
        self.assertIn("is a symbolic link", self.tree.stop(self, runner.UNUSABLE))
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))

    def test_an_unusable_api_list_stops_the_run_and_a_missing_one_names_no_class(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.assertEqual([line for line in self.tree.launches()[-1]["plan"] if line.startswith("class ")], [])
        os.mkdir(self.tree.path("api-docs"))
        self.tree.write("api-docs/.hidden.json", "{")
        self.tree.write("api-docs/notes.txt", "{")
        self.tree.run()
        for text in ("{", "[]", "{}", json.dumps({"symbols": [{"name": "A"}]}), json.dumps({"symbols": [{"name": 3, "kind": "class"}]}),
                     json.dumps({"symbols": [{"name": "A B", "kind": "class"}]}), json.dumps({"symbols": [{"name": "A.", "kind": "class"}]})):
            self.tree.write("api-docs/UIKit.json", text)
            self.tree.stop(self, runner.UNUSABLE)
        os.unlink(self.tree.path("api-docs", "UIKit.json"))
        os.mkfifo(self.tree.path("api-docs", "UIKit.json"))
        self.assertIn("api-docs/UIKit.json is a FIFO", self.tree.stop(self, runner.UNUSABLE))

    def test_tables_of_more_than_16_mib_are_read(self):
        self.tree.probe("Mod/Area/fine")
        made = self.tree.new_runner()
        made.registry = [sys.executable, "-c", "import subprocess, sys\n"
                         "status = subprocess.call(%r + sys.argv[1:])\n"
                         "with open(sys.argv[-1], 'a') as f: f.write(' ' * (17 * 1024 * 1024))\n"
                         "sys.exit(status)" % made.registry]
        made.run().close()
        self.assertEqual(self.tree.document("Mod/Area/fine")["records"], [{"key": "k", "kind": "value", "value": 1}])

    def test_a_tree_tools_gen_registry_refuses_is_refused(self):
        self.tree.probe("Mod/Area/fine")
        os.symlink(self.tree.path("gateway"), self.tree.path("conformance", "probes", "Mod", "Area", "link.swift"))
        with self.assertRaises(runner.TreeRefused) as caught:
            self.tree.run()
        self.assertEqual(caught.exception.status, runner.UNUSABLE)
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))
        made = runner.Runner(self.tree.root, gateway=self.tree.runner.gateway, registry=[sys.executable, "-c", "import sys; sys.exit(3)"], limiter=[])
        with self.assertRaises(runner.Stop) as caught:
            made.run()
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("failed with status 3", caught.exception.message)
        for table in ({"schema": 3, "probes": []}, {"schema": 2}, {"schema": 2, "probes": [{"id": "a", "function": "probe_a", "path": "x", "holdout": False}]},
                      {"schema": 2, "probes": [{"id": "A/B/c", "function": "probe_A_B_c", "path": "conformance/probes/A/B/other.swift", "holdout": False}]},
                      {"schema": 2, "probes": [{"id": "A/B/c", "function": "probe_A_B_c", "path": "conformance/probes/A/B/c.swift", "holdout": 0}]}):
            made = runner.Runner(self.tree.root, gateway=self.tree.runner.gateway, registry=[sys.executable, "-c", "import sys; open(sys.argv[-1], 'w').write(%r)" % json.dumps(table)], limiter=[])
            with self.assertRaises(runner.Stop) as caught:
                made.run()
            self.assertEqual(caught.exception.status, runner.FAILED, table)
        made = runner.Runner(self.tree.root, gateway=self.tree.runner.gateway, registry=[sys.executable, "-c", "pass"], limiter=[])
        with self.assertRaises(runner.Stop) as caught:
            made.run()
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("the table of tools/gen-registry cannot be examined", caught.exception.message)

    def test_the_module_of_the_runners_own_probes_is_reserved(self):
        self.tree.probe("ProbeKitSelfTest/Area/mine")
        self.assertIn("belongs to the runner's own probes", self.tree.stop(self, runner.UNUSABLE))
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))


class Scope(RunnerCase):
    def test_only_the_probes_asked_for_run_and_other_results_stay(self):
        for identifier in ("Mod/Area/one", "Mod/Area/two", "Mod/Other/three", "Else/Area/four", "Mod/AreaLonger/five"):
            self.tree.probe(identifier)
        self.tree.run()
        marked = self.tree.path(".build", "conform", "results", "Else", "Area", "four.json")
        with open(marked, "w") as f:
            f.write("earlier")
        for prefix, expected in (("Mod/Area", ["Mod/Area/one", "Mod/Area/two"]), ("Mod/Area/one", ["Mod/Area/one"]), ("Mod", ["Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/five", "Mod/Other/three"]),
                                 ("Nothing", [])):
            os.unlink(self.tree.path("host.launches"))
            self.tree.run(prefix=prefix)
            ran = [line.split(" ")[1] for launch in self.tree.launches() for line in launch["plan"] if line.startswith("probe ") and "SelfTest" not in line]
            self.assertEqual(sorted(ran), expected)
            # The probes under the filter are the ones built (README.md, "Filters"; test_filter.py).
            built = [path for path in self.tree.gateway_calls()[-1] if path.startswith("probes/probe_Mod") or path.startswith("probes/probe_Else")]
            self.assertEqual(sorted(built), sorted("probes/probe_%s.swift" % identifier.replace("/", "_") for identifier in expected))
        with open(marked) as f:
            self.assertEqual(f.read(), "earlier")

    def test_confirmation_runs_only_selected_areas_five_times_from_one_build(self):
        public = "Mod/Area/fine"
        held = "Else/Area/held"
        for identifier, secret in ((public, False), (held, True), ("Mod/Other/outside", False)):
            self.tree.probe(identifier, held=secret)
        host = self.tree.new_runner()
        host.requested_areas = {"Mod/Area", "Else/Area"}
        host.repetitions = 5
        session = host.run(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.addCleanup(session.close)
        self.assertEqual(len(self.tree.gateway_calls()), 1)
        launched = [line.split(" ")[1] for launch in self.tree.launches() for line in launch["plan"]
                    if line.startswith("probe ") and "SelfTest" not in line]
        self.assertEqual(launched, sorted([public, held]) * 5)
        self.assertEqual(len(session.repetitions), 4)
        for directory in (session.results,) + session.repetitions:
            for result in (public, "_holdout/" + held):
                with open(os.path.join(directory, result + ".json")) as f:
                    self.assertEqual(json.load(f)["probe"], result.removeprefix("_holdout/"))

    def test_a_run_twice_gives_the_same_results(self):
        self.tree.probe("Mod/Area/fine")
        self.tree.probe("Mod/Area/traps", "trap")
        self.tree.run()
        first = (self.tree.result("Mod/Area/fine"), self.tree.result("Mod/Area/traps"))
        self.tree.run()
        self.assertEqual(first, (self.tree.result("Mod/Area/fine"), self.tree.result("Mod/Area/traps")))
        self.assertEqual(len(self.tree.gateway_calls()), 2)

    def test_a_result_of_an_earlier_outcome_is_replaced(self):
        path = self.tree.probe("Mod/Area/changes", "crash")
        self.tree.run()
        self.assertEqual(self.tree.document("Mod/Area/changes")["status"], "crash")
        with open(path, "w") as f:
            f.write(probe_source("Mod/Area/changes"))
        self.tree.run()
        self.assertNotIn("status", self.tree.document("Mod/Area/changes"))
        self.assertEqual(self.tree.result("Mod/Area/changes"), self.tree.result("Mod/Area/changes", public=True))

    def test_the_lock_is_held_until_the_session_is_closed(self):
        self.tree.probe("Mod/Area/fine")
        session = self.tree.new_runner().run()
        other = os.open(self.tree.path(".build", "conform", "runner.lock"), os.O_RDWR)
        self.addCleanup(os.close, other)
        with self.assertRaises(BlockingIOError):
            fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)
        session.close()
        session.close()
        fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)
        fcntl.flock(other, fcntl.LOCK_UN)
        # A run that stops gives the lock back too.
        self.tree.mode("gateway", "stray")
        self.tree.stop(self, runner.FAILED)
        fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)


class ResultEntries(RunnerCase):
    """What the runner does with each kind of entry where it keeps a result
    (.claude/agents/nashi-implementer.md R49)."""

    def setUp(self):
        RunnerCase.setUp(self)
        self.tree.probe("Mod/Area/fine")
        self.tree.run()
        self.public = self.tree.path(".build", "conform", "results")
        self.target = self.tree.write("target.txt", "untouched")

    def untouched(self):
        with open(self.target) as f:
            self.assertEqual(f.read(), "untouched")

    def test_a_link_or_a_fifo_in_place_of_a_result_is_replaced_and_never_written_through(self):
        path = os.path.join(self.public, "Mod", "Area", "fine.json")
        for make in (lambda: os.symlink(self.target, path), lambda: os.symlink(self.tree.path("nowhere"), path), lambda: os.mkfifo(path)):
            os.unlink(path)
            make()
            self.tree.run()
            self.assertTrue(stat.S_ISREG(os.lstat(path).st_mode))
            self.assertEqual(self.tree.result("Mod/Area/fine", public=True), self.tree.result("Mod/Area/fine"))
            self.untouched()

    def test_a_directory_in_place_of_a_result_stops_the_run(self):
        path = os.path.join(self.public, "Mod", "Area", "fine.json")
        os.unlink(path)
        os.mkdir(path)
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn(".build/conform/results/Mod/Area/fine.json is a directory, where the runner keeps a file", message)

    def test_a_link_or_a_file_in_place_of_a_directory_stops_the_run(self):
        area = os.path.join(self.public, "Mod", "Area")
        shutil.rmtree(area)
        elsewhere = self.tree.path("elsewhere")
        os.mkdir(elsewhere)
        os.symlink(elsewhere, area)
        message = self.tree.stop(self, runner.FAILED)
        self.assertIn(".build/conform/results/Mod/Area is a symbolic link, where the runner keeps a directory", message)
        self.assertEqual(os.listdir(elsewhere), [])
        os.unlink(area)
        with open(area, "w") as f:
            f.write("a file")
        self.assertIn("is a regular file, where the runner keeps a directory", self.tree.stop(self, runner.FAILED))
        os.unlink(area)
        shutil.rmtree(self.public)
        os.symlink(elsewhere, self.public)
        self.assertIn(".build/conform/results is a symbolic link", self.tree.stop(self, runner.FAILED))
        self.assertEqual(os.listdir(elsewhere), [])

    def test_another_spelling_of_a_name_on_the_path_stops_the_run(self):
        for parts in (("MOD",), ("Mod", "area"), ("Mod", "Area", "Fine.json"), ("Mod", "Area", "fine.JSON")):
            twin = os.path.join(self.public, *parts)
            with open(twin, "w") as f:
                f.write("twin")
            message = self.tree.stop(self, runner.FAILED)
            self.assertIn("differs from it only in letter case (%s)" % parts[-1], message)
            os.unlink(twin)
        self.tree.run()


class Holdout(RunnerCase):
    """Nothing that names or quotes a holdout probe leaves the sealed directory (PROMPT.md §7.4)."""

    def setUp(self):
        RunnerCase.setUp(self)
        self.tree.probe("Mod/Area/fine")
        self.kinds = (runner.PUBLIC, runner.HOLDOUT)

    def sealed(self, path):
        relative = os.path.relpath(path, self.tree.root)
        return "/conformance/holdout/" in "/" + relative + "/" or "/conformance/goldens/_holdout/" in "/" + relative + "/"

    def assert_nothing_leaked(self, *messages):
        """No file outside a sealed path, and no message, names the probe or holds its source."""
        for message in messages:
            self.assertNotIn(SECRET, message)
            self.assertNotIn("SECRET_SOURCE", message)
        for base, directories, files in os.walk(self.tree.root):
            for name in files + directories:
                path = os.path.join(base, name)
                if self.sealed(path) or path == self.tree.path("gateway.calls") or path == self.tree.path("host.launches") or path.startswith(self.tree.path(".build", "debug")):
                    continue  # the stand-ins' own notes, which the real gateway and host do not keep
                self.assertNotIn(SECRET, name, path)
                if name in files and not os.path.islink(path):
                    with open(path, "rb") as f:
                        data = f.read()
                    self.assertNotIn(SECRET.encode(), data, path)
                    self.assertNotIn(b"SECRET_SOURCE", data, path)

    def test_a_holdout_probe_runs_only_when_asked_for_and_its_result_is_sealed(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// SECRET_SOURCE")
        self.tree.golden("Mod/Area/" + SECRET, held=True)
        self.tree.golden("Mod/Area/fine")
        self.tree.run()
        with self.assertRaises(FileNotFoundError):
            self.tree.result("Mod/Area/" + SECRET, held=True)
        self.assert_nothing_leaked()
        # A run that judges no holdout probe hands none to the build.
        self.assertEqual([path for call in self.tree.gateway_calls() for path in call if "held_" in path], [])
        self.assertEqual(len(self.tree.gateway_calls()), 1)
        self.tree.run(kinds=self.kinds)
        self.assertNotIn("status", self.tree.document("Mod/Area/" + SECRET, held=True))
        self.assertFalse(os.path.lexists(self.tree.path(".build", "conform", "results", "_holdout")))
        self.assertEqual(self.tree.judged(held=True), {"Mod/Area/fine": ("PASS", []), "Mod/Area/" + SECRET: ("PASS", [])})
        self.assert_nothing_leaked()
        staged = self.tree.gateway_calls()[-1]
        held = [path for path in staged if path.startswith("conformance/holdout/held_")]
        self.assertEqual(len(held), 1)
        self.assertIn("conformance/holdout/RegisteredProbes.swift", staged)
        self.assertEqual([path for path in staged if SECRET in path], [])
        self.assertTrue(all(path.startswith(("conformance/holdout/", "probes/")) for path in staged), staged)

    def test_every_outcome_of_a_holdout_probe_is_written_in_full_and_only_there(self):
        outcomes = {"a": ("trap", ""), "b": ("crash", ""), "c": ("timeout", ""), "d": ("ok", "DOES_NOT_COMPILE"), "e": ("ok", "ROW_ERROR")}
        for name, (behave, extra) in outcomes.items():
            self.tree.probe("Mod/Area/%s_%s" % (SECRET, name), behave, held=True, extra="// SECRET_SOURCE " + extra)
        self.tree.run(kinds=self.kinds)
        documents = {name: self.tree.document("Mod/Area/%s_%s" % (SECRET, name), held=True) for name in outcomes}
        self.assertEqual({name: document["status"] for name, document in documents.items()},
                         {"a": "trap", "b": "crash", "c": "timeout", "d": "build_error", "e": "build_error"})
        self.assertIn("boom in Mod/Area/%s_b" % SECRET, documents["b"]["detail"])
        self.assertIn("conformance/holdout/Mod/Area/%s_d.swift:2:5: error: cannot find 'missingAPI' in scope" % SECRET, documents["d"]["detail"])
        self.assertIn("the registration table", documents["e"]["detail"])
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        self.assert_nothing_leaked()

    def test_no_holdout_source_stays_where_a_later_build_compiles_it(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// SECRET_SOURCE DOES_NOT_COMPILE")
        self.tree.probe("Mod/Area/%s_two" % SECRET, held=True, extra="// SECRET_SOURCE")
        stage = self.tree.path("conformance", "ProbeKit", "Linux", "Stage")
        self.tree.run(kinds=self.kinds)
        self.assertEqual(len([path for path in self.tree.gateway_calls()[0] if "held_" in path]), 2)
        self.assertEqual(os.listdir(stage), [])
        self.tree.mode("gateway", "stray")
        self.tree.probe("Mod/Area/fine", extra="// edited")
        message = self.tree.stop(self, runner.FAILED, kinds=self.kinds)
        self.assertEqual(os.listdir(stage), [])
        self.assert_nothing_leaked(message)

    def test_a_holdout_probe_that_is_staged_first_is_sealed_under_a_name_that_says_nothing(self):
        names = ["%s_%s" % (SECRET, letter) for letter in "abc"]
        for name in names:
            self.tree.probe("Mod/Area/" + name, held=True, extra="// SECRET_SOURCE " + ("NEEDS_API" if name.endswith("c") else "DOES_NOT_COMPILE"))
        self.tree.run(kinds=self.kinds)
        self.tree.write("Sources/Api.swift", "// the API\n")
        self.tree.mode("gateway", "first-error")
        self.tree.run(kinds=self.kinds)
        calls = self.tree.gateway_calls()[2:]
        # One of the three is named where it always lies; the other two are then staged before the holdout probes that were not left out.
        self.assertEqual([sorted(path.split("_")[0] for path in call if path.startswith(("conformance/holdout/held_", "conformance/holdout/again_"))) for call in calls][:2],
                         [["conformance/holdout/held"] * 3, ["conformance/holdout/again"] * 2])
        self.assertTrue(all(path.startswith(("conformance/holdout/", "probes/")) for call in calls for path in call), calls)
        self.assertEqual([path for call in calls for path in call if SECRET in path], [])
        documents = {name: self.tree.document("Mod/Area/" + name, held=True) for name in names}
        self.assertEqual({name: document.get("status", "ok") for name, document in documents.items()}, {names[0]: "build_error", names[1]: "build_error", names[2]: "ok"})
        for name in names[:2]:
            self.assertEqual(documents[name]["detail"], "conformance/holdout/Mod/Area/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % name)
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        self.assertEqual(os.listdir(self.tree.runner.stage), [])
        self.assert_nothing_leaked()

    def test_a_holdout_probe_that_breaks_the_build_outside_its_source_is_quoted_only_in_its_own_result(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// SECRET_SOURCE UNPLACED SECRET_SOURCE")
        self.tree.probe("Mod/Area/%s_fine" % SECRET, held=True, extra="// SECRET_SOURCE")
        self.tree.probe("Mod/Zone/late", extra="// UNPLACED Collides")
        self.tree.run(kinds=self.kinds)
        held = self.tree.document("Mod/Area/" + SECRET, held=True)
        self.assertEqual(held["status"], "build_error")
        self.assertIn("invalid redeclaration of 'SECRET_SOURCE'", held["detail"])
        # An error the compiler places outside the probes may quote any probe of that build, so
        # the result of a public probe built together with a holdout probe does not repeat it.
        late = self.tree.document("Mod/Zone/late")
        self.assertEqual(late["status"], "build_error")
        self.assertRegex(late["detail"], r"^the build fails with this probe and builds without it, and the compiler places the error in no probe\n"
                         r"build diagnostic withheld for Mod/Area; report: .*build-failure-.*\.txt$")
        self.assertNotIn("status", self.tree.document("Mod/Area/fine"))
        self.assertNotIn("status", self.tree.document("Mod/Area/%s_fine" % SECRET, held=True))
        self.assert_nothing_leaked()

    def test_a_public_diagnostic_naming_a_holdout_probe_is_protected(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True)
        self.tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "public-names-held")
        self.tree.run(kinds=self.kinds)
        detail = self.tree.document("Mod/Area/broken")["detail"]
        self.assertRegex(detail, r"^build diagnostic withheld for Mod/Area; report: .*build-failure-.*\.txt$")
        with open(self.tree.path(detail.split("report: ")[-1])) as f:
            self.assertIn("conflicts with " + SECRET, f.read())
        self.assert_nothing_leaked(detail)

    def test_the_build_limit_withholds_the_first_holdout_diagnostic(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="DOES_NOT_COMPILE")
        made = self.tree.new_runner()
        made.max_builds = 0
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed), self.assertRaises(runner.Stop) as caught:
            made.run(kinds=self.kinds)
        message = caught.exception.message
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("one run asks for at most 0 builds of the search", message)
        self.assertIn("First failing build:\nbuild diagnostic withheld for Mod/Area; report: ", message)
        path = message.split("report: ")[-1]
        with open(self.tree.path(path)) as f:
            self.assertIn("cannot find 'missingAPI' in scope", f.read())
        self.assert_nothing_leaked(message, printed.getvalue())

    def test_a_stop_about_a_holdout_probe_names_only_its_area(self):
        self.tree.probe("Mod/Area/" + SECRET, "bad-document", held=True, extra="// SECRET_SOURCE")
        message = self.tree.stop(self, runner.FAILED, kinds=self.kinds)
        self.assertIn("for a holdout probe of Mod/Area something that is not its result document", message)
        self.assert_nothing_leaked(message)
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// SECRET_SOURCE")
        self.tree.run(kinds=self.kinds)
        host = self.tree.path(".build", "debug", "ProbeHost")
        with open(host) as f:
            text = f.read()
        with open(host, "w") as f:
            f.write(text.replace('"Mod/Area/%s"' % SECRET, '"Mod/Area/other"'))
        self.tree.mode("gateway", "stale-host")
        message = self.tree.stop(self, runner.FAILED, kinds=self.kinds)
        self.assertIn("was built without a holdout probe of Mod/Area", message)
        self.assertNotIn(SECRET, message)

    def test_an_entry_in_the_way_of_a_holdout_result_is_not_named(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// SECRET_SOURCE")
        self.tree.run(kinds=self.kinds)
        base = self.tree.path(".build", "conform", "conformance", "holdout", "results", "_holdout", "Mod", "Area")
        os.unlink(os.path.join(base, SECRET + ".json"))
        os.mkdir(os.path.join(base, SECRET + ".json"))
        message = self.tree.stop(self, runner.FAILED, kinds=self.kinds)
        self.assertIn("the path of the result of a holdout probe of Mod/Area is a directory", message)
        self.assertNotIn(SECRET, message)
        os.rmdir(os.path.join(base, SECRET + ".json"))
        with open(os.path.join(base, SECRET.upper() + ".json"), "w") as f:
            f.write("twin")
        message = self.tree.stop(self, runner.FAILED, kinds=self.kinds)
        self.assertIn("differs from it only in letter case; remove it", message)
        self.assertNotIn(SECRET.upper(), message)
        self.assertNotIn(SECRET, message)

    def test_a_refused_tree_is_reported_without_what_tools_gen_registry_said(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True)
        os.symlink(self.tree.path("gateway"), self.tree.path("conformance", HELD, "Mod", "Area", SECRET + "_link.swift"))
        with self.assertRaises(runner.TreeRefused) as caught:
            self.tree.run(kinds=self.kinds)
        self.assertNotIn(SECRET, caught.exception.message)
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "gen-registry.txt")) as f:
            self.assertIn("gen-registry", f.read())


class Command(unittest.TestCase):
    """tools/conform runs the runner exactly when the results are its own to make."""

    def command(self):
        import importlib.machinery
        import importlib.util
        loader = importlib.machinery.SourceFileLoader("conform_for_runner", os.path.join(REPO, "tools", "conform"))
        command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_runner", loader))
        loader.exec_module(command)
        return command

    def apart(self, tree):
        """The environment in which git answers for `tree` alone: nothing of the caller's GIT_*
        variables (git exports GIT_DIR, GIT_INDEX_FILE, and GIT_WORK_TREE to hooks and to
        `git rebase --exec`, and they outrank -C), no configuration of the user or the system,
        and no repository above the tree."""
        env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_") and name != runner.SESSION}
        env.update(HOME=tree.root, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_CEILING_DIRECTORIES=os.path.dirname(tree.root))
        return env

    def git(self, tree, *arguments):
        done = subprocess.run(["git", "-C", tree.root] + list(arguments), env=self.apart(tree), text=True, capture_output=True)
        self.assertEqual(done.returncode, 0, done.stderr)
        return done.stdout

    def call(self, arguments, outcome, forced=True, repository=False, present=(), tracked=()):
        """The exit status and standard error of tools/conform with a runner that records how
        it was called and then does `outcome`, and a judge that records its results directory.
        The command lies in a tree of the test's own, so that what git tracks in the checkout
        the test runs in decides nothing: the tree is a git repository when `repository` says
        so, it holds the files of `present`, and git tracks those of `tracked`."""
        import contextlib
        import io
        command = self.command()
        # Without --root the command judges the tree it lies in.
        self.assertEqual(command.HERE, os.path.join(REPO, "tools"))
        calls = []
        tree = Tree(self)
        tree.probe("Mod/Area/fine")
        command.HERE = tree.path("tools")
        if repository:
            self.git(tree, "init", "-q")
            self.git(tree, "add", "--", "conformance/probes/Mod/Area/fine.swift")
        if present:
            # The record as the judge itself writes it for this tree.
            os.mkdir(tree.path("none"))
            judge.run(tree.root, holdout=True, results_dir=tree.path("none"), write=True)
            self.assertEqual([relative for relative in present if not os.path.isfile(tree.path(*relative.split("/")))], [])
        for relative in tracked:
            self.git(tree, "add", "--", relative)
        if repository:
            self.assertEqual(sorted(self.git(tree, "ls-files", "--", *RECORD).split()), sorted(tracked))
        # The tree lies in a work tree exactly when the fixture made it one, wherever the
        # temporary directory is.
        inside = subprocess.run(["git", "-C", tree.root, "rev-parse", "--is-inside-work-tree"], env=self.apart(tree), text=True, capture_output=True)
        self.assertEqual((inside.returncode == 0, inside.stdout.strip()), (True, "true") if repository else (False, ""), inside.stderr)

        class Stand:
            def __init__(self, root):
                calls.append(("root", root))

            def run(self, **options):
                calls.append(("run", options))
                if isinstance(outcome, BaseException):
                    raise outcome
                return outcome

        class Closing(runner.Session):
            def close(self):
                calls.append(("close",))

        if outcome == "session":
            outcome = Closing(tree.path("results"), None)
            os.mkdir(tree.path("results"))
        real, real_runner = command.judge.run, command.runner.Runner

        def judging(root, **options):
            calls.append(("judge", options["results_dir"], options["write"], options["mode"]))
            return real(tree.root, **(dict(options, write=False) if forced else options))

        command.runner.Runner, command.judge.run, command.selftest = Stand, judging, lambda: 0
        old = sys.argv
        sys.argv = ["conform"] + arguments
        errors = io.StringIO()
        try:
            with contextlib.redirect_stderr(errors), contextlib.redirect_stdout(io.StringIO()), \
                    unittest.mock.patch.dict(os.environ, self.apart(tree), clear=True):
                status = command.main()
        finally:
            sys.argv = old
            command.runner.Runner, command.judge.run = real_runner, real
        return status, errors.getvalue(), calls, tree

    def test_each_mode_runs_what_it_judges_and_judges_what_was_run(self):
        both = (runner.PUBLIC, runner.HOLDOUT)
        # The last two columns: whether the judge is asked to write where git tracks nothing of
        # the record, and where it tracks some of it.
        cases = (
            ([], None, (runner.PUBLIC,), "plain", True, False),
            (["--filter", "Mod/Area/"], "Mod/Area", (runner.PUBLIC,), "plain", True, False),
            (["--filter", "Mod", "--" + HELD], "Mod", both, "plain", True, False),
            (["--filter", "Mod", "--" + HELD, "--no-write", "--timeout", "2"], "Mod", both, "plain", False, False),  # limit: input of the parsed command
            (["--record"], None, (runner.PUBLIC,), "plain", True, True),
            (["--record", "--" + HELD], None, both, "plain", True, True),
            (["--record", "--filter", "Mod/Area/"], "Mod/Area", (runner.PUBLIC,), "plain", True, True),
            (["--ratchet"], None, both, "ratchet", True, True),
            (["--gate", "--" + HELD, "--filter", "Mod/Area"], None, both, "gate", True, True),
        )
        untracked = (
            {},
            {"present": RECORD},
            {"repository": True},
            {"repository": True, "present": RECORD},
        )
        tracked = tuple({"repository": True, "present": RECORD, "tracked": files} for files in tuple((one,) for one in RECORD) + (RECORD,))
        self.assertEqual((len(untracked), len(tracked)), (4, 4))
        for fixtures, column in ((untracked, 4), (tracked, 5)):
            for fixture in fixtures:
                for case in cases:
                    arguments, prefix, kinds, mode = case[:4]
                    told = (arguments, fixture)
                    status, errors, calls, tree = self.call(arguments, "session", **fixture)
                    self.assertEqual(calls[0], ("root", tree.root), told)
                    self.assertEqual(calls[1], ("run", {"prefix": prefix, "kinds": kinds, "timeout": 2.0 if "--timeout" in arguments else 10.0}), told)
                    self.assertEqual(calls[2], ("judge", tree.path("results"), case[column], mode), told)
                    self.assertEqual(calls[3:], [("close",)], told)
                    # Only the run that would have written and did not says that it kept the record.
                    self.assertEqual(errors, KEPT if case[4] and not case[column] else "", told)

    def outer(self):
        """A repository that is not the fixture's, with one commit and a file of its own."""
        directory = os.path.realpath(tempfile.mkdtemp(prefix="nashi-outer-"))
        self.addCleanup(shutil.rmtree, directory, True)
        env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_")}
        env.update(HOME=directory, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")

        def git(*arguments):
            done = subprocess.run(["git", "-C", directory] + list(arguments), env=env, text=True, capture_output=True)
            self.assertEqual(done.returncode, 0, done.stderr)
            return done.stdout

        git("init", "-q")
        return directory, git

    def test_a_repository_named_by_the_environment_decides_nothing_and_is_left_alone(self):
        # What git exports to a hook: the fixture's git calls and the command's own must not
        # act on that repository in place of the tree.
        directory, git = self.outer()
        with open(os.path.join(directory, "own"), "w") as f:
            f.write("own\n")
        git("add", "--", "own")
        named = {"GIT_DIR": os.path.join(directory, ".git"), "GIT_INDEX_FILE": os.path.join(directory, ".git", "index"), "GIT_WORK_TREE": directory}
        for exported in (named, {"GIT_DIR": named["GIT_DIR"]}):
            with unittest.mock.patch.dict(os.environ, exported):
                for name in set(named) - set(exported):
                    os.environ.pop(name, None)
                for fixture, write in (({}, True), ({"repository": True, "present": RECORD}, True),
                                       ({"repository": True, "present": RECORD, "tracked": RECORD}, False)):
                    told = (sorted(exported), fixture)
                    status, errors, calls, tree = self.call([], "session", **fixture)
                    self.assertEqual(calls[2], ("judge", tree.path("results"), write, "plain"), told)
                    self.assertEqual(errors, "" if write else KEPT, told)
                    self.assertEqual(git("ls-files", "--cached", "--others").split(), ["own"], told)
                # The variables are the caller's again once the command has returned.
                self.assertEqual({name: os.environ.get(name) for name in named}, {name: exported.get(name) for name in named})

    def test_a_tree_below_another_repository_is_in_none_unless_the_fixture_makes_it_one(self):
        # A temporary directory inside a work tree that tracks a record file of its own.
        directory, git = self.outer()
        os.makedirs(os.path.join(directory, "conformance"))
        with open(os.path.join(directory, "conformance", "PASSING.txt"), "w") as f:
            f.write("")
        git("add", "--", "conformance/PASSING.txt")
        with unittest.mock.patch.object(tempfile, "tempdir", directory):
            status, errors, calls, tree = self.call([], "session")
            self.assertEqual(os.path.dirname(tree.root), directory)
            self.assertEqual((calls[2], errors), (("judge", tree.path("results"), True, "plain"), ""))
            status, errors, calls, tree = self.call([], "session", repository=True, present=RECORD, tracked=RECORD)
            self.assertEqual((calls[2], errors), (("judge", tree.path("results"), False, "plain"), KEPT))
        self.assertEqual(git("ls-files", "--cached").split(), ["conformance/PASSING.txt"])

    def test_results_from_elsewhere_are_judged_as_they_are(self):
        directory = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, directory)
        os.mkdir(os.path.join(directory, "conformance"))
        for arguments in (["--results", directory], ["--root", directory], ["--root", directory, "--ratchet"]):
            status, errors, calls, tree = self.call(arguments, "session")
            self.assertEqual([call[0] for call in calls], ["judge"], arguments)

    def test_a_run_that_stops_judges_nothing_and_has_its_own_status(self):
        status, errors, calls, tree = self.call(["--ratchet"], runner.Stop(runner.FAILED, "tools/build did not answer"))
        self.assertEqual((status, errors), (3, "conform: tools/build did not answer\n"))
        self.assertEqual([call[0] for call in calls], ["root", "run"])
        status, errors, calls, tree = self.call([], runner.Stop(runner.UNUSABLE, "oracle/ORACLE_ENV.json does not name a time zone"))
        self.assertEqual(status, 2)
        status, errors, calls, tree = self.call([], OSError(28, "No space left on device"))
        self.assertEqual((status, errors), (3, "conform: the probe runner failed on a file of its own (OSError: No space left on device)\n"))
        self.assertEqual([call[0] for call in calls], ["root", "run"])

    def test_a_run_whose_build_was_ended_has_a_status_of_its_own_and_judges_nothing(self):
        """The status of README.md, "Builds that are ended": not 1, which is a verdict, and not
        3, which the merge queue reads as the failure of a build."""
        message = "the build was ended, not failed by the compiler: the memory limit harness/limited gives it (NASHI_MEM_MAX)"
        for arguments in (["--ratchet"], ["--gate", "--" + HELD, "--filter", "Mod/Area"], [], ["--verify-judges"]):
            status, errors, calls, tree = self.call(arguments, runner.Stop(runner.LIMITED, message))
            self.assertEqual((status, errors), (6, "conform: %s\n" % message), arguments)
            self.assertEqual([call[0] for call in calls], ["root", "run"], arguments)
            self.assertEqual([name for name in os.listdir(tree.path("conformance")) if name not in ("ProbeKit", HELD, "probes")], [], arguments)

    def test_a_filter_that_is_none_is_refused_before_anything_is_built(self):
        status, errors, calls, tree = self.call(["--filter", "a b"], "session")
        self.assertEqual(status, 2)
        self.assertIn("is not <Module>[/<Area>[/<name>]]", errors)
        self.assertEqual([call[0] for call in calls], [])

    def test_a_refused_tree_never_passes_even_when_the_judge_finds_nothing_wrong(self):
        status, errors, calls, tree = self.call(["--no-write"], runner.TreeRefused("tools/gen-registry refuses the probe tree"))
        self.assertEqual(status, 2)
        self.assertEqual(errors, "conform: tools/gen-registry refuses the probe tree\n")
        self.assertEqual(calls[-1], ("judge", None, False, "plain"))

    def test_a_refused_tree_leaves_no_verdict_on_what_earlier_runs_left(self):
        refusal = runner.TreeRefused("tools/gen-registry refuses the probe tree")
        for arguments in ([], ["--filter", "Mod/Area"], ["--" + HELD]):
            status, errors, calls, tree = self.call(arguments, refusal, forced=False)
            self.assertEqual((status, errors), (2, "conform: tools/gen-registry refuses the probe tree\n"))
            self.assertEqual(calls[-1], ("judge", None, False, "plain"))
            written = [name for name in os.listdir(tree.path("conformance")) if name not in ("ProbeKit", HELD, "probes")]
            self.assertEqual(written, [], arguments)
        # The same judge, asked to write, does write on such a tree: the assertion above can fail.
        self.command().judge.run(tree.root, write=True)
        self.assertIn("STATUS.json", os.listdir(tree.path("conformance")))

    def test_the_selftest_runs_the_tests_of_the_comparator_and_of_the_runner(self):
        command = self.command()
        calls = []
        statuses = [0, 0, 0]
        patch = unittest.mock.patch.object(command.subprocess, "run", lambda argv, **options: calls.append(argv[argv.index("-s") + 1])
                                           or unittest.mock.Mock(returncode=statuses[len(calls) - 1]))
        patch.start()
        self.addCleanup(patch.stop)
        # The serial run; tools/comparator/test_conform.py (SelftestAtOnce) holds the runs made at once to the same order.
        serial = unittest.mock.patch.dict(os.environ, {command.SERIAL: "1"})
        serial.start()
        self.addCleanup(serial.stop)
        self.assertEqual(command.selftest(), 0)
        # The third are the tests of the verification of the judges (conformance/verification).
        self.assertEqual(calls, [os.path.join(REPO, "tools", "comparator"), HERE, os.path.join(REPO, "conformance", "verification")])
        del calls[:]
        statuses[1] = 5
        self.assertEqual(command.selftest(), 5)
        self.assertEqual(calls, [os.path.join(REPO, "tools", "comparator"), HERE])
        del calls[:]
        statuses[0] = 1
        self.assertEqual(command.selftest(), 1)
        self.assertEqual(calls, [os.path.join(REPO, "tools", "comparator")])


class Text(unittest.TestCase):
    def test_reading_a_small_file_asks_for_no_more_than_the_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = os.path.join(directory, "small")
            with open(path, "wb") as f:
                f.write(b"0123456789")
            tracemalloc.start()
            try:
                self.assertEqual(runner.read_regular(path, "it"), b"0123456789")
                self.assertLess(tracemalloc.get_traced_memory()[1], 1024 * 1024)
            finally:
                tracemalloc.stop()

    def test_a_file_that_grew_after_it_was_examined_is_read_whole_up_to_the_limit(self):
        real = os.fstat

        def before(handle):
            return os.stat_result(size if field == stat.ST_SIZE else value for field, value in enumerate(real(handle)[:10]))
        with tempfile.TemporaryDirectory() as directory:
            path = os.path.join(directory, "grown")
            for length, size in ((10, 0), (10, 9), (10, 10), (10, 12), (11, 0), (11, 9), (11, 10), (11, 11)):
                with open(path, "wb") as f:
                    f.write(b"x" * length)
                with self.subTest(length=length, size=size), unittest.mock.patch.object(runner, "MAX_FILE", 10), \
                        unittest.mock.patch.object(runner.os, "fstat", before):
                    if length <= 10:
                        self.assertEqual(runner.read_regular(path, "it", 10), b"x" * length)
                    else:
                        with self.assertRaisesRegex(ValueError, "larger than"):
                            runner.read_regular(path, "it", 10)

    """README.md is the contract of the runner and the host; these hold the code to its text."""

    def setUp(self):
        with open(os.path.join(HERE, "README.md")) as f:
            self.readme = f.read()
        with open(os.path.join(HERE, "Host", "main.swift")) as f:
            self.host = f.read()

    def test_the_versions_and_statuses_are_those_of_the_readme(self):
        self.assertIn("| Host protocol | \"Plan\", \"Journal\", \"Output\", \"Exit statuses of the host\" | `plan` %d |" % runner.PLAN_VERSION, self.readme)
        self.assertIn("static let version = %d" % runner.PLAN_VERSION, self.host)
        for name, status in (("ended", 0), ("refused", runner.HOST_REFUSED), ("environment", runner.HOST_ENVIRONMENT), ("timeout", runner.HOST_TIMEOUT), ("runLoopStuck", 71)):
            self.assertIn("static let %s: Int32 = %d\n" % (name, status), self.host)
            self.assertRegex(self.readme, r"\n\| %d \| " % status)
        for status in ("build_error", "crash", "timeout", "trap"):
            self.assertIn("| `%s` |" % status, self.readme)
        self.assertIn("`schema` %d" % runner.RESULT_SCHEMA, self.readme)
        self.assertIn("format %d" % runner.TABLE_FORMAT, self.readme)

    def test_the_list_of_probes_that_do_not_build_is_the_one_of_the_readme(self):
        self.assertIn('`excluded.json` is `{"cache": %d, "signature", "sources", "probes", "found", "earlier", "carried"}`' % runner.CACHE_VERSION, self.readme)
        tree = Tree(self)
        tree.probe("Mod/Area/broken", extra="DOES_NOT_COMPILE")
        tree.run()
        with open(tree.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            kept = json.load(f)
        self.assertEqual((kept["cache"], sorted(kept), kept["earlier"]), (runner.CACHE_VERSION, ["cache", "carried", "earlier", "found", "probes", "signature", "sources"], []))
        self.assertEqual(sorted(kept["found"]), ["Mod/Area/broken"])
        self.assertEqual(kept["carried"], [])
        self.assertRegex(kept["found"]["Mod/Area/broken"] + kept["signature"], r"\A[0-9a-f]{128}\Z")
        self.assertEqual(kept["probes"], {"Mod/Area/broken": "conformance/probes/Mod/Area/broken.swift:2:5: error: cannot find 'missingAPI' in scope"})

    def test_the_comparators_contract_still_says_what_the_runner_relies_on(self):
        with open(os.path.join(REPO, "tools", "comparator", "README.md")) as f:
            contract = " ".join(f.read().split())
        for sentence in ('`"trap"` with `"trap": "<API name>"` when `nashiUnimplemented` stopped the probe on Linux',
                         "Any other status (a crash, a timeout) is a failure",
                         "holdout `<results>/_holdout/<id>.json`",
                         "| Result document | \"Documents\", \"Record kinds\", \"Text measurement\", \"Snapshots\" | `schema` 1 |"):
            self.assertIn(sentence, contract)
        self.assertEqual(judge.RESULT_DIRS, {judge.PUBLIC: (), judge.HOLDOUT: ("_holdout",)})

    def test_the_trap_report_is_the_one_nashi_runtime_prints(self):
        with open(os.path.join(REPO, "Sources", "NashiRuntime", "Unimplemented.swift")) as f:
            source = f.read()
        self.assertIn('"%s\\(api)%s\\(file):\\(line))"' % (runner.TRAP_MARKER, runner.TRAP_END), source)

    def test_the_stage_is_a_module_of_its_own_with_the_names_the_runner_writes(self):
        with open(os.path.join(HERE, "Stage", "Stage.swift")) as f:
            stage = f.read()
        self.assertIn("public enum ProbeHostStage: ProbeHostStageSource {}", stage)
        self.assertIn("extension ProbeHostStage {", runner.STAGED)
        self.assertIn("import ProbeStage\n", self.host)
        self.assertEqual(sorted(os.listdir(os.path.join(HERE, "Host"))), ["main.swift"])
        with open(os.path.join(REPO, "Package.swift")) as f:
            package = f.read()
        self.assertIn('.target(name: "ProbeStage", dependencies: %s, path: "conformance/ProbeKit/Linux/Stage")'
                      % json.dumps(["ProbeKit", "NashiRuntime"] + list(runner.SELF_MODULES)), package)
        self.assertIn('dependencies: ["ProbeKit", "ProbeStage"], path: "conformance/ProbeKit/Linux/Host"', package)
        made = runner.Runner(REPO)
        self.assertEqual(made.stage, os.path.join(HERE, "Stage"))
        tracked = {name for name in os.listdir(made.stage) if name in runner.STAGE_KEPT}
        self.assertEqual(tracked, set(runner.STAGE_KEPT))

    def test_the_self_check_expects_what_its_probes_say(self):
        with open(os.path.join(HERE, "SelfProbes", runner.SELF_MODULE, runner.SELF_AREA, "trap.swift")) as f:
            self.assertIn('nashiUnimplemented("%s")' % runner.SELF_TRAP, f.read())
        with open(os.path.join(HERE, "SelfProbes", runner.SELF_MODULE, runner.SELF_AREA, "crash.swift")) as f:
            source = f.read()
        self.assertIn('fatalError("%s")' % runner.SELF_CRASH, source)
        self.assertLess(source.index('print("%s")' % runner.SELF_PRINTED), source.index("fatalError("))
        self.assertEqual(sorted(name[:-6] for name in os.listdir(os.path.join(HERE, "SelfProbes", runner.SELF_MODULE, runner.SELF_AREA))), sorted(runner.SELF_PROBES))


class Package(unittest.TestCase):
    """The framework modules of the repository's own Package.swift, as SwiftPM reads the manifest:
    a probe that imports one builds only while the module is a target and the stage depends on it."""

    @classmethod
    def setUpClass(cls):
        with tempfile.TemporaryDirectory(prefix="nashi-runner-package-") as scratch:
            done = subprocess.run([judge.swift_command(), "package", "--package-path", REPO, "--scratch-path", scratch, "dump-package"],
                                  stdin=subprocess.DEVNULL, capture_output=True, timeout=judge.PACKAGE_TIMEOUT)
        if done.returncode != 0:
            raise AssertionError("swift package dump-package failed on the repository: %s" % done.stderr.decode("utf-8", "replace"))
        cls.targets = {target["name"]: target for target in json.loads(done.stdout)["targets"]}

    def dependencies(self, name):
        named = []
        for dependency in self.targets[name]["dependencies"]:
            self.assertEqual(list(dependency), ["byName"], "a dependency of %s is not a target named in the package" % name)
            named.append(dependency["byName"][0])
        return named

    def test_combine_is_a_framework_module_of_the_self_check(self):
        self.assertIn("Combine", runner.SELF_MODULES)
        self.assertEqual(len(set(runner.SELF_MODULES)), len(runner.SELF_MODULES))

    def test_every_framework_module_is_a_target_under_sources_that_the_stage_depends_on(self):
        staged = self.dependencies("ProbeStage")
        for module in runner.SELF_MODULES:
            with self.subTest(module=module):
                self.assertIn(module, self.targets)
                target = self.targets[module]
                self.assertEqual((target["type"], target.get("path")), ("regular", None), "the module is not a library target at Sources/%s" % module)
                self.assertTrue(os.path.isdir(os.path.join(REPO, "Sources", module)) and not os.path.islink(os.path.join(REPO, "Sources", module)))
                self.assertIn(module, staged, "a probe that imports %s is not built against it" % module)
                self.assertNotIn("ProbeStage", self.dependencies(module))

    def test_every_framework_module_has_its_list_of_public_symbols(self):
        for module in runner.SELF_MODULES:
            with self.subTest(module=module):
                what = "api-docs/%s.json" % module
                document = runner.strict_json(runner.read_regular(os.path.join(REPO, "api-docs", module + ".json"), what), what)
                self.assertEqual(sorted(document), ["module", "symbols"])
                self.assertEqual(document["module"], module)
                self.assertIs(type(document["symbols"]), list)
        self.assertIs(type(runner.Runner(REPO).public_classes()), list)

    def test_a_framework_module_is_not_judged_by_the_baseline_gate(self):
        for module in runner.SELF_MODULES:
            with self.subTest(module=module):
                with self.assertRaises(judge.ConformError) as caught:
                    judge.check_baseline(REPO, module + "/Area")
                self.assertIn("--baseline is refused: Package.swift has a target named %s" % module, str(caught.exception))

    def test_the_self_check_imports_and_names_every_framework_module(self):
        with open(os.path.join(HERE, "SelfProbes", runner.SELF_MODULE, runner.SELF_AREA, "modules.swift")) as f:
            lines = f.read().splitlines()
        self.assertEqual(sorted(line for line in lines if line.startswith("import ")), sorted("import " + name for name in runner.SELF_MODULES + ("ProbeKit",)))
        self.assertIn("    r.record(\"imported\", %s)" % json.dumps(list(runner.SELF_MODULES)), lines)
        with open(os.path.join(HERE, "README.md")) as f:
            self.assertIn("records their names: %s)" % ", ".join("`%s`" % name for name in runner.SELF_MODULES), f.read())


if __name__ == "__main__":
    unittest.main()
