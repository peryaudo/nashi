# SPDX-License-Identifier: Apache-2.0
"""Checkout-local check worker and client. See preland-lints.md, worker protocol version 1."""
from contextlib import redirect_stderr, redirect_stdout
import io
import json
import os
from pathlib import Path
import re
import runpy
import shlex
import subprocess
import sys
import tempfile
import traceback

VERSION = 1
SCRIPT = r"(?:tools|harness|\.claude/hooks|harness/git-hooks)/[\w.+-]+"
MODULE = r"[A-Za-z][A-Za-z0-9_]*"
SMOKE = r" --smoke conformance/SMOKE\.txt"
PROBES = rf"tools/conform(?:{SMOKE}| --changed {MODULE}(?:,{MODULE})*(?:{SMOKE})?(?: --area {MODULE}/{MODULE})?)"
FUZZ = rf"tools/conform --fuzz {MODULE} --check"
CHANGED_PROBES = re.compile(rf"tools/conform --changed {MODULE}(?:,{MODULE})*(?:{SMOKE})?(?: --area {MODULE}/{MODULE})?")
AREA = re.compile(rf"{MODULE}/{MODULE}")
PROBE_ID = re.compile(rf"{MODULE}/{MODULE}/[A-Za-z0-9_]+")
TEST_ID = re.compile(r"test_\w+\.\w+\.\w+")


class Unavailable(Exception):
    pass


class UnknownCommand(ValueError):
    pass


def regular(name):
    path = Path(name)
    if path.parent.is_symlink() or path.is_symlink() or not path.is_file():
        raise ValueError(f"{name} is missing or not a regular file")
    return str(path)


def preland(check, quick):
    commands = check["LINT"]
    selected = check["LAND_ONLY_LINTS"] if quick else check["PRELAND_LINTS"]
    for entries in (commands, selected):
        if not isinstance(entries, (list, tuple)) or any(
                not isinstance(command, str) or not command.strip()
                or command != command.strip() or len(command.splitlines()) != 1 or "\0" in command
                for command in entries) or len(entries) != len(set(entries)):
            raise ValueError("invalid or duplicate lint command in tools/check")
    if not set(selected).issubset(commands):
        raise ValueError("lint selection contains a command absent from LINT")
    commands = [command for command in commands if command not in selected] if quick else selected
    tests = []
    if quick:
        changed = check["changed_paths"]()
        tests = check["preland_tests"](changed)
        commands = [*commands, *tests]
    if not commands or (not quick and len(commands) != 3):
        raise ValueError("invalid number of pre-landing lint commands")
    for command in commands:
        args = shlex.split(command)
        if not args:
            raise ValueError("missing lint program in tools/check")
        local_script = re.fullmatch(r"(?:tools|harness)/[\w.+-]+", args[0])
        if local_script:
            regular(args[0])
        elif not quick:
            raise ValueError("invalid legacy lint program in tools/check")
    regular("harness/limited")
    hang_limits = "python3 -B harness/tests/test_hang_limits.py"
    if hang_limits in tests:
        with tempfile.TemporaryDirectory() as directory:
            paths = Path(directory, "changed.json")
            paths.write_text(json.dumps(changed), encoding="utf-8")
            env = dict(os.environ, NASHI_HANG_LIMIT_TEST_PATHS=str(paths))
            results = check["phase"]("lint", commands, {}, {hang_limits: env})
    else:
        results = check["phase"]("lint", commands, {})
    if [command for command, _, _ in results] != list(commands):
        raise ValueError("lint results do not match the requested commands")
    if any(code for command, code, _ in results if command in tests):
        results = without_flaky(results, tests, check)
    if quick and "preland_extra" in check:
        results += check["preland_extra"](check, changed, commands, without_flaky)
    return results


def without_flaky(results, tests, check):
    """Passes a failed self-test whose every failed case is listed as flaky, as tools/check does."""
    flaky = check["flaky_tests"]
    errors = (OSError, ValueError, subprocess.CalledProcessError)
    try:
        entries = check["flaky_entries"]()
    except errors as error:
        return [*results, (flaky.VALIDATE, 1, f"flaky-tests: {error}")]
    note = ""
    try:
        entries = entries | flaky.listed_since(check["WT"], check["QUARANTINABLE"])
    except errors as error:
        note = f"preland-lints: main's flaky tests were not read: {error}\n"
    passed = []
    for command, code, output in results:
        if command in tests and code:
            if cases := flaky.quarantined(command, code, output, entries):
                code = 0
                output = f"preland-lints: QUARANTINED (flaky): {command}: {', '.join(sorted(cases))}\n{output}"
            output = note + output
        passed.append((command, code, output))
    return passed


def script_lint(command, lines):
    # tools/check reports a mode check under the script's name. Never execute that script.
    return (re.fullmatch(SCRIPT, command) and
            lines == [f"lint: {command} has a shebang but is not executable"])


def validate(commands, check):
    # A diagnostic in a report must never become an arbitrary shell command.
    fixed = {check["BUILD"], check["SUITES"], check["API_USAGE"],
             *check["LINT"], *check["TOOL_TESTS"], *check["RECORD_TESTS"], *check["TOOLCHAIN_TESTS"]}
    if flaky := check.get("flaky_tests"):
        fixed.add(flaky.VALIDATE)
    if "FUZZ_TESTS" in check:
        fixed.add(check["FUZZ_TESTS"])
    for key in ("APP_TREE_LIVE", "APP_SCENARIO_LIVE", "APP_LAUNCH_LIVE", "CLONE_APPS"):
        if key in check:
            fixed.add(check[key])
    for command, lines in commands.items():
        if isinstance(lines, dict) and not (command == check["SUITES"] if {"cases", "tests"} & lines.keys()
                                            else CHANGED_PROBES.fullmatch(command)):
            raise UnknownCommand("unknown check command")
        if command in fixed or re.fullmatch(PROBES, command) or re.fullmatch(FUZZ, command) or script_lint(command, lines):
            continue
        if not any(command.startswith(prefix) and re.fullmatch(SCRIPT, command[len(prefix):])
                   for prefix in (check["PYTHON_CHECK"], check["BASH_CHECK"])):
            raise UnknownCommand("unknown check command")


def replay_areas(command, areas, tree, env, check, overfit=None):
    """Stand in for a `tools/conform --changed`: the public and holdout probes of these areas alone,
    with the area `overfit`, if any, held to the overfit rule."""
    # An area new on the item has no probes to fail on main.
    areas = [area for area in areas if any((tree / "conformance" / name / area).is_dir()
                                          for name in ("probes", "holdout"))]
    if not areas:
        return command, 0, ""
    build = tree / ".build"
    build.mkdir(exist_ok=True)
    if build.is_symlink():
        raise Unavailable("invalid build directory")
    with tempfile.NamedTemporaryFile("w", dir=build, prefix="replay-areas-", suffix=".txt") as listed:
        listed.write("".join(area + "\n" for area in areas))
        listed.flush()
        held = f" --area {overfit}" if overfit in areas else ""
        _, code, output = check["step"](f"tools/conform --smoke .build/{Path(listed.name).name}{held}", tree, env)
    return command, code, output


def replay_alone(command, probes, tree, env, check):
    """Runs each of these probes by itself, for the record of its counted times
    (failure-origin.md, "A probe at its limit")."""
    build = tree
    for part in (".build", "conform", "conformance", "holdout"):
        build /= part
        build.mkdir(exist_ok=True)
        if build.is_symlink():
            raise Unavailable("invalid build directory")
    # The list names holdout probes, so it lies beside the run's other sealed files.
    with tempfile.NamedTemporaryFile("w", dir=build, prefix="alone-", suffix=".txt") as listed:
        listed.write("".join(probe + "\n" for probe in probes))
        listed.flush()
        _, code, output = check["step"](f"tools/conform --alone {shlex.quote(str(Path(listed.name).relative_to(tree)))}", tree, env)
    return command, code, output


def replay_tests(command, request, tree, env, check):
    """Run the named Python tests by themselves and, when asked, the whole command for its other units
    (check-signature.md, "Python tests of testSwiftPMBuildCommand")."""
    from case_said import case_said
    from check_details import (details, CASE_SAID, PYTHON_ACCOUNT, PYTHON_COMPLETE, PYTHON_FAILED,
                               PYTHON_RUNNER)

    if not (tree / PYTHON_RUNNER).is_file():
        return check["step"](command, tree, env)
    args = shlex.join(["python3", "-B", PYTHON_RUNNER, "--only", *request["tests"]])
    # What tools/build gives the test runner that runs these tests in the check.
    alone_env = dict(env, NO_COLOR="1", LD_LIBRARY_PATH=str(tree / ".build/debug"))
    _, code, output = check["step"](args, tree, alone_env)
    lines = output.split("\n")
    if code not in (0, 1) or code == 1 and not any(PYTHON_COMPLETE.match(line) for line in lines):
        raise Unavailable(f"command replay exited {code}")
    names = [line[len(PYTHON_FAILED):] for line in lines if line.startswith(PYTHON_FAILED)]
    said = case_said(lines, names)
    if request["whole"]:
        _, whole_code, whole = check["step"](command, tree, env)
        if whole_code not in (0, 1):
            return command, whole_code, whole
        if whole_code:
            named = details(command, whole.split("\n"), False)
            if not named:
                return command, whole_code, whole
            said += [line for line in whole.split("\n") if line.startswith(CASE_SAID)]
            # The requested tests are judged by their own run alone.
            names += sorted(name for name in named
                            if not any(name.endswith(f"({test})") for test in request["tests"]))
    report = [PYTHON_ACCOUNT, *(f"check-suites: failed test case {name}" for name in names), *said]
    return command, int(bool(names)), "".join(line + "\n" for line in report) if names else ""


def of_cases(request):
    return isinstance(request, dict) and "cases" in request


def of_probes(request):
    return isinstance(request, dict) and "probes" in request


def replay(commands, check, main=False):
    from checkout_env import checkout_env

    tree = Path.cwd()
    # Match the toolchain and module cache of the check in each checkout.
    path = subprocess.check_output(["bash", "-c", '. harness/env.sh && printf %s "$PATH"'],
                                   cwd=tree, stderr=subprocess.PIPE, text=True)
    if not path or "\n" in path:
        raise Unavailable("could not set the check environment")
    env = checkout_env(tree, dict(os.environ, PATH=path))
    results = []
    eligible = check.get("QUARANTINABLE", set())
    entries = check["flaky_tests"].read(tree, eligible) if eligible.intersection(commands) else set()
    build = check["BUILD"]
    # Named cases build what holds them, and probes run alone use the build that ran them before;
    # every other command needs main's whole build.
    if main and not all(of_cases(lines) or of_probes(lines) for lines in commands.values()):
        built = check["step"](build, tree, env)
        if built[1]:
            raise Unavailable("main build failed")
    for command, lines in commands.items():
        if main and command == build:
            results.append(built)
            continue
        if script_lint(command, lines):
            path = tree / command
            if path.is_file() and not os.access(path, os.X_OK):
                with path.open("rb") as stream:
                    if stream.read(2) == b"#!":
                        results.append((command, 1, lines[0]))
                        continue
            results.append((command, 0, ""))
            continue
        if isinstance(lines, dict) and "tests" in lines:
            result = replay_tests(command, lines, tree, env, check)
        elif of_cases(lines):
            import replay_cases
            result = replay_cases.replay(command, lines["cases"], tree, env, check["step"])
        elif of_probes(lines):
            result = replay_alone(command, lines["probes"], tree, env, check)
        elif isinstance(lines, dict):
            result = replay_areas(command, lines["areas"], tree, env, check, lines.get("overfit"))
        else:
            result = check["step"](command, tree, env)
        code = result[1]
        # Build and shell syntax failures have their own exit statuses.
        if code not in (0, 1) and not (of_cases(lines) and code == 2 or command == build and code == 3 or
                                       command.startswith(check["BASH_CHECK"]) and code == 2):
            raise Unavailable(f"command replay exited {code}")
        if entries and check["flaky_tests"].quarantined(*result, entries):
            result = (command, 0, "")
        results.append(result)
    return results


def replay_request(value):
    """The diagnostic lines of a command, the areas that stand in for its probe run, or the test
    cases to run alone. `tests` is the form of a root checkout's earlier failure-origin."""
    if isinstance(value, list):
        return all(isinstance(line, str) for line in value)
    if isinstance(value, dict) and set(value) == {"tests", "whole"}:
        tests = value["tests"]
        return (type(value["whole"]) is bool and isinstance(tests, list) and bool(tests)
                and all(isinstance(test, str) and TEST_ID.fullmatch(test) for test in tests)
                and len(set(tests)) == len(tests))
    if isinstance(value, dict) and set(value) == {"cases"}:
        from replay_cases import is_case
        cases = value["cases"]
        return (isinstance(cases, list) and bool(cases)
                and all(isinstance(case, str) and is_case(case) for case in cases)
                and len(set(cases)) == len(cases))
    if isinstance(value, dict) and set(value) == {"probes"}:
        probes = value["probes"]
        return (isinstance(probes, list) and bool(probes)
                and all(isinstance(probe, str) and PROBE_ID.fullmatch(probe) for probe in probes)
                and len(set(probes)) == len(probes))
    return (isinstance(value, dict) and set(value) - {"overfit"} == {"areas"} and isinstance(value["areas"], list)
            and bool(value["areas"]) and all(isinstance(area, str) and AREA.fullmatch(area) for area in value["areas"])
            and len(set(value["areas"])) == len(value["areas"])
            and ("overfit" not in value or value["overfit"] in value["areas"]))


def unique_fields(pairs):
    fields = dict(pairs)
    if len(fields) != len(pairs):
        raise ValueError("duplicate answer field")
    return fields


def read_answer(answer, mode, commands):
    if (not isinstance(answer, dict) or type(answer.get("version")) is not int
            or answer["version"] != VERSION):
        raise ValueError("invalid answer version")
    if set(answer) == {"version", "status", "reason"}:
        status, reason = answer["status"], answer["reason"]
        valid = ("error", "load-error") if mode in ("preland", "preland-quick") else ("error", "load-error", "unknown-command")
        if status in valid and isinstance(reason, str) and reason.strip() and "\0" not in reason:
            return status, reason
    elif set(answer) == {"version", "status", "results"} and answer["status"] == "results":
        results = answer["results"]
        if isinstance(results, list) and all(
                isinstance(row, list) and len(row) == 3
                and isinstance(row[0], str) and row[0].strip() and len(row[0].splitlines()) == 1
                and row[0] == row[0].strip() and "\0" not in row[0]
                and type(row[1]) is int and -255 <= row[1] <= 255
                and isinstance(row[2], str) and "\0" not in row[2] for row in results):
            names = [row[0] for row in results]
            if mode == "preland":
                matching = len(names) == 3
            elif mode == "preland-quick":
                matching = bool(names)
            else:
                matching = names == list(commands)
            if matching and len(names) == len(set(names)):
                return "results", results
    raise ValueError("invalid answer fields")


def worker(tree, mode, commands=None):
    from checkout_env import LANDING_STATE, checkout_env

    script = regular(tree / "harness/check_worker.py")
    env = checkout_env(tree)
    env.pop("PYTHONPATH", None)
    env.pop("PYTHONHOME", None)
    argv = [sys.executable, "-I", "-S", "-B", script, mode]
    if mode == "preland-quick":
        if LANDING_STATE in os.environ:
            env[LANDING_STATE] = os.environ[LANDING_STATE]
        env["PYTHONDONTWRITEBYTECODE"] = "1"
        argv = ["bash", "-c", '. "$1" && shift && exec "$@"', "preland-quick",
                regular(tree / "harness/env.sh"), *argv]
    try:
        done = subprocess.run(argv, cwd=tree, env=env,
                              input=json.dumps(commands), capture_output=True, text=True, encoding="utf-8")
    except UnicodeError as error:
        raise Unavailable("non-UTF-8 check worker output") from error
    if done.returncode or done.stderr:
        raise Unavailable(f"check worker process failed (exit {done.returncode})")
    try:
        line, = done.stdout.splitlines()
        answer = json.loads(line, object_pairs_hook=unique_fields)
        return read_answer(answer, mode, commands)
    except (ValueError, TypeError) as error:
        raise Unavailable("invalid check worker answer") from error


def run(mode, commands):
    tree = Path(__file__).resolve().parent.parent
    if tree != Path.cwd() or any((tree / name).is_symlink() or not (tree / name).is_dir()
                                for name in ("harness", "tools")):
        raise ValueError("invalid check worker checkout")
    sys.path[:0] = [str(tree / name) for name in ("harness", "tools")]
    path = regular("tools/check")
    load_output = io.StringIO()
    with redirect_stdout(load_output), redirect_stderr(load_output):
        try:
            check = runpy.run_path(path)
        except (Exception, SystemExit):
            return {"status": "load-error", "reason": load_output.getvalue() + traceback.format_exc()}
    if mode in ("preland", "preland-quick"):
        if commands is not None:
            raise ValueError("invalid pre-landing lint request")
        return {"status": "results", "results": preland(check, quick=mode == "preland-quick")}
    if (not isinstance(commands, dict) or not commands
            or any(not name or not replay_request(value) for name, value in commands.items())):
        raise ValueError("invalid replay request")
    validate(commands, check)
    return {"status": "results", "results": replay(commands, check, main=mode == "main")}


if __name__ == "__main__":
    try:
        mode, = sys.argv[1:]
        if mode not in ("preland", "preland-quick", "item", "main"):
            raise ValueError("invalid check worker mode")
        answer = run(mode, json.load(sys.stdin, object_pairs_hook=unique_fields))
    except UnknownCommand as error:
        answer = {"status": "unknown-command", "reason": str(error)}
    except (Unavailable, OSError, ValueError, TypeError, KeyError, subprocess.CalledProcessError) as error:
        answer = {"status": "error", "reason": str(error)}
    print(json.dumps(dict(version=VERSION, **answer)))
