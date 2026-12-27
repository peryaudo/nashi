# SPDX-License-Identifier: Apache-2.0
"""What the failed unit test cases of a build log said (check-signature.md, "What a failed case said")."""
import re

from check_details import (CASE_SAID, ESCAPES, PYTHON_ID, SWIFT_CASE, UNITTEST_BAR, UNITTEST_CASE_BAR,
                           UNITTEST_TOTAL, XCTEST)

CASE_LINES = 40
ALL_LINES = 400
LINE_CHARS = 4000
HEADER = re.compile(r"(?:FAIL|ERROR): (\w+ \([\w.]+\))")
ERROR_LINE = XCTEST[1]
ENDS_ERROR = ("Test Case '", "Test Suite '", "\t Executed ", "tools/build: ", "$ ")


def python_blocks(lines):
    """{case: the lines of its blocks in the Python runner's report}, each from its header to the next rule."""
    found = {}
    for start, line in enumerate(lines):
        if line != UNITTEST_CASE_BAR or not (header := HEADER.match("".join(lines[start + 1:start + 2]))):
            continue
        # A docstring's first line may stand between the header and the rule below it.
        rule = next((at for at in range(start + 2, min(start + 4, len(lines))) if lines[at] == UNITTEST_BAR), None)
        if rule is None:
            continue
        end = next((at for at in range(rule + 1, len(lines)) if lines[at] == UNITTEST_CASE_BAR
                    or lines[at] == UNITTEST_BAR and UNITTEST_TOTAL.fullmatch("".join(lines[at + 1:at + 2]))), None)
        # A message may quote tools/build, so its line ends only a block of a report that was cut off.
        if end is None:
            end = next((at for at in range(rule + 1, len(lines)) if lines[at].startswith("tools/build: ")), len(lines))
        found.setdefault(header[1], []).extend(without_blank_end(lines[start + 1:end]))
    return found


def error_lines(lines, case):
    """The XCTest error lines of the case, each with the further lines of its message."""
    found, message = [], []
    for line in [*lines, "$ "]:
        error = ERROR_LINE.match(line)
        if message and (error or line.startswith(ENDS_ERROR)):
            found += without_blank_end(message)
            message = []
        if error and error[1] == case:
            message = [line]
        elif message:
            message.append(line)
    return found


def without_blank_end(lines):
    end = len(lines)
    while end and not lines[end - 1].strip():
        end -= 1
    return lines[:end]


def shortened(block, limit):
    if len(block) <= limit:
        return block
    first = limit // 2
    return [*block[:first], f"... {len(block) - limit + 1} lines omitted ...", *block[first + 1 - limit:]]


def printable(line):
    """A line that the readers of a check's output take, of a bounded length."""
    line = re.sub(r"[\x00-\x08\x0b-\x1f\x7f]", lambda match: "\\x%02x" % ord(match[0]), line)
    if len(line) > LINE_CHARS:
        # No half of a name stays at the cut, where the holdout filter would not know it.
        head = re.sub(r"\w+\Z", "", line[:LINE_CHARS // 2])
        tail = re.sub(r"\A\w+", "", line[-LINE_CHARS // 2:])
        line = head + " ... " + tail
    return line


def marked(lines):
    return [CASE_SAID + printable(line) for line in lines]


def python_case_said(header, trace):
    """Format one live Python failure with the same limits as the completed report."""
    lines = ESCAPES.sub("", "\n".join([header, UNITTEST_BAR, trace])).split("\n")
    return marked(shortened(without_blank_end(lines), CASE_LINES))


def case_said(log, cases):
    """The marked lines that say what these failed cases said: at most CASE_LINES a case and
    ALL_LINES in all, with the first and the last line of a case kept."""
    lines = ESCAPES.sub("", "\n".join(log)).split("\n")
    python = python_blocks(lines)
    blocks = {}
    for case in cases:
        if PYTHON_ID.fullmatch(case):
            blocks[case] = python.get(case, [])
        else:
            blocks[case] = error_lines(lines, case)
            # Where Python tests do not account for their Swift case, their blocks say why it failed.
            if SWIFT_CASE.fullmatch(case):
                blocks.update((name, block) for name, block in python.items() if name not in cases)
    blocks = [block for block in blocks.values() if block]
    # Short messages leave their share of the whole to the long ones.
    limit = next((limit for limit in range(CASE_LINES, 3, -1)
                  if sum(min(len(block), limit) for block in blocks) <= ALL_LINES), 3)
    said = []
    for index, block in enumerate(blocks):
        short = shortened(block, limit)
        if len(said) + len(short) > ALL_LINES - (index + 1 < len(blocks)):
            said.append(f"... the messages of {len(blocks) - index} more cases omitted ...")
            break
        said += short
    return marked(said)
