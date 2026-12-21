# SPDX-License-Identifier: Apache-2.0
"""Read committed probe repair inputs for harness/flaky (harness/failure-origin.md)."""
from collections import defaultdict
from functools import lru_cache
from hashlib import sha256
import json
from pathlib import Path
import re
import stat
import subprocess
import sys

sys.dont_write_bytecode = True
import judge

COMMIT = re.compile(r"[0-9a-f]{40}|[0-9a-f]{64}")
AREA = re.compile(r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*")
TRAILER = "Probe-Repair-Record"
KNOWN_GAPS = ("docs", "known-gaps.md")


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


@lru_cache(maxsize=None)
def probe_lists(tip):
    public = defaultdict(list)
    holdout = defaultdict(list)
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
                identifiers = disagreeing_ids(contents, label)
            for probe in sorted(identifiers):
                area = judge.area_of(probe)
                if (suffix, probe) in seen:
                    raise ValueError(f"{label}: probe is listed in both sets")
                seen.add((suffix, probe))
                if held:
                    holdout[area, suffix].append(probe)
                else:
                    public[area, suffix].append(probe)
    return public, holdout


@lru_cache(maxsize=None)
def quarantine_ids(tip):
    parts = judge.QUARANTINE_FILES[judge.PUBLIC]
    return disagreeing_ids(optional_list(tip, parts), "/".join(parts))


def disagreeing_ids(contents, label):
    judge.parse_id_list(contents, label, secret=True)
    return {match[1] for line in contents.split("\n")
            if (match := re.fullmatch(r"\s*(\S+)\s+oracle: [1-9][0-9]* runs did not agree\s*",
                                      line.split("#", 1)[0]))}


def oracle_record(root, area, measured, result_path):
    if (not AREA.fullmatch(area) or not COMMIT.fullmatch(measured)
            or not re.fullmatch(r"oracle/results/(?:conformance/holdout/)?[A-Za-z0-9_-]+\.json", result_path)):
        raise ValueError("invalid oracle repair record arguments")
    path = root / result_path
    if path.resolve() != path or not stat.S_ISREG(path.lstat().st_mode):
        raise ValueError("expected a regular oracle result file")
    try:
        result = json.loads(path.read_text(), object_pairs_hook=unique_fields)
        if (type(result["result"]) is not int or result["result"] != 1
                or result["kind"] != "run" or result["id"] != path.stem
                or type(result["exit"]) is not int or result["exit"] not in (0, 1)
                or result["ok"] is not (result["exit"] == 0)
                or not isinstance(result["probes"], list) or not result["probes"]):
            raise ValueError
        seen = set()
        all_golden = True
        quarantined = []
        for row in result["probes"]:
            probe, cached, status = row["id"], row["cached"], row["status"]
            if (not judge.PROBE_ID.fullmatch(probe) or judge.area_of(probe) != area
                    or probe in seen or type(cached) is not bool
                    or status not in ("golden", "quarantined", "build_error", "crash", "timeout")):
                raise ValueError
            seen.add(probe)
            all_golden &= status == "golden"
            if status == "quarantined" and not cached:
                quarantined.append(fingerprint(probe))
        if all_golden != result["ok"]:
            raise ValueError
    except (KeyError, TypeError, ValueError):
        raise ValueError(f"{result_path}: invalid or duplicate oracle result entries") from None
    if quarantined:
        print(json.dumps(dict(oracle=sorted(quarantined), measured=measured)))


def fingerprint(probe):
    return sha256(probe.encode()).hexdigest()


def unique_fields(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON field")
    return result


def records(tip):
    trailers = f"%(trailers:key={TRAILER},valueonly,unfold,separator=%x1f)"
    raw = git("log", "--first-parent", f"--grep=^{TRAILER}:", f"--format=%H%x00{trailers}", tip)
    for line in raw.decode().split("\n"):
        if not line:
            continue
        revision, _, value = line.partition("\0")
        try:
            row = json.loads(value, object_pairs_hook=unique_fields)
            if not isinstance(row, dict):
                raise ValueError
            if row.keys() in ({"landed", "commit", "scope"}, {"landed", "commit", "scope", "base"},
                              {"landed", "commit", "scope", "base", "explained"}):
                if (not AREA.fullmatch(row["landed"]) or not COMMIT.fullmatch(row["commit"])
                        or not COMMIT.fullmatch(row["scope"])
                        or git("rev-parse", revision + "^").decode().strip() != row["commit"]
                        or "base" in row and (not COMMIT.fullmatch(row["base"])
                                              or not ancestor(row["base"], row["commit"]))):
                    raise ValueError
                if "explained" in row:
                    if (not row["landed"].endswith("Quarantined")
                            or not isinstance(row["explained"], list)
                            or any(not judge.PROBE_ID.fullmatch(probe)
                                   or judge.area_of(probe) + "Quarantined" != row["landed"]
                                   for probe in row["explained"])
                            or row["explained"] != quarantine_explanations(
                                row["landed"].removesuffix("Quarantined"),
                                row["scope"], row["base"], row["commit"])):
                        raise ValueError
            elif row.keys() == {"nightly", "measured"}:
                scope = row["nightly"]
                if (not COMMIT.fullmatch(row["measured"]) or scope is not None
                        and (not isinstance(scope, str) or not all(AREA.fullmatch(area) for area in scope.split(","))
                             or len(set(scope.split(","))) != len(scope.split(",")))):
                    raise ValueError
            elif row.keys() == {"oracle", "measured"}:
                probes = row["oracle"]
                if (not COMMIT.fullmatch(row["measured"]) or not isinstance(probes, list) or not probes
                        or any(not re.fullmatch(r"[0-9a-f]{64}", probe) for probe in probes)
                        or len(set(probes)) != len(probes)):
                    raise ValueError
            else:
                raise ValueError
        except (TypeError, ValueError):
            raise ValueError(f"{revision}: invalid or duplicate {TRAILER} trailer") from None
        yield revision, row


@lru_cache(maxsize=None)
def ancestor(landing, measured):
    result = subprocess.run(["git", "merge-base", "--is-ancestor", landing, measured])
    if result.returncode not in (0, 1):
        result.check_returncode()
    return result.returncode == 0


def probes_at(tip, key):
    public, holdout = probe_lists(tip)
    return set(public.get(key, ())) | set(holdout.get(key, ()))


@lru_cache(maxsize=None)
def paths_changed(before, after, *paths):
    result = subprocess.run(["git", "--literal-pathspecs", "diff", "--quiet", "--no-ext-diff",
                             before, after, "--", *paths])
    if result.returncode not in (0, 1):
        result.check_returncode()
    return result.returncode == 1


@lru_cache(maxsize=None)
def gap_blocks(revision, path):
    text = optional_list(revision, path)
    # Top-level bullets, table rows and paragraphs can each carry a reason.
    return re.split(r"\n(?=[-+*] |\d+[.)] |[|#])|\n[ \t]*\n", text)


def gap_entries(revision, probe):
    area, name = probe.rsplit("/", 1)
    full_id = rf"(?<![\w/]){re.escape(probe)}(?![\w/])"
    short_id = rf"(?<![\w/]){re.escape(name)}(?![\w/])"
    area_id = rf"(?<![\w/]){re.escape(area)}(?:Varying|Quarantined)?(?![\w/])"
    legacy = [entry.strip() for entry in gap_blocks(revision, KNOWN_GAPS)
              if re.search(full_id, entry) or re.search(area_id, entry) and re.search(short_id, entry)]
    module, area_name = area.split("/")
    path = ("docs", "known-gaps", module, area_name + ".md")
    local = [entry.strip() for entry in gap_blocks(revision, path)
             if re.search(full_id, entry) or re.search(short_id, entry)]
    return sorted(legacy + local)


def repair_explanations(base, commit, covered):
    if base is None or paths_changed(base, commit, "Sources/"):
        return set()
    return {probe for probe in covered if gap_entries(commit, probe)
            and not paths_changed(base, commit, probe_source(probe))}


def probe_source(probe):
    return "/".join(judge.PROBE_DIRS[judge.PUBLIC] + judge.document_of(probe, judge.SUFFIX))


def quarantine_explanations(area, scope, base, commit):
    covered = {probe for probe in quarantine_ids(scope) & quarantine_ids(commit)
               if judge.area_of(probe) == area}
    return sorted(repair_explanations(base, commit, covered))


@lru_cache(maxsize=None)
def continuous_quarantine(commit, tip):
    path = "/".join(judge.QUARANTINE_FILES[judge.PUBLIC])
    revisions = git("log", "--first-parent", "--format=%H", f"{commit}..{tip}", "--", path).decode().splitlines()
    remaining = set(quarantine_ids(commit))
    for revision in revisions:
        remaining &= quarantine_ids(revision)
    return remaining


def explained_probes(tip, key, current, landings):
    explained, changed = set(), set()
    undecided = set(current)
    if not landings:
        return explained, changed
    latest_commit = landings[0]["commit"]
    for record in landings:
        if not undecided:
            break
        base, commit = record.get("base"), record["commit"]
        if base is None or paths_changed(base, commit, "Sources/"):
            continue
        at_scope = probe_lists(record["scope"])[0]
        at_landing = probe_lists(commit)[0]
        covered = undecided.intersection(at_scope.get(key, ()), at_landing.get(key, ()))
        if "explained" in record:
            covered &= set(record["explained"])
        else:
            covered = repair_explanations(base, commit, covered)
        for probe in covered:
            entries = gap_entries(commit, probe)
            source = probe_source(probe)
            golden = "/".join(judge.GOLDEN_DIRS[judge.PUBLIC] + judge.document_of(probe))
            undecided.remove(probe)
            current_entries = gap_entries(tip, probe)
            if key[1] == "Quarantined" and probe not in continuous_quarantine(commit, tip):
                if probe not in continuous_quarantine(latest_commit, tip):
                    changed.add(probe)
            elif entries == current_entries and not paths_changed(commit, tip, source, golden):
                explained.add(probe)
            # An edit already present at the latest repair follows that repair's judgment rule.
            elif (gap_entries(latest_commit, probe) != current_entries
                  or paths_changed(latest_commit, tip, source, golden)):
                changed.add(probe)
    return explained, changed


def actionable_probes(landing, repair_scope, judgments, key, current):
    if landing is None:
        return current
    pending = current & probes_at(repair_scope, key) & probes_at(landing, key)
    area, suffix = key
    hashes = {fingerprint(probe): probe for probe in pending} if suffix == "Quarantined" else {}
    for revision, record in judgments:
        if not pending:
            break
        if suffix == "Quarantined" and "oracle" in record:
            found = {hashes[value] for value in record["oracle"] if value in hashes} & pending
        elif suffix == "Varying" and "nightly" in record:
            scope = record["nightly"]
            if scope is not None and area not in scope.split(","):
                continue
            found = pending & probes_at(revision, key)
        else:
            continue
        if found and ancestor(landing, record["measured"]):
            pending -= found
    return current - pending


def probe_goals(tip, status=False):
    listed = set(judge.parse_target_areas(optional_list(tip, judge.TARGET_AREAS_FILE) or "\n"))
    public, holdout = probe_lists(tip)
    landings, explanations, judgments = {}, defaultdict(list), []
    keys = public.keys() | holdout.keys()
    if keys:
        for revision, record in records(tip):
            if "landed" in record:
                landings.setdefault(record["landed"], (revision, record["scope"], len(judgments)))
                explanations[record["landed"]].append(record)
            else:
                judgments.append((revision, record))
    goals = []
    for area, suffix in sorted(keys):
        repair = area + suffix
        key = area, suffix
        landing, repair_scope, count = landings.get(repair, (None, None, 0))
        current = probes_at(tip, key)
        explained, changed = explained_probes(tip, key, public.get(key, ()), explanations[repair])
        actionable = changed | actionable_probes(landing, repair_scope, judgments[:count], key,
                                                current - explained - changed)
        if not actionable:
            if status:
                state = "explained" if current == explained else "awaiting_judgment"
                goals.append(dict(area=area, kind=suffix.lower(), repair=repair, line=None, state=state))
            continue
        scope = ", ".join(f"`{probe}`" for probe in public.get(key, ()) if probe in actionable)
        if actionable.intersection(holdout.get(key, ())):
            scope = f"{scope} and some holdout probes" if scope else "some holdout probes"
        gaps = f"docs/known-gaps/{area}.md"
        if suffix == "Varying":
            action = ("Repair what varies under `Sources/`" if area in listed else
                      f"List the area or explain why it cannot be listed in `{gaps}`")
            goal = (f"Make the selected varying probes of `{area}` give the same result in every run on one tree "
                    f"({scope}). {action}. Do not change a probe or golden to achieve this.")
        else:
            goal = (f"Have the probe author make the selected quarantined probes of `{area}` record what does not vary "
                    f"between simulator runs ({scope}). Have the oracle answer again and clear quarantine "
                    f"by §7.2, or explain why it cannot in `{gaps}`.")
        goals.append(dict(area=area, kind=suffix.lower(), repair=repair,
                          line=f"- [ ] fix {repair} -- {goal}"))
        if status:
            goals[-1]["state"] = "actionable"
    return goals


def resolved_units(tip, units, base, new_listings=False):
    if not isinstance(units, list) or any(not isinstance(unit, str) for unit in units):
        raise ValueError("expected probe units from a check signature")

    def listed(ref):
        public, holdout = probe_lists(ref)
        return ({probe for (_, kind), probes in public.items() if kind == "Varying" for probe in probes}
                | {"sha256:" + fingerprint(probe) for (_, kind), probes in holdout.items()
                   if kind == "Varying" for probe in probes})

    current = listed(tip)
    if new_listings:
        added = current - listed(base)
        return sum(unit in added for unit in units)
    pending = set(units) - current
    repaired = set()
    if pending:
        for _, row in records(f"{base}..{tip}"):
            repair = row.get("landed", "")
            if not repair.endswith("Varying"):
                continue
            area = repair.removesuffix("Varying")
            public, holdout = probe_lists(row["scope"])
            covered = {area, *public.get((area, "Varying"), ())}
            covered.update("sha256:" + fingerprint(probe) for probe in holdout.get((area, "Varying"), ()))
            repaired.update(pending & covered)
            pending -= covered
            if not pending:
                break
    return sum(unit in current or unit in repaired for unit in units)


if __name__ == "__main__":
    try:
        if sys.argv[1:2] == ["--oracle"]:
            root, area, measured, path = sys.argv[2:]
            oracle_record(Path(root), area, measured, path)
        elif sys.argv[1:2] == ["--explain-quarantine"]:
            area, scope, base, commit = sys.argv[2:]
            if not AREA.fullmatch(area) or not all(COMMIT.fullmatch(ref) for ref in (scope, base, commit)):
                raise ValueError("invalid quarantine explanation arguments")
            print(json.dumps(quarantine_explanations(area, scope, base, commit)))
        else:
            tip, *options = sys.argv[1:]
            if (COMMIT.fullmatch(tip) and len(options) in (3, 4) and options[0] == "--resolve"
                    and COMMIT.fullmatch(options[2]) and options[3:] in ([], ["--new-listings"])):
                print(json.dumps(resolved_units(tip, json.loads(options[1]), options[2], len(options) == 4)))
                sys.exit(0)
            if not COMMIT.fullmatch(tip) or options not in ([], ["--status"]):
                raise ValueError("expected a commit ID and optional --status")
            print(json.dumps(probe_goals(tip, status=bool(options))))
    except (OSError, ValueError, judge.ConformError, subprocess.CalledProcessError) as error:
        sys.exit(f"probe-repairs: {error}")
