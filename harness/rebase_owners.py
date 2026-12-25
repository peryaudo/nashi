# SPDX-License-Identifier: Apache-2.0
"""Resolve flow-owned Git rebase stops (harness/item-result.md, version 1)."""
import os
import shlex
import re
import stat
import subprocess
import tempfile
from pathlib import Path

from flow_common import AREA, HoldoutAnswer, compact, parsed, work_error
from rebase_forms import rebase_read_examples
from land_trial import judged
from record_files import is_record

ROLES = ("spec-author", "probe-author", "implementer")
GOLDEN_AREA = re.compile(r"conformance/goldens/(?:_holdout/)?(" + AREA + r")/")
MARKER = re.compile(rb"^(?P<run><+|\|+|=+|>+)(?:[ \t]|\r?$)")
# Worker write restrictions enforced by .claude/hooks/pretool.py.
HARNESS_PATH = re.compile(r"(^|/)(\.claude/|harness/|tools/|Makefile$|Package\.swift$)")
IMAGE_PATH = re.compile(r"(^|/)(conformance/(?!fixtures/)|docs/)(.*/)?[^/]*"
                        r"\.(png|jpe?g|gif|webp|heic|heif|tiff?|bmp|ico|icns)$", re.I)
DRIVERS = ("api-docs-merge", "lines-merge", "appends-merge")
NOTICES = {"NOTICE", "THIRD_PARTY_NOTICES.md", "NOTES_FOR_HUMAN.md", "DECISIONS.md"}


def rebase_read_help(owned, main_diff=None, *, codex_worktree=None):
    prefix = shlex.join(["cd", "--", str(codex_worktree)]) + " && " if codex_worktree else ""
    commands = "".join("  " + prefix + command + "\n"
                       for command in rebase_read_examples(owned, main_diff))
    command_rules = (
        "Use one command at a time. " if codex_worktree else
        "Run one read, or join reads with ; or &&, and pipe a read only into head -n <lines>, "
        "tail -n <lines> or wc -l. "
    )
    return (command_rules + "Read with a quoted search pattern, a literal sed range or "
            "these other forms, naming only the files assigned to you (adjust files, counts and "
            "patterns as needed; the merge driver snapshots named below are also readable):\n"
            + commands)


def protected_reason(path, item):
    if re.search(r"(^|/)(CLAUDE\.md|PROMPT\.md)$", path):
        return "only the planner and console may edit it"
    if path == "BACKLOG.md":
        return "reserved for backlog management"
    if not item.startswith("harness/") and HARNESS_PATH.search(path):
        return "workers may edit it only in a harness item"
    if IMAGE_PATH.search(path):
        return "image files are prohibited at this path"
    if path == "conformance/quarantine.txt":
        return "only conformance tools may edit it"
    if path.startswith("oracle/queue/"):
        return "reserved for the oracle"
    if path.rsplit("/", 1)[-1] == "AGENTS.md":
        return "workers may not write it"
    return None


def owner(path, item, commit_role, worked, available):
    if path.startswith(("docs/spec/", "api-docs/")):
        role = "spec-author"
    elif path.startswith(("conformance/probes/", "conformance/holdout/", "conformance/regressions/")):
        role = "probe-author"
    elif path.startswith("Sources/"):
        role = "spec-author" if commit_role == "spec-author" or (not commit_role and not worked) else "implementer"
    elif (path.startswith("ThirdParty/") or path in NOTICES
          or (item.startswith("harness/") and HARNESS_PATH.search(path))):
        role = "implementer"
    else:
        role = commit_role
    return role if role in available else "implementer"


def display(paths):
    shown = set()
    for path in paths:
        segments = path.split("/")
        lower = path.lower()
        if lower.startswith("conformance/holdout/"):
            segments = segments[:4]
        elif lower.startswith("conformance/goldens/_holdout/"):
            segments = segments[:5]
        elif lower.startswith("oracle/queue/"):
            segments = segments[:2]
        shown.add("/".join(segments))
    return compact(sorted(shown))


def completed_work(driver, root, error):
    history = root / "harness/state/history"
    records = [driver.run_dir]
    if history.is_dir():
        records.extend(path for path in history.iterdir() if path.name.startswith(driver.slug + "."))
    for entry in records:
        if not entry.is_dir() or entry.is_symlink():
            raise error("non-directory item run record")
        meta = entry / "meta.json"
        log = entry / "log"
        if meta.is_symlink() or not meta.is_file():
            raise error("missing or non-regular item run metadata")
        record = driver.common.parse_json(meta.read_text())
        if not isinstance(record, dict) or type(record.get("workFinished", False)) is not bool:
            raise error("invalid item run metadata")
        if record.get("id", driver.item) != driver.item:
            continue
        if record.get("workFinished"):
            return True
        if entry == driver.run_dir:
            continue
        # Logs from before workFinished recorded a successful implementer step in Work.
        if log.is_symlink() or not log.is_file():
            raise error("missing or non-regular item run log")
        phase = None
        for line in log.read_text().splitlines():
            event = line.partition(" ")[2]
            if event.startswith("phase "):
                phase = event.removeprefix("phase ")
            elif phase == "Work" and re.fullmatch(r"agent implementer end \d+s ok", event):
                return True
    return False


def has_marker(worktree, path, width):
    file = worktree / path
    try:
        mode = file.lstat().st_mode
        if stat.S_ISLNK(mode):
            return False
        if not stat.S_ISREG(mode):
            return True
        with file.open("rb") as stream:
            for line in stream:
                marker = MARKER.match(line.rstrip(b"\n"))
                if marker and len(marker["run"]) >= width:
                    return True
    except FileNotFoundError:
        return False  # Deletion can be the resolution.
    return False


def driver_task(driver, item, directory, number, path, detail, inputs, error):
    name = detail["driver"]
    kind = "malformed side" if detail["kind"] == "malformed" else (
        "conflict of entries" if name == "api-docs-merge" else "merge conflict")
    task = f"\n{name} refused {path} ({kind}). Write the whole merged document.\n"
    if name != "appends-merge" or detail["kind"] == "malformed":
        task += "The driver did not write conflict markers.\n"
    task += "\n".join(detail["messages"]) + "\n"
    result = driver.start_git(item.wt, "--literal-pathspecs", "ls-files", "--unmerged", "-z",
                             "--", path, binary=True, private=True)
    entries = [entry.partition(b"\t")[0].split() for entry in result.stdout.split(b"\0")[:-1]]
    for stage, side in enumerate(("base", "main (ours)", "replayed (theirs)"), 1):
        entry = next((entry for entry in entries if entry[2] == str(stage).encode()), None)
        if entry is None and stage != 1:
            raise error(f"missing {side} index stage for {path}")
        data = (driver.start_git(item.wt, "--literal-pathspecs", "cat-file", "blob", entry[1].decode(),
                                 binary=True, private=True).stdout if entry else b"")
        snapshot = directory / f"{number}-{stage}"
        snapshot.write_bytes(data)
        snapshot.chmod(0o400)
        inputs.append(str(snapshot))
        task += f"{side}: {snapshot}" + (" (no common ancestor)" if entry is None else "") + "\n"
    return task


def validate_documents(root, worktree, paths, error):
    problems = []
    for path, detail in paths.items():
        name = detail["driver"]
        target = worktree / path
        if not target.exists() and not target.is_symlink():
            problems.append(f"{path}: the merged document is missing.")
            continue
        try:
            checked = subprocess.run([root / "tools" / name, "--validate", target, path],
                                     capture_output=True, text=True, errors="backslashreplace", timeout=10)
        except (OSError, subprocess.TimeoutExpired) as failure:
            raise error(f"{name}: could not validate {path}: {failure}") from failure
        if checked.returncode == 2 and checked.stderr.strip():
            problems.append(checked.stderr.strip())
        elif checked.returncode != 0:
            raise error(f"{name}: validation failed for {path} (exit {checked.returncode}): "
                        + checked.stderr.strip())
    return problems


def resolve(driver, root, item, error, report):
    """Return restored golden areas, or None if no judged file was restored."""
    worktree = root / item.wt

    def git(*args, exits=(0,)):
        # Failures from this operation may quote private paths.
        return driver.start_git(item.wt, "--literal-pathspecs", *args, exits=exits, private=True).stdout

    def unmerged():
        return sorted(set(git("diff", "--no-renames", "--name-only", "-z", "--diff-filter=U").split("\0")[:-1]))

    def abort():
        if git("rev-parse", "-q", "--verify", "REBASE_HEAD", exits=(0, 1)):
            git("rebase", "--abort")

    def markers(paths):
        try:
            return any(has_marker(worktree, path, widths[path]) for path in paths)
        except OSError:
            raise error("could not inspect conflict markers in " + display(paths)) from None

    counted = None
    # A conflict that ended a landing's check has a count of its own (land-result.md).
    early = "early" in report
    beyond_records = False
    worked = None
    restored_areas = None
    available = ROLES if item.kind in ("area", "baseline") else ROLES[1:]
    try:
        while True:
            paths = unmerged()
            if not paths:
                raise error("the flow-owned rebase has no unmerged paths")
            head = git("rev-parse", "--verify", "REBASE_HEAD").strip()
            onto_path = git("rev-parse", "--path-format=absolute", "--git-path", "rebase-merge/onto").strip()
            with open(onto_path, encoding="ascii") as stream:
                onto = stream.read().strip()
            if not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", onto):
                raise error("invalid target commit for the flow-owned rebase")
            base = git("merge-base", head, onto).strip()
            trailers = git("show", "-s", "--format=%(trailers:key=Nashi-Role,valueonly,unfold)", head).split()
            if trailers and (len(trailers) != 1 or trailers[0] not in ROLES):
                raise error("invalid Nashi-Role trailer on the replayed commit")
            commit_role = trailers[0] if trailers else None
            if ("spec-author" in available and not commit_role and worked is None
                    and any(path.startswith("Sources/") for path in paths)):
                worked = completed_work(driver, root, error)

            groups = {role: [] for role in ROLES}
            mechanical = []
            for path in paths:
                if judged(path):
                    mechanical.append(path)
                elif reason := protected_reason(path, item.item):
                    item.stuck(f"cannot resolve {display([path])}: {reason}")
                else:
                    groups[owner(path, item.item, commit_role, worked, available)].append(path)
            if mechanical:
                entries = git("ls-tree", "-rz", "--full-tree", "--name-only", onto, "--", *mechanical)
                present = set(entries.split("\0")[:-1])
                keep = [path for path in mechanical if path in present]
                remove = [path for path in mechanical if path not in present]
                if keep:
                    git("restore", f"--source={onto}", "--staged", "--worktree", "--", *keep)
                if remove:
                    git("rm", "--force", "--", *remove)
                if restored_areas is None:
                    restored_areas = set()
                restored_areas.update(match[1] for path in mechanical if (match := GOLDEN_AREA.match(path)))

            resolved = [path for owned in groups.values() for path in owned]
            # One rebase counts once: with the record files alone, or else toward the four.
            beyond_records = beyond_records or not all(map(is_record, paths))
            if early:
                if resolved and not counted:
                    counted = "early"
                    item.count_early_conflict()
            elif counted != "other" and (resolved or counted):
                if beyond_records:
                    if counted == "record":
                        item.record_conflicts -= 1
                    counted = "other"
                    item.count_conflict()
                elif not counted:
                    counted = "record"
                    item.count_record_conflict()

            widths = {}
            if resolved:
                fields = git("check-attr", "-z", "conflict-marker-size", "--", *resolved).split("\0")[:-1]
                if len(fields) != 3 * len(resolved) or fields[::3] != resolved:
                    raise error("invalid Git conflict marker attributes")
                for path, value in zip(resolved, fields[2::3]):
                    size = int(value) if re.fullmatch(r"[0-9]{1,10}", value) else 0
                    widths[path] = size if 0 < size <= 2**31 - 1 else 7

            diagnostics = report.get("diagnostics", {})
            if not isinstance(diagnostics, dict) or any(
                    path not in paths or not isinstance(detail, dict)
                    or detail.get("driver") not in DRIVERS
                    or detail.get("kind") not in ("conflict", "malformed")
                    or not isinstance(detail.get("messages"), list) or not detail["messages"]
                    or any(not isinstance(message, str) or not message for message in detail["messages"])
                    for path, detail in diagnostics.items()):
                raise error("invalid merge driver diagnostics in the rebase report")

            index = git("ls-files", "--stage", "-z")
            for role, owned in groups.items():
                if not owned:
                    continue
                change = driver.start_git(item.wt, "--literal-pathspecs", "diff", "--no-ext-diff",
                                          "--no-textconv", "--no-renames", "--no-color",
                                          base, onto, "--", *owned, binary=True, private=True).stdout
                task = (f"Resolve this rebase stop for commit {head}. Your paths are {compact(owned)}. "
                        "Keep both sides' intent. Touch only these paths. Leave the resolutions unstaged. "
                        f"Run each Codex file command starting with `{shlex.join(['cd', '--', str(worktree)])} && ` "
                        f"and omit the workdir argument. Use absolute Codex patch paths under {worktree}/. ")
                rules = ("Use the edit tools or explicit paths with cp, rm, tee or file redirection "
                        "for edits. "
                        "To take a whole side, use git checkout or git restore with --ours or "
                        "--theirs and -- <paths>. "
                        "Run no git rebase command yourself. Answer with a summary and an empty unmet if "
                        "resolved, or explain in unmet why you cannot resolve the paths.\n\n")
                driver_paths = {path: diagnostics[path] for path in owned if path in diagnostics}
                # A probe author's diff can contain holdout names. Keep the
                # temporary inputs inside the protected tree in that case.
                parent = driver.run_dir
                if role == "probe-author":
                    parent = worktree / "conformance/holdout"
                    if parent.resolve() != parent:
                        raise error("invalid directory for protected rebase inputs")
                    parent.mkdir(parents=True, exist_ok=True)
                with tempfile.TemporaryDirectory(prefix="rebase-sides-", dir=parent) as directory:
                    snapshot = Path(directory) / "main.diff"
                    snapshot.write_bytes(change)
                    snapshot.chmod(0o400)
                    inputs = [str(snapshot)]
                    task += rebase_read_help(owned, str(snapshot), codex_worktree=worktree) + rules
                    task += f"Changes on the main side for your paths: read {snapshot}\n"
                    for number, (path, detail) in enumerate(driver_paths.items()):
                        task += driver_task(driver, item, Path(directory), number, path, detail, inputs, error)

                    def validate(answer):
                        if reason := work_error(answer):
                            return reason
                        if answer.get("unmet") and driver.names_holdout(item.wt, answer["unmet"]):
                            author = "probe author" if role == "probe-author" else "worker"
                            return HoldoutAnswer(f"{role} could not resolve {display(owned)}\n"
                                                 f"the {author}'s explanation named a private probe")

                    retry = ""
                    for _ in range(2):
                        answer = driver.agent(f"nashi-{role}", task + retry + f"\nITEM: {item.item}",
                                              item.phase, f"rebase: {role}", driver.common.WORK,
                                              validate=validate, owned=owned, rebase_inputs=inputs)
                        if git("ls-files", "--stage", "-z") != index:
                            item.stuck(f"{role} changed the index while resolving {display(owned)}")
                        if unmet := answer.get("unmet"):
                            item.stuck(f"{role} could not resolve {display(owned)}\n{unmet}")
                        problems = validate_documents(root, worktree, driver_paths, error)
                        if markers(owned):
                            problems.append("Conflict markers remain. Remove them while resolving your paths.")
                        if not problems:
                            break
                        retry = "\n" + "\n".join(problems)
                    else:
                        if not driver_paths:
                            item.stuck(f"{role} left conflict markers twice in {display(owned)}")
                        item.stuck(f"{role} left an invalid resolution twice in {display(owned)}{retry}")

            if markers(resolved):
                item.stuck("conflict markers remain in " + display(resolved))
            if resolved:
                git("add", "--", *resolved)
            if remaining := unmerged():
                item.stuck("unmerged paths remain in " + display(remaining))
            if outside := git("ls-files", "--modified", "--others", "--exclude-standard", "-z"):
                item.stuck("unexpected unstaged changes during the flow-owned rebase: "
                           + display(outside.split("\0")[:-1]))
            ran = item.run(".", f"harness/preland-lints --continue-rebase {item.item}", True)
            result = parsed(ran)
            if not result or ran.get("output") != ran.get("json"):
                item.stuck("the shared rebase continuation gave no valid report")
            status, code = result.get("status"), ran["exit"]
            if status == "clean" and code == 0:
                return restored_areas
            if status == "error" and code == 2 and isinstance(result.get("reason"), str):
                item.landing_error("harness/preland-lints --continue-rebase", result)
            if (status != "conflict" or code != 1 or result.get("pending") is not True
                    or result.get("item") != item.item):
                item.stuck("invalid report from the shared rebase continuation")
            report = result
    except BaseException:
        abort()
        raise
