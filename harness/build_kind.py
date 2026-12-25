# SPDX-License-Identifier: Apache-2.0
"""The two kinds of build of the Nashi target (harness/build-kinds.md).

`full` is made by the compiler with assertions and `-O`; `work`, which serves the Work steps alone,
by the compiler without assertions and `-Onone`. NASHI_BUILD_KIND asks for one; unset means full.
"""
import importlib.machinery
import importlib.util
import os
import shutil
import sys

VARIABLE = "NASHI_BUILD_KIND"
FULL, WORK = "full", "work"
KINDS = (FULL, WORK)
# The build directory of each kind's compiler below $NASHI_TOOLCHAIN_DIR (toolchain/build).
COMPILER_DIRECTORY = {FULL: "build", WORK: "build-noassert"}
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


def toolchain_tool(root):
    """toolchain/build of the checkout at `root`, as a module."""
    path = os.path.join(root, "toolchain", "build")
    loader = importlib.machinery.SourceFileLoader("nashi_toolchain_build", path)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    tool = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    loader.exec_module(tool)
    return tool


def effective(root, environ=None):
    """(kind, why): the kind asked for when this machine can make it, else full and the reason. The
    compiler without assertions serves only when it was built from the sources of the other."""
    if asked(environ) == FULL:
        return FULL, None
    try:
        tool = toolchain_tool(root)
        home = tool.toolchain_dir()
        records = []
        for kind in (FULL, WORK):
            build = os.path.join(home, COMPILER_DIRECTORY[kind])
            tool.good_stdlib(build)
            tool.good_clang(build)
            records.append(tool.good_compiler(build)[1].get("sources"))
    except Exception as error:  # any reason at all: the full build serves a Work step too
        return FULL, "no usable compiler without assertions (%s)" % error
    if records[0] != records[1]:
        return FULL, ("the compiler without assertions was built from other sources; "
                      "run toolchain/build --without-assertions")
    return WORK, None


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
