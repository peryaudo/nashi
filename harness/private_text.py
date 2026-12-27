#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""private_text.py <message file>: refuses the commit git is about to make when it carries text of a
private app (PROMPT.md §2.4, §9.2). harness/git-hooks/commit-msg runs it in a worker's session.

A private app is one of PRIVATE_APPS or one that apps/PINS.json of the root checkout marks
`"private": true`; its clone is apps/<name>/src there. Without a clone the check passes.

The lines the commit adds, and its message, are refused for
  - three or more consecutive lines that stand in a file of the clone in the same order;
  - a Swift type name, or another Swift declaration name with at least two words and 12 letters;
  - a quoted text of 20 characters or more that stands in the clone;
  - Japanese text of 6 characters or more that stands in the clone, digits, Latin letters and
    spaces in it included.
Lines are compared without their outer white space. A line or text that a file on main holds does
not count, and neither does an empty line. The output names files and line numbers, never a text.

What the assets.json files of a private app's scenarios name (oracle/README.md, "Assets") is its text
too (harness/app-recordings.md, "Files the repository leaves out"): the names of those files and
directories, the lines of the text files among them, and the files themselves. A refusal that rests
on a name prints the directory of the committed file and not the name.

The documented name of a member of an Apple type is free (ADR-0371): a quoted text that is, whole,
the `name` of an entry of the index's api-docs/<Module>.json, a type and a member joined by dots,
when the entry and an entry of the type have their own pages under
developer.apple.com/documentation/<module>/ and no private clone declares the type or anything with
the member's base name. harness/declared_names.swift (swift-syntax) reads the declarations of Swift;
every identifier of another text file but prose counts as declared, and so does an asset set's name. It is
free as the value of `name` in that file and in the module's .md files under docs/spec/ and
docs/known-gaps/. What cannot be read or parsed frees nothing.
See harness/private-text.md, declaration reader protocol version 1.
Exit 0: passes. 1: refused. 2: the check itself failed."""
from dataclasses import dataclass
from functools import cached_property
import bisect
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import unicodedata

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
MEMBER_NAME = re.compile(r"(?:[A-Za-z_]\w*\.)+[A-Za-z_]\w*(?:\((?:[A-Za-z_]\w*:)*\))?", re.ASCII)
API_DOCS = re.compile(r"api-docs/([A-Za-z0-9]+)\.json")
DOCUMENT = re.compile(r"docs/(?:spec|known-gaps)/([A-Za-z0-9]+)/.+\.md", re.DOTALL)
NAME_LINE = re.compile(r'\s*"name"\s*:\s*"([^"\\]*)"\s*,?\s*')
# Sources whose names cannot be read: the C family, and models that Xcode derives other names from.
UNREAD_SOURCES = (".c", ".h", ".m", ".mm", ".cc", ".cpp", ".cxx", ".hh", ".hpp", ".metal",
                  ".xcdatamodel", ".xcdatamodeld", ".intentdefinition", ".mlmodel", ".mlpackage")
# Files that declare nothing: prose and media.
PROSE_AND_MEDIA = (".md", ".markdown", ".txt", ".png", ".jpg", ".jpeg", ".gif", ".webp", ".heic", ".tiff", ".bmp",
                   ".icns", ".pdf", ".ttf", ".otf", ".ttc", ".woff", ".woff2", ".mp3", ".m4a", ".wav", ".aac",
                   ".caf", ".aiff", ".mp4", ".mov", ".ogg")
# Directories of an asset catalog whose name Xcode makes a member of.
ASSET_SETS = (".colorset", ".imageset", ".symbolset")
COMPILE_SECONDS = 180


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


# A shorter name, or a shorter name without its suffix, is taken for an ordinary word.
MIN_NAME, MIN_STEM = 5, 8
# Files of the assets whose lines are compared like a clone's.
TEXT_ASSETS = (".csv", ".html", ".js", ".json", ".lrc", ".md", ".plist", ".srt", ".strings", ".svg", ".txt", ".vtt",
               ".xml", ".yaml", ".yml")


def assets_directories(records):
    """The directories that the assets.json files of these scenario directories name, as
    harness/scenario_assets.py reads them. It runs apart: -I, as the hook runs this file, leaves the
    script's directory off the module path."""
    if not records:
        return set()
    reader = os.path.join(os.path.dirname(os.path.abspath(__file__)), "scenario_assets.py")
    done = subprocess.run([sys.executable, "-I", reader, *records], capture_output=True, timeout=COMPILE_SECONDS)
    if done.returncode:
        raise Failed("assets.json of a private app cannot be read (exit %d)" % done.returncode)
    return set(filter(None, os.fsdecode(done.stdout).split("\0")))


def scenario_assets_of(root, tops):
    """(names, texts, {size: digests}) of what the assets.json files of the private apps' scenarios
    name, as the checkouts `tops` hold them."""
    names, texts, contents, records = set(), [], {}, []
    for top in tops:
        for app in private_apps(root):
            scenarios = os.path.join(top, "apps", app, "private", "scenarios")
            if not os.path.isdir(scenarios):
                continue
            try:
                for scenario in sorted(os.listdir(scenarios)):
                    directory = os.path.join(scenarios, scenario)
                    if os.path.lexists(os.path.join(directory, "assets.json")):
                        records.append(directory)
            except OSError as error:
                raise Failed("the scenarios of a private app cannot be read (%s)" % type(error).__name__)
    for directory in sorted(assets_directories(records)):
        if not os.path.isdir(directory):
            raise Failed("a directory named by an assets.json cannot be read")
        for path, subdirectories, files in os.walk(directory, onerror=raise_error):
            # Hidden entries are not laid in.
            subdirectories[:] = [d for d in subdirectories if not d.startswith(".")]
            files[:] = [f for f in files if not f.startswith(".")]
            for entry in subdirectories + files:
                for name in (unicodedata.normalize(form, entry) for form in ("NFC", "NFD")):
                    if len(name) >= MIN_NAME:
                        names.add(name)
                    stem = os.path.splitext(name)[0]
                    if entry in files and len(stem) >= MIN_STEM:
                        names.add(stem)
            for file in files:
                whole = os.path.join(path, file)
                try:
                    if not stat.S_ISREG(os.lstat(whole).st_mode):
                        continue
                    with open(whole, "rb") as f:
                        data = f.read()
                except OSError as error:
                    raise Failed("a file of an assets directory cannot be read (%s)" % type(error).__name__)
                if data:
                    contents.setdefault(len(data), set()).add(hashlib.sha256(data).hexdigest())
                if os.path.splitext(file)[1].lower() in TEXT_ASSETS:
                    text = decode(data)
                    if text is not None:
                        texts.append(text)
    return names, texts, contents


def names_in(names):
    """The pattern that finds one of the names as a word of its own."""
    if not names:
        return None
    ascii_word = "A-Za-z0-9_"
    whole = "|".join(
        ("(?<![%s])" % ascii_word if re.match("[%s]" % ascii_word, name[0]) else "") + re.escape(name)
        + ("(?![%s])" % ascii_word if re.match("[%s]" % ascii_word, name[-1]) else "")
        for name in sorted(names, key=len, reverse=True))
    return re.compile("(?=(%s))" % whole)


def file_refusals(names, contents, change):
    """[(directory, reason)] of staged files that are named like an asset or are one, and that main
    does not hold under that name or with that content."""
    found = []
    if not names and not contents:
        return found
    blobs, bases = set(), set()
    for entry in filter(None, git("ls-tree", "-r", "--full-tree", "-z", change.baseline).split(b"\0")):
        meta, path = entry.split(b"\t", 1)
        blobs.add(meta.split()[2])
        bases.add(os.path.basename(os.fsdecode(path)))
    staged = change.paths()
    for name in filter(None, staged.split(b"\0")):
        path = os.fsdecode(name)
        where = os.path.dirname(path) or "."
        base = os.path.basename(path)
        if base in names and base not in bases:
            found.append((where, "a file named like a file of a private app's assets"))
        entry = change.entry(path)
        if len(entry) < 2 or entry[0] == b"160000" or entry[1] in blobs:
            continue
        blob = entry[1].decode()
        size = int(git("cat-file", "-s", blob))
        if size in contents and hashlib.sha256(git("cat-file", "blob", blob)).hexdigest() in contents[size]:
            found.append((where, "a file of a private app's assets"))
    return found


def asset_names(stem):
    """The lower-case forms of the member Xcode may make of an asset set's name."""
    name = re.sub(r"[\W_]", "", stem).lower()
    return {name, name.removesuffix("color"), name.removesuffix("image")}


def clone_sources(root):
    """Names other sources and asset sets may declare, or None for an unknown source."""
    names, assets = set(), set()
    for app in private_apps(root):
        clone = os.path.join(root, "apps", app, "src")
        if not os.path.lexists(clone):
            continue
        inside = os.path.realpath(clone) + os.sep
        for directory, subdirectories, files in os.walk(clone, onerror=raise_error):
            subdirectories[:] = [d for d in subdirectories if d != ".git"]
            for entry in subdirectories + files:
                path = os.path.join(directory, entry)
                stem, suffix = os.path.splitext(entry)
                suffix = suffix.lower()
                if entry == ".git" or entry == ".DS_Store":
                    continue
                if suffix in UNREAD_SOURCES:
                    return None
                try:
                    mode = os.lstat(path).st_mode
                    if stat.S_ISLNK(mode):
                        # What a link inside the clone leads to is read where it stands.
                        if not (os.path.realpath(path) + os.sep).startswith(inside):
                            return None
                    elif stat.S_ISDIR(mode):
                        if suffix in ASSET_SETS:
                            assets |= asset_names(stem)
                    elif not stat.S_ISREG(mode):
                        return None
                    elif suffix != ".swift" and suffix not in PROSE_AND_MEDIA:
                        with open(path, "rb") as f:
                            text = decode(f.read())
                        if text is None:
                            return None
                        names.update(re.findall(r"\w+", text))
                except OSError as error:
                    raise Failed("a file of a private app's clone cannot be read (%s)" % type(error).__name__)
    return names, assets


def swift_files(root):
    for app in private_apps(root):
        clone = os.path.join(root, "apps", app, "src")
        if not os.path.lexists(clone):
            continue
        for directory, subdirectories, files in os.walk(clone, onerror=raise_error):
            subdirectories[:] = [name for name in subdirectories if name != ".git"]
            for name in files:
                path = os.path.join(directory, name)
                if name.lower().endswith(".swift") and stat.S_ISREG(os.lstat(path).st_mode):
                    yield path


def declared_names(paths):
    """The names the Swift files declare, or None when one of them cannot be parsed."""
    if not paths:
        return set(), set()
    toolchain = os.environ.get("NASHI_TOOLCHAIN")
    swiftc = os.path.join(toolchain, "usr", "bin", "swiftc") if toolchain else shutil.which("swiftc")
    if not swiftc or not os.path.isfile(swiftc):
        raise Failed("there is no swiftc to read the declarations of a private app with")
    libraries = os.path.join(os.path.dirname(os.path.dirname(os.path.realpath(swiftc))), "lib", "swift", "host")
    cache = os.path.join(os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"),
                         "nashi-declared-names")
    source = os.path.join(os.path.dirname(os.path.abspath(__file__)), "declared_names.swift")
    with open(source, "rb") as f:
        identity = hashlib.sha256(f.read())
    suffix = ".dylib" if sys.platform == "darwin" else ".so"
    for path in (swiftc, *(os.path.join(libraries, "lib" + name + suffix)
                           for name in ("SwiftSyntax", "SwiftParser"))):
        identity.update(os.fsencode(os.path.realpath(path)))
        tool = os.stat(path)
        identity.update(str((tool.st_ino, tool.st_size, tool.st_mtime_ns)).encode("ascii"))
    reader = os.path.join(cache, identity.hexdigest())
    os.makedirs(cache, exist_ok=True)
    if not os.path.isfile(reader):
        with tempfile.TemporaryDirectory(dir=cache) as scratch:
            executable = os.path.join(scratch, "declared-names")
            built = subprocess.run([swiftc, "-module-cache-path", cache, "-I", libraries, "-L", libraries,
                                    "-lSwiftSyntax", "-lSwiftParser", "-Xlinker", "-rpath", "-Xlinker", libraries,
                                    "-o", executable, source], capture_output=True, timeout=COMPILE_SECONDS)
            if built.returncode != 0:
                raise Failed("swiftc of harness/declared_names.swift exited %d" % built.returncode)
            os.replace(executable, reader)
    done = subprocess.run([reader], input=b"".join(os.fsencode(p) + b"\0" for p in paths), capture_output=True,
                          timeout=COMPILE_SECONDS)
    if done.returncode == 1:
        return None
    if done.returncode != 0:
        raise Failed("the reader of declarations exited %d" % done.returncode)
    types, names = set(), set()
    for line in done.stdout.decode("utf-8").splitlines():
        kind, tab, name = line.partition("\t")
        if not tab or kind not in ("type", "other") or not name or name in names:
            raise Failed("invalid declaration reader output")
        names.add(name)
        if kind == "type":
            types.add(name)
    return types, names


def unique_keys(pairs):
    found = dict(pairs)
    if len(found) != len(pairs):
        raise ValueError("a key stands twice")
    return found


def own_page(name, url, module):
    """Whether url is the page under the module's documentation that spells name."""
    prefix = "https://developer.apple.com/documentation/%s/" % module.lower()
    path = name.replace(".", "/").lower()
    return (isinstance(url, str) and url.startswith(prefix)
            and re.fullmatch(re.escape(path) + r"(?:-[0-9a-z]{3,6})?", url[len(prefix):]) is not None)


def documented_members(module, texts, change):
    """Those of the texts that the index's api-docs file of the module documents as a member of a
    type, the type with a page of its own."""
    done = subprocess.run(["git", "cat-file", "blob", change.blob("api-docs/%s.json" % module)], capture_output=True)
    if done.returncode != 0:
        return set()
    try:
        data = json.loads(done.stdout.decode("utf-8"), object_pairs_hook=unique_keys)
        if data["module"] != module:
            return set()
        pages = {}
        for entry in data["symbols"]:
            pages.setdefault(entry["name"], []).append(entry.get("url"))
    except (ValueError, KeyError, TypeError, AttributeError, RecursionError):
        return set()

    def documented(name):
        return any(own_page(name, url, module) for url in pages.get(name, ()))

    return {text for text in texts if MEMBER_NAME.fullmatch(text) and documented(text)
            and documented(text.split("(")[0].rpartition(".")[0])}


def module_of(place):
    found = None if place == MESSAGE else API_DOCS.fullmatch(place) or DOCUMENT.fullmatch(place)
    return found and found[1]


def free_names(clone, blocks, texts, change):
    """{module: the texts that are free in that module's places}."""
    texts = {text for text in texts if MEMBER_NAME.fullmatch(text)}
    if not texts:
        return {}
    modules = {module_of(place) for place, _, _ in blocks} - {None}
    free = {module: documented_members(module, texts, change) for module in modules}
    if not any(free.values()):
        return {}
    sources = clone.sources
    declared = None if sources is None else clone.declarations
    if declared is None:
        sys.stderr.write("private-text: no Apple name is free: a source of a private app cannot be read for its "
                         "declarations.\n")
        return {}
    others, assets = sources
    declared = declared[1] | others

    def undeclared(name):
        return not any(part in declared or part.lower() in assets for part in name.split("(")[0].split("."))

    return {module: set(filter(undeclared, names)) for module, names in free.items()}


def freed(place, line, quoted, free):
    """Those of the line's quoted texts that are free where the line stands."""
    names = free.get(module_of(place), set())
    if names and API_DOCS.fullmatch(place):
        value = NAME_LINE.fullmatch(line)
        names = names & {value[1]} if value else set()
    return {name for name in names & quoted if not any(name != text and name in text for text in quoted)}


def split_lines(data):
    lines = data.decode("utf-8", "replace").split("\n")
    return lines[:-1] if lines[-1] == "" else lines


@dataclass(frozen=True)
class Change:
    baseline: str = "refs/heads/main"
    commit: str = ""
    parent: str = ""

    def diff(self, *args):
        revisions = [self.parent, self.commit] if self.commit else ["--cached"]
        return git("diff", *revisions, "--no-renames", *args)

    def paths(self, paths=()):
        return self.diff("--name-only", "--diff-filter=d", "-z", "--", *paths)

    def blob(self, path):
        return self.commit + ":" + path

    def entry(self, path):
        literal = ":(top,literal)" + path
        if self.commit:
            raw = git("ls-tree", "-z", self.commit, "--", literal)
            mode, _, blob = raw.split(b"\t", 1)[0].split()
            return mode, blob
        return git("ls-files", "--stage", "-z", "--", literal).split(b" ")

    def message(self):
        return git("show", "-s", "--format=%B", self.commit)


def added_blocks(message, change, names):
    """The commit message and each run of consecutive added lines."""
    blocks = [(MESSAGE, 1, split_lines(message))]
    for name in filter(None, names.split(b"\0")):
        path = os.fsdecode(name)
        diff = change.diff("--no-ext-diff", "--no-textconv", "--no-color", "--text",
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


def held_on_main(lines, texts, paths, baseline):
    """Those of the lines (stripped, compared whole) and texts (anywhere in a line) that stand in
    the files of main under paths."""
    patterns = [r"^\s*(?:%s)\s*$" % a for a in alternations(sorted(lines))]
    patterns += ["(?:%s)" % a for a in alternations(sorted(texts))]
    if not patterns:
        return set(), set()
    found = subprocess.run(["git", "grep", "-h", "-I", "--no-color", "-P", "-f", "-", baseline, "--", *paths],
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


def refusals(blocks, clone, positions, counting, texts, free, names, pattern):
    found = {}
    for place, first, lines in blocks:
        stripped = [line.strip() for line in lines]
        for i in line_runs(stripped, clone, positions, counting):
            found.setdefault((place, "three or more lines in the app's order"), set()).add(first + i)
        for i, line in enumerate(lines):
            quoted = quoted_texts(line)
            if pattern and any(match[1] in names for match in pattern.finditer(line)):
                found.setdefault((place, "the name of a file of the app's assets"), set()).add(first + i)
            for reason, held in (("a quoted text of the app", quoted - freed(place, line, quoted, free)),
                                 ("Japanese text of the app", japanese_texts(line))):
                if held & texts:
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


class Clone:
    def __init__(self, root, here):
        self.root = root
        self.asset_names, asset_texts, self.contents = scenario_assets_of(root, sorted({root, here}))
        self.files = clone_files(root) + asset_texts
        self.whole = "\0".join(self.files)

    @cached_property
    def sources(self):
        return clone_sources(self.root)

    @cached_property
    def swift_paths(self):
        return list(swift_files(self.root))

    @cached_property
    def declarations(self):
        return declared_names(self.swift_paths)

    @property
    def has_material(self):
        return bool(self.files or self.asset_names or self.contents or self.swift_paths)

    @cached_property
    def words(self):
        return set(WORD.findall(self.whole))


def current_clone():
    root = os.path.dirname(os.fsdecode(git("rev-parse", "--path-format=absolute", "--git-common-dir").rstrip(b"\n")))
    here = os.fsdecode(git("rev-parse", "--path-format=absolute", "--show-toplevel").rstrip(b"\n"))
    return Clone(root, here)


WORD = re.compile(r"\w+")


def compound(name):
    letters = words = 0
    for previous, char, following in zip(" " + name, name, name[1:] + " "):
        if char.isalpha():
            letters += 1
            if (not previous.isalpha()
                    or (char.isupper() and (previous.islower() or following.islower()))):
                words += 1
    return words >= 2 and letters >= 12


def held_declarations(names, baseline, paths):
    if not names:
        return set()
    patterns = [r"(?<!\w)(?:%s)(?!\w)" % group for group in alternations(sorted(names))]
    done = subprocess.run(["git", "grep", "-h", "-I", "--no-color", "-P", "-f", "-", baseline, "--", *paths],
                          input="".join(p + "\n" for p in patterns).encode(), capture_output=True)
    if done.returncode not in (0, 1):
        raise Failed("git grep for declarations exited %d" % done.returncode)
    return names.intersection(WORD.findall(done.stdout.decode("utf-8", "replace")))


def unshared_declarations(clone, words, change, stages, kind=None):
    if clone.declarations is None:
        return set()
    types, declared = clone.declarations
    other = {name for name in (declared - types) & words if compound(name)}
    types = types & words
    names = {"types": types, "other declarations": other, None: types | other}
    candidates = names[kind]
    for paths in stages:
        candidates -= held_declarations(candidates, change.baseline, paths)
    return candidates


def declaration_refusals(clone, change, blocks, free, *, kind=None, stages=STAGES):
    words = {word for _, _, lines in blocks for line in lines for word in WORD.findall(line)} & clone.words
    candidates = unshared_declarations(clone, words, change, stages, kind) if words else set()
    if not candidates:
        return {}
    found = {}
    for place, first, lines in blocks:
        for number, line in enumerate(lines, first):
            if not candidates.intersection(WORD.findall(line)):
                continue
            allowed = freed(place, line, quoted_texts(line), free)
            if allowed:
                for match in sorted((match for pattern in QUOTED for match in pattern.finditer(line)
                                     if match[1] in allowed), key=lambda match: match.start(), reverse=True):
                    start, end = match.span(1)
                    line = line[:start] + " " * (end - start) + line[end:]
            if candidates.intersection(WORD.findall(line)):
                found.setdefault((place, "a declaration of the private app"), set()).add(number)
    return found


def check_blocks(clone, change, blocks):
    names, contents = clone.asset_names, clone.contents
    files = clone.files
    added = {line.strip() for _, _, lines in blocks for line in lines} - {""}
    clone_lines = [[line.strip() for line in text.split("\n")] for text in files]
    positions = {}
    for file, lines in enumerate(clone_lines):
        for at, line in enumerate(lines):
            if line in added:
                positions.setdefault(line, []).append((file, at))
    counting = {line for line in added if line in positions}
    whole = clone.whole
    texts = {t for _, _, lines in blocks for line in lines for t in quoted_texts(line) | japanese_texts(line)
             if t in whole}
    free = free_names(clone, blocks, texts, change)
    declarations = declaration_refusals(clone, change, blocks, free)
    pattern = names_in(names)
    named = {m[1] for _, _, lines in blocks for line in lines for m in pattern.finditer(line)} if pattern else set()
    for paths in STAGES:
        held_lines, held_texts = held_on_main(counting, texts, paths, change.baseline)
        counting -= held_lines
        texts -= held_texts
        named -= held_on_main(set(), named, paths, change.baseline)[1] if named else set()
        found = refusals(blocks, clone_lines, positions, counting, texts, free, named, pattern)
        if not found:
            break
        # Only what a refusal would rest on is looked up further.
        refused = {(place, n) for (place, _), numbers in found.items() for n in numbers}
        rest = [line for place, first, lines in blocks for i, line in enumerate(lines) if (place, first + i) in refused]
        counting &= {line.strip() for line in rest}
        texts &= {t for line in rest for t in quoted_texts(line) | japanese_texts(line)}
        blocks = [(place, first, lines) for place, first, lines in blocks
                  if any((place, first + i) in refused for i in range(len(lines)))]
    # A refused file is named by its directory alone, so that no name of the assets is printed.
    found = {(os.path.dirname(place) if os.path.basename(place) in names else place, reason): numbers
             for (place, reason), numbers in found.items()}
    for where, reason in file_refusals(names, contents, change):
        found.setdefault((where, reason), set())
    found.update(declarations)
    if clone.declarations is None and not found:
        raise Failed("a Swift source of a private app cannot be read for its declarations")
    return safe_refusals(found, clone, change, STAGES)


def commits(base, tip, *options):
    revisions = [tip, "^" + base] if base else [tip]
    for record in git("rev-list", "--reverse", "--parents", *options, *revisions).decode("ascii").splitlines():
        commit, *parents = record.split()
        if not parents:
            raise Failed("a checked commit has no parent")
        yield Change(base or parents[0], commit, parents[0])


def check_range():
    clone = current_clone()
    status = 0
    if clone.has_material:
        base = git("rev-parse", "refs/heads/main").decode("ascii").strip()
        for change in commits(base, "HEAD"):
            found = check_blocks(clone, change, added_blocks(change.message(), change, change.paths()))
            if found:
                print("private-text: commit " + change.commit, file=sys.stderr)
                status = print_refusals(found)
    return status


# The public history report leaves protected probe content out of its input and output.
PUBLIC_HISTORY = (":(top,exclude)conformance/holdout", ":(top,exclude)conformance/goldens/_holdout")
AUDIT_COUNT = 500


def audit():
    clone = current_clone()
    if clone.declarations is None or not clone.declarations[0]:
        raise Failed("no Swift types could be read for the history report")
    tip = git("rev-parse", "refs/heads/main").decode("ascii").strip()
    stages = [paths + list(PUBLIC_HISTORY) for paths in STAGES]
    counts = {"types": 0, "other declarations": 0}
    checked = 0
    for change in commits("", tip, "--max-count=" + str(AUDIT_COUNT), "--first-parent"):
        blocks = added_blocks(change.message(), change, change.paths(PUBLIC_HISTORY))
        documentation = [block for block in blocks if module_of(block[0])]
        quoted = {name for _, _, lines in documentation for line in lines
                  for name in quoted_texts(line) if name in clone.whole}
        free = free_names(clone, documentation, quoted, change)
        for label in counts:
            found = declaration_refusals(clone, change, blocks, free, kind=label, stages=stages)
            counts[label] += sum(map(len, found.values()))
            for (place, _), lines in sorted(safe_refusals(found, clone, change, stages).items()):
                print(change.commit, printable_path(place), ranges(lines), label)
        checked += 1
    if checked != AUDIT_COUNT:
        raise Failed("the history report did not check 500 commits")
    print("Main tip:", tip)
    print("Commits checked:", checked)
    for label, count in counts.items():
        print(label + ":", count)
    return 0


def safe_refusals(found, clone, change, stages):
    words = {word for place, _ in found if place != MESSAGE for word in WORD.findall(place)}
    withheld = unshared_declarations(clone, words, change, stages) if words else set()
    result = {}
    for (place, reason), numbers in found.items():
        if place != MESSAGE and withheld:
            place = WORD.sub(lambda match: "[withheld]" if match[0] in withheld else match[0], place)
        result.setdefault((place, reason), set()).update(numbers)
    return result


def check(message_file):
    clone = current_clone()
    if not clone.has_material:
        return {}
    try:
        with open(message_file, "rb") as f:
            message = f.read()
    except OSError as error:
        raise Failed("the commit message cannot be read (%s)" % type(error).__name__)
    change = Change()
    return check_blocks(clone, change, added_blocks(message, change, change.paths()))


def main(argv):
    if len(argv) != 2:
        sys.stderr.write("usage: private_text.py <message file> | --range | --audit\n")
        return 2
    try:
        if argv[1] == "--range":
            return check_range()
        if argv[1] == "--audit":
            return audit()
        found = check(argv[1])
    except Failed as error:
        sys.stderr.write("private-text: cannot check the commit: %s\n" % error)
        return 2
    except Exception as error:  # A traceback could quote the text.
        sys.stderr.write("private-text: cannot check the commit (%s)\n" % type(error).__name__)
        return 2
    return print_refusals(found)


def printable_path(place):
    return place if place.isprintable() else place.encode("unicode_escape").decode()


def print_refusals(found):
    if not found:
        return 0
    sys.stderr.write("private-text: the commit is refused: it carries text of a private app (PROMPT.md §2.4, §9.2).\n")
    for (place, reason), numbers in sorted(found.items()):
        printable = printable_path(place)
        lines = "lines %s: " % ranges(numbers) if numbers else ""
        sys.stderr.write("private-text: %s: %s%s\n" % (printable, lines, reason))
    sys.stderr.write("private-text: write your own text in their place; invent fixtures from public documentation.\n")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
