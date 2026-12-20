#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Supervise a detached long-run command and publish its result atomically."""

from contextlib import nullcontext
import ctypes
import os
from pathlib import Path
import signal
import subprocess
import sys
import time


def publish(directory, name, value):
    temporary = directory / (name + ".tmp")
    temporary.write_text(f"{value}\n")
    temporary.replace(directory / name)


def enable_subreaper():
    pr_set_child_subreaper = 36
    if ctypes.CDLL(None, use_errno=True).prctl(pr_set_child_subreaper, 1, 0, 0, 0) == -1:
        error = ctypes.get_errno()
        raise OSError(error, os.strerror(error))


def child_pids():
    return set(map(int, Path("/proc/thread-self/children").read_text().split()))


def kill_children(preserve):
    # After a parent dies, its children are adopted here even if they called setsid.
    killed, preserved = set(), set()
    for pid in child_pids():
        if preserve is not None and preserve(pid):
            preserved.add(pid)
            continue
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            continue
        killed.add(pid)
    return killed, preserved


def reap_children(child, preserve=None):
    pending = set()
    while True:
        killed, preserved = kill_children(preserve)
        pending.update(killed)
        # Collect everything that has ended before the next scan: a long run leaves thousands.
        pid = -1
        while pid:
            try:
                pid, status = os.waitpid(-1, os.WNOHANG)
            except ChildProcessError:
                return
            pending.discard(pid)
            if pid == child.pid:
                child.returncode = os.waitstatus_to_exitcode(status)
        # If a shared service remains, let it be adopted outside this
        # reaper. Check again after waitpid in case new orphans arrived.
        if not pending and preserved and child_pids() <= preserved:
            return
        time.sleep(0.01)


def supervise(child, deadline):
    try:
        return child.wait(timeout=max(0, deadline - time.monotonic())), False
    except subprocess.TimeoutExpired:
        status = child.poll()
        return (124, True) if status is None else (status, False)
    finally:
        reap_children(child)


def started(directory, reply):
    publish(directory, "pid", os.getpid())
    if reply is not None:
        with reply:
            reply.write("start=ok\n")


def main(directory, command, reply):
    deadline = None
    if os.environ.get("NASHI_AGENT_SESSION") == "1":
        try:
            seconds = int(os.environ.get("NASHI_LONG_RUN_LIMIT_S", "3600"))
            if not 1 <= seconds <= 3600:
                raise ValueError
        except ValueError:
            raise ValueError("NASHI_LONG_RUN_LIMIT_S must be an integer from 1 to 3600") from None
        deadline = time.monotonic() + seconds
        enable_subreaper()
    try:
        child = subprocess.Popen(command)
    except OSError as error:
        print(f"long-run: {error}", file=sys.stderr)
        status = 127 if isinstance(error, FileNotFoundError) else 126
        publish(directory, "exit", status)
        started(directory, reply)
        return status

    started(directory, reply)
    if deadline is None:
        status = child.wait()
    else:
        status, limited = supervise(child, deadline)
        if limited:
            publish(directory, "limit", "one hour")
    if status < 0:
        status = 128 - status
    publish(directory, "exit", status)
    return status


if __name__ == "__main__":
    supervised = os.environ.pop("NASHI_LONG_RUN_SUPERVISED", None) == "1"
    acknowledgement = os.fdopen(8, "w") if supervised else nullcontext()
    with acknowledgement as reply:
        try:
            sys.exit(main(Path(sys.argv[1]), sys.argv[2:], reply))
        except (OSError, ValueError) as error:
            if reply is not None and not reply.closed:
                reply.write(f"long-run: {error}\n")
            sys.exit(f"long-run: {error}")
