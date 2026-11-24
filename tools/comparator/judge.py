# SPDX-License-Identifier: Apache-2.0
"""Judging probes (PROMPT.md §7.3, §7.4, §2.3.4; PROMPT_AMENDMENTS items 1 and 14).

Finds the probes, classifies each as PASS / FAIL / NO_GOLDEN / QUARANTINED / TRAP, keeps
conformance/STATUS.json and the lists of passing probes, and evaluates the ratchet and the
merge gate. The layout and the document formats are described in tools/comparator/README.md.
"""
import fcntl
import hashlib
import json
import os
import re
import tempfile

import compare

PASS, FAIL, NO_GOLDEN, QUARANTINED, TRAP = "PASS", "FAIL", "NO_GOLDEN", "QUARANTINED", "TRAP"
RESULTS = (PASS, FAIL, NO_GOLDEN, QUARANTINED, TRAP)
PUBLIC, HOLDOUT = "public", "holdout"
PROBE_DIRS = {PUBLIC: ("conformance", "probes"), HOLDOUT: ("conformance", "holdout")}
GOLDEN_DIRS = {PUBLIC: ("conformance", "goldens"), HOLDOUT: ("conformance", "goldens", "_holdout")}
PASSING_FILES = {PUBLIC: ("conformance", "PASSING.txt"), HOLDOUT: ("conformance", "goldens", "_holdout", "PASSING.txt")}
RESULT_DIRS = {PUBLIC: (), HOLDOUT: ("_holdout",)}
DEFAULT_RESULTS = (".build", "conform", "results")
COMPONENT = r"[A-Za-z0-9_]+"
PROBE_ID = re.compile(r"^%s(/%s){2}$" % (COMPONENT, COMPONENT))
FILTER = re.compile(r"^%s(/%s){0,2}$" % (COMPONENT, COMPONENT))
OVERFIT_POINTS = 10


class ConformError(Exception):
    """The conformance tree or the request is unusable; nothing can be judged."""


def area_of(probe_id):
    return "/".join(probe_id.split("/")[:2])


def matches(name, prefix):
    return prefix is None or name == prefix or name.startswith(prefix + "/")


def in_scope(probe_id, prefix):
    """True if the probe lies under the filter; a filter may be a module, an area, or a probe id."""
    return matches(probe_id, prefix)


def area_in_scope(area, prefix):
    return prefix is None or matches(area, prefix) or matches(prefix, area)


def discover(root, kind):
    """Sorted probe ids of one set: the paths of its .swift files without the extension. Names
    starting with "." (editor locks, caches) are skipped, as tools/gen-registry skips them."""
    top = os.path.join(root, *PROBE_DIRS[kind])
    ids = []
    for directory, subdirectories, files in os.walk(top):
        subdirectories[:] = sorted(d for d in subdirectories if not d.startswith("."))
        for name in sorted(files):
            if name.startswith(".") or not name.endswith(".swift"):
                continue
            probe_id = os.path.relpath(os.path.join(directory, name), top)[:-len(".swift")].replace(os.sep, "/")
            if not PROBE_ID.match(probe_id) or probe_id.startswith("_holdout/"):
                raise ConformError("%s is not at <Module>/<Area>/<name>.swift with a usable name" % os.path.join(*PROBE_DIRS[kind], probe_id + ".swift"))
            ids.append(probe_id)
    return sorted(ids)


def read_id_list(path):
    """Probe ids of a line-oriented list (PASSING.txt, quarantine.txt): the first word of each
    line; blank lines and # comments are skipped."""
    ids = set()
    if not os.path.exists(path):
        return ids
    with open(path) as f:
        for number, line in enumerate(f, 1):
            words = line.split("#", 1)[0].split()
            if not words:
                continue
            if not PROBE_ID.match(words[0]):
                raise ConformError("%s:%d: %r is not a probe id" % (path, number, words[0]))
            ids.add(words[0])
    return ids


def load_json(path):
    with open(path, encoding="utf-8") as f:
        return compare.loads(f.read())


def sha256_of(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def judge_probe(root, kind, probe_id, quarantine, results_dir):
    """Returns (result, details) for one probe. The order of the checks is the definition of the
    five results: quarantine first, then the golden, then the Linux result, then the comparison."""
    if probe_id in quarantine:
        return QUARANTINED, []
    source = os.path.join(root, *PROBE_DIRS[kind], probe_id + ".swift")
    golden_path = os.path.join(root, *GOLDEN_DIRS[kind], probe_id + ".json")
    if not os.path.exists(golden_path):
        return NO_GOLDEN, []
    try:
        golden = load_json(golden_path)
    except (OSError, ValueError, RecursionError) as error:
        return FAIL, ["the golden cannot be read: %s" % error]
    if type(golden) is not dict:
        return FAIL, ["malformed golden: the document must be an object"]
    if golden.get("probe", probe_id) != probe_id:
        return FAIL, ["malformed golden: it belongs to the probe %s" % compare.show(golden.get("probe"))]
    if golden.get("status", "ok") != "ok":
        return FAIL, ["malformed golden: its status is %s; goldens exist only for clean runs" % compare.show(golden.get("status"))]
    source_hash = sha256_of(source)
    if "source_sha256" in golden and golden["source_sha256"] != source_hash:
        return NO_GOLDEN, ["the golden was recorded from a different version of the probe source; it needs an oracle run"]
    result_path = os.path.join(results_dir, *RESULT_DIRS[kind], probe_id + ".json")
    if not os.path.exists(result_path):
        return FAIL, ["there is no Linux result for this probe"]
    try:
        actual = load_json(result_path)
    except (OSError, ValueError, RecursionError) as error:
        return FAIL, ["the Linux result cannot be read: %s" % error]
    if type(actual) is not dict:
        return FAIL, ["malformed result: the document must be an object"]
    if actual.get("probe") != probe_id:
        return FAIL, ["malformed result: it belongs to the probe %s" % compare.show(actual.get("probe"))]
    if "source_sha256" in actual and actual["source_sha256"] != source_hash:
        return FAIL, ["the Linux result was produced from a different version of the probe source"]
    status = actual.get("status", "ok")
    if status == "trap":
        return TRAP, ["unimplemented: %s" % compare.show(actual.get("trap"))]
    if status != "ok":
        return FAIL, ["the probe did not finish on Linux: status %s %s" % (compare.show(status), compare.show(actual.get("detail", "")))]
    differences = compare.compare_documents(golden, actual, system_font=probe_id.split("/")[1] == "SystemFont")
    return (FAIL, differences) if differences else (PASS, [])


def empty_counts():
    counts = {"total": 0}
    counts.update((result.lower(), 0) for result in RESULTS)
    return counts


def count(entries):
    counts = empty_counts()
    for entry in entries:
        counts["total"] += 1
        counts[entry["result"].lower()] += 1
    return counts


def judged(counts):
    return counts["total"] - counts["quarantined"]


def rates_diverge(public, holdout):
    """True if the pass rates over the non-quarantined probes differ by more than 10 points."""
    n1, n2 = judged(public), judged(holdout)
    if n1 == 0 or n2 == 0:
        return False
    return abs(public["pass"] * n2 - holdout["pass"] * n1) * 100 > OVERFIT_POINTS * n1 * n2


class Report:
    def __init__(self):
        self.entries = []            # {"id", "set", "result", "details"}
        self.areas = {}              # area -> {set: counts}
        self.ratchet = []            # {"id", "set", "result", "details"} for listed probes that do not pass
        self.overfit = []            # areas whose public and holdout pass rates diverge
        self.gate = []               # reasons the gate is closed
        self.listed = 0              # size of the lists the ratchet was checked against
        self.problems = []           # anything else that makes the run fail

    def ok(self):
        not_passing = [e for e in self.entries if e["result"] not in (PASS, QUARANTINED)]
        return not (not_passing or self.ratchet or self.overfit or self.gate or self.problems)


def run(root, prefix=None, holdout=False, results_dir=None, mode="plain", write=True):
    """Judge the probes under `prefix`. mode is "plain", "ratchet" (only the listed probes, all of
    them) or "gate" (PROMPT_AMENDMENTS item 14). Only a plain run writes STATUS.json and the lists
    of passing probes; the judging modes leave the tree untouched."""
    if prefix is not None:
        prefix = prefix.rstrip("/")
        if not FILTER.match(prefix):
            raise ConformError("the filter %r is not <Module>[/<Area>[/<name>]]" % prefix)
    if mode == "gate" and (not holdout or prefix is None):
        raise ConformError("the gate judges one area including its holdout: --gate --holdout --filter <Module>/<Area>")
    if mode == "ratchet" and prefix is not None:
        raise ConformError("the ratchet is checked over every listed probe; it takes no filter")
    results_dir = results_dir or os.path.join(root, *DEFAULT_RESULTS)
    quarantine = read_id_list(os.path.join(root, "conformance", "quarantine.txt"))
    sets = [PUBLIC, HOLDOUT] if holdout or mode == "ratchet" else [PUBLIC]
    probes = {kind: discover(root, kind) for kind in sets}
    if len(sets) == 2:
        both = sorted(set(probes[PUBLIC]) & set(probes[HOLDOUT]))
        if both:
            raise ConformError("probe ids exist in both the public set and the holdout: %s" % ", ".join(sorted({area_of(i) for i in both})))
    listed = {kind: read_id_list(os.path.join(root, *PASSING_FILES[kind])) for kind in sets}
    report = Report()
    report.listed = sum(len(ids) for ids in listed.values())
    verdicts = {}

    def verdict(kind, probe_id):
        if (kind, probe_id) not in verdicts:
            verdicts[(kind, probe_id)] = judge_probe(root, kind, probe_id, quarantine, results_dir)
        return verdicts[(kind, probe_id)]

    if mode != "ratchet":
        for kind in sets:
            for probe_id in probes[kind]:
                if in_scope(probe_id, prefix):
                    result, details = verdict(kind, probe_id)
                    report.entries.append({"id": probe_id, "set": kind, "result": result, "details": details})
        if not report.entries and prefix is not None:
            report.problems.append("no probes match the filter %s" % prefix)
        for entry in report.entries:
            report.areas.setdefault(area_of(entry["id"]), {})
        for area in report.areas:
            for kind in sets:
                report.areas[area][kind] = count(e for e in report.entries if e["set"] == kind and area_of(e["id"]) == area)
            if holdout and rates_diverge(report.areas[area][PUBLIC], report.areas[area][HOLDOUT]):
                report.overfit.append(area)

    # The ratchet (§2.3.4): a listed probe must still exist and pass, unless it is quarantined.
    everywhere = mode in ("ratchet", "gate")
    for kind in sets:
        existing = set(probes[kind])
        for probe_id in sorted(listed[kind]):
            if probe_id in quarantine or not (everywhere or in_scope(probe_id, prefix)):
                continue
            if probe_id not in existing:
                report.ratchet.append({"id": probe_id, "set": kind, "result": "MISSING", "details": ["the probe is listed as passing but its source is gone"]})
                continue
            result, details = verdict(kind, probe_id)
            if result != PASS:
                report.ratchet.append({"id": probe_id, "set": kind, "result": result, "details": details})

    if mode == "gate":
        for area in sorted(report.areas):
            public, held = report.areas[area][PUBLIC], report.areas[area][HOLDOUT]
            if judged(public) == 0:
                report.gate.append("%s: no public probe was judged" % area)
            if judged(held) == 0:
                report.gate.append("%s: no holdout probe was judged" % area)
            not_passing = judged(public) - public["pass"], judged(held) - held["pass"]
            if not_passing[0] or not_passing[1]:
                report.gate.append("%s: %d public and %d holdout probes do not pass" % (area, not_passing[0], not_passing[1]))
            if area in report.overfit:
                report.gate.append("%s: the public and holdout pass rates differ by more than %d points" % (area, OVERFIT_POINTS))
        if report.ratchet:
            report.gate.append("the ratchet is violated in: %s" % ", ".join(sorted({area_of(v["id"]) for v in report.ratchet})))

    if mode == "plain" and write:
        record(root, report, prefix, sets, quarantine)
    return report


def write_atomically(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path):
        with open(path) as f:
            if f.read() == text:
                return
    handle, temporary = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".conform-")
    with os.fdopen(handle, "w") as f:
        f.write(text)
    os.chmod(temporary, 0o644)
    os.replace(temporary, path)


def record(root, report, prefix, sets, quarantine):
    """Bring the lists of passing probes and STATUS.json up to date with a plain run.

    A list only grows by probes that pass; a listed probe that fails stays listed (that is the
    ratchet), and only a quarantined probe leaves it. STATUS.json holds counts per area and set,
    and a run replaces the counts of exactly the areas and sets it judged in full."""
    conformance = os.path.join(root, "conformance")
    os.makedirs(conformance, exist_ok=True)
    lock = os.open(conformance, os.O_RDONLY)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        for kind in sets:
            path = os.path.join(root, *PASSING_FILES[kind])
            before = read_id_list(path)
            after = (before | {e["id"] for e in report.entries if e["set"] == kind and e["result"] == PASS}) - quarantine
            if after != before:
                write_atomically(path, "".join(i + "\n" for i in sorted(after)))
        if prefix is None or len(prefix.split("/")) <= 2:
            write_status(os.path.join(conformance, "STATUS.json"), report, prefix, sets)
    finally:
        os.close(lock)


def write_status(path, report, prefix, sets):
    areas = {}
    if os.path.exists(path):
        try:
            with open(path) as f:
                old = json.load(f)
            for module, entry in old.get("modules", {}).items():
                for name, by_set in entry.get("areas", {}).items():
                    areas["%s/%s" % (module, name)] = {k: v for k, v in by_set.items() if k in (PUBLIC, HOLDOUT)}
        except (ValueError, AttributeError) as error:
            raise ConformError("%s cannot be read: %s" % (path, error))
    for area in set(areas) | set(report.areas):
        if not area_in_scope(area, prefix):
            continue
        by_set = areas.setdefault(area, {})
        for kind in sets:
            counts = report.areas.get(area, {}).get(kind)
            if counts and counts["total"]:
                by_set[kind] = counts
            else:
                by_set.pop(kind, None)
        if not by_set:
            del areas[area]
    if not areas and not os.path.exists(path):
        return
    modules = {}
    total = empty_counts()
    for area in sorted(areas):
        module, name = area.split("/")
        entry = modules.setdefault(module, dict(empty_counts(), areas={}))
        entry["areas"][name] = areas[area]
        for counts in areas[area].values():
            for key in total:
                entry[key] += counts.get(key, 0)
                total[key] += counts.get(key, 0)
    write_atomically(path, json.dumps({"total": total, "modules": modules}, indent=1, sort_keys=True) + "\n")
