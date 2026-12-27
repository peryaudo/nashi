# SPDX-License-Identifier: Apache-2.0
"""Optional library inventory and build record v1 (docs/spec/toolchain/optional-codecs.md)."""
import json
import os
import stat
import subprocess

PACKAGES = ("libheif",)
RECORD = "optional-libraries.json"
AREAS = ("conformance", "OPTIONAL_LIBRARIES.txt")


def available(package, timeout, env=None):
    command = ["pkg-config", "--exists", package]
    try:
        status = subprocess.run(command, timeout=timeout, env=env).returncode
    except (OSError, subprocess.TimeoutExpired) as error:
        raise ValueError("%s: %s" % (" ".join(command), error)) from error
    if status not in (0, 1):
        raise ValueError("%s exited with status %d" % (" ".join(command), status))
    return status == 0


def encode(libraries):
    return json.dumps({"version": 1, "libraries": libraries}, sort_keys=True) + "\n"


def read(path):
    def fields(pairs):
        result = dict(pairs)
        if len(result) != len(pairs):
            raise ValueError("duplicate member")
        return result

    try:
        with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK), encoding="utf-8") as file:
            if not stat.S_ISREG(os.fstat(file.fileno()).st_mode):
                raise ValueError("expected a regular file")
            record = json.load(file, object_pairs_hook=fields)
        if (type(record) is not dict or set(record) != {"version", "libraries"}
                or type(record["version"]) is not int or record["version"] != 1
                or type(record["libraries"]) is not dict or set(record["libraries"]) != set(PACKAGES)
                or any(type(value) is not bool for value in record["libraries"].values())):
            raise ValueError("expected an optional library record of version 1")
        return record["libraries"]
    except (OSError, ValueError, RecursionError) as error:
        raise ValueError("%s: %s" % (RECORD, error)) from error
