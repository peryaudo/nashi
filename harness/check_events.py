# SPDX-License-Identifier: Apache-2.0
"""Version 1 live case records (land-result.md, "Checks ended for an item fault")."""
import json
import os
import runpy
import stat
import sys
import traceback
import unittest

CHANNEL = "NASHI_CHECK_CASE_EVENTS"
TREE = "NASHI_CHECK_CASE_TREE"
RECORD_LIMIT = 8192
SUITE_RECORD_LIMIT = 1024 * 1024
WRAPPED_SCRIPT = None


def send(kind, case, diagnostic="", *, tree):
    if os.environ.get(TREE) != os.path.realpath(tree) or not (path := os.environ.get(CHANNEL)):
        return
    standalone = kind == "python"

    def encode(text):
        return (json.dumps(dict(version=1, kind=kind, case=case, diagnostic=text),
                           ensure_ascii=standalone) + "\n").encode("utf-8", "backslashreplace")

    limit = RECORD_LIMIT if standalone else SUITE_RECORD_LIMIT
    diagnostic = diagnostic.replace("\0", r"\0")
    record = encode(diagnostic)
    if len(record) > limit:
        if not standalone:
            raise ValueError("live build test case record exceeds its size limit")
        # Preserve the failure header and as much of the diagnostic tail as
        # fits. Keep whole lines so downstream redaction can see full names.
        header, _, tail = diagnostic.partition("\n")
        prefix = header + "\n[earlier diagnostic omitted]\n"
        remaining = RECORD_LIMIT - len(encode(prefix))
        if remaining < 0:
            prefix = "[diagnostic omitted]\n"
            remaining = RECORD_LIMIT - len(encode(prefix))
        if remaining < 0:
            raise ValueError("live check case identifier exceeds its size limit")
        kept = []
        for line in reversed(tail.splitlines(keepends=True)):
            size = len(json.dumps(line)) - 2
            if size > remaining:
                if kept:
                    break
                continue
            kept.append(line)
            remaining -= size
        record = encode(prefix + "".join(reversed(kept)))
    with open(path, "ab", buffering=0,
              opener=lambda name, flags: os.open(name, (flags & ~os.O_CREAT) | os.O_NOFOLLOW | os.O_NONBLOCK)) as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise ValueError("live check case channel is not a regular file")
        if stream.write(record) != len(record):
            raise OSError("short write to the live check case channel")


def unique(pairs):
    value = dict(pairs)
    if len(value) != len(pairs):
        raise ValueError("duplicate live check case record field")
    return value


def records(stream, complete=False):
    while True:
        position = stream.tell()
        line = stream.readline(SUITE_RECORD_LIMIT + 1)
        if not line:
            return
        if len(line) > SUITE_RECORD_LIMIT:
            raise ValueError("live check case record exceeds its size limit")
        if not line.endswith(b"\n"):
            if complete:
                raise ValueError("incomplete live check case record")
            stream.seek(position)
            return
        row = json.loads(line, object_pairs_hook=unique)
        if (not isinstance(row, dict) or set(row) != {"version", "kind", "case", "diagnostic"}
                or type(row["version"]) is not int or row["version"] != 1
                or row["kind"] not in ("python", "build-python", "swift")
                or row["kind"] == "python" and len(line) > RECORD_LIMIT
                or any(not isinstance(row[key], str) or "\0" in row[key] for key in ("case", "diagnostic"))
                or len(row["case"].splitlines()) != 1):
            raise ValueError("invalid live check case record")
        yield row


def run_script(argv):
    """Run a standalone unittest script under its original main name and report definitive failures."""
    global WRAPPED_SCRIPT
    tree = os.getcwd()
    script = os.path.realpath(argv[0])
    if os.path.commonpath([tree, script]) != tree or not os.path.isfile(script):
        raise ValueError("live test script must be a regular file within its checkout")
    WRAPPED_SCRIPT = script

    active = None
    run_suite = unittest.TestSuite.run

    def run(suite, result, *args, **kwargs):
        nonlocal active
        outer = active is None
        if outer:
            active = result
        try:
            return run_suite(suite, result, *args, **kwargs)
        finally:
            if outer:
                active = None

    def report(result, test, kind, error=None):
        if result is active and isinstance(test, unittest.TestCase) and type(test).__module__ != "unittest.loader":
            trace = "".join(traceback.format_exception(*error)) if error else ""
            send("python", str(test), f"{kind}: {test}\n{trace}", tree=tree)

    def report_after(method, kind):
        def wrapped(result, test, *args):
            method(result, test, *args)
            report(result, test, kind, *args)
        return wrapped

    unittest.TestSuite.run = run
    for name, kind in (("addError", "ERROR"), ("addFailure", "FAIL"),
                       ("addUnexpectedSuccess", "UNEXPECTED SUCCESS")):
        setattr(unittest.TestResult, name, report_after(getattr(unittest.TestResult, name), kind))
    add_subtest = unittest.TestResult.addSubTest

    def subtest(result, test, subtest, error):
        add_subtest(result, test, subtest, error)
        if error is not None:
            report(result, test, "FAIL" if issubclass(error[0], test.failureException) else "ERROR", error)

    unittest.TestResult.addSubTest = subtest
    # Preserve Python's script invocation convention for local imports.
    sys.argv = argv
    sys.path[0] = os.path.dirname(script)
    runpy.run_path(script, run_name="__main__")


if __name__ == "__main__":
    sys.modules["check_events"] = sys.modules[__name__]
    run_script(sys.argv[1:])
