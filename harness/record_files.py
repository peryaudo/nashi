#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The record files, the one list of them, and the check that nothing built or judged reads one
(harness/land-result.md, "A passed check kept through a conflict in record files"; ADR-0340).

A conflict in these files alone does not undo a landing's passed `make check`, so no build, unit
test, probe or `tools/conform` may read one. `harness/record_files.py --check` looks for their names
in the text of everything these read, outside comments, and in the targets of the symbolic links
there.
"""
import io
import os
import re
import stat
import subprocess
import sys
import tokenize

FILES = ("DECISIONS.md", "THIRD_PARTY_NOTICES.md", "NOTICE")
DIRECTORY = "docs/"
# Known gaps are read by the overfit rule (ADR-0339).
NOT_RECORDS = ("docs/known-gaps/", "docs/known-gaps.md")

# What builds, unit tests, probes and tools/conform read: these trees and files of the repository.
# Of harness/ these are what they import or run; test_record_files.py holds the imports.
READERS = re.compile(
    r"(?:Sources|Tests|ThirdParty|toolchain|conformance/probes|conformance/ProbeKit|conformance/verification"
    r"|oracle/OracleHost|fuzz|tools/comparator|tools/api-usage|tools/swift-decls|tools/jpeg-flow|apps)/"
    r"|(?:Package\.(?:swift|resolved)|Makefile|nashi|nashi_notifications\.py|dev"
    r"|tools/(?:build|build-harfbuzz|gen-registry|conform|app-scenario)"
    r"|harness/(?:env\.sh|limited|oracle-request|(?:aac_library|build_kind|build_units|case_said|check_details|check_events|check_worker|checkout_env|compiler_threads|first_build"
    r"|flaky_observations|flaky_tests|hang_limit|holdout_names|optional_libraries|relocation|replay_cases|scenario_assets|target_modules|xcodegen_project)\.py))\Z")
# The named exceptions, each a mention by which no build, test or judgment depends on the file's text.
ALLOWED = {
    # `tools/conform --retract`, which no check runs, asks DECISIONS.md whether the decision that
    # allows a retraction is recorded (ADR-0342).
    ("tools/comparator/retract.py", "DECISIONS.md"),
    # A rule of where a comment's source may be found, and its test text: no memo is opened.
    ("tools/swift-decls/Sources/SwiftDeclsCore/Declarations.swift", "docs/spec/"),
    ("tools/swift-decls/Tests/SwiftDeclsTests.swift", "docs/spec"),
    ("tools/swift-decls/Tests/SwiftDeclsTests.swift", "docs/spec/Combine/Sink.md"),
    # The default output of the API usage tally, which its check reads (tools/check, API_USAGE).
    ("tools/api-usage/Sources/ApiUsageCore/Command.swift", "docs/api-usage.md"),
    # The fuzzers' minimizer leaves the directory out of the tree it copies.
    ("fuzz/minimize/fuzzlib.py", "docs/"),
    # A test of the minimizer commits a file of this name in a tree of its own.
    ("fuzz/minimize/tests/test_fuzz.py", "docs/spec/Model/Area.md"),
    # A domain name, and relative URLs that no file system is asked about.
    ("ThirdParty/effective-tld-names/EffectiveTLDNames.swift", "docs/"),
    ("conformance/probes/UIKit/UIApplication/can_open_relative_path.swift", "docs/readme.txt"),
    ("conformance/probes/UIKit/UIApplication/open_relative_path.swift", "docs/readme.txt"),
}
# Report generators that no build, unit test or probe runs, and tests of the comparator that write
# files of these names into trees of their own.
NOT_READERS = re.compile(r"tools/api-usage/(?:report|first-app)\Z|tools/(?:comparator|api-usage/Tests)/test_[\w-]+\.py\Z")
# Documents, which say the names and read nothing.
PROSE = re.compile(r"\.(?:md|txt|tsv)\Z|(?:^|/)(?:LICENSE|NOTICE|COPYING)[^/]*\Z")

NAME = re.compile(
    r"(?<![\w.-])(?P<path>docs(?=/)/[\w./-]*|(?<=/)docs(?![\w.-])|DECISIONS\.md|THIRD_PARTY_NOTICES\.md"
    r"|NOTICE(?![\w.-]))"
    r"""|(?P<part>["']docs["'])(?!\s*,\s*["']known-gaps)""")
# A string, or a comment to take out of a line of a C-like or of a shell-like file.
C_LIKE = re.compile(r"\.(?:swift|c|h|m|mm|cc|cpp|hh|hpp|hxx|inc|metal|modulemap)\Z")
C_PARTS = re.compile(r"""(\"""(?s:.*?)\"""|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*')|//[^\n]*|/\*(?s:.*?)(?:\*/|\Z)""")
HASH_LIKE = re.compile(r"(?:\.(?:sh|yml|yaml|cmake)|(?:^|/)Makefile)\Z")
HASH_PARTS = re.compile(r"""("(?:\\.|[^"\\])*"|'[^']*')|(?<!\S)#.*""")


def is_record(path):
    if path in FILES:
        return True
    return path.startswith(DIRECTORY) and not path.startswith(NOT_RECORDS)


def is_gap(path):
    return path == "docs/known-gaps.md" or path.startswith("docs/known-gaps/")


def is_test(path):
    return bool(re.match(r"(?:Tests/|Sources/(?:[^/]+/)*Tests/|harness/tests/).+", path))


def keeps_after_conflict(path):
    return is_record(path) or is_gap(path) or (is_test(path) and path not in LIVE_JUDGES)


def resolution_readers(root, paths):
    """References to resolution paths from product, probe and judge inputs.

    The test build and the overfit rule are intentional readers, covered by
    the checks run after the rebase.
    """
    prefixes = set(paths)
    prefixes.update(parent for path in paths for parent in path_parents(path)
                    if "/" in parent and (is_test(parent + "/x") or is_gap(parent + "/x")))
    roots = {os.fsencode(path.split("/", 1)[0]) for path in prefixes}
    # Paths may be spelled as one argument or joined from quoted components.
    join = r"""(?:/|["']\s*(?:/|,|\+)\s*["'])"""
    names = re.compile(r"(?<![\w.-])(?:" + "|".join(join.join(map(re.escape, path.split("/")))
                       for path in sorted(prefixes, key=lambda path: (-len(path), path)))
                       + r")(?=/?(?:[^\w./-]|$))")
    listed = subprocess.run(["git", "-C", root, "ls-files", "-z", "--stage", "--",
                             "Sources/", "ThirdParty/", "toolchain/", "conformance/probes/",
                             "conformance/ProbeKit/", "conformance/verification/", "oracle/OracleHost/",
                             "fuzz/", "apps/", "harness/", "tools/", ".claude/", "Package.swift",
                             "Package.resolved", "Makefile", "nashi", "nashi_notifications.py", "dev"],
                            check=True, capture_output=True).stdout.split(b"\0")[:-1]
    for entry in listed:
        meta, raw = entry.split(b"\t", 1)
        mode, _, stage = meta.split()
        path = os.fsdecode(raw)
        if stage != b"0":
            raise ValueError(f"unmerged reader input {path}")
        if ((is_test(path) and path not in LIVE_JUDGES) or is_gap(path)
                or PROSE.search(path) or NOT_READERS.match(path)):
            continue
        if not (READERS.match(path) or path.startswith(("harness/", "tools/", ".claude/"))):
            continue
        if path == "harness/record_files.py" or path.startswith(("tools/api-usage/Tests/",
                                                                 "oracle/OracleHost/pytests/")):
            continue
        full = os.path.join(root, path)
        if mode == b"160000":
            continue
        if mode == b"120000":
            target = os.path.relpath(os.path.realpath(full), os.path.realpath(root))
            if any(name == target or name.startswith(target + "/") for name in paths):
                yield f"{path}: links to {target}"
            continue
        # Check the file-system entry before opening it, including a FIFO
        # that has replaced a tracked regular file.
        if not stat.S_ISREG(os.lstat(full).st_mode):
            raise ValueError(f"{path} is not a regular reader input")
        with open(full, "rb") as stream:
            data = stream.read()
        if b"\0" in data or not any(root in data for root in roots):
            continue
        for number, line in code_lines(path, data):
            for match in names.finditer(line):
                name = re.sub(join, "/", match[0])
                self_test_command = path == "tools/check" and re.search(
                    r"python3 (?:-B )?" + re.escape(name) + r"""(?=[ '"]|$)""", line)
                if not self_test_command and (path, name) not in RESOLUTION_READERS_ALLOWED:
                    yield f"{path}:{number}: names {name}"


LIVE_JUDGES = {
    "harness/tests/minimal_scenario.py",
    "harness/tests/test_oracle_app_tree.py",
    "harness/tests/test_oracle_app_launch.py",
    "harness/tests/test_oracle_app_scenario.py",
}

# These readers are covered directly by the reduced check or print a reference.
RESOLUTION_READERS_ALLOWED = {
    ("Package.swift", "Sources/Foundation/Bridge/Tests"),
    ("Package.swift", "Sources/ObjCRuntime/Tests"),
    ("Package.swift", "Sources/UIKit/SystemIcons/Tests"),
    ("Package.swift", "Sources/UIKit/Tests"),
    ("tools/build", "Sources/UIKit/Tests"),
    ("tools/build", "Tests/NashiBuildTests/run_tests.py"),
    ("tools/build", "Tests/NashiBuildTests"),
    ("harness/flaky", "Tests/NashiBuildTests"),
    # Failure attribution uses paths as change keys or as sample diagnostics.
    ("harness/early_check.py", "Tests/NashiBuildTests"),
    ("harness/early_check.py", "harness/tests/test_hang_limits.py"),
    ("harness/early_check.py", "harness/tests/test_record_files.py"),
    ("harness/flaky", "Tests/NashiRuntimeTests"),
    ("conformance/ProbeKit/check-suites", "Tests/NashiRuntimeTests/NashiBuildTests.swift"),
    # Whole self-test commands and the scheduling list for those commands.
    ("harness/check_worker.py", "harness/tests/test_hang_limits.py"),
    ("harness/preland_tests.py", "harness/tests/test_dispatch.py"),
    ("harness/preland_tests.py", "harness/tests/test_flaky_loop.py"),
    ("tools/hook-test", "Tests/NashiBuildTests"),
    ("tools/check", "Tests/NashiBuildTests"),
    ("tools/appends-merge", "Tests/NashiBuildTests/test_build.py"),
    ("tools/appends-merge", "Tests/NashiBuildTests/test_live_session.py"),
    ("tools/appends-merge", "harness/tests/test_dispatch.py"),
    ("harness/dispatch_watch.py", "harness/tests"),
    ("tools/lint-integrity", "harness/tests"),
    ("tools/comparator/judge.py", "docs/known-gaps"),
    ("tools/comparator/probe-repairs.py", "docs/known-gaps"),
    ("harness/findings-holdout", "docs/known-gaps"),
    ("harness/flows/fix.py", "docs/known-gaps"),
    ("harness/run-flow", "docs/known-gaps"),
    ("harness/check_details.py", "Tests/NashiBuildTests/run_tests.py"),
    ("tools/check", "Tests/NashiBuildTests/run_tests.py"),
    ("tools/check", "harness/tests"),
    ("tools/clone-apps", "docs/known-gaps.md"),
    ("tools/comparator/judge.py", "docs/known-gaps.md"),
    ("tools/api-usage/Sources/ApiUsageCore/Report.swift", "docs/known-gaps.md"),
}


def path_parents(path):
    parent = os.path.dirname(path)
    while parent:
        yield parent
        parent = os.path.dirname(parent)


def code_lines(path, data):
    """(number, text) of the lines, without their comments."""
    if path.endswith(".py") or data.startswith(b"#!/usr/bin/env python3"):
        try:
            tokens = list(tokenize.tokenize(io.BytesIO(data).readline))
        except (tokenize.TokenError, SyntaxError):
            tokens = None
        if tokens is not None:
            kept, previous = {}, tokenize.NEWLINE
            for token in tokens:
                # A string that is a whole statement is a docstring.
                docstring = token.type == tokenize.STRING and previous in (
                    tokenize.NEWLINE, tokenize.NL, tokenize.INDENT, tokenize.DEDENT, tokenize.ENCODING)
                if token.type not in (tokenize.COMMENT, tokenize.ENCODING) and not docstring:
                    kept.setdefault(token.start[0], []).append(token.string)
                if token.type != tokenize.COMMENT:
                    previous = token.type
            return [(number, " ".join(strings)) for number, strings in sorted(kept.items())]
    parts = C_PARTS if C_LIKE.search(path) else None
    if HASH_LIKE.search(path) or re.match(rb"#!.*\b(?:ba)?sh\b", data):
        parts = HASH_PARTS
    text = data.decode("utf-8", "replace")
    if parts is not None:
        # A comment goes and its line ends stay, so that the numbers stay.
        text = parts.sub(lambda match: match[1] or "\n" * match[0].count("\n"), text)
    return list(enumerate(text.split("\n"), 1))


def from_the_root(before):
    """Whether a name that follows `before` is looked up in the root: nothing but `./` and `../` leads
    to it there, or a root held in a variable, as in `$root/`, `{root}/`, `\\(root)/`, `+ "/` or `%s/`."""
    path = re.search(r"[\w./-]*\Z", before)[0]
    # The first part of the path is then the variable's name, or the letter of the conversion.
    if re.search(r"(?:\$|%(?:\([^()]*\))?[-#0+]*\d*)\Z", before[:len(before) - len(path)]):
        path = path[len(path.split("/")[0]):]
    return not path or all(part in ("", ".", "..") for part in os.path.normpath(path).split("/"))


def mentions(text):
    """The record paths a line of code names."""
    for match in NAME.finditer(text):
        if match["part"]:
            yield DIRECTORY
        elif not from_the_root(text[:match.start()]):
            continue
        elif match["path"] == "docs":
            yield DIRECTORY
        elif match["path"].startswith(DIRECTORY):
            path = match["path"].rstrip(".")
            # "docs/known-gaps" alone is the directory that is no record.
            if is_record(path) and path + "/" not in NOT_RECORDS:
                yield path
        else:
            yield match["path"]


def readers(root):
    """Every mention of a record file in what is built or judged, as "path:line: names <file>"."""
    listed = subprocess.run(["git", "-C", root, "ls-files", "-z", "--stage"], check=True,
                            capture_output=True).stdout.split(b"\0")[:-1]
    found = []
    for entry in listed:
        meta, _, raw = entry.partition(b"\t")
        path = os.fsdecode(raw)
        mode = meta.split()[0]
        if not READERS.match(path) or NOT_READERS.match(path) or mode == b"160000":
            continue
        full = os.path.join(root, path)
        if mode == b"120000":
            target = os.path.relpath(os.path.realpath(full), os.path.realpath(root))
            if is_record(target) or is_record(target + "/"):
                found.append(f"{path}: links to {target}")
            continue
        if PROSE.search(path):
            continue
        with open(full, "rb") as stream:
            data = stream.read()
        if b"\0" in data or not any(word in data for word in (b"docs", b"DECISIONS", b"NOTICE")):
            continue
        for number, text in code_lines(path, data):
            for name in mentions(text):
                if (path, name) not in ALLOWED:
                    found.append(f"{path}:{number}: names {name}")
    return found


def main():
    if sys.argv[1:] != ["--check"]:
        sys.exit("usage: harness/record_files.py --check")
    root = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
    try:
        found = readers(root)
    except (OSError, subprocess.CalledProcessError) as error:
        print(f"record-files: cannot look for readers: {error}", file=sys.stderr)
        return 3
    for line in found:
        print(f"record-files: {line}, a record file (harness/record_files.py)")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
