# SPDX-License-Identifier: Apache-2.0
"""The public declarations item branches bring, and the landings that wait for each other.

harness/landing-clashes.md, version 1. Declarations are read with tools/swift-decls from the
Swift files a branch changes under Sources/, both sides by `git show`; names and kinds are those
of api-docs/*.json. Nothing else of a branch is read.
"""
from collections import Counter
from datetime import datetime, timezone
import fcntl
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import time

from land_trial import Budget, BudgetExceeded, bounded_command, tried

COMPARISON_WALL_S = 595
GIT_CPU_S = 30
DECLARATIONS_CPU_S = 60
WAIT_S = 2 * 3600
WAIT_VARIABLE = "NASHI_LANDING_CLASH_WAIT_S"
# api-docs kind -> tools/swift-decls kind; the other kinds are spelled alike.
KINDS = {"method": "func", "function": "func", "operator": "func", "property": "var", "struct": "type",
         "class": "type", "enum": "type", "protocol": "type", "initializer": "init"}


class ClashError(Exception):
    """An input of the comparison is missing or malformed, or the machinery failed."""


class Unparsed(ClashError):
    """A file that `make check` judges does not parse: a source or an api-docs document."""


class ComparisonTimeout(ClashError):
    """A command in the declaration comparison exhausted its budget."""


def command(argv, cpu, label, **options):
    try:
        return bounded_command(argv, budget=Budget(COMPARISON_WALL_S, cpu), **options)
    except BudgetExceeded as error:
        raise ComparisonTimeout(f"{label} {error}") from error
    except OSError as error:
        raise ClashError(f"{label} could not run: {error}") from error


def git(repo, *args):
    done = command(["git", "-C", str(repo), *args], GIT_CPU_S, f"git {args[0]}")
    if done.returncode:
        raise ClashError(f"git {args[0]} failed (exit {done.returncode}): "
                         + done.stderr.decode(errors="replace").strip()[-500:])
    return done.stdout


def entries(repo, revision, path):
    """The entries of `path` at `revision` as (mode, object, path)."""
    listed = git(repo, "ls-tree", "-z", revision, "--", path)
    found = []
    for entry in listed.split(b"\0")[:-1]:
        header, _, name = entry.partition(b"\t")
        mode, _, oid = header.split()
        found.append((mode.decode(), oid.decode(), os.fsdecode(name)))
    return found


def blob(repo, mode, oid, path):
    if mode not in ("100644", "100755"):
        raise ClashError(f"{path}: expected a committed regular file")
    return git(repo, "show", oid)


class Names:
    """The symbols api-docs names at any of the revisions read: (name, kind) -> modules and areas."""

    def __init__(self, repo):
        self.repo, self.read, self.symbols = repo, set(), {}

    def add(self, revision):
        for mode, oid, path in entries(self.repo, revision, "api-docs/"):
            if not path.endswith(".json") or oid in self.read:
                continue
            try:
                document = json.loads(blob(self.repo, mode, oid, path))
                module = document["module"]
                for symbol in document["symbols"]:
                    name, kind, area = symbol["name"], symbol["kind"], symbol["area"]
                    if not all(isinstance(value, str) for value in (module, name, kind, area)):
                        raise ValueError("a symbol's name, kind or area is no string")
                    modules, areas = self.symbols.setdefault((name, KINDS.get(kind, kind)), (set(), set()))
                    modules.add(module)
                    areas.add(area)
            except (ValueError, KeyError, TypeError) as error:
                raise Unparsed(f"{path}: not an api-docs document ({error!r})") from error
            self.read.add(oid)


def reader(*checkouts):
    """tools/swift-decls as a build of one of the checkouts left it."""
    for checkout in checkouts:
        path = Path(checkout, ".build", "debug", "swift-decls")
        if path.is_file():
            return path
    raise ClashError("no built tools/swift-decls in " + " or ".join(map(str, checkouts)) + " (make build)")


def declarations(repo, tool, revision, paths):
    """Counts of (name, kind, traps) that the files of `revision` declare, and the files of each."""
    counts, files = Counter(), {}
    with tempfile.TemporaryDirectory(prefix="nashi-clash-") as temp:
        written = []
        for path in paths:
            for mode, oid, name in entries(repo, revision, path):
                target = Path(temp, name)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(blob(repo, mode, oid, name))
                written.append(name)
        if not written:
            return counts, files
        done = command([str(tool), *written], DECLARATIONS_CPU_S, "tools/swift-decls",
                       cwd=temp, text=True, errors="replace")
        if done.returncode:
            said = done.stderr.strip()[-500:]
            kind = Unparsed if "the parser reports syntax errors" in said else ClashError
            raise kind(f"tools/swift-decls failed (exit {done.returncode}): {said}")
    try:
        report = json.loads(done.stdout)
        # tools/swift-decls/README.md: `traps` and `inheritance` are there from version 5.
        if report["format"] < 5 or [entry["path"] for entry in report["files"]] != written:
            raise ValueError("not the format of its README, or not the files asked")
        for entry in report["files"]:
            found = [(d["name"], d["kind"], d["traps"]) for d in entry["declarations"]]
            found += [(f"{clause['type']}:{inherited}", "conformance", False)
                      for clause in entry["inheritance"] for inherited in clause["inherits"]]
            for key in found:
                counts[key] += 1
                files.setdefault(key, set()).add(entry["path"])
    except (ValueError, KeyError, TypeError) as error:
        raise ClashError(f"tools/swift-decls gave no usable report ({error!r})") from error
    return counts, files


def changed_sources(repo, base, tip):
    changed = git(repo, "diff", "--no-renames", "--name-only", "-z", base, tip, "--", "Sources/")
    return [os.fsdecode(path) for path in changed.split(b"\0") if path.endswith(b".swift")]


def brought(repo, tool, base, tip, names):
    """The api-docs symbols that `tip` declares more often than `base`, or with another status.

    A status is whether the body traps. `tool` is called to find the reader only when a Swift
    file changed, so a branch without one needs none.
    """
    paths = changed_sources(repo, base, tip)
    if not paths or not names.symbols:
        return []
    built = tool()
    before, _ = declarations(repo, built, base, paths)
    after, files = declarations(repo, built, tip, paths)
    found = {}
    for key, count in after.items():
        name, kind, _ = key
        if count > before[key] and (name, kind) in names.symbols:
            found.setdefault((name, kind), set()).update(files[key])
    return [dict(name=name, kind=kind, modules=sorted(names.symbols[name, kind][0]),
                 areas=sorted(names.symbols[name, kind][1]), files=sorted(paths))
            for (name, kind), paths in sorted(found.items())]


def of_branch(repo, tool, tip, names):
    base = git(repo, "merge-base", "refs/heads/main", tip).decode().strip()
    # api-docs is read only where a declaration can have changed.
    if not changed_sources(repo, base, tip):
        return []
    names.add("refs/heads/main")
    names.add(tip)
    return brought(repo, tool, base, tip, names)


def item_name(slug):
    return slug.replace("_", "/", 1)


def running(root, own):
    """(item, declarations or the reason they could not be read) of the other items with a worktree."""
    listed = os.fsdecode(git(root, "worktree", "list", "--porcelain", "-z"))
    trees = os.path.join(os.path.realpath(root), ".worktrees")
    names, found = Names(root), []
    for record in listed.split("\0\0"):
        fields = dict(line.partition(" ")[::2] for line in record.split("\0") if line)
        path, branch = fields.get("worktree", ""), fields.get("branch", "")
        if (os.path.dirname(path) != trees or not branch.startswith("refs/heads/item/")
                or branch == f"refs/heads/item/{own}"):
            continue
        item = item_name(branch.removeprefix("refs/heads/item/"))
        try:
            theirs = of_branch(root, lambda: reader(path, root, os.path.join(trees, own)), branch, names)
        except ClashError as error:
            found.append((item, str(error)))
            continue
        if theirs:
            found.append((item, theirs))
    return found


def lines(item, found):
    return [f"- {item}: {d['name']} ({d['kind']}; areas {', '.join(d['areas'])}) in {', '.join(d['files'])}"
            for d in found]


def describe_running(found):
    if not found:
        return ""
    said = ["Public declarations that the other running items bring (harness/landing-clashes.md), as "
            "information: change nothing for them, but keep a declaration of yours that is named here "
            "in a source file of its own."]
    for item, theirs in found:
        said += [f"- {item}: could not be read: {theirs}"] if isinstance(theirs, str) else lines(item, theirs)
    return "\n".join(said)


def describe(clashes):
    """The notice for the waiting item's worker, from the `clashes` of a landing result."""
    said = ["The landing waited for another item that brings the same public declarations or whose "
            "changes conflict with this item's (harness/landing-clashes.md). Take a declaration that is "
            "now on main from there and remove this item's own."]
    for clash in clashes:
        state = "its landing has ended" if clash["ended"] else "it was still landing when the wait ran out"
        said.append(f"{clash['item']} ({state}):")
        said += lines(clash["item"], clash["declarations"])
        said += [f"- {clash['item']}: conflicts in {path}" for path in clash.get("files", [])]
    return "\n".join(said)


def log(text):
    print(f"land: {text}", file=sys.stderr, flush=True)
    if run := os.environ.get("NASHI_RUN_DIR"):
        stamp = datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")
        with open(os.path.join(run, "log"), "a", encoding="utf-8", errors="backslashreplace") as out:
            out.write(f"{stamp} {' '.join(text.splitlines())}\n")


def held(stream):
    """Whether another open file holds the exclusive lock of this record."""
    try:
        fcntl.flock(stream, fcntl.LOCK_SH | fcntl.LOCK_NB)
    except BlockingIOError:
        return True
    fcntl.flock(stream, fcntl.LOCK_UN)
    return False


class Landing:
    """One landing's record, held until the merge or process exit."""

    def __init__(self, root, wt, item, trial_counts):
        self.root, self.wt, self.item = root, wt, item
        self.directory = Path(root, ".git", "nashi-landing")
        self.lock = Path(root, ".git", "nashi-landing.lock")
        self.record = None
        self.predecessors = set()
        self.unread = self.rank_unread = None
        self.trials_failed = []
        self.compared_waits = set()
        self.wait_seconds = 0.0
        self.trial_counts = trial_counts

    def register(self, tip, mine):
        """Writes this landing's record and returns the earlier live ones, each as (its open record,
        {item, the declarations it shares with this one}, its tip or None).

        Both happen under one lock, so of two landings the later one alone sees the other and no
        two can wait for each other.
        """
        path = self.directory / (self.item.replace("/", "_") + ".json")
        ours = {(d["name"], d["kind"]) for d in mine}
        earlier = []
        self.directory.mkdir(exist_ok=True)
        with self.lock.open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            first = self.record is None
            for other in sorted(self.directory.glob("*.json")):
                if other == path and not first:
                    continue
                stream = other.open(encoding="utf-8")
                if not held(stream):
                    stream.close()
                    other.unlink()
                    continue
                if other == path:
                    raise ClashError(f"another landing of {self.item} is running")
                identity = (other.name, os.fstat(stream.fileno()).st_ino)
                if not first and identity not in self.predecessors:
                    stream.close()
                    continue
                try:
                    record = json.load(stream)
                    if record["version"] != 1:
                        raise ValueError("unknown version")
                    shared = [d for d in record["declarations"] if (d["name"], d["kind"]) in ours]
                    lines(record["item"], shared)
                    # A landing of the version before wrote no tip.
                    theirs = record.get("tip")
                    if not isinstance(record["item"], str) or (
                            theirs is not None and not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", theirs)):
                        raise ValueError("no item or no commit id")
                except (ValueError, KeyError, TypeError) as error:
                    raise ClashError(f"{other}: not a landing record ({error!r})") from error
                earlier.append((stream, dict(item=record["item"], declarations=shared), theirs))
                self.predecessors.add(identity)
            if first:
                self.record = path.open("w", encoding="utf-8")
                fcntl.flock(self.record, fcntl.LOCK_EX)
            # Keep the inode and its lock so peers already waiting still see a live landing.
            self.record.seek(0)
            json.dump(dict(version=1, item=self.item, tip=tip, declarations=mine), self.record)
            self.record.truncate()
            self.record.flush()
        return earlier

    def wait(self, tip, base, redact, before_wait=lambda: None):
        """Compares and waits. Returns (clashes, seconds waited); no clashes means no wait.

        `redact` makes the conflicting paths of a trial fit to be told. `before_wait`
        gives up check admission before waiting on any peer."""
        import landing_line
        value = os.environ.get(WAIT_VARIABLE, str(WAIT_S))
        if not (value.isascii() and value.isdigit() and 0 < int(value) <= WAIT_S):
            raise ClashError(f"{WAIT_VARIABLE} must be an integer from 1 to {WAIT_S}")
        mine = []
        for attempt in range(2):
            try:
                mine = of_branch(self.wt, lambda: reader(self.wt, self.root), tip, Names(self.wt))
                break
            except ComparisonTimeout as error:
                if attempt == 0:
                    log(f"retrying the declaration comparison: {error}")
                    continue
                self.unread = f"the second declaration comparison timed out: {error}"
            except Unparsed as error:
                # make check judges such a tip.
                self.unread = str(error)
            log(f"declarations not compared: {self.unread}")
            break
        earlier = self.register(tip, mine)
        if earlier:
            rank, self.rank_unread = landing_line.first_rank(self.root)
            if self.item in rank:
                for stream, clash, _ in earlier:
                    if clash["item"] not in rank:
                        stream.close()
                earlier = [entry for entry in earlier if entry[1]["item"] in rank]
        awaited = []
        for stream, clash, theirs in earlier:
            key = clash["item"], theirs
            if key in self.compared_waits:
                stream.close()
                continue
            stops = None
            if theirs is not None:
                stops, failed = tried(self.wt, tip, base, theirs, self.trial_counts)
                if failed:
                    self.trials_failed.append(f"{clash['item']}: {failed}")
                    log(f"the rebase trial onto {clash['item']} gave no answer after two attempts; going on")
            if stops:
                clash["files"] = redact(stops)
            if clash["declarations"] or stops:
                awaited.append((stream, clash))
                self.compared_waits.add(key)
            else:
                stream.close()
        if not awaited:
            return [], 0.0
        before_wait()
        began = time.monotonic()
        deadline = began + max(0, int(value) - self.wait_seconds)
        clashes = []
        for stream, clash in awaited:
            why = []
            if clash["declarations"]:
                why.append("which also brings " + ", ".join(d["name"] for d in clash["declarations"]) + ": "
                           + "; ".join(line[2:] for line in lines(clash["item"], clash["declarations"])))
            if "files" in clash:
                why.append("whose changes conflict in " + ", ".join(clash["files"]))
            log(f"waiting for the landing of {clash['item']}, " + ", and ".join(why))
            with stream:
                running_still = held(stream)
                if running_still and time.monotonic() < deadline:
                    with landing_line.idle_landing(self.root, self.item):
                        while (running_still := held(stream)) and time.monotonic() < deadline:
                            time.sleep(0.2)
            clash["ended"] = not running_still
            log(f"the landing of {clash['item']} " + ("ended" if clash["ended"] else "is still running; going on"))
            clashes.append(clash)
        elapsed = time.monotonic() - began
        self.wait_seconds += elapsed
        return clashes, round(elapsed, 1)

    def release(self):
        if self.record is None:
            return
        with self.lock.open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            Path(self.record.name).unlink(missing_ok=True)
            self.record.close()
        self.record = None
