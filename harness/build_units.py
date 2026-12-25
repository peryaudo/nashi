# SPDX-License-Identifier: Apache-2.0
"""Which units of the Nashi target a build makes again (harness/target-reuse.md).

A unit is what one step of tools/build makes. Its record, records/<unit>.json below the target's
output directory, holds a digest of everything its step reads, a digest of each of its outputs
and one of its interface, which is what a later unit may read of it.
"""
import hashlib
import json
import os
import stat
import time

VERSION = 1
# What an earlier unit writes into include/ and no compile of a later one reads (harness/target-reuse.md).
UNREAD = (".swiftdoc", ".swiftsourceinfo")
# The variables of the environment that change what a compiler reads or makes.
ENVIRONMENT = ("CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH", "LIBRARY_PATH", "PKG_CONFIG_PATH", "PKG_CONFIG_LIBDIR", "PKG_CONFIG_SYSROOT_DIR")
# The packages of the system, whose headers and tools the steps use.
SYSTEM_PACKAGES = "/var/lib/dpkg/status"


class Unreadable(Exception):
    pass


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True).encode("utf-8", "surrogateescape")).hexdigest()


def file_digest(path):
    with open(path, "rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def entry_digest(path, top):
    """A file by its content; a link by where it points, with the content of a file inside `top`."""
    mode = os.lstat(path).st_mode
    if stat.S_ISREG(mode):
        return file_digest(path)
    if stat.S_ISLNK(mode):
        target = os.path.realpath(path)
        inside = os.path.commonpath([target, os.path.realpath(top)]) == os.path.realpath(top)
        return "link:%s:%s" % (os.readlink(path), file_digest(target) if inside and os.path.isfile(target) else "")
    raise Unreadable("%s is neither a regular file, a link nor a directory" % path)


def listing(path, top):
    """{path relative to `top`: digest} of `path`, a file or all that is below a directory; empty when nothing is there."""
    if not os.path.lexists(path):
        return {}
    if not stat.S_ISDIR(os.lstat(path).st_mode):
        return {os.path.relpath(path, top): entry_digest(path, top)}
    found = {}
    for name in os.listdir(path):
        if name != "__pycache__":
            found.update(listing(os.path.join(path, name), top))
    return found


def identity(path):
    """What tells one installation of a tool from another, without reading it: name, size and time of each file."""
    def one(name):
        state = os.lstat(name)
        if stat.S_ISLNK(state.st_mode):
            return "link:" + os.readlink(name)
        return "%d:%d" % (state.st_size, state.st_mtime_ns)

    if not os.path.lexists(path):
        return "absent"
    if not os.path.isdir(path):
        return {os.path.basename(path): one(os.path.realpath(path))}
    found = {}
    for directory, names, files in os.walk(path):
        for name in files + [name for name in names if os.path.islink(os.path.join(directory, name))]:
            found[os.path.relpath(os.path.join(directory, name), path)] = one(os.path.join(directory, name))
    return found


def toolchain_identity(compiler):
    """The identity of the toolchain of `compiler`: all of it when it lies in a bin/ directory."""
    directory = os.path.dirname(compiler)
    return digest(identity(os.path.dirname(directory) if os.path.basename(directory) == "bin" else compiler))


def include_directories(arguments, top):
    """The directories below `top` that a compiler given `arguments` searches for modules and headers."""
    found, following = [], False
    for argument in arguments:
        path = argument if following else argument[2:] if argument.startswith("-I") else ""
        following = argument == "-I"
        if path and os.path.commonpath([os.path.abspath(path), top]) == top and os.path.abspath(path) not in found:
            found.append(os.path.abspath(path))
    return found


def searched(directories, top):
    """What the directories offer: (their headers and module maps, their Swift modules), each {path: digest}."""
    headers, modules = {}, {}
    for directory in directories:
        for path, value in listing(directory, top).items():
            if path.endswith(UNREAD):
                continue
            (modules if ".swiftmodule" in path else headers)[path] = value
    return headers, modules


def interface(out, top, extra=None):
    """What a later unit may read of the unit made into `out`."""
    headers, modules = searched([os.path.join(out, "include")], top)
    return digest([headers, modules, extra])


def read_modules(trace, top, modules):
    """The Swift modules below `top` that the compile which wrote `trace` loaded, of `modules`, those
    it was offered; all of them when it wrote no trace."""
    if not os.path.isfile(trace):
        return modules
    try:
        with open(trace) as f:
            paths = [os.path.abspath(path) for path in json.loads(f.readline())["swiftmodules"]]
    except (OSError, ValueError, KeyError, TypeError) as error:
        raise Unreadable("%s is not a trace of loaded modules: %s" % (trace, error))
    loaded = [os.path.relpath(path, top) for path in paths if os.path.commonpath([path, top]) == top]
    return {path: value for path, value in modules.items() if any(path == name or path.startswith(name + os.sep) for name in loaded)}


def read_record(records, name):
    """The record of the unit `name`, or None when it is missing or cannot be read."""
    try:
        with open(os.path.join(records, name + ".json")) as f:
            record = json.load(f)
    except (OSError, ValueError):
        return None
    if not isinstance(record, dict) or record.get("version") != VERSION:
        return None
    if record.get("failed") is True:
        return record
    if set(record) != {"version", "inputs", "read", "outputs", "interface"} or not isinstance(record["read"], dict) or not isinstance(record["outputs"], dict):
        return None
    return record


def whole(top, record):
    """Whether every output a record names is there as it was made."""
    for path, value in record["outputs"].items():
        try:
            if entry_digest(os.path.join(top, path), top) != value:
                return False
        except (OSError, Unreadable):
            return False
    return True


def complete(top, out, names):
    """Whether no build was stopped and every unit of `names` has a record and its outputs whole."""
    records = os.path.join(out, "records")
    if os.path.lexists(os.path.join(records, "building.json")):
        return False
    for name in names:
        record = read_record(records, name)
        if record is None or record.get("failed") or not whole(top, record):
            return False
    return True


class Units:
    """The units of one build, asked in the order of `names`, which is the order they are built in."""

    def __init__(self, top, out, names, every, unclaimed, say):
        self.top, self.out, self.names, self.every, self.say = top, out, names, every, say
        self.records = os.path.join(out, "records")
        self.marker = os.path.join(self.records, "building.json")
        self.made, self.kept, self.differences = [], [], []
        os.makedirs(self.records, exist_ok=True)
        # Once set, the unit at hand and all after it are made again.
        self.rest = False
        if os.path.lexists(self.marker):
            # A build was stopped in this unit.
            try:
                with open(self.marker) as f:
                    stopped = self.names.index(json.load(f)["unit"])
            except (OSError, ValueError, KeyError, TypeError):
                stopped = 0
            for name in self.names[stopped:]:
                self.forget(name)
            os.remove(self.marker)
        other = os.path.join(self.records, "unclaimed")
        value = digest(unclaimed)
        try:
            with open(other) as f:
                earlier = f.read()
        except (OSError, ValueError):
            earlier = None
        if earlier != value:
            # A file that no rule knows changed.
            for name in self.names:
                self.forget(name)
            self.write(other, value)

    def record_path(self, name):
        return os.path.join(self.records, name + ".json")

    def trace_path(self, name):
        return os.path.join(self.records, name + ".trace")

    def forget(self, name):
        if os.path.lexists(self.record_path(name)):
            os.remove(self.record_path(name))

    def write(self, path, text):
        with open(path + ".tmp", "w") as f:
            f.write(text)
        os.rename(path + ".tmp", path)

    def unit(self, name, *, inputs, directories, outputs, out, build, extra_interface=None):
        """Keeps the unit `name`, or makes it with `build`. `inputs` is all its step reads besides the
        directories of the earlier units, `directories`; `outputs` are the paths it makes, `out` the
        directory whose include/ is its interface."""
        record = read_record(self.records, name)
        if record is None:
            self.rest = True
        headers, modules = searched(directories, self.top)
        fixed = digest([inputs, headers, sorted({path.split(".swiftmodule")[0].rsplit(os.sep, 1)[-1] for path in modules})])
        same = (record is not None and not record.get("failed") and record["inputs"] == fixed
                and all(modules.get(path) == value for path, value in record["read"].items()))
        if same and not self.every and not self.rest and whole(self.top, record):
            self.kept.append(name)
            self.say("unit %s: kept" % name)
            return
        self.write(self.marker, json.dumps({"unit": name}))
        if os.path.lexists(self.trace_path(name)):
            os.remove(self.trace_path(name))
        started = time.monotonic()
        try:
            build(self.trace_path(name))
        except Exception:
            # Not a stopped build: this unit alone is in doubt, and the later ones are judged by their digests.
            self.write(self.record_path(name), json.dumps({"version": VERSION, "failed": True}))
            os.remove(self.marker)
            raise
        made = {}
        for output in outputs:
            made.update(listing(output, self.top))
        new = {"version": VERSION, "inputs": fixed, "read": read_modules(self.trace_path(name), self.top, modules), "outputs": made,
               "interface": interface(out, self.top, extra_interface)}
        if same and record["interface"] != new["interface"]:
            self.differences.append(name)
            self.say("warning: the interface of %s differs from the one recorded for the same inputs: a defect of the reuse of units (harness/target-reuse.md)" % name)
        self.write(self.record_path(name), json.dumps(new, sort_keys=True))
        os.remove(self.marker)
        self.made.append(name)
        self.say("unit %s: made in %.1f s" % (name, time.monotonic() - started))
