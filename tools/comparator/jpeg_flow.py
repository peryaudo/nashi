# SPDX-License-Identifier: Apache-2.0
"""What the source of a probe does with its JPEG pictures: tools/jpeg-flow, built and asked
(its README states the report's format)."""
import atexit
import json
import os
import re
import resource
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "harness"))
from hang_limit import HANG_LIMIT  # noqa: E402

FORMAT = 1
# A source without one of these has no JPEG to decode, and one without a recording call holds nothing to
# compare: the tool is not asked about either.
MENTIONS_JPEG = re.compile(rb"(?i)jpe?g|/9j/|\b255\s*,\s*216\b|\b0xff\s*,\s*0xd8\b")
RECORDS = re.compile(rb"\b(?:record|samples)\b")


class Failed(Exception):
    """The tool could not be built or run, or did not answer as its README says."""


BINARY = os.path.join(ROOT, ".build", "debug", "jpeg-flow")
INPUTS = ("Package.swift", "toolchain/SWIFT_VERSION", "tools/jpeg-flow/Sources/JpegFlow")
RUN = subprocess.run  # as it was at import, whatever a test of a caller replaces later

_built = []  # the directory holding this process's copy of the tool
_reports = {}  # source bytes -> [(compiled key pattern, is exact text, jpeg, empty)]


def run(command, timeout, what, **options):
    try:
        done = RUN(command, stdin=subprocess.DEVNULL, capture_output=True, timeout=timeout, **options)
    except (OSError, subprocess.TimeoutExpired) as error:
        raise Failed("%s could not run: %s" % (what, type(error).__name__))
    if done.returncode != 0:
        raise Failed("%s ended with status %d" % (what, done.returncode))
    return done.stdout


def fresh():
    """Whether the built tool is newer than everything it is built from."""
    try:
        built = os.stat(BINARY).st_mtime_ns
        paths = []
        for name in INPUTS:
            path = os.path.join(ROOT, name)
            paths += [path] + ([entry.path for entry in os.scandir(path)] if os.path.isdir(path) else [])
        return all(os.stat(path).st_mtime_ns <= built for path in paths)
    except OSError:
        return False


def build():
    """Builds the tool unless it is current. SwiftPM stops for ever under a limit of its address
    space, which the comparator's own tests run with, so there it is refused."""
    if fresh():
        return
    if resource.getrlimit(resource.RLIMIT_AS)[0] != resource.RLIM_INFINITY:
        raise Failed("tools/jpeg-flow is not built and cannot be under a limit of the address space: "
                     "run `swift build --product jpeg-flow` first")
    run(["bash", "-c", ". harness/env.sh && swift build --product jpeg-flow"], HANG_LIMIT,
        "swift build --product jpeg-flow", cwd=ROOT)
    try:
        os.utime(BINARY)  # a build that had nothing to link leaves the file as old as it was
    except OSError as error:
        raise Failed("swift build --product jpeg-flow left no .build/debug/jpeg-flow: %s" % error.strerror)


def tool():
    """The built tool, under a name of this process: a build beside this one takes the shared file
    away while it links it anew."""
    for _ in range(5):
        if _built:
            break
        build()
        own = tempfile.TemporaryDirectory(prefix="jpeg-flow-", dir=os.path.join(ROOT, ".build"))
        try:
            os.link(BINARY, os.path.join(own.name, "jpeg-flow"))
        except FileNotFoundError:
            own.cleanup()
            continue
        _built.append(own)
        atexit.register(own.cleanup)
    if not _built:
        raise Failed("swift build --product jpeg-flow left no .build/debug/jpeg-flow in 5 builds")
    return os.path.join(_built[0].name, "jpeg-flow")


def parse(output):
    """The records of the tool's report, each (key pattern, whether it is a whole text, jpeg, empty)."""
    try:
        report = json.loads(output)
        if report["format"] != FORMAT:
            raise ValueError
        records = []
        for record in report["records"]:
            parts, jpeg, empty = record["key"], record["jpeg"], record["empty"]
            if type(jpeg) is not bool or type(empty) is not bool or not all(part is None or type(part) is str for part in parts):
                raise ValueError
            # A part not known stands for text without "_", which ends the words of a key.
            pattern = re.compile("".join("[^_]*" if part is None else re.escape(part) for part in parts))
            records.append((pattern, None not in parts, jpeg, empty))
    except (ValueError, KeyError, TypeError):
        raise Failed("tools/jpeg-flow answered in another format than version %d of its README" % FORMAT)
    return records


def report(source):
    if source not in _reports:
        with tempfile.TemporaryDirectory(prefix="jpeg-flow-source-") as directory:
            path = os.path.join(directory, "probe.swift")
            with open(path, "wb") as file:
                file.write(source)
            _reports[source] = parse(run([tool(), path], HANG_LIMIT, "tools/jpeg-flow"))
    return _reports[source]


def holds(source, key):
    """Whether the records of `source` under `key` hold pixels of a decoded JPEG and nothing else:
    True or False, or None when no record of the source gives that key."""
    if not (MENTIONS_JPEG.search(source) and RECORDS.search(source)):
        return None
    found = [record for record in report(source) if record[0].fullmatch(key)]
    found = [record for record in found if record[1]] or found
    if not found:
        return None
    return any(jpeg for _, _, jpeg, _ in found) and all(jpeg or empty for _, _, jpeg, empty in found)
