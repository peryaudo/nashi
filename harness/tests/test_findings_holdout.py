#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that no review finding naming a holdout probe reaches the implementer, run by `make check` (§7.4).

fix.py and area.py run in Python with stand-ins for agent(), parallel(), phase() and
workflow() (which runs the named workflow of the same directory). The reviewer's stand-in returns
the scenario's findings and, as the reviewer does (harness/review-findings.md), removes the findings
file its prompt names and writes them (or the scenario's other text) there by its Write tool: it
hands the Write event to the real hook on stdin and writes only what the hook lets through; a write
that fails fails the test unless the scenario expects it to. The
runner's stand-in runs harness/findings-holdout for real, as the runner runs it (in DIR, through
bash), in a scratch root whose item worktree has a holdout probe, or reports the scenario's forged
answer line instead. harness/item start is run on a scratch repository whose branches lack any
ignore line for the findings file.
Every prompt an implementer gets is checked for that probe's name. harness/findings-holdout itself
is run on scratch worktrees, where a holdout file shares its name with a public probe.
Also tested here: a fix item whose branch changes Sources/ gives no where=probe finding of an area
outside conformance/TARGET_AREAS.txt to a probe author but returns it in forPlanner, holdout names
kept out (ADR-0055 (b) 2); the runner's stand-in runs harness/carrier-areas for real
in the scratch worktree, whose branch starts from a commit of main, and that script is tested here.
"""
import json
import os
import re
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

from flow_steps import Steps

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
WORKFLOWS = os.path.join(ROOT, "harness", "flows")
SCRIPT = os.path.join(HARNESS, "findings-holdout")
CARRIER = os.path.join(HARNESS, "carrier-areas")
CONTRACT = os.path.join(HARNESS, "review-findings.md")
HOOK = os.path.join(ROOT, ".claude", "hooks", "pretool.py")
REVIEWER = os.path.join(ROOT, ".claude", "agents", "nashi-reviewer.md")
ITEM = os.path.join(HARNESS, "item")
FINDINGS_FILE = "conformance/holdout/.review-findings.json"
REFUSED = 3  # harness/review-findings.md: a file refused for its content
# The refusals provoked here are no worker's: in a worker's session the hook would add each of them
# to the dispatcher's events.
os.environ.pop("NASHI_AGENT_SESSION", None)
OPEN_POINTS_DIR = "conformance/goldens/_holdout/.open-points"
TARGET_AREAS = "conformance/TARGET_AREAS.txt"
LIST_HEAD = "# The areas built for the target.\n\n"
SECRET = "zq_hidden_probe_7"
HOLDOUT_PROBE = "conformance/holdout/Foundation/NSSet/%s.swift" % SECRET
TWIN = "p_twin_count"

class ReviewSteps(Steps):
    def __init__(self, path, scenario):
        super().__init__(path)
        self.scenario = scenario
        self.reviews = 0

    def command(self, directory, command):
        scenario = self.scenario
        if "harness/findings-holdout" in command:
            if "forged" in scenario and self.reviews == 1:
                return dict(exit=0, json=json.dumps(scenario["forged"]), tail="")
            if "runner" in scenario:
                return scenario["runner"]
            argv = ["bash", "-c", command]
        elif "harness/carrier-areas" in command:
            if "carrier" in scenario:
                return scenario["carrier"]
            argv = [CARRIER]
        else:
            return super().command(directory, command)
        ran = subprocess.run(argv, cwd=os.path.join(scenario["root"], directory), stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, timeout=HANG_LIMIT)
        lines = ran.stdout.strip().split("\n")
        reply = next((line for line in reversed(lines) if line.startswith("{")), "")
        return dict(exit=ran.returncode, json=reply, tail="\n".join(lines[-20:]))

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            return dict(summary="s", probeFindings=[])
        if role == "nashi-probe-author":
            return dict(summary="s", areas=[])
        if role != "nashi-reviewer":
            return super().answer(role, prompt)
        self.reviews += 1
        scenario = self.scenario
        # "writes": the file's text at each of the first reviews, in place of the findings' JSON.
        writes = scenario.get("writes", [])
        given = self.reviews <= len(writes) + 1 if writes else self.reviews == 1
        findings = scenario["findings"] if given or scenario.get("repeat") else []
        answers = scenario.get("answers", [])
        answer = answers[self.reviews - 1] if self.reviews <= len(answers) else dict(findings=findings)
        findings = answer["findings"]
        match = re.search(r"write the findings of your answer to (\S+), below the repository root, with the Write tool", prompt)
        if not match:
            raise AssertionError("the reviewer prompt names no findings file to write with the Write tool")
        target = os.path.join(scenario["root"], match[1])
        text = scenario.get("written", json.dumps(findings)) if self.reviews == 1 else json.dumps(findings)
        if self.reviews <= len(writes):
            text = writes[self.reviews - 1]
        if self.reviews > 1 and not writes and os.path.exists(target):
            # Record the file before the next review replaces it.
            with open(target) as f:
                self.events.append(dict(type="previous-review", findings=json.load(f)))
        try:
            os.unlink(target)
        except FileNotFoundError:
            pass
        if scenario["unwritten"] or text is None:
            return answer
        event = dict(tool_name="Write", tool_input=dict(file_path=target, content=text), cwd=scenario["root"],
                     hook_event_name="PreToolUse", agent_id="r1", agent_type=role)
        hook = subprocess.run(["python3", HOOK], input=json.dumps(event), text=True, capture_output=True,
                              env=dict(os.environ, CLAUDE_PROJECT_DIR=scenario["root"],
                                       NASHI_STATE_DIR=os.path.join(scenario["root"], "harness", "state")),
                              timeout=HANG_LIMIT)
        if hook.returncode:
            raise AssertionError("the hook refused the reviewer's Write of the findings file: " + hook.stderr)
        try:
            with open(target, "w") as f:
                f.write(text)
        except OSError:
            self.events.append(dict(type="unwritten", file=match[1]))
        return answer


FINDINGS = [
    {"file": "Sources/Foundation/NSSet.swift", "line": 3, "problem": "fails the holdout probe %s" % SECRET, "mustFix": True, "where": "code"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 9, "problem": "count is off by one", "mustFix": True, "where": "code"},
    {"file": HOLDOUT_PROBE, "line": 1, "problem": "expects the wrong count", "mustFix": True, "where": "other"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 12, "problem": "see %s" % SECRET.upper(), "mustFix": True, "where": "code"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 20, "problem": "a public probe is missing", "mustFix": True, "where": "probe"},
]
CLEAN = "count is off by one"
FIX_ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}
AREA_ARGS = {"id": "Foundation/NSSet", "kind": "area", "goal": "g", "milestone": 4}


def git(where, *argv):
    return subprocess.run(["git", "-C", where, *argv], check=True, capture_output=True, text=True).stdout


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def in_utf16_order(value):
    """value with the keys of every object ordered by their UTF-16 code units."""
    if isinstance(value, list):
        return [in_utf16_order(v) for v in value]
    if isinstance(value, dict):
        units = lambda key: [u for c in key for u in ([ord(c)] if ord(c) < 0x10000 else [0xD800 + ((ord(c) - 0x10000) >> 10), 0xDC00])]
        return dict((k, in_utf16_order(value[k])) for k in sorted(value, key=units))
    return value


def digest_of(findings):
    """The digest of harness/review-findings.md, computed here on its own."""
    text = json.dumps(in_utf16_order(findings), separators=(",", ":"), ensure_ascii=False)
    h = 0xCBF29CE484222325
    for char in text:
        for unit in ([ord(char)] if ord(char) < 0x10000 else [0xD800 + ((ord(char) - 0x10000) >> 10), 0xDC00 + ((ord(char) - 0x10000) & 0x3FF)]):
            h = ((h ^ unit) * 0x100000001B3) & 0xFFFFFFFFFFFFFFFF
    return "%016x" % h


def contract_example():
    """The findings, canonical text and digest of the example of harness/review-findings.md."""
    with open(CONTRACT) as f:
        text = f.read()
    m = re.search(r"The findings `([^`]+)` have\s+the canonical text\s+`([^`]+)`.*?the digest `([0-9a-f]{16})`", text, re.S)
    if not m:
        raise AssertionError("harness/review-findings.md has no example")
    return json.loads(m.group(1)), m.group(2), m.group(3)


class Scratch(unittest.TestCase):
    """A scratch root with harness/findings-holdout and the item worktree .worktrees/Foundation_NSSet."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        os.makedirs(os.path.join(self.root, "harness"))
        shutil.copy2(SCRIPT, os.path.join(self.root, "harness", "findings-holdout"))
        shutil.copy2(os.path.join(HARNESS, "flow_common.py"), os.path.join(self.root, "harness"))
        shutil.copy2(os.path.join(HARNESS, "holdout_names.py"), os.path.join(self.root, "harness", "holdout_names.py"))
        self.wt = os.path.join(self.root, ".worktrees", "Foundation_NSSet")
        os.makedirs(self.wt)
        git(self.wt, "init", "-q", "-b", "main")
        write(os.path.join(self.wt, TARGET_AREAS), LIST_HEAD + "Foundation/NSArray\n")
        self.commit(TARGET_AREAS)
        git(self.wt, "checkout", "-q", "-b", "item/Foundation_NSSet")
        write(os.path.join(self.wt, HOLDOUT_PROBE), "// probe\n")
        write(os.path.join(self.wt, "conformance/holdout/Foundation/NSSet/README.md"), "notes\n")
        write(os.path.join(self.wt, "conformance/probes/Foundation/NSSet/public_one.swift"), "// probe\n")
        write(os.path.join(self.wt, "conformance/holdout/Foundation/NSSet/%s.swift" % TWIN), "// probe\n")
        write(os.path.join(self.wt, "conformance/probes/Foundation/NSArray/%s.swift" % TWIN.upper()), "// probe\n")

    def commit(self, *paths, where=None):
        where = where or self.wt
        present = [p for p in paths if os.path.lexists(os.path.join(where, p))]
        if present:
            git(where, "add", "--", *present)
        git(where, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit", "-q", "-m", "c")

    def check(self, findings, cwd=None):
        ran = self.check_text(json.dumps(findings), cwd, argv=[digest_of(findings)])
        ran.expected_digest = digest_of(findings)
        return ran

    def check_text(self, text, cwd=None, argv=("0" * 16,)):
        """Writes text (str or bytes; None writes nothing) as the findings file of cwd's worktree,
        where its directory is a directory, and runs the script there with argv."""
        cwd = cwd or self.wt
        top = subprocess.run(["git", "-C", cwd, "rev-parse", "--show-toplevel"], capture_output=True, text=True)
        target = os.path.join(top.stdout.strip(), FINDINGS_FILE)
        if text is not None and top.returncode == 0 and os.path.isdir(os.path.dirname(target)) and not os.path.islink(os.path.dirname(target)):
            with open(target, "wb") as f:
                f.write(text.encode("utf-8") if isinstance(text, str) else text)
        return subprocess.run([SCRIPT, *argv], cwd=cwd, capture_output=True, text=True, timeout=HANG_LIMIT)

    def run_workflow(self, path, args, findings=FINDINGS, written=None, forged=None, unwritten=False, runner=False, write_fails=False, carrier=False):
        """Runs the workflow; the reviewer's stand-in writes the findings file (unless unwritten), and
        its write fails exactly when write_fails says so. runner, when given, is the runner's report of
        the check (None: no answer)."""
        scenario = dict(root=self.root, findings=findings, unwritten=unwritten)
        if carrier is not False:
            scenario["carrier"] = carrier
        if written is not None:
            scenario["written"] = written
        if forged is not None:
            scenario["forged"] = forged
        if runner is not False:
            scenario["runner"] = runner
        steps = ReviewSteps(path, scenario)
        out = steps.run(args)
        if steps._scratch is not None:
            self.addCleanup(steps._scratch.cleanup)
        unwritten_events = [e for e in out["events"] if e["type"] == "unwritten"]
        self.assertEqual(len(unwritten_events), 1 if write_fails else 0, unwritten_events)
        return out


def prompts(out, type):
    return [e["prompt"] for e in out["events"] if e["type"] == type]


class WorkflowsKeepHoldoutNamesFromTheImplementerTest(Scratch):
    def cases(self):
        return [(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS), (os.path.join(WORKFLOWS, "area.py"), AREA_ARGS)]

    def assert_no_leak(self, out):
        implementers = prompts(out, "nashi-implementer")
        self.assertGreaterEqual(len(implementers), 1)
        for prompt in implementers:
            self.assertNotIn(SECRET.lower(), prompt.lower())
            self.assertNotIn("conformance/holdout", prompt)

    def test_unchanged_holdout_review_stops_with_a_public_answer_and_no_probe_identifier(self):
        for path, args in self.cases():
            with self.subTest(flow=args["kind"]):
                steps = ReviewSteps(path, dict(root=self.root, findings=FINDINGS[:2],
                                               unwritten=False, repeat=True))
                out = self.run_with_holdout_check(steps, args)
                result = out["result"]
                self.assertEqual(result["status"], "stuck")
                self.assertEqual(steps.reviews, 2)
                self.assertIn("Holdout findings unanswered: 1", result["reason"])
                self.assertIn("Probe author's answer:", result["reason"])
                self.assertIn(CLEAN, result["reason"])
                self.assertNotIn(SECRET.lower(), json.dumps(result).lower())
                self.assert_no_leak(out)
                tasks = [p for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]
                self.assertEqual(len(tasks), 1)
                self.assertIn(FINDINGS[0]["problem"], tasks[0])

    def test_a_finding_naming_a_holdout_probe_goes_to_the_probe_author_alone(self):
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args)
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                self.assert_no_leak(out)
                self.assertTrue(any(CLEAN in p for p in prompts(out, "nashi-implementer")))
                authors = [p for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]
                self.assertEqual(len(authors), 1)
                handed = json.loads(authors[0].split("\n")[1])
                self.assertEqual(handed, [FINDINGS[0], FINDINGS[2], FINDINGS[3], FINDINGS[4]])
                checks = [e for e in out["events"] if "findings-holdout" in (e.get("command") or "")]
                self.assertEqual([e["dir"] for e in checks], [".worktrees/Foundation_NSSet"] * 2)
                self.assertEqual([e["command"] for e in checks],
                                 ["../../harness/findings-holdout " + digest_of(f) for f in (FINDINGS, [])])

    def test_findings_without_a_holdout_name_reach_the_implementer(self):
        clean = [FINDINGS[1], FINDINGS[4]]
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, clean)
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1]])

    def run_with_holdout_check(self, steps, args):
        import flow_common

        driver_type = runpy.run_path(os.path.join(HARNESS, "run-flow"))["Driver"]
        driver = driver_type(steps.path.stem, args["id"])
        driver.run_dir = Path(self.root, "run")
        driver.run_dir.mkdir(exist_ok=True)
        log = driver.run_dir / "log"
        log.unlink(missing_ok=True)
        for session_file in driver.run_dir.glob("*.session"):
            session_file.unlink()
        driver.common = flow_common
        driver.holdout_names = driver.load_helper("holdout_names").HoldoutNames
        driver.protected_state = lambda: {}
        driver.update_metadata = lambda update: None

        def session(argv, payload, env):
            role = argv[1]
            mode, handoff = "fresh", None
            if "--task-pair" in argv:
                payload, handoff = json.loads(payload)
                record = driver.run_dir / f"{role}.session"
                if record.exists():
                    mode = "continued"
                else:
                    payload = handoff
                    record.touch()
            role = "nashi-" + role
            steps.events.append(dict(type=role, prompt=payload, mode=mode, handoff=handoff))
            answer = steps.answer(role, payload)
            if role == "nashi-reviewer" and steps.reviews == steps.scenario.get("no_answer_at"):
                return 0, b"", b""
            if handoff is not None:
                answer = dict(answer=answer, session_mode=mode)
            return 0, json.dumps(answer).encode(), b""

        driver.session = session
        steps.agent = driver.agent
        steps.names_holdout = driver.names_holdout
        driver.workflow = lambda name, args: steps.run(args)["result"]
        with patch.dict(driver_type.names_holdout.__globals__, ROOT=Path(self.root)):
            result = driver.execute(args)
        return dict(events=steps.events, result=result, log=log.read_text())

    def assert_holdout_retry(self, out, role, stops, reason, *, withheld=False):
        self.assertEqual(out["result"]["status"], "stuck" if stops else "landed")
        if stops:
            self.assertEqual(out["result"]["reason"], reason)
        self.assertNotIn(SECRET, json.dumps(out["result"]))
        self.assertNotIn(SECRET, out["log"])
        notice = "The answer named a holdout probe. Say the same by area only."
        self.assertEqual(out["log"].count(notice), 2 if stops else 1)
        self.assertEqual(out["log"].count("withheld an open goal point for Foundation/NSSet"),
                         int(withheld))
        retries = [event for event in out["events"] if event["type"] == role and notice in event["prompt"]]
        retry, = retries
        self.assertEqual(retry["mode"], "continued")
        self.assertNotIn(SECRET, retry["prompt"])

    def test_author_cannot_quote_held_review_text_in_a_later_handoff(self):
        class QuotingSteps(ReviewSteps):
            def __init__(self, path, scenario, stops):
                super().__init__(path, scenario)
                self.stops = stops
                self.started_work = False

            def answer(self, role, prompt):
                if role == "nashi-implementer" and not self.started_work:
                    self.started_work = True
                    return dict(summary="Committed", probeFindings=["Missing public coverage"])
                if role == "nashi-probe-author" and "Say the same by area only" in prompt:
                    if self.stops:
                        return dict(summary=FINDINGS[0]["problem"])
                    return dict(summary="Covered in Foundation/NSSet.")
                if role == "nashi-probe-author" and "Missing public coverage" in prompt:
                    return dict(summary="Coverage added", probeFindings=[FINDINGS[0]["problem"]])
                return super().answer(role, prompt)

        # Preserve the original handoff check after a protected review finding.
        class ReviewHandoffSteps(QuotingSteps):
            def answer(self, role, prompt):
                if role == "nashi-implementer" and self.reviews == 0:
                    return dict(summary="Committed", probeFindings=[])
                if role == "nashi-probe-author" and "Missing public coverage" in prompt:
                    return dict(summary="Same as finding 1", alreadyAnswered=[1],
                                probeFindings=[FINDINGS[0]["problem"]])
                return super().answer(role, prompt)

        steps = ReviewHandoffSteps(os.path.join(WORKFLOWS, "fix.py"),
                                   dict(root=self.root, findings=FINDINGS[:2], unwritten=False), True)
        out = self.run_with_holdout_check(steps, FIX_ARGS)
        self.assert_holdout_retry(out, "nashi-probe-author", True, "the probe author's answer names a holdout probe")
        first_author, second_author, _ = prompts(out, "nashi-probe-author")
        self.assertIn(FINDINGS[0]["problem"], first_author)
        self.assertIn("Missing public coverage", second_author)
        continued = [event for event in out["events"] if event["type"] == "nashi-probe-author"][1]
        self.assertEqual(continued["mode"], "continued")
        self.assertIn(FINDINGS[0]["problem"], continued["handoff"])
        self.assertEqual(len(prompts(out, "nashi-implementer")), 2)
        self.assert_no_leak(out)

        for path, args in self.cases():
            for stops in (False, True):
                with self.subTest(flow=args["kind"], stops=stops):
                    steps = QuotingSteps(path, dict(root=self.root, findings=[], unwritten=False), stops)
                    out = self.run_with_holdout_check(steps, args)
                    self.assert_holdout_retry(out, "nashi-probe-author", stops,
                                              "the probe author's answer names a holdout probe")
                    self.assert_no_leak(out)
                    if not stops:
                        self.assertTrue(any("Covered in Foundation/NSSet." in prompt
                                            for prompt in prompts(out, "nashi-implementer")))

    def test_area_withholds_implementer_finding_and_probe_author_review_answer(self):
        finding = f"Check public coverage for {SECRET.upper()}."
        review_answer = f"Added coverage for {SECRET}."
        review_point = f"Confirm the public observation covers {SECRET}."
        followup_point = f"Check the observation against {SECRET.upper()}."
        notice = "Withheld worker text for Foundation/NSSet."

        class WithholdingSteps(ReviewSteps):
            work_calls = 0

            def answer(self, role, prompt):
                if role == "nashi-implementer":
                    self.work_calls += 1
                    if self.work_calls == 1:
                        return dict(summary="Committed", probeFindings=[finding])
                    if self.work_calls == 3:
                        return dict(summary="Committed", probeFindings=["Record empty input too."])
                if role == "nashi-probe-author" and "Answer these findings" in prompt:
                    if "fails the holdout probe" in prompt.splitlines()[1]:
                        return dict(summary=review_answer, areas=["Foundation/NSSet"], open=[review_point])
                    opened = [followup_point] if "Record empty input too." not in prompt else []
                    return dict(summary="Added public observations.", areas=["Foundation/NSSet"], open=opened)
                if role == "nashi-probe-author" and "Say the same by area only" in prompt:
                    return dict(summary="Added public observations.", areas=["Foundation/NSSet"], open=[followup_point])
                return super().answer(role, prompt)

        steps = WithholdingSteps(os.path.join(WORKFLOWS, "area.py"),
                                 dict(root=self.root, findings=FINDINGS[:2], unwritten=False))
        out = self.run_with_holdout_check(steps, AREA_ARGS)
        self.assertEqual(out["result"]["status"], "landed")
        self.assertEqual(steps.reviews, 2)
        author_tasks = prompts(out, "nashi-probe-author")
        self.assertTrue(any("Answer these findings" in prompt and finding in prompt for prompt in author_tasks))
        followup, = [prompt for prompt in author_tasks if "Record empty input too." in prompt]
        self.assertIn(review_answer, followup)
        self.assertIn(review_point, followup)
        self.assertIn(followup_point, followup)
        self.assertIn("withheld an open goal point for Foundation/NSSet", out["log"])
        self.assertTrue(any(notice in prompt for prompt in prompts(out, "nashi-implementer")))
        self.assertTrue(any(notice in prompt for prompt in prompts(out, "nashi-reviewer")))
        self.assertEqual(out["log"].count(notice), 2)
        first_review, second_review = prompts(out, "nashi-reviewer")
        self.assertIn(followup_point, first_review)
        self.assertIn(followup_point, second_review)
        self.assertIn(review_point, second_review)
        for surface in (out["log"], json.dumps(out["result"]),
                        json.dumps([e for e in out["events"] if e["type"] != "nashi-probe-author"])):
            self.assertNotIn(finding, surface)
            self.assertNotIn(review_answer, surface)
        for surface in (out["log"], json.dumps(out["result"]), *prompts(out, "nashi-implementer")):
            self.assertNotIn(review_point, surface)
            self.assertNotIn(followup_point, surface)
        self.assert_no_leak(out)
        stored = Path(self.root, OPEN_POINTS_DIR, "Foundation_NSSet.json")
        entries = json.loads(stored.read_text())
        self.assertEqual(len(entries), 4)
        self.assertIn(finding, entries[0])
        self.assertEqual(entries[1], f"probe-author:\n{followup_point}")
        self.assertIn(review_answer, entries[2])
        self.assertEqual(entries[3], f"probe-author:\n{review_point}")

    def test_area_holdout_review_unmet_stops_with_area_notice(self):
        unmet = f"Cannot cover the input from {SECRET}."

        class BlockedReviewSteps(ReviewSteps):
            def answer(self, role, prompt):
                if role == "nashi-probe-author" and "Answer these findings" in prompt:
                    return dict(summary="Blocked", unmet=unmet)
                return super().answer(role, prompt)

        steps = BlockedReviewSteps(os.path.join(WORKFLOWS, "area.py"),
                                   dict(root=self.root, findings=FINDINGS[:1], unwritten=False))
        out = self.run_with_holdout_check(steps, AREA_ARGS)
        self.assertEqual(out["result"]["status"], "stuck")
        self.assertEqual(out["result"]["reason"], "Withheld worker text for Foundation/NSSet.")
        self.assertEqual(steps.reviews, 1)
        self.assertNotIn(unmet, json.dumps(out))
        stored = Path(self.root, OPEN_POINTS_DIR, "Foundation_NSSet.json")
        self.assertIn(unmet, json.loads(stored.read_text())[0])

    def test_review_author_validates_coverage_before_withholding_open_points(self):
        from flow_common import HoldoutOpenPoints

        steps = Mock(disputes={})
        steps.names_holdout.side_effect = lambda directory, text: SECRET in text
        invalid = dict(summary="Committed", open=[FINDINGS[0]["problem"]])
        diagnostic = "A public probe is required."
        coverage_error = Mock(side_effect=[diagnostic, None])

        def agent(*args, validate, **kwargs):
            self.assertEqual(kwargs["sealed"], "review")
            self.assertEqual(validate(invalid), diagnostic)
            self.assertIsInstance(validate(invalid), HoldoutOpenPoints)
            return dict(summary="Committed")

        steps.agent.side_effect = agent
        item_type = runpy.run_path(os.path.join(WORKFLOWS, "fix.py"))["Item"]
        item_type(FIX_ARGS, steps).author("Repair review findings.", coverage_error=coverage_error,
                                        review_holdouts=True)
        self.assertEqual([call.args for call in coverage_error.call_args_list], [(invalid,), (invalid,)])

    def test_area_withholds_repeat_reason_before_recording_dispute(self):
        explanation = f"The observations still omit the result shown by {SECRET}."
        notice = "Withheld worker text for Foundation/NSSet."

        class RepeatSteps(ReviewSteps):
            work_calls = 0

            def answer(self, role, prompt):
                if role == "nashi-implementer":
                    self.work_calls += 1
                    if self.work_calls == 1:
                        return dict(summary="Committed", probeFindings=["Record the result for empty input."])
                    return dict(summary="Committed", raisedAgain=[1], raisedAgainReasons=[explanation])
                return super().answer(role, prompt)

        steps = RepeatSteps(os.path.join(WORKFLOWS, "area.py"),
                            dict(root=self.root, findings=[], unwritten=False))
        out = self.run_with_holdout_check(steps, AREA_ARGS)
        self.assertEqual(out["result"]["status"], "stuck")
        self.assertIn("answered probe finding raised again:", out["result"]["reason"])
        self.assertIn(notice, out["result"]["reason"])
        author, = [task for task in prompts(out, "nashi-probe-author") if explanation in task]
        self.assertIn("reason for raising finding 1 again", author)
        for surface in (out["log"], json.dumps(out["result"]),
                        json.dumps([e for e in out["events"] if e["type"] != "nashi-probe-author"])):
            self.assertNotIn(SECRET, surface)

    def test_distinct_withheld_findings_in_one_area_do_not_count_as_repeats(self):
        from flow_common import digest

        findings = [f"Compare {SECRET} with {value} input." for value in ("empty", "single", "multiple")]

        class MultipleFindingsSteps(ReviewSteps):
            remaining = iter(findings)

            def answer(self, role, prompt):
                if role == "nashi-implementer" and (finding := next(self.remaining, None)):
                    return dict(summary="Committed", probeFindings=[finding])
                return super().answer(role, prompt)

        steps = MultipleFindingsSteps(os.path.join(WORKFLOWS, "area.py"),
                                      dict(root=self.root, findings=[], unwritten=False))
        out = self.run_with_holdout_check(steps, AREA_ARGS)
        self.assertEqual(out["result"]["status"], "landed")
        author_tasks = [task for task in prompts(out, "nashi-probe-author") if "Answer these findings" in task]
        self.assertEqual(len(author_tasks), len(findings))
        for number, (task, finding) in enumerate(zip(author_tasks, findings), 1):
            label = digest(finding)
            self.assertIn(f"Implementer's probe finding {label}:\n{finding}", task)
            self.assertIn(f'\n{{"{number}":"{label}"}}', task)
            self.assertNotIn("This failure repeated", task)
        self.assert_no_leak(out)

    def test_area_stops_on_implementer_unmet_or_failed_withheld_storage(self):
        class BlockedSteps(ReviewSteps):
            def answer(self, role, prompt):
                if role == "nashi-implementer":
                    if self.scenario["unmet"]:
                        return dict(summary="Blocked", unmet=f"Blocked by {SECRET}.")
                    return dict(summary="Committed", probeFindings=[f"Check {SECRET}."])
                return super().answer(role, prompt)

        for unmet, reason in ((True, "the implementer's unmet names a holdout probe"),
                              (False, "could not store withheld implementer findings")):
            with self.subTest(unmet=unmet):
                steps = BlockedSteps(os.path.join(WORKFLOWS, "area.py"),
                                     dict(root=self.root, findings=[], unwritten=False, unmet=unmet))
                with patch("tempfile.NamedTemporaryFile", side_effect=PermissionError):
                    out = self.run_with_holdout_check(steps, AREA_ARGS)
                self.assertEqual((out["result"]["status"], out["result"]["reason"]), ("stuck", reason))
                self.assertEqual(len(prompts(out, "nashi-probe-author")), 1)
                self.assertNotIn(SECRET, json.dumps(out))

    def test_open_point_naming_a_holdout_probe_is_refused(self):
        class OpenPointSteps(ReviewSteps):
            def __init__(self, path, scenario, worker, stops):
                super().__init__(path, scenario)
                self.worker, self.stops = worker, stops

            def answer(self, role, prompt):
                if role == self.worker:
                    point = FINDINGS[0]["problem"]
                    if "Say the same by area only" in prompt and not self.stops:
                        point = "Verify Foundation/NSSet."
                    return dict(summary="Committed", open=[point])
                return super().answer(role, prompt)

        for path, args in self.cases():
            for stops in ((False,) if args["kind"] == "area" else (False, True)):
                with self.subTest(flow=args["kind"], stops=stops):
                    worker = "nashi-probe-author" if args["kind"] == "area" else "nashi-implementer"
                    steps = OpenPointSteps(path, dict(root=self.root, findings=[], unwritten=False), worker, stops)
                    out = self.run_with_holdout_check(steps, args)
                    self.assert_holdout_retry(out, worker, stops, "an open goal point names a holdout probe")
                    self.assertEqual(len(prompts(out, worker)), 2)
                    if stops:
                        self.assertEqual(prompts(out, "nashi-reviewer"), [])
                    else:
                        self.assert_no_leak(out)
                        self.assertIn("Verify Foundation/NSSet.", prompts(out, "nashi-reviewer")[0])

    def test_author_open_point_is_withheld(self):
        point = FINDINGS[0]["problem"]
        ordinary = "Verify the public behavior in Foundation/NSSet."

        class AuthorSteps(ReviewSteps):
            def __init__(self, path, scenario, worker, repeat):
                super().__init__(path, scenario)
                self.worker, self.repeat = worker, repeat
                self.work_started = False

            def answer(self, role, prompt):
                if role == self.worker and self.repeat:
                    return dict(summary="Committed", open=[point, ordinary])
                if role == "nashi-implementer" and not self.work_started:
                    self.work_started = True
                    return dict(summary="Committed", probeFindings=["Check the public probe."]
                                if self.path.stem == "fix" else [])
                return super().answer(role, prompt)

        for path, args in self.cases():
            workers = ["nashi-probe-author"]
            if args["kind"] == "area":
                workers.append("nashi-spec-author")
            for worker in workers:
                with self.subTest(flow=args["kind"], worker=worker):
                    scenario = dict(root=self.root, findings=[], unwritten=False)
                    steps = AuthorSteps(path, scenario, worker, True)
                    out = self.run_with_holdout_check(steps, args)
                    self.assert_holdout_retry(out, worker, False, "", withheld=True)
                    self.assert_no_leak(out)
                    self.assertTrue(steps.work_started)
                    reviewer, = prompts(out, "nashi-reviewer")
                    self.assertIn(point, reviewer)
                    self.assertIn(ordinary, reviewer)
                    self.assertTrue(any(ordinary in prompt for prompt in prompts(out, "nashi-implementer")))
                    stored = Path(self.root, OPEN_POINTS_DIR, "Foundation_NSSet.json")
                    entry = f"{worker.removeprefix('nashi-')}:\n{point}"
                    self.assertEqual(json.loads(stored.read_text()), [entry])

                    resumed = self.run_with_holdout_check(AuthorSteps(path, scenario, worker, False), args)
                    self.assertEqual(resumed["result"]["status"], "landed")
                    self.assert_no_leak(resumed)
                    author, = prompts(resumed, "nashi-probe-author")
                    self.assertIn(entry, author)
                    self.assertNotIn(SECRET, resumed["log"])
                    self.assertNotIn(SECRET, json.dumps(resumed["result"]))
                    stored.unlink()

    def test_ordinary_failure_leaves_a_retry_for_a_holdout_refusal(self):
        class MixedFailureSteps(ReviewSteps):
            def __init__(self, path, scenario, worker, stops):
                super().__init__(path, scenario)
                self.worker = worker
                point = FINDINGS[0]["problem"]
                self.answers = iter([{}, dict(summary="Committed", open=[point]),
                                     dict(summary="Committed", open=[point if stops else "Verify Foundation/NSSet."])])

            def answer(self, role, prompt):
                if role == self.worker:
                    return next(self.answers)
                return super().answer(role, prompt)

        for path, args in self.cases():
            for stops in (False, True):
                with self.subTest(flow=args["kind"], stops=stops):
                    worker = "nashi-probe-author" if args["kind"] == "area" else "nashi-implementer"
                    steps = MixedFailureSteps(path, dict(root=self.root, findings=[], unwritten=False), worker, stops)
                    out = self.run_with_holdout_check(steps, args)
                    self.assert_holdout_retry(out, worker, stops and args["kind"] == "fix",
                                              "an open goal point names a holdout probe",
                                              withheld=stops and args["kind"] == "area")
                    self.assert_no_leak(out)
                    turns = [event for event in out["events"] if event["type"] == worker]
                    self.assertEqual(len(turns), 3)
                    self.assertEqual([turn["mode"] for turn in turns[1:]], ["fresh", "continued"])
                    self.assertIn("missing or invalid summary", turns[1]["prompt"])

    def test_invalid_withheld_open_points_fail_without_printing_contents(self):
        file = Path(self.root, OPEN_POINTS_DIR, "Foundation_NSSet.json")
        file.parent.mkdir(parents=True)
        path = os.path.join(WORKFLOWS, "area.py")
        scenario = dict(root=self.root, findings=[], unwritten=False)
        for name, create, remove in (
            ("malformed", lambda: file.write_text(SECRET), file.unlink),
            ("duplicated", lambda: file.write_text(json.dumps([SECRET, SECRET])), file.unlink),
            ("symlink", lambda: file.symlink_to("missing"), file.unlink),
            ("FIFO", lambda: os.mkfifo(file), file.unlink),
            ("directory", file.mkdir, file.rmdir),
        ):
            with self.subTest(entry=name):
                create()
                out = self.run_with_holdout_check(ReviewSteps(path, scenario), AREA_ARGS)
                self.assertEqual(out["result"]["status"], "stuck")
                self.assertEqual(out["result"]["reason"], "could not read withheld open goal points")
                self.assertNotIn(SECRET, out["log"])
                self.assertEqual(prompts(out, "nashi-probe-author"), [])
                remove()

    def test_reviewer_defers_implementer_open_point_to_landing_judges(self):
        point = "The landing judges must verify the affected modules."
        test = self

        class LandingPointSteps(ReviewSteps):
            def answer(self, role, prompt):
                if role == "nashi-implementer":
                    return dict(summary="Committed", open=[point])
                if role == "nashi-reviewer":
                    test.assertIn(f"implementer:\n{point}\n", prompt)
                    test.assertIn("Defer an open point whose only remaining requirement is verification "
                                  "by the landing judges.", prompt)
                return super().answer(role, prompt)

        steps = LandingPointSteps(os.path.join(WORKFLOWS, "fix.py"),
                                  dict(root=self.root, findings=[], unwritten=False))
        out = steps.run(FIX_ARGS)
        self.assertEqual(out["result"]["status"], "landed")
        self.assertEqual(steps.reviews, 1)
        self.assertEqual([event["command"] for event in out["events"]
                          if event.get("command", "").startswith("harness/land ")],
                         ["harness/land Foundation/NSSet"])

    def test_a_code_finding_naming_a_public_probe_a_holdout_file_shares_its_name_with_reaches_the_implementer(self):
        twin = {"file": "Sources/Foundation/NSSet.swift", "line": 4, "problem": "fails the public probe %s" % TWIN, "mustFix": True, "where": "code"}
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, [FINDINGS[1], twin])
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1], twin])
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_code_finding_naming_only_the_holdout_directories_reaches_the_implementer(self):
        bare = {"file": "harness/findings-holdout", "line": 30, "mustFix": True, "where": "code",
                "problem": "the walk of conformance/holdout/ and conformance/goldens/_holdout skips a symlink"}
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, [FINDINGS[1], bare])
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1], bare])
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_failed_check_ends_the_run_stuck_before_any_finding_is_handed_on(self):
        shutil.rmtree(os.path.join(self.wt, "conformance", "holdout"))
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, write_fails=True)
                self.assertEqual(out["result"]["status"], "stuck")
                self.assertIn("cannot read conformance/holdout", out["result"]["reason"])
                self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def assert_finding_payload(self, prompt, expected, label, *, sealed):
        encoded = json.dumps(expected, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        if len(encoded) <= 4096:
            self.assertEqual(json.loads(prompt.splitlines()[1]), expected)
            return
        links = re.findall(rf"^Read the complete {label} at (.+) using cat or sed -n\.$", prompt, re.M)
        self.assertEqual(len(links), 1)
        path = Path(links[0])
        directory = path.parent
        if sealed:
            self.assertEqual(directory.parts[-3:], ("task-inputs", "conformance", "holdout"))
        else:
            self.assertEqual(directory.name, "task-inputs")
        self.assertEqual(json.loads(path.read_text(encoding="utf-8")), expected)

    def assert_held_back(self, findings, held):
        """Both workflows land with findings, the held ones going to the probe author alone and the
        others with where=code to the implementer, through the short fixed command."""
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, findings)
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                self.assert_no_leak(out)
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assert_finding_payload(
                    review[0], [f for i, f in enumerate(findings) if i not in held and f["where"] != "probe"],
                    "must-fix review findings", sealed=False)
                authors = [p for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]
                self.assertEqual(len(authors), 1)
                self.assert_finding_payload(
                    authors[0], [f for i, f in enumerate(findings) if i in held or f["where"] == "probe"],
                    "current probe findings", sealed=True)
                checks = [e["command"] for e in out["events"] if "findings-holdout" in (e.get("command") or "")]
                self.assertEqual(checks, ["../../harness/findings-holdout " + digest_of(f) for f in (findings, [])])
                self.assertEqual(len(checks[0]), len("../../harness/findings-holdout ") + 16)
                self.assertEqual([e["findings"] for e in out["events"] if e["type"] == "previous-review"], [findings])
                with open(os.path.join(self.wt, FINDINGS_FILE)) as f:
                    self.assertEqual(json.load(f), [])

    def test_a_finding_of_several_kilobytes_naming_a_holdout_probe_is_held_back(self):
        long = dict(FINDINGS[0], problem="the count drifts; " * 400 + "it fails %s at the end" % SECRET)
        self.assertGreater(len(long["problem"]), 6000)
        self.assert_held_back([FINDINGS[1], long], {1})

    def test_findings_of_more_than_200_kilobytes_with_one_naming_a_holdout_probe_are_held_back(self):
        findings = [dict(FINDINGS[1], line=i, problem="%d: %s" % (i, "an off-by-one in the loop. " * 160)) for i in range(60)]
        findings[37] = dict(findings[37], problem=findings[37]["problem"] + " see " + SECRET.upper())
        self.assertGreater(len(json.dumps(findings)), 200 * 1024)
        self.assert_held_back(findings, {37})

    def test_findings_the_script_read_that_differ_from_the_reviewers_answer_end_the_run_stuck(self):
        stale = [FINDINGS[1], FINDINGS[4]]
        variants = {
            "stale": json.dumps(stale), "fewer": json.dumps(FINDINGS[:-1]), "reordered": json.dumps(FINDINGS[::-1]),
            "one changed": json.dumps(FINDINGS[:3] + [dict(FINDINGS[3], problem="see nothing")] + FINDINGS[4:]),
            "a key more": json.dumps(FINDINGS[:1] + [dict(FINDINGS[1], note="x")] + FINDINGS[2:]),
        }
        for path, args in self.cases():
            for name, written in variants.items():
                with self.subTest(workflow=os.path.basename(path), written=name):
                    steps = ReviewSteps(path, dict(root=self.root, findings=FINDINGS, unwritten=False,
                                                   writes=[written] * 3))
                    out = self.run_with_holdout_check(steps, args)
                    self.assertEqual(out["result"]["status"], "stuck", out["result"])
                    self.assertIn("the digest of the findings read is not the one given", out["result"]["reason"])
                    self.assertEqual(len(prompts(out, "nashi-reviewer")), 3)
                    self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                    self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    # An answer line of another run: the right count, no index held, the digest of other findings.
    FORGED = {"count": len(FINDINGS), "holdout": [], "digest": digest_of([FINDINGS[1]] * len(FINDINGS))}

    def test_an_answer_whose_digest_is_not_the_one_given_ends_the_run_stuck(self):
        for path, args in self.cases():
            for forged in (self.FORGED, dict(self.FORGED, digest=None), {"count": len(FINDINGS), "holdout": []}):
                with self.subTest(workflow=os.path.basename(path), forged=forged):
                    out = self.run_workflow(path, args, FINDINGS, forged=forged)
                    self.assertEqual(out["result"]["status"], "stuck", out["result"])
                    self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                    self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_workflow_that_takes_the_answer_without_its_digest_is_caught(self):
        path = os.path.join(WORKFLOWS, "fix.py")
        with open(path) as f:
            source = f.read()
        mutated = source.replace('answer.get("digest") == expected and ', "")
        self.assertNotEqual(mutated, source)
        copy = os.path.join(self.root, "fix.py")
        write(copy, mutated)
        out = self.run_workflow(copy, FIX_ARGS, FINDINGS, forged=self.FORGED)
        self.assertEqual(out["result"]["status"], "landed")
        with self.assertRaises(AssertionError):
            self.assert_no_leak(out)

    def test_a_workflow_that_gives_the_script_another_digest_is_caught(self):
        path = os.path.join(WORKFLOWS, "fix.py")
        with open(path) as f:
            source = f.read()
        mutated = source.replace("expected = digest(canonical(findings))", "expected = digest(canonical(findings[1:]))")
        self.assertNotEqual(mutated, source)
        copy = os.path.join(self.root, "fix.py")
        write(copy, mutated)
        steps = ReviewSteps(copy, dict(root=self.root, findings=FINDINGS, unwritten=False, repeat=True))
        out = self.run_with_holdout_check(steps, FIX_ARGS)
        self.assertEqual(out["result"]["status"], "stuck", out["result"])
        self.assertIn("the digest of the findings read is not the one given", out["result"]["reason"])

    def test_the_workflow_digest_agrees_with_the_contract_example(self):
        findings, _, expected = contract_example()
        self.assertTrue(any(f.get("mustFix") for f in findings), "the example must carry a must-fix finding, or fix.py runs no check")
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, findings)
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        checks = [e["command"] for e in out["events"] if "findings-holdout" in (e.get("command") or "")]
        self.assertEqual(checks, ["../../harness/findings-holdout " + d for d in (expected, digest_of([]))])
        self.assertEqual(len([p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]), 1)

    def test_hard_characters_and_keys_get_one_digest_in_the_workflow_and_the_script(self):
        # A non-BMP character, control characters, non-ASCII keys, and two keys that UTF-16 code units
        # and code points order differently (U+FF21 against U+1D11E).
        hard = dict(FINDINGS[1], problem="a \U0001D11E clef, \u0001 and \u001f and \u007f, \u00e9\t\n",
                    **{"\u043a\u043b\u044e\u0447": "\u0437\u043d\u0430\u0447\u0435\u043d\u0438\u0435", "\uff21": 1, "\U0001D11E": [{"\u00e9": "\U0001F600"}]})
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, [hard])
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                checks = [e["command"] for e in out["events"] if "findings-holdout" in (e.get("command") or "")]
                self.assertEqual(checks, ["../../harness/findings-holdout " + digest_of(f) for f in ([hard], [])])
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [hard])

    def test_a_stuck_check_says_which_cause_ended_it(self):
        causes = {
            "missing file": (dict(unwritten=True), "exit 5: findings-holdout: cannot read %s" % FINDINGS_FILE),
            "digest": (dict(writes=[json.dumps(FINDINGS[1:])] * 3), "exit 4: findings-holdout: the digest of the findings read is not the one given"),
            "runner failed": (dict(runner={"exit": 126, "json": "", "tail": "bash: line 1: ../../harness/findings-holdout: Permission denied"}),
                              "exit 126: bash: line 1: ../../harness/findings-holdout: Permission denied"),
            "no answer": (dict(runner=None), "the runner gave no answer"),
        }
        for path, args in self.cases():
            reasons = set()
            for name, (scenario, words) in causes.items():
                with self.subTest(workflow=os.path.basename(path), cause=name):
                    steps = ReviewSteps(path, dict(dict(root=self.root, findings=FINDINGS, unwritten=False),
                                                   **scenario))
                    out = self.run_with_holdout_check(steps, args)
                    self.assertEqual(out["result"]["status"], "stuck", out["result"])
                    reviews = [e for e in out["events"] if e["type"] == "nashi-reviewer"]
                    self.assertEqual([e["mode"] for e in reviews],
                                     ["fresh", "continued", "continued"] if name in ("missing file", "digest")
                                     else ["fresh"])
                    reason = out["result"]["reason"]
                    self.assertTrue(reason.startswith("the check of the review findings for holdout probe names gave no valid answer: "), reason)
                    self.assertIn(words, reason)
                    self.assertNotIn(SECRET.lower(), reason.lower())
                    self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                    reasons.add(reason)
            self.assertEqual(len(reasons), len(causes))

    # Each names a holdout probe, so a cause that quoted the file would show it.
    BAD_FILES = {
        "not JSON": ('[{"problem": "%s"' % SECRET, "the findings are not JSON"),
        "key twice": ('[{"problem": "%s", "problem": "b"}]' % SECRET,
                      "the findings are not JSON: a key appears twice in one object"),
        "shape": ('{"problem": "%s"}' % SECRET, "the findings are not a JSON array of objects"),
    }

    def drive_writes(self, path, args, **scenario):
        steps = ReviewSteps(path, dict(root=self.root, findings=[FINDINGS[1]], unwritten=False, **scenario))
        return self.run_with_holdout_check(steps, args)

    def test_reconciled_review_routes_only_the_replacement_findings(self):
        public = FINDINGS[1]
        hidden = FINDINGS[0]
        withdrawn = dict(public, problem="Withdraw this earlier claim.")
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.drive_writes(
                    path, args, writes=[json.dumps([public])],
                    answers=[dict(findings=[withdrawn]),
                             dict(findings=[public, hidden], withdrawals=[
                                 dict(finding=withdrawn, reason="The existing count handles this case.")
                             ])])
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                retries = [e for e in out["events"] if e["type"] == "nashi-reviewer"
                           and "Reconcile the findings file" in e["prompt"]]
                retry, = retries
                self.assertEqual(retry["mode"], "continued")
                self.assertIn("the digest of the findings read is not the one given", retry["prompt"])
                tasks = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual([json.loads(p.splitlines()[1]) for p in tasks], [[public]])
                author, = [p for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]
                self.assertIn(SECRET, author)
                self.assert_no_leak(out)
                self.assertNotIn(SECRET, retry["prompt"] + out["log"])
                self.assertNotIn(withdrawn["problem"], json.dumps(out))

    def test_an_invalid_correction_preserves_its_findings_and_reviewer(self):
        public = FINDINGS[1]
        added = dict(public, problem="A separate defect found during reconciliation.")
        cases = {
            "refused file": (self.BAD_FILES["not JSON"][0], dict(findings=[public, added]), None),
            "invalid verdict": (json.dumps([public, added]), dict(findings=[public, added], unmetVerdicts="invalid"), None),
            "missing answer": (json.dumps([public, added]), dict(findings=[]), 2),
        }
        for path, args in self.cases():
            for fault, (written, invalid, no_answer_at) in cases.items():
                with self.subTest(workflow=os.path.basename(path), fault=fault):
                    out = self.drive_writes(
                        path, args, writes=["[]", written], no_answer_at=no_answer_at,
                        answers=[dict(findings=[public]), invalid, dict(findings=[public]),
                                 dict(findings=[public, added])])
                    self.assertEqual(out["result"]["status"], "landed", out["result"])
                    reviews = [e for e in out["events"] if e["type"] == "nashi-reviewer"]
                    self.assertEqual([e["mode"] for e in reviews],
                                     ["fresh", "continued", "continued", "continued", "fresh"])
                    self.assertIn("without an explained withdrawal", reviews[3]["prompt"])
                    tasks = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                    self.assertEqual([json.loads(p.splitlines()[1]) for p in tasks], [[public, added]])
                    self.assertNotIn(added["problem"], out["log"])

    def test_a_missing_file_can_be_written_in_the_same_session(self):
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.drive_writes(path, args, writes=[None])
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                first, retry, final_review = [e for e in out["events"] if e["type"] == "nashi-reviewer"]
                self.assertEqual([e["mode"] for e in (first, retry, final_review)],
                                 ["fresh", "continued", "fresh"])
                self.assertIn("cannot read %s" % FINDINGS_FILE, retry["prompt"])
                tasks = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual([json.loads(p.splitlines()[1]) for p in tasks], [[FINDINGS[1]]])

    def test_omitting_a_file_only_finding_uses_a_retry(self):
        public = FINDINGS[1]
        file_only = dict(public, problem="Written only in the first file.")
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.drive_writes(
                    path, args, writes=[json.dumps([public, file_only])],
                    answers=[dict(findings=[])] + [dict(findings=[public])] * 2)
                self.assertEqual(out["result"]["status"], "stuck", out["result"])
                self.assertIn("an earlier finding was omitted without an explained withdrawal",
                              out["result"]["reason"])
                reviews = [e for e in out["events"] if e["type"] == "nashi-reviewer"]
                self.assertEqual([e["mode"] for e in reviews], ["fresh", "continued", "continued"])
                self.assertIn("without an explained withdrawal", reviews[-1]["prompt"])
                self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                self.assertNotIn(file_only["problem"], json.dumps(out))

    def test_a_refused_findings_file_gets_the_reviewer_one_retry(self):
        for path, args in self.cases():
            for name, (text, kind) in self.BAD_FILES.items():
                with self.subTest(workflow=os.path.basename(path), fault=name):
                    out = self.drive_writes(path, args, writes=[text])
                    self.assertEqual(out["result"]["status"], "landed", out["result"])
                    first, retry, after_repair = prompts(out, "nashi-reviewer")
                    cause = "The previous session gave no valid answer (findings-holdout: %s)." % kind
                    self.assertNotIn("gave no valid answer", first)
                    self.assertEqual(retry.split("\n")[-2], cause)
                    self.assertNotIn("gave no valid answer", after_repair)
                    review, = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                    self.assertEqual(json.loads(review.split("\n")[1]), [FINDINGS[1]])
                    for surface in (retry, out["log"], json.dumps(out["result"])):
                        self.assertNotIn(SECRET, surface)

    def test_a_second_refused_findings_file_ends_the_item(self):
        for path, args in self.cases():
            for name, (text, kind) in self.BAD_FILES.items():
                with self.subTest(workflow=os.path.basename(path), fault=name):
                    out = self.drive_writes(path, args, writes=[text, text])
                    cause = "findings-holdout: %s" % kind
                    self.assertEqual(out["result"]["status"], "stuck", out["result"])
                    self.assertEqual(out["result"]["reason"],
                                     "the reviewer gave no answer twice (first: %s, second: %s)" % (cause, cause))
                    self.assertEqual(len(prompts(out, "nashi-reviewer")), 2)
                    self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                    self.assertNotIn(SECRET, out["log"])

    def test_the_other_failures_of_the_check_get_no_retry(self):
        causes = {
            "git": (dict(runner=dict(exit=2, json="", tail="findings-holdout: git add failed (exit 128): locked")),
                    "exit 2: findings-holdout: git add failed"),
            "crash": (dict(runner=dict(exit=1, json="", tail="Traceback")), "exit 1: Traceback"),
        }
        for path, args in self.cases():
            for name, (scenario, words) in causes.items():
                with self.subTest(workflow=os.path.basename(path), cause=name):
                    steps = ReviewSteps(path, dict(dict(root=self.root, findings=[FINDINGS[1]], unwritten=False),
                                                   **scenario))
                    try:
                        os.remove(os.path.join(self.wt, FINDINGS_FILE))
                    except FileNotFoundError:
                        pass
                    out = self.run_with_holdout_check(steps, args)
                    self.assertEqual(out["result"]["status"], "stuck", out["result"])
                    self.assertIn("gave no valid answer: ", out["result"]["reason"])
                    self.assertIn(words, out["result"]["reason"])
                    self.assertEqual(len(prompts(out, "nashi-reviewer")), 1)

    def test_a_workflow_that_hands_every_code_finding_to_the_implementer_is_caught(self):
        path = os.path.join(WORKFLOWS, "fix.py")
        with open(path) as f:
            source = f.read()
        mutated = source.replace(" and i not in held", "")
        self.assertNotEqual(mutated, source)
        copy = os.path.join(self.root, "fix.py")
        write(copy, mutated)
        out = self.run_workflow(copy, FIX_ARGS)
        with self.assertRaises(AssertionError):
            self.assert_no_leak(out)


PROBE_FINDING = {"file": "conformance/probes/Foundation/NSSet/public_one.swift", "line": 2, "problem": "a control is missing", "mustFix": True, "where": "probe"}
HELD_PROBE_FINDING = {"file": HOLDOUT_PROBE, "line": 1, "problem": "%s needs a public twin" % SECRET, "mustFix": True, "where": "probe"}
LISTED_MEMO_FINDING = {"file": "docs/spec/Foundation/NSArray.md", "line": 7, "problem": "the memo omits a case", "mustFix": True, "where": "probe"}
CARRIED = [FINDINGS[1], PROBE_FINDING, HELD_PROBE_FINDING, LISTED_MEMO_FINDING, FINDINGS[4]]
CARRIED_TOLD = [
    {"area": "Foundation/NSSet", "file": PROBE_FINDING["file"], "line": 2, "problem": PROBE_FINDING["problem"]},
    {"area": "Foundation/NSSet", "namesHoldoutProbe": True},
]


class ACarrierGivesNoProbeFindingToAProbeAuthorTest(Scratch):
    """fix.py returns the where=probe findings of an area not in TARGET_AREAS.txt in forPlanner when
    the branch changes Sources/, and the item goes on without them (ADR-0055 (b) 2)."""

    def change_sources(self):
        write(os.path.join(self.wt, "Sources/Foundation/NSSet.swift"), "// SPDX-License-Identifier: Apache-2.0\n")
        self.commit("Sources/Foundation/NSSet.swift")

    def authored(self, out):
        return [json.loads(p.split("\n")[1]) for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]

    def code_review(self, out):
        return [json.loads(p.split("\n")[1]) for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]

    def carrier_checks(self, out):
        return [e for e in out["events"] if "carrier-areas" in (e.get("command") or "")]

    def test_the_probe_findings_of_an_unlisted_area_go_to_the_planner(self):
        self.change_sources()
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, CARRIED)
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertEqual(out["result"]["forPlanner"]["item"], "Foundation/NSSet")
        self.assertEqual(out["result"]["forPlanner"]["probeFindings"], CARRIED_TOLD)
        self.assertEqual(self.authored(out), [[HELD_PROBE_FINDING, LISTED_MEMO_FINDING, FINDINGS[4]]])
        self.assertEqual(self.code_review(out), [[FINDINGS[1]]])
        self.assertEqual([(e["command"], e["dir"]) for e in self.carrier_checks(out)], [("../../harness/carrier-areas", ".worktrees/Foundation_NSSet")])
        self.assertNotIn(SECRET.lower(), json.dumps(out["result"]).lower())
        self.assertNotIn("conformance/holdout", json.dumps(out["result"]))

    def test_with_every_probe_finding_carried_no_probe_author_is_started(self):
        self.change_sources()
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, [FINDINGS[1], PROBE_FINDING])
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertEqual(out["result"]["forPlanner"]["probeFindings"], CARRIED_TOLD[:1])
        self.assertEqual(prompts(out, "nashi-probe-author"), [])
        self.assertEqual(self.code_review(out), [[FINDINGS[1]]])

    def test_a_branch_that_leaves_sources_alone_hands_every_probe_finding_to_the_probe_author(self):
        write(os.path.join(self.wt, "docs/spec/Foundation/NSSet.md"), "memo\n")
        write(os.path.join(self.wt, "SourcesX/NSSet.swift"), "// x\n")
        self.commit("docs/spec/Foundation/NSSet.md", "SourcesX/NSSet.swift")
        write(os.path.join(self.wt, "Sources/Foundation/NSSet.swift"), "// not committed\n")
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, CARRIED)
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertNotIn("forPlanner", out["result"])
        self.assertEqual(self.authored(out), [CARRIED[1:]])
        self.assertEqual(len(self.carrier_checks(out)), 1)

    def test_the_probe_findings_of_a_listed_area_go_to_the_probe_author(self):
        with open(os.path.join(self.wt, TARGET_AREAS), "a") as f:
            f.write("Foundation/NSSet\n")
        self.commit(TARGET_AREAS)
        self.change_sources()
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, CARRIED)
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertNotIn("forPlanner", out["result"])
        self.assertEqual(self.authored(out), [CARRIED[1:]])

    def test_a_finding_whose_file_names_no_area_is_not_carried_when_the_id_is_no_area(self):
        # A fix item's id need not be an area: the finding citing Sources/ of the listed area
        # Foundation/NSSet must not count as of an area "Foundation/NSSetListing".
        listing = os.path.join(self.root, ".worktrees", "Foundation_NSSetListing")
        os.rename(self.wt, listing)
        self.wt = listing
        with open(os.path.join(self.wt, TARGET_AREAS), "a") as f:
            f.write("Foundation/NSSet\n")
        self.commit(TARGET_AREAS)
        self.change_sources()
        args = dict(FIX_ARGS, id="Foundation/NSSetListing")
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), args, [FINDINGS[1], FINDINGS[4], PROBE_FINDING])
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertNotIn("forPlanner", out["result"])
        self.assertEqual(self.authored(out), [[FINDINGS[4], PROBE_FINDING]])
        self.assertEqual(self.code_review(out), [[FINDINGS[1]]])
        self.assertEqual([(e["command"], e["dir"]) for e in self.carrier_checks(out)], [("../../harness/carrier-areas", ".worktrees/Foundation_NSSetListing")])

    def test_an_area_item_hands_its_probe_findings_to_the_probe_author(self):
        self.change_sources()
        out = self.run_workflow(os.path.join(WORKFLOWS, "area.py"), AREA_ARGS, CARRIED)
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertNotIn("forPlanner", out["result"])
        self.assertEqual(self.authored(out), [CARRIED[1:]])
        self.assertEqual(self.carrier_checks(out), [])

    def test_without_a_probe_finding_the_branch_is_not_checked(self):
        self.change_sources()
        out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, [FINDINGS[1], dict(PROBE_FINDING, mustFix=False)])
        self.assertEqual(out["result"]["status"], "landed", out["result"])
        self.assertEqual(self.carrier_checks(out), [])
        self.assertNotIn("forPlanner", out["result"])

    def test_a_check_without_a_valid_answer_ends_the_run_stuck_before_any_finding_is_handed_on(self):
        self.change_sources()
        causes = {
            "missing list": (False, "exit 2: carrier-areas: conformance/TARGET_AREAS.txt is missing"),
            "no answer": (None, "the runner gave no answer"),
            "runner failed": ({"exit": 126, "json": "", "tail": "Permission denied"}, "exit 126: Permission denied"),
            "no sources": ({"exit": 0, "json": json.dumps({"listed": []}), "tail": ""}, "not {sources, listed}"),
            "listed not strings": ({"exit": 0, "json": json.dumps({"sources": True, "listed": [1]}), "tail": ""}, "not {sources, listed}"),
            "no json": ({"exit": 0, "json": "", "tail": ""}, "not {sources, listed}"),
        }
        os.remove(os.path.join(self.wt, TARGET_AREAS))
        for name, (carrier, words) in causes.items():
            with self.subTest(cause=name):
                out = self.run_workflow(os.path.join(WORKFLOWS, "fix.py"), FIX_ARGS, CARRIED, carrier=carrier)
                self.assertEqual(out["result"]["status"], "stuck", out["result"])
                reason = out["result"]["reason"]
                self.assertTrue(reason.startswith("the check of the branch for a carrier's probe findings gave no valid answer: "), reason)
                self.assertIn(words, reason)
                self.assertEqual(self.authored(out), [])
                self.assertEqual(self.code_review(out), [])

    def test_a_workflow_that_ignores_the_list_is_caught(self):
        with open(os.path.join(WORKFLOWS, "fix.py")) as f:
            source = f.read()
        mutated = source.replace("area not in listed", "False")
        self.assertNotEqual(mutated, source)
        copy = os.path.join(self.root, "fix.py")
        write(copy, mutated)
        self.change_sources()
        out = self.run_workflow(copy, FIX_ARGS, CARRIED)
        self.assertNotIn("forPlanner", out["result"])
        self.assertEqual(self.authored(out), [CARRIED[1:]])


class CarrierAreasScriptTest(Scratch):
    def carrier(self, *argv, cwd=None):
        return subprocess.run([CARRIER, *argv], cwd=cwd or self.wt, capture_output=True, text=True, timeout=HANG_LIMIT)

    def answer(self, ran):
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(ran.stderr, "")
        return json.loads(ran.stdout)

    def refused(self, ran, words):
        self.assertEqual(ran.returncode, 2, ran.stdout + ran.stderr)
        self.assertEqual(ran.stdout, "")
        self.assertIn(words, ran.stderr)

    def test_a_branch_without_a_sources_change(self):
        self.assertEqual(self.answer(self.carrier()), {"sources": False, "listed": ["Foundation/NSArray"]})

    def test_a_committed_change_below_sources_is_seen(self):
        write(os.path.join(self.wt, "Sources/Foundation/deep/NSSet.swift"), "// x\n")
        self.commit("Sources/Foundation/deep/NSSet.swift")
        self.assertEqual(self.answer(self.carrier())["sources"], True)
        git(self.wt, "rm", "-q", "Sources/Foundation/deep/NSSet.swift")
        self.commit("Sources/Foundation/deep/NSSet.swift")
        self.assertEqual(self.answer(self.carrier())["sources"], False)

    def test_a_deletion_below_sources_is_a_change(self):
        git(self.wt, "checkout", "-q", "main")
        write(os.path.join(self.wt, "Sources/Foundation/NSSet.swift"), "// x\n")
        self.commit("Sources/Foundation/NSSet.swift")
        git(self.wt, "checkout", "-q", "item/Foundation_NSSet")
        git(self.wt, "merge", "-q", "--ff-only", "main")
        self.assertEqual(self.answer(self.carrier())["sources"], False)
        git(self.wt, "rm", "-q", "Sources/Foundation/NSSet.swift")
        self.commit("Sources/Foundation/NSSet.swift")
        self.assertEqual(self.answer(self.carrier())["sources"], True)

    def test_what_main_changed_after_the_branch_began_is_not_the_branchs(self):
        git(self.wt, "checkout", "-q", "main")
        write(os.path.join(self.wt, "Sources/Foundation/NSSet.swift"), "// x\n")
        self.commit("Sources/Foundation/NSSet.swift")
        git(self.wt, "checkout", "-q", "item/Foundation_NSSet")
        self.assertEqual(self.answer(self.carrier())["sources"], False)

    def test_uncommitted_and_neighbouring_paths_are_not_a_sources_change(self):
        write(os.path.join(self.wt, "SourcesX/a.swift"), "// x\n")
        write(os.path.join(self.wt, "docs/Sources/a.swift"), "// x\n")
        self.commit("SourcesX/a.swift", "docs/Sources/a.swift")
        write(os.path.join(self.wt, "Sources/a.swift"), "// uncommitted\n")
        self.assertEqual(self.answer(self.carrier())["sources"], False)

    def test_the_listed_areas_are_sorted(self):
        with open(os.path.join(self.wt, TARGET_AREAS), "a") as f:
            f.write("Combine/Just\nFoundation/NSSet\n")
        self.assertEqual(self.answer(self.carrier())["listed"], ["Combine/Just", "Foundation/NSArray", "Foundation/NSSet"])
        write(os.path.join(self.wt, TARGET_AREAS), LIST_HEAD)
        self.assertEqual(self.answer(self.carrier())["listed"], [])

    def test_an_argument_is_refused(self):
        for argv in (["x"], ["--help"], [""]):
            with self.subTest(argv=argv):
                self.refused(self.carrier(*argv), "usage: harness/carrier-areas")

    def test_outside_a_worktree_or_without_main_it_is_refused(self):
        bare = os.path.join(self.root, "plain")
        os.makedirs(bare)
        self.refused(self.carrier(cwd=bare), "git rev-parse --show-toplevel failed")
        git(self.wt, "branch", "-q", "-m", "main", "trunk")
        self.refused(self.carrier(), "git merge-base main HEAD failed")

    def test_a_missing_or_odd_list_is_refused(self):
        path = os.path.join(self.wt, TARGET_AREAS)
        os.remove(path)
        self.refused(self.carrier(), "TARGET_AREAS.txt is missing")
        os.makedirs(path)
        self.refused(self.carrier(), "TARGET_AREAS.txt")
        os.rmdir(path)
        other = os.path.join(self.root, "list.txt")
        write(other, LIST_HEAD)
        os.symlink(other, path)
        self.refused(self.carrier(), "TARGET_AREAS.txt")
        os.remove(path)
        os.mkfifo(path)
        self.refused(self.carrier(), "TARGET_AREAS.txt")
        os.remove(path)
        write(os.path.join(self.wt, "conformance/target_areas.txt"), LIST_HEAD)
        write(path, LIST_HEAD)
        self.refused(self.carrier(), "differs from it only in case")

    def test_a_list_out_of_its_format_is_refused(self):
        cases = {
            "no final newline": (LIST_HEAD + "Foundation/NSSet", "does not end with a newline"),
            "twice": (LIST_HEAD + "Foundation/NSSet\nFoundation/NSSet\n", "listed twice"),
            "case twins": (LIST_HEAD + "Foundation/NSSet\nFoundation/nsset\n", "differs only in case"),
            "not an area": (LIST_HEAD + "Foundation/NSSet # note\n", "is not <Module>/<Area>"),
            "hidden": (LIST_HEAD + " Foundation/NSSet\n", "is not <Module>/<Area>"),
            "not utf-8": (b"\xff\n", "cannot be read"),
        }
        for name, (text, words) in cases.items():
            with self.subTest(case=name):
                with open(os.path.join(self.wt, TARGET_AREAS), "wb") as f:
                    f.write(text if isinstance(text, bytes) else text.encode("utf-8"))
                self.refused(self.carrier(), words)


class FindingsHoldoutScriptTest(Scratch):
    def answer(self, ran):
        """The script's answer without its digest, which must be that of the findings checked."""
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(ran.stderr, "")
        out = json.loads(ran.stdout)
        self.assertRegex(out.pop("digest"), r"\A[0-9a-f]{16}\Z")
        if hasattr(ran, "expected_digest"):
            self.assertEqual(json.loads(ran.stdout)["digest"], ran.expected_digest)
        return out

    def test_the_indexes_of_findings_that_name_a_holdout_probe(self):
        findings = FINDINGS + [
            {"problem": "%sx is not it" % SECRET}, {"problem": "nor is x%s" % SECRET}, {"problem": "public_one fails"},
            {"problem": "Foundation/NSSet/%s fails" % SECRET}, {"problem": "line one\n%s" % SECRET},
            {"problem": "goldens/_holdout/Foundation/NSSet/a.json"}, {"notes": ["x", {"deep": SECRET}]}, {SECRET: 1},
            {"problem": "%s fails" % TWIN}, {"problem": "%s fails" % TWIN.upper()},
            {"problem": "conformance/holdout/Foundation/NSSet/%s.swift" % TWIN},
            {"problem": "conformance/holdout"}, {"problem": "conformance/holdout/ and conformance/goldens/_holdout/"},
            {"problem": "conformance/holdout/Foundation/NSSet/"}, {"problem": "goldens/_holdout/<Module>/<Area>/<name>.json"},
            {"problem": "conformance/holdout/*/*/*.swift"}, {"problem": "CONFORMANCE/HOLDOUT/Foundation/NSSet/b.swift"},
        ]
        out = self.answer(self.check(findings))
        self.assertEqual(out, {"count": len(findings), "holdout": [0, 2, 3, 8, 9, 10, 11, 12, 15, 21]})

    def test_the_output_names_no_probe(self):
        ran = self.check(FINDINGS)
        self.assertNotIn(SECRET.lower(), (ran.stdout + ran.stderr).lower())
        os.remove(os.path.join(self.wt, HOLDOUT_PROBE))
        os.mkfifo(os.path.join(self.wt, HOLDOUT_PROBE))
        ran = self.check(FINDINGS)
        self.assertEqual(ran.returncode, 2)
        self.assertNotIn(SECRET.lower(), (ran.stdout + ran.stderr).lower())

    def test_no_findings_and_an_empty_holdout(self):
        self.assertEqual(self.answer(self.check([])), {"count": 0, "holdout": []})
        os.remove(os.path.join(self.wt, HOLDOUT_PROBE))
        self.assertEqual(self.answer(self.check(FINDINGS)), {"count": len(FINDINGS), "holdout": [2]})

    def test_the_holdout_of_the_current_worktree_is_read(self):
        other = os.path.join(self.root, "other")
        os.makedirs(os.path.join(other, "conformance", "holdout"))
        os.makedirs(os.path.join(other, "conformance", "probes"))
        git(other, "init", "-q")
        self.assertEqual(self.answer(self.check(FINDINGS[:2], cwd=other)), {"count": 2, "holdout": []})
        self.assertEqual(self.answer(self.check(FINDINGS[:2], cwd=os.path.join(self.wt, "conformance"))), {"count": 2, "holdout": [0]})

    def refused(self, ran, words, status=2):
        self.assertEqual(ran.returncode, status, ran.stdout + ran.stderr)
        self.assertEqual(ran.stdout, "")
        self.assertIn(words, ran.stderr)

    def test_the_digest_is_that_of_the_findings_read(self):
        findings, text, expected = contract_example()
        ran = self.check(findings)
        self.assertEqual(self.answer(ran), {"count": 1, "holdout": []})
        self.assertEqual(json.loads(ran.stdout)["digest"], expected)
        self.assertEqual(digest_of(findings), expected)
        self.assertEqual(json.dumps(json.loads(text), sort_keys=True, separators=(",", ":"), ensure_ascii=False), text)
        digests = {json.loads(self.check(variant).stdout)["digest"] for variant in
                   (FINDINGS, FINDINGS[::-1], FINDINGS[:-1], FINDINGS[:2] + [dict(FINDINGS[2], line=2)] + FINDINGS[3:],
                    FINDINGS[:1] + [dict(FINDINGS[1], problem=CLEAN + " ")] + FINDINGS[2:], FINDINGS + [{}])}
        self.assertEqual(len(digests), 6)
        spaced = self.check_text(json.dumps(FINDINGS, indent=2), argv=[digest_of(FINDINGS)])
        self.assertEqual(spaced.returncode, 0, spaced.stderr)
        self.assertEqual(json.loads(spaced.stdout)["digest"], digest_of(FINDINGS))

    def test_bad_command_lines_are_refused(self):
        good = digest_of(FINDINGS)
        for argv in ([], ["00000000"], ["0000000", "%5B%5D"], ["00000000", "%5B%5D"], [""], [FINDINGS_FILE], ["--", "x"],
                     [good.upper()], [good[:-1]], [good + "0"], [good[:-1] + "g"], [good + "\n"], [" " + good],
                     [good, good], [good, json.dumps(FINDINGS)], ["--", good]):
            with self.subTest(argv=argv):
                self.refused(self.check_text(json.dumps(FINDINGS), argv=argv), "usage")

    def assert_mismatch(self, ran):
        self.assertEqual(ran.returncode, 4, ran.stderr)
        self.assertIn("the digest of the findings read is not the one given", ran.stderr)
        self.assertNotIn(SECRET, ran.stdout + ran.stderr)
        fingerprints = json.loads(ran.stdout)["fingerprints"]
        self.assertTrue(fingerprints)
        for value in fingerprints:
            self.assertRegex(value, r"^[0-9a-f]{64}$")

    def test_a_wrong_or_missing_digest_is_refused(self):
        good = digest_of(FINDINGS)
        text = json.dumps(FINDINGS)
        ran = self.check_text(text, argv=[good])
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(json.loads(ran.stdout)["digest"], good)
        for wrong in ("%016x" % (int(good, 16) ^ 1), "%016x" % (int(good, 16) ^ (1 << 63)), digest_of(FINDINGS[:-1]),
                      digest_of(FINDINGS[::-1]), digest_of([]), "0" * 16):
            with self.subTest(digest=wrong):
                self.assert_mismatch(self.check_text(text, argv=[wrong]))
        self.refused(self.check_text(text, argv=[]), "usage")
        self.assert_mismatch(self.check_text(json.dumps(FINDINGS[1:]), argv=[good]))

    def test_malformed_findings_are_refused(self):
        for text, words in (("[", "not JSON"), ("{}", "array of objects"), ('["a"]', "array of objects"),
                            ("[1]", "array of objects"), ("null", "array of objects"), ("", "not JSON"),
                            (b"\xff[]", "not JSON"), ('[{"problem": "a", "problem": "b"}]', "not JSON"),
                            ('[{"line":NaN}]', "not JSON"), ('[{"line":Infinity}]', "not JSON"),
                            ('[{"a": {"k": 1, "k": 2}}]', "a key appears twice")):
            with self.subTest(text=text):
                self.refused(self.check_text(text), words, status=REFUSED)

    def test_a_refused_file_is_named_by_kind_and_never_quoted(self):
        for text, kind in (('[{"%s": ' % SECRET, "not JSON"),
                           ('[{"%s": 1, "%s": 2}]' % (SECRET, SECRET), "not JSON: a key appears twice in one object"),
                           (SECRET.encode() + b"\xff", "not JSON: not UTF-8 text"),
                           ('"%s"' % SECRET, "not a JSON array of objects")):
            with self.subTest(kind=kind):
                ran = self.check_text(text)
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr),
                                 (REFUSED, "", "findings-holdout: the findings are %s\n" % kind))

    def test_a_missing_or_odd_findings_file_is_refused(self):
        target = os.path.join(self.wt, FINDINGS_FILE)
        self.refused(self.check_text(None), "cannot read %s" % FINDINGS_FILE, status=5)
        elsewhere = os.path.join(self.root, "elsewhere.json")
        write(elsewhere, json.dumps(FINDINGS))
        makers = {
            "symlink": lambda: os.symlink(elsewhere, target),
            "directory": lambda: os.makedirs(target),
            "fifo": lambda: os.mkfifo(target),
        }
        for kind, make in makers.items():
            with self.subTest(kind=kind):
                make()
                self.refused(self.check_text(None), "%s is not a regular file" % FINDINGS_FILE)
                (shutil.rmtree if kind == "directory" else os.remove)(target)

    def test_a_symlink_to_the_callers_findings_is_not_followed(self):
        target = os.path.join(self.wt, FINDINGS_FILE)
        elsewhere = os.path.join(self.root, "elsewhere.json")
        write(elsewhere, json.dumps(FINDINGS))
        self.assertEqual(self.answer(self.check_text(json.dumps(FINDINGS), argv=[digest_of(FINDINGS)]))["count"], len(FINDINGS))
        os.remove(target)
        os.symlink(elsewhere, target)
        self.refused(self.check_text(None, argv=[digest_of(FINDINGS)]), "%s is not a regular file" % FINDINGS_FILE)

    MAX_BYTES = 8 * 1024 * 1024

    def test_a_findings_file_of_more_than_8_mib_is_refused(self):
        findings = [{"problem": "x"}]
        body = json.dumps(findings)
        at_limit = body + " " * (self.MAX_BYTES - len(body))
        self.assertEqual(len(at_limit.encode()), self.MAX_BYTES)
        self.assertEqual(self.answer(self.check_text(at_limit, argv=[digest_of(findings)])), {"count": 1, "holdout": []})
        self.refused(self.check_text(at_limit + " ", argv=[digest_of(findings)]), "is larger than %d bytes" % self.MAX_BYTES,
                     status=REFUSED)
        self.refused(self.check_text(at_limit + " " * self.MAX_BYTES, argv=[digest_of(findings)]),
                     "is larger than %d bytes" % self.MAX_BYTES, status=REFUSED)

    def test_findings_nested_too_deeply_are_refused(self):
        # 2000 levels load but outrun the recursion of the canonical text; 100000 outrun json.loads.
        for depth in (2000, 100000):
            with self.subTest(depth=depth):
                ran = self.check_text('[{"a": %s%s}]' % ("[" * depth, "]" * depth))
                self.refused(ran, "the findings nest too deeply to be read", status=REFUSED)
                self.assertNotIn("Traceback", ran.stderr)
        shallow = [{"a": json.loads("[" * 50 + "]" * 50)}]
        self.assertEqual(self.answer(self.check(shallow)), {"count": 1, "holdout": []})

    def test_a_missing_or_odd_holdout_directory_is_refused(self):
        holdout = os.path.join(self.wt, "conformance", "holdout")
        shutil.rmtree(holdout)
        self.refused(self.check(FINDINGS), "cannot read conformance/holdout")
        write(holdout, "a file\n")
        self.refused(self.check(FINDINGS), "is not a directory")
        os.remove(holdout)
        os.makedirs(os.path.join(self.root, "elsewhere"))
        os.symlink(os.path.join(self.root, "elsewhere"), holdout)
        self.refused(self.check(FINDINGS), "is not a directory")
        outside = os.path.join(self.root, "outside")
        os.makedirs(outside)
        self.refused(self.check(FINDINGS, cwd=outside), "not in a worktree")

    def test_a_missing_or_odd_public_probe_directory_is_refused(self):
        probes = os.path.join(self.wt, "conformance", "probes")
        moved = os.path.join(self.root, "probes-moved")
        os.rename(probes, moved)
        self.refused(self.check(FINDINGS), "cannot read conformance/probes")
        write(probes, "a file\n")
        self.refused(self.check(FINDINGS), "conformance/probes is not a directory")
        os.remove(probes)
        os.symlink(moved, probes)
        self.refused(self.check(FINDINGS), "conformance/probes is not a directory")

    def test_odd_entries_with_the_swift_suffix_are_refused(self):
        for below in ("holdout", "probes"):
            area = os.path.join(self.wt, "conformance", below, "Foundation", "NSSet")
            makers = {
                "symlink": lambda p: os.symlink(os.path.join(self.wt, HOLDOUT_PROBE), p),
                "directory": lambda p: os.makedirs(p),
                "fifo": lambda p: os.mkfifo(p),
            }
            for kind, make in makers.items():
                with self.subTest(below=below, kind=kind):
                    entry = os.path.join(area, "odd.swift")
                    make(entry)
                    self.refused(self.check(FINDINGS), "below conformance/%s is not a regular file" % below)
                    (shutil.rmtree if kind == "directory" else os.remove)(entry)
            hidden = os.path.join(area, ".odd.swift")
            write(hidden, "// probe\n")
            self.refused(self.check(FINDINGS), "hidden name with the .swift suffix is below conformance/%s" % below)
            os.remove(hidden)
        area = os.path.join(self.wt, "conformance", "holdout", "Foundation", "NSSet")
        write(os.path.join(area, "Upper.SWIFT"), "// probe\n")
        self.assertEqual(self.answer(self.check([{"problem": "upper fails"}])), {"count": 1, "holdout": [0]})

    def test_names_differing_only_in_case_are_both_held(self):
        area = os.path.join(self.wt, "conformance", "holdout", "Foundation", "NSSet")
        write(os.path.join(area, "p_real_1E3.swift"), "// probe\n")
        write(os.path.join(area, "p_real_1e3.swift"), "// probe\n")
        self.assertEqual(self.answer(self.check([{"problem": "p_real_1E3"}, {"problem": "P_REAL_1E3"}, {"problem": "p_real_1e"}])),
                         {"count": 3, "holdout": [0, 1]})


class TheFindingsFileStaysOutOfGitStatusTest(unittest.TestCase):
    """harness/item start keeps the findings file out of git status in a worktree whose branch has no
    ignore line for it (one that predates the file), since harness/land ends dirty on any output."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        os.makedirs(os.path.join(self.root, "harness"))
        shutil.copy2(ITEM, os.path.join(self.root, "harness", "item"))
        git(self.root, "init", "-q", "-b", "main")
        git(self.root, "config", "user.email", "t@example.invalid")
        git(self.root, "config", "user.name", "t")
        write(os.path.join(self.root, ".gitignore"), ".build/\n.worktrees/\n")
        write(os.path.join(self.root, HOLDOUT_PROBE), "// probe\n")
        git(self.root, "add", ".gitignore", "harness/item", HOLDOUT_PROBE)
        git(self.root, "commit", "-q", "-m", "base")
        git(self.root, "branch", "item/Foundation_NSURL")
        self.exclude = os.path.join(self.root, ".git", "info", "exclude")

    def start(self, item):
        ran = subprocess.run([os.path.join(self.root, "harness", "item"), "start", item], cwd=self.root,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        return ran.stdout.strip()

    def assert_clean_with_findings(self, wt):
        findings = os.path.join(wt, FINDINGS_FILE)
        write(findings, json.dumps(FINDINGS))
        self.assertEqual(git(wt, "status", "--porcelain"), "")
        self.assertEqual(git(wt, "status", "--porcelain", "--untracked-files=all"), "")
        self.assertEqual(git(self.root, "status", "--porcelain"), "")
        write(os.path.join(wt, "conformance/holdout/Foundation/NSSet/other.json"), "{}\n")
        self.assertEqual(git(wt, "status", "--porcelain"), "?? conformance/holdout/Foundation/NSSet/other.json\n")
        os.remove(os.path.join(wt, "conformance/holdout/Foundation/NSSet/other.json"))

    def test_a_kept_branch_without_the_ignore_line(self):
        with open(os.path.join(self.root, ".gitignore")) as f:
            self.assertNotIn("review-findings", f.read())
        wt = self.start("Foundation/NSURL")
        self.assertEqual(wt, os.path.join(self.root, ".worktrees", "Foundation_NSURL"))
        self.assert_clean_with_findings(wt)

    def test_a_new_branch_and_a_second_start(self):
        wt = self.start("Foundation/NSSet")
        self.assert_clean_with_findings(wt)
        self.assertEqual(self.start("Foundation/NSSet"), wt)
        self.start("Foundation/NSURL")
        with open(self.exclude) as f:
            self.assertEqual(f.read().splitlines().count("/" + FINDINGS_FILE), 1)

    def test_an_exclude_file_without_a_final_newline_keeps_its_last_line(self):
        os.makedirs(os.path.dirname(self.exclude), exist_ok=True)
        with open(self.exclude, "w") as f:
            f.write("# mine\n/notes.txt")
        wt = self.start("Foundation/NSURL")
        with open(self.exclude) as f:
            self.assertEqual(f.read(), f"# mine\n/notes.txt\n/{FINDINGS_FILE}\n/{OPEN_POINTS_DIR}/\n")
        self.assert_clean_with_findings(wt)
        write(os.path.join(self.root, "notes.txt"), "x\n")
        self.assertEqual(git(self.root, "status", "--porcelain"), "")

    def test_withheld_points_survive_parking_but_are_cleared_for_a_new_branch(self):
        item = "Foundation/NSSet"
        file = Path(self.root, OPEN_POINTS_DIR, "Foundation_NSSet.json")
        self.start(item)
        write(file, '["a point"]\n')
        self.assertEqual(git(self.root, "status", "--porcelain", "--untracked-files=all"), "")
        subprocess.run([ITEM, "park", item], cwd=self.root, check=True, capture_output=True, timeout=HANG_LIMIT)
        self.start(item)
        self.assertEqual(file.read_text(), '["a point"]\n')
        subprocess.run([ITEM, "abandon", item], cwd=self.root, check=True, capture_output=True, timeout=HANG_LIMIT)
        self.start(item)
        self.assertFalse(file.exists())

    def test_an_exclude_path_that_is_a_directory_fails_the_start(self):
        shutil.rmtree(os.path.dirname(self.exclude), ignore_errors=True)
        os.makedirs(self.exclude)
        ran = subprocess.run([os.path.join(self.root, "harness", "item"), "start", "Foundation/NSURL"], cwd=self.root,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertNotEqual(ran.returncode, 0)
        self.assertFalse(os.path.exists(os.path.join(self.root, ".worktrees", "Foundation_NSURL")))


class TheReviewerWritesTheFindingsByItsWriteToolTest(unittest.TestCase):
    """The reviewer writes the findings file with its Write tool, which the hook lets write that one
    file of an existing item worktree (the content travels in the event on stdin, with no command
    line), and nothing else. The hook runs on a scratch root whose worktree Foundation_NSURL has its
    .git and whose directory Foundation_NSURLx, a mistyped slug, has none."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = os.path.realpath(tmp.name)
        os.makedirs(os.path.join(self.root, ".worktrees", "Foundation_NSURL", "conformance", "holdout"))
        write(os.path.join(self.root, ".worktrees", "Foundation_NSURL", ".git"), "gitdir: elsewhere\n")
        os.makedirs(os.path.join(self.root, ".worktrees", "Foundation_NSURLx", "conformance", "holdout"))

    def hook(self, tool, **tool_input):
        event = {"tool_name": tool, "tool_input": tool_input, "cwd": self.root, "hook_event_name": "PreToolUse",
                 "agent_id": "r1", "agent_type": "nashi-reviewer"}
        return subprocess.run([sys.executable, HOOK], input=json.dumps(event), capture_output=True, text=True,
                              env=dict(os.environ, CLAUDE_PROJECT_DIR=self.root,
                                       NASHI_STATE_DIR=os.path.join(self.root, "harness", "state")),
                              timeout=HANG_LIMIT)

    def test_the_reviewer_may_use_the_write_tool(self):
        with open(REVIEWER) as f:
            head = f.read().split("---")[1]
        disallowed = re.search(r"^disallowedTools:(.*)$", head, re.M)
        self.assertIsNotNone(disallowed)
        tools = {t.strip() for t in disallowed.group(1).split(",")}
        self.assertNotIn("Write", tools)
        self.assertTrue({"Edit", "NotebookEdit"} <= tools, tools)

    def test_the_hook_lets_the_reviewer_write_findings_of_more_than_200_kilobytes(self):
        content = json.dumps([dict(FINDINGS[1], line=i, problem="an off-by-one in the loop. " * 160) for i in range(60)])
        self.assertGreater(len(content), 200 * 1024)
        target = os.path.join(self.root, ".worktrees", "Foundation_NSURL", FINDINGS_FILE)
        ran = self.hook("Write", file_path=target, content=content)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        ran = self.hook("Write", file_path=os.path.relpath(target, self.root), content="[]")
        self.assertEqual(ran.returncode, 0, ran.stderr)

    def test_the_hook_refuses_every_other_edit_of_the_reviewer(self):
        target = os.path.join(self.root, ".worktrees", "Foundation_NSURL", FINDINGS_FILE)
        refusals = [
            ("Write", dict(file_path=os.path.join(self.root, ".worktrees", "Foundation_NSURL", "Sources", "A.swift"), content="x")),
            ("Write", dict(file_path=os.path.join(self.root, FINDINGS_FILE), content="[]")),
            ("Write", dict(file_path=os.path.join(self.root, ".worktrees", "Foundation_NSURL", "conformance", "holdout", "x.json"), content="[]")),
            ("Write", dict(file_path=target + ".bak", content="[]")),
            ("Write", dict(file_path=os.path.join(self.root, ".worktrees", "a", "b", FINDINGS_FILE), content="[]")),
            ("Write", dict(file_path=os.path.join(self.root, ".worktrees", "Foundation_NSURLx", FINDINGS_FILE), content="[]")),
            ("Write", dict(file_path=os.path.join(self.root, ".worktrees", "Foundation_NSSet", FINDINGS_FILE), content="[]")),
            ("Write", dict(file_path="/tmp/" + os.path.basename(FINDINGS_FILE), content="[]")),
            ("Write", dict(file_path="", content="[]")),
            ("Edit", dict(file_path=target, old_string="[", new_string="[ ")),
            ("MultiEdit", dict(file_path=target, edits=[])),
            ("NotebookEdit", dict(notebook_path=target, new_source="x")),
        ]
        for tool, tool_input in refusals:
            with self.subTest(tool=tool, path=tool_input.get("file_path", tool_input.get("notebook_path"))):
                ran = self.hook(tool, **tool_input)
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertIn("its Write tool writes only", ran.stderr)


GAPS = "docs/known-gaps/Foundation/NSSet.md"
NEW_PROBE = {"file": "Sources/Foundation/NSSet.swift", "line": 7, "problem": "an empty set\nhas no probe",
             "mustFix": False, "where": "probe", "gaps": GAPS,
             "gap": "NSSet.count of an empty set\nis not recorded"}
REPAIR = {"file": "conformance/probes/Foundation/NSSet/public_one.swift", "line": 1,
          "problem": "the probe leaves a default set", "mustFix": True, "where": "probe"}
RECORDED = ("- Review finding open, not verified against the oracle: `Sources/Foundation/NSSet.swift`:7: "
            "NSSet.count of an empty set is not recorded")


class GapsSteps(ReviewSteps):
    def command(self, directory, command):
        if "--record-gaps" not in command:
            return super().command(directory, command)
        ran = subprocess.run(["bash", "-c", command], cwd=os.path.join(self.scenario["root"], directory),
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        return dict(exit=ran.returncode, json=ran.stdout.strip(), tail=ran.stderr)


class BoundOfTheReviewTest(Scratch):
    """PROMPT.md §7.6, "Bound of the review", as the flows and harness/findings-holdout keep it."""

    def setUp(self):
        super().setUp()
        git(self.wt, "config", "user.name", "t")
        git(self.wt, "config", "user.email", "t@example.invalid")

    def drive(self, args, findings, *, rounds=0, kept=False, repeat=False):
        steps = GapsSteps(os.path.join(WORKFLOWS, "fix.py"),
                          dict(root=self.root, findings=findings, unwritten=False, repeat=repeat))
        steps.rounds[args["id"]] = rounds
        steps.kept_branch = lambda slug: kept
        steps.behind_main = lambda directory: False
        return steps.run(args)

    def gaps(self):
        with open(os.path.join(self.wt, GAPS)) as f:
            return f.read()

    def assert_recorded(self):
        self.assertIn("\n" + RECORDED + "\n", self.gaps())
        self.assertEqual(git(self.wt, "status", "--porcelain", "--", "docs"), "")
        self.assertEqual(git(self.wt, "log", "-1", "--format=%s%n", "--name-only").split(),
                         "[M4][docs] Record open review findings".split() + [GAPS])

    def test_a_fix_item_adds_no_probe_and_records_the_finding(self):
        for must_fix in (False, True):
            with self.subTest(mustFix=must_fix):
                out = self.drive(FIX_ARGS, [dict(NEW_PROBE, mustFix=must_fix)])
                self.assertEqual(out["result"]["status"], "landed")
                self.assertEqual(prompts(out, "nashi-probe-author"), [])
                self.assertEqual(len(prompts(out, "nashi-implementer")), 1)
                self.assert_recorded()
                self.assertEqual(self.gaps().count(RECORDED), 1)

    def test_a_goal_without_places_left_keeps_its_unmet_recording_as_a_gap(self):
        finding = dict(NEW_PROBE, problem="Goal unmet: an empty set has no probe", where="other")
        out = self.drive(FIX_ARGS, [finding])
        self.assertEqual(out["result"]["status"], "landed")
        self.assertEqual(prompts(out, "nashi-probe-author"), [])
        self.assertEqual(len(prompts(out, "nashi-implementer")), 1)
        self.assert_recorded()

    def test_a_repair_of_a_branch_probe_still_reaches_the_probe_author(self):
        out = self.drive(FIX_ARGS, [REPAIR, NEW_PROBE])
        self.assertEqual(out["result"]["status"], "landed")
        author, = prompts(out, "nashi-probe-author")
        self.assertEqual(json.loads(author.split("\n")[1]), [REPAIR])
        self.assertIn("The probe set of this item is closed", author)
        self.assertIn("(repair or say why not)", author)
        self.assertNotIn(NEW_PROBE["problem"], author)
        self.assert_recorded()

    def test_the_set_of_an_area_item_closes_with_the_second_round(self):
        finding = dict(NEW_PROBE, mustFix=True)
        out = self.drive(AREA_ARGS, [finding])
        author, = prompts(out, "nashi-probe-author")
        self.assertIn("(repair, add, or say why not)", author)
        self.assertNotIn("is closed", author)
        self.assertFalse(os.path.exists(os.path.join(self.wt, GAPS)))
        first, second = prompts(out, "nashi-reviewer")
        self.assertIn("Kind of the item: area. Review round: 1. Its probe set is open", first)
        self.assertIn("Kind of the item: area. Review round: 2. Its probe set is closed", second)

        out = self.drive(AREA_ARGS, [finding], rounds=1, kept=True)
        self.assertEqual(out["result"]["status"], "landed")
        self.assertEqual(prompts(out, "nashi-probe-author"), [])
        reviewer, = prompts(out, "nashi-reviewer")
        self.assertIn("Review round: 2. Its probe set is closed", reviewer)
        self.assert_recorded()

    def test_a_branch_without_kept_work_starts_at_the_first_round(self):
        out = self.drive(AREA_ARGS, [], rounds=3, kept=False)
        reviewer, = prompts(out, "nashi-reviewer")
        self.assertIn("Review round: 1. Its probe set is open", reviewer)

    def test_a_branch_behind_and_in_conflict_with_main_passes_review(self):
        source = "Sources/Foundation/NSSet.swift"
        path = os.path.join(self.wt, source)
        write(path, "// the branch's line\n")
        self.commit(source)
        git(self.wt, "checkout", "-q", "main")
        write(path, "// main's later line\n")
        self.commit(source)
        git(self.wt, "checkout", "-q", "item/Foundation_NSSet")
        conflict = subprocess.run(["git", "-C", self.wt, "merge-tree", "--write-tree", "main", "HEAD"],
                                  capture_output=True, text=True)
        self.assertEqual(conflict.returncode, 1, conflict.stderr)
        # The diff the reviewer's definition names holds the branch's change and none of main's.
        with open(REVIEWER) as f:
            definition = f.read()
        self.assertIn("git diff main...item/<slug>", definition)
        self.assertIn("That `main` has moved on, that the branch conflicts with it, or that it would not "
                      "compile once rebased is no finding", definition)
        diff = git(self.wt, "diff", "main...item/Foundation_NSSet", "--", source)
        self.assertIn("+// the branch's line", diff)
        self.assertNotIn("main's later line", diff)

        out = self.drive(FIX_ARGS, [], kept=True)
        self.assertEqual(out["result"]["status"], "landed")
        self.assertEqual(len(prompts(out, "nashi-reviewer")), 1)
        self.assertEqual(len(prompts(out, "nashi-implementer")), 1)

    def record(self, findings, digest=None):
        write(os.path.join(self.wt, FINDINGS_FILE), json.dumps(findings))
        return subprocess.run([os.path.join(self.root, "harness", "findings-holdout"), digest or digest_of(findings), "--record-gaps", "4"],
                              cwd=self.wt, capture_output=True, text=True, timeout=HANG_LIMIT)

    def test_the_record_appends_once_and_withholds_a_holdout_finding(self):
        earlier = "<!-- SPDX-License-Identifier: Apache-2.0 -->\n# Foundation/NSSet\n\n- An earlier gap.\n"
        write(os.path.join(self.wt, GAPS), earlier)
        self.commit(GAPS)
        held = dict(NEW_PROBE, problem="fails %s" % SECRET, gap="NSSet.member of an absent value")
        leaking = dict(held, gap="see %s" % SECRET)
        for _ in range(2):
            ran = self.record([NEW_PROBE, held, leaking, REPAIR])
            self.assertEqual(ran.returncode, 0, ran.stderr)
            self.assertEqual(json.loads(ran.stdout)["paths"], [GAPS])
        withheld = "- A review finding is open, not verified against the oracle"
        self.assertEqual(self.gaps(), earlier + RECORDED + "\n" + withheld
                         + ": NSSet.member of an absent value\n" + withheld + ".\n")
        # No line tells that a finding named a holdout probe.
        self.assertNotIn("holdout", self.gaps().casefold())
        self.assertNotIn(SECRET, ran.stdout + ran.stderr)
        self.assertEqual(len(git(self.wt, "log", "--format=%s", "--", GAPS).split("\n")), 3)

    def test_the_record_takes_the_statement_and_never_the_problem(self):
        quoted = "the sealed probe expects 41977 after the second insert"
        findings = [dict(NEW_PROBE, problem=quoted, where=where, gap="%s: the second insert" % where)
                    for where in ("probe", "code", "other")]
        ran = self.record(findings)
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertNotIn("41977", ran.stdout + ran.stderr + git(self.wt, "log", "-p", "--", GAPS))
        public = "- Review finding open, not verified against the oracle: `Sources/Foundation/NSSet.swift`:7: "
        self.assertEqual(self.gaps(), "<!-- SPDX-License-Identifier: Apache-2.0 -->\n# Foundation/NSSet\n\n"
                         + "".join(public + "%s: the second insert\n" % where for where in ("probe", "code", "other")))

    def test_a_marked_finding_without_a_statement_is_refused(self):
        review_error = runpy.run_path(os.path.join(WORKFLOWS, "fix.py"))["review_error"]
        self.assertIsNone(review_error(dict(findings=[NEW_PROBE])))
        for gap in (None, " \n", 3):
            with self.subTest(gap=gap):
                finding = dict(NEW_PROBE, gap=gap)
                if gap is None:
                    del finding["gap"]
                self.assertIn("findings[0].gap", review_error(dict(findings=[finding])))
                ran = self.record([finding])
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertFalse(os.path.exists(os.path.join(self.wt, GAPS)))

    def test_the_record_refuses_what_it_cannot_write_safely(self):
        outside = os.path.join(self.root, "outside.md")
        write(outside, "kept\n")

        def link():
            os.makedirs(os.path.dirname(os.path.join(self.wt, GAPS)))
            os.symlink(outside, os.path.join(self.wt, GAPS))

        cases = {
            "path": (lambda: None, "docs/known-gaps/../../outside.md", "is not docs/known-gaps/"),
            "symlink": (link, GAPS, "is not a regular file"),
            "case": (lambda: write(os.path.join(self.wt, "docs/known-gaps/foundation/x.md"), "x\n"), GAPS,
                     "only by case"),
        }
        for name, (arrange, path, message) in cases.items():
            with self.subTest(name):
                shutil.rmtree(os.path.join(self.wt, "docs"), ignore_errors=True)
                arrange()
                ran = self.record([dict(NEW_PROBE, gaps=path)])
                self.assertEqual(ran.returncode, 2, ran.stderr)
                self.assertIn(message, ran.stderr)
                with open(outside) as f:
                    self.assertEqual(f.read(), "kept\n")
        shutil.rmtree(os.path.join(self.wt, "docs"), ignore_errors=True)
        ran = self.record([NEW_PROBE], digest="0" * 16)
        self.assertEqual(ran.returncode, 4, ran.stderr)
        self.assertFalse(os.path.exists(os.path.join(self.wt, GAPS)))

    def test_the_driver_counts_review_rounds_across_runs(self):
        run_flow = runpy.run_path(os.path.join(HARNESS, "run-flow"))
        with patch.dict(os.environ, NASHI_STATE_DIR=os.path.join(self.root, "state")):
            def driver():
                made = run_flow["Driver"]("fix", "Foundation/NSSet")
                made.resume = made.load_helper("phase_resume")
                return made

            self.assertEqual(driver().review_rounds("Foundation/NSSet"), 0)
            driver().count_review("Foundation/NSSet")
            driver().count_review("Foundation/NSSet")
            self.assertEqual(driver().review_rounds("Foundation/NSSet"), 2)
            record = os.path.join(self.root, "state", "reviews", "Foundation_NSSet.json")
            write(record, "{}")
            with self.assertRaisesRegex(Exception, "review round record"):
                driver().review_rounds("Foundation/NSSet")
            driver().reset_review_rounds("Foundation/NSSet")
            self.assertEqual(driver().review_rounds("Foundation/NSSet"), 0)


if __name__ == "__main__":
    unittest.main()
