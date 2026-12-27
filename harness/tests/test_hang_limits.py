#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Every limit of the tests `make check` runs is harness/hang_limit.py's HANG_LIMIT, or says why not.

A numeric limit is found in the syntax tree of each test file, and of the Python a test holds in a
string. One that stays carries `# limit: <why>` on one of its lines: its running out is what the
test provokes, the test asserts how fast something answers, or the number is an input of the case
and bounds no wait.
"""

import ast
import io
import json
import os
import re
import stat
import sys
import tempfile
import textwrap
import tokenize
import unittest
import warnings
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT

DIRECTORIES = ("harness/tests", "tools/comparator", "conformance/ProbeKit/Linux", "oracle/OracleHost/pytests")
# The tools that live beside their tests. Every other Python file below DIRECTORIES is test code.
TOOLS = frozenset("tools/comparator/" + name + ".py" for name in ("compare", "judge", "probe-repairs", "retract", "sweep")) \
    | frozenset("conformance/ProbeKit/Linux/" + name + ".py" for name in ("runner", "target"))
MARK = re.compile(r"#\s*limit:\s*\S+\s+\S+")
NAMED = re.compile(r"(?i)timeout|deadline|patience|time_limit|allowance|(^|_)cap$")
PARAMETER = re.compile(r"(?i)timeout|deadline|patience|time_limit|allowance|seconds|(^|_)cap$|^wait$|^limit$")
WAITS = re.compile(r"(?i)(^|_)(wait|await|within|settimeout|alarm)(_|$)|^(join|communicate|result|acquire)$")
CLOCKS = frozenset(("monotonic", "monotonic_ns", "perf_counter", "time", "time_ns"))
# A child that sleeps this long stands for one that hangs: its end must not come before the test's.
LIFETIME = 5
SHELL_SLEEP = re.compile(r"\bsleep[ (](\d+)")
NUMBER = re.compile(r"-?(\d+(\.\d*)?([eE]-?\d+)?|nan|inf)$")
# An environment variable that sets a tool's limit, as a key or a keyword.
ENVIRONMENT = re.compile(r"NASHI_\w*(CAP_S|TIMEOUT|DEADLINE|PATIENCE|LONG_RUN_LIMIT|IDLE_SECONDS)")
# A string that does not read as Python but looks to hold a limit.
UNREAD = re.compile(r"(timeout|deadline|seconds)\s*=\s*\d|(monotonic|time)\(\)\s*\+\s*\d")
# Quotes can assemble a numeric string and escapes can encode one.
NUMBER_TEXT = re.compile(r"""\d|nan|inf|['"\\]""", re.IGNORECASE)


def called(syntax):
    """The last name of what a call calls, or None."""
    if isinstance(syntax, ast.Call):
        function = syntax.func
        return function.attr if isinstance(function, ast.Attribute) else getattr(function, "id", None)
    return None


def shared(syntax):
    """Whether an expression is at least HANG_LIMIT: it, or a sum or product with it, or its string."""
    if isinstance(syntax, ast.Name):
        return syntax.id == "HANG_LIMIT"
    if isinstance(syntax, ast.BinOp) and isinstance(syntax.op, (ast.Add, ast.Mult)):
        return shared(syntax.left) or shared(syntax.right)
    return called(syntax) == "str" and len(syntax.args) == 1 and shared(syntax.args[0])


def numeric(syntax):
    """Whether an expression holds a number and is not the shared constant."""
    if syntax is None or shared(syntax):
        return False
    return any(isinstance(part, ast.Constant) and (type(part.value) in (int, float) or isinstance(part.value, str) and NUMBER.match(part.value))
               for part in ast.walk(syntax))


def clock(syntax):
    return any(called(part) in CLOCKS for part in ast.walk(syntax))


def elapsed(syntax):
    return any(getattr(part, "attr", getattr(part, "id", None)) == "elapsed" for part in ast.walk(syntax)) \
        or any(isinstance(part, ast.BinOp) and isinstance(part.op, ast.Sub) and clock(part) for part in ast.walk(syntax))


def limits(syntax):
    """The numeric limits this one syntax states, as (syntax holding the number, what it is)."""
    if isinstance(syntax, ast.Call):
        name = called(syntax) or ""
        for keyword in syntax.keywords:
            if keyword.arg and (NAMED.search(keyword.arg) or ENVIRONMENT.match(keyword.arg) or WAITS.search(name) and PARAMETER.search(keyword.arg)) and numeric(keyword.value):
                yield keyword.value, "%s=" % keyword.arg
        if WAITS.search(name):
            for argument in syntax.args:
                if isinstance(argument, (ast.Constant, ast.UnaryOp, ast.BinOp)) and numeric(argument) \
                        and not any(isinstance(getattr(part, "value", None), str) for part in ast.walk(argument)):
                    yield argument, "%s()" % name
        if name == "select" and len(syntax.args) == 4 and numeric(syntax.args[3]):
            yield syntax.args[3], "select()"
        if name == "sleep" and len(syntax.args) == 1 and isinstance(syntax.args[0], ast.Constant) \
                and type(syntax.args[0].value) in (int, float) and syntax.args[0].value >= LIFETIME:
            yield syntax.args[0], "a child's lifetime"
        if name in ("assertLess", "assertLessEqual", "assertGreater", "assertGreaterEqual") and len(syntax.args) >= 2:
            for one, other in (syntax.args[:2], syntax.args[1::-1]):
                if elapsed(one) and numeric(other):
                    yield other, "%s of a duration" % name
        # patch.object(module, "COMMAND_TIMEOUT", 1)
        if name == "object" and len(syntax.args) == 3 and isinstance(syntax.args[1], ast.Constant) \
                and NAMED.search(str(syntax.args[1].value)) and numeric(syntax.args[2]):
            yield syntax.args[2], "a replaced limit"
    elif isinstance(syntax, (ast.FunctionDef, ast.AsyncFunctionDef, ast.Lambda)):
        arguments = syntax.args
        positional = arguments.posonlyargs + arguments.args
        pairs = list(zip(positional[len(positional) - len(arguments.defaults):], arguments.defaults))
        for argument, default in pairs + list(zip(arguments.kwonlyargs, arguments.kw_defaults)):
            if PARAMETER.search(argument.arg) and numeric(default):
                yield default, "default of %s" % argument.arg
    elif isinstance(syntax, ast.Dict):
        for key, value in zip(syntax.keys, syntax.values):
            if isinstance(key, ast.Constant) and ENVIRONMENT.match(str(key.value)) and numeric(value):
                yield value, str(key.value)
    elif isinstance(syntax, (ast.Assign, ast.AnnAssign)):
        pairs = []
        for target in syntax.targets if isinstance(syntax, ast.Assign) else [syntax.target]:
            if isinstance(target, ast.Tuple) and isinstance(syntax.value, ast.Tuple) and len(target.elts) == len(syntax.value.elts):
                pairs += zip(target.elts, syntax.value.elts)
            else:
                pairs.append((target, syntax.value))
        for target, value in pairs:
            name = getattr(target, "attr", getattr(target, "id", ""))
            if isinstance(target, ast.Subscript) and isinstance(target.slice, ast.Constant):
                name = str(target.slice.value)
            if (NAMED.search(name) or ENVIRONMENT.match(name) or name == "HANG_LIMIT") and numeric(value):
                yield value, "%s =" % name
    elif isinstance(syntax, ast.BinOp) and isinstance(syntax.op, ast.Add):
        for one, other in ((syntax.left, syntax.right), (syntax.right, syntax.left)):
            if clock(one) and numeric(other):
                yield other, "a time to poll until"
    elif isinstance(syntax, ast.Compare):
        sides = [syntax.left, *syntax.comparators]
        for one, other in zip(sides, sides[1:]):
            for measured, bound in ((one, other), (other, one)):
                if isinstance(syntax.ops[0], (ast.Lt, ast.LtE, ast.Gt, ast.GtE)) and elapsed(measured) and numeric(bound):
                    yield bound, "a bound on a duration"
    elif isinstance(syntax, ast.For) and called(syntax.iter) == "range" and any(called(part) == "sleep" for part in ast.walk(syntax)):
        if any(numeric(argument) for argument in syntax.iter.args):
            yield syntax.iter, "a polling loop's rounds"
    if isinstance(syntax, (ast.List, ast.Tuple, ast.Call)):
        elements = syntax.args if isinstance(syntax, ast.Call) else syntax.elts
        words = [element.value if isinstance(element, ast.Constant) else None for element in elements]
        for at, element in enumerate(elements):
            if at and words[at - 1] == "--timeout" and numeric(element):
                yield element, "--timeout"
            if at > 1 and words[at - 2] == "wait" and isinstance(words[at - 1], str) and numeric(element):
                yield element, "long-run wait"
            if at and words[at - 1] == "sleep" and numeric(element) and float(words[at]) >= LIFETIME:
                yield element, "a child's lifetime"


def code_in(syntax):
    """The text of a string or f-string syntax with its placeholders made names, or None."""
    if isinstance(syntax, ast.Constant) and isinstance(syntax.value, str):
        return re.sub(r"%(\(\w+\))?[-#0+]*\d*(\.\d+)?[sdrif]", "_F_", syntax.value)
    if isinstance(syntax, ast.JoinedStr):
        return "".join(part.value if isinstance(part, ast.Constant) else
                       "HANG_LIMIT" if shared(part.value) else "_F_" for part in syntax.values)
    return None


def parsed(text):
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", SyntaxWarning)
        return ast.parse(text)


def read(source):
    """Every unmarked limit of one file's source, as (line, what it is)."""
    comments = {token.start[0] for token in tokenize.generate_tokens(io.StringIO(source).readline)
                if token.type == tokenize.COMMENT and MARK.search(token.string)}
    found = []

    def marked(first, last):
        return any(line in comments for line in range(first, last + 1))

    def look(tree, where, said, held):
        """The limits of a tree. where() gives a syntax's lines of the file, said() whether one of
        its own lines carries a mark, and held ends what is reported of a string's code."""
        inside = {id(part) for syntax in ast.walk(tree) if isinstance(syntax, ast.JoinedStr) for part in syntax.values}
        for syntax in ast.walk(tree):
            for value, what in limits(syntax):
                if not said(value) and not marked(*where(value)):
                    found.append((where(value)[0], what + held))
            text = None if id(syntax) in inside else code_in(syntax)
            if text is None or not NUMBER_TEXT.search(text):
                continue
            first, last = where(syntax)
            lines = text.split("\n")
            try:
                child = parsed(textwrap.dedent(text))
            except (SyntaxError, ValueError):
                for at, line in enumerate(lines):
                    slept = SHELL_SLEEP.search(line)
                    if (UNREAD.search(line) or slept and int(slept[1]) >= LIFETIME) and not MARK.search(line) \
                            and not said(syntax) and not marked(first, last):
                        found.append((min(first + at, last), "in a string that is not read as Python"))
                continue
            look(child, lambda part, first=first, last=last: (min(first + part.lineno - 1, last), last),
                 lambda part, lines=lines: any(MARK.search(line) for line in lines[part.lineno - 1:part.end_lineno]),
                 ", in a string")

    look(parsed(source), lambda syntax: (syntax.lineno, syntax.end_lineno), lambda syntax: False, "")
    return sorted(set(found))


def sources(root, directories=DIRECTORIES):
    """The Python files of the test directories below root. An entry that is not a regular file
    or a directory, a directory with a file's suffix, or a missing directory is an error."""
    found = []
    pending = [Path(root) / directory for directory in directories]
    while pending:
        directory = pending.pop()
        with os.scandir(directory) as entries:
            for entry in entries:
                path = Path(entry.path)
                mode = entry.stat(follow_symlinks=False).st_mode
                python = entry.name.lower().endswith(".py")
                if entry.name == "__pycache__" and stat.S_ISDIR(mode):
                    continue
                if stat.S_ISDIR(mode) and not python:
                    pending.append(path)
                elif stat.S_ISREG(mode):
                    if python and path.relative_to(root).as_posix() not in TOOLS:
                        found.append(path)
                else:
                    raise ValueError("%s is neither a regular file nor a directory the tests can be read from" % path)
    return sorted(found)


class HangLimits(unittest.TestCase):
    def test_every_limit_of_the_tests_is_shared_or_says_why_not(self):
        files = sources(ROOT)
        self.assertIn(Path(__file__).resolve(), files)
        selection = os.environ.get("NASHI_HANG_LIMIT_TEST_PATHS")
        if selection is not None:
            path = Path(selection)
            self.assertTrue(stat.S_ISREG(path.lstat().st_mode), f"{path} must be a regular file")
            changed = json.loads(path.read_text(encoding="utf-8"))
            self.assertIsInstance(changed, list)
            self.assertTrue(all(isinstance(path, str) and path for path in changed))
            selected = set(changed)
            self.assertEqual(len(changed), len(selected))
            files = [path for path in files if path.relative_to(ROOT).as_posix() in selected]
        found = ["%s:%d: %s" % (path.relative_to(ROOT), line, what)
                 for path in files for line, what in read(path.read_text(encoding="utf-8"))]
        self.assertEqual(found, [], "take HANG_LIMIT of harness/hang_limit.py, or say why the limit stays with `# limit: <why>`")

    def test_the_limit_is_at_least_900_seconds(self):
        self.assertGreaterEqual(HANG_LIMIT, 900)

    def test_each_form_of_a_numeric_limit_is_found(self):
        for source in (
                "run(a, timeout=60)", "run(a, timeout=other + 60)", "f(deadline=-1)", "child.wait(5)", "event.wait(timeout=5)",  # limit: cases of the finder
                "thread.join(5)", "future.result(2.5)", "sock.settimeout(3)", "signal.alarm(10)", "select.select(a, b, c, 5)",  # limit: cases of the finder
                "wait_for(ready, 30)", "self.wait_for(ready, 'x', seconds=30)", "self.read_within(fd, 30)",  # limit: cases of the finder
                "def reply(self, timeout=5): pass", "def wait_for(path, seconds=120): pass", "TIME_LIMIT = 30",  # limit: cases of the finder
                "end = time.monotonic() + 5", "end = 5 + time.time()", "self.assertLess(time.monotonic() - began, 5)",  # limit: cases of the finder
                "self.assertLess(self.elapsed, 30)", "ok = time.monotonic() - began < 5",  # limit: cases of the finder
                "for _ in range(500):\n    time.sleep(0.01)", "patch.object(m, 'COMMAND_TIMEOUT', 1)",  # limit: cases of the finder
                "run(['x', '--timeout', '90'])", "run([LONG_RUN, 'wait', 'name', '8'])", "run(['sleep', '60'])",  # limit: cases of the finder
                "time.sleep(30)", "CHILD = 'import time; time.sleep(60)'", "CHILD = 'sleep 30 &'",  # limit: cases of the finder
                "CHILD = 'run(a, timeout=4)'", "CHILD = f'end = time.monotonic() + 9; {x}'",  # limit: cases of the finder
                "CHILD = 'run(%r, timeout=4)' % a", "CHILD = 'if [ x ]; then timeout=4; fi'", "HANG_LIMIT = 5", "env = {'NASHI_AGENT_STEP_CAP_S': '5'}",  # limit: cases of the finder
                "env['NASHI_AGENT_STEP_CAP_S'] = '5'", "dict(env, NASHI_AGENT_STEP_CAP_S='5')",  # limit: cases of the finder
                "made.launch_allowance = 2.0", "one.launch_allowance, one.part = 2.0, 1",  # limit: cases of the finder
                "def check(case, cap='180'): pass", "self.check(case, cap='2')",  # limit: cases of the finder
                "env['NASHI_ORACLE_IDLE_SECONDS'] = '60'", "CHILD = 'f(\"%s\" % identifier)\\ntime.sleep(1000)'",  # limit: cases of the finder
                "run_it('wait', 'a', '30')", "run_it('start', 'k', 'sleep', '60')",  # limit: cases of the finder
                "CHILD = \"run(['-c', 'import time; time.sleep(60)'])\"",  # limit: cases of the finder
                """CHILD = "run(a, timeout='n' 'an')" """):  # limit: cases of the finder
            with self.subTest(source=source):
                self.assertNotEqual(read(source), [])

    def test_a_shared_or_marked_limit_and_what_is_no_limit_pass(self):
        for source in (
                "run(a, timeout=HANG_LIMIT)", "run(a, timeout=HANG_LIMIT + 60)", "run(a, timeout=24 * HANG_LIMIT)",  # limit: cases of the finder
                "run(['x', '--timeout', str(HANG_LIMIT)])", "def wait_for(path, seconds=HANG_LIMIT): pass",  # limit: cases of the finder
                "end = time.monotonic() + HANG_LIMIT", "CHILD = f'time.sleep({HANG_LIMIT})'",  # limit: cases of the finder
                "run(a, timeout=3)  # limit: provoked here", "run(a,\n    timeout=3)  # limit: provoked here",  # limit: cases of the finder
                "CHILD = 'time.sleep(30)  # limit: provoked here'", "'.'.join(names)", "os.path.join(a, 'b')",  # limit: cases of the finder
                "time.sleep(0.01)", "stamp = time.time() - 600", "row = dict(seconds=4)",  # limit: cases of the finder
                "for n in range(20):\n    make(n)"):  # limit: cases of the finder
            with self.subTest(source=source):
                self.assertEqual(read(source), [])

    def test_a_mark_without_its_words_is_no_mark(self):
        for source in ("run(a, timeout=3)  # limit:", "run(a, timeout=3)  # limit: slow", "run(a, timeout=3)  # why not",  # limit: cases of the finder
                       "run(a, timeout=3, x='# limit: in a string')"):  # limit: cases of the finder
            with self.subTest(source=source):
                self.assertEqual(read(source), [(1, "timeout=")])

    def test_only_regular_files_and_directories_are_read(self):
        with tempfile.TemporaryDirectory() as root:
            tests = Path(root) / "tests"
            (tests / ".hidden").mkdir(parents=True)
            (tests / ".hidden/a.PY").write_text("")
            (tests / "__pycache__").mkdir()
            (tests / "__pycache__/b.py").write_text("")
            self.assertEqual(sources(root, ["tests"]), [tests / ".hidden/a.PY"])
            with self.assertRaises(FileNotFoundError):
                sources(root, ["absent"])
            for make in (lambda path: path.symlink_to(tests / ".hidden/a.PY"), os.mkfifo, Path.mkdir):
                odd = tests / "odd.py"
                make(odd)
                with self.assertRaisesRegex(ValueError, "odd.py"):
                    sources(root, ["tests"])
                odd.rmdir() if odd.is_dir() and not odd.is_symlink() else odd.unlink()


if __name__ == "__main__":
    unittest.main()
