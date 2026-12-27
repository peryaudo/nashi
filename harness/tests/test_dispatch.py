#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the loop without a model, run by `make check`: harness/run-flow, harness/agent-run,
.claude/hooks/codex.py and tools/dispatch.

A scratch repository gets the real tools/dispatch, tools/next-work, harness/run-flow, harness/item,
harness/land, harness/commit-main and harness/flows, a Makefile whose build and check succeed, and
stand-ins for what needs a model or the machine: harness/agent-run (answers by role from
scenario.json, the implementer committing a file in the item worktree), harness/push-main,
tools/load and tools/nightly. An item then really runs from the backlog line to the commit on main.
"""
import ctypes
import fcntl
import hashlib
import importlib.util
import io
import json
import os
import re
import runpy
import shutil
import shlex
import signal
import subprocess
import sys
import tempfile
import time
import tomllib
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from contextlib import contextmanager, redirect_stdout
from importlib.machinery import SourceFileLoader
from pathlib import Path
from threading import Event
from unittest.mock import Mock, call, patch

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from flow_common import digest
from hang_limit import HANG_LIMIT
import held_at_sign

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
COPIED = ["harness/landing_rows.py", "harness/origin_worktrees.py", "harness/replay_cases.py", "harness/case_said.py", "harness/run_reaper.py", "harness/long_run_worker.py", "tools/dispatch", "harness/dispatch_watch.py", "harness/dispatch_journal.py", "harness/dispatch-alarm-phrases.txt", "tools/next-work", "tools/check", "harness/run-flow", "harness/flow_common.py",
          "harness/checkout_env.py", "harness/early_check.py", "harness/check_events.py", "harness/preland_tests.py",
          "harness/target_modules.py", "harness/optional_libraries.py",
          "harness/check_worker.py", "harness/phase_resume.py",
          "harness/item", "harness/land", "harness/land_trial.py", "harness/commit-main", "harness/commit-goldens",
          "harness/check-signature", "harness/check_details.py", "harness/landing_clashes.py", "harness/landing_line.py", "harness/landing_group.py", "harness/adr-purpose",
          "harness/flaky_tests.py", "harness/flaky_observations.py", "harness/flaky", "harness/build_kind.py", "harness/work_differences.py", "harness/listed_check.py",
          "tools/comparator/judge.py", "tools/comparator/compare.py", "tools/comparator/probe-repairs.py",
          "harness/failure-origin", "harness/built_main.py", "harness/holdout-names-check", "harness/holdout_names.py", "harness/findings-holdout", "harness/long_run_client.py",
          "harness/private_text.py", "harness/preland-lints", "harness/record_files.py", "harness/rebase_owners.py", "harness/rebase_forms.py", "harness/role_read_forms.py", "harness/flows/area.py", "harness/flows/fix.py", "harness/flows/nightly.py", "harness/work_build.py", "harness/work_cpu.py", ".claude/hooks/pretool.py", ".claude/hooks/codex.py",
          "harness/root_index.py"]
LINTS = ("tools/lint-integrity", "tools/license-check", "tools/thirdparty-similarity")
NAME_LINT = "harness/holdout-names-check"
REPAIR_LINT = "tools/claudemd-check"
TRACE_LINTS = (REPAIR_LINT, "tools/readme-check", *LINTS)
ITEM = "Foundation/Demo"
# The path of a file in the holdout that does not exist, put together here so that this file names none.
HELD = "/".join(["conformance", "holdout", "Demo", "Zed", "zz_none.swift"])
LINE = "- [ ] fix %s -- make the demo true" % ITEM

AGENT_RUN = r'''#!/usr/bin/env python3
import hashlib, json, os, re, shlex, subprocess, sys
from pathlib import Path
if sys.argv[1:] == ["--preflight"]:
    sys.exit(0)
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
role, task = sys.argv[1], sys.stdin.read()
with open(os.path.join(root, "scenario.json")) as f:
    how = json.load(f).get(role, {})
phase = None
if role != "planner":
    with open(os.path.join(os.environ["NASHI_RUN_DIR"], "log")) as log:
        for line in log:
            event = line.rstrip().partition(" ")[2]
            if event.startswith("phase "):
                phase = event.removeprefix("phase ")
with open(os.path.join(root, ".git", "agent-calls.jsonl"), "a+") as f:
    f.seek(0)
    turn = sum(json.loads(line)["role"] == role for line in f)
    session_path = None
    mode = "fresh"
    handoff = None
    delta = task
    if "--task-pair" in sys.argv:
        session_path = os.path.join(os.environ["NASHI_RUN_DIR"], sys.argv[sys.argv.index("--session-file") + 1])
        delta, handoff = json.loads(task)
        task = delta
        lost = turn < len(how.get("turns", [])) and how["turns"][turn].get("loseSession")
        if os.path.exists(session_path) and not lost:
            mode = "continued"
        else:
            task = handoff
    f.write(json.dumps({"role": role, "phase": phase, "task": task, "argv": sys.argv[1:], "nashi_item": os.environ.get("NASHI_ITEM"), "mode": mode, "handoff": handoff, "delta": delta}) + "\n")
if turn < len(how.get("turns", [])):
    how = how["turns"][turn]
if "oversized" in how:
    print(f"agent-run: {role} item {os.environ['NASHI_ITEM']} task length {how['oversized']} bytes exceeds limit 65536 bytes", file=sys.stderr)
    sys.exit(os.EX_DATAERR)
if how.get("fail"):
    if "stdout" in how:
        sys.stdout.write(how["stdout"])
    if "stderr" in how:
        sys.stderr.write(how["stderr"])
    sys.stderr.write("stand-in: %s fails\n" % role)
    sys.exit(how["fail"])
item = (re.findall(r"^ITEM: (\S+)$", task, re.M) or [os.environ.get("NASHI_ITEM", "")])[-1]
wt = os.path.join(root, ".worktrees", item.replace("/", "_"))
def emit(answer):
    if session_path is not None:
        if mode == "fresh":
            with open(session_path, "w") as f:
                f.write(f"{role}-{turn}\n")
        answer = dict(answer=answer, session_mode=mode)
    print(json.dumps(answer))

if refusal := how.get("hookRefusal"):
    hook = os.path.join(root, ".claude/hooks/codex.py")
    env = dict(os.environ, NASHI_ROLE=role, NASHI_AGENT_SESSION="1")
    assert env["NASHI_WORK_STEP_ID"]
    if refusal == "earlier":
        env["NASHI_WORK_STEP_ID"] = "earlier-work-step"
    event = dict(cwd=wt, session_id="worker-session", tool_name="Bash",
                 tool_input={"command": f"cd -- {wt} && git diff"})
    form = dict(event, tool_input={"command": "git status"})
    for sent, said in {"form": [(form, "omit the workdir")], "form after another": [
            (event, "explicit pathspecs"), (form, "omit the workdir")]}.get(refusal, [(event, "explicit pathspecs")]):
        result = subprocess.run([sys.executable, hook], input=json.dumps(sent), capture_output=True, text=True,
                                env=env, timeout=HANG_LIMIT)
        assert result.returncode == 2 and said in result.stderr, result

def commit_main(how):
    """Another item lands while this session runs."""
    edits = how.get("mainEdits", [how["mainEdit"]] if "mainEdit" in how else [])
    if edits:
        for path, contents in edits:
            target = os.path.join(root, path)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(target, "w") as f:
                f.write(contents)
        paths = [path for path, _ in edits]
        subprocess.run(["git", "-C", root, "add", "--", *paths], check=True)
        subprocess.run(["git", "-C", root, "commit", "-qm", "concurrent edit", "--", *paths], check=True)

if raw := os.environ.get("NASHI_REBASE_PATHS"):
    paths = json.loads(raw)
    inputs = json.loads(os.environ["NASHI_REBASE_INPUTS"])
    assert os.path.basename(inputs[0]) == "main.diff", inputs
    assert inputs[0] in handoff, handoff
    if task.startswith("Resolve this rebase stop") or mode == "fresh":
        assert inputs[0] in task, task
    else:
        assert task.startswith("The answer named a holdout probe. Say the same by area only."), task
    with open(inputs[0]) as stream:
        main_diff = stream.read()
    if expected := how.get("mainDiff"):
        assert expected in main_diff, main_diff
        assert len(task.encode("utf-8")) < 65536, len(task)
        assert expected not in task, len(task)
    stopped = subprocess.check_output(["git", "-C", wt, "rev-parse", "REBASE_HEAD"], text=True).strip()
    unmerged = subprocess.check_output(["git", "-C", wt, "diff", "--name-only", "--diff-filter=U"],
                                       text=True).splitlines()
    assert set(paths).issubset(unmerged)
    with open(os.path.join(root, ".git", "owner-calls.jsonl"), "a") as log:
        print(json.dumps(dict(role=role, paths=paths, stopped=stopped, phase=phase,
                               session=mode)), file=log)
    if how.get("tryLock"):
        import fcntl
        with open(os.path.join(root, ".git/nashi-main.lock"), "a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    if other := how.get("rejectWrite"):
        hook = os.path.join(root, ".claude/hooks/pretool.py")
        for tool, tool_input in [("Edit", {"file_path": other}),
                                ("Bash", {"command": "echo wrong > " + shlex.quote(other)}),
                                ("Bash", {"command": "git restore --ours -- " + shlex.quote(other)})]:
            event = dict(cwd=wt, agent_type="nashi-" + role, tool_name=tool, tool_input=tool_input)
            result = subprocess.run([sys.executable, hook], input=json.dumps(event), capture_output=True, text=True)
            assert result.returncode == 2 and "paths assigned to this role" in result.stderr, result
    if "sides" in how or "diffSize" in how or "diffSHA256" in how:
        assert len(inputs) == (4 if "sides" in how else 1), inputs
        assert inputs[0] in task, task
        assert os.stat(inputs[0]).st_mode & 0o777 == 0o400, inputs[0]
        assert main_diff.startswith("diff --git "), main_diff
        if "diffSize" in how:
            assert len(main_diff) >= how["diffSize"], len(main_diff)
            assert len(task) < how["diffSize"], len(task)
        if "diffSHA256" in how:
            with open(inputs[0], "rb") as stream:
                assert hashlib.sha256(stream.read()).hexdigest() == how["diffSHA256"]
        for source, expected in zip(inputs[1:], how.get("sides", [])):
            assert source in task, task
            with open(source) as stream:
                assert stream.read() == expected, source
    if how.get("resolve") in ("rebase", "owned") or os.path.exists(os.path.join(root, ".git/owner-default")):
        for name in paths:
            with open(os.path.join(wt, name), "w") as stream:
                stream.write(how.get("resolution", f"both sides resolved {turn}\n"
                                     if os.path.exists(os.path.join(root, ".git/owner-default")) else
                                     "both sides resolved\n"))
    emit({"summary": "owner answer", "unmet": how.get("unmet", "")})
    sys.exit(0)
if role == "implementer" and not how.get("noWrite"):
    path = os.path.join(wt, how.get("write", "Sources/demo.txt"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if how.get("resolve") == "rebase":
        stopped = subprocess.run(["git", "-C", wt, "rebase", "main"], capture_output=True, text=True)
        if stopped.returncode != 1:
            raise RuntimeError(f"fixture expected a rebase conflict: {stopped}")
        paths = subprocess.check_output(["git", "-C", wt, "diff", "--name-only", "--diff-filter=U"], text=True)
        if paths.splitlines() != [os.path.relpath(path, wt)]:
            raise RuntimeError(f"fixture expected a conflict in {path}: {paths}")
        with open(path, "w") as f:
            f.write("both sides resolved\n")
        subprocess.run(["git", "-C", wt, "add", "--", path], check=True)
        subprocess.run(["git", "-C", wt, "-c", "core.editor=true", "rebase", "--continue"],
                       stdout=sys.stderr, check=True)
    elif how.get("resolve") == "drop":
        os.unlink(path)
    elif "move" in how:
        subprocess.run(["git", "-C", wt, "mv", "--", how["move"], path], check=True)
    elif "contents" in how:
        with open(path, "w") as f:
            f.write(how["contents"])
    elif how.get("resolve") != "commit":
        with open(path, "a") as f:
            f.write("x\n")
    if not how.get("uncommitted") and how.get("resolve") not in ("drop", "rebase"):
        subprocess.run(["git", "-C", wt, "add", "--", path], check=True)
        options = ["--allow-empty"] if how.get("allowEmpty") else []
        subprocess.run(["git", "-C", wt, "commit", "-q", *options, "-m", "[M4][Demo] Implement fixture",
                        "-m", "Write the fixture change for the flow test."], check=True)
    if how.get("failAfterWrite"):
        sys.exit(how["failAfterWrite"])
if role == "implementer":
    commit_main(how)
if role == "spec-author" and (path := how.get("align")):
    contents = subprocess.check_output(["git", "-C", wt, "show", f"main:{path}"])
    with open(os.path.join(wt, path), "wb") as f:
        f.write(contents)
    subprocess.run(["git", "-C", wt, "commit", "-qm", "align with main", "--", path], check=True)
def write_review(findings):
    with open(os.path.join(wt, "conformance/holdout/.review-findings.json"), "w") as f:
        json.dump(findings, f)

if "output" in how:
    raw = how["output"]
    if role == "reviewer":
        try:
            review = json.loads(raw)
        except ValueError:
            pass
        else:
            if isinstance(review, dict) and isinstance(review.get("findings"), list):
                write_review(review["findings"])
    if session_path is not None and raw.strip() and "\n" not in raw.removesuffix("\n"):
        print('{"answer":' + raw.rstrip("\n") + ',"session_mode":' + json.dumps(mode) + '}')
    else:
        sys.stdout.write(raw)
elif role == "implementer":
    emit({"summary": how.get("summary", "s"), "probeFindings": how.get("probeFindings", []),
          "open": how.get("open", []), "unmet": how.get("unmet", "")})
elif role == "reviewer":
    commit_main(how)
    if how.get("recordHead"):
        with open(os.path.join(root, ".git", "reviewed"), "a") as f:
            subprocess.run(["git", "-C", wt, "rev-parse", "HEAD"], stdout=f, check=True)
    findings = how.get("findings", [])
    if session_path is not None:
        write_review(how.get("writtenFindings", findings))
    emit({"findings": findings})
elif role == "spec-author" and "--schema" in sys.argv:
    emit({"summary": how.get("summary", "s")})
elif role == "probe-author" and "--schema" in sys.argv:
    if promotion := how.get("promote"):
        private = Path(promotion)
        public = Path("conformance/probes", *private.parts[2:])
        replacement = private.with_name("replacement_fixture.swift")
        (Path(wt) / public.parent).mkdir(parents=True, exist_ok=True)
        subprocess.run(["git", "-C", wt, "mv", "--", str(private), str(public)], check=True)
        (Path(wt) / replacement).write_text((Path(wt) / public).read_text())
        subprocess.run(["git", "-C", wt, "add", "--", str(replacement)], check=True)
        subprocess.run(["git", "-C", wt, "commit", "-qm", "promote observation", "--",
                        str(private), str(public), str(replacement)], check=True)
    if path := how.get("addPublic"):
        path = os.path.join("conformance/probes", item, path + ".swift")
        with open(os.path.join(wt, path), "w") as stream:
            stream.write("// new public observation\n")
        subprocess.run(["git", "-C", wt, "add", "--", path], check=True)
        subprocess.run(["git", "-C", wt, "commit", "-qm", "add public observation", "--", path], check=True)
    answer = {"summary": how.get("summary", "s"), "areas": how.get("areas", [])}
    if "alreadyAnswered" in how:
        answer["alreadyAnswered"] = how["alreadyAnswered"]
    if "coveringProbes" in how:
        answer["coveringProbes"] = how["coveringProbes"]
    emit(answer)
elif role == "planner":
    addition = how.get("addForRequest") if "The human asks:" in task.splitlines() else None
    if addition:
        with open(os.path.join(root, "BACKLOG.md"), "a") as f:
            f.write(addition + "\n")
        subprocess.run([os.path.join(root, "harness", "commit-main"), "BACKLOG.md", "-m", "plan"], check=True)
    print(json.dumps("added: " + (addition or "nothing")))
else:
    print(json.dumps("done"))
'''.replace("HANG_LIMIT", str(HANG_LIMIT))


def current_repair(task):
    return task.partition("\n\nLast judge output:\n")[0]


def git(where, *argv):
    return subprocess.run(["git", "-C", where, *argv], check=True, capture_output=True, text=True).stdout


def real_defect(*numbers):
    """The reviewer's classification of returned findings as violations."""
    return {"output": json.dumps({"disputes": [{"number": n, "class": "violation"} for n in numbers]})}


def write(path, text, mode=None):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)
    if mode:
        os.chmod(path, mode)


def scratch_env():
    """Keep the enclosing flow's output and executable overrides out of the scratch repository."""
    from checkout_env import without_landing

    env = without_landing(os.environ)
    for key in ("NASHI_RUN_DIR", "NASHI_STATE_DIR", "NASHI_FLOWS_DIR", "NASHI_AGENT_RUN", "NASHI_ITEM",
                "NASHI_ROLE", "NASHI_AGENT_SESSION", "NASHI_DISPATCH_RUN_ID", "NASHI_WORK_STEP_ID",
                "NASHI_FLOW_REVIEW_LIMIT", "NASHI_FLOW_SPEC_AND_PROBES_LIMIT", "NASHI_FLOW_AGENT_LIMIT",
                "CLAUDE_PROJECT_DIR"):
        env.pop(key, None)
    return env


@contextmanager
def inherited_run(test):
    """The enclosing land step has its own run, outside the scratch repository."""
    with tempfile.TemporaryDirectory() as parent:
        run = Path(parent)
        files = {"result.json": b'{"item":"harness/parent","status":"landed"}\n',
                 "pid": b"12345", "log": b"parent log\n"}
        for name, data in files.items():
            (run / name).write_bytes(data)
        with patch.dict(os.environ, NASHI_RUN_DIR=parent, NASHI_ITEM="harness/parent"):
            yield
        test.assertEqual({p.name: p.read_bytes() for p in run.iterdir()}, files)


PR_SET_CHILD_SUBREAPER = 36
PR_GET_CHILD_SUBREAPER = 37


def prctl(option, arg):
    if ctypes.CDLL(None, use_errno=True).prctl(option, arg, 0, 0, 0) == -1:
        error = ctypes.get_errno()
        raise OSError(error, "prctl(%d): %s" % (option, os.strerror(error)))


def child_pids():
    return set(map(int, Path("/proc/thread-self/children").read_text().split()))


class ScratchDirectory(unittest.TestCase):
    def setUp(self):
        # The tests run serially. Adopt orphans even across the new sessions started
        # by dispatch, run-flow and git, without touching children from before the test.
        self.previous_children = child_pids()
        previous = ctypes.c_int()
        prctl(PR_GET_CHILD_SUBREAPER, ctypes.byref(previous))
        prctl(PR_SET_CHILD_SUBREAPER, 1)
        self.addCleanup(prctl, PR_SET_CHILD_SUBREAPER, previous.value)
        self.root = os.path.realpath(tempfile.mkdtemp())
        self.addCleanup(self.cleanup_scratch)

    def cleanup_scratch(self):
        # After stop(), each exit can hand us another generation of children.
        deadline = time.monotonic() + HANG_LIMIT
        signalled = set()
        while children := child_pids() - self.previous_children:
            if time.monotonic() >= deadline:
                self.fail("scratch processes still present in %s: %s" % (self.root, sorted(children)))
            for pid in children:
                if os.waitpid(pid, os.WNOHANG)[0]:
                    signalled.discard(pid)
                elif pid not in signalled:
                    os.kill(pid, signal.SIGKILL)
                    signalled.add(pid)
            if signalled:
                time.sleep(0.01)
        try:
            shutil.rmtree(self.root)
        except OSError as error:
            self.fail("could not remove %s: %s" % (self.root, error))


class ScratchCleanupTest(unittest.TestCase):
    def setUp(self):
        self.scratch = ScratchDirectory()
        self.scratch.root = "/scratch"
        self.scratch.previous_children = {101}

    def test_timeout_names_the_survivor_and_prevents_removal(self):
        with patch(__name__ + ".child_pids", return_value={101, 102}), \
                patch.object(os, "waitpid", return_value=(0, 0)), patch.object(os, "kill") as kill, \
                patch.object(time, "monotonic", side_effect=[0, 0, HANG_LIMIT]), patch.object(shutil, "rmtree") as remove:
            with self.assertRaises(AssertionError) as failure:
                self.scratch.cleanup_scratch()
        self.assertEqual(str(failure.exception), "scratch processes still present in /scratch: [102]")
        kill.assert_called_once_with(102, signal.SIGKILL)
        remove.assert_not_called()

    def test_removal_error_names_the_path_and_is_not_retried(self):
        with patch(__name__ + ".child_pids", return_value=set()), \
                patch.object(shutil, "rmtree", side_effect=OSError("directory not empty")) as remove:
            with self.assertRaises(AssertionError) as failure:
                self.scratch.cleanup_scratch()
        self.assertEqual(str(failure.exception), "could not remove /scratch: directory not empty")
        remove.assert_called_once_with("/scratch")


def test_file(command):
    """The file a self-test command runs."""
    path, = (word for word in command.split() if word.endswith(".py"))
    return path


class Scratch(ScratchDirectory):
    def setUp(self):
        super().setUp()
        git(self.root, "init", "-q", "-b", "main")
        git(self.root, "config", "user.email", "t@example.invalid")
        git(self.root, "config", "user.name", "t")
        for name in COPIED:
            os.makedirs(os.path.dirname(os.path.join(self.root, name)), exist_ok=True)
            shutil.copy2(os.path.join(ROOT, name), os.path.join(self.root, name))
        write(Path(self.root, "harness/flaky-tests.txt"), "")
        write(Path(self.root, "conformance/quarantine.txt"), "")
        # Stand-ins for the self-tests that harness/preland-lints runs beside the lints.
        for command in load_check().PRELAND_TESTS:
            write(Path(self.root, test_file(command)), "")
        write(os.path.join(self.root, "harness/agent-run"), AGENT_RUN, 0o755)
        write(os.path.join(self.root, "harness/push-main"), "#!/bin/sh\nexit 0\n", 0o755)
        write(Path(self.root, "harness/env.sh"), 'PATH="$PWD/test-bin:$PATH"\n')
        write(Path(self.root, "harness/limited"), '#!/bin/sh\nif [ "$*" != "bash -c harness/holdout-names-check" ]; then echo "limited $*"; fi\nexec "$@"\n', 0o755)
        for name in ("tools/gen-registry", "tools/api-docs-check", "tools/clone-apps"):
            write(Path(self.root, name), "#!/bin/sh\nexit 0\n", 0o755)
        write(Path(self.root, "DECISIONS.md"), "## ADR-0001 Fixture\n- Purpose: Exercise the ADR lint.\n")
        for name in dict.fromkeys((*LINTS, *TRACE_LINTS)):
            write(Path(self.root, name), '#!/bin/sh\ngit rev-parse HEAD\n', 0o755)
        write(os.path.join(self.root, "tools/load"), "#!/bin/sh\necho '{\"room\": true}'\n", 0o755)
        write(os.path.join(self.root, "tools/nightly"), "#!/bin/sh\necho 'not due'\n", 0o755)
        write(os.path.join(self.root, "tools/conform"), '#!/bin/sh\n[ "$*" = "--goldens" ] || [ "$*" = "--target-areas" ] || [ "$*" = "--optional-libraries" ]\n', 0o755)
        write(os.path.join(self.root, "Makefile"), "build:\n\ttrue\ncheck:\n\ttrue\ncheck-records:\n\ttrue\n")
        write(os.path.join(self.root, "conformance/probes/Foundation/Demo/p.swift"), "// probe\n")
        write(Path(self.root, "conformance/holdout/.keep"), "")
        write(os.path.join(self.root, "BACKLOG.md"), "# Backlog\n\n%s\n" % LINE)
        write(os.path.join(self.root, ".gitignore"), ".build/\n__pycache__/\nharness/state/\n.worktrees/\nscenario.json\n/conformance/holdout/.holdout-names-*.txt\n")
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "first")
        self.scenario({})
        self.daemon = None
        self.addCleanup(self.stop)

    def mark_replay_process(self):
        origin = Path(self.root, "harness/failure-origin")
        origin.write_text(origin.read_text().replace("import os\n", 'import os\nos.environ["FIXTURE_REPLAY"] = "1"\n', 1))

    def scenario(self, how):
        write(os.path.join(self.root, "scenario.json"), json.dumps(how))

    def calls(self):
        try:
            with open(os.path.join(self.root, ".git", "agent-calls.jsonl")) as f:
                return [json.loads(line) for line in f]
        except OSError:
            return []

    def assert_retry(self, first, retry, cause):
        suffix = "\nITEM: " + ITEM
        notice = f"\nThe previous session gave no valid answer ({cause})."
        def updated(prompt):
            if prompt is None:
                return None
            if prompt.endswith(suffix):
                return prompt.removesuffix(suffix) + notice + suffix
            return prompt + notice
        handoff = updated(first["handoff"])
        delta = updated(first["delta"])
        self.assertEqual(retry, dict(first, mode=retry["mode"], delta=delta, handoff=handoff,
                                     task=handoff if handoff and retry["mode"] == "fresh" else delta))

    def assert_owners(self, calls=None):
        owners = {"spec-author": "Spec and probes", "probe-author": "Spec and probes",
                  "implementer": "Work", "reviewer": "Review"}
        calls = self.calls() if calls is None else calls
        self.assertTrue(calls)
        self.assertEqual([(c["role"], c["phase"]) for c in calls],
                         [(c["role"], owners[c["role"]]) for c in calls])

    def backlog(self):
        with open(os.path.join(self.root, "BACKLOG.md")) as f:
            return f.read()

    def commit_backlog(self):
        return subprocess.run(["harness/commit-main", "BACKLOG.md", "-m", "plan"], cwd=self.root, env=scratch_env(),
                              check=True, capture_output=True, text=True, timeout=HANG_LIMIT).stdout.strip()

    def load_script(self, script):
        loader = SourceFileLoader("scratch", os.path.join(self.root, script))
        module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        with patch.object(sys, "dont_write_bytecode", True), patch.dict(os.environ, scratch_env(), clear=True), \
                patch.object(sys, "path", [str(Path(self.root, "harness")), *sys.path]):
            loader.exec_module(module)
        return module

    def flow(self, name, args, *, timeout=HANG_LIMIT, settings=None):
        ran = subprocess.run([os.path.join(self.root, "harness/run-flow"), name, json.dumps(args)], cwd=self.root,
                             env=dict(scratch_env(), **(settings or {})), capture_output=True, text=True, timeout=timeout)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        return json.loads(ran.stdout.strip().splitlines()[-1])

    def add_item_worktree(self):
        git(self.root, "worktree", "add", "-qb", "item/Foundation_Demo", ".worktrees/Foundation_Demo")

    def open_work_flow(self):
        self.add_item_worktree()
        return self.flow("fix", OPEN_WORK_ARGS)

    # -- the dispatcher, as a process
    def dispatch(self, *argv):
        return subprocess.run([os.path.join(self.root, "tools/dispatch"), *argv], cwd=self.root, env=scratch_env(),
                              capture_output=True, text=True, timeout=HANG_LIMIT)

    def start(self):
        env = dict(scratch_env(), NASHI_DISPATCH_TICK_S="0.2", NASHI_DISPATCH_RETRY_HOLD_S="0.5")
        self.daemon = subprocess.Popen([os.path.join(self.root, "tools/dispatch"), "run"], cwd=self.root, env=env,
                                       stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)

    def stop(self):
        if self.daemon and self.daemon.poll() is None:
            self.daemon.terminate()
            self.daemon.wait(timeout=HANG_LIMIT)
            # Stopping the loop leaves its planner running. Let it finish writing before cleanup.
            planner = Path(self.root, "harness/state/runs/_planner")
            if planner.exists():
                deadline = time.monotonic() + HANG_LIMIT
                while not (planner / "exit").exists():
                    if time.monotonic() >= deadline:
                        self.fail("scratch planner did not finish after dispatcher stopped")
                    time.sleep(0.01)

    def events(self):
        try:
            with open(os.path.join(self.root, "harness/state/dispatch/events.jsonl")) as f:
                return [json.loads(line) for line in f]
        except OSError:
            return []

    def wait_for(self, what, seconds=HANG_LIMIT):
        """The first event what() accepts; fails when none comes in time."""
        end = time.time() + seconds
        while time.time() < end:
            for line in self.events():
                if what(line):
                    return line
            time.sleep(0.1)
        self.fail("no such event within %d s; events: %s" % (seconds, self.events()))


class ScratchStateIsolationTest(ScratchDirectory):
    def test_both_suites_ignore_the_checkout_lists_and_ledger(self):
        checkout = Path(self.root)
        files = [*COPIED, "harness/hang_limit.py", "harness/tests/held_at_sign.py",
                 "harness/tests/test_dispatch.py", "harness/tests/test_flaky_loop.py"]
        for name in files:
            (checkout / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(Path(ROOT, name), checkout / name)
        git(checkout, "init", "-q", "-b", "main")
        git(checkout, "config", "user.email", "t@example.invalid")
        git(checkout, "config", "user.name", "t")

        def sample():
            result = subprocess.run([
                sys.executable, "-B", "-m", "unittest", "-v",
                "test_dispatch.FailureOriginTest.test_three_runs_blocked_by_main_park_and_report_without_counting_or_repair",
                "test_flaky_loop.FlakySyncTest.test_single_observation_does_not_list",
                "test_flaky_loop.ProbeLoopTest.test_untracked_hidden_fifo_is_outside_the_committed_record",
            ], cwd=checkout / "harness/tests", env=scratch_env(), capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            outcomes = [line for line in result.stderr.splitlines() if line.endswith(" ... ok")]
            self.assertEqual(len(outcomes), 3, result.stderr)
            return outcomes

        paths = ("harness/flaky-tests.txt", "conformance/quarantine.txt")
        for name in paths:
            write(checkout / name, "")
        git(checkout, "add", "--", *paths)
        git(checkout, "commit", "-qm", "empty checkout lists")
        empty = sample()
        write(checkout / paths[0], "python3 harness/tests/test_long_run.py\ttest_wait (__main__.Runner)\t"
              "harness/flaky-test_long_run\n")
        write(checkout / paths[1], "Foundation/Other/p oracle: 3 runs did not agree\n")
        git(checkout, "commit", "-qm", "nonempty checkout lists", "--", *paths)
        write(checkout / "harness/state/flaky/observations.jsonl", "invalid fixture ledger\n")
        self.assertEqual(sample(), empty)


ARGS = {"id": ITEM, "kind": "fix", "goal": "make the demo true", "milestone": 4}
# An item at Work whose probe set is still open (PROMPT.md §7.6).
OPEN_WORK_ARGS = dict(ARGS, kind="area", started=True, resume="Work")


class ConsoleNameTests(unittest.TestCase):
    def test_retired_name_appears_only_in_adr_0236(self):
        # Keep the historical name out of the test's own tracked text.
        retired = "super" + "visor"
        result = subprocess.run(
            ["git", "-c", "grep.threads=1", "grep", "-F", "-i", "-l", "-e", retired, "--",
             ":(exclude,top,literal)BACKLOG.md", ":(exclude,top,literal)NOTES_FOR_HUMAN.md"],
            cwd=ROOT, capture_output=True, text=True,
        )
        self.assertFalse(result.stderr, "git grep reported a diagnostic")
        self.assertEqual(result.returncode, 0)
        self.assertTrue(result.stdout.splitlines() == ["DECISIONS.md"],
                        "the retired name occurs outside DECISIONS.md or its history is missing")

        adr = None
        matches = []
        for line in Path(ROOT, "DECISIONS.md").read_text(encoding="utf-8").splitlines():
            if line.startswith("## "):
                adr = re.match(r"## ADR-(\d+)\b", line)
            if retired in line.casefold():
                matches.append(adr[1] if adr else None)
        self.assertTrue(matches)
        self.assertEqual(set(matches), {"0236"})


class CommitFormTest(unittest.TestCase):
    def test_worker_definitions_state_the_accepted_commit_form(self):
        guidance = ("Use `git commit -m <message> -- <each file written out>` for every commit. "
                    "The refusal says “workers commit only literal files by explicit path after `--`.” "
                    "Wildcards and directory paths are refused, as is committing staged changes "
                    "without paths after `git add`.")
        for role in ("probe-author", "implementer", "spec-author"):
            with self.subTest(role=role):
                definition = Path(ROOT, ".claude", "agents", f"nashi-{role}.md")
                self.assertEqual(definition.read_text(encoding="utf-8").splitlines().count(guidance), 1)


class ClaudemdCheckTest(ScratchDirectory):
    def setUp(self):
        super().setUp()
        root = Path(self.root)
        for path in ("tools/claudemd-check", "PROMPT.md", "CLAUDE.md",
                     ".claude/agents/nashi-implementer.md", ".claude/agents/nashi-probe-author.md",
                     ".claude/agents/nashi-reviewer.md"):
            (root / path).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(Path(ROOT, path), root / path)

    def check(self):
        root = Path(self.root)
        return subprocess.run([sys.executable, root / "tools/claudemd-check"], cwd=root,
                              capture_output=True, text=True, timeout=HANG_LIMIT)

    def test_implementer_definition_requires_public_probe_goal_instructions(self):
        root = Path(self.root)
        definition = root / ".claude/agents/nashi-implementer.md"
        original = definition.read_text()

        result = self.check()
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""))
        original_line, = (line for line in original.splitlines()
                          if line.startswith("Make every public probe of the area pass"))
        for replacement in (
            "Make every public probe of the area pass.",
            original_line.replace("`docs/known-gaps/<Module>/<Area>.md` for the area", "the memo"),
            original_line.replace("only for work the goal requires", "for any public probe failure"),
            original_line + "\n" + original_line,
        ):
            with self.subTest(replacement=replacement):
                definition.write_text(original.replace(original_line, replacement))
                result = self.check()
                self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                                 (1, "claudemd-check: .claude/agents/nashi-implementer.md must state "
                                  "the public-probe goal instructions exactly once", ""))

        definition.unlink()
        missing = "cannot read .claude/agents/nashi-implementer.md:"
        irregular = ".claude/agents/nashi-implementer.md must be a regular file"
        for name in (".nashi-implementer.md", "Nashi-implementer.md"):
            definition.with_name(name).write_text(original)
        result = self.check()
        self.assertEqual(result.returncode, 1)
        self.assertTrue(result.stdout.startswith(f"claudemd-check: {missing}"), result.stdout)
        for create, remove in (
            (lambda: definition.symlink_to(definition.with_name(".nashi-implementer.md")), definition.unlink),
            (lambda: os.mkfifo(definition), definition.unlink),
            (definition.mkdir, definition.rmdir),
        ):
            create()
            result = self.check()
            self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                             (1, f"claudemd-check: {irregular}", ""))
            remove()

    def test_definitions_require_all_four_known_gap_cases(self):
        result = self.check()
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""))
        for role in ("implementer", "probe-author", "reviewer"):
            path = f".claude/agents/nashi-{role}.md"
            definition = Path(self.root, path)
            original = definition.read_text()
            guidance, = (line for line in original.splitlines()
                         if line.startswith("A public probe can stay failing"))
            replacements = {"missing guidance": "", "duplicated guidance": guidance + "\n" + guidance}
            for case in range(1, 5):
                start = guidance.index(f"({case}) ")
                end = guidance.index(". ", start) + 2
                replacements[f"missing case {case}"] = guidance[:start] + guidance[end:]
            for change, replacement in replacements.items():
                with self.subTest(role=role, change=change):
                    definition.write_text(original.replace(guidance, replacement))
                    result = self.check()
                    self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                                     (1, f"claudemd-check: {path} must state the known-gap probe "
                                      "instructions exactly once", ""))
            definition.write_text(original)

    def test_definitions_require_role_specific_known_gap_instructions(self):
        for role, label, prefix in (
            ("implementer", "implementer", "Report the known gap in your summary"),
            ("probe-author", "probe author", "Explain the known gap in your answer"),
            ("reviewer", "reviewer", "Do not raise the known-gap probe"),
        ):
            path = f".claude/agents/nashi-{role}.md"
            definition = Path(self.root, path)
            original = definition.read_text()
            guidance, = (line for line in original.splitlines() if line.startswith(prefix))
            for copies in (0, 2):
                with self.subTest(role=role, copies=copies):
                    definition.write_text(original.replace(guidance, "\n".join([guidance] * copies)))
                    result = self.check()
                    self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                                     (1, f"claudemd-check: {path} must state the known-gap {label} "
                                      "instructions exactly once", ""))
            definition.write_text(original)

    def test_definitions_require_both_ways_a_probe_may_stay_failing(self):
        flow_common = runpy.run_path(str(Path(ROOT, "harness/flow_common.py")))
        check = runpy.run_path(str(Path(ROOT, "tools/claudemd-check")))
        for name in ("PUBLIC_PROBE_GOAL", "KNOWN_GAP_CASES", "KNOWN_GAP_IMPLEMENTER", "NO_RULE_WAY",
                     "SINGLE_PIXEL_WAY", "TWO_WAYS_IMPLEMENTER"):
            self.assertEqual(flow_common[name], check[name], name)
        for role, label, own in (("implementer", "implementer", "TWO_WAYS_IMPLEMENTER"),
                                 ("probe-author", "probe author", "TWO_WAYS_PROBE_AUTHOR"),
                                 ("reviewer", "reviewer", "TWO_WAYS_REVIEWER")):
            path = f".claude/agents/nashi-{role}.md"
            definition = Path(self.root, path)
            original = definition.read_text()
            for name, stated in (("NO_RULE_WAY", "no-rule way"), ("SINGLE_PIXEL_WAY", "single-pixel way"),
                                 (own, f"two-ways {label}")):
                guidance = check[name]
                self.assertEqual(original.splitlines().count(guidance), 1, (role, name))
                for change, replacement in (("missing", ""), ("duplicated", guidance + "\n" + guidance),
                                            ("reworded", guidance.replace(" the ", " a ", 1))):
                    with self.subTest(role=role, name=name, change=change):
                        self.assertNotEqual(replacement, guidance)
                        definition.write_text(original.replace(guidance, replacement))
                        result = self.check()
                        self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                                         (1, f"claudemd-check: {path} must state the {stated} "
                                          "instructions exactly once", ""))
            definition.write_text(original)

    def test_implementer_definition_requires_observation_guidance(self):
        path = ".claude/agents/nashi-implementer.md"
        definition = Path(self.root, path)
        original = definition.read_text()
        guidance, = (line for line in original.splitlines()
                     if line.startswith("Return a rule the goldens do not establish"))
        for replacement in ("", guidance + "\n" + guidance):
            with self.subTest(copies=0 if not replacement else 2):
                definition.write_text(original.replace(guidance, replacement))
                result = self.check()
                self.assertEqual((result.returncode, result.stdout.strip(), result.stderr),
                                 (1, f"claudemd-check: {path} must state the missing observation "
                                  "instructions exactly once", ""))


class RunFlowTest(Scratch):
    def exit_reasons(self, role, *exits):
        run_dir = Path(self.root, "harness/state/runs/Foundation_Demo")
        log = (run_dir / "log").read_text()
        reasons = re.findall(rf"agent {role} end \d+s no answer: (worker exited with status .*?)\n", log)
        self.assertEqual(len(reasons), len(exits))
        paths = set()
        for reason, code in zip(reasons, exits):
            prefix = f"worker exited with status {code}; output in "
            self.assertTrue(reason.startswith(prefix), reason)
            path = Path(reason.removeprefix(prefix))
            self.assertEqual(path.parent, run_dir.parent.parent / "worker-exits")
            self.assertNotIn(path, paths)
            paths.add(path)
            self.assertTrue(path.is_file(), path)
        return reasons

    def assert_work_probe_goal(self, flow):
        probe = f"{ITEM}/p"
        goal = f"Leave {probe} failing and document it in `docs/known-gaps/<Module>/<Area>.md` for the area."
        self.scenario({"implementer": {"summary": f"{probe} stays failing as directed.", "unmet": ""}})
        result = self.flow(flow, dict(ARGS, kind=flow, goal=goal))
        self.assertEqual(result["status"], "landed", result)
        worker, = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertEqual(worker["phase"], "Work")
        guidance = ("Make every public probe of the area pass except those the item goal names as left failing "
                    "or the four known-gap cases or the two ways of PROMPT.md §7.6 below cover. "
                    "Name the probes left failing in your summary and in `docs/known-gaps/<Module>/<Area>.md` for the area. "
                    "Use `unmet` only for work the goal requires that you could not do.")
        self.assertIn(guidance, worker["handoff"].splitlines())
        self.assertIn(guidance, worker["delta"].splitlines())
        known_gap = (
            "A public probe can stay failing in four cases. "
            "(1) Its subject is a type from a module the target lacks. "
            "(2) Its setup needs a module the target lacks and has no substitute in a module the target has. "
            "(3) It names a type from another area that the target does not declare yet. "
            "(4) It records Swift's reflected name of a class whose Objective-C name differs. "
            "Leave the probe unskipped and unedited. Leave any missing member undeclared or as "
            "`nashiUnimplemented`, without a stand-in. Name the probe and what it waits for in "
            "`docs/known-gaps/<Module>/<Area>.md` for the area. Never leave a probe listed in `conformance/PASSING.txt` failing under this rule."
        )
        known_gap_answer = (
            "Report the known gap in your summary and continue the run. Omit it from `unmet` and `probeFindings`. "
            "Report a missing setup module in `probeFindings` when a substitute is available so the probe author can use it."
        )
        for key in ("handoff", "delta", "task"):
            self.assertEqual(worker[key].splitlines().count(known_gap), 1, key)
            self.assertEqual(worker[key].splitlines().count(known_gap_answer), 1, key)
        flow_common = runpy.run_path(str(Path(ROOT, "harness/flow_common.py")))
        definition = Path(ROOT, ".claude/agents/nashi-implementer.md").read_text(encoding="utf-8").splitlines()
        for name in ("NO_RULE_WAY", "SINGLE_PIXEL_WAY", "TWO_WAYS_IMPLEMENTER"):
            self.assertEqual(definition.count(flow_common[name]), 1, name)
            for key in ("handoff", "delta", "task"):
                self.assertEqual(worker[key].splitlines().count(flow_common[name]), 1, (name, key))
        closed = "The probe set of this item is closed (PROMPT.md §7.6, Bound of the review)."
        for key in ("handoff", "delta", "task"):
            self.assertEqual(worker[key].splitlines().count(closed), 1 if flow == "fix" else 0, key)
        observation = (
            "Return a rule the goldens do not establish, an input no probe covers, or a value a golden leaves out "
            "in `probeFindings`. Specify the member, the inputs, and what the probe should record. "
            "Use `unmet` only for work that neither a probe nor a later phase of the run can supply."
        )
        for key in ("handoff", "delta", "task"):
            self.assertEqual(worker[key].splitlines().count(observation), 1, key)
        self.assertIn(f"Goal of the item: {goal}", worker["task"].splitlines())

    def test_fix_work_task_allows_goal_named_public_probe_failures(self):
        self.assert_work_probe_goal("fix")

    def test_area_work_task_allows_goal_named_public_probe_failures(self):
        write(Path(self.root, "harness/oracle-request"), '#!/bin/sh\necho \'{"id":"job"}\'\n', 0o755)
        write(Path(self.root, "harness/commit-goldens"), "#!/bin/sh\nexit 0\n", 0o755)
        git(self.root, "add", "--", "harness/oracle-request", "harness/commit-goldens")
        git(self.root, "commit", "-qm", "set up successful oracle fixture")
        self.assert_work_probe_goal("area")

    def test_unloadable_flow_blocks_before_any_step_or_pid(self):
        path = Path(self.root, "harness/flows/fix.py")
        run = Path(self.root, "harness/state/runs/Foundation_Demo")
        for kind, diagnostic in (
            ("missing", "missing or non-regular flow module"),
            ("hidden", "missing or non-regular flow module"),
            ("wrong case", "missing or non-regular flow module"),
            ("symlink", "missing or non-regular flow module"),
            ("fifo", "missing or non-regular flow module"),
            ("directory", "missing or non-regular flow module"),
            ("syntax", "invalid syntax"),
            ("import", "cannot import name 'REMOVED'"),
            ("entry point", "expected a callable flow"),
        ):
            with self.subTest(kind=kind):
                path.unlink(missing_ok=True)
                if kind in ("hidden", "wrong case"):
                    path.with_name(".fix.py" if kind == "hidden" else "Fix.py").write_text(
                        "def flow(args, steps): pass\n")
                elif kind == "symlink":
                    path.symlink_to(path.with_name("area.py"))
                elif kind == "fifo":
                    os.mkfifo(path)
                elif kind == "directory":
                    path.mkdir()
                elif kind in ("syntax", "import", "entry point"):
                    path.write_text({"syntax": "def =\n",
                                     "import": "from flow_common import REMOVED\n",
                                     "entry point": "flow = None\n"}[kind])
                write(run / "result.json", '{"status":"landed"}\n')
                write(run / "pid", "12345")
                result = self.flow("area", dict(ARGS, kind="area"), timeout=HANG_LIMIT)
                self.assertEqual(result["status"], "blocked", result)
                self.assertEqual(result["item"], ITEM)
                self.assertIn("fix.py", result["reason"])
                self.assertIn(diagnostic, result["reason"])
                self.assertEqual(json.loads((run / "result.json").read_text()), result)
                self.assertFalse((run / "pid").exists())
                self.assertFalse(Path(self.root, ".worktrees", "Foundation_Demo").exists())
                self.assertEqual(self.calls(), [])
                log = (run / "log").read_text().splitlines()
                self.assertEqual(len(log), 2, log)
                self.assertIn(" flow commit ", log[0])
                self.assertIn(' result {"status":"blocked"', log[1])
                if kind == "directory":
                    path.rmdir()

    def test_unloadable_shared_module_blocks_before_worktree(self):
        path = Path(self.root, "harness/flow_common.py")
        path.write_text("def =\n")
        result = self.flow("area", dict(ARGS, kind="area"), timeout=HANG_LIMIT)
        self.assertEqual(result["status"], "blocked", result)
        self.assertIn("invalid syntax", result["reason"])
        self.assertIn("flow_common.py", result["reason"])
        self.assertFalse(Path(self.root, "harness/state/runs/Foundation_Demo/pid").exists())
        self.assertFalse(Path(self.root, ".worktrees", "Foundation_Demo").exists())
        self.assertEqual(self.calls(), [])

    def test_unloadable_driver_helpers_block_before_any_step(self):
        run = Path(self.root, "harness/state/runs/Foundation_Demo")
        for helper in ("checkout_env", "holdout_names"):
            with self.subTest(helper=helper):
                path = Path(self.root, "harness", helper + ".py")
                original = path.read_bytes()
                try:
                    path.write_text("def =\n")
                    result = self.flow("fix", ARGS, timeout=HANG_LIMIT)
                finally:
                    path.write_bytes(original)
                self.assertEqual(result["status"], "blocked", result)
                self.assertIn(path.name, result["reason"])
                self.assertIn("invalid syntax", result["reason"])
                self.assertFalse((run / "pid").exists())
                self.assertFalse(Path(self.root, ".worktrees", "Foundation_Demo").exists())
                self.assertEqual(self.calls(), [])

    def test_stop_reaps_agent_session_without_entering_popen_wait(self):
        with patch.object(sys, "path", [os.path.join(self.root, "harness"), *sys.path]):
            module = self.load_script("harness/run-flow")
        for already_reaped in (False, True):
            with self.subTest(already_reaped=already_reaped):
                driver = module.Driver("fix", ITEM)
                child = Mock(pid=1234)
                child.wait.side_effect = AssertionError("communicate may hold the Popen wait lock")
                driver.sessions.add(child)
                with (patch.object(os, "kill") as kill,
                      patch.object(os, "waitpid", return_value=(child.pid, 0),
                                   side_effect=ChildProcessError if already_reaped else None) as waitpid,
                      patch.object(driver, "log") as log,
                      patch.object(os, "_exit") as exit_flow):
                    driver.stop(signal.SIGTERM, None)
                kill.assert_called_once_with(child.pid, signal.SIGTERM)
                waitpid.assert_called_once_with(child.pid, 0)
                log.assert_called_once_with("stopped by a signal")
                exit_flow.assert_called_once_with(143)

    def test_a_fix_item_lands_on_main_through_the_real_steps(self):
        outer = os.path.join(self.root, "harness/state/runs/outer")
        write(os.path.join(outer, "result.json"), '{"item":"outer"}\n')
        with patch.dict(os.environ, NASHI_RUN_DIR=outer):
            result = self.flow("fix", ARGS)
        self.assertEqual(os.listdir(outer), ["result.json"])
        with open(os.path.join(outer, "result.json")) as f:
            self.assertEqual(json.load(f), {"item": "outer"})
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(git(self.root, "show", "--name-only", "--format=", "main").strip(), "Sources/demo.txt")
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        self.assertTrue(all(call["task"].rstrip().endswith("ITEM: " + ITEM) for call in self.calls()))
        self.assertEqual({call["nashi_item"] for call in self.calls()}, {ITEM})
        with open(os.path.join(self.root, "harness/state/runs/Foundation_Demo/result.json")) as f:
            self.assertEqual(json.load(f), result)

    def test_preland_conflicts_abort_before_lints_and_use_the_conflict_limit(self):
        # Advance main before every lint attempt, after ordinary Work has finished.
        preland = Path(self.root, "harness/preland-lints")
        program = preland.read_text()
        inject = """
    if mode is None:
        source = root / "Sources/demo.txt"
        source.parent.mkdir(exist_ok=True)
        with source.open("a") as stream:
            stream.write("another main change\\n")
        subprocess.run(["git", "-C", root, "add", "--", str(source)], check=True)
        subprocess.run(["git", "-C", root, "commit", "-qm", "advance before lints", "--", str(source)], check=True)
"""
        preland.write_text(program.replace("    wt = root / \".worktrees\" / slug\n",
                                           inject + "    wt = root / \".worktrees\" / slug\n", 1))
        git(self.root, "commit", "-qm", "advance main before each lint attempt", "--", "harness/preland-lints")
        wt = subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True,
                            capture_output=True, text=True).stdout.strip()
        self.scenario({"implementer": {"turns": [{}] + [
            {"resolve": "owned", "resolution": f"resolved {index}\n"} for index in range(3)]}})
        result = self.flow("fix", ARGS)
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "four rebase conflicts in one run"))
        self.assertEqual(git(wt, "symbolic-ref", "--short", "HEAD").strip(), "item/Foundation_Demo")
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        self.assertEqual(git(wt, "show", "HEAD:Sources/demo.txt"), "resolved 2\n")
        tasks = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        self.assertEqual([t.count('Your paths are ["Sources/demo.txt"]') for t in tasks], [0, 1, 1, 1])
        run = Path(self.root, "harness/state/runs/Foundation_Demo")
        self.assertEqual(list(run.glob("*.judge.out")), [])
        log = (run / "log").read_text()
        self.assertNotIn(f"shell start [.] harness/land {ITEM}\n", log)
        self.assertNotIn(f"harness/preland-lints --rebase-only {ITEM}\n", log)
        review = "agent reviewer start"
        lint = f"shell start [.] harness/preland-lints {ITEM}"
        resume = f"shell start [.] harness/preland-lints --continue-rebase {ITEM}"
        self.assertEqual([event for line in log.splitlines()
                          if (event := line.partition(" ")[2]) in (review, lint, resume)],
                         [review, lint] + [resume, review, lint] * 3)

    def test_what_the_judge_measured_is_in_the_log_of_the_run(self):
        self.flow("fix", ARGS)
        with open(os.path.join(self.root, "harness/state/runs/Foundation_Demo/log")) as f:
            lines = f.read().splitlines()
        measured = [line.split(" land ", 1)[1] for line in lines if " land {" in line]
        self.assertEqual(len(measured), 1, lines)
        self.assertIsInstance(json.loads(measured[0]), dict)
        self.assertLess(lines.index([line for line in lines if " land {" in line][0]),
                        max(i for i, line in enumerate(lines) if " shell end " in line))

    def test_kept_units_are_exclusive_to_their_step_and_byte_exact(self):
        with patch.object(sys, "path", [os.path.join(self.root, "harness"), *sys.path]):
            module = self.load_script("harness/run-flow")
        with patch.dict(os.environ, scratch_env(), clear=True):
            driver = module.Driver("fix", ITEM)
        run = driver.run_dir
        run.mkdir(parents=True)
        answer = b'{"units": [ [ "command", "detail" ] ]}\n'
        (run / "signature.out").write_bytes(answer)
        (run / "step.judge.out").write_text("report\n")
        kept = run / "step.judge.units.json"
        for create in (kept.mkdir, lambda: os.mkfifo(kept), lambda: kept.symlink_to(run / "elsewhere")):
            create()
            with self.assertRaises(FileExistsError):
                driver.keep_signature("step", "signature")
            self.assertFalse((run / "elsewhere").exists())
            if kept.is_dir():
                kept.rmdir()
            else:
                kept.unlink()
        (run / ".step.judge.units.json").write_text("hidden\n")
        (run / "STEP.judge.units.json").write_text("other\n")
        driver.keep_signature("step", "signature")
        self.assertEqual(kept.read_bytes(), answer)
        self.assertEqual((run / ".step.judge.units.json").read_text(), "hidden\n")
        self.assertEqual((run / "STEP.judge.units.json").read_text(), "other\n")
        (run / "signature.out").write_bytes(b'{"units":[["another"]]}\n')
        with self.assertRaises(FileExistsError):
            driver.keep_signature("step", "signature")
        self.assertEqual(kept.read_bytes(), answer)

    def test_the_schema_of_the_flow_reaches_the_agent(self):
        self.flow("fix", ARGS)
        argv = self.calls()[0]["argv"]
        self.assertEqual(argv[:2], ["implementer", "--schema"])
        self.assertEqual(set(json.loads(argv[2])["properties"]),
                         {"unmet", "open", "summary", "probeFindings", "areas", "raisedAgain", "alreadyAnswered",
                          "raisedAgainReasons", "alreadyAnsweredCurrent"})

    def test_an_implementer_that_commits_a_probe_ends_the_run_stuck(self):
        for how in ({"write": "conformance/probes/Foundation/Demo/p.swift"},
                    {"write": "conformance/probes/Foundation/Demo/new.swift", "uncommitted": True},
                    {"write": "conformance/goldens/Foundation/Demo/p.json"},
                    {"write": "conformance/PASSING.txt"},
                    {"write": "harness/land"},
                    {"write": "CLAUDE.md"}):
            with self.subTest(how=how):
                self.scenario({"implementer": how})
                result = self.flow("fix", ARGS)
                self.assertEqual(result["status"], "stuck", result)
                self.assertIn("the implementer changed paths it may not change: " + how["write"], result["reason"])
                self.assertEqual(git(self.root, "log", "--oneline", "main").count("\n"), 1)
                subprocess.run([os.path.join(self.root, "harness/item"), "abandon", ITEM], cwd=self.root, check=True)

    def check_probe_move(self, uncommitted):
        probe = "conformance/probes/Foundation/Demo/p.swift"
        git(self.root, "config", "diff.renames", "true")
        git(self.root, "config", "status.renames", "true")
        self.scenario({"implementer": {"move": probe, "uncommitted": uncommitted}})
        result = self.flow("fix", ARGS)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the implementer changed paths it may not change: " + probe))
        self.assertEqual([call["role"] for call in self.calls()], ["implementer"])
        self.assertEqual(git(self.root, "show", "main:" + probe), "// probe\n")

    def test_an_implementer_that_moves_a_probe_away_ends_the_run_stuck(self):
        self.check_probe_move(uncommitted=False)

    def test_a_staged_move_of_a_probe_is_caught_before_review(self):
        self.check_probe_move(uncommitted=True)

    def test_an_implementer_step_requires_a_worktree_even_after_start(self):
        # Enter fix.py as the area flow does, after the initial check succeeded.
        initial = {"oracle": {"output": '{"id":"job"}'}, "check": {"exit": 0}}
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        wt.parent.mkdir()
        for kind in ("missing", "file", "fifo", "symlink", "directory without .git"):
            with self.subTest(kind=kind):
                if kind == "file":
                    wt.touch()
                elif kind == "fifo":
                    os.mkfifo(wt)
                elif kind == "symlink":
                    wt.symlink_to(self.root)
                elif kind == "directory without .git":
                    wt.mkdir()
                result = self.flow("fix", dict(ARGS, kind="area", started=True, initial=initial))
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", "missing item worktree: .worktrees/Foundation_Demo"))
                self.assertEqual(self.calls(), [])
                if kind in ("file", "fifo", "symlink"):
                    wt.unlink()

    def test_missing_worktree_at_the_goldens_check_returns_one_failure(self):
        result = self.flow("fix", dict(ARGS, started=True))
        self.assertEqual(result["status"], "stuck", result)
        self.assertTrue(result["reason"].startswith("tools/conform --goldens failed (exit -1):\n"
                                                   "run-flow: the command could not be started: "), result)
        self.assertEqual(self.calls(), [])

    def test_an_item_under_harness_may_change_a_tool_but_no_probe(self):
        args = dict(ARGS, id="harness/demo")
        write(os.path.join(self.root, "BACKLOG.md"), "# Backlog\n\n- [ ] fix harness/demo -- repair the tool\n")
        git(self.root, "commit", "-q", "-am", "queue")
        self.scenario({"implementer": {"write": "tools/demo"}})
        self.assertEqual(self.flow("fix", args)["status"], "landed")
        self.scenario({"implementer": {"write": "conformance/probes/Foundation/Demo/p.swift"}})
        self.assertEqual(self.flow("fix", args)["status"], "stuck")

    def test_missing_answer_keeps_the_commit_and_retries_before_review_and_landing(self):
        self.scenario({"implementer": {"turns": [{"output": ""}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "implementer", "reviewer"])
        self.assert_retry(*calls[:2], "empty output")
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\nx\n")
        self.assertEqual(git(self.root, "rev-list", "--count", "main", "--", "Sources/demo.txt").strip(), "2")

    def test_two_missing_answers_stop_one_step_with_the_role_and_both_causes(self):
        for role in ("implementer", "reviewer"):
            with self.subTest(role=role):
                prior = len(self.calls())
                self.scenario({role: {"turns": [{"fail": 3}, {"fail": 9}]}})
                result = self.flow("fix", ARGS)
                first, second = self.exit_reasons(role, 3, 9)
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", f"the {role} gave no answer twice (first: {first}, second: {second})"))
                calls = self.calls()[prior:]
                self.assertEqual([c["role"] for c in calls], (["implementer"] if role == "reviewer" else []) + [role, role])
                self.assert_retry(*calls[-2:], first)
                self.assertEqual(git(self.root, "log", "--oneline", "main").count("\n"), 1)
                subprocess.run([os.path.join(self.root, "harness/item"), "abandon", ITEM], cwd=self.root, check=True)

    def test_worker_exit_preserves_all_output_in_a_private_run_record(self):
        diagnostic = "diagnostic first line\n" + "x" * 512 + "\ndiagnostic last line\n"
        self.scenario({"implementer": {"turns": [
            {"fail": 1, "stdout": "stdout\n", "stderr": diagnostic},
            {"fail": 1, "stdout": "stdout\n", "stderr": diagnostic + "retry\n"},
        ]}})
        result = self.flow("fix", ARGS)
        first, second = self.exit_reasons("implementer", 1, 1)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"the implementer gave no answer twice (first: {first}, second: {second})"))
        self.assert_retry(*self.calls(), first)
        for reason, output in ((first, diagnostic), (second, diagnostic + "retry\n")):
            path = Path(reason.split("; output in ", 1)[1])
            self.assertEqual(path.read_bytes(), ("stdout\n" + output + "stand-in: implementer fails\n").encode())
        run_dir = Path(self.root, "harness/state/runs/Foundation_Demo")
        self.assertNotIn("diagnostic", (run_dir / "log").read_text())
        def assert_records_are_private():
            for role in ("implementer", "probe-author", "spec-author", "reviewer"):
                env = dict(scratch_env(), NASHI_ROLE=role, NASHI_STATE_DIR=str(run_dir.parent.parent), CLAUDE_PROJECT_DIR=self.root)
                for hook in ("pretool.py", "codex.py"):
                    for command in (f"cat {path}", 'cat "$NASHI_STATE_DIR"/worker-exits/*.out',
                                    f"rg diagnostic {path.parent}",
                                    "grep -rn --include='*' diagnostic harness/state",
                                    f"cat {path.parent.parent}/{{docs,worker-exits}}/{path.name}",
                                    f"awk {{1,{path}}}", f"cat {{docs,{{x,{path}}}}}",
                                    f"cat {path.parent.parent}/{{a..z}}/{path.name}",
                                    f"cat {{{','.join('x%d' % n for n in range(80))},{path}}}",
                                    f"grep -rn --include='*.out' diagnostic {path.parent}"):
                        with self.subTest(role=role, hook=hook, command=command):
                            event = dict(cwd=self.root, agent_type=f"nashi-{role}", tool_name="Bash",
                                         tool_input=dict(command=codex_cd(command, self.root) if hook == "codex.py" else command))
                            denied = subprocess.run([sys.executable, os.path.join(self.root, ".claude/hooks", hook)],
                                                    input=json.dumps(event), capture_output=True, text=True, env=env, timeout=HANG_LIMIT)
                            self.assertEqual(denied.returncode, 2, denied.stderr)
                            if "{" in command and role == "implementer":
                                continue  # the rule of the holdout may be the first to refuse a brace
                            self.assertIn("must not access worker exit records", denied.stderr)
                    if role != "reviewer":
                        continue
                    # A filter on file names is no place, whatever it matches.
                    # Nor are the braces of an awk program.
                    for command in ("grep -rn --include=* diagnostic docs", "grep -rn --exclude='*.o' diagnostic docs",
                                    "grep -rn --exclude-dir=* diagnostic docs", "git log --oneline | awk '{print $1, $2}'",
                                    "awk '{n++} END{print n, $NF}' docs/x.md", "cat docs/{a,b}.md"):
                        with self.subTest(hook=hook, command=command):
                            event = dict(cwd=self.root, agent_type="nashi-reviewer", tool_name="Bash",
                                         tool_input=dict(command=codex_cd(command, self.root) if hook == "codex.py" else command))
                            allowed = subprocess.run([sys.executable, os.path.join(self.root, ".claude/hooks", hook)],
                                                     input=json.dumps(event), capture_output=True, text=True, env=env, timeout=HANG_LIMIT)
                            self.assertEqual(allowed.returncode, 0, allowed.stderr)

        assert_records_are_private()
        dispatcher = self.load_script("tools/dispatch")
        dispatcher.retire({"dir": str(run_dir)})
        self.assertFalse(run_dir.exists())
        archived, = Path(dispatcher.HISTORY).iterdir()
        self.assertEqual(json.loads((archived / "result.json").read_text())["reason"], result["reason"])
        for reason, output in ((first, diagnostic), (second, diagnostic + "retry\n")):
            record = Path(reason.split("; output in ", 1)[1])
            self.assertEqual(record.read_bytes(), ("stdout\n" + output + "stand-in: implementer fails\n").encode())
        assert_records_are_private()

    def test_real_runner_exit_preserves_raw_harness_streams(self):
        root = Path(self.root)
        shutil.copy2(Path(HARNESS, "agent-run"), root / "harness/agent-run")
        write(root / "CLAUDE.md", "rules\n")
        write(root / ".claude/agents/nashi-implementer.md", "---\nmodel: demo\nharness: codex\n---\nWork.\n")
        stdout = b"stdout first line\n" + b"a" * 512 + b"\nstdout last line\xff\n"
        stderr = b"stderr first line\n" + b"b" * 512 + b"\nstderr last line\n"
        write(root / "codex", f"""#!/usr/bin/env python3
import os, sys
assert "NASHI_WORKER_OUTPUT_FD" not in os.environ
sys.stdin.read()
sys.stdout.buffer.write({stdout!r})
sys.stderr.buffer.write({stderr!r})
sys.exit(1)
""", 0o755)
        with patch.dict(os.environ, PATH=self.root + os.pathsep + os.environ["PATH"]):
            result = self.flow("fix", ARGS)
        first, second = self.exit_reasons("implementer", 1, 1)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"the implementer gave no answer twice (first: {first}, second: {second})"))
        summary = b"agent-run: implementer gave no answer: exit 1: " + stderr.strip()[-400:] + b"\n"
        for reason in (first, second):
            record = Path(reason.split("; output in ", 1)[1])
            self.assertEqual(record.read_bytes(), stdout + stderr + summary)
        log = (root / "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertNotIn("stderr last line", log)
        self.assertNotIn("stdout first line", log)

    def test_worker_exit_record_rejects_non_directory_entries(self):
        run_dir = Path(self.root, "harness/state/runs/Foundation_Demo")
        run_dir.mkdir(parents=True)
        records = run_dir.parent.parent / "worker-exits"
        target = run_dir / "other"
        target.mkdir()
        self.scenario({"implementer": {"fail": 1}})
        for kind, create in (("file", lambda: records.write_text("old")),
                             ("fifo", lambda: os.mkfifo(records)),
                             ("symlink", lambda: records.symlink_to(target, target_is_directory=True))):
            with self.subTest(kind=kind):
                create()
                result = self.flow("fix", ARGS)
                self.assertEqual(result["status"], "stuck", result)
                self.assertTrue(result["reason"].startswith("could not record the implementer's exit 1:"), result)
                self.assertNotIn("stand-in:", result["reason"])
                self.assertEqual(list(target.iterdir()), [])
                records.unlink()
                subprocess.run([os.path.join(self.root, "harness/item"), "abandon", ITEM], cwd=self.root, check=True)

    def test_each_step_even_of_the_same_role_gets_its_own_retry(self):
        self.scenario({"implementer": {"turns": [{"fail": 1}, {"probeFindings": ["repair needed"]}, {"fail": 4}]},
                       "reviewer": {"turns": [{"output": '{"findings":[{"mustFix":false}]}'}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "implementer", "probe-author", "implementer", "implementer", "reviewer", "reviewer"])
        first, second = self.exit_reasons("implementer", 1, 4)
        self.assert_retry(*calls[:2], first)
        self.assertEqual(json.loads(calls[2]["task"].splitlines()[1]), ["repair needed"])
        self.assert_retry(*calls[3:5], second)
        self.assert_retry(*calls[5:], "findings[0].file must be a string")

    def test_oversized_task_ends_the_step_without_retry(self):
        self.scenario({"implementer": {"oversized": 65537}})
        result = self.flow("fix", ARGS)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"agent-run: implementer item {ITEM} task length 65537 bytes exceeds limit 65536 bytes"))
        self.assertEqual([call["role"] for call in self.calls()], ["implementer"])

    def test_two_missing_answers_after_probe_repair_stop_before_review(self):
        self.scenario({"implementer": {"turns": [{"probeFindings": ["repair needed"]},
                                                  {"fail": 1}, {"fail": 1}]}})
        result = self.flow("fix", ARGS)
        first, second = self.exit_reasons("implementer", 1, 1)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"the implementer gave no answer twice (first: {first}, second: {second})"))
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "probe-author", "implementer", "implementer"])
        self.assertEqual(json.loads(calls[1]["task"].splitlines()[1]), ["repair needed"])
        self.assert_retry(*calls[2:], first)
        self.assertEqual(git(self.root, "rev-list", "--count", "main").strip(), "1")

    def test_probe_findings_reach_the_author_before_implementation_review_and_landing(self):
        self.scenario({"implementer": {"turns": [{"probeFindings": ["repair needed"]}, {}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["reason"], git(self.root, "rev-parse", "--short", "main").strip())
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "probe-author", "implementer", "reviewer"])
        self.assert_owners()
        self.assertEqual(json.loads(calls[1]["task"].splitlines()[1]), ["repair needed"])
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertLess(log.index(" agent reviewer end "), log.index(f" shell start [.] harness/land {ITEM}\n"))

    def assert_number_retry(self, first, retry, key, later=()):
        available = f"Available finding numbers for {key}: []. Return [] in {key}."
        self.assertIn(available, first["task"].splitlines())
        reason = (f"expected an array of available finding numbers in {key}. "
                  f"Refused {key}: [1]. {available}")
        self.assertEqual(retry["mode"], "fresh")
        self.assert_retry(first, retry, reason)
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        outcomes = [line.split(" no answer: ", 1)[1] for line in log.splitlines()
                    if f" agent {first['role']} end " in line and " no answer: " in line]
        self.assertEqual(outcomes, [reason, *later])

    def test_fix_retries_invalid_implementer_number_and_stops_on_valid_repeat(self):
        self.scenario({
            "implementer": {"turns": [
                {"output": '{"summary":"First attempt","raisedAgain":[1]}'},
                {"probeFindings": ["Missing coverage"]},
                {"noWrite": True, "output": '{"summary":"Missing explanation","raisedAgain":[1]}'},
                {"noWrite": True, "output": '{"summary":"Still missing","raisedAgain":[1],'
                           '"raisedAgainReasons":["The new golden omits the result."]}'},
            ]},
            "probe-author": {"summary": "Oracle cannot measure it"},
        })
        result = self.open_work_flow()
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "answered probe finding raised again: Missing coverage\n"
                          "The new golden omits the result.\n"
                          "Probe author's answer:\nOracle cannot measure it"))
        first, retry, author, repeat, corrected = self.calls()
        self.assertEqual([c["role"] for c in self.calls()],
                         ["implementer", "implementer", "probe-author", "implementer", "implementer"])
        self.assert_retry(repeat, corrected,
                          "expected one nonblank sentence in raisedAgainReasons per raisedAgain number")
        self.assert_number_retry(first, retry, "raisedAgain",
                                 ["expected one nonblank sentence in raisedAgainReasons per raisedAgain number"])
        self.assertEqual(repeat["mode"], "continued")
        self.assertIn("Available finding numbers for raisedAgain: [1].", repeat["task"])
        self.assertIn("Probe finding 1:\nMissing coverage", repeat["task"])

    def test_fix_gives_a_repeat_after_a_committed_golden_one_more_round(self):
        root = Path(self.root)
        golden = f"conformance/goldens/{ITEM}/narrower.json"
        write(root / "harness/oracle-request", f"""#!/bin/sh
set -eu
mkdir -p conformance/goldens/{ITEM}
echo '{{"count":1}}' > {golden}
echo '{{"id":"job"}}'
""", 0o755)
        write(root / "harness/commit-goldens", f"""#!/bin/sh
set -eu
git add -- {golden}
git commit -qm 'record observation' -- {golden}
""", 0o755)
        git(self.root, "add", "--", "harness/oracle-request", "harness/commit-goldens")
        git(self.root, "commit", "-qm", "script new observation", "--",
            "harness/oracle-request", "harness/commit-goldens")
        self.scenario({
            "implementer": {"turns": [
                {"probeFindings": ["Missing coverage"]},
                {"noWrite": True, "output": json.dumps(dict(summary="Still missing", raisedAgain=[1],
                    raisedAgainReasons=["The new golden omits the result."]))},
            ]},
            "probe-author": {"turns": [
                {"summary": "Recorded the count.", "areas": [ITEM], "addPublic": "narrower"},
                {"summary": "Oracle cannot measure the result."},
            ]},
        })
        flow = self.load_script("harness/run-flow")
        driver = flow.Driver.__new__(flow.Driver)
        driver.state_dir = root / "harness/state"
        driver.common = driver.load_helper("flow_common")
        driver.resume = driver.load_helper("phase_resume")
        driver.note_goal(".", ITEM, OPEN_WORK_ARGS["goal"], False)
        result = self.open_work_flow()
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "answered probe finding raised again: Missing coverage\n"
                          "The new golden omits the result.\n"
                          "Probe author's answer:\nRecorded the count.\n"
                          "Probe author's additional answer:\nOracle cannot measure the result."))
        self.assertEqual([call["role"] for call in self.calls()],
                         ["implementer", "probe-author", "implementer", "probe-author"])
        self.assertIn("The new golden omits the result.", self.calls()[-1]["task"])

    def test_fix_reviews_committed_work_from_the_same_turn_as_a_dispute(self):
        self.scenario({
            "implementer": {"turns": [
                {"probeFindings": ["Missing coverage"]},
                {"output": '{"summary":"Implemented the remaining behavior","raisedAgain":[1],'
                           '"raisedAgainReasons":["The new golden omits the result."]}'},
            ]},
            "probe-author": {"summary": "Oracle cannot measure it"},
        })
        result = self.open_work_flow()
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "answered probe finding raised again: Missing coverage\n"
                          "The new golden omits the result.\n"
                          "Probe author's answer:\nOracle cannot measure it"))
        self.assertEqual([call["role"] for call in self.calls()],
                         ["implementer", "probe-author", "implementer", "reviewer"])
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertNotIn(" phase Land\n", log)

    def closed_dispute(self, entry_turn):
        self.scenario({
            "implementer": {"turns": [
                {"probeFindings": ["Missing coverage"]},
                {"output": '{"summary":"Implemented the remaining behavior","raisedAgain":[1],'
                           '"raisedAgainReasons":["The new golden omits the result."]}'},
                entry_turn,
            ]},
            "probe-author": {"summary": "Oracle cannot measure it"},
            "reviewer": {"turns": [
                {"findings": []},
                {"output": json.dumps({"disputes": [{"number": 1, "class": "probe-only", "gap": "The callback.",
                                                      "gaps": "docs/known-gaps/Foundation/Demo.md"}]})},
                {"findings": []},
            ]},
        })
        return self.flow("fix", ARGS)

    def test_fix_without_the_gaps_entry_of_a_classified_dispute_does_not_land(self):
        dispute = ("answered probe finding raised again: Missing coverage\n"
                   "The new golden omits the result.\n"
                   "Probe author's answer:\nOracle cannot measure it")
        result = self.closed_dispute({"noWrite": True, "summary": "Wrote nothing"})
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(result["reason"],
                         f'{dispute}\n\nthe gaps entry "Disputed probe finding {digest(dispute)}" '
                         "is missing from docs/known-gaps/Foundation/Demo.md")
        self.assertEqual([call["role"] for call in self.calls()],
                         ["implementer", "probe-author", "implementer", "reviewer", "reviewer",
                          "implementer", "reviewer"])
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertNotIn(" phase Land\n", log)

    def test_fix_lands_with_the_gaps_entry_of_a_classified_dispute(self):
        dispute = ("answered probe finding raised again: Missing coverage\n"
                   "The new golden omits the result.\n"
                   "Probe author's answer:\nOracle cannot measure it")
        entry = "docs/known-gaps/Foundation/Demo.md"
        result = self.closed_dispute({"write": entry, "contents": f"- Open. Disputed probe finding {digest(dispute)}\n"})
        self.assertEqual(result["status"], "landed", result)
        self.assertIn(digest(dispute), git(self.root, "show", f"main:{entry}"))

    def test_kept_probe_recordings_validate_the_goal_and_record_file(self):
        flow = self.load_script("harness/run-flow")
        driver = flow.Driver.__new__(flow.Driver)
        driver.state_dir = Path(self.root, "harness/state")
        driver.common = driver.load_helper("flow_common")
        driver.resume = driver.load_helper("phase_resume")
        exchange = dict(number=1, root=1, tip="a" * 40, areas=[ITEM], finding="Record the result.",
                        answer="Recorded callback count.", summary="Recorded count.", used=True, recorded=True)
        self.assertEqual(driver.kept_probe_recordings(ITEM, "goal"), [])
        driver.keep_probe_recordings(ITEM, "goal", [exchange])
        self.assertEqual(driver.kept_probe_recordings(ITEM, "goal"), [exchange])
        self.assertEqual(driver.kept_probe_recordings(ITEM, "different goal"), [])
        path = driver.probe_recordings_path(ITEM)
        for exchanges in ([exchange, exchange], [dict(exchange, tip="main")], [dict(exchange, root=True)],
                          [dict(exchange, areas=[ITEM, ITEM])]):
            with self.subTest(exchanges=exchanges):
                driver.keep_probe_recordings(ITEM, "goal", exchanges)
                with self.assertRaisesRegex(flow.HarnessDefect, "kept probe recording record"):
                    driver.kept_probe_recordings(ITEM, "goal")
        driver.keep_probe_recordings(ITEM, "goal", [])
        self.assertEqual(driver.kept_probe_recordings(ITEM, "goal"), [])
        for create in (lambda: path.symlink_to("missing"), path.mkdir, lambda: os.mkfifo(path)):
            create()
            with self.assertRaisesRegex(flow.HarnessDefect, "kept probe recording record"):
                driver.kept_probe_recordings(ITEM, "goal")
            if path.is_dir():
                path.rmdir()
            else:
                path.unlink()

    def test_a_kept_probe_recording_follows_rebases_on_both_sides_of_the_golden(self):
        flow = self.load_script("harness/run-flow")
        driver = flow.Driver.__new__(flow.Driver)
        root = Path(self.root)
        driver.state_dir = root / "harness/state"
        driver.common = driver.load_helper("flow_common")
        driver.resume = driver.load_helper("phase_resume")
        driver.slug = ITEM.replace("/", "_")
        directory = f".worktrees/{driver.slug}"
        wt = root / directory
        self.add_item_worktree()

        def commit(tree, relative, contents):
            path = tree / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(contents)
            git(tree, "add", "--", relative)
            git(tree, "commit", "-qm", relative, "--", relative)

        golden_dir = f"conformance/goldens/{ITEM}"
        commit(wt, f"{golden_dir}/earlier.json", '{"value":0}\n')
        commit(wt, f"conformance/probes/{ITEM}/narrower.swift", "// observe the result\n")
        tip = driver.branch_tip(directory)
        driver.keep_probe_recordings(ITEM, "goal", [
            dict(number=1, root=1, tip=tip, areas=[ITEM], finding="Record the result.",
                 answer="Added a probe.", summary="Added a probe.", used=False, recorded=False)])

        def has_recording():
            exchange, = driver.kept_probe_recordings(ITEM, "goal")
            self.assertFalse(exchange["recorded"])
            return driver.new_probe_goldens(directory, exchange["tip"], exchange["areas"])

        commit(root, f"{golden_dir}/main_only.json", '{"value":1}\n')
        git(wt, "rebase", "main")
        self.assertNotEqual(driver.branch_tip(directory), tip)
        self.assertFalse(has_recording())

        commit(wt, f"{golden_dir}/narrower.json", '{"value":2}\n')
        self.assertTrue(has_recording())
        recorded_tip = driver.branch_tip(directory)
        commit(root, "second-main-change.txt", "Advance main again.\n")
        git(wt, "rebase", "main")
        self.assertNotEqual(driver.branch_tip(directory), recorded_tip)
        self.assertTrue(has_recording())

    def test_kept_disputes_are_read_back_or_refused(self):
        flow = self.load_script("harness/run-flow")
        driver = flow.Driver.__new__(flow.Driver)
        driver.state_dir = Path(self.root, "harness/state")
        driver.common = driver.load_helper("flow_common")
        driver.resume = driver.load_helper("phase_resume")
        self.assertEqual(driver.kept_disputes(ITEM), [])
        entry = ["docs/known-gaps/Foundation/Demo.md", "The callback."]
        kept = [[1, "reason", None], [2, "other", entry]]
        driver.keep_disputes(ITEM, kept)
        self.assertEqual(driver.kept_disputes(ITEM), kept)
        path = driver.disputes_path(ITEM)
        good = dict(version=1, item=ITEM, disputes=kept)
        for bad in ("{", "[]", json.dumps(dict(good, version=2)), json.dumps(dict(good, item="A/B")),
                    json.dumps(dict(good, disputes=[])), json.dumps(dict(good, disputes=[[1, "r", None]] * 2)),
                    json.dumps(dict(good, disputes=[[True, "r", None]])),
                    json.dumps(dict(good, disputes=[[1, " ", None]])),
                    json.dumps(dict(good, disputes=[[1, "r", ["Sources/x.md", "gap"]]]))):
            with self.subTest(bad=bad):
                path.write_text(bad)
                with self.assertRaisesRegex(flow.HarnessDefect, "kept dispute record"):
                    driver.kept_disputes(ITEM)
        path.unlink()
        path.mkdir()
        with self.assertRaisesRegex(flow.HarnessDefect, "kept dispute record"):
            driver.kept_disputes(ITEM)
        path.rmdir()
        driver.drop_disputes(ITEM)
        self.assertEqual(driver.kept_disputes(ITEM), [])

    def test_goal_record_counts_the_probes_beyond_main_and_those_since_the_goal(self):
        flow = self.load_script("harness/run-flow")
        driver = flow.Driver.__new__(flow.Driver)
        driver.state_dir = Path(self.root, "harness/state")
        driver.common = driver.load_helper("flow_common")
        driver.resume = driver.load_helper("phase_resume")
        driver.slug = "Foundation_Demo"
        flow.ROOT = Path(self.root)

        def add(name):
            path = f"conformance/probes/{ITEM}/{name}.swift"
            write(Path(self.root, path), "// probe\n")
            git(self.root, "add", "--", path)
            git(self.root, "commit", "-qm", name, "--", path)

        with self.assertRaisesRegex(flow.HarnessDefect, "missing goal record"):
            driver.probe_counts(".", ITEM)
        git(self.root, "checkout", "-qb", "item/Foundation_Demo")
        driver.note_goal(".", ITEM, "four probes", False)
        self.assertEqual(driver.probe_counts(".", ITEM), (0, 0))
        add("public_first")
        add("public_second")
        self.assertEqual(driver.probe_counts(".", ITEM), (2, 2))
        # A kept branch with the same goal keeps its start; another goal starts from what it holds.
        driver.note_goal(".", ITEM, "four probes", True)
        self.assertEqual(driver.probe_counts(".", ITEM), (2, 2))
        driver.note_goal(".", ITEM, "six probes", True)
        self.assertEqual(driver.probe_counts(".", ITEM), (2, 0))
        add("public_third")
        self.assertEqual(driver.probe_counts(".", ITEM), (3, 1))
        # What main holds too is not beyond it.
        git(self.root, "branch", "-f", "main", "HEAD~1")
        self.assertEqual(driver.probe_counts(".", ITEM), (1, 1))
        path = driver.goal_record_path(ITEM)
        for bad in ("{", "[]", json.dumps(dict(version=2, item=ITEM, goal="g", probes=[])),
                    json.dumps(dict(version=1, item="A/B", goal="g", probes=[])),
                    json.dumps(dict(version=1, item=ITEM, goal="g", probes=[1]))):
            with self.subTest(bad=bad):
                path.write_text(bad)
                with self.assertRaisesRegex(flow.HarnessDefect, "goal record"):
                    driver.probe_counts(".", ITEM)

    def test_fix_reports_disputes_when_a_later_worker_step_fails(self):
        self.scenario({
            "implementer": {"turns": [
                {"probeFindings": ["Missing coverage"]},
                {"output": '{"summary":"Two findings","raisedAgain":[1],'
                           '"raisedAgainReasons":["The new golden omits the result."],'
                           '"probeFindings":["Missing callback coverage"]}'},
            ]},
            "probe-author": {"turns": [{"summary": "Oracle cannot measure it"}, {"fail": 3}, {"fail": 9}]},
        })
        result = self.flow("fix", ARGS)
        first, second = self.exit_reasons("probe-author", 3, 9)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "answered probe finding raised again: Missing coverage\n"
                          "The new golden omits the result.\n"
                          "Probe author's answer:\nOracle cannot measure it\n\n"
                          "the probe-author gave no answer twice "
                          f"(first: {first}, second: {second})"))
        self.assertEqual(result["forPlanner"], {"status": "stuck", "reason": result["reason"]})

    def test_area_retries_present_author_number_and_stops_on_valid_earlier_number(self):
        write(Path(self.root, "harness/oracle-request"), """#!/bin/sh
echo '{"id":"job"}'
""", 0o755)
        write(Path(self.root, "harness/commit-goldens"), "#!/bin/sh\nexit 0\n", 0o755)
        git(self.root, "add", "--", "harness/oracle-request", "harness/commit-goldens")
        git(self.root, "commit", "-qm", "set up successful oracle fixture")
        self.scenario({
            "implementer": {"turns": [{"probeFindings": ["Missing coverage"]},
                                      {"probeFindings": ["Needs coverage"]}]},
            "probe-author": {"turns": [
                {},
                {"output": '{"summary":"Current number","alreadyAnswered":[1]}'},
                {"summary": "Coverage unavailable", "alreadyAnswered": []},
                {"output": '{"summary":"Same finding","alreadyAnswered":[1],"alreadyAnsweredCurrent":[2]}'},
            ]},
        })
        result = self.flow("area", dict(ARGS, kind="area"))
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "answered probe finding raised again: Needs coverage\n"
                          "Probe author's answer:\nCoverage unavailable"))
        self.assertEqual([c["role"] for c in self.calls()],
                         ["spec-author", "probe-author", "implementer", "probe-author",
                          "probe-author", "implementer", "probe-author"])
        first, retry, repeat = [c for c in self.calls() if "Answer these findings" in c["task"]]
        self.assertIn("Current finding numbers in order: [1].", first["task"].splitlines())
        self.assert_number_retry(first, retry, "alreadyAnswered")
        self.assertEqual(repeat["mode"], "continued")
        self.assertIn("Current finding numbers in order: [2].", repeat["task"].splitlines())
        self.assertIn("Available finding numbers for alreadyAnswered: [1].", repeat["task"])
        self.assertIn("Probe finding 1:\nMissing coverage", repeat["handoff"])

    def test_worker_sessions_are_scoped_to_a_run_and_recover_with_the_handoff(self):
        review = dict(file="Sources/demo.txt", line=1, problem="Repair the state transition",
                      mustFix=True, where="code")
        self.scenario({
            "implementer": {"turns": [{"probeFindings": ["First ambiguity"]},
                                      {"probeFindings": ["Second ambiguity"]},
                                      {}, {"loseSession": True}]},
            "probe-author": {"turns": [{"summary": "First resolution"}, {"summary": "Second resolution"}]},
            "reviewer": {"turns": [{"findings": [review]}, {"findings": []}]},
        })
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        calls = self.calls()
        first, second, third, replacement = [call for call in calls if call["role"] == "implementer"]
        self.assertEqual([call["mode"] for call in (first, second, third, replacement)],
                         ["fresh", "continued", "continued", "fresh"])
        self.assertIn("Goal of the item:", first["task"])
        for call, new, old in ((second, "First resolution", "Second resolution"),
                               (third, "Second resolution", "First resolution")):
            self.assertIn(new, call["task"])
            self.assertNotIn(old, call["task"])
            self.assertNotIn("Goal of the item:", call["task"])
        self.assertIn("Goal of the item:", replacement["task"])
        for text in ("First ambiguity", "First resolution", "Second ambiguity", "Second resolution",
                     review["problem"]):
            self.assertIn(text, replacement["task"])
        authors = [call for call in calls if call["role"] == "probe-author"]
        self.assertEqual([call["mode"] for call in authors], ["fresh", "continued"])
        self.assertIn("Second ambiguity", authors[1]["task"])
        self.assertNotIn("First ambiguity", authors[1]["task"])
        reviewers = [call for call in calls if call["role"] == "reviewer"]
        self.assertEqual([call["mode"] for call in reviewers], ["fresh", "fresh"])
        for call in reviewers:
            self.assertEqual(call["argv"][-3:], ["--session-file", "reviewer.session", "--task-pair"])
            self.assertEqual(call["handoff"], call["task"])

        self.scenario({"implementer": {"turns": [{}, {}, {}, {}, {"probeFindings": ["New run"]}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        second_run = self.calls()[len(calls):]
        self.assertEqual([(call["role"], call["mode"]) for call in second_run],
                         [("implementer", "fresh"), ("probe-author", "fresh"),
                          ("implementer", "continued"), ("reviewer", "fresh")])
        self.assertTrue(all("First resolution" not in call["task"] for call in second_run))

    def test_a_protected_edit_stops_either_session_even_without_an_answer(self):
        probe = "conformance/probes/Foundation/Demo/p.swift"
        for session in (1, 2):
            with self.subTest(session=session):
                prior = len(self.calls())
                turns = [{"fail": 1}] * (prior + session - 1) + [{"write": probe, "output": ""}]
                self.scenario({"implementer": {"turns": turns}})
                result = self.flow("fix", ARGS)
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", "the implementer changed paths it may not change: " + probe))
                self.assertEqual([c["role"] for c in self.calls()[prior:]], ["implementer"] * session)
                self.assertEqual(git(self.root, "show", "main:" + probe), "// probe\n")
                subprocess.run(["harness/item", "abandon", ITEM], cwd=self.root, check=True)

    def test_flow_checks_protected_paths_after_the_real_runner_drains(self):
        root = Path(self.root)
        shutil.copy2(Path(HARNESS, "agent-run"), root / "harness/agent-run")
        for role in ("implementer", "reviewer"):
            write(root / f".claude/agents/nashi-{role}.md", "---\nmodel: demo\n---\nWork.\n")
        probe = "conformance/probes/Foundation/Demo/p.swift"
        worktree = root / ".worktrees/Foundation_Demo"
        write(root / "claude", f"""#!/usr/bin/env python3
import json, os, subprocess, sys
from pathlib import Path
if os.environ["NASHI_ROLE"] == "implementer":
    child = subprocess.Popen([sys.executable, "-c",
        "import pathlib, time; time.sleep(1); pathlib.Path({str(worktree / probe)!r}).write_text('late')"],
        start_new_session=True)
    Path(".git/writer-pid").write_text(str(child.pid))
    answer = {{"summary": "done"}}
else:
    answer = {{"findings": []}}
print(json.dumps({{"structured_output": answer}}))
""", 0o755)
        # Landing requires the scratch root to be clean.
        git(root, "add", "--", "harness/agent-run", ".claude/agents", "claude")
        git(root, "commit", "-qm", "install real runner and stand-in session")
        with patch.dict(os.environ, PATH=self.root + os.pathsep + os.environ["PATH"]):
            result = self.flow("fix", ARGS, timeout=HANG_LIMIT)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the implementer changed paths it may not change: " + probe))
        pid = (root / ".git/writer-pid").read_text()
        self.assertFalse(Path("/proc", pid).exists(), pid)
        steps = [json.loads(line) for line in
                 (root / "harness/state/runs/Foundation_Demo/steps.jsonl").read_text().splitlines()]
        self.assertEqual([(step["role"], step["ok"]) for step in steps], [("implementer", False)])
        self.assertGreater(steps[0]["descendant_waits"][0], 0)
        self.assertNotIn("terminated_descendants", steps[0])
        self.assertEqual((worktree / probe).read_text(), "late")
        self.assertEqual(git(self.root, "show", "main:" + probe), "// probe\n")

    def test_flow_reports_interrupted_rebase_before_comparing_golden_blobs(self):
        root = Path(self.root)
        wt = root / ".worktrees/Foundation_Demo"
        golden = "conformance/goldens/Foundation/Demo/p.json"
        other = "Sources/conflict.txt"
        for path, value in ((golden, "base"), (other, "base")):
            write(root / path, value + "\n")
        write(root / "Makefile", f"""build:
	@echo main > ../../{other}
	@git -C ../.. commit -qm "main conflict during first build" -- {other}
check:
	true
""")
        git(root, "add", "--", golden, other, "Makefile")
        git(root, "commit", "-qm", "base")
        git(root, "worktree", "add", "-qb", "item/Foundation_Demo", str(wt))
        write(wt / other, "item\n")
        git(wt, "commit", "-qm", "item conflict", "--", other)
        write(wt / golden, "branch\n")
        git(wt, "commit", "-qm", "branch golden", "--", golden)
        shutil.copy2(Path(HARNESS, "agent-run"), root / "harness/agent-run")
        write(root / "CLAUDE.md", "rules\n")
        write(root / ".claude/agents/nashi-implementer.md", "---\nmodel: demo\nharness: codex\n---\nWork.\n")
        write(root / "codex", f"""#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path

session = "09b6ddfe-e753-4100-834a-54f7dc994582"
prompt = sys.stdin.read()
if "resume" in sys.argv:
    assert sys.argv[-3:] == ["--", session, "-"]
    assert "Complete or abort it" in prompt
    assert "UU Sources/conflict.txt" in prompt
else:
    result = subprocess.run(["git", "-C", {str(wt)!r}, "rebase", "main"], capture_output=True)
    assert result.returncode == 1, result.stderr
print(json.dumps({{"type": "thread.started", "thread_id": session}}))
Path(sys.argv[sys.argv.index("-o") + 1]).write_text('{{"summary":"rebase paused"}}')
""", 0o755)
        with patch.dict(os.environ, PATH=self.root + os.pathsep + os.environ["PATH"]):
            result = self.flow("fix", ARGS)
        step = json.loads((root / "harness/state/runs/Foundation_Demo/steps.jsonl").read_text())
        self.assertEqual(step["continuations"], [
            {"session": step["session"], "reason": "rebase in progress", "seconds_waited": 0}
        ])
        self.assertIs(step["ok"], True)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the item worktree has a rebase in progress"))
        self.assertEqual(git(wt, "show", "HEAD:" + golden), "base\n")
        self.assertEqual(git(wt, "show", "item/Foundation_Demo:" + golden), "branch\n")

    def test_malformed_output_and_invalid_work_share_one_retry(self):
        for raw, issue in (('noise\n{"summary":"s"}\n', "the answer was not one JSON line"),
                           ('{"summary":"s"}\n\n', "the answer was not one JSON line"),
                           ('{"summary":"s","summary":"s"}', "the answer was not one JSON line"),
                           ('{"probeFindings":[]}', "missing or invalid summary"),
                           ('{"summary":" "}', "missing or invalid summary"),
                           ('{"summary":"s","areas":false}', "expected an array of strings in areas"),
                           ('{"summary":"s","probeFindings":[1]}', "expected an array of strings in probeFindings")):
            with self.subTest(raw=raw):
                prior = len(self.calls())
                turns = [{}] * prior + [{"output": raw}, {"output": '{"summary":"s","areas":[1]}'}]
                self.scenario({"implementer": {"turns": turns}})
                result = self.flow("fix", ARGS)
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", f"the implementer gave no answer twice (first: {issue}, second: expected an array of strings in areas)"))
                calls = self.calls()[prior:]
                self.assertEqual([c["role"] for c in calls], ["implementer", "implementer"])
                self.assert_retry(*calls, issue)
                subprocess.run(["harness/item", "abandon", ITEM], cwd=self.root, check=True)

    def test_legacy_command_answer_runs_nothing_and_is_retried_as_invalid(self):
        run_dir = Path(self.root, "harness/state/runs/Foundation_Demo")
        answer = json.dumps({"summary": "s", "cappedCommand": 'touch "$NASHI_RUN_DIR/started"'})
        self.scenario({"implementer": {"turns": [{"output": answer}, {"output": answer}]}})
        result = self.flow("fix", ARGS)
        reason = "run the command through harness/long-run in your session"
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"the implementer gave no answer twice (first: {reason}, second: {reason})"))
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "implementer"])
        self.assert_retry(*calls, reason)
        self.assertFalse((run_dir / "started").exists())
        log = (run_dir / "log").read_text()
        self.assertNotIn(" shell start [.worktrees/Foundation_Demo] touch ", log)
        self.assertNotIn(" phase Review\n", log)
        self.assertNotIn(" phase Land\n", log)
        self.assertEqual(git(self.root, "rev-list", "--count", "main").strip(), "1")

    def test_failed_implementer_that_changes_a_probe_stops_before_retry(self):
        probe = "conformance/probes/Foundation/Demo/p.swift"
        self.scenario({"implementer": {"write": probe, "failAfterWrite": 9}})
        result = self.flow("fix", ARGS)
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        self.assertEqual((wt / probe).read_text(), "// probe\nx\n")
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the implementer changed paths it may not change: " + probe))
        self.assertEqual([c["role"] for c in self.calls()], ["implementer"])
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        reason, = self.exit_reasons("implementer", 9)
        self.assertIn(" no answer: " + reason + "\n", log)

    def test_invalid_then_duplicate_author_areas_stop_before_the_oracle(self):
        self.scenario({"implementer": {"probeFindings": ["missing case"]},
                       "probe-author": {"turns": [{"areas": [ITEM, "invalid"]}, {"areas": [ITEM, ITEM]}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the probe-author gave no answer twice (first: invalid Module/Area in areas, "
                          "second: duplicate Module/Area in areas)"))
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "probe-author", "probe-author"])
        self.assert_retry(*calls[1:], "invalid Module/Area in areas")
        self.assertNotIn(" phase Oracle\n", Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text())

    def test_only_the_corrected_answer_can_request_goldens_before_work_resumes(self):
        write(Path(self.root, "harness/oracle-request"), """#!/bin/sh
echo "$*" >> "$NASHI_RUN_DIR/requests" || exit 3
echo '{"id":"job"}'
""", 0o755)
        write(Path(self.root, "harness/commit-goldens"), f'#!/bin/sh\n[ "$*" = "4 {ITEM}" ]\n', 0o755)
        git(self.root, "add", "--", "harness/oracle-request", "harness/commit-goldens")
        git(self.root, "commit", "-qm", "record requests")
        self.scenario({"implementer": {"turns": [{"probeFindings": ["coverage"]}]},
                       "probe-author": {"turns": [{"areas": [ITEM, ITEM]}, {"areas": [ITEM]}]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["implementer", "probe-author", "probe-author", "implementer", "reviewer"])
        self.assert_retry(*calls[1:3], "duplicate Module/Area in areas")
        requests = Path(self.root, "harness/state/runs/Foundation_Demo/requests")
        self.assertEqual(requests.read_text(), f"--area {ITEM}\n")

    def test_limit_waits_before_and_after_a_bad_answer_take_neither_session(self):
        # harness/agent-step.md v1. Use the real runner with one wait per batch.
        root = Path(self.root)
        shutil.copy2(Path(HARNESS, "agent-run"), root / "harness/agent-run")
        write(root / ".claude/agents/nashi-implementer.md", "---\nmodel: demo\n---\nImplement.\n")
        write(root / "claude", """#!/usr/bin/env python3
import json, sys
assert "--resume" not in sys.argv
with open(".git/tasks", "a+") as log:
    log.seek(0)
    index = len(log.readlines())
    print(json.dumps(sys.stdin.read()), file=log)
if index in (0, 2):
    print(json.dumps({"is_error": True, "result": "usage limit" if index == 0 else "overloaded"}))
else:
    print(json.dumps({"session_id": "test-session",
                      "structured_output": {} if index == 1 else {"summary": "s", "areas": 7}}))
""", 0o755)
        with patch.dict(os.environ, PATH=self.root + os.pathsep + os.environ["PATH"],
                        NASHI_LIMIT_WAIT_S="0", NASHI_LIMIT_TRIES="1"):
            result = self.flow("fix", ARGS, timeout=HANG_LIMIT)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the implementer gave no answer twice (first: missing or invalid summary, "
                          "second: expected an array of strings in areas)"))
        tasks = [json.loads(line) for line in (root / ".git/tasks").read_text().splitlines()]
        self.assertEqual(tasks, [tasks[0], tasks[0], tasks[2], tasks[2]])
        suffix = f"\nITEM: {ITEM}"
        self.assertTrue(tasks[0].endswith(suffix))
        self.assertIn("Do the item: implement it in the item worktree and commit.", tasks[0])
        self.assertEqual(tasks[2], tasks[0].removesuffix(suffix)
                         + "\nThe previous session gave no valid answer (missing or invalid summary)." + suffix)
        log = (root / "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertEqual(log.count(" waited on a limit\n"), 2)
        records = root / "harness/state/worker-exits"
        self.assertCountEqual([path.read_bytes() for path in records.iterdir()], [
            b'{"is_error": true, "result": "usage limit"}\n'
            b"agent-run: implementer waits on a limit (try 1): None (api status None): usage limit\n",
            b'{"is_error": true, "result": "overloaded"}\n'
            b"agent-run: implementer waits on a limit (try 1): None (api status None): overloaded\n",
        ])
        self.assertCountEqual(re.findall(r"agent implementer worker exited with status 75; output in (.*)\n", log),
                              [str(path) for path in records.iterdir()])

    def test_empty_text_and_malformed_json_share_the_spec_authors_retry(self):
        self.scenario({"spec-author": {"turns": [{"output": '"  "'}, {"output": "bad"}]}})
        result = self.flow("area", dict(ARGS, kind="area"))
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the spec-author gave no answer twice (first: expected a non-empty JSON string, "
                          "second: the answer was not one JSON line)"))
        calls = self.calls()
        self.assertEqual([c["role"] for c in calls], ["spec-author"] * 2)
        self.assert_retry(*calls, "expected a non-empty JSON string")

    def test_a_command_step_gives_exit_status_json_and_tail(self):
        write(os.path.join(self.root, "tools/nightly"), "#!/bin/sh\necho noise\necho '{\"status\": \"clean\", \"areas\": []}'\n", 0o755)
        self.assertEqual(self.flow("nightly", {"date": "2026-12-12"}), {"status": "clean", "areas": []})
        write(os.path.join(self.root, "tools/nightly"), "#!/bin/sh\necho broken >&2\nexit 3\n", 0o755)
        result = self.flow("nightly", {"date": "2026-12-12"})
        self.assertEqual((result["status"], result["reason"]), ("failed", "broken"))

    def test_nightly_truncates_diagnostics_by_utf16_units_and_preserves_the_command_output(self):
        item = "nightly-2026-12-12"
        run = Path(self.root, "harness/state/runs", item)
        for count, first in ((298, "\U0001d11e"), (299, "\udd1e"), (300, "")):
            with self.subTest(count=count):
                message = "prefix\U0001d11e" + "x" * count
                write(Path(self.root, "tools/nightly"), f"#!/bin/sh\necho '{message}' >&2\nexit 1\n", 0o755)
                expected = {"status": "failed", "item": item, "reason": first + "x" * count}
                self.assertEqual(self.flow("nightly", {"date": "2026-12-12"}), expected)
                self.assertEqual(json.loads((run / "result.json").read_text()), expected)
                self.assertEqual((run / (item + ".out")).read_text(), message + "\n")

    def test_eight_hour_command_limit_and_run_log_read_by_the_profiler(self):
        driver = Path(self.root, "harness/run-flow")
        source = driver.read_text()
        cap = "COMMAND_CAP = 8 * 3600"  # limit: the product's line, found to be replaced
        self.assertEqual(source.count(cap), 1)
        driver.write_text(source.replace(cap, "COMMAND_CAP = 1"))  # limit: the cap the test provokes
        held = tempfile.TemporaryDirectory()
        self.addCleanup(held.cleanup)
        sign = Path(held.name, "running")
        write(Path(self.root, "tools/nightly"),
              f"#!/bin/sh\necho running\necho up > {shlex.quote(str(sign))}\nexec sleep {HANG_LIMIT}\n", 0o755)
        item = "nightly-2026-12-12"
        run = Path(self.root, "harness/state/runs", item)
        write(run / "result.json", '{"status":"clean"}\n')
        result = self.flow("nightly", {"date": "2026-12-12"}, timeout=HANG_LIMIT,
                           settings=held_at_sign.environment(held.name, "run-flow", sign))
        self.assertTrue(sign.exists(), "no sign: tools/nightly did not print before the cap")
        self.assertEqual(result, {"status": "failed", "item": item, "reason": "running"})
        self.assertEqual(json.loads((run / "result.json").read_text()), result)
        self.assertEqual((run / (item + ".out")).read_text(), "running\n")
        log = run / "log"
        self.assertRegex(log.read_text(), r" shell end \d+s exit -1 \[\.\] tools/nightly 2026-12-12\n")
        reader = self.load_script(os.path.join(ROOT, "tools/profiler")).FlowLog(str(log))
        reader.read({})
        self.assertEqual(reader.item, item)
        self.assertEqual([category for _, _, category in reader.tools], ["test"])
        self.assertEqual(reader.running, {"tools/nightly 2026-12-12": []})

    def test_malformed_json_cannot_publish_a_success_or_replace_a_valid_answer(self):
        date = "2026-12-12"
        item = "nightly-" + date
        run = Path(self.root, "harness/state/runs", item)
        for bad in ('"value":NaN', '"value":Infinity', '"value":-Infinity', '"value":1.8e308',
                    '"status":"broken","status":"clean"'):
            with self.subTest(bad=bad):
                line = '{"status":"clean",' + bad + '}'
                write(Path(self.root, "tools/nightly"), f"#!/bin/sh\necho '{line}'\n", 0o755)
                expected = {"status": "failed", "item": item, "reason": line}
                self.assertEqual(self.flow("nightly", {"date": date}), expected)
                self.assertEqual(json.loads((run / "result.json").read_text()), expected)
        write(Path(self.root, "tools/nightly"),
              """#!/bin/sh
echo '{"status":"failed","duration":1.25}'
echo '{"status":"clean","value":NaN}'
""", 0o755)
        self.assertEqual(self.flow("nightly", {"date": date}), {"status": "failed", "duration": 1.25})

    def test_a_non_json_agent_answer_stops_the_flow_before_review(self):
        write(Path(self.root, "harness/agent-run"), """#!/bin/sh
echo '{"summary":"ok","extra":NaN}'
""", 0o755)
        result = self.flow("fix", ARGS)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "the implementer gave no answer twice (first: the answer was not one JSON line, "
                          "second: the answer was not one JSON line)"))
        log = Path(self.root, "harness/state/runs/Foundation_Demo/log").read_text()
        self.assertEqual(log.count(" agent implementer start\n"), 2)
        self.assertNotIn("agent reviewer start", log)

    def test_a_parked_fix_checks_first_and_only_the_author_gets_the_full_report(self):
        report = "\n".join("missing golden %d" % i for i in range(25))
        reply = {"id": "job", "probes": [{"status": "crash"}] * 10}
        write(os.path.join(self.root, "tools/conform"), f"""#!/bin/sh
[ "$*" = "--target-areas" ] || [ "$*" = "--optional-libraries" ] && exit 0
[ "$*" = "--goldens" ] || exit 2
[ -f "$NASHI_RUN_DIR/answered" ] && exit 0
echo '{report}'
exit 1
""", 0o755)
        write(os.path.join(self.root, "harness/oracle-request"), f"""#!/bin/sh
[ "$*" = "--area {ITEM}" ] || exit 2
if [ -f "$NASHI_RUN_DIR/asked" ]; then touch "$NASHI_RUN_DIR/answered" || exit 2; fi
touch "$NASHI_RUN_DIR/asked" || exit 2
echo '{json.dumps(reply, indent=1)}'
exit 1
""", 0o755)
        write(os.path.join(self.root, "harness/commit-goldens"), f'#!/bin/sh\n[ "$*" = "4 {ITEM}" ]\n', 0o755)
        # The same report after a committed change still calls for a second author.
        write(os.path.join(self.root, "harness/repair-sources"), f"""#!/bin/sh
if [ -f "$NASHI_RUN_DIR/asked" ]; then echo '{"b" * 64} {ITEM}/p'; else echo '{"a" * 64} {ITEM}/p'; fi
""", 0o755)
        git(self.root, "add", "tools/conform", "harness/oracle-request", "harness/commit-goldens", "harness/repair-sources")
        git(self.root, "commit", "-q", "-m", "stand-ins for a tree missing goldens")
        self.scenario({"probe-author": {"areas": [ITEM]}})
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        calls = self.calls()
        self.assertEqual([call["role"] for call in calls], ["probe-author", "probe-author", "implementer", "reviewer"])
        self.assert_owners()
        self.assertIn(report, calls[0]["task"])
        self.assertIn(report, calls[1]["task"])
        self.assertIn("oracle/results/job.json", calls[1]["task"])
        for call in calls[2:]:
            self.assertNotIn("oracle/results/", call["task"])
            self.assertNotIn("missing golden", call["task"])

    def test_a_bad_command_line_is_refused(self):
        for argv in (["fix"], ["fix", "not json"], ["other", "{}"], ["fix", json.dumps({"id": "a b"})],
                     ["fix", '{"id":"a","id":"b"}'], ["nightly", '{"date":"2026-12-12","extra":NaN}']):
            ran = subprocess.run([os.path.join(self.root, "harness/run-flow"), *argv], cwd=self.root, env=scratch_env(),
                                 capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(ran.returncode, 2, argv)


class FixStartTest(Scratch):
    def setUp(self):
        super().setUp()
        self.builds = Path(self.root, "harness/state/runs/Foundation_Demo/builds")
        write(Path(self.root, "Makefile"), 'build:\n\t@pwd >> "$$NASHI_RUN_DIR/builds"\n'
              '\t@echo "$$CLANG_MODULE_CACHE_PATH" >> "$$NASHI_RUN_DIR/builds"\n'
              '\t@false\ncheck:\n\ttrue\n')
        git(self.root, "commit", "-q", "-m", "record failed builds", "--", "Makefile")

    def assert_start_stopped(self, script, reason):
        write(Path(self.root, "harness/item"), "#!/bin/sh\n" + script + "\n", 0o755)
        result = self.flow("fix", ARGS)
        self.assertFalse(self.builds.exists(), "make build ran despite a failed start")
        self.assertEqual((result["status"], result["reason"]), ("stuck", reason))
        self.assertEqual(self.calls(), [])

    def test_failed_start_never_builds_in_the_root(self):
        self.assert_start_stopped("echo 'cannot create worktree' >&2\nexit 17",
                                  "harness/item start failed (exit 17): cannot create worktree")

    def test_no_worktree_printed_even_on_success_stops_before_build(self):
        self.assert_start_stopped("exit 0", "harness/item start failed (exit 1): no worktree printed")

    def test_start_printing_the_root_is_refused(self):
        self.assert_start_stopped("pwd", "harness/item start failed (exit 1): expected worktree .worktrees/Foundation_Demo")

    def test_failed_first_build_in_the_worktree_still_goes_on(self):
        result = self.flow("fix", ARGS)
        worktree = Path(self.root, ".worktrees/Foundation_Demo")
        self.assertEqual(self.builds.read_text().splitlines(),
                         [str(worktree), str(worktree / ".build/clang-module-cache")])
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        self.assertEqual(result["status"], "landed", result)


class StartRebaseTest(Scratch):
    """Exercise both flow entry points with real Git rebases (item-result.md, version 1)."""

    def setUp(self):
        super().setUp()
        root = Path(self.root)
        self.source = "Sources/demo.txt"
        self.protected = "api-docs/Foundation.json"
        self.branch = "item/Foundation_Demo"
        self.wt = root / ".worktrees/Foundation_Demo"
        self.run_dir = root / "harness/state/runs/Foundation_Demo"
        write(root / "harness/oracle-request", "#!/bin/sh\necho '{\"id\":\"job\"}'\n", 0o755)
        write(root / "harness/commit-goldens", "#!/bin/sh\nexit 0\n", 0o755)
        write(root / "Makefile", 'build:\n\t@(git rev-parse HEAD && cat main-file) > "$$NASHI_RUN_DIR/first-build"\n'
              'check:\n\ttrue\n')
        for path in (self.source, self.protected):
            write(root / path, "base\n")
        self.commit(root, "set up Start fixture", "Makefile", "harness/oracle-request",
                    "harness/commit-goldens", self.source, self.protected)

    def commit(self, directory, message, *paths):
        git(directory, "add", "--", *paths)
        git(directory, "commit", "-qm", message, "--", *paths)
        return git(directory, "rev-parse", "HEAD").strip()

    def advance(self, *, kept=True, conflict=None, current=False, contents=("item\n", "main\n")):
        if kept:
            subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
            path = conflict or "item-file"
            write(self.wt / path, contents[0])
            prior = self.commit(self.wt, "kept change", path)
            subprocess.run(["harness/item", "park", ITEM], cwd=self.root, check=True, capture_output=True)
        write(Path(self.root, "main-file"), "from main\n")
        paths = ["main-file"]
        if conflict:
            write(Path(self.root, conflict), contents[1])
            paths.append(conflict)
        main = self.commit(self.root, "advance main", *paths)
        if current:
            git(self.root, "branch", "-f", self.branch, main)
        return prior if kept else None, main

    def test_large_api_docs_rebase_handoff_uses_read_only_diff(self):
        from test_api_docs_merge import entry, text

        root = Path(self.root)
        driver_path = "tools/api-docs-merge"
        shutil.copy2(Path(ROOT, driver_path), root / driver_path)
        write(root / ".gitattributes", "api-docs/*.json merge=nashi-api-docs\n")
        names = [f"member{i}" for i in range(40)]
        base = text([entry(name) for name in names])
        main = text([entry(name, declaration="func " + name + "(" + "x" * 4096 + ")",
                           area="Foundation/Main") for name in names])
        replayed = text([entry(name, area="Foundation/Item") for name in names])
        write(root / self.protected, base)
        self.commit(root, "install API merge driver", ".gitattributes", self.protected, driver_path)
        subprocess.run([driver_path, "--register"], cwd=root, check=True, capture_output=True)
        self.advance(conflict=self.protected, contents=(replayed, main))
        self.scenario({"implementer": {"turns": [dict(resolve="owned", resolution=main,
                                                        sides=[base, main, replayed], diffSize=131072)]}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(git(root, "show", f"main:{self.protected}"), main)
        first = self.calls()[0]
        self.assertEqual(first["mode"], "fresh")
        for name in names:
            self.assertIn(f'conflict: the entry {{"name": "{name}"', first["task"])

    def test_multi_million_character_diff_stays_in_read_only_file(self):
        path = "Sources/demo.txt"
        main = "main-side text " * 250000 + "\n"
        _, onto = self.advance(conflict=path, contents=("item side\n", main))
        expected = subprocess.check_output(["git", "diff", "--no-ext-diff", "--no-textconv",
                                            "--no-renames", "--no-color", onto + "^", onto,
                                            "--", path], cwd=self.root)
        self.scenario({"implementer": {"turns": [dict(resolve="owned", diffSize=3000000,
                                                        diffSHA256=hashlib.sha256(expected).hexdigest())]}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        task = self.calls()[0]["task"]
        self.assertNotIn("main-side text", task)
        self.assertLess(len(task), 10000)

    def test_park_removes_the_rest_of_a_worktree_git_has_forgotten(self):
        # A build still writing while git removes the worktree makes it leave a directory it no longer knows.
        for command, kept in (("park", True), ("abandon", False)):
            with self.subTest(command=command):
                subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
                git(self.root, "worktree", "remove", "--force", str(self.wt))
                write(self.wt / ".build/out/late.d", "late\n")
                subprocess.run(["harness/item", command, ITEM], cwd=self.root, check=True, capture_output=True)
                self.assertFalse(self.wt.exists())
                self.assertEqual(bool(git(self.root, "branch", "--list", self.branch).strip()), kept)

    def test_park_survives_a_removal_that_git_leaves_unfinished(self):
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        real = shutil.which("git")
        bin_dir = Path(self.root, "late-writer")
        write(bin_dir / "git", f"""#!/bin/sh
"{real}" "$@"
code=$?
case " $* " in *" worktree remove "*) mkdir -p "{self.wt}/.build" && echo late > "{self.wt}/.build/late.d"; exit 255 ;; esac
exit $code
""", 0o755)
        env = dict(os.environ, PATH=f"{bin_dir}:{os.environ['PATH']}")
        subprocess.run(["harness/item", "park", ITEM], cwd=self.root, check=True, capture_output=True, env=env)
        self.assertFalse(self.wt.exists())
        self.assertTrue(git(self.root, "branch", "--list", self.branch).strip())

    def test_park_keeps_a_worktree_that_git_refuses_to_remove(self):
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        write(self.wt / "unsaved", "work\n")
        git(self.root, "worktree", "lock", str(self.wt))
        done = subprocess.run(["harness/item", "park", ITEM], cwd=self.root, capture_output=True)
        self.assertNotEqual(done.returncode, 0)
        self.assertEqual((self.wt / "unsaved").read_text(), "work\n")

    def run_kind(self, kind):
        # An item starts with the build of its first Work step's kind (harness/build-kinds.md).
        self.build_label = "make build" if kind in ("baseline", "fuzz", "app") else "NASHI_BUILD_KIND=work make build"
        self.flow_commit = git(self.root, "rev-parse", "main").strip()
        return self.flow("area" if kind == "baseline" else kind, dict(ARGS, kind=kind))

    def events_in_order(self, events):
        log = [line.split(" ", 1)[1] for line in (self.run_dir / "log").read_text().splitlines()]
        labels = {"build": self.build_label, "rebase": "harness/preland-lints --rebase-only ",
                  "oracle": "harness/oracle-request ", "lints": f"harness/preland-lints {ITEM}",
                  "land": f"harness/land {ITEM}"}
        actual = []
        for line in log:
            if line.startswith("agent ") and line.endswith(" start"):
                actual.append(line.split()[1])
            if line.startswith("shell start "):
                command = line.split("] ", 1)[1]
                actual.extend(key for key, label in labels.items() if command.startswith(label))
        self.assertEqual([event for event in actual if event != "build"], [event for event in events if event != "build"])
        self.assertEqual(actual.count("build"), events.count("build"))
        if "build" in events:
            build = actual.index("build")
            # Initial build and area authors run in parallel. Check the barriers on either side.
            before = events[:events.index("build")]
            self.assertEqual(actual[:build][:len(before)], before)
            for next_event in ("oracle", "reviewer"):
                if next_event in actual:
                    self.assertLess(build, actual.index(next_event))
            if events.count("rebase") > before.count("rebase"):
                self.assertLess(build, [i for i, event in enumerate(actual) if event == "rebase"][before.count("rebase")])
            if "spec-author" not in events:
                self.assertEqual(actual, events)

    def assert_rebases(self, *pairs):
        records = [dict(before=before, after=after) for before, after in pairs]
        path = self.run_dir / "meta.json"
        if records:
            meta = json.loads(path.read_text())
            self.assertEqual(meta["id"], ITEM)
            self.assertEqual(meta["flowCommit"], self.flow_commit)
            self.assertEqual(meta["start_rebases"], records)
        elif path.exists():
            self.assertNotIn("start_rebases", json.loads(path.read_text()))
        log = (self.run_dir / "log").read_text().splitlines()
        self.assertEqual([line.split(" ", 1)[1] for line in log if " start rebase " in line],
                         [f"start rebase {before} -> {after}" for before, after in pairs])

    def assert_build(self, main):
        tip, content = (self.run_dir / "first-build").read_text().splitlines()
        self.assertEqual(content, "from main")
        subprocess.run(["git", "merge-base", "--is-ancestor", main, tip], cwd=self.root, check=True)
        return tip

    def normal_route(self, kind):
        return (["spec-author", "probe-author", "oracle"] if kind == "area" else []) + [
            "implementer", "reviewer", "lints", "land"]

    def clean_start(self, kind, branch):
        prior, main = self.advance(kept=branch != "new", current=branch == "current")
        result = self.run_kind(kind)
        self.assertEqual(result["status"], "landed", result)
        tip = self.assert_build(main)
        seen = ["rebase"] if branch == "behind" else []
        self.events_in_order(seen + ["build"] + self.normal_route(kind))
        if seen:
            self.assertNotEqual(tip, prior)
            self.assertEqual(git(self.root, "show", f"{tip}:item-file"), "item\n")
            self.assert_rebases((prior, tip))
        else:
            self.assertEqual(tip, main)
            self.assert_rebases()

    def implementer_calls(self):
        return [call for call in self.calls() if call["role"] == "implementer"]

    def unmet_run(self, *turns):
        """A fix run of a new branch whose implementer answers these turns."""
        self.scenario({"implementer": {"turns": list(turns)}})
        return self.run_kind("fix")

    def moves_main(self, main_path="main-file", main_text="from main\n", **turn):
        return dict(unmet="no Type yet", mainEdits=[[main_path, main_text]], **turn)

    def assert_asked_on_main(self, call, main, unmet="still no Type"):
        self.assertEqual(call["mode"], "continued")
        tip = re.search(r"It now stands on ([0-9a-f]{40}), on main at ([0-9a-f]{40})\. Points left open:\n(.*)\n",
                        call["task"])
        self.assertIsNotNone(tip, call["task"])
        self.assertEqual((tip[2], tip[3]), (main, unmet))
        subprocess.run(["git", "merge-base", "--is-ancestor", main, tip[1]], cwd=self.root, check=True)

    def rebase_records(self):
        return json.loads((self.run_dir / "meta.json").read_text()).get("start_rebases", [])

    def test_unmet_on_an_old_branch_rebases_and_asks_again(self):
        result = self.unmet_run(self.moves_main(), {"unmet": "still no Type"}, {})
        self.assertEqual(result["status"], "landed", result)
        first, probe, moved = self.implementer_calls()
        self.assertEqual(len(self.rebase_records()), 1)
        self.assert_asked_on_main(moved, git(self.root, "log", "-1", "--format=%H", "--grep=concurrent edit",
                                             "main").strip())

    def test_unmet_on_a_current_branch_reaches_review_without_a_rebase(self):
        self.advance(kept=False)
        point = "still no Type"
        verdict = dict(number=1, verdict="open", reason="The required type works.",
                       file="docs/spec/Foundation/Demo.md")
        self.scenario({"implementer": {"turns": [{"unmet": "no Type yet"},
                       {"unmet": point, "write": verdict["file"], "contents": point + "\n"}]},
                       "reviewer": {"output": json.dumps(dict(findings=[], unmetVerdicts=[verdict]))}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["forPlanner"]["openUnmet"][0]["point"], point)
        self.assertEqual(len(self.implementer_calls()), 2)
        self.assert_rebases()

    def test_second_unmet_after_the_rebase_goes_to_review_even_if_main_moved_again(self):
        point = "main lacks it too"
        reason = "The goal requires this type."
        verdict = dict(number=1, verdict="holds", reason=reason)
        self.scenario({"implementer": {"turns": [self.moves_main(), {"unmet": "still no Type"},
                       {"unmet": point, "mainEdits": [["main-file", "moved again\n"]]},
                       {"unmet": point, "noWrite": True}]},
                       "reviewer": {"output": json.dumps(dict(findings=[], unmetVerdicts=[verdict]))}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn(reason, result["reason"])
        self.assertIn("Implementer: " + point, result["reason"])
        self.assertEqual(len(self.implementer_calls()), 4)
        self.assertEqual(len(self.rebase_records()), 1)

    def test_unmet_on_an_old_branch_resolves_the_rebase_conflict_first(self):
        result = self.unmet_run(self.moves_main(self.source, "main side\n", contents="item side\n"),
                                {"unmet": "still no Type", "noWrite": True},
                                {"resolve": "owned"}, {"noWrite": True})
        self.assertEqual(result["status"], "landed", result)
        _, _, owner, moved = self.implementer_calls()
        self.assertTrue(owner["task"].startswith("Resolve this rebase stop"), owner["task"])
        self.assertEqual(owner["phase"], "Start")
        self.assertEqual(moved["phase"], "Work")
        self.assert_asked_on_main(moved, git(self.root, "log", "-1", "--format=%H", "--grep=concurrent edit",
                                             "main").strip())
        self.assertEqual(git(self.root, "show", f"main:{self.source}"), "both sides resolved\n")

    def test_unmet_on_an_old_branch_keeps_uncommitted_work(self):
        wip = "Sources/wip.txt"
        result = self.unmet_run(
            self.moves_main(write=wip, contents="unfinished\n", uncommitted=True),
            {"unmet": "still no Type", "noWrite": True},
            # The repair commits, and its own unmet does not end the run.
            {"resolve": "commit", "write": wip, "unmet": "still no Type"},
            {"unmet": "still no Type", "noWrite": True},
            {"noWrite": True})
        self.assertEqual(result["status"], "landed", result)
        calls = self.implementer_calls()
        self.assertEqual(len(calls), 5)
        self.assertIn(f'uncommitted changes in ["{wip}"]', calls[2]["task"])
        self.assertIn("discard nothing", calls[2]["task"])
        self.assertNotIn("drop any unintended", calls[2]["task"])
        self.assertEqual(git(self.root, "show", f"main:{wip}"), "unfinished\n")

    def refusals(self):
        journal = Path(self.root, "harness/state/dispatch/events.jsonl")
        return [json.loads(line) for line in journal.read_text().splitlines()]

    def refused(self, unmet, **turn):
        return dict(unmet=unmet, hookRefusal="current", noWrite=True, **turn)

    def test_unmet_after_a_hook_refusal_on_an_old_branch_asks_on_main(self):
        first = dict(self.moves_main(), hookRefusal="current")
        result = self.unmet_run(first, self.refused("still no Type"), {})
        self.assertEqual(result["status"], "landed", result)
        _, rule, moved = self.implementer_calls()
        self.assertIn("The hook refused a tool call", rule["task"])
        self.assertEqual(len(self.rebase_records()), 1)
        self.assert_asked_on_main(moved, git(self.root, "log", "-1", "--format=%H", "--grep=concurrent edit",
                                             "main").strip())

    def test_hook_refusal_after_the_rebase_ends_stuck_with_the_rule(self):
        first = dict(self.moves_main(), hookRefusal="current")
        result = self.unmet_run(first, self.refused("still no Type"), self.refused("main lacks it"),
                                self.refused("main lacks it too"))
        last = self.refusals()[-1]
        self.assertEqual((result["status"], result["reason"], result["step_id"]),
                         ("stuck", "main lacks it too\nHook rule: " + last["message"], last["step_id"]))
        self.assertEqual(len(self.implementer_calls()), 4)
        self.assertEqual(len(self.rebase_records()), 1)

    def test_hook_refusal_in_a_repair_of_the_rebase_does_not_end_the_run(self):
        wip = "Sources/wip.txt"
        result = self.unmet_run(
            self.moves_main(write=wip, contents="unfinished\n", uncommitted=True),
            {"unmet": "still no Type", "noWrite": True},
            {"resolve": "commit", "write": wip, "unmet": "still no Type", "hookRefusal": "current"},
            self.refused("still no Type"),
            {"noWrite": True})
        self.assertEqual(result["status"], "landed", result)
        calls = self.implementer_calls()
        self.assertEqual(len(calls), 5)
        self.assertIn("The hook refused a tool call", calls[3]["task"])
        self.assert_asked_on_main(calls[4], git(self.root, "log", "-1", "--format=%H", "--grep=concurrent edit",
                                                "main").strip())

    def test_fix_rebases_kept_branch(self):
        self.clean_start("fix", "behind")

    def test_area_rebases_kept_branch(self):
        self.clean_start("area", "behind")

    def test_fix_skips_new_branch(self):
        self.clean_start("fix", "new")

    def test_area_skips_new_branch(self):
        self.clean_start("area", "new")

    def test_fix_skips_kept_branch_at_main(self):
        self.clean_start("fix", "current")

    def test_area_skips_kept_branch_at_main(self):
        self.clean_start("area", "current")

    def record_work(self):
        archive = Path(self.root, "harness/state/history/Foundation_Demo.1")
        write(archive / "meta.json", json.dumps({"id": ITEM, "workFinished": True}))
        write(archive / "log", "")

    def editable_conflict(self, kind):
        prior, main = self.advance(conflict=self.source)
        self.record_work()
        self.scenario({"implementer": {"turns": [{"resolve": "rebase"}]}})
        result = self.run_kind(kind)
        self.assertEqual(result["status"], "landed", result)
        self.events_in_order(["rebase", "implementer", "build"] + self.normal_route(kind))
        self.assertEqual(self.calls()[0]["phase"], "Start")
        self.assert_owners(self.calls()[1:])
        tip = self.assert_build(main)
        self.assert_rebases((prior, tip))
        first = self.calls()[0]["task"]
        self.assertIn('Your paths are ["Sources/demo.txt"]', first)
        self.assertIn("Run no git rebase command yourself.", first)
        owner, work = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertEqual((owner["mode"], work["mode"]), ("fresh", "continued"))
        self.assertNotIn("Goal of the item:", owner["task"])
        self.assertIn("Goal of the item:", work["task"])
        self.assertEqual(git(self.root, "show", f"{tip}:{self.source}"), "both sides resolved\n")

    def test_fix_repairs_editable_conflict_before_first_build(self):
        self.editable_conflict("fix")

    def test_area_repairs_editable_conflict_before_first_build_and_authors(self):
        self.editable_conflict("area")

    def protected_conflict(self, kind):
        prior, main = self.advance(conflict=self.protected)
        role = "implementer" if kind == "fix" else "spec-author"
        self.scenario({role: {"turns": [{"resolve": "owned"}]}})
        result = self.run_kind(kind)
        self.assertEqual(result["status"], "landed", result)
        route = self.normal_route("area" if kind == "baseline" else kind)
        if kind == "baseline":
            route.remove("implementer")
        self.events_in_order(["rebase", role, "build"] + route)
        tip = self.assert_build(main)
        self.assert_rebases((prior, tip))
        self.assertIn(f'Your paths are ["{self.protected}"]', self.calls()[0]["task"])
        self.assertEqual(git(self.root, "show", f"{tip}:{self.protected}"), "both sides resolved\n")

    def test_fix_resolves_api_docs_conflict_before_build(self):
        self.protected_conflict("fix")

    def test_area_resolves_spec_conflict_before_oracle(self):
        self.protected_conflict("area")

    def test_baseline_resolves_spec_conflict_before_oracle(self):
        self.protected_conflict("baseline")

    def test_area_runs_oracle_on_rebased_tip_after_authors_align_protected_path(self):
        from test_api_docs_merge import entry, text

        root = Path(self.root)
        shutil.copy2(Path(ROOT, "tools/api-docs-merge"), root / "tools")
        write(root / ".gitattributes", "api-docs/*.json merge=nashi-api-docs\n")
        write(root / self.protected, text([entry("demo")]))
        write(root / "harness/oracle-request", '#!/bin/sh\ngit rev-parse HEAD > "$NASHI_RUN_DIR/oracle-tip" || exit $?\n'
              "echo '{\"id\":\"job\"}'\n", 0o755)
        self.commit(root, "use api-docs merge driver fixture", ".gitattributes", self.protected,
                    "tools/api-docs-merge", "harness/oracle-request")
        subprocess.run(["tools/api-docs-merge", "--register"], cwd=self.root, check=True, capture_output=True)
        prior, main = self.advance(conflict=self.protected, contents=(
            text([entry("demo", area="Foundation/Item")]),
            text([entry("demo", area="Foundation/Main")]),
        ))
        self.scenario({"spec-author": {"turns": [{"resolve": "owned",
                       "resolution": text([entry("demo", area="Foundation/Main")])}]}})
        result = self.run_kind("area")
        self.assertEqual(result["status"], "landed", result)
        self.events_in_order(["rebase", "spec-author", "build", "spec-author", "probe-author", "oracle",
                              "implementer", "reviewer", "lints", "land"])
        self.assert_rebases((prior, main))
        self.assertEqual((self.run_dir / "oracle-tip").read_text().strip(), main)

    def driver_refusal(self, kind, malformed):
        from test_api_docs_merge import entry, text

        root = Path(self.root)
        driver_path = "tools/api-docs-merge"
        shutil.copy2(Path(ROOT, driver_path), root / driver_path)
        write(root / ".gitattributes", "api-docs/*.json merge=nashi-api-docs\n")
        base = text([entry("first"), entry("second")])
        main = text([entry("first", area="Foundation/Main"), entry("second", area="Foundation/Main")])
        replayed = text([entry("first"), entry("first")]) if malformed else text([
            entry("first", area="Foundation/Item"), entry("second", area="Foundation/Item"),
        ])
        write(root / self.protected, base)
        self.commit(root, "install API merge driver", ".gitattributes", self.protected, driver_path)
        subprocess.run([driver_path, "--register"], cwd=root, check=True, capture_output=True)
        self.advance(conflict=self.protected, contents=(replayed, main))
        role = "spec-author" if kind == "area" else "implementer"
        merged = text([entry("first", area="Foundation/Main"), entry("second", area="Foundation/Item")])
        duplicate = text([entry("second"), entry("second")])
        self.scenario({role: {"turns": [
            dict(resolve="owned", resolution=duplicate, sides=[base, main, replayed]),
            dict(resolve="owned", resolution=merged, sides=[base, main, replayed]),
        ]}})
        result = self.run_kind(kind)
        self.assertEqual(result["status"], "landed", result)
        first, second = self.calls()[:2]
        self.assertEqual([first["role"], second["role"]], [role, role])
        first, second = first["task"], second["task"]
        self.assertIn("did not write conflict markers", first)
        if malformed:
            self.assertIn("(malformed side)", first)
            self.assertRegex(first, r'\(theirs, [^)]*\): two entries of `symbols` have the identity {"name": "first"')
        else:
            self.assertIn("(conflict of entries)", first)
            for name in ("first", "second"):
                self.assertIn(f'conflict: the entry {{"name": "{name}"', first)
        self.assertRegex(second, r'\(resolution, [^)]*\): two entries of `symbols` have the identity {"name": "second"')
        self.assertEqual(git(root, "show", f"main:{self.protected}"), merged)

    def test_area_entry_conflict_with_reader_retry(self):
        self.driver_refusal("area", False)

    def test_area_malformed_side_with_reader_retry(self):
        self.driver_refusal("area", True)

    def test_fix_entry_conflict_with_reader_retry(self):
        self.driver_refusal("fix", False)

    def test_fix_malformed_side_with_reader_retry(self):
        self.driver_refusal("fix", True)

    def non_json_driver_refusal(self, name, path, base, main, replayed, merged, message):
        root = Path(self.root)
        driver_path = f"tools/{name}-merge"
        shutil.copy2(Path(ROOT, driver_path), root / driver_path)
        write(root / ".gitattributes", f"/{path} merge=nashi-{name}\n")
        write(root / path, base)
        self.commit(root, "install line-oriented merge driver", ".gitattributes", path, driver_path)
        subprocess.run([driver_path, "--register"], cwd=root, check=True, capture_output=True)
        self.advance(conflict=path, contents=(replayed, main))
        self.scenario({"implementer": {"turns": [
            dict(resolve="owned", resolution="missing newline", sides=[base, main, replayed]),
            dict(resolve="owned", resolution=merged, sides=[base, main, replayed]),
        ]}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        first, second = self.calls()[:2]
        self.assertIn(f"{name}-merge refused {path} (merge conflict)", first["task"])
        self.assertIn(message, first["task"])
        self.assertRegex(second["task"], r'\(resolution, [^)]*\): the last line has no newline')
        self.assertEqual(git(root, "show", f"main:{path}"), merged)

    def test_lines_driver_stop_supplies_sides_and_validates_resolution(self):
        self.non_json_driver_refusal("lines", "conformance/TARGET_AREAS.txt",
                                    "a\nb\nc\n", "a\nb\nc\nx\n", "b\na\nc\n", "b\na\nc\nx\n",
                                    "theirs moved lines the base holds")

    def test_appends_driver_stop_supplies_sides_and_validates_resolution(self):
        self.non_json_driver_refusal("appends", "NOTICE", "a\nb\nc\n", "a\nB1\nc\n", "a\nB2\nc\n",
                                    "a\nB1\nB2\nc\n", "both sides changed lines 2 to 2 of the base")

    def test_quarantine_conflict_stops_and_preserves_the_item_change(self):
        root = Path(self.root)
        path = "conformance/quarantine.txt"
        driver_path = "tools/lines-merge"
        shutil.copy2(Path(ROOT, driver_path), root / driver_path)
        write(root / ".gitattributes", f"/{path} merge=nashi-lines\n")
        write(root / path, "a\nb\nc\n")
        self.commit(root, "install quarantine merge driver", ".gitattributes", path, driver_path)
        subprocess.run([driver_path, "--register"], cwd=root, check=True, capture_output=True)
        replayed, main = "b\na\nc\n", "a\nb\nc\nx\n"
        prior, _ = self.advance(conflict=path, contents=(replayed, main))
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(result["reason"], f'cannot resolve ["{path}"]: only conformance tools may edit it')
        self.assertEqual(self.calls(), [])
        self.assertEqual(git(root, "rev-parse", self.branch).strip(), prior)
        self.assertEqual(git(root, "show", f"{self.branch}:{path}"), replayed)
        self.assertEqual(git(root, "show", f"main:{path}"), main)

    def fourth_conflict(self, kind):
        # Advance main after the pre-landing lints on each attempt. Everything
        # after that advance uses the real landing rebase and result.
        land = Path(self.root, "harness/land")
        program = land.read_text()
        inject = """
    source = "Sources/demo.txt"
    with open(source, "a") as stream:
        stream.write("another main change\\n")
    subprocess.run(["git", "commit", "-qm", "advance before actual landing", "--", source], check=True)
"""
        land.write_text(program.replace("def main():\n", "def main():\n" + inject, 1))
        self.commit(self.root, "advance main before every landing", "harness/land")
        prior, main = self.advance(conflict=self.source)
        self.record_work()
        self.scenario({"implementer": {"turns": [{"resolve": "owned"}, {"write": "Sources/work.txt"},
                                                  {"resolve": "owned", "resolution": "second repair\n"},
                                                  {"resolve": "owned", "resolution": "third repair\n"}]}})
        result = self.run_kind(kind)
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "four rebase conflicts in one run"))
        round_events = ["implementer", "reviewer", "lints", "land"]
        self.events_in_order(["rebase", "implementer", "build"] + self.normal_route(kind)
                             + round_events * 2)
        tip = self.assert_build(main)
        self.assert_rebases((prior, tip))
        tasks = [call["task"] for call in self.calls() if call["role"] == "implementer"]
        self.assertEqual([task.count("Run no git rebase command yourself.") for task in tasks], [1, 0, 1, 1])

    def test_fix_counts_start_conflict_toward_landing_limit(self):
        self.fourth_conflict("fix")

    def test_area_counts_start_conflict_toward_landing_limit(self):
        self.fourth_conflict("area")

    def owner_fixture(self, commits, *, landing, kind="area", turns=None, delete_on_main=False):
        root = Path(self.root)
        paths = sorted({path for files, _ in commits for path in files})
        for index, path in enumerate(paths):
            write(root / path, f"base {index}\n")
        write(root / "main-file", "from main\n")
        edits = [(path, f"main {index}\n") for index, path in enumerate(paths)]
        fixture_paths = [*paths, "main-file"]
        if landing == "locked":
            command = ["[ -f ../../.git/advanced-in-check ] && exit 0"]
            command.extend(f"printf %s {shlex.quote(content.rstrip())} > ../../{shlex.quote(path)}"
                           for path, content in edits)
            command.extend(["git -C ../.. commit -qm 'move main during check' -- " + shlex.join(paths),
                            "touch ../../.git/advanced-in-check"])
            makefile = root / "Makefile"
            makefile.write_text(makefile.read_text().replace("check:\n\ttrue", "check:\n\t" + "; ".join(command)))
            fixture_paths.append("Makefile")
        base = self.commit(root, "base", *fixture_paths)
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        stopped = []
        for files, role in commits:
            for path in files:
                write(self.wt / path, f"item {paths.index(path)}\n")
            message = "kept work" + (f"\n\nNashi-Role: {role}" if role else "")
            stopped.append(self.commit(self.wt, message, *files))
        subprocess.run(["harness/item", "park", ITEM], cwd=root, check=True, capture_output=True)
        if not landing:
            for path, content in edits:
                if delete_on_main:
                    (root / path).unlink()
                else:
                    write(root / path, content)
            base = self.commit(root, "advance main", *paths)
        ordinary = ({"spec-author", "probe-author"} if kind in ("area", "baseline") else set())
        if kind != "baseline":
            ordinary.add("implementer")
        scenarios = {role: {"turns": ([{}] if landing and role in ordinary else []) + steps}
                     for role, steps in (turns or {}).items()}
        if landing is True:
            scenarios["reviewer"] = {"turns": [{"mainEdits": edits}]}
        scenarios.setdefault("implementer", {})["write"] = "Sources/work.txt"
        self.scenario(scenarios)
        result = self.run_kind(kind)
        events_file = root / ".git/owner-calls.jsonl"
        events = [json.loads(line) for line in events_file.read_text().splitlines()] if events_file.exists() else []
        return result, events, stopped, base

    def assert_owner_routes(self, events, routes, *, landing):
        phase = "Land" if landing else "Start"
        self.assertEqual(events, [dict(role=role, paths=paths, stopped=commit, phase=phase, session=session)
                                  for role, paths, commit, session in routes])
        log = [line.partition(" ")[2] for line in (self.run_dir / "log").read_text().splitlines()]
        owner_steps = [index for index, line in enumerate(log) if line.startswith("agent ") and line.endswith(" start")]
        continuations = [index for index, line in enumerate(log) if line.startswith("shell start ")
                         and "harness/preland-lints --continue-rebase " in line]
        calls = self.calls()
        self.assertEqual(len(owner_steps), len(calls))
        stop_order = []
        for (role, paths, commit, _), index in zip(routes, [i for i, call in enumerate(calls)
                                                            if call["task"].startswith("Resolve this rebase stop")],
                                                   strict=True):
            task = calls[index]["task"]
            names = json.dumps(paths, separators=(",", ":"))
            self.assertIn(f"commit {commit}. Your paths are {names}.", task)
            self.assertIn("Changes on the main side for your paths:", task)
            for _, others, _, _ in routes:
                for other in set(others) - set(paths):
                    self.assertNotIn(other, task)
            stop_order.append((owner_steps[index], commit))
        return stop_order, continuations

    def owner_paths_case(self, paths, role, *, landing, kind="area", trailer=None):
        resolution = {"resolve": "owned"}
        result, events, stopped, base = self.owner_fixture([(paths, trailer)], landing=landing, kind=kind,
                                                            turns={role: [resolution]})
        self.assertEqual(result["status"], "landed", result)
        continued = landing and (kind != "fix" or role == "implementer")
        route = [(role, paths, stopped[0], "continued" if continued else "fresh")]
        order, continuations = self.assert_owner_routes(events, route, landing=landing)
        self.assertEqual(len(continuations), 1)
        self.assertLess(order[0][0], continuations[0])
        if not landing:
            self.assert_build(base)
        for path in paths:
            self.assertEqual(git(self.root, "show", "main:" + path), "both sides resolved\n")

    def test_start_probe_only_uses_probe_author(self):
        self.owner_paths_case(["conformance/probes/Foundation/Demo/compile.swift"], "probe-author", landing=False)

    def test_large_main_diff_is_readable_by_the_rebase_owner(self):
        main = "main" * 260000
        self.advance(conflict=self.source, contents=("item\n", main + "\n"))
        self.scenario({"implementer": {"turns": [{"resolve": "owned", "mainDiff": main}, {}]}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        owner, = [call for call in self.calls() if call["task"].startswith("Resolve this rebase stop")]
        match = re.search(r"Changes on the main side for your paths: read (.+)", owner["task"])
        self.assertIsNotNone(match)
        self.assertFalse(Path(match[1]).exists())

    def test_land_probe_only_uses_probe_author(self):
        self.owner_paths_case(["conformance/probes/Foundation/Demo/compile.swift"], "probe-author", landing=True)

    def test_fix_start_probe_only_uses_probe_author(self):
        self.owner_paths_case(["conformance/probes/Foundation/Demo/compile.swift"], "probe-author",
                              landing=False, kind="fix")

    def test_fix_landing_probe_only_uses_probe_author(self):
        self.owner_paths_case(["conformance/probes/Foundation/Demo/compile.swift"], "probe-author",
                              landing=True, kind="fix")

    def test_start_legacy_source_without_work_uses_spec_author(self):
        self.owner_paths_case([self.source], "spec-author", landing=False)

    def test_land_legacy_source_without_work_uses_spec_author(self):
        self.owner_paths_case([self.source], "spec-author", landing=True, kind="baseline")

    def test_land_source_after_work_uses_implementer(self):
        self.owner_paths_case(["Sources/second.txt"], "implementer", landing=True)

    def test_commit_hook_records_the_session_role_and_rejects_supplied_roles(self):
        root = Path(self.root)
        hook = root / "harness/git-hooks/commit-msg"
        hook.parent.mkdir()
        shutil.copy2(Path(HARNESS, "git-hooks/commit-msg"), hook)
        git(root, "config", "core.hooksPath", "harness/git-hooks")
        write(root / "fixture.txt", "data\n")
        git(root, "add", "--", "fixture.txt")
        message = "[M4][harness] Record fixture role\n\nExercise the commit hook."
        env = dict(scratch_env(), NASHI_AGENT_SESSION="1", NASHI_ROLE="spec-author")
        refused = subprocess.run(["git", "commit", "-qm", message + "\n\nNashi-Role: implementer"],
                                 cwd=root, env=env, capture_output=True, text=True)
        self.assertEqual(refused.returncode, 1)
        self.assertEqual(refused.stderr.strip(), "commit-msg: Nashi-Role is reserved for the session's role")
        subprocess.run(["git", "commit", "-qm", message], cwd=root, env=env, check=True, capture_output=True)
        self.assertEqual(git(root, "show", "-s", "--format=%(trailers:key=Nashi-Role,valueonly)"),
                         "spec-author\n\n")
        subprocess.run(["git", "commit", "--allow-empty", "-qm", message], cwd=root, env=scratch_env(),
                       check=True, capture_output=True)
        self.assertEqual(git(root, "show", "-s", "--format=%(trailers:key=Nashi-Role,valueonly)").strip(), "")

    def test_commit_role_overrides_finished_work_at_landing(self):
        self.owner_paths_case(["Sources/second.txt"], "spec-author", landing=True, trailer="spec-author")

    def backlog_replay(self, *, landing, conflict, other_conflict=False, advance=True):
        root = Path(self.root)
        backlog = self.backlog()
        expected = backlog
        if advance:
            expected = (backlog.replace("# Backlog", "# Planner edit") if conflict
                        else backlog + "\n# Planner addition\n")
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        write(self.wt / "BACKLOG.md", backlog.replace("# Backlog", "# Worker edit"))
        self.commit(self.wt, "backlog only", "BACKLOG.md")
        write(self.wt / "BACKLOG.md", backlog.replace("# Backlog", "# Another worker edit"))
        write(self.wt / "kept-file", "kept\n")
        paths = ["BACKLOG.md", "kept-file"]
        if other_conflict:
            write(self.wt / self.source, "item source\n")
            paths.append(self.source)
        self.commit(self.wt, "mixed work", *paths)
        if advance:
            write(root / "main-file", "from main\n")
            write(root / "BACKLOG.md", expected)
            if other_conflict:
                write(root / self.source, "planner source\n")
            main = self.commit(root, "advance main", "main-file", "BACKLOG.md",
                               *([self.source] if other_conflict else []))
        if other_conflict:
            self.scenario({"implementer": {"turns": [
                {"resolve": "owned", "resolution": "resolved source\n"}, {"write": "Sources/work.txt"},
            ]}})
        if landing:
            ran = subprocess.run(["harness/land", ITEM], cwd=root,
                                 env=dict(scratch_env(), NASHI_REBASE_OWNERS="1"),
                                 check=True, capture_output=True, text=True)
            self.assertEqual(json.loads(ran.stdout)["status"], "merged")
            self.assertEqual(self.calls(), [])
        else:
            result = self.run_kind("fix")
            self.assertEqual(result["status"], "landed", result)
            first_build = self.assert_build(main)
            self.assertEqual(git(root, "show", f"{first_build}:BACKLOG.md"), expected)
        self.assertEqual(git(root, "show", "main:BACKLOG.md"), expected)
        self.assertEqual(git(root, "show", "main:kept-file"), "kept\n")
        self.assertEqual(git(root, "log", "--format=%s", "--", "kept-file"), "mixed work\n")
        self.assertNotIn("backlog only", git(root, "log", "--format=%s"))
        calls = [c for c in self.calls() if c["task"].startswith("Resolve this rebase stop")]
        self.assertEqual([c["role"] for c in calls], ["implementer"] if other_conflict else [])
        if other_conflict:
            self.assertIn('Your paths are ["Sources/demo.txt"]', calls[0]["task"])
            self.assertEqual(git(root, "show", "main:Sources/demo.txt"), "resolved source\n")

    def test_start_discards_conflicting_backlog_edits_without_an_owner(self):
        self.backlog_replay(landing=False, conflict=True)

    def test_landing_discards_conflicting_backlog_edits_without_an_owner(self):
        self.backlog_replay(landing=True, conflict=True)

    def test_landing_discards_backlog_edits_when_main_is_already_an_ancestor(self):
        self.backlog_replay(landing=True, conflict=False, advance=False)

    def test_worker_commit_hook_checks_the_proposed_backlog_entry(self):
        root = Path(self.root)
        hook = root / "harness/git-hooks/commit-msg"
        hook.parent.mkdir()
        shutil.copy2(Path(HARNESS, "git-hooks/commit-msg"), hook)
        self.commit(root, "install fixture commit hook", "harness/git-hooks/commit-msg")
        git(root, "config", "core.hooksPath", "harness/git-hooks")
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        write(self.wt / "BACKLOG.md", "# Worker edit\n")
        write(self.wt / "kept-file", "kept\n")
        git(self.wt, "add", "--", "BACKLOG.md", "kept-file")
        message = "[M4][harness] Exercise commit hook\n\nCheck worker paths."
        env = dict(scratch_env(), NASHI_AGENT_SESSION="1", NASHI_ROLE="implementer")
        for paths in ([], ["--", "BACKLOG.md", "kept-file"]):
            refused = subprocess.run(["git", "commit", "-qm", message, *paths], cwd=self.wt,
                                     env=env, capture_output=True, text=True)
            self.assertEqual(refused.returncode, 1)
            self.assertEqual(refused.stderr.strip(),
                             "commit-msg: BACKLOG.md is the planner's file. Workers may not commit it.")
        subprocess.run(["git", "commit", "-qm", message, "--", "kept-file"], cwd=self.wt,
                       env=env, check=True, capture_output=True)
        self.assertEqual(git(self.wt, "show", "HEAD:BACKLOG.md"), self.backlog())

    def test_start_discards_clean_backlog_edits_without_an_owner(self):
        self.backlog_replay(landing=False, conflict=False)

    def test_start_routes_another_path_after_discarding_the_backlog_conflict(self):
        self.backlog_replay(landing=False, conflict=True, other_conflict=True)

    def test_land_spec_file_uses_spec_author(self):
        self.owner_paths_case([self.protected], "spec-author", landing=True)

    def test_land_after_check_releases_main_lock_before_asking_the_owner(self):
        result, events, stopped, _ = self.owner_fixture([([self.protected], None)], landing="locked",
                                                        turns={"spec-author": [{"resolve": "owned", "tryLock": True}]})
        self.assertEqual(result["status"], "landed", result)
        order, continuations = self.assert_owner_routes(
            events, [("spec-author", [self.protected], stopped[0], "continued")], landing=True)
        log = [line.partition(" ")[2] for line in (self.run_dir / "log").read_text().splitlines()]
        attempts = [index for index, line in enumerate(log) if line == f"shell start [.] harness/land {ITEM}"]
        self.assertEqual(len(attempts), 2)
        self.assertEqual(len(continuations), 1)
        self.assertLess(attempts[0], order[0][0])
        self.assertLess(order[0][0], continuations[0])
        self.assertLess(continuations[0], attempts[1])

    def owner_multiple_stops(self, landing):
        memo, probe, source = self.protected, "conformance/probes/Foundation/Demo/compile.swift", "Sources/second.txt"
        result, events, stopped, _ = self.owner_fixture(
            [([memo, probe], None), ([source], "implementer")], landing=landing,
            turns={"spec-author": [{"resolve": "owned", "rejectWrite": probe}],
                   "probe-author": [{"resolve": "owned"}], "implementer": [{"resolve": "owned"}]})
        self.assertEqual(result["status"], "landed", result)
        mode = "continued" if landing else "fresh"
        order, continuations = self.assert_owner_routes(events, [
            ("spec-author", [memo], stopped[0], mode),
            ("probe-author", [probe], stopped[0], mode),
            ("implementer", [source], stopped[1], mode),
        ], landing=landing)
        self.assertEqual(len(continuations), 2)
        first, second, third = [index for index, _ in order]
        self.assertLess(first, second)
        self.assertLess(second, continuations[0])
        self.assertLess(continuations[0], third)
        self.assertLess(third, continuations[1])

    def test_start_mixed_owners_and_later_stop(self):
        self.owner_multiple_stops(False)

    def test_land_mixed_owners_and_later_stop(self):
        self.owner_multiple_stops(True)

    def owner_holdout_explanation(self, *, landing, repeats):
        write(Path(self.root, HELD), "// private fixture\n")
        self.commit(self.root, "set up private fixture", HELD)
        name = Path(HELD).stem
        refusal = {"unmet": f"The conflict concerns {name}."}
        correction = refusal if repeats else {"resolve": "owned"}
        result, events, stopped, _ = self.owner_fixture(
            [([self.protected], None)], landing=landing,
            turns={"spec-author": [refusal, correction]})
        self.assertEqual(result["status"], "stuck" if repeats else "landed", result)
        if repeats:
            self.assertTrue(result["reason"].endswith("the worker's explanation named a private probe"))
        notice = "The answer named a holdout probe. Say the same by area only."
        retry, = [call for call in self.calls() if notice in call["task"]]
        self.assertEqual(retry["role"], "spec-author")
        self.assertEqual(retry["mode"], "continued")
        route = dict(role="spec-author", paths=[self.protected], stopped=stopped[0],
                     phase="Land" if landing else "Start")
        self.assertEqual(events, [dict(route, session="continued" if landing else "fresh"),
                                  dict(route, session="continued")])
        log = (self.run_dir / "log").read_text()
        continuations = [line for line in log.splitlines()
                         if " shell start [.] harness/preland-lints --continue-rebase " in line]
        self.assertEqual(len(continuations), 0 if repeats else 1)
        self.assertEqual(log.count(notice), 2 if repeats else 1)
        self.assertNotIn(name, log)
        self.assertNotIn(name, (self.run_dir / "result.json").read_text())

    def test_start_rebase_owner_corrects_holdout_explanation(self):
        self.owner_holdout_explanation(landing=False, repeats=False)

    def test_landing_rebase_owner_repeats_holdout_explanation(self):
        self.owner_holdout_explanation(landing=True, repeats=True)

    def owner_stops_run(self, landing, *, refuses):
        reason = "the public interface has incompatible intents"
        turns = {"spec-author": [{"unmet": reason}] if refuses else [{}, {}]}
        result, events, stopped, _ = self.owner_fixture([([self.protected], None)], landing=landing, turns=turns)
        self.assertEqual(result["status"], "stuck", result)
        expected = (f'spec-author could not resolve ["{self.protected}"]\n{reason}' if refuses else
                    f'spec-author left conflict markers twice in ["{self.protected}"]')
        self.assertEqual(result["reason"], expected)
        routes = [("spec-author", [self.protected], stopped[0], "continued" if landing else "fresh")]
        if not refuses:
            routes.append(("spec-author", [self.protected], stopped[0], "continued"))
        _, continuations = self.assert_owner_routes(events, routes, landing=landing)
        self.assertEqual(continuations, [])
        prompts = [call["task"] for call in self.calls() if call["task"].startswith("Resolve this rebase stop")]
        self.assertNotIn("Conflict markers remain.", prompts[0])
        if not refuses:
            self.assertIn("Conflict markers remain.", prompts[1])
        self.assertEqual(git(self.wt, "symbolic-ref", "--short", "HEAD").strip(), self.branch)
        self.assertEqual(git(self.wt, "status", "--porcelain"), "")

    def test_start_four_stops_count_as_one_rebase(self):
        paths = [f"Sources/owned{index}.txt" for index in range(4)]
        result, events, stopped, _ = self.owner_fixture(
            [([path], "implementer") for path in paths], landing=False,
            turns={"implementer": [{"resolve": "owned"} for _ in paths]})
        self.assertEqual(result["status"], "landed", result)
        order, continuations = self.assert_owner_routes(events, [
            ("implementer", [path], commit, "fresh" if index == 0 else "continued")
            for index, (path, commit) in enumerate(zip(paths, stopped))
        ], landing=False)
        self.assertEqual(len(continuations), 4)
        for index, (owner, _) in enumerate(order):
            self.assertLess(owner, continuations[index])
            if index:
                self.assertLess(continuations[index - 1], owner)

    def test_product_item_stops_on_protected_path(self):
        path = "tools/protected"
        result, events, commits, main = self.owner_fixture([([path], None)], landing=False, kind="fix")
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f'cannot resolve ["{path}"]: workers may edit it only in a harness item'))
        self.assertEqual(events, [])
        self.assertEqual(self.calls(), [])
        self.assertEqual(git(self.root, "rev-parse", "main").strip(), main)
        self.assertEqual(git(self.wt, "rev-parse", "HEAD").strip(), commits[0])
        self.assertEqual(git(self.wt, "symbolic-ref", "--short", "HEAD").strip(), self.branch)
        self.assertEqual(git(self.wt, "status", "--porcelain"), "")

    def test_unlisted_path_uses_available_trailer_role(self):
        self.owner_paths_case(["docs/unlisted.md"], "spec-author", landing=False, trailer="spec-author")

    def test_unlisted_path_without_trailer_uses_implementer(self):
        self.owner_paths_case(["docs/unlisted.md"], "implementer", landing=False)

    def test_unlisted_path_with_unavailable_trailer_uses_implementer(self):
        self.owner_paths_case(["docs/unlisted.md"], "implementer", landing=False, kind="fix",
                              trailer="spec-author")

    def test_fix_routes_source_declarations_and_memo_to_implementer(self):
        self.owner_paths_case([self.source, "docs/spec/Foundation/Demo.md"], "implementer",
                              landing=False, kind="fix", trailer="spec-author")

    def test_judged_conflicts_take_main_for_every_shape_before_oracle(self):
        root = Path(self.root)
        changed = "conformance/goldens/Foundation/Demo/changed.json"
        added = "conformance/goldens/Foundation/Demo/added.json"
        deleted_main = "conformance/goldens/Foundation/Demo/deleted-main.json"
        deleted_item = "conformance/goldens/Foundation/Demo/deleted-item.json"
        lists = ("conformance/PASSING.txt", "conformance/VARYING.txt", "conformance/STATUS.json")
        oracle = "harness/oracle-request"
        write(root / oracle, '#!/bin/sh\ngit rev-parse HEAD > "$NASHI_RUN_DIR/oracle-tip" || exit $?\n'
              "echo '{\"id\":\"job\"}'\n", 0o755)
        for path in (changed, deleted_main, deleted_item, *lists):
            write(root / path, "base\n")
        self.commit(root, "seed judged files", oracle, changed, deleted_main, deleted_item, *lists)
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        for path in (changed, added, deleted_main, *lists):
            write(self.wt / path, "item\n")
        (self.wt / deleted_item).unlink()
        prior = self.commit(self.wt, "item judged files", changed, added, deleted_main, deleted_item, *lists)
        subprocess.run(["harness/item", "park", ITEM], cwd=root, check=True, capture_output=True)
        for path in (changed, added, deleted_item, *lists):
            write(root / path, "main\n")
        (root / deleted_main).unlink()
        write(root / "main-file", "from main\n")
        main = self.commit(root, "main judged files", "main-file", changed, added, deleted_main, deleted_item, *lists)

        result = self.run_kind("area")
        self.assertEqual(result["status"], "landed", result)
        self.assert_rebases((prior, main))
        self.assertEqual([call["role"] for call in self.calls()],
                         ["spec-author", "probe-author", "implementer", "reviewer"])
        self.assertEqual((self.run_dir / "oracle-tip").read_text().strip(), main)
        for path in (changed, added, deleted_item, *lists):
            self.assertEqual(git(root, "show", f"main:{path}"), "main\n")
        self.assertEqual(git(root, "ls-tree", "main", "--", deleted_main), "")

    def test_a_mechanical_stop_before_a_record_file_stop_counts_toward_the_four(self):
        commits = [([f"conformance/goldens/{ITEM}/replay.json"], None), (["docs/record.md"], None)]
        # Three of the four are used up before this run's one rebase.
        run_kind = self.run_kind
        self.build_label = "NASHI_BUILD_KIND=work make build"
        self.run_kind = lambda kind: self.flow(kind, dict(ARGS, kind=kind, startup={"conflicts": 3}))
        try:
            result, _, _, _ = self.owner_fixture(commits, landing=False, kind="fix")
        finally:
            self.run_kind = run_kind
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "four rebase conflicts in one run"))

    def test_judged_conflict_during_landing_refreshes_the_area_oracle(self):
        affected = "Foundation/Other"
        path = f"conformance/goldens/{affected}/replay.json"
        result, events, _, _ = self.owner_fixture([([path], None)], landing=True)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(events, [])
        self.assertEqual(git(self.root, "show", f"main:{path}"), "main 0\n")
        log = (self.run_dir / "log").read_text().splitlines()
        phases = [event for line in log if (event := line.partition(" ")[2]).startswith("phase ")]
        self.assertEqual(phases, ["phase Start", "phase Spec and probes", "phase Oracle",
                                  "phase Work", "phase Review", "phase Land", "phase Oracle",
                                  "phase Review", "phase Land"])
        command = "] harness/oracle-request --area "
        requests = [event.split(command, 1)[1] for line in log if
                    (event := line.partition(" ")[2]).startswith("shell start ") and command in event]
        self.assertEqual(requests, [ITEM, ITEM, affected])

    def test_fix_landing_refreshes_goldens_from_its_oracle_requests(self):
        root = Path(self.root)
        area, other = "Foundation/Other", "Foundation/Second"
        path = f"conformance/goldens/{area}/replay.json"
        write(root / path, "base\n")
        oracle = "harness/oracle-request"
        write(root / oracle, '#!/bin/sh\nprintf "%s\\n" "$2" >> "$NASHI_RUN_DIR/oracle-areas" || exit $?\n'
              "echo '{\"id\":\"job\"}'\n", 0o755)
        commit_goldens = "harness/commit-goldens"
        write(root / commit_goldens, f"""#!/bin/sh
[ "$2" = "{area}" ] || exit 0
case "$(cat {path})" in
  base) answer=item ;;
  main) answer=refreshed ;;
  *) exit 2 ;;
esac
printf '%s\\n' "$answer" > {path} || exit $?
git commit -qm "oracle observed $answer" -- {path}
""", 0o755)
        self.commit(root, "seed fix oracle fixture", path, oracle, commit_goldens)
        self.scenario({
            "implementer": {"turns": [{"probeFindings": ["Refresh oracle coverage"]}, {}]},
            "probe-author": {"areas": [area, other]},
            "reviewer": {"turns": [{"mainEdits": [[path, "main\n"]]}]},
        })

        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual((self.run_dir / "oracle-areas").read_text().splitlines(), [area, other, area, other])
        self.assertEqual(git(root, "show", f"main:{path}"), "refreshed\n")
        self.assertEqual([call["role"] for call in self.calls()],
                         ["implementer", "probe-author", "implementer", "reviewer", "reviewer"])

    def test_known_gaps_keeps_both_appended_entries(self):
        root = Path(self.root)
        path = "docs/known-gaps.md"
        shutil.copy2(Path(ROOT, "tools/appends-merge"), root / "tools")
        shutil.copy2(Path(ROOT, ".gitattributes"), root)
        base = "# Known gaps\n\n- 2026-12-01 Existing entry\n  - Existing detail\n"
        write(root / path, base)
        self.commit(root, "seed known gaps", path, ".gitattributes", "tools/appends-merge")
        subprocess.run(["tools/appends-merge", "--register"], cwd=root, check=True, capture_output=True)
        main_entry = "- 2026-12-13 Main entry\n  - Main detail\n"
        item_entry = "- 2026-12-14 Item entry\n  - Item detail\n"
        prior, main = self.advance(conflict=path, contents=(base + item_entry, base + main_entry))
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        self.assert_rebases((prior, self.assert_build(main)))
        self.assertEqual(git(root, "show", f"main:{path}"), base + main_entry + item_entry)

    def test_area_gap_files_rebase_without_conflict(self):
        root = Path(self.root)
        item_path = f"docs/known-gaps/{ITEM}.md"
        main_path = "docs/known-gaps/Foundation/Other.md"
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        write(self.wt / item_path, "- Item gap\n")
        prior = self.commit(self.wt, "item area gap", item_path)
        subprocess.run(["harness/item", "park", ITEM], cwd=root, check=True, capture_output=True)
        write(root / main_path, "- Other area gap\n")
        write(root / "main-file", "from main\n")
        main = self.commit(root, "other area gap", main_path, "main-file")
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        self.assert_rebases((prior, self.assert_build(main)))
        self.assertEqual(git(root, "show", f"main:{item_path}"), "- Item gap\n")
        self.assertEqual(git(root, "show", f"main:{main_path}"), "- Other area gap\n")

    def test_malformed_api_docs_replay_gives_owner_the_driver_diagnostic(self):
        from test_api_docs_merge import entry, text

        root = Path(self.root)
        path = self.protected
        shutil.copy2(Path(ROOT, "tools/api-docs-merge"), root / "tools")
        write(root / ".gitattributes", "api-docs/*.json merge=nashi-api-docs\n")
        demo = entry("demo")
        write(root / path, text([demo]))
        self.commit(root, "seed API docs", path, ".gitattributes", "tools/api-docs-merge")
        subprocess.run(["tools/api-docs-merge", "--register"], cwd=root, check=True, capture_output=True)
        from_main, from_item = entry("fromMain"), entry("fromItem")
        prior, main = self.advance(conflict=path, contents=(
            text([demo, from_item, dict(from_item, area="Foundation/Other")]),
            text([demo, from_main]),
        ))
        subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True, capture_output=True)
        followup = "Sources/after-api-docs.txt"
        write(self.wt / followup, "later commit\n")
        old_tip = self.commit(self.wt, "commit after malformed documentation", followup)
        subprocess.run(["harness/item", "park", ITEM], cwd=root, check=True, capture_output=True)
        merged = text([demo, from_main, from_item])
        self.scenario({"spec-author": {"turns": [{"resolve": "owned", "resolution": merged}]}})
        result = self.run_kind("area")
        self.assertEqual(result["status"], "landed", result)
        owner = self.calls()[0]
        self.assertEqual(owner["role"], "spec-author")
        self.assertIn(f'commit {prior}. Your paths are ["{path}"]', owner["task"])
        self.assertRegex(owner["task"], r'api-docs-merge: api-docs/Foundation\.json \(theirs, [^)]+\): '
                         r'two entries of `symbols` have the identity \{"name": "fromItem",')
        self.assert_rebases((old_tip, self.assert_build(main)))
        self.assertEqual(git(root, "show", f"main:{path}"), merged)
        self.assertEqual(git(root, "show", f"main:{followup}"), "later commit\n")

    def test_start_retries_markers_once_and_aborts(self):
        self.owner_stops_run(False, refuses=False)

    def test_land_retries_markers_once_and_aborts(self):
        self.owner_stops_run(True, refuses=False)

    def test_start_preserves_owner_refusal(self):
        self.owner_stops_run(False, refuses=True)

    def test_land_preserves_owner_refusal(self):
        self.owner_stops_run(True, refuses=True)

    def test_land_fix_resolves_spec_conflict_with_implementer(self):
        self.owner_paths_case([self.protected], "implementer", landing=True, kind="fix")

    def test_fix_repairs_dirty_worktree_before_retry_and_build(self):
        prior, main = self.advance()
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        leftover = "Sources/leftover.txt"
        write(self.wt / leftover, "intended change\n")
        self.scenario({"implementer": {"turns": [{"write": leftover, "resolve": "commit"}]}})
        result = self.run_kind("fix")
        self.assertEqual(result["status"], "landed", result)
        self.events_in_order(["rebase", "implementer", "rebase", "build"] + self.normal_route("fix"))
        tip = self.assert_build(main)
        records = json.loads((self.run_dir / "meta.json").read_text())["start_rebases"]
        self.assert_rebases((prior, prior), (records[1]["before"], tip))
        self.assertIn(f'Landing found uncommitted changes in ["{leftover}"]', self.calls()[0]["task"])
        self.assertEqual(git(self.root, "show", f"{tip}:{leftover}"), "intended change\n")

    def test_fix_blocks_on_existing_rebase_even_when_detached_head_contains_main(self):
        prior, main = self.advance()
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        stopped = subprocess.run(["git", "-C", self.wt, "rebase", "--exec", "false", "main"],
                                 capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(stopped.returncode, 1, stopped.stderr)
        detached = git(self.wt, "rev-parse", "HEAD").strip()
        subprocess.run(["git", "-C", self.wt, "merge-base", "--is-ancestor", main, detached], check=True)
        result = self.run_kind("fix")
        self.assertEqual((result["status"], result["reason"]), (
            "blocked", "harness/preland-lints: a git rebase is already in progress in the item worktree",
        ))
        self.events_in_order(["rebase"])
        self.assert_rebases((prior, prior))
        self.assertEqual(git(self.wt, "rev-parse", "HEAD").strip(), detached)
        self.assertTrue((self.wt / git(self.wt, "rev-parse", "--git-path", "rebase-merge").strip()).is_dir())
        git(self.wt, "rebase", "--abort")

    def test_area_blocks_on_merge_driver_error_and_aborts_rebase(self):
        root = Path(self.root)
        write(root / ".gitattributes", f"{self.source} merge=fixture\n")
        self.commit(root, "configure merge driver", ".gitattributes")
        git(root, "config", "merge.fixture.driver", "echo 'fixture driver failed' >&2; exit 129")
        prior, _ = self.advance(conflict=self.source)
        result = self.run_kind("area")
        self.assertEqual(result["status"], "blocked", result)
        self.assertEqual(result["forPlanner"], dict(status="blocked", reason=result["reason"]))
        self.assertIn("fixture driver failed", result["reason"].splitlines())
        self.assertIn("error: failed to execute internal merge", result["reason"].splitlines())
        self.events_in_order(["rebase"])
        self.assert_rebases((prior, prior))
        self.assertEqual(git(self.wt, "symbolic-ref", "HEAD").strip(), f"refs/heads/{self.branch}")
        self.assertEqual(git(self.wt, "status", "--porcelain"), "")
        self.assertFalse((self.wt / git(self.wt, "rev-parse", "--git-path", "rebase-merge").strip()).exists())

    def rebase_error(self, kind):
        prior, _ = self.advance()
        write(Path(self.root, ".git/hooks/pre-rebase"), "#!/bin/sh\necho 'fixture declined' >&2\nexit 1\n", 0o755)
        result = self.run_kind(kind)
        self.assertEqual(result["status"], "stuck", result)
        for line in ("harness/preland-lints: git rebase main failed (exit 128)", "fixture declined",
                     "fatal: The pre-rebase hook refused to rebase."):
            self.assertIn(line, result["reason"].splitlines())
        self.events_in_order(["rebase"])
        self.assert_rebases((prior, prior))
        self.assertEqual(git(self.wt, "symbolic-ref", "HEAD").strip(), f"refs/heads/{self.branch}")
        self.assertEqual(git(self.wt, "status", "--porcelain"), "")
        for state in ("rebase-merge", "rebase-apply"):
            self.assertFalse((self.wt / git(self.wt, "rev-parse", "--git-path", state).strip()).exists())

    def test_fix_reports_git_rebase_error(self):
        self.rebase_error("fix")

    def test_area_reports_git_rebase_error(self):
        self.rebase_error("area")


class PhaseResumeTest(Scratch):
    """Drive the production driver and flows with real Git and deterministic workers."""

    def setUp(self):
        super().setUp()
        self.slug = ITEM.replace("/", "_")
        self.state = Path(self.root, "harness/state")
        self.record = self.state / "phases" / (self.slug + ".json")
        self.run_dir = self.state / "runs" / self.slug
        self.wt = Path(self.root, ".worktrees", self.slug)
        self.source = "Sources/resume.txt"
        self.commit(self.root, self.source, "initial\n")
        for name in ("oracle-request", "commit-goldens"):
            path = "harness/" + name
            script = "#!/bin/sh\nexit 0\n"
            if name == "oracle-request":
                script = ('#!/bin/sh\ncommon=$(git rev-parse --path-format=absolute --git-common-dir) || exit 2\n'
                          '[ ! -e "$common/mac-offline" ] || exit 6\n')
            write(Path(self.root, path), script, 0o755)
            git(self.root, "add", "--", path)
            git(self.root, "commit", "-qm", name, "--", path)
        self.item("start")
        self.commit(str(self.wt), self.source, "branch\n")

    def commit(self, directory, path, data):
        write(Path(directory, path), data)
        git(directory, "add", "--", path)
        git(directory, "commit", "-qm", path, "--", path)

    def item(self, verb):
        subprocess.run(["harness/item", verb, ITEM], cwd=self.root, env=scratch_env(),
                       check=True, capture_output=True, timeout=HANG_LIMIT)

    def block_landing(self):
        path = Path(self.root, "harness/preland-lints")
        path.rename(path.with_name(path.name + "-real"))
        payload = json.dumps(dict(status="error", cause="git-lock", reason="driver unavailable"))
        write(path, '#!/bin/sh\nif [ "$1" = "--rebase-only" ]; then exec harness/preland-lints-real "$@"; fi\n'
                    f"echo '{payload}'\nexit 2\n", 0o755)

    def restore_landing(self):
        path = Path(self.root, "harness/preland-lints")
        path.with_name(path.name + "-real").replace(path)

    def run_item(self, flow, *, goal=ARGS["goal"]):
        start = len(self.calls())
        result = self.flow(flow, dict(ARGS, kind=flow, goal=goal))
        roles = [call["role"] for call in self.calls()[start:]]
        events = [line.partition(" ")[2] for line in (self.run_dir / "log").read_text().splitlines()]
        metadata = json.loads((self.run_dir / "meta.json").read_text())
        self.assertIn("start_phase", metadata, result)
        self.assertEqual(events.count("start from " + metadata["start_phase"] + ": " + metadata["start_reason"]), 1)
        return result["status"], roles, events, metadata

    def prior_review(self, flow):
        self.block_landing()
        self.assertEqual(self.run_item(flow)[0], "blocked")
        self.restore_landing()
        record = self.read_record()
        self.assertEqual(record["completed"]["phase"], "Review")
        self.assertEqual(record["end"], {"kind": "outside", "failure": "harness/preland-lints: driver unavailable"})

    def read_record(self):
        return json.loads(self.record.read_text())

    def assert_lands(self, flow, start, roles, *, goal=ARGS["goal"]):
        status, actual_roles, events, meta = self.run_item(flow, goal=goal)
        self.assertEqual((status, meta["start_phase"], actual_roles), ("landed", start, roles),
                         (self.run_dir / "result.json").read_text())
        self.assertEqual(events.count(f"shell start [.] harness/land {ITEM}"), 1)
        phases = ("Spec and probes", "Oracle", "Work", "Review", "Land") if flow == "area" else ("Work", "Review", "Land")
        skipped = phases[:phases.index(start)]
        reason = meta["start_reason"]
        self.assertEqual([event for event in events if event.startswith("skipped ")],
                         [f"skipped {phase}: {reason}" for phase in skipped])
        if skipped:
            self.assertEqual(reason, self.slug + ".json records completed " + skipped[-1] +
                             "; record exists, goal hash matches, patch-id matches, previous end was outside the item")
        wanted = int(flow == "area" and start in ("Spec and probes", "Oracle"))
        self.assertEqual(sum(event.startswith("shell start") and "harness/oracle-request --area " in event
                             for event in events), wanted)
        return events, meta

    def test_area_review_checkpoint_survives_parking_and_resumes_at_land(self):
        self.prior_review("area")
        original = self.record.read_bytes()
        self.item("park")
        self.assertFalse(self.wt.exists())
        self.assertEqual(self.record.read_bytes(), original)
        self.assert_lands("area", "Land", [])

    def test_goal_cancellation_discards_a_checkpoint_even_if_the_goal_returns(self):
        self.prior_review("fix")
        dispatcher = self.load_script("tools/dispatch")
        dispatcher.record_cancel(ITEM, "fix", self.read_record()["pid"], restart=True)
        self.assertIsNone(self.read_record()["completed"])
        self.item("park")
        self.assert_lands("fix", "Work", ["implementer", "reviewer"])

    def test_fix_review_checkpoint_survives_clean_start_rebase(self):
        self.prior_review("fix")
        old_tip = git(self.wt, "rev-parse", "HEAD").strip()
        self.item("park")
        self.commit(self.root, "unrelated.txt", "main changed\n")
        _, meta = self.assert_lands("fix", "Land", [])
        self.assertEqual(len(meta["start_rebases"]), 1)
        self.assertEqual(meta["start_rebases"][0]["before"], old_tip)
        self.assertNotEqual(meta["start_rebases"][0]["after"], old_tip)

    def test_area_spec_checkpoint_resumes_at_oracle(self):
        offline = Path(self.root, ".git/mac-offline")
        offline.touch()
        status, roles, _, _ = self.run_item("area")
        self.assertEqual((status, roles), ("waiting-for-oracle", ["spec-author", "probe-author"]))
        self.assertEqual(self.read_record()["completed"]["phase"], "Spec and probes")
        offline.unlink()
        self.item("park")
        self.assert_lands("area", "Oracle", ["implementer", "reviewer"])

    def test_area_oracle_checkpoint_resumes_at_work(self):
        self.scenario({"implementer": {"fail": 17}})
        status, roles, _, _ = self.run_item("area")
        self.assertEqual((status, roles), ("stuck", ["spec-author", "probe-author", "implementer", "implementer"]))
        record = self.read_record()
        self.assertEqual(record["completed"]["phase"], "Oracle")
        self.assertEqual(record["end"]["kind"], "outside")
        self.scenario({})
        self.item("park")
        self.assert_lands("area", "Work", ["implementer", "reviewer"])

    def work_checkpoint(self, flow):
        self.scenario({"reviewer": {"output": "invalid"}})
        self.assertEqual(self.run_item(flow)[0], "stuck")
        record = self.read_record()
        self.assertEqual(record["completed"]["phase"], "Work")
        self.assertEqual(record["end"]["kind"], "outside")
        self.scenario({})
        self.item("park")
        self.assert_lands(flow, "Review", ["reviewer"])

    def test_area_work_checkpoint_resumes_at_review(self):
        self.work_checkpoint("area")

    def test_fix_work_checkpoint_resumes_at_review(self):
        self.work_checkpoint("fix")

    def test_findings_mismatch_exhaustion_resumes_at_review(self):
        finding = dict(file="Sources/demo.txt", problem="The count is incorrect.", mustFix=True, where="code")
        self.scenario({"reviewer": {"findings": [finding], "writtenFindings": []}})
        status, roles, _, _ = self.run_item("fix")
        self.assertEqual((status, roles), ("stuck", ["implementer"] + ["reviewer"] * 3))
        self.assertEqual([c["mode"] for c in self.calls() if c["role"] == "reviewer"],
                         ["fresh", "continued", "continued"])
        record = self.read_record()
        self.assertEqual(record["completed"]["phase"], "Work")
        self.assertEqual(record["end"]["kind"], "outside")
        self.scenario({})
        self.item("park")
        self.assert_lands("fix", "Review", ["reviewer"])

    def test_changed_goal_restarts_area(self):
        self.prior_review("area")
        self.item("park")
        self.assert_lands("area", "Spec and probes", ["spec-author", "probe-author", "implementer", "reviewer"],
                          goal=ARGS["goal"] + " again")

    def test_new_commit_restarts_fix(self):
        self.prior_review("fix")
        self.commit(str(self.wt), self.source, "new patch\n")
        self.item("park")
        self.assert_lands("fix", "Work", ["implementer", "reviewer"])

    def test_new_empty_commit_restarts_fix(self):
        self.prior_review("fix")
        git(self.wt, "commit", "--allow-empty", "-qm", "new commit with the same diff")
        self.item("park")
        self.assert_lands("fix", "Work", ["implementer", "reviewer"])

    def test_resolved_conflict_restarts_area(self):
        self.prior_review("area")
        self.item("park")
        self.commit(self.root, self.source, "main\n")
        self.scenario({"implementer": {"turns": [{}, {"resolve": "rebase", "write": self.source}]}})
        self.assert_lands("area", "Spec and probes",
                          ["implementer", "spec-author", "probe-author", "implementer", "reviewer"])
        self.assertEqual(git(self.root, "show", f"main:{self.source}"), "both sides resolved\n")

    def assert_restart_clears_record(self, reason):
        self.item("park")
        pending = "Sources/pending.txt"
        self.scenario({"implementer": {"unmet": "stop before Work ends", "uncommitted": True, "write": pending}})
        start = len(self.calls())
        try:
            status, roles, _, meta = self.run_item("fix")
        finally:
            (self.wt / pending).unlink(missing_ok=True)
        self.assertEqual((status, roles, meta["start_phase"], meta["start_reason"]),
                         ("stuck", ["implementer", "implementer"], "Work", reason))
        first, retry = self.calls()[start:]
        self.assertEqual(retry["mode"], "continued")
        self.assertIsNone(self.read_record()["completed"])
        return first

    def test_missing_record_clears_checkpoint(self):
        self.prior_review("fix")
        self.record.unlink()
        self.assert_restart_clears_record("no phase record")

    def test_unknown_end_clears_checkpoint(self):
        self.prior_review("fix")
        state = self.read_record()
        state["end"] = None
        self.record.write_text(json.dumps(state))
        self.assert_restart_clears_record("the previous run has an unknown end")

    def test_unreadable_record_clears_checkpoint(self):
        self.prior_review("fix")
        self.record.write_bytes(b"\xff")
        self.assert_restart_clears_record("unreadable or inconsistent phase record")

    def test_nonregular_record_clears_checkpoint(self):
        self.prior_review("fix")
        self.record.unlink()
        self.record.mkdir()
        self.assert_restart_clears_record("unreadable or inconsistent phase record")

    def test_item_end_clears_checkpoint_and_hands_failure_back_verbatim(self):
        self.prior_review("fix")
        for failure in ("check-failed: item unit\n  detail", "Goal unmet: exact text\ncontinuation",
                        "stuck: the same finding occurred again"):
            with self.subTest(failure=failure):
                state = self.read_record()
                state["end"] = dict(kind="item", failure=failure)
                self.record.write_text(json.dumps(state))
                first = self.assert_restart_clears_record("the previous run ended as item")
                self.assertTrue(first["task"].endswith(
                    f"\nPrevious run's failure:\n{failure}\nITEM: {ITEM}"))
                self.item("start")
                self.scenario({})
                self.prior_review("fix")

    def stuck_over_a_verdict(self):
        """A run that ends stuck as the item's own failure, and the record it leaves."""
        point = "the rates are too far apart"
        verdict = dict(number=1, verdict="holds", reason="The goal requires the rates to match.")
        self.scenario({"implementer": {"unmet": point},
                       "reviewer": {"output": json.dumps(dict(findings=[], unmetVerdicts=[verdict]))}})
        self.assertEqual(self.run_item("fix")[0], "stuck")
        end = self.read_record()["end"]
        tip = git(self.root, "rev-parse", "item/" + self.slug).strip()
        base = git(self.root, "merge-base", "main", tip).strip()
        self.assertEqual((end["kind"], end["given"]["tip"], end["given"]["main"]), ("item", tip, base))
        given_at = datetime.strptime(end["given"]["time"], "%Y-%m-%dT%H:%M:%S%z")
        self.assertLess(abs((datetime.now(timezone.utc) - given_at).total_seconds()), HANG_LIMIT)
        return end

    def next_task_about(self, end):
        """The next run's first implementer task, from the earlier verdict's words on."""
        self.scenario({"implementer": {"unmet": "stop before Work ends"}})
        start = len(self.calls())
        self.run_item("fix")
        task = self.calls()[start]["task"]
        given = end["given"]
        self.assertIn("The failure below is from an earlier run, not from this one. It was given for branch tip "
                      f"{given['tip']} on main {given['main']} at {given['time']}.", task)
        self.assertIn(f"\nPrevious run's failure:\n{end['failure']}\nITEM: {ITEM}", task)
        self.assertIn("such as the pass rates of an area, is judged by the landing and does not belong in `unmet`",
                      task)
        return task.partition("The failure below")[2].partition("\nPrevious run's failure:")[0]

    def test_an_earlier_verdict_on_the_unchanged_tree_is_not_called_a_hint(self):
        said = self.next_task_about(self.stuck_over_a_verdict())
        self.assertIn("The branch, main and the judging files are unchanged since.", said)
        self.assertNotIn("hint to be checked", said)

    def test_an_earlier_verdict_on_a_moved_main_is_a_hint(self):
        end = self.stuck_over_a_verdict()
        self.item("park")
        self.commit(self.root, "unrelated.txt", "main changed\n")
        said = self.next_task_about(end)
        main = git(self.root, "rev-parse", "main").strip()
        self.assertIn(f"main has changed (it is now {main})", said)
        self.assertIn("the branch has changed (its tip is now ", said)
        self.assertIn("it is a hint to be checked and no open finding.", said)
        self.assertNotIn("judging files", said)

    def test_an_earlier_verdict_of_a_changed_judge_is_a_hint(self):
        end = self.stuck_over_a_verdict()
        self.item("park")
        self.commit(self.root, "tools/comparator/rule.txt", "new pass-rate rule\n")
        said = self.next_task_about(end)
        self.assertIn("the judging files have changed: it is a hint to be checked and no open finding.", said)

    def test_every_part_of_the_judge_counts_as_a_judging_file(self):
        driver = self.load_script("harness/run-flow").Driver("fix", ITEM)
        driver.common = self.load_script("harness/flow_common.py")
        driver.previous_failure = "rates too far apart"
        judges = ("Makefile", "Package.swift", "PROMPT.md", ".claude/hooks/new.py", "tools/check", "tools/build",
                  "tools/claudemd-check", "tools/license-check", "tools/comparator/new.py",
                  "harness/holdout-names-check", "harness/check_details.py", "harness/check_worker.py",
                  "conformance/ProbeKit/new", "conformance/SMOKE.txt", "conformance/TARGET_AREAS.txt",
                  "conformance/VARYING.txt", "conformance/quarantine.txt")
        for path, judging in [(path, True) for path in judges] + [("Sources/other.txt", False)]:
            with self.subTest(path=path):
                driver.previous_given = dict(tip=git(self.root, "rev-parse", "item/" + self.slug).strip(),
                                             main=git(self.root, "rev-parse", "main").strip(),
                                             time="2026-01-01T00:00:00Z")
                before = Path(self.root, path)
                self.commit(self.root, path, (before.read_text() if before.exists() else "") + "# changed\n")
                said = driver.previous_failure_text()
                self.assertIn("main has changed (it is now ", said)
                self.assertEqual("the judging files have changed" in said, judging, said)

    def test_an_earlier_verdict_whose_commit_is_gone_is_a_hint(self):
        end = self.stuck_over_a_verdict()
        state = self.read_record()
        state["end"]["given"]["main"] = end["given"]["main"] = "1" * 40
        self.record.write_text(json.dumps(state))
        said = self.next_task_about(end)
        self.assertIn("the judging files could not be compared: it is a hint", said)

    def test_an_earlier_verdict_without_its_tree_is_a_hint(self):
        self.stuck_over_a_verdict()
        state = self.read_record()
        del state["end"]["given"]
        self.record.write_text(json.dumps(state))
        self.scenario({"implementer": {"unmet": "stop before Work ends"}})
        start = len(self.calls())
        self.run_item("fix")
        self.assertIn("does not say for which tip, main or time it was given: it is a hint to be checked",
                      self.calls()[start]["task"])

    def test_output_of_the_running_run_is_handed_over_without_its_age(self):
        path = Path(self.root, "harness/preland-lints")
        path.rename(path.with_name(path.name + "-real"))
        output = Path(self.root, "harness/state/lint-says-no.out")
        write(output, "$ tools/lint-fixture\nlint-says-no\nmake check: FAILED (status 1): tools/lint-fixture\n"
                      "make check: FAILED: tools/lint-fixture\n")
        payload = json.dumps(dict(status="failed", output=str(output)))
        write(path, '#!/bin/sh\nif [ "$1" != "--rebase-only" ] && [ ! -e harness/state/linted ]; then\n'
                    f"    mkdir -p harness/state; touch harness/state/linted; echo '{payload}'; exit 1\nfi\n"
                    'exec harness/preland-lints-real "$@"\n', 0o755)
        # An uncommitted file in the root would hold the landing for its hour.
        git(self.root, "add", "--", "harness/preland-lints", "harness/preland-lints-real")
        git(self.root, "commit", "-qm", "replace the lints", "--", "harness/preland-lints", "harness/preland-lints-real")
        self.run_item("fix")
        repairs = [call["task"] for call in self.calls()
                   if call["role"] == "implementer" and "lint-says-no" in call["task"]]
        self.assertEqual(len(repairs), 1, self.calls())
        self.assertNotIn("from an earlier run", repairs[0])

    def test_fuzz_resume_keeps_the_command_result_for_the_planner(self):
        self.block_landing()
        args = dict(ARGS, kind="fuzz", goal="Run `echo fuzz-result`")
        first = self.flow("fix", args)
        self.assertEqual(first["status"], "blocked", first)
        work = dict(item=ITEM, exit=0, result="fuzz-result")
        self.assertEqual(self.read_record()["completed"]["work_result"], work)
        self.restore_landing()
        self.item("park")
        calls = self.calls()
        second = self.flow("fix", args)
        self.assertEqual((second["status"], second["forPlanner"]), ("landed", work))
        self.assertEqual(self.calls(), calls)
        self.assertIn(" start from Land:", (self.run_dir / "log").read_text())

    def test_malformed_phase_record_entries_all_restart(self):
        for kind in ("fifo", "symlink", "duplicate", "hidden", "case"):
            with self.subTest(kind=kind):
                self.prior_review("fix")
                good = self.record.read_bytes()
                self.record.unlink()
                reason = "unreadable or inconsistent phase record"
                if kind == "fifo":
                    os.mkfifo(self.record)
                elif kind == "symlink":
                    target = self.record.with_name("." + self.record.name)
                    target.write_bytes(good)
                    self.record.symlink_to(target.name)
                elif kind == "duplicate":
                    self.record.write_bytes(b'{"version":1,' + good[1:])
                else:
                    self.record.with_name("." + self.record.name if kind == "hidden"
                                          else self.record.name.upper()).write_bytes(good)
                    reason = "no phase record"
                self.assert_restart_clears_record(reason)
                self.item("start")
                self.scenario({})

    def test_cancelled_checkpoint_can_resume(self):
        self.prior_review("fix")
        state = self.read_record()
        state["end"] = None
        self.record.write_text(json.dumps(state))
        dispatch = self.load_script("tools/dispatch")
        with patch.object(sys, "dont_write_bytecode", True):
            dispatch.record_cancel(ITEM, "fix", state["pid"])
        self.assertEqual(self.read_record()["end"], dict(kind="outside", failure="cancelled by the dispatcher"))
        self.item("park")
        self.assert_lands("fix", "Land", [])

    def legacy_log(self, *, later=False, unfinished=False, unclassified=False, wrong_goal=False):
        date = datetime.now(timezone.utc)
        if later:
            date -= timedelta(days=1)
        else:
            date += timedelta(seconds=3)
        stamp = date.isoformat(timespec="milliseconds").replace("+00:00", "Z")
        args = dict(ARGS, goal="old goal") if wrong_goal else ARGS
        end = dict(item=ITEM, branch="item/" + self.slug, status="stuck" if unclassified else "blocked",
                   reason="driver unavailable")
        events = ["run fix " + json.dumps(args), "phase Start", "phase Work", "agent implementer start",
                  "agent implementer end 1s ok", "phase Review", "agent reviewer start"]
        if not unfinished:
            events += ["agent reviewer end 1s ok", "phase Land"]
        events.append("result " + json.dumps(end))
        write(self.state / "history" / (self.slug + ".1") / "log",
              "".join(f"{stamp} {event}\n" for event in events))

    def test_legacy_log_proves_review(self):
        self.legacy_log()
        self.item("park")
        events, _ = self.assert_lands("fix", "Land", [])
        self.assertEqual(events.count("recovered completed Review from the latest legacy run"), 1)

    def test_unclear_legacy_logs_do_not_create_checkpoints(self):
        for condition in ("later", "unfinished", "unclassified", "wrong_goal"):
            with self.subTest(condition=condition):
                self.record.unlink(missing_ok=True)
                self.legacy_log(**{condition: True})
                self.assert_restart_clears_record("no phase record")
                self.item("start")


class FlowCommandTest(Scratch):
    def test_flow_command_timeout_kills_the_group_and_reaps_the_leader(self):
        with (patch.object(sys, "path", [os.path.join(self.root, "harness"), *sys.path]),
              patch.object(sys, "dont_write_bytecode", True),
              patch.dict(sys.modules),
              patch.dict(os.environ, scratch_env(), clear=True)):
            for helper in ("flow_common", "checkout_env", "holdout_names"):
                sys.modules.pop(helper, None)
            module = self.load_script("harness/run-flow")
            driver = module.Driver("fix", ITEM)
            driver.load()
        driver.run_dir.mkdir(parents=True)
        child = Mock(pid=1234)
        child.wait.side_effect = [subprocess.TimeoutExpired("demo", 8 * 3600), -signal.SIGKILL]
        with (patch.object(subprocess, "Popen", return_value=child) as popen,
              patch.object(os, "kill") as kill):
            result = driver.shell("step", ".", "demo", "Start", capture=True)
        self.assertEqual(popen.call_args.args[0], ["bash", "-c", "demo"])
        self.assertIs(popen.call_args.kwargs["start_new_session"], True)
        kill.assert_called_once_with(-child.pid, signal.SIGKILL)
        self.assertEqual(child.wait.call_args_list, [call(timeout=8 * 3600), call()])  # limit: the call the mock expects
        self.assertEqual(driver.children, {})
        self.assertEqual(result, {"exit": -1, "json": "", "tail": "", "output": ""})

    def test_a_git_command_that_takes_over_ten_seconds_is_waited_for(self):
        with (patch.object(sys, "path", [os.path.join(self.root, "harness"), *sys.path]),
              patch.object(sys, "dont_write_bytecode", True),
              patch.dict(sys.modules),
              patch.dict(os.environ, scratch_env(), clear=True)):
            driver = self.load_script("harness/run-flow").Driver("fix", ITEM)
        slow = Path(self.root, "slow/git")
        write(slow, "#!/bin/sh\nsleep 11\necho rebased\n")  # limit: longer than the ten seconds git once had
        slow.chmod(0o755)
        with patch.dict(os.environ, PATH=f"{slow.parent}:{os.environ['PATH']}"):
            self.assertEqual(driver.start_git(self.root, "rebase", "main", private=True).stdout, "rebased\n")

    def test_slow_first_build_finishes_before_implementation(self):
        run_dir = Path(self.root, "harness/state/runs/Foundation_Demo")
        write(Path(self.root, "Makefile"), 'build:\n\t@sleep 1.5\n\t@echo done > "$$NASHI_RUN_DIR/built"\ncheck:\n\t@true\n')
        git(self.root, "commit", "-qm", "slow first build", "--", "Makefile")
        result = self.flow("fix", ARGS, timeout=HANG_LIMIT)
        self.assertEqual((run_dir / "built").read_text(), "done\n")
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"])
        self.assertEqual(result["status"], "landed", result)
        log = (run_dir / "log").read_text()
        self.assertLess(log.index(" exit 0 [.worktrees/Foundation_Demo] NASHI_BUILD_KIND=work make build\n"),
                        log.index(" agent implementer start\n"))


def load_check():
    with patch.object(sys, "path", sys.path.copy()), patch.object(sys, "dont_write_bytecode", True):
        loader = SourceFileLoader("check", os.path.join(ROOT, "tools/check"))
        check = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(check)
        return check


class CheckSignatureTest(unittest.TestCase):
    """harness/check-signature.md, version 1. Read reports from a synthetic worktree."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.report = self.root / "check.out"
        (self.root / "conformance/probes").mkdir(parents=True)
        (self.root / "conformance/holdout").mkdir()

    def run_signature(self, path):
        return subprocess.run([os.path.join(HARNESS, "check-signature"), path], cwd=self.root,
                              text=True, capture_output=True, timeout=HANG_LIMIT)

    @staticmethod
    def check(records):
        text = "".join(f"$ {command}\n{body}\nmake check: FAILED (status 1): {command}\n"
                       for command, body in records)
        return text + "make check: FAILED: " + "; ".join(command for command, _ in records) + "\n"

    def assert_units(self, units, path=None):
        ran = self.run_signature(path or self.report)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        line, = ran.stdout.splitlines()
        self.assertEqual(json.loads(line), {"units": sorted(units)})

    def assert_invalid(self, path):
        ran = self.run_signature(path)
        self.assertEqual((ran.returncode, ran.stdout), (2, ""))
        self.assertRegex(ran.stderr, r"^check-signature: [^\n]+\n$")

    def test_each_failed_command_contributes_units_and_the_next_report_replaces_them(self):
        conform = "tools/conform --changed Demo"
        tests = "python3 harness/tests/suite.py"
        unit = "conformance/ProbeKit/check-suites Suite"
        reports = [(conform, "RATCHET Demo/One/alpha is listed in PASSING.txt and is now FAIL\n"
                             "RATCHET a holdout probe of Demo/Two that passed no longer passes\n"
                             "OVERFIT Demo/Three: different rates\nconform: Demo/One: summary; FAILED\n"
                             "FAIL regression Demo/1-case.x"),
                   (tests, "FAIL: test_x (Suite.test_x)\nERROR: test_y (Suite.test_y)\nRan 5 tests in 0.2s"),
                   (unit, "Test Case 'Suite.testOne' failed (0.04 seconds)\n"
                          "tests.swift:3: error: Suite.testOne : failed\ncheck-suites: the suite Other did not pass"),
                   ("tools/build --build-tests", "build failed"),
                   ("tools/conform --target-areas", "conform: conformance/TARGET_AREAS.txt no longer lists Demo/Lost, "
                                                    "which it held in commit abc\nDemo/Current")]
        self.report.write_text(self.check(reports))
        self.assert_units([[conform, "Demo/One/alpha"], [conform, "Demo/Two"], [conform, "Demo/Three"],
                           [conform, "Demo/1-case.x"], [tests, "test_x (Suite.test_x)"], [tests, "test_y (Suite.test_y)"],
                           [unit, "Suite.testOne"], [unit, "Other"], ["tools/build --build-tests", "build failed"],
                           ["tools/conform --target-areas", "Demo/Lost"]])
        self.report.write_text(self.check([("tools/conform --goldens", "NO_GOLDEN Demo/One/p: stale")]))
        self.assert_units([["tools/conform --goldens", "Demo/One/p"]])

    def test_a_failure_that_names_nothing_counts_by_its_last_error_line(self):
        check = load_check()
        build, conform = "tools/build --build-tests", "tools/conform --changed Demo"
        timed = "conform: 1 part built and run at once in 75 seconds: 2 builds of 60 seconds"
        traceback = ["Traceback (most recent call last):", '  File "/x/tool", line 1, in <module>', "    main()",
                     "    ^^^^^^"]
        expired = "subprocess.TimeoutExpired: Command '['x']' timed out after {} seconds"
        for name, command, body, expected in (
                ("build time", build, ["error: no member", "Build complete! (0.52 secs)"], ["error: no member"]),
                ("parts", conform, ["conform: the host did not start", timed], ["conform: the host did not start"]),
                ("only progress", build, ["[3/7] Compiling Demo", "Build complete! (0.52 secs)", timed], []),
                ("traceback", build, [*traceback, "ValueError: bad input", "Build complete! (1.20 secs)",
                                      "a later note"], ["ValueError: bad input"]),
                ("source excerpt", build, ["/a/b/F.swift:3:5: error: no member", "3 | x.y", "  |   ^"],
                 ["<path>/F.swift:3:5: error: no member"]),
                ("lint traceback", LINTS[1], ["license-check: first", *traceback, "KeyError: 1", *[
                    "", "During handling of the above exception, another exception occurred:", ""],
                    *traceback, "OSError: /a/b/tmpab12cd34 is gone", "Build complete! (0.52 secs)", timed],
                 ["license-check: first", "OSError: /a/b/tmpab12cd34 is gone"]),
                ("lint progress only", LINTS[1], ["Build complete! (0.52 secs)", timed], []),
                ("timed exception", build, [*traceback, expired.format(600), "Build complete! (1.20 secs)"],
                 [expired.format("<n>")]),
                ("lint timed exception", LINTS[1], [*traceback, expired.format("599.9999847412109"), timed],
                 [expired.format("<n>")])):
            with self.subTest(name=name):
                raw = "\n".join(body)
                rendered = check.failed_output(command, raw, check.HoldoutNames(self.root))
                self.report.write_text(self.check([(command, rendered)]))
                self.assert_units([[command, line] for line in expected] or [[command]])

    def test_a_failed_build_counts_by_its_compile_error_not_by_its_summary(self):
        check = load_check()
        command = "tools/build --build-tests"
        # The shape tools/build prints: every diagnostic, the log's tail, then its summary.
        def output(root, errors, warnings, log):
            found = [f"Sources/Demo/{error}" for error in errors]
            warned = [f"Sources/Demo/Old.swift:{n}:1: warning: unused" for n in range(warnings)]
            tail = [f"$ {root}/bin/swiftc -c {root}/Sources/Demo/{errors[-1].split(':')[0]}",
                    f"{root}/Sources/Demo/{errors[-1]}", "1 | let a = b", "  |         `- error: no", *warned[-1:],
                    "tools/build: error: the module Demo was not built for t: the compiler ended with status 1"]
            summary = (f"tools/build: build failed ({len(found)} errors, {warnings} warnings; "
                       f"log {root}/.build/logs/{log}.log)")
            return "\n".join([*found, *warned, *tail, summary])

        first, second = "A.swift:3:9: error: cannot find 'b' in scope", "B.swift:7:1: error: expected '}'"
        other = "A.swift:3:9: error: cannot find 'c' in scope"
        for name, raw, unit in (
                ("landing", output("/w/item", [first, second], 12, 1790000000000000001), first),
                ("replay in another order and tree", output("/w/.origin-1/main", [second, first], 0, 1790000000000000002),
                 first),
                ("another error with the same counts", output("/w/item", [other, second], 12, 1790000000000000001), other)):
            with self.subTest(name=name):
                rendered = check.failed_output(command, raw, check.HoldoutNames(self.root))
                self.report.write_text(self.check([(command, rendered)]))
                self.assert_units([[command, "Sources/Demo/" + unit]])
        step = "tools/build: error: nothing builds Sources/Demo for the Nashi target; name it in tools/build"
        for name, raw, unit in (
                ("no diagnostic", f"{step}\nx.swift:1:1: warning: unused\ntools/build: build failed (0 errors, 1 warnings; log /w/1.log)",
                 step),
                ("linker", "/w/item/a.o:(.text+0x1234567): undefined reference to `f'\nerror: link command failed\n"
                           "tools/build: error: swift build ended with status 1\n"
                           "tools/build: build failed (0 errors, 0 warnings; log /w/1.log)",
                 "<path>/a.o:(.text+<id>): undefined reference to `f'")):
            with self.subTest(name=name):
                self.report.write_text(self.check([(command, raw)]))
                self.assert_units([[command, unit]])

    def test_a_long_output_gives_the_report_and_the_replay_the_same_units(self):
        check = load_check()
        write(self.root / HELD, "")
        build = "tools/build --build-tests"
        named = f"Sources/Demo/A.swift:1:1: error: no {Path(HELD).stem}"
        first, second = "Sources/Demo/B.swift:3:9: error: no b", "Sources/Demo/C.swift:7:1: error: no c"
        long = [f"$ /w/item/bin/swiftc {'x' * 900}" for _ in range(30)]
        absolute = f"/w/item/{second}"
        step = "tools/build: error: swift build ended with status 1"
        warnings = [f"Sources/Demo/Old.swift:{n}:1: warning: {'w' * 90}" for n in range(300)]
        traceback = ["Traceback (most recent call last):", *['  File "/x", line 1, in f'] * 900]
        lint = LINTS[1]
        expired = f"subprocess.TimeoutExpired: Command '{Path(HELD).stem}' timed out after 600 seconds"
        timeless = "TimeoutError: gave up after <n> seconds"
        expiry = "TimeoutError: gave up after 600 seconds"
        hidden = "sha256:" + hashlib.sha256(expired.replace("600", "<n>").encode()).hexdigest()
        for name, command, lines, expected in (
                ("diagnostics cut off", build, [named, second, first, *long, absolute, step], [first]),
                ("diagnostic across the cut", build, [first, "x" * (20000 - 10)], [first]),
                ("last line cut off", build, [step, *warnings], [step]),
                ("traceback header cut off", build, [*traceback, "ValueError: bad", *warnings[:5]], ["ValueError: bad"]),
                ("exception cut off", build, [*traceback[:3], "ValueError: bad", *warnings], ["ValueError: bad"]),
                ("lint traceback across the cut", lint, ["license-check: first", *traceback, "KeyError: 1"],
                 ["license-check: first", "KeyError: 1"]),
                ("lint traceback cut off", lint, [*traceback[:9], "KeyError: 1", "", *[
                    "During handling of the above exception, another exception occurred:"], "",
                    *traceback, "OSError: 2"], ["OSError: 2"]),
                ("lint header across the cut", lint, [traceback[0], "  " + "x" * 19990, "KeyError: 1"],
                 ["KeyError: 1"]),
                ("timed exception cut off", build, [*traceback, expiry, *warnings], [timeless]),
                ("timed exception after the cut", build, [*traceback, expiry, *warnings[:5]], [timeless]),
                ("lint timed exception cut off", lint, [*traceback, expiry, *warnings],
                 sorted({timeless, *warnings})),
                ("lint timed exception after the cut", lint, [*traceback, expiry], [timeless]),
                ("lint timed exception across the cut", lint, [*traceback[:3], expiry, "y" * (20000 - 10)],
                 [timeless, "y" * (20000 - 10)]),
                ("lint timed exception naming a holdout", lint, [*traceback[:3], expired, *warnings],
                 sorted({hidden, *warnings}))):
            with self.subTest(name=name):
                raw = "\n".join(lines)
                self.assertGreater(len(raw), 20000)
                rendered = check.failed_output(command, raw, check.HoldoutNames(self.root))
                for body in (rendered, check.public_output(command, raw, None)):
                    self.report.write_text(self.check([(command, body)]))
                    self.assert_units([[command, unit] for unit in expected])

    def test_a_suite_counts_only_without_a_named_case(self):
        command = "conformance/ProbeKit/check-suites Suite"
        missing = ("check-suites: the build log shows no result for the suite {}; is its test target still in "
                   "Package.swift? (log /x/build.log)")
        failed = "check-suites: the suite {} did not pass (log /x/build.log)"
        for name, body, names in (
                ("case line", ["check-suites: failed test case Named.testOne", failed.format("Named")],
                 ["Named.testOne"]),
                ("XCTest result", [failed.format("Named"), "Test Case 'Named.testOne' failed (0.1 seconds)"],
                 ["Named.testOne"]),
                ("module-qualified", ["check-suites: failed test case Module.Named.testOne", failed.format("Named")],
                 ["Module.Named.testOne"]),
                ("no result", ["x.swift:1: error: Named.testOne : failed", missing.format("Named")],
                 ["Named.testOne"]),
                ("no case", [failed.format("Silent"), missing.format("Gone")], ["Silent", "Gone"]),
                ("another suite's case", ["check-suites: failed test case Named.testOne", failed.format("Silent"),
                                          failed.format("Name")], ["Named.testOne", "Silent", "Name"])):
            with self.subTest(name=name):
                self.report.write_text(self.check([(command, "\n".join(body))]))
                self.assert_units([[command, unit] for unit in names])

    def test_lint_lines_are_distinct_and_only_failed_commands_count(self):
        body = "license-check: first\nlicense-check: second\nlicense-check: first"
        self.report.write_text(f"$ {LINTS[0]} (exit 0)\nignored\n$ {LINTS[1]} (exit 1)\n{body}\n"
                               f"$ {LINTS[2]} (exit 1)\n\n")
        expected = [[LINTS[1], "license-check: first"], [LINTS[1], "license-check: second"], [LINTS[2]]]
        self.assert_units(expected)
        self.report.write_text(self.check([(LINTS[1], body), (LINTS[2], "")]))
        self.assert_units(expected)

    def test_passing_self_test_chatter_is_ignored_for_line_split_lints(self):
        for command, prefix in ((LINTS[0], "lint-integrity"), (LINTS[1], "license-check")):
            with self.subTest(command=command):
                diagnostic = f"{prefix}: invalid source"
                body = f"...\n{'-' * 70}\nRan 3 tests in 0.013s\n\nOK\n{diagnostic}"
                self.report.write_text(self.check([(command, body)]))
                self.assert_units([[command, diagnostic]])

    def test_lint_self_test_failures_contribute_only_named_cases(self):
        command = LINTS[0]
        failure = "test_first (__main__.SelfTest.test_first)"
        error = "test_second (__main__.SelfTest.test_second)"
        bar, case_bar = "-" * 70, "=" * 70
        body = (f".FE\n{case_bar}\nFAIL: {failure} (input=1)\n{bar}\n"
                f"Traceback (most recent call last):\nAssertionError: expected a diagnostic\n"
                f"{case_bar}\nERROR: {error}\n{bar}\nValueError: bad input\n"
                f"\n{bar}\nRan 3 tests in 0.006s\n\nFAILED (failures=1, errors=1)\n"
                "lint-integrity: the self-test failed")
        expected = [[command, failure], [command, error]]
        self.report.write_text(self.check([(command, body)]))
        self.assert_units(expected)
        check = load_check()
        normalized = check.failed_output(command, body, check.HoldoutNames(self.root))
        self.report.write_text(self.check([(command, normalized)]))
        self.assert_units(expected)

    class DocumentedSelfTest(unittest.TestCase):
        def test_failure(self):
            """A description printed before the traceback."""
            self.fail("The assertion belongs to the test case.")

    def test_lint_self_test_description_contributes_only_the_case_id(self):
        stream = io.StringIO()
        case = self.DocumentedSelfTest("test_failure")
        result = unittest.TextTestRunner(stream=stream).run(unittest.TestSuite([case]))
        self.assertEqual(len(result.failures), 1)
        self.assertIn("\nA description printed before the traceback.\n", stream.getvalue())
        command = LINTS[0]
        raw = stream.getvalue() + "lint-integrity: the self-test failed\n"
        expected = [[command, str(case)]]
        self.report.write_text(self.check([(command, raw)]))
        self.assert_units(expected)
        check = load_check()
        rendered = check.failed_output(command, raw, check.HoldoutNames(self.root))
        self.report.write_text(self.check([(command, rendered)]))
        self.assert_units(expected)

    def test_cut_keeps_all_kinds_of_diagnostic_and_no_partial_units(self):
        check = load_check()
        held = check.HoldoutNames(self.root)
        conform = "tools/conform --smoke conformance/SMOKE.txt"
        targets = "tools/conform --target-areas"
        cases = [
            (conform, ["FAIL Demo/One/p", "conform: Demo/One: summary; FAILED",
                       "conform: Demo/Two: summary; FAILED", "FAIL regression Demo/3-a"],
             ["Demo/One/p", "Demo/Two", "Demo/3-a"]),
            (targets, ["conform: conformance/TARGET_AREAS.txt dropped Demo/First and Demo/Last"],
             ["Demo/First", "Demo/Last"]),
            (check.SUITES, ["Test Case 'S.testA' failed (0.2 seconds)", "X: error: S.testB : reason",
                            "check-suites: failed test case S.testC", "check-suites: the suite S did not pass",
                            "check-suites: the suite T did not pass"],
             ["S.testA", "S.testB", "S.testC", "T"]),
            ("python3 tests", ["FAIL: test_x (Tests)", "ERROR: test_y (Tests)"], ["test_x (Tests)", "test_y (Tests)"]),
            (LINTS[0], ["lint: one", "lint: two", "$ command"], ["lint: one", "lint: two", "$ command"]),
        ]
        records, expected = [], []
        marker = "make check: ... earlier output omitted ..."
        for command, lines, names in cases:
            # A cut through ignored output must not turn its suffix into a failure.
            tail = "FAIL Demo/False/p\nharness/limited: ".ljust(20000, "x")
            body = check.failed_output(command, "\n".join(lines) + "\nharness/limited: ignored " + tail, held)
            self.assertEqual(body, "\n".join((" " if s.startswith("$ ") else "") + s for s in lines)
                             + "\n" + marker + " " + tail)
            records.append((command, body))
            expected.extend([command, name] for name in names)
        self.report.write_text(self.check(records))
        self.assert_units(expected)
        boundary = "FAIL Demo/One/whole: " + "é" * 19995
        self.assertEqual(check.failed_output(conform, "ignored\n" + boundary, held), marker + "\n" + boundary)
        self.assertEqual(check.failed_output(conform, "é" * 20000 + "\n", held), "é" * 20000)

    def test_redaction_covers_only_the_matching_summary_even_with_a_sensitive_area(self):
        check = load_check()
        write(self.root / HELD, "")
        area = "Demo/" + Path(HELD).stem
        probe = area + "/example"
        command = "tools/conform --changed Demo"
        raw = (f"conform: {area}: summary; FAILED\nconform: Demo/Other: summary; FAILED\n"
               + "x" * 20000 + f"\nTRAP {probe}")
        body = check.failed_output(command, raw, check.HoldoutNames(self.root))
        self.assertNotIn(Path(HELD).stem, body)
        area_digest = "sha256:" + hashlib.sha256(area.encode()).hexdigest()
        self.assertEqual(body.splitlines()[0], f"conform: {area_digest}: redacted; FAILED")
        self.report.write_text(self.check([(command, body)]))
        digest = "sha256:" + hashlib.sha256(probe.encode()).hexdigest()
        self.assert_units([[command, digest], [command, "Demo/Other"]])

    def test_sensitive_fields_are_stable_digests_and_malformed_input_is_never_echoed(self):
        write(self.root / HELD, "")
        name = Path(HELD).stem.upper()
        command, line = "run " + name, "FAIL: " + name
        digest = lambda value: "sha256:" + hashlib.sha256(value.encode()).hexdigest()
        self.report.write_text(self.check([(command, line), (LINTS[1], HELD)]))
        self.assert_units([[digest(command), digest(name)], [LINTS[1], digest(HELD)]])
        self.report.write_text(f"$ {command}\n{line}\nmake check: FAILED: {command}\n")
        ran = self.run_signature(self.report)
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr),
                         (2, "", "check-signature: failure summary disagrees with command results\n"))

    def test_quick_lint_report_uses_landing_failure_units_and_requires_completion(self):
        command = "tools/conform --target-areas"
        diagnostic = "conform: conformance/TARGET_AREAS.txt no longer lists Demo/Lost, which it held in commit abc"
        expected = [[command, "Demo/Lost"]]
        self.report.write_text(self.check([(command, diagnostic + "\nDemo/Current")]))
        self.assert_units(expected)
        report = f"preland-lints: report version 2\n$ {command} (exit 1)\n{diagnostic}\nDemo/Current\n"
        self.report.write_text(report + "preland-lints: complete (1 commands)\n")
        self.assert_units(expected)
        for ending in ("", "preland-lints: complete (2 commands)\n"):
            with self.subTest(ending=ending):
                self.report.write_text(report + ending)
                self.assert_invalid(self.report)

    def test_malformed_incomplete_and_duplicate_results_have_no_signature(self):
        valid = self.check([("cmd", "")])
        lint = "".join(f"$ {command} (exit 0)\n\n" for command in LINTS)
        for report in ("", "noise\n", valid[:-1], valid + valid, valid.replace("cmd", "bad\0cmd"),
                       valid.replace("status 1", "status 0"), valid.replace(": cmd\n", ": other\n", 1),
                       self.check([("cmd", "one"), ("cmd", "two")]), lint, lint.replace("exit 0", "exit 2"),
                       "$ lint (exit 1)\n", lint.replace(LINTS[0], LINTS[1]).replace("exit 0", "exit 1")):
            with self.subTest(report=report):
                self.report.write_text(report)
                self.assert_invalid(self.report)
        self.report.write_bytes(b"\xff\n")
        self.assert_invalid(self.report)

    def test_only_explicit_regular_report_is_read(self):
        self.assert_invalid(self.report)
        for filename in (".check.out", "CHECK.OUT"):
            path = self.root / filename
            path.write_text(self.check([(filename, "")]))
            self.assert_units([[filename]], path)
        self.assert_invalid(self.report)
        self.report.symlink_to(self.root / "CHECK.OUT")
        self.assert_invalid(self.report)
        directory = self.root / "directory.out"
        directory.mkdir()
        self.assert_invalid(directory)
        fifo = self.root / "fifo.out"
        os.mkfifo(fifo)
        self.assert_invalid(fifo)
        link = self.root / "link"
        link.symlink_to(self.root)
        self.assert_invalid(link / "CHECK.OUT")
        (self.root / "conformance/probes").rmdir()
        self.assert_invalid(self.root / "CHECK.OUT")


class FailureOriginFixture(Scratch):
    """Real land, failure-origin.md v1 and dispatch-status.md v1 with tiny check commands."""
    command = "tools/conform --changed Foundation"
    lint = "tools/claudemd-check"
    build = "tools/build --build-tests"

    def setUp(self):
        super().setUp()
        self.path = Path(self.root)
        self.wt = self.path / ".worktrees" / ITEM.replace("/", "_")
        self.log = self.path / ".git/replays"
        self.dispatcher = self.load_script("tools/dispatch")
        self.run_dir = Path(self.dispatcher.RUNS, self.wt.name)
        write(self.path / HELD, "")
        write(self.path / "Makefile", "build:\n\t@true\ncheck:\n\t@python3 check.py\n")
        write(self.path / "check.py", """# SPDX-License-Identifier: Apache-2.0
import json, os, sys
from pathlib import Path
queue = Path(os.environ["REPORTS"])
reports = json.loads(queue.read_text())
if reports:
    print(reports.pop(0), end="")
    queue.write_text(json.dumps(reports))
    sys.exit(1)
""")
        self.mark_replay_process()
        for command in (self.command, self.lint, self.build):
            program = command.split()[0]
            write(self.path / program, r"""#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
set -eu
if [ "$*" = "--goldens" ] || [ "$*" = "--target-areas" ] || [ "$*" = "--optional-libraries" ]; then exit 0; fi
if [ "$0" = tools/claudemd-check ] && [ "${FIXTURE_REPLAY:-}" != 1 ]; then exit 0; fi
[ "${PATH%%:*}" = "$PWD/test-bin" ] || exit 2
head=$(git rev-parse HEAD)
branch=$(git rev-parse --abbrev-ref HEAD)
echo "$PWD|$head|$branch|$0${*:+ $*}" >> "$REPLAYS"
case "$0" in
    tools/build) exit "$BUILD_STATUS" ;;
    tools/claudemd-check) echo "missing notice"; exit 1 ;;
esac
if [ "$branch" = HEAD ]; then names=$MAIN_FAILURES; else names=$ITEM_FAILURES; fi
for name in $names; do echo "FAIL Foundation/Demo/$name"; done
if [ -n "$names" ]; then echo "conform: Foundation/Demo: summary; FAILED"; fi
[ -z "$names" ]
""", 0o755)
        git(self.root, "add", "--", "Makefile", "check.py", "tools", "conformance", "harness/failure-origin")
        git(self.root, "commit", "-qm", "stand-ins for the check and its commands")
        self.tip = git(self.root, "rev-parse", "main").strip()

    def report(self, names, lint=False):
        records = [(self.command, "\n".join("FAIL Foundation/Demo/" + name for name in names))]
        if lint:
            records.append((self.lint, "missing notice"))
        return CheckSignatureTest.check(records)

    def run_reports(self, reports, branch="", main="", build=0):
        queue = self.path / ".git/reports"
        queue.write_text(json.dumps(reports))
        with patch.dict(os.environ, REPORTS=str(queue), REPLAYS=str(self.log), BUILD_STATUS=str(build),
                        ITEM_FAILURES=branch, MAIN_FAILURES=main):
            result = self.flow("fix", ARGS)
        self.assertEqual(queue.read_text(), "[]", result)
        self.assertEqual(list(self.wt.parent.glob(".origin-*")), [])
        self.assertNotIn("detached", git(self.root, "worktree", "list", "--porcelain"))
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        return result

class FailureOriginTest(FailureOriginFixture):
    """Each failed unit is replayed and laid to its side."""

    def record_blocked(self, result, now, main, varying):
        expected = {"item": ITEM, "failures": {"main": main, "varying": varying}}
        self.assertEqual(result["status"], "blocked", result)
        self.assertEqual(result["forPlanner"], expected)
        d = self.dispatcher
        d.write_json(d.path("control.json"), {"paused": True})
        with patch.object(d.time, "time", return_value=now):
            d.Loop().tick()
        self.assertEqual(self.backlog(), "# Backlog\n\n" + LINE + "\n")
        self.assertFalse(self.wt.exists())
        self.assertEqual(git(self.root, "rev-parse", "main").strip(), self.tip)
        self.assertEqual(d.Loop().memory["hold"], {ITEM: now + 3600})
        self.assertEqual(self.events()[-1]["status"], "blocked")
        self.assertEqual(d.Loop().inbox()[-1],
                         {"from": ITEM, "forPlanner": expected, "n": len(d.Loop().inbox()), "arrived": now})

    def test_three_runs_blocked_by_main_park_and_report_without_counting_or_repair(self):
        d = self.dispatcher
        fails = {ITEM: d.RUNS_WITHOUT_RESULT - 1}
        d.write_json(d.path("memory.json"), {"fails": fails})
        name = Path(HELD).stem
        digest = "sha256:" + hashlib.sha256((ITEM + "/" + name).encode()).hexdigest()
        for attempt in range(1, 4):
            result = self.run_reports([self.report([name], lint=True)], name, name)
            self.record_blocked(result, attempt * 4000, [[self.lint, "missing notice"], [self.command, digest]], [])
            self.assertEqual(d.Loop().memory["fails"], fails)
            self.assertEqual(len(d.Loop().inbox()), attempt)
            self.assertNotIn(name, json.dumps(d.Loop().inbox()))
            self.assertEqual(git(self.root, "show", f"item/{self.wt.name}:Sources/demo.txt"), "x\n")
        records = list(Path(d.HISTORY).glob(self.wt.name + ".*/*.judge.units.json"))
        self.assertEqual(len(records), 3)
        for record in records:
            self.assertEqual(json.loads(record.read_bytes()), {"units": [[self.lint, "missing notice"], [self.command, digest]]})
            self.assertNotIn(name, record.with_name(record.name.replace(".units.json", ".out")).read_text())
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"])
        self.assertEqual([line.split("|")[-1] for line in self.log.read_text().splitlines()],
                         [self.command, self.lint, self.build, self.command, self.lint] * 3)
        starts = [line.partition(" ")[2] for log in Path(d.HISTORY).glob(self.wt.name + ".*/log")
                  for line in log.read_text().splitlines() if line.partition(" ")[2].startswith("start from ")]
        self.assertEqual(sorted(event.split(":", 1)[0] for event in starts),
                         ["start from Land", "start from Land", "start from Work"])

    def test_main_recheck_waits_for_disk_space_and_load_room(self):
        d = self.dispatcher
        d.write_json(d.path("control.json"), {"paused": True})
        loop = d.Loop()
        now = time.time()
        loop.memory["hold"][ITEM] = now + d.ORACLE_HOLD_S
        hold = dict(id="held-item", units=[[self.command, f"{ITEM}/first"]],
                    tip=self.tip, checked_at=now - d.MAIN_RECHECK_INTERVAL)
        loop.memory["main_holds"][ITEM] = hold.copy()
        with patch.object(d, "start") as start, patch.object(d, "current_load") as load, \
                patch.object(d.shutil, "disk_usage") as disk_usage:
            disk_usage.return_value = Mock(total=100, free=9)
            loop.tick()
            start.assert_not_called()
            load.assert_not_called()
            self.assertEqual(loop.memory["main_holds"][ITEM], hold)

            disk_usage.return_value = Mock(total=100, free=10)
            load.return_value = {"room": False}
            loop.tick()
            load.assert_called_once_with()
            start.assert_not_called()
            self.assertEqual(loop.memory["main_holds"][ITEM], hold)

            load.return_value = {"room": True}
            loop.tick()
            start.assert_called_once()
            slug, meta, _ = start.call_args.args
            self.assertEqual((slug, meta["item"]), (d.MAIN_RECHECK, ITEM))
            self.assertEqual(loop.memory["hold"][ITEM], now + d.ORACLE_HOLD_S)

    def test_main_hold_releases_only_after_all_its_units_pass(self):
        d = self.dispatcher
        result = self.run_reports([self.report(["first", "second"])], "first second", "first second")
        main = [[self.command, f"{ITEM}/{name}"] for name in ("first", "second")]
        now = time.time()
        self.record_blocked(result, now, main, [])
        script = self.path / "tools/conform"
        original = script.read_text()
        for names, resolved in (("second", False), ("unrelated", True)):
            with self.subTest(main_failures=names):
                script.write_text(original.replace("names=$MAIN_FAILURES", f"names={names}"))
                git(self.root, "commit", "-qm", "change main verdict", "--", "tools/conform")
                popen = subprocess.Popen
                checks = []

                def capture_check(*args, **kwargs):
                    child = popen(*args, **kwargs)
                    if kwargs.get("start_new_session"):
                        checks.append(child)
                    return child

                with patch.dict(os.environ, REPLAYS=str(self.log), BUILD_STATUS="0"), \
                        patch.object(subprocess, "Popen", side_effect=capture_check):
                    d.Loop().tick()
                check, = checks
                self.assertEqual(check.wait(timeout=HANG_LIMIT), 0)
                done = d.runs()[d.MAIN_RECHECK]
                self.assertEqual(done["result"], {"resolved": resolved},
                                 Path(done["dir"], "out").read_text())
                d.Loop().tick()
                self.assertEqual(ITEM in d.Loop().memory["hold"], not resolved)
        releases = [row["reason"] for row in self.events() if row["event"] == "item-released"]
        self.assertEqual(releases, ["failed units passed on main"])

    def test_early_case_and_probe_reach_the_archived_landing_and_signature(self):
        # Run the real reporting paths with just the two failing commands in the scratch repository.
        suites = "conformance/ProbeKit/check-suites"
        similarity = "harness/tests/test_thirdparty_similarity.py"
        write(self.path / similarity, "# SPDX-License-Identifier: Apache-2.0\npass\n")
        (self.path / suites).parent.mkdir()
        shutil.copy2(Path(ROOT, suites), self.path / suites)
        write(self.path / "harness/git-hooks/.keep", "")
        write(self.path / "harness/flaky-tests.txt", "# empty quarantine list\n")
        write(self.path / "Makefile", "build:\n\t@true\ncheck:\n\t@FULL= tools/check\n")
        lints = ["harness/adr-purpose", self.lint, "tools/hook-test", "tools/gen-registry", "tools/clone-apps",
                 "tools/readme-check", "harness/holdout-names-check", "tools/api-docs-check"]
        for lint in lints:
            write(self.path / lint, "#!/bin/sh\n# SPDX-License-Identifier: Apache-2.0\nexit 0\n", 0o755)
        write(self.path / "tools/build", r'''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, runpy, sys
from pathlib import Path
if sys.argv[1:] == ["--build-tests"]:
    sys.exit(0)
if sys.argv[1:] != ["--test", "--json"]:
    sys.exit(2)
text = "Test Case 'Extra.testEarly' failed (0.1 seconds)\nTest Suite 'Extra' failed at 12:00\n"
text += "\t Executed 1 test, with 1 failure (0 unexpected) in 0.1 seconds\n"
for suite in runpy.run_path("tools/check")["TEST_SUITES"]:
    text += f"Test Suite '{suite}' passed at 12:01\n\t Executed 1 test, with 0 failures (0 unexpected) in 0.1 seconds\n"
text += ("x" * 600 + "\n") * 45 + "$ swift test\n"
log = Path(".build/tests.log")
log.parent.mkdir(exist_ok=True)
log.write_text(text)
print(json.dumps(dict(ok=False, build_ok=True, tests_ok=False, diagnostics=[], log=str(log),
                      tail="".join(text.splitlines(keepends=True)[-40:]))))
sys.exit(1)
''', 0o755)
        write(self.path / "tools/conform", r'''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import os, sys
if sys.argv[1:] in (["--goldens"], ["--target-areas"], ["--optional-libraries"]):
    sys.exit(0)
print("FAIL Foundation/Demo/early")
print("FAIL Foundation/Demo/" + os.environ["SYNTHETIC_NAME"])
print("discarded context")
print(("x" * 600 + "\n") * 45 + "last line")
sys.exit(1)
''', 0o755)
        git(self.root, "add", "--", suites, similarity, "Makefile", "harness/git-hooks/.keep", "harness/flaky-tests.txt", "tools/build", "tools/conform", *lints)
        git(self.root, "commit", "-qm", "fail early in both logs")
        self.tip = git(self.root, "rev-parse", "main").strip()
        self.scenario({"implementer": {"write": "Sources/Foundation/demo.txt"}})
        name = Path(HELD).stem
        with patch.dict(os.environ, SYNTHETIC_NAME=name):
            result = self.run_reports([])
        self.assertEqual(result["status"], "blocked", result)
        signature, = self.run_dir.glob("*.judge.units.json")
        step = signature.name.removesuffix(".judge.units.json")
        report = self.run_dir / (step + ".judge.out")
        lines = report.read_text().splitlines()
        command, = [line[2:] for line in lines if line.startswith("$ " + suites + " ")]
        conform = self.command + " --area " + ITEM
        digest = "sha256:" + hashlib.sha256((ITEM + "/" + name).encode()).hexdigest()
        expected = [[command, "Extra.testEarly"], [conform, ITEM + "/early"], [conform, digest]]
        self.assertNotIn(name, report.read_text())
        self.assertEqual(lines.count(f"FAIL: {ITEM}/{digest}"), 1)
        self.assertEqual(lines.count("check-suites: failed test case Extra.testEarly"), 1)
        self.assertEqual(sum(line.startswith("check-suites: the suite Extra did not pass") for line in lines), 1)
        self.assertEqual(lines.count("FAIL Foundation/Demo/early"), 1)
        self.assertNotIn("discarded context", lines)
        self.assertEqual(sum(line.startswith("make check: ... earlier output omitted ...") for line in lines), 2)
        self.assertEqual(report.read_bytes(), (self.wt / ".build/check.out").read_bytes())
        self.assertEqual(signature.read_text(), json.dumps({"units": expected}) + "\n")
        self.record_blocked(result, 1000, expected, [])
        archived, = Path(self.dispatcher.HISTORY).glob(self.wt.name + ".*")
        self.assertEqual((archived / signature.name).read_text(), json.dumps({"units": expected}) + "\n")
        self.assertEqual((archived / report.name).read_text().splitlines(), lines)

    def test_redacted_probe_and_area_summary_match_the_raw_item_replay(self):
        check = load_check()
        name = Path(HELD).stem
        probe = ITEM + "/" + name
        digest = "sha256:" + hashlib.sha256(probe.encode()).hexdigest()
        raw = f"FAIL {probe}\nconform: {ITEM}: summary; FAILED"
        body = check.failed_output(self.command, raw, check.HoldoutNames(self.root))
        self.assertNotIn(name, body)
        self.assertEqual(body, f"FAIL: {ITEM}/{digest}\nconform: {ITEM}: summary; FAILED")
        result = self.run_reports([CheckSignatureTest.check([(self.command, body)])], branch=name)
        self.assertEqual(result["status"], "landed", result)
        signature, = self.run_dir.glob("*.judge.units.json")
        expected = [[self.command, digest]]
        self.assertEqual(json.loads(signature.read_bytes()), {"units": expected})
        _, repair = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        self.assertEqual(json.loads(repair.splitlines()[1]), expected)
        self.assertNotIn("These failures are not yours. Leave them alone.", repair.splitlines())

    def test_varying_public_landing_unit_starts_one_confirmation(self):
        result = self.run_reports([self.report(["variation"])] * 2)
        self.assertEqual(result["status"], "blocked", result)
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        rows = [json.loads(line) for line in ledger.read_text().splitlines()]
        self.assertEqual(len(rows), 2)
        for row in rows:
            self.assertEqual(row, dict(time_ns=row["time_ns"], source="landing",
                                       area=ITEM, probe=ITEM + "/variation"))
        with patch.object(self.dispatcher, "start", return_value=123) as start:
            self.dispatcher.Loop().tick()
            self.dispatcher.Loop().tick()
        confirmations = [call.args for call in start.call_args_list
                         if call.args[1]["flow"] == "varying-confirm"]
        self.assertEqual(len(confirmations), 1)
        self.assertEqual(confirmations[0][1]["areas"], [ITEM])
        self.assertEqual(json.loads(confirmations[0][2][-1]), {"confirm": [ITEM]})

    def test_varying_holdout_landing_unit_records_only_its_area(self):
        name = Path(HELD).stem
        full = "Demo/Zed/" + name
        digest = "sha256:" + hashlib.sha256(full.encode()).hexdigest()
        body = "FAIL: Demo/Zed/" + digest
        result = self.run_reports([CheckSignatureTest.check([(self.command, body)])] * 2)
        self.assertEqual(result["status"], "blocked", result)
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        rows = [json.loads(line) for line in ledger.read_text().splitlines()]
        self.assertEqual(len(rows), 2)
        for row in rows:
            self.assertEqual(row, dict(time_ns=row["time_ns"], source="landing", area="Demo/Zed"))
        with patch.object(self.dispatcher, "start", return_value=123):
            self.dispatcher.Loop().tick()
        self.assertEqual([event["areas"] for event in self.events()
                          if event["event"] == "varying-confirm-started"], [["Demo/Zed"]])
        self.assertNotIn(name, json.dumps(self.events()))
        self.assertNotIn(name, self.backlog())
        for file in Path(self.dispatcher.STATE).rglob("*"):
            if file.is_file():
                self.assertNotIn(os.fsencode(name), file.read_bytes(), file.name)

    def test_two_varying_landings_block_without_an_intervening_worker(self):
        result = self.run_reports([self.report(["flaky"])] * 2)
        self.record_blocked(result, 1000, [], [[self.command, ITEM + "/flaky"]])
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"])
        self.assertEqual([line.split("|")[-1] for line in self.log.read_text().splitlines()],
                         [self.command, self.build, self.command] * 2)
        self.assertEqual(self.run_reports([])["status"], "landed")
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"])
        self.assertIn(" start from Land:", (self.run_dir / "log").read_text())

    def tick_with_starts(self, now):
        d = self.dispatcher
        with patch.object(d.time, "time", return_value=now), patch.object(d, "start", return_value=123) as start:
            d.Loop().tick()
        return [call.args[1]["id"] for call in start.call_args_list if call.args[1]["flow"] == "fix"]

    def install_listing(self, script, trigger):
        listing = self.path / "conformance/VARYING.txt"
        script = self.path / script
        entry = f"{ITEM}/flaky 2026-12-14 1 1\n"
        addition = f"""
import subprocess
listing = Path({str(listing)!r})
if {trigger} and not listing.exists():
    listing.write_text({entry!r})
    for args in (["add", "--", "conformance/VARYING.txt"],
                 ["commit", "-qm", "record varying probe", "--", "conformance/VARYING.txt"]):
        subprocess.run(["git", "-C", str(listing.parent.parent), *args], check=True)
"""
        source = script.read_text()
        if script.name == "check.py":
            source = source.replace("if reports:", addition + "\nif reports:", 1)
        else:
            source = source.replace("        sys.exit(main(args[0], mode))",
                                    "        code = main(args[0], mode)\n"
                                    + "".join("        " + line + "\n" for line in addition.splitlines() if line)
                                    + "        sys.exit(code)", 1)
        script.write_text(source)
        git(self.root, "add", "--", str(script))
        git(self.root, "commit", "-qm", "install listing fixture")

    def test_probe_listed_during_second_landing_releases_hold_at_next_tick(self):
        self.install_listing("check.py", "len(reports) == 1")
        result = self.run_reports([self.report(["flaky"])] * 2)
        self.assertEqual(result["status"], "blocked", result)
        self.assertEqual(result["forPlanner"]["failures"], {"main": [], "varying": [[self.command, ITEM + "/flaky"]]})
        self.assertIn(ITEM, self.tick_with_starts(1000))
        self.assertNotIn(ITEM, self.dispatcher.Loop().memory["hold"])

    def test_landed_test_repair_releases_existing_hold_only_after_all_units_are_resolved(self):
        script = "harness/tests/test_long_run.py"
        command = f"python3 {script}"
        case = "test_example (__main__.Runner)"
        repair = "harness/flaky-test_long_run"
        write(self.path / script, "pass\n")
        git(self.root, "add", "--", script)
        git(self.root, "commit", "-qm", "add passing test replay")
        report = CheckSignatureTest.check([(command, f"FAIL: {case}")])
        result = self.run_reports([self.report(["flaky"]), report, self.report(["flaky"])])
        self.assertEqual(result["status"], "blocked", result)
        listing = "conformance/VARYING.txt"
        write(self.path / listing, f"{ITEM}/flaky 2026-12-14 1 1\n")
        git(self.root, "add", "--", listing)
        git(self.root, "commit", "-qm", "list only the varying probe")
        self.assertNotIn(ITEM, self.tick_with_starts(1000))
        self.assertEqual(self.dispatcher.Loop().memory["hold"][ITEM], 4600)

        paths = ["harness/flaky-tests.txt", "BACKLOG.md"]
        write(self.path / paths[0], f"{command}\t{case}\t{repair}\n")
        write(self.path / paths[1], self.backlog() + f"- [ ] fix {repair} -- repair the varying test\n")
        git(self.root, "add", "--", *paths)
        git(self.root, "commit", "-qm", "list varying units")
        write(self.path / paths[0], "")
        git(self.root, "commit", "-qm", "land test repair", "--", paths[0])
        self.assertIn(ITEM, self.tick_with_starts(1100))
        self.assertNotIn(ITEM, self.dispatcher.Loop().memory["hold"])

    def test_landed_probe_repair_releases_hold_after_confirmation_clears_listing(self):
        result = self.run_reports([self.report(["flaky"])] * 2)
        self.assertEqual(result["status"], "blocked", result)
        self.assertNotIn(ITEM, self.tick_with_starts(1000))

        listing = "conformance/VARYING.txt"
        write(self.path / listing, f"{ITEM}/flaky 2026-12-14 1 1\n")
        git(self.root, "add", "--", listing)
        git(self.root, "commit", "-qm", "list varying probe")
        scope = git(self.root, "rev-parse", "HEAD").strip()
        record = dict(landed=ITEM + "Varying", commit=scope, scope=scope)
        git(self.root, "commit", "--allow-empty", "-qm", "record probe repair landing",
            "-m", "Probe-Repair-Record: " + json.dumps(record))
        write(self.path / listing, "")
        git(self.root, "commit", "-qm", "clear the repaired probe's listing", "--", listing)
        self.assertIn(ITEM, self.tick_with_starts(1100))
        self.assertNotIn(ITEM, self.dispatcher.Loop().memory["hold"])

    def test_stale_test_repair_keeps_the_hold(self):
        command = "python3 harness/tests/test_long_run.py"
        case = "test_example (__main__.Runner)"
        listing = "harness/flaky-tests.txt"
        write(self.path / listing, f"{command}\t{case}\tharness/flaky-test_long_run\n")
        git(self.root, "commit", "-qm", "list varying test", "--", listing)
        write(self.path / listing, "")
        git(self.root, "commit", "-qm", "land earlier test repair", "--", listing)
        base = git(self.root, "rev-parse", "HEAD").strip()
        # No second eligible observation has confirmed the recurrence.
        result = dict(status="blocked", item=ITEM, varyingBases=[base],
                      forPlanner=dict(item=ITEM, failures=dict(main=[], varying=[[command, case]])))
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        write(self.run_dir / "result.json", json.dumps(result))
        self.assertNotIn(ITEM, self.tick_with_starts(1000))
        self.assertEqual(self.dispatcher.Loop().memory["hold"][ITEM], 4600)

    def test_stale_probe_repair_keeps_the_hold(self):
        listing = "conformance/VARYING.txt"
        write(self.path / listing, f"{ITEM}/flaky 2026-12-14 1 1\n")
        git(self.root, "add", "--", listing)
        git(self.root, "commit", "-qm", "list varying probe")
        scope = git(self.root, "rev-parse", "HEAD").strip()
        record = dict(landed=ITEM + "Varying", commit=scope, scope=scope)
        git(self.root, "commit", "--allow-empty", "-qm", "record earlier probe repair",
            "-m", "Probe-Repair-Record: " + json.dumps(record))
        write(self.path / listing, "")
        git(self.root, "commit", "-qm", "clear the earlier listing", "--", listing)
        base = git(self.root, "rev-parse", "HEAD").strip()
        result = self.run_reports([self.report(["flaky"])] * 2)
        self.assertEqual(result["status"], "blocked", result)
        self.assertEqual(result["varyingBases"], [base])
        self.assertNotIn(ITEM, self.tick_with_starts(1000))
        self.assertEqual(self.dispatcher.Loop().memory["hold"][ITEM], 4600)

    def test_new_listing_after_second_preland_lints_rebases_before_calling_land(self):
        # The first failure has been consumed when the retry runs its quick lints.
        self.install_listing("harness/preland-lints",
                             'code == 0 and json.loads(Path(os.environ["REPORTS"]).read_text()) == []')
        result = self.run_reports([self.report(["flaky"])])
        self.assertEqual(result["status"], "landed", result)
        log = (self.run_dir / "log").read_text()
        steps = [line.split("] ", 1)[1] for line in log.splitlines()
                 if "shell start [.] harness/preland-lints " in line
                 or "shell start [.] harness/land " in line]
        self.assertEqual(steps, [f"{command} {ITEM}" for command in
                                ("harness/preland-lints", "harness/land", "harness/preland-lints",
                                 "harness/preland-lints", "harness/land")])

    def test_mixed_command_only_assigns_the_item_unit_and_replays_on_detached_tip(self):
        result = self.run_reports([self.report(["mine", "shared", "changed"])], "mine shared", "shared")
        self.assertEqual(result["status"], "landed", result)
        _, repair = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        lines = repair.splitlines()
        self.assertTrue(lines[0].endswith("Fix only the following item failures in the item worktree and commit."))
        self.assertEqual(json.loads(lines[1]), [[self.command, ITEM + "/mine"]])
        ignored = lines.index("These failures are not yours. Leave them alone.")
        self.assertEqual(json.loads(lines[ignored + 1]), {"main": [[self.command, ITEM + "/shared"]],
                                                        "varying": [[self.command, ITEM + "/changed"]]})
        branch, build, main = [line.split("|") for line in self.log.read_text().splitlines()]
        self.assertEqual(branch, [str(self.wt), git(self.root, "rev-parse", "main^").strip(), "item/" + self.wt.name, self.command])
        self.assertNotIn(build[0], (self.root, str(self.wt)))
        self.assertFalse(Path(build[0]).exists())
        self.assertEqual(build[1:], [self.tip, "HEAD", self.build])
        self.assertEqual(main, [build[0], self.tip, "HEAD", self.command])

    def test_only_item_units_decide_repeats_across_varying_retries(self):
        reports = [self.report(["mine", "first"]), self.report(["flaky"]),
                   self.report(["mine", "second"])]
        result = self.run_reports(reports, "mine first second", "first second")
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "check-failed: item failure returned after its owner answered"))
        tasks = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        self.assertEqual(len(tasks), 2)
        self.assertEqual(json.loads(current_repair(tasks[1]).splitlines()[1]), [[self.command, ITEM + "/mine"]])

    def test_varying_retry_skips_workers_after_seven_distinct_repairs(self):
        names = [f"case{i}" for i in range(7)]
        reports = [self.report([name]) for name in names] + [self.report(["flaky"])]
        result = self.run_reports(reports, " ".join(names))
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"] * 8)

    def test_replay_uses_each_checkouts_modules(self):
        module = "harness/replay_identity.py"
        check = "tools/check"
        write(self.path / module, "IDENTITY = 'main'\n")
        script = self.path / check
        original = script.read_text()
        statement = "from replay_identity import IDENTITY\nassert IDENTITY == {!r}\nimport concurrent.futures"
        script.write_text(original.replace("import concurrent.futures", statement.format("main"), 1))
        git(self.root, "add", "--", module, check)
        git(self.root, "commit", "-qm", "give main a checkout identity")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        write(self.wt / module, "IDENTITY = 'item'\n")
        write(self.wt / check, original.replace("import concurrent.futures", statement.format("item"), 1))
        git(self.wt, "commit", "-qm", "give item a different checkout identity", "--", module, check)
        write(self.wt / ".build/check.out", self.report(["shared"]))
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_FAILURES="shared",
                   MAIN_FAILURES="shared", PYTHONPATH=str(self.path / "harness"))
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                             text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        self.assertEqual(json.loads(ran.stdout),
                         {"item": [], "main": [[self.command, ITEM + "/shared"]], "varying": [],
                          "replayed": {"narrow": [], "whole": [[self.command, ITEM + "/shared"]]}})
        self.assertEqual([line.split("|")[-1] for line in self.log.read_text().splitlines()],
                         [self.command, self.build, self.command])

    def one_test_stand_ins(self):
        """`tools/build --only` and check-suites as harness/replay_cases.py reads them. The cases
        each tree fails, lacks or crashes in come from <SIDE>_CASES, _MISSING and _CRASH, and
        those the whole command fails from <SIDE>_WHOLE, separated by semicolons. A name followed
        by #<n> holds for the tree's nth run of those names only."""
        write(self.path / "tools/build", r'''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import os, sys
from pathlib import Path
args = sys.argv[1:]
with open(os.environ["REPLAYS"], "a") as log:
    log.write(f"{os.getcwd()}|tools/build {' '.join(args)}\n")
if "--only" not in args:
    sys.exit(int(os.environ["BUILD_STATUS"]))
side = "main" if Path.cwd().name == "main" else "item"
run = f"{os.getcwd()}|tools/build {' '.join(args)}"
turn = str(Path(os.environ["REPLAYS"]).read_text().splitlines().count(run))
def said(name):
    entries = (entry.partition("#") for entry in os.environ.get(f"{side.upper()}_{name}", "").split(";"))
    return [case for case, _, only in entries if only in ("", turn)]
names = args[args.index("--only") + 1].split(",")
if set(names) & set(said("MISSING")):
    print("tools/build: error: no XCTest test has the name " + names[0])
    sys.exit(2)
log, failed = [], False
swift = [name for name in names if "/" in name]
python = [name for name in names if "/" not in name]
if swift:
    command = "/b/SomeTests-test-runner " + ",".join(swift)
    log.append("$ " + command)
    status = 0
    for name in swift:
        case = name.replace("/", ".")
        log.append(f"Test Case '{case}' started at 12:00")
        if name in said("CRASH"):
            status = -11
            break
        result = "failed" if name in said("CASES") else "passed"
        status = status or int(result == "failed")
        if result == "failed":
            log.append(f"/w/T.swift:4: error: {case} : said on the {side} tree")
            log.append(f"probe {os.environ.get('WITHHELD', '')}")
        log.append(f"Test Case '{case}' {result} (0.1 seconds)")
    if status:
        failed = True
        log.append(f"tools/build: error: {command} ended with status {status}")
if python:
    command = "python3 -B Tests/NashiBuildTests/run_tests.py --only " + " ".join(python)
    log.append("$ " + command)
    bad = [name for name in python if name in said("CASES")]
    if bad:
        failed = True
        for name in bad:
            log += ["=" * 70, f"FAIL: {name.rsplit('.', 1)[1]} ({name})", "-" * 70, f"said on the {side} tree"]
        log += ["-" * 70, "Ran 1 test in 0.1s"]
        log += [f"nashi-python-tests: failed {name.rsplit('.', 1)[1]} ({name})" for name in bad]
        log.append(f"nashi-python-tests: complete: {len(bad)} failed, each named")
        log.append(f"tools/build: error: {command} ended with status 1")
path = Path.cwd() / ".build/logs/one.log"
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text("\n".join(log) + "\n")
print(f"tools/build: {'tests failed' if failed else 'ok'} (0 errors, 0 warnings; log {path}); only")
sys.exit(int(failed))
''', 0o755)
        suites = self.load_script("tools/check").SUITES
        write(self.path / suites.split()[0], r'''#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import os, sys
from pathlib import Path
with open(os.environ["REPLAYS"], "a") as log:
    log.write("whole\n")
side = "MAIN" if Path.cwd().name == "main" else "ITEM"
failed = [name for name in os.environ.get(side + "_WHOLE", "").split(";") if name]
for name in failed:
    print("check-suites: failed test case " + name)
sys.exit(int(bool(failed)))
''', 0o755)
        git(self.root, "add", "--", "tools/build", suites.split()[0])
        git(self.root, "commit", "-qm", "stand-ins for one test and the suites")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        return suites

    def test_a_failed_python_test_is_replayed_alone_and_observed_under_its_id(self):
        suites = self.one_test_stand_ins()
        case = "test_x (test_build.BuildTests.test_x)"
        name = "test_build.BuildTests.test_x"
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        alone = f"tools/build --test --only {name}"
        # The last landing follows one that called the test varying, so the whole command runs.
        for failing, expected, runs in ((name, "item", [alone, alone]), ("", "varying", [alone, alone]),
                                        ("", "varying", ["whole", self.build, "whole"])):
            with self.subTest(failing=failing, runs=runs):
                self.log.unlink(missing_ok=True)
                write(self.wt / ".build/check.out",
                      CheckSignatureTest.check([(suites, "check-suites: failed test case " + case)]))
                env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_CASES=failing)
                ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                                     text=True, env=env, timeout=HANG_LIMIT)
                self.assertEqual((ran.returncode, ran.stderr), (0, ""))
                answer = json.loads(ran.stdout)
                self.assertEqual({key: answer[key] for key in ("item", "main", "varying")},
                                 dict(dict(item=[], main=[], varying=[]), **{expected: [[suites, case]]}))
                self.assertEqual([line.split("|")[-1] for line in self.log.read_text().splitlines()], runs)
        rows = [json.loads(line) for line in ledger.read_text().splitlines()]
        self.assertEqual([(row["command"], row["case"]) for row in rows], [(suites, case)] * 2)

    def test_what_each_tree_s_failed_replay_said_is_kept_in_the_run_directory(self):
        suites = self.one_test_stand_ins()
        python, swift = "test_x (test_build.BuildTests.test_x)", "A.testOne"
        report = "".join(f"check-suites: failed test case {name}\n" for name in (python, swift)).rstrip()
        run = self.path / "harness/state/runs/kept"
        run.mkdir(parents=True)
        held = Path(HELD).stem

        write(self.wt / ".build/check.out", CheckSignatureTest.check([(suites, report)]))

        def origin(item_cases, main_cases):
            (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
            env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", NASHI_RUN_DIR=str(run),
                       ITEM_CASES=item_cases, MAIN_CASES=main_cases, WITHHELD=held)
            ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                                 text=True, env=env, timeout=HANG_LIMIT)
            self.assertEqual((ran.returncode, ran.stderr), (0, ""))
            self.assertNotIn("record_error", json.loads(ran.stdout))
            return {path.name.rsplit("-", 1)[1]: path.read_text() for path in run.glob("replay-*.txt")}

        kept = origin("test_build.BuildTests.test_x;A/testOne", "A/testOne")
        self.assertEqual(sorted(kept), ["item.txt", "main.txt"])
        for tree in ("item", "main"):
            lines = kept[tree + ".txt"].split("\n")
            self.assertEqual(lines[0], "$ " + suites)
            self.assertIn(f"case said: /w/T.swift:4: error: A.testOne : said on the {tree} tree", lines)
            self.assertNotIn(held, kept[tree + ".txt"])
        self.assertIn("case said: FAIL: " + python, kept["item.txt"].split("\n"))
        self.assertNotIn("FAIL: test_x", kept["main.txt"])
        # A later reading of the report whose replays pass leaves nothing of the earlier one.
        self.assertEqual(origin("", ""), {})

    def test_each_failed_landing_records_eligible_varying_cases_without_parameters(self):
        command = "python3 harness/tests/test_long_run.py"
        case = "test_example (__main__.Runner)"
        script = "harness/tests/test_long_run.py"
        write(self.path / script, "pass\n")
        git(self.root, "add", "--", script)
        git(self.root, "commit", "-qm", "add passing test replay")
        report = CheckSignatureTest.check([(command, f"FAIL: {case} (size=1)\nFAIL: {case} (size=2)")])
        result = self.run_reports([report, report])
        self.assertEqual(result["status"], "blocked", result)
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        first, second = map(json.loads, ledger.read_text().splitlines())
        self.assertLess(first["time_ns"], second["time_ns"])
        for row in (first, second):
            self.assertEqual(row, dict(time_ns=row["time_ns"], item=ITEM, case=case, command=command,
                                       branch=git(self.wt, "rev-parse", "HEAD").strip(),
                                       main=git(self.root, "rev-parse", "main").strip()))

    def test_origin_and_ledger_count_a_suite_only_without_a_named_case(self):
        suites = "conformance/ProbeKit/check-suites"
        write(self.path / suites, "#!/bin/sh\n# SPDX-License-Identifier: Apache-2.0\nexit 0\n", 0o755)
        git(self.root, "add", "--", suites)
        git(self.root, "commit", "-qm", "add passing suite replay")
        command = load_check().SUITES
        report = CheckSignatureTest.check([(command, "\n".join((
            "check-suites: failed test case Named.testOne",
            "check-suites: the suite Named did not pass (log /x/build.log)",
            "check-suites: the suite Silent did not pass (log /x/build.log)")))])
        result = self.run_reports([report])
        self.assertEqual(result["status"], "landed", result)
        step, = self.run_dir.glob("*.origin.json")
        raw = step.with_name(step.name.removesuffix(".origin.json") + ".out")
        answer = json.loads(raw.read_bytes())
        self.assertEqual(answer["varying"], [[command, "Named.testOne"], [command, "Silent"]])
        self.assertEqual(answer["unobserved"],
                         [{"unit": [command, "Silent"], "reason": "failure does not identify a valid test case"}])
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        row, = map(json.loads, ledger.read_bytes().splitlines())
        self.assertEqual((row["command"], row["case"]), (command, "Named.testOne"))

    def test_protected_dispatch_test_is_observed_and_watch_detects_missing_row(self):
        script = "harness/tests/test_dispatch.py"
        command = f"python3 {script}"
        case = "test_git_records_reads_closures_and_nightly_subject_from_main (__main__.DispatcherWatchTest)"
        write(self.path / script, "pass\n")
        git(self.root, "add", "--", script)
        git(self.root, "commit", "-qm", "add passing dispatch test replay")
        d = self.dispatcher
        d.write_json(d.path("control.json"), {"paused": True})
        d.event("dispatcher-started")
        loop = d.Loop()
        loop.tick()

        report = CheckSignatureTest.check([(command, f"FAIL: {case}")])
        result = self.run_reports([report, report])
        self.assertEqual(result["status"], "blocked", result)
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        first_line, second_line = ledger.read_bytes().splitlines(keepends=True)
        first, second = map(json.loads, (first_line, second_line))
        for row in (first, second):
            self.assertEqual((row["item"], row["command"], row["case"]), (ITEM, command, case))
        quarantine = subprocess.run(["tools/check", "--flaky-commands"], cwd=self.root,
                                    capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
        self.assertNotIn(command, json.loads(quarantine.stdout))

        loop.tick()
        self.assertFalse(loop.memory["alarms"])
        ledger.write_bytes(second_line)
        loop.tick()
        standing, = loop.memory["alarms"].values()
        self.assertEqual(standing["kind"], "varying-unrecorded")
        loop.tick()
        ledger.write_bytes(first_line + second_line)
        loop.tick()
        alarm, = [row["alarm"] for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(alarm["kind"], "varying-unrecorded")
        self.assertEqual(alarm["evidence"]["observation"], first)
        self.assertIn(first, json.loads(Path(alarm["evidence"]["step"]).read_bytes())["observations"])
        self.assertNotIn("varying-unrecorded", [row["kind"] for row in loop.memory["alarms"].values()])

    def test_record_error_reaches_step_output_and_run_result(self):
        script = "harness/tests/test_long_run.py"
        command = f"python3 {script}"
        case = "test_example (__main__.Runner)"
        write(self.path / script, "pass\n")
        git(self.root, "add", "--", script)
        git(self.root, "commit", "-qm", "add passing test replay")
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        ledger.mkdir(parents=True)
        report = CheckSignatureTest.check([(command, f"FAIL: {case}")])
        result = self.run_reports([report, report])
        self.assertEqual(result["status"], "blocked", result)
        repeated, history = result["reason"].split("; varying units by landing: ")
        self.assertTrue(repeated.startswith("varying units repeated: "))
        self.assertEqual(json.loads(repeated.removeprefix("varying units repeated: ")), [[command, case]])
        self.assertEqual(json.loads(history), [[[command, case]]] * 2)
        steps = sorted(self.run_dir.glob("*.origin.json"))
        self.assertEqual(len(steps), 2)
        diagnostics = []
        for step in steps:
            raw = step.with_name(step.name.removesuffix(".origin.json") + ".out")
            answer = json.loads(raw.read_bytes())
            self.assertEqual(answer, json.loads(step.read_bytes()))
            self.assertEqual(answer["varying"], [[command, case]])
            self.assertRegex(answer["record_error"], r"^flaky observations: .*observations\.jsonl")
            diagnostics.append(answer["record_error"])
        self.assertEqual(result["forPlanner"]["observationErrors"], diagnostics)

    def test_unobserved_varying_units_have_reasons_in_step_and_result(self):
        test = "harness/tests/test_long_run.py"
        outside = "tools/api-docs-check"
        write(self.path / test, "pass\n")
        write(self.path / outside, "#!/bin/sh\nexit 0\n", 0o755)
        git(self.root, "add", "--", test, outside)
        git(self.root, "commit", "-qm", "add passing replay commands")
        test_command = f"python3 {test}"
        outside_command = f"{outside} --check"
        case = "test_example (__main__.Runner)"
        report = CheckSignatureTest.check([
            (self.build, "build failed"),
            (test_command, f"FAIL: invalid case\nFAIL: {case}"),
            (outside_command, case),
            (self.command, "FAIL: unscoped failure"),
        ])
        result = self.run_reports([report])
        self.assertEqual(result["status"], "landed", result)
        expected = [
            {"unit": [test_command, "invalid case"], "reason": "failure does not identify a valid test case"},
            {"unit": [outside_command, case], "reason": "command is outside the observation command list"},
            {"unit": [self.build, "build failed"], "reason": "failure has no case or probe identifier"},
            {"unit": [self.command, "unscoped failure"], "reason": "conformance failure does not identify a probe area"},
        ]
        step, = self.run_dir.glob("*.origin.json")
        raw = step.with_name(step.name.removesuffix(".origin.json") + ".out")
        answer = json.loads(raw.read_bytes())
        self.assertEqual(answer["unobserved"], expected)
        self.assertEqual(result["forPlanner"], {"item": ITEM, "unobservedVarying": expected})
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        row, = map(json.loads, ledger.read_bytes().splitlines())
        self.assertEqual(answer["observations"], [row])
        self.assertEqual((row["command"], row["case"]), (test_command, case))

    def test_ledger_failures_do_not_change_landing_classification(self):
        command = "python3 harness/tests/test_long_run.py"
        case = "test_example (__main__.Runner)"
        script = "harness/tests/test_long_run.py"
        write(self.path / script, "pass\n")
        git(self.root, "add", "--", script)
        git(self.root, "commit", "-qm", "add passing test replay")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)

        report = self.wt / ".build/check.out"
        write(report, CheckSignatureTest.check([(command, f"FAIL: {case} (size=1)")]))
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        ledger.parent.mkdir(parents=True)
        ledger.mkdir()
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_FAILURES="", MAIN_FAILURES="")

        def origin(diagnostic=None):
            ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                                 text=True, env=env, timeout=HANG_LIMIT)
            self.assertEqual(ran.returncode, 0, ran.stderr)
            self.assertEqual(ran.stderr, "")
            answer = json.loads(ran.stdout)
            if diagnostic is not None:
                self.assertRegex(answer.pop("record_error"), diagnostic)
            expected = dict(time_ns=report.stat().st_mtime_ns, item=ITEM, case=case, command=command,
                            branch=git(self.wt, "rev-parse", "HEAD").strip(),
                            main=git(self.root, "rev-parse", "main").strip())
            self.assertEqual(answer, {"item": [], "main": [], "varying": [[command, case]],
                                      "observations": [expected],
                                      "replayed": {"narrow": [], "whole": [[command, case]]}})

        origin(r"^flaky observations: .*observations\.jsonl[':]")
        self.assertTrue(ledger.is_dir())
        ledger.rmdir()
        ledger.write_bytes(b"{}\n")
        origin(r"^flaky observations: harness/state/flaky/observations\.jsonl:1: "
               r"invalid fields; repaired ledger by removing invalid records$")
        row, = map(json.loads, ledger.read_bytes().splitlines())
        self.assertEqual(row, dict(time_ns=report.stat().st_mtime_ns, item=ITEM, case=case, command=command,
                                   branch=git(self.wt, "rev-parse", "HEAD").strip(),
                                   main=git(self.root, "rev-parse", "main").strip()))
        origin()
        self.assertEqual(len(ledger.read_bytes().splitlines()), 1)

    def test_timed_lines_do_not_make_a_plain_failure_vary(self):
        # Both replays fail alike, with a time that is never the report's.
        write(self.path / "tools/conform", "#!/bin/sh\n# SPDX-License-Identifier: Apache-2.0\n"
              "echo 'conform: the host did not start'\necho 'Build complete! (0.52 secs)'\n"
              "echo \"conform: 1 part built and run at once in $$ seconds\"\nexit 1\n", 0o755)
        git(self.root, "commit", "-qm", "a run that names nothing", "--", "tools/conform")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        report = self.wt / ".build/check.out"
        write(report, CheckSignatureTest.check([(self.command, "conform: the host did not start\n"
                                                 "conform: 1 part built and run at once in 75 seconds")]))
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_FAILURES="", MAIN_FAILURES="")
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                             text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        answer = json.loads(ran.stdout)
        self.assertEqual((answer["main"], answer["item"], answer["varying"]),
                         ([[self.command, "conform: the host did not start"]], [], []), answer)

    def test_missing_checkout_falls_back_and_next_invocation_reads_the_new_report(self):
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        report = self.wt / ".build/check.out"
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_FAILURES="", MAIN_FAILURES="")
        fake = self.path / ".git/bin/git"
        write(fake, """#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
if [ "$1 $2" = "worktree add" ]; then exit 1; fi
exec "$REAL_GIT" "$@"
""", 0o755)

        def origin(environment):
            ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                                 text=True, env=environment, timeout=HANG_LIMIT)
            self.assertEqual((ran.returncode, ran.stderr), (0, ""))
            line, = ran.stdout.splitlines()
            return json.loads(line)

        write(report, self.report(["old"]))
        missing = dict(env, PATH=str(fake.parent) + os.pathsep + env["PATH"], REAL_GIT=shutil.which("git"))
        self.assertEqual(origin(missing), {"item": [[self.command, ITEM + "/old"]], "main": [], "varying": [],
                                           "unavailable": "checkout or replay unavailable"})
        write(report, CheckSignatureTest.check([(self.build, "build failed")]))
        self.assertEqual(origin(env), {"item": [], "main": [], "varying": [[self.build, "build failed"]],
                                       "replayed": {"narrow": [], "whole": [[self.build, "build failed"]]},
                                       "unobserved": [{"unit": [self.build, "build failed"],
                                                       "reason": "failure has no case or probe identifier"}]})
        self.assertEqual([line.split("|")[-1] for line in self.log.read_text().splitlines()],
                         [self.command, self.build, self.build])

    def test_only_a_regular_check_report_with_recognized_commands_can_start_replay(self):
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        build = self.wt / ".build"
        build.mkdir()
        report = build / "check.out"
        for name in (".check.out", "CHECK.OUT"):
            (build / name).write_text(self.report(["one"]))
        for kind in ("missing", "symlink", "directory", "fifo", "duplicate", "unknown"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    report.symlink_to(build / "CHECK.OUT")
                elif kind == "directory":
                    report.mkdir()
                elif kind == "fifo":
                    os.mkfifo(report)
                elif kind == "duplicate":
                    report.write_text(self.report(["one"]) * 2)
                elif kind == "unknown":
                    report.write_text(CheckSignatureTest.check([("tools/conform --changed Foundation; touch bad", "")]))
                ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                                     text=True, env=scratch_env(), timeout=HANG_LIMIT)
                self.assertEqual((ran.returncode, ran.stdout), (2, ""))
                self.assertRegex(ran.stderr, r"^failure-origin: [^\n]+\n$")
                self.assertFalse((self.wt / "bad").exists())
                if report.is_dir():
                    report.rmdir()
                else:
                    report.unlink(missing_ok=True)

    def test_unavailable_main_build_counts_every_unit_and_stops_on_repeat(self):
        result = self.run_reports([self.report(["one", "two"])] * 2, build=3)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "check-failed: item failure returned after its owner answered"))
        _, task = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        self.assertIn("harness/failure-origin could not judge (main build failed). All failures count as the item's.", task.splitlines())
        self.assertEqual(json.loads(task.splitlines()[1]), [[self.command, ITEM + "/one"], [self.command, ITEM + "/two"]])

    def test_incomplete_partition_stops_before_repair(self):
        write(self.path / "harness/failure-origin", """#!/bin/sh
echo '{"item":[],"main":[],"varying":[]}'
""", 0o755)
        result = self.run_reports([self.report(["one"])])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "harness/failure-origin gave no valid result for the failed landing"))
        self.assertEqual([c["role"] for c in self.calls()], ["implementer", "reviewer"])


    def narrow_fixture(self, stand_in=None):
        """A probe run that prints what `tools/conform --changed` prints and logs the probes it ran."""
        holdout = "/".join(["conformance", "holdout", "Foundation"])
        probes = ["conformance/probes/Foundation/Demo/q.swift", "conformance/probes/Foundation/Other/o.swift",
                  holdout + "/Sealed/zz_sealed.swift", holdout + "/Demo/zz_beside.swift"]
        for probe in probes:
            write(self.path / probe, "// probe\n")
        program = self.command.split()[0]
        write(self.path / program, r"""#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, os, subprocess, sys
from pathlib import Path
args = sys.argv[1:]
if args in (["--goldens"], ["--target-areas"], ["--optional-libraries"]):
    sys.exit(0)
prefixes = Path(args[1]).read_text().split() if args[0] == "--smoke" else args[1].split(",")
held = args[args.index("--area") + 1] if "--area" in args else None
branch = subprocess.check_output(["git", "rev-parse", "--abbrev-ref", "HEAD"], text=True).strip()
side = "main" if branch == "HEAD" else "item"
ran = {}
for kind in ("probes", "holdout"):
    top = Path("conformance", kind)
    for path in top.rglob("*.swift"):
        probe = path.relative_to(top).with_suffix("").as_posix()
        if any(probe.startswith(prefix + "/") for prefix in prefixes):
            ran[probe] = kind
with open(os.environ["RAN"], "a") as log:
    log.write(json.dumps([side, args[0], sorted(ran)] + ([held] if held else [])) + "\n")
failing = os.environ[side.upper() + "_FAILURES"].split()
needs = dict(pair.split(":") for pair in os.environ.get("NEEDS", "").split())
failed = [p for p in sorted(ran) if p in failing and (p not in needs or needs[p] in ran)]
for probe in failed:
    if ran[probe] == "probes":
        print(f"RATCHET {probe} is listed in PASSING.txt and is now FAIL")
    else:
        print(f"RATCHET a holdout probe of {probe.rsplit('/', 1)[0]} that passed no longer passes")
diverged = held in prefixes and side in os.environ.get("DIVERGED", "").split()
if diverged:
    print(f"OVERFIT {held}: the public and holdout pass rates differ by more than 10 points")
for prefix in prefixes:
    bad = any(p.startswith(prefix + "/") for p in failed) or diverged and prefix == held
    print(f"conform: {prefix}: 1 public and 1 holdout probes run; {'FAILED' if bad else 'no listed probe regressed'}")
sys.exit(1 if failed or diverged else 0)
""" if stand_in is None else stand_in, 0o755)
        git(self.root, "add", "--", program, *probes)
        git(self.root, "commit", "-qm", "replay probe runs by area")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        (self.wt / ".build").mkdir(exist_ok=True)
        self.ran = self.path / ".git/ran"
        self.landings = 0

    def narrow_report(self, lines, status=1, lint=False):
        records = [(self.command, "\n".join(lines))]
        if lint:
            records.append((self.lint, "missing notice"))
        report = self.wt / ".build/check.out"
        write(report, CheckSignatureTest.check(records).replace(
            f"(status 1): {self.command}", f"(status {status}): {self.command}"))
        self.landings += 1
        os.utime(report, ns=(self.landings, self.landings))

    def narrow_origin(self, item="", main="", needs="", diverged=""):
        self.ran.write_text("")
        env = dict(scratch_env(), REPLAYS=str(self.log), RAN=str(self.ran), BUILD_STATUS="0",
                   ITEM_FAILURES=item, MAIN_FAILURES=main, NEEDS=needs, DIVERGED=diverged)
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                             text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        for name in ("zz_sealed", "zz_beside"):
            self.assertNotIn(name, ran.stdout)
            for saved in (self.path / "harness/state").rglob("*"):
                if saved.is_file():
                    self.assertNotIn(name, saved.read_text())
        answer = json.loads(ran.stdout)
        for key in ("observations", "unobserved"):
            answer.pop(key, None)
        runs = [json.loads(line) for line in self.ran.read_text().splitlines()]
        replayed = answer.pop("replayed")
        units = sorted(answer["item"] + answer["main"] + answer["varying"])
        self.assertEqual(sorted(replayed["narrow"] + replayed["whole"]), units)
        conform = [unit for unit in units if unit[0] == self.command]
        narrow = any(run[1] == "--smoke" for run in runs)
        self.assertEqual([unit for unit in replayed["narrow"] if unit[0] == self.command],
                         conform if narrow else [])
        self.assertEqual(answer.pop("seen_alone", []),
                         [unit for unit in answer["varying"] if unit in replayed["narrow"]])
        return answer, runs

    demo = ["Foundation/Demo/p", "Foundation/Demo/q", "Foundation/Demo/zz_beside"]
    sealed = ["Foundation/Sealed/zz_sealed"]
    whole = demo + ["Foundation/Other/o"] + sealed

    @staticmethod
    def ratchet(probe):
        return f"RATCHET {probe} is listed in PASSING.txt and is now FAIL"

    @staticmethod
    def held_ratchet(area):
        return f"RATCHET a holdout probe of {area} that passed no longer passes"

    def both(self, mode, probes):
        return [["item", mode, probes], ["main", mode, probes]]

    def test_narrow_replay_runs_only_the_areas_of_public_holdout_and_both_failures(self):
        self.narrow_fixture()
        probe, sealed = "Foundation/Demo/p", "Foundation/Sealed/zz_sealed"
        self.narrow_report([self.ratchet(probe), "conform: Foundation: 1 public and 1 holdout probes run; FAILED"])
        self.assertEqual(self.narrow_origin(item=probe), (
            {"item": [[self.command, probe]], "main": [], "varying": []}, self.both("--smoke", self.demo)))
        self.narrow_report([self.held_ratchet("Foundation/Sealed")])
        self.assertEqual(self.narrow_origin(item=sealed, main=sealed), (
            {"item": [], "main": [[self.command, "Foundation/Sealed"]], "varying": []},
            self.both("--smoke", self.sealed)))
        self.narrow_report([self.ratchet("Foundation/Other/o"), self.held_ratchet("Foundation/Sealed")], lint=True)
        answer, ran = self.narrow_origin(item=sealed)
        # The other failed command is replayed as it stands: it fails on both trees.
        self.assertEqual(answer, {"item": [[self.command, "Foundation/Sealed"]],
                                  "main": [[self.lint, "missing notice"]],
                                  "varying": [[self.command, "Foundation/Other/o"]]})
        self.assertEqual(ran, self.both("--smoke", ["Foundation/Other/o"] + self.sealed))

    def test_narrow_replay_reads_a_redacted_holdout_failure(self):
        self.narrow_fixture()
        probe = "Foundation/Sealed/zz_sealed"
        digest = "sha256:" + hashlib.sha256(probe.encode()).hexdigest()
        self.narrow_report([f"FAIL: Foundation/Sealed/{digest}",
                            "conform: Foundation/Sealed: redacted; FAILED"])
        self.assertEqual(self.narrow_origin(), (
            {"item": [], "main": [], "varying": [[self.command, digest]]}, self.both("--smoke", self.sealed)))

    def test_area_new_on_the_item_has_nothing_to_run_on_main(self):
        self.narrow_fixture()
        probe = "conformance/probes/Foundation/New/n.swift"
        write(self.wt / probe, "// probe\n")
        git(self.wt, "add", "--", probe)
        git(self.wt, "commit", "-qm", "add an area")
        self.narrow_report([self.ratchet("Foundation/New/n")])
        self.assertEqual(self.narrow_origin(item="Foundation/New/n"), (
            {"item": [[self.command, "Foundation/New/n"]], "main": [], "varying": []},
            [["item", "--smoke", ["Foundation/New/n"]]]))

    @staticmethod
    def overfit(area):
        return f"OVERFIT {area}: the public and holdout pass rates differ by more than 10 points"

    def add_new_area(self):
        probe = "conformance/probes/Foundation/New/n.swift"
        write(self.wt / probe, "// probe\n")
        git(self.wt, "add", "--", probe)
        git(self.wt, "commit", "-qm", "add an area")

    def main_replays(self):
        """The commands a tree of main ran, its build among them."""
        return [line for line in self.log.read_text().splitlines() if "|HEAD|" in line] if self.log.exists() else []

    def test_an_overfit_area_new_to_main_is_run_again_on_the_item_alone(self):
        self.narrow_fixture()
        self.add_new_area()
        area, run = "Foundation/New", [["item", "--smoke", ["Foundation/New/n"], "Foundation/New"]]
        for diverged, item, varying in (("item main", [[self.command, area]], []),
                                        ("", [], [[self.command, area]])):
            with self.subTest(diverged=diverged):
                (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
                self.log.unlink(missing_ok=True)
                self.narrow_report([self.overfit(area), "conform: Foundation: 1 public and 1 holdout probes run; FAILED"])
                self.assertEqual(self.narrow_origin(diverged=diverged),
                                 ({"item": item, "main": [], "varying": varying}, run))
                self.assertEqual(self.main_replays(), [])

    def test_an_overfit_area_of_main_is_run_again_on_both_trees(self):
        self.narrow_fixture()
        area = "Foundation/Demo"
        runs = [[side, "--smoke", self.demo, area] for side in ("item", "main")]
        for diverged, item, main, varying in (("item", [[self.command, area]], [], []),
                                              ("item main", [], [[self.command, area]], []),
                                              ("", [], [], [[self.command, area]])):
            with self.subTest(diverged=diverged):
                (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
                self.narrow_report([self.overfit(area)])
                self.assertEqual(self.narrow_origin(diverged=diverged),
                                 ({"item": item, "main": main, "varying": varying}, runs))

    def test_an_overfit_failure_beside_other_failures_replays_their_areas(self):
        self.narrow_fixture()
        self.add_new_area()
        probe = "Foundation/Other/o"
        self.narrow_report([self.ratchet(probe), self.overfit("Foundation/New")], lint=True)
        answer, ran = self.narrow_origin(item=probe, diverged="item")
        self.assertEqual(answer, {"item": [[self.command, "Foundation/New"], [self.command, probe]],
                                  "main": [[self.lint, "missing notice"]], "varying": []})
        both = ["Foundation/New/n", probe]
        # Main has one of the two areas, and no probe of the area under the overfit rule.
        self.assertEqual(ran, [["item", "--smoke", both, "Foundation/New"], ["main", "--smoke", [probe]]])

    def test_a_failure_without_an_area_replays_the_whole_command(self):
        self.narrow_fixture()
        probe = "Foundation/Demo/p"
        named = self.ratchet(probe)
        cases = {
            "build": (["conform: the probes could not be built"], 3),
            "ended run": ([named, "conform: the probes could not be built"], 3),
            "regression": ([named, "FAIL regression Foundation/case.one"], 1),
            "pass rates of two areas": ([named, self.overfit("Foundation/Demo"), self.overfit("Foundation/Other")], 1),
            "no probes": ([named, "conform: no probes match the filter Foundation"], 1),
            "crash": ([named, "Traceback (most recent call last):"], 1),
            "cut": (["make check: ... earlier output omitted ...", named], 1),
            "summary alone": (["conform: Foundation/Other: 1 public and 1 holdout probes run; FAILED", named], 1),
            "unknown line": (["FAIL " + probe], 1),
            "absent area": ([self.ratchet("Foundation/Gone/g")], 1),
        }
        for name, (lines, status) in cases.items():
            with self.subTest(name):
                self.narrow_report(lines, status)
                answer, ran = self.narrow_origin(item=probe)
                self.assertNotIn("unavailable", answer)
                self.assertEqual(ran, self.both("--changed", self.whole))

    def test_a_unit_a_narrow_replay_called_varying_replays_the_whole_command_when_it_fails_again(self):
        self.narrow_fixture()
        probe, other = "Foundation/Demo/p", "Foundation/Other/o"
        needs = f"{probe}:{other}"
        varying = {"item": [], "main": [], "varying": [[self.command, probe]]}
        self.narrow_report([self.ratchet(probe)])
        # The failure needs another area in the same process.
        self.assertEqual(self.narrow_origin(item=probe, needs=needs), (varying, self.both("--smoke", self.demo)))
        # The same report read again asks about the same landing.
        self.assertEqual(self.narrow_origin(item=probe, needs=needs), (varying, self.both("--smoke", self.demo)))
        self.narrow_report([self.ratchet(probe)])
        self.assertEqual(self.narrow_origin(item=probe, needs=needs), (
            {"item": [[self.command, probe]], "main": [], "varying": []}, self.both("--changed", self.whole)))
        # The whole replay called nothing varying, so the next landing is narrow again.
        self.narrow_report([self.ratchet(probe)])
        self.assertEqual(self.narrow_origin(item=probe)[1], self.both("--smoke", self.demo))
        self.narrow_report([self.ratchet("Foundation/Demo/q")])
        self.narrow_origin()
        self.narrow_report([self.ratchet(probe)])
        self.assertEqual(self.narrow_origin()[1], self.both("--smoke", self.demo))

    def test_an_unreadable_replay_record_replays_the_whole_command_and_says_so(self):
        self.narrow_fixture()
        record = self.path / "harness/state/failure-origin" / (self.wt.name + ".json")
        record.parent.mkdir(parents=True)
        for kind in ("directory", "fifo", "symlink", "invalid"):
            with self.subTest(kind):
                if kind == "directory":
                    record.mkdir()
                elif kind == "fifo":
                    os.mkfifo(record)
                elif kind == "symlink":
                    record.symlink_to(self.path / "nowhere")
                else:
                    record.write_text('{"version": 1}')
                self.narrow_report([self.ratchet("Foundation/Demo/p")])
                answer, ran = self.narrow_origin()
                self.assertRegex(answer["record_error"], "^replay record: ")
                self.assertEqual(ran, self.both("--changed", self.whole))
                if record.is_dir():
                    record.rmdir()
                else:
                    record.unlink(missing_ok=True)

    def recheck_hold(self, unit, failing="", needs="", item=(ITEM,)):
        self.ran.write_text("")
        run_dir = self.path / ".git/recheck"
        run_dir.mkdir(exist_ok=True)
        env = dict(scratch_env(), REPLAYS=str(self.log), RAN=str(self.ran), BUILD_STATUS="0",
                   ITEM_FAILURES="", MAIN_FAILURES=failing, NEEDS=needs, NASHI_RUN_DIR=str(run_dir))
        ran = subprocess.run(["harness/failure-origin", "--recheck", git(self.root, "rev-parse", "main").strip(), *item],
                             cwd=self.root, input=json.dumps([[self.command, unit]]), capture_output=True,
                             text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stdout), (0, ""))
        return (json.loads((run_dir / "result.json").read_text())["resolved"],
                [json.loads(line) for line in self.ran.read_text().splitlines()], ran.stderr)

    def test_recheck_narrows_only_a_unit_a_narrow_replay_showed_on_main(self):
        self.narrow_fixture()
        probe = "Foundation/Demo/p"
        self.narrow_report([self.ratchet(probe)])
        self.assertEqual(self.narrow_origin(item=probe, main=probe)[0]["main"], [[self.command, probe]])
        narrow, whole = [["main", "--smoke", self.demo]], [["main", "--changed", self.whole]]
        self.assertEqual(self.recheck_hold(probe), (True, narrow, ""))
        self.assertEqual(self.recheck_hold(probe, failing=probe), (False, narrow, ""))
        self.assertEqual(self.recheck_hold(probe, item=()), (True, whole, ""))
        self.assertEqual(self.recheck_hold("Foundation/Demo/q"), (True, whole, ""))
        self.assertEqual(self.recheck_hold("Foundation/Sealed"), (True, whole, ""))
        record = self.path / "harness/state/failure-origin" / (self.wt.name + ".json")
        record.write_text("{}")
        self.assertEqual(self.recheck_hold(probe), (
            True, whole, "failure-origin: unreadable replay record; replaying whole commands\n"))

    def test_recheck_keeps_holding_a_failure_that_needs_another_area(self):
        self.narrow_fixture()
        probe = "Foundation/Demo/p"
        needs = f"{probe}:Foundation/Other/o"
        for expected in ("varying", "main"):
            self.narrow_report([self.ratchet(probe)])
            answer, _ = self.narrow_origin(item=probe, main=probe, needs=needs)
            self.assertEqual(answer[expected], [[self.command, probe]])
        self.assertEqual(self.recheck_hold(probe, failing=probe, needs=needs),
                         (False, [["main", "--changed", self.whole]], ""))


# A judge whose runs take set times. TIMES gives, by tree and probe, what each run of it shows:
# counted milliseconds, "timeout", "value" (a wrong value) or "unreadable"; the last one repeats.
TIMED_JUDGE = r"""#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, os, subprocess, sys
from pathlib import Path
args = sys.argv[1:]
if args in (["--goldens"], ["--target-areas"], ["--optional-libraries"]):
    sys.exit(0)
branch = subprocess.check_output(["git", "rev-parse", "--abbrev-ref", "HEAD"], text=True).strip()
side = "main" if branch == "HEAD" else "item"
prefixes = (Path(args[1]).read_text().split() if args[0] in ("--smoke", "--alone") else args[1].split(","))
ran = []
for kind, held in (("probes", "public"), ("holdout", "holdout")):
    top = Path("conformance", kind)
    for path in top.rglob("*.swift"):
        probe = path.relative_to(top).with_suffix("").as_posix()
        if any(probe == prefix or probe.startswith(prefix + "/") for prefix in prefixes):
            ran.append((held, probe))
times = json.loads(os.environ["TIMES"])
with open(os.environ["RAN"], "a") as log:
    log.write(json.dumps([side, args[0], sorted(probe for _, probe in ran)]) + "\n")
record = Path(".build/conform/conformance/holdout/probe-times.jsonl")
record.parent.mkdir(parents=True, exist_ok=True)
failed = []
for held, probe in sorted(ran, key=lambda pair: pair[1]):
    shows = times.get(side, {}).get(probe, [100])
    counter = Path(os.environ["COUNTS"], side + "-" + probe.replace("/", "_"))
    number = int(counter.read_text()) if counter.exists() else 0
    counter.write_text(str(number + 1))
    show = shows[min(number, len(shows) - 1)]
    result = {"timeout": "FAIL", "value": "FAIL", "quarantined": "QUARANTINED"}.get(show, "PASS")
    counted = {"timeout": 10005, "value": 50, "quarantined": 10005, "unreadable": "soon"}.get(show, show)
    with record.open("a") as f:
        f.write(json.dumps({"version": 1, "set": held, "id": probe, "result": result, "ratchet": result == "FAIL",
                            "timed_out": show == "timeout", "counted_ms": counted, "limit_ms": 10000}) + "\n")
    if result == "FAIL":
        failed.append((held, probe))
for held, probe in failed if args[0] != "--alone" else []:
    if held == "public":
        print(f"RATCHET {probe} is listed in PASSING.txt and is now FAIL")
    else:
        print(f"RATCHET a holdout probe of {probe.rsplit('/', 1)[0]} that passed no longer passes")
sys.exit(1 if failed and args[0] != "--alone" else 0)
"""


class TimedProbeTest(FailureOriginTest.__base__):
    """failure-origin.md, "A probe at its limit"."""
    narrow_report = FailureOriginTest.narrow_report
    ratchet = staticmethod(FailureOriginTest.ratchet)
    held_ratchet = staticmethod(FailureOriginTest.held_ratchet)
    probe, sealed = "Foundation/Demo/p", "Foundation/Sealed/zz_sealed"

    def setUp(self):
        super().setUp()
        FailureOriginTest.narrow_fixture(self, TIMED_JUDGE)
        self.counts = self.path / ".git/counts"

    def environment(self, item, main):
        shutil.rmtree(self.counts, ignore_errors=True)
        self.counts.mkdir()
        self.ran.write_text("")
        return dict(scratch_env(), REPLAYS=str(self.log), RAN=str(self.ran), BUILD_STATUS="0", COUNTS=str(self.counts),
                    TIMES=json.dumps({"item": item, "main": main}))

    def origin(self, item, main, probe=None, lines=None):
        probe = probe or self.probe
        (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
        self.narrow_report(lines or [self.ratchet(probe)])
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True, text=True,
                             env=self.environment({probe: item}, {probe: main}), timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        self.assertNotIn("zz_", ran.stdout)
        answer = json.loads(ran.stdout)
        self.assertNotIn("unavailable", answer)
        return answer

    def verdict(self, answer, side, unit=None):
        unit = [self.command, unit or self.probe]
        self.assertEqual({key: answer[key] for key in ("item", "main", "varying")},
                         {key: [unit] if key == side else [] for key in ("item", "main", "varying")})

    def alone(self):
        return [run[0] for run in map(json.loads, self.ran.read_text().splitlines()) if run[1] == "--alone"]

    def test_a_probe_at_the_limit_on_both_trees_is_mains(self):
        answer = self.origin(["timeout", 9990, "timeout"], [9995, "timeout", 9000])
        self.verdict(answer, "main")
        self.assertEqual(self.alone(), ["item", "main", "item", "main"])
        self.assertEqual(answer["timed"], [{"unit": [self.command, self.probe], "item": [10005, 9990, 10005],
                                            "main": [9995, 10005, 9000]}])

    def test_a_probe_slow_on_the_item_alone_is_the_items(self):
        self.verdict(self.origin(["timeout"], [3000, 7999, 3000]), "item")

    def test_a_run_on_main_at_the_bound_makes_it_mains(self):
        self.verdict(self.origin(["timeout"], [3000, 3000, 8000]), "main")

    def test_a_probe_that_ran_out_in_company_only_is_varying(self):
        answer = self.origin(["timeout", 3000], [3000])
        self.verdict(answer, "varying")
        self.assertEqual(answer["seen_alone"], [[self.command, self.probe]])

    def test_an_unreadable_time_counts_as_at_the_limit(self):
        answer = self.origin(["timeout"], [3000, "unreadable", 3000])
        self.verdict(answer, "main")
        self.assertEqual(answer["timed"][0]["main"], [3000, None, 3000])

    def test_a_time_out_on_main_alone_runs_the_probe_again(self):
        self.verdict(self.origin([3000], ["timeout", 3000]), "main")
        self.assertEqual(len(self.alone()), 4)

    def test_the_reports_time_out_runs_the_probe_again(self):
        line = '    the probe did not finish on Linux: status "timeout" \u2014 the probe ran longer than 10 seconds'
        self.verdict(self.origin([3000], [8500], lines=[self.ratchet(self.probe), line]), "main")

    def test_a_probe_that_fails_by_a_value_is_judged_as_before(self):
        for item, main, side in ((["timeout", "value", "timeout"], [3000], "item"),
                                 (["timeout"], [3000, "value"], "item"),
                                 (["value"], [9000], "item")):
            with self.subTest(item=item, main=main):
                answer = self.origin(item, main)
                self.verdict(answer, side)
                self.assertNotIn("timed", answer)

    def test_a_holdout_probe_is_judged_by_its_times_and_withheld(self):
        answer = self.origin(["timeout"], [3000, 9000], probe=self.sealed,
                             lines=[self.held_ratchet("Foundation/Sealed")])
        self.verdict(answer, "main", "Foundation/Sealed")
        self.assertEqual(answer["timed"], [{"unit": [self.command, "Foundation/Sealed"], "withheld": True}])

    def test_an_area_with_a_probe_the_times_cannot_judge_is_judged_as_before(self):
        new = "Foundation/Sealed/zz_new"
        source = "/".join(["conformance", "holdout", new + ".swift"])
        write(self.wt / source, "// probe\n")
        git(self.wt, "add", "--", source)
        git(self.wt, "commit", "-qm", "add a probe")
        self.narrow_report([self.held_ratchet("Foundation/Sealed")])
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True, text=True,
                             env=self.environment({self.sealed: ["timeout"], new: ["value"]}, {self.sealed: [9000]}),
                             timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        self.assertNotIn("zz_", ran.stdout)
        answer = json.loads(ran.stdout)
        self.verdict(answer, "item", "Foundation/Sealed")
        self.assertNotIn("timed", answer)
        self.assertEqual(self.alone(), [])

    def test_a_probe_new_on_the_item_is_judged_as_before(self):
        write(self.wt / "conformance/probes/Foundation/Demo/n.swift", "// probe\n")
        git(self.wt, "add", "--", "conformance/probes/Foundation/Demo/n.swift")
        git(self.wt, "commit", "-qm", "add a probe")
        answer = self.origin(["timeout"], [100], probe="Foundation/Demo/n")
        self.verdict(answer, "item", "Foundation/Demo/n")
        self.assertEqual(self.alone(), [])

    def resolved(self, shows):
        run_dir = self.path / ".git/recheck"
        run_dir.mkdir(exist_ok=True)
        ran = subprocess.run(
            ["harness/failure-origin", "--recheck", git(self.root, "rev-parse", "main").strip(), ITEM],
            cwd=self.root, input=json.dumps([[self.command, self.probe]]), capture_output=True, text=True,
            env=dict(self.environment({}, {self.probe: [shows]}), NASHI_RUN_DIR=str(run_dir)),
            timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))
        return json.loads((run_dir / "result.json").read_text())["resolved"]

    def test_recheck_resolves_a_timed_unit_only_below_the_bound(self):
        self.verdict(self.origin(["timeout"], ["timeout"]), "main")
        for shows, resolved in ((7999, True), (8000, False), ("timeout", False), ("unreadable", False)):
            with self.subTest(shows=shows):
                self.assertEqual(self.resolved(shows), resolved)

    def test_recheck_does_not_hold_for_a_probe_that_main_quarantined_or_removed(self):
        self.verdict(self.origin(["timeout"], ["timeout"]), "main")
        self.assertIs(self.resolved("quarantined"), True)
        source = "conformance/probes/" + self.probe + ".swift"
        git(self.root, "rm", "-q", "--", source)
        git(self.root, "commit", "-qm", "remove the probe", "--", source)
        self.assertIs(self.resolved("timeout"), True)


class NarrowCasesTest(FailureOriginTest.__base__):
    """failure-origin.md, "Narrow replay of test cases"."""
    one_test_stand_ins = FailureOriginTest.one_test_stand_ins
    swift, other = "Suite.testOne", "Suite.testTwo"
    python = "test_x (test_build.BuildTests.test_x)"

    def setUp(self):
        super().setUp()
        self.suites = self.one_test_stand_ins()

    def only(self, *selectors):
        return "tools/build --test --only " + ",".join(selectors)

    def units(self, *cases):
        return [[self.suites, case] for case in cases]

    def origin(self, *cases, extra=(), status=1, **trees):
        lines = [*("check-suites: failed test case " + case for case in cases), *extra]
        report = CheckSignatureTest.check([(self.suites, "\n".join(lines))])
        write(self.wt / ".build/check.out",
              report.replace(f"(status 1): {self.suites}", f"(status {status}): {self.suites}"))
        self.log.unlink(missing_ok=True)
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", **trees)
        ran = subprocess.run(["harness/failure-origin", "--version", "3", ITEM], cwd=self.root, capture_output=True,
                             text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        answer = json.loads(ran.stdout)
        self.assertEqual(answer.pop("version"), 3)
        answer.pop("observations", None)
        answer.pop("unobserved", None)
        return answer, [line.split("|")[-1] for line in self.log.read_text().splitlines()]

    def answer(self, item=(), main=(), varying=(), narrow=(), whole=(), **more):
        answer = dict(item=self.units(*item), main=self.units(*main), varying=self.units(*varying),
                      replayed=dict(narrow=self.units(*narrow), whole=self.units(*whole)), **more)
        if set(varying) & set(narrow):
            answer["seen_alone"] = self.units(*sorted(set(varying) & set(narrow)))
        return answer

    @property
    def whole_runs(self):
        return ["whole", self.build, "whole"]

    def failed_before(self, case, days):
        row = dict(time_ns=time.time_ns() - days * 86400 * 10**9, item="Demo/other", branch="a" * 40,
                   main="b" * 40, command=self.suites, case=case)
        write(self.path / "harness/state/flaky/observations.jsonl", json.dumps(row) + "\n")

    def test_a_case_of_the_items_own_is_judged_by_runs_of_it_alone_without_a_whole_build(self):
        self.assertEqual(self.origin(self.swift, ITEM_CASES="Suite/testOne"),
                         (self.answer(item=[self.swift], narrow=[self.swift]), [self.only("Suite/testOne")] * 2))

    def test_a_case_main_has_too_is_mains(self):
        self.assertEqual(
            self.origin("Module." + self.swift, ITEM_CASES="Suite/testOne", MAIN_CASES="Suite/testOne"),
            (self.answer(main=["Module." + self.swift], narrow=["Module." + self.swift]),
             [self.only("Suite/testOne")] * 2))

    def test_a_case_seen_alone_is_varying_and_runs_whole_when_it_fails_again(self):
        self.assertEqual(self.origin(self.swift),
                         (self.answer(varying=[self.swift], narrow=[self.swift]), [self.only("Suite/testOne")] * 2))
        self.assertEqual(self.origin(self.swift, ITEM_WHOLE=self.swift),
                         (self.answer(item=[self.swift], whole=[self.swift]), self.whole_runs))

    def repeated(self, case, item, main):
        return dict(unit=[self.suites, case], item=dict(runs=3, failed=item), main=dict(runs=3, failed=main))

    def sides(self):
        return ["main" if line.split("|")[0].endswith("/main") else "item"
                for line in self.log.read_text().splitlines()]

    def test_a_case_the_ledger_had_failing_this_week_runs_alone_twice_more_on_each_tree(self):
        narrow = [self.only("Suite/testOne")] * 6
        record = self.path / "harness/state/failure-origin" / (self.wt.name + ".json")
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        turns = lambda *runs: ";".join(f"Suite/testOne#{run}" for run in runs)
        for name, trees, item, main in (
                ("every run on the item alone", dict(ITEM_CASES="Suite/testOne"), 3, 0),
                ("passed once on the item", dict(ITEM_CASES=turns(1, 3)), 2, 0),
                ("passed both times more on the item", dict(ITEM_CASES=turns(1)), 1, 0),
                ("failed once on main", dict(ITEM_CASES="Suite/testOne", MAIN_CASES=turns(3)), 3, 1),
                ("failed both times more on main", dict(ITEM_CASES="Suite/testOne", MAIN_CASES=turns(2, 3)), 3, 2)):
            with self.subTest(name):
                record.unlink(missing_ok=True)
                self.failed_before(self.swift, 6)
                if (item, main) == (3, 0):
                    expected = self.answer(item=[self.swift], narrow=[self.swift])
                else:
                    expected = self.answer(varying=[self.swift], narrow=[self.swift])
                expected["repeated"] = [self.repeated(self.swift, item, main)]
                # No whole run is made, and each tree runs the case three times.
                self.assertEqual(self.origin(self.swift, **trees), (expected, narrow))
                self.assertEqual(self.sides(), ["item", "main"] * 3)
                observed = [json.loads(line) for line in ledger.read_text().splitlines()]
                self.assertEqual([row["case"] for row in observed if row["item"] == ITEM],
                                 [self.swift] if expected["varying"] else [])

    def test_only_the_case_the_ledger_speaks_of_runs_again(self):
        self.failed_before(self.other, 1)
        both = self.only("Suite/testOne", "Suite/testTwo")
        self.assertEqual(
            self.origin(self.swift, self.other, ITEM_CASES="Suite/testOne;Suite/testTwo"),
            (self.answer(item=[self.swift, self.other], narrow=[self.swift, self.other],
                         repeated=[self.repeated(self.other, 3, 0)]),
             [both] * 2 + [self.only("Suite/testTwo")] * 4))

    def test_a_repeated_run_without_a_verdict_is_followed_by_whole_runs(self):
        alone = self.only("Suite/testOne")
        for name, trees, runs in (
                ("missing on the item", dict(ITEM_MISSING="Suite/testOne#2"), 3),
                ("crash on main", dict(ITEM_CASES="Suite/testOne", MAIN_CRASH="Suite/testOne#3"), 6)):
            with self.subTest(name):
                self.failed_before(self.swift, 6)
                trees = dict(dict(ITEM_CASES="Suite/testOne", ITEM_WHOLE=self.swift), **trees)
                self.assertEqual(self.origin(self.swift, **trees),
                                 (self.answer(item=[self.swift], whole=[self.swift]),
                                  [alone] * runs + self.whole_runs))

    def test_the_ledger_speaks_only_of_the_case_and_of_the_last_seven_days(self):
        for case, days, more in ((self.swift, 8, False), (self.other, 1, False), (self.swift, 6, True)):
            with self.subTest(case=case, days=days):
                (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
                self.failed_before(case, days)
                expected = self.answer(item=[self.swift], narrow=[self.swift])
                if more:
                    expected["repeated"] = [self.repeated(self.swift, 3, 0)]
                self.assertEqual(self.origin(self.swift, ITEM_CASES="Suite/testOne"),
                                 (expected, [self.only("Suite/testOne")] * (6 if more else 2)))

    def test_an_unreadable_ledger_is_not_read_as_no_failure(self):
        ledger = self.path / "harness/state/flaky/observations.jsonl"
        write(ledger, "{}\n")
        answer, runs = self.origin(self.swift, ITEM_CASES="Suite/testOne", ITEM_WHOLE=self.swift,
                                   MAIN_WHOLE=self.swift)
        self.assertRegex(answer.pop("record_error"), r"^flaky observations: .*observations\.jsonl:1: ")
        self.assertEqual((answer, runs), (self.answer(main=[self.swift], whole=[self.swift]),
                                          [self.only("Suite/testOne")] * 2 + self.whole_runs))

    def test_swift_and_python_cases_run_together_and_are_laid_apart(self):
        both = self.only("Suite/testOne", "test_build.BuildTests.test_x")
        self.assertEqual(
            self.origin(self.swift, self.python, extra=["check-suites: python tests account for "
                                                        "NashiBuildTests.testSwiftPMBuildCommand",
                                                        "Traceback (most recent call last):"],
                        ITEM_CASES="Suite/testOne;test_build.BuildTests.test_x",
                        MAIN_CASES="test_build.BuildTests.test_x"),
            (self.answer(item=[self.swift], main=[self.python], narrow=[self.swift, self.python]), [both, both]))

    def test_a_listed_case_is_left_out_of_the_runs_of_the_one_beside_it(self):
        write(self.path / "harness/flaky-tests.txt", f"{self.suites}\t{self.other}\tharness/flaky-Suite\n")
        git(self.root, "commit", "-qm", "list a case", "--", "harness/flaky-tests.txt")
        answer, runs = self.origin(self.swift, self.other, ITEM_CASES="Suite/testOne")
        # The listing is a commit of main that the item lacks: the case also runs on the landing's base.
        self.assertEqual((answer, runs), (self.answer(item=[self.swift], narrow=[self.swift],
                                                      listed=self.units(self.other)),
                                          [self.only("Suite/testOne")] * 3))

    def test_a_report_that_may_leave_a_failure_out_runs_the_whole_command(self):
        reports = dict(
            status=dict(status=3),
            cut=dict(extra=["make check: ... earlier output omitted ..."]),
            crash=dict(extra=["tools/build: error: /b/x-test-runner ended with status -11"]),
            signal=dict(extra=["error: Exited with unexpected signal code 4: received signal"]),
            traceback=dict(extra=["Traceback (most recent call last):"]),
            unended=dict(extra=["check-suites: the build log shows no result for the suite Suite; is it there?"]))
        for name, change in reports.items():
            with self.subTest(name):
                (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
                answer, runs = self.origin(self.swift, ITEM_WHOLE=self.swift, **change)
                if name == "status":
                    # A replayed status 1 beside a reported status 3 is still the case's.
                    self.assertEqual(runs, self.whole_runs)
                else:
                    self.assertEqual((answer, runs),
                                     (self.answer(item=[self.swift], whole=[self.swift]), self.whole_runs))

    def test_a_suite_without_a_named_case_runs_the_whole_command(self):
        answer, runs = self.origin(self.swift, extra=["check-suites: the suite Silent did not pass (log /x)"],
                                   ITEM_WHOLE=self.swift)
        self.assertEqual(runs, self.whole_runs)
        self.assertEqual(answer["replayed"], dict(narrow=[], whole=self.units("Silent", self.swift)))

    def test_a_run_of_the_cases_without_a_verdict_is_followed_by_whole_runs(self):
        narrow = [self.only("Suite/testOne")] * 2
        for name, trees in (("missing on the item", dict(ITEM_MISSING="Suite/testOne")),
                            ("missing on main", dict(MAIN_MISSING="Suite/testOne", ITEM_CASES="Suite/testOne")),
                            ("crash on the item", dict(ITEM_CRASH="Suite/testOne")),
                            ("crash on main", dict(MAIN_CRASH="Suite/testOne", ITEM_CASES="Suite/testOne"))):
            with self.subTest(name):
                self.assertEqual(self.origin(self.swift, ITEM_WHOLE=self.swift, **trees),
                                 (self.answer(item=[self.swift], whole=[self.swift]), narrow + self.whole_runs))

    def test_a_tree_without_the_narrow_replay_runs_the_whole_command(self):
        git(self.wt, "rm", "-q", "--", "harness/replay_cases.py")
        git(self.wt, "commit", "-qm", "an older tree", "--", "harness/replay_cases.py")
        self.assertEqual(self.origin(self.swift, ITEM_WHOLE=self.swift),
                         (self.answer(item=[self.swift], whole=[self.swift]), self.whole_runs))

    def test_a_run_is_judged_only_when_every_case_ended_and_every_failure_is_named(self):
        cases = self.load_script("harness/replay_cases.py")
        ran = "$ /b/T-test-runner Suite/testOne"
        failed = "Test Case 'Suite.testOne' failed (0.1 seconds)"
        passed = "Test Case 'Suite.testOne' passed (0.1 seconds)"
        ended = "tools/build: error: /b/T-test-runner Suite/testOne ended with status "
        self.assertEqual(cases.judge([self.swift], 1, [ran, failed, ended + "1"]), ({self.swift}, None))
        self.assertEqual(cases.judge([self.swift], 0, [ran, passed]), (set(), None))
        for status, lines in ((0, [ran]), (1, [ran, passed, ended + "1"]), (1, [ran, failed, ended + "-4"]),
                              (0, [ran, failed]), (1, [ran, passed])):
            with self.subTest(status=status, lines=lines):
                failures, why = cases.judge([self.swift], status, lines)
                self.assertIsNone(failures)
                self.assertTrue(why)


class ListedWhileLandingTest(FailureOriginFixture):
    """failure-origin.md, "Listed units", through the real landing and failure-origin."""
    case = "test_example (__main__.Runner)"
    own = "test_own (__main__.Runner)"
    repair = "harness/flaky-test_long_run"
    unit = "python3 harness/tests/test_long_run.py"

    def setUp(self):
        super().setUp()
        self.command = self.unit
        # The replayed test fails the cases that CASES names, and may list the first on main meanwhile.
        write(self.path / "harness/tests/test_long_run.py", f"""import os, subprocess, sys
with open(os.environ["REPLAYS"], "a") as log:
    log.write(os.getcwd() + "|||test\\n")
if os.environ.get("LIST_IN_REPLAY"):
    root = {self.root!r}
    with open(os.path.join(root, "harness/flaky-tests.txt"), "w") as listing:
        listing.write(os.environ["LIST_IN_REPLAY"])
    subprocess.run(["git", "-C", root, "commit", "-qm", "list", "--", "harness/flaky-tests.txt"])
# The cases fail in the item's worktree alone, not on the detached checkout of main.
cases = os.environ["CASES"] if os.path.basename(os.path.dirname(os.getcwd())) == ".worktrees" else ""
for name in cases.split(","):
    if name:
        print("FAIL: " + name)
sys.exit(bool(cases))
""")
        git(self.root, "add", "--", "harness/tests/test_long_run.py")
        git(self.root, "commit", "-qm", "stand-in unit test")

    def entry(self, case=None, repair=None):
        return f"{self.command}\t{case or self.case}\t{repair or self.repair}\n"

    def failed(self, *cases, status=1):
        report = CheckSignatureTest.check([(self.command, "\n".join("FAIL: " + case for case in cases))])
        return report.replace("(status 1)", f"(status {status})")

    def list_on_main(self, *entries):
        write(self.path / "harness/flaky-tests.txt", "".join(entries))
        git(self.root, "commit", "-qm", "list a flaky test", "--", "harness/flaky-tests.txt")

    def origin(self, *cases, item_fails=(), args=(), listing="", status=1):
        if not Path(self.wt).exists():
            subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        write(self.wt / ".build/check.out", self.failed(*cases, status=status))
        self.log.unlink(missing_ok=True)
        env = dict(scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", CASES=",".join(item_fails),
                   LIST_IN_REPLAY=listing)
        ran = subprocess.run(["harness/failure-origin", "--version", "3", *args, ITEM], cwd=self.root,
                             capture_output=True, text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        replays = self.log.read_text().splitlines() if self.log.exists() else []
        answer = json.loads(ran.stdout)
        if "--listed" not in args:
            self.assertEqual(answer.pop("version"), 3)
        if "replayed" in answer:
            self.assertEqual(answer.pop("replayed"),
                             dict(narrow=[], whole=sorted(answer["item"] + answer["main"] + answer["varying"])))
        return answer, sum(line.endswith("|test") for line in replays)

    def units(self, *cases):
        return [[self.command, case] for case in cases]

    def test_a_case_listed_during_the_check_is_not_replayed(self):
        # The item's tree has no entry: only main's list says so.
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        self.list_on_main(self.entry())
        answer, replays = self.origin(self.case, item_fails=[self.case])
        self.assertEqual(answer, {"item": [], "main": [], "varying": [], "listed": self.units(self.case)})
        self.assertEqual(replays, 0)

    def test_a_case_listed_during_the_replay_is_not_laid_to_the_item(self):
        answer, replays = self.origin(self.case, item_fails=[self.case], listing=self.entry())
        self.assertEqual(answer, {"item": [], "main": [], "varying": [], "listed": self.units(self.case)})
        self.assertEqual(replays, 2)

    def test_a_listed_case_beside_one_of_the_items_own_leaves_that_one_to_the_item(self):
        self.list_on_main(self.entry())
        both = [self.case, self.own]
        answer, replays = self.origin(*both, item_fails=both)
        self.assertEqual({key: answer[key] for key in ("item", "main", "listed")},
                         {"item": self.units(self.own), "main": [], "listed": self.units(self.case)})
        self.assertEqual(replays, 2)

    def test_the_item_that_repairs_the_entry_still_answers_for_it(self):
        self.list_on_main(self.entry(repair=ITEM))
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        # The repair removes the entry on its branch.
        write(self.wt / "harness/flaky-tests.txt", "")
        git(self.wt, "commit", "-qm", "repair the test", "--", "harness/flaky-tests.txt")
        answer, replays = self.origin(self.case, item_fails=[self.case])
        self.assertEqual(answer, {"item": self.units(self.case), "main": [], "varying": []})
        self.assertEqual(replays, 2)

    def test_a_command_that_did_not_exit_1_is_not_excused(self):
        self.list_on_main(self.entry())
        self.assertEqual(self.origin(self.case, args=["--listed"], status=2), ({"listed": []}, 0))
        self.assertEqual(self.origin(self.case, args=["--listed"]), ({"listed": self.units(self.case)}, 0))

    def test_a_malformed_main_list_fails_the_judge(self):
        self.list_on_main("not an entry\n")
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)
        write(self.wt / ".build/check.out", self.failed(self.case))
        ran = subprocess.run(["harness/failure-origin", ITEM], cwd=self.root, capture_output=True,
                             text=True, env=scratch_env(), timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stdout), (2, ""))
        self.assertIn("cannot read main's flaky test list", ran.stderr)

    def lands(self):
        return sum("shell start [.] harness/land " in line for line in (self.run_dir / "log").read_text().splitlines())

    def roles(self):
        return [call["role"] for call in self.calls()]

    def test_a_listed_failure_lands_again_without_a_worker(self):
        self.scenario({"implementer": {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}})
        with patch.dict(os.environ, CASES=self.case):
            result = self.run_reports([self.failed(self.case)])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.roles(), ["implementer", "reviewer"])
        self.assertEqual(self.lands(), 2)

    def test_the_fourth_listed_failure_in_a_row_blocks_the_run(self):
        self.scenario({"implementer": {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}})
        with patch.dict(os.environ, CASES=self.case):
            result = self.run_reports([self.failed(self.case)] * 4)
        self.assertEqual((result["status"], result["forPlanner"]["failures"]),
                         ("blocked", {"main": [], "varying": [], "listed": self.units(self.case)}), result)
        self.assertEqual(self.lands(), 4)
        self.assertEqual(self.roles(), ["implementer", "reviewer"])

    def test_three_listed_failures_in_a_row_still_land(self):
        self.scenario({"implementer": {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}})
        with patch.dict(os.environ, CASES=self.case):
            result = self.run_reports([self.failed(self.case)] * 3)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.lands(), 4)

    def test_a_case_listed_after_the_workers_answer_lands_again(self):
        # The repair changes nothing, and main lists the case while the worker answers.
        self.scenario({"implementer": {"turns": [{}, {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}]}})
        with patch.dict(os.environ, CASES=self.case):
            result = self.run_reports([self.failed(self.case)])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.roles()[:3], ["implementer", "reviewer", "implementer"])
        self.assertEqual(self.roles().count("implementer"), 2)
        self.assertEqual(self.lands(), 2)


    def record_whole_checks(self, failed=None):
        """Has the stand-in check record its run as whole, as tools/check does; `failed` replaces
        the commands the record names."""
        write(self.path / "check.py", f"""# SPDX-License-Identifier: Apache-2.0
import json, os, sys
from pathlib import Path
queue = Path(os.environ["REPORTS"])
reports = json.loads(queue.read_text())
if reports:
    report = reports.pop(0)
    print(report, end="")
    queue.write_text(json.dumps(reports))
    said = report.splitlines()[-1].removeprefix("make check: FAILED: ").split("; ")
    Path(".build").mkdir(exist_ok=True)
    Path(".build/check-run.json").write_text(json.dumps(dict(version=1, failed={failed!r} or said)))
    sys.exit(1)
""")
        git(self.root, "commit", "-qm", "record whole checks", "--", "check.py")

    def continuations(self):
        return sum(f"shell start [.] harness/land {ITEM} --listed" in line
                   for line in (self.run_dir / "log").read_text().splitlines())

    def test_a_kept_check_is_gone_on_with_and_not_run_again(self):
        self.record_whole_checks()
        self.scenario({"implementer": {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}})
        with patch.dict(os.environ, CASES=self.case):
            # One report: a second check would find none and pass, so the counts below tell them apart.
            result = self.run_reports([self.failed(self.case)])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(self.roles(), ["implementer", "reviewer"])
        self.assertEqual((self.lands(), self.continuations()), (2, 1))
        log = (self.run_dir / "log").read_text().splitlines()
        first, second = (index for index, line in enumerate(log) if f"shell start [.] harness/land {ITEM}" in line)
        self.assertEqual([line for line in log[first:second] if "harness/preland-lints" in line], [])

    def test_only_the_landings_anew_count_toward_the_three(self):
        # The record names another command than the report, so no check is gone on with.
        self.record_whole_checks(failed=["tools/build --build-tests"])
        self.scenario({"implementer": {"mainEdit": ["harness/flaky-tests.txt", self.entry()]}})
        with patch.dict(os.environ, CASES=self.case):
            result = self.run_reports([self.failed(self.case)] * 4)
        self.assertEqual((result["status"], result["forPlanner"]["failures"]),
                         ("blocked", {"main": [], "varying": [], "listed": self.units(self.case)}), result)
        self.assertEqual((self.lands(), self.continuations()), (8, 4))


class FixConflictTest(Scratch):
    """Exercise the item result contract (harness/item-result.md, version 1)."""
    kind = "fix"
    check = {"status": "check-failed", "output": "failed-check.out"}
    conflict = {"moveMain": ["Sources/owned.txt"]}
    owner_step = ["implementer", "continue-rebase"]
    repeat = "The previous repair changed nothing of this failure."
    repeated_check = "check-failed: item failure returned after its owner answered"
    oracle = ["Oracle", "oracle-request", "commit-goldens"]
    repair = ["Spec and probes", "probe-author"] + oracle
    work = ["Work", "implementer"]
    review = ["Review", "reviewer"]
    land = ["Land", "preland-lints", "land"]
    clean_review = review + ["findings-holdout"]
    clean = work + clean_review + land

    def setUp(self):
        super().setUp()
        root = Path(self.root)
        self.line = LINE.replace(" fix ", f" {self.kind} ")
        (root / "BACKLOG.md").write_text("# Backlog\n\n" + self.line + "\n")
        write(root / ".git/info/exclude", "/failed-check.out\n/conformance/holdout/.holdout-names-landing-*.txt\n"
              "/conformance/holdout/.holdout-names-change.txt\n")
        write(root / "harness/carrier-areas", f"""#!/bin/sh
echo '{{"sources":true,"listed":["{ITEM}"]}}'
""", 0o755)
        write(root / "harness/oracle-request", "#!/bin/sh\necho '{\"id\":\"job\"}'\n", 0o755)
        write(root / "harness/commit-goldens", "#!/bin/sh\nexit 0\n", 0o755)
        self.covering_probe("PASS", commit=False)
        # Inject only the failures. Once exhausted, let the real land merge the item.
        (root / "harness/land").rename(root / "harness/real-land")
        write(root / "harness/land", """#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, os, runpy, subprocess, sys
from pathlib import Path
if __name__ != "__main__":
    # Pre-landing checks import the real path rules without attempting a landing.
    land = runpy.run_path(str(Path(__file__).with_name("real-land")))
    for name in ("dirty_paths", "rebase_in_progress", "existing_rebase", "rebase"):
        globals()[name] = land[name]
else:
    path = Path(".git/land-failures")
    failures = json.loads(path.read_text())
    if failures:
        failure = failures.pop(0)
        path.write_text(json.dumps(failures))
        wt = Path(".worktrees", sys.argv[1].replace("/", "_"))
        if failure.get("status") == "check-failed":
            command = failure.pop("command", "tools/conform --changed Foundation")
            records = failure.pop("records", None)
            lines = ["$ " + command]
            lines.extend(failure.pop("diagnostics", []))
            if held := failure.pop("sealed", None):
                report = f"conformance/holdout/.holdout-names-landing-{len(failures)}.txt"
                (wt / report).write_text(held)
                for area in sorted({probe.rsplit("/", 1)[0] for probe in held.splitlines()}):
                    lines.append(f"RATCHET a holdout probe of {area} that passed no longer passes; report: {report}")
            for name in failure.pop("probes", ["demo"]):
                if command == "tools/conform --goldens":
                    lines.append("NO_GOLDEN Foundation/Demo/" + name + ": there is no golden")
                else:
                    lines.append("RATCHET Foundation/Demo/" + name + " is listed in PASSING.txt and is now FAIL")
            lines.extend(["make check: FAILED (status 1): " + command, "make check: FAILED: " + command])
            if collision_report := failure.pop("collisionReport", None):
                (wt / "conformance/holdout/.holdout-names-change.txt").write_text(collision_report)
            if records:
                lines = []
                for check, diagnostics in records:
                    lines.extend(["$ " + check, *diagnostics, "make check: FAILED (status 1): " + check])
                lines.append("make check: FAILED: " + "; ".join(check for check, _ in records))
            output = wt / failure["output"]
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_text("\\n".join(lines) + "\\n")
        if failure.get("status") == "judge-unable":
            failure["output"] = "failed-check.out"
            (wt / failure["output"]).write_text(failure["phases"]["judge_unable"] + "\\n")
        if "moveMain" in failure:
            paths = failure["moveMain"]
            for name in paths:
                target = Path(name)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(f"main fixture {len(failures)}\\n")
            subprocess.run(["git", "add", "--", *paths], check=True)
            subprocess.run(["git", "commit", "-qm", "advance main during landing", "--", *paths], check=True)
            if failure.get("early"):
                # The report of the real landing, marked as one whose check was ended (land-result.md).
                done = subprocess.run(["harness/real-land", *sys.argv[1:]], capture_output=True, text=True)
                report = json.loads(done.stdout)
                assert report["status"] == "conflict", report
                print(json.dumps(dict(report, early=dict(main="0" * 40, paths=paths))))
                sys.exit(done.returncode)
        elif "leave" not in failure:
            print(json.dumps(failure))
            sys.exit(1)
        for name in failure.get("leave", []):
            (wt / name).write_text("left behind")
    os.execv("harness/real-land", ["harness/real-land", *sys.argv[1:]])
""", 0o755)
        paths = ("BACKLOG.md", "harness", "conformance", "tools/conform")
        git(self.root, "add", "--", *paths)
        git(self.root, "commit", "-qm", "script landing failures", "--", *paths)
        self.dispatcher = self.load_script("tools/dispatch")
        self.run_dir = Path(self.dispatcher.RUNS, ITEM.replace("/", "_"))

    def seed_landing_conflicts(self, failures):
        root = Path(self.root)
        paths = sorted({path for failure in failures for path in failure.get("moveMain", [])})
        if paths:
            started = subprocess.run(["harness/item", "start", ITEM], cwd=root, check=True,
                                     capture_output=True, text=True)
            wt = Path(started.stdout.strip())
            for path in paths:
                write(wt / path, "branch fixture\n")
            git(wt, "add", "--", *paths)
            role = "spec-author" if all(path.startswith(("api-docs/", "docs/spec/")) for path in paths) else "implementer"
            git(wt, "commit", "-qm", f"seed conflict fixture\n\nNashi-Role: {role}", "--", *paths)
            subprocess.run(["harness/item", "park", ITEM], cwd=root, check=True, capture_output=True)
            write(root / ".git/owner-default", "")

    def run_item(self, failures, *, delegated_spec=False, settings=None):
        self.seed_landing_conflicts(failures)
        path = Path(self.root, ".git/land-failures")
        path.write_text(json.dumps(failures))
        result = self.flow(self.kind, dict(ARGS, kind=self.kind), settings=settings)
        self.assertEqual(json.loads(path.read_text()), [], result)
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": self.kind}))
        self.assert_owners([call for call in self.calls() if not call["task"].startswith("Resolve this rebase stop")
                            and not (delegated_spec and (call["role"], call["phase"]) == ("implementer", "Spec and probes"))])
        return result

    def test_a_wait_for_another_landing_is_told_to_the_next_implementer_task_only(self):
        clash = dict(item="Foundation/Other", ended=True, declarations=[dict(
            name="Demo.value", kind="var", modules=["Foundation"], areas=["Foundation/Demo"],
            files=["Sources/other.swift"])])
        result = self.run_item([dict(self.check, clashes=[clash]), self.check | {"probes": ["other"]}])
        self.assertEqual(result["status"], "landed", result)
        first, second, third = [call for call in self.calls() if call["role"] == "implementer"]
        line = "- Foundation/Other: Demo.value (var; areas Foundation/Demo) in Sources/other.swift"
        self.assertNotIn(line, first["task"])
        self.assertIn(line, second["task"].splitlines())
        self.assertIn("Foundation/Other (its landing has ended):", second["task"].splitlines())
        self.assertNotIn(line, third["task"])
        self.assertFalse(Path(self.root, "harness/state/clashes/Foundation_Demo.txt").exists())

    def test_work_starts_with_what_the_other_running_items_declare(self):
        root = Path(self.root)
        write(root / "api-docs/Foundation.json", json.dumps({"module": "Foundation", "symbols": [
            {"name": "other()", "kind": "function", "area": "Foundation/Other"}]}))
        git(self.root, "add", "--", "api-docs/Foundation.json")
        git(self.root, "commit", "-qm", "name a symbol", "--", "api-docs/Foundation.json")
        other = root / ".worktrees/Foundation_Other"
        git(self.root, "worktree", "add", "-qb", "item/Foundation_Other", str(other))
        write(other / "Sources/other.swift", "public func other() {}\n")
        git(other, "add", "--", "Sources/other.swift")
        git(other, "commit", "-qm", "declare", "--", "Sources/other.swift")
        (root / ".build/debug").mkdir(parents=True)
        os.symlink(Path(ROOT, ".build/debug/swift-decls"), root / ".build/debug/swift-decls")
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        call, = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertIn("- Foundation/Other: other() (func; areas Foundation/Other) in Sources/other.swift",
                      call["task"].splitlines())

    def assert_route(self, expected, *, refused=False):
        # Include every phase line and agent start, plus the commands marking
        # the review checks, oracle requests, commits and landing attempts.
        route = []
        for line in (self.run_dir / "log").read_text().splitlines():
            step = line.split(" ", 1)[1]
            if step.startswith("phase "):
                route.append(step.removeprefix("phase "))
            elif step.startswith("agent ") and step.endswith(" start"):
                route.append(step.split()[1])
            elif step.startswith("shell start "):
                command = step.split("] ", 1)[1].removeprefix("../../")
                name = command.split()[0].removeprefix("harness/")
                if command.startswith("harness/preland-lints --continue-rebase "):
                    route.append("continue-rebase")
                    continue
                if name in ("findings-holdout", "carrier-areas", "oracle-request", "commit-goldens", "preland-lints", "land"):
                    route.append(name)
        initial = []
        if self.kind == "area":
            initial = ["Spec and probes", "spec-author", "probe-author"]
            if not refused:
                initial += self.oracle
        self.assertEqual(route, ["Start"] + initial + expected)
        self.assertEqual([c["role"] for c in self.calls()], [step for step in route if step in
                         ("spec-author", "probe-author", "implementer", "reviewer")])

    def assert_rounds(self, count, preland_stops=()):
        self.assert_route([step for i in range(count) for step in (self.clean[:-1] if i in preland_stops else self.clean)])
        steps = [line.split(" ", 1)[1] for line in (self.run_dir / "log").read_text().splitlines()]
        review = ["agent implementer start", "agent reviewer start", f"shell start [.] harness/preland-lints {ITEM}"]
        round_steps = review + [f"shell start [.] harness/land {ITEM}"]
        expected = [step for i in range(count) for step in (review if i in preland_stops else round_steps)]
        self.assertEqual([step for step in steps if step in round_steps], expected)
        return [c["task"] for c in self.calls() if c["role"] == "implementer"]

    def tick(self, now):
        with patch.object(self.dispatcher.time, "time", return_value=now), \
                patch.object(self.dispatcher, "start", return_value=123) as start:
            self.dispatcher.Loop().tick()
        return [call.args[2] for call in start.call_args_list]

    def test_code_finding_returns_to_work_and_review_before_land(self):
        finding = dict(file="Sources/demo.txt", problem="wrong count", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.work + self.review + ["findings-holdout"] + self.clean)
        self.assertEqual(json.loads(self.calls()[-2]["task"].splitlines()[1]), [finding])

    def test_repeated_review_stops_after_owners_leave_the_tree_unchanged(self):
        code = dict(file="Sources/demo.txt", problem="wrong count", where="code", mustFix=True)
        probe = dict(file="docs/spec/Foundation/Demo.md", problem="missing case", where="probe", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [code, probe]}] * 2 + [real_defect(2, 3)]},
                       "implementer": {"turns": [{}, {"noWrite": True, "summary": "Count is intentional."}]},
                       "probe-author": {"summary": "Existing coverage is sufficient."}})
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck")
        for text in (code["problem"], probe["problem"], "Count is intentional.", "Existing coverage is sufficient."):
            self.assertIn(text, result["reason"])
        checks = ["findings-holdout"] + (["carrier-areas"] if self.kind == "fix" else [])
        self.assert_route(self.work + self.review + checks +
                          ["Spec and probes", "probe-author", "Oracle"] + self.work +
                          self.review + ["findings-holdout", "reviewer"])

    def test_repeated_review_can_continue_after_owners_change_the_tree(self):
        finding = dict(file="Sources/demo.txt", problem="wrong count", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}] * 2},
                       "implementer": {"turns": [{}, {"contents": "x \n"}, {}]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route((self.work + self.review + ["findings-holdout"]) * 2 + self.clean)
        patches = [line.rsplit(" ", 1)[1] for line in (self.run_dir / "log").read_text().splitlines()
                   if " completed phase Work goal " in line]
        first, second, third = patches
        self.assertEqual(first, second)
        self.assertNotEqual(second, third)

    unmet_question = "Could a probe settle what you reported in unmet?"
    refusal_question = "The hook refused a tool call in this Work step."

    def assert_hook_refusal_retry(self, second, *, landed):
        self.scenario({"implementer": {"turns": [
            {"unmet": "The hook refused my read.", "hookRefusal": "current"}, second]}})
        result = self.run_item([])
        journal = Path(self.root, "harness/state/dispatch/events.jsonl")
        self.assertTrue(journal.is_file(), result)
        records = [json.loads(line) for line in journal.read_text().splitlines()]
        self.assertEqual(len(records), 1 + int("hookRefusal" in second))
        message = records[0]["message"]
        worker, retry = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertNotIn(self.refusal_question, worker["task"])
        self.assertEqual(retry["mode"], "fresh" if second.get("loseSession") else "continued")
        self.assertEqual(retry["task"].count(self.refusal_question), 1)
        self.assertIn("Hook rule: " + message, retry["task"])
        self.assertIn("`cat`, `sed -n`, `grep` or `rg` on its path, each as a plain command", retry["task"])
        self.assertIn("Never work around a rule about the holdout or PROMPT.md §2.", retry["task"])
        self.assertNotIn(self.unmet_question, retry["task"])
        self.assert_route(self.work + ["implementer"] + (self.clean_review + self.land if landed else []))
        if landed:
            self.assertEqual(result["status"], "landed", result)
        else:
            self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo",
                                          step_id=records[0]["step_id"],
                                          reason=second["unmet"] + "\nHook rule: " + message))
            # The reason has two lines; each line of the log is still a record of its own.
            for line in (self.run_dir / "log").read_text().splitlines():
                self.assertRegex(line, r"^\d{4}-\d\d-\d\dT[\d:.]+Z ")

    def test_work_hook_refusal_hands_rule_back_and_lands_after_work(self):
        self.assert_hook_refusal_retry({"summary": "Finished the work."}, landed=True)

    def test_work_hook_refusal_hands_rule_back_after_losing_session(self):
        self.assert_hook_refusal_retry({"summary": "Finished the work.", "loseSession": True}, landed=True)

    def test_work_hook_refusal_stops_with_rule_after_second_unmet(self):
        self.assert_hook_refusal_retry({"unmet": "The restriction still blocks the work.",
                                        "hookRefusal": "current"}, landed=False)

    def test_a_refusal_of_form_does_not_hide_another_of_the_same_step(self):
        point = "The restriction still blocks the work."
        self.scenario({"implementer": {"turns": [{"unmet": point, "hookRefusal": "form after another"}] * 2}})
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck", result)
        self.assertTrue(result["reason"].startswith(point + "\nHook rule: "), result)
        self.assertIn("explicit pathspecs", result["reason"])

    def test_work_hook_refusal_from_earlier_step_does_not_prompt(self):
        point = "The work remains blocked."
        verdict = dict(number=1, verdict="holds", reason="The goal requires the blocked work.")
        self.scenario({"implementer": {"turns": [
            {"unmet": "The work is blocked.", "hookRefusal": "earlier"},
            {"unmet": point}, {"unmet": point, "noWrite": True}]},
            "reviewer": {"output": json.dumps(dict(findings=[], unmetVerdicts=[verdict]))}})
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("Implementer: " + point, result["reason"])
        self.assertIn(verdict["reason"], result["reason"])
        journal = Path(self.root, "harness/state/dispatch/events.jsonl")
        record = json.loads(journal.read_text())
        self.assertEqual(record["step_id"], "earlier-work-step")
        self.assert_route(self.work + ["implementer"] + self.clean_review + self.work)
        for call in self.calls():
            self.assertNotIn(self.refusal_question, call["task"])

    def test_unmet_worker_goal_keeps_dirty_branch_without_review_or_landing(self):
        reason = "The real session could not start.\nThe worker verified the fixture only."
        confirmed = "The required session cannot start and a probe cannot supply it."
        self.scenario({"implementer": {"turns": [
            {"unmet": reason}, {"unmet": confirmed, "uncommitted": True}]}})
        main = git(self.root, "rev-parse", "main")
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo", reason=confirmed))
        self.assert_route(self.work + ["implementer"])
        first, retry = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertNotIn(self.unmet_question, first["task"])
        self.assertIn(self.unmet_question, retry["task"])
        self.assertNotIn(self.refusal_question, retry["task"])
        self.assertEqual(retry["mode"], "continued")
        self.assertEqual(git(self.root, "rev-parse", "main"), main)
        self.assertEqual(git(self.root, "show", "item/Foundation_Demo:Sources/demo.txt"), "x\n")
        self.assertEqual(Path(self.root, ".worktrees/Foundation_Demo/Sources/demo.txt").read_text(), "x\nx\n")

    def test_unmet_observation_becomes_a_probe_finding(self):
        point = "Verify the nonzero input still passes at landing."
        self.assert_observation_round({"unmet": "The golden omits the return value.", "open": [point]})
        reviewer, = [call for call in self.calls() if call["role"] == "reviewer"]
        self.assertIn(f"Open goal points reported by workers:\nimplementer:\n{point}\n", reviewer["task"])

    def test_probe_finding_without_unmet_needs_no_question(self):
        self.assert_observation_round()

    def assert_observation_round(self, first=None):
        finding = "Demo.value at input zero needs a probe recording its return value."
        turns = [{"probeFindings": [finding]}, {}]
        if first is not None:
            turns.insert(0, first)
        authors = ([{}] if self.kind == "area" else []) + [{"areas": [ITEM]}]
        self.scenario({"implementer": {"turns": turns}, "probe-author": {"turns": authors}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        retry_route = ["implementer"] if first is not None else []
        self.assert_route(self.work + retry_route + self.repair + self.clean)
        authors = [call for call in self.calls() if call["role"] == "probe-author"]
        self.assertEqual(json.loads(authors[-1]["task"].splitlines()[1]), [finding])
        workers = [call for call in self.calls() if call["role"] == "implementer"]
        retries = [call for call in workers if self.unmet_question in call["task"]]
        self.assertEqual(retries, workers[1:2] if first is not None else [])
        self.assertEqual([call["mode"] for call in workers], ["fresh"] + ["continued"] * (len(workers) - 1))
        self.assertIn(f"Probe finding 1:\n{finding}\n", workers[-1]["task"])

    def test_probe_repair_author_unmet_goal_stops_before_review_or_landing(self):
        reason = "The memo's missing behavior cannot be observed with the public API."
        self.scenario({"implementer": {"probeFindings": ["Missing coverage"]},
                       "probe-author": {"turns": ([{}] if self.kind == "area" else [])
                                        + [{"output": json.dumps(dict(summary="s", unmet=reason))}]}})
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo", reason=reason))
        self.assert_route(self.work + ["Spec and probes", "probe-author"])

    def test_empty_unmet_worker_goal_allows_review_and_landing(self):
        self.scenario({"implementer": {"output": '{"summary":"s","unmet":""}'}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean)

    def test_absent_unmet_worker_goal_allows_review_and_landing(self):
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean)

    def test_nonstring_unmet_worker_goal_is_rejected(self):
        self.scenario({"implementer": {"output": '{"summary":"s","unmet":null}'}})
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("expected a string in unmet", result["reason"])
        self.assert_route(self.work + ["implementer"])

    def test_first_goal_finding_returns_to_work_with_the_backlog_goal(self):
        finding = dict(file="Sources/demo.txt", problem="Goal unmet: the tests only run against a stand-in.",
                       where="other", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]}})
        goal = subprocess.run(["tools/next-work"], cwd=self.root, check=True, capture_output=True, text=True)
        backlog_goal, = [item["goal"] for item in json.loads(goal.stdout)["runnable"] if item["id"] == ITEM]
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.work + self.review + ["findings-holdout"] + self.clean)
        first_review, repair = self.calls()[-3:-1]
        self.assertEqual(first_review["task"].splitlines()[-2], "Goal of the item: " + backlog_goal)
        self.assertEqual(json.loads(repair["task"].splitlines()[1]), [finding])

    def test_repeated_goal_finding_stops_even_after_branch_changes(self):
        first = dict(file="Sources/demo.txt", problem="Goal unmet: the tests only run against a stand-in.",
                     where="other", mustFix=True)
        second = dict(first, line=20)
        self.scenario({"reviewer": {"turns": [{"findings": [first]}, {"findings": [second]}, real_defect(1)]}})
        main = git(self.root, "rev-parse", "main")
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo",
                                     reason=second["problem"]))
        self.assert_route((self.work + self.review + ["findings-holdout"]) * 2 + ["reviewer"])
        self.assertEqual(git(self.root, "rev-parse", "main"), main)
        self.assertEqual(git(self.root, "show", "item/Foundation_Demo:Sources/demo.txt"), "x\nx\n")
        count = len(self.calls())
        self.assertEqual(self.flow(self.kind, dict(ARGS, kind=self.kind))["status"], "landed")
        next_work = next(call for call in self.calls()[count:] if call["role"] == "implementer")
        self.assertTrue(next_work["task"].endswith(
            f"\nPrevious run's failure:\n{second['problem']}\nITEM: {ITEM}"))

    def test_new_goal_finding_stops_when_first_answer_leaves_branch_unchanged(self):
        first = dict(file="Sources/demo.txt", problem="Goal unmet: missing observation.",
                     where="other", mustFix=True)
        second = dict(first, problem="Goal unmet: missing implementation.")
        self.scenario({"reviewer": {"turns": [{"findings": [first]}, {"findings": [second]}, real_defect(1)]},
                       "implementer": {"turns": [{}, {"noWrite": True, "summary": "No change."}]}})
        main = git(self.root, "rev-parse", "main")
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(result["reason"].split("\n\n")[0],
                         "Review returned must-fix findings again on the unchanged tree.")
        for value in (first["problem"], second["problem"], "No change."):
            self.assertIn(value, result["reason"])
        self.assert_route((self.work + self.review + ["findings-holdout"]) * 2 + ["reviewer"])
        self.assertEqual(git(self.root, "rev-parse", "main"), main)

    def test_new_goal_finding_returns_to_work_after_new_probes_and_goldens(self):
        first = dict(file="Sources/demo.txt", problem="Goal unmet: missing observation.",
                     where="other", mustFix=True)
        second = dict(first, problem="Goal unmet: the observed behavior is not implemented.")
        probe = f"conformance/probes/{ITEM}/public_goal.swift"
        golden = f"conformance/goldens/{ITEM}/public_goal.json"
        root = Path(self.root)
        write(root / "harness/oracle-request", f"""#!/bin/sh
if [ -f {probe} ]; then
    mkdir -p conformance/goldens/{ITEM} || exit $?
    echo '{{"value":1}}' > {golden} || exit $?
fi
echo '{{"id":"job"}}'
""", 0o755)
        write(root / "harness/commit-goldens", f"""#!/bin/sh
if [ -f {golden} ]; then
    git add -- {golden} && git commit -qm 'record observation' -- {golden} || exit $?
fi
""", 0o755)
        git(self.root, "commit", "-qm", "script new observation", "--",
            "harness/oracle-request", "harness/commit-goldens")
        initial = [{}] if self.kind == "area" else []
        self.scenario({"reviewer": {"turns": [{"findings": [first]}, {"findings": [second]}]},
                       "implementer": {"turns": [{}, {"noWrite": True, "probeFindings": ["Missing observation."]},
                                                  {"noWrite": True}, {}]},
                       "probe-author": {"turns": initial + [{"areas": [ITEM], "addPublic": "public_goal"}]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.work + self.review + ["findings-holdout"] + self.work +
                          self.repair + self.work + self.review + ["findings-holdout"] + self.clean)
        workers = [call for call in self.calls() if call["role"] == "implementer"]
        self.assertEqual(json.loads(workers[1]["task"].splitlines()[1]), [first])
        self.assertEqual(json.loads(workers[3]["task"].splitlines()[1]), [second])
        self.assertEqual(git(self.root, "show", f"main:{probe}"), "// new public observation\n")
        self.assertEqual(json.loads(git(self.root, "show", f"main:{golden}")), {"value": 1})

    def test_other_must_fix_finding_breaks_the_goal_finding_streak(self):
        goal = dict(file="Sources/demo.txt", problem="Goal unmet: the tests only run against a stand-in.",
                    where="other", mustFix=True)
        other = dict(goal, problem="Correct the license notice.")
        self.scenario({"reviewer": {"turns": [{"findings": [finding]} for finding in (goal, other, goal)]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route((self.work + self.review + ["findings-holdout"]) * 3 + self.clean)

    def test_probe_review_goes_through_oracle_then_back_to_work_and_review(self):
        finding = dict(file="conformance/goldens/Foundation/Demo/p.json", problem="missing case", where="probe", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]}, "probe-author": {"areas": [ITEM]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        checks = ["findings-holdout"] + (["carrier-areas"] if self.kind == "fix" else [])
        self.assert_route(self.work + self.review + checks + self.repair + self.clean)
        self.assertEqual(json.loads(self.calls()[-3]["task"].splitlines()[1]), [finding])

    def test_probe_cause_reported_by_implementer_after_failed_check(self):
        self.scenario({"implementer": {"turns": [{}, {"probeFindings": ["invalid probe"]}]},
                       "probe-author": {"areas": [ITEM]}})
        result = self.run_item([self.check])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.work + self.repair + self.clean)
        self.assertIn("Its output is failed-check.out;", self.calls()[-4]["task"])
        self.assertEqual(json.loads(self.calls()[-3]["task"].splitlines()[1]), ["invalid probe"])

    def test_repeated_implementer_findings_warn_then_stop_when_the_author_returns_no_areas(self):
        findings = ["missing case", "unclear memo"]
        turns = [{"probeFindings": report} for report in (findings, findings[::-1], findings)]
        self.scenario({"implementer": {"turns": turns}})
        result = self.run_item([])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "implementer probe findings repeated three times in a row"))
        self.assert_route(self.work + (["Spec and probes", "probe-author", "Oracle"] + self.work) * 2)
        first, second = [c["task"] for c in self.calls() if c["role"] == "probe-author"][-2:]
        self.assertEqual(json.loads(first.splitlines()[1]), findings)
        self.assertEqual(json.loads(second.splitlines()[1]), findings[::-1])
        self.assertNotIn(self.repeat, first)
        self.assertIn(self.repeat, second)

    def test_changed_implementer_findings_start_a_new_streak(self):
        reports = ["missing case", "missing case", "unclear memo", "unclear memo"]
        self.scenario({"implementer": {"turns": [{"probeFindings": [report]} for report in reports]},
                       "probe-author": {"areas": [ITEM]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route((self.work + self.repair) * 4 + self.clean)
        tasks = [c["task"] for c in self.calls() if c["role"] == "probe-author"][-4:]
        self.assertEqual([json.loads(task.splitlines()[1]) for task in tasks], [[r] for r in reports])
        self.assertEqual([self.repeat in task for task in tasks], [False, True, False, True])

    def test_an_oracle_refusal_goes_back_to_the_probe_author(self):
        write(Path(self.root, "harness/oracle-request"), """#!/bin/sh
echo '{"id":"job"}'
if [ ! -f "$NASHI_RUN_DIR/refused" ]; then
    touch "$NASHI_RUN_DIR/refused" || exit 3
    exit 2
fi
""", 0o755)
        git(self.root, "commit", "-qm", "refuse first request", "--", "harness/oracle-request")
        if self.kind == "fix":
            self.scenario({"implementer": {"turns": [{"probeFindings": ["coverage"]}]},
                           "probe-author": {"areas": [ITEM]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assertIn("The oracle refused " + ITEM + ".", self.calls()[-3]["task"])
        before = self.work + ["Spec and probes", "probe-author"] if self.kind == "fix" else []
        self.assert_route(before + ["Oracle", "oracle-request"] + self.repair + self.clean, refused=True)

    def test_sealed_oracle_errors_are_routed_without_disclosing_details(self):
        root = Path(self.root)
        job = "oracle-refusal-fixture"
        path = f"oracle/results/conformance/holdout/{job}.json"
        public = dict(id=ITEM + "/visibleFixture", holdout=False, status="error", detail="invalid observation")
        held = dict(id=ITEM + "/sealedFixture", holdout=True, status="error", detail="private observation")
        reply = dict(id=job, exit=4, probes=[], holdout_result=path)
        write(root / path, json.dumps(dict(id=job, exit=4, probes=[public, held])))
        write(root / "harness/oracle-request", f"#!/bin/sh\nprintf '%s\\n' {shlex.quote(json.dumps(reply))}\nexit 4\n", 0o755)
        git(self.root, "commit", "-qm", "refuse probe errors", "--", "harness/oracle-request")
        if self.kind == "fix":
            self.scenario({"implementer": {"turns": [{"probeFindings": ["coverage"]}]},
                           "probe-author": {"areas": [ITEM]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck")
        task = self.calls()[-1]["task"]
        for output in (task, result["reason"]):
            self.assertIn(public["id"] + ": " + public["detail"], output)
            self.assertIn(path, output)
            self.assertNotIn(held["id"], output)
            self.assertNotIn(held["detail"], output)
        before = self.work + ["Spec and probes", "probe-author"] if self.kind == "fix" else []
        self.assert_route(before + ["Oracle", "oracle-request", "Spec and probes", "probe-author",
                                   "Oracle", "oracle-request"], refused=True)

    def replay_fixture(self, program, diagnostics):
        build = Path(self.root, "tools/build")
        write(build, "#!/bin/sh\nexit 0\n", 0o755)
        tool = Path(self.root, program)
        tool.parent.mkdir(parents=True, exist_ok=True)
        # The synthetic landing emits the failure. Only its replay should reproduce it.
        self.mark_replay_process()
        write(tool, "#!/bin/sh\n"
              '[ "$FIXTURE_REPLAY" = 1 ] || exit 0\n'
              "git symbolic-ref -q HEAD >/dev/null\n"
              "case $? in 0) ;; 1) exit 0;; *) exit 2;; esac\n"
              + "".join(f"printf '%s\\n' {shlex.quote(line)}\n" for line in diagnostics)
              + "exit 1\n", 0o755)
        git(self.root, "add", "--", "tools/build", program, "harness/failure-origin")
        git(self.root, "commit", "-qm", "replay item-only check failures", "--", "tools/build", program, "harness/failure-origin")

    def test_api_docs_landing_repairs_spec_then_compile_probe_then_requests_goldens(self):
        command = "tools/api-docs-check --check"
        spec = [f"api-docs-check: {ITEM}: Demo type entry is still in Foundation/TypeIndex",
                f"api-docs-check: {ITEM}: Demo type entry has membersTranscribed false"]
        probe = f"api-docs-check: {ITEM}: Demo.init() has no compile probe"
        self.replay_fixture(command.split()[0], [*spec, probe])
        summary = "Moved the Demo type and transcribed its members."
        spec_role = "spec-author" if self.kind == "area" else "implementer"
        self.scenario({spec_role: {"summary": summary},
                       "probe-author": {"areas": [ITEM], "summary": "Added the Demo initializer compile probe."}})
        result = self.run_item([dict(self.check, command=command, probes=[], diagnostics=[*spec, probe])],
                               delegated_spec=self.kind == "fix")
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["Spec and probes", spec_role, "probe-author"] + self.oracle + self.clean)
        spec_worker, probe_worker, work, _ = self.calls()[-4:]
        self.assertEqual(spec_worker["phase"], "Spec and probes")
        self.assertEqual(json.loads(spec_worker["task"].splitlines()[1]), [[command, d] for d in sorted(spec)])
        probe_task, = json.loads(probe_worker["task"].splitlines()[1])
        self.assertEqual(json.loads(probe_task.splitlines()[1]), [[command, probe]])
        self.assertIn(summary, probe_worker["task"])
        self.assertIn(summary, work["task"])
        self.assertIn("Added the Demo initializer compile probe.", work["task"])

    def test_lint_replay_ignores_passing_self_test_output(self):
        command = LINTS[0]
        diagnostic = "lint-integrity: Sources/demo.txt: invalid source"
        def output(duration):
            return ["...", "-" * 70, f"Ran 3 tests in {duration}s", "", "OK", diagnostic]

        self.replay_fixture(command, output("0.021"))
        result = self.run_item([dict(self.check, command=command, probes=[], diagnostics=output("0.013"))])
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.assert_rounds(2)
        self.assertEqual(json.loads(repair.splitlines()[1]), [[command, diagnostic]])
        self.assertNotIn("unobservedVarying", result.get("forPlanner", {}))
        signature, = self.run_dir.glob("*.judge.units.json")
        self.assertEqual(json.loads(signature.read_text()), {"units": [[command, diagnostic]]})

    def test_unit_test_failure_goes_only_to_implementer(self):
        command = self.load_script("tools/check").SUITES
        diagnostic = "Test Case 'DemoTests.testExample' failed (0.1 seconds)"
        self.replay_fixture(command.split()[0], [diagnostic])
        result = self.run_item([dict(self.check, command=command, probes=[], diagnostics=[diagnostic])])
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.assert_rounds(2)
        self.assertEqual(json.loads(repair.splitlines()[1]), [[command, "DemoTests.testExample"]])
        self.assertNotIn("could not judge", repair)

    def test_a_new_check_goes_to_implementer_with_its_command(self):
        command = "tools/new-landing-check"
        check = Path(self.root, "tools/check")
        check.write_text(check.read_text().replace("LINT = [", f"LINT = [{command!r}, ", 1))
        git(self.root, "commit", "-qm", "register a new landing check", "--", "tools/check")
        self.replay_fixture(command, [])
        result = self.run_item([dict(self.check, command=command, probes=[])])
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.assert_rounds(2)
        self.assertEqual(json.loads(repair.splitlines()[1]), [[command]])
        self.assertNotIn("could not judge", repair)

    def test_memo_and_source_check_failures_restart_at_earliest_owner(self):
        memo = ["tools/lint-integrity", f"lint-integrity: docs/spec/{ITEM}.md:10: invalid process exit record"]
        source = ["tools/license-check", "license-check: Sources/demo.txt: missing license"]
        result = self.run_item([dict(self.check, records=[[cmd, [diagnostic]] for cmd, diagnostic in (source, memo)])])
        self.assertEqual(result["status"], "landed", result)
        if self.kind == "area":
            self.assert_route(self.clean + ["Spec and probes", "spec-author", "probe-author"] + self.oracle + self.clean)
            spec, _, work, _ = self.calls()[-4:]
            self.assertEqual(json.loads(spec["task"].splitlines()[1]), [memo])
            self.assertEqual(json.loads(work["task"].splitlines()[1]), [source])
        else:
            _, work = self.assert_rounds(2)
            self.assertEqual(json.loads(work.splitlines()[1]), [memo, source])

    def test_compile_probe_failure_returning_stops_before_second_author(self):
        failure = dict(self.check, command="tools/api-docs-check --check", probes=[],
                       diagnostics=[f"api-docs-check: {ITEM}: Demo.init() has no compile probe"])
        self.scenario({"probe-author": {"areas": [ITEM]}})
        result = self.run_item([failure, failure])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_route(self.clean + self.repair + self.clean)

    def holdout_failure(self, name):
        return dict(self.check, probes=[], sealed=f"{ITEM}/{name}\n")

    def arrange_holdout_author(self, *repairs):
        initial = [{"areas": [ITEM]}] if self.kind == "area" else []
        self.scenario({"probe-author": {"turns": initial + list(repairs)}})

    def assert_holdout_privacy(self, name, result):
        self.assertNotIn(name, json.dumps(result))
        self.assertNotIn(name, json.dumps(self.calls()))
        for path in self.run_dir.iterdir():
            if path.is_file():
                self.assertNotIn(name.encode(), path.read_bytes(), path.name)

    def test_holdout_landing_repairs_from_new_public_coverage(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(dict(areas=[ITEM], addPublic="public_observation",
                                         summary="Added public_observation."))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.repair + self.clean)
        author, worker = self.calls()[-3:-1]
        self.assertIn("same member with the same kind of input", author["task"])
        self.assertIn(".holdout-names-landing-0.txt", author["task"])
        self.assertIn("Added public_observation.", worker["task"])
        self.assertNotIn(".holdout-names-landing-", worker["task"])
        self.assert_holdout_privacy(name, result)

    def test_same_holdout_failure_stops_after_one_repair(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(dict(areas=[ITEM], addPublic="public_observation"))
        result = self.run_item([self.holdout_failure(name)] * 2)
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"holdout landing failure returned after its owner answered in {ITEM}"))
        self.assert_route(self.clean + self.repair + self.clean)
        self.assert_holdout_privacy(name, result)
        self.assertNotIn(name, Path(result["forPlanner"]["checkOutput"]).read_text())

    def test_different_holdout_failure_in_same_area_gets_its_own_repair(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(dict(areas=[ITEM], addPublic="public_first"),
                                    dict(areas=[ITEM], addPublic="public_second"))
        result = self.run_item([self.holdout_failure(name), self.holdout_failure(name + "_other")])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + (self.repair + self.clean) * 2)
        self.assert_holdout_privacy(name, result)

    def covering_probe(self, result, *, pass_after=None, commit=True):
        # Filtered public JSON verdict, version 1 (tools/comparator/README.md).
        probe = f"{ITEM}/p"
        path = Path(self.root, "tools/conform")
        script = f"""#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path

args = sys.argv[1:]
if args in (["--goldens"], ["--target-areas"], ["--optional-libraries"]):
    sys.exit(0)
if len(args) != 4 or args[:3] != ["--no-write", "--json", "--filter"]:
    sys.exit(2)
probe = args[3]
expected = {probe!r}
if probe != expected and not probe.startswith("{ITEM}/public_"):
    sys.exit(2)
if not Path(f"conformance/probes/{{probe}}.swift").is_file():
    sys.exit(2)
branch = subprocess.check_output(["git", "branch", "--show-current"], text=True).strip()
if branch != "item/{ITEM.replace('/', '_')}":
    sys.exit(2)
result = {result!r}
if (limit := {pass_after!r}) is not None and Path("Sources/demo.txt").read_text().count("x") >= limit:
    result = "PASS"
print("comparator progress")
print(json.dumps(dict(mode="plain", ok=result == "PASS", probes=[
    dict(id=probe, result=result, details=["observed fixture mismatch"] if result == "FAIL" else [])
]), indent=1))
sys.exit(0 if result == "PASS" else 1)
"""
        if path.read_text() != script:
            write(path, script, 0o755)
            if commit:
                git(self.root, "commit", "-qm", "script covering probe verdict", "--", "tools/conform")
        return dict(areas=[], coveringProbes=[probe], summary="The behavior already has public coverage.")

    def test_holdout_repair_routes_a_failing_covering_probe_to_the_implementer(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(self.covering_probe("FAIL", pass_after=2))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "Oracle"] + self.clean)
        author, worker = self.calls()[-3:-1]
        self.assertIn("in coveringProbes", author["task"])
        self.assertIn(f"Required landing repair: public probe {ITEM}/p returned FAIL", worker["task"])
        self.assertIn("passing-probe ratchet", worker["task"])
        self.assertNotIn(".holdout-names-landing-", worker["task"])
        self.assert_holdout_privacy(name, result)

    def test_landing_repair_rejudges_named_probe_until_it_passes(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(self.covering_probe("FAIL", pass_after=3))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "Oracle"]
                          + self.work + self.clean_review + self.clean)
        retry, _ = self.calls()[-2:]
        self.assertIn('"observed fixture mismatch"', retry["task"])
        self.assertIn(f'"id": "{ITEM}/p"', retry["task"])
        self.assert_holdout_privacy(name, result)

    def test_landing_repair_rejudges_new_public_probe(self):
        name = Path(HELD).stem
        self.covering_probe("FAIL", pass_after=3)
        self.arrange_holdout_author(dict(areas=[ITEM], addPublic="public_observation"))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.repair + self.work + self.clean_review + self.clean)
        retry, _ = self.calls()[-2:]
        self.assertIn(f'"id": "{ITEM}/public_observation"', retry["task"])
        self.assertIn('"observed fixture mismatch"', retry["task"])
        self.assert_holdout_privacy(name, result)

    def test_landing_repair_returns_saved_output_for_a_failed_patch(self):
        self.scenario({"implementer": {"turns": [{}, {"contents": "x\n", "allowEmpty": True}, {}]}})
        result = self.run_item([self.check])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.work + self.clean_review + self.clean)
        retry, _ = self.calls()[-2:]
        signature, = self.run_dir.glob("*.judge.units.json")
        saved = signature.with_name(signature.name.removesuffix(".units.json") + ".out")
        self.assertIn(f"saved judge output at {saved}", retry["task"])
        self.assertIn(f"RATCHET {ITEM}/demo is listed", saved.read_text())

    def test_large_landing_failure_list_is_readable_without_an_oversized_task(self):
        names = [f"test_{index:04d}_" + "x" * 50 for index in range(1000)]
        result = self.run_item([dict(self.check, probes=names)])
        self.assertEqual(result["status"], "landed", result)
        _, repair = [call for call in self.calls() if call["role"] == "implementer"]
        expected = [["tools/conform --changed Foundation", f"{ITEM}/{name}"] for name in names]
        self.assertGreater(len(json.dumps(expected).encode("utf-8")), 65536)
        for task in (repair["task"], repair["handoff"]):
            self.assertLess(len(task.encode("utf-8")), 65536)
            match = re.search(r"Read the JSON failure list at (.+?) using cat or sed -n\.", task)
            self.assertIsNotNone(match)
            path = Path(match[1])
            self.assertEqual(json.loads(path.read_text()), expected)
            self.assertEqual(path.stat().st_mode & 0o777, 0o400)
            self.assertFalse(path.is_relative_to(self.run_dir))

    def test_holdout_repair_requests_goldens_after_passing_coverage_and_a_new_probe(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(self.covering_probe("PASS"),
                                    dict(areas=[ITEM], addPublic="public_observation",
                                         summary="Added public_observation."))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "probe-author"] + self.oracle + self.clean)
        retry, worker = self.calls()[-3:-1]
        self.assertIn("still uncovered", retry["task"])
        self.assertIn("Added public_observation.", worker["task"])
        self.assert_holdout_privacy(name, result)

    def test_holdout_repair_stops_after_passing_coverage_twice(self):
        name = Path(HELD).stem
        covered = self.covering_probe("PASS")
        self.arrange_holdout_author(covered, covered)
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"holdout landing repair: no new public probe was committed for {ITEM}"))
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "probe-author"])
        self.assertIn("still uncovered", self.calls()[-1]["task"])
        self.assert_holdout_privacy(name, result)

    def test_holdout_repair_refuses_an_unjudged_covering_probe(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(self.covering_probe("NO_GOLDEN"))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", f"tools/conform gave no valid covering-probe verdict for {ITEM}/p (exit 1)"))
        self.assert_route(self.clean + ["Spec and probes", "probe-author"])
        self.assert_holdout_privacy(name, result)

    def test_holdout_repair_requires_public_ids_for_omitted_areas(self):
        name = Path(HELD).stem
        self.arrange_holdout_author(dict(areas=[], coveringProbes=[f"{ITEM}/missing"]), dict(areas=[]))
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("coveringProbes must list distinct public probe IDs", result["reason"])
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "probe-author"])
        self.assertIn("coveringProbes must name existing public probes", self.calls()[-1]["task"])
        self.assert_holdout_privacy(name, result)

    def test_holdout_name_in_unmet_answer_is_rejected_before_recording_it(self):
        name = Path(HELD).stem
        hidden = Path(HELD).parent.parent / ITEM / (name + ".swift")
        write(Path(self.root, hidden), "// private fixture\n")
        git(self.root, "add", "--", str(hidden))
        git(self.root, "commit", "-qm", "add sealed fixture", "--", str(hidden))
        leak = dict(output=json.dumps(dict(summary="s", areas=[], unmet=name)))
        self.arrange_holdout_author(leak, leak)
        result = self.run_item([self.holdout_failure(name)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertIn("the probe-author gave no answer twice", result["reason"])
        self.assertIn("the probe author's answer names a holdout probe", result["reason"])
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "probe-author"])
        self.assert_holdout_privacy(name, result)

    def test_holdout_report_with_duplicate_ids_stops_before_author(self):
        name = Path(HELD).stem
        failure = self.holdout_failure(name)
        failure["sealed"] *= 2
        result = self.run_item([failure])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "missing or invalid sealed holdout landing report"))
        self.assert_route(self.clean)
        self.assert_holdout_privacy(name, result)

    def test_missing_golden_at_landing_returns_directly_to_probes_and_stops_on_repeat(self):
        self.scenario({"probe-author": {"areas": [ITEM]}})
        result = self.run_item([dict(self.check, command="tools/conform --goldens")] * 2)
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_route(self.clean + self.repair + self.clean)
        author = [c["task"] for c in self.calls() if c["role"] == "probe-author"][-1]
        self.assertIn("Its output is failed-check.out;", author)

    def test_probe_only_landing_diagnostic_stays_out_of_fresh_implementer_task(self):
        command = "tools/license-check"
        diagnostic = "conformance/probes/Foundation/Demo/p.swift: missing license"
        self.scenario({"implementer": {"turns": [{}, {"loseSession": True}]},
                       "probe-author": {"areas": [ITEM]}})
        result = self.run_item([dict(self.check, command=command, probes=[], diagnostics=[diagnostic])])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.repair + self.clean)
        author, worker = self.calls()[-3:-1]
        prompt, = json.loads(author["task"].splitlines()[1])
        self.assertEqual(json.loads(prompt.splitlines()[1]), [[command, diagnostic]])
        self.assertEqual(worker["mode"], "fresh")
        self.assertIn("Goal of the item:", worker["task"])
        self.assertNotIn(diagnostic, worker["task"])

    def test_mixed_check_sends_each_worker_its_own_failures(self):
        command = "tools/license-check"
        probe = "conformance/probes/Foundation/Demo/p.swift: missing license"
        code = "Sources/demo.txt: missing license"
        self.scenario({"probe-author": {"areas": [ITEM]}})
        result = self.run_item([dict(self.check, command=command, probes=[], diagnostics=[probe, code])])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.repair + self.clean)
        author, worker = self.calls()[-3:-1]
        prompt, = json.loads(author["task"].splitlines()[1])
        self.assertEqual(json.loads(prompt.splitlines()[1]), [[command, probe]])
        self.assertEqual(json.loads(worker["task"].splitlines()[1]), [[command, code]])

    def test_conflict_returns_to_the_owner_and_rechecks_before_land(self):
        result = self.run_item([self.conflict])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.owner_step + self.clean_review + self.land)
        initial, repair = [call["task"] for call in self.calls() if call["role"] == "implementer"]
        self.assertNotIn("Your paths are", initial)
        self.assertIn('Your paths are ["Sources/owned.txt"]', repair)
        self.assertEqual(git(self.root, "show", "main:Sources/owned.txt"), "both sides resolved 1\n")

    # harness/preland-lints.md, version 1. Exercise the real command, runner and
    # review loop. Each implementer appends one line in its own commit.
    def lint_rounds(self, failures, landings):
        write(Path(self.root, REPAIR_LINT), f"""#!/bin/sh
git rev-parse HEAD || exit 2
lines=$(wc -l < Sources/demo.txt) || exit 2
echo "claudemd round $lines" >&2
if [ "$lines" -le {failures} ]; then exit 1; fi
""", 0o755)
        git(self.root, "commit", "-qm", "script lint failures", "--", REPAIR_LINT)
        self.scenario({"reviewer": {"recordHead": True}})
        result = self.run_item(landings)
        review = ["agent implementer start", "agent reviewer start", f"shell start [.] harness/preland-lints {ITEM}"]
        land = [f"shell start [.] harness/land {ITEM}"]
        steps = [line.split(" ", 1)[1] for line in (self.run_dir / "log").read_text().splitlines()]
        attempts = len(landings) or 1
        self.assert_route(self.clean[:-1] * failures + self.clean * attempts)
        self.assertEqual([s for s in steps if s in review + land],
                         review * failures + (review + land) * attempts)
        tasks = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        heads = Path(self.root, ".git/reviewed").read_text().splitlines()
        count = failures + attempts
        self.assertEqual((len(tasks), len(heads), len(set(heads))), (count, count, count))
        reports = sorted(self.run_dir.glob("*.judge.out"), key=lambda p: int(p.name.split("-")[-1].split(".")[0]))
        checks = [p for p in reports if p.read_text().startswith("$ tools/conform ")]
        self.assertEqual(len(checks), len(landings))
        reports = [p for p in reports if p not in checks]
        self.assertEqual(len(reports), count)
        for i, (head, report) in enumerate(zip(heads, reports, strict=True)):
            line, = report.with_name(report.name.replace(".judge.out", ".out")).read_text().splitlines()
            answer = json.loads(line)
            self.assertEqual(answer["status"], "failed" if i < failures else "passed")
            lines = report.read_text().splitlines()
            self.assertEqual(lines.count(head), len(TRACE_LINTS))
            for name in TRACE_LINTS:
                self.assertEqual(lines.count("limited bash -c " + name), 1)
            self.assertIn(f"claudemd round {i + 1}", lines)
            record = report.with_suffix(".units.json")
            if i < failures:
                self.assertIn(answer["output"], tasks[i + 1].splitlines())
                expected = sorted([[REPAIR_LINT, detail] for detail in
                                   [head, "limited bash -c " + REPAIR_LINT, f"claudemd round {i + 1}"]])
                self.assertEqual(record.read_text(), json.dumps({"units": expected}) + "\n")
            else:
                self.assertFalse(record.exists())
        return result, tasks

    def test_silent_stub_integrity_finding_returns_to_work_before_landing(self):
        command = LINTS[0]
        diagnostic = ("lint-integrity: Sources/Foundation/Demo.swift:3: Demo.run() is a silent stub (empty body); "
                      "an unimplemented API calls nashiUnimplemented (§2.3.2)")
        write(Path(self.root, command), f"""#!/bin/sh
lines=$(wc -l < Sources/demo.txt) || exit 2
if [ "$lines" -eq 1 ]; then
    printf '%s\\n' {shlex.quote(diagnostic)}
    exit 1
fi
""", 0o755)
        git(self.root, "commit", "-qm", "report a silent stub on the first attempt", "--", command)
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.assert_rounds(2, preland_stops=(0,))
        self.assertIn("Lints failed before landing.", repair)
        reports = sorted(self.run_dir.glob("*.judge.out"), key=lambda p: int(p.name.split("-")[-1].split(".")[0]))
        first, second = reports
        self.assertIn(f"$ {command} (exit 1)", first.read_text().splitlines())
        self.assertIn(diagnostic, first.read_text().splitlines())
        self.assertIn(f"$ {command} (exit 0)", second.read_text().splitlines())
        answer = json.loads(first.with_name(first.name.replace(".judge.out", ".out")).read_text())
        self.assertIn(answer["output"], repair.splitlines())

    def test_a_failed_lint_precedes_two_failed_landings(self):
        result, tasks = self.lint_rounds(1, [self.check] * 2)
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assertIn("Its output is failed-check.out;", tasks[2])

    def test_same_lint_three_times_stops_before_landing(self):
        write(Path(self.root, REPAIR_LINT), "#!/bin/sh\necho 'claudemd-check: missing fixture'\n"
              "echo \"$SYNTHETIC_PATH\"\nexit 1\n", 0o755)
        git(self.root, "commit", "-qm", "repeat lint", "--", REPAIR_LINT)
        with patch.dict(os.environ, SYNTHETIC_PATH=HELD):
            result = self.run_item([])
        _, first, second = self.assert_rounds(3, preland_stops=range(3))
        self.assertNotIn(self.repeat, first)
        self.assertIn(self.repeat, second)
        reports = sorted(self.run_dir.glob("*.judge.out"), key=lambda p: int(p.name.split("-")[-1].split(".")[0]))
        outputs = [json.loads(f.with_name(f.name.replace(".judge.out", ".out")).read_text())["output"] for f in reports]
        self.assertEqual(len(outputs), 3)
        self.assertEqual(len(set(outputs)), 3)
        self.assertIn(outputs[0], first.splitlines())
        self.assertIn(outputs[1], second.splitlines())
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "pre-landing lints repeated three times in a row: " + outputs[2] + "\n" +
                          json.loads(reports[2].with_name(reports[2].name.replace(".judge.out", ".out")).read_text())["reason"]))
        self.assertIn("claudemd-check: missing fixture", result["reason"])
        self.assertNotIn(HELD, result["reason"])
        digest = "sha256:" + hashlib.sha256(HELD.encode()).hexdigest()
        expected = {"units": [[REPAIR_LINT, s] for s in
                              ("claudemd-check: missing fixture", "limited bash -c " + REPAIR_LINT, digest)]}
        for output, report in zip(outputs, reports, strict=True):
            self.assertNotIn(HELD, Path(output).read_text())
            self.assertEqual(Path(output).read_bytes(), report.read_bytes())
        self.tick(1000)
        archived, = Path(self.dispatcher.HISTORY).glob(self.run_dir.name + ".*")
        for report in reports:
            self.assertEqual((archived / report.with_suffix(".units.json").name).read_text(), json.dumps(expected) + "\n")

    def test_five_consecutive_lint_repairs_each_get_reviewed_then_land(self):
        result, _ = self.lint_rounds(5, [])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\n" * 6)

    def test_passing_lints_go_straight_to_land(self):
        result, _ = self.lint_rounds(0, [])
        self.assertEqual((result["status"], result["reason"]),
                         ("landed", git(self.root, "rev-parse", "--short", "main").strip()))

    def assert_lint_stopped(self):
        result = self.run_item([])
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual([c["role"] for c in self.calls() if c["role"] in ("implementer", "reviewer")],
                         ["implementer", "reviewer"])
        log = (self.run_dir / "log").read_text()
        self.assertEqual(log.count(f"shell start [.] harness/preland-lints {ITEM}\n"), 1)
        self.assertNotIn(f"shell start [.] harness/land {ITEM}\n", log)
        return result["reason"]

    def test_lint_exit_two_stops_even_when_another_lint_found_a_problem(self):
        write(Path(self.root, TRACE_LINTS[1]), "#!/bin/sh\nexit 1\n", 0o755)
        write(Path(self.root, LINTS[2]), "#!/bin/sh\necho 'first diagnostic'\n"
              "i=0; while [ \"$i\" -lt 1000 ]; do echo 'long earlier diagnostic line'; i=$((i+1)); done\n"
              "echo \"$SYNTHETIC_PATH\"\necho unavailable >&2\nexit 2\n", 0o755)
        git(self.root, "commit", "-qm", "broken lint", "--", TRACE_LINTS[1], LINTS[2])
        with patch.dict(os.environ, SYNTHETIC_PATH=HELD):
            reason = self.assert_lint_stopped()
        report, = self.run_dir.glob("*.judge.out")
        answer = json.loads(report.with_name(report.name.replace(".judge.out", ".out")).read_text())
        self.assertEqual(answer["status"], "error")
        self.assertIn("unavailable", reason.splitlines())
        self.assertIn("could not run tools/thirdparty-similarity (exit 2)", reason)
        self.assertNotIn("first diagnostic", reason)
        self.assertNotIn(HELD, reason)
        self.assertLess(len(reason), 2000)
        self.tick(1000)
        self.assertFalse(Path(self.root, ".worktrees", self.run_dir.name).exists())
        archived, = Path(self.dispatcher.HISTORY).glob(self.run_dir.name + ".*")
        self.assertEqual(json.loads((archived / "result.json").read_text())["reason"], reason)
        saved = (archived / report.name).read_text()
        self.assertIn("first diagnostic", saved.splitlines())
        self.assertIn("unavailable", saved.splitlines())
        self.assertEqual(saved.splitlines().count("long earlier diagnostic line"), 1000)
        self.assertNotIn(HELD, saved)

    def test_no_lint_json_stops_with_the_diagnostic_even_on_exit_zero(self):
        write(Path(self.root, "harness/preland-lints"), "#!/bin/sh\necho missing >&2\n", 0o755)
        self.assertEqual(self.assert_lint_stopped(), "harness/preland-lints gave no valid result: exit 0: missing")

    def test_preland_rebase_error_blocks_with_the_planner_message(self):
        reason = "error: could not lock the index"
        payload = json.dumps(dict(status="error", reason=reason, cause="git-lock"))
        write(Path(self.root, "harness/preland-lints"), f"#!/bin/sh\necho '{payload}'\nexit 2\n", 0o755)
        result = self.flow(self.kind, dict(ARGS, kind=self.kind))
        message = "harness/preland-lints: " + reason
        self.assertEqual((result["status"], result["reason"]), ("blocked", message))
        self.assertEqual(result["forPlanner"]["reason"], message)
        self.assertNotIn(f"shell start [.] harness/land {ITEM}\n", (self.run_dir / "log").read_text())

    def test_land_rebase_error_blocks_with_the_planner_message(self):
        reason = "error: failed to execute internal merge"
        result = self.run_item([dict(status="error", reason=reason, cause="merge-driver")])
        message = "harness/land: " + reason
        self.assertEqual((result["status"], result["reason"]), ("blocked", message))
        self.assertEqual(result["forPlanner"]["reason"], message)

    def test_judge_unable_retries_without_a_worker_and_lands(self):
        reason = "tools/conform --changed Foundation (status 3):\nconform: the host cannot be launched (OSError: Cannot allocate memory)"
        result = self.run_item([dict(status="judge-unable", phases=dict(judge_unable=reason))])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.land)

    def test_second_judge_unable_blocks_with_its_diagnostic(self):
        first = "tools/conform --changed Foundation (status 3):\nconform: temporary failure"
        second = "tools/conform --changed Foundation (status 3):\nconform: the regression cases could not be run: the host cannot be launched (OSError: Cannot allocate memory)"
        result = self.run_item([dict(status="judge-unable", phases=dict(judge_unable=reason)) for reason in (first, second)])
        self.assertEqual((result["status"], result["reason"]), ("blocked", "landing judge unable after retry: " + second))
        self.assert_route(self.clean + self.land)
        now = time.time()
        self.tick(now)
        self.assertEqual(self.dispatcher.Loop().memory["hold"], {ITEM: now + 3600})
        self.assertIn(self.line, self.backlog().splitlines())
        self.assertNotIn(ITEM, self.dispatcher.Loop().memory["fails"])

    def test_a_dirty_root_at_landing_keeps_the_item_queued(self):
        result = self.run_item([dict(status="root-dirty", commit=None, phases={}, root_wait_s=3600, paths=["dirt"])])
        self.assertEqual(result["status"], "stuck", result)
        self.assertTrue(result["reason"].startswith("root-dirty: "), result)
        self.assert_route(self.clean)
        now = time.time()
        self.tick(now)
        ended = [e["status"] for e in self.events() if e["event"] == "item-ended"]
        self.assertEqual(ended, ["requeued"])
        self.assertIn(self.line, self.backlog().splitlines())
        self.assertEqual(self.dispatcher.Loop().memory["fails"], {ITEM: 1})

    def landings(self):
        log = (self.run_dir / "log").read_text()
        return log.count(f"shell start [.] harness/land {ITEM}\n")

    def waited(self, count):
        return [dict(status="root-dirty", commit=None, phases={}, root_wait_s=300.0, paths=["dirt%d" % (n % 2)])
                for n in range(count)]

    def test_a_root_dirty_beyond_five_minutes_is_asked_for_again_until_it_lands(self):
        result = self.run_item(self.waited(11))
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["land"] * 11)
        self.assertEqual(self.landings(), 12)
        self.assertEqual((self.run_dir / "log").read_text().count("phase Land\n"), 1)

    def test_an_hour_of_a_dirty_root_ends_from_outside_and_the_next_run_starts_at_land(self):
        result = self.run_item(self.waited(12))
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "root-dirty: waited 3600 seconds to land for a clean root checkout; "
                          "dirty: dirt0, dirt1"), result)
        self.assertEqual(self.landings(), 12)
        record = json.loads(Path(self.root, "harness/state/phases", ITEM.replace("/", "_") + ".json").read_text())
        self.assertEqual((record["end"]["kind"], record["completed"]["phase"]), ("outside", "Review"), record)
        again = self.flow(self.kind, dict(ARGS, kind=self.kind))
        self.assertEqual(again["status"], "landed", again)
        self.assertIn(" start from Land: ", (self.run_dir / "log").read_text())

    def test_an_invalid_root_dirty_report_stops(self):
        for seconds, paths in ((None, ["dirt"]), (0, ["dirt"]), (True, ["dirt"]), (300, []), (300, None)):
            with self.subTest(seconds=seconds, paths=paths):
                result = self.run_item([dict(status="root-dirty", root_wait_s=seconds, paths=paths)])
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", "invalid root-dirty report from harness/land"), result)

    def test_a_root_dirty_report_with_a_time_that_is_no_number_is_no_result(self):
        for seconds in (float("nan"), float("inf")):
            with self.subTest(seconds=seconds):
                result = self.run_item([dict(status="root-dirty", root_wait_s=seconds, paths=["dirt"])])
                self.assertEqual(result["status"], "stuck", result)
                self.assertTrue(result["reason"].startswith("harness/land gave no result: "), result)

    def test_other_land_rebase_error_sticks_with_its_message(self):
        reason = "fatal: invalid upstream 'main'"
        result = self.run_item([dict(status="error", reason=reason)])
        self.assertEqual((result["status"], result["reason"]), ("stuck", "harness/land: " + reason))

    def test_two_success_lines_do_not_authorize_landing(self):
        line = '{"status":"passed","output":"lints.out"}'
        write(Path(self.root, "harness/preland-lints"), f"#!/bin/sh\necho '{line}'\necho '{line}'\n", 0o755)
        self.assertEqual(self.assert_lint_stopped(), f"harness/preland-lints gave no valid result: exit 0: {line}\n{line}")

    def test_check_failure_returns_to_review_then_conflict_uses_owner_and_lands(self):
        result = self.run_item([self.check, self.conflict])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean * 2 + self.owner_step + self.clean_review + self.land)
        _, repair, resolve = [call["task"] for call in self.calls() if call["role"] == "implementer"]
        self.assertIn("Its output is failed-check.out;", repair)
        self.assertIn('Your paths are ["Sources/owned.txt"]', resolve)
        self.assertIn("Run no git rebase command yourself.", resolve)
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\n" * 2)

    def test_fourth_conflict_parks_and_requeues_without_counting_a_missing_result(self):
        result = self.run_item([self.conflict] * 4)
        self.assertEqual(result["status"], "conflict-limit", result)
        self.assert_route(self.clean + (self.owner_step + self.clean_review + self.land) * 3)
        tasks = [call["task"] for call in self.calls() if call["role"] == "implementer"]
        self.assertEqual([task.count("Run no git rebase command yourself.") for task in tasks], [0, 1, 1, 1])
        d = self.dispatcher
        d.RETRY_HOLD_S = 30
        fails = {ITEM: d.RUNS_WITHOUT_RESULT - 1}
        d.write_json(d.path("memory.json"), {"fails": fails})
        self.assertEqual(self.tick(1000), [])
        self.assertEqual([(e["item"], e["status"]) for e in self.events() if e["event"] == "item-ended"],
                         [(ITEM, "requeued")])
        self.assertEqual(self.backlog(), "# Backlog\n\n" + self.line + "\n")
        self.assertFalse(Path(self.root, ".worktrees", self.run_dir.name).exists())
        self.assertEqual(git(self.root, "show", f"item/{self.run_dir.name}:Sources/owned.txt"), "both sides resolved 3\n")
        until = 1000 + d.RETRY_HOLD_S
        self.assertEqual(d.Loop().memory["fails"], fails)
        self.assertEqual(d.Loop().memory["hold"], {ITEM: until})
        self.assertEqual(self.tick(until - 1), [])
        command, = self.tick(until)
        driver, flow, args = command
        self.assertEqual((driver, flow), (os.path.join(self.root, "harness/run-flow"), self.kind))
        before_resume = self.calls()
        resumed = self.flow(flow, json.loads(args))
        self.assertEqual((resumed["item"], resumed["status"]), (ITEM, "landed"), resumed)
        calls = self.calls()[len(before_resume):]
        expected = ["spec-author", "probe-author"] if self.kind == "area" else []
        self.assertEqual([call["role"] for call in calls],
                         ["implementer"] + expected + ["implementer", "reviewer"])
        owner, *ordinary = calls
        self.assertIn('Your paths are ["Sources/owned.txt"]', owner["task"])
        self.assertEqual(owner["phase"], "Start")
        self.assert_owners(ordinary)
        phase = "Spec and probes" if self.kind == "area" else "Work"
        self.assertIn(f" start from {phase}:", (self.run_dir / "log").read_text())
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\n" * 2)
        self.assertEqual(git(self.root, "show", "main:Sources/owned.txt"), "both sides resolved 4\n")

    def assert_different_checks_land(self, count):
        result = self.run_item([dict(self.check, probes=[f"demo{i}"]) for i in range(count)])
        self.assertEqual((result["status"], result["reason"]),
                         ("landed", git(self.root, "rev-parse", "--short", "main").strip()))
        tasks = self.assert_rounds(count + 1)
        self.assertEqual([current_repair(task).count("Its output is failed-check.out;") for task in tasks], [0] + [1] * count)
        self.assertNotIn(self.repeat, "\n".join(tasks))
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\n" * (count + 1))

    def test_two_different_check_failures_land(self):
        self.assert_different_checks_land(2)

    def test_five_different_check_failures_land(self):
        self.assert_different_checks_land(5)

    def test_reordered_failure_returns_and_marks_the_item_stuck(self):
        original_output = Path(self.root, ".worktrees", self.run_dir.name, ".build/check.out")
        result = self.run_item([dict(self.check, output=str(original_output), probes=names)
                                for names in (["a", "b"], ["b", "a"])])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        _, repair = self.assert_rounds(2)
        self.assertIn(f"Its output is {original_output};", repair)
        output = Path(result["forPlanner"]["checkOutput"])
        transcript = output.read_text()
        self.assertEqual(output.stat().st_mode & 0o777, 0o400)
        self.assertIn("RATCHET Foundation/Demo/a is listed in PASSING.txt and is now FAIL", transcript.splitlines())
        self.assertIn("RATCHET Foundation/Demo/b is listed in PASSING.txt and is now FAIL", transcript.splitlines())
        self.assertEqual(transcript, original_output.read_text())
        self.assertIn(transcript, [p.read_text() for p in self.run_dir.glob("*.judge.out")])
        self.tick(1000)
        self.assertFalse(Path(self.root, ".worktrees", self.run_dir.name).exists())
        self.assertFalse(self.run_dir.exists())
        self.assertEqual(output.read_text(), transcript)
        inbox = self.dispatcher.read_inbox()
        self.assertIn(result["forPlanner"], [entry.get("forPlanner") for entry in inbox])
        self.assertIn(self.line.replace("[ ]", "[!]") + " -- stuck: " + self.repeated_check, self.backlog().splitlines())
        saved = json.loads((Path(self.root, "harness/state/phases") / (self.run_dir.name + ".json")).read_text())
        self.assertEqual(saved["end"]["kind"], "item")
        failure = saved["end"]["failure"]
        self.assertIn(f"Its output is {output};", failure)
        self.assertNotIn(f"Its output is {original_output};", failure)
        self.assertNotIn(self.repeat, failure)
        write(Path(self.root, "BACKLOG.md"), self.backlog().replace(
            self.line.replace("[ ]", "[!]") + " -- stuck: " + self.repeated_check, self.line))
        self.commit_backlog()
        prior = len(self.calls())
        self.assertEqual(self.flow(self.kind, dict(ARGS, kind=self.kind))["status"], "landed")
        next_work = next(call for call in self.calls()[prior:] if call["role"] == "implementer")
        self.assertTrue(next_work["task"].endswith(f"\nPrevious run's failure:\n{failure}\nITEM: {ITEM}"))
        self.assertEqual(output.read_text(), transcript)

    def test_a_repeated_unit_in_a_superset_stops(self):
        result = self.run_item([self.check, dict(self.check, probes=["demo", "other"])])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_rounds(2)

    def test_a_repeated_unit_in_a_subset_stops(self):
        result = self.run_item([dict(self.check, probes=["demo", "other"]), self.check])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_rounds(2)

    def test_a_unit_that_returns_after_a_different_failure_stops(self):
        result = self.run_item([self.check, dict(self.check, probes=["other"]), self.check])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_rounds(3)

    def test_eight_different_failures_allow_a_ninth_landing(self):
        self.assert_different_checks_land(8)

    def test_duplicate_signature_units_stop_before_repair(self):
        write(Path(self.root, "harness/check-signature"), """#!/bin/sh
echo '{"units":[["command"],["command"]]}'
""", 0o755)
        result = self.run_item([self.check])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "harness/check-signature gave no valid result for the failed landing"))
        self.assert_rounds(1)
        self.assertEqual(list(self.run_dir.glob("*.judge.units.json")), [])

    def test_a_command_cannot_count_both_alone_and_with_a_detail(self):
        write(Path(self.root, "harness/check-signature"), """#!/bin/sh
echo '{"units":[["command"],["command","detail"]]}'
""", 0o755)
        result = self.run_item([self.check])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "harness/check-signature gave no valid result for the failed landing"))
        self.assert_rounds(1)

    def test_signature_exit_failure_stops_even_with_units_after_a_lint_failure(self):
        write(Path(self.root, TRACE_LINTS[1]), "#!/bin/sh\nexit 1\n", 0o755)
        git(self.root, "commit", "-qm", "fail lint", "--", TRACE_LINTS[1])
        write(Path(self.root, "harness/check-signature"), """#!/bin/sh
echo '{"units":[["command"]]}'
exit 2
""", 0o755)
        reason = self.assert_lint_stopped()
        report, = self.run_dir.glob("*.judge.out")
        output = json.loads(report.with_name(report.name.replace(".judge.out", ".out")).read_text())["output"]
        self.assertTrue(reason.startswith("harness/check-signature gave no valid result for " + output + "\n"))
        self.assertIn(f"{TRACE_LINTS[1]} (exit 1)", reason.splitlines())
        self.assertEqual(list(self.run_dir.glob("*.judge.units.json")), [])

    def test_resolving_conflicts_does_not_erase_the_first_failed_check(self):
        result = self.run_item([self.check] + [self.conflict] * 3 + [self.check])
        self.assertEqual((result["status"], result["reason"]), ("stuck", self.repeated_check))
        self.assert_route(self.clean * 2 + (self.owner_step + self.clean_review + self.land) * 3)

    def test_spec_conflict_routes_by_flow_after_implementer_resolutions(self):
        protected = {"moveMain": ["api-docs/Demo.json"]}
        count = 2
        result = self.run_item([self.conflict] * count + [protected])
        self.assertEqual(result["status"], "landed", result)
        role = "implementer" if self.kind == "fix" else "spec-author"
        route = (self.clean + (self.owner_step + self.clean_review + self.land) * count
                 + [role, "continue-rebase"] + self.clean_review + self.land)
        owner = self.calls()[-2]
        self.assertEqual(owner["role"], role)
        self.assertIn('Your paths are ["api-docs/Demo.json"]', owner["task"])
        self.assert_route(route)

    def test_spec_conflict_counts_toward_the_four_rebase_limit(self):
        protected = {"moveMain": ["api-docs/Demo.json"]}
        result = self.run_item([self.conflict] * 3 + [protected])
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "four rebase conflicts in one run"))
        self.assert_route(self.clean + (self.owner_step + self.clean_review + self.land) * 3)

    record = {"moveMain": ["docs/record.md"]}

    def test_conflicts_in_record_files_alone_do_not_count_toward_the_four(self):
        both = {"moveMain": ["Sources/owned.txt", "docs/record.md"]}
        result = self.run_item([self.record] * 4 + [both] * 3)
        self.assertEqual(result["status"], "landed", result)

    def test_a_conflict_beside_a_record_file_counts_toward_the_four(self):
        both = {"moveMain": ["Sources/owned.txt", "docs/record.md"]}
        result = self.run_item([both] * 4)
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "four rebase conflicts in one run"))

    def test_ten_conflicts_in_record_files_alone_reach_their_own_limit(self):
        result = self.run_item([self.record] * 10)
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "ten rebase conflicts in record files alone in one run"))
        self.assert_route(self.clean + (self.owner_step + self.clean_review + self.land) * 9)

    early = {"moveMain": ["Sources/owned.txt"], "early": True}

    def test_conflicts_found_during_the_check_do_not_count_toward_the_four(self):
        result = self.run_item([self.early] * 4 + [self.conflict] * 3)
        self.assertEqual(result["status"], "landed", result)

    def test_ten_conflicts_found_during_the_check_send_the_item_back(self):
        result = self.run_item([self.early] * 10)
        self.assertEqual((result["status"], result["reason"]),
                         ("conflict-limit", "ten rebase conflicts found during the check in one run"))
        self.assert_route(self.clean + (self.owner_step + self.clean_review + self.land) * 9)

    # harness/land-result.md, version 1. Both item kinds run the real dirty check.
    def test_dirty_work_is_committed_and_reviewed_before_landing(self):
        file = "Sources/New/demo with spaces.txt"
        self.scenario({"implementer": {"turns": [{"write": file, "uncommitted": True},
                                                 {"write": file, "resolve": "commit"}]},
                       "reviewer": {"recordHead": True}})
        before = git(self.root, "rev-parse", "main").strip()
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.assert_rounds(2, preland_stops=[0])
        self.assertIn(json.dumps([file]), repair)
        self.assertEqual(git(self.root, "show", "main:" + file), "x\n")
        self.assertEqual(Path(self.root, ".git/reviewed").read_text().splitlines(),
                         [before, git(self.root, "rev-parse", "main").strip()])

    def test_dirty_work_is_dropped_and_a_check_retry_is_still_available(self):
        file = "Sources/scratch.txt"
        self.scenario({"implementer": {"turns": [{}, {"write": file, "resolve": "drop"}, {}]}})
        result = self.run_item([{"leave": [file]}, self.check])
        self.assertEqual(result["status"], "landed", result)
        _, drop, repair = self.assert_rounds(3)
        self.assertIn(json.dumps([file]), drop)
        self.assertIn("Its output is failed-check.out;", repair)
        self.assertEqual(git(self.root, "ls-tree", "-r", "--name-only", "main", "--", "Sources"), "Sources/demo.txt\n")
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "x\n" * 2)

    def test_dirty_probe_stops_at_landing_without_another_implementer(self):
        files = ["Sources/demo.txt", "conformance/probes/Foundation/Demo/p.swift"]
        before = git(self.root, "rev-parse", "main")
        result = self.run_item([{"leave": files}])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "dirty: protected path among " + json.dumps(files, separators=(",", ":"))))
        self.assert_rounds(1)
        self.assertEqual(git(self.root, "rev-parse", "main"), before)

    def test_third_and_fourth_dirty_across_checks_name_the_remaining_paths(self):
        file = "Sources/scratch.txt"
        drop = {"write": file, "resolve": "drop"}
        third = ["Sources/a.txt", "Sources/b.txt"]
        fourth = third[1:]
        self.scenario({"implementer": {"turns": [{}, drop, {}, drop,
                                                 *[{"write": path, "resolve": "drop"} for path in third]]}})
        dirty = {"leave": [file]}
        result = self.run_item([dirty, self.check, dirty, {"leave": third}])
        self.assertEqual(result["status"], "landed", result)
        tasks = self.assert_rounds(6, preland_stops=[4])
        self.assertIn(json.dumps(third, separators=(",", ":")), current_repair(tasks[4]))
        self.assertIn(json.dumps(fourth), current_repair(tasks[5]))
        for task in tasks[4:]:
            self.assertNotIn(self.repeat, current_repair(task))
            self.assertNotIn(current_repair(tasks[3]), task)

    def test_same_dirty_paths_three_times_warn_then_stop(self):
        paths = ["Sources/a.txt", "Sources/b.txt"]
        result = self.run_item([{"leave": paths}])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "dirty: same paths three times in a row " + json.dumps(paths, separators=(",", ":"))))
        tasks = self.assert_rounds(3, preland_stops=[1, 2])
        self.assertEqual([self.repeat in task for task in tasks], [False, False, True])

    def test_dirty_report_with_duplicate_paths_stops_before_another_implementer(self):
        result = self.run_item([{"status": "dirty", "item": ITEM, "protected": False,
                                 "paths": ["Sources/demo.txt"] * 2}])
        self.assertEqual((result["status"], result["reason"]), ("stuck", "invalid dirty report from harness/land"))
        self.assert_rounds(1)


class AreaConflictTest(FixConflictTest):
    kind = "area"

    def assert_round_limit(self, result, name, limit, context=()):
        self.assertEqual(result["status"], "stuck", result)
        first, *exchange = result["reason"].split("\n\n")
        self.assertEqual(first, f"Run limit reached for {name} ({limit}).")
        for entry in context:
            self.assertIn(entry, exchange)

    def assert_phase_count(self, name, count):
        lines = (self.run_dir / "log").read_text().splitlines()
        self.assertEqual(sum(line.split(" ", 1)[1] == f"phase {name}" for line in lines), count)

    def review_rounds(self, count):
        earlier = dict(file="Sources/demo.txt", problem="Earlier code finding.", where="code", mustFix=True)
        latest = dict(earlier, problem="Latest code finding.")
        probe = dict(file=f"docs/spec/{ITEM}.md", problem="Latest probe finding.", where="probe", mustFix=True)
        write(Path(self.root, HELD), "// private fixture\n")
        git(self.root, "add", "--", HELD)
        git(self.root, "commit", "-qm", "add private fixture", "--", HELD)
        private = dict(file=HELD, problem="Advisory observation.", where="probe", mustFix=False)
        self.scenario({
            "reviewer": {"turns": [{"findings": [earlier]}] * (count - 1) + [{"findings": [latest, probe, private]}]},
            "probe-author": {"summary": "Added coverage."},
            "implementer": {"summary": "Corrected behavior."},
        })
        return "Review findings:\n" + json.dumps([latest, probe, {"holdoutFinding": 3, "mustFix": False}],
                                                  separators=(",", ":"))

    def test_review_limit_keeps_the_latest_findings_and_both_owners_answers(self):
        latest = self.review_rounds(24)
        result = self.run_item([])
        self.assert_round_limit(result, "Review", 25, (
            latest, "Probe author's answer:\nsummary:\nAdded coverage.\nareas:\n[]",
            "Implementer's answer:\nsummary:\nCorrected behavior.\nprobeFindings:\n[]",
        ))
        self.assertNotIn("Earlier code finding.", result["reason"])
        self.assert_holdout_privacy(Path(HELD).stem, result)
        self.assert_phase_count("Review", 24)
        self.assertEqual(sum(call["role"] == "reviewer" for call in self.calls()), 24)

    def test_lands_after_24_reviews(self):
        self.review_rounds(23)
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_phase_count("Review", 24)

    def test_a_review_task_over_the_limit_leaves_out_the_oldest_exchanges(self):
        self.review_rounds(5)
        scenario = json.loads(Path(self.root, "scenario.json").read_text())
        scenario["implementer"] = {"turns": [{"summary": f"Correction {index}. " + "x" * 20000} for index in range(6)]}
        self.scenario(scenario)
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        tasks = [call["task"] for call in self.calls() if call["role"] == "reviewer"]
        self.assertTrue(all(len(task.encode("utf-8")) <= 65536 for task in tasks))
        self.assertNotIn("left out)", tasks[1])
        self.assertIn("(the oldest ", tasks[-1])
        self.assertNotIn("Correction 1.", tasks[-1])
        self.assertIn("Latest code finding.", tasks[-1])
        self.assertIn("Goal of the item: ", tasks[-1])

    def spec_rounds(self, repairs):
        self.scenario({"implementer": {"turns": [
            {"probeFindings": [f"Missing observation {index}."]} for index in range(repairs)
        ]}})
        return self.run_item([])

    def test_spec_and_probes_limit_counts_the_initial_entry(self):
        result = self.spec_rounds(49)
        self.assert_round_limit(result, "Spec and probes", 50)
        self.assert_phase_count("Spec and probes", 49)
        self.assertEqual(sum(call["role"] == "probe-author" for call in self.calls()), 49)

    def test_lands_after_49_spec_and_probes_entries(self):
        result = self.spec_rounds(48)
        self.assertEqual(result["status"], "landed", result)
        self.assert_phase_count("Spec and probes", 49)

    def agent_rounds(self, retries):
        finding = dict(file="Sources/demo.txt", problem="Repair required.", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]},
                       "implementer": {"turns": [{}] + [{"fail": os.EX_TEMPFAIL}] * retries,
                                       "summary": "Repair committed."}})
        return self.run_item([])

    def test_agent_limit_counts_retries_across_the_area_handoff(self):
        result = self.agent_rounds(194)
        self.assert_round_limit(result, "agent starts", 200, (
            "Implementer's answer:\nsummary:\nRepair committed.\nprobeFindings:\n[]",
        ))
        self.assertEqual(len(self.calls()), 199)
        self.assertEqual(self.calls()[-1]["role"], "implementer")

    def test_lands_after_199_agent_starts(self):
        result = self.agent_rounds(193)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(len(self.calls()), 199)

    def test_agent_limit_can_be_lowered(self):
        result = self.run_item([], settings={"NASHI_FLOW_AGENT_LIMIT": "2"})
        self.assert_round_limit(result, "agent starts", 2)
        self.assertEqual([call["role"] for call in self.calls()], ["spec-author"])

    def test_spec_and_probes_limit_can_be_lowered(self):
        result = self.flow(self.kind, dict(ARGS, kind=self.kind), settings={"NASHI_FLOW_SPEC_AND_PROBES_LIMIT": "1"})
        self.assert_round_limit(result, "Spec and probes", 1)
        self.assert_phase_count("Spec and probes", 0)
        self.assertEqual(self.calls(), [])

    def test_review_limit_can_be_lowered(self):
        result = self.run_item([], settings={"NASHI_FLOW_REVIEW_LIMIT": "1"})
        self.assert_round_limit(result, "Review", 1)
        self.assert_phase_count("Review", 0)
        self.assertEqual([call["role"] for call in self.calls()], ["spec-author", "probe-author", "implementer"])

    def test_unchanged_tree_stops_before_the_review_limit(self):
        finding = dict(file="Sources/demo.txt", problem="Unresolved code finding.", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}] * 2 + [real_defect(1)]},
                       "implementer": {"turns": [{}, {"noWrite": True, "summary": "No change."}]}})
        result = self.run_item([], settings={"NASHI_FLOW_REVIEW_LIMIT": "3"})
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(result["reason"].split("\n\n")[0],
                         "Review returned must-fix findings again on the unchanged tree.")
        self.assertIn("No change.", result["reason"])
        self.assert_phase_count("Review", 2)

    def test_invalid_round_limit_blocks_startup(self):
        variable = "NASHI_FLOW_SPEC_AND_PROBES_LIMIT"
        for value in ("", "0", "-1", "1.5", "NaN", "inf"):
            with self.subTest(value=value):
                result = self.flow(self.kind, dict(ARGS, kind=self.kind), settings={variable: value})
                self.assertEqual((result["status"], result["reason"]),
                                 ("blocked", f"{variable} must be a positive decimal integer"))
                self.assertEqual(self.calls(), [])

    def test_preland_own_collision_goes_to_sealed_author_before_landing(self):
        private = Path("conformance/holdout", ITEM, Path(HELD).name)
        name = Path(HELD).stem
        source = "Sources/Foundation/Demo.swift"
        write(Path(self.root, private), "// private fixture\n")
        git(self.root, "add", "--", str(private))
        git(self.root, "commit", "-qm", "set up private collision fixture", "--", str(private))
        self.scenario({
            "implementer": {"write": source, "contents": "// " + name + "\n"},
            "probe-author": {"turns": [dict(areas=[ITEM]), dict(areas=[ITEM], summary=name),
                                       dict(areas=[ITEM], addPublic=name)]},
        })

        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean[:-1] + ["Spec and probes", "probe-author", "probe-author"]
                          + self.oracle + self.land)
        report = "conformance/holdout/.holdout-names-change.txt"
        *earlier, first, second = self.calls()
        for call in (first, second):
            self.assertIn(report, call["task"])
            self.assertIn(f"{source}: {ITEM}", call["task"])
        self.assertIn("the probe author's answer names a holdout probe", second["task"])
        for call in earlier:
            self.assertNotIn(report, call["task"])
        self.assert_holdout_privacy(name, result)

    def test_preland_other_area_collision_goes_to_sealed_author(self):
        name = Path(HELD).stem
        memo = f"docs/spec/{ITEM}.md"
        write(Path(self.root, HELD), "// private fixture\n")
        write(Path(self.root, memo), "original memo\n")
        git(self.root, "add", "--", HELD, memo)
        git(self.root, "commit", "-qm", "set up other area collision fixture", "--", HELD, memo)
        other = "Demo/Zed"
        self.scenario({
            "implementer": {"write": memo, "contents": name + "\n"},
            "probe-author": {"turns": [dict(areas=[ITEM]), dict(areas=[ITEM]),
                                       dict(areas=[other], promote=HELD)]},
        })

        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean[:-1] + ["Spec and probes", "probe-author", "probe-author"] + self.oracle + self.land)
        author = self.calls()[-1]
        self.assertIn("Return every affected holdout area for the oracle request", author["task"])
        self.assertEqual(author["role"], "probe-author")
        self.assertIn("conformance/holdout/.holdout-names-change.txt", author["task"])
        self.assertIn(f"{memo}: {other}", author["task"])
        self.assertIn(f"harness/oracle-request --area {other}", (self.run_dir / "log").read_text())
        public = Path(self.root, "conformance/probes", other, Path(HELD).name)
        self.assertEqual(public.read_text(), "// private fixture\n")
        self.assertEqual(Path(self.root, memo).read_text(), name + "\n")
        self.assertFalse(Path(self.root, HELD).exists())
        self.assertEqual(Path(self.root, HELD).with_name("replacement_fixture.swift").read_text(), public.read_text())
        self.assert_holdout_privacy(name, result)

    def test_preland_api_docs_failure_goes_to_the_spec_author_before_landing(self):
        memo = f"docs/spec/{ITEM}.md"
        diagnostic = f"api-docs-check: {ITEM}: Demo type entry has membersTranscribed false"
        program = "tools/api-docs-check"
        write(Path(self.root, memo), "complete fixture\n")
        write(Path(self.root, program), f"""#!/bin/sh
if ! grep -qx "complete fixture" {memo}; then
    echo '{diagnostic}' >&2
    exit 1
fi
""", 0o755)
        git(self.root, "add", "--", memo)
        git(self.root, "commit", "-qm", "script API docs lint", "--", program, memo)
        self.scenario({"implementer": {"turns": [dict(write=memo, contents="needs transcription\n"), {}]},
                       "spec-author": {"turns": [{}, dict(align=memo)]},
                       "probe-author": {"areas": [ITEM]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean[:-1] + ["Spec and probes", "spec-author", "probe-author"]
                          + self.oracle + self.clean)
        spec = self.calls()[-4]
        self.assertEqual(spec["role"], "spec-author")
        self.assertIn([program + " --check", diagnostic], json.loads(spec["task"].splitlines()[2]))

    def test_own_area_name_collision_goes_only_to_sealed_author_then_oracle(self):
        command = "harness/holdout-names-check"
        report = "conformance/holdout/.holdout-names-change.txt"
        memo = f"docs/spec/{ITEM}.md"
        name = Path(HELD).stem
        own = f"{memo}: {ITEM}"
        private = Path(HELD).parent.parent / ITEM / Path(HELD).name
        write(Path(self.root, private), "// private fixture\n")
        git(self.root, "add", "--", str(private))
        git(self.root, "commit", "-qm", "set up private collision fixture", "--", str(private))
        self.replay_fixture(command, [own])
        self.arrange_holdout_author(dict(areas=[ITEM], summary=name), dict(areas=[ITEM]))
        result = self.run_item([dict(self.check, records=[[command, [own]]],
                                     collisionReport=f"{memo!r}:1: {name!r}\n")])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + ["Spec and probes", "probe-author", "probe-author"]
                          + self.oracle + self.land)
        calls = self.calls()
        repairs = calls[-2:]
        for call in repairs:
            self.assertIn(report, call["task"])
            self.assertIn(own, call["task"])
        self.assertIn("the probe author's answer names a holdout probe", repairs[1]["task"])
        for call in calls[:-2]:
            self.assertNotIn(report, call["task"])
        self.assert_holdout_privacy(name, result)

    def test_mixed_name_collisions_keep_the_original_owners_for_other_diagnostics(self):
        command = "harness/holdout-names-check"
        report = "conformance/holdout/.holdout-names-change.txt"
        own = f"Sources/Foundation/Demo.swift: {ITEM}"
        outside = f"Sources/Other/Demo.swift: {ITEM}"
        other_area = "Sources/Foundation/Demo.swift: Foundation/Other, Foundation/Third"
        no_area = "Sources/Foundation/Demo.swift: no area of the holdout"
        name = Path(HELD).stem
        self.replay_fixture(command, [own, outside, other_area, no_area])
        self.arrange_holdout_author(dict(areas=[ITEM, "Foundation/Other", "Foundation/Third"], addPublic="public_observation"))
        result = self.run_item([dict(self.check, records=[[command, [own, outside, other_area, no_area]]],
                                     collisionReport=f"'Sources/Foundation/Demo.swift':1: {name!r}\n")])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean + self.repair + ["oracle-request", "commit-goldens"] * 2 + self.clean)
        author, worker = self.calls()[-3:-1]
        self.assertIn(report, author["task"])
        self.assertIn(own, author["task"])
        self.assertIn(other_area, author["task"])
        for area in ("Foundation/Other", "Foundation/Third"):
            self.assertIn(f"harness/oracle-request --area {area}", (self.run_dir / "log").read_text())
        self.assertEqual(json.loads(worker["task"].splitlines()[1]),
                         [[command, no_area], [command, outside]])
        for call in self.calls():
            if call != author:
                self.assertNotIn(report, call["task"])
        self.assert_holdout_privacy(name, result)

    def test_area_handoff_uses_startup_code_after_main_changes(self):
        root = Path(self.root)
        guard = """import __main__
from pathlib import Path
if Path(getattr(__main__, "__file__", "")).resolve() != Path(__file__).with_name("findings-holdout").resolve():
    raise ImportError("the running flow must use its startup flow_common module")
"""
        for replacement in ("import", "syntax"):
            with self.subTest(replacement=replacement):
                if replacement == "syntax":
                    git(self.root, "restore", "--source", original, "--", "harness/flows/fix.py",
                        "harness/flow_common.py")
                fix = ("from flow_common import REMOVED\ndef flow(args, steps): pass\n"
                       if replacement == "import" else "def =\n")
                write(root / "harness/oracle-request", f"""#!/bin/sh
set -eu
cd ../..
cat > harness/flows/fix.py <<'PY_SOURCE'
{fix}PY_SOURCE
cat > harness/flow_common.new <<'PY_SOURCE'
{guard}PY_SOURCE
cat harness/flow_common.py >> harness/flow_common.new
mv harness/flow_common.new harness/flow_common.py
harness/commit-main harness/flows/fix.py harness/flow_common.py -m 'replace live flow modules' \
    > "$NASHI_RUN_DIR/replacement"
echo '{{"id":"job"}}'
""", 0o755)
                git(self.root, "commit", "-qm", "set oracle stand-in", "--",
                    "harness/oracle-request", "harness/flows/fix.py", "harness/flow_common.py")
                original = git(self.root, "rev-parse", "main").strip()
                calls = len(self.calls())
                write(root / ".git/land-failures", "[]")
                result = self.flow("area", dict(ARGS, kind="area"), timeout=HANG_LIMIT)
                self.assertEqual(result["status"], "landed", result)
                changed = (self.run_dir / "replacement").read_text().strip()
                self.assertNotEqual(changed, original[:len(changed)])
                self.assertEqual(git(self.root, "show", f"{changed}:harness/flows/fix.py"), fix)
                self.assertEqual(git(self.root, "show", f"{changed}:harness/flow_common.py"),
                                 guard + git(self.root, "show", f"{original}:harness/flow_common.py"))
                self.assertEqual([call["role"] for call in self.calls()[calls:]],
                                 ["spec-author", "probe-author", "implementer", "reviewer"])
                self.assertEqual(json.loads((self.run_dir / "meta.json").read_text())["flowCommit"], original)
                self.assertEqual((self.run_dir / "log").read_text().splitlines()[0].split(" ", 1)[1],
                                 "flow commit " + original)

    def test_initial_probe_author_unmet_goal_stops_before_oracle(self):
        reason = "A public observation for the named behavior could not be made."
        self.scenario({"probe-author": {"output": json.dumps(dict(summary="s", unmet=reason))}})
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo", reason=reason))
        self.assert_route([], refused=True)

    def test_initial_probe_author_open_reaches_oracle_work_review_and_landing(self):
        point = "  No goldens yet.\nThe simulator must answer the probes.  "
        self.scenario({"probe-author": {"output": json.dumps(dict(summary="s", open=[point]))}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.clean)
        spec, probes, work, review = self.calls()
        for call in (spec, probes):
            self.assertIn("The oracle has not run. Missing goldens and unverified probes belong in open.",
                          call["task"])
        for call in (work, review):
            self.assertIn(f"probe-author:\n{point}\n", call["task"])

    def test_open_points_of_multiple_roles_reach_later_steps(self):
        points = {"spec-author": "The simulator still has to decide the default.",
                  "probe-author": "The first oracle run must supply the golden.",
                  "implementer": "Landing must judge the affected modules."}
        self.scenario({role: {"output": json.dumps(dict(summary="s", open=[points[role]]))}
                       for role in ("spec-author", "probe-author")} | {
            "implementer": {"open": [points["implementer"]]},
            "reviewer": {"turns": [{"findings": [
                dict(file="Sources/demo.txt", problem="Repair the implementation.", where="code", mustFix=True)
            ]}]}
        })
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.work + self.review + ["findings-holdout"] + self.clean)
        _, _, work, review, repair, final_review = self.calls()
        for role in ("spec-author", "probe-author"):
            self.assertIn(f"{role}:\n{points[role]}\n", work["task"])
        for role, point in points.items():
            formatted = f"{role}:\n{point}\n"
            for prompt in (review["task"], repair["handoff"], final_review["task"]):
                self.assertIn(formatted, prompt)
            self.assertNotIn(formatted, repair["task"])

    def test_open_goal_finding_goes_to_implementer_and_lands_when_closed(self):
        point = "The implementation still needs to handle the behavior recorded in the new golden."
        finding = dict(file="Sources/demo.txt", problem="Goal unmet: " + point, where="other", mustFix=True)
        self.scenario({"probe-author": {"output": json.dumps(dict(summary="s", open=[point]))},
                       "reviewer": {"turns": [{"findings": [finding]}]}})
        result = self.run_item([])
        self.assertEqual(result["status"], "landed", result)
        self.assert_route(self.work + self.review + ["findings-holdout"] + self.clean)
        review, repair, next_review = self.calls()[-3:]
        formatted = f"probe-author:\n{point}\n"
        for prompt in (review["task"], repair["handoff"], next_review["task"]):
            self.assertIn(formatted, prompt)
        self.assertNotIn(formatted, repair["task"])
        self.assertEqual(json.loads(repair["task"].splitlines()[1]), [finding])

    def test_open_goal_finding_twice_stops_before_landing(self):
        point = "The implementation still needs to handle the behavior recorded in the new golden."
        finding = dict(file="Sources/demo.txt", problem="Goal unmet: " + point, where="other", mustFix=True)
        self.scenario({"probe-author": {"output": json.dumps(dict(summary="s", open=[point]))},
                       "reviewer": {"turns": [{"findings": [finding]}] * 2 + [real_defect(1)]}})
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo",
                                     reason=finding["problem"]))
        self.assert_route((self.work + self.review + ["findings-holdout"]) * 2 + ["reviewer"])
        self.assertIn(f"probe-author:\n{point}\n", self.calls()[-2]["task"])

    def test_invalid_open_worker_answer_is_rejected(self):
        self.scenario({"probe-author": {"turns": [
            {"output": json.dumps(dict(summary="s", open="missing goldens"))},
            {"output": json.dumps(dict(summary="s", open=["missing goldens", 0]))},
        ]}})
        result = self.run_item([])
        error = "expected an array of strings in open"
        self.assertEqual(result["reason"],
                         f"the probe-author gave no answer twice (first: {error}, second: {error})")
        self.assertEqual(result["status"], "stuck")
        self.assert_route(["probe-author"], refused=True)

    def test_unmet_with_open_still_stops_before_oracle(self):
        reason = "The required probes could not be written."
        self.scenario({"probe-author": {"output": json.dumps(
            dict(summary="s", unmet=reason, open=["The oracle still has to supply a golden."]))}})
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo", reason=reason))
        self.assert_route([], refused=True)

    def test_spec_author_unmet_stops_before_probe_author(self):
        reason = "The declarations could not be written."
        self.scenario({"spec-author": {"output": json.dumps(dict(summary="s", unmet=reason))}})
        result = self.run_item([])
        self.assertEqual(result, dict(status="stuck", item=ITEM, branch="item/Foundation_Demo", reason=reason))
        self.assertEqual([call["role"] for call in self.calls()], ["spec-author"])

    def test_baseline_probe_findings_count_across_review_and_landing_repairs(self):
        memo = f"docs/spec/{ITEM}.md"
        finding = dict(file=memo, problem="unverified behavior", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]},
                       "implementer": {"write": memo, "probeFindings": ["missing case"]},
                       "probe-author": {"areas": [ITEM]}})
        path = Path(self.root, ".git/land-failures")
        path.write_text(json.dumps([dict(self.check, probes=[name]) for name in ("one", "two")]))
        result = self.flow("area", dict(ARGS, kind="baseline"))
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "implementer probe findings repeated three times in a row"))
        self.assert_owners()
        self.assert_route(self.review + ["findings-holdout"] + self.work
                          + (self.repair + self.clean_review + self.land + self.work) * 2)
        initial, first_call, second_call = [c for c in self.calls() if c["role"] == "probe-author"]
        self.assertEqual([c["mode"] for c in (initial, first_call, second_call)],
                         ["fresh", "continued", "continued"])
        spec = self.calls()[0]
        self.assertEqual((spec["role"], spec["mode"]), ("spec-author", "fresh"))
        self.assertEqual(spec["argv"][-3:], ["--session-file", "spec-author.session", "--task-pair"])
        first, second = first_call["task"], second_call["task"]
        for task in (first, second):
            self.assertEqual(json.loads(task.splitlines()[1]), ["missing case"])
        self.assertNotIn(self.repeat, first)
        self.assertIn(self.repeat, second)

    def test_baseline_review_lint_and_check_use_work_and_conflict_uses_spec(self):
        memo = f"docs/spec/{ITEM}.md"
        finding = dict(file=memo, problem="wrong count", where="code", mustFix=True)
        self.scenario({"reviewer": {"turns": [{"findings": [finding]}]},
                       "implementer": {"write": memo, "turns": [{"write": memo}, {"write": "docs/known-gaps.md"}]}})
        write(Path(self.root, REPAIR_LINT), """#!/bin/sh
if [ ! -f docs/known-gaps.md ]; then
    echo 'claudemd-check: missing fixture'
    exit 1
fi
""", 0o755)
        git(self.root, "commit", "-qm", "require notice", "--", REPAIR_LINT)
        path = Path(self.root, ".git/land-failures")
        conflict = f"docs/spec/{ITEM}-owner.md"
        failures = [self.check, {"moveMain": [conflict]}]
        self.seed_landing_conflicts(failures)
        path.write_text(json.dumps(failures))
        result = self.flow("area", dict(ARGS, kind="baseline"))
        self.assertEqual(result["status"], "landed", result)
        self.assert_owners([call for call in self.calls() if not call["task"].startswith("Resolve this rebase stop")])
        self.assert_route(self.review + ["findings-holdout"] + self.clean[:-1] + self.clean * 2
                          + ["spec-author", "continue-rebase"] + self.clean_review + self.land)
        tasks = [c["task"] for c in self.calls() if c["role"] == "implementer"]
        review, lint, check = tasks
        self.assertEqual(json.loads(review.splitlines()[1]), [finding])
        self.assertIn("Lints failed before landing.", lint)
        self.assertIn("Its output is failed-check.out;", check)
        resolution = self.calls()[-2]["task"]
        self.assertIn(f'Your paths are ["{conflict}"]', resolution)
        self.assertIn("Run no git rebase command yourself.", resolution)
        for task in tasks:
            self.assertIn("Write nothing under Sources/.", task)
            self.assertNotIn("Make the public probes pass", task)
            self.assertNotIn("Make every public probe of the area pass", task)

    def test_dirty_baseline_still_runs_no_implementer(self):
        path = Path(self.root, ".git/land-failures")
        path.write_text(json.dumps([{"leave": ["notes.txt"]}]))
        result = self.flow("area", dict(ARGS, kind="baseline"))
        self.assertEqual((result["status"], result["reason"]), ("stuck", 'dirty: baseline item ["notes.txt"]'))
        self.assertEqual([c["role"] for c in self.calls()], ["spec-author", "probe-author", "reviewer"])
        self.assert_owners()


class LandingTest(Scratch):
    def setUp(self):
        super().setUp()
        wt = subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True,
                            capture_output=True, text=True).stdout.strip()
        write(os.path.join(wt, "Sources/demo.txt"), "implemented\n")
        git(wt, "add", "--", "Sources/demo.txt")
        git(wt, "commit", "-q", "-m", "implement", "--", "Sources/demo.txt")
        self.planned = self.backlog() + "- [ ] fix Foundation/Next -- next\n"
        write(os.path.join(self.root, "BACKLOG.md"), self.planned)
        self.elapsed = 0

    def preland(self, code):
        ran = subprocess.run(["harness/preland-lints", ITEM], cwd=self.root, env=scratch_env(),
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (code, ""), ran.stdout)
        line, = ran.stdout.splitlines()
        return json.loads(line)

    def assert_rebase_error(self, tool, cause, expected_lines):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        tip = git(wt, "rev-parse", "HEAD")
        branch = git(wt, "symbolic-ref", "HEAD")
        ran = subprocess.run([f"harness/{tool}", ITEM], cwd=self.root, env=scratch_env(),
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (2 if tool == "preland-lints" else 1, ""), ran.stdout)
        answer = json.loads(ran.stdout)
        self.assertEqual((answer["status"], answer.get("cause")), ("error", cause), answer)
        for line in expected_lines:
            self.assertIn(line, answer["reason"].splitlines())
        self.assertEqual(git(wt, "symbolic-ref", "HEAD"), branch)
        self.assertEqual(git(wt, "rev-parse", branch.strip()), tip)
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        for name in ("rebase-merge", "rebase-apply"):
            path = git(wt, "rev-parse", "--git-path", name).strip()
            self.assertFalse((wt / path).exists())
        return answer["reason"]

    def test_rebase_driver_error_aborts_and_reports_both_streams(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        write(Path(self.root, ".gitattributes"), "Sources/demo.txt merge=fixture\n")
        write(Path(self.root, "Sources/demo.txt"), "upstream\n")
        git(self.root, "add", "--", ".gitattributes", "Sources/demo.txt")
        git(self.root, "commit", "-qm", "change file on main", "--", ".gitattributes", "Sources/demo.txt")
        script = Path(self.root, ".git/fixture-driver")
        write(script, f"""#!/bin/sh
echo too-early
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16; do echo padding; done
echo 'driver stdout'
echo 'driver stderr' >&2
echo 'driver path {HELD}' >&2
exit 129
""", 0o755)
        git(wt, "config", "merge.fixture.driver", shlex.quote(str(script)))
        for tool in ("preland-lints", "land"):
            with self.subTest(tool=tool):
                reason = self.assert_rebase_error(tool, "merge-driver", [
                    "driver stdout", "driver stderr", "error: failed to execute internal merge",
                    f"driver path {os.path.dirname(HELD)} [redacted]", "Custom merge driver exited 129",
                ])
                self.assertNotIn(os.path.basename(HELD), reason)
                self.assertNotIn("too-early", reason)

    def test_rebase_starts_no_background_maintenance_that_could_write_the_trace(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        # Two packs over a limit of one make every automatic gc run its hook, which ends it.
        git(self.root, "repack", "-dq")
        write(Path(self.root, "Sources/other.txt"), "other\n")
        git(self.root, "add", "--", "Sources/other.txt")
        git(self.root, "commit", "-qm", "advance main again", "--", "Sources/other.txt")
        git(self.root, "repack", "-dq")
        git(self.root, "config", "gc.autoPackLimit", "1")
        seen = Path(self.root, ".git/maintenance")
        write(Path(self.root, ".git/hooks/pre-auto-gc"),
              f"#!/bin/sh\necho \"trace=$GIT_TRACE2_EVENT\" >> {shlex.quote(str(seen))}\nexit 1\n", 0o755)
        subprocess.run(["git", "-C", self.root, "gc", "--auto"], check=True, capture_output=True, timeout=HANG_LIMIT)
        self.assertEqual(seen.read_text(), "trace=\n")
        # Git runs maintenance after a rebase that finds the branch up to date, as a landing's second one does.
        for _ in range(2):
            ran = subprocess.run(["harness/preland-lints", "--rebase-only", ITEM], cwd=self.root, env=scratch_env(),
                                 capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual((ran.returncode, ran.stderr), (0, ""), ran.stdout)
            self.assertEqual(git(wt, "merge-base", "HEAD", "main"), git(self.root, "rev-parse", "main"))
        self.assertNotIn("nashi-rebase-", seen.read_text())

    def test_rebase_held_index_lock_reports_error_and_preserves_the_lock(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        lock = wt / git(wt, "rev-parse", "--git-path", "index.lock").strip()
        lock.write_text("held by the fixture\n")
        for tool in ("preland-lints", "land"):
            with self.subTest(tool=tool):
                self.assert_rebase_error(tool, "git-lock", [
                    f"error: Unable to create '{lock}': File exists.",
                ])
                self.assertEqual(lock.read_text(), "held by the fixture\n")

    def test_unclassified_rebase_failure_reports_the_git_and_hook_messages(self):
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        write(Path(self.root, ".git/hooks/pre-rebase"), "#!/bin/sh\necho 'fixture declined' >&2\nexit 1\n", 0o755)
        for tool in ("preland-lints", "land"):
            with self.subTest(tool=tool):
                self.assert_rebase_error(tool, None, ["fixture declined", "fatal: The pre-rebase hook refused to rebase."])

    def test_rebase_held_branch_ref_reattaches_head_without_writing_the_lock(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        branch = git(wt, "symbolic-ref", "HEAD").strip()
        lock = wt / git(wt, "rev-parse", "--git-path", branch + ".lock").strip()
        lock.write_text("held by the fixture\n")
        for tool in ("preland-lints", "land"):
            with self.subTest(tool=tool):
                self.assert_rebase_error(tool, "git-lock", [f"error: could not update {branch}"])
                self.assertEqual(lock.read_text(), "held by the fixture\n")

    def test_preexisting_rebase_is_reported_and_left_in_progress(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        stopped = subprocess.run(["git", "-C", wt, "rebase", "--exec", "false", "main"],
                                 capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(stopped.returncode, 1, stopped.stderr)
        state = wt / git(wt, "rev-parse", "--git-path", "rebase-merge").strip()
        before = git(wt, "rev-parse", "HEAD")
        for tool, code in (("preland-lints", 2), ("land", 1)):
            with self.subTest(tool=tool):
                ran = subprocess.run([f"harness/{tool}", ITEM], cwd=self.root, env=scratch_env(),
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((ran.returncode, ran.stderr), (code, ""), ran.stdout)
                answer = json.loads(ran.stdout)
                self.assertEqual((answer["status"], answer["cause"], answer["reason"]), (
                    "error", "rebase-in-progress", "a git rebase is already in progress in the item worktree",
                ))
                self.assertTrue(state.is_dir())
                self.assertEqual(git(wt, "rev-parse", "HEAD"), before)
        git(wt, "rebase", "--abort")

    def test_preland_holdout_name_lint_reports_only_the_area_and_clears_old_report(self):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        private = Path("conformance/holdout", ITEM, Path(HELD).name)
        write(wt / private, "// private fixture\n")
        git(wt, "add", "--", str(private))
        git(wt, "commit", "-qm", "add private fixture", "--", str(private))
        source = "Sources/demo.txt"
        write(wt / source, Path(HELD).stem + "\n")
        git(wt, "commit", "-qm", "add collision fixture", "--", source)

        result = self.preland(1)
        self.assertEqual(result["status"], "failed")
        output = Path(result["output"]).read_text()
        report = "conformance/holdout/.holdout-names-change.txt"
        self.assertEqual(output.split(f"$ {NAME_LINT} (exit 1)\n")[1].split("\n$ ", 1)[0].splitlines(), [
            f"{source}: {ITEM}",
            "holdout-names-check: 1 of the 1 files the change adds lines to name a holdout probe; "
            f"which, and where: {report}",
        ])
        self.assertNotIn(Path(HELD).stem, output)
        self.assertTrue((wt / report).is_file())

        write(wt / source, "implemented\n")
        git(wt, "commit", "-qm", "remove collision fixture", "--", source)
        result = self.preland(0)
        self.assertEqual(result["status"], "passed")
        self.assertIn(f"$ {NAME_LINT} (exit 0)", Path(result["output"]).read_text().splitlines())
        self.assertFalse((wt / report).exists())

    def test_preland_runs_the_rebased_check_commands_and_preserves_previous_output(self):
        first = self.preland(0)
        earlier = Path(first["output"]).read_text()
        check = Path(self.root, "tools/check")
        check.write_text(check.read_text().replace('"tools/claudemd-check"', '"tools/claudemd-check --updated"'))
        git(self.root, "commit", "-qm", "change lint invocation", "--", "tools/check")
        second = self.preland(0)
        self.assertEqual((first["status"], second["status"]), ("passed", "passed"))
        self.assertNotEqual(first["output"], second["output"])
        self.assertEqual(Path(first["output"]).read_text(), earlier)
        self.assertIn("limited bash -c tools/claudemd-check", earlier.splitlines())
        lines = Path(second["output"]).read_text().splitlines()
        self.assertIn("limited bash -c tools/claudemd-check --updated", lines)
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        self.assertEqual(git(wt, "rev-parse", "HEAD^"), git(self.root, "rev-parse", "main"))
        self.assertEqual(lines.count(git(wt, "rev-parse", "HEAD").strip()), len(TRACE_LINTS))

    def change_check(self, before_imports, extra_files=()):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        path = wt / "tools/check"
        path.write_text(path.read_text().replace("import concurrent.futures",
                                                 before_imports + "\nimport concurrent.futures", 1))
        names = ["tools/check"]
        for name, content in extra_files:
            write(wt / name, content)
            names.append(name)
        git(wt, "add", "--", *names)
        git(wt, "commit", "-qm", "change item check", "--", *names)
        return wt

    def test_preland_fails_when_only_the_adr_purpose_lint_fails(self):
        self.assertEqual(self.preland(0)["status"], "passed")
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        write(wt / "DECISIONS.md", "## ADR-0001 Fixture\n")
        git(wt, "commit", "-qm", "remove purpose", "--", "DECISIONS.md")
        answer = self.preland(1)
        self.assertEqual(answer["status"], "failed")
        lines = Path(answer["output"]).read_text().splitlines()
        self.assertEqual([line for line in lines if line.startswith("$ ") and line.endswith("(exit 1)")],
                         ["$ harness/adr-purpose (exit 1)"])
        self.assertIn("adr-purpose: DECISIONS.md: expected exactly one nonempty Purpose line in ADR-0001", lines)

    def test_preland_runs_new_lint_unless_marked_landing_only(self):
        program = "tools/fixture-lint"
        wt = self.change_check(
            "", [(program, "#!/bin/sh\necho 'fixture lint executed'\nexit 1\n")])
        (wt / program).chmod(0o755)
        check = wt / "tools/check"
        original = check.read_text()
        check.write_text(original.replace("LINT = [", f"LINT = [{program!r}, "))
        git(wt, "commit", "-qm", "add lint", "--", "tools/check", program)
        failed = self.preland(1)
        self.assertEqual(failed["status"], "failed")
        self.assertIn(f"$ {program} (exit 1)\nlimited bash -c {program}\nfixture lint executed\n",
                      Path(failed["output"]).read_text())
        check.write_text(check.read_text().replace("LAND_ONLY_LINTS = (", f"LAND_ONLY_LINTS = ({program!r},"))
        git(wt, "commit", "-qm", "defer lint", "--", "tools/check")
        passed = self.preland(0)
        self.assertEqual(passed["status"], "passed")
        report = Path(passed["output"]).read_text()
        self.assertNotIn(program, report)
        self.assertNotIn("fixture lint executed", report)

    def test_preland_imports_new_modules_from_the_item(self):
        self.change_check("from preland_item_module import EXPECTED\nassert EXPECTED == 42",
                          [("harness/preland_item_module.py", "EXPECTED = 42\n")])
        answer = self.preland(0)
        self.assertEqual(answer["status"], "passed")
        check = load_check()
        expected = ["$ harness/private_text.py --range (exit 0)"]
        expected += [f"$ {command} (exit 0)" for command in check.LINT if command not in check.LAND_ONLY_LINTS]
        expected += [f"$ {command} (exit 0)" for command in check.PRELAND_TESTS]
        self.assertEqual([line for line in Path(answer["output"]).read_text().splitlines()
                          if line.startswith("$ ")], expected)

    # A failing case of a self-test as unittest prints it.
    FAILING_TEST = "import sys\nprint('FAIL: test_x (__main__.C.test_x)')\nsys.exit(1)\n"

    def fail_self_tests(self, *commands):
        paths = [test_file(command) for command in commands]
        for path in paths:
            write(Path(self.root, path), self.FAILING_TEST)
        git(self.root, "commit", "-qm", "break self-tests", "--", *paths)

    def item_changes(self, path):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        write(wt / path, "changed\n")
        git(wt, "add", "--", path)
        git(wt, "commit", "-qm", "change " + path, "--", path)

    def assert_self_test_stops(self, command):
        answer = self.preland(1)
        self.assertEqual(answer["status"], "failed")
        report = Path(answer["output"]).read_text()
        self.assertEqual([line for line in report.splitlines() if line.startswith("$ ") and line.endswith("(exit 1)")],
                         [f"$ {command} (exit 1)"])
        signature = subprocess.run(["harness/check-signature", answer["output"]],
                                   cwd=Path(self.root, ".worktrees", ITEM.replace("/", "_")),
                                   env=scratch_env(), capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(signature.returncode, 0, signature.stderr)
        self.assertIn([command, "test_x (__main__.C.test_x)"], json.loads(signature.stdout)["units"])

    def test_preland_stops_on_a_tool_self_test(self):
        command = "python3 harness/tests/test_next_work.py"
        self.assertIn(command, load_check().TOOL_TESTS)
        self.fail_self_tests(command)
        self.item_changes("tools/changed")
        self.assert_self_test_stops(command)

    def test_preland_stops_on_a_record_self_test(self):
        command = "python3 harness/tests/test_quarantined_probe_repair.py"
        self.assertIn(command, load_check().RECORD_TESTS)
        self.fail_self_tests(command)
        self.item_changes("harness/changed")
        self.assert_self_test_stops(command)

    def test_preland_stops_on_the_console_name_test(self):
        command = "python3 harness/tests/test_dispatch.py ConsoleNameTests"
        self.assertIn(command, load_check().RECORD_TESTS)
        self.fail_self_tests(command)
        self.item_changes("harness/changed")
        self.assert_self_test_stops(command)

    def test_preland_stops_on_the_record_files_test_for_a_build_script(self):
        command = load_check().RECORD_FILES_TEST
        self.fail_self_tests(command)
        self.item_changes("Sources/UIKit/build-module")
        self.assert_self_test_stops(command)

    def test_preland_stops_on_a_new_independent_test(self):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        path = "harness/tests/test_extra_fixture.py"
        write(wt / path, self.FAILING_TEST)
        git(wt, "add", "--", path)
        git(wt, "commit", "-qm", "add independent test", "--", path)
        self.assert_self_test_stops("python3 -B " + path)

    def test_preland_runs_no_self_test_without_such_a_change(self):
        tests = load_check().PRELAND_TESTS
        self.fail_self_tests(*tests)
        answer = self.preland(0)
        self.assertEqual(answer["status"], "passed")
        headers = [line for line in Path(answer["output"]).read_text().splitlines() if line.startswith("$ ")]
        self.assertTrue(headers)
        self.assertEqual([line for line in headers if any(command in line for command in tests)], [])

    def test_preland_passes_a_self_test_that_main_lists_as_flaky(self):
        command = "python3 harness/tests/test_next_work.py"
        self.fail_self_tests(command)
        write(Path(self.root, "harness/flaky-tests.txt"), f"{command}\ttest_x (__main__.C.test_x)\tharness/repair\n")
        git(self.root, "commit", "-qm", "list a flaky test", "--", "harness/flaky-tests.txt")
        self.item_changes("tools/changed")
        answer = self.preland(0)
        self.assertEqual(answer["status"], "passed")
        self.assertIn(f"preland-lints: QUARANTINED (flaky): {command}: test_x (__main__.C.test_x)",
                      Path(answer["output"]).read_text().splitlines())

    def test_preland_refuses_a_flaky_entry_for_the_console_name_test_as_make_check_does(self):
        command = "python3 harness/tests/test_dispatch.py ConsoleNameTests"
        self.fail_self_tests(command)
        self.item_changes("harness/changed")
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        # make check runs the class in the whole file, which tests the hooks and is never quarantined.
        for listed in ("python3 harness/tests/test_dispatch.py", command):
            with self.subTest(listed=listed):
                write(Path(self.root, "harness/flaky-tests.txt"),
                      f"{listed}\ttest_x (__main__.C.test_x)\tharness/repair\n")
                git(self.root, "commit", "-qm", "list a protected test", "--", "harness/flaky-tests.txt")
                answer = self.preland(1)
                self.assertEqual(answer["status"], "failed")
                lines = Path(answer["output"]).read_text().splitlines()
                self.assertEqual([line for line in lines if line.startswith("$ ") and line.endswith("(exit 1)")],
                                 [f"$ {command} (exit 1)", "$ tools/check --validate-flaky-list (exit 1)"])
                refusal = f"harness/flaky-tests.txt:1: command cannot be quarantined: {listed}"
                self.assertIn("flaky-tests: " + refusal, lines)
                check = subprocess.run(["tools/check", "--validate-flaky-list"], cwd=wt, env=scratch_env(),
                                       capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((check.returncode, check.stdout), (1, f"flaky-tests: {refusal}\n"), check.stderr)

    def test_preland_imports_new_names_from_existing_item_modules(self):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        changed = (wt / "harness/check_details.py").read_text() + "\nITEM_CHECK_NAME = 'item'\n"
        self.change_check("from check_details import ITEM_CHECK_NAME\nassert ITEM_CHECK_NAME == 'item'",
                          [("harness/check_details.py", changed)])
        with patch.dict(os.environ, {"PYTHONPATH": str(Path(self.root, "harness"))}):
            answer = self.preland(0)
        self.assertEqual(answer["status"], "passed")
        self.assertNotIn("ITEM_CHECK_NAME", Path(self.root, "harness/check_details.py").read_text())

    def test_preland_reports_a_check_import_error_as_an_item_failure(self):
        self.change_check("from check_details import UNDEFINED_CHECK_NAME")
        answer = self.preland(1)
        self.assertEqual(set(answer), {"status", "output", "reason"})
        self.assertEqual(answer["status"], "failed")
        lines = Path(answer["output"]).read_text().splitlines()
        self.assertEqual([line for line in lines if line.startswith("$ ")], ["$ tools/check (exit 1)"])
        error = next(line for line in lines if line.startswith("ImportError:"))
        self.assertIn("cannot import name 'UNDEFINED_CHECK_NAME' from 'check_details'", error)
        self.assertNotIn("could not run", "\n".join(lines))
        ran = subprocess.run([str(Path(self.root, "harness/check-signature")), answer["output"]],
                             cwd=Path(answer["output"]).parent.parent, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        self.assertIn(["tools/check", error], json.loads(ran.stdout)["units"])

    def test_preland_rejects_bad_worker_results(self):
        wt = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        script = wt / "harness/check_worker.py"
        results = [[command, 0, ""] for command in LINTS]
        answers = [
            {"version": True, "status": "results", "results": results},
            {"version": 1, "status": "results", "results": []},
            {"version": 1, "status": "results", "results": [results[0]] * 3},
        ]
        for code in (True, 0.0, float("nan"), float("inf"), float("-inf"), -256, 256):
            answers.append({"version": 1, "status": "results",
                            "results": [[LINTS[0], code, ""], *results[1:]]})
        invalid = ["", "{", '{"version": 1, "version": 1}'] + [json.dumps(answer) for answer in answers]
        for payload in invalid:
            with self.subTest(payload=payload):
                script.write_text(f"print({payload!r})\n")
                git(wt, "commit", "-qm", "replace worker answer", "--", "harness/check_worker.py")
                self.assertEqual(self.preland(2), {"status": "error", "reason": "invalid check worker answer"})

    def test_preland_requires_the_regular_worktree_check_script(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        script = wt / "tools/check"
        git(wt, "mv", "--", "tools/check", "tools/.check")
        git(wt, "commit", "-qm", "hide check", "--", "tools/check", "tools/.check")
        # Keep the malformed entries invisible to Git so the regular-file check runs.
        Path(self.root, ".git/info/exclude").write_text("/tools/check\n/tools/Check\n")
        shutil.copy2(script.with_name(".check"), script.with_name("Check"))
        for kind in ("missing", "symlink", "fifo", "directory"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    script.symlink_to(".check")
                elif kind == "fifo":
                    os.mkfifo(script)
                elif kind == "directory":
                    script.mkdir()
                self.assertEqual(self.preland(2), {"status": "error",
                                                   "reason": "tools/check is missing or not a regular file"})
                if kind in ("symlink", "fifo"):
                    script.unlink()

    def test_preland_reports_untracked_files_before_rebasing_or_running_lints(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        before = git(wt, "rev-parse", "HEAD")
        git(self.root, "commit", "-qm", "advance main", "--", "BACKLOG.md")
        paths = ["Sources/New/unfinished.txt", "api-docs/New/Demo.json"]
        for path in paths:
            write(wt / path, "untracked\n")
        self.assertEqual(self.preland(1), {"status": "dirty", "item": ITEM, "paths": paths, "protected": True})
        self.assertEqual(git(wt, "rev-parse", "HEAD"), before)
        self.assertFalse((wt / ".build").exists())

    def test_preland_reports_tracked_edits_that_block_rebase(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        write(wt / "Sources/demo.txt", "unfinished\n")
        self.assertEqual(self.preland(1), {"status": "dirty", "item": ITEM, "paths": ["Sources/demo.txt"],
                                           "protected": False})
        self.assertEqual((wt / "Sources/demo.txt").read_text(), "unfinished\n")

    def test_preland_rejects_an_output_directory_replaced_by_a_file_fifo_or_symlink(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        build = wt / ".build"
        # The scratch .gitignore covers only directories.
        Path(self.root, ".git/info/exclude").write_text("/.build\n")
        other = wt / ".Build"
        other.mkdir()
        for kind in ("file", "fifo", "symlink"):
            with self.subTest(kind=kind):
                if kind == "file":
                    build.touch()
                elif kind == "fifo":
                    os.mkfifo(build)
                else:
                    build.symlink_to(other)
                answer = self.preland(2)
                self.assertEqual(answer["status"], "error")
                self.assertIn(str(build), answer["reason"])
                self.assertEqual(list(other.iterdir()), [])
                build.unlink()

    def land(self, during_wait=None):
        # Advance only land's clock. Git and commit-main use the real shared lock.
        def sleep(seconds):
            self.assertGreater(seconds, 0)
            self.elapsed += seconds
            self.assertLessEqual(self.elapsed, 300)  # limit: the simulated clock, no wait
            if during_wait:
                during_wait()

        land = self.load_script("harness/land")
        out = io.StringIO()
        with patch.object(land, "time", create=True) as clock, patch.object(sys, "argv", ["harness/land", ITEM]), redirect_stdout(out):
            clock.monotonic.side_effect = lambda: self.elapsed
            clock.sleep.side_effect = sleep
            clock.time.side_effect = lambda: 1000 + self.elapsed
            # The record of a wait for the root belongs to the scratch repository.
            with patch.dict(os.environ, NASHI_STATE_DIR=str(Path(self.root, "harness/state"))):
                code = land.main()
        return code, json.loads(out.getvalue())

    def test_check_unable_report_survives_make_exit_translation(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        reason = "tools/conform --changed Foundation (status 3):\nconform: the host cannot be launched"
        report = json.dumps({"judge_unable": reason})
        write(wt / "Makefile", "check:\n\tmkdir -p .build\n\tprintf '%s' " + shlex.quote(report) + " > .build/check-phases.json\n\tfalse\n")
        git(wt, "add", "--", "Makefile")
        git(wt, "commit", "-qm", "fixture check", "--", "Makefile")
        # This fixture changes a judge, which only harness fix items may do.
        # Install the fixture on main as well so the item has no judge change.
        write(Path(self.root, "Makefile"), (wt / "Makefile").read_text())
        git(self.root, "add", "--", "Makefile")
        git(self.root, "commit", "-qm", "fixture check on main", "--", "Makefile")
        code, result = self.land()
        self.assertEqual((code, result["status"], result["phases"]["judge_unable"]), (1, "judge-unable", reason))

    def test_dirty_lists_both_sides_of_a_staged_move_and_individual_untracked_files(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(wt, "config", "status.renames", "true")
        probe = "conformance/probes/Foundation/Demo/p.swift"
        moved = "Sources/moved.swift"
        git(wt, "mv", "--", probe, moved)
        write(wt / "Sources/demo.txt", "unstaged")
        new = "Sources/New/one\r\nmore.txt"
        write(wt / new, "untracked")
        code, result = self.land()
        self.assertEqual((code, result["status"], result.get("protected")), (1, "dirty", True))
        self.assertCountEqual(result["paths"], [probe, moved, "Sources/demo.txt", new])

    def test_dirty_protection_uses_the_root_rules_and_the_item_scope(self):
        land = self.load_script("harness/land")
        for name in ("conformance/PASSING.txt", "conformance/STATUS.json", "conformance/quarantine.txt",
                     "conformance/regressions/Demo/p.swift", "conformance/goldens/Demo/p.json",
                     "api-docs/Demo.json", "PROMPT.md", "CLAUDE.md", "AGENTS.md", "docs/demo.png"):
            with self.subTest(path=name):
                status = b"?? " + os.fsencode(name) + b"\0"
                self.assertEqual(land.dirty_paths(self.root, "harness/demo", status), ([name], True))
        for name in ("harness/land", "tools/conform", "Makefile", "Package.swift", ".claude/hooks/pretool.py"):
            with self.subTest(path=name):
                status = b" M " + os.fsencode(name) + b"\0"
                self.assertEqual(land.dirty_paths(self.root, ITEM, status), ([name], True))
                self.assertEqual(land.dirty_paths(self.root, "harness/demo", status), ([name], False))

    def test_dirty_report_keeps_only_the_area_for_a_hidden_path(self):
        land = self.load_script("harness/land")
        status = b" M " + os.fsencode(HELD) + b"\0"
        self.assertEqual(land.dirty_paths(self.root, ITEM, status), ([os.path.dirname(HELD)], True))

    def test_dirty_requires_the_regular_root_hook(self):
        land = self.load_script("harness/land")
        hook = Path(self.root, ".claude/hooks/pretool.py")
        hidden = hook.rename(hook.with_name(".pretool.py"))
        shutil.copy2(hidden, hook.with_name("Pretool.py"))
        for kind in ("missing", "symlink", "fifo", "directory"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    hook.symlink_to(hidden)
                elif kind == "fifo":
                    os.mkfifo(hook)
                elif kind == "directory":
                    hook.mkdir()
                with self.assertRaises(SystemExit) as failed:
                    land.dirty_paths(self.root, ITEM, b" M Sources/demo.txt\0")
                self.assertEqual(failed.exception.code, "land: pretool.py is missing or not a regular file")
                if kind in ("symlink", "fifo"):
                    hook.unlink()

    def test_a_product_item_moving_a_judge_away_is_refused(self):
        wt = Path(self.root, ".worktrees/Foundation_Demo")
        git(wt, "config", "diff.renames", "true")
        git(wt, "mv", "--", "tools/conform", "tools/elsewhere")
        git(wt, "commit", "-q", "-m", "move judge", "--", "tools/conform", "tools/elsewhere")
        code, result = self.land()
        self.assertEqual((code, result["status"], result.get("paths")), (1, "judge-changed", ["tools/conform"]))

    def test_planner_can_commit_during_wait_and_item_rebases_onto_it(self):
        commits = []
        code, result = self.land(lambda: commits.append(self.commit_backlog()))
        self.assertEqual((code, result["status"]), (0, "merged"), result)
        self.assertEqual(commits, [git(self.root, "rev-parse", "--short", "main^").strip()])
        self.assertEqual(result["commit"], git(self.root, "rev-parse", "--short", "main").strip())
        self.assertEqual(git(self.root, "show", "main:BACKLOG.md"), self.planned)
        self.assertEqual(git(self.root, "show", "main:Sources/demo.txt"), "implemented\n")

    def test_dirty_root_wait_is_bounded(self):
        before = git(self.root, "rev-parse", "main")
        code, result = self.land()
        self.assertEqual((code, result["status"]), (1, "root-dirty"), result)
        self.assertEqual(self.elapsed, 300)
        self.assertEqual((result["paths"], result["root_wait_s"]), (["BACKLOG.md"], 300))
        self.assertEqual(git(self.root, "rev-parse", "main"), before)
        self.assertEqual(self.backlog(), self.planned)

    def test_cleanup_and_push_failures_are_both_reported_after_merge(self):
        write(Path(self.root, "harness/item"), "#!/bin/sh\nexit 3\n", 0o755)
        write(Path(self.root, "harness/push-main"), "#!/bin/sh\necho offline >&2\nexit 4\n", 0o755)
        git(self.root, "commit", "-qm", "fail both steps", "--", "BACKLOG.md", "harness/item", "harness/push-main")
        code, result = self.land()
        self.assertEqual((code, result["status"]), (0, "merged"), result)
        self.assertEqual(result["commit"], git(self.root, "rev-parse", "--short", "main").strip())
        self.assertEqual(result["warning"], "harness/item abandon exited 3")
        self.assertEqual(result["push"], "failed: offline")


class RecordingTest(Scratch):
    def setUp(self):
        super().setUp()
        self.dispatcher = self.load_script("tools/dispatch")
        self.dispatcher.write_json(self.dispatcher.path("control.json"), {"paused": True})
        self.loop = self.dispatcher.Loop()
        self.run_dir = Path(self.dispatcher.RUNS, ITEM.replace("/", "_"))

    def refuse_once(self):
        # Refuse after commit-main has staged BACKLOG.md.
        git(self.root, "config", "core.hooksPath", ".git/hooks")
        write(Path(self.root, ".git/hooks/pre-commit"), """#!/bin/sh
if [ ! -e .git/refused ]; then
    touch .git/refused || exit 2
    echo "refused once" >&2
    exit 1
fi
""", 0o755)

    def assert_repeatable(self, args, expected):
        original = git(self.root, "show", "main:BACKLOG.md")
        self.refuse_once()
        refused = self.dispatcher.tool("tools/next-work", *args)
        self.assertNotEqual(refused.returncode, 0)
        self.assertIn("refused once", refused.stderr.splitlines())
        self.assertEqual(self.backlog(), original)
        self.assertEqual(git(self.root, "status", "--porcelain"), "")
        repeated = self.dispatcher.tool("tools/next-work", *args)
        self.assertEqual(repeated.returncode, 0, repeated.stderr)
        self.assertEqual(git(self.root, "show", "main:BACKLOG.md"), expected)
        self.assertEqual(git(self.root, "status", "--porcelain"), "")

    def test_refused_done_is_clean_and_repeatable(self):
        self.assert_repeatable(["--done", ITEM], "# Backlog\n\n")

    def test_refused_stuck_is_clean_and_repeatable(self):
        self.assert_repeatable(["--stuck", ITEM, "blocked"],
                               "# Backlog\n\n" + LINE.replace("[ ]", "[!]") + " -- stuck: blocked\n")

    def test_refusal_before_staging_restores_only_the_backlog(self):
        pending = Path(self.root, "pending")
        pending.write_text("unrelated\n")
        git(self.root, "add", "--", "pending")
        refused = self.dispatcher.tool("tools/next-work", "--done", ITEM)
        self.assertNotEqual(refused.returncode, 0)
        self.assertIn("commit-main: the root tree is dirty outside the given paths:", refused.stderr.splitlines())
        self.assertEqual(self.backlog(), git(self.root, "show", "main:BACKLOG.md"))
        self.assertEqual(git(self.root, "status", "--porcelain"), "A  pending\n")
        self.assertEqual(git(self.root, "show", ":pending"), "unrelated\n")

    def test_pending_backlog_edits_are_neither_committed_nor_reverted(self):
        original = self.backlog()
        backlog = Path(self.root, "BACKLOG.md")
        backlog.write_text(original + "staged\n")
        git(self.root, "add", "--", "BACKLOG.md")
        backlog.write_text(original + "unstaged\n")
        refused = self.dispatcher.tool("tools/next-work", "--done", ITEM)
        self.assertNotEqual(refused.returncode, 0)
        self.assertEqual(self.backlog(), original + "unstaged\n")
        self.assertEqual(git(self.root, "show", ":BACKLOG.md"), original + "staged\n")
        self.assertEqual(git(self.root, "show", "main:BACKLOG.md"), original)

    def assert_recorded(self, result):
        self.loop.tick()
        self.assertFalse(self.run_dir.exists())
        archived, = Path(self.dispatcher.HISTORY).glob(self.run_dir.name + ".*/result.json")
        self.assertEqual(json.loads(archived.read_text()), result)
        self.assertEqual([(e["item"], e["status"], e["reason"]) for e in self.events() if e["event"] == "item-ended"],
                         [(ITEM, "landed", result["reason"])])
        self.assertEqual(git(self.root, "show", "main:BACKLOG.md"), "# Backlog\n\n")
        self.assertEqual(git(self.root, "status", "--porcelain"), "")

    def test_plan_during_planner_inbox_rewrite_survives(self):
        pending_arrival = 1000
        new_arrival = 2000
        with patch.object(self.dispatcher.time, "time", return_value=pending_arrival):
            for request in ("first", "second", "pending"):
                self.dispatcher.add_inbox({"request": request})
        planner = Path(self.dispatcher.RUNS, self.dispatcher.PLANNER)
        write(planner / "exit", "0")
        write(planner / "out", "done")
        meta = {"flow": self.dispatcher.PLANNER, "exit_file": True, "inbox_upto": 2}
        run = {"dir": planner, "meta": meta, "result": None}
        snapshot_ready = Event()
        resume = Event()
        read = self.loop.inbox
        flock = fcntl.flock

        def pause_after_read():
            snapshot = read()
            snapshot_ready.set()
            self.assertTrue(resume.wait(HANG_LIMIT), "plan neither finished nor reached the lock")
            return snapshot

        def plan_lock(file, operation):
            # An unlocked append must finish before the rewrite. A blocked one needs the rewrite to proceed.
            try:
                flock(file, operation | fcntl.LOCK_NB)
            except BlockingIOError:
                resume.set()
                flock(file, operation)

        with ThreadPoolExecutor(max_workers=1) as pool, patch.object(self.loop, "inbox", pause_after_read):
            recording = pool.submit(self.loop.record, self.dispatcher.PLANNER, run)
            self.assertTrue(snapshot_ready.wait(HANG_LIMIT), "planner did not read the inbox")
            try:
                with patch.object(fcntl, "flock", plan_lock), patch.object(sys, "argv", ["dispatch", "plan", "new"]), \
                        patch.object(self.dispatcher.time, "time", return_value=new_arrival), redirect_stdout(io.StringIO()):
                    self.assertEqual(self.dispatcher.main(), 0)
            finally:
                resume.set()
            self.assertTrue(recording.result(timeout=HANG_LIMIT))
        self.assertEqual(self.loop.inbox(), [
            {"n": 3, "request": "pending", "arrived": pending_arrival},
            {"n": 4, "request": "new", "arrived": new_arrival},
        ])

    def test_landed_run_is_retired_on_the_tick_after_a_refusal(self):
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        self.refuse_once()
        self.loop.tick()
        failure, = self.events()
        self.assertEqual((failure["event"], failure["item"], failure["error"]), ("record-failed", ITEM, "refused once"))
        self.assertEqual(json.loads((self.run_dir / "result.json").read_text()), result)
        self.assertEqual(git(self.root, "status", "--porcelain"), "")
        self.assert_recorded(result)

    def test_landed_run_is_retired_when_inbox_cannot_be_written(self):
        result = self.flow("fix", ARGS)
        self.assertEqual(result["status"], "landed", result)
        notification = {"status": "landed"}
        result["forPlanner"] = notification
        write(self.run_dir / "result.json", json.dumps(result))
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        inbox.mkdir()
        self.loop.tick()
        self.loop.tick()

        archived, = Path(self.dispatcher.HISTORY).glob(self.run_dir.name + ".*/result.json")
        self.assertEqual(json.loads(archived.read_text()), result)
        self.assertFalse(self.run_dir.exists())
        self.assertTrue(inbox.is_dir())
        failure, ended = self.events()
        self.assertEqual((failure["event"], failure["entry"]),
                         ("inbox-add-failed", {"from": ITEM, "forPlanner": notification}))
        self.assertEqual((ended["event"], ended["status"]), ("item-ended", "landed"))

    def test_requeued_run_persists_one_failure_when_inbox_cannot_be_written(self):
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        write(self.run_dir / "result.json", json.dumps({"item": ITEM, "status": "failed",
                                                      "forPlanner": {"status": "failed"}}))
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        inbox.mkdir()
        self.loop.tick()
        self.dispatcher.Loop().tick()

        self.assertFalse(self.run_dir.exists())
        memory = json.loads(Path(self.dispatcher.path("memory.json")).read_text())
        self.assertEqual(memory["fails"], {ITEM: 1})
        self.assertIn(ITEM, memory["hold"])
        self.assertEqual([(entry["event"], entry.get("status")) for entry in self.events()],
                         [("inbox-add-failed", None), ("item-ended", "requeued")])

    def test_failed_abandon_still_pushes_and_records_the_merge(self):
        root = Path(self.root)
        (root / "harness/item").rename(root / "harness/real-item")
        write(root / "harness/item", """#!/bin/sh
if [ "$1" = abandon ]; then
    echo "worktree busy" >&2
    exit 7
fi
exec harness/real-item "$@"
""", 0o755)
        write(root / "harness/push-main", "#!/bin/sh\ngit rev-parse --short main >> .git/pushed\n", 0o755)
        git(root, "add", "--", "harness/real-item")
        git(root, "commit", "-qm", "fail cleanup", "--", "harness/item", "harness/real-item", "harness/push-main")
        result = self.flow("fix", ARGS)
        commit = git(root, "rev-parse", "--short", "main").strip()
        self.assertEqual(git(root, "show", "main:Sources/demo.txt"), "x\n")
        self.assertEqual((result["status"], result["reason"]), ("landed", commit))
        self.assertEqual((root / ".git/pushed").read_text().splitlines(), [commit])
        output = max(self.run_dir.glob(self.run_dir.name + "-*.out"), key=lambda p: int(p.stem.rsplit("-", 1)[1].removesuffix(".judge")))
        line, = output.read_text().splitlines()
        land = json.loads(line)
        self.assertEqual((land["status"], land["item"], land["commit"]), ("merged", ITEM, commit))
        self.assertEqual(land["warning"], "harness/item abandon exited 7: worktree busy")
        write(self.run_dir / "meta.json", json.dumps({"id": ITEM, "flow": "fix"}))
        self.assert_recorded(result)


class DispatcherWatchTest(Scratch):
    def setUp(self):
        super().setUp()
        self.dispatcher = self.load_script("tools/dispatch")
        self.watch = self.dispatcher.dispatch_watch
        self.now = self.watch.epoch("2026-12-14T03:40:00-08:00")
        self.phrases = (Path(self.root, "harness/dispatch-alarm-phrases.txt")
                        .read_text().splitlines()[1:])

    def row(self, stamp, event, **fields):
        return self.watch.epoch(stamp), dict(t=stamp, event=event, **fields)

    def test_origin_step_records_require_regular_files_and_exact_suffix(self):
        root = Path(self.root)
        run = root / "live"
        run.mkdir()
        history = root / "history"
        runs = {"active": {"dir": str(run), "alive": True}}
        answer = {"observations": [{"source": "landing", "area": ITEM,
                                    "time_ns": int(self.now) * 10**9}]}
        content = json.dumps(answer)
        write(run / ".hidden.origin.json", content)
        write(run / "step.origin.JSON", content)

        def alarms():
            return self.watch.unrecorded_varying(root, history, runs, self.now - 1)

        self.assertEqual(alarms(), {})
        step = run / "step.origin.json"
        for create in (lambda: step.symlink_to(".hidden.origin.json"),
                       lambda: os.mkfifo(step), step.mkdir):
            with self.subTest(entry=create):
                create()
                with self.assertRaisesRegex((OSError, ValueError), "step\\.origin\\.json"):
                    alarms()
                if step.is_dir():
                    step.rmdir()
                else:
                    step.unlink()
        write(step, content)
        alarm, = alarms().values()
        self.assertEqual(alarm["evidence"], {"step": str(step), "observation": answer["observations"][0]})

    def collect(self, **overrides):
        work = dict(listed=[], stuck=[], runnable=[], backlog_hash="backlog-under-test")
        args = dict(now=self.now, events=[], changes=[], nightlies=[], status=None, timings=[],
                    work=work, load={}, results=[], phrases=self.phrases, starved=False)
        return self.watch.detect(**(args | overrides))

    def assert_report(self, alarms, key, evidence):
        self.assertEqual(list(alarms), [key])
        alarm = alarms[key]
        for name, value in evidence.items():
            self.assertEqual(alarm["evidence"][name], value)
        self.assertEqual(self.collect(), {})
        self.dispatcher.Loop().publish_alarms(alarms, [])
        self.dispatcher.Loop().publish_alarms(alarms, [])
        row, = self.events()
        self.assertEqual((row["event"], row["alarm"]), ("dispatcher-alarm", alarm))
        request, = self.dispatcher.Loop().inbox()
        self.assertEqual(request["source"], "dispatcher-alarm")
        self.assertEqual(request["alarm_id"], row["alarm_id"])
        self.assertEqual(json.loads(request["request"].split(": ", 1)[1]), row)
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertEqual(json.loads(status.stdout)["alarms"], [alarm])
        self.assertEqual(json.loads(status.stdout)["held"], {})

    def test_main_test_failure_burst_alarms_once_per_blocked_result(self):
        command = "python3 harness/tests/test_dispatch.py"
        other = "python3 harness/tests/test_long_run.py"
        d = self.dispatcher
        loop = d.Loop()
        work = d.next_work()
        loop.watch({}, work, False)
        for count in (1, 2, 5, 6):
            units = [[command, f"test_case_{index}"] for index in range(count)]
            if count == 5:
                units += [[other, "test_case_0"], [other, "test_case_1"]]
            run = dict(meta=dict(id=ITEM, run_id=f"run-{count}"),
                       result=dict(item=ITEM, status="blocked", reason="check also failed on main",
                                   forPlanner={"failures": {"main": units, "varying": []}}))
            self.assertTrue(loop.record(ITEM.replace("/", "_"), run))
            loop.watch({}, work, False)
            alarms = [row["alarm"] for row in self.events() if row["event"] == "dispatcher-alarm"]
            if count <= 5:
                self.assertEqual(alarms, [])
            else:
                alarm, = alarms
                self.assertEqual((alarm["kind"], alarm["subject"]), ("main-test-failure-burst", "run-6"))
                self.assertEqual(alarm["evidence"]["commands"], {command: 6})
        d.Loop().watch({}, work, False)
        self.assertEqual(len([row for row in self.events() if row["event"] == "dispatcher-alarm"]), 1)

    def december_14_records(self):
        # Journal rows and first-parent Git observations with backlog citations paraphrased.
        fixtures = Path(HARNESS, "tests", "fixtures")
        records = json.loads((fixtures / "dispatch-watch-2026-12-14.git.json").read_text())
        events = self.watch.EventReader().read(fixtures / "dispatch-watch-2026-12-14.jsonl", 0)
        return records, events

    def read_recorded_git(self, patch_text, nightly_log="", status_log=""):
        # Substitute Git stdout only. The live reader still parses all three logs.
        with patch.object(self.watch, "git", side_effect=[patch_text, nightly_log, status_log]) as git_log:
            records = self.watch.git_records(self.root, "main", self.now - self.watch.LOOKBACK)
        self.assertEqual(git_log.call_count, 3)
        return records

    def test_december_14_repair_queue_replay(self):
        records, events = self.december_14_records()
        changes, _, _ = self.read_recorded_git(records["repair_patch"])
        item = "Foundation/ThreadingQuarantined"
        key = "repeated-item:" + item
        rows = [(timestamp, row) for timestamp, row in events if row.get("item") == item]
        close, requeue = [next(row for row in changes if row["commit"].startswith(sha))
                          for sha in ("ed02cb7fa", "3dfddfc6b")]
        self.assertEqual((close["closed"], close["queued"]), ([item], []))
        self.assertEqual((requeue["closed"], requeue["queued"]), ([], [item]))
        ticks = sorted({timestamp for timestamp, _ in rows} | {row["at"] for row in changes})
        for now in ticks:
            at_tick = self.collect(now=now, events=[entry for entry in rows if entry[0] <= now],
                                   changes=[row for row in changes if row["at"] <= now])
            incident = {key: at_tick[key]} if key in at_tick else {}
            self.assertEqual(bool(incident), now >= requeue["at"])
            self.dispatcher.Loop().publish_alarms(incident, [])
        alarm_event, = self.events()
        evidence = alarm_event["alarm"]["evidence"]
        self.assertEqual(evidence["close_and_requeue"], [close, requeue])
        self.assertEqual(evidence["landed"], [rows[1][1]])
        self.assertEqual(evidence["started"], [rows[0][1]])
        request, = self.dispatcher.Loop().inbox()
        self.assertEqual(request["alarm_id"], alarm_event["alarm_id"])
        standing = self.dispatcher.Loop().memory["alarms"][key]["evidence"]
        self.assertEqual(standing["landed"], [row for _, row in rows if row["event"] == "item-ended"])
        self.assertEqual(standing["started"], [row for _, row in rows if row["event"] == "item-started"])
        self.assertEqual([row["reason"] for row in standing["landed"]],
                         ["c045a546d", "4bceaddd0", "fe0352815", "fc912c1d3"])
        self.assertEqual(len(standing["started"]), 4)
        self.assertEqual([row["commit"][:9] for row in standing["backlog_closes"]],
                         ["ed02cb7fa", "6a9bf5356", "ea3a70d0a", "9a585ec1b"])

    def test_three_planner_queues_and_landings_are_quiet(self):
        changes = []
        events = []
        for attempt in range(3):
            queued = int(self.now) + attempt * 60
            patch_text = (f"\x1equeue{attempt} {queued} [M4][backlog] Queue demo\n+{LINE}\n"
                          f"\x1eclose{attempt} {queued + 20} [M4][backlog] Close {ITEM}\n-{LINE}\n")
            records, _, _ = self.read_recorded_git(patch_text)
            changes.extend(records)
            stamp = datetime.fromtimestamp(queued + 10, timezone.utc).isoformat()
            events.append(self.row(stamp, "item-ended", item=ITEM, status="landed"))
            self.assertEqual(self.collect(now=queued + 20, events=events, changes=changes), {})
        self.assert_report(self.collect(now=queued + 20, events=events,
                                        changes=[row for row in changes if row["commit"] != "queue2"]),
                           "repeated-item:" + ITEM,
                           {"landed": [row for _, row in events], "close_and_requeue": None})

    def test_december_14_nightly_replay(self):
        records, events = self.december_14_records()
        backlog, commits, new_status = self.read_recorded_git(
            records["nightly_patch"], records["nightly_log"], records["new_status_log"])
        _, _, old_status = self.read_recorded_git("", status_log=records["old_status_log"])
        commit, = commits
        self.assertEqual(commit, dict(commit="029afea15eb282f412ec4f4e8d122468fc7368b9",
                                      at=1797242764, date="2026-12-14"))
        self.assertEqual(new_status, {key: commit[key] for key in ("at", "commit")})
        rows = [(timestamp, row) for timestamp, row in events if row["event"].startswith("nightly-")]
        start, failed, retried, recovered = rows
        key = "nightly-uncommitted:nightly"
        for count, (now, _) in enumerate(rows, 1):
            nightlies = [record for record in commits if record["at"] <= now]
            status = new_status if nightlies else old_status
            changes = [row for row in backlog if row["at"] <= now]
            alarms = self.collect(now=now, events=rows[:count], changes=changes, nightlies=nightlies, status=status)
            self.assertEqual(list(alarms), [key] if count in (2, 3) else [])
            self.dispatcher.Loop().publish_alarms(alarms, [])
        alarm_event, = self.events()
        concurrent = [row for row in backlog if start[0] <= row["at"] <= failed[0]]
        self.assertTrue(concurrent)
        self.assertEqual(alarm_event["alarm"]["evidence"],
                         dict(attempts=[dict(start=start[1], end=failed[1], backlog_changes=concurrent)],
                              last_status=old_status))
        request, = self.dispatcher.Loop().inbox()
        self.assertEqual(request["alarm_id"], alarm_event["alarm_id"])
        self.assertEqual(self.dispatcher.Loop().memory["alarms"], {})
        self.assertLess(retried[0], commit["at"])
        self.assertLess(commit["at"], recovered[0])

    def test_git_records_reads_closures_and_nightly_subject_from_main(self):
        stamp = datetime.fromtimestamp(self.now, timezone.utc).isoformat()

        def commit(subject, *paths):
            git(self.root, "add", "--", *paths)
            with patch.dict(os.environ, GIT_AUTHOR_DATE=stamp, GIT_COMMITTER_DATE=stamp):
                git(self.root, "commit", "-qm", subject, "--", *paths)
            return git(self.root, "rev-parse", "HEAD").strip()

        backlog = Path(self.root, "BACKLOG.md")
        deleted = "- [ ] fix Demo/Deleted -- remove this line"
        backlog.write_text(f"# Backlog\n{LINE}\n{deleted}")
        commit("seed queue without a final newline", "BACKLOG.md")
        backlog.write_text(f"# Backlog\n{LINE}")
        deletion = commit("[M4][backlog] Close Demo/Deleted", "BACKLOG.md")
        backlog.write_text(f"# Backlog\n{LINE.replace('[ ]', '[x]', 1)}")
        checked = commit("[M4][backlog] Check off the demo", "BACKLOG.md")
        backlog.write_text(f"# Backlog\n{LINE}")
        requeued = commit("[M4][backlog] Re-queue the demo", "BACKLOG.md")

        status_path = "conformance/STATUS.json"
        write(Path(self.root, status_path), "{}\n")
        nightly = commit("[M4][nightly] Record the full run of 2026-12-14", status_path)
        write(Path(self.root, "notes"), "retry\n")
        commit("[M4][nightly] Record the full run of 2026-12-14 (retry pending)", "notes")

        changes, nightlies, status = self.watch.git_records(self.root, "main", self.now - self.watch.LOOKBACK)
        self.assertEqual([(row["commit"], row["closed"], row["queued"]) for row in changes[-3:]],
                         [(deletion, ["Demo/Deleted"], []), (checked, [ITEM], []), (requeued, [], [ITEM])])
        self.assertEqual(status, dict(commit=nightly, at=int(self.now)))
        self.assertEqual(nightlies, [dict(status, date="2026-12-14")])

    def test_status_stays_quiet_without_due_work_and_during_normal_nightly(self):
        period = self.watch.NIGHTLY_PERIOD
        record = dict(at=self.now, commit="previous-status")
        became_due = self.now + 2 * period
        recorded = became_due + 20 * 60
        stamp = datetime.fromtimestamp(became_due, timezone.utc).isoformat()
        start = self.row(stamp, "nightly-started", date=stamp[:10])
        end = self.row(datetime.fromtimestamp(recorded, timezone.utc).isoformat(), "nightly-ended",
                       result={"status": "clean"})
        new_record = dict(at=recorded, commit="new-status")
        nightly_commit = dict(new_record, date=stamp[:10])
        loop = self.dispatcher.Loop()
        for now, due, status, events, commits in [
            (self.now, False, record, [], []),
            (self.now + period + 1, False, record, [], []),
            (became_due, True, record, [start], []),
            (recorded - 1, True, record, [start], []),
            (recorded, False, new_record, [start, end], [nightly_commit]),
        ]:
            loop.nightly_due_check = "unchecked"
            with self.subTest(now=now), patch.object(self.dispatcher, "tool") as tool:
                tool.return_value = subprocess.CompletedProcess([], 0, "due\n" if due else "not due\n", "")
                since, known = loop.nightly_due_since(now, status)
                self.assertEqual(loop.nightly_due({}), due)
                tool.assert_called_once_with("tools/nightly", "--due")
                self.assertTrue(known)
                self.assertEqual(self.collect(now=now, status=status, nightly_due_since=since,
                                              events=events, nightlies=commits), {})
        self.assertNotIn("nightly_due", loop.memory)

    def test_stale_status_requires_a_full_period_after_nightly_became_due(self):
        period = self.watch.NIGHTLY_PERIOD
        status = dict(at=self.now - 3 * period, commit="status-commit")
        loop = self.dispatcher.Loop()
        with patch.object(loop, "check_nightly_due", return_value=True):
            since, _ = loop.nightly_due_since(self.now, status)
            loop.save()
        loop = self.dispatcher.Loop()
        with patch.object(loop, "check_nightly_due", return_value=True):
            restored, _ = loop.nightly_due_since(self.now + period, status)
        self.assertEqual(restored, since)
        self.assertEqual(self.collect(now=self.now + period, status=status, nightly_due_since=restored), {})
        self.assert_report(self.collect(now=self.now + period + 1, status=status, nightly_due_since=restored),
                           "nightly-status-stale:STATUS.json",
                           {"record": status, "period": period, "due_since": self.now, "due_for": period + 1})
        updated = dict(at=self.now + period + 2, commit="updated-status")
        with patch.object(loop, "check_nightly_due", return_value=None):
            self.assertEqual(loop.nightly_due_since(updated["at"], updated), (None, True))
        self.assertNotIn("nightly_due", loop.memory)

    def test_watch_raises_stale_status_after_start_with_an_older_record(self):
        period = self.watch.NIGHTLY_PERIOD
        status = dict(at=self.now - 3 * period, commit="status-commit")
        work = {"listed": [], "stuck": []}
        dispatch = self.dispatcher
        with patch.object(dispatch.time, "time", return_value=self.now):
            dispatch.event("dispatcher-started")
        with patch.object(self.watch, "git_records", return_value=([], [], status)), \
                patch.object(dispatch.Loop, "check_nightly_due", return_value=True):
            for elapsed in (0, period, period + 1, period + 2):
                with patch.object(dispatch.time, "time", return_value=self.now + elapsed):
                    loop = dispatch.Loop()
                    loop.watch({}, work, False)
                    self.assertEqual(loop.memory["alarm_starts"]["nightly-status-stale"], self.now)
                    self.assertEqual(len(loop.inbox()), int(elapsed > period))
        row, = [row for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(row["alarm"]["kind"], "nightly-status-stale")
        self.assertEqual(row["alarm"]["evidence"]["record"], status)
        self.assertEqual(list(self.watch.evidence_times(row["alarm"], {})), [self.now + period])

    def test_shared_reason_counts_distinct_stuck_and_blocked_items(self):
        line = "- [!] fix A/One -- repair -- stuck: checkout unavailable"
        row = self.row("2026-12-14T03:00:00-08:00", "item-ended", item="B/Two",
                       status="blocked", reason="Checkout  unavailable")
        work = dict(stuck=[], listed=["A/One", "B/Two"])
        self.assertEqual(self.collect(work=work, events=[row, row]), {})
        work["stuck"] = [line]
        self.assert_report(self.collect(work=work, events=[row]), "shared-reason:checkout unavailable",
                           {"items": [row[1], dict(item="A/One", status="stuck",
                                                  reason="checkout unavailable", line=line)]})

    def test_repeated_stuck_item_alarms_on_third_end_within_a_day(self):
        item = "A/One"
        first, second, third = [
            self.row(f"2026-12-14T03:{minute}:00-08:00", "item-ended",
                     item=item, status="stuck", run_id=f"run-{minute}", reason=f"reason {minute}")
            for minute in ("00", "10", "20")
        ]
        self.assertEqual(self.collect(events=[first, second]), {})
        self.assertEqual(self.collect(events=[first, second, second]), {})
        for changes in (dict(item="B/Two"), dict(status="blocked")):
            self.assertEqual(self.collect(events=[first, second, (third[0], third[1] | changes)]), {})
        self.assertEqual(self.collect(now=first[0] + self.watch.NIGHTLY_PERIOD,
                                      events=[first, second, third]), {})
        alarms = self.collect(events=[first, second, third])
        key = "repeated-stuck-item:" + item
        self.assertEqual(list(self.watch.evidence_times(alarms[key], {})),
                         [first[0], second[0], third[0]])
        self.assert_report(alarms, key, {"items": [first[1], second[1], third[1]]})

    def test_watch_uses_new_stuck_ends_and_ignores_items_that_landed(self):
        journal = Path(self.dispatcher.DISPATCH, "events.jsonl")
        work = {"listed": [], "stuck": []}
        watch = self.dispatcher.Loop()
        ends = [
            self.row(f"2026-12-14T03:{minute}:00-08:00", "item-ended",
                     item=item, status="stuck", run_id=f"{item}-{minute}")
            for item in ("A/One", "B/Two") for minute in ("00", "10", "20", "41")
        ]
        history = [row for at, row in ends if at < self.now]

        def snapshot(now, rows, watcher):
            with journal.open("a") as stream:
                for row in rows:
                    stream.write(json.dumps(row) + "\n")
            with patch.object(self.dispatcher.time, "time", return_value=now):
                watcher.watch({}, work, False)

        journal.parent.mkdir(parents=True, exist_ok=True)
        snapshot(self.now, history, watch)
        self.assertEqual(watch.inbox(), [])
        self.assertEqual(watch.memory["alarms"], {})
        self.assertEqual(watch.memory["alarm_starts"]["repeated-stuck-item"], self.now)

        _, landed = self.row("2026-12-14T03:42:00-08:00", "item-ended", item="B/Two", status="landed")
        watch = self.dispatcher.Loop()
        snapshot(self.now + 120, [ends[3][1], ends[7][1], landed], watch)
        alarm, = [row for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(alarm["alarm"]["subject"], "A/One")
        self.assertEqual(alarm["alarm"]["evidence"]["items"], [row for _, row in ends[:4]])
        snapshot(self.now + 121, [], watch)
        request, = watch.inbox()
        self.assertEqual(request["alarm_id"], alarm["alarm_id"])

        _, fifth = self.row("2026-12-14T03:43:00-08:00", "item-ended",
                            item="A/One", status="stuck", run_id="A/One-43")
        snapshot(self.now + 180, [fifth], watch)
        alarms = [row for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(len(alarms), 2)
        self.assertEqual(alarms[1]["alarm"]["evidence"]["items"][-1], fifth)
        self.assertEqual([request["alarm_id"] for request in watch.inbox()],
                         [row["alarm_id"] for row in alarms])

    def test_watch_suppresses_one_batch_before_replacement_and_clears_old_alarms(self):
        loop = self.dispatcher.Loop()
        kind = "monitor-hook-rejection"
        events = [self.row("2026-12-14T03:20:00-08:00", kind, rejection_id=key, tool="Bash")
                  for key in ("one", "two")]
        alarms = {f"{kind}:{row['rejection_id']}": dict(kind=kind, subject=row["rejection_id"],
                                                      evidence={"t": row["t"]}) for _, row in events}
        # Begin after a replacement with a kind that was already running.
        events.append(self.row("2026-12-14T03:30:00-08:00", "dispatcher-replacing"))
        starts = {kind: events[0][0] - 1}
        loop.publish_alarms(alarms, events, now=self.now, starts=starts)
        loop.publish_alarms(alarms, events, now=self.now + 1)
        row, = self.events()
        self.assertEqual((row["event"], row["kind"], row["count"]),
                         ("dispatcher-alarm-batch-suppressed", kind, 2))
        self.assertEqual(loop.inbox(), [])
        self.assertEqual(loop.memory["alarms"], alarms)
        loop.publish_alarms(alarms, events, now=self.now + 2, starts={kind: self.now})
        self.assertEqual(loop.memory["alarms"], {})
        self.assertEqual(loop.inbox(), [])
        self.assertEqual(self.events(), [row])

    def test_phrase_alarm_uses_the_configured_phrase_and_reason(self):
        row = self.row("2026-12-14T03:00:00-08:00", "item-ended", item="A/One",
                       status="blocked", reason="OSError: [Errno 28] No space left")
        work = dict(stuck=[], listed=["A/One"])
        self.assertEqual(self.collect(work=work, events=[(row[0], row[1] | {"status": "landed"})]), {})
        self.assert_report(self.collect(work=work, events=[row]), "reason-phrase:Errno", {"items": [row[1]]})

    def test_hook_refusal_phrases_raise_alarms_for_stuck_items(self):
        for phrase in ("pre-tool hook", "REJECTED by .claude/hooks"):
            with self.subTest(phrase=phrase):
                reason = "Command failed: %s refused the search" % phrase
                line = "- [!] fix A/One -- repair -- stuck: " + reason
                alarms = self.collect(work=dict(stuck=[line], listed=["A/One"]))
                self.assertEqual(list(alarms), ["reason-phrase:" + phrase])
                alarm = alarms["reason-phrase:" + phrase]
                self.assertEqual((alarm["kind"], alarm["subject"]), ("reason-phrase", phrase))
                self.assertEqual(alarm["evidence"]["items"], [
                    dict(item="A/One", status="stuck", reason=reason, line=line)])

    def test_starvation_compares_cpu_to_recent_starts(self):
        start = self.row("2026-12-14T03:00:00-08:00", "item-started", item="A/One",
                         load=dict(room=True, cpu_busy=40))
        work = dict(stuck=[], listed=[], runnable=[], backlog_hash="queue-commit")
        data = dict(events=[start], work=work, results=[dict(n=23)], starved=True)
        self.assertEqual(self.collect(load=dict(room=True, cpu_busy=60), **data), {})
        load = dict(room=True, cpu_busy=20)
        self.assertEqual(self.collect(load=load, **(data | {"results": []})), {})
        self.assert_report(self.collect(load=load, **data), "starvation:queue",
                           {"load": load, "results": [23], "starts": [start[1]]})

    def timings(self, kind, duration):
        outcome = "check-completed" if kind == "Land" else "0"
        short = [dict(kind=kind, run=f"history/older{i}", attempt=f"older{i}", start=0,
                      end=4, done=True, outcome=outcome, seconds=4, peers=1) for i in range(5)]
        busy = [row | dict(run=f"history/busy{i}", attempt=f"busy{i}", end=15, seconds=15, peers=7)
                for i, row in enumerate(short)]
        current = dict(kind=kind, run="runs/current", attempt="current", start=30,
                       end=30 + duration, done=False, outcome=None, seconds=duration, peers=1)
        return short, busy, current

    def test_slow_land_uses_five_timings_at_nearest_load(self):
        short, busy, current = self.timings("Land", 12)
        refused = [row | dict(outcome="early", seconds=1, end=1) for row in short]
        self.assertEqual(self.collect(timings=refused + [current]), {})
        self.assertEqual(self.collect(timings=short[1:] + busy + [current]), {})
        self.assertEqual(self.collect(timings=short + busy + [current | dict(seconds=11, end=41)]), {})
        self.assert_report(self.collect(timings=short + busy + [current]), "slow-Land:current",
                           {"interval": current, "comparable": short, "typical_seconds": 4})

    def test_slow_alarms_use_longest_comparable_duration(self):
        for kind in ("Land", "failure-origin"):
            short, busy, current = self.timings(kind, 1467)
            baseline = [row | dict(seconds=seconds, end=seconds)
                        for row, seconds in zip(short, (408, 410, 450, 480, 2984))]
            busy = [row | dict(seconds=10000, end=10000) for row in busy]
            start = 11000
            for done in (False, True):
                for duration in (1467, 8951, 8952, 9000):
                    with self.subTest(kind=kind, done=done, duration=duration):
                        interval = current | dict(start=start, end=start + duration, seconds=duration,
                                                  done=done, outcome=short[0]["outcome"] if done else None)
                        alarms = self.collect(timings=baseline + busy + [interval])
                        if duration < 8952:
                            self.assertEqual(alarms, {})
                        else:
                            key = "slow-" + kind + ":current"
                            self.assertEqual(list(alarms), [key])
                            evidence = alarms[key]["evidence"]
                            self.assertEqual(evidence["comparable"], baseline)
                            self.assertEqual(evidence["interval"], interval)
                            self.assertEqual(evidence["typical_seconds"], 2984)
                            self.assertEqual(list(self.watch.evidence_times(alarms[key], {})), [start + 8952])

    def test_watch_raises_an_interval_that_becomes_slow_after_start(self):
        short, _, interval = self.timings("Land", 12)
        # The interval begins at 30 and reaches three times the usual four seconds at 42.
        dispatch = self.dispatcher
        work = {"listed": [], "stuck": []}
        with patch.object(dispatch.time, "time", return_value=41):
            dispatch.event("dispatcher-started")
        with patch.object(self.watch, "git_records", return_value=([], [], None)):
            for now in (41, 42, 43):
                active = interval | dict(end=now, seconds=now - interval["start"])
                with patch.object(dispatch.time, "time", return_value=now), \
                        patch.object(self.watch, "timing_records", return_value=short + [active]):
                    loop = dispatch.Loop()
                    loop.watch({}, work, False)
                    self.assertEqual(loop.memory["alarm_starts"]["slow-Land"], 41)
                    self.assertEqual(len(loop.inbox()), int(now >= 42))
        row, = [row for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(row["alarm"]["kind"], "slow-Land")
        self.assertEqual(list(self.watch.evidence_times(row["alarm"], {})), [42])

    def test_slow_attempt_delivered_once_across_a_gap_and_completion(self):
        short, _, current = self.timings("Land", 12)
        key = "slow-Land:current"
        first = self.collect(timings=short + [current])
        quiet = self.collect(timings=short[1:] + [current])
        completed = current | dict(done=True, outcome="check-completed", end=60, seconds=30)
        longer_baseline = [row | dict(end=5, seconds=5) for row in short]
        returned = self.collect(timings=longer_baseline + [completed])
        self.assertEqual([list(alarms) for alarms in (first, quiet, returned)], [[key], [], [key]])
        for now, alarms in zip((42, 45, 60), (first, quiet, returned)):
            self.dispatcher.Loop().publish_alarms(alarms, [], now=now)
        row, = self.events()
        request, = self.dispatcher.Loop().inbox()
        self.assertEqual(row["alarm"], first[key])
        self.assertEqual(request["alarm_id"], row["alarm_id"])
        self.assertEqual(self.dispatcher.Loop().memory["alarms"], returned)

    def test_repeated_item_delivered_again_after_a_new_close_and_requeue(self):
        first = [dict(at=100, commit="close1", closed=[ITEM], queued=[], planner=False),
                 dict(at=110, commit="queue1", closed=[], queued=[ITEM], planner=False)]
        second = [dict(first[0], at=200, commit="close2"), dict(first[1], at=210, commit="queue2")]
        key = "repeated-item:" + ITEM
        for now, changes, expected in ((111, first, [key]), (112, [], []), (113, first, [key]),
                                       (201, second[:1], []), (211, first + second, [key])):
            alarms = self.collect(now=now, changes=changes)
            self.assertEqual(list(alarms), expected)
            self.dispatcher.Loop().publish_alarms(alarms, [], now=now)
        rows = self.events()
        self.assertEqual([row["alarm"]["evidence"]["close_and_requeue"] for row in rows], [first, second])
        self.assertEqual([request["alarm_id"] for request in self.dispatcher.Loop().inbox()],
                         [row["alarm_id"] for row in rows])

    def test_delivery_memory_expires_after_the_lookback(self):
        row = self.row("2026-12-14T03:00:00-08:00", "item-ended", item=ITEM,
                       status="blocked", reason="Errno 28")
        alarms = self.collect(events=[row], work=dict(listed=[ITEM], stuck=[]))
        key, = alarms
        loop = self.dispatcher.Loop()
        loop.publish_alarms(alarms, [], now=self.now)
        boundary = self.now + self.watch.LOOKBACK
        loop.publish_alarms({}, [], now=boundary)
        self.assertEqual(self.dispatcher.Loop().memory["alarm_delivered"], {key: self.now})
        loop.publish_alarms({}, [], now=boundary + 1)
        self.assertEqual(self.dispatcher.Loop().memory["alarm_delivered"], {})

    def test_slow_failure_origin_uses_its_own_run_samples(self):
        short, busy, current = self.timings("failure-origin", 13)
        lands, _, _ = self.timings("Land", 4)
        self.assertEqual(self.collect(timings=lands + [current]), {})
        self.assertEqual(self.collect(timings=[row | dict(outcome="1") for row in short] + [current]), {})
        self.assert_report(self.collect(timings=short + busy + lands + [current]), "slow-failure-origin:current",
                           {"interval": current, "comparable": short, "typical_seconds": 4})

    def test_land_reusing_a_failed_reviewed_patch_raises_an_alarm(self):
        run = Path(self.root, "harness/state/runs", "A_One")
        patch_id = "a" * 40

        def report(second, exit_code, suffix):
            messages = [
                "phase Review", f"completed phase Review goal {'1' * 64} patch-id {patch_id}",
                "phase Land", f"shell end 1s exit {exit_code} [.] harness/land A/One{suffix}",
                "phase Work", "phase Review", f"completed phase Review goal {'1' * 64} patch-id {second}",
                "phase Land",
            ]
            write(run / "log", "".join(
                f"{datetime.fromtimestamp(self.now + index, timezone.utc).isoformat()} {message}\n"
                for index, message in enumerate(messages)))
            return self.collect(timings=list(self.watch.timing_records(
                run.parent / "history", {"one": {"dir": run, "alive": True}}, self.now + 8, 0, {}, {})))

        for suffix in ("", " --command 'run app'"):
            with self.subTest(suffix=suffix):
                self.assertEqual(report("b" * 40, 1, suffix), {})
                self.assertEqual(report(patch_id, 0, suffix), {})
                self.assert_report(report(patch_id, 1, suffix), f"repeated-landing-patch:A_One@{self.now + 7}",
                                   dict(run=str(run), patch_id=patch_id, at=self.now + 7, failed_at=self.now + 3))

    def phase_alarms(self, messages, *, live=True):
        run = Path(self.root, "harness/state/runs", "A_One")
        write(run / "log", "".join(
            f"{datetime.fromtimestamp(self.now + index, timezone.utc).isoformat()} {message}\n"
            for index, message in enumerate(messages)))
        return self.collect(timings=list(self.watch.timing_records(
            run.parent / "history", {"one": {"dir": run, "alive": live}}, self.now + len(messages), 0, {}, {})))

    def test_live_run_alarms_distinguish_churn_progress_and_waiting(self):
        run = Path(self.dispatcher.RUNS, "A_One")
        history = Path(self.dispatcher.HISTORY)
        first = self.now - 7400
        found = {"A_One": {"dir": run, "alive": True}}
        cache = {}

        def write_log(path, records):
            write(path / "log", "".join(
                f"{datetime.fromtimestamp(at, timezone.utc).isoformat()} {message}\n"
                for at, message in records))

        for index in range(5):
            at = first - 200 + index * 4
            write_log(history / f"A_Peer.{index}", [
                (at, 'run area {"kind":"area"}'), (at + 1, "agent implementer start"),
                (at + 2, "agent reviewer start"), (at + 3, "result landed"),
            ])

        def replay(mode):
            records = [(first, 'run area {"kind":"area"}')]
            phases = ("Review", "Spec and probes", "Oracle", "Work")
            for round_index in range(20):
                patch_id = f"{round_index if mode == 'progress' else 0:040x}"
                # Vary the tip even on the unchanged patch, as with oracle commits.
                tip = f"{round_index + 1:040x}"
                for step, phase in enumerate(phases):
                    at = first + round_index * 370 + step * 80
                    if mode == "single-step" and (round_index or step):
                        break
                    if mode == "oracle-wait" and round_index == 19 and step == 3:
                        break
                    records.extend([(at, f"entered phase {phase} patch-id {patch_id} tip {tip}"),
                                    (at, f"phase {phase}")])
                    if phase != "Oracle":
                        records.append((at + 1, "agent implementer start"))
            if mode == "work-oracle-request":
                records.append((self.now - 1, "shell start [.] harness/oracle-request --area A/One"))
            write_log(run, records)

        def alarms(now):
            timings = list(self.watch.timing_records(history, found, now, now - self.watch.LOOKBACK, cache, {}))
            return self.collect(timings=timings)

        for mode in ("progress", "single-step", "oracle-wait", "work-oracle-request"):
            with self.subTest(mode=mode):
                replay(mode)
                self.assertEqual(alarms(self.now), {})
        replay("churn")
        report = alarms(self.now)
        self.assertEqual(set(report), {
            f"live-run-unchanged-patch:A_One@{first}", f"live-run-agent-starts:A_One@{first}"})
        self.assertEqual(report[f"live-run-agent-starts:A_One@{first}"]["evidence"]["agent_starts_since_patch"], 60)
        self.dispatcher.Loop().publish_alarms(report, [], now=self.now, live_slugs=found)
        self.dispatcher.Loop().publish_alarms({}, [], now=self.now + 1, live_slugs=found)
        self.dispatcher.Loop().publish_alarms(alarms(self.now + 20), [], now=self.now + 20, live_slugs=found)
        delivered = [row["alarm"]["kind"] for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertCountEqual(delivered, ["live-run-unchanged-patch", "live-run-agent-starts"])

    def test_third_completion_of_the_same_phase_and_patch_alarms_for_live_runs(self):
        patch_id = "a" * 40
        completion = f"completed phase Work goal {'1' * 64} patch-id {patch_id}"
        cycle = ["phase Work", completion]
        self.assertEqual(self.phase_alarms(cycle * 2), {})
        self.assertEqual(self.phase_alarms(cycle * 3, live=False), {})
        self.assertEqual(self.phase_alarms(cycle * 2 + ["phase Work", completion[:-40] + "b" * 40]), {})
        self.assert_report(self.phase_alarms(cycle * 4), f"repeated-phase-completion:A_One@{self.now + 5}",
                           dict(patch_id=patch_id, phase="Work", at=self.now + 5))

    def test_third_return_to_an_earlier_phase_on_one_patch_alarms(self):
        patch_id = "a" * 40
        cycle = [f"entered phase Review patch-id {patch_id}", "phase Review",
                 f"entered phase Work patch-id {patch_id}", "phase Work"]
        self.assertEqual(self.phase_alarms(cycle * 2), {})
        self.assertEqual(self.phase_alarms(cycle * 3, live=False), {})
        self.assertEqual(self.phase_alarms(cycle * 2 + [line.replace(patch_id, "b" * 40) for line in cycle]), {})
        self.assert_report(self.phase_alarms(cycle * 4), f"repeated-phase-return:A_One@{self.now + 11}",
                           dict(patch_id=patch_id, phase="Work", previous_phase="Review", at=self.now + 11))

    def watch_phase(self, phase, tip, patch="a" * 40):
        return [f"entered phase {phase} patch-id {patch} tip {tip}", f"phase {phase}"]

    def test_findings_rounds_with_long_work_and_oracle_commits_do_not_alarm(self):
        for progress in ("long agent step", "commits", "both"):
            with self.subTest(progress=progress):
                tip = "1" * 40
                messages = self.watch_phase("Review", tip)
                for turn in range(5):
                    messages += self.watch_phase("Work", tip)
                    duration = 600 if progress != "commits" else 3
                    messages += ["agent nashi-implementer start",
                                 f"agent nashi-implementer end {duration}s ok"]
                    messages += self.watch_phase("Spec and probes", tip)
                    messages += ["agent nashi-probe-author start", "agent nashi-probe-author end 2s ok"]
                    if progress != "long agent step":
                        tip = f"{turn + 10:040x}"
                    messages += self.watch_phase("Oracle", tip)
                    messages += ["shell end 150s exit 0 [.] harness/oracle-request --area A/One",
                                 "shell end 1s exit 0 [.] ../../harness/commit-goldens 4 A/One"]
                    if progress != "long agent step":
                        tip = f"{turn + 20:040x}"
                    messages += self.watch_phase("Review", tip)
                self.assertEqual(self.phase_alarms(messages), {})

    def test_third_return_that_completes_work_with_new_commit_does_not_alarm(self):
        tip, new_tip = "1" * 40, "2" * 40
        review = self.watch_phase("Review", tip)
        work = self.watch_phase("Work", tip)
        short_step = ["agent nashi-implementer start", "agent nashi-implementer end 3s ok"]
        messages = (review + work + short_step) * 3
        self.assertEqual(self.phase_alarms(messages), {})
        new_patch = "b" * 40
        messages += [f"completed phase Work goal {'1' * 64} patch-id {new_patch}"]
        messages += self.watch_phase("Review", new_tip, new_patch)
        self.assertEqual(self.phase_alarms(messages), {})

    def test_short_steps_on_unchanged_tip_alarm_once(self):
        tip, patch = "1" * 40, "a" * 40
        review = self.watch_phase("Review", tip, "b" * 40)
        work = self.watch_phase("Work", tip, patch)
        cycle = review + ["agent nashi-reviewer start", "agent nashi-reviewer end 2s ok"] + work + [
            "agent nashi-implementer start", "agent nashi-implementer end 3s ok"]
        at = self.now + 2 * len(cycle) + len(review) + 3
        self.assert_report(self.phase_alarms(cycle * 5), f"repeated-phase-return:A_One@{at}",
                           dict(tip=tip, patch_id=patch, phase="Work", previous_phase="Review", at=at))

    def test_failed_goldens_checks_do_not_count_flow_returns_to_probe_author(self):
        tip = "1" * 40
        cycle = self.watch_phase("Work", tip) + [
            "shell end 1s exit 1 [.] tools/conform --goldens",
            "shell end 1s exit 0 [.] ../../harness/repair-sources"]
        cycle += self.watch_phase("Spec and probes", tip)
        cycle += ["agent nashi-probe-author start", "agent nashi-probe-author end 2s ok"]
        self.assertEqual(self.phase_alarms(cycle * 5), {})

    def test_malformed_phase_patch_records_fail_the_timing_read(self):
        for message in ("entered phase Review patch-id bad",
                        f"completed phase Work goal {'1' * 64} patch-id bad"):
            with self.subTest(message=message), self.assertRaisesRegex(ValueError, "malformed phase record"):
                self.phase_alarms([message])

    def test_full_land_compares_with_full_lands_and_ignores_early_refusals(self):
        history = Path(self.root, "harness/state/history")

        def land(name, start, seconds, phases):
            def stamp(offset):
                return datetime.fromtimestamp(start + offset, timezone.utc).isoformat()

            write(history / f"{name}.1" / "log",
                  f"{stamp(0)} phase Land\n{stamp(seconds)} land {json.dumps(phases)}\n"
                  f"{stamp(seconds)} result {{}}\n")

        for index in range(5):
            land(f"refused{index}", self.now - (5 - index) * 300, 40, {})
        land("full", self.now, 240, {"total_s": 230})
        timings = list(self.watch.timing_records(history, {}, self.now + 240, 0, {}, {}))
        self.assertCountEqual([(row["outcome"], row["peers"]) for row in timings],
                              [("early", 0)] * 5 + [("check-completed", 0)])
        self.assertEqual(self.collect(timings=timings), {})

        for index in range(5):
            land(f"normal{index}", self.now - (10 - index) * 300, 80, {"total_s": 70})
        timings = list(self.watch.timing_records(history, {}, self.now + 240, 0, {}, {}))
        current, = [row for row in timings if row["attempt"].startswith("full@")]
        normal = [row for row in timings if row["attempt"].startswith("normal")]
        self.assertEqual(len(normal), 5)
        self.assert_report(self.collect(timings=timings), "slow-Land:" + current["attempt"],
                           {"interval": current, "comparable": normal, "typical_seconds": 80})

    def test_run_log_replay_tracks_the_live_attempt_through_retirement(self):
        state = Path(self.root, "harness/state")
        run = state / "runs" / "A_One"
        start = "2026-12-14T03:39:"
        command = "[.] NASHI_CHECK_OUTPUT=/tmp/check harness/failure-origin A/One"
        log = f"{start}00Z phase Land\n{start}10Z shell start {command}\n"
        write(run / "log", log)
        now = self.watch.epoch(start + "20Z")
        active = list(self.watch.timing_records(state / "history", {"one": {"dir": run, "alive": True}}, now, 0, {}, {}))
        self.assertEqual([(row["kind"], row["seconds"], row["done"]) for row in active],
                         [("Land", 20, False), ("failure-origin", 10, False)])
        self.assertEqual(list(self.watch.timing_records(
            state / "history", {"one": {"dir": run, "alive": False}}, now, 0, {}, {})), [])
        write(run / "log", log + f"{start}20Z shell end 10s exit 0 {command}\n{start}30Z result {{}}\n")
        history = state / "history"
        history.mkdir()
        run.rename(history / "A_One.123")
        done = list(self.watch.timing_records(history, {}, now, 0, {}, {}))
        self.assertEqual({row["kind"]: (row["attempt"], row["seconds"], row["done"]) for row in done},
                         {row["kind"]: (row["attempt"], 30 if row["kind"] == "Land" else 10, True) for row in active})

    def test_completed_interval_keeps_its_peer_count_after_runs_retire(self):
        state = Path(self.root, "harness/state")
        history = state / "history"
        peer = state / "runs" / "A_Peer"
        run = state / "runs" / "A_One"
        stamp = "2026-12-14T03:39:"
        write(peer / "log", f"{stamp}00Z phase Start\n")
        write(run / "log", f"{stamp}10Z phase Land\n{stamp}20Z result {{}}\n")
        now = self.watch.epoch(stamp + "30Z")
        cache, counts = {}, {}
        runs = {"peer": {"dir": peer, "alive": True}, "one": {"dir": run, "alive": True}}
        active, = self.watch.timing_records(history, runs, now, 0, cache, counts)
        self.assertTrue(active["done"])
        self.assertEqual(active["peers"], 1)
        history.mkdir()
        peer.rename(history / "A_Peer.123")
        del runs["peer"]
        after_peer, = self.watch.timing_records(history, runs, now + 1, 0, cache, counts)
        self.assertEqual(after_peer, active)
        run.rename(history / "A_One.456")
        retired, = self.watch.timing_records(history, {}, now + 2, 0, cache, counts)
        self.assertEqual(retired["attempt"], active["attempt"])
        self.assertEqual(retired["peers"], active["peers"])

    def test_paused_tick_reports_an_alarm_and_planner_sees_its_source(self):
        state = Path(self.root, "harness/state/dispatch")
        write(state / "control.json", '{"paused": true}')
        self.dispatcher.event("dispatcher-started", pid=123)
        write(Path(self.root, "BACKLOG.md"), "- [!] fix A/One -- repair -- stuck: agent gave no answer\n")
        self.commit_backlog()
        loop = self.dispatcher.Loop()
        loop.watch({}, self.dispatcher.next_work(), False)
        self.dispatcher.event("item-ended", item="A/One", status="stuck", reason="agent gave no answer")
        with patch.object(self.dispatcher, "start", return_value=123) as start:
            self.dispatcher.Loop().tick()
            start.assert_not_called()
            write(state / "control.json", '{"paused": false}')
            self.dispatcher.Loop().tick()
            planner, = start.call_args_list
            self.assertEqual(planner.args[0], self.dispatcher.PLANNER)
        request, = self.dispatcher.Loop().inbox()
        self.assertEqual(request["source"], "dispatcher-alarm")
        self.assertEqual([row["event"] for row in self.events()].count("dispatcher-alarm"), 1)
        self.assertIn("Dispatcher alarms:\n- " + request["request"], planner.kwargs["stdin"])
        self.assertNotIn("The human asks:", planner.kwargs["stdin"])

    def test_monitor_hook_rejection_raises_one_alarm_across_watch_restarts(self):
        command = "ls harness/state/runs | tee BACKLOG.md"
        session = "old-session"
        work = {"listed": [], "stuck": []}
        loop = self.dispatcher.Loop()
        started = self.dispatcher.event("dispatcher-started")
        loop.watch({}, work, False)
        rejection = self.dispatcher.event("monitor-hook-rejection", rejection_id="old-refusal",
                                          session=session, tool="Bash",
                                          command=command, role="retired", item=None, message="refused")

        loop.watch({}, work, False)
        loop.watch({}, work, False)
        self.dispatcher.Loop().watch({}, work, False)

        startup, recorded, notification = self.events()
        self.assertEqual(startup, started)
        self.assertEqual(recorded, rejection)
        self.assertEqual(notification["event"], "dispatcher-alarm")
        self.assertEqual(notification["alarm"], {
            "kind": "monitor-hook-rejection", "subject": rejection["rejection_id"],
            "evidence": {"session": session, "tool": "Bash", "command": command, "t": rejection["t"],
                         "role": "retired", "item": None, "message": rejection["message"]},
        })
        request, = loop.inbox()
        self.assertEqual(request["alarm_id"], notification["alarm_id"])

    def worker_hook(self, command, *, run_id="run-under-test", hook="pretool.py", role="implementer",
                    cwd=None, **extra_env):
        env = dict(scratch_env(), NASHI_ROLE=role, NASHI_AGENT_SESSION="1",
                   NASHI_ITEM=ITEM, NASHI_DISPATCH_RUN_ID=run_id, CLAUDE_PROJECT_DIR=self.root,
                   **extra_env)
        event = dict(cwd=str(cwd or self.root), session_id="worker-session", agent_type="nashi-" + role,
                     tool_name="Bash", tool_input={"command": command})
        return subprocess.run([sys.executable, Path(self.root, ".claude/hooks", hook)],
                              input=json.dumps(event), capture_output=True, text=True, env=env, timeout=HANG_LIMIT)

    def test_rebase_task_read_forms_pass_both_hooks_for_every_owner(self):
        owners = self.load_script("harness/rebase_owners.py")
        worktree = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        ours, theirs = Path(self.root, "ours"), Path(self.root, "theirs")
        for file in (ours, theirs):
            write(file, "fixture\n")
        snapshots = [shlex.join([*command, str(ours), str(theirs)]) for command in (["cmp"], ["diff", "-u"])]
        # The second set has a first path, the third set all paths, that only searches and sed can name.
        for owned in (["api-docs/Assigned File.json", "api-docs/It's+second.json"],
                      ["api-docs/A [b] (c).json", "api-docs/plain.json"],
                      ["api-docs/only [bracketed].json"]):
            for path in owned:
                write(worktree / path, "<<<<<<< ours\n=======\n>>>>>>> theirs\n")
            text = owners.rebase_read_help(owned)
            commands = [line[2:] for line in text.splitlines() if line.startswith("  ")]
            self.assertNotIn("<path>", text)
            programs = {shlex.split(command)[0] for command in commands}
            plain = any("[" not in path for path in owned)
            self.assertEqual(programs, {"grep", "rg", "sed"} | (
                {"cat", "head", "tail", "nl", "wc", "stat", "cmp", "diff", "git"} if plain else set()))
            shown = owners.rebase_read_help(owned, codex_worktree=worktree)
            codex_commands = [line[2:] for line in shown.splitlines() if line.startswith("  ")]
            self.assertEqual(codex_commands, [codex_cd(command, worktree) for command in commands])
            for role in owners.ROLES:
                for hook, examples in (("pretool.py", commands), ("codex.py", codex_commands)):
                    for command in examples:
                        with self.subTest(role=role, hook=hook, command=command):
                            result = self.worker_hook(command, hook=hook, role=role, cwd=worktree,
                                                      NASHI_REBASE_PATHS=json.dumps(owned))
                            self.assertEqual(result.returncode, 0, result.stderr)
                    for command in snapshots:
                        if hook == "codex.py":
                            command = codex_cd(command, worktree)
                        with self.subTest(role=role, hook=hook, command=command):
                            result = self.worker_hook(command, hook=hook, role=role, cwd=worktree,
                                                      NASHI_REBASE_PATHS=json.dumps(owned),
                                                      NASHI_REBASE_INPUTS=json.dumps([str(ours), str(theirs)]))
                            self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.events(), [])

    def rebase_both_hooks(self, command, expected, *, owned, main, **extra):
        worktree = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        results = []
        for hook in ("pretool.py", "codex.py"):
            with self.subTest(hook=hook, command=command):
                shell_command = command
                if hook == "codex.py":
                    shell_command = re.sub(rf"^cd {re.escape(str(worktree))}(?: && |; )", "", command)
                    shell_command = codex_cd(shell_command, worktree)
                result = self.worker_hook(shell_command, hook=hook, cwd=worktree,
                                          NASHI_REBASE_PATHS=json.dumps(owned),
                                          NASHI_REBASE_INPUTS=json.dumps([str(main)]), **extra)
                self.assertEqual(result.returncode, expected, result.stderr)
                results.append(result.stderr)
        return results

    def rebase_read_fixture(self):
        worktree = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        main = Path(self.root, "main.diff")
        owned = ["api-docs/assigned.json", "api-docs/It's [second].json"]
        for path in [*(worktree / name for name in owned), worktree / "api-docs/neighbour.json", main]:
            write(path, "<<<<<<< ours\n=======\n>>>>>>> theirs\n")
        return worktree, owned, main

    def test_rebase_reading_forms_are_admitted_by_both_hooks(self):
        worktree, owned, main = self.rebase_read_fixture()
        path, snapshot = owned[0], shlex.quote(str(main))
        diff = "git diff --no-ext-diff --no-textconv"
        search = f"grep -n 'x' {path}"
        for command in (
            f"{diff} :1:{path} :3:{path}", f"{diff} :1:{path} :2:{path}", f"{diff} :2:{path} :3:{path}",
            f"cat {path}; wc -l {path}", f"{search} && cat {snapshot}", f"{search}; {search} && {search}",
            f"git show :1:{path} && git status --short -- {path}", f"cd {worktree} && {search}; cat {path}",
            f"cd {worktree}; cat {path}", f'grep -n "a\\|b" {path}', f'rg -n "\\.x\\s" {path}',
            f"sed -n '/^<<<<<<</,/^>>>>>>>/p' {path}", f"sed -n '/a\\/b;c/,$p' {path}", f"sed -n '7p' {path}",
            f'sed -n "7p" {snapshot}', f"grep -n -i 'x' {path}", f"grep -w -c -F 'x' {path}",
            f"grep -F -i -n 'x' {path}", f"grep -A2 -i -n 'x' {path}", f"grep -i -n -w -A 2 'x' {path}",
            f"grep --context=2 -n -C3 'x' {path}", f"rg -c 'x' {path}", f"rg -i -n -F -w -B1 'x' {path}",
            f"{search} | head -n 3", f"cat {path} | tail -5", f"{diff} :1:{path} :3:{path} | head -n40",
            f"sed -n '1,9p' {path} | wc -l", f"{search} | wc -l; cat {path} | head -n 1",
            f"grep -n 'a;b|c&&d' {path}",
        ):
            self.rebase_both_hooks(command, 0, owned=owned, main=main)
        self.assertEqual(self.events(), [])

    def test_rebase_refusals_name_the_command_and_the_rule_in_both_hooks(self):
        worktree, owned, main = self.rebase_read_fixture()
        path, other = owned[0], "api-docs/neighbour.json"
        diff = "git diff --no-ext-diff --no-textconv"
        read = f"cat {path}"
        unassigned = f"is not an assigned path written directly; the assigned paths are {', '.join(owned)}"
        cases = [
            (f"{diff} :1:{other} :3:{other}", f"{diff} :1:{other} :3:{other}",
             f"{other!r} is not an assigned index-stage path; the assigned paths are {', '.join(owned)}"),
            (f"{diff} :3:{path} :1:{path}", None, "the flow owns Git's index"),
            (f"{diff} :1:{path} :3:{other}", None, "the flow owns Git's index"),
            (f"{read}; cat {other}", f"cat {other}", unassigned),
            (f"{read} && cat {path} {other}", f"cat {path} {other}", unassigned),
            (f"{read}; grep -n 'x' {other}", f"grep -n 'x' {other}", unassigned),
            (f"{read} && rm {path}", f"rm {path}", "joined command rule: rm is no read"),
            (f"{read}; cp {path} {path}", f"cp {path} {path}", "joined command rule: cp is no read"),
            (f"{read} && git add -- {path}", f"git add -- {path}", "joined command rule: git add is no read"),
            (f"{read}; git checkout --ours -- {path}", None, "git checkout is no read"),
            (f"{read}; git rebase --continue", None, "git rebase is no read"),
            (f"git add -- {path}", None, "the flow owns Git's index"),
            (f"{read}; cd {worktree}", None, "cd is no read"),
            (f"{read};", None, "an empty command is no read"),
            (f"{read}; {read} > {path}", None, "redirection rule"),
            (f"{read} < {path} | head -n 1", None, "redirection rule"),
            (f"{read} && cat > {path} <<'EOF'\nx\nEOF", None, "takes no here-document"),
            (f"{read} | cat {path}", f"cat {path}", "pipe rule"),
            (f"{read} | head {path}", f"head {path}", "pipe rule"),
            (f"{read} | head -n 1 {other}", None, "pipe rule"),
            (f"{read} | wc -c", "wc -c", "pipe rule"),
            (f"{read} | tee {path}", f"tee {path}", "pipe rule"),
            (f"{read} | head -n 1 | wc -l", "wc -l", "one pipe at most"),
            (f"rm {path} | head -n 1", f"rm {path}", "rm is no read"),
            (f"{read} || {read}", None, "literal paths and a single file command"),
            (f"{read} & {read}", None, "literal paths and a single file command"),
            (f"{read}\n{read}", None, "one explicit file command at a time"),
            (f"{read}; cat $(cat {other})", None, "literal paths"),
            (f'grep -n "$(cat {other})" {path}', None, "pattern quoting rule"),
            (f'grep -n "a\\$b" {path}', None, "pattern quoting rule"),
            (f'grep -n "a\\\\b" {path}', None, "pattern quoting rule"),
            (f"grep -n x {path}", None, "pattern quoting rule"),
            (f"grep -n -v 'x' {path}", None, "option rule: -v is not an admitted option of grep"),
            (f"grep -n -r 'x' {path}", None, "option rule: -r is not"),
            (f"rg -n -E 'x' {path}", None, "option rule: -E is not an admitted option of rg"),
            (f"grep -En 'x' {path}", None, f"write them apart as `grep -E -n 'x' {path}`"),
            (f"grep -nE 'x' {path}", None, f"write them apart as `grep -n -E 'x' {path}`"),
            (f"rg -inF -w 'x' {path}", None, f"write them apart as `rg -i -n -F -w 'x' {path}`"),
            (f"grep -n -iA2 'x' {path}", None, f"write them apart as `grep -n -i -A2 'x' {path}`"),
            (f"grep -i 'x' {path}", None, "grep needs -n or -c"),
            (f"grep -n -A 'x' {path}", None, "-A needs a literal count"),
            (f"cat -A {path}", None, "option rule: -A is not an admitted option of cat"),
            (f"sed -n 7p {path}", None, "range rule"),
            (f"sed -n '/a/p' {path}", None, "range rule"),
            (f"sed -n '/a/,/b/d' {path}", None, "range rule"),
            (f"sed -n '/a/,/b/p;w {other}' {path}", None, "range rule"),
            (f"sed -n '/a/w/,/b/p' {path}", None, "range rule"),
            (f"sed -n '/a/,7p' {path}", None, "range rule"),
            (f'sed -n "/a/,$p" {path}', None, "range rule"),
            (f"sed -n -i '7p' {path}", None, "option rule: -i is not an admitted option of sed"),
        ]
        for command, named, rule in cases:
            for stderr in self.rebase_both_hooks(command, 2, owned=owned, main=main):
                self.assertIn("during a rebase resolution, refused command `", stderr)
                self.assertIn(f"refused command `{named or ''}", stderr)
                self.assertIn(rule, stderr)
        self.assertEqual(len(self.events()), 2 * len(cases))
        for row in self.events():
            self.assertNotIn("assigned.json", row["message"])

    def test_rebase_search_option_suggestions_pass_both_hooks(self):
        _, owned, main = self.rebase_read_fixture()
        for options, fixed in (
            ("grep -i", "grep -n -i"),
            ("rg -F", "rg -n -F"),
            ("grep -iE", "grep -n -i -E"),
            ("rg -iF", "rg -n -i -F"),
            ("grep -iwA 2 -nE", "grep -i -w -A 2 -n -E"),
        ):
            suffix = f" 'x' {owned[0]}"
            for stderr in self.rebase_both_hooks(options + suffix, 2, owned=owned, main=main):
                suggestion, = re.findall(r"(?:write them apart as|use) `([^`]+)`", stderr)
                self.assertEqual(suggestion, fixed + suffix)
                self.rebase_both_hooks(suggestion, 0, owned=owned, main=main)

    def test_rebase_task_shows_every_new_reading_form(self):
        owners = self.load_script("harness/rebase_owners.py")
        worktree, owned, main = self.rebase_read_fixture()
        text = owners.rebase_read_help(owned, str(main))
        commands = [line[2:] for line in text.splitlines() if line.startswith("  ")]
        forms = [r":1:\S+ :3:", r":1:\S+ :2:", r"; (grep|sed) ", r" && ", r'"[^"]*\\\|', r"sed -n '/[^']*/,/[^']*/p'",
                 r"sed -n '/[^']*/,\$p'", r"sed -n '\d+p'", r"grep -c -i -w -E", r"rg -i -n -F -w", r"-[ABC] \d",
                 r" \| head -n \d+$", r" \| tail -n \d+$", r" \| wc -l$"]
        for form in forms:
            with self.subTest(form=form):
                self.assertTrue(any(re.search(form, command) for command in commands), commands)
        self.assertTrue(any(shlex.quote(str(main)) in command for command in commands), commands)
        for command in commands:
            self.rebase_both_hooks(command, 0, owned=owned, main=main)

    def test_rebase_refusal_ends_with_one_admitted_command_on_named_assigned_path(self):
        worktree = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        path = "api-docs/Assigned File.json"
        write(worktree / path, "fixture\n")
        env = dict(cwd=worktree, NASHI_REBASE_PATHS=json.dumps([path]))
        for role in ("spec-author", "probe-author", "implementer"):
            with self.subTest(role=role):
                command = "grep -nE '^<<<<<<<' " + shlex.quote(path)
                result = self.worker_hook(command, role=role, **env)
                self.assertEqual(result.returncode, 2, result.stderr)
                rule, hint = result.stderr.strip().split(" To inspect the assigned path, run: ")
                self.assertTrue(rule.endswith("use a quoted search pattern or a literal sed range and assigned files"))
                self.assertEqual(shlex.split(hint), ["cat", "--", "./" + path])
                admitted = self.worker_hook(hint, role=role, **env)
                self.assertEqual(admitted.returncode, 0, admitted.stderr)
                refused = self.worker_hook("cat api-docs/neighbour.json", role=role, **env)
                self.assertEqual(refused.returncode, 2, refused.stderr)
                self.assertTrue(refused.stderr.strip().endswith("use only the paths assigned to this role"))
        rows = self.events()
        self.assertEqual(len(rows), 6)
        for row in rows[::2]:
            self.assertTrue(row["message"].endswith("use a quoted search pattern or a literal sed range and assigned files"))
            if row["role"] == "implementer":
                self.assertEqual(row["command"], command)
            else:
                self.assertEqual(row["command_shape"], "grep -nE")
                self.assertNotIn(path, json.dumps(row))

    def test_rebase_hint_failure_keeps_blocking_verdict(self):
        result = self.worker_hook("grep -nE '^<<<<<<<' api-docs/assigned.json",
                                  NASHI_REBASE_PATHS=json.dumps([["api-docs/assigned.json"]]))
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("pretool: cannot suggest a rebase command (TypeError)", result.stderr.splitlines())
        rule = "during a rebase resolution, use a quoted search pattern or a literal sed range and assigned files"
        self.assertTrue(result.stderr.strip().endswith(rule))
        record, = self.events()
        self.assertEqual(record["message"], rule)

    def test_rebase_hint_for_quoted_path_is_admitted_from_root(self):
        worktree = Path(self.root, ".worktrees", ITEM.replace("/", "_"))
        path = "api-docs/It's a [file].json"
        write(worktree / path, "fixture\n")
        env = dict(NASHI_REBASE_PATHS=json.dumps([path]), hook="codex.py")
        result = self.worker_hook("sed -n 638p " + shlex.quote(str(worktree / path)), **env)
        self.assertEqual(result.returncode, 2, result.stderr)
        _, hint = result.stderr.strip().split(" To inspect the assigned path, run: ")
        self.assertEqual(shlex.split(hint),
                         ["cd", "--", str(worktree), "&&", "sed", "-n", "1,80p", "./" + path])
        admitted = self.worker_hook(hint, **env)
        self.assertEqual(admitted.returncode, 0, admitted.stderr)

    def test_worker_refusal_burst_uses_session_message_and_rolling_minute(self):
        def refusals(seconds, *, messages=None, sessions=None):
            return [
                (at, dict(t=datetime.fromtimestamp(at, timezone.utc).isoformat(),
                          event="worker-hook-rejection", rejection_id=str(index), tool="Bash",
                          role="implementer", session=sessions[index] if sessions else "session",
                          message=messages[index] if messages else "same rule"))
                for index, offset in enumerate(seconds) for at in [self.now - 300 + offset]
            ]

        for events in (
            refusals([0, 15, 30, 45, 61]),
            refusals(range(6), messages=["first", "second"] * 3),
            refusals(range(6), sessions=["first", "second"] * 3),
        ):
            with self.subTest(events=events):
                self.assertEqual(self.collect(events=events), {})
        events = refusals([0, 70, 85, 100, 115, 130, 131, 140, 141, 142, 143, 144],
                          messages=["same rule"] * 7 + ["another rule"] * 5)
        key = "worker-hook-rejection-burst:session"
        self.assert_report(self.collect(events=events), key,
                           {"rejections": [row for _, row in events[1:6]]})
        loop = self.dispatcher.Loop()
        loop.publish_alarms(self.collect(events=events[:6]), events[:6], now=self.now)
        self.dispatcher.Loop().publish_alarms(self.collect(events=events), events + [
            (self.now, row) for row in self.events() if row["event"] == "dispatcher-alarm"
        ], now=self.now)
        notification, = [row for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(notification["alarm"], self.collect(events=events)[key])

    def test_worker_hook_records_refusal_with_rule_and_command(self):
        command = codex_cd("git push origin main", self.root)
        result = self.worker_hook(command, hook="codex.py")
        self.assertEqual(result.returncode, 2, result.stderr)
        record, = self.events()
        self.assertEqual({key: value for key, value in record.items() if key not in {"t", "rejection_id"}}, {
            "event": "worker-hook-rejection", "role": "implementer", "item": ITEM, "tool": "Bash",
            "session": "worker-session", "run_id": "run-under-test", "command": command,
            "message": "git push is prohibited; nothing leaves this repository (PROMPT.md §2.4).",
        })

    def test_codex_directory_refusal_is_journaled_without_an_unanchored_command(self):
        denied = self.worker_hook("git push origin main", hook="codex.py")
        self.assertEqual(denied.returncode, 2, denied.stderr)
        record, = self.events()
        self.assertEqual(record["event"], "worker-hook-rejection")
        self.assertIn("omit the workdir argument", record["message"])
        self.assertNotIn("command", record)
        self.assertIs(record["form"], True)

    def test_refusals_of_form_raise_no_alarm(self):
        form = [(at, dict(t=datetime.fromtimestamp(at, timezone.utc).isoformat(), event="worker-hook-rejection",
                          rejection_id=str(at), tool="Bash", role="implementer", session="session", item=ITEM,
                          run_id="run", step_id="step", message="same rule", form=True))
                for at in (self.now - 300 + offset for offset in range(6))]
        end = self.row("2026-12-14T03:00:00-08:00", "item-ended", item=ITEM, run_id="run", status="stuck",
                       reason="worker stopped", step_id="step")
        self.assertEqual([key for key in self.collect(events=form + [end]) if "hook" in key], [])
        plain = [(at, {key: value for key, value in row.items() if key != "form"}) for at, row in form]
        self.assertEqual(sorted(key for key in self.collect(events=plain + [end]) if "hook" in key),
                         ["worker-hook-rejection-burst:session", "worker-hook-rejection:run"])
        with self.assertRaisesRegex(ValueError, "invalid rejection fields"):
            self.collect(events=[(form[0][0], dict(form[0][1], form="yes"))])

    def test_worker_hook_withholds_command_for_holdout_rule_or_path(self):
        quoted_path = HELD.replace("holdout", "'hold'out")
        for command in ("git diff", "cat " + HELD, "git push origin " + quoted_path):
            with self.subTest(command=command):
                result = self.worker_hook(command)
                self.assertEqual(result.returncode, 2, result.stderr)
        broad, direct, other_rule = self.events()
        self.assertIn("explicit pathspecs", broad["message"])
        self.assertIn("§7.4", direct["message"])
        self.assertIn("§2.4", other_rule["message"])
        for record in (broad, direct, other_rule):
            self.assertNotIn("command", record)
            self.assertNotIn(HELD, json.dumps(record))

    def test_planner_hook_records_program_and_options(self):
        identifier = "synthetic_probe_identifier"
        command = "git --no-pager push --force origin " + identifier
        result = self.worker_hook(command, role="planner")
        self.assertEqual(result.returncode, 2, result.stderr)
        record, = self.events()
        self.assertEqual((record["role"], record["command_shape"]), ("planner", "git --no-pager --force"))
        self.assertNotIn("command", record)
        self.assertNotIn(identifier, json.dumps(record))

    def test_worker_hook_withholds_bare_names_for_roles_with_holdout_access(self):
        synthetic_name = "synthetic_probe_identifier"
        command = "git --no-pager push --force origin " + synthetic_name
        for role in ("probe-author", "reviewer", "spec-author"):
            with self.subTest(role=role):
                result = self.worker_hook(command, role=role)
                self.assertEqual(result.returncode, 2, result.stderr)
        rows = self.events()
        self.assertEqual([row["role"] for row in rows], ["probe-author", "reviewer", "spec-author"])
        for row in rows:
            self.assertIn("git push is prohibited", row["message"])
            self.assertNotIn("command", row)
            self.assertEqual(row["command_shape"], "git --no-pager --force")
            self.assertNotIn(synthetic_name, json.dumps(row))

    def test_worker_hook_record_failure_keeps_refusal_verdict(self):
        state = Path(self.root, "broken-state")
        state.touch()
        result = self.worker_hook("git push origin main", NASHI_STATE_DIR=str(state))
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("git push is prohibited", result.stderr)
        self.assertIn("cannot record hook rejection", result.stderr)

    def test_worker_hook_alarm_once_per_unsuccessful_run(self):
        expected = []
        loop = self.dispatcher.Loop()
        self.dispatcher.event("dispatcher-started")
        loop.watch({}, {"listed": [], "stuck": []}, False)
        for status in ("landed", "stuck", "blocked"):
            result = self.worker_hook("git push origin main", run_id=status, NASHI_WORK_STEP_ID=status)
            self.assertEqual(result.returncode, 2, result.stderr)
            refusal = self.events()[-1]
            run = {"meta": {"id": ITEM, "run_id": status},
                   "result": {"item": ITEM, "status": status, "reason": "worker stopped", "step_id": status}}
            with patch.object(self.dispatcher, "tool", return_value=Mock(returncode=0)):
                self.assertTrue(loop.record(ITEM.replace("/", "_"), run))
            end = self.events()[-1]
            self.assertEqual((end["event"], end["status"], end["run_id"]), ("item-ended", status, status))
            if status != "landed":
                expected.append({"kind": "worker-hook-rejection", "subject": status,
                                 "evidence": {"end": end, "rejections": [refusal]}})
        for watcher in (loop, loop, self.dispatcher.Loop()):
            watcher.watch({}, {"listed": [], "stuck": []}, False)
        alarms = [row["alarm"] for row in self.events() if row["event"] == "dispatcher-alarm"]
        self.assertEqual(alarms, expected)
        requests = [row for row in loop.inbox() if row.get("source") == "dispatcher-alarm"]
        self.assertEqual(len(requests), len(expected))

    def test_worker_hook_alarm_uses_explicit_stop_reason_or_unmet(self):
        for field in ("reason", "unmet"):
            with self.subTest(field=field):
                row = dict(item=ITEM, run_id=field, status="blocked", reason="worker stopped")
                row[field] = "The command was refused by the hook"
                end = self.row("2026-12-14T03:00:00-08:00", "item-ended", **row)
                self.assertEqual(self.collect(events=[end]), {
                    "worker-hook-rejection:" + field: {
                        "kind": "worker-hook-rejection", "subject": field,
                        "evidence": {"end": end[1], "rejections": []},
                    },
                })

    def test_events_print_exactly_the_tail_and_fail_on_invalid_input(self):
        journal = Path(self.root, "harness/state/dispatch/events.jsonl")
        absent = self.dispatch("events")
        self.assertEqual(absent.returncode, 1, absent.stderr)
        self.assertIn("cannot read events", absent.stderr)
        rows = [self.dispatcher.event("test-event", index=index) for index in range(22)]
        for args, expected in (((), rows[-20:]), (("-n", "2"), rows[-2:]), (("-n", "0"), [])):
            with self.subTest(args=args):
                result = self.dispatch("events", *args)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout.splitlines(), [json.dumps(row) for row in expected])
        for count in ("-1", "NaN", "inf"):
            with self.subTest(count=count):
                result = self.dispatch("events", "-n", count)
                self.assertEqual(result.returncode, 2, result.stderr)
        with journal.open("a") as stream:
            stream.write('{"t":"2026-12-14T00:00:00Z","event":"a","event":"b"}\n')
        invalid = self.dispatch("events", "-n", "1")
        self.assertEqual(invalid.returncode, 1)
        self.assertIn("duplicate JSON key", invalid.stderr)
        self.assertEqual(invalid.stdout, "")

    def test_watch_record_paths_require_exact_regular_files(self):
        root = Path(self.root)
        path = root / "events.jsonl"
        write(root / ".events.jsonl", "hidden")
        write(root / "Events.jsonl", "case-only")
        reader = self.watch.EventReader()
        with self.assertRaises(FileNotFoundError):
            reader.read(path, 0)
        path.symlink_to(root / "Events.jsonl")
        with self.assertRaises(OSError):
            reader.read(path, 0)
        path.unlink()
        path.mkdir()
        with self.assertRaises(IsADirectoryError):
            reader.read(path, 0)
        path.rmdir()
        os.mkfifo(path)
        with self.assertRaisesRegex(ValueError, "expected a regular file"):
            reader.read(path, 0)
        path.unlink()
        write(path, '{"t":"2026-12-14T00:00:00Z","event":"a","event":"b"}\n')
        with self.assertRaisesRegex(ValueError, "duplicate JSON key"):
            reader.read(path, 0)

    def test_cpu_percentage_bounds(self):
        for value in (float("nan"), float("inf"), -float("inf"), -0.01, 100.01, "40", True):
            with self.subTest(value=value):
                self.assertFalse(self.watch.cpu_percent(value))
        self.assertTrue(self.watch.cpu_percent(0))
        self.assertTrue(self.watch.cpu_percent(100))

    def test_alarm_delivery_resumes_without_a_second_event_or_request(self):
        alarms = {"reason-phrase:Errno": dict(kind="reason-phrase", subject="Errno", evidence={})}
        loop = self.dispatcher.Loop()
        real_add = self.dispatcher.add_inbox

        def interrupted(entry):
            real_add(entry)
            raise OSError("interrupted after writing inbox")

        with patch.object(self.dispatcher, "add_inbox", side_effect=interrupted):
            with self.assertRaisesRegex(OSError, "interrupted"):
                loop.publish_alarms(alarms, [])
        self.dispatcher.Loop().publish_alarms(alarms, [])
        self.assertEqual(len(self.events()), 1)
        self.assertEqual(len(loop.inbox()), 1)


class CommittedBacklogTest(Scratch):
    def starts(self):
        dispatch = self.load_script("tools/dispatch")
        with patch.object(dispatch, "start", return_value=123) as start:
            dispatch.Loop().tick()
        self.assertEqual([e for e in self.events() if e["event"] == "next-work-failed"], [])
        return [json.loads(call.args[2][-1]) for call in start.call_args_list if call.args[0] != dispatch.PLANNER]

    def test_new_line_starts_only_after_commit(self):
        backlog = Path(self.root, "BACKLOG.md")
        backlog.write_text("# Backlog\n- [Milestones](DECISIONS.md)\n")
        self.commit_backlog()
        backlog.write_text("## Completed milestones: M0, M1, M2, M3\n" + LINE + "\n")
        self.assertEqual(self.starts(), [])
        git(self.root, "add", "--", "BACKLOG.md")
        self.assertEqual(self.starts(), [])
        self.commit_backlog()
        self.assertEqual(self.starts(), [ARGS])

    def test_flow_uses_the_milestone_of_its_item_line(self):
        backlog = Path(self.root, "BACKLOG.md")
        header = "## Completed milestones: M0, M1, M2, M3\n"
        next_line = LINE.replace(ITEM, "Foundation/Next")
        backlog.write_text(header + LINE + "\n## M5 Next\n" + next_line + "\n")
        self.commit_backlog()
        self.assertEqual(self.starts(), [ARGS])
        backlog.write_text(header + "## M5 Next\n" + next_line + "\n")
        self.commit_backlog()
        self.assertEqual(self.starts(), [dict(ARGS, id="Foundation/Next", milestone=5)])

    def test_deleted_prerequisite_still_blocks_until_commit(self):
        backlog = Path(self.root, "BACKLOG.md")
        dependent = LINE.replace(" -- ", " after=Foundation/First -- ") + "\n"
        stuck = "- [!] fix Foundation/First -- first -- stuck: blocked"
        backlog.write_text(stuck + "\n" + dependent)
        self.commit_backlog()
        backlog.write_text(dependent)
        self.assertEqual(self.starts(), [])
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        work = json.loads(status.stdout)
        self.assertEqual((work["runnable"], work["stuck"]), ([], [stuck]))
        self.commit_backlog()
        self.assertEqual(self.starts(), [dict(ARGS, milestone=0)])

    def test_status_snapshot_for_profiler(self):
        # harness/dispatch-status.md, version 1
        state = Path(self.root, "harness/state")
        write(state / "dispatch/control.json", '{"paused": true}')
        write(state / "dispatch/memory.json", json.dumps({
            "hold": {ITEM: 1e18},
            "monitor": {"baseline": 1, "last": {"at": 2, "cause": "alarm"}, "alarms": {}, "runs": []},
        }))
        write(state / "runs/demo/meta.json", '{"id": "A/Ended", "flow": "fix"}')
        write(state / "runs/demo/log", "t phase Review\nt done\n")
        load = {"cpu_busy": 14.5, "mem_available_gib": 32, "items": 0, "room": True}
        write(Path(self.root, "tools/load"), f"#!/bin/sh\necho '{json.dumps(load)}'\n", 0o755)
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertEqual(json.loads(status.stdout), {
            "dispatcher": {"pid": None, "paused": True}, "load": load,
            "runs": [{"item": "A/Ended", "flow": "fix", "alive": False, "minutes": 0,
                      "phase": "Review", "last": "t done", "ended_unrecorded": True}],
            "runnable": [ITEM], "held": {ITEM: "until released"}, "stuck": [],
            "starved": True, "planner_decision": "paused", "planner_cause": None,
            "planner_inbox": 0, "planner_results": 0, "planner_batch_due": None,
            "planner_review_started": None, "planner_review_due": None, "planner_review_answer": None,
            "planner_underfilled_since": None, "planner_underfilled_wait": 1800,
            "events": [], "planner_cancellations": [], "flaky_tests": [], "flaky_probes": [], "alarms": [],
        })

    def test_status_shows_the_phase_the_run_began_from_and_why(self):
        run = Path(self.root, "harness/state/runs/demo")
        reason = "Review completed on the same patch after an outside failure"
        write(run / "meta.json", json.dumps(dict(id=ITEM, flow="fix", pid=os.getpid(),
                                                 start_phase="Land", start_reason=reason)))
        write(run / "log", "t phase Land\n")
        status = self.dispatch("status")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertIn(f"    began at Land ({reason})", status.stdout.splitlines())
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        record, = json.loads(status.stdout)["runs"]
        self.assertEqual((record["alive"], record["phase"], record["start_phase"], record["start_reason"]),
                         (True, "Land", "Land", reason))

    def test_text_status_prints_committed_stuck_count_inbox_and_last_events(self):
        state = Path(self.root, "harness/state/dispatch")
        events = ['{"event": "dispatcher-started", "pid": 123}', '{"event": "dispatcher-stopped", "pid": 123}']
        write(state / "events.jsonl", "\n".join(events) + "\n")
        Path(self.root, "BACKLOG.md").write_text(self.backlog() + "- [!] fix Foundation/First -- first -- stuck: blocked\n")

        for stuck, inbox in [(0, 0), (1, 2)]:
            with self.subTest(stuck=stuck):
                if stuck:
                    self.commit_backlog()
                    write(state / "inbox.jsonl", '{"n": 1, "request": "first"}\n{"n": 2, "request": "second"}\n')
                status = self.dispatch("status")
                self.assertEqual(status.returncode, 0, status.stderr)
                self.assertEqual(status.stderr, "")
                tail = [f"stuck: {stuck}   planner inbox: {inbox}", "planner results: 0   batch due: none",
                        "planner review: last started none   next due none", "planner review answer: none",
                        "planner underfilled: since none   wait 1800 seconds",
                        "flaky unit tests: none", "varying probes: none", "quarantined probes: none", "standing alarms: none", "last events:"]
                tail.extend("  " + line for line in events)
                self.assertEqual(status.stdout.splitlines()[-len(tail):], tail)

    def test_dispatch_uses_committed_goal_even_while_root_is_dirty(self):
        Path(self.root, "BACKLOG.md").write_text(LINE + " edited\n")
        self.assertEqual(self.starts(), [dict(ARGS, milestone=0)])

    def test_dispatch_never_opens_the_checkout_to_list_items(self):
        backlog = Path(self.root, "BACKLOG.md")
        backlog.unlink()
        os.mkfifo(backlog)
        status = subprocess.run(["tools/dispatch", "status", "--json"], cwd=self.root, env=scratch_env(),
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertEqual(json.loads(status.stdout)["runnable"], [ITEM])

    def test_missing_directory_or_symlink_in_main_cannot_supply_the_queue(self):
        backlog = Path(self.root, "BACKLOG.md")
        backlog.rename(Path(self.root, "backlog.md"))
        Path(self.root, ".BACKLOG.md").write_text(LINE + "\n")
        for kind in ("missing", "directory", "symlink"):
            with self.subTest(kind=kind):
                if kind == "directory":
                    backlog.mkdir()
                    (backlog / "item").write_text(LINE + "\n")
                elif kind == "symlink":
                    (backlog / "item").unlink()
                    backlog.rmdir()
                    backlog.symlink_to("backlog.md")
                subprocess.run(["harness/commit-main", "BACKLOG.md", "backlog.md", ".BACKLOG.md", "-m", kind],
                               cwd=self.root, env=scratch_env(), capture_output=True, check=True, timeout=HANG_LIMIT)
                status = self.dispatch("status", "--json")
                self.assertEqual((status.returncode, status.stdout, status.stderr),
                                 (1, "", "dispatch: main:BACKLOG.md is missing or not a regular file\n"))

    def test_bad_committed_item_stops_dispatch_even_with_valid_working_copy(self):
        backlog = Path(self.root, "BACKLOG.md")
        for bad, reason in [(LINE, "duplicate item " + ITEM), ("- [ ] fix Foundation/Bad", "malformed item")]:
            with self.subTest(bad=bad):
                backlog.write_text(LINE + "\n" + bad + "\n")
                self.commit_backlog()
                backlog.write_text(LINE + "\n")
                dispatch = self.load_script("tools/dispatch")
                with patch.object(dispatch, "start") as start:
                    dispatch.Loop().tick()
                start.assert_not_called()
                event = self.events()[-1]
                self.assertEqual((event["event"], event["error"]), ("next-work-failed", "next-work: BACKLOG.md:2: " + reason))


class PlannerPauseTest(Scratch):
    pause = "- pause: Wait for repair review=1970-01-01T00:16:40Z"

    def setUp(self):
        super().setUp()
        self.dispatcher = self.load_script("tools/dispatch")
        self.now = 999
        write(Path(self.root, "tools/nightly"), "#!/bin/sh\necho due\n", 0o755)
        git(self.root, "commit", "-qm", "Nightly is due", "--", "tools/nightly")
        self.set_pause(self.pause)

    def set_pause(self, pause, comment=""):
        write(Path(self.root, "BACKLOG.md"), f"# Backlog\n\n{LINE}\n{pause}\n{comment}")
        self.commit_backlog()

    def tick(self, *flows):
        loop = self.dispatcher.Loop()
        with patch.object(self.dispatcher.time, "time", return_value=self.now), \
                patch.object(self.dispatcher, "start", return_value=123) as start, \
                patch.object(loop, "watch", wraps=loop.watch) as watch:
            loop.tick()
        self.assertEqual([call.args[1]["flow"] for call in start.call_args_list], list(flows))
        watch.assert_called_once()
        return start.call_args_list

    def test_status_shows_a_landing_that_waits_for_a_clean_root(self):
        run = Path(self.dispatcher.RUNS, "Other_Live")
        write(run / "meta.json", json.dumps(dict(id="Other/Live", flow="fix", pid=os.getpid())))
        record = Path(self.root, "harness/state/root-wait/Other_Live.json")
        write(record, json.dumps(dict(version=1, item="Other/Live", since=1000, paths=["BACKLOG.md", "dirt"])))
        write(run / "log", "2026-01-01T00:00:00Z phase Work\n")
        self.assertNotIn("root_wait", self.status_json()["runs"][0])
        write(run / "log", "2026-01-01T00:00:00Z phase Land\n")
        self.assertEqual(self.status_json()["runs"][0]["root_wait"], dict(since=1000, paths=["BACKLOG.md", "dirt"]))
        text = self.dispatch("status")
        self.assertEqual(text.returncode, 0, text.stderr)
        line, = [line for line in text.stdout.splitlines() if "waits to land" in line]
        self.assertTrue(line.endswith("for a clean root: BACKLOG.md, dirt"), line)
        for bad in ("{", json.dumps(dict(version=1, item="Other/Live", since="now", paths=["dirt"]))):
            with self.subTest(record=bad):
                write(record, bad)
                self.assertEqual(self.status_json()["runs"][0]["root_wait"],
                                 dict(error="unreadable root wait record"))

    def status_json(self):
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        return json.loads(status.stdout)

    def test_pause_preserves_live_runs_records_ends_and_holds_new_items_and_nightly(self):
        other = Path(self.dispatcher.RUNS, "Other_Live")
        write(other / "meta.json", json.dumps(dict(id="Other/Live", flow="fix", pid=os.getpid())))
        ended = Path(self.dispatcher.RUNS, "nightly-previous")
        write(ended / "meta.json", json.dumps(dict(id="nightly-previous", flow="nightly")))
        write(ended / "result.json", '{"status":"clean"}')
        self.tick()
        self.assertTrue(other.is_dir())
        self.assertFalse(ended.exists())
        status = self.status_json()
        self.assertEqual([(run["item"], run["alive"]) for run in status["runs"]], [("Other/Live", True)])
        self.assertEqual(status["planner_pause"],
                         dict(reason="Wait for repair", review="1970-01-01T00:16:40Z", review_at=1000, active=True))
        self.assertEqual([row["reason"] for row in self.events() if row["event"] == "planner-pause"],
                         ["Wait for repair"])

    def test_review_is_due_at_deadline_and_runs_once_after_success(self):
        self.tick()
        self.now = 1000
        started, = self.tick("_planner")
        self.assertEqual(started.args[1]["cause"], "pause-review")
        self.assertIn("Wait for repair", started.kwargs["stdin"])
        directory = Path(self.dispatcher.RUNS, self.dispatcher.PLANNER)
        write(directory / "meta.json", json.dumps(started.args[1]))
        write(directory / "exit", "0")
        write(directory / "out", "Keep the pause.\n")
        self.tick()
        self.tick()
        self.assertEqual([row["cause"] for row in self.events() if row["event"] == "planner-started"],
                         ["pause-review"])
        self.set_pause(self.pause.replace("16:40", "16:41"))
        self.tick()
        self.now += 1
        restarted, = self.tick("_planner")
        self.assertEqual(restarted.args[1]["cause"], "pause-review")

    def test_due_pause_review_waits_for_human_resume(self):
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.now = 1001
        self.tick()
        status = self.status_json()
        self.assertTrue(status["dispatcher"]["paused"])
        self.assertTrue(status["planner_pause"]["active"])
        self.assertEqual(status["planner_decision"], "paused")
        self.assertEqual(self.dispatch("resume").returncode, 0)
        started, = self.tick("_planner")
        self.assertEqual(started.args[1]["cause"], "pause-review")

    def test_resume_until_backlog_changes_and_independent_human_hold(self):
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.tick()
        status = self.status_json()
        self.assertTrue(status["dispatcher"]["paused"])
        self.assertTrue(status["planner_pause"]["active"])
        self.assertEqual(self.dispatch("resume", "--planner").returncode, 0)
        self.tick()
        status = self.status_json()
        self.assertTrue(status["dispatcher"]["paused"])
        self.assertFalse(status["planner_pause"]["active"])
        self.assertEqual(self.dispatch("resume").returncode, 0)
        self.tick("fix", "nightly")
        git(self.root, "commit", "--allow-empty", "-qm", "Unrelated main change")
        self.tick("fix", "nightly")
        self.set_pause(self.pause, "# An unrelated edit to the backlog\n")
        self.tick()
        self.assertTrue(self.status_json()["planner_pause"]["active"])
        self.set_pause("")
        self.tick("fix", "nightly")
        self.assertNotIn("planner_pause", self.status_json())
        cleared, = [row for row in self.events() if row["event"] == "planner-pause-cleared"]
        self.assertEqual(cleared["review"], "1970-01-01T00:16:40Z")

    def test_malformed_pause_reports_status_and_event_without_stopping_starts(self):
        self.set_pause("- pause: Wait for repair review=tomorrow")
        self.tick("fix", "nightly")
        self.assertIn("ISO-8601", self.status_json()["planner_pause"]["error"])
        self.assertIn("planner pause invalid:", self.dispatch("status").stdout)
        invalid, = [row for row in self.events() if row["event"] == "planner-pause-invalid"]
        self.assertEqual(invalid["line"], "Wait for repair review=tomorrow")


class PlannerHoldTest(Scratch):
    def setUp(self):
        super().setUp()
        self.dispatcher = self.load_script("tools/dispatch")
        self.memory = Path(self.dispatcher.path("memory.json"))
        self.now = 1000

    def seed_holds(self, holds):
        self.dispatcher.write_json(str(self.memory), {"hold": holds})

    def assert_tick(self, starts, remaining):
        with patch.object(self.dispatcher.time, "time", return_value=self.now), \
                patch.object(self.dispatcher, "start", return_value=123) as start:
            self.dispatcher.Loop().tick()
        self.assertEqual([e for e in self.events() if e["event"] == "next-work-failed"], [])
        self.assertEqual([call.args[0] for call in start.call_args_list], starts)
        self.assertEqual(json.loads(self.memory.read_text())["hold"], remaining)

    def test_expired_hold_on_a_stuck_line_is_dropped_and_the_planner_starts(self):
        Path(self.root, "BACKLOG.md").write_text(LINE.replace("[ ]", "[!]") + " -- stuck: blocked\n")
        self.commit_backlog()
        self.seed_holds({ITEM: self.now})
        self.assert_tick([self.dispatcher.PLANNER], {})

    def test_a_hold_on_a_blocked_item_survives_but_the_planner_starts(self):
        Path(self.root, "BACKLOG.md").write_text("- [!] fix Foundation/First -- first -- stuck: blocked\n"
                                                + LINE.replace(" -- ", " after=Foundation/First -- ") + "\n")
        self.commit_backlog()
        held = {ITEM: self.now + 60}
        self.seed_holds(held)
        self.assert_tick([self.dispatcher.PLANNER], held)

    def test_cancelled_item_stays_held_and_the_planner_starts(self):
        self.assertEqual(self.dispatch("cancel", ITEM).returncode, 0)
        self.assert_tick([self.dispatcher.PLANNER], {ITEM: self.dispatcher.FOREVER})

    def test_retry_keeps_the_planner_away_until_the_line_is_removed(self):
        held = {ITEM: self.now + 60}
        self.seed_holds(held)
        self.assert_tick([], held)
        Path(self.root, "BACKLOG.md").write_text("# Backlog\n")
        self.commit_backlog()
        self.assert_tick([self.dispatcher.PLANNER], {})

    def test_planner_backoff_survives_cleanup_of_missing_items(self):
        Path(self.root, "BACKLOG.md").write_text("# Backlog\n")
        self.commit_backlog()
        held = {self.dispatcher.PLANNER: self.now + 60}
        self.seed_holds({**held, ITEM: self.dispatcher.FOREVER})
        self.assert_tick([], held)

    def test_cancelled_items_do_not_hide_work_past_the_default_limit(self):
        held = {"Foundation/Task%d" % n: self.dispatcher.FOREVER for n in range(20)}
        lines = [LINE.replace(ITEM, item) for item in held] + [LINE]
        Path(self.root, "BACKLOG.md").write_text("\n".join(lines) + "\n")
        self.commit_backlog()
        self.seed_holds(held)
        self.assert_tick([ITEM.replace("/", "_")], held)


class PlannerBatchTest(Scratch):
    def setUp(self):
        super().setUp()
        self.dispatcher = self.load_script("tools/dispatch")
        self.loop = self.dispatcher.Loop()
        self.stuck = "- [!] fix Foundation/Stuck -- first -- stuck: blocked"
        Path(self.root, "BACKLOG.md").write_text(LINE + "\n" + self.stuck + "\n")
        self.commit_backlog()
        self.work = self.dispatcher.next_work()
        self.loop.memory["planned_at"] = self.work["backlog_hash"]
        self.loop.memory["planned_stuck"] = list(self.work["stuck"])
        self.batch_age = self.dispatcher.PLANNER_BATCH_S
        self.now = 20000

    def queue(self, entry, age=0):
        with patch.object(self.dispatcher.time, "time", return_value=self.now - age):
            self.dispatcher.add_inbox(entry)
        return self.loop.inbox()[-1]

    def plan(self, idle=False, planner_running=False, worker_running=True):
        d = self.dispatcher
        work = dict(self.work, runnable=[]) if idle else self.work
        live = {"worker"} if worker_running else set()
        if planner_running:
            live.add(d.PLANNER)
        with patch.object(d.time, "time", return_value=self.now), patch.object(d, "start", return_value=123) as start:
            self.loop.plan(live, work)
        return start

    def assert_plan(self, start, cause, requests=(), results=()):
        start.assert_called_once()
        self.assertEqual(start.call_args.args[0], self.dispatcher.PLANNER)
        meta = start.call_args.args[1]
        self.assertEqual(meta["cause"], cause)
        task = start.call_args.kwargs["stdin"].splitlines()
        self.assertEqual([line for line in task if line.startswith("- ") and not line.startswith("- [!]")],
                         ["- " + entry["request"] for entry in requests])
        self.assertEqual([json.loads(line) for line in task if line.startswith("{")], list(results))
        self.assertEqual([line for line in task if line.startswith("- [!]")],
                         [] if cause == "request" and not meta.get("includes_results") else [self.stuck])
        event = self.events()[-1]
        self.assertEqual((event["event"], event["cause"], event["requests"], event["results"]),
                         ("planner-started", cause, len(requests), len(results)))
        return meta

    def finish(self, meta, code, output=None):
        planner = Path(self.dispatcher.RUNS, self.dispatcher.PLANNER)
        write(planner / "exit", str(code))
        write(planner / "out", json.dumps("answer introduction\ndone") + "\n" if output is None else output)
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.assertTrue(self.loop.record(self.dispatcher.PLANNER, {"dir": planner, "meta": meta, "result": None}))

    def test_underfilled_starts_at_thirty_minutes_with_or_without_a_worker(self):
        for worker_running in (True, False):
            with self.subTest(worker_running=worker_running):
                self.loop.memory.pop("planner_underfilled", None)
                self.plan(idle=True, worker_running=worker_running).assert_not_called()
                self.now += 1799
                self.plan(idle=True, worker_running=worker_running).assert_not_called()
                self.now += 1
                start = self.plan(idle=True, worker_running=worker_running)
                self.assert_plan(start, "underfilled")
                self.assertIn("The planner start cause is underfilled.", start.call_args.kwargs["stdin"])
                self.assertIn("from the next milestone if the current one cannot fill the room (ADR-0251).",
                              start.call_args.kwargs["stdin"])

    def test_underfilled_needs_continuous_room_and_no_runnable_work(self):
        d = self.dispatcher
        self.plan(idle=True).assert_not_called()
        self.now += 1800
        with patch.object(d, "current_load", return_value={"room": False}):
            self.plan(idle=True).assert_not_called()
            self.now += 1800
            self.plan(idle=True).assert_not_called()
        self.plan(idle=True).assert_not_called()
        self.now += 1800
        self.plan().assert_not_called()
        self.plan(idle=True).assert_not_called()
        self.now += 1800
        self.assert_plan(self.plan(idle=True), "underfilled")

    def test_underfilled_backoff_doubles_and_resets_on_a_backlog_edit(self):
        self.plan(idle=True).assert_not_called()
        self.now += 1800
        for wait in (3600, 7200):
            meta = self.assert_plan(self.plan(idle=True), "underfilled")
            self.now += 10
            self.finish(meta, 0)
            self.now += wait - 1
            self.plan(idle=True).assert_not_called()
            self.now += 1
        meta = self.assert_plan(self.plan(idle=True), "underfilled")
        Path(self.root, "BACKLOG.md").write_text(self.backlog() + "\n# Edited backlog\n")
        self.commit_backlog()
        self.finish(meta, 0)
        self.work = self.dispatcher.next_work()
        self.plan(idle=True).assert_not_called()
        self.now += 1799
        self.plan(idle=True).assert_not_called()
        self.now += 1
        self.assert_plan(self.plan(idle=True), "underfilled")

    def land(self, *lines):
        Path(self.root, "BACKLOG.md").write_text("".join(line + "\n" for line in lines))
        self.commit_backlog()
        self.work = self.dispatcher.next_work()

    def blocked(self):
        lines = [LINE.replace(ITEM, "Foundation/Waiting%d" % n).replace(" -- ", " after=Foundation/Stuck -- ", 1)
                 for n in range(3)]
        self.land(self.stuck, *lines)
        self.loop.memory["planned_at"] = self.work["backlog_hash"]
        self.loop.memory["planned_stuck"] = list(self.work["stuck"])
        return lines

    def test_underfilled_count_survives_landings_that_leave_nothing_runnable(self):
        first, second, third = self.blocked()
        self.plan().assert_not_called()
        start = self.now
        for offset, left in ((300, (second, third)), (900, (third,)), (1500, ())):
            self.now = start + offset
            self.land(self.stuck, *left)
            self.plan().assert_not_called()
        self.now = start + 1799
        self.plan().assert_not_called()
        self.now = start + 1800
        meta = self.assert_plan(self.plan(), "underfilled")
        self.plan(planner_running=True).assert_not_called()
        self.finish(meta, 0)
        self.now += 1
        self.plan().assert_not_called()

    def test_underfilled_landing_sets_a_doubled_wait_back_and_keeps_the_start(self):
        first, second, third = self.blocked()
        self.plan().assert_not_called()
        self.now += 1800
        self.finish(self.assert_plan(self.plan(), "underfilled"), 0)
        start = self.now
        self.now = start + 600
        self.land(self.stuck, second, third)
        self.plan().assert_not_called()
        self.now = start + 1799
        self.plan().assert_not_called()
        self.now = start + 1800
        meta = self.assert_plan(self.plan(), "underfilled")
        self.assertEqual(meta["underfilled_wait"], 1800)

    def test_underfilled_count_starts_anew_when_a_landing_makes_a_line_runnable(self):
        self.blocked()
        self.plan().assert_not_called()
        self.now += 1000
        self.land(self.stuck, LINE)
        self.plan().assert_not_called()
        self.now += 100
        self.land(self.stuck)
        self.plan().assert_not_called()
        self.now += 1799
        self.plan().assert_not_called()
        self.now += 1
        self.assert_plan(self.plan(), "underfilled")

    def test_underfilled_unchanged_backlog_after_a_refill_doubles_the_wait(self):
        self.blocked()
        self.land(self.stuck)
        self.plan().assert_not_called()
        self.now += 1800
        meta = self.assert_plan(self.plan(), "underfilled")
        self.now += 10
        self.finish(meta, 0)
        self.now += 3599
        self.plan().assert_not_called()
        self.now += 1
        self.assertEqual(self.assert_plan(self.plan(), "underfilled")["underfilled_wait"], 3600)

    def test_underfilled_count_starts_anew_when_any_planner_run_ends(self):
        self.blocked()
        self.plan().assert_not_called()
        self.now += 1000
        request = self.queue({"request": "queue the demo"})
        meta = self.assert_plan(self.plan(), "request", requests=[request])
        self.finish(meta, 0)
        ended = self.now
        self.now = ended + 1799
        self.plan().assert_not_called()
        self.now = ended + 1800
        self.assert_plan(self.plan(), "underfilled")

    def test_underfilled_wait_survives_loop_restart_and_appears_in_status(self):
        d = self.dispatcher
        Path(self.root, "BACKLOG.md").write_text(self.stuck + "\n")
        self.commit_backlog()
        self.work = d.next_work()
        self.loop.memory["planned_at"] = self.work["backlog_hash"]
        self.now = time.time()
        with patch.object(d.time, "time", return_value=self.now), patch.object(d, "start") as start:
            self.loop.tick()
        self.assertNotIn(d.PLANNER, [call.args[0] for call in start.call_args_list])
        self.loop = d.Loop()
        self.now += 1799
        self.plan(idle=True).assert_not_called()
        self.now += 1
        meta = self.assert_plan(self.plan(idle=True), "underfilled")
        self.finish(meta, 0)

        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        snapshot = json.loads(status.stdout)
        self.assertEqual(snapshot["planner_underfilled_since"], self.now)
        self.assertEqual(snapshot["planner_underfilled_wait"], 3600)
        self.assertEqual(snapshot["planner_decision"], "nothing-new")
        self.loop = d.Loop()
        self.now += 3599
        self.plan(idle=True).assert_not_called()
        self.now += 1
        self.assert_plan(self.plan(idle=True), "underfilled")

    def test_request_alone_leaves_results_and_stuck_line_waiting(self):
        before = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}})
        request = self.queue({"request": "queue the demo"})
        meta = self.assert_plan(self.plan(), "request", requests=[request])
        during = self.queue({"request": "another request"})
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [before, during])
        self.assertIn(self.stuck, self.backlog().splitlines())

    def watch_starvation(self, found=None):
        d = self.dispatcher
        with patch.object(d.time, "time", return_value=self.now), \
                patch.object(d, "current_load", return_value=dict(room=True, cpu_busy=20)):
            self.loop.watch(found or {}, dict(self.work, runnable=[]), enabled=True)
        self.now += d.TICK_S
        return [row for row in self.events() if row["event"] == "dispatcher-alarm"]

    def queue_stuck_result(self):
        self.loop.memory["planned_stuck"] = []
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.dispatcher.event("item-started", item="Foundation/Stuck", load=dict(room=True, cpu_busy=40))
        return self.queue({"from": "Foundation/Stuck", "forPlanner": {"status": "stuck"}})

    def test_starved_result_starts_one_planner_without_an_alarm(self):
        result = self.queue_stuck_result()
        self.assertEqual(self.watch_starvation(), [])
        meta = self.assert_plan(self.plan(idle=True), "starved", results=[result])
        active = {self.dispatcher.PLANNER: {"alive": True, "meta": meta}}
        self.assertEqual(self.watch_starvation(active), [])
        self.assertEqual(self.watch_starvation(active), [])
        self.finish(meta, 0)
        self.assertEqual(self.watch_starvation(), [])
        self.plan(idle=True).assert_not_called()
        self.assertEqual([row["cause"] for row in self.events() if row["event"] == "planner-started"],
                         ["starved"])

    def test_worker_refusal_and_stuck_result_start_the_planner_once(self):
        d = self.dispatcher
        for refused_step, cause in (("earlier", "starved"), ("final", "request")):
            with self.subTest(refused_step=refused_step):
                with patch.object(d.time, "time", return_value=self.now), \
                        patch.object(d, "tool", return_value=Mock(returncode=0)):
                    d.event("worker-hook-rejection", rejection_id=refused_step, tool="Bash", role="implementer",
                            message="rule message", run_id=refused_step, item=ITEM, step_id=refused_step)
                    self.assertTrue(self.loop.record(ITEM.replace("/", "_"), {
                        "meta": {"id": ITEM, "run_id": refused_step},
                        "result": {"item": ITEM, "status": "stuck", "reason": "worker stopped", "step_id": "final"},
                    }))
                result, = self.loop.inbox()
                alarms = self.watch_starvation()
                requests = [line for line in self.loop.inbox() if "request" in line]
                self.assertEqual([alarm["alarm"]["kind"] for alarm in alarms],
                                 ["worker-hook-rejection"] if cause == "request" else [])
                self.assertEqual([line["alarm_id"] for line in requests], [alarm["alarm_id"] for alarm in alarms])
                meta = self.assert_plan(self.plan(idle=True), cause, requests=requests, results=[result])
                self.finish(meta, 0)
                self.assertEqual(self.loop.inbox(), [])
                self.plan(idle=True).assert_not_called()
        self.assertEqual([row["cause"] for row in self.events() if row["event"] == "planner-started"],
                         ["starved", "request"])

    def test_reason_phrase_alarm_delivers_its_waiting_run(self):
        d = self.dispatcher
        with patch.object(d.time, "time", return_value=self.now), \
                patch.object(d, "tool", return_value=Mock(returncode=0)):
            self.assertTrue(self.loop.record(ITEM.replace("/", "_"), {
                "meta": {"id": ITEM, "run_id": "blocked-run"},
                "result": {"item": ITEM, "status": "blocked", "reason": "Errno 28",
                           "forPlanner": {"status": "blocked"}},
            }))
        result, = self.loop.inbox()
        alarm, = self.watch_starvation()
        self.assertEqual(alarm["alarm"]["kind"], "reason-phrase")
        request, = [line for line in self.loop.inbox() if "request" in line]
        self.assertEqual(request["alarm_id"], alarm["alarm_id"])
        meta = self.assert_plan(self.plan(), "request", requests=[request], results=[result])
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [])
        self.plan(idle=True).assert_not_called()

    def test_missed_starved_start_raises_one_alarm_and_delivers_its_result(self):
        result = self.queue_stuck_result()
        hold = self.loop.memory["hold"]
        hold[self.dispatcher.PLANNER] = self.now + self.dispatcher.PLANNER_HOLD_S
        self.assertEqual(self.watch_starvation(), [])
        self.plan(idle=True).assert_not_called()
        alarm, = self.watch_starvation()
        self.assertEqual(alarm["alarm"]["kind"], "starvation")
        self.assertEqual(alarm["alarm"]["evidence"]["results"], [result["n"]])
        self.assertEqual(alarm["alarm"]["evidence"]["stuck"], [self.stuck])
        self.assertEqual(self.watch_starvation(), [alarm])
        del hold[self.dispatcher.PLANNER]

        request, = [line for line in self.loop.inbox() if "request" in line]
        self.assertEqual(request["alarm_id"], alarm["alarm_id"])
        meta = self.assert_plan(self.plan(idle=True), "request", requests=[request], results=[result])
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [])
        self.assertEqual(self.loop.memory["planned_stuck"], [self.stuck])
        self.assertEqual(self.watch_starvation(), [alarm])
        self.plan(idle=True).assert_not_called()
        self.assertEqual([row["cause"] for row in self.events() if row["event"] == "planner-started"],
                         ["request"])

    def test_result_arriving_during_planner_run_waits_for_ordinary_starved_start(self):
        for cause in ("starved", "request"):
            with self.subTest(cause=cause):
                if cause == "starved":
                    before = self.queue_stuck_result()
                    meta = self.assert_plan(self.plan(idle=True), cause, results=[before])
                else:
                    request = self.queue({"request": "queue the demo"})
                    meta = self.assert_plan(self.plan(idle=True), cause, requests=[request])
                active = {self.dispatcher.PLANNER: {"alive": True, "meta": meta}}
                result = self.queue_stuck_result()
                self.assertGreater(result["n"], meta["inbox_upto"])
                self.assertEqual(self.watch_starvation(active), [])
                self.plan(idle=True, planner_running=True).assert_not_called()
                self.assertEqual(self.watch_starvation(active), [])
                self.finish(meta, 0)
                self.assertEqual(self.watch_starvation(), [])
                followup = self.assert_plan(self.plan(idle=True), "starved", results=[result])
                self.finish(followup, 0)
                self.assertEqual(self.loop.inbox(), [])
                self.assertEqual(self.watch_starvation(), [])
                self.plan(idle=True).assert_not_called()

    def make_review_due(self):
        self.plan().assert_not_called()
        self.now += self.dispatcher.PLANNER_REVIEW_S

    def test_due_review_starts_once_with_period_and_all_waiting_results(self):
        since = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(self.now))
        self.make_review_due()
        first = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}}, self.batch_age)
        second = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        start = self.plan()
        meta = self.assert_plan(start, "review", results=[first, second])
        task = start.call_args.kwargs["stdin"].splitlines()
        self.assertIn(
            f"This is the daily review under PROMPT.md §4.6. The period starts at {since}. "
            "Read these together for the period through this run:", task)
        self.assertIn("ADRs in DECISIONS.md dated in the period.", task)
        self.assertIn("Stuck, blocked and failed results in harness/state/dispatch/events.jsonl.", task)
        self.assertIn(f"Commits from git log --since-as-filter={since} -- harness/ tools/ .claude/ PROMPT.md CLAUDE.md", task)
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [])
        self.plan().assert_not_called()

    def test_daily_review_waits_until_the_deadline(self):
        self.make_review_due()
        self.now -= 1
        self.plan().assert_not_called()

    def test_due_review_waits_while_another_planner_runs(self):
        self.make_review_due()
        self.plan(planner_running=True).assert_not_called()
        self.assert_plan(self.plan(), "review")

    def test_failed_review_retries_same_period_after_hold(self):
        self.make_review_due()
        result = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        meta = self.assert_plan(self.plan(), "review", results=[result])
        self.finish(meta, 1)
        until = self.now + self.dispatcher.PLANNER_HOLD_S
        self.assertEqual(self.dispatcher.planner_review_due(self.loop.memory), until)
        self.now = until - 1
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        self.plan().assert_not_called()
        self.now = until
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        retried = self.assert_plan(self.plan(), "review", results=[result])
        self.assertEqual(retried["review_since"], meta["review_since"])

    def test_review_start_survives_restart_and_status_reports_answer(self):
        self.make_review_due()
        meta = self.assert_plan(self.plan(), "review")
        started = self.now
        self.loop = self.dispatcher.Loop()
        self.assertEqual(self.loop.memory["planner_review"]["started"], started)
        self.finish(meta, 0)
        self.loop = self.dispatcher.Loop()
        self.now += self.dispatcher.PLANNER_REVIEW_S - 1
        self.plan().assert_not_called()
        env = dict(scratch_env(), NASHI_DISPATCH_PLANNER_REVIEW_S="25", TZ="UTC")
        command = ["tools/dispatch", "status"]
        status = subprocess.run(command + ["--json"], cwd=self.root, env=env, capture_output=True, text=True, check=True)
        snapshot = json.loads(status.stdout)
        self.assertEqual(tuple(snapshot[key] for key in
                               ("planner_review_started", "planner_review_due", "planner_review_answer")),
                         (started, started + 25, "done"))
        status = subprocess.run(command, cwd=self.root, env=env, capture_output=True, text=True, check=True)
        stamp = time.strftime("%Y-%m-%d %H:%M:%S UTC", time.gmtime(started))
        self.assertIn(f"planner review: last started {stamp}   next due now", status.stdout.splitlines())
        self.assertIn("planner review answer: done", status.stdout.splitlines())
        self.now += 1
        self.assert_plan(self.plan(), "review")

    def test_invalid_review_answer_preserves_waiting_results(self):
        self.make_review_due()
        result = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        meta = self.assert_plan(self.plan(), "review", results=[result])
        self.finish(meta, 0, output="{}\n")
        self.assertEqual(self.loop.inbox(), [result])
        last = self.events()[-1]
        self.assertEqual((last["event"], last["ok"], last["answer"]),
                         ("planner-ended", False, "invalid planner review answer: expected a nonempty JSON string"))

    def test_invalid_review_interval_fails_with_a_diagnostic(self):
        for value in ("nan", "inf", "-inf", "-1", "0", "typo"):
            with self.subTest(value=value):
                env = dict(scratch_env(), NASHI_DISPATCH_PLANNER_REVIEW_S=value)
                status = subprocess.run(["tools/dispatch", "status"], cwd=self.root, env=env,
                                        capture_output=True, text=True)
                self.assertEqual(status.returncode, 1)
                self.assertEqual(status.stderr, "dispatch: NASHI_DISPATCH_PLANNER_REVIEW_S must be a finite, positive number\n")

    def test_young_results_wait_while_busy(self):
        result = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}}, self.batch_age - 1)
        self.plan().assert_not_called()
        self.assertEqual(self.loop.inbox(), [result])

    def test_oldest_result_at_bound_starts_one_run_with_all_results(self):
        first = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}}, self.batch_age)
        second = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        meta = self.assert_plan(self.plan(), "batch", results=[first, second])
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [])
        self.plan().assert_not_called()

    def test_idle_starts_with_all_results_even_if_the_backlog_hash_matches(self):
        first = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}})
        second = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        self.assert_plan(self.plan(idle=True, worker_running=False), "starved", results=[first, second])

    def test_starved_with_a_live_worker_starts_once_with_all_waiting_results(self):
        first = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}})
        second = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        meta = self.assert_plan(self.plan(idle=True), "starved", results=[first, second])
        self.assertTrue(self.events()[-1]["starved"])
        self.plan(idle=True, planner_running=True).assert_not_called()
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [])
        self.loop = self.dispatcher.Loop()
        self.plan(idle=True).assert_not_called()

    def test_starved_with_a_live_worker_ignores_a_landed_line_without_waiting_results(self):
        self.plan(idle=True).assert_not_called()
        Path(self.root, "BACKLOG.md").write_text(self.stuck + "\n")
        self.commit_backlog()
        self.work = self.dispatcher.next_work()
        self.assertEqual(self.work["runnable"], [])
        self.assertEqual(self.loop.inbox(), [])
        self.plan().assert_not_called()
        self.assert_plan(self.plan(worker_running=False), "starved")

    def test_starved_with_a_live_worker_starts_once_for_a_new_stuck_line(self):
        self.plan(idle=True).assert_not_called()
        self.mark_stuck()
        self.assertEqual(self.work["runnable"], [])
        self.assertEqual(self.loop.inbox(), [])
        meta = self.assert_plan(self.plan(), "starved")
        self.finish(meta, 0)
        self.loop = self.dispatcher.Loop()
        Path(self.root, "BACKLOG.md").write_text("# Backlog\n\n" + self.stuck + "\n")
        self.commit_backlog()
        self.work = self.dispatcher.next_work()
        self.plan().assert_not_called()

    def mark_stuck(self):
        self.stuck = LINE.replace("- [ ]", "- [!]") + " -- stuck: blocked"
        Path(self.root, "BACKLOG.md").write_text(self.stuck + "\n")
        self.commit_backlog()
        self.work = self.dispatcher.next_work()

    def test_starved_with_a_live_worker_retries_a_stuck_line_after_failure(self):
        self.mark_stuck()
        self.assertEqual(self.loop.inbox(), [])
        meta = self.assert_plan(self.plan(), "starved")
        self.finish(meta, 1)
        self.loop = self.dispatcher.Loop()

        self.now += self.dispatcher.PLANNER_HOLD_S - 1
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        self.plan().assert_not_called()

        self.now += 1
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        self.assert_plan(self.plan(), "starved")

    def test_status_shows_starvation_and_planner_decisions_with_a_live_worker(self):
        run = Path(self.dispatcher.RUNS, "worker")
        write(run / "meta.json", json.dumps(dict(id="Foundation/Worker", flow="fix", pid=os.getpid())))
        self.loop.save()
        self.now = time.time()
        self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})

        def assert_status(starved, decision, cause=None):
            status = self.dispatch("status", "--json")
            self.assertEqual(status.returncode, 0, status.stderr)
            snapshot = json.loads(status.stdout)
            expected_runs = [("Foundation/Worker", True)]
            if decision == "running":
                expected_runs.append(("backlog", True))
            self.assertCountEqual([(run["item"], run["alive"]) for run in snapshot["runs"]], expected_runs)
            self.assertEqual((snapshot["starved"], snapshot["planner_decision"]), (starved, decision))
            self.assertEqual(snapshot["planner_cause"], cause)
            self.assertNotIn("planner-started", [event["event"] for event in snapshot["events"]])

        assert_status(False, "waiting-for-batch")
        Path(self.root, "BACKLOG.md").write_text(self.stuck + "\n")
        self.commit_backlog()
        self.work = self.dispatcher.next_work()
        assert_status(True, "starved")
        meta = self.assert_plan(self.plan(), "starved", results=self.loop.inbox())
        planner_meta = Path(self.dispatcher.RUNS, self.dispatcher.PLANNER, "meta.json")
        write(planner_meta, json.dumps(dict(meta, pid=os.getpid())))
        for _ in range(10):
            self.dispatcher.event("item-started")
        assert_status(True, "running", "starved")
        status = self.dispatch("status")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertIn("starved: yes   planner decision: running (starved)", status.stdout.splitlines())
        planner_meta.unlink()
        self.finish(meta, 0)
        assert_status(True, "nothing-new")

    def test_request_has_priority_over_due_results(self):
        result = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}}, self.batch_age)
        request = self.queue({"request": "queue the demo"})
        meta = self.assert_plan(self.plan(), "request", requests=[request])
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [result])
        self.assert_plan(self.plan(), "batch", results=[result])

    def test_failed_planner_preserves_inbox_and_hold_until_it_expires(self):
        result = self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}}, self.batch_age)
        meta = self.assert_plan(self.plan(), "batch", results=[result])
        self.finish(meta, 1)
        request = self.queue({"request": "queue the demo"})
        self.assertEqual(self.loop.inbox(), [result, request])
        until = self.now + self.dispatcher.PLANNER_HOLD_S
        self.assertEqual(self.loop.memory["hold"], {self.dispatcher.PLANNER: until})
        self.now = until - 1
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        self.plan().assert_not_called()
        self.now = until
        with patch.object(self.dispatcher.time, "time", return_value=self.now):
            self.loop.prune_holds(self.work)
        self.assert_plan(self.plan(), "request", requests=[request])

    def test_large_planner_batch_uses_a_snapshot_and_acknowledges_only_selected_entries(self):
        d = self.dispatcher
        units = [["tools/build --build-tests", f"DemoTests.test_{index:04d}_" + "x" * 50]
                 for index in range(1000)]
        result = self.queue({"from": ITEM, "forPlanner": {"failures": {"main": units, "varying": []}}},
                            self.batch_age)
        self.assertGreater(len(json.dumps(result).encode("utf-8")), 65536)
        other = self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        write(Path(self.root, "harness/agent-run"), """#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
assert sys.argv[1:] == ["planner"]
task = sys.stdin.read()
snapshot = Path(os.environ["NASHI_RUN_DIR"], "planner-task.txt")
assert len(task.encode("utf-8")) <= 65536
assert str(snapshot) in task
assert task.endswith("ITEM: backlog\\n")
assert snapshot.stat().st_mode & 0o777 == 0o400
received = [json.loads(line) for line in snapshot.read_text().splitlines() if line.startswith("{")]
Path(os.environ["NASHI_RUN_DIR"], "received.json").write_text(json.dumps(received))
print(json.dumps("done"))
""", 0o755)
        children = []
        popen = subprocess.Popen

        def capture_child(*args, **kwargs):
            child = popen(*args, **kwargs)
            children.append(child)
            return child

        with patch.dict(os.environ, scratch_env(), clear=True), patch.object(d.time, "time", return_value=self.now), \
                patch.object(d.subprocess, "Popen", side_effect=capture_child):
            self.loop.plan({"worker"}, self.work)
        late = self.queue({"request": "later request"})
        run = d.runs()[d.PLANNER]
        self.assertEqual(run["meta"]["inbox_upto"], other["n"])
        child, = [child for child in children if child.pid == run["meta"]["pid"]]
        self.assertEqual(child.wait(timeout=HANG_LIMIT), 0)
        planner = Path(run["dir"])
        self.assertEqual((planner / "exit").read_text().strip(), "0", (planner / "out").read_text())
        self.assertEqual(json.loads((planner / "received.json").read_text()), [result, other])
        self.assertEqual(self.loop.inbox(), [result, other, late])
        with patch.object(d.time, "time", return_value=self.now):
            self.assertTrue(self.loop.record(d.PLANNER, run))
        self.assertEqual(self.loop.inbox(), [late])
        self.assertNotIn(d.PLANNER, self.loop.memory["hold"])

    def test_status_shows_the_oldest_result_deadline_with_an_environment_override(self):
        self.queue({"from": "nightly", "forPlanner": {"status": "failed"}}, 1)
        self.queue({"from": "stuck", "forPlanner": {"status": "stuck"}})
        self.queue({"request": "queue the demo"})
        command = ["tools/dispatch", "status"]
        env = dict(scratch_env(), NASHI_DISPATCH_PLANNER_BATCH_S="25", TZ="UTC")
        status = subprocess.run(command + ["--json"], cwd=self.root, env=env, capture_output=True, text=True, check=True)
        snapshot = json.loads(status.stdout)
        self.assertEqual((snapshot["planner_inbox"], snapshot["planner_results"], snapshot["planner_batch_due"]),
                         (3, 2, self.now - 1 + 25))
        # Shift the artificial timestamps into the future for the human-readable snapshot.
        now = time.time()
        self.now = now + 60
        self.loop.write_inbox([])
        self.queue({"from": "nightly", "forPlanner": {"status": "failed"}})
        status = subprocess.run(command, cwd=self.root, env=env, capture_output=True, text=True, check=True)
        due = time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime(self.now + 25))
        self.assertIn("planner results: 1   batch due: " + due + " UTC", status.stdout.splitlines())

    def test_invalid_batch_age_fails_with_a_diagnostic(self):
        for value in ("nan", "inf", "-inf", "-1", "typo"):
            with self.subTest(value=value):
                env = dict(scratch_env(), NASHI_DISPATCH_PLANNER_BATCH_S=value)
                status = subprocess.run(["tools/dispatch", "status"], cwd=self.root, env=env,
                                        capture_output=True, text=True)
                self.assertEqual(status.returncode, 1)
                self.assertEqual(status.stderr, "dispatch: NASHI_DISPATCH_PLANNER_BATCH_S must be a finite, nonnegative number\n")

    def test_legacy_result_with_no_arrival_time_is_due(self):
        result = {"n": 1, "from": "nightly", "forPlanner": {"status": "failed"}}
        write(Path(self.dispatcher.path("inbox.jsonl")), json.dumps(result) + "\n")
        self.assert_plan(self.plan(), "batch", results=[result])

    def test_planner_skips_bad_lines_and_append_repairs_torn_tail(self):
        request = {"n": 4, "request": "preserve this request"}
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        entry = json.dumps(request).encode() + b"\n"
        inbox.parent.mkdir(parents=True, exist_ok=True)
        inbox.write_bytes(b"\xff\n" + entry + entry + b"{")

        meta = self.assert_plan(self.plan(), "request", requests=[request])
        self.assertEqual(meta["inbox_upto"], 4)
        skipped = [entry["error"].split(":")[:2] for entry in self.events()
                   if entry["event"] == "inbox-line-skipped"]
        self.assertEqual(skipped, [["inbox.jsonl", "1"], ["inbox.jsonl", "3"], ["inbox.jsonl", "4"]])

        added = self.queue({"request": "arrived while planning"})
        self.assertEqual(added["n"], 5)
        self.assertEqual(self.loop.inbox(), [request, added])
        self.finish(meta, 0)
        self.assertEqual(self.loop.inbox(), [added])

    def test_planner_ignores_unreadable_inbox_without_replacing_it(self):
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        target = inbox.with_name(".inbox.jsonl")
        write(target, "preserve")
        inbox.symlink_to(target.name)
        self.loop.memory.pop("planned_at")
        meta = self.assert_plan(self.plan(idle=True, worker_running=False), "starved")
        self.finish(meta, 0)

        self.assertTrue(inbox.is_symlink())
        self.assertEqual(target.read_text(), "preserve")
        self.assertEqual([entry["event"] for entry in self.events()],
                         ["inbox-read-failed", "planner-started", "planner-ended"])

    def test_status_rejects_malformed_and_duplicate_entries(self):
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        entry = '{"n": 1, "request": "first"}\n'
        for data, location in (("{\n", 1), (entry + entry, 2), ('{"n": 1, "request": "first", "arrived": NaN}\n', 1)):
            with self.subTest(data=data):
                write(inbox, data)
                status = self.dispatch("status", "--json")
                self.assertEqual((status.returncode, status.stdout), (1, ""))
                self.assertTrue(status.stderr.startswith(f"dispatch: inbox.jsonl:{location}: "), status.stderr)

    def test_status_accepts_only_a_regular_file_at_the_inbox_path(self):
        inbox = Path(self.dispatcher.path("inbox.jsonl"))
        write(inbox.with_name(".inbox.jsonl"), "{\n")
        write(inbox.with_name("Inbox.jsonl"), "{\n")
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertEqual(json.loads(status.stdout)["planner_inbox"], 0)

        inbox.symlink_to(".inbox.jsonl")
        status = self.dispatch("status", "--json")
        self.assertEqual((status.returncode, status.stdout), (1, ""))
        self.assertIn("inbox.jsonl", status.stderr)
        inbox.unlink()
        os.mkfifo(inbox)
        status = self.dispatch("status", "--json")
        self.assertEqual((status.returncode, status.stdout), (1, ""))
        self.assertIn("inbox.jsonl is not a regular file", status.stderr)
        inbox.unlink()
        inbox.mkdir()
        status = self.dispatch("status", "--json")
        self.assertEqual((status.returncode, status.stdout), (1, ""))
        self.assertIn("inbox.jsonl", status.stderr)


class NightlyHoldTest(Scratch):
    def setUp(self):
        super().setUp()
        Path(self.root, "BACKLOG.md").write_text("# Backlog\n")
        write(os.path.join(self.root, "tools/nightly"), "#!/bin/sh\necho due\n", 0o755)
        git(self.root, "commit", "-qm", "nightly due, no items", "--", "BACKLOG.md", "tools/nightly")
        self.dispatcher = self.load_script("tools/dispatch")
        self.now = 1000
        self.today = "2026-12-11"

    def tick(self, expected, advance=0):
        # Reopen memory on every tick, as if the dispatcher restarted between runs.
        self.now += advance
        strftime = time.strftime

        def dated(form, *when):
            return self.today if form == "%Y-%m-%d" and not when else strftime(form, *when)

        with patch.object(self.dispatcher.time, "time", return_value=self.now), \
                patch.object(self.dispatcher.time, "strftime", side_effect=dated), \
                patch.object(self.dispatcher, "start", return_value=123) as start:
            self.dispatcher.Loop().tick()
        self.assertEqual([call.args[1]["flow"] for call in start.call_args_list], expected)
        return start

    def ended(self, status, reason="", date="2026-12-12"):
        item = "nightly-" + date
        run = Path(self.dispatcher.RUNS, item)
        write(run / "meta.json", json.dumps({"id": item, "flow": "nightly"}))
        if status is not None:
            write(run / "result.json", json.dumps({"item": item, "status": status, "reason": reason}))

    def test_failed_run_is_held_an_hour_and_does_not_hide_starvation_from_the_planner(self):
        self.ended("failed", "record refused")
        start = self.tick(["_planner"])
        self.assertTrue(self.events()[-1]["starved"])
        entry, = self.dispatcher.Loop().inbox()
        self.assertEqual(entry["forPlanner"]["reason"], "record refused")
        self.assertIn(json.dumps(entry), start.call_args.kwargs["stdin"].splitlines())
        def finish_planner(started):
            planner = Path(self.dispatcher.RUNS, self.dispatcher.PLANNER)
            write(planner / "meta.json", json.dumps(started.call_args.args[1]))
            write(planner / "exit", "0")
            write(planner / "out", "No changes.\n")

        finish_planner(start)
        self.tick([], 1)
        refill = self.tick(["_planner"], 3598)
        self.assertEqual(refill.call_args.args[1]["cause"], "underfilled")
        finish_planner(refill)
        self.tick(["nightly"], 1)

    def test_missing_result_also_holds_and_reports_a_reason(self):
        self.ended(None)
        self.tick(["_planner"])
        self.tick(["_planner"], 3599)
        entry, = self.dispatcher.Loop().inbox()
        self.assertEqual(entry["forPlanner"]["reason"], "the run ended without a result")
        self.tick(["nightly", "_planner"], 1)

    def three_failures(self):
        for day in (12, 13, 14):
            self.ended("failed", f"failure {day}", f"2026-12-{day}")
            if day == 14:
                self.tick(["_planner"])
                self.assertIn("dispatcher-alarm", [row["event"] for row in self.events()])
            else:
                self.tick(["_planner"])
            self.today = f"2026-12-{day + 1}"
            self.tick(["_planner"] if day == 14 else ["nightly", "_planner"], 3600)
        self.tick(["_planner"], 86400)
        inbox = self.dispatcher.Loop().inbox()
        self.assertEqual([line["forPlanner"]["reason"] for line in inbox if "forPlanner" in line],
                         ["failure 12", "failure 13", "failure 14"])

    def test_third_failure_waits_for_main_even_with_unchanged_backlog(self):
        self.three_failures()
        git(self.root, "commit", "-qm", "advance main", "--allow-empty")
        self.tick(["nightly", "_planner"])

    def test_release_nightly_ends_the_third_hold_and_resets_the_count(self):
        self.three_failures()
        self.assertEqual(self.dispatch("release", "nightly").returncode, 0)
        self.tick(["nightly", "_planner"])
        self.ended("failed", "again")
        self.tick(["_planner"])
        self.tick(["nightly", "_planner"], 3600)

    def assert_resets_count(self, verdict):
        for reason in ("first", "second"):
            self.ended("failed", reason)
            self.tick(["_planner"])
            self.tick(["nightly", "_planner"], 3600)
        self.ended(verdict)
        self.tick(["nightly", "_planner"])
        self.ended("failed", "again")
        self.tick(["_planner"])
        self.tick(["nightly", "_planner"], 3600)
        inbox = self.dispatcher.Loop().inbox()
        self.assertEqual([line["forPlanner"]["reason"] for line in inbox if "forPlanner" in line],
                         ["first", "second", "again"])

    def test_clean_resets_count(self):
        self.assert_resets_count("clean")

    def test_regressed_resets_count(self):
        self.assert_resets_count("regressed")

    def test_failed_command_with_clean_json_is_a_failure(self):
        write(os.path.join(self.root, "tools/nightly"),
              """#!/bin/sh
if [ "$1" = --due ]; then echo due; exit 0; fi
echo '{"status":"clean"}'
echo 'could not tag' >&2
exit 3
""", 0o755)
        self.ended(None)
        result = self.flow("nightly", {"date": "2026-12-12"})
        self.assertEqual(result["status"], "failed")
        self.tick(["_planner"])
        entry, = self.dispatcher.Loop().inbox()
        self.assertEqual(entry["forPlanner"]["reason"].splitlines()[-1], "could not tag")

    def test_failed_due_check_cannot_start_a_nightly_or_prevent_planning(self):
        write(os.path.join(self.root, "tools/nightly"), "#!/bin/sh\necho due\necho 'bad tag' >&2\nexit 2\n", 0o755)
        self.tick(["_planner"])
        failure, = [e for e in self.events() if e["event"] == "nightly-due-failed"]
        self.assertEqual((failure["exit"], failure["error"]), (2, "bad tag"))


class DispatchScopeTest(Scratch):
    def setUp(self):
        super().setUp()
        self.bin = Path(self.root, ".git/bin")
        self.bin.mkdir()
        self.runner = self.bin / "systemd-run"

    def launch(self, search):
        env = dict(scratch_env(), PATH=search, NASHI_DISPATCH_TICK_S="0.2", TEST_SCOPE="console")
        ran = subprocess.run(["tools/dispatch", "start"], cwd=self.root, env=env, input="",
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.addCleanup(self.stop_detached)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        pid = self.wait_for(lambda e: e["event"] == "dispatcher-started")["pid"]
        self.assertEqual(ran.stdout, f"dispatch: started (pid {pid})\n")
        self.assertEqual(os.getsid(pid), pid)
        return pid, ran.stderr

    def stop_detached(self):
        stopped = self.dispatch("stop")
        self.assertEqual(stopped.returncode, 0, stopped.stderr)
        self.assertFalse(Path(self.root, "harness/state/dispatch/pid").exists())

    def test_loop_and_item_run_in_a_fresh_user_scope_in_the_build_slice(self):
        write(self.runner, """#!/usr/bin/env python3
import json, os, sys
with open(".git/scope", "a") as f:
    print(json.dumps([os.getpid(), sys.argv[1:]]), file=f)
os.environ["TEST_SCOPE"] = "dispatcher"
cmd = sys.argv[sys.argv.index("--") + 1:]
os.execv(cmd[0], cmd)
""", 0o755)
        write(Path(self.root, "harness/run-flow"), """#!/usr/bin/env python3
import fcntl, json, os
from pathlib import Path
run = Path(os.environ["NASHI_RUN_DIR"])
with (run / "meta.lock").open("a") as lock:
    fcntl.flock(lock, fcntl.LOCK_SH)
    meta = json.loads((run / "meta.json").read_text())
parent = os.getppid()
reaper_parent = int(Path(f"/proc/{parent}/stat").read_text().rsplit(")", 1)[1].split()[1])
Path(".git/item-scope").write_text(json.dumps({"flow": os.getpid(), "parent": parent,
    "reaper_parent": reaper_parent, "scope": os.environ["TEST_SCOPE"],
    "registered_flow": meta["pid"], "registered_reaper": meta["reaper"]}))
(run / "result.json").write_text(json.dumps({"item": "Foundation/Demo", "status": "landed"}))
""", 0o755)
        git(self.root, "commit", "-q", "-m", "record the flow's parent and scope", "--", "harness/run-flow")
        pid, note = self.launch(str(self.bin) + os.pathsep + os.environ["PATH"])
        self.assertEqual(note, "")
        with patch.dict(os.environ, PATH=str(self.bin) + os.pathsep + os.environ["PATH"]):
            again = self.dispatch("start")
        self.assertEqual((again.returncode, again.stdout, again.stderr), (0, f"dispatch: already running (pid {pid})\n", ""))
        scope = Path(self.root, ".git/scope")
        self.assertTrue(scope.exists(), "start bypassed systemd-run")
        self.assertEqual(json.loads(scope.read_text()), [
            pid, ["--user", "--scope", "-q", "--slice=nashi.slice", "-p", "OOMPolicy=continue", "-p", "ManagedOOMPreference=avoid", "--",
                  shutil.which("python3"), os.path.join(self.root, "tools/dispatch"), "run"]])
        ended = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual((ended["item"], ended["status"]), (ITEM, "landed"))
        record = json.loads(Path(self.root, ".git/item-scope").read_text())
        started, = [row for row in self.events() if row["event"] == "item-started"]
        self.assertEqual(record["flow"], started["pid"])
        self.assertEqual(record["registered_flow"], started["pid"])
        self.assertEqual(record["parent"], record["registered_reaper"])
        self.assertNotEqual(record["parent"], pid)
        self.assertEqual(record["reaper_parent"], pid)
        self.assertEqual(record["scope"], "dispatcher")

    def test_slow_origin_cleanup_does_not_time_out_the_scope_launch(self):
        write(self.runner, """#!/usr/bin/env python3
import os, sys
with open(".git/scope", "a") as f:
    print(os.getpid(), file=f)
cmd = sys.argv[sys.argv.index("--") + 1:]
os.execv(cmd[0], cmd)
""", 0o755)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        parent = Path(self.root, ".worktrees")
        parent.mkdir()
        env = dict(scratch_env(), PATH=str(self.bin) + os.pathsep + os.environ["PATH"],
                   NASHI_DISPATCH_TICK_S="0.2")
        self.addCleanup(self.stop_detached)
        with (parent / ".origin.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            start = time.monotonic()
            ran = subprocess.run(["tools/dispatch", "start"], cwd=self.root, env=env,
                                 capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual((ran.returncode, ran.stderr), (0, ""))
            pid = json.loads(Path(self.root, "harness/state/dispatch/pid").read_text())
            self.assertEqual(ran.stdout, f"dispatch: started (pid {pid})\n")
            # Cleanup may stay blocked for long after the start has returned.
            time.sleep(max(0, start + 5.5 - time.monotonic()))
            self.assertEqual(Path(self.root, ".git/scope").read_text().splitlines(), [str(pid)])
            self.assertEqual(os.getsid(pid), pid)
            self.assertFalse(any(event["event"] in ("dispatcher-started", "item-started")
                                 for event in self.events()))
        started = self.wait_for(lambda e: e["event"] == "dispatcher-started")
        self.assertEqual(started["pid"], pid)

    def test_failed_startup_cleanup_removes_the_published_pid(self):
        parent = Path(self.root, ".worktrees")
        parent.mkdir()
        start = int(Path(f"/proc/{os.getpid()}/stat").read_text().rsplit(")", 1)[1].split()[19])
        (parent / f".origin-{os.getpid()}-{start + 1}-invalid").touch()
        ran = subprocess.run(["tools/dispatch", "run"], cwd=self.root, env=scratch_env(),
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertNotEqual(ran.returncode, 0)
        self.assertIn("invalid origin directory", ran.stderr)
        self.assertFalse(Path(self.root, "harness/state/dispatch/pid").exists())
        self.assertFalse(any(event["event"] in ("dispatcher-started", "item-started")
                             for event in self.events()))

    def test_no_systemd_run_starts_directly_with_a_note(self):
        for name in ("python3", "git"):
            (self.bin / name).symlink_to(shutil.which(name))
        self.assertEqual(self.dispatch("pause").returncode, 0)
        pid, note = self.launch(str(self.bin))
        self.assertRegex(note, r"^dispatch: systemd-run .*starting in the caller's cgroup\n$")
        self.assertEqual(Path(f"/proc/{pid}/cgroup").read_bytes(), Path("/proc/self/cgroup").read_bytes())

    def test_scope_refused_starts_directly_with_a_note(self):
        write(self.runner, "#!/bin/sh\necho 'no user bus' >&2\nexit 17\n", 0o755)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        pid, note = self.launch(str(self.bin) + os.pathsep + os.environ["PATH"])
        self.assertEqual(note, "dispatch: systemd-run exited 17, starting in the caller's cgroup\n")
        self.assertEqual(Path(self.root, "harness/state/dispatch/daemon.log").read_text(), "no user bus\n")
        self.assertEqual(Path(f"/proc/{pid}/cgroup").read_bytes(), Path("/proc/self/cgroup").read_bytes())

    def test_delayed_scope_launcher_is_killed_and_reaped_before_fallback(self):
        dispatch = self.load_script("tools/dispatch")
        with patch.object(dispatch.subprocess, "Popen") as spawn, patch.object(time, "monotonic", side_effect=[0, 6, dispatch.LAUNCH_LIMIT + 1]), \
                patch.object(time, "sleep") as sleep:
            child = spawn.return_value
            child.poll.return_value = None
            child.wait.return_value = -signal.SIGKILL
            with self.assertRaisesRegex(RuntimeError, "^timed out before the loop wrote its pid"):
                dispatch.launch_loop(["systemd-run"], io.StringIO())
            sleep.assert_called_once_with(0.1)  # six seconds are no delay on a full machine
            child.kill.assert_called_once_with()
            child.wait.assert_called_once_with()

    def test_status_reads_the_cgroup_of_the_loop_pid(self):
        dispatch = self.load_script("tools/dispatch")
        pid = 123
        group = "/user.slice/nashi.slice/run-123.scope"

        def read(file, *args, **kwargs):
            if file == f"/proc/{pid}/cgroup":
                return io.StringIO(f"0::{group}\n")
            return open(file, *args, **kwargs)

        with patch.object(dispatch, "daemon_pid", return_value=pid), patch.object(dispatch, "open", read, create=True):
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(dispatch.status(False), 0)
            self.assertIn("cgroup: " + group, output.getvalue().splitlines())
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(dispatch.status(True), 0)
            self.assertEqual(json.loads(output.getvalue())["dispatcher"], {"pid": pid, "paused": False, "cgroup": group})

    def test_legacy_cgroup_prefers_systemd_then_memory(self):
        dispatch = self.load_script("tools/dispatch")
        memory = "5:memory:/limited\n"
        for data, group in ((memory, "/limited"), (memory + "1:name=systemd:/user.slice/a.scope\n", "/user.slice/a.scope")):
            with self.subTest(data=data), patch.object(dispatch, "open", return_value=io.StringIO(data), create=True):
                self.assertEqual(dispatch.loop_cgroup(123), group)

    def test_unusable_cgroup_fails_with_the_pid_path(self):
        dispatch = self.load_script("tools/dispatch")
        for data in ("", "invalid", "0::relative", "1::/bad", "0::/one\n0::/two\n", "1:memory:/a\n2:memory:/b\n"):
            with self.subTest(data=data), patch.object(dispatch, "open", return_value=io.StringIO(data), create=True):
                with self.assertRaisesRegex(SystemExit, "^dispatch: cannot read /proc/123/cgroup: "):
                    dispatch.loop_cgroup(123)
        with patch.object(dispatch, "open", side_effect=FileNotFoundError("gone"), create=True):
            with self.assertRaisesRegex(SystemExit, "^dispatch: cannot read /proc/123/cgroup: gone$"):
                dispatch.loop_cgroup(123)


class WorkBuildDispatchTest(Scratch):
    """The dispatcher makes the kept work build (harness/first-build.md) with the real
    harness/work_build.py; the checkout's tools/build is a stand-in."""

    BUILD = """#!/usr/bin/env python3
import json, os, sys, time
root = os.path.dirname(os.path.dirname(os.getcwd()))
with open(os.path.join(root, "builds"), "a") as f:
    f.write("%d %s\\n" % (os.getpid(), os.getcwd()))
while os.path.exists(os.path.join(root, "slow")):
    time.sleep(0.05)
print(json.dumps({"kept": True, "every": False, "interface_differences": ["UIKit"] if os.path.exists(os.path.join(root, "differ")) else []}))
"""

    def setUp(self):
        super().setUp()
        write(Path(self.root, "toolchain/build"), "", 0o755)
        write(Path(self.root, "tools/build"), self.BUILD, 0o755)
        # No item starts, for want of a place and not of CPUs.
        self.load(cpu_busy=10)
        write(Path(self.root, ".gitignore"), Path(self.root, ".gitignore").read_text() + "builds\nslow\ndiffer\n")
        git(self.root, "add", "toolchain/build", "tools/build", "tools/load", ".gitignore")
        git(self.root, "commit", "-qm", "a build", "--", "toolchain/build", "tools/build", "tools/load", ".gitignore")

    def load(self, cpu_busy, memory_short=False):
        answer = json.dumps({"room": False, "cpu_busy": cpu_busy, "memory_short": memory_short})
        write(Path(self.root, "tools/load"), "#!/bin/sh\necho '%s'\n" % answer, 0o755)

    def builds(self):
        path = Path(self.root, "builds")
        return [line.split() for line in path.read_text().splitlines()] if path.exists() else []

    def until(self, what):
        end = time.time() + HANG_LIMIT
        while not what():
            self.assertLess(time.time(), end, self.events())
            time.sleep(0.05)

    def count(self, name):
        return sum(e["event"] == name for e in self.events())

    def test_one_build_of_the_newest_tip_in_its_own_checkout_and_differences_reach_the_planner(self):
        Path(self.root, "differ").touch()
        self.start()
        ended = self.wait_for(lambda e: e["event"] == "work-build-ended")
        self.assertEqual((ended["kept"], ended["commit"]), (True, git(self.root, "rev-parse", "main").strip()))
        self.assertEqual([where for _, where in self.builds()], [str(Path(self.root, ".worktrees/_work-build"))])
        self.until(lambda: any(row["event"] == "planner-started" for row in self.events()))
        self.until(lambda: any(c["role"] == "planner" for c in self.calls()))
        self.assertIn("UIKit", next(c["task"] for c in self.calls() if c["role"] == "planner"))
        Path(self.root, "differ").unlink()
        Path(self.root, "slow").touch()
        for number in (1, 2, 3):
            write(Path(self.root, "conformance/more"), str(number))
            git(self.root, "add", "conformance/more")
            git(self.root, "commit", "-qm", "landing", "--", "conformance/more")
            if number == 1:
                self.until(lambda: len(self.builds()) == 2)
        Path(self.root, "slow").unlink()
        newest = git(self.root, "rev-parse", "main").strip()
        self.wait_for(lambda e: e["event"] == "work-build-ended" and e["commit"] == newest)
        # Two landings during a build left one more to make, not two.
        self.assertEqual(len(self.builds()), 3)

    def test_pause_and_stop_end_the_build_and_resume_makes_it(self):
        Path(self.root, "slow").touch()
        self.start()
        self.until(lambda: len(self.builds()) == 1)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.wait_for(lambda e: e["event"] == "work-build-stopped")
        self.assertFalse(alive(int(self.builds()[0][0])))
        self.assertEqual(self.dispatch("resume").returncode, 0)
        self.until(lambda: len(self.builds()) == 2)
        self.stop()
        self.assertFalse(alive(int(self.builds()[1][0])))
        self.assertEqual((self.count("work-build-stopped"), self.count("work-build-ended")), (2, 0))

    def test_an_item_that_finds_the_memory_short_ends_the_build(self):
        Path(self.root, "slow").touch()
        self.start()
        self.until(lambda: len(self.builds()) == 1)
        self.load(cpu_busy=10, memory_short=True)
        self.wait_for(lambda e: e["event"] == "work-build-stopped")
        self.assertFalse(alive(int(self.builds()[0][0])))
        time.sleep(1)
        self.assertEqual(len(self.builds()), 1)
        self.load(cpu_busy=10)
        self.until(lambda: len(self.builds()) == 2)

    def test_with_the_cpus_full_a_build_starts_and_goes_on_past_a_landing(self):
        self.load(cpu_busy=95)
        Path(self.root, "slow").touch()
        tip = git(self.root, "rev-parse", "main").strip()
        self.start()
        self.until(lambda: len(self.builds()) == 1)
        write(Path(self.root, "conformance/more"), "1")
        git(self.root, "add", "conformance/more")
        git(self.root, "commit", "-qm", "landing", "--", "conformance/more")
        # Two ticks that see the new tip and the full CPUs.
        time.sleep(2)
        self.assertTrue(alive(int(self.builds()[0][0])))
        Path(self.root, "slow").unlink()
        ended = self.wait_for(lambda e: e["event"] == "work-build-ended")
        self.assertEqual((ended["kept"], ended["commit"]), (True, tip))
        self.assertEqual(self.count("work-build-stopped"), 0)
        # Then the newest tip is due.
        newest = git(self.root, "rev-parse", "main").strip()
        self.wait_for(lambda e: e["event"] == "work-build-ended" and e["commit"] == newest)


def alive(pid):
    try:
        with open("/proc/%d/stat" % pid) as f:
            return f.read().rpartition(")")[2].split()[0] != "Z"
    except FileNotFoundError:
        return False


class DispatchReplaceTest(Scratch):
    def setUp(self):
        super().setUp()
        self.script = Path(self.root, "tools/dispatch")
        self.state = Path(self.root, "harness/state")
        self.source = self.script.read_text()
        self.original = self.install("old")

    def install(self, version, extra=""):
        # Count completed ticks in memory after the tick's own save.
        code = f'''
class Loop(Loop):
    def tick(self):
        super().tick()
        self.memory["ticks"] = self.memory.get("ticks", 0) + 1
        event("test-tick", version={version!r}, n=self.memory["ticks"], pid=os.getpid(),
              argv=sys.argv, group=loop_cgroup(os.getpid()))
'''
        entry = 'if __name__ == "__main__":'
        updated = self.source.replace(entry, code + extra + "\n" + entry)
        replacement = self.script.with_suffix(".new")
        write(replacement, updated, 0o755)
        stamp = self.script.stat().st_mtime_ns
        os.utime(replacement, ns=(stamp, stamp))
        replacement.replace(self.script)
        return self.version()

    def version(self):
        others = [Path(self.root, "harness", name).read_bytes() for name in ("dispatch_watch.py", "work_build.py")]
        return hashlib.sha256(b"\0".join([self.script.read_bytes(), *others])).hexdigest()

    def tick(self, version, minimum=1):
        tick = self.wait_for(lambda e: e["event"] == "test-tick" and e["version"] == version
                             and e["n"] >= minimum)
        self.assertEqual(tick["pid"], self.daemon.pid)
        self.assertEqual(json.loads((self.state / "dispatch/pid").read_text()), self.daemon.pid)
        self.assertEqual(tick["argv"], [str(self.script), "run"])
        return tick

    def test_no_item_starts_while_a_service_is_at_its_usage_limit(self):
        git(self.root, "commit", "-qm", "count ticks", "--", "tools/dispatch")
        for harness in ("codex", "claude"):
            write(self.state / ("usage-limit-" + harness), "You've hit your usage limit.\n")
        self.start()
        self.tick("old", 3)
        self.assertEqual([e["harness"] for e in self.events() if e["event"] == "usage-limit-reached"], ["claude", "codex"])
        status = self.dispatch("status").stdout
        self.assertIn("usage limit of codex: no item is started until it ends: You've hit your usage limit.\n", status)
        (self.state / "usage-limit-codex").unlink()
        self.wait_for(lambda e: e["event"] == "usage-limit-over" and e["harness"] == "codex")
        self.tick("old", max((e["n"] for e in self.events() if e["event"] == "test-tick"), default=0) + 2)
        self.assertFalse(any(e["event"] == "item-started" for e in self.events()))
        # Nobody has met this limit for longer than a waiting step would leave it.
        os.utime(self.state / "usage-limit-claude", (time.time() - 1600,) * 2)
        self.wait_for(lambda e: e["event"] == "item-started")
        self.assertTrue(any(e["event"] == "usage-limit-over" and e["harness"] == "claude" for e in self.events()))

    def dispatch(self, *args):
        return subprocess.run([str(self.script), *args], cwd=self.root, env=scratch_env(), capture_output=True, text=True)

    def test_the_items_of_a_deferred_milestone_wait_until_its_time(self):
        write(Path(self.root, "BACKLOG.md"), "# Backlog\n\n## M5 Now\n\n- [ ] fix harness/demo -- mend the demo\n\n## M6 Next\n\n" + LINE
              + "\n- [ ] fix harness/trial -- try the demo\n")
        git(self.root, "commit", "-qm", "two milestones", "--", "BACKLOG.md", "tools/dispatch")
        for bad in (("defer", "6"), ("defer", "6", "soon"), ("defer", "6", "2020-01-01T00:00"), ("defer", "x", "2099-01-01T00:00")):
            self.assertNotEqual(self.dispatch(*bad).returncode, 0, bad)
        self.assertEqual(self.dispatch("defer", "6", "2099-01-02T03:04").returncode, 0)
        self.assertIn("deferred: items of M6 and later, until 2099-01-02 03:04\n", self.dispatch("status").stdout)
        self.start()
        self.wait_for(lambda e: e["event"] == "item-started" and e["item"] == "harness/demo")
        self.tick("old", max((e["n"] for e in self.events() if e["event"] == "test-tick"), default=0) + 2)
        self.assertEqual({e["item"] for e in self.events() if e["event"] == "item-started"}, {"harness/demo"})
        # The time passes: nothing has to be lifted by hand.
        control = self.state / "dispatch/control.json"
        row = json.loads(control.read_text())
        self.assertEqual(row["defer"]["milestone"], 6)
        row["defer"]["until"] = time.time() - 1
        control.write_text(json.dumps(row))
        self.wait_for(lambda e: e["event"] == "item-started" and e["item"] == ITEM)
        self.assertNotIn("deferred:", self.dispatch("status").stdout)

    def test_a_deferral_leaves_earlier_milestones_and_ends_by_hand(self):
        self.assertEqual(self.dispatch("defer", "6", "2099-01-02T03:04").returncode, 0)
        self.assertEqual(self.dispatch("defer", "off").returncode, 0)
        self.assertNotIn("defer", json.loads((self.state / "dispatch/control.json").read_text()))
        self.assertEqual(self.dispatch("defer", "6", "2099-01-02T03:04").returncode, 0)
        git(self.root, "commit", "-qm", "count ticks", "--", "tools/dispatch")
        self.start()
        self.wait_for(lambda e: e["event"] == "item-started" and e["item"] == ITEM)

    def test_replacement_keeps_the_running_item_and_records_it_once(self):
        write(Path(self.root, "harness/run-flow"), """#!/bin/sh
set -e
remaining=2400
while [ ! -f .git/finish ]; do
    [ "$remaining" -gt 0 ] || exit 1
    remaining=$((remaining - 1))
    sleep 0.05
done
echo '{"item":"Foundation/Demo","status":"landed"}' > "$NASHI_RUN_DIR/result.json"
""", 0o755)
        git(self.root, "commit", "-qm", "hold the result", "--", "harness/run-flow", "tools/dispatch")
        self.start()
        started = self.wait_for(lambda e: e["event"] == "item-started")
        old = self.tick("old")
        with open(Path(self.root, ".git/nashi-main.lock"), "w") as main:
            fcntl.flock(main, fcntl.LOCK_EX)
            updated = self.install("new")
            git(self.root, "commit", "-qm", "change dispatcher", "--", "tools/dispatch")
            last = max(e["n"] for e in self.events() if e["event"] == "test-tick")
            self.tick("old", last + 2)
        new = self.tick("new")
        self.assertEqual(old["group"], new["group"])
        ticks = [e for e in self.events() if e["event"] == "test-tick" and e["version"] == "old"]
        self.assertEqual(new["n"], ticks[-1]["n"] + 1)
        with open(self.state / "dispatch/lock") as lock, self.assertRaises(BlockingIOError):
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        Path(self.root, ".git/finish").touch()
        self.wait_for(lambda e: e["event"] == "item-ended")
        self.stop()
        self.assertEqual(self.daemon.returncode, 0)
        events = self.events()
        self.assertEqual([(e["old"], e["new"]) for e in events if e["event"] == "dispatcher-replacing"],
                         [(self.original, updated)])
        self.assertEqual([e["item"] for e in events if e["event"] == "item-started"], [ITEM])
        self.assertEqual([(e["item"], e["status"]) for e in events if e["event"] == "item-ended"],
                         [(ITEM, "landed")])
        archived, = (self.state / "history").glob("Foundation_Demo.*/meta.json")
        self.assertEqual(json.loads(archived.read_text())["pid"], started["pid"])
        self.assertNotIn(ITEM, self.backlog())

    def test_syntax_error_is_reported_once_and_the_next_edit_runs(self):
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.start()
        self.tick("old")
        broken = self.install("bad", "if :\n")
        failure = self.wait_for(lambda e: e["event"] == "dispatcher-replace-failed")
        self.assertEqual(failure["new"], broken)
        self.assertEqual(failure["error"].split(":", 1)[0], "SyntaxError")
        events = self.events()
        last = max(e["n"] for e in events if e["event"] == "test-tick")
        self.tick("old", last + 2)
        updated = self.install("fixed")
        self.tick("fixed")
        self.stop()
        self.assertEqual(self.daemon.returncode, 0)
        self.assertEqual([e for e in self.events() if e["event"] == "dispatcher-replace-failed"], [failure])
        self.assertEqual([(e["old"], e["new"]) for e in self.events() if e["event"] == "dispatcher-replacing"],
                         [(self.original, updated)])

    def test_replacement_reloads_changed_alarm_detectors(self):
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.start()
        self.tick("old")
        watcher = Path(self.root, "harness/dispatch_watch.py")
        watcher.write_text(watcher.read_text() + "\n# Change to alarm detectors\n")
        replacement = self.wait_for(lambda e: e["event"] == "dispatcher-replacing")
        self.assertEqual((replacement["old"], replacement["new"]), (self.original, self.version()))
        self.tick("old", 2)
        self.stop()
        self.assertEqual(self.daemon.returncode, 0)

    def check_stop_during_replacement(self, hook, replacements):
        self.install("old", hook)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.start()
        self.tick("old")
        self.install("new")
        outcome = self.wait_for(lambda e: e["event"] == "dispatcher-stopped" or
                                (e["event"] == "test-tick" and e["version"] == "new"))
        self.assertEqual(outcome["event"], "dispatcher-stopped")
        self.assertEqual(self.daemon.wait(timeout=HANG_LIMIT), 0)
        self.assertFalse((self.state / "dispatch/pid").exists())
        self.assertEqual([e["event"] for e in self.events() if e["event"].startswith("dispatcher-")],
                         ["dispatcher-started", *replacements, "dispatcher-stopped"])

    def test_stop_during_compile_cancels_replacement(self):
        self.check_stop_during_replacement("""
import builtins
def compile(*args):
    result = builtins.compile(*args)
    os.kill(os.getpid(), signal.SIGTERM)
    return result
""", [])

    def test_interrupt_at_exec_stops_before_the_next_tick(self):
        self.check_stop_during_replacement("""
real_exec = os.execv
def interrupt_then_exec(*args):
    os.kill(os.getpid(), signal.SIGINT)
    real_exec(*args)
os.execv = interrupt_then_exec
""", ["dispatcher-replacing"])

    def test_failed_exec_delivers_pending_stop_to_the_old_loop(self):
        self.check_stop_during_replacement("""
def stop_then_fail(*args):
    os.kill(os.getpid(), signal.SIGTERM)
    raise OSError("exec failed")
os.execv = stop_then_fail
""", ["dispatcher-replacing", "dispatcher-replace-failed"])

    def test_replacement_opens_only_the_exact_regular_script_and_lock(self):
        dispatcher = self.load_script("tools/dispatch")
        self.script.rename(self.script.with_name("Dispatch"))
        self.script.with_name(".dispatch").write_text(self.source)
        with self.assertRaises(FileNotFoundError):
            dispatcher.dispatch_sources()
        real_open = os.open

        def nonblocking(name, flags):
            self.assertTrue(flags & os.O_NONBLOCK)
            return real_open(name, flags)

        for file, mode in ((self.script, "rb"), (Path(dispatcher.MAIN_LOCK), "a")):
            with self.subTest(file=file):
                file.symlink_to(self.script.with_name("Dispatch"))
                with self.assertRaises(OSError), dispatcher.regular_file(file, mode):
                    self.fail("followed symlink")
                file.unlink()
                file.mkdir()
                with self.assertRaises(IsADirectoryError), dispatcher.regular_file(file, mode):
                    self.fail("opened directory")
                file.rmdir()
                os.mkfifo(file)
                with patch.object(os, "open", nonblocking), self.assertRaises(OSError), dispatcher.regular_file(file, mode):
                    self.fail("opened FIFO")


class DispatchTest(Scratch):
    def test_startup_removes_only_dead_origin_checkouts(self):
        parent = Path(self.root, ".worktrees")
        owner = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(%d)" % HANG_LIMIT])
        dead_start = Path(f"/proc/{owner.pid}/stat").read_text().rsplit(")", 1)[1].split()[19]
        owner.terminate()
        owner.wait(timeout=HANG_LIMIT)
        start = Path(f"/proc/{os.getpid()}/stat").read_text().rsplit(")", 1)[1].split()[19]
        live = parent / f".origin-{os.getpid()}-{start}-live" / "main"
        for startup in ("failure-origin", "dispatch"):
            with self.subTest(startup=startup):
                stale = parent / f".origin-{owner.pid}-{dead_start}-stale" / "main"
                git(self.root, "worktree", "add", "--detach", str(stale), "main")
                git(self.root, "worktree", "lock", str(stale))
                missing = parent / f".origin-{owner.pid}-{dead_start}-missing" / "main"
                git(self.root, "worktree", "add", "--detach", str(missing), "main")
                shutil.rmtree(missing.parent)
                half = parent / f".origin-{owner.pid}-{dead_start}-half" / "main"
                git(self.root, "worktree", "add", "--detach", str(half), "main")
                (half / ".git").unlink()
                abandoned = parent / f".origin-{owner.pid}-{dead_start}-abandoned"
                abandoned.mkdir()
                if not live.exists():
                    git(self.root, "worktree", "add", "--detach", str(live), "main")
                if startup == "failure-origin":
                    result = subprocess.run(["harness/failure-origin"], cwd=self.root, env=scratch_env(),
                                            capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertIn("usage:", result.stderr)
                else:
                    self.assertEqual(self.dispatch("pause").returncode, 0)
                    self.start()
                    self.wait_for(lambda e: e["event"] == "dispatcher-started")
                    self.stop()
                listed = git(self.root, "worktree", "list", "--porcelain")
                self.assertFalse(stale.parent.exists())
                self.assertNotIn(str(stale), listed)
                self.assertNotIn(str(missing), listed)
                self.assertNotIn(str(half), listed)
                self.assertFalse(half.parent.exists())
                self.assertFalse(abandoned.exists())
                self.assertTrue(live.is_dir())
                self.assertIn(str(live), listed)

    def test_startup_cleans_legacy_checkouts_and_preserves_live_replay(self):
        parent = Path(self.root, ".worktrees")
        live = parent / ".origin-live1234" / "main"
        git(self.root, "worktree", "add", "--detach", str(live), "main")
        user = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(%d)" % HANG_LIMIT], cwd=live)
        for startup in ("failure-origin", "dispatch"):
            with self.subTest(startup=startup):
                stale = parent / ".origin-stale123" / "main"
                half = parent / ".origin-half1234" / "main"
                for tree in (stale, half):
                    git(self.root, "worktree", "add", "--detach", str(tree), "main")
                (half / ".git").unlink()
                if startup == "failure-origin":
                    result = subprocess.run(["harness/failure-origin"], cwd=self.root, env=scratch_env(),
                                            capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertIn("usage:", result.stderr)
                else:
                    self.assertEqual(self.dispatch("pause").returncode, 0)
                    self.start()
                    self.wait_for(lambda e: e["event"] == "dispatcher-started")
                    self.stop()
                listed = git(self.root, "worktree", "list", "--porcelain")
                for tree in (stale, half):
                    self.assertFalse(tree.parent.exists())
                    self.assertNotIn(str(tree), listed)
                self.assertEqual(user.poll(), None)
                self.assertTrue(live.is_dir())
                self.assertIn(str(live), listed)
        user.terminate()
        user.wait(timeout=HANG_LIMIT)
        result = subprocess.run(["harness/failure-origin"], cwd=self.root, env=scratch_env(),
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertIn("usage:", result.stderr)
        self.assertFalse(live.parent.exists())
        self.assertNotIn(str(live), git(self.root, "worktree", "list", "--porcelain"))

    def test_legacy_owner_is_protected_before_the_replay_worker_starts(self):
        parent = Path(self.root, ".worktrees")
        stale = parent / ".origin-stale123" / "main"
        live = parent / ".origin-live1234" / "main"
        git(self.root, "worktree", "add", "--detach", str(stale), "main")
        # Process start timestamps have clock-tick precision.
        time.sleep(2 / os.sysconf("SC_CLK_TCK"))
        script = Path(self.root, "harness/failure-origin")
        original = script.read_bytes()
        write(script, """#!/usr/bin/env python3
from pathlib import Path
import subprocess, time
subprocess.run(["git", "worktree", "add", "--detach",
                str(Path.cwd() / ".worktrees/.origin-live1234/main"), "main"], check=True)
Path(".git/legacy-ready").touch()
time.sleep(HANG_LIMIT)
""".replace("HANG_LIMIT", str(HANG_LIMIT)), 0o755)
        owner = subprocess.Popen([str(script)], cwd=self.root, stdout=subprocess.DEVNULL,
                                 stderr=subprocess.DEVNULL)
        ready = Path(self.root, ".git/legacy-ready")
        deadline = time.monotonic() + HANG_LIMIT
        while not ready.exists() and time.monotonic() < deadline:
            time.sleep(0.01)
        self.assertTrue(ready.exists())
        script.write_bytes(original)
        result = subprocess.run(["harness/failure-origin"], cwd=self.root, env=scratch_env(),
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertIn("usage:", result.stderr)
        listed = git(self.root, "worktree", "list", "--porcelain")
        self.assertFalse(stale.parent.exists())
        self.assertNotIn(str(stale), listed)
        self.assertTrue(live.is_dir())
        self.assertIn(str(live), listed)
        self.assertIsNone(owner.poll())
        owner.terminate()
        owner.wait(timeout=HANG_LIMIT)

    def test_cancel_reports_origin_cleanup_git_failure(self):
        dispatcher = self.load_script("tools/dispatch")
        dispatcher.write_json(dispatcher.path("control.json"), {"paused": True, "cancel": [ITEM]})
        loop = dispatcher.Loop()
        failed = subprocess.CalledProcessError(1, ["git", "worktree", "remove"])
        with patch.object(dispatcher, "cleanup_origins", side_effect=failed):
            loop.tick()
        self.assertEqual(dispatcher.read_json(dispatcher.path("control.json"), {})["cancel"], [ITEM])
        events = self.events()
        failure, = [event for event in events if event["event"] == "cancel-failed"]
        self.assertEqual((failure["item"], failure["error"]),
                         (ITEM, "cannot clean temporary checkouts: git exited 1"))
        self.assertFalse(any(event["event"] == "item-cancelled" for event in events))

    def test_origin_cleanup_rejects_non_directory_owned_entries(self):
        parent = Path(self.root, ".worktrees")
        parent.mkdir()
        entry = parent / ".origin-1-0-invalid"
        target = parent / "untouched"
        target.mkdir()
        for kind in ("file", "symlink", "fifo"):
            with self.subTest(kind=kind):
                if kind == "file":
                    entry.touch()
                elif kind == "symlink":
                    entry.symlink_to(target)
                else:
                    os.mkfifo(entry)
                result = subprocess.run(["harness/failure-origin"], cwd=self.root, env=scratch_env(),
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 2)
                self.assertIn("cannot clean temporary checkouts", result.stderr)
                self.assertTrue(os.path.lexists(entry))
                self.assertTrue(target.is_dir())
                entry.unlink()

    def exercise_shared_oracle(self, cancel, starting=False):
        request = Path(self.root, "harness/oracle-request")
        shutil.copy2(Path(HARNESS, "oracle-request"), request)
        write(Path(self.root, "harness/oracle-daemon"), """#!/usr/bin/env python3
import fcntl, json, os, time
from pathlib import Path
root = Path.cwd()
lock = (root / "harness/state/oracle.lock").open("a+")
try:
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    raise SystemExit(0)
ready = root / ".git/oracle-ready"
pending = ready.with_suffix(".tmp")
pending.write_text(str(os.getpid()))
pending.rename(ready)
while True:
    if (root / ".git/oracle-release").exists():
        for job in sorted((root / "oracle" / "queue").glob("*.json")):
            result = root / "oracle" / "results" / job.name
            temp = result.with_suffix(".tmp")
            temp.write_text(json.dumps({"ok": True, "daemon_pid": os.getpid()}))
            temp.rename(result)
            job.unlink()
    time.sleep(0.02)
""", 0o755)
        release = Path(self.root, ".git/oracle-release")
        start_release = Path(self.root, ".git/oracle-start-release")
        if starting:
            write(Path(self.root, "harness/env.sh"), """printf '%s' "$$" > .git/oracle-starting.tmp
mv .git/oracle-starting.tmp .git/oracle-starting
while [ ! -e .git/oracle-start-release ]; do sleep 0.02; done
""")
        if not cancel:
            release.touch()
        dispatcher = self.load_script("tools/dispatch")
        slug = ITEM.replace("/", "_")
        argv = [str(request), "--kind", "ping", "--timeout", str(HANG_LIMIT)]
        wrapper = Path(self.root, "harness/with-oracle")
        write(wrapper, """#!/usr/bin/env python3
from pathlib import Path
import subprocess, sys
child = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(HANG_LIMIT)"], start_new_session=True)
Path(".git/oracle-item-child").write_text(str(child.pid))
raise SystemExit(subprocess.run(sys.argv[1:]).returncode)
""".replace("HANG_LIMIT", str(HANG_LIMIT)), 0o755)
        children = []
        popen = subprocess.Popen

        def capture_child(*args, **kwargs):
            child = popen(*args, **kwargs)
            children.append(child)
            return child

        with patch.object(dispatcher.subprocess, "Popen", side_effect=capture_child):
            pid = dispatcher.start(slug, {"id": ITEM, "flow": "fix"}, [str(wrapper), *argv])
        reaper, = children
        ready = Path(self.root, ".git/oracle-starting" if starting else ".git/oracle-ready")
        deadline = time.monotonic() + HANG_LIMIT
        while not ready.exists() and time.monotonic() < deadline:
            time.sleep(0.01)
        daemon = int(ready.read_text())
        detached = int(Path(self.root, ".git/oracle-item-child").read_text())
        run = dispatcher.runs()[slug]
        if cancel:
            self.assertTrue(run["alive"])
            self.assertEqual(os.getpgid(detached), detached)
            dispatcher.Loop().cancel_item(ITEM, run)
            self.assertFalse(any(event["event"] == "cancel-failed" for event in self.events()))
            self.assertTrue(any(event["event"] == "item-cancelled" for event in self.events()))
            release.touch()
        else:
            deadline = time.monotonic() + HANG_LIMIT
            while dispatcher.runs()[slug]["alive"] and time.monotonic() < deadline:
                time.sleep(0.01)
            self.assertFalse(dispatcher.runs()[slug]["alive"])
            output = Path(run["dir"], "out").read_text()
            self.assertEqual(json.loads(output), {"ok": True, "daemon_pid": daemon})
        self.assertEqual(reaper.wait(timeout=HANG_LIMIT), 143 if cancel else 0)
        for process in (pid, detached):
            with self.assertRaises(ProcessLookupError):
                os.kill(process, 0)
        self.assertTrue(dispatcher.alive(daemon))
        if starting:
            start_release.touch()
            ready = Path(self.root, ".git/oracle-ready")
            deadline = time.monotonic() + HANG_LIMIT
            while not ready.exists() and time.monotonic() < deadline:
                time.sleep(0.01)
            self.assertEqual(int(ready.read_text()), daemon)
        # A second client must get a response from the same daemon, not a replacement.
        second = subprocess.run(argv, cwd=self.root, env=scratch_env(), capture_output=True,
                                text=True, timeout=HANG_LIMIT)
        self.assertEqual((second.returncode, second.stderr), (0, ""))
        self.assertEqual(json.loads(second.stdout), {"ok": True, "daemon_pid": daemon})
        self.assertTrue(dispatcher.alive(daemon))

    def test_oracle_service_survives_normal_item_end(self):
        self.exercise_shared_oracle(cancel=False)

    def test_oracle_service_survives_item_cancellation(self):
        self.exercise_shared_oracle(cancel=True)

    def test_oracle_service_startup_survives_item_cancellation(self):
        self.exercise_shared_oracle(cancel=True, starting=True)

    def test_cancel_reaps_a_child_that_started_its_own_session(self):
        write(Path(self.root, "harness/run-flow"), """#!/usr/bin/env python3
import os, signal, time
from pathlib import Path
if os.fork() == 0:
    os.setsid()
    signal.signal(signal.SIGTERM, signal.SIG_IGN)
    pending = Path(".git/detached-child.tmp")
    pending.write_text(str(os.getpid()))
    pending.rename(".git/detached-child")
while True:
    time.sleep(0.1)
""", 0o755)
        self.start()
        started = self.wait_for(lambda e: e["event"] == "item-started")
        pidfile = Path(self.root, ".git/detached-child")
        deadline = time.monotonic() + HANG_LIMIT
        while not pidfile.exists() and time.monotonic() < deadline:
            time.sleep(0.01)
        pid = int(pidfile.read_text())
        self.assertEqual(os.getpgid(pid), pid)
        self.stop()
        self.assertEqual(os.getpgid(pid), pid)
        self.start()
        self.assertEqual(self.dispatch("cancel", ITEM).returncode, 0)
        self.wait_for(lambda e: e["event"] == "item-cancelled", seconds=HANG_LIMIT)
        for process in (started["pid"], pid):
            with self.assertRaises(ProcessLookupError):
                os.kill(process, 0)

    def test_failed_park_leaves_the_conflict_result_pending(self):
        dispatcher = self.load_script("tools/dispatch")
        loop = dispatcher.Loop()
        run = {"meta": {"flow": "fix", "id": ITEM}, "result": {"status": "conflict-limit", "item": ITEM}}
        failed = subprocess.CompletedProcess(["harness/item", "park", ITEM], 1, "", "worktree busy\n")
        with patch.object(dispatcher, "tool", return_value=failed) as tool:
            self.assertFalse(loop.record(ITEM.replace("/", "_"), run))
        tool.assert_called_once_with("harness/item", "park", ITEM)
        event, = self.events()
        self.assertEqual((event["event"], event["item"], event["error"]),
                         ("record-failed", ITEM, "harness/item park exited 1: worktree busy"))
        self.assertEqual((loop.memory["fails"], loop.memory["hold"]), ({}, {}))

    def test_cleanup_reaps_a_writing_flow_and_its_detached_child_before_removal(self):
        write(os.path.join(self.root, "harness/run-flow"), """#!/usr/bin/env python3
import os, signal, time
if os.fork() == 0:
    os.setsid()
    signal.signal(signal.SIGTERM, signal.SIG_IGN)
with open(".git/writers", "a") as log:
    for _ in range(100 * HANG_LIMIT):
        if not os.path.exists(log.name):
            break
        print(os.getpid(), file=log, flush=True)
        time.sleep(0.01)
""".replace("HANG_LIMIT", str(HANG_LIMIT)), 0o755)
        log = Path(self.root, ".git/writers")

        def writers_since(offset):
            deadline = time.monotonic() + HANG_LIMIT
            while time.monotonic() < deadline:
                if log.exists():
                    writers = set(map(int, log.read_bytes()[offset:].splitlines()))
                    if len(writers) == 2:
                        return writers
                time.sleep(0.01)
            self.fail("flow and child did not both write to %s" % log)

        self.start()
        flow = self.wait_for(lambda e: e["event"] == "item-started")["pid"]
        writers = writers_since(0)
        self.assertIn(flow, writers)
        self.stop()
        self.assertEqual(writers_since(log.stat().st_size), writers)

        remove = shutil.rmtree
        at_removal = []

        def observe(path, *args, **kwargs):
            at_removal.append((path, [pid for pid in writers if Path("/proc", str(pid)).exists()]))
            return remove(path, *args, **kwargs)

        with patch.object(shutil, "rmtree", observe):
            self.assertTrue(self.doCleanups())
        self.assertFalse(os.path.lexists(self.root))
        for pid in writers:
            with self.assertRaises(ProcessLookupError, msg="writer %d survived cleanup" % pid):
                os.kill(pid, 0)
        self.assertEqual(at_removal, [(self.root, [])])

    def test_direct_and_dispatched_flows_leave_the_inherited_run_untouched(self):
        commit = git(self.root, "rev-parse", "main").strip()
        with inherited_run(self):
            result = self.flow("fix", dict(ARGS, id="harness/demo"))
            self.assertEqual((result["item"], result["status"]), ("harness/demo", "landed"))
            run = Path(self.root, "harness/state/runs/harness_demo")
            self.assertEqual(json.loads((run / "result.json").read_bytes()), result)
            self.assertEqual(json.loads((run / "meta.json").read_bytes()),
                             {"flowCommit": commit, "workFinished": True, "start_phase": "Work", "start_reason": "no kept branch"})
            self.assertTrue((run / "log").read_bytes())
            self.assertGreater(int((run / "pid").read_text()), 0)
            self.assertTrue(list(run.glob("*.out")))
            dispatcher = self.load_script("tools/dispatch")
            loop = dispatcher.Loop()
            loop.memory["planned_at"] = dispatcher.next_work()["backlog_hash"]
            loop.save()
            self.start()
            ended = self.wait_for(lambda e: e["event"] == "item-ended")
            self.assertEqual((ended["item"], ended["status"]), (ITEM, "landed"))
            self.wait_for(lambda e: e["event"] == "planner-ended")
            self.stop()
        self.assertEqual([c["nashi_item"] for c in self.calls()], ["harness/demo", "harness/demo", ITEM, ITEM, None])

    def test_another_items_landing_counts_as_a_run_without_a_result(self):
        foreign = {"item": "harness/demo", "status": "landed", "forPlanner": {"item": "harness/demo"}}
        write(os.path.join(self.root, "harness/run-flow"), """#!/bin/sh
set -e
harness/item start Foundation/Demo
echo '%s' > "$NASHI_RUN_DIR/result.json"
""" % json.dumps(foreign), 0o755)
        git(self.root, "commit", "-q", "-am", "a driver returning another item's result")
        self.start()
        first = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual(first["status"], "requeued")
        self.assertIn(LINE, self.backlog().splitlines())
        self.wait_for(lambda e: e["event"] == "item-ended" and e["status"] == "stuck")
        self.assertTrue(self.wait_for(lambda e: e["event"] == "planner-ended")["ok"])
        self.stop()
        events = self.events()
        self.assertEqual([(e["item"], e["result_item"]) for e in events if e["event"] == "result-mismatch"],
                         [(ITEM, foreign["item"])] * 3)
        self.assertEqual([e["status"] for e in events if e["event"] == "item-ended"], ["requeued", "requeued", "stuck"])
        reason = "3 runs in a row ended without landing or a verdict, the last with: the run ended without a result"
        self.assertIn(LINE.replace("[ ]", "[!]") + " -- stuck: " + reason, self.backlog().splitlines())
        self.assertFalse(os.path.exists(os.path.join(self.root, ".worktrees/Foundation_Demo")))
        self.assertEqual(git(self.root, "branch", "--list", "item/Foundation_Demo").strip(), "item/Foundation_Demo")
        calls = self.calls()
        self.assertEqual([call["role"] for call in calls], ["planner"])
        notices = [json.loads(line) for line in calls[0]["task"].splitlines() if line.startswith("{")]
        self.assertEqual([(notice["from"], notice["forPlanner"]) for notice in notices],
                         [(ITEM, {"status": "stuck", "reason": reason})])
        inbox = Path(self.root, "harness/state/dispatch/inbox.jsonl")
        self.assertEqual(inbox.read_text(), "")

    def test_an_item_is_started_landed_and_its_line_deleted(self):
        commit = git(self.root, "rev-parse", "main").strip()
        self.start()
        ended = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual((ended["item"], ended["status"]), (ITEM, "landed"))
        self.assertNotIn(ITEM, self.backlog())
        self.assertEqual(git(self.root, "status", "--porcelain"), "")
        self.assertNotIn("Foundation_Demo", os.listdir(os.path.join(self.root, "harness/state/runs")))
        self.assertEqual(len([e for e in self.events() if e["event"] == "item-started"]), 1)
        started, = [e for e in self.events() if e["event"] == "item-started"]
        metadata, = Path(self.root, "harness/state/history").glob("Foundation_Demo.*/meta.json")
        meta = json.loads(metadata.read_text())
        self.assertEqual((meta["id"], meta["flow"], meta["pid"], meta["flowCommit"]),
                         (ITEM, "fix", started["pid"], commit))

    def check_app_command_completion(self, initial_pass, repaired_pass):
        source = "Sources/app-repair.txt"
        command = "sh app-command"
        script = ("#!/bin/sh\n"
                  "git rev-parse HEAD >> ../../.git/app-command-tips\n"
                  "echo app-command-diagnostic\n")
        if initial_pass:
            script += "exit 0\n"
        elif repaired_pass:
            script += f"test -f {source}\n"
        else:
            script += "exit 1\n"
        write(Path(self.root, "app-command"), script)
        write(Path(self.root, "BACKLOG.md"),
              f"# Backlog\n\n- [ ] app {ITEM} -- Run `{command}`\n"
              f"- [ ] fix Foundation/Dependent after={ITEM} -- dependent\n")
        git(self.root, "add", "--", "app-command", "BACKLOG.md")
        git(self.root, "commit", "-q", "-m", "queue app command")
        before = git(self.root, "rev-parse", "main").strip()
        self.scenario({"implementer": {"write": source}})
        result = self.flow("fix", dict(ARGS, kind="app", goal=f"Run `{command}`"))
        landed = git(self.root, "rev-parse", "main").strip()
        tips = Path(self.root, ".git/app-command-tips").read_text().splitlines()
        self.assertEqual(tips, [before] if initial_pass else [before, landed])
        self.assertEqual(landed == before, initial_pass)
        self.assertEqual(Path(self.root, source).exists(), not initial_pass)
        self.assertEqual(result["status"], "landed" if initial_pass or repaired_pass else "stuck", result)
        self.assertEqual(result["forPlanner"]["exit"], 0 if initial_pass or repaired_pass else 1)
        self.assertIn("app-command-diagnostic", result["forPlanner"]["result"])
        dispatcher = self.load_script("tools/dispatch")
        loop = dispatcher.Loop()
        self.assertTrue(loop.record("Foundation_Demo", {"meta": {"flow": "fix", "id": ITEM}, "result": result}))
        runnable = [row["id"] for row in dispatcher.next_work()["runnable"]]
        if initial_pass or repaired_pass:
            self.assertNotIn(f" app {ITEM} --", self.backlog())
            self.assertIn("Foundation/Dependent", runnable)
        else:
            self.assertIn(f"- [!] app {ITEM} --", self.backlog())
            self.assertNotIn("Foundation/Dependent", runnable)
            self.assertIn("app-command-diagnostic", result["reason"])
            self.assertEqual(result["forPlanner"]["commit"], landed[:7])

    def test_app_command_passes_at_first(self):
        self.check_app_command_completion(True, False)

    def test_app_command_passes_after_work(self):
        self.check_app_command_completion(False, True)

    def test_app_command_still_fails_after_work_lands(self):
        self.check_app_command_completion(False, False)

    def test_app_command_is_repeated_when_main_advances_before_merge(self):
        source = "Sources/app-repair.txt"
        command = "sh app-command"
        write(Path(self.root, "app-command"), f"""#!/bin/sh
set -e
git rev-parse HEAD >> ../../.git/app-command-tips
test -f {source}
if test ! -f ../../.git/app-command-advanced; then
    touch ../../.git/app-command-advanced
    git -C ../.. commit -q --allow-empty -m 'concurrent main change'
    exit 1
fi
""")
        git(self.root, "add", "--", "app-command")
        git(self.root, "commit", "-q", "-m", "queue app command")
        before = git(self.root, "rev-parse", "main").strip()
        self.scenario({"implementer": {"write": source}})
        result = self.flow("fix", dict(ARGS, kind="app", goal=f"Run `{command}`"))
        landed = git(self.root, "rev-parse", "main").strip()
        tips = Path(self.root, ".git/app-command-tips").read_text().splitlines()
        self.assertEqual(len(tips), 3)
        self.assertEqual((tips[0], tips[-1]), (before, landed))
        self.assertNotEqual(tips[1], landed)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["forPlanner"]["exit"], 0)

    def test_clean_fuzz_run_closes_the_item_line(self):
        summary = dict(module="Foundation", cases=20, diffs=0, diff_files=[])
        command = "sh clean-fuzz"
        write(Path(self.root, "clean-fuzz"),
              "#!/bin/sh\nset -e\nprintf 'run\\n' >> ../../.git/fuzz-runs\n"
              f"printf '%s\\n' '{json.dumps(summary)}'\n")
        write(Path(self.root, "BACKLOG.md"), f"# Backlog\n\n- [ ] fuzz {ITEM} -- Run `{command}`\n")
        git(self.root, "add", "--", "clean-fuzz", "BACKLOG.md")
        git(self.root, "commit", "-q", "-m", "queue a clean fuzz run")
        before = git(self.root, "rev-parse", "main").strip()

        result = self.flow("fix", dict(ARGS, kind="fuzz", goal=f"Run `{command}`"))
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["forPlanner"]["exit"], 0)
        self.assertEqual(json.loads(result["forPlanner"]["result"]), summary)
        self.assertEqual(Path(self.root, ".git/fuzz-runs").read_text().splitlines(), ["run"])
        self.assertEqual(self.calls(), [])
        self.assertEqual(git(self.root, "rev-parse", "main").strip(), before)
        self.assertFalse(Path(self.root, ".worktrees/Foundation_Demo").exists())
        self.assertEqual(git(self.root, "for-each-ref", "refs/heads/item/Foundation_Demo"), "")

        dispatcher = self.load_script("tools/dispatch")
        loop = dispatcher.Loop()
        self.assertTrue(loop.record("Foundation_Demo", {"meta": {"flow": "fix", "id": ITEM}, "result": result}))
        self.assertNotIn(ITEM, self.backlog())
        notice, = loop.inbox()
        self.assertEqual((notice["from"], notice["forPlanner"]), (ITEM, result["forPlanner"]))

    def test_clean_fuzz_after_oracle_wait_abandons_unchanged_branch(self):
        summary = dict(module="Foundation", cases=20, diffs=0, diff_files=[])
        command = "sh waiting-fuzz"
        write(Path(self.root, "waiting-fuzz"),
              "#!/bin/sh\nset -e\n[ -f ../../.git/fuzz-online ] || exit 6\n"
              f"printf '%s\\n' '{json.dumps(summary)}'\n")
        git(self.root, "add", "--", "waiting-fuzz")
        git(self.root, "commit", "-q", "-m", "queue a fuzz run awaiting the oracle")
        before = git(self.root, "rev-parse", "main").strip()
        args = dict(ARGS, kind="fuzz", goal=f"Run `{command}`")
        first = self.flow("fix", args)
        self.assertEqual(first["status"], "waiting-for-oracle", first)
        subprocess.run(["harness/item", "park", ITEM], cwd=self.root, env=scratch_env(),
                       check=True, capture_output=True, timeout=HANG_LIMIT)
        self.assertEqual(git(self.root, "rev-parse", "item/Foundation_Demo").strip(), before)
        write(Path(self.root, ".git/fuzz-online"), "online\n")

        result = self.flow("fix", args)
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(json.loads(result["forPlanner"]["result"]), summary)
        self.assertEqual(self.calls(), [])
        self.assertEqual(git(self.root, "rev-parse", "main").strip(), before)
        self.assertFalse(Path(self.root, ".worktrees/Foundation_Demo").exists())
        self.assertEqual(git(self.root, "for-each-ref", "refs/heads/item/Foundation_Demo"), "")

    def test_a_stuck_item_is_parked_and_marked(self):
        self.scenario({"implementer": {"write": "conformance/PASSING.txt"}})
        self.start()
        ended = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual(ended["status"], "stuck")
        self.assertIn("- [!] fix %s -- make the demo true -- stuck: the implementer changed paths" % ITEM, self.backlog())
        self.assertIn("item/Foundation_Demo", git(self.root, "branch", "--list"))
        self.assertNotIn(".worktrees", git(self.root, "worktree", "list"))
        time.sleep(1)
        self.assertEqual(len([e for e in self.events() if e["event"] == "item-started"]), 1)

    def test_runs_that_end_without_a_result_requeue_and_then_mark_the_item_stuck(self):
        write(os.path.join(self.root, "harness/run-flow"), "#!/bin/sh\nexit 1\n", 0o755)
        git(self.root, "commit", "-q", "-am", "a driver that dies")
        self.start()
        first = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual(first["status"], "requeued")
        self.assertIn(LINE, self.backlog())
        self.wait_for(lambda e: e["event"] == "item-ended" and e["status"] == "stuck")
        time.sleep(1.5)
        self.assertEqual([e["status"] for e in self.events() if e["event"] == "item-ended"], ["requeued", "requeued", "stuck"], (self.events(), self.backlog()))
        self.assertIn("- [!] fix %s" % ITEM, self.backlog())

    def test_paused_starts_nothing_and_resume_starts_it(self):
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.start()
        self.wait_for(lambda e: e["event"] == "dispatcher-started")
        time.sleep(1.5)
        self.assertEqual([e for e in self.events() if e["event"] == "item-started"], [])
        self.assertIn(LINE, self.backlog())
        self.dispatch("resume")
        self.assertEqual(self.wait_for(lambda e: e["event"] == "item-ended")["status"], "landed")

    def test_a_pause_with_exceptions_starts_them_alone_and_the_planner_goes_on(self):
        other = "Foundation/Other"
        path = os.path.join(self.root, "BACKLOG.md")
        write(path, self.backlog().replace(LINE, LINE + "\n" + LINE.replace(ITEM, other)))
        git(self.root, "commit", "-q", "-am", "a second item")
        self.assertNotEqual(self.dispatch("pause", "--except").returncode, 0)
        self.assertNotEqual(self.dispatch("pause", "--except", "no item").returncode, 0)
        self.assertEqual(self.dispatch("pause", "--except", other).returncode, 0)
        status = json.loads(self.dispatch("status", "--json").stdout)
        self.assertEqual(status["dispatcher"], {"pid": None, "paused": True, "except": [other]})
        self.assertNotEqual(status["planner_decision"], "paused")
        self.assertIn("paused except " + other, self.dispatch("status").stdout)
        self.start()
        self.assertEqual(self.wait_for(lambda e: e["event"] == "item-ended")["item"], other)
        self.dispatch("plan", "a request during the pause")
        self.wait_for(lambda e: e["event"] == "planner-started")
        time.sleep(1.5)
        self.assertEqual([e["item"] for e in self.events() if e["event"] == "item-started"], [other])
        self.assertEqual([e for e in self.events() if e["event"] == "nightly-started"], [])
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.assertNotIn("except", json.loads(self.dispatch("status", "--json").stdout)["dispatcher"])
        self.dispatch("resume")
        self.wait_for(lambda e: e["event"] == "item-started" and e["item"] == ITEM)

    def test_cancel_stops_the_run_parks_the_item_and_holds_it(self):
        write(os.path.join(self.root, "Makefile"), "build:\n\tsleep %d\ncheck:\n\ttrue\n" % HANG_LIMIT)
        git(self.root, "commit", "-q", "-am", "a slow build")
        self.start()
        started = self.wait_for(lambda e: e["event"] == "item-started")
        end = time.time() + HANG_LIMIT
        while not os.path.isdir(os.path.join(self.root, ".worktrees/Foundation_Demo")) and time.time() < end:
            time.sleep(0.1)
        self.dispatch("cancel", ITEM)
        self.wait_for(lambda e: e["event"] == "item-cancelled")
        with self.assertRaises(OSError):
            os.kill(started["pid"], 0)
        self.assertNotIn(".worktrees", git(self.root, "worktree", "list"))
        self.assertIn(LINE, self.backlog())
        time.sleep(1)
        self.assertEqual(len([e for e in self.events() if e["event"] == "item-started"]), 1)
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["held"], {ITEM: "until released"})

    def start_slow_item(self):
        release = Path(self.root, ".git", "release-slow-build")
        write(Path(self.root, "Makefile"), f'build:\n\ttest -f "{release}" || sleep {HANG_LIMIT}\ncheck:\n\ttrue\n')
        git(self.root, "commit", "-q", "-am", "a slow build")
        shutil.copy2(Path(ROOT, "harness/git-hooks/commit-msg"), Path(self.root, ".git/hooks/commit-msg"))
        self.start()
        started = self.wait_for(lambda e: e["event"] == "item-started")
        worktree = Path(self.root, ".worktrees/Foundation_Demo")
        deadline = time.monotonic() + HANG_LIMIT
        while not worktree.is_dir() and time.monotonic() < deadline:
            time.sleep(0.05)
        self.assertTrue(worktree.is_dir())
        return started

    def change_live_line(self, line, *, planner=True):
        write(Path(self.root, "BACKLOG.md"), f"# Backlog\n\n{line}\n")
        env = scratch_env()
        if planner:
            env.update(NASHI_ROLE="planner", NASHI_AGENT_SESSION="1")
        subprocess.run(["harness/commit-main", "BACKLOG.md", "-m",
                        "[M4][backlog] Amend the queue\n\nUpdate the plan for the demo."],
                       cwd=self.root, env=env, check=True, capture_output=True, text=True, timeout=HANG_LIMIT)
        return git(self.root, "rev-parse", "main").strip()

    def assert_planner_cancel(self, started, commit, reason):
        cancelled = self.wait_for(lambda e: e["event"] == "item-cancelled")
        self.assertEqual((cancelled["item"], cancelled["commit"], cancelled["reason"]), (ITEM, commit, reason))
        with self.assertRaises(ProcessLookupError):
            os.kill(started["pid"], 0)
        self.assertNotIn(".worktrees", git(self.root, "worktree", "list"))
        self.assertEqual(git(self.root, "branch", "--list", "item/Foundation_Demo").strip(), "item/Foundation_Demo")
        self.assertIn(cancelled, json.loads(self.dispatch("status", "--json").stdout)["planner_cancellations"])
        self.assertIn(f"  {ITEM} ended by planner ({commit}) — {reason}", self.dispatch("status").stdout.splitlines())

    def test_planner_stuck_line_stops_and_parks_the_run(self):
        started = self.start_slow_item()
        reason = "stuck: planner: withdraw the demo"
        line = LINE.replace("[ ]", "[!]") + " -- " + reason
        commit = self.change_live_line(line)
        self.assert_planner_cancel(started, commit, reason)
        self.assertIn(line, self.backlog().splitlines())
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["runnable"], [])

    def test_planner_removal_of_the_line_stops_and_parks_the_run(self):
        """Without its line a run could not be recorded when it ends, and would keep its place."""
        started = self.start_slow_item()
        commit = self.change_live_line("- [!] fix Foundation/Successor -- another goal -- stuck: waits")
        self.assert_planner_cancel(started, commit, "planner removed the line")
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["held"], {})
        self.assertFalse(any(e["event"] == "record-failed" for e in self.events()))

    def test_removal_of_the_line_by_another_role_or_a_move_of_it_keeps_the_run(self):
        started = self.start_slow_item()
        other = "- [ ] fix Foundation/Other after=Foundation/Absent -- another goal"
        self.change_live_line(LINE + "\n" + other)
        self.change_live_line(other + "\n" + LINE)
        self.change_live_line(other, planner=False)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.stop()
        self.load_script("tools/dispatch").Loop().tick()
        os.kill(started["pid"], 0)
        self.assertFalse(any(e["event"] == "item-cancelled" for e in self.events()))

    def test_planner_goal_change_stops_parks_and_requeues_the_run(self):
        started = self.start_slow_item()
        self.assertEqual(self.dispatch("pause").returncode, 0)
        line = LINE.replace("make the demo true", "build the other demo")
        commit = self.change_live_line(line)
        self.assert_planner_cancel(started, commit, "planner changed the goal")
        status = json.loads(self.dispatch("status", "--json").stdout)
        self.assertEqual(status["runnable"], [ITEM])
        self.assertEqual(status["held"], {})
        self.assertIn(line, self.backlog().splitlines())
        Path(self.root, ".git", "release-slow-build").touch()
        self.assertEqual(self.dispatch("resume").returncode, 0)
        restarted = self.wait_for(lambda e: e["event"] == "item-started" and e["pid"] != started["pid"])
        self.assertEqual(restarted["item"], ITEM)
        ended = self.wait_for(lambda e: e["event"] == "item-ended" and e["item"] == ITEM)
        self.assertEqual(ended["status"], "landed", ended)
        status = self.dispatch("status", "--json")
        self.assertEqual(status.returncode, 0, status.stderr)
        self.assertEqual(json.loads(status.stdout)["planner_cancellations"], [])
        self.assertNotIn(f"{ITEM} ended by planner", self.dispatch("status").stdout)

    def test_after_change_alarms_only_for_an_unlanded_prerequisite_and_keeps_the_run(self):
        started = self.start_slow_item()
        dependency = "Foundation/Prerequisite"
        line = LINE.replace(" -- ", f" after={dependency},Foundation/Landed -- ")
        commit = self.change_live_line(line + f"\n- [ ] fix {dependency} -- prerequisite")
        alarm = self.wait_for(lambda e: e["event"] == "dispatcher-alarm"
                              and e["alarm"]["kind"] == "live-run-prerequisite")["alarm"]
        self.assertEqual(alarm["subject"], ITEM)
        prerequisites = alarm["evidence"]["prerequisites"]
        self.assertEqual(list(prerequisites), [dependency])
        self.assertEqual(prerequisites[dependency]["commit"], commit)
        self.change_live_line(LINE + f"\n- [ ] fix {dependency} -- prerequisite")
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.stop()
        self.load_script("tools/dispatch").Loop().tick()
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["alarms"], [])
        os.kill(started["pid"], 0)
        self.assertFalse(any(e["event"] == "item-cancelled" for e in self.events()))

    def test_next_work_stuck_and_untagged_goal_edits_keep_the_run(self):
        started = self.start_slow_item()
        self.change_live_line(LINE.replace("make the demo true", "other goal"), planner=False)
        subprocess.run(["tools/next-work", "--stuck", ITEM, "planner: text alone grants no authority"],
                       cwd=self.root, env=scratch_env(), check=True, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(self.dispatch("pause").returncode, 0)
        self.stop()
        self.load_script("tools/dispatch").Loop().tick()
        os.kill(started["pid"], 0)
        self.assertFalse(any(e["event"] == "item-cancelled" for e in self.events()))

    def test_the_planner_runs_when_nothing_is_runnable_and_not_again_until_the_backlog_changes(self):
        write(os.path.join(self.root, "BACKLOG.md"), "# Backlog\n")
        git(self.root, "commit", "-q", "-am", "empty")
        self.start()
        self.wait_for(lambda e: e["event"] == "planner-ended")
        time.sleep(1.5)
        self.assertEqual(len([e for e in self.events() if e["event"] == "planner-started"]), 1)
        self.assertEqual([c["role"] for c in self.calls()], ["planner"])
        self.assertIn("The backlog has no runnable item.", self.calls()[0]["task"])

    def test_a_request_of_the_human_reaches_the_planner_and_its_item_runs(self):
        write(os.path.join(self.root, "BACKLOG.md"), "# Backlog\n")
        git(self.root, "commit", "-q", "-am", "empty")
        self.scenario({"planner": {"addForRequest": LINE}})
        self.assertEqual(self.dispatch("plan", "queue", "the", "demo").returncode, 0)
        self.start()
        ended = self.wait_for(lambda e: e["event"] == "item-ended")
        self.assertEqual((ended["item"], ended["status"]), (ITEM, "landed"))
        self.assertIn("The human asks:\n- queue the demo", self.calls()[0]["task"])
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["planner_inbox"], 0)

    def test_a_worktree_left_over_is_parked_or_removed_on_start(self):
        self.dispatch("pause")
        subprocess.run([os.path.join(self.root, "harness/item"), "start", "Foundation/Empty"], cwd=self.root, check=True, capture_output=True)
        kept = subprocess.run([os.path.join(self.root, "harness/item"), "start", "Foundation/Kept"], cwd=self.root, check=True, capture_output=True, text=True).stdout.strip()
        write(os.path.join(kept, "Sources/k.txt"), "k\n")
        git(kept, "add", "Sources/k.txt")
        git(kept, "commit", "-q", "-m", "work")
        self.start()
        self.wait_for(lambda e: e["event"] == "worktree-left-over" and e["slug"] == "Foundation_Kept")
        self.wait_for(lambda e: e["event"] == "worktree-left-over" and e["slug"] == "Foundation_Empty")
        branches = git(self.root, "branch", "--list")
        self.assertIn("item/Foundation_Kept", branches)
        self.assertNotIn("item/Foundation_Empty", branches)
        self.assertNotIn(".worktrees", git(self.root, "worktree", "list"))

    def test_only_one_loop_runs(self):
        self.dispatch("pause")
        self.start()
        self.wait_for(lambda e: e["event"] == "dispatcher-started")
        second = self.dispatch("run")
        self.assertNotEqual(second.returncode, 0)
        self.assertIn("already running", second.stderr)


class AgentRunTest(ScratchDirectory):
    """The command line of each harness, from a copy of the script beside definitions made here."""

    # Runs agent-run with its clock stopped until the sign exists and then past the step cap, so that
    # a provoked cap does not run out before the stand-in has done what the case needs, on any load.
    CAP_AT_SIGN = """
import os, runpy, subprocess, sys, time
sign, *sys.argv = sys.argv[1:]
sys.path[0] = os.path.dirname(sys.argv[0])
real, start, seen = time.monotonic, time.monotonic(), []
def clock():
    if not seen:
        if not os.path.exists(sign):
            return start
        seen.append(real())
    return start + int(os.environ["NASHI_AGENT_STEP_CAP_S"]) + real() - seen[0]
time.monotonic = clock
runpy.run_path(sys.argv[0], run_name="__main__")
"""

    def setUp(self):
        super().setUp()
        git(self.root, "init", "-qb", "main")
        os.makedirs(os.path.join(self.root, "harness"))
        for name in ("agent-run", "checkout_env.py", "flow_common.py", "long_run_client.py", "role_read_forms.py"):
            shutil.copy2(Path(HARNESS, name), Path(self.root, "harness", name))
        write(os.path.join(self.root, ".claude/agents/nashi-reviewer.md"), "---\nname: nashi-reviewer\nmodel: claude-opus-5-5\n---\n\nReview.\n")
        write(os.path.join(self.root, ".claude/agents/nashi-implementer.md"), "---\nname: nashi-implementer\nmodel: gpt-6.3-astra\nharness: codex\neffort: high\n---\n\nImplement.\n")
        write(os.path.join(self.root, "CLAUDE.md"), "rules\n")

    def run_it(self, *argv, env=None, stdin="", cap_at=None):
        home = os.path.join(self.root, "home")
        os.makedirs(home, exist_ok=True)
        base = scratch_env()
        base.pop("NASHI_CODEX_SANDBOX", None)
        command = [os.path.join(self.root, "harness/agent-run"), *argv]
        if cap_at:
            command = [sys.executable, "-c", self.CAP_AT_SIGN, os.path.join(self.root, cap_at), *command]
        return subprocess.run(command, input=stdin, capture_output=True, text=True,
                              env=dict(base, HOME=home, NASHI_RUN_DIR=self.root, **(env or {})), timeout=HANG_LIMIT)

    def command(self, *argv, env=None):
        ran = self.run_it(*argv, "--print-command", env=env)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        return json.loads(ran.stdout)

    def codex_session_prompt(self, task):
        prefix = shlex.join(["cd", "--", self.root])
        return (f"Run a single shell command or an && chain starting with `{prefix} && ` and omit the workdir argument. "
                f"Write patch and image paths as absolute paths, starting with {self.root}/ for item files.\n\n{task}")

    def test_worker_session_continues_or_replaces_the_recorded_session(self):
        client = """#!/usr/bin/env python3
import json, os, sys
from pathlib import Path

args = sys.argv[1:]
for fd in (sys.stdout.fileno(), sys.stderr.fileno()):
    assert os.readlink(f"/proc/self/fd/{fd}").startswith("/memfd:"), fd
task = sys.stdin.read().strip()
codex = args[0] == "exec"
resume = "resume" in args if codex else "--resume" in args
session = "new-session"
case = os.environ["CASE"]
if resume:
    assert (args[-2] if codex else args[args.index("--resume") + 1]) == "new-session"
    assert task == os.environ.get("EXPECTED", "follow-up")
    session = "new-session" if case == "continued" else "different-session"
    if case in ("refused", "lost", "context"):
        detail = {"refused": "session not found", "lost": "no answer",
                  "context": "context_length_exceeded"}[case]
        sys.exit(detail)
elif case != "initial":
    assert task.endswith("run hand-off")
    session = "replacement-session"
    if codex:
        assert task.startswith("You work in the Nashi repository")
missing = resume and case == "missing-id"
if codex:
    if not missing:
        print(json.dumps(dict(type="thread.started", thread_id=session)))
    answer = Path(args[args.index("-o") + 1])
    assert os.readlink(answer).startswith("/memfd:"), answer
    answer.write_text(task.splitlines()[-1])
else:
    if not resume:
        guidance, task = task.split("\\n\\n", 1)
        assert guidance.startswith("Read forms (")
        assert guidance.count("Read forms (") == 1
    print(json.dumps(dict(session_id=None if missing else session, result=task)))
"""
        root = Path(self.root)
        session_file = root / "worker-session"
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"]}
        for program, role in (("codex", "implementer"), ("claude", "reviewer")):
            write(root / program, client, 0o755)
            for case, diagnostic in (
                    ("continued", None), ("refused", "refused the stored session id"),
                    ("lost", "lost the stored session or gave no answer"),
                    ("context", "exhausted the session context"),
                    ("different", "resumed a different session"),
                    ("missing-id", "answered without the stored session id")):
                with self.subTest(program=program, case=case):
                    session_file.unlink(missing_ok=True)
                    args = [role, "--session-file", "worker-session"]
                    first = self.run_it(*args, "--task-pair",
                                        stdin=json.dumps(["continuation only", "initial task"]),
                                        env=dict(env, CASE="initial"))
                    self.assertEqual(first.returncode, 0, first.stderr)
                    self.assertEqual(json.loads(first.stdout), dict(answer="initial task", session_mode="fresh"))
                    self.assertEqual(session_file.read_text(), "new-session\n")
                    prompt = self.codex_session_prompt if program == "codex" else str
                    second = self.run_it(*args, "--task-pair", stdin=json.dumps(["follow-up", "run hand-off"]),
                                         env=dict(env, CASE=case, EXPECTED=prompt("follow-up")))
                    self.assertEqual(second.returncode, 0, second.stderr)
                    expected = (dict(answer="follow-up", session_mode="continued") if diagnostic is None
                                else dict(answer="run hand-off", session_mode="fresh"))
                    session = "new-session" if diagnostic is None else "replacement-session"
                    if diagnostic is not None:
                        expected["fresh_reason"] = f"{program.title()} {diagnostic}"
                    self.assertEqual(json.loads(second.stdout), expected)
                    self.assertEqual(session_file.read_text(), session + "\n")
                    first_step, second_step = map(json.loads, (root / "steps.jsonl").read_text().splitlines()[-2:])
                    self.assertEqual(first_step["session_mode"], "fresh")
                    self.assertEqual(second_step["session"], session)
                    self.assertEqual(first_step["session_step"], 1)
                    self.assertEqual(second_step["session_step"], 2 if diagnostic is None else 1)
                    self.assertEqual(second_step["session_mode"], expected["session_mode"])
                    self.assertEqual(second_step.get("fresh_reason"), expected.get("fresh_reason"))
                    if diagnostic is None:
                        third = self.run_it(*args, "--task-pair", stdin=json.dumps(["third task", "unused"]),
                                            env=dict(env, CASE=case, EXPECTED=prompt("third task")))
                        self.assertEqual(third.returncode, 0, third.stderr)
                        self.assertEqual(json.loads(third.stdout),
                                         dict(answer="third task", session_mode="continued"))
                        step = json.loads((root / "steps.jsonl").read_text().splitlines()[-1])
                        self.assertEqual((step["session"], step["session_step"]), ("new-session", 3))

    def test_worker_task_pair_rejects_invalid_input_before_starting_the_client(self):
        for payload in ("{}", "[]", '["only one"]', '[null, "fresh"]', '["next", " "]',
                        '["next", "fresh", "extra"]', "bad JSON"):
            with self.subTest(payload=payload):
                result = self.run_it("implementer", "--session-file", "worker", "--task-pair", stdin=payload)
                self.assertEqual(result.returncode, 2, result.stderr)
                self.assertIn("--task-pair expects two nonblank JSON strings", result.stderr)
                self.assertFalse(Path(self.root, "worker").exists())
                self.assertFalse(Path(self.root, "steps.jsonl").exists())

    def test_task_length_boundary_for_both_worker_harnesses(self):
        root = Path(self.root)
        git(self.root, "commit", "--allow-empty", "-qm", "initial")
        git(self.root, "worktree", "add", "--detach", ".worktrees/Foundation_Demo")
        fake = """#!/usr/bin/env python3
import json, sys
from pathlib import Path
Path("started").touch()
sys.stdin.read()
if "-o" in sys.argv:
    Path(sys.argv[sys.argv.index("-o") + 1]).write_text("done")
else:
    print(json.dumps({"result": "done"}))
"""
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"],
               "NASHI_ITEM": ITEM, "NASHI_CODEX_SANDBOX": "off"}
        for program, role in (("claude", "reviewer"), ("codex", "implementer")):
            write(root / program, fake, 0o755)
            for length in (65535, 65536, 65537):
                with self.subTest(program=program, length=length):
                    marker = root / "started"
                    marker.unlink(missing_ok=True)
                    # Include a multibyte character to check the byte budget.
                    task = "é" + "x" * (length - 2)
                    result = self.run_it(role, stdin=task, env=env)
                    if length <= 65536:
                        self.assertEqual(result.returncode, 0, result.stderr)
                        self.assertEqual(json.loads(result.stdout), "done")
                        self.assertTrue(marker.exists())
                    else:
                        self.assertEqual((result.returncode, result.stdout, result.stderr),
                                         (os.EX_DATAERR, "", f"agent-run: {role} item {ITEM} task length {length} bytes exceeds limit 65536 bytes\n"))
                        self.assertFalse(marker.exists())

    def test_task_pair_checks_both_decoded_tasks_before_start(self):
        root = Path(self.root)
        write(root / "codex", "#!/bin/sh\ntouch started\nexit 1\n", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], "NASHI_ITEM": ITEM}
        (root / "worker").write_text("saved-session\n")
        for pair in (("x" * 65537, "fresh"), ("next", "x" * 65537)):
            with self.subTest(oversized=pair.index("x" * 65537)):
                result = self.run_it("implementer", "--session-file", "worker", "--task-pair",
                                     stdin=json.dumps(pair), env=env)
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (os.EX_DATAERR, "", f"agent-run: implementer item {ITEM} task length 65537 bytes exceeds limit 65536 bytes\n"))
                self.assertFalse((root / "started").exists())
                self.assertFalse((root / "steps.jsonl").exists())
                self.assertEqual((root / "worker").read_text(), "saved-session\n")

    def test_worker_session_file_requires_a_regular_file_inside_the_run(self):
        root = Path(self.root)
        (root / "nested").mkdir()
        (root / "linked-dir").symlink_to(root.parent, target_is_directory=True)
        (root / "linked-file").symlink_to(root / "missing")
        os.mkfifo(root / "fifo")
        (root / "bad").write_text("session\nsession\n")
        for argument in ("../outside", str(root.parent / "outside"), "linked-dir/file",
                         "linked-file", "fifo", "nested", "bad", "steps.jsonl"):
            with self.subTest(argument=argument):
                result = self.run_it("implementer", "--session-file", argument, "--show")
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertIn("cannot read worker session", result.stderr)
        for argument in ("nested/.session", "nested/.Session"):
            command = self.command("implementer", "--session-file", argument)
            self.assertNotIn("resume", command["command"])
        result = self.run_it("implementer", "--session-file", "first", "--session-file", "second", "--show")
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertEqual(result.stdout, "")
        self.assertIn("can each be given only once", result.stderr)

    def test_an_agent_step_leaves_the_inherited_run_untouched(self):
        write(os.path.join(self.root, "claude"), """#!/bin/sh
echo '{"result":"reviewed"}'
""", 0o755)
        with inherited_run(self):
            ran = self.run_it("reviewer", stdin="Review.", env={"PATH": self.root + os.pathsep + os.environ["PATH"]})
            self.assertEqual(ran.returncode, 0, ran.stderr)
            self.assertEqual(json.loads(ran.stdout), "reviewed")
        step = json.loads(Path(self.root, "steps.jsonl").read_bytes())
        self.assertEqual((step["role"], step["item"], step["ok"]), ("reviewer", None, True))

    def test_worker_tasks_name_the_root_long_run_in_both_harnesses(self):
        root = Path(self.root)
        write(root / ".claude/agents/nashi-probe-author.md",
              "---\nname: nashi-probe-author\nmodel: claude-opus-5-5\n---\n\nAuthor.\n")
        fake = """#!/usr/bin/env python3
import json, sys
from pathlib import Path
Path("prompt").write_text(sys.stdin.read())
if "-o" in sys.argv:
    Path(sys.argv[sys.argv.index("-o") + 1]).write_text("done")
else:
    print(json.dumps({"result": "done"}))
"""
        for program, role in (("claude", "probe-author"), ("codex", "implementer")):
            with self.subTest(program=program):
                write(root / program, fake, 0o755)
                ran = self.run_it(role, stdin="Do the worker task.", env={
                    "PATH": self.root + os.pathsep + os.environ["PATH"],
                    "NASHI_CODEX_SANDBOX": "off",
                })
                self.assertEqual(ran.returncode, 0, ran.stderr)
                prompt = (root / "prompt").read_text()
                preamble, task = prompt.split("Do the worker task.")
                script = shlex.quote(str(root / "harness/long-run"))
                self.assertIn(f"`{script} start <name>", preamble)
                self.assertIn(f"`{script} wait <name>", preamble)
                self.assertEqual(task.strip(), "")

    def test_both_harnesses_fail_and_reap_children_at_the_step_cap(self):
        for program, role in (("claude", "reviewer"), ("codex", "implementer")):
            with self.subTest(program=program):
                root = Path(self.root)
                write(root / program, """#!/usr/bin/env python3
import json, os, subprocess, sys
from pathlib import Path
assert os.getpid() == os.getpgrp() == os.getsid(0)
children = [
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(%d)" % HANG_LIMIT],
                     start_new_session=detached).pid
    for detached in (False, True)
]
Path("child-pids").write_text(json.dumps(children))
# The sign for the cap, given once this process has ended and left the others.
subprocess.Popen([sys.executable, "-c",
    f"import os, time; from pathlib import Path\\nwhile os.getppid() == {os.getpid()}: time.sleep(0.01)\\n"
    "Path('session-ended').touch()"], start_new_session=True)
if "-o" in sys.argv:
    Path(sys.argv[sys.argv.index("-o") + 1]).write_text("done")
else:
    print(json.dumps({"result": "done", "session_id": "cap-session"}))
""".replace("HANG_LIMIT", str(HANG_LIMIT)), 0o755)
                ran = self.run_it(role, stdin="Work.", env={
                    "PATH": self.root + os.pathsep + os.environ["PATH"],
                    "NASHI_AGENT_STEP_CAP_S": "5",  # limit: provoked, run out by the stand-in's sign
                }, cap_at="session-ended")
                self.assertEqual((ran.returncode, ran.stdout), (1, ""), ran.stderr)
                self.assertIn("a descendant process ran past the 5-second step cap", ran.stderr)
                self.assertTrue((root / "session-ended").exists())
                (root / "session-ended").unlink()
                for pid in json.loads((root / "child-pids").read_text()):
                    self.assertFalse(Path("/proc", str(pid)).exists(), pid)
                step = json.loads((root / "steps.jsonl").read_text().splitlines()[-1])
                self.assertIs(step["terminated_descendants"], True)
                self.assertIs(step["ok"], False)
                self.assertNotIn("continuations", step)

    def codex_turns(self, script, *, item=None, stored=False, cap_at=None, **settings):
        root = Path(self.root)
        args = []
        if stored:
            write(root / "worker-session", "09b6ddfe-e753-4100-834a-54f7dc994582\n")
            args = ["--session-file", "worker-session"]
        write(root / "codex", """#!/usr/bin/env python3
import json, os, subprocess, sys, time
from pathlib import Path

session = "09b6ddfe-e753-4100-834a-54f7dc994582"
prompt = sys.stdin.read()
log = Path("turns.jsonl")
turn = len(log.read_text().splitlines()) if log.exists() else 0
with log.open("a") as stream:
    print(json.dumps({"prompt": prompt, "argv": sys.argv[1:]}), file=stream)
if (turn or Path("worker-session").exists()) and str(turn) != os.environ.get("TEST_FRESH_TURN"):
    assert sys.argv[-3:] == ["--", session, "-"]
    assert "resume" in sys.argv
    assert "--dangerously-bypass-hook-trust" in sys.argv
    assert 'default_permissions="nashi-worker"' in sys.argv
    assert any(arg.startswith("permissions.nashi-worker=") for arg in sys.argv)
    assert "--output-schema" in sys.argv
print(json.dumps({"type": "thread.started", "thread_id": session}), flush=True)
answer = Path(sys.argv[sys.argv.index("-o") + 1])
""" + script + r"""
answer.write_text(json.dumps({"summary": f"answer from turn {turn}"}))
""", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], **settings}
        if item:
            env["NASHI_ITEM"] = item
        ran = self.run_it("implementer", "--schema", '{"type":"object"}', *args, stdin="Work.", env=env,
                          cap_at=cap_at)
        turns = [json.loads(line) for line in (root / "turns.jsonl").read_text().splitlines()]
        steps = [json.loads(line) for line in (root / "steps.jsonl").read_text().splitlines()]
        self.assertEqual(len(steps), 1)
        return ran, turns, steps[0]

    def test_codex_waits_for_each_command_and_returns_the_final_continued_answer(self):
        ran, turns, step = self.codex_turns("""
if turn:
    assert Path(f"finished-{turn - 1}").read_text() == "ended"
if turn < 2:
    delay = 3 if turn == 0 else 0.25
    subprocess.Popen([sys.executable, "-c",
        f"import time; from pathlib import Path; time.sleep({delay}); "
        f"Path('finished-{turn}').write_text('ended'); raise SystemExit(7)"],
        start_new_session=True)
""")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 2"}), ran.stderr)
        self.assertEqual(len(turns), 3)
        for turn in turns:
            argv = turn["argv"]
            settings = [argv[i + 1] for i, arg in enumerate(argv) if arg == "-c"]
            self.assertIn("features.code_mode=false", settings)
            self.assertIn("features.code_mode_only=false", settings)
        for turn in turns[1:]:
            self.assertIn("still running when you answered", turn["prompt"])
            self.assertIn("exit 7", turn["prompt"])
            self.assertIn("Finish the task", turn["prompt"])
        records = step["continuations"]
        self.assertEqual([r["session"] for r in records], [step["session"]] * 2)
        self.assertEqual([r["reason"] for r in records], ["running command"] * 2)
        self.assertGreater(records[0]["seconds_waited"], 2)
        self.assertGreater(records[1]["seconds_waited"], 0)
        self.assertNotIn("terminated_descendants", step)
        self.assertIs(step["ok"], True)

    def test_stored_codex_session_continues_after_a_running_command_without_an_answer(self):
        ran, turns, step = self.codex_turns("""
if turn == 0:
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.5); raise SystemExit(7)"],
                     start_new_session=True)
    sys.exit(0)
""", stored=True)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(json.loads(ran.stdout),
                         dict(answer={"summary": "answer from turn 1"}, session_mode="continued"))
        first, continued = turns
        self.assertEqual(first["prompt"], self.codex_session_prompt("Work."))
        self.assertIn("Reaped process results: exit 7.", continued["prompt"])
        self.assertEqual(step["session_mode"], "continued")
        continuation, = step["continuations"]
        self.assertEqual(continuation["reason"], "running command")

    def test_stored_codex_session_fails_at_the_step_cap_without_replay(self):
        ran, turns, step = self.codex_turns("""
Path("turn-recorded").touch()
time.sleep(HANG_LIMIT)
""".replace("HANG_LIMIT", str(HANG_LIMIT)), stored=True, cap_at="turn-recorded",
            NASHI_AGENT_STEP_CAP_S="1")  # limit: provoked, run out by the stand-in's sign
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("the session ran past the 1-second step cap", ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assertEqual(step["session_mode"], "continued")
        self.assertIs(step["ok"], False)

    def test_stored_codex_session_falls_back_after_context_exhaustion_on_a_later_turn(self):
        ran, turns, step = self.codex_turns("""
if turn == 0:
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.5)"],
                     start_new_session=True)
elif turn == 1:
    sys.exit("context_length_exceeded")
""", stored=True, TEST_FRESH_TURN="2")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(json.loads(ran.stdout), dict(answer={"summary": "answer from turn 2"},
                         session_mode="fresh", fresh_reason="Codex exhausted the session context"))
        initial, continued, fresh = turns
        self.assertEqual(initial["prompt"], self.codex_session_prompt("Work."))
        self.assertIn("Reaped process results: exit 0.", continued["prompt"])
        self.assertNotIn("resume", fresh["argv"])
        self.assertTrue(fresh["prompt"].endswith("Work.\n"))
        self.assertEqual(step["fresh_reason"], "Codex exhausted the session context")

    def test_stored_codex_session_rejects_an_invalid_answer_without_replay(self):
        ran, turns, step = self.codex_turns('answer.write_text("invalid JSON"); sys.exit(0)', stored=True)
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("the answer is not of the schema", ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assertEqual(step["session_mode"], "continued")
        self.assertIs(step["ok"], False)

    def make_rebase(self, commits, *, conflict):
        root = Path(self.root)
        wt = root / ".worktrees/harness_demo"
        git(root, "config", "user.name", "Test")
        git(root, "config", "user.email", "test@example.invalid")
        write(root / "base.txt", "base\n")
        git(root, "add", "--", "base.txt")
        git(root, "commit", "-qm", "base")
        git(root, "worktree", "add", "-qb", "item/harness_demo", str(wt))
        for i in range(commits):
            name = "base.txt" if conflict else "item.txt"
            write(wt / name, f"item {i}\n")
            git(wt, "add", "--", name)
            git(wt, "commit", "-qm", f"item {i}")
        write(root / "base.txt", "main\n")
        git(root, "commit", "-qm", "advance main", "--", "base.txt")
        return wt

    def test_codex_waits_for_a_live_rebase_to_finish(self):
        wt = self.make_rebase(24, conflict=False)
        ran, turns, step = self.codex_turns("""
wt = ".worktrees/harness_demo"
assert Path(os.environ["CLANG_MODULE_CACHE_PATH"]) == Path(wt).resolve() / ".build/clang-module-cache"
if turn == 0:
    marker = Path("executing").resolve()
    action = 'test -f "$REBASE_MARKER" || { touch "$REBASE_MARKER" && sleep 3; }'
    child = subprocess.Popen(["git", "-C", wt, "rebase", "--exec", action, "main"],
                             env=dict(os.environ, REBASE_MARKER=str(marker)))
    deadline = time.monotonic() + HANG_LIMIT
    while not marker.exists() and child.poll() is None and time.monotonic() < deadline:
        time.sleep(0.01)
    assert marker.exists() and child.poll() is None
else:
    subprocess.run(["git", "-C", wt, "merge-base", "--is-ancestor", "main", "HEAD"], check=True)
""".replace("HANG_LIMIT", str(HANG_LIMIT)), item="harness/demo")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertIn("exit 0", turns[1]["prompt"])
        self.assertIn("## item/harness_demo", turns[1]["prompt"])
        self.assertEqual(git(wt, "rev-list", "--count", "main..HEAD").strip(), "24")
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        git_dir = Path(git(wt, "rev-parse", "--absolute-git-dir").strip())
        self.assertFalse((git_dir / "rebase-merge").exists())
        self.assertFalse((git_dir / "rebase-apply").exists())
        self.assertGreater(step["continuations"][0]["seconds_waited"], 2)
        self.assertIs(step["ok"], True)

    def test_codex_continues_once_to_abort_a_conflicted_rebase(self):
        wt = self.make_rebase(1, conflict=True)
        ran, turns, step = self.codex_turns("""
wt = ".worktrees/harness_demo"
if turn == 0:
    result = subprocess.run(["git", "-C", wt, "rebase", "main"], capture_output=True)
    assert result.returncode == 1, result.stderr
else:
    subprocess.run(["git", "-C", wt, "rebase", "--abort"], check=True)
""", item="harness/demo")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertIn("Complete or abort it", turns[1]["prompt"])
        self.assertIn("UU base.txt", turns[1]["prompt"])
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        self.assertEqual(step["continuations"], [
            {"session": step["session"], "reason": "rebase in progress", "seconds_waited": 0}
        ])

    def test_a_codex_resume_failure_fails_without_returning_the_earlier_answer(self):
        ran, turns, step = self.codex_turns("""
if turn == 0:
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.25)"])
else:
    print("session unavailable", file=sys.stderr)
    raise SystemExit(1)
""")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("Codex continuation gave no answer: exit 1: session unavailable", ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertEqual(len(step["continuations"]), 1)
        self.assertIs(step["ok"], False)

    def test_the_prompt_cache_of_a_reviewer_and_a_spec_author_lives_five_minutes(self):
        write(Path(self.root, "claude"), """#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
sys.stdin.read()
Path("ttl").write_text(str(os.environ.get("CLAUDE_CODE_PROMPT_CACHE_TTL")))
print(json.dumps({"type": "result", "is_error": False, "result": "done", "session_id": "s"}))
""", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], "CLAUDE_CODE_PROMPT_CACHE_TTL": "1h"}
        for role, ttl in (("reviewer", "5m"), ("spec-author", "5m"), ("planner", "None")):
            with self.subTest(role=role):
                write(Path(self.root, f".claude/agents/nashi-{role}.md"),
                      f"---\nname: nashi-{role}\nmodel: claude-opus-5-5\n---\n\nWork.\n")
                ran = self.run_it(role, stdin="Work.", env=env)
                self.assertEqual(ran.returncode, 0, ran.stderr)
                self.assertEqual(Path(self.root, "ttl").read_text(), ttl)

    def test_a_usage_limit_during_a_codex_continuation_waits_and_is_recorded(self):
        ran, turns, step = self.codex_turns("""
if turn == 0:
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.25)"])
else:
    print(json.dumps({"type": "error", "message": "You've hit your usage limit. Try again at Dec 21st, 2026 12:13 AM."}))
    raise SystemExit(1)
""", NASHI_LIMIT_TRIES="1", NASHI_LIMIT_WAIT_S="0")
        self.assertEqual((ran.returncode, ran.stdout), (75, ""), ran.stderr)
        self.assertIn("agent-run: implementer waits on a limit (try 1): Codex continuation gave no answer", ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertIs(step["ok"], False)
        self.assertIn("Try again at Dec 21st", Path(self.root, "harness/state/usage-limit-codex").read_text())

    def test_a_usage_limit_file_is_written_at_the_limit_and_removed_by_a_later_answer(self):
        limit = Path(self.root, "harness/state/usage-limit-codex")
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], "NASHI_LIMIT_TRIES": "1", "NASHI_LIMIT_WAIT_S": "0"}
        for message, recorded in (("overloaded", False), ("You've hit your usage limit.", True)):
            with self.subTest(message=message):
                write(Path(self.root, "codex"), f"#!/bin/sh\necho \"{message}\" >&2\nexit 1\n", 0o755)
                self.assertEqual(self.run_it("implementer", stdin="Work.", env=env).returncode, 75)
                self.assertEqual(limit.exists(), recorded)
        answers = '#!/bin/sh\nwhile [ "$1" != -o ]; do shift; done\necho done > "$2"\n'
        write(Path(self.root, "codex"), answers, 0o755)
        later = time.time() + 60  # limit: a file stamp, no wait
        os.utime(limit, (later, later))  # met by another step after this session began
        self.assertEqual(self.run_it("implementer", stdin="Work.", env=env).returncode, 0)
        self.assertTrue(limit.exists())
        os.utime(limit, (1, 1))
        self.assertEqual(self.run_it("implementer", stdin="Work.", env=env).returncode, 0)
        self.assertFalse(limit.exists())

    def test_codex_continuation_requires_an_answer_even_if_a_command_is_running(self):
        ran, turns, step = self.codex_turns("""
subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.25)"])
if turn:
    raise SystemExit(0)
""", stored=True)
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("Codex continuation gave no answer", ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertEqual(len(step["continuations"]), 1)
        self.assertEqual(len(step["descendant_waits"]), 2)
        self.assertIs(step["ok"], False)

    def test_codex_fails_after_three_continuations_that_keep_leaving_commands_running(self):
        ran, turns, step = self.codex_turns("""
subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.25)"])
""")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("limit of 3 continuations (running command)", ran.stderr)
        self.assertEqual(len(turns), 4)
        self.assertEqual(len(step["continuations"]), 3)
        self.assertEqual(len(step["descendant_waits"]), 4)
        self.assertIs(step["ok"], False)

    BUSY = """
def busy():
    child = subprocess.Popen([sys.executable, "-c", "while True: pass  # leftover-loop"], start_new_session=True)
    with open("pids", "a") as stream:
        print(child.pid, file=stream)
"""

    def left_pids(self):
        pids = [int(pid) for pid in Path(self.root, "pids").read_text().split()]

        def stop():
            for pid in pids:
                try:
                    if any("leftover" in path.read_text() for path in Path(f"/proc/{pid}/task").glob("*/cmdline")):
                        os.kill(pid, signal.SIGKILL)
                except (FileNotFoundError, ProcessLookupError):
                    pass

        self.addCleanup(stop)
        return pids

    def assert_ended(self, step, pid):
        self.assertFalse(Path("/proc", str(pid)).exists(), pid)
        self.assertNotIn("terminated_descendants", step)
        process, = step["ended_processes"]
        self.assertIn("while True: pass  # leftover-loop", process["command"])
        self.assertIn(sys.executable, process["command"])
        self.assertGreaterEqual(process["age_seconds"], 1)
        self.assertLess(process["age_seconds"], 120)
        self.assertGreater(process["processor_seconds"], 0)
        self.assertLessEqual(process["processor_seconds"], process["age_seconds"] + 1)

    def test_a_busy_loop_left_behind_is_ended_at_the_bound_and_the_session_continued_once(self):
        self.make_rebase(0, conflict=False)
        outside = subprocess.Popen([sys.executable, "-c", f"import time; time.sleep({HANG_LIMIT})"])
        self.addCleanup(outside.wait)
        self.addCleanup(outside.kill)
        script = self.BUSY + """
if turn == 0:
    busy()
    Path("untracked-by-the-session").write_text("cut short")
"""
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="2"):
            ran, turns, step = self.claude_turns(script)
        pid, = self.left_pids()
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        prompt = turns[1]["prompt"]
        self.assertIn("still running 2 seconds after your answer", prompt)
        self.assertIn("while True: pass  # leftover-loop", prompt)
        self.assertIn("?? untracked-by-the-session", prompt)
        self.assertNotIn("A command was still running", prompt)
        self.assert_ended(step, pid)
        continuation, = step["continuations"]
        self.assertEqual(continuation["reason"], "leftover process")
        self.assertGreaterEqual(continuation["seconds_waited"], 2)
        self.assertLess(continuation["seconds_waited"], 30)
        self.assertIs(step["ok"], True)
        self.assertIsNone(outside.poll())

    def test_a_codex_answer_with_a_busy_loop_left_behind_is_continued_after_ending_it(self):
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="2"):
            ran, turns, step = self.codex_turns(self.BUSY + """
if turn == 0:
    busy()
""")
        pid, = self.left_pids()
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertIn("leftover-loop", turns[1]["prompt"])
        self.assert_ended(step, pid)
        self.assertEqual([r["reason"] for r in step["continuations"]], ["leftover process"])

    def test_a_loop_left_again_by_the_continuation_is_ended_and_that_answer_taken(self):
        self.make_rebase(0, conflict=False)
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="1"):
            ran, turns, step = self.claude_turns(self.BUSY + "busy()")
        pids = self.left_pids()
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertEqual(len(step["ended_processes"]), 2)
        self.assertEqual(len(step["continuations"]), 1)
        for pid in pids:
            self.assertFalse(Path("/proc", str(pid)).exists(), pid)

    def test_every_process_of_a_left_tree_is_ended_and_named(self):
        self.make_rebase(0, conflict=False)
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="1"):
            ran, _, step = self.claude_turns(f"""
if turn == 0:
    import time
    tree = subprocess.Popen(["bash", "-c", "sleep {HANG_LIMIT + 1} & sleep {HANG_LIMIT + 2}; wait"], start_new_session=True)
    # The bound on what a session leaves starts at the session's end: the whole tree is up by then.
    def started():
        children = Path(f"/proc/{{tree.pid}}/task/{{tree.pid}}/children").read_text().split()
        return sorted(Path(f"/proc/{{pid}}/cmdline").read_bytes() for pid in children)
    end = time.monotonic() + {held_at_sign.PATIENCE}
    while started() != [b"sleep\\0{HANG_LIMIT + 1}\\0", b"sleep\\0{HANG_LIMIT + 2}\\0"]:
        if time.monotonic() >= end:
            Path("missing").write_text(f"no sign: the two sleeps did not start, only {{started()}}")
            break
        time.sleep(0.01)
""")
        missing = Path(self.root, "missing")
        self.assertFalse(missing.exists(), missing.exists() and missing.read_text())
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(sorted(process["command"] for process in step["ended_processes"]),
                         [f"bash -c 'sleep {HANG_LIMIT + 1} & sleep {HANG_LIMIT + 2}; wait'",
                          f"sleep {HANG_LIMIT + 1}", f"sleep {HANG_LIMIT + 2}"])

    def test_a_process_whose_main_thread_has_exited_is_ended_and_named(self):
        self.make_rebase(0, conflict=False)
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="1"):
            ran, turns, step = self.claude_turns(f"""
if turn == 0:
    import os, time
    child = subprocess.Popen([sys.executable, "-c",
        "import ctypes, threading, time; threading.Thread(target=time.sleep, args=({HANG_LIMIT},)).start(); "
        "ctypes.CDLL(None).pthread_exit(None)  # leftover-thread"], start_new_session=True)
    Path("pids").write_text(str(child.pid))
    deadline = time.monotonic() + {HANG_LIMIT}
    while Path(f"/proc/{{child.pid}}/stat").read_text().rsplit(")", 1)[1].split()[0] != "Z":
        assert time.monotonic() < deadline and child.poll() is None
        time.sleep(0.01)
    assert len(os.listdir(f"/proc/{{child.pid}}/task")) == 2
""")
        pid, = self.left_pids()
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertFalse(Path("/proc", str(pid)).exists(), pid)
        process, = step["ended_processes"]
        self.assertIn("# leftover-thread", process["command"])
        self.assertIn("leftover-thread", turns[1]["prompt"])

    def test_a_command_that_ends_by_itself_within_the_bound_is_not_ended(self):
        self.make_rebase(0, conflict=False)
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="30"):
            ran, turns, step = self.claude_turns("""
if turn == 0:
    leave_command_running()
""")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(Path(self.root, "finished").read_text(), "ended")
        self.assertIn("Reaped process results: exit 7.", turns[1]["prompt"])
        self.assertNotIn("have been ended", turns[1]["prompt"])
        self.assertNotIn("ended_processes", step)
        self.assertEqual([r["reason"] for r in step["continuations"]], ["running command"])

    def test_a_long_run_command_is_waited_for_past_the_bound_beside_a_loop_that_is_ended(self):
        self.make_rebase(0, conflict=False)
        for name in ("long-run", "long_run_worker.py"):
            shutil.copy2(Path(HARNESS, name), Path(self.root, "harness", name))
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="1"):
            ran, turns, step = self.claude_turns(self.BUSY + f"""
if turn == 0:
    subprocess.run(["harness/long-run", "start", "slow", "sleep 8; echo done > finished; exit 7"],  # limit: outlasts the bound
                   check=True, capture_output=True, timeout={HANG_LIMIT})
    busy()
""")
        pid, = self.left_pids()
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(Path(self.root, "finished").read_text(), "done\n")
        self.assertEqual(len(turns), 2)
        self.assertIn("Reaped process results: exit 7.", turns[1]["prompt"])
        self.assert_ended(step, pid)
        continuation, = step["continuations"]
        self.assertGreater(continuation["seconds_waited"], 3)

    def test_a_step_that_cannot_be_continued_after_ending_a_loop_fails_and_names_it(self):
        self.make_rebase(0, conflict=False)
        with patch.dict(os.environ, NASHI_AGENT_LEFTOVER_S="1"):
            ran, turns, step = self.claude_turns(self.BUSY + """
out.pop("session_id")
busy()
""")
        pid, = self.left_pids()
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("cannot continue after a leftover process without a recorded session id", ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assert_ended(step, pid)
        self.assertIs(step["ok"], False)

    def test_the_record_hides_a_command_that_names_a_holdout_probe(self):
        self.make_rebase(0, conflict=False)
        write(Path(self.root, HELD).with_name("zz_leftover.swift"), "// probe\n")
        os.makedirs(Path(self.root, "conformance/probes"))
        write(Path(self.root, ".claude/agents/nashi-reviewer.md"), "---\nmodel: demo\n---\nReview.\n")
        write(Path(self.root, "claude"), """#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path
sys.stdin.read()
if not Path("started").exists():
    Path("started").touch()
    for name in ("zz_leftover", "plain"):
        subprocess.Popen([sys.executable, "-c", "import time; time.sleep(HANG_LIMIT)", name], start_new_session=True)
print(json.dumps({"session_id": "s", "result": "done"}))
""".replace("HANG_LIMIT", str(HANG_LIMIT)), 0o755)
        shutil.copy2(Path(HARNESS, "holdout_names.py"), Path(self.root, "harness/holdout_names.py"))
        ran = self.run_it("reviewer", stdin="Review.", env={
            "PATH": self.root + os.pathsep + os.environ["PATH"], "NASHI_AGENT_LEFTOVER_S": "1"})
        self.assertEqual(ran.returncode, 0, ran.stderr)
        text = Path(self.root, "steps.jsonl").read_text()
        self.assertNotIn("zz_leftover", text)
        commands = sorted(process["command"] for process in json.loads(text)["ended_processes"])
        self.assertEqual(len(commands), 2)
        self.assertTrue(commands[0].endswith(" plain"), commands)
        self.assertRegex(commands[1], r"\Asha256:[0-9a-f]{64}\Z")

    # An app of `nashi run`: it starts a process of its own and records both ids in `apps`.
    APP = f"""#!/usr/bin/env python3
import os, subprocess, sys, time
child = subprocess.Popen([sys.executable, "-c", "import time; time.sleep({HANG_LIMIT})  # leftover-app-child"])
with open("apps", "a") as stream:
    stream.write(f"{{os.getpid()}} {{child.pid}}\\n")
time.sleep({HANG_LIMIT})  # leftover-app
"""

    # What a stub session or a command of one uses to run that app with the checkout's `nashi`.
    NASHI_RUN = f"""
import subprocess, sys, time
from pathlib import Path

def nashi(*args):
    return [sys.executable, {os.path.join(ROOT, "nashi")!r}, *args]

def run_app():
    started = len(Path("apps").read_text().splitlines()) if Path("apps").exists() else 0
    subprocess.run(nashi("run", "demo"), check=True, capture_output=True, timeout={HANG_LIMIT})
    apps_recorded(started + 1)

def apps_recorded(count):
    deadline = time.monotonic() + {HANG_LIMIT}
    while not Path("apps").exists() or len(Path("apps").read_text().splitlines()) < count:
        assert time.monotonic() < deadline
        time.sleep(0.01)

def running(pid):
    try:
        return Path(f"/proc/{{pid}}/stat").read_text().rpartition(")")[2].split()[0] not in ("Z", "X")
    except FileNotFoundError:
        return False
"""

    def install_app(self):
        write(Path(self.root, "leftover_app.py"), self.APP, 0o755)
        subprocess.run([sys.executable, os.path.join(ROOT, "nashi"), "install", "demo", "leftover_app.py"],
                       cwd=self.root, check=True, capture_output=True, timeout=HANG_LIMIT)
        self.addCleanup(self.stop_apps)

    def app_pids(self):
        return [int(pid) for pid in Path(self.root, "apps").read_text().split()]

    def stop_apps(self):
        for pid in self.app_pids() if Path(self.root, "apps").exists() else ():
            try:
                if "leftover" in Path(f"/proc/{pid}/cmdline").read_text():
                    os.kill(pid, signal.SIGKILL)
            except (FileNotFoundError, ProcessLookupError):
                pass

    def assert_apps_ended(self, step, pids):
        for pid in pids:
            self.assertFalse(Path("/proc", str(pid)).exists(), pid)
        ended = [process for process in step["ended_processes"] if process.get("kind") == "app"]
        self.assertEqual(len(ended), len(pids), step["ended_processes"])
        self.assertEqual(sum("leftover_app.py" in process["command"] for process in ended), len(pids) // 2, ended)
        self.assertEqual(sum("# leftover-app-child" in process["command"] for process in ended), len(pids) // 2, ended)
        self.assertNotIn("terminated_descendants", step)

    def test_an_app_left_alone_is_ended_at_once_with_what_it_started(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        # The bound stays at ten minutes, past the limit of this run.
        ran, turns, step = self.claude_turns(self.NASHI_RUN + "run_app()\n")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 0"}), ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assert_apps_ended(step, self.app_pids())
        self.assertEqual(len(step["ended_processes"]), 2)
        self.assertNotIn("continuations", step)

    def test_a_run_that_waits_for_a_left_app_ends_with_it(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        for name in ("long-run", "long_run_worker.py"):
            shutil.copy2(Path(HARNESS, name), Path(self.root, "harness", name))
        # Behind wrappers that have nothing else to do: `timeout`, and the worker of long-run.
        ran, turns, step = self.claude_turns(self.NASHI_RUN + f"""
with open("waited", "w") as output:
    subprocess.Popen(["timeout", "{HANG_LIMIT}", *nashi("run", "demo", "--wait")], stdout=output,
                     stderr=subprocess.STDOUT, start_new_session=True)
apps_recorded(1)
subprocess.run(["harness/long-run", "start", "waiting", *nashi("run", "demo", "--wait")],
               check=True, capture_output=True, timeout={HANG_LIMIT})
apps_recorded(2)
""")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 0"}), ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assert_apps_ended(step, self.app_pids())
        self.assertEqual(len(step["ended_processes"]), 4)
        self.assertNotIn("continuations", step)
        self.assertEqual(Path(self.root, ".harness/long-run/waiting/exit").read_text(), "4\n")
        self.assertIn("app exited with status -9", Path(self.root, "waited").read_text())

    def test_an_app_beside_a_command_still_at_work_is_ended_and_the_command_waited_for(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        command = self.NASHI_RUN + f"""
deadline = time.monotonic() + {HANG_LIMIT}
while any(running(pid) for pid in map(int, Path("apps").read_text().split())):
    assert time.monotonic() < deadline
    time.sleep(0.05)
Path("finished").write_text("after the app")
raise SystemExit(7)
"""
        ran, turns, step = self.claude_turns(self.NASHI_RUN + f"""
if turn == 0:
    run_app()
    subprocess.Popen([sys.executable, "-c", {command!r}], start_new_session=True)
""")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(Path(self.root, "finished").read_text(), "after the app")
        self.assertEqual(len(turns), 2)
        self.assertIn("Reaped process results: exit 7.", turns[1]["prompt"])
        self.assertNotIn("Processes your session left", turns[1]["prompt"])
        self.assert_apps_ended(step, self.app_pids())
        self.assertEqual([r["reason"] for r in step["continuations"]], ["running command"])

    def test_an_app_that_a_running_test_started_is_left_alone_until_the_test_ends(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        # One app is driven after its `nashi run` has exited, one is waited for by the test's `nashi run --wait`.
        test = self.NASHI_RUN + """
run_app()
waiting = subprocess.Popen(nashi("run", "demo", "--wait"), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
apps_recorded(2)
Path("started").touch()
time.sleep(2)
alive = [running(pid) for pid in map(int, Path("apps").read_text().split())]
Path("alive").write_text(f"{alive} {waiting.poll()}")
waiting.kill()
waiting.wait()
"""
        ran, turns, step = self.claude_turns(self.NASHI_RUN + f"""
if turn == 0:
    subprocess.Popen([sys.executable, "-c", {test!r}], start_new_session=True)
    deadline = time.monotonic() + {HANG_LIMIT}
    while not Path("started").exists():
        assert time.monotonic() < deadline
        time.sleep(0.01)
""")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(Path(self.root, "alive").read_text(), "[True, True, True, True] None")
        self.assertEqual(len(turns), 2)
        self.assert_apps_ended(step, self.app_pids())
        self.assertEqual([r["reason"] for r in step["continuations"]], ["running command"])

    def test_a_shell_with_more_to_do_keeps_the_app_that_its_run_waits_for(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        for name in ("long-run", "long_run_worker.py"):
            shutil.copy2(Path(HARNESS, name), Path(self.root, "harness", name))
        # What the shell goes on to do while its own `nashi run --wait` waits: it looks at the app.
        check = self.NASHI_RUN + """
own = int(sys.argv[1])
apps_recorded(2)
time.sleep(2)
pid = int(Path("apps").read_text().splitlines()[own].split()[0])
Path(f"alive{own}").write_text(str(running(pid)))
"""
        ran, turns, step = self.claude_turns(self.NASHI_RUN + f"""
import shlex
write_check = Path("check.py").write_text({check!r})
if turn == 0:
    def script(own):
        return (shlex.join(nashi("run", "demo", "--wait")) + " > /dev/null 2>&1 & "
                + shlex.join([sys.executable, "check.py", str(own)]))
    subprocess.Popen(["bash", "-c", script(0)], start_new_session=True)
    apps_recorded(1)
    subprocess.run(["harness/long-run", "start", "driving", "bash", "-c", script(1)],
                   check=True, capture_output=True, timeout={HANG_LIMIT})
    apps_recorded(2)
""")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual([Path(self.root, f"alive{own}").read_text() for own in (0, 1)], ["True", "True"])
        self.assertEqual(len(turns), 2)
        # The runner ends the first shell's app; the worker of long-run ends what its command left.
        self.assert_apps_ended(step, self.app_pids()[:2])
        for pid in self.app_pids()[2:]:
            self.assertFalse(Path("/proc", str(pid)).exists(), pid)
        self.assertEqual([r["reason"] for r in step["continuations"]], ["running command"])

    def test_a_record_that_a_process_began_after_or_that_names_no_starters_ends_nothing(self):
        self.make_rebase(0, conflict=False)
        # The other commands wait for fresh to exit. If fresh reaches its fallback, it marks that exit.
        command = f"""import os, select, signal, time
from pathlib import Path
session = Path(os.environ["NASHI_SESSION_DIRECTORY"])
(session / "pid").write_text(f"{{os.getpid()}}\\n")
if session.name == "stale":
    os.utime(session / "pid", (time.time() - 3600,) * 2)
if session.name == "fresh":
    def finish_on_alarm(signum, frame):
        (session / "finished").touch()
        raise SystemExit(0)

    signal.signal(signal.SIGALRM, finish_on_alarm)
    signal.alarm({HANG_LIMIT})
    (session / "ready").touch()
    signal.pause()
    raise AssertionError("fresh was not ended by the runner")
fresh = int((session.parent / "fresh" / "pid").read_text())
with os.fdopen(os.pidfd_open(fresh), "rb") as stopped:
    (session / "ready").touch()
    assert select.select([stopped], [], [], {HANG_LIMIT})[0], "fresh did not exit"
(session / "finished").touch()
"""
        ran, _, step = self.claude_turns(f"""
import os, time
if turn == 0:
    end = time.monotonic() + {held_at_sign.PATIENCE}
    commands = []
    for name in ("fresh", "stale", "unrecorded"):
        session = Path(".nashi/sessions", name).resolve()
        session.mkdir(parents=True)
        if name != "unrecorded":
            (session / "starters").write_text('{{"version": 1, "starters": []}}')
        commands.append(subprocess.Popen([sys.executable, "-c", {command!r}], start_new_session=True,
                                         env=dict(os.environ, NASHI_SESSION_DIRECTORY=str(session))))
        while not (session / "ready").exists():
            if time.monotonic() >= end:
                Path("missing-app-sign").write_text(name)
                break
            time.sleep(0.01)
        if not (session / "ready").exists():
            for process in commands:
                process.kill()
            break
""")
        missing = Path(self.root, "missing-app-sign")
        self.assertFalse(missing.exists(), missing.exists() and f"no ready sign from {missing.read_text()}")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual({name: Path(self.root, ".nashi/sessions", name, "finished").exists()
                          for name in ("fresh", "stale", "unrecorded")},
                         {"fresh": False, "stale": True, "unrecorded": True})
        self.assertEqual([process["kind"] for process in step["ended_processes"]], ["app"])

    def test_an_app_that_is_no_descendant_of_the_runner_stays_untouched(self):
        self.make_rebase(0, conflict=False)
        self.install_app()
        subprocess.run([sys.executable, os.path.join(ROOT, "nashi"), "run", "demo"],
                       cwd=self.root, check=True, capture_output=True, timeout=HANG_LIMIT)
        deadline = time.monotonic() + HANG_LIMIT
        while not Path(self.root, "apps").exists() or not Path(self.root, "apps").read_text().endswith("\n"):
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.01)
        outside = self.app_pids()
        ran, turns, step = self.claude_turns(self.NASHI_RUN + "run_app()\n")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        inside = self.app_pids()[len(outside):]
        self.assert_apps_ended(step, inside)
        self.assertEqual(len(step["ended_processes"]), 2)
        for pid in outside:
            self.assertNotEqual(Path(f"/proc/{pid}/stat").read_text().rpartition(")")[2].split()[0], "Z", pid)

    def test_a_leftover_bound_outside_one_to_ten_minutes_is_refused(self):
        for value in ("0", "601", "-1", "nan", "inf", "1.5", ""):
            with self.subTest(value=value):
                ran = self.run_it("implementer", "--show", env={"NASHI_AGENT_LEFTOVER_S": value})
                self.assertEqual(ran.returncode, 1, ran.stdout)
                self.assertIn("NASHI_AGENT_LEFTOVER_S must be an integer from 1 to 600", ran.stderr)

    def planner_session_fixture(self):
        root = Path(self.root)
        write(root / ".claude/agents/nashi-planner.md", "---\nmodel: demo\neffort: high\n---\nPlan.\n")
        write(root / "claude", """#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path

args = sys.argv[1:]
task = sys.stdin.read()
if task.startswith("Read forms ("):
    guidance, task = task.split("\\n\\n", 1)
    assert guidance.count("Read forms (") == 1
    assert "git diff " in guidance and "python3 -c " in guidance
else:
    assert task.endswith("Finish the task and give your final answer.")
session = args[args.index("--resume") + 1] if "--resume" in args else None
with Path("calls.jsonl").open("a") as stream:
    print(json.dumps({"args": args, "task": task}), file=stream)
if session and task == "refused":
    sys.exit("No conversation found with session ID: " + session)
if task == "always-refused":
    sys.exit("No conversation found")
if session and task in ("continued-context", "continued-different"):
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(0.3)"])
if session and task.endswith("Finish the task and give your final answer."):
    previous = json.loads(Path("calls.jsonl").read_text().splitlines()[-2])
    if previous["task"] == "continued-different":
        task = "different"
    else:
        task = "context"
if task == "always-context":
    if not session:
        print(json.dumps({"is_error": True, "result": "Fresh attempt failed"}))
        sys.exit(1)
    task = "context-after-work"
if session and task in ("limit", "context", "context-after-work", "api"):
    error, status = {
        "limit": ("Usage limit reached", 429),
        "context": ("context_length_exceeded", 400),
        "context-after-work": ("context_length_exceeded", 400),
        "api": ("Internal server error", 500),
    }[task]
    print(json.dumps({"is_error": True, "result": error,
                      "api_error_status": status, "session_id": "error-session",
                      "num_turns": int(task == "context-after-work")}))
    sys.exit(1)
if session and task == "different":
    print(json.dumps({"session_id": "unexpected-session", "result": "discard this answer"}))
    sys.exit(0)
if task == "missing-id":
    print(json.dumps({"result": task}))
    sys.exit(0)
print(json.dumps({"session_id": session or task + "-session", "result": task}))
""", 0o755)
        self.planner_state = root / "harness/state/planner-session"
        self.planner_env = {"PATH": self.root + os.pathsep + os.environ["PATH"],
                            "NASHI_LIMIT_TRIES": "1", "NASHI_LIMIT_WAIT_S": "0"}

    def planner_records(self, filename):
        return [json.loads(line) for line in Path(self.root, filename).read_text().splitlines()]

    def plan(self, task, *args):
        return self.run_it("planner", *args, stdin=task, env=self.planner_env)

    def test_planner_saves_session_and_resumes_with_the_new_task(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual((first.returncode, json.loads(first.stdout)), (0, "first"), first.stderr)
        self.assertEqual(self.planner_state.read_text(), "first-session\n")
        shown = self.run_it("--show", "planner", env=self.planner_env)
        self.assertEqual(shown.returncode, 0, shown.stderr)
        first_call, = self.planner_records("calls.jsonl")
        self.assertEqual(first_call["task"], "first")
        self.assertNotIn("--resume", first_call["args"])
        expected = first_call["args"] + ["--resume", "first-session"]
        self.assertEqual(json.loads(shown.stdout)["command"], ["claude", *expected])
        second = self.plan("second")
        self.assertEqual((second.returncode, json.loads(second.stdout)), (0, "second"), second.stderr)
        self.assertEqual(self.planner_records("calls.jsonl"), [first_call, {"args": expected, "task": "second"}])
        self.assertEqual(self.planner_state.read_text(), "first-session\n")
        first_step, second_step = self.planner_records("steps.jsonl")
        self.assertEqual(first_step["session_mode"], "fresh")
        self.assertNotIn("fresh_reason", first_step)
        self.assertEqual(second_step["session_mode"], "resumed")

    def test_planner_replaces_an_unusable_session_once_with_the_same_task(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        for task, reason in (
            ("refused", "Claude refused the stored session id"),
            ("context", "Claude exhausted the session context"),
            ("context-after-work", "Claude exhausted the session context"),
            ("different", "Claude resumed a different session"),
        ):
            with self.subTest(task=task):
                previous = self.planner_state.read_text().strip()
                before = self.planner_records("calls.jsonl")
                steps_before = self.planner_records("steps.jsonl")
                reran = self.plan(task)
                self.assertEqual((reran.returncode, json.loads(reran.stdout)), (0, task), reran.stderr)
                self.assertEqual(self.planner_state.read_text(), task + "-session\n")
                fresh = before[0]["args"]
                self.assertEqual(self.planner_records("calls.jsonl")[len(before):], [
                    {"args": fresh + ["--resume", previous], "task": task},
                    {"args": fresh, "task": task},
                ])
                step, = self.planner_records("steps.jsonl")[len(steps_before):]
                self.assertEqual((step["session_mode"], step["fresh_reason"], step["session"]),
                                 ("fresh", reason, task + "-session"))

    def test_planner_replays_the_original_task_when_a_continuation_loses_the_session(self):
        self.make_rebase(0, conflict=False)
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        for task, reason in (
            ("continued-context", "Claude exhausted the session context"),
            ("continued-different", "Claude resumed a different session"),
        ):
            with self.subTest(task=task):
                previous = self.planner_state.read_text().strip()
                before = self.planner_records("calls.jsonl")
                ran = self.plan(task)
                self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, task), ran.stderr)
                self.assertEqual(self.planner_state.read_text(), task + "-session\n")
                resumed, continued, fresh = self.planner_records("calls.jsonl")[len(before):]
                expected = before[0]["args"] + ["--resume", previous]
                self.assertEqual(resumed, {"args": expected, "task": task})
                self.assertEqual(continued["args"], expected)
                self.assertTrue(continued["task"].endswith("Finish the task and give your final answer."))
                self.assertEqual(fresh, {"args": before[0]["args"], "task": task})
                step = self.planner_records("steps.jsonl")[-1]
                self.assertEqual((step["session_mode"], step["fresh_reason"], step["session"]),
                                 ("fresh", reason, task + "-session"))

    def test_planner_rejects_an_answer_without_a_session_id(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        ran = self.plan("missing-id")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""), ran.stderr)
        self.assertIn("Claude answered without a valid planner session id", ran.stderr)
        first_call, resumed = self.planner_records("calls.jsonl")
        self.assertEqual(resumed, {"args": first_call["args"] + ["--resume", "first-session"],
                                   "task": "missing-id"})
        self.assertEqual(self.planner_state.read_text(), "first-session\n")

    def test_planner_keeps_session_on_limit_and_other_api_errors(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        limited = self.plan("limit")
        self.assertEqual((limited.returncode, limited.stdout), (75, ""), limited.stderr)
        failed = self.plan("api")
        self.assertEqual((failed.returncode, failed.stdout), (1, ""), failed.stderr)
        self.assertEqual(self.planner_state.read_text(), "first-session\n")
        first_call, limit_call, api_call = self.planner_records("calls.jsonl")
        expected = first_call["args"] + ["--resume", "first-session"]
        self.assertEqual(limit_call, {"args": expected, "task": "limit"})
        self.assertEqual(api_call, {"args": expected, "task": "api"})
        _, limited_step, failed_step = self.planner_records("steps.jsonl")
        for step in (limited_step, failed_step):
            self.assertEqual(step["session_mode"], "resumed")
            self.assertNotIn("fresh_reason", step)

    def test_failed_fresh_attempt_keeps_the_id_and_ends_the_step(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        failed = self.plan("always-refused")
        self.assertEqual((failed.returncode, failed.stdout), (1, ""), failed.stderr)
        first_call, resumed, fresh = self.planner_records("calls.jsonl")
        self.assertEqual(resumed, {"args": first_call["args"] + ["--resume", "first-session"],
                                   "task": "always-refused"})
        self.assertEqual(fresh, {"args": first_call["args"], "task": "always-refused"})
        self.assertEqual(self.planner_state.read_text(), "first-session\n")
        _, step = self.planner_records("steps.jsonl")
        self.assertEqual((step["ok"], step["session_mode"], step["fresh_reason"]),
                         (False, "fresh", "Claude refused the stored session id"))

    def test_failed_fresh_attempt_leaves_the_exhausted_id_cleared(self):
        self.planner_session_fixture()
        first = self.plan("first")
        self.assertEqual(first.returncode, 0, first.stderr)
        failed = self.plan("always-context")
        self.assertEqual((failed.returncode, failed.stdout), (1, ""), failed.stderr)
        self.assertIn("Fresh attempt failed", failed.stderr)
        self.assertFalse(self.planner_state.exists())
        first_call, resumed, fresh = self.planner_records("calls.jsonl")
        self.assertEqual(resumed, {"args": first_call["args"] + ["--resume", "first-session"],
                                   "task": "always-context"})
        self.assertEqual(fresh, {"args": first_call["args"], "task": "always-context"})

    def test_other_role_ignores_the_planner_state_file(self):
        self.planner_session_fixture()
        write(self.planner_state, "malformed session file\n")
        ran = self.run_it("reviewer", stdin="review", env=self.planner_env)
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, "review"), ran.stderr)
        call, = self.planner_records("calls.jsonl")
        self.assertNotIn("--resume", call["args"])
        self.assertEqual(self.planner_state.read_text(), "malformed session file\n")
        step, = self.planner_records("steps.jsonl")
        self.assertNotIn("session_mode", step)

    def test_planner_fails_closed_on_invalid_state_entries(self):
        self.planner_session_fixture()
        path = self.planner_state
        path.parent.mkdir()
        target = path.with_name(".other-session")
        write(target, "other-session\n")
        invalid_entries = (
            ("symlink", lambda: path.symlink_to(target), path.unlink, "expected a regular file"),
            ("FIFO", lambda: os.mkfifo(path), path.unlink, "expected a regular file"),
            ("directory", path.mkdir, path.rmdir, "expected a regular file"),
            ("multiple ids", lambda: path.write_text("one\ntwo\n"), path.unlink, "invalid session id"),
            ("empty", path.touch, path.unlink, "invalid session id"),
        )
        for kind, create, remove, diagnostic in invalid_entries:
            with self.subTest(kind=kind):
                create()
                ran = self.plan("first")
                self.assertEqual((ran.returncode, ran.stdout), (1, ""), ran.stderr)
                self.assertIn(diagnostic, ran.stderr)
                self.assertFalse(Path(self.root, "calls.jsonl").exists())
                remove()
        write(path.with_name("Planner-session"), "different-case\n")
        ran = self.plan("first")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        call, = self.planner_records("calls.jsonl")
        self.assertNotIn("--resume", call["args"])
        self.assertEqual(path.read_text(), "first-session\n")
        self.assertEqual(target.read_text(), "other-session\n")

    def claude_turns(self, script, *, item=None):
        root = Path(self.root)
        write(root / ".claude/agents/nashi-planner.md", "---\nmodel: demo\neffort: high\n---\nPlan.\n")
        write(root / "claude", """#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path

session = "09b6ddfe-e753-4100-834a-54f7dc994582"
prompt = sys.stdin.read()
log = Path("turns.jsonl")
turn = len(log.read_text().splitlines()) if log.exists() else 0
with log.open("a") as stream:
    print(json.dumps({"prompt": prompt, "argv": sys.argv[1:]}), file=stream)

def leave_command_running():
    subprocess.Popen([sys.executable, "-c",
        "import time; from pathlib import Path; time.sleep(0.5); "
        "Path('finished').write_text('ended'); raise SystemExit(7)"],
        start_new_session=True)

out = {"session_id": session, "structured_output": {"summary": f"answer from turn {turn}"}}
""" + script + """
print(json.dumps(out))
""", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"]}
        if item:
            env["NASHI_ITEM"] = item
        ran = self.run_it("planner", "--schema", '{"type":"object"}', stdin="Plan.", env=env)
        turns = [json.loads(line) for line in (root / "turns.jsonl").read_text().splitlines()]
        steps = [json.loads(line) for line in (root / "steps.jsonl").read_text().splitlines()]
        self.assertEqual(len(steps), 1)
        return ran, turns, steps[0]

    def test_claude_resumes_the_same_session_and_returns_its_continued_answer(self):
        self.make_rebase(0, conflict=False)
        ran, turns, step = self.claude_turns("""
if turn == 0:
    leave_command_running()
else:
    assert Path("finished").read_text() == "ended"
""")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        first = turns[0]["argv"]
        self.assertEqual(first, ["-p", "--agent", "nashi-planner", "--permission-mode", "auto",
                                 "--output-format", "json", "--disallowedTools",
                                 "Agent,Task,Workflow,CronCreate,RemoteTrigger,Monitor", "--effort", "high",
                                 "--json-schema", '{"type": "object"}'])
        self.assertEqual(step["session"], "09b6ddfe-e753-4100-834a-54f7dc994582")
        self.assertEqual(turns[1]["argv"], first + ["--resume", step["session"]])
        self.assertIn("Reaped process results: exit 7.", turns[1]["prompt"])
        self.assertIn(f"Root checkout {self.root} at ", turns[1]["prompt"])
        self.assertIn("## main\n", turns[1]["prompt"])
        self.assertEqual(len(step["continuations"]), 1)
        waited, = step["descendant_waits"]
        self.assertGreater(waited, 0)
        self.assertEqual(step["continuations"], [
            {"session": step["session"], "reason": "running command", "seconds_waited": waited}
        ])
        self.assertIs(step["ok"], True)

    def test_claude_resume_reports_the_item_worktree_and_its_interrupted_rebase(self):
        wt = self.make_rebase(1, conflict=True)
        ran, turns, step = self.claude_turns("""
wt = ".worktrees/harness_demo"
if turn == 0:
    result = subprocess.run(["git", "-C", wt, "rebase", "main"], capture_output=True)
    assert result.returncode == 1, result.stderr
    leave_command_running()
else:
    subprocess.run(["git", "-C", wt, "rebase", "--abort"], check=True)
""", item="harness/demo")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 1"}), ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertIn(f"Item worktree {wt} at ", turns[1]["prompt"])
        self.assertIn("Complete or abort the rebase.", turns[1]["prompt"])
        self.assertIn("UU base.txt\n", turns[1]["prompt"])
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        self.assertIs(step["ok"], True)

    def test_claude_cannot_continue_without_the_first_session_id(self):
        ran, turns, step = self.claude_turns("""
out.pop("session_id")
leave_command_running()
""")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("without a recorded session id", ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assertIs(step["ok"], False)

    def test_claude_rejects_an_answer_from_a_different_session(self):
        self.make_rebase(0, conflict=False)
        ran, turns, step = self.claude_turns("""
if turn == 0:
    leave_command_running()
else:
    out["session_id"] = "other-session"
""")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("Claude resumed a different session", ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertEqual(len(step["continuations"]), 1)
        self.assertIs(step["ok"], False)

    def test_claude_rejects_a_continuation_without_an_answer(self):
        self.make_rebase(0, conflict=False)
        ran, turns, step = self.claude_turns("""
if turn == 0:
    leave_command_running()
else:
    out.pop("structured_output")
""")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("Claude continuation gave no answer", ran.stderr)
        self.assertEqual(len(turns), 2)
        self.assertEqual(len(step["continuations"]), 1)
        self.assertIs(step["ok"], False)

    def test_claude_fails_after_three_continuations_that_keep_leaving_commands_running(self):
        self.make_rebase(0, conflict=False)
        ran, turns, step = self.claude_turns("leave_command_running()")
        self.assertEqual((ran.returncode, ran.stdout), (1, ""))
        self.assertIn("limit of 3 continuations (running command)", ran.stderr)
        self.assertEqual(len(turns), 4)
        self.assertEqual(len(step["continuations"]), 3)
        self.assertEqual(len(step["descendant_waits"]), 4)
        self.assertIs(step["ok"], False)

    def test_claude_runs_once_when_no_command_is_running(self):
        ran, turns, step = self.claude_turns("")
        self.assertEqual((ran.returncode, json.loads(ran.stdout)), (0, {"summary": "answer from turn 0"}), ran.stderr)
        self.assertEqual(len(turns), 1)
        self.assertNotIn("--resume", turns[0]["argv"])
        self.assertNotIn("continuations", step)
        self.assertIs(step["ok"], True)

    def test_a_duplicate_key_cannot_disappear_when_the_runner_prints_the_answer(self):
        answer = '{"summary":"private text","summary":"s"}'
        write(Path(self.root, "claude"), f"""#!/bin/sh
echo '{{"structured_output":{answer}}}'
""", 0o755)
        write(Path(self.root, "codex"), f"""#!/bin/sh
while [ "$#" -gt 1 ]; do
    if [ "$1" = -o ]; then echo '{answer}' > "$2"; exit $?; fi
    shift
done
exit 2
""", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"]}
        for role, reason in (("reviewer", "exit 0 without a result"), ("implementer", "the answer is not of the schema")):
            with self.subTest(role=role):
                ran = self.run_it(role, "--schema", '{"type":"object"}', stdin="Work.", env=env)
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr),
                                 (1, "", f"agent-run: {role} gave no answer: {reason}\n"))

    def test_answer_text_and_token_counts_cannot_turn_a_failed_answer_into_a_limit_wait(self):
        write(Path(self.root, "claude"), """#!/bin/sh
echo '{"structured_output":{"summary":"quota","summary":"s"}}'
""", 0o755)
        write(Path(self.root, "codex"), """#!/bin/sh
echo '{"type":"turn.completed","usage":{"input_tokens":503}}'
""", 0o755)
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], "NASHI_LIMIT_TRIES": "1", "NASHI_LIMIT_WAIT_S": "0"}
        for role, reason in (("reviewer", "exit 0 without a result"), ("implementer", "exit 0 without an answer")):
            with self.subTest(role=role):
                ran = self.run_it(role, "--schema", '{"type":"object"}', stdin="Work.", env=env)
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr),
                                 (1, "", f"agent-run: {role} gave no answer: {reason}\n"))

    def test_codex_overload_events_and_usage_limit_diagnostics_still_wait(self):
        env = {"PATH": self.root + os.pathsep + os.environ["PATH"], "NASHI_LIMIT_TRIES": "1", "NASHI_LIMIT_WAIT_S": "0"}
        for message, stream in (('{"type":"error","message":"overloaded"}', "stdout"), ("usage limit", "stderr")):
            with self.subTest(stream=stream):
                write(Path(self.root, "codex"), f"""#!/bin/sh
echo '{message}' {'>&2' if stream == 'stderr' else ''}
exit 1
""", 0o755)
                ran = self.run_it("implementer", stdin="Work.", env=env)
                detail = json.dumps(json.loads(message)) if stream == "stdout" else message
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr),
                                 (75, "", f"agent-run: implementer waits on a limit (try 1): exit 1: {detail}\n"))

    def test_a_claude_role_is_a_session_of_its_definition_that_starts_no_agent(self):
        shown = self.command("reviewer", "--schema", '{"type": "object"}')
        command = shown["command"]
        self.assertEqual(command[:4], ["claude", "-p", "--agent", "nashi-reviewer"])
        self.assertEqual(command[command.index("--permission-mode") + 1], "auto")
        denied = command[command.index("--disallowedTools") + 1].split(",")
        for tool in ("Agent", "Task", "Workflow", "CronCreate"):
            self.assertIn(tool, denied)
        self.assertNotIn("--model", command)
        self.assertNotIn("--dangerously-skip-permissions", command)
        self.assertEqual(json.loads(command[command.index("--json-schema") + 1]), {"type": "object"})
        self.assertEqual(shown["cwd"], self.root)

    def test_a_codex_role_runs_its_model_under_the_hook_with_the_sandbox_on(self):
        codex_home = os.path.join(self.root, "codex config")
        shown = self.command("implementer", env={"CODEX_HOME": codex_home})
        command = shown["command"]
        self.assertEqual(command[:2], ["codex", "exec"])
        self.assertEqual(command[command.index("-m") + 1], "gpt-6.3-astra")
        self.assertEqual(shown["env"], {"NASHI_ROLE": "implementer"})
        hooks = [word for word in command if word.startswith("hooks.PreToolUse=")]
        self.assertEqual(len(hooks), 1)
        self.assertIn(os.path.join(self.root, ".claude/hooks/codex.py"), hooks[0])
        self.assertIn('matcher="*"', hooks[0])
        self.assertIn('default_permissions="nashi-worker"', command)
        config = next(word for word in command if word.startswith("permissions.nashi-worker="))
        filesystem = tomllib.loads(config)["permissions"]["nashi-worker"]["filesystem"]
        self.assertEqual(filesystem[":workspace_roots"], "write")
        self.assertEqual(filesystem[os.path.join(codex_home, "sessions")], "none")
        self.assertEqual(filesystem[os.path.join(codex_home, "archived_sessions")], "none")
        self.assertNotIn("--dangerously-bypass-approvals-and-sandbox", command)
        self.assertIn('model_reasoning_effort="high"', command)

    def test_claude_spec_author_cannot_start_monitor(self):
        write(os.path.join(self.root, ".claude/agents/nashi-spec-author.md"),
              "---\nname: nashi-spec-author\nmodel: claude-opus-5-5\n---\n\nSpecify.\n")
        command = self.command("spec-author")["command"]
        self.assertIn("Monitor", command[command.index("--disallowedTools") + 1].split(","))
        self.assertNotIn("--settings", command)

    def test_the_sandbox_is_off_only_where_the_human_said_so(self):
        for env, home_line in (({"NASHI_CODEX_SANDBOX": "off"}, None), ({}, "export NASHI_CODEX_SANDBOX=off\n")):
            with self.subTest(env=env, home_line=home_line):
                if home_line:
                    write(os.path.join(self.root, "home/.nashi.env"), home_line)
                command = self.command("implementer", env=env)["command"]
                self.assertIn("--dangerously-bypass-approvals-and-sandbox", command)
                self.assertNotIn("-s", command)
                self.assertNotIn('default_permissions="nashi-worker"', command)
                self.assertEqual(len([word for word in command if word.startswith("hooks.PreToolUse=")]), 1)
        self.assertNotEqual(self.run_it("implementer", "--print-command", env={"NASHI_CODEX_SANDBOX": "maybe"}).returncode, 0)

    def test_a_bad_command_line_or_definition_is_refused(self):
        self.assertEqual(self.run_it().returncode, 2)
        self.assertEqual(self.run_it("Implementer").returncode, 2)
        self.assertNotEqual(self.run_it("planner", "--print-command").returncode, 0)
        self.assertNotEqual(self.run_it("reviewer", "--schema", "{", "--print-command").returncode, 0)
        self.assertNotEqual(self.run_it("reviewer", stdin="").returncode, 0)
        write(os.path.join(self.root, ".claude/agents/nashi-reviewer.md"), "---\nname: nashi-reviewer\nmodel: m\nharness: other\n---\n\nReview.\n")
        self.assertNotEqual(self.run_it("reviewer", "--print-command").returncode, 0)

    def test_the_schema_given_to_codex_requires_every_property(self):
        import importlib.util
        from importlib.machinery import SourceFileLoader
        loader = SourceFileLoader("agent_run", os.path.join(HARNESS, "agent-run"))
        module = importlib.util.module_from_spec(importlib.util.spec_from_loader("agent_run", loader))
        with patch.object(sys, "path", [HARNESS, *sys.path]):
            loader.exec_module(module)
        schema = {"type": "object", "properties": {"a": {"type": "string"}, "b": {"type": "array", "items": {"type": "object", "properties": {"c": {"type": "integer"}}}}}, "required": ["a"]}
        made = module.strict(schema)
        self.assertEqual(made["required"], ["a", "b"])
        self.assertIs(made["additionalProperties"], False)
        self.assertEqual(made["properties"]["b"]["items"]["required"], ["c"])
        self.assertEqual(schema["required"], ["a"])


class LoadTest(unittest.TestCase):
    """tools/load: which items take one of the places."""

    def setUp(self):
        self.root = Path(os.path.realpath(self.enterContext(tempfile.TemporaryDirectory())))
        (self.root / "tools").mkdir()
        (self.root / "harness").mkdir()
        shutil.copy(os.path.join(ROOT, "tools/load"), self.root / "tools/load")
        for name in ("work_cpu.py", "landing_line.py", "landing_group.py", "long_run_worker.py"):
            shutil.copy(Path(ROOT, "harness", name), self.root / "harness" / name)
        write(self.root / "harness/oracle-request", "import sys\nprint(1, flush=True)\nsys.stdin.read()\n")
        samples = self.root / "home/.cache/nashi-profiler/utilization.tsv"
        samples.parent.mkdir(parents=True)
        samples.write_text("%f\t20\n" % (time.time() + 30))  # limit: a sample's stamp, no wait
        for command in (["init", "-q", "-b", "main"], ["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "a"]):
            subprocess.run(["git", "-C", self.root, *command], check=True)

    def items(self, *names):
        for name in names:
            subprocess.run(["git", "-C", self.root, "worktree", "add", "-q", "-b", "item/" + name, self.root / ".worktrees" / name], check=True)

    def request(self, item, *arguments):
        process = subprocess.Popen([sys.executable, self.root / "harness/oracle-request", *arguments], cwd=self.root / ".worktrees" / item,
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.addCleanup(process.communicate)
        process.stdout.readline()

    def load(self, at_work, worktrees, *options, script="tools/load"):
        env = dict(os.environ, HOME=str(self.root / "home"), NASHI_MAX_ITEMS=str(at_work), NASHI_MAX_WORKTREES=str(worktrees))
        done = subprocess.run([sys.executable, self.root / script, *options], env=env, capture_output=True, text=True, check=True)
        found = json.loads(done.stdout)
        # The free memory of the machine the test runs on decides nothing here.
        if found["mem_available_gib"] <= 8.1:
            self.skipTest("not enough free memory for any item")
        return found["items"], found["waiting"], found["room"]

    def test_an_item_that_waits_for_an_area_takes_no_place(self):
        self.items("A_a", "B_b", "C_c")
        self.assertEqual(self.load(3, 9), (3, 0, False))
        self.assertEqual(self.load(4, 9), (3, 0, True))
        self.request("A_a", "--area", "A/a")
        self.request("A_a", "--area", "A/b")
        self.assertEqual(self.load(3, 9), (3, 1, True))
        self.assertEqual(self.load(2, 9), (3, 1, False))
        self.assertEqual(self.load(3, 3), (3, 1, False))

    def test_the_other_items_leave_two_places_free_for_the_first_app(self):
        self.items("A_a", "B_b", "C_c")
        for at_work, worktrees, room in ((5, 9, False), (6, 9, True), (9, 5, False), (9, 6, True)):
            with self.subTest(at_work=at_work, worktrees=worktrees):
                self.assertEqual(self.load(at_work, worktrees, "--beside-first-app")[2], room)
        # The first app's items and a queue without one have every place.
        for options in ((), ("--first-app",)):
            self.assertEqual(self.load(4, 4, *options)[2], True)
            self.assertEqual(self.load(3, 9, *options)[2], False)
            self.assertEqual(self.load(9, 3, *options)[2], False)

    def test_busy_cpus_hold_a_first_app_item_back_only_from_the_twelfth_item_at_work(self):
        (self.root / "home/.cache/nashi-profiler/utilization.tsv").write_text("%f\t99\n" % (time.time() + 30))  # limit: a sample's stamp, no wait
        self.items(*("A_%d" % n for n in range(11)))
        env = unittest.mock.patch.dict(os.environ)
        env.start()
        self.addCleanup(env.stop)
        os.environ.pop("NASHI_FULL_CPU_ITEMS", None)
        self.assertEqual(self.load(20, 30), (11, 0, False))
        self.assertEqual(self.load(20, 30, "--beside-first-app")[2], False)
        self.assertEqual(self.load(20, 30, "--first-app")[2], True)
        self.assertEqual(self.load(20, 30, "--first-app", "A_1")[2], True)
        self.items("A_11")
        self.assertEqual(self.load(20, 30, "--first-app"), (12, 0, False))
        self.assertEqual(self.load(20, 30, "--first-app", "A_1")[2], False)
        # A run that waits for the oracle is not at work.
        self.request("A_1", "--area", "A/a")
        self.assertEqual(self.load(20, 30, "--first-app"), (12, 1, True))
        self.assertEqual(self.load(20, 30)[2], False)
        self.assertEqual(self.load(20, 30, "--beside-first-app")[2], False)

    def test_the_memory_limit_holds_for_a_first_app_item(self):
        script = (self.root / "tools/load").read_text()
        self.assertIn("ITEM_PEAK_GIB = 8 ", script)
        write(self.root / "tools/load-full", script.replace("ITEM_PEAK_GIB = 8 ", "ITEM_PEAK_GIB = 10 ** 9 "))
        self.items("A_a")
        env = dict(os.environ, HOME=str(self.root / "home"))
        for options in ((), ("--beside-first-app",), ("--first-app", "A_a")):
            done = subprocess.run([sys.executable, self.root / "tools/load-full", *options], env=env,
                                  capture_output=True, text=True, check=True)
            self.assertIs(json.loads(done.stdout)["room"], False, options)

    def test_load_refuses_an_option_it_does_not_know(self):
        for options in (("--first",), ("--beside-first-app", "A_a")):
            done = subprocess.run([sys.executable, self.root / "tools/load", *options], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertNotEqual(done.returncode, 0)
            self.assertEqual(done.stdout, "")
            self.assertIn("usage: tools/load", done.stderr)

    # tools/load over a made-up /proc: 4 CPUs, and between its two looks every file of `later`.
    FAKE = """import json, pathlib, runpy, sys, time
root = pathlib.Path(sys.argv[1])
sys.path.insert(0, str(root / "harness"))
import work_cpu
work_cpu.PROC = str(root / "proc")
def advance(seconds):
    for name, text in json.loads((root / "later").read_text()).items():
        (root / "proc" / name).write_text(text)
time.sleep = advance
sys.argv = [str(root / "tools/load")]
runpy.run_path(sys.argv[0], run_name="__main__")
"""

    @staticmethod
    def machine(total, idle):
        return "cpu  %d 0 0 %d 0 0 0 0 0 0\n%s" % (total - idle, idle, "".join("cpu%d 0\n" % n for n in range(4)))

    @staticmethod
    def process(pid, parent, own, ended, start=7):
        words = ["S", str(parent), *["0"] * 9, str(own), "0", str(ended), "0", *["0"] * 4, str(start)]
        return "%d (a b) %s\n" % (pid, " ".join(words))

    def fake_load(self, samples, run_ticks, other_ticks, record=None):
        """(work_build, room) on 4 CPUs that are 99% busy over 1200 ticks. The run's root 100 has
        a child 101 and processes that ended; 200 is not of the run."""
        shutil.rmtree(self.root / "proc", ignore_errors=True)
        before = {"stat": self.machine(10000, 1000), "100/stat": self.process(100, 1, 50, 0),
                  "101/stat": self.process(101, 100, 10, 0), "200/stat": self.process(200, 1, 10, 0)}
        for name, text in before.items():
            write(self.root / "proc" / name, text)
        # Half of the run's time is its child's, half that of processes that ended.
        later = {"stat": self.machine(11200, 1012), "101/stat": self.process(101, 100, 10 + run_ticks // 2, 0),
                 "100/stat": self.process(100, 1, 50, run_ticks - run_ticks // 2),
                 "200/stat": self.process(200, 1, 10 + other_ticks, 0)}
        write(self.root / "later", json.dumps(later))
        now = time.time()
        path = self.root / "harness/state/work-build-cpu.json"
        if record is None:
            seconds = run_ticks / 1200 * 4 * 10
            record = json.dumps({"version": 1, "pid": 100, "start": 7, "intervals": [[now - 6, now + 4, seconds]]})
        write(path, record)
        write(self.root / "home/.cache/nashi-profiler/utilization.tsv",
              "".join("%f\t99\n" % stamp for stamp in (now - 1, now + 4)) if samples else "")
        env = dict(os.environ, HOME=str(self.root / "home"))
        done = subprocess.run([sys.executable, "-c", self.FAKE, self.root], env=env, capture_output=True,
                              text=True, check=True, timeout=HANG_LIMIT)
        found = json.loads(done.stdout)
        if found["memory_short"]:
            self.skipTest("not enough free memory for any item")
        self.assertEqual(found["cpu_busy"], 99.0)
        return found["work_build"], found["room"]

    def test_the_processor_time_of_the_work_build_is_not_busy(self):
        for samples in (True, False):
            with self.subTest(samples=samples):
                self.assertEqual(self.fake_load(samples, 1188, 0), (99.0, True))
                # Runs at nice -n 5 fill the machine: they are not of the run, and stay busy.
                self.assertEqual(self.fake_load(samples, 0, 1188), (0.0, False))
                self.assertEqual(self.fake_load(samples, 60, 1128), (5.0, False))

    def test_a_work_build_whose_time_cannot_be_read_is_busy(self):
        for samples in (True, False):
            for record in ("", "[]", '{"version": 1, "pid": 100, "start": 7, "intervals": [[1, 2, NaN]]}'):
                with self.subTest(samples=samples, record=record):
                    self.assertEqual(self.fake_load(samples, 1188, 0, record), (0.0, False))
        # Without samples the run is read as it is now: not when its process is another one.
        other = '{"version": 1, "pid": 100, "start": 8, "intervals": []}'
        self.assertEqual(self.fake_load(False, 1188, 0, other), (0.0, False))
        path = self.root / "harness/state/work-build-cpu.json"
        path.unlink()
        os.mkfifo(path)
        done = subprocess.run([sys.executable, self.root / "tools/load"], env=dict(os.environ, HOME=str(self.root / "home")),
                              capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
        self.assertEqual(json.loads(done.stdout)["work_build"], 0.0)
        self.assertIn("cannot be read and counts as busy", done.stderr)

    def test_a_fuzz_request_leaves_its_item_at_work(self):
        self.items("A_a")
        self.request("A_a", "fuzz/Foundation/batches/a.json", "--timeout", str(8 * HANG_LIMIT))
        self.assertEqual(self.load(1, 9), (1, 0, False))


class FirstAppDispatchTest(Scratch):
    """The dispatcher with first-app lines (harness/run-priority.md): priorities and room."""

    FLOW = """#!/usr/bin/env python3
import json, os, sys, time
slug = json.loads(sys.argv[2])["id"].replace("/", "_")
with open("priority-" + slug + ".tmp", "w") as f:
    f.write(str(os.nice(0)))
os.replace("priority-" + slug + ".tmp", "priority-" + slug)
end = time.monotonic() + HANG_LIMIT
while not os.path.exists("release") and time.monotonic() < end:
    time.sleep(0.05)
""".replace("HANG_LIMIT", str(HANG_LIMIT))

    def prepare(self, load):
        write(Path(self.root, "harness/run-flow"), self.FLOW, 0o755)
        write(Path(self.root, "tools/load"), "#!/usr/bin/env python3\nimport json, sys\n"
              "open('load-calls', 'a').write(json.dumps(sys.argv[1:]) + '\\n')\n" + load, 0o755)
        write(Path(self.root, "BACKLOG.md"), "# Backlog\n\n## M6 Harness\n\n- [ ] fix A/other -- Other.\n\n"
              "## M14 First app first\n\n- [ ] fix A/first -- First.\n")
        git(self.root, "commit", "-qm", "two items", "--", "BACKLOG.md")
        # The runs end before the scratch directory goes.
        self.addCleanup(self.release)

    def release(self):
        Path(self.root, "release").touch()
        for started in [event for event in self.events() if event["event"] == "item-started"]:
            end = time.monotonic() + HANG_LIMIT
            while Path(f"/proc/{started['pid']}").exists() and time.monotonic() < end:
                time.sleep(0.05)

    def priority(self, slug):
        record = Path(self.root, "priority-" + slug)
        end = time.monotonic() + HANG_LIMIT
        while not record.exists():
            self.assertLess(time.monotonic(), end, "the run of %s did not start" % slug)
            time.sleep(0.05)
        return int(record.read_text())

    def calls_of_load(self):
        return [json.loads(line) for line in Path(self.root, "load-calls").read_text().splitlines()]

    def test_every_other_items_run_has_a_lower_priority_and_is_named_to_load(self):
        self.prepare("print(json.dumps({'room': True}))\n")
        self.start()
        self.assertEqual(self.priority("A_other"), min(19, os.nice(0) + 5))
        self.assertEqual(self.priority("A_first"), os.nice(0))
        calls = self.calls_of_load()
        self.assertEqual(calls[0], ["--beside-first-app"])
        self.assertIn(["--first-app", "A_other"], calls)

    def test_an_item_without_room_does_not_hold_back_the_first_apps(self):
        self.prepare("print(json.dumps({'room': '--first-app' in sys.argv}))\n")
        self.start()
        self.assertEqual(self.priority("A_first"), os.nice(0))
        self.assertEqual([event["item"] for event in self.events() if event["event"] == "item-started"], ["A/first"])


class FirstRankDispatchTest(FirstAppDispatchTest):
    """The first rank (harness/run-priority.md): what the first app's `app` line waits for."""

    # The inherited tests are of a backlog without an app line, and run in their own class.
    test_every_other_items_run_has_a_lower_priority_and_is_named_to_load = None
    test_an_item_without_room_does_not_hold_back_the_first_apps = None

    # Room once the test has written the file `room`.
    GATED = "import os\nprint(json.dumps({'room': os.path.exists('room')}))\n"
    LOWER = min(19, os.nice(0) + 5)

    def queue(self, *app_and_first_app, other=("- [ ] fix A/outside -- Outside.",)):
        write(Path(self.root, "BACKLOG.md"), "\n".join(
            ["# Backlog", "", "## M6 Harness", "", *other, "", "## M14 First app first", "", *app_and_first_app, ""]))
        git(self.root, "commit", "-qm", "queue", "--", "BACKLOG.md")

    def started(self, item):
        self.wait_for(lambda line: line["event"] == "item-started" and line["item"] == item)
        return self.priority(item.replace("/", "_"))

    def test_a_chain_of_two_steps_is_of_the_first_rank_under_any_heading(self):
        self.prepare("print(json.dumps({'room': True}))\n")
        self.queue("- [ ] fix A/aside -- Aside.", "- [ ] app App/build after=A/middle -- Build.",
                   "- [ ] fix A/middle after=A/deep -- Middle.", other=("- [ ] fix A/deep -- Deep.",))
        self.start()
        self.assertEqual(self.started("A/deep"), os.nice(0))
        self.assertEqual(self.started("A/aside"), self.LOWER)
        calls = self.calls_of_load()
        self.assertEqual(calls[0], ["--first-app"])
        self.assertIn(["--beside-first-app"], calls)
        answer = json.loads(self.dispatch("status", "--json").stdout)
        self.assertEqual(answer["first_rank"], ["A/deep", "A/middle", "App/build"])
        self.assertEqual({run["item"]: run.get("lower_priority", False) for run in answer["runs"]},
                         {"A/deep": False, "A/aside": True})
        text = self.dispatch("status").stdout.splitlines()
        self.assertIn("first rank: A/deep, A/middle, App/build", text)
        marked = {line.split()[0]: "(lower priority)" in line for line in text if " fix " in line and " min " in line}
        self.assertEqual(marked, {"A/deep": False, "A/aside": True})

    def test_an_item_joins_or_leaves_the_chain_between_two_ticks(self):
        self.prepare(self.GATED)
        lines = ("- [ ] fix A/leaves -- Leaves.", "- [ ] fix A/joins -- Joins.")
        self.queue("- [ ] app App/build after=A/leaves -- Build.", *lines, other=())
        self.start()
        calls = Path(self.root, "load-calls")

        def ticks_asked(count):
            end = time.monotonic() + HANG_LIMIT
            while not calls.exists() or len(calls.read_text().splitlines()) < count:
                self.assertLess(time.monotonic(), end, "the dispatcher did not ask for room")
                time.sleep(0.05)
            return len(calls.read_text().splitlines())

        asked = ticks_asked(1)
        self.assertEqual(json.loads(self.dispatch("status", "--json").stdout)["first_rank"], ["A/leaves", "App/build"])
        self.queue("- [ ] app App/build after=A/joins -- Build.", *lines, other=())
        # A tick asks twice without room, so the third call from here is of a tick on the new backlog.
        ticks_asked(max(asked, len(calls.read_text().splitlines())) + 3)
        Path(self.root, "room").touch()
        self.assertEqual(self.started("A/joins"), os.nice(0))
        self.assertEqual(self.started("A/leaves"), self.LOWER)

    def test_without_the_app_line_the_heading_decides(self):
        self.prepare("print(json.dumps({'room': True}))\n")
        self.queue("- [ ] fix A/one -- One.", "- [ ] fix A/two after=A/one -- Two.")
        self.start()
        self.assertEqual(self.started("A/one"), os.nice(0))
        self.assertEqual(self.started("A/outside"), self.LOWER)
        answer = json.loads(self.dispatch("status", "--json").stdout)
        self.assertNotIn("first_rank", answer)
        self.assertNotIn("first rank:", self.dispatch("status").stdout)

    def test_a_first_rank_item_starts_while_a_run_of_lower_priority_is_at_work(self):
        # Busy CPUs: beside the first app there is room once, and for the first rank only beside
        # a named run of lower priority (LoadTest holds that tools/load decides so).
        self.prepare("import os\n"
                     "print(json.dumps({'room': sys.argv[1:] == ['--first-app', 'A_aside'] if os.path.exists("
                     "'priority-A_aside') else sys.argv[1:] == ['--beside-first-app']}))\n")
        self.queue("- [ ] fix A/aside -- Aside.", "- [ ] app App/build after=A/needed -- Build.",
                   "- [ ] fix A/needed -- Needed.", other=())
        self.start()
        self.assertEqual(self.started("A/aside"), self.LOWER)
        self.assertEqual(self.started("A/needed"), os.nice(0))


def codex_cd(command, cwd):
    return shlex.join(["cd", "--", str(cwd)]) + " && " + command


class CodexHookTest(unittest.TestCase):
    """.claude/hooks/codex.py gives a Codex session the rules of pretool.py for its role."""
    HOOK = os.path.join(ROOT, ".claude", "hooks", "codex.py")
    WT = os.path.join(ROOT, ".worktrees", "Foundation_Demo")

    def setUp(self):
        state = tempfile.TemporaryDirectory()
        self.addCleanup(state.cleanup)
        self.state = state.name

    def hook_env(self, **extra):
        """The hooks here are the checkout's own; what they record goes elsewhere."""
        return dict(scratch_env(), NASHI_STATE_DIR=self.state, **extra)

    def hook(self, event, role="implementer"):
        env = self.hook_env()
        if role is not None:
            env["NASHI_ROLE"] = role
        text = event if isinstance(event, str) else json.dumps(event)
        return subprocess.run([sys.executable, self.HOOK], input=text, capture_output=True, text=True, env=env, timeout=HANG_LIMIT)

    def bash(self, command, cwd=ROOT, *, codex=True):
        if codex and not command.startswith("cd "):
            command = codex_cd(command, cwd)
        return {"hook_event_name": "PreToolUse", "tool_name": "Bash", "tool_input": {"command": command}, "cwd": cwd}

    def patch(self, *headers, cwd=WT):
        headers = [verb + ": " + os.path.join(cwd, path) for verb, path in
                   (header.split(": ", 1) for header in headers)]
        text = "*** Begin Patch\n" + "".join("*** %s\n+x\n" % header for header in headers) + "*** End Patch"
        return {"hook_event_name": "PreToolUse", "tool_name": "apply_patch", "tool_input": {"command": text}, "cwd": cwd}

    def test_both_hooks_use_the_resolution_assignment(self):
        owned = "conformance/probes/Demo/Zed/assigned.swift"
        neighbor = "conformance/probes/Demo/Zed/neighbor.swift"
        snapshot = os.path.join(ROOT, "harness", "state", "snapshot-test")
        env = self.hook_env(NASHI_ROLE="implementer", CLAUDE_PROJECT_DIR=ROOT,
                            NASHI_ITEM=ITEM, NASHI_REBASE_PATHS=json.dumps([owned]),
                            NASHI_REBASE_INPUTS=json.dumps([snapshot]))
        for hook in ("pretool.py", "codex.py"):
            def bash(command, cwd=ROOT):
                return self.bash(command, cwd, codex=hook == "codex.py")

            def check(event, expected):
                with self.subTest(hook=hook, event=event):
                    ran = subprocess.run([sys.executable, os.path.join(ROOT, ".claude/hooks", hook)],
                                         input=json.dumps(dict(event, agent_type="nashi-implementer")),
                                         capture_output=True, text=True, env=env, timeout=HANG_LIMIT)
                    self.assertEqual(ran.returncode, expected, ran.stderr)
                    if expected:
                        self.assertIn("during a rebase resolution", ran.stderr)

            for path, expected in ((owned, 0), (neighbor, 2), ("Sources/demo.txt", 2)):
                for command in (f"cat {path}", f"echo x > {path}", f"git status --short -- {path}",
                                f"git diff -- {path}", f"git show :2:{path}",
                                f"rg -n -C 4 '<<<<<<<|=======|>>>>>>>' {path}",
                                f"grep -n -F '<<<<<<<' {path}", f"sed -n 638,647p {path}",
                                f"grep -n -E '^(<<<<<<<|>>>>>>>)' {path}",
                                f"grep -E -n '^(<<<<<<<|>>>>>>>)' {path}",
                                f"grep -n -E -A 2 -B 2 '<{{7}}' {path}",
                                f"grep -E -n -C 2 --context 1 '<{{7}}' {path}",
                                f"grep -n --after-context 2 -E --before-context 2 '<{{7}}' {path}",
                                f"sed -n '1505,1525p;1630,1650p' {path}",
                                f'sed -n "1,2p;3,4p;5,6p" {path}'):
                    check(bash(command, self.WT), expected)
                event = (self.patch(f"Update File: {path}") if hook == "codex.py" else
                         dict(tool_name="Edit", cwd=self.WT, tool_input=dict(file_path=path)))
                check(event, expected)
                if hook == "pretool.py":
                    check(dict(tool_name="Read", cwd=self.WT, tool_input=dict(file_path=path)), expected)
            check(bash(f"cd {self.WT} && git status --short -- {owned}"), 0)
            check(bash(f"cd {ROOT} && git status --short -- {owned}"), 2)
            check(bash(f"cat {snapshot}", self.WT), 0)
            check(bash(f"echo x > {snapshot}", self.WT), 2)
            check(bash(f"cat > {owned} <<'EOF'\ncontents\nEOF", self.WT), 0)
            for command in ("git status", "git diff", "git show HEAD", f"git add -- {owned}",
                            f"git status -- ':(glob){owned}'", f"cat < {neighbor}",
                            f"cat {owned}; cat {neighbor}",
                            f"rg -n 'x' {owned} | cat {neighbor}",
                            f"grep -n \"$(cat {neighbor})\" {owned}",
                            f"grep -n 'x' {owned} > {neighbor}",
                            f"grep -n 'x' {owned}\ncat {neighbor}",
                            f"rg -n 'x' {owned}\r",
                            f"sed -n 1,2p {owned}; cat {neighbor}",
                            f"sed -n '1,2p;w {neighbor}' {owned}"):
                check(bash(command, self.WT), 2)
            holdout = "conformance/holdout"  # the bare directory: no probe is named
            for read in ("grep -n -E 'x'", "grep -E -n 'x'", "sed -n '1,2p;3,4p'"):
                for command in (f"{read} {neighbor}", f"{read} {holdout}", f"{read} {owned} {neighbor}",
                                f"{read} {owned} > {neighbor}", f"{read} < {owned}",
                                f"{read} {owned}; cat {neighbor}", f"{read} {owned} && git add -- {owned}",
                                f"{read} {owned} && git rebase --continue"):
                    check(bash(command, self.WT), 2)
            for command in (f'grep -n -E "$(cat {neighbor})" {owned}', f'grep -E -n "`cat {neighbor}`" {owned}',
                            f'grep -n -E "$HOME" {owned}', f"grep -E -n x* {owned}",
                            f"grep -E 'x' {owned}", f"grep -nE 'x' {owned}", f"grep -En 'x' {owned}",
                            f"rg -E -n 'x' {owned}", f"rg -n -E 'x' {owned}",
                            f"sed -n 1,2p;3,4p {owned}", f"sed -n '1,2p;' {owned}",
                            f"sed -n '1,2p;w {neighbor};3,4p' {owned}", f'sed -n "1,2p;$p" {owned}',
                            f"sed -n -i '1,2p;3,4p' {owned}", f"sed -i -n '1,2p;3,4p' {owned}",
                            f"sed -n '1,2p;3,4p' -i {owned}"):
                check(bash(command, self.WT), 2)
            check(bash(f"grep -n -F '$(cat x); * | >' {owned}", self.WT), 0)
            check(bash(f"grep -n -F 'first\nsecond' {owned}", self.WT), 0)

    def test_harness_root_search_refusal_lists_harness_scopes(self):
        cwd = os.path.join(ROOT, ".worktrees", "harness_demo")
        ran = self.hook(self.bash("rg term .", cwd))
        self.assertEqual(ran.returncode, 2, ran.stderr)
        self.assertIn("scope file commands to harness/, tools/, .claude/", ran.stderr)

    def test_allowed_calls_pass(self):
        for event in (self.bash("ls Sources/Foundation"), self.patch("Add File: Sources/Foundation/Zed.swift"),
                      self.patch("Update File: Sources/Foundation/Zed.swift"),
                      {"tool_name": "update_plan", "tool_input": {"plan": []}, "cwd": ROOT}):
            with self.subTest(event=event):
                ran = self.hook(event)
                self.assertEqual((ran.returncode, ran.stderr), (0, ""))

    def test_implementer_can_filter_piped_input_without_a_search_place(self):
        for command in (
            'rg --files tools harness | rg "dispatch|watch"',
            'rg --files tools harness |\n rg "dispatch|watch"',
            'rg -iedispatch tools',
            'rg -ie dispatch tools',
            'rg --files tools harness | grep -r "dispatch|watch" -',
        ):
            with self.subTest(command=command):
                ran = self.hook(self.bash(command))
                self.assertEqual((ran.returncode, ran.stderr), (0, ""))

    def test_implementer_searches_that_can_reach_the_holdout_are_refused(self):
        for command in (
            'rg --files tools harness | rg --files',
            'rg --files tools harness | rg --type-list',
            'rg --files tools harness | rg --files conformance',
            'rg --files tools harness | rg dispatch conformance',
            'rg --files tools harness | rg -edispatch conformance',
            'rg --files tools harness | rg -iedispatch conformance',
            'rg -tswift dispatch',
            'rg -t swift dispatch',
            "rg -g'*.swift' dispatch",
            'rg --files tools harness | ag "dispatch|watch"',
            'ag dispatch',
            'ag -f dispatch',
            'rg --files tools harness | ag -g dispatch',
            'rg --files tools harness | grep -r dispatch',
            'rg dispatch',
        ):
            with self.subTest(command=command):
                ran = self.hook(self.bash(command))
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertIn("implementers must scope file commands", ran.stderr)

    def test_shell_with_unguarded_fallback_is_refused(self):
        ran = self.hook(self.bash("rg --files tools harness || rg dispatch"))
        self.assertEqual(ran.returncode, 2, ran.stderr)
        self.assertIn("omit the workdir argument", ran.stderr)

    def test_what_the_rules_forbid_the_implementer_is_rejected_with_status_2(self):
        cases = [
            (self.bash("cat " + HELD), "holdout"),
            (self.bash("grep -r count conformance"), "holdout"),
            (self.bash("git push origin main"), "REJECTED"),
            (self.bash("echo x >> CLAUDE.md"), "REJECTED"),
            (self.patch("Update File: conformance/probes/Demo/Zed/zz_none.swift"), "must not change probes"),
            (self.patch("Add File: Sources/Foundation/Zed.swift", "Delete File: conformance/probes/Demo/Zed/zz_none.swift"), "must not change probes"),
            (self.patch("Update File: Sources/Foundation/A.swift", "Move to: conformance/probes/Demo/Zed/zz_other.swift"), "must not change probes"),
            (self.patch("Add File: conformance/goldens/Demo/Zed/zz_none.json"), "goldens"),
            (self.patch("Add File: harness/land"), "REJECTED"),
            (self.patch("Add File: Sources/Foundation/Zed.swift", cwd=ROOT), "only inside their item worktree"),
            ({"tool_name": "mcp__files__read", "tool_input": {}, "cwd": ROOT}, "starts no agent"),
            ({"tool_name": "spawn_agent", "tool_input": {}, "cwd": ROOT}, "starts no agent"),
        ]
        for event, word in cases:
            with self.subTest(event=event):
                ran = self.hook(event)
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertIn(word, ran.stderr)

    def test_workers_use_root_long_run(self):
        script = os.path.join(ROOT, "harness", "long-run")
        local = "./harness/long-run"
        args = ['start', 'sample', 'printf \'%s\' "two words"']
        replacement = shlex.join([script, *args])
        command = shlex.join([local, *args])
        for role in ("implementer", "probe-author"):
            for event in (
                self.bash(command, cwd=self.WT),
                self.bash(shlex.join([os.path.join(self.WT, local), *args])),
                self.bash(f"cd {shlex.quote(self.WT)} && {command}"),
                self.bash(shlex.join(["bash", "-c", command]), cwd=self.WT),
                dict(self.bash(shlex.join(["bash", "-lc", command]), cwd=self.WT), tool_name="exec_command"),
            ):
                with self.subTest(role=role, event=event):
                    result = self.hook(event, role)
                    self.assertEqual(result.returncode, 2)
                    self.assertTrue(result.stderr.endswith(replacement + "\n"), result.stderr)
            for allowed in (replacement, shlex.join(["bash", "-c", replacement]), "make test", "make check"):
                with self.subTest(role=role, allowed=allowed):
                    result = self.hook(self.bash(allowed, cwd=self.WT), role)
                    self.assertEqual((result.returncode, result.stderr), (0, ""))

        for role in ("planner", "reviewer"):
            for blocked in (replacement, command):
                with self.subTest(role=role, blocked=blocked):
                    result = self.hook(self.bash(blocked, cwd=self.WT), role)
                    self.assertEqual(result.returncode, 2)
                    self.assertIn("run no build, test, or oracle request", result.stderr)

    def test_worker_hook_resolves_long_run_through_path_and_symlinks(self):
        with tempfile.TemporaryDirectory() as scratch:
            worktree = Path(scratch)
            script = worktree / "harness/long-run"
            script.parent.mkdir()
            script.touch(mode=0o755)
            (worktree / "launcher").symlink_to(script)
            root_script = os.path.join(ROOT, "harness", "long-run")
            (worktree / "root-launcher").symlink_to(root_script)
            for command in ("PATH=harness long-run wait test", "./launcher wait test"):
                with self.subTest(command=command):
                    result = self.hook(self.bash(command, cwd=scratch))
                    self.assertEqual(result.returncode, 2)
                    self.assertTrue(result.stderr.endswith(shlex.join([root_script, "wait", "test"]) + "\n"),
                                    result.stderr)
            result = self.hook(self.bash("./root-launcher wait test", cwd=scratch))
            self.assertEqual((result.returncode, result.stderr), (0, ""))

    def test_the_hook_fails_closed(self):
        cases = [
            ("not json", "implementer"), (json.dumps([1]), "implementer"),
            (self.bash("ls"), None), (self.bash("ls"), ""), (self.bash("ls"), "console"), (self.bash("ls"), "runner"),
            ({"tool_name": "Bash", "tool_input": {}, "cwd": ROOT}, "implementer"),
            ({"tool_name": "Bash", "tool_input": {"command": ""}, "cwd": ROOT}, "implementer"),
            ({"tool_name": "apply_patch", "tool_input": {"command": "*** Begin Patch\n*** End Patch"}, "cwd": ROOT}, "implementer"),
            ({"tool_name": "apply_patch", "tool_input": {}, "cwd": ROOT}, "implementer"),
        ]
        for event, role in cases:
            with self.subTest(event=event, role=role):
                ran = self.hook(event, role)
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertTrue(ran.stderr.startswith("REJECTED"), ran.stderr)

    def test_a_shell_command_given_as_words_is_checked_as_its_text(self):
        event = {"tool_name": "shell", "tool_input": {"command": ["cat", HELD]}, "cwd": ROOT}
        self.assertEqual(self.hook(event).returncode, 2)

    def test_another_role_is_held_to_its_own_rules(self):
        self.assertEqual(self.hook(self.bash("make build"), "reviewer").returncode, 2)
        self.assertEqual(self.hook(self.patch("Update File: conformance/probes/Demo/Zed/zz_none.swift"), "probe-author").returncode, 0)

    def test_unlisted_tools_are_refused_by_exact_name(self):
        for name in ("future_writer", "bash", "Bash.extra", "apply_patch_v2", "update_plan\n", "exec"):
            with self.subTest(name=name):
                ran = self.hook(dict(self.bash("ls"), tool_name=name))
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (
                    2, "", "REJECTED by .claude/hooks/codex.py: unlisted tool %r; failing closed.\n" % name))

    def test_missing_malformed_or_duplicate_tool_names_fail_closed(self):
        for event in ({}, {"tool_name": None}, {"tool_name": ""}, {"tool_name": ["update_plan"]},
                      '{"tool_name":"future_writer","tool_name":"update_plan","tool_input":{}}'):
            with self.subTest(event=event):
                ran = self.hook(event)
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertTrue(ran.stderr.startswith("REJECTED by .claude/hooks/codex.py: "), ran.stderr)

    def test_listed_local_tools(self):
        for name, args in (("update_plan", {"plan": []}), ("clockcurr_time", {})):
            with self.subTest(name=name):
                ran = self.hook({"tool_name": name, "tool_input": args, "cwd": self.WT})
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))
                for malformed in ({"tool_name": name}, {"tool_name": name, "tool_input": []}):
                    bad = self.hook(malformed)
                    self.assertEqual((bad.returncode, bad.stderr), (
                        2, "REJECTED by .claude/hooks/codex.py: %r requires a tool_input object; failing closed.\n" % name))

    def test_explicit_refusals_are_distinct_from_unknown_tools(self):
        agents_and_mcp = (
            "Agent", "Task", "spawn_agent", "list_agent_models", "multi_agent_v1send_input",
            "multi_agent_v1resume_agent", "multi_agent_v1wait_agent", "multi_agent_v1close_agent",
            "collaborationspawn_agent", "collaborationsend_message", "collaborationfollowup_task",
            "collaborationinterrupt_agent", "collaborationlist_agents", "collaborationwait_agent",
            "mcp__files__read", "mcp__server__update_plan", "list_mcp_resources",
            "list_mcp_resource_templates", "read_mcp_resource",
        )
        other = (
            "request_user_input", "request_user_input_async", "send_message_to_user_async",
            "request_permissions", "get_goal", "create_goal", "update_goal", "clocksleep",
            "webrun", "image_genimagegen",
        )
        for names, reason in ((agents_and_mcp, "a worker starts no agent and reaches no MCP server (PROMPT.md §4)."),
                              (other, "unavailable to workers.")):
            for name in names:
                with self.subTest(name=name):
                    ran = self.hook({"tool_name": name, "tool_input": {}, "cwd": self.WT})
                    self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (
                        2, "", "REJECTED by .claude/hooks/codex.py: %r: %s\n" % (name, reason)))

    def test_nested_exec_command_and_apply_patch_and_aliases_reach_pretool(self):
        # Code mode dispatches separate PreToolUse events with tool_input.command.
        # Nested exec_command reports Bash and nested apply_patch reports apply_patch.
        for names, allowed, forbidden, reason in (
            (("Bash", "exec_command", "shell", "local_shell", "unified_exec"),
             self.bash("git status", self.WT), self.bash("git push origin main", self.WT),
             "git push is prohibited; nothing leaves this repository (PROMPT.md §2.4)."),
            (("apply_patch", "Write", "Edit"),
             self.patch("Add File: Sources/Demo.swift"),
             self.patch("Add File: Sources/Demo.swift", "Update File: CLAUDE.md"),
             "only the planner and console edit PROMPT.md and CLAUDE.md (PROMPT.md §2.4)."),
        ):
            for name in names:
                with self.subTest(name=name):
                    ok = self.hook(dict(allowed, tool_name=name))
                    self.assertEqual((ok.returncode, ok.stderr), (0, ""))
                    bad = self.hook(dict(forbidden, tool_name=name))
                    self.assertEqual((bad.returncode, bad.stderr), (2, "REJECTED by .claude/hooks/pretool.py: " + reason + "\n"))

    def test_view_image_is_checked_as_a_read(self):
        def view(args):
            return self.hook({"tool_name": "view_image", "tool_input": args, "cwd": self.WT})

        ok = view({"path": os.path.join(self.WT, "Sources/Demo.png")})
        self.assertEqual((ok.returncode, ok.stderr), (0, ""))
        self.assertEqual(view({}).returncode, 2)
        bad = view({"path": os.path.join(self.WT, HELD)})
        self.assertEqual(bad.returncode, 2, bad.stderr)
        self.assertTrue(bad.stderr.startswith("REJECTED by .claude/hooks/pretool.py: implementers must not read "), bad.stderr)


class ReaperTest(unittest.TestCase):
    """harness/run_reaper.py, started as tools/dispatch starts it."""

    # The run's command. It starts detached processes whose parents end at once, so the reaper
    # adopts them, lets them all end together, and exits 7: "wait" after they have been collected,
    # "together" at the moment they end.
    COMMAND = r"""
import os, signal, sys, time
from pathlib import Path
count, mode = int(sys.argv[1]), sys.argv[2]
signal.alarm(HANG_LIMIT + 60)  # a hung run ends itself and, by closing the pipe, its processes
held, release = os.pipe()
report, names = os.pipe()
for _ in range(count):
    middle = os.fork()
    if middle == 0:
        os.setsid()
        if os.fork() == 0:
            os.close(release)
            os.write(names, f"{os.getpid()}\n".encode())
            os.read(held, 1)
        os._exit(0)
    os.waitpid(middle, 0)
with os.fdopen(report) as reply:
    pids = [int(reply.readline()) for _ in range(count)]
parents = {int(Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[1]) for pid in pids}
print("adopted" if parents == {os.getppid()} else f"parents {parents}", len(set(pids)), flush=True)
if mode == "together":
    os._exit(7)  # closing the pipe's last writer ends every one of them
os.close(release)
deadline = time.monotonic() + HANG_LIMIT
while (left := sum(os.path.exists(f"/proc/{pid}") for pid in pids)) and time.monotonic() < deadline:
    time.sleep(0.01)
print("left", left, flush=True)
os._exit(7)
""".replace("HANG_LIMIT", str(HANG_LIMIT))

    def reap(self, mode):
        read_fd, write_fd = os.pipe()
        try:
            return subprocess.run(
                [sys.executable, os.path.join(HARNESS, "run_reaper.py"), str(write_fd),
                 sys.executable, "-c", self.COMMAND, "400", mode],
                pass_fds=(write_fd,), capture_output=True, text=True, timeout=HANG_LIMIT + 120)
        finally:
            os.close(read_fd)
            os.close(write_fd)

    def test_adopted_processes_are_collected_while_the_command_runs(self):
        ran = self.reap("wait")
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (7, "adopted 400\nleft 0\n", ""))

    def test_the_command_keeps_its_status_when_it_ends_with_its_processes(self):
        for _ in range(3):
            ran = self.reap("together")
            self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (7, "adopted 400\n", ""))

    def test_collection_leaves_an_ended_command_its_status(self):
        program = """
import os, subprocess, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1])
from run_reaper import collect_ended
other = subprocess.Popen(["sh", "-c", "exit 3"])
os.waitid(os.P_PID, other.pid, os.WEXITED | os.WNOWAIT)
command = subprocess.Popen(["sh", "-c", "exit 7"])
os.waitid(os.P_PID, command.pid, os.WEXITED | os.WNOWAIT)
collect_ended(command)
try:
    os.waitpid(other.pid, os.WNOHANG)
except ChildProcessError:
    print("collected", command.wait())
"""
        ran = subprocess.run([sys.executable, "-c", program, HARNESS], capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "collected 7\n", ""))


if __name__ == "__main__":
    sys.path.insert(0, os.path.join(HARNESS, "tests"))
    import in_parts
    in_parts.main()
