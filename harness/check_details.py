# SPDX-License-Identifier: Apache-2.0
"""Failure lines shared by the judges and check-signature (check-signature.md, version 1)."""
import re

CUT = "make check: ... earlier output omitted ..."
# Starts each line of what a failed case said (check-signature.md). No such line names a unit.
CASE_SAID = "case said: "
APP_SCENARIO_LIVE = "python3 harness/tests/test_oracle_app_scenario.py --live"
PRELAND_REPORT = "preland-lints: report version 2"
PRELAND_COMPLETE = "preland-lints: complete"
AREA = r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*"
HOLDOUT_NAMES_LINT = "harness/holdout-names-check"
HOLDOUT_REPORT_DIR = "conformance/holdout"
HOLDOUT_NAMES_CHANGE_REPORT = f"{HOLDOUT_REPORT_DIR}/.holdout-names-change.txt"
HOLDOUT_REPORT_PREFIX = ".holdout-names-landing-"
HOLDOUT_REPORT_SUFFIX = ".txt"
HOLDOUT_REPORT_PATH = (rf"{HOLDOUT_REPORT_DIR}/{re.escape(HOLDOUT_REPORT_PREFIX)}"
                       rf"[A-Za-z0-9_-]+{re.escape(HOLDOUT_REPORT_SUFFIX)}")
HOLDOUT_RATCHET = re.compile(
    rf"RATCHET a holdout probe of ({AREA}) that passed no longer passes"
    rf"(?:; report: ({HOLDOUT_REPORT_PATH}))?")
DIGEST = r"sha256:[0-9a-f]{64}"
AREA_FIELD = rf"({AREA}|{DIGEST})"
PROBE_AREA = re.compile(rf"({AREA})/")
REDACTED_PROBE = re.compile(rf"FAIL: {AREA_FIELD}/({DIGEST})$")
PROBE = re.compile(rf"(?:RATCHET (?:a holdout probe of )?|OVERFIT |GATE |FAIL |TRAP |NO_GOLDEN |REGRESSED )"
                   rf"({AREA}(?:/[A-Za-z0-9_]+)?)(?=[:\s]|$)")
AREA_FAILED = re.compile(rf"conform: {AREA_FIELD}: .*; FAILED$")
XCTEST = (
    re.compile(r"Test Case '([^']+)' failed\b"),
    re.compile(r".*?: error: ([\w.]+\.test\w+) : "),
)
CONFORM_SELFTEST = "tools/conform --selftest"
FUZZ_SELFTEST = "python3 -B -m unittest discover -s fuzz/minimize/tests"
UNITTEST = re.compile(r"(?:FAIL|ERROR): (\w+ \([\w.]+\))(?: \(.*\))?$")
SUITE_FAILURE = re.compile(r"check-suites: the suite (\w+) did not pass \(log .+\)$")
CHECKED_CASE = re.compile(r"check-suites: failed test case (.+)$")
CHECKED_SUITE = re.compile(r"check-suites: .*?the suite (\w+)")
# The Python tests of one Swift case (check-signature.md, "Python tests of testSwiftPMBuildCommand").
PYTHON_RUNNER = "Tests/NashiBuildTests/run_tests.py"
PYTHON_SWIFT_CASE = "NashiBuildTests.testSwiftPMBuildCommand"
SWIFT_CASE = re.compile(r"(?:\w+\.)*" + re.escape(PYTHON_SWIFT_CASE))
PYTHON_ID = re.compile(r"(\w+) \((test_\w+\.\w+\.\1)\)")
PYTHON_FAILED = "nashi-python-tests: failed "
PYTHON_COMPLETE = re.compile(r"nashi-python-tests: complete: ([1-9][0-9]*) failed, each named$")
PYTHON_ACCOUNT = f"check-suites: python tests account for {PYTHON_SWIFT_CASE}"
# The command that runs the suites, not the tool's own `--self-test`.
CHECK_SUITES = re.compile(r"conformance/ProbeKit/check-suites(?: [A-Za-z_]\w*)+")
CASES = [
    re.compile(r"FAIL regression ([A-Za-z][A-Za-z0-9_]*/[A-Za-z0-9_][A-Za-z0-9_.-]*)$"),
    UNITTEST,
    re.compile(r"(?:FAIL|ERROR): (.+)"),                    # Python unittest
    *XCTEST,
    CHECKED_CASE,
    CHECKED_SUITE,
]
LINTS = {"tools/check", "harness/adr-purpose", "tools/claudemd-check", "tools/lint-integrity", "tools/license-check", "tools/hook-test",
         "tools/readme-check", "harness/holdout-names-check", "tools/thirdparty-similarity"}


def lint_lines(command, preland):
    return preland or command == "tools/conform --optional-libraries" or command.split()[0] in LINTS or " --check" in command


def public_output(command, text, held, preland=False):
    """Keep a tool's command traces inside its block and sensitive fields out of the report."""
    lines = []
    lint = lint_lines(command, preland)
    raw = text.split("\n")
    for line in timeless_exceptions(raw) if lint else raw:
        if held and held.named(line):
            if not lint and (summary := AREA_FAILED.match(line)):
                lines.append(f"conform: {held.safe(summary[1])}: redacted; FAILED")
                continue
            for name in sorted(details(command, [line], preland)):
                field = held.safe(name)
                if not lint and field != name and (area := PROBE_AREA.match(name)):
                    field = held.safe(area[1]) + "/" + field
                lines.append(field if lint else "FAIL: " + field)
        else:
            lines.append(" " + line if line.startswith(("$ ", "make check:")) else line)
    return "\n".join(lines)


UNITTEST_BAR = "-" * 70
UNITTEST_CASE_BAR = "=" * 70
UNITTEST_PROGRESS = re.compile(r"[.FEsxu]+")  # verbosity 1 result characters
UNITTEST_TOTAL = re.compile(r"Ran \d+ tests? in \d+(?:\.\d+)?s")
UNITTEST_RESULT = re.compile(r"(?:OK|FAILED)(?: \(.*\))?")
SELF_TEST_FAILED = {"lint-integrity: the self-test failed", "license-check: the self-test failed"}


def without_unittest_chatter(lines):
    """Keep case headers but omit the unittest report around them."""
    named_case = False
    diagnostics = []
    traceback = False
    for index, line in enumerate(lines):
        if line == UNITTEST_CASE_BAR:
            following = lines[index + 1:index + 4]
            if following and UNITTEST.fullmatch(following[0]) and UNITTEST_BAR in following[1:]:
                traceback = True
                named_case = True
                diagnostics.append(following[0])
                continue
        if line == UNITTEST_BAR:
            if index + 1 < len(lines) and UNITTEST_TOTAL.fullmatch(lines[index + 1]):
                traceback = False
            continue
        if traceback:
            continue
        if (UNITTEST_PROGRESS.fullmatch(line) or UNITTEST_TOTAL.fullmatch(line)
                or UNITTEST_RESULT.fullmatch(line)):
            continue
        diagnostics.append(line)
    if named_case:
        diagnostics = [line for line in diagnostics if line not in SELF_TEST_FAILED]
    return diagnostics


TIMED = r"(\b(?:in|after|took) |\()\d+(?:\.\d+)?( ?(?:s|secs?|seconds?|ms|minutes?)\b)"
# A line that states how far a build is or how long something took differs from run to run.
PROGRESS = re.compile(
    r"\s*(?:\[\d+\s?/\s?\d+\]|\[[A-Z][A-Za-z-]*(?: [A-Za-z-]+)*(?: \d+\s/\s\d+)?\]\s*$|Building for (?:debugging|production)\.\.\.|Planning build\b|Build [^:]*complete!"
    r"|conform: \d+ parts? built and run\b|conform: \d+ probes are more than one build holds\b"
    r"|.*" + TIMED + ")")
TRACEBACK = "Traceback (most recent call last):"
TRACEBACK_CHAIN = {"During handling of the above exception, another exception occurred:",
                   "The above exception was the direct cause of the following exception:"}
# tools/build's last line counts the warnings of what this run compiled and names its log.
BUILD_SUMMARY = re.compile(r"tools/build: (?:ok|tests failed|build failed) \(")
# A compiler's or linker's line that says what is wrong, not only that a step failed.
DIAGNOSED = re.compile(r"(?:[^:\s][^:]*:\d+:\d+: (?:fatal )?error: |.*(?:undefined reference to|multiple definition of) )")


# What SwiftPM and the compiler print of a build, beside its errors (Swift 6.4, recorded in
# harness/tests/build-output/). Terminal escapes color and link the compiler's words.
ESCAPES = re.compile(r"\x1b(?:\[[0-9;]*m|\]8;;[^\x1b]*\x1b\\)")
# The notice of a build that waits for another ends without a newline.
WAITING = re.compile(r"^Another instance of SwiftPM .*?waiting until that process has finished execution\.\.\.")
PACKAGE_WARNING = re.compile(r"warning: '[^']+': ")
PACKAGE_WARNING_PATH = re.compile(r"\s+/")
BUILT = re.compile(r"Build [^:]*complete!")
COMPILER_WARNING = re.compile(r"(?:[^:\s][^:]*:\d+:\d+: (?:warning|note|remark): |\s*\d*\s*\||\[#\w+\]: <)")


def command_output(lines):
    """`lines` without what a Swift package's build said on the way to the command's own report.

    SwiftPM's package warnings go with the paths under them; the compiler's warnings go only from a
    build that succeeded, so the lines of a failed one stay."""
    kept = []
    listing = False
    for line in lines:
        line = WAITING.sub("", ESCAPES.sub("", line))
        if PACKAGE_WARNING.match(line):
            listing = True
        elif not (listing and PACKAGE_WARNING_PATH.match(line)):
            listing = False
            kept.append(line)
    built = max((index for index, line in enumerate(kept) if BUILT.match(line)), default=0)
    return [line for line in kept[:built] if not COMPILER_WARNING.match(line)] + kept[built:]


def timeless(line):
    """A line without the elapsed times it states."""
    return re.sub(TIMED, r"\1<n>\2", line)


def steady(line):
    """An error line without the directories, temporary names and ids of one run."""
    # How far up a relative path climbs depends on where the checkout is.
    line = re.sub(r"^(?:\.\./)+", "/", timeless(line.strip()))
    line = re.sub(r"(?<![\w.<>])/(?:[^\s/'\":()]+/)+", "<path>/", line)
    line = re.sub(r"\btmp[a-z0-9_]{8}\b", "tmp<id>", line)
    return re.sub(r"\b(?:0x[0-9a-f]{6,}|[0-9a-f]{12,}|[0-9a-f-]*\d{6,}[0-9a-f-]*)\b", "<id>", line)


def timeless_exceptions(lines):
    """`lines` with no elapsed time on the exception's line of any Python traceback."""
    result = []
    inside = False
    for line in lines:
        if line == TRACEBACK:
            inside = True
        elif inside and line and not line[0].isspace():
            inside = False
            line = timeless(line)
        result.append(line)
    return result


def without_tracebacks(lines):
    """Keep only the exception's line of each Python traceback, or of each chain of them."""
    kept = []
    inside = False
    exception = None
    for line in timeless_exceptions(lines):
        if line == TRACEBACK:
            inside = True
        elif inside:
            if line and not line[0].isspace():
                inside = False
                exception = len(kept)
                kept.append(line)
        elif line in TRACEBACK_CHAIN:
            if exception is not None:
                del kept[exception]
                exception = None
        else:
            kept.append(line)
    return kept


def last_exception(lines):
    """The exception's line of the last Python traceback, or None."""
    if TRACEBACK not in lines:
        return None
    after = lines[len(lines) - lines[::-1].index(TRACEBACK):]
    return next((line.strip() for line in after if line and not line[0].isspace()), None)


def without_case_said(lines):
    return [line for line in lines if not line.startswith(CASE_SAID)]


def error_line(lines):
    """The line that stands for a failure that names no test, probe or area, or None."""
    lines = without_case_said(lines)
    lines = [line for line in without_unittest_chatter(command_output(lines)) if not BUILD_SUMMARY.match(line)]
    # Output after the last traceback does not replace its exception.
    if exception := last_exception(lines):
        return exception
    if found := [line.strip() for line in lines if DIAGNOSED.match(line.strip())]:
        # Parallel compiles report in any order. tools/build lists every error first, by its path
        # in the checkout; the log's tail repeats only some, by their absolute paths.
        return min([line for line in found if not line.startswith("/")] or found, key=steady)
    for line in reversed(lines):
        if (line.strip() and not PROGRESS.match(line)
                # Source excerpts, commands, warnings, the runner's notes and the judges' markers.
                and not re.match(r"\s*\d*\s*\||\s*(?:\$ |make check:)|harness/limited: |[^:\s][^:]*:\d+:\d+: (?:warning|note): ",
                                 line)):
            return line.strip()


# What a failed run of the live scenario judge says it failed on: the step and its action, or the
# check of the recording, without the coordinates or paths that change from run to run. A failure
# of another kind than the one its owner answered is then no repeat of it.
SCENARIO_STEP = re.compile(r"Step ([\w-]+): ([a-z][a-z ]*?)(?: at |[:(]|$)")
SCENARIO_RECORDING = re.compile(r"(first-app-trees: |Invalid live first-app trees)(?: at \S+)?:? ?(.*)")


def scenario_details(lines):
    found = set()
    for line in lines:
        if match := SCENARIO_STEP.match(line):
            found.add("Step %s: %s" % (match[1], match[2].strip()))
        elif match := SCENARIO_RECORDING.match(line):
            found.add((match[1].rstrip(": ") + ": " + re.sub(r"/\S+", "<path>", match[2]))[:200])
    return found


# The other live oracle judges: what their own tool lines, a daemon error and a failed assertion
# say, without the paths, request ids and hashes that change from run to run.
ORACLE_LIVE = re.compile(r"python3 harness/tests/test_oracle_\w+\.py --live$")
ORACLE_LIVE_LINE = re.compile(r'(?:"error": "(.*)",?|(AssertionError: .*)|([a-z][\w-]*(?: [a-z][\w-]*)?: .*))$')
ORACLE_LIVE_QUIET = ("oracle-request: ", "make check: ")


def oracle_live_details(lines):
    found = set()
    for line in lines:
        match = ORACLE_LIVE_LINE.fullmatch(line.strip())
        if not match or line.strip().startswith(ORACLE_LIVE_QUIET) or re.search(r": PASS\b", line):
            continue
        text = "error: " + match[1] if match[1] is not None else match[2] or match[3]
        text = re.sub(r"/\S+", "<path>", text)
        found.add(re.sub(r"\b(?:[0-9a-f]{12,}|[0-9a-f-]*\d{6,}[0-9a-f-]*)\b", "<id>", text)[:200])
    return found


def details(command, lines, preland):
    lines = without_case_said(lines)
    if command == APP_SCENARIO_LIVE:
        return scenario_details(lines)
    if ORACLE_LIVE.match(command):
        return oracle_live_details(lines)
    if lint_lines(command, preland):
        return {(case[1] if (case := UNITTEST.fullmatch(line)) else line.strip())
                for line in without_tracebacks(without_unittest_chatter(command_output(lines)))
                if line.strip() and not PROGRESS.match(line)
                and not (command == "tools/api-docs-check --check"
                         and line.startswith(("api-docs-check: main: ", "api-docs-check: later than oracle: ")))
                and not line.startswith(("thirdparty-similarity: code of another project belongs in ",
                                         "harness/limited: "))
                and not re.match(r"(?:hook-test: \d+ cases, \d+ failures$|holdout-names-check: \d+ of the \d+ files )", line)}
    if CHECK_SUITES.fullmatch(command) and PYTHON_ACCOUNT in lines:
        # check-suites listed every case; the log it shows also names the Swift case they explain.
        lines = [line for line in lines if line.startswith("check-suites: ")]
    names = set()
    areas = set()
    covered = set()
    suites = set()
    named_suites = set()
    for line in lines:
        if match := REDACTED_PROBE.match(line):
            covered.add(match[1])
            names.add(match[2])
            continue
        if command == "tools/conform --target-areas" and line.startswith("conform: conformance/TARGET_AREAS.txt"):
            # Only diagnostics identify failures. The command also lists all current areas.
            problem = line.split(".txt", 1)[1].split(", which ", 1)[0]
            names.update(re.findall(AREA, problem) or [line])
            continue
        for pattern in (PROBE, *CASES):
            if match := pattern.match(line):
                (suites if pattern is CHECKED_SUITE else names).add(match[1])
                if (pattern is CHECKED_CASE or pattern in XCTEST) and " (" not in match[1]:
                    named_suites.add(match[1].split(".")[-2:][0])
                break
        if match := AREA_FAILED.match(line):
            areas.add(match[1])
    # A suite with a named failed case adds nothing to that case.
    names |= suites - named_suites
    # A summary of a failed area adds nothing to the probes it already named.
    covered.update("/".join(name.split("/")[:2]) for name in names)
    return names | (areas - covered)


def probe_build_line(command, line):
    return command.startswith(("tools/conform --changed", "tools/conform --smoke")) and line.startswith(
        ("conform: time:", "conform: part-build:"))


def successful_probe_output(command, text):
    """Keep the complete probe build table and the ordinary tail."""
    text = text.rstrip("\n")
    cut = max(0, len(text) - 3000)
    start = text.rfind("\n", 0, cut) + 1
    end = text.find("\n", cut)
    if probe_build_line(command, text[start:end if end >= 0 else None]):
        cut = start
    head = (line for line in text[:cut].split("\n") if probe_build_line(command, line))
    return "".join(line + "\n" for line in head) + text[cut:]


def failed_output(command, text, held):
    """Keep complete failure lines before the tail (harness/check-signature.md, version 1)."""
    # What the failed cases said has its own limit and takes nothing from that of the other output.
    said = [line for line in text.split("\n")
            if line.startswith(CASE_SAID) and not (held and held.named(line))]
    text = "\n".join(without_case_said(text.split("\n")))
    shown = shortened_output(command, text, held)
    if not said:
        return shown
    lines = shown.split("\n")
    named = [at for at, line in enumerate(lines) if line.startswith("check-suites: ")]
    at = named[-1] + 1 if named else len(lines)
    return "\n".join(lines[:at] + said + lines[at:])


def shortened_output(command, text, held):
    if command != APP_SCENARIO_LIVE:
        # Before truncation can part a package warning's paths from it.
        text = "\n".join(command_output(text.split("\n")))
    if lint_lines(command, False):
        # Normalize the transcript before redaction or truncation splits it.
        text = "\n".join(without_unittest_chatter(text.split("\n")))
    text = public_output(command, text, held).rstrip("\n")
    # The scenario runner has already shortened the Xcode output. Its
    # preceding app diagnostics may be longer than the ordinary tail limit.
    if command == APP_SCENARIO_LIVE:
        return text
    cut = len(text) - 20000
    if cut <= 0:
        return text

    start = text.rfind("\n", 0, cut) + 1
    end = text.find("\n", cut)
    boundary = text[start:end if end >= 0 else None]
    # Never split a failure or let a fragment look like a new diagnostic.
    whole = start == cut or probe_build_line(command, boundary) or details(command, [boundary], False)
    head = text[:start if whole else start + len(boundary) + 1].split("\n")
    prefix = kept_lines(command, text.split("\n"), head)
    return "".join(line + "\n" for line in prefix) + CUT + ("\n" + text[start:] if whole else " " + text[cut:])


def kept_lines(command, lines, head):
    """What of `head`, the part of `lines` that is cut off, the units still need."""
    if lint_lines(command, False):
        said = set(without_tracebacks(lines))
        prefix = [line for line in head if line in said and details(command, [line], False)]
        # The tail's frames are no units only below their traceback's header.
        if TRACEBACK in head and all(not line or line[0].isspace()
                                     for line in head[len(head) - head[::-1].index(TRACEBACK):]):
            prefix.append(TRACEBACK)
        return prefix
    chosen = None if details(command, lines, False) else error_line(lines)
    traced = chosen is not None and chosen == last_exception(lines)
    prefix = []
    for line in head:
        if probe_build_line(command, line) or details(command, [line], False) or line == PYTHON_ACCOUNT or (traced and line == TRACEBACK):
            prefix.append(line)
        elif line.strip() == chosen:
            prefix.append(line)
            chosen = None
    return prefix
