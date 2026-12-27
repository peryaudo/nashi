# SPDX-License-Identifier: Apache-2.0
"""When each part of a run starts and ends, what it builds and runs, and the processor seconds
that takes (README.md, "Times"). A record holds a module or area name, counts and seconds: no
name of a probe, and of the holdout nothing."""
import math
import os
import threading

TICKS = os.sysconf("SC_CLK_TCK")


class Part:
    """The record of one part. One thread writes it: the one that runs the part."""

    def __init__(self, kind, number, scope, public, began):
        self.kind, self.number, self.scope, self.public = kind, number, scope, public
        self.began, self.ended = began, began
        self.builds, self.build_cpu, self.build_seconds = 0, 0.0, 0.0
        self.launches, self.host_cpu, self.host_seconds = 0, 0.0, 0.0
        # Of each build: why it was made, the probes left out of it, and whether it succeeded.
        self.made = []
        # The hosts of a part that is divided note their launches from several threads.
        self.lock = threading.Lock()

    def build(self, seconds, cpu, why=None, left=0, succeeded=True):
        self.made.append((why, left, succeeded, seconds))
        self.builds += 1
        self.build_seconds += seconds
        self.build_cpu += cpu

    def launch(self, seconds, cpu):
        with self.lock:
            self.launches += 1
            self.host_seconds += seconds
            self.host_cpu += cpu


def build_cpu(answer):
    """`cpu_seconds` of an answer of tools/build, 0 when it gives none (a stand-in in a test).
    Raises ValueError for a value that is no number of seconds."""
    value = answer.get("cpu_seconds", 0.0)
    if type(value) not in (int, float) or not math.isfinite(value) or value < 0:
        raise ValueError("the answer of tools/build gives a cpu_seconds that is no number of seconds")
    return float(value)


def process_cpu(pid):
    """The processor seconds a running process and the children it has waited for have used, or
    0 when the system no longer says."""
    try:
        with open("/proc/%d/stat" % pid, "rb") as f:
            # After the program's name, which may hold anything, field 3 is the first.
            fields = f.read().rsplit(b")", 1)[1].split()
        return sum(int(field) for field in fields[11:15]) / TICKS
    except (OSError, IndexError, ValueError):
        return 0.0


def line(part, origin):
    """The line of standard error of a part that ended. `origin` is the moment the times count
    from."""
    return ("conform: time: %s part %d (%s, %d public probes) from %.0f to %.0f s: %d build%s %.0f s with %.1f processors, "
            "%d launch%s %.0f s with %.1f, other %.0f s"
            % (part.kind, part.number + 1, part.scope or "all", part.public, part.began - origin, part.ended - origin,
               part.builds, "" if part.builds == 1 else "s", part.build_seconds, busy(part.build_cpu, part.build_seconds),
               part.launches, "" if part.launches == 1 else "es", part.host_seconds, busy(part.host_cpu, part.host_seconds),
               max(0.0, part.ended - part.began - part.build_seconds - part.host_seconds)))


def build_lines(part):
    """A line of standard error for each build of a part: a row of the table of a check."""
    return ["conform: part-build: %s part %d (%s): build %d, %s, without %d probes, %s after %.0f s"
            % (part.kind, part.number + 1, part.scope or "all", number + 1, why or "unstated", left, "built" if succeeded else "failed", seconds)
            for number, (why, left, succeeded, seconds) in enumerate(part.made)]


def summary(parts, origin, ended, cpus):
    """The line that ends the times of a run: how many processors its parts' builds and hosts
    kept busy from `origin` to `ended`."""
    elapsed = ended - origin
    used = busy(sum(part.build_cpu + part.host_cpu for part in parts), elapsed)
    return ("conform: time: %d part%s ended at %.0f s; they kept %.1f of %d processors busy (%.0f%%)"
            % (len(parts), "" if len(parts) == 1 else "s", elapsed, used, cpus, 100 * used / cpus))


def busy(cpu, seconds):
    return cpu / seconds if seconds > 0 else 0.0
