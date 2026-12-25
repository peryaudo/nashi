# SPDX-License-Identifier: Apache-2.0
"""The one kept build of main and the first build of a fresh worktree (harness/first-build.md).

harness/land keeps the units of the Nashi target that its check made; tools/build copies them into
a worktree that has no target yet. What of them stands is decided by the units' records, computed
on the worktree's own sources (harness/build_units.py).
"""
import fcntl
import hashlib
import json
import os
import shutil
import stat

import build_units

VERSION = 1
STORE = os.path.join("harness", "state", "first-build")
OUT = os.path.join(".build", "nashi-target")
MANIFEST = "manifest.json"
FILES = "files"
# A compiler's record of where each declaration is written, which holds the worktree's path in a
# form that cannot be rewritten. No compile reads it for what it makes (harness/target-reuse.md).
LEFT_OUT = ".swiftsourceinfo"
# The file by which a build script knows a directory it may empty and make again.
MARKER = ".nashi-"
# What a probe run makes below the target's directory, none of which is a unit's output.
PROBE_RUN = ("stage", "probes", "ProbeKit")


class Unusable(Exception):
    """Why no build is kept, or none is copied."""


def rewritten(path):
    """Whether the file at `path`, relative to the target's directory, is text that names the
    worktree and is written anew for another one."""
    parts = path.split("/")
    return parts[-1] == "flags.json" or (len(parts) > 1 and parts[-2] == "symbols" and path.endswith(".json"))


def checked(path):
    """`path`, a path below the target's directory that a kept build may hold."""
    parts = path.split("/") if isinstance(path, str) else [""]
    if any(part in ("", ".", "..") or "\0" in part for part in parts) or parts[0] in PROBE_RUN:
        raise Unusable("%r is no file of a unit" % path)
    return path


def read_bytes(path):
    """The content and the permissions of the regular file `path`."""
    with open(os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK), "rb") as f:
        mode = os.fstat(f.fileno()).st_mode
        if not stat.S_ISREG(mode):
            raise Unusable("%s is not a regular file" % path)
        return f.read(), stat.S_IMODE(mode)


def write_new(path, data, mode):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "xb") as f:
        f.write(data)
        os.fchmod(f.fileno(), mode)


def gather(top, names):
    """(entries of the manifest without their digests, records by name) of the units `names` of the
    worktree `top`."""
    out = os.path.join(top, OUT)
    entries, records, pending = {}, {}, []
    for name in names:
        record = build_units.read_record(os.path.join(out, "records"), name)
        if record is None or record.get("failed"):
            raise Unusable("the unit %s has no record" % name)
        record["outputs"] = {path: value for path, value in record["outputs"].items() if not path.endswith(LEFT_OUT)}
        records[name] = record
        for path in record["outputs"]:
            if not path.startswith(OUT + "/"):
                raise Unusable("the unit %s has an output outside the target: %s" % (name, path))
            pending.append(path[len(OUT) + 1:])
    for directory in {path.split("/")[0] for path in pending}:
        if os.path.isdir(os.path.join(out, directory)):
            pending += [directory + "/" + name for name in os.listdir(os.path.join(out, directory)) if name.startswith(MARKER)]
    linked = set()
    while pending:
        path = checked(pending.pop())
        if path in entries:
            continue
        full = os.path.join(out, path)
        mode = os.lstat(full).st_mode
        if stat.S_ISREG(mode):
            entries[path] = {}
        elif stat.S_ISDIR(mode):
            entries[path] = {"dir": True}
            pending += [path + "/" + name for name in os.listdir(full)]
        elif stat.S_ISLNK(mode):
            target = os.readlink(full)
            entries[path] = {"link": target}
            named = os.path.normpath(os.path.join(os.path.dirname(full), target))
            if os.path.commonpath([named, top]) != top:
                continue
            if os.path.isabs(target) or os.path.commonpath([named, out]) != out:
                raise Unusable("%s links into the worktree by a path that only holds there" % path)
            # A link into what is no output: all that lies beside its target goes along.
            directory = os.path.relpath(os.path.dirname(named), out)
            if directory not in linked:
                linked.add(directory)
                pending += [directory + "/" + name for name in os.listdir(os.path.dirname(named))]
        else:
            raise Unusable("%s is neither a regular file, a link nor a directory" % path)
    return entries, records


def keep(top, store, names, toolchain, commit, since):
    """Puts the units `names` of the worktree `top` in place of the kept build. Every record must be
    one made at `since` or later, by the landing that asks."""
    out = os.path.join(top, OUT)
    if not os.path.isfile(os.path.join(out, "all-made")) or not build_units.complete(top, out, names):
        raise Unusable("the target is not a whole build of everything")
    for name in names:
        if os.lstat(os.path.join(out, "records", name + ".json")).st_mtime < since:
            raise Unusable("the unit %s was made before this landing" % name)
    if os.path.lexists(store) and not stat.S_ISDIR(os.lstat(store).st_mode):
        raise Unusable("%s is not a directory" % store)
    parent, base = os.path.split(store)
    os.makedirs(parent, exist_ok=True)
    with open(store + ".lock", "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        # What a stopped run left: only a holder of the lock writes these.
        for name in os.listdir(parent):
            if name.startswith((base + ".new", base + ".old")):
                shutil.rmtree(os.path.join(parent, name))
        new, old = store + ".new", store + ".old"
        try:
            entries, records = gather(top, names)
            files = os.path.join(new, FILES)
            os.makedirs(files)

            def add(path, data, mode):
                if not rewritten(path) and os.fsencode(top) in data:
                    raise Unusable("%s holds the worktree's path" % path)
                write_new(os.path.join(files, path), data, mode)
                return {"sha256": hashlib.sha256(data).hexdigest(), "mode": mode}

            for path, entry in entries.items():
                if not entry:
                    entry.update(add(path, *read_bytes(os.path.join(out, path))))
            for name, record in records.items():
                path = "records/%s.json" % name
                entries[path] = add(path, json.dumps(record, sort_keys=True).encode(), 0o644)
            entries["records/unclaimed"] = add("records/unclaimed", *read_bytes(os.path.join(out, "records", "unclaimed")))
            manifest = {"version": VERSION, "origin": top, "commit": commit, "toolchain": toolchain, "files": entries}
            with open(os.path.join(new, MANIFEST), "x") as f:
                json.dump(manifest, f, sort_keys=True)
            if os.path.lexists(store):
                os.rename(store, old)
            os.rename(new, store)
        finally:
            for path in (new, old):
                shutil.rmtree(path, ignore_errors=True)


def read_manifest(store):
    try:
        manifest = json.loads(read_bytes(os.path.join(store, MANIFEST))[0])
    except ValueError as error:
        raise Unusable("the manifest cannot be read: %s" % error)
    if (not isinstance(manifest, dict) or set(manifest) != {"version", "origin", "commit", "toolchain", "files"}
            or manifest["version"] != VERSION or not isinstance(manifest["origin"], str) or not os.path.isabs(manifest["origin"])
            or not isinstance(manifest["files"], dict)):
        raise Unusable("the manifest is not one of version %d" % VERSION)
    for path, entry in manifest["files"].items():
        checked(path)
        if not (isinstance(entry, dict) and (entry == {"dir": True} or (set(entry) == {"link"} and isinstance(entry["link"], str))
                                              or (set(entry) == {"sha256", "mode"} and type(entry["mode"]) is int and 0 <= entry["mode"] <= 0o777))):
            raise Unusable("the manifest has no entry of a file for %s" % path)
    return manifest


def copy(top, store, toolchain, staging):
    """Makes `staging` the kept build as it is for the worktree `top`; the manifest it copied."""
    manifest = read_manifest(store)
    if manifest["toolchain"] != toolchain:
        raise Unusable("it was made with another toolchain")
    origin, changed = manifest["origin"], set()
    for path, entry in sorted(manifest["files"].items()):
        target = os.path.join(staging, path)
        # No entry is written through a link that an earlier one made.
        if os.path.commonpath([os.path.realpath(os.path.dirname(target)), os.path.realpath(staging)]) != os.path.realpath(staging):
            raise Unusable("%s lies through a link" % path)
        if "dir" in entry:
            os.makedirs(target, exist_ok=True)
        elif "link" in entry:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            os.symlink(entry["link"], target)
        else:
            data = read_bytes(os.path.join(store, FILES, path))[0]
            if hashlib.sha256(data).hexdigest() != entry["sha256"]:
                raise Unusable("%s is not the file the manifest names; the kept build was replaced" % path)
            if rewritten(path):
                data = data.replace(os.fsencode(origin), os.fsencode(top))
                changed.add(OUT + "/" + path)
            write_new(target, data, entry["mode"])
    records = os.path.join(staging, "records")
    for name in sorted(os.listdir(records)):
        if not name.endswith(".json"):
            continue
        record = build_units.read_record(records, name[:-len(".json")])
        if record is None:
            raise Unusable("the record %s cannot be read" % name)
        outputs = changed & set(record["outputs"])
        for output in outputs:
            record["outputs"][output] = build_units.file_digest(os.path.join(staging, output[len(OUT) + 1:]))
        if outputs:
            with open(os.path.join(records, name), "w") as f:
                json.dump(record, f, sort_keys=True)
    return manifest


def has_target(top):
    """Whether the worktree's target holds anything a build made: units, records or any other entry
    but those of a probe run, which a runner can put there before the first build."""
    out = os.path.join(top, OUT)
    if not os.path.lexists(out):
        return False
    return not stat.S_ISDIR(os.lstat(out).st_mode) or any(name not in PROBE_RUN for name in os.listdir(out))


def put_in_place(staging, out):
    """Moves the copy `staging` to `out`, beside what a probe run has put there. The records go
    last: without them no unit is kept."""
    if not os.path.lexists(out):
        os.rename(staging, out)
        return
    for name in sorted(os.listdir(staging), key=lambda name: (name == "records", name)):
        os.rename(os.path.join(staging, name), os.path.join(out, name))
    os.rmdir(staging)


def restore(top, store, toolchain):
    """Gives a worktree whose target no build has made the kept build. Returns what it did in one
    line, or None where there is one already. Every way of failing before the copy is whole leaves
    nothing of it, so that all is built."""
    out = os.path.join(top, OUT)
    if has_target(top):
        return None
    staging = out + ".first"
    try:
        if os.path.lexists(staging):
            # A copy that was stopped.
            shutil.rmtree(staging)
        if not os.path.lexists(store):
            raise Unusable("no build is kept")
        os.makedirs(staging)
        manifest = copy(top, store, toolchain, staging)
        put_in_place(staging, out)
    except (Unusable, OSError, ValueError, KeyError, TypeError, build_units.Unreadable) as error:
        shutil.rmtree(staging, ignore_errors=True)
        return "first build: a full build, as the kept build is not used: %s" % error
    return "first build: copied the kept build of %s" % str(manifest["commit"])[:10]
