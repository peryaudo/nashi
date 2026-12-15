# SPDX-License-Identifier: Apache-2.0
"""What names a holdout probe (PROMPT.md §7.4): the one definition harness/findings-holdout and
harness/holdout-names-check share.

A text names one when it holds, case ignored and not inside a longer identifier, the name of a
probe of conformance/holdout/ (the <name> of conformance/holdout/<Module>/<Area>/<name>.swift) that
no public probe of conformance/probes/ also has (case ignored; a public name is no secret), or
quotes a path below conformance/holdout/ or goldens/_holdout/ down to an entry,
<Module>/<Area>/<name> with each part starting with a letter, digit or "_". The bare directory
names are public and name nothing.

No message of fail() holds a name: it goes to stderr, after the name of the script, with status 2.
"""
import hashlib
import os
import re
import stat
import sys

HOLDOUT = os.path.join("conformance", "holdout")
PUBLIC = os.path.join("conformance", "probes")
PART = r"/[A-Za-z0-9_][^/\s]*"
QUOTED_PATH = re.compile(r"(?:conformance/holdout|goldens/_holdout)" + PART * 3, re.I)
IDENTIFIER = re.compile(r"[A-Za-z0-9_]+")


def fail(message):
    sys.stderr.write("%s: %s\n" % (os.path.basename(sys.argv[0]), message))
    sys.exit(2)


def probe_names(top, below):
    """{lowercased <name>: {<Module>/<Area>, ...}} of every <name>.swift below <top>/<below>, which must be a directory."""
    root = os.path.join(top, below)
    try:
        if not stat.S_ISDIR(os.lstat(root).st_mode):
            fail("%s is not a directory" % below)
    except OSError as error:
        fail("cannot read %s: %s" % (below, error.strerror))
    names = {}

    def unreadable(error):
        fail("cannot read below %s: %s" % (below, error.strerror))

    for directory, dirs, files in os.walk(root, onerror=unreadable):
        area = "/".join(os.path.relpath(directory, root).split(os.sep)[:2])
        for entry in dirs + files:
            if not entry.lower().endswith(".swift"):
                continue
            mode = os.lstat(os.path.join(directory, entry)).st_mode
            if entry.startswith("."):
                fail("a hidden name with the .swift suffix is below %s" % below)
            if not stat.S_ISREG(mode):
                fail("an entry with the .swift suffix below %s is not a regular file" % below)
            names.setdefault(entry[: -len(".swift")].lower(), set()).add(area)
    return names


class HoldoutNames:
    """The names only holdout probes of the worktree <top> have, and their areas."""

    def __init__(self, top):
        holdout, public = probe_names(top, HOLDOUT), probe_names(top, PUBLIC)
        self.areas = {area.lower(): area for areas in holdout.values() for area in areas}
        self.names = {name: areas for name, areas in holdout.items() if name not in public}
        self.matcher = ProbeNameMatcher(self.names)

    def safe(self, text):
        """The public representation of one field in check-signature.md, version 1."""
        return "sha256:" + hashlib.sha256(text.encode()).hexdigest() if self.named(text) else text

    def named(self, text):
        """{what the text holds that names a holdout probe: the areas of the holdout it belongs to}.
        The set is empty for a quoted path whose <Module>/<Area> the holdout does not have."""
        found = {}
        for match in QUOTED_PATH.finditer(text):
            area = self.areas.get("/".join(match.group().split("/")[-3:-1]).lower())
            found[match.group()] = {area} if area else set()
        found.update((word, self.names[name]) for word, name in self.matcher.matches(text))
        return found


class ProbeNameMatcher:
    """The flow's case-insensitive matching of probe names in text."""

    def __init__(self, names):
        self.names = set(names)
        # A name that is no identifier is not one token of a text, so it has a pattern of its own.
        self.patterns = {name: re.compile(r"(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])" % re.escape(name), re.I)
                         for name in self.names if not IDENTIFIER.fullmatch(name)}

    def matches(self, text):
        """Yield each matched spelling and its normalized probe name."""
        for token in set(IDENTIFIER.findall(text)):
            if token.lower() in self.names:
                yield token, token.lower()
        for name, pattern in self.patterns.items():
            if pattern.search(text):
                yield name, name
