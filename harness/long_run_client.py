# SPDX-License-Identifier: Apache-2.0
"""Send a long-run start to the supervisor of a Codex session."""

import json
import os
import socket
import sys

# harness/agent-step.md, long-run protocol v1.
SOCKET_ENV = "NASHI_LONG_RUN_SOCKET"
MAX_REQUEST = 128 * 1024


def main():
    request = json.dumps([os.getcwd(), *sys.argv[1:]]).encode()
    if len(request) > MAX_REQUEST:
        raise ValueError(f"start request exceeds the {MAX_REQUEST}-byte JSON packet limit")
    with socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as conn:
        conn.settimeout(25)
        path = os.environ[SOCKET_ENV]
        try:
            conn.connect(path)
        except OSError as error:
            raise OSError(f"connecting to {path}: {error.strerror}") from error
        conn.sendall(request)
        status, stdout, stderr = json.loads(conn.recv(MAX_REQUEST))
    sys.stdout.write(stdout)
    sys.stderr.write(stderr)
    return status


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError) as error:
        sys.exit(f"long-run: supervisor request failed: {error}")
