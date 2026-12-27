# SPDX-License-Identifier: Apache-2.0
"""The line of landings (harness/land-result.md, "The line") and its build at normal priority
(harness/run-priority.md, "The build of a landing in line").

harness/land calls `enter` and `run_at_normal_priority`. `landing_line.py --build <status file>`
keeps such a build, in a service of the user's systemd manager.
"""
import fcntl
import json
import os
from pathlib import Path
import re
import select
import signal
import stat
import subprocess
import sys
import time
from contextlib import ExitStack, contextmanager

sys.dont_write_bytecode = True
import landing_group
from long_run_worker import child_pids, enable_subreaper, reap_children

TICKETS = "nashi-line"
CHECK_QUEUE = "nashi-check-line"
CHECK_ACTIVE = "nashi-check-active"
IDLE_LANDINGS = "nashi-landing-wait"
ITEM_ID = re.compile(r"[A-Za-z0-9_.+-]+(?:/[A-Za-z0-9_.+-]+)*")
CHECK_LIMIT = "NASHI_FULL_CPU_CHECKS"
# The time a waiting landing entered the line, on the system's monotonic clock, and its process.
TICKET = re.compile(r"(?P<since>\d{20})-(?P<pid>[1-9]\d*)\Z")
RETRY_S = 0.2
CHECK_RETRY_S = 1
# How long what a finished build left behind may take to end by itself (harness/limited's watcher).
GRACE_S = 5
CGROUPS = Path("/sys/fs/cgroup")


class LineError(Exception):
    """The line or the build's service is not what it has to be."""


def stopped(pid):
    """Whether the process is stopped, so that it cannot take the line now."""
    try:
        stat = Path(f"/proc/{pid}/stat").read_bytes()
    except (FileNotFoundError, ProcessLookupError):
        return True
    return stat.rpartition(b")")[2].split()[0] in (b"T", b"t", b"Z")


def waiting(directory, on_error=None):
    """(ticket name, item) of the landings that wait now; removes what ended ones left."""
    found = []
    for path in directory.iterdir():
        if path.name.startswith("."):
            continue
        try:
            match = TICKET.match(path.name)
            if not match or path.is_symlink() or (path.exists() and not path.is_file()):
                raise LineError(f"{path}: not a ticket of the line")
            with regular_file(path, "r") as stream:
                try:
                    fcntl.flock(stream, fcntl.LOCK_SH | fcntl.LOCK_NB)
                except BlockingIOError:
                    if not stopped(int(match["pid"])):
                        item = stream.read()
                        if on_error is not None and not ITEM_ID.fullmatch(item):
                            raise LineError(f"{path}: invalid item ID")
                        found.append((path.name, item))
                    continue
                path.unlink(missing_ok=True)
        except FileNotFoundError:
            continue
        except (OSError, LineError, ValueError) as error:
            if on_error is None:
                raise
            on_error(error)
    return found


def regular_file(path, mode):
    """Open a line record without following links or waiting on a FIFO."""
    stream = open(path, mode, encoding="utf-8",
                  opener=lambda name, flags: os.open(name, flags | os.O_NOFOLLOW | os.O_NONBLOCK))
    if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
        stream.close()
        raise LineError(f"{path}: not a regular file of the line")
    return stream


def idle_directory(root):
    directory = Path(root, ".git", IDLE_LANDINGS)
    if directory.is_symlink():
        raise LineError(f"{directory}: not a directory of landing waits")
    return directory


@contextmanager
def idle_landing(root, item):
    """Publish a locked ticket for a peer wait or a refused check admission."""
    directory = idle_directory(root)
    directory.mkdir(exist_ok=True)
    path = directory / f"{time.monotonic_ns():020d}-{os.getpid()}"
    temporary = path.with_name("." + path.name)
    with regular_file(temporary, "x") as ticket:
        try:
            fcntl.flock(ticket, fcntl.LOCK_EX)
            ticket.write(item)
            ticket.flush()
            os.replace(temporary, path)
            yield
        finally:
            path.unlink(missing_ok=True)
            temporary.unlink(missing_ok=True)


def idle_landings(root):
    """The item IDs with readable, live wait tickets (harness/run-priority.md)."""
    def unreadable(error):
        print(f"landing wait ticket cannot be read: {error}", file=sys.stderr)

    try:
        return {item for _, item in waiting(idle_directory(root), on_error=unreadable)}
    except FileNotFoundError:
        return set()
    except (OSError, LineError) as error:
        unreadable(error)
        return set()


def first_rank(root):
    """(the IDs of the first rank of main's backlog, None), or (no IDs, why they cannot be read)."""
    try:
        backlog = subprocess.run(["git", "-C", root, "cat-file", "blob", "refs/heads/main:BACKLOG.md"],
                                 capture_output=True, check=True, timeout=60).stdout
        listed = subprocess.run([sys.executable, os.path.join(root, "tools", "next-work"), "--stdin"],
                                input=backlog, capture_output=True, check=True, timeout=60).stdout
        rank = json.loads(listed).get("first_rank", [])
        if not isinstance(rank, list) or not all(isinstance(item, str) for item in rank):
            raise ValueError("first_rank is no list of IDs")
    except (OSError, subprocess.SubprocessError, ValueError, AttributeError) as error:
        said = getattr(error, "stderr", None)
        return set(), f"{error}: {os.fsdecode(said).strip()[-300:]}" if said else str(error)
    return set(rank), None


def ordered(root, queue):
    """(the tickets in the order of the line, why a rank could not be read, or None): the items that
    main already holds with their group, then the first rank, then who waited longest."""
    rank, unread = first_rank(root)
    return sorted(queue, key=lambda entry: (landing_group.merged(root, entry[1]) is None,
                                            entry[1] not in rank, entry[0])), unread


def queued(root):
    """The landings that wait now, in the order of the line."""
    return ordered(root, waiting(Path(root, ".git", TICKETS)))[0]


def enter(root, item, tip=None):
    """Waits for the line and takes it. Returns (the open lock, to be kept until the process ends;
    how many other landings waited then; why a rank could not be read, or None; the ticket). With a
    `tip`, the holder of the line may take the landing along while it waits (landing_group).

    The kernel lock alone gives no order, so whoever gets it looks at the tickets and lets it go
    again unless it is first."""
    directory = Path(root, ".git", TICKETS)
    directory.mkdir(exist_ok=True)
    mine = f"{time.monotonic_ns():020d}-{os.getpid()}"
    temporary = directory / ("." + mine)
    with temporary.open("w", encoding="utf-8") as ticket:
        fcntl.flock(ticket, fcntl.LOCK_EX)
        ticket.write(item)
        ticket.flush()
        if tip is not None:
            landing_group.offer(root, mine, item, tip)
        os.replace(temporary, directory / mine)
        line = open(os.path.join(root, ".git", "nashi-land.lock"), "w")
        while True:
            # A landing of the version before waits here too, without a ticket.
            fcntl.flock(line, fcntl.LOCK_EX)
            queue = waiting(directory)
            listed, unread = ordered(root, queue)
            if not listed or listed[0][0] == mine:
                break
            fcntl.flock(line, fcntl.LOCK_UN)
            time.sleep(RETRY_S)
        (directory / mine).unlink(missing_ok=True)
    return line, sum(name != mine for name, _ in queue), unread, mine


def check_limit():
    default = max(2, (len(os.sched_getaffinity(0)) + 4) // 5)
    value = os.environ.get(CHECK_LIMIT, str(default))
    if not re.fullmatch(r"[1-9][0-9]{0,8}", value):
        raise LineError(f"{CHECK_LIMIT} must be a positive integer of at most nine digits")
    return int(value)


def check_cpu_room(root):
    try:
        result = subprocess.run([sys.executable, "-B", str(Path(root, "tools/load")),
                                 "--landing-check-room"], capture_output=True, check=True, timeout=10)
        room = json.loads(result.stdout)
        if type(room) is not bool:
            raise ValueError("expected a boolean")
    except (OSError, subprocess.SubprocessError, ValueError) as error:
        raise LineError(f"could not read CPU room from tools/load: {error}") from error
    return room


def enter_check(root, item, log):
    """Return the open ticket for the check, and seconds waiting (land-result.md)."""
    limit = check_limit()
    directory = Path(root, ".git", CHECK_QUEUE)
    active = Path(root, ".git", CHECK_ACTIVE)
    for place in (directory, active):
        place.mkdir(exist_ok=True)
        if place.is_symlink() or not place.is_dir():
            raise LineError(f"{place}: not a directory of the check line")
    mine = f"{time.monotonic_ns():020d}-{os.getpid()}"
    queued = directory / mine
    temporary = directory / ("." + mine)
    ticket = regular_file(temporary, "x")
    began = None
    try:
        fcntl.flock(ticket, fcntl.LOCK_EX)
        ticket.write(item)
        ticket.flush()
        with regular_file(Path(root, ".git", "nashi-check-line.lock"), "a") as lock, ExitStack() as wait:
            fcntl.flock(lock, fcntl.LOCK_EX)
            os.replace(temporary, queued)
            fcntl.flock(lock, fcntl.LOCK_UN)
            while True:
                fcntl.flock(lock, fcntl.LOCK_EX)
                queue = waiting(directory)
                # Rank only matters when several tickets are eligible.
                rank, unread = first_rank(root) if len(queue) > 1 else (set(), None)
                if unread:
                    raise LineError(f"could not order the check line: {unread}")
                queue.sort(key=lambda entry: (entry[1] not in rank, entry[0]))
                ahead = next(i for i, entry in enumerate(queue) if entry[0] == mine)
                if not ahead and (len(waiting(active)) < limit or check_cpu_room(root)):
                    os.replace(queued, active / mine)
                    break
                fcntl.flock(lock, fcntl.LOCK_UN)
                if began is None:
                    began = time.monotonic()
                    wait.enter_context(idle_landing(root, item))
                    log(f"waiting for a place to check ({ahead} ahead)")
                time.sleep(CHECK_RETRY_S)
        seconds = 0.0 if began is None else time.monotonic() - began
        if began is not None:
            log(f"wait for a place to check ended after {seconds:.1f}s")
        return ticket, seconds
    except BaseException:
        ticket.close()
        temporary.unlink(missing_ok=True)
        raise


def memory_limits():
    """(the slice of this process below the user's manager, or None; the properties that give a
    service the memory limit this process has)."""
    with open("/proc/self/cgroup", encoding="utf-8") as stream:
        paths = [line.rstrip("\n").split("::", 1)[1] for line in stream if line.startswith("0::")]
    if len(paths) != 1:
        raise LineError("/proc/self/cgroup does not name one cgroup")
    where, slice_name, managed, least = CGROUPS, None, False, {}
    for part in filter(None, paths[0].split("/")):
        where /= part
        if managed and part.endswith(".slice"):
            slice_name = part
        managed = managed or re.fullmatch(r"user@\d+\.service", part) is not None
        for name, key in (("memory.max", "MemoryMax"), ("memory.swap.max", "MemorySwapMax")):
            try:
                value = (where / name).read_text().strip()
            except FileNotFoundError:
                continue  # the memory controller is not on at this level
            if value != "max":
                least[key] = min(int(value), least.get(key, int(value)))
    return slice_name, [f"--property={key}={value}" for key, value in sorted(least.items())]


def service():
    """The systemd-run command that starts a service with this process's memory limit, or None
    where no service can be made."""
    try:
        slice_name, limits = memory_limits()
        command = ["systemd-run", "--user", "--quiet", "--collect", "--wait", "--property=OOMPolicy=continue",
                   *(["--slice=" + slice_name] if slice_name else []), *limits]
        done = subprocess.run([*command, "true"], stdin=subprocess.DEVNULL, capture_output=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired, ValueError, LineError):
        return None
    return command if done.returncode == 0 else None


def run_at_normal_priority(command, cwd, env, log):
    """Runs the command with its output in `log` and returns its status as subprocess does.

    From a lowered run it runs in a service of the user's systemd manager, at the manager's
    priority, and ends with this process: the keeper there reads a pipe that only we hold."""
    lowered = os.getpriority(os.PRIO_PROCESS, 0) > 0
    prefix = service() if lowered else None
    if prefix is None:
        if lowered:
            print("land: no systemd service can be made; building at the lower priority of the run",
                  file=sys.stderr, flush=True)
        return subprocess.run(command, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=log,
                              stderr=subprocess.STDOUT).returncode
    status = Path(f"{cwd}/.build/landing-build-status")
    status.parent.mkdir(parents=True, exist_ok=True)
    status.unlink(missing_ok=True)
    log.flush()
    client = subprocess.Popen([*prefix, "--pipe", f"--working-directory={cwd}", "--", sys.executable, "-B",
                               os.path.abspath(__file__), "--build", str(status)],
                              stdin=subprocess.PIPE, stdout=log, stderr=subprocess.STDOUT)
    try:
        try:
            client.stdin.write(json.dumps(dict(command=command, env=env)).encode() + b"\n")
            client.stdin.flush()
        except BrokenPipeError:
            pass  # the missing status says so
        ended = client.wait()
    finally:
        try:
            client.stdin.close()
        except BrokenPipeError:
            pass
    try:
        result = int(status.read_text())
        status.unlink()
    except (OSError, ValueError) as error:
        raise LineError(f"the service of the build gave no status (systemd-run exited {ended}): {error}") from error
    return result


def keep(status):
    """The service's side: one line of the standard input is the job, and its end means that the
    landing is gone. Everything the command started ends before this does, the processes in the
    scopes of harness/limited too, which are no part of the service."""
    said = bytearray()
    while not said.endswith(b"\n"):
        chunk = os.read(0, 1 << 16)
        if not chunk:
            return 1
        said += chunk
    job = json.loads(said)
    ended = False

    def end(*_):
        nonlocal ended
        ended = True

    signal.signal(signal.SIGTERM, end)
    enable_subreaper()

    def gone(wait):
        return ended or bool(select.select([0], [], [], wait)[0]) and not os.read(0, 1 << 16)

    child = subprocess.Popen(job["command"], env=job["env"], stdin=subprocess.DEVNULL)
    lost = False
    while child.poll() is None and not (lost := gone(0.1)):
        pass
    if not lost:
        deadline = time.monotonic() + GRACE_S
        while child_pids() and time.monotonic() < deadline and not gone(0.05):
            try:
                os.waitpid(-1, os.WNOHANG)
            except ChildProcessError:
                break
    reap_children(child)
    if lost:
        return 1
    Path(status).write_text(str(child.returncode))
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] != "--build":
        sys.exit("usage: harness/landing_line.py --build <status file>")
    sys.exit(keep(sys.argv[2]))
