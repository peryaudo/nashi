# SPDX-License-Identifier: Apache-2.0
"""Judging probes (PROMPT.md §7.3, §7.4, §7.6, §4.2, §2.3.4).

Finds the probes, classifies each as PASS / FAIL / NO_GOLDEN / QUARANTINED / TRAP, keeps
conformance/STATUS.json and the lists of passing probes, and evaluates the ratchet and the
merge gate. The layout and the document formats are described in tools/comparator/README.md.
"""
from datetime import date, datetime, timezone
import errno
import fcntl
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import tempfile
import sys
import time

import compare

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "harness"))
import optional_libraries
from target_modules import TARGET_TOOLS, TARGET_SWIFT_MODULES, TARGET_EXECUTABLES

PASS, FAIL, NO_GOLDEN, QUARANTINED, TRAP = "PASS", "FAIL", "NO_GOLDEN", "QUARANTINED", "TRAP"
RESULTS = (PASS, FAIL, NO_GOLDEN, QUARANTINED, TRAP)
PUBLIC, HOLDOUT = "public", "holdout"
PROBE_DIRS = {PUBLIC: ("conformance", "probes"), HOLDOUT: ("conformance", "holdout")}
GOLDEN_DIRS = {PUBLIC: ("conformance", "goldens"), HOLDOUT: ("conformance", "goldens", "_holdout")}
PASSING_FILES = {PUBLIC: ("conformance", "PASSING.txt"), HOLDOUT: ("conformance", "goldens", "_holdout", "PASSING.txt")}
VARYING_FILES = {kind: parts[:-1] + ("VARYING.txt",) for kind, parts in PASSING_FILES.items()}
RESULT_DIRS = {PUBLIC: (), HOLDOUT: ("_holdout",)}
QUARANTINE_FILE = ("conformance", "quarantine.txt")
# The quarantine lines of holdout probes, which the oracle writes there and never into
# QUARANTINE_FILE: their ids describe what is withheld (§7.4; README.md, "Documents").
QUARANTINE_FILES = {PUBLIC: QUARANTINE_FILE, HOLDOUT: ("conformance", "goldens", "_holdout", "quarantine.txt")}
STATUS_FILE = ("conformance", "STATUS.json")
DEFAULT_RESULTS = (".build", "conform", "results")
# The versions of the conventions tools/comparator/README.md states ("Versions").
LAYOUT_VERSION = 1
STATUS_VERSION = 2
# The mark of the build an area's counts were obtained on (README.md, "STATUS.json"): absent for
# the official toolchain's build.
BUILD = "build"
TARGET_BUILD = "target"
SUFFIX = ".swift"
# \Z, never $: a name that ends in a newline is not a component.
COMPONENT = r"[A-Za-z0-9_]+"
LEADING = r"[A-Za-z][A-Za-z0-9_]*"
PROBE_ID = re.compile(r"%s/%s/%s\Z" % (LEADING, LEADING, COMPONENT))
FILTER = re.compile(r"%s(/%s(/%s)?)?\Z" % (LEADING, LEADING, COMPONENT))
AREA = re.compile(r"%s/%s\Z" % (LEADING, LEADING))
SHA256 = re.compile(r"[0-9a-f]{64}")
# The names the comparator reads in each directory; another spelling of one is an error.
FIXED_NAMES = {
    ("conformance",): ("probes", "holdout", "goldens", "quarantine.txt", "PASSING.txt", "STATUS.json", "VARYING.txt", optional_libraries.AREAS[-1]),
    ("conformance", "goldens"): ("_holdout",),
    ("conformance", "goldens", "_holdout"): ("PASSING.txt", "quarantine.txt", "VARYING.txt"),
}
OVERFIT_POINTS = 10
# No document or list the comparator reads comes near this size; a larger file is not read.
MAX_FILE_BYTES = 16 * 1024 * 1024


class ConformError(Exception):
    """The conformance tree or the request is unusable; nothing can be judged."""


class DiscardFailed(Exception):
    """A discard that was not refused could not be carried through; running it again continues."""


def confirm_areas(text):
    areas = text.split(",")
    if not all(AREA.fullmatch(area) for area in areas) or len({area.casefold() for area in areas}) != len(areas):
        raise ValueError("expected distinct Module/Area names separated by commas")
    return tuple(areas)


def area_of(probe_id):
    return "/".join(probe_id.split("/")[:2])


def matches(name, prefix):
    return prefix is None or name == prefix or name.startswith(prefix + "/")


def in_scope(probe_id, prefix):
    """True if the probe lies under the filter; a filter may be a module, an area, or a probe id."""
    return matches(probe_id, prefix)


def where(kind, parts, is_file):
    """The name of a path of a probe tree for a diagnostic. A holdout path is named only down to
    its area, because the names of holdout probes describe what is withheld (§7.4)."""
    if kind == PUBLIC:
        return "/".join(PROBE_DIRS[kind] + tuple(parts))
    named = [p for p in (parts[:-1] if is_file else parts)[:2] if re.fullmatch(COMPONENT, p)]
    return "a path of the holdout%s" % (" under " + "/".join(named) if named else "")


def kind_of(mode):
    """What a file-system entry is, for a diagnostic."""
    for test, name in ((stat.S_ISLNK, "a symbolic link"), (stat.S_ISDIR, "a directory"), (stat.S_ISREG, "a regular file"),
                       (stat.S_ISFIFO, "a FIFO"), (stat.S_ISSOCK, "a socket")):
        if test(mode):
            return name
    return "a device"


def check_layout(root):
    """The directories the comparator reads and writes in must be real ones, and no entry beside
    a name it reads may be another spelling of that name: which of the two is meant cannot be
    told, and the oracle's file system cannot hold both."""
    for parts in sorted(FIXED_NAMES):
        path, label = os.path.join(root, *parts), "/".join(parts)
        try:
            mode = os.lstat(path).st_mode
        except FileNotFoundError:
            if len(parts) == 1:
                raise ConformError("%s has no conformance directory" % root)
            break
        if stat.S_ISLNK(mode):
            raise ConformError("%s is a symbolic link; the conformance tree is made of real directories" % label)
        if not stat.S_ISDIR(mode):
            raise ConformError(("%s has no conformance directory" % root) if len(parts) == 1 else "%s is not a directory" % label)
        expected = {name.casefold(): name for name in FIXED_NAMES[parts]}
        for name in sorted(os.listdir(path)):
            if name.casefold() in expected and name != expected[name.casefold()]:
                raise ConformError("%s/%s differs only in case from %s, the name the comparator reads" % (label, name, expected[name.casefold()]))


TARGET_AREAS_FILE = ("conformance", "TARGET_AREAS.txt")
TARGET_AREAS = "/".join(TARGET_AREAS_FILE)


def parse_target_areas(text):
    """The areas a text in the format of conformance/TARGET_AREAS.txt lists, in its order: a
    line is empty, a comment that starts with `#`, or exactly <Module>/<Area>. Anything else, a
    last line without its newline, an area listed twice, and two areas that differ only in
    letter case are a ConformError."""
    areas = []
    lines = text.split("\n")
    if lines.pop() != "":
        raise ConformError("%s:%d: the last line does not end with a newline" % (TARGET_AREAS, len(lines) + 1))
    for number, line in enumerate(lines, 1):
        if line == "" or line.startswith("#"):
            continue
        if not AREA.match(line):
            raise ConformError("%s:%d: %r is not <Module>/<Area>; a line is an area and nothing else, a comment that starts with #, or empty"
                                     % (TARGET_AREAS, number, line))
        twins = [area for area in areas if area.casefold() == line.casefold()]
        if line in areas:
            raise ConformError("%s:%d: %s is listed twice" % (TARGET_AREAS, number, line))
        if twins:
            raise ConformError("%s:%d: %s differs only in case from %s, which is listed too" % (TARGET_AREAS, number, line, twins[0]))
        areas.append(line)
    return areas


def discover(root, kind, required=True):
    """Sorted probe ids of one set: the paths of its .swift files without the extension. Names
    starting with "." (editor locks, caches) are skipped, as tools/gen-registry skips them, and
    so is an entry that is neither a directory nor named .swift; neither is opened. Everything
    else that is not a regular file at <Module>/<Area>/<name>.swift is an error. A set without
    probes is an empty directory; a directory that is missing is an error unless `required` is
    false, and one that cannot be walked always is."""
    top = os.path.join(root, *PROBE_DIRS[kind])
    label = "/".join(PROBE_DIRS[kind])
    ids = []
    if not os.path.lexists(top):
        if required:
            raise ConformError("%s is missing; a set without probes is an empty directory" % label)
        return ids
    if os.path.islink(top) or not os.path.isdir(top):
        raise ConformError("%s is not a directory" % label)

    def scan(directory, parts):
        shown = where(kind, parts, False) if parts else label
        try:
            with os.scandir(directory) as found:
                entries = sorted((entry for entry in found if not entry.name.startswith(".")), key=lambda entry: entry.name)
        except OSError as error:
            raise ConformError("%s cannot be read: %s" % (shown, error.strerror))
        spellings = {}
        for entry in entries:
            spellings.setdefault(entry.name.casefold(), []).append(entry)
        for entry in entries:
            here = parts + [entry.name]
            try:
                link, is_directory, regular = entry.is_symlink(), entry.is_dir(follow_symlinks=False), entry.is_file(follow_symlinks=False)
            except OSError as error:
                raise ConformError("%s cannot be examined: %s" % (where(kind, here, False), error.strerror))
            if link:
                raise ConformError("%s is a symbolic link; probes are files of the tree itself" % where(kind, here, False))
            named_swift = entry.name.casefold().endswith(SUFFIX)
            if not is_directory and not named_swift:
                continue
            if len(spellings[entry.name.casefold()]) > 1:
                raise ConformError("%s holds names that differ only in case%s; the oracle's file system cannot hold them together"
                                   % (shown, " (%s)" % ", ".join(e.name for e in spellings[entry.name.casefold()]) if kind == PUBLIC else ""))
            if is_directory:
                if named_swift:
                    raise ConformError("%s is a directory; probes are regular files" % where(kind, here, True))
                scan(entry.path, here)
                continue
            if not entry.name.endswith(SUFFIX):
                raise ConformError("%s does not spell the extension of a probe as .swift" % where(kind, here, True))
            probe_id = "/".join(here)[:-len(SUFFIX)]
            if not PROBE_ID.match(probe_id) or probe_id.startswith("_holdout/"):
                raise ConformError("%s is not at <Module>/<Area>/<name>.swift with a usable name" % where(kind, here, True))
            if not regular:
                raise ConformError("%s is not a regular file" % where(kind, here, True))
            ids.append(probe_id)

    try:
        scan(top, [])
    except RecursionError:
        raise ConformError("%s is nested too deeply to be a probe tree" % label)
    return sorted(ids)


def probe_sets(root, required=True):
    """The probe ids of both sets, by set (`discover`). An id of both sets, and ids of the two
    that differ only in letter case, are an error."""
    probes = {kind: discover(root, kind, required=required) for kind in (PUBLIC, HOLDOUT)}
    both = sorted(set(probes[PUBLIC]) & set(probes[HOLDOUT]))
    if both:
        raise ConformError("probe ids exist in both the public set and the holdout, in: %s" % ", ".join(sorted({area_of(i) for i in both})))
    spelled = {}
    for probe_id in probes[PUBLIC] + probes[HOLDOUT]:
        spelled.setdefault(probe_id.casefold(), set()).add(probe_id)
    twins = sorted({area_of(probe_id).casefold() for ids in spelled.values() if len(ids) > 1 for probe_id in ids})
    if twins:
        raise ConformError("probe ids of the public set and the holdout differ only in case, in: %s" % ", ".join(twins))
    return probes


def read_id_list(root, parts, secret=False):
    """Probe ids of a line-oriented list (PASSING.txt, quarantine.txt): the first word of each
    line; blank lines and # comments are skipped. Returns None if the file does not exist. A list
    that cannot be read, a word that is not a probe id, and an id listed twice are errors; the
    diagnostics of a `secret` list (the holdout's) give the line and never the word."""
    label = "/".join(parts)
    try:
        text = read_text(root, parts)
    except (OSError, ValueError) as error:
        raise ConformError("%s cannot be read: %s" % (label, getattr(error, "strerror", None) or error))
    if text is None:
        return None
    return parse_id_list(text, label, secret)


def parse_id_list(text, label, secret):
    """The same first word, comment and duplicate rules in the tree and in git blobs."""
    ids = set()
    lines = text.split("\n")
    for number, line in enumerate(lines, 1):
        words = line.split("#", 1)[0].split()
        if not words:
            continue
        shown = "" if secret else " %r" % words[0]
        if not PROBE_ID.match(words[0]):
            raise ConformError("%s:%d:%s is not a probe id" % (label, number, shown))
        if words[0] in ids:
            raise ConformError("%s:%d:%s is listed twice" % (label, number, shown))
        ids.add(words[0])
    return ids


def parse_varying_list(content, label):
    lines = {}
    if content:
        if not content.endswith("\n"):
            raise ConformError("%s: missing final newline" % label)
        for number, line in enumerate(content[:-1].split("\n"), 1):
            words = line.split(" ")
            try:
                if (len(words) != 4 or not PROBE_ID.fullmatch(words[0]) or words[0] in lines
                        or date.fromisoformat(words[1]).isoformat() != words[1]
                        or not all(re.fullmatch(r"[1-4]", count) for count in words[2:])
                        or sum(map(int, words[2:])) > 5):
                    raise ValueError
            except ValueError:
                raise ConformError("%s:%d: invalid or duplicate varying probe entry" % (label, number))
            lines[words[0]] = line
    return lines


def varying_lists(root):
    """Read the nightly's evidence of mixed outcomes, with no holdout IDs in diagnostics."""
    lists = {}
    for kind, parts in VARYING_FILES.items():
        label = "/".join(parts)
        try:
            content = read_text(root, parts)
        except (OSError, ValueError) as error:
            raise ConformError("%s cannot be read: %s" % (label, getattr(error, "strerror", None) or error))
        lists[kind] = parse_varying_list(content, label)
    if lists[PUBLIC].keys() & lists[HOLDOUT].keys():
        raise ConformError("the varying lists contain the same probe in both sets")
    return lists


def quarantine_lists(root, secret=False):
    """The ids of both quarantine lists. An id that both list is an error, named by neither the
    word nor the line, since one of the two lists is the holdout's."""
    public = read_id_list(root, QUARANTINE_FILES[PUBLIC], secret=secret) or set()
    held = read_id_list(root, QUARANTINE_FILES[HOLDOUT], secret=True) or set()
    if public & held:
        raise ConformError("%s and %s list %d %s alike; a probe has one quarantine line" % (
            "/".join(QUARANTINE_FILES[PUBLIC]), "/".join(QUARANTINE_FILES[HOLDOUT]), len(public & held),
            "id" if len(public & held) == 1 else "ids"))
    return {PUBLIC: public, HOLDOUT: held}


def read_quarantine(root):
    lists = quarantine_lists(root)
    return lists[PUBLIC] | lists[HOLDOUT]


# ---- what has been read ----

# A file or a directory is kept only when it was last changed at least this long before it was
# read: a change made after the reading then carries a later time than the one kept, whatever
# the resolution of the file system's clock is, up to this (README.md, "One reading").
SETTLED_NS = 2 * 1000 ** 3
# The bytes of the files whose reading is kept, at most; what is read beyond that is read again.
KEPT_BYTES = 512 * 1024 * 1024


def stamp(status):
    """What tells one state of a file or a directory from every later one."""
    return status.st_dev, status.st_ino, status.st_size, status.st_mtime_ns, status.st_ctime_ns


class Reading:
    """What this process has read: the bytes of a file and the names in a directory, each with
    the stamp of the entry it was read from. It is taken again only while the entry still
    carries that stamp, which is looked up every time; anything else is read again. An entry
    changed less than SETTLED_NS before it was read is not kept at all, since a second change
    within the same tick of the clock would leave its stamp as it was. With `enabled` false
    nothing is kept and everything is read."""

    def __init__(self, clock=time.time_ns):
        self.clock = clock
        self.enabled = True
        self.entries = {}
        self.held = 0
        self.taken = 0  # the answers given from what was kept

    def take(self, key, status):
        """(True, the value kept under `key`) when it was made from the entry as `status` shows it."""
        kept = self.entries.get(key) if self.enabled else None
        if kept is None:
            return False, None
        if kept[0] != stamp(status):
            # What it was read from is no longer there as it was: it makes room.
            del self.entries[key]
            self.held -= kept[2]
            return False, None
        self.taken += 1
        return True, kept[1]

    def keep(self, key, status, before, value, size):
        """Keeps `value`, made from an entry whose `status` was taken at or after the time
        `before` of this reading's clock and before its content was read."""
        former = self.entries.pop(key, None)
        if former is not None:
            self.held -= former[2]
        if self.enabled and before - max(status.st_mtime_ns, status.st_ctime_ns) >= SETTLED_NS and self.held + size <= KEPT_BYTES:
            self.entries[key] = (stamp(status), value, size)
            self.held += size


KEPT = Reading()


def locate(base, parts):
    """(the path, its lstat) of the regular file at `parts` below `base`, or None if nothing is
    there. Every directory on the way must be a real directory and the entry itself a regular
    file: anything else in either place is a ValueError and is never opened or followed."""
    path = base
    status = None
    for index, part in enumerate(parts):
        path = os.path.join(path, part)
        try:
            status = os.lstat(path)
        except FileNotFoundError:
            return None
        if index < len(parts) - 1:
            if not stat.S_ISDIR(status.st_mode):
                raise ValueError("a directory on the way to it is %s" % kind_of(status.st_mode))
        elif not stat.S_ISREG(status.st_mode):
            raise ValueError("it is %s, not a regular file" % kind_of(status.st_mode))
    return path, status


def contents(path):
    """(the bytes of the regular file at `path`, of at most MAX_FILE_BYTES; its status, taken
    before they were read). Anything else there is a ValueError and is not waited for."""
    # Without O_NONBLOCK a FIFO that took the file's place after the lstat would block here.
    handle = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
    with os.fdopen(handle, "rb") as f:
        status = os.fstat(f.fileno())
        if not stat.S_ISREG(status.st_mode):
            raise ValueError("it is %s, not a regular file" % kind_of(status.st_mode))
        data = b""
        if status.st_size <= MAX_FILE_BYTES:
            # Asking for MAX_FILE_BYTES at once costs a buffer of that size for every small file.
            data = f.read(status.st_size + 1)
            if len(data) > status.st_size:  # it has grown since
                data += f.read(MAX_FILE_BYTES + 1 - len(data))
    if status.st_size > MAX_FILE_BYTES or len(data) > MAX_FILE_BYTES:
        raise ValueError("it is larger than %d bytes" % MAX_FILE_BYTES)
    return data, status


def read_bytes(base, parts):
    """The bytes of the regular file at `parts` below `base`, or None if nothing is there; read
    once for a file that stays as it is (Reading).

    Every directory on the way must be a real directory and the entry itself a regular file of
    at most MAX_FILE_BYTES: a symbolic link (dangling or not), a directory, a FIFO, a socket, or
    a device in either place is a ValueError and is never opened, followed, or waited for."""
    found = locate(base, parts)
    if found is None:
        return None
    key = ("file", found[0])
    kept, data = KEPT.take(key, found[1])
    if kept:
        return data
    before = KEPT.clock()
    data, status = contents(found[0])
    KEPT.keep(key, status, before, data, len(data))
    return data


def read_text(base, parts):
    """The UTF-8 text of the file `read_bytes` reads, or None if nothing is there."""
    data = read_bytes(base, parts)
    if data is None:
        return None
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        raise ValueError("it is not UTF-8 text")


ABSENT = object()


def names_in(path, follow):
    """The names in the directory at `path`, by their case-folded spelling, each list sorted;
    the errors are those of opening it, without following a symbolic link there unless `follow`.
    Listed once for a directory that stays as it is (Reading)."""
    key = ("names", path)
    try:
        kept, names = KEPT.take(key, os.stat(path, follow_symlinks=follow))
    except OSError:
        kept = False  # what is wrong with it is said by opening it
    if kept:
        return names
    before = KEPT.clock()
    handle = os.open(path, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC | (0 if follow else os.O_NOFOLLOW))
    try:
        status = os.fstat(handle)
        listed = os.listdir(handle)
    finally:
        os.close(handle)
    names = {}
    for name in sorted(listed):
        names.setdefault(name.casefold(), []).append(name)
    KEPT.keep(key, status, before, names, sum(len(name) for name in listed))
    return names


def other_spelling(base, parts):
    """None, or (the name looked up, the names found) for the first directory on the way from
    `base` to `parts` that holds an entry whose name differs from the one looked up only in
    letter case. Which of the two is meant cannot be told, whether or not the name looked up is
    there too. Only names are read: below `base` no symbolic link is followed, and a directory
    that is missing or is not one is left for `read_bytes` to report."""
    path = base
    for index, part in enumerate(parts):
        try:
            names = names_in(path, follow=index == 0)
        except (FileNotFoundError, NotADirectoryError):
            return None
        except OSError as error:
            if error.errno == errno.ELOOP:
                return None
            raise
        others = [name for name in names.get(part.casefold(), ()) if name != part]
        if others:
            return part, others
        path = os.path.join(path, part)
    return None


def load_document(base, fixed, parts, side, secret=False):
    """A golden or a Linux result as (document, None), (ABSENT, None) if there is none, or
    (None, why it cannot be used). A document may itself be null. `parts` is the path of the
    document below the directory `fixed` of `base`; an entry on that path under another spelling
    of its name makes the document unusable, and a `secret` path (the holdout's) is not named."""
    try:
        twin = other_spelling(os.path.join(base, *fixed), parts)
        if twin:
            named = "" if secret else " (%s for %s)" % (", ".join(twin[1]), twin[0])
            return None, "the %s cannot be read: another entry differs from a name on its path only in letter case%s" % (side, named)
        text = read_text(base, fixed + parts)
        return (ABSENT, None) if text is None else (compare.loads(text), None)
    except (OSError, ValueError, RecursionError) as error:
        return None, "the %s cannot be read: %s" % (side, getattr(error, "strerror", None) or error)


def check_document(document, probe_id, source_hash, side):
    """None, or why a document that was read is unusable. Both a golden and a result must name
    their probe, state the schema, and carry the hash of the probe source they were produced
    from; `stale` tells a document of another version of the source from a malformed one."""
    if type(document) is not dict:
        return "malformed", "malformed %s: the document must be an object" % side
    if document.get("probe") != probe_id:
        return "malformed", "malformed %s: it must name its probe, and it names %s" % (side, compare.show(document.get("probe")))
    try:
        compare.check_schema(document, side)
    except compare.Malformed as error:
        return "malformed", "malformed %s" % error
    if type(document.get("source_sha256")) is not str:
        return "malformed", "malformed %s: it does not say which probe source it was produced from (\"source_sha256\")" % side
    if not SHA256.fullmatch(document["source_sha256"]):
        return "malformed", "malformed %s: \"source_sha256\" is not 64 lowercase hexadecimal digits" % side
    if document["source_sha256"] != source_hash:
        return "stale", "the %s was produced from a different version of the probe source" % side
    return None


def document_of(probe_id, suffix=".json"):
    """The path, as components, of a probe's document below the directory that holds its set's."""
    module, area, name = probe_id.split("/")
    return module, area, name + suffix


def usable_golden(root, kind, probe_id):
    """(the golden, the bytes of the probe source, None), or (None, None, (result, details)) when
    the probe has no golden to be judged by: NO_GOLDEN when there is none or it is of another
    version of the source, FAIL when the golden or the source is unreadable or malformed."""
    golden, unreadable = load_document(root, GOLDEN_DIRS[kind], document_of(probe_id), "golden", secret=kind == HOLDOUT)
    if golden is ABSENT:
        return None, None, (NO_GOLDEN, [])
    try:
        source = read_bytes(root, PROBE_DIRS[kind] + document_of(probe_id, SUFFIX))
    except (OSError, ValueError) as error:
        return None, None, (FAIL, ["the probe source cannot be read: %s" % (getattr(error, "strerror", None) or error)])
    if source is None:
        return None, None, (FAIL, ["the probe source cannot be read: it is gone"])
    if unreadable:
        return None, None, (FAIL, [unreadable])
    source_hash = hashlib.sha256(source).hexdigest()
    problem = check_document(golden, probe_id, source_hash, "golden")
    if problem:
        return None, None, (NO_GOLDEN, [problem[1] + "; it needs an oracle run"]) if problem[0] == "stale" else (FAIL, [problem[1]])
    if golden.get("status", "ok") != "ok":
        return None, None, (FAIL, ["malformed golden: its status is %s; goldens exist only for clean runs" % compare.show(golden.get("status"))])
    try:
        compare.golden_records(golden)
    except compare.Malformed as error:
        return None, None, (FAIL, ["malformed %s" % error])
    return golden, source, None


def judge_probe(root, kind, probe_id, quarantine, results_dir):
    """Returns (result, details) for one probe. The order of the checks is the definition of the
    five results: quarantine first, then the golden, then the Linux result, then the comparison.
    A malformed golden or result is FAIL before the result's status is looked at."""
    return examine(root, kind, probe_id, quarantine, results_dir)[:2]


# How the details of a probe that did not finish begin, and those of one that ran out of its time.
UNFINISHED = "the probe did not finish on Linux: status "
TIMED_OUT = UNFINISHED + compare.show("timeout") + " "


def build_error_detail(actual):
    detail = actual.get("detail")
    if not isinstance(detail, str) or not detail:
        return "malformed Linux result: a build error must record its diagnostic in detail"
    return 'the probe did not finish on Linux: status "build_error"\n' + detail


def examine(root, kind, probe_id, quarantine, results_dir):
    """(result, details, observed) for one probe, decided as `judge_probe` says. `observed` is
    true when the verdict rests on a golden of this version of the probe source and on a Linux
    result of it, both well-formed: the run on Linux was seen, whether it finished, trapped, did
    not build, or differed. It is false when either document is missing or unusable, and for a
    quarantined probe."""
    if probe_id in quarantine:
        return QUARANTINED, [], False
    golden, source, refused = usable_golden(root, kind, probe_id)
    if refused:
        # A missing golden cannot decide conformance, but a current public build error
        # still explains why the probe could not run.
        if kind == PUBLIC and refused[0] == NO_GOLDEN:
            actual, unreadable = load_document(results_dir, (), RESULT_DIRS[kind] + document_of(probe_id), "Linux result")
            if not unreadable and isinstance(actual, dict) and actual.get("status") == "build_error":
                try:
                    source = read_bytes(root, PROBE_DIRS[kind] + document_of(probe_id, SUFFIX))
                except (OSError, ValueError):
                    source = None
                if source is not None and not check_document(actual, probe_id, hashlib.sha256(source).hexdigest(), "Linux result"):
                    return refused[0], refused[1] + [build_error_detail(actual)], False
        return refused + (False,)
    source_hash = hashlib.sha256(source).hexdigest()
    actual, unreadable = load_document(results_dir, (), RESULT_DIRS[kind] + document_of(probe_id), "Linux result", secret=kind == HOLDOUT)
    if unreadable:
        return FAIL, [unreadable], False
    if actual is ABSENT:
        return FAIL, ["there is no Linux result for this probe"], False
    problem = check_document(actual, probe_id, source_hash, "Linux result")
    if problem:
        return FAIL, [problem[1]], False
    status = actual.get("status", "ok")
    if status == "trap":
        if type(actual.get("trap")) is not str or not actual["trap"]:
            return FAIL, ["malformed Linux result: a trap must name the unimplemented API in \"trap\""], False
        return TRAP, ["unimplemented: %s" % compare.show(actual["trap"])], True
    if status == "build_error":
        detail = actual.get("detail")
        return FAIL, [build_error_detail(actual)], isinstance(detail, str) and bool(detail)
    if status != "ok":
        return FAIL, [UNFINISHED + "%s %s" % (compare.show(status), compare.show(actual.get("detail", "")))], True
    try:
        differences = compare.compare_documents(golden, actual, system_font=probe_id.split("/")[1] == "SystemFont",
                                                jpeg=compare.jpeg_fields(probe_id, source))
    except compare.SourceUnread as error:
        raise ConformError(str(error))
    return (FAIL, differences, True) if differences else (PASS, [], True)


PACKAGE_FILE = "Package.swift"
PACKAGE_TIMEOUT = 300


def swift_command():
    """The `swift` of PATH, or the pinned toolchain harness/env.sh would put there."""
    found = shutil.which("swift")
    if found:
        return found
    repository = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    try:
        with open(os.path.join(repository, "toolchain", "SWIFT_VERSION"), encoding="utf-8") as f:
            version = f.read().strip()
    except (OSError, ValueError):
        version = ""
    home = os.environ.get("NASHI_TOOLCHAIN_DIR") or os.path.join(os.path.expanduser("~"), ".local", "toolchains")
    pinned = os.path.join(home, "swift-%s-RELEASE-ubuntu24.04-%s" % (version, os.uname().machine), "usr", "bin", "swift")
    if version and os.access(pinned, os.X_OK):
        return pinned
    raise ConformError("swift is neither on PATH nor at the pinned toolchain, so the targets of %s cannot be read" % PACKAGE_FILE)


def package_targets(root):
    """The names of the targets `root`/Package.swift declares, as SwiftPM itself reads the
    manifest (`swift package dump-package`); the text of the manifest is never scanned
    (.claude/agents/nashi-implementer.md R50). A manifest that is missing, is not a regular file, or
    that SwiftPM refuses is an error."""
    try:
        present = read_bytes(root, (PACKAGE_FILE,)) is not None
    except (OSError, ValueError) as error:
        raise ConformError("%s cannot be read: %s" % (PACKAGE_FILE, getattr(error, "strerror", None) or error))
    if not present:
        raise ConformError("there is no %s, so it cannot be told whether a module has a target of its own" % PACKAGE_FILE)
    with tempfile.TemporaryDirectory(prefix="conform-package-") as scratch:
        env = dict(os.environ, CLANG_MODULE_CACHE_PATH=os.path.join(scratch, "clang-module-cache"))
        try:
            proc = subprocess.run([swift_command(), "package", "--package-path", root, "--scratch-path", scratch, "dump-package"],
                                  env=env, stdin=subprocess.DEVNULL, capture_output=True, timeout=PACKAGE_TIMEOUT)
        except subprocess.TimeoutExpired:
            raise ConformError("swift package dump-package did not answer within %d seconds" % PACKAGE_TIMEOUT)
        except OSError as error:
            raise ConformError("swift package dump-package could not be run: %s" % error.strerror)
    if proc.returncode != 0:
        said = proc.stderr.decode("utf-8", "replace").strip().splitlines()
        raise ConformError("swift package dump-package failed on %s with status %d%s"
                           % (PACKAGE_FILE, proc.returncode, ": " + said[-1] if said else ""))
    try:
        targets = json.loads(proc.stdout.decode("utf-8"))["targets"]
        names = [target["name"] for target in targets]
    except (ValueError, KeyError, TypeError):
        names = None
    if names is None or type(targets) is not list or not all(type(name) is str and name for name in names):
        raise ConformError("swift package dump-package printed no list of named targets for %s" % PACKAGE_FILE)
    return set(names)


def check_baseline(root, prefix):
    """An area is judged as a baseline area (PROMPT.md §7.6) only while its module has no target
    in Package.swift or the Nashi target inventory. Raises ConformError for any other request."""
    prefix = prefix[:-1] if prefix is not None and prefix.endswith("/") else prefix
    if prefix is None or not AREA.match(prefix):
        raise ConformError("the baseline gate judges one area including its holdout: --gate --holdout --baseline --filter <Module>/<Area>")
    module = prefix.split("/")[0]
    if module in package_targets(root):
        raise ConformError("--baseline is refused: %s has a target named %s, so %s is judged by the gate without --baseline "
                           "(--baseline is refused for a module that has a target there)" % (PACKAGE_FILE, module, prefix))

    if module in (*TARGET_TOOLS, *TARGET_SWIFT_MODULES, *TARGET_EXECUTABLES):
        raise ConformError("--baseline is refused: %s is built for the Nashi target, so %s is judged by the gate without --baseline" % (module, prefix))


KNOWN_GAPS = ("docs", "known-gaps.md")


def area_gaps_file(area):
    module, name = area.split("/")
    return ("docs", "known-gaps", module, name + ".md")


def gap_blocks(text):
    # Top-level bullets, table rows and paragraphs can each carry a reason.
    return re.split(r"\n(?=[-+*] |\d+[.)] |[|#])|\n[ \t]*\n", text)


def gap_entries(probe_id, shared, local):
    """The entries that name `probe_id`, of the blocks of docs/known-gaps.md (`shared`, where an
    entry is for an area only if it says so) and of its area's gaps file (`local`)."""
    area, name = probe_id.rsplit("/", 1)
    full_id = rf"(?<![\w/]){re.escape(probe_id)}(?![\w/])"
    short_id = rf"(?<![\w/]){re.escape(name)}(?![\w/])"
    area_id = rf"(?<![\w/]){re.escape(area)}(?:Varying|Quarantined)?(?![\w/])"
    found = [entry.strip() for entry in shared
             if re.search(full_id, entry) or re.search(area_id, entry) and re.search(short_id, entry)]
    found += [entry.strip() for entry in local if re.search(full_id, entry) or re.search(short_id, entry)]
    return sorted(found)


def tree_gap_blocks(root, parts):
    """The blocks of a gaps file of the tree that is judged; a file that is not there has none."""
    try:
        if other_spelling(root, parts):
            raise ValueError("another entry on its path differs from it only in case")
        text = read_text(root, parts)
    except (OSError, ValueError) as error:
        raise ConformError("%s cannot be read as a file of known gaps: %s" % ("/".join(parts), error))
    return [] if text is None else gap_blocks(text)


def named_gaps(root, area, entries):
    """How many of the public probes among `entries` of `area` do not pass and are named as gaps."""
    shared, local = tree_gap_blocks(root, KNOWN_GAPS), tree_gap_blocks(root, area_gaps_file(area))
    return sum(1 for e in entries
               if e["set"] == PUBLIC and area_of(e["id"]) == area and e["result"] not in (PASS, QUARANTINED)
               and gap_entries(e["id"], shared, local))


def empty_counts():
    counts = {"total": 0}
    counts.update((result.lower(), 0) for result in RESULTS)
    return counts


def count(entries):
    counts = empty_counts()
    for entry in entries:
        counts["total"] += 1
        counts[entry["result"].lower()] += 1
    return counts


def judged(counts):
    return counts["total"] - counts["quarantined"]


def rates_diverge(public, holdout):
    """True if the pass rates over the non-quarantined probes differ by more than 10 points. A
    set without a non-quarantined probe has no pass rate; the gate closes on it by itself."""
    n1, n2 = judged(public), judged(holdout)
    if n1 == 0 or n2 == 0:
        return False
    return abs(public["pass"] * n2 - holdout["pass"] * n1) * 100 > OVERFIT_POINTS * n1 * n2


def overfit(public, holdout, named):
    """The overfit rule (PROMPT.md §7.4, ADR-0339): the rates diverge, and still do without the
    `named` public probes, those that do not pass and are named as gaps. Where that leaves no
    judged public probe the first difference stands."""
    if not rates_diverge(public, holdout):
        return False
    left = dict(public, total=public["total"] - named)
    return judged(left) == 0 or rates_diverge(left, holdout)


class Report:
    def __init__(self):
        self.entries = []            # {"id", "set", "result", "details"}
        self.areas = {}              # area -> {set: counts}
        self.ratchet = []            # {"id", "set", "result", "details"} for listed probes that do not pass
        self.overfit = []            # areas the overfit rule fails (`overfit`)
        self.sealed_rates = []       # of areas whose rates diverge with every probe counted; never printed
        self.gate = []               # reasons the gate is closed
        self.listed = 0              # size of the lists the ratchet was checked against
        self.problems = []           # anything else that makes the run fail
        self.baseline = False        # the gate of a baseline area (PROMPT.md §7.6)
        self.moves = set()
        self.pending_moves = set()
        self.optional_skips = {}
        self.unavailable = {}

    def ok(self):
        # A baseline gate lets FAIL and TRAP through; what it does not let through is in `gate`.
        not_passing = [] if self.baseline else [e for e in self.entries if e["result"] not in (PASS, QUARANTINED)]
        return not (not_passing or self.ratchet or self.overfit or self.gate or self.problems)


def unchanged_holdout_source(root, probe_id):
    """Compare against the last committed holdout source, even after the oracle removed its golden."""
    path = "/".join(PROBE_DIRS[HOLDOUT] + document_of(probe_id, SUFFIX))
    source = read_bytes(root, PROBE_DIRS[PUBLIC] + document_of(probe_id, SUFFIX))
    if source is None:
        return False
    if not os.path.lexists(os.path.join(root, ".git")):
        golden, error = load_document(root, GOLDEN_DIRS[HOLDOUT], document_of(probe_id), "golden", secret=True)
        if error is not None or check_document(golden, probe_id, hashlib.sha256(source).hexdigest(), "golden") is not None:
            return False
        if golden.get("status", "ok") != "ok":
            return False
        try:
            compare.golden_records(golden)
        except compare.Malformed:
            return False
        return True

    def git(*args):
        try:
            result = subprocess.run(["git", "--no-replace-objects", "-C", root, *args],
                                    env={k: v for k, v in os.environ.items() if not k.startswith("GIT_")},
                                    stdin=subprocess.DEVNULL, capture_output=True, timeout=120)
        except (OSError, subprocess.TimeoutExpired):
            raise ConformError("the history of a moved holdout probe cannot be read")
        if result.returncode or result.stderr:
            raise ConformError("the history of a moved holdout probe cannot be read")
        return result.stdout

    if git("rev-parse", "--show-prefix", "--is-shallow-repository") != b"\nfalse\n":
        raise ConformError("the history of a moved holdout probe cannot be read")
    commit = git("log", "-1", "--full-history", "--diff-filter=AM", "--format=%H", "HEAD", "--", path).strip().decode("ascii")
    if not commit:
        return False
    entry = git("ls-tree", commit, "--", path)
    if not entry.startswith((b"100644 blob ", b"100755 blob ")):
        return False
    reference = commit + ":" + path
    return int(git("cat-file", "-s", reference)) == len(source) and git("cat-file", "blob", reference) == source


def run(root, prefix=None, holdout=False, results_dir=None, mode="plain", write=True, baseline=False, target_areas=(),
        require_observed=False, unavailable=None):
    """Judge the probes under `prefix`. mode is "plain", "ratchet" (only the listed probes, all of
    them) or "gate" (PROMPT.md §4.2, §7.4; with `baseline`, the gate of §7.6 for an area
    whose module has no target in Package.swift or the Nashi target inventory). Only a plain run writes STATUS.json and the
    lists of passing probes; the judging modes leave the tree untouched. `target_areas` are the
    areas whose results were written, in the run that is judged, by the build for the Nashi
    target (PROMPT.md §6.3): a run that writes marks exactly those of them it judged
    in full, and nothing else is done with them. The nightly requires a usable
    observation for each verdict except QUARANTINED and NO_GOLDEN before changing the lists."""
    if isinstance(target_areas, (str, bytes)) or not all(type(area) is str and AREA.match(area) for area in target_areas):
        raise ConformError("the areas judged on the build for the Nashi target are given as <Module>/<Area>, each one an area")
    target_areas = frozenset(target_areas)
    if baseline is not False and (baseline is not True or mode != "gate"):
        raise ConformError("--baseline belongs to the gate only: --gate --holdout --baseline --filter <Module>/<Area>")
    if prefix is not None:
        prefix = prefix[:-1] if prefix.endswith("/") else prefix
        if not FILTER.match(prefix):
            raise ConformError("the filter %r is not <Module>[/<Area>[/<name>]]" % prefix)
    if mode == "gate" and (not holdout or prefix is None or not AREA.match(prefix)):
        raise ConformError("the gate judges one area including its holdout: --gate --holdout --filter <Module>/<Area>")
    if mode == "ratchet" and prefix is not None:
        raise ConformError("the ratchet is checked over every listed probe; it takes no filter")
    check_layout(root)
    if baseline:
        check_baseline(root, prefix)
    if unavailable is None:
        unavailable = result_availability(root, results_dir)
    if results_dir is not None and not os.path.isdir(results_dir):
        raise ConformError("the results directory %s does not exist" % results_dir)
    results_dir = results_dir or os.path.join(root, *DEFAULT_RESULTS)
    # Without a quarantine list no probe is excused; the oracle creates each with its first entry.
    quarantine = read_quarantine(root)
    status = read_status(root)
    # The ratchet needs no probe tree: a listed probe that cannot be found violates it.
    probes = probe_sets(root, required=mode != "ratchet")
    listed = passing_lists(root, status)
    if mode != "ratchet":
        varying_lists(root)
    sets = [PUBLIC, HOLDOUT] if holdout or mode == "ratchet" else [PUBLIC]
    report = Report()
    report.baseline = baseline
    report.unavailable = unavailable
    skipped = {area: library for area, library in unavailable.items()
               if matches(area, prefix) or matches(prefix or area, area)}
    # Report only the public count, including when an area has no public probes yet.
    report.optional_skips = {
        area: {"library": library, "public": sum(
            area_of(probe_id) == area and in_scope(probe_id, prefix) and probe_id not in listed[HOLDOUT]
            for probe_id in probes[PUBLIC])}
        for area, library in skipped.items()
    }
    report.pending_moves = listed[HOLDOUT] & set(probes[PUBLIC])
    existing_probes = {kind: set(probes[kind]) for kind in sets}
    report.listed = sum(area_of(probe_id) not in unavailable or probe_id not in existing_probes[kind]
                        for kind in sets for probe_id in listed[kind])
    verdicts = {}
    check = observed_probe if require_observed else judge_probe

    def verdict(kind, probe_id):
        if (kind, probe_id) not in verdicts:
            try:
                verdicts[(kind, probe_id)] = check(root, kind, probe_id, quarantine, results_dir)
            except ConformError:
                if probe_id in report.pending_moves:
                    raise ConformError("no usable observation for a moved holdout probe of " + area_of(probe_id)) from None
                raise
        return verdicts[(kind, probe_id)]

    if mode != "ratchet":
        for kind in sets:
            for probe_id in probes[kind]:
                if in_scope(probe_id, prefix) and area_of(probe_id) not in unavailable:
                    result, details = verdict(kind, probe_id)
                    report.entries.append({"id": probe_id, "set": kind, "result": result, "details": details})
        if not report.entries and prefix is not None and not skipped:
            report.problems.append("no probes match the filter %s" % prefix)
        for entry in report.entries:
            report.areas.setdefault(area_of(entry["id"]), {})
        if mode == "gate" and prefix not in unavailable:
            report.areas.setdefault(prefix, {})
        for area in report.areas:
            for kind in sets:
                report.areas[area][kind] = count(e for e in report.entries if e["set"] == kind and area_of(e["id"]) == area)
            if holdout:
                public, held = report.areas[area][PUBLIC], report.areas[area][HOLDOUT]
                # A set without a judged probe has no rate, so the area's gaps have no say.
                named = named_gaps(root, area, report.entries) if judged(public) and judged(held) else 0
                fails = overfit(public, held, named)
                if fails:
                    report.overfit.append(area)
                if rates_diverge(public, held):
                    report.sealed_rates.append({"area": area, "public": public, "holdout": held, "named": named, "fails": fails})

    # The ratchet (§2.3.4): a listed probe must still exist and pass, unless it is quarantined.
    everywhere = mode in ("ratchet", "gate")
    for probe_id in sorted(report.pending_moves):
        if area_of(probe_id) in unavailable or probe_id in quarantine or not (everywhere or in_scope(probe_id, prefix)):
            continue
        if verdict(PUBLIC, probe_id)[0] == PASS and unchanged_holdout_source(root, probe_id):
            report.moves.add(probe_id)
        elif HOLDOUT not in sets:
            report.ratchet.append({"id": probe_id, "set": HOLDOUT, "result": "MISSING", "details": ["the move was not verified"]})
    for kind in sets:
        existing = existing_probes[kind]
        for probe_id in sorted(listed[kind]):
            if probe_id in quarantine or not (everywhere or in_scope(probe_id, prefix)):
                continue
            if probe_id not in existing:
                if kind == HOLDOUT and probe_id in report.moves:
                    continue
                report.ratchet.append({"id": probe_id, "set": kind, "result": "MISSING", "details": ["the probe is listed as passing but its source is gone"]})
                continue
            if area_of(probe_id) in unavailable:
                continue
            result, details = verdict(kind, probe_id)
            if result != PASS:
                report.ratchet.append({"id": probe_id, "set": kind, "result": result, "details": details})

    if mode == "gate" and prefix in unavailable:
        report.gate.append("%s: no probes were judged because %s is absent" % (prefix, unavailable[prefix]))
    elif mode == "gate":
        # Item 14: a probe in each set, every non-quarantined probe passing, the rates within 10
        # points, and the ratchet. A set whose probes are all quarantined verifies nothing and
        # has no rate to compare, so it closes the gate like a set without probes.
        public, held = report.areas[prefix][PUBLIC], report.areas[prefix][HOLDOUT]
        for counts, name in ((public, "public"), (held, "holdout")):
            if counts["total"] == 0:
                report.gate.append("%s: there is no %s probe" % (prefix, name))
            elif judged(counts) == 0:
                report.gate.append("%s: no %s probe was judged; all of them are quarantined" % (prefix, name))
        if baseline:
            # Item 24: FAIL and TRAP pass the gate as what they are, but only when both a golden
            # and a Linux result of the probe were there to be compared.
            unobserved = lambda e: not examine(root, e["set"], e["id"], quarantine, results_dir)[2]
            for wanted, lack in ((NO_GOLDEN, "have no golden (NO_GOLDEN); they need an oracle run"),
                                 (FAIL, "have a golden or a Linux result that is missing or unusable")):
                lacking = [sum(1 for e in report.entries if e["set"] == kind and e["result"] == wanted and unobserved(e))
                           for kind in (PUBLIC, HOLDOUT)]
                if lacking[0] or lacking[1]:
                    report.gate.append("%s: %d public and %d holdout probes %s" % (prefix, lacking[0], lacking[1], lack))
        else:
            not_passing = judged(public) - public["pass"], judged(held) - held["pass"]
            if not_passing[0] or not_passing[1]:
                report.gate.append("%s: %d public and %d holdout probes do not pass" % (prefix, not_passing[0], not_passing[1]))
        if prefix in report.overfit:
            report.gate.append("%s: the public and holdout pass rates differ by more than %d points" % (prefix, OVERFIT_POINTS))
        if report.ratchet:
            report.gate.append("the ratchet is violated in: %s" % ", ".join(sorted({area_of(v["id"]) for v in report.ratchet})))

    if mode == "plain" and write:
        record(root, report, prefix, sets, quarantine, probes, target_areas)
    return report


def optional_areas(root, required=False):
    """Read the area requirements defined in docs/spec/toolchain/optional-codecs.md."""
    check_layout(root)
    path = optional_libraries.AREAS
    label = "/".join(path)
    try:
        contents = read_text(root, path)
        if contents is None:
            if required:
                raise ValueError("missing file")
            return {}
        areas, seen = {}, set()
        for number, line in enumerate(contents.splitlines(), 1):
            fields = line.split()
            if len(fields) != 2 or not AREA.fullmatch(fields[0]):
                raise ValueError("line %d must name an area and a library" % number)
            area, library = fields
            if area.casefold() in seen:
                raise ValueError("line %d lists an area twice: %s" % (number, area))
            if library not in optional_libraries.PACKAGES:
                raise ValueError("line %d names an unknown optional library: %s" % (number, library))
            seen.add(area.casefold())
            areas[area] = library
        return areas
    except (OSError, ValueError) as error:
        raise ConformError("%s: %s" % (label, error)) from error


def result_availability(root, results):
    """Omissions justified by the build record copied alongside a Linux result set."""
    optional = optional_areas(root)
    base = results or os.path.join(root, *DEFAULT_RESULTS)
    label = (optional_libraries.RECORD,)
    try:
        if other_spelling(base, label):
            raise ValueError("a case-only spelling of the build record exists")
        path = os.path.join(base, *label)
        if not os.path.lexists(path):
            return {}
        present = optional_libraries.read(path)
    except (OSError, ValueError) as error:
        raise ConformError(str(error)) from error
    return {area: library for area, library in optional.items() if not present[library]}


def without_golden(root):
    """What `tools/conform --goldens` finds: (how many probes neither quarantine list holds,
    [(set, id, result, details)] of those that `usable_golden` gives no golden). Looks at no
    Linux result, so nothing has to be built."""
    check_layout(root)
    quarantine = read_quarantine(root)
    probes = [(kind, probe_id) for kind, ids in probe_sets(root).items() for probe_id in ids if probe_id not in quarantine]
    lacking = []
    for kind, probe_id in probes:
        refused = usable_golden(root, kind, probe_id)[2]
        if refused:
            lacking.append((kind, probe_id) + refused)
    return len(probes), lacking


def write_atomically(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    try:
        if read_text(os.path.dirname(path), (os.path.basename(path),)) == text:
            return
    except (OSError, ValueError):
        pass
    handle, temporary = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".conform-")
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as f:
            f.write(text)
        os.chmod(temporary, 0o644)
        os.replace(temporary, path)
    except OSError:
        os.unlink(temporary)
        raise


def observed_probe(root, kind, probe_id, quarantine, results_dir):
    """A broken input to a nightly run cannot be evidence of variation or regression."""
    result, details, observed = examine(root, kind, probe_id, quarantine, results_dir)
    if not observed and result not in (QUARANTINED, NO_GOLDEN):
        name = probe_id if kind == PUBLIC else "a holdout probe of " + area_of(probe_id)
        raise ConformError("no usable observation for %s (%s)" % (name, result))
    return result, details


def rebaseline(root, listed, launch, requested=()):
    """Apply the Nightly record rules in tools/comparator/README.md.

    Record the first observation in STATUS.json and use all observations for list decisions.
    """
    sets = (PUBLIC, HOLDOUT)
    check_layout(root)
    probes = probe_sets(root)
    quarantine = read_quarantine(root)
    before = passing_lists(root, read_status(root))
    previous = varying_lists(root)
    known_areas = {area_of(i) for ids in probes.values() for i in ids}
    if set(requested) - known_areas:
        raise ConformError("no probes in: " + ", ".join(sorted(set(requested) - known_areas)))
    outcomes = {}
    report = Report()
    target = set()

    def observe(kind, probe_id, result):
        outcomes.setdefault((kind, probe_id), []).append(result)

    def first(session, prefix):
        target_areas = getattr(session, "target_areas", ())
        judged = run(root, prefix=prefix, holdout=True, results_dir=session.results, write=False,
                     require_observed=True, unavailable=getattr(session, "unavailable", {}))
        report.optional_skips.update(judged.optional_skips)
        report.unavailable.update(judged.unavailable)
        report.entries.extend(judged.entries)
        report.areas.update(judged.areas)
        report.ratchet.extend(judged.ratchet)
        report.moves.update(judged.moves)
        report.pending_moves.update(judged.pending_moves)
        report.overfit.extend(judged.overfit)
        report.problems.extend(judged.problems)
        report.listed = judged.listed
        target.update(target_areas)
        for entry in judged.entries:
            observe(entry["set"], entry["id"], entry["result"])

    def more(session, areas, results=None):
        unavailable = getattr(session, "unavailable", {})
        if areas & unavailable.keys():
            raise ConformError("optional library availability changed during the nightly run")
        results = session.results if results is None else results
        for kind in sets:
            for probe_id in probes[kind]:
                if area_of(probe_id) in areas:
                    try:
                        result, _ = observed_probe(root, kind, probe_id, quarantine, results)
                    except ConformError:
                        if probe_id in report.pending_moves:
                            raise ConformError("no usable observation for a moved holdout probe of " + area_of(probe_id)) from None
                        raise
                    observe(kind, probe_id, result)

    if requested:
        session = launch(areas=requested, repetitions=5)
        try:
            if len(session.repetitions) != 4:
                raise ConformError("confirmation did not produce five observations")
            for area in requested:
                first(session, area)
            for results in session.repetitions:
                more(session, set(requested) - report.optional_skips.keys(), results)
        finally:
            session.close()
    else:
        session = launch()
        try:
            first(session, None)
        finally:
            session.close()
        unlisted = set(report.areas) - listed
        if unlisted:
            for _ in range(2):
                session = launch(toolchain_only=True)
                try:
                    more(session, unlisted)
                finally:
                    session.close()
        retry = {area_of(v["id"]) for v in report.ratchet}
        retry.update(area_of(i) for ids in previous.values() for i in ids)
        for area in sorted((retry & listed & known_areas) - report.optional_skips.keys()):
            session = launch(prefix=area)
            try:
                more(session, {area})
            finally:
                session.close()

    excused = {i for i in quarantine if (not requested or area_of(i) in requested) and area_of(i) not in report.unavailable}
    passing = {kind: before[kind] - excused for kind in sets}
    varying = {kind: previous[kind].copy() for kind in sets}
    varied = set()
    stamp = datetime.now(timezone.utc).date().isoformat()
    for (kind, probe_id), results in outcomes.items():
        if kind == PUBLIC and probe_id in report.pending_moves:
            if probe_id in report.moves and all(result == PASS for result in results):
                passing[PUBLIC].add(probe_id)
                passing[HOLDOUT].discard(probe_id)
                varying[PUBLIC].pop(probe_id, None)
            else:
                report.moves.discard(probe_id)
            continue
        passes = results.count(PASS)
        fails = results.count(FAIL) + results.count(TRAP)
        if passes and fails and (probe_id in before[kind] or probe_id in previous[kind]):
            passing[kind].discard(probe_id)
            varying[kind][probe_id] = f"{probe_id} {stamp} {passes} {fails}"
            varied.add(area_of(probe_id))
        elif passes == len(results) and (probe_id not in previous[kind] or passes > 1):
            passing[kind].add(probe_id)
            varying[kind].pop(probe_id, None)
    regressed = {area_of(v["id"]) for v in report.ratchet
                 if PASS not in outcomes.get((v["set"], v["id"]), ())}
    regressed.update(area_of(i) for i in report.pending_moves - report.moves - quarantine if (PUBLIC, i) in outcomes)
    report.target_areas = target
    record(root, report, None, sets, quarantine, probes, target,
           rebaseline=(before, previous, passing, varying), scope=requested)
    report.taken_off = sorted({
        probe_id if kind == PUBLIC else area_of(probe_id)
        for kind in sets for probe_id in before[kind] & varying[kind].keys()
    })
    return report, sorted(regressed), sorted(varied)


def record(root, report, prefix, sets, quarantine, probes, target_areas=frozenset(), *, rebaseline=None, scope=()):
    """Bring the lists of passing probes and STATUS.json up to date with a plain run, whose
    results of the areas `target_areas` were written by the build for the Nashi target.

    The nightly supplies both sets' original lists and the decisions based on repeated
    observations. Ordinary records add passing probes except those on the varying list.
    Quarantined probes lose their passing lines. STATUS.json is written after the lists.
    The lists are read again under the lock to detect intervening changes."""
    conformance = os.path.join(root, "conformance")
    lock = os.open(conformance, os.O_RDONLY)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        areas = read_status(root)
        current_varying = varying_lists(root)
        if rebaseline is not None:
            original, previous, passing, varying = rebaseline
            if passing_lists(root, areas) != original:
                raise ConformError("the lists of passing probes changed during the nightly run")
            if current_varying != previous:
                raise ConformError("the lists of varying probes changed during the nightly run")
        current = passing_lists(root, areas)
        protected = set(report.unavailable)
        if rebaseline is None:
            protected.update(area for area in optional_areas(root) if area not in report.areas)
        moves = report.moves & current[HOLDOUT]
        if rebaseline is None:
            moves -= current_varying[PUBLIC].keys()
        for kind in (PUBLIC, HOLDOUT):
            if kind not in sets and not (kind == HOLDOUT and moves):
                continue
            if rebaseline is None:
                before = current[kind]
                earned = {e["id"] for e in report.entries if e["set"] == kind and e["result"] == PASS}
                if kind == PUBLIC:
                    earned -= report.pending_moves - moves
                after = (before | earned) - quarantine - current_varying[kind].keys()
                if kind == HOLDOUT:
                    after -= moves
                if protected:
                    after = {i for i in after if area_of(i) not in protected}
                    after.update(i for i in before if area_of(i) in protected)
            else:
                after = passing[kind]
                write_atomically(os.path.join(root, *VARYING_FILES[kind]), "".join(varying[kind][i] + "\n" for i in sorted(varying[kind])))
            write_atomically(os.path.join(root, *PASSING_FILES[kind]), "".join(i + "\n" for i in sorted(after)))
        areas = areas or {}
        if prefix is None or len(prefix.split("/")) <= 2:
            for selected in scope or (prefix,):
                update_status(areas, report, selected, sets, probes, target_areas)
        write_atomically(os.path.join(root, *STATUS_FILE), json.dumps(render_status(areas), indent=1, sort_keys=True) + "\n")
    finally:
        os.close(lock)


def is_counts(value):
    if type(value) is not dict or set(value) != set(empty_counts()):
        return False
    if any(type(v) is not int or v < 0 for v in value.values()):
        return False
    return value["total"] > 0 and value["total"] == sum(value[result.lower()] for result in RESULTS)


def passing_lists(root, status, secret=False):
    """The ids of both lists of passing probes, by set, given the counts `read_status` read. A list
    that is missing is empty unless STATUS.json records a run that wrote it; then it is an error,
    since what the list held cannot be told. harness/oracle-daemon reads the lists with this too."""
    listed = {}
    for kind in (PUBLIC, HOLDOUT):
        listed[kind] = read_id_list(root, PASSING_FILES[kind], secret=secret or kind == HOLDOUT)
        if listed[kind] is None:
            if status is not None and (kind == PUBLIC or any(HOLDOUT in by_set for by_set in status.values())):
                raise ConformError("%s is missing though STATUS.json records a run that wrote it; the ratchet cannot be checked without it"
                                   % "/".join(PASSING_FILES[kind]))
            listed[kind] = set()
    return listed


def reporting_kind(kind, probe_id, held_passing):
    """An id remains sealed in diagnostics until its holdout passing line is transferred."""
    return HOLDOUT if probe_id in held_passing else kind


def held_passing_ids(root):
    return read_id_list(root, PASSING_FILES[HOLDOUT], secret=True) or set()


def read_status(root):
    """The counts of STATUS.json as area -> {set: counts}, or None if there is no STATUS.json; an
    area whose counts were obtained on the build for the Nashi target has the member BUILD
    beside its sets. A file that is not exactly what `render_status` writes for those counts
    and marks is an error."""
    label = "/".join(STATUS_FILE)
    try:
        text = read_text(root, STATUS_FILE)
        document = None if text is None else compare.loads(text)
    except (OSError, ValueError, RecursionError) as error:
        raise ConformError("%s cannot be read: %s" % (label, getattr(error, "strerror", None) or error))
    if text is None:
        return None
    areas = {}
    modules = document.get("modules") if type(document) is dict else None
    usable = type(modules) is dict
    for module, entry in modules.items() if usable else ():
        by_area = entry.get("areas") if type(entry) is dict else None
        if type(by_area) is not dict or not by_area:
            usable = False
            break
        for name, by_set in by_area.items():
            area = "%s/%s" % (module, name)
            if (not AREA.match(area) or type(by_set) is not dict or not set(by_set) & {PUBLIC, HOLDOUT} or set(by_set) - {PUBLIC, HOLDOUT, BUILD}
                    or not all(is_counts(by_set[kind]) for kind in (PUBLIC, HOLDOUT) if kind in by_set)
                    or (BUILD in by_set and (type(by_set[BUILD]) is not str or by_set[BUILD] != TARGET_BUILD))):
                usable = False
            areas[area] = by_set
    canonical = lambda value: json.dumps(value, sort_keys=True, default=str)
    if not usable or canonical(render_status(areas)) != canonical(document):
        raise ConformError("%s is not what the comparator writes; restore it from git or delete it together with the lists of passing probes" % label)
    return areas


def update_status(areas, report, prefix, sets, probes, target_areas=frozenset()):
    """Replace the counts of exactly the areas and sets a run judged in full, and mark each of
    those areas with the build its results were written by: BUILD for one of `target_areas`,
    no mark for any other. The holdout counts of an area judged without its holdout are kept as
    the record of the last holdout run, unless the number of holdout probes has changed since or
    that run was on the other build, either of which makes that record wrong. An area the run
    did not judge in full keeps its counts and its mark."""
    for area in set(areas) | set(report.areas):
        if area in report.optional_skips or not matches(area, prefix):
            continue
        by_set = areas.setdefault(area, {})
        build = TARGET_BUILD if area in target_areas else None
        if by_set.get(BUILD) != build:
            if HOLDOUT not in sets:
                by_set.pop(HOLDOUT, None)
            by_set.pop(BUILD, None)
            if build is not None:
                by_set[BUILD] = build
        for kind in sets:
            counts = report.areas.get(area, {}).get(kind)
            if counts and counts["total"]:
                by_set[kind] = counts
            else:
                by_set.pop(kind, None)
        if HOLDOUT not in sets and HOLDOUT in by_set:
            if by_set[HOLDOUT]["total"] != sum(1 for probe_id in probes[HOLDOUT] if area_of(probe_id) == area):
                del by_set[HOLDOUT]
        if not set(by_set) & {PUBLIC, HOLDOUT}:
            del areas[area]


def render_status(areas):
    """The STATUS.json document: "total" and the counts of a module are the public probes, which
    is what tools/readme-status shows; the holdout is counted apart. An area carries its mark
    of the build (BUILD) as `areas` holds it, and no module and no total has one."""
    modules = {}
    totals = {PUBLIC: empty_counts(), HOLDOUT: empty_counts()}
    for area in sorted(areas):
        module, name = area.split("/")
        entry = modules.setdefault(module, dict(empty_counts(), holdout=empty_counts(), areas={}))
        entry["areas"][name] = areas[area]
        for kind in (PUBLIC, HOLDOUT):
            if kind not in areas[area]:
                continue
            counts = areas[area][kind]
            for key in totals[kind]:
                (entry if kind == PUBLIC else entry["holdout"])[key] += counts[key]
                totals[kind][key] += counts[key]
    return {"total": totals[PUBLIC], "holdout_total": totals[HOLDOUT], "modules": modules}


def check_discard_history(root, probe_id):
    """Check both sets in every ancestor, including sides of merges that lost their changes.
    Read each distinct passing list once. Neither git diagnostics nor blob text may escape."""
    unreadable = "the history of the branch and main cannot be read"
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}

    def git(*args):
        try:
            done = subprocess.run(["git", "--no-replace-objects", "-C", root, *args], env=env,
                                  stdin=subprocess.DEVNULL, capture_output=True, timeout=120)
        except (OSError, subprocess.TimeoutExpired):
            raise ConformError(unreadable)
        if done.returncode or done.stderr:
            raise ConformError(unreadable)
        return done.stdout

    if git("rev-parse", "--show-prefix", "--is-shallow-repository") != b"\nfalse\n":
        raise ConformError(unreadable)
    lists = {"/".join(parts) for parts in PASSING_FILES.values()}
    goldens = {"/".join(parts) + "/" + probe_id + ".json" for parts in GOLDEN_DIRS.values()}
    paths = [":(literal,icase)" + path for path in sorted(lists | goldens)]
    changes = git("log", "--full-history", "--root", "-m", "--format=", "--raw", "--no-abbrev",
                  "--no-renames", "--no-color", "--no-ext-diff", "HEAD", "refs/heads/main", "--", *paths)
    blobs = set()
    for change in changes.splitlines():
        try:
            header, path = change.decode("ascii").split("\t")
            _, mode, _, blob, action = header.split()
        except ValueError:
            raise ConformError(unreadable)
        if path in goldens:
            raise ConformError("a golden was in the history of the branch or main")
        if path not in lists or action not in ("A", "M", "D") or mode not in ("000000", "100644", "100755"):
            raise ConformError(unreadable)
        if action != "D":
            blobs.add(blob)
    for blob in blobs:
        try:
            if int(git("cat-file", "-s", blob)) > MAX_FILE_BYTES:
                raise ConformError(unreadable)
            text = git("cat-file", "blob", blob).decode("utf-8")
            listed = parse_id_list(text, "historical passing list", secret=True)
        except (ValueError, ConformError):
            raise ConformError(unreadable)
        if probe_id in listed:
            raise ConformError("the history lists it as passing on the branch or main")


def discard(root, probe_id, forget, *, cache_only=False):
    """Discard under §2.3 item 3. Only a quarantine line allows a missing source or an
    unconditional cache removal. Remove that line last so an interrupted discard can resume."""
    if type(probe_id) is not str or not PROBE_ID.match(probe_id):
        raise ConformError("--discard takes one probe id <Module>/<Area>/<name>")
    check_layout(root)
    name = tuple(probe_id.split("/"))
    # A supervised cache call repeats these checks while the requesting discard holds the lock.
    lock = None if cache_only else os.open(os.path.join(root, "conformance"), os.O_RDONLY)
    try:
        if lock is not None:
            fcntl.flock(lock, fcntl.LOCK_EX)
        holders = [kind for kind in (PUBLIC, HOLDOUT) if probe_id in discover(root, kind)]
        if len(holders) > 1:
            raise ConformError("the probe is not discarded: its id exists in both the public set and the holdout")
        # A holdout probe can still have a line in a public list from before it moved.
        quarantines = quarantine_lists(root, secret=PUBLIC not in holders)
        listing = next((QUARANTINE_FILES[kind] for kind, ids in quarantines.items() if probe_id in ids), None)
        try:
            status = read_status(root) if listing is None else None
        except ConformError:
            # A JSON diagnostic can quote an arbitrary key from the input.
            raise ConformError("conformance/STATUS.json cannot be read to check the passing lists")
        listed = passing_lists(root, status, secret=True)
        golden = name[:2] + (name[2] + ".json",)
        for kind in (PUBLIC, HOLDOUT):
            if probe_id in listed[kind]:
                raise ConformError("the probe is not discarded: it is listed as passing, and a listed probe never leaves the "
                                   "ratchet by being deleted (PROMPT.md §2.3 item 4)")
            try:
                present = locate(root, GOLDEN_DIRS[kind] + golden) is not None
            except ValueError:
                present = True  # any entry in the way of a golden prevents discard
            if present or other_spelling(os.path.join(root, *GOLDEN_DIRS[kind]), golden):
                raise ConformError("the probe is not discarded: a golden is there under its id, which says that its runs on the "
                                   "Mac agreed; a probe with a golden is fixed, not deleted (PROMPT.md §2.3 item 3)")
        digest = None
        if listing is None:
            try:
                source = read_bytes(root, PROBE_DIRS[holders[0]] + name[:2] + (name[2] + SUFFIX,)) if holders else None
                if source is None:
                    raise ConformError("there is no probe source")
                digest = hashlib.sha256(source).hexdigest()
                check_discard_history(root, probe_id)
            except ValueError:
                raise ConformError("the probe is not discarded: its source cannot be read")
            except ConformError as error:
                raise ConformError("the probe is not discarded: %s does not list it, nor does %s, and %s" %
                                   ("/".join(QUARANTINE_FILES[PUBLIC]), "/".join(QUARANTINE_FILES[HOLDOUT]), error))
        forgotten = forget(probe_id, digest)
        if cache_only:
            return forgotten
        try:
            for kind in holders:
                directory = os.path.join(root, *PROBE_DIRS[kind] + name[:2])
                os.unlink(os.path.join(directory, name[2] + SUFFIX))
                for emptied in (directory, os.path.dirname(directory)):
                    try:
                        os.rmdir(emptied)
                    except OSError as error:
                        if error.errno not in (errno.ENOTEMPTY, errno.EEXIST):
                            raise
                        break
            if listing is not None:
                lines = read_text(root, listing).split("\n")
                kept = [line for line in lines if line.split("#", 1)[0].split()[:1] != [probe_id]]
                write_atomically(os.path.join(root, *listing), "\n".join(kept))
        except (OSError, ValueError) as error:
            if listing is None:
                raise DiscardFailed("the discard stopped half-way after clearing the cache (%s)" % type(error).__name__)
            raise DiscardFailed("the discard stopped half-way (%s); the probe is still quarantined, and running the command "
                                "again carries it on" % (getattr(error, "strerror", None) or error))
    finally:
        if lock is not None:
            os.close(lock)
    return {"source": bool(holders), "cache": forgotten, "list": listing}


def move_quarantine(root):
    """Moves the lines of conformance/quarantine.txt that name holdout probes, as an oracle that
    wrote every quarantine line there left them, to the holdout's quarantine list (§7.4): each
    line is appended there as it is, unless that list holds its id already, and then leaves the
    public list. The holdout's list is written first, so a move that stopped half-way leaves the
    line in both lists, and running it again carries it on. Returns how many lines left the
    public list; no message names one."""
    check_layout(root)
    lock = os.open(os.path.join(root, "conformance"), os.O_RDONLY)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        held = set(discover(root, HOLDOUT, required=False))
        # Its words may be the holdout's: no diagnostic quotes one.
        read_id_list(root, QUARANTINE_FILES[PUBLIC], secret=True)
        listed = read_id_list(root, QUARANTINE_FILES[HOLDOUT], secret=True) or set()
        try:
            public = read_text(root, QUARANTINE_FILES[PUBLIC])
            secret = read_text(root, QUARANTINE_FILES[HOLDOUT]) or ""
        except (OSError, ValueError) as error:
            raise ConformError("a quarantine list cannot be read: %s" % (getattr(error, "strerror", None) or error))
        if public is None:
            return 0
        first = lambda line: (line.split("#", 1)[0].split() or [None])[0]
        lines = public.split("\n")
        moving = [line for line in lines if first(line) in held]
        if not moving:
            return 0
        added = [line for line in moving if first(line) not in listed]
        try:
            if added:
                write_atomically(os.path.join(root, *QUARANTINE_FILES[HOLDOUT]),
                                 secret + ("\n" if secret and not secret.endswith("\n") else "") + "".join(line + "\n" for line in added))
            write_atomically(os.path.join(root, *QUARANTINE_FILES[PUBLIC]), "\n".join(line for line in lines if first(line) not in held))
        except OSError as error:
            raise ConformError("the move stopped half-way (%s); running the command again carries it on" % error.strerror)
    finally:
        os.close(lock)
    return len(moving)
