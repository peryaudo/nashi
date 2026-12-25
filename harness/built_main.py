# SPDX-License-Identifier: Apache-2.0
"""The commits of main whose build a landing has seen succeed (failure-origin.md, "Built commits
of main", record version 1). harness/land writes the record and harness/failure-origin reads it."""
import json
import os
from pathlib import Path
import re
import subprocess

from check_worker import unique_fields
from flaky_observations import regular

RECORD = Path("harness/state/built-main.json")
LIMIT = 200
COMMIT = re.compile(r"[0-9a-f]{40}(?:[0-9a-f]{24})?")
BUILD = "tools/build --build-tests"
# What BUILD reads: the sources and unit tests of the package, the pins, and the tools that build them.
BUILD_READS = re.compile(
    r"(?:Sources|Tests|ThirdParty|toolchain|conformance/ProbeKit|oracle/OracleHost"
    r"|tools/(?:api-usage|swift-decls|jpeg-flow))/"
    r"|(?:Package\.(?:swift|resolved)|Makefile|tools/(?:build|build-harfbuzz|gen-registry)"
    r"|harness/(?:env\.sh|limited|checkout_env\.py|target_modules\.py|build_units\.py|relocation\.py|first_build\.py))\Z")


def checked_path(root):
    path = Path(root) / RECORD
    if any(parent.is_symlink() for parent in (path.parent, path.parent.parent)):
        raise ValueError(f"{RECORD}: expected a directory above it")
    return path


def read(root):
    """The recorded commits, oldest first; None when there is no record."""
    try:
        with regular(checked_path(root), os.O_RDONLY, "rb") as stream:
            saved = json.load(stream, object_pairs_hook=unique_fields)
    except FileNotFoundError:
        return None
    commits = saved.get("commits") if isinstance(saved, dict) else None
    if (not isinstance(commits, list) or set(saved) != {"version", "commits"}
            or type(saved["version"]) is not int or saved["version"] != 1 or len(commits) > LIMIT
            or not all(isinstance(name, str) and COMMIT.fullmatch(name) for name in commits)
            or len(set(commits)) != len(commits)):
        raise ValueError(f"{RECORD}: invalid record")
    return commits


def add(root, commit):
    """Records `commit` as the newest one. The caller holds the lock of harness/commit-main.

    A record that cannot be read is started anew, and the diagnostic is returned."""
    diagnostic = None
    try:
        commits = read(root) or []
    except (OSError, ValueError, RecursionError) as error:
        commits, diagnostic = [], f"{error}; started anew"
    path = checked_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)
    pending = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    with pending.open("x", encoding="utf-8") as stream:
        json.dump(dict(version=1, commits=[*(name for name in commits if name != commit), commit][-LIMIT:]), stream)
    pending.replace(path)
    return diagnostic


def recorded(root, where, base):
    """Whether `base` is recorded, or follows a recorded commit and changes nothing the build reads
    since. `where` is a checkout that has the commits."""
    def git(*args, statuses=(0,)):
        done = subprocess.run(["git", "-C", str(where), *args], capture_output=True)
        if done.returncode not in statuses:
            raise subprocess.CalledProcessError(done.returncode, done.args, done.stdout, done.stderr)
        return done

    for commit in reversed(read(root) or []):
        if commit == base:
            return True
        if git("merge-base", "--is-ancestor", commit, base, statuses=(0, 1)).returncode:
            continue
        changed = git("diff", "--no-renames", "--name-only", "-z", commit, base).stdout.split(b"\0")[:-1]
        if not any(BUILD_READS.match(os.fsdecode(path)) for path in changed):
            return True
    return False
