# SPDX-License-Identifier: Apache-2.0
"""The retraction of chance passes (ADR-0056 (b); tools/conform --retract-chance-passes).

A probe leaves a list of passing probes outside quarantine in this way only: harness/merge-request
runs `tools/conform --retract-chance-passes --holdout --adr <n>` in its worktree, on main plus the
unit, before the unit's `make check`, when the request carries the flag. A listed probe that does
not pass in a run under the pinned hash seed is retracted only when all of these hold, and when one
of them fails for any such probe nothing is written and the exit status is 1:

  1. its area is not in conformance/TARGET_AREAS.txt, neither on main nor in the unit;
  2. the unit changes no file under Sources/, conformance/probes/, conformance/holdout/,
     conformance/goldens/, or toolchain/, nor conformance/quarantine.txt;
  3. it is not PASS in each of three runs under the pinned seed, with the same result each time;
  4. in up to MAX_UNPINNED runs of its area under a random seed it is PASS at least once and not
     PASS at least once.

A listed probe whose source is gone is never a chance pass: it is refused too. With every condition
holding, the lists of passing probes lose exactly those probes, STATUS.json takes the counts of the
last pinned run of each of their areas, each retracted public id is printed, and of the holdout
only the area and a count (.claude/agents/nashi-reviewer.md R56); the full account, holdout ids
included, is written to retract.txt below the runner's sealed directory either way.
"""
import fcntl
import json
import os
import re
import subprocess

import judge

MAX_UNPINNED = 30
PINNED_RUNS = 3
DECISIONS = "DECISIONS.md"
# What a unit may not change for one of its probes to be retracted (condition 2): the tree the
# probes see, and the record the oracle and the comparator keep.
CLOSED_DIRS = ("Sources", "conformance/probes", "conformance/holdout", "conformance/goldens", "toolchain")
CLOSED_FILES = ("conformance/quarantine.txt",)
TARGET_AREAS = ("conformance", "TARGET_AREAS.txt")
ACCOUNT = "retract.txt"
REFUSED, DONE = 1, 0


class Refusal(Exception):
    """A condition does not hold for the listed probes it carries, as (set, id, why)."""


def adr_name(root, number):
    """`ADR-<nnnn>` for a decision that DECISIONS.md of the tree records, or a ConformError."""
    if type(number) is not int or not 1 <= number <= 9999:
        raise judge.ConformError("--adr takes the number of the decision that allows the retraction, 1 to 9999")
    name = "ADR-%04d" % number
    try:
        text = judge.read_text(root, (DECISIONS,))
    except (OSError, ValueError) as error:
        raise judge.ConformError("%s cannot be read: %s" % (DECISIONS, getattr(error, "strerror", None) or error))
    if text is None or not re.search(r"^## %s\b" % re.escape(name), text, re.M):
        raise judge.ConformError("%s records no %s; a retraction is made only under a decision that is recorded" % (DECISIONS, name))
    return name


def git(root, *args):
    try:
        done = subprocess.run(["git", "-C", root] + list(args), stdin=subprocess.DEVNULL, capture_output=True)
    except OSError as error:
        raise judge.ConformError("git cannot be run (%s), so what the unit changes cannot be told" % error.strerror)
    if done.returncode != 0:
        raise judge.ConformError("git %s exited with status %d, so what the unit changes cannot be told: %s"
                                 % (args[0], done.returncode, done.stderr.decode("utf-8", "replace").strip()[-500:]))
    return done.stdout


def unit_paths(root, base):
    """Every path the tree changes against the merge base of `base` and HEAD: committed or not,
    and untracked files that are not ignored."""
    merge_base = git(root, "merge-base", base, "HEAD").decode().strip()
    changed = git(root, "diff", "--name-only", "--no-renames", "-z", merge_base, "--")
    untracked = git(root, "ls-files", "-z", "--others", "--exclude-standard")
    return {path.decode("utf-8", "surrogateescape") for path in (changed + untracked).split(b"\0") if path}


def closed_changes(paths):
    """The places of condition 2 that the paths change: a directory or a file, never a path below them."""
    touched = set()
    for path in paths:
        for directory in CLOSED_DIRS:
            if path == directory or path.startswith(directory + "/"):
                touched.add(directory + "/")
        if path in CLOSED_FILES:
            touched.add(path)
    return sorted(touched)


def target_areas(root, base):
    """The areas conformance/TARGET_AREAS.txt lists in the tree or in `base`: lines that are neither
    empty nor comments. Whether the lines are in the list's format is for the comparator's other
    modes to say; here a line of either version is enough to keep its area's probes."""
    areas = set()
    text = judge.read_text(root, TARGET_AREAS)
    texts = [text or ""]
    held = git(root, "ls-tree", "--name-only", base, "--", "/".join(TARGET_AREAS)).strip()
    if held:
        texts.append(git(root, "show", "%s:%s" % (base, "/".join(TARGET_AREAS))).decode("utf-8", "replace"))
    for one in texts:
        areas.update(line.strip() for line in one.split("\n") if line.strip() and not line.strip().startswith("#"))
    return areas


def shown(kind, probe_id, held_passing):
    """How a probe is named on standard output: a public id, or only the area of a holdout one."""
    return probe_id if judge.reporting_kind(kind, probe_id, held_passing) == judge.PUBLIC else "a holdout probe of %s" % judge.area_of(probe_id)


def judged(root, results, prefix, unavailable):
    """{(set, id): result} of both sets under `prefix`, judged on `results`, and the report."""
    report = judge.run(root, prefix=prefix, holdout=True, results_dir=results, mode="plain", write=False, unavailable=unavailable)
    return {(entry["set"], entry["id"]): entry["result"] for entry in report.entries}, report


def run_and_judge(run, root, prefix, pinned):
    session = run(prefix, pinned)
    try:
        unavailable = getattr(session, "unavailable", {})
        if prefix in unavailable:
            raise judge.ConformError("%s was left out because %s is absent" % (prefix, unavailable[prefix]))
        return judged(root, session.results, prefix, unavailable)
    finally:
        session.close()


def retract(root, number, run, sealed, say=print, base="main", unpinned_runs=MAX_UNPINNED):
    """The mode (module docstring). `run(prefix, pinned)` makes a run of both sets under the filter
    (every probe for None), with the hash seed pinned or not, and returns its session (`results`,
    `close`). `sealed` is the directory, below a path the hooks close, for the full account.
    Returns the exit status; a ConformError or the runner's Stop is the caller's to report."""
    name = adr_name(root, number)
    held_passing = judge.held_passing_ids(root)
    closed = closed_changes(unit_paths(root, base))
    listed_areas = target_areas(root, base)
    account = []
    try:
        session = run(None, True)
        try:
            unavailable = getattr(session, "unavailable", {})
            ratchet = judge.run(root, holdout=True, results_dir=session.results, mode="ratchet", write=False,
                                unavailable=unavailable).ratchet
            first, _ = judged(root, session.results, None, unavailable)
        finally:
            session.close()
        candidates = sorted((v["set"], v["id"]) for v in ratchet)
        if not candidates:
            say("conform: every listed probe passes under the pinned hash seed; nothing is retracted")
            write_account(sealed, ["nothing to retract under %s" % name])
            return DONE
        refusals = []
        for kind, probe_id in candidates:
            account.append("%s %s %s: listed, and %s in the first pinned run" % (name, kind, probe_id, first.get((kind, probe_id), "MISSING")))
            if (kind, probe_id) not in first:
                refusals.append((kind, probe_id, "is listed and its source is gone; that is no chance pass"))
            elif judge.area_of(probe_id) in listed_areas:
                refusals.append((kind, probe_id, "is of an area that %s lists, so a listed probe that does not pass is a ratchet "
                                                 "violation (condition 1)" % "/".join(TARGET_AREAS)))
            elif closed:
                refusals.append((kind, probe_id, "does not pass under the pinned hash seed, and the unit changes %s, which a unit "
                                                 "whose listed probes are retracted leaves alone (condition 2)" % ", ".join(closed)))
        if refusals:
            raise Refusal(refusals)
        areas = sorted({judge.area_of(probe_id) for _, probe_id in candidates})
        pinned = {candidate: [first[candidate]] for candidate in candidates}
        last = {}
        for _ in range(PINNED_RUNS - 1):
            for area in areas:
                results, last[area] = run_and_judge(run, root, area, True)
                for candidate in candidates:
                    if judge.area_of(candidate[1]) == area:
                        pinned[candidate].append(results.get(candidate, "MISSING"))
        for candidate in candidates:
            account.append("%s %s %s: pinned runs: %s" % (name, candidate[0], candidate[1], ", ".join(pinned[candidate])))
            if len(set(pinned[candidate])) != 1:
                refusals.append(candidate + ("differs between the pinned runs (%s): the pin does not decide it, so it has "
                                             "another cause (condition 3)" % ", ".join(pinned[candidate]),))
        if refusals:
            raise Refusal(refusals)
        seen = {candidate: set() for candidate in candidates}
        for area in areas:
            own = [candidate for candidate in candidates if judge.area_of(candidate[1]) == area]
            runs = 0
            while runs < unpinned_runs and not all({True, False} <= seen[candidate] for candidate in own):
                results, _ = run_and_judge(run, root, area, False)
                runs += 1
                for candidate in own:
                    seen[candidate].add(results.get(candidate) == judge.PASS)
            for candidate in own:
                account.append("%s %s %s: %d runs under a random seed: %s" % (name, candidate[0], candidate[1], runs,
                                                                              "PASS and not PASS" if len(seen[candidate]) == 2
                                                                              else "always PASS" if True in seen[candidate] else "never PASS"))
                if len(seen[candidate]) != 2:
                    refusals.append(candidate + ("was %s in %d runs of its area under a random seed; only a probe that is both "
                                                 "is a chance pass (condition 4)" % ("always PASS" if True in seen[candidate] else "never PASS", runs),))
        if refusals:
            raise Refusal(refusals)
    except Refusal as refusal:
        for kind, probe_id, why in refusal.args[0]:
            say("conform: nothing is retracted: %s %s" % (shown(kind, probe_id, held_passing), why))
            account.append("%s refused: %s %s %s" % (name, kind, probe_id, why))
        write_account(sealed, account)
        say("conform: the full account is in %s" % os.path.relpath(os.path.join(sealed, ACCOUNT), root))
        return REFUSED
    record(root, candidates, last)
    for kind, probe_id in candidates:
        account.append("%s retracted %s %s" % (name, kind, probe_id))
    write_account(sealed, account)
    reported = [(judge.reporting_kind(kind, probe_id, held_passing), probe_id) for kind, probe_id in candidates]
    for kind, probe_id in reported:
        if kind == judge.PUBLIC:
            say("RETRACTED %s" % probe_id)
    for area in sorted({judge.area_of(probe_id) for kind, probe_id in reported if kind == judge.HOLDOUT}):
        count = sum(1 for kind, probe_id in reported if kind == judge.HOLDOUT and judge.area_of(probe_id) == area)
        say("RETRACTED %d holdout probe%s of %s" % (count, "" if count == 1 else "s", area))
    say("conform: retracted under %s: %d public and %d holdout probes that passed by chance; the full account is in %s"
        % (name, sum(1 for kind, _ in reported if kind == judge.PUBLIC), sum(1 for kind, _ in reported if kind == judge.HOLDOUT),
           os.path.relpath(os.path.join(sealed, ACCOUNT), root)))
    return DONE


def record(root, retracted, reports):
    """Takes the retracted probes off their lists and gives each of their areas in STATUS.json the
    counts of its last pinned run, under the lock the comparator's record takes. Both lists are
    read and checked before either is written."""
    conformance = os.path.join(root, "conformance")
    lock = os.open(conformance, os.O_RDONLY)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        kept = {}
        for kind in (judge.PUBLIC, judge.HOLDOUT):
            before = judge.read_id_list(root, judge.PASSING_FILES[kind], secret=kind == judge.HOLDOUT) or set()
            gone = {probe_id for one, probe_id in retracted if one == kind}
            if gone - before:
                raise judge.ConformError("a probe to retract left its list while the runs were made; nothing is written")
            if gone:
                kept[kind] = before - gone
        for kind, ids in kept.items():
            judge.write_atomically(os.path.join(root, *judge.PASSING_FILES[kind]), "".join(i + "\n" for i in sorted(ids)))
        areas = judge.read_status(root) or {}
        probes = {kind: judge.discover(root, kind) for kind in (judge.PUBLIC, judge.HOLDOUT)}
        for area, report in sorted(reports.items()):
            judge.update_status(areas, report, area, [judge.PUBLIC, judge.HOLDOUT], probes)
        judge.write_atomically(os.path.join(root, *judge.STATUS_FILE), json.dumps(judge.render_status(areas), indent=1, sort_keys=True) + "\n")
    finally:
        os.close(lock)


def write_account(sealed, lines):
    os.makedirs(sealed, exist_ok=True)
    judge.write_atomically(os.path.join(sealed, ACCOUNT), "".join(line + "\n" for line in lines))
