#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Keep each item run's descendants together, including detached processes."""
import os
from pathlib import Path
import signal
import subprocess
import sys

sys.dont_write_bytecode = True
from long_run_worker import enable_subreaper, reap_children


ROOT = Path(__file__).resolve().parent.parent


def shared_oracle(pid):
    """Recognize the root service and launcher (oracle/README.md, Shared service launch, version 1)."""
    try:
        arguments = Path(f"/proc/{pid}/cmdline").read_bytes().rstrip(b"\0").split(b"\0")
    except (FileNotFoundError, ProcessLookupError):
        return False
    daemon = os.fsencode(ROOT / "harness/oracle-daemon")
    env = os.fsencode(ROOT / "harness/env.sh")
    return (arguments == [daemon]
            or arguments == [b"/usr/bin/env", b"python3", daemon]
            or (len(arguments) == 2 and os.path.basename(arguments[0]) == b"python3"
                and arguments[1] == daemon)
            or arguments == [b"bash", b"-c", b'. "$1" && exec "$2"', b"oracle-daemon", env, daemon])


def collect_ended(child):
    """Collect adopted processes that have ended. The command's status stays for its Popen."""
    while True:
        try:
            ended = os.waitid(os.P_ALL, 0, os.WEXITED | os.WNOHANG | os.WNOWAIT)
        except ChildProcessError:
            return
        if ended is None or ended.si_pid == child.pid:
            return
        os.waitpid(ended.si_pid, 0)


def main(reply_fd, argv):
    enable_subreaper()
    cancelled = False

    def cancel(*_):
        nonlocal cancelled
        cancelled = True

    signal.signal(signal.SIGTERM, cancel)
    child = subprocess.Popen(argv, start_new_session=True)
    try:
        with os.fdopen(reply_fd, "w") as reply:
            reply.write(f"{child.pid}\n")
        while not cancelled:
            try:
                return child.wait(timeout=0.1)
            except subprocess.TimeoutExpired:
                collect_ended(child)
        try:
            os.killpg(child.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        try:
            child.wait(timeout=2)
        except subprocess.TimeoutExpired:
            pass
        return 143
    finally:
        reap_children(child, preserve=shared_oracle)


if __name__ == "__main__":
    sys.exit(main(int(sys.argv[1]), sys.argv[2:]))
