# SPDX-License-Identifier: Apache-2.0
"""`nashi view` and `nashi run --window`: the GTK window on a running session.

docs/spec/NashiHost/SessionRequests.md, "Viewer".
"""
import argparse
import contextlib
import fcntl
import hashlib
import json
import os
from pathlib import Path
import select
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time

REPOSITORY = Path(__file__).resolve().parent
SOURCES = REPOSITORY / "viewer-gtk"
REQUIREMENT = "gtk4 >= 4.8"
INSTALL = ("Install them (Debian/Ubuntu: sudo apt install libgtk-4-dev pkg-config gcc; "
           "Fedora: sudo dnf install gtk4-devel pkgconf-pkg-config gcc), then run it again.")
# How long a session that was just launched may take until it answers.
STARTUP = 60


class Unavailable(Exception):
    """The viewer cannot be made here: exit code 2."""


class CompileFailed(Exception):
    pass


def add_command(commands, session_id):
    view = commands.add_parser("view", help="open a GTK window on a running session")
    view.add_argument("session", nargs="?", type=session_id)
    view.add_argument("--json", action="store_true")
    view.add_argument("--report-ready", action="store_true", help=argparse.SUPPRESS)
    return view


def pkg_config(*arguments):
    tool = shutil.which("pkg-config")
    if tool is None:
        raise Unavailable(f"nashi view needs GTK 4's development files and pkg-config, which is not installed. {INSTALL}")
    done = subprocess.run([tool, *arguments, REQUIREMENT], capture_output=True, text=True, timeout=60)
    if done.returncode != 0:
        raise Unavailable(f"nashi view needs GTK 4's development files ({REQUIREMENT}), which pkg-config "
                          f"does not find. {INSTALL}")
    return done.stdout.split()


def viewer_program(output=REPOSITORY / ".build/nashi-viewer"):
    """The compiled nashi-viewer-gtk, compiled now where the sources or GTK have changed."""
    flags = pkg_config("--cflags", "--libs")
    version = pkg_config("--modversion")
    compiler = shutil.which(os.environ.get("CC") or "cc")
    if compiler is None:
        raise Unavailable(f"nashi view needs a C compiler, and none is found. {INSTALL}")
    sources = [SOURCES / name for name in ("core.c", "core.h", "window.c")]
    digest = hashlib.sha256(json.dumps([compiler, flags, version]).encode())
    for source in sources:
        digest.update(source.read_bytes())
    directory = Path(output) / digest.hexdigest()
    program = directory / "nashi-viewer-gtk"
    if os.path.lexists(program):
        if not stat.S_ISREG(program.lstat().st_mode) or not os.access(program, os.X_OK):
            raise CompileFailed(f"{program} must be an executable regular file")
        return program
    directory.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=directory) as scratch:
        built = Path(scratch) / program.name
        done = subprocess.run([compiler, "-O2", "-o", built, *[s for s in sources if s.suffix == ".c"],
                               *flags, "-lm"], capture_output=True, text=True, timeout=300)
        if done.returncode != 0:
            raise CompileFailed(f"compiling nashi-viewer-gtk failed:\n{done.stderr.strip()[-4000:]}")
        os.replace(built, program)
    return program


@contextlib.contextmanager
def locked(path):
    with open(path, "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        yield


def mode_signature(directory):
    """Which `nashi clock mode` was run last in this session; None when none was."""
    try:
        info = os.lstat(directory / "clock-mode")
    except FileNotFoundError:
        return None
    return [info.st_ino, info.st_mtime_ns]


def clock_mode(nashi, directory, payload):
    """Sends a clock request once the session answers; the mode it then has."""
    deadline = time.monotonic() + STARTUP
    while True:
        try:
            report = nashi.session_request(directory, 20, "clock", payload.encode("ascii"))
            return report.decode("utf-8").split()[0]
        except ValueError as error:
            if "no request server" not in str(error) or not nashi.app_alive(directory) \
                    or time.monotonic() > deadline:
                raise


@contextlib.contextmanager
def attached_clock(nashi, directory):
    """The session's clock runs in real time while a window is attached and is put back after the
    last one, unless `nashi clock mode` said which mode it is to have."""
    state = directory / "viewer.clock"
    with open(directory / "viewer.attached", "a") as presence:
        with locked(directory / "viewer.lock"):
            fcntl.flock(presence, fcntl.LOCK_SH)
            if not os.path.lexists(state):
                specified = mode_signature(directory)
                try:
                    mode = clock_mode(nashi, directory, "status")
                    state.write_text(json.dumps({"version": 1, "mode": mode, "specified": specified}))
                    if specified is None and mode != "realtime":
                        clock_mode(nashi, directory, "mode realtime")
                except ValueError as error:
                    if not nashi.app_alive(directory):
                        raise
                    print(f"nashi: the clock is left as it is: {error}", file=sys.stderr)
        try:
            yield
        finally:
            with locked(directory / "viewer.lock"):
                try:
                    fcntl.flock(presence, fcntl.LOCK_EX | fcntl.LOCK_NB)
                except BlockingIOError:
                    pass  # another window is attached
                else:
                    restore_clock(nashi, directory, state)


def restore_clock(nashi, directory, state):
    if not os.path.lexists(state):
        return
    before = json.loads(nashi.regular_file(state).read_text())
    if (not isinstance(before, dict) or before.get("version") != 1
            or before.get("mode") not in ("settled", "manual", "realtime")):
        raise ValueError(f"{state} is malformed")
    if before.get("specified") == mode_signature(directory) and nashi.app_alive(directory):
        try:
            if clock_mode(nashi, directory, "status") != before["mode"]:
                clock_mode(nashi, directory, f"mode {before['mode']}")
        except (OSError, ValueError):
            if nashi.app_alive(directory):
                raise
    state.unlink()


def view(nashi, root, args):
    """Runs one window until it is closed or the session ends."""
    directory = nashi.session_directory(root, args.session)
    program = viewer_program()
    if not nashi.app_alive(directory):
        raise nashi.SessionNotFound(f"the app of session {directory.name} has ended")
    child, stopped = None, []

    def stop(number, frame):
        stopped.append(number)
        if child is not None:
            child.terminate()

    previous = {number: signal.signal(number, stop) for number in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP)}
    try:
        with attached_clock(nashi, directory):
            if stopped:
                return 0
            child = subprocess.Popen([program, directory], stdout=subprocess.PIPE)
            if stopped:
                child.terminate()
            for line in child.stdout:
                if line == b"ready\n" and args.report_ready:
                    print("ready", flush=True)
            status = child.wait()
    finally:
        for number, handler in previous.items():
            signal.signal(number, handler)
    if status != 0 and not stopped:
        raise ValueError(f"the viewer ended with status {status}")
    if (args.json or os.environ.get("NASHI_OUTPUT") == "json") and not args.report_ready:
        print(json.dumps({"ok": True}))
    return 0


def open_window(root, session):
    """Starts `nashi view` on its own, and returns once its window shows the app."""
    directory = root / "sessions" / session
    log = directory / "viewer.log"
    with log.open("wb") as errors:
        child = subprocess.Popen([sys.executable, REPOSITORY / "nashi", "view", session, "--report-ready"],
                                 cwd=root.parent, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                 stderr=errors, start_new_session=True)
    with child.stdout:
        if not select.select([child.stdout], [], [], STARTUP)[0]:
            return  # still starting; its diagnostics go to the log
        if child.stdout.readline() == b"ready\n":
            return
    child.wait()
    said = log.read_text(errors="replace").strip()
    raise ValueError(f"the window of session {session} did not open: {said or 'no diagnostic'}")
