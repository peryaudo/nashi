# SPDX-License-Identifier: Apache-2.0
"""Kept-branch state, as specified by harness/item-result.md."""
import hashlib
import json
import os
import re
import stat
import tempfile
from datetime import datetime
from pathlib import Path

from flow_common import unmet_lines, unmet_note_path

PHASES = {
    "area": ("Spec and probes", "Oracle", "Work", "Review"),
    "fix": ("Work", "Review"),
}
ENDS = {"landed", "outside", "item"}


def fingerprint(data):
    return hashlib.sha256(data).hexdigest()


def goal_hash(goal):
    return fingerprint(goal.encode())


def read_text(path):
    # O_NONBLOCK also covers a file replaced by a FIFO between open and fstat.
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise ValueError(f"not a regular file: {path}")
        with os.fdopen(fd, encoding="utf-8", closefd=False) as source:
            return source.read()
    finally:
        os.close(fd)


def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError(f"duplicate key: {key}")
        obj[key] = value
    return obj


def decode(data):
    return json.loads(data, object_pairs_hook=unique_object)


def write(path, state):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as tmp:
        try:
            json.dump(state, tmp)
            tmp.close()
            try:
                os.replace(tmp.name, path)
            except IsADirectoryError:
                # A malformed entry cannot block a restart. Keep its contents.
                saved = Path(tempfile.mkdtemp(prefix="invalid-", dir=path.parent))
                path.rename(saved)
                os.replace(tmp.name, path)
        finally:
            Path(tmp.name).unlink(missing_ok=True)


def record_path(state, item):
    directory = state / "phases"
    try:
        if not stat.S_ISDIR(directory.lstat().st_mode):
            raise ValueError(f"not a directory: {directory}")
    except FileNotFoundError:
        pass
    return directory / (item.replace("/", "_") + ".json")


def valid(state, item):
    if not isinstance(state, dict) or state.keys() != {"version", "item", "flow", "pid", "completed", "end"}:
        return False
    flow = state["flow"]
    if (type(state["version"]) is not int or state["version"] != 1 or state["item"] != item
            or not isinstance(flow, str) or flow not in PHASES or type(state["pid"]) is not int or state["pid"] <= 0):
        return False
    completed, end = state["completed"], state["end"]
    if end is not None and (
        not isinstance(end, dict) or end.keys() - {"given"} != {"kind", "failure"}
        or not isinstance(end["kind"], str) or end["kind"] not in ENDS
        or not isinstance(end["failure"], str) or not end["failure"]
        or "given" in end and not (end["kind"] == "item" and valid_given(end["given"]))
    ):
        return False
    if completed is None:
        return True
    return (isinstance(completed, dict) and completed.keys() == {"phase", "goal", "patch", "commits", "open", "work_result"}
            and completed["phase"] in PHASES[flow]
            and isinstance(completed["goal"], str) and re.fullmatch(r"[0-9a-f]{64}", completed["goal"])
            and isinstance(completed["patch"], str) and re.fullmatch(r"(?:[0-9a-f]{40}|[0-9a-f]{64})?", completed["patch"])
            and isinstance(completed["commits"], str) and re.fullmatch(r"[0-9a-f]{64}", completed["commits"])
            and isinstance(completed["open"], list) and all(isinstance(p, str) for p in completed["open"])
            and valid_work_result(completed["work_result"], item, flow))


def valid_given(given):
    """The tree and time of a saved failure (harness/item-result.md, earlier verdicts)."""
    return (isinstance(given, dict) and given.keys() == {"tip", "main", "time"}
            and all(isinstance(value, str) for value in given.values())
            and all(re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", given[key]) for key in ("tip", "main"))
            and re.fullmatch(r"\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ", given["time"]) is not None)


def valid_work_result(result, item, flow):
    if result is None:
        return True
    if isinstance(result, dict) and result.keys() == {"unmetReview"}:
        points = result["unmetReview"]
        return (isinstance(points, dict) and bool(points)
                and all(unmet_lines(point) == [point] and valid_unmet_decision(decision)
                        for point, decision in points.items()))
    return (
        flow == "fix" and isinstance(result, dict)
        and result.keys() in ({"item", "exit", "result"}, {"item", "exit", "result", "fuzz"})
        and result["item"] == item and type(result["exit"]) is int and isinstance(result["result"], str)
        and ("fuzz" not in result or valid_fuzz_stats(result["fuzz"], result["exit"])))


def valid_unmet_decision(decision):
    if not isinstance(decision, dict):
        return False
    if not decision:
        return True
    reason = decision.get("reason")
    if not isinstance(reason, str) or not reason.strip():
        return False
    if decision.get("verdict") == "holds":
        return (decision.keys() - {"repairable"} == {"verdict", "reason"}
                and type(decision.get("repairable", False)) is bool)
    return (decision.get("verdict") == "open" and decision.keys() == {"verdict", "reason", "file"}
            and bool(unmet_note_path(decision["file"])))


# The command and planner contracts are in fuzz/minimize/README.md and item-result.md.
def valid_fuzz_stats(stats, exit_code):
    fields = {"module", "cases", "diffs", "minimized", "passed"}
    if (not isinstance(stats, dict) or stats.keys() != fields
            or not isinstance(stats["module"], str) or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", stats["module"])
            or any(type(stats[key]) is not int for key in ("cases", "diffs", "minimized"))
            or not 0 <= stats["minimized"] <= stats["diffs"] <= stats["cases"]):
        return False
    return exit_code == 0 and stats["diffs"] == 0 and stats["passed"] is None


def read_record(path, item):
    try:
        state = decode(read_text(path))
        if valid(state, item):
            return state, ""
    except FileNotFoundError:
        return None, "no phase record"
    except (OSError, ValueError, RecursionError):
        pass
    return None, "unreadable or inconsistent phase record"


def start_record(item, flow, pid, previous):
    completed = None
    if previous and previous["flow"] == flow and previous["end"] and previous["end"]["kind"] == "outside":
        completed = previous["completed"]
    return dict(version=1, item=item, flow=flow, pid=pid, completed=completed, end=None)


def cancel(state_dir, item, flow, pid, *, restart=False):
    path = record_path(state_dir, item)
    previous, _ = read_record(path, item)
    if previous and previous["pid"] == pid:
        if previous["end"] is not None and not restart:
            return
        state = previous
    else:
        # The dispatcher may stop the child before its driver opens the journal.
        state = start_record(item, flow, pid, previous)
    if restart:
        state["completed"] = None
    state["end"] = dict(kind="outside", failure="cancelled by the dispatcher")
    write(path, state)


class Journal:
    def __init__(self, directory, item, flow):
        self.path = record_path(directory, item)
        self.previous, self.reason = read_record(self.path, item)
        self.state = start_record(item, flow, os.getpid(), self.previous)
        self.save()  # Consume the previous end before any steps can start.

    def save(self):
        write(self.path, self.state)

    def finish(self, kind, failure, given=None):
        self.state["end"] = dict(kind=kind, failure=failure)
        if kind == "item" and given:
            self.state["end"]["given"] = given
        self.save()

    def checkpoint(self, phase, goal, patch, commits, points, work_result):
        self.state["completed"] = dict(phase=phase, goal=goal, patch=patch, commits=commits,
                                       open=list(points), work_result=work_result)
        self.save()

    def invalidate(self, phase):
        completed = self.state["completed"]
        phases = PHASES[self.state["flow"]]
        if completed and phase in phases and phases.index(phase) <= phases.index(completed["phase"]):
            self.state["completed"] = None
            self.save()

    def choose(self, kept, goal, patch, commits, *, repaired=False):
        flow = self.state["flow"]
        phases = PHASES[flow] + ("Land",)
        previous = self.previous
        end = previous["end"] if previous else None
        reason = self.reason
        completed = previous["completed"] if previous else None
        if not kept:
            reason = "no kept branch"
        elif previous and previous["flow"] != flow:
            reason = "the flow changed"
        elif previous and end is None:
            reason = "the previous run has an unknown end"
        elif previous and end["kind"] != "outside":
            reason = f"the previous run ended as {end['kind']}"
        elif repaired:
            reason = "Start needed a repair"
        elif previous and not completed:
            reason = "no completed phase record"
        elif completed and completed["goal"] != goal:
            reason = "the goal hash changed"
        elif completed and completed["patch"] != patch:
            reason = "the patch-id changed"
        elif completed and completed["commits"] != commits:
            reason = "the branch commits changed without changing the patch-id"
        elif completed:
            self.state["completed"] = completed
            self.save()
            phase = completed["phase"]
            reason = (f"{self.path.name} records completed {phase}; record exists, goal hash matches, "
                      "patch-id matches, previous end was outside the item")
            return phases[phases.index(phase) + 1], reason, completed
        self.state["completed"] = None
        self.save()
        return phases[0], reason, {}


def legacy_checkpoint(history, item, flow, goal, commit_dates):
    """Accept only an unambiguous transition from a finished phase in the newest log."""
    slug = item.replace("/", "_")
    try:
        if not stat.S_ISDIR(history.lstat().st_mode):
            return None
        candidates = [(int(entry.name[len(slug) + 1:]), entry) for entry in history.iterdir()
                      if re.fullmatch(re.escape(slug) + r"\.[0-9]+", entry.name)]
        if not candidates:
            return None
        _, latest = max(candidates)
        if latest.is_symlink() or not latest.is_dir():
            return None
        entries = [line.split(" ", 1) for line in read_text(latest / "log").splitlines()]
        events = [event for _, event in entries]
        stamp = [datetime.fromisoformat(date.replace("Z", "+00:00")).timestamp() for date, _ in entries]
        if stamp != sorted(stamp) or any(not date.endswith("Z") for date, _ in entries):
            return None
        runs = [event for event in events if event.startswith("run ")]
        prefix = f"run {flow} "
        if len(runs) != 1 or not runs[0].startswith(prefix) or not events[-1].startswith("result "):
            return None
        args, end = decode(runs[0][len(prefix):]), decode(events[-1][7:])
        if (args["id"] != item or args["goal"] != goal or end["item"] != item
                or end["branch"] != "item/" + slug or end["status"] not in ("blocked", "conflict-limit")
                or not isinstance(end["reason"], str) or not end["reason"]):
            return None
        transitions = [(i, event[6:]) for i, event in enumerate(events) if event.startswith("phase ")]
        if (not transitions or transitions[0][1] != "Start"
                or any(event.startswith(("completed phase ", "start from ")) for event in events)):
            return None
        # Old logs did not record completions. Land directly after a successful
        # reviewer step proves Review was accepted, even if Land retried.
        last_review = next((i for i in range(len(transitions) - 1, -1, -1)
                            if transitions[i][1] != "Land"), -1)
        if last_review < 1 or last_review + 1 == len(transitions):
            return None
        review, phase = transitions[last_review]
        land = transitions[last_review + 1][0]
        if (phase != "Review" or land <= review + 2
                or events[land - 2] != "agent reviewer start"
                or not re.fullmatch(r"agent reviewer end [0-9.]+s ok", events[land - 1])):
            return None
        required = PHASES[flow][:-1]
        if flow == "area" and args.get("kind") == "baseline":
            required = required[:-1]
        earlier = iter(title for _, title in transitions[:last_review])
        if not all(title in earlier for title in required):
            return None
        # Git stores whole seconds. A commit in the same second may be later.
        if any(date >= int(stamp[land - 1]) for date in commit_dates):
            return None
        result = None
        if args.get("kind") in ("fuzz", "app"):
            planner = end["forPlanner"]
            result = {key: planner[key] for key in ("item", "exit", "result", "fuzz") if key in planner}
            if not valid_work_result(result, item, flow):
                return None
        return end["reason"], result
    except (OSError, ValueError, TypeError, KeyError, IndexError, OverflowError, RecursionError):
        return None
