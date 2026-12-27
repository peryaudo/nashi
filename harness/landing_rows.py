# SPDX-License-Identifier: Apache-2.0
"""Durable landing telemetry and reports. See landing-rows.md, version 1."""
import argparse
from collections import Counter, defaultdict
from contextlib import contextmanager
from datetime import date, datetime, timezone
import fcntl
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
import uuid

sys.dont_write_bytecode = True
from check_details import AREA, DIGEST, HOLDOUT_RATCHET, REDACTED_PROBE
from landing_line import ITEM_ID, LineError, regular_file

DAY = 24 * 60 * 60
RETENTION = 60 * DAY
GROUPS = ("item", "main", "varying", "listed", "repaired")
LOCK_WAIT_S = 1
KEY = re.compile(r"(?:[a-f0-9]{32}|history-[a-f0-9]{32})")


def state_dir(root):
    return Path(os.environ.get("NASHI_STATE_DIR") or Path(root, "harness/state"))


def timestamp(value):
    if type(value) not in (int, float) or not math.isfinite(value) or not 0 <= value < 253402300800:
        raise ValueError("invalid timestamp")
    return value


def fields(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON field")
    return result


def decode(line):
    return json.loads(line, object_pairs_hook=fields)


def read(path):
    with regular_file(path, "r") as stream:
        return stream.read()


def directory(path):
    if path.is_symlink() or not path.is_dir():
        raise ValueError(f"{path}: expected a directory")


def atomic(path, contents):
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, prefix=".tmp-", delete=False) as stream:
        temporary = Path(stream.name)
        try:
            stream.write(contents)
            stream.flush()
            os.fsync(stream.fileno())
            os.replace(temporary, path)
        finally:
            temporary.unlink(missing_ok=True)


def encoded(row):
    return json.dumps(row, allow_nan=False) + "\n"


def recorded_end(row):
    return timestamp(row["end"] if row["end"] is not None else row["observed_end"])


def load_rows(path):
    rows = {}
    for line in read(path).splitlines():
        row = decode(line)
        if (not isinstance(row, dict) or row.get("version") != 1 or not valid_key(row.get("id"))
                or row["id"] in rows):
            raise ValueError(f"{path}: invalid or duplicate row")
        recorded_end(row)
        if row["start"] is not None:
            timestamp(row["start"])
        rows[row["id"]] = row
    return rows


def valid_key(value):
    return isinstance(value, str) and KEY.fullmatch(value) is not None


def save_rows(path, rows):
    atomic(path, "".join(encoded(row) for row in sorted(rows.values(), key=lambda row: (recorded_end(row), row["id"]))))


def staging(state, name):
    state.mkdir(parents=True, exist_ok=True)
    directory(state)
    path = state / name
    path.mkdir(exist_ok=True)
    directory(path)
    return path


@contextmanager
def store(state):
    pending = staging(state, "landings-pending")
    with regular_file(state / "landings.lock", "a") as lock:
        deadline = time.monotonic() + LOCK_WAIT_S
        while True:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                if time.monotonic() >= deadline:
                    raise
                time.sleep(0.05)
        path = state / "landings.jsonl"
        try:
            rows = load_rows(path)
        except FileNotFoundError:
            rows = {}
        yield path, rows, pending


def process(pid):
    """Boot and start ticks identify the process even when a PID is reused."""
    try:
        words = Path(f"/proc/{pid}/stat").read_text().rpartition(")")[2].split()
    except FileNotFoundError:
        return None, "gone"
    boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    return [boot, words[19]], words[0]


def cpu(root):
    try:
        result = subprocess.run([sys.executable, "-B", str(Path(root, "tools/load")), "--landing-cpu-15-min"],
                                capture_output=True, check=True, timeout=10)
        value = decode(result.stdout)
        if value is not None and (type(value) not in (int, float) or not 0 <= value <= 100):
            raise ValueError("invalid CPU use")
        return value
    except (OSError, ValueError, subprocess.SubprocessError):
        return None


def numbers(answer):
    if not isinstance(answer, dict):
        return {}
    return {key: value for key, value in answer.items() if key.endswith("_s")
            and type(value) in (float, int) and math.isfinite(value) and value >= 0}


def base(key, item, run, start):
    return dict(version=1, id=key, item=item, run=run, start=start, end=None,
                status=None, cause=None, phases={}, waits={}, checks=[], early=None,
                start_sample=None, end_sample=None, failures=[], recovered=False, backfilled=False)


def apply_answer(row, answer):
    row["status"] = answer["status"]
    # These are protocol labels. Free-form diagnostics and paths stay in their existing reports.
    cause = answer.get("cause")
    row["cause"] = cause if isinstance(cause, str) and re.fullmatch(r"[a-z][a-z0-9-]*", cause) else row["status"]
    row["phases"].update(numbers(answer.get("phases", {})))
    row["phases"].update({k: v for k, v in numbers(answer).items() if "wait" not in k})
    row["waits"].update({k: v for k, v in numbers(answer).items() if "wait" in k})
    if answer.get("early") or "ended_early_s" in row["phases"]:
        row["early"] = True
    if "warning" in answer or "push" in answer:
        row["warnings"] = [kind for field, kind in (("warning", "cleanup"), ("push", "push")) if field in answer]
    if type(answer.get("command", {}).get("exit")) is int:
        row["command_exit"] = answer["command"]["exit"]


def read_pending(path):
    row = decode(read(path))
    if (not isinstance(row, dict) or row.get("version") != 1 or row.get("id") != path.stem
            or type(row.get("pid")) is not int or row["pid"] <= 0
            or not isinstance(row.get("process"), list) or "start" not in row
            or "end" not in row or not isinstance(row.get("checks"), list)
            or any(not isinstance(check, dict) or "end" not in check for check in row["checks"])):
        raise ValueError("invalid pending landing")
    timestamp(row["start"])
    if row["end"] is not None:
        timestamp(row["end"])
        if not isinstance(row.get("status"), str):
            raise ValueError("missing completed landing status")
    return row


def staged_entry(path, reader):
    try:
        if path.suffix != ".json" or not valid_key(path.stem):
            raise ValueError("invalid staging filename")
        return reader(path)
    except FileNotFoundError:
        return None
    except (OSError, ValueError, LineError, OverflowError, RecursionError) as error:
        print(f"landing rows: skipped invalid staging entry ({type(error).__name__})", file=sys.stderr)
        return None


def staged_entries(folder, reader):
    for path in folder.iterdir():
        # Older versions used tempfile's default prefix.
        if path.name.startswith(".") or re.fullmatch(r"tmp[a-z0-9_]{8}", path.name):
            continue
        if (value := staged_entry(path, reader)) is not None:
            yield path, value


def pending_rows(pending):
    return staged_entries(pending, read_pending)


def active(pending, excluding):
    count = 0
    for _, row in pending_rows(pending):
        if row["id"] != excluding and row["end"] is None and row["checks"] and row["checks"][-1]["end"] is None:
            identity, status = process(row["pid"])
            count += identity == row["process"] and status not in ("T", "t", "Z", "X")
    return count


def read_verdict(path):
    update = decode(read(path))
    if (not isinstance(update, dict) or not isinstance(update.get("failures"), list)
            or "written" not in update):
        raise ValueError("invalid staged verdict")
    timestamp(update["written"])
    return update


def maintain(state, completing=None):
    with store(state) as (path, rows, pending):
        now = time.time()
        removed = []
        for entry, row in pending_rows(pending):
            key = row["id"]
            if key not in rows:
                if row["end"] is None:
                    identity, status = process(row["pid"])
                    same_process = identity == row["process"]
                    if same_process and status not in ("T", "t", "Z", "X"):
                        continue
                    # A process may have written its final checkpoint and exited since the scan.
                    if (row := staged_entry(entry, read_pending)) is None:
                        continue
                    if row["end"] is None:
                        cause = "stopped" if same_process and status in ("T", "t") else "process-gone"
                        row.update(observed_end=now, status="interrupted", cause=cause)
                row.pop("pid")
                row.pop("process")
                row["recovered"] = key != completing
                rows[key] = row
            removed.append(entry)
        verdicts = staging(state, "landings-verdicts")
        for entry, update in staged_entries(verdicts, read_verdict):
            row = rows.get(entry.stem)
            if row is not None:
                if row["status"] == "check-failed":
                    row["failures"] = update["failures"]
                removed.append(entry)
            elif update["written"] < now - RETENTION:
                removed.append(entry)
        kept = {key: row for key, row in rows.items() if recorded_end(row) >= now - RETENTION}
        if removed or kept.keys() != rows.keys():
            save_rows(path, kept)
            for entry in removed:
                entry.unlink(missing_ok=True)


def best_effort(action, *args):
    try:
        return action(*args)
    except (OSError, ValueError, KeyError, TypeError, LineError, IndexError, OverflowError,
            AttributeError, subprocess.SubprocessError) as error:
        print(f"landing rows: {action.__name__} could not complete ({type(error).__name__})", file=sys.stderr)
        return None


class Landing:
    def __init__(self, root, item):
        self.root = root
        self.state = state_dir(root)
        self.clock = time.monotonic()
        run = os.environ.get("NASHI_DISPATCH_RUN_ID") or os.environ.get("NASHI_RUN_DIR")
        self.row = base(uuid.uuid4().hex, item, run, time.time())
        self.row.update(pid=os.getpid(), process=process(os.getpid())[0], early=False)

    def sample(self, pending):
        return dict(cpu_busy_15_min=cpu(self.root), other_checks=active(pending, self.row["id"]))

    def checkpoint(self, pending):
        atomic(pending / (self.row["id"] + ".json"), encoded(self.row))

    def flush(self, edge=None, check=None):
        pending = staging(self.state, "landings-pending")
        if check is not None and edge == "end":
            # End the active interval before sampling CPU or reading peer records.
            check["end"] = time.time()
            self.checkpoint(pending)
        if edge:
            (check if check is not None else self.row)[edge + "_sample"] = self.sample(pending)
        if check is not None and edge == "start":
            check["start"] = time.time()
        self.checkpoint(pending)

    @contextmanager
    def checking(self, target):
        check = dict(target=target, start=None, end=None, start_sample=None, end_sample=None, early=None)
        self.row["checks"].append(check)
        best_effort(self.flush, "start", check)
        began = time.monotonic()
        try:
            yield check
        finally:
            check["seconds"] = round(time.monotonic() - began, 3)
            best_effort(self.flush, "end", check)

    def finish(self, answer, wt):
        end = time.time()
        apply_answer(self.row, answer)
        self.row["phases"]["landing_s"] = round(time.monotonic() - self.clock, 3)
        if answer["status"] == "check-failed" and answer.get("output"):
            self.row["failures"] = best_effort(report_failures, self.root, wt, answer["output"]) or []
        pending = staging(self.state, "landings-pending")
        self.row.update(end=end, end_sample=self.sample(pending))
        self.checkpoint(pending)
        key = self.row["id"]
        best_effort(maintain, self.state, key)
        return key


def begin(root, item):
    landing = Landing(root, item)
    landing.flush()
    best_effort(maintain, landing.state)
    best_effort(landing.flush, "start")
    return landing


def area_map(root):
    from holdout_names import HoldoutNames

    try:
        return HoldoutNames(root)
    except SystemExit as error:
        raise ValueError("could not load failure redaction rules") from error


def failures(units, held, redactions=None, origin=None):
    """Collapse private fields to areas, discarding opaque fields with no surviving area."""
    verdicts = {tuple(unit): group for group in GROUPS for unit in (origin or {}).get(group, [])}
    redactions = redactions or {}
    areas = redactions.get(None, set())
    hidden = defaultdict(set)
    for digest, locations in redactions.items():
        hidden[digest].update(locations)
    for name, locations in held.names.items():
        hidden[held.safe(name)].update(locations)
        for area in locations:
            hidden[held.safe(f"{area}/{name}")].add(area)
    found = set()
    for unit in units:
        command, *details = unit
        verdict = verdicts.get(tuple(unit))
        private = set()
        opaque = False
        for field in unit:
            named = held.named(field)
            opaque |= bool(named) or re.search(DIGEST, field) is not None
            private.update(hidden.get(field, ()))
            private.update(area for locations in named.values() for area in locations)
        if opaque:
            for area in private:
                found.add((None, area, verdict, True))
        elif details and details[0] in areas:
            found.add((None, details[0], verdict, True))
        else:
            found.add((command, details[0] if details else None, verdict, False))
    for area in areas:
        if not any(entry[3] and entry[1] == area for entry in found):
            found.add((None, area, None, True))
    return [dict(command=command, unit=unit, verdict=verdict, holdout=holdout)
            for command, unit, verdict, holdout in sorted(found, key=lambda entry: tuple(str(v) for v in entry))]


def report_areas(path):
    areas = defaultdict(set)
    for line in read(Path(path)).splitlines():
        if match := HOLDOUT_RATCHET.fullmatch(line):
            areas[None].add(match[1])
        if (match := REDACTED_PROBE.fullmatch(line)) and re.fullmatch(AREA, match[1]):
            areas[None].add(match[1])
            areas[match[2]].add(match[1])
    return areas


def report_failures(root, wt, path):
    result = subprocess.run([sys.executable, "-B", str(Path(root, "harness/check-signature")), path],
                            cwd=wt, capture_output=True, check=False, timeout=30)
    if result.returncode:
        print(f"landing rows: check-signature exited {result.returncode}", file=sys.stderr)
        return failures([], area_map(wt), report_areas(path))
    return failures(decode(result.stdout)["units"], area_map(wt), report_areas(path))


def record_origin(state, key, wt, report, signature, answer):
    if not valid_key(key):
        return
    units = failures(signature, area_map(wt), report_areas(report), answer)
    staged = staging(state, "landings-verdicts")
    atomic(staged / (key + ".json"), encoded(dict(failures=units, written=time.time())))
    best_effort(maintain, state)


def optional(path):
    try:
        return read(path)
    except FileNotFoundError:
        return None


def historical_spans(log, item):
    spans = []
    start = None
    command = rf"\[\.\] harness/land {re.escape(item)}(?: |$)"
    shell = re.compile(r"shell (start|end [0-9.]+s exit -?\d+) " + command)
    for line in log.splitlines():
        stamp, _, message = line.partition(" ")
        if match := shell.match(message):
            when = datetime.fromisoformat(stamp).timestamp()
            if match[1] == "start":
                if start is not None:
                    spans.append((start, None))
                start = when
            elif start is not None:
                spans.append((start, when))
                start = None
    if start is not None:
        spans.append((start, None))
    return spans


def historical_run(run, held, live=False):
    meta_text = optional(run / "meta.json")
    log = optional(run / "log")
    if meta_text is None or log is None:
        return
    meta = decode(meta_text)
    item = meta.get("id")
    if not isinstance(item, str) or not ITEM_ID.fullmatch(item):
        return
    spans = historical_spans(log, item)
    if not spans:
        return
    slug = item.replace("/", "_")
    steps = []
    for path in run.iterdir():
        if match := re.fullmatch(re.escape(slug) + r"-(\d+)\.out", path.name):
            steps.append((int(match[1]), path))
    results = []
    for number, path in sorted(steps):
        for line in reversed(read(path).splitlines()):
            if not line.startswith("{"):
                continue
            try:
                answer = decode(line)
            except ValueError:
                continue
            if isinstance(answer, dict) and answer.get("item") == item and isinstance(answer.get("phases"), dict):
                results.append((number, path, answer))
            break
    candidates = iter(results)
    result = next(candidates, None)
    run_id = meta.get("run_id") or f"{slug}:{meta.get('started', run.name)}"
    for start, end in spans:
        if live and end is None:
            continue
        matched = None
        if end is not None:
            while result and result[1].stat().st_mtime < start - 0.001:
                result = next(candidates, None)
            if result and result[1].stat().st_mtime <= end + 0.001:
                matched = result
                result = next(candidates, None)
        key = "history-" + uuid.uuid5(uuid.NAMESPACE_URL, f"nashi:{run_id}:{item}:{start}").hex
        row = base(key, item, run_id, start)
        row.update(end=end, backfilled=True)
        if end is None:
            row["observed_end"] = run.stat().st_mtime
        if matched:
            number, path, answer = matched
            if valid_key(answer.get("landing_row")):
                continue
            apply_answer(row, answer)
            if "total_s" in row["phases"] or "ended_early_s" in row["phases"]:
                row["checks"].append(dict(target="check", start=None, end=None, early=row["early"],
                                          start_sample=None, end_sample=None))
            if answer["status"] == "check-failed":
                units_text = optional(path.with_suffix(".judge.units.json"))
                judge = path.with_suffix(".judge.out")
                areas = report_areas(judge) if optional(judge) is not None else {}
                signature = decode(units_text)["units"] if units_text is not None else []
                verdict = optional(run / f"{slug}-{number + 2}.out")
                row["failures"] = failures(signature, held, areas, historical_origin(verdict, signature))
        elif end is None:
            row.update(status="interrupted", cause="process-gone", recovered=True)
        yield row


def historical_origin(raw, signature):
    # The legacy flow ran the signature step and then the origin step.
    if raw:
        try:
            verdict = decode(raw)
            partition = [tuple(unit) for group in GROUPS for unit in verdict.get(group, [])]
            if sorted(partition) == sorted(map(tuple, signature)):
                return verdict
        except (ValueError, TypeError, AttributeError):
            pass


def backfill(root, state):
    """Import retained dispatcher runs once, even across a restart during publication."""
    marker = state / "landings-backfilled-v1"
    if optional(marker) is not None:
        return
    cutoff = time.time() - RETENTION
    imported = {}
    held = None
    for name in ("history", "runs"):
        source = state / name
        if not os.path.lexists(source):
            continue
        directory(source)
        for run in source.iterdir():
            if run.name.startswith("."):
                continue
            directory(run)
            if held is None:
                held = area_map(root)
            for row in historical_run(run, held, live=name == "runs" and optional(run / "exit") is None):
                if recorded_end(row) >= cutoff:
                    imported[row["id"]] = row
    with store(state) as (path, rows, _):
        if optional(marker) is not None:
            return
        save_rows(path, imported | rows)
        atomic(marker, "1\n")


def report(rows, since, until):
    hours = defaultdict(Counter)
    end_hours = defaultdict(Counter)
    failed = defaultdict(set)
    for row in rows:
        for check in row["checks"]:
            if check["end"] is not None and since <= check["end"] < until:
                hour = datetime.fromtimestamp(check["end"], timezone.utc).strftime("%Y-%m-%dT%H:00Z")
                sample = check["start_sample"]
                peers = sample["other_checks"] if sample else None
                hours[hour][str(peers) if peers is not None else "unknown"] += 1
                sample = check["end_sample"]
                peers = sample["other_checks"] if sample else None
                end_hours[hour][str(peers) if peers is not None else "unknown"] += 1
        if row["end"] is not None and since <= row["end"] < until:
            for unit in row["failures"]:
                failed[(unit["command"], unit["unit"], unit["holdout"], unit["verdict"])].add(row["id"])
    units = []
    for command, unit, holdout, verdict in sorted(failed, key=str):
        count = len(failed[command, unit, holdout, verdict])
        units.append(dict(command=command, unit=unit, holdout=holdout, verdict=verdict, landings=count))
    return dict(checks_by_utc_hour={hour: dict(counts) for hour, counts in sorted(hours.items())},
                checks_by_utc_hour_at_end={hour: dict(counts) for hour, counts in sorted(end_hours.items())},
                failed_landings_by_unit=units)


def main():
    parser = argparse.ArgumentParser(description="Report landing checks and failures across UTC days.")
    parser.add_argument("from_day", type=date.fromisoformat)
    parser.add_argument("until_day", type=date.fromisoformat, help="exclusive UTC end day")
    args = parser.parse_args()
    if args.from_day >= args.until_day:
        parser.error("the end day must follow the start day")
    root = Path(__file__).absolute().parent.parent
    state = state_dir(root)
    try:
        maintain(state)
        backfill(root, state)
        rows = load_rows(state / "landings.jsonl")
        since, until = ((day - date(1970, 1, 1)).days * DAY for day in (args.from_day, args.until_day))
        print(json.dumps(report(rows.values(), since, until), indent=2, sort_keys=True))
    except (OSError, ValueError, KeyError, TypeError, LineError) as error:
        parser.exit(2, f"landing rows: {error}\n")


if __name__ == "__main__":
    main()
