# SPDX-License-Identifier: Apache-2.0
"""Read-only detectors for ADR-0204(B). Publication belongs to tools/dispatch."""

from collections import Counter, defaultdict, deque
from contextlib import contextmanager
from datetime import datetime
import json
import os
from pathlib import Path
import re
import stat
from statistics import median
import subprocess

NIGHTLY_PERIOD = 24 * 3600
LOOKBACK = 7 * NIGHTLY_PERIOD
SLOW_RATIO = 3
FULL_OUTCOME = {"Land": "check-completed", "failure-origin": "0"}
MIN_TIMING_SAMPLES = 5
SHARED_RATIO = 1.5
# harness/next-work.md, version 1.
BACKLOG_LINE = re.compile(r"^- \[([ !x])\] (?:area|baseline|fix|fuzz|app) (\S+)(?: after=(\S+))? -- (.*)")
BACKLOG_SUBJECT = re.compile(r"^\[M\d+\]\[backlog\] (.*)$")
NIGHTLY_SUBJECT = re.compile(r"^\[M\d+\]\[nightly\] Record the full run of (\d{4}-\d{2}-\d{2})$")
# The replay of a failed landing, not the quick `--listed` question (failure-origin.md).
ORIGIN = re.compile(r"\] (?:.* )?harness/failure-origin(?: --version [0-9]+)? (?!-)\S+$")
# Landing log records are documented in harness/item-result.md, version 1.
LAND_END = re.compile(r"^shell end \S+s exit 1 \[\.\] harness/land \S+(?: --command .+)?$")
CHECK_WAIT = re.compile(r"waiting for a place to check \(([0-9]+) ahead\)")
CHECK_WAIT_END = re.compile(r"wait for a place to check ended after [0-9]+\.[0-9]s")
LAND_SHELL_END = re.compile(r"shell end \S+s exit \S+ \[\.\] harness/land \S+(?: .*)?")
PATCH = r"([0-9a-f]{40}|[0-9a-f]{64}|\(empty\))"
PHASE_COMPLETED = re.compile(r"completed phase (.+) goal [0-9a-f]{64} patch-id " + PATCH)
PHASE_ENTERED = re.compile(r"entered phase (.+) patch-id " + PATCH + r"(?: tip ([0-9a-f]{40}|[0-9a-f]{64}))?")
ORACLE_REQUEST = re.compile(r"shell (start|end \S+s exit -?\d+) \[.*\] (?:\S*/)?harness/oracle-request(?: .*)?")
AGENT_START = re.compile(r"agent \S+ start")
AGENT_END = re.compile(r"agent \S+ end ([0-9]+)s .+")
GOLDENS_CHECK_END = re.compile(r"shell end [0-9]+s exit (-?[0-9]+) \[.*\] tools/conform --goldens")
SHORT_AGENT_SECONDS = 10
PHASE_ORDER = ("Start", "Spec and probes", "Oracle", "Work", "Review", "Land")
REPETITION_ALARMS = {"repeated-landing-patch", "repeated-phase-completion", "repeated-phase-return"}
LIVE_RUN_ALARMS = {"live-run-unchanged-patch", "live-run-agent-starts"}
PHASE_WINDOW = 3600
UNCHANGED_PATCH_SECONDS = 2 * PHASE_WINDOW
TIMING_ALARMS = REPETITION_ALARMS | LIVE_RUN_ALARMS | {"slow-" + name for name in FULL_OUTCOME}
WORK_ALARMS = {"shared-reason", "reason-phrase", "starvation", "live-run-prerequisite"}
HARNESS_TEST_COMMAND = re.compile(r"python3 harness/tests/[\w.-]+\.py")
JOURNAL_ALARMS = {"main-test-failure-burst", "repeated-item", "repeated-stuck-item", "nightly-uncommitted",
                  "monitor-hook-rejection", "worker-hook-rejection", "worker-hook-rejection-burst"}
SHELL_EXIT = re.compile(r"^shell end \S+s exit (-?\d+) \[")


def epoch(stamp):
    time = datetime.fromisoformat(stamp)
    if time.tzinfo is None:
        raise ValueError(f"timestamp has no offset: {stamp!r}")
    return time.timestamp()


def unique(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON key")
    return result


@contextmanager
def record_file(path):
    def opener(name, flags):
        return os.open(name, flags | os.O_NOFOLLOW | os.O_NONBLOCK)

    with open(path, "rb", opener=opener) as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise ValueError(f"{path}: expected a regular file")
        yield stream


def parse_event(raw, where):
    # harness/dispatch-journal.md, version 1.
    try:
        if not raw.endswith(b"\n"):
            raise ValueError("incomplete event")
        row = json.loads(raw, object_pairs_hook=unique)
        if not isinstance(row, dict) or not isinstance(row.get("event"), str):
            raise ValueError("expected an event object")
        return epoch(row["t"]), row
    except (TypeError, KeyError, ValueError) as error:
        raise ValueError(f"{where}: {error}") from error


class EventReader:
    """Remember the offset of complete records. Reopen when the journal is replaced."""

    def __init__(self):
        self.identity = None
        self.offset = 0
        self.records = []

    def read(self, path, since):
        with record_file(path) as stream:
            info = os.fstat(stream.fileno())
            identity = (info.st_dev, info.st_ino)
            if self.identity != identity or info.st_size < self.offset:
                self.identity, self.offset, self.records = identity, 0, []
            stream.seek(self.offset)
            added = []
            for raw in stream:
                added.append(parse_event(raw, f"{path} at byte {stream.tell() - len(raw)}"))
            self.offset = stream.tell()
        self.records = [entry for entry in (*self.records, *added) if entry[0] >= since]
        return self.records


def git(root, *args):
    result = subprocess.run(["git", "-C", root, *args], capture_output=True, text=True)
    if result.returncode:
        raise ValueError(f"git {args[0]} exited {result.returncode}: {result.stderr.strip()}")
    return result.stdout


def backlog_changes(patch):
    """Read queue transitions from first-parent patches, ignoring edits to a queued line."""
    for record in patch.split("\x1e"):
        if not record.strip():
            continue
        header, _, diff = record.strip().partition("\n")
        sha, ts, subject = header.split(" ", 2)
        backlog_subject = BACKLOG_SUBJECT.fullmatch(subject)
        closing = backlog_subject is not None and backlog_subject[1].startswith("Close ")
        before, after = {}, {}
        stuck_before, stuck_after = {}, {}
        for line in diff.splitlines():
            if line.startswith(("+", "-")) and (match := BACKLOG_LINE.fullmatch(line[1:])):
                target = after if line.startswith("+") else before
                state, item = match.group(1, 2)
                if item in target:
                    raise ValueError(f"{sha}: duplicate backlog transition for {item}")
                target[item] = state
                if state == "!" and (row := stuck_line(line[1:])) is not None:
                    reasons = stuck_before if line.startswith("-") else stuck_after
                    reasons[item] = normalized_reason(row)
        closed = [item for item, state in before.items()
                  if state == " " and (after.get(item) == "x" or (closing and item not in after))]
        queued = [item for item, state in after.items() if state == " " and before.get(item) != " "]
        change = dict(commit=sha, at=int(ts), closed=closed, queued=queued, planner=backlog_subject is not None)
        if stuck := {item: reason for item, reason in stuck_after.items() if stuck_before.get(item) != reason}:
            change["stuck"] = stuck
        yield change


def live_plan_changes(root, base, tip):
    """Compare each committed transition since a run took its queue snapshot."""
    patch = git(root, "log", "--first-parent", "--reverse",
                "--format=%x1e%H %ct %(trailers:key=Nashi-Role,valueonly,unfold)%x00",
                "--diff-merges=first-parent", "-p", "-U0", "--no-color", "--no-ext-diff", "--no-textconv",
                f"{base}..{tip}", "--", "BACKLOG.md")
    for record in patch.split("\x1e"):
        if not record.strip():
            continue
        header, _, diff = record.partition("\0")
        commit, at, role = header.split(" ", 2)
        before, after = {}, {}
        for line in diff.splitlines():
            if line.startswith(("+", "-")) and (match := BACKLOG_LINE.fullmatch(line[1:])):
                state, item, prerequisites, body = match.groups()
                target = after if line.startswith("+") else before
                if item in target:
                    raise ValueError(f"{commit}: duplicate backlog transition for {item}")
                goal, reason = body, ""
                if state == "!":
                    goal, sep, detail = body.partition(" -- stuck: ")
                    goal, reason = (goal, "stuck: " + detail) if sep else (body, "")
                target[item] = (state, set((prerequisites or "").split(",")) - {""}, goal, reason)
        for item in before.keys() | after.keys():
            old = before.get(item)
            new = after.get(item)
            added = new[1] - old[1] if old and new and new[0] != "x" else set()
            removed = old[1] - new[1] if old and new and new[0] != "x" else (old[1] if old else set())
            reason, restart = "", False
            if role.strip() == "planner" and old and new:
                if old[0] != "!" and new[0] == "!" and new[3].startswith("stuck: planner:"):
                    reason = new[3]
                elif new[0] == " " and old[2] != new[2]:
                    reason, restart = "planner changed the goal", True
            elif role.strip() == "planner" and old and old[0] == " ":
                reason = "planner removed the line"
            yield item, dict(commit=commit, at=int(at)), added, removed, reason, restart


def git_records(root, tip, since):
    # An extra period lets the oldest retained ended event match its start and commit.
    recent = f"--since-as-filter=@{int(since - NIGHTLY_PERIOD)}"
    patch = git(root, "log", "--first-parent", "--reverse", recent, "--format=%x1e%H %ct %s",
                "--diff-merges=first-parent", "-p", "-U0", "--no-ext-diff", "--no-textconv", tip, "--", "BACKLOG.md")
    rows = git(root, "log", "--first-parent", recent, "--format=%ct %H %s",
               "--grep=^\\[M[0-9]*\\]\\[nightly\\]", tip)
    nightlies = []
    for row in rows.splitlines():
        ts, sha, subject = row.split(" ", 2)
        if match := NIGHTLY_SUBJECT.fullmatch(subject):
            nightlies.append({"commit": sha, "at": int(ts), "date": match[1]})
    status = git(root, "log", "--first-parent", "-1", "--format=%ct %H", tip, "--",
                 "conformance/STATUS.json").split()
    recorded = dict(at=int(status[0]), commit=status[1]) if status else None
    return list(backlog_changes(patch)), nightlies, recorded


class RunActivity:
    def __init__(self):
        self.kind = None
        self.patch = self.patch_at = self.phase = self.last_agent_start = None
        self.phase_changes = []
        self.patch_phases = set()
        self.revisited_phase = self.waiting_for_oracle = False
        self.agent_starts = self.patch_agent_starts = self.patch_phase_index = 0

    def observe(self, at, message):
        if message.startswith(("run fix ", "run area ")):
            _, flow, args = message.split(" ", 2)
            if self.kind is not None:
                raise ValueError("duplicate run record")
            record = json.loads(args, object_pairs_hook=unique)
            if not isinstance(record, dict) or not isinstance(record.get("kind", flow), str):
                raise ValueError("invalid run kind")
            self.kind = record.get("kind", flow)
        elif message.startswith("phase "):
            phase = message.removeprefix("phase ")
            if self.phase is not None and phase != self.phase:
                self.phase_changes.append(at)
                self.revisited_phase |= phase in self.patch_phases
            self.patch_phases.add(phase)
            self.phase = phase
        elif match := PHASE_ENTERED.fullmatch(message) or PHASE_COMPLETED.fullmatch(message):
            if match[2] != self.patch:
                self.patch, self.patch_at = match[2], at
                self.patch_agent_starts = self.agent_starts
                self.patch_phase_index = len(self.phase_changes)
                self.patch_phases.clear()
                self.revisited_phase = False
        elif message.startswith(("entered phase ", "completed phase ")):
            raise ValueError("malformed phase record")
        elif AGENT_START.fullmatch(message):
            self.agent_starts += 1
            self.last_agent_start = at
        elif match := ORACLE_REQUEST.fullmatch(message):
            self.waiting_for_oracle = match[1] == "start"

    def figures(self, now):
        return dict(phase_changes_last_hour=sum(now - PHASE_WINDOW < at <= now for at in self.phase_changes),
                    patch_changed_at=self.patch_at, agent_starts=self.agent_starts)

    def alarms(self, now, peers):
        if self.patch_at is None or self.phase == "Oracle" or self.waiting_for_oracle:
            return
        recent = sum(now - PHASE_WINDOW < at <= now for at in self.phase_changes[self.patch_phase_index:])
        if recent < 2:
            return
        evidence = dict(patch_id=self.patch, patch_changed_at=self.patch_at, recent_phase_changes=recent)
        if now - self.patch_at >= UNCHANGED_PATCH_SECONDS:
            yield dict(kind="live-run-unchanged-patch", at=self.patch_at + UNCHANGED_PATCH_SECONDS, **evidence)
        if self.revisited_phase and len(peers) >= MIN_TIMING_SAMPLES:
            typical = median(peers)
            count = self.agent_starts - self.patch_agent_starts
            if count > SLOW_RATIO * max(typical, 1):
                yield dict(kind="live-run-agent-starts", at=max(self.last_agent_start, self.phase_changes[-1]),
                           agent_starts_since_patch=count,
                           typical_agent_starts=typical, sample_count=len(peers), **evidence)


def read_timing(path, now, live, starts=None):
    """Use run-flow timestamps only. Never copy arbitrary log lines into an alarm."""
    starts = starts or {}
    land = origin = first = last = None
    check_wait = None
    finished = []
    checked = False
    reviewed_patch = landing_patch = None
    failed_patches = {}
    repetitions = []
    cycle_alarms = []
    completions = Counter()
    patch = phase = tip = pending_return = None
    backwards = 0
    failed_goldens = False
    activity = RunActivity()
    try:
        with record_file(path) as file:
            for raw in file:
                if not raw.endswith(b"\n"):
                    if live:
                        break
                    raise ValueError(f"{path}: incomplete log record")
                stamp, _, message = raw.decode("utf-8").rstrip("\n").partition(" ")
                try:
                    at = epoch(stamp)
                    activity.observe(at, message)
                except ValueError as error:
                    raise ValueError(f"{path}: {error}") from error
                first = at if first is None else first
                last = at
                if land is not None and CHECK_WAIT.fullmatch(message):
                    check_wait = at
                elif check_wait is not None and (CHECK_WAIT_END.fullmatch(message)
                                                 or LAND_SHELL_END.fullmatch(message)):
                    land += at - check_wait
                    check_wait = None
                if message.startswith("phase "):
                    next_phase = message.removeprefix("phase ")
                    # Confirm the previous return after its destination had a chance to work.
                    if pending_return is not None:
                        backwards += 1
                        if backwards == 3:
                            cycle_alarms.append(pending_return)
                    pending_return = None
                    if (live and patch is not None and phase in PHASE_ORDER and next_phase in PHASE_ORDER
                            and at >= starts.get("repeated-phase-return", -float("inf"))
                            and PHASE_ORDER.index(next_phase) < PHASE_ORDER.index(phase)
                            and not (failed_goldens and next_phase == "Spec and probes")):
                        pending_return = dict(kind="repeated-phase-return", at=at, patch_id=patch,
                                              phase=next_phase, previous_phase=phase)
                        if tip is not None:
                            pending_return["tip"] = tip
                    failed_goldens = False
                    phase = next_phase
                    if land is not None:
                        finished.append(("Land", land, check_wait if check_wait is not None else at,
                                         "check-completed" if checked else "early"))
                    land = at if message == "phase Land" else None
                    check_wait = None
                    checked = False
                    landing_patch = reviewed_patch if land is not None else None
                    reviewed_patch = None
                    if landing_patch in failed_patches:
                        repetitions.append(dict(at=at, patch_id=landing_patch,
                                                failed_at=failed_patches[landing_patch]))
                elif match := PHASE_COMPLETED.fullmatch(message):
                    completed_phase, completed_patch = match.groups()
                    if completed_phase not in PHASE_ORDER:
                        raise ValueError(f"{path}: unknown completed phase")
                    if completed_phase == "Review":
                        reviewed_patch = completed_patch
                    if tip is None and completed_patch != patch:
                        patch, backwards, pending_return = completed_patch, 0, None
                    if live and at >= starts.get("repeated-phase-completion", -float("inf")):
                        key = (completed_phase, completed_patch)
                        completions[key] += 1
                        if completions[key] == 3:
                            cycle_alarms.append(dict(kind="repeated-phase-completion", at=at, patch_id=completed_patch,
                                                     phase=completed_phase))
                elif match := PHASE_ENTERED.fullmatch(message):
                    if match[1] not in PHASE_ORDER:
                        raise ValueError(f"{path}: unknown entered phase")
                    _, entered_patch, entered_tip = match.groups()
                    if entered_tip != tip or (tip is None and entered_patch != patch):
                        backwards, pending_return = 0, None
                    patch, tip = entered_patch, entered_tip
                elif (match := AGENT_END.fullmatch(message)) and int(match[1]) > SHORT_AGENT_SECONDS:
                    backwards, pending_return = 0, None
                elif match := GOLDENS_CHECK_END.fullmatch(message):
                    failed_goldens = match[1] == "1"
                elif (landing_patch is not None and at >= starts.get("repeated-landing-patch", -float("inf"))
                      and LAND_END.fullmatch(message)):
                    failed_patches.setdefault(landing_patch, at)
                elif land is not None and message.startswith("land "):
                    phases = json.loads(message.removeprefix("land "), object_pairs_hook=unique)
                    if not isinstance(phases, dict):
                        raise ValueError(f"{path}: expected landing timings")
                    checked |= "total_s" in phases
                elif message.startswith("shell start ") and ORIGIN.search(message):
                    if origin is not None:
                        raise ValueError(f"{path}: overlapping failure-origin calls")
                    origin = at
                elif message.startswith("shell end ") and ORIGIN.search(message):
                    if origin is None:
                        raise ValueError(f"{path}: failure-origin end without start")
                    exit_status = SHELL_EXIT.match(message)
                    if exit_status is None:
                        raise ValueError(f"{path}: invalid failure-origin exit status")
                    finished.append(("failure-origin", origin, at, exit_status[1]))
                    origin = None
                elif message.startswith("result ") and land is not None:
                    finished.append(("Land", land, check_wait if check_wait is not None else at,
                                     "check-completed" if checked else "early"))
                    land = landing_patch = None
                    check_wait = None
    except FileNotFoundError:
        # A flow can exit before run-flow opens its log.
        return None
    if first is None:
        if live:
            return None
        raise ValueError(f"{path}: empty run log")
    if live:
        for name, start in (("Land", land if check_wait is None else None), ("failure-origin", origin)):
            if start is not None:
                finished.append((name, start, now, None))
    return first, now if live else last, finished, repetitions, cycle_alarms, activity


def recent_run_logs(history, runs, since):
    logs = {}
    if history.is_symlink():
        raise ValueError(f"{history}: expected a history directory")
    try:
        with os.scandir(history) as entries:
            for entry in entries:
                if entry.name.startswith("."):
                    continue
                if not entry.is_dir(follow_symlinks=False):
                    raise ValueError(f"{entry.path}: expected a run directory")
                if entry.stat(follow_symlinks=False).st_mtime >= since:
                    logs[Path(entry.path) / "log"] = False
    except FileNotFoundError:
        if history.exists() or history.is_symlink():
            raise
    logs.update({Path(run["dir"]) / "log": run["alive"] for run in runs.values()})
    return logs


def unrecorded_varying(root, history, runs, since):
    # Nightly imports the shared cadence without using the dispatcher's ledger.
    from flaky_observations import identity_of, ledger, observations

    expected = {}
    for log in recent_run_logs(history, runs, since):
        if log.parent.is_symlink():
            raise ValueError(f"{log.parent}: expected a run directory")
        for path in log.parent.glob("*.origin.json"):
            if path.name.startswith("."):
                continue
            try:
                with record_file(path) as stream:
                    answer = json.load(stream, object_pairs_hook=unique)
                rows = answer["observations"]
                if not isinstance(rows, list) or not rows:
                    raise ValueError("expected landing observations")
                identities = {identity_of(row): row for row in rows}
                if len(identities) != len(rows):
                    raise ValueError("duplicate landing observation")
            except FileNotFoundError:
                # The dispatcher can move the run to history between snapshots.
                continue
            except (ValueError, KeyError, TypeError, RecursionError) as error:
                raise ValueError(f"{path}: {error}") from error
            for identity, row in identities.items():
                if row["time_ns"] >= since * 10**9:
                    expected[identity] = (path, row)
    if not expected:
        return {}
    with ledger(root, missing_ok=True) as stream:
        recorded, problem = observations(stream)
    if problem is not None:
        raise ValueError(problem)
    alarms = {}
    for identity in sorted(expected.keys() - recorded.keys(), key=str):
        path, row = expected[identity]
        kind = "varying-unrecorded"
        subject = json.dumps(identity, separators=(",", ":"))
        alarms[f"{kind}:{subject}"] = dict(kind=kind, subject=subject,
                                           evidence=dict(step=str(path), observation=row))
    return alarms


def timing_records(history, runs, now, since, cache, completed_peers, starts=None):
    starts = starts or {}
    logs = recent_run_logs(history, runs, since)
    new_cache = {}
    spans = []
    for path, live in logs.items():
        # Planner runs log to out rather than run-flow's log.
        if path.parent.name.split(".", 1)[0] == "_planner":
            continue
        if path.parent.is_symlink():
            raise ValueError(f"{path.parent}: expected a run directory")
        data = cache.get(path)
        if data is None:
            data = read_timing(path, now, live, starts)
        if data is None:
            continue
        if path.parent.parent == history:
            new_cache[path] = data
        spans.append((path, *data))
    cache.clear()
    cache.update(new_cache)
    for key, (end, _) in list(completed_peers.items()):
        if end < since:
            del completed_peers[key]
    ended = defaultdict(list)
    for path, _, end, *_, activity in spans:
        if not logs[path] and activity.kind is not None and since <= end <= now:
            ended[activity.kind].append((end, activity.agent_starts))
    for path, first, _, intervals, repetitions, cycle_alarms, activity in spans:
        slug = path.parent.name
        if path.parent.parent == history:
            slug = slug.rsplit(".", 1)[0]
        if logs[path]:
            peers = [count for end, count in ended[activity.kind] if end <= first]
            for alarm in activity.alarms(now, peers):
                floor = starts.get(alarm["kind"], -float("inf"))
                if now >= floor:
                    alarm["at"] = max(alarm["at"], floor)
                    yield dict(run=str(path.parent), attempt=f"{slug}@{first}", **alarm)
        for repeated in repetitions:
            if repeated["at"] >= since:
                yield dict(kind="repeated-landing-patch", run=str(path.parent),
                           attempt=f"{slug}@{repeated['at']}", **repeated)
        for repeated in cycle_alarms:
            if repeated["at"] >= since:
                yield dict(run=str(path.parent), attempt=f"{slug}@{repeated['at']}", **repeated)
        for name, start, end, outcome in intervals:
            if end >= since and end > start:
                attempt = f"{slug}@{start}"
                key = f"{name}:{attempt}"
                if outcome is not None and key in completed_peers:
                    _, peers = completed_peers[key]
                else:
                    peers = sum(other != path and left <= start < right for other, left, right, *_ in spans)
                    # Later snapshots may miss peers that exited without logging their exit.
                    if outcome is not None:
                        completed_peers[key] = [end, peers]
                yield dict(kind=name, run=str(path.parent), attempt=attempt, start=start, end=end,
                           done=outcome is not None, outcome=outcome,
                           seconds=round(end - start, 3), peers=peers)


def cpu_percent(value):
    return type(value) in (int, float) and 0 <= value <= 100


def start_has_cpu_sample(row):
    load = row.get("load")
    return (row["event"] == "item-started" and isinstance(load, dict)
            and load.get("room") is True and cpu_percent(load.get("cpu_busy")))


def normalized_reason(row):
    reason = row.get("reason", "")
    if not isinstance(reason, str):
        raise ValueError("item-ended reason must be a string")
    return " ".join(reason.casefold().split())


def names_hook_refusal(value):
    if not isinstance(value, str):
        return False
    reason = " ".join(value.casefold().split())
    return any(phrase in reason for phrase in (
        "refused by the hook", "hook refused", "hook refusal", "hook rejection",
        "pre-tool hook", "rejected by .claude/hooks", "pretooluse hook", "hook rule:",
    ))


def alarm_result_runs(evidence):
    if isinstance(evidence, dict):
        if evidence.get("event") == "item-ended" and isinstance(evidence.get("run_id"), str):
            yield evidence["run_id"]
        else:
            for value in evidence.values():
                yield from alarm_result_runs(value)
    elif isinstance(evidence, list):
        for value in evidence:
            yield from alarm_result_runs(value)


def evidence_times(alarm, stuck_times):
    kind, evidence = alarm["kind"], alarm["evidence"]
    if kind == "varying-unrecorded":
        yield evidence["observation"]["time_ns"] / 10**9
    elif kind == "monitor-hook-rejection":
        yield epoch(evidence["t"])
    elif kind in ("worker-hook-rejection", "main-test-failure-burst"):
        yield epoch(evidence["end"]["t"])
    elif kind == "worker-hook-rejection-burst":
        yield from (epoch(row["t"]) for row in evidence["rejections"])
    elif kind.startswith("slow-"):
        # The condition begins when the interval crosses the comparison threshold.
        yield evidence["interval"]["start"] + evidence["ratio"] * evidence["typical_seconds"]
    elif kind in REPETITION_ALARMS | LIVE_RUN_ALARMS:
        yield evidence["at"]
    elif kind == "live-run-prerequisite":
        yield from (row["at"] for row in evidence["prerequisites"].values())
    elif kind == "repeated-item":
        yield from (epoch(row["t"]) for row in evidence["landed"])
        if pair := evidence.get("close_and_requeue"):
            yield from (row["at"] for row in pair)
    elif kind == "repeated-stuck-item":
        yield from (epoch(row["t"]) for row in evidence["items"])
    elif kind == "nightly-uncommitted":
        yield from (epoch(attempt["end"]["t"]) for attempt in evidence["attempts"])
    elif kind == "nightly-status-stale":
        yield evidence["due_since"] + evidence["period"]
    elif kind in ("shared-reason", "reason-phrase"):
        for row in evidence.get("items", []):
            if "t" in row:
                yield epoch(row["t"])
            elif "at" in row:
                yield row["at"]
            elif (key := (row["item"], normalized_reason(row))) in stuck_times:
                yield stuck_times[key]
    elif kind == "starvation":
        yield from evidence.get("result_times", [])
        yield from evidence.get("stuck_times", [])
        yield from (stuck_times[row["item"], normalized_reason(row)]
                    for line in evidence.get("stuck", [])
                    if (row := stuck_line(line)) is not None
                    and (row["item"], normalized_reason(row)) in stuck_times)


def stuck_line(line):
    match = BACKLOG_LINE.fullmatch(line)
    reason = re.search(r" -- stuck: (.*)$| \(stuck: (.*)\)$", line)
    if match and reason:
        return dict(item=match[2], status="stuck", reason=reason[1] or reason[2], line=line)
    return None


def refusal_bursts(refusals):
    """Yield the first qualifying minute for each session."""
    windows = defaultdict(deque)
    reported = set()
    for timestamp, row in sorted(refusals, key=lambda entry: entry[0]):
        session = row["session"]
        if session in reported:
            continue
        window = windows[session, row["message"]]
        while window and timestamp - window[0][0] > 60:
            window.popleft()
        window.append((timestamp, row))
        if len(window) == 5:
            reported.add(session)
            yield session, [refusal for _, refusal in window]


def detect(now, events, changes, nightlies, status, timings, work, load, results, phrases, *,
           starved, starvation_stuck=None, nightly_due_since=None, detector_starts=None):
    """Evaluate one snapshot. Each key identifies a standing condition, not a notification."""
    alarms = {}
    detector_starts = detector_starts or {}

    def floor(kind):
        return detector_starts.get(kind, -float("inf"))

    def alarm(kind, key, **evidence):
        alarms[f"{kind}:{key}"] = dict(kind=kind, subject=key, evidence=evidence)

    ends = defaultdict(list)
    recent_stuck = defaultdict(dict)
    landing_times = defaultdict(list)
    last_landed = {}
    item_starts = defaultdict(list)
    latest = {}
    past_reasons = defaultdict(set)
    stuck_times = {}
    nightly_start = None
    uncommitted = []
    starts = []
    worker_rejections = defaultdict(list)
    rejection_ids = set()
    session_refusals = []
    for timestamp, row in events:
        name = row["event"]
        if name in ("monitor-hook-rejection", "worker-hook-rejection"):
            required = ("rejection_id", "tool")
            if name == "monitor-hook-rejection" and "message" not in row:
                required += ("session", "command")
            else:
                required += ("role", "message")
            if row.get("run_id") is not None:
                required += ("item",)
            optional = ("session", "command", "command_shape", "role", "message", "item", "run_id", "step_id")
            if (any(not isinstance(row.get(field), str) for field in required)
                    or any(row.get(field) is not None and not isinstance(row[field], str) for field in optional)
                    or not isinstance(row.get("form", False), bool)):
                raise ValueError(f"{name}: invalid rejection fields")
            key = row["rejection_id"]
            if key in rejection_ids:
                raise ValueError(f"duplicate hook rejection ID {key}")
            rejection_ids.add(key)
            if name == "monitor-hook-rejection":
                if timestamp >= floor(name):
                    alarm(name, key, **{field: row[field] for field in (*optional, "tool", "t") if field in row})
            elif not row.get("form"):
                if row.get("session") and floor("worker-hook-rejection-burst") <= timestamp <= now:
                    session_refusals.append((timestamp, row))
                run_id = row.get("run_id")
                if run_id and timestamp >= floor(name):
                    worker_rejections[row["item"], run_id].append(row)
        elif name == "item-ended":
            item = row["item"]
            latest[item] = row
            run_id = row.get("run_id")
            if row.get("status") == "stuck":
                stuck_times[item, normalized_reason(row)] = timestamp
            if row.get("status") == "stuck" and now - NIGHTLY_PERIOD < timestamp <= now:
                recent_stuck[item].setdefault(run_id or timestamp, row)
            if (run_id and timestamp >= floor("worker-hook-rejection")
                    and row.get("status") in ("stuck", "blocked")):
                refusals = worker_rejections.get((item, run_id), [])
                step_id = row.get("step_id")
                matching = [refusal for refusal in refusals if step_id and refusal.get("step_id") == step_id]
                named = any(names_hook_refusal(row.get(field)) for field in ("reason", "unmet"))
                if named or matching:
                    alarm("worker-hook-rejection", run_id, end=row, rejections=matching)
            if "main_test_failures" in row:
                counts = row["main_test_failures"]
                if (not isinstance(counts, dict)
                        or any(not HARNESS_TEST_COMMAND.fullmatch(command)
                               or type(count) is not int or count < 1
                               for command, count in counts.items())):
                    raise ValueError("item-ended: invalid main test failure counts")
                bursts = {command: count for command, count in counts.items() if count > 5}
                kind = "main-test-failure-burst"
                if (bursts and row.get("status") == "blocked" and row.get("reason") == "check also failed on main"
                        and timestamp >= floor(kind)):
                    alarm(kind, run_id or f"{item}@{row['t']}", end=row, commands=bursts)
            if row.get("status") == "landed":
                last_landed[item] = max(last_landed.get(item, timestamp), timestamp)
                if timestamp >= floor("repeated-item"):
                    ends[item].append(row)
                    landing_times[item].append(timestamp)
            elif row.get("status") in ("stuck", "blocked"):
                reason = normalized_reason(row)
                if reason and timestamp >= floor("shared-reason"):
                    past_reasons[reason].add(item)
        elif name == "item-started":
            item_starts[row["item"]].append(row)
            if "load" in row:
                if not isinstance(row["load"], dict):
                    raise ValueError("item-started load must be an object")
                starts.append(row)
        elif name == "nightly-started":
            nightly_start = (timestamp, row)
        elif name == "nightly-ended":
            item = row.get("item")
            if nightly_start and item in (None, "nightly-" + nightly_start[1]["date"]):
                started, start_row = nightly_start
            elif isinstance(item, str) and type(row.get("started")) is int:
                started = row["started"]
                start_row = dict(date=item.removeprefix("nightly-"), at=started, item=item)
            else:
                continue
            date = start_row["date"]
            commits = [record for record in nightlies if record["date"] == date
                       and started <= record["at"] <= timestamp]
            if commits:
                uncommitted.clear()
            elif timestamp >= floor("nightly-uncommitted"):
                result = row.get("result")
                if result is not None and not isinstance(result, dict):
                    raise ValueError("nightly-ended result must be an object or null")
                uncommitted.append(dict(start=start_row, end=row, backlog_changes=[
                    change for change in changes if started <= change["at"] <= timestamp]))
            nightly_start = None
    for item, runs in recent_stuck.items():
        # Older ends count toward the threshold. Only an observed end can trigger it.
        if len(runs) >= 3 and any(epoch(row["t"]) >= floor("repeated-stuck-item") for row in runs.values()):
            alarm("repeated-stuck-item", item, items=list(runs.values()))
    if uncommitted:
        alarm("nightly-uncommitted", "nightly", attempts=uncommitted, last_status=status)
    if status and nightly_due_since is not None and now - nightly_due_since > NIGHTLY_PERIOD:
        alarm("nightly-status-stale", "STATUS.json", record=status, due_since=nightly_due_since,
              due_for=now - nightly_due_since, period=NIGHTLY_PERIOD)

    closes = defaultdict(list)
    requeues = {}
    planner_queues = defaultdict(list)
    for change in changes:
        if change["at"] < floor("repeated-item"):
            continue
        for item in change["queued"]:
            if change["planner"]:
                planner_queues[item].append(change["at"])
            elif closes[item]:
                requeues[item] = [closes[item][-1], change]
        for item in change["closed"]:
            closes[item].append(change)
    for item in sorted(ends.keys() | requeues.keys()):
        times = landing_times[item]
        repeated_landing = any(
            not any(first <= queued <= second for queued in planner_queues[item])
            for first, second in zip(times, times[1:])
        )
        if repeated_landing or item in requeues:
            alarm("repeated-item", item, landed=ends[item], started=item_starts[item], backlog_closes=closes[item],
                  close_and_requeue=requeues.get(item))

    reasons = {item: row for item, row in latest.items()
               if row.get("status") == "blocked" and item in work["listed"]}
    for change in changes:
        for item, reason in change.get("stuck", {}).items():
            key = item, reason
            stuck_times[key] = max(stuck_times.get(key, change["at"]), change["at"])
    for line in work["stuck"]:
        if (row := stuck_line(line)) is not None:
            if (key := (row["item"], normalized_reason(row))) in stuck_times and detector_starts:
                row["at"] = stuck_times[key]
            reasons[row["item"]] = row
    groups = defaultdict(list)
    phrase_matches = defaultdict(list)
    for row in reasons.values():
        reason = normalized_reason(row)
        at = (epoch(row["t"]) if "t" in row else
              row.get("at", stuck_times.get((row["item"], reason), -float("inf"))))
        if at < last_landed.get(row["item"], -float("inf")):
            continue
        if reason and at >= floor("shared-reason"):
            groups[reason].append(row)
        if at >= floor("reason-phrase"):
            for phrase in phrases:
                if phrase.casefold() in reason:
                    phrase_matches[phrase].append(row)
    for reason, rows in groups.items():
        past_reasons[reason].update(row["item"] for row in rows)
    sizes = {reason: len(items) for reason, items in past_reasons.items()}
    for reason, rows in groups.items():
        peers = {key: size for key, size in sizes.items() if key != reason}
        normal = median(peers.values()) if peers else 1
        if len(rows) > normal * SHARED_RATIO:
            alarm("shared-reason", reason, items=rows, typical_group=normal, other_group_sizes=peers,
                  ratio=SHARED_RATIO)
    for phrase, rows in phrase_matches.items():
        alarm("reason-phrase", phrase, items=rows)

    stuck = work["stuck"] if starvation_stuck is None else starvation_stuck
    if detector_starts:
        results = [row for row in results if row.get("arrived", -float("inf")) >= floor("starvation")]
    cpu = load.get("cpu_busy")
    if starved and load.get("room") is True and cpu_percent(cpu) and (stuck or results):
        comparable = [row for row in starts if start_has_cpu_sample(row)]
        items = load.get("items")
        measured = [row for row in comparable if type(row["load"].get("items")) is int
                    and row["load"]["items"] >= 0]
        if measured and type(items) is int and items >= 0:
            distance = min(abs(row["load"]["items"] - items) for row in measured)
            comparable = [row for row in measured if abs(row["load"]["items"] - items) == distance]
        if comparable:
            baseline = median(row["load"]["cpu_busy"] for row in comparable)
            if cpu <= baseline:
                alarm("starvation", "queue", load=load, typical_start_cpu=baseline,
                      starts=comparable, runnable=work["runnable"], backlog=work["backlog_hash"],
                      stuck=stuck, results=[row["n"] for row in results],
                      result_times=[row["arrived"] for row in results if "arrived" in row],
                      stuck_times=[stuck_times[row["item"], normalized_reason(row)] for line in stuck
                                   if (row := stuck_line(line)) is not None
                                   and (row["item"], normalized_reason(row)) in stuck_times])

    for session, refusals in refusal_bursts(session_refusals):
        alarm("worker-hook-rejection-burst", session, rejections=refusals)

    intervals = []
    for row in timings:
        if row["kind"] in REPETITION_ALARMS | LIVE_RUN_ALARMS:
            alarm(row["kind"], row["attempt"], **{key: value for key, value in row.items()
                                                   if key not in ("kind", "attempt")})
        else:
            intervals.append(row)
    completed = [row for row in intervals if row["done"]]
    for row in intervals:
        outcome = row["outcome"] if row["done"] else FULL_OUTCOME[row["kind"]]
        peers = [sample for sample in completed if sample["kind"] == row["kind"]
                 and sample["outcome"] == outcome
                 and sample["run"] != row["run"] and sample["end"] <= row["start"]]
        if peers:
            distance = min(abs(sample["peers"] - row["peers"]) for sample in peers)
            baseline = [sample for sample in peers if abs(sample["peers"] - row["peers"]) == distance]
            if len(baseline) < MIN_TIMING_SAMPLES:
                continue
            slowest = max(sample["seconds"] for sample in baseline)
            if slowest > 0 and row["seconds"] >= SLOW_RATIO * slowest:
                alarm("slow-" + row["kind"], row["attempt"], interval=row, comparable=baseline,
                      typical_seconds=slowest, ratio=SLOW_RATIO)
    return alarms
