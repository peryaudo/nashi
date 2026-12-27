# SPDX-License-Identifier: Apache-2.0
"""The processor time of the run of the kept work build (harness/first-build.md, "The run's
processor time"): harness/work_build.py records it and tools/load takes it off the busy CPUs.
The time is that of the run's root process and all it started, those that have ended among them:
the root is a subreaper, so each of them is a live descendant or counted by the process that
waited for it."""
import json
import math
import os
import stat
import sys
import time

PROC = "/proc"
RECORD = os.path.join("harness", "state", "work-build-cpu.json")
# How long the record holds an interval: longer than tools/load looks back.
KEPT_S = 20 * 60


def fields(pid):
    """(parent, processor ticks with those of the children waited for, start) of a process."""
    with open("%s/%d/stat" % (PROC, pid), errors="replace") as f:
        words = f.read().rpartition(")")[2].split()
    return int(words[1]), sum(map(int, words[11:15])), int(words[19])


def tree_seconds(root):
    """The processor seconds of `root` and its descendants, or None when they cannot be read."""
    for _ in range(5):
        try:
            children = {}
            for name in os.listdir(PROC):
                if name.isdigit():
                    try:
                        children.setdefault(fields(int(name))[0], []).append(int(name))
                    except (FileNotFoundError, ProcessLookupError):
                        pass
            # Parents are read before their children, so none is counted twice. One that ended
            # or moved meanwhile may be counted nowhere, and then all is read again.
            ticks, found = 0, [(root, None)]
            for pid, parent in found:
                now_parent, own, _start = fields(pid)
                if parent is not None and now_parent != parent:
                    break
                ticks += own
                found += [(child, pid) for child in children.get(pid, [])]
            else:
                return ticks / os.sysconf("SC_CLK_TCK")
        except (FileNotFoundError, ProcessLookupError):
            continue
        except (OSError, ValueError, IndexError):
            return None
    return None


def number(value):
    return type(value) in (int, float) and math.isfinite(value) and value >= 0


def unique(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("a key twice")
    return dict(pairs)


def read(path):
    """The record, or None when there is none or it cannot be read; the latter is said."""
    try:
        with open(path, opener=lambda name, flags: os.open(name, flags | os.O_NOFOLLOW | os.O_NONBLOCK)) as f:
            if not stat.S_ISREG(os.fstat(f.fileno()).st_mode):
                raise ValueError("not a regular file")
            record = json.load(f, object_pairs_hook=unique)
        if (not isinstance(record, dict) or set(record) != {"version", "pid", "start", "intervals"}
                or record["version"] != 1 or type(record["pid"]) is not int or record["pid"] <= 0
                or type(record["start"]) is not int or not isinstance(record["intervals"], list)
                or any(not isinstance(row, list) or len(row) != 3 or not all(map(number, row)) or row[1] < row[0]
                       for row in record["intervals"])):
            raise ValueError("not a record of version 1")
    except FileNotFoundError:
        return None
    except (OSError, ValueError, RecursionError) as error:
        print("%s: the work build's processor time cannot be read and counts as busy: %s" % (path, error),
              file=sys.stderr)
        return None
    return record


def seconds_between(record, start, end):
    """The processor seconds the record holds from `start` to `end`, each interval's spread evenly."""
    return sum(seconds * max(0.0, min(to, end) - max(since, start)) / (to - since)
               for since, to, seconds in record["intervals"] if to > since)


def live_seconds(record):
    """The processor seconds of the recorded run as it is now, or None when it cannot be read."""
    def same():
        try:
            return fields(record["pid"])[2] == record["start"]
        except (OSError, ValueError, IndexError):
            return False

    if not same():
        return None
    seconds = tree_seconds(record["pid"])
    return seconds if same() else None


class Recorder:
    """The record of the run whose root is this process, written on every sample()."""

    def __init__(self, path):
        self.path, self.pid, self.high = path, os.getpid(), 0.0
        self.start, self.last = fields(self.pid)[2], time.time()
        # A run that ended within the time looked back on was not busy either.
        earlier = read(path)
        self.intervals = earlier["intervals"] if earlier else []
        self.write()

    def sample(self):
        seconds = tree_seconds(self.pid)
        if seconds is None:
            return
        now = time.time()
        self.intervals.append([self.last, max(now, self.last), max(0.0, seconds - self.high)])
        self.high, self.last = max(self.high, seconds), now
        self.write()

    def write(self):
        self.intervals = [row for row in self.intervals if row[1] > time.time() - KEPT_S]
        with open(self.path + ".tmp", "w") as f:
            json.dump({"version": 1, "pid": self.pid, "start": self.start, "intervals": self.intervals}, f)
        os.replace(self.path + ".tmp", self.path)
