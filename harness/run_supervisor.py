#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Keep each item run's descendants together, including detached processes."""
import os
import signal
import subprocess
import sys

sys.dont_write_bytecode = True
from long_run_worker import enable_subreaper, reap_children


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
                continue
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
        reap_children(child)


if __name__ == "__main__":
    sys.exit(main(int(sys.argv[1]), sys.argv[2:]))
