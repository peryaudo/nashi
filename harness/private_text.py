#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""private_text.py <message file>: refuses the commit git is about to make when it carries text of a
private app (PROMPT.md §2.4, §9.2). harness/git-hooks/commit-msg runs it in a worker's session.

A private app is one of PRIVATE_APPS or one that apps/PINS.json of the root checkout marks
`"private": true`; its clone is apps/<name>/src there. Without a clone the check passes.

The lines the commit adds, and its message, are refused for
  - three or more consecutive lines that stand in a file of the clone in the same order;
  - a quoted text of 20 characters or more that stands in the clone;
  - Japanese text of 6 characters or more that stands in the clone, digits, Latin letters and
    spaces in it included.
Lines are compared without their outer white space. A line or text that a file on main holds does
not count, and neither does an empty line. The output names files and line numbers, never a text.
Exit 0: passes. 1: refused. 2: the check itself failed."""
import bisect
import json
import os
import re
import stat
import subprocess
import sys

PRIVATE_APPS = ("fizzlemo-ios",)
MIN_LINES, MIN_QUOTED, MIN_JAPANESE = 3, 20, 6
QUOTED = [re.compile(p) for p in (r'"((?:\\.|[^"\\])*)"', r"'((?:\\.|[^'\\])*)'", r"`([^`]*)`",
                                  "“([^“”]*)”", "‘([^‘’]*)’", "「([^「」]*)」", "『([^『』]*)』")]
# Marks that open and close alike. An apostrophe or a stray mark shifts pairing from the left, so
# each mark that no letter or digit precedes is also paired with the next that none follows.
MARKS = [(re.compile(r"(?<![A-Za-z0-9_\\])" + mark), re.compile(r"(?<!\\)" + mark + r"(?![A-Za-z0-9_])"))
         for mark in "\"'`"]
LETTERS = "\u3041-\u30ff\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\uff66-\uff9f\U00020000-\U0003ffff"
# Japanese text with what prose mixes into it: any character past ASCII, and the ASCII of prose.
# Code's punctuation and comment markers end a text: with them a comment of a few characters would
# pass for one of six.
JAPANESE_RUN = re.compile(r"""[^\x00-\x1f\x7f"#$*;<=>\[\\\]^_`{|}]+""")
COMMENT_MARKER = re.compile(r"//+|/\*|\*/")
JAPANESE_LETTER = re.compile("[%s]" % LETTERS)
# main in the order it is searched: the product's code, which holds most ordinary lines, then the
# rest, and its bulk last.
STAGES = ([":(top)Sources"], [":(top,exclude)Sources", ":(top,exclude)conformance"], [":(top)conformance"])
PATTERN_BYTES = 20000
MESSAGE = "commit message"


class Failed(Exception):
    """The check cannot decide; the message carries no text of an app or of the commit."""


def git(*args, ok=(0,)):
    done = subprocess.run(["git", *args], capture_output=True)
    if done.returncode not in ok:
        raise Failed("git %s exited %d" % (args[0], done.returncode))
    return done.stdout


def private_apps(root):
    path = os.path.join(root, "apps", "PINS.json")
    names = list(PRIVATE_APPS)
    if not os.path.lexists(path):
        return names
    try:
        if not stat.S_ISREG(os.stat(path).st_mode):
            raise Failed("apps/PINS.json is not a regular file")
        with open(path, "rb") as f:
            for app in json.load(f)["apps"]:
                name = app["name"]
                if app.get("private"):
                    if not isinstance(name, str) or os.path.basename(name) != name or name in ("", ".", ".."):
                        raise Failed("apps/PINS.json gives a private app no usable name")
                    names.append(name)
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
        raise Failed("apps/PINS.json cannot be read (%s)" % type(error).__name__)
    return sorted(set(names))


def decode(data):
    if data[:2] in (b"\xff\xfe", b"\xfe\xff"):
        return data.decode("utf-16", "replace")
    return None if b"\0" in data else data.decode("utf-8", "replace")


def raise_error(error):
    raise Failed("a directory of a private app's clone cannot be read (%s)" % type(error).__name__)


def clone_files(root):
    """The text of every text file of every private clone. Symbolic links and special files hold no
    text of their own and are passed over."""
    texts = []
    for name in private_apps(root):
        clone = os.path.join(root, "apps", name, "src")
        if not os.path.lexists(clone):
            continue
        if not os.path.isdir(clone):
            raise Failed("the clone of a private app is not a directory")
        for directory, subdirectories, files in os.walk(clone, onerror=raise_error):
            subdirectories[:] = [d for d in subdirectories if d != ".git"]
            for file in files:
                path = os.path.join(directory, file)
                try:
                    if file == ".git" or not stat.S_ISREG(os.lstat(path).st_mode):
                        continue
                    with open(path, "rb") as f:
                        text = decode(f.read())
                except OSError as error:
                    raise Failed("a file of a private app's clone cannot be read (%s)" % type(error).__name__)
                if text is not None:
                    texts.append(text)
    return texts


def split_lines(data):
    lines = data.decode("utf-8", "replace").split("\n")
    return lines[:-1] if lines[-1] == "" else lines


def added_blocks(message_file):
    """[(place, first line number, lines)] of each run of consecutive added lines, and the message."""
    try:
        with open(message_file, "rb") as f:
            blocks = [(MESSAGE, 1, split_lines(f.read()))]
    except OSError as error:
        raise Failed("the commit message cannot be read (%s)" % type(error).__name__)
    names = git("diff", "--cached", "--name-only", "--no-renames", "--diff-filter=d", "-z")
    for name in filter(None, names.split(b"\0")):
        path = os.fsdecode(name)
        diff = git("diff", "--cached", "--no-renames", "--no-ext-diff", "--no-textconv", "--no-color", "--text",
                   "-U0", "--inter-hunk-context=0", "--", ":(top,literal)" + path)
        block = None
        for line in diff.split(b"\n"):
            header = re.match(rb"@@ -\S+ \+(\d+)", line)
            if header:
                block = (path, int(header[1]), [])
                blocks.append(block)
            elif line.startswith(b"diff --git "):
                block = None
            elif block and line.startswith(b"+"):
                block[2].append(line[1:].decode("utf-8", "replace"))
    return blocks


def quoted_texts(line):
    found = {m[1] for pattern in QUOTED for m in pattern.finditer(line)}
    for opener, closer in MARKS:
        ends = [m.start() for m in closer.finditer(line)]
        for m in opener.finditer(line):
            after = bisect.bisect_left(ends, m.end())
            if after < len(ends):
                found.add(line[m.end():ends[after]])
    return {text for text in found if len(text) >= MIN_QUOTED}


def japanese_texts(line):
    runs = (run[0].strip() for part in COMMENT_MARKER.split(line) for run in JAPANESE_RUN.finditer(part))
    windows = (run[i:i + MIN_JAPANESE] for run in runs if JAPANESE_LETTER.search(run)
               for i in range(len(run) - MIN_JAPANESE + 1))
    return {w for w in windows if JAPANESE_LETTER.search(w)}


def alternations(words):
    """The escaped words, joined into alternations that PCRE can compile."""
    group, size = [], 0
    for word in words:
        escaped = re.escape(word)
        if group and size + len(escaped.encode()) > PATTERN_BYTES:
            yield "|".join(group)
            group, size = [], 0
        group.append(escaped)
        size += len(escaped.encode()) + 1
    if group:
        yield "|".join(group)


def held_on_main(lines, texts, paths):
    """Those of the lines (stripped, compared whole) and texts (anywhere in a line) that stand in
    the files of main under paths."""
    patterns = [r"^\s*(?:%s)\s*$" % a for a in alternations(sorted(lines))]
    patterns += ["(?:%s)" % a for a in alternations(sorted(texts))]
    if not patterns:
        return set(), set()
    found = subprocess.run(["git", "grep", "-h", "-I", "--no-color", "-P", "-f", "-", "refs/heads/main", "--", *paths],
                           input="".join(p + "\n" for p in patterns).encode(), capture_output=True)
    if found.returncode not in (0, 1):
        raise Failed("git grep of main exited %d" % found.returncode)
    held = found.stdout.decode("utf-8", "replace").split("\n")
    stripped = {line.strip() for line in held}
    joined = "\n".join(held)
    return lines & stripped, {t for t in texts if t in joined}


def line_runs(lines, clone, positions, counting):
    """Indexes of the lines of one block that belong to a run standing in a clone file with at least
    MIN_LINES lines that count. A run begins at a line that counts."""
    refused, open_runs = set(), {}
    for i, line in enumerate(lines):
        counts = line in counting
        following = {(file, at + 1): (start, count + counts) for (file, at), (start, count) in open_runs.items()
                     if at + 1 < len(clone[file]) and clone[file][at + 1] == line}
        if counts:
            for place in positions[line]:
                following.setdefault(place, (i, 1))
        for start, count in following.values():
            if count >= MIN_LINES:
                refused.update(range(start, i + 1))
        open_runs = following
    return refused


def refusals(blocks, clone, positions, counting, texts):
    found = {}
    for place, first, lines in blocks:
        stripped = [line.strip() for line in lines]
        for i in line_runs(stripped, clone, positions, counting):
            found.setdefault((place, "three or more lines in the app's order"), set()).add(first + i)
        for i, line in enumerate(lines):
            for reason, extract in (("a quoted text of the app", quoted_texts),
                                    ("Japanese text of the app", japanese_texts)):
                if extract(line) & texts:
                    found.setdefault((place, reason), set()).add(first + i)
    return found


def ranges(numbers):
    spans = []
    for number in sorted(numbers):
        if spans and number == spans[-1][1] + 1:
            spans[-1][1] = number
        else:
            spans.append([number, number])
    return ", ".join(str(a) if a == b else "%d-%d" % (a, b) for a, b in spans)


def check(message_file):
    root = os.path.dirname(os.fsdecode(git("rev-parse", "--path-format=absolute", "--git-common-dir").rstrip(b"\n")))
    files = clone_files(root)
    if not files:
        return {}
    blocks = added_blocks(message_file)
    added = {line.strip() for _, _, lines in blocks for line in lines} - {""}
    clone = [[line.strip() for line in text.split("\n")] for text in files]
    positions = {}
    for file, lines in enumerate(clone):
        for at, line in enumerate(lines):
            if line in added:
                positions.setdefault(line, []).append((file, at))
    counting = {line for line in added if line in positions}
    whole = "\0".join(files)
    texts = {t for _, _, lines in blocks for line in lines for t in quoted_texts(line) | japanese_texts(line)
             if t in whole}
    for paths in STAGES:
        held_lines, held_texts = held_on_main(counting, texts, paths)
        counting -= held_lines
        texts -= held_texts
        found = refusals(blocks, clone, positions, counting, texts)
        if not found:
            break
        # Only what a refusal would rest on is looked up further.
        refused = {(place, n) for (place, _), numbers in found.items() for n in numbers}
        rest = [line for place, first, lines in blocks for i, line in enumerate(lines) if (place, first + i) in refused]
        counting &= {line.strip() for line in rest}
        texts &= {t for line in rest for t in quoted_texts(line) | japanese_texts(line)}
        blocks = [(place, first, lines) for place, first, lines in blocks
                  if any((place, first + i) in refused for i in range(len(lines)))]
    return found


def main(argv):
    if len(argv) != 2:
        sys.stderr.write("usage: private_text.py <message file>\n")
        return 2
    try:
        found = check(argv[1])
    except Failed as error:
        sys.stderr.write("private-text: cannot check the commit: %s\n" % error)
        return 2
    except Exception as error:  # A traceback could quote the text.
        sys.stderr.write("private-text: cannot check the commit (%s)\n" % type(error).__name__)
        return 2
    if not found:
        return 0
    sys.stderr.write("private-text: the commit is refused: it carries text of a private app (PROMPT.md §2.4, §9.2).\n")
    for (place, reason), numbers in sorted(found.items()):
        printable = place.encode("unicode_escape").decode() if not place.isprintable() else place
        sys.stderr.write("private-text: %s: lines %s: %s\n" % (printable, ranges(numbers), reason))
    sys.stderr.write("private-text: write your own text in their place; invent fixtures from public documentation.\n")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
