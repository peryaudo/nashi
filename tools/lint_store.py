# SPDX-License-Identifier: Apache-2.0
"""The eligibility and entry format in harness/preland-lints.md, version 1."""
import contextlib
import hashlib
import os
import re
import stat
import subprocess
import sys
import tempfile
import time


class CannotCheck(Exception):
    """The check itself could not run (exit status 2)."""


def git_output(root, *arguments, options=(), stdin=None, absent=False):
    """What git prints for the tree at root; with absent, None when it ends with status 1."""
    environment = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    try:
        run = subprocess.run(["git", "-C", root] + list(options) + list(arguments), input=stdin, capture_output=True, env=environment)
    except OSError as error:
        raise CannotCheck("could not run git: %s" % error)
    if absent and run.returncode == 1:
        return None
    if run.returncode != 0:
        raise CannotCheck("git %s failed (exit %d): %s" % (arguments[0], run.returncode, os.fsdecode(run.stderr).strip()))
    return run.stdout


REGULAR_MODES = (b"100644", b"100755")
# The attributes that make a working copy differ from its blob while git finds it unchanged.
CONVERTING = (b"text", b"eol", b"crlf", b"ident", b"filter", b"working-tree-encoding")


def unchanged_since_main(root, paths=()):
    """path -> blob id of the files whose entries may be used: regular files with one blob id in
    refs/heads/main and in the index, which git finds unchanged and converts in no way."""
    # A replaced object, and settings that let a changed file look unchanged, are not heeded.
    options = ("--no-replace-objects", "-c", "core.trustctime=true", "-c", "core.checkStat=default", "-c", "core.fsmonitor=false")

    def records(*arguments, **keywords):
        return git_output(root, *arguments, options=options, **keywords).split(b"\0")[:-1]

    if git_output(root, "rev-parse", "-q", "--verify", "refs/heads/main^{commit}", options=options, absent=True) is None:
        return {}
    autocrlf = git_output(root, "config", "--get", "core.autocrlf", options=options, absent=True)
    if autocrlf is not None and autocrlf.strip().lower() not in (b"false", b"no", b"off", b"0", b""):
        return {}
    scope = ("--", *paths) if paths else ()
    on_main = {}
    for record in records("ls-tree", "-r", "-z", "--full-tree", "refs/heads/main", *scope):
        about, path = record.split(b"\t", 1)
        mode, _, blob = about.split(b" ")
        if mode in REGULAR_MODES:
            on_main[path] = blob
    found = {}
    # A tag other than H is skip-worktree (S), assume-unchanged (a small letter) or unmerged.
    for record in records("ls-files", "-z", "-v", "--stage", *scope):
        about, path = record.split(b"\t", 1)
        tag, mode, blob, stage = about.split(b" ")
        if tag == b"H" and stage == b"0" and mode in REGULAR_MODES and on_main.get(path) == blob:
            found[path] = blob
    for path in records("diff-files", "-z", "--name-only", "--ignore-submodules=all", *scope):
        found.pop(path, None)
    if found:
        attributes = records("check-attr", "-a", "-z", "--stdin", stdin=b"".join(path + b"\0" for path in found))
        for path, attribute, value in zip(attributes[::3], attributes[1::3], attributes[2::3]):
            if attribute in CONVERTING and value != b"unset":
                found.pop(path, None)
    return found


def blob_id(content, like):
    """The git blob id of content, in the object format of the id like."""
    digest = hashlib.sha1 if len(like) == 40 else hashlib.sha256
    return digest(b"blob %d\0" % len(content) + content).hexdigest().encode()


def version(script, imported, settings=b''):
    """The digest of the interpreter, this check and every module it loads, or None if one of them
    cannot be read."""
    digest = hashlib.sha256(sys.version.encode() + b'\0' + settings)
    try:
        for name, path in [("", os.path.abspath(script))] + imported:
            if path is None or name == "__main__":  # built in, or this file, which comes first
                continue
            with open(path, "rb") as f:
                digest.update(b"\0%s\0%s" % (name.encode(), hashlib.sha256(f.read()).digest()))
    except OSError:
        return None
    return digest.hexdigest()


def store_directory(tool):
    base = os.environ.get("XDG_CACHE_HOME", "")
    if not os.path.isabs(base):
        home = os.path.expanduser("~")
        if not os.path.isabs(home):
            return None
        base = os.path.join(home, ".cache")
    return os.path.join(base, "nashi", tool)


STORE_FORM = b"nashi-license-store 1\n"
STORE_SIZE_LIMIT = 256 << 20
STORE_ENTRIES_LIMIT = 600000
STORE_DAYS = 7
STORE_FILE = re.compile(r"[0-9a-f]{64}\.entries|\.new-.*")


class Store:
    """The entries of this version of the check. Nothing here fails: what cannot be read is not
    there, and what cannot be written is not kept."""

    def __init__(self, directory, name, header=STORE_FORM):
        self.directory, self.path = directory, os.path.join(directory, name + ".entries")
        self.header = header
        self.lines, self.new = self.read(), {}
        with contextlib.suppress(OSError):
            os.utime(self.path)
        self.expire()

    def read(self):
        """blob id -> line."""
        try:
            descriptor = os.open(self.path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
            with os.fdopen(descriptor, "rb") as f:
                status = os.fstat(f.fileno())
                if not stat.S_ISREG(status.st_mode) or status.st_size > STORE_SIZE_LIMIT:
                    return {}
                content = f.read()
        except OSError:
            return {}
        if not content.startswith(self.header):
            return {}
        lines, duplicate = {}, set()
        for line in content[len(self.header):].split(b"\n"):
            fields = line.split(b" ", 2)
            if len(fields) != 3:
                continue
            key = fields[1]
            if key in lines:
                duplicate.add(key)
            lines[key] = line
        for key in duplicate:
            del lines[key]
        return lines

    def payload(self, blob):
        """The payload of the key, or None without a sound entry."""
        line = self.lines.get(blob)
        if line is None:
            return None
        check_sum, _, rest = line.partition(b" ")
        if hashlib.sha256(rest).hexdigest()[:16].encode() != check_sum:
            return None
        return rest.partition(b" ")[2]

    def put_payload(self, key, payload):
        rest = key + b" " + payload
        self.new[key] = hashlib.sha256(rest).hexdigest()[:16].encode() + b" " + rest

    def save(self, current):
        """Writes what was put beside what others wrote meanwhile, whole or not at all. A store
        over its limit keeps the blobs of current only."""
        if not self.new:
            return
        lines = self.read()
        lines.update(self.new)
        if len(lines) > STORE_ENTRIES_LIMIT:
            lines = {blob: line for blob, line in lines.items() if blob in current}
        temporary = None
        try:
            os.makedirs(self.directory, exist_ok=True)
            descriptor, temporary = tempfile.mkstemp(prefix=".new-", dir=self.directory)
            with os.fdopen(descriptor, "wb") as f:
                f.write(self.header + b"".join(line + b"\n" for line in lines.values()))
            os.replace(temporary, self.path)
        except OSError:
            if temporary is not None:
                with contextlib.suppress(OSError):
                    os.remove(temporary)

    def expire(self):
        """Removes the files of versions that no run has used for STORE_DAYS."""
        try:
            names = os.listdir(self.directory)
        except OSError:
            return
        for name in names:
            path = os.path.join(self.directory, name)
            if STORE_FILE.fullmatch(name) and path != self.path:
                with contextlib.suppress(OSError):
                    if os.lstat(path).st_mtime < time.time() - STORE_DAYS * 86400:
                        os.remove(path)


def loader_override(environment=None):
    """Overrides that can inject a different compiler or library at the same path."""
    environment = os.environ if environment is None else environment
    return any(value for key, value in environment.items()
               if key.startswith(("LD_", "DYLD_")) or key == "SWIFT_DRIVER_SWIFT_FRONTEND_EXEC")


def loader_settings(environment=None):
    """Environment overrides that affect the Swift frontend or dynamic loading."""
    environment = os.environ if environment is None else environment
    return repr(sorted((key, value) for key, value in environment.items()
                       if key == "SDKROOT" or key.startswith(("SWIFT_", "SWIFTPM_", "LD_", "DYLD_")))).encode()


def executable_identity(path):
    """The exact executable and its installation for a pinned compiler invocation."""
    resolved = os.path.realpath(path)
    if not os.access(resolved, os.X_OK):
        raise OSError(f"{path} cannot be executed")
    with open(resolved, "rb") as executable:
        return (os.fsencode(resolved) + b"\0" + hashlib.file_digest(executable, "sha256").digest()
                + b"\0" + loader_settings())
