# SPDX-License-Identifier: Apache-2.0
"""Verification of the judges (PROMPT.md §9.1 M1): what is proven, and how, is stated in
README.md beside this file.

(a) `mac_runs`: every probe has the golden the oracle writes only when three runs on the Mac
    recorded the same, of the probe source as it is, and none is quarantined.
(b) `broken_implementations`: what each of ten kinds of broken implementation makes a passing
    probe record is judged FAIL, for every passing probe the kind applies to, against the real
    goldens, by the comparator's own decision and by the command `tools/conform`.
(c) `broken_probes`: in a copy of the tree, a probe listed as passing that is rewritten,
    removed, or made to fail or to trap is reported by `tools/conform --ratchet` as a ratchet
    violation, and nothing else is.

`tools/conform --verify-judges` runs all three; `tools/conform --ratchet`, and so `make check`,
runs them after the ratchet and fails on (b) and (c).

Everything written here lies below `.build/conform/conformance/holdout/verification/`, a path
the hooks close to implementers, and is removed again; of a holdout probe only counts and the
names of areas are reported (PROMPT.md §7.4).
"""
import decimal
import hashlib
import json
import os
import shutil
import stat
import subprocess
import sys
from decimal import Decimal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, "tools", "comparator"))
sys.path.insert(0, os.path.join(REPO, "conformance", "ProbeKit", "Linux"))
import compare  # noqa: E402
import judge  # noqa: E402
from optional_libraries import RECORD  # noqa: E402
import runner  # noqa: E402

PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
SETS = (PUBLIC, HOLDOUT)
WORK = (".build", "conform", "conformance", "holdout", "verification")
COMMAND = [sys.executable, "-B", os.path.join(REPO, "tools", "conform")]
COMMAND_TIMEOUT = 900
# The exit status of tools/conform when the verification itself could not be carried out.
FAILED = 4
MAX_NAMED = 10
ARITHMETIC = decimal.Context(prec=40)
SAME = object()


class VerifyError(Exception):
    """The verification could not be carried out, which says nothing about the judges."""


# ---- documents ----

def dumps(value):
    """JSON text of a value `compare.loads` returned. An integer stays an integer and a
    floating-point number keeps a fractional part or an exponent, which is how the comparator
    tells the two apart."""
    if type(value) is Decimal:
        text = format(value, "f")
        if len(text) > 40:
            return format(value, "E")
        return text if "." in text else text + ".0"
    if value is None or type(value) in (bool, int, str):
        return json.dumps(value)
    if type(value) is list:
        return "[" + ",".join(dumps(item) for item in value) + "]"
    if type(value) is dict:
        return "{" + ",".join(json.dumps(key) + ":" + dumps(item) for key, item in value.items()) + "}"
    raise TypeError("%s is not a value of a result document" % type(value).__name__)


def document_bytes(document):
    return (dumps(document) + "\n").encode("utf-8")


def document_parts(probe_id):
    name = tuple(probe_id.split("/"))
    return name[:2] + (name[2] + ".json",)


def source_parts(kind, probe_id):
    name = tuple(probe_id.split("/"))
    return judge.PROBE_DIRS[kind] + name[:2] + (name[2] + judge.SUFFIX,)


def read(base, parts):
    """The bytes of a regular file, or None when there is none or it is not one."""
    try:
        return judge.read_bytes(base, parts)
    except (OSError, ValueError):
        return None


def write(base, parts, data):
    path = os.path.join(base, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)


# ---- what a broken implementation makes a probe record ----

def change_first(value, change):
    """`value` with the first part of it, depth first, that `change` replaces; and whether one was."""
    new = change(value)
    if new is not SAME:
        return new, True
    if type(value) is list:
        for index, item in enumerate(value):
            new, done = change_first(item, change)
            if done:
                return value[:index] + [new] + value[index + 1:], True
    elif type(value) is dict:
        for key, item in value.items():
            new, done = change_first(item, change)
            if done:
                changed = dict(value)
                changed[key] = new
                return changed, True
    return value, False


def recorded(change):
    """A break that changes one recorded value. Only records the comparator holds to the exact
    rule (`value`) are changed: under the other kinds a small difference is no difference."""
    def mutate(document, probe):
        records = document["records"]
        for index, record in enumerate(records):
            if record.get("kind", "value") != "value":
                continue
            new, done = change_first(record["value"], change)
            if done:
                return document_bytes(dict(document, records=records[:index] + [dict(record, value=new)] + records[index + 1:]))
        return None
    return mutate


def has_float(value):
    if type(value) is list:
        return any(has_float(item) for item in value)
    if type(value) is dict:
        return any(has_float(item) for item in value.values())
    return type(value) is Decimal


def distinct(a, b):
    """Whether two recorded values differ by more than any rule of the comparator forgives."""
    if type(a) is not type(b):
        return True
    if type(a) is Decimal:
        if not (a.is_finite() and b.is_finite()):
            return False
        return abs(ARITHMETIC.subtract(a, b)) > ARITHMETIC.multiply(abs(a) + abs(b) + 1, Decimal("0.001"))
    if type(a) in (list, dict):
        return not has_float(a) and not has_float(b) and a != b
    return a != b


def off_by_one(value):
    return value + 1 if type(value) is int else SAME


def inverted(value):
    return (not value) if type(value) is bool else SAME


def other_string(value):
    return value + "x" if type(value) is str else SAME


def imprecise(value):
    """Ten times what the floating-point rule forgives, in absolute and in relative error."""
    if type(value) is not Decimal or not value.is_finite():
        return SAME
    return ARITHMETIC.add(value, ARITHMETIC.multiply(abs(value) + 1, Decimal("0.00001")))


def nothing(value):
    return None if value is not None else SAME


def one_less(value):
    return value[:-1] if type(value) is list and value else SAME


def reversed_order(value):
    if type(value) is list and any(distinct(value[index], value[-1 - index]) for index in range(len(value))):
        return value[::-1]
    return SAME


def unrecorded(document, probe):
    return document_bytes(dict(document, records=document["records"][:-1])) if document["records"] else None


def stopped(status, detail, trap=None):
    """The document the Linux probe runner writes for a probe that did not run to its end."""
    def mutate(document, probe):
        probe.settle(status, detail, trap=trap)
        return probe.result_document()
    return mutate


FAIL, TRAP, PASS = judge.FAIL, judge.TRAP, judge.PASS
# (name, the broken implementation, what the probe then records, the verdict required, the break)
BROKEN_IMPLEMENTATIONS = (
    ("integer_off_by_one", "a count or an index is one too large", "the first recorded integer plus one", FAIL, recorded(off_by_one)),
    ("boolean_inverted", "a predicate answers the opposite", "the first recorded boolean inverted", FAIL, recorded(inverted)),
    ("string_changed", "a string is built with another character", "the first recorded string with a character added", FAIL, recorded(other_string)),
    ("float_imprecise", "a computation loses precision", "the first recorded floating-point number off by ten times the tolerance", FAIL, recorded(imprecise)),
    ("value_missing", "an API returns nil", "the first recorded value that is not null replaced by null", FAIL, recorded(nothing)),
    ("element_dropped", "a collection loses its last element", "the first recorded non-empty array without its last element", FAIL, recorded(one_less)),
    ("elements_reordered", "a collection comes in another order", "the first recorded array whose reversal differs, reversed", FAIL, recorded(reversed_order)),
    ("record_missing", "the code path that records last never runs", "every record but the last", FAIL, unrecorded),
    ("crash", "the implementation crashes", "the runner's document of a crash", FAIL, stopped("crash", "the host ended on signal 4\nFatal error: deliberately broken")),
    ("hang", "the implementation never returns", "the runner's document of a timeout", FAIL, stopped("timeout", "")),
)
# Not one of the ten: an API left unimplemented is TRAP, which must not be PASS either.
UNIMPLEMENTED = ("unimplemented", "an API is left as nashiUnimplemented", "the runner's document of a trap", TRAP,
                 stopped("trap", "nashi: unimplemented API reached: Broken.member() (declared at Broken.swift:1)", trap="Broken.member()"))


# ---- the tree ----

class Tree:
    """The probes of a tree, its quarantine list, and the verdict on each probe for one
    directory of results."""

    def __init__(self, root, results, unavailable=()):
        if not os.path.isdir(results):
            raise judge.ConformError("the results directory %s does not exist" % results)
        self.root, self.results = root, results
        judge.check_layout(root)
        self.quarantine = judge.read_quarantine(root)
        self.held_passing = judge.held_passing_ids(root)
        self.probes = [(kind, probe_id) for kind in SETS for probe_id in judge.discover(root, kind)
                       if judge.area_of(probe_id) not in unavailable]
        self._clean = None
        self._worked = False

    def fresh(self, name):
        """An empty directory of this verification's own, below a path the hooks close. What an
        earlier verification left there is removed; nothing is written through a symbolic link."""
        self._worked = True
        path = self.root
        for part in WORK + (name,):
            path = os.path.join(path, part)
            try:
                mode = os.lstat(path).st_mode
            except FileNotFoundError:
                try:
                    os.mkdir(path)
                except OSError as error:
                    raise VerifyError("%s cannot be made: %s" % (os.path.join(*WORK), error.strerror))
                continue
            if not stat.S_ISDIR(mode):
                raise VerifyError("%s is %s, where the verification keeps a directory; remove it"
                                  % (os.path.relpath(path, self.root), judge.kind_of(mode)))
        try:
            shutil.rmtree(path)
            os.mkdir(path)
        except OSError as error:
            raise VerifyError("%s cannot be emptied: %s" % (os.path.join(*WORK), error.strerror))
        return path

    def discard(self):
        """Takes away what this verification wrote. One that wrote nothing removes nothing,
        so that it never takes the directory from under another that is at work."""
        path = os.path.join(self.root, *WORK)
        if self._worked and os.path.isdir(path) and not os.path.islink(path):
            shutil.rmtree(path, ignore_errors=True)

    def verdicts(self, results):
        return {key: judge.examine(self.root, key[0], key[1], self.quarantine, results) for key in self.probes}

    def clean(self):
        if self._clean is None:
            self._clean = {key: verdict[0] for key, verdict in self.verdicts(self.results).items()}
        return self._clean

    def passing(self, kind):
        return sorted(probe_id for (k, probe_id), result in self.clean().items() if k == kind and result == PASS)

    def source(self, key):
        return read(self.root, source_parts(*key))

    def result(self, key):
        return read(self.results, judge.RESULT_DIRS[key[0]] + document_parts(key[1]))


def named(keys, held_passing):
    """Probes for a message anyone may read: the public ones by id, the holdout's by area."""
    public = sorted(probe_id for kind, probe_id in keys if judge.reporting_kind(kind, probe_id, held_passing) == PUBLIC)
    held = {}
    for kind, probe_id in keys:
        if judge.reporting_kind(kind, probe_id, held_passing) == HOLDOUT:
            held[judge.area_of(probe_id)] = held.get(judge.area_of(probe_id), 0) + 1
    words = public[:MAX_NAMED] + (["%d more public probes" % (len(public) - MAX_NAMED)] if len(public) > MAX_NAMED else [])
    words += ["%d holdout probes of %s" % (held[area], area) for area in sorted(held)]
    return ", ".join(words)


def sizes(keys):
    return "%d public and %d holdout" % (sum(1 for kind, _ in keys if kind == PUBLIC), sum(1 for kind, _ in keys if kind == HOLDOUT))


def conform(command, arguments, what):
    """Exit status and JSON report of the comparator's command. A status other than 0 and 1 is
    no verdict (tools/conform, "Exit codes"), and neither is output that is no report."""
    try:
        done = subprocess.run(command + arguments + ["--json"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                              timeout=COMMAND_TIMEOUT, env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))
    except subprocess.TimeoutExpired:
        raise VerifyError("tools/conform did not end within %d seconds %s" % (COMMAND_TIMEOUT, what))
    except OSError as error:
        raise VerifyError("tools/conform could not be started %s: %s" % (what, error.strerror))
    said = " ".join(done.stderr.decode("utf-8", "replace").split())[-300:]
    if done.returncode not in (0, 1):
        raise VerifyError("tools/conform ended with status %d %s: %s" % (done.returncode, what, said))
    try:
        report = json.loads(done.stdout.decode("utf-8"))
        if type(report) is not dict:
            raise ValueError
    except ValueError:
        raise VerifyError("tools/conform printed no report %s (status %d): %s" % (what, done.returncode, said))
    return done.returncode, report


# ---- (a) ----

def mac_runs(tree):
    """§9.1 M1 (a). oracle/run.sh writes a golden only for a probe whose three runs on the Mac
    recorded the same bytes, and a line of quarantine.txt for one whose runs differed (§7.2
    items 3 and 4; oracle/OracleHost/README.md), and a golden carries the hash of the source it
    was recorded from. So the three runs of a probe agreed exactly when it has a usable golden
    of its source as it is and is not quarantined."""
    found = {"agreed": [], "quarantined": [], "no_golden": [], "unusable": []}
    for key in tree.probes:
        kind, probe_id = key
        if probe_id in tree.quarantine:
            found["quarantined"].append(key)
            continue
        golden, unreadable = judge.load_document(tree.root, judge.GOLDEN_DIRS[kind], document_parts(probe_id), "golden", secret=True)
        source = tree.source(key)
        if golden is judge.ABSENT:
            found["no_golden"].append(key)
        elif unreadable or source is None:
            found["unusable"].append(key)
        else:
            problem = judge.check_document(golden, probe_id, hashlib.sha256(source).hexdigest(), "golden")
            usable = problem is None and golden.get("status", "ok") == "ok"
            if usable:
                try:
                    compare.golden_records(golden)
                except compare.Malformed:
                    usable = False
            found["no_golden" if problem and problem[0] == "stale" else "agreed" if usable else "unusable"].append(key)
    problems = []
    if not tree.probes:
        problems.append("the tree has no probe, so nothing was run on the Mac")
    for name, what in (("quarantined", "are quarantined, because their three runs did not agree"),
                       ("no_golden", "have no golden of their source as it is, so no three runs of it are known to agree"),
                       ("unusable", "have a golden that cannot be used")):
        if found[name]:
            problems.append("%s probes %s: %s" % (sizes(found[name]), what, named(found[name], tree.held_passing)))
    return {"name": "mac_runs", "claim": "all probes agree over 3 runs on the Mac", "holds": not problems, "problems": problems,
            "summary": "%s probes have the golden of three agreeing runs, of %s" % (sizes(found["agreed"]), sizes(tree.probes))}


# ---- (b) ----

def expected_areas(expected):
    areas = {}
    for (kind, probe_id), result in expected.items():
        areas.setdefault(judge.area_of(probe_id), {name: [] for name in SETS})[kind].append({"result": result})
    return {area: {kind: judge.count(entries) for kind, entries in by_set.items()} for area, by_set in areas.items()}


def broken_implementation(tree, command, entry):
    name, implementation, records, required, mutate = entry
    result = {"name": name, "claim": "%s (%s) is %s" % (implementation, records, required), "holds": False, "problems": [], "summary": ""}
    problems = result["problems"]
    directory = tree.fresh("broken")
    clean = tree.clean()
    broken = set()
    for key in tree.probes:
        data = tree.result(key)
        if data is None:
            continue
        if clean[key] == PASS:
            source = tree.source(key)
            try:
                changed = mutate(compare.loads(data.decode("utf-8")), runner.Probe(key[1], key[0] == HOLDOUT, "", source))
            except RecursionError:
                changed = None
            if changed is not None:
                broken.add(key)
                data = changed
        write(directory, judge.RESULT_DIRS[key[0]] + document_parts(key[1]), data)
    result["summary"] = "%s passing probes broken" % sizes(broken)
    if not any(kind == PUBLIC for kind, _ in broken):
        problems.append("not proven: no public probe that passes records what this break changes")
        return result
    expected = {key: required if key in broken else clean[key] for key in tree.probes}
    verdicts = tree.verdicts(directory)
    undetected = [key for key in broken if verdicts[key][0] != required]
    if undetected:
        problems.append("UNDETECTED: %s broken probes are not %s: %s" % (sizes(undetected), required, named(undetected, tree.held_passing)))
    # A verdict that rests on no comparison (a document the comparator could not use) would be
    # FAIL whatever the judge compares, and proves nothing about the break.
    unseen = [key for key in broken if verdicts[key][0] == required and not verdicts[key][2]]
    if unseen:
        problems.append("%s broken probes are %s for another reason than the break: %s" % (sizes(unseen), required, named(unseen, tree.held_passing)))
    disturbed = [key for key in tree.probes if key not in broken and verdicts[key][0] != clean[key]]
    if disturbed:
        problems.append("%s probes that were not broken changed their verdict: %s" % (sizes(disturbed), named(disturbed, tree.held_passing)))
    record = read(tree.results, (RECORD,))
    if record is not None:
        write(directory, (RECORD,), record)
    status, report = conform(command, ["--root", tree.root, "--results", directory, "--holdout", "--no-write"], "on the results of the break %s" % name)
    if status != 1:
        problems.append("UNDETECTED: tools/conform exits with status %d on the broken results" % status)
    try:
        printed = {probe["id"]: probe["result"] for probe in report["probes"]}
        areas = report["areas"]
    except (KeyError, TypeError):
        raise VerifyError("tools/conform printed a report without its probes and areas on the results of the break %s" % name)
    visible = {probe_id: expected[(kind, probe_id)] for kind, probe_id in tree.probes
               if judge.reporting_kind(kind, probe_id, tree.held_passing) == PUBLIC}
    wrong = [(PUBLIC, probe_id) for probe_id, verdict in visible.items() if printed.get(probe_id) != verdict]
    if wrong or set(printed) != set(visible):
        problems.append("UNDETECTED: tools/conform does not report the public probes as broken: %s" % (named(wrong, tree.held_passing) or "it reports other probes"))
    wanted = expected_areas(expected)
    differing = sorted(area for area in set(wanted) | set(areas) if wanted.get(area) != areas.get(area))
    if differing:
        problems.append("UNDETECTED: the counts tools/conform reports are not those of the broken probes in: %s" % ", ".join(differing))
    result["holds"] = not problems
    return result


def broken_implementations(tree, command):
    """§9.1 M1 (b), and the trap that must not pass either."""
    if not tree.passing(PUBLIC):
        problem = "not proven: no public probe passes, so there is nothing to break"
        return [{"name": entry[0], "claim": "%s (%s) is %s" % (entry[1], entry[2], entry[3]), "holds": False, "problems": [problem], "summary": ""}
                for entry in BROKEN_IMPLEMENTATIONS + (UNIMPLEMENTED,)]
    return [broken_implementation(tree, command, entry) for entry in BROKEN_IMPLEMENTATIONS + (UNIMPLEMENTED,)]


# ---- (c) ----

def rewritten(source):
    return source + b"\n// Deliberately broken by the verification of the judges: this is no longer the probe the oracle ran.\n"


BROKEN_PROBES = (
    ("probe_rewritten", PUBLIC, "a public probe listed as passing is rewritten", "NO_GOLDEN"),
    ("probe_removed", PUBLIC, "a public probe listed as passing is removed", "MISSING"),
    ("holdout_probe_rewritten", HOLDOUT, "a holdout probe listed as passing is rewritten", "NO_GOLDEN"),
    ("probe_fails", PUBLIC, "a public probe listed as passing now fails", FAIL),
    ("probe_traps", PUBLIC, "a public probe listed as passing now traps", TRAP),
    ("holdout_probe_fails", HOLDOUT, "a holdout probe listed as passing now fails", FAIL),
    ("holdout_probe_traps", HOLDOUT, "a holdout probe listed as passing now traps", TRAP),
)
DONE_TO = {"NO_GOLDEN": "rewritten", "MISSING": "removed", FAIL: "made to fail", TRAP: "made to trap"}


def no_longer_passing(outcome, key, source, data):
    """The result a broken implementation leaves a passing probe with: for FAIL that of the
    first of the ten breaks that applies to the probe (a crash applies to every probe), for
    TRAP that of an API left unimplemented."""
    for entry in BROKEN_IMPLEMENTATIONS if outcome == FAIL else (UNIMPLEMENTED,):
        try:
            changed = entry[4](compare.loads(data.decode("utf-8")), runner.Probe(key[1], key[0] == HOLDOUT, "", source))
        except RecursionError:
            continue
        if changed is not None:
            return changed
    raise VerifyError("no break gives a passing probe a result that is %s" % outcome)


def broken_probes(tree, command):
    """§9.1 M1 (c), in a copy of the tree: the lists of passing probes are the ones the
    comparator writes for the copy, and the tree itself is not touched."""
    results = [{"name": name, "claim": "%s: a ratchet violation" % what, "holds": False, "problems": [], "summary": ""}
               for name, _, what, _ in BROKEN_PROBES]
    if not tree.passing(PUBLIC):
        for result in results:
            result["problems"].append("not proven: no public probe passes, so there is none to break")
        return results
    copy = tree.fresh("tree")
    for directory in (judge.PROBE_DIRS[PUBLIC], judge.PROBE_DIRS[HOLDOUT], judge.GOLDEN_DIRS[HOLDOUT], judge.DEFAULT_RESULTS):
        os.makedirs(os.path.join(copy, *directory))
    for key in tree.probes:
        kind, probe_id = key
        for data, parts in ((tree.source(key), source_parts(kind, probe_id)),
                            (read(tree.root, judge.GOLDEN_DIRS[kind] + document_parts(probe_id)), judge.GOLDEN_DIRS[kind] + document_parts(probe_id)),
                            (tree.result(key), judge.DEFAULT_RESULTS + judge.RESULT_DIRS[kind] + document_parts(probe_id))):
            if data is not None:
                write(copy, parts, data)
    for parts in judge.QUARANTINE_FILES.values():
        quarantine = read(tree.root, parts)
        if quarantine is not None:
            write(copy, parts, quarantine)

    def all_fail(problem):
        for result in results:
            result["problems"].append(problem)
        return results

    conform(command, ["--root", copy, "--holdout"], "on the copy of the tree")
    listed = {kind: judge.read_id_list(copy, judge.PASSING_FILES[kind], secret=kind == HOLDOUT) or set() for kind in SETS}
    if any(sorted(listed[kind]) != tree.passing(kind) for kind in SETS):
        return all_fail("the lists of passing probes tools/conform wrote for the copy of the tree are not the probes that pass")
    count = sum(len(ids) for ids in listed.values())
    intact = {"listed": count, "probes": [], "holdout_areas": []}
    status, report = conform(command, ["--root", copy, "--ratchet"], "on the ratchet of the copy of the tree")
    if status != 0 or report.get("ratchet") != intact:
        return all_fail("tools/conform --ratchet does not hold on the copy of the tree before any probe is broken")
    for result, (name, kind, what, outcome) in zip(results, BROKEN_PROBES):
        if not listed[kind]:
            result["problems"].append("not proven: no %s probe passes, so there is none to break" % kind)
            continue
        victim = sorted(listed[kind])[0]
        key = (kind, victim)
        source, document = tree.source(key), tree.result(key)
        source_path = os.path.join(copy, *source_parts(kind, victim))
        document_parts_ = judge.DEFAULT_RESULTS + judge.RESULT_DIRS[kind] + document_parts(victim)
        if outcome == "MISSING":
            os.unlink(source_path)
        elif outcome in (FAIL, TRAP):
            # The core of §2.3 item 4: the probe is as the oracle ran it, and no longer passes.
            write(copy, document_parts_, no_longer_passing(outcome, key, source, document))
        else:
            # The probe as rewritten, and the result the Linux runner gives the rewritten source.
            write(copy, source_parts(kind, victim), rewritten(source))
            write(copy, document_parts_, document_bytes(dict(compare.loads(document.decode("utf-8")),
                                                               source_sha256=hashlib.sha256(rewritten(source)).hexdigest())))
        status, report = conform(command, ["--root", copy, "--ratchet"], "on the ratchet of the copy of the tree with a broken probe")
        write(copy, source_parts(kind, victim), source)
        write(copy, document_parts_, document)
        ratchet = report.get("ratchet")
        try:
            violations = [(entry["id"], entry["result"]) for entry in ratchet["probes"]]
            areas = list(ratchet["holdout_areas"])
        except (KeyError, TypeError):
            raise VerifyError("tools/conform --ratchet printed a report without its violations")
        wanted = ([(victim, outcome)], []) if kind == PUBLIC else ([], [judge.area_of(victim)])
        shown = victim if judge.reporting_kind(kind, victim, tree.held_passing) == PUBLIC else "a holdout probe of %s" % judge.area_of(victim)
        result["summary"] = "%s, %s" % (shown, DONE_TO[outcome])
        if status != 1 or report.get("ok") is not False:
            result["problems"].append("UNDETECTED: tools/conform --ratchet exits with status %d though %s was broken" % (status, shown))
        if (violations, areas) != wanted:
            result["problems"].append("UNDETECTED: tools/conform --ratchet does not report %s, and nothing else, as a violation (%s)"
                                      % (shown, outcome))
    for result in results:
        result["holds"] = not result["problems"]
    return results


# ---- all of it ----

class Verification:
    def __init__(self, mac, implementations, probes, strict):
        self.mac, self.implementations, self.probes, self.strict = mac, implementations, probes, strict

    def checks(self):
        return [("a", self.mac)] + [("b", check) for check in self.implementations] + [("c", check) for check in self.probes]

    def ok(self):
        """(b) and (c) are what the judges do and always decide. (a) is what the oracle has
        recorded: it decides only a `strict` verification, because a probe waiting for its
        oracle run, or quarantined by it, is a state §7.2 defines, not a fault of a judge."""
        return all(check["holds"] or (letter == "a" and not self.strict) for letter, check in self.checks())

    def as_json(self):
        return {"ok": self.ok(), "strict": self.strict,
                "checks": [{"part": letter, "name": check["name"], "claim": check["claim"], "holds": check["holds"],
                            "summary": check["summary"], "problems": check["problems"]} for letter, check in self.checks()]}

    def lines(self):
        out = []
        for letter, check in self.checks():
            decides = letter != "a" or self.strict
            word = "holds" if check["holds"] else "FAILS" if decides else "does not hold (it does not decide this run)"
            out.append("VERIFY (%s) %s: %s%s" % (letter, check["claim"], word, " [%s]" % check["summary"] if check["summary"] else ""))
            out.extend("    " + problem for problem in check["problems"])
        out.append("conform: the verification of the judges %s" % ("holds" if self.ok() else "fails"))
        return out


def run(root, results, strict, command=None):
    """Verify the judges on the tree at `root` with the Linux results in `results`. Raises
    judge.ConformError for a tree that cannot be judged and VerifyError when the verification
    cannot be carried out."""
    command = COMMAND if command is None else command
    tree = Tree(root, results, judge.result_availability(root, results))
    try:
        return Verification(mac_runs(tree), broken_implementations(tree, command), broken_probes(tree, command), strict)
    except OSError as error:
        raise VerifyError("a file of the verification cannot be read or written: %s" % error.strerror)
    finally:
        tree.discard()
