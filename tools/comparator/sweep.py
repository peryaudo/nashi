# SPDX-License-Identifier: Apache-2.0
"""The seed-sensitivity sweep (ADR-0056 (e); tools/seed-sweep).

The judge runs the probe host with Swift's hash seed pinned (ADR-0056 (a)), so that its verdict is
repeatable; that does not make a pass that depends on the seed correct. The sweep runs the probes of
both sets of every area that conformance/TARGET_AREAS.txt lists, a fixed number of times, each run
under a random hash seed, judges each run as a plain run that writes nothing, and reports every probe
whose result is not the same in all of them. It decides nothing for a merge and is no part of
`make check`: the supervisor queues each probe it reports as a burndown on Sources/.

What it prints names a public probe by its id and the holdout only by area and count (RULEBOOK
R56); the full account, each run's result of every probe that changed, holdout ids included, is
written to seed-sweep.txt below the runner's sealed directory, replacing the account of an earlier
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


def judge_run(root, results, area):
    """{(set, id): result} of both sets of the area, judged on `results` without writing."""
    report = judge.run(root, prefix=area, holdout=True, results_dir=results, mode="plain", write=False)
    if report.problems:
        raise SweepError(["the judge found a problem in the results of %s: %s" % (area, problem) for problem in report.problems])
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
    `close`); the sweep asks only for runs that are not pinned. `sealed` is the directory, below a
    path the hooks close, for the full account. Returns STEADY or CHANGED; a ConformError, a
    SweepError, or the runner's Stop is the caller's to report, after the account says how far
    the sweep came."""
    check_runs(runs)
    areas = sorted(areas)
    if any(type(area) is not str or not judge.AREA.match(area) for area in areas) or len(set(areas)) != len(areas):
        raise judge.ConformError("the areas to sweep are given once each as <Module>/<Area>")
    account_path = os.path.join(sealed, ACCOUNT)
    shown_path = os.path.relpath(account_path, root)
    os.makedirs(sealed, exist_ok=True)
    if not areas:
        write_account(sealed, ["no area is listed in conformance/TARGET_AREAS.txt; nothing was run"])
        say("seed-sweep: conformance/TARGET_AREAS.txt lists no area; nothing was run")
        return STEADY
    history = []
    try:
        for number in range(1, runs + 1):
            found = {}
            for area in areas:
                session = run(area, False)
                try:
                    found.update(judge_run(root, session.results, area))
                finally:
                    session.close()
            history.append(found)
            say("seed-sweep: run %d of %d done" % (number, runs))
    except BaseException as error:
        lines = ["the sweep did not finish: %d of %d runs of %s were judged when it stopped (%s)"
                 % (len(history), runs, ", ".join(areas), type(error).__name__)]
        lines += list(error.args[0]) if isinstance(error, SweepError) else []
        lines += account_lines(history)
        write_account(sealed, lines)
        if isinstance(error, SweepError):
            raise SweepError(["the runs could not be judged; the account is in %s" % shown_path])
        raise
    lines = ["%d runs of %s, each under a random hash seed" % (runs, ", ".join(areas))] + account_lines(history)
    write_account(sealed, lines)
    changed = changes(history)
    for (kind, probe_id), results in changed:
        if kind == judge.PUBLIC:
            say("SEED-SENSITIVE %s: %s" % (probe_id, tally(results)))
    holdout_areas = sorted({judge.area_of(probe_id) for (kind, probe_id), _ in changed if kind == judge.HOLDOUT})
    for area in holdout_areas:
        count = sum(1 for (kind, probe_id), _ in changed if kind == judge.HOLDOUT and judge.area_of(probe_id) == area)
        say("SEED-SENSITIVE %d holdout probe%s of %s" % (count, "" if count == 1 else "s", area))
    public = sum(1 for (kind, _), _ in changed if kind == judge.PUBLIC)
    say("seed-sweep: %d runs of %d area%s under a random hash seed: %s; the full account is in %s"
        % (runs, len(areas), "" if len(areas) == 1 else "s",
           "%d public and %d holdout probes changed their result" % (public, len(changed) - public) if changed
           else "no probe changed its result", shown_path))
    return CHANGED if changed else STEADY


def changes(history):
    """[((set, id), [result of each run])] of every probe whose result is not the same in all runs."""
    keys = sorted(set().union(*history)) if history else []
    sequences = [(key, [found.get(key, MISSING) for found in history]) for key in keys]
    return [(key, results) for key, results in sequences if len(set(results)) > 1]


def account_lines(history):
    changed = changes(history)
    steady = len(set().union(*history)) - len(changed) if history else 0
    lines = ["%s %s changed its result: %s" % (kind, probe_id, ", ".join(results)) for (kind, probe_id), results in changed]
    return lines + ["%d probes had the same result in every run judged" % steady]


def write_account(sealed, lines):
    judge.write_atomically(os.path.join(sealed, ACCOUNT), "".join(line + "\n" for line in lines))
