# SPDX-License-Identifier: Apache-2.0
"""The two kinds of build of the Nashi target (harness/build-kinds.md).

`full` is made by the compiler with assertions and `-O`; `work`, which serves the Work steps alone,
by the compiler without assertions and `-Onone`. NASHI_BUILD_KIND asks for one; unset means full.
"""
import os
import shutil
import subprocess
import sys

VARIABLE = "NASHI_BUILD_KIND"
FULL, WORK = "full", "work"
KINDS = (FULL, WORK)
# The build directory of each kind's compiler below $NASHI_TOOLCHAIN_DIR (toolchain/build).
COMPILER_DIRECTORY = {FULL: "build", WORK: "build-noassert"}
USABLE_SECONDS = 120
MARKER = "kind"  # in a target tree: the kind whose outputs it holds
# In a target tree: what a caller stages to be built, which is no output of either kind.
STAGE = "stage"


class Unusable(Exception):
    pass


def asked(environ=None):
    value = (os.environ if environ is None else environ).get(VARIABLE) or FULL
    if value not in KINDS:
        raise Unusable("%s is %r, not %s" % (VARIABLE, value[:40], " or ".join(KINDS)))
    return value


def optimization(kind):
    return "-Onone" if kind == WORK else "-O"


def compile_options(kind):
    """How the Swift modules of the target are compiled. A work build keeps the assert
    configuration of the full one: without it, a check the compiler adds holds the path of an
    imported header, and no kept build may hold a worktree's path (harness/first-build.md)."""
    return [optimization(kind), "-assert-config", "Release"] if kind == WORK else [optimization(kind)]


def effective(root, environ=None):
    """(kind, why): the kind asked for when this machine can make it, else full and the reason.
    toolchain/build says whether the compiler without assertions serves (--work-usable)."""
    environ = dict(os.environ if environ is None else {**os.environ, **environ})
    if asked(environ) == FULL:
        return FULL, None
    command = [sys.executable, "-B", os.path.join(root, "toolchain", "build"), "--work-usable"]
    try:
        done = subprocess.run(command, env=environ, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                              errors="replace", timeout=USABLE_SECONDS)
    except (OSError, subprocess.TimeoutExpired) as error:  # the full build serves a Work step too
        return FULL, "no usable compiler without assertions (%s)" % error
    if done.returncode == 0:
        return WORK, None
    why = done.stderr.strip().removeprefix("toolchain/build: ") or "toolchain/build ended with status %d" % done.returncode
    return FULL, "no usable compiler without assertions (%s)" % why


def switch(target, kind):
    """Makes `target` the tree of `kind`: each kind has a tree of its own, so that nothing one
    made is read by the other. The one not in use lies beside `target` as <target>-<kind>."""
    marker = os.path.join(target, MARKER)
    held = None
    if os.path.lexists(target):
        if os.path.islink(target) or not os.path.isdir(target):
            raise Unusable("%s is not a directory; move it away" % target)
        if os.path.lexists(marker):
            if os.path.islink(marker) or not os.path.isfile(marker):
                raise Unusable("%s is not a regular file; move it away" % marker)
            with open(marker, errors="replace") as f:
                held = f.read(16)
            if held not in KINDS:
                raise Unusable("%s names no kind of build; remove %s" % (marker, target))
        else:
            held = FULL  # made before there were kinds
    changed = held is not None and held != kind
    if changed:
        aside = "%s-%s" % (target, held)
        if os.path.lexists(aside):
            raise Unusable("%s is in the way of the tree of the %s build; remove it" % (aside, held))
        os.rename(target, aside)
    kept = "%s-%s" % (target, kind)
    if not os.path.lexists(target) and os.path.lexists(kept):
        if os.path.islink(kept) or not os.path.isdir(kept):
            raise Unusable("%s is not a directory; move it away" % kept)
        os.rename(kept, target)
    os.makedirs(target, exist_ok=True)
    if changed:
        stage = os.path.join(target, STAGE)
        if os.path.isdir(stage) and not os.path.islink(stage):
            shutil.rmtree(stage)
        elif os.path.lexists(stage):
            os.unlink(stage)
        if os.path.lexists(os.path.join(aside, STAGE)):
            os.rename(os.path.join(aside, STAGE), stage)
    with open(marker, "w") as f:
        f.write(kind)
