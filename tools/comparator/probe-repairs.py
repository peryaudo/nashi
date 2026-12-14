# SPDX-License-Identifier: Apache-2.0
"""Read committed probe repair inputs for harness/flaky (harness/failure-origin.md)."""
from collections import defaultdict
from functools import lru_cache
import json
import re
import subprocess
import sys

sys.dont_write_bytecode = True
import judge


def git(*args):
    return subprocess.check_output(["git", *args])


@lru_cache(maxsize=None)
def tree_entries(ref):
    return [entry.split(b"\t", 1) for entry in git("ls-tree", "-z", ref).split(b"\0") if entry]


def optional_list(tip, parts):
    path = "/".join(parts)
    # A list may be absent before its first record. Reject other spellings and non-file entries.
    ref = tip
    for part in parts:
        basename = part.encode()
        matching = [(metadata, name) for metadata, name in tree_entries(ref) if name.lower() == basename.lower()]
        if not matching:
            return ""
        if len(matching) != 1 or matching[0][1] != basename:
            raise ValueError(f"{path}: invalid list spelling")
        mode, kind, ref = matching[0][0].decode().split()
        if kind != ("blob" if part == parts[-1] else "tree"):
            raise ValueError(f"{path}: invalid list entry")
    if mode not in ("100644", "100755"):
        raise ValueError(f"{path}: expected a committed regular file")
    try:
        return git("cat-file", "blob", ref).decode("utf-8")
    except UnicodeError:
        raise ValueError(f"{path}: invalid UTF-8") from None


def probe_goals(tip):
    listed = set(judge.parse_target_areas(optional_list(tip, judge.TARGET_AREAS_FILE) or "\n"))
    public = defaultdict(list)
    holdout = set()
    seen = set()
    for kind in (judge.PUBLIC, judge.HOLDOUT):
        held = kind == judge.HOLDOUT
        for suffix, parts in (("Varying", judge.VARYING_FILES[kind]),
                              ("Quarantined", judge.QUARANTINE_FILES[kind])):
            contents = optional_list(tip, parts)
            label = "/".join(parts)
            if suffix == "Varying":
                identifiers = judge.parse_varying_list(contents, label)
            else:
                judge.parse_id_list(contents, label, secret=True)
                identifiers = [match[1] for line in contents.split("\n")
                               if (match := re.fullmatch(r"\s*(\S+)\s+oracle: [1-9][0-9]* runs did not agree\s*",
                                                         line.split("#", 1)[0]))]
            for probe in sorted(identifiers):
                area = judge.area_of(probe)
                if (suffix, probe) in seen:
                    raise ValueError(f"{label}: probe is listed in both sets")
                seen.add((suffix, probe))
                if held:
                    holdout.add((area, suffix))
                else:
                    public[area, suffix].append(probe)
    goals = []
    for area, suffix in sorted(public.keys() | holdout):
        repair = area + suffix
        scope = ", ".join(f"`{probe}`" for probe in public[area, suffix])
        if (area, suffix) in holdout:
            scope = f"{scope} and some holdout probes" if scope else "some holdout probes"
        if suffix == "Varying":
            action = ("Repair what varies under `Sources/`" if area in listed else
                      "List the area or explain why it cannot be listed in `docs/known-gaps.md`")
            goal = (f"Make each varying probe of `{area}` give the same result in every run on one tree "
                    f"({scope}). {action}. Do not change a probe or golden to achieve this.")
        else:
            goal = (f"Have the probe author make each quarantined probe of `{area}` record what does not vary "
                    f"between simulator runs ({scope}). Have the oracle answer again and clear quarantine "
                    "by §7.2, or explain why it cannot in `docs/known-gaps.md`.")
        goals.append(dict(area=area, kind=suffix.lower(), repair=repair,
                          line=f"- [ ] fix {repair} -- {goal}"))
    return goals


if __name__ == "__main__":
    try:
        tip, = sys.argv[1:]
        if not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", tip):
            raise ValueError("expected a commit ID")
        print(json.dumps(probe_goals(tip)))
    except (OSError, ValueError, judge.ConformError, subprocess.CalledProcessError) as error:
        sys.exit(f"probe-repairs: {error}")
