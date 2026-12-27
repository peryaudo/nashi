# SPDX-License-Identifier: Apache-2.0
"""Extra independently runnable Python tests. See preland-lints.md."""
import ast
import os
from pathlib import Path
import shlex
import subprocess
import tempfile
import time

from checkout_env import tests_env, without_landing
from check_details import CONFORM_SELFTEST, FUZZ_SELFTEST
from early_check import DISCOVERY_ROOTS, PYTHON_FILE, python_file, state, unittest_selector, unresolved_selector
from land_trial import POLL_S, enable_subreaper, stop_check
from work_cpu import tree_seconds

CLASS_CPU = 60
TOTAL_CPU = 180
# These files exercise the target built by the check, or rebuild that target.
BUILD_TESTS = {"harness/tests/test_swift_decls.py"}
LONG_FILES = {"harness/tests/test_dispatch.py", "harness/tests/test_flaky_loop.py",
              "harness/tests/test_land_builds.py"}


def classes(source):
    return {node.name: node for node in ast.parse(source).body if isinstance(node, ast.ClassDef)}


def local_bases(node, declarations):
    for base in node.bases:
        if isinstance(base, ast.Name) and base.id in declarations:
            yield base.id
        elif (isinstance(base, ast.Attribute) and base.attr == "__base__"
              and isinstance(base.value, ast.Name) and base.value.id in declarations):
            yield from local_bases(declarations[base.value.id], declarations)


def changed_test_classes(old, new):
    previous = classes(old)
    current = classes(new)

    def lineage(name):
        yield name
        for parent in local_bases(current[name], current):
            yield from lineage(parent)

    changed = {name for name, node in current.items()
               if name not in previous or ast.dump(previous[name]) != ast.dump(node)}
    selected = []
    for name in current:
        ancestors = set(lineage(name))
        if ancestors & changed and any(
                isinstance(member, (ast.FunctionDef, ast.AsyncFunctionDef)) and member.name.startswith("test")
                for ancestor in ancestors for member in current[ancestor].body):
            selected.append(name)
    return sorted(selected)


def changed_classes(path, tree, base):
    listing = subprocess.check_output(["git", "ls-tree", "-z", base, "--", path], cwd=tree)
    old = subprocess.check_output(["git", "show", f"{base}:{path}", "--", path], cwd=tree) if listing else b""
    return changed_test_classes(old, (tree / path).read_bytes())


def candidates(tree, changed, commands, existing, previous):
    known = {}
    for command in commands:
        path = python_file(command)
        if path and path not in BUILD_TESTS:
            known.setdefault(path, []).append(command)
    ordinary = set(existing)
    labels = {tuple(shlex.split(command)) for command in ordinary}
    deferred = set()
    priority = []
    full = []
    for unit in sorted(previous):
        command = unit[0]
        path = python_file(command)
        if command in ordinary:
            continue
        label = ": ".join(unit)
        if command not in commands or path in BUILD_TESTS:
            deferred.add(label + " (no standalone pre-landing command)")
        elif path and len(unit) == 2 and (selector := unittest_selector(unit[1])):
            priority.append((command, ("python3", "-B", path, selector)))
        elif path in LONG_FILES:
            deferred.add(label + " (no individually selectable case)")
        else:
            # A self-test without a case selector can still give a verdict
            # within the budget by running the registered command.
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
    for command, roots in DISCOVERY_ROOTS.items():
        if command not in commands or command in ordinary:
            continue
        for path in sorted(changed):
            if not PYTHON_FILE.fullmatch(path) or not any(path.startswith(root + "/") for root in roots):
                continue
            file = tree / path
            if file.is_symlink() or (file.exists() and not file.is_file()):
                raise ValueError(f"{path}: expected a regular test file")
            if not file.exists():
                continue
            if command == FUZZ_SELFTEST and str(Path(path).parent) in roots:
                full.append((command, (*shlex.split(command), "-p", Path(path).name)))
            else:
                deferred.add(f"{path} ({command} discovery run)")
    selected = {argv: (command, argv) for command, argv in reversed(priority + full) if argv not in labels}
    return list(reversed(selected.values())), sorted(deferred)


def bounded(argv, tree, budget):
    """(status, output, CPU seconds). None for status means the run was deferred."""
    enable_subreaper()
    began = time.monotonic()
    high = 0.0
    with tempfile.TemporaryFile() as log:
        env = without_landing(os.environ) if shlex.join(argv) == CONFORM_SELFTEST else tests_env(tree)
        child = subprocess.Popen(["harness/limited", *argv], cwd=tree, env=env,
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
    commands = {*check["TOOL_TESTS"], *check["RECORD_TESTS"], *check["TOOLCHAIN_TESTS"],
                *check["LAND_ONLY_LINTS"]}
    if fuzz := check.get("FUZZ_TESTS"):
        commands.add(fuzz)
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
        elif unresolved_selector(body):
            deferred.append(label + " (selector no longer resolves)")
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
