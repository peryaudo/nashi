# SPDX-License-Identifier: Apache-2.0
"""Failure lines shared by the judges and check-signature (check-signature.md, version 1)."""
import re

CUT = "make check: ... earlier output omitted ..."
AREA = r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*"
PROBE = re.compile(rf"(?:RATCHET (?:a holdout probe of )?|OVERFIT |GATE |FAIL |TRAP |NO_GOLDEN |REGRESSED )"
                   rf"({AREA}(?:/[A-Za-z0-9_]+)?)(?=[:\s]|$)")
AREA_FAILED = re.compile(rf"conform: ({AREA}): .*; FAILED$")
XCTEST = (
    re.compile(r"Test Case '([^']+)' failed\b"),
    re.compile(r".*?: error: ([\w.]+\.test\w+) : "),
)
CASES = [
    re.compile(r"FAIL regression ([A-Za-z][A-Za-z0-9_]*/[A-Za-z0-9_][A-Za-z0-9_.-]*)$"),
    re.compile(r"(?:FAIL|ERROR): (.+)"),                    # Python unittest
    *XCTEST,
    re.compile(r"check-suites: failed test case (.+)$"),
    re.compile(r"check-suites: .*?the suite (\w+)"),
]
LINTS = {"tools/claudemd-check", "tools/lint-integrity", "tools/license-check", "tools/hook-test",
         "tools/readme-check", "harness/holdout-names-check", "tools/thirdparty-similarity"}


def lint_lines(command, preland):
    return preland or command.split()[0] in LINTS or " --check" in command


def public_output(command, text, held, preland=False):
    """Keep a tool's command traces inside its block and sensitive fields out of the report."""
    lines = []
    for line in text.split("\n"):
        if held and held.named(line):
            prefix = "" if lint_lines(command, preland) else "FAIL: "
            for name in sorted(details(command, [line], preland)):
                lines.append(prefix + held.safe(name))
        else:
            lines.append(" " + line if line.startswith(("$ ", "make check:")) else line)
    return "\n".join(lines)


def details(command, lines, preland):
    if lint_lines(command, preland):
        return {line.strip() for line in lines if line.strip()
                and not line.startswith(("thirdparty-similarity: code of another project belongs in ",
                                         "harness/limited: "))
                and not re.match(r"(?:hook-test: \d+ cases, \d+ failures$|holdout-names-check: \d+ of the \d+ files )", line)}
    names = set()
    areas = set()
    for line in lines:
        if command == "tools/conform --target-areas" and line.startswith("conform: conformance/TARGET_AREAS.txt"):
            # Only diagnostics identify failures. The command also lists all current areas.
            problem = line.split(".txt", 1)[1].split(", which ", 1)[0]
            names.update(re.findall(AREA, problem) or [line])
            continue
        for pattern in (PROBE, *CASES):
            if match := pattern.match(line):
                names.add(match[1])
                break
        if match := AREA_FAILED.match(line):
            areas.add(match[1])
    # A summary of a failed area adds nothing to the probes it already named.
    return names | (areas - {"/".join(name.split("/")[:2]) for name in names})
