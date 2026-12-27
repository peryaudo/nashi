# SPDX-License-Identifier: Apache-2.0
"""The seed-sensitivity sweep (ADR-0056 (e); tools/seed-sweep).

The judge runs the probe host with Swift's hash seed pinned (ADR-0056 (a)), so that its verdict is
repeatable; that does not make a pass that depends on the seed correct. The sweep runs the probes of
both sets of every area that conformance/TARGET_AREAS.txt lists: once with the seed pinned, as the
judge does, then a fixed number of times each under a random hash seed, then once more pinned. It
judges each run as a plain run that writes nothing and reports two kinds of probe:

- SEED-SENSITIVE: both pinned runs agree and at least one random-seed run differs from them, so a
  probe that passes only under the pinned seed is reported even when every random run agrees;
- UNSTEADY: the two pinned runs disagree, so the probe changes for another cause than the seed
  (ADR-0056 (d)) and is not reported under the seed.

An area whose optional library is absent from the first pinned build is reported once and left
out of the remaining runs.

It decides nothing for a merge and is no part of `make check`: the planner queues each probe it
reports as a burndown on Sources/. Because the last run is pinned, the result documents it leaves
in the runners' results directories are those of a pinned run, never of a random seed.

What it prints names a public probe by its id and the holdout only by area and count
(.claude/agents/nashi-reviewer.md R56); the full account, each run's result of every probe it reports,
holdout ids included, is written to seed-sweep.txt below the runner's sealed directory, replacing the account of an earlier
sweep, and says so when the sweep did not finish.
"""
import os

import judge

RUNS = 10
MIN_RUNS, MAX_RUNS = 2, 50
ACCOUNT = "seed-sweep.txt"
# The result of a probe that a run did not report at all.
MISSING = "MISSING"
STEADY, CHANGED = 0, 1
SEED, UNSTEADY = "SEED-SENSITIVE", "UNSTEADY"


class SweepError(Exception):
    """The runs could not be judged; the message names no holdout probe."""


def check_runs(runs):
    if type(runs) is not int or not MIN_RUNS <= runs <= MAX_RUNS:
        raise judge.ConformError("the number of runs is a whole number from %d to %d" % (MIN_RUNS, MAX_RUNS))
    return runs


def tally(results):
    """`3 PASS, 2 FAIL`: how often each result came, the most frequent first, then by name."""
    counts = {}
    for result in results:
        counts[result] = counts.get(result, 0) + 1
    return ", ".join("%d %s" % (n, result) for result, n in sorted(counts.items(), key=lambda item: (-item[1], item[0])))


def judge_run(root, results, area, unavailable):
    """The verdicts of both sets of the area, or None if its library is unavailable."""
    report = judge.run(root, prefix=area, holdout=True, results_dir=results, mode="plain", write=False,
                       unavailable=unavailable)
    if report.problems:
        raise SweepError(["the judge found a problem in the results of %s: %s" % (area, problem) for problem in report.problems])
    if area in report.optional_skips:
        return None
    found = {}
    for entry in report.entries:
        key = (entry["set"], entry["id"])
        if key in found:
            raise SweepError(["the judge reported %s of %s twice" % (entry["id"], area)])
        found[key] = entry["result"]
    if not any(kind == judge.PUBLIC for kind, _ in found):
        raise SweepError(["a run of %s reported no public probe of it" % area])
    return found


def sweep(root, areas, run, sealed, runs=RUNS, say=print):
    """The sweep (module docstring) over `areas`. `run(prefix, pinned)` makes a run of both sets
    under the filter, with the hash seed pinned or not, and returns its session (`results`,
    `unavailable`, `close`). `sealed` is the directory, below a path the hooks close, for the full account.
    Returns STEADY or CHANGED; a ConformError, a SweepError, or the runner's Stop is the caller's
    to report, after the account says how far the sweep came."""
    check_runs(runs)
    areas = list(areas)
    if any(type(area) is not str or not judge.AREA.match(area) for area in areas) or len(set(areas)) != len(areas):
        raise judge.ConformError("the areas to sweep are given once each as <Module>/<Area>")
    areas.sort()
    account_path = os.path.join(sealed, ACCOUNT)
    shown_path = os.path.relpath(account_path, root)
    os.makedirs(sealed, exist_ok=True)
    if not areas:
        write_account(sealed, ["no area is listed in conformance/TARGET_AREAS.txt; nothing was run"])
        say("seed-sweep: conformance/TARGET_AREAS.txt lists no area; nothing was run")
        return STEADY
    pinned, random = [], []
    left_out = {}
    held_passing = judge.held_passing_ids(root)

    def one_run(seed_pinned):
        found = {}
        for area in areas:
            if area in left_out:
                continue
            session = run(area, seed_pinned)
            try:
                unavailable = getattr(session, "unavailable", {})
                verdicts = judge_run(root, session.results, area, unavailable)
                if verdicts is None:
                    if pinned:
                        raise SweepError(["optional library availability changed during the sweep of %s" % area])
                    line = "LEFT OUT %s: %s absent from the build" % (area, unavailable[area])
                    left_out[area] = line
                    say(line)
                else:
                    found.update(verdicts)
            finally:
                session.close()
        return found
    try:
        pinned.append(one_run(True))
        say("seed-sweep: the first run under the pinned hash seed done")
        for number in range(1, runs + 1):
            random.append(one_run(False))
            say("seed-sweep: run %d of %d under a random hash seed done" % (number, runs))
        pinned.append(one_run(True))
        say("seed-sweep: the second run under the pinned hash seed done")
    except BaseException as error:
        lines = ["the sweep did not finish: %d of 2 pinned runs and %d of %d random-seed runs of %s were judged when it stopped (%s)"
                 % (len(pinned), len(random), runs, ", ".join(areas), type(error).__name__)]
        lines += list(error.args[0]) if isinstance(error, SweepError) else []
        lines += list(left_out.values())
        lines += account_lines(pinned, random)
        write_account(sealed, lines)
        if isinstance(error, SweepError):
            raise SweepError(["the runs could not be judged; the account is in %s" % shown_path])
        raise
    judged_areas = [area for area in areas if area not in left_out]
    write_account(sealed, ["2 runs under the pinned hash seed and %d under a random one, of %s"
                           % (runs, ", ".join(judged_areas) or "no areas")] + list(left_out.values())
                  + account_lines(pinned, random))
    found = [(label, (judge.reporting_kind(kind, probe_id, held_passing), probe_id), first, others)
             for label, (kind, probe_id), first, others in findings(pinned, random)]
    for label, (kind, probe_id), first, others in found:
        if kind == judge.PUBLIC:
            say("%s %s: pinned %s; random seeds %s" % (label, probe_id, ", ".join(first), tally(others)))
    for label in (SEED, UNSTEADY):
        held = [judge.area_of(probe_id) for one, (kind, probe_id), _, _ in found if one == label and kind == judge.HOLDOUT]
        for area in sorted(set(held)):
            count = held.count(area)
            say("%s %d holdout probe%s of %s" % (label, count, "" if count == 1 else "s", area))
    say("seed-sweep: %d runs of %d area%s under a random hash seed and 2 pinned: %s; the full account is in %s"
        % (runs, len(judged_areas), "" if len(judged_areas) == 1 else "s", summary(found), shown_path))
    return CHANGED if found else STEADY


def findings(pinned, random):
    """[(SEED or UNSTEADY, (set, id), [pinned results], [random-seed results])], by (set, id):
    UNSTEADY when the pinned runs disagree, SEED when they agree and a random-seed run differs."""
    keys = sorted(set().union(*pinned, *random))
    found = []
    for key in keys:
        first = [one.get(key, MISSING) for one in pinned]
        others = [one.get(key, MISSING) for one in random]
        if len(set(first)) > 1:
            found.append((UNSTEADY, key, first, others))
        elif first and any(result != first[0] for result in others):
            found.append((SEED, key, first, others))
    return found


def summary(found):
    if not found:
        return "no probe changed its result"
    parts = []
    for label in (SEED, UNSTEADY):
        public = sum(1 for one, (kind, _), _, _ in found if one == label and kind == judge.PUBLIC)
        held = sum(1 for one, (kind, _), _, _ in found if one == label and kind == judge.HOLDOUT)
        parts.append("%d public and %d holdout probes %s" % (public, held, label))
    return "; ".join(parts)


def account_lines(pinned, random):
    found = findings(pinned, random)
    total = len(set().union(*pinned, *random))
    lines = ["%s %s %s: pinned %s; random seeds %s" % (kind, probe_id, label, ", ".join(first), ", ".join(others) or "none")
             for label, (kind, probe_id), first, others in found]
    return lines + ["%d probes had the same result in every run judged" % (total - len(found))]


def write_account(sealed, lines):
    judge.write_atomically(os.path.join(sealed, ACCOUNT), "".join(line + "\n" for line in lines))
