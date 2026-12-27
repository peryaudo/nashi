# SPDX-License-Identifier: Apache-2.0
"""Extra independently runnable Python tests. See preland-lints.md."""
import ast
import os
from pathlib import Path
import shlex
import subprocess
import tempfile
import time

from checkout_env import tests_env
from early_check import python_file, state, unittest_selector
from land_trial import POLL_S, enable_subreaper, stop_check
from work_cpu import tree_seconds

CLASS_CPU = 60
TOTAL_CPU = 180
# These files exercise the target built by the check, or rebuild that target.
BUILD_TESTS = {"harness/tests/test_swift_decls.py"}
LONG_FILES = {"harness/tests/test_dispatch.py", "harness/tests/test_flaky_loop.py",
              "harness/tests/test_land_builds.py"}


def classes(source):
    return {node.name: ast.dump(node) for node in ast.parse(source).body if isinstance(node, ast.ClassDef)}


def changed_classes(path, tree, base):
    listing = subprocess.check_output(["git", "ls-tree", "-z", base, "--", path], cwd=tree)
    old = subprocess.check_output(["git", "show", f"{base}:{path}", "--", path], cwd=tree) if listing else b""
    previous = classes(old)
    return sorted(name for name, body in classes((tree / path).read_bytes()).items()
                  if previous.get(name) != body)


def candidates(tree, changed, commands, existing, previous):
    known = {}
    for command in commands:
        path = python_file(command)
        if path and path.startswith(("harness/tests/", "tools/api-usage/Tests/")) and path not in BUILD_TESTS:
            known.setdefault(path, []).append(command)
    ordinary = set(existing)
    labels = {tuple(shlex.split(command)) for command in ordinary}
    deferred = set()
    priority = []
    full = []
    for unit in sorted(previous):
        command = unit[0]
        path = python_file(command)
        if command in ordinary or command not in known.get(path, ()):
            continue
        if len(unit) == 2:
            if selector := unittest_selector(unit[1]):
                priority.append((command, ("python3", "-B", path, selector)))
        elif path not in LONG_FILES:
            priority.append((command, tuple(shlex.split(command))))

    base = None
    for path in sorted(set(changed) & known.keys()):
        if not (tree / path).exists():
            continue
        if (tree / path).is_symlink() or not (tree / path).is_file():
            raise ValueError(f"{path}: expected a regular test file")
        if path in LONG_FILES:
            if base is None:
                base = subprocess.check_output(["git", "merge-base", "main", "HEAD"], cwd=tree, text=True).strip()
            covered = {tuple(shlex.split(command)[-1:]) for command in ordinary if python_file(command) == path}
            selected = [name for name in changed_classes(path, tree, base) if (name,) not in covered]
            full.extend((known[path][0], ("python3", "-B", path, name)) for name in selected)
            if not selected and not covered:
                deferred.add(path + " (no changed test class)")
        elif not ordinary.intersection(known[path]):
            command = known[path][0]
            full.append((command, tuple(shlex.split(command))))
    selected = {argv: (command, argv) for command, argv in reversed(priority + full) if argv not in labels}
    return list(reversed(selected.values())), sorted(deferred)


def bounded(argv, tree, budget):
    """(status, output, CPU seconds). None for status means the run was deferred."""
    enable_subreaper()
    began = time.monotonic()
    high = 0.0
    with tempfile.TemporaryFile() as log:
        child = subprocess.Popen(["harness/limited", *argv], cwd=tree, env=tests_env(tree),
                                 stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)
        try:
            while True:
                ended = os.waitid(os.P_PID, child.pid, os.WEXITED | os.WNOHANG | os.WNOWAIT)
                sample = tree_seconds(child.pid)
                if sample is None:
                    stop_check(child)
                    raise ValueError("could not account for the pre-landing test's processor time")
                high = max(high, sample)
                if high >= budget or (not ended and time.monotonic() - began >= TOTAL_CPU):
                    stop_check(child)
                    return None, "", high
                if ended:
                    status = child.wait()
                    break
                time.sleep(POLL_S)
        finally:
            if child.returncode is None:
                stop_check(child)
        log.seek(0)
        return status, log.read().decode("utf-8", "replace"), high


def extra(check, changed, existing, filter_flaky):
    tree = Path(check["WT"])
    _, _, previous = state()
    if not previous and not any(path.startswith(("harness/tests/", "tools/api-usage/Tests/")) for path in changed):
        return []
    commands = {*check["TOOL_TESTS"], *check["RECORD_TESTS"]}
    selected, deferred = candidates(tree, changed, sorted(commands), existing, previous)
    remaining = TOTAL_CPU
    rows = []
    for canonical, argv in selected:
        label = shlex.join(argv)
        if remaining <= 0:
            deferred.append(label + " (total CPU budget)")
            continue
        status, body, cpu = bounded(argv, tree, min(CLASS_CPU, remaining))
        remaining -= cpu
        if status is None:
            deferred.append(label + " (processor or elapsed time budget)")
        else:
            row, *extra_rows = filter_flaky([(canonical, status, body)], [canonical], check) if status else [(canonical, status, body)]
            rows.append((label, row[1], row[2]))
            rows.extend(extra_rows)
            if status and extra_rows:
                break
    if rows or deferred:
        note = f"preland-lints: extra test processor seconds: {TOTAL_CPU - remaining:.2f}\n"
        note += "".join(f"preland-lints: left to make check: {label}\n" for label in deferred)
        rows.append(("tools/check --preland-budget", 0, note))
    return rows
