#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Holds a short limit of a program under test until the stand-in has given its sign, so that a test
that lets the limit run out on purpose gives the same result on an idle and on a full machine.

A sign is a file that is not empty. One that does not come is waited for PATIENCE seconds, below
HANG_LIMIT; then the limit runs out as it would, and the test reports the missing sign.

`held_at_sign.py <sign> <variable> <program> [arguments]` runs a Python program whose clock stands
until the sign and is then past the limit of as many seconds as the environment variable says.
"""
import os
from pathlib import Path
import runpy
import subprocess
import sys
import time
import types

HERE = Path(__file__).resolve().parent
HANG_LIMIT = runpy.run_path(str(HERE.parent / "hang_limit.py"))["HANG_LIMIT"]
PATIENCE = HANG_LIMIT // 2  # limit: a missing sign is reported before the HANG_LIMIT of the test
POLL = 0.05
REAL = time.monotonic


def holding(sign):
    """A function that says whether a limit is still held: no sign yet, and not given up."""
    end = REAL() + PATIENCE
    over = []

    def held():
        if not over:
            try:
                came = os.stat(sign).st_size > 0
            except FileNotFoundError:
                came = False
            if came or REAL() >= end:
                over.append(True)
        return not over

    return held


def hold_waits(sign):
    """Popen.wait counts its limit from the sign on; it returns as ever when the process ends."""
    held, wait = holding(sign), subprocess.Popen.wait

    def after_sign(process, timeout=None):
        while timeout is not None and held():
            try:
                return wait(process, POLL)
            except subprocess.TimeoutExpired:
                pass
        return wait(process, timeout)

    subprocess.Popen.wait = after_sign


def environment(directory, program, sign):
    """The variables with which the Python program of this file name holds its waits until the sign.
    `directory` is one of the test's own, outside what the program reads."""
    Path(directory, "sitecustomize.py").write_text(
        "from pathlib import Path\nimport sys\n"
        f"if Path(sys.argv[0]).name == {program!r}:\n"
        "    sys.dont_write_bytecode = True\n"
        f"    sys.path.append({str(HERE)!r})\n"
        "    import held_at_sign\n"
        f"    held_at_sign.hold_waits({str(sign)!r})\n")
    return {"PYTHONPATH": os.pathsep.join(filter(None, (str(directory), os.environ.get("PYTHONPATH"))))}


def trial_limits(sign):
    """(subprocess, time) for harness/land_trial.py, with both limits of a trial held until the sign:
    the trial's process counts the limit of a git command from the sign on, and the landing's clock
    stands while a trial runs without it."""
    held = holding(sign)
    began, stood = None, 0.0

    def monotonic():
        nonlocal began, stood
        if began is not None and not held():
            stood += REAL() - began
            began = None
        return (REAL() if began is None else began) - stood

    class Popen(subprocess.Popen):
        def __init__(self, argv, **options):
            nonlocal began
            # The declaration comparison also starts commands in new sessions.
            self.is_trial = Path(sys.argv[0]).name == "land_trial.py" or (
                len(argv) > 2 and Path(argv[2]).name == "land_trial.py")
            if self.is_trial and options.get("start_new_session") and began is None and held():
                began = REAL()
            super().__init__(argv, **options)

        def communicate(self, input=None, timeout=None):
            while self.is_trial and timeout is not None and held():
                try:
                    return super().communicate(input, timeout=POLL)
                except subprocess.TimeoutExpired:
                    input = None
            return super().communicate(input, timeout=timeout)

    return (types.SimpleNamespace(**{**vars(subprocess), "Popen": Popen}),
            types.SimpleNamespace(monotonic=monotonic, sleep=time.sleep))


def hold_clock(sign, limit):
    """time.monotonic stands until the sign and is then `limit` seconds on."""
    held, start, seen = holding(sign), REAL(), []

    def clock():
        if not seen:
            if held():
                return start
            seen.append(REAL())
        return start + limit + REAL() - seen[0]

    time.monotonic = clock


if __name__ == "__main__":
    sign, variable, *sys.argv = sys.argv[1:]
    sys.path[0] = os.path.dirname(sys.argv[0])
    hold_clock(sign, int(os.environ[variable]))
    runpy.run_path(sys.argv[0], run_name="__main__")
