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
Exit 0: passes. 1: refused. 2: the check itself failed."""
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
            raise Failed("the directory %s of an assets.json cannot be read" % directory)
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


def file_refusals(names, contents):
    """[(directory, reason)] of staged files that are named like an asset or are one, and that main
    does not hold under that name or with that content."""
    found = []
    if not names and not contents:
        return found
    blobs, bases = set(), set()
    for entry in filter(None, git("ls-tree", "-r", "--full-tree", "-z", "refs/heads/main").split(b"\0")):
        meta, path = entry.split(b"\t", 1)
        blobs.add(meta.split()[2])
        bases.add(os.path.basename(os.fsdecode(path)))
    staged = git("diff", "--cached", "--name-only", "--no-renames", "--diff-filter=d", "-z")
    for name in filter(None, staged.split(b"\0")):
        path = os.fsdecode(name)
        where = os.path.dirname(path) or "."
        base = os.path.basename(path)
        if base in names and base not in bases:
            found.append((where, "a file named like a file of a private app's assets"))
        entry = git("ls-files", "--stage", "-z", "--", ":(top,literal)" + path).split(b" ")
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
    """(paths of the Swift files, names the other files of every private clone may declare, lower-case
    names of asset sets), or None when a clone may declare names that cannot be read here."""
    paths, names, assets = [], set(), set()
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
                    elif suffix == ".swift":
                        paths.append(path)
                    elif suffix not in PROSE_AND_MEDIA:
                        with open(path, "rb") as f:
                            text = decode(f.read())
                        if text is None:
                            return None
                        names.update(re.findall(r"\w+", text))
                except OSError as error:
                    raise Failed("a file of a private app's clone cannot be read (%s)" % type(error).__name__)
    return paths, names, assets


def declared_names(paths):
    """The names the Swift files declare, or None when one of them cannot be parsed."""
    toolchain = os.environ.get("NASHI_TOOLCHAIN")
    swiftc = os.path.join(toolchain, "usr", "bin", "swiftc") if toolchain else shutil.which("swiftc")
    if not swiftc or not os.path.isfile(swiftc):
        raise Failed("there is no swiftc to read the declarations of a private app with")
    libraries = os.path.join(os.path.dirname(os.path.dirname(os.path.realpath(swiftc))), "lib", "swift", "host")
    modules = os.path.join(os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), "nashi-declared-names")
    source = os.path.join(os.path.dirname(os.path.abspath(__file__)), "declared_names.swift")
    with tempfile.TemporaryDirectory() as scratch:
        reader = os.path.join(scratch, "declared-names")
        built = subprocess.run([swiftc, "-module-cache-path", modules, "-I", libraries, "-L", libraries,
                                "-lSwiftSyntax", "-lSwiftParser", "-Xlinker", "-rpath", "-Xlinker", libraries,
                                "-o", reader, source], capture_output=True, timeout=COMPILE_SECONDS)
        if built.returncode != 0:
            raise Failed("swiftc of harness/declared_names.swift exited %d" % built.returncode)
        done = subprocess.run([reader], input=b"".join(os.fsencode(p) + b"\0" for p in paths), capture_output=True,
                              timeout=COMPILE_SECONDS)
    if done.returncode == 1:
        return None
    if done.returncode != 0:
        raise Failed("the reader of declarations exited %d" % done.returncode)
    return set(done.stdout.decode("utf-8").split("\n"))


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


def documented_members(module, texts):
    """Those of the texts that the index's api-docs file of the module documents as a member of a
    type, the type with a page of its own."""
    done = subprocess.run(["git", "cat-file", "blob", ":api-docs/%s.json" % module], capture_output=True)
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


def free_names(root, blocks, texts):
    """{module: the texts that are free in that module's places}."""
    modules = {module_of(place) for place, _, _ in blocks} - {None}
    free = {module: documented_members(module, texts) for module in modules}
    if not any(free.values()):
        return {}
    sources = clone_sources(root)
    declared = None if sources is None else declared_names(sources[0])
    if declared is None:
        sys.stderr.write("private-text: no Apple name is free: a source of a private app cannot be read for its "
                         "declarations.\n")
        return {}
    _, others, assets = sources
    declared |= others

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


def check(message_file):
    root = os.path.dirname(os.fsdecode(git("rev-parse", "--path-format=absolute", "--git-common-dir").rstrip(b"\n")))
    here = os.fsdecode(git("rev-parse", "--path-format=absolute", "--show-toplevel").rstrip(b"\n"))
    names, asset_texts, contents = scenario_assets_of(root, sorted({root, here}))
    files = clone_files(root) + asset_texts
    if not files and not names and not contents:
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
    free = free_names(root, blocks, texts)
    pattern = names_in(names)
    named = {m[1] for _, _, lines in blocks for line in lines for m in pattern.finditer(line)} if pattern else set()
    for paths in STAGES:
        held_lines, held_texts = held_on_main(counting, texts, paths)
        counting -= held_lines
        texts -= held_texts
        named -= held_on_main(set(), named, paths)[1] if named else set()
        found = refusals(blocks, clone, positions, counting, texts, free, named, pattern)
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
    for where, reason in file_refusals(names, contents):
        found.setdefault((where, reason), set())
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
        lines = "lines %s: " % ranges(numbers) if numbers else ""
        sys.stderr.write("private-text: %s: %s%s\n" % (printable, lines, reason))
    sys.stderr.write("private-text: write your own text in their place; invent fixtures from public documentation.\n")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
