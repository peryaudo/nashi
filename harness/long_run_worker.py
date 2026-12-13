#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Supervise a detached long-run command and publish its result atomically."""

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


def kill_children():
    # After a parent dies, its children are adopted here even if they called setsid.
    for pid in map(int, Path("/proc/thread-self/children").read_text().split()):
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            continue


def reap_children(child):
    while True:
        kill_children()
        try:
            pid, status = os.waitpid(-1, os.WNOHANG)
        except ChildProcessError:
            return
        if pid == child.pid:
            child.returncode = os.waitstatus_to_exitcode(status)
        elif pid == 0:
            time.sleep(0.01)


def supervise(child, deadline):
    try:
        return child.wait(timeout=max(0, deadline - time.monotonic())), False
    except subprocess.TimeoutExpired:
        status = child.poll()
        return (124, True) if status is None else (status, False)
    finally:
        reap_children(child)


def main(directory, command):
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
        publish(directory, "pid", os.getpid())
        return status

    publish(directory, "pid", os.getpid())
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
    try:
        sys.exit(main(Path(sys.argv[1]), sys.argv[2:]))
    except (OSError, ValueError) as error:
        sys.exit(f"long-run: {error}")
