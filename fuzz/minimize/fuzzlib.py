# SPDX-License-Identifier: Apache-2.0
"""What the differential fuzzers share (PROMPT.md §7.7): the batch and its records, the run of a
batch on both sides, the comparison by the rules of §7.3, the fuzz run over a range of seeds, and
the minimizer by delta debugging. fuzz/minimize/README.md states every format and command; the
commands are fuzz/<Module>/run and fuzz/minimize/minimize.

The Linux side is run by `tools/conform --fuzz` and the simulator's by `harness/oracle-request`:
nothing here builds, and nothing here reaches the Mac (PROMPT.md §4.5).
"""
import argparse
import collections
import concurrent.futures
import decimal
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
import tempfile
import threading

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, "tools", "comparator"))
import compare  # noqa: E402

FORMAT = 1
REGRESSION_FORMAT = 1
MODULE = re.compile(r"[A-Za-z][A-Za-z0-9_]*\Z")
CASE_ID = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,79}\Z")
ORIGIN_ID = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,59}\Z")
INPUT_VARIABLE = "NASHI_PROBE_INPUT"
MARKER = "NashiFuzz: case "
UNUSABLE_INPUT = "NashiFuzz: unusable input"
HEADER = "fuzz"
RECORD_PREFIX = "case "
BATCH_SIZE = 1000
MAX_FILE = 16 * 1024 * 1024
MAX_SEED = 2 ** 62
MAX_ROUNDS = 64
ORACLE_TIMEOUT = 7200
# Batches of a fuzz run under way at once: one on Linux, the others waiting for the simulator. A
# job of an area can hold the simulator for minutes, in which Linux gets this far ahead.
BATCHES_AT_ONCE = 12
EXIT_SAME, EXIT_DIFFS, EXIT_UNUSABLE, EXIT_FAILED, EXIT_UNREACHABLE = 0, 1, 2, 4, 6
# What a case can be on one side: recorded, or the status with which it ended the host.
OK = "ok"
LINUX_ENDED = ("trap", "crash", "timeout")
MAC_ENDED = ("crash", "timeout")
UNSTABLE = "unstable"
# Modules whose cases are text measurements with the test fonts: a width or a height in their records
# may differ by what PROMPT.md §7.3 allows such a measurement, and everything else is exact.
TEXT_MODULES = frozenset({"CoreText"})


class Unusable(Exception):
    """An input that is not what README.md says it is."""


class FileTooLarge(Unusable):
    """A regular file exceeds the bounded reader's limit."""


class Failed(Exception):
    """The machinery failed: no verdict on any case."""


class LinuxResultTooLarge(Failed):
    """The document of a Linux run, or the result made of it, is more than its reader reads."""


# How conformance/ProbeKit/Linux/runner.py refuses a document over its limit, as tools/conform ends.
LARGE_DOCUMENT = re.compile(r"something that is not its result document: (the document is larger than [0-9]+ bytes)\s*\Z")


class Unreachable(Exception):
    """The Mac gave no result in time; the batch stays queued."""


# ---- documents ----

def loads(data, what):
    """JSON as README.md allows it: UTF-8, no key twice, no literal outside JSON."""
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise Unusable("%s states the key %r twice" % (what, key))
            result[key] = value
        return result

    def constant(name):
        raise Unusable("%s holds %s, which is not JSON" % (what, name))

    try:
        return json.loads(data.decode("utf-8") if isinstance(data, bytes) else data, object_pairs_hook=pairs, parse_constant=constant)
    except UnicodeDecodeError:
        raise Unusable("%s is not UTF-8" % what)
    except json.JSONDecodeError as error:
        raise Unusable("%s is not JSON (%s)" % (what, error.msg))
    except RecursionError:
        raise Unusable("%s is nested too deeply" % what)


def encode(value):
    """The bytes of a document this library writes: the same value gives the same bytes."""
    return (json.dumps(value, sort_keys=True, indent=1, allow_nan=False) + "\n").encode("utf-8")


def read_regular(path, what):
    """The bytes of a regular file of at most 16 MiB; a link, a directory, or a FIFO is not opened."""
    try:
        mode = os.lstat(path).st_mode
    except OSError as error:
        raise Unusable("%s cannot be examined (%s)" % (what, type(error).__name__))
    if not stat.S_ISREG(mode):
        raise Unusable("%s is not a regular file" % what)
    try:
        handle = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
        with os.fdopen(handle, "rb") as f:
            # Not MAX_FILE at once, which reserves that much address space for every small file.
            size = min(os.fstat(f.fileno()).st_size, MAX_FILE)
            data = f.read(size + 1)
            if size < len(data) <= MAX_FILE:  # it has grown since
                data += f.read(MAX_FILE + 1 - len(data))
    except OSError as error:
        raise Unusable("%s cannot be read (%s)" % (what, type(error).__name__))
    if len(data) > MAX_FILE:
        raise FileTooLarge("%s is larger than 16 MiB" % what)
    return data


def write_file(path, data):
    """Writes a file in one step, in place of nothing or of a file; never through a link."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.isdir(path) and not os.path.islink(path):
        raise Failed("%s is a directory, where a file is written; remove it" % path)
    temporary = "%s.%d.tmp" % (path, os.getpid())
    with open(temporary, "wb") as f:
        f.write(data)
    os.replace(temporary, path)


def check_case(case, what="a case"):
    if not isinstance(case, dict) or not isinstance(case.get("id"), str) or not CASE_ID.match(case["id"]):
        raise Unusable("%s has no id of at most 80 letters, digits, `_`, `.`, and `-`" % what)
    ops = case.get("ops")
    if not isinstance(ops, list) or not all(isinstance(op, dict) and isinstance(op.get("op"), str) for op in ops):
        raise Unusable("the case %s has no list `ops` of objects that each name an `op`" % case["id"])
    return case


def check_batch(batch, module=None, what="the batch"):
    """The batch, when it is one of README.md ("Batch"); otherwise Unusable."""
    if not isinstance(batch, dict) or type(batch.get("fuzz")) is not int or batch["fuzz"] != FORMAT:
        raise Unusable("%s is not an object with \"fuzz\": %d" % (what, FORMAT))
    if not isinstance(batch.get("module"), str) or not MODULE.match(batch["module"]) or (module is not None and batch["module"] != module):
        raise Unusable("%s does not name the module%s" % (what, "" if module is None else " " + module))
    if not isinstance(batch.get("cases"), list):
        raise Unusable("%s has no list `cases`" % what)
    seen = set()
    for case in batch["cases"]:
        check_case(case, "a case of %s" % what)
        if case["id"] in seen:
            raise Unusable("%s has the case %s twice" % (what, case["id"]))
        seen.add(case["id"])
    return batch


def case_records(data, what):
    """What an interpreter or generator recorded, by case id: {"kind", "value"} for each record
    `case <id>` of a result document whose first record is the header `fuzz`."""
    document = loads(data, what)
    try:
        records = compare.records_of(document, what)
    except compare.Malformed as error:
        raise Unusable(str(error))
    if not records or records[0]["key"] != HEADER or not isinstance(records[0]["value"], dict):
        raise Unusable("%s does not begin with the record `%s`" % (what, HEADER))
    found = {}
    for record in records[1:]:
        key = record["key"]
        if not key.startswith(RECORD_PREFIX) or not CASE_ID.match(key[len(RECORD_PREFIX):]):
            raise Unusable("%s has the record %r, which is of no case" % (what, key))
        found[key[len(RECORD_PREFIX):]] = {"kind": record.get("kind", "value"), "value": record["value"]}
    return found


def last_case(log):
    """The case a host was in when it ended: the id on the last marker line of what it printed."""
    for line in reversed(log.splitlines()):
        line = line.strip()
        if line.startswith(MARKER):
            return line[len(MARKER):]
    return None


def differences(mac, linux, module=None):
    """The differences between what the simulator recorded for a case and the Linux outcome, by
    the rules of PROMPT.md §7.3; an empty list when they agree."""
    if linux["status"] != OK:
        return ["on Linux the case ended the host (%s)%s" % (linux["status"], ": " + linux["trap"] if linux.get("trap") else "")]
    out = []
    try:
        golden, actual = (compare.loads(json.dumps(dict(side["record"], key="case"))) for side in (mac, linux))
        if module in TEXT_MODULES and golden.get("kind") == actual.get("kind") == "value":
            compare.walk(golden["value"], actual["value"], "case.value", out,
                         key_rule=lambda key: compare.TEXT_SIZE if key in compare.SIZE_KEYS else None)
        else:
            compare.compare_record(golden, actual, "case", out, system_font=False, jpeg=False)
    except (ValueError, compare.Malformed) as error:
        out.append("malformed record: %s" % error)
    except decimal.DecimalException as error:
        out.append("malformed record: a number is outside the comparable range (%s)" % type(error).__name__)
    except RecursionError:
        out.append("malformed record: nesting is too deep to compare")
    return out


def judge(cases, linux, mac, module=None):
    """One finding for each case: `same`, `diff`, `simulator_crash` (the case ended the
    simulator's host, so there is nothing to compare with), or `unstable` (three runs of the
    simulator did not record the same)."""
    findings = []
    for case in cases:
        identifier = case["id"]
        if identifier not in linux or identifier not in mac:
            raise Failed("the case %s has no outcome on %s" % (identifier, "Linux" if identifier not in linux else "the simulator"))
        finding = {"id": identifier, "case": case, "mac": mac[identifier], "linux": linux[identifier], "differences": []}
        if mac[identifier]["status"] in MAC_ENDED:
            finding["result"] = "simulator_crash"
        elif mac[identifier]["status"] == UNSTABLE:
            finding["result"] = "unstable"
        else:
            finding["differences"] = differences(mac[identifier], linux[identifier], module)
            finding["result"] = "diff" if finding["differences"] else "same"
        findings.append(finding)
    return findings


# ---- the two sides ----

class Sides:
    """Runs batches of one module on Linux and in the simulator."""

    def __init__(self, root, module, work, conform=None, oracle=None):
        self.root = root
        self.module = module
        self.work = work
        self.conform = conform or [os.path.join(root, "tools", "conform")]
        self.oracle = oracle or [os.path.join(root, "harness", "oracle-request")]
        self.interpreter = None
        self.environment = None
        self.lock = threading.Lock()
        # The runs of one worktree build in one place, so one is made at a time.
        self.linux_lock = threading.Lock()
        # The smallest count of seeds whose Linux result was too large in a finished batch.
        self.too_large = None

    def linux(self, name, cases=None, seeds=None):
        """`tools/conform --fuzz`: the batch (generated when seeds are given) and its outcomes."""
        output = os.path.join(self.work, "linux-%s.json" % name)
        argv = self.conform + ["--fuzz", self.module, "--output", output]
        if seeds is not None:
            argv += ["--seeds", "%d" % seeds[0], "%d" % seeds[1]]
        else:
            given = os.path.join(self.work, "input-%s.json" % name)
            write_file(given, encode({"fuzz": FORMAT, "module": self.module, "cases": cases}))
            argv += ["--input", given]
        if os.path.lexists(output):
            os.remove(output)
        try:
            done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=self.root)
        except OSError as error:
            raise Failed("%s cannot be run (%s)" % (argv[0], type(error).__name__))
        if done.returncode != 0:
            said = done.stderr.decode("utf-8", "replace")[-4000:]
            large = LARGE_DOCUMENT.search(said)
            if large:
                raise LinuxResultTooLarge(large[1])
            raise Failed("the Linux run failed (tools/conform --fuzz exited with status %d):\n%s" % (done.returncode, said))
        try:
            result = loads(read_regular(output, "the result of tools/conform --fuzz"), "the result of tools/conform --fuzz")
            if not isinstance(result, dict) or result.get("fuzz") != FORMAT or not isinstance(result.get("source_sha256"), str) \
                    or not isinstance(result.get("cases"), dict):
                raise Unusable("the result of tools/conform --fuzz is not of format %d" % FORMAT)
            check_batch(result.get("batch"), self.module, "the batch tools/conform --fuzz ran")
            for identifier, outcome in result["cases"].items():
                check_outcome(outcome, (OK,) + LINUX_ENDED, "the Linux outcome of %s" % identifier)
        except FileTooLarge as error:
            raise LinuxResultTooLarge(str(error))
        except Unusable as error:
            raise Failed(str(error))
        if set(result["cases"]) != {case["id"] for case in result["batch"]["cases"]}:
            raise Failed("tools/conform --fuzz gave outcomes for other cases than the batch holds")
        self.interpreter = result["source_sha256"]
        return result["batch"], result["cases"]

    def simulator(self, cases):
        """The outcomes of the cases in the simulator, through the oracle queue. A batch that
        got no document as a whole is halved until the case that keeps it from one stands alone."""
        if not cases:
            return {}
        batch = encode({"fuzz": FORMAT, "module": self.module, "cases": cases})
        relative = "fuzz/%s/batches/%s.json" % (self.module, hashlib.sha256(batch).hexdigest()[:40])
        path = os.path.join(self.root, relative)
        write_file(path, batch)
        argv = self.oracle + [relative, "--timeout", "%d" % ORACLE_TIMEOUT]
        try:
            done = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=self.root)
        except OSError as error:
            raise Failed("%s cannot be run (%s)" % (argv[0], type(error).__name__))
        said = done.stderr.decode("utf-8", "replace")[-2000:]
        if done.returncode == EXIT_UNREACHABLE:
            # The job stays queued and needs its batch; its result is then answered from the cache.
            raise Unreachable("the oracle gave no result in time; the batch %s stays queued" % relative)
        os.remove(path)
        try:
            result = loads(done.stdout, "the result of harness/oracle-request")
        except Unusable as error:
            raise Failed("harness/oracle-request exited with status %d and %s:\n%s" % (done.returncode, error, said))
        fuzz = result.get("fuzz") if isinstance(result, dict) else None
        if done.returncode not in (0, 1) or not isinstance(fuzz, dict):
            why = [result.get("error"), fuzz.get("detail") if isinstance(fuzz, dict) else None] if isinstance(result, dict) else [result]
            raise Failed("the oracle did not run the batch (status %d): %s\n%s"
                         % (done.returncode, "; ".join(str(part) for part in why if part) or "no reason given", said))
        status, detail = fuzz.get("status"), fuzz.get("detail")
        if not isinstance(detail, str) or not isinstance(result.get("oracle_env_sha256"), str):
            raise Failed("the oracle's result for the batch is not one oracle/README.md describes")
        with self.lock:
            if self.environment not in (None, result["oracle_env_sha256"]):
                raise Failed("the oracle's environment changed between two batches of one run")
            self.environment = result["oracle_env_sha256"]
        if status == "golden":
            return self.settled(cases, fuzz)
        if status == "build_error":
            raise Failed("fuzz/%s/Interpreter.swift does not build for the simulator:\n%s" % (self.module, detail))
        if status not in MAC_ENDED + ("quarantined",):
            raise Failed("the oracle could not run the batch (%s): %s" % (status, detail))
        if status in MAC_ENDED:
            self.ended_in_a_case(cases, status, detail)
        if len(cases) == 1:
            return {cases[0]["id"]: {"status": UNSTABLE if status == "quarantined" else status, "detail": detail}}
        half = len(cases) // 2
        return dict(self.simulator(cases[:half]), **self.simulator(cases[half:]))

    def ended_in_a_case(self, cases, status, detail):
        """Failed unless the host that ended for the batch as a whole ended in one of its cases.
        The oracle isolates a case that ends the host, so the batch as a whole is `crash` or
        `timeout` only when more cases did so than one run isolates, and then the last marker of
        the log names one of them (oracle/OracleHost/README.md, "Input"). A host that refused
        its input, or ended in no case, is a failure of the fuzzer and never the outcome of a
        case: halving such a batch would call every case a crash of the simulator."""
        refusal = [line for line in detail.splitlines() if UNUSABLE_INPUT in line]
        if refusal:
            raise Failed("fuzz/%s/Interpreter.swift refused its input in the simulator: %s" % (self.module, refusal[-1].strip()[:1000]))
        if last_case(detail) not in {case["id"] for case in cases}:
            raise Failed("the simulator's host ended (%s) in no case of the batch:\n%s" % (status, detail[-4000:]))

    def settled(self, cases, fuzz):
        try:
            ended = fuzz.get("cases")
            if not isinstance(ended, dict):
                raise Unusable("the oracle's result does not say which cases ended the host")
            for identifier, outcome in ended.items():
                check_outcome(outcome, MAC_ENDED, "the simulator's outcome of %s" % identifier)
            if not isinstance(fuzz.get("document"), str):
                raise Unusable("the oracle's result has no document")
            records = case_records(fuzz["document"], "the simulator's document")
        except Unusable as error:
            raise Failed(str(error))
        ids = {case["id"] for case in cases}
        if set(ended) - ids or set(records) != ids - set(ended):
            raise Failed("the simulator's document is of other cases than the batch holds")
        outcomes = {identifier: {"status": OK, "record": record} for identifier, record in records.items()}
        outcomes.update(ended)
        return outcomes

    def both(self, name, cases=None, seeds=None):
        """The findings of one batch, halving seed ranges whose Linux result is too large. A range
        as large as one that was too large in an earlier batch is halved without being run."""
        found, refused = [], []
        # Every part is run on Linux first, so that none waits there for the simulator's turn.
        for part, linux in list(self.linux_parts(name, cases, seeds, self.too_large, refused)):
            found += judge(part, linux, self.simulator(part), self.module)
        if refused:
            with self.lock:
                self.too_large = min(refused + ([] if self.too_large is None else [self.too_large]))
        return found

    def linux_parts(self, name, cases, seeds, too_large, refused):
        """The cases and Linux outcomes of each part of a batch, in order."""
        error = None
        if seeds is None or seeds[1] == 1 or too_large is None or seeds[1] < too_large:
            try:
                with self.linux_lock:
                    batch, linux = self.linux(name, cases, seeds)
            except LinuxResultTooLarge as large:
                if seeds is None:
                    raise
                error = large
            else:
                yield batch["cases"], linux
                return
        start, count = seeds
        if count == 1:
            raise Failed("seed %d (s%d): %s" % (start, start, error)) from error
        if error is not None:
            refused.append(count)
        half = count // 2
        for first, size in ((start, half), (start + half, count - half)):
            yield from self.linux_parts("%d-%d" % (first, size), None, (first, size), too_large, refused)


def check_outcome(outcome, statuses, what):
    if not isinstance(outcome, dict) or outcome.get("status") not in statuses:
        raise Unusable("%s has no status of %s" % (what, ", ".join(statuses)))
    if outcome["status"] == OK:
        record = outcome.get("record")
        if not isinstance(record, dict) or set(record) != {"kind", "value"} or record["kind"] not in compare.KINDS:
            raise Unusable("%s has no record of a kind and a value" % what)
    elif not isinstance(outcome.get("detail"), str):
        raise Unusable("%s does not say how the case ended the host" % what)


# ---- the fuzz run ----

def git(root, *arguments):
    try:
        done = subprocess.run(["git", "-C", root] + list(arguments), stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    except OSError as error:
        raise Failed("git cannot be run (%s)" % type(error).__name__)
    if done.returncode != 0:
        raise Failed("git %s failed with status %d: %s" % (arguments[0], done.returncode, done.stderr.decode("utf-8", "replace")[-500:]))
    return done.stdout


def tree_signature(root, module):
    """A signature of what the outcome of a batch depends on in the worktree: the files of the
    commit, what differs from it, and the bytes of what git does not track, below the sources,
    ProbeKit, and the fuzzer. A batch judged on another signature is judged again. docs/ and the
    notes at the root (*.md) are left out: nothing that is built or run reads them, and a word
    changed in a memo is no reason to judge 100,000 cases again."""
    paths = ["Sources", "ThirdParty", "Package.swift", "conformance/ProbeKit", "fuzz/%s" % module, "fuzz/minimize", "tools", "oracle"]
    digest = hashlib.sha256()
    for entry in git(root, "ls-tree", "-z", "HEAD").split(b"\0"):
        name = entry.partition(b"\t")[2]
        if name and name != b"docs" and not name.endswith(b".md"):
            digest.update(entry + b"\0")
    digest.update(git(root, "diff", "HEAD", "--binary", "--", *paths))
    for name in sorted(git(root, "ls-files", "--others", "--exclude-standard", "-z", "--", *paths).split(b"\0")):
        if name:
            digest.update(name + b"\0")
            try:
                digest.update(hashlib.sha256(read_regular(os.path.join(os.fsencode(root), name), "an untracked file")).digest())
            except Unusable:
                digest.update(b"unreadable")
    return digest.hexdigest()


def brief(outcome):
    return dict(outcome, detail=outcome["detail"][-2000:]) if "detail" in outcome else outcome


def run_seeds(sides, first, last, size, signature, say, *, recheck_diffs=False):
    """Runs the seeds first...last in batches and returns the summary of the run. What an
    earlier run of the same seeds left in the work directory is kept for a batch judged on the
    same tree, and removed otherwise. A repair rerun also judges batches that
    recorded differences anew, even if the tree did not change."""
    work = sides.work
    os.makedirs(os.path.join(work, "diffs"), exist_ok=True)
    summary = {"module": sides.module, "seeds": [first, last], "cases": 0, "same": 0, "diffs": 0, "diff_files": [],
               "simulator_crashes": [], "unstable": [], "oracle_reachable": True}
    def begin(start):
        """What finishing the batch takes: its record of an earlier run, or its findings to come."""
        count = min(size, last + 1 - start)
        name = "%d-%d" % (start, count)
        kept_path = os.path.join(work, "batch-%s.json" % name)
        kept = None
        if os.path.lexists(kept_path):
            try:
                kept = loads(read_regular(kept_path, kept_path), kept_path)
                if not isinstance(kept, dict) or kept.get("signature") != signature or not isinstance(kept.get("findings"), list):
                    kept = None
            except Unusable:
                kept = None
            if kept is not None and recheck_diffs and any(finding["result"] == "diff" for finding in kept["findings"]):
                say("the batch %s had diffs; it is judged again" % name)
                kept = None
                os.remove(kept_path)
            elif kept is None:
                say("the batch %s was judged on another tree; it is judged again" % name)
                os.remove(kept_path)
        if kept is None:
            # No diff file of an earlier judgment of these seeds outlives it.
            for number in range(start, start + count):
                stale = os.path.join(work, "diffs", "s%d.json" % number)
                if os.path.lexists(stale):
                    os.remove(stale)
            return start, count, name, kept_path, None, pool.submit(sides.both, name, seeds=(start, count))
        return start, count, name, kept_path, kept, None

    def finish_batch(start, count, name, kept_path, kept, judged):
        if judged is not None:
            findings = judged.result()
            if [finding["id"] for finding in findings] != ["s%d" % seed for seed in range(start, start + count)]:
                raise Failed("the generator did not give the cases s%d to s%d" % (start, start + count - 1))
            kept = {"signature": signature, "interpreter_sha256": sides.interpreter, "oracle_env_sha256": sides.environment,
                    "findings": [dict(finding, mac=brief(finding["mac"]), linux=brief(finding["linux"]))
                                 for finding in findings if finding["result"] != "same"],
                    "cases": len(findings)}
            # The diff files of the batch before the record that says it is judged.
            for finding in kept["findings"]:
                path = os.path.join(work, "diffs", finding["id"] + ".json")
                if finding["result"] == "diff":
                    write_file(path, encode({"fuzz": FORMAT, "module": sides.module, "case": finding["case"], "mac": finding["mac"],
                                             "linux": finding["linux"], "differences": finding["differences"],
                                             "interpreter_sha256": kept["interpreter_sha256"], "oracle_env_sha256": kept["oracle_env_sha256"]}))
            write_file(kept_path, encode(kept))
            say("batch %s: %d cases, %d differ" % (name, kept["cases"], len([f for f in kept["findings"] if f["result"] == "diff"])))
        else:
            say("batch %s: kept from an earlier run on this tree" % name)
        summary["cases"] += kept["cases"]
        summary["same"] += kept["cases"] - len(kept["findings"])
        for finding in kept["findings"]:
            if finding["result"] == "diff":
                summary["diffs"] += 1
                summary["diff_files"].append(os.path.relpath(os.path.join(work, "diffs", finding["id"] + ".json"), sides.root))
            else:
                summary["simulator_crashes" if finding["result"] == "simulator_crash" else "unstable"].append(
                    {"id": finding["id"], "status": finding["mac"]["status"], "case": finding["case"], "detail": finding["mac"]["detail"][-600:]})
        for key in ("interpreter_sha256", "oracle_env_sha256"):
            summary[key] = kept.get(key)

    # Batches overlap, and are finished in the order of their seeds: the records, the diff files,
    # and the summary are those of one batch after another.
    pool = concurrent.futures.ThreadPoolExecutor(max_workers=BATCHES_AT_ONCE)
    waiting = collections.deque()
    try:
        for start in range(first, last + 1, size):
            waiting.append(begin(start))
            while len(waiting) >= BATCHES_AT_ONCE:
                finish_batch(*waiting.popleft())
        while waiting:
            finish_batch(*waiting.popleft())
    finally:
        pool.shutdown(wait=True, cancel_futures=True)
    return summary


def seed(text):
    if not re.match(r"[0-9]{1,19}\Z", text) or int(text) > MAX_SEED:
        raise argparse.ArgumentTypeError("%r is not a seed 0...2^62" % text)
    return int(text)


def batch_size(text):
    if not re.match(r"[0-9]{1,4}\Z", text) or not 1 <= int(text) <= BATCH_SIZE:
        raise argparse.ArgumentTypeError("%r is not a batch size 1...%d" % (text, BATCH_SIZE))
    return int(text)


def finish(command, body):
    """Runs a command's body and turns what it raises into the exit statuses of README.md."""
    try:
        return body()
    except Unusable as error:
        sys.stderr.write("%s: %s\n" % (command, error))
        return EXIT_UNUSABLE
    except Unreachable as error:
        sys.stderr.write("%s: %s\n" % (command, error))
        print(json.dumps({"oracle_reachable": False, "error": str(error)}, indent=1, sort_keys=True))
        return EXIT_UNREACHABLE
    except (Failed, OSError) as error:
        sys.stderr.write("%s: %s\n" % (command, error))
        return EXIT_FAILED


def main_run(module, argv, root=REPO):
    """fuzz/<Module>/run: the fuzz run of one module over a range of seeds."""
    command = "fuzz/%s/run" % module
    parser = argparse.ArgumentParser(prog=command, description="Differential fuzz run of %s (PROMPT.md §7.7)." % module, allow_abbrev=False)
    parser.add_argument("--seeds", nargs=2, type=seed, required=True, metavar=("FIRST", "LAST"), help="the first and the last seed, both run")
    parser.add_argument("--batch", type=batch_size, default=BATCH_SIZE, help="cases to a batch (default and most: %d)" % BATCH_SIZE)
    parser.add_argument("--work", help="where the batches' records and the diff files are kept (default: .build/fuzz/<Module>/seeds-<first>-<last>)")
    args = parser.parse_args(argv)
    first, last = args.seeds
    if last < first:
        parser.error("the last seed is below the first")

    def body():
        work = os.path.abspath(args.work) if args.work else os.path.join(root, ".build", "fuzz", module, "seeds-%d-%d" % (first, last))
        os.makedirs(work, exist_ok=True)
        sides = Sides(root, module, work)
        summary = run_seeds(sides, first, last, args.batch, tree_signature(root, module),
                            lambda line: sys.stderr.write("%s: %s\n" % (command, line)),
                            recheck_diffs=os.environ.get("NASHI_FUZZ_RECHECK_DIFFS") == "1")
        print(json.dumps(summary, indent=1, sort_keys=True))
        return EXIT_DIFFS if summary["diffs"] else EXIT_SAME

    return finish(command, body)


# ---- the minimizer ----

def chunks(ops, count):
    """The list in `count` consecutive parts of as equal a length as can be."""
    size, extra = divmod(len(ops), count)
    parts, start = [], 0
    for index in range(count):
        end = start + size + (1 if index < extra else 0)
        parts.append(ops[start:end])
        start = end
    return parts


class Reduction:
    """Delta debugging (ddmin) of one case's operation sequence, a round at a time: `candidates`
    gives the sequences to try, and `advance` takes which of them still differ."""

    def __init__(self, case):
        self.case = case
        self.ops = list(case["ops"])
        self.granularity = 2
        self.done = False
        self.tried = []
        self.complement = []

    def candidates(self):
        """The parts of the sequence, then the sequence without each part; none twice, and never
        the sequence itself. Without any, the reduction is done."""
        self.tried, self.complement = [], []
        count = min(self.granularity, len(self.ops))
        if not self.done and count >= 1:
            parts = chunks(self.ops, count)
            without = [[op for other, part in enumerate(parts) if other != index for op in part] for index in range(count)]
            for candidate, complement in [(part, False) for part in parts] + [(rest, True) for rest in without]:
                if candidate != self.ops and candidate not in self.tried:
                    self.tried.append(candidate)
                    self.complement.append(complement)
        self.granularity = max(count, 1)
        self.done = not self.tried
        return self.tried

    def advance(self, differs):
        """`differs[i]` says whether the i-th candidate still differs. The first part that does
        becomes the sequence, cut in two again; else the first complement that does, cut into one
        part fewer; else the parts are halved, until each is one operation."""
        failing = [index for index, differ in enumerate(differs) if differ]
        if failing:
            self.ops = self.tried[failing[0]]
            self.granularity = max(self.granularity - 1, 2) if self.complement[failing[0]] else 2
        elif self.granularity < len(self.ops):
            self.granularity = min(len(self.ops), 2 * self.granularity)
        else:
            self.done = True


def minimize(findings, test, rounds=MAX_ROUNDS):
    """Minimizes the cases of `findings` (each differs) together: every round tries the candidates
    of all of them in one batch. `test(cases)` returns the findings of a batch. Returns, for each
    case id, the finding of the smallest sequence that still differs."""
    best = {finding["id"]: finding for finding in findings}
    active = {finding["id"]: Reduction(finding["case"]) for finding in findings}
    for number in range(1, rounds + 1):
        batch = []
        for identifier, reduction in sorted(active.items()):
            batch += [{"id": "%s.r%d.%d" % (identifier, number, index), "ops": ops} for index, ops in enumerate(reduction.candidates())]
        active = {identifier: reduction for identifier, reduction in active.items() if not reduction.done}
        if not batch:
            break
        results = {finding["id"]: finding for finding in test(batch)}
        if set(results) != {case["id"] for case in batch}:
            raise Failed("a round of the minimizer got findings for other cases than it asked for")
        for identifier, reduction in active.items():
            found = [results["%s.r%d.%d" % (identifier, number, index)] for index in range(len(reduction.tried))]
            differs = [finding["result"] == "diff" for finding in found]
            reduction.advance(differs)
            if True in differs:
                best[identifier] = found[differs.index(True)]
    return best


def regression(module, origin, finding, sides):
    """The regression case of README.md ("Regression case") for a minimized finding."""
    return {"regression": REGRESSION_FORMAT, "module": module,
            "case": {"id": origin["id"], "ops": finding["case"]["ops"]},
            "expected": finding["mac"]["record"], "linux": brief(finding["linux"]), "differences": finding["differences"],
            "origin": {key: value for key, value in origin.items() if key != "ops"}, "origin_ops": len(origin["ops"]),
            "interpreter_sha256": sides.interpreter, "oracle_env_sha256": sides.environment}


def save_regression(root, document):
    """Keep saved assertions immutable, including when another difference has the same seed."""
    module = document["module"]
    top = os.path.join(root, "conformance", "regressions")
    directory = os.path.join(top, module)
    for folder in (top, directory):
        if os.path.lexists(folder) and (os.path.islink(folder) or not os.path.isdir(folder)):
            raise Unusable("%s is not a regression directory" % folder)
        os.makedirs(folder, exist_ok=True)
    origin = document["origin"]["id"]
    assertion = encode([document["case"]["ops"], document["expected"]])
    ordinal = 1
    while True:
        identifier = origin if ordinal == 1 else "%s.%d" % (origin, ordinal)
        if not CASE_ID.fullmatch(identifier):
            raise Failed("no regression id remains for %s" % origin)
        name = identifier + ".json"
        path = os.path.join(directory, name)
        names = [entry for entry in os.listdir(directory) if entry.casefold() == name.casefold()]
        if names:
            if len(names) != 1:
                raise Unusable("%s differs from another regression case only in letter case" % path)
            existing_path = os.path.join(directory, names[0])
            existing = loads(read_regular(existing_path, existing_path), existing_path)
            if (not isinstance(existing, dict) or existing.get("regression") != REGRESSION_FORMAT
                    or existing.get("module") != module or not isinstance(existing.get("expected"), dict)
                    or set(existing["expected"]) != {"kind", "value"}):
                raise Unusable("%s is not a regression case for %s" % (existing_path, module))
            case = check_case(existing.get("case"), "the case of %s" % existing_path)
            existing_origin = existing.get("origin")
            if (names[0] == name and isinstance(existing_origin, dict) and existing_origin.get("id") == origin
                    and encode([case["ops"], existing["expected"]]) == assertion):
                return path
            ordinal += 1
            continue
        document["case"]["id"] = identifier
        # Publish complete bytes without replacing a case another invocation saved first.
        with tempfile.NamedTemporaryFile(dir=directory, prefix=".regression-", delete=False) as temporary:
            try:
                temporary.write(encode(document))
                temporary.flush()
                try:
                    os.link(temporary.name, path)
                except FileExistsError:
                    continue
                return path
            finally:
                os.unlink(temporary.name)


ROUND_FILE = re.compile(r"(input|linux)-round-[0-9]+\.json\Z")


def clear_rounds(work):
    """Makes the minimizer's scratch directory ready: it is there, a real directory, and holds
    no file of a round of an earlier run. Nothing else in it is touched: the directory may be
    one that holds other things, the records of a fuzz run among them."""
    if os.path.lexists(work) and (os.path.islink(work) or not os.path.isdir(work)):
        raise Unusable("the work directory %s is not a directory" % work)
    os.makedirs(work, exist_ok=True)
    for name in sorted(os.listdir(work)):
        path = os.path.join(work, name)
        if ROUND_FILE.match(name):
            if os.path.isdir(path) and not os.path.islink(path):
                raise Unusable("%s is a directory, where the minimizer writes the file of a round; remove it" % path)
            os.remove(path)


def main_minimize(argv, root=REPO):
    """fuzz/minimize/minimize: minimizes differing cases and writes them as regression cases."""
    command = "fuzz/minimize/minimize"
    parser = argparse.ArgumentParser(prog=command, description="Minimize differing fuzz cases by delta debugging (PROMPT.md §7.7).", allow_abbrev=False)
    parser.add_argument("--module", required=True)
    parser.add_argument("--work", help="directory for the files of the rounds; nothing else in it is touched (default: .build/fuzz/<Module>/minimize)")
    parser.add_argument("diffs", nargs="+", help="diff files of fuzz/<Module>/run")
    args = parser.parse_args(argv)

    def body():
        module = args.module
        if not MODULE.match(module):
            raise Unusable("%r is not a module name" % module)
        origins = {}
        for path in args.diffs:
            what = "the diff file %s" % path
            diff = loads(read_regular(path, what), what)
            if not isinstance(diff, dict) or diff.get("fuzz") != FORMAT or diff.get("module") != module:
                raise Unusable("%s is not a diff file of format %d for the module %s" % (what, FORMAT, module))
            case = check_case(diff.get("case"), "the case of %s" % what)
            if not ORIGIN_ID.match(case["id"]) or case["id"] in origins:
                raise Unusable("%s has a case id that is longer than 60 characters, or that another diff file has too" % what)
            origins[case["id"]] = case
        work = os.path.abspath(args.work) if args.work else os.path.join(root, ".build", "fuzz", module, "minimize")
        clear_rounds(work)
        sides = Sides(root, module, work)
        say = lambda line: sys.stderr.write("%s: %s\n" % (command, line))
        counter = [0]

        def test(cases):
            counter[0] += 1
            findings = sides.both("round-%d" % counter[0], cases=cases)
            say("round %d: %d candidates, %d differ" % (counter[0], len(cases), len([f for f in findings if f["result"] == "diff"])))
            return findings

        # The cases as they are, first: one that no longer differs gives no regression case.
        first = test([{"id": identifier, "ops": case["ops"]} for identifier, case in sorted(origins.items())])
        differing = [finding for finding in first if finding["result"] == "diff"]
        best = minimize(differing, test)
        written = []
        for identifier, finding in sorted(best.items()):
            path = save_regression(root, regression(module, origins[identifier], finding, sides))
            written.append(os.path.relpath(path, root))
        print(json.dumps({"module": module, "regressions": written,
                          "not_differing": sorted(finding["id"] for finding in first if finding["result"] != "diff")}, indent=1, sort_keys=True))
        return EXIT_SAME

    return finish(command, body)
