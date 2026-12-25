# SPDX-License-Identifier: Apache-2.0
"""Which units of the Nashi target a build makes again (harness/target-reuse.md).

A unit is what one step of tools/build makes. Its record, records/<unit>.json below the target's
output directory, holds a digest of everything its step reads, a digest of each of its outputs
and one of its interface, which is what a later unit may read of it.
"""
import hashlib
import json
import os
import re
import shutil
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


def placeless(value, top):
    """`value`, whose strings name files by where they are, with `top` written the same for every worktree."""
    if isinstance(value, str):
        return re.sub(re.escape(top) + r"(?![\w.+-])", "<worktree>", value)
    if isinstance(value, (list, tuple)):
        return [placeless(each, top) for each in value]
    if isinstance(value, dict):
        return {key: placeless(each, top) for key, each in value.items()}
    return value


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


def is_below(path, directories):
    """Whether `path` is one of `directories` or lies in one."""
    return any(path == directory or path.startswith(directory + os.sep) for directory in directories)


def offered(files):
    """(The headers and module maps, the Swift modules) among {path: digest} that a compile may read."""
    headers, modules = {}, {}
    for path, value in files.items():
        if not path.endswith(UNREAD):
            (modules if ".swiftmodule" in path else headers)[path] = value
    return headers, modules


def searched(directories, top, exclude=()):
    """What the directories offer: (their headers and module maps, their Swift modules), each {path:
    digest}; without what lies at a path of `exclude`, relative to `top`."""
    files = {}
    for directory in directories:
        files.update({path: value for path, value in listing(directory, top).items() if not is_below(path, exclude)})
    return offered(files)


def interface(out, top, extra=None):
    """What a later unit may read of the unit made into `out`."""
    headers, modules = searched([os.path.join(out, "include")], top)
    return digest([headers, modules, extra])


def read_modules(trace, top, modules):
    """The Swift modules below `top` that the compile which wrote `trace` loaded, directly or through
    another module, of `modules`, those it was offered; all of them when it wrote no trace."""
    if not os.path.isfile(trace):
        return modules
    try:
        with open(trace) as f:
            # A search directory named from the worktree gives paths named from it.
            paths = [os.path.abspath(os.path.join(top, path)) for path in json.loads(f.readline())["swiftmodules"]]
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
        if unclaimed is None:
            # Units of a step that the caller has asked about the unclaimed files for.
            return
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

    def unit(self, name, *, inputs, directories, outputs, out, build, extra_interface=None, exclude=()):
        """Keeps the unit `name`, or makes it with `build`. `inputs` is all its step reads besides the
        directories of the earlier units, `directories`, of which `exclude` names, relative to the
        top, what later units make there; `outputs` are the paths it makes, `out` the directory whose
        include/ is its interface, or None when its interface is what it has among `outputs`."""
        record = read_record(self.records, name)
        if record is None:
            self.rest = True
        headers, modules = searched(directories, self.top, exclude)
        fixed = digest([placeless(inputs, self.top), headers, sorted({path.split(".swiftmodule")[0].rsplit(os.sep, 1)[-1] for path in modules})])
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
        if out is None:
            include = [os.path.relpath(path, self.top) for path in directories]
            own = digest([*offered({path: value for path, value in made.items() if is_below(path, include)}), extra_interface])
        else:
            own = interface(out, self.top, extra_interface)
        new = {"version": VERSION, "inputs": fixed, "read": read_modules(self.trace_path(name), self.top, modules), "outputs": made,
               "interface": own}
        if same and record["interface"] != new["interface"]:
            self.differences.append(name)
            self.say("warning: the interface of %s differs from the one recorded for the same inputs: a defect of the reuse of units (harness/target-reuse.md)" % name)
        self.write(self.record_path(name), json.dumps(new, sort_keys=True))
        os.remove(self.marker)
        self.made.append(name)
        self.say("unit %s: made in %.1f s" % (name, time.monotonic() - started))


class Unit:
    """A unit of a step that makes several into one directory, `out`, whose include/ and lib/ they
    share (harness/target-reuse.md, "The units of the frameworks").

    `claims` are the files and directories its build reads, `outputs` the paths below `out` it makes,
    which are no other unit's, `command` what its build runs, without numbers of threads, and `linked`
    gives the static archives and objects its link takes besides its sources. `build` makes the
    outputs; it is given the file a Swift compiler is to write the loaded modules to, or None."""

    def __init__(self, name, *, build, outputs, claims=(), command=(), linked=lambda: ()):
        self.name, self.build, self.linked = name, build, linked
        self.outputs, self.claims, self.command = tuple(outputs), tuple(claims), command


def remove(path):
    if os.path.isdir(path) and not os.path.islink(path):
        shutil.rmtree(path)
    elif os.path.lexists(path):
        os.remove(path)


def make_units(request, out, units, empty):
    """Keeps or makes each of `units`, in this order, into `out`, by what `request` says:
    {"top", "records", "every", "tools", "framework_sources", "forget", "report"}. `empty` makes `out`
    an empty directory; it is called when no unit of what is there can be kept."""
    top, every = request["top"], request["every"]
    notes = []
    made = Units(top, request["records"], [unit.name for unit in units], every, None, notes.append)
    include = os.path.join(out, "include")
    claimed = []
    for unit in units:
        found = {}
        for claim in unit.claims:
            found.update(listing(claim, top))
        claimed.append(found)
    taken = set().union(*claimed)
    # What the step may read and no unit claims cannot be told apart: every unit reads it.
    rest = {path: value for path, value in request["framework_sources"].items() if path not in taken}
    owned = [os.path.join(out, path) for unit in units for path in unit.outputs]
    hidden = os.path.join(out, ".hidden")
    remove(hidden)
    if every or read_record(made.records, units[0].name) is None or not os.path.isdir(out):
        empty()
    # What no unit declares is left of another declaration; a build of everything does not have it.
    for directory in (include, os.path.join(out, "lib")):
        for path in listing(directory, top):
            path = os.path.normpath(os.path.join(top, path))
            if not is_below(path, owned):
                remove(path)

    def build_one(index, unit, trace):
        for path in request["forget"]:
            remove(path)
        earlier = read_record(made.records, unit.name)
        later = [os.path.join(out, path) for other in units[index + 1:] for path in other.outputs]
        moved = []
        try:
            # A compile finds nothing a later unit made before: the same as in a build of everything.
            for number, path in enumerate(path for path in later if os.path.lexists(path)):
                os.makedirs(hidden, exist_ok=True)
                os.rename(path, os.path.join(hidden, str(number)))
                moved.append((os.path.join(hidden, str(number)), path))
            mine = [os.path.join(out, path) for path in unit.outputs]
            others = [os.path.join(out, path) for other in units if other is not unit for path in other.outputs]
            old = [os.path.normpath(os.path.join(top, path)) for path in (earlier or {}).get("outputs", {})]
            for path in mine + [path for path in old if not is_below(path, others)]:
                remove(path)
            unit.build(trace)
        finally:
            for aside, path in reversed(moved):
                remove(path)
                os.rename(aside, path)
            remove(hidden)

    try:
        for index, unit in enumerate(units):
            # Neither what the unit made itself nor what a later one made is something it reads.
            absent = [os.path.relpath(os.path.join(out, path), top) for other in units[index:] for path in other.outputs]
            linked = {os.path.relpath(path, top): file_digest(path) for path in unit.linked()}
            made.unit(unit.name,
                      inputs={"tools": request["tools"], "command": unit.command, "sources": claimed[index], "rest": rest, "linked": linked},
                      directories=[include], outputs=[os.path.join(out, path) for path in unit.outputs], out=None,
                      build=lambda trace, index=index, unit=unit: build_one(index, unit, trace), exclude=absent)
        for directory in (include, os.path.join(out, "lib")):
            for path in listing(directory, top):
                if not is_below(os.path.normpath(os.path.join(top, path)), owned):
                    raise Unreadable("%s was made by no unit" % path)
    finally:
        with open(request["report"], "w") as f:
            json.dump({"made": made.made, "kept": made.kept, "differences": made.differences, "rest": made.rest, "notes": notes}, f)
