# SPDX-License-Identifier: Apache-2.0
"""Append to the dispatcher event journal (see harness/dispatch-journal.md)."""

from datetime import datetime, timezone
import json
import os
import stat
import time
import uuid


def append_event(directory, name, **fields):
    os.makedirs(directory, exist_ok=True)
    row = dict(t=datetime.fromtimestamp(time.time(), timezone.utc).isoformat(), event=name, **fields)
    if name in {"monitor-hook-rejection", "worker-hook-rejection"}:
        row["rejection_id"] = uuid.uuid4().hex
    data = (json.dumps(row) + "\n").encode()
    path = os.path.join(directory, "events.jsonl")
    fd = os.open(path, os.O_WRONLY | os.O_APPEND | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK, 0o666)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise ValueError(f"{path}: expected a regular file")
        if os.write(fd, data) != len(data):
            raise OSError(f"{path}: incomplete event write")
    finally:
        os.close(fd)
    return row
