#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The files a private app's scenario lays into the app's source (oracle/README.md, "Assets",
version 1). Shared by tools/app-scenario, harness/oracle-daemon, harness/app-recording and
harness/private_text.py.

No message of `Refused` holds a name of the assets or of the app: they give counts and directories.
`Refused.detail` may, and goes only where an app's text may go."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
import unicodedata

FILE = "assets.json"
VERSION = 1
MAX_FILE = 128 * 1024 * 1024
MAX_TOTAL = 512 * 1024 * 1024
MAX_ENTRIES = 20000
TOOL_SECONDS = 180
# Directory names that the copy of the source leaves out or keeps to itself.
RESERVED = (".git", ".build")
# Major brands of the `ftyp` box of still pictures and picture sequences (HEIF, HEIC, AVIF).
PICTURE_BRANDS = (b"heic", b"heix", b"heim", b"heis", b"hevc", b"hevx", b"hevm", b"hevs",
                  b"mif1", b"mif2", b"msf1", b"miaf", b"avif", b"avis")


class Refused(ValueError):
    def __init__(self, message, detail=""):
        super().__init__(message)
        self.detail = detail


def fold(name):
    """A name as the Mac's case-insensitive file system compares it."""
    return unicodedata.normalize("NFD", name).casefold()


def declared(records):
    """Whether the directory `records` of a scenario holds assets.json, of any kind."""
    return os.path.lexists(os.path.join(records, FILE))


def read_bytes(path, limit, what):
    try:
        handle = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        if not stat.S_ISREG(os.fstat(handle).st_mode):
            os.close(handle)
            raise Refused(f"{what} is not a regular file")
        with os.fdopen(handle, "rb") as stream:
            data = stream.read(limit + 1)
    except OSError as error:
        raise Refused(f"{what} cannot be read ({type(error).__name__})", str(error)) from error
    if len(data) > limit:
        raise Refused(f"{what} is larger than {limit} bytes")
    return data


def declaration(records):
    """(directory, place) of records/assets.json, the place as its path components."""
    what = f"{records}/{FILE}"

    def once(pairs):
        found = dict(pairs)
        if len(found) != len(pairs):
            raise ValueError("a key stands twice")
        return found

    try:
        document = json.loads(read_bytes(what, 65536, what).decode("utf-8"), object_pairs_hook=once)
    except (UnicodeError, ValueError, RecursionError) as error:
        if isinstance(error, Refused):
            raise
        raise Refused(f"{what} is not a JSON document", str(error)) from error
    if (not isinstance(document, dict) or set(document) != {"version", "directory", "at"}
            or type(document["version"]) is not int or document["version"] != VERSION
            or not all(isinstance(document[key], str) and "\0" not in document[key] for key in ("directory", "at"))):
        raise Refused(f'{what} must be {{"version": {VERSION}, "directory": <path>, "at": <path>}}')
    directory, at = document["directory"], document["at"]
    if not os.path.isabs(directory):
        raise Refused(f"the directory of {what} must be an absolute path")
    parts = at.split("/")
    if (not at or not at.isprintable() or "\\" in at
            or any(part in ("", ".", "..") or fold(part) in RESERVED for part in parts)):
        raise Refused(f"the place of {what} must be a relative path inside the app's source, "
                      "without '.', '..', '.git' or '.build'")
    return Path(directory), tuple(parts)


def repositories(top):
    """`top` and, where it is a git checkout, the root checkout that holds its worktrees."""
    found = [Path(top)]
    if os.path.lexists(os.path.join(top, ".git")):
        done = subprocess.run(["git", "-C", str(top), "rev-parse", "--path-format=absolute", "--git-common-dir"],
                              capture_output=True, env=git_environment(), timeout=TOOL_SECONDS)
        if done.returncode:
            raise Refused(f"git rev-parse failed in {top} (exit {done.returncode})")
        found.append(Path(os.fsdecode(done.stdout).rstrip("\n")).parent)
    return found


def outside(directory, what, top):
    try:
        mode = os.lstat(directory).st_mode
    except OSError as error:
        raise Refused(f"the directory {directory} of {what} cannot be read ({type(error).__name__})") from error
    if not stat.S_ISDIR(mode):
        raise Refused(f"{directory} of {what} is not a directory")
    real = Path(os.path.realpath(directory))
    for repository in repositories(top):
        held = Path(os.path.realpath(repository))
        if real.is_relative_to(held) or held.is_relative_to(real):
            raise Refused(f"the directory {directory} of {what} must lie outside the repository")


def git_environment():
    env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_SYSTEM=os.devnull)
    return env


def check_place(clone, parts, what):
    """The place must be absent from the clone and ignored by the app's own .gitignore."""
    clone = Path(clone)
    if not os.path.lexists(clone / ".git"):
        raise Refused(f"the app's source {clone} is not a git clone")
    path = clone
    for number, part in enumerate(parts):
        try:
            names = os.listdir(path)
        except OSError as error:
            raise Refused(f"the app's source cannot be read on the way to the place of {what} "
                          f"({type(error).__name__})") from error
        if any(name != part and fold(name) == fold(part) for name in names):
            raise Refused(f"the place of {what} differs only in case from an entry of the app's source")
        path = path / part
        if part not in names:
            break
        if number == len(parts) - 1:
            raise Refused(f"the place of {what} is already in the app's source; it must be absent")
        if not stat.S_ISDIR(os.lstat(path).st_mode):
            raise Refused(f"the way to the place of {what} holds an entry that is not a directory")
    done = subprocess.run(["git", "-C", str(clone), "-c", "core.excludesFile=" + os.devnull,
                           "check-ignore", "-v", "-z", "--stdin"], input=os.fsencode("/".join(parts) + "/\0"),
                          capture_output=True, env=git_environment(), timeout=TOOL_SECONDS)
    if done.returncode not in (0, 1):
        raise Refused(f"git check-ignore of the app's source failed (exit {done.returncode})",
                      done.stderr.decode("utf-8", "replace"))
    fields = os.fsdecode(done.stdout).split("\0")
    ignored = (done.returncode == 0 and len(fields) >= 4 and os.path.basename(fields[0]) == ".gitignore"
               and not os.path.isabs(fields[0]) and not fields[2].startswith("!"))
    if not ignored:
        raise Refused(f"the place of {what} is not ignored by the app's own .gitignore")


def walk(directory, what):
    """[(relative path, None for a directory or (size, sha256))] of what is laid in, sorted.
    Hidden entries are left out, as the oracle daemon leaves them out of every tree it sends; an
    entry of another kind than a file or a directory is refused wherever it stands."""
    entries, others, total, seen = [], 0, 0, 0

    def visit(path, prefix, hidden):
        nonlocal others, total, seen
        try:
            names = sorted(os.listdir(path))
        except OSError as error:
            raise Refused(f"a directory of {directory} cannot be read ({type(error).__name__})") from error
        shown = [name for name in names if not name.startswith(".")]
        if len({fold(name) for name in shown}) != len(shown):
            raise Refused(f"{directory} of {what} holds names that differ only in case")
        for name in names:
            seen += 1
            if seen > MAX_ENTRIES:
                raise Refused(f"{directory} of {what} holds more than {MAX_ENTRIES} entries")
            child = os.path.join(path, name)
            mode = os.lstat(child).st_mode
            skip = hidden or name.startswith(".")
            relative = prefix + name
            if stat.S_ISDIR(mode):
                if not skip:
                    if not name.isprintable():
                        raise Refused(f"{directory} of {what} holds a name that is not printable text")
                    entries.append((relative, None))
                visit(child, relative + "/", skip)
            elif not stat.S_ISREG(mode):
                others += 1
            elif not skip:
                if not name.isprintable():
                    raise Refused(f"{directory} of {what} holds a name that is not printable text")
                data = read_bytes(child, MAX_FILE, f"a file of {directory}")
                total += len(data)
                if total > MAX_TOTAL:
                    raise Refused(f"the files of {directory} are larger than {MAX_TOTAL} bytes together")
                entries.append((relative, (len(data), hashlib.sha256(data).hexdigest())))

    visit(str(directory), "", False)
    if others:
        raise Refused(f"{directory} of {what} holds {others} entries that are neither files nor directories")
    if not any(found for _, found in entries):
        raise Refused(f"{directory} of {what} holds no file to lay in")
    return sorted(entries)


class Assets:
    """The checked declaration of one scenario and what its directory holds."""

    def __init__(self, directory, place, entries):
        self.directory, self.place, self.entries = directory, place, entries
        whole = ["/".join(place), [[name, found and found[1]] for name, found in entries]]
        self.digest = hashlib.sha256(json.dumps(whole, separators=(",", ":")).encode()).hexdigest()

    @property
    def files(self):
        return [name for name, found in self.entries if found]

    def data(self, name):
        """The bytes of one file, those the digest was taken of."""
        found = dict(self.entries)[name]
        data = read_bytes(self.directory / name, MAX_FILE, f"a file of {self.directory}")
        if hashlib.sha256(data).hexdigest() != found[1]:
            raise Refused(f"a file of {self.directory} changed while it was read")
        return data

    def lay(self, source):
        """Writes the files below the place in `source`, where it must be absent. Returns their paths."""
        path = Path(source)
        for part in self.place:
            path = path / part
            try:
                path.mkdir()
            except FileExistsError:
                if not stat.S_ISDIR(path.lstat().st_mode):
                    raise Refused("the way to the place of the assets holds an entry that is not a directory")
        written = []
        for name, found in self.entries:
            target = path / name
            if found is None:
                target.mkdir()
            else:
                with open(target, "xb") as stream:
                    stream.write(self.data(name))
                written.append(target)
        return written


def load(records, clone, top):
    """The assets of the scenario whose directory is `records`, or None where it has no assets.json.
    `clone` is the top of the app's source, `top` the checkout that asks."""
    if not declared(records):
        return None
    directory, place = declaration(records)
    what = f"{records}/{FILE}"
    outside(directory, what, top)
    check_place(clone, place, what)
    return Assets(directory, place, walk(directory, what))


def may_be_aac(head):
    """Whether a file that begins with `head` is a container that AAC sound comes in: MPEG-4, ADTS,
    ADIF or CAF. A picture in MPEG-4's box form (HEIC, AVIF) is none."""
    if head.startswith(b"ID3") and len(head) >= 10 and all(byte < 128 for byte in head[6:10]):
        size = 0
        for byte in head[6:10]:
            size = size << 7 | byte
        head = head[10 + size:]
    return (head[4:8] == b"ftyp" and head[8:12] not in PICTURE_BRANDS or head.startswith((b"ADIF", b"caff"))
            or len(head) >= 2 and head[0] == 0xFF and head[1] & 0xF6 == 0xF0)


def tool(command, failure):
    try:
        done = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, timeout=TOOL_SECONDS)
    except (OSError, subprocess.TimeoutExpired) as error:
        raise Refused(f"{failure} ({type(error).__name__})", str(error)) from error
    if done.returncode:
        raise Refused(f"{failure} (exit {done.returncode})", done.stderr.decode("utf-8", "replace"))
    return done.stdout


def is_aac_sound(ffprobe, path):
    out = tool([ffprobe, "-v", "error", "-show_entries", "stream=codec_type,codec_name:stream_disposition=attached_pic",
                "-of", "json", f"file:{path}"], "ffprobe failed on a file of the assets")
    try:
        streams = json.loads(out)["streams"]
        # A picture attached to a sound is its cover; any other video stream makes the file a film.
        film = any(s["codec_type"] == "video" and not s.get("disposition", {}).get("attached_pic") for s in streams)
        return not film and any(s["codec_type"] == "audio" and s["codec_name"] == "aac" for s in streams)
    except (ValueError, KeyError, TypeError, AttributeError) as error:
        raise Refused("ffprobe gave no usable answer for a file of the assets", str(error)) from error


def convert_sounds(paths):
    """Rewrites each AAC sound among `paths` as WAV under its own name, when the optional AAC
    decoder is absent (PROMPT.md §2.2 item 9: an aid of the tests alone). Returns how many."""
    candidates = []
    for path in paths:
        with open(path, "rb") as stream:
            head = stream.read(12)
            if head.startswith(b"ID3"):
                head += stream.read()
        if may_be_aac(head):
            candidates.append(path)
    if not candidates:
        return 0
    ffmpeg, ffprobe = shutil.which("ffmpeg"), shutil.which("ffprobe")
    if not ffmpeg or not ffprobe:
        raise Refused(f"{len(candidates)} files of the assets may hold AAC sound, which is laid in as WAV for "
                      "Nashi: this needs ffmpeg and ffprobe on PATH")
    converted = 0
    for path in candidates:
        if not is_aac_sound(ffprobe, path):
            continue
        with tempfile.TemporaryDirectory(dir=path.parent, prefix=".converting-") as scratch:
            wave = os.path.join(scratch, "sound.wav")
            tool([ffmpeg, "-v", "error", "-nostdin", "-i", f"file:{path}", "-map", "0:a:0", "-c:a", "pcm_s16le",
                  "-f", "wav", f"file:{wave}"], "ffmpeg failed to make WAV of a sound of the assets")
            if not os.path.isfile(wave):
                raise Refused("ffmpeg made no WAV of a sound of the assets")
            os.replace(wave, path)
        converted += 1
    return converted


def main(records):
    """scenario_assets.py <scenario directory>...: the directory each assets.json names, NUL after
    each, for harness/private_text.py. Exit 1 with a message that names no asset."""
    try:
        sys.stdout.buffer.write(b"".join(os.fsencode(declaration(one)[0]) + b"\0" for one in records))
    except Refused as error:
        print(f"scenario-assets: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
